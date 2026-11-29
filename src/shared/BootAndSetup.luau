--!nonstrict
-- Полный цикл запуска BIOS -> Загрузка файлов -> Установка Windows 7 -> OOBE -> Добро пожаловать
-- В точности повторяет экраны установки Windows 7 (язык, тип установки, разделы C:/D:/E:, распаковка, профиль)

local UIHelpers = require(script.Parent.UIHelpers)
local Config = require(script.Parent.Config)
local SoundFX = require(script.Parent.SoundFX)

local BootAndSetup = {}
BootAndSetup.__index = BootAndSetup

function BootAndSetup.new(rootLayer: Frame, fs: any, onBootComplete: () -> ())
	local self = setmetatable({}, BootAndSetup)
	self.rootLayer = rootLayer
	self.fs = fs
	self.onBootComplete = onBootComplete
	self._activeToken = 0
	return self
end

function BootAndSetup:_clear()
	for _, child in ipairs(self.rootLayer:GetChildren()) do
		child:Destroy()
	end
end

-- Быстрый перезапуск уже установленной ОС (без мастера установки)
function BootAndSetup:startNormalBoot()
	self._activeToken += 1
	local token = self._activeToken
	self.rootLayer.Visible = true
	self:_clear()

	local bg = Instance.new("Frame")
	bg.Size = UDim2.fromScale(1, 1)
	bg.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	bg.BorderSizePixel = 0
	bg.Parent = self.rootLayer

	self:_renderStartingWindowsAnimation(bg, "Запуск Windows", function()
		if self._activeToken ~= token then
			return
		end
		if (self.fs.password and #self.fs.password > 0) or (self.fs.users and #self.fs.users > 1) then
			self:showLogonScreen(false)
		else
			self:_showWelcomeScreen(token)
		end
	end)
end

-- Полная установка с нуля (или переустановка с установочного DVD Windows 7)
function BootAndSetup:startFullSetup(fastTestMode: boolean?)
	self._activeToken += 1
	local token = self._activeToken
	self.rootLayer.Visible = true
	self:_clear()

	if fastTestMode then
		self.fs.osInstalled = true
		self.rootLayer.Visible = false
		self.onBootComplete()
		return
	end

	-- Этап 0: Чёрный экран загрузки с DVD ("Windows is loading files...")
	local black = Instance.new("Frame")
	black.Size = UDim2.fromScale(1, 1)
	black.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	black.BorderSizePixel = 0
	black.Parent = self.rootLayer

	local dvdText = Instance.new("TextLabel")
	dvdText.Size = UDim2.new(1, -40, 0, 28)
	dvdText.Position = UDim2.fromOffset(20, 48)
	dvdText.BackgroundTransparency = 1
	dvdText.Text = "Press any key to boot from CD or DVD... [DVD-ROM: Windows_7_Ultimate_SP1_RU.iso]"
	dvdText.TextXAlignment = Enum.TextXAlignment.Left
	dvdText.TextColor3 = Color3.fromRGB(215, 215, 215)
	dvdText.Font = Enum.Font.RobotoMono
	dvdText.TextSize = 15
	dvdText.Parent = black

	local loadTitle = Instance.new("TextLabel")
	loadTitle.Size = UDim2.new(1, 0, 0, 30)
	loadTitle.Position = UDim2.new(0, 0, 1, -92)
	loadTitle.BackgroundTransparency = 1
	loadTitle.Text = "Windows загружает файлы..."
	loadTitle.TextColor3 = Color3.fromRGB(238, 238, 238)
	loadTitle.Font = Enum.Font.SourceSans
	loadTitle.TextSize = 20
	loadTitle.Parent = black

	local barBg = Instance.new("Frame")
	barBg.Size = UDim2.new(0.66, 0, 0, 16)
	barBg.Position = UDim2.new(0.17, 0, 1, -54)
	barBg.BackgroundColor3 = Color3.fromRGB(48, 48, 48)
	barBg.BorderSizePixel = 0
	barBg.Parent = black

	local barFill = Instance.new("Frame")
	barFill.Size = UDim2.fromScale(0.05, 1)
	barFill.BackgroundColor3 = Color3.fromRGB(228, 228, 228)
	barFill.BorderSizePixel = 0
	barFill.Parent = barBg

	-- Кнопка быстрого перехода к рабочему столу в углу
	local skipBtn = UIHelpers.createAeroButton(
		black,
		"Пропустить установку -> Рабочий стол",
		UDim2.fromOffset(260, 26),
		UDim2.new(1, -276, 0, 44),
		function()
			if self._activeToken ~= token then
				return
			end
			self._activeToken += 1
			self.fs.osInstalled = true
			self.rootLayer.Visible = false
			SoundFX.playStartupChord()
			self.onBootComplete()
		end
	)
	skipBtn.ZIndex = 20

	task.spawn(function()
		for step = 1, 12 do
			if self._activeToken ~= token then
				return
			end
			barFill.Size = UDim2.fromScale(step / 12, 1)
			task.wait(0.08)
		end
		if self._activeToken ~= token then
			return
		end
		black:Destroy()

		local bootBg = Instance.new("Frame")
		bootBg.Size = UDim2.fromScale(1, 1)
		bootBg.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
		bootBg.BorderSizePixel = 0
		bootBg.Parent = self.rootLayer

		self:_renderStartingWindowsAnimation(bootBg, "Запуск Windows", function()
			if self._activeToken ~= token then
				return
			end
			self:_showLanguageStep(token)
		end)
	end)
end

-- Анимация 4 светящихся сфер "Запуск Windows"
function BootAndSetup:_renderStartingWindowsAnimation(parent: Frame, caption: string, onDone: () -> ())
	local center = Instance.new("Frame")
	center.Size = UDim2.fromOffset(180, 180)
	center.Position = UDim2.fromScale(0.5, 0.44)
	center.AnchorPoint = Vector2.new(0.5, 0.5)
	center.BackgroundTransparency = 1
	center.Parent = parent

	local orbSpecs = {
		{ col = Color3.fromRGB(246, 83, 20), sx = 0.1, sy = 0.1, tx = 0.36, ty = 0.36 },
		{ col = Color3.fromRGB(124, 187, 0), sx = 0.9, sy = 0.1, tx = 0.64, ty = 0.38 },
		{ col = Color3.fromRGB(0, 161, 241), sx = 0.1, sy = 0.9, tx = 0.36, ty = 0.64 },
		{ col = Color3.fromRGB(255, 187, 0), sx = 0.9, sy = 0.9, tx = 0.64, ty = 0.66 },
	}
	local orbs = {}
	for _, s in ipairs(orbSpecs) do
		local orb = Instance.new("Frame")
		orb.Size = UDim2.fromOffset(30, 30)
		orb.AnchorPoint = Vector2.new(0.5, 0.5)
		orb.Position = UDim2.fromScale(s.sx, s.sy)
		orb.BackgroundColor3 = s.col
		orb.BorderSizePixel = 0
		orb.Parent = center
		UIHelpers.addCorner(orb, 999)
		table.insert(orbs, { frame = orb, spec = s })
	end

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, 0, 0, 34)
	lbl.Position = UDim2.fromScale(0, 0.64)
	lbl.BackgroundTransparency = 1
	lbl.Text = caption
	lbl.TextColor3 = Color3.fromRGB(235, 240, 248)
	lbl.Font = Enum.Font.SourceSans
	lbl.TextSize = 24
	lbl.Parent = parent

	local copy = Instance.new("TextLabel")
	copy.Size = UDim2.new(1, 0, 0, 22)
	copy.Position = UDim2.new(0, 0, 1, -34)
	copy.BackgroundTransparency = 1
	copy.Text = "© Корпорация Майкрософт"
	copy.TextColor3 = Color3.fromRGB(130, 136, 148)
	copy.Font = Enum.Font.SourceSans
	copy.TextSize = 14
	copy.Parent = parent

	task.spawn(function()
		local totalSteps = 18
		for i = 1, totalSteps do
			if not parent.Parent then
				return
			end
			local t = i / totalSteps
			local angle = (1 - t) * math.pi * 1.3
			for idx, item in ipairs(orbs) do
				local baseAngle = angle + (idx - 1) * (math.pi * 0.5)
				local radius = (1 - t) * 0.38
				local cx = 0.5 + math.cos(baseAngle) * radius
				local cy = 0.5 + math.sin(baseAngle) * radius
				local fx = cx * (1 - t) + item.spec.tx * t
				local fy = cy * (1 - t) + item.spec.ty * t
				item.frame.Position = UDim2.fromScale(fx, fy)
				item.frame.Size = UDim2.fromOffset(26 + t * 14, 26 + t * 14)
				if t > 0.75 then
					item.frame.Rotation = -9
				end
			end
			task.wait(0.055)
		end
		task.wait(0.25)
		onDone()
	end)
