--!nonstrict
-- Игра "Subloxy Serf" (пародия на Subway Surfers внутри окна Windows 7, скриншот unnamed.png!)
-- Полноценный 3D-раннер внутри ViewportFrame: 3 колеи рельсов, поезда, барьеры, цветные дома,
-- золотые 3D-монеты, прыжки, ховерборд, пауза, умножитель до x6 и сохранение рекорда!

local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local UIHelpers = require(script.Parent.Parent.UIHelpers)
local SoundFX = require(script.Parent.Parent.SoundFX)

local SubloxySerfApp = {}

local LANE_X = { -5.6, 0, 5.6 }

local function makePart(parent: Instance, size: Vector3, cf: CFrame, col: Color3, mat: Enum.Material?): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Size = size
	p.CFrame = cf
	p.Color = col
	if mat then
		p.Material = mat
	end
	p.Parent = parent
	return p
end

function SubloxySerfApp.open(wm: any, fs: any, onScoreSync: (() -> ())?)
	local existing = wm:getWindowByApp("subloxy_serf")
	if existing then
		wm:focusWindow(existing.id)
		return existing
	end

	local rsConn: RBXScriptConnection? = nil
	local keyConn: RBXScriptConnection? = nil

	local win = wm:createWindow({
		id = "app_subloxy_serf",
		appId = "subloxy_serf",
		title = "Subloxy Serf v1.4 — PC Edition",
		iconType = "subloxy",
		processName = "SubloxySerf.exe",
		width = 430,
		height = 510,
		onClose = function()
			if rsConn then
				rsConn:Disconnect()
				rsConn = nil
			end
			if keyConn then
				keyConn:Disconnect()
				keyConn = nil
			end
		end,
	})

	local root = win.content
	root.BackgroundColor3 = Color3.fromRGB(68, 166, 246)

	-- 3D ViewportFrame
	local vp = Instance.new("ViewportFrame")
	vp.Name = "SubloxyViewport3D"
	vp.Size = UDim2.new(1, 0, 1, -46)
	vp.Position = UDim2.fromOffset(0, 0)
	vp.BackgroundColor3 = Color3.fromRGB(78, 174, 250)
	vp.BorderSizePixel = 0
	vp.Ambient = Color3.fromRGB(185, 198, 218)
	vp.LightColor = Color3.fromRGB(255, 248, 230)
	vp.LightDirection = Vector3.new(-0.6, -1.2, -0.8)
	vp.Parent = root

	local cam = Instance.new("Camera")
	cam.FieldOfView = 62
	cam.CFrame = CFrame.lookAt(Vector3.new(0, 9.8, 14.5), Vector3.new(0, 3.2, -16))
	cam.Parent = vp
	vp.CurrentCamera = cam

	local world = Instance.new("Model")
	world.Name = "SubloxyWorld"
	world.Parent = vp

	-- Земля и 3 железнодорожные колеи
	makePart(world, Vector3.new(28, 1, 220), CFrame.new(0, -0.5, -80), Color3.fromRGB(118, 112, 108), Enum.Material.Slate)
	for _, lx in ipairs(LANE_X) do
		makePart(world, Vector3.new(0.28, 0.22, 220), CFrame.new(lx - 1.3, 0.12, -80), Color3.fromRGB(192, 200, 212), Enum.Material.Metal)
		makePart(world, Vector3.new(0.28, 0.22, 220), CFrame.new(lx + 1.3, 0.12, -80), Color3.fromRGB(192, 200, 212), Enum.Material.Metal)
	end

	-- Деревянные шпалы и цветные дома вдоль путей (как на скриншоте unnamed.png!)
	local sleepers = {}
	for i = 1, 18 do
		local z = 12 - (i - 1) * 9
		local row = {}
		for _, lx in ipairs(LANE_X) do
			table.insert(row, makePart(world, Vector3.new(3.4, 0.12, 0.7), CFrame.new(lx, 0.05, z), Color3.fromRGB(96, 66, 42), Enum.Material.Wood))
		end
		table.insert(sleepers, { z = z, parts = row })
	end

	local houseColors = {
		Color3.fromRGB(204, 48, 42),
		Color3.fromRGB(238, 182, 56),
		Color3.fromRGB(58, 92, 138),
		Color3.fromRGB(142, 86, 58),
		Color3.fromRGB(68, 148, 118),
	}
	local buildings = {}
	for i = 1, 10 do
		local z = 10 - (i - 1) * 18
		local cLeft = houseColors[((i - 1) % #houseColors) + 1]
		local cRight = houseColors[(i % #houseColors) + 1]
		local bL = makePart(world, Vector3.new(7, 18, 15), CFrame.new(-13.5, 9, z), cLeft, Enum.Material.SmoothPlastic)
		local bR = makePart(world, Vector3.new(7, 20, 15), CFrame.new(13.5, 10, z), cRight, Enum.Material.SmoothPlastic)
		table.insert(buildings, { z = z, left = bL, right = bR })
	end

	-- 3D Персонаж-серфер в красной шапке + ховерборд!
	local surferModel = Instance.new("Model")
	surferModel.Name = "Surfer"
	surferModel.Parent = world

	local hoverboardPart = makePart(surferModel, Vector3.new(2.5, 0.32, 4.4), CFrame.new(0, 0.35, 0), Color3.fromRGB(246, 92, 24), Enum.Material.Neon)
	local legsPart = makePart(surferModel, Vector3.new(1.5, 1.5, 1.0), CFrame.new(0, 1.1, 0), Color3.fromRGB(54, 98, 168))
	local torsoPart = makePart(surferModel, Vector3.new(1.7, 1.7, 1.0), CFrame.new(0, 2.6, 0), Color3.fromRGB(244, 244, 248))
	local headPart = makePart(surferModel, Vector3.new(1.35, 1.35, 1.35), CFrame.new(0, 4.0, 0), Color3.fromRGB(245, 204, 164))
	local beaniePart = makePart(surferModel, Vector3.new(1.5, 0.75, 1.5), CFrame.new(0, 4.55, 0.08), Color3.fromRGB(214, 34, 38))
	local armL = makePart(surferModel, Vector3.new(1.4, 0.5, 0.5), CFrame.new(-1.45, 2.8, 0), Color3.fromRGB(248, 202, 74))
	local armR = makePart(surferModel, Vector3.new(1.4, 0.5, 0.5), CFrame.new(1.45, 2.8, 0), Color3.fromRGB(248, 202, 74))

	local function positionSurfer(x: number, y: number, rollScale: number, boardOn: boolean)
		hoverboardPart.Transparency = boardOn and 0 or 1
		hoverboardPart.CFrame = CFrame.new(x, y + 0.25, 0)
		local hFactor = rollScale
		legsPart.CFrame = CFrame.new(x, y + 0.9 * hFactor, 0)
		torsoPart.CFrame = CFrame.new(x, y + 2.3 * hFactor, 0)
		headPart.CFrame = CFrame.new(x, y + 3.65 * hFactor, 0)
		beaniePart.CFrame = CFrame.new(x, y + 4.18 * hFactor, 0.08)
		armL.CFrame = CFrame.new(x - 1.4, y + 2.5 * hFactor, 0)
		armR.CFrame = CFrame.new(x + 1.4, y + 2.5 * hFactor, 0)
	end

	-- Верхний HUD точно в стиле скриншота unnamed.png!
	local pauseBtn = Instance.new("TextButton")
	pauseBtn.Size = UDim2.fromOffset(38, 38)
	pauseBtn.Position = UDim2.fromOffset(10, 10)
	pauseBtn.BackgroundColor3 = Color3.fromRGB(64, 152, 224)
	pauseBtn.BorderSizePixel = 0
	pauseBtn.Text = "II"
	pauseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	pauseBtn.Font = Enum.Font.GothamBlack
	pauseBtn.TextSize = 18
	pauseBtn.Parent = vp
	UIHelpers.addCorner(pauseBtn, 8)
	UIHelpers.addStroke(pauseBtn, Color3.fromRGB(255, 255, 255), 2)

	local scorePill = Instance.new("Frame")
	scorePill.Size = UDim2.fromOffset(186, 32)
	scorePill.Position = UDim2.new(1, -196, 0, 10)
	scorePill.BackgroundColor3 = Color3.fromRGB(16, 32, 56)
	scorePill.BackgroundTransparency = 0.15
	scorePill.BorderSizePixel = 0
	scorePill.Parent = vp
	UIHelpers.addCorner(scorePill, 8)

	local scoreLbl = Instance.new("TextLabel")
	scoreLbl.Name = "SubloxyScore"
	scoreLbl.Size = UDim2.new(1, -12, 1, 0)
	scoreLbl.Position = UDim2.fromOffset(6, 0)
	scoreLbl.BackgroundTransparency = 1
	scoreLbl.Text = "x1  000000"
	scoreLbl.TextXAlignment = Enum.TextXAlignment.Right
	scoreLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	scoreLbl.Font = Enum.Font.GothamBlack
	scoreLbl.TextSize = 17
	scoreLbl.Parent = scorePill

	local coinPill = Instance.new("Frame")
	coinPill.Size = UDim2.fromOffset(108, 28)
	coinPill.Position = UDim2.new(1, -118, 0, 46)
	coinPill.BackgroundColor3 = Color3.fromRGB(16, 32, 56)
	coinPill.BackgroundTransparency = 0.15
	coinPill.BorderSizePixel = 0
	coinPill.Parent = vp
	UIHelpers.addCorner(coinPill, 8)

	local coinLbl = Instance.new("TextLabel")
	coinLbl.Size = UDim2.new(1, -10, 1, 0)
	coinLbl.Position = UDim2.fromOffset(5, 0)
	coinLbl.BackgroundTransparency = 1
	coinLbl.Text = "0 МОНЕТ"
	coinLbl.TextXAlignment = Enum.TextXAlignment.Right
	coinLbl.TextColor3 = Color3.fromRGB(255, 224, 68)
	coinLbl.Font = Enum.Font.GothamBlack
	coinLbl.TextSize = 15
	coinLbl.Parent = coinPill

	local overlayMsg = Instance.new("Frame")
	overlayMsg.Size = UDim2.fromOffset(290, 155)
	overlayMsg.Position = UDim2.fromScale(0.5, 0.5)
	overlayMsg.AnchorPoint = Vector2.new(0.5, 0.5)
	overlayMsg.BackgroundColor3 = Color3.fromRGB(16, 30, 56)
	overlayMsg.BackgroundTransparency = 0.08
	overlayMsg.BorderSizePixel = 0
	overlayMsg.Visible = false
	overlayMsg.Parent = vp
	UIHelpers.addCorner(overlayMsg, 10)
	UIHelpers.addStroke(overlayMsg, Color3.fromRGB(255, 214, 58), 2)

	local overTitle = Instance.new("TextLabel")
	overTitle.Size = UDim2.new(1, -20, 0, 82)
	overTitle.Position = UDim2.fromOffset(10, 10)
	overTitle.BackgroundTransparency = 1
	overTitle.TextWrapped = true
	overTitle.Text = "ИГРА ОКОНЧЕНА!"
	overTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
	overTitle.Font = Enum.Font.GothamBold
	overTitle.TextSize = 16
	overTitle.Parent = overlayMsg

	-- Нижняя панель кнопок управления (и для ПК, и для мобильных устройств!)
	local ctrlBar = Instance.new("Frame")
	ctrlBar.Size = UDim2.new(1, 0, 0, 46)
	ctrlBar.Position = UDim2.new(0, 0, 1, -46)
	ctrlBar.BackgroundColor3 = Color3.fromRGB(24, 38, 66)
	ctrlBar.BorderSizePixel = 0
	ctrlBar.Parent = root

	-- Игровые переменные
	local laneIdx = 2
	local curX = 0
	local curY = 0
	local velY = 0
	local rollTimer = 0
	local boardTimer = 4.0 -- Стартовый бонус ховерборда!
	local score = 0
	local runCoins = 0
	local speed = 42
	local paused = false
	local gameOver = false
	local obstacles = {} -- { kind="train"|"barrier", lane=1..3, z=number, parts={...} }
	local coins3D = {} -- { lane=1..3, z=number, y=number, part=Part }
	local spawnClock = 0

	local function clearEntities()
		for _, ob in ipairs(obstacles) do
			for _, p in ipairs(ob.parts) do
				p:Destroy()
			end
		end
		obstacles = {}
		for _, c in ipairs(coins3D) do
			c.part:Destroy()
		end
		coins3D = {}
	end

	local function restartGame()
		clearEntities()
		laneIdx = 2
		curX = 0
		curY = 0
		velY = 0
		rollTimer = 0
		boardTimer = 5.0
		score = 0
		runCoins = 0
		speed = 42
		paused = false
		gameOver = false
		overlayMsg.Visible = false
	end

	UIHelpers.createAeroButton(overlayMsg, "Забег заново", UDim2.fromOffset(180, 36), UDim2.new(0.5, -90, 1, -48), function()
		restartGame()
	end).Font = Enum.Font.GothamBold

	local function moveLane(delta: number)
		if paused or gameOver then
			return
		end
		local nextLane = math.clamp(laneIdx + delta, 1, 3)
		if nextLane ~= laneIdx then
			laneIdx = nextLane
			SoundFX.playClick()
		end
	end

	local function doJump()
		if paused or gameOver then
			if gameOver then
				restartGame()
			end
			return
		end
		if curY <= 0.25 then
			velY = 26
			rollTimer = 0
			SoundFX.playJump()
		end
	end

	local function doRoll()
		if paused or gameOver then
			return
		end
		rollTimer = 0.65
		if curY > 0.2 then
			velY = -30
		end
		SoundFX.playClick()
	end

	local function activateHoverboard()
		if paused or gameOver then
			return
		end
		if boardTimer <= 0 then
			if fs.subloxyTotalCoins >= 5 then
				fs.subloxyTotalCoins -= 5
				boardTimer = 10.0
				SoundFX.playSuccess()
			else
				boardTimer = 6.0
				SoundFX.playJump()
			end
		end
	end

	pauseBtn.Activated:Connect(function()
		if gameOver then
			return
		end
		paused = not paused
		pauseBtn.Text = paused and ">" or "II"
	end)

	UIHelpers.createAeroButton(ctrlBar, "Влево (A)", UDim2.fromOffset(92, 32), UDim2.fromOffset(8, 7), function()
		moveLane(-1)
	end).TextSize = 13
	UIHelpers.createAeroButton(ctrlBar, "Прыжок (W)", UDim2.fromOffset(104, 32), UDim2.fromOffset(104, 7), doJump).TextSize = 13
	UIHelpers.createAeroButton(ctrlBar, "Доска (E)", UDim2.fromOffset(96, 32), UDim2.fromOffset(212, 7), activateHoverboard).TextSize = 13
	UIHelpers.createAeroButton(ctrlBar, "Вправо (D)", UDim2.fromOffset(96, 32), UDim2.fromOffset(312, 7), function()
		moveLane(1)
	end).TextSize = 13

	keyConn = UserInputService.InputBegan:Connect(function(inp, gp)
		if gp or wm.activeWindowId ~= win.id or win.minimized then
			return
		end
		local kc = inp.KeyCode
		if kc == Enum.KeyCode.A or kc == Enum.KeyCode.Left then
			moveLane(-1)
		elseif kc == Enum.KeyCode.D or kc == Enum.KeyCode.Right then
			moveLane(1)
		elseif kc == Enum.KeyCode.W or kc == Enum.KeyCode.Up or kc == Enum.KeyCode.Space then
			doJump()
		elseif kc == Enum.KeyCode.S or kc == Enum.KeyCode.Down then
			doRoll()
		elseif kc == Enum.KeyCode.E or kc == Enum.KeyCode.H then
			activateHoverboard()
		end
	end)

	local function spawnWave()
		local freeLane = math.random(1, 3)
		for lane = 1, 3 do
			local lx = LANE_X[lane]
			if lane ~= freeLane and math.random() < 0.72 then
				if math.random() < 0.62 then
					-- Поезд (сине-белый пассажирский или красный грузовой как на скриншоте!)
					local isPassenger = (math.random() < 0.65)
					local bodyCol = isPassenger and Color3.fromRGB(238, 244, 252) or Color3.fromRGB(168, 48, 42)
					local body = makePart(world, Vector3.new(3.9, 5.2, 16), CFrame.new(lx, 2.6, -135), bodyCol, Enum.Material.SmoothPlastic)
					local wind = makePart(world, Vector3.new(3.3, 2.1, 0.4), CFrame.new(lx, 3.3, -126.9), Color3.fromRGB(48, 168, 255), Enum.Material.Neon)
					table.insert(obstacles, { kind = "train", lane = lane, z = -135, halfLen = 8, height = 5.2, parts = { body, wind } })
				else
					-- Низкий барьер, через который можно перепрыгнуть!
					local bar = makePart(world, Vector3.new(3.8, 2.1, 1.0), CFrame.new(lx, 1.1, -135), Color3.fromRGB(232, 54, 48), Enum.Material.SmoothPlastic)
					local stripe = makePart(world, Vector3.new(3.9, 0.5, 1.05), CFrame.new(lx, 1.6, -135), Color3.fromRGB(255, 255, 255))
					table.insert(obstacles, { kind = "barrier", lane = lane, z = -135, halfLen = 0.8, height = 2.2, parts = { bar, stripe } })
				end
			else
				-- Дорожка из 4 золотых 3D-монет!
				for c = 0, 3 do
					local cz = -126 - c * 4.5
					local cp = makePart(world, Vector3.new(1.3, 1.3, 0.35), CFrame.new(lx, 1.8, cz), Color3.fromRGB(255, 208, 28), Enum.Material.Neon)
					table.insert(coins3D, { lane = lane, z = cz, y = 1.8, part = cp })
				end
			end
		end
	end

	local function stepSimulation(dt: number)
		if paused or gameOver or win.minimized then
			return
		end
		local stepDt = math.min(dt, 0.05)
		speed = math.min(82, 42 + score * 0.008)
		local mult = math.clamp(1 + math.floor(score / 450), 1, 6)
		score += stepDt * speed * 0.85 * mult

		if boardTimer > 0 then
			boardTimer = math.max(0, boardTimer - stepDt)
		end
		if rollTimer > 0 then
			rollTimer = math.max(0, rollTimer - stepDt)
		end

		-- Плавное смещение между полосами и прыжок
		local targetX = LANE_X[laneIdx]
		curX = curX + (targetX - curX) * math.min(1, stepDt * 16)
		if curY > 0 or velY ~= 0 then
			velY -= 68 * stepDt
			curY += velY * stepDt
			if curY <= 0 then
				curY = 0
				velY = 0
			end
		end
		positionSurfer(curX, curY, (rollTimer > 0) and 0.55 or 1.0, boardTimer > 0)

		-- Движение шпал и домов
		for _, sl in ipairs(sleepers) do
			sl.z += speed * stepDt
			if sl.z > 18 then
				sl.z -= 18 * 9
			end
			for idx, p in ipairs(sl.parts) do
				p.CFrame = CFrame.new(LANE_X[idx], 0.05, sl.z)
			end
		end
		for _, b in ipairs(buildings) do
			b.z += speed * stepDt
			if b.z > 24 then
				b.z -= 10 * 18
			end
			b.left.CFrame = CFrame.new(-13.5, 9, b.z)
			b.right.CFrame = CFrame.new(13.5, 10, b.z)
		end

		-- Спавн препятствий и монет
		spawnClock += stepDt
		if spawnClock >= math.max(0.72, 1.45 - speed * 0.007) then
			spawnClock = 0
			spawnWave()
		end

		-- Монеты
		local spinAngle = os.clock() * 4.5
		for i = #coins3D, 1, -1 do
			local c = coins3D[i]
			c.z += speed * stepDt
			c.part.CFrame = CFrame.new(LANE_X[c.lane], c.y, c.z) * CFrame.Angles(0, spinAngle, 0)
			if math.abs(c.z) < 2.2 and math.abs(curX - LANE_X[c.lane]) < 2.2 and math.abs(curY - 0.8) < 3.2 then
				runCoins += 1
				fs.subloxyTotalCoins += 1
				score += 15 * mult
				SoundFX.playCoin()
				c.part:Destroy()
				table.remove(coins3D, i)
			elseif c.z > 18 then
				c.part:Destroy()
				table.remove(coins3D, i)
			end
		end

		-- Препятствия и столкновения
		for i = #obstacles, 1, -1 do
			local ob = obstacles[i]
			ob.z += speed * stepDt
			local lx = LANE_X[ob.lane]
			if ob.kind == "train" then
				ob.parts[1].CFrame = CFrame.new(lx, 2.6, ob.z)
				ob.parts[2].CFrame = CFrame.new(lx, 3.3, ob.z + 8.1)
			else
				ob.parts[1].CFrame = CFrame.new(lx, 1.1, ob.z)
				ob.parts[2].CFrame = CFrame.new(lx, 1.6, ob.z)
			end

			if math.abs(curX - lx) < 2.1 and (ob.z + ob.halfLen > -1.0) and (ob.z - ob.halfLen < 1.0) then
				local cleared = (ob.kind == "barrier" and curY > 2.0) or (ob.kind == "train" and curY > 4.8)
				if not cleared then
					if boardTimer > 0 then
						-- Ховерборд спасает от удара и взрывает препятствие!
						boardTimer = 0
						SoundFX.playJump()
						for _, p in ipairs(ob.parts) do
							p:Destroy()
						end
						table.remove(obstacles, i)
						continue
					else
						gameOver = true
						SoundFX.playCrash()
						local finalScore = math.floor(score)
						if finalScore > fs.subloxyBestScore then
							fs.subloxyBestScore = finalScore
						end
						if finalScore >= 1000 then
							fs:unlockAchievement("subloxy_1000")
						end
						if onScoreSync then
							pcall(onScoreSync)
						end
						overTitle.Text = string.format(
							"СТОЛКНОВЕНИЕ!\nСчёт: %06d  |  Рекорд: %06d\nСобрано монет: %d",
							finalScore,
							fs.subloxyBestScore,
							runCoins
						)
						overlayMsg.Visible = true
						return
					end
				end
			end

			if ob.z > 24 then
				for _, p in ipairs(ob.parts) do
					p:Destroy()
				end
				table.remove(obstacles, i)
			end
		end

		scoreLbl.Text = string.format("x%d  %06d", mult, math.floor(score))
		coinLbl.Text = string.format("%d МОНЕТ", runCoins)
	end

	rsConn = RunService.RenderStepped:Connect(stepSimulation)
	win.stepSubloxy = stepSimulation
	win.subloxyMoveLane = moveLane
	win.subloxyJump = doJump
	return win
end

return SubloxySerfApp
