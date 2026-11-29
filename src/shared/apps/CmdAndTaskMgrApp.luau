--!nonstrict
-- Системные утилиты Windows 7:
-- 1) Командная строка (cmd.exe)
-- 2) Диспетчер задач Windows (taskmgr.exe)
-- 3) Персонализация Aero (темы и обои)
-- 4) Антивирус KasperBlox 2012

local Config = require(script.Parent.Parent.Config)
local UIHelpers = require(script.Parent.Parent.UIHelpers)
local SoundFX = require(script.Parent.Parent.SoundFX)

local SysTools = {}

-- 1. КОМАНДНАЯ СТРОКА (cmd.exe)
function SysTools.openCmd(wm: any, fs: any, triggerBSOD: (() -> ())?)
	local existing = wm:getWindowByApp("cmd")
	if existing then
		wm:focusWindow(existing.id)
		return existing
	end

	local win = wm:createWindow({
		id = "app_cmd",
		appId = "cmd",
		title = "Администратор: C:\\Windows\\system32\\cmd.exe",
		iconType = "cmd",
		processName = "cmd.exe",
		width = 560,
		height = 350,
	})

	local root = win.content
	root.BackgroundColor3 = Color3.fromRGB(12, 12, 14)

	local textColor = Color3.fromRGB(224, 228, 232)

	local scroll = Instance.new("ScrollingFrame")
	scroll.Size = UDim2.new(1, 0, 1, -30)
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.CanvasSize = UDim2.new(0, 0, 0, 320)
	scroll.ScrollBarThickness = 8
	scroll.Parent = root

	local outputLbl = Instance.new("TextLabel")
	outputLbl.Size = UDim2.new(1, -20, 0, 300)
	outputLbl.Position = UDim2.fromOffset(8, 6)
	outputLbl.BackgroundTransparency = 1
	outputLbl.TextWrapped = true
	outputLbl.TextXAlignment = Enum.TextXAlignment.Left
	outputLbl.TextYAlignment = Enum.TextYAlignment.Top
	outputLbl.TextColor3 = textColor
	outputLbl.Font = Enum.Font.RobotoMono
	outputLbl.TextSize = 14
	outputLbl.Text = "Microsoft Windows [Version 6.1.7601]\n(c) Корпорация Майкрософт (Microsoft Corp.), 2009. Все права защищены.\nВведите 'help' для списка команд.\n"
	outputLbl.Parent = scroll

	local promptRow = Instance.new("Frame")
	promptRow.Size = UDim2.new(1, 0, 0, 30)
	promptRow.Position = UDim2.new(0, 0, 1, -30)
	promptRow.BackgroundColor3 = Color3.fromRGB(20, 20, 24)
	promptRow.BorderSizePixel = 0
	promptRow.Parent = root

	local prefix = Instance.new("TextLabel")
	prefix.Size = UDim2.fromOffset(122, 30)
	prefix.Position = UDim2.fromOffset(8, 0)
	prefix.BackgroundTransparency = 1
	prefix.Text = "C:\\Users\\" .. string.sub(fs.username, 1, 7) .. ">"
	prefix.TextXAlignment = Enum.TextXAlignment.Left
	prefix.TextColor3 = textColor
	prefix.Font = Enum.Font.RobotoMono
	prefix.TextSize = 14
	prefix.Parent = promptRow

	local cmdInput = Instance.new("TextBox")
	cmdInput.Size = UDim2.new(1, -138, 1, -4)
	cmdInput.Position = UDim2.fromOffset(132, 2)
	cmdInput.BackgroundTransparency = 1
	cmdInput.ClearTextOnFocus = false
	cmdInput.Text = ""
	cmdInput.PlaceholderText = "help, dir, color 0a, ping roblox.com, sfc /scannow..."
	cmdInput.PlaceholderColor3 = Color3.fromRGB(98, 104, 114)
	cmdInput.TextXAlignment = Enum.TextXAlignment.Left
	cmdInput.TextColor3 = textColor
	cmdInput.Font = Enum.Font.RobotoMono
	cmdInput.TextSize = 14
	cmdInput.Parent = promptRow

	local lines = {
		"Microsoft Windows [Version 6.1.7601]",
		"(c) Корпорация Майкрософт (Microsoft Corp.), 2009. Все права защищены.",
		"Введите 'help' для списка команд.",
	}

	local function appendLine(line: string)
		table.insert(lines, line)
		while #lines > 36 do
			table.remove(lines, 1)
		end
		outputLbl.Text = table.concat(lines, "\n")
		local h = math.max(300, #lines * 18 + 24)
		outputLbl.Size = UDim2.new(1, -20, 0, h)
		scroll.CanvasSize = UDim2.new(0, 0, 0, h)
		scroll.CanvasPosition = Vector2.new(0, math.max(0, h - 280))
	end

	local function runCommand(rawCmd: string)
		local trimmed = string.gsub(rawCmd, "^%s*(.-)%s*$", "%1")
		appendLine("")
		appendLine(prefix.Text .. " " .. trimmed)
		local lower = string.lower(trimmed)

		if lower == "" then
			return
		elseif lower == "help" then
			appendLine("Доступные команды:")
			appendLine("  help           - список всех команд")
			appendLine("  dir            - показать файлы рабочего стола и загрузок")
			appendLine("  ver            - версия операционной системы Windows 7")
			appendLine("  color 0a       - хакерский зелёный режим консоли")
			appendLine("  color 07       - стандартный цвет консоли")
			appendLine("  ipconfig       - сетевые настройки адаптера")
			appendLine("  ping roblox.com- проверка связи с сервером ROBLOX")
			appendLine("  sfc /scannow   - проверка целостности ОС и лечение WannaCry")
			appendLine("  cls            - очистить экран")
			appendLine("  bsod           - вызвать тестовый синий экран смерти")
		elseif lower == "cls" then
			lines = {}
			outputLbl.Text = ""
		elseif lower == "ver" then
			appendLine(Config.OSVersion)
		elseif lower == "color 0a" then
			textColor = Color3.fromRGB(48, 242, 86)
			outputLbl.TextColor3 = textColor
			prefix.TextColor3 = textColor
			cmdInput.TextColor3 = textColor
			appendLine("Режим матрицы активирован.")
		elseif lower == "color 07" then
			textColor = Color3.fromRGB(224, 228, 232)
			outputLbl.TextColor3 = textColor
			prefix.TextColor3 = textColor
			cmdInput.TextColor3 = textColor
		elseif lower == "dir" then
			appendLine(" Том в устройстве C имеет метку WINDOWS7_OS")
			for _, sc in ipairs(fs.desktopShortcuts) do
				appendLine("  <SHORTCUT>     " .. sc.title .. (sc.encryptedSuffix and ".WNCRY" or ".lnk"))
			end
			for _, dl in ipairs(fs.downloads) do
				appendLine("  <EXE>          " .. dl.fileName .. " (" .. dl.sizeText .. ")")
			end
		elseif lower == "ipconfig" then
			appendLine("Настройка протокола IP для Windows")
			appendLine("   IPv4-адрес. . . . . . . . . : 192.168.1.77")
			appendLine("   Маска подсети . . . . . . . : 255.255.255.0")
			appendLine("   Основной шлюз . . . . . . . : 192.168.1.1")
		elseif string.sub(lower, 1, 4) == "ping" then
			appendLine("Обмен пакетами с roblox.com [128.116.114.3] с 32 байтами данных:")
			appendLine("Ответ от 128.116.114.3: число байт=32 время=18мс TTL=56")
			appendLine("Ответ от 128.116.114.3: число байт=32 время=16мс TTL=56")
			appendLine("Пакетов: отправлено = 2, получено = 2, потеряно = 0 (0% потерь)")
		elseif lower == "sfc /scannow" or lower == "killswitch" then
			appendLine("Начато сканирование системы Windows 7...")
			if fs.isEncryptedByWannaCry then
				fs:cureWannaCry()
				local wc = wm:getWindowByApp("wannacry")
				if wc then
					wm:closeWindow(wc.id)
				end
				SoundFX.playSuccess()
				appendLine("Защита ресурсов Windows обнаружила и обезвредила учебный процесс Wana Decrypt0r 2.0!")
				appendLine("Все ярлыки и обои рабочего стола успешно расшифрованы!")
			else
				appendLine("Защита ресурсов Windows не обнаружила нарушений целостности.")
			end
		elseif lower == "bsod" then
			if triggerBSOD then
				triggerBSOD()
			end
		else
			appendLine("'" .. trimmed .. "' не является внутренней или внешней командой.")
		end
	end

	cmdInput.FocusLost:Connect(function(enterPressed)
		if enterPressed then
			local txt = cmdInput.Text
			cmdInput.Text = ""
			runCommand(txt)
		end
	end)

	win.runCmd = runCommand
	return win
end

-- 2. ДИСПЕТЧЕР ЗАДАЧ WINDOWS (taskmgr.exe)
function SysTools.openTaskManager(wm: any, fs: any)
	local existing = wm:getWindowByApp("taskmgr")
	if existing then
		wm:focusWindow(existing.id)
		return existing
	end

	local alive = true
	local win = wm:createWindow({
		id = "app_taskmgr",
		appId = "taskmgr",
		title = "Диспетчер задач Windows",
		iconType = "computer",
		processName = "taskmgr.exe",
		width = 430,
		height = 390,
		onClose = function()
			alive = false
		end,
	})

	local root = win.content
	root.BackgroundColor3 = Color3.fromRGB(240, 244, 250)

	local header = Instance.new("TextLabel")
	header.Size = UDim2.new(1, -24, 0, 26)
	header.Position = UDim2.fromOffset(12, 8)
	header.BackgroundTransparency = 1
	header.Text = "Запущенные процессы и приложения:"
	header.TextXAlignment = Enum.TextXAlignment.Left
	header.TextColor3 = Color3.fromRGB(22, 34, 52)
	header.Font = Enum.Font.SourceSansSemibold
	header.TextSize = 15
	header.Parent = root

	local listBox = Instance.new("ScrollingFrame")
	listBox.Size = UDim2.new(1, -24, 1, -124)
	listBox.Position = UDim2.fromOffset(12, 36)
	listBox.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	listBox.BorderSizePixel = 0
	listBox.CanvasSize = UDim2.new(0, 0, 0, 260)
	listBox.ScrollBarThickness = 8
	listBox.Parent = root
	UIHelpers.addStroke(listBox, Color3.fromRGB(162, 178, 198), 1)

	local selectedTarget: { kind: string, id: string }? = nil

	local perfBar = Instance.new("Frame")
	perfBar.Size = UDim2.new(1, -24, 0, 34)
	perfBar.Position = UDim2.new(0, 12, 1, -80)
	perfBar.BackgroundColor3 = Color3.fromRGB(18, 26, 20)
	perfBar.BorderSizePixel = 0
	perfBar.Parent = root
	UIHelpers.addCorner(perfBar, 3)

	local perfLbl = Instance.new("TextLabel")
	perfLbl.Size = UDim2.new(1, -16, 1, 0)
	perfLbl.Position = UDim2.fromOffset(8, 0)
	perfLbl.BackgroundTransparency = 1
	perfLbl.Text = "Загрузка ЦП: 14%   |   Физическая память: 1.42 ГБ / 4.00 ГБ"
	perfLbl.TextXAlignment = Enum.TextXAlignment.Left
	perfLbl.TextColor3 = Color3.fromRGB(64, 238, 92)
	perfLbl.Font = Enum.Font.RobotoMono
	perfLbl.TextSize = 12
	perfLbl.Parent = perfBar

	local function refreshList()
		if not alive or not listBox.Parent then
			return
		end
		for _, ch in ipairs(listBox:GetChildren()) do
			if not ch:IsA("UIStroke") then
				ch:Destroy()
			end
		end

		local entries = {
			{ kind = "sys", id = "dwm", name = "dwm.exe (Диспетчер окон Aero)", mem = "28 420 КБ" },
			{ kind = "sys", id = "explorer", name = "explorer.exe (Проводник Windows)", mem = "41 180 КБ" },
		}

		if fs.isEncryptedByWannaCry then
			table.insert(entries, 1, {
				kind = "wannacry",
				id = "wannacry",
				name = "⚠️ wannacry_sim.exe (Учебный шифровальщик)",
				mem = "66 600 КБ",
				danger = true,
			})
		end

		for _, w in ipairs(wm:getOpenWindows()) do
			if w.id ~= win.id then
				table.insert(entries, {
					kind = "win",
					id = w.id,
					name = w.processName .. " — " .. w.title,
					mem = tostring(18 + (#w.title * 2)) .. " 512 КБ",
				})
			end
		end

		for idx, e in ipairs(entries) do
			local isSel = selectedTarget and selectedTarget.id == e.id
			local row = Instance.new("TextButton")
			row.Size = UDim2.new(1, -12, 0, 26)
			row.Position = UDim2.fromOffset(6, 4 + (idx - 1) * 28)
			row.BackgroundColor3 = isSel and Color3.fromRGB(190, 224, 255)
				or (e.danger and Color3.fromRGB(255, 228, 228) or Color3.fromRGB(255, 255, 255))
			row.BorderSizePixel = 0
			row.AutoButtonColor = false
			row.Text = "  " .. e.name
			row.TextXAlignment = Enum.TextXAlignment.Left
			row.TextColor3 = e.danger and Color3.fromRGB(178, 18, 18) or Color3.fromRGB(22, 30, 44)
			row.Font = Enum.Font.SourceSans
			row.TextSize = 14
			row.TextTruncate = Enum.TextTruncate.AtEnd
			row.Parent = listBox

			row.Activated:Connect(function()
				SoundFX.playClick()
				selectedTarget = { kind = e.kind, id = e.id }
				refreshList()
			end)
		end
		listBox.CanvasSize = UDim2.new(0, 0, 0, math.max(220, #entries * 28 + 12))
	end

	UIHelpers.createAeroButton(root, "Снять задачу", UDim2.fromOffset(122, 28), UDim2.new(1, -134, 1, -38), function()
		if not selectedTarget then
			return
		end
		if selectedTarget.kind == "wannacry" then
			fs:cureWannaCry()
			local wc = wm:getWindowByApp("wannacry")
			if wc then
				wm:closeWindow(wc.id)
			end
			SoundFX.playSuccess()
		elseif selectedTarget.kind == "win" then
			wm:closeWindow(selectedTarget.id)
		else
			SoundFX.playError()
		end
		selectedTarget = nil
		refreshList()
	end)

	wm:onChanged(refreshList)
	refreshList()

	task.spawn(function()
		while alive and win.frame and win.frame.Parent do
			local cpu = fs.isEncryptedByWannaCry and math.random(78, 99) or math.random(6, 28)
			local ram = string.format("%.2f", 1.15 + #wm:getOpenWindows() * 0.18)
			perfLbl.Text = string.format("Загрузка ЦП: %d%%   |   Память: %s ГБ / 4.00 ГБ", cpu, ram)
			task.wait(1.2)
		end
	end)

	return win
end

-- 3. ПЕРСОНАЛИЗАЦИЯ WINDOWS 7 (Темы Aero и обои)
function SysTools.openPersonalization(wm: any, fs: any)
	local existing = wm:getWindowByApp("personalize")
	if existing then
		wm:focusWindow(existing.id)
		return existing
	end

	local win = wm:createWindow({
		id = "app_personalize",
		appId = "personalize",
		title = "Персонализация — Панель управления",
		iconType = "paint",
		processName = "control.exe",
		width = 520,
		height = 350,
	})

	local root = win.content
	root.BackgroundColor3 = Color3.fromRGB(255, 255, 255)

	local h = Instance.new("TextLabel")
	h.Size = UDim2.new(1, -32, 0, 30)
	h.Position = UDim2.fromOffset(16, 12)
	h.BackgroundTransparency = 1
	h.Text = "Изменение изображения и звука на компьютере"
	h.TextXAlignment = Enum.TextXAlignment.Left
	h.TextColor3 = Color3.fromRGB(0, 51, 153)
	h.Font = Enum.Font.SourceSans
	h.TextSize = 19
	h.Parent = root

	local sub = Instance.new("TextLabel")
	sub.Size = UDim2.new(1, -32, 0, 22)
	sub.Position = UDim2.fromOffset(16, 42)
	sub.BackgroundTransparency = 1
	sub.Text = "Темы Aero (нажмите на тему, чтобы мгновенно переключить оформление Windows 7):"
	sub.TextXAlignment = Enum.TextXAlignment.Left
	sub.TextColor3 = Color3.fromRGB(68, 78, 94)
	sub.Font = Enum.Font.SourceSans
	sub.TextSize = 14
	sub.Parent = root

	local order = { "AeroBlue", "ArchitectureDark", "NatureGreen", "RubySunset" }
	for idx, tid in ipairs(order) do
		local th = Config.Themes[tid]
		local card = Instance.new("TextButton")
		card.Size = UDim2.fromOffset(224, 86)
		card.Position = UDim2.fromOffset(16 + ((idx - 1) % 2) * 240, 74 + math.floor((idx - 1) / 2) * 98)
		card.BackgroundColor3 = th.wallpaperMid
		card.BorderSizePixel = 0
		card.Text = ""
		card.Parent = root
		UIHelpers.addCorner(card, 6)
		UIHelpers.addGradient(card, th.wallpaperTop, th.wallpaperBottom, 125, th.wallpaperMid)
		UIHelpers.addStroke(card, th.windowFrameActive, 2)

		UIHelpers.createWin7Flag(card, UDim2.fromOffset(34, 32), UDim2.fromOffset(32, 34), Vector2.new(0.5, 0.5))

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -64, 0, 44)
		lbl.Position = UDim2.fromOffset(58, 14)
		lbl.BackgroundTransparency = 1
		lbl.TextWrapped = true
		lbl.Text = th.name
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
		lbl.Font = Enum.Font.SourceSansSemibold
		lbl.TextSize = 16
		lbl.Parent = card

		card.Activated:Connect(function()
			SoundFX.playNavigate()
			fs:setTheme(tid)
		end)
	end

	UIHelpers.createAeroButton(root, "Сбросить рисунок Paint с обоев", UDim2.fromOffset(220, 28), UDim2.fromOffset(16, 276), function()
		fs:clearCustomWallpaper()
	end).TextSize = 14

	return win
end

-- 4. АНТИВИРУС KASPERBLOX 2012
function SysTools.openAntivirus(wm: any, fs: any)
	local existing = wm:getWindowByApp("kasperblox")
	if existing then
		wm:focusWindow(existing.id)
		return existing
	end

	local win = wm:createWindow({
		id = "app_kasperblox",
		appId = "kasperblox",
		title = "KasperBlox Internet Security 2012",
		iconType = "shield",
		processName = "avp.exe",
		width = 470,
		height = 320,
	})

	local root = win.content
	root.BackgroundColor3 = Color3.fromRGB(242, 248, 246)

	local banner = Instance.new("Frame")
	banner.Size = UDim2.new(1, 0, 0, 78)
	banner.BackgroundColor3 = fs.isEncryptedByWannaCry and Color3.fromRGB(178, 28, 32) or Color3.fromRGB(12, 136, 94)
	banner.BorderSizePixel = 0
	banner.Parent = root

	local statusTitle = Instance.new("TextLabel")
	statusTitle.Size = UDim2.new(1, -30, 0, 32)
	statusTitle.Position = UDim2.fromOffset(16, 12)
	statusTitle.BackgroundTransparency = 1
	statusTitle.Text = fs.isEncryptedByWannaCry and "⚠️ ОБНАРУЖЕНА УГРОЗА: Wana Decrypt0r 2.0!"
		or "✓ Безопасность компьютера под защитой"
	statusTitle.TextXAlignment = Enum.TextXAlignment.Left
	statusTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
	statusTitle.Font = Enum.Font.SourceSansBold
	statusTitle.TextSize = 20
	statusTitle.Parent = banner

	local subTitle = Instance.new("TextLabel")
	subTitle.Size = UDim2.new(1, -30, 0, 22)
	subTitle.Position = UDim2.fromOffset(16, 44)
	subTitle.BackgroundTransparency = 1
	subTitle.Text = "Антивирусные базы актуальны  •  Эвристический модуль активен"
	subTitle.TextXAlignment = Enum.TextXAlignment.Left
	subTitle.TextColor3 = Color3.fromRGB(220, 252, 238)
	subTitle.Font = Enum.Font.SourceSans
	subTitle.TextSize = 14
	subTitle.Parent = banner

	local logLbl = Instance.new("TextLabel")
	logLbl.Size = UDim2.new(1, -32, 0, 110)
	logLbl.Position = UDim2.fromOffset(16, 94)
	logLbl.BackgroundTransparency = 1
	logLbl.TextWrapped = true
	logLbl.TextXAlignment = Enum.TextXAlignment.Left
	logLbl.TextYAlignment = Enum.TextYAlignment.Top
	logLbl.Text = "Готов к проверке диска C:\\, папки Загрузки и оперативной памяти."
	logLbl.TextColor3 = Color3.fromRGB(32, 46, 42)
	logLbl.Font = Enum.Font.SourceSans
	logLbl.TextSize = 15
	logLbl.Parent = root

	UIHelpers.createAeroButton(root, "🔍 Быстрая проверка и лечение ПК", UDim2.fromOffset(250, 36), UDim2.fromOffset(16, 224), function()
		logLbl.Text = "Проверка C:\\Windows\\System32... Чисто.\nПроверка C:\\Users\\Downloads..."
		task.spawn(function()
			task.wait(0.45)
			if fs.isEncryptedByWannaCry then
				fs:cureWannaCry()
				local wc = wm:getWindowByApp("wannacry")
				if wc then
					wm:closeWindow(wc.id)
				end
				banner.BackgroundColor3 = Color3.fromRGB(12, 136, 94)
				statusTitle.Text = "✓ Угроза WannaCry обезврежена! Файлы расшифрованы!"
				logLbl.Text = "✓ Учебный шифровальщик Trojan-Ransom.Win32.WannaCry удалён.\n✓ Все ярлыки рабочего стола и обои Windows 7 восстановлены!"
				SoundFX.playSuccess()
			else
				banner.BackgroundColor3 = Color3.fromRGB(12, 136, 94)
				statusTitle.Text = "✓ Угроз не обнаружено"
				logLbl.Text = "Проверено объектов: 1 428. Активных шифровальщиков не найдено."
				SoundFX.playSuccess()
			end
		end)
	end).TextSize = 15

	return win
end

return SysTools
