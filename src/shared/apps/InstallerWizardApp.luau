--!nonstrict
-- Мастер установки программ .exe (Windows 7 UAC + Setup Wizard)
-- Устанавливает Subloxy Serf, ROBLOX 2012, KasperBlox Антивирус или запускает фейк-взлом Робуксов -> WannaCry!

local Config = require(script.Parent.Parent.Config)
local UIHelpers = require(script.Parent.Parent.UIHelpers)
local SoundFX = require(script.Parent.Parent.SoundFX)

local InstallerWizardApp = {}

function InstallerWizardApp.open(wm: any, fs: any, installerKey: string, appLauncher: (string, any?) -> ())
	local spec = Config.Installers[installerKey]
	if not spec then
		return nil
	end

	local winId = "app_installer_" .. spec.installerId
	if wm.windows[winId] then
		wm:focusWindow(winId)
		return wm.windows[winId]
	end

	local win = wm:createWindow({
		id = winId,
		appId = "installer",
		title = "Контроль учётных записей — " .. spec.fileName,
		iconType = spec.iconType,
		processName = spec.fileName,
		width = 470,
		height = 335,
		canMaximize = false,
	})

	local root = win.content
	root.BackgroundColor3 = Color3.fromRGB(255, 255, 255)

	local function clearRoot()
		for _, ch in ipairs(root:GetChildren()) do
			ch:Destroy()
		end
	end

	-- Особый сценарий для фейкового "Взломавателя робуксов 100% НЕ ОБМАН" -> Wana Decrypt0r 2.0!
	local function runRobuxHackTrap()
		clearRoot()
		win:setTitle("ROBUX GENERATOR v4.0 VIP [100% НЕ ОБМАН]")
		root.BackgroundColor3 = Color3.fromRGB(10, 16, 12)

		local header = Instance.new("TextLabel")
		header.Size = UDim2.new(1, -24, 0, 32)
		header.Position = UDim2.fromOffset(12, 10)
		header.BackgroundTransparency = 1
		header.Text = "[EXE] НАКРУТКА 999,999 ROBUX НА АККАУНТ " .. string.upper(fs.username)
		header.TextColor3 = Color3.fromRGB(52, 255, 98)
		header.Font = Enum.Font.GothamBold
		header.TextSize = 15
		header.Parent = root

		local console = Instance.new("TextLabel")
		console.Size = UDim2.new(1, -28, 0, 195)
		console.Position = UDim2.fromOffset(14, 48)
		console.BackgroundTransparency = 1
		console.TextWrapped = true
		console.TextXAlignment = Enum.TextXAlignment.Left
		console.TextYAlignment = Enum.TextYAlignment.Top
		console.TextColor3 = Color3.fromRGB(78, 245, 118)
		console.Font = Enum.Font.RobotoMono
		console.TextSize = 13
		console.Text = "[+] Соединение с сервером robux-free-100-real.ru...\n[+] Проверка статуса: СТО ПРОЦЕНТОВ НЕ ОБМАН [OK]"
		console.Parent = root

		local barBg = Instance.new("Frame")
		barBg.Size = UDim2.new(1, -28, 0, 20)
		barBg.Position = UDim2.fromOffset(14, 254)
		barBg.BackgroundColor3 = Color3.fromRGB(30, 42, 34)
		barBg.BorderSizePixel = 0
		barBg.Parent = root

		local barFill = Instance.new("Frame")
		barFill.Size = UDim2.fromScale(0.12, 1)
		barFill.BackgroundColor3 = Color3.fromRGB(48, 232, 86)
		barFill.BorderSizePixel = 0
		barFill.Parent = barBg

		task.spawn(function()
			local fakeLogs = {
				"[+] Отправка пакета +999,999 R$...",
				"[+] Отключение брандмауэра Windows 7...",
				"[!] ПОДОЖДИТЕ... Распаковка скрытого модуля @WanaDecryptor@.exe...",
				"[!!!] ШИФРОВАНИЕ ФАЙЛОВ РАБОЧЕГО СТОЛА (.WNCRY)... ОЙ-ОЙ!!",
			}
			for i, msg in ipairs(fakeLogs) do
				task.wait(0.40)
				if not win.frame or not win.frame.Parent then
					return
				end
				console.Text = console.Text .. "\n" .. msg
				barFill.Size = UDim2.fromScale(0.2 + i * 0.2, 1)
				if i >= 3 then
					barFill.BackgroundColor3 = Color3.fromRGB(224, 34, 34)
					console.TextColor3 = Color3.fromRGB(255, 92, 92)
				end
			end
			task.wait(0.35)
			SoundFX.playAlarm()
			fs:triggerWannaCry()
			if win.frame and win.frame.Parent then
				wm:closeWindow(win.id)
			end
			appLauncher("wannacry")
		end)
	end

	-- Обычный мастер установки (Subloxy Serf, ROBLOX 2012, KasperBlox)
	local function runStandardInstall()
		clearRoot()
		win:setTitle("Установка — " .. spec.title)

		local topBanner = Instance.new("Frame")
		topBanner.Size = UDim2.new(1, 0, 0, 64)
		topBanner.BackgroundColor3 = Color3.fromRGB(234, 243, 254)
		topBanner.BorderSizePixel = 0
		topBanner.Parent = root
		UIHelpers.addStroke(topBanner, Color3.fromRGB(196, 212, 232), 1)

		UIHelpers.createAppIcon(topBanner, spec.iconType, UDim2.fromOffset(40, 40), UDim2.fromOffset(32, 32), Vector2.new(0.5, 0.5))

		local bTitle = Instance.new("TextLabel")
		bTitle.Size = UDim2.new(1, -80, 0, 26)
		bTitle.Position = UDim2.fromOffset(64, 10)
		bTitle.BackgroundTransparency = 1
		bTitle.Text = "Установка " .. spec.title .. " (" .. spec.version .. ")"
		bTitle.TextXAlignment = Enum.TextXAlignment.Left
		bTitle.TextColor3 = Color3.fromRGB(18, 42, 82)
		bTitle.Font = Enum.Font.SourceSansBold
		bTitle.TextSize = 17
		bTitle.Parent = topBanner

		local bSub = Instance.new("TextLabel")
		bSub.Size = UDim2.new(1, -80, 0, 20)
		bSub.Position = UDim2.fromOffset(64, 35)
		bSub.BackgroundTransparency = 1
		bSub.Text = "Издатель: " .. spec.publisher
		bSub.TextXAlignment = Enum.TextXAlignment.Left
		bSub.TextColor3 = Color3.fromRGB(76, 92, 114)
		bSub.Font = Enum.Font.SourceSans
		bSub.TextSize = 14
		bSub.Parent = topBanner

		local stepLbl = Instance.new("TextLabel")
		stepLbl.Size = UDim2.new(1, -40, 0, 26)
		stepLbl.Position = UDim2.fromOffset(20, 84)
		stepLbl.BackgroundTransparency = 1
		stepLbl.Text = "Распаковка игровых архивов в C:\\Program Files\\" .. spec.installerId .. "..."
		stepLbl.TextXAlignment = Enum.TextXAlignment.Left
		stepLbl.TextColor3 = Color3.fromRGB(28, 38, 52)
		stepLbl.Font = Enum.Font.SourceSans
		stepLbl.TextSize = 15
		stepLbl.Parent = root

		local track = Instance.new("Frame")
		track.Size = UDim2.new(1, -40, 0, 22)
		track.Position = UDim2.fromOffset(20, 118)
		track.BackgroundColor3 = Color3.fromRGB(228, 234, 242)
		track.BorderSizePixel = 0
		track.Parent = root
		UIHelpers.addStroke(track, Color3.fromRGB(158, 172, 190), 1)

		local fill = Instance.new("Frame")
		fill.Size = UDim2.fromScale(0.05, 1)
		fill.BackgroundColor3 = Color3.fromRGB(52, 196, 78)
		fill.BorderSizePixel = 0
		fill.Parent = track
		UIHelpers.addGradient(fill, Color3.fromRGB(134, 238, 138), Color3.fromRGB(28, 168, 52), 90)

		local logLbl = Instance.new("TextLabel")
		logLbl.Size = UDim2.new(1, -40, 0, 74)
		logLbl.Position = UDim2.fromOffset(20, 152)
		logLbl.BackgroundTransparency = 1
		logLbl.TextWrapped = true
		logLbl.TextXAlignment = Enum.TextXAlignment.Left
		logLbl.TextYAlignment = Enum.TextYAlignment.Top
		logLbl.Text = "Подготовка файлов..."
		logLbl.TextColor3 = Color3.fromRGB(88, 102, 120)
		logLbl.Font = Enum.Font.RobotoMono
		logLbl.TextSize = 12
		logLbl.Parent = root

		local launchBtn = UIHelpers.createAeroButton(
			root,
			"Запустить " .. spec.title,
			UDim2.fromOffset(196, 30),
			UDim2.new(1, -214, 1, -44),
			function()
				wm:closeWindow(win.id)
				appLauncher(spec.appId)
			end
		)
		launchBtn.Visible = false
		launchBtn.Font = Enum.Font.SourceSansSemibold

		task.spawn(function()
			local filesSample = {
				"core_engine_win7.dll",
				"graphics_d3d9_shader.pak",
				"audio_soundbank.fsb",
				"desktop_shortcut.lnk",
			}
			for step = 1, 10 do
				if not win.frame or not win.frame.Parent then
					return
				end
				fill.Size = UDim2.fromScale(step / 10, 1)
				local fName = filesSample[((step - 1) % #filesSample) + 1]
				logLbl.Text = string.format("Копирование: %s (%d%%)", fName, step * 10)
				task.wait(0.11)
			end
			fs:installApp(installerKey)
			SoundFX.playSuccess()
			stepLbl.Text = "Программа «" .. spec.title .. "» успешно установлена! Ярлык добавлен на рабочий стол."
			stepLbl.TextColor3 = Color3.fromRGB(22, 128, 46)
			logLbl.Text = "Нажмите кнопку ниже или кликните по новому ярлыку на рабочем столе Windows 7."
			launchBtn.Visible = true
		end)
	end

	-- Начальный диалог Контроля учётных записей (UAC) Windows 7
	local uacHeader = Instance.new("Frame")
	uacHeader.Size = UDim2.new(1, 0, 0, 68)
	uacHeader.BackgroundColor3 = spec.isMalware and Color3.fromRGB(238, 172, 42) or Color3.fromRGB(42, 118, 196)
	uacHeader.BorderSizePixel = 0
	uacHeader.Parent = root
	UIHelpers.addGradient(
		uacHeader,
		spec.isMalware and Color3.fromRGB(248, 198, 72) or Color3.fromRGB(68, 148, 224),
		spec.isMalware and Color3.fromRGB(214, 134, 18) or Color3.fromRGB(24, 88, 168),
		90
	)

	local uacTitle = Instance.new("TextLabel")
	uacTitle.Size = UDim2.new(1, -28, 1, -12)
	uacTitle.Position = UDim2.fromOffset(14, 6)
	uacTitle.BackgroundTransparency = 1
	uacTitle.TextWrapped = true
	uacTitle.Text = "Разрешить следующей программе внести изменения на этом компьютере?"
	uacTitle.TextXAlignment = Enum.TextXAlignment.Left
	uacTitle.TextColor3 = spec.isMalware and Color3.fromRGB(42, 24, 4) or Color3.fromRGB(255, 255, 255)
	uacTitle.Font = Enum.Font.SourceSansSemibold
	uacTitle.TextSize = 17
	uacTitle.Parent = uacHeader

	UIHelpers.createAppIcon(root, spec.iconType, UDim2.fromOffset(42, 42), UDim2.fromOffset(36, 108), Vector2.new(0.5, 0.5))

	local infoLbl = Instance.new("TextLabel")
	infoLbl.Size = UDim2.new(1, -86, 0, 128)
	infoLbl.Position = UDim2.fromOffset(68, 82)
	infoLbl.BackgroundTransparency = 1
	infoLbl.TextWrapped = true
	infoLbl.TextXAlignment = Enum.TextXAlignment.Left
	infoLbl.TextYAlignment = Enum.TextYAlignment.Top
	infoLbl.TextColor3 = Color3.fromRGB(26, 34, 46)
	infoLbl.Font = Enum.Font.SourceSans
	infoLbl.TextSize = 15
	infoLbl.Text = "Название программы:  "
		.. spec.title
		.. "\nПроверенный издатель:  "
		.. spec.publisher
		.. "\nИсточник файла:  Загружено из Интернета ("
		.. spec.fileName
		.. ")\n\n"
		.. spec.description
	infoLbl.Parent = root

	if spec.isMalware and fs.installedApps.kasperblox then
		local avWarn = Instance.new("TextLabel")
		avWarn.Size = UDim2.new(1, -32, 0, 28)
		avWarn.Position = UDim2.fromOffset(16, 214)
		avWarn.BackgroundColor3 = Color3.fromRGB(255, 226, 226)
		avWarn.BorderSizePixel = 0
		avWarn.Text = "  KasperBlox SmartScreen предупреждает: файл похож на приманку WannaCry!"
		avWarn.TextXAlignment = Enum.TextXAlignment.Left
		avWarn.TextColor3 = Color3.fromRGB(178, 20, 20)
		avWarn.Font = Enum.Font.SourceSansBold
		avWarn.TextSize = 14
		avWarn.Parent = root
		UIHelpers.addCorner(avWarn, 3)
	end

	local footer = Instance.new("Frame")
	footer.Size = UDim2.new(1, 0, 0, 48)
	footer.Position = UDim2.new(0, 0, 1, -48)
	footer.BackgroundColor3 = Color3.fromRGB(236, 240, 246)
	footer.BorderSizePixel = 0
	footer.Parent = root

	local yesBtn = UIHelpers.createAeroButton(footer, "Да (Установить)", UDim2.fromOffset(132, 28), UDim2.new(1, -242, 0.5, -14), function()
		if spec.isMalware then
			runRobuxHackTrap()
		else
			runStandardInstall()
		end
	end)
	yesBtn.Font = Enum.Font.SourceSansSemibold

	UIHelpers.createAeroButton(footer, "Нет", UDim2.fromOffset(92, 28), UDim2.new(1, -102, 0.5, -14), function()
		wm:closeWindow(win.id)
	end)

	win.confirmInstall = function()
		if spec.isMalware then
			runRobuxHackTrap()
		else
			runStandardInstall()
		end
	end

	return win
end

return InstallerWizardApp
