--!nonstrict
-- Диспетчер окон рабочего стола Windows 7 (Desktop Window Manager / DWM Aero Glass)
-- Реализует Aero Glass, тени, блики, плавные анимации, Aero Snap, горячие клавиши, Alt+Tab и Aero Flip 3D

local UserInputService = game:GetService("UserInputService")
local UIHelpers = require(script.Parent.UIHelpers)
local SoundFX = require(script.Parent.SoundFX)

export type WindowSpec = {
	id: string,
	appId: string,
	title: string,
	iconType: string,
	width: number,
	height: number,
	posX: number?,
	posY: number?,
	resizable: boolean?,
	canMaximize: boolean?,
	customFrameColor: Color3?,
	processName: string?,
	onClose: (() -> ())?,
}

local WindowManager = {}
WindowManager.__index = WindowManager

function WindowManager.new(windowsLayer: Frame, fs: any)
	local self = setmetatable({}, WindowManager)
	self.windowsLayer = windowsLayer
	self.fs = fs
	self.windows = {}
	self.windowOrder = {}
	self.activeWindowId = nil
	self.topZIndex = 10
	self._onWindowsChanged = {}
	self._draggingWin = nil
	self._resizingWin = nil
	self._dragStartMouse = Vector2.zero
	self._dragStartPos = Vector2.zero
	self._resizeStartSize = Vector2.zero
	self._pendingSnapMode = nil -- "left" | "right" | "max" | nil
	self._flip3DOpen = false
	self._altTabOpen = false

	-- Призрачная стеклянная рамка предпросмотра Aero Snap (#5)
	local snapGhost = Instance.new("Frame")
	snapGhost.Name = "AeroSnapPreview"
	snapGhost.BackgroundColor3 = Color3.fromRGB(145, 206, 255)
	snapGhost.BackgroundTransparency = 0.68
	snapGhost.BorderSizePixel = 0
	snapGhost.Visible = false
	snapGhost.ZIndex = 9000
	snapGhost.Parent = windowsLayer
	UIHelpers.addCorner(snapGhost, 6)
	UIHelpers.addStroke(snapGhost, Color3.fromRGB(224, 246, 255), 2, 0.15)
	self._snapGhost = snapGhost

	-- Оверлей Alt+Tab и Aero Flip 3D (#6)
	local switcherLayer = Instance.new("Frame")
	switcherLayer.Name = "AeroSwitcherOverlay"
	switcherLayer.Size = UDim2.fromScale(1, 1)
	switcherLayer.BackgroundColor3 = Color3.fromRGB(8, 16, 28)
	switcherLayer.BackgroundTransparency = 0.42
	switcherLayer.BorderSizePixel = 0
	switcherLayer.Visible = false
	switcherLayer.ZIndex = 9200
	switcherLayer.Active = true
	switcherLayer.Parent = windowsLayer
	self._switcherLayer = switcherLayer

	self._inputChangedConn = UserInputService.InputChanged:Connect(function(input)
		if
			input.UserInputType ~= Enum.UserInputType.MouseMovement
			and input.UserInputType ~= Enum.UserInputType.Touch
		then
			return
		end

		if self._resizingWin then
			local rw = self._resizingWin
			if not rw.frame or not rw.frame.Parent then
				self._resizingWin = nil
				return
			end
			local d = Vector2.new(input.Position.X, input.Position.Y) - self._dragStartMouse
			local nw = math.clamp(self._resizeStartSize.X + d.X, 320, 1400)
			local nh = math.clamp(self._resizeStartSize.Y + d.Y, 220, 900)
			rw.frame.Size = UDim2.fromOffset(nw, nh)
			rw.savedSize = rw.frame.Size
			return
		end

		local win = self._draggingWin
		if not win or not win.frame or not win.frame.Parent then
			self._draggingWin = nil
			return
		end

		local mouseVec = Vector2.new(input.Position.X, input.Position.Y)
		local delta = mouseVec - self._dragStartMouse
		local layerSize = self.windowsLayer.AbsoluteSize

		-- Если окно было развёрнуто или прилеплено и пользователь потянул его вниз — плавно отцепляем
		if (win.maximized or win.snappedSide) and delta.Magnitude > 10 then
			win.maximized = false
			win.snappedSide = nil
			local restoreW = win.width
			local restoreH = win.height
			win.frame.Size = UDim2.fromOffset(restoreW, restoreH)
			self._dragStartPos = Vector2.new(math.clamp(mouseVec.X - restoreW * 0.5, 0, math.max(40, layerSize.X - restoreW)), math.max(4, mouseVec.Y - 14))
			self._dragStartMouse = mouseVec
			delta = Vector2.zero
		end

		local maxX = math.max(80, layerSize.X - 80)
		local maxY = math.max(60, layerSize.Y - 34)
		local nx = math.clamp(self._dragStartPos.X + delta.X, -win.width + 120, maxX)
		local ny = math.clamp(self._dragStartPos.Y + delta.Y, 0, maxY)
		win.frame.Position = UDim2.fromOffset(nx, ny)
		if not win.maximized and not win.snappedSide then
			win.savedPos = win.frame.Position
		end

		-- Определение зон прилипания Aero Snap у краёв экрана
		if win.canMaximize ~= false and layerSize.X > 300 then
			if mouseVec.X <= 16 then
				self._pendingSnapMode = "left"
				snapGhost.Position = UDim2.fromOffset(4, 4)
				snapGhost.Size = UDim2.new(0.5, -6, 1, -8)
				snapGhost.Visible = true
			elseif mouseVec.X >= layerSize.X - 16 then
				self._pendingSnapMode = "right"
				snapGhost.Position = UDim2.new(0.5, 2, 0, 4)
				snapGhost.Size = UDim2.new(0.5, -6, 1, -8)
				snapGhost.Visible = true
			elseif mouseVec.Y <= 10 then
				self._pendingSnapMode = "max"
				snapGhost.Position = UDim2.fromOffset(4, 4)
				snapGhost.Size = UDim2.new(1, -8, 1, -8)
				snapGhost.Visible = true
			else
				self._pendingSnapMode = nil
				snapGhost.Visible = false
			end
		end
	end)

	self._inputEndedConn = UserInputService.InputEnded:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			if self._draggingWin and self._pendingSnapMode then
				self:snapWindow(self._draggingWin.id, self._pendingSnapMode)
			end
			self._pendingSnapMode = nil
			snapGhost.Visible = false
			self._draggingWin = nil
			self._resizingWin = nil
		end
	end)

	-- Горячие клавиши Windows 7: Ctrl+Стрелки (Aero Snap), F2 (Alt+Tab), F3 (Aero Flip 3D)
	self._keyConn = UserInputService.InputBegan:Connect(function(input, gp)
		if gp then
			return
		end
		if input.KeyCode == Enum.KeyCode.F3 then
			self:toggleFlip3D()
		elseif input.KeyCode == Enum.KeyCode.F2 then
			self:toggleAltTab()
		elseif self.activeWindowId then
			local ctrlDown = false
			pcall(function()
				ctrlDown = UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)
			end)
			if ctrlDown then
				if input.KeyCode == Enum.KeyCode.Left then
					self:snapWindow(self.activeWindowId, "left")
				elseif input.KeyCode == Enum.KeyCode.Right then
					self:snapWindow(self.activeWindowId, "right")
				elseif input.KeyCode == Enum.KeyCode.Up then
					self:snapWindow(self.activeWindowId, "max")
				elseif input.KeyCode == Enum.KeyCode.Down then
					local w = self.windows[self.activeWindowId]
					if w and (w.maximized or w.snappedSide) then
						self:restoreWindow(w.id)
					elseif w then
						self:minimizeWindow(w.id)
					end
				end
			end
		end
	end)

	fs:onChanged(function(reason)
		if reason == "theme" or reason == "system_restored" then
			self:refreshThemes()
		end
	end)

	return self
