--!nonstrict
-- Коммуникации, мультимедиа и сеть Windows 7 (2009–2012):
-- Почта Windows Live со спамом и вложениями (#33), ICQ / MSN мессенджер (#34),
-- Голосовые звонки Skype 5.0 (#35), Локальная сеть WORKGROUP и обмен файлами между игроками (#36, #94),
-- Windows Media Player 12 + Онлайн-радио (#44), Торрент / Менеджер закачек uLoader (#45)

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UIHelpers = require(script.Parent.Parent.UIHelpers)
local SoundFX = require(script.Parent.Parent.SoundFX)

local SocialAndNetApp = {}

function SocialAndNetApp.open(wm: any, fs: any, initialTab: string?)
	local existing = wm:getWindowByApp("social_net")
	if existing then
		wm:focusWindow(existing.id)
		if initialTab and existing.switchTab then
			existing.switchTab(initialTab)
		end
		return existing
	end

	local win = wm:createWindow({
		id = "app_social_net",
		appId = "social_net",
		title = "Центр связи Windows Live — Почта, ICQ, Skype, WMP 12, Торрент и Сеть",
		iconType = "social",
		width = 768,
		height = 488,
		processName = "wlcomm.exe",
	})

	local root = win.content
	root.BackgroundColor3 = Color3.fromRGB(242, 246, 252)
	local aliveToken = 0

	local navBar = Instance.new("Frame")
	navBar.Size = UDim2.new(1, 0, 0, 36)
	navBar.BackgroundColor3 = Color3.fromRGB(222, 234, 250)
	navBar.BorderSizePixel = 0
	navBar.Parent = root
	UIHelpers.addGradient(navBar, Color3.fromRGB(244, 249, 255), Color3.fromRGB(204, 222, 244), 90)
	UIHelpers.addStroke(navBar, Color3.fromRGB(168, 188, 212), 1)

	local body = Instance.new("Frame")
	body.Size = UDim2.new(1, -20, 1, -48)
	body.Position = UDim2.fromOffset(10, 42)
	body.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	body.BorderSizePixel = 0
	body.Parent = root
	UIHelpers.addCorner(body, 4)
	UIHelpers.addStroke(body, Color3.fromRGB(186, 200, 220), 1)

	local switchTab

	local tabs = {
		{ id = "mail", label = "Почта Live" },
		{ id = "icq", label = "ICQ / MSN" },
		{ id = "skype", label = "Skype 5.0" },
		{ id = "radio", label = "WMP 12 и Радио" },
		{ id = "torrent", label = "Торрент-трекер" },
		{ id = "lan", label = "Сеть LAN" },
	}
	local tx = 8
	for _, t in ipairs(tabs) do
		local b = UIHelpers.createAeroButton(navBar, t.label, UDim2.fromOffset(118, 26), UDim2.fromOffset(tx, 5), function()
			switchTab(t.id)
		end)
		b.TextSize = 13
		tx += 124
	end

	switchTab = function(tabId: string)
		aliveToken += 1
		local myToken = aliveToken
		for _, ch in ipairs(body:GetChildren()) do
			if not ch:IsA("UICorner") and not ch:IsA("UIStroke") then
				ch:Destroy()
			end
		end

		-- 1. ПОЧТА WINDOWS LIVE: ПАПКИ, СПАМ И ВЛОЖЕНИЯ (#33)
		if tabId == "mail" then
			local curBox = "inbox"
			local selectedMail = fs.mails[1]

			local side = Instance.new("Frame")
			side.Size = UDim2.new(0, 154, 1, -16)
			side.Position = UDim2.fromOffset(8, 8)
			side.BackgroundColor3 = Color3.fromRGB(240, 246, 254)
			side.BorderSizePixel = 0
			side.Parent = body
			UIHelpers.addStroke(side, Color3.fromRGB(204, 218, 236), 1)

			local listPane = Instance.new("ScrollingFrame")
			listPane.Size = UDim2.new(0, 250, 1, -16)
			listPane.Position = UDim2.fromOffset(170, 8)
			listPane.BackgroundColor3 = Color3.fromRGB(250, 252, 255)
			listPane.BorderSizePixel = 0
			listPane.ScrollBarThickness = 5
			listPane.Parent = body
			UIHelpers.addStroke(listPane, Color3.fromRGB(204, 218, 236), 1)

			local viewPane = Instance.new("Frame")
			viewPane.Size = UDim2.new(1, -436, 1, -16)
			viewPane.Position = UDim2.fromOffset(428, 8)
			viewPane.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			viewPane.BorderSizePixel = 0
			viewPane.Parent = body
			UIHelpers.addStroke(viewPane, Color3.fromRGB(204, 218, 236), 1)

			local renderMail
			for idx, folderSpec in ipairs({
				{ id = "inbox", name = "Входящие" },
				{ id = "spam", name = "Спам / Нежелательная" },
				{ id = "sent", name = "Отправленные" },
			}) do
				UIHelpers.createAeroButton(side, folderSpec.name, UDim2.new(1, -12, 0, 30), UDim2.fromOffset(6, 8 + (idx - 1) * 36), function()
					curBox = folderSpec.id
					selectedMail = nil
					renderMail()
				end).TextSize = 13
			end

			UIHelpers.createAeroButton(side, "Написать письмо", UDim2.new(1, -12, 0, 32), UDim2.fromOffset(6, 136), function()
				table.insert(fs.mails, 1, {
					id = "sent_" .. tostring(#fs.mails + 1),
					folder = "sent",
					from = fs.username .. "@live.ru",
					subject = "Отчёт о диагностике Windows 7",
					body = "Здравствуйте! Система обновлена до SP1, драйверы установлены.",
					attachment = nil,
					isSpam = false,
				})
				curBox = "sent"
				SoundFX.playNotify()
				renderMail()
			end).TextSize = 13

			renderMail = function()
				for _, ch in ipairs(listPane:GetChildren()) do
					if not ch:IsA("UIStroke") then
						ch:Destroy()
					end
				end
				for _, ch in ipairs(viewPane:GetChildren()) do
					if not ch:IsA("UIStroke") then
						ch:Destroy()
					end
				end

				local y = 6
				for _, m in ipairs(fs.mails) do
					if m.folder == curBox then
						if not selectedMail then
							selectedMail = m
						end
						local isSel = (selectedMail == m)
						local mb = Instance.new("TextButton")
						mb.Size = UDim2.new(1, -12, 0, 50)
						mb.Position = UDim2.fromOffset(6, y)
						mb.BackgroundColor3 = isSel and Color3.fromRGB(214, 234, 255) or Color3.fromRGB(255, 255, 255)
						mb.BorderSizePixel = 0
						mb.Text = "  " .. m.subject .. "\n  От: " .. m.from
						mb.TextXAlignment = Enum.TextXAlignment.Left
						mb.TextTruncate = Enum.TextTruncate.AtEnd
						mb.TextColor3 = Color3.fromRGB(22, 32, 48)
						mb.Font = Enum.Font.SourceSansSemibold
						mb.TextSize = 13
						mb.Parent = listPane
						UIHelpers.addStroke(mb, Color3.fromRGB(220, 228, 240), 1)
						mb.Activated:Connect(function()
							selectedMail = m
							renderMail()
						end)
						y += 54
					end
				end
				listPane.CanvasSize = UDim2.fromOffset(0, y + 10)

				if selectedMail then
					local subj = Instance.new("TextLabel")
					subj.Size = UDim2.new(1, -20, 0, 44)
					subj.Position = UDim2.fromOffset(10, 8)
					subj.BackgroundTransparency = 1
					subj.TextWrapped = true
					subj.TextXAlignment = Enum.TextXAlignment.Left
					subj.Text = selectedMail.subject .. "\nОт: " .. selectedMail.from
					subj.TextColor3 = Color3.fromRGB(18, 48, 98)
					subj.Font = Enum.Font.SourceSansBold
					subj.TextSize = 15
					subj.Parent = viewPane

					local mBody = Instance.new("TextLabel")
					mBody.Size = UDim2.new(1, -20, 0, 190)
					mBody.Position = UDim2.fromOffset(10, 60)
					mBody.BackgroundTransparency = 1
					mBody.TextWrapped = true
					mBody.TextXAlignment = Enum.TextXAlignment.Left
					mBody.TextYAlignment = Enum.TextYAlignment.Top
					mBody.Text = selectedMail.body
					mBody.TextColor3 = Color3.fromRGB(32, 38, 48)
					mBody.Font = Enum.Font.SourceSans
					mBody.TextSize = 15
					mBody.Parent = viewPane

					if selectedMail.attachment then
						local attBtn = UIHelpers.createAeroButton(
							viewPane,
							"Вложение: " .. selectedMail.attachment,
							UDim2.new(1, -20, 0, 32),
							UDim2.new(0, 10, 1, -82),
							function()
								if selectedMail.isSpam then
									fs:spawnMalwareProcess("mail_worm.exe", "Сетевой червь из спам-вложения")
									SoundFX.playWarning()
								else
									fs:saveDocument(selectedMail.attachment, "Вложение из письма от " .. selectedMail.from .. ":\n" .. selectedMail.body)
									SoundFX.playSuccess()
								end
							end
						)
						attBtn.TextSize = 13
					end

					if selectedMail.folder ~= "spam" then
						UIHelpers.createAeroButton(viewPane, "В папку «Спам»", UDim2.fromOffset(132, 28), UDim2.new(0, 10, 1, -40), function()
							selectedMail.folder = "spam"
							selectedMail = nil
							renderMail()
						end).TextSize = 13
					end
				end
			end
			renderMail()

		-- 2. МЕССЕНДЖЕР QIP / ICQ & MSN (#34)
		elseif tabId == "icq" then
			local contacts = {
				{ name = "Катя_2010 [В сети]", uin = "482-910-312", history = { "Катя_2010: Привет! Слышал звук О-оу в аське? Как твоя новая Семёрка?" } },
				{ name = "Серёга_Сисадмин [В сети]", uin = "199-402-881", history = { "Серёга_Сисадмин: Здорово! Если нужны заказы на ремонт ПК — загляни в приложение Карьера!" } },
				{ name = "MaxGamer_NSK [Отошёл]", uin = "571-003-944", history = { "MaxGamer_NSK: Я в Сапёр на время прохожу турнир, не отвлекать." } },
			}
			local curC = contacts[1]

			local cList = Instance.new("Frame")
			cList.Size = UDim2.new(0, 230, 1, -16)
			cList.Position = UDim2.fromOffset(8, 8)
			cList.BackgroundColor3 = Color3.fromRGB(238, 248, 238)
			cList.BorderSizePixel = 0
			cList.Parent = body
			UIHelpers.addStroke(cList, Color3.fromRGB(168, 204, 168), 1)

			local chatLog = Instance.new("TextLabel")
			chatLog.Size = UDim2.new(1, -254, 1, -60)
			chatLog.Position = UDim2.fromOffset(246, 8)
			chatLog.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			chatLog.BorderSizePixel = 0
			chatLog.TextWrapped = true
			chatLog.TextXAlignment = Enum.TextXAlignment.Left
			chatLog.TextYAlignment = Enum.TextYAlignment.Top
			chatLog.TextColor3 = Color3.fromRGB(24, 34, 28)
			chatLog.Font = Enum.Font.SourceSans
			chatLog.TextSize = 15
			chatLog.Parent = body
			UIHelpers.addStroke(chatLog, Color3.fromRGB(186, 204, 186), 1)

			local function refreshChat()
				chatLog.Text = "  UIN " .. curC.uin .. " — " .. curC.name .. "\n  ----------------------------------------\n  " .. table.concat(curC.history, "\n  ")
			end

			for idx, c in ipairs(contacts) do
				local cb = UIHelpers.createAeroButton(cList, c.name, UDim2.new(1, -12, 0, 34), UDim2.fromOffset(6, 8 + (idx - 1) * 40), function()
					curC = c
					refreshChat()
				end)
				cb.TextSize = 13
			end

			local msgBox = Instance.new("TextBox")
			msgBox.Size = UDim2.new(1, -378, 0, 32)
			msgBox.Position = UDim2.new(0, 246, 1, -42)
			msgBox.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			msgBox.BorderSizePixel = 0
			msgBox.ClearTextOnFocus = false
			msgBox.Text = ""
			msgBox.PlaceholderText = "Введите сообщение ICQ..."
			msgBox.TextXAlignment = Enum.TextXAlignment.Left
			msgBox.TextColor3 = Color3.fromRGB(20, 24, 28)
			msgBox.Font = Enum.Font.SourceSans
			msgBox.TextSize = 15
			msgBox.Parent = body
			UIHelpers.addStroke(msgBox, Color3.fromRGB(148, 178, 154), 1)

			UIHelpers.createAeroButton(body, "Отправить", UDim2.fromOffset(116, 32), UDim2.new(1, -124, 1, -42), function()
				if #msgBox.Text == 0 then
					return
				end
				table.insert(curC.history, fs.username .. ": " .. msgBox.Text)
				msgBox.Text = ""
				refreshChat()
				local targetC = curC
				task.delay(0.45, function()
					SoundFX.playICQ()
					local replies = {
						"Ого, класс! А я сейчас слушаю радио в Windows Media Player 12!",
						"Принято! Кстати, не скачивай генераторы робуксов — там сидит Wana Decrypt0r!",
						"Супер! Поставь обои с рыбкой Бетта или Сияние Aero, выглядит как мечта.",
					}
					table.insert(targetC.history, string.match(targetC.name, "^[^%s]+") .. ": " .. replies[math.random(1, #replies)])
					if chatLog.Parent then
						refreshChat()
					end
				end)
			end)

			refreshChat()

		-- 3. ГОЛОСОВЫЕ ЗВОНКИ SKYPE 5.0 С ИМИТАЦИЕЙ ЗВУКА (#35)
		elseif tabId == "skype" then
			local skypeBg = Instance.new("Frame")
			skypeBg.Size = UDim2.new(1, -24, 1, -24)
			skypeBg.Position = UDim2.fromOffset(12, 12)
			skypeBg.BackgroundColor3 = Color3.fromRGB(18, 138, 208)
			skypeBg.BorderSizePixel = 0
			skypeBg.Parent = body
			UIHelpers.addCorner(skypeBg, 8)
			UIHelpers.addGradient(skypeBg, Color3.fromRGB(34, 168, 236), Color3.fromRGB(12, 102, 174), 90)

			local callStateLbl = Instance.new("TextLabel")
			callStateLbl.Size = UDim2.new(1, -40, 0, 68)
			callStateLbl.Position = UDim2.fromOffset(20, 24)
			callStateLbl.BackgroundTransparency = 1
			callStateLbl.Text = "Skype 5.0 для Windows 7\nАбонент: Echo / Sound Test Service (Проверка связи)"
			callStateLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
			callStateLbl.Font = Enum.Font.GothamBold
			callStateLbl.TextSize = 20
			callStateLbl.Parent = skypeBg

			local eqHolder = Instance.new("Frame")
			eqHolder.Size = UDim2.fromOffset(320, 110)
			eqHolder.Position = UDim2.new(0.5, -160, 0, 116)
			eqHolder.BackgroundColor3 = Color3.fromRGB(10, 58, 98)
			eqHolder.BorderSizePixel = 0
			eqHolder.Parent = skypeBg
			UIHelpers.addCorner(eqHolder, 6)

			local eqBars = {}
			for i = 1, 16 do
				local b = Instance.new("Frame")
				b.Size = UDim2.fromOffset(14, 18)
				b.Position = UDim2.fromOffset(12 + (i - 1) * 19, 86)
				b.BackgroundColor3 = Color3.fromRGB(108, 242, 148)
				b.BorderSizePixel = 0
				b.Parent = eqHolder
				UIHelpers.addCorner(b, 3)
				table.insert(eqBars, b)
			end

			local inCall = false
			local callSec = 0

			UIHelpers.createAeroButton(skypeBg, "Позвонить по Skype", UDim2.fromOffset(188, 38), UDim2.new(0.5, -198, 1, -68), function()
				if inCall then
					return
				end
				inCall = true
				callSec = 0
				SoundFX.playSkypeRing()
				callStateLbl.Text = "Соединение с абонентом Echo / Sound Test Service..."
				task.spawn(function()
					task.wait(0.6)
					while inCall and aliveToken == myToken and skypeBg.Parent do
						callSec += 1
						callStateLbl.Text = string.format("Идёт голосовой вызов Skype  •  %02d:%02d\n«Здравствуйте! Вы позвонили в службу проверки звука Skype.»", math.floor(callSec / 60), callSec % 60)
						for _, b in ipairs(eqBars) do
							local h = math.random(14, 88)
							b.Size = UDim2.fromOffset(14, h)
							b.Position = UDim2.fromOffset(b.Position.X.Offset, 98 - h)
						end
						SoundFX.playTone(320 + math.random(0, 220), 0.08, 0.08)
						task.wait(0.35)
					end
				end)
			end).Font = Enum.Font.SourceSansBold

			UIHelpers.createAeroButton(skypeBg, "Завершить звонок", UDim2.fromOffset(188, 38), UDim2.new(0.5, 10, 1, -68), function()
				inCall = false
				callStateLbl.Text = "Вызов завершён."
			end).Font = Enum.Font.SourceSansBold

		-- 4. WINDOWS MEDIA PLAYER 12 + ОНЛАЙН-РАДИО (#44)
		elseif tabId == "radio" then
			local wmp = Instance.new("Frame")
			wmp.Size = UDim2.new(1, -24, 1, -24)
			wmp.Position = UDim2.fromOffset(12, 12)
			wmp.BackgroundColor3 = Color3.fromRGB(16, 24, 40)
			wmp.BorderSizePixel = 0
			wmp.Parent = body
			UIHelpers.addCorner(wmp, 6)

			local nowPlaying = Instance.new("TextLabel")
			nowPlaying.Size = UDim2.new(1, -32, 0, 52)
			nowPlaying.Position = UDim2.fromOffset(16, 14)
			nowPlaying.BackgroundTransparency = 1
			nowPlaying.Text = "Проигрыватель Windows Media 12\nВыберите встроенную композицию или волну онлайн-радио:"
			nowPlaying.TextXAlignment = Enum.TextXAlignment.Left
			nowPlaying.TextColor3 = Color3.fromRGB(196, 228, 255)
			nowPlaying.Font = Enum.Font.SourceSansBold
			nowPlaying.TextSize = 18
			nowPlaying.Parent = wmp

			local visBars = {}
			for i = 1, 24 do
				local vb = Instance.new("Frame")
				vb.Size = UDim2.fromOffset(20, 24)
				vb.Position = UDim2.fromOffset(24 + (i - 1) * 27, 210)
				vb.BackgroundColor3 = Color3.fromRGB(58, 184, 255)
				vb.BorderSizePixel = 0
				vb.Parent = wmp
				table.insert(visBars, vb)
			end

			local playingStation: any = nil
			local stations = {
				{ name = "1. Ninja Tuna — Mr. Scruff (Образец музыки Windows 7)", notes = { 523, 659, 784, 659, 880, 784 } },
				{ name = "2. Онлайн-радио: Aero Lounge FM 104.2", notes = { 440, 554, 659, 880, 659, 554 } },
				{ name = "3. Онлайн-радио: Chiptune & Keygen 2010 FM", notes = { 587, 740, 880, 1174, 880, 740 } },
			}

			for idx, st in ipairs(stations) do
				UIHelpers.createAeroButton(wmp, st.name, UDim2.fromOffset(420, 32), UDim2.fromOffset(24, 252 + (idx - 1) * 38), function()
					playingStation = st
					nowPlaying.Text = "Сейчас играет: " .. st.name
				end).TextSize = 14
			end

			UIHelpers.createAeroButton(wmp, "Стоп", UDim2.fromOffset(120, 32), UDim2.fromOffset(462, 252), function()
				playingStation = nil
				nowPlaying.Text = "Воспроизведение остановлено."
			end)

			task.spawn(function()
				local step = 1
				while aliveToken == myToken and wmp.Parent do
					if playingStation then
						local freq = playingStation.notes[((step - 1) % #playingStation.notes) + 1]
						SoundFX.playTone(freq, 0.20, 0.12)
						step += 1
						for _, vb in ipairs(visBars) do
							local h = math.random(18, 120)
							vb.Size = UDim2.fromOffset(20, h)
							vb.Position = UDim2.fromOffset(vb.Position.X.Offset, 234 - h)
						end
					end
					task.wait(0.28)
				end
			end)

		-- 5. МЕНЕДЖЕР ЗАКАЧЕК / ТОРРЕНТ-КЛИЕНТ ULOADER 2.2 (#45)
		elseif tabId == "torrent" then
			local head = Instance.new("TextLabel")
			head.Size = UDim2.new(1, -32, 0, 44)
			head.Position = UDim2.fromOffset(16, 12)
			head.BackgroundTransparency = 1
			head.TextWrapped = true
			head.TextXAlignment = Enum.TextXAlignment.Left
			head.Text = "uLoader 2.2 — Менеджер торрент-раздач и пакетов\nПодключайте сидов и ускоряйте канал, чтобы быстро докачать образы без повреждения хеша!"
			head.TextColor3 = Color3.fromRGB(24, 58, 34)
			head.Font = Enum.Font.SourceSansBold
			head.TextSize = 16
			head.Parent = body

			local torrents = {
				{ name = "Ubuntu_10.10_Desktop_i386.iso (Легальный образ Linux)", pct = 0.35, seeds = 18, installer = nil },
				{ name = "Realtek_HD_Audio_WHQL_Win7.exe (Пакет драйверов)", pct = 0.55, seeds = 42, installer = "DriverPack" },
				{ name = "SubloxySerf_PC_Setup.exe (Зеркало раздачи)", pct = 0.40, seeds = 27, installer = "SubloxySerf" },
			}

			local y = 68
			for _, tr in ipairs(torrents) do
				local row = Instance.new("Frame")
				row.Size = UDim2.new(1, -32, 0, 74)
				row.Position = UDim2.fromOffset(16, y)
				row.BackgroundColor3 = Color3.fromRGB(244, 250, 246)
				row.BorderSizePixel = 0
				row.Parent = body
				UIHelpers.addCorner(row, 4)
				UIHelpers.addStroke(row, Color3.fromRGB(178, 208, 184), 1)

				local tl = Instance.new("TextLabel")
				tl.Size = UDim2.new(1, -180, 0, 24)
				tl.Position = UDim2.fromOffset(12, 8)
				tl.BackgroundTransparency = 1
				tl.Text = string.format("%s — Сидов: %d", tr.name, tr.seeds)
				tl.TextXAlignment = Enum.TextXAlignment.Left
				tl.TextColor3 = Color3.fromRGB(22, 42, 28)
				tl.Font = Enum.Font.SourceSansSemibold
				tl.TextSize = 15
				tl.Parent = row

				local _, fill = UIHelpers.createProgressBar(row, UDim2.new(1, -196, 0, 18), UDim2.fromOffset(12, 40), tr.pct)

				UIHelpers.createAeroButton(row, "Ускорить пиров (+25%)", UDim2.fromOffset(160, 32), UDim2.new(1, -172, 0.5, -16), function()
					tr.pct = math.min(1, tr.pct + 0.25)
					fill.Size = UDim2.fromScale(tr.pct, 1)
					SoundFX.playClick()
					if tr.pct >= 1 then
						tl.Text = tr.name .. " — [Раздаётся 100%]"
						if tr.installer then
							fs:addDownload(tr.installer)
						end
						fs:addXP(20)
						SoundFX.playSuccess()
					end
				end).TextSize = 13
				y += 84
			end

		-- 6. ЛОКАЛЬНАЯ СЕТЬ WORKGROUP И МУЛЬТИПЛЕЕРНЫЙ ОБМЕН ФАЙЛАМИ (#36, #94)
		elseif tabId == "lan" then
			local info = Instance.new("TextLabel")
			info.Size = UDim2.new(1, -32, 0, 46)
			info.Position = UDim2.fromOffset(16, 12)
			info.BackgroundTransparency = 1
			info.TextWrapped = true
			info.TextXAlignment = Enum.TextXAlignment.Left
			info.Text = "Сетевое окружение WORKGROUP (Протокол SMB / LAN)\nОбменивайтесь текстовыми документами с соседними ПК и реальными игроками на сервере Roblox!"
			info.TextColor3 = Color3.fromRGB(22, 46, 86)
			info.Font = Enum.Font.SourceSansBold
			info.TextSize = 16
			info.Parent = body

			local statusLan = Instance.new("TextLabel")
			statusLan.Size = UDim2.new(1, -32, 0, 26)
			statusLan.Position = UDim2.fromOffset(16, 62)
			statusLan.BackgroundTransparency = 1
			statusLan.Text = "Ваш IP: 192.168.1.42  |  Общих файлов в сети: " .. tostring(#fs.lanSharedFiles)
			statusLan.TextXAlignment = Enum.TextXAlignment.Left
			statusLan.TextColor3 = Color3.fromRGB(24, 118, 52)
			statusLan.Font = Enum.Font.SourceSansSemibold
			statusLan.TextSize = 14
			statusLan.Parent = body

			UIHelpers.createAeroButton(body, "Расшарить мой первый Документ в сеть сервера", UDim2.fromOffset(320, 32), UDim2.fromOffset(16, 94), function()
				local doc = fs.documents[1]
				if not doc then
					return
				end
				table.insert(fs.lanSharedFiles, 1, { from = fs.username, name = doc.name, content = doc.content })
				local remotes = ReplicatedStorage:FindFirstChild("Win7Remotes")
				local lanEv = remotes and remotes:FindFirstChild("LanShareFile")
				if lanEv and lanEv:IsA("RemoteEvent") then
					lanEv:FireServer(doc.name, doc.content)
				end
				SoundFX.playSuccess()
				switchTab("lan")
			end).TextSize = 13

			local list = Instance.new("ScrollingFrame")
			list.Size = UDim2.new(1, -32, 1, -152)
			list.Position = UDim2.fromOffset(16, 136)
			list.BackgroundColor3 = Color3.fromRGB(246, 249, 254)
			list.BorderSizePixel = 0
			list.ScrollBarThickness = 6
			list.Parent = body
			UIHelpers.addStroke(list, Color3.fromRGB(194, 208, 226), 1)

			local y = 8
			for _, sf in ipairs(fs.lanSharedFiles) do
				local r = Instance.new("Frame")
				r.Size = UDim2.new(1, -16, 0, 42)
				r.Position = UDim2.fromOffset(8, y)
				r.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				r.BorderSizePixel = 0
				r.Parent = list
				UIHelpers.addStroke(r, Color3.fromRGB(214, 224, 238), 1)

				local rl = Instance.new("TextLabel")
				rl.Size = UDim2.new(1, -180, 1, 0)
				rl.Position = UDim2.fromOffset(10, 0)
				rl.BackgroundTransparency = 1
				rl.Text = string.format("\\\\WORKGROUP\\%s\\%s", sf.from, sf.name)
				rl.TextXAlignment = Enum.TextXAlignment.Left
				rl.TextColor3 = Color3.fromRGB(24, 38, 62)
				rl.Font = Enum.Font.RobotoMono
				rl.TextSize = 13
				rl.Parent = r

				UIHelpers.createAeroButton(r, "Скопировать себе", UDim2.fromOffset(152, 28), UDim2.new(1, -162, 0.5, -14), function()
					fs:saveDocument("LAN_" .. sf.name, sf.content)
					statusLan.Text = "Файл LAN_" .. sf.name .. " сохранён в Мои документы!"
					SoundFX.playSuccess()
				end).TextSize = 13
				y += 48
			end
			list.CanvasSize = UDim2.fromOffset(0, y + 10)
		end
	end

	win.onClose = function()
		aliveToken += 1
	end
	win.switchTab = switchTab
	switchTab(initialTab or "mail")
	return win
end

return SocialAndNetApp
