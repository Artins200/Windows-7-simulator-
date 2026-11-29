--!nonstrict
-- Серверный скрипт Windows 7 Simulator (ServerScriptService/Win7Server.server.luau)
-- Управляет таблицей лидеров (leaderstats), безопасным сохранением DataStore и живым 3D-монитором на столе!

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

-- Создаём RemoteEvent для обмена данными между клиентом и сервером
local syncEvent = ReplicatedStorage:FindFirstChild("Win7SyncEvent")
if not syncEvent then
	syncEvent = Instance.new("RemoteEvent")
	syncEvent.Name = "Win7SyncEvent"
	syncEvent.Parent = ReplicatedStorage
end

-- Безопасное подключение DataStore (работает и в локальном тесте Studio без API, и в опубликованном плейсе)
local store = nil
pcall(function()
	store = DataStoreService:GetDataStore("Win7SimulatorSave_v1")
end)

-- Находим текстовый индикатор на 3D-мониторе в комнате
local function updateRoomMonitorScreen(playerName: string, statusText: string, bestScore: number)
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
		sgui.PixelsPerStud = 48
		sgui.Parent = screenPart

		local bg = Instance.new("Frame")
		bg.Name = "Bg"
		bg.Size = UDim2.fromScale(1, 1)
		bg.BackgroundColor3 = Color3.fromRGB(16, 96, 184)
		bg.BorderSizePixel = 0
		bg.Parent = sgui

		local lbl = Instance.new("TextLabel")
		lbl.Name = "Status"
		lbl.Size = UDim2.new(1, -16, 1, -16)
		lbl.Position = UDim2.fromOffset(8, 8)
		lbl.BackgroundTransparency = 1
		lbl.TextWrapped = true
		lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
		lbl.Font = Enum.Font.GothamBold
		lbl.TextScaled = true
		lbl.Text = "Windows 7 Максимальная\nПодойдите к столу [E]"
		lbl.Parent = bg
	end

	local bg = sgui:FindFirstChild("Bg")
	local lbl = bg and bg:FindFirstChild("Status")
	if bg and bg:IsA("Frame") and lbl and lbl:IsA("TextLabel") then
		local isAlert = string.find(statusText, "Wana") ~= nil
		bg.BackgroundColor3 = isAlert and Color3.fromRGB(136, 16, 22) or Color3.fromRGB(18, 98, 188)
		lbl.Text = string.format("Windows 7 PC (%s)\n%s\nРекорд Subloxy: %d", playerName, statusText, bestScore)
	end
end

local sessionCache: { [number]: any } = {}

Players.PlayerAdded:Connect(function(player)
	-- Создаём leaderstats в правом верхнем списке игроков Roblox
	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	stats.Parent = player

	local bestSubloxy = Instance.new("IntValue")
	bestSubloxy.Name = "Subloxy Рекорд"
	bestSubloxy.Value = 0
	bestSubloxy.Parent = stats

	local coinsVal = Instance.new("IntValue")
	coinsVal.Name = "Монеты"
	coinsVal.Value = 25
	coinsVal.Parent = stats

	local obbyVal = Instance.new("IntValue")
	obbyVal.Name = "Этап Обби"
	obbyVal.Value = 1
	obbyVal.Parent = stats

	if store then
		pcall(function()
			local saved = store:GetAsync("u_" .. tostring(player.UserId))
			if type(saved) == "table" then
				sessionCache[player.UserId] = saved
				bestSubloxy.Value = tonumber(saved.subloxyBestScore) or 0
				coinsVal.Value = tonumber(saved.subloxyTotalCoins) or 25
				obbyVal.Value = tonumber(saved.robloxObbyStage) or 1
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
				local b = ls:FindFirstChild("Subloxy Рекорд")
				local c = ls:FindFirstChild("Монеты")
				local o = ls:FindFirstChild("Этап Обби")
				if b and b:IsA("IntValue") then
					b.Value = math.clamp(math.floor(tonumber(save.subloxyBestScore) or 0), 0, 9999999)
				end
				if c and c:IsA("IntValue") then
					c.Value = math.clamp(math.floor(tonumber(save.subloxyTotalCoins) or 0), 0, 9999999)
				end
				if o and o:IsA("IntValue") then
					o.Value = math.clamp(math.floor(tonumber(save.robloxObbyStage) or 1), 1, 10)
				end
			end
			updateRoomMonitorScreen(
				player.Name,
				tostring(payload.statusText or "Windows 7"),
				math.floor(tonumber(save.subloxyBestScore) or 0)
			)
		end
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

updateRoomMonitorScreen("Ожидание", "Готов к установке ОС", 0)
