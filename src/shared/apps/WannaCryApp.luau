--!nonstrict
-- Игровой симулятор окна "Wana Decrypt0r 2.0" (визуальная копия скриншота ima.png!)
-- На 100% безопасная внутриигровая декорация для Roblox: включает тикающие таймеры, смену языка RU/EN
-- и весёлый способ победить вирус (кнопка Decrypt -> Killswitch-домен!).

local UIHelpers = require(script.Parent.Parent.UIHelpers)
local SoundFX = require(script.Parent.Parent.SoundFX)

local WannaCryApp = {}

local TEXTS = {
	RU = {
		banner = "Упс, ваши игровые файлы зашифрованы! (Симулятор)",
		raiseTitle = "Сумма удвоится",
		lostTitle = "Файлы будут потеряны",
		timeLeft = "Осталось времени",
		links = { "Что такое Bitcoin?", "Как работает симулятор?", "Связаться с нами" },
		sendLine = "Отправьте $300 в эквиваленте фейк-биткоинов на тестовый адрес:",
		body = "Что произошло с моим виртуальным компьютером?\nВаши ярлыки в симуляторе Windows 7 были помечены расширением .WNCRY после запуска подозрительного «Взломавателя Робуксов 100% НЕ ОБМАН»!\n(Не переживайте: это 100% ненастоящий игровой квест внутри Roblox, ваши реальные устройства и аккаунт в полной безопасности!)\n\nМогу ли я восстановить свои файлы?\nКонечно! В настоящем 2017 году исследователь Маркус Хатчинс остановил WannaCry с помощью секретного Killswitch-домена.\n\nКак бесплатно расшифровать ПК прямо сейчас?\n1) Нажмите кнопку «Decrypt» справа внизу и активируйте бесплатный Killswitch!\n2) Либо откройте Диспетчер задач и снимите процесс wannacry_sim.exe.\n3) Либо введите команду sfc /scannow в cmd.exe или вылечите ПК антивирусом KasperBlox!",
		checkBtn = "Check Payment",
		decryptBtn = "Decrypt (Расшифровать)",
	},
	EN = {
		banner = "Ooops, your files have been encrypted!",
		raiseTitle = "Payment will be raised on",
		lostTitle = "Your files will be lost on",
		timeLeft = "Time Left",
		links = { "About bitcoin", "How to buy bitcoins?", "Contact Us" },
		sendLine = "Send $300 worth of bitcoin to this address: [ROBLOX PARODY]",
		body = "What Happened to My Computer?\nYour virtual Windows 7 simulator shortcuts were marked as encrypted after running the fake Robux Generator! (Note: This is a 100% harmless in-game simulation inside Roblox!)\n\nCan I Recover My Files?\nSure. You can decrypt all your virtual files for free right now! Try clicking <Decrypt> below.\n\nHow Do I Recover Without Paying?\nClick <Decrypt> and activate the famous Killswitch domain, or end wannacry_sim.exe in Task Manager, or run 'sfc /scannow' in Command Prompt!",
		checkBtn = "Check Payment",
		decryptBtn = "Decrypt",
	},
}

local function formatCountdown(totalSec: number): string
	local s = math.max(0, math.floor(totalSec))
	local days = math.floor(s / 86400)
	local rem = s % 86400
	local hrs = math.floor(rem / 3600)
	rem = rem % 3600
	local mins = math.floor(rem / 60)
	local secs = rem % 60
	return string.format("%02d:%02d:%02d:%02d", days, hrs, mins, secs)
end

