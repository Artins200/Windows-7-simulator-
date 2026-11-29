--!nonstrict
-- Многоголосая звуковая подсистема Windows 7 (полифонический синтез аккордов и системных звуков)
-- Поддерживает звуковые схемы Windows 7, громкость микшера, щелчки мыши, шум HDD, UAC, ICQ, Skype и радио

local SoundService = game:GetService("SoundService")

local SoundFX = {}
SoundFX.Muted = false
SoundFX.Volume = 0.85
SoundFX.SchemePitch = 1.0
SoundFX.EnableHardwareSounds = true

local soundFolder: Folder? = nil
local activeRadioToken = 0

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

local function playTone(soundId: string, volume: number, speed: number)
	if SoundFX.Muted or SoundFX.Volume <= 0.01 then
		return
	end
	local folder = getFolder()
	if not folder then
		return
	end
	pcall(function()
		local s = Instance.new("Sound")
		s.SoundId = soundId
		s.Volume = math.clamp(volume * SoundFX.Volume, 0, 1)
		s.PlaybackSpeed = math.clamp(speed * SoundFX.SchemePitch, 0.3, 3.0)
		s.Parent = folder
		s:Play()
		task.delay(2.8, function()
			if s and s.Parent then
				s:Destroy()
			end
		end)
	end)
end

function SoundFX.configure(fs: any)
	if not fs then
		return
	end
	SoundFX.EnableHardwareSounds = fs.hddSoundsEnabled ~= false
	SoundFX.applyScheme(fs.soundScheme or "WindowsDefault")
	if fs.onChanged then
		fs:onChanged(function(reason)
			if reason == "sound" or reason == "theme" then
				SoundFX.EnableHardwareSounds = fs.hddSoundsEnabled ~= false
				SoundFX.applyScheme(fs.soundScheme or "WindowsDefault")
			end
		end)
	end
end

function SoundFX.playTone(freqHz: number, _duration: number?, vol: number?)
	local speed = math.clamp((tonumber(freqHz) or 440) / 440, 0.35, 2.8)
	playTone("rbxasset://sounds/electronicpingshort.wav", vol or 0.14, speed)
end

function SoundFX.applyScheme(schemeId: string)
	if schemeId == "NoSounds" then
		SoundFX.Muted = true
	else
		SoundFX.Muted = false
		if schemeId == "Sonata" then
			SoundFX.SchemePitch = 0.91
		elseif schemeId == "Festival" then
			SoundFX.SchemePitch = 1.14
		elseif schemeId == "Nostalgia2009" then
			SoundFX.SchemePitch = 0.98
		else
			SoundFX.SchemePitch = 1.0
		end
	end
end

-- Щелчок мыши и навигации Проводника / IE (Windows Navigation Start.wav)
function SoundFX.playClick()
	playTone("rbxasset://sounds/clickfast.wav", 0.24, 1.18)
end

function SoundFX.playNavigate()
	playTone("rbxasset://sounds/clickfast.wav", 0.28, 0.95)
	task.delay(0.03, function()
		playTone("rbxasset://sounds/clickfast.wav", 0.16, 1.32)
	end)
end

-- Тихое потрескивание головки жёсткого диска HDD при файловых операциях
function SoundFX.playHDDSeek()
	if not SoundFX.EnableHardwareSounds then
		return
	end
	playTone("rbxasset://sounds/clickfast.wav", 0.09, 0.62)
	task.delay(0.05, function()
		playTone("rbxasset://sounds/clickfast.wav", 0.07, 0.74)
	end)
end

-- Звук прилипания окна Aero Snap
function SoundFX.playAeroSnap()
	playTone("rbxasset://sounds/button.wav", 0.18, 1.55)
end

-- Звук очистки корзины (Windows Recycle.wav)
function SoundFX.playRecycle()
	playTone("rbxasset://sounds/splat.wav", 0.20, 1.48)
	task.delay(0.07, function()
		playTone("rbxasset://sounds/clickfast.wav", 0.18, 0.82)
	end)
end

