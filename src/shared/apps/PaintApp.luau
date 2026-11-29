--!nonstrict
-- Графический редактор Windows 7 Paint (mspaint.exe) с лентой Ribbon
-- Кисти, аэрограф, фигуры, ластик, сохранение в PNG/BMP в библиотеку «Изображения» и установка обоев

local UserInputService = game:GetService("UserInputService")
local UIHelpers = require(script.Parent.Parent.UIHelpers)
local SoundFX = require(script.Parent.Parent.SoundFX)

local PaintApp = {}

local PALETTE = {
	Color3.fromRGB(0, 0, 0),
	Color3.fromRGB(127, 127, 127),
	Color3.fromRGB(136, 0, 21),
	Color3.fromRGB(237, 28, 36),
	Color3.fromRGB(255, 127, 39),
	Color3.fromRGB(255, 242, 0),
	Color3.fromRGB(34, 177, 76),
	Color3.fromRGB(0, 162, 232),
	Color3.fromRGB(63, 72, 204),
	Color3.fromRGB(163, 73, 164),
	Color3.fromRGB(255, 255, 255),
	Color3.fromRGB(195, 195, 195),
	Color3.fromRGB(185, 122, 87),
	Color3.fromRGB(255, 174, 201),
	Color3.fromRGB(255, 201, 14),
	Color3.fromRGB(153, 217, 234),
}

