--!nonstrict
-- Оболочка рабочего стола Windows 7 Aero Glass (соответствует скриншоту Windows_7_SP1_screenshot.png)
-- Включает: Обои Harmony + кастомные обои из Paint + режим WannaCry, ярлыки рабочего стола, ПКМ-меню,
-- Панель задач Aero, круглая кнопка «Пуск», двухколоночное меню «Пуск» с поиском, часы/календарь и BSOD!

local Config = require(script.Parent.Config)
local UIHelpers = require(script.Parent.UIHelpers)
local SoundFX = require(script.Parent.SoundFX)

local DesktopShell = {}
DesktopShell.__index = DesktopShell

function DesktopShell.new(desktopRoot: Frame, wm: any, fs: any, callbacks: {
	launchApp: (string, any?) -> (),
	onReboot: () -> (),
	onReinstall: () -> (),
})
	local self = setmetatable({}, DesktopShell)
	self.desktopRoot = desktopRoot
	self.wm = wm
	self.fs = fs
	self.callbacks = callbacks
	self.startMenuOpen = false
	self.calendarOpen = false

	self:_build()
	return self
end

function DesktopShell:_build()
	local root = self.desktopRoot
	local theme = self.fs:getTheme()

	-- 1. СЛОЙ ОБОЕВ РАБОЧЕГО СТОЛА
	local wp = Instance.new("Frame")
	wp.Name = "WallpaperLayer"
	wp.Size = UDim2.fromScale(1, 1)
	wp.BackgroundColor3 = theme.wallpaperMid
	wp.BorderSizePixel = 0
	wp.ZIndex = 1
	wp.Parent = root

	local wpGrad = UIHelpers.addGradient(wp, theme.wallpaperTop, theme.wallpaperBottom, 130, theme.wallpaperMid)

	-- Декоративные световые волны Windows 7 Harmony
	local harmonyContainer = Instance.new("Frame")
	harmonyContainer.Size = UDim2.fromScale(1, 1)
	harmonyContainer.BackgroundTransparency = 1
	harmonyContainer.Parent = wp

	local glowCircle = Instance.new("Frame")
	glowCircle.Size = UDim2.fromOffset(340, 340)
	glowCircle.Position = UDim2.fromScale(0.5, 0.46)
	glowCircle.AnchorPoint = Vector2.new(0.5, 0.5)
	glowCircle.BackgroundColor3 = theme.glowColor
	glowCircle.BackgroundTransparency = 0.78
	glowCircle.BorderSizePixel = 0
	glowCircle.Parent = harmonyContainer
	UIHelpers.addCorner(glowCircle, 999)

	UIHelpers.createWin7Flag(harmonyContainer, UDim2.fromOffset(148, 136), UDim2.fromScale(0.5, 0.46), Vector2.new(0.5, 0.5))

	-- Слой кастомного рисунка из Paint (если пользователь нажал "Сделать обоями ПК")
	local customPaintLayer = Instance.new("Frame")
	customPaintLayer.Name = "CustomPaintWallpaper"
	customPaintLayer.Size = UDim2.fromScale(1, 1)
	customPaintLayer.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	customPaintLayer.BorderSizePixel = 0
	customPaintLayer.Visible = false
	customPaintLayer.ClipsDescendants = true
	customPaintLayer.Parent = wp

	-- Слой страшного чёрно-красного предупреждения WannaCry на обоях!
	local wannaCryBanner = Instance.new("Frame")
	wannaCryBanner.Name = "WannaCryWallpaper"
	wannaCryBanner.Size = UDim2.fromScale(1, 1)
	wannaCryBanner.BackgroundColor3 = Color3.fromRGB(10, 8, 10)
	wannaCryBanner.BorderSizePixel = 0
	wannaCryBanner.Visible = false
	wannaCryBanner.Parent = wp

	local wcWallTxt = Instance.new("TextLabel")
	wcWallTxt.Size = UDim2.fromOffset(580, 150)
	wcWallTxt.Position = UDim2.new(0.5, 0, 0.24, 0)
	wcWallTxt.AnchorPoint = Vector2.new(0.5, 0.5)
	wcWallTxt.BackgroundTransparency = 1
	wcWallTxt.TextWrapped = true
	wcWallTxt.Text = "Ooops, your important files are encrypted.\n[ИГРОВОЙ СИМУЛЯТОР Wana Decrypt0r 2.0]\nОткройте окно Wana Decrypt0r 2.0 и нажмите [Decrypt], чтобы спасти ПК!"
	wcWallTxt.TextColor3 = Color3.fromRGB(238, 42, 42)
	wcWallTxt.Font = Enum.Font.GothamBold
	wcWallTxt.TextSize = 20
	wcWallTxt.Parent = wannaCryBanner

	-- 2. СЛОЙ ЯРЛЫКОВ РАБОЧЕГО СТОЛА
	local iconsLayer = Instance.new("Frame")
	iconsLayer.Name = "DesktopIconsLayer"
	iconsLayer.Size = UDim2.new(1, 0, 1, -40)
	iconsLayer.BackgroundTransparency = 1
	iconsLayer.ZIndex = 2
	iconsLayer.Parent = root

	-- Клик по пустому месту рабочего стола закрывает меню Пуск и ПКМ-меню
	local desktopBgButton = Instance.new("TextButton")
	desktopBgButton.Size = UDim2.fromScale(1, 1)
	desktopBgButton.BackgroundTransparency = 1
	desktopBgButton.Text = ""
	desktopBgButton.AutoButtonColor = false
	desktopBgButton.Parent = iconsLayer

	local iconsGridHolder = Instance.new("Frame")
	iconsGridHolder.Size = UDim2.new(1, -24, 1, -56)
	iconsGridHolder.Position = UDim2.fromOffset(12, 44) -- Отступ сверху под кнопку меню Roblox
	iconsGridHolder.BackgroundTransparency = 1
	iconsGridHolder.Parent = iconsLayer

	-- Контекстное меню ПКМ рабочего стола Windows 7
	local ctxMenu = Instance.new("Frame")
	ctxMenu.Name = "ContextMenu"
	ctxMenu.Size = UDim2.fromOffset(226, 154)
	ctxMenu.BackgroundColor3 = Color3.fromRGB(246, 249, 254)
	ctxMenu.BorderSizePixel = 0
	ctxMenu.Visible = false
	ctxMenu.ZIndex = 60
	ctxMenu.Parent = root
	UIHelpers.addCorner(ctxMenu, 3)
	UIHelpers.addStroke(ctxMenu, Color3.fromRGB(132, 148, 168), 1)

	local ctxActions = {
		{ label = "🔄  Обновить рабочий стол", fn = function() self:refreshDesktopIcons() end },
		{ label = "📄  Создать текстовый документ", fn = function()
			local saved = self.fs:saveDocument("Новый документ " .. tostring(#self.fs.documents + 1) .. ".txt", "")
			self.callbacks.launchApp("notepad", saved.name)
		end },
		{ label = "🌐  Открыть Internet Explorer", fn = function() self.callbacks.launchApp("ie", "http://www.bing.com") end },
		{ label = "📊  Диспетчер задач", fn = function() self.callbacks.launchApp("taskmgr") end },
		{ label = "🎨  Персонализация (Темы Aero)", fn = function() self.callbacks.launchApp("personalize") end },
	}
	for idx, act in ipairs(ctxActions) do
		local cb = Instance.new("TextButton")
		cb.Size = UDim2.new(1, -8, 0, 28)
		cb.Position = UDim2.fromOffset(4, 4 + (idx - 1) * 29)
		cb.BackgroundColor3 = Color3.fromRGB(246, 249, 254)
		cb.BorderSizePixel = 0
		cb.Text = "  " .. act.label
		cb.TextXAlignment = Enum.TextXAlignment.Left
		cb.TextColor3 = Color3.fromRGB(22, 30, 44)
		cb.Font = Enum.Font.SourceSans
		cb.TextSize = 14
		cb.Parent = ctxMenu
		UIHelpers.addCorner(cb, 2)
		cb.MouseEnter:Connect(function()
			cb.BackgroundColor3 = Color3.fromRGB(204, 230, 255)
		end)
		cb.MouseLeave:Connect(function()
			cb.BackgroundColor3 = Color3.fromRGB(246, 249, 254)
		end)
		cb.Activated:Connect(function()
			SoundFX.playClick()
			ctxMenu.Visible = false
			act.fn()
		end)
	end

	desktopBgButton.Activated:Connect(function()
		self:setStartMenuOpen(false)
		self.calendarOpen = false
		if self.calendarPopup then
			self.calendarPopup.Visible = false
		end
		ctxMenu.Visible = false
		self._selectedShortcutId = nil
		self:refreshDesktopIcons()
	end)

	desktopBgButton.MouseButton2Click:Connect(function()
		SoundFX.playClick()
		self:setStartMenuOpen(false)
		ctxMenu.Position = UDim2.fromOffset(180, 140)
		ctxMenu.Visible = true
	end)

	-- 3. ДВУХКОЛОНОЧНОЕ МЕНЮ «ПУСК» WINDOWS 7 (точная структура Windows_7_SP1_screenshot.png!)
	local startMenu = Instance.new("Frame")
	startMenu.Name = "StartMenu"
	startMenu.Size = UDim2.fromOffset(396, 448)
	startMenu.Position = UDim2.new(0, 4, 1, -44)
	startMenu.AnchorPoint = Vector2.new(0, 1)
	startMenu.BackgroundColor3 = theme.taskbarColor
	startMenu.BackgroundTransparency = 0.10
	startMenu.BorderSizePixel = 0
	startMenu.Visible = false
	startMenu.ZIndex = 45
	startMenu.Parent = root
	UIHelpers.addCorner(startMenu, 7)
	UIHelpers.addStroke(startMenu, Color3.fromRGB(98, 152, 208), 1.5)

	-- Левая белая колонка программ + поиск
	local leftPane = Instance.new("Frame")
	leftPane.Size = UDim2.fromOffset(238, 432)
	leftPane.Position = UDim2.fromOffset(7, 8)
	leftPane.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	leftPane.BorderSizePixel = 0
	leftPane.Parent = startMenu
	UIHelpers.addCorner(leftPane, 4)
	UIHelpers.addStroke(leftPane, Color3.fromRGB(168, 186, 208), 1)

	local progScroll = Instance.new("ScrollingFrame")
	progScroll.Size = UDim2.new(1, -8, 1, -46)
	progScroll.Position = UDim2.fromOffset(4, 4)
	progScroll.BackgroundTransparency = 1
	progScroll.BorderSizePixel = 0
	progScroll.CanvasSize = UDim2.new(0, 0, 0, 400)
	progScroll.ScrollBarThickness = 6
	progScroll.Parent = leftPane

	local searchHolder = Instance.new("Frame")
	searchHolder.Size = UDim2.new(1, -14, 0, 28)
	searchHolder.Position = UDim2.new(0, 7, 1, -35)
	searchHolder.BackgroundColor3 = Color3.fromRGB(248, 251, 255)
	searchHolder.BorderSizePixel = 0
	searchHolder.Parent = leftPane
	UIHelpers.addCorner(searchHolder, 3)
	UIHelpers.addStroke(searchHolder, Color3.fromRGB(122, 156, 194), 1)

	local startSearch = Instance.new("TextBox")
	startSearch.Size = UDim2.new(1, -14, 1, 0)
	startSearch.Position = UDim2.fromOffset(8, 0)
	startSearch.BackgroundTransparency = 1
	startSearch.ClearTextOnFocus = false
	startSearch.Text = ""
	startSearch.PlaceholderText = "Найти программы и файлы 🔍"
	startSearch.TextXAlignment = Enum.TextXAlignment.Left
	startSearch.TextColor3 = Color3.fromRGB(22, 30, 44)
	startSearch.Font = Enum.Font.SourceSansItalic
	startSearch.TextSize = 14
	startSearch.Parent = searchHolder

	-- Правая тёмно-синяя колонка Aero с аватаркой пользователя сверху!
	local rightPane = Instance.new("Frame")
	rightPane.Size = UDim2.fromOffset(140, 432)
	rightPane.Position = UDim2.fromOffset(250, 8)
	rightPane.BackgroundTransparency = 1
	rightPane.Parent = startMenu

	local avatarBadge = Instance.new("Frame")
	avatarBadge.Size = UDim2.fromOffset(54, 54)
	avatarBadge.Position = UDim2.new(0.5, 0, 0, 22)
	avatarBadge.AnchorPoint = Vector2.new(0.5, 0.5)
	avatarBadge.BackgroundColor3 = Color3.fromRGB(245, 132, 26)
	avatarBadge.BorderSizePixel = 0
	avatarBadge.Parent = rightPane
	UIHelpers.addCorner(avatarBadge, 6)
	UIHelpers.addStroke(avatarBadge, Color3.fromRGB(226, 242, 255), 2)

	local avatarTxt = Instance.new("TextLabel")
	avatarTxt.Size = UDim2.fromScale(1, 1)
	avatarTxt.BackgroundTransparency = 1
	avatarTxt.Text = "✿"
	avatarTxt.TextColor3 = Color3.fromRGB(255, 255, 255)
	avatarTxt.Font = Enum.Font.GothamBold
	avatarTxt.TextSize = 26
	avatarTxt.Parent = avatarBadge

	local rightLinks = {
		{ label = nil, dynamicUser = true, app = "explorer", arg = "desktop" },
		{ label = "Документы", app = "explorer", arg = "documents" },
		{ label = "Загрузки", app = "explorer", arg = "downloads" },
		{ label = "Компьютер", app = "explorer", arg = "root" },
		{ label = "Персонализация", app = "personalize" },
		{ label = "Диспетчер задач", app = "taskmgr" },
		{ label = "Командная строка", app = "cmd" },
	}

	local userLinkBtn: TextButton? = nil
	for idx, rl in ipairs(rightLinks) do
		local rb = Instance.new("TextButton")
		rb.Size = UDim2.new(1, -8, 0, 28)
		rb.Position = UDim2.fromOffset(4, 58 + (idx - 1) * 31)
		rb.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		rb.BackgroundTransparency = 1
		rb.BorderSizePixel = 0
		rb.Text = "  " .. (rl.label or self.fs.username)
		rb.TextXAlignment = Enum.TextXAlignment.Left
		rb.TextColor3 = Color3.fromRGB(238, 246, 255)
		rb.Font = rl.dynamicUser and Enum.Font.SourceSansBold or Enum.Font.SourceSans
		rb.TextSize = 15
		rb.Parent = rightPane
		UIHelpers.addCorner(rb, 3)
		if rl.dynamicUser then
			userLinkBtn = rb
		end
		rb.MouseEnter:Connect(function()
			rb.BackgroundTransparency = 0.80
		end)
		rb.MouseLeave:Connect(function()
			rb.BackgroundTransparency = 1
		end)
		rb.Activated:Connect(function()
			SoundFX.playClick()
			self:setStartMenuOpen(false)
			self.callbacks.launchApp(rl.app, rl.arg)
		end)
	end

	-- Кнопки Завершение работы / Перезагрузка / Переустановка Windows 7!
	UIHelpers.createAeroButton(rightPane, "🔄 Перезагрузка", UDim2.new(1, -10, 0, 28), UDim2.new(0, 5, 1, -68), function()
		self:setStartMenuOpen(false)
		SoundFX.playShutdown()
		self.callbacks.onReboot()
	end).TextSize = 13

	UIHelpers.createAeroButton(rightPane, "💿 Переустановить ОС", UDim2.new(1, -10, 0, 28), UDim2.new(0, 5, 1, -34), function()
		self:setStartMenuOpen(false)
		SoundFX.playShutdown()
		self.callbacks.onReinstall()
	end).TextSize = 12

	-- 4. ПАНЕЛЬ ЗАДАЧ WINDOWS 7 AERO GLASS (Taskbar — 40 px внизу экрана)
	local taskbar = Instance.new("Frame")
	taskbar.Name = "Taskbar"
	taskbar.Size = UDim2.new(1, 0, 0, 40)
	taskbar.Position = UDim2.new(0, 0, 1, -40)
	taskbar.BackgroundColor3 = theme.taskbarColor
	taskbar.BackgroundTransparency = theme.taskbarTransparency
	taskbar.BorderSizePixel = 0
	taskbar.ZIndex = 50
	taskbar.Parent = root
	UIHelpers.addStroke(taskbar, Color3.fromRGB(118, 168, 224), 1, 0.35)

	-- Круглая светящаяся сфера «Пуск» Windows 7 (Start Orb)
	local startOrb = Instance.new("TextButton")
	startOrb.Name = "StartOrb"
	startOrb.Size = UDim2.fromOffset(42, 42)
	startOrb.Position = UDim2.fromOffset(4, -3)
	startOrb.BackgroundColor3 = Color3.fromRGB(22, 92, 178)
	startOrb.BorderSizePixel = 0
	startOrb.Text = ""
	startOrb.Parent = taskbar
	UIHelpers.addCorner(startOrb, 999)
	UIHelpers.addGradient(startOrb, Color3.fromRGB(98, 206, 255), Color3.fromRGB(12, 58, 128), 90)
	local orbStroke = UIHelpers.addStroke(startOrb, Color3.fromRGB(178, 236, 255), 1.8)
	UIHelpers.createWin7Flag(startOrb, UDim2.fromOffset(24, 22), UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5))

	startOrb.MouseEnter:Connect(function()
		orbStroke.Color = Color3.fromRGB(255, 255, 255)
	end)
	startOrb.MouseLeave:Connect(function()
		orbStroke.Color = Color3.fromRGB(178, 236, 255)
	end)
	startOrb.Activated:Connect(function()
		SoundFX.playClick()
		self:setStartMenuOpen(not self.startMenuOpen)
	end)

	-- Полоса закреплённых и открытых программ на панели задач
	local taskButtonsHolder = Instance.new("Frame")
	taskButtonsHolder.Size = UDim2.new(1, -225, 1, -4)
	taskButtonsHolder.Position = UDim2.fromOffset(54, 2)
	taskButtonsHolder.BackgroundTransparency = 1
	taskButtonsHolder.Parent = taskbar

	-- Системный трей (Звук, Сеть, Часы и дата, кнопка Aero Peek "Свернуть все окна")
	local tray = Instance.new("Frame")
	tray.Size = UDim2.fromOffset(168, 40)
	tray.Position = UDim2.new(1, -168, 0, 0)
	tray.BackgroundTransparency = 1
	tray.Parent = taskbar

	local soundBtn = Instance.new("TextButton")
	soundBtn.Size = UDim2.fromOffset(28, 28)
	soundBtn.Position = UDim2.fromOffset(6, 6)
	soundBtn.BackgroundTransparency = 1
	soundBtn.Text = "🔊"
	soundBtn.TextSize = 15
	soundBtn.Font = Enum.Font.GothamBold
	soundBtn.Parent = tray
	soundBtn.Activated:Connect(function()
		SoundFX.Muted = not SoundFX.Muted
		soundBtn.Text = SoundFX.Muted and "🔇" or "🔊"
	end)

	local netIcon = Instance.new("TextLabel")
	netIcon.Size = UDim2.fromOffset(24, 28)
	netIcon.Position = UDim2.fromOffset(34, 6)
	netIcon.BackgroundTransparency = 1
	netIcon.Text = "📶"
	netIcon.TextSize = 14
	netIcon.Font = Enum.Font.GothamBold
	netIcon.Parent = tray

	local clockBtn = Instance.new("TextButton")
	clockBtn.Size = UDim2.fromOffset(86, 36)
	clockBtn.Position = UDim2.fromOffset(60, 2)
	clockBtn.BackgroundTransparency = 1
	clockBtn.Text = os.date("%H:%M\n%d.%m.%Y")
	clockBtn.TextColor3 = Color3.fromRGB(242, 248, 255)
	clockBtn.Font = Enum.Font.SourceSans
	clockBtn.TextSize = 13
	clockBtn.Parent = tray

	-- Узкая стеклянная полоска Aero Peek справа ("Свернуть все окна")
	local showDesktopStrip = Instance.new("TextButton")
	showDesktopStrip.Size = UDim2.fromOffset(14, 40)
	showDesktopStrip.Position = UDim2.new(1, -14, 0, 0)
	showDesktopStrip.BackgroundColor3 = Color3.fromRGB(168, 214, 255)
	showDesktopStrip.BackgroundTransparency = 0.55
	showDesktopStrip.BorderSizePixel = 0
	showDesktopStrip.Text = ""
	showDesktopStrip.Parent = tray
	UIHelpers.addStroke(showDesktopStrip, Color3.fromRGB(205, 236, 255), 1, 0.3)
	showDesktopStrip.Activated:Connect(function()
		SoundFX.playClick()
		self.wm:minimizeAll()
	end)

	-- Всплывающий календарь и часы по клику в трее
	local calPopup = Instance.new("Frame")
	calPopup.Size = UDim2.fromOffset(216, 118)
	calPopup.Position = UDim2.new(1, -222, 1, -46)
	calPopup.AnchorPoint = Vector2.new(0, 1)
	calPopup.BackgroundColor3 = Color3.fromRGB(244, 249, 255)
	calPopup.BorderSizePixel = 0
	calPopup.Visible = false
	calPopup.ZIndex = 55
	calPopup.Parent = root
	UIHelpers.addCorner(calPopup, 6)
	UIHelpers.addStroke(calPopup, Color3.fromRGB(118, 152, 192), 1.5)

	local calText = Instance.new("TextLabel")
	calText.Size = UDim2.new(1, -20, 1, -16)
	calText.Position = UDim2.fromOffset(10, 8)
	calText.BackgroundTransparency = 1
	calText.TextWrapped = true
	calText.TextColor3 = Color3.fromRGB(24, 38, 62)
	calText.Font = Enum.Font.SourceSansSemibold
	calText.TextSize = 15
	calText.Text = "🕒 Время системы:\n" .. os.date("%H:%M:%S — %d.%m.%Y") .. "\nРекорд Subloxy: " .. tostring(self.fs.subloxyBestScore) .. "\nМонеты: " .. tostring(self.fs.subloxyTotalCoins) .. " 🪙"
	calText.Parent = calPopup
	self.calendarPopup = calPopup

	clockBtn.Activated:Connect(function()
		SoundFX.playClick()
		self.calendarOpen = not self.calendarOpen
		calPopup.Visible = self.calendarOpen
	end)

	-- 5. СЛОЙ СИНЕГО ЭКРАНА СМЕРТИ BSOD (пасхалка при удалении System32 или команде bsod)
	local bsod = Instance.new("Frame")
	bsod.Name = "BSODLayer"
	bsod.Size = UDim2.fromScale(1, 1)
	bsod.BackgroundColor3 = Color3.fromRGB(0, 0, 168)
	bsod.BorderSizePixel = 0
	bsod.Visible = false
	bsod.ZIndex = 180
	bsod.Parent = root

	local bsodTxt = Instance.new("TextLabel")
	bsodTxt.Size = UDim2.new(1, -80, 1, -80)
	bsodTxt.Position = UDim2.fromOffset(40, 40)
	bsodTxt.BackgroundTransparency = 1
	bsodTxt.TextWrapped = true
	bsodTxt.TextXAlignment = Enum.TextXAlignment.Left
	bsodTxt.TextYAlignment = Enum.TextYAlignment.Top
	bsodTxt.TextColor3 = Color3.fromRGB(255, 255, 255)
	bsodTxt.Font = Enum.Font.RobotoMono
	bsodTxt.TextSize = 16
	bsodTxt.Text = "A problem has been detected and Windows has been shut down to prevent damage\nto your simulated computer.\n\nCRITICAL_SYSTEM32_DELETED_IN_ROBLOX\n\nIf this is the first time you've seen this Stop error screen,\ndo not worry — Windows 7 Simulator will automatically reboot in 3 seconds!\n\nTechnical information:\n\n*** STOP: 0x000000F4 (0x00000003, 0x86B4D590, 0x86B4D704, 0x805FA160)\n\nCollecting data for crash dump ...\nInitializing disk for crash dump ...\nPhysical memory dump complete."
	bsodTxt.Parent = bsod

	-- Сохраняем ссылки
	self.wallpaperFrame = wp
	self.wallpaperGrad = wpGrad
	self.harmonyContainer = harmonyContainer
	self.glowCircle = glowCircle
	self.customPaintLayer = customPaintLayer
	self.wannaCryBanner = wannaCryBanner
	self.iconsGridHolder = iconsGridHolder
	self.startMenu = startMenu
	self.progScroll = progScroll
	self.startSearch = startSearch
	self.avatarBadge = avatarBadge
	self.avatarTxt = avatarTxt
	self.userLinkBtn = userLinkBtn
	self.taskbar = taskbar
	self.taskButtonsHolder = taskButtonsHolder
	self.bsod = bsod

	startSearch:GetPropertyChangedSignal("Text"):Connect(function()
		self:refreshStartMenuPrograms()
	end)

	self.wm:onChanged(function()
		self:refreshTaskbarButtons()
	end)

	self.fs:onChanged(function()
		self:refreshAll()
	end)

	-- Живое обновление часов каждую секунду
	task.spawn(function()
		while root.Parent do
			clockBtn.Text = os.date("%H:%M\n%d.%m.%Y")
			if self.calendarOpen then
				calText.Text = string.format(
					"🕒 Системные часы:\n%s\n⭐ Рекорд Subloxy: %d\n🪙 Монеты: %d",
					os.date("%H:%M:%S — %d.%m.%Y"),
					self.fs.subloxyBestScore,
					self.fs.subloxyTotalCoins
				)
			end
			task.wait(1)
		end
	end)

	self:refreshAll()
end

function DesktopShell:triggerBSOD()
	SoundFX.playError()
	self.bsod.Visible = true
	task.delay(3.5, function()
		if self.bsod and self.bsod.Parent then
			self.bsod.Visible = false
			self.callbacks.onReboot()
		end
	end)
end

function DesktopShell:setStartMenuOpen(open: boolean)
	self.startMenuOpen = open
	self.startMenu.Visible = open
	if open then
		self:refreshStartMenuPrograms()
	end
end

function DesktopShell:refreshWallpaperAndTheme()
	local theme = self.fs:getTheme()
	self.taskbar.BackgroundColor3 = theme.taskbarColor
	self.taskbar.BackgroundTransparency = theme.taskbarTransparency
	self.startMenu.BackgroundColor3 = theme.taskbarColor

	-- Аватарка и имя пользователя в меню Пуск
	for _, a in ipairs(Config.UserAvatars) do
		if a.id == self.fs.avatarId then
			self.avatarBadge.BackgroundColor3 = a.bg
			self.avatarTxt.Text = a.symbol
			break
		end
	end
	if self.userLinkBtn then
		self.userLinkBtn.Text = "  " .. self.fs.username
	end

	if self.fs.isEncryptedByWannaCry then
		self.wannaCryBanner.Visible = true
		self.customPaintLayer.Visible = false
		self.harmonyContainer.Visible = false
		return
	end

	self.wannaCryBanner.Visible = false

	if self.fs.customWallpaperStrokes then
		self.harmonyContainer.Visible = false
		self.customPaintLayer.Visible = true
		self.customPaintLayer.BackgroundColor3 = self.fs.customWallpaperBg or Color3.fromRGB(255, 255, 255)
		for _, ch in ipairs(self.customPaintLayer:GetChildren()) do
			ch:Destroy()
		end
		local abs = self.wallpaperFrame.AbsoluteSize
		local w = math.max(800, abs.X)
		local h = math.max(500, abs.Y)
		for _, st in ipairs(self.fs.customWallpaperStrokes) do
			local p0 = Vector2.new(st.x0 * w, st.y0 * h)
			local p1 = Vector2.new(st.x1 * w, st.y1 * h)
			local diff = p1 - p0
			local dist = diff.Magnitude
			local seg = Instance.new("Frame")
			seg.BorderSizePixel = 0
			seg.BackgroundColor3 = st.color
			seg.AnchorPoint = Vector2.new(0.5, 0.5)
			if dist < 1 then
				seg.Position = UDim2.fromOffset(p0.X, p0.Y)
				seg.Size = UDim2.fromOffset(st.thickness, st.thickness)
			else
				local mid = (p0 + p1) * 0.5
				seg.Position = UDim2.fromOffset(mid.X, mid.Y)
				seg.Size = UDim2.fromOffset(dist + st.thickness * 0.6, st.thickness)
				seg.Rotation = math.deg(math.atan2(diff.Y, diff.X))
			end
			UIHelpers.addCorner(seg, 999)
			seg.Parent = self.customPaintLayer
		end
	else
		self.customPaintLayer.Visible = false
		self.harmonyContainer.Visible = true
		self.wallpaperGrad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, theme.wallpaperTop),
			ColorSequenceKeypoint.new(0.5, theme.wallpaperMid),
			ColorSequenceKeypoint.new(1, theme.wallpaperBottom),
		})
		self.glowCircle.BackgroundColor3 = theme.glowColor
	end