end

-- Создаёт голубой фон установщика Windows 7 и окно "Установка Windows"
function BootAndSetup:_createSetupBackdrop(token: number, showBottomProgress: number?)
	self:_clear()

	local backdrop = Instance.new("Frame")
	backdrop.Name = "SetupBackdrop"
	backdrop.Size = UDim2.fromScale(1, 1)
	backdrop.BackgroundColor3 = Color3.fromRGB(14, 86, 174)
	backdrop.BorderSizePixel = 0
	backdrop.Parent = self.rootLayer
	UIHelpers.addGradient(
		backdrop,
		Color3.fromRGB(8, 48, 118),
		Color3.fromRGB(78, 198, 245),
		128,
		Color3.fromRGB(20, 114, 198)
	)

	-- Световые дуги в стиле фона установщика Windows 7
	for i = 1, 3 do
		local streak = Instance.new("Frame")
		streak.Size = UDim2.new(0.95, 0, 0, 2)
		streak.Position = UDim2.fromScale(0.05, 0.18 + i * 0.21)
		streak.Rotation = -12 + i * 7
		streak.BackgroundColor3 = Color3.fromRGB(190, 242, 255)
		streak.BackgroundTransparency = 0.78
		streak.BorderSizePixel = 0
		streak.Parent = backdrop
	end

	-- Быстрый пропуск установки (в правом верхнем углу)
	local quickSkip = UIHelpers.createAeroButton(
		backdrop,
		"Пропустить установку",
		UDim2.fromOffset(175, 25),
		UDim2.new(1, -188, 0, 42),
		function()
			if self._activeToken ~= token then
				return
			end
			self._activeToken += 1
			self.fs.osInstalled = true
			self.rootLayer.Visible = false
			SoundFX.playStartupChord()
			self.onBootComplete()
		end
	)
	quickSkip.ZIndex = 30

	-- Нижняя полоса этапов установки (как на скриншоте imagesв.png)
	if showBottomProgress then
		local progBar = Instance.new("Frame")
		progBar.Size = UDim2.new(1, 0, 0, 54)
		progBar.Position = UDim2.new(0, 0, 1, -54)
		progBar.BackgroundColor3 = Color3.fromRGB(12, 74, 146)
		progBar.BackgroundTransparency = 0.25
		progBar.BorderSizePixel = 0
		progBar.Parent = backdrop

		local track = Instance.new("Frame")
		track.Size = UDim2.new(1, 0, 0, 8)
		track.Position = UDim2.fromOffset(0, 0)
		track.BackgroundColor3 = Color3.fromRGB(165, 192, 218)
		track.BorderSizePixel = 0
		track.Parent = progBar

		local greenFill = Instance.new("Frame")
		greenFill.Name = "StageFill"
		greenFill.Size = UDim2.fromScale(showBottomProgress, 1)
		greenFill.BackgroundColor3 = Color3.fromRGB(72, 208, 92)
		greenFill.BorderSizePixel = 0
		greenFill.Parent = track
		UIHelpers.addGradient(greenFill, Color3.fromRGB(152, 244, 142), Color3.fromRGB(36, 174, 58), 90)

		local s1 = Instance.new("TextLabel")
		s1.Size = UDim2.fromOffset(250, 36)
		s1.Position = UDim2.fromOffset(16, 12)
		s1.BackgroundTransparency = 1
		s1.Text = "1  Сбор информации"
		s1.TextXAlignment = Enum.TextXAlignment.Left
		s1.TextColor3 = Color3.fromRGB(240, 248, 255)
		s1.Font = (showBottomProgress < 0.35) and Enum.Font.SourceSansBold or Enum.Font.SourceSans
		s1.TextSize = 18
		s1.Parent = progBar

		local s2 = Instance.new("TextLabel")
		s2.Size = UDim2.fromOffset(260, 36)
		s2.Position = UDim2.fromOffset(275, 12)
		s2.BackgroundTransparency = 1
		s2.Text = "2  Установка Windows"
		s2.TextXAlignment = Enum.TextXAlignment.Left
		s2.TextColor3 = Color3.fromRGB(240, 248, 255)
		s2.Font = (showBottomProgress >= 0.35) and Enum.Font.SourceSansBold or Enum.Font.SourceSans
		s2.TextSize = 18
		s2.Parent = progBar
	end

	-- Центральное окно Aero "Установка Windows"
	local win = Instance.new("Frame")
	win.Name = "SetupWindow"
	win.Size = UDim2.fromOffset(640, 435)
	win.Position = UDim2.fromScale(0.5, 0.48)
	win.AnchorPoint = Vector2.new(0.5, 0.5)
	win.BackgroundColor3 = Color3.fromRGB(132, 176, 224)
	win.BackgroundTransparency = 0.14
	win.BorderSizePixel = 0
	win.Parent = backdrop
	UIHelpers.addCorner(win, 6)
	UIHelpers.addStroke(win, Color3.fromRGB(32, 58, 96), 1.5)

	local titleLbl = Instance.new("TextLabel")
	titleLbl.Size = UDim2.new(1, -100, 0, 26)
	titleLbl.Position = UDim2.fromOffset(42, 3)
	titleLbl.BackgroundTransparency = 1
	titleLbl.Text = "Установка Windows"
	titleLbl.TextXAlignment = Enum.TextXAlignment.Left
	titleLbl.TextColor3 = Color3.fromRGB(16, 28, 48)
	titleLbl.TextStrokeColor3 = Color3.fromRGB(235, 246, 255)
	titleLbl.TextStrokeTransparency = 0.4
	titleLbl.Font = Enum.Font.SourceSansSemibold
	titleLbl.TextSize = 15
	titleLbl.Parent = win

	local closeX = Instance.new("TextButton")
	closeX.Size = UDim2.fromOffset(38, 19)
	closeX.Position = UDim2.new(1, -45, 0, 4)
	closeX.BackgroundColor3 = Color3.fromRGB(198, 72, 62)
	closeX.BorderSizePixel = 0
	closeX.Text = "X"
	closeX.TextColor3 = Color3.fromRGB(255, 255, 255)
	closeX.Font = Enum.Font.GothamBold
	closeX.TextSize = 11
	closeX.Parent = win
	UIHelpers.addCorner(closeX, 3)
	closeX.Activated:Connect(function()
		SoundFX.playError()
	end)

	return backdrop, win
end

