--!nonstrict
-- Почти точная копия Internet Explorer 8 / 9 из Windows 7!
-- Поддерживает вкладки, круглые кнопки Назад/Вперёд, адресную строку, поиск Bing, панель избранного,
-- жёлтую нижнюю панель загрузок IE9 ("Выполнить / Сохранить") и 6 полноценных интерактивных сайтов!

local Config = require(script.Parent.Parent.Config)
local UIHelpers = require(script.Parent.Parent.UIHelpers)
local SoundFX = require(script.Parent.Parent.SoundFX)
local FlashGamesWidget = require(script.Parent.FlashGamesWidget)

local InternetExplorerApp = {}

local function normalizeUrl(raw: string): string
	local s = string.lower(string.gsub(raw, "^%s*(.-)%s*$", "%1"))
	if s == "" then
		return "http://www.bing.com"
	end
	if string.find(s, "subloxy") or string.find(s, "subway") then
		return "http://www.subloxyserf.com"
	elseif string.find(s, "free%-robux") or string.find(s, "vzlom") or string.find(s, "робукс") or string.find(s, "накрут") then
		return "http://free-robux-generator-2017.ru"
	elseif string.find(s, "roblox") or string.find(s, "роблокс") then
		return "http://www.roblox.com"
	elseif string.find(s, "flash") or string.find(s, "флеш") or string.find(s, "miniclip") or string.find(s, "y8") then
		return "http://www.flashmir.ru"
	elseif string.find(s, "kasper") or string.find(s, "антивирус") or string.find(s, "antivirus") then
		return "http://www.kasperblox.ru"
	elseif string.find(s, "bing") or string.find(s, "msn") or string.find(s, "google") or string.find(s, "yandex") then
		return "http://www.bing.com"
	end
	return "http://www.bing.com/?q=" .. s
end

local function pageTitleForUrl(url: string): string
	if string.find(url, "subloxyserf") then
		return "Subloxy Serf PC — Скачать игру"
	elseif string.find(url, "free%-robux") then
		return "999,999 ROBUX БЕСПЛАТНО 100% НЕ ОБМАН!"
	elseif string.find(url, "roblox%.com") then
		return "ROBLOX.com — Free Online Games (2012)"
	elseif string.find(url, "flashmir") then
		return "FlashMir.ru — Флеш Игры Онлайн!"
	elseif string.find(url, "kasperblox") then
		return "KasperBlox Антивирус 2012"
	end
	return "Bing — Поиск в Интернете"
end