end

function DesktopShell:refreshDesktopIcons()
	for _, ch in ipairs(self.iconsGridHolder:GetChildren()) do
		ch:Destroy()
	end

	local cellW = 92
	local cellH = 84
	local maxRows = 5

	for idx, sc in ipairs(self.fs.desktopShortcuts) do
		local col = math.floor((idx - 1) / maxRows)
		local row = (idx - 1) % maxRows
		local isSelected = (self._selectedShortcutId == sc.id)

		local tile = Instance.new("TextButton")
		tile.Name = "Shortcut_" .. sc.id
		tile.Size = UDim2.fromOffset(86, 78)
		tile.Position = UDim2.fromOffset(col * cellW, row * cellH)
		tile.BackgroundColor3 = Color3.fromRGB(142, 204, 255)
		tile.BackgroundTransparency = isSelected and 0.58 or 1
		tile.BorderSizePixel = 0
		tile.AutoButtonColor = false
		tile.Text = ""
		tile.Parent = self.iconsGridHolder
		UIHelpers.addCorner(tile, 4)
		if isSelected then
			UIHelpers.addStroke(tile, Color3.fromRGB(185, 228, 255), 1, 0.25)
		end

		UIHelpers.createAppIcon(
			tile,
			sc.encryptedSuffix and "wannacry" or sc.iconType,
			UDim2.fromOffset(38, 38),
			UDim2.new(0.5, 0, 0, 22),
			Vector2.new(0.5, 0.5)
		)

		local titleText = sc.title .. (sc.encryptedSuffix and ".WNCRY" or "")
		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -4, 0, 32)
		lbl.Position = UDim2.fromOffset(2, 43)
		lbl.BackgroundTransparency = 1
		lbl.TextWrapped = true
		lbl.Text = titleText
		lbl.TextYAlignment = Enum.TextYAlignment.Top
		lbl.TextColor3 = sc.encryptedSuffix and Color3.fromRGB(255, 168, 168) or Color3.fromRGB(255, 255, 255)
		lbl.TextStrokeColor3 = Color3.fromRGB(8, 16, 28)
		lbl.TextStrokeTransparency = 0.2
		lbl.Font = Enum.Font.SourceSans
		lbl.TextSize = 13
		lbl.Parent = tile

		local lastClickAt = 0
		tile.Activated:Connect(function()
			local now = os.clock()
			self:setStartMenuOpen(false)
			if isSelected or (now - lastClickAt) < 0.55 then
				SoundFX.playNavigate()
				self._selectedShortcutId = nil
				if sc.encryptedSuffix and self.fs.isEncryptedByWannaCry then
					self.callbacks.launchApp("wannacry")
				else
					self.callbacks.launchApp(sc.appId, sc.arg)
				end
			else
				SoundFX.playClick()
				lastClickAt = now
				self._selectedShortcutId = sc.id
				self:refreshDesktopIcons()
			end
		end)
	end