-- ЭКРАН 1: Выбор языка (точная копия скриншота im.png)
function BootAndSetup:_showLanguageStep(token: number)
	local _, win = self:_createSetupBackdrop(token, nil)

	local inner = Instance.new("Frame")
	inner.Size = UDim2.new(1, -14, 1, -36)
	inner.Position = UDim2.fromOffset(7, 29)
	inner.BackgroundColor3 = Color3.fromRGB(18, 92, 178)
	inner.BorderSizePixel = 0
	inner.Parent = win
	UIHelpers.addGradient(
		inner,
		Color3.fromRGB(12, 58, 138),
		Color3.fromRGB(64, 176, 232),
		120,
		Color3.fromRGB(24, 108, 194)
	)
	UIHelpers.addStroke(inner, Color3.fromRGB(190, 224, 255), 1)

	UIHelpers.createWin7Flag(inner, UDim2.fromOffset(58, 54), UDim2.new(0.5, 0, 0, 56), Vector2.new(0.5, 0.5))

	local brand = Instance.new("TextLabel")
	brand.Size = UDim2.new(1, 0, 0, 40)
	brand.Position = UDim2.fromOffset(0, 86)
	brand.BackgroundTransparency = 1
	brand.Text = "Windows 7"
	brand.TextColor3 = Color3.fromRGB(255, 255, 255)
	brand.Font = Enum.Font.SourceSansLight
	brand.TextSize = 36
	brand.Parent = inner

	local rows = {
		{ label = "Устанавливаемый язык:", opts = { "Русский (Россия)", "English (United States)" }, y = 152 },
		{ label = "Формат времени и денежных единиц:", opts = { "Русский (Россия)", "Русский (Новосибирск)", "English (United States)" }, y = 190 },
		{ label = "Метод ввода (раскладка клавиатуры):", opts = { "Русская", "США" }, y = 228 },
	}

	for idx, r in ipairs(rows) do
		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.fromOffset(258, 24)
		lbl.Position = UDim2.fromOffset(22, r.y)
		lbl.BackgroundTransparency = 1
		lbl.Text = r.label
		lbl.TextXAlignment = Enum.TextXAlignment.Right
		lbl.TextColor3 = Color3.fromRGB(240, 248, 255)
		lbl.Font = Enum.Font.SourceSans
		lbl.TextSize = 15
		lbl.Parent = inner

		local dd = UIHelpers.createDropdown(
			inner,
			r.opts,
			1,
			UDim2.fromOffset(296, 25),
			UDim2.fromOffset(292, r.y),
			function(val)
				if idx == 1 then
					self.fs.language = val
				end
			end
		)
		dd.ZIndex = 30 - idx * 5
	end

	local hint = Instance.new("TextLabel")
	hint.Size = UDim2.new(1, -60, 0, 24)
	hint.Position = UDim2.fromOffset(30, 286)
	hint.BackgroundTransparency = 1
	hint.Text = "Выберите нужный язык и другие параметры, а затем нажмите кнопку \"Далее\"."
	hint.TextColor3 = Color3.fromRGB(235, 246, 255)
	hint.Font = Enum.Font.SourceSans
	hint.TextSize = 15
	hint.Parent = inner

	local copy = Instance.new("TextLabel")
	copy.Size = UDim2.fromOffset(420, 20)
	copy.Position = UDim2.new(0, 22, 1, -34)
	copy.BackgroundTransparency = 1
	copy.Text = "© Корпорация Майкрософт (Microsoft Corporation), 2013. Все права защищены."
	copy.TextXAlignment = Enum.TextXAlignment.Left
	copy.TextColor3 = Color3.fromRGB(214, 236, 255)
	copy.Font = Enum.Font.SourceSans
	copy.TextSize = 12
	copy.Parent = inner

	UIHelpers.createAeroButton(
		inner,
		"Далее",
		UDim2.fromOffset(88, 26),
		UDim2.new(1, -110, 1, -40),
		function()
			if self._activeToken ~= token then
				return
			end
			self:_showInstallNowStep(token)
		end
	)
end

-- ЭКРАН 1.5: Кнопка "Установить" и Условия лицензии
function BootAndSetup:_showInstallNowStep(token: number)
	local _, win = self:_createSetupBackdrop(token, nil)

	local backBtn = UIHelpers.createAeroButton(win, "←", UDim2.fromOffset(28, 22), UDim2.fromOffset(8, 4), function()
		self:_showLanguageStep(token)
	end)
	backBtn.BackgroundColor3 = Color3.fromRGB(52, 134, 222)
	backBtn.TextColor3 = Color3.fromRGB(255, 255, 255)

	local inner = Instance.new("Frame")
	inner.Size = UDim2.new(1, -14, 1, -36)
	inner.Position = UDim2.fromOffset(7, 29)
	inner.BackgroundColor3 = Color3.fromRGB(18, 92, 178)
	inner.BorderSizePixel = 0
	inner.Parent = win
	UIHelpers.addGradient(inner, Color3.fromRGB(12, 58, 138), Color3.fromRGB(64, 176, 232), 120, Color3.fromRGB(24, 108, 194))

	UIHelpers.createWin7Flag(inner, UDim2.fromOffset(64, 60), UDim2.new(0.5, 0, 0, 82), Vector2.new(0.5, 0.5))

	local brand = Instance.new("TextLabel")
	brand.Size = UDim2.new(1, 0, 0, 44)
	brand.Position = UDim2.fromOffset(0, 118)
	brand.BackgroundTransparency = 1
	brand.Text = "Windows 7"
	brand.TextColor3 = Color3.fromRGB(255, 255, 255)
	brand.Font = Enum.Font.SourceSansLight
	brand.TextSize = 38
	brand.Parent = inner

	local installBtn = UIHelpers.createAeroButton(
		inner,
		"Установить",
		UDim2.fromOffset(186, 42),
		UDim2.new(0.5, -93, 0, 196),
		function()
			if self._activeToken ~= token then
				return
			end
			self:_showLicenseStep(token)
		end
	)
	installBtn.TextSize = 18
	installBtn.Font = Enum.Font.SourceSansSemibold

	local repair = Instance.new("TextLabel")
	repair.Size = UDim2.fromOffset(340, 22)
	repair.Position = UDim2.new(0, 24, 1, -62)
	repair.BackgroundTransparency = 1
	repair.Text = "Сведения перед установкой Windows\nВосстановление системы"
	repair.TextXAlignment = Enum.TextXAlignment.Left
	repair.TextColor3 = Color3.fromRGB(220, 242, 255)
	repair.Font = Enum.Font.SourceSans
	repair.TextSize = 13
	repair.Parent = inner
end

-- Лицензионное соглашение
function BootAndSetup:_showLicenseStep(token: number)
	local _, win = self:_createSetupBackdrop(token, 0.14)

	local backBtn = UIHelpers.createAeroButton(win, "←", UDim2.fromOffset(28, 22), UDim2.fromOffset(8, 4), function()
		self:_showInstallNowStep(token)
	end)

	local inner = Instance.new("Frame")
	inner.Size = UDim2.new(1, -14, 1, -36)
	inner.Position = UDim2.fromOffset(7, 29)
	inner.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	inner.BorderSizePixel = 0
	inner.Parent = win

	local header = Instance.new("TextLabel")
	header.Size = UDim2.new(1, -56, 0, 32)
	header.Position = UDim2.fromOffset(28, 18)
	header.BackgroundTransparency = 1
	header.Text = "Ознакомьтесь с условиями лицензии"
	header.TextXAlignment = Enum.TextXAlignment.Left
	header.TextColor3 = Color3.fromRGB(0, 51, 153)
	header.Font = Enum.Font.SourceSans
	header.TextSize = 21
	header.Parent = inner

	local box = Instance.new("ScrollingFrame")
	box.Size = UDim2.new(1, -56, 0, 232)
	box.Position = UDim2.fromOffset(28, 56)
	box.BackgroundColor3 = Color3.fromRGB(250, 252, 255)
	box.BorderSizePixel = 0
	box.CanvasSize = UDim2.new(0, 0, 0, 340)
	box.ScrollBarThickness = 10
	box.Parent = inner
	UIHelpers.addStroke(box, Color3.fromRGB(160, 175, 192), 1)

	local licTxt = Instance.new("TextLabel")
	licTxt.Size = UDim2.new(1, -24, 0, 320)
	licTxt.Position = UDim2.fromOffset(10, 8)
	licTxt.BackgroundTransparency = 1
	licTxt.TextWrapped = true
	licTxt.TextXAlignment = Enum.TextXAlignment.Left
	licTxt.TextYAlignment = Enum.TextYAlignment.Top
	licTxt.TextColor3 = Color3.fromRGB(32, 36, 44)
	licTxt.Font = Enum.Font.SourceSans
	licTxt.TextSize = 15
	licTxt.Text = "УСЛОВИЯ ЛИЦЕНЗИОННОГО СОГЛАШЕНИЯ СИМУЛЯТОРА WINDOWS 7 (ROBLOX EDITION)\n\n1. ОБЩИЕ ПОЛОЖЕНИЯ\nДанная операционная система является интерактивным игровым симулятором Windows 7 Максимальная (SP1) внутри Roblox.\n\n2. ВОЗМОЖНОСТИ СИМУЛЯТОРА\n- Полная среда рабочего стола Aero Glass, меню «Пуск», Калькулятор, Paint, Блокнот, Проводник и Командная строка.\n- Полноценный браузер Internet Explorer со скачиванием игр (Subloxy Serf 3D, ROBLOX 2012, Flash-игры).\n- Внимание: все вирусы/шифровальщики в игре (включая Wana Decrypt0r 2.0 с сайта «бесплатных робуксов») являются на 100% НЕНАСТОЯЩИМИ игровыми декорациями и никак не влияют на ваш реальный ПК или аккаунт!\n\nНажмите галочку «Я принимаю условия лицензии», чтобы продолжить установку."
	licTxt.Parent = box

	local accepted = true
	local chkBtn = Instance.new("TextButton")
	chkBtn.Size = UDim2.fromOffset(290, 24)
	chkBtn.Position = UDim2.fromOffset(28, 302)
	chkBtn.BackgroundTransparency = 1
	chkBtn.Text = "[X]  Я принимаю условия лицензии"
	chkBtn.TextXAlignment = Enum.TextXAlignment.Left
	chkBtn.TextColor3 = Color3.fromRGB(24, 32, 44)
	chkBtn.Font = Enum.Font.SourceSansSemibold
	chkBtn.TextSize = 16
	chkBtn.Parent = inner

	local footer = Instance.new("Frame")
	footer.Size = UDim2.new(1, 0, 0, 48)
	footer.Position = UDim2.new(0, 0, 1, -48)
	footer.BackgroundColor3 = Color3.fromRGB(236, 240, 246)
	footer.BorderSizePixel = 0
	footer.Parent = inner

	local nextBtn = UIHelpers.createAeroButton(
		footer,
		"Далее",
		UDim2.fromOffset(88, 26),
		UDim2.new(1, -108, 0.5, -13),
		function()
			if not accepted then
				SoundFX.playError()
				return
			end
			self:_showInstallTypeStep(token)
		end
	)

	chkBtn.Activated:Connect(function()
		SoundFX.playClick()
		accepted = not accepted
		chkBtn.Text = (accepted and "[X]" or "[ ]") .. "  Я принимаю условия лицензии"
		nextBtn.TextTransparency = accepted and 0 or 0.45
	end)