end

function WindowManager:onChanged(fn: () -> ())
	table.insert(self._onWindowsChanged, fn)
end

function WindowManager:_notify()
	for _, fn in ipairs(self._onWindowsChanged) do
		pcall(fn)
	end
end

function WindowManager:getWindowByApp(appId: string)
	for _, id in ipairs(self.windowOrder) do
		local w = self.windows[id]
		if w and w.appId == appId then
			return w
		end
	end
	return nil
end

function WindowManager:getWindowsByApp(appId: string)
	local out = {}
	for _, id in ipairs(self.windowOrder) do
		local w = self.windows[id]
		if w and w.appId == appId then
			table.insert(out, w)
		end
	end
	return out
end

function WindowManager:getOpenWindows()
	local list = {}
	for _, id in ipairs(self.windowOrder) do
		local w = self.windows[id]
		if w then
			table.insert(list, w)
		end
	end
	return list
end

function WindowManager:refreshThemes()
	local theme = self.fs:getTheme()
	for _, w in pairs(self.windows) do
		if w.frame and w.frame.Parent and not w.customFrameColor then
			local isActive = (self.activeWindowId == w.id) and not w.minimized
			w.frame.BackgroundColor3 = isActive and theme.windowFrameActive or theme.windowFrameInactive
			w.frame.BackgroundTransparency = theme.windowTransparency
			if w.reflections then
				w.reflections.Visible = self.fs.aeroGlassEnabled and not theme.classicMode
			end
		end
	end
