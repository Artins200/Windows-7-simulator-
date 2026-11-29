--!nonstrict
-- Вспомогательные функции построения интерфейса Windows 7 Aero Glass и векторных иконок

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
			ColorSequenceKeypoint.new(0.5, midColor),
			ColorSequenceKeypoint.new(1, c1),
		})
	else
		g.Color = ColorSequence.new(c0, c1)
	end
	g.Rotation = rotation or 90
	g.Parent = parent
	return g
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
		{ name = "Red", pos = UDim2.fromScale(0.04, 0.04), c0 = Color3.fromRGB(255, 112, 68), c1 = Color3.fromRGB(224, 58, 22) },
		{ name = "Green", pos = UDim2.fromScale(0.53, 0.07), c0 = Color3.fromRGB(168, 236, 48), c1 = Color3.fromRGB(108, 178, 8) },
		{ name = "Blue", pos = UDim2.fromScale(0.04, 0.53), c0 = Color3.fromRGB(64, 198, 255), c1 = Color3.fromRGB(0, 138, 228) },
		{ name = "Yellow", pos = UDim2.fromScale(0.53, 0.56), c0 = Color3.fromRGB(255, 224, 66), c1 = Color3.fromRGB(242, 172, 0) },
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
	end

	return holder
end

-- Рисует процедурную векторную иконку приложения (без внешних ассетов, работает везде на 100%)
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
		UIHelpers.addGradient(circle, Color3.fromRGB(115, 218, 255), Color3.fromRGB(12, 102, 198), 90)
		UIHelpers.addStroke(circle, Color3.fromRGB(10, 72, 148), 1)

		local ring = Instance.new("Frame")
		ring.Size = UDim2.fromScale(1.02, 0.30)
		ring.Position = UDim2.fromScale(0.5, 0.52)
		ring.AnchorPoint = Vector2.new(0.5, 0.5)
		ring.Rotation = -26
		ring.BackgroundTransparency = 1
		ring.Parent = box
		UIHelpers.addCorner(ring, 999)
		UIHelpers.addStroke(ring, Color3.fromRGB(255, 206, 48), 2.2)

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
		mon.Size = UDim2.fromScale(0.82, 0.62)
		mon.Position = UDim2.fromScale(0.5, 0.38)
		mon.AnchorPoint = Vector2.new(0.5, 0.5)
		mon.BackgroundColor3 = Color3.fromRGB(55, 155, 235)
		mon.BorderSizePixel = 0
		mon.Parent = box
		UIHelpers.addCorner(mon, 4)
		UIHelpers.addGradient(mon, Color3.fromRGB(130, 218, 255), Color3.fromRGB(18, 92, 172), 90)
		UIHelpers.addStroke(mon, Color3.fromRGB(52, 62, 76), 2)

		local stand = Instance.new("Frame")
		stand.Size = UDim2.fromScale(0.44, 0.14)
		stand.Position = UDim2.fromScale(0.5, 0.80)
		stand.AnchorPoint = Vector2.new(0.5, 0.5)
		stand.BackgroundColor3 = Color3.fromRGB(185, 196, 210)
		stand.BorderSizePixel = 0
		stand.Parent = box
		UIHelpers.addCorner(stand, 2)

	elseif iconType == "recycle" then
		local bin = Instance.new("Frame")
		bin.Size = UDim2.fromScale(0.68, 0.78)
		bin.Position = UDim2.fromScale(0.5, 0.54)
		bin.AnchorPoint = Vector2.new(0.5, 0.5)
		bin.BackgroundColor3 = Color3.fromRGB(188, 224, 245)
		bin.BackgroundTransparency = 0.18
		bin.BorderSizePixel = 0
		bin.Parent = box
		UIHelpers.addCorner(bin, 4)
		UIHelpers.addStroke(bin, Color3.fromRGB(98, 148, 182), 1.5)

		local sym = Instance.new("TextLabel")
		sym.Size = UDim2.fromScale(0.9, 0.8)
		sym.Position = UDim2.fromScale(0.05, 0.1)
		sym.BackgroundTransparency = 1
		sym.Text = "♻"
		sym.TextColor3 = Color3.fromRGB(40, 168, 72)
		sym.Font = Enum.Font.GothamBold
		sym.TextScaled = true
		sym.Parent = bin

	elseif iconType == "paint" then
		local pal = Instance.new("Frame")
		pal.Size = UDim2.fromScale(0.84, 0.76)
		pal.Position = UDim2.fromScale(0.5, 0.54)
		pal.AnchorPoint = Vector2.new(0.5, 0.5)
		pal.BackgroundColor3 = Color3.fromRGB(246, 232, 198)
		pal.BorderSizePixel = 0
		pal.Parent = box
		UIHelpers.addCorner(pal, 999)
		UIHelpers.addStroke(pal, Color3.fromRGB(168, 128, 76), 1.5)

		local dots = {
			{ pos = UDim2.fromScale(0.22, 0.28), col = Color3.fromRGB(232, 52, 52) },
			{ pos = UDim2.fromScale(0.52, 0.18), col = Color3.fromRGB(46, 142, 238) },
			{ pos = UDim2.fromScale(0.72, 0.44), col = Color3.fromRGB(52, 184, 76) },
			{ pos = UDim2.fromScale(0.32, 0.62), col = Color3.fromRGB(245, 184, 24) },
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
		brush.Size = UDim2.fromScale(0.16, 0.82)
		brush.Position = UDim2.fromScale(0.68, 0.42)
		brush.AnchorPoint = Vector2.new(0.5, 0.5)
		brush.Rotation = 34
		brush.BackgroundColor3 = Color3.fromRGB(198, 112, 42)
		brush.BorderSizePixel = 0
		brush.Parent = box
		UIHelpers.addCorner(brush, 3)

	elseif iconType == "calculator" then
		local calc = Instance.new("Frame")
		calc.Size = UDim2.fromScale(0.74, 0.88)
		calc.Position = UDim2.fromScale(0.5, 0.5)
		calc.AnchorPoint = Vector2.new(0.5, 0.5)
		calc.BackgroundColor3 = Color3.fromRGB(205, 222, 242)
		calc.BorderSizePixel = 0
		calc.Parent = box
		UIHelpers.addCorner(calc, 4)
		UIHelpers.addStroke(calc, Color3.fromRGB(78, 108, 142), 1.5)

		local lcd = Instance.new("Frame")
		lcd.Size = UDim2.fromScale(0.78, 0.24)
		lcd.Position = UDim2.fromScale(0.11, 0.10)
		lcd.BackgroundColor3 = Color3.fromRGB(232, 244, 252)
		lcd.BorderSizePixel = 0
		lcd.Parent = calc
		UIHelpers.addStroke(lcd, Color3.fromRGB(130, 155, 182), 1)

		local sym = Instance.new("TextLabel")
		sym.Size = UDim2.fromScale(0.84, 0.56)
		sym.Position = UDim2.fromScale(0.08, 0.40)
		sym.BackgroundTransparency = 1
		sym.Text = "+ −\n× ="
		sym.TextColor3 = Color3.fromRGB(36, 68, 108)
		sym.Font = Enum.Font.GothamBold
		sym.TextScaled = true
		sym.Parent = calc

	elseif iconType == "notepad" then
		local pad = Instance.new("Frame")
		pad.Size = UDim2.fromScale(0.74, 0.86)
		pad.Position = UDim2.fromScale(0.5, 0.52)
		pad.AnchorPoint = Vector2.new(0.5, 0.5)
		pad.BackgroundColor3 = Color3.fromRGB(246, 250, 255)
		pad.BorderSizePixel = 0
		pad.Parent = box
		UIHelpers.addCorner(pad, 3)
		UIHelpers.addStroke(pad, Color3.fromRGB(72, 136, 184), 1.5)

		local header = Instance.new("Frame")
		header.Size = UDim2.fromScale(1, 0.22)
		header.BackgroundColor3 = Color3.fromRGB(64, 168, 224)
		header.BorderSizePixel = 0
		header.Parent = pad

		for i = 1, 3 do
			local line = Instance.new("Frame")
			line.Size = UDim2.fromScale(0.72, 0.07)
			line.Position = UDim2.fromScale(0.14, 0.30 + i * 0.17)
			line.BackgroundColor3 = Color3.fromRGB(148, 178, 206)
			line.BorderSizePixel = 0
			line.Parent = pad
		end

	elseif iconType == "cmd" then
		local win = Instance.new("Frame")
		win.Size = UDim2.fromScale(0.86, 0.74)
		win.Position = UDim2.fromScale(0.5, 0.52)
		win.AnchorPoint = Vector2.new(0.5, 0.5)
		win.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
		win.BorderSizePixel = 0
		win.Parent = box
		UIHelpers.addCorner(win, 3)
		UIHelpers.addStroke(win, Color3.fromRGB(122, 164, 212), 1.5)

		local prompt = Instance.new("TextLabel")
		prompt.Size = UDim2.fromScale(0.86, 0.72)
		prompt.Position = UDim2.fromScale(0.08, 0.16)
		prompt.BackgroundTransparency = 1
		prompt.Text = "C:\\>_"
		prompt.TextColor3 = Color3.fromRGB(230, 235, 240)
		prompt.Font = Enum.Font.RobotoMono
		prompt.TextScaled = true
		prompt.Parent = win

	elseif iconType == "subloxy" then
		local badge = Instance.new("Frame")
		badge.Size = UDim2.fromScale(0.86, 0.86)
		badge.Position = UDim2.fromScale(0.5, 0.5)
		badge.AnchorPoint = Vector2.new(0.5, 0.5)
		badge.BackgroundColor3 = Color3.fromRGB(245, 178, 24)
		badge.BorderSizePixel = 0
		badge.Parent = box
		UIHelpers.addCorner(badge, 7)
		UIHelpers.addGradient(badge, Color3.fromRGB(255, 215, 55), Color3.fromRGB(228, 72, 28), 135)
		UIHelpers.addStroke(badge, Color3.fromRGB(255, 255, 255), 1.8)

		local txt = Instance.new("TextLabel")
		txt.Size = UDim2.fromScale(0.88, 0.84)
		txt.Position = UDim2.fromScale(0.06, 0.08)
		txt.BackgroundTransparency = 1
		txt.Text = "🚇"
		txt.TextColor3 = Color3.fromRGB(255, 255, 255)
		txt.Font = Enum.Font.GothamBlack
		txt.TextScaled = true
		txt.Parent = badge

	elseif iconType == "roblox" then
		local sq = Instance.new("Frame")
		sq.Size = UDim2.fromScale(0.82, 0.82)
		sq.Position = UDim2.fromScale(0.5, 0.5)
		sq.AnchorPoint = Vector2.new(0.5, 0.5)
		sq.Rotation = -10
		sq.BackgroundColor3 = Color3.fromRGB(222, 32, 32)
		sq.BorderSizePixel = 0
		sq.Parent = box
		UIHelpers.addCorner(sq, 5)
		UIHelpers.addGradient(sq, Color3.fromRGB(252, 76, 76), Color3.fromRGB(172, 14, 14), 90)
		UIHelpers.addStroke(sq, Color3.fromRGB(255, 255, 255), 1.6)

		local r = Instance.new("TextLabel")
		r.Size = UDim2.fromScale(0.86, 0.86)
		r.Position = UDim2.fromScale(0.07, 0.06)
		r.BackgroundTransparency = 1
		r.Text = "R"
		r.TextColor3 = Color3.fromRGB(255, 255, 255)
		r.Font = Enum.Font.GothamBlack
		r.TextScaled = true
		r.Parent = sq

	elseif iconType == "shield" then
		local sh = Instance.new("Frame")
		sh.Size = UDim2.fromScale(0.82, 0.86)
		sh.Position = UDim2.fromScale(0.5, 0.5)
		sh.AnchorPoint = Vector2.new(0.5, 0.5)
		sh.BackgroundColor3 = Color3.fromRGB(16, 158, 108)
		sh.BorderSizePixel = 0
		sh.Parent = box
		UIHelpers.addCorner(sh, 8)
		UIHelpers.addGradient(sh, Color3.fromRGB(46, 206, 142), Color3.fromRGB(8, 108, 74), 90)
		UIHelpers.addStroke(sh, Color3.fromRGB(210, 255, 232), 1.5)

		local chk = Instance.new("TextLabel")
		chk.Size = UDim2.fromScale(0.8, 0.8)
		chk.Position = UDim2.fromScale(0.1, 0.1)
		chk.BackgroundTransparency = 1
		chk.Text = "✓"
		chk.TextColor3 = Color3.fromRGB(255, 255, 255)
		chk.Font = Enum.Font.GothamBlack
		chk.TextScaled = true
		chk.Parent = sh

	elseif iconType == "robux_hack" then
		local rb = Instance.new("Frame")
		rb.Size = UDim2.fromScale(0.84, 0.84)
		rb.Position = UDim2.fromScale(0.5, 0.5)
		rb.AnchorPoint = Vector2.new(0.5, 0.5)
		rb.BackgroundColor3 = Color3.fromRGB(24, 188, 72)
		rb.BorderSizePixel = 0
		rb.Parent = box
		UIHelpers.addCorner(rb, 6)
		UIHelpers.addStroke(rb, Color3.fromRGB(255, 236, 68), 1.8)

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.fromScale(0.9, 0.8)
		lbl.Position = UDim2.fromScale(0.05, 0.1)
		lbl.BackgroundTransparency = 1
		lbl.Text = "R$"
		lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
		lbl.Font = Enum.Font.GothamBlack
		lbl.TextScaled = true
		lbl.Parent = rb

	elseif iconType == "wannacry" then
		local lockBg = Instance.new("Frame")
		lockBg.Size = UDim2.fromScale(0.86, 0.86)
		lockBg.Position = UDim2.fromScale(0.5, 0.5)
		lockBg.AnchorPoint = Vector2.new(0.5, 0.5)
		lockBg.BackgroundColor3 = Color3.fromRGB(162, 22, 28)
		lockBg.BorderSizePixel = 0
		lockBg.Parent = box
		UIHelpers.addCorner(lockBg, 4)
		UIHelpers.addStroke(lockBg, Color3.fromRGB(255, 210, 210), 1.5)

		local shackle = Instance.new("Frame")
		shackle.Size = UDim2.fromScale(0.42, 0.36)
		shackle.Position = UDim2.fromScale(0.5, 0.30)
		shackle.AnchorPoint = Vector2.new(0.5, 0.5)
		shackle.BackgroundTransparency = 1
		shackle.Parent = lockBg
		UIHelpers.addCorner(shackle, 999)
		UIHelpers.addStroke(shackle, Color3.fromRGB(255, 255, 255), 2.5)

		local body = Instance.new("Frame")
		body.Size = UDim2.fromScale(0.58, 0.44)
		body.Position = UDim2.fromScale(0.5, 0.64)
		body.AnchorPoint = Vector2.new(0.5, 0.5)
		body.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		body.BorderSizePixel = 0
		body.Parent = lockBg
		UIHelpers.addCorner(body, 2)

	elseif iconType == "folder" or iconType == "drive" then
		local tab = Instance.new("Frame")
		tab.Size = UDim2.fromScale(0.38, 0.16)
		tab.Position = UDim2.fromScale(0.10, 0.18)
		tab.BackgroundColor3 = Color3.fromRGB(242, 194, 68)
		tab.BorderSizePixel = 0
		tab.Parent = box
		UIHelpers.addCorner(tab, 3)

		local fld = Instance.new("Frame")
		fld.Size = UDim2.fromScale(0.84, 0.62)
		fld.Position = UDim2.fromScale(0.5, 0.58)
		fld.AnchorPoint = Vector2.new(0.5, 0.5)
		fld.BackgroundColor3 = (iconType == "drive") and Color3.fromRGB(186, 202, 218) or Color3.fromRGB(252, 212, 86)
		fld.BorderSizePixel = 0
		fld.Parent = box
		UIHelpers.addCorner(fld, 4)
		UIHelpers.addStroke(fld, Color3.fromRGB(168, 132, 42), 1)
	else
		local def = Instance.new("Frame")
		def.Size = UDim2.fromScale(0.8, 0.8)
		def.Position = UDim2.fromScale(0.5, 0.5)
		def.AnchorPoint = Vector2.new(0.5, 0.5)
		def.BackgroundColor3 = Color3.fromRGB(82, 152, 228)
		def.BorderSizePixel = 0
		def.Parent = box
		UIHelpers.addCorner(def, 5)
	end

	return box
end

-- Классическая глянцевая кнопка Windows 7
function UIHelpers.createAeroButton(parent: Instance, text: string, size: UDim2, pos: UDim2?, onClick: (() -> ())?)
	local btn = Instance.new("TextButton")
	btn.Size = size
	btn.Position = pos or UDim2.fromOffset(0, 0)
	btn.BackgroundColor3 = Color3.fromRGB(238, 243, 249)
	btn.BorderSizePixel = 0
	btn.AutoButtonColor = false
	btn.Text = text
	btn.TextColor3 = Color3.fromRGB(24, 32, 44)
	btn.Font = Enum.Font.SourceSans
	btn.TextSize = 16
	btn.Parent = parent

	UIHelpers.addCorner(btn, 3)
	local stroke = UIHelpers.addStroke(btn, Color3.fromRGB(112, 124, 138), 1)
	local grad = UIHelpers.addGradient(
		btn,
		Color3.fromRGB(248, 251, 255),
		Color3.fromRGB(212, 222, 234),
		90,
		Color3.fromRGB(232, 239, 248)
	)

	btn.MouseEnter:Connect(function()
		stroke.Color = Color3.fromRGB(60, 127, 177)
		grad.Color = ColorSequence.new(Color3.fromRGB(234, 246, 253), Color3.fromRGB(178, 222, 248))
	end)
	btn.MouseLeave:Connect(function()
		stroke.Color = Color3.fromRGB(112, 124, 138)
		grad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(248, 251, 255)),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(232, 239, 248)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(212, 222, 234)),
		})
	end)
	btn.Activated:Connect(function()
		SoundFX.playClick()
		if onClick then
			onClick()
		end
	end)

	return btn