end

-- ЭКРАН 2: Выберите тип установки (точная копия скриншота imagesв.png)
function BootAndSetup:_showInstallTypeStep(token: number)
	local _, win = self:_createSetupBackdrop(token, 0.24)

	local backBtn = UIHelpers.createAeroButton(win, "←", UDim2.fromOffset(28, 22), UDim2.fromOffset(8, 4), function()
		self:_showLicenseStep(token)
	end)
	backBtn.BackgroundColor3 = Color3.fromRGB(48, 128, 218)

	local inner = Instance.new("Frame")
	inner.Size = UDim2.new(1, -14, 1, -36)
	inner.Position = UDim2.fromOffset(7, 29)
	inner.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	inner.BorderSizePixel = 0
	inner.Parent = win

	local header = Instance.new("TextLabel")
	header.Size = UDim2.new(1, -60, 0, 32)
	header.Position = UDim2.fromOffset(34, 18)
	header.BackgroundTransparency = 1
	header.Text = "Выберите тип установки."
	header.TextXAlignment = Enum.TextXAlignment.Left
	header.TextColor3 = Color3.fromRGB(0, 51, 153)
	header.Font = Enum.Font.SourceSans
	header.TextSize = 21
	header.Parent = inner

	local noticeLbl = Instance.new("TextLabel")
	noticeLbl.Size = UDim2.new(1, -68, 0, 24)
	noticeLbl.Position = UDim2.fromOffset(34, 316)
	noticeLbl.BackgroundTransparency = 1
	noticeLbl.Text = "Помощь в принятии решения"
	noticeLbl.TextXAlignment = Enum.TextXAlignment.Left
	noticeLbl.TextColor3 = Color3.fromRGB(0, 102, 204)
	noticeLbl.Font = Enum.Font.SourceSans
	noticeLbl.TextSize = 15
	noticeLbl.Parent = inner

	local function makeTypeCard(yPos: number, iconType: string, titleText: string, bodyText: string, highlightRed: boolean, onCardClick: () -> ())
		local card = Instance.new("TextButton")
		card.Size = UDim2.new(1, -68, 0, 114)
		card.Position = UDim2.fromOffset(34, yPos)
		card.BackgroundColor3 = Color3.fromRGB(248, 252, 255)
		card.AutoButtonColor = false
		card.BorderSizePixel = 0
		card.Text = ""
		card.Parent = inner
		UIHelpers.addCorner(card, 4)
		local stroke = UIHelpers.addStroke(
			card,
			highlightRed and Color3.fromRGB(58, 146, 224) or Color3.fromRGB(196, 208, 222),
			highlightRed and 1.6 or 1
		)

		UIHelpers.createAppIcon(card, iconType, UDim2.fromOffset(44, 44), UDim2.fromOffset(38, 46), Vector2.new(0.5, 0.5))

		local t = Instance.new("TextLabel")
		t.Size = UDim2.new(1, -86, 0, 24)
		t.Position = UDim2.fromOffset(74, 10)
		t.BackgroundTransparency = 1
		t.Text = titleText
		t.TextXAlignment = Enum.TextXAlignment.Left
		t.TextColor3 = Color3.fromRGB(0, 72, 168)
		t.Font = Enum.Font.SourceSansSemibold
		t.TextSize = 17
		t.Parent = card

		local desc = Instance.new("TextLabel")
		desc.Size = UDim2.new(1, -86, 0, 72)
		desc.Position = UDim2.fromOffset(74, 34)
		desc.BackgroundTransparency = 1
		desc.TextWrapped = true
		desc.TextXAlignment = Enum.TextXAlignment.Left
		desc.TextYAlignment = Enum.TextYAlignment.Top
		desc.Text = bodyText
		desc.TextColor3 = Color3.fromRGB(24, 92, 178)
		desc.Font = Enum.Font.SourceSans
		desc.TextSize = 14
		desc.Parent = card

		card.MouseEnter:Connect(function()
			card.BackgroundColor3 = Color3.fromRGB(234, 246, 255)
			stroke.Color = Color3.fromRGB(51, 153, 255)
		end)
		card.MouseLeave:Connect(function()
			card.BackgroundColor3 = Color3.fromRGB(248, 252, 255)
			stroke.Color = highlightRed and Color3.fromRGB(58, 146, 224) or Color3.fromRGB(196, 208, 222)
		end)
		card.Activated:Connect(function()
			SoundFX.playClick()
			onCardClick()
		end)
	end

	makeTypeCard(
		62,
		"update",
		"Обновление",
		"Обновление Windows позволит сохранить файлы, параметры и программы. Эта возможность доступна только в том случае, если запущена существующая версия Windows. Перед обновлением рекомендуется архивировать файлы.",
		false,
		function()
			noticeLbl.Text = "Компьютер запущен с установочного диска. Выберите «Полная установка (дополнительные параметры)» ниже."
			noticeLbl.TextColor3 = Color3.fromRGB(186, 48, 32)
		end
	)

	makeTypeCard(
		188,
		"drive",
		"Полная установка (дополнительные параметры)",
		"Установка новой копии Windows. При этом файлы, параметры и программы не будут сохранены. Изменение в организации дисков и разделов доступно только при запуске компьютера с установочного диска.",
		true,
		function()
			self:_showPartitionStep(token)
		end
	)

	local footer = Instance.new("Frame")
	footer.Size = UDim2.new(1, 0, 0, 44)
	footer.Position = UDim2.new(0, 0, 1, -44)
	footer.BackgroundColor3 = Color3.fromRGB(236, 240, 246)
	footer.BorderSizePixel = 0
	footer.Parent = inner
end

