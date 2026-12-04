--!nonstrict
-- Текстовые и графические аксессуары Windows 7:
-- 1. Блокнот (notepad.exe) с выбором кодировки (UTF-8 / ANSI / Unicode) и тренажёром скорости печати (#20, #59)
-- 2. WordPad (wordpad.exe) с лентой форматирования текста (#22)
-- 3. Ножницы (SnippingTool.exe) и Просмотр фотографий Windows с ностальгическим альбомом (#24, #89, #90)

local UIHelpers = require(script.Parent.Parent.UIHelpers)
local SoundFX = require(script.Parent.Parent.SoundFX)

local NotepadApp = {}

local TYPING_SAMPLES = {
	"В чащах юга жил бы цитрус? Да, но фальшивый экземпляр!",
	"Операционная система Windows 7 Service Pack 1 обеспечивает быструю и надёжную работу компьютера.",
	"Съешь же ещё этих мягких французских булок, да выпей горячего чаю за рабочим столом.",
}

function NotepadApp.open(wm: any, fs: any, initialFileName: string?)
	local docName = (type(initialFileName) == "string" and #initialFileName > 0) and initialFileName or "Безымянный.txt"
	local existingDoc = fs:getDocument(docName)
	local selectedEncoding = existingDoc and existingDoc.encoding or "UTF-8"

	local win = wm:createWindow({
		id = "app_notepad_" .. docName,
		appId = "notepad",
		title = docName .. " — Блокнот",
		iconType = "notepad",
		width = 580,
		height = 408,
		processName = "notepad.exe",
	})

	local root = win.content
	root.BackgroundColor3 = Color3.fromRGB(255, 255, 255)

	local topBar = Instance.new("Frame")
	topBar.Size = UDim2.new(1, 0, 0, 34)
	topBar.BackgroundColor3 = Color3.fromRGB(240, 244, 250)
	topBar.BorderSizePixel = 0
	topBar.ZIndex = 5
	topBar.Parent = root
	UIHelpers.addStroke(topBar, Color3.fromRGB(205, 215, 228), 1)

	local nameInput = Instance.new("TextBox")
	nameInput.Size = UDim2.fromOffset(162, 24)
	nameInput.Position = UDim2.fromOffset(8, 5)
	nameInput.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	nameInput.BorderSizePixel = 0
	nameInput.ClearTextOnFocus = false
	nameInput.Text = docName
	nameInput.PlaceholderText = "Имя файла..."
	nameInput.TextXAlignment = Enum.TextXAlignment.Left
	nameInput.TextColor3 = Color3.fromRGB(24, 30, 42)
	nameInput.Font = Enum.Font.SourceSans
	nameInput.TextSize = 14
	nameInput.ZIndex = 6
	nameInput.Parent = topBar
	UIHelpers.addCorner(nameInput, 2)
	UIHelpers.addStroke(nameInput, Color3.fromRGB(150, 168, 190), 1)

	-- Выбор кодировки при сохранении (#20)
	local encDrop = UIHelpers.createDropdown(
		topBar,
		{ "UTF-8", "Windows-1251 (ANSI)", "UTF-16 LE" },
		1,
		UDim2.fromOffset(144, 24),
		UDim2.fromOffset(176, 5),
		function(opt)
			selectedEncoding = opt
		end
	)
	encDrop.ZIndex = 12

	local editor = Instance.new("TextBox")
	editor.Size = UDim2.new(1, -16, 1, -60)
	editor.Position = UDim2.fromOffset(8, 38)
	editor.BackgroundTransparency = 1
	editor.ClearTextOnFocus = false
	editor.MultiLine = true
	editor.TextWrapped = true
	editor.TextXAlignment = Enum.TextXAlignment.Left
	editor.TextYAlignment = Enum.TextYAlignment.Top
	editor.Text = existingDoc and existingDoc.content or ""
	editor.PlaceholderText = "Введите текст документа..."
	editor.TextColor3 = Color3.fromRGB(18, 22, 28)
	editor.Font = Enum.Font.RobotoMono
	editor.TextSize = 15
	editor.Parent = root

	local statusBar = Instance.new("Frame")
	statusBar.Size = UDim2.new(1, 0, 0, 22)
	statusBar.Position = UDim2.new(0, 0, 1, -22)
	statusBar.BackgroundColor3 = Color3.fromRGB(238, 241, 246)
	statusBar.BorderSizePixel = 0
	statusBar.Parent = root
	UIHelpers.addStroke(statusBar, Color3.fromRGB(204, 212, 224), 1)

	local statusLbl = Instance.new("TextLabel")
	statusLbl.Size = UDim2.new(1, -16, 1, 0)
	statusLbl.Position = UDim2.fromOffset(8, 0)
	statusLbl.BackgroundTransparency = 1
	statusLbl.Text = "Стр 1, стлб 1  |  Кодировка: " .. selectedEncoding
	statusLbl.TextXAlignment = Enum.TextXAlignment.Right
	statusLbl.TextColor3 = Color3.fromRGB(58, 72, 92)
	statusLbl.Font = Enum.Font.SourceSans
	statusLbl.TextSize = 13
	statusLbl.Parent = statusBar

	UIHelpers.createAeroButton(topBar, "Сохранить", UDim2.fromOffset(84, 24), UDim2.fromOffset(326, 5), function()
		local saved = fs:saveDocument(nameInput.Text, editor.Text, selectedEncoding)
		win:setTitle(saved.name .. " — Блокнот")
		statusLbl.Text = "Сохранено (" .. selectedEncoding .. ") в " .. saved.modified
	end).TextSize = 13

	-- Симулятор скорости печати (#59)
	local typingMode = false
	local targetPhrase = TYPING_SAMPLES[1]
	local startTypeAt = 0

	local trainerBanner = Instance.new("Frame")
	trainerBanner.Size = UDim2.new(1, -16, 0, 56)
	trainerBanner.Position = UDim2.fromOffset(8, 38)
	trainerBanner.BackgroundColor3 = Color3.fromRGB(232, 244, 255)
	trainerBanner.BorderSizePixel = 0
	trainerBanner.Visible = false
	trainerBanner.Parent = root
	UIHelpers.addCorner(trainerBanner, 4)
	UIHelpers.addStroke(trainerBanner, Color3.fromRGB(112, 164, 222), 1)

	local phraseLbl = Instance.new("TextLabel")
	phraseLbl.Size = UDim2.new(1, -16, 1, -8)
	phraseLbl.Position = UDim2.fromOffset(8, 4)
	phraseLbl.BackgroundTransparency = 1
	phraseLbl.TextWrapped = true
	phraseLbl.TextXAlignment = Enum.TextXAlignment.Left
	phraseLbl.TextColor3 = Color3.fromRGB(18, 54, 108)
	phraseLbl.Font = Enum.Font.SourceSansSemibold
	phraseLbl.TextSize = 15
	phraseLbl.Parent = trainerBanner

	UIHelpers.createAeroButton(topBar, "Тест печати", UDim2.fromOffset(92, 24), UDim2.fromOffset(416, 5), function()
		typingMode = not typingMode
		trainerBanner.Visible = typingMode
		if typingMode then
			targetPhrase = TYPING_SAMPLES[(os.time() % #TYPING_SAMPLES) + 1]
			phraseLbl.Text = "Наберите фразу без ошибок:\n«" .. targetPhrase .. "»"
			editor.Position = UDim2.fromOffset(8, 100)
			editor.Size = UDim2.new(1, -16, 1, -126)
			editor.Text = ""
			startTypeAt = os.clock()
			statusLbl.Text = "Тренажёр печати запущен — начинайте ввод!"
		else
			editor.Position = UDim2.fromOffset(8, 38)
			editor.Size = UDim2.new(1, -16, 1, -60)
		end
	end).TextSize = 13

	editor:GetPropertyChangedSignal("Text"):Connect(function()
		if typingMode then
			if startTypeAt == 0 and #editor.Text > 0 then
				startTypeAt = os.clock()
			end
			local elapsedMin = math.max(0.02, (os.clock() - startTypeAt) / 60)
			local cpm = math.floor(#editor.Text / elapsedMin)
			if editor.Text == targetPhrase then
				SoundFX.playSuccess()
				fs.typingBestCpm = math.max(fs.typingBestCpm, cpm)
				fs:addMoney(90)
				statusLbl.Text = string.format("Отлично! Скорость: %d зн/мин (+90 руб., рекорд: %d)", cpm, fs.typingBestCpm)
				typingMode = false
			else
				statusLbl.Text = string.format("Текущая скорость: %d зн/мин | Введено %d/%d", cpm, #editor.Text, #targetPhrase)
			end
		else
			statusLbl.Text = string.format("Символов: %d  |  Кодировка: %s", #editor.Text, selectedEncoding)
		end
	end)

	return win
end

-- Редактор документов WordPad с форматированием (#22)
function NotepadApp.openWordPad(wm: any, fs: any)
	local existing = wm:getWindowByApp("wordpad")
	if existing then
		wm:focusWindow(existing.id)
		return existing
	end

	local win = wm:createWindow({
		id = "app_wordpad",
		appId = "wordpad",
		title = "Документ.rtf — WordPad",
		iconType = "wordpad",
		width = 620,
		height = 430,
		processName = "wordpad.exe",
	})

	local root = win.content
	root.BackgroundColor3 = Color3.fromRGB(209, 220, 236)

	local ribbon = Instance.new("Frame")
	ribbon.Size = UDim2.new(1, 0, 0, 44)
	ribbon.BackgroundColor3 = Color3.fromRGB(238, 244, 252)
	ribbon.BorderSizePixel = 0
	ribbon.Parent = root
	UIHelpers.addStroke(ribbon, Color3.fromRGB(174, 190, 210), 1)

	local page = Instance.new("Frame")
	page.Size = UDim2.new(1, -48, 1, -64)
	page.Position = UDim2.fromOffset(24, 52)
	page.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	page.BorderSizePixel = 0
	page.Parent = root
	UIHelpers.addStroke(page, Color3.fromRGB(148, 162, 180), 1)

	local docBox = Instance.new("TextBox")
	docBox.Size = UDim2.new(1, -36, 1, -28)
	docBox.Position = UDim2.fromOffset(18, 14)
	docBox.BackgroundTransparency = 1
	docBox.ClearTextOnFocus = false
	docBox.MultiLine = true
	docBox.TextWrapped = true
	docBox.TextXAlignment = Enum.TextXAlignment.Left
	docBox.TextYAlignment = Enum.TextYAlignment.Top
	docBox.Font = Enum.Font.SourceSans
	docBox.TextSize = 18
	docBox.TextColor3 = Color3.fromRGB(20, 24, 32)
	docBox.Text = "Официальное письмо в WordPad (Windows 7)\n\nЗдесь доступно форматирование шрифта, выравнивание абзацев, изменение размера кегля и сохранение документа в формате RTF в папку «Документы»."
	docBox.Parent = page

	local isBold = false
	UIHelpers.createAeroButton(ribbon, "Ж (Жирный)", UDim2.fromOffset(86, 26), UDim2.fromOffset(8, 9), function()
		isBold = not isBold
		docBox.Font = isBold and Enum.Font.SourceSansBold or Enum.Font.SourceSans
	end).TextSize = 13

	UIHelpers.createAeroButton(ribbon, "Кегль +", UDim2.fromOffset(68, 26), UDim2.fromOffset(100, 9), function()
		docBox.TextSize = math.min(30, docBox.TextSize + 2)
	end).TextSize = 13

	UIHelpers.createAeroButton(ribbon, "Кегль -", UDim2.fromOffset(68, 26), UDim2.fromOffset(172, 9), function()
		docBox.TextSize = math.max(12, docBox.TextSize - 2)
	end).TextSize = 13

	UIHelpers.createAeroButton(ribbon, "По центру", UDim2.fromOffset(84, 26), UDim2.fromOffset(246, 9), function()
		docBox.TextXAlignment = (docBox.TextXAlignment == Enum.TextXAlignment.Center) and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center
	end).TextSize = 13

	UIHelpers.createAeroButton(ribbon, "Синий текст", UDim2.fromOffset(92, 26), UDim2.fromOffset(336, 9), function()
		docBox.TextColor3 = (docBox.TextColor3 == Color3.fromRGB(20, 24, 32)) and Color3.fromRGB(16, 78, 168) or Color3.fromRGB(20, 24, 32)
	end).TextSize = 13

	UIHelpers.createAeroButton(ribbon, "Сохранить RTF", UDim2.fromOffset(112, 26), UDim2.fromOffset(434, 9), function()
		fs:saveDocument("Документ_WordPad.rtf", docBox.Text, "RTF Windows")
		SoundFX.playSuccess()
	end).TextSize = 13

	return win
end

-- Инструмент «Ножницы» (Snipping Tool) и Просмотр фотографий с ностальгическим альбомом (#24, #89, #90)
function NotepadApp.openSnipAndGallery(wm: any, fs: any, initialTab: string?)
	local existing = wm:getWindowByApp("snip")
	if existing then
		wm:focusWindow(existing.id)
		return existing
	end

	local win = wm:createWindow({
		id = "app_snip_gallery",
		appId = "snip",
		title = "Ножницы и Просмотр фотографий Windows",
		iconType = "snip",
		width = 640,
		height = 436,
		processName = "SnippingTool.exe",
	})

	local root = win.content
	root.BackgroundColor3 = Color3.fromRGB(238, 244, 252)

	local bar = Instance.new("Frame")
	bar.Size = UDim2.new(1, 0, 0, 42)
	bar.BackgroundColor3 = Color3.fromRGB(224, 234, 248)
	bar.BorderSizePixel = 0
	bar.Parent = root
	UIHelpers.addStroke(bar, Color3.fromRGB(168, 186, 208), 1)

	local selectedIdx = 1

	local previewCard = Instance.new("Frame")
	previewCard.Size = UDim2.new(1, -230, 1, -64)
	previewCard.Position = UDim2.fromOffset(12, 52)
	previewCard.BackgroundColor3 = Color3.fromRGB(26, 36, 52)
	previewCard.BorderSizePixel = 0
	previewCard.Parent = root
	UIHelpers.addCorner(previewCard, 4)
	UIHelpers.addStroke(previewCard, Color3.fromRGB(118, 138, 162), 1)

	local artCanvas = Instance.new("Frame")
	artCanvas.Size = UDim2.new(1, -24, 1, -68)
	artCanvas.Position = UDim2.fromOffset(12, 12)
	artCanvas.BackgroundColor3 = Color3.fromRGB(32, 114, 198)
	artCanvas.BorderSizePixel = 0
	artCanvas.ClipsDescendants = true
	artCanvas.Parent = previewCard
	UIHelpers.addCorner(artCanvas, 3)

	local captionLbl = Instance.new("TextLabel")
	captionLbl.Size = UDim2.new(1, -24, 0, 44)
	captionLbl.Position = UDim2.new(0, 12, 1, -50)
	captionLbl.BackgroundTransparency = 1
	captionLbl.TextWrapped = true
	captionLbl.TextColor3 = Color3.fromRGB(230, 240, 252)
	captionLbl.Font = Enum.Font.SourceSans
	captionLbl.TextSize = 14
	captionLbl.Parent = previewCard

	local listScroll = Instance.new("ScrollingFrame")
	listScroll.Size = UDim2.new(0, 198, 1, -64)
	listScroll.Position = UDim2.new(1, -208, 0, 52)
	listScroll.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	listScroll.BorderSizePixel = 0
	listScroll.ScrollBarThickness = 6
	listScroll.Parent = root
	UIHelpers.addStroke(listScroll, Color3.fromRGB(168, 184, 204), 1)

	local function renderSelected()
		for _, ch in ipairs(artCanvas:GetChildren()) do
			ch:Destroy()
		end
		local pic = fs.pictures[selectedIdx]
		if not pic then
			captionLbl.Text = "Нет снимков в галерее"
			return
		end
		artCanvas.BackgroundColor3 = pic.presetColor or Color3.fromRGB(24, 108, 188)
		UIHelpers.createWin7Flag(artCanvas, UDim2.fromOffset(84, 76), UDim2.fromScale(0.5, 0.48), Vector2.new(0.5, 0.5))
		if pic.strokes then
			for _, st in ipairs(pic.strokes) do
				local seg = Instance.new("Frame")
				seg.Size = UDim2.fromScale(st.w, st.h)
				seg.Position = UDim2.fromScale(st.x, st.y)
				seg.AnchorPoint = Vector2.new(0.5, 0.5)
				seg.Rotation = st.rot or 0
				seg.BackgroundColor3 = st.col
				seg.BorderSizePixel = 0
				seg.Parent = artCanvas
			end
		end
		captionLbl.Text = string.format("%s (%s) • %s\n%s", pic.name, pic.format, pic.created, pic.caption or "")
	end

	local function rebuildGallery()
		for _, ch in ipairs(listScroll:GetChildren()) do
			ch:Destroy()
		end
		for idx, pic in ipairs(fs.pictures) do
			local b = Instance.new("TextButton")
			b.Size = UDim2.new(1, -8, 0, 34)
			b.Position = UDim2.fromOffset(4, 4 + (idx - 1) * 36)
			b.BackgroundColor3 = (idx == selectedIdx) and Color3.fromRGB(206, 232, 255) or Color3.fromRGB(248, 250, 253)
			b.BorderSizePixel = 0
			b.Text = "  " .. pic.name
			b.TextXAlignment = Enum.TextXAlignment.Left
			b.TextTruncate = Enum.TextTruncate.AtEnd
			b.TextColor3 = Color3.fromRGB(22, 30, 44)
			b.Font = Enum.Font.SourceSans
			b.TextSize = 14
			b.Parent = listScroll
			UIHelpers.addCorner(b, 3)
			b.Activated:Connect(function()
				SoundFX.playClick()
				selectedIdx = idx
				rebuildGallery()
				renderSelected()
			end)
		end
		listScroll.CanvasSize = UDim2.fromOffset(0, #fs.pictures * 36 + 8)
		renderSelected()
	end

	UIHelpers.createAeroButton(bar, "Создать снимок экрана (Ножницы)", UDim2.fromOffset(224, 28), UDim2.fromOffset(10, 7), function()
		SoundFX.playShutter()
		local openTitles = {}
		for _, w in ipairs(wm:getOpenWindows()) do
			table.insert(openTitles, w.title)
		end
		local snapName = "Снимок_" .. tostring(#fs.pictures + 1)
		local theme = fs:getTheme()
		fs:savePicture(
			snapName,
			"PNG",
			"Снимок экрана рабочего стола (" .. tostring(#openTitles) .. " активных окон)",
			nil,
			theme.wallpaperMid
		)
		selectedIdx = 1
		rebuildGallery()
	end).TextSize = 13

	UIHelpers.createAeroButton(bar, "Снимок окна (BMP)", UDim2.fromOffset(146, 28), UDim2.fromOffset(242, 7), function()
		SoundFX.playShutter()
		local snapName = "Окно_" .. tostring(#fs.pictures + 1)
		fs:savePicture(snapName, "BMP", "Захваченная область активного окна Aero", nil, Color3.fromRGB(54, 128, 206))
		selectedIdx = 1
		rebuildGallery()
	end).TextSize = 13

	rebuildGallery()
	if initialTab == "snip_now" then
		SoundFX.playShutter()
	end
	return win
end

return NotepadApp
