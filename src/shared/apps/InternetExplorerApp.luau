--!nonstrict
-- Браузер Windows Internet Explorer 9 (iexplore.exe)
-- Вкладки, домашняя страница (#31), поисковик и новости 2010 (#32), скачивание с проверкой риска (#37),
-- всплывающие баннеры и тулбары (#38), мини-игры FlashMir (#40), Форум Win7Club с постами и ответами (#41),
-- VidTube 2010 с видео и комментариями (#42), соцсеть ВСети 2010 со стеной и оценками (#43), магазин софта (#66)

local Config = require(script.Parent.Parent.Config)
local UIHelpers = require(script.Parent.Parent.UIHelpers)
local SoundFX = require(script.Parent.Parent.SoundFX)
local FlashGamesWidget = require(script.Parent.FlashGamesWidget)

local InternetExplorerApp = {}

local FORUM_POSTS = {
	{ author = "SysAdmin_NSK [Модератор]", time = "20.11.2010 18:14", text = "Друзья! Если после чистой установки Windows 7 SP1 в Диспетчере устройств горит восклицательный знак на Realtek Audio — скачайте подписанный WHQL пакет ниже или обновите через Панель управления." },
	{ author = "Dimon_2009", time = "20.11.2010 19:02", text = "Подскажите, скачал на сайте бесплатных робуксов генератор, теперь обои красные и просит биткойны Wana Decrypt0r 2.0!! Что делать?!" },
	{ author = "Alex_Aero", time = "20.11.2010 19:09", text = "@Dimon_2009 Не паникуй! Это учебный вирус. Жми кнопку Decrypt прямо в окне или открой cmd.exe и напиши sfc /scannow!" },
}

local VIDTUBE_VIDEOS = {
	{
		id = "v1",
		title = "Unregistered HyperCam 2 — Как ускорить Windows 7 SP1 (HD 480p)",
		views = "148 920 просмотров",
		bg = Color3.fromRGB(18, 42, 92),
		slideText = "Unregistered HyperCam 2\n\nВсем привет в блокноте!\nСегодня покажу как включить Aero Snap\nи набрать 1000 очков в Subloxy Serf!",
		likes = 842,
		comments = {
			"xX_Stalker_Xx: Музыка 009 Sound System прям в сердечко! Пять звёзд!",
			"Kote2010: Спасибо бро реально помогло +1",
		},
	},
	{
		id = "v2",
		title = "Прохождение ROBLOX Classic Lava Obby 2012 без смертей!",
		views = "92 410 просмотров",
		bg = Color3.fromRGB(98, 28, 24),
		slideText = "ROBLOX 2012 GAMEPLAY\n\nПрыгаем по чекпоинтам через лаву!\nСкачать клиент можно на www.roblox.com",
		likes = 615,
		comments = {
			"NoobMaster: Как ты перепрыгнул 4 этап?! Красава!",
		},
	},
}

local VSETI_WALL = {
	{ author = "Павел Дубров", text = "Запустили обновлённую стену ВСети 2010! Делитесь статусами и фотографиями рабочего стола.", likes = 24 },
	{ author = "Марина Соколова", text = "Поставила тему Изумрудный Aero и гаджет погоды в Новосибирске, красота!", likes = 9 },
}

function InternetExplorerApp.open(wm: any, fs: any, initialUrl: string?, launchApp: ((string, any?) -> ())?)
	local homePage = fs.ieHomePage or "http://www.bing.com"
	local startUrl = initialUrl or homePage

	local existing = wm:getWindowByApp("ie")
	if existing and existing.navigateTo then
		wm:focusWindow(existing.id)
		if initialUrl then
			existing.navigateTo(initialUrl)
		end
		return existing
	end

	local win = wm:createWindow({
		id = "app_ie",
		appId = "ie",
		title = "Bing — Windows Internet Explorer",
		iconType = "ie",
		width = 812,
		height = 516,
		processName = "iexplore.exe",
	})

	local root = win.content
	root.BackgroundColor3 = Color3.fromRGB(230, 239, 250)

	local tabs = {
		{ title = "Bing Поиск", url = startUrl, history = { startUrl }, histIdx = 1 },
	}
	local activeTabIdx = 1
	local flashCleanup: (() -> ())? = nil
	local videoAliveToken = 0

	-- Верхняя панель адреса Internet Explorer 9
	local navHeader = Instance.new("Frame")
	navHeader.Size = UDim2.new(1, 0, 0, 66)
	navHeader.BackgroundColor3 = Color3.fromRGB(214, 228, 246)
	navHeader.BorderSizePixel = 0
	navHeader.Parent = root
	UIHelpers.addGradient(navHeader, Color3.fromRGB(238, 246, 255), Color3.fromRGB(196, 214, 238), 90)
	UIHelpers.addStroke(navHeader, Color3.fromRGB(154, 174, 198), 1)

	local backBtn = UIHelpers.createAeroButton(navHeader, "<-", UDim2.fromOffset(30, 26), UDim2.fromOffset(8, 6), nil)
	local fwdBtn = UIHelpers.createAeroButton(navHeader, "->", UDim2.fromOffset(30, 26), UDim2.fromOffset(40, 6), nil)

	local urlInput = Instance.new("TextBox")
	urlInput.Size = UDim2.new(1, -288, 0, 26)
	urlInput.Position = UDim2.fromOffset(76, 6)
	urlInput.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	urlInput.BorderSizePixel = 0
	urlInput.ClearTextOnFocus = false
	urlInput.Text = startUrl
	urlInput.TextXAlignment = Enum.TextXAlignment.Left
	urlInput.TextColor3 = Color3.fromRGB(18, 26, 38)
	urlInput.Font = Enum.Font.SourceSans
	urlInput.TextSize = 15
	urlInput.Parent = navHeader
	UIHelpers.addCorner(urlInput, 2)
	UIHelpers.addStroke(urlInput, Color3.fromRGB(128, 152, 182), 1)

	local goBtn = UIHelpers.createAeroButton(navHeader, "Перейти", UDim2.fromOffset(66, 26), UDim2.new(1, -206, 0, 6), nil)
	goBtn.TextSize = 13
	local homeBtn = UIHelpers.createAeroButton(navHeader, "Домой", UDim2.fromOffset(58, 26), UDim2.new(1, -136, 0, 6), nil)
	homeBtn.TextSize = 13
	local newTabBtn = UIHelpers.createAeroButton(navHeader, "+ Вкладка", UDim2.fromOffset(68, 26), UDim2.new(1, -74, 0, 6), nil)
	newTabBtn.TextSize = 12

	-- Строка вкладок и Избранного
	local favRow = Instance.new("ScrollingFrame")
	favRow.Size = UDim2.new(1, -16, 0, 28)
	favRow.Position = UDim2.fromOffset(8, 36)
	favRow.BackgroundTransparency = 1
	favRow.BorderSizePixel = 0
	favRow.ScrollBarThickness = 3
	favRow.CanvasSize = UDim2.fromOffset(920, 0)
	favRow.Parent = navHeader

	-- Навязчивый ретро-тулбар 2010 (появляется при adware или включается для атмосферы — #38)
	local adToolbar = Instance.new("Frame")
	adToolbar.Size = UDim2.new(1, 0, 0, 26)
	adToolbar.Position = UDim2.fromOffset(0, 66)
	adToolbar.BackgroundColor3 = Color3.fromRGB(255, 238, 168)
	adToolbar.BorderSizePixel = 0
	adToolbar.Visible = fs.ieToolbarAdware
	adToolbar.Parent = root
	UIHelpers.addStroke(adToolbar, Color3.fromRGB(204, 174, 78), 1)

	local adText = Instance.new("TextLabel")
	adText.Size = UDim2.new(1, -140, 1, 0)
	adText.Position = UDim2.fromOffset(10, 0)
	adText.BackgroundTransparency = 1
	adText.Text = "SputnikToolbar 2010: Курс USD 30.40 руб. | Анекдоты | Гороскоп | ВЫ ВЫИГРАЛИ ПРИЗ 1000-й ПОСЕТИТЕЛЬ!"
	adText.TextXAlignment = Enum.TextXAlignment.Left
	adText.TextColor3 = Color3.fromRGB(98, 52, 8)
	adText.Font = Enum.Font.SourceSansSemibold
	adText.TextSize = 13
	adText.Parent = adToolbar

	UIHelpers.createAeroButton(adToolbar, "Скрыть бар", UDim2.fromOffset(92, 20), UDim2.new(1, -100, 0, 3), function()
		adToolbar.Visible = false
	end).TextSize = 12

	-- Золотистая панель загрузки файлов IE9 внизу окна (#37)
	local dlBar = Instance.new("Frame")
	dlBar.Size = UDim2.new(1, -12, 0, 40)
	dlBar.Position = UDim2.new(0, 6, 1, -44)
	dlBar.BackgroundColor3 = Color3.fromRGB(255, 246, 206)
	dlBar.BorderSizePixel = 0
	dlBar.Visible = false
	dlBar.ZIndex = 30
	dlBar.Parent = root
	UIHelpers.addCorner(dlBar, 3)
	UIHelpers.addStroke(dlBar, Color3.fromRGB(214, 172, 58), 1.4)

	local dlLabel = Instance.new("TextLabel")
	dlLabel.Size = UDim2.new(1, -280, 1, 0)
	dlLabel.Position = UDim2.fromOffset(12, 0)
	dlLabel.BackgroundTransparency = 1
	dlLabel.TextXAlignment = Enum.TextXAlignment.Left
	dlLabel.TextTruncate = Enum.TextTruncate.AtEnd
	dlLabel.TextColor3 = Color3.fromRGB(44, 34, 12)
	dlLabel.Font = Enum.Font.SourceSansSemibold
	dlLabel.TextSize = 14
	dlLabel.ZIndex = 31
	dlLabel.Parent = dlBar

	local currentDlKey: string? = nil

	local runDlBtn = UIHelpers.createAeroButton(dlBar, "Выполнить", UDim2.fromOffset(92, 26), UDim2.new(1, -258, 0.5, -13), function()
		dlBar.Visible = false
		if currentDlKey and launchApp then
			launchApp("installer", currentDlKey)
		end
	end)
	runDlBtn.ZIndex = 31
	runDlBtn.TextSize = 13

	local openFolderBtn = UIHelpers.createAeroButton(dlBar, "Папка", UDim2.fromOffset(74, 26), UDim2.new(1, -160, 0.5, -13), function()
		dlBar.Visible = false
		if launchApp then
			launchApp("explorer", "downloads")
		end
	end)
	openFolderBtn.ZIndex = 31
	openFolderBtn.TextSize = 13

	local closeDlBtn = UIHelpers.createAeroButton(dlBar, "X", UDim2.fromOffset(28, 26), UDim2.new(1, -36, 0.5, -13), function()
		dlBar.Visible = false
	end)
	closeDlBtn.ZIndex = 31

	local function promptDownload(installerKey: string)
		local spec = Config.Installers[installerKey]
		if not spec then
			return
		end
		currentDlKey = installerKey
		fs:addDownload(installerKey)
		SoundFX.playNotify()
		local riskNote = (spec.isMalware or spec.spawnsVirusProcess) and " [Неизвестный издатель — РИСК ВИРУСА!]" or " [Проверено SmartScreen]"
		dlLabel.Text = "Выполнить или сохранить " .. spec.fileName .. " (" .. spec.sizeText .. ")?" .. riskNote
		dlBar.Visible = true
	end

	-- Основная прокручиваемая область веб-страницы
	local viewportScroll = Instance.new("ScrollingFrame")
	viewportScroll.Size = UDim2.new(1, 0, 1, -66)
	viewportScroll.Position = UDim2.fromOffset(0, 66)
	viewportScroll.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	viewportScroll.BorderSizePixel = 0
	viewportScroll.ScrollBarThickness = 10
	viewportScroll.Parent = root

	local navigateTo

	local fx = 0
	for _, fav in ipairs(Config.Favorites) do
		local fb = Instance.new("TextButton")
		fb.Size = UDim2.fromOffset(96, 22)
		fb.Position = UDim2.fromOffset(fx, 2)
		fb.BackgroundColor3 = Color3.fromRGB(238, 245, 254)
		fb.BorderSizePixel = 0
		fb.Text = "[" .. fav.badge .. "] " .. fav.title
		fb.TextTruncate = Enum.TextTruncate.AtEnd
		fb.TextColor3 = Color3.fromRGB(24, 48, 86)
		fb.Font = Enum.Font.SourceSans
		fb.TextSize = 12
		fb.Parent = favRow
		UIHelpers.addCorner(fb, 3)
		UIHelpers.addStroke(fb, Color3.fromRGB(174, 194, 218), 1)
		fb.Activated:Connect(function()
			SoundFX.playNavigate()
			navigateTo(fav.url)
		end)
		fx += 100
	end

	local function normalizeUrl(raw: string): string
		local s = string.lower(string.gsub(raw, "^%s*(.-)%s*$", "%1"))
		if s == "" then
			return "http://www.bing.com"
		end
		if string.find(s, "subloxy") then return "http://www.subloxyserf.com" end
		if string.find(s, "роблокс") or string.find(s, "roblox%.com") then return "http://www.roblox.com" end
		if string.find(s, "флеш") or string.find(s, "flash") then return "http://www.flashmir.ru" end
		if string.find(s, "робукс") or string.find(s, "free%-robux") then return "http://free-robux-generator-2017.ru" end
		if string.find(s, "kasper") or string.find(s, "антивирус") then return "http://www.kasperblox.ru" end
		if string.find(s, "форум") or string.find(s, "win7club") then return "http://forum.win7club.ru" end
		if string.find(s, "vidtube") or string.find(s, "youtube") or string.find(s, "видео") then return "http://www.vidtube2010.com" end
		if string.find(s, "всети") or string.find(s, "vseti") or string.find(s, "соц") then return "http://www.vseti2010.ru" end
		if not string.find(s, "^http") then
			return "http://" .. s
		end
		return s
	end

	navigateTo = function(rawTarget: string, fromHistory: boolean?)
		videoAliveToken += 1
		if flashCleanup then
			pcall(flashCleanup)
			flashCleanup = nil
		end
		for _, ch in ipairs(viewportScroll:GetChildren()) do
			ch:Destroy()
		end

		adToolbar.Visible = fs.ieToolbarAdware
		local topOffset = adToolbar.Visible and 92 or 66
		viewportScroll.Position = UDim2.fromOffset(0, topOffset)
		viewportScroll.Size = UDim2.new(1, 0, 1, -topOffset)

		local url = normalizeUrl(rawTarget)
		urlInput.Text = url
		local tab = tabs[activeTabIdx]
		if tab and not fromHistory then
			table.insert(tab.history, url)
			tab.histIdx = #tab.history
			tab.url = url
		end

		-- Проверка пользовательских сайтов из Студии модов (#91)
		for _, cSite in ipairs(fs.customSites) do
			if string.find(url, string.lower(cSite.slug), 1, true) then
				win:setTitle(cSite.title .. " — Internet Explorer")
				viewportScroll.BackgroundColor3 = Color3.fromRGB(244, 248, 255)
				viewportScroll.CanvasSize = UDim2.fromOffset(0, 360)
				local h = Instance.new("TextLabel")
				h.Size = UDim2.new(1, -40, 0, 38)
				h.Position = UDim2.fromOffset(20, 18)
				h.BackgroundTransparency = 1
				h.Text = cSite.title
				h.TextXAlignment = Enum.TextXAlignment.Left
				h.TextColor3 = Color3.fromRGB(18, 62, 138)
				h.Font = Enum.Font.GothamBold
				h.TextSize = 22
				h.Parent = viewportScroll

				local b = Instance.new("TextLabel")
				b.Size = UDim2.new(1, -40, 0, 220)
				b.Position = UDim2.fromOffset(20, 64)
				b.BackgroundTransparency = 1
				b.TextWrapped = true
				b.TextXAlignment = Enum.TextXAlignment.Left
				b.TextYAlignment = Enum.TextYAlignment.Top
				b.Text = cSite.body
				b.TextColor3 = Color3.fromRGB(28, 36, 48)
				b.Font = Enum.Font.SourceSans
				b.TextSize = 17
				b.Parent = viewportScroll
				return
			end
		end

		-- САЙТ 1: SUBLOXY SERF (www.subloxyserf.com)
		if string.find(url, "subloxyserf") then
			win:setTitle("Subloxy Serf PC Edition — Internet Explorer")
			viewportScroll.BackgroundColor3 = Color3.fromRGB(20, 42, 88)
			viewportScroll.CanvasSize = UDim2.fromOffset(0, 420)

			local hero = Instance.new("Frame")
			hero.Size = UDim2.new(1, -32, 0, 176)
			hero.Position = UDim2.fromOffset(16, 14)
			hero.BackgroundColor3 = Color3.fromRGB(245, 142, 24)
			hero.BorderSizePixel = 0
			hero.Parent = viewportScroll
			UIHelpers.addCorner(hero, 8)
			UIHelpers.addGradient(hero, Color3.fromRGB(255, 198, 42), Color3.fromRGB(214, 52, 26), 125)
			UIHelpers.addStroke(hero, Color3.fromRGB(255, 255, 255), 1.8)

			local hTitle = Instance.new("TextLabel")
			hTitle.Size = UDim2.new(1, -36, 0, 38)
			hTitle.Position = UDim2.fromOffset(18, 14)
			hTitle.BackgroundTransparency = 1
			hTitle.Text = "SUBLOXY SERF — PC EDITION (Для Windows 7)"
			hTitle.TextXAlignment = Enum.TextXAlignment.Left
			hTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
			hTitle.Font = Enum.Font.GothamBlack
			hTitle.TextSize = 22
			hTitle.Parent = hero

			local hDesc = Instance.new("TextLabel")
			hDesc.Size = UDim2.new(1, -36, 0, 52)
			hDesc.Position = UDim2.fromOffset(18, 54)
			hDesc.BackgroundTransparency = 1
			hDesc.TextWrapped = true
			hDesc.TextXAlignment = Enum.TextXAlignment.Left
			hDesc.Text = "Трёхмерный аркадный раннер по железнодорожным путям! Уклоняйтесь от поездов, собирайте золотые монеты и активируйте ховерборд."
			hDesc.TextColor3 = Color3.fromRGB(255, 248, 232)
			hDesc.Font = Enum.Font.SourceSansSemibold
			hDesc.TextSize = 16
			hDesc.Parent = hero

			UIHelpers.createAeroButton(hero, "Скачать SubloxySerf_Setup.exe (42.8 МБ)", UDim2.fromOffset(310, 38), UDim2.fromOffset(18, 118), function()
				promptDownload("SubloxySerf")
			end).Font = Enum.Font.SourceSansBold

		-- САЙТ 2: ROBLOX 2012 (www.roblox.com)
		elseif string.find(url, "roblox%.com") then
			win:setTitle("ROBLOX.com — Free Online Building Game — Internet Explorer")
			viewportScroll.BackgroundColor3 = Color3.fromRGB(238, 242, 248)
			viewportScroll.CanvasSize = UDim2.fromOffset(0, 410)

			local rbxNav = Instance.new("Frame")
			rbxNav.Size = UDim2.new(1, 0, 0, 44)
			rbxNav.BackgroundColor3 = Color3.fromRGB(24, 78, 158)
			rbxNav.BorderSizePixel = 0
			rbxNav.Parent = viewportScroll

			local rbxLogo = Instance.new("TextLabel")
			rbxLogo.Size = UDim2.fromOffset(156, 32)
			rbxLogo.Position = UDim2.fromOffset(16, 6)
			rbxLogo.BackgroundColor3 = Color3.fromRGB(214, 28, 28)
			rbxLogo.BorderSizePixel = 0
			rbxLogo.Text = "ROBLOX"
			rbxLogo.TextColor3 = Color3.fromRGB(255, 255, 255)
			rbxLogo.Font = Enum.Font.GothamBlack
			rbxLogo.TextSize = 20
			rbxLogo.Parent = rbxNav
			UIHelpers.addCorner(rbxLogo, 4)

			local banner = Instance.new("Frame")
			banner.Size = UDim2.new(1, -32, 0, 184)
			banner.Position = UDim2.fromOffset(16, 58)
			banner.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			banner.BorderSizePixel = 0
			banner.Parent = viewportScroll
			UIHelpers.addCorner(banner, 5)
			UIHelpers.addStroke(banner, Color3.fromRGB(196, 206, 222), 1)

			local bHead = Instance.new("TextLabel")
			bHead.Size = UDim2.new(1, -36, 0, 74)
			bHead.Position = UDim2.fromOffset(18, 14)
			bHead.BackgroundTransparency = 1
			bHead.TextWrapped = true
			bHead.TextXAlignment = Enum.TextXAlignment.Left
			bHead.Text = "ROBLOX Player (Сборка 2012 года)\nУстановите классический клиент для Windows 7 и пройдите полосу препятствий Classic Lava Obby."
			bHead.TextColor3 = Color3.fromRGB(24, 52, 104)
			bHead.Font = Enum.Font.SourceSansSemibold
			bHead.TextSize = 18
			bHead.Parent = banner

			UIHelpers.createAeroButton(banner, "PLAY NOW — Скачать RobloxPlayerLauncher.exe", UDim2.fromOffset(320, 40), UDim2.fromOffset(18, 114), function()
				promptDownload("Roblox2012")
			end).Font = Enum.Font.SourceSansBold

		-- САЙТ 3: ПОРТАЛ ФЛЕШ-ИГР FLASHMIR.RU (#40, #57)
		elseif string.find(url, "flashmir") then
			win:setTitle("FlashMir.ru — Браузерные Flash-игры 2010 — Internet Explorer")
			viewportScroll.BackgroundColor3 = Color3.fromRGB(22, 18, 36)
			viewportScroll.CanvasSize = UDim2.fromOffset(0, 430)

			local head = Instance.new("TextLabel")
			head.Size = UDim2.new(1, -32, 0, 30)
			head.Position = UDim2.fromOffset(16, 8)
			head.BackgroundTransparency = 1
			head.Text = "FlashMir.ru — Каталог аркадных Flash-игр (Adobe Flash Player 10.3)"
			head.TextXAlignment = Enum.TextXAlignment.Left
			head.TextColor3 = Color3.fromRGB(246, 206, 68)
			head.Font = Enum.Font.GothamBold
			head.TextSize = 17
			head.Parent = viewportScroll

			local holder = Instance.new("Frame")
			holder.Size = UDim2.new(1, -32, 0, 350)
			holder.Position = UDim2.fromOffset(16, 42)
			holder.BackgroundTransparency = 1
			holder.Parent = viewportScroll

			flashCleanup = FlashGamesWidget.mount(holder, fs)

		-- САЙТ 4: ФОРУМ WIN7CLUB.RU С ПУБЛИКАЦИЕЙ ПОСТОВ И ОТВЕТАМИ (#41, #56)
		elseif string.find(url, "win7club") then
			win:setTitle("Форум Win7Club.ru — Техподдержка и драйверы — Internet Explorer")
			viewportScroll.BackgroundColor3 = Color3.fromRGB(240, 244, 250)
			local y = 14

			local hdr = Instance.new("Frame")
			hdr.Size = UDim2.new(1, -32, 0, 56)
			hdr.Position = UDim2.fromOffset(16, y)
			hdr.BackgroundColor3 = Color3.fromRGB(32, 78, 142)
			hdr.BorderSizePixel = 0
			hdr.Parent = viewportScroll
			UIHelpers.addCorner(hdr, 4)

			local hLbl = Instance.new("TextLabel")
			hLbl.Size = UDim2.new(1, -240, 1, 0)
			hLbl.Position = UDim2.fromOffset(14, 0)
			hLbl.BackgroundTransparency = 1
			hLbl.Text = "Конференция Win7Club.ru (phpBB 2010) — Обсуждение Windows 7 SP1"
			hLbl.TextXAlignment = Enum.TextXAlignment.Left
			hLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
			hLbl.Font = Enum.Font.SourceSansBold
			hLbl.TextSize = 17
			hLbl.Parent = hdr

			UIHelpers.createAeroButton(hdr, "Скачать WHQL Драйверы", UDim2.fromOffset(186, 30), UDim2.new(1, -198, 0.5, -15), function()
				promptDownload("DriverPack")
			end).TextSize = 13

			y += 66
			for _, post in ipairs(FORUM_POSTS) do
				local pBox = Instance.new("Frame")
				pBox.Size = UDim2.new(1, -32, 0, 74)
				pBox.Position = UDim2.fromOffset(16, y)
				pBox.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				pBox.BorderSizePixel = 0
				pBox.Parent = viewportScroll
				UIHelpers.addStroke(pBox, Color3.fromRGB(194, 208, 226), 1)

				local meta = Instance.new("TextLabel")
				meta.Size = UDim2.new(1, -20, 0, 20)
				meta.Position = UDim2.fromOffset(10, 4)
				meta.BackgroundTransparency = 1
				meta.Text = post.author .. "  •  " .. post.time
				meta.TextXAlignment = Enum.TextXAlignment.Left
				meta.TextColor3 = Color3.fromRGB(32, 84, 152)
				meta.Font = Enum.Font.SourceSansBold
				meta.TextSize = 14
				meta.Parent = pBox

				local body = Instance.new("TextLabel")
				body.Size = UDim2.new(1, -20, 0, 46)
				body.Position = UDim2.fromOffset(10, 24)
				body.BackgroundTransparency = 1
				body.TextWrapped = true
				body.TextXAlignment = Enum.TextXAlignment.Left
				body.TextYAlignment = Enum.TextYAlignment.Top
				body.Text = post.text
				body.TextColor3 = Color3.fromRGB(26, 32, 44)
				body.Font = Enum.Font.SourceSans
				body.TextSize = 14
				body.Parent = pBox
				y += 80
			end

			local replyInput = Instance.new("TextBox")
			replyInput.Size = UDim2.new(1, -196, 0, 32)
			replyInput.Position = UDim2.fromOffset(16, y + 6)
			replyInput.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			replyInput.BorderSizePixel = 0
			replyInput.ClearTextOnFocus = false
			replyInput.Text = ""
			replyInput.PlaceholderText = "Написать сообщение в тему форума..."
			replyInput.TextXAlignment = Enum.TextXAlignment.Left
			replyInput.TextColor3 = Color3.fromRGB(22, 28, 38)
			replyInput.Font = Enum.Font.SourceSans
			replyInput.TextSize = 15
			replyInput.Parent = viewportScroll
			UIHelpers.addStroke(replyInput, Color3.fromRGB(148, 168, 194), 1)

			UIHelpers.createAeroButton(viewportScroll, "Отправить ответ", UDim2.fromOffset(148, 32), UDim2.new(1, -168, 0, y + 6), function()
				if #replyInput.Text == 0 then
					return
				end
				local msg = replyInput.Text
				table.insert(FORUM_POSTS, {
					author = fs.username .. " [Участник]",
					time = fs:getFormattedClock("%d.%m.%Y %H:%M"),
					text = msg,
				})
				table.insert(FORUM_POSTS, {
					author = "OldSchool_Guru [Старожил]",
					time = fs:getFormattedClock("%d.%m.%Y %H:%M"),
					text = "@" .. fs.username .. " Отличный вопрос! Рекомендую также сделать контрольную точку в Панели управления -> Восстановление.",
				})
				fs:addXP(25)
				navigateTo(url, true)
			end).TextSize = 13

			viewportScroll.CanvasSize = UDim2.fromOffset(0, y + 60)

		-- САЙТ 5: VIDTUBE 2010 — ФЕЙКОВЫЙ YOUTUBE С ВИДЕО И КОММЕНТАРИЯМИ (#42)
		elseif string.find(url, "vidtube") then
			win:setTitle("VidTube 2010 — Broadcast Yourself — Internet Explorer")
			viewportScroll.BackgroundColor3 = Color3.fromRGB(246, 246, 246)
			viewportScroll.CanvasSize = UDim2.fromOffset(0, 480)
			local currentVid = VIDTUBE_VIDEOS[1]
			local quality = "360p"
			local myVidToken = videoAliveToken

			local playerScreen = Instance.new("Frame")
			playerScreen.Size = UDim2.fromOffset(470, 230)
			playerScreen.Position = UDim2.fromOffset(16, 14)
			playerScreen.BackgroundColor3 = currentVid.bg
			playerScreen.BorderSizePixel = 0
			playerScreen.ClipsDescendants = true
			playerScreen.Parent = viewportScroll
			UIHelpers.addStroke(playerScreen, Color3.fromRGB(40, 40, 40), 2)

			local screenText = Instance.new("TextLabel")
			screenText.Size = UDim2.new(1, -32, 1, -40)
			screenText.Position = UDim2.fromOffset(16, 12)
			screenText.BackgroundTransparency = 1
			screenText.TextWrapped = true
			screenText.Text = currentVid.slideText
			screenText.TextColor3 = Color3.fromRGB(255, 255, 255)
			screenText.Font = Enum.Font.RobotoMono
			screenText.TextSize = 16
			screenText.Parent = playerScreen

			local seekTrack, seekFill = UIHelpers.createProgressBar(playerScreen, UDim2.new(1, -16, 0, 8), UDim2.new(0, 8, 1, -14), 0.15)
			seekFill.BackgroundColor3 = Color3.fromRGB(214, 36, 36)
			seekTrack.BackgroundColor3 = Color3.fromRGB(58, 58, 58)

			task.spawn(function()
				local p = 0.05
				while videoAliveToken == myVidToken and playerScreen.Parent do
					p = (p + 0.04) % 1.0
					seekFill.Size = UDim2.fromScale(p, 1)
					task.wait(0.35)
				end
			end)

			local vTitleLbl = Instance.new("TextLabel")
			vTitleLbl.Size = UDim2.fromOffset(470, 26)
			vTitleLbl.Position = UDim2.fromOffset(16, 250)
			vTitleLbl.BackgroundTransparency = 1
			vTitleLbl.Text = currentVid.title .. " [" .. quality .. "]"
			vTitleLbl.TextXAlignment = Enum.TextXAlignment.Left
			vTitleLbl.TextColor3 = Color3.fromRGB(22, 22, 26)
			vTitleLbl.Font = Enum.Font.SourceSansBold
			vTitleLbl.TextSize = 17
			vTitleLbl.Parent = viewportScroll

			local likeBtn = UIHelpers.createAeroButton(viewportScroll, "Нравится (" .. tostring(currentVid.likes) .. ")", UDim2.fromOffset(128, 26), UDim2.fromOffset(16, 280), nil)
			likeBtn.Activated:Connect(function()
				currentVid.likes += 1
				likeBtn.Text = "Нравится (" .. tostring(currentVid.likes) .. ")"
			end)

			UIHelpers.createAeroButton(viewportScroll, "Качество 240p/480p", UDim2.fromOffset(140, 26), UDim2.fromOffset(152, 280), function()
				quality = (quality == "360p") and "480p HQ" or "240p"
				vTitleLbl.Text = currentVid.title .. " [" .. quality .. "]"
			end).TextSize = 13

			UIHelpers.createAeroButton(viewportScroll, "Следующее видео", UDim2.fromOffset(140, 26), UDim2.fromOffset(300, 280), function()
				currentVid = (currentVid == VIDTUBE_VIDEOS[1]) and VIDTUBE_VIDEOS[2] or VIDTUBE_VIDEOS[1]
				playerScreen.BackgroundColor3 = currentVid.bg
				screenText.Text = currentVid.slideText
				vTitleLbl.Text = currentVid.title .. " [" .. quality .. "]"
				likeBtn.Text = "Нравится (" .. tostring(currentVid.likes) .. ")"
			end).TextSize = 13

			local commBox = Instance.new("TextLabel")
			commBox.Size = UDim2.new(1, -32, 0, 78)
			commBox.Position = UDim2.fromOffset(16, 316)
			commBox.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			commBox.BorderSizePixel = 0
			commBox.TextWrapped = true
			commBox.TextXAlignment = Enum.TextXAlignment.Left
			commBox.TextYAlignment = Enum.TextYAlignment.Top
			commBox.Text = "Комментарии зрителей:\n• " .. table.concat(currentVid.comments, "\n• ")
			commBox.TextColor3 = Color3.fromRGB(34, 38, 46)
			commBox.Font = Enum.Font.SourceSans
			commBox.TextSize = 14
			commBox.Parent = viewportScroll
			UIHelpers.addStroke(commBox, Color3.fromRGB(210, 210, 210), 1)

			local cInput = Instance.new("TextBox")
			cInput.Size = UDim2.fromOffset(360, 28)
			cInput.Position = UDim2.fromOffset(16, 404)
			cInput.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			cInput.BorderSizePixel = 0
			cInput.ClearTextOnFocus = false
			cInput.Text = ""
			cInput.PlaceholderText = "Оставить комментарий под видео..."
			cInput.TextXAlignment = Enum.TextXAlignment.Left
			cInput.TextColor3 = Color3.fromRGB(20, 24, 30)
			cInput.Font = Enum.Font.SourceSans
			cInput.TextSize = 14
			cInput.Parent = viewportScroll
			UIHelpers.addStroke(cInput, Color3.fromRGB(168, 178, 192), 1)

			UIHelpers.createAeroButton(viewportScroll, "Опубликовать", UDim2.fromOffset(118, 28), UDim2.fromOffset(384, 404), function()
				if #cInput.Text > 0 then
					table.insert(currentVid.comments, fs.username .. ": " .. cInput.Text)
					cInput.Text = ""
					commBox.Text = "Комментарии зрителей:\n• " .. table.concat(currentVid.comments, "\n• ")
				end
			end).TextSize = 13

		-- САЙТ 6: СОЦСЕТЬ В СТИЛЕ 2010 «ВСЕТИ» (#43)
		elseif string.find(url, "vseti") then
			win:setTitle("ВСети — Моя Страница — Internet Explorer")
			viewportScroll.BackgroundColor3 = Color3.fromRGB(242, 245, 249)
			viewportScroll.CanvasSize = UDim2.fromOffset(0, 470)

			local vkTop = Instance.new("Frame")
			vkTop.Size = UDim2.new(1, 0, 0, 38)
			vkTop.BackgroundColor3 = Color3.fromRGB(74, 118, 168)
			vkTop.BorderSizePixel = 0
			vkTop.Parent = viewportScroll

			local vkLogo = Instance.new("TextLabel")
			vkLogo.Size = UDim2.new(1, -32, 1, 0)
			vkLogo.Position = UDim2.fromOffset(16, 0)
			vkLogo.BackgroundTransparency = 1
			vkLogo.Text = "ВСети 2010   |   Моя Страница   •   Друзья (42)   •   Фотографии   •   Аудиозаписи"
			vkLogo.TextXAlignment = Enum.TextXAlignment.Left
			vkLogo.TextColor3 = Color3.fromRGB(255, 255, 255)
			vkLogo.Font = Enum.Font.SourceSansBold
			vkLogo.TextSize = 16
			vkLogo.Parent = vkTop

			local profCard = Instance.new("Frame")
			profCard.Size = UDim2.new(1, -32, 0, 96)
			profCard.Position = UDim2.fromOffset(16, 48)
			profCard.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			profCard.BorderSizePixel = 0
			profCard.Parent = viewportScroll
			UIHelpers.addStroke(profCard, Color3.fromRGB(208, 218, 232), 1)

			UIHelpers.createAvatarTile(profCard, fs:getCurrentAvatar(), UDim2.fromOffset(72, 72), UDim2.fromOffset(12, 12))

			local pInfo = Instance.new("TextLabel")
			pInfo.Size = UDim2.new(1, -104, 1, -16)
			pInfo.Position = UDim2.fromOffset(96, 8)
			pInfo.BackgroundTransparency = 1
			pInfo.TextWrapped = true
			pInfo.TextXAlignment = Enum.TextXAlignment.Left
			pInfo.Text = string.format("%s  [Online с ПК Windows 7]\nГород: Новосибирск  •  Рейтинг страницы: %d%%\nСтатус: Настраиваю Aero Glass и играю в Subloxy Serf!", fs.username, 100 + fs.userLevel * 15)
			pInfo.TextColor3 = Color3.fromRGB(32, 58, 96)
			pInfo.Font = Enum.Font.SourceSansSemibold
			pInfo.TextSize = 15
			pInfo.Parent = profCard

			local wInput = Instance.new("TextBox")
			wInput.Size = UDim2.new(1, -184, 0, 30)
			wInput.Position = UDim2.fromOffset(16, 156)
			wInput.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			wInput.BorderSizePixel = 0
			wInput.ClearTextOnFocus = false
			wInput.Text = ""
			wInput.PlaceholderText = "Что у вас нового на стене?"
			wInput.TextXAlignment = Enum.TextXAlignment.Left
			wInput.TextColor3 = Color3.fromRGB(24, 30, 40)
			wInput.Font = Enum.Font.SourceSans
			wInput.TextSize = 14
			wInput.Parent = viewportScroll
			UIHelpers.addStroke(wInput, Color3.fromRGB(168, 184, 206), 1)

			UIHelpers.createAeroButton(viewportScroll, "Написать на стене", UDim2.fromOffset(142, 30), UDim2.new(1, -158, 0, 156), function()
				if #wInput.Text > 0 then
					table.insert(VSETI_WALL, 1, { author = fs.username, text = wInput.Text, likes = 1 })
					navigateTo(url, true)
				end
			end).TextSize = 13

			local wy = 198
			for _, wpItem in ipairs(VSETI_WALL) do
				local wc = Instance.new("Frame")
				wc.Size = UDim2.new(1, -32, 0, 62)
				wc.Position = UDim2.fromOffset(16, wy)
				wc.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				wc.BorderSizePixel = 0
				wc.Parent = viewportScroll
				UIHelpers.addStroke(wc, Color3.fromRGB(214, 224, 236), 1)

				local wl = Instance.new("TextLabel")
				wl.Size = UDim2.new(1, -150, 1, -8)
				wl.Position = UDim2.fromOffset(10, 4)
				wl.BackgroundTransparency = 1
				wl.TextWrapped = true
				wl.TextXAlignment = Enum.TextXAlignment.Left
				wl.Text = wpItem.author .. ":\n" .. wpItem.text
				wl.TextColor3 = Color3.fromRGB(28, 36, 48)
				wl.Font = Enum.Font.SourceSans
				wl.TextSize = 14
				wl.Parent = wc

				local lk = UIHelpers.createAeroButton(wc, "Мне нравится (" .. tostring(wpItem.likes) .. ")", UDim2.fromOffset(132, 26), UDim2.new(1, -140, 0.5, -13), nil)
				lk.TextSize = 12
				lk.Activated:Connect(function()
					wpItem.likes += 1
					lk.Text = "Мне нравится (" .. tostring(wpItem.likes) .. ")"
				end)
				wy += 68
			end

		-- САЙТ 7: НАКРУТЧИК РОБУКСОВ -> СИМУЛЯЦИЯ WANNACRY
		elseif string.find(url, "free%-robux") then
			win:setTitle("Генератор Робуксов v4.0 — 100% НЕ ОБМАН — Internet Explorer")
			viewportScroll.BackgroundColor3 = Color3.fromRGB(10, 20, 12)
			viewportScroll.CanvasSize = UDim2.fromOffset(0, 440)

			local scamBox = Instance.new("Frame")
			scamBox.Size = UDim2.new(1, -32, 0, 260)
			scamBox.Position = UDim2.fromOffset(16, 14)
			scamBox.BackgroundColor3 = Color3.fromRGB(18, 38, 22)
			scamBox.BorderSizePixel = 0
			scamBox.Parent = viewportScroll
			UIHelpers.addCorner(scamBox, 6)
			UIHelpers.addStroke(scamBox, Color3.fromRGB(58, 238, 92), 2)

			local sTitle = Instance.new("TextLabel")
			sTitle.Size = UDim2.new(1, -24, 0, 34)
			sTitle.Position = UDim2.fromOffset(12, 10)
			sTitle.BackgroundTransparency = 1
			sTitle.Text = "ВЗЛОМАВАТЕЛЬ РОБУКСОВ v4.0 — СТО ПРОЦЕНТОВ НЕ ОБМАН"
			sTitle.TextColor3 = Color3.fromRGB(78, 255, 112)
			sTitle.Font = Enum.Font.GothamBlack
			sTitle.TextSize = 18
			sTitle.Parent = scamBox

			local statusGen = Instance.new("TextLabel")
			statusGen.Size = UDim2.new(1, -36, 0, 44)
			statusGen.Position = UDim2.fromOffset(18, 52)
			statusGen.BackgroundTransparency = 1
			statusGen.TextWrapped = true
			statusGen.TextXAlignment = Enum.TextXAlignment.Left
			statusGen.Text = "Выбрано: 999 999 R$ без пароля! Скачайте активатор ниже или запустите онлайн-скрипт.\n(Игровая пародия внутри симулятора: запускает учебный экран Wana Decrypt0r 2.0)"
			statusGen.TextColor3 = Color3.fromRGB(214, 248, 220)
			statusGen.Font = Enum.Font.SourceSans
			statusGen.TextSize = 15
			statusGen.Parent = scamBox

			UIHelpers.createAeroButton(scamBox, "Скачать Robux_Generator_v4_NoBan.exe", UDim2.fromOffset(290, 42), UDim2.fromOffset(18, 120), function()
				promptDownload("RobuxHack")
			end).Font = Enum.Font.SourceSansBold

			UIHelpers.createAeroButton(scamBox, "Онлайн-накрутка в 1 клик", UDim2.fromOffset(230, 42), UDim2.fromOffset(318, 120), function()
				SoundFX.playWannaCryAlert()
				fs:triggerWannaCry()
				if launchApp then
					launchApp("wannacry")
				end
			end).Font = Enum.Font.SourceSansBold

		-- САЙТ 8: АНТИВИРУС KASPERBLOX И МАГАЗИН ЛИЦЕНЗИОННОГО / ПИРАТСКОГО СОФТА (#66)
		elseif string.find(url, "kasperblox") then
			win:setTitle("KasperBlox & Каталог программ Windows 7 — Internet Explorer")
			viewportScroll.BackgroundColor3 = Color3.fromRGB(238, 247, 244)
			viewportScroll.CanvasSize = UDim2.fromOffset(0, 410)

			local card = Instance.new("Frame")
			card.Size = UDim2.new(1, -32, 0, 168)
			card.Position = UDim2.fromOffset(16, 14)
			card.BackgroundColor3 = Color3.fromRGB(14, 126, 92)
			card.BorderSizePixel = 0
			card.Parent = viewportScroll
			UIHelpers.addCorner(card, 6)

			local kt = Instance.new("TextLabel")
			kt.Size = UDim2.new(1, -36, 0, 74)
			kt.Position = UDim2.fromOffset(18, 14)
			kt.BackgroundTransparency = 1
			kt.TextWrapped = true
			kt.TextXAlignment = Enum.TextXAlignment.Left
			kt.Text = "KasperBlox Internet Security 2012 для Windows 7\nЗащита от троянов, рекламных тулбаров и учебного шифровальщика Wana Decrypt0r 2.0."
			kt.TextColor3 = Color3.fromRGB(255, 255, 255)
			kt.Font = Enum.Font.SourceSansBold
			kt.TextSize = 18
			kt.Parent = card

			UIHelpers.createAeroButton(card, "Скачать KasperBlox_IS_2012.exe (Лицензия, бесплатно)", UDim2.fromOffset(340, 36), UDim2.fromOffset(18, 110), function()
				promptDownload("KasperBlox")
			end)

			local pirateCard = Instance.new("Frame")
			pirateCard.Size = UDim2.new(1, -32, 0, 148)
			pirateCard.Position = UDim2.fromOffset(16, 198)
			pirateCard.BackgroundColor3 = Color3.fromRGB(255, 246, 230)
			pirateCard.BorderSizePixel = 0
			pirateCard.Parent = viewportScroll
			UIHelpers.addCorner(pirateCard, 6)
			UIHelpers.addStroke(pirateCard, Color3.fromRGB(214, 152, 58), 1)

			local pt = Instance.new("TextLabel")
			pt.Size = UDim2.new(1, -36, 0, 64)
			pt.Position = UDim2.fromOffset(18, 12)
			pt.BackgroundTransparency = 1
			pt.TextWrapped = true
			pt.TextXAlignment = Enum.TextXAlignment.Left
			pt.Text = "Неофициальный трекер-раздел: MegaSoft 2010 RePack + Crack\nЭкономит деньги на лицензиях, но не имеет цифровой подписи и может запустить рекламный вирус-процесс!"
			pt.TextColor3 = Color3.fromRGB(92, 48, 14)
			pt.Font = Enum.Font.SourceSansSemibold
			pt.TextSize = 15
			pt.Parent = pirateCard

			UIHelpers.createAeroButton(pirateCard, "Скачать пиратский репак (На свой страх и риск)", UDim2.fromOffset(330, 34), UDim2.fromOffset(18, 94), function()
				promptDownload("PirateRepack")
			end)

		-- САЙТ ПО УМОЛЧАНИЮ: ПОИСКОВИК BING 2010 И НОВОСТИ (#32)
		else
			win:setTitle("Bing — Поиск и Портал 2010 — Internet Explorer")
			viewportScroll.BackgroundColor3 = Color3.fromRGB(246, 249, 254)

			local bingHero = Instance.new("Frame")
			bingHero.Size = UDim2.new(1, -32, 0, 104)
			bingHero.Position = UDim2.fromOffset(16, 12)
			bingHero.BackgroundColor3 = Color3.fromRGB(16, 86, 168)
			bingHero.BorderSizePixel = 0
			bingHero.Parent = viewportScroll
			UIHelpers.addCorner(bingHero, 6)
			UIHelpers.addGradient(bingHero, Color3.fromRGB(14, 68, 146), Color3.fromRGB(48, 152, 224), 120)

			local bTitle = Instance.new("TextLabel")
			bTitle.Size = UDim2.fromOffset(420, 34)
			bTitle.Position = UDim2.fromOffset(18, 10)
			bTitle.BackgroundTransparency = 1
			bTitle.Text = "bing  •  Информационный портал 2009–2012"
			bTitle.TextXAlignment = Enum.TextXAlignment.Left
			bTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
			bTitle.Font = Enum.Font.GothamBold
			bTitle.TextSize = 21
			bTitle.Parent = bingHero

			local bigQuery = Instance.new("TextBox")
			bigQuery.Size = UDim2.new(1, -156, 0, 32)
			bigQuery.Position = UDim2.fromOffset(18, 54)
			bigQuery.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			bigQuery.BorderSizePixel = 0
			bigQuery.ClearTextOnFocus = false
			bigQuery.Text = ""
			bigQuery.PlaceholderText = "Поиск: форум, vidtube, всети, subloxy, роблокс, флеш игры..."
			bigQuery.TextXAlignment = Enum.TextXAlignment.Left
			bigQuery.TextColor3 = Color3.fromRGB(22, 30, 44)
			bigQuery.Font = Enum.Font.SourceSans
			bigQuery.TextSize = 15
			bigQuery.Parent = bingHero
			UIHelpers.addCorner(bigQuery, 3)

			UIHelpers.createAeroButton(bingHero, "Найти", UDim2.fromOffset(108, 32), UDim2.new(1, -126, 0, 54), function()
				navigateTo(bigQuery.Text)
			end).Font = Enum.Font.SourceSansBold

			local results = {
				{ title = "Форум Win7Club.ru — Драйверы, решение проблем и живое общение", url = "http://forum.win7club.ru", snippet = "Задайте вопрос на форуме 2010 года, получите ответ и скачайте подписанный пакет драйверов Realtek WHQL." },
				{ title = "VidTube 2010 — Видеохостинг (Обзоры Windows 7, HyperCam 2, ROBLOX)", url = "http://www.vidtube2010.com", snippet = "Смотрите ролики в 240p/480p, ставьте оценки и оставляйте комментарии." },
				{ title = "ВСети 2010 — Социальная сеть (Стена, Друзья, Статусы)", url = "http://www.vseti2010.ru", snippet = "Классическая сине-белая соцсеть 2010 года: стена, сердечки Мне нравится и рейтинг профиля." },
				{ title = "Subloxy Serf PC Edition — Официальный сайт 3D-раннера", url = "http://www.subloxyserf.com", snippet = "Бесплатно скачайте SubloxySerf_Setup.exe для Windows 7." },
				{ title = "ROBLOX.com — Скачать клиент ROBLOX Player (2012)", url = "http://www.roblox.com", snippet = "Официальный лаунчер ROBLOX 2012 года с полосой препятствий Classic Obby." },
				{ title = "FlashMir.ru — Играть в браузерные Flash-игры онлайн", url = "http://www.flashmir.ru", snippet = "Flappy Blox, Змейка 2010, Кликер Печеньки и Арканоид без установки." },
				{ title = "KasperBlox 2012 и Каталог софта (Лицензии и Репаки)", url = "http://www.kasperblox.ru", snippet = "Антивирусная защита с карантином, а также раздел неофициальных репаков." },
				{ title = "Генератор 999,999 R$ Бесплатно — 100% НЕ ОБМАН", url = "http://free-robux-generator-2017.ru", snippet = "Внимание SmartScreen: подозрительный сайт с риском шифровальщика Wana Decrypt0r 2.0." },
			}

			for _, cs in ipairs(fs.customSites) do
				table.insert(results, 1, {
					title = cs.title .. " (Пользовательский сайт)",
					url = "http://mysite.local/" .. cs.slug,
					snippet = cs.body,
				})
			end

			local y = 126
			for _, r in ipairs(results) do
				local card = Instance.new("TextButton")
				card.Size = UDim2.new(1, -32, 0, 56)
				card.Position = UDim2.fromOffset(16, y)
				card.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				card.BorderSizePixel = 0
				card.Text = ""
				card.Parent = viewportScroll
				UIHelpers.addCorner(card, 4)
				UIHelpers.addStroke(card, Color3.fromRGB(210, 222, 238), 1)

				local rt = Instance.new("TextLabel")
				rt.Size = UDim2.new(1, -24, 0, 22)
				rt.Position = UDim2.fromOffset(12, 4)
				rt.BackgroundTransparency = 1
				rt.Text = r.title
				rt.TextXAlignment = Enum.TextXAlignment.Left
				rt.TextColor3 = Color3.fromRGB(16, 72, 168)
				rt.Font = Enum.Font.SourceSansBold
				rt.TextSize = 15
				rt.Parent = card

				local rs = Instance.new("TextLabel")
				rs.Size = UDim2.new(1, -24, 0, 24)
				rs.Position = UDim2.fromOffset(12, 26)
				rs.BackgroundTransparency = 1
				rs.TextTruncate = Enum.TextTruncate.AtEnd
				rs.Text = r.url .. " — " .. r.snippet
				rs.TextXAlignment = Enum.TextXAlignment.Left
				rs.TextColor3 = Color3.fromRGB(58, 72, 92)
				rs.Font = Enum.Font.SourceSans
				rs.TextSize = 13
				rs.Parent = card

				card.Activated:Connect(function()
					SoundFX.playNavigate()
					navigateTo(r.url)
				end)
				y += 62
			end
			viewportScroll.CanvasSize = UDim2.fromOffset(0, y + 20)
		end
	end

	backBtn.Activated:Connect(function()
		local tab = tabs[activeTabIdx]
		if tab and tab.histIdx > 1 then
			tab.histIdx -= 1
			navigateTo(tab.history[tab.histIdx], true)
		end
	end)

	fwdBtn.Activated:Connect(function()
		local tab = tabs[activeTabIdx]
		if tab and tab.histIdx < #tab.history then
			tab.histIdx += 1
			navigateTo(tab.history[tab.histIdx], true)
		end
	end)

	goBtn.Activated:Connect(function()
		navigateTo(urlInput.Text)
	end)

	homeBtn.Activated:Connect(function()
		navigateTo(fs.ieHomePage or "http://www.bing.com")
	end)

	newTabBtn.Activated:Connect(function()
		table.insert(tabs, { title = "Новая вкладка", url = "http://www.bing.com", history = { "http://www.bing.com" }, histIdx = 1 })
		activeTabIdx = #tabs
		navigateTo("http://www.bing.com")
	end)

	urlInput.FocusLost:Connect(function(enter)
		if enter then
			navigateTo(urlInput.Text)
		end
	end)

	win.onClose = function()
		videoAliveToken += 1
		if flashCleanup then
			pcall(flashCleanup)
		end
	end

	win.navigateTo = navigateTo
	win.promptDownload = promptDownload
	navigateTo(startUrl, true)
	return win
end

return InternetExplorerApp
