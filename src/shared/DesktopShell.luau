--!nonstrict
-- Оболочка рабочего стола Windows 7 Aero (explorer.exe + dwm.exe + sidebar.exe)
-- Включает выделение рамкой, перетаскивание ярлыков, закрепление и превью окон на панели задач,
-- меню «Пуск» с недавними программами и поиском, гаджеты, записки Sticky Notes, заставки и BSOD

local UserInputService = game:GetService("UserInputService")
local UIHelpers = require(script.Parent.UIHelpers)
local SoundFX = require(script.Parent.SoundFX)

export type ShellCallbacks = {
	launchApp: (appId: string, arg: any?) -> (),
	onReboot: () -> (),
	onReinstall: () -> (),
	onLockOrSwitchUser: ((isLock: boolean?) -> ())?,
}

local APP_CATALOG = {
	{ title = "Internet Explorer", appId = "ie", iconType = "ie", keywords = "интернет браузер сайт ie" },
	{ title = "Проводник (Компьютер)", appId = "explorer", iconType = "computer", arg = "computer", keywords = "проводник файлы диск компьютер" },
	{ title = "Панель управления", appId = "control", iconType = "control", keywords = "настройки обновление драйверы дефрагментация темы" },
	{ title = "Игры Windows 7 (Сапёр, Косынка, Пинбол)", appId = "classic_games", iconType = "solitaire", keywords = "сапер косынка паук пинбол шашки сборка пк" },
	{ title = "Почта, ICQ, Skype, Плеер и Сеть", appId = "social_net", iconType = "mail", keywords = "почта мессенджер аська скайп радио торрент сеть" },
	{ title = "Мастерская ПК и Карьера", appId = "career", iconType = "career", keywords = "заказы деньги сюжет достижения магазин" },
	{ title = "Студия модов и редактор сайтов", appId = "mod_studio", iconType = "mod_studio", keywords = "моды конструктор свои программы сайты" },
	{ title = "Калькулятор", appId = "calculator", iconType = "calculator", keywords = "калькулятор инженерный" },
	{ title = "Paint", appId = "paint", iconType = "paint", keywords = "рисование обои bmp png" },
	{ title = "Блокнот и Тренажёр печати", appId = "notepad", iconType = "notepad", keywords = "текст кодировка блокнот печать" },
	{ title = "WordPad", appId = "wordpad", iconType = "wordpad", keywords = "редактор документ форматирование" },
	{ title = "Ножницы и Фотоальбом", appId = "snip", iconType = "snip", keywords = "скриншот ножницы галерея фото" },
	{ title = "Записки (Sticky Notes)", appId = "sticky_toggle", iconType = "sticky", keywords = "стикеры заметки рабочий стол" },
	{ title = "Командная строка (cmd.exe)", appId = "cmd", iconType = "cmd", keywords = "консоль терминал команды" },
	{ title = "Редактор реестра (regedit)", appId = "regedit", iconType = "regedit", keywords = "реестр hklm hkcu" },
	{ title = "Диспетчер задач", appId = "taskmgr", iconType = "taskmgr", keywords = "процессы нагрузка температура вирус" },
	{ title = "Антивирус KasperBlox", appId = "kasperblox", iconType = "shield", keywords = "антивирус карантин проверка" },
	{ title = "Subloxy Serf", appId = "subloxy_serf", iconType = "subloxy", requiresInstall = true, keywords = "раннер поезда" },
	{ title = "ROBLOX Player 2012", appId = "roblox_2012", iconType = "roblox", requiresInstall = true, keywords = "роблокс обби" },
}

local DesktopShell = {}
DesktopShell.__index = DesktopShell

function DesktopShell.new(desktopContainer: Frame, wm: any, fs: any, callbacks: ShellCallbacks)
	local self = setmetatable({}, DesktopShell)
	self.container = desktopContainer
	self.wm = wm
	self.fs = fs
	self.callbacks = callbacks
	self.startMenuOpen = false
	self.calendarOpen = false
	self.volumeOpen = false
	self.powerSubmenuOpen = false
	self.allProgramsOpen = false
	self.selectedShortcutIds = {}
	self._lastActivityAt = os.clock()
	self._screensaverActive = false

	self:_build()
	return self
end

function DesktopShell:_findAppMeta(appId: string)
	for _, item in ipairs(APP_CATALOG) do
		if item.appId == appId then
			return item
		end
	end
	for _, custom in ipairs(self.fs.customApps) do
		if "custom_" .. custom.id == appId then
			return { title = custom.title, appId = appId, iconType = "mod_studio" }
		end
	end
	return { title = appId, appId = appId, iconType = "computer" }
end

function DesktopShell:showBalloon(titleText: string, bodyText: string)
	if not self.balloonFrame then
		return
	end
	self.balloonTitle.Text = titleText
	self.balloonBody.Text = bodyText
	self.balloonFrame.Visible = true
	local token = os.clock()
	self._balloonToken = token
	task.delay(4.8, function()
		if self._balloonToken == token and self.balloonFrame and self.balloonFrame.Parent then
			self.balloonFrame.Visible = false
		end
	end)
end

