--!nonstrict
-- Графический редактор Paint из Windows 7 (ленточный интерфейс Ribbon, кисти, фигуры, заливка, обои рабочего стола!)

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
	Color3.fromRGB(239, 228, 176),
	Color3.fromRGB(181, 230, 29),
	Color3.fromRGB(153, 217, 234),
	Color3.fromRGB(112, 146, 190),
	Color3.fromRGB(200, 191, 231),
}

function PaintApp.open(wm: any, fs: any)
	local existing = wm:getWindowByApp("paint")
	if existing then
		wm:focusWindow(existing.id)
		return existing
	end

	local moveConn: RBXScriptConnection? = nil
	local upConn: RBXScriptConnection? = nil

	local win = wm:createWindow({
		id = "app_paint",
		appId = "paint",
		title = "Безымянный — Paint",
		iconType = "paint",
		processName = "mspaint.exe",
		width = 680,
		height = 460,
		onClose = function()
			if moveConn then
				moveConn:Disconnect()
			end
			if upConn then
				upConn:Disconnect()
			end
		end,
	})

	local root = win.content
	root.BackgroundColor3 = Color3.fromRGB(206, 218, 234)

	-- Верхняя полоска вкладок Paint (Синяя кнопка меню + Главная | Вид)
	local topTabs = Instance.new("Frame")
	topTabs.Size = UDim2.new(1, 0, 0, 24)
	topTabs.BackgroundColor3 = Color3.fromRGB(230, 238, 248)
	topTabs.BorderSizePixel = 0
	topTabs.Parent = root

	local blueFileBtn = Instance.new("Frame")
	blueFileBtn.Size = UDim2.fromOffset(48, 20)
	blueFileBtn.Position = UDim2.fromOffset(4, 2)
	blueFileBtn.BackgroundColor3 = Color3.fromRGB(36, 124, 214)
	blueFileBtn.BorderSizePixel = 0
	blueFileBtn.Parent = topTabs
	UIHelpers.addCorner(blueFileBtn, 3)

	local fileIcon = Instance.new("TextLabel")
	fileIcon.Size = UDim2.fromScale(1, 1)
	fileIcon.BackgroundTransparency = 1
	fileIcon.Text = "📋▼"
	fileIcon.TextColor3 = Color3.fromRGB(255, 255, 255)
	fileIcon.Font = Enum.Font.SourceSansBold
	fileIcon.TextSize = 13
	fileIcon.Parent = blueFileBtn

	local homeTab = Instance.new("TextLabel")
	homeTab.Size = UDim2.fromOffset(72, 22)
	homeTab.Position = UDim2.fromOffset(58, 2)
	homeTab.BackgroundColor3 = Color3.fromRGB(246, 250, 255)
	homeTab.BorderSizePixel = 0
	homeTab.Text = "Главная"
	homeTab.TextColor3 = Color3.fromRGB(24, 48, 86)
	homeTab.Font = Enum.Font.SourceSansSemibold
	homeTab.TextSize = 14
	homeTab.Parent = topTabs
	UIHelpers.addCorner(homeTab, 3)

	-- Лента инструментов Ribbon (72 px)
	local ribbon = Instance.new("Frame")
	ribbon.Size = UDim2.new(1, 0, 0, 74)
	ribbon.Position = UDim2.fromOffset(0, 24)
	ribbon.BackgroundColor3 = Color3.fromRGB(244, 248, 254)
	ribbon.BorderSizePixel = 0
	ribbon.Parent = root
	UIHelpers.addGradient(ribbon, Color3.fromRGB(250, 252, 255), Color3.fromRGB(225, 235, 248), 90)
	UIHelpers.addStroke(ribbon, Color3.fromRGB(178, 194, 214), 1)

	local currentTool = "brush" -- brush | eraser | fill | line | rect | circle
	local currentColor = Color3.fromRGB(0, 0, 0)
	local brushSize = 6
	local canvasBgColor = Color3.fromRGB(255, 255, 255)
	local strokesHistory = {} -- { instances = {...}, data = {...} }
	local serializedStrokes = {} -- Для установки на обои рабочего стола!

	-- Холст
	local workspaceBg = Instance.new("Frame")
	workspaceBg.Size = UDim2.new(1, 0, 1, -122)
	workspaceBg.Position = UDim2.fromOffset(0, 98)
	workspaceBg.BackgroundColor3 = Color3.fromRGB(196, 208, 224)
	workspaceBg.BorderSizePixel = 0
	workspaceBg.ClipsDescendants = true
	workspaceBg.Parent = root

	local canvas = Instance.new("Frame")
	canvas.Name = "PaintCanvas"
	canvas.Size = UDim2.new(1, -24, 1, -20)
	canvas.Position = UDim2.fromOffset(12, 10)
	canvas.BackgroundColor3 = canvasBgColor
	canvas.BorderSizePixel = 0
	canvas.ClipsDescendants = true
	canvas.Active = true
	canvas.Parent = workspaceBg
	UIHelpers.addStroke(canvas, Color3.fromRGB(110, 124, 142), 1)

	-- Строка состояния снизу
	local statusBar = Instance.new("Frame")
	statusBar.Size = UDim2.new(1, 0, 0, 24)
	statusBar.Position = UDim2.new(0, 0, 1, -24)
	statusBar.BackgroundColor3 = Color3.fromRGB(234, 240, 248)
	statusBar.BorderSizePixel = 0
	statusBar.Parent = root

	local statusTxt = Instance.new("TextLabel")
	statusTxt.Size = UDim2.new(1, -16, 1, 0)
	statusTxt.Position = UDim2.fromOffset(8, 0)
	statusTxt.BackgroundTransparency = 1
	statusTxt.Text = "Кисть (6 пкс) | Рисуйте мышью по холсту или нажмите «Обои ПК», чтобы поставить рисунок на рабочий стол!"
	statusTxt.TextXAlignment = Enum.TextXAlignment.Left
	statusTxt.TextColor3 = Color3.fromRGB(44, 56, 74)
	statusTxt.Font = Enum.Font.SourceSans
	statusTxt.TextSize = 13
	statusTxt.Parent = statusBar

	-- Кнопки инструментов на ленте
	local toolButtons = {}
	local toolsList = {
		{ id = "brush", label = "🖌️ Кисть", x = 8, y = 6, w = 68 },
		{ id = "eraser", label = "🧽 Ластик", x = 8, y = 38, w = 68 },
		{ id = "fill", label = "🪣 Заливка", x = 80, y = 6, w = 74 },
		{ id = "line", label = "📏 Линия", x = 80, y = 38, w = 74 },
		{ id = "rect", label = "▭ Рамка", x = 158, y = 6, w = 68 },
		{ id = "circle", label = "◯ Круг", x = 158, y = 38, w = 68 },
	}

	local function refreshToolSelection()
		for _, tb in ipairs(toolButtons) do
			local active = (tb.id == currentTool)
			tb.btn.BackgroundColor3 = active and Color3.fromRGB(255, 232, 166) or Color3.fromRGB(244, 248, 255)
			tb.stroke.Color = active and Color3.fromRGB(224, 158, 36) or Color3.fromRGB(168, 184, 204)
		end
	end

	for _, t in ipairs(toolsList) do
		local b = Instance.new("TextButton")
		b.Size = UDim2.fromOffset(t.w, 26)
		b.Position = UDim2.fromOffset(t.x, t.y)
		b.BorderSizePixel = 0
		b.Text = t.label
		b.TextColor3 = Color3.fromRGB(24, 34, 48)
		b.Font = Enum.Font.SourceSans
		b.TextSize = 14
		b.Parent = ribbon
		UIHelpers.addCorner(b, 3)
		local st = UIHelpers.addStroke(b, Color3.fromRGB(168, 184, 204), 1)
		table.insert(toolButtons, { id = t.id, btn = b, stroke = st })

		b.Activated:Connect(function()
			SoundFX.playClick()
			currentTool = t.id
			refreshToolSelection()
			statusTxt.Text = "Инструмент: " .. t.label .. " | Толщина: " .. tostring(brushSize) .. " пкс"
		end)
	end
	refreshToolSelection()

	-- Выбор толщины кисти
	local sizeButtons = {}
	local sizes = { 3, 6, 12, 20 }
	for idx, sz in ipairs(sizes) do
		local sb = Instance.new("TextButton")
		sb.Size = UDim2.fromOffset(30, 26)
		sb.Position = UDim2.fromOffset(234 + ((idx - 1) % 2) * 34, (idx <= 2) and 6 or 38)
		sb.BackgroundColor3 = (sz == brushSize) and Color3.fromRGB(255, 232, 166) or Color3.fromRGB(244, 248, 255)
		sb.BorderSizePixel = 0
		sb.Text = tostring(sz)
		sb.TextColor3 = Color3.fromRGB(24, 34, 48)
		sb.Font = Enum.Font.SourceSansSemibold
		sb.TextSize = 13
		sb.Parent = ribbon
		UIHelpers.addCorner(sb, 3)
		UIHelpers.addStroke(sb, Color3.fromRGB(168, 184, 204), 1)
		table.insert(sizeButtons, { sz = sz, btn = sb })

		sb.Activated:Connect(function()
			SoundFX.playClick()
			brushSize = sz
			for _, item in ipairs(sizeButtons) do
				item.btn.BackgroundColor3 = (item.sz == sz) and Color3.fromRGB(255, 232, 166) or Color3.fromRGB(244, 248, 255)
			end
			statusTxt.Text = "Толщина линии изменена: " .. tostring(sz) .. " пкс"
		end)
	end

	-- Превью активного Цвета 1 + Палитра 20 цветов
	local activeSwatch = Instance.new("Frame")
	activeSwatch.Size = UDim2.fromOffset(34, 54)
	activeSwatch.Position = UDim2.fromOffset(308, 8)
	activeSwatch.BackgroundColor3 = currentColor
	activeSwatch.BorderSizePixel = 0
	activeSwatch.Parent = ribbon
	UIHelpers.addCorner(activeSwatch, 3)
	UIHelpers.addStroke(activeSwatch, Color3.fromRGB(92, 112, 136), 1.5)

	for idx, col in ipairs(PALETTE) do
		local colIdx = (idx - 1) % 10
		local rowIdx = math.floor((idx - 1) / 10)
		local cb = Instance.new("TextButton")
		cb.Size = UDim2.fromOffset(18, 18)
		cb.Position = UDim2.fromOffset(348 + colIdx * 20, 12 + rowIdx * 22)
		cb.BackgroundColor3 = col
		cb.BorderSizePixel = 0
		cb.Text = ""
		cb.Parent = ribbon
		UIHelpers.addCorner(cb, 2)
		UIHelpers.addStroke(cb, Color3.fromRGB(140, 152, 168), 1)

		cb.Activated:Connect(function()
			SoundFX.playClick()
			currentColor = col
			activeSwatch.BackgroundColor3 = col
			if currentTool == "eraser" then
				currentTool = "brush"
				refreshToolSelection()
			end
		end)
	end

	-- Действия: Отменить, Очистить, Обои ПК
	UIHelpers.createAeroButton(ribbon, "↩ Отмена", UDim2.fromOffset(66, 26), UDim2.fromOffset(554, 6), function()
		local last = table.remove(strokesHistory)
		if last then
			for _, inst in ipairs(last.instances) do
				if inst and inst.Parent then
					inst:Destroy()
				end
			end
			if last.serializedCount then
				for _ = 1, last.serializedCount do
					table.remove(serializedStrokes)
				end
			end
		end
	end).TextSize = 13

	UIHelpers.createAeroButton(ribbon, "🗑 Сброс", UDim2.fromOffset(54, 26), UDim2.fromOffset(622, 6), function()
		for _, ch in ipairs(canvas:GetChildren()) do
			if not ch:IsA("UIStroke") then
				ch:Destroy()
			end
		end
		strokesHistory = {}
		serializedStrokes = {}
		canvasBgColor = Color3.fromRGB(255, 255, 255)
		canvas.BackgroundColor3 = canvasBgColor
		statusTxt.Text = "Холст полностью очищен."
	end).TextSize = 13

	UIHelpers.createAeroButton(ribbon, "🖼️ Сделать обоями ПК", UDim2.fromOffset(122, 26), UDim2.fromOffset(554, 38), function()
		fs:setCustomPaintWallpaper(canvasBgColor, serializedStrokes)
		SoundFX.playSuccess()
		statusTxt.Text = "✓ Ваш рисунок установлен как обои рабочего стола Windows 7!"
	end).TextSize = 12

	-- Функции рисования сегментов и фигур
	local function createSegment(parent: Frame, p0: Vector2, p1: Vector2, color: Color3, thickness: number): Frame
		local diff = p1 - p0
		local dist = diff.Magnitude
		local seg = Instance.new("Frame")
		seg.BorderSizePixel = 0
		seg.BackgroundColor3 = color
		if dist < 1 then
			seg.AnchorPoint = Vector2.new(0.5, 0.5)
			seg.Position = UDim2.fromOffset(p0.X, p0.Y)
			seg.Size = UDim2.fromOffset(thickness, thickness)
			UIHelpers.addCorner(seg, 999)
		else
			local mid = (p0 + p1) * 0.5
			local angle = math.deg(math.atan2(diff.Y, diff.X))
			seg.AnchorPoint = Vector2.new(0.5, 0.5)
			seg.Position = UDim2.fromOffset(mid.X, mid.Y)
			seg.Size = UDim2.fromOffset(dist + thickness * 0.6, thickness)
			seg.Rotation = angle
			UIHelpers.addCorner(seg, 999)
		end
		seg.Parent = parent
		return seg
	end

	local isDrawing = false
	local startPt = Vector2.zero
	local lastPt = Vector2.zero
	local currentBatch: { Instance } = {}
	local currentSerializedCount = 0
	local previewShape: Frame? = nil

	local function toCanvasLocal(screenPos: Vector2): Vector2
		local absPos = canvas.AbsolutePosition
		local absSize = canvas.AbsoluteSize
		return Vector2.new(
			math.clamp(screenPos.X - absPos.X, 0, math.max(1, absSize.X)),
			math.clamp(screenPos.Y - absPos.Y, 0, math.max(1, absSize.Y))
		)
	end

	local function recordNormalizedSegment(p0: Vector2, p1: Vector2, col: Color3, thick: number)
		local absSize = canvas.AbsoluteSize
		local cw = math.max(1, absSize.X)
		local ch = math.max(1, absSize.Y)
		if #serializedStrokes < 800 then
			table.insert(serializedStrokes, {
				kind = "seg",
				x0 = p0.X / cw,
				y0 = p0.Y / ch,
				x1 = p1.X / cw,
				y1 = p1.Y / ch,
				color = col,
				thickness = thick,
			})
			currentSerializedCount += 1
		end
	end

	canvas.InputBegan:Connect(function(input)
		if
			input.UserInputType ~= Enum.UserInputType.MouseButton1
			and input.UserInputType ~= Enum.UserInputType.Touch
		then
			return
		end
		wm:focusWindow(win.id)
		local pt = toCanvasLocal(Vector2.new(input.Position.X, input.Position.Y))

		if currentTool == "fill" then
			canvasBgColor = currentColor
			canvas.BackgroundColor3 = canvasBgColor
			SoundFX.playClick()
			statusTxt.Text = "Холст залит выбранным цветом."
			return
		end

		isDrawing = true
		startPt = pt
		lastPt = pt
		currentBatch = {}
		currentSerializedCount = 0

		if currentTool == "brush" or currentTool == "eraser" then
			local drawCol = (currentTool == "eraser") and canvasBgColor or currentColor
			local drawThick = (currentTool == "eraser") and (brushSize * 2) or brushSize
			local dot = createSegment(canvas, pt, pt, drawCol, drawThick)
			table.insert(currentBatch, dot)
			recordNormalizedSegment(pt, pt, drawCol, drawThick)
		else
			local shp = Instance.new("Frame")
			shp.Position = UDim2.fromOffset(pt.X, pt.Y)
			shp.Size = UDim2.fromOffset(2, 2)
			shp.BackgroundTransparency = (currentTool == "line") and 0 or 1
			shp.BackgroundColor3 = currentColor
			shp.BorderSizePixel = 0
			shp.Parent = canvas
			if currentTool == "rect" then
				UIHelpers.addStroke(shp, currentColor, math.max(2, math.floor(brushSize * 0.6)))
			elseif currentTool == "circle" then
				UIHelpers.addCorner(shp, 999)
				UIHelpers.addStroke(shp, currentColor, math.max(2, math.floor(brushSize * 0.6)))
			end
			previewShape = shp
		end
	end)

	moveConn = UserInputService.InputChanged:Connect(function(input)
		if not isDrawing then
			return
		end
		if
			input.UserInputType ~= Enum.UserInputType.MouseMovement
			and input.UserInputType ~= Enum.UserInputType.Touch
		then
			return
		end
		local pt = toCanvasLocal(Vector2.new(input.Position.X, input.Position.Y))
		if currentTool == "brush" or currentTool == "eraser" then
			if (pt - lastPt).Magnitude >= 2 then
				local drawCol = (currentTool == "eraser") and canvasBgColor or currentColor
				local drawThick = (currentTool == "eraser") and (brushSize * 2) or brushSize
				local seg = createSegment(canvas, lastPt, pt, drawCol, drawThick)
				table.insert(currentBatch, seg)
				recordNormalizedSegment(lastPt, pt, drawCol, drawThick)
				lastPt = pt
			end
		elseif previewShape then
			if currentTool == "line" then
				previewShape:Destroy()
				previewShape = createSegment(canvas, startPt, pt, currentColor, brushSize)
			else
				local minX = math.min(startPt.X, pt.X)
				local minY = math.min(startPt.Y, pt.Y)
				local w = math.max(2, math.abs(pt.X - startPt.X))
				local h = math.max(2, math.abs(pt.Y - startPt.Y))
				previewShape.Position = UDim2.fromOffset(minX, minY)
				previewShape.Size = UDim2.fromOffset(w, h)
			end
			lastPt = pt
		end
	end)

	upConn = UserInputService.InputEnded:Connect(function(input)
		if not isDrawing then
			return
		end
		if
			input.UserInputType ~= Enum.UserInputType.MouseButton1
			and input.UserInputType ~= Enum.UserInputType.Touch
		then
			return
		end
		isDrawing = false
		if previewShape then
			table.insert(currentBatch, previewShape)
			if currentTool == "line" then
				recordNormalizedSegment(startPt, lastPt, currentColor, brushSize)
			end
			previewShape = nil
		end
		if #currentBatch > 0 then
			table.insert(strokesHistory, {
				instances = currentBatch,
				serializedCount = currentSerializedCount,
			})
		end
	end)

	-- Публичный метод для программного теста рисования
	win.paintDrawStroke = function(x0: number, y0: number, x1: number, y1: number, col: Color3?)
		local c = col or currentColor
		local s = createSegment(canvas, Vector2.new(x0, y0), Vector2.new(x1, y1), c, brushSize)
		recordNormalizedSegment(Vector2.new(x0, y0), Vector2.new(x1, y1), c, brushSize)
		table.insert(strokesHistory, { instances = { s }, serializedCount = 1 })
	end

	return win
end

return PaintApp
