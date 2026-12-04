--!nonstrict
-- Главный клиентский контроллер Windows 7 Максимальная (SP1) Simulator
-- Объединяет установщик ОС, многопользовательский вход, рабочий стол Aero Glass, UAC, все 100 функций и 3D-комнату!

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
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
local ControlPanelApp = require(appsFolder:WaitForChild("ControlPanelApp"))
local SysTools = require(appsFolder:WaitForChild("CmdAndTaskMgrApp"))
local InstallerWizardApp = require(appsFolder:WaitForChild("InstallerWizardApp"))
local InternetExplorerApp = require(appsFolder:WaitForChild("InternetExplorerApp"))
local SocialAndNetApp = require(appsFolder:WaitForChild("SocialAndNetApp"))
local ClassicGamesApp = require(appsFolder:WaitForChild("ClassicGamesApp"))
local CareerAndModStudioApp = require(appsFolder:WaitForChild("CareerAndModStudioApp"))
local WannaCryApp = require(appsFolder:WaitForChild("WannaCryApp"))
local SubloxySerfApp = require(appsFolder:WaitForChild("SubloxySerfApp"))
local Roblox2012App = require(appsFolder:WaitForChild("Roblox2012App"))

local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")

-- Полноэкранный ScreenGui симулятора
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "Windows7SimulatorGui"
screenGui.IgnoreGuiInset = true
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.DisplayOrder = 10
screenGui.Parent = playerGui

-- Контейнер монитора ОС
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