-- ЭКРАН 3: Выберите раздел для установки Windows (точная копия скриншота 311_ustanovkawindows1.png)
function BootAndSetup:_showPartitionStep(token: number)
	local _, win = self:_createSetupBackdrop(token, 0.30)

	local backBtn = UIHelpers.createAeroButton(win, "←", UDim2.fromOffset(28, 22), UDim2.fromOffset(8, 4), function()
		self:_showInstallTypeStep(token)
	end)

	local inner = Instance.new("Frame")
	inner.Size = UDim2.new(1, -14, 1, -36)
	inner.Position = UDim2.fromOffset(7, 29)
	inner.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	inner.BorderSizePixel = 0
	inner.Parent = win

	local header = Instance.new("TextLabel")
	header.Size = UDim2.new(1, -60, 0, 32)
	header.Position = UDim2.fromOffset(34, 18)
	header.BackgroundTransparency = 1
	header.Text = "Выберите раздел для установки Windows"
	header.TextXAlignment = Enum.TextXAlignment.Left
	header.TextColor3 = Color3.fromRGB(0, 51, 153)
	header.Font = Enum.Font.SourceSans
	header.TextSize = 21
	header.Parent = inner

	local tableBox = Instance.new("Frame")
	tableBox.Size = UDim2.new(1, -68, 0, 178)
	tableBox.Position = UDim2.fromOffset(34, 58)
	tableBox.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	tableBox.BorderSizePixel = 0
	tableBox.Parent = inner
	UIHelpers.addStroke(tableBox, Color3.fromRGB(160, 172, 186), 1)

	local colHeader = Instance.new("Frame")
	colHeader.Size = UDim2.new(1, 0, 0, 24)
	colHeader.BackgroundColor3 = Color3.fromRGB(238, 241, 246)
	colHeader.BorderSizePixel = 0
	colHeader.Parent = tableBox
	UIHelpers.addGradient(colHeader, Color3.fromRGB(248, 250, 252), Color3.fromRGB(224, 229, 236), 90)

	local headers = {
		{ text = "Имя", x = 36, w = 230 },
		{ text = "Полный раз...", x = 276, w = 95 },
		{ text = "Свободно", x = 376, w = 88 },
		{ text = "Тип", x = 468, w = 85 },
	}
	for _, h in ipairs(headers) do
		local hl = Instance.new("TextLabel")
		hl.Size = UDim2.fromOffset(h.w, 24)
		hl.Position = UDim2.fromOffset(h.x, 0)
		hl.BackgroundTransparency = 1
		hl.Text = h.text
		hl.TextXAlignment = Enum.TextXAlignment.Left
		hl.TextColor3 = Color3.fromRGB(48, 56, 68)
		hl.Font = Enum.Font.SourceSans
		hl.TextSize = 14
		hl.Parent = colHeader
	end

	local selectedIdx = 1
	local rowsHolder = Instance.new("Frame")
	rowsHolder.Size = UDim2.new(1, -4, 1, -28)
	rowsHolder.Position = UDim2.fromOffset(2, 26)
	rowsHolder.BackgroundTransparency = 1
	rowsHolder.Parent = tableBox

	local statusMsg = Instance.new("TextLabel")
	statusMsg.Size = UDim2.new(1, -68, 0, 20)
	statusMsg.Position = UDim2.fromOffset(34, 304)
	statusMsg.BackgroundTransparency = 1
	statusMsg.Text = "Чтобы изменить разделы, выберите диск и нажмите «Форматировать» или «Далее»."
	statusMsg.TextXAlignment = Enum.TextXAlignment.Left
	statusMsg.TextColor3 = Color3.fromRGB(46, 54, 66)
	statusMsg.Font = Enum.Font.SourceSans
	statusMsg.TextSize = 14
	statusMsg.Parent = inner

	local function rebuildRows()
		for _, ch in ipairs(rowsHolder:GetChildren()) do
			ch:Destroy()
		end
		for idx, part in ipairs(self.fs.partitions) do
			local isSel = (idx == selectedIdx)
			local row = Instance.new("TextButton")
			row.Size = UDim2.new(1, -4, 0, 30)
			row.Position = UDim2.fromOffset(2, (idx - 1) * 32)
			row.BackgroundColor3 = isSel and Color3.fromRGB(194, 228, 255) or Color3.fromRGB(255, 255, 255)
			row.BorderSizePixel = 0
			row.AutoButtonColor = false
			row.Text = ""
			row.Parent = rowsHolder
			if isSel then
				UIHelpers.addCorner(row, 2)
				UIHelpers.addStroke(row, Color3.fromRGB(68, 154, 228), 1)
				UIHelpers.addGradient(row, Color3.fromRGB(224, 242, 255), Color3.fromRGB(178, 218, 252), 90)
			end

			UIHelpers.createAppIcon(row, "drive", UDim2.fromOffset(22, 22), UDim2.fromOffset(18, 15), Vector2.new(0.5, 0.5))

			local cols = {
				{ text = part.label, x = 36, w = 230, align = Enum.TextXAlignment.Left },
				{ text = string.format("%.1f ГБ", part.totalGB), x = 276, w = 85, align = Enum.TextXAlignment.Right },
				{ text = string.format("%.1f ГБ", part.freeGB), x = 376, w = 78, align = Enum.TextXAlignment.Right },
				{ text = part.partType, x = 468, w = 85, align = Enum.TextXAlignment.Left },
			}
			for _, c in ipairs(cols) do
				local cl = Instance.new("TextLabel")
				cl.Size = UDim2.fromOffset(c.w, 30)
				cl.Position = UDim2.fromOffset(c.x, 0)
				cl.BackgroundTransparency = 1
				cl.Text = c.text
				cl.TextXAlignment = c.align
				cl.TextColor3 = Color3.fromRGB(22, 30, 42)
				cl.Font = Enum.Font.SourceSans
				cl.TextSize = 15
				cl.Parent = row
			end

			row.Activated:Connect(function()
				SoundFX.playClick()
				selectedIdx = idx
				rebuildRows()
			end)
		end
	end

	rebuildRows()

	local refreshBtn = Instance.new("TextButton")
	refreshBtn.Size = UDim2.fromOffset(110, 24)
	refreshBtn.Position = UDim2.fromOffset(34, 246)
	refreshBtn.BackgroundTransparency = 1
	refreshBtn.Text = "Обновить"
	refreshBtn.TextXAlignment = Enum.TextXAlignment.Left
	refreshBtn.TextColor3 = Color3.fromRGB(0, 102, 204)
	refreshBtn.Font = Enum.Font.SourceSans
	refreshBtn.TextSize = 15
	refreshBtn.Parent = inner
	refreshBtn.Activated:Connect(function()
		SoundFX.playClick()
		statusMsg.Text = "Список дисков успешно обновлён."
		rebuildRows()
	end)

	local formatBtn = Instance.new("TextButton")
	formatBtn.Size = UDim2.fromOffset(150, 24)
	formatBtn.Position = UDim2.fromOffset(152, 246)
	formatBtn.BackgroundTransparency = 1
	formatBtn.Text = "Форматировать"
	formatBtn.TextXAlignment = Enum.TextXAlignment.Left
	formatBtn.TextColor3 = Color3.fromRGB(0, 102, 204)
	formatBtn.Font = Enum.Font.SourceSans
	formatBtn.TextSize = 15
	formatBtn.Parent = inner
	formatBtn.Activated:Connect(function()
		SoundFX.playClick()
		local part = self.fs.partitions[selectedIdx]
		if part then
			self.fs:formatPartition(part.id)
			statusMsg.Text = "Раздел " .. part.label .. " отформатирован (NTFS)."
			rebuildRows()
		end
	end)

	local loadDrv = Instance.new("TextLabel")
	loadDrv.Size = UDim2.fromOffset(180, 22)
	loadDrv.Position = UDim2.fromOffset(34, 274)
	loadDrv.BackgroundTransparency = 1
	loadDrv.Text = "Загрузка драйвера    Настройка диска"
	loadDrv.TextXAlignment = Enum.TextXAlignment.Left
	loadDrv.TextColor3 = Color3.fromRGB(0, 102, 204)
	loadDrv.Font = Enum.Font.SourceSans
	loadDrv.TextSize = 15
	loadDrv.Parent = inner

	local footer = Instance.new("Frame")
	footer.Size = UDim2.new(1, 0, 0, 48)
	footer.Position = UDim2.new(0, 0, 1, -48)
	footer.BackgroundColor3 = Color3.fromRGB(236, 240, 246)
	footer.BorderSizePixel = 0
	footer.Parent = inner

	UIHelpers.createAeroButton(
		footer,
		"Далее",
		UDim2.fromOffset(88, 26),
		UDim2.new(1, -108, 0.5, -13),
		function()
			local chosen = self.fs.partitions[selectedIdx]
			self.fs:resetForCleanReinstall(chosen and chosen.letter or "C:")
			self:_showInstallingProgressStep(token)
		end
	)
end

