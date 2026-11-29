--!nonstrict
-- Библиотека аутентичных компонентов интерфейса Windows 7 Aero Glass (PresentationFramework.Aero)
-- Многослойные стеклянные блики, тени окон, двухслойные глянцевые кнопки, прогресс-бары и 36 векторных иконок

local SoundFX = require(script.Parent.SoundFX)

local UIHelpers = {}

function UIHelpers.addCorner(parent: GuiObject, radiusPx: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radiusPx)
	c.Parent = parent
	return c
end

function UIHelpers.addStroke(parent: GuiObject, color: Color3, thickness: number?, transparency: number?)
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = thickness or 1
	s.Transparency = transparency or 0
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
	return s
end

function UIHelpers.addGradient(parent: GuiObject, c0: Color3, c1: Color3, rotation: number?, midColor: Color3?)
	local g = Instance.new("UIGradient")
	if midColor then
		g.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, c0),
			ColorSequenceKeypoint.new(0.49, midColor),
			ColorSequenceKeypoint.new(0.51, Color3.new(math.max(0, midColor.R - 0.06), math.max(0, midColor.G - 0.05), math.max(0, midColor.B - 0.04))),
			ColorSequenceKeypoint.new(1, c1),
		})
	else
		g.Color = ColorSequence.new(c0, c1)
	end
	g.Rotation = rotation or 90
	g.Parent = parent
	return g
end

-- Мягкая многослойная тень вокруг окон и всплывающих панелей Windows 7 DWM
function UIHelpers.addDropShadow(parent: GuiObject, zIndexOffset: number?)
	local shadow = Instance.new("Frame")
	shadow.Name = "DwmShadow"
	shadow.Size = UDim2.new(1, 14, 1, 14)
	shadow.Position = UDim2.fromOffset(-7, -5)
	shadow.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	shadow.BackgroundTransparency = 0.72
	shadow.BorderSizePixel = 0
	shadow.ZIndex = math.max(1, (parent.ZIndex or 2) + (zIndexOffset or -1))
	shadow.Active = false
	shadow.Parent = parent
	UIHelpers.addCorner(shadow, 10)
	return shadow
end

-- Диагональные стеклянные отражения Aero Glass (эффект преломления света DWM)
function UIHelpers.addAeroGlassStreaks(parent: GuiObject)
	local holder = Instance.new("Frame")
	holder.Name = "AeroReflections"
	holder.Size = UDim2.fromScale(1, 1)
	holder.BackgroundTransparency = 1
	holder.ClipsDescendants = true
	holder.Active = false
	holder.Parent = parent

	local streakSpecs = {
		{ x = 0.08, w = 0.14, tr = 0.86 },
		{ x = 0.27, w = 0.06, tr = 0.90 },
		{ x = 0.64, w = 0.18, tr = 0.88 },
	}
	for i, sp in ipairs(streakSpecs) do
		local st = Instance.new("Frame")
		st.Name = "Streak" .. tostring(i)
		st.Size = UDim2.fromScale(sp.w, 1.8)
		st.Position = UDim2.fromScale(sp.x, -0.4)
		st.Rotation = 26
		st.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		st.BackgroundTransparency = sp.tr
		st.BorderSizePixel = 0
		st.Active = false
		st.Parent = holder
	end
	return holder
end

-- Четырёхцветный глянцевый флаг Windows 7
function UIHelpers.createWin7Flag(parent: Instance, size: UDim2, position: UDim2?, anchorPoint: Vector2?)
	local holder = Instance.new("Frame")
	holder.Name = "Win7Flag"
	holder.BackgroundTransparency = 1
	holder.Size = size
	holder.Position = position or UDim2.fromScale(0.5, 0.5)
	holder.AnchorPoint = anchorPoint or Vector2.new(0.5, 0.5)
	holder.Rotation = -9
	holder.Parent = parent

	local panes = {
		{ name = "Red", pos = UDim2.fromScale(0.04, 0.04), c0 = Color3.fromRGB(255, 118, 72), c1 = Color3.fromRGB(218, 52, 18) },
		{ name = "Green", pos = UDim2.fromScale(0.53, 0.07), c0 = Color3.fromRGB(172, 238, 52), c1 = Color3.fromRGB(104, 174, 8) },
		{ name = "Blue", pos = UDim2.fromScale(0.04, 0.53), c0 = Color3.fromRGB(68, 202, 255), c1 = Color3.fromRGB(0, 134, 224) },
		{ name = "Yellow", pos = UDim2.fromScale(0.53, 0.56), c0 = Color3.fromRGB(255, 228, 70), c1 = Color3.fromRGB(238, 168, 0) },
	}

	for _, p in ipairs(panes) do
		local pane = Instance.new("Frame")
		pane.Name = p.name
		pane.Size = UDim2.fromScale(0.43, 0.41)
		pane.Position = p.pos
		pane.BorderSizePixel = 0
		pane.BackgroundColor3 = p.c0
		pane.Parent = holder
		UIHelpers.addCorner(pane, 3)
		UIHelpers.addGradient(pane, p.c0, p.c1, 125)

		local gloss = Instance.new("Frame")
		gloss.Size = UDim2.new(1, -2, 0.45, 0)
		gloss.Position = UDim2.fromOffset(1, 1)
		gloss.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		gloss.BackgroundTransparency = 0.68
		gloss.BorderSizePixel = 0
		gloss.Parent = pane
		UIHelpers.addCorner(gloss, 2)
	end

	return holder
end