-- Слой защищённого рабочего стола Контроля учётных записей UAC (#9)
local uacOverlay = Instance.new("Frame")
uacOverlay.Name = "UACSecureDesktop"
uacOverlay.Size = UDim2.fromScale(1, 1)
uacOverlay.BackgroundColor3 = Color3.fromRGB(6, 10, 18)
uacOverlay.BackgroundTransparency = 0.34
uacOverlay.BorderSizePixel = 0
uacOverlay.Visible = false
uacOverlay.ZIndex = 94
uacOverlay.Parent = monitorViewport

local bootLayer = Instance.new("Frame")
bootLayer.Name = "BootAndSetupLayer"
bootLayer.Size = UDim2.fromScale(1, 1)
bootLayer.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
bootLayer.BorderSizePixel = 0
bootLayer.ZIndex = 100
bootLayer.Parent = monitorViewport

-- Инициализация состояния ПК и менеджера окон DWM
local fs = VirtualFS.new(localPlayer and localPlayer.Name or "Admin")
SoundFX.configure(fs)
local wm = WindowManager.new(windowsLayer, fs)

local shell: any = nil
local bootController: any = nil

-- Модальное окно UAC с затемнением рабочего стола (#9)
local function requestUACConfirmation(programTitle: string, publisher: string, onAllow: () -> ())
	if fs.uacLevel <= 0 then
		onAllow()
		return
	end
	for _, ch in ipairs(uacOverlay:GetChildren()) do
		ch:Destroy()
	end
	uacOverlay.BackgroundTransparency = (fs.uacLevel >= 2) and 0.32 or 1
	uacOverlay.Visible = true
	SoundFX.playUAC()

	local box = Instance.new("Frame")
	box.Size = UDim2.fromOffset(456, 256)
	box.Position = UDim2.fromScale(0.5, 0.5)
	box.AnchorPoint = Vector2.new(0.5, 0.5)
	box.BackgroundColor3 = Color3.fromRGB(246, 249, 254)
	box.BorderSizePixel = 0
	box.Parent = uacOverlay
	UIHelpers.addCorner(box, 6)
	UIHelpers.addStroke(box, Color3.fromRGB(64, 118, 186), 2)

	local hdr = Instance.new("Frame")
	hdr.Size = UDim2.new(1, 0, 0, 64)
	hdr.BackgroundColor3 = Color3.fromRGB(36, 108, 188)
	hdr.BorderSizePixel = 0
	hdr.Parent = box
	UIHelpers.addGradient(hdr, Color3.fromRGB(62, 142, 222), Color3.fromRGB(22, 82, 162), 90)

	local hTxt = Instance.new("TextLabel")
	hTxt.Size = UDim2.new(1, -28, 1, -10)
	hTxt.Position = UDim2.fromOffset(14, 5)
	hTxt.BackgroundTransparency = 1
	hTxt.TextWrapped = true
	hTxt.Text = "Контроль учётных записей пользователей\nРазрешить следующей программе внести изменения на этом компьютере?"
	hTxt.TextXAlignment = Enum.TextXAlignment.Left
	hTxt.TextColor3 = Color3.fromRGB(255, 255, 255)
	hTxt.Font = Enum.Font.SourceSansBold
	hTxt.TextSize = 16
	hTxt.Parent = hdr

	UIHelpers.createAppIcon(box, "shield", UDim2.fromOffset(42, 42), UDim2.fromOffset(36, 114), Vector2.new(0.5, 0.5))

	local body = Instance.new("TextLabel")
	body.Size = UDim2.new(1, -86, 0, 108)
	body.Position = UDim2.fromOffset(68, 78)
	body.BackgroundTransparency = 1
	body.TextWrapped = true
	body.TextXAlignment = Enum.TextXAlignment.Left
	body.TextYAlignment = Enum.TextYAlignment.Top
	body.Text = "Название программы:  " .. programTitle .. "\nПроверенный издатель:  " .. publisher .. "\nИсточник файла:  Жёсткий диск на этом компьютере"
	body.TextColor3 = Color3.fromRGB(24, 34, 48)
	body.Font = Enum.Font.SourceSans
	body.TextSize = 15
	body.Parent = box

	UIHelpers.createAeroButton(box, "Да", UDim2.fromOffset(108, 30), UDim2.new(1, -234, 1, -42), function()
		uacOverlay.Visible = false
		onAllow()
	end).Font = Enum.Font.SourceSansBold

	UIHelpers.createAeroButton(box, "Нет", UDim2.fromOffset(108, 30), UDim2.new(1, -118, 1, -42), function()
		uacOverlay.Visible = false
	end)
end

-- Синхронизация состояния и мультиплеера с сервером
local syncEvent: RemoteEvent? = nil
local function syncToServer(statusLabel: string?)
	if syncEvent then
		pcall(function()
			syncEvent:FireServer("sync_state", {
				save = fs:exportSaveData(),
				statusText = statusLabel or (fs.isEncryptedByWannaCry and "[!] Wana Decrypt0r 2.0" or "Windows 7 Максимальная (SP1)"),
			})
		end)
	end
end

task.spawn(function()
	local ev = ReplicatedStorage:WaitForChild("Win7SyncEvent", 8)
	if ev and ev:IsA("RemoteEvent") then
		syncEvent = ev
		ev.OnClientEvent:Connect(function(action, payload)
			if action == "load_data" and type(payload) == "table" then
				fs:applySaveData(payload)
				if shell then
					shell:refreshAll()
				end
			end
		end)
		ev:FireServer("request_load")
	end

	local remotesFolder = ReplicatedStorage:WaitForChild("Win7Remotes", 8)
	if remotesFolder then
		local lanEv = remotesFolder:FindFirstChild("LanShareFile")
		if lanEv and lanEv:IsA("RemoteEvent") then
			lanEv.OnClientEvent:Connect(function(senderName: string, fileName: string, content: string)
				if localPlayer and senderName ~= localPlayer.Name then
					table.insert(fs.lanSharedFiles, 1, {
						from = tostring(senderName),
						name = tostring(fileName),
						content = tostring(content),
					})
					if shell and shell.showBalloon then
						shell:showBalloon("Локальная сеть WORKGROUP", "Игрок " .. tostring(senderName) .. " открыл общий доступ к файлу " .. tostring(fileName))
					end
				end
			end)
		end
	end
end)

-- Универсальный диспетчер запуска всех программ Windows 7
local function launchApp(appId: string, arg: any?)
	fs:recordRecentApp(appId)
	if fs.narratorEnabled and shell and shell.showBalloon then
		shell:showBalloon("Экранный диктор Windows", "Открытие окна компонента: " .. tostring(appId))
	end

	-- Ограничения ретро-режима «Ностальгия 2009» (#100)
	if fs.nostalgia2009Mode and appId == "wannacry" then
		if shell and shell.showBalloon then
			shell:showBalloon("Режим «Ностальгия 2009»", "В 2009 году шифровальщика WannaCry ещё не существовало!")
		end
		return nil
	end

	if string.sub(appId, 1, 7) == "custom_" then
		return CareerAndModStudioApp.openCustomUserApp(wm, fs, string.sub(appId, 8))
	end

	if appId == "calculator" then
		return CalculatorApp.open(wm, fs)
	elseif appId == "paint" then
		return PaintApp.open(wm, fs)
	elseif appId == "notepad" then
		return NotepadApp.open(wm, fs, arg)
	elseif appId == "wordpad" then
		return NotepadApp.openWordPad(wm, fs)
	elseif appId == "snip" then
		return NotepadApp.openSnipAndGallery(wm, fs, arg)
	elseif appId == "explorer" then
		return ExplorerApp.open(wm, fs, arg, launchApp, function()
			if shell then
				shell:triggerBSOD("CRITICAL_OBJECT_TERMINATION", "0x000000F4", false)
			end
		end)
	elseif appId == "control" or appId == "personalize" then
		local sec = (appId == "personalize") and "personalize" or arg
		return ControlPanelApp.open(wm, fs, sec, function()
			wm:closeAll()
			desktopContainer.Visible = false
			bootController:startNormalBoot()
		end, function()
			if shell then
				shell:triggerBSOD("MANUALLY_INITIATED_CRASH (Шуточный BSOD)", "0xDEADDEAD", true)
			end
		end)
	elseif appId == "cmd" then
		if fs.uacLevel >= 3 then
			requestUACConfirmation("Обработчик команд Windows (cmd.exe)", "Microsoft Windows", function()
				SysTools.openCmd(wm, fs, function()
					if shell then
						shell:triggerBSOD("CRITICAL_PROCESS_DIED", "0x000000EF", false)
					end
				end)
			end)
			return nil
		end
		return SysTools.openCmd(wm, fs, function()
			if shell then
				shell:triggerBSOD("CRITICAL_PROCESS_DIED", "0x000000EF", false)
			end
		end)
	elseif appId == "regedit" then
		requestUACConfirmation("Редактор системного реестра (regedit.exe)", "Microsoft Windows", function()
			SysTools.openRegedit(wm, fs, function()
				if shell then
					shell:triggerBSOD("REGISTRY_ERROR", "0x00000051", false)
				end
			end)
		end)
		return nil
	elseif appId == "taskmgr" then
		return SysTools.openTaskManager(wm, fs)
	elseif appId == "kasperblox" then
		return SysTools.openAntivirus(wm, fs)
	elseif appId == "ie" then
		return InternetExplorerApp.open(wm, fs, arg, launchApp)
	elseif appId == "social_net" then
		return SocialAndNetApp.open(wm, fs, arg)
	elseif appId == "classic_games" then
		return ClassicGamesApp.open(wm, fs, arg)
	elseif appId == "career" then
		return CareerAndModStudioApp.openCareer(wm, fs, arg, function()
			syncToServer("Мастер ПК | Репутация: " .. tostring(fs.reputation))
		end)
	elseif appId == "mod_studio" then
		return CareerAndModStudioApp.openModStudio(wm, fs, launchApp)
	elseif appId == "installer" then
		return InstallerWizardApp.open(wm, fs, tostring(arg or ""), launchApp)
	elseif appId == "wannacry" then
		syncToServer("[!] Wana Decrypt0r 2.0")
		return WannaCryApp.open(wm, fs)
	elseif appId == "subloxy_serf" then
		syncToServer("Играет в Subloxy Serf")
		return SubloxySerfApp.open(wm, fs, function()
			syncToServer("Subloxy Рекорд: " .. tostring(fs.subloxyBestScore))
		end)
	elseif appId == "roblox_2012" then
		syncToServer("Играет в ROBLOX 2012")
		return Roblox2012App.open(wm, fs, function()
			syncToServer("ROBLOX Обби Этап: " .. tostring(fs.robloxObbyStage))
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
	onLockOrSwitchUser = function()
		desktopContainer.Visible = false
		bootController:showLogonScreen(true)
	end,
})

bootController = BootAndSetup.new(bootLayer, fs, function()
	desktopContainer.Visible = true
	shell:refreshAll()
	syncToServer("Рабочий стол Windows 7 SP1")
end)

fs:onChanged(function(reason)
	if reason == "wannacry_cured" then
		syncToServer("Остановил WannaCry!")
	elseif reason == "money" or reason == "xp" then
		syncToServer("Мастер ПК | Ур. " .. tostring(fs.userLevel))
	end
end)

-- Глобальные горячие клавиши Windows 7 (#6, #86, #89)
UserInputService.InputBegan:Connect(function(inp, gp)
	if gp or not desktopContainer.Visible then
		return
	end
	if inp.KeyCode == Enum.KeyCode.F12 then
		local title = "Снимок экрана " .. fs:getFormattedClock("%H:%M:%S")
		local openList = {}
		for _, w in ipairs(wm:getOpenWindows()) do
			table.insert(openList, w.title)
		end
		fs:captureDesktopScreenshot(title, "Открытые окна: " .. (#openList > 0 and table.concat(openList, ", ") or "Чистый рабочий стол Aero"))
		SoundFX.playNotify()
		if shell and shell.showBalloon then
			shell:showBalloon("Снимок рабочего стола сохранён", "Нажмите Ножницы / Фотоальбом в меню Пуск для просмотра.")
		end
	elseif inp.KeyCode == Enum.KeyCode.LeftShift and UserInputService:IsKeyDown(Enum.KeyCode.LeftAlt) then
		fs.inputLang = (fs.inputLang == "RU") and "EN" or "RU"
		fs:emitChanged("lang")
		SoundFX.playClick()
	end
end)

-- Фоновая телеметрия железа: температура ЦП, обороты кулера, энергопотребление и звук HDD (#67, #68, #81)
task.spawn(function()
	while true do
		task.wait(4.0)
		if desktopContainer.Visible then
			local openN = #wm:getOpenWindows()
			local malN = #fs.malwareProcesses
			local planAdd = (fs.powerPlan == "Высокая производительность") and 8 or ((fs.powerPlan == "Экономия энергии") and -4 or 0)
			local targetTemp = math.clamp(37 + openN * 3 + malN * 14 + planAdd, 32, 99)
			fs.cpuTempC = math.floor(fs.cpuTempC + (targetTemp - fs.cpuTempC) * 0.45)
			fs.fanRpm = math.clamp(950 + (fs.cpuTempC - 35) * 42, 850, 3400)
			fs.powerWatts = math.clamp(95 + openN * 18 + malN * 55 + math.max(0, planAdd * 5), 75, 480)

			if fs.hddSoundsEnabled and (openN > 2 or malN > 0) and math.random() < 0.35 then
				SoundFX.playHDDSeek()
			end
			if fs.cpuTempC >= 85 and shell and shell.showBalloon then
				shell:showBalloon("Датчик перегрева ЦП (" .. tostring(fs.cpuTempC) .. " °C)!", "Откройте Диспетчер задач, снимите лишние процессы или продуйте кулер от пыли.")
			end
		end
	end
end)

-- Кнопка переключения между полноэкранным монитором и 3D-комнатой в Roblox
local inMonitorMode = true
local toggleRoomBtn = UIHelpers.createAeroButton(
	screenGui,
	"Отойти от ПК (3D Комната)",
	UDim2.fromOffset(208, 24),
	UDim2.new(0.5, -104, 0, 4),
	nil
)
toggleRoomBtn.ZIndex = 250
toggleRoomBtn.TextSize = 13
toggleRoomBtn.BackgroundTransparency = 0.22

local function setMonitorVisible(vis: boolean)
	inMonitorMode = vis
	monitorViewport.Visible = vis
	toggleRoomBtn.Text = vis and "Отойти от ПК (3D Комната)" or "Вернуться к монитору Windows 7"
end

toggleRoomBtn.Activated:Connect(function()
	setMonitorVisible(not inMonitorMode)
end)

-- Подключение к ProximityPrompt у 3D-компьютера на столе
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

-- Старт симулятора с аутентичной установки Windows 7 SP1
bootController:startFullSetup(false)
