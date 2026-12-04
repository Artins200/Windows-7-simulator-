--!nonstrict
-- Обозреватель игр Windows 7 (Games Explorer):
-- 1. Сапёр + Турнир на время (#46, #51)
-- 2. Пасьянс «Косынка» (#47)
-- 3. Пасьянс «Паук» (#48)
-- 4. Пинбол Space Cadet (#49)
-- 5. Интернет-шашки против ИИ (#50)
-- 6. Мини-игра «Почини разъёмы материнской платы» (#52)
-- 7. Мини-игра «Собери ПК из комплектующих» (#53)

local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local UIHelpers = require(script.Parent.Parent.UIHelpers)
local SoundFX = require(script.Parent.Parent.SoundFX)

local ClassicGamesApp = {}

local NUM_COLORS = {
	[1] = Color3.fromRGB(24, 92, 214),
	[2] = Color3.fromRGB(28, 138, 42),
	[3] = Color3.fromRGB(198, 32, 32),
	[4] = Color3.fromRGB(24, 34, 138),
	[5] = Color3.fromRGB(132, 24, 24),
	[6] = Color3.fromRGB(22, 138, 138),
	[7] = Color3.fromRGB(24, 24, 24),
	[8] = Color3.fromRGB(98, 98, 98),
}

function ClassicGamesApp.open(wm: any, fs: any, initialGame: string?)
	local existing = wm:getWindowByApp("classic_games")
	if existing then
		wm:focusWindow(existing.id)
		if initialGame and existing.selectGame then
			existing.selectGame(initialGame)
		end
		return existing
	end

	local win = wm:createWindow({
		id = "app_classic_games",
		appId = "classic_games",
		title = "Игры Windows 7 — Games Explorer",
		iconType = "games",
		width = 772,
		height = 496,
		processName = "GamesExplorer.exe",
	})

	local root = win.content
	root.BackgroundColor3 = Color3.fromRGB(236, 243, 252)

	local activeCleanup: (() -> ())? = nil
	local function stopActive()
		if activeCleanup then
			pcall(activeCleanup)
			activeCleanup = nil
		end
	end

	local topTabs = Instance.new("Frame")
	topTabs.Size = UDim2.new(1, 0, 0, 36)
	topTabs.BackgroundColor3 = Color3.fromRGB(218, 232, 248)
	topTabs.BorderSizePixel = 0
	topTabs.Parent = root
	UIHelpers.addGradient(topTabs, Color3.fromRGB(244, 249, 255), Color3.fromRGB(198, 218, 242), 90)
	UIHelpers.addStroke(topTabs, Color3.fromRGB(162, 182, 208), 1)

	local stage = Instance.new("Frame")
	stage.Size = UDim2.new(1, -20, 1, -48)
	stage.Position = UDim2.fromOffset(10, 42)
	stage.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	stage.BorderSizePixel = 0
	stage.ClipsDescendants = true
	stage.Parent = root
	UIHelpers.addCorner(stage, 4)
	UIHelpers.addStroke(stage, Color3.fromRGB(178, 194, 216), 1)

	local selectGame
	local gameTabs = {
		{ id = "minesweeper", label = "Сапёр + Турнир" },
		{ id = "solitaire", label = "Косынка" },
		{ id = "spider", label = "Паук" },
		{ id = "pinball", label = "Пинбол" },
		{ id = "checkers", label = "Шашки" },
		{ id = "cables", label = "Разъёмы ПК" },
		{ id = "buildpc", label = "Сборка ПК" },
	}
	local gx = 6
	for _, g in ipairs(gameTabs) do
		local b = UIHelpers.createAeroButton(topTabs, g.label, UDim2.fromOffset(104, 26), UDim2.fromOffset(gx, 5), function()
			selectGame(g.id)
		end)
		b.TextSize = 12
		gx += 108
	end

	selectGame = function(gameId: string)
		stopActive()
		for _, ch in ipairs(stage:GetChildren()) do
			if not ch:IsA("UICorner") and not ch:IsA("UIStroke") then
				ch:Destroy()
			end
		end

		-- 1. САПЁР WINDOWS 7 + ТУРНИР НА ВРЕМЯ (#46, #51)
		if gameId == "minesweeper" then
			stage.BackgroundColor3 = Color3.fromRGB(214, 228, 246)
			local rows, cols, minesCount = 9, 9, 10
			local grid = {}
			local flagMode = false
			local gameOver = false
			local startedAt = os.clock()
			local alive = true

			local infoLbl = Instance.new("TextLabel")
			infoLbl.Size = UDim2.new(1, -32, 0, 28)
			infoLbl.Position = UDim2.fromOffset(16, 10)
			infoLbl.BackgroundTransparency = 1
			infoLbl.TextXAlignment = Enum.TextXAlignment.Left
			infoLbl.TextColor3 = Color3.fromRGB(20, 42, 78)
			infoLbl.Font = Enum.Font.SourceSansBold
			infoLbl.TextSize = 16
			infoLbl.Parent = stage

			local board = Instance.new("Frame")
			board.Size = UDim2.fromOffset(cols * 34 + 8, rows * 34 + 8)
			board.Position = UDim2.fromOffset(24, 48)
			board.BackgroundColor3 = Color3.fromRGB(142, 166, 198)
			board.BorderSizePixel = 0
			board.Parent = stage
			UIHelpers.addCorner(board, 4)

			local tournamentCard = Instance.new("Frame")
			tournamentCard.Size = UDim2.fromOffset(340, 260)
			tournamentCard.Position = UDim2.fromOffset(370, 48)
			tournamentCard.BackgroundColor3 = Color3.fromRGB(246, 250, 255)
			tournamentCard.BorderSizePixel = 0
			tournamentCard.Parent = stage
			UIHelpers.addCorner(tournamentCard, 6)
			UIHelpers.addStroke(tournamentCard, Color3.fromRGB(174, 194, 222), 1)

			local tText = Instance.new("TextLabel")
			tText.Size = UDim2.new(1, -24, 0, 148)
			tText.Position = UDim2.fromOffset(12, 10)
			tText.BackgroundTransparency = 1
			tText.TextWrapped = true
			tText.TextXAlignment = Enum.TextXAlignment.Left
			tText.TextYAlignment = Enum.TextYAlignment.Top
			tText.TextColor3 = Color3.fromRGB(26, 40, 62)
			tText.Font = Enum.Font.SourceSans
			tText.TextSize = 15
			tText.Parent = tournamentCard

			local function refreshTourText()
				tText.Text = string.format(
					"Турнирная таблица Сапёра (9x9, 10 мин):\n"
						.. "1. Ваш лучший рекорд: %d сек.\n"
						.. "2. Alex_Aero (Мастер): 38 сек.\n"
						.. "3. SysAdmin_NSK: 52 сек.\n"
						.. "4. Dimon_2009: 84 сек.\n\n"
						.. "Совет: ПКМ или кнопка ниже ставит флажок [F].",
					fs.minesweeperBestSec or 999
				)
			end
			refreshTourText()

			local initBoard
			local modeBtn = UIHelpers.createAeroButton(tournamentCard, "Режим клика: Открыть клетку", UDim2.new(1, -24, 0, 32), UDim2.fromOffset(12, 168), nil)
			modeBtn.Activated:Connect(function()
				flagMode = not flagMode
				modeBtn.Text = flagMode and "Режим клика: Поставить Флажок [F]" or "Режим клика: Открыть клетку"
			end)

			UIHelpers.createAeroButton(tournamentCard, "Новая партия турнира", UDim2.new(1, -24, 0, 32), UDim2.fromOffset(12, 210), function()
				initBoard()
			end)

			local function countSafeUnopened(): number
				local left = 0
				for r = 1, rows do
					for c = 1, cols do
						if not grid[r][c].mine and not grid[r][c].open then
							left += 1
						end
					end
				end
				return left
			end

			local revealCell
			revealCell = function(r: number, c: number)
				local cell = grid[r] and grid[r][c]
				if not cell or cell.open or cell.flagged or gameOver then
					return
				end
				cell.open = true
				if cell.mine then
					gameOver = true
					cell.btn.BackgroundColor3 = Color3.fromRGB(214, 42, 42)
					cell.btn.Text = "*"
					cell.btn.TextColor3 = Color3.fromRGB(255, 255, 255)
					SoundFX.playCrash()
					infoLbl.Text = "Подрыв на мине! Нажмите «Новая партия турнира»."
					return
				end

				cell.btn.BackgroundColor3 = Color3.fromRGB(238, 244, 252)
				if cell.adj > 0 then
					cell.btn.Text = tostring(cell.adj)
					cell.btn.TextColor3 = NUM_COLORS[cell.adj] or Color3.fromRGB(20, 20, 20)
				else
					cell.btn.Text = ""
					for dr = -1, 1 do
						for dc = -1, 1 do
							if dr ~= 0 or dc ~= 0 then
								revealCell(r + dr, c + dc)
							end
						end
					end
				end

				if countSafeUnopened() == 0 and not gameOver then
					gameOver = true
					local elapsed = math.max(1, math.floor(os.clock() - startedAt))
					if elapsed < (fs.minesweeperBestSec or 999) then
						fs.minesweeperBestSec = elapsed
					end
					fs:unlockAchievement("minesweeper_win")
					fs:completeDailyQuest("dq_mine")
					fs:addMoney(90)
					SoundFX.playSuccess()
					infoLbl.Text = "ПОБЕДА! Поле разминировано за " .. tostring(elapsed) .. " сек. (+90 руб.)"
					refreshTourText()
				end
			end

			initBoard = function()
				for _, ch in ipairs(board:GetChildren()) do
					if not ch:IsA("UICorner") then
						ch:Destroy()
					end
				end
				grid = {}
				gameOver = false
				startedAt = os.clock()
				infoLbl.Text = "Сапёр Windows 7 — Время: 0 сек. | Мин: 10"

				for r = 1, rows do
					grid[r] = {}
					for c = 1, cols do
						local b = Instance.new("TextButton")
						b.Size = UDim2.fromOffset(32, 32)
						b.Position = UDim2.fromOffset(4 + (c - 1) * 34, 4 + (r - 1) * 34)
						b.BackgroundColor3 = Color3.fromRGB(168, 198, 238)
						b.BorderSizePixel = 0
						b.Text = ""
						b.Font = Enum.Font.GothamBold
						b.TextSize = 15
						b.Parent = board
						UIHelpers.addCorner(b, 3)
						UIHelpers.addStroke(b, Color3.fromRGB(112, 140, 178), 1)
						grid[r][c] = { mine = false, open = false, flagged = false, adj = 0, btn = b }

						b.Activated:Connect(function()
							if gameOver then
								return
							end
							local cl = grid[r][c]
							if flagMode then
								if not cl.open then
									cl.flagged = not cl.flagged
									cl.btn.Text = cl.flagged and "F" or ""
									cl.btn.TextColor3 = Color3.fromRGB(196, 28, 28)
									SoundFX.playClick()
								end
							else
								SoundFX.playClick()
								revealCell(r, c)
							end
						end)

						b.MouseButton2Click:Connect(function()
							if gameOver or grid[r][c].open then
								return
							end
							local cl = grid[r][c]
							cl.flagged = not cl.flagged
							cl.btn.Text = cl.flagged and "F" or ""
							cl.btn.TextColor3 = Color3.fromRGB(196, 28, 28)
						end)
					end
				end

				local placed = 0
				while placed < minesCount do
					local mr, mc = math.random(1, rows), math.random(1, cols)
					if not grid[mr][mc].mine then
						grid[mr][mc].mine = true
						placed += 1
					end
				end
				for r = 1, rows do
					for c = 1, cols do
						local cnt = 0
						for dr = -1, 1 do
							for dc = -1, 1 do
								if grid[r + dr] and grid[r + dr][c + dc] and grid[r + dr][c + dc].mine then
									cnt += 1
								end
							end
						end
						grid[r][c].adj = cnt
					end
				end
			end

			initBoard()
			task.spawn(function()
				while alive and stage.Parent do
					if not gameOver then
						infoLbl.Text = string.format("Сапёр Windows 7 — Время турнира: %d сек. | Мин: 10", math.floor(os.clock() - startedAt))
					end
					task.wait(0.5)
				end
			end)
			activeCleanup = function()
				alive = false
			end

		-- 2. ПАСЬЯНС «КОСЫНКА» (#47)
		elseif gameId == "solitaire" then
			stage.BackgroundColor3 = Color3.fromRGB(24, 112, 54)
			local suits = {
				{ code = "П", red = false },
				{ code = "Ч", red = true },
				{ code = "Б", red = true },
				{ code = "Т", red = false },
			}
			local ranks = { "A", "2", "3", "4", "5", "6", "7", "8", "9", "10", "J", "Q", "K" }
			local deck = {}
			for _, s in ipairs(suits) do
				for rIdx, rName in ipairs(ranks) do
					table.insert(deck, { rank = rIdx, label = rName .. s.code, suit = s.code, red = s.red })
				end
			end
			for i = #deck, 2, -1 do
				local j = math.random(1, i)
				deck[i], deck[j] = deck[j], deck[i]
			end

			local foundations = { ["П"] = 0, ["Ч"] = 0, ["Б"] = 0, ["Т"] = 0 }
			local cols = { {}, {}, {}, {}, {}, {}, {} }
			for c = 1, 7 do
				for k = 1, c do
					table.insert(cols[c], table.remove(deck))
				end
			end
			local waste = {}
			local selectedCard: any = nil -- { src = "waste" | colIdx, card = ... }

			local boardHolder = Instance.new("Frame")
			boardHolder.Size = UDim2.new(1, -24, 1, -54)
			boardHolder.Position = UDim2.fromOffset(12, 44)
			boardHolder.BackgroundTransparency = 1
			boardHolder.Parent = stage

			local statusSol = Instance.new("TextLabel")
			statusSol.Size = UDim2.new(1, -260, 0, 30)
			statusSol.Position = UDim2.fromOffset(14, 8)
			statusSol.BackgroundTransparency = 1
			statusSol.Text = "Пасьянс «Косынка» — Соберите тузы и масти от A до K в дом!"
			statusSol.TextXAlignment = Enum.TextXAlignment.Left
			statusSol.TextColor3 = Color3.fromRGB(238, 255, 242)
			statusSol.Font = Enum.Font.SourceSansBold
			statusSol.TextSize = 16
			statusSol.Parent = stage

			local renderSol
			UIHelpers.createAeroButton(stage, "Сдать из колоды", UDim2.fromOffset(132, 28), UDim2.new(1, -248, 0, 8), function()
				if #deck > 0 then
					table.insert(waste, table.remove(deck))
				else
					while #waste > 0 do
						table.insert(deck, table.remove(waste))
					end
				end
				selectedCard = nil
				SoundFX.playClick()
				renderSol()
			end).TextSize = 13

			UIHelpers.createAeroButton(stage, "Новая раздача", UDim2.fromOffset(104, 28), UDim2.new(1, -110, 0, 8), function()
				selectGame("solitaire")
			end).TextSize = 13

			renderSol = function()
				for _, ch in ipairs(boardHolder:GetChildren()) do
					ch:Destroy()
				end

				-- Открытая карта прикупа и 4 дома мастей
				local topW = waste[#waste]
				local wBtn = Instance.new("TextButton")
				wBtn.Size = UDim2.fromOffset(72, 48)
				wBtn.Position = UDim2.fromOffset(4, 0)
				wBtn.BackgroundColor3 = topW and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(18, 86, 42)
				wBtn.BorderSizePixel = 0
				wBtn.Text = topW and ("Прикуп\n" .. topW.label) or ("Колода: " .. tostring(#deck))
				wBtn.TextColor3 = (topW and topW.red) and Color3.fromRGB(198, 24, 24) or Color3.fromRGB(22, 28, 36)
				wBtn.Font = Enum.Font.GothamBold
				wBtn.TextSize = 13
				wBtn.Parent = boardHolder
				UIHelpers.addCorner(wBtn, 4)
				wBtn.Activated:Connect(function()
					if topW then
						selectedCard = { src = "waste", card = topW }
						renderSol()
					end
				end)

				local fIdx = 0
				for _, s in ipairs(suits) do
					local curRank = foundations[s.code]
					local fb = Instance.new("TextButton")
					fb.Size = UDim2.fromOffset(78, 48)
					fb.Position = UDim2.fromOffset(360 + fIdx * 88, 0)
					fb.BackgroundColor3 = Color3.fromRGB(232, 244, 236)
					fb.BorderSizePixel = 0
					fb.Text = "Дом " .. s.code .. "\n" .. (curRank > 0 and (ranks[curRank] .. s.code) or "[Пусто]")
					fb.TextColor3 = s.red and Color3.fromRGB(198, 24, 24) or Color3.fromRGB(20, 28, 34)
					fb.Font = Enum.Font.GothamBold
					fb.TextSize = 13
					fb.Parent = boardHolder
					UIHelpers.addCorner(fb, 4)
					fb.Activated:Connect(function()
						if selectedCard and selectedCard.card.suit == s.code and selectedCard.card.rank == foundations[s.code] + 1 then
							foundations[s.code] += 1
							if selectedCard.src == "waste" then
								table.remove(waste)
							else
								table.remove(cols[selectedCard.src])
							end
							selectedCard = nil
							SoundFX.playCoin()
							if foundations["П"] == 13 and foundations["Ч"] == 13 and foundations["Б"] == 13 and foundations["Т"] == 13 then
								fs.solitaireWins += 1
								fs:addMoney(120)
								statusSol.Text = "ПОБЕДА В КОСЫНКЕ! (+120 руб.)"
							end
							renderSol()
						end
					end)
					fIdx += 1
				end

				-- 7 игровых столбцов
				for c = 1, 7 do
					local col = cols[c]
					local cx = 4 + (c - 1) * 102
					if #col == 0 then
						local emptySlot = Instance.new("TextButton")
						emptySlot.Size = UDim2.fromOffset(88, 44)
						emptySlot.Position = UDim2.fromOffset(cx, 64)
						emptySlot.BackgroundColor3 = Color3.fromRGB(18, 92, 44)
						emptySlot.BorderSizePixel = 0
						emptySlot.Text = "[K]"
						emptySlot.TextColor3 = Color3.fromRGB(156, 214, 172)
						emptySlot.Font = Enum.Font.SourceSansBold
						emptySlot.TextSize = 14
						emptySlot.Parent = boardHolder
						UIHelpers.addCorner(emptySlot, 4)
						emptySlot.Activated:Connect(function()
							if selectedCard then
								table.insert(col, selectedCard.card)
								if selectedCard.src == "waste" then
									table.remove(waste)
								else
									table.remove(cols[selectedCard.src])
								end
								selectedCard = nil
								renderSol()
							end
						end)
					else
						for k, card in ipairs(col) do
							local isTop = (k == #col)
							local isSel = (selectedCard and selectedCard.card == card)
							local cb = Instance.new("TextButton")
							cb.Size = UDim2.fromOffset(88, 34)
							cb.Position = UDim2.fromOffset(cx, 64 + (k - 1) * 26)
							cb.BackgroundColor3 = isSel and Color3.fromRGB(255, 242, 174) or Color3.fromRGB(255, 255, 255)
							cb.BorderSizePixel = 0
							cb.Text = card.label
							cb.TextColor3 = card.red and Color3.fromRGB(198, 24, 24) or Color3.fromRGB(20, 26, 34)
							cb.Font = Enum.Font.GothamBold
							cb.TextSize = 14
							cb.Parent = boardHolder
							UIHelpers.addCorner(cb, 4)
							UIHelpers.addStroke(cb, Color3.fromRGB(168, 178, 190), 1)
							if isTop then
								cb.Activated:Connect(function()
									if selectedCard and selectedCard.src ~= c then
										if selectedCard.card.red ~= card.red and selectedCard.card.rank == card.rank - 1 then
											table.insert(col, selectedCard.card)
											if selectedCard.src == "waste" then
												table.remove(waste)
											else
												table.remove(cols[selectedCard.src])
											end
											selectedCard = nil
											SoundFX.playClick()
											renderSol()
											return
										end
									end
									selectedCard = { src = c, card = card }
									renderSol()
								end)
							end
						end
					end
				end
			end
			renderSol()

		-- 3. ПАСЬЯНС «ПАУК» (1 МАСТЬ — ПИКИ, #48)
		elseif gameId == "spider" then
			stage.BackgroundColor3 = Color3.fromRGB(20, 86, 62)
			local ranks = { "A", "2", "3", "4", "5", "6", "7", "8", "9", "10", "J", "Q", "K" }
			local stock = {}
			for set = 1, 4 do
				for rIdx, rName in ipairs(ranks) do
					table.insert(stock, { rank = rIdx, label = rName .. "П" })
				end
			end
			for i = #stock, 2, -1 do
				local j = math.random(1, i)
				stock[i], stock[j] = stock[j], stock[i]
			end

			local cols = { {}, {}, {}, {}, {}, {}, {}, {} }
			for c = 1, 8 do
				for _ = 1, 4 do
					table.insert(cols[c], table.remove(stock))
				end
			end
			local selectedCol: number? = nil
			local clearedSets = 0

			local hdr = Instance.new("TextLabel")
			hdr.Size = UDim2.new(1, -240, 0, 30)
			hdr.Position = UDim2.fromOffset(14, 8)
			hdr.BackgroundTransparency = 1
			hdr.Text = "Пасьянс «Паук» (1 масть) — Собирайте убывающие цепочки от K до A!"
			hdr.TextXAlignment = Enum.TextXAlignment.Left
			hdr.TextColor3 = Color3.fromRGB(236, 255, 244)
			hdr.Font = Enum.Font.SourceSansBold
			hdr.TextSize = 16
			hdr.Parent = stage

			local area = Instance.new("Frame")
			area.Size = UDim2.new(1, -24, 1, -52)
			area.Position = UDim2.fromOffset(12, 42)
			area.BackgroundTransparency = 1
			area.Parent = stage

			local renderSpider
			UIHelpers.createAeroButton(stage, "Сдать ряд (" .. tostring(#stock) .. ")", UDim2.fromOffset(146, 28), UDim2.new(1, -160, 0, 8), function()
				for c = 1, 8 do
					if #stock > 0 then
						table.insert(cols[c], table.remove(stock))
					end
				end
				selectedCol = nil
				renderSpider()
			end).TextSize = 13

			renderSpider = function()
				for _, ch in ipairs(area:GetChildren()) do
					ch:Destroy()
				end
				for c = 1, 8 do
					local col = cols[c]
					local cx = 4 + (c - 1) * 90
					if #col == 0 then
						local emp = UIHelpers.createAeroButton(area, "[Пусто]", UDim2.fromOffset(80, 34), UDim2.fromOffset(cx, 6), function()
							if selectedCol and #cols[selectedCol] > 0 then
								table.insert(col, table.remove(cols[selectedCol]))
								selectedCol = nil
								renderSpider()
							end
						end)
						emp.TextSize = 12
					else
						for k, card in ipairs(col) do
							local isTop = (k == #col)
							local b = Instance.new("TextButton")
							b.Size = UDim2.fromOffset(80, 30)
							b.Position = UDim2.fromOffset(cx, 6 + (k - 1) * 24)
							b.BackgroundColor3 = (selectedCol == c and isTop) and Color3.fromRGB(255, 240, 168) or Color3.fromRGB(255, 255, 255)
							b.BorderSizePixel = 0
							b.Text = card.label
							b.TextColor3 = Color3.fromRGB(20, 26, 36)
							b.Font = Enum.Font.GothamBold
							b.TextSize = 13
							b.Parent = area
							UIHelpers.addCorner(b, 4)
							UIHelpers.addStroke(b, Color3.fromRGB(168, 178, 190), 1)
							if isTop then
								b.Activated:Connect(function()
									if selectedCol and selectedCol ~= c then
										local moving = cols[selectedCol][#cols[selectedCol]]
										if moving and moving.rank == card.rank - 1 then
											table.insert(col, table.remove(cols[selectedCol]))
											selectedCol = nil
											SoundFX.playClick()
											if #col >= 13 then
												clearedSets += 1
												hdr.Text = "Пасьянс «Паук» — Собрано мастей: " .. tostring(clearedSets)
											end
											renderSpider()
											return
										end
									end
									selectedCol = c
									renderSpider()
								end)
							end
						end
					end
				end
			end
			renderSpider()

		-- 4. ПИНБОЛ SPACE CADET (#49)
		elseif gameId == "pinball" then
			stage.BackgroundColor3 = Color3.fromRGB(14, 18, 42)
			local score = 0
			local ballPos = Vector2.new(360, 120)
			local ballVel = Vector2.new(150, -180)
			local leftUp, rightUp = false, false

			local hud = Instance.new("TextLabel")
			hud.Size = UDim2.new(1, -24, 0, 28)
			hud.Position = UDim2.fromOffset(12, 8)
			hud.BackgroundTransparency = 1
			hud.Text = "3D Pinball Space Cadet — Счёт: 0  |  Управление лапками: Z / M или кнопки внизу"
			hud.TextXAlignment = Enum.TextXAlignment.Left
			hud.TextColor3 = Color3.fromRGB(128, 214, 255)
			hud.Font = Enum.Font.GothamBold
			hud.TextSize = 15
			hud.Parent = stage

			local tableBox = Instance.new("Frame")
			tableBox.Size = UDim2.fromOffset(420, 340)
			tableBox.Position = UDim2.fromOffset(160, 42)
			tableBox.BackgroundColor3 = Color3.fromRGB(22, 28, 66)
			tableBox.BorderSizePixel = 0
			tableBox.ClipsDescendants = true
			tableBox.Parent = stage
			UIHelpers.addCorner(tableBox, 8)
			UIHelpers.addStroke(tableBox, Color3.fromRGB(92, 168, 255), 2)

			local bumpers = {
				{ x = 130, y = 90, r = 24, pts = 150, col = Color3.fromRGB(246, 84, 118) },
				{ x = 260, y = 80, r = 24, pts = 250, col = Color3.fromRGB(255, 198, 52) },
				{ x = 195, y = 155, r = 22, pts = 200, col = Color3.fromRGB(68, 224, 168) },
			}
			for _, bm in ipairs(bumpers) do
				local bf = Instance.new("Frame")
				bf.Size = UDim2.fromOffset(bm.r * 2, bm.r * 2)
				bf.Position = UDim2.fromOffset(bm.x - bm.r, bm.y - bm.r)
				bf.BackgroundColor3 = bm.col
				bf.BorderSizePixel = 0
				bf.Parent = tableBox
				UIHelpers.addCorner(bf, 999)
				UIHelpers.addStroke(bf, Color3.fromRGB(255, 255, 255), 2)
			end

			local flipL = Instance.new("Frame")
			flipL.Size = UDim2.fromOffset(88, 14)
			flipL.Position = UDim2.fromOffset(105, 304)
			flipL.BackgroundColor3 = Color3.fromRGB(255, 214, 68)
			flipL.BorderSizePixel = 0
			flipL.Parent = tableBox
			UIHelpers.addCorner(flipL, 6)

			local flipR = Instance.new("Frame")
			flipR.Size = UDim2.fromOffset(88, 14)
			flipR.Position = UDim2.fromOffset(225, 304)
			flipR.BackgroundColor3 = Color3.fromRGB(255, 214, 68)
			flipR.BorderSizePixel = 0
			flipR.Parent = tableBox
			UIHelpers.addCorner(flipR, 6)

			local ball = Instance.new("Frame")
			ball.Size = UDim2.fromOffset(16, 16)
			ball.BackgroundColor3 = Color3.fromRGB(232, 240, 255)
			ball.BorderSizePixel = 0
			ball.Parent = tableBox
			UIHelpers.addCorner(ball, 999)

			UIHelpers.createAeroButton(stage, "Левая лапка (Z)", UDim2.fromOffset(132, 34), UDim2.fromOffset(16, 330), function()
				leftUp = true
				flipL.Rotation = -24
				if ballPos.Y > 265 and ballPos.X < 215 then
					ballVel = Vector2.new(math.random(80, 190), -310)
					SoundFX.playJump()
				end
				task.delay(0.14, function()
					leftUp = false
					if flipL.Parent then flipL.Rotation = 12 end
				end)
			end)

			UIHelpers.createAeroButton(stage, "Правая лапка (M)", UDim2.fromOffset(138, 34), UDim2.fromOffset(600, 330), function()
				rightUp = true
				flipR.Rotation = 24
				if ballPos.Y > 265 and ballPos.X >= 195 then
					ballVel = Vector2.new(-math.random(80, 190), -310)
					SoundFX.playJump()
				end
				task.delay(0.14, function()
					rightUp = false
					if flipR.Parent then flipR.Rotation = -12 end
				end)
			end)

			local keyConn = UserInputService.InputBegan:Connect(function(inp, gp)
				if gp then return end
				if inp.KeyCode == Enum.KeyCode.Z or inp.KeyCode == Enum.KeyCode.Left then
					ballVel = Vector2.new(140, -300)
				elseif inp.KeyCode == Enum.KeyCode.M or inp.KeyCode == Enum.KeyCode.Right then
					ballVel = Vector2.new(-140, -300)
				end
			end)

			local rsConn = RunService.RenderStepped:Connect(function(dt)
				if not tableBox.Parent then
					stopActive()
					return
				end
				local sDt = math.min(dt, 0.04)
				ballVel += Vector2.new(0, 260 * sDt)
				ballPos += ballVel * sDt

				if ballPos.X < 10 then
					ballPos = Vector2.new(10, ballPos.Y)
					ballVel = Vector2.new(math.abs(ballVel.X), ballVel.Y)
				elseif ballPos.X > 394 then
					ballPos = Vector2.new(394, ballPos.Y)
					ballVel = Vector2.new(-math.abs(ballVel.X), ballVel.Y)
				end
				if ballPos.Y < 10 then
					ballPos = Vector2.new(ballPos.X, 10)
					ballVel = Vector2.new(ballVel.X, math.abs(ballVel.Y))
				end

				for _, bm in ipairs(bumpers) do
					local diff = (ballPos + Vector2.new(8, 8)) - Vector2.new(bm.x, bm.y)
					if diff.Magnitude < bm.r + 8 then
						ballVel = diff.Unit * 270
						score += bm.pts
						if score > fs.pinballBest then
							fs.pinballBest = score
						end
						hud.Text = string.format("3D Pinball Space Cadet — Счёт: %d  |  Рекорд: %d", score, fs.pinballBest)
						SoundFX.playCoin()
					end
				end

				if ballPos.Y > 292 and ballPos.Y < 318 and ballPos.X > 98 and ballPos.X < 318 then
					ballPos = Vector2.new(ballPos.X, 290)
					ballVel = Vector2.new(ballVel.X + math.random(-45, 45), -math.max(220, math.abs(ballVel.Y) * 0.95))
					SoundFX.playClick()
				elseif ballPos.Y > 345 then
					ballPos = Vector2.new(205, 40)
					ballVel = Vector2.new(math.random(-140, 140), 90)
				end
				ball.Position = UDim2.fromOffset(ballPos.X, ballPos.Y)
			end)

			activeCleanup = function()
				keyConn:Disconnect()
				rsConn:Disconnect()
			end

		-- 5. ИНТЕРНЕТ-ШАШКИ WINDOWS 7 ПРОТИВ ИИ (#50)
		elseif gameId == "checkers" then
			stage.BackgroundColor3 = Color3.fromRGB(238, 232, 220)
			local boardState = {}
			for r = 1, 8 do
				boardState[r] = {}
				for c = 1, 8 do
					if (r + c) % 2 == 1 then
						if r <= 3 then
							boardState[r][c] = "ai"
						elseif r >= 6 then
							boardState[r][c] = "p"
						end
					end
				end
			end
			local sel: any = nil

			local statusChk = Instance.new("TextLabel")
			statusChk.Size = UDim2.new(1, -24, 0, 28)
			statusChk.Position = UDim2.fromOffset(12, 8)
			statusChk.BackgroundTransparency = 1
			statusChk.Text = "Интернет-шашки Windows 7 — Ваш ход (Белые фишки снизу)"
			statusChk.TextXAlignment = Enum.TextXAlignment.Left
			statusChk.TextColor3 = Color3.fromRGB(54, 36, 20)
			statusChk.Font = Enum.Font.SourceSansBold
			statusChk.TextSize = 16
			statusChk.Parent = stage

			local gridFrame = Instance.new("Frame")
			gridFrame.Size = UDim2.fromOffset(336, 336)
			gridFrame.Position = UDim2.fromOffset(200, 44)
			gridFrame.BackgroundColor3 = Color3.fromRGB(88, 56, 32)
			gridFrame.BorderSizePixel = 0
			gridFrame.Parent = stage
			UIHelpers.addStroke(gridFrame, Color3.fromRGB(62, 38, 20), 3)

			local renderChk
			local function aiTurn()
				for r = 1, 7 do
					for c = 1, 8 do
						if boardState[r][c] == "ai" then
							for _, dc in ipairs({ -1, 1 }) do
								if boardState[r + 1] and c + dc >= 1 and c + dc <= 8 and boardState[r + 1][c + dc] == nil then
									boardState[r + 1][c + dc] = "ai"
									boardState[r][c] = nil
									renderChk()
									return
								elseif
									boardState[r + 2]
									and c + dc * 2 >= 1
									and c + dc * 2 <= 8
									and boardState[r + 1][c + dc] == "p"
									and boardState[r + 2][c + dc * 2] == nil
								then
									boardState[r + 2][c + dc * 2] = "ai"
									boardState[r + 1][c + dc] = nil
									boardState[r][c] = nil
									renderChk()
									return
								end
							end
						end
					end
				end
				statusChk.Text = "ПОБЕДА! У соперника закончились ходы!"
				fs:addMoney(80)
				SoundFX.playSuccess()
			end

			renderChk = function()
				for _, ch in ipairs(gridFrame:GetChildren()) do
					if not ch:IsA("UIStroke") then
						ch:Destroy()
					end
				end
				for r = 1, 8 do
					for c = 1, 8 do
						local dark = ((r + c) % 2 == 1)
						local sq = Instance.new("TextButton")
						sq.Size = UDim2.fromOffset(42, 42)
						sq.Position = UDim2.fromOffset((c - 1) * 42, (r - 1) * 42)
						sq.BackgroundColor3 = dark and Color3.fromRGB(122, 78, 44) or Color3.fromRGB(238, 222, 192)
						sq.BorderSizePixel = 0
						sq.Text = ""
						sq.Parent = gridFrame

						local piece = boardState[r][c]
						if piece then
							local pf = Instance.new("Frame")
							pf.Size = UDim2.fromOffset(30, 30)
							pf.Position = UDim2.fromScale(0.5, 0.5)
							pf.AnchorPoint = Vector2.new(0.5, 0.5)
							pf.BackgroundColor3 = (piece == "p") and Color3.fromRGB(246, 246, 250) or Color3.fromRGB(36, 38, 44)
							pf.BorderSizePixel = 0
							pf.Parent = sq
							UIHelpers.addCorner(pf, 999)
							if sel and sel.r == r and sel.c == c then
								UIHelpers.addStroke(pf, Color3.fromRGB(58, 198, 255), 3)
							end
						end

						sq.Activated:Connect(function()
							if piece == "p" then
								sel = { r = r, c = c }
								renderChk()
							elseif sel and piece == nil and dark then
								local dr = r - sel.r
								local dc = math.abs(c - sel.c)
								if dr == -1 and dc == 1 then
									boardState[r][c] = "p"
									boardState[sel.r][sel.c] = nil
									sel = nil
									SoundFX.playClick()
									renderChk()
									task.delay(0.2, aiTurn)
								elseif dr == -2 and dc == 2 then
									local mr, mc = (r + sel.r) / 2, (c + sel.c) / 2
									if boardState[mr][mc] == "ai" then
										boardState[r][c] = "p"
										boardState[mr][mc] = nil
										boardState[sel.r][sel.c] = nil
										sel = nil
										SoundFX.playCoin()
										renderChk()
										task.delay(0.2, aiTurn)
									end
								end
							end
						end)
					end
				end
			end
			renderChk()

		-- 6. МИНИ-ИГРА «ПОЧИНИ РАЗЪЁМЫ ПК» (#52)
		elseif gameId == "cables" then
			stage.BackgroundColor3 = Color3.fromRGB(26, 44, 34)
			local pairsSpec = {
				{ id = "atx24", cable = "Шлейф 24-pin ATX (Питание платы)", socket = "Гнездо ATX_PWR1 на краю платы", done = false },
				{ id = "cpu8", cable = "Кабель 8-pin EPS (Питание ЦП)", socket = "Разъём CPU_12V возле сокета", done = false },
				{ id = "sata", cable = "Красный шлейф SATA III (Диск)", socket = "Порт SATA3_0 у южного моста", done = false },
				{ id = "pcie", cable = "Кабель 6-pin PCI-E (Видеокарта)", socket = "Разъём питания Radeon HD 5770", done = false },
			}
			local pickedCable: string? = nil

			local title = Instance.new("TextLabel")
			title.Size = UDim2.new(1, -32, 0, 44)
			title.Position = UDim2.fromOffset(16, 10)
			title.BackgroundTransparency = 1
			title.TextWrapped = true
			title.TextXAlignment = Enum.TextXAlignment.Left
			title.Text = "Мини-игра техника: Подключите все 4 кабеля блока питания и диска к нужным разъёмам материнской платы!"
			title.TextColor3 = Color3.fromRGB(186, 255, 204)
			title.Font = Enum.Font.SourceSansBold
			title.TextSize = 16
			title.Parent = stage

			local renderCables
			renderCables = function()
				for _, ch in ipairs(stage:GetChildren()) do
					if ch ~= title and not ch:IsA("UICorner") and not ch:IsA("UIStroke") then
						ch:Destroy()
					end
				end
				local allDone = true
				for idx, p in ipairs(pairsSpec) do
					if not p.done then
						allDone = false
					end
					local cb = UIHelpers.createAeroButton(
						stage,
						(p.done and "[ПОДКЛЮЧЕН] " or "") .. p.cable,
						UDim2.fromOffset(320, 46),
						UDim2.fromOffset(24, 72 + (idx - 1) * 62),
						function()
							if not p.done then
								pickedCable = p.id
								SoundFX.playClick()
								renderCables()
							end
						end
					)
					if pickedCable == p.id then
						cb.BackgroundColor3 = Color3.fromRGB(255, 240, 174)
					end

					local sb = UIHelpers.createAeroButton(
						stage,
						p.socket,
						UDim2.fromOffset(320, 46),
						UDim2.fromOffset(396, 72 + (idx - 1) * 62),
						function()
							if pickedCable == p.id and not p.done then
								p.done = true
								pickedCable = nil
								SoundFX.playCoin()
								renderCables()
							elseif pickedCable then
								SoundFX.playError()
							end
						end
					)
					if p.done then
						sb.Text = "[OK] " .. p.socket
					end
				end
				if allDone then
					fs:addMoney(110)
					fs:addXP(40)
					title.Text = "ОТЛИЧНАЯ РАБОТА! Все разъёмы материнской платы подключены верно (+110 руб. и +40 XP)!"
					SoundFX.playSuccess()
				end
			end
			renderCables()

		-- 7. МИНИ-ИГРА «СОБЕРИ ПК ИЗ КОМПЛЕКТУЮЩИХ» (#53)
		elseif gameId == "buildpc" then
			stage.BackgroundColor3 = Color3.fromRGB(238, 244, 252)
			local steps = {
				"1. Установить процессор Intel Core 2 Quad Q9550 в сокет LGA775",
				"2. Нанести термопасту и закрепить башенный кулер CPU FAN",
				"3. Вставить две планки памяти 4 ГБ DDR3-1333 в двухканальный режим",
				"4. Установить видеокарту ATI Radeon HD 5770 1 ГБ в слот PCI-E x16",
				"5. Закрепить блок питания 500 Вт, жёсткий диск 500 ГБ и пройти POST BIOS",
			}
			local curStep = 1

			local info = Instance.new("TextLabel")
			info.Size = UDim2.new(1, -32, 0, 52)
			info.Position = UDim2.fromOffset(16, 12)
			info.BackgroundTransparency = 1
			info.TextWrapped = true
			info.TextXAlignment = Enum.TextXAlignment.Left
			info.Text = "Стенд сборки системного блока 2010 года\nУстанавливайте комплектующие строго в правильном технологическом порядке!"
			info.TextColor3 = Color3.fromRGB(20, 44, 84)
			info.Font = Enum.Font.SourceSansBold
			info.TextSize = 16
			info.Parent = stage

			local casePreview = Instance.new("TextLabel")
			casePreview.Size = UDim2.fromOffset(270, 270)
			casePreview.Position = UDim2.fromOffset(456, 76)
			casePreview.BackgroundColor3 = Color3.fromRGB(24, 30, 40)
			casePreview.BorderSizePixel = 0
			casePreview.TextWrapped = true
			casePreview.TextColor3 = Color3.fromRGB(98, 238, 128)
			casePreview.Font = Enum.Font.RobotoMono
			casePreview.TextSize = 14
			casePreview.Text = "[Корпус ATX пуст]\nГотов к монтажу ЦП..."
			casePreview.Parent = stage
			UIHelpers.addCorner(casePreview, 6)

			for idx, stText in ipairs(steps) do
				UIHelpers.createAeroButton(stage, stText, UDim2.fromOffset(416, 44), UDim2.fromOffset(18, 76 + (idx - 1) * 54), function()
					if idx == curStep then
						curStep += 1
						SoundFX.playCoin()
						casePreview.Text = string.format("Смонтировано этапов: %d / 5\nПоследний узел:\n%s", idx, stText)
						if curStep > #steps then
							fs:unlockAchievement("pc_builder")
							fs:addMoney(160)
							fs.cpuTempC = 36
							casePreview.Text = "AMI BIOS POST: OK!\nCPU: Core 2 Quad Q9550\nRAM: 4096 MB OK\nТемпература ЦП: 36°C\nГонорар +160 руб.!"
							SoundFX.playSuccess()
						end
					elseif idx > curStep then
						SoundFX.playError()
						casePreview.Text = "Сначала выполните шаг №" .. tostring(curStep) .. "!"
					end
				end).TextSize = 13
			end
		end
	end

	win.onClose = stopActive
	win.selectGame = selectGame
	selectGame(initialGame or "minesweeper")
	return win
end

return ClassicGamesApp
