--!nonstrict
-- Главный клиентский скрипт Windows 7 Simulator (StarterPlayerScripts/Win7Client.client.luau)
-- Объединяет установку ОС Windows 7, рабочий стол Aero, все программы и 3D-комнату в Roblox!

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local sharedFolder = ReplicatedStorage:WaitForChild("Win7Sim")

local UIHelpers = require(sharedFolder:WaitForChild("UIHelpers"))
local SoundFX = require(sharedFolder:WaitForChild("SoundFX"))
local VirtualFS = require(sharedFolder:WaitForChild("VirtualFS"))
local WindowManager = require(sharedFolder:WaitForChild("WindowManager"))
local BootAndSetup = require(sharedFolder:WaitForChild("BootAndSetup"))
local DesktopShell = require(sharedFolder:WaitForChild("DesktopShell"))

local appsFolder = sharedFolder:WaitForChild("apps")
local CalculatorApp = require(appsFolder:WaitForChild("CalculatorApp"))
local PaintApp = require(appsFolder:WaitForChild("PaintApp"))
local NotepadApp = require(appsFolder:WaitForChild("NotepadApp"))
local ExplorerApp = require(appsFolder:WaitForChild("ExplorerApp"))
local SysTools = require(appsFolder:WaitForChild("CmdAndTaskMgrApp"))
local InstallerWizardApp = require(appsFolder:WaitForChild("InstallerWizardApp"))
local InternetExplorerApp = require(appsFolder:WaitForChild("InternetExplorerApp"))
local WannaCryApp = require(appsFolder:WaitForChild("WannaCryApp"))
local SubloxySerfApp = require(appsFolder:WaitForChild("SubloxySerfApp"))
local Roblox2012App = require(appsFolder:WaitForChild("Roblox2012App"))

local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")

-- Создаём главный полноэкранный ScreenGui симулятора
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "Windows7SimulatorGui"
screenGui.IgnoreGuiInset = true
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.DisplayOrder = 10
screenGui.Parent = playerGui

-- Контейнер монитора ОС (позволяет переключаться между полноэкранным ПК и прогулкой по 3D-комнате!)
local monitorViewport = Instance.new("Frame")
monitorViewport.Name = "MonitorRoot"
monitorViewport.Size = UDim2.fromScale(1, 1)
monitorViewport.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
monitorViewport.BorderSizePixel = 0
monitorViewport.ZIndex = 1
monitorViewport.Parent = screenGui

local desktopContainer = Instance.new("Frame")
desktopContainer.Name = "DesktopContainer"
desktopContainer.Size = UDim2.fromScale(1, 1)
desktopContainer.BackgroundTransparency = 1
desktopContainer.Visible = false
desktopContainer.ZIndex = 5
desktopContainer.Parent = monitorViewport

local windowsLayer = Instance.new("Frame")
windowsLayer.Name = "WindowsLayer"
windowsLayer.Size = UDim2.new(1, 0, 1, -40)
windowsLayer.BackgroundTransparency = 1
windowsLayer.ZIndex = 20
windowsLayer.Parent = desktopContainer

local bootLayer = Instance.new("Frame")
bootLayer.Name = "BootAndSetupLayer"
bootLayer.Size = UDim2.fromScale(1, 1)
bootLayer.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
bootLayer.BorderSizePixel = 0
bootLayer.ZIndex = 100
bootLayer.Parent = monitorViewport

-- Инициализация файловой системы и оконного менеджера
local fs = VirtualFS.new(localPlayer and localPlayer.Name or "User")
local wm = WindowManager.new(windowsLayer, fs)

-- Синхронизация с сервером (сохранение рекордов и экран 3D-монитора на столе)
local syncEvent: RemoteEvent? = nil
task.spawn(function()
	local ev = ReplicatedStorage:WaitForChild("Win7SyncEvent", 8)
	if ev and ev:IsA("RemoteEvent") then
		syncEvent = ev
		ev.OnClientEvent:Connect(function(action, payload)
			if action == "load_data" and type(payload) == "table" then
				fs:applySaveData(payload)
			end
		end)
		ev:FireServer("request_load")
	end
end)

local function syncToServer(statusLabel: string?)
	if syncEvent then
		pcall(function()
			syncEvent:FireServer("sync_state", {
				save = fs:exportSaveData(),
				statusText = statusLabel or (fs.isEncryptedByWannaCry and "⚠️ Wana Decrypt0r 2.0!" or "Windows 7 Максимальная"),
			})
		end)
	end