-- Рамка аватара пользователя Windows 7 (стеклянная окантовка + процедурный рисунок без эмодзи)
function UIHelpers.createAvatarTile(parent: Instance, avatarSpec: any, size: UDim2, pos: UDim2?, anchor: Vector2?)
	local spec = avatarSpec or { id = "flower", bg = Color3.fromRGB(232, 126, 28), accent = Color3.fromRGB(255, 222, 92) }
	local outer = Instance.new("Frame")
	outer.Name = "UserTile"
	outer.Size = size
	outer.Position = pos or UDim2.fromOffset(0, 0)
	outer.AnchorPoint = anchor or Vector2.new(0, 0)
	outer.BackgroundColor3 = Color3.fromRGB(236, 244, 252)
	outer.BackgroundTransparency = 0.14
	outer.BorderSizePixel = 0
	outer.Parent = parent
	UIHelpers.addCorner(outer, 5)
	UIHelpers.addStroke(outer, Color3.fromRGB(122, 148, 178), 1.4)

	local inner = Instance.new("Frame")
	inner.Size = UDim2.new(1, -8, 1, -8)
	inner.Position = UDim2.fromOffset(4, 4)
	inner.BackgroundColor3 = spec.bg or Color3.fromRGB(48, 112, 186)
	inner.BorderSizePixel = 0
	inner.ClipsDescendants = true
	inner.Parent = outer
	UIHelpers.addCorner(inner, 3)
	UIHelpers.addGradient(inner, spec.bg or Color3.fromRGB(48, 112, 186), Color3.fromRGB(24, 42, 68), 135)

	if spec.id == "flower" then
		for a = 0, 150, 30 do
			local petal = Instance.new("Frame")
			petal.Size = UDim2.fromScale(0.24, 0.72)
			petal.Position = UDim2.fromScale(0.5, 0.54)
			petal.AnchorPoint = Vector2.new(0.5, 0.5)
			petal.Rotation = a
			petal.BackgroundColor3 = Color3.fromRGB(255, 178, 46)
			petal.BorderSizePixel = 0
			petal.Parent = inner
			UIHelpers.addCorner(petal, 99)
		end
		local core = Instance.new("Frame")
		core.Size = UDim2.fromScale(0.28, 0.28)
		core.Position = UDim2.fromScale(0.5, 0.54)
		core.AnchorPoint = Vector2.new(0.5, 0.5)
		core.BackgroundColor3 = Color3.fromRGB(98, 44, 12)
		core.BorderSizePixel = 0
		core.Parent = inner
		UIHelpers.addCorner(core, 99)
	else
		-- Классический силуэт пользователя + акцентное свечение
		local head = Instance.new("Frame")
		head.Size = UDim2.fromScale(0.34, 0.34)
		head.Position = UDim2.fromScale(0.5, 0.34)
		head.AnchorPoint = Vector2.new(0.5, 0.5)
		head.BackgroundColor3 = spec.accent or Color3.fromRGB(235, 245, 255)
		head.BorderSizePixel = 0
		head.Parent = inner
		UIHelpers.addCorner(head, 99)

		local shoulders = Instance.new("Frame")
		shoulders.Size = UDim2.fromScale(0.68, 0.44)
		shoulders.Position = UDim2.fromScale(0.5, 0.82)
		shoulders.AnchorPoint = Vector2.new(0.5, 0.5)
		shoulders.BackgroundColor3 = spec.accent or Color3.fromRGB(235, 245, 255)
		shoulders.BorderSizePixel = 0
		shoulders.Parent = inner
		UIHelpers.addCorner(shoulders, 99)
	end

	local glass = Instance.new("Frame")
	glass.Size = UDim2.new(1, 0, 0.42, 0)
	glass.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	glass.BackgroundTransparency = 0.74
	glass.BorderSizePixel = 0
	glass.Parent = inner

	return outer
end

-- Вспомогательный бейдж для строгих векторных пиктограмм
local function makeVectorPlate(box: Frame, c0: Color3, c1: Color3, strokeCol: Color3, radius: number, labelText: string?, textColor: Color3?)
	local plate = Instance.new("Frame")
	plate.Size = UDim2.fromScale(0.84, 0.84)
	plate.Position = UDim2.fromScale(0.5, 0.5)
	plate.AnchorPoint = Vector2.new(0.5, 0.5)
	plate.BackgroundColor3 = c0
	plate.BorderSizePixel = 0
	plate.Parent = box
	UIHelpers.addCorner(plate, radius)
	UIHelpers.addGradient(plate, c0, c1, 125)
	UIHelpers.addStroke(plate, strokeCol, 1.3)

	local shine = Instance.new("Frame")
	shine.Size = UDim2.new(1, -2, 0.44, 0)
	shine.Position = UDim2.fromOffset(1, 1)
	shine.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	shine.BackgroundTransparency = 0.72
	shine.BorderSizePixel = 0
	shine.Parent = plate
	UIHelpers.addCorner(shine, math.max(1, radius - 1))

	if labelText and #labelText > 0 then
		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.fromScale(0.88, 0.78)
		lbl.Position = UDim2.fromScale(0.06, 0.11)
		lbl.BackgroundTransparency = 1
		lbl.Text = labelText
		lbl.TextColor3 = textColor or Color3.fromRGB(255, 255, 255)
		lbl.Font = Enum.Font.GothamBold
		lbl.TextScaled = true
		lbl.Parent = plate
	end
	return plate
end