-- ЭКРАН 4: Установка Windows (Копирование, Распаковка 0..100%, Компоненты, Обновления, Завершение)
function BootAndSetup:_showInstallingProgressStep(token: number)
	local backdrop, win = self:_createSetupBackdrop(token, 0.45)

	local inner = Instance.new("Frame")
	inner.Size = UDim2.new(1, -14, 1, -36)
	inner.Position = UDim2.fromOffset(7, 29)
	inner.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	inner.BorderSizePixel = 0
	inner.Parent = win

	local header = Instance.new("TextLabel")
	header.Size = UDim2.new(1, -68, 0, 34)
	header.Position = UDim2.fromOffset(38, 24)
	header.BackgroundTransparency = 1
	header.Text = "Установка Windows..."
	header.TextXAlignment = Enum.TextXAlignment.Left
	header.TextColor3 = Color3.fromRGB(0, 51, 153)
	header.Font = Enum.Font.SourceSans
	header.TextSize = 22
	header.Parent = inner

	local sub = Instance.new("TextLabel")
	sub.Size = UDim2.new(1, -68, 0, 38)
	sub.Position = UDim2.fromOffset(38, 60)
	sub.BackgroundTransparency = 1
	sub.TextWrapped = true
	sub.TextXAlignment = Enum.TextXAlignment.Left
	sub.Text = "Это все необходимые сведения. Во время установки экран компьютера может иногда мигать, а компьютер — перезагружаться."
	sub.TextColor3 = Color3.fromRGB(48, 56, 68)
	sub.Font = Enum.Font.SourceSans
	sub.TextSize = 15
	sub.Parent = inner

	local tasks = {
		"Копирование файлов Windows",
		"Распаковка файлов Windows",
		"Установка компонентов",
		"Установка обновлений",
		"Завершение установки",
	}
	local taskLabels = {}
	for i, name in ipairs(tasks) do
		local tl = Instance.new("TextLabel")
		tl.Size = UDim2.new(1, -90, 0, 28)
		tl.Position = UDim2.fromOffset(56, 112 + (i - 1) * 32)
		tl.BackgroundTransparency = 1
		tl.Text = "    " .. name
		tl.TextXAlignment = Enum.TextXAlignment.Left
		tl.TextColor3 = Color3.fromRGB(130, 140, 152)
		tl.Font = Enum.Font.SourceSans
		tl.TextSize = 16
		tl.Parent = inner
		table.insert(taskLabels, tl)
	end

	local rebootBar = Instance.new("Frame")
	rebootBar.Size = UDim2.new(1, -68, 0, 36)
	rebootBar.Position = UDim2.fromOffset(34, 294)
	rebootBar.BackgroundColor3 = Color3.fromRGB(255, 246, 204)
	rebootBar.BorderSizePixel = 0
	rebootBar.Visible = false
	rebootBar.Parent = inner
	UIHelpers.addStroke(rebootBar, Color3.fromRGB(218, 186, 82), 1)

	local rebootTxt = Instance.new("TextLabel")
	rebootTxt.Size = UDim2.new(1, -170, 1, 0)
	rebootTxt.Position = UDim2.fromOffset(12, 0)
	rebootTxt.BackgroundTransparency = 1
	rebootTxt.Text = "Для продолжения требуется перезагрузка Windows..."
	rebootTxt.TextXAlignment = Enum.TextXAlignment.Left
	rebootTxt.TextColor3 = Color3.fromRGB(58, 44, 10)
	rebootTxt.Font = Enum.Font.SourceSans
	rebootTxt.TextSize = 14
	rebootTxt.Parent = rebootBar

	local rebootTriggered = false
	local function proceedToOOBE()
		if rebootTriggered or self._activeToken ~= token then
			return
		end
		rebootTriggered = true
		self:_showOOBEStep(token)
	end

	UIHelpers.createAeroButton(
		rebootBar,
		"Перезагрузить сейчас",
		UDim2.fromOffset(148, 24),
		UDim2.new(1, -156, 0.5, -12),
		proceedToOOBE
	)

	local stageFill = backdrop:FindFirstChild("StageFill", true)

	task.spawn(function()
		local function markActive(idx: number, extra: string?)
			local l = taskLabels[idx]
			l.TextColor3 = Color3.fromRGB(18, 28, 44)
			l.Font = Enum.Font.SourceSansBold
			l.Text = ">  " .. tasks[idx] .. (extra or "")
		end
		local function markDone(idx: number)
			local l = taskLabels[idx]
			l.TextColor3 = Color3.fromRGB(32, 138, 48)
			l.Font = Enum.Font.SourceSansSemibold
			l.Text = "[OK]  " .. tasks[idx]
		end

		markActive(1, " (100%)")
		task.wait(0.35)
		if self._activeToken ~= token then
			return
		end
		markDone(1)

		for pct = 0, 100, 10 do
			if self._activeToken ~= token then
				return
			end
			markActive(2, string.format(" (%d%%)", pct))
			if stageFill and stageFill:IsA("Frame") then
				stageFill.Size = UDim2.fromScale(0.45 + (pct / 100) * 0.35, 1)
			end
			task.wait(0.10)
		end
		markDone(2)

		markActive(3)
		task.wait(0.30)
		if self._activeToken ~= token then
			return
		end
		markDone(3)

		markActive(4)
		if stageFill and stageFill:IsA("Frame") then
			stageFill.Size = UDim2.fromScale(0.90, 1)
		end
		task.wait(0.30)
		if self._activeToken ~= token then
			return
		end
		markDone(4)

		markActive(5)
		if stageFill and stageFill:IsA("Frame") then
			stageFill.Size = UDim2.fromScale(0.98, 1)
		end
		rebootBar.Visible = true
		for sec = 3, 1, -1 do
			if rebootTriggered or self._activeToken ~= token then
				return
			end
			rebootTxt.Text = string.format("Перезагрузка Windows через %d сек...", sec)
			task.wait(0.65)
		end
		proceedToOOBE()
	end)
end

