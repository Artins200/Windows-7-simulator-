--!nonstrict
-- Полноценная виртуальная файловая система, реестр, учётные записи, точки восстановления и экономика Windows 7

local Config = require(script.Parent.Config)
local SoundFX = require(script.Parent.SoundFX)

export type DesktopShortcut = {
	id: string,
	title: string,
	appId: string,
	iconType: string,
	arg: any?,
	encryptedSuffix: boolean?,
	gridCol: number?,
	gridRow: number?,
}

local VirtualFS = {}
VirtualFS.__index = VirtualFS

function VirtualFS.new(defaultUsername: string?)
	local self = setmetatable({}, VirtualFS)

	self.osInstalled = false
	self.installedDrive = "C:"
	self.username = defaultUsername or "Администратор"
	self.computerName = "WIN7-HOME-PC"
	self.avatarId = "flower"
	self.themeId = "AeroBlue"

	-- Настройки Aero Glass, экрана, панели задач и специальных возможностей
	self.aeroGlassEnabled = true
	self.aeroTransparency = 0.16
	self.taskbarSmallIcons = false
	self.taskbarAutoHide = false
	self.taskbarLocked = true
	self.dpiScale = 1.0
	self.retroLowResBlur = false
	self.language = "RU"
	self.timezoneLabel = "(UTC+07:00) Новосибирск"
	self.clockOffsetMinutes = 0
	self.narratorEnabled = false
	self.uacLevel = 2 -- 0..3 (2 = По умолчанию Windows 7)

	-- Звук, питание и экранные заставки
	self.soundSchemeId = "DefaultWin7"
	self.screensaverId = "Bubbles"
	self.screensaverTimeoutSec = 180
	self.screensaverText = "Windows 7 Максимальная"
	self.powerPlan = "Сбалансированная"

	-- Гаджеты рабочего стола и Записки (Sticky Notes)
	self.gadgetsVisible = true
	self.activeGadgets = {
		clock = true,
		weather = true,
		cpu = true,
		calendar = false,
	}
	self.stickyNotes = {
		{
			id = "note_1",
			text = "Список дел:\n1. Проверить почту и форум\n2. Установить драйвер звука\n3. Скачать игры в IE",
			color = "yellow",
			posX = 520,
			posY = 44,
			visible = false,
		},
	}

	-- Несколько пользователей и вход с паролем (#8, #93)
	self.users = {}
	for i, u in ipairs(Config.DefaultUsers) do
		local copy = table.clone(u)
		if i == 1 and defaultUsername and #defaultUsername > 0 then
			copy.name = defaultUsername
		end
		table.insert(self.users, copy)
	end
	self.currentUserId = "admin"

	-- Разделы жёсткого диска
	self.partitions = {}
	for _, p in ipairs(Config.DefaultPartitions) do
		table.insert(self.partitions, table.clone(p))
	end
	self.diskFragmentationPct = 18

	-- Драйверы оборудования (#26, #56)
	self.drivers = {
		gpu_aero = { name = "Стандартный VGA / Aero WDDM 1.1 Адаптер", installed = true, version = "8.17.12.6099" },
		audio_realtek = { name = "Realtek High Definition Audio", installed = false, version = "Не установлен (Код 28)" },
		net_ethernet = { name = "Intel(R) PRO/1000 MT Сетевое подключение", installed = true, version = "11.7.32.0" },
		chipset_acpi = { name = "Контроллер Intel P55 Express Chipset LPC", installed = true, version = "9.1.1.1020" },
	}

	-- Очередь Центра обновления Windows (#12)
	self.pendingUpdates = {
		{ id = "KB976932", title = "Пакет обновления 1 для Windows 7 (KB976932)", sizeMB = 88.4, important = true },
		{ id = "KB2533552", title = "Обновление безопасности для Windows 7 (KB2533552)", sizeMB = 9.2, important = true },
		{ id = "KB971033", title = "Обновление компонентов проверки подлинности Windows", sizeMB = 3.4, important = false },
	}
	self.installedUpdates = { "KB958488" }
	self.updateRebootRequired = false

	-- Аппаратный мониторинг, сборка ПК и перегрев (#52, #53, #67, #68)
	self.cpuTempC = 41
	self.fanRpm = 1180
	self.powerWatts = 95
	self.dustCleaned = false
	self.pcBuiltParts = {
		cpu = true,
		paste = true,
		cooler = true,
		ram = true,
		gpu = true,
		hdd = true,
	}
	self.pcWiredConnectors = {
		atx24 = true,
		cpu8 = true,
		pcie6 = true,
		sata = true,
	}

	-- Закреплённые на панели задач и недавние программы в меню «Пуск» (#2, #3)
	self.pinnedApps = { "ie", "explorer", "control", "classic_games", "social_net" }
	self.recentApps = { "ie", "explorer", "calculator", "paint", "notepad", "control", "classic_games", "cmd" }

	self.desktopShortcuts = {} :: { DesktopShortcut }
	self.downloads = {}
	self.documents = {
		{
			name = "Прочти_Меня.txt",
			encoding = "UTF-8",
			content = "Добро пожаловать в Microsoft Windows 7 Максимальная (Service Pack 1)!\r\n\r\nСоветы по работе с системой:\r\n- Перетащите любое окно к левому, правому или верхнему краю экрана для прилипания Aero Snap.\r\n- Нажмите Tab (или кнопку Flip 3D на панели задач), чтобы листать окна в объёмном каскаде Aero Flip 3D.\r\n- В Панели управления доступны Центр обновления, Диспетчер устройств, Дефрагментация, Восстановление, Темы и Звуки.\r\n- В Internet Explorer работают поисковик, форум Win7Club, VidTube 2010, соцсеть ВСети, флеш-игры и загрузка программ.\r\n- Для заработка и повышения уровня откройте Мастерскую ПК и выполняйте заказы клиентов!",
			modified = "20.11.2010 14:20",
		},
		{
			name = "Ключи_и_заметки.txt",
			encoding = "Windows-1251 (ANSI)",
			content = "Локальная сеть рабочей группы: WORKGROUP\r\nКоманды консоли cmd.exe: help, ver, dir, tree, ipconfig, ping, sfc /scannow, chkdsk, tasklist, matrix, coffee.",
			modified = "21.11.2010 19:05",
		},
	}

	-- Галерея скриншотов «Ножниц», сохранений Paint и ностальгический фотоальбом 2010 (#21, #24, #89, #90)
	self.pictures = {
		{
			name = "Хризантема_Образец.png",
			format = "PNG",
			created = "14.07.2009 12:00",
			caption = "Образец изображений Windows 7 — Хризантема",
			presetColor = Color3.fromRGB(196, 62, 88),
		},
		{
			name = "Маяк_Коала_Пингвины.png",
			format = "PNG",
			created = "14.07.2009 12:01",
			caption = "Стандартная библиотека образцов изображений Windows 7",
			presetColor = Color3.fromRGB(46, 128, 198),
		},
		{
			name = "Скриншот_РабочийСтол_2010.bmp",
			format = "BMP",
			created = "05.09.2010 18:42",
			caption = "Ностальгический снимок: первый вечер после установки Windows 7 SP1",
			presetColor = Color3.fromRGB(24, 108, 188),
		},
	}

	self.recycleBin = {}

	self.installedApps = {
		subloxy_serf = false,
		roblox_2012 = false,
		kasperblox = false,
		driver_pack = false,
		pirate_pack = false,
	}

	-- Вредоносные процессы и карантин антивируса (#39, #55, #69)
	self.malwareProcesses = {}
	self.quarantine = {}
	self.ieToolbarAdware = false
	self.isEncryptedByWannaCry = false
	self.wannaCryStartTime = 0
	self.fakeRobuxAttempted = 0

	-- Ветви системного реестра regedit.exe (#28)
	self.registry = {
		["HKEY_CURRENT_USER\\Software\\Microsoft\\Windows\\DWM"] = {
			{ name = "Composition", regType = "REG_DWORD", value = "1" },
			{ name = "ColorizationOpaqueBlend", regType = "REG_DWORD", value = "0" },
		},
		["HKEY_CURRENT_USER\\Control Panel\\Desktop"] = {
			{ name = "WallpaperStyle", regType = "REG_SZ", value = "10 (Aero Fill)" },
			{ name = "MenuShowDelay", regType = "REG_SZ", value = "400" },
		},
		["HKEY_LOCAL_MACHINE\\SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\Run"] = {
			{ name = "SidebarGadgets", regType = "REG_SZ", value = "C:\\Program Files\\Windows Sidebar\\sidebar.exe" },
			{ name = "SoundTray", regType = "REG_SZ", value = "C:\\Windows\\System32\\SndVol.exe" },
		},
		["HKEY_LOCAL_MACHINE\\SYSTEM\\CurrentControlSet\\Control"] = {
			{ name = "SystemBootDevice", regType = "REG_SZ", value = "multi(0)disk(0)rdisk(0)partition(1)" },
			{ name = "CrashControlDump", regType = "REG_DWORD", value = "1" },
		},
	}

	-- Точки восстановления системы (#30, #70)
	self.restorePoints = {
		{
			title = "Автоматическая точка: Чистая установка Windows 7",
			created = "29.11.2010 12:00",
			themeId = "AeroBlue",
			appsSnapshot = {},
		},
	}

	self.customWallpaperStrokes = nil
	self.customWallpaperBg = nil

	-- Прогрессия, деньги, сюжет, репутация, режимы (#61–75, #91–100)
	self.balanceRub = 1200
	self.money = 1200
	self.userXP = 0
	self.userLevel = 1
	self.reputation = 50
	self.currentStoryDay = 1
	self.storyDay = 1
	self.completedOrdersCount = 0
	self.completedOrders = 0
	self.completedOrderIds = {}
	self.dailyQuestsDone = {}
	self.hasBackup = false
	self.cpuTempC = 38
	self.fanRpm = 1050
	self.powerWatts = 110
	self.hddSoundsEnabled = true
	self.inputLang = "RU"
	self.password = ""
	self.glassOpacity = 0.16
	self.customGlassColor = nil
	self.coopPartnerMode = false
	self.spectatorStreamMode = false
	self.installedMods = {}
	self.dailyQuests = {
		{ id = "dq_calc", title = "Выполнить расчёт в Калькуляторе", done = false, rewardRub = 120 },
		{ id = "dq_mine", title = "Открыть 10 клеток в Сапёре", done = false, rewardRub = 150 },
		{ id = "dq_clean", title = "Проверить систему или очистить Корзину", done = false, rewardRub = 140 },
	}
	self.seasonalEvent = "None" -- "None" | "NewYear" | "Sept1"
	self.chaosMode = false
	self.nostalgia2009Mode = false

	-- Рекорды игр и пользовательские моды / сайты (#46, #51, #91, #92, #94)
	self.subloxyBestScore = 0
	self.subloxyTotalCoins = 25
	self.robloxObbyStage = 1
	self.flashTotalScore = 0
	self.minesweeperBestSec = 999
	self.pinballBest = 0
	self.solitaireWins = 0
	self.typingBestCpm = 0

	self.mails = {
		{
			id = "mail_1",
			folder = "inbox",
			from = "support@microsoft-win7.ru",
			subject = "Добро пожаловать в Windows 7 Максимальная (SP1)",
			body = "Поздравляем с установкой Windows 7! Проверьте обновления в Панели управления и сохраните вложенную памятку администратора.",
			attachment = "Памятка_Win7.txt",
			isSpam = false,
		},
		{
			id = "mail_2",
			folder = "inbox",
			from = "irina_glavbuh@sibstroy.ru",
			subject = "Заявка: Греется офисный ПК и шумит вентилятор",
			body = "Здравствуйте! Откройте приложение Карьера мастера, чтобы принять наш заказ на чистку кулера и диагностику.",
			attachment = nil,
			isSpam = false,
		},
		{
			id = "mail_3",
			folder = "spam",
			from = "prize-winner-2010@free-gift-scam.biz",
			subject = "СРОЧНО! Вы выиграли 1 000 000 руб. — откройте архив!",
			body = "Подозрительное письмо с исполняемым вложением! Не открывайте файл без антивируса KasperBlox.",
			attachment = "SuperPrize_Claim.exe",
			isSpam = true,
		},
	}

	self.customApps = {}
	self.customSites = {}
	self.lanPeers = {}
	self.lanSharedFiles = {
		{
			from = "HOME-PC",
			name = "Обои_Осень_2010.txt",
			content = "Привет по локальной сети WORKGROUP! Общий доступ к папке Public работает отлично.",
		},
	}
	self.lanSharedInbox = self.lanSharedFiles

	self.achievements = {}
	self._listeners = {}

	self:_initDefaultDesktop()
	return self
end

function VirtualFS:_initDefaultDesktop()
	self.desktopShortcuts = {
		{ id = "sc_computer", title = "Компьютер", appId = "explorer", iconType = "computer", arg = "computer", gridCol = 0, gridRow = 0 },
		{ id = "sc_recycle", title = "Корзина", appId = "explorer", iconType = "recycle", arg = "recycle", gridCol = 0, gridRow = 1 },
		{ id = "sc_ie", title = "Internet Explorer", appId = "ie", iconType = "ie", gridCol = 0, gridRow = 2 },
		{ id = "sc_control", title = "Панель управления", appId = "control", iconType = "control", gridCol = 0, gridRow = 3 },
		{ id = "sc_paint", title = "Paint", appId = "paint", iconType = "paint", gridCol = 0, gridRow = 4 },
		{ id = "sc_calc", title = "Калькулятор", appId = "calculator", iconType = "calculator", gridCol = 1, gridRow = 0 },
		{ id = "sc_games", title = "Игры Windows 7", appId = "classic_games", iconType = "solitaire", gridCol = 1, gridRow = 1 },
		{ id = "sc_social", title = "Почта и Общение", appId = "social_net", iconType = "mail", gridCol = 1, gridRow = 2 },
		{ id = "sc_career", title = "Мастерская ПК", appId = "career", iconType = "career", gridCol = 1, gridRow = 3 },
		{ id = "sc_readme", title = "Прочти_Меня.txt", appId = "notepad", iconType = "notepad", arg = "Прочти_Меня.txt", gridCol = 1, gridRow = 4 },
	}
end

function VirtualFS:_findFreeDesktopCell(): (number, number)
	local used = {}
	for _, sc in ipairs(self.desktopShortcuts) do
		local key = tostring(sc.gridCol or 0) .. ":" .. tostring(sc.gridRow or 0)
		used[key] = true
	end
	for col = 0, 10 do
		for row = 0, 5 do
			local key = tostring(col) .. ":" .. tostring(row)
			if not used[key] then
				return col, row
			end
		end
	end
	return 2, #self.desktopShortcuts % 6
end

function VirtualFS:onChanged(callback: (string) -> ())
	table.insert(self._listeners, callback)
end

function VirtualFS:emitChanged(reason: string)
	for _, cb in ipairs(self._listeners) do
		pcall(cb, reason)
	end
end

function VirtualFS:getTheme()
	local base = Config.Themes[self.themeId] or Config.Themes.AeroBlue
	local copy = table.clone(base)
	if not self.aeroGlassEnabled or self.nostalgia2009Mode and self.themeId == "ClassicBasic" then
		copy.windowTransparency = 0
		copy.taskbarTransparency = 0
	else
		copy.windowTransparency = self.aeroTransparency
	end
	return copy
end

function VirtualFS:getCurrentAvatar()
	for _, a in ipairs(Config.UserAvatars) do
		if a.id == self.avatarId then
			return a
		end
	end
	return Config.UserAvatars[1]
end

function VirtualFS:authenticateUser(userId: string, passwordAttempt: string?): (boolean, string?)
	for _, u in ipairs(self.users) do
		if u.id == userId then
			if u.password and #u.password > 0 and tostring(passwordAttempt or "") ~= u.password then
				return false, "Неверное имя пользователя или пароль."
			end
			self.currentUserId = u.id
			self.username = u.name
			self.avatarId = u.avatarId or "flower"
			self:emitChanged("user_switched")
			return true, nil
		end
	end
	return false, "Учётная запись не найдена."
end

function VirtualFS:recordAppLaunch(appId: string)
	for i, id in ipairs(self.recentApps) do
		if id == appId then
			table.remove(self.recentApps, i)
			break
		end
	end
	table.insert(self.recentApps, 1, appId)
	while #self.recentApps > 10 do
		table.remove(self.recentApps)
	end
	self:emitChanged("recent_apps")
end

function VirtualFS:togglePinApp(appId: string)
	for i, id in ipairs(self.pinnedApps) do
		if id == appId then
			table.remove(self.pinnedApps, i)
			self:emitChanged("taskbar_pins")
			return false
		end
	end
	table.insert(self.pinnedApps, appId)
	self:emitChanged("taskbar_pins")
	return true
end

function VirtualFS:isAppPinned(appId: string): boolean
	for _, id in ipairs(self.pinnedApps) do
		if id == appId then
			return true
		end
	end
	return false
end

function VirtualFS:unlockAchievement(achId: string)
	if self.achievements[achId] then
		return false
	end
	self.achievements[achId] = true
	self:addXP(65)
	SoundFX.playNotify()
	self:emitChanged("achievement:" .. achId)
	return true
end

function VirtualFS:addXP(amount: number)
	self.userXP += math.max(0, math.floor(amount))
	local newLvl = 1 + math.floor(self.userXP / 250)
	if newLvl > self.userLevel then
		self.userLevel = newLvl
		self:emitChanged("level_up")
	end
end

function VirtualFS:recordRecentApp(appId: string)
	self:recordAppLaunch(appId)
end

function VirtualFS:addMoney(rub: number)
	self.balanceRub = math.max(0, math.floor((self.balanceRub or 0) + rub))
	self.money = self.balanceRub
	self:emitChanged("money")
	self:emitChanged("economy")
end

function VirtualFS:spendMoney(cost: number): boolean
	local cur = self.money or self.balanceRub or 0
	if cur < cost then
		return false
	end
	self.money = math.max(0, cur - cost)
	self.balanceRub = self.money
	self:emitChanged("money")
	self:emitChanged("economy")
	return true
end

function VirtualFS:captureDesktopScreenshot(title: string, caption: string?)
	return self:savePicture(title, "PNG", caption)
end

function VirtualFS:setWallpaper(wallpaperId: string)
	local map = {
		harmony = "AeroBlue",
		emerald = "AeroEmerald",
		sunset = "AeroRuby",
		architecture = "AeroGraphite",
	}
	local target = map[wallpaperId] or wallpaperId
	if Config.Themes[target] then
		self.themeId = target
	end
	self:emitChanged("theme")
end

function VirtualFS:addCustomApp(title: string, body: string)
	local id = "cust_" .. tostring(#self.customApps + 1)
	local entry = {
		id = id,
		title = (#tostring(title or "") > 0) and tostring(title) or ("Программа " .. id),
		body = tostring(body or ""),
	}
	table.insert(self.customApps, entry)
	self:addDesktopShortcut({
		id = "sc_custom_" .. id,
		title = entry.title,
		appId = "custom_" .. id,
		iconType = "studio",
	})
	self:unlockAchievement("mod_creator")
	self:emitChanged("desktop")
	return entry
end

function VirtualFS:addCustomSite(slug: string, title: string, body: string)
	local cleanSlug = string.gsub(string.lower(tostring(slug or "site")), "[^a-z0-9_%-]", "")
	if #cleanSlug == 0 then
		cleanSlug = "mysite"
	end
	local entry = {
		slug = cleanSlug,
		title = tostring(title or cleanSlug),
		body = tostring(body or ""),
	}
	table.insert(self.customSites, 1, entry)
	self:unlockAchievement("mod_creator")
	return entry
end

function VirtualFS:completeDailyQuest(questId: string)
	self.dailyQuestsDone[questId] = true
	for _, q in ipairs(self.dailyQuests) do
		if q.id == questId and not q.done then
			q.done = true
			self:addMoney(q.rewardRub)
			self:addXP(40)
			self:emitChanged("daily_quest")
			return true
		end
	end
	return false
end

function VirtualFS:completeOrderTask(taskType: string)
	for _, ord in ipairs(Config.ClientOrders) do
		if ord.taskType == taskType and not self.completedOrderIds[ord.id] then
			self.completedOrderIds[ord.id] = true
			self.completedOrdersCount += 1
			self.reputation = math.clamp(math.floor((self.reputation + ord.rewardRep) * 100) / 100, 1.0, 5.0)
			self:addMoney(ord.rewardRub)
			self:addXP(ord.rewardXP)
			if self.completedOrdersCount >= 3 then
				self:unlockAchievement("master_rank")
			end
			self:emitChanged("order_completed")
			return ord
		end
	end
	return nil
end

function VirtualFS:spawnMalwareProcess(procName: string?, desc: string?)
	local pName = procName or "win_toolbar_miner32.exe"
	for _, mp in ipairs(self.malwareProcesses) do
		if mp.name == pName then
			return
		end
	end
	table.insert(self.malwareProcesses, {
		name = pName,
		cpu = 38,
		memMB = 142,
		description = desc or "Неизвестный фоновый процесс (Рекламный троян)",
	})
	self.ieToolbarAdware = true
	self.cpuTempC = math.min(92, self.cpuTempC + 18)
	self.fanRpm = math.min(3200, self.fanRpm + 900)
	self:emitChanged("malware_spawned")
end

function VirtualFS:killMalwareProcess(procName: string): boolean
	for i, mp in ipairs(self.malwareProcesses) do
		if mp.name == procName then
			local removed = table.remove(self.malwareProcesses, i)
			table.insert(self.quarantine, {
				name = removed.name,
				detected = self:getFormattedClock("%d.%m.%Y %H:%M"),
				threat = "Trojan.Win32.AdToolbar",
			})
			if #self.malwareProcesses == 0 then
				self.ieToolbarAdware = false
				self.cpuTempC = 42
				self.fanRpm = 1200
			end
			self:unlockAchievement("virus_killer")
			self:completeOrderTask("kill_malware")
			self:emitChanged("malware_killed")
			return true
		end
	end
	return false
end

function VirtualFS:getFormattedClock(fmt: string?): string
	local now = os.time() + (self.clockOffsetMinutes or 0) * 60
	local ok, str = pcall(function()
		return os.date(fmt or "%H:%M\n%d.%m.%Y", now)
	end)
	if ok and type(str) == "string" then
		return str
	end
	return os.date(fmt or "%H:%M\n%d.%m.%Y")
end

function VirtualFS:addDownload(installerKey: string)
	local spec = Config.Installers[installerKey]
	if not spec then
		return nil
	end
	SoundFX.playHDDSeek()
	for _, item in ipairs(self.downloads) do
		if item.installerKey == installerKey then
			item.downloadedAt = self:getFormattedClock("%H:%M:%S")
			self:emitChanged("downloads")
			return item
		end
	end
	local entry = {
		installerKey = installerKey,
		fileName = spec.fileName,
		title = spec.title,
		sizeText = spec.sizeText,
		iconType = spec.iconType,
		downloadedAt = self:getFormattedClock("%H:%M:%S"),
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
	if shortcut.gridCol == nil or shortcut.gridRow == nil then
		local c, r = self:_findFreeDesktopCell()
		shortcut.gridCol = c
		shortcut.gridRow = r
	end
	table.insert(self.desktopShortcuts, shortcut)
	self:emitChanged("desktop")
end

function VirtualFS:moveShortcutToRecycleBin(shortcutId: string)
	for i, s in ipairs(self.desktopShortcuts) do
		if s.id == shortcutId and s.id ~= "sc_computer" and s.id ~= "sc_recycle" then
			local removed = table.remove(self.desktopShortcuts, i)
			table.insert(self.recycleBin, {
				name = removed.title,
				kind = "shortcut",
				deletedAt = self:getFormattedClock("%d.%m.%Y %H:%M"),
				originalData = removed,
			})
			self:emitChanged("desktop")
			self:emitChanged("recycle")
			return true
		end
	end
	return false
end

function VirtualFS:restoreRecycleItem(index: number): boolean
	local item = self.recycleBin[index]
	if not item then
		return false
	end
	table.remove(self.recycleBin, index)
	if item.kind == "shortcut" and item.originalData then
		self:addDesktopShortcut(item.originalData)
	elseif item.kind == "document" and item.originalData then
		table.insert(self.documents, item.originalData)
	elseif item.kind == "download" and item.originalData then
		table.insert(self.downloads, item.originalData)
	end
	self:emitChanged("recycle")
	self:emitChanged("desktop")
	return true
end

function VirtualFS:installApp(installerKey: string)
	local spec = Config.Installers[installerKey]
	if not spec then
		return false
	end
	SoundFX.playHDDSeek()
	if spec.isMalware then
		return true
	end
	self.installedApps[spec.appId] = true
	if spec.appId == "driver_pack" then
		for _, drv in pairs(self.drivers) do
			drv.installed = true
			if string.find(drv.version, "Код 28") then
				drv.version = "6.0.1.6482 WHQL"
			end
		end
		self:unlockAchievement("driver_hunter")
		self:completeOrderTask("install_driver")
	end
	if spec.spawnsVirusProcess then
		self:spawnMalwareProcess("repack_adware_svc.exe", "Фоновый рекламный модуль из пиратского репака")
	end
	for _, p in ipairs(self.partitions) do
		if p.letter == self.installedDrive then
			p.freeGB = math.max(1.0, math.floor((p.freeGB - 0.1) * 10) / 10)
		end
	end
	if spec.appId ~= "driver_pack" and spec.appId ~= "pirate_pack" then
		self:addDesktopShortcut({
			id = "sc_" .. spec.appId,
			title = spec.title,
			appId = spec.appId,
			iconType = spec.iconType,
		})
	end
	self:emitChanged("installed:" .. spec.appId)
	return true
end

function VirtualFS:uninstallApp(appId: string)
	if self.installedApps[appId] == nil then
		return false
	end
	self.installedApps[appId] = false
	for i = #self.desktopShortcuts, 1, -1 do
		if self.desktopShortcuts[i].appId == appId then
			table.remove(self.desktopShortcuts, i)
		end
	end
	self:emitChanged("uninstalled:" .. appId)
	self:emitChanged("desktop")
	return true
end

function VirtualFS:saveDocument(name: string, content: string, encoding: string?)
	SoundFX.playHDDSeek()
	local cleanName = name
	if not string.find(string.lower(cleanName), "%.txt$") and not string.find(string.lower(cleanName), "%.rtf$") then
		cleanName = cleanName .. ".txt"
	end
	for _, doc in ipairs(self.documents) do
		if string.lower(doc.name) == string.lower(cleanName) then
			doc.content = content
			doc.encoding = encoding or doc.encoding or "UTF-8"
			doc.modified = self:getFormattedClock("%d.%m.%Y %H:%M")
			self:emitChanged("documents")
			return doc
		end
	end
	local newDoc = {
		name = cleanName,
		encoding = encoding or "UTF-8",
		content = content,
		modified = self:getFormattedClock("%d.%m.%Y %H:%M"),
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

function VirtualFS:savePicture(name: string, format: string, caption: string?, strokesCopy: any?, bgCol: Color3?)
	SoundFX.playHDDSeek()
	local ext = (string.upper(format) == "BMP") and ".bmp" or ".png"
	local base = string.gsub(name, "%.[a-zA-Z0-9]+$", "")
	local finalName = base .. ext
	local entry = {
		name = finalName,
		format = string.upper(format),
		created = self:getFormattedClock("%d.%m.%Y %H:%M"),
		caption = caption or ("Сохранённое изображение " .. finalName),
		strokes = strokesCopy,
		presetColor = bgCol or Color3.fromRGB(255, 255, 255),
	}
	table.insert(self.pictures, 1, entry)
	self:emitChanged("pictures")
	return entry
end

-- Индексированный поиск по всем файлам, программам, изображениям и документам (#19)
function VirtualFS:searchFiles(query: string)
	local q = string.lower(tostring(query or ""))
	local results = {}
	if #q == 0 then
		return results
	end
	for _, doc in ipairs(self.documents) do
		if string.find(string.lower(doc.name), q, 1, true) or string.find(string.lower(doc.content), q, 1, true) then
			table.insert(results, { name = doc.name, location = "Документы", iconType = "notepad", appId = "notepad", arg = doc.name })
		end
	end
	for _, dl in ipairs(self.downloads) do
		if string.find(string.lower(dl.fileName), q, 1, true) or string.find(string.lower(dl.title), q, 1, true) then
			table.insert(results, { name = dl.fileName, location = "Загрузки", iconType = dl.iconType, appId = "installer", arg = dl.installerKey })
		end
	end
	for _, pic in ipairs(self.pictures) do
		if string.find(string.lower(pic.name), q, 1, true) or string.find(string.lower(pic.caption or ""), q, 1, true) then
			table.insert(results, { name = pic.name, location = "Изображения", iconType = "image", appId = "snip", arg = "gallery" })
		end
	end
	return results
end

function VirtualFS:createRestorePoint(label: string?)
	local snap = {
		title = label or ("Контрольная точка от " .. self:getFormattedClock("%H:%M:%S")),
		created = self:getFormattedClock("%d.%m.%Y %H:%M"),
		themeId = self.themeId,
		appsSnapshot = table.clone(self.installedApps),
	}
	table.insert(self.restorePoints, 1, snap)
	self:completeOrderTask("create_restore")
	self:emitChanged("restore_points")
	return snap
end

function VirtualFS:applyRestorePoint(index: number)
	local rp = self.restorePoints[index]
	if not rp then
		return false
	end
	self.themeId = rp.themeId or "AeroBlue"
	self.malwareProcesses = {}
	self.ieToolbarAdware = false
	if self.isEncryptedByWannaCry then
		self:cureWannaCry()
	end
	self:emitChanged("theme")
	self:emitChanged("system_restored")
	return true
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
	self:unlockAchievement("wannacry_survivor")
	self:completeOrderTask("kill_malware")
	self:emitChanged("wannacry_cured")
end

function VirtualFS:resetForCleanReinstall(driveLetter: string?)
	self.installedDrive = driveLetter or "C:"
	self.isEncryptedByWannaCry = false
	self.malwareProcesses = {}
	self.ieToolbarAdware = false
	self.customWallpaperStrokes = nil
	self.customWallpaperBg = nil
	self.installedApps = {
		subloxy_serf = false,
		roblox_2012 = false,
		kasperblox = false,
		driver_pack = false,
		pirate_pack = false,
	}
	self.downloads = {}
	self:_initDefaultDesktop()
	self:emitChanged("reinstall")
end

function VirtualFS:formatPartition(partId: string)
	SoundFX.playHDDSeek()
	for _, p in ipairs(self.partitions) do
		if p.id == partId then
			p.freeGB = math.floor((p.totalGB - 0.1) * 10) / 10
		end
	end
	self:emitChanged("partitions")
end

function VirtualFS:emptyRecycleBin()
	SoundFX.playRecycle()
	self.recycleBin = {}
	self:completeDailyQuest("dq_clean")
	self:emitChanged("recycle")
end

function VirtualFS:exportSaveData()
	return {
		osInstalled = self.osInstalled,
		username = self.username,
		computerName = self.computerName,
		avatarId = self.avatarId,
		themeId = self.themeId,
		balanceRub = self.money or self.balanceRub,
		money = self.money or self.balanceRub,
		userXP = self.userXP,
		userLevel = self.userLevel,
		reputation = self.reputation,
		currentStoryDay = self.storyDay or self.currentStoryDay,
		storyDay = self.storyDay or self.currentStoryDay,
		subloxyBestScore = self.subloxyBestScore,
		subloxyTotalCoins = self.subloxyTotalCoins,
		robloxObbyStage = self.robloxObbyStage,
		flashTotalScore = self.flashTotalScore,
		minesweeperBestSec = self.minesweeperBestSec,
		installedApps = self.installedApps,
		achievements = self.achievements,
		customApps = self.customApps,
		customSites = self.customSites,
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
	if type(data.minesweeperBestSec) == "number" then
		self.minesweeperBestSec = math.min(self.minesweeperBestSec, data.minesweeperBestSec)
	end
	local savedMoney = tonumber(data.money) or tonumber(data.balanceRub)
	if savedMoney then
		self.money = savedMoney
		self.balanceRub = savedMoney
	end
	if type(data.storyDay) == "number" then
		self.storyDay = data.storyDay
		self.currentStoryDay = data.storyDay
	end
	if type(data.customApps) == "table" then
		self.customApps = {}
		for _, ca in ipairs(data.customApps) do
			if type(ca) == "table" and ca.title then
				self:addCustomApp(ca.title, ca.body or "")
			end
		end
	end
	if type(data.customSites) == "table" then
		self.customSites = data.customSites
	end
	if type(data.userXP) == "number" then
		self.userXP = math.max(self.userXP, data.userXP)
		self.userLevel = 1 + math.floor(self.userXP / 250)
	end
	if type(data.reputation) == "number" then
		self.reputation = data.reputation
	end
	if type(data.themeId) == "string" and Config.Themes[data.themeId] then
		self.themeId = data.themeId
	end
	if type(data.avatarId) == "string" then
		self.avatarId = data.avatarId
	end
	if type(data.achievements) == "table" then
		for k, v in pairs(data.achievements) do
			if v then
				self.achievements[k] = true
			end
		end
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
		if data.installedApps.driver_pack then
			self:installApp("DriverPack")
		end
	end
	self:emitChanged("save_loaded")
end

return VirtualFS
