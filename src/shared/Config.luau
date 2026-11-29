--!nonstrict
-- Конфигурация симулятора Windows 7 (Темы Aero, диски, сайты, установщики)

local Config = {}

Config.OSVersion = "Microsoft Windows 7 Максимальная (Service Pack 1) [Сборка 6.1.7601]"

Config.Themes = {
	AeroBlue = {
		id = "AeroBlue",
		name = "Windows 7 Aero (Стандартная)",
		taskbarColor = Color3.fromRGB(18, 42, 74),
		taskbarTransparency = 0.22,
		windowFrameColor = Color3.fromRGB(152, 198, 242),
		windowFrameActive = Color3.fromRGB(116, 180, 240),
		windowFrameInactive = Color3.fromRGB(185, 204, 224),
		windowTransparency = 0.16,
		wallpaperTop = Color3.fromRGB(9, 74, 158),
		wallpaperMid = Color3.fromRGB(25, 134, 222),
		wallpaperBottom = Color3.fromRGB(6, 56, 128),
		glowColor = Color3.fromRGB(125, 225, 255),
		showHarmonyLogo = true,
	},
	ArchitectureDark = {
		id = "ArchitectureDark",
		name = "Архитектура (Тёмный Aero)",
		taskbarColor = Color3.fromRGB(16, 18, 24),
		taskbarTransparency = 0.18,
		windowFrameColor = Color3.fromRGB(54, 62, 78),
		windowFrameActive = Color3.fromRGB(45, 56, 76),
		windowFrameInactive = Color3.fromRGB(82, 88, 100),
		windowTransparency = 0.14,
		wallpaperTop = Color3.fromRGB(14, 18, 30),
		wallpaperMid = Color3.fromRGB(36, 48, 74),
		wallpaperBottom = Color3.fromRGB(10, 12, 20),
		glowColor = Color3.fromRGB(110, 160, 255),
		showHarmonyLogo = true,
	},
	NatureGreen = {
		id = "NatureGreen",
		name = "Природа (Изумрудный Aero)",
		taskbarColor = Color3.fromRGB(14, 52, 34),
		taskbarTransparency = 0.22,
		windowFrameColor = Color3.fromRGB(122, 212, 162),
		windowFrameActive = Color3.fromRGB(94, 196, 140),
		windowFrameInactive = Color3.fromRGB(168, 202, 182),
		windowTransparency = 0.16,
		wallpaperTop = Color3.fromRGB(12, 76, 48),
		wallpaperMid = Color3.fromRGB(44, 158, 96),
		wallpaperBottom = Color3.fromRGB(8, 48, 30),
		glowColor = Color3.fromRGB(170, 255, 190),
		showHarmonyLogo = true,
	},
	RubySunset = {
		id = "RubySunset",
		name = "Закат (Рубиновый Aero)",
		taskbarColor = Color3.fromRGB(62, 18, 32),
		taskbarTransparency = 0.22,
		windowFrameColor = Color3.fromRGB(232, 142, 166),
		windowFrameActive = Color3.fromRGB(218, 112, 142),
		windowFrameInactive = Color3.fromRGB(205, 175, 184),
		windowTransparency = 0.16,
		wallpaperTop = Color3.fromRGB(88, 20, 52),
		wallpaperMid = Color3.fromRGB(192, 62, 92),
		wallpaperBottom = Color3.fromRGB(46, 12, 32),
		glowColor = Color3.fromRGB(255, 190, 150),
		showHarmonyLogo = true,
	},
}

Config.DefaultPartitions = {
	{
		id = "C",
		letter = "C:",
		label = "Диск 0 Раздел 1 (C:)",
		driveTitle = "Локальный диск (C:)",
		totalGB = 34.4,
		freeGB = 28.6,
		partType = "Система",
	},
	{
		id = "D",
		letter = "D:",
		label = "Диск 0 Раздел 2: Диск (D:)",
		driveTitle = "Локальный диск (D:)",
		totalGB = 158.5,
		freeGB = 58.9,
		partType = "Логический",
	},
	{
		id = "E",
		letter = "E:",
		label = "Диск 0 Раздел 3: Диск (E:)",
		driveTitle = "Новый том (E:)",
		totalGB = 40.0,
		freeGB = 39.9,
		partType = "Логический",
	},
}

