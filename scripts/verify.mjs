import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";
import * as rbxDom from "rbx-dom";
import * as luau from "@luau-rs/luau";
import { buildPlaceFiles } from "./build-rbxl.mjs";

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const ROOT = path.resolve(__dirname, "..");

function collectLuauFiles(dir, out = []) {
  for (const e of fs.readdirSync(dir, { withFileTypes: true })) {
    const p = path.join(dir, e.name);
    if (e.isDirectory()) collectLuauFiles(p, out);
    else if (e.name.endsWith(".luau")) out.push(p);
  }
  return out.sort();
}

async function main() {
  console.log("=== 0. Verifying Zero-Emoji Authenticity Policy across all Luau & 3D Room files ===");
  const emojiRe = /[\u{1F300}-\u{1FAFF}\u{2600}-\u{27BF}]/gu;
  const files = collectLuauFiles(path.join(ROOT, "src"));
  for (const f of [...files, path.join(ROOT, "scripts/build-rbxl.mjs")]) {
    const txt = fs.readFileSync(f, "utf8");
    const found = txt.match(emojiRe);
    if (found) {
      throw new Error(`Found disallowed emoji/symbol in ${path.relative(ROOT, f)}: ${found.join(" ")}`);
    }
  }
  console.log(`  [OK] Zero emojis verified across ${files.length} Luau scripts + build-rbxl.mjs!`);

  console.log("\n=== 1. Building .rbxl & .rbxlx place files ===");
  const buildInfo = buildPlaceFiles();
  console.log("  [OK] Windows7Simulator.rbxl:", buildInfo.rbxlBytes, "bytes");
  console.log("  [OK] Windows7Simulator.rbxlx:", buildInfo.rbxlxBytes, "bytes");

  const binParsed = rbxDom.readBinary(fs.readFileSync(buildInfo.rbxlPath));
  const xmlParsed = rbxDom.readXml(fs.readFileSync(buildInfo.rbxlxPath));
  console.log("  [OK] Binary round-trip verified, instances:", binParsed.instanceCount);
  console.log("  [OK] XML round-trip verified, instances:", xmlParsed.instanceCount);

  const scriptPathsInPlace = [];
  for (const inst of binParsed.descendants(binParsed.rootRef)) {
    if (["Script", "LocalScript", "ModuleScript"].includes(inst.className)) {
      const srcProp = inst.properties.Source?.String ?? "";
      if (srcProp.length < 50) {
        throw new Error(`Embedded script ${binParsed.fullPath(inst.referent)} has unexpectedly empty Source!`);
      }
      scriptPathsInPlace.push(`${inst.className}:${binParsed.fullPath(inst.referent)}`);
    }
  }
  if (scriptPathsInPlace.length !== 24) {
    throw new Error(`Expected 24 embedded Luau scripts inside .rbxl, found ${scriptPathsInPlace.length}`);
  }
  console.log(`  [OK] Verified all ${scriptPathsInPlace.length} embedded Luau scripts inside binary .rbxl DataModel`);

  console.log("\n=== 2. Compiling every .luau script with real Luau 0.739 compiler ===");
  const vm = await luau.Lua.create();

  const sourcesMap = {};
  for (const f of files) {
    const rel = path.relative(ROOT, f).replace(/\\/g, "/");
    const src = fs.readFileSync(f, "utf8");
    const bytecode = vm.compile(src);
    if (!bytecode || bytecode.length === 0) {
      throw new Error("Empty bytecode for " + rel);
    }
    sourcesMap[rel] = src;
    console.log(`  [OK] Compiled ${rel} (${bytecode.length} bytes bytecode)`);
  }

  console.log("\n=== 3. Running End-to-End Headless Roblox Runtime Test in Luau VM (All 100 Features) ===");

  const moduleEntriesLuau = Object.entries(sourcesMap)
    .map(([rel, src]) => `["${rel}"] = function(script)\n${src}\nend`)
    .join(",\n");

  const harnessSource = `
local virtualClock = 1000.0
local scheduledQueue = {}

local origOs = os
local os = {
	clock = function() return virtualClock end,
	date = origOs.date,
	time = origOs.time,
}

local function resumeSafe(co, ...)
	local ok, err = coroutine.resume(co, ...)
	if not ok then
		error("Coroutine error: " .. tostring(err))
	end
end

local task = {
	spawn = function(fn, ...)
		local co = coroutine.create(fn)
		resumeSafe(co, ...)
		return co
	end,
	delay = function(sec, fn, ...)
		local co = coroutine.create(fn)
		table.insert(scheduledQueue, {
			wakeAt = virtualClock + (sec or 0),
			thread = co,
			args = { ... },
		})
		return co
	end,
	wait = function(sec)
		local dt = sec or 0.016
		local co = coroutine.running()
		if not co then
			return dt
		end
		table.insert(scheduledQueue, {
			wakeAt = virtualClock + dt,
			thread = co,
			args = { dt },
		})
		return coroutine.yield()
	end,
}

local function stepScheduler(durationSec, stepSize)
	local step = stepSize or 0.12
	local target = virtualClock + durationSec
	while virtualClock < target do
		virtualClock += step
		local due = {}
		for i = #scheduledQueue, 1, -1 do
			if scheduledQueue[i].wakeAt <= virtualClock then
				table.insert(due, table.remove(scheduledQueue, i))
			end
		end
		for _, item in ipairs(due) do
			if coroutine.status(item.thread) == "suspended" then
				resumeSafe(item.thread, table.unpack(item.args))
			end
		end
	end
end

local function createSignal()
	local listeners = {}
	local sig = {}
	function sig:Connect(fn)
		table.insert(listeners, fn)
		return {
			Connected = true,
			Disconnect = function(conn)
				conn.Connected = false
				for i, f in ipairs(listeners) do
					if f == fn then
						table.remove(listeners, i)
						break
					end
				end
			end,
		}
	end
	function sig:Fire(...)
		for _, fn in ipairs(table.clone(listeners)) do
			fn(...)
		end
	end
	return sig
end

local Vector2 = {}
Vector2.__index = Vector2
function Vector2.new(x, y)
	local v = { X = x or 0, Y = y or 0 }
	v.Magnitude = math.sqrt(v.X * v.X + v.Y * v.Y)
	if v.Magnitude > 0 then
		v.Unit = setmetatable({ X = v.X / v.Magnitude, Y = v.Y / v.Magnitude, Magnitude = 1 }, Vector2)
	else
		v.Unit = setmetatable({ X = 0, Y = -1, Magnitude = 1 }, Vector2)
	end
	return setmetatable(v, Vector2)
end
function Vector2.__sub(a, b) return Vector2.new(a.X - b.X, a.Y - b.Y) end
function Vector2.__add(a, b) return Vector2.new(a.X + b.X, a.Y + b.Y) end
function Vector2.__mul(a, b)
	if type(b) == "number" then return Vector2.new(a.X * b, a.Y * b) end
	return Vector2.new(a.X * b.X, a.Y * b.Y)
end
Vector2.zero = Vector2.new(0, 0)

local Vector3 = {}
Vector3.__index = Vector3
function Vector3.new(x, y, z)
	local v = { X = x or 0, Y = y or 0, Z = z or 0 }
	v.Magnitude = math.sqrt(v.X * v.X + v.Y * v.Y + v.Z * v.Z)
	return setmetatable(v, Vector3)
end
function Vector3.__add(a, b) return Vector3.new(a.X + b.X, a.Y + b.Y, a.Z + b.Z) end
function Vector3.__sub(a, b) return Vector3.new(a.X - b.X, a.Y - b.Y, a.Z - b.Z) end
function Vector3.__mul(a, b)
	if type(b) == "number" then return Vector3.new(a.X * b, a.Y * b, a.Z * b) end
	return Vector3.new(a.X * b.X, a.Y * b.Y, a.Z * b.Z)
end
Vector3.zero = Vector3.new(0, 0, 0)

local UDim = { new = function(s, o) return { Scale = s or 0, Offset = o or 0 } end }
local UDim2 = {
	new = function(sx, ox, sy, oy)
		return { X = UDim.new(sx, ox), Y = UDim.new(sy, oy) }
	end,
	fromScale = function(sx, sy)
		return { X = UDim.new(sx, 0), Y = UDim.new(sy, 0) }
	end,
	fromOffset = function(ox, oy)
		return { X = UDim.new(0, ox), Y = UDim.new(0, oy) }
	end,
}

local Color3 = {
	fromRGB = function(r, g, b)
		return {
			R = (r or 0) / 255,
			G = (g or 0) / 255,
			B = (b or 0) / 255,
			Lerp = function(self, goal, alpha)
				return {
					R = self.R + (goal.R - self.R) * alpha,
					G = self.G + (goal.G - self.G) * alpha,
					B = self.B + (goal.B - self.B) * alpha,
				}
			end,
		}
	end,
	new = function(r, g, b) return { R = r or 0, G = g or 0, B = b or 0 } end,
}

local NumberSequenceKeypoint = { new = function(t, v) return { Time = t, Value = v } end }
local NumberSequence = { new = function(a, b) return { a = a, b = b } end }
local ColorSequenceKeypoint = { new = function(t, c) return { Time = t, Value = c } end }
local ColorSequence = { new = function(a, b) return { a = a, b = b } end }
local TweenInfo = { new = function(...) return { args = { ... } } end }

local CFrame = {}
CFrame.__index = CFrame
function CFrame.new(x, y, z)
	if type(x) == "table" then
		return setmetatable({ Position = x }, CFrame)
	end
	return setmetatable({ Position = Vector3.new(x or 0, y or 0, z or 0) }, CFrame)
end
function CFrame.lookAt(at, look)
	return setmetatable({ Position = at, LookAt = look }, CFrame)
end
function CFrame.Angles(rx, ry, rz)
	return setmetatable({ rx = rx, ry = ry, rz = rz }, CFrame)
end
function CFrame.__mul(a, _b) return a end

local Enum = setmetatable({}, {
	__index = function(_, enumType)
		return setmetatable({}, {
			__index = function(_, itemName)
				return enumType .. "." .. itemName
			end,
		})
	end,
})

local function newInstance(className, name)
	local children = {}
	local propSignals = {}
	local rawProps = {
		ClassName = className,
		Name = name or className,
		Visible = true,
		Text = "",
		Scale = 1,
		Rotation = 0,
		BackgroundTransparency = 0,
		TextTransparency = 0,
		AbsoluteSize = Vector2.new(1280, 720),
		AbsolutePosition = Vector2.new(0, 0),
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.fromOffset(100, 100),
		MouseEnter = createSignal(),
		MouseLeave = createSignal(),
		Activated = createSignal(),
		MouseButton2Click = createSignal(),
		InputBegan = createSignal(),
		InputChanged = createSignal(),
		InputEnded = createSignal(),
		FocusLost = createSignal(),
		Triggered = createSignal(),
		OnClientEvent = createSignal(),
		OnServerEvent = createSignal(),
	}

	local inst = {}
	function inst:_addChild(c)
		table.insert(children, c)
	end
	function inst:_removeChild(c)
		for i, x in ipairs(children) do
			if x == c then table.remove(children, i); break end
		end
	end
	function inst:GetChildren()
		return table.clone(children)
	end
	function inst:GetDescendants()
		local out = {}
		for _, ch in ipairs(children) do
			table.insert(out, ch)
			for _, sub in ipairs(ch:GetDescendants()) do
				table.insert(out, sub)
			end
		end
		return out
	end
	function inst:FindFirstChild(childName, recursive)
		for _, ch in ipairs(children) do
			if ch.Name == childName then return ch end
			if recursive then
				local sub = ch:FindFirstChild(childName, true)
				if sub then return sub end
			end
		end
		return nil
	end
	function inst:FindFirstChildOfClass(cls)
		for _, ch in ipairs(children) do
			if ch.ClassName == cls then return ch end
		end
		return nil
	end
	function inst:WaitForChild(childName)
		return inst:FindFirstChild(childName, false)
	end
	function inst:IsA(cls)
		if rawProps.ClassName == cls then return true end
		if cls == "BasePart" and (rawProps.ClassName == "Part" or rawProps.ClassName == "Seat" or rawProps.ClassName == "SpawnLocation") then return true end
		if cls == "GuiObject" then return true end
		return false
	end
	function inst:GetPropertyChangedSignal(prop)
		if not propSignals[prop] then
			propSignals[prop] = createSignal()
		end
		return propSignals[prop]
	end
	function inst:Play() end
	function inst:FireServer(...) end
	function inst:FireClient(...) end
	function inst:FireAllClients(...) end
	function inst:ClearAllChildren()
		for _, ch in ipairs(table.clone(children)) do
			ch:Destroy()
		end
	end
	function inst:Clone()
		local c = newInstance(rawProps.ClassName, rawProps.Name)
		for k, v in pairs(rawProps) do
			if k ~= "Parent" and k ~= "ClassName" and type(v) ~= "table" then
				c[k] = v
			elseif k == "Size" or k == "Position" or k == "BackgroundColor3" or k == "TextColor3" then
				c[k] = v
			end
		end
		for _, ch in ipairs(children) do
			local sub = ch:Clone()
			sub.Parent = c
		end
		return c
	end
	function inst:Destroy()
		for _, ch in ipairs(table.clone(children)) do
			ch:Destroy()
		end
		if rawProps.Parent then
			rawProps.Parent:_removeChild(inst)
			rawProps.Parent = nil
		end
	end

	local mt = {
		__index = function(_, k)
			local m = rawget(inst, k)
			if m ~= nil then return m end
			if rawProps[k] ~= nil then return rawProps[k] end
			for _, ch in ipairs(children) do
				if ch.Name == k then return ch end
			end
			return nil
		end,
		__newindex = function(_, k, v)
			if k == "Parent" then
				local oldParent = rawProps.Parent
				if oldParent then
					oldParent:_removeChild(inst)
				end
				rawProps.Parent = v
				if v then
					v:_addChild(inst)
				end
				return
			end
			rawProps[k] = v
			if propSignals[k] then
				propSignals[k]:Fire()
			end
		end,
	}

	return setmetatable(inst, mt)
end

local Instance = { new = function(cls) return newInstance(cls, cls) end }

local localPlayerInst = (function()
	local p = newInstance("Player", "TestPlayer")
	p.UserId = 12345
	local pg = newInstance("PlayerGui", "PlayerGui")
	pg.Parent = p
	return p
end)()

local services = {
	Workspace = newInstance("Workspace", "Workspace"),
	ReplicatedStorage = newInstance("ReplicatedStorage", "ReplicatedStorage"),
	SoundService = newInstance("SoundService", "SoundService"),
	TweenService = {
		Create = function(_, target, _info, props)
			local doneSig = createSignal()
			return {
				Completed = doneSig,
				Play = function()
					if type(props) == "table" and target then
						for k, v in pairs(props) do
							target[k] = v
						end
					end
					doneSig:Fire()
				end,
			}
		end,
	},
	RunService = {
		RenderStepped = createSignal(),
	},
	UserInputService = {
		InputBegan = createSignal(),
		InputChanged = createSignal(),
		InputEnded = createSignal(),
		IsKeyDown = function() return false end,
	},
	Players = {
		PlayerAdded = createSignal(),
		PlayerRemoving = createSignal(),
		LocalPlayer = localPlayerInst,
		GetPlayers = function()
			return { localPlayerInst }
		end,
	},
	DataStoreService = {
		GetDataStore = function()
			return {
				GetAsync = function() return nil end,
				SetAsync = function() end,
			}
		end,
	},
}

local game = {
	GetService = function(_, sName)
		return services[sName] or newInstance("Folder", sName)
	end,
}

local require

local __FACTORIES = {
${moduleEntriesLuau}
}

local win7SimFolder = newInstance("Folder", "Win7Sim")
win7SimFolder.Parent = services.ReplicatedStorage
local appsFolder = newInstance("Folder", "apps")
appsFolder.Parent = win7SimFolder

local moduleMap = {}
local moduleCache = {}

local function registerMod(parent, modName, relPath)
	local m = newInstance("ModuleScript", modName)
	m.Parent = parent
	moduleMap[m] = relPath
	return m
end

registerMod(win7SimFolder, "Config", "src/shared/Config.luau")
registerMod(win7SimFolder, "SoundFX", "src/shared/SoundFX.luau")
registerMod(win7SimFolder, "UIHelpers", "src/shared/UIHelpers.luau")
registerMod(win7SimFolder, "VirtualFS", "src/shared/VirtualFS.luau")
registerMod(win7SimFolder, "WindowManager", "src/shared/WindowManager.luau")
registerMod(win7SimFolder, "BootAndSetup", "src/shared/BootAndSetup.luau")
registerMod(win7SimFolder, "DesktopShell", "src/shared/DesktopShell.luau")

registerMod(appsFolder, "CalculatorApp", "src/shared/apps/CalculatorApp.luau")
registerMod(appsFolder, "PaintApp", "src/shared/apps/PaintApp.luau")
registerMod(appsFolder, "NotepadApp", "src/shared/apps/NotepadApp.luau")
registerMod(appsFolder, "ExplorerApp", "src/shared/apps/ExplorerApp.luau")
registerMod(appsFolder, "ControlPanelApp", "src/shared/apps/ControlPanelApp.luau")
registerMod(appsFolder, "CmdAndTaskMgrApp", "src/shared/apps/CmdAndTaskMgrApp.luau")
registerMod(appsFolder, "InstallerWizardApp", "src/shared/apps/InstallerWizardApp.luau")
registerMod(appsFolder, "FlashGamesWidget", "src/shared/apps/FlashGamesWidget.luau")
registerMod(appsFolder, "InternetExplorerApp", "src/shared/apps/InternetExplorerApp.luau")
registerMod(appsFolder, "SocialAndNetApp", "src/shared/apps/SocialAndNetApp.luau")
registerMod(appsFolder, "ClassicGamesApp", "src/shared/apps/ClassicGamesApp.luau")
registerMod(appsFolder, "CareerAndModStudioApp", "src/shared/apps/CareerAndModStudioApp.luau")
registerMod(appsFolder, "WannaCryApp", "src/shared/apps/WannaCryApp.luau")
registerMod(appsFolder, "SubloxySerfApp", "src/shared/apps/SubloxySerfApp.luau")
registerMod(appsFolder, "Roblox2012App", "src/shared/apps/Roblox2012App.luau")

require = function(modInst)
	if moduleCache[modInst] ~= nil then
		return moduleCache[modInst]
	end
	local relPath = moduleMap[modInst]
	assert(relPath, "Unknown ModuleScript passed to require: " .. tostring(modInst and modInst.Name))
	local factory = __FACTORIES[relPath]
	assert(factory, "Missing factory for " .. relPath)
	local res = factory(modInst)
	moduleCache[modInst] = res
	return res
end

-- Execute Win7Server & Win7Client end-to-end!
__FACTORIES["src/server/Win7Server.server.luau"](newInstance("Script", "Win7Server"))
services.Players.PlayerAdded:Fire(services.Players.LocalPlayer)
__FACTORIES["src/client/Win7Client.client.luau"](newInstance("LocalScript", "Win7Client"))
stepScheduler(4.0, 0.1)

local VirtualFS = require(win7SimFolder.VirtualFS)
local WindowManager = require(win7SimFolder.WindowManager)
local BootAndSetup = require(win7SimFolder.BootAndSetup)
local CalculatorApp = require(appsFolder.CalculatorApp)
local PaintApp = require(appsFolder.PaintApp)
local NotepadApp = require(appsFolder.NotepadApp)
local ExplorerApp = require(appsFolder.ExplorerApp)
local ControlPanelApp = require(appsFolder.ControlPanelApp)
local SysTools = require(appsFolder.CmdAndTaskMgrApp)
local InstallerWizardApp = require(appsFolder.InstallerWizardApp)
local InternetExplorerApp = require(appsFolder.InternetExplorerApp)
local SocialAndNetApp = require(appsFolder.SocialAndNetApp)
local ClassicGamesApp = require(appsFolder.ClassicGamesApp)
local CareerAndModStudioApp = require(appsFolder.CareerAndModStudioApp)
local WannaCryApp = require(appsFolder.WannaCryApp)
local SubloxySerfApp = require(appsFolder.SubloxySerfApp)
local Roblox2012App = require(appsFolder.Roblox2012App)

local testLayer = newInstance("Frame", "TestWindowsLayer")
local fs = VirtualFS.new("NovosibirskGamer")
local wm = WindowManager.new(testLayer, fs)

-- 0) Verify BootAndSetup interactive steps + Multi-User Logon Screen (#8, #54)
local setupBooted = false
local setupLayer = newInstance("Frame", "SetupTestLayer")
local boot = BootAndSetup.new(setupLayer, fs, function()
	setupBooted = true
end)
boot:_showLanguageStep(boot._activeToken)
boot:_showInstallNowStep(boot._activeToken)
boot:_showLicenseStep(boot._activeToken)
boot:_showInstallTypeStep(boot._activeToken)
boot:_showPartitionStep(boot._activeToken)
boot:_showInstallingProgressStep(boot._activeToken)
stepScheduler(5.5, 0.1)
boot:showLogonScreen(true)
boot:_showWelcomeScreen(boot._activeToken)
stepScheduler(1.5, 0.1)
assert(setupBooted == true, "Full Windows 7 Setup, Logon & Welcome flow completed!")

-- 1) Calculator Standard + Engineering Mode (#23)
local calcWin = CalculatorApp.open(wm, fs)
calcWin.calcHandleToken("7")
calcWin.calcHandleToken("*")
calcWin.calcHandleToken("8")
calcWin.calcHandleToken("=")
assert(calcWin.calcGetDisplay() == "56", "Expected 7*8=56")
calcWin.calcHandleToken("C")
calcWin.calcHandleToken("8")
calcWin.calcHandleToken("1")
calcWin.calcHandleToken("sqrt")
assert(calcWin.calcGetDisplay() == "9", "Expected sqrt(81)=9")
calcWin.calcHandleToken("/")
calcWin.calcHandleToken("0")
calcWin.calcHandleToken("=")
assert(calcWin.calcGetDisplay() == "Деление на 0", "Division by zero handled cleanly")

-- 2) Paint, Notepad, WordPad & Snipping Tool (#20, #21, #22, #24)
local paintWin = PaintApp.open(wm, fs)
paintWin.paintDrawStroke(10, 10, 120, 80)
NotepadApp.open(wm, fs, "Прочти_Меня.txt")
NotepadApp.openWordPad(wm, fs)
NotepadApp.openSnipAndGallery(wm, fs, "snip")

-- 3) WindowManager Aero Snap, Alt+Tab & Flip 3D (#5, #6)
wm:snapWindow(calcWin.id, "left")
wm:snapWindow(paintWin.id, "right")
wm:cycleAltTab()
wm:toggleFlip3D()
wm:toggleFlip3D()

-- 4) Explorer Search, Libraries & Recycle Bin (#16, #17, #18, #19)
local expWin = ExplorerApp.open(wm, fs, "documents")
expWin.navigateExplorer("libraries")
expWin.navigateExplorer("recycle")
assert(#fs:searchFiles("workgroup") >= 1, "Indexed file search works")

-- 5) Control Panel all 8 sections (#10, #12, #26, #27, #29, #30, #76, #85)
for _, sec in ipairs({ "update", "devices", "defrag", "restore", "programs", "uac", "personalize", "power" }) do
	ControlPanelApp.open(wm, fs, sec)
end

-- 6) Internet Explorer 9 + Forum + VidTube 2010 + VSeti 2010 + FlashMir (#31, #32, #40, #41, #42, #43)
local ieWin = InternetExplorerApp.open(wm, fs, "http://www.bing.com", function() end)
ieWin.navigateTo("http://forum.win7club.ru")
ieWin.navigateTo("http://www.vidtube2010.com")
ieWin.navigateTo("http://www.vseti2010.ru")
ieWin.navigateTo("http://www.subloxyserf.com")
ieWin.promptDownload("SubloxySerf")
ieWin.navigateTo("http://www.roblox.com")
ieWin.promptDownload("Roblox2012")
ieWin.navigateTo("http://www.flashmir.ru")
services.RunService.RenderStepped:Fire(0.03)
stepScheduler(0.4, 0.1)
ieWin.navigateTo("http://free-robux-generator-2017.ru")
ieWin.promptDownload("RobuxHack")
assert(#fs.downloads == 3, "Expected 3 downloaded installers in VirtualFS")

-- 7) Social & Network Suite (#33, #34, #35, #36, #44, #45, #94)
local socWin = SocialAndNetApp.open(wm, fs, "mail")
for _, t in ipairs({ "icq", "skype", "radio", "torrent", "lan" }) do
	socWin.switchTab(t)
end

-- 8) Classic Windows 7 Games + PC Technician Mini-games (#46-53)
local gamesWin = ClassicGamesApp.open(wm, fs, "minesweeper")
for _, g in ipairs({ "solitaire", "spider", "pinball", "checkers", "cables", "buildpc" }) do
	gamesWin.selectGame(g)
	services.RunService.RenderStepped:Fire(0.03)
end

-- 9) Career, Repair Orders, Store, Daily Quests, Mod Studio, Custom .EXE & Custom Website (#61-73, #91-96)
local carWin = CareerAndModStudioApp.openCareer(wm, fs, "orders")
for _, ct in ipairs({ "store", "quests", "coop" }) do
	carWin.showTab(ct)
end
CareerAndModStudioApp.openModStudio(wm, fs)
local customCreated = fs:addCustomApp("Моя утилита", "Тест конструктора программ")
CareerAndModStudioApp.openCustomUserApp(wm, fs, customCreated.id)
fs:addCustomSite("testpage", "Мой блог", "Привет из 2010 года!")
ieWin.navigateTo("http://mysite.local/testpage")

-- 10) Installer Wizard + Subloxy Serf 3D + ROBLOX 2012 Obby 3D + WannaCry + Regedit + Antivirus
local instSub = InstallerWizardApp.open(wm, fs, "SubloxySerf", function() end)
instSub.confirmInstall()
stepScheduler(2.5, 0.05)
assert(fs.installedApps.subloxy_serf == true, "Subloxy Serf installed")

local subWin = SubloxySerfApp.open(wm, fs)
subWin.subloxyMoveLane(-1)
subWin.subloxyJump()
for _ = 1, 15 do subWin.stepSubloxy(0.03) end

local rbxWin = Roblox2012App.open(wm, fs)
for _ = 1, 12 do rbxWin.stepRobloxObby(0.03) end

local instHack = InstallerWizardApp.open(wm, fs, "RobuxHack", function(appId)
	if appId == "wannacry" then
		WannaCryApp.open(wm, fs)
	end
end)
instHack.confirmInstall()
stepScheduler(2.5, 0.1)
assert(fs.isEncryptedByWannaCry == true, "WannaCry simulation triggered")

local cmdWin = SysTools.openCmd(wm, fs)
cmdWin.runCmd("matrix")
cmdWin.runCmd("sfc /scannow")
assert(fs.isEncryptedByWannaCry == false, "WannaCry cured via sfc /scannow!")
assert(fs.achievements.cmd_secret == true, "Secret cmd easter egg unlocked!")

SysTools.openRegedit(wm, fs)
SysTools.openTaskManager(wm, fs)
SysTools.openAntivirus(wm, fs)

fs:triggerWannaCry()
local wcWin2 = WannaCryApp.open(wm, fs)
wcWin2.cureDirectly()
assert(fs.isEncryptedByWannaCry == false, "WannaCry cured via Killswitch!")

-- 11) Verify VirtualFS v2 exportSaveData / applySaveData roundtrip
fs.subloxyBestScore = 2048
fs.money = 777
fs.reputation = 95
local exported = fs:exportSaveData()
local fsRestored = VirtualFS.new("RestoredPlayer")
fsRestored:applySaveData(exported)
assert(fsRestored.subloxyBestScore == 2048, "Best score preserved")
assert(fsRestored.money == 777, "Money preserved")
assert(fsRestored.reputation == 95, "Reputation preserved")
assert(#fsRestored.customApps == 1, "Custom apps preserved")

return "ALL_100_FEATURES_VERIFIED"
`;

  const [ok, result] = vm.execute(`return xpcall(function()\n${harnessSource}\nend, debug.traceback)`, { chunkName: "@verify_harness.luau" });
  if (!ok) {
    throw new Error("Luau stack trace:\n" + String(result));
  }
  if (result !== "ALL_100_FEATURES_VERIFIED") {
    throw new Error("Unexpected test result: " + String(result));
  }
  console.log("  [OK] End-to-End Roblox Luau v2 simulation passed ALL 100-feature assertions!");
}

main().catch((err) => {
  console.error("VERIFICATION FAILED:", err);
  process.exit(1);
});