-- 36 процедурных векторных иконок Windows 7 (без единого эмодзи!)
function UIHelpers.createAppIcon(parent: Instance, iconType: string, size: UDim2?, pos: UDim2?, anchor: Vector2?)
	local box = Instance.new("Frame")
	box.Name = "Icon_" .. tostring(iconType)
	box.BackgroundTransparency = 1
	box.Size = size or UDim2.fromOffset(32, 32)
	box.Position = pos or UDim2.fromScale(0.5, 0.5)
	box.AnchorPoint = anchor or Vector2.new(0.5, 0.5)
	box.Parent = parent

	if iconType == "ie" then
		local circle = Instance.new("Frame")
		circle.Size = UDim2.fromScale(0.84, 0.84)
		circle.Position = UDim2.fromScale(0.5, 0.5)
		circle.AnchorPoint = Vector2.new(0.5, 0.5)
		circle.BackgroundColor3 = Color3.fromRGB(32, 158, 245)
		circle.BorderSizePixel = 0
		circle.Parent = box
		UIHelpers.addCorner(circle, 999)
		UIHelpers.addGradient(circle, Color3.fromRGB(122, 222, 255), Color3.fromRGB(12, 98, 196), 90)
		UIHelpers.addStroke(circle, Color3.fromRGB(10, 68, 144), 1.2)

		local ring = Instance.new("Frame")
		ring.Size = UDim2.fromScale(1.04, 0.30)
		ring.Position = UDim2.fromScale(0.5, 0.52)
		ring.AnchorPoint = Vector2.new(0.5, 0.5)
		ring.Rotation = -26
		ring.BackgroundTransparency = 1
		ring.Parent = box
		UIHelpers.addCorner(ring, 999)
		UIHelpers.addStroke(ring, Color3.fromRGB(255, 204, 44), 2.2)

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.fromScale(1, 1)
		lbl.Position = UDim2.fromScale(0, -0.04)
		lbl.BackgroundTransparency = 1
		lbl.Text = "e"
		lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
		lbl.Font = Enum.Font.GothamBold
		lbl.TextScaled = true
		lbl.Parent = circle

	elseif iconType == "computer" then
		local mon = Instance.new("Frame")
		mon.Size = UDim2.fromScale(0.84, 0.62)
		mon.Position = UDim2.fromScale(0.5, 0.38)
		mon.AnchorPoint = Vector2.new(0.5, 0.5)
		mon.BackgroundColor3 = Color3.fromRGB(54, 158, 238)
		mon.BorderSizePixel = 0
		mon.Parent = box
		UIHelpers.addCorner(mon, 3)
		UIHelpers.addGradient(mon, Color3.fromRGB(138, 222, 255), Color3.fromRGB(16, 88, 168), 115)
		UIHelpers.addStroke(mon, Color3.fromRGB(46, 56, 70), 2)

		local neck = Instance.new("Frame")
		neck.Size = UDim2.fromScale(0.18, 0.14)
		neck.Position = UDim2.fromScale(0.5, 0.72)
		neck.AnchorPoint = Vector2.new(0.5, 0.5)
		neck.BackgroundColor3 = Color3.fromRGB(154, 166, 182)
		neck.BorderSizePixel = 0
		neck.Parent = box

		local stand = Instance.new("Frame")
		stand.Size = UDim2.fromScale(0.48, 0.11)
		stand.Position = UDim2.fromScale(0.5, 0.82)
		stand.AnchorPoint = Vector2.new(0.5, 0.5)
		stand.BackgroundColor3 = Color3.fromRGB(192, 204, 218)
		stand.BorderSizePixel = 0
		stand.Parent = box
		UIHelpers.addCorner(stand, 2)
		UIHelpers.addStroke(stand, Color3.fromRGB(88, 98, 112), 1)

	elseif iconType == "recycle" or iconType == "recycle_full" then
		local rim = Instance.new("Frame")
		rim.Size = UDim2.fromScale(0.74, 0.14)
		rim.Position = UDim2.fromScale(0.5, 0.18)
		rim.AnchorPoint = Vector2.new(0.5, 0.5)
		rim.BackgroundColor3 = Color3.fromRGB(210, 232, 248)
		rim.BorderSizePixel = 0
		rim.Parent = box
		UIHelpers.addCorner(rim, 3)
		UIHelpers.addStroke(rim, Color3.fromRGB(86, 132, 168), 1.2)

		local bin = Instance.new("Frame")
		bin.Size = UDim2.fromScale(0.66, 0.68)
		bin.Position = UDim2.fromScale(0.5, 0.56)
		bin.AnchorPoint = Vector2.new(0.5, 0.5)
		bin.BackgroundColor3 = Color3.fromRGB(184, 220, 244)
		bin.BackgroundTransparency = 0.16
		bin.BorderSizePixel = 0
		bin.Parent = box
		UIHelpers.addCorner(bin, 4)
		UIHelpers.addStroke(bin, Color3.fromRGB(88, 136, 172), 1.4)

		if iconType == "recycle_full" then
			local paper = Instance.new("Frame")
			paper.Size = UDim2.fromScale(0.46, 0.24)
			paper.Position = UDim2.fromScale(0.5, 0.20)
			paper.AnchorPoint = Vector2.new(0.5, 0.5)
			paper.Rotation = 14
			paper.BackgroundColor3 = Color3.fromRGB(252, 252, 255)
			paper.BorderSizePixel = 0
			paper.Parent = box
			UIHelpers.addStroke(paper, Color3.fromRGB(154, 168, 186), 1)
		end

		for i = 1, 3 do
			local arrow = Instance.new("Frame")
			arrow.Size = UDim2.fromScale(0.36, 0.10)
			arrow.Position = UDim2.fromScale(0.5, 0.54)
			arrow.AnchorPoint = Vector2.new(0.5, 0.5)
			arrow.Rotation = (i - 1) * 120
			arrow.BackgroundColor3 = Color3.fromRGB(42, 168, 76)
			arrow.BorderSizePixel = 0
			arrow.Parent = bin
		end

	elseif iconType == "paint" then
		local pal = Instance.new("Frame")
		pal.Size = UDim2.fromScale(0.84, 0.76)
		pal.Position = UDim2.fromScale(0.5, 0.54)
		pal.AnchorPoint = Vector2.new(0.5, 0.5)
		pal.BackgroundColor3 = Color3.fromRGB(246, 232, 198)
		pal.BorderSizePixel = 0
		pal.Parent = box
		UIHelpers.addCorner(pal, 999)
		UIHelpers.addStroke(pal, Color3.fromRGB(162, 122, 72), 1.4)

		local dots = {
			{ pos = UDim2.fromScale(0.20, 0.28), col = Color3.fromRGB(228, 48, 48) },
			{ pos = UDim2.fromScale(0.50, 0.16), col = Color3.fromRGB(42, 138, 234) },
			{ pos = UDim2.fromScale(0.70, 0.44), col = Color3.fromRGB(48, 180, 74) },
			{ pos = UDim2.fromScale(0.32, 0.62), col = Color3.fromRGB(242, 182, 24) },
		}
		for _, d in ipairs(dots) do
			local dot = Instance.new("Frame")
			dot.Size = UDim2.fromScale(0.22, 0.24)
			dot.Position = d.pos
			dot.BackgroundColor3 = d.col
			dot.BorderSizePixel = 0
			dot.Parent = pal
			UIHelpers.addCorner(dot, 999)
		end

		local brush = Instance.new("Frame")
		brush.Size = UDim2.fromScale(0.15, 0.84)
		brush.Position = UDim2.fromScale(0.68, 0.42)
		brush.AnchorPoint = Vector2.new(0.5, 0.5)
		brush.Rotation = 34
		brush.BackgroundColor3 = Color3.fromRGB(188, 104, 36)
		brush.BorderSizePixel = 0
		brush.Parent = box
		UIHelpers.addCorner(brush, 3)

	elseif iconType == "calculator" then
		local calc = Instance.new("Frame")
		calc.Size = UDim2.fromScale(0.74, 0.88)
		calc.Position = UDim2.fromScale(0.5, 0.5)
		calc.AnchorPoint = Vector2.new(0.5, 0.5)
		calc.BackgroundColor3 = Color3.fromRGB(204, 222, 242)
		calc.BorderSizePixel = 0
		calc.Parent = box
		UIHelpers.addCorner(calc, 4)
		UIHelpers.addStroke(calc, Color3.fromRGB(76, 106, 140), 1.4)

		local lcd = Instance.new("Frame")
		lcd.Size = UDim2.fromScale(0.78, 0.24)
		lcd.Position = UDim2.fromScale(0.11, 0.10)
		lcd.BackgroundColor3 = Color3.fromRGB(232, 244, 252)
		lcd.BorderSizePixel = 0
		lcd.Parent = calc
		UIHelpers.addStroke(lcd, Color3.fromRGB(126, 152, 178), 1)

		for r = 0, 1 do
			for c = 0, 1 do
				local b = Instance.new("Frame")
				b.Size = UDim2.fromScale(0.32, 0.22)
				b.Position = UDim2.fromScale(0.14 + c * 0.40, 0.42 + r * 0.28)
				b.BackgroundColor3 = (r == 1 and c == 1) and Color3.fromRGB(238, 158, 46) or Color3.fromRGB(148, 178, 212)
				b.BorderSizePixel = 0
				b.Parent = calc
				UIHelpers.addCorner(b, 2)
			end
		end

	elseif iconType == "notepad" or iconType == "wordpad" then
		local pad = Instance.new("Frame")
		pad.Size = UDim2.fromScale(0.74, 0.86)
		pad.Position = UDim2.fromScale(0.5, 0.52)
		pad.AnchorPoint = Vector2.new(0.5, 0.5)
		pad.BackgroundColor3 = Color3.fromRGB(248, 251, 255)
		pad.BorderSizePixel = 0
		pad.Parent = box
		UIHelpers.addCorner(pad, 3)
		UIHelpers.addStroke(pad, Color3.fromRGB(70, 132, 182), 1.4)

		local header = Instance.new("Frame")
		header.Size = UDim2.fromScale(1, 0.22)
		header.BackgroundColor3 = (iconType == "wordpad") and Color3.fromRGB(218, 126, 38) or Color3.fromRGB(62, 166, 222)
		header.BorderSizePixel = 0
		header.Parent = pad

		if iconType == "wordpad" then
			local aLbl = Instance.new("TextLabel")
			aLbl.Size = UDim2.fromScale(0.5, 0.65)
			aLbl.Position = UDim2.fromScale(0.08, 0.28)
			aLbl.BackgroundTransparency = 1
			aLbl.Text = "A"
			aLbl.TextColor3 = Color3.fromRGB(192, 88, 22)
			aLbl.Font = Enum.Font.GothamBlack
			aLbl.TextScaled = true
			aLbl.Parent = pad
		end

		for i = 1, 3 do
			local line = Instance.new("Frame")
			line.Size = UDim2.fromScale((iconType == "wordpad") and 0.42 or 0.72, 0.07)
			line.Position = UDim2.fromScale((iconType == "wordpad") and 0.48 or 0.14, 0.30 + i * 0.17)
			line.BackgroundColor3 = Color3.fromRGB(144, 174, 204)
			line.BorderSizePixel = 0
			line.Parent = pad
		end

	elseif iconType == "snip" then
		local ring = Instance.new("Frame")
		ring.Size = UDim2.fromScale(0.78, 0.78)
		ring.Position = UDim2.fromScale(0.5, 0.5)
		ring.AnchorPoint = Vector2.new(0.5, 0.5)
		ring.BackgroundColor3 = Color3.fromRGB(248, 250, 252)
		ring.BorderSizePixel = 0
		ring.Parent = box
		UIHelpers.addCorner(ring, 999)
		UIHelpers.addStroke(ring, Color3.fromRGB(204, 42, 36), 2.2)

		local b1 = Instance.new("Frame")
		b1.Size = UDim2.fromScale(0.14, 0.66)
		b1.Position = UDim2.fromScale(0.5, 0.48)
		b1.AnchorPoint = Vector2.new(0.5, 0.5)
		b1.Rotation = 32
		b1.BackgroundColor3 = Color3.fromRGB(64, 128, 198)
		b1.BorderSizePixel = 0
		b1.Parent = ring

		local b2 = b1:Clone()
		b2.Rotation = -32
		b2.Parent = ring

	elseif iconType == "sticky" then
		local note = Instance.new("Frame")
		note.Size = UDim2.fromScale(0.82, 0.82)
		note.Position = UDim2.fromScale(0.5, 0.5)
		note.AnchorPoint = Vector2.new(0.5, 0.5)
		note.BackgroundColor3 = Color3.fromRGB(254, 244, 156)
		note.BorderSizePixel = 0
		note.Parent = box
		UIHelpers.addCorner(note, 3)
		UIHelpers.addStroke(note, Color3.fromRGB(202, 184, 78), 1.3)

		local topStrip = Instance.new("Frame")
		topStrip.Size = UDim2.new(1, 0, 0.20, 0)
		topStrip.BackgroundColor3 = Color3.fromRGB(244, 226, 112)
		topStrip.BorderSizePixel = 0
		topStrip.Parent = note

	elseif iconType == "cmd" then
		local win = Instance.new("Frame")
		win.Size = UDim2.fromScale(0.86, 0.74)
		win.Position = UDim2.fromScale(0.5, 0.52)
		win.AnchorPoint = Vector2.new(0.5, 0.5)
		win.BackgroundColor3 = Color3.fromRGB(16, 18, 22)
		win.BorderSizePixel = 0
		win.Parent = box
		UIHelpers.addCorner(win, 3)
		UIHelpers.addStroke(win, Color3.fromRGB(118, 162, 212), 1.5)

		local prompt = Instance.new("TextLabel")
		prompt.Size = UDim2.fromScale(0.88, 0.72)
		prompt.Position = UDim2.fromScale(0.06, 0.16)
		prompt.BackgroundTransparency = 1
		prompt.Text = "C:\\>_"
		prompt.TextColor3 = Color3.fromRGB(228, 234, 240)
		prompt.Font = Enum.Font.RobotoMono
		prompt.TextScaled = true
		prompt.Parent = win

	elseif iconType == "regedit" then
		for i = 1, 3 do
			local cube = Instance.new("Frame")
			cube.Size = UDim2.fromScale(0.40, 0.40)
			cube.Position = UDim2.fromScale(0.14 + (i % 2) * 0.36, 0.14 + math.floor((i - 1) / 2) * 0.38)
			cube.Rotation = (i == 2) and 14 or 0
			cube.BackgroundColor3 = Color3.fromRGB(48, 152, 214)
			cube.BorderSizePixel = 0
			cube.Parent = box
			UIHelpers.addCorner(cube, 3)
			UIHelpers.addGradient(cube, Color3.fromRGB(112, 208, 248), Color3.fromRGB(22, 98, 164), 120)
			UIHelpers.addStroke(cube, Color3.fromRGB(16, 68, 118), 1.1)
		end

	elseif iconType == "taskmgr" then
		local scr = makeVectorPlate(box, Color3.fromRGB(20, 48, 30), Color3.fromRGB(10, 26, 16), Color3.fromRGB(98, 134, 168), 4, nil, nil)
		for i = 1, 4 do
			local bar = Instance.new("Frame")
			local h = ({ 0.32, 0.68, 0.46, 0.78 })[i]
			bar.Size = UDim2.fromScale(0.14, h)
			bar.Position = UDim2.fromScale(0.12 + (i - 1) * 0.20, 0.88 - h)
			bar.BackgroundColor3 = Color3.fromRGB(58, 232, 96)
			bar.BorderSizePixel = 0
			bar.Parent = scr
		end

	elseif iconType == "control" then
		local panel = makeVectorPlate(box, Color3.fromRGB(76, 146, 224), Color3.fromRGB(28, 78, 154), Color3.fromRGB(24, 58, 112), 5, nil, nil)
		for i = 1, 3 do
			local track = Instance.new("Frame")
			track.Size = UDim2.fromScale(0.72, 0.09)
			track.Position = UDim2.fromScale(0.14, 0.18 + (i - 1) * 0.26)
			track.BackgroundColor3 = Color3.fromRGB(214, 232, 252)
			track.BorderSizePixel = 0
			track.Parent = panel

			local knob = Instance.new("Frame")
			knob.Size = UDim2.fromScale(0.18, 0.20)
			knob.Position = UDim2.fromScale(0.18 + (i % 2) * 0.38, 0.12 + (i - 1) * 0.26)
			knob.BackgroundColor3 = Color3.fromRGB(255, 206, 64)
			knob.BorderSizePixel = 0
			knob.Parent = panel
			UIHelpers.addCorner(knob, 2)
		end

	elseif iconType == "update" then
		makeVectorPlate(box, Color3.fromRGB(56, 164, 242), Color3.fromRGB(18, 96, 184), Color3.fromRGB(255, 214, 72), 99, "WU", Color3.fromRGB(255, 255, 255))

	elseif iconType == "device" then
		makeVectorPlate(box, Color3.fromRGB(92, 116, 142), Color3.fromRGB(48, 64, 84), Color3.fromRGB(188, 208, 228), 5, "HW", Color3.fromRGB(238, 246, 255))

	elseif iconType == "defrag" then
		local p = makeVectorPlate(box, Color3.fromRGB(236, 242, 250), Color3.fromRGB(196, 210, 228), Color3.fromRGB(88, 114, 146), 4, nil, nil)
		local cols = {
			Color3.fromRGB(36, 126, 224),
			Color3.fromRGB(36, 126, 224),
			Color3.fromRGB(218, 56, 48),
			Color3.fromRGB(46, 178, 84),
			Color3.fromRGB(36, 126, 224),
			Color3.fromRGB(218, 56, 48),
		}
		for i, cl in ipairs(cols) do
			local blk = Instance.new("Frame")
			blk.Size = UDim2.fromScale(0.22, 0.26)
			blk.Position = UDim2.fromScale(0.12 + ((i - 1) % 3) * 0.27, 0.18 + math.floor((i - 1) / 3) * 0.36)
			blk.BackgroundColor3 = cl
			blk.BorderSizePixel = 0
			blk.Parent = p
		end

	elseif iconType == "restore" then
		makeVectorPlate(box, Color3.fromRGB(64, 168, 116), Color3.fromRGB(24, 108, 68), Color3.fromRGB(214, 248, 228), 99, "SR", Color3.fromRGB(255, 255, 255))

	elseif iconType == "shield" or iconType == "uac" then
		local isUac = (iconType == "uac")
		local sh = Instance.new("Frame")
		sh.Size = UDim2.fromScale(0.80, 0.86)
		sh.Position = UDim2.fromScale(0.5, 0.5)
		sh.AnchorPoint = Vector2.new(0.5, 0.5)
		sh.BackgroundColor3 = isUac and Color3.fromRGB(238, 184, 38) or Color3.fromRGB(16, 156, 104)
		sh.BorderSizePixel = 0
		sh.Parent = box
		UIHelpers.addCorner(sh, 8)
		UIHelpers.addGradient(
			sh,
			isUac and Color3.fromRGB(58, 146, 232) or Color3.fromRGB(48, 206, 142),
			isUac and Color3.fromRGB(236, 178, 32) or Color3.fromRGB(10, 104, 70),
			135
		)
		UIHelpers.addStroke(sh, Color3.fromRGB(232, 246, 255), 1.5)

		local innerMark = Instance.new("Frame")
		innerMark.Size = UDim2.fromScale(0.42, 0.42)
		innerMark.Position = UDim2.fromScale(0.5, 0.5)
		innerMark.AnchorPoint = Vector2.new(0.5, 0.5)
		innerMark.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		innerMark.BackgroundTransparency = 0.15
		innerMark.BorderSizePixel = 0
		innerMark.Parent = sh
		UIHelpers.addCorner(innerMark, 99)

	elseif iconType == "mail" then
		local env = Instance.new("Frame")
		env.Size = UDim2.fromScale(0.86, 0.64)
		env.Position = UDim2.fromScale(0.5, 0.54)
		env.AnchorPoint = Vector2.new(0.5, 0.5)
		env.BackgroundColor3 = Color3.fromRGB(250, 252, 255)
		env.BorderSizePixel = 0
		env.Parent = box
		UIHelpers.addCorner(env, 3)
		UIHelpers.addGradient(env, Color3.fromRGB(255, 255, 255), Color3.fromRGB(206, 224, 246), 90)
		UIHelpers.addStroke(env, Color3.fromRGB(68, 114, 168), 1.4)

		local flap = Instance.new("Frame")
		flap.Size = UDim2.fromScale(0.64, 0.36)
		flap.Position = UDim2.fromScale(0.5, 0.24)
		flap.AnchorPoint = Vector2.new(0.5, 0.5)
		flap.BackgroundColor3 = Color3.fromRGB(242, 168, 42)
		flap.BorderSizePixel = 0
		flap.Parent = env
		UIHelpers.addCorner(flap, 2)

	elseif iconType == "icq" then
		local flw = Instance.new("Frame")
		flw.Size = UDim2.fromScale(0.82, 0.82)
		flw.Position = UDim2.fromScale(0.5, 0.5)
		flw.AnchorPoint = Vector2.new(0.5, 0.5)
		flw.BackgroundColor3 = Color3.fromRGB(54, 192, 68)
		flw.BorderSizePixel = 0
		flw.Parent = box
		UIHelpers.addCorner(flw, 99)
		UIHelpers.addStroke(flw, Color3.fromRGB(24, 116, 36), 1.5)

		local redPetal = Instance.new("Frame")
		redPetal.Size = UDim2.fromScale(0.34, 0.34)
		redPetal.Position = UDim2.fromScale(0.72, 0.28)
		redPetal.AnchorPoint = Vector2.new(0.5, 0.5)
		redPetal.BackgroundColor3 = Color3.fromRGB(228, 52, 46)
		redPetal.BorderSizePixel = 0
		redPetal.Parent = flw
		UIHelpers.addCorner(redPetal, 99)

	elseif iconType == "skype" then
		makeVectorPlate(box, Color3.fromRGB(36, 184, 244), Color3.fromRGB(0, 126, 198), Color3.fromRGB(255, 255, 255), 99, "S", Color3.fromRGB(255, 255, 255))

	elseif iconType == "media" then
		local disc = makeVectorPlate(box, Color3.fromRGB(36, 98, 194), Color3.fromRGB(16, 48, 114), Color3.fromRGB(246, 152, 36), 99, ">", Color3.fromRGB(255, 186, 62))
		disc.Rotation = 0

	elseif iconType == "torrent" then
		makeVectorPlate(box, Color3.fromRGB(48, 188, 76), Color3.fromRGB(18, 124, 44), Color3.fromRGB(224, 255, 232), 99, "uT", Color3.fromRGB(255, 255, 255))

	elseif iconType == "network" then
		makeVectorPlate(box, Color3.fromRGB(62, 158, 224), Color3.fromRGB(22, 86, 154), Color3.fromRGB(196, 234, 255), 6, "LAN", Color3.fromRGB(255, 255, 255))

	elseif iconType == "minesweeper" then
		makeVectorPlate(box, Color3.fromRGB(68, 128, 206), Color3.fromRGB(28, 66, 134), Color3.fromRGB(198, 224, 255), 5, "M", Color3.fromRGB(255, 255, 255))

	elseif iconType == "solitaire" then
		local c1 = Instance.new("Frame")
		c1.Size = UDim2.fromScale(0.56, 0.76)
		c1.Position = UDim2.fromScale(0.38, 0.50)
		c1.AnchorPoint = Vector2.new(0.5, 0.5)
		c1.Rotation = -10
		c1.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		c1.BorderSizePixel = 0
		c1.Parent = box
		UIHelpers.addCorner(c1, 3)
		UIHelpers.addStroke(c1, Color3.fromRGB(98, 112, 132), 1.2)

		local c2 = c1:Clone()
		c2.Position = UDim2.fromScale(0.62, 0.52)
		c2.Rotation = 10
		c2.Parent = box

		local suit = Instance.new("Frame")
		suit.Size = UDim2.fromScale(0.36, 0.28)
		suit.Position = UDim2.fromScale(0.5, 0.5)
		suit.AnchorPoint = Vector2.new(0.5, 0.5)
		suit.Rotation = 45
		suit.BackgroundColor3 = Color3.fromRGB(214, 38, 38)
		suit.BorderSizePixel = 0
		suit.Parent = c2

	elseif iconType == "pinball" then
		makeVectorPlate(box, Color3.fromRGB(118, 64, 198), Color3.fromRGB(48, 22, 98), Color3.fromRGB(238, 214, 255), 99, "PB", Color3.fromRGB(255, 232, 96))

	elseif iconType == "checkers" then
		makeVectorPlate(box, Color3.fromRGB(158, 92, 44), Color3.fromRGB(92, 48, 20), Color3.fromRGB(242, 214, 178), 4, "8x8", Color3.fromRGB(255, 246, 232))

	elseif iconType == "pc_repair" then
		makeVectorPlate(box, Color3.fromRGB(36, 138, 108), Color3.fromRGB(16, 78, 58), Color3.fromRGB(186, 244, 224), 5, "PC", Color3.fromRGB(255, 255, 255))

	elseif iconType == "career" then
		makeVectorPlate(box, Color3.fromRGB(214, 146, 32), Color3.fromRGB(148, 86, 14), Color3.fromRGB(255, 232, 168), 5, "PRO", Color3.fromRGB(255, 255, 255))

	elseif iconType == "mod_studio" then
		makeVectorPlate(box, Color3.fromRGB(128, 76, 204), Color3.fromRGB(68, 34, 128), Color3.fromRGB(224, 204, 255), 5, "SDK", Color3.fromRGB(255, 255, 255))

	elseif iconType == "subloxy" then
		local badge = makeVectorPlate(box, Color3.fromRGB(255, 204, 48), Color3.fromRGB(218, 68, 24), Color3.fromRGB(255, 255, 255), 6, nil, nil)
		-- Векторный силуэт локомотива Subloxy Serf
		local cab = Instance.new("Frame")
		cab.Size = UDim2.fromScale(0.58, 0.56)
		cab.Position = UDim2.fromScale(0.5, 0.46)
		cab.AnchorPoint = Vector2.new(0.5, 0.5)
		cab.BackgroundColor3 = Color3.fromRGB(28, 64, 138)
		cab.BorderSizePixel = 0
		cab.Parent = badge
		UIHelpers.addCorner(cab, 4)

		local winGlass = Instance.new("Frame")
		winGlass.Size = UDim2.fromScale(0.72, 0.36)
		winGlass.Position = UDim2.fromScale(0.14, 0.16)
		winGlass.BackgroundColor3 = Color3.fromRGB(164, 232, 255)
		winGlass.BorderSizePixel = 0
		winGlass.Parent = cab

	elseif iconType == "roblox" then
		local sq = Instance.new("Frame")
		sq.Size = UDim2.fromScale(0.80, 0.80)
		sq.Position = UDim2.fromScale(0.5, 0.5)
		sq.AnchorPoint = Vector2.new(0.5, 0.5)
		sq.Rotation = -10
		sq.BackgroundColor3 = Color3.fromRGB(218, 32, 32)
		sq.BorderSizePixel = 0
		sq.Parent = box
		UIHelpers.addCorner(sq, 4)
		UIHelpers.addGradient(sq, Color3.fromRGB(248, 74, 74), Color3.fromRGB(168, 14, 14), 90)
		UIHelpers.addStroke(sq, Color3.fromRGB(255, 255, 255), 1.5)

		local r = Instance.new("TextLabel")
		r.Size = UDim2.fromScale(0.86, 0.86)
		r.Position = UDim2.fromScale(0.07, 0.06)
		r.BackgroundTransparency = 1
		r.Text = "R"
		r.TextColor3 = Color3.fromRGB(255, 255, 255)
		r.Font = Enum.Font.GothamBlack
		r.TextScaled = true
		r.Parent = sq

	elseif iconType == "robux_hack" then
		makeVectorPlate(box, Color3.fromRGB(34, 192, 78), Color3.fromRGB(14, 118, 42), Color3.fromRGB(255, 234, 68), 6, "R$", Color3.fromRGB(255, 255, 255))

	elseif iconType == "wannacry" then
		local lockBg = Instance.new("Frame")
		lockBg.Size = UDim2.fromScale(0.86, 0.86)
		lockBg.Position = UDim2.fromScale(0.5, 0.5)
		lockBg.AnchorPoint = Vector2.new(0.5, 0.5)
		lockBg.BackgroundColor3 = Color3.fromRGB(158, 20, 26)
		lockBg.BorderSizePixel = 0
		lockBg.Parent = box
		UIHelpers.addCorner(lockBg, 4)
		UIHelpers.addStroke(lockBg, Color3.fromRGB(255, 210, 210), 1.4)

		local shackle = Instance.new("Frame")
		shackle.Size = UDim2.fromScale(0.42, 0.36)
		shackle.Position = UDim2.fromScale(0.5, 0.30)
		shackle.AnchorPoint = Vector2.new(0.5, 0.5)
		shackle.BackgroundTransparency = 1
		shackle.Parent = lockBg
		UIHelpers.addCorner(shackle, 999)
		UIHelpers.addStroke(shackle, Color3.fromRGB(255, 255, 255), 2.4)

		local body = Instance.new("Frame")
		body.Size = UDim2.fromScale(0.58, 0.44)
		body.Position = UDim2.fromScale(0.5, 0.64)
		body.AnchorPoint = Vector2.new(0.5, 0.5)
		body.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		body.BorderSizePixel = 0
		body.Parent = lockBg
		UIHelpers.addCorner(body, 2)

	elseif iconType == "image" then
		local pic = makeVectorPlate(box, Color3.fromRGB(118, 194, 248), Color3.fromRGB(58, 136, 212), Color3.fromRGB(255, 255, 255), 3, nil, nil)
		local hill = Instance.new("Frame")
		hill.Size = UDim2.new(1, 0, 0.38, 0)
		hill.Position = UDim2.fromScale(0, 0.62)
		hill.BackgroundColor3 = Color3.fromRGB(64, 174, 78)
		hill.BorderSizePixel = 0
		hill.Parent = pic

	elseif iconType == "warning" then
		makeVectorPlate(box, Color3.fromRGB(246, 196, 42), Color3.fromRGB(204, 134, 12), Color3.fromRGB(98, 62, 6), 5, "!", Color3.fromRGB(32, 22, 6))

	elseif iconType == "folder" or iconType == "drive" then
		if iconType == "drive" then
			local hdd = Instance.new("Frame")
			hdd.Size = UDim2.fromScale(0.86, 0.52)
			hdd.Position = UDim2.fromScale(0.5, 0.56)
			hdd.AnchorPoint = Vector2.new(0.5, 0.5)
			hdd.BackgroundColor3 = Color3.fromRGB(206, 216, 228)
			hdd.BorderSizePixel = 0
			hdd.Parent = box
			UIHelpers.addCorner(hdd, 4)
			UIHelpers.addGradient(hdd, Color3.fromRGB(238, 244, 250), Color3.fromRGB(154, 168, 184), 90)
			UIHelpers.addStroke(hdd, Color3.fromRGB(92, 106, 122), 1.3)

			local led = Instance.new("Frame")
			led.Size = UDim2.fromScale(0.18, 0.16)
			led.Position = UDim2.fromScale(0.74, 0.64)
			led.BackgroundColor3 = Color3.fromRGB(56, 214, 96)
			led.BorderSizePixel = 0
			led.Parent = hdd
			UIHelpers.addCorner(led, 99)
		else
			local tab = Instance.new("Frame")
			tab.Size = UDim2.fromScale(0.38, 0.16)
			tab.Position = UDim2.fromScale(0.10, 0.18)
			tab.BackgroundColor3 = Color3.fromRGB(238, 188, 58)
			tab.BorderSizePixel = 0
			tab.Parent = box
			UIHelpers.addCorner(tab, 3)

			local fld = Instance.new("Frame")
			fld.Size = UDim2.fromScale(0.84, 0.62)
			fld.Position = UDim2.fromScale(0.5, 0.58)
			fld.AnchorPoint = Vector2.new(0.5, 0.5)
			fld.BackgroundColor3 = Color3.fromRGB(252, 214, 88)
			fld.BorderSizePixel = 0
			fld.Parent = box
			UIHelpers.addCorner(fld, 3)
			UIHelpers.addGradient(fld, Color3.fromRGB(255, 234, 134), Color3.fromRGB(228, 174, 46), 90)
			UIHelpers.addStroke(fld, Color3.fromRGB(168, 128, 36), 1.1)
		end
	else
		makeVectorPlate(box, Color3.fromRGB(82, 152, 228), Color3.fromRGB(36, 96, 174), Color3.fromRGB(214, 234, 255), 5, "EXE", Color3.fromRGB(255, 255, 255))
	end

	return box
