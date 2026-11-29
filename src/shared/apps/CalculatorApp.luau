--!nonstrict
-- Точная копия Калькулятора Windows 7 (соответствует скриншоту 32.png)

local UserInputService = game:GetService("UserInputService")
local UIHelpers = require(script.Parent.Parent.UIHelpers)
local SoundFX = require(script.Parent.Parent.SoundFX)

local CalculatorApp = {}

function CalculatorApp.open(wm: any, _fs: any)
	local existing = wm:getWindowByApp("calculator")
	if existing then
		wm:focusWindow(existing.id)
		return existing
	end

	local keyConn: RBXScriptConnection? = nil

	local win = wm:createWindow({
		id = "app_calculator",
		appId = "calculator",
		title = "Калькулятор",
		iconType = "calculator",
		processName = "calc.exe",
		width = 252,
		height = 348,
		canMaximize = false,
		onClose = function()
			if keyConn then
				keyConn:Disconnect()
				keyConn = nil
			end
		end,
	})

	local root = win.content
	root.BackgroundColor3 = Color3.fromRGB(217, 228, 241)
	UIHelpers.addGradient(root, Color3.fromRGB(237, 244, 252), Color3.fromRGB(208, 222, 239), 90)

	-- Строка меню View / Edit / Help (Вид / Правка / Справка)
	local menuBar = Instance.new("Frame")
	menuBar.Size = UDim2.new(1, 0, 0, 22)
	menuBar.BackgroundColor3 = Color3.fromRGB(232, 239, 248)
	menuBar.BorderSizePixel = 0
	menuBar.Parent = root
	UIHelpers.addGradient(menuBar, Color3.fromRGB(246, 250, 255), Color3.fromRGB(214, 226, 242), 90)

	local menuLbl = Instance.new("TextLabel")
	menuLbl.Size = UDim2.new(1, -12, 1, 0)
	menuLbl.Position = UDim2.fromOffset(8, 0)
	menuLbl.BackgroundTransparency = 1
	menuLbl.Text = "Вид     Правка     Справка"
	menuLbl.TextXAlignment = Enum.TextXAlignment.Left
	menuLbl.TextColor3 = Color3.fromRGB(28, 36, 52)
	menuLbl.Font = Enum.Font.SourceSans
	menuLbl.TextSize = 14
	menuLbl.Parent = menuBar

	-- Экран калькулятора (LCD)
	local lcd = Instance.new("Frame")
	lcd.Size = UDim2.new(1, -20, 0, 56)
	lcd.Position = UDim2.fromOffset(10, 30)
	lcd.BackgroundColor3 = Color3.fromRGB(242, 247, 252)
	lcd.BorderSizePixel = 0
	lcd.Parent = root
	UIHelpers.addCorner(lcd, 2)
	UIHelpers.addStroke(lcd, Color3.fromRGB(142, 156, 173), 1)
	UIHelpers.addGradient(lcd, Color3.fromRGB(229, 239, 249), Color3.fromRGB(250, 253, 255), 90)

	local exprLbl = Instance.new("TextLabel")
	exprLbl.Name = "HistoryLabel"
	exprLbl.Size = UDim2.new(1, -14, 0, 18)
	exprLbl.Position = UDim2.fromOffset(7, 3)
	exprLbl.BackgroundTransparency = 1
	exprLbl.Text = ""
	exprLbl.TextXAlignment = Enum.TextXAlignment.Right
	exprLbl.TextColor3 = Color3.fromRGB(88, 102, 120)
	exprLbl.Font = Enum.Font.RobotoMono
	exprLbl.TextSize = 12
	exprLbl.TextTruncate = Enum.TextTruncate.AtStart
	exprLbl.Parent = lcd

	local memBadge = Instance.new("TextLabel")
	memBadge.Size = UDim2.fromOffset(20, 22)
	memBadge.Position = UDim2.fromOffset(6, 28)
	memBadge.BackgroundTransparency = 1
	memBadge.Text = ""
	memBadge.TextColor3 = Color3.fromRGB(36, 58, 92)
	memBadge.Font = Enum.Font.RobotoMono
	memBadge.TextSize = 13
	memBadge.Parent = lcd

	local displayLbl = Instance.new("TextLabel")
	displayLbl.Name = "MainDisplay"
	displayLbl.Size = UDim2.new(1, -28, 0, 32)
	displayLbl.Position = UDim2.fromOffset(22, 21)
	displayLbl.BackgroundTransparency = 1
	displayLbl.Text = "0"
	displayLbl.TextXAlignment = Enum.TextXAlignment.Right
	displayLbl.TextColor3 = Color3.fromRGB(18, 24, 34)
	displayLbl.Font = Enum.Font.RobotoMono
	displayLbl.TextSize = 24
	displayLbl.TextScaled = false
	displayLbl.TextTruncate = Enum.TextTruncate.AtEnd
	displayLbl.Parent = lcd

	-- Логика калькулятора
	local currentInput = "0"
	local storedValue: number? = nil
	local pendingOp: string? = nil
	local resetOnNextDigit = false
	local memoryValue = 0
	local hasMemory = false
	local errorState = false

	local function formatNumber(n: number): string
		if n ~= n or math.abs(n) == math.huge then
			errorState = true
			return "Деление на 0"
		end
		if math.abs(n - math.floor(n + 0.5)) < 1e-10 and math.abs(n) < 1e14 then
			return tostring(math.floor(n + 0.5))
		end
		local s = string.format("%.8f", n)
		s = string.gsub(s, "0+$", "")
		s = string.gsub(s, "%.$", "")
		return s
	end

	local function updateDisplay()
		displayLbl.Text = currentInput
		displayLbl.TextSize = (#currentInput > 11) and 17 or 24
		memBadge.Text = hasMemory and "M" or ""
		if storedValue ~= nil and pendingOp ~= nil then
			exprLbl.Text = formatNumber(storedValue) .. " " .. pendingOp
		else
			exprLbl.Text = ""
		end
	end

	local function computeBinary(a: number, op: string, b: number): number?
		if op == "+" then
			return a + b
		elseif op == "-" then
			return a - b
		elseif op == "*" then
			return a * b
		elseif op == "/" then
			if math.abs(b) < 1e-15 then
				errorState = true
				currentInput = "Деление на 0"
				storedValue = nil
				pendingOp = nil
				resetOnNextDigit = true
				return nil
			end
			return a / b
		end
		return b
	end

	local function handleToken(tok: string)
		if errorState and tok ~= "C" and tok ~= "CE" then
			errorState = false
			currentInput = "0"
		end

		if string.match(tok, "^%d$") then
			if resetOnNextDigit or currentInput == "0" then
				currentInput = tok
				resetOnNextDigit = false
			elseif #currentInput < 15 then
				currentInput = currentInput .. tok
			end
		elseif tok == "." then
			if resetOnNextDigit then
				currentInput = "0."
				resetOnNextDigit = false
			elseif not string.find(currentInput, "%.") then
				currentInput = currentInput .. "."
			end
		elseif tok == "C" then
			currentInput = "0"
			storedValue = nil
			pendingOp = nil
			resetOnNextDigit = false
			errorState = false
		elseif tok == "CE" then
			currentInput = "0"
			errorState = false
		elseif tok == "←" then
			if not resetOnNextDigit then
				if #currentInput <= 1 or (#currentInput == 2 and string.sub(currentInput, 1, 1) == "-") then
					currentInput = "0"
				else
					currentInput = string.sub(currentInput, 1, #currentInput - 1)
				end
			end
		elseif tok == "±" then
			local v = tonumber(currentInput) or 0
			currentInput = formatNumber(-v)
		elseif tok == "√" then
			local v = tonumber(currentInput) or 0
			if v < 0 then
				errorState = true
				currentInput = "Неверн. ввод"
				resetOnNextDigit = true
			else
				currentInput = formatNumber(math.sqrt(v))
				resetOnNextDigit = true
			end
		elseif tok == "1/x" then
			local v = tonumber(currentInput) or 0
			if math.abs(v) < 1e-15 then
				errorState = true
				currentInput = "Деление на 0"
			else
				currentInput = formatNumber(1 / v)
			end
			resetOnNextDigit = true
		elseif tok == "%" then
			local v = tonumber(currentInput) or 0
			if storedValue ~= nil then
				currentInput = formatNumber(storedValue * (v / 100))
			else
				currentInput = formatNumber(v / 100)
			end
			resetOnNextDigit = true
		elseif tok == "MC" then
			memoryValue = 0
			hasMemory = false
		elseif tok == "MR" then
			if hasMemory then
				currentInput = formatNumber(memoryValue)
				resetOnNextDigit = true
			end
		elseif tok == "MS" then
			memoryValue = tonumber(currentInput) or 0
			hasMemory = true
			resetOnNextDigit = true
		elseif tok == "M+" then
			memoryValue += (tonumber(currentInput) or 0)
			hasMemory = true
			resetOnNextDigit = true
		elseif tok == "M-" then
			memoryValue -= (tonumber(currentInput) or 0)
			hasMemory = true
			resetOnNextDigit = true
		elseif tok == "+" or tok == "-" or tok == "*" or tok == "/" then
			local cur = tonumber(currentInput) or 0
			if storedValue ~= nil and pendingOp ~= nil and not resetOnNextDigit then
				local res = computeBinary(storedValue, pendingOp, cur)
				if res == nil then
					updateDisplay()
					return
				end
				storedValue = res
				currentInput = formatNumber(res)
			else
				storedValue = cur
			end
			pendingOp = tok
			resetOnNextDigit = true
		elseif tok == "=" then
			local cur = tonumber(currentInput) or 0
			if storedValue ~= nil and pendingOp ~= nil then
				local res = computeBinary(storedValue, pendingOp, cur)
				storedValue = nil
				pendingOp = nil
				if res ~= nil then
					currentInput = formatNumber(res)
				end
				resetOnNextDigit = true
			end
		end

		updateDisplay()
	end

	-- Сетка 5x6 кнопок Калькулятора Windows 7 (точно как на 32.png!)
	local startX = 10
	local startY = 96
	local cellW = 41
	local cellH = 31
	local gap = 4

	local buttonsSpec = {
		-- Ряд 1
		{ t = "MC", c = 1, r = 1, kind = "mem" },
		{ t = "MR", c = 2, r = 1, kind = "mem" },
		{ t = "MS", c = 3, r = 1, kind = "mem" },
		{ t = "M+", c = 4, r = 1, kind = "mem" },
		{ t = "M-", c = 5, r = 1, kind = "mem" },
		-- Ряд 2
		{ t = "←", c = 1, r = 2, kind = "op" },
		{ t = "CE", c = 2, r = 2, kind = "op" },
		{ t = "C", c = 3, r = 2, kind = "op" },
		{ t = "±", c = 4, r = 2, kind = "op" },
		{ t = "√", c = 5, r = 2, kind = "op" },
		-- Ряд 3
		{ t = "7", c = 1, r = 3, kind = "num" },
		{ t = "8", c = 2, r = 3, kind = "num" },
		{ t = "9", c = 3, r = 3, kind = "num" },
		{ t = "/", c = 4, r = 3, kind = "op" },
		{ t = "%", c = 5, r = 3, kind = "op" },
		-- Ряд 4
		{ t = "4", c = 1, r = 4, kind = "num" },
		{ t = "5", c = 2, r = 4, kind = "num" },
		{ t = "6", c = 3, r = 4, kind = "num" },
		{ t = "*", c = 4, r = 4, kind = "op" },
		{ t = "1/x", c = 5, r = 4, kind = "op" },
		-- Ряд 5
		{ t = "1", c = 1, r = 5, kind = "num" },
		{ t = "2", c = 2, r = 5, kind = "num" },
		{ t = "3", c = 3, r = 5, kind = "num" },
		{ t = "-", c = 4, r = 5, kind = "op" },
		{ t = "=", c = 5, r = 5, rs = 2, kind = "eq" },
		-- Ряд 6
		{ t = "0", c = 1, r = 6, cs = 2, kind = "num" },
		{ t = ".", c = 3, r = 6, kind = "num" },
		{ t = "+", c = 4, r = 6, kind = "op" },
	}

	for _, b in ipairs(buttonsSpec) do
		local cs = b.cs or 1
		local rs = b.rs or 1
		local w = cs * cellW + (cs - 1) * gap
		local h = rs * cellH + (rs - 1) * gap
		local x = startX + (b.c - 1) * (cellW + gap)
		local y = startY + (b.r - 1) * (cellH + gap)

		local btn = Instance.new("TextButton")
		btn.Name = "CalcBtn_" .. b.t
		btn.Size = UDim2.fromOffset(w, h)
		btn.Position = UDim2.fromOffset(x, y)
		btn.AutoButtonColor = false
		btn.BorderSizePixel = 0
		btn.Text = b.t
		btn.TextColor3 = Color3.fromRGB(30, 57, 91)
		btn.Font = (b.kind == "num") and Enum.Font.SourceSansSemibold or Enum.Font.SourceSans
		btn.TextSize = (b.kind == "num") and 18 or 15
		btn.Parent = root

		UIHelpers.addCorner(btn, 3)
		local stroke = UIHelpers.addStroke(btn, Color3.fromRGB(135, 151, 170), 1)
		local topCol = (b.kind == "num") and Color3.fromRGB(247, 251, 255) or Color3.fromRGB(234, 241, 249)
		local botCol = (b.kind == "num") and Color3.fromRGB(224, 234, 245) or Color3.fromRGB(210, 222, 236)
		local grad = UIHelpers.addGradient(btn, topCol, botCol, 90)

		btn.MouseEnter:Connect(function()
			stroke.Color = Color3.fromRGB(245, 182, 66)
			grad.Color = ColorSequence.new(Color3.fromRGB(255, 247, 226), Color3.fromRGB(255, 216, 138))
		end)
		btn.MouseLeave:Connect(function()
			stroke.Color = Color3.fromRGB(135, 151, 170)
			grad.Color = ColorSequence.new(topCol, botCol)
		end)
		btn.Activated:Connect(function()
			SoundFX.playClick()
			handleToken(b.t)
		end)
	end

	-- Поддержка ввода с клавиатуры, когда окно активно
	keyConn = UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if gameProcessed or wm.activeWindowId ~= win.id or win.minimized then
			return
		end
		local kc = input.KeyCode
		local map = {
			[Enum.KeyCode.Zero] = "0",
			[Enum.KeyCode.KeypadZero] = "0",
			[Enum.KeyCode.One] = "1",
			[Enum.KeyCode.KeypadOne] = "1",
			[Enum.KeyCode.Two] = "2",
			[Enum.KeyCode.KeypadTwo] = "2",
			[Enum.KeyCode.Three] = "3",
			[Enum.KeyCode.KeypadThree] = "3",
			[Enum.KeyCode.Four] = "4",
			[Enum.KeyCode.KeypadFour] = "4",
			[Enum.KeyCode.Five] = "5",
			[Enum.KeyCode.KeypadFive] = "5",
			[Enum.KeyCode.Six] = "6",
			[Enum.KeyCode.KeypadSix] = "6",
			[Enum.KeyCode.Seven] = "7",
			[Enum.KeyCode.KeypadSeven] = "7",
			[Enum.KeyCode.Eight] = "8",
			[Enum.KeyCode.KeypadEight] = "8",
			[Enum.KeyCode.Nine] = "9",
			[Enum.KeyCode.KeypadNine] = "9",
			[Enum.KeyCode.Period] = ".",
			[Enum.KeyCode.KeypadPeriod] = ".",
			[Enum.KeyCode.KeypadPlus] = "+",
			[Enum.KeyCode.KeypadMinus] = "-",
			[Enum.KeyCode.Minus] = "-",
			[Enum.KeyCode.KeypadMultiply] = "*",
			[Enum.KeyCode.KeypadDivide] = "/",
			[Enum.KeyCode.Slash] = "/",
			[Enum.KeyCode.Return] = "=",
			[Enum.KeyCode.KeypadEnter] = "=",
			[Enum.KeyCode.Equals] = "=",
			[Enum.KeyCode.Backspace] = "←",
			[Enum.KeyCode.Escape] = "C",
		}
		if map[kc] then
			handleToken(map[kc])
		end
	end)

	win.calcHandleToken = handleToken
	win.calcGetDisplay = function()
		return currentInput
	end

	return win
end

return CalculatorApp