end

function WindowManager:focusWindow(id: string)
	local win = self.windows[id]
	if not win or not win.frame or not win.frame.Parent then
		return
	end
	if win.minimized then
		win.minimized = false
		win.frame.Visible = true
	end
	self.topZIndex += 2
	win.frame.ZIndex = self.topZIndex
	self.activeWindowId = id
	-- Перемещаем в конец очереди фокуса для Alt+Tab / Flip 3D
	for i, wid in ipairs(self.windowOrder) do
		if wid == id then
			table.remove(self.windowOrder, i)
			break
		end
	end
	table.insert(self.windowOrder, id)
	self:refreshThemes()
	self:_notify()
end

function WindowManager:snapWindow(id: string, mode: string)
	local win = self.windows[id]
	if not win or not win.frame or win.canMaximize == false then
		return
	end
	if not win.maximized and not win.snappedSide then
		win.savedPos = win.frame.Position
		win.savedSize = win.frame.Size
	end
	SoundFX.playAeroSnap()
	if mode == "left" then
		win.maximized = false
		win.snappedSide = "left"
		win.frame.Position = UDim2.fromOffset(0, 0)
		win.frame.Size = UDim2.new(0.5, 0, 1, 0)
	elseif mode == "right" then
		win.maximized = false
		win.snappedSide = "right"
		win.frame.Position = UDim2.fromScale(0.5, 0)
		win.frame.Size = UDim2.new(0.5, 0, 1, 0)
	elseif mode == "max" then
		win.maximized = true
		win.snappedSide = nil
		win.frame.Position = UDim2.fromOffset(0, 0)
		win.frame.Size = UDim2.fromScale(1, 1)
	end
	self:focusWindow(id)
end

function WindowManager:restoreWindow(id: string)
	local win = self.windows[id]
	if not win or not win.frame then
		return
	end
	win.maximized = false
	win.snappedSide = nil
	win.frame.Position = win.savedPos or UDim2.fromOffset(100, 56)
	win.frame.Size = win.savedSize or UDim2.fromOffset(win.width, win.height)
	self:focusWindow(id)
end

function WindowManager:minimizeWindow(id: string)
	local win = self.windows[id]
	if not win or not win.frame then
		return
	end
	win.minimized = true
	win.frame.Visible = false
	if self.activeWindowId == id then
		self.activeWindowId = nil
		for i = #self.windowOrder, 1, -1 do
			local cand = self.windows[self.windowOrder[i]]
			if cand and not cand.minimized then
				self.activeWindowId = cand.id
				break
			end
		end
	end
	self:refreshThemes()
	self:_notify()
end

function WindowManager:minimizeAll()
	for _, w in pairs(self.windows) do
		if w.frame then
			w.minimized = true
			w.frame.Visible = false
		end
	end
	self.activeWindowId = nil
	self:refreshThemes()
	self:_notify()
end

function WindowManager:toggleMaximize(id: string)
	local win = self.windows[id]
	if not win or not win.frame or win.canMaximize == false then
		return
	end
	if win.maximized or win.snappedSide then
		self:restoreWindow(id)
	else
		self:snapWindow(id, "max")
	end
end

function WindowManager:closeWindow(id: string)
	local win = self.windows[id]
	if not win then
		return
	end
	self.windows[id] = nil
	for i, wid in ipairs(self.windowOrder) do
		if wid == id then
			table.remove(self.windowOrder, i)
			break
		end
	end
	if win.onClose then
		pcall(win.onClose)
	end
	if win.frame and win.frame.Parent then
		win.frame:Destroy()
	end
	if self.activeWindowId == id then
		self.activeWindowId = nil
		for i = #self.windowOrder, 1, -1 do
			local cand = self.windows[self.windowOrder[i]]
			if cand and not cand.minimized then
				self.activeWindowId = cand.id
				break
			end
		end
	end
	self:refreshThemes()
	self:_notify()
end

function WindowManager:closeAll()
	for _, id in ipairs(table.clone(self.windowOrder)) do
		self:closeWindow(id)
	end
end

