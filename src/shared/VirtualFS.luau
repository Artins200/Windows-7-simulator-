--!nonstrict
-- Виртуальная файловая система и состояние ОС Windows 7 Simulator

local Config = require(script.Parent.Config)

export type DesktopShortcut = {
	id: string,
	title: string,
	appId: string,
	iconType: string,
	arg: any?,
	encryptedSuffix: boolean?,
}

local VirtualFS = {}
VirtualFS.__index = VirtualFS

function VirtualFS.new(defaultUsername: string?)
	local self = setmetatable({}, VirtualFS)

	self.osInstalled = false
	self.language = "Русский (Россия)"
	self.username = (defaultUsername and #defaultUsername > 0) and defaultUsername or "User"
	self.computerName = string.upper(string.sub(self.username, 1, 8)) .. "-PC"
	self.avatarId = "flower"
	self.themeId = "AeroBlue"

	-- Пользовательские обои, нарисованные в Paint (список штрихов)
	self.customWallpaperStrokes = nil
	self.customWallpaperBg = nil

	-- Состояние игрового симулятора WannaCry (100% внутриигровой!)
	self.isEncryptedByWannaCry = false
	self.wannaCryStartTime = 0

	-- Игровая статистика игрока
	self.subloxyBestScore = 0
	self.subloxyTotalCoins = 25
	self.robloxObbyStage = 1
	self.flashTotalScore = 0
	self.fakeRobuxAttempted = 0
	self.achievements = {}

	-- Установленные сторонние программы
	self.installedApps = {
		subloxy_serf = false,
		roblox_2012 = false,
		kasperblox = false,
	}

	-- Скачанные установщики в папке Загрузки
	self.downloads = {}

	-- Текстовые документы (Блокнот)
	self.documents = {
		{
			name = "readme_2012.txt",
			content = "Всем привет!! С вами xX_SuperGamer2012_Xx!\n\nСегодня я расскажу что делать на новом ПК с Windows 7:\n1. Зайдите в Internet Explorer\n2. Скачайте игру Subloxy Serf с сайта www.subloxyserf.com\n3. Установите классический ROBLOX с сайта www.roblox.com\n4. Поиграйте во флеш-игры на www.flashmir.ru!\n5. НИ В КОЕМ СЛУЧАЕ не качайте взлом робуксов с подозрительных сайтов (говорят там сидит Wana Decrypt0r 2.0!!)\n\nПодписывайтесь и ставьте пальцы вверх!! =)",
			modified = "29.11.2012 16:40",
		},
		{
			name = "секретный_код.txt",
			content = "Подсказка системного администратора:\nЕсли вдруг вы поймали учебный шифровальщик WannaCry:\n- Нажмите кнопку [Decrypt] и активируйте Killswitch-домен\n- Или откройте cmd.exe и введите: sfc /scannow\n- Или снимите процесс wannacry_sim.exe в Диспетчере задач!",
			modified = "12.05.2017 09:15",
		},
	}

	-- Сохранённые рисунки из Paint
	self.pictures = {}

	-- Корзина
	self.recycleBin = {
		{
			name = "старый_реферат.doc",
			originalPath = "C:\\Users\\Documents",
			sizeText = "124 КБ",
		},
	}

	-- Разделы жёсткого диска
	self.partitions = {}
	for _, p in ipairs(Config.DefaultPartitions) do
		table.insert(self.partitions, {
			id = p.id,
			letter = p.letter,
			label = p.label,
			driveTitle = p.driveTitle,
			totalGB = p.totalGB,
			freeGB = p.freeGB,
			partType = p.partType,
		})
	end
	self.installedDrive = "C:"

	-- Ярлыки на рабочем столе
	self.desktopShortcuts = {}
	self:_initDefaultDesktop()

	self._listeners = {}

	return self
end

function VirtualFS:_initDefaultDesktop()
	self.desktopShortcuts = {
		{ id = "sc_computer", title = "Компьютер", appId = "explorer", iconType = "computer", arg = "root" },
		{ id = "sc_recycle", title = "Корзина", appId = "explorer", iconType = "recycle", arg = "recycle" },
		{ id = "sc_ie", title = "Internet Explorer", appId = "ie", iconType = "ie", arg = "http://www.bing.com" },
		{ id = "sc_paint", title = "Paint", appId = "paint", iconType = "paint" },
		{ id = "sc_calc", title = "Калькулятор", appId = "calculator", iconType = "calculator" },
		{ id = "sc_notepad", title = "Блокнот", appId = "notepad", iconType = "notepad", arg = "readme_2012.txt" },
		{ id = "sc_cmd", title = "Командная строка", appId = "cmd", iconType = "cmd" },
	}
end

function VirtualFS:onChanged(callback: (string) -> ())
	table.insert(self._listeners, callback)
	return function()
		for i, fn in ipairs(self._listeners) do
			if fn == callback then
				table.remove(self._listeners, i)
				break
			end
		end
	end
end

function VirtualFS:emitChanged(reason: string)
	for _, fn in ipairs(table.clone(self._listeners)) do
		pcall(fn, reason)
	end
end

function VirtualFS:getTheme()
	return Config.Themes[self.themeId] or Config.Themes.AeroBlue
end

function VirtualFS:setTheme(themeId: string)
	if Config.Themes[themeId] then
		self.themeId = themeId
		self.customWallpaperStrokes = nil
		self:emitChanged("theme")
	end
end

function VirtualFS:setCustomPaintWallpaper(bgColor: Color3, strokes: { any })
	self.customWallpaperBg = bgColor
	self.customWallpaperStrokes = table.clone(strokes)
	self:emitChanged("wallpaper")
end

function VirtualFS:clearCustomWallpaper()
	self.customWallpaperStrokes = nil
	self.customWallpaperBg = nil
	self:emitChanged("wallpaper")
end

function VirtualFS:addDownload(installerKey: string)
	local spec = Config.Installers[installerKey]
	if not spec then
		return nil
	end
	for _, existing in ipairs(self.downloads) do
		if existing.installerId == spec.installerId then
			return existing
		end
	end
	local entry = {
		installerId = spec.installerId,
		fileName = spec.fileName,
		title = spec.title,
		sizeText = spec.sizeText,
		iconType = spec.iconType,
		downloadedAt = os.date("%H:%M:%S"),
	}
	table.insert(self.downloads, 1, entry)
	self:emitChanged("downloads")
	return entry
end

function VirtualFS:addDesktopShortcut(shortcut: DesktopShortcut)
	for _, s in ipairs(self.desktopShortcuts) do
		if s.id == shortcut.id then
			return
		end
	end
	table.insert(self.desktopShortcuts, shortcut)
	self:emitChanged("desktop")
end

function VirtualFS:installApp(installerKey: string)
	local spec = Config.Installers[installerKey]
	if not spec then
		return false
	end
	if spec.isMalware then
		return true
	end
	self.installedApps[spec.appId] = true
	-- Немного уменьшаем свободное место на диске C: для реализма
	for _, p in ipairs(self.partitions) do
		if p.letter == self.installedDrive then
			p.freeGB = math.max(1.0, math.floor((p.freeGB - 0.1) * 10) / 10)
		end
	end
	self:addDesktopShortcut({
		id = "sc_" .. spec.appId,
		title = spec.title,
		appId = spec.appId,
		iconType = spec.iconType,
	})
	self:emitChanged("installed:" .. spec.appId)
	return true
end

function VirtualFS:saveDocument(name: string, content: string)
	local cleanName = name
	if not string.find(string.lower(cleanName), "%.txt$") then
		cleanName = cleanName .. ".txt"
	end
	for _, doc in ipairs(self.documents) do
		if string.lower(doc.name) == string.lower(cleanName) then
			doc.content = content
			doc.modified = os.date("%d.%m.%Y %H:%M")
			self:emitChanged("documents")
			return doc
		end
	end
	local newDoc = {
		name = cleanName,
		content = content,
		modified = os.date("%d.%m.%Y %H:%M"),
	}
	table.insert(self.documents, newDoc)
	self:addDesktopShortcut({
		id = "sc_doc_" .. cleanName,
		title = cleanName,
		appId = "notepad",
		iconType = "notepad",
		arg = cleanName,
	})
	self:emitChanged("documents")
	return newDoc
end

function VirtualFS:getDocument(name: string)
	for _, doc in ipairs(self.documents) do
		if string.lower(doc.name) == string.lower(name) then
			return doc
		end
	end
	return nil
end

function VirtualFS:triggerWannaCry()
	if self.isEncryptedByWannaCry then
		return
	end
	self.isEncryptedByWannaCry = true
	self.wannaCryStartTime = os.clock()
	self.fakeRobuxAttempted += 1
	for _, s in ipairs(self.desktopShortcuts) do
		if s.appId ~= "explorer" then
			s.encryptedSuffix = true
		end
	end
	self:emitChanged("wannacry_infected")
end

function VirtualFS:cureWannaCry()
	if not self.isEncryptedByWannaCry then
		return
	end
	self.isEncryptedByWannaCry = false
	for _, s in ipairs(self.desktopShortcuts) do
		s.encryptedSuffix = false
	end
	self.achievements["wannacry_survivor"] = true
	self:emitChanged("wannacry_cured")
end

function VirtualFS:resetForCleanReinstall(driveLetter: string?)
	self.installedDrive = driveLetter or "C:"
	self.isEncryptedByWannaCry = false
	self.customWallpaperStrokes = nil
	self.customWallpaperBg = nil
	self.installedApps = {
		subloxy_serf = false,
		roblox_2012 = false,
		kasperblox = false,
	}
	self.downloads = {}
	self:_initDefaultDesktop()
	self:emitChanged("reinstall")
end

function VirtualFS:formatPartition(partId: string)
	for _, p in ipairs(self.partitions) do
		if p.id == partId then
			p.freeGB = math.floor((p.totalGB - 0.1) * 10) / 10
		end
	end
	self:emitChanged("partitions")
end

function VirtualFS:emptyRecycleBin()
	self.recycleBin = {}
	self:emitChanged("recycle")
end

function VirtualFS:exportSaveData()
	return {
		osInstalled = self.osInstalled,
		username = self.username,
		computerName = self.computerName,
		avatarId = self.avatarId,
		themeId = self.themeId,
		subloxyBestScore = self.subloxyBestScore,
		subloxyTotalCoins = self.subloxyTotalCoins,
		robloxObbyStage = self.robloxObbyStage,
		flashTotalScore = self.flashTotalScore,
		installedApps = self.installedApps,
	}
end

function VirtualFS:applySaveData(data: any)
	if type(data) ~= "table" then
		return
	end
	if type(data.subloxyBestScore) == "number" then
		self.subloxyBestScore = math.max(self.subloxyBestScore, data.subloxyBestScore)
	end
	if type(data.subloxyTotalCoins) == "number" then
		self.subloxyTotalCoins = math.max(self.subloxyTotalCoins, data.subloxyTotalCoins)
	end
	if type(data.robloxObbyStage) == "number" then
		self.robloxObbyStage = math.max(self.robloxObbyStage, data.robloxObbyStage)
	end
	if type(data.flashTotalScore) == "number" then
		self.flashTotalScore = math.max(self.flashTotalScore, data.flashTotalScore)
	end
	if type(data.themeId) == "string" and Config.Themes[data.themeId] then
		self.themeId = data.themeId
	end
	if type(data.avatarId) == "string" then
		self.avatarId = data.avatarId
	end
	if type(data.installedApps) == "table" then
		if data.installedApps.subloxy_serf then
			self:installApp("SubloxySerf")
		end
		if data.installedApps.roblox_2012 then
			self:installApp("Roblox2012")
		end
		if data.installedApps.kasperblox then
			self:installApp("KasperBlox")
		end
	end
	self:emitChanged("save_loaded")
end

return VirtualFS