function DesktopShell:_build()
	local root = self.container

	-- Масштабирование DPI (#85)
	local dpiScaleObj = Instance.new("UIScale")
	dpiScaleObj.Name = "DesktopDPIScale"
	dpiScaleObj.Scale = self.fs.dpiScale or 1.0
	dpiScaleObj.Parent = root
	self.dpiScaleObj = dpiScaleObj

	-- 1. Обои рабочего стола Windows 7 Harmony
	local wp = Instance.new("Frame")
	wp.Name = "Wallpaper"
	wp.Size = UDim2.new(1, 0, 1, -40)
	wp.Position = UDim2.fromOffset(0, 0)
	wp.BackgroundColor3 = Color3.fromRGB(16, 112, 202)
	wp.BorderSizePixel = 0
	wp.ClipsDescendants = true
	wp.Active = true
	wp.ZIndex = 1
	wp.Parent = root
	self.wallpaper = wp

	local wpGrad = UIHelpers.addGradient(
		wp,
		Color3.fromRGB(9, 74, 158),
		Color3.fromRGB(6, 56, 128),
		135,
		Color3.fromRGB(28, 144, 228)
	)
	self.wallpaperGrad = wpGrad

	local sunGlow = Instance.new("Frame")
	sunGlow.Name = "HarmonyGlow"
	sunGlow.Size = UDim2.fromOffset(520, 520)
	sunGlow.Position = UDim2.fromScale(0.54, 0.48)
	sunGlow.AnchorPoint = Vector2.new(0.5, 0.5)
	sunGlow.BackgroundColor3 = Color3.fromRGB(132, 232, 255)
	sunGlow.BackgroundTransparency = 0.76
	sunGlow.BorderSizePixel = 0
	sunGlow.Parent = wp
	UIHelpers.addCorner(sunGlow, 999)
	self.harmonyGlow = sunGlow

	for i = 1, 5 do
		local ribbon = Instance.new("Frame")
		ribbon.Size = UDim2.fromOffset(560, 44)
		ribbon.Position = UDim2.fromScale(0.54, 0.48)
		ribbon.AnchorPoint = Vector2.new(0.5, 0.5)
		ribbon.Rotation = -38 + i * 19
		ribbon.BackgroundColor3 = Color3.fromRGB(184, 244, 255)
		ribbon.BackgroundTransparency = 0.87
		ribbon.BorderSizePixel = 0
		ribbon.Parent = wp
		UIHelpers.addCorner(ribbon, 99)
	end

	self.harmonyFlag = UIHelpers.createWin7Flag(wp, UDim2.fromOffset(146, 134), UDim2.fromScale(0.54, 0.48), Vector2.new(0.5, 0.5))

	-- Пользовательский рисунок из Paint в роли обоев
	local customCanvas = Instance.new("Frame")
	customCanvas.Name = "CustomPaintWallpaper"
	customCanvas.Size = UDim2.fromScale(1, 1)
	customCanvas.BackgroundTransparency = 1
	customCanvas.Visible = false
	customCanvas.ZIndex = 2
	customCanvas.Parent = wp
	self.customWallpaperLayer = customCanvas

	-- Оверлей обоев шифровальщика Wana Decrypt0r 2.0
	local wcWall = Instance.new("Frame")
	wcWall.Name = "WannaCryWallpaper"
	wcWall.Size = UDim2.fromScale(1, 1)
	wcWall.BackgroundColor3 = Color3.fromRGB(18, 6, 8)
	wcWall.BorderSizePixel = 0
	wcWall.Visible = false
	wcWall.ZIndex = 3
	wcWall.Parent = wp

	local wcText = Instance.new("TextLabel")
	wcText.Size = UDim2.fromScale(0.84, 0.55)
	wcText.Position = UDim2.fromScale(0.5, 0.48)
	wcText.AnchorPoint = Vector2.new(0.5, 0.5)
	wcText.BackgroundTransparency = 1
	wcText.TextWrapped = true
	wcText.Text = "Ooops, your important files are encrypted.\n\nЕсли вы видите этот текст — сработала учебная игровая симуляция Wana Decrypt0r 2.0.\nОткройте окно дешифратора, Антивирус KasperBlox или введите sfc /scannow в cmd.exe."
	wcText.TextColor3 = Color3.fromRGB(238, 56, 56)
	wcText.Font = Enum.Font.GothamBold
	wcText.TextSize = 21
	wcText.ZIndex = 4
	wcText.Parent = wcWall
	self.wannaCryWall = wcWall

	-- Эффект старого ЭЛТ/низкого разрешения («мыло» 800x600 — #81)
	local retroOverlay = Instance.new("Frame")
	retroOverlay.Name = "RetroCRTScanlines"
	retroOverlay.Size = UDim2.fromScale(1, 1)
	retroOverlay.BackgroundColor3 = Color3.fromRGB(255, 250, 232)
	retroOverlay.BackgroundTransparency = 0.91
	retroOverlay.BorderSizePixel = 0
	retroOverlay.Visible = false
	retroOverlay.Active = false
	retroOverlay.ZIndex = 180
	retroOverlay.Parent = root
	self.retroOverlay = retroOverlay

	-- Полоса Экранного диктора (#87)
	local narratorBar = Instance.new("TextLabel")
	narratorBar.Size = UDim2.fromOffset(440, 24)
	narratorBar.Position = UDim2.new(0.5, -220, 0, 32)
	narratorBar.BackgroundColor3 = Color3.fromRGB(20, 34, 54)
	narratorBar.BackgroundTransparency = 0.16
	narratorBar.BorderSizePixel = 0
	narratorBar.Text = "Экранный диктор Windows: озвучивание фокуса активно"
	narratorBar.TextColor3 = Color3.fromRGB(236, 246, 255)
	narratorBar.Font = Enum.Font.SourceSansSemibold
	narratorBar.TextSize = 14
	narratorBar.Visible = false
	narratorBar.ZIndex = 175
	narratorBar.Parent = root
	UIHelpers.addCorner(narratorBar, 4)
	UIHelpers.addStroke(narratorBar, Color3.fromRGB(132, 188, 242), 1)
	self.narratorBar = narratorBar

	-- Сезонный декор (#74: Новый год / 1 Сентября)
	local seasonBadge = Instance.new("TextLabel")
	seasonBadge.Size = UDim2.fromOffset(250, 22)
	seasonBadge.Position = UDim2.new(1, -264, 0, 8)
	seasonBadge.BackgroundColor3 = Color3.fromRGB(20, 44, 78)
	seasonBadge.BackgroundTransparency = 0.25
	seasonBadge.BorderSizePixel = 0
	seasonBadge.Text = ""
	seasonBadge.TextColor3 = Color3.fromRGB(240, 248, 255)
	seasonBadge.Font = Enum.Font.SourceSansSemibold
	seasonBadge.TextSize = 13
	seasonBadge.Visible = false
	seasonBadge.ZIndex = 8
	seasonBadge.Parent = wp
	UIHelpers.addCorner(seasonBadge, 4)
	self.seasonBadge = seasonBadge

	-- 2. Слой ярлыков рабочего стола + рамка выделения Marquee (#1)
	local iconsArea = Instance.new("Frame")
	iconsArea.Name = "DesktopIcons"
	iconsArea.Size = UDim2.new(1, -24, 1, -56)
	iconsArea.Position = UDim2.fromOffset(12, 10)
	iconsArea.BackgroundTransparency = 1
	iconsArea.ZIndex = 6
	iconsArea.Parent = root
	self.iconsArea = iconsArea

	local marqueeBox = Instance.new("Frame")
	marqueeBox.Name = "SelectionMarquee"
	marqueeBox.BackgroundColor3 = Color3.fromRGB(51, 153, 255)
	marqueeBox.BackgroundTransparency = 0.72
	marqueeBox.BorderSizePixel = 0
	marqueeBox.Visible = false
	marqueeBox.ZIndex = 14
	marqueeBox.Parent = wp
	UIHelpers.addStroke(marqueeBox, Color3.fromRGB(51, 153, 255), 1)
	self.marqueeBox = marqueeBox

	-- 3. Гаджеты рабочего стола Windows Sidebar справа (#7, #79)
	local gadgetsLayer = Instance.new("Frame")
	gadgetsLayer.Name = "SidebarGadgets"
	gadgetsLayer.Size = UDim2.fromOffset(172, 460)
	gadgetsLayer.Position = UDim2.new(1, -184, 0, 38)
	gadgetsLayer.BackgroundTransparency = 1
	gadgetsLayer.ZIndex = 9
	gadgetsLayer.Parent = root
	self.gadgetsLayer = gadgetsLayer
	self:_buildGadgets()

	-- 4. Записки на рабочем столе Sticky Notes (#25)
	local stickyLayer = Instance.new("Frame")
	stickyLayer.Name = "StickyNotesLayer"
	stickyLayer.Size = UDim2.new(1, 0, 1, -40)
	stickyLayer.BackgroundTransparency = 1
	stickyLayer.ZIndex = 11
	stickyLayer.Parent = root
	self.stickyLayer = stickyLayer
	self:refreshStickyNotes()

	-- 5. Контекстное меню рабочего стола (ПКМ)
	local ctxMenu = Instance.new("Frame")
	ctxMenu.Name = "DesktopContextMenu"
	ctxMenu.Size = UDim2.fromOffset(224, 212)
	ctxMenu.BackgroundColor3 = Color3.fromRGB(246, 248, 252)
	ctxMenu.BorderSizePixel = 0
	ctxMenu.Visible = false
	ctxMenu.ZIndex = 140
	ctxMenu.Parent = root
	UIHelpers.addCorner(ctxMenu, 3)
	UIHelpers.addStroke(ctxMenu, Color3.fromRGB(122, 136, 154), 1)
	UIHelpers.addDropShadow(ctxMenu, -1)
	self.contextMenu = ctxMenu

	local ctxItems = {
		{ label = "Обновить рабочий стол", fn = function() self:refreshAll() end },
		{ label = "Упорядочить значки по сетке", fn = function()
			for idx, sc in ipairs(self.fs.desktopShortcuts) do
				sc.gridCol = math.floor((idx - 1) / 6)
				sc.gridRow = (idx - 1) % 6
			end
			self:refreshDesktopIcons()
		end },
		{ label = "Создать текстовый документ", fn = function()
			local n = "Документ_" .. tostring(#self.fs.documents + 1) .. ".txt"
			self.fs:saveDocument(n, "")
			self.callbacks.launchApp("notepad", n)
		end },
		{ label = "Показать / скрыть Записки", fn = function()
			self:toggleStickyNotes()
		end },
		{ label = "Гаджеты рабочего стола", fn = function()
			self.fs.gadgetsVisible = not self.fs.gadgetsVisible
			self.gadgetsLayer.Visible = self.fs.gadgetsVisible
		end },
		{ label = "Разрешение экрана и чёткость", fn = function()
			self.callbacks.launchApp("control", "display")
		end },
		{ label = "Персонализация Aero", fn = function()
			self.callbacks.launchApp("control", "personalize")
		end },
	}
	for idx, item in ipairs(ctxItems) do
		local b = Instance.new("TextButton")
		b.Size = UDim2.new(1, -8, 0, 28)
		b.Position = UDim2.fromOffset(4, 4 + (idx - 1) * 29)
		b.BackgroundColor3 = Color3.fromRGB(246, 248, 252)
		b.BorderSizePixel = 0
		b.Text = "   " .. item.label
		b.TextXAlignment = Enum.TextXAlignment.Left
		b.TextColor3 = Color3.fromRGB(22, 28, 38)
		b.Font = Enum.Font.SourceSans
		b.TextSize = 15
		b.ZIndex = 141
		b.Parent = ctxMenu
		b.MouseEnter:Connect(function()
			b.BackgroundColor3 = Color3.fromRGB(214, 234, 252)
		end)
		b.MouseLeave:Connect(function()
			b.BackgroundColor3 = Color3.fromRGB(246, 248, 252)
		end)
		b.Activated:Connect(function()
			SoundFX.playClick()
			ctxMenu.Visible = false
			item.fn()
		end)
	end

	-- Выделение рамкой Marquee и клик по пустому рабочему столу
	local marqueeActive = false
	local marqueeStart = Vector2.zero

	wp.InputBegan:Connect(function(input)
		self._lastActivityAt = os.clock()
		if input.UserInputType == Enum.UserInputType.MouseButton2 then
			ctxMenu.Position = UDim2.fromOffset(
				math.clamp(input.Position.X, 12, 920),
				math.clamp(input.Position.Y, 12, 430)
			)
			ctxMenu.Visible = true
		elseif input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			self:closePopups()
			self.selectedShortcutIds = {}
			self:refreshDesktopIcons()
			marqueeActive = true
			marqueeStart = Vector2.new(input.Position.X - wp.AbsolutePosition.X, input.Position.Y - wp.AbsolutePosition.Y)
			marqueeBox.Position = UDim2.fromOffset(marqueeStart.X, marqueeStart.Y)
			marqueeBox.Size = UDim2.fromOffset(0, 0)
			marqueeBox.Visible = true
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			self._lastActivityAt = os.clock()
			if self._screensaverActive then
				self:_stopScreensaver()
			end
			if marqueeActive then
				local cur = Vector2.new(input.Position.X - wp.AbsolutePosition.X, input.Position.Y - wp.AbsolutePosition.Y)
				local minX = math.min(marqueeStart.X, cur.X)
				local minY = math.min(marqueeStart.Y, cur.Y)
				local w = math.abs(cur.X - marqueeStart.X)
				local h = math.abs(cur.Y - marqueeStart.Y)
				marqueeBox.Position = UDim2.fromOffset(minX, minY)
				marqueeBox.Size = UDim2.fromOffset(w, h)

				-- Выделяем все ярлыки, попавшие в прямоугольник рамки
				if w > 6 and h > 6 then
					self.selectedShortcutIds = {}
					for _, sc in ipairs(self.fs.desktopShortcuts) do
						local cx = 12 + (sc.gridCol or 0) * 92 + 42
						local cy = 10 + (sc.gridRow or 0) * 88 + 40
						if cx >= minX and cx <= minX + w and cy >= minY and cy <= minY + h then
							self.selectedShortcutIds[sc.id] = true
						end
					end
				end
			end
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			if marqueeActive then
				marqueeActive = false
				marqueeBox.Visible = false
				self:refreshDesktopIcons()
			end
		end
	end)

	-- 6. Стеклянная панель задач Windows 7 Aero (#2, #78)
	local taskbar = Instance.new("Frame")
	taskbar.Name = "Taskbar"
	taskbar.Size = UDim2.new(1, 0, 0, 40)
	taskbar.Position = UDim2.new(0, 0, 1, -40)
	taskbar.BackgroundColor3 = Color3.fromRGB(16, 42, 76)
	taskbar.BackgroundTransparency = 0.20
	taskbar.BorderSizePixel = 0
	taskbar.ZIndex = 90
	taskbar.Parent = root
	UIHelpers.addStroke(taskbar, Color3.fromRGB(132, 186, 236), 1, 0.42)
	UIHelpers.addAeroGlassStreaks(taskbar)
	self.taskbar = taskbar

	-- Круглая сфера «Пуск» (Start Orb)
	local startOrb = Instance.new("TextButton")
	startOrb.Name = "StartOrb"
	startOrb.Size = UDim2.fromOffset(42, 42)
	startOrb.Position = UDim2.fromOffset(5, -2)
	startOrb.BackgroundColor3 = Color3.fromRGB(22, 88, 168)
	startOrb.BorderSizePixel = 0
	startOrb.Text = ""
	startOrb.AutoButtonColor = false
	startOrb.ZIndex = 96
	startOrb.Parent = taskbar
	UIHelpers.addCorner(startOrb, 999)
	local orbStroke = UIHelpers.addStroke(startOrb, Color3.fromRGB(144, 224, 255), 1.6)
	UIHelpers.addGradient(startOrb, Color3.fromRGB(98, 204, 255), Color3.fromRGB(10, 48, 108), 90)
	UIHelpers.createWin7Flag(startOrb, UDim2.fromOffset(24, 22), UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5)).ZIndex = 97

	startOrb.MouseEnter:Connect(function()
		orbStroke.Color = Color3.fromRGB(228, 250, 255)
	end)
	startOrb.MouseLeave:Connect(function()
		orbStroke.Color = Color3.fromRGB(144, 224, 255)
	end)
	startOrb.Activated:Connect(function()
		SoundFX.playClick()
		self.startMenuOpen = not self.startMenuOpen
		self.startMenu.Visible = self.startMenuOpen
		self.calendarPopup.Visible = false
		self.volumePopup.Visible = false
		ctxMenu.Visible = false
		if self.startMenuOpen then
			self:refreshRecentStartMenu()
		end
	end)

	-- Кнопка Aero Flip 3D рядом с «Пуск» (#6)
	local flipBtn = Instance.new("TextButton")
	flipBtn.Name = "AeroFlip3DBtn"
	flipBtn.Size = UDim2.fromOffset(34, 32)
	flipBtn.Position = UDim2.fromOffset(52, 4)
	flipBtn.BackgroundColor3 = Color3.fromRGB(68, 134, 204)
	flipBtn.BackgroundTransparency = 0.58
	flipBtn.BorderSizePixel = 0
	flipBtn.Text = "3D"
	flipBtn.TextColor3 = Color3.fromRGB(232, 246, 255)
	flipBtn.Font = Enum.Font.GothamBold
	flipBtn.TextSize = 12
	flipBtn.ZIndex = 92
	flipBtn.Parent = taskbar
	UIHelpers.addCorner(flipBtn, 4)
	UIHelpers.addStroke(flipBtn, Color3.fromRGB(154, 204, 248), 1, 0.35)
	flipBtn.Activated:Connect(function()
		self:closePopups()
		self.wm:toggleFlip3D()
	end)

	-- Контейнер закреплённых и открытых сгруппированных программ на панели задач
	local taskItemsFrame = Instance.new("Frame")
	taskItemsFrame.Name = "TaskItems"
	taskItemsFrame.Size = UDim2.new(1, -308, 1, -6)
	taskItemsFrame.Position = UDim2.fromOffset(92, 3)
	taskItemsFrame.BackgroundTransparency = 1
	taskItemsFrame.ZIndex = 91
	taskItemsFrame.Parent = taskbar
	self.taskItemsFrame = taskItemsFrame

	-- Всплывающее стеклянное окно превью Aero Peek при наведении на кнопку панели задач (#2)
	local thumbPopup = Instance.new("Frame")
	thumbPopup.Name = "TaskbarThumbnailPreview"
	thumbPopup.Size = UDim2.fromOffset(206, 126)
	thumbPopup.Position = UDim2.new(0, 96, 1, -172)
	thumbPopup.BackgroundColor3 = Color3.fromRGB(24, 54, 92)
	thumbPopup.BackgroundTransparency = 0.14
	thumbPopup.BorderSizePixel = 0
	thumbPopup.Visible = false
	thumbPopup.ZIndex = 135
	thumbPopup.Parent = root
	UIHelpers.addCorner(thumbPopup, 6)
	UIHelpers.addStroke(thumbPopup, Color3.fromRGB(168, 214, 255), 1.3, 0.2)
	UIHelpers.addDropShadow(thumbPopup, -1)
	self.thumbPopup = thumbPopup

	self.thumbPopupHovered = false
	thumbPopup.MouseEnter:Connect(function()
		self.thumbPopupHovered = true
	end)
	thumbPopup.MouseLeave:Connect(function()
		self.thumbPopupHovered = false
		thumbPopup.Visible = false
	end)

	-- Системный трей справа: Сеть, Громкость, Язык RU/EN, Часы и полоска Aero Peek
	local trayArea = Instance.new("Frame")
	trayArea.Size = UDim2.fromOffset(208, 40)
	trayArea.Position = UDim2.new(1, -208, 0, 0)
	trayArea.BackgroundTransparency = 1
	trayArea.ZIndex = 92
	trayArea.Parent = taskbar

	-- Индикатор сети LAN
	local netBtn = Instance.new("TextButton")
	netBtn.Size = UDim2.fromOffset(28, 28)
	netBtn.Position = UDim2.fromOffset(4, 6)
	netBtn.BackgroundTransparency = 1
	netBtn.Text = "LAN"
	netBtn.TextColor3 = Color3.fromRGB(216, 238, 255)
	netBtn.Font = Enum.Font.GothamBold
	netBtn.TextSize = 10
	netBtn.ZIndex = 93
	netBtn.Parent = trayArea
	netBtn.Activated:Connect(function()
		SoundFX.playClick()
		self.callbacks.launchApp("social_net", "lan")
	end)

	-- Кнопка громкости микшера
	local volBtn = Instance.new("TextButton")
	volBtn.Size = UDim2.fromOffset(30, 28)
	volBtn.Position = UDim2.fromOffset(34, 6)
	volBtn.BackgroundTransparency = 1
	volBtn.Text = "VOL"
	volBtn.TextColor3 = Color3.fromRGB(232, 244, 255)
	volBtn.Font = Enum.Font.GothamBold
	volBtn.TextSize = 10
	volBtn.ZIndex = 93
	volBtn.Parent = trayArea

	-- Языковая панель RU / EN (#86)
	local langBtn = Instance.new("TextButton")
	langBtn.Size = UDim2.fromOffset(28, 24)
	langBtn.Position = UDim2.fromOffset(66, 8)
	langBtn.BackgroundColor3 = Color3.fromRGB(36, 74, 118)
	langBtn.BackgroundTransparency = 0.35
	langBtn.BorderSizePixel = 0
	langBtn.Text = self.fs.language or "RU"
	langBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	langBtn.Font = Enum.Font.SourceSansSemibold
	langBtn.TextSize = 13
	langBtn.ZIndex = 93
	langBtn.Parent = trayArea
	UIHelpers.addCorner(langBtn, 2)
	langBtn.Activated:Connect(function()
		SoundFX.playClick()
		self.fs.language = (self.fs.language == "RU") and "EN" or "RU"
		langBtn.Text = self.fs.language
		self:showBalloon("Языковая панель", "Активная раскладка клавиатуры: " .. (self.fs.language == "RU" and "Русская (РФ)" or "Английская (США)"))
	end)
	self.langBtn = langBtn

	-- Системные часы и дата
	local clockBtn = Instance.new("TextButton")
	clockBtn.Size = UDim2.fromOffset(88, 36)
	clockBtn.Position = UDim2.fromOffset(98, 2)
	clockBtn.BackgroundTransparency = 1
	clockBtn.TextColor3 = Color3.fromRGB(244, 250, 255)
	clockBtn.Font = Enum.Font.SourceSans
	clockBtn.TextSize = 13
	clockBtn.Text = self.fs:getFormattedClock("%H:%M\n%d.%m.%Y")
	clockBtn.ZIndex = 93
	clockBtn.Parent = trayArea
	self.clockBtn = clockBtn

	-- Узкая стеклянная кнопка «Свернуть все окна» Aero Peek в правом углу
	local showDeskBtn = Instance.new("TextButton")
	showDeskBtn.Size = UDim2.fromOffset(14, 40)
	showDeskBtn.Position = UDim2.new(1, -14, 0, 0)
	showDeskBtn.BackgroundColor3 = Color3.fromRGB(168, 214, 255)
	showDeskBtn.BackgroundTransparency = 0.62
	showDeskBtn.BorderSizePixel = 0
	showDeskBtn.Text = ""
	showDeskBtn.ZIndex = 94
	showDeskBtn.Parent = trayArea
	UIHelpers.addStroke(showDeskBtn, Color3.fromRGB(210, 238, 255), 1, 0.35)
	showDeskBtn.Activated:Connect(function()
		SoundFX.playClick()
		self.wm:minimizeAll()
	end)

	-- Микшер громкости Windows 7
	local volPop = Instance.new("Frame")
	volPop.Size = UDim2.fromOffset(124, 176)
	volPop.Position = UDim2.new(1, -214, 1, -222)
	volPop.BackgroundColor3 = Color3.fromRGB(244, 248, 253)
	volPop.BorderSizePixel = 0
	volPop.Visible = false
	volPop.ZIndex = 130
	volPop.Parent = root
	UIHelpers.addCorner(volPop, 5)
	UIHelpers.addStroke(volPop, Color3.fromRGB(88, 118, 152), 1.2)
	UIHelpers.addDropShadow(volPop, -1)
	self.volumePopup = volPop

	local vTitle = Instance.new("TextLabel")
	vTitle.Size = UDim2.new(1, 0, 0, 24)
	vTitle.Position = UDim2.fromOffset(0, 6)
	vTitle.BackgroundTransparency = 1
	vTitle.Text = "Динамики"
	vTitle.TextColor3 = Color3.fromRGB(24, 38, 58)
	vTitle.Font = Enum.Font.SourceSansSemibold
	vTitle.TextSize = 15
	vTitle.ZIndex = 131
	vTitle.Parent = volPop

	local vPctLbl = Instance.new("TextLabel")
	vPctLbl.Size = UDim2.new(1, 0, 0, 20)
	vPctLbl.Position = UDim2.fromOffset(0, 28)
	vPctLbl.BackgroundTransparency = 1
	vPctLbl.Text = tostring(math.floor(SoundFX.Volume * 100)) .. "%"
	vPctLbl.TextColor3 = Color3.fromRGB(48, 86, 138)
	vPctLbl.Font = Enum.Font.GothamBold
	vPctLbl.TextSize = 14
	vPctLbl.ZIndex = 131
	vPctLbl.Parent = volPop

	local levels = { 100, 75, 45, 0 }
	for idx, lv in ipairs(levels) do
		local lb = UIHelpers.createAeroButton(volPop, tostring(lv) .. "%", UDim2.fromOffset(96, 24), UDim2.fromOffset(14, 52 + (idx - 1) * 28), function()
			SoundFX.Volume = lv / 100
			SoundFX.Muted = (lv == 0)
			volBtn.Text = SoundFX.Muted and "MUTE" or "VOL"
			vPctLbl.Text = tostring(lv) .. "%"
			SoundFX.playNotify()
		end)
		lb.ZIndex = 131
	end

	volBtn.Activated:Connect(function()
		SoundFX.playClick()
		self.volumeOpen = not self.volumeOpen
		volPop.Visible = self.volumeOpen
		self.calendarPopup.Visible = false
		self.startMenu.Visible = false
		self.startMenuOpen = false
	end)

	-- Всплывающий календарь и часы (#88)
	local calPop = Instance.new("Frame")
	calPop.Size = UDim2.fromOffset(244, 182)
	calPop.Position = UDim2.new(1, -252, 1, -228)
	calPop.BackgroundColor3 = Color3.fromRGB(245, 249, 255)
	calPop.BorderSizePixel = 0
	calPop.Visible = false
	calPop.ZIndex = 130
	calPop.Parent = root
	UIHelpers.addCorner(calPop, 6)
	UIHelpers.addStroke(calPop, Color3.fromRGB(88, 122, 162), 1.4)
	UIHelpers.addDropShadow(calPop, -1)
	self.calendarPopup = calPop

	local calTitle = Instance.new("TextLabel")
	calTitle.Size = UDim2.new(1, -20, 0, 96)
	calTitle.Position = UDim2.fromOffset(10, 12)
	calTitle.BackgroundTransparency = 1
	calTitle.TextWrapped = true
	calTitle.TextColor3 = Color3.fromRGB(22, 42, 74)
	calTitle.Font = Enum.Font.SourceSansSemibold
	calTitle.TextSize = 16
	calTitle.Text = self.fs:getFormattedClock("Дата: %d.%m.%Y\nВремя: %H:%M:%S") .. "\n" .. self.fs.timezoneLabel
	calTitle.ZIndex = 131
	calTitle.Parent = calPop
	self.calTitle = calTitle

	local tzBtn = UIHelpers.createAeroButton(
		calPop,
		"Изменение настроек даты и времени...",
		UDim2.fromOffset(216, 28),
		UDim2.fromOffset(14, 138),
		function()
			calPop.Visible = false
			self.calendarOpen = false
			self.callbacks.launchApp("control", "datetime")
		end
	)
	tzBtn.ZIndex = 131
	tzBtn.TextSize = 13

	clockBtn.Activated:Connect(function()
		SoundFX.playClick()
		self.calendarOpen = not self.calendarOpen
		calPop.Visible = self.calendarOpen
		volPop.Visible = false
		self.startMenu.Visible = false
		self.startMenuOpen = false
	end)

	-- Всплывающее облачко Центра поддержки в правом нижнем углу
	local balloon = Instance.new("Frame")
	balloon.Size = UDim2.fromOffset(296, 74)
	balloon.Position = UDim2.new(1, -308, 1, -122)
	balloon.BackgroundColor3 = Color3.fromRGB(254, 253, 236)
	balloon.BorderSizePixel = 0
	balloon.Visible = false
	balloon.ZIndex = 138
	balloon.Parent = root
	UIHelpers.addCorner(balloon, 5)
	UIHelpers.addStroke(balloon, Color3.fromRGB(142, 136, 98), 1.2)
	UIHelpers.addDropShadow(balloon, -1)
	self.balloonFrame = balloon

	local bTitle = Instance.new("TextLabel")
	bTitle.Size = UDim2.new(1, -20, 0, 22)
	bTitle.Position = UDim2.fromOffset(10, 6)
	bTitle.BackgroundTransparency = 1
	bTitle.TextXAlignment = Enum.TextXAlignment.Left
	bTitle.TextColor3 = Color3.fromRGB(24, 52, 98)
	bTitle.Font = Enum.Font.SourceSansBold
	bTitle.TextSize = 15
	bTitle.ZIndex = 139
	bTitle.Parent = balloon
	self.balloonTitle = bTitle

	local bBody = Instance.new("TextLabel")
	bBody.Size = UDim2.new(1, -20, 0, 42)
	bBody.Position = UDim2.fromOffset(10, 26)
	bBody.BackgroundTransparency = 1
	bBody.TextWrapped = true
	bBody.TextXAlignment = Enum.TextXAlignment.Left
	bBody.TextYAlignment = Enum.TextYAlignment.Top
	bBody.TextColor3 = Color3.fromRGB(42, 46, 54)
	bBody.Font = Enum.Font.SourceSans
	bBody.TextSize = 14
	bBody.ZIndex = 139
	bBody.Parent = balloon
	self.balloonBody = bBody

	-- 7. Двухколоночное меню «Пуск» Windows 7 (#3)
	self:_buildStartMenu()

	-- 8. Экранная заставка (#14, #80) и Синий экран смерти BSOD (#15, #99)
	self:_buildScreensaverLayer()
	self:_buildBSOD()

	self.wm:onChanged(function()
		self:refreshTaskbar()
		if self.fs.narratorEnabled and self.wm.activeWindowId then
			local w = self.wm.windows[self.wm.activeWindowId]
			if w then
				self.narratorBar.Text = "Экранный диктор: активное окно «" .. w.title .. "»"
			end
		end
	end)

	self.fs:onChanged(function(reason)
		self:refreshAll()
		if string.sub(reason, 1, 12) == "achievement:" then
			self:showBalloon("Получено достижение Windows 7", "Откройте Мастерскую ПК, чтобы просмотреть коллекцию наград.")
		elseif reason == "order_completed" then
			self:showBalloon("Заказ клиента выполнен", "На ваш счёт зачислена оплата и повышена репутация мастера!")
		elseif reason == "malware_spawned" then
			self:showBalloon("Центр поддержки Windows", "Обнаружена подозрительная нагрузка на ЦП! Проверьте Диспетчер задач.")
		end
	end)

	-- Фоновый цикл обновления часов, температуры ЦП, гаджетов, заставок и случайных событий
	task.spawn(function()
		local chaosTick = 0
		while root.Parent do
			clockBtn.Text = self.fs:getFormattedClock("%H:%M\n%d.%m.%Y")
			if self.calendarOpen then
				calTitle.Text = self.fs:getFormattedClock("Дата: %d.%m.%Y\nВремя: %H:%M:%S") .. "\n" .. self.fs.timezoneLabel
			end

			-- Обновляем телеметрию ЦП/вентилятора и гаджеты (#7, #67, #68)
			local openCount = #self.wm:getOpenWindows()
			local malCount = #self.fs.malwareProcesses
			local targetTemp = 37 + openCount * 3 + malCount * 16 + (self.fs.powerPlan == "Высокая производительность" and 6 or 0)
			self.fs.cpuTempC = math.floor(self.fs.cpuTempC * 0.7 + targetTemp * 0.3)
			self.fs.fanRpm = 950 + math.max(0, self.fs.cpuTempC - 35) * 38
			self.fs.powerWatts = 72 + openCount * 14 + malCount * 45
			self:_updateGadgetMetrics(openCount, malCount)

			-- Режим «Хаос» с бесконечными всплывающими окнами (#75)
			if self.fs.chaosMode then
				chaosTick += 1
				if chaosTick % 3 == 0 and #self.wm:getOpenWindows() < 8 then
					self:_spawnChaosPopup(chaosTick)
				end
			end

			-- Автозапуск экранной заставки по бездействию (#14)
			if
				not self._screensaverActive
				and self.fs.screensaverId ~= "None"
				and (os.clock() - self._lastActivityAt) >= (self.fs.screensaverTimeoutSec or 180)
			then
				self:startScreensaver()
			end

			task.wait(1)
		end
	end)

	self:refreshAll()
end

function DesktopShell:closePopups()
	self.startMenuOpen = false
	if self.startMenu then
		self.startMenu.Visible = false
	end
	self.powerSubmenuOpen = false
	if self.powerSubmenu then
		self.powerSubmenu.Visible = false
	end
	self.calendarOpen = false
	if self.calendarPopup then
		self.calendarPopup.Visible = false
	end
	self.volumeOpen = false
	if self.volumePopup then
		self.volumePopup.Visible = false
	end
	if self.contextMenu then
		self.contextMenu.Visible = false
	end
end

function DesktopShell:_buildGadgets()
	local gLayer = self.gadgetsLayer
	gLayer.Visible = self.fs.gadgetsVisible

	-- Гаджет 1: Часы Windows Sidebar
	local clockGadget = Instance.new("Frame")
	clockGadget.Size = UDim2.fromOffset(156, 78)
	clockGadget.Position = UDim2.fromOffset(8, 0)
	clockGadget.BackgroundColor3 = Color3.fromRGB(18, 30, 48)
	clockGadget.BackgroundTransparency = 0.24
	clockGadget.BorderSizePixel = 0
	clockGadget.ZIndex = 10
	clockGadget.Parent = gLayer
	UIHelpers.addCorner(clockGadget, 8)
	UIHelpers.addStroke(clockGadget, Color3.fromRGB(142, 192, 242), 1, 0.35)

	local cgTime = Instance.new("TextLabel")
	cgTime.Size = UDim2.new(1, -16, 0, 36)
	cgTime.Position = UDim2.fromOffset(8, 8)
	cgTime.BackgroundTransparency = 1
	cgTime.Text = self.fs:getFormattedClock("%H:%M:%S")
	cgTime.TextColor3 = Color3.fromRGB(242, 248, 255)
	cgTime.Font = Enum.Font.GothamBold
	cgTime.TextSize = 22
	cgTime.ZIndex = 11
	cgTime.Parent = clockGadget
	self.gadgetClockLbl = cgTime

	local cgSub = Instance.new("TextLabel")
	cgSub.Size = UDim2.new(1, -16, 0, 22)
	cgSub.Position = UDim2.fromOffset(8, 46)
	cgSub.BackgroundTransparency = 1
	cgSub.Text = "Новосибирск • " .. self.fs:getFormattedClock("%d.%m.%Y")
	cgSub.TextColor3 = Color3.fromRGB(178, 214, 248)
	cgSub.Font = Enum.Font.SourceSans
	cgSub.TextSize = 13
	cgSub.ZIndex = 11
	cgSub.Parent = clockGadget
	self.gadgetDateLbl = cgSub

	-- Гаджет 2: Погода Windows 7
	local weatherGadget = Instance.new("Frame")
	weatherGadget.Size = UDim2.fromOffset(156, 76)
	weatherGadget.Position = UDim2.fromOffset(8, 88)
	weatherGadget.BackgroundColor3 = Color3.fromRGB(22, 68, 126)
	weatherGadget.BackgroundTransparency = 0.22
	weatherGadget.BorderSizePixel = 0
	weatherGadget.ZIndex = 10
	weatherGadget.Parent = gLayer
	UIHelpers.addCorner(weatherGadget, 8)
	UIHelpers.addStroke(weatherGadget, Color3.fromRGB(156, 212, 255), 1, 0.35)

	local wTemp = Instance.new("TextLabel")
	wTemp.Size = UDim2.fromOffset(68, 42)
	wTemp.Position = UDim2.fromOffset(10, 6)
	wTemp.BackgroundTransparency = 1
	wTemp.Text = "-8°C"
	wTemp.TextXAlignment = Enum.TextXAlignment.Left
	wTemp.TextColor3 = Color3.fromRGB(255, 255, 255)
	wTemp.Font = Enum.Font.SourceSansLight
	wTemp.TextSize = 30
	wTemp.ZIndex = 11
	wTemp.Parent = weatherGadget

	local wCity = Instance.new("TextLabel")
	wCity.Size = UDim2.new(1, -16, 0, 24)
	wCity.Position = UDim2.fromOffset(10, 46)
	wCity.BackgroundTransparency = 1
	wCity.Text = "Новосибирск • Переменная"
	wCity.TextXAlignment = Enum.TextXAlignment.Left
	wCity.TextColor3 = Color3.fromRGB(214, 236, 255)
	wCity.Font = Enum.Font.SourceSans
	wCity.TextSize = 13
	wCity.ZIndex = 11
	wCity.Parent = weatherGadget

	-- Гаджет 3: Спидометр ЦП, ОЗУ и Температуры
	local cpuGadget = Instance.new("Frame")
	cpuGadget.Size = UDim2.fromOffset(156, 98)
	cpuGadget.Position = UDim2.fromOffset(8, 174)
	cpuGadget.BackgroundColor3 = Color3.fromRGB(20, 26, 36)
	cpuGadget.BackgroundTransparency = 0.20
	cpuGadget.BorderSizePixel = 0
	cpuGadget.ZIndex = 10
	cpuGadget.Parent = gLayer
	UIHelpers.addCorner(cpuGadget, 8)
	UIHelpers.addStroke(cpuGadget, Color3.fromRGB(122, 152, 184), 1, 0.35)

	local cpuDial = Instance.new("Frame")
	cpuDial.Size = UDim2.fromOffset(62, 62)
	cpuDial.Position = UDim2.fromOffset(12, 10)
	cpuDial.BackgroundColor3 = Color3.fromRGB(12, 16, 22)
	cpuDial.BorderSizePixel = 0
	cpuDial.ZIndex = 11
	cpuDial.Parent = cpuGadget
	UIHelpers.addCorner(cpuDial, 99)
	UIHelpers.addStroke(cpuDial, Color3.fromRGB(78, 188, 255), 2)

	local cpuValLbl = Instance.new("TextLabel")
	cpuValLbl.Size = UDim2.fromScale(1, 1)
	cpuValLbl.BackgroundTransparency = 1
	cpuValLbl.Text = "CPU\n12%"
	cpuValLbl.TextColor3 = Color3.fromRGB(235, 246, 255)
	cpuValLbl.Font = Enum.Font.GothamBold
	cpuValLbl.TextSize = 12
	cpuValLbl.ZIndex = 12
	cpuValLbl.Parent = cpuDial
	self.gadgetCpuLbl = cpuValLbl

	local ramDial = Instance.new("Frame")
	ramDial.Size = UDim2.fromOffset(52, 52)
	ramDial.Position = UDim2.fromOffset(88, 16)
	ramDial.BackgroundColor3 = Color3.fromRGB(12, 16, 22)
	ramDial.BorderSizePixel = 0
	ramDial.ZIndex = 11
	ramDial.Parent = cpuGadget
	UIHelpers.addCorner(ramDial, 99)
	UIHelpers.addStroke(ramDial, Color3.fromRGB(244, 164, 48), 2)

	local ramValLbl = Instance.new("TextLabel")
	ramValLbl.Size = UDim2.fromScale(1, 1)
	ramValLbl.BackgroundTransparency = 1
	ramValLbl.Text = "RAM\n34%"
	ramValLbl.TextColor3 = Color3.fromRGB(255, 236, 198)
	ramValLbl.Font = Enum.Font.GothamBold
	ramValLbl.TextSize = 11
	ramValLbl.ZIndex = 12
	ramValLbl.Parent = ramDial
	self.gadgetRamLbl = ramValLbl

	local tempSub = Instance.new("TextLabel")
	tempSub.Size = UDim2.new(1, -12, 0, 18)
	tempSub.Position = UDim2.fromOffset(6, 76)
	tempSub.BackgroundTransparency = 1
	tempSub.Text = "41°C • 1180 об/мин"
	tempSub.TextColor3 = Color3.fromRGB(168, 206, 238)
	tempSub.Font = Enum.Font.SourceSans
	tempSub.TextSize = 12
	tempSub.ZIndex = 11
	tempSub.Parent = cpuGadget
	self.gadgetTempLbl = tempSub
end

function DesktopShell:_updateGadgetMetrics(openCount: number, malCount: number)
	if self.gadgetClockLbl then
		self.gadgetClockLbl.Text = self.fs:getFormattedClock("%H:%M:%S")
	end
	if self.gadgetDateLbl then
		self.gadgetDateLbl.Text = "Новосибирск • " .. self.fs:getFormattedClock("%d.%m.%Y")
	end
	local cpuPct = math.clamp(8 + openCount * 7 + malCount * 38, 4, 100)
	local ramPct = math.clamp(28 + openCount * 6 + malCount * 14, 24, 98)
	if self.gadgetCpuLbl then
		self.gadgetCpuLbl.Text = "CPU\n" .. tostring(cpuPct) .. "%"
	end
	if self.gadgetRamLbl then
		self.gadgetRamLbl.Text = "RAM\n" .. tostring(ramPct) .. "%"
	end
	if self.gadgetTempLbl then
		self.gadgetTempLbl.Text = string.format("%d°C • %d об/мин", self.fs.cpuTempC, self.fs.fanRpm)
		self.gadgetTempLbl.TextColor3 = (self.fs.cpuTempC >= 78) and Color3.fromRGB(255, 104, 96) or Color3.fromRGB(168, 206, 238)
	end
end

function DesktopShell:toggleStickyNotes()
	local anyVisible = false
	for _, n in ipairs(self.fs.stickyNotes) do
		if n.visible then
			anyVisible = true
			break
		end
	end
	for _, n in ipairs(self.fs.stickyNotes) do
		n.visible = not anyVisible
	end
	if #self.fs.stickyNotes == 0 then
		table.insert(self.fs.stickyNotes, {
			id = "note_" .. tostring(os.time()),
			text = "Новая записка на рабочем столе...",
			color = "yellow",
			posX = 480,
			posY = 56,
			visible = true,
		})
	end
	self:refreshStickyNotes()
end

function DesktopShell:refreshStickyNotes()
	for _, ch in ipairs(self.stickyLayer:GetChildren()) do
		ch:Destroy()
	end
	local palette = {
		yellow = { bg = Color3.fromRGB(254, 246, 168), bar = Color3.fromRGB(244, 228, 120) },
		blue = { bg = Color3.fromRGB(204, 236, 254), bar = Color3.fromRGB(166, 214, 248) },
		pink = { bg = Color3.fromRGB(252, 212, 232), bar = Color3.fromRGB(240, 178, 210) },
	}
	for idx, note in ipairs(self.fs.stickyNotes) do
		if note.visible then
			local col = palette[note.color] or palette.yellow
			local card = Instance.new("Frame")
			card.Size = UDim2.fromOffset(204, 168)
			card.Position = UDim2.fromOffset(note.posX or (460 + idx * 24), note.posY or (48 + idx * 24))
			card.BackgroundColor3 = col.bg
			card.BorderSizePixel = 0
			card.ZIndex = 12
			card.Active = true
			card.Parent = self.stickyLayer
			UIHelpers.addCorner(card, 2)
			UIHelpers.addStroke(card, Color3.fromRGB(178, 168, 108), 1)
			UIHelpers.addDropShadow(card, -1)

			local top = Instance.new("Frame")
			top.Size = UDim2.new(1, 0, 0, 22)
			top.BackgroundColor3 = col.bar
			top.BorderSizePixel = 0
			top.ZIndex = 13
			top.Parent = card

			local addBtn = Instance.new("TextButton")
			addBtn.Size = UDim2.fromOffset(22, 22)
			addBtn.BackgroundTransparency = 1
			addBtn.Text = "+"
			addBtn.TextColor3 = Color3.fromRGB(58, 52, 28)
			addBtn.Font = Enum.Font.GothamBold
			addBtn.TextSize = 15
			addBtn.ZIndex = 14
			addBtn.Parent = top
			addBtn.Activated:Connect(function()
				SoundFX.playClick()
				table.insert(self.fs.stickyNotes, {
					id = "note_" .. tostring(#self.fs.stickyNotes + 1),
					text = "Заметка...",
					color = (note.color == "yellow" and "blue" or "yellow"),
					posX = (note.posX or 480) + 28,
					posY = (note.posY or 56) + 28,
					visible = true,
				})
				self:refreshStickyNotes()
			end)

			local delBtn = Instance.new("TextButton")
			delBtn.Size = UDim2.fromOffset(22, 22)
			delBtn.Position = UDim2.new(1, -22, 0, 0)
			delBtn.BackgroundTransparency = 1
			delBtn.Text = "x"
			delBtn.TextColor3 = Color3.fromRGB(58, 52, 28)
			delBtn.Font = Enum.Font.GothamBold
			delBtn.TextSize = 13
			delBtn.ZIndex = 14
			delBtn.Parent = top
			delBtn.Activated:Connect(function()
				SoundFX.playClick()
				note.visible = false
				self:refreshStickyNotes()
			end)

			local box = Instance.new("TextBox")
			box.Size = UDim2.new(1, -14, 1, -30)
			box.Position = UDim2.fromOffset(7, 25)
			box.BackgroundTransparency = 1
			box.ClearTextOnFocus = false
			box.MultiLine = true
			box.TextWrapped = true
			box.TextXAlignment = Enum.TextXAlignment.Left
			box.TextYAlignment = Enum.TextYAlignment.Top
			box.Text = note.text
			box.TextColor3 = Color3.fromRGB(32, 30, 22)
			box.Font = Enum.Font.SourceSans
			box.TextSize = 15
			box.ZIndex = 13
			box.Parent = card
			box:GetPropertyChangedSignal("Text"):Connect(function()
				note.text = box.Text
			end)
		end
	end
end

function DesktopShell:_buildStartMenu()
	local sm = Instance.new("Frame")
	sm.Name = "StartMenu"
	sm.Size = UDim2.fromOffset(418, 468)
	sm.Position = UDim2.new(0, 2, 1, -510)
	sm.BackgroundColor3 = Color3.fromRGB(24, 52, 88)
	sm.BackgroundTransparency = 0.12
	sm.BorderSizePixel = 0
	sm.Visible = false
	sm.ZIndex = 120
	sm.Active = true
	sm.Parent = self.container
	UIHelpers.addCorner(sm, 7)
	UIHelpers.addStroke(sm, Color3.fromRGB(134, 192, 246), 1.4, 0.2)
	UIHelpers.addDropShadow(sm, -1)
	UIHelpers.addAeroGlassStreaks(sm)
	self.startMenu = sm

	-- Левая белая панель программ
	local leftPane = Instance.new("Frame")
	leftPane.Size = UDim2.fromOffset(252, 412)
	leftPane.Position = UDim2.fromOffset(7, 8)
	leftPane.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	leftPane.BorderSizePixel = 0
	leftPane.ZIndex = 121
	leftPane.Parent = sm
	UIHelpers.addCorner(leftPane, 4)
	UIHelpers.addStroke(leftPane, Color3.fromRGB(178, 194, 212), 1)

	local progScroll = Instance.new("ScrollingFrame")
	progScroll.Size = UDim2.new(1, -8, 1, -40)
	progScroll.Position = UDim2.fromOffset(4, 4)
	progScroll.BackgroundTransparency = 1
	progScroll.BorderSizePixel = 0
	progScroll.ScrollBarThickness = 6
	progScroll.ZIndex = 122
	progScroll.Parent = leftPane
	self.progScroll = progScroll

	-- Переключатель «Все программы» внизу левой колонки
	local allProgBtn = Instance.new("TextButton")
	allProgBtn.Size = UDim2.new(1, -12, 0, 28)
	allProgBtn.Position = UDim2.new(0, 6, 1, -32)
	allProgBtn.BackgroundColor3 = Color3.fromRGB(238, 244, 252)
	allProgBtn.BorderSizePixel = 0
	allProgBtn.Text = "  ▸  Все программы"
	allProgBtn.TextXAlignment = Enum.TextXAlignment.Left
	allProgBtn.TextColor3 = Color3.fromRGB(22, 42, 72)
	allProgBtn.Font = Enum.Font.SourceSansSemibold
	allProgBtn.TextSize = 14
	allProgBtn.ZIndex = 122
	allProgBtn.Parent = leftPane
	UIHelpers.addCorner(allProgBtn, 3)

	-- Строка поиска «Найти программы и файлы»
	local searchBox = Instance.new("TextBox")
	searchBox.Size = UDim2.fromOffset(252, 28)
	searchBox.Position = UDim2.new(0, 7, 1, -40)
	searchBox.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	searchBox.BorderSizePixel = 0
	searchBox.ClearTextOnFocus = false
	searchBox.Text = ""
	searchBox.PlaceholderText = "Найти программы и файлы"
	searchBox.TextXAlignment = Enum.TextXAlignment.Left
	searchBox.TextColor3 = Color3.fromRGB(24, 30, 42)
	searchBox.Font = Enum.Font.SourceSansItalic
	searchBox.TextSize = 14
	searchBox.ZIndex = 122
	searchBox.Parent = sm
	UIHelpers.addCorner(searchBox, 3)
	UIHelpers.addStroke(searchBox, Color3.fromRGB(92, 138, 192), 1)
	self.startSearchBox = searchBox

	allProgBtn.Activated:Connect(function()
		SoundFX.playClick()
		self.allProgramsOpen = not self.allProgramsOpen
		allProgBtn.Text = self.allProgramsOpen and "  ◂  Назад (Недавние)" or "  ▸  Все программы"
		self:refreshRecentStartMenu()
	end)

	searchBox:GetPropertyChangedSignal("Text"):Connect(function()
		self:refreshRecentStartMenu()
	end)

	-- Правая стеклянная колонка с портретом пользователя сверху
	local avHolder = Instance.new("Frame")
	avHolder.Size = UDim2.fromOffset(58, 58)
	avHolder.Position = UDim2.fromOffset(308, -14)
	avHolder.BackgroundTransparency = 1
	avHolder.ZIndex = 125
	avHolder.Parent = sm
	self.startAvatarHolder = avHolder

	local userRightLbl = Instance.new("TextLabel")
	userRightLbl.Size = UDim2.fromOffset(146, 22)
	userRightLbl.Position = UDim2.fromOffset(266, 48)
	userRightLbl.BackgroundTransparency = 1
	userRightLbl.Text = self.fs.username
	userRightLbl.TextXAlignment = Enum.TextXAlignment.Left
	userRightLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	userRightLbl.Font = Enum.Font.SourceSansBold
	userRightLbl.TextSize = 15
	userRightLbl.ZIndex = 122
	userRightLbl.Parent = sm
	self.startUserLbl = userRightLbl

	local rightItems = {
		{ label = "Документы", fn = function() self.callbacks.launchApp("explorer", "documents") end },
		{ label = "Изображения", fn = function() self.callbacks.launchApp("snip", "gallery") end },
		{ label = "Загрузки", fn = function() self.callbacks.launchApp("explorer", "downloads") end },
		{ label = "Игры", fn = function() self.callbacks.launchApp("classic_games") end },
		{ label = "Компьютер", fn = function() self.callbacks.launchApp("explorer", "computer") end },
		{ label = "Сеть", fn = function() self.callbacks.launchApp("social_net", "lan") end },
		{ label = "Панель управления", fn = function() self.callbacks.launchApp("control") end },
		{ label = "Диспетчер устройств", fn = function() self.callbacks.launchApp("control", "devices") end },
		{ label = "Мастерская ПК", fn = function() self.callbacks.launchApp("career") end },
		{ label = "Студия модов", fn = function() self.callbacks.launchApp("mod_studio") end },
	}

	for idx, ri in ipairs(rightItems) do
		local rb = Instance.new("TextButton")
		rb.Size = UDim2.fromOffset(146, 28)
		rb.Position = UDim2.fromOffset(264, 74 + (idx - 1) * 30)
		rb.BackgroundTransparency = 1
		rb.BackgroundColor3 = Color3.fromRGB(118, 178, 242)
		rb.BorderSizePixel = 0
		rb.Text = "  " .. ri.label
		rb.TextXAlignment = Enum.TextXAlignment.Left
		rb.TextColor3 = Color3.fromRGB(238, 246, 255)
		rb.Font = Enum.Font.SourceSans
		rb.TextSize = 14
		rb.ZIndex = 122
		rb.Parent = sm
		UIHelpers.addCorner(rb, 3)

		rb.MouseEnter:Connect(function()
			rb.BackgroundTransparency = 0.66
		end)
		rb.MouseLeave:Connect(function()
			rb.BackgroundTransparency = 1
		end)
		rb.Activated:Connect(function()
			SoundFX.playClick()
			self:closePopups()
			ri.fn()
		end)
	end

	-- Классическая составная кнопка «Завершение работы ▸»
	local shutBtn = UIHelpers.createAeroButton(
		sm,
		"Завершение работы",
		UDim2.fromOffset(118, 26),
		UDim2.new(1, -152, 1, -38),
		function()
			self:closePopups()
			SoundFX.playShutdown()
			self.callbacks.onReboot()
		end
	)
	shutBtn.ZIndex = 123
	shutBtn.TextSize = 12

	local arrowPower = UIHelpers.createAeroButton(
		sm,
		"▸",
		UDim2.fromOffset(24, 26),
		UDim2.new(1, -32, 1, -38),
		function()
			self.powerSubmenuOpen = not self.powerSubmenuOpen
			self.powerSubmenu.Visible = self.powerSubmenuOpen
		end
	)
	arrowPower.ZIndex = 123

	local powerSub = Instance.new("Frame")
	powerSub.Size = UDim2.fromOffset(186, 134)
	powerSub.Position = UDim2.new(1, -190, 1, -176)
	powerSub.BackgroundColor3 = Color3.fromRGB(246, 249, 253)
	powerSub.BorderSizePixel = 0
	powerSub.Visible = false
	powerSub.ZIndex = 132
	powerSub.Parent = sm
	UIHelpers.addCorner(powerSub, 4)
	UIHelpers.addStroke(powerSub, Color3.fromRGB(118, 136, 158), 1)
	self.powerSubmenu = powerSub

	local pActions = {
		{ label = "Сменить пользователя", fn = function()
			if self.callbacks.onLockOrSwitchUser then
				self.callbacks.onLockOrSwitchUser(false)
			end
		end },
		{ label = "Блокировать (Win+L)", fn = function()
			if self.callbacks.onLockOrSwitchUser then
				self.callbacks.onLockOrSwitchUser(true)
			end
		end },
		{ label = "Заставка (Пузыри / 3D)", fn = function()
			self:startScreensaver()
		end },
		{ label = "Переустановить ОС с DVD", fn = function()
			SoundFX.playShutdown()
			self.callbacks.onReinstall()
		end },
	}
	for i, pa in ipairs(pActions) do
		local pb = Instance.new("TextButton")
		pb.Size = UDim2.new(1, -8, 0, 29)
		pb.Position = UDim2.fromOffset(4, 5 + (i - 1) * 31)
		pb.BackgroundColor3 = Color3.fromRGB(246, 249, 253)
		pb.BorderSizePixel = 0
		pb.Text = "  " .. pa.label
		pb.TextXAlignment = Enum.TextXAlignment.Left
		pb.TextColor3 = Color3.fromRGB(24, 30, 42)
		pb.Font = Enum.Font.SourceSans
		pb.TextSize = 14
		pb.ZIndex = 133
		pb.Parent = powerSub
		pb.MouseEnter:Connect(function() pb.BackgroundColor3 = Color3.fromRGB(214, 234, 252) end)
		pb.MouseLeave:Connect(function() pb.BackgroundColor3 = Color3.fromRGB(246, 249, 253) end)
		pb.Activated:Connect(function()
			SoundFX.playClick()
			self:closePopups()
			pa.fn()
		end)
	end

	self:refreshRecentStartMenu()
end

function DesktopShell:refreshRecentStartMenu()
	if not self.progScroll then
		return
	end
	for _, ch in ipairs(self.progScroll:GetChildren()) do
		ch:Destroy()
	end

	local filter = string.lower(self.startSearchBox and self.startSearchBox.Text or "")
	local entries = {}

	if #filter > 0 then
		for _, p in ipairs(APP_CATALOG) do
			local okInstall = (not p.requiresInstall) or self.fs.installedApps[p.appId]
			if okInstall then
				local hay = string.lower(p.title .. " " .. (p.keywords or ""))
				if string.find(hay, filter, 1, true) then
					table.insert(entries, p)
				end
			end
		end
		for _, fRes in ipairs(self.fs:searchFiles(filter)) do
			table.insert(entries, {
				title = fRes.name .. " (" .. fRes.location .. ")",
				appId = fRes.appId,
				iconType = fRes.iconType,
				arg = fRes.arg,
			})
		end
	elseif self.allProgramsOpen then
		for _, p in ipairs(APP_CATALOG) do
			if (not p.requiresInstall) or self.fs.installedApps[p.appId] then
				table.insert(entries, p)
			end
		end
		for _, custom in ipairs(self.fs.customApps) do
			table.insert(entries, {
				title = custom.title .. " (Мод)",
				appId = "custom_" .. custom.id,
				iconType = "mod_studio",
			})
		end
	else
		-- Список недавних программ (#3)
		for _, appId in ipairs(self.fs.recentApps) do
			local meta = self:_findAppMeta(appId)
			if meta and ((not meta.requiresInstall) or self.fs.installedApps[appId]) then
				table.insert(entries, meta)
			end
		end
	end

	local y = 2
	for _, item in ipairs(entries) do
		local row = Instance.new("TextButton")
		row.Size = UDim2.new(1, -8, 0, 34)
		row.Position = UDim2.fromOffset(2, y)
		row.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		row.BorderSizePixel = 0
		row.AutoButtonColor = false
		row.Text = ""
		row.ZIndex = 123
		row.Parent = self.progScroll
		UIHelpers.addCorner(row, 3)

		UIHelpers.createAppIcon(row, item.iconType, UDim2.fromOffset(24, 24), UDim2.fromOffset(17, 17), Vector2.new(0.5, 0.5)).ZIndex = 124

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -40, 1, 0)
		lbl.Position = UDim2.fromOffset(36, 0)
		lbl.BackgroundTransparency = 1
		lbl.Text = item.title
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.TextTruncate = Enum.TextTruncate.AtEnd
		lbl.TextColor3 = Color3.fromRGB(22, 28, 38)
		lbl.Font = Enum.Font.SourceSans
		lbl.TextSize = 14
		lbl.ZIndex = 124
		lbl.Parent = row

		row.MouseEnter:Connect(function()
			row.BackgroundColor3 = Color3.fromRGB(224, 240, 254)
		end)
		row.MouseLeave:Connect(function()
			row.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		end)
		row.Activated:Connect(function()
			SoundFX.playClick()
			self:closePopups()
			if item.appId == "sticky_toggle" then
				self:toggleStickyNotes()
			else
				self.callbacks.launchApp(item.appId, item.arg)
			end
		end)
		y += 35
	end
	self.progScroll.CanvasSize = UDim2.fromOffset(0, y + 6)
end

function DesktopShell:refreshAll()
	local theme = self.fs:getTheme()
	self.taskbar.BackgroundColor3 = theme.taskbarColor
	self.taskbar.BackgroundTransparency = self.fs.taskbarAutoHide and 0.55 or theme.taskbarTransparency
	self.taskbar.Size = UDim2.new(1, 0, 0, self.fs.taskbarSmallIcons and 32 or 40)
	self.taskbar.Position = UDim2.new(0, 0, 1, self.fs.taskbarSmallIcons and -32 or -40)

	if self.dpiScaleObj then
		self.dpiScaleObj.Scale = self.fs.dpiScale or 1.0
	end
	if self.retroOverlay then
		self.retroOverlay.Visible = self.fs.retroLowResBlur == true
	end
	if self.narratorBar then
		self.narratorBar.Visible = self.fs.narratorEnabled == true
	end
	if self.gadgetsLayer then
		self.gadgetsLayer.Visible = self.fs.gadgetsVisible == true
	end
	if self.seasonBadge then
		if self.fs.seasonalEvent == "NewYear" then
			self.seasonBadge.Visible = true
			self.seasonBadge.Text = "Сезонная тема: Новый год и зима"
		elseif self.fs.seasonalEvent == "Sept1" then
			self.seasonBadge.Visible = true
			self.seasonBadge.Text = "Сезонная тема: 1 Сентября — День знаний"
		else
			self.seasonBadge.Visible = false
		end
	end

	self.wallpaperGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, theme.wallpaperTop),
		ColorSequenceKeypoint.new(0.5, theme.wallpaperMid),
		ColorSequenceKeypoint.new(1, theme.wallpaperBottom),
	})
	self.harmonyGlow.BackgroundColor3 = theme.glowColor

	if self.startAvatarHolder then
		for _, ch in ipairs(self.startAvatarHolder:GetChildren()) do
			ch:Destroy()
		end
		UIHelpers.createAvatarTile(self.startAvatarHolder, self.fs:getCurrentAvatar(), UDim2.fromScale(1, 1), UDim2.fromOffset(0, 0)).ZIndex = 126
	end
	if self.startUserLbl then
		self.startUserLbl.Text = self.fs.username
	end

	-- Пользовательские обои из Paint
	for _, ch in ipairs(self.customWallpaperLayer:GetChildren()) do
		ch:Destroy()
	end
	if self.fs.customWallpaperStrokes and #self.fs.customWallpaperStrokes > 0 then
		self.customWallpaperLayer.Visible = true
		self.customWallpaperLayer.BackgroundTransparency = 0
		self.customWallpaperLayer.BackgroundColor3 = self.fs.customWallpaperBg or Color3.fromRGB(255, 255, 255)
		for _, st in ipairs(self.fs.customWallpaperStrokes) do
			local seg = Instance.new("Frame")
			seg.Size = UDim2.fromScale(st.w, st.h)
			seg.Position = UDim2.fromScale(st.x, st.y)
			seg.AnchorPoint = Vector2.new(0.5, 0.5)
			seg.Rotation = st.rot or 0
			seg.BackgroundColor3 = st.col
			seg.BorderSizePixel = 0
			seg.ZIndex = 2
			seg.Parent = self.customWallpaperLayer
			UIHelpers.addCorner(seg, 99)
		end
	else
		self.customWallpaperLayer.Visible = false
	end

	self.wannaCryWall.Visible = self.fs.isEncryptedByWannaCry

	self:refreshDesktopIcons()
	self:refreshTaskbar()
	self:refreshRecentStartMenu()
end

-- Отрисовка ярлыков рабочего стола с поддержкой выделения и перетаскивания мышью (#1)
function DesktopShell:refreshDesktopIcons()
	for _, ch in ipairs(self.iconsArea:GetChildren()) do
		ch:Destroy()
	end

	local recycleIcon = (#self.fs.recycleBin > 0) and "recycle_full" or "recycle"

	for idx, sc in ipairs(self.fs.desktopShortcuts) do
		local col = sc.gridCol or math.floor((idx - 1) / 6)
		local row = sc.gridRow or ((idx - 1) % 6)
		local isSelected = self.selectedShortcutIds[sc.id] == true

		local btn = Instance.new("TextButton")
		btn.Name = sc.id
		btn.Size = UDim2.fromOffset(86, 82)
		btn.Position = UDim2.fromOffset(col * 92, row * 88)
		btn.BackgroundTransparency = isSelected and 0.58 or 1
		btn.BackgroundColor3 = Color3.fromRGB(118, 188, 255)
		btn.BorderSizePixel = 0
		btn.AutoButtonColor = false
		btn.Text = ""
		btn.ZIndex = 7
		btn.Parent = self.iconsArea
		UIHelpers.addCorner(btn, 4)
		if isSelected then
			UIHelpers.addStroke(btn, Color3.fromRGB(168, 218, 255), 1, 0.2)
		end

		local icType = sc.encryptedSuffix and "wannacry" or (sc.id == "sc_recycle" and recycleIcon or sc.iconType)
		UIHelpers.createAppIcon(btn, icType, UDim2.fromOffset(38, 38), UDim2.new(0.5, 0, 0, 23), Vector2.new(0.5, 0.5)).ZIndex = 8

		local labelText = sc.title
		if sc.encryptedSuffix then
			labelText = sc.title .. ".WNCRY"
		end

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -4, 0, 34)
		lbl.Position = UDim2.fromOffset(2, 45)
		lbl.BackgroundTransparency = 1
		lbl.Text = labelText
		lbl.TextWrapped = true
		lbl.TextYAlignment = Enum.TextYAlignment.Top
		lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
		lbl.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
		lbl.TextStrokeTransparency = 0.20
		lbl.Font = Enum.Font.SourceSans
		lbl.TextSize = 13
		lbl.ZIndex = 8
		lbl.Parent = btn

		btn.MouseEnter:Connect(function()
			if not self.selectedShortcutIds[sc.id] then
				btn.BackgroundTransparency = 0.76
			end
		end)
		btn.MouseLeave:Connect(function()
			if not self.selectedShortcutIds[sc.id] then
				btn.BackgroundTransparency = 1
			end
		end)

		local draggingIcon = false
		local movedEnough = false
		local startInputPos = Vector2.zero

		btn.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				draggingIcon = true
				movedEnough = false
				startInputPos = Vector2.new(input.Position.X, input.Position.Y)
				self.selectedShortcutIds = { [sc.id] = true }
			elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
				-- ПКМ по ярлыку закрепляет/открепляет в панели задач или отправляет в корзину
				SoundFX.playClick()
				if sc.id ~= "sc_computer" and sc.id ~= "sc_recycle" then
					self.fs:moveShortcutToRecycleBin(sc.id)
					self:showBalloon("Корзина", "Ярлык «" .. sc.title .. "» перемещён в Корзину.")
				end
			end
		end)

		local moveConn
		moveConn = UserInputService.InputChanged:Connect(function(input)
			if not draggingIcon or not btn.Parent then
				return
			end
			if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
				local cur = Vector2.new(input.Position.X, input.Position.Y)
				if (cur - startInputPos).Magnitude > 10 then
					movedEnough = true
					local relX = cur.X - self.iconsArea.AbsolutePosition.X - 43
					local relY = cur.Y - self.iconsArea.AbsolutePosition.Y - 41
					btn.Position = UDim2.fromOffset(math.clamp(relX, 0, 960), math.clamp(relY, 0, 520))
					btn.ZIndex = 25
				end
			end
		end)

		local endConn
		endConn = UserInputService.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				if draggingIcon then
					draggingIcon = false
					if moveConn then moveConn:Disconnect() end
					if endConn then endConn:Disconnect() end
					if movedEnough and btn.Parent then
						local newCol = math.clamp(math.floor((btn.Position.X.Offset + 46) / 92), 0, 10)
						local newRow = math.clamp(math.floor((btn.Position.Y.Offset + 44) / 88), 0, 5)
						-- Если перетащили прямо на Корзину (0, 1) — отправляем ярлык в Корзину!
						if newCol == 0 and newRow == 1 and sc.id ~= "sc_recycle" and sc.id ~= "sc_computer" then
							self.fs:moveShortcutToRecycleBin(sc.id)
						else
							sc.gridCol = newCol
							sc.gridRow = newRow
							self:refreshDesktopIcons()
						end
					end
				end
			end
		end)

		btn.Activated:Connect(function()
			if movedEnough then
				return
			end
			SoundFX.playClick()
			self:closePopups()
			if sc.encryptedSuffix then
				self.callbacks.launchApp("wannacry")
			else
				self.callbacks.launchApp(sc.appId, sc.arg)
			end
		end)
	end
end

-- Панель задач с закреплением, группировкой окон и всплывающим превью Aero Peek (#2)
function DesktopShell:refreshTaskbar()
	for _, ch in ipairs(self.taskItemsFrame:GetChildren()) do
		ch:Destroy()
	end

	-- Собираем упорядоченный список групп приложений (сначала закреплённые, затем запущенные незакреплённые)
	local groupsOrder = {}
	local groupMap = {}

	for _, pinnedId in ipairs(self.fs.pinnedApps) do
		local meta = self:_findAppMeta(pinnedId)
		groupMap[pinnedId] = {
			appId = pinnedId,
			title = meta.title,
			iconType = meta.iconType,
			pinned = true,
			windows = {},
		}
		table.insert(groupsOrder, pinnedId)
	end

	for _, w in ipairs(self.wm:getOpenWindows()) do
		if not groupMap[w.appId] then
			groupMap[w.appId] = {
				appId = w.appId,
				title = w.title,
				iconType = w.iconType,
				pinned = false,
				windows = {},
			}
			table.insert(groupsOrder, w.appId)
		end
		table.insert(groupMap[w.appId].windows, w)
	end

	local xPos = 0
	for _, appId in ipairs(groupsOrder) do
		local grp = groupMap[appId]
		local winCount = #grp.windows
		local hasActive = false
		for _, w in ipairs(grp.windows) do
			if self.wm.activeWindowId == w.id and not w.minimized then
				hasActive = true
				break
			end
		end

		local itemW = (winCount > 0 and not self.fs.taskbarSmallIcons) and 138 or 44
		local tb = Instance.new("TextButton")
		tb.Size = UDim2.new(0, itemW, 1, 0)
		tb.Position = UDim2.fromOffset(xPos, 0)
		tb.BackgroundColor3 = hasActive and Color3.fromRGB(122, 186, 248) or Color3.fromRGB(58, 96, 142)
		tb.BackgroundTransparency = (winCount == 0) and 0.78 or (hasActive and 0.24 or 0.48)
		tb.BorderSizePixel = 0
		tb.AutoButtonColor = false
		tb.Text = ""
		tb.ZIndex = 92
		tb.Parent = self.taskItemsFrame
		UIHelpers.addCorner(tb, 4)
		if winCount > 0 then
			UIHelpers.addStroke(tb, hasActive and Color3.fromRGB(206, 236, 255) or Color3.fromRGB(118, 156, 198), 1, 0.25)
		end

		-- Индикатор нескольких сгруппированных окон справа у кнопки
		if winCount >= 2 then
			local stackEdge = Instance.new("Frame")
			stackEdge.Size = UDim2.new(0, 4, 1, -4)
			stackEdge.Position = UDim2.new(1, -4, 0, 2)
			stackEdge.BackgroundColor3 = Color3.fromRGB(196, 228, 255)
			stackEdge.BackgroundTransparency = 0.35
			stackEdge.BorderSizePixel = 0
			stackEdge.ZIndex = 93
			stackEdge.Parent = tb
			UIHelpers.addCorner(stackEdge, 2)
		end

		local icOffset = (itemW <= 48) and UDim2.fromScale(0.5, 0.5) or UDim2.new(0, 18, 0.5, 0)
		UIHelpers.createAppIcon(tb, grp.iconType, UDim2.fromOffset(22, 22), icOffset, Vector2.new(0.5, 0.5)).ZIndex = 93

		if itemW > 48 then
			local tl = Instance.new("TextLabel")
			tl.Size = UDim2.new(1, -38, 1, 0)
			tl.Position = UDim2.fromOffset(33, 0)
			tl.BackgroundTransparency = 1
			tl.Text = (winCount > 1 and ("(" .. tostring(winCount) .. ") ") or "") .. grp.windows[1].title
			tl.TextXAlignment = Enum.TextXAlignment.Left
			tl.TextTruncate = Enum.TextTruncate.AtEnd
			tl.TextColor3 = Color3.fromRGB(246, 250, 255)
			tl.Font = Enum.Font.SourceSans
			tl.TextSize = 13
			tl.ZIndex = 93
			tl.Parent = tb
		end

		-- Наведение показывает превью окна Aero Peek (#2)
		tb.MouseEnter:Connect(function()
			if winCount > 0 then
				self:_showTaskbarPreview(grp, 92 + xPos)
			end
		end)
		tb.MouseLeave:Connect(function()
			task.delay(0.18, function()
				if not self.thumbPopupHovered and self.thumbPopup then
					self.thumbPopup.Visible = false
				end
			end)
		end)

		-- ПКМ закрепляет / открепляет программу на панели задач
		tb.MouseButton2Click:Connect(function()
			SoundFX.playClick()
			local nowPinned = self.fs:togglePinApp(grp.appId)
			self:showBalloon(
				"Панель задач Windows",
				nowPinned and ("Программа «" .. grp.title .. "» закреплена.") or ("Программа «" .. grp.title .. "» откреплена.")
			)
		end)

		tb.Activated:Connect(function()
			SoundFX.playClick()
			self:closePopups()
			if winCount == 0 then
				self.callbacks.launchApp(grp.appId)
			else
				local topWin = grp.windows[#grp.windows]
				if self.wm.activeWindowId == topWin.id and not topWin.minimized then
					self.wm:minimizeWindow(topWin.id)
				else
					self.wm:focusWindow(topWin.id)
				end
			end
		end)

		xPos += itemW + 5
	end
end

function DesktopShell:_showTaskbarPreview(grp: any, targetX: number)
	local pop = self.thumbPopup
	if not pop then
		return
	end
	for _, ch in ipairs(pop:GetChildren()) do
		if not ch:IsA("UICorner") and not ch:IsA("UIStroke") and ch.Name ~= "DwmShadow" then
			ch:Destroy()
		end
	end
	local count = #grp.windows
	local cardW = 190
	pop.Size = UDim2.fromOffset(count * cardW + 12, 124)
	pop.Position = UDim2.new(0, math.clamp(targetX - 24, 8, 860), 1, -168)
	pop.Visible = true

	for i, w in ipairs(grp.windows) do
		local c = Instance.new("TextButton")
		c.Size = UDim2.fromOffset(cardW - 8, 112)
		c.Position = UDim2.fromOffset(6 + (i - 1) * cardW, 6)
		c.BackgroundColor3 = Color3.fromRGB(36, 72, 114)
		c.BackgroundTransparency = 0.25
		c.BorderSizePixel = 0
		c.Text = ""
		c.ZIndex = 136
		c.Parent = pop
		UIHelpers.addCorner(c, 4)

		local t = Instance.new("TextLabel")
		t.Size = UDim2.new(1, -30, 0, 20)
		t.Position = UDim2.fromOffset(6, 2)
		t.BackgroundTransparency = 1
		t.Text = w.title
		t.TextXAlignment = Enum.TextXAlignment.Left
		t.TextTruncate = Enum.TextTruncate.AtEnd
		t.TextColor3 = Color3.fromRGB(244, 250, 255)
		t.Font = Enum.Font.SourceSansSemibold
		t.TextSize = 13
		t.ZIndex = 137
		t.Parent = c

		local xClose = Instance.new("TextButton")
		xClose.Size = UDim2.fromOffset(20, 18)
		xClose.Position = UDim2.new(1, -22, 0, 2)
		xClose.BackgroundColor3 = Color3.fromRGB(198, 52, 42)
		xClose.BorderSizePixel = 0
		xClose.Text = "X"
		xClose.TextColor3 = Color3.fromRGB(255, 255, 255)
		xClose.Font = Enum.Font.GothamBold
		xClose.TextSize = 10
		xClose.ZIndex = 138
		xClose.Parent = c
		UIHelpers.addCorner(xClose, 2)
		xClose.Activated:Connect(function()
			SoundFX.playClick()
			pop.Visible = false
			self.wm:closeWindow(w.id)
		end)

		local miniStage = Instance.new("Frame")
		miniStage.Size = UDim2.new(1, -12, 0, 78)
		miniStage.Position = UDim2.fromOffset(6, 26)
		miniStage.BackgroundColor3 = Color3.fromRGB(240, 246, 252)
		miniStage.BorderSizePixel = 0
		miniStage.ZIndex = 137
		miniStage.Parent = c
		UIHelpers.addCorner(miniStage, 3)

		UIHelpers.createAppIcon(miniStage, w.iconType, UDim2.fromOffset(38, 38), UDim2.fromScale(0.5, 0.44), Vector2.new(0.5, 0.5)).ZIndex = 138

		local sub = Instance.new("TextLabel")
		sub.Size = UDim2.new(1, -8, 0, 16)
		sub.Position = UDim2.new(0, 4, 1, -18)
		sub.BackgroundTransparency = 1
		sub.Text = w.processName
		sub.TextColor3 = Color3.fromRGB(72, 92, 118)
		sub.Font = Enum.Font.SourceSans
		sub.TextSize = 12
		sub.ZIndex = 138
		sub.Parent = miniStage

		c.Activated:Connect(function()
			SoundFX.playClick()
			pop.Visible = false
			self.wm:focusWindow(w.id)
		end)
	end
end

-- Экранные заставки Windows 7: Пузыри, Ленты и Объёмный текст (#14, #80)
function DesktopShell:_buildScreensaverLayer()
	local ss = Instance.new("TextButton")
	ss.Name = "ScreensaverOverlay"
	ss.Size = UDim2.fromScale(1, 1)
	ss.BackgroundColor3 = Color3.fromRGB(4, 8, 16)
	ss.BackgroundTransparency = 0.08
	ss.BorderSizePixel = 0
	ss.Text = ""
	ss.AutoButtonColor = false
	ss.Visible = false
	ss.ZIndex = 205
	ss.Parent = self.container
	self.screensaverLayer = ss

	ss.Activated:Connect(function()
		self:_stopScreensaver()
	end)
end

function DesktopShell:startScreensaver()
	if not self.screensaverLayer then
		return
	end
	self._screensaverActive = true
	for _, ch in ipairs(self.screensaverLayer:GetChildren()) do
		ch:Destroy()
	end
	local mode = self.fs.screensaverId or "Bubbles"
	self.screensaverLayer.BackgroundTransparency = (mode == "Bubbles") and 0.45 or 0.04
	self.screensaverLayer.Visible = true

	task.spawn(function()
		local items = {}
		if mode == "Bubbles" then
			local cols = {
				Color3.fromRGB(98, 206, 255),
				Color3.fromRGB(255, 136, 196),
				Color3.fromRGB(132, 246, 168),
				Color3.fromRGB(255, 218, 98),
			}
			for i = 1, 10 do
				local b = Instance.new("Frame")
				b.Size = UDim2.fromOffset(68, 68)
				b.Position = UDim2.fromScale(0.08 * i, 0.15 + (i % 4) * 0.18)
				b.BackgroundColor3 = cols[(i % #cols) + 1]
				b.BackgroundTransparency = 0.56
				b.BorderSizePixel = 0
				b.ZIndex = 206
				b.Parent = self.screensaverLayer
				UIHelpers.addCorner(b, 999)
				UIHelpers.addStroke(b, Color3.fromRGB(255, 255, 255), 1.6, 0.25)
				table.insert(items, { frame = b, vx = (i % 2 == 0 and 0.008 or -0.007), vy = (i % 3 == 0 and 0.009 or -0.008) })
			end
		elseif mode == "Ribbons" then
			for i = 1, 6 do
				local r = Instance.new("Frame")
				r.Size = UDim2.fromOffset(480, 6)
				r.Position = UDim2.fromScale(0.5, 0.14 * i)
				r.AnchorPoint = Vector2.new(0.5, 0.5)
				r.BackgroundColor3 = Color3.fromHSV((i * 0.16) % 1, 0.75, 1)
				r.BackgroundTransparency = 0.25
				r.BorderSizePixel = 0
				r.ZIndex = 206
				r.Parent = self.screensaverLayer
				UIHelpers.addCorner(r, 99)
				table.insert(items, { frame = r, rotSpeed = (i % 2 == 0 and 3.5 or -3.5) })
			end
		else
			local txt = Instance.new("TextLabel")
			txt.Size = UDim2.fromOffset(580, 90)
			txt.Position = UDim2.fromScale(0.5, 0.5)
			txt.AnchorPoint = Vector2.new(0.5, 0.5)
			txt.BackgroundTransparency = 1
			txt.Text = self.fs.screensaverText or "Windows 7 Максимальная"
			txt.TextColor3 = Color3.fromRGB(134, 208, 255)
			txt.TextStrokeColor3 = Color3.fromRGB(24, 62, 128)
			txt.TextStrokeTransparency = 0.15
			txt.Font = Enum.Font.GothamBlack
			txt.TextSize = 38
			txt.ZIndex = 206
			txt.Parent = self.screensaverLayer
			table.insert(items, { frame = txt, vx = 0.006, vy = 0.007, rotSpeed = 1.2 })
		end

		while self._screensaverActive and self.screensaverLayer.Parent do
			for _, it in ipairs(items) do
				if it.vx then
					local nx = it.frame.Position.X.Scale + it.vx
					local ny = it.frame.Position.Y.Scale + it.vy
					if nx < 0.04 or nx > 0.92 then it.vx = -it.vx end
					if ny < 0.06 or ny > 0.88 then it.vy = -it.vy end
					it.frame.Position = UDim2.fromScale(math.clamp(nx, 0.03, 0.93), math.clamp(ny, 0.05, 0.89))
				end
				if it.rotSpeed then
					it.frame.Rotation = (it.frame.Rotation + it.rotSpeed) % 360
				end
			end
			task.wait(0.05)
		end
	end)
end

function DesktopShell:_stopScreensaver()
	self._screensaverActive = false
	self._lastActivityAt = os.clock()
	if self.screensaverLayer then
		self.screensaverLayer.Visible = false
	end
end

function DesktopShell:_spawnChaosPopup(seed: number)
	SoundFX.playWarning()
	local win = self.wm:createWindow({
		id = "chaos_pop_" .. tostring(seed),
		appId = "chaos",
		title = "Системное сообщение Windows #" .. tostring(seed),
		iconType = "warning",
		width = 320,
		height = 148,
		posX = 80 + (seed * 67) % 540,
		posY = 48 + (seed * 53) % 310,
		canMaximize = false,
	})
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -24, 0, 54)
	lbl.Position = UDim2.fromOffset(12, 12)
	lbl.BackgroundTransparency = 1
	lbl.TextWrapped = true
	lbl.Text = "Включён режим «Хаос»! Всплывающие окна атакуют рабочий стол."
	lbl.TextColor3 = Color3.fromRGB(28, 34, 44)
	lbl.Font = Enum.Font.SourceSans
	lbl.TextSize = 15
	lbl.Parent = win.content

	UIHelpers.createAeroButton(win.content, "Остановить режим Хаоса", UDim2.fromOffset(186, 28), UDim2.fromOffset(60, 72), function()
		self.fs.chaosMode = false
		self.wm:closeWindow(win.id)
	end)
end

-- Аутентичный Синий экран смерти BSOD с кодом ошибки и дампом памяти (#15, #99)
function DesktopShell:_buildBSOD()
	local bsod = Instance.new("Frame")
	bsod.Name = "BSODScreen"
	bsod.Size = UDim2.fromScale(1, 1)
	bsod.BackgroundColor3 = Color3.fromRGB(0, 0, 170)
	bsod.BorderSizePixel = 0
	bsod.Visible = false
	bsod.ZIndex = 220
	bsod.Active = true
	bsod.Parent = self.container
	self.bsodFrame = bsod

	local txt = Instance.new("TextLabel")
	txt.Size = UDim2.new(1, -64, 1, -64)
	txt.Position = UDim2.fromOffset(32, 28)
	txt.BackgroundTransparency = 1
	txt.TextWrapped = true
	txt.TextXAlignment = Enum.TextXAlignment.Left
	txt.TextYAlignment = Enum.TextYAlignment.Top
	txt.TextColor3 = Color3.fromRGB(255, 255, 255)
	txt.Font = Enum.Font.RobotoMono
	txt.TextSize = 16
	txt.ZIndex = 221
	txt.Parent = bsod
	self.bsodLabel = txt
end

function DesktopShell:triggerBSOD(errorCodeName: string?, isJokeFake: boolean?)
	SoundFX.playError()
	self.fs:unlockAchievement("bsod_crash")
	local stopName = errorCodeName or "CRITICAL_OBJECT_TERMINATION"
	self.bsodFrame.Visible = true
	task.spawn(function()
		for dump = 10, 100, 30 do
			self.bsodLabel.Text = string.format(
				"A problem has been detected and Windows has been shut down to prevent damage\nto your computer.\n\n%s\n\nIf this is the first time you've seen this Stop error screen,\nrestart your computer. If this screen appears again, follow\nthese steps:\n\nCheck to make sure any new hardware or software is properly installed.\nIf problems continue, use System Restore in Control Panel.\n\nTechnical information:\n\n*** STOP: 0x000000F4 (0x00000003, 0x8674D590, 0x8674D704, 0x805FA7A8)\n\nCollecting data for crash dump ...\nInitializing disk for crash dump ...\nBeginning dump of physical memory.\nDumping physical memory to disk: %d",
				stopName,
				dump
			)
			task.wait(0.42)
		end
		task.wait(0.55)
		self.bsodFrame.Visible = false
		if not isJokeFake then
			self.callbacks.onReboot()
		end
	end)
end

return DesktopShell