end

function DesktopShell:refreshStartMenuPrograms()
	for _, ch in ipairs(self.progScroll:GetChildren()) do
		ch:Destroy()
	end

	local query = string.lower(string.gsub(self.startSearch.Text or "", "^%s*(.-)%s*$", "%1"))

	local allProgs = {
		{ title = "Internet Explorer", sub = "Браузер и скачивание игр", app = "ie", icon = "ie", arg = "http://www.bing.com" },
		{ title = "Paint", sub = "Рисование и обои ПК", app = "paint", icon = "paint" },
		{ title = "Калькулятор", sub = "Стандартный калькулятор Win7", app = "calculator", icon = "calculator" },
		{ title = "Блокнот", sub = "Редактор текстовых заметок", app = "notepad", icon = "notepad", arg = "readme_2012.txt" },
		{ title = "Компьютер / Загрузки", sub = "Проводник и диски C:/D:/E:", app = "explorer", icon = "computer", arg = "root" },
		{ title = "Командная строка", sub = "Консоль cmd.exe", app = "cmd", icon = "cmd" },
		{ title = "Диспетчер задач", sub = "Мониторинг и снятие задач", app = "taskmgr", icon = "computer" },
		{ title = "Персонализация Aero", sub = "Смена тем и фонов", app = "personalize", icon = "paint" },
	}

	if self.fs.installedApps.subloxy_serf then
		table.insert(allProgs, 2, { title = "Subloxy Serf", sub = "Установленная 3D-игра!", app = "subloxy_serf", icon = "subloxy" })
	end
	if self.fs.installedApps.roblox_2012 then
		table.insert(allProgs, 3, { title = "ROBLOX Player (2012)", sub = "3D Classic Obby", app = "roblox_2012", icon = "roblox" })
	end
	if self.fs.installedApps.kasperblox then
		table.insert(allProgs, 4, { title = "KasperBlox Антивирус", sub = "Защита и лечение ПК", app = "kasperblox", icon = "shield" })
	end

	local y = 2
	for _, p in ipairs(allProgs) do
		if query == "" or string.find(string.lower(p.title), query, 1, true) or string.find(string.lower(p.sub), query, 1, true) then
			local row = Instance.new("TextButton")
			row.Size = UDim2.new(1, -6, 0, 38)
			row.Position = UDim2.fromOffset(3, y)
			row.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			row.BorderSizePixel = 0
			row.AutoButtonColor = false
			row.Text = ""
			row.Parent = self.progScroll
			UIHelpers.addCorner(row, 3)

			UIHelpers.createAppIcon(row, p.icon, UDim2.fromOffset(26, 26), UDim2.fromOffset(18, 19), Vector2.new(0.5, 0.5))

			local t = Instance.new("TextLabel")
			t.Size = UDim2.new(1, -42, 0, 20)
			t.Position = UDim2.fromOffset(38, 2)
			t.BackgroundTransparency = 1
			t.Text = p.title
			t.TextXAlignment = Enum.TextXAlignment.Left
			t.TextColor3 = Color3.fromRGB(20, 28, 42)
			t.Font = Enum.Font.SourceSansSemibold
			t.TextSize = 15
			t.Parent = row

			local s = Instance.new("TextLabel")
			s.Size = UDim2.new(1, -42, 0, 16)
			s.Position = UDim2.fromOffset(38, 20)
			s.BackgroundTransparency = 1
			s.Text = p.sub
			s.TextXAlignment = Enum.TextXAlignment.Left
			s.TextColor3 = Color3.fromRGB(108, 120, 138)
			s.Font = Enum.Font.SourceSans
			s.TextSize = 12
			s.Parent = row

			row.MouseEnter:Connect(function()
				row.BackgroundColor3 = Color3.fromRGB(218, 238, 255)
			end)
			row.MouseLeave:Connect(function()
				row.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			end)
			row.Activated:Connect(function()
				SoundFX.playNavigate()
				self:setStartMenuOpen(false)
				self.callbacks.launchApp(p.app, p.arg)
			end)
			y += 40
		end
	end

	self.progScroll.CanvasSize = UDim2.new(0, 0, 0, math.max(360, y + 8))
