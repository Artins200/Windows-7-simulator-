--!nonstrict
-- Панель управления Microsoft Windows 7 (control.exe)
-- Рабочие разделы: Центр обновления (#12), Диспетчер устройств (#26, #56), Программы и компоненты (#27),
-- Дефрагментация и очистка диска (#29), Восстановление системы (#30, #70), UAC и пароли (#8, #9),
-- Персонализация Aero, Звуки, Заставки и Питание, Разрешение/DPI, Дата/Время и Спецрежимы (#13, #14, #74–88, #100)

local Config = require(script.Parent.Parent.Config)
local UIHelpers = require(script.Parent.Parent.UIHelpers)
local SoundFX = require(script.Parent.Parent.SoundFX)

local ControlPanelApp = {}

function ControlPanelApp.open(wm: any, fs: any, initialSection: string?, onReboot: (() -> ())?, onJokeBSOD: (() -> ())?)
	local section = initialSection or "home"
	local existing = wm:getWindowByApp("control")
	if existing and existing.openSection then
		wm:focusWindow(existing.id)
		existing.openSection(section)
		return existing
	end

	local win = wm:createWindow({
		id = "app_control_panel",
		appId = "control",
		title = "Панель управления — Все элементы",
		iconType = "control",
		width = 752,
		height = 486,
		processName = "explorer.exe",
	})

	local root = win.content
	root.BackgroundColor3 = Color3.fromRGB(255, 255, 255)

	local topBar = Instance.new("Frame")
	topBar.Size = UDim2.new(1, 0, 0, 36)
	topBar.BackgroundColor3 = Color3.fromRGB(232, 240, 250)
	topBar.BorderSizePixel = 0
	topBar.Parent = root
	UIHelpers.addGradient(topBar, Color3.fromRGB(248, 251, 255), Color3.fromRGB(216, 229, 246), 90)
	UIHelpers.addStroke(topBar, Color3.fromRGB(174, 190, 210), 1)

	local homeBtn = UIHelpers.createAeroButton(topBar, "<- Все разделы", UDim2.fromOffset(118, 26), UDim2.fromOffset(8, 5), nil)
	homeBtn.TextSize = 13

	local pathLbl = Instance.new("TextLabel")
	pathLbl.Size = UDim2.new(1, -144, 0, 26)
	pathLbl.Position = UDim2.fromOffset(134, 5)
	pathLbl.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	pathLbl.BorderSizePixel = 0
	pathLbl.Text = "  Панель управления"
	pathLbl.TextXAlignment = Enum.TextXAlignment.Left
	pathLbl.TextColor3 = Color3.fromRGB(22, 34, 52)
	pathLbl.Font = Enum.Font.SourceSans
	pathLbl.TextSize = 15
	pathLbl.Parent = topBar
	UIHelpers.addCorner(pathLbl, 2)
	UIHelpers.addStroke(pathLbl, Color3.fromRGB(154, 174, 198), 1)

	local bodyScroll = Instance.new("ScrollingFrame")
	bodyScroll.Size = UDim2.new(1, 0, 1, -36)
	bodyScroll.Position = UDim2.fromOffset(0, 36)
	bodyScroll.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	bodyScroll.BorderSizePixel = 0
	bodyScroll.ScrollBarThickness = 8
	bodyScroll.Parent = root

	local renderSection

	homeBtn.Activated:Connect(function()
		renderSection("home")
	end)

	renderSection = function(sec: string)
		section = sec
		for _, ch in ipairs(bodyScroll:GetChildren()) do
			ch:Destroy()
		end

		if sec == "home" then
			pathLbl.Text = "  Панель управления > Настройка параметров компьютера"
			win:setTitle("Панель управления")

			local header = Instance.new("TextLabel")
			header.Size = UDim2.new(1, -40, 0, 32)
			header.Position = UDim2.fromOffset(22, 12)
			header.BackgroundTransparency = 1
			header.Text = "Настройка параметров компьютера"
			header.TextXAlignment = Enum.TextXAlignment.Left
			header.TextColor3 = Color3.fromRGB(0, 51, 153)
			header.Font = Enum.Font.SourceSansSemibold
			header.TextSize = 21
			header.Parent = bodyScroll

			local categories = {
				{ id = "update", icon = "update", title = "Центр обновления Windows", sub = "Установка Service Pack 1, обновлений безопасности и перезагрузка" },
				{ id = "devices", icon = "device", title = "Диспетчер устройств и драйверы", sub = "Оборудование ПК, поиск и установка драйверов Realtek и Aero" },
				{ id = "defrag", icon = "defrag", title = "Дефрагментация и очистка диска", sub = "Визуальная дефрагментация кластеров NTFS и удаление кэша" },
				{ id = "restore", icon = "restore", title = "Восстановление и архивация", sub = "Создание точек восстановления системы и откат после сбоев" },
				{ id = "programs", icon = "folder", title = "Программы и компоненты", sub = "Просмотр установленных программ и удаление с прогрессом" },
				{ id = "uac", icon = "uac", title = "Учётные записи и безопасность UAC", sub = "Уровень уведомлений UAC и настройка пароля входа" },
				{ id = "personalize", icon = "paint", title = "Оформление, темы Aero и звуки", sub = "Прозрачность стекла DWM, цветовые схемы, звуки и панель задач" },
				{ id = "power", icon = "computer", title = "Электропитание, заставки и экран", sub = "Экранные заставки, масштаб DPI, ретро-разрешение, часы и режимы" },
			}

			for idx, cat in ipairs(categories) do
				local col = (idx - 1) % 2
				local row = math.floor((idx - 1) / 2)
				local card = Instance.new("TextButton")
				card.Size = UDim2.fromOffset(342, 76)
				card.Position = UDim2.fromOffset(20 + col * 356, 52 + row * 86)
				card.BackgroundColor3 = Color3.fromRGB(248, 251, 255)
				card.BorderSizePixel = 0
				card.Text = ""
				card.Parent = bodyScroll
				UIHelpers.addCorner(card, 4)
				UIHelpers.addStroke(card, Color3.fromRGB(204, 218, 236), 1)

				UIHelpers.createAppIcon(card, cat.icon, UDim2.fromOffset(40, 40), UDim2.fromOffset(28, 38), Vector2.new(0.5, 0.5))

				local ct = Instance.new("TextLabel")
				ct.Size = UDim2.new(1, -64, 0, 22)
				ct.Position = UDim2.fromOffset(56, 10)
				ct.BackgroundTransparency = 1
				ct.Text = cat.title
				ct.TextXAlignment = Enum.TextXAlignment.Left
				ct.TextColor3 = Color3.fromRGB(22, 108, 46)
				ct.Font = Enum.Font.SourceSansSemibold
				ct.TextSize = 16
				ct.Parent = card

				local cs = Instance.new("TextLabel")
				cs.Size = UDim2.new(1, -64, 0, 36)
				cs.Position = UDim2.fromOffset(56, 32)
				cs.BackgroundTransparency = 1
				cs.TextWrapped = true
				cs.TextXAlignment = Enum.TextXAlignment.Left
				cs.TextYAlignment = Enum.TextYAlignment.Top
				cs.Text = cat.sub
				cs.TextColor3 = Color3.fromRGB(48, 102, 168)
				cs.Font = Enum.Font.SourceSans
				cs.TextSize = 13
				cs.Parent = card

				card.MouseEnter:Connect(function() card.BackgroundColor3 = Color3.fromRGB(234, 245, 255) end)
				card.MouseLeave:Connect(function() card.BackgroundColor3 = Color3.fromRGB(248, 251, 255) end)
				card.Activated:Connect(function()
					SoundFX.playNavigate()
					renderSection(cat.id)
				end)
			end
			bodyScroll.CanvasSize = UDim2.fromOffset(0, 420)

		elseif sec == "update" then
			pathLbl.Text = "  Панель управления > Система и безопасность > Центр обновления Windows"
			local banner = Instance.new("Frame")
			banner.Size = UDim2.new(1, -40, 0, 74)
			banner.Position = UDim2.fromOffset(20, 14)
			banner.BackgroundColor3 = (#fs.pendingUpdates == 0) and Color3.fromRGB(228, 248, 232) or Color3.fromRGB(255, 246, 218)
			banner.BorderSizePixel = 0
			banner.Parent = bodyScroll
			UIHelpers.addCorner(banner, 4)
			UIHelpers.addStroke(banner, Color3.fromRGB(186, 198, 214), 1)

			local bLbl = Instance.new("TextLabel")
			bLbl.Size = UDim2.new(1, -24, 1, -12)
			bLbl.Position = UDim2.fromOffset(12, 6)
			bLbl.BackgroundTransparency = 1
			bLbl.TextWrapped = true
			bLbl.TextXAlignment = Enum.TextXAlignment.Left
			bLbl.TextColor3 = Color3.fromRGB(24, 38, 56)
			bLbl.Font = Enum.Font.SourceSansSemibold
			bLbl.TextSize = 16
			bLbl.Text = (#fs.pendingUpdates == 0)
					and "Обновления установлены. Система Windows 7 SP1 полностью защищена."
				or ("Доступно важных обновлений в очереди: " .. tostring(#fs.pendingUpdates))
			bLbl.Parent = banner

			local track, fill = UIHelpers.createProgressBar(bodyScroll, UDim2.new(1, -40, 0, 20), UDim2.fromOffset(20, 98), (#fs.pendingUpdates == 0) and 1 or 0)

			local y = 132
			for _, upd in ipairs(fs.pendingUpdates) do
				local row = Instance.new("TextLabel")
				row.Size = UDim2.new(1, -40, 0, 32)
				row.Position = UDim2.fromOffset(20, y)
				row.BackgroundColor3 = Color3.fromRGB(246, 250, 255)
				row.BorderSizePixel = 0
				row.Text = string.format("  [%s]  %s (%.1f МБ)", upd.id, upd.title, upd.sizeMB)
				row.TextXAlignment = Enum.TextXAlignment.Left
				row.TextColor3 = Color3.fromRGB(24, 34, 48)
				row.Font = Enum.Font.SourceSans
				row.TextSize = 15
				row.Parent = bodyScroll
				UIHelpers.addStroke(row, Color3.fromRGB(210, 220, 234), 1)
				y += 36
			end

			if #fs.pendingUpdates > 0 then
				UIHelpers.createAeroButton(bodyScroll, "Установить обновления (" .. tostring(#fs.pendingUpdates) .. ")", UDim2.fromOffset(220, 32), UDim2.fromOffset(20, y + 10), function()
					task.spawn(function()
						for i = 1, 10 do
							fill.Size = UDim2.fromScale(i / 10, 1)
							bLbl.Text = string.format("Загрузка и установка пакетов обновлений Windows (%d%%)...", i * 10)
							task.wait(0.08)
						end
						for _, u in ipairs(fs.pendingUpdates) do
							table.insert(fs.installedUpdates, u.id)
						end
						fs.pendingUpdates = {}
						fs.updateRebootRequired = true
						fs:addXP(90)
						SoundFX.playSuccess()
						renderSection("update")
					end)
				end)
			elseif fs.updateRebootRequired then
				UIHelpers.createAeroButton(bodyScroll, "Перезагрузить сейчас для завершения обновлений", UDim2.fromOffset(320, 32), UDim2.fromOffset(20, y + 10), function()
					fs.updateRebootRequired = false
					if onReboot then
						onReboot()
					end
				end)
			end
			bodyScroll.CanvasSize = UDim2.fromOffset(0, y + 80)

		elseif sec == "devices" then
			pathLbl.Text = "  Панель управления > Диспетчер устройств (" .. fs.computerName .. ")"
			local sub = Instance.new("TextLabel")
			sub.Size = UDim2.new(1, -40, 0, 28)
			sub.Position = UDim2.fromOffset(20, 12)
			sub.BackgroundTransparency = 1
			sub.Text = "Конфигурация оборудования ПК и состояние драйверов WHQL:"
			sub.TextXAlignment = Enum.TextXAlignment.Left
			sub.TextColor3 = Color3.fromRGB(22, 52, 108)
			sub.Font = Enum.Font.SourceSansSemibold
			sub.TextSize = 17
			sub.Parent = bodyScroll

			local statusDriver = Instance.new("TextLabel")
			statusDriver.Size = UDim2.new(1, -40, 0, 24)
			statusDriver.Position = UDim2.fromOffset(20, 42)
			statusDriver.BackgroundTransparency = 1
			statusDriver.Text = "Выберите устройство с восклицательным знаком [!] для автоматического поиска и установки драйвера."
			statusDriver.TextXAlignment = Enum.TextXAlignment.Left
			statusDriver.TextColor3 = Color3.fromRGB(64, 78, 98)
			statusDriver.Font = Enum.Font.SourceSans
			statusDriver.TextSize = 14
			statusDriver.Parent = bodyScroll

			local y = 74
			local keys = { "gpu_aero", "audio_realtek", "net_ethernet", "chipset_acpi" }
			for _, k in ipairs(keys) do
				local drv = fs.drivers[k]
				local row = Instance.new("Frame")
				row.Size = UDim2.new(1, -40, 0, 48)
				row.Position = UDim2.fromOffset(20, y)
				row.BackgroundColor3 = drv.installed and Color3.fromRGB(246, 251, 248) or Color3.fromRGB(255, 246, 224)
				row.BorderSizePixel = 0
				row.Parent = bodyScroll
				UIHelpers.addCorner(row, 4)
				UIHelpers.addStroke(row, drv.installed and Color3.fromRGB(184, 218, 194) or Color3.fromRGB(228, 176, 68), 1)

				UIHelpers.createAppIcon(row, drv.installed and "device" or "warning", UDim2.fromOffset(28, 28), UDim2.fromOffset(22, 24), Vector2.new(0.5, 0.5))

				local dl = Instance.new("TextLabel")
				dl.Size = UDim2.new(1, -210, 1, 0)
				dl.Position = UDim2.fromOffset(44, 0)
				dl.BackgroundTransparency = 1
				dl.Text = drv.name .. "\nВерсия драйвера: " .. drv.version
				dl.TextXAlignment = Enum.TextXAlignment.Left
				dl.TextColor3 = Color3.fromRGB(22, 30, 42)
				dl.Font = Enum.Font.SourceSans
				dl.TextSize = 14
				dl.Parent = row

				UIHelpers.createAeroButton(row, drv.installed and "Обновлено" or "Установить драйвер", UDim2.fromOffset(146, 28), UDim2.new(1, -156, 0.5, -14), function()
					if drv.installed then
						statusDriver.Text = "Наиболее подходящий драйвер для данного устройства уже установлен."
						return
					end
					statusDriver.Text = "Поиск драйвера в Центре обновления Windows и папке C:\\Windows\\System32\\DriverStore..."
					task.spawn(function()
						task.wait(0.45)
						drv.installed = true
						drv.version = "6.0.1.6482 WHQL"
						fs:unlockAchievement("driver_hunter")
						fs:completeOrderTask("install_driver")
						SoundFX.playSuccess()
						renderSection("devices")
					end)
				end).TextSize = 13

				y += 54
			end
			bodyScroll.CanvasSize = UDim2.fromOffset(0, y + 40)

		elseif sec == "defrag" then
			pathLbl.Text = "  Панель управления > Дефрагментация и очистка диска (C:)"
			local info = Instance.new("TextLabel")
			info.Size = UDim2.new(1, -40, 0, 28)
			info.Position = UDim2.fromOffset(20, 12)
			info.BackgroundTransparency = 1
			info.Text = string.format("Том (C:) NTFS — Текущая фрагментация: %d%% (Синие = непрерывные, Красные = фрагментированные)", fs.diskFragmentationPct)
			info.TextXAlignment = Enum.TextXAlignment.Left
			info.TextColor3 = Color3.fromRGB(22, 48, 96)
			info.Font = Enum.Font.SourceSansSemibold
			info.TextSize = 16
			info.Parent = bodyScroll

			local clusterGrid = Instance.new("Frame")
			clusterGrid.Size = UDim2.fromOffset(576, 128)
			clusterGrid.Position = UDim2.fromOffset(20, 48)
			clusterGrid.BackgroundColor3 = Color3.fromRGB(242, 246, 252)
			clusterGrid.BorderSizePixel = 0
			clusterGrid.Parent = bodyScroll
			UIHelpers.addStroke(clusterGrid, Color3.fromRGB(154, 172, 196), 1)

			local blocks = {}
			for i = 1, 48 do
				local col = (i - 1) % 12
				local row = math.floor((i - 1) / 12)
				local blk = Instance.new("Frame")
				blk.Size = UDim2.fromOffset(42, 24)
				blk.Position = UDim2.fromOffset(8 + col * 47, 8 + row * 29)
				local isFrag = (fs.diskFragmentationPct > 0) and (i % 4 == 0 and i < 38)
				blk.BackgroundColor3 = isFrag and Color3.fromRGB(214, 52, 44) or (i <= 36 and Color3.fromRGB(38, 124, 218) or Color3.fromRGB(255, 255, 255))
				blk.BorderSizePixel = 0
				blk.Parent = clusterGrid
				UIHelpers.addStroke(blk, Color3.fromRGB(180, 192, 208), 1)
				table.insert(blocks, blk)
			end

			local track, fill = UIHelpers.createProgressBar(bodyScroll, UDim2.fromOffset(576, 20), UDim2.fromOffset(20, 188), (fs.diskFragmentationPct == 0) and 1 or 0)

			UIHelpers.createAeroButton(bodyScroll, "Дефрагментация диска", UDim2.fromOffset(176, 30), UDim2.fromOffset(20, 220), function()
				task.spawn(function()
					for idx, b in ipairs(blocks) do
						fill.Size = UDim2.fromScale(idx / #blocks, 1)
						if idx <= 34 then
							b.BackgroundColor3 = Color3.fromRGB(38, 124, 218)
						else
							b.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
						end
						if idx % 6 == 0 then
							SoundFX.playHDDSeek()
							task.wait(0.06)
						end
					end
					fs.diskFragmentationPct = 0
					fs:completeOrderTask("defrag_disk")
					fs:completeDailyQuest("dq_clean")
					info.Text = "Дефрагментация завершена: 0% фрагментированных файлов."
					SoundFX.playSuccess()
				end)
			end)

			UIHelpers.createAeroButton(bodyScroll, "Очистка диска (Кэш и Temp)", UDim2.fromOffset(206, 30), UDim2.fromOffset(208, 220), function()
				SoundFX.playRecycle()
				if fs.partitions[1] then
					fs.partitions[1].freeGB = math.min(fs.partitions[1].totalGB - 2.0, fs.partitions[1].freeGB + 0.8)
				end
				fs:completeDailyQuest("dq_clean")
				info.Text = "Очистка диска освободила 820 МБ временных файлов Windows."
			end)
			bodyScroll.CanvasSize = UDim2.fromOffset(0, 300)

		elseif sec == "restore" then
			pathLbl.Text = "  Панель управления > Восстановление системы и архивация"
			UIHelpers.createAeroButton(bodyScroll, "Создать точку восстановления сейчас", UDim2.fromOffset(264, 30), UDim2.fromOffset(20, 16), function()
				fs:createRestorePoint("Ручная контрольная точка пользователя")
				SoundFX.playSuccess()
				renderSection("restore")
			end)

			local y = 58
			for idx, rp in ipairs(fs.restorePoints) do
				local row = Instance.new("Frame")
				row.Size = UDim2.new(1, -40, 0, 42)
				row.Position = UDim2.fromOffset(20, y)
				row.BackgroundColor3 = Color3.fromRGB(246, 250, 255)
				row.BorderSizePixel = 0
				row.Parent = bodyScroll
				UIHelpers.addStroke(row, Color3.fromRGB(204, 218, 236), 1)

				local lbl = Instance.new("TextLabel")
				lbl.Size = UDim2.new(1, -158, 1, 0)
				lbl.Position = UDim2.fromOffset(12, 0)
				lbl.BackgroundTransparency = 1
				lbl.Text = rp.title .. "  (" .. rp.created .. ")"
				lbl.TextXAlignment = Enum.TextXAlignment.Left
				lbl.TextColor3 = Color3.fromRGB(24, 34, 48)
				lbl.Font = Enum.Font.SourceSans
				lbl.TextSize = 14
				lbl.Parent = row

				UIHelpers.createAeroButton(row, "Восстановить", UDim2.fromOffset(124, 28), UDim2.new(1, -134, 0.5, -14), function()
					fs:applyRestorePoint(idx)
					SoundFX.playSuccess()
					renderSection("restore")
				end).TextSize = 13
				y += 48
			end
			bodyScroll.CanvasSize = UDim2.fromOffset(0, y + 40)

		elseif sec == "programs" then
			pathLbl.Text = "  Панель управления > Программы > Программы и компоненты"
			local y = 16
			local anyInstalled = false
			for key, spec in pairs(Config.Installers) do
				if not spec.isMalware and fs.installedApps[spec.appId] then
					anyInstalled = true
					local row = Instance.new("Frame")
					row.Size = UDim2.new(1, -40, 0, 44)
					row.Position = UDim2.fromOffset(20, y)
					row.BackgroundColor3 = Color3.fromRGB(248, 251, 255)
					row.BorderSizePixel = 0
					row.Parent = bodyScroll
					UIHelpers.addStroke(row, Color3.fromRGB(206, 220, 238), 1)

					UIHelpers.createAppIcon(row, spec.iconType, UDim2.fromOffset(26, 26), UDim2.fromOffset(20, 22), Vector2.new(0.5, 0.5))

					local tl = Instance.new("TextLabel")
					tl.Size = UDim2.new(1, -170, 1, 0)
					tl.Position = UDim2.fromOffset(42, 0)
					tl.BackgroundTransparency = 1
					tl.Text = string.format("%s  |  Издатель: %s  |  %s", spec.title, spec.publisher, spec.sizeText)
					tl.TextXAlignment = Enum.TextXAlignment.Left
					tl.TextColor3 = Color3.fromRGB(22, 30, 44)
					tl.Font = Enum.Font.SourceSans
					tl.TextSize = 14
					tl.Parent = row

					UIHelpers.createAeroButton(row, "Удалить", UDim2.fromOffset(104, 28), UDim2.new(1, -114, 0.5, -14), function()
						fs:uninstallApp(spec.appId)
						renderSection("programs")
					end).TextSize = 13
					y += 50
				end
			end
			if not anyInstalled then
				local emp = Instance.new("TextLabel")
				emp.Size = UDim2.new(1, -40, 0, 48)
				emp.Position = UDim2.fromOffset(20, 20)
				emp.BackgroundTransparency = 1
				emp.Text = "Дополнительные сторонние программы пока не установлены.\nСкачайте установщики через браузер Internet Explorer."
				emp.TextWrapped = true
				emp.TextXAlignment = Enum.TextXAlignment.Left
				emp.TextColor3 = Color3.fromRGB(82, 96, 118)
				emp.Font = Enum.Font.SourceSans
				emp.TextSize = 15
				emp.Parent = bodyScroll
			end
			bodyScroll.CanvasSize = UDim2.fromOffset(0, y + 60)

		elseif sec == "uac" then
			pathLbl.Text = "  Панель управления > Учётные записи и Контроль учётных записей (UAC)"
			local uacTitle = Instance.new("TextLabel")
			uacTitle.Size = UDim2.new(1, -40, 0, 28)
			uacTitle.Position = UDim2.fromOffset(20, 12)
			uacTitle.BackgroundTransparency = 1
			uacTitle.Text = "Выберите уровень уведомлений Контроля учётных записей (UAC):"
			uacTitle.TextXAlignment = Enum.TextXAlignment.Left
			uacTitle.TextColor3 = Color3.fromRGB(18, 52, 112)
			uacTitle.Font = Enum.Font.SourceSansSemibold
			uacTitle.TextSize = 17
			uacTitle.Parent = bodyScroll

			local uacLevels = {
				{ lv = 3, label = "3 — Всегда уведомлять меня о любых изменениях" },
				{ lv = 2, label = "2 — Уведомлять только при попытках программ внести изменения (По умолчанию)" },
				{ lv = 1, label = "1 — Уведомлять без затемнения рабочего стола" },
				{ lv = 0, label = "0 — Никогда не уведомлять (Не рекомендуется)" },
			}
			for i, ul in ipairs(uacLevels) do
				local b = UIHelpers.createAeroButton(
					bodyScroll,
					(fs.uacLevel == ul.lv and "[Выбрано]  " or "           ") .. ul.label,
					UDim2.new(1, -40, 0, 30),
					UDim2.fromOffset(20, 46 + (i - 1) * 34),
					function()
						SoundFX.playUAC()
						fs.uacLevel = ul.lv
						renderSection("uac")
					end
				)
				b.TextXAlignment = Enum.TextXAlignment.Left
			end

			local pwdHeader = Instance.new("TextLabel")
			pwdHeader.Size = UDim2.new(1, -40, 0, 26)
			pwdHeader.Position = UDim2.fromOffset(20, 194)
			pwdHeader.BackgroundTransparency = 1
			pwdHeader.Text = "Изменение пароля текущей учётной записи (" .. fs.username .. "):"
			pwdHeader.TextXAlignment = Enum.TextXAlignment.Left
			pwdHeader.TextColor3 = Color3.fromRGB(18, 52, 112)
			pwdHeader.Font = Enum.Font.SourceSansSemibold
			pwdHeader.TextSize = 16
			pwdHeader.Parent = bodyScroll

			local pwdInput = Instance.new("TextBox")
			pwdInput.Size = UDim2.fromOffset(240, 28)
			pwdInput.Position = UDim2.fromOffset(20, 224)
			pwdInput.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			pwdInput.BorderSizePixel = 0
			pwdInput.ClearTextOnFocus = false
			pwdInput.Text = ""
			pwdInput.PlaceholderText = "Новый пароль (или пусто для снятия)"
			pwdInput.TextXAlignment = Enum.TextXAlignment.Left
			pwdInput.TextColor3 = Color3.fromRGB(20, 28, 40)
			pwdInput.Font = Enum.Font.SourceSans
			pwdInput.TextSize = 14
			pwdInput.Parent = bodyScroll
			UIHelpers.addStroke(pwdInput, Color3.fromRGB(132, 156, 184), 1)

			UIHelpers.createAeroButton(bodyScroll, "Сохранить пароль", UDim2.fromOffset(148, 28), UDim2.fromOffset(270, 224), function()
				for _, u in ipairs(fs.users) do
					if u.id == fs.currentUserId then
						u.password = pwdInput.Text
					end
				end
				SoundFX.playSuccess()
			end)
			bodyScroll.CanvasSize = UDim2.fromOffset(0, 300)

		elseif sec == "personalize" then
			pathLbl.Text = "  Панель управления > Оформление и персонализация Aero Glass"
			local y = 14
			for _, tKey in ipairs({ "AeroBlue", "ArchitectureDark", "NatureGreen", "RubySunset", "CharactersAmber", "ClassicBasic" }) do
				local th = Config.Themes[tKey]
				local b = UIHelpers.createAeroButton(
					bodyScroll,
					(fs.themeId == tKey and "[Активна]  " or "           ") .. th.name,
					UDim2.fromOffset(336, 30),
					UDim2.fromOffset(20, y),
					function()
						fs.themeId = tKey
						fs.customWallpaperStrokes = nil
						fs:emitChanged("theme")
						renderSection("personalize")
					end
				)
				b.TextXAlignment = Enum.TextXAlignment.Left
				y += 34
			end

			UIHelpers.createCheckBox(bodyScroll, "Включить прозрачность стекла Aero Glass", fs.aeroGlassEnabled, UDim2.fromOffset(380, 18), 320, function(v)
				fs.aeroGlassEnabled = v
				fs:emitChanged("theme")
			end)
			UIHelpers.createCheckBox(bodyScroll, "Мелкие значки панели задач Windows", fs.taskbarSmallIcons, UDim2.fromOffset(380, 48), 320, function(v)
				fs.taskbarSmallIcons = v
				fs:emitChanged("theme")
			end)
			UIHelpers.createCheckBox(bodyScroll, "Автоматически скрывать панель задач", fs.taskbarAutoHide, UDim2.fromOffset(380, 78), 320, function(v)
				fs.taskbarAutoHide = v
				fs:emitChanged("theme")
			end)
			UIHelpers.createCheckBox(bodyScroll, "Звуки потрескивания жёсткого диска HDD", SoundFX.EnableHardwareSounds, UDim2.fromOffset(380, 108), 320, function(v)
				SoundFX.EnableHardwareSounds = v
			end)

			local sndLbl = Instance.new("TextLabel")
			sndLbl.Size = UDim2.fromOffset(320, 22)
			sndLbl.Position = UDim2.fromOffset(380, 144)
			sndLbl.BackgroundTransparency = 1
			sndLbl.Text = "Звуковая схема Windows 7:"
			sndLbl.TextXAlignment = Enum.TextXAlignment.Left
			sndLbl.TextColor3 = Color3.fromRGB(22, 48, 96)
			sndLbl.Font = Enum.Font.SourceSansSemibold
			sndLbl.TextSize = 15
			sndLbl.Parent = bodyScroll

			local schemeNames = {}
			for _, sc in ipairs(Config.SoundSchemes) do
				table.insert(schemeNames, sc.name)
			end
			UIHelpers.createDropdown(bodyScroll, schemeNames, 1, UDim2.fromOffset(280, 26), UDim2.fromOffset(380, 168), function(_, idx)
				local chosen = Config.SoundSchemes[idx]
				if chosen then
					fs.soundSchemeId = chosen.id
					SoundFX.applyScheme(chosen.id)
					SoundFX.playLogon()
				end
			end)
			bodyScroll.CanvasSize = UDim2.fromOffset(0, 280)

		else
			-- Питание, заставки, экран DPI, часы и специальные режимы (#14, #74, #75, #80, #81, #85, #88, #99, #100)
			pathLbl.Text = "  Панель управления > Экран, Питание, Заставки и Спецрежимы"

			UIHelpers.createCheckBox(bodyScroll, "Эмуляция старого монитора 800x600 («мыло»)", fs.retroLowResBlur, UDim2.fromOffset(20, 16), 340, function(v)
				fs.retroLowResBlur = v
				fs:emitChanged("display")
			end)
			UIHelpers.createCheckBox(bodyScroll, "Экранный диктор и специальные возможности", fs.narratorEnabled, UDim2.fromOffset(20, 46), 340, function(v)
				fs.narratorEnabled = v
				fs:emitChanged("narrator")
			end)
			UIHelpers.createCheckBox(bodyScroll, "Режим «Ностальгия 2009» (RTM без лишних эффектов)", fs.nostalgia2009Mode, UDim2.fromOffset(20, 76), 350, function(v)
				fs.nostalgia2009Mode = v
				fs.themeId = v and "ClassicBasic" or "AeroBlue"
				fs:emitChanged("theme")
			end)
			UIHelpers.createCheckBox(bodyScroll, "Режим «Хаос» (бесконечные всплывающие окна)", fs.chaosMode, UDim2.fromOffset(20, 106), 350, function(v)
				fs.chaosMode = v
			end)

			local dpiLbl = Instance.new("TextLabel")
			dpiLbl.Size = UDim2.fromOffset(300, 22)
			dpiLbl.Position = UDim2.fromOffset(20, 144)
			dpiLbl.BackgroundTransparency = 1
			dpiLbl.Text = "Масштаб шрифтов и интерфейса DPI:"
			dpiLbl.TextXAlignment = Enum.TextXAlignment.Left
			dpiLbl.TextColor3 = Color3.fromRGB(22, 48, 96)
			dpiLbl.Font = Enum.Font.SourceSansSemibold
			dpiLbl.TextSize = 15
			dpiLbl.Parent = bodyScroll

			for i, scOpt in ipairs({ { s = 1.0, t = "100% (Мелкий)" }, { s = 1.06, t = "110% (Средний)" }, { s = 0.94, t = "94% (Компакт)" } }) do
				UIHelpers.createAeroButton(bodyScroll, scOpt.t, UDim2.fromOffset(108, 26), UDim2.fromOffset(20 + (i - 1) * 114, 170), function()
					fs.dpiScale = scOpt.s
					fs:emitChanged("dpi")
				end).TextSize = 13
			end

			local ssLbl = Instance.new("TextLabel")
			ssLbl.Size = UDim2.fromOffset(300, 22)
			ssLbl.Position = UDim2.fromOffset(390, 16)
			ssLbl.BackgroundTransparency = 1
			ssLbl.Text = "Экранная заставка и схема питания:"
			ssLbl.TextXAlignment = Enum.TextXAlignment.Left
			ssLbl.TextColor3 = Color3.fromRGB(22, 48, 96)
			ssLbl.Font = Enum.Font.SourceSansSemibold
			ssLbl.TextSize = 15
			ssLbl.Parent = bodyScroll

			UIHelpers.createDropdown(bodyScroll, { "Пузыри", "Ленты", "Объёмный текст 3D", "(нет)" }, 1, UDim2.fromOffset(250, 26), UDim2.fromOffset(390, 42), function(_, idx)
				local ids = { "Bubbles", "Ribbons", "Text3D", "None" }
				fs.screensaverId = ids[idx] or "Bubbles"
			end)

			UIHelpers.createDropdown(bodyScroll, { "Сбалансированная", "Высокая производительность", "Экономия энергии" }, 1, UDim2.fromOffset(250, 26), UDim2.fromOffset(390, 76), function(opt)
				fs.powerPlan = opt
			end)

			UIHelpers.createDropdown(bodyScroll, { "Сезон: Обычный", "Сезон: Новый год", "Сезон: 1 Сентября" }, 1, UDim2.fromOffset(250, 26), UDim2.fromOffset(390, 110), function(_, idx)
				fs.seasonalEvent = ({ "None", "NewYear", "Sept1" })[idx] or "None"
				fs:emitChanged("season")
			end)

			UIHelpers.createAeroButton(bodyScroll, "Перевести часы +1 час", UDim2.fromOffset(162, 28), UDim2.fromOffset(390, 148), function()
				fs.clockOffsetMinutes += 60
				fs:emitChanged("clock")
			end).TextSize = 13

			UIHelpers.createAeroButton(bodyScroll, "Шуточный тестовый BSOD", UDim2.fromOffset(172, 28), UDim2.fromOffset(390, 184), function()
				if onJokeBSOD then
					onJokeBSOD()
				end
			end).TextSize = 13

			bodyScroll.CanvasSize = UDim2.fromOffset(0, 260)
		end
	end

	win.openSection = renderSection
	renderSection(section)
	return win
end

return ControlPanelApp