end

-- Настоящая двухступенчатая глянцевая кнопка Windows 7 (PresentationFramework.Aero ButtonChrome)
function UIHelpers.createAeroButton(parent: Instance, text: string, size: UDim2, pos: UDim2?, onClick: (() -> ())?)
	local btn = Instance.new("TextButton")
	btn.Size = size
	btn.Position = pos or UDim2.fromOffset(0, 0)
	btn.BackgroundColor3 = Color3.fromRGB(238, 242, 247)
	btn.BorderSizePixel = 0
	btn.AutoButtonColor = false
	btn.Text = text
	btn.TextColor3 = Color3.fromRGB(22, 28, 38)
	btn.Font = Enum.Font.SourceSans
	btn.TextSize = 15
	btn.Parent = parent

	UIHelpers.addCorner(btn, 3)
	local stroke = UIHelpers.addStroke(btn, Color3.fromRGB(112, 112, 112), 1)
	local grad = Instance.new("UIGradient")
	local normalSeq = ColorSequence.new({
		ColorSequenceKeypoint.new(0.00, Color3.fromRGB(246, 248, 251)),
		ColorSequenceKeypoint.new(0.48, Color3.fromRGB(235, 239, 244)),
		ColorSequenceKeypoint.new(0.51, Color3.fromRGB(220, 226, 234)),
		ColorSequenceKeypoint.new(1.00, Color3.fromRGB(207, 215, 225)),
	})
	local hoverSeq = ColorSequence.new({
		ColorSequenceKeypoint.new(0.00, Color3.fromRGB(236, 247, 254)),
		ColorSequenceKeypoint.new(0.48, Color3.fromRGB(217, 240, 252)),
		ColorSequenceKeypoint.new(0.51, Color3.fromRGB(190, 230, 253)),
		ColorSequenceKeypoint.new(1.00, Color3.fromRGB(167, 217, 245)),
	})
	grad.Color = normalSeq
	grad.Rotation = 90
	grad.Parent = btn

	btn.MouseEnter:Connect(function()
		stroke.Color = Color3.fromRGB(60, 127, 177)
		grad.Color = hoverSeq
	end)
	btn.MouseLeave:Connect(function()
		stroke.Color = Color3.fromRGB(112, 112, 112)
		grad.Color = normalSeq
	end)
	btn.Activated:Connect(function()
		SoundFX.playClick()
		if onClick then
			onClick()
		end
	end)

	return btn
