--!nonstrict
-- Стандартный и Инженерный Калькулятор Windows 7 (calc.exe)
-- В точности повторяет раскладку Windows 7 SP1 и переключается между режимами «Обычный» и «Инженерный»

local UIHelpers = require(script.Parent.Parent.UIHelpers)
local SoundFX = require(script.Parent.Parent.SoundFX)

local CalculatorApp = {}

function CalculatorApp.open(wm: any, fs: any)
	local existing = wm:getWindowByApp("calculator")
	if existing then
		wm:focusWindow(existing.id)
		return existing
	end

	local scientificMode = false

	local win = wm:createWindow({
		id = "app_calculator",
		appId = "calculator",
		title = "Калькулятор",
		iconType = "calculator",
		width = 236,
		height = 330,
		canMaximize = false,
		resizable = false,
		processName = "calc.exe",
	})

	local body = win.content
	body.BackgroundColor3 = Color3.fromRGB(217, 228, 241)

	local menuBar = Instance.new("Frame")
	menuBar.Size = UDim2.new(1, 0, 0, 22)
	menuBar.BackgroundColor3 = Color3.fromRGB(235, 242, 250)
	menuBar.BorderSizePixel = 0
	menuBar.Parent = body
	UIHelpers.addGradient(menuBar, Color3.fromRGB(246, 250, 255), Color3.fromRGB(218, 228, 242), 90)

	local viewModeBtn = Instance.new("TextButton")
	viewModeBtn.Size = UDim2.fromOffset(122, 22)
	viewModeBtn.Position = UDim2.fromOffset(4, 0)
	viewModeBtn.BackgroundTransparency = 1
	viewModeBtn.Text = "Вид: Обычный [v]"
	viewModeBtn.TextXAlignment = Enum.TextXAlignment.Left
	viewModeBtn.TextColor3 = Color3.fromRGB(24, 34, 48)
	viewModeBtn.Font = Enum.Font.SourceSans
	viewModeBtn.TextSize = 14
	viewModeBtn.Parent = menuBar

	local menuHelp = Instance.new("TextLabel")
	menuHelp.Size = UDim2.fromOffset(104, 22)
	menuHelp.Position = UDim2.fromOffset(128, 0)
	menuHelp.BackgroundTransparency = 1
	menuHelp.Text = "Правка   Справка"
	menuHelp.TextXAlignment = Enum.TextXAlignment.Left
	menuHelp.TextColor3 = Color3.fromRGB(48, 60, 78)
	menuHelp.Font = Enum.Font.SourceSans
	menuHelp.TextSize = 14
	menuHelp.Parent = menuBar

	-- ЖК-дисплей калькулятора Windows 7
	local lcd = Instance.new("Frame")
	lcd.Size = UDim2.new(1, -20, 0, 52)
	lcd.Position = UDim2.fromOffset(10, 28)
	lcd.BackgroundColor3 = Color3.fromRGB(238, 246, 253)
	lcd.BorderSizePixel = 0
	lcd.Parent = body
	UIHelpers.addCorner(lcd, 3)
	UIHelpers.addStroke(lcd, Color3.fromRGB(142, 162, 184), 1)
	UIHelpers.addGradient(lcd, Color3.fromRGB(229, 239, 251), Color3.fromRGB(249, 253, 255), 90)

	local exprLbl = Instance.new("TextLabel")
	exprLbl.Size = UDim2.new(1, -12, 0, 16)
	exprLbl.Position = UDim2.fromOffset(6, 3)
	exprLbl.BackgroundTransparency = 1
	exprLbl.Text = ""
	exprLbl.TextXAlignment = Enum.TextXAlignment.Right
	exprLbl.TextColor3 = Color3.fromRGB(92, 110, 132)
	exprLbl.Font = Enum.Font.RobotoMono
	exprLbl.TextSize = 11
	exprLbl.TextTruncate = Enum.TextTruncate.AtEnd
	exprLbl.Parent = lcd

	local valLbl = Instance.new("TextLabel")
	valLbl.Size = UDim2.new(1, -12, 0, 30)
	valLbl.Position = UDim2.fromOffset(6, 19)
	valLbl.BackgroundTransparency = 1
	valLbl.Text = "0"
	valLbl.TextXAlignment = Enum.TextXAlignment.Right
	valLbl.TextColor3 = Color3.fromRGB(16, 24, 36)
	valLbl.Font = Enum.Font.RobotoMono
	valLbl.TextSize = 23
	valLbl.TextTruncate = Enum.TextTruncate.AtEnd
	valLbl.Parent = lcd

	local currentStr = "0"
	local accValue: number? = nil
	local pendingOp: string? = nil
	local resetOnNextDigit = false
	local memoryValue = 0
	local degMode = true

	local function formatNumber(n: number): string
		if n ~= n or math.abs(n) == math.huge then
			return "Деление на 0"
		end
		local rounded = tonumber(string.format("%.10g", n)) or n
		return tostring(rounded)
	end

	local function refreshDisplay()
		valLbl.Text = currentStr
		if accValue ~= nil and pendingOp ~= nil then
			exprLbl.Text = formatNumber(accValue) .. " " .. pendingOp
		elseif memoryValue ~= 0 then
			exprLbl.Text = "M = " .. formatNumber(memoryValue)
		else
			exprLbl.Text = scientificMode and (degMode and "Deg" or "Rad") or ""
		end
	end

	local function applyBinary(a: number, op: string, b: number): (number?, string?)
		if op == "+" then
			return a + b, nil
		elseif op == "-" then
			return a - b, nil
		elseif op == "*" then
			return a * b, nil
		elseif op == "/" then
			if b == 0 then
				return nil, "Деление на 0"
			end
			return a / b, nil
		elseif op == "^" then
			return a ^ b, nil
		elseif op == "Mod" then
			if b == 0 then
				return nil, "Деление на 0"
			end
			return a % b, nil
		end
		return b, nil
	end

	local function factorial(n: number): number
		local k = math.floor(math.clamp(n, 0, 170))
		local res = 1
		for i = 2, k do
			res *= i
		end
		return res
	end

	local function handleToken(token: string)
		if currentStr == "Деление на 0" or currentStr == "Неверный ввод" then
			if token ~= "C" and token ~= "CE" and not string.match(token, "^%d$") then
				return
			end
			currentStr = "0"
			accValue = nil
			pendingOp = nil
		end

		if string.match(token, "^%d$") then
			if resetOnNextDigit or currentStr == "0" then
				currentStr = token
				resetOnNextDigit = false
			elseif #currentStr < 15 then
				currentStr = currentStr .. token
			end
		elseif token == "," or token == "." then
			if resetOnNextDigit then
				currentStr = "0."
				resetOnNextDigit = false
			elseif not string.find(currentStr, "%.") then
				currentStr = currentStr .. "."
			end
		elseif token == "C" then
			currentStr = "0"
			accValue = nil
			pendingOp = nil
			resetOnNextDigit = false
		elseif token == "CE" then
			currentStr = "0"
			resetOnNextDigit = false
		elseif token == "<-" or token == "←" then
			if not resetOnNextDigit then
				if #currentStr <= 1 or (#currentStr == 2 and string.sub(currentStr, 1, 1) == "-") then
					currentStr = "0"
				else
					currentStr = string.sub(currentStr, 1, #currentStr - 1)
				end
			end
		elseif token == "±" then
			local v = tonumber(currentStr) or 0
			currentStr = formatNumber(-v)
		elseif token == "√" or token == "sqrt" then
			local v = tonumber(currentStr) or 0
			if v < 0 then
				currentStr = "Неверный ввод"
			else
				currentStr = formatNumber(math.sqrt(v))
			end
			resetOnNextDigit = true
		elseif token == "x²" then
			local v = tonumber(currentStr) or 0
			currentStr = formatNumber(v * v)
			resetOnNextDigit = true
		elseif token == "x³" then
			local v = tonumber(currentStr) or 0
			currentStr = formatNumber(v * v * v)
			resetOnNextDigit = true
		elseif token == "10^x" then
			local v = tonumber(currentStr) or 0
			currentStr = formatNumber(10 ^ v)
			resetOnNextDigit = true
		elseif token == "n!" then
			local v = tonumber(currentStr) or 0
			if v < 0 then
				currentStr = "Неверный ввод"
			else
				currentStr = formatNumber(factorial(v))
			end
			resetOnNextDigit = true
		elseif token == "sin" or token == "cos" or token == "tan" then
			local v = tonumber(currentStr) or 0
			local rad = degMode and math.rad(v) or v
			if token == "sin" then
				currentStr = formatNumber(math.sin(rad))
			elseif token == "cos" then
				currentStr = formatNumber(math.cos(rad))
			else
				currentStr = formatNumber(math.tan(rad))
			end
			resetOnNextDigit = true
		elseif token == "ln" then
			local v = tonumber(currentStr) or 0
			currentStr = (v <= 0) and "Неверный ввод" or formatNumber(math.log(v))
			resetOnNextDigit = true
		elseif token == "log" then
			local v = tonumber(currentStr) or 0
			currentStr = (v <= 0) and "Неверный ввод" or formatNumber(math.log10(v))
			resetOnNextDigit = true
		elseif token == "pi" then
			currentStr = formatNumber(math.pi)
			resetOnNextDigit = true
		elseif token == "Deg/Rad" then
			degMode = not degMode
		elseif token == "1/x" then
			local v = tonumber(currentStr) or 0
			if v == 0 then
				currentStr = "Деление на 0"
			else
				currentStr = formatNumber(1 / v)
			end
			resetOnNextDigit = true
		elseif token == "%" then
			local v = tonumber(currentStr) or 0
			if accValue ~= nil then
				currentStr = formatNumber((accValue * v) / 100)
			else
				currentStr = formatNumber(v / 100)
			end
			resetOnNextDigit = true
		elseif token == "MC" then
			memoryValue = 0
		elseif token == "MR" then
			currentStr = formatNumber(memoryValue)
			resetOnNextDigit = true
		elseif token == "MS" then
			memoryValue = tonumber(currentStr) or 0
			resetOnNextDigit = true
		elseif token == "M+" then
			memoryValue += (tonumber(currentStr) or 0)
			resetOnNextDigit = true
		elseif token == "M-" then
			memoryValue -= (tonumber(currentStr) or 0)
			resetOnNextDigit = true
		elseif token == "+" or token == "-" or token == "*" or token == "/" or token == "x^y" or token == "Mod" then
			local mappedOp = (token == "x^y") and "^" or token
			local v = tonumber(currentStr) or 0
			if accValue ~= nil and pendingOp ~= nil and not resetOnNextDigit then
				local res, err = applyBinary(accValue, pendingOp, v)
				if err then
					currentStr = err
					accValue = nil
					pendingOp = nil
					refreshDisplay()
					return
				end
				accValue = res
				currentStr = formatNumber(res :: number)
			else
				accValue = v
			end
			pendingOp = mappedOp
			resetOnNextDigit = true
		elseif token == "=" then
			local v = tonumber(currentStr) or 0
			if accValue ~= nil and pendingOp ~= nil then
				local res, err = applyBinary(accValue, pendingOp, v)
				accValue = nil
				pendingOp = nil
				if err then
					currentStr = err
				else
					currentStr = formatNumber(res :: number)
					fs:completeDailyQuest("dq_calc")
				end
				resetOnNextDigit = true
			end
		end

		refreshDisplay()
	end

	local keypadHolder = Instance.new("Frame")
	keypadHolder.Size = UDim2.new(1, -20, 1, -88)
	keypadHolder.Position = UDim2.fromOffset(10, 86)
	keypadHolder.BackgroundTransparency = 1
	keypadHolder.Parent = body

	local sciHolder = Instance.new("Frame")
	sciHolder.Size = UDim2.fromOffset(182, 198)
	sciHolder.Position = UDim2.fromOffset(0, 0)
	sciHolder.BackgroundTransparency = 1
	sciHolder.Visible = false
	sciHolder.Parent = keypadHolder

	local stdHolder = Instance.new("Frame")
	stdHolder.Size = UDim2.fromOffset(198, 198)
	stdHolder.Position = UDim2.fromOffset(0, 0)
	stdHolder.BackgroundTransparency = 1
	stdHolder.Parent = keypadHolder

	local cellW = 36
	local cellH = 28
	local gapX = 4
	local gapY = 4

	local function makeKey(parentFrame: Frame, label: string, token: string, col: number, row: number, spanX: number?, spanY: number?, isDigit: boolean?)
		local w = (spanX or 1) * cellW + ((spanX or 1) - 1) * gapX
		local h = (spanY or 1) * cellH + ((spanY or 1) - 1) * gapY
		local x = (col - 1) * (cellW + gapX)
		local y = (row - 1) * (cellH + gapY)

		local btn = UIHelpers.createAeroButton(parentFrame, label, UDim2.fromOffset(w, h), UDim2.fromOffset(x, y), function()
			handleToken(token)
		end)
		btn.Font = isDigit and Enum.Font.GothamSemibold or Enum.Font.SourceSansSemibold
		btn.TextSize = isDigit and 15 or 13
		btn.TextColor3 = Color3.fromRGB(30, 56, 92)
		return btn
	end

	-- Инженерный блок клавиш слева (#23)
	local sciKeys = {
		{ "Deg/Rad", "Deg/Rad", 1, 1 }, { "pi", "pi", 2, 1 }, { "n!", "n!", 3, 1 }, { "Mod", "Mod", 4, 1 },
		{ "sin", "sin", 1, 2 }, { "cos", "cos", 2, 2 }, { "tan", "tan", 3, 2 }, { "x²", "x²", 4, 2 },
		{ "ln", "ln", 1, 3 }, { "log", "log", 2, 3 }, { "10^x", "10^x", 3, 3 }, { "x³", "x³", 4, 3 },
		{ "x^y", "x^y", 1, 4, 2, 1 }, { "1/x", "1/x", 3, 4, 2, 1 },
	}
	for _, sk in ipairs(sciKeys) do
		makeKey(sciHolder, sk[1], sk[2], sk[3], sk[4], sk[5], sk[6], false)
	end

	-- Основной блок клавиш Windows 7
	makeKey(stdHolder, "MC", "MC", 1, 1)
	makeKey(stdHolder, "MR", "MR", 2, 1)
	makeKey(stdHolder, "MS", "MS", 3, 1)
	makeKey(stdHolder, "M+", "M+", 4, 1)
	makeKey(stdHolder, "M-", "M-", 5, 1)

	makeKey(stdHolder, "←", "←", 1, 2)
	makeKey(stdHolder, "CE", "CE", 2, 2)
	makeKey(stdHolder, "C", "C", 3, 2)
	makeKey(stdHolder, "±", "±", 4, 2)
	makeKey(stdHolder, "√", "√", 5, 2)

	makeKey(stdHolder, "7", "7", 1, 3, 1, 1, true)
	makeKey(stdHolder, "8", "8", 2, 3, 1, 1, true)
	makeKey(stdHolder, "9", "9", 3, 3, 1, 1, true)
	makeKey(stdHolder, "/", "/", 4, 3)
	makeKey(stdHolder, "%", "%", 5, 3)

	makeKey(stdHolder, "4", "4", 1, 4, 1, 1, true)
	makeKey(stdHolder, "5", "5", 2, 4, 1, 1, true)
	makeKey(stdHolder, "6", "6", 3, 4, 1, 1, true)
	makeKey(stdHolder, "*", "*", 4, 4)
	makeKey(stdHolder, "1/x", "1/x", 5, 4)

	makeKey(stdHolder, "1", "1", 1, 5, 1, 1, true)
	makeKey(stdHolder, "2", "2", 2, 5, 1, 1, true)
	makeKey(stdHolder, "3", "3", 3, 5, 1, 1, true)
	makeKey(stdHolder, "-", "-", 4, 5)
	makeKey(stdHolder, "=", "=", 5, 5, 1, 2, true)

	makeKey(stdHolder, "0", "0", 1, 6, 2, 1, true)
	makeKey(stdHolder, ",", ",", 3, 6, 1, 1, true)
	makeKey(stdHolder, "+", "+", 4, 6)

	viewModeBtn.Activated:Connect(function()
		SoundFX.playClick()
		scientificMode = not scientificMode
		viewModeBtn.Text = scientificMode and "Вид: Инженерный [v]" or "Вид: Обычный [v]"
		sciHolder.Visible = scientificMode
		stdHolder.Position = UDim2.fromOffset(scientificMode and 172 or 0, 0)
		local targetW = scientificMode and 406 or 236
		win.width = targetW
		win.frame.Size = UDim2.fromOffset(targetW, 330)
		refreshDisplay()
	end)

	win.calcHandleToken = handleToken
	win.calcGetDisplay = function()
		return valLbl.Text
	end

	return win
end

return CalculatorApp
