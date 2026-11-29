--!nonstrict
-- Встроенный плеер Adobe Flash Player 10.3 для сайта www.flashmir.ru внутри Internet Explorer!
-- Содержит 4 полноценные играбельные мини-флеш-игры:
-- 1) Flappy Blox SWF   2) Змейка 2010 SWF   3) Печенька Кликер SWF   4) Арканоид Неон SWF

local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local UIHelpers = require(script.Parent.Parent.UIHelpers)
local SoundFX = require(script.Parent.Parent.SoundFX)

local FlashGamesWidget = {}

function FlashGamesWidget.mount(parent: Frame, fs: any)
	local activeCleanup: (() -> ())? = nil

	local function stopCurrentGame()
		if activeCleanup then
			pcall(activeCleanup)
			activeCleanup = nil
		end
	end

	local container = Instance.new("Frame")
	container.Size = UDim2.new(1, 0, 0, 345)
	container.BackgroundColor3 = Color3.fromRGB(28, 24, 44)
	container.BorderSizePixel = 0
	container.Parent = parent
	UIHelpers.addCorner(container, 6)
	UIHelpers.addStroke(container, Color3.fromRGB(132, 78, 214), 1.5)

	-- Шапка Adobe Flash Player 10.3 + переключатель 4 игр
	local flashBar = Instance.new("Frame")
	flashBar.Size = UDim2.new(1, 0, 0, 38)
	flashBar.BackgroundColor3 = Color3.fromRGB(44, 34, 68)
	flashBar.BorderSizePixel = 0
	flashBar.Parent = container
	UIHelpers.addCorner(flashBar, 6)

	local flashBadge = Instance.new("TextLabel")
	flashBadge.Size = UDim2.fromOffset(128, 26)
	flashBadge.Position = UDim2.fromOffset(8, 6)
	flashBadge.BackgroundColor3 = Color3.fromRGB(186, 28, 36)
	flashBadge.BorderSizePixel = 0
	flashBadge.Text = " f  Flash Player 10"
	flashBadge.TextColor3 = Color3.fromRGB(255, 255, 255)
	flashBadge.Font = Enum.Font.GothamBold
	flashBadge.TextSize = 12
	flashBadge.Parent = flashBar
	UIHelpers.addCorner(flashBadge, 4)

	local stage = Instance.new("Frame")
	stage.Size = UDim2.new(1, -16, 1, -48)
	stage.Position = UDim2.fromOffset(8, 42)
	stage.BackgroundColor3 = Color3.fromRGB(16, 18, 28)
	stage.BorderSizePixel = 0
	stage.ClipsDescendants = true
	stage.Parent = container
	UIHelpers.addCorner(stage, 4)

	local function clearStage()
		stopCurrentGame()
		for _, ch in ipairs(stage:GetChildren()) do
			if not ch:IsA("UICorner") then
				ch:Destroy()
			end
		end
	end

	-- ИГРА 1: FLAPPY BLOX SWF
	local function startFlappy()
		clearStage()
		stage.BackgroundColor3 = Color3.fromRGB(98, 196, 238)

		local ground = Instance.new("Frame")
		ground.Size = UDim2.new(1, 0, 0, 26)
		ground.Position = UDim2.new(0, 0, 1, -26)
		ground.BackgroundColor3 = Color3.fromRGB(112, 192, 64)
		ground.BorderSizePixel = 0
		ground.Parent = stage

		local bird = Instance.new("Frame")
		bird.Size = UDim2.fromOffset(26, 22)
		bird.Position = UDim2.fromOffset(72, 120)
		bird.BackgroundColor3 = Color3.fromRGB(255, 214, 38)
		bird.BorderSizePixel = 0
		bird.ZIndex = 5
		bird.Parent = stage
		UIHelpers.addCorner(bird, 6)
		UIHelpers.addStroke(bird, Color3.fromRGB(92, 58, 12), 1.5)

		local scoreLbl = Instance.new("TextLabel")
		scoreLbl.Size = UDim2.new(1, -20, 0, 28)
		scoreLbl.Position = UDim2.fromOffset(10, 6)
		scoreLbl.BackgroundTransparency = 1
		scoreLbl.Text = "Счёт: 0  |  Нажимай на экран или ПРОБЕЛ, чтобы лететь!"
		scoreLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
		scoreLbl.TextStrokeTransparency = 0.35
		scoreLbl.Font = Enum.Font.GothamBold
		scoreLbl.TextSize = 14
		scoreLbl.ZIndex = 8
		scoreLbl.Parent = stage

		local clickBtn = Instance.new("TextButton")
		clickBtn.Size = UDim2.fromScale(1, 1)
		clickBtn.BackgroundTransparency = 1
		clickBtn.Text = ""
		clickBtn.ZIndex = 10
		clickBtn.Parent = stage

		local birdY = 115
		local velY = 0
		local score = 0
		local gameOver = false
		local pipes = {}
		local spawnTimer = 0

		local function resetFlappy()
			for _, p in ipairs(pipes) do
				p.top:Destroy()
				p.bot:Destroy()
			end
			pipes = {}
			birdY = 110
			velY = -170
			score = 0
			gameOver = false
			scoreLbl.Text = "Счёт: 0  |  Нажимай на экран или ПРОБЕЛ!"
		end

		local function flap()
			if gameOver then
				resetFlappy()
				return
			end
			velY = -215
			SoundFX.playJump()
		end

		clickBtn.Activated:Connect(flap)
		local keyConn = UserInputService.InputBegan:Connect(function(inp, gp)
			if not gp and inp.KeyCode == Enum.KeyCode.Space then
				flap()
			end
		end)

		local rsConn = RunService.RenderStepped:Connect(function(dt)
			if not stage.Parent then
				stopCurrentGame()
				return
			end
			if gameOver then
				return
			end
			local stepDt = math.min(dt, 0.05)
			local h = math.max(220, stage.AbsoluteSize.Y - 26)
			local w = math.max(360, stage.AbsoluteSize.X)

			velY += 540 * stepDt
			birdY += velY * stepDt
			bird.Position = UDim2.fromOffset(72, birdY)

			if birdY < 0 or birdY + 22 > h then
				gameOver = true
				SoundFX.playCrash()
				scoreLbl.Text = "Игра окончена! Счёт: " .. tostring(score) .. " (Нажми для рестарта)"
				return
			end

			spawnTimer += stepDt
			if spawnTimer >= 1.55 then
				spawnTimer = 0
				local gapY = math.random(44, math.max(60, h - 120))
				local gapH = 82
				local topP = Instance.new("Frame")
				topP.Size = UDim2.fromOffset(38, gapY)
				topP.Position = UDim2.fromOffset(w, 0)
				topP.BackgroundColor3 = Color3.fromRGB(48, 178, 56)
				topP.BorderSizePixel = 0
				topP.Parent = stage
				UIHelpers.addStroke(topP, Color3.fromRGB(24, 98, 28), 1.5)

				local botP = Instance.new("Frame")
				botP.Size = UDim2.fromOffset(38, math.max(10, h - (gapY + gapH)))
				botP.Position = UDim2.fromOffset(w, gapY + gapH)
				botP.BackgroundColor3 = Color3.fromRGB(48, 178, 56)
				botP.BorderSizePixel = 0
				botP.Parent = stage
				UIHelpers.addStroke(botP, Color3.fromRGB(24, 98, 28), 1.5)

				table.insert(pipes, { x = w, gapY = gapY, gapH = gapH, passed = false, top = topP, bot = botP })
			end

			for i = #pipes, 1, -1 do
				local p = pipes[i]
				p.x -= 145 * stepDt
				p.top.Position = UDim2.fromOffset(p.x, 0)
				p.bot.Position = UDim2.fromOffset(p.x, p.gapY + p.gapH)

				if not p.passed and p.x + 38 < 72 then
					p.passed = true
					score += 1
					fs.flashTotalScore += 1
					SoundFX.playCoin()
					scoreLbl.Text = "Счёт: " .. tostring(score) .. "  |  Отличный полёт!"
				end

				if p.x < 72 + 24 and p.x + 38 > 72 then
					if birdY < p.gapY or birdY + 22 > p.gapY + p.gapH then
						gameOver = true
						SoundFX.playCrash()
						scoreLbl.Text = "Врезался! Счёт: " .. tostring(score) .. " (Нажми для рестарта)"
					end
				end

				if p.x < -50 then
					p.top:Destroy()
					p.bot:Destroy()
					table.remove(pipes, i)
				end
			end
		end)

		activeCleanup = function()
			rsConn:Disconnect()
			keyConn:Disconnect()
		end
	end

	-- ИГРА 2: ЗМЕЙКА 2010 SWF
	local function startSnake()
		clearStage()
		stage.BackgroundColor3 = Color3.fromRGB(16, 26, 20)

		local cols, rows = 18, 11
		local cell = 20
		local board = Instance.new("Frame")
		board.Size = UDim2.fromOffset(cols * cell, rows * cell)
		board.Position = UDim2.fromOffset(14, 38)
		board.BackgroundColor3 = Color3.fromRGB(24, 38, 28)
		board.BorderSizePixel = 0
		board.Parent = stage
		UIHelpers.addStroke(board, Color3.fromRGB(68, 168, 86), 1.5)

		local info = Instance.new("TextLabel")
		info.Size = UDim2.new(1, -24, 0, 26)
		info.Position = UDim2.fromOffset(14, 6)
		info.BackgroundTransparency = 1
		info.Text = "Змейка Flash | Счёт: 0 | Управление: WASD / Стрелки или кнопки справа"
		info.TextXAlignment = Enum.TextXAlignment.Left
		info.TextColor3 = Color3.fromRGB(152, 255, 168)
		info.Font = Enum.Font.GothamBold
		info.TextSize = 13
		info.Parent = stage

		local snake = { { x = 8, y = 5 }, { x = 7, y = 5 }, { x = 6, y = 5 } }
		local dir = { x = 1, y = 0 }
		local nextDir = { x = 1, y = 0 }
		local food = { x = 13, y = 5 }
		local score = 0
		local alive = true

		-- Экранный D-Pad справа для удобства на телефоне и ПК
		local dpadSpecs = {
			{ t = "W", dx = 0, dy = -1, px = 426, py = 78 },
			{ t = "A", dx = -1, dy = 0, px = 390, py = 114 },
			{ t = "D", dx = 1, dy = 0, px = 462, py = 114 },
			{ t = "S", dx = 0, dy = 1, px = 426, py = 150 },
		}
		for _, d in ipairs(dpadSpecs) do
			UIHelpers.createAeroButton(stage, d.t, UDim2.fromOffset(34, 32), UDim2.fromOffset(d.px, d.py), function()
				if not (dir.x == -d.dx and dir.y == -d.dy) then
					nextDir = { x = d.dx, y = d.dy }
				end
			end)
		end

		local function spawnFood()
			food = { x = math.random(0, cols - 1), y = math.random(0, rows - 1) }
		end

		local function drawSnake()
			for _, ch in ipairs(board:GetChildren()) do
				if not ch:IsA("UIStroke") then
					ch:Destroy()
				end
			end
			local apple = Instance.new("Frame")
			apple.Size = UDim2.fromOffset(cell - 2, cell - 2)
			apple.Position = UDim2.fromOffset(food.x * cell + 1, food.y * cell + 1)
			apple.BackgroundColor3 = Color3.fromRGB(242, 54, 54)
			apple.BorderSizePixel = 0
			apple.Parent = board
			UIHelpers.addCorner(apple, 999)

			for idx, seg in ipairs(snake) do
				local sf = Instance.new("Frame")
				sf.Size = UDim2.fromOffset(cell - 2, cell - 2)
				sf.Position = UDim2.fromOffset(seg.x * cell + 1, seg.y * cell + 1)
				sf.BackgroundColor3 = (idx == 1) and Color3.fromRGB(118, 255, 112) or Color3.fromRGB(54, 198, 72)
				sf.BorderSizePixel = 0
				sf.Parent = board
				UIHelpers.addCorner(sf, 4)
			end
		end

		UIHelpers.createAeroButton(stage, "Заново", UDim2.fromOffset(96, 28), UDim2.fromOffset(396, 206), function()
			snake = { { x = 8, y = 5 }, { x = 7, y = 5 }, { x = 6, y = 5 } }
			dir = { x = 1, y = 0 }
			nextDir = { x = 1, y = 0 }
			score = 0
			alive = true
			spawnFood()
			info.Text = "Змейка Flash | Счёт: 0"
			drawSnake()
		end)

		local keyConn = UserInputService.InputBegan:Connect(function(inp, gp)
			if gp then
				return
			end
			local kc = inp.KeyCode
			if (kc == Enum.KeyCode.W or kc == Enum.KeyCode.Up) and dir.y ~= 1 then
				nextDir = { x = 0, y = -1 }
			elseif (kc == Enum.KeyCode.S or kc == Enum.KeyCode.Down) and dir.y ~= -1 then
				nextDir = { x = 0, y = 1 }
			elseif (kc == Enum.KeyCode.A or kc == Enum.KeyCode.Left) and dir.x ~= 1 then
				nextDir = { x = -1, y = 0 }
			elseif (kc == Enum.KeyCode.D or kc == Enum.KeyCode.Right) and dir.x ~= -1 then
				nextDir = { x = 1, y = 0 }
			end
		end)

		local running = true
		drawSnake()
		task.spawn(function()
			while running and stage.Parent do
				task.wait(0.16)
				if not running or not alive then
					continue
				end
				dir = nextDir
				local head = { x = (snake[1].x + dir.x) % cols, y = (snake[1].y + dir.y) % rows }
				for _, s in ipairs(snake) do
					if s.x == head.x and s.y == head.y then
						alive = false
						SoundFX.playCrash()
						info.Text = "Змейка укусила хвост! Счёт: " .. tostring(score) .. " (Нажми «Заново»)"
						break
					end
				end
				if alive then
					table.insert(snake, 1, head)
					if head.x == food.x and head.y == food.y then
						score += 10
						fs.flashTotalScore += 2
						SoundFX.playCoin()
						info.Text = "Змейка Flash | Счёт: " .. tostring(score)
						spawnFood()
					else
						table.remove(snake)
					end
					drawSnake()
				end
			end
		end)

		activeCleanup = function()
			running = false
			keyConn:Disconnect()
		end
	end

	-- ИГРА 3: ПЕЧЕНЬКА КЛИКЕР 2011 SWF
	local function startCookieClicker()
		clearStage()
		stage.BackgroundColor3 = Color3.fromRGB(38, 26, 18)

		local cookies = 0
		local cps = 0

		local countLbl = Instance.new("TextLabel")
		countLbl.Size = UDim2.fromOffset(230, 56)
		countLbl.Position = UDim2.fromOffset(18, 12)
		countLbl.BackgroundTransparency = 1
		countLbl.Text = "0 печенек\nАвто-доход: 0 / сек"
		countLbl.TextXAlignment = Enum.TextXAlignment.Left
		countLbl.TextColor3 = Color3.fromRGB(255, 228, 168)
		countLbl.Font = Enum.Font.GothamBold
		countLbl.TextSize = 16
		countLbl.Parent = stage

		local cookieBtn = Instance.new("TextButton")
		cookieBtn.Size = UDim2.fromOffset(152, 152)
		cookieBtn.Position = UDim2.fromOffset(48, 86)
		cookieBtn.BackgroundColor3 = Color3.fromRGB(214, 146, 68)
		cookieBtn.BorderSizePixel = 0
		cookieBtn.Text = "КЛИК"
		cookieBtn.TextColor3 = Color3.fromRGB(92, 48, 12)
		cookieBtn.TextSize = 24
		cookieBtn.Font = Enum.Font.GothamBlack
		cookieBtn.Parent = stage
		UIHelpers.addCorner(cookieBtn, 999)
		UIHelpers.addStroke(cookieBtn, Color3.fromRGB(255, 214, 134), 3)

		for _, chPos in ipairs({ { 36, 40 }, { 92, 34 }, { 56, 98 }, { 104, 88 } }) do
			local chip = Instance.new("Frame")
			chip.Size = UDim2.fromOffset(14, 14)
			chip.Position = UDim2.fromOffset(chPos[1], chPos[2])
			chip.BackgroundColor3 = Color3.fromRGB(96, 52, 22)
			chip.BorderSizePixel = 0
			chip.Parent = cookieBtn
			UIHelpers.addCorner(chip, 999)
		end

		local function updateText()
			countLbl.Text = string.format("%d печенек\nАвто-выпечка: +%d / сек", math.floor(cookies), cps)
		end

		cookieBtn.Activated:Connect(function()
			cookies += 1
			fs.flashTotalScore += 1
			SoundFX.playClick()
			cookieBtn.Size = UDim2.fromOffset(160, 160)
			task.delay(0.06, function()
				if cookieBtn.Parent then
					cookieBtn.Size = UDim2.fromOffset(152, 152)
				end
			end)
			updateText()
		end)

		local shopItems = {
			{ name = "Бабуля (+2/сек)", cost = 15, add = 2 },
			{ name = "Пекарня (+10/сек)", cost = 60, add = 10 },
			{ name = "Фабрика (+45/сек)", cost = 220, add = 45 },
		}
		for idx, item in ipairs(shopItems) do
			local btn = UIHelpers.createAeroButton(
				stage,
				item.name .. " — " .. tostring(item.cost) .. " шт.",
				UDim2.fromOffset(275, 42),
				UDim2.fromOffset(248, 48 + (idx - 1) * 56)
			)
			btn.TextSize = 14
			btn.Activated:Connect(function()
				if cookies >= item.cost then
					cookies -= item.cost
					cps += item.add
					item.cost = math.floor(item.cost * 1.45)
					btn.Text = item.name .. " — " .. tostring(item.cost) .. " шт."
					SoundFX.playCoin()
					updateText()
				else
					SoundFX.playError()
				end
			end)
		end

		local running = true
		task.spawn(function()
			while running and stage.Parent do
				task.wait(0.5)
				if cps > 0 then
					cookies += cps * 0.5
					updateText()
				end
			end
		end)

		activeCleanup = function()
			running = false
		end
	end

	-- ИГРА 4: АРКАНОИД НЕОН SWF
	local function startBreakout()
		clearStage()
		stage.BackgroundColor3 = Color3.fromRGB(14, 16, 32)

		local hud = Instance.new("TextLabel")
		hud.Size = UDim2.new(1, -20, 0, 24)
		hud.Position = UDim2.fromOffset(10, 4)
		hud.BackgroundTransparency = 1
		hud.Text = "Арканоид Неон | Счёт: 0 | Двигай мышь по полю, чтобы отбивать мяч!"
		hud.TextXAlignment = Enum.TextXAlignment.Left
		hud.TextColor3 = Color3.fromRGB(168, 224, 255)
		hud.Font = Enum.Font.GothamBold
		hud.TextSize = 13
		hud.Parent = stage

		local paddleX = 180
		local paddle = Instance.new("Frame")
		paddle.Size = UDim2.fromOffset(88, 12)
		paddle.Position = UDim2.fromOffset(paddleX, 260)
		paddle.BackgroundColor3 = Color3.fromRGB(68, 214, 255)
		paddle.BorderSizePixel = 0
		paddle.Parent = stage
		UIHelpers.addCorner(paddle, 6)

		local ballPos = Vector2.new(210, 220)
		local ballVel = Vector2.new(165, -185)
		local ball = Instance.new("Frame")
		ball.Size = UDim2.fromOffset(12, 12)
		ball.Position = UDim2.fromOffset(ballPos.X, ballPos.Y)
		ball.BackgroundColor3 = Color3.fromRGB(255, 244, 92)
		ball.BorderSizePixel = 0
		ball.Parent = stage
		UIHelpers.addCorner(ball, 999)

		local bricks = {}
		local rowColors = {
			Color3.fromRGB(242, 72, 98),
			Color3.fromRGB(252, 162, 54),
			Color3.fromRGB(72, 224, 124),
			Color3.fromRGB(84, 168, 255),
		}
		local function buildBricks()
			for _, b in ipairs(bricks) do
				if b.f.Parent then
					b.f:Destroy()
				end
			end
			bricks = {}
			for r = 1, 4 do
				for c = 1, 8 do
					local bx = 18 + (c - 1) * 62
					local by = 34 + (r - 1) * 22
					local bf = Instance.new("Frame")
					bf.Size = UDim2.fromOffset(56, 16)
					bf.Position = UDim2.fromOffset(bx, by)
					bf.BackgroundColor3 = rowColors[r]
					bf.BorderSizePixel = 0
					bf.Parent = stage
					UIHelpers.addCorner(bf, 3)
					table.insert(bricks, { x = bx, y = by, w = 56, h = 16, f = bf })
				end
			end
		end
		buildBricks()

		local score = 0
		local moveConn = UserInputService.InputChanged:Connect(function(inp)
			if
				inp.UserInputType == Enum.UserInputType.MouseMovement
				or inp.UserInputType == Enum.UserInputType.Touch
			then
				local relX = inp.Position.X - stage.AbsolutePosition.X - 44
				paddleX = math.clamp(relX, 6, math.max(80, stage.AbsoluteSize.X - 94))
			end
		end)

		local rsConn = RunService.RenderStepped:Connect(function(dt)
			if not stage.Parent then
				stopCurrentGame()
				return
			end
			local stepDt = math.min(dt, 0.04)
			local sw = math.max(420, stage.AbsoluteSize.X)
			local sh = math.max(260, stage.AbsoluteSize.Y)
			local py = sh - 26
			paddle.Position = UDim2.fromOffset(paddleX, py)

			ballPos += ballVel * stepDt
			if ballPos.X <= 4 then
				ballPos = Vector2.new(4, ballPos.Y)
				ballVel = Vector2.new(math.abs(ballVel.X), ballVel.Y)
			elseif ballPos.X >= sw - 16 then
				ballPos = Vector2.new(sw - 16, ballPos.Y)
				ballVel = Vector2.new(-math.abs(ballVel.X), ballVel.Y)
			end
			if ballPos.Y <= 28 then
				ballPos = Vector2.new(ballPos.X, 28)
				ballVel = Vector2.new(ballVel.X, math.abs(ballVel.Y))
			end

			if ballPos.Y + 12 >= py and ballPos.Y <= py + 14 and ballPos.X + 12 >= paddleX and ballPos.X <= paddleX + 88 then
				local hitOffset = ((ballPos.X + 6) - (paddleX + 44)) / 44
				ballVel = Vector2.new(hitOffset * 210, -math.abs(ballVel.Y))
				SoundFX.playClick()
			end

			for i = #bricks, 1, -1 do
				local b = bricks[i]
				if ballPos.X + 12 >= b.x and ballPos.X <= b.x + b.w and ballPos.Y + 12 >= b.y and ballPos.Y <= b.y + b.h then
					b.f:Destroy()
					table.remove(bricks, i)
					ballVel = Vector2.new(ballVel.X, -ballVel.Y)
					score += 25
					fs.flashTotalScore += 2
					SoundFX.playCoin()
					hud.Text = "Арканоид Неон | Счёт: " .. tostring(score)
					if #bricks == 0 then
						buildBricks()
					end
					break
				end
			end

			if ballPos.Y > sh then
				ballPos = Vector2.new(paddleX + 38, py - 24)
				ballVel = Vector2.new(150, -185)
			end
			ball.Position = UDim2.fromOffset(ballPos.X, ballPos.Y)
		end)

		activeCleanup = function()
			moveConn:Disconnect()
			rsConn:Disconnect()
		end
	end

	-- Кнопки переключения 4 флеш-игр в верхней панели плеера
	local tabs = {
		{ title = "Flappy Blox", fn = startFlappy, x = 144, w = 104 },
		{ title = "Змейка", fn = startSnake, x = 252, w = 88 },
		{ title = "Печенька", fn = startCookieClicker, x = 344, w = 98 },
		{ title = "Арканоид", fn = startBreakout, x = 446, w = 98 },
	}
	for _, t in ipairs(tabs) do
		local b = UIHelpers.createAeroButton(flashBar, t.title, UDim2.fromOffset(t.w, 26), UDim2.fromOffset(t.x, 6), t.fn)
		b.TextSize = 13
	end

	startFlappy()
	return stopCurrentGame
end

return FlashGamesWidget