-- Фирменный четырёхголосый аккорд входа в Windows 7 (Windows Logon.wav: B4 - F#5 - E5 - B5)
function SoundFX.playStartupChord()
	if SoundFX.Muted then
		return
	end
	local notes = {
		{ delay = 0.00, speed = 0.94, vol = 0.30 },
		{ delay = 0.17, speed = 1.41, vol = 0.32 },
		{ delay = 0.34, speed = 1.25, vol = 0.34 },
		{ delay = 0.52, speed = 1.88, vol = 0.38 },
		{ delay = 0.52, speed = 0.94, vol = 0.20 },
	}
	for _, n in ipairs(notes) do
		task.delay(n.delay, function()
			playTone("rbxasset://sounds/electronicpingshort.wav", n.vol, n.speed)
		end)
	end
end

function SoundFX.playLogon()
	SoundFX.playStartupChord()
end

-- Завершение работы / выход из системы (Windows Logoff.wav)
function SoundFX.playShutdown()
	if SoundFX.Muted then
		return
	end
	local notes = {
		{ delay = 0.00, speed = 1.68, vol = 0.28 },
		{ delay = 0.18, speed = 1.26, vol = 0.28 },
		{ delay = 0.38, speed = 0.84, vol = 0.34 },
	}
	for _, n in ipairs(notes) do
		task.delay(n.delay, function()
			playTone("rbxasset://sounds/electronicpingshort.wav", n.vol, n.speed)
		end)
	end
end

-- Звук затемнения экрана Контроля учётных записей (Windows User Account Control.wav)
function SoundFX.playUAC()
	playTone("rbxasset://sounds/electronicpingshort.wav", 0.36, 1.48)
	task.delay(0.07, function()
		playTone("rbxasset://sounds/electronicpingshort.wav", 0.34, 1.11)
		playTone("rbxasset://sounds/bass.mp3", 0.22, 1.20)
	end)
end

-- Критическая ошибка (Windows Critical Stop.wav)
function SoundFX.playError()
	playTone("rbxasset://sounds/bass.mp3", 0.44, 0.92)
	playTone("rbxasset://sounds/electronicpingshort.wav", 0.28, 0.62)
end

-- Предупреждение / Восклицание (Windows Exclamation.wav)
function SoundFX.playWarning()
	playTone("rbxasset://sounds/electronicpingshort.wav", 0.30, 1.18)
	task.delay(0.09, function()
		playTone("rbxasset://sounds/electronicpingshort.wav", 0.26, 0.98)
	end)
end

-- Всплывающее уведомление в трее (Windows Balloon.wav)
function SoundFX.playNotify()
	playTone("rbxasset://sounds/electronicpingshort.wav", 0.22, 1.62)
end

-- Звук затвора ножниц / скриншота
function SoundFX.playShutter()
	playTone("rbxasset://sounds/clickfast.wav", 0.32, 1.45)
	task.delay(0.05, function()
		playTone("rbxasset://sounds/clickfast.wav", 0.26, 0.95)
	end)
end

-- Классическое сообщение ICQ ("О-оу!")
function SoundFX.playICQ()
	playTone("rbxasset://sounds/electronicpingshort.wav", 0.30, 1.56)
	task.delay(0.14, function()
		playTone("rbxasset://sounds/electronicpingshort.wav", 0.32, 1.24)
	end)
end

-- Вызов Skype
function SoundFX.playSkypeRing()
	if SoundFX.Muted then
		return
	end
	local seq = { 1.12, 1.34, 1.50, 1.12 }
	for i, sp in ipairs(seq) do
		task.delay((i - 1) * 0.16, function()
			playTone("rbxasset://sounds/electronicpingshort.wav", 0.28, sp)
		end)
	end
end

function SoundFX.playAlarm()
	if SoundFX.Muted then
		return
	end
	for i = 0, 2 do
		task.delay(i * 0.22, function()
			playTone("rbxasset://sounds/electronicpingshort.wav", 0.40, 0.58)
			playTone("rbxasset://sounds/bass.mp3", 0.38, 0.80)
		end)
	end
end

function SoundFX.playWannaCryAlert()
	SoundFX.playAlarm()
end

function SoundFX.playSuccess()
	playTone("rbxasset://sounds/victory.wav", 0.34, 1.06)
end

function SoundFX.playCoin()
	playTone("rbxasset://sounds/electronicpingshort.wav", 0.26, 1.95)
end

function SoundFX.playPinballBumper()
	playTone("rbxasset://sounds/electronicpingshort.wav", 0.24, 2.15)
end

function SoundFX.playJump()
	playTone("rbxasset://sounds/button.wav", 0.25, 1.35)
end

function SoundFX.playCrash()
	playTone("rbxasset://sounds/splat.wav", 0.38, 0.88)
end

-- Процедурное онлайн-радио для Windows Media Player 12
function SoundFX.startRadioStation(stationId: string)
	activeRadioToken += 1
	local myToken = activeRadioToken
	local patterns = {
		aero = { 1.00, 1.25, 1.50, 1.88, 1.50, 1.25 },
		synth = { 0.84, 1.12, 1.34, 1.68, 1.34, 1.12 },
		chip = { 1.50, 1.88, 2.24, 1.88, 1.68, 1.34 },
		rock = { 0.72, 0.72, 0.96, 1.08, 0.96, 0.84 },
	}
	local notes = patterns[stationId] or patterns.aero
	task.spawn(function()
		local step = 1
		while activeRadioToken == myToken do
			playTone("rbxasset://sounds/electronicpingshort.wav", 0.14, notes[step])
			step = (step % #notes) + 1
			task.wait(0.42)
		end
	end)
end

function SoundFX.stopRadio()
	activeRadioToken += 1
end

return SoundFX
