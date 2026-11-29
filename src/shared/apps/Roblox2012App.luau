--!nonstrict
-- Классический клиент ROBLOX 2012 внутри окна Windows 7 (Roblox-внутри-Roblox!)
-- Содержит настоящий 3D Classic Noob Obby внутри ViewportFrame с лавой, чекпоинтами и кубком победителя!

local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local UIHelpers = require(script.Parent.Parent.UIHelpers)
local SoundFX = require(script.Parent.Parent.SoundFX)

local Roblox2012App = {}

local function makeStudPart(parent: Instance, size: Vector3, pos: Vector3, col: Color3, mat: Enum.Material?): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.Size = size
	p.CFrame = CFrame.new(pos)
	p.Color = col
	p.Material = mat or Enum.Material.Plastic
	p.Parent = parent
	return p
end

function Roblox2012App.open(wm: any, fs: any, onScoreSync: (() -> ())?)
	local existing = wm:getWindowByApp("roblox_2012")
	if existing then
		wm:focusWindow(existing.id)
		return existing
	end

	local rsConn: RBXScriptConnection? = nil
	local keyDownConn: RBXScriptConnection? = nil
	local keyUpConn: RBXScriptConnection? = nil

	local win = wm:createWindow({
		id = "app_roblox_2012",
		appId = "roblox_2012",
		title = "ROBLOX — Classic Lava Obby (2012)",
		iconType = "roblox",
		processName = "RobloxPlayerBeta.exe",
		width = 620,
		height = 440,
		onClose = function()
			if rsConn then
				rsConn:Disconnect()
			end
			if keyDownConn then
				keyDownConn:Disconnect()
			end
			if keyUpConn then
				keyUpConn:Disconnect()
			end
		end,
	})

	local root = win.content
	root.BackgroundColor3 = Color3.fromRGB(24, 28, 36)

	-- Классическая тёмная верхняя полоска клиента ROBLOX 2012
	local topClientBar = Instance.new("Frame")
	topClientBar.Size = UDim2.new(1, 0, 0, 28)
	topClientBar.BackgroundColor3 = Color3.fromRGB(32, 34, 40)
	topClientBar.BorderSizePixel = 0
	topClientBar.ZIndex = 5
	topClientBar.Parent = root

	local rbxTitle = Instance.new("TextLabel")
	rbxTitle.Size = UDim2.new(1, -180, 1, 0)
	rbxTitle.Position = UDim2.fromOffset(10, 0)
	rbxTitle.BackgroundTransparency = 1
	rbxTitle.Text = "ROBLOX 2012  |  Этап Обби: 1 / 4  |  Игрок: " .. fs.username
	rbxTitle.TextXAlignment = Enum.TextXAlignment.Left
	rbxTitle.TextColor3 = Color3.fromRGB(245, 248, 255)
	rbxTitle.Font = Enum.Font.GothamBold
	rbxTitle.TextSize = 13
	rbxTitle.Parent = topClientBar

	-- 3D ViewportFrame мира Classic Obby
	local vp = Instance.new("ViewportFrame")
	vp.Size = UDim2.new(1, 0, 1, -70)
	vp.Position = UDim2.fromOffset(0, 28)
	vp.BackgroundColor3 = Color3.fromRGB(115, 188, 250)
	vp.BorderSizePixel = 0
	vp.Ambient = Color3.fromRGB(178, 192, 210)
	vp.LightColor = Color3.fromRGB(255, 252, 236)
	vp.LightDirection = Vector3.new(-1, -1.6, -0.8)
	vp.Parent = root

	local cam = Instance.new("Camera")
	cam.FieldOfView = 65
	cam.Parent = vp
	vp.CurrentCamera = cam

	local world = Instance.new("Model")
	world.Parent = vp

	-- Полоса препятствий Classic Obby (платформы, лава, чекпоинты, золотой финиш!)
	local platforms = {
		{ pos = Vector3.new(0, 0, 0), size = Vector3.new(10, 1.5, 10), col = Color3.fromRGB(112, 184, 76), stage = 1 },
		{ pos = Vector3.new(0, 0.5, -11), size = Vector3.new(5, 1.2, 5), col = Color3.fromRGB(64, 152, 234) },
		{ pos = Vector3.new(0, 1.2, -20), size = Vector3.new(5, 1.2, 5), col = Color3.fromRGB(244, 198, 52) },
		{ pos = Vector3.new(0, 1.5, -30), size = Vector3.new(9, 1.5, 9), col = Color3.fromRGB(72, 214, 118), stage = 2 },
		{ pos = Vector3.new(-3, 2.2, -41), size = Vector3.new(4.5, 1.2, 4.5), col = Color3.fromRGB(218, 92, 224) },
		{ pos = Vector3.new(3, 2.9, -50), size = Vector3.new(4.5, 1.2, 4.5), col = Color3.fromRGB(68, 198, 224) },
		{ pos = Vector3.new(0, 3.2, -61), size = Vector3.new(9, 1.5, 9), col = Color3.fromRGB(72, 214, 118), stage = 3 },
		{ pos = Vector3.new(0, 4.0, -73), size = Vector3.new(4.5, 1.2, 6), col = Color3.fromRGB(246, 146, 48) },
		{ pos = Vector3.new(0, 4.8, -86), size = Vector3.new(12, 1.6, 12), col = Color3.fromRGB(255, 214, 42), stage = 4 },
	}

	for _, pl in ipairs(platforms) do
		makeStudPart(world, pl.size, pl.pos, pl.col, pl.stage == 4 and Enum.Material.Neon or Enum.Material.SmoothPlastic)
	end

	-- Океан лавы внизу
	makeStudPart(world, Vector3.new(90, 1, 160), Vector3.new(0, -6.5, -45), Color3.fromRGB(238, 56, 28), Enum.Material.Neon)

	-- Классический 3D Нуб (Жёлтая голова и руки, Синий торс, Зелёные ноги!)
	local noob = Instance.new("Model")
	noob.Name = "ClassicNoob"
	noob.Parent = world
	local nLegs = makeStudPart(noob, Vector3.new(1.8, 1.8, 1.0), Vector3.new(0, 1.7, 0), Color3.fromRGB(118, 186, 62))
	local nTorso = makeStudPart(noob, Vector3.new(2.0, 1.9, 1.0), Vector3.new(0, 3.5, 0), Color3.fromRGB(18, 118, 214))
	local nArms = makeStudPart(noob, Vector3.new(3.6, 1.7, 0.9), Vector3.new(0, 3.5, 0), Color3.fromRGB(248, 214, 54))
	local nHead = makeStudPart(noob, Vector3.new(1.3, 1.3, 1.3), Vector3.new(0, 5.1, 0), Color3.fromRGB(248, 214, 54))

	local checkpoints = {
		[1] = Vector3.new(0, 1.5, 0),
		[2] = Vector3.new(0, 3.0, -30),
		[3] = Vector3.new(0, 4.8, -61),
		[4] = Vector3.new(0, 6.4, -86),
	}

	local stage = 1
	local pos = checkpoints[1]
	local vel = Vector3.zero
	local grounded = true
	local held = { fwd = false, back = false, left = false, right = false }

	local function respawnAtCheckpoint()
		pos = checkpoints[stage] + Vector3.new(0, 1.5, 0)
		vel = Vector3.zero
	end

	UIHelpers.createAeroButton(topClientBar, "🔄 Reset", UDim2.fromOffset(76, 22), UDim2.new(1, -86, 0, 3), function()
		SoundFX.playCrash()
		respawnAtCheckpoint()
	end).TextSize = 12

	-- Нижняя панель кнопок для управления мышью/тачем или клавиатурой
	local ctrlBar = Instance.new("Frame")
	ctrlBar.Size = UDim2.new(1, 0, 0, 42)
	ctrlBar.Position = UDim2.new(0, 0, 1, -42)
	ctrlBar.BackgroundColor3 = Color3.fromRGB(32, 36, 46)
	ctrlBar.BorderSizePixel = 0
	ctrlBar.Parent = root

	local function bindHoldButton(label: string, x: number, w: number, keyName: string)
		local b = UIHelpers.createAeroButton(ctrlBar, label, UDim2.fromOffset(w, 30), UDim2.fromOffset(x, 6))
		b.TextSize = 13
		b.InputBegan:Connect(function(inp)
			if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
				held[keyName] = true
			end
		end)
		b.InputEnded:Connect(function(inp)
			if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
				held[keyName] = false
			end
		end)
	end

	bindHoldButton("▲ Вперёд (W)", 10, 108, "fwd")
	bindHoldButton("◄ Влево (A)", 124, 96, "left")
	bindHoldButton("► Вправо (D)", 226, 98, "right")
	bindHoldButton("▼ Назад (S)", 330, 96, "back")

	local function jumpNoob()
		if grounded then
			vel = Vector3.new(vel.X, 24, vel.Z)
			grounded = false
			SoundFX.playJump()
		end
	end

	UIHelpers.createAeroButton(ctrlBar, "⏫ Прыжок (Space)", UDim2.fromOffset(168, 30), UDim2.fromOffset(434, 6), jumpNoob).TextSize = 13

	keyDownConn = UserInputService.InputBegan:Connect(function(inp, gp)
		if gp or wm.activeWindowId ~= win.id or win.minimized then
			return
		end
		local kc = inp.KeyCode
		if kc == Enum.KeyCode.W or kc == Enum.KeyCode.Up then
			held.fwd = true
		elseif kc == Enum.KeyCode.S or kc == Enum.KeyCode.Down then
			held.back = true
		elseif kc == Enum.KeyCode.A or kc == Enum.KeyCode.Left then
			held.left = true
		elseif kc == Enum.KeyCode.D or kc == Enum.KeyCode.Right then
			held.right = true
		elseif kc == Enum.KeyCode.Space then
			jumpNoob()
		end
	end)

	keyUpConn = UserInputService.InputEnded:Connect(function(inp)
		local kc = inp.KeyCode
		if kc == Enum.KeyCode.W or kc == Enum.KeyCode.Up then
			held.fwd = false
		elseif kc == Enum.KeyCode.S or kc == Enum.KeyCode.Down then
			held.back = false
		elseif kc == Enum.KeyCode.A or kc == Enum.KeyCode.Left then
			held.left = false
		elseif kc == Enum.KeyCode.D or kc == Enum.KeyCode.Right then
			held.right = false
		end
	end)

	local function stepObby(dt: number)
		if win.minimized then
			return
		end
		local stepDt = math.min(dt, 0.05)
		local moveX = (held.right and 1 or 0) - (held.left and 1 or 0)
		local moveZ = (held.back and 1 or 0) - (held.fwd and 1 or 0)

		vel = Vector3.new(moveX * 15, vel.Y - 54 * stepDt, moveZ * 15)
		pos += vel * stepDt
		grounded = false

		-- Проверка приземления на платформы Обби
		for _, pl in ipairs(platforms) do
			local half = pl.size * 0.5
			local topY = pl.pos.Y + half.Y
			if
				math.abs(pos.X - pl.pos.X) <= half.X + 0.65
				and math.abs(pos.Z - pl.pos.Z) <= half.Z + 0.65
				and pos.Y >= topY - 1.2
				and pos.Y <= topY + 0.55
				and vel.Y <= 0
			then
				pos = Vector3.new(pos.X, topY, pos.Z)
				vel = Vector3.new(vel.X, 0, vel.Z)
				grounded = true
				if pl.stage and pl.stage > stage then
					stage = pl.stage
					fs.robloxObbyStage = math.max(fs.robloxObbyStage, stage)
					SoundFX.playSuccess()
					if onScoreSync then
						pcall(onScoreSync)
					end
					if stage == 4 then
						rbxTitle.Text = "🏆 ПОБЕДА В CLASSIC OBBY! Этап: 4 / 4 (+25 Монет!)"
						fs.subloxyTotalCoins += 25
					else
						rbxTitle.Text = "ROBLOX 2012  |  Чекпоинт! Этап Обби: " .. tostring(stage) .. " / 4"
					end
				end
				break
			end
		end

		if pos.Y < -5.2 then
			SoundFX.playCrash()
			respawnAtCheckpoint()
		end

		nLegs.CFrame = CFrame.new(pos + Vector3.new(0, 0.9, 0))
		nTorso.CFrame = CFrame.new(pos + Vector3.new(0, 2.7, 0))
		nArms.CFrame = CFrame.new(pos + Vector3.new(0, 2.7, 0))
		nHead.CFrame = CFrame.new(pos + Vector3.new(0, 4.3, 0))
		cam.CFrame = CFrame.lookAt(pos + Vector3.new(0, 8.5, 13.5), pos + Vector3.new(0, 2.6, -4))
	end

	rsConn = RunService.RenderStepped:Connect(stepObby)
	win.stepRobloxObby = stepObby
	return win
end

return Roblox2012App
