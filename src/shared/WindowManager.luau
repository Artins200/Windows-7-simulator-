--!nonstrict
-- Оконный менеджер Aero Glass для Windows 7 Simulator
-- Поддерживает перетаскивание заголовка, ZIndex-фокус, сворачивание в панель задач, разворачивание и закрытие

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
	self.windows = {} -- [id] = windowRecord
	self.windowOrder = {} -- list of ids
	self.activeWindowId = nil
	self.topZIndex = 5
	self._onWindowsChanged = {}
	self._draggingWin = nil
	self._dragStartMouse = Vector2.zero
	self._dragStartPos = Vector2.zero

	-- Глобальная обработка перемещения окна мышью или тачем
	self._inputChangedConn = UserInputService.InputChanged:Connect(function(input)
		if not self._draggingWin then
			return
		end
		if
			input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch
		then
			local win = self._draggingWin
			if not win or win.maximized or not win.frame or not win.frame.Parent then
				self._draggingWin = nil
				return
			end
			local delta = Vector2.new(input.Position.X, input.Position.Y) - self._dragStartMouse
			local layerSize = self.windowsLayer.AbsoluteSize
			local maxX = math.max(80, layerSize.X - 80)
			local maxY = math.max(60, layerSize.Y - 68)
			local nx = math.clamp(self._dragStartPos.X + delta.X, -win.width + 120, maxX)
			local ny = math.clamp(self._dragStartPos.Y + delta.Y, 0, maxY)
			win.frame.Position = UDim2.fromOffset(nx, ny)
			win.savedPos = win.frame.Position
		end
	end)

	self._inputEndedConn = UserInputService.InputEnded:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			self._draggingWin = nil
		end
	end)

	fs:onChanged(function(reason)
		if reason == "theme" then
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
	self.topZIndex += 1
	win.frame.ZIndex = self.topZIndex
	self.activeWindowId = id
	self:refreshThemes()
	self:_notify()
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
	win.maximized = not win.maximized
	if win.maximized then
		win.savedPos = win.frame.Position
		win.savedSize = win.frame.Size
		win.frame.Position = UDim2.fromOffset(0, 0)
		win.frame.Size = UDim2.new(1, 0, 1, -40)
	else
		win.frame.Position = win.savedPos or UDim2.fromOffset(100, 56)
		win.frame.Size = win.savedSize or UDim2.fromOffset(win.width, win.height)
	end
	self:focusWindow(id)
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

function WindowManager:createWindow(spec: WindowSpec)
	-- Если окно с таким id уже открыто — активируем его
	if self.windows[spec.id] then
		self:focusWindow(spec.id)
		return self.windows[spec.id]
	end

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
			defaultY = math.max(36, math.floor((layerSize.Y - 40 - spec.height) * 0.5) + cascadeOffset - 24)
		else
			defaultY = 38 + cascadeOffset
		end
	end

	self.topZIndex += 1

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
	UIHelpers.addStroke(outer, Color3.fromRGB(38, 56, 78), 1.4, 0.15)

	-- Стеклянный блик Aero сверху рамки
	local shine = Instance.new("Frame")
	shine.Name = "AeroShine"
	shine.Size = UDim2.new(1, -4, 0, 15)
	shine.Position = UDim2.fromOffset(2, 2)
	shine.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	shine.BackgroundTransparency = 0.72
	shine.BorderSizePixel = 0
	shine.Parent = outer
	UIHelpers.addCorner(shine, 5)

	-- Строка заголовка окна (30 px)
	local titleBar = Instance.new("Frame")
	titleBar.Name = "TitleBar"
	titleBar.Size = UDim2.new(1, -12, 0, 28)
	titleBar.Position = UDim2.fromOffset(6, 2)
	titleBar.BackgroundTransparency = 1
	titleBar.Active = true
	titleBar.Parent = outer

	UIHelpers.createAppIcon(titleBar, spec.iconType, UDim2.fromOffset(18, 18), UDim2.fromOffset(12, 14), Vector2.new(0.5, 0.5))

	local titleLbl = Instance.new("TextLabel")
	titleLbl.Name = "Title"
	titleLbl.Size = UDim2.new(1, -138, 1, 0)
	titleLbl.Position = UDim2.fromOffset(26, 0)
	titleLbl.BackgroundTransparency = 1
	titleLbl.Text = spec.title
	titleLbl.TextXAlignment = Enum.TextXAlignment.Left
	titleLbl.TextColor3 = spec.customFrameColor and Color3.fromRGB(250, 240, 240) or Color3.fromRGB(16, 24, 36)
	titleLbl.TextStrokeColor3 = spec.customFrameColor and Color3.fromRGB(40, 0, 0) or Color3.fromRGB(245, 252, 255)
	titleLbl.TextStrokeTransparency = spec.customFrameColor and 0.65 or 0.35
	titleLbl.Font = Enum.Font.SourceSansSemibold
	titleLbl.TextSize = 15
	titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
	titleLbl.Parent = titleBar

	-- Кнопки управления окном Aero (Свернуть, Развернуть, Закрыть)
	local btnCluster = Instance.new("Frame")
	btnCluster.Size = UDim2.fromOffset(102, 20)
	btnCluster.Position = UDim2.new(1, -100, 0, 1)
	btnCluster.BackgroundColor3 = Color3.fromRGB(210, 226, 244)
	btnCluster.BackgroundTransparency = 0.32
	btnCluster.BorderSizePixel = 0
	btnCluster.Parent = titleBar
	UIHelpers.addCorner(btnCluster, 4)
	UIHelpers.addStroke(btnCluster, Color3.fromRGB(76, 98, 124), 1, 0.25)

	local minBtn = Instance.new("TextButton")
	minBtn.Size = UDim2.fromOffset(28, 20)
	minBtn.Position = UDim2.fromOffset(0, 0)
	minBtn.BackgroundTransparency = 0.85
	minBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	minBtn.BorderSizePixel = 0
	minBtn.Text = "—"
	minBtn.TextColor3 = Color3.fromRGB(24, 32, 46)
	minBtn.Font = Enum.Font.GothamBold
	minBtn.TextSize = 11
	minBtn.Parent = btnCluster

	local maxBtn = Instance.new("TextButton")
	maxBtn.Size = UDim2.fromOffset(28, 20)
	maxBtn.Position = UDim2.fromOffset(28, 0)
	maxBtn.BackgroundTransparency = 0.85
	maxBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	maxBtn.BorderSizePixel = 0
	maxBtn.Text = "□"
	maxBtn.TextColor3 = (spec.canMaximize == false) and Color3.fromRGB(130, 140, 152) or Color3.fromRGB(24, 32, 46)
	maxBtn.Font = Enum.Font.GothamBold
	maxBtn.TextSize = 13
	maxBtn.Parent = btnCluster

	local closeBtn = Instance.new("TextButton")
	closeBtn.Size = UDim2.fromOffset(46, 20)
	closeBtn.Position = UDim2.fromOffset(56, 0)
	closeBtn.BackgroundColor3 = Color3.fromRGB(208, 68, 56)
	closeBtn.BackgroundTransparency = 0.08
	closeBtn.BorderSizePixel = 0
	closeBtn.Text = "✕"
	closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	closeBtn.Font = Enum.Font.GothamBold
	closeBtn.TextSize = 12
	closeBtn.Parent = btnCluster
	UIHelpers.addCorner(closeBtn, 3)
	UIHelpers.addGradient(closeBtn, Color3.fromRGB(244, 122, 108), Color3.fromRGB(178, 36, 26), 90)

	-- Внутренняя клиентская область окна
	local content = Instance.new("Frame")
	content.Name = "Content"
	content.Size = UDim2.new(1, -14, 1, -37)
	content.Position = UDim2.fromOffset(7, 30)
	content.BackgroundColor3 = Color3.fromRGB(244, 247, 252)
	content.BorderSizePixel = 0
	content.ClipsDescendants = true
	content.Parent = outer
	UIHelpers.addCorner(content, 2)
	UIHelpers.addStroke(content, Color3.fromRGB(88, 108, 132), 1)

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
		titleLabel = titleLbl,
		minimized = false,
		maximized = false,
		savedPos = outer.Position,
		savedSize = outer.Size,
		onClose = spec.onClose,
		setTitle = function(_, newTitle: string)
			titleLbl.Text = newTitle
		end,
	}

	self.windows[spec.id] = winRecord
	table.insert(self.windowOrder, spec.id)
	self.activeWindowId = spec.id

	-- Фокус по клику на любую часть окна
	outer.InputBegan:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			if self.activeWindowId ~= spec.id then
				self:focusWindow(spec.id)
			end
		end
	end)

	-- Начало перетаскивания за заголовок
	titleBar.InputBegan:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			self:focusWindow(spec.id)
			if not winRecord.maximized then
				self._draggingWin = winRecord
				self._dragStartMouse = Vector2.new(input.Position.X, input.Position.Y)
				self._dragStartPos = Vector2.new(outer.Position.X.Offset, outer.Position.Y.Offset)
			end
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