end

-- Изумрудный глянцевый индикатор выполнения Windows 7 с переливающимся бликом
function UIHelpers.createProgressBar(parent: Instance, size: UDim2, pos: UDim2, initialRatio: number?)
	local track = Instance.new("Frame")
	track.Size = size
	track.Position = pos
	track.BackgroundColor3 = Color3.fromRGB(230, 233, 238)
	track.BorderSizePixel = 0
	track.ClipsDescendants = true
	track.Parent = parent
	UIHelpers.addCorner(track, 2)
	UIHelpers.addStroke(track, Color3.fromRGB(178, 184, 194), 1)
	UIHelpers.addGradient(track, Color3.fromRGB(218, 222, 228), Color3.fromRGB(242, 245, 249), 90)

	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.Size = UDim2.fromScale(math.clamp(initialRatio or 0, 0, 1), 1)
	fill.BackgroundColor3 = Color3.fromRGB(38, 198, 68)
	fill.BorderSizePixel = 0
	fill.ClipsDescendants = true
	fill.Parent = track
	UIHelpers.addGradient(
		fill,
		Color3.fromRGB(148, 244, 162),
		Color3.fromRGB(18, 168, 44),
		90,
		Color3.fromRGB(58, 214, 82)
	)

	return track, fill
end

-- Флажок (CheckBox) в стиле Windows 7
function UIHelpers.createCheckBox(parent: Instance, labelText: string, initialValue: boolean, pos: UDim2, width: number, onToggle: ((boolean) -> ())?)
	local state = initialValue == true
	local row = Instance.new("TextButton")
	row.Size = UDim2.fromOffset(width, 22)
	row.Position = pos
	row.BackgroundTransparency = 1
	row.Text = ""
	row.AutoButtonColor = false
	row.Parent = parent

	local sq = Instance.new("Frame")
	sq.Size = UDim2.fromOffset(15, 15)
	sq.Position = UDim2.fromOffset(0, 3)
	sq.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	sq.BorderSizePixel = 0
	sq.Parent = row
	UIHelpers.addCorner(sq, 2)
	UIHelpers.addStroke(sq, Color3.fromRGB(112, 132, 156), 1)

	local mark = Instance.new("Frame")
	mark.Size = UDim2.fromOffset(9, 9)
	mark.Position = UDim2.fromOffset(3, 3)
	mark.BackgroundColor3 = Color3.fromRGB(36, 118, 206)
	mark.BorderSizePixel = 0
	mark.Visible = state
	mark.Parent = sq
	UIHelpers.addCorner(mark, 1)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -22, 1, 0)
	lbl.Position = UDim2.fromOffset(22, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = labelText
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextColor3 = Color3.fromRGB(24, 32, 44)
	lbl.Font = Enum.Font.SourceSans
	lbl.TextSize = 15
	lbl.Parent = row

	row.Activated:Connect(function()
		SoundFX.playClick()
		state = not state
		mark.Visible = state
		if onToggle then
			onToggle(state)
		end
	end)

	return row
end

-- Выпадающий список (ComboBox) в стиле Windows 7
function UIHelpers.createDropdown(parent: Instance, options: { string }, defaultIndex: number, size: UDim2, pos: UDim2, onSelect: ((string, number) -> ())?)
	local currentIdx = defaultIndex or 1
	local container = Instance.new("Frame")
	container.Size = size
	container.Position = pos
	container.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	container.BorderSizePixel = 0
	container.ZIndex = 10
	container.Parent = parent

	UIHelpers.addCorner(container, 2)
	UIHelpers.addStroke(container, Color3.fromRGB(112, 132, 156), 1)

	local mainBtn = Instance.new("TextButton")
	mainBtn.Size = UDim2.fromScale(1, 1)
	mainBtn.BackgroundTransparency = 1
	mainBtn.Text = "  " .. tostring(options[currentIdx] or "")
	mainBtn.TextXAlignment = Enum.TextXAlignment.Left
	mainBtn.TextColor3 = Color3.fromRGB(20, 26, 34)
	mainBtn.Font = Enum.Font.SourceSans
	mainBtn.TextSize = 15
	mainBtn.Parent = container

	local arrowBox = Instance.new("Frame")
	arrowBox.Size = UDim2.new(0, 20, 1, -2)
	arrowBox.Position = UDim2.new(1, -21, 0, 1)
	arrowBox.BackgroundColor3 = Color3.fromRGB(224, 234, 246)
	arrowBox.BorderSizePixel = 0
	arrowBox.Parent = container
	UIHelpers.addGradient(arrowBox, Color3.fromRGB(246, 249, 254), Color3.fromRGB(202, 216, 234), 90)

	local arrowLbl = Instance.new("TextLabel")
	arrowLbl.Size = UDim2.fromScale(1, 1)
	arrowLbl.BackgroundTransparency = 1
	arrowLbl.Text = "v"
	arrowLbl.TextColor3 = Color3.fromRGB(44, 56, 74)
	arrowLbl.Font = Enum.Font.GothamBold
	arrowLbl.TextSize = 11
	arrowLbl.Parent = arrowBox

	local listFrame = Instance.new("Frame")
	listFrame.Size = UDim2.new(1, 0, 0, #options * 24 + 4)
	listFrame.Position = UDim2.new(0, 0, 1, 2)
	listFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	listFrame.BorderSizePixel = 0
	listFrame.Visible = false
	listFrame.ZIndex = 60
	listFrame.Parent = container
	UIHelpers.addStroke(listFrame, Color3.fromRGB(68, 112, 162), 1)

	for idx, opt in ipairs(options) do
		local optBtn = Instance.new("TextButton")
		optBtn.Size = UDim2.new(1, -4, 0, 24)
		optBtn.Position = UDim2.fromOffset(2, 2 + (idx - 1) * 24)
		optBtn.BackgroundColor3 = (idx == currentIdx) and Color3.fromRGB(51, 153, 255) or Color3.fromRGB(255, 255, 255)
		optBtn.BorderSizePixel = 0
		optBtn.Text = "  " .. opt
		optBtn.TextXAlignment = Enum.TextXAlignment.Left
		optBtn.TextColor3 = (idx == currentIdx) and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(20, 26, 34)
		optBtn.Font = Enum.Font.SourceSans
		optBtn.TextSize = 15
		optBtn.ZIndex = 61
		optBtn.Parent = listFrame

		optBtn.Activated:Connect(function()
			SoundFX.playClick()
			currentIdx = idx
			mainBtn.Text = "  " .. opt
			listFrame.Visible = false
			for _, child in ipairs(listFrame:GetChildren()) do
				if child:IsA("TextButton") then
					local sel = (child == optBtn)
					child.BackgroundColor3 = sel and Color3.fromRGB(51, 153, 255) or Color3.fromRGB(255, 255, 255)
					child.TextColor3 = sel and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(20, 26, 34)
				end
			end
			if onSelect then
				onSelect(opt, idx)
			end
		end)
	end

	mainBtn.Activated:Connect(function()
		SoundFX.playClick()
		listFrame.Visible = not listFrame.Visible
	end)

	return container
end

return UIHelpers
