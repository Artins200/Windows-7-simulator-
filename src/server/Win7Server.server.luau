--!nonstrict
-- Серверный контроллер Windows 7 Максимальная (SP1) Simulator
-- Управляет leaderstats техников, DataStore v2, мультиплеерной локальной сетью WORKGROUP (#94)
-- и трансляцией статуса рабочего стола на 3D-монитор в комнате (#96)

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local syncEvent = ReplicatedStorage:FindFirstChild("Win7SyncEvent")
if not syncEvent then
	syncEvent = Instance.new("RemoteEvent")
	syncEvent.Name = "Win7SyncEvent"
	syncEvent.Parent = ReplicatedStorage
end

local remotesFolder = ReplicatedStorage:FindFirstChild("Win7Remotes")
if not remotesFolder then
	remotesFolder = Instance.new("Folder")
	remotesFolder.Name = "Win7Remotes"
	remotesFolder.Parent = ReplicatedStorage
end

local lanShareEvent = remotesFolder:FindFirstChild("LanShareFile")
if not lanShareEvent then
	lanShareEvent = Instance.new("RemoteEvent")
	lanShareEvent.Name = "LanShareFile"
	lanShareEvent.Parent = remotesFolder
end

local streamStatusEvent = remotesFolder:FindFirstChild("StreamStatus")
if not streamStatusEvent then
	streamStatusEvent = Instance.new("RemoteEvent")
	streamStatusEvent.Name = "StreamStatus"
	streamStatusEvent.Parent = remotesFolder
end

local store = nil
pcall(function()
	store = DataStoreService:GetDataStore("Win7SimulatorSave_v2")
end)

local function updateRoomMonitorScreen(playerName: string, statusText: string, bestScore: number, repScore: number)
	local screenPart = Workspace:FindFirstChild("Win7MonitorScreen", true)
	if not screenPart or not screenPart:IsA("BasePart") then
		return
	end
	local sgui = screenPart:FindFirstChildOfClass("SurfaceGui")
	if not sgui then
		sgui = Instance.new("SurfaceGui")
		sgui.Name = "MonitorSurfaceGui"
		sgui.Face = Enum.NormalId.Front
		sgui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		sgui.PixelsPerStud = 54
		sgui.Parent = screenPart

		local bg = Instance.new("Frame")
		bg.Name = "Bg"
		bg.Size = UDim2.fromScale(1, 1)
		bg.BackgroundColor3 = Color3.fromRGB(16, 94, 184)
		bg.BorderSizePixel = 0
		bg.Parent = sgui

		local grad = Instance.new("UIGradient")
		grad.Rotation = 125
		grad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(10, 56, 134)),
			ColorSequenceKeypoint.new(0.55, Color3.fromRGB(24, 114, 204)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(64, 182, 240)),
		})
		grad.Parent = bg

		local lbl = Instance.new("TextLabel")
		lbl.Name = "Status"
		lbl.Size = UDim2.new(1, -20, 1, -20)
		lbl.Position = UDim2.fromOffset(10, 10)
		lbl.BackgroundTransparency = 1
		lbl.TextWrapped = true
		lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
		lbl.Font = Enum.Font.SourceSansBold
		lbl.TextScaled = true
		lbl.Text = "Windows 7 Максимальная (SP1)\nПодойдите к столу [E]"
		lbl.Parent = bg
	end

	local bg = sgui:FindFirstChild("Bg")
	local lbl = bg and bg:FindFirstChild("Status")
	if bg and bg:IsA("Frame") and lbl and lbl:IsA("TextLabel") then
		local isAlert = string.find(statusText, "Wana") ~= nil
		bg.BackgroundColor3 = isAlert and Color3.fromRGB(136, 16, 22) or Color3.fromRGB(16, 94, 184)
		lbl.Text = string.format(
			"Windows 7 Максимальная — %s\n%s\nРепутация: %d  |  Subloxy: %d",
			playerName,
			statusText,
			repScore,
			bestScore
		)
	end
end

local sessionCache: { [number]: any } = {}