function InternetExplorerApp.open(wm: any, fs: any, initialUrl: string?, appLauncher: (string, any?) -> ())
	local existing = wm:getWindowByApp("ie")
	if existing then
		wm:focusWindow(existing.id)
		if initialUrl and existing.navigateTo then
			existing.navigateTo(initialUrl)
		end
		return existing
	end

	local flashCleanup: (() -> ())? = nil

	local win = wm:createWindow({
		id = "app_ie",
		appId = "ie",
		title = "Bing — Windows Internet Explorer",
		iconType = "ie",
		processName = "iexplore.exe",
		width = 760,
		height = 490,
		onClose = function()
			if flashCleanup then
				flashCleanup()
				flashCleanup = nil
			end
		end,
	})

	local root = win.content
	root.BackgroundColor3 = Color3.fromRGB(232, 240, 250)

	-- 1. Верхняя панель Aero Internet Explorer (Назад/Вперёд + Адресная строка + Поиск Bing)
	local chromeTop = Instance.new("Frame")
	chromeTop.Size = UDim2.new(1, 0, 0, 38)
	chromeTop.BackgroundColor3 = Color3.fromRGB(205, 224, 246)
	chromeTop.BorderSizePixel = 0
	chromeTop.Parent = root
	UIHelpers.addGradient(chromeTop, Color3.fromRGB(234, 244, 255), Color3.fromRGB(186, 212, 240), 90)

	-- Круглые синие кнопки Назад и Вперёд в стиле IE8/IE9
	local backBtn = Instance.new("TextButton")
	backBtn.Size = UDim2.fromOffset(30, 30)
	backBtn.Position = UDim2.fromOffset(6, 4)
	backBtn.BackgroundColor3 = Color3.fromRGB(36, 128, 224)
	backBtn.BorderSizePixel = 0
	backBtn.Text = "◄"
	backBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	backBtn.Font = Enum.Font.GothamBold
	backBtn.TextSize = 14
	backBtn.Parent = chromeTop
	UIHelpers.addCorner(backBtn, 999)
	UIHelpers.addGradient(backBtn, Color3.fromRGB(108, 194, 255), Color3.fromRGB(22, 92, 184), 90)
	UIHelpers.addStroke(backBtn, Color3.fromRGB(18, 68, 138), 1)

	local fwdBtn = Instance.new("TextButton")
	fwdBtn.Size = UDim2.fromOffset(26, 26)
	fwdBtn.Position = UDim2.fromOffset(39, 6)
	fwdBtn.BackgroundColor3 = Color3.fromRGB(58, 142, 228)
	fwdBtn.BorderSizePixel = 0
	fwdBtn.Text = "►"
	fwdBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	fwdBtn.Font = Enum.Font.GothamBold
	fwdBtn.TextSize = 12
	fwdBtn.Parent = chromeTop
	UIHelpers.addCorner(fwdBtn, 999)
	UIHelpers.addGradient(fwdBtn, Color3.fromRGB(118, 198, 255), Color3.fromRGB(28, 102, 190), 90)
	UIHelpers.addStroke(fwdBtn, Color3.fromRGB(24, 78, 148), 1)

	-- Адресная строка URL
	local addrFrame = Instance.new("Frame")
	addrFrame.Size = UDim2.new(1, -264, 0, 26)
	addrFrame.Position = UDim2.fromOffset(72, 6)
	addrFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	addrFrame.BorderSizePixel = 0
	addrFrame.Parent = chromeTop
	UIHelpers.addCorner(addrFrame, 3)
	UIHelpers.addStroke(addrFrame, Color3.fromRGB(116, 146, 180), 1)

	UIHelpers.createAppIcon(addrFrame, "ie", UDim2.fromOffset(16, 16), UDim2.fromOffset(12, 13), Vector2.new(0.5, 0.5))

	local urlInput = Instance.new("TextBox")
	urlInput.Name = "AddressBar"
	urlInput.Size = UDim2.new(1, -56, 1, 0)
	urlInput.Position = UDim2.fromOffset(24, 0)
	urlInput.BackgroundTransparency = 1
	urlInput.ClearTextOnFocus = false
	urlInput.Text = initialUrl or "http://www.bing.com"
	urlInput.TextXAlignment = Enum.TextXAlignment.Left
	urlInput.TextColor3 = Color3.fromRGB(20, 28, 42)
	urlInput.Font = Enum.Font.SourceSans
	urlInput.TextSize = 15
	urlInput.TextTruncate = Enum.TextTruncate.AtEnd
	urlInput.Parent = addrFrame

	local refreshBtn = Instance.new("TextButton")
	refreshBtn.Size = UDim2.fromOffset(26, 24)
	refreshBtn.Position = UDim2.new(1, -27, 0, 1)
	refreshBtn.BackgroundColor3 = Color3.fromRGB(232, 242, 252)
	refreshBtn.BorderSizePixel = 0
	refreshBtn.Text = "↻"
	refreshBtn.TextColor3 = Color3.fromRGB(36, 98, 168)
	refreshBtn.Font = Enum.Font.GothamBold
	refreshBtn.TextSize = 14
	refreshBtn.Parent = addrFrame

	-- Правое поле поиска Bing
	local searchFrame = Instance.new("Frame")
	searchFrame.Size = UDim2.fromOffset(180, 26)
	searchFrame.Position = UDim2.new(1, -186, 0, 6)
	searchFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	searchFrame.BorderSizePixel = 0
	searchFrame.Parent = chromeTop
	UIHelpers.addCorner(searchFrame, 3)
	UIHelpers.addStroke(searchFrame, Color3.fromRGB(116, 146, 180), 1)

	local searchBox = Instance.new("TextBox")
	searchBox.Size = UDim2.new(1, -28, 1, 0)
	searchBox.Position = UDim2.fromOffset(6, 0)
	searchBox.BackgroundTransparency = 1
	searchBox.ClearTextOnFocus = false
	searchBox.Text = ""
	searchBox.PlaceholderText = "Поиск Bing..."
	searchBox.TextXAlignment = Enum.TextXAlignment.Left
	searchBox.TextColor3 = Color3.fromRGB(24, 32, 44)
	searchBox.Font = Enum.Font.SourceSans
	searchBox.TextSize = 14
	searchBox.Parent = searchFrame

	local searchGo = Instance.new("TextButton")
	searchGo.Size = UDim2.fromOffset(24, 24)
	searchGo.Position = UDim2.new(1, -25, 0, 1)
	searchGo.BackgroundTransparency = 1
	searchGo.Text = "🔍"
	searchGo.TextSize = 13
	searchGo.Font = Enum.Font.GothamBold
	searchGo.Parent = searchFrame

	-- 2. Панель вкладок (Tabs) + Панель избранного (Favorites Bar)
	local tabStrip = Instance.new("Frame")
	tabStrip.Size = UDim2.new(1, 0, 0, 26)
	tabStrip.Position = UDim2.fromOffset(0, 38)
	tabStrip.BackgroundColor3 = Color3.fromRGB(214, 228, 246)
	tabStrip.BorderSizePixel = 0
	tabStrip.Parent = root

	local favStrip = Instance.new("Frame")
	favStrip.Size = UDim2.new(1, 0, 0, 28)
	favStrip.Position = UDim2.fromOffset(0, 64)
	favStrip.BackgroundColor3 = Color3.fromRGB(238, 244, 252)
	favStrip.BorderSizePixel = 0
	favStrip.Parent = root
	UIHelpers.addStroke(favStrip, Color3.fromRGB(194, 208, 226), 1)

	-- 3. Область просмотра веб-страниц
	local viewportScroll = Instance.new("ScrollingFrame")
	viewportScroll.Name = "WebPageScroll"
	viewportScroll.Size = UDim2.new(1, 0, 1, -92)
	viewportScroll.Position = UDim2.fromOffset(0, 92)
	viewportScroll.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	viewportScroll.BorderSizePixel = 0
	viewportScroll.CanvasSize = UDim2.new(0, 0, 0, 520)
	viewportScroll.ScrollBarThickness = 10
	viewportScroll.Parent = root

	-- 4. Знаменитая жёлтая панель уведомлений о загрузке файла внизу окна Internet Explorer 9!
	local downloadBar = Instance.new("Frame")
	downloadBar.Name = "IEDownloadBar"
	downloadBar.Size = UDim2.new(1, -12, 0, 40)
	downloadBar.Position = UDim2.new(0, 6, 1, -44)
	downloadBar.BackgroundColor3 = Color3.fromRGB(255, 250, 224)
	downloadBar.BorderSizePixel = 0
	downloadBar.Visible = false
	downloadBar.ZIndex = 25
	downloadBar.Parent = root
	UIHelpers.addCorner(downloadBar, 3)
	UIHelpers.addStroke(downloadBar, Color3.fromRGB(218, 174, 58), 1.5)

	local dlLabel = Instance.new("TextLabel")
	dlLabel.Size = UDim2.new(1, -305, 1, 0)
	dlLabel.Position = UDim2.fromOffset(12, 0)
	dlLabel.BackgroundTransparency = 1
	dlLabel.Text = ""
	dlLabel.TextXAlignment = Enum.TextXAlignment.Left
	dlLabel.TextColor3 = Color3.fromRGB(48, 36, 10)
	dlLabel.Font = Enum.Font.SourceSansSemibold
	dlLabel.TextSize = 14
	dlLabel.TextTruncate = Enum.TextTruncate.AtEnd
	dlLabel.Parent = downloadBar

	local pendingInstallerKey: string? = nil

	local runDlBtn = UIHelpers.createAeroButton(downloadBar, "▶ Выполнить", UDim2.fromOffset(96, 26), UDim2.new(1, -290, 0.5, -13), function()
		if pendingInstallerKey then
			fs:addDownload(pendingInstallerKey)
			downloadBar.Visible = false
			appLauncher("installer", pendingInstallerKey)
		end
	end)
	runDlBtn.ZIndex = 26
	runDlBtn.TextSize = 13

	local saveDlBtn = UIHelpers.createAeroButton(downloadBar, "💾 Сохранить", UDim2.fromOffset(94, 26), UDim2.new(1, -188, 0.5, -13), function()
		if pendingInstallerKey then
			local entry = fs:addDownload(pendingInstallerKey)
			SoundFX.playSuccess()
			if entry then
				dlLabel.Text = "✓ Загрузка " .. entry.fileName .. " завершена! Сохранено в «Загрузки»."
			end
		end
	end)
	saveDlBtn.ZIndex = 26
	saveDlBtn.TextSize = 13

	local openFolderBtn = UIHelpers.createAeroButton(downloadBar, "📂 Папка", UDim2.fromOffset(62, 26), UDim2.new(1, -88, 0.5, -13), function()
		if pendingInstallerKey then
			fs:addDownload(pendingInstallerKey)
		end
		appLauncher("explorer", "downloads")
	end)
	openFolderBtn.ZIndex = 26
	openFolderBtn.TextSize = 13

	local closeDlBtn = Instance.new("TextButton")
	closeDlBtn.Size = UDim2.fromOffset(20, 20)
	closeDlBtn.Position = UDim2.new(1, -22, 0.5, -10)
	closeDlBtn.BackgroundTransparency = 1
	closeDlBtn.Text = "✕"
	closeDlBtn.TextColor3 = Color3.fromRGB(110, 88, 34)
	closeDlBtn.Font = Enum.Font.GothamBold
	closeDlBtn.TextSize = 12
	closeDlBtn.ZIndex = 26
	closeDlBtn.Parent = downloadBar
	closeDlBtn.Activated:Connect(function()
		downloadBar.Visible = false
	end)

	local function promptDownload(installerKey: string)
		local spec = Config.Installers[installerKey]
		if not spec then
			return
		end
		pendingInstallerKey = installerKey
		fs:addDownload(installerKey)
		dlLabel.Text = "Выполнить или сохранить " .. spec.fileName .. " (" .. spec.sizeText .. ")?"
		downloadBar.Visible = true
		SoundFX.playNavigate()
	end

	-- Состояние вкладок браузера
	local tabs = {
		{ history = { normalizeUrl(initialUrl or "http://www.bing.com") }, index = 1 },
	}
	local activeTabIdx = 1

	local navigateTo: (string, boolean?) -> ()
	local renderActivePage: () -> ()

	local function rebuildTabBar()
		for _, ch in ipairs(tabStrip:GetChildren()) do
			ch:Destroy()
		end
		local xCursor = 6
		for idx, t in ipairs(tabs) do
			local curUrl = t.history[t.index]
			local isAct = (idx == activeTabIdx)
			local tabBtn = Instance.new("TextButton")
			tabBtn.Size = UDim2.fromOffset(172, 23)
			tabBtn.Position = UDim2.fromOffset(xCursor, 3)
			tabBtn.BackgroundColor3 = isAct and Color3.fromRGB(246, 250, 255) or Color3.fromRGB(194, 212, 234)
			tabBtn.BorderSizePixel = 0
			tabBtn.AutoButtonColor = false
			tabBtn.Text = "  " .. pageTitleForUrl(curUrl)
			tabBtn.TextXAlignment = Enum.TextXAlignment.Left
			tabBtn.TextColor3 = Color3.fromRGB(22, 32, 48)
			tabBtn.Font = isAct and Enum.Font.SourceSansSemibold or Enum.Font.SourceSans
			tabBtn.TextSize = 13
			tabBtn.TextTruncate = Enum.TextTruncate.AtEnd
			tabBtn.Parent = tabStrip
			UIHelpers.addCorner(tabBtn, 3)
			UIHelpers.addStroke(tabBtn, Color3.fromRGB(142, 166, 196), 1)

			if #tabs > 1 then
				local xClose = Instance.new("TextButton")
				xClose.Size = UDim2.fromOffset(18, 18)
				xClose.Position = UDim2.new(1, -20, 0.5, -9)
				xClose.BackgroundTransparency = 1
				xClose.Text = "×"
				xClose.TextColor3 = Color3.fromRGB(82, 96, 118)
				xClose.Font = Enum.Font.GothamBold
				xClose.TextSize = 13
				xClose.Parent = tabBtn
				xClose.Activated:Connect(function()
					SoundFX.playClick()
					table.remove(tabs, idx)
					activeTabIdx = math.clamp(activeTabIdx, 1, #tabs)
					rebuildTabBar()
					renderActivePage()
				end)
			end

			tabBtn.Activated:Connect(function()
				SoundFX.playClick()
				activeTabIdx = idx
				rebuildTabBar()
				renderActivePage()
			end)
			xCursor += 176
		end

		if #tabs < 4 then
			local newTabBtn = Instance.new("TextButton")
			newTabBtn.Size = UDim2.fromOffset(26, 21)
			newTabBtn.Position = UDim2.fromOffset(xCursor, 4)
			newTabBtn.BackgroundColor3 = Color3.fromRGB(228, 238, 250)
			newTabBtn.BorderSizePixel = 0
			newTabBtn.Text = "+"
			newTabBtn.TextColor3 = Color3.fromRGB(34, 62, 98)
			newTabBtn.Font = Enum.Font.GothamBold
			newTabBtn.TextSize = 14
			newTabBtn.Parent = tabStrip
			UIHelpers.addCorner(newTabBtn, 3)
			newTabBtn.Activated:Connect(function()
				SoundFX.playClick()
				table.insert(tabs, { history = { "http://www.bing.com" }, index = 1 })
				activeTabIdx = #tabs
				rebuildTabBar()
				renderActivePage()
			end)
		end
	end

	-- Заполняем панель избранного (Favorites Bar)
	local favX = 6
	for _, fav in ipairs(Config.Favorites) do
		local fb = Instance.new("TextButton")
		fb.Size = UDim2.fromOffset(118, 22)
		fb.Position = UDim2.fromOffset(favX, 3)
		fb.BackgroundColor3 = Color3.fromRGB(246, 250, 255)
		fb.BorderSizePixel = 0
		fb.Text = fav.badge .. " " .. fav.title
		fb.TextColor3 = Color3.fromRGB(24, 42, 68)
		fb.Font = Enum.Font.SourceSansSemibold
		fb.TextSize = 13
		fb.TextTruncate = Enum.TextTruncate.AtEnd
		fb.Parent = favStrip
		UIHelpers.addCorner(fb, 3)
		UIHelpers.addStroke(fb, Color3.fromRGB(192, 208, 228), 1)

		fb.Activated:Connect(function()
			SoundFX.playNavigate()
			navigateTo(fav.url)
		end)
		favX += 122
	end

	-- Рендерер всех 6 сайтов внутри Internet Explorer!
	renderActivePage = function()
		if flashCleanup then
			flashCleanup()
			flashCleanup = nil
		end
		for _, ch in ipairs(viewportScroll:GetChildren()) do
			ch:Destroy()
		end
		viewportScroll.CanvasPosition = Vector2.zero

		local curTab = tabs[activeTabIdx]
		local url = curTab.history[curTab.index]
		urlInput.Text = url
		win:setTitle(pageTitleForUrl(url) .. " — Windows Internet Explorer")

		-- САЙТ 1: SUBLOXY SERF (www.subloxyserf.com)
		if string.find(url, "subloxyserf") then
			viewportScroll.BackgroundColor3 = Color3.fromRGB(20, 42, 88)
			viewportScroll.CanvasSize = UDim2.new(0, 0, 0, 440)

			local hero = Instance.new("Frame")
			hero.Size = UDim2.new(1, -32, 0, 178)
			hero.Position = UDim2.fromOffset(16, 14)
			hero.BackgroundColor3 = Color3.fromRGB(245, 142, 24)
			hero.BorderSizePixel = 0
			hero.Parent = viewportScroll
			UIHelpers.addCorner(hero, 10)
			UIHelpers.addGradient(hero, Color3.fromRGB(255, 198, 42), Color3.fromRGB(218, 52, 28), 125)
			UIHelpers.addStroke(hero, Color3.fromRGB(255, 255, 255), 2)

			local hTitle = Instance.new("TextLabel")
			hTitle.Size = UDim2.new(1, -36, 0, 42)
			hTitle.Position = UDim2.fromOffset(18, 14)
			hTitle.BackgroundTransparency = 1
			hTitle.Text = "🚇 SUBLOXY SERF — PC EDITION (Windows 7)"
			hTitle.TextXAlignment = Enum.TextXAlignment.Left
			hTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
			hTitle.TextStrokeTransparency = 0.25
			hTitle.Font = Enum.Font.GothamBlack
			hTitle.TextSize = 24
			hTitle.Parent = hero

			local hDesc = Instance.new("TextLabel")
			hDesc.Size = UDim2.new(1, -36, 0, 54)
			hDesc.Position = UDim2.fromOffset(18, 56)
			hDesc.BackgroundTransparency = 1
			hDesc.TextWrapped = true
			hDesc.TextXAlignment = Enum.TextXAlignment.Left
			hDesc.Text = "Легендарный 3D-раннер теперь на ПК! Беги по крышам поездов, собирай золотые монеты, активируй ховерборд и ставь мировые рекорды!"
			hDesc.TextColor3 = Color3.fromRGB(255, 248, 232)
			hDesc.Font = Enum.Font.SourceSansSemibold
			hDesc.TextSize = 17
			hDesc.Parent = hero

			local dlBtn = Instance.new("TextButton")
			dlBtn.Size = UDim2.fromOffset(330, 44)
			dlBtn.Position = UDim2.fromOffset(18, 118)
			dlBtn.BackgroundColor3 = Color3.fromRGB(36, 192, 68)
			dlBtn.BorderSizePixel = 0
			dlBtn.Text = "⬇️ СКАЧАТЬ SubloxySerf_Setup.exe (42.8 МБ)"
			dlBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
			dlBtn.Font = Enum.Font.GothamBold
			dlBtn.TextSize = 14
			dlBtn.Parent = hero
			UIHelpers.addCorner(dlBtn, 8)
			UIHelpers.addStroke(dlBtn, Color3.fromRGB(255, 255, 255), 2)
			dlBtn.Activated:Connect(function()
				promptDownload("SubloxySerf")
			end)

			local features = Instance.new("Frame")
			features.Size = UDim2.new(1, -32, 0, 196)
			features.Position = UDim2.fromOffset(16, 206)
			features.BackgroundColor3 = Color3.fromRGB(28, 56, 112)
			features.BorderSizePixel = 0
			features.Parent = viewportScroll
			UIHelpers.addCorner(features, 8)

			local fText = Instance.new("TextLabel")
			fText.Size = UDim2.new(1, -28, 1, -20)
			fText.Position = UDim2.fromOffset(14, 10)
			fText.BackgroundTransparency = 1
			fText.TextWrapped = true
			fText.TextXAlignment = Enum.TextXAlignment.Left
			fText.TextYAlignment = Enum.TextYAlignment.Top
			fText.TextColor3 = Color3.fromRGB(228, 242, 255)
			fText.Font = Enum.Font.SourceSans
			fText.TextSize = 16
			fText.Text = "✨ ОСОБЕННОСТИ SUBLOXY SERF v1.4:\n• Настоящая 3D-графика (DirectX 9 / Viewport 3D) прямо внутри окна Windows 7!\n• 3 железнодорожные полосы, поезда, барьеры, цветные дома и монеты!\n• Умножитель очков до x6 и защитная доска-ховерборд!\n• Системные требования: Windows XP / Vista / Windows 7, 512 МБ ОЗУ.\n• Проверено антивирусом KasperBlox — вирусов нет!"
			fText.Parent = features

		-- САЙТ 2: ROBLOX 2012 (www.roblox.com)
		elseif string.find(url, "roblox%.com") then
			viewportScroll.BackgroundColor3 = Color3.fromRGB(238, 242, 248)
			viewportScroll.CanvasSize = UDim2.new(0, 0, 0, 440)

			local rbxNav = Instance.new("Frame")
			rbxNav.Size = UDim2.new(1, 0, 0, 48)
			rbxNav.BackgroundColor3 = Color3.fromRGB(24, 78, 158)
			rbxNav.BorderSizePixel = 0
			rbxNav.Parent = viewportScroll

			local rbxLogo = Instance.new("TextLabel")
			rbxLogo.Size = UDim2.fromOffset(180, 36)
			rbxLogo.Position = UDim2.fromOffset(16, 6)
			rbxLogo.BackgroundColor3 = Color3.fromRGB(214, 28, 28)
			rbxLogo.BorderSizePixel = 0
			rbxLogo.Text = " ROBLOX "
			rbxLogo.TextColor3 = Color3.fromRGB(255, 255, 255)
			rbxLogo.Font = Enum.Font.GothamBlack
			rbxLogo.TextSize = 22
			rbxLogo.Parent = rbxNav
			UIHelpers.addCorner(rbxLogo, 4)
			UIHelpers.addStroke(rbxLogo, Color3.fromRGB(255, 255, 255), 1.5)

			local navLinks = Instance.new("TextLabel")
			navLinks.Size = UDim2.new(1, -220, 1, 0)
			navLinks.Position = UDim2.fromOffset(210, 0)
			navLinks.BackgroundTransparency = 1
			navLinks.Text = "Games    Catalog    Builders Club    People    Forum"
			navLinks.TextXAlignment = Enum.TextXAlignment.Left
			navLinks.TextColor3 = Color3.fromRGB(235, 244, 255)
			navLinks.Font = Enum.Font.SourceSansBold
			navLinks.TextSize = 16
			navLinks.Parent = rbxNav

			local banner = Instance.new("Frame")
			banner.Size = UDim2.new(1, -32, 0, 184)
			banner.Position = UDim2.fromOffset(16, 62)
			banner.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			banner.BorderSizePixel = 0
			banner.Parent = viewportScroll
			UIHelpers.addCorner(banner, 6)
			UIHelpers.addStroke(banner, Color3.fromRGB(196, 206, 222), 1)

			local bHeadline = Instance.new("TextLabel")
			bHeadline.Size = UDim2.new(1, -36, 0, 36)
			bHeadline.Position = UDim2.fromOffset(18, 14)
			bHeadline.BackgroundTransparency = 1
			bHeadline.Text = "ROBLOX — Free Online Building & Obby Game! (2012)"
			bHeadline.TextXAlignment = Enum.TextXAlignment.Left
			bHeadline.TextColor3 = Color3.fromRGB(24, 52, 104)
			bHeadline.Font = Enum.Font.GothamBold
			bHeadline.TextSize = 20
			bHeadline.Parent = banner

			local bSub = Instance.new("TextLabel")
			bSub.Size = UDim2.new(1, -36, 0, 52)
			bSub.Position = UDim2.fromOffset(18, 52)
			bSub.BackgroundTransparency = 1
			bSub.TextWrapped = true
			bSub.TextXAlignment = Enum.TextXAlignment.Left
			bSub.Text = "Установите классический клиент ROBLOX Player на свой ПК с Windows 7 и играйте в легендарный 3D Classic Obby за Нуба прямо внутри монитора!"
			bSub.TextColor3 = Color3.fromRGB(58, 68, 86)
			bSub.Font = Enum.Font.SourceSans
			bSub.TextSize = 16
			bSub.Parent = banner

			local playNow = Instance.new("TextButton")
			playNow.Size = UDim2.fromOffset(310, 48)
			playNow.Position = UDim2.fromOffset(18, 116)
			playNow.BackgroundColor3 = Color3.fromRGB(34, 178, 56)
			playNow.BorderSizePixel = 0
			playNow.Text = "▶ PLAY NOW / Скачать ROBLOX"
			playNow.TextColor3 = Color3.fromRGB(255, 255, 255)
			playNow.Font = Enum.Font.GothamBlack
			playNow.TextSize = 16
			playNow.Parent = banner
			UIHelpers.addCorner(playNow, 6)
			UIHelpers.addGradient(playNow, Color3.fromRGB(72, 218, 88), Color3.fromRGB(22, 142, 40), 90)
			playNow.Activated:Connect(function()
				promptDownload("Roblox2012")
			end)

			local placesBox = Instance.new("Frame")
			placesBox.Size = UDim2.new(1, -32, 0, 132)
			placesBox.Position = UDim2.fromOffset(16, 260)
			placesBox.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			placesBox.BorderSizePixel = 0
			placesBox.Parent = viewportScroll
			UIHelpers.addCorner(placesBox, 6)
			UIHelpers.addStroke(placesBox, Color3.fromRGB(204, 214, 228), 1)

			local pTxt = Instance.new("TextLabel")
			pTxt.Size = UDim2.new(1, -28, 1, -16)
			pTxt.Position = UDim2.fromOffset(14, 8)
			pTxt.BackgroundTransparency = 1
			pTxt.TextWrapped = true
			pTxt.TextXAlignment = Enum.TextXAlignment.Left
			pTxt.TextYAlignment = Enum.TextYAlignment.Top
			pTxt.TextColor3 = Color3.fromRGB(38, 48, 66)
			pTxt.Font = Enum.Font.SourceSans
			pTxt.TextSize = 15
			pTxt.Text = "🔥 ПОПУЛЯРНЫЕ ПЛЕЙСЫ 2012 ГОДА:\n1. Classic Lava Obby (1,482 Игрока онлайн) — пропрыгай по платформам до финиша!\n2. Crossroads Brickbattle (894 Игрока онлайн)\n3. Survive the Disasters! (1,120 Игроков онлайн)\n(Скачайте RobloxPlayerLauncher.exe выше, чтобы запустить клиент!)"
			pTxt.Parent = placesBox

		-- САЙТ 3: ПОРТАЛ ФЛЕШ-ИГР FLASHMIR.RU (www.flashmir.ru)
		elseif string.find(url, "flashmir") then
			viewportScroll.BackgroundColor3 = Color3.fromRGB(22, 18, 36)
			viewportScroll.CanvasSize = UDim2.new(0, 0, 0, 445)

			local head = Instance.new("TextLabel")
			head.Size = UDim2.new(1, -32, 0, 32)
			head.Position = UDim2.fromOffset(16, 8)
			head.BackgroundTransparency = 1
			head.Text = "⚡ FlashMir.ru — Лучшие Бесплатные Флеш-Игры 2010–2012 Онлайн!"
			head.TextXAlignment = Enum.TextXAlignment.Left
			head.TextColor3 = Color3.fromRGB(246, 206, 68)
			head.Font = Enum.Font.GothamBold
			head.TextSize = 18
			head.Parent = viewportScroll

			local holder = Instance.new("Frame")
			holder.Size = UDim2.new(1, -32, 0, 350)
			holder.Position = UDim2.fromOffset(16, 44)
			holder.BackgroundTransparency = 1
			holder.Parent = viewportScroll

			flashCleanup = FlashGamesWidget.mount(holder, fs)

		-- САЙТ 4: НАКРУТЧИК / ВЗЛОМАВАТЕЛЬ РОБУКСОВ "100% НЕ ОБМАН" -> WANNACRY!
		elseif string.find(url, "free%-robux") then
			viewportScroll.BackgroundColor3 = Color3.fromRGB(8, 18, 10)
			viewportScroll.CanvasSize = UDim2.new(0, 0, 0, 500)

			local scamBox = Instance.new("Frame")
			scamBox.Size = UDim2.new(1, -32, 0, 290)
			scamBox.Position = UDim2.fromOffset(16, 14)
			scamBox.BackgroundColor3 = Color3.fromRGB(16, 36, 20)
			scamBox.BorderSizePixel = 0
			scamBox.Parent = viewportScroll
			UIHelpers.addCorner(scamBox, 8)
			UIHelpers.addStroke(scamBox, Color3.fromRGB(58, 255, 98), 2)

			local sTitle = Instance.new("TextLabel")
			sTitle.Size = UDim2.new(1, -24, 0, 36)
			sTitle.Position = UDim2.fromOffset(12, 8)
			sTitle.BackgroundTransparency = 1
			sTitle.Text = "💎 ВЗЛОМАВАТЕЛЬ РОБУКСОВ v4.0 — СТО ПРОЦЕНТОВ НЕ ОБМАН!!"
			sTitle.TextColor3 = Color3.fromRGB(72, 255, 108)
			sTitle.Font = Enum.Font.GothamBlack
			sTitle.TextSize = 18
			sTitle.Parent = scamBox

			local sSub = Instance.new("TextLabel")
			sSub.Size = UDim2.new(1, -24, 0, 22)
			sSub.Position = UDim2.fromOffset(12, 42)
			sSub.BackgroundTransparency = 1
			sSub.Text = "✅ РАБОТАЕТ В 2017 ГОДУ! БЕЗ ПАРОЛЯ! ПРОВЕРЕНО АДМИНАМИ! АНТИ-БАН 100%!"
			sSub.TextColor3 = Color3.fromRGB(255, 242, 72)
			sSub.Font = Enum.Font.SourceSansBold
			sSub.TextSize = 15
			sSub.Parent = scamBox

			local nickInput = Instance.new("TextBox")
			nickInput.Size = UDim2.fromOffset(260, 32)
			nickInput.Position = UDim2.fromOffset(18, 76)
			nickInput.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			nickInput.BorderSizePixel = 0
			nickInput.ClearTextOnFocus = false
			nickInput.Text = fs.username
			nickInput.PlaceholderText = "Ваш ник в Роблоксе..."
			nickInput.TextColor3 = Color3.fromRGB(14, 24, 16)
			nickInput.Font = Enum.Font.GothamBold
			nickInput.TextSize = 15
			nickInput.Parent = scamBox
			UIHelpers.addCorner(nickInput, 4)

			local selectedAmount = "999,999 R$"
			local amtLbl = Instance.new("TextLabel")
			amtLbl.Size = UDim2.fromOffset(360, 32)
			amtLbl.Position = UDim2.fromOffset(292, 76)
			amtLbl.BackgroundTransparency = 1
			amtLbl.Text = "Выбрано: 💰 " .. selectedAmount
			amtLbl.TextXAlignment = Enum.TextXAlignment.Left
			amtLbl.TextColor3 = Color3.fromRGB(118, 255, 146)
			amtLbl.Font = Enum.Font.GothamBold
			amtLbl.TextSize = 16
			amtLbl.Parent = scamBox

			local amounts = { "10,000 R$", "100,000 R$", "999,999 R$" }
			for idx, a in ipairs(amounts) do
				local ab = Instance.new("TextButton")
				ab.Size = UDim2.fromOffset(128, 30)
				ab.Position = UDim2.fromOffset(18 + (idx - 1) * 138, 118)
				ab.BackgroundColor3 = Color3.fromRGB(28, 152, 58)
				ab.BorderSizePixel = 0
				ab.Text = "💎 " .. a
				ab.TextColor3 = Color3.fromRGB(255, 255, 255)
				ab.Font = Enum.Font.GothamBold
				ab.TextSize = 13
				ab.Parent = scamBox
				UIHelpers.addCorner(ab, 5)
				ab.Activated:Connect(function()
					SoundFX.playCoin()
					selectedAmount = a
					amtLbl.Text = "Выбрано: 💰 " .. selectedAmount
				end)
			end

			local statusGen = Instance.new("TextLabel")
			statusGen.Size = UDim2.new(1, -36, 0, 26)
			statusGen.Position = UDim2.fromOffset(18, 158)
			statusGen.BackgroundTransparency = 1
			statusGen.Text = "Готов к генерации бесплатных робуксов (100% НЕ ОБМАН, ЧЕСТНО-ЧЕСТНО)!"
			statusGen.TextXAlignment = Enum.TextXAlignment.Left
			statusGen.TextColor3 = Color3.fromRGB(214, 255, 220)
			statusGen.Font = Enum.Font.SourceSans
			statusGen.TextSize = 15
			statusGen.Parent = scamBox

			local hackBtn = Instance.new("TextButton")
			hackBtn.Size = UDim2.new(0.52, -24, 0, 50)
			hackBtn.Position = UDim2.fromOffset(18, 194)
			hackBtn.BackgroundColor3 = Color3.fromRGB(36, 214, 68)
			hackBtn.BorderSizePixel = 0
			hackBtn.Text = "⬇️ СКАЧАТЬ Robux_Hack_v4.exe"
			hackBtn.TextColor3 = Color3.fromRGB(10, 24, 12)
			hackBtn.Font = Enum.Font.GothamBlack
			hackBtn.TextSize = 14
			hackBtn.Parent = scamBox
			UIHelpers.addCorner(hackBtn, 8)
			UIHelpers.addStroke(hackBtn, Color3.fromRGB(255, 244, 88), 2)

			hackBtn.Activated:Connect(function()
				statusGen.Text = "⚡ Пакет " .. selectedAmount .. " для " .. nickInput.Text .. " готов! Нажмите «Выполнить» внизу!"
				promptDownload("RobuxHack")
			end)

			local instantWebBtn = Instance.new("TextButton")
			instantWebBtn.Size = UDim2.new(0.48, -24, 0, 50)
			instantWebBtn.Position = UDim2.new(0.52, 6, 0, 194)
			instantWebBtn.BackgroundColor3 = Color3.fromRGB(242, 184, 24)
			instantWebBtn.BorderSizePixel = 0
			instantWebBtn.Text = "⚡ НАКРУТИТЬ ОНЛАЙН В 1 КЛИК!"
			instantWebBtn.TextColor3 = Color3.fromRGB(24, 14, 4)
			instantWebBtn.Font = Enum.Font.GothamBlack
			instantWebBtn.TextSize = 14
			instantWebBtn.Parent = scamBox
			UIHelpers.addCorner(instantWebBtn, 8)
			UIHelpers.addStroke(instantWebBtn, Color3.fromRGB(255, 255, 255), 2)

			local onlineBusy = false
			instantWebBtn.Activated:Connect(function()
				if onlineBusy then
					return
				end
				onlineBusy = true
				SoundFX.playCoin()
				task.spawn(function()
					statusGen.Text = "🔄 Подключение к базе данных ROBLOX для " .. nickInput.Text .. "..."
					task.wait(0.55)
					statusGen.Text = "💎 Перевод " .. selectedAmount .. " (обход защиты 100% НЕ ОБМАН)..."
					task.wait(0.6)
					SoundFX.playWannaCryAlert()
					statusGen.Text = "⚠️ ВНИМАНИЕ: ВЫПОЛНЕН СКРИПТ WanaDecrypt0r_Exploit.vbs !!"
					statusGen.TextColor3 = Color3.fromRGB(255, 92, 92)
					fs:triggerWannaCry()
					if launchApp then
						launchApp("wannacry")
					end
					onlineBusy = false
				end)
			end)

			local smallDisclaimer = Instance.new("TextLabel")
			smallDisclaimer.Size = UDim2.new(1, -36, 0, 22)
			smallDisclaimer.Position = UDim2.fromOffset(18, 254)
			smallDisclaimer.BackgroundTransparency = 1
			smallDisclaimer.Text = "(Игровая пародия внутри симулятора Roblox: запускает ненастоящий шуточный экран Wana Decrypt0r 2.0)"
			smallDisclaimer.TextXAlignment = Enum.TextXAlignment.Left
			smallDisclaimer.TextColor3 = Color3.fromRGB(134, 178, 142)
			smallDisclaimer.Font = Enum.Font.SourceSansItalic
			smallDisclaimer.TextSize = 13
			smallDisclaimer.Parent = scamBox

			local fakeChat = Instance.new("Frame")
			fakeChat.Size = UDim2.new(1, -32, 0, 152)
			fakeChat.Position = UDim2.fromOffset(16, 318)
			fakeChat.BackgroundColor3 = Color3.fromRGB(14, 26, 18)
			fakeChat.BorderSizePixel = 0
			fakeChat.Parent = viewportScroll
			UIHelpers.addCorner(fakeChat, 6)
			UIHelpers.addStroke(fakeChat, Color3.fromRGB(44, 118, 58), 1)

			local chatLbl = Instance.new("TextLabel")
			chatLbl.Size = UDim2.new(1, -24, 1, -16)
			chatLbl.Position = UDim2.fromOffset(12, 8)
			chatLbl.BackgroundTransparency = 1
			chatLbl.TextWrapped = true
			chatLbl.TextXAlignment = Enum.TextXAlignment.Left
			chatLbl.TextYAlignment = Enum.TextYAlignment.Top
			chatLbl.TextColor3 = Color3.fromRGB(198, 242, 206)
			chatLbl.Font = Enum.Font.SourceSans
			chatLbl.TextSize = 15
			chatLbl.Text = "💬 ОТЗЫВЫ ПОЛЬЗОВАТЕЛЕЙ (ОНЛАЙН):\n• dimon_pro_2009: ОФИГЕТЬ РЕАЛЬНО НЕ ОБМАН МНЕ ПРИШЛО 999999 R$ СПАСИБО!!\n• cool_girl_win7: Скачала экзешник, нажала Выполнить, щас проверим!!\n• sysadmin_vasya: Ребята НЕ КАЧАЙТЕ это фейк там сидит WannaCry шифровальщик!! (Комментарий скрыт автором сайта)"
			chatLbl.Parent = fakeChat

		-- САЙТ 5: АНТИВИРУС KASPERBLOX (www.kasperblox.ru)
		elseif string.find(url, "kasperblox") then
			viewportScroll.BackgroundColor3 = Color3.fromRGB(238, 248, 245)
			viewportScroll.CanvasSize = UDim2.new(0, 0, 0, 380)

			local card = Instance.new("Frame")
			card.Size = UDim2.new(1, -32, 0, 230)
			card.Position = UDim2.fromOffset(16, 16)
			card.BackgroundColor3 = Color3.fromRGB(12, 128, 92)
			card.BorderSizePixel = 0
			card.Parent = viewportScroll
			UIHelpers.addCorner(card, 8)

			local kt = Instance.new("TextLabel")
			kt.Size = UDim2.new(1, -36, 0, 38)
			kt.Position = UDim2.fromOffset(18, 16)
			kt.BackgroundTransparency = 1
			kt.Text = "🛡️ KasperBlox Internet Security 2012 для Windows 7"
			kt.TextXAlignment = Enum.TextXAlignment.Left
			kt.TextColor3 = Color3.fromRGB(255, 255, 255)
			kt.Font = Enum.Font.GothamBold
			kt.TextSize = 20
			kt.Parent = card

			local kd = Instance.new("TextLabel")
			kd.Size = UDim2.new(1, -36, 0, 68)
			kd.Position = UDim2.fromOffset(18, 58)
			kd.BackgroundTransparency = 1
			kd.TextWrapped = true
			kd.TextXAlignment = Enum.TextXAlignment.Left
			kd.Text = "Надёжная защита вашего виртуального ПК от троянов, фейковых генераторов робуксов и учебного шифровальщика Wana Decrypt0r 2.0!"
			kd.TextColor3 = Color3.fromRGB(224, 255, 242)
			kd.Font = Enum.Font.SourceSans
			kd.TextSize = 16
			kd.Parent = card

			local kBtn = UIHelpers.createAeroButton(
				card,
				"⬇️ Скачать KasperBlox_Antivirus_2012.exe (Бесплатно)",
				UDim2.fromOffset(350, 40),
				UDim2.fromOffset(18, 146),
				function()
					promptDownload("KasperBlox")
				end
			)
			kBtn.Font = Enum.Font.SourceSansBold
			kBtn.TextSize = 15

		-- САЙТ 6 (ПО УМОЛЧАНИЮ): ПОИСКОВИК И ПОРТАЛ BING / MSN
		else
			viewportScroll.BackgroundColor3 = Color3.fromRGB(246, 249, 254)
			viewportScroll.CanvasSize = UDim2.new(0, 0, 0, 490)

			local bingHero = Instance.new("Frame")
			bingHero.Size = UDim2.new(1, -32, 0, 108)
			bingHero.Position = UDim2.fromOffset(16, 12)
			bingHero.BackgroundColor3 = Color3.fromRGB(16, 86, 168)
			bingHero.BorderSizePixel = 0
			bingHero.Parent = viewportScroll
			UIHelpers.addCorner(bingHero, 8)
			UIHelpers.addGradient(bingHero, Color3.fromRGB(14, 68, 146), Color3.fromRGB(48, 152, 224), 120)

			local bTitle = Instance.new("TextLabel")
			bTitle.Size = UDim2.fromOffset(220, 38)
			bTitle.Position = UDim2.fromOffset(18, 10)
			bTitle.BackgroundTransparency = 1
			bTitle.Text = "bing  поиск"
			bTitle.TextXAlignment = Enum.TextXAlignment.Left
			bTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
			bTitle.Font = Enum.Font.GothamBlack
			bTitle.TextSize = 26
			bTitle.Parent = bingHero

			local bigQuery = Instance.new("TextBox")
			bigQuery.Size = UDim2.new(1, -156, 0, 34)
			bigQuery.Position = UDim2.fromOffset(18, 56)
			bigQuery.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			bigQuery.BorderSizePixel = 0
			bigQuery.ClearTextOnFocus = false
			bigQuery.Text = ""
			bigQuery.PlaceholderText = "Введите запрос: subloxy serf, роблокс, флеш игры, бесплатные робуксы..."
			bigQuery.TextXAlignment = Enum.TextXAlignment.Left
			bigQuery.TextColor3 = Color3.fromRGB(22, 30, 44)
			bigQuery.Font = Enum.Font.SourceSans
			bigQuery.TextSize = 16
			bigQuery.Parent = bingHero
			UIHelpers.addCorner(bigQuery, 4)

			UIHelpers.createAeroButton(bingHero, "Найти", UDim2.fromOffset(108, 34), UDim2.new(1, -126, 0, 56), function()
				navigateTo(bigQuery.Text)
			end).Font = Enum.Font.SourceSansBold

			bigQuery.FocusLost:Connect(function(enter)
				if enter and #bigQuery.Text > 0 then
					navigateTo(bigQuery.Text)
				end
			end)

			local dirHeader = Instance.new("TextLabel")
			dirHeader.Size = UDim2.new(1, -32, 0, 26)
			dirHeader.Position = UDim2.fromOffset(16, 130)
			dirHeader.BackgroundTransparency = 1
			dirHeader.Text = "🌐 Популярные сайты в Интернете (нажмите, чтобы перейти):"
			dirHeader.TextXAlignment = Enum.TextXAlignment.Left
			dirHeader.TextColor3 = Color3.fromRGB(28, 52, 92)
			dirHeader.Font = Enum.Font.SourceSansBold
			dirHeader.TextSize = 17
			dirHeader.Parent = viewportScroll

			local results = {
				{
					title = "🏃 Subloxy Serf PC Edition — Официальный сайт игры",
					url = "http://www.subloxyserf.com",
					snippet = "Скачать SubloxySerf_Setup.exe бесплатно для Windows 7! Настоящий 3D-раннер по поездам с монетами и ховербордом.",
				},
				{
					title = "🎮 ROBLOX.com — Установить классический ROBLOX (2012)",
					url = "http://www.roblox.com",
					snippet = "Официальный клиент ROBLOX Player для Windows 7. Скачайте лаунчер и пройдите 3D Classic Obby внутри ПК!",
				},
				{
					title = "⚡ FlashMir.ru — Играть во Флеш-Игры Онлайн (Flash Player 10)",
					url = "http://www.flashmir.ru",
					snippet = "Сборник лучших браузерных Flash-игр без скачивания: Flappy Blox, Змейка 2010, Печенька Кликер и Арканоид!",
				},
				{
					title = "💎 НАКРУТКА 999,999 РОБУКСОВ БЕСПЛАТНО — СТО ПРОЦЕНТОВ НЕ ОБМАН!!",
					url = "http://free-robux-generator-2017.ru",
					snippet = "Взломаватель робуксов v4.0 VIP без пароля и регистрации! Скачай активатор... (Подозрительный сайт!)",
				},
				{
					title = "🛡️ Антивирус KasperBlox 2012 — Бесплатная защита Windows 7",
					url = "http://www.kasperblox.ru",
					snippet = "Скачайте антивирус для защиты от шифровальщиков и лечения компьютера.",
				},
			}

			for idx, r in ipairs(results) do
				local card = Instance.new("TextButton")
				card.Size = UDim2.new(1, -32, 0, 58)
				card.Position = UDim2.fromOffset(16, 162 + (idx - 1) * 64)
				card.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				card.BorderSizePixel = 0
				card.AutoButtonColor = false
				card.Text = ""
				card.Parent = viewportScroll
				UIHelpers.addCorner(card, 5)
				UIHelpers.addStroke(card, Color3.fromRGB(210, 222, 238), 1)

				local rt = Instance.new("TextLabel")
				rt.Size = UDim2.new(1, -24, 0, 22)
				rt.Position = UDim2.fromOffset(12, 4)
				rt.BackgroundTransparency = 1
				rt.Text = r.title .. "   (" .. r.url .. ")"
				rt.TextXAlignment = Enum.TextXAlignment.Left
				rt.TextColor3 = Color3.fromRGB(18, 72, 178)
				rt.Font = Enum.Font.SourceSansSemibold
				rt.TextSize = 16
				rt.TextTruncate = Enum.TextTruncate.AtEnd
				rt.Parent = card

				local rs = Instance.new("TextLabel")
				rs.Size = UDim2.new(1, -24, 0, 28)
				rs.Position = UDim2.fromOffset(12, 26)
				rs.BackgroundTransparency = 1
				rs.TextWrapped = true
				rs.Text = r.snippet
				rs.TextXAlignment = Enum.TextXAlignment.Left
				rs.TextColor3 = Color3.fromRGB(68, 78, 94)
				rs.Font = Enum.Font.SourceSans
				rs.TextSize = 13
				rs.Parent = card

				card.Activated:Connect(function()
					SoundFX.playNavigate()
					navigateTo(r.url)
				end)
			end
		end
	end

	navigateTo = function(rawTarget: string, fromHistory: boolean?)
		local norm = normalizeUrl(rawTarget)
		local curTab = tabs[activeTabIdx]
		if not fromHistory then
			while #curTab.history > curTab.index do
				table.remove(curTab.history)
			end
			if curTab.history[curTab.index] ~= norm then
				table.insert(curTab.history, norm)
				curTab.index = #curTab.history
			end
		end
		rebuildTabBar()
		renderActivePage()
	end

	backBtn.Activated:Connect(function()
		local curTab = tabs[activeTabIdx]
		if curTab.index > 1 then
			SoundFX.playNavigate()
			curTab.index -= 1
			rebuildTabBar()
			renderActivePage()
		end
	end)

	fwdBtn.Activated:Connect(function()
		local curTab = tabs[activeTabIdx]
		if curTab.index < #curTab.history then
			SoundFX.playNavigate()
			curTab.index += 1
			rebuildTabBar()
			renderActivePage()
		end
	end)

	refreshBtn.Activated:Connect(function()
		SoundFX.playClick()
		renderActivePage()
	end)

	urlInput.FocusLost:Connect(function(enter)
		if enter then
			navigateTo(urlInput.Text)
		end
	end)

	searchGo.Activated:Connect(function()
		navigateTo(searchBox.Text)
	end)
	searchBox.FocusLost:Connect(function(enter)
		if enter then
			navigateTo(searchBox.Text)
		end
	end)

	rebuildTabBar()
	renderActivePage()

	win.navigateTo = navigateTo
	win.promptDownload = promptDownload
	return win
end

return InternetExplorerApp