function PaintApp.open(wm: any, fs: any)
	local existing = wm:getWindowByApp("paint")
	if existing then
		wm:focusWindow(existing.id)
		return existing
	end

	local win = wm:createWindow({
		id = "app_paint",
		appId = "paint",
		title = "Безымянный — Paint",
		iconType = "paint",
		width = 736,
		height = 492,
		processName = "mspaint.exe",
	})

	local root = win.content
	root.BackgroundColor3 = Color3.fromRGB(207, 219, 235)

	local ribbon = Instance.new("Frame")
	ribbon.Size = UDim2.new(1, 0, 0, 74)
	ribbon.BackgroundColor3 = Color3.fromRGB(238, 244, 252)
	ribbon.BorderSizePixel = 0
	ribbon.Parent = root
	UIHelpers.addGradient(ribbon, Color3.fromRGB(248, 252, 255), Color3.fromRGB(218, 229, 244), 90)
	UIHelpers.addStroke(ribbon, Color3.fromRGB(170, 186, 206), 1)

	local currentTool = "brush" -- brush | airbrush | eraser | line | rect | fill
	local currentColor = PALETTE[8]
	local brushThickness = 6
	local canvasBgColor = Color3.fromRGB(255, 255, 255)
	local strokeHistory = {}
	local normalizedStrokes = {}

	local statusLbl = Instance.new("TextLabel")
	statusLbl.Size = UDim2.new(1, -16, 0, 20)
	statusLbl.Position = UDim2.new(0, 8, 1, -21)
	statusLbl.BackgroundTransparency = 1
	statusLbl.Text = "Холст: 690 x 370 пикс. | Инструмент: Кисть | Сохранение в PNG / BMP"
	statusLbl.TextXAlignment = Enum.TextXAlignment.Left
	statusLbl.TextColor3 = Color3.fromRGB(52, 66, 86)
	statusLbl.Font = Enum.Font.SourceSans
	statusLbl.TextSize = 13
	statusLbl.Parent = root

	local tools = {
		{ id = "brush", label = "Кисть" },
		{ id = "airbrush", label = "Спрей" },
		{ id = "eraser", label = "Ластик" },
		{ id = "line", label = "Линия" },
		{ id = "rect", label = "Фигура" },
		{ id = "fill", label = "Заливка" },
	}

	local toolBtns = {}
	for idx, t in ipairs(tools) do
		local col = math.floor((idx - 1) / 2)
		local row = (idx - 1) % 2
		local b = UIHelpers.createAeroButton(
			ribbon,
			t.label,
			UDim2.fromOffset(66, 26),
			UDim2.fromOffset(8 + col * 70, 8 + row * 30),
			function()
				currentTool = t.id
				statusLbl.Text = "Активный инструмент: " .. t.label
				for _, tb in ipairs(toolBtns) do
					tb.btn.TextColor3 = (tb.id == currentTool) and Color3.fromRGB(0, 88, 184) or Color3.fromRGB(24, 32, 44)
					tb.btn.Font = (tb.id == currentTool) and Enum.Font.SourceSansBold or Enum.Font.SourceSans
				end
			end
		)
		b.TextSize = 13
		if t.id == "brush" then
			b.TextColor3 = Color3.fromRGB(0, 88, 184)
			b.Font = Enum.Font.SourceSansBold
		end
		table.insert(toolBtns, { id = t.id, btn = b })
	end

	local sizes = { { px = 3, label = "Тонко" }, { px = 6, label = "Средне" }, { px = 12, label = "Широко" } }
	for idx, sz in ipairs(sizes) do
		local sb = UIHelpers.createAeroButton(
			ribbon,
			sz.label,
			UDim2.fromOffset(54, 18),
			UDim2.fromOffset(222, 6 + (idx - 1) * 21),
			function()
				brushThickness = sz.px
				statusLbl.Text = "Толщина линии: " .. tostring(sz.px) .. " пикс."
			end
		)
		sb.TextSize = 12
	end

	local activeSw = Instance.new("Frame")
	activeSw.Size = UDim2.fromOffset(26, 52)
	activeSw.Position = UDim2.fromOffset(284, 10)
	activeSw.BackgroundColor3 = currentColor
	activeSw.BorderSizePixel = 0
	activeSw.Parent = ribbon
	UIHelpers.addCorner(activeSw, 3)
	UIHelpers.addStroke(activeSw, Color3.fromRGB(68, 82, 102), 1.4)

	for idx, col in ipairs(PALETTE) do
		local r = (idx <= 8) and 0 or 1
		local c = ((idx - 1) % 8)
		local sw = Instance.new("TextButton")
		sw.Size = UDim2.fromOffset(18, 18)
		sw.Position = UDim2.fromOffset(316 + c * 21, 12 + r * 22)
		sw.BackgroundColor3 = col
		sw.BorderSizePixel = 0
		sw.Text = ""
		sw.Parent = ribbon
		UIHelpers.addCorner(sw, 2)
		UIHelpers.addStroke(sw, Color3.fromRGB(118, 128, 142), 1)
		sw.Activated:Connect(function()
			SoundFX.playClick()
			currentColor = col
			activeSw.BackgroundColor3 = col
			if currentTool == "eraser" then
				currentTool = "brush"
			end
		end)
	end

	local canvasBorder = Instance.new("Frame")
	canvasBorder.Size = UDim2.new(1, -24, 1, -104)
	canvasBorder.Position = UDim2.fromOffset(12, 80)
	canvasBorder.BackgroundColor3 = canvasBgColor
	canvasBorder.BorderSizePixel = 0
	canvasBorder.ClipsDescendants = true
	canvasBorder.Active = true
	canvasBorder.Parent = root
	UIHelpers.addStroke(canvasBorder, Color3.fromRGB(132, 148, 168), 1)

	-- Кнопки сохранения PNG / BMP, отмены, очистки и обоев (#21, #58)
	local savePngBtn = UIHelpers.createAeroButton(ribbon, "Сохранить PNG", UDim2.fromOffset(104, 24), UDim2.fromOffset(490, 6), function()
		local fname = "Рисунок_" .. tostring(#fs.pictures + 1)
		fs:savePicture(fname, "PNG", "Рисунок из Paint (PNG)", table.clone(normalizedStrokes), canvasBgColor)
		win:setTitle(fname .. ".png — Paint")
		statusLbl.Text = "Файл сохранён в библиотеку «Изображения»: " .. fname .. ".png"
	end)
	savePngBtn.TextSize = 12

	local saveBmpBtn = UIHelpers.createAeroButton(ribbon, "Сохранить BMP", UDim2.fromOffset(104, 24), UDim2.fromOffset(598, 6), function()
		local fname = "Рисунок_" .. tostring(#fs.pictures + 1)
		fs:savePicture(fname, "BMP", "Точечный рисунок 24-бит (BMP)", table.clone(normalizedStrokes), canvasBgColor)
		win:setTitle(fname .. ".bmp — Paint")
		statusLbl.Text = "Файл сохранён в формате 24-разрядного рисунка BMP: " .. fname .. ".bmp"
	end)
	saveBmpBtn.TextSize = 12

	local undoBtn = UIHelpers.createAeroButton(ribbon, "Отменить", UDim2.fromOffset(72, 24), UDim2.fromOffset(490, 36), function()
		local last = table.remove(strokeHistory)
		table.remove(normalizedStrokes)
		if last and last.Parent then
			last:Destroy()
		end
	end)
	undoBtn.TextSize = 12

	local clearBtn = UIHelpers.createAeroButton(ribbon, "Очистить", UDim2.fromOffset(68, 24), UDim2.fromOffset(566, 36), function()
		for _, ch in ipairs(canvasBorder:GetChildren()) do
			if ch:IsA("Frame") then
				ch:Destroy()
			end
		end
		strokeHistory = {}
		normalizedStrokes = {}
		canvasBgColor = Color3.fromRGB(255, 255, 255)
		canvasBorder.BackgroundColor3 = canvasBgColor
	end)
	clearBtn.TextSize = 12

	local wallBtn = UIHelpers.createAeroButton(ribbon, "На обои", UDim2.fromOffset(64, 24), UDim2.fromOffset(638, 36), function()
		fs.customWallpaperBg = canvasBgColor
		local copy = {}
		for _, s in ipairs(normalizedStrokes) do
			table.insert(copy, table.clone(s))
		end
		if #copy == 0 then
			table.insert(copy, { x = 0.5, y = 0.5, w = 0.001, h = 0.001, rot = 0, col = canvasBgColor })
		end
		fs.customWallpaperStrokes = copy
		fs:emitChanged("wallpaper")
		SoundFX.playSuccess()
		statusLbl.Text = "Изображение установлено фоновым рисунком рабочего стола Windows 7."
	end)
	wallBtn.TextSize = 12

	local function drawSegment(p0: Vector2, p1: Vector2, color: Color3, thickness: number)
		local cSize = canvasBorder.AbsoluteSize
		if cSize.X < 10 or cSize.Y < 10 then
			cSize = Vector2.new(690, 370)
		end
		local diff = p1 - p0
		local dist = math.max(thickness, diff.Magnitude)
		local mid = (p0 + p1) * 0.5
		local angle = math.deg(math.atan2(diff.Y, diff.X))

		local seg = Instance.new("Frame")
		seg.Size = UDim2.fromOffset(dist + thickness * 0.4, thickness)
		seg.Position = UDim2.fromOffset(mid.X, mid.Y)
		seg.AnchorPoint = Vector2.new(0.5, 0.5)
		seg.Rotation = angle
		seg.BackgroundColor3 = color
		seg.BorderSizePixel = 0
		seg.Parent = canvasBorder
		UIHelpers.addCorner(seg, 99)

		table.insert(strokeHistory, seg)
		table.insert(normalizedStrokes, {
			x = mid.X / cSize.X,
			y = mid.Y / cSize.Y,
			w = (dist + thickness * 0.4) / cSize.X,
			h = math.max(0.006, thickness / cSize.Y),
			rot = angle,
			col = color,
		})
	end

	local function drawRectShape(p0: Vector2, p1: Vector2, color: Color3)
		local cSize = canvasBorder.AbsoluteSize
		if cSize.X < 10 then cSize = Vector2.new(690, 370) end
		local minX = math.min(p0.X, p1.X)
		local minY = math.min(p0.Y, p1.Y)
		local w = math.max(6, math.abs(p1.X - p0.X))
		local h = math.max(6, math.abs(p1.Y - p0.Y))

		local r = Instance.new("Frame")
		r.Size = UDim2.fromOffset(w, h)
		r.Position = UDim2.fromOffset(minX + w * 0.5, minY + h * 0.5)
		r.AnchorPoint = Vector2.new(0.5, 0.5)
		r.BackgroundColor3 = color
		r.BorderSizePixel = 0
		r.Parent = canvasBorder
		table.insert(strokeHistory, r)
		table.insert(normalizedStrokes, {
			x = (minX + w * 0.5) / cSize.X,
			y = (minY + h * 0.5) / cSize.Y,
			w = w / cSize.X,
			h = h / cSize.Y,
			rot = 0,
			col = color,
		})
	end

	local isDrawing = false
	local startPt = Vector2.zero
	local lastPt = Vector2.zero

	local function toLocal(inputPos: Vector3): Vector2
		local abs = canvasBorder.AbsolutePosition
		return Vector2.new(inputPos.X - abs.X, inputPos.Y - abs.Y)
	end

	canvasBorder.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			local pt = toLocal(input.Position)
			if currentTool == "fill" then
				SoundFX.playClick()
				canvasBgColor = currentColor
				canvasBorder.BackgroundColor3 = currentColor
				return
			end
			isDrawing = true
			startPt = pt
			lastPt = pt
			if currentTool == "brush" or currentTool == "eraser" or currentTool == "airbrush" then
				local col = (currentTool == "eraser") and canvasBgColor or currentColor
				local th = (currentTool == "eraser") and (brushThickness * 2.2) or brushThickness
				drawSegment(pt, pt, col, th)
			end
		end
	end)

	local moveConn = UserInputService.InputChanged:Connect(function(input)
		if not isDrawing or not win.frame or not win.frame.Parent then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			local pt = toLocal(input.Position)
			if currentTool == "brush" or currentTool == "eraser" then
				local col = (currentTool == "eraser") and canvasBgColor or currentColor
				local th = (currentTool == "eraser") and (brushThickness * 2.2) or brushThickness
				drawSegment(lastPt, pt, col, th)
				lastPt = pt
			elseif currentTool == "airbrush" then
				for i = 1, 3 do
					local jitter = Vector2.new((i - 2) * brushThickness, ((i * 7) % 5 - 2) * 3)
					drawSegment(pt + jitter, pt + jitter, currentColor, 2.5)
				end
				lastPt = pt
			end
		end
	end)

	local endConn = UserInputService.InputEnded:Connect(function(input)
		if isDrawing and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
			local pt = toLocal(input.Position)
			if currentTool == "line" then
				drawSegment(startPt, pt, currentColor, brushThickness)
			elseif currentTool == "rect" then
				drawRectShape(startPt, pt, currentColor)
			end
			isDrawing = false
		end
	end)

	win.onClose = function()
		isDrawing = false
		if moveConn then moveConn:Disconnect() end
		if endConn then endConn:Disconnect() end
	end

	win.paintDrawStroke = function(x0: number, y0: number, x1: number, y1: number)
		drawSegment(Vector2.new(x0, y0), Vector2.new(x1, y1), currentColor, brushThickness)
	end

	return win
end

return PaintApp