-- ЭКРАН 5: OOBE — Имя пользователя, имя ПК и аватарка Windows 7
function BootAndSetup:_showOOBEStep(token: number)
	local _, win = self:_createSetupBackdrop(token, nil)

	local inner = Instance.new("Frame")
	inner.Size = UDim2.new(1, -14, 1, -36)
	inner.Position = UDim2.fromOffset(7, 29)
	inner.BackgroundColor3 = Color3.fromRGB(16, 88, 174)
	inner.BorderSizePixel = 0
	inner.Parent = win
	UIHelpers.addGradient(inner, Color3.fromRGB(12, 58, 138), Color3.fromRGB(54, 166, 228), 120, Color3.fromRGB(22, 104, 188))

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, -60, 0, 34)
	title.Position = UDim2.fromOffset(30, 22)
	title.BackgroundTransparency = 1
	title.Text = "Настройка Windows — Создание учётной записи"
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.TextColor3 = Color3.fromRGB(255, 255, 255)
	title.Font = Enum.Font.SourceSansLight
	title.TextSize = 25
	title.Parent = inner

	local sub = Instance.new("TextLabel")
	sub.Size = UDim2.new(1, -60, 0, 24)
	sub.Position = UDim2.fromOffset(30, 58)
	sub.BackgroundTransparency = 1
	sub.Text = "Введите имя пользователя (например, Иван) и выберите значок профиля:"
	sub.TextXAlignment = Enum.TextXAlignment.Left
	sub.TextColor3 = Color3.fromRGB(222, 242, 255)
	sub.Font = Enum.Font.SourceSans
	sub.TextSize = 15
	sub.Parent = inner

	local uLbl = Instance.new("TextLabel")
	uLbl.Size = UDim2.fromOffset(220, 24)
	uLbl.Position = UDim2.fromOffset(30, 98)
	uLbl.BackgroundTransparency = 1
	uLbl.Text = "Введите имя пользователя:"
	uLbl.TextXAlignment = Enum.TextXAlignment.Left
	uLbl.TextColor3 = Color3.fromRGB(240, 248, 255)
	uLbl.Font = Enum.Font.SourceSans
	uLbl.TextSize = 15
	uLbl.Parent = inner

	local userBox = Instance.new("TextBox")
	userBox.Size = UDim2.fromOffset(280, 28)
	userBox.Position = UDim2.fromOffset(30, 124)
	userBox.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	userBox.BorderSizePixel = 0
	userBox.ClearTextOnFocus = false
	userBox.Text = self.fs.username
	userBox.TextXAlignment = Enum.TextXAlignment.Left
	userBox.TextColor3 = Color3.fromRGB(20, 26, 36)
	userBox.Font = Enum.Font.SourceSans
	userBox.TextSize = 17
	userBox.Parent = inner
	UIHelpers.addCorner(userBox, 3)
	UIHelpers.addStroke(userBox, Color3.fromRGB(82, 138, 198), 1.5)

	local pcLbl = Instance.new("TextLabel")
	pcLbl.Size = UDim2.fromOffset(260, 24)
	pcLbl.Position = UDim2.fromOffset(330, 98)
	pcLbl.BackgroundTransparency = 1
	pcLbl.Text = "Введите имя компьютера:"
	pcLbl.TextXAlignment = Enum.TextXAlignment.Left
	pcLbl.TextColor3 = Color3.fromRGB(240, 248, 255)
	pcLbl.Font = Enum.Font.SourceSans
	pcLbl.TextSize = 15
	pcLbl.Parent = inner

	local pcBox = Instance.new("TextBox")
	pcBox.Size = UDim2.fromOffset(250, 28)
	pcBox.Position = UDim2.fromOffset(330, 124)
	pcBox.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	pcBox.BorderSizePixel = 0
	pcBox.ClearTextOnFocus = false
	pcBox.Text = self.fs.computerName
	pcBox.TextXAlignment = Enum.TextXAlignment.Left
	pcBox.TextColor3 = Color3.fromRGB(20, 26, 36)
	pcBox.Font = Enum.Font.SourceSans
	pcBox.TextSize = 17
	pcBox.Parent = inner
	UIHelpers.addCorner(pcBox, 3)
	UIHelpers.addStroke(pcBox, Color3.fromRGB(82, 138, 198), 1.5)

	userBox:GetPropertyChangedSignal("Text"):Connect(function()
		local clean = string.gsub(userBox.Text, "%s+", "")
		if #clean > 0 then
			pcBox.Text = string.upper(string.sub(clean, 1, 10)) .. "-PC"
		end
	end)

	local avLbl = Instance.new("TextLabel")
	avLbl.Size = UDim2.fromOffset(320, 24)
	avLbl.Position = UDim2.fromOffset(30, 172)
	avLbl.BackgroundTransparency = 1
	avLbl.Text = "Выберите рисунок учётной записи:"
	avLbl.TextXAlignment = Enum.TextXAlignment.Left
	avLbl.TextColor3 = Color3.fromRGB(240, 248, 255)
	avLbl.Font = Enum.Font.SourceSans
	avLbl.TextSize = 15
	avLbl.Parent = inner

	local avatarButtons = {}
	for idx, av in ipairs(Config.UserAvatars) do
		local ab = Instance.new("TextButton")
		ab.Size = UDim2.fromOffset(72, 72)
		ab.Position = UDim2.fromOffset(30 + (idx - 1) * 84, 202)
		ab.BackgroundTransparency = 1
		ab.Text = ""
		ab.AutoButtonColor = false
		ab.Parent = inner

		local tile = UIHelpers.createAvatarTile(ab, av, UDim2.fromScale(1, 1), UDim2.fromOffset(0, 0))
		local st = UIHelpers.addStroke(
			tile,
			(av.id == self.fs.avatarId) and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(40, 75, 120),
			(av.id == self.fs.avatarId) and 2.5 or 1.2
		)
		table.insert(avatarButtons, { stroke = st, id = av.id })

		ab.Activated:Connect(function()
			SoundFX.playClick()
			self.fs.avatarId = av.id
			for _, item in ipairs(avatarButtons) do
				local sel = (item.id == av.id)
				item.stroke.Color = sel and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(40, 75, 120)
				item.stroke.Thickness = sel and 2.5 or 1.2
			end
		end)
	end

	local pwdLbl = Instance.new("TextLabel")
	pwdLbl.Size = UDim2.fromOffset(260, 22)
	pwdLbl.Position = UDim2.fromOffset(30, 286)
	pwdLbl.BackgroundTransparency = 1
	pwdLbl.Text = "Пароль учётной записи (необязательно):"
	pwdLbl.TextXAlignment = Enum.TextXAlignment.Left
	pwdLbl.TextColor3 = Color3.fromRGB(228, 244, 255)
	pwdLbl.Font = Enum.Font.SourceSans
	pwdLbl.TextSize = 14
	pwdLbl.Parent = inner

	local pwdBox = Instance.new("TextBox")
	pwdBox.Size = UDim2.fromOffset(250, 26)
	pwdBox.Position = UDim2.fromOffset(30, 310)
	pwdBox.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	pwdBox.BorderSizePixel = 0
	pwdBox.ClearTextOnFocus = false
	pwdBox.Text = ""
	pwdBox.PlaceholderText = "Оставьте пустым для входа без пароля"
	pwdBox.TextXAlignment = Enum.TextXAlignment.Left
	pwdBox.TextColor3 = Color3.fromRGB(20, 26, 36)
	pwdBox.Font = Enum.Font.SourceSans
	pwdBox.TextSize = 14
	pwdBox.Parent = inner
	UIHelpers.addCorner(pwdBox, 3)
	UIHelpers.addStroke(pwdBox, Color3.fromRGB(82, 138, 198), 1)

	UIHelpers.createAeroButton(
		inner,
		"Завершить настройку",
		UDim2.fromOffset(172, 30),
		UDim2.new(1, -202, 1, -46),
		function()
			local u = string.gsub(userBox.Text, "^%s*(.-)%s*$", "%1")
			if #u > 0 then
				self.fs.username = u
				if self.fs.users[1] then
					self.fs.users[1].name = u
					self.fs.users[1].avatarId = self.fs.avatarId
					self.fs.users[1].password = pwdBox.Text
				end
			end
			local pc = string.gsub(pcBox.Text, "^%s*(.-)%s*$", "%1")
			if #pc > 0 then
				self.fs.computerName = pc
			end
			self.fs.osInstalled = true
			self.fs:unlockAchievement("first_install")
			self:_showWelcomeScreen(token)
		end
	)
end

