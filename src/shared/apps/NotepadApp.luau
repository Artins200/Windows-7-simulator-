--!nonstrict
-- Классический Блокнот (Notepad) из Windows 7 с сохранением и открытием .txt файлов

local UIHelpers = require(script.Parent.Parent.UIHelpers)
local SoundFX = require(script.Parent.Parent.SoundFX)

local NotepadApp = {}

function NotepadApp.open(wm: any, fs: any, docName: string?)
	local targetName = docName or "Безымянный.txt"
	local doc = docName and fs:getDocument(docName) or nil

	local win = wm:createWindow({
		id = "app_notepad_" .. string.lower(targetName),
		appId = "notepad",
		title = targetName .. " — Блокнот",
		iconType = "notepad",
		processName = "notepad.exe",
		width = 520,
		height = 370,
	})

	local root = win.content
	root.BackgroundColor3 = Color3.fromRGB(255, 255, 255)

	local topBar = Instance.new("Frame")
	topBar.Size = UDim2.new(1, 0, 0, 32)
	topBar.BackgroundColor3 = Color3.fromRGB(238, 243, 250)
	topBar.BorderSizePixel = 0
	topBar.Parent = root
	UIHelpers.addStroke(topBar, Color3.fromRGB(192, 204, 220), 1)

	local nameInput = Instance.new("TextBox")
	nameInput.Size = UDim2.fromOffset(190, 22)
	nameInput.Position = UDim2.fromOffset(8, 5)
	nameInput.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	nameInput.BorderSizePixel = 0
	nameInput.ClearTextOnFocus = false
	nameInput.Text = doc and doc.name or targetName
	nameInput.TextXAlignment = Enum.TextXAlignment.Left
	nameInput.TextColor3 = Color3.fromRGB(22, 30, 42)
	nameInput.Font = Enum.Font.SourceSans
	nameInput.TextSize = 15
	nameInput.Parent = topBar
	UIHelpers.addCorner(nameInput, 2)
	UIHelpers.addStroke(nameInput, Color3.fromRGB(148, 166, 188), 1)

	local statusLbl = Instance.new("TextLabel")
	statusLbl.Size = UDim2.fromOffset(170, 22)
	statusLbl.Position = UDim2.new(1, -176, 0, 5)
	statusLbl.BackgroundTransparency = 1
	statusLbl.Text = "UTF-8 | Windows (CRLF)"
	statusLbl.TextXAlignment = Enum.TextXAlignment.Right
	statusLbl.TextColor3 = Color3.fromRGB(92, 106, 126)
	statusLbl.Font = Enum.Font.SourceSans
	statusLbl.TextSize = 13
	statusLbl.Parent = topBar

	local editorScroll = Instance.new("ScrollingFrame")
	editorScroll.Size = UDim2.new(1, 0, 1, -32)
	editorScroll.Position = UDim2.fromOffset(0, 32)
	editorScroll.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	editorScroll.BorderSizePixel = 0
	editorScroll.CanvasSize = UDim2.new(0, 0, 0, 480)
	editorScroll.ScrollBarThickness = 10
	editorScroll.Parent = root

	local textBox = Instance.new("TextBox")
	textBox.Size = UDim2.new(1, -20, 0, 460)
	textBox.Position = UDim2.fromOffset(8, 6)
	textBox.BackgroundTransparency = 1
	textBox.ClearTextOnFocus = false
	textBox.MultiLine = true
	textBox.TextWrapped = true
	textBox.TextXAlignment = Enum.TextXAlignment.Left
	textBox.TextYAlignment = Enum.TextYAlignment.Top
	textBox.Text = doc and doc.content or ""
	textBox.PlaceholderText = "Введите текст заметки..."
	textBox.TextColor3 = Color3.fromRGB(18, 22, 28)
	textBox.Font = Enum.Font.RobotoMono
	textBox.TextSize = 14
	textBox.Parent = editorScroll

	UIHelpers.createAeroButton(topBar, "💾 Сохранить", UDim2.fromOffset(96, 22), UDim2.fromOffset(206, 5), function()
		local saved = fs:saveDocument(nameInput.Text, textBox.Text)
		nameInput.Text = saved.name
		win:setTitle(saved.name .. " — Блокнот")
		statusLbl.Text = "✓ Сохранено!"
		SoundFX.playSuccess()
	end).TextSize = 14

	UIHelpers.createAeroButton(topBar, "📄 Новый", UDim2.fromOffset(72, 22), UDim2.fromOffset(308, 5), function()
		nameInput.Text = "заметка_" .. tostring(#fs.documents + 1) .. ".txt"
		textBox.Text = ""
		win:setTitle(nameInput.Text .. " — Блокнот")
	end).TextSize = 14

	return win
end

return NotepadApp
