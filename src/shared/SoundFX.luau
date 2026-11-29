--!nonstrict
-- Звуковая подсистема Windows 7 на базе встроенных локальных звуков клиента Roblox (rbxasset://sounds/...)
-- Полностью защищена от ошибок загрузки ассетов и поддерживает отключение звука

local SoundService = game:GetService("SoundService")

local SoundFX = {}
SoundFX.Muted = false

local soundFolder: Folder? = nil

local function getFolder(): Folder?
	if soundFolder and soundFolder.Parent then
		return soundFolder
	end
	local ok, folder = pcall(function()
		local existing = SoundService:FindFirstChild("Win7Sounds")
		if existing and existing:IsA("Folder") then
			return existing
		end
		local f = Instance.new("Folder")
		f.Name = "Win7Sounds"
		f.Parent = SoundService
		return f
	end)
	if ok then
		soundFolder = folder
		return folder
	end
	return nil
end

local function playOneShot(soundId: string, volume: number, speed: number)
	if SoundFX.Muted then
		return
	end
	local folder = getFolder()
	if not folder then
		return
	end
	pcall(function()
		local s = Instance.new("Sound")
		s.SoundId = soundId
		s.Volume = volume
		s.PlaybackSpeed = speed
		s.Parent = folder
		s:Play()
		task.delay(2.5, function()
			if s and s.Parent then
				s:Destroy()
			end
		end)
	end)
end

function SoundFX.playClick()
	playOneShot("rbxasset://sounds/clickfast.wav", 0.25, 1.15)
end

function SoundFX.playNavigate()
	playOneShot("rbxasset://sounds/clickfast.wav", 0.32, 0.92)
end

function SoundFX.playStartupChord()
	if SoundFX.Muted then
		return
	end
	-- Тёплый четырёхнотный аккорд запуска в стиле Windows 7
	local notes = {
		{ delay = 0.00, speed = 0.88, vol = 0.30 },
		{ delay = 0.16, speed = 1.10, vol = 0.32 },
		{ delay = 0.32, speed = 1.32, vol = 0.34 },
		{ delay = 0.50, speed = 1.76, vol = 0.40 },
	}
	for _, n in ipairs(notes) do
		task.delay(n.delay, function()
			playOneShot("rbxasset://sounds/electronicpingshort.wav", n.vol, n.speed)
		end)
	end
end

function SoundFX.playShutdown()
	if SoundFX.Muted then
		return
	end
	local notes = {
		{ delay = 0.00, speed = 1.45, vol = 0.28 },
		{ delay = 0.18, speed = 1.12, vol = 0.28 },
		{ delay = 0.36, speed = 0.85, vol = 0.32 },
	}
	for _, n in ipairs(notes) do
		task.delay(n.delay, function()
			playOneShot("rbxasset://sounds/electronicpingshort.wav", n.vol, n.speed)
		end)
	end
end

function SoundFX.playError()
	playOneShot("rbxasset://sounds/bass.mp3", 0.45, 0.95)
	task.delay(0.06, function()
		playOneShot("rbxasset://sounds/electronicpingshort.wav", 0.28, 0.65)
	end)
end

function SoundFX.playAlarm()
	if SoundFX.Muted then
		return
	end
	for i = 0, 2 do
		task.delay(i * 0.22, function()
			playOneShot("rbxasset://sounds/electronicpingshort.wav", 0.42, 0.58)
			playOneShot("rbxasset://sounds/bass.mp3", 0.40, 0.80)
		end)
	end
end

function SoundFX.playSuccess()
	playOneShot("rbxasset://sounds/victory.wav", 0.35, 1.08)
end

function SoundFX.playCoin()
	playOneShot("rbxasset://sounds/electronicpingshort.wav", 0.28, 1.95)
end

function SoundFX.playJump()
	playOneShot("rbxasset://sounds/button.wav", 0.26, 1.35)
end

function SoundFX.playCrash()
	playOneShot("rbxasset://sounds/splat.wav", 0.40, 0.88)
end

return SoundFX