Config.Installers = {
	SubloxySerf = {
		installerId = "SubloxySerf",
		fileName = "SubloxySerf_Setup.exe",
		appId = "subloxy_serf",
		title = "Subloxy Serf",
		version = "1.4.2 (PC Edition)",
		publisher = "KilooBlox & SYBO Sim",
		sizeText = "42.8 МБ",
		iconType = "subloxy",
		description = "Ураганный 3D-раннер по рельсам и поездам! Уворачивайся от поездов, собирай монеты и ставь рекорды на ховерборде.",
		isMalware = false,
	},
	Roblox2012 = {
		installerId = "Roblox2012",
		fileName = "RobloxPlayerLauncher.exe",
		appId = "roblox_2012",
		title = "ROBLOX Player",
		version = "2012.08.15",
		publisher = "ROBLOX Corporation",
		sizeText = "18.4 МБ",
		iconType = "roblox",
		description = "Классический клиент ROBLOX 2012 года! Играй в Classic Obby, собирай бейджи и прыгай через лаву прямо внутри Windows 7!",
		isMalware = false,
	},
	KasperBlox = {
		installerId = "KasperBlox",
		fileName = "KasperBlox_Antivirus_2012.exe",
		appId = "kasperblox",
		title = "KasperBlox Антивирус",
		version = "12.0.1.288",
		publisher = "Лаборатория KasperBlox",
		sizeText = "24.1 МБ",
		iconType = "shield",
		description = "Защита компьютера в реальном времени, проверка файлов и лечение шифровальщиков (включая учебный симулятор WannaCry).",
		isMalware = false,
	},
	RobuxHack = {
		installerId = "RobuxHack",
		fileName = "Robux_Hack_v4_100_Real.exe",
		appId = "wannacry",
		title = "Генератор Робуксов 999,999 R$ (100% НЕ ОБМАН)",
		version = "4.0 VIP",
		publisher = "Неизвестный издатель (xX_FreeRobux_Xx)",
		sizeText = "1.37 МБ",
		iconType = "robux_hack",
		description = "Обещает начислить 999 999 R$ без пароля и СМС... (Осторожно: запускает игровой симулятор вируса Wana Decrypt0r 2.0!)",
		isMalware = true,
	},
}

Config.Favorites = {
	{
		title = "Bing Поиск",
		url = "http://www.bing.com",
		badge = "🔍",
		badgeColor = Color3.fromRGB(242, 145, 18),
	},
	{
		title = "Subloxy Serf",
		url = "http://www.subloxyserf.com",
		badge = "🏃",
		badgeColor = Color3.fromRGB(38, 168, 72),
	},
	{
		title = "ROBLOX.com",
		url = "http://www.roblox.com",
		badge = "R",
		badgeColor = Color3.fromRGB(218, 36, 36),
	},
	{
		title = "FlashMir Игры",
		url = "http://www.flashmir.ru",
		badge = "⚡",
		badgeColor = Color3.fromRGB(168, 62, 224),
	},
	{
		title = "999К РОБУКСОВ!",
		url = "http://free-robux-generator-2017.ru",
		badge = "💎",
		badgeColor = Color3.fromRGB(22, 188, 92),
	},
	{
		title = "KasperBlox",
		url = "http://www.kasperblox.ru",
		badge = "🛡️",
		badgeColor = Color3.fromRGB(0, 138, 112),
	},
}

Config.UserAvatars = {
	{ id = "flower", name = "Оранжевый цветок", bg = Color3.fromRGB(245, 132, 26), symbol = "✿" },
	{ id = "chess", name = "Шахматы", bg = Color3.fromRGB(48, 116, 198), symbol = "♞" },
	{ id = "soccer", name = "Футбольный мяч", bg = Color3.fromRGB(42, 162, 68), symbol = "⚽" },
	{ id = "robot", name = "Кибер-робот", bg = Color3.fromRGB(118, 72, 196), symbol = "🤖" },
	{ id = "cat", name = "Котик 2010", bg = Color3.fromRGB(218, 82, 128), symbol = "🐱" },
}

return Config