end

-- Выпадающий список в стиле Windows 7 Setup / Aero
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
	UIHelpers.addStroke(container, Color3.fromRGB(92, 118, 148), 1)

	local mainBtn = Instance.new("TextButton")
	mainBtn.Size = UDim2.fromScale(1, 1)
	mainBtn.BackgroundTransparency = 1
	mainBtn.Text = "  " .. tostring(options[currentIdx] or "")
	mainBtn.TextXAlignment = Enum.TextXAlignment.Left
	mainBtn.TextColor3 = Color3.fromRGB(20, 26, 34)
	mainBtn.Font = Enum.Font.SourceSans
	mainBtn.TextSize = 16
	mainBtn.Parent = container

	local arrowBox = Instance.new("Frame")
	arrowBox.Size = UDim2.new(0, 22, 1, -2)
	arrowBox.Position = UDim2.new(1, -23, 0, 1)
	arrowBox.BackgroundColor3 = Color3.fromRGB(224, 234, 246)
	arrowBox.BorderSizePixel = 0
	arrowBox.Parent = container
	UIHelpers.addGradient(arrowBox, Color3.fromRGB(244, 248, 255), Color3.fromRGB(198, 214, 234), 90)

	local arrowLbl = Instance.new("TextLabel")
	arrowLbl.Size = UDim2.fromScale(1, 1)
	arrowLbl.BackgroundTransparency = 1
	arrowLbl.Text = "▼"
	arrowLbl.TextColor3 = Color3.fromRGB(42, 54, 72)
	arrowLbl.Font = Enum.Font.SourceSansBold
	arrowLbl.TextSize = 11
	arrowLbl.Parent = arrowBox

	local listFrame = Instance.new("Frame")
	listFrame.Size = UDim2.new(1, 0, 0, #options * 24 + 4)
	listFrame.Position = UDim2.new(0, 0, 1, 2)
	listFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	listFrame.BorderSizePixel = 0
	listFrame.Visible = false
	listFrame.ZIndex = 50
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
		optBtn.ZIndex = 51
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