end

function DesktopShell:refreshTaskbarButtons()
	for _, ch in ipairs(self.taskButtonsHolder:GetChildren()) do
		ch:Destroy()
	end

	-- Закреплённые программы панели задач Windows 7 (IE, Проводник, Paint, Калькулятор)
	local pinned = {
		{ appId = "ie", icon = "ie", title = "Internet Explorer", arg = "http://www.bing.com" },
		{ appId = "explorer", icon = "folder", title = "Проводник", arg = "root" },
		{ appId = "paint", icon = "paint", title = "Paint" },
		{ appId = "calculator", icon = "calculator", title = "Калькулятор" },
	}

	local xCursor = 0
	local shownWinIds = {}

	for _, pin in ipairs(pinned) do
		local openWin = self.wm:getWindowByApp(pin.appId)
		if openWin then
			shownWinIds[openWin.id] = true
		end
		local isActive = openWin and (self.wm.activeWindowId == openWin.id) and not openWin.minimized

		local btn = Instance.new("TextButton")
		btn.Size = UDim2.fromOffset(openWin and 138 or 44, 34)
		btn.Position = UDim2.fromOffset(xCursor, 1)
		btn.BackgroundColor3 = isActive and Color3.fromRGB(142, 198, 252) or Color3.fromRGB(82, 126, 178)
		btn.BackgroundTransparency = openWin and (isActive and 0.28 or 0.52) or 0.85
		btn.BorderSizePixel = 0
		btn.Text = ""
		btn.Parent = self.taskButtonsHolder
		UIHelpers.addCorner(btn, 4)
		if openWin then
			UIHelpers.addStroke(btn, Color3.fromRGB(196, 228, 255), 1, 0.35)
		end

		UIHelpers.createAppIcon(
			btn,
			pin.icon,
			UDim2.fromOffset(24, 24),
			openWin and UDim2.fromOffset(18, 17) or UDim2.fromScale(0.5, 0.5),
			Vector2.new(0.5, 0.5)
		)

		if openWin then
			local tl = Instance.new("TextLabel")
			tl.Size = UDim2.new(1, -38, 1, 0)
			tl.Position = UDim2.fromOffset(34, 0)
			tl.BackgroundTransparency = 1
			tl.Text = openWin.title
			tl.TextXAlignment = Enum.TextXAlignment.Left
			tl.TextColor3 = Color3.fromRGB(245, 250, 255)
			tl.Font = Enum.Font.SourceSans
			tl.TextSize = 14
			tl.TextTruncate = Enum.TextTruncate.AtEnd
			tl.Parent = btn
		end

		btn.Activated:Connect(function()
			SoundFX.playClick()
			self:setStartMenuOpen(false)
			if openWin then
				if self.wm.activeWindowId == openWin.id and not openWin.minimized then
					self.wm:minimizeWindow(openWin.id)
				else
					self.wm:focusWindow(openWin.id)
				end
			else
				self.callbacks.launchApp(pin.appId, pin.arg)
			end
		end)

		xCursor += (openWin and 142 or 48)
	end

	-- Остальные открытые окна (Subloxy Serf, ROBLOX 2012, WannaCry, Блокнот, cmd и др.)
	for _, w in ipairs(self.wm:getOpenWindows()) do
		if not shownWinIds[w.id] and xCursor < 820 then
			local isActive = (self.wm.activeWindowId == w.id) and not w.minimized
			local btn = Instance.new("TextButton")
			btn.Size = UDim2.fromOffset(136, 34)
			btn.Position = UDim2.fromOffset(xCursor, 1)
			btn.BackgroundColor3 = (w.appId == "wannacry") and Color3.fromRGB(186, 36, 42)
				or (isActive and Color3.fromRGB(142, 198, 252) or Color3.fromRGB(82, 126, 178))
			btn.BackgroundTransparency = isActive and 0.22 or 0.48
			btn.BorderSizePixel = 0
			btn.Text = ""
			btn.Parent = self.taskButtonsHolder
			UIHelpers.addCorner(btn, 4)
			UIHelpers.addStroke(btn, Color3.fromRGB(196, 228, 255), 1, 0.35)

			UIHelpers.createAppIcon(btn, w.iconType, UDim2.fromOffset(22, 22), UDim2.fromOffset(16, 17), Vector2.new(0.5, 0.5))

			local tl = Instance.new("TextLabel")
			tl.Size = UDim2.new(1, -34, 1, 0)
			tl.Position = UDim2.fromOffset(32, 0)
			tl.BackgroundTransparency = 1
			tl.Text = w.title
			tl.TextXAlignment = Enum.TextXAlignment.Left
			tl.TextColor3 = Color3.fromRGB(245, 250, 255)
			tl.Font = Enum.Font.SourceSans
			tl.TextSize = 13
			tl.TextTruncate = Enum.TextTruncate.AtEnd
			tl.Parent = btn

			btn.Activated:Connect(function()
				SoundFX.playClick()
				self:setStartMenuOpen(false)
				if self.wm.activeWindowId == w.id and not w.minimized then
					self.wm:minimizeWindow(w.id)
				else
					self.wm:focusWindow(w.id)
				end
			end)
			xCursor += 140
		end
	end
end

function DesktopShell:refreshAll()
	self:refreshWallpaperAndTheme()
	self:refreshDesktopIcons()
	self:refreshTaskbarButtons()
	if self.startMenuOpen then
		self:refreshStartMenuPrograms()
	end
end

return DesktopShell
