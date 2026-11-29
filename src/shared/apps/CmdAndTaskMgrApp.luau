--!nonstrict
-- Системные и административные утилиты Windows 7:
-- 1. Командная строка cmd.exe с секретными командами (#28, #98)
-- 2. Редактор системного реестра regedit.exe (#28)
-- 3. Диспетчер задач Windows с процессами, мини-игрой «Удали вирус по процессам» и датчиками ЦП/°C (#11, #55, #67, #68)
-- 4. Антивирус KasperBlox Internet Security 2012 с Карантином (#39)

local Config = require(script.Parent.Parent.Config)
local UIHelpers = require(script.Parent.Parent.UIHelpers)
local SoundFX = require(script.Parent.Parent.SoundFX)

local SysTools = {}

-- 1. КОМАНДНАЯ СТРОКА CMD.EXE (#28, #98)
function SysTools.openCmd(wm: any, fs: any, onTriggerBSOD: (() -> ())?)
	local existing = wm:getWindowByApp("cmd")
	if existing then
		wm:focusWindow(existing.id)
		return existing
	end

	local win = wm:createWindow({
		id = "app_cmd",
		appId = "cmd",
		title = "Администратор: C:\\Windows\\System32\\cmd.exe",
		iconType = "cmd",
		width = 646,
		height = 398,
		processName = "cmd.exe",
	})

	local root = win.content
	root.BackgroundColor3 = Color3.fromRGB(12, 12, 14)

	local outScroll = Instance.new("ScrollingFrame")
	outScroll.Size = UDim2.new(1, -16, 1, -44)
	outScroll.Position = UDim2.fromOffset(8, 6)
	outScroll.BackgroundTransparency = 1
	outScroll.BorderSizePixel = 0
	outScroll.ScrollBarThickness = 8
	outScroll.Parent = root

	local outLabel = Instance.new("TextLabel")
	outLabel.Size = UDim2.new(1, -12, 0, 240)
	outLabel.BackgroundTransparency = 1
	outLabel.TextWrapped = true
	outLabel.TextXAlignment = Enum.TextXAlignment.Left
	outLabel.TextYAlignment = Enum.TextYAlignment.Top
	outLabel.Font = Enum.Font.RobotoMono
	outLabel.TextSize = 14
	outLabel.TextColor3 = Color3.fromRGB(204, 204, 204)
	outLabel.Text = "Microsoft Windows [Version 6.1.7601]\n(c) Корпорация Майкрософт (Microsoft Corp.), 2009. Все права защищены.\nВведите 'help' для списка команд (есть и секретные пасхальные команды).\n"
	outLabel.Parent = outScroll

	local lines = { outLabel.Text }

	local function appendOut(txt: string)
		table.insert(lines, txt)
		if #lines > 36 then
			table.remove(lines, 1)
		end
		local joined = table.concat(lines, "\n")
		outLabel.Text = joined
		local estH = math.max(300, (#lines + 6) * 20)
		outLabel.Size = UDim2.new(1, -12, 0, estH)
		outScroll.CanvasSize = UDim2.fromOffset(0, estH)
		outScroll.CanvasPosition = Vector2.new(0, math.max(0, estH - 320))
	end

	local promptRow = Instance.new("Frame")
	promptRow.Size = UDim2.new(1, -16, 0, 28)
	promptRow.Position = UDim2.new(0, 8, 1, -34)
	promptRow.BackgroundColor3 = Color3.fromRGB(22, 22, 26)
	promptRow.BorderSizePixel = 0
	promptRow.Parent = root
	UIHelpers.addCorner(promptRow, 3)

	local prefix = Instance.new("TextLabel")
	prefix.Size = UDim2.fromOffset(116, 28)
	prefix.BackgroundTransparency = 1
	prefix.Text = " C:\\Users\\Admin>"
	prefix.TextXAlignment = Enum.TextXAlignment.Left
	prefix.TextColor3 = Color3.fromRGB(204, 204, 204)
	prefix.Font = Enum.Font.RobotoMono
	prefix.TextSize = 13
	prefix.Parent = promptRow

	local cmdInput = Instance.new("TextBox")
	cmdInput.Size = UDim2.new(1, -194, 1, 0)
	cmdInput.Position = UDim2.fromOffset(118, 0)
	cmdInput.BackgroundTransparency = 1
	cmdInput.ClearTextOnFocus = false
	cmdInput.Text = ""
	cmdInput.PlaceholderText = "help | sfc /scannow | tasklist | matrix | coffee..."
	cmdInput.TextXAlignment = Enum.TextXAlignment.Left
	cmdInput.TextColor3 = Color3.fromRGB(244, 244, 244)
	cmdInput.Font = Enum.Font.RobotoMono
	cmdInput.TextSize = 14
	cmdInput.Parent = promptRow

	local function runCommand(rawCmd: string)
		local cmd = string.gsub(rawCmd, "^%s*(.-)%s*$", "%1")
		if #cmd == 0 then
			return
		end
		appendOut("C:\\Users\\" .. fs.username .. ">" .. cmd)
		local low = string.lower(cmd)

		if low == "help" then
			appendOut(
				"Системные команды:\n"
					.. "  ver            - Версия операционной системы\n"
					.. "  dir / tree     - Просмотр каталога и дерева папок\n"
					.. "  ipconfig       - Конфигурация сетевого интерфейса\n"
					.. "  ping           - Проверка сетевой задержки\n"
					.. "  tasklist       - Список активных процессов\n"
					.. "  chkdsk         - Проверка файловой системы NTFS\n"
					.. "  sfc /scannow   - Проверка целостности и лечение вирусов\n"
					.. "  color 0a / 07  - Зелёный хакерский / классический цвет\n"
					.. "  cls            - Очистка экрана\n"
					.. "Секретные команды: matrix, coffee, win7beta, starwars, bsod"
			)
		elseif low == "cls" then
			lines = {}
			outLabel.Text = ""
		elseif low == "ver" then
			appendOut(Config.OSVersion .. " [" .. Config.BuildNumber .. "]")
		elseif low == "dir" then
			local out = { " Том в устройстве C не имеет метки.\n Содержимое папки C:\\Users\\" .. fs.username }
			for _, d in ipairs(fs.documents) do
				table.insert(out, "  <FILE>         " .. d.name)
			end
			for _, dl in ipairs(fs.downloads) do
				table.insert(out, "  <EXE>          " .. dl.fileName .. " (" .. dl.sizeText .. ")")
			end
			appendOut(table.concat(out, "\n"))
		elseif low == "tree" then
			appendOut("C:\\\n├── Windows\n│   ├── System32\n│   └── Explorer.exe\n├── Program Files\n│   └── Internet Explorer\n└── Users\\" .. fs.username .. "\n    ├── Desktop\n    ├── Documents\n    └── Downloads")
		elseif low == "tasklist" then
			local rows = { "Имя образа                     PID   Память\n========================= ======== ============" }
			table.insert(rows, "System                           4      284 КБ")
			table.insert(rows, "dwm.exe                        612   28 420 КБ")
			table.insert(rows, "explorer.exe                   940   34 110 КБ")
			for idx, w in ipairs(wm:getOpenWindows()) do
				table.insert(rows, string.format("%-25s %8d   41 200 КБ", w.processName, 1400 + idx * 84))
			end
			for idx, mp in ipairs(fs.malwareProcesses) do
				table.insert(rows, string.format("%-25s %8d  145 800 КБ [!]", mp.name, 6600 + idx * 13))
			end
			appendOut(table.concat(rows, "\n"))
		elseif low == "chkdsk" then
			SoundFX.playHDDSeek()
			appendOut("Тип файловой системы: NTFS.\nПроверка файлов (этап 1 из 3)... Завершено.\nWindows проверила файловую систему и не обнаружила повреждений.")
		elseif string.sub(low, 1, 8) == "ipconfig" then
			appendOut("Настройка протокола IP для Windows\nEthernet adapter Локальная сеть WORKGROUP:\n   IPv4-адрес. . . . . . . . . : 192.168.1.42\n   Маска подсети . . . . . . . : 255.255.255.0\n   Основной шлюз . . . . . . . : 192.168.1.1")
		elseif string.sub(low, 1, 4) == "ping" then
			appendOut("Обмен пакетами с 8.8.8.8 по с 32 байтами данных:\nОтвет от 8.8.8.8: число байт=32 время=14мс TTL=57\nОтвет от 8.8.8.8: число байт=32 время=13мс TTL=57\nПакетов: отправлено = 2, получено = 2, потеряно = 0")
		elseif low == "color 0a" or low == "matrix" then
			outLabel.TextColor3 = Color3.fromRGB(58, 245, 92)
			prefix.TextColor3 = Color3.fromRGB(58, 245, 92)
			fs:unlockAchievement("cmd_secret")
			if low == "matrix" then
				appendOut("Wake up, Neo...\n01010111 01001001 01001110 01000100 01001111 01010111 01010011 00110111\nFollow the white rabbit.")
			end
		elseif low == "color 07" then
			outLabel.TextColor3 = Color3.fromRGB(204, 204, 204)
			prefix.TextColor3 = Color3.fromRGB(204, 204, 204)
		elseif low == "coffee" then
			fs:unlockAchievement("cmd_secret")
			appendOut("   ( (\n    ) )\n  ........\n  |      |]  Чайник закипел! Кофе для системного администратора готов.\n  \\      /\n   `----'")
		elseif low == "win7beta" then
			fs:unlockAchievement("cmd_secret")
			appendOut("Пасхалка сборки 7000 Beta (2009): Send Feedback | Сиамская рыбка Бетта на обоях!")
		elseif low == "starwars" then
			fs:unlockAchievement("cmd_secret")
			appendOut("Telnet towel.blinkenlights.nl...\nДавным-давно в далёкой-далёкой локальной сети 100 Мбит/с...")
		elseif low == "sfc /scannow" or low == "decrypt" then
			if fs.isEncryptedByWannaCry or #fs.malwareProcesses > 0 then
				fs:cureWannaCry()
				while #fs.malwareProcesses > 0 do
					fs:killMalwareProcess(fs.malwareProcesses[1].name)
				end
				local wcWin = wm:getWindowByApp("wannacry")
				if wcWin then
					wm:closeWindow(wcWin.id)
				end
				SoundFX.playSuccess()
				appendOut("Защита ресурсов Windows обнаружила вредоносные изменения и успешно восстановила все системные файлы.")
			else
				appendOut("Защита ресурсов Windows не обнаружила нарушений целостности.")
			end
		elseif low == "bsod" or string.find(low, "system32") then
			appendOut("КРИТИЧЕСКАЯ ОШИБКА ЯДРА: Инициирован останов системы 0x000000F4...")
			if onTriggerBSOD then
				onTriggerBSOD()
			end
		else
			appendOut("'" .. cmd .. "' не является внутренней или внешней командой, исполняемой программой или пакетным файлом.")
		end
	end

	UIHelpers.createAeroButton(promptRow, "Ввод", UDim2.fromOffset(68, 24), UDim2.new(1, -72, 0, 2), function()
		local t = cmdInput.Text
		cmdInput.Text = ""
		runCommand(t)
	end).TextSize = 13

	cmdInput.FocusLost:Connect(function(enterPressed)
		if enterPressed then
			local t = cmdInput.Text
			cmdInput.Text = ""
			runCommand(t)
		end
	end)

	win.runCmd = runCommand
	return win
end

-- 2. РЕДАКТОР СИСТЕМНОГО РЕЕСТРА REGEDIT.EXE (#28)
function SysTools.openRegedit(wm: any, fs: any, onTriggerBSOD: (() -> ())?)
	local existing = wm:getWindowByApp("regedit")
	if existing then
		wm:focusWindow(existing.id)
		return existing
	end

	local win = wm:createWindow({
		id = "app_regedit",
		appId = "regedit",
		title = "Редактор реестра",
		iconType = "regedit",
		width = 684,
		height = 424,
		processName = "regedit.exe",
	})

	local root = win.content
	root.BackgroundColor3 = Color3.fromRGB(255, 255, 255)

	local warnTop = Instance.new("TextLabel")
	warnTop.Size = UDim2.new(1, 0, 0, 26)
	warnTop.BackgroundColor3 = Color3.fromRGB(255, 246, 214)
	warnTop.BorderSizePixel = 0
	warnTop.Text = "  Осторожно: неправильное изменение разделов реестра HKLM\\SYSTEM может привести к отказу ОС (BSOD)."
	warnTop.TextXAlignment = Enum.TextXAlignment.Left
	warnTop.TextColor3 = Color3.fromRGB(114, 58, 12)
	warnTop.Font = Enum.Font.SourceSansSemibold
	warnTop.TextSize = 13
	warnTop.Parent = root

	local leftTree = Instance.new("ScrollingFrame")
	leftTree.Size = UDim2.new(0, 260, 1, -50)
	leftTree.Position = UDim2.fromOffset(0, 26)
	leftTree.BackgroundColor3 = Color3.fromRGB(246, 249, 254)
	leftTree.BorderSizePixel = 0
	leftTree.ScrollBarThickness = 5
	leftTree.Parent = root
	UIHelpers.addStroke(leftTree, Color3.fromRGB(196, 208, 224), 1)

	local rightVals = Instance.new("ScrollingFrame")
	rightVals.Size = UDim2.new(1, -260, 1, -50)
	rightVals.Position = UDim2.fromOffset(260, 26)
	rightVals.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	rightVals.BorderSizePixel = 0
	rightVals.ScrollBarThickness = 6
	rightVals.Parent = root

	local status = Instance.new("TextLabel")
	status.Size = UDim2.new(1, -12, 0, 22)
	status.Position = UDim2.new(0, 6, 1, -23)
	status.BackgroundTransparency = 1
	status.TextXAlignment = Enum.TextXAlignment.Left
	status.TextColor3 = Color3.fromRGB(58, 70, 88)
	status.Font = Enum.Font.SourceSans
	status.TextSize = 13
	status.Text = "Компьютер\\HKEY_CURRENT_USER\\Software\\Microsoft\\Windows\\DWM"
	status.Parent = root

	local branchList = {}
	for k, _ in pairs(fs.registry) do
		table.insert(branchList, k)
	end
	table.sort(branchList)
	local activeKey = branchList[1]

	local function renderRight()
		for _, ch in ipairs(rightVals:GetChildren()) do
			ch:Destroy()
		end
		status.Text = "Компьютер\\" .. tostring(activeKey)
		local entries = fs.registry[activeKey] or {}
		local y = 8
		for _, entry in ipairs(entries) do
			local row = Instance.new("Frame")
			row.Size = UDim2.new(1, -16, 0, 34)
			row.Position = UDim2.fromOffset(8, y)
			row.BackgroundColor3 = Color3.fromRGB(248, 250, 254)
			row.BorderSizePixel = 0
			row.Parent = rightVals
			UIHelpers.addStroke(row, Color3.fromRGB(218, 226, 238), 1)

			local lbl = Instance.new("TextLabel")
			lbl.Size = UDim2.new(1, -110, 1, 0)
			lbl.Position = UDim2.fromOffset(8, 0)
			lbl.BackgroundTransparency = 1
			lbl.Text = string.format("%s   [%s]   =   %s", entry.name, entry.regType, entry.value)
			lbl.TextXAlignment = Enum.TextXAlignment.Left
			lbl.TextTruncate = Enum.TextTruncate.AtEnd
			lbl.TextColor3 = Color3.fromRGB(22, 30, 44)
			lbl.Font = Enum.Font.RobotoMono
			lbl.TextSize = 12
			lbl.Parent = row

			UIHelpers.createAeroButton(row, "Изменить", UDim2.fromOffset(86, 24), UDim2.new(1, -94, 0.5, -12), function()
				if entry.name == "Composition" then
					entry.value = (entry.value == "1") and "0" or "1"
					fs.aeroGlassEnabled = (entry.value == "1")
					fs:emitChanged("theme")
				else
					entry.value = (entry.value == "0") and "1" or "0"
				end
				renderRight()
			end).TextSize = 12
			y += 38
		end

		if string.find(activeKey, "CurrentControlSet") then
			local danger = UIHelpers.createAeroButton(rightVals, "Удалить ветвь CurrentControlSet (Опасно!)", UDim2.fromOffset(290, 28), UDim2.fromOffset(8, y + 10), function()
				if onTriggerBSOD then
					onTriggerBSOD()
				end
			end)
			danger.TextColor3 = Color3.fromRGB(178, 24, 24)
			danger.TextSize = 13
		end
	end

	local ty = 6
	for _, bKey in ipairs(branchList) do
		local shortName = string.gsub(bKey, "HKEY_CURRENT_USER", "HKCU")
		shortName = string.gsub(shortName, "HKEY_LOCAL_MACHINE", "HKLM")
		local b = UIHelpers.createAeroButton(leftTree, "  " .. shortName, UDim2.new(1, -12, 0, 28), UDim2.fromOffset(6, ty), function()
			activeKey = bKey
			renderRight()
		end)
		b.TextXAlignment = Enum.TextXAlignment.Left
		b.TextSize = 12
		ty += 32
	end
	leftTree.CanvasSize = UDim2.fromOffset(0, ty + 12)
	renderRight()

	return win
end

-- 3. ДИСПЕТЧЕР ЗАДАЧ WINDOWS + МИНИ-ИГРА «УДАЛИ ВИРУС ПО ПРОЦЕССАМ» (#11, #55, #67, #68)
function SysTools.openTaskManager(wm: any, fs: any)
	local existing = wm:getWindowByApp("taskmgr")
	if existing then
		wm:focusWindow(existing.id)
		return existing
	end

	local win = wm:createWindow({
		id = "app_taskmgr",
		appId = "taskmgr",
		title = "Диспетчер задач Windows",
		iconType = "taskmgr",
		width = 560,
		height = 446,
		processName = "taskmgr.exe",
	})

	local root = win.content
	root.BackgroundColor3 = Color3.fromRGB(240, 244, 250)
	local alive = true
	local activeTab = "processes"

	local tabRow = Instance.new("Frame")
	tabRow.Size = UDim2.new(1, -20, 0, 30)
	tabRow.Position = UDim2.fromOffset(10, 8)
	tabRow.BackgroundTransparency = 1
	tabRow.Parent = root

	local procPane = Instance.new("Frame")
	procPane.Size = UDim2.new(1, -20, 1, -52)
	procPane.Position = UDim2.fromOffset(10, 42)
	procPane.BackgroundTransparency = 1
	procPane.Parent = root

	local perfPane = Instance.new("Frame")
	perfPane.Size = UDim2.new(1, -20, 1, -52)
	perfPane.Position = UDim2.fromOffset(10, 42)
	perfPane.BackgroundTransparency = 1
	perfPane.Visible = false
	perfPane.Parent = root

	UIHelpers.createAeroButton(tabRow, "Процессы и задачи", UDim2.fromOffset(154, 26), UDim2.fromOffset(0, 2), function()
		activeTab = "processes"
		procPane.Visible = true
		perfPane.Visible = false
	end).TextSize = 13

	UIHelpers.createAeroButton(tabRow, "Быстродействие и датчики", UDim2.fromOffset(184, 26), UDim2.fromOffset(160, 2), function()
		activeTab = "perf"
		procPane.Visible = false
		perfPane.Visible = true
	end).TextSize = 13

	-- Мини-игра «Охота на вирусные процессы» (#55)
	UIHelpers.createAeroButton(tabRow, "Мини-игра: Вирус-атака", UDim2.fromOffset(172, 26), UDim2.new(1, -172, 0, 2), function()
		fs:spawnMalwareProcess("crypt_worm_x86.exe", "Подозрительный скрытый майнер / троян")
		fs:spawnMalwareProcess("toolbar_popup32.exe", "Генератор рекламных баннеров")
		SoundFX.playWarning()
	end).TextSize = 12

	-- Вкладка ПРОЦЕССЫ
	local procList = Instance.new("ScrollingFrame")
	procList.Size = UDim2.new(1, 0, 1, -44)
	procList.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	procList.BorderSizePixel = 0
	procList.ScrollBarThickness = 6
	procList.Parent = procPane
	UIHelpers.addStroke(procList, Color3.fromRGB(168, 182, 200), 1)

	local selectedTarget: any = nil -- { kind = "win" | "mal", id = ... }
	local statusBottom = Instance.new("TextLabel")
	statusBottom.Size = UDim2.new(1, -168, 0, 28)
	statusBottom.Position = UDim2.new(0, 2, 1, -34)
	statusBottom.BackgroundTransparency = 1
	statusBottom.TextXAlignment = Enum.TextXAlignment.Left
	statusBottom.TextColor3 = Color3.fromRGB(36, 48, 66)
	statusBottom.Font = Enum.Font.SourceSans
	statusBottom.TextSize = 14
	statusBottom.Text = "Процессов: 0 | ЦП: 8%"
	statusBottom.Parent = procPane

	local rebuildProcList
	UIHelpers.createAeroButton(procPane, "Снять задачу / процесс", UDim2.fromOffset(158, 28), UDim2.new(1, -158, 1, -34), function()
		if not selectedTarget then
			return
		end
		if selectedTarget.kind == "mal" then
			fs:killMalwareProcess(selectedTarget.id)
			SoundFX.playSuccess()
		elseif selectedTarget.kind == "win" and selectedTarget.id ~= win.id then
			wm:closeWindow(selectedTarget.id)
		end
		selectedTarget = nil
		rebuildProcList()
	end).TextSize = 13

	rebuildProcList = function()
		if not procList.Parent then
			return
		end
		for _, ch in ipairs(procList:GetChildren()) do
			ch:Destroy()
		end
		local y = 4

		-- Вредоносные процессы подсвечиваются тревожным оттенком (#55)
		for _, mp in ipairs(fs.malwareProcesses) do
			local isSel = selectedTarget and selectedTarget.kind == "mal" and selectedTarget.id == mp.name
			local r = Instance.new("TextButton")
			r.Size = UDim2.new(1, -8, 0, 28)
			r.Position = UDim2.fromOffset(4, y)
			r.BackgroundColor3 = isSel and Color3.fromRGB(51, 153, 255) or Color3.fromRGB(255, 232, 228)
			r.BorderSizePixel = 0
			r.Text = string.format("  [ПОДОЗРИТЕЛЬНЫЙ]  %-24s  ЦП: %d%%   %d МБ", mp.name, mp.cpu, mp.memMB)
			r.TextXAlignment = Enum.TextXAlignment.Left
			r.TextColor3 = isSel and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(168, 22, 22)
			r.Font = Enum.Font.RobotoMono
			r.TextSize = 12
			r.Parent = procList
			r.Activated:Connect(function()
				selectedTarget = { kind = "mal", id = mp.name }
				rebuildProcList()
			end)
			y += 30
		end

		-- Обычные окна и системные службы
		for _, w in ipairs(wm:getOpenWindows()) do
			local isSel = selectedTarget and selectedTarget.kind == "win" and selectedTarget.id == w.id
			local r = Instance.new("TextButton")
			r.Size = UDim2.new(1, -8, 0, 26)
			r.Position = UDim2.fromOffset(4, y)
			r.BackgroundColor3 = isSel and Color3.fromRGB(51, 153, 255) or Color3.fromRGB(255, 255, 255)
			r.BorderSizePixel = 0
			r.Text = string.format("  %-24s  (%s)", w.processName, w.title)
			r.TextXAlignment = Enum.TextXAlignment.Left
			r.TextTruncate = Enum.TextTruncate.AtEnd
			r.TextColor3 = isSel and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(22, 30, 42)
			r.Font = Enum.Font.SourceSans
			r.TextSize = 14
			r.Parent = procList
			r.Activated:Connect(function()
				selectedTarget = { kind = "win", id = w.id }
				rebuildProcList()
			end)
			y += 27
		end

		for _, sysP in ipairs({ "dwm.exe (Диспетчер окон рабочего стола)", "explorer.exe (Проводник Windows)", "svchost.exe (Службы узла Windows)" }) do
			local sl = Instance.new("TextLabel")
			sl.Size = UDim2.new(1, -8, 0, 24)
			sl.Position = UDim2.fromOffset(4, y)
			sl.BackgroundTransparency = 1
			sl.Text = "  " .. sysP
			sl.TextXAlignment = Enum.TextXAlignment.Left
			sl.TextColor3 = Color3.fromRGB(92, 106, 124)
			sl.Font = Enum.Font.SourceSans
			sl.TextSize = 13
			sl.Parent = procList
			y += 25
		end
		procList.CanvasSize = UDim2.fromOffset(0, y + 8)
	end

	-- Вкладка БЫСТРОДЕЙСТВИЕ И ТЕМПЕРАТУРЫ (#11, #67, #68)
	local graphBox = Instance.new("Frame")
	graphBox.Size = UDim2.new(1, 0, 0, 148)
	graphBox.BackgroundColor3 = Color3.fromRGB(8, 24, 12)
	graphBox.BorderSizePixel = 0
	graphBox.ClipsDescendants = true
	graphBox.Parent = perfPane
	UIHelpers.addCorner(graphBox, 4)
	UIHelpers.addStroke(graphBox, Color3.fromRGB(86, 134, 98), 1)

	local bars = {}
	for i = 1, 28 do
		local b = Instance.new("Frame")
		b.Size = UDim2.new(1 / 28, -2, 0.16, 0)
		b.Position = UDim2.fromScale((i - 1) / 28, 0.84)
		b.BackgroundColor3 = Color3.fromRGB(54, 232, 92)
		b.BorderSizePixel = 0
		b.Parent = graphBox
		table.insert(bars, b)
	end

	local telemetryLbl = Instance.new("TextLabel")
	telemetryLbl.Size = UDim2.new(1, 0, 0, 132)
	telemetryLbl.Position = UDim2.fromOffset(0, 160)
	telemetryLbl.BackgroundTransparency = 1
	telemetryLbl.TextWrapped = true
	telemetryLbl.TextXAlignment = Enum.TextXAlignment.Left
	telemetryLbl.TextYAlignment = Enum.TextYAlignment.Top
	telemetryLbl.TextColor3 = Color3.fromRGB(24, 36, 54)
	telemetryLbl.Font = Enum.Font.RobotoMono
	telemetryLbl.TextSize = 14
	telemetryLbl.Parent = perfPane

	UIHelpers.createAeroButton(perfPane, "Продуть кулер от пыли (-10°C)", UDim2.fromOffset(214, 28), UDim2.fromOffset(0, 304), function()
		fs.cpuTempC = math.max(34, fs.cpuTempC - 10)
		fs.fanRpm = math.max(920, fs.fanRpm - 320)
		SoundFX.playSuccess()
	end).TextSize = 13

	rebuildProcList()

	task.spawn(function()
		while alive and win.frame and win.frame.Parent do
			local openN = #wm:getOpenWindows()
			local malN = #fs.malwareProcesses
			local cpuPct = math.clamp(8 + openN * 6 + malN * 38 + math.random(-2, 4), 4, 100)
			for i = 1, #bars - 1 do
				bars[i].Size = bars[i + 1].Size
				bars[i].Position = bars[i + 1].Position
			end
			local h = cpuPct / 100
			bars[#bars].Size = UDim2.new(1 / 28, -2, h, 0)
			bars[#bars].Position = UDim2.fromScale((#bars - 1) / 28, 1 - h)

			statusBottom.Text = string.format("Процессов: %d  |  Загрузка ЦП: %d%%  |  Температура: %d°C", openN + malN + 3, cpuPct, fs.cpuTempC)
			telemetryLbl.Text = string.format(
				"Загрузка ЦП:             %d%%\nВыделено памяти ОЗУ:     %.2f ГБ / 4.00 ГБ\nТемпература процессора:  %d °C %s\nОбороты кулера CPU FAN:  %d об/мин\nЭнергопотребление БП:    %d Вт (%s)",
				cpuPct,
				0.95 + openN * 0.18 + malN * 0.35,
				fs.cpuTempC,
				(fs.cpuTempC >= 80 and "[ПЕРЕГРЕВ!]" or "[Норма]"),
				fs.fanRpm,
				fs.powerWatts,
				fs.powerPlan
			)
			rebuildProcList()
			task.wait(0.85)
		end
	end)

	win.onClose = function()
		alive = false
	end
	return win
end

-- Совместимость со старым вызовом Персонализации
function SysTools.openPersonalization(wm: any, fs: any)
	local ControlPanelApp = require(script.Parent.ControlPanelApp)
	return ControlPanelApp.open(wm, fs, "personalize")
end

-- 4. АНТИВИРУС KASPERBLOX INTERNET SECURITY 2012 С КАРАНТИНОМ (#39)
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
		width = 564,
		height = 382,
		canMaximize = false,
		processName = "avp.exe",
	})

	local root = win.content
	root.BackgroundColor3 = Color3.fromRGB(240, 247, 244)

	local banner = Instance.new("Frame")
	banner.Size = UDim2.new(1, 0, 0, 74)
	banner.BorderSizePixel = 0
	banner.Parent = root

	local statusTitle = Instance.new("TextLabel")
	statusTitle.Size = UDim2.new(1, -32, 0, 28)
	statusTitle.Position = UDim2.fromOffset(16, 12)
	statusTitle.BackgroundTransparency = 1
	statusTitle.TextXAlignment = Enum.TextXAlignment.Left
	statusTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
	statusTitle.Font = Enum.Font.SourceSansBold
	statusTitle.TextSize = 19
	statusTitle.Parent = banner

	local statusSub = Instance.new("TextLabel")
	statusSub.Size = UDim2.new(1, -32, 0, 22)
	statusSub.Position = UDim2.fromOffset(16, 42)
	statusSub.BackgroundTransparency = 1
	statusSub.TextXAlignment = Enum.TextXAlignment.Left
	statusSub.TextColor3 = Color3.fromRGB(232, 252, 242)
	statusSub.Font = Enum.Font.SourceSans
	statusSub.TextSize = 14
	statusSub.Parent = banner

	local _, fill = UIHelpers.createProgressBar(root, UDim2.new(1, -32, 0, 20), UDim2.fromOffset(16, 90), 0)

	local qList = Instance.new("ScrollingFrame")
	qList.Size = UDim2.new(1, -32, 0, 146)
	qList.Position = UDim2.fromOffset(16, 162)
	qList.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	qList.BorderSizePixel = 0
	qList.ScrollBarThickness = 5
	qList.Parent = root
	UIHelpers.addStroke(qList, Color3.fromRGB(182, 204, 194), 1)

	local function refreshAV()
		local infected = fs.isEncryptedByWannaCry or (#fs.malwareProcesses > 0)
		banner.BackgroundColor3 = infected and Color3.fromRGB(178, 32, 32) or Color3.fromRGB(14, 128, 92)
		statusTitle.Text = infected and "БЕЗОПАСНОСТЬ ПОД УГРОЗОЙ! Найдено заражение!" or "Компьютер под надёжной защитой"
		statusSub.Text = infected
				and string.format("Активных угроз: %d | Нажмите «Полная проверка и лечение»", #fs.malwareProcesses + (fs.isEncryptedByWannaCry and 1 or 0))
			or ("Базы актуальны | Объектов в Карантине: " .. tostring(#fs.quarantine))

		for _, ch in ipairs(qList:GetChildren()) do
			ch:Destroy()
		end
		local y = 4
		for _, q in ipairs(fs.quarantine) do
			local ql = Instance.new("TextLabel")
			ql.Size = UDim2.new(1, -12, 0, 24)
			ql.Position = UDim2.fromOffset(6, y)
			ql.BackgroundTransparency = 1
			ql.Text = string.format("[Карантин] %s — %s (%s)", q.name, q.threat, q.detected)
			ql.TextXAlignment = Enum.TextXAlignment.Left
			ql.TextColor3 = Color3.fromRGB(48, 64, 58)
			ql.Font = Enum.Font.SourceSans
			ql.TextSize = 13
			ql.Parent = qList
			y += 25
		end
		if #fs.quarantine == 0 then
			local emp = Instance.new("TextLabel")
			emp.Size = UDim2.new(1, -16, 0, 32)
			emp.Position = UDim2.fromOffset(8, 8)
			emp.BackgroundTransparency = 1
			emp.Text = "Хранилище Карантина пусто."
			emp.TextXAlignment = Enum.TextXAlignment.Left
			emp.TextColor3 = Color3.fromRGB(108, 124, 118)
			emp.Font = Enum.Font.SourceSans
			emp.TextSize = 14
			emp.Parent = qList
		end
		qList.CanvasSize = UDim2.fromOffset(0, y + 8)
	end

	UIHelpers.createAeroButton(root, "Полная проверка и лечение", UDim2.fromOffset(214, 32), UDim2.fromOffset(16, 120), function()
		task.spawn(function()
			for i = 1, 10 do
				fill.Size = UDim2.fromScale(i / 10, 1)
				task.wait(0.08)
			end
			if fs.isEncryptedByWannaCry then
				fs:cureWannaCry()
				local wc = wm:getWindowByApp("wannacry")
				if wc then
					wm:closeWindow(wc.id)
				end
			end
			while #fs.malwareProcesses > 0 do
				fs:killMalwareProcess(fs.malwareProcesses[1].name)
			end
			SoundFX.playSuccess()
			refreshAV()
		end)
	end)

	UIHelpers.createAeroButton(root, "Очистить карантин", UDim2.fromOffset(156, 32), UDim2.fromOffset(240, 120), function()
		fs.quarantine = {}
		SoundFX.playRecycle()
		refreshAV()
	end)

	refreshAV()
	return win
end

return SysTools