Players.PlayerAdded:Connect(function(player)
	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	stats.Parent = player

	local levelVal = Instance.new("IntValue")
	levelVal.Name = "Уровень"
	levelVal.Value = 1
	levelVal.Parent = stats

	local repVal = Instance.new("IntValue")
	repVal.Name = "Репутация"
	repVal.Value = 50
	repVal.Parent = stats

	local moneyVal = Instance.new("IntValue")
	moneyVal.Name = "Рубли"
	moneyVal.Value = 250
	moneyVal.Parent = stats

	local bestSubloxy = Instance.new("IntValue")
	bestSubloxy.Name = "Subloxy Рекорд"
	bestSubloxy.Value = 0
	bestSubloxy.Parent = stats

	if store then
		pcall(function()
			local saved = store:GetAsync("u_" .. tostring(player.UserId))
			if type(saved) == "table" then
				sessionCache[player.UserId] = saved
				levelVal.Value = tonumber(saved.userLevel) or 1
				repVal.Value = tonumber(saved.reputation) or 50
				moneyVal.Value = tonumber(saved.money) or 250
				bestSubloxy.Value = tonumber(saved.subloxyBestScore) or 0
			end
		end)
	end
end)

syncEvent.OnServerEvent:Connect(function(player, action, payload)
	if action == "request_load" then
		local saved = sessionCache[player.UserId]
		if saved then
			syncEvent:FireClient(player, "load_data", saved)
		end
	elseif action == "sync_state" and type(payload) == "table" then
		local save = payload.save
		if type(save) == "table" then
			sessionCache[player.UserId] = save
			local ls = player:FindFirstChild("leaderstats")
			if ls then
				local lv = ls:FindFirstChild("Уровень")
				local rp = ls:FindFirstChild("Репутация")
				local mn = ls:FindFirstChild("Рубли")
				local sb = ls:FindFirstChild("Subloxy Рекорд")
				if lv and lv:IsA("IntValue") then
					lv.Value = math.clamp(math.floor(tonumber(save.userLevel) or 1), 1, 999)
				end
				if rp and rp:IsA("IntValue") then
					rp.Value = math.clamp(math.floor(tonumber(save.reputation) or 50), 0, 999999)
				end
				if mn and mn:IsA("IntValue") then
					mn.Value = math.clamp(math.floor(tonumber(save.money) or 0), 0, 9999999)
				end
				if sb and sb:IsA("IntValue") then
					sb.Value = math.clamp(math.floor(tonumber(save.subloxyBestScore) or 0), 0, 9999999)
				end
			end
			updateRoomMonitorScreen(
				player.Name,
				tostring(payload.statusText or "Windows 7 SP1"),
				math.floor(tonumber(save.subloxyBestScore) or 0),
				math.floor(tonumber(save.reputation) or 50)
			)
		end
	end
end)

-- Мультиплеерная передача файлов между игроками сервера по сети WORKGROUP (#94)
lanShareEvent.OnServerEvent:Connect(function(player, fileName, content)
	if type(fileName) ~= "string" or type(content) ~= "string" then
		return
	end
	local cleanName = string.sub(fileName, 1, 64)
	local cleanContent = string.sub(content, 1, 2000)
	lanShareEvent:FireAllClients(player.Name, cleanName, cleanContent)
end)

-- Режим стрима рабочего стола на 3D-монитор в комнате (#96)
streamStatusEvent.OnServerEvent:Connect(function(player, enabled, activeWinTitle)
	if enabled then
		updateRoomMonitorScreen(player.Name, "[СТРИМ] " .. tostring(activeWinTitle or "Рабочий стол"), 0, 100)
	end
end)

Players.PlayerRemoving:Connect(function(player)
	local data = sessionCache[player.UserId]
	sessionCache[player.UserId] = nil
	if store and type(data) == "table" then
		pcall(function()
			store:SetAsync("u_" .. tostring(player.UserId), data)
		end)
	end
end)

updateRoomMonitorScreen("Ожидание", "Готов к установке ОС", 0, 50)
