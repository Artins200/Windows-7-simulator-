--!nonstrict
-- Проводник Windows 7 ("Компьютер", Локальные диски C:/D:/E:, Загрузки, Документы, Корзина, пасхалка System32)

local UIHelpers = require(script.Parent.Parent.UIHelpers)
local SoundFX = require(script.Parent.Parent.SoundFX)

local ExplorerApp = {}

function ExplorerApp.open(wm: any, fs: any, initialSection: string?, appLauncher: ((string, any?) -> ())?, triggerBSOD: (() -> ())?)
	local currentSection = initialSection or "root"

	local existing = wm:getWindowByApp("explorer")
	if existing then
		wm:focusWindow(existing.id)
		if existing.navigateSection then
			existing.navigateSection(currentSection)
		end
		return existing
	end

	local unsubscribe: (() -> ())? = nil

	local win = wm:createWindow({
		id = "app_explorer",
		appId = "explorer",
		title = "Компьютер",
		iconType = "computer",
		processName = "explorer_win.exe",
		width = 660,
		height = 420,
		onClose = function()
			if unsubscribe then
				unsubscribe()
			end
		end,
	})

	local root = win.content
	root.BackgroundColor3 = Color3.fromRGB(255, 255, 255)

	-- Верхняя адресная панель Aero Explorer
	local navBar = Instance.new("Frame")
	navBar.Size = UDim2.new(1, 0, 0, 36)
	navBar.BackgroundColor3 = Color3.fromRGB(228, 238, 250)
	navBar.BorderSizePixel = 0
	navBar.Parent = root
	UIHelpers.addGradient(navBar, Color3.fromRGB(244, 249, 255), Color3.fromRGB(212, 226, 244), 90)
	UIHelpers.addStroke(navBar, Color3.fromRGB(178, 194, 214), 1)

	local upBtn = UIHelpers.createAeroButton(navBar, "◄ Компьютер", UDim2.fromOffset(100, 24), UDim2.fromOffset(8, 6))
	upBtn.TextSize = 13

	local pathBox = Instance.new("Frame")
	pathBox.Size = UDim2.new(1, -124, 0, 24)
	pathBox.Position = UDim2.fromOffset(114, 6)
	pathBox.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	pathBox.BorderSizePixel = 0
	pathBox.Parent = navBar
	UIHelpers.addCorner(pathBox, 2)
	UIHelpers.addStroke(pathBox, Color3.fromRGB(142, 164, 188), 1)

	local pathLbl = Instance.new("TextLabel")
	pathLbl.Size = UDim2.new(1, -12, 1, 0)
	pathLbl.Position = UDim2.fromOffset(8, 0)
	pathLbl.BackgroundTransparency = 1
	pathLbl.Text = "🖥️  Компьютер"
	pathLbl.TextXAlignment = Enum.TextXAlignment.Left
	pathLbl.TextColor3 = Color3.fromRGB(24, 34, 48)
	pathLbl.Font = Enum.Font.SourceSans
	pathLbl.TextSize = 15
	pathLbl.Parent = pathBox

	-- Левая боковая панель переходов
	local sidePane = Instance.new("Frame")
	sidePane.Size = UDim2.new(0, 168, 1, -36)
	sidePane.Position = UDim2.fromOffset(0, 36)
	sidePane.BackgroundColor3 = Color3.fromRGB(242, 246, 252)
	sidePane.BorderSizePixel = 0
	sidePane.Parent = root
	UIHelpers.addStroke(sidePane, Color3.fromRGB(214, 224, 236), 1)

	local bodyScroll = Instance.new("ScrollingFrame")
	bodyScroll.Size = UDim2.new(1, -168, 1, -36)
	bodyScroll.Position = UDim2.fromOffset(168, 36)
	bodyScroll.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	bodyScroll.BorderSizePixel = 0
	bodyScroll.CanvasSize = UDim2.new(0, 0, 0, 380)
	bodyScroll.ScrollBarThickness = 8
	bodyScroll.Parent = root

	local renderSection: (string) -> ()

	local navItems = {
		{ id = "root", label = "🖥️  Компьютер" },
		{ id = "downloads", label = "⬇️  Загрузки" },
		{ id = "desktop", label = "🪟  Рабочий стол" },
		{ id = "documents", label = "📄  Документы" },
		{ id = "drive_C", label = "💽  Локальный диск (C:)" },
		{ id = "drive_D", label = "💽  Диск (D:)" },
		{ id = "drive_E", label = "💽  Новый том (E:)" },
		{ id = "recycle", label = "♻️  Корзина" },
	}

	local navButtons = {}
	for idx, item in ipairs(navItems) do
		local nb = Instance.new("TextButton")
		nb.Size = UDim2.new(1, -12, 0, 26)
		nb.Position = UDim2.fromOffset(6, 8 + (idx - 1) * 30)
		nb.BackgroundColor3 = Color3.fromRGB(242, 246, 252)
		nb.BorderSizePixel = 0
		nb.AutoButtonColor = false
		nb.Text = "  " .. item.label
		nb.TextXAlignment = Enum.TextXAlignment.Left
		nb.TextColor3 = Color3.fromRGB(26, 38, 56)
		nb.Font = Enum.Font.SourceSans
		nb.TextSize = 14
		nb.Parent = sidePane
		UIHelpers.addCorner(nb, 3)
		table.insert(navButtons, { id = item.id, btn = nb })

		nb.Activated:Connect(function()
			SoundFX.playClick()
			renderSection(item.id)
		end)
	end

	upBtn.Activated:Connect(function()
		renderSection("root")
	end)

	local function addHeader(text: string, y: number)
		local h = Instance.new("TextLabel")
		h.Size = UDim2.new(1, -28, 0, 24)
		h.Position = UDim2.fromOffset(14, y)
		h.BackgroundTransparency = 1
		h.Text = text
		h.TextXAlignment = Enum.TextXAlignment.Left
		h.TextColor3 = Color3.fromRGB(30, 82, 156)
		h.Font = Enum.Font.SourceSansSemibold
		h.TextSize = 16
		h.Parent = bodyScroll
	end

	renderSection = function(sec: string)
		currentSection = sec
		for _, ch in ipairs(bodyScroll:GetChildren()) do
			ch:Destroy()
		end
		for _, nb in ipairs(navButtons) do
			nb.btn.BackgroundColor3 = (nb.id == sec) and Color3.fromRGB(204, 230, 255) or Color3.fromRGB(242, 246, 252)
		end

		if sec == "root" then
			win:setTitle("Компьютер")
			pathLbl.Text = "🖥️  Компьютер"
			addHeader("Жёсткие диски (" .. tostring(#fs.partitions) .. ")", 10)

			for idx, part in ipairs(fs.partitions) do
				local card = Instance.new("TextButton")
				card.Size = UDim2.fromOffset(218, 72)
				card.Position = UDim2.fromOffset(14 + ((idx - 1) % 2) * 228, 40 + math.floor((idx - 1) / 2) * 82)
				card.BackgroundColor3 = Color3.fromRGB(246, 250, 255)
				card.BorderSizePixel = 0
				card.AutoButtonColor = false
				card.Text = ""
				card.Parent = bodyScroll
				UIHelpers.addCorner(card, 4)
				UIHelpers.addStroke(card, Color3.fromRGB(190, 212, 236), 1)

				UIHelpers.createAppIcon(card, "drive", UDim2.fromOffset(38, 38), UDim2.fromOffset(26, 36), Vector2.new(0.5, 0.5))

				local dTitle = Instance.new("TextLabel")
				dTitle.Size = UDim2.new(1, -56, 0, 20)
				dTitle.Position = UDim2.fromOffset(50, 8)
				dTitle.BackgroundTransparency = 1
				dTitle.Text = part.driveTitle
				dTitle.TextXAlignment = Enum.TextXAlignment.Left
				dTitle.TextColor3 = Color3.fromRGB(20, 30, 46)
				dTitle.Font = Enum.Font.SourceSansSemibold
				dTitle.TextSize = 14
				dTitle.Parent = card

				local usedRatio = math.clamp((part.totalGB - part.freeGB) / math.max(0.1, part.totalGB), 0.04, 0.98)
				local barTrack = Instance.new("Frame")
				barTrack.Size = UDim2.new(1, -60, 0, 13)
				barTrack.Position = UDim2.fromOffset(50, 30)
				barTrack.BackgroundColor3 = Color3.fromRGB(224, 230, 238)
				barTrack.BorderSizePixel = 0
				barTrack.Parent = card
				UIHelpers.addStroke(barTrack, Color3.fromRGB(162, 174, 190), 1)

				local barFill = Instance.new("Frame")
				barFill.Size = UDim2.fromScale(usedRatio, 1)
				barFill.BackgroundColor3 = (usedRatio > 0.88) and Color3.fromRGB(214, 52, 42) or Color3.fromRGB(42, 148, 218)
				barFill.BorderSizePixel = 0
				barFill.Parent = barTrack

				local capLbl = Instance.new("TextLabel")
				capLbl.Size = UDim2.new(1, -56, 0, 18)
				capLbl.Position = UDim2.fromOffset(50, 46)
				capLbl.BackgroundTransparency = 1
				capLbl.Text = string.format("%.1f ГБ свободно из %.1f ГБ", part.freeGB, part.totalGB)
				capLbl.TextXAlignment = Enum.TextXAlignment.Left
				capLbl.TextColor3 = Color3.fromRGB(86, 98, 114)
				capLbl.Font = Enum.Font.SourceSans
				capLbl.TextSize = 12
				capLbl.Parent = card

				card.Activated:Connect(function()
					SoundFX.playClick()
					renderSection("drive_" .. part.id)
				end)
			end

			addHeader("Быстрый переход к папкам пользователя", 214)
			UIHelpers.createAeroButton(bodyScroll, "⬇️ Открыть папку «Загрузки» (" .. tostring(#fs.downloads) .. ")", UDim2.fromOffset(230, 28), UDim2.fromOffset(14, 244), function()
				renderSection("downloads")
			end).TextSize = 14
			UIHelpers.createAeroButton(bodyScroll, "📄 Открыть «Документы» (" .. tostring(#fs.documents) .. ")", UDim2.fromOffset(210, 28), UDim2.fromOffset(252, 244), function()
				renderSection("documents")
			end).TextSize = 14

		elseif sec == "downloads" then
			win:setTitle("Загрузки")
			pathLbl.Text = "🖥️  Компьютер ▸ Локальный диск (C:) ▸ Users ▸ " .. fs.username .. " ▸ Загрузки"
			addHeader("Скачанные программы из Internet Explorer", 10)

			if #fs.downloads == 0 then
				local empty = Instance.new("TextLabel")
				empty.Size = UDim2.new(1, -40, 0, 60)
				empty.Position = UDim2.fromOffset(20, 44)
				empty.BackgroundTransparency = 1
				empty.TextWrapped = true
				empty.Text = "Папка пуста. Откройте Internet Explorer и скачайте игры (Subloxy Serf, ROBLOX 2012 и др.)!"
				empty.TextColor3 = Color3.fromRGB(110, 122, 138)
				empty.Font = Enum.Font.SourceSans
				empty.TextSize = 15
				empty.Parent = bodyScroll
			else
				for idx, dl in ipairs(fs.downloads) do
					local row = Instance.new("Frame")
					row.Size = UDim2.new(1, -28, 0, 46)
					row.Position = UDim2.fromOffset(14, 40 + (idx - 1) * 52)
					row.BackgroundColor3 = Color3.fromRGB(246, 250, 255)
					row.BorderSizePixel = 0
					row.Parent = bodyScroll
					UIHelpers.addCorner(row, 4)
					UIHelpers.addStroke(row, Color3.fromRGB(198, 214, 234), 1)

					UIHelpers.createAppIcon(row, dl.iconType, UDim2.fromOffset(28, 28), UDim2.fromOffset(22, 23), Vector2.new(0.5, 0.5))

					local fn = Instance.new("TextLabel")
					fn.Size = UDim2.new(1, -170, 0, 22)
					fn.Position = UDim2.fromOffset(44, 4)
					fn.BackgroundTransparency = 1
					fn.Text = dl.fileName
					fn.TextXAlignment = Enum.TextXAlignment.Left
					fn.TextColor3 = Color3.fromRGB(20, 28, 42)
					fn.Font = Enum.Font.SourceSansSemibold
					fn.TextSize = 15
					fn.Parent = row

					local sub = Instance.new("TextLabel")
					sub.Size = UDim2.new(1, -170, 0, 18)
					sub.Position = UDim2.fromOffset(44, 24)
					sub.BackgroundTransparency = 1
					sub.Text = dl.title .. "  •  " .. dl.sizeText
					sub.TextXAlignment = Enum.TextXAlignment.Left
					sub.TextColor3 = Color3.fromRGB(92, 106, 124)
					sub.Font = Enum.Font.SourceSans
					sub.TextSize = 13
					sub.Parent = row

					UIHelpers.createAeroButton(row, "▶ Запустить", UDim2.fromOffset(104, 28), UDim2.new(1, -114, 0.5, -14), function()
						if appLauncher then
							appLauncher("installer", dl.installerId)
						end
					end).TextSize = 14
				end
				bodyScroll.CanvasSize = UDim2.new(0, 0, 0, math.max(360, 50 + #fs.downloads * 54))
			end

		elseif sec == "documents" then
			win:setTitle("Документы")
			pathLbl.Text = "🖥️  Компьютер ▸ Users ▸ " .. fs.username .. " ▸ Документы"
			addHeader("Текстовые документы", 10)
			for idx, doc in ipairs(fs.documents) do
				local row = Instance.new("Frame")
				row.Size = UDim2.new(1, -28, 0, 40)
				row.Position = UDim2.fromOffset(14, 40 + (idx - 1) * 46)
				row.BackgroundColor3 = Color3.fromRGB(248, 251, 255)
				row.BorderSizePixel = 0
				row.Parent = bodyScroll
				UIHelpers.addCorner(row, 4)
				UIHelpers.addStroke(row, Color3.fromRGB(206, 218, 234), 1)

				UIHelpers.createAppIcon(row, "notepad", UDim2.fromOffset(24, 24), UDim2.fromOffset(20, 20), Vector2.new(0.5, 0.5))

				local dispName = doc.name .. (fs.isEncryptedByWannaCry and ".WNCRY" or "")
				local lbl = Instance.new("TextLabel")
				lbl.Size = UDim2.new(1, -150, 1, 0)
				lbl.Position = UDim2.fromOffset(40, 0)
				lbl.BackgroundTransparency = 1
				lbl.Text = dispName .. "   (" .. doc.modified .. ")"
				lbl.TextXAlignment = Enum.TextXAlignment.Left
				lbl.TextColor3 = fs.isEncryptedByWannaCry and Color3.fromRGB(178, 26, 26) or Color3.fromRGB(24, 34, 48)
				lbl.Font = Enum.Font.SourceSans
				lbl.TextSize = 15
				lbl.Parent = row

				UIHelpers.createAeroButton(row, "Открыть", UDim2.fromOffset(88, 26), UDim2.new(1, -98, 0.5, -13), function()
					if appLauncher then
						appLauncher("notepad", doc.name)
					end
				end).TextSize = 13
			end

		elseif sec == "desktop" then
			win:setTitle("Рабочий стол")
			pathLbl.Text = "🖥️  Компьютер ▸ Users ▸ " .. fs.username .. " ▸ Рабочий стол"
			addHeader("Ярлыки на рабочем столе (" .. tostring(#fs.desktopShortcuts) .. ")", 10)
			for idx, sc in ipairs(fs.desktopShortcuts) do
				local row = Instance.new("Frame")
				row.Size = UDim2.new(1, -28, 0, 38)
				row.Position = UDim2.fromOffset(14, 40 + (idx - 1) * 42)
				row.BackgroundColor3 = Color3.fromRGB(248, 251, 255)
				row.BorderSizePixel = 0
				row.Parent = bodyScroll
				UIHelpers.addCorner(row, 3)
				UIHelpers.addStroke(row, Color3.fromRGB(210, 222, 236), 1)

				UIHelpers.createAppIcon(row, sc.encryptedSuffix and "wannacry" or sc.iconType, UDim2.fromOffset(22, 22), UDim2.fromOffset(18, 19), Vector2.new(0.5, 0.5))

				local lbl = Instance.new("TextLabel")
				lbl.Size = UDim2.new(1, -140, 1, 0)
				lbl.Position = UDim2.fromOffset(38, 0)
				lbl.BackgroundTransparency = 1
				lbl.Text = sc.title .. (sc.encryptedSuffix and ".WNCRY" or "")
				lbl.TextXAlignment = Enum.TextXAlignment.Left
				lbl.TextColor3 = Color3.fromRGB(22, 32, 46)
				lbl.Font = Enum.Font.SourceSans
				lbl.TextSize = 15
				lbl.Parent = row

				UIHelpers.createAeroButton(row, "Открыть", UDim2.fromOffset(84, 24), UDim2.new(1, -94, 0.5, -12), function()
					if appLauncher then
						appLauncher(sc.appId, sc.arg)
					end
				end).TextSize = 13
			end
			bodyScroll.CanvasSize = UDim2.new(0, 0, 0, math.max(360, 50 + #fs.desktopShortcuts * 44))

		elseif sec == "drive_C" or sec == "drive_D" or sec == "drive_E" then
			local letter = string.sub(sec, -1) .. ":"
			win:setTitle("Локальный диск (" .. letter .. ")")
			pathLbl.Text = "🖥️  Компьютер ▸ Локальный диск (" .. letter .. ")"
			addHeader("Содержимое диска " .. letter, 10)

			local folders = (letter == "C:")
					and {
						{ name = "Windows", desc = "Системные файлы ОС Windows 7" },
						{ name = "Program Files", desc = "Установленные игры и приложения" },
						{ name = "Users", desc = "Профиль пользователя " .. fs.username },
						{ name = "System32 (НЕ ТРОГАТЬ!)", desc = "Критическое ядро системы", isSys32 = true },
					}
				or {
					{ name = "Games_Backup_2011", desc = "Архив старых сохранений" },
					{ name = "Music_MP3", desc = "Любимые треки 2010 года" },
				}

			for idx, f in ipairs(folders) do
				local row = Instance.new("Frame")
				row.Size = UDim2.new(1, -28, 0, 44)
				row.Position = UDim2.fromOffset(14, 40 + (idx - 1) * 50)
				row.BackgroundColor3 = f.isSys32 and Color3.fromRGB(255, 244, 242) or Color3.fromRGB(248, 251, 255)
				row.BorderSizePixel = 0
				row.Parent = bodyScroll
				UIHelpers.addCorner(row, 4)
				UIHelpers.addStroke(row, f.isSys32 and Color3.fromRGB(224, 148, 142) or Color3.fromRGB(206, 218, 234), 1)

				UIHelpers.createAppIcon(row, "folder", UDim2.fromOffset(26, 26), UDim2.fromOffset(20, 22), Vector2.new(0.5, 0.5))

				local nm = Instance.new("TextLabel")
				nm.Size = UDim2.new(1, -180, 0, 22)
				nm.Position = UDim2.fromOffset(42, 4)
				nm.BackgroundTransparency = 1
				nm.Text = f.name
				nm.TextXAlignment = Enum.TextXAlignment.Left
				nm.TextColor3 = Color3.fromRGB(22, 32, 46)
				nm.Font = Enum.Font.SourceSansSemibold
				nm.TextSize = 15
				nm.Parent = row

				local ds = Instance.new("TextLabel")
				ds.Size = UDim2.new(1, -180, 0, 18)
				ds.Position = UDim2.fromOffset(42, 23)
				ds.BackgroundTransparency = 1
				ds.Text = f.desc
				ds.TextXAlignment = Enum.TextXAlignment.Left
				ds.TextColor3 = Color3.fromRGB(98, 110, 126)
				ds.Font = Enum.Font.SourceSans
				ds.TextSize = 13
				ds.Parent = row

				if f.isSys32 then
					local delBtn = UIHelpers.createAeroButton(row, "🗑 Удалить System32", UDim2.fromOffset(136, 26), UDim2.new(1, -144, 0.5, -13), function()
						if triggerBSOD then
							triggerBSOD()
						end
					end)
					delBtn.TextSize = 12
					delBtn.TextColor3 = Color3.fromRGB(168, 24, 24)
				end
			end

		elseif sec == "recycle" then
			win:setTitle("Корзина")
			pathLbl.Text = "♻️  Корзина"
			addHeader("Удалённые объекты (" .. tostring(#fs.recycleBin) .. ")", 10)

			UIHelpers.createAeroButton(bodyScroll, "🧹 Очистить корзину", UDim2.fromOffset(148, 26), UDim2.new(1, -162, 0, 8), function()
				fs:emptyRecycleBin()
				SoundFX.playClick()
				renderSection("recycle")
			end).TextSize = 13

			if #fs.recycleBin == 0 then
				local empty = Instance.new("TextLabel")
				empty.Size = UDim2.new(1, -40, 0, 40)
				empty.Position = UDim2.fromOffset(20, 46)
				empty.BackgroundTransparency = 1
				empty.Text = "Корзина пуста."
				empty.TextColor3 = Color3.fromRGB(112, 124, 140)
				empty.Font = Enum.Font.SourceSans
				empty.TextSize = 15
				empty.Parent = bodyScroll
			else
				for idx, item in ipairs(fs.recycleBin) do
					local row = Instance.new("Frame")
					row.Size = UDim2.new(1, -28, 0, 38)
					row.Position = UDim2.fromOffset(14, 44 + (idx - 1) * 42)
					row.BackgroundColor3 = Color3.fromRGB(248, 250, 254)
					row.BorderSizePixel = 0
					row.Parent = bodyScroll
					UIHelpers.addCorner(row, 3)
					UIHelpers.addStroke(row, Color3.fromRGB(210, 220, 232), 1)

					local lbl = Instance.new("TextLabel")
					lbl.Size = UDim2.new(1, -24, 1, 0)
					lbl.Position = UDim2.fromOffset(12, 0)
					lbl.BackgroundTransparency = 1
					lbl.Text = "📄  " .. item.name .. "   —   " .. item.sizeText .. " (" .. item.originalPath .. ")"
					lbl.TextXAlignment = Enum.TextXAlignment.Left
					lbl.TextColor3 = Color3.fromRGB(48, 58, 72)
					lbl.Font = Enum.Font.SourceSans
					lbl.TextSize = 14
					lbl.Parent = row
				end
			end
		end
	end

	unsubscribe = fs:onChanged(function()
		if win.frame and win.frame.Parent then
			renderSection(currentSection)
		end
	end)

	win.navigateSection = renderSection
	renderSection(currentSection)
	return win
end

return ExplorerApp