end

local shell: any = nil
local bootController: any = nil

-- Универсальный диспетчер запуска всех приложений Windows 7
local function launchApp(appId: string, arg: any?)
	if appId == "calculator" then
		return CalculatorApp.open(wm, fs)
	elseif appId == "paint" then
		return PaintApp.open(wm, fs)
	elseif appId == "notepad" then
		return NotepadApp.open(wm, fs, arg)
	elseif appId == "explorer" then
		return ExplorerApp.open(wm, fs, arg, launchApp, function()
			if shell then
				shell:triggerBSOD()
			end
		end)
	elseif appId == "cmd" then
		return SysTools.openCmd(wm, fs, function()
			if shell then
				shell:triggerBSOD()
			end
		end)
	elseif appId == "taskmgr" then
		return SysTools.openTaskManager(wm, fs)
	elseif appId == "personalize" then
		return SysTools.openPersonalization(wm, fs)
	elseif appId == "kasperblox" then
		return SysTools.openAntivirus(wm, fs)
	elseif appId == "ie" then
		return InternetExplorerApp.open(wm, fs, arg, launchApp)
	elseif appId == "installer" then
		return InstallerWizardApp.open(wm, fs, tostring(arg or ""), launchApp)
	elseif appId == "wannacry" then
		syncToServer("⚠️ Wana Decrypt0r 2.0!")
		return WannaCryApp.open(wm, fs)
	elseif appId == "subloxy_serf" then
		syncToServer("🚇 Играет в Subloxy Serf")
		return SubloxySerfApp.open(wm, fs, function()
			syncToServer("🚇 Subloxy Рекорд: " .. tostring(fs.subloxyBestScore))
		end)
	elseif appId == "roblox_2012" then
		syncToServer("🎮 Играет в ROBLOX 2012")
		return Roblox2012App.open(wm, fs, function()
			syncToServer("🎮 ROBLOX Этап: " .. tostring(fs.robloxObbyStage))
		end)
	end
	return nil
end

shell = DesktopShell.new(desktopContainer, wm, fs, {
	launchApp = launchApp,
	onReboot = function()
		wm:closeAll()
		desktopContainer.Visible = false
		bootController:startNormalBoot()
	end,
	onReinstall = function()
		wm:closeAll()
		desktopContainer.Visible = false
		bootController:startFullSetup(false)
	end,
})

bootController = BootAndSetup.new(bootLayer, fs, function()
	desktopContainer.Visible = true
	shell:refreshAll()
	syncToServer("🪟 Рабочий стол Windows 7")
end)

fs:onChanged(function(reason)
	if reason == "wannacry_cured" then
		syncToServer("✓ Победил WannaCry!")
	end
end)

-- Небольшая кнопка сверху по центру для переключения между полноэкранным ПК и 3D-комнатой
-- (расположена по центру, чтобы не перекрывать кнопки окна [ _ ][ □ ][ X ] и список игроков Roblox)
local inMonitorMode = true
local toggleRoomBtn = UIHelpers.createAeroButton(
	screenGui,
	"🚶 Отойти от ПК (3D Комната)",
	UDim2.fromOffset(216, 24),
	UDim2.new(0.5, -108, 0, 4),
	nil
)
toggleRoomBtn.ZIndex = 250
toggleRoomBtn.TextSize = 13
toggleRoomBtn.BackgroundTransparency = 0.18

local function setMonitorVisible(vis: boolean)
	inMonitorMode = vis
	monitorViewport.Visible = vis
	toggleRoomBtn.Text = vis and "🚶 Отойти от ПК (3D Комната)" or "🖥️ Открыть монитор Windows 7"
end

toggleRoomBtn.Activated:Connect(function()
	setMonitorVisible(not inMonitorMode)
end)

-- Если игрок взаимодействует с ProximityPrompt у компьютера в 3D-комнате — включаем монитор!
task.spawn(function()
	local prompt = nil
	for _ = 1, 20 do
		prompt = Workspace:FindFirstChild("UseWindows7PCPrompt", true)
		if prompt then
			break
		end
		task.wait(0.5)
	end
	if prompt and prompt:IsA("ProximityPrompt") then
		prompt.Triggered:Connect(function(plr)
			if plr == localPlayer then
				SoundFX.playClick()
				setMonitorVisible(true)
			end
		end)
	end
end)

-- Запускаем игру сразу с аутентичной установки Windows 7!
bootController:startFullSetup(false)