-- Экран входа с выбором пользователя, вводом пароля и Специальными возможностями (#8, #87, #93)
function BootAndSetup:showLogonScreen(isLockScreen: boolean?)
	self._activeToken += 1
	local token = self._activeToken
	self.rootLayer.Visible = true
	self:_clear()

	local logon = Instance.new("Frame")
	logon.Size = UDim2.fromScale(1, 1)
	logon.BackgroundColor3 = Color3.fromRGB(16, 98, 188)
	logon.BorderSizePixel = 0
	logon.Parent = self.rootLayer
	UIHelpers.addGradient(
		logon,
		Color3.fromRGB(8, 58, 138),
		Color3.fromRGB(54, 174, 236),
		125,
		Color3.fromRGB(22, 114, 200)
	)
	UIHelpers.addAeroGlassStreaks(logon)

	local topHint = Instance.new("TextLabel")
	topHint.Size = UDim2.new(1, 0, 0, 32)
	topHint.Position = UDim2.fromOffset(0, 44)
	topHint.BackgroundTransparency = 1
	topHint.Text = isLockScreen and "Компьютер заблокирован — выберите учётную запись для входа" or "Выберите пользователя для входа в систему Windows 7"
	topHint.TextColor3 = Color3.fromRGB(232, 246, 255)
	topHint.Font = Enum.Font.SourceSansSemibold
	topHint.TextSize = 22
	topHint.Parent = logon

	local selectedUser = self.fs.users[1]
	local cardsHolder = Instance.new("Frame")
	cardsHolder.Size = UDim2.fromOffset(#self.fs.users * 168, 160)
	cardsHolder.Position = UDim2.new(0.5, 0, 0.36, 0)
	cardsHolder.AnchorPoint = Vector2.new(0.5, 0.5)
	cardsHolder.BackgroundTransparency = 1
	cardsHolder.Parent = logon

	local pwdPanel = Instance.new("Frame")
	pwdPanel.Size = UDim2.fromOffset(340, 108)
	pwdPanel.Position = UDim2.new(0.5, 0, 0.62, 0)
	pwdPanel.AnchorPoint = Vector2.new(0.5, 0.5)
	pwdPanel.BackgroundTransparency = 1
	pwdPanel.Parent = logon

	local selNameLbl = Instance.new("TextLabel")
	selNameLbl.Size = UDim2.new(1, 0, 0, 26)
	selNameLbl.BackgroundTransparency = 1
	selNameLbl.Text = selectedUser.name .. " (" .. selectedUser.role .. ")"
	selNameLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	selNameLbl.Font = Enum.Font.SourceSansSemibold
	selNameLbl.TextSize = 19
	selNameLbl.Parent = pwdPanel

	local pwdInput = Instance.new("TextBox")
	pwdInput.Size = UDim2.fromOffset(228, 28)
	pwdInput.Position = UDim2.fromOffset(36, 36)
	pwdInput.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	pwdInput.BorderSizePixel = 0
	pwdInput.ClearTextOnFocus = false
	pwdInput.Text = ""
	pwdInput.PlaceholderText = "Пароль (если задан)"
	pwdInput.TextXAlignment = Enum.TextXAlignment.Left
	pwdInput.TextColor3 = Color3.fromRGB(20, 28, 40)
	pwdInput.Font = Enum.Font.SourceSans
	pwdInput.TextSize = 16
	pwdInput.Parent = pwdPanel
	UIHelpers.addCorner(pwdInput, 3)
	UIHelpers.addStroke(pwdInput, Color3.fromRGB(82, 148, 212), 1.5)

	local errMsg = Instance.new("TextLabel")
	errMsg.Size = UDim2.new(1, 0, 0, 22)
	errMsg.Position = UDim2.fromOffset(0, 72)
	errMsg.BackgroundTransparency = 1
	errMsg.Text = ""
	errMsg.TextColor3 = Color3.fromRGB(255, 224, 132)
	errMsg.Font = Enum.Font.SourceSansSemibold
	errMsg.TextSize = 15
	errMsg.Parent = pwdPanel

	local function doLogin()
		local ok, err = self.fs:authenticateUser(selectedUser.id, pwdInput.Text)
		if not ok then
			SoundFX.playError()
			errMsg.Text = err or "Неверный пароль."
			return
		end
		self:_showWelcomeScreen(token)
	end

	local goBtn = UIHelpers.createAeroButton(pwdPanel, "->", UDim2.fromOffset(34, 28), UDim2.fromOffset(270, 36), doLogin)
	goBtn.Font = Enum.Font.GothamBold

	local function renderUserTiles()
		for _, ch in ipairs(cardsHolder:GetChildren()) do
			ch:Destroy()
		end
		for idx, usr in ipairs(self.fs.users) do
			local av = Config.UserAvatars[1]
			for _, a in ipairs(Config.UserAvatars) do
				if a.id == usr.avatarId then
					av = a
					break
				end
			end
			local btn = Instance.new("TextButton")
			btn.Size = UDim2.fromOffset(152, 148)
			btn.Position = UDim2.fromOffset((idx - 1) * 168, 4)
			btn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			btn.BackgroundTransparency = (selectedUser.id == usr.id) and 0.76 or 0.92
			btn.BorderSizePixel = 0
			btn.Text = ""
			btn.Parent = cardsHolder
			UIHelpers.addCorner(btn, 6)
			UIHelpers.addStroke(btn, Color3.fromRGB(220, 242, 255), (selectedUser.id == usr.id) and 2 or 0.8, 0.25)

			UIHelpers.createAvatarTile(btn, av, UDim2.fromOffset(82, 82), UDim2.new(0.5, 0, 0, 48), Vector2.new(0.5, 0.5))

			local nl = Instance.new("TextLabel")
			nl.Size = UDim2.new(1, -8, 0, 24)
			nl.Position = UDim2.fromOffset(4, 96)
			nl.BackgroundTransparency = 1
			nl.Text = usr.name
			nl.TextColor3 = Color3.fromRGB(255, 255, 255)
			nl.Font = Enum.Font.SourceSansSemibold
			nl.TextSize = 17
			nl.Parent = btn

			local rl = Instance.new("TextLabel")
			rl.Size = UDim2.new(1, -8, 0, 18)
			rl.Position = UDim2.fromOffset(4, 118)
			rl.BackgroundTransparency = 1
			rl.Text = (#(usr.password or "") > 0) and "Защищено паролем" or "Вход в 1 клик"
			rl.TextColor3 = Color3.fromRGB(210, 236, 255)
			rl.Font = Enum.Font.SourceSans
			rl.TextSize = 13
			rl.Parent = btn

			btn.Activated:Connect(function()
				SoundFX.playClick()
				if selectedUser.id == usr.id and #(usr.password or "") == 0 then
					doLogin()
					return
				end
				selectedUser = usr
				selNameLbl.Text = usr.name .. " (" .. usr.role .. ")"
				errMsg.Text = ""
				renderUserTiles()
			end)
		end
	end
	renderUserTiles()

	-- Кнопка Специальных возможностей слева внизу (#87)
	local easeBtn = UIHelpers.createAeroButton(
		logon,
		"Специальные возможности",
		UDim2.fromOffset(186, 28),
		UDim2.new(0, 24, 1, -44),
		nil
	)
	easeBtn.Activated:Connect(function()
		self.fs.narratorEnabled = not self.fs.narratorEnabled
		errMsg.Text = "Экранный диктор: " .. (self.fs.narratorEnabled and "ВКЛЮЧЕН" or "ВЫКЛЮЧЕН")
		self.fs:emitChanged("narrator")
	end)

	-- Кнопка перезагрузки справа внизу
	local rebootBtn = UIHelpers.createAeroButton(
		logon,
		"Перезагрузка",
		UDim2.fromOffset(128, 28),
		UDim2.new(1, -152, 1, -44),
		function()
			SoundFX.playShutdown()
			self:startNormalBoot()
		end
	)
	rebootBtn.BackgroundColor3 = Color3.fromRGB(196, 56, 46)

	local brandBottom = Instance.new("TextLabel")
	brandBottom.Size = UDim2.new(1, 0, 0, 26)
	brandBottom.Position = UDim2.new(0, 0, 1, -42)
	brandBottom.BackgroundTransparency = 1
	brandBottom.Text = "Windows 7 Максимальная"
	brandBottom.TextColor3 = Color3.fromRGB(224, 242, 255)
	brandBottom.Font = Enum.Font.SourceSans
	brandBottom.TextSize = 18
	brandBottom.Parent = logon
end

-- Финальный экран "Добро пожаловать" / "Подготовка рабочего стола..."
function BootAndSetup:_showWelcomeScreen(token: number)
	self:_clear()

	local welcome = Instance.new("Frame")
	welcome.Size = UDim2.fromScale(1, 1)
	welcome.BackgroundColor3 = Color3.fromRGB(16, 98, 188)
	welcome.BorderSizePixel = 0
	welcome.Parent = self.rootLayer
	UIHelpers.addGradient(
		welcome,
		Color3.fromRGB(10, 62, 142),
		Color3.fromRGB(58, 176, 238),
		125,
		Color3.fromRGB(22, 118, 204)
	)
	UIHelpers.addAeroGlassStreaks(welcome)

	local avSpec = self.fs:getCurrentAvatar()
	UIHelpers.createAvatarTile(welcome, avSpec, UDim2.fromOffset(92, 92), UDim2.new(0.5, 0, 0.40, 0), Vector2.new(0.5, 0.5))

	local userLbl = Instance.new("TextLabel")
	userLbl.Size = UDim2.new(1, 0, 0, 34)
	userLbl.Position = UDim2.new(0, 0, 0.49, 0)
	userLbl.BackgroundTransparency = 1
	userLbl.Text = self.fs.username
	userLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	userLbl.Font = Enum.Font.SourceSansSemibold
	userLbl.TextSize = 26
	userLbl.Parent = welcome

	local status = Instance.new("TextLabel")
	status.Size = UDim2.new(1, 0, 0, 30)
	status.Position = UDim2.new(0, 0, 0.56, 0)
	status.BackgroundTransparency = 1
	status.Text = "Добро пожаловать..."
	status.TextColor3 = Color3.fromRGB(230, 246, 255)
	status.Font = Enum.Font.SourceSans
	status.TextSize = 21
	status.Parent = welcome

	local brandBottom = Instance.new("TextLabel")
	brandBottom.Size = UDim2.new(1, 0, 0, 28)
	brandBottom.Position = UDim2.new(0, 0, 1, -42)
	brandBottom.BackgroundTransparency = 1
	brandBottom.Text = "Windows 7 Максимальная"
	brandBottom.TextColor3 = Color3.fromRGB(220, 242, 255)
	brandBottom.Font = Enum.Font.SourceSans
	brandBottom.TextSize = 18
	brandBottom.Parent = welcome

	task.spawn(function()
		task.wait(0.45)
		if self._activeToken ~= token then
			return
		end
		status.Text = "Подготовка рабочего стола..."
		SoundFX.playStartupChord()
		task.wait(0.55)
		if self._activeToken ~= token then
			return
		end
		self.rootLayer.Visible = false
		self:_clear()
		self.onBootComplete()
	end)
end

return BootAndSetup