function WannaCryApp.open(wm: any, fs: any)
	local existing = wm:getWindowByApp("wannacry")
	if existing then
		wm:focusWindow(existing.id)
		return existing
	end

	local alive = true
	local win = wm:createWindow({
		id = "app_wannacry",
		appId = "wannacry",
		title = "Wana Decrypt0r 2.0 (Игровой симулятор)",
		iconType = "wannacry",
		processName = "wannacry_sim.exe",
		width = 650,
		height = 448,
		canMaximize = false,
		customFrameColor = Color3.fromRGB(168, 42, 48),
		onClose = function()
			alive = false
		end,
	})

	local root = win.content
	root.BackgroundColor3 = Color3.fromRGB(132, 15, 20)

	local lang = "RU"

	-- Верхний заголовок "Ooops, your files have been encrypted!" + выбор языка
	local bannerLbl = Instance.new("TextLabel")
	bannerLbl.Size = UDim2.new(1, -290, 0, 28)
	bannerLbl.Position = UDim2.fromOffset(176, 6)
	bannerLbl.BackgroundTransparency = 1
	bannerLbl.Text = TEXTS.RU.banner
	bannerLbl.TextXAlignment = Enum.TextXAlignment.Center
	bannerLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	bannerLbl.Font = Enum.Font.GothamBold
	bannerLbl.TextSize = 15
	bannerLbl.Parent = root

	-- Левая колонка (Замок + 2 блока таймеров + ссылки)
	local lockCard = Instance.new("Frame")
	lockCard.Size = UDim2.fromOffset(118, 96)
	lockCard.Position = UDim2.fromOffset(26, 10)
	lockCard.BackgroundColor3 = Color3.fromRGB(166, 22, 28)
	lockCard.BorderSizePixel = 0
	lockCard.Parent = root
	UIHelpers.addStroke(lockCard, Color3.fromRGB(238, 214, 214), 1.5)
	UIHelpers.createAppIcon(lockCard, "wannacry", UDim2.fromOffset(82, 82), UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5))

	local function createTimerBox(yPos: number, defaultTitle: string, defaultDate: string, initClock: string)
		local box = Instance.new("Frame")
		box.Size = UDim2.fromOffset(152, 104)
		box.Position = UDim2.fromOffset(10, yPos)
		box.BackgroundColor3 = Color3.fromRGB(118, 12, 17)
		box.BorderSizePixel = 0
		box.Parent = root
		UIHelpers.addStroke(box, Color3.fromRGB(214, 168, 168), 1)

		local tLbl = Instance.new("TextLabel")
		tLbl.Size = UDim2.new(1, -8, 0, 20)
		tLbl.Position = UDim2.fromOffset(4, 3)
		tLbl.BackgroundTransparency = 1
		tLbl.Text = defaultTitle
		tLbl.TextColor3 = Color3.fromRGB(255, 218, 52)
		tLbl.Font = Enum.Font.SourceSansBold
		tLbl.TextSize = 13
		tLbl.Parent = box

		local dLbl = Instance.new("TextLabel")
		dLbl.Size = UDim2.new(1, -24, 0, 18)
		dLbl.Position = UDim2.fromOffset(4, 22)
		dLbl.BackgroundTransparency = 1
		dLbl.Text = defaultDate
		dLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
		dLbl.Font = Enum.Font.SourceSans
		dLbl.TextSize = 12
		dLbl.Parent = box

		local tlCaption = Instance.new("TextLabel")
		tlCaption.Size = UDim2.new(1, -24, 0, 18)
		tlCaption.Position = UDim2.fromOffset(4, 44)
		tlCaption.BackgroundTransparency = 1
		tlCaption.Text = TEXTS.RU.timeLeft
		tlCaption.TextColor3 = Color3.fromRGB(255, 255, 255)
		tlCaption.Font = Enum.Font.SourceSans
		tlCaption.TextSize = 12
		tlCaption.Parent = box

		local digits = Instance.new("TextLabel")
		digits.Size = UDim2.new(1, -26, 0, 30)
		digits.Position = UDim2.fromOffset(4, 66)
		digits.BackgroundTransparency = 1
		digits.Text = initClock
		digits.TextColor3 = Color3.fromRGB(255, 255, 255)
		digits.Font = Enum.Font.RobotoMono
		digits.TextSize = 17
		digits.Parent = box

		-- Вертикальная полоска прогресса зелёно-красная справа как на скриншоте ima.png
		local vBar = Instance.new("Frame")
		vBar.Size = UDim2.fromOffset(11, 70)
		vBar.Position = UDim2.new(1, -16, 0, 26)
		vBar.BackgroundColor3 = Color3.fromRGB(64, 218, 48)
		vBar.BorderSizePixel = 0
		vBar.Parent = box
		UIHelpers.addGradient(vBar, Color3.fromRGB(48, 224, 52), Color3.fromRGB(224, 34, 24), 90)
		UIHelpers.addStroke(vBar, Color3.fromRGB(210, 210, 210), 1)

		return { title = tLbl, tl = tlCaption, digits = digits }
	end

	local timer1 = createTimerBox(114, TEXTS.RU.raiseTitle, "16/05/2017 00:47:55", "02:23:57:37")
	local timer2 = createTimerBox(226, TEXTS.RU.lostTitle, "20/05/2017 00:47:55", "06:23:57:37")

	-- Ссылки слева снизу
	local infoPopupLbl = Instance.new("TextLabel")
	local linkButtons = {}
	for i = 1, 3 do
		local lb = Instance.new("TextButton")
		lb.Size = UDim2.fromOffset(152, 20)
		lb.Position = UDim2.fromOffset(12, 336 + (i - 1) * 22)
		lb.BackgroundTransparency = 1
		lb.Text = TEXTS.RU.links[i]
		lb.TextXAlignment = Enum.TextXAlignment.Left
		lb.TextColor3 = Color3.fromRGB(196, 224, 255)
		lb.Font = Enum.Font.SourceSans
		lb.TextSize = 13
		lb.Parent = root
		table.insert(linkButtons, lb)

		lb.Activated:Connect(function()
			SoundFX.playClick()
			infoPopupLbl.Text = "💡 Подсказка: нажмите кнопку [Decrypt] справа внизу для мгновенной бесплатной расшифровки!"
		end)
	end

	-- Правое белое текстовое окно с описанием (как на ima.png)
	local whitePanel = Instance.new("ScrollingFrame")
	whitePanel.Size = UDim2.new(1, -184, 0, 258)
	whitePanel.Position = UDim2.fromOffset(172, 38)
	whitePanel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	whitePanel.BorderSizePixel = 0
	whitePanel.CanvasSize = UDim2.new(0, 0, 0, 340)
	whitePanel.ScrollBarThickness = 10
	whitePanel.Parent = root
	UIHelpers.addStroke(whitePanel, Color3.fromRGB(68, 12, 14), 1.5)

	local bodyTxt = Instance.new("TextLabel")
	bodyTxt.Size = UDim2.new(1, -24, 0, 326)
	bodyTxt.Position = UDim2.fromOffset(10, 8)
	bodyTxt.BackgroundTransparency = 1
	bodyTxt.TextWrapped = true
	bodyTxt.TextXAlignment = Enum.TextXAlignment.Left
	bodyTxt.TextYAlignment = Enum.TextYAlignment.Top
	bodyTxt.TextColor3 = Color3.fromRGB(20, 22, 26)
	bodyTxt.Font = Enum.Font.SourceSans
	bodyTxt.TextSize = 15
	bodyTxt.Text = TEXTS.RU.body
	bodyTxt.Parent = whitePanel

	-- Нижний блок Bitcoin (точного вида ima.png, с пометкой игровой пародии)
	local btcBox = Instance.new("Frame")
	btcBox.Size = UDim2.new(1, -184, 0, 64)
	btcBox.Position = UDim2.fromOffset(172, 302)
	btcBox.BackgroundColor3 = Color3.fromRGB(120, 14, 18)
	btcBox.BorderSizePixel = 0
	btcBox.Parent = root
	UIHelpers.addStroke(btcBox, Color3.fromRGB(210, 168, 168), 1)

	local btcLogo = Instance.new("TextLabel")
	btcLogo.Size = UDim2.fromOffset(96, 46)
	btcLogo.Position = UDim2.fromOffset(6, 9)
	btcLogo.BackgroundColor3 = Color3.fromRGB(232, 234, 238)
	btcLogo.BorderSizePixel = 0
	btcLogo.Text = "₿ bitcoin\nSIMULATOR"
	btcLogo.TextColor3 = Color3.fromRGB(224, 132, 18)
	btcLogo.Font = Enum.Font.GothamBold
	btcLogo.TextSize = 13
	btcLogo.Parent = btcBox
	UIHelpers.addCorner(btcLogo, 3)

	local sendLbl = Instance.new("TextLabel")
	sendLbl.Size = UDim2.new(1, -114, 0, 20)
	sendLbl.Position = UDim2.fromOffset(108, 5)
	sendLbl.BackgroundTransparency = 1
	sendLbl.Text = TEXTS.RU.sendLine
	sendLbl.TextXAlignment = Enum.TextXAlignment.Left
	sendLbl.TextColor3 = Color3.fromRGB(255, 218, 52)
	sendLbl.Font = Enum.Font.SourceSansBold
	sendLbl.TextSize = 13
	sendLbl.Parent = btcBox

	local addrField = Instance.new("Frame")
	addrField.Size = UDim2.new(1, -166, 0, 26)
	addrField.Position = UDim2.fromOffset(108, 29)
	addrField.BackgroundColor3 = Color3.fromRGB(108, 10, 14)
	addrField.BorderSizePixel = 0
	addrField.Parent = btcBox
	UIHelpers.addStroke(addrField, Color3.fromRGB(235, 235, 235), 1)

	local addrTxt = Instance.new("TextLabel")
	addrTxt.Size = UDim2.new(1, -10, 1, 0)
	addrTxt.Position = UDim2.fromOffset(5, 0)
	addrTxt.BackgroundTransparency = 1
	addrTxt.Text = "SIM-12t9YDPgwueZ9NyMgw519p-FAKE-ROBLOX"
	addrTxt.TextXAlignment = Enum.TextXAlignment.Left
	addrTxt.TextColor3 = Color3.fromRGB(255, 255, 255)
	addrTxt.Font = Enum.Font.RobotoMono
	addrTxt.TextSize = 12
	addrTxt.TextTruncate = Enum.TextTruncate.AtEnd
	addrTxt.Parent = addrField

	infoPopupLbl.Size = UDim2.new(1, -184, 0, 16)
	infoPopupLbl.Position = UDim2.fromOffset(172, 367)
	infoPopupLbl.BackgroundTransparency = 1
	infoPopupLbl.Text = ""
	infoPopupLbl.TextXAlignment = Enum.TextXAlignment.Left
	infoPopupLbl.TextColor3 = Color3.fromRGB(255, 234, 130)
	infoPopupLbl.Font = Enum.Font.SourceSansSemibold
	infoPopupLbl.TextSize = 13
	infoPopupLbl.Parent = root

	UIHelpers.createAeroButton(btcBox, "Copy", UDim2.fromOffset(46, 26), UDim2.new(1, -52, 0, 29), function()
		infoPopupLbl.Text = "📋 Тестовый адрес скопирован (платить ничего не нужно — жмите Decrypt!)."
	end).TextSize = 12

	-- Нижние кнопки Check Payment и Decrypt
	local checkBtn = UIHelpers.createAeroButton(
		root,
		TEXTS.RU.checkBtn,
		UDim2.fromOffset(216, 26),
		UDim2.fromOffset(172, 383),
		function()
			SoundFX.playError()
			infoPopupLbl.Text = "❌ Платеж не требуется — это симулятор! Нажмите «Decrypt» справа!"
		end
	)
	checkBtn.Font = Enum.Font.SourceSansBold

	-- Модальное окно бесплатной расшифровки Killswitch
	local decryptModal = Instance.new("Frame")
	decryptModal.Size = UDim2.fromOffset(420, 220)
	decryptModal.Position = UDim2.fromScale(0.5, 0.5)
	decryptModal.AnchorPoint = Vector2.new(0.5, 0.5)
	decryptModal.BackgroundColor3 = Color3.fromRGB(22, 48, 34)
	decryptModal.BorderSizePixel = 0
	decryptModal.Visible = false
	decryptModal.ZIndex = 40
	decryptModal.Parent = root
	UIHelpers.addCorner(decryptModal, 8)
	UIHelpers.addStroke(decryptModal, Color3.fromRGB(92, 245, 138), 2)

	local dmTitle = Instance.new("TextLabel")
	dmTitle.Size = UDim2.new(1, -24, 0, 32)
	dmTitle.Position = UDim2.fromOffset(12, 10)
	dmTitle.BackgroundTransparency = 1
	dmTitle.Text = "🔓 Бесплатный Дешифратор / Killswitch"
	dmTitle.TextColor3 = Color3.fromRGB(116, 255, 152)
	dmTitle.Font = Enum.Font.GothamBold
	dmTitle.TextSize = 17
	dmTitle.Parent = decryptModal

	local dmDesc = Instance.new("TextLabel")
	dmDesc.Size = UDim2.new(1, -28, 0, 96)
	dmDesc.Position = UDim2.fromOffset(14, 46)
	dmDesc.BackgroundTransparency = 1
	dmDesc.TextWrapped = true
	dmDesc.TextXAlignment = Enum.TextXAlignment.Left
	dmDesc.TextYAlignment = Enum.TextYAlignment.Top
	dmDesc.TextColor3 = Color3.fromRGB(228, 255, 236)
	dmDesc.Font = Enum.Font.SourceSans
	dmDesc.TextSize = 15
	dmDesc.Text = "Активировать знаменитый Killswitch-домен (iuqerfsodp9ifjaposdfjhgosurijfaewrwergwea.com), чтобы мгновенно остановить Wana Decrypt0r 2.0 и вернуть всем ярлыкам и рабочему столу Windows 7 нормальный вид?"
	dmDesc.Parent = decryptModal

	local cureNowBtn = UIHelpers.createAeroButton(
		decryptModal,
		"✨ Расшифровать все файлы бесплатно!",
		UDim2.fromOffset(270, 34),
		UDim2.fromOffset(14, 166),
		function()
			fs:cureWannaCry()
			SoundFX.playSuccess()
			wm:closeWindow(win.id)
		end
	)
	cureNowBtn.Font = Enum.Font.SourceSansBold

	UIHelpers.createAeroButton(decryptModal, "Закрыть", UDim2.fromOffset(98, 34), UDim2.fromOffset(304, 166), function()
		decryptModal.Visible = false
	end)

	local decryptBtn = UIHelpers.createAeroButton(
		root,
		TEXTS.RU.decryptBtn,
		UDim2.fromOffset(222, 26),
		UDim2.fromOffset(406, 383),
		function()
			decryptModal.Visible = true
		end
	)
	decryptBtn.Font = Enum.Font.SourceSansBold

	-- Выпадающий список языка в правом верхнем углу (Русский / English)
	local langDrop = UIHelpers.createDropdown(
		root,
		{ "Русский", "English" },
		1,
		UDim2.fromOffset(108, 22),
		UDim2.new(1, -118, 0, 8),
		function(opt)
			lang = (opt == "English") and "EN" or "RU"
			local t = TEXTS[lang]
			bannerLbl.Text = t.banner
			timer1.title.Text = t.raiseTitle
			timer2.title.Text = t.lostTitle
			timer1.tl.Text = t.timeLeft
			timer2.tl.Text = t.timeLeft
			for i, b in ipairs(linkButtons) do
				b.Text = t.links[i]
			end
			sendLbl.Text = t.sendLine
			bodyTxt.Text = t.body
			checkBtn.Text = t.checkBtn
			decryptBtn.Text = t.decryptBtn
		end
	)
	langDrop.ZIndex = 35

	-- Живой обратный отсчёт цифровых часов
	task.spawn(function()
		local base1 = 2 * 86400 + 23 * 3600 + 57 * 60 + 37
		local base2 = 6 * 86400 + 23 * 3600 + 57 * 60 + 37
		while alive and win.frame and win.frame.Parent do
			local elapsed = math.max(0, os.clock() - (fs.wannaCryStartTime or os.clock()))
			timer1.digits.Text = formatCountdown(base1 - elapsed)
			timer2.digits.Text = formatCountdown(base2 - elapsed)
			task.wait(0.5)
		end
	end)

	win.cureDirectly = function()
		fs:cureWannaCry()
		wm:closeWindow(win.id)
	end

	return win
end

return WannaCryApp