-- Отрисовка классического переключателя Alt+Tab (#6)
function WindowManager:cycleAltTab()
	self:toggleAltTab()
end

function WindowManager:toggleAltTab()
	self._flip3DOpen = false
	self._altTabOpen = not self._altTabOpen
	for _, ch in ipairs(self._switcherLayer:GetChildren()) do
		ch:Destroy()
	end
	if not self._altTabOpen then
		self._switcherLayer.Visible = false
		return
	end
	SoundFX.playClick()
	self._switcherLayer.Visible = true

	local openWins = self:getOpenWindows()
	local panelW = math.clamp(#openWins * 124 + 140, 280, 760)
	local panel = Instance.new("Frame")
	panel.Size = UDim2.fromOffset(panelW, 148)
	panel.Position = UDim2.fromScale(0.5, 0.5)
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.BackgroundColor3 = Color3.fromRGB(24, 52, 88)
	panel.BackgroundTransparency = 0.16
	panel.BorderSizePixel = 0
	panel.ZIndex = 9205
	panel.Parent = self._switcherLayer
	UIHelpers.addCorner(panel, 8)
	UIHelpers.addStroke(panel, Color3.fromRGB(168, 214, 255), 1.5, 0.2)
	UIHelpers.addAeroGlassStreaks(panel)

	local caption = Instance.new("TextLabel")
	caption.Size = UDim2.new(1, -20, 0, 26)
	caption.Position = UDim2.fromOffset(10, 6)
	caption.BackgroundTransparency = 1
	caption.Text = "Переключение окон Windows Aero (Alt + Tab)"
	caption.TextColor3 = Color3.fromRGB(240, 248, 255)
	caption.Font = Enum.Font.SourceSansSemibold
	caption.TextSize = 16
	caption.ZIndex = 9206
	caption.Parent = panel

	local row = Instance.new("ScrollingFrame")
	row.Size = UDim2.new(1, -20, 0, 102)
	row.Position = UDim2.fromOffset(10, 36)
	row.BackgroundTransparency = 1
	row.BorderSizePixel = 0
	row.ScrollBarThickness = 4
	row.CanvasSize = UDim2.fromOffset((#openWins + 1) * 116, 0)
	row.ZIndex = 9206
	row.Parent = panel

	for idx, w in ipairs(openWins) do
		local card = Instance.new("TextButton")
		card.Size = UDim2.fromOffset(108, 92)
		card.Position = UDim2.fromOffset((idx - 1) * 114, 4)
		local isAct = (self.activeWindowId == w.id)
		card.BackgroundColor3 = isAct and Color3.fromRGB(78, 156, 234) or Color3.fromRGB(36, 68, 108)
		card.BackgroundTransparency = 0.22
		card.BorderSizePixel = 0
		card.Text = ""
		card.ZIndex = 9207
		card.Parent = row
		UIHelpers.addCorner(card, 5)
		UIHelpers.addStroke(card, isAct and Color3.fromRGB(220, 244, 255) or Color3.fromRGB(110, 148, 188), 1)

		UIHelpers.createAppIcon(card, w.iconType, UDim2.fromOffset(38, 38), UDim2.new(0.5, 0, 0, 28), Vector2.new(0.5, 0.5)).ZIndex = 9208

		local tl = Instance.new("TextLabel")
		tl.Size = UDim2.new(1, -8, 0, 32)
		tl.Position = UDim2.fromOffset(4, 54)
		tl.BackgroundTransparency = 1
		tl.Text = w.title
		tl.TextWrapped = true
		tl.TextColor3 = Color3.fromRGB(255, 255, 255)
		tl.Font = Enum.Font.SourceSans
		tl.TextSize = 13
		tl.ZIndex = 9208
		tl.Parent = card

		card.Activated:Connect(function()
			SoundFX.playClick()
			self._altTabOpen = false
			self._switcherLayer.Visible = false
			self:focusWindow(w.id)
		end)
	end

	-- Плитка «Рабочий стол»
	local deskCard = Instance.new("TextButton")
	deskCard.Size = UDim2.fromOffset(108, 92)
	deskCard.Position = UDim2.fromOffset(#openWins * 114, 4)
	deskCard.BackgroundColor3 = Color3.fromRGB(36, 68, 108)
	deskCard.BackgroundTransparency = 0.22
	deskCard.BorderSizePixel = 0
	deskCard.Text = ""
	deskCard.ZIndex = 9207
	deskCard.Parent = row
	UIHelpers.addCorner(deskCard, 5)
	UIHelpers.addStroke(deskCard, Color3.fromRGB(110, 148, 188), 1)
	UIHelpers.createAppIcon(deskCard, "computer", UDim2.fromOffset(38, 38), UDim2.new(0.5, 0, 0, 28), Vector2.new(0.5, 0.5)).ZIndex = 9208
	local dtl = Instance.new("TextLabel")
	dtl.Size = UDim2.new(1, -8, 0, 32)
	dtl.Position = UDim2.fromOffset(4, 54)
	dtl.BackgroundTransparency = 1
	dtl.Text = "Рабочий стол"
	dtl.TextColor3 = Color3.fromRGB(255, 255, 255)
	dtl.Font = Enum.Font.SourceSans
	dtl.TextSize = 13
	dtl.ZIndex = 9208
	dtl.Parent = deskCard
	deskCard.Activated:Connect(function()
		SoundFX.playClick()
		self._altTabOpen = false
		self._switcherLayer.Visible = false
		self:minimizeAll()
	end)
end

-- Интерактивный каскад окон Windows Aero Flip 3D (#6)
function WindowManager:toggleFlip3D()
	self._altTabOpen = false
	self._flip3DOpen = not self._flip3DOpen
	for _, ch in ipairs(self._switcherLayer:GetChildren()) do
		ch:Destroy()
	end
	if not self._flip3DOpen then
		self._switcherLayer.Visible = false
		return
	end
	SoundFX.playAeroSnap()
	self._switcherLayer.Visible = true

	local header = Instance.new("TextLabel")
	header.Size = UDim2.new(1, 0, 0, 34)
	header.Position = UDim2.fromOffset(0, 14)
	header.BackgroundTransparency = 1
	header.Text = "Aero Flip 3D — выберите окно в каскаде или нажмите «Листать каскад»"
	header.TextColor3 = Color3.fromRGB(236, 246, 255)
	header.Font = Enum.Font.SourceSansSemibold
	header.TextSize = 18
	header.ZIndex = 9205
	header.Parent = self._switcherLayer

	local openWins = self:getOpenWindows()
	local offsetIndex = 0

	local stage = Instance.new("Frame")
	stage.Size = UDim2.new(1, -80, 1, -110)
	stage.Position = UDim2.fromOffset(40, 54)
	stage.BackgroundTransparency = 1
	stage.ZIndex = 9205
	stage.Parent = self._switcherLayer

	local function renderStack()
		for _, ch in ipairs(stage:GetChildren()) do
			ch:Destroy()
		end
		if #openWins == 0 then
			local emptyLbl = Instance.new("TextLabel")
			emptyLbl.Size = UDim2.fromScale(1, 1)
			emptyLbl.BackgroundTransparency = 1
			emptyLbl.Text = "Нет открытых окон на рабочем столе"
			emptyLbl.TextColor3 = Color3.fromRGB(220, 234, 250)
			emptyLbl.Font = Enum.Font.SourceSans
			emptyLbl.TextSize = 20
			emptyLbl.ZIndex = 9206
			emptyLbl.Parent = stage
			return
		end

		for depth = #openWins, 1, -1 do
			local idx = ((depth - 1 + offsetIndex) % #openWins) + 1
			local w = openWins[idx]
			local scale = math.clamp(1.0 - (depth - 1) * 0.11, 0.48, 1.0)
			local cardW = math.floor(460 * scale)
			local cardH = math.floor(290 * scale)
			local posX = 90 + (depth - 1) * 78
			local posY = 170 - (depth - 1) * 28

			local card = Instance.new("TextButton")
			card.Size = UDim2.fromOffset(cardW, cardH)
			card.Position = UDim2.fromOffset(posX, math.max(12, posY))
			card.Rotation = -5 + (depth - 1) * 1.2
			card.BackgroundColor3 = Color3.fromRGB(118, 182, 242)
			card.BackgroundTransparency = 0.14
			card.BorderSizePixel = 0
			card.Text = ""
			card.AutoButtonColor = false
			card.ZIndex = 9220 - depth
			card.Parent = stage
			UIHelpers.addCorner(card, 7)
			UIHelpers.addStroke(card, Color3.fromRGB(228, 246, 255), (depth == 1) and 2.2 or 1.1)

			local tLbl = Instance.new("TextLabel")
			tLbl.Size = UDim2.new(1, -44, 0, 26)
			tLbl.Position = UDim2.fromOffset(34, 3)
			tLbl.BackgroundTransparency = 1
			tLbl.Text = w.title
			tLbl.TextXAlignment = Enum.TextXAlignment.Left
			tLbl.TextColor3 = Color3.fromRGB(16, 26, 40)
			tLbl.Font = Enum.Font.SourceSansSemibold
			tLbl.TextSize = 15
			tLbl.ZIndex = card.ZIndex + 1
			tLbl.Parent = card

			UIHelpers.createAppIcon(card, w.iconType, UDim2.fromOffset(20, 20), UDim2.fromOffset(18, 16), Vector2.new(0.5, 0.5)).ZIndex = card.ZIndex + 1

			local bodyPreview = Instance.new("Frame")
			bodyPreview.Size = UDim2.new(1, -14, 1, -36)
			bodyPreview.Position = UDim2.fromOffset(7, 29)
			bodyPreview.BackgroundColor3 = Color3.fromRGB(244, 248, 253)
			bodyPreview.BorderSizePixel = 0
			bodyPreview.ZIndex = card.ZIndex + 1
			bodyPreview.Parent = card
			UIHelpers.addCorner(bodyPreview, 3)

			UIHelpers.createAppIcon(bodyPreview, w.iconType, UDim2.fromOffset(64, 64), UDim2.fromScale(0.5, 0.44), Vector2.new(0.5, 0.5)).ZIndex = card.ZIndex + 2

			local procSub = Instance.new("TextLabel")
			procSub.Size = UDim2.new(1, -20, 0, 24)
			procSub.Position = UDim2.new(0, 10, 1, -32)
			procSub.BackgroundTransparency = 1
			procSub.Text = w.processName .. (w.minimized and " (Свёрнуто)" or " (Активно)")
			procSub.TextColor3 = Color3.fromRGB(68, 86, 110)
			procSub.Font = Enum.Font.SourceSans
			procSub.TextSize = 14
			procSub.ZIndex = card.ZIndex + 2
			procSub.Parent = bodyPreview

			card.Activated:Connect(function()
				SoundFX.playClick()
				self._flip3DOpen = false
				self._switcherLayer.Visible = false
				self:focusWindow(w.id)
			end)
		end
	end

	renderStack()

	local cycleBtn = UIHelpers.createAeroButton(
		self._switcherLayer,
		"Листать каскад (Tab)",
		UDim2.fromOffset(176, 30),
		UDim2.new(0.5, -184, 1, -44),
		function()
			offsetIndex = offsetIndex + 1
			renderStack()
		end
	)
	cycleBtn.ZIndex = 9240

	local closeFlipBtn = UIHelpers.createAeroButton(
		self._switcherLayer,
		"Закрыть Flip 3D",
		UDim2.fromOffset(156, 30),
		UDim2.new(0.5, 8, 1, -44),
		function()
			self._flip3DOpen = false
			self._switcherLayer.Visible = false
		end
	)
	closeFlipBtn.ZIndex = 9240
end

function WindowManager:createWindow(spec: WindowSpec)
	if self.windows[spec.id] then
		self:focusWindow(spec.id)
		return self.windows[spec.id]
	end

	self.fs:recordAppLaunch(spec.appId)

	local theme = self.fs:getTheme()
	local layerSize = self.windowsLayer.AbsoluteSize
	local cascadeOffset = (#self.windowOrder % 6) * 24

	local defaultX = spec.posX
	if not defaultX then
		if layerSize.X > spec.width + 40 then
			defaultX = math.floor((layerSize.X - spec.width) * 0.5) + cascadeOffset - 36
		else
			defaultX = 36 + cascadeOffset
		end
	end
	local defaultY = spec.posY
	if not defaultY then
		if layerSize.Y > spec.height + 70 then
			defaultY = math.max(32, math.floor((layerSize.Y - spec.height) * 0.5) + cascadeOffset - 20)
		else
			defaultY = 34 + cascadeOffset
		end
	end

	self.topZIndex += 2

	local outer = Instance.new("Frame")
	outer.Name = "Win_" .. spec.id
	outer.Size = UDim2.fromOffset(spec.width, spec.height)
	outer.Position = UDim2.fromOffset(defaultX, defaultY)
	outer.BackgroundColor3 = spec.customFrameColor or theme.windowFrameActive
	outer.BackgroundTransparency = spec.customFrameColor and 0.02 or theme.windowTransparency
	outer.BorderSizePixel = 0
	outer.ZIndex = self.topZIndex
	outer.Active = true
	outer.Parent = self.windowsLayer

	UIHelpers.addCorner(outer, 7)
	UIHelpers.addStroke(outer, Color3.fromRGB(36, 52, 74), 1.4, 0.12)
	UIHelpers.addDropShadow(outer, -1)

	local reflections = UIHelpers.addAeroGlassStreaks(outer)
	reflections.Visible = self.fs.aeroGlassEnabled and not theme.classicMode and not spec.customFrameColor

	-- Плавное открытие окна в духе Windows 7 DWM (#83)
	local uiScale = Instance.new("UIScale")
	uiScale.Scale = 0.94
	uiScale.Parent = outer
	task.spawn(function()
		local steps = { 0.97, 0.99, 1.0 }
		for _, s in ipairs(steps) do
			if not outer.Parent then
				break
			end
			uiScale.Scale = s
			task.wait(0.02)
		end
	end)

	-- Верхний внутренний стеклянный кант 1px
	local shine = Instance.new("Frame")
	shine.Name = "AeroShine"
	shine.Size = UDim2.new(1, -4, 0, 14)
	shine.Position = UDim2.fromOffset(2, 2)
	shine.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	shine.BackgroundTransparency = 0.72
	shine.BorderSizePixel = 0
	shine.Parent = outer
	UIHelpers.addCorner(shine, 5)

	local titleBar = Instance.new("Frame")
	titleBar.Name = "TitleBar"
	titleBar.Size = UDim2.new(1, -12, 0, 28)
	titleBar.Position = UDim2.fromOffset(6, 2)
	titleBar.BackgroundTransparency = 1
	titleBar.Active = true
	titleBar.Parent = outer

	UIHelpers.createAppIcon(titleBar, spec.iconType, UDim2.fromOffset(18, 18), UDim2.fromOffset(11, 14), Vector2.new(0.5, 0.5))

	local titleLbl = Instance.new("TextLabel")
	titleLbl.Name = "Title"
	titleLbl.Size = UDim2.new(1, -140, 1, 0)
	titleLbl.Position = UDim2.fromOffset(25, 0)
	titleLbl.BackgroundTransparency = 1
	titleLbl.Text = spec.title
	titleLbl.TextXAlignment = Enum.TextXAlignment.Left
	titleLbl.TextColor3 = spec.customFrameColor and Color3.fromRGB(250, 242, 242) or Color3.fromRGB(16, 24, 36)
	titleLbl.TextStrokeColor3 = spec.customFrameColor and Color3.fromRGB(40, 0, 0) or Color3.fromRGB(246, 252, 255)
	titleLbl.TextStrokeTransparency = spec.customFrameColor and 0.65 or 0.30
	titleLbl.Font = Enum.Font.SourceSansSemibold
	titleLbl.TextSize = 15
	titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
	titleLbl.Parent = titleBar

	-- Аутентичный блок кнопок заголовка Windows 7 Aero ([ _ ][ □ ][ X ])
	local btnCluster = Instance.new("Frame")
	btnCluster.Size = UDim2.fromOffset(102, 20)
	btnCluster.Position = UDim2.new(1, -100, 0, 0)
	btnCluster.BackgroundColor3 = Color3.fromRGB(212, 228, 246)
	btnCluster.BackgroundTransparency = 0.30
	btnCluster.BorderSizePixel = 0
	btnCluster.Parent = titleBar
	UIHelpers.addCorner(btnCluster, 4)
	UIHelpers.addStroke(btnCluster, Color3.fromRGB(72, 94, 120), 1, 0.22)

	local minBtn = Instance.new("TextButton")
	minBtn.Size = UDim2.fromOffset(28, 20)
	minBtn.Position = UDim2.fromOffset(0, 0)
	minBtn.BackgroundTransparency = 0.85
	minBtn.BackgroundColor3 = Color3.fromRGB(162, 214, 255)
	minBtn.BorderSizePixel = 0
	minBtn.Text = "_"
	minBtn.TextColor3 = Color3.fromRGB(22, 30, 44)
	minBtn.Font = Enum.Font.GothamBold
	minBtn.TextSize = 12
	minBtn.Parent = btnCluster
	minBtn.MouseEnter:Connect(function() minBtn.BackgroundTransparency = 0.25 end)
	minBtn.MouseLeave:Connect(function() minBtn.BackgroundTransparency = 0.85 end)

	local maxBtn = Instance.new("TextButton")
	maxBtn.Size = UDim2.fromOffset(28, 20)
	maxBtn.Position = UDim2.fromOffset(28, 0)
	maxBtn.BackgroundTransparency = 0.85
	maxBtn.BackgroundColor3 = Color3.fromRGB(162, 214, 255)
	maxBtn.BorderSizePixel = 0
	maxBtn.Text = "[]"
	maxBtn.TextColor3 = (spec.canMaximize == false) and Color3.fromRGB(130, 140, 152) or Color3.fromRGB(22, 30, 44)
	maxBtn.Font = Enum.Font.GothamBold
	maxBtn.TextSize = 10
	maxBtn.Parent = btnCluster
	if spec.canMaximize ~= false then
		maxBtn.MouseEnter:Connect(function() maxBtn.BackgroundTransparency = 0.25 end)
		maxBtn.MouseLeave:Connect(function() maxBtn.BackgroundTransparency = 0.85 end)
	end

	local closeBtn = Instance.new("TextButton")
	closeBtn.Size = UDim2.fromOffset(46, 20)
	closeBtn.Position = UDim2.fromOffset(56, 0)
	closeBtn.BackgroundColor3 = Color3.fromRGB(206, 66, 54)
	closeBtn.BackgroundTransparency = 0.06
	closeBtn.BorderSizePixel = 0
	closeBtn.Text = "X"
	closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	closeBtn.Font = Enum.Font.GothamBold
	closeBtn.TextSize = 11
	closeBtn.Parent = btnCluster
	UIHelpers.addCorner(closeBtn, 3)
	local closeGrad = UIHelpers.addGradient(closeBtn, Color3.fromRGB(244, 124, 110), Color3.fromRGB(174, 34, 24), 90)
	closeBtn.MouseEnter:Connect(function()
		closeGrad.Color = ColorSequence.new(Color3.fromRGB(255, 148, 134), Color3.fromRGB(208, 44, 32))
	end)
	closeBtn.MouseLeave:Connect(function()
		closeGrad.Color = ColorSequence.new(Color3.fromRGB(244, 124, 110), Color3.fromRGB(174, 34, 24))
	end)

	local content = Instance.new("Frame")
	content.Name = "Content"
	content.Size = UDim2.new(1, -14, 1, -37)
	content.Position = UDim2.fromOffset(7, 30)
	content.BackgroundColor3 = Color3.fromRGB(244, 247, 252)
	content.BorderSizePixel = 0
	content.ClipsDescendants = true
	content.Parent = outer
	UIHelpers.addCorner(content, 2)
	UIHelpers.addStroke(content, Color3.fromRGB(86, 106, 130), 1)

	local winRecord = {
		id = spec.id,
		appId = spec.appId,
		title = spec.title,
		iconType = spec.iconType,
		processName = spec.processName or (spec.appId .. ".exe"),
		width = spec.width,
		height = spec.height,
		canMaximize = spec.canMaximize,
		customFrameColor = spec.customFrameColor,
		frame = outer,
		content = content,
		reflections = reflections,
		titleLabel = titleLbl,
		minimized = false,
		maximized = false,
		snappedSide = nil,
		savedPos = outer.Position,
		savedSize = outer.Size,
		onClose = spec.onClose,
		setTitle = function(rec, newTitle: string)
			rec.title = newTitle
			titleLbl.Text = newTitle
		end,
	}

	-- Уголок изменения размера окна справа внизу
	if spec.resizable ~= false and spec.canMaximize ~= false then
		local grip = Instance.new("TextButton")
		grip.Name = "ResizeGrip"
		grip.Size = UDim2.fromOffset(14, 14)
		grip.Position = UDim2.new(1, -14, 1, -14)
		grip.BackgroundTransparency = 1
		grip.Text = ""
		grip.ZIndex = outer.ZIndex + 3
		grip.Parent = outer
		grip.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				if not winRecord.maximized and not winRecord.snappedSide then
					self._resizingWin = winRecord
					self._dragStartMouse = Vector2.new(input.Position.X, input.Position.Y)
					self._resizeStartSize = Vector2.new(outer.AbsoluteSize.X, outer.AbsoluteSize.Y)
				end
			end
		end)
	end

	self.windows[spec.id] = winRecord
	table.insert(self.windowOrder, spec.id)
	self.activeWindowId = spec.id

	outer.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			if self.activeWindowId ~= spec.id then
				self:focusWindow(spec.id)
			end
		end
	end)

	local lastClickAt = 0
	titleBar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			self:focusWindow(spec.id)
			local now = os.clock()
			if now - lastClickAt < 0.34 and spec.canMaximize ~= false then
				lastClickAt = 0
				self:toggleMaximize(spec.id)
				return
			end
			lastClickAt = now
			self._draggingWin = winRecord
			self._dragStartMouse = Vector2.new(input.Position.X, input.Position.Y)
			self._dragStartPos = Vector2.new(outer.Position.X.Offset, outer.Position.Y.Offset)
		end
	end)

	minBtn.Activated:Connect(function()
		SoundFX.playClick()
		self:minimizeWindow(spec.id)
	end)

	maxBtn.Activated:Connect(function()
		if spec.canMaximize ~= false then
			SoundFX.playClick()
			self:toggleMaximize(spec.id)
		end
	end)

	closeBtn.Activated:Connect(function()
		SoundFX.playClick()
		self:closeWindow(spec.id)
	end)

	self:refreshThemes()
	self:_notify()
	return winRecord
end

return WindowManager
