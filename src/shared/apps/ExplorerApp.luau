--!nonstrict
-- Проводник Windows 7 (explorer.exe)
-- Адресная строка, дерево папок и Библиотеки (#16), Корзина с восстановлением (#17),
-- копирование файлов с прогрессом и разрешением конфликта имён (#18), индексированный поиск (#19)

local UIHelpers = require(script.Parent.Parent.UIHelpers)
local SoundFX = require(script.Parent.Parent.SoundFX)

local ExplorerApp = {}

function ExplorerApp.open(wm: any, fs: any, initialPath: string?, launchApp: ((string, any?) -> ())?, onTriggerBSOD: (() -> ())?)
	local currentLoc = initialPath or "computer"

	local existing = wm:getWindowByApp("explorer")
	if existing and existing.navigateExplorer then
		wm:focusWindow(existing.id)
		existing.navigateExplorer(currentLoc)
		return existing
	end

	local win = wm:createWindow({
		id = "app_explorer",
		appId = "explorer",
		title = "Проводник — Компьютер",
		iconType = "computer",
		width = 736,
		height = 468,
		processName = "explorer.exe",
	})

	local root = win.content
	root.BackgroundColor3 = Color3.fromRGB(255, 255, 255)

	-- Верхняя панель навигации с адресной строкой и полем поиска (#16, #19)
	local navBar = Instance.new("Frame")
	navBar.Size = UDim2.new(1, 0, 0, 38)
	navBar.BackgroundColor3 = Color3.fromRGB(232, 240, 250)
	navBar.BorderSizePixel = 0
	navBar.Parent = root
	UIHelpers.addGradient(navBar, Color3.fromRGB(246, 250, 255), Color3.fromRGB(214, 228, 244), 90)
	UIHelpers.addStroke(navBar, Color3.fromRGB(172, 188, 208), 1)

	local backBtn = UIHelpers.createAeroButton(navBar, "<-", UDim2.fromOffset(30, 26), UDim2.fromOffset(8, 6), nil)
	backBtn.Font = Enum.Font.GothamBold

	local addrInput = Instance.new("TextBox")
	addrInput.Size = UDim2.new(1, -264, 0, 26)
	addrInput.Position = UDim2.fromOffset(44, 6)
	addrInput.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	addrInput.BorderSizePixel = 0
	addrInput.ClearTextOnFocus = false
	addrInput.Text = "Компьютер"
	addrInput.TextXAlignment = Enum.TextXAlignment.Left
	addrInput.TextColor3 = Color3.fromRGB(22, 30, 42)
	addrInput.Font = Enum.Font.SourceSans
	addrInput.TextSize = 15
	addrInput.Parent = navBar
	UIHelpers.addCorner(addrInput, 2)
	UIHelpers.addStroke(addrInput, Color3.fromRGB(142, 166, 194), 1)

	local searchBox = Instance.new("TextBox")
	searchBox.Size = UDim2.fromOffset(204, 26)
	searchBox.Position = UDim2.new(1, -212, 0, 6)
	searchBox.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	searchBox.BorderSizePixel = 0
	searchBox.ClearTextOnFocus = false
	searchBox.Text = ""
	searchBox.PlaceholderText = "Поиск в Проводнике..."
	searchBox.TextXAlignment = Enum.TextXAlignment.Left
	searchBox.TextColor3 = Color3.fromRGB(24, 30, 42)
	searchBox.Font = Enum.Font.SourceSansItalic
	searchBox.TextSize = 14
	searchBox.Parent = navBar
	UIHelpers.addCorner(searchBox, 2)
	UIHelpers.addStroke(searchBox, Color3.fromRGB(142, 166, 194), 1)

	-- Командная панель Проводника (изумрудно-синяя полоска Windows 7)
	local cmdBar = Instance.new("Frame")
	cmdBar.Size = UDim2.new(1, 0, 0, 30)
	cmdBar.Position = UDim2.fromOffset(0, 38)
	cmdBar.BackgroundColor3 = Color3.fromRGB(224, 236, 250)
	cmdBar.BorderSizePixel = 0
	cmdBar.Parent = root
	UIHelpers.addGradient(cmdBar, Color3.fromRGB(240, 247, 255), Color3.fromRGB(208, 224, 244), 90)
	UIHelpers.addStroke(cmdBar, Color3.fromRGB(178, 194, 214), 1)

	-- Левое дерево папок и Библиотек
	local treePane = Instance.new("ScrollingFrame")
	treePane.Size = UDim2.new(0, 184, 1, -92)
	treePane.Position = UDim2.fromOffset(0, 68)
	treePane.BackgroundColor3 = Color3.fromRGB(246, 249, 254)
	treePane.BorderSizePixel = 0
	treePane.ScrollBarThickness = 5
	treePane.CanvasSize = UDim2.fromOffset(0, 360)
	treePane.Parent = root
	UIHelpers.addStroke(treePane, Color3.fromRGB(210, 220, 234), 1)

	-- Правая область содержимого
	local mainScroll = Instance.new("ScrollingFrame")
	mainScroll.Size = UDim2.new(1, -184, 1, -92)
	mainScroll.Position = UDim2.fromOffset(184, 68)
	mainScroll.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	mainScroll.BorderSizePixel = 0
	mainScroll.ScrollBarThickness = 8
	mainScroll.Parent = root

	-- Нижняя панель сведений Проводника
	local detailsBar = Instance.new("Frame")
	detailsBar.Size = UDim2.new(1, 0, 0, 24)
	detailsBar.Position = UDim2.new(0, 0, 1, -24)
	detailsBar.BackgroundColor3 = Color3.fromRGB(236, 242, 250)
	detailsBar.BorderSizePixel = 0
	detailsBar.Parent = root
	UIHelpers.addStroke(detailsBar, Color3.fromRGB(196, 210, 226), 1)

	local detailsLbl = Instance.new("TextLabel")
	detailsLbl.Size = UDim2.new(1, -20, 1, 0)
	detailsLbl.Position = UDim2.fromOffset(10, 0)
	detailsLbl.BackgroundTransparency = 1
	detailsLbl.Text = "Элементов: 0"
	detailsLbl.TextXAlignment = Enum.TextXAlignment.Left
	detailsLbl.TextColor3 = Color3.fromRGB(48, 64, 88)
	detailsLbl.Font = Enum.Font.SourceSans
	detailsLbl.TextSize = 14
	detailsLbl.Parent = detailsBar

	-- Модальное окно копирования / конфликта имён (#18)
	local copyModal = Instance.new("Frame")
	copyModal.Size = UDim2.fromOffset(396, 178)
	copyModal.Position = UDim2.fromScale(0.5, 0.5)
	copyModal.AnchorPoint = Vector2.new(0.5, 0.5)
	copyModal.BackgroundColor3 = Color3.fromRGB(246, 249, 254)
	copyModal.BorderSizePixel = 0
	copyModal.Visible = false
	copyModal.ZIndex = 40
	copyModal.Parent = root
	UIHelpers.addCorner(copyModal, 5)
	UIHelpers.addStroke(copyModal, Color3.fromRGB(88, 118, 154), 1.4)
	UIHelpers.addDropShadow(copyModal, -1)

	local renderLocation

	local function startCopyOperation(docItem: any)
		for _, ch in ipairs(copyModal:GetChildren()) do
			if not ch:IsA("UICorner") and not ch:IsA("UIStroke") and ch.Name ~= "DwmShadow" then
				ch:Destroy()
			end
		end
		copyModal.Visible = true

		local targetName = docItem.name
		local conflict = fs:getDocument(targetName) ~= nil

		local hdr = Instance.new("TextLabel")
		hdr.Size = UDim2.new(1, -24, 0, 44)
		hdr.Position = UDim2.fromOffset(12, 10)
		hdr.BackgroundTransparency = 1
		hdr.TextWrapped = true
		hdr.TextXAlignment = Enum.TextXAlignment.Left
		hdr.TextColor3 = Color3.fromRGB(18, 52, 108)
		hdr.Font = Enum.Font.SourceSansSemibold
		hdr.TextSize = 16
		hdr.ZIndex = 41
		hdr.Parent = copyModal

		local function animateProgressAndFinish(finalName: string)
			for _, ch in ipairs(copyModal:GetChildren()) do
				if ch:IsA("TextButton") then
					ch:Destroy()
				end
			end
			hdr.Text = "Копирование 1 элемента в «Документы» (" .. finalName .. ")..."
			local track, fill = UIHelpers.createProgressBar(copyModal, UDim2.new(1, -32, 0, 20), UDim2.fromOffset(16, 74), 0.05)
			track.ZIndex = 41
			fill.ZIndex = 42
			local speedLbl = Instance.new("TextLabel")
			speedLbl.Size = UDim2.new(1, -32, 0, 22)
			speedLbl.Position = UDim2.fromOffset(16, 104)
			speedLbl.BackgroundTransparency = 1
			speedLbl.Text = "Скорость: 48.2 МБ/с — Осталось около 1 сек."
			speedLbl.TextXAlignment = Enum.TextXAlignment.Left
			speedLbl.TextColor3 = Color3.fromRGB(58, 72, 92)
			speedLbl.Font = Enum.Font.SourceSans
			speedLbl.TextSize = 14
			speedLbl.ZIndex = 41
			speedLbl.Parent = copyModal

			task.spawn(function()
				for p = 1, 5 do
					fill.Size = UDim2.fromScale(p / 5, 1)
					task.wait(0.09)
				end
				fs:saveDocument(finalName, docItem.content, docItem.encoding)
				copyModal.Visible = false
				renderLocation("documents")
			end)
		end

		if conflict then
			hdr.Text = "В конечной папке уже существует файл с именем «" .. targetName .. "»."
			local replaceBtn = UIHelpers.createAeroButton(copyModal, "Копировать с заменой", UDim2.fromOffset(172, 30), UDim2.fromOffset(14, 68), function()
				animateProgressAndFinish(targetName)
			end)
			replaceBtn.ZIndex = 42
			replaceBtn.TextSize = 13

			local bothBtn = UIHelpers.createAeroButton(copyModal, "Оставить оба файла (Копия)", UDim2.fromOffset(186, 30), UDim2.fromOffset(194, 68), function()
				local copyName = string.gsub(targetName, "%.txt$", "") .. "_Копия.txt"
				animateProgressAndFinish(copyName)
			end)
			bothBtn.ZIndex = 42
			bothBtn.TextSize = 13

			local cancelBtn = UIHelpers.createAeroButton(copyModal, "Отмена", UDim2.fromOffset(96, 28), UDim2.fromOffset(284, 128), function()
				copyModal.Visible = false
			end)
			cancelBtn.ZIndex = 42
		else
			animateProgressAndFinish(targetName)
		end
	end

	local navEntries = {
		{ header = "Избранное" },
		{ id = "desktop", label = "Рабочий стол", icon = "folder" },
		{ id = "downloads", label = "Загрузки", icon = "folder" },
		{ header = "Библиотеки" },
		{ id = "documents", label = "Документы", icon = "notepad" },
		{ id = "pictures", label = "Изображения", icon = "image" },
		{ header = "Компьютер" },
		{ id = "computer", label = "Компьютер", icon = "computer" },
		{ id = "drive_C", label = "Локальный диск (C:)", icon = "drive" },
		{ id = "drive_D", label = "Локальный диск (D:)", icon = "drive" },
		{ id = "drive_E", label = "Новый том (E:)", icon = "drive" },
		{ id = "recycle", label = "Корзина", icon = "recycle" },
	}

	local ty = 4
	for _, entry in ipairs(navEntries) do
		if entry.header then
			local hl = Instance.new("TextLabel")
			hl.Size = UDim2.new(1, -16, 0, 20)
			hl.Position = UDim2.fromOffset(8, ty)
			hl.BackgroundTransparency = 1
			hl.Text = entry.header
			hl.TextXAlignment = Enum.TextXAlignment.Left
			hl.TextColor3 = Color3.fromRGB(36, 82, 148)
			hl.Font = Enum.Font.SourceSansBold
			hl.TextSize = 13
			hl.Parent = treePane
			ty += 22
		else
			local b = Instance.new("TextButton")
			b.Size = UDim2.new(1, -10, 0, 25)
			b.Position = UDim2.fromOffset(5, ty)
			b.BackgroundTransparency = 1
			b.BackgroundColor3 = Color3.fromRGB(208, 232, 254)
			b.BorderSizePixel = 0
			b.Text = ""
			b.Parent = treePane
			UIHelpers.addCorner(b, 3)

			UIHelpers.createAppIcon(b, entry.icon, UDim2.fromOffset(16, 16), UDim2.fromOffset(13, 12), Vector2.new(0.5, 0.5))

			local lbl = Instance.new("TextLabel")
			lbl.Size = UDim2.new(1, -30, 1, 0)
			lbl.Position = UDim2.fromOffset(26, 0)
			lbl.BackgroundTransparency = 1
			lbl.Text = entry.label
			lbl.TextXAlignment = Enum.TextXAlignment.Left
			lbl.TextColor3 = Color3.fromRGB(24, 32, 46)
			lbl.Font = Enum.Font.SourceSans
			lbl.TextSize = 14
			lbl.Parent = b

			b.MouseEnter:Connect(function() b.BackgroundTransparency = 0.35 end)
			b.MouseLeave:Connect(function() b.BackgroundTransparency = 1 end)
			b.Activated:Connect(function()
				SoundFX.playNavigate()
				searchBox.Text = ""
				renderLocation(entry.id)
			end)
			ty += 26
		end
	end

	renderLocation = function(loc: string)
		currentLoc = loc
		for _, ch in ipairs(mainScroll:GetChildren()) do
			ch:Destroy()
		end
		for _, ch in ipairs(cmdBar:GetChildren()) do
			if ch:IsA("TextButton") then
				ch:Destroy()
			end
		end

		-- Общая кнопка создания текстового документа на командной панели
		local newDocBtn = UIHelpers.createAeroButton(cmdBar, "Создать документ", UDim2.fromOffset(128, 22), UDim2.fromOffset(8, 4), function()
			local n = "Новый_документ_" .. tostring(#fs.documents + 1) .. ".txt"
			fs:saveDocument(n, "")
			renderLocation("documents")
		end)
		newDocBtn.TextSize = 13

		local q = searchBox.Text
		if #q > 0 then
			addrInput.Text = "Результаты поиска: " .. q
			win:setTitle("Поиск — Проводник")
			local res = fs:searchFiles(q)
			local ry = 10
			for _, item in ipairs(res) do
				local row = UIHelpers.createAeroButton(
					mainScroll,
					"  " .. item.name .. "   [Расположение: " .. item.location .. "]",
					UDim2.new(1, -24, 0, 34),
					UDim2.fromOffset(12, ry),
					function()
						if launchApp then
							launchApp(item.appId, item.arg)
						end
					end
				)
				row.TextXAlignment = Enum.TextXAlignment.Left
				ry += 38
			end
			detailsLbl.Text = "Найдено совпадений в индексе Windows Search: " .. tostring(#res)
			mainScroll.CanvasSize = UDim2.fromOffset(0, ry + 16)
			return
		end

		if loc == "computer" then
			addrInput.Text = "Компьютер"
			win:setTitle("Компьютер")

			local hdr = Instance.new("TextLabel")
			hdr.Size = UDim2.new(1, -24, 0, 26)
			hdr.Position = UDim2.fromOffset(14, 8)
			hdr.BackgroundTransparency = 1
			hdr.Text = "Жёсткие диски (" .. tostring(#fs.partitions) .. ")"
			hdr.TextXAlignment = Enum.TextXAlignment.Left
			hdr.TextColor3 = Color3.fromRGB(28, 68, 134)
			hdr.Font = Enum.Font.SourceSansSemibold
			hdr.TextSize = 16
			hdr.Parent = mainScroll

			for idx, part in ipairs(fs.partitions) do
				local col = (idx - 1) % 2
				local row = math.floor((idx - 1) / 2)
				local card = Instance.new("TextButton")
				card.Size = UDim2.fromOffset(244, 68)
				card.Position = UDim2.fromOffset(14 + col * 256, 40 + row * 78)
				card.BackgroundColor3 = Color3.fromRGB(246, 250, 255)
				card.BorderSizePixel = 0
				card.Text = ""
				card.Parent = mainScroll
				UIHelpers.addCorner(card, 4)
				UIHelpers.addStroke(card, Color3.fromRGB(186, 206, 228), 1)

				UIHelpers.createAppIcon(card, "drive", UDim2.fromOffset(40, 40), UDim2.fromOffset(26, 34), Vector2.new(0.5, 0.5))

				local dName = Instance.new("TextLabel")
				dName.Size = UDim2.new(1, -58, 0, 20)
				dName.Position = UDim2.fromOffset(52, 8)
				dName.BackgroundTransparency = 1
				dName.Text = part.driveTitle
				dName.TextXAlignment = Enum.TextXAlignment.Left
				dName.TextColor3 = Color3.fromRGB(20, 28, 42)
				dName.Font = Enum.Font.SourceSansSemibold
				dName.TextSize = 14
				dName.Parent = card

				local usedRatio = math.clamp((part.totalGB - part.freeGB) / math.max(1, part.totalGB), 0.05, 0.98)
				local barTrack, barFill = UIHelpers.createProgressBar(card, UDim2.fromOffset(176, 13), UDim2.fromOffset(52, 30), usedRatio)
				barFill.BackgroundColor3 = (usedRatio > 0.88) and Color3.fromRGB(214, 54, 42) or Color3.fromRGB(44, 152, 228)
				barTrack.BackgroundColor3 = Color3.fromRGB(224, 230, 238)

				local capLbl = Instance.new("TextLabel")
				capLbl.Size = UDim2.new(1, -58, 0, 16)
				capLbl.Position = UDim2.fromOffset(52, 46)
				capLbl.BackgroundTransparency = 1
				capLbl.Text = string.format("%.1f ГБ свободно из %.1f ГБ", part.freeGB, part.totalGB)
				capLbl.TextXAlignment = Enum.TextXAlignment.Left
				capLbl.TextColor3 = Color3.fromRGB(82, 96, 114)
				capLbl.Font = Enum.Font.SourceSans
				capLbl.TextSize = 12
				capLbl.Parent = card

				card.Activated:Connect(function()
					SoundFX.playNavigate()
					renderLocation("drive_" .. part.id)
				end)
			end
			detailsLbl.Text = string.format("%s  |  ОЗУ: 4.00 ГБ  |  Сборка 7601 SP1", fs.computerName)
			mainScroll.CanvasSize = UDim2.fromOffset(0, 260)

		elseif loc == "downloads" then
			addrInput.Text = "Компьютер > Локальный диск (C:) > Пользователи > " .. fs.username .. " > Загрузки"
			win:setTitle("Загрузки")
			local y = 10
			if #fs.downloads == 0 then
				local empty = Instance.new("TextLabel")
				empty.Size = UDim2.new(1, -32, 0, 64)
				empty.Position = UDim2.fromOffset(16, 18)
				empty.BackgroundTransparency = 1
				empty.Text = "Папка «Загрузки» пуста.\nСкачайте игры или программы через браузер Internet Explorer."
				empty.TextWrapped = true
				empty.TextColor3 = Color3.fromRGB(98, 112, 132)
				empty.Font = Enum.Font.SourceSans
				empty.TextSize = 15
				empty.Parent = mainScroll
			else
				for _, dl in ipairs(fs.downloads) do
					local row = Instance.new("Frame")
					row.Size = UDim2.new(1, -24, 0, 44)
					row.Position = UDim2.fromOffset(12, y)
					row.BackgroundColor3 = Color3.fromRGB(246, 250, 255)
					row.BorderSizePixel = 0
					row.Parent = mainScroll
					UIHelpers.addCorner(row, 4)
					UIHelpers.addStroke(row, Color3.fromRGB(204, 218, 236), 1)

					UIHelpers.createAppIcon(row, dl.iconType, UDim2.fromOffset(28, 28), UDim2.fromOffset(22, 22), Vector2.new(0.5, 0.5))

					local inf = Instance.new("TextLabel")
					inf.Size = UDim2.new(1, -160, 1, 0)
					inf.Position = UDim2.fromOffset(44, 0)
					inf.BackgroundTransparency = 1
					inf.Text = dl.fileName .. "  (" .. dl.sizeText .. ") — " .. dl.downloadedAt
					inf.TextXAlignment = Enum.TextXAlignment.Left
					inf.TextColor3 = Color3.fromRGB(22, 30, 44)
					inf.Font = Enum.Font.SourceSans
					inf.TextSize = 14
					inf.Parent = row

					UIHelpers.createAeroButton(row, "Запустить", UDim2.fromOffset(96, 28), UDim2.new(1, -106, 0.5, -14), function()
						if launchApp then
							launchApp("installer", dl.installerKey)
						end
					end).TextSize = 13

					y += 50
				end
			end
			detailsLbl.Text = "Загруженных установочных пакетов: " .. tostring(#fs.downloads)
			mainScroll.CanvasSize = UDim2.fromOffset(0, y + 16)

		elseif loc == "documents" then
			addrInput.Text = "Библиотеки > Документы"
			win:setTitle("Документы")
			local y = 10
			for _, doc in ipairs(fs.documents) do
				local row = Instance.new("Frame")
				row.Size = UDim2.new(1, -24, 0, 40)
				row.Position = UDim2.fromOffset(12, y)
				row.BackgroundColor3 = Color3.fromRGB(248, 251, 255)
				row.BorderSizePixel = 0
				row.Parent = mainScroll
				UIHelpers.addCorner(row, 3)
				UIHelpers.addStroke(row, Color3.fromRGB(210, 222, 238), 1)

				UIHelpers.createAppIcon(row, "notepad", UDim2.fromOffset(24, 24), UDim2.fromOffset(20, 20), Vector2.new(0.5, 0.5))

				local nl = Instance.new("TextLabel")
				nl.Size = UDim2.new(1, -210, 1, 0)
				nl.Position = UDim2.fromOffset(38, 0)
				nl.BackgroundTransparency = 1
				nl.Text = doc.name .. "  [" .. (doc.encoding or "UTF-8") .. "]"
				nl.TextXAlignment = Enum.TextXAlignment.Left
				nl.TextColor3 = Color3.fromRGB(22, 30, 44)
				nl.Font = Enum.Font.SourceSans
				nl.TextSize = 14
				nl.Parent = row

				UIHelpers.createAeroButton(row, "Открыть", UDim2.fromOffset(74, 26), UDim2.new(1, -168, 0.5, -13), function()
					if launchApp then
						launchApp("notepad", doc.name)
					end
				end).TextSize = 13

				UIHelpers.createAeroButton(row, "Копия...", UDim2.fromOffset(80, 26), UDim2.new(1, -88, 0.5, -13), function()
					startCopyOperation(doc)
				end).TextSize = 13

				y += 44
			end
			detailsLbl.Text = "Документов в библиотеке: " .. tostring(#fs.documents)
			mainScroll.CanvasSize = UDim2.fromOffset(0, y + 16)

		elseif loc == "pictures" then
			addrInput.Text = "Библиотеки > Изображения"
			win:setTitle("Изображения")
			local y = 10
			for _, pic in ipairs(fs.pictures) do
				local row = UIHelpers.createAeroButton(
					mainScroll,
					"  " .. pic.name .. "  (" .. pic.format .. " • " .. pic.created .. ")",
					UDim2.new(1, -24, 0, 36),
					UDim2.fromOffset(12, y),
					function()
						if launchApp then
							launchApp("snip", "gallery")
						end
					end
				)
				row.TextXAlignment = Enum.TextXAlignment.Left
				y += 40
			end
			detailsLbl.Text = "Изображений и скриншотов: " .. tostring(#fs.pictures)
			mainScroll.CanvasSize = UDim2.fromOffset(0, y + 16)

		elseif loc == "desktop" then
			addrInput.Text = "Компьютер > Локальный диск (C:) > Пользователи > " .. fs.username .. " > Рабочий стол"
			win:setTitle("Рабочий стол")
			local y = 10
			for _, sc in ipairs(fs.desktopShortcuts) do
				local row = UIHelpers.createAeroButton(
					mainScroll,
					"  " .. sc.title .. (sc.encryptedSuffix and ".WNCRY" or ".lnk"),
					UDim2.new(1, -24, 0, 32),
					UDim2.fromOffset(12, y),
					function()
						if launchApp then
							launchApp(sc.encryptedSuffix and "wannacry" or sc.appId, sc.arg)
						end
					end
				)
				row.TextXAlignment = Enum.TextXAlignment.Left
				y += 36
			end
			detailsLbl.Text = "Значков рабочего стола: " .. tostring(#fs.desktopShortcuts)
			mainScroll.CanvasSize = UDim2.fromOffset(0, y + 16)

		elseif loc == "recycle" then
			addrInput.Text = "Корзина"
			win:setTitle("Корзина")

			local emptyBtn = UIHelpers.createAeroButton(cmdBar, "Очистить корзину", UDim2.fromOffset(132, 22), UDim2.fromOffset(144, 4), function()
				fs:emptyRecycleBin()
				renderLocation("recycle")
			end)
			emptyBtn.TextSize = 13

			local restoreAllBtn = UIHelpers.createAeroButton(cmdBar, "Восстановить все объекты", UDim2.fromOffset(172, 22), UDim2.fromOffset(282, 4), function()
				while #fs.recycleBin > 0 do
					fs:restoreRecycleItem(1)
				end
				renderLocation("recycle")
			end)
			restoreAllBtn.TextSize = 13

			local y = 12
			if #fs.recycleBin == 0 then
				local emp = Instance.new("TextLabel")
				emp.Size = UDim2.new(1, -32, 0, 48)
				emp.Position = UDim2.fromOffset(16, 18)
				emp.BackgroundTransparency = 1
				emp.Text = "Корзина пуста."
				emp.TextColor3 = Color3.fromRGB(102, 116, 134)
				emp.Font = Enum.Font.SourceSans
				emp.TextSize = 16
				emp.Parent = mainScroll
			else
				for idx, item in ipairs(fs.recycleBin) do
					local row = Instance.new("Frame")
					row.Size = UDim2.new(1, -24, 0, 38)
					row.Position = UDim2.fromOffset(12, y)
					row.BackgroundColor3 = Color3.fromRGB(248, 250, 254)
					row.BorderSizePixel = 0
					row.Parent = mainScroll
					UIHelpers.addStroke(row, Color3.fromRGB(210, 220, 234), 1)

					local lbl = Instance.new("TextLabel")
					lbl.Size = UDim2.new(1, -138, 1, 0)
					lbl.Position = UDim2.fromOffset(12, 0)
					lbl.BackgroundTransparency = 1
					lbl.Text = item.name .. "  (Удалено: " .. tostring(item.deletedAt or "") .. ")"
					lbl.TextXAlignment = Enum.TextXAlignment.Left
					lbl.TextColor3 = Color3.fromRGB(24, 32, 44)
					lbl.Font = Enum.Font.SourceSans
					lbl.TextSize = 14
					lbl.Parent = row

					UIHelpers.createAeroButton(row, "Восстановить", UDim2.fromOffset(112, 26), UDim2.new(1, -120, 0.5, -13), function()
						fs:restoreRecycleItem(idx)
						renderLocation("recycle")
					end).TextSize = 13
					y += 42
				end
			end
			detailsLbl.Text = "Объектов в Корзине: " .. tostring(#fs.recycleBin)
			mainScroll.CanvasSize = UDim2.fromOffset(0, y + 16)

		else
			-- Содержимое дисков C:, D:, E:
			addrInput.Text = "Компьютер > Локальный диск (" .. string.sub(loc, -1) .. ":)"
			win:setTitle("Диск (" .. string.sub(loc, -1) .. ":)")
			local folders = (loc == "drive_C")
					and {
						{ name = "Windows", warn = false },
						{ name = "Windows\\System32 (Системное ядро ОС)", bsod = true },
						{ name = "Program Files", warn = false },
						{ name = "Users\\" .. fs.username, gotoLoc = "documents" },
					}
				or {
					{ name = "Games", warn = false },
					{ name = "Backups (Архивы восстановления)", warn = false },
				}

			local y = 12
			for _, f in ipairs(folders) do
				local row = Instance.new("Frame")
				row.Size = UDim2.new(1, -24, 0, 38)
				row.Position = UDim2.fromOffset(12, y)
				row.BackgroundColor3 = Color3.fromRGB(248, 251, 255)
				row.BorderSizePixel = 0
				row.Parent = mainScroll
				UIHelpers.addStroke(row, Color3.fromRGB(212, 224, 238), 1)

				UIHelpers.createAppIcon(row, "folder", UDim2.fromOffset(24, 24), UDim2.fromOffset(20, 19), Vector2.new(0.5, 0.5))

				local fl = Instance.new("TextLabel")
				fl.Size = UDim2.new(1, -180, 1, 0)
				fl.Position = UDim2.fromOffset(38, 0)
				fl.BackgroundTransparency = 1
				fl.Text = f.name
				fl.TextXAlignment = Enum.TextXAlignment.Left
				fl.TextColor3 = Color3.fromRGB(22, 30, 44)
				fl.Font = Enum.Font.SourceSans
				fl.TextSize = 14
				fl.Parent = row

				if f.bsod then
					local dangerBtn = UIHelpers.createAeroButton(row, "Удалить System32", UDim2.fromOffset(132, 26), UDim2.new(1, -142, 0.5, -13), function()
						if onTriggerBSOD then
							onTriggerBSOD()
						end
					end)
					dangerBtn.TextSize = 12
					dangerBtn.TextColor3 = Color3.fromRGB(168, 24, 24)
				elseif f.gotoLoc then
					UIHelpers.createAeroButton(row, "Открыть", UDim2.fromOffset(88, 26), UDim2.new(1, -98, 0.5, -13), function()
						renderLocation(f.gotoLoc)
					end).TextSize = 13
				end
				y += 42
			end
			detailsLbl.Text = "Файловая система: NTFS  |  Состояние диска: Исправен"
			mainScroll.CanvasSize = UDim2.fromOffset(0, y + 16)
		end
	end

	backBtn.Activated:Connect(function()
		renderLocation("computer")
	end)

	searchBox:GetPropertyChangedSignal("Text"):Connect(function()
		renderLocation(currentLoc)
	end)

	win.navigateExplorer = renderLocation
	renderLocation(currentLoc)
	return win
end

return ExplorerApp
