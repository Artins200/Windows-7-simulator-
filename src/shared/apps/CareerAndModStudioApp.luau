--!nonstrict
-- Карьера компьютерного мастера, сюжетные дни, экономика, достижения и Студия модов Windows 7:
-- openCareer: Заказы на ремонт ПК, сюжетные дни и случайные события (#61-65, #70-71),
--             Магазин лицензионного и пиратского софта (#66), Ежедневные задания и Достижения (#60, #72, #73),
--             Рейтинг техников сервера, Кооператив 2 игроков и Режим стрима (#93, #95, #96)
-- openModStudio: Создание своих программ и сайтов (#91), Мастерская модов (#92), Редактор обоев (#58)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(script.Parent.Parent.Config)
local UIHelpers = require(script.Parent.Parent.UIHelpers)
local SoundFX = require(script.Parent.Parent.SoundFX)

local CareerAndModStudioApp = {}

local CLIENT_ORDERS = {
	{
		id = "ord_1",
		client = "Ирина Петровна (Главбух)",
		pc = "Офисный ПК Core 2 Duo / 2 ГБ ОЗУ",
		issue = "Шумит вентилятор, процессор греется до 88°C, отчёты тормозят.",
		solution = "Прочистить кулер, заменить термопасту и выполнить дефрагментацию.",
		reward = 220,
		rep = 12,
	},
	{
		id = "ord_2",
		client = "Артём, 6 «Б» класс",
		pc = "Домашний игровой ПК Radeon HD 5770",
		issue = "Скачал «Генератор Робуксов 100% НЕ ОБМАН», появился красный экран и тулбар.",
		solution = "Остановить вредоносные процессы, расшифровать ярлыки и поставить антивирус.",
		reward = 290,
		rep = 18,
	},
	{
		id = "ord_3",
		client = "ООО «СибСтройПроект»",
		pc = "Рабочая станция Windows 7 Максимальная",
		issue = "Пропал звук после переустановки ОС и слетела резервная копия.",
		solution = "Установить подписанный WHQL драйвер Realtek и настроить архивацию.",
		reward = 340,
		rep = 22,
	},
}

function CareerAndModStudioApp.openCareer(wm: any, fs: any, initialTab: string?, onSyncStats: (() -> ())?)
	local existing = wm:getWindowByApp("career")
	if existing then
		wm:focusWindow(existing.id)
		if initialTab and existing.showTab then
			existing.showTab(initialTab)
		end
		return existing
	end

	local win = wm:createWindow({
		id = "app_career",
		appId = "career",
		title = "Карьера компьютерного мастера, Магазин ПО и Достижения",
		iconType = "career",
		width = 776,
		height = 496,
		processName = "TechCareer.exe",
	})

	local root = win.content
	root.BackgroundColor3 = Color3.fromRGB(240, 245, 252)

	-- Верхняя панель показателей игрока (#61, #62, #63, #65)
	local statsHeader = Instance.new("Frame")
	statsHeader.Size = UDim2.new(1, -20, 0, 44)
	statsHeader.Position = UDim2.fromOffset(10, 6)
	statsHeader.BackgroundColor3 = Color3.fromRGB(24, 58, 108)
	statsHeader.BorderSizePixel = 0
	statsHeader.Parent = root
	UIHelpers.addCorner(statsHeader, 5)
	UIHelpers.addGradient(statsHeader, Color3.fromRGB(36, 84, 152), Color3.fromRGB(18, 44, 86), 90)

	local statsLbl = Instance.new("TextLabel")
	statsLbl.Size = UDim2.new(1, -24, 1, 0)
	statsLbl.Position = UDim2.fromOffset(12, 0)
	statsLbl.BackgroundTransparency = 1
	statsLbl.TextXAlignment = Enum.TextXAlignment.Left
	statsLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	statsLbl.Font = Enum.Font.SourceSansBold
	statsLbl.TextSize = 16
	statsLbl.Parent = statsHeader

	local function refreshHeader()
		statsLbl.Text = string.format(
			"День сюжета: %d  |  Баланс: %d руб.  |  Уровень: %d (%d XP)  |  Репутация техника: %d  |  Выполнено заказов: %d",
			fs.storyDay,
			fs.money,
			fs.userLevel,
			fs.userXP,
			fs.reputation,
			fs.completedOrders
		)
		if onSyncStats then
			pcall(onSyncStats)
		end
	end
	refreshHeader()

	local tabBar = Instance.new("Frame")
	tabBar.Size = UDim2.new(1, -20, 0, 32)
	tabBar.Position = UDim2.fromOffset(10, 56)
	tabBar.BackgroundTransparency = 1
	tabBar.Parent = root

	local content = Instance.new("ScrollingFrame")
	content.Size = UDim2.new(1, -20, 1, -100)
	content.Position = UDim2.fromOffset(10, 92)
	content.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	content.BorderSizePixel = 0
	content.ScrollBarThickness = 7
	content.Parent = root
	UIHelpers.addCorner(content, 4)
	UIHelpers.addStroke(content, Color3.fromRGB(186, 200, 220), 1)

	local showTab
	local tabs = {
		{ id = "orders", label = "Заказы и Сюжет" },
		{ id = "store", label = "Магазин софта" },
		{ id = "quests", label = "Квесты и Ачивки" },
		{ id = "coop", label = "Рейтинг и Кооп" },
	}
	for idx, t in ipairs(tabs) do
		UIHelpers.createAeroButton(tabBar, t.label, UDim2.fromOffset(178, 28), UDim2.fromOffset((idx - 1) * 186, 2), function()
			showTab(t.id)
		end).TextSize = 13
	end

	showTab = function(tabId: string)
		for _, ch in ipairs(content:GetChildren()) do
			if not ch:IsA("UICorner") and not ch:IsA("UIStroke") then
				ch:Destroy()
			end
		end
		refreshHeader()

		-- 1. ЗАКАЗЫ НА РЕМОНТ ПК, СЮЖЕТНЫЕ ДНИ, РЕЗЕРВНОЕ КОПИРОВАНИЕ И СОБЫТИЯ (#63, #64, #70, #71)
		if tabId == "orders" then
			local eventBanner = Instance.new("TextLabel")
			eventBanner.Size = UDim2.new(1, -28, 0, 48)
			eventBanner.Position = UDim2.fromOffset(14, 10)
			eventBanner.BackgroundColor3 = Color3.fromRGB(236, 244, 255)
			eventBanner.BorderSizePixel = 0
			eventBanner.TextWrapped = true
			eventBanner.TextXAlignment = Enum.TextXAlignment.Left
			eventBanner.Text = string.format(
				"  День %d: На сервисную почту поступили заявки от клиентов. Статус резервной копии: %s",
				fs.storyDay,
				fs.hasBackup and "Создана (Защита от потери файлов активна)" or "ОТСУТСТВУЕТ (Риск потери при скачке напряжения!)"
			)
			eventBanner.TextColor3 = Color3.fromRGB(22, 48, 88)
			eventBanner.Font = Enum.Font.SourceSansSemibold
			eventBanner.TextSize = 15
			eventBanner.Parent = content
			UIHelpers.addCorner(eventBanner, 4)

			UIHelpers.createAeroButton(content, "Создать резервную копию на внешний HDD", UDim2.fromOffset(290, 32), UDim2.fromOffset(14, 66), function()
				fs.hasBackup = true
				SoundFX.playHDDSeek()
				SoundFX.playSuccess()
				eventBanner.Text = "  Резервная копия системы и документов успешно записана на внешний накопитель!"
			end).TextSize = 13

			UIHelpers.createAeroButton(content, "Завершить смену -> Следующий день сюжета", UDim2.fromOffset(310, 32), UDim2.fromOffset(316, 66), function()
				fs.storyDay += 1
				fs.dailyQuestsDone = {}
				-- Случайные бытовые события (#71)
				local roll = math.random(1, 3)
				if roll == 1 then
					if fs.hasBackup then
						eventBanner.Text = string.format("  День %d: Ночью мигнул свет! Благодаря вашей резервной копии ни один документ не пострадал!", fs.storyDay)
					else
						eventBanner.Text = string.format("  День %d: Перепад напряжения! Без бэкапа сбилась температура ЦП (+12°C). Рекомендуем сделать бэкап!", fs.storyDay)
						fs.cpuTempC = math.min(88, fs.cpuTempC + 12)
					end
				elseif roll == 2 then
					fs:addMoney(75)
					eventBanner.Text = string.format("  День %d: Постоянный клиент порекомендовал вас соседям! Бонус +75 руб.", fs.storyDay)
				else
					eventBanner.Text = string.format("  День %d: Спокойное рабочее утро в Новосибирске. Обновлены ежедневные задания!", fs.storyDay)
				end
				SoundFX.playNotify()
				refreshHeader()
			end).TextSize = 13

			local y = 110
			for _, ord in ipairs(CLIENT_ORDERS) do
				local card = Instance.new("Frame")
				card.Size = UDim2.new(1, -28, 0, 96)
				card.Position = UDim2.fromOffset(14, y)
				card.BackgroundColor3 = Color3.fromRGB(248, 251, 255)
				card.BorderSizePixel = 0
				card.Parent = content
				UIHelpers.addCorner(card, 5)
				UIHelpers.addStroke(card, Color3.fromRGB(196, 210, 232), 1)

				local desc = Instance.new("TextLabel")
				desc.Size = UDim2.new(1, -220, 1, -12)
				desc.Position = UDim2.fromOffset(12, 6)
				desc.BackgroundTransparency = 1
				desc.TextWrapped = true
				desc.TextXAlignment = Enum.TextXAlignment.Left
				desc.Text = string.format(
					"%s  •  %s\nЖалоба: %s\nТребуется: %s",
					ord.client,
					ord.pc,
					ord.issue,
					ord.solution
				)
				desc.TextColor3 = Color3.fromRGB(24, 34, 52)
				desc.Font = Enum.Font.SourceSans
				desc.TextSize = 14
				desc.Parent = card

				UIHelpers.createAeroButton(
					card,
					string.format("Выполнить ремонт\n+%d руб. / +%d реп.", ord.reward, ord.rep),
					UDim2.fromOffset(188, 52),
					UDim2.new(1, -200, 0.5, -26),
					function()
						SoundFX.playHDDSeek()
						fs:addMoney(ord.reward)
						fs.reputation += ord.rep
						fs.completedOrders += 1
						if fs.completedOrders >= 3 then
							fs:unlockAchievement("master_tech")
						end
						SoundFX.playSuccess()
						eventBanner.Text = "  Заказ от «" .. ord.client .. "» блестяще выполнен! Получено +" .. tostring(ord.reward) .. " руб."
						refreshHeader()
					end
				).TextSize = 13
				y += 104
			end
			content.CanvasSize = UDim2.fromOffset(0, y + 16)

		-- 2. МАГАЗИН ПРОГРАММ И АПГРЕЙДОВ: ЛИЦЕНЗИИ VS ПИРАТКИ (#61, #66)
		elseif tabId == "store" then
			local shopItems = {
				{
					title = "Лицензия KasperBlox Internet Security 2012 (Коробочная версия)",
					desc = "Официальный ключ на 1 год + мгновенная установка антивируса без рисков.",
					cost = 180,
					onBuy = function()
						fs:installApp("KasperBlox")
						fs.reputation += 10
					end,
				},
				{
					title = "Медный башенный кулер Zalman CNPS (-15°C к температуре ЦП)",
					desc = "Снижает нагрев процессора и шум вентиляторов в тяжёлых 3D-играх.",
					cost = 240,
					onBuy = function()
						fs.cpuTempC = math.max(30, fs.cpuTempC - 15)
						fs.fanRpm = 880
					end,
				},
				{
					title = "Внешний USB-накопитель АвтоБэкап 500 ГБ",
					desc = "Навсегда включает автоматическую резервную копию документов.",
					cost = 160,
					onBuy = function()
						fs.hasBackup = true
					end,
				},
				{
					title = "Пиратский сборник ZverDVD SoftPack 2010 (Нелицензионный репак)",
					desc = "Бесплатно (0 руб.), но снижает репутацию мастера и запускает рекламный вирус-процесс!",
					cost = 0,
					onBuy = function()
						fs.reputation = math.max(0, fs.reputation - 8)
						fs.ieToolbarAdware = true
						fs:spawnMalwareProcess("repack_adware.exe", "Троян из пиратского репака")
					end,
				},
			}

			local msg = Instance.new("TextLabel")
			msg.Size = UDim2.new(1, -28, 0, 28)
			msg.Position = UDim2.fromOffset(14, 10)
			msg.BackgroundTransparency = 1
			msg.Text = "Магазин лицензионного ПО и комплектующих (Ваш баланс: " .. tostring(fs.money) .. " руб.)"
			msg.TextXAlignment = Enum.TextXAlignment.Left
			msg.TextColor3 = Color3.fromRGB(20, 48, 92)
			msg.Font = Enum.Font.SourceSansBold
			msg.TextSize = 16
			msg.Parent = content

			local y = 46
			for _, it in ipairs(shopItems) do
				local row = Instance.new("Frame")
				row.Size = UDim2.new(1, -28, 0, 74)
				row.Position = UDim2.fromOffset(14, y)
				row.BackgroundColor3 = (it.cost == 0) and Color3.fromRGB(255, 245, 234) or Color3.fromRGB(246, 250, 255)
				row.BorderSizePixel = 0
				row.Parent = content
				UIHelpers.addCorner(row, 4)
				UIHelpers.addStroke(row, Color3.fromRGB(198, 212, 232), 1)

				local tl = Instance.new("TextLabel")
				tl.Size = UDim2.new(1, -184, 1, -10)
				tl.Position = UDim2.fromOffset(12, 5)
				tl.BackgroundTransparency = 1
				tl.TextWrapped = true
				tl.TextXAlignment = Enum.TextXAlignment.Left
				tl.Text = it.title .. "\n" .. it.desc
				tl.TextColor3 = Color3.fromRGB(26, 36, 52)
				tl.Font = Enum.Font.SourceSans
				tl.TextSize = 14
				tl.Parent = row

				UIHelpers.createAeroButton(
					row,
					(it.cost > 0) and ("Купить за " .. tostring(it.cost) .. " руб.") or "Скачать (0 руб., Риск!)",
					UDim2.fromOffset(162, 36),
					UDim2.new(1, -172, 0.5, -18),
					function()
						if fs:spendMoney(it.cost) then
							it.onBuy()
							if it.cost == 0 then
								SoundFX.playWarning()
								msg.Text = "Внимание: репак запустил рекламный процесс repack_adware.exe!"
							else
								SoundFX.playSuccess()
								msg.Text = "Покупка успешно оформлена! Остаток: " .. tostring(fs.money) .. " руб."
							end
							refreshHeader()
						else
							SoundFX.playError()
							msg.Text = "Недостаточно средств! Выполните заказ клиента во вкладке «Заказы и Сюжет»."
						end
					end
				).TextSize = 13
				y += 82
			end
			content.CanvasSize = UDim2.fromOffset(0, y + 16)

		-- 3. ЕЖЕДНЕВНЫЕ ЗАДАНИЯ И КОЛЛЕКЦИЯ НОСТАЛЬГИЧЕСКИХ ДОСТИЖЕНИЙ (#60, #72, #73, #97)
		elseif tabId == "quests" then
			local y = 12
			local qHead = Instance.new("TextLabel")
			qHead.Size = UDim2.new(1, -28, 0, 26)
			qHead.Position = UDim2.fromOffset(14, y)
			qHead.BackgroundTransparency = 1
			qHead.Text = "Ежедневные задания пользователя:"
			qHead.TextXAlignment = Enum.TextXAlignment.Left
			qHead.TextColor3 = Color3.fromRGB(20, 52, 98)
			qHead.Font = Enum.Font.SourceSansBold
			qHead.TextSize = 16
			qHead.Parent = content
			y += 30

			for _, dq in ipairs(Config.DailyQuests) do
				local done = fs.dailyQuestsDone[dq.id] == true
				local ql = Instance.new("TextLabel")
				ql.Size = UDim2.new(1, -28, 0, 30)
				ql.Position = UDim2.fromOffset(14, y)
				ql.BackgroundColor3 = done and Color3.fromRGB(228, 248, 232) or Color3.fromRGB(246, 249, 254)
				ql.BorderSizePixel = 0
				ql.Text = string.format("  [%s] %s (+%d руб., +%d XP)", done and "ВЫПОЛНЕНО" or "В ПРОЦЕССЕ", dq.title, dq.rewardMoney, dq.rewardXP)
				ql.TextXAlignment = Enum.TextXAlignment.Left
				ql.TextColor3 = done and Color3.fromRGB(22, 118, 42) or Color3.fromRGB(36, 48, 66)
				ql.Font = Enum.Font.SourceSansSemibold
				ql.TextSize = 14
				ql.Parent = content
				UIHelpers.addStroke(ql, Color3.fromRGB(208, 220, 236), 1)
				y += 34
			end

			y += 10
			local aHead = Instance.new("TextLabel")
			aHead.Size = UDim2.new(1, -28, 0, 26)
			aHead.Position = UDim2.fromOffset(14, y)
			aHead.BackgroundTransparency = 1
			aHead.Text = "Коллекция достижений и пасхалок Windows 7:"
			aHead.TextXAlignment = Enum.TextXAlignment.Left
			aHead.TextColor3 = Color3.fromRGB(20, 52, 98)
			aHead.Font = Enum.Font.SourceSansBold
			aHead.TextSize = 16
			aHead.Parent = content
			y += 30

			for _, ach in ipairs(Config.Achievements) do
				local unl = fs.achievements[ach.id] == true
				local al = Instance.new("TextLabel")
				al.Size = UDim2.new(1, -28, 0, 42)
				al.Position = UDim2.fromOffset(14, y)
				al.BackgroundColor3 = unl and Color3.fromRGB(255, 248, 216) or Color3.fromRGB(244, 246, 250)
				al.BorderSizePixel = 0
				al.TextWrapped = true
				al.Text = string.format("  [%s] %s — %s (+%d XP)", unl and "ОТКРЫТО" or "ЗАКРЫТО", ach.title, ach.desc, ach.xp)
				al.TextXAlignment = Enum.TextXAlignment.Left
				al.TextColor3 = unl and Color3.fromRGB(118, 68, 12) or Color3.fromRGB(88, 98, 114)
				al.Font = Enum.Font.SourceSansSemibold
				al.TextSize = 14
				al.Parent = content
				UIHelpers.addStroke(al, Color3.fromRGB(214, 220, 232), 1)
				y += 46
			end
			content.CanvasSize = UDim2.fromOffset(0, y + 16)

		-- 4. ТАБЛИЦА ЛИДЕРОВ ТЕХНИКОВ, КООПЕРАТИВ 2 ПОЛЬЗОВАТЕЛЕЙ И РЕЖИМ СТРИМА (#93, #95, #96)
		elseif tabId == "coop" then
			local coopCard = Instance.new("Frame")
			coopCard.Size = UDim2.new(1, -28, 0, 118)
			coopCard.Position = UDim2.fromOffset(14, 12)
			coopCard.BackgroundColor3 = Color3.fromRGB(238, 246, 255)
			coopCard.BorderSizePixel = 0
			coopCard.Parent = content
			UIHelpers.addCorner(coopCard, 5)
			UIHelpers.addStroke(coopCard, Color3.fromRGB(184, 204, 232), 1)

			local cInfo = Instance.new("TextLabel")
			cInfo.Size = UDim2.new(1, -24, 0, 54)
			cInfo.Position = UDim2.fromOffset(12, 8)
			cInfo.BackgroundTransparency = 1
			cInfo.TextWrapped = true
			cInfo.TextXAlignment = Enum.TextXAlignment.Left
			cInfo.Text = string.format(
				"Мультиплеерные режимы рабочего стола:\nКооператив (2 мастера за одним ПК): %s  |  Режим стрима рабочего стола на 3D-монитор: %s",
				fs.coopPartnerMode and "ВКЛЮЧЕН (Напарник помогает с диагностикой)" or "Выключен",
				fs.spectatorStreamMode and "В ЭФИРЕ" or "Выключен"
			)
			cInfo.TextColor3 = Color3.fromRGB(22, 44, 82)
			cInfo.Font = Enum.Font.SourceSansSemibold
			cInfo.TextSize = 15
			cInfo.Parent = coopCard

			UIHelpers.createAeroButton(coopCard, "Переключить Кооператив 2 игроков", UDim2.fromOffset(250, 32), UDim2.fromOffset(12, 72), function()
				fs.coopPartnerMode = not fs.coopPartnerMode
				SoundFX.playNotify()
				showTab("coop")
			end).TextSize = 13

			UIHelpers.createAeroButton(coopCard, "Переключить Стрим / Наблюдение", UDim2.fromOffset(250, 32), UDim2.fromOffset(274, 72), function()
				fs.spectatorStreamMode = not fs.spectatorStreamMode
				local remotes = ReplicatedStorage:FindFirstChild("Win7Remotes")
				local streamEv = remotes and remotes:FindFirstChild("StreamStatus")
				if streamEv and streamEv:IsA("RemoteEvent") then
					streamEv:FireServer(fs.spectatorStreamMode, wm.activeWindowId or "Рабочий стол")
				end
				SoundFX.playNotify()
				showTab("coop")
			end).TextSize = 13

			local lbTitle = Instance.new("TextLabel")
			lbTitle.Size = UDim2.new(1, -28, 0, 28)
			lbTitle.Position = UDim2.fromOffset(14, 142)
			lbTitle.BackgroundTransparency = 1
			lbTitle.Text = "Глобальная и серверная таблица лидеров компьютерных мастеров:"
			lbTitle.TextXAlignment = Enum.TextXAlignment.Left
			lbTitle.TextColor3 = Color3.fromRGB(20, 48, 92)
			lbTitle.Font = Enum.Font.SourceSansBold
			lbTitle.TextSize = 16
			lbTitle.Parent = content

			local entries = {
				{ name = fs.username .. " (Вы)", rep = fs.reputation, level = fs.userLevel, score = fs.subloxyBestScore },
				{ name = "Master_Sergey_NSK", rep = 185, level = 6, score = 4200 },
				{ name = "AeroQueen_2010", rep = 140, level = 5, score = 3150 },
			}
			for _, plr in ipairs(Players:GetPlayers()) do
				if plr.Name ~= fs.username then
					local ls = plr:FindFirstChild("leaderstats")
					local repV = ls and ls:FindFirstChild("Репутация")
					local scV = ls and ls:FindFirstChild("Subloxy Рекорд")
					table.insert(entries, {
						name = plr.Name .. " [Игрок сервера]",
						rep = repV and repV.Value or 50,
						level = 2,
						score = scV and scV.Value or 0,
					})
				end
			end
			table.sort(entries, function(a, b)
				return a.rep > b.rep
			end)

			local y = 176
			for rank, e in ipairs(entries) do
				local row = Instance.new("TextLabel")
				row.Size = UDim2.new(1, -28, 0, 34)
				row.Position = UDim2.fromOffset(14, y)
				row.BackgroundColor3 = (rank == 1) and Color3.fromRGB(255, 248, 214) or Color3.fromRGB(246, 249, 254)
				row.BorderSizePixel = 0
				row.Text = string.format("  #%d   %-28s   Репутация: %d   |   Ур. %d   |   Subloxy: %d", rank, e.name, e.rep, e.level, e.score)
				row.TextXAlignment = Enum.TextXAlignment.Left
				row.TextColor3 = Color3.fromRGB(24, 36, 56)
				row.Font = Enum.Font.RobotoMono
				row.TextSize = 13
				row.Parent = content
				UIHelpers.addStroke(row, Color3.fromRGB(208, 218, 234), 1)
				y += 38
			end
			content.CanvasSize = UDim2.fromOffset(0, y + 16)
		end
	end

	win.showTab = showTab
	showTab(initialTab or "orders")
	return win
end

-- СТУДИЯ МОДОВ, СОБСТВЕННЫХ ПРОГРАММ, САЙТОВ И РЕДАКТОР ОБОЕВ (#58, #91, #92)
function CareerAndModStudioApp.openModStudio(wm: any, fs: any, launchApp: ((string, any?) -> ())?)
	local existing = wm:getWindowByApp("mod_studio")
	if existing then
		wm:focusWindow(existing.id)
		return existing
	end

	local win = wm:createWindow({
		id = "app_mod_studio",
		appId = "mod_studio",
		title = "Visual Studio 2010 Express & Мастерская модов Windows 7",
		iconType = "studio",
		width = 736,
		height = 468,
		processName = "devenv.exe",
	})

	local root = win.content
	root.BackgroundColor3 = Color3.fromRGB(236, 241, 248)

	local appCard = Instance.new("Frame")
	appCard.Size = UDim2.new(0.5, -16, 0, 224)
	appCard.Position = UDim2.fromOffset(10, 10)
	appCard.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	appCard.BorderSizePixel = 0
	appCard.Parent = root
	UIHelpers.addCorner(appCard, 5)
	UIHelpers.addStroke(appCard, Color3.fromRGB(184, 198, 218), 1)

	local aHdr = Instance.new("TextLabel")
	aHdr.Size = UDim2.new(1, -20, 0, 26)
	aHdr.Position = UDim2.fromOffset(10, 8)
	aHdr.BackgroundTransparency = 1
	aHdr.Text = "Конструктор собственной программы (.exe)"
	aHdr.TextXAlignment = Enum.TextXAlignment.Left
	aHdr.TextColor3 = Color3.fromRGB(22, 52, 98)
	aHdr.Font = Enum.Font.SourceSansBold
	aHdr.TextSize = 16
	aHdr.Parent = appCard

	local appTitleBox = Instance.new("TextBox")
	appTitleBox.Size = UDim2.new(1, -20, 0, 28)
	appTitleBox.Position = UDim2.fromOffset(10, 40)
	appTitleBox.BackgroundColor3 = Color3.fromRGB(248, 250, 255)
	appTitleBox.BorderSizePixel = 0
	appTitleBox.ClearTextOnFocus = false
	appTitleBox.Text = "Мой Калькулятор Чаевых"
	appTitleBox.TextXAlignment = Enum.TextXAlignment.Left
	appTitleBox.TextColor3 = Color3.fromRGB(20, 28, 40)
	appTitleBox.Font = Enum.Font.SourceSans
	appTitleBox.TextSize = 15
	appTitleBox.Parent = appCard
	UIHelpers.addStroke(appTitleBox, Color3.fromRGB(154, 174, 200), 1)

	local appBodyBox = Instance.new("TextBox")
	appBodyBox.Size = UDim2.new(1, -20, 0, 86)
	appBodyBox.Position = UDim2.fromOffset(10, 76)
	appBodyBox.BackgroundColor3 = Color3.fromRGB(248, 250, 255)
	appBodyBox.BorderSizePixel = 0
	appBodyBox.ClearTextOnFocus = false
	appBodyBox.MultiLine = true
	appBodyBox.TextWrapped = true
	appBodyBox.Text = "Привет из моей собственной программы для Windows 7!\nСобрано в Visual Studio 2010."
	appBodyBox.TextXAlignment = Enum.TextXAlignment.Left
	appBodyBox.TextYAlignment = Enum.TextYAlignment.Top
	appBodyBox.TextColor3 = Color3.fromRGB(20, 28, 40)
	appBodyBox.Font = Enum.Font.RobotoMono
	appBodyBox.TextSize = 13
	appBodyBox.Parent = appCard
	UIHelpers.addStroke(appBodyBox, Color3.fromRGB(154, 174, 200), 1)

	local statusStudio = Instance.new("TextLabel")
	statusStudio.Size = UDim2.new(1, -20, 0, 24)
	statusStudio.Position = UDim2.new(0, 10, 1, -28)
	statusStudio.BackgroundTransparency = 1
	statusStudio.Text = "Готово к компиляции проектов и публикации модов."
	statusStudio.TextXAlignment = Enum.TextXAlignment.Left
	statusStudio.TextColor3 = Color3.fromRGB(24, 114, 48)
	statusStudio.Font = Enum.Font.SourceSansSemibold
	statusStudio.TextSize = 14
	statusStudio.Parent = root

	UIHelpers.createAeroButton(appCard, "Собрать .EXE на Рабочий стол", UDim2.new(1, -20, 0, 34), UDim2.fromOffset(10, 174), function()
		local created = fs:addCustomApp(appTitleBox.Text, appBodyBox.Text)
		SoundFX.playSuccess()
		statusStudio.Text = "Программа «" .. created.title .. "» добавлена ярлыком на Рабочий стол!"
	end)

	-- Правая карточка: Конструктор собственного веб-сайта для IE9 (#91)
	local siteCard = Instance.new("Frame")
	siteCard.Size = UDim2.new(0.5, -16, 0, 224)
	siteCard.Position = UDim2.new(0.5, 6, 0, 10)
	siteCard.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	siteCard.BorderSizePixel = 0
	siteCard.Parent = root
	UIHelpers.addCorner(siteCard, 5)
	UIHelpers.addStroke(siteCard, Color3.fromRGB(184, 198, 218), 1)

	local sHdr = Instance.new("TextLabel")
	sHdr.Size = UDim2.new(1, -20, 0, 26)
	sHdr.Position = UDim2.fromOffset(10, 8)
	sHdr.BackgroundTransparency = 1
	sHdr.Text = "Конструктор собственного сайта для IE9"
	sHdr.TextXAlignment = Enum.TextXAlignment.Left
	sHdr.TextColor3 = Color3.fromRGB(22, 52, 98)
	sHdr.Font = Enum.Font.SourceSansBold
	sHdr.TextSize = 16
	sHdr.Parent = siteCard

	local slugBox = Instance.new("TextBox")
	slugBox.Size = UDim2.new(1, -20, 0, 28)
	slugBox.Position = UDim2.fromOffset(10, 40)
	slugBox.BackgroundColor3 = Color3.fromRGB(248, 250, 255)
	slugBox.BorderSizePixel = 0
	slugBox.ClearTextOnFocus = false
	slugBox.Text = "myblog2010"
	slugBox.TextXAlignment = Enum.TextXAlignment.Left
	slugBox.TextColor3 = Color3.fromRGB(20, 28, 40)
	slugBox.Font = Enum.Font.RobotoMono
	slugBox.TextSize = 14
	slugBox.Parent = siteCard
	UIHelpers.addStroke(slugBox, Color3.fromRGB(154, 174, 200), 1)

	local siteBodyBox = Instance.new("TextBox")
	siteBodyBox.Size = UDim2.new(1, -20, 0, 86)
	siteBodyBox.Position = UDim2.fromOffset(10, 76)
	siteBodyBox.BackgroundColor3 = Color3.fromRGB(248, 250, 255)
	siteBodyBox.BorderSizePixel = 0
	siteBodyBox.ClearTextOnFocus = false
	siteBodyBox.MultiLine = true
	siteBodyBox.TextWrapped = true
	siteBodyBox.Text = "Добро пожаловать на мою домашнюю страничку 2010 года! Здесь я публикую свои рекорды Subloxy Serf."
	siteBodyBox.TextXAlignment = Enum.TextXAlignment.Left
	siteBodyBox.TextYAlignment = Enum.TextYAlignment.Top
	siteBodyBox.TextColor3 = Color3.fromRGB(20, 28, 40)
	siteBodyBox.Font = Enum.Font.SourceSans
	siteBodyBox.TextSize = 14
	siteBodyBox.Parent = siteCard
	UIHelpers.addStroke(siteBodyBox, Color3.fromRGB(154, 174, 200), 1)

	UIHelpers.createAeroButton(siteCard, "Опубликовать и открыть в IE9", UDim2.new(1, -20, 0, 34), UDim2.fromOffset(10, 174), function()
		local s = fs:addCustomSite(slugBox.Text, "Домашний сайт " .. slugBox.Text, siteBodyBox.Text)
		SoundFX.playSuccess()
		statusStudio.Text = "Сайт опубликован по адресу http://mysite.local/" .. s.slug
		if launchApp then
			launchApp("ie", "http://mysite.local/" .. s.slug)
		end
	end)

	-- Нижняя панель: Мастерская модов и Редактор авторских обоев (#58, #92)
	local workshop = Instance.new("Frame")
	workshop.Size = UDim2.new(1, -20, 0, 152)
	workshop.Position = UDim2.fromOffset(10, 244)
	workshop.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	workshop.BorderSizePixel = 0
	workshop.Parent = root
	UIHelpers.addCorner(workshop, 5)
	UIHelpers.addStroke(workshop, Color3.fromRGB(184, 198, 218), 1)

	local wTitle = Instance.new("TextLabel")
	wTitle.Size = UDim2.new(1, -20, 0, 26)
	wTitle.Position = UDim2.fromOffset(10, 8)
	wTitle.BackgroundTransparency = 1
	wTitle.Text = "Мастерская модификаций Windows 7 и Редактор тем/обоев:"
	wTitle.TextXAlignment = Enum.TextXAlignment.Left
	wTitle.TextColor3 = Color3.fromRGB(22, 52, 98)
	wTitle.Font = Enum.Font.SourceSansBold
	wTitle.TextSize = 16
	wTitle.Parent = workshop

	local mods = {
		{
			name = "Мод: Longhorn Slate Glass",
			fn = function()
				fs.customGlassColor = Color3.fromRGB(48, 62, 86)
				fs.glassOpacity = 0.22
				fs:emitChanged("theme")
			end,
		},
		{
			name = "Мод: Неоновый Кибер-Aero",
			fn = function()
				fs.customGlassColor = Color3.fromRGB(124, 38, 198)
				fs:setWallpaper("sunset")
			end,
		},
		{
			name = "Редактор обоев: Сияние Бирюза",
			fn = function()
				fs.customGlassColor = Color3.fromRGB(18, 168, 154)
				fs:setWallpaper("emerald")
			end,
		},
	}

	for idx, m in ipairs(mods) do
		UIHelpers.createAeroButton(workshop, m.name, UDim2.fromOffset(224, 38), UDim2.fromOffset(12 + (idx - 1) * 232, 46), function()
			m.fn()
			fs.installedMods["mod_" .. tostring(idx)] = true
			SoundFX.playSuccess()
			statusStudio.Text = "Модификация «" .. m.name .. "» применена к оболочке Aero!"
		end).TextSize = 13
	end

	UIHelpers.createAeroButton(workshop, "Сбросить модификации оформления по умолчанию", UDim2.fromOffset(340, 32), UDim2.fromOffset(12, 102), function()
		fs.customGlassColor = nil
		fs.glassOpacity = 0.16
		fs:setWallpaper("harmony")
		statusStudio.Text = "Возвращена оригинальная тема Windows 7 Гармония."
	end).TextSize = 13

	return win
end

-- Окно запуска пользовательской программы, созданной в Студии (#91)
function CareerAndModStudioApp.openCustomUserApp(wm: any, fs: any, customId: string)
	local target = nil
	for _, ca in ipairs(fs.customApps) do
		if ca.id == customId then
			target = ca
			break
		end
	end
	if not target then
		return nil
	end

	local winId = "app_custom_" .. target.id
	if wm.windows[winId] then
		wm:focusWindow(winId)
		return wm.windows[winId]
	end

	local win = wm:createWindow({
		id = winId,
		appId = "custom_" .. target.id,
		title = target.title,
		iconType = "studio",
		width = 430,
		height = 270,
		processName = target.id .. ".exe",
	})

	local root = win.content
	root.BackgroundColor3 = Color3.fromRGB(246, 250, 255)

	local body = Instance.new("TextLabel")
	body.Size = UDim2.new(1, -32, 1, -76)
	body.Position = UDim2.fromOffset(16, 14)
	body.BackgroundTransparency = 1
	body.TextWrapped = true
	body.TextXAlignment = Enum.TextXAlignment.Left
	body.TextYAlignment = Enum.TextYAlignment.Top
	body.Text = target.body
	body.TextColor3 = Color3.fromRGB(22, 34, 54)
	body.Font = Enum.Font.SourceSans
	body.TextSize = 17
	body.Parent = root

	UIHelpers.createAeroButton(root, "ОК (Закрыть)", UDim2.fromOffset(130, 32), UDim2.new(1, -146, 1, -46), function()
		wm:closeWindow(win.id)
	end)

	return win
end

return CareerAndModStudioApp
