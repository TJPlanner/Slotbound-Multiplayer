if jit then
	jit.off(true, true)
end

local M = {}
local Constants = require("src.data.constants")
local Quest = require("src.game.quest")
-- 基础 6 职业符号池：W(战士) A(弓手) S(刺客/剑士) M(法师) H(牧师) D(德鲁伊/召唤)
local SYMBOLS = {
	"W",
	"A",
	"S",
	"M",
	"H",
	"D"
}
local JOKER_SYMBOL = "Joker"

function M.isGoldenLeverSymbol(symbol)
	return symbol == "W" or symbol == "A" or symbol == "S" or symbol == "M" or symbol == "H" or symbol == "D"
end

function M.isGoldenLeverCellEligible(grid, cell)
	if type(grid) ~= "table" or type(cell) ~= "table" then
		return false
	end

	local row = tonumber(cell.row)
	local col = tonumber(cell.col)

	return M.isGoldenLeverSymbol(grid[row] and grid[row][col])
end

-- 判定 3x3 棋盘是否构成全屏大满贯（允许 Joker/J 百搭，不允许 Blank）
function M.isJackpotGrid(grid)
	if not grid then
		return false
	end

	local matchedSymbol

	for i = 1, 3 do
		for j = 1, 3 do
			local symbol = grid[i] and grid[i][j]

			if not symbol or symbol == "Blank" then
				return false
			end

			if symbol ~= JOKER_SYMBOL and symbol ~= "J" then
				if matchedSymbol and symbol ~= matchedSymbol then
					return false
				end

				matchedSymbol = symbol
			end
		end
	end

	return true
end

function M.isJackpotResult(self, winLines, grid)
	if not self or not self.checked then
		return false
	end

	if self._jackpot == true then
		return true
	end

	return M.isJackpotGrid(grid)
end

local function getForceWinProb()
	return Constants and Constants.slot and Constants.slot.forceWinProb or 0
end

-- 按 Constants.slot.symbolWeights 权重轮盘随机抽取职业符号（可排除指定符号）
local function pickWeightedSymbol(excludeSymbol)
	local symbolWeights = Constants and Constants.slot and Constants.slot.symbolWeights or {}
	local candidates = {}
	local totalWeight = 0

	for i, symbol in ipairs(SYMBOLS) do
		local weight = tonumber(symbolWeights[symbol] or 0) or 0

		if weight > 0 and symbol ~= excludeSymbol then
			table.insert(candidates, {
				key = symbol,
				w = weight
			})

			totalWeight = totalWeight + weight
		end
	end

	if totalWeight <= 1e-12 or #candidates == 0 then
		local fallbackSymbols = {}

		for j, symbol2 in ipairs(SYMBOLS) do
			if symbol2 ~= excludeSymbol then
				fallbackSymbols[#fallbackSymbols + 1] = symbol2
			end
		end

		return fallbackSymbols[love.math.random(#fallbackSymbols)]
	end

	local roll = love.math.random() * totalWeight

	for k = 1, #candidates do
		local candidate = candidates[k]

		if roll < candidate.w then
			return candidate.key
		end

		roll = roll - candidate.w
	end

	return candidates[#candidates].key
end

-- 抽取单个格子符号：先按上限 5% 的 jokerChance 判定百搭，否则走权重池
local function rollSymbol(jokerChance)
	jokerChance = math.max(0, math.min(0.05, tonumber(jokerChance or 0) or 0))

	if jokerChance > 0 and jokerChance > love.math.random() then
		return JOKER_SYMBOL
	end

	return pickWeightedSymbol()
end

-- 判定单条 3 格连线是否中奖（支持 Joker 百搭；全 Joker 返回 Joker，否则返回对应职业）
local function matchLineSymbols(sA, sB, sC)
	if not sA or not sB or not sC then
		return nil
	end

	if sA == "Blank" or sB == "Blank" or sC == "Blank" then
		return nil
	end

	local matchedSymbol
	local jokerCount = 0

	for i, sym in ipairs({
		sA,
		sB,
		sC
	}) do
		if sym == JOKER_SYMBOL or sym == "J" then
			jokerCount = jokerCount + 1
		elseif not matchedSymbol then
			matchedSymbol = sym
		elseif sym ~= matchedSymbol then
			return nil
		end
	end

	if jokerCount == 3 then
		return JOKER_SYMBOL
	end

	return matchedSymbol
end

local function rollSymbolStrip(count)
	local strip = {}

	for i = 1, count do
		strip[i] = rollSymbol()
	end

	return strip
end

function M.new(ui)
	local instance = {
		forceWinOnce = false,
		ui = ui,
		spin = {
			started = false,
			active = false,
			t = 0
		},
		reels = {},
		stopTimes = {
			0.6,
			0.9,
			1.2
		},
		result = {
			fxStarted = false,
			hd = 0.35,
			ht = 0,
			highlightActive = false,
			awarded = false,
			checked = false,
			won = false
		},
		buildResultGrid = function(slotMachine)
			local jokerChance = slotMachine._coreSpinMods and tonumber(slotMachine._coreSpinMods.jokerChance or 0) or 0
			local jokerChance2 = math.max(0, math.min(0.05, jokerChance))

			local function fn10()
				local grid = {}

				for i13 = 1, slotMachine.ui.slot.rows do
					grid[i13] = {}
				end

				return grid
			end

			local function fn11(a2)
				local v16 = {
					{
						{
							1,
							1
						},
						{
							1,
							2
						},
						{
							1,
							3
						}
					},
					{
						{
							2,
							1
						},
						{
							2,
							2
						},
						{
							2,
							3
						}
					},
					{
						{
							3,
							1
						},
						{
							3,
							2
						},
						{
							3,
							3
						}
					},
					{
						{
							1,
							1
						},
						{
							2,
							2
						},
						{
							3,
							3
						}
					},
					{
						{
							1,
							3
						},
						{
							2,
							2
						},
						{
							3,
							1
						}
					},
					{
						{
							1,
							1
						},
						{
							2,
							1
						},
						{
							3,
							1
						}
					},
					{
						{
							1,
							2
						},
						{
							2,
							2
						},
						{
							3,
							2
						}
					},
					{
						{
							1,
							3
						},
						{
							2,
							3
						},
						{
							3,
							3
						}
					}
				}
				local count2 = 0

				for i13, item2 in ipairs(v16) do
					local sA = a2[item2[1][1]][item2[1][2]]
					local sB = a2[item2[2][1]][item2[2][2]]
					local sC = a2[item2[3][1]][item2[3][2]]

					if matchLineSymbols(sA, sB, sC) then
						count2 = count2 + 1
					end
				end

				return count2
			end

			local function fn12(stoneWinLinesOnce2)
				stoneWinLinesOnce2 = math.max(0, math.min(5, math.floor(tonumber(stoneWinLinesOnce2 or 0) or 0)))

				local v16 = {
					{
						{
							1,
							1
						},
						{
							1,
							2
						},
						{
							1,
							3
						}
					},
					{
						{
							2,
							1
						},
						{
							2,
							2
						},
						{
							2,
							3
						}
					},
					{
						{
							3,
							1
						},
						{
							3,
							2
						},
						{
							3,
							3
						}
					},
					{
						{
							1,
							1
						},
						{
							2,
							2
						},
						{
							3,
							3
						}
					},
					{
						{
							1,
							3
						},
						{
							2,
							2
						},
						{
							3,
							1
						}
					},
					{
						{
							1,
							1
						},
						{
							2,
							1
						},
						{
							3,
							1
						}
					},
					{
						{
							1,
							2
						},
						{
							2,
							2
						},
						{
							3,
							2
						}
					},
					{
						{
							1,
							3
						},
						{
							2,
							3
						},
						{
							3,
							3
						}
					}
				}

				if stoneWinLinesOnce2 == 0 then
					local v17 = fn10()

					for i13 = 1, 3 do
						for i14 = 1, 3 do
							v17[i13][i14] = rollSymbol(jokerChance2)
						end
					end

					for i15 = 1, 10 do
						if fn11(v17) == 0 then
							break
						end

						for i16, item2 in ipairs(v16) do
							local sA = v17[item2[1][1]][item2[1][2]]
							local sB = v17[item2[2][1]][item2[2][2]]
							local sC = v17[item2[3][1]][item2[3][2]]

							if matchLineSymbols(sA, sB, sC) then
								local v18 = item2[love.math.random(1, 3)]
								local v19 = sA
								local v20 = v19
								local count2 = 0

								while v20 == v19 and count2 < 5 do
									v20 = rollSymbol(jokerChance2)
									count2 = count2 + 1
								end

								v17[v18[1]][v18[2]] = v20

								break
							end
						end
					end

					return v17
				end

				local sandboxNextWinSymbol = slotMachine.sandboxNextWinSymbol

				if sandboxNextWinSymbol == JOKER_SYMBOL or sandboxNextWinSymbol == "J" then
					local v21 = fn10()
					local roll6 = love.math.random(1, 3)
					local v22 = 1

					for i17 = 1, 3 do
						for i18 = 1, 3 do
							if i17 ~= roll6 then
								v21[i17][i18] = SYMBOLS[v22]
								v22 = v22 + 1
							else
								v21[i17][i18] = JOKER_SYMBOL
							end
						end
					end

					return v21
				end

				local v23 = {
					1,
					2,
					3,
					4,
					5
				}

				local function fn13(a2)
					local v53 = {}

					for i42 = 1, #a2 do
						v53[i42] = a2[i42]
					end

					for i43 = #v53, 2, -1 do
						local roll7 = love.math.random(1, i43)

						v53[i43], v53[roll7] = v53[roll7], v53[i43]
					end

					return v53
				end

				local v24

				for i19 = 1, 40 do
					local v25 = fn13(v23)
					local v26 = {}

					for i20 = 1, stoneWinLinesOnce2 do
						v26[v25[i20]] = true
					end

					local grid = {}

					for i21 = 1, 3 do
						grid[i21] = {}
					end

					for i22 = 1, 5 do
						if v26[i22] then
							for i23, item3 in ipairs(v16[i22]) do
								grid[item3[1]][item3[2]] = true
							end
						end
					end

					local v27 = true

					for i24 = 1, 5 do
						if not v26[i24] then
							local v28 = true

							for i25, item4 in ipairs(v16[i24]) do
								if not grid[item4[1]][item4[2]] then
									v28 = false

									break
								end
							end

							if v28 then
								v27 = false

								break
							end
						end
					end

					if v27 then
						v24 = v26

						break
					end
				end

				if not v24 then
					v24 = {}

					for i26 = 1, stoneWinLinesOnce2 do
						v24[i26] = true
					end
				end

				local v29 = fn10()
				local v30 = sandboxNextWinSymbol or pickWeightedSymbol()

				local function fn14(a2)
					local v53 = rollSymbol(jokerChance2)
					local count6 = 0

					while v53 == a2 and count6 < 10 do
						v53 = rollSymbol(jokerChance2)
						count6 = count6 + 1
					end

					return v53
				end

				for i27 = 1, 3 do
					for i28 = 1, 3 do
						v29[i27][i28] = fn14(v30)
					end
				end

				for i29 = 1, 5 do
					if v24[i29] then
						for i30, item5 in ipairs(v16[i29]) do
							v29[item5[1]][item5[2]] = v30
						end
					end
				end

				for i31 = 1, #v16 do
					if not v24[i31] then
						local v31 = v16[i31]
						local sA2 = v29[v31[1][1]][v31[1][2]]
						local sB2 = v29[v31[2][1]][v31[2][2]]
						local sC2 = v29[v31[3][1]][v31[3][2]]

						if matchLineSymbols(sA2, sB2, sC2) then
							local v32 = false

							for i32 = 1, 3 do
								local v33 = v31[i32][1]
								local v34 = v31[i32][2]
								local v35 = false

								for i33 = 1, #v16 do
									if v24[i33] then
										for i34, item6 in ipairs(v16[i33]) do
											if item6[1] == v33 and item6[2] == v34 then
												v35 = true

												break
											end
										end
									end

									if v35 then
										break
									end
								end

								if not v35 then
									local v36 = v29[v33][v34]
									local v37 = v36
									local count3 = 0

									while v37 == v36 or v37 == v30 do
										v37 = rollSymbol(jokerChance2)
										count3 = count3 + 1

										if count3 > 10 then
											break
										end
									end

									v29[v33][v34] = v37
									v32 = true

									break
								end
							end

							if not v32 then
								local v38 = v31[1][1]
								local v39 = v31[1][2]
								local v40 = v29[v38][v39]
								local v41 = v40
								local count4 = 0

								while v41 == v40 or v41 == v30 do
									v41 = rollSymbol(jokerChance2)
									count4 = count4 + 1

									if count4 > 10 then
										break
									end
								end

								v29[v38][v39] = v41
							end
						end
					end
				end

				for i35 = 1, 5 do
					local v42 = fn11(v29)

					if v42 == stoneWinLinesOnce2 then
						break
					end

					if stoneWinLinesOnce2 < v42 then
						for i36 = 1, #v16 do
							local v43 = v16[i36]
							local sA3 = v29[v43[1][1]][v43[1][2]]
							local sB3 = v29[v43[2][1]][v43[2][2]]
							local sC3 = v29[v43[3][1]][v43[3][2]]

							if matchLineSymbols(sA3, sB3, sC3) then
								local v44 = false

								for i37 = 1, 3 do
									local v45 = v43[i37][1]
									local v46 = v43[i37][2]
									local v47 = false

									for i38 = 1, #v16 do
										if v24[i38] then
											for i39, item7 in ipairs(v16[i38]) do
												if item7[1] == v45 and item7[2] == v46 then
													v47 = true

													break
												end
											end
										end

										if v47 then
											break
										end
									end

									if not v47 then
										local v48 = v29[v45][v46]
										local v49 = v48
										local count5 = 0

										while v49 == v48 or v49 == v30 do
											v49 = rollSymbol(jokerChance2)
											count5 = count5 + 1

											if count5 > 10 then
												break
											end
										end

										v29[v45][v46] = v49
										v44 = true

										break
									end
								end

								if v44 then
									break
								end
							end
						end
					elseif v42 < stoneWinLinesOnce2 then
						for i40 = 1, 5 do
							local v50 = v16[i40]
							local sA4 = v29[v50[1][1]][v50[1][2]]
							local sB4 = v29[v50[2][1]][v50[2][2]]
							local sC4 = v29[v50[3][1]][v50[3][2]]

							if not matchLineSymbols(sA4, sB4, sC4) and v24[i40] then
								for i41 = 1, 3 do
									local v51 = v50[i41][1]
									local v52 = v50[i41][2]

									v29[v51][v52] = v30
								end

								break
							end
						end
					end
				end

				return v29
			end

			if type(slotMachine.stoneWinLinesOnce) == "number" then
				local stoneWinLinesOnce = math.max(1, math.min(3, math.floor(slotMachine.stoneWinLinesOnce)))

				slotMachine.stoneWinLinesOnce = nil
				slotMachine.forceWinOnce = false

				local stonePack = slotMachine.result and slotMachine.result.stonePack or slotMachine.stonePackOnce
				local v3

				if stoneWinLinesOnce == 1 and stonePack and not stonePack.pick and (tonumber(stonePack.special) or 0) > 0 then
					v3 = require("src.game.stone").rollLine(stonePack, pickWeightedSymbol())
				end

				for i = 1, 40 do
					local v4 = fn10()
					local v5 = {
						1,
						2,
						3
					}

					for j = 3, 2, -1 do
						local roll = love.math.random(1, j)

						v5[j], v5[roll] = v5[roll], v5[j]
					end

					local seen = {}

					for k = 1, stoneWinLinesOnce do
						local sym = v3 and v3.sym or pickWeightedSymbol()
						local count = 0

						while seen[sym] and count < 20 do
							sym = pickWeightedSymbol()
							count = count + 1
						end

						seen[sym] = true

						for i2 = 1, 3 do
							v4[v5[k]][i2] = sym
						end
					end

					for i3 = stoneWinLinesOnce + 1, 3 do
						for i4 = 1, 3 do
							v4[v5[i3]][i4] = rollSymbol(0)
						end
					end

					if fn11(v4) == stoneWinLinesOnce then
						if v3 and slotMachine.result then
							slotMachine.result.stoneUnitsByLine = {
								[v5[1]] = v3
							}
						end

						return v4
					end
				end

				if v3 then
					local list = {}

					for i5, symbol in ipairs(SYMBOLS) do
						if symbol ~= v3.sym then
							list[#list + 1] = symbol
						end
					end

					local v6 = {
						{
							v3.sym,
							v3.sym,
							v3.sym
						},
						{
							list[1],
							list[2],
							list[3]
						},
						{
							list[4],
							list[1],
							list[5]
						}
					}

					if slotMachine.result then
						slotMachine.result.stoneUnitsByLine = {
							v3
						}
					end

					return v6
				end

				return fn12(stoneWinLinesOnce)
			end

			if slotMachine.sandboxNextJokerWin == true then
				slotMachine.sandboxNextJokerWin, slotMachine.sandboxNextWinLines = nil
				slotMachine.forceWinOnce = false

				local roll2 = love.math.random(1, 3)
				local roll3 = love.math.random(1, 3)
				local weightedSymbol = pickWeightedSymbol()
				local v7 = {}

				for i6, symbol2 in ipairs(SYMBOLS) do
					v7[i6] = symbol2
				end

				for i7 = #v7, 2, -1 do
					local roll4 = love.math.random(1, i7)

					v7[i7], v7[roll4] = v7[roll4], v7[i7]
				end

				local v8 = fn10()
				local v9 = 1

				for i8 = 1, 3 do
					for i9 = 1, 3 do
						if i8 ~= roll2 then
							v8[i8][i9] = v7[v9]
							v9 = v9 + 1
						else
							v8[i8][i9] = i9 == roll3 and JOKER_SYMBOL or weightedSymbol
						end
					end
				end

				if slotMachine.result then
					slotMachine.result._sandboxJokerWin = true
				end

				return v8
			end

			if type(slotMachine.sandboxNextWinLines) == "number" then
				local v10 = fn12(slotMachine.sandboxNextWinLines)

				slotMachine.sandboxNextWinLines = nil
				slotMachine.forceWinOnce = false

				return v10
			end

			local v11 = fn10()

			for i10 = 1, slotMachine.ui.slot.rows do
				for i11 = 1, slotMachine.ui.slot.cols do
					v11[i10][i11] = rollSymbol(jokerChance2)
				end
			end

			local v12 = slotMachine.forceWinOnce == true

			if fn11(v11) == 0 and (v12 or love.math.random() < getForceWinProb()) then
				local v13 = {
					{
						{
							1,
							1
						},
						{
							1,
							2
						},
						{
							1,
							3
						}
					},
					{
						{
							2,
							1
						},
						{
							2,
							2
						},
						{
							2,
							3
						}
					},
					{
						{
							3,
							1
						},
						{
							3,
							2
						},
						{
							3,
							3
						}
					},
					{
						{
							1,
							1
						},
						{
							2,
							2
						},
						{
							3,
							3
						}
					},
					{
						{
							1,
							3
						},
						{
							2,
							2
						},
						{
							3,
							1
						}
					}
				}
				local roll5 = love.math.random(#v13)
				local weightedSymbol2 = pickWeightedSymbol()

				for i12, item in ipairs(v13[roll5]) do
					local v14 = item[1]
					local v15 = item[2]

					v11[v14][v15] = weightedSymbol2
				end
			end

			slotMachine.forceWinOnce = false

			return v11
		end,
		initGrid = function(slotMachine)
			slotMachine.grid = slotMachine:buildResultGrid()
			slotMachine.pendingGrid = nil
			slotMachine._resonoscopeNudgePreview = nil
			slotMachine._doubleLedgerCascade = nil
			slotMachine._doubleLedgerCascadePending = nil
			slotMachine._witchTorchPending = nil
			slotMachine._luckyNail = nil
			slotMachine._copycapPending = nil
		end,
		resolveGoldenLeverCell = function(a2, grid, a3)
			local coreSpinMods = a2._coreSpinMods
			local goldenCell = coreSpinMods and coreSpinMods.goldenCell

			if not goldenCell or M.isGoldenLeverCellEligible(grid, goldenCell) then
				return
			end

			local candidates = {}

			if a3 then
				for row = 1, a2.ui.slot.rows do
					for col = 1, a2.ui.slot.cols do
						if M.isGoldenLeverSymbol(grid[row] and grid[row][col]) then
							candidates[#candidates + 1] = {
								revealed = false,
								row = row,
								col = col
							}
						end
					end
				end
			end

			coreSpinMods.goldenCell = #candidates > 0 and candidates[love.math.random(#candidates)] or nil
		end,
		isNudging = function(slotMachine)
			for i, reel in ipairs(slotMachine.reels or {}) do
				if reel.nudge and reel.nudge.active then
					return true
				end
			end

			return false
		end,
		configureHammerFateReels = function(slotMachine, a2, a3)
			local goldenCell = slotMachine._coreSpinMods and slotMachine._coreSpinMods.goldenCell
			local hammerFateREEL = require("src.game.cores").hammer_fate.REEL
			local jokerChance = math.max(0, math.min(0.05, slotMachine._coreSpinMods and tonumber(slotMachine._coreSpinMods.jokerChance or 0) or 0))

			local function fn10()
				return rollSymbol(jokerChance)
			end

			for i, reel in ipairs(slotMachine.reels) do
				reel.hammerFate = true
				reel.targetFinalSymbols, reel.hardStop = nil
				reel.vmax, reel.accelTime, reel.settleTime = hammerFateREEL.vmax, hammerFateREEL.accelTime, hammerFateREEL.settleTime

				if reel.hit then
					reel.hit.dur, reel.hit.amp = hammerFateREEL.impactDur, hammerFateREEL.impactAmp
				end

				reel.stopSfxPitch, reel.stopSfxVolumeMul = hammerFateREEL.stopSfxPitch, hammerFateREEL.stopSfxVolumeMul

				function reel.onImpact(a4)
					slotMachine:onHammerFateReelImpact(a4)
				end

				local stopAt = math.max(3, math.floor(reel.vmax * reel.stopAt * 0.5))

				reel.hammerRoll, reel.hammerKeep, reel.hammerRolledTo = fn10, {}, 0

				for k, v in pairs(a3 and a3[i] or {}) do
					local v3 = (reel.stripStart + k - 2 - stopAt) % reel.stripLen + 1

					reel.strip[v3] = v
					reel.hammerKeep[v3] = true
				end

				for j, item in ipairs(a2 or {}) do
					if item.col == i then
						local v4 = (reel.stripStart + item.row - 2 - stopAt) % reel.stripLen + 1

						reel.strip[v4] = JOKER_SYMBOL
						reel.hammerKeep[v4] = true
					end
				end

				if goldenCell and tonumber(goldenCell.col) == i then
					local v5 = (reel.stripStart + (tonumber(goldenCell.row) or 1) - 2 - stopAt) % reel.stripLen + 1

					for i2 = 1, reel.stripLen do
						if M.isGoldenLeverSymbol(reel.strip[v5]) then
							reel.hammerGoldIndex = v5

							break
						end

						v5 = (v5 - 2) % reel.stripLen + 1
					end

					if not reel.hammerGoldIndex then
						slotMachine._coreSpinMods.goldenCell = nil
						goldenCell = nil
					end

					if reel.hammerGoldIndex then
						reel.hammerKeep[reel.hammerGoldIndex] = true
					end
				end

				for i3 = 0, reel.sequenceLen do
					reel.sequence[i3] = reel.strip[(reel.stripStart + i3 - 2) % reel.stripLen + 1]
				end
			end
		end,
		onHammerFateReelImpact = function(slotMachine, a2)
			local v3 = true

			for i, reel in ipairs(slotMachine.reels or {}) do
				if i ~= a2 and reel.spinning and reel.state ~= "settle" then
					v3 = false
				end
			end

			require("src.game.cores").hammer_fate.onReelImpact(a2, v3)
		end,
		advanceManualReels = function(slotMachine, a2)
			a2 = math.max(0, math.min(tonumber(a2) or 0, 3600))

			if a2 <= 0 or not slotMachine.spin or not slotMachine.spin.active or not slotMachine.reels then
				return false
			end

			local v3 = false

			for k, v in pairs(slotMachine.reels) do
				if type(v) == "table" and v.spinning and (v.state == "accelerate" or v.state == "cruise") and (v.hammerFate and not v.hammerStopRequested or v.manualStop and not v.manualStopRequested) then
					v.pos = (v.pos or 0) + (tonumber(v.vmax) or tonumber(v.speed) or 0) * a2

					if v.hammerFate then
						require("src.game.cores").hammer_fate.refreshPassed(v, slotMachine.ui and slotMachine.ui.slot and slotMachine.ui.slot.rows)
					end

					v3 = true
				end
			end

			return v3
		end,
		isHammerFateTimedOut = function(a2)
			local waveTimer = a2.ui and a2.ui.battlefield and a2.ui.battlefield.waveTimer

			waveTimer = waveTimer or _G.waveTimer

			if not waveTimer or waveTimer.disabled then
				return false
			end

			return waveTimer.state == "fading" or waveTimer.state == "countdown" and (tonumber(waveTimer.dur) or 0) > 0 and (tonumber(waveTimer.t) or 0) >= waveTimer.dur
		end,
		canHammerFateStop = function(slotMachine, a2)
			if require("src.game.stone").blocksAssists(slotMachine) then
				return false, "stone"
			end

			a2 = tonumber(a2)

			if not a2 or a2 ~= math.floor(a2) or not slotMachine._hammerFate or not slotMachine._hammerFate.active or not slotMachine.spin.active then
				return false
			end

			local reels = slotMachine.reels[a2]

			return reels and reels.hammerFate and reels.spinning and not reels.hammerStopRequested and not slotMachine:isHammerFateTimedOut() and (reels.state == "accelerate" or reels.state == "cruise") or false
		end,
		requestHammerFateStop = function(slotMachine, a2)
			if require("src.game.stone").blocksAssists(slotMachine) then
				return false, "stone"
			end

			if not slotMachine:canHammerFateStop(a2) then
				return false
			end

			a2 = tonumber(a2)

			local reels = slotMachine.reels[a2]

			reels.hammerStopRequested, reels.manualStopRequestPos = true, reels.pos
			reels.targetShift = math.floor(reels.pos or 0) + 1
			reels.stopIndex = (reels.stripStart - reels.targetShift - 1) % reels.stripLen + 1
			slotMachine.reelStripPos[a2] = reels.stopIndex
			reels.state, reels.t, reels.speed = "manual_stop", 0, reels.vmax

			return true
		end,
		updateHammerFateGoldenCell = function(slotMachine, a2)
			local goldenCell = slotMachine._coreSpinMods and slotMachine._coreSpinMods.goldenCell
			local v3 = goldenCell and tonumber(goldenCell.col) == a2 and slotMachine.reels[a2]

			if not v3 or not v3.hammerFate or not v3.hammerGoldIndex or not v3.targetShift then
				return
			end

			for i = 1, 3 do
				if (v3.stripStart + i - 2 - v3.targetShift) % v3.stripLen + 1 == v3.hammerGoldIndex then
					goldenCell.row = i

					return
				end
			end

			slotMachine._coreSpinMods.goldenCell = nil
		end,
		finishHammerFateSpin = function(slotMachine)
			local hammerFate = slotMachine._hammerFate

			if not hammerFate or not hammerFate.active then
				return
			end

			hammerFate.active = false
			slotMachine.result._hammerFateSpin = true

			local goldenCell = slotMachine._coreSpinMods and slotMachine._coreSpinMods.goldenCell
			local col = goldenCell and slotMachine.reels[tonumber(goldenCell.col)]

			if not goldenCell or not col or not col.hammerGoldIndex then
				return
			end

			local v3

			for i = 1, 3 do
				if (col.stripStart + i - 2 - col.targetShift) % col.stripLen + 1 == col.hammerGoldIndex then
					goldenCell.row = i
					v3 = true

					break
				end
			end

			if not v3 then
				slotMachine._coreSpinMods.goldenCell = nil
			end
		end,
		startSpin = function(slotMachine)
			if slotMachine.spin.active then
				return
			end

			if require("src.game.stone").isActive(slotMachine.ui) and not slotMachine.stoneSpinOnce and not slotMachine.stonePackOnce and not slotMachine.stoneWinLinesOnce then
				return false
			end

			if slotMachine._witchTorchPending then
				return false
			end

			if slotMachine:isNudging() then
				return false
			end

			if slotMachine._copycapPending then
				return false
			end

			if slotMachine._doubleLedgerCascade and slotMachine._doubleLedgerCascade.active then
				return false
			end

			if slotMachine._luckyNail and slotMachine._luckyNail.active then
				return false
			end

			slotMachine._resonoscopeNudgePreview = nil
			slotMachine._payoutTokens = nil
			slotMachine._hammerFate = nil

			local v3 = slotMachine.stoneSpinOnce == true or slotMachine.stonePackOnce ~= nil or slotMachine.stoneWinLinesOnce ~= nil

			slotMachine.stoneSpinOnce = nil

			if v3 then
				slotMachine._coreSpinMods = {}
			end

			slotMachine._chaliceGreedSpinKey = nil
			slotMachine._goldToothSpinKey = nil

			local oracleHandMirror = slotMachine._coreSpinMods and slotMachine._coreSpinMods.oracleHandMirror

			if oracleHandMirror then
				require("src.game.cores").oracle_hand_mirror.beginSpin({
					waveId = oracleHandMirror.waveId,
					isStoneSpin = (oracleHandMirror.isStoneSpin or slotMachine.stonePackOnce or slotMachine.stoneWinLinesOnce) and true or false
				})
			end

			local jesterCandle = slotMachine._coreSpinMods and slotMachine._coreSpinMods.jesterCandle

			if jesterCandle then
				require("src.game.cores").jester_candle.beginSpin({
					waveId = jesterCandle.waveId,
					isStoneSpin = (jesterCandle.isStoneSpin or slotMachine.stonePackOnce or slotMachine.stoneWinLinesOnce) and true or false
				})
			end

			local echoShell = slotMachine._coreSpinMods and slotMachine._coreSpinMods.echoShell

			if echoShell then
				require("src.game.cores").echo_shell.beginSpin({
					waveId = echoShell.waveId,
					repeatSpin = echoShell.repeatSpin,
					isStoneSpin = (echoShell.isStoneSpin or slotMachine.stonePackOnce or slotMachine.stoneWinLinesOnce) and true or false
				})
			end

			local goldTooth = slotMachine._coreSpinMods and slotMachine._coreSpinMods.goldTooth

			if goldTooth and not slotMachine.stonePackOnce and not slotMachine.stoneWinLinesOnce then
				slotMachine._goldToothSpinKey = require("src.game.cores").gold_tooth.beginSpin(goldTooth)
			end

			local chaliceGreed = slotMachine._coreSpinMods and slotMachine._coreSpinMods.chaliceGreed

			if chaliceGreed then
				slotMachine._chaliceGreedSpinKey = require("src.game.cores").chalice_greed.beginSpin(chaliceGreed)
			end

			local coreSpinMods = slotMachine._coreSpinMods

			if coreSpinMods and coreSpinMods.hammerFate and not slotMachine.stonePackOnce and not slotMachine.sandboxNextJokerWin and require("src.game.cores").hammer_fate.consume(coreSpinMods.hammerFateWaveId) then
				slotMachine._hammerFate = {
					active = true,
					waveId = coreSpinMods.hammerFateWaveId
				}
			end

			require("src.game.run_report").note("spin", v3 and "stone" or slotMachine._questAutomaticSpin and "auto" or "player")

			slotMachine.spin.active = true
			slotMachine.spin.started = true
			slotMachine.spin.t = 0

			local waveTimer = slotMachine.ui and slotMachine.ui.battlefield and slotMachine.ui.battlefield.waveTimer

			if not waveTimer and _G.waveTimer then
				waveTimer = _G.waveTimer
			end

			if not waveTimer or waveTimer.state ~= "fading" and (waveTimer.state ~= "countdown" or not (waveTimer.dur - waveTimer.t <= 2)) then
				slotMachine._spinInitiatedNearBattleStart = false
			else
				slotMachine._spinInitiatedNearBattleStart = true
			end

			slotMachine.result = {
				fxStarted = false,
				hd = 0.35,
				ht = 0,
				highlightActive = false,
				awarded = false,
				checked = false,
				won = false,
				isStoneSpin = v3 or nil
			}

			if slotMachine.stonePackOnce then
				slotMachine.result.stonePack = slotMachine.stonePackOnce
				slotMachine.stonePackOnce = nil
			end

			local stoneSpinTimingOnce = slotMachine.stoneSpinTimingOnce

			slotMachine.stoneSpinTimingOnce = nil
			slotMachine.spin.fastRolling = stoneSpinTimingOnce and true or nil
			slotMachine.spin.winHold = stoneSpinTimingOnce and stoneSpinTimingOnce.winHold or nil
			slotMachine.spin.reelsStopped = nil

			local grid = slotMachine.grid
			local resultGrid = slotMachine:buildResultGrid()
			local jokerChance = slotMachine._coreSpinMods and tonumber(slotMachine._coreSpinMods.jokerChance or 0) or 0
			local jokerChance2 = math.max(0, math.min(0.05, jokerChance))
			local candidates = {}
			local forceJokerCells = slotMachine._coreSpinMods and slotMachine._coreSpinMods.forceJokerCells or nil

			if type(forceJokerCells) == "table" then
				for i, forceJokerCell in ipairs(forceJokerCells) do
					local row2 = math.max(1, math.min(3, math.floor(tonumber(forceJokerCell and forceJokerCell.row or 0) or 0)))
					local col2 = math.max(1, math.min(3, math.floor(tonumber(forceJokerCell and forceJokerCell.col or 0) or 0)))

					table.insert(candidates, {
						row = row2,
						col = col2
					})
				end
			end

			if #candidates == 0 then
				local forceJokerCell2 = slotMachine._coreSpinMods and slotMachine._coreSpinMods.forceJokerCell or nil

				if forceJokerCell2 then
					table.insert(candidates, {
						row = math.max(1, math.min(3, math.floor(tonumber(forceJokerCell2.row or 0) or 0))),
						col = math.max(1, math.min(3, math.floor(tonumber(forceJokerCell2.col or 0) or 0)))
					})
				end
			end

			local forceCells = slotMachine._coreSpinMods and slotMachine._coreSpinMods.forceCells or nil
			local v4

			if type(forceCells) == "table" then
				v4 = {}

				for j, forceCell in ipairs(forceCells) do
					local row3 = math.max(1, math.min(3, math.floor(tonumber(forceCell and forceCell.row or 0) or 0)))
					local col3 = math.max(1, math.min(3, math.floor(tonumber(forceCell and forceCell.col or 0) or 0)))
					local symbol = forceCell and forceCell.symbol

					if symbol then
						v4[col3] = v4[col3] or {}
						v4[col3][row3] = symbol
					end
				end
			end

			local lockedReels = slotMachine._coreSpinMods and slotMachine._coreSpinMods.lockedReels or nil

			if slotMachine.result._sandboxJokerWin then
				v4, candidates, lockedReels = nil, {}
			end

			if slotMachine._hammerFate then
				lockedReels = nil
			end

			if slotMachine.result.stoneUnitsByLine then
				v4, candidates, lockedReels = nil, {}
			end

			local bannedSymbol = slotMachine._coreSpinMods and slotMachine._coreSpinMods.bannedSymbol or nil
			local cols = slotMachine.ui.slot.cols
			local list = {}
			local seen = {}

			for k, item in ipairs(candidates) do
				local col4 = tostring(item.row) .. ":" .. tostring(item.col)

				if lockedReels and lockedReels[item.col] or seen[col4] then
					local candidates2 = {}

					for row = 1, 3 do
						for col = 1, cols do
							local v5 = tostring(row) .. ":" .. tostring(col)

							if (not lockedReels or not lockedReels[col]) and not seen[v5] then
								table.insert(candidates2, {
									row = row,
									col = col
								})
							end
						end
					end

					item = candidates2[1] and candidates2[love.math.random(1, #candidates2)] or nil
					col4 = item and tostring(item.row) .. ":" .. tostring(item.col) or nil
				end

				if item and col4 then
					seen[col4] = true

					table.insert(list, item)
				end
			end

			local v6 = list

			if slotMachine._coreSpinMods then
				slotMachine._coreSpinMods.forceJokerCells = v6
				slotMachine._coreSpinMods.forceJokerCell = v6[1]
			end

			slotMachine.pendingGrid = resultGrid
			slotMachine.reels = {}
			slotMachine.reelStrips = slotMachine.reelStrips or {}
			slotMachine.reelStripPos = slotMachine.reelStripPos or {}
			slotMachine.reelStripLen = slotMachine.reelStripLen or 64

			local sporeSymbol = slotMachine._coreSpinMods and slotMachine._coreSpinMods.sporeSymbol
			local hammerFate = slotMachine._hammerFate or sporeSymbol or slotMachine._sporeStrips

			slotMachine._sporeStrips = sporeSymbol and true or nil

			for i2 = 1, cols do
				local reelStrips = not hammerFate and slotMachine.reelStrips[i2] or nil

				if not reelStrips then
					reelStrips = {}

					for i3 = 1, slotMachine.reelStripLen do
						reelStrips[i3] = rollSymbol(jokerChance2)
					end

					slotMachine.reelStrips[i2] = reelStrips
					slotMachine.reelStripPos[i2] = 1
				end

				local count = #reelStrips

				if count <= 0 then
					count = slotMachine.reelStripLen

					for i4 = 1, count do
						reelStrips[i4] = rollSymbol(jokerChance2)
					end

					slotMachine.reelStrips[i2] = reelStrips
				end

				local function fn10(a2)
					return (a2 - 1) % count + 1
				end

				local v7

				if bannedSymbol and grid then
					for i5 = 1, 3 do
						if grid[i5] and grid[i5][i2] == bannedSymbol then
							v7 = v7 or {}
							v7[i5] = true
						end
					end
				end

				local reelStripPos = slotMachine.reelStripPos[i2] or 1

				if grid then
					for i6 = 1, 3 do
						local v8 = fn10(reelStripPos + (i6 - 1))
						local cell = grid[i6] and grid[i6][i2]

						if cell then
							reelStrips[v8] = cell
						end
					end
				end

				if not lockedReels or not lockedReels[i2] or not grid then
					if v4 and v4[i2] then
						for k2, v in pairs(v4[i2]) do
							resultGrid[k2][i2] = v
						end
					end

					for i7, item2 in ipairs(v6) do
						if item2.col == i2 then
							resultGrid[item2.row][i2] = JOKER_SYMBOL
						end
					end

					local v9 = 32
					local v10 = 64
					local roll = love.math.random(v9, v10)
					local v11 = {}

					for i8 = 1, roll do
						v11[i8] = reelStrips[fn10(reelStripPos + (i8 - 1))]
					end

					v11[0] = reelStrips[fn10(reelStripPos - 1)]
					slotMachine.reels[i2] = {
						decelTime = 0.25,
						speed = 0,
						pos = 0,
						state = "accelerate",
						spinning = true,
						t = 0,
						decelAcc = 0,
						vmax = stoneSpinTimingOnce and stoneSpinTimingOnce.vmax or 18,
						accelTime = stoneSpinTimingOnce and stoneSpinTimingOnce.accelTime or 0.15,
						settleTime = stoneSpinTimingOnce and stoneSpinTimingOnce.settleTime or 0.2,
						hardStop = stoneSpinTimingOnce and stoneSpinTimingOnce.hardStop == true or nil,
						strip = reelStrips,
						stripLen = count,
						stripStart = reelStripPos,
						sequence = v11,
						sequenceLen = roll,
						stopAt = stoneSpinTimingOnce and stoneSpinTimingOnce.stopTimes and stoneSpinTimingOnce.stopTimes[i2] or slotMachine.stopTimes and slotMachine.stopTimes[i2] or 0.6 + 0.3 * (i2 - 1),
						targetFinalSymbols = {
							resultGrid[1][i2],
							resultGrid[2][i2],
							resultGrid[3][i2]
						},
						banStampMarkedSequence = v7,
						stopSfxPitch = stoneSpinTimingOnce and stoneSpinTimingOnce.stopSfxPitch or nil,
						stopSfxVolumeMul = stoneSpinTimingOnce and stoneSpinTimingOnce.stopSfxVolumeMul or nil,
						onImpact = stoneSpinTimingOnce and stoneSpinTimingOnce.onImpact or nil,
						hit = {
							active = false,
							offset = 0,
							squashY = 1,
							squashX = 1,
							t = 0,
							dur = stoneSpinTimingOnce and stoneSpinTimingOnce.impactDur or 0.5,
							amp = stoneSpinTimingOnce and stoneSpinTimingOnce.impactAmp or 0.2
						}
					}
				else
					local v12 = {
						grid[1] and grid[1][i2] or resultGrid[1][i2],
						grid[2] and grid[2][i2] or resultGrid[2][i2],
						grid[3] and grid[3][i2] or resultGrid[3][i2]
					}

					for i9 = 1, 3 do
						resultGrid[i9][i2] = v12[i9]
						reelStrips[fn10(reelStripPos + (i9 - 1))] = v12[i9]
					end

					slotMachine.reels[i2] = {
						decelAcc = 0,
						stopAt = 0,
						decelTime = 0,
						speed = 0,
						pos = 0,
						settleTime = 0,
						accelTime = 0,
						vmax = 0,
						state = "stopped",
						spinning = false,
						t = 0,
						sequenceLen = 0,
						targetShift = 0,
						strip = reelStrips,
						stripLen = count,
						stripStart = reelStripPos,
						stopIndex = reelStripPos,
						finalSymbols = v12,
						targetFinalSymbols = v12,
						hit = {
							dur = 0.5,
							amp = 0.2,
							active = false,
							offset = 0,
							squashY = 1,
							squashX = 1,
							t = 0
						}
					}
				end
			end

			if bannedSymbol and not slotMachine.result._sandboxJokerWin then
				for i10 = 1, slotMachine.ui.slot.rows do
					for i11 = 1, cols do
						if resultGrid[i10] and resultGrid[i10][i11] == bannedSymbol then
							resultGrid[i10][i11] = pickWeightedSymbol()
						end
					end
				end
			end

			slotMachine._preRevealOutcomeMeta = nil

			if not slotMachine._hammerFate and not slotMachine.result._sandboxJokerWin and type(slotMachine.onPreRevealOutcome) == "function" then
				local ok, res = pcall(slotMachine.onPreRevealOutcome, resultGrid)

				if ok and type(res) == "table" then
					slotMachine._preRevealOutcomeMeta = res
				end
			end

			slotMachine:resolveGoldenLeverCell(resultGrid, true)

			for i12 = 1, cols do
				local reels = slotMachine.reels[i12]

				if reels then
					reels.targetFinalSymbols = {
						resultGrid[1] and resultGrid[1][i12],
						resultGrid[2] and resultGrid[2][i12],
						resultGrid[3] and resultGrid[3][i12]
					}

					if not reels.spinning then
						reels.finalSymbols = {
							resultGrid[1] and resultGrid[1][i12],
							resultGrid[2] and resultGrid[2][i12],
							resultGrid[3] and resultGrid[3][i12]
						}
					end
				end
			end

			if slotMachine._hammerFate then
				slotMachine:configureHammerFateReels(v6, v4)
			end
		end
	}

	local function fn2(slotMachine, a2, a3, a4)
		local goldenCell = slotMachine._coreSpinMods and slotMachine._coreSpinMods.goldenCell

		if goldenCell and tonumber(goldenCell.col) == a2 and not M.isGoldenLeverSymbol(a3[tonumber(goldenCell.row)]) then
			slotMachine._coreSpinMods.goldenCell = nil
		end

		local jokerChance = slotMachine._coreSpinMods and tonumber(slotMachine._coreSpinMods.jokerChance or 0) or 0
		local jokerChance2 = math.max(0, math.min(0.05, jokerChance))

		slotMachine.reelStrips = slotMachine.reelStrips or {}
		slotMachine.reelStripPos = slotMachine.reelStripPos or {}
		slotMachine.reelStripLen = slotMachine.reelStripLen or 64

		local reelStrips = slotMachine.reelStrips[a2]

		if not reelStrips then
			reelStrips = {}

			for i = 1, slotMachine.reelStripLen do
				reelStrips[i] = rollSymbol(jokerChance2)
			end

			slotMachine.reelStrips[a2] = reelStrips
			slotMachine.reelStripPos[a2] = 1
		end

		local count = #reelStrips

		if count <= 0 then
			count = slotMachine.reelStripLen

			for j = 1, count do
				reelStrips[j] = rollSymbol(jokerChance2)
			end

			slotMachine.reelStrips[a2] = reelStrips
		end

		local function fn10(a5)
			return (a5 - 1) % count + 1
		end

		local reelStripPos = slotMachine.reelStripPos[a2] or 1

		if slotMachine.grid then
			for k = 1, 3 do
				local grid = slotMachine.grid[k] and slotMachine.grid[k][a2]

				if grid then
					reelStrips[fn10(reelStripPos + (k - 1))] = grid
				end
			end
		end

		local v3 = 18
		local v4 = 32
		local roll = love.math.random(v3, v4)
		local v5 = {}

		for i2 = 1, roll do
			v5[i2] = reelStrips[fn10(reelStripPos + (i2 - 1))]
		end

		v5[0] = reelStrips[fn10(reelStripPos - 1)]
		slotMachine.reels[a2] = {
			speed = 0,
			pos = 0,
			manualStopRequested = false,
			state = "accelerate",
			spinning = true,
			t = 0,
			decelAcc = 0,
			vmax = a4 and a4.vmax or 18,
			accelTime = a4 and a4.accelTime or 0.1,
			decelTime = a4 and a4.decelTime or 0.22,
			settleTime = a4 and a4.settleTime or 0.18,
			strip = reelStrips,
			stripLen = count,
			stripStart = reelStripPos,
			sequence = v5,
			sequenceLen = roll,
			stopAt = a4 and a4.stopAt or 0.34,
			targetFinalSymbols = a3,
			hardStop = a4 and a4.hardStop == true,
			manualStop = a4 and a4.manualStop == true,
			spinSpark = a4 and a4.sparkWhileSpinning == true and {
				t = 0,
				phase = a4.sparkPhase or 1,
				count = a4.sparkCount or 10,
				intensity = a4.sparkIntensity or 1,
				color = a4.sparkColor or {
					1,
					0.62,
					0.08
				}
			} or nil,
			stopSfx = a4 and a4.stopSfx or nil,
			stopSfxPitch = a4 and a4.stopSfxPitch or 1.35,
			stopSfxVolumeMul = a4 and a4.stopSfxVolumeMul or 1,
			onImpact = a4 and a4.onImpact or nil,
			hit = {
				active = false,
				offset = 0,
				squashY = 1,
				squashX = 1,
				t = 0,
				dur = a4 and a4.impactDur or 0.5,
				amp = a4 and a4.impactAmp or 0.2
			}
		}
	end

	function instance.startSingleReelRespin(slotMachine, col, a2, a3)
		if require("src.game.stone").blocksAssists(slotMachine) then
			return false, "stone"
		end

		col = tonumber(col)

		if not col or col < 1 or col > (slotMachine.ui and slotMachine.ui.slot and slotMachine.ui.slot.cols or 0) then
			return false
		end

		if not a2 then
			return false
		end

		slotMachine._singleReelRespin = {
			started = false,
			col = col,
			targetFinalSymbols = a2,
			delay = math.max(0, tonumber(a3 and a3.delay or 0) or 0),
			timing = a3 and a3.timing or nil,
			allowPostEvaluateChain = a3 and a3.allowPostEvaluateChain == true,
			coreKey = a3 and a3.coreKey or nil,
			coreRespinPhase = a3 and a3.coreRespinPhase or nil
		}
		slotMachine._skipPostEvaluateHookOnce = true
		slotMachine.spin.active = true
		slotMachine.spin.started = true
		slotMachine.spin.t = 0
		slotMachine.result.checked = false
		slotMachine.result.won = false
		slotMachine.result.winningLines = nil
		slotMachine.result.symbol = nil
		slotMachine.result.awarded = false
		slotMachine.result.highlightActive = false
		slotMachine.result.fxStarted = false
		slotMachine.result.winSeq = nil
		slotMachine.result.visibleWinningLines = nil
		slotMachine.result._twistedBellRerolled = a3 and a3.twistedBellReroll == true

		return true
	end

	function instance.beginLuckyNailChoice(slotMachine, a2)
		if require("src.game.stone").blocksAssists(slotMachine) then
			return false, "stone"
		end

		if type(a2) ~= "table" or #a2 <= 0 then
			return false
		end

		if slotMachine.spin and slotMachine.spin.active then
			return false
		end

		slotMachine._luckyNail = {
			active = true,
			stopQueued = false,
			phase = "choose",
			candidates = a2
		}

		return true
	end

	function instance.selectLuckyNailCandidate(self, a2)
		if require("src.game.stone").blocksAssists(self) then
			return false, "stone"
		end

		local luckyNail = self._luckyNail

		if not luckyNail or not luckyNail.active or luckyNail.phase ~= "choose" or not a2 then
			return false
		end

		local rerollCol = math.floor(tonumber(a2.rerollCol or 0) or 0)

		if rerollCol < 1 or rerollCol > (self.ui and self.ui.slot and self.ui.slot.cols or 0) then
			return false
		end

		local jokerChance = tonumber(self._coreSpinMods and self._coreSpinMods.jokerChance or 0) or 0
		local v3 = {
			rollSymbol(jokerChance),
			rollSymbol(jokerChance),
			rollSymbol(jokerChance)
		}

		luckyNail.phase = "spinning"
		luckyNail.selected = a2
		luckyNail.col = rerollCol

		if not self:startSingleReelRespin(rerollCol, v3, {
			coreKey = "LuckyNail",
			timing = {
				impactDur = 0.3,
				settleTime = 0.03,
				decelTime = 0.01,
				manualStop = true,
				accelTime = 0.09,
				vmax = 8,
				impactAmp = 0.34,
				stopAt = math.huge
			}
		}) then
			luckyNail.phase = "choose"
			luckyNail.selected = nil
			luckyNail.col = nil

			return false
		end

		self.result._luckyNailRespin = true

		return true
	end

	function instance.requestLuckyNailStop(slotMachine)
		if require("src.game.stone").blocksAssists(slotMachine) then
			return false, "stone"
		end

		local luckyNail = slotMachine._luckyNail

		if not luckyNail or not luckyNail.active or luckyNail.phase ~= "spinning" then
			return false
		end

		luckyNail.phase = "stopping"
		luckyNail.stopQueued = true

		local col = slotMachine.reels and slotMachine.reels[luckyNail.col]

		if col and col.manualStop then
			col.manualStopRequested = true

			if col.state == "accelerate" then
				col.state = "cruise"
			end
		end

		return true
	end

	function instance.beginLuckyNailAuto(self, a2)
		if require("src.game.stone").blocksAssists(self) then
			return false, "stone"
		end

		if not self:beginLuckyNailChoice(a2) then
			return false
		end

		local v3 = a2[love.math.random(#a2)]

		if self:selectLuckyNailCandidate(v3) then
			return true
		end

		self._luckyNail = nil

		return false
	end

	function instance.startMultiReelRespin(slotMachine, a2, a3)
		if require("src.game.stone").blocksAssists(slotMachine) then
			return false, "stone"
		end

		if type(a2) ~= "table" or #a2 <= 0 then
			return false
		end

		local cols = slotMachine.ui and slotMachine.ui.slot and slotMachine.ui.slot.cols or 0
		local list = {}

		for i, item in ipairs(a2) do
			local col = tonumber(item and item.col)
			local targetFinalSymbols = item and item.targetFinalSymbols

			if col and col >= 1 and col <= cols and targetFinalSymbols then
				table.insert(list, {
					col = col,
					targetFinalSymbols = targetFinalSymbols,
					timing = item.timing or a3 and a3.timing or nil
				})
			end
		end

		if #list <= 0 then
			return false
		end

		slotMachine._singleReelRespin = {
			started = false,
			reels = list,
			delay = math.max(0, tonumber(a3 and a3.delay or 0) or 0),
			timing = a3 and a3.timing or nil,
			newWinsOnly = a3 and a3.newWinsOnly == true,
			allowPostEvaluateChain = a3 and a3.allowPostEvaluateChain == true,
			coreKey = a3 and a3.coreKey or nil,
			coreRespinPhase = a3 and a3.coreRespinPhase or nil
		}
		slotMachine._skipPostEvaluateHookOnce = true
		slotMachine.spin.active = true
		slotMachine.spin.started = true
		slotMachine.spin.t = 0
		slotMachine.result.checked = false
		slotMachine.result.won = false
		slotMachine.result.winningLines = nil
		slotMachine.result.symbol = nil
		slotMachine.result.awarded = false
		slotMachine.result.highlightActive = false
		slotMachine.result.fxStarted = false
		slotMachine.result.winSeq = nil
		slotMachine.result.visibleWinningLines = nil
		slotMachine.result._twistedBellRerolled = a3 and a3.twistedBellReroll == true
		slotMachine.result._completedCoreRespinKey = nil
		slotMachine.result._completedCoreRespinPhase = nil

		return true
	end

	function instance.prepareCopycapMorph(self, row, col, a2, a3)
		if self._copycapPending then
			return false
		end

		self._copycapPending = {
			open = true,
			row = row,
			col = col,
			targetSymbol = a2,
			opts = a3 or {},
			result = self.result,
			paidWinningSymbols = {}
		}

		return true
	end

	function instance.canNudgeBeforeCopycap(self)
		return self._copycapPending ~= nil and self._copycapPending.open == true
	end

	function instance.getNudgeSpinIndex(self, a2)
		return (a2 or 0) + ((self._copycapPending or self._cellIconMorph or self._cellIconMorphImpactDelay) and 1 or 0)
	end

	function instance.releaseCopycapMorph(slotMachine)
		local copycapPending = slotMachine._copycapPending

		if not copycapPending then
			return false
		end

		copycapPending.open = false
		copycapPending.ready = true
		slotMachine.spin.active = true

		return true
	end

	function instance.endCopycapWithoutCopy(slotMachine, a2)
		slotMachine:evaluateWin()

		local paidWinningSymbols = a2 and a2.paidWinningSymbols

		if paidWinningSymbols then
			local list = {}

			for i, winningLine in ipairs(slotMachine.result.winningLines or {}) do
				if paidWinningSymbols[winningLine] ~= slotMachine.result.symbolsByLine[winningLine] then
					list[#list + 1] = winningLine
				end
			end

			slotMachine.result.winningLines = list
			slotMachine.result.newWinningLines = list
			slotMachine.result.symbol = list[1] and slotMachine.result.symbolsByLine[list[1]] or nil
			slotMachine.result.won = #list > 0
		end

		slotMachine.result.won = slotMachine.result.won or a2 and a2.nudgeWon == true
		slotMachine.result._corePostEvaluateComplete = true
		slotMachine.spin.active = true
		slotMachine._cellIconMorphImpactDelay = 0
	end

	function instance.startCellIconMorph(slotMachine, row, col, a2, a3)
		if require("src.game.stone").blocksAssists(slotMachine) then
			return false, "stone"
		end

		row = tonumber(row)
		col = tonumber(col)

		if not row or row < 1 or row > (slotMachine.ui and slotMachine.ui.slot and slotMachine.ui.slot.rows or 0) then
			return false
		end

		if not col or col < 1 or col > (slotMachine.ui and slotMachine.ui.slot and slotMachine.ui.slot.cols or 0) then
			return false
		end

		if not a2 then
			return false
		end

		slotMachine.grid = slotMachine.grid or {}
		slotMachine.grid[row] = slotMachine.grid[row] or {}
		slotMachine.reels[col] = slotMachine.reels[col] or {}

		local reels = slotMachine.reels[col]

		reels.finalSymbols = reels.finalSymbols or {
			slotMachine.grid[1] and slotMachine.grid[1][col],
			slotMachine.grid[2] and slotMachine.grid[2][col],
			slotMachine.grid[3] and slotMachine.grid[3][col]
		}

		local duration = math.max(0.1, tonumber(a3 and a3.duration or 0.52) or 0.52)

		slotMachine._cellIconMorph = {
			nextCycleT = 0,
			t = 0,
			phase = "cycle",
			row = row,
			col = col,
			targetSymbol = a2,
			dur = duration,
			cycleInterval = math.max(0.025, tonumber(a3 and a3.cycleInterval or 0.045) or 0.045),
			windupDur = math.max(0.1, tonumber(a3 and a3.windupDur or 0.28) or 0.28),
			slamDur = math.max(0.1, tonumber(a3 and a3.slamDur or 0.22) or 0.22),
			impactDur = math.max(0.1, tonumber(a3 and a3.impactDur or 0.3) or 0.3),
			settleDelay = math.max(0, tonumber(a3 and a3.settleDelay or 0.08) or 0.08),
			paidWinningSymbols = a3 and a3.paidWinningSymbols,
			nudgeWon = a3 and a3.nudgeWon
		}
		reels.cellMorph = {
			phase = "cycle",
			active = true,
			t = 0,
			row = row,
			dur = duration,
			windupDur = slotMachine._cellIconMorph.windupDur,
			slamDur = slotMachine._cellIconMorph.slamDur,
			impactDur = slotMachine._cellIconMorph.impactDur
		}
		slotMachine.result.newWinningLines = nil
		slotMachine.result.allWinningLinesAfterNudge = nil
		slotMachine.spin.active = true
		slotMachine.spin.started = true
		slotMachine.spin.t = 0
		slotMachine.result.checked = false
		slotMachine.result.won = false
		slotMachine.result.winningLines = nil
		slotMachine.result.symbol = nil
		slotMachine.result.awarded = false
		slotMachine.result.highlightActive = false
		slotMachine.result.fxStarted = false
		slotMachine.result.winSeq = nil
		slotMachine.result.visibleWinningLines = nil

		return true
	end

	local v2 = {
		{
			{
				1,
				1
			},
			{
				1,
				2
			},
			{
				1,
				3
			}
		},
		{
			{
				2,
				1
			},
			{
				2,
				2
			},
			{
				2,
				3
			}
		},
		{
			{
				3,
				1
			},
			{
				3,
				2
			},
			{
				3,
				3
			}
		},
		{
			{
				1,
				1
			},
			{
				2,
				2
			},
			{
				3,
				3
			}
		},
		{
			{
				1,
				3
			},
			{
				2,
				2
			},
			{
				3,
				1
			}
		},
		{
			{
				1,
				1
			},
			{
				2,
				1
			},
			{
				3,
				1
			}
		},
		{
			{
				1,
				2
			},
			{
				2,
				2
			},
			{
				3,
				2
			}
		},
		{
			{
				1,
				3
			},
			{
				2,
				3
			},
			{
				3,
				3
			}
		}
	}

	local function fn3(a2, column)
		local v3 = v2[a2]

		if not v3 then
			return false
		end

		for i, item in ipairs(v3) do
			if item[2] == column then
				return true
			end
		end

		return false
	end

	local function fn4(grid)
		local list = {}
		local v3 = {}
		local v4

		for i, item in ipairs(v2) do
			local sA = grid[item[1][1]][item[1][2]]
			local sB = grid[item[2][1]][item[2][2]]
			local sC = grid[item[3][1]][item[3][2]]
			local v5 = matchLineSymbols(sA, sB, sC)

			if v5 then
				table.insert(list, i)

				v3[i] = v5
				v4 = v4 or v5
			end
		end

		return list, v4, v3
	end

	function instance.getWinningLinesDefinition(a2)
		return v2
	end

	function instance.evaluateGrid(grid, grid2)
		return fn4(grid2)
	end

	function instance.hasJackpotResult(slotMachine)
		return M.isJackpotResult(slotMachine.result, nil, slotMachine.grid)
	end

	function instance.claimJackpot(slotMachine)
		if not M.isJackpotGrid(slotMachine.grid) then
			return false
		end

		local v3 = slotMachine:ensurePayoutTokens()
		local list = {}

		for i = 1, 3 do
			for j = 1, 3 do
				list[#list + 1] = tostring(v3.ids[i][j])
			end
		end

		local joined = table.concat(list, ",")

		if v3.jackpotKey == joined then
			return false
		end

		v3.jackpotKey = joined

		return true
	end

	function instance.sequenceJackpot(self, a2)
		if type(a2) ~= "table" then
			return false
		end

		if a2.jackpot == nil then
			a2.jackpot = false

			for i, step in ipairs(a2.steps or {}) do
				if step and step.lineId and step.lineId >= 1 and step.lineId <= 5 then
					a2.jackpot = self:claimJackpot() == true

					break
				end
			end
		end

		return a2.jackpot == true
	end

	function instance.getProtectedSpinCells(self)
		local v3 = {}
		local coreSpinMods = self._coreSpinMods or {}
		local lockedReels = coreSpinMods.lockedReels

		if type(lockedReels) == "table" then
			for k, v in pairs(lockedReels) do
				if v then
					for i = 1, 3 do
						v3[tostring(i) .. ":" .. tostring(k)] = true
					end
				end
			end
		end

		local forceJokerCells = coreSpinMods.forceJokerCells

		if type(forceJokerCells) ~= "table" or not (#forceJokerCells > 0) then
			local forceJokerCell2 = coreSpinMods.forceJokerCell

			if forceJokerCell2 and forceJokerCell2.row and forceJokerCell2.col then
				v3[tostring(forceJokerCell2.row) .. ":" .. tostring(forceJokerCell2.col)] = true
			end
		else
			for j, forceJokerCell in ipairs(forceJokerCells) do
				if forceJokerCell and forceJokerCell.row and forceJokerCell.col then
					v3[tostring(forceJokerCell.row) .. ":" .. tostring(forceJokerCell.col)] = true
				end
			end
		end

		for i2, forceCell in ipairs(type(coreSpinMods.forceCells) == "table" and coreSpinMods.forceCells or {}) do
			if forceCell and forceCell.row and forceCell.col then
				v3[tostring(forceCell.row) .. ":" .. tostring(forceCell.col)] = true
			end
		end

		return v3
	end

	function instance.ensurePayoutTokens(slotMachine)
		local payoutTokens = slotMachine._payoutTokens

		if not payoutTokens then
			payoutTokens = {
				nextId = 0,
				ids = {
					{},
					{},
					{}
				},
				symbols = {
					{},
					{},
					{}
				},
				paid = {}
			}
			slotMachine._payoutTokens = payoutTokens
		end

		for i = 1, 3 do
			for j = 1, 3 do
				local grid = slotMachine.grid and slotMachine.grid[i] and slotMachine.grid[i][j]

				if not payoutTokens.ids[i][j] or payoutTokens.symbols[i][j] ~= grid then
					payoutTokens.nextId = payoutTokens.nextId + 1
					payoutTokens.ids[i][j] = payoutTokens.nextId
					payoutTokens.symbols[i][j] = grid
				end
			end
		end

		return payoutTokens
	end

	function instance.payoutTokenKey(self, a2)
		local v3 = self:ensurePayoutTokens()
		local v4 = v2[a2]
		local v5 = {}

		if not v4 then
			return nil
		end

		for i, item in ipairs(v4) do
			v5[i] = v3.ids[item[1]][item[2]]
		end

		table.sort(v5)

		return table.concat(v5, ":")
	end

	function instance.recordPaidWinningLines(self, a2)
		local v3 = self:ensurePayoutTokens()

		for i, item in ipairs(a2 or {}) do
			local v4 = self:payoutTokenKey(item)

			if v4 then
				v3.paid[v4] = true
			end
		end
	end

	function instance.unpaidWinningLines(self, a2)
		local v3 = self:ensurePayoutTokens()
		local list = {}

		for i, item in ipairs(a2 or {}) do
			if not v3.paid[self:payoutTokenKey(item)] then
				list[#list + 1] = item
			end
		end

		return list
	end

	function instance.carryPayoutTokens(self, a2)
		local v3 = self:ensurePayoutTokens()
		local v4 = {
			{},
			{},
			{}
		}
		local v5 = {
			{},
			{},
			{}
		}

		for i = 1, 3 do
			for j = 1, 3 do
				local v6 = i
				local v7 = j

				if a2.sources then
					local sources = a2.sources[i] and a2.sources[i][j]

					v6, v7 = sources and sources[1], sources and sources[2]
				elseif a2.dropMap and a2.dropMap[j] and a2.dropMap[j][i] then
					local dropMap = a2.dropMap[j][i]

					v6 = not dropMap.isNew and dropMap.fromRow or nil
				elseif a2.moved and a2.moved[j] then
					v6 = nil

					for k, v in pairs(a2.moved[j]) do
						if v == i then
							v6 = k

							break
						end
					end
				end

				local ids = v6 and v7 and v3.ids[v6] and v3.ids[v6][v7]

				if not ids then
					v3.nextId = v3.nextId + 1
					ids = v3.nextId
				end

				v4[i][j], v5[i][j] = ids, a2.finalGrid[i][j]
			end
		end

		v3.ids, v3.symbols = v4, v5
	end

	function instance.swapPayoutTokens(slotMachine, a2, a3)
		local payoutTokens = slotMachine._payoutTokens

		if not payoutTokens then
			return
		end

		payoutTokens.ids[2][2], payoutTokens.ids[a2][a3] = payoutTokens.ids[a2][a3], payoutTokens.ids[2][2]
		payoutTokens.symbols[2][2], payoutTokens.symbols[a2][a3] = slotMachine.grid[2][2], slotMachine.grid[a2][a3]
	end

	function instance.replacePayoutToken(slotMachine, a2, a3)
		local v3 = slotMachine:ensurePayoutTokens()

		v3.nextId = v3.nextId + 1
		v3.ids[a2][a3] = v3.nextId
		v3.symbols[a2][a3] = slotMachine.grid[a2][a3]
	end

	function instance.queueWitchTorchReroll(slotMachine, a2, a3)
		if require("src.game.stone").blocksAssists(slotMachine) then
			return false, "stone"
		end

		if slotMachine._witchTorchPending or not slotMachine.grid or not a2 or not a2.checked or not a2.won then
			return false
		end

		local v3 = fn4(slotMachine.grid)

		if #v3 == 0 then
			return false
		end

		if M.isJackpotResult(a2, v3, slotMachine.grid) then
			return false, "jackpot"
		end

		local v4 = {}

		for i, item in ipairs(v3) do
			for j, item2 in ipairs(v2[item]) do
				v4[item2[1] .. ":" .. item2[2]] = true
			end
		end

		local goldenCell = slotMachine._coreSpinMods and slotMachine._coreSpinMods.goldenCell

		for k = 1, 3 do
			for i2 = 1, 3 do
				local grid = slotMachine.grid[k][i2]

				if grid == JOKER_SYMBOL or grid == "J" or goldenCell and tonumber(goldenCell.row) == k and tonumber(goldenCell.col) == i2 then
					v4[k .. ":" .. i2] = true
				end
			end
		end

		slotMachine._witchTorchPending = {
			protectedCells = v4,
			waveId = tonumber(a3 or 0) or 0
		}

		return true
	end

	function instance.resolveWitchTorchReroll(slotMachine)
		if require("src.game.stone").blocksAssists(slotMachine) then
			return false, "stone"
		end

		local witchTorchPending = slotMachine._witchTorchPending

		if not witchTorchPending or not slotMachine.result or not slotMachine.result.awarded then
			return false
		end

		if slotMachine.spin.active or slotMachine:isNudging() or slotMachine.result.winSeq and slotMachine.result.winSeq.active or slotMachine._copycapPending or slotMachine._cellIconMorph or slotMachine._cellIconMorphImpactDelay or slotMachine._doubleLedgerCascade and slotMachine._doubleLedgerCascade.active or slotMachine._luckyNail and slotMachine._luckyNail.active or slotMachine.ui and slotMachine.ui._preSpinSeq and slotMachine.ui._preSpinSeq.active then
			return false
		end

		local plan = witchTorchPending.plan

		if not plan then
			plan = {
				finalGrid = {
					{},
					{},
					{}
				},
				sources = {
					{},
					{},
					{}
				}
			}

			local jokerChance = tonumber(slotMachine._coreSpinMods and slotMachine._coreSpinMods.jokerChance or 0) or 0
			local list = {}

			for i = 1, 3 do
				for j = 1, 3 do
					if witchTorchPending.protectedCells[i .. ":" .. j] then
						plan.finalGrid[i][j], plan.sources[i][j] = slotMachine.grid[i][j], {
							i,
							j
						}
					else
						plan.finalGrid[i][j] = rollSymbol(jokerChance)
						list[#list + 1] = {
							i,
							j,
							slotMachine.grid[i][j],
							plan.finalGrid[i][j]
						}
					end
				end
			end

			witchTorchPending.plan, witchTorchPending.burnT, witchTorchPending.burnDur = plan, 0, 0

			if type(slotMachine.onWitchTorchBurn) == "function" then
				local ok, res = pcall(slotMachine.onWitchTorchBurn, list, witchTorchPending)

				witchTorchPending.burnDur = ok and math.max(0, tonumber(res) or 0) or 0
			end

			if witchTorchPending.burnDur > 0 then
				return false
			end
		elseif (witchTorchPending.burnT or 0) < (witchTorchPending.burnDur or 0) then
			return false
		end

		slotMachine._witchTorchPending = nil

		slotMachine:carryPayoutTokens(plan)

		slotMachine._payoutTokens.torchUsed = true
		slotMachine.grid = plan.finalGrid

		for k, reel in ipairs(slotMachine.reels or {}) do
			reel.finalSymbols = {
				slotMachine.grid[1][k],
				slotMachine.grid[2][k],
				slotMachine.grid[3][k]
			}
		end

		local v3, v4, v5 = fn4(slotMachine.grid)
		local v6 = slotMachine:unpaidWinningLines(v3)
		local result = slotMachine.result

		slotMachine.result = {
			checked = true,
			_witchTorchReroll = true,
			_corePostEvaluateComplete = true,
			fxStarted = false,
			hd = 0.35,
			ht = 0,
			highlightActive = false,
			awarded = false,
			won = #v6 > 0,
			winningLines = v6,
			newWinningLines = v6,
			allWinningLinesAfterTorch = v3,
			symbolsByLine = v5,
			symbol = v6[1] and v5[v6[1]] or v4,
			_winPityWaveId = result._winPityWaveId
		}
		slotMachine.result._jackpot = M.isJackpotResult(slotMachine.result, v3, slotMachine.grid)
		slotMachine.previousWinningLines = v3

		if type(slotMachine.onWitchTorchComplete) == "function" then
			pcall(slotMachine.onWitchTorchComplete, slotMachine.result)
		end

		if #v6 > 0 then
			slotMachine:recordPaidWinningLines(v6)

			if type(slotMachine.onWin) == "function" then
				pcall(slotMachine.onWin, slotMachine.result)
			end

			slotMachine.result.highlightActive, slotMachine.result.fxStarted = true, true
		end

		slotMachine.result.awarded = true

		return true
	end

	function instance.canRotateTricksterCube(slotMachine)
		if not slotMachine.grid or not slotMachine.result or not slotMachine.result.checked or slotMachine._witchTorchPending then
			return false
		end

		if slotMachine:hasJackpotResult() then
			return false
		end

		if slotMachine.spin and slotMachine.spin.active or slotMachine:isNudging() then
			return false
		end

		if slotMachine.result.winSeq and slotMachine.result.winSeq.active then
			return false
		end

		if slotMachine._doubleLedgerCascade or slotMachine._doubleLedgerCascadePending or slotMachine._luckyNail or slotMachine._copycapPending or slotMachine._cellIconMorph or slotMachine._cellIconMorphImpactDelay then
			return false
		end

		if slotMachine.ui and slotMachine.ui._preSpinSeq and slotMachine.ui._preSpinSeq.active then
			return false
		end

		return true
	end

	function instance.rotateTricksterCube(slotMachine, a2, a3)
		if require("src.game.stone").blocksAssists(slotMachine) then
			return false, "stone"
		end

		if not slotMachine:canRotateTricksterCube() then
			return nil
		end

		local tricksterCubePlan = require("src.game.cores").trickster_cube.plan(slotMachine.grid, a2, a3)

		if not tricksterCubePlan then
			return nil
		end

		if slotMachine.result.awarded then
			slotMachine:recordPaidWinningLines(slotMachine.result.newWinningLines or slotMachine.result.winningLines)
		end

		local v3 = {}

		for i, item in ipairs((fn4(slotMachine.grid))) do
			v3[item] = slotMachine:payoutTokenKey(item)
		end

		slotMachine:carryPayoutTokens(tricksterCubePlan)

		slotMachine.grid = tricksterCubePlan.finalGrid
		slotMachine._payoutTokens.cubeUsed = true

		local goldenCell = slotMachine._coreSpinMods and slotMachine._coreSpinMods.goldenCell
		local row = goldenCell and tonumber(goldenCell.row)
		local col = goldenCell and tonumber(goldenCell.col)

		if row and col and row >= tricksterCubePlan.row and row <= tricksterCubePlan.row + 1 and col >= tricksterCubePlan.col and col <= tricksterCubePlan.col + 1 then
			goldenCell.row, goldenCell.col = tricksterCubePlan.row + col - tricksterCubePlan.col, tricksterCubePlan.col + 1 - (row - tricksterCubePlan.row)
		end

		for j, reel in ipairs(slotMachine.reels or {}) do
			reel.finalSymbols = {
				slotMachine.grid[1][j],
				slotMachine.grid[2][j],
				slotMachine.grid[3][j]
			}
		end

		local v4, v5, v6 = fn4(slotMachine.grid)
		local list = {}

		for k, item2 in ipairs(v4) do
			if v3[item2] ~= slotMachine:payoutTokenKey(item2) then
				list[#list + 1] = item2
			end
		end

		slotMachine.result = {
			checked = true,
			_tricksterCube = true,
			_corePostEvaluateComplete = true,
			fxStarted = false,
			hd = 0.35,
			ht = 0,
			highlightActive = false,
			awarded = false,
			won = #list > 0,
			winningLines = list,
			newWinningLines = list,
			allWinningLinesAfterCube = v4,
			symbolsByLine = v6,
			symbol = list[1] and v6[list[1]] or v5,
			_winPityWaveId = slotMachine.result._winPityWaveId
		}
		slotMachine.result._jackpot = M.isJackpotResult(slotMachine.result, v4, slotMachine.grid)
		slotMachine.previousWinningLines = v4

		if type(slotMachine.onTricksterCubeComplete) == "function" then
			pcall(slotMachine.onTricksterCubeComplete, slotMachine.result)
		end

		if #list > 0 then
			slotMachine:recordPaidWinningLines(list)

			if type(slotMachine.onWin) == "function" then
				pcall(slotMachine.onWin, slotMachine.result)
			end

			slotMachine.result.highlightActive, slotMachine.result.fxStarted = true, true
		end

		slotMachine.result.awarded = true

		return slotMachine.result
	end

	function instance.evaluateWin(slotMachine)
		local grid = slotMachine.grid
		local v3, v4, v5 = fn4(grid)

		slotMachine.result.checked = true
		slotMachine.result.won = #v3 > 0
		slotMachine.result.winningLines = v3
		slotMachine.result.symbol = v4
		slotMachine.result.symbolsByLine = v5
		slotMachine.result._jackpot = M.isJackpotResult(slotMachine.result, v3, slotMachine.grid)

		slotMachine:ensurePayoutTokens()

		slotMachine.previousWinningLines = v3

		return slotMachine.result
	end

	function instance.startDoubleLedgerCascade(slotMachine, a2)
		if require("src.game.stone").blocksAssists(slotMachine) then
			return false, "stone"
		end

		if slotMachine._witchTorchPending then
			return false, "witch_torch"
		end

		local valType = type(a2) == "table" and a2 or {
			a2
		}
		local list = {}
		local seen = {}

		for i, item in ipairs(valType) do
			local v3 = math.floor(tonumber(item or 0) or 0)

			if v2[v3] and not seen[v3] then
				seen[v3] = true

				table.insert(list, v3)
			end
		end

		if #list == 0 or not slotMachine.grid then
			return false, "bad_line"
		end

		if slotMachine._doubleLedgerCascade and slotMachine._doubleLedgerCascade.active then
			return false, "active"
		end

		slotMachine.result._jackpot = slotMachine:hasJackpotResult()

		local grid = {}
		local grid2 = {}
		local v4 = {}
		local v5 = {}

		for j = 1, 3 do
			grid[j], grid2[j] = {}, {}

			for k = 1, 3 do
				grid[j][k] = slotMachine.grid[j][k]
			end
		end

		for i2, item2 in ipairs(list) do
			for i3, item3 in ipairs(v2[item2]) do
				local v6 = item3[1]
				local v7 = item3[2]

				v4[tostring(v6) .. ":" .. tostring(v7)] = true
				v5[v7] = v5[v7] or {}
				v5[v7][v6] = true
			end
		end

		local grid3 = {}
		local jokerChance = tonumber(slotMachine._coreSpinMods and slotMachine._coreSpinMods.jokerChance or 0) or 0

		for i4 = 1, 3 do
			grid3[i4] = {}

			local v8 = v5[i4]

			if not v8 then
				for i5 = 1, 3 do
					grid2[i5][i4] = grid[i5][i4]
				end
			else
				local v9 = 3

				for i6 = 3, 1, -1 do
					if not v8[i6] then
						grid2[v9][i4] = grid[i6][i4]
						grid3[i4][v9] = {
							isNew = false,
							fromRow = i6
						}
						v9 = v9 - 1
					end
				end

				local v10 = v9

				for i7 = 1, v10 do
					grid2[i7][i4] = rollSymbol(jokerChance)
					grid3[i4][i7] = {
						isNew = true,
						fromRow = i7 - v10
					}
				end
			end
		end

		local v11 = fn4(grid)

		slotMachine._doubleLedgerCascade = {
			active = true,
			vanishDur = 0.3,
			dropTravelDur = 0.42,
			impactDur = 0.12,
			phase = "vanish",
			dropDur = 0.54,
			dropContactRatio = 0.76,
			dropStagger = 0.075,
			t = 0,
			dropImpactPlayed = {},
			lineId = list[1],
			lineIds = list,
			targetCells = v4,
			oldGrid = grid,
			finalGrid = grid2,
			dropMap = grid3,
			beforeWinningLines = v11
		}

		return true
	end

	function instance.drawBlastIncoming(self, excludeSymbol, a2)
		if excludeSymbol then
			return pickWeightedSymbol(excludeSymbol)
		end

		local jokerChance = self._coreSpinMods and self._coreSpinMods.jokerChance

		if jokerChance == nil then
			jokerChance = require("src.game.cores").getJokerChance(a2)
		end

		return rollSymbol(jokerChance)
	end

	function instance.prepareOracleHandMirror(slotMachine, a2)
		if not slotMachine.grid or slotMachine.spin and slotMachine.spin.active or slotMachine:isNudging() or slotMachine._witchTorchPending or slotMachine._copycapPending or slotMachine._cellIconMorph or slotMachine._doubleLedgerCascade and slotMachine._doubleLedgerCascade.active or require("src.game.stone").blocksAssists(slotMachine) or slotMachine:hasJackpotResult() then
			return nil
		end

		return require("src.game.cores").oracle_hand_mirror.prepare(a2, function()
			return slotMachine:drawBlastIncoming(nil, a2)
		end)
	end

	function instance.startBlast(slotMachine, symbol, opts)
		if require("src.game.stone").blocksAssists(slotMachine) then
			return false, "stone"
		end

		opts = opts or {}

		if slotMachine._witchTorchPending then
			return false, "witch_torch"
		end

		if slotMachine.ui and slotMachine.ui._preSpinSeq and slotMachine.ui._preSpinSeq.active then
			return false, "core_activation"
		end

		if slotMachine.spin and slotMachine.spin.active then
			return false, "spinning"
		end

		if slotMachine._doubleLedgerCascade and slotMachine._doubleLedgerCascade.active then
			return false, "double_ledger_cascade"
		end

		if slotMachine._luckyNail and slotMachine._luckyNail.active then
			return false, "lucky_nail"
		end

		if slotMachine.result and slotMachine.result._luckyNailResolved then
			return false, "lucky_nail_resolved"
		end

		if slotMachine._copycapPending or slotMachine._cellIconMorph then
			return false, "copycap"
		end

		if slotMachine:hasJackpotResult() and not opts.burstberry then
			return false, "jackpot"
		end

		if not slotMachine.grid then
			return false, "no_grid"
		end

		local Machines = require("src.game.machines")

		if opts.burstberry then
			if not require("src.game.cores").burstberry.canUse(slotMachine.grid, symbol, opts.waveId) then
				return false, "burstberry"
			end

			opts = {
				burstberry = true,
				waveId = opts.waveId,
				origin = opts.origin,
				fuseDur = opts.fuseDur
			}
		end

		if opts.row then
			if not Machines.blastableRow(slotMachine.grid, tonumber(opts.row)) then
				return false, "not_blastable"
			end
		elseif not Machines.blastable(slotMachine.grid, symbol, opts) then
			return false, "not_blastable"
		end

		local waveId = opts.waveId or slotMachine._coreSpinMods and slotMachine._coreSpinMods.oracleHandMirror and slotMachine._coreSpinMods.oracleHandMirror.waveId
		local burstberry = not opts.cleanPowder and not opts.burstberry and slotMachine:prepareOracleHandMirror(waveId) or nil
		local v3 = {}

		for k, v in pairs(opts) do
			v3[k] = v
		end

		v3.firstIncomingByCol = burstberry and burstberry.firstIncomingByCol or nil

		local v4 = Machines.planBlast(slotMachine.grid, symbol, function(a2, a3, a4)
			return slotMachine:drawBlastIncoming(a4, waveId)
		end, v3)

		if v4.primaryRemoved <= 0 then
			return false, "no_targets"
		end

		if not opts.burstberry and not opts.keg then
			local v5 = symbol

			if opts.row then
				local origin = opts.origin
				local oldGrid = v4.oldGrid

				v5 = origin and oldGrid[tonumber(origin.row)] and oldGrid[tonumber(origin.row)][tonumber(origin.col)]

				if not Machines.BLAST_SYMBOLS[v5] then
					v5 = nil

					for i = 1, 3 do
						local cell = oldGrid[tonumber(opts.row)] and oldGrid[tonumber(opts.row)][i]

						if Machines.BLAST_SYMBOLS[cell] then
							v5 = cell

							break
						end
					end
				end
			end

			if v5 then
				require("src.game.cores").spore_shroom.noteBlast(waveId, v5)
			end
		end

		if not opts.burstberry then
			require("src.game.cores").oracle_hand_mirror.consume(waveId)
		end

		if opts.burstberry then
			require("src.game.cores").burstberry.consume(waveId)
		end

		local seen = {}
		local v6

		for j = 1, 3 do
			for i2 = 1, 3 do
				if v4.targetCells[tostring(i2) .. ":" .. tostring(j)] then
					seen[j] = true
					v6 = j
				end
			end
		end

		local candidates = {}

		for idx in pairs(v4.targetCells) do
			local v7, v8 = idx:match("^(%d+):(%d+)$")

			if v7 then
				candidates[#candidates + 1] = {
					row = tonumber(v7),
					col = tonumber(v8),
					key = idx
				}
			end
		end

		local row = opts and opts.origin and tonumber(opts.origin.row)
		local col = opts and opts.origin and tonumber(opts.origin.col)

		table.sort(candidates, function(a, b)
			local v14 = row and col and (a.row - row)^2 + (a.col - col)^2 or 0
			local v15 = row and col and (b.row - row)^2 + (b.col - col)^2 or 0

			if v14 ~= v15 then
				return v14 < v15
			end

			if a.row ~= b.row then
				return a.row < b.row
			end

			return a.col < b.col
		end)

		local v9 = #candidates > 1 and math.max(0.085, math.min(0.15, 0.42 / (#candidates - 1))) or 0
		local v10 = {}
		local v11 = opts.extraCell and tostring(opts.extraCell.row) .. ":" .. tostring(opts.extraCell.col) or nil

		for i3, item in ipairs(candidates) do
			if item.key == v11 then
				table.insert(candidates, table.remove(candidates, i3))

				break
			end
		end

		local v12 = 0

		for i4, item2 in ipairs(candidates) do
			if item2.key == v11 then
				item2.delay = v12 + v9
			else
				item2.delay = opts.row and col and math.abs(item2.col - col) * v9 or (i4 - 1) * v9
			end

			v12 = math.max(v12, item2.delay)
			v10[item2.key] = item2.delay
		end

		local v13 = 0.3

		slotMachine._doubleLedgerCascade = {
			t = 0,
			dropTravelDur = 0.42,
			impactDur = 0.12,
			active = true,
			dropDur = 0.54,
			dropContactRatio = 0.76,
			dropStagger = 0.075,
			kind = "blast",
			phase = "fuse",
			fuseDur = tonumber(opts and opts.fuseDur) or 0.4,
			popOrder = candidates,
			popDelay = v10,
			popGap = v9,
			popDur = v13,
			vanishDur = (#candidates > 0 and candidates[#candidates].delay or 0) + v13,
			dropImpactPlayed = {},
			symbol = symbol,
			selectedSymbol = symbol,
			waveId = tonumber(waveId) or 0,
			burstberry = opts.burstberry == true,
			greatExplosion = opts.greatExplosion == true or opts.isGreatExplosion == true,
			primaryTargetCells = v4.primaryTargetCells,
			row = opts.row and tonumber(opts.row) or nil,
			originCol = col,
			extraCell = opts.extraCell,
			rise = opts.rise == true,
			targetCells = v4.targetCells,
			oldGrid = v4.oldGrid,
			finalGrid = v4.finalGrid,
			dropMap = v4.dropMap,
			moved = v4.moved,
			removed = v4.removed,
			primaryRemoved = v4.primaryRemoved,
			selectedCount = v4.primaryRemoved,
			protectedCell = v4.protectedCell,
			landCols = seen,
			lastLandCol = v6,
			beforeWinningLines = fn4(v4.oldGrid)
		}

		Quest.onBlastUsed()

		if opts.keg then
			require("src.game.run_report").note("blast", symbol, "keg")
		else
			require("src.game.run_report").note("blast", symbol)
		end

		if not opts.keg and not opts.burstberry then
			require("src.game.achievements").onAssist()
		end

		return true, "started"
	end

	function instance.carryGoldenCellThroughBlast(self, a2)
		local coreSpinMods = self._coreSpinMods
		local goldenCell = coreSpinMods and coreSpinMods.goldenCell

		if not goldenCell or not a2 then
			return
		end

		local row = tonumber(goldenCell.row)
		local col = tonumber(goldenCell.col)
		local moved = a2.moved and col and a2.moved[col] and a2.moved[col][row]

		if not moved then
			coreSpinMods.goldenCell = nil
		else
			goldenCell.row = moved
		end
	end

	function instance.completeBlast(slotMachine, a2, a3, a4, a5, a6)
		a2.resolved = true

		if a2.burstberry then
			local result = slotMachine.result

			slotMachine.result = {
				won = true,
				_burstberryBaseCount = 2,
				_burstberry = true,
				checked = true,
				winningLines = {
					0
				},
				newWinningLines = {
					0
				},
				symbol = a2.selectedSymbol,
				symbolsByLine = {
					[0] = a2.selectedSymbol
				},
				_winPityWaveId = result and result._winPityWaveId
			}
			a4, a5, a6 = {
				0
			}, slotMachine.result.symbolsByLine, a2.selectedSymbol
		else
			slotMachine.result._burstberry, slotMachine.result._burstberryBaseCount = nil
		end

		a2.newRewardWinningLines = a4
		slotMachine.result.checked = true
		slotMachine.result.won = #a4 > 0
		slotMachine.result.winningLines = a4
		slotMachine.result.newWinningLines = a4
		slotMachine.result.allWinningLinesAfterNudge = a3
		slotMachine.result._jackpot = not a2.burstberry and M.isJackpotResult(slotMachine.result, a3, slotMachine.grid)
		slotMachine.result.symbol = a4[1] and a5[a4[1]] or a6
		slotMachine.result.symbolsByLine = a5
		slotMachine.result.awarded = false
		slotMachine.result.fxStarted = false
		slotMachine.result.highlightActive = false
		slotMachine.result.ht = 0
		slotMachine.result.winSeq = nil
		slotMachine.result.visibleWinningLines = nil
		slotMachine.result._blast = true
		slotMachine.previousWinningLines = a3

		if not a2.burstberry then
			require("src.game.achievements").onBlast(a2.removed, #a4)
		end

		if type(slotMachine.onBlastComplete) == "function" then
			pcall(slotMachine.onBlastComplete, slotMachine.result, #a4 > 0, {
				blastEvent = a2,
				symbol = a2.symbol
			})
		end

		if #a4 > 0 and type(slotMachine.onWin) == "function" then
			slotMachine:recordPaidWinningLines(slotMachine.result.newWinningLines or slotMachine.result.winningLines)
			pcall(slotMachine.onWin, slotMachine.result)

			slotMachine.result.awarded = true
		end
	end

	function instance.annotateNudgePlan(self, opts, opts2)
		local v3 = self:ensurePayoutTokens()

		opts.outgoingTokens = {}

		for i, outgoingCell in ipairs(opts.outgoingCells or {}) do
			opts.outgoingTokens[#opts.outgoingTokens + 1] = {
				id = v3.ids[outgoingCell.row][outgoingCell.col],
				symbol = opts.oldGrid[outgoingCell.row][outgoingCell.col],
				row = outgoingCell.row,
				col = outgoingCell.col
			}
		end

		opts.waveId, opts.spinKey = opts2 and opts2.waveId, opts2 and opts2.spinKey
		opts.spentNudge = not opts2 or opts2.spentNudge ~= false and opts2.isReboundAxisFollowup ~= true and opts2.automatic ~= true

		if opts.cycle then
			v3.cycleUsed = true
		end
	end

	function instance.restoreStoppedReels(slotMachine)
		local cols = slotMachine.ui and slotMachine.ui.slot and slotMachine.ui.slot.cols or 3

		slotMachine.reels = slotMachine.reels or {}

		for i = 1, cols do
			if not slotMachine.reels[i] then
				local grid = slotMachine.grid or {}
				local v3 = {
					grid[1] and grid[1][i],
					grid[2] and grid[2][i],
					grid[3] and grid[3][i]
				}

				slotMachine.reels[i] = {
					speed = 0,
					pos = 0,
					state = "stopped",
					spinning = false,
					t = 0,
					finalSymbols = v3,
					targetFinalSymbols = {
						v3[1],
						v3[2],
						v3[3]
					},
					hit = {
						dur = 0.5,
						amp = 0.2,
						active = false,
						offset = 0,
						squashY = 1,
						squashX = 1,
						t = 0
					}
				}
			end
		end
	end

	function instance.nudgeColumn(slotMachine, a2, opts)
		if require("src.game.stone").blocksAssists(slotMachine) then
			return false, "stone"
		end

		if slotMachine._witchTorchPending then
			return false, "witch_torch"
		end

		a2 = tonumber(a2)

		if not a2 or a2 ~= math.floor(a2) or a2 < 1 or a2 > (slotMachine.ui and slotMachine.ui.slot and slotMachine.ui.slot.cols or 0) then
			return false, "bad_col"
		end

		if slotMachine.ui and slotMachine.ui._preSpinSeq and slotMachine.ui._preSpinSeq.active and not slotMachine:canNudgeBeforeCopycap() then
			return false, "core_activation"
		end

		if slotMachine.spin and slotMachine.spin.active then
			return false, "spinning"
		end

		if slotMachine._doubleLedgerCascade and slotMachine._doubleLedgerCascade.active then
			return false, "double_ledger_cascade"
		end

		if slotMachine._luckyNail and slotMachine._luckyNail.active then
			return false, "lucky_nail"
		end

		if slotMachine.result and slotMachine.result._luckyNailResolved then
			return false, "lucky_nail_resolved"
		end

		if slotMachine:hasJackpotResult() then
			return false, "jackpot"
		end

		if not slotMachine.grid then
			return false, "no_grid"
		end

		if not slotMachine.reels or not slotMachine.reels[a2] then
			return false, "no_reel"
		end

		for i, reel in ipairs(slotMachine.reels) do
			if reel.nudge and reel.nudge.active then
				return false, "nudge_active"
			end
		end

		if Quest and Quest.onNudgeUsed then
			Quest.onNudgeUsed()
		end

		local nudgeButtons = slotMachine.ui and slotMachine.ui.nudgeButtons or {}
		local reelAnimDurSec = tonumber(nudgeButtons.reelAnimDurSec or 0.18) or 0.18

		if reelAnimDurSec <= 0 then
			reelAnimDurSec = 0.01
		end

		local resonoscopeNudgePreview = slotMachine._resonoscopeNudgePreview
		local JesterCandle = require("src.game.cores").jester_candle
		local waveId = opts and opts.waveId
		local machinesPlanNudge = require("src.game.machines").planNudge(slotMachine.grid, a2, function(a3)
			local v6 = waveId and JesterCandle.incoming(a3, waveId, opts)

			if v6 then
				return v6
			end

			local v7 = resonoscopeNudgePreview and tonumber(resonoscopeNudgePreview.col) == a3 and resonoscopeNudgePreview.symbol

			if opts and (opts.direction == -1 or opts.axis == "horizontal" or opts.axis == "row") and (v7 == "Joker" or v7 == "J") then
				v7 = nil
			end

			return v7 or rollSymbol()
		end, opts)

		slotMachine:annotateNudgePlan(machinesPlanNudge, opts)

		if waveId then
			JesterCandle.consume(machinesPlanNudge, waveId)
		end

		slotMachine._resonoscopeNudgePreview = nil

		local v3, v4, v5 = fn4(slotMachine.grid)

		machinesPlanNudge.kind, machinesPlanNudge.active, machinesPlanNudge.t, machinesPlanNudge.dur = "nudge", true, 0, reelAnimDurSec
		machinesPlanNudge.ownerCol, machinesPlanNudge.winningSymbolsBefore = a2, v5
		machinesPlanNudge.oldSymbols, machinesPlanNudge.newSymbol = machinesPlanNudge.oldSymbolsByCol[a2], machinesPlanNudge.newSymbolsByCol[a2]
		machinesPlanNudge.isReboundAxisFollowup = opts and opts.isReboundAxisFollowup == true
		slotMachine.reels[a2].nudge = machinesPlanNudge

		for j, column in ipairs(machinesPlanNudge.columns) do
			if column ~= a2 then
				slotMachine.reels[column].nudge = {
					active = true,
					t = 0,
					kind = "nudge",
					dur = reelAnimDurSec,
					ownerCol = a2,
					direction = machinesPlanNudge.direction,
					cycle = machinesPlanNudge.cycle,
					oldSymbols = machinesPlanNudge.oldSymbolsByCol[column],
					newSymbol = machinesPlanNudge.newSymbolsByCol[column]
				}
			end
		end

		if not machinesPlanNudge.isReboundAxisFollowup then
			require("src.game.run_report").note("nudge", a2)
			require("src.game.achievements").onAssist()
		else
			require("src.game.run_report").note("nudge", a2, "followup")
		end

		return true, "started"
	end

	function instance.startMagicLampShift(slotMachine, cell)
		if require("src.game.stone").blocksAssists(slotMachine) then
			return false, "stone"
		end

		if not cell or not cell.col or not slotMachine.grid or not slotMachine.result or slotMachine.result.won == true then
			return false
		end

		if slotMachine._doubleLedgerCascade or slotMachine._copycapPending or slotMachine._cellIconMorph then
			return false
		end

		for i, reel in ipairs(slotMachine.reels or {}) do
			if reel.nudge and reel.nudge.active then
				return false
			end
		end

		local goldenCell = slotMachine._coreSpinMods and slotMachine._coreSpinMods.goldenCell
		local MagicLamp = require("src.game.cores").magic_lamp
		local v3 = MagicLamp.find(slotMachine.grid, goldenCell)

		if not v3 then
			return false
		end

		local col = v3.col

		if not slotMachine.reels[col] then
			return false
		end

		local machinesPlanNudge = require("src.game.machines").planNudge(slotMachine.grid, col, function()
			return rollSymbol()
		end, {
			direction = v3.direction
		})
		local TIMING = MagicLamp.TIMING

		machinesPlanNudge.kind, machinesPlanNudge.active, machinesPlanNudge.t, machinesPlanNudge.dur = "magic_lamp", true, -TIMING.lead, TIMING.slide
		machinesPlanNudge.antic, machinesPlanNudge.anticRows = TIMING.antic, TIMING.anticRows
		machinesPlanNudge.ownerCol = col
		machinesPlanNudge.oldSymbols, machinesPlanNudge.newSymbol = machinesPlanNudge.oldSymbolsByCol[col], machinesPlanNudge.newSymbolsByCol[col]
		slotMachine.reels[col].nudge = machinesPlanNudge
		slotMachine.spin.active = true

		if type(slotMachine.onMagicLampStart) == "function" then
			pcall(slotMachine.onMagicLampStart)
		end

		return true
	end

	function instance.completeMagicLampShift(slotMachine)
		slotMachine.spin.active = false

		slotMachine:evaluateWin()

		local result = slotMachine.result

		result.newWinningLines = result.winningLines
		result.winSeq, result.visibleWinningLines = nil
		result.awarded, result.fxStarted, result.highlightActive = false, false, false
		result._corePostEvaluateComplete, result._magicLampShifted = true, true
		result._completedCoreRespinKey = "MagicLamp"
		slotMachine.previousWinningLines = result.winningLines

		if type(slotMachine.onPostEvaluate) == "function" then
			pcall(slotMachine.onPostEvaluate, result)
		end

		if result.won and not result.awarded then
			slotMachine:recordPaidWinningLines(result.newWinningLines or result.winningLines)

			if type(slotMachine.onWin) == "function" then
				pcall(slotMachine.onWin, result)
			end

			result.awarded = true
		end

		if result.won and not result.fxStarted then
			result.highlightActive, result.ht, result.fxStarted = true, 0, true
		end

		if type(slotMachine.onSpinEnd) == "function" then
			pcall(slotMachine.onSpinEnd, result)
		end
	end

	local function fn5(slotMachine, reels, a2)
		if not reels or reels._stopSfxPlayed then
			return
		end

		local reelStopSfx = not (slotMachine.ui and slotMachine.ui.pauseOverlayState and slotMachine.ui.pauseOverlayState.active) and (reels.stopSfx or slotMachine.reelStopSfx) or nil

		if reelStopSfx then
			local v3 = 1

			if slotMachine.ui and slotMachine.ui.menuSettings and slotMachine.ui.menuSettings.sfxVolume then
				v3 = slotMachine.ui.menuSettings.sfxVolume
			end

			if reelStopSfx.setVolume then
				reelStopSfx:setVolume(v3 * (reels.stopSfxVolumeMul or 1))
			end

			if reelStopSfx.setPitch then
				reelStopSfx:setPitch(reels.stopSfxPitch or 1.35)
			end

			if reelStopSfx.isPlaying and reelStopSfx:isPlaying() then
				reelStopSfx:stop()
			end

			if reelStopSfx.play then
				reelStopSfx:play()
			end
		end

		if reels.onImpact and not reels._impactCallbackPlayed then
			pcall(reels.onImpact, a2)

			reels._impactCallbackPlayed = true
		end

		reels._stopSfxPlayed = true
	end

	local function fn6(accelTime)
		return 1 - (1 - accelTime) * (1 - accelTime)
	end

	local function fn7(settleTime)
		settleTime = 1 - settleTime

		return 1 - settleTime * settleTime * settleTime
	end

	local function fn8(a2)
		a2 = 1 - a2

		return 1 - a2 * a2 * a2 * a2
	end

	local function fn9(a2)
		if not (a2 < 0.5) then
			return 1 - (-2 * a2 + 2) * (-2 * a2 + 2) / 2
		else
			return 2 * a2 * a2
		end
	end

	function instance.update(slotMachine, dt)
		local witchTorchPending = slotMachine._witchTorchPending

		if witchTorchPending and witchTorchPending.plan then
			witchTorchPending.burnT = (witchTorchPending.burnT or 0) + (dt or 0)
		end

		if slotMachine.result and slotMachine.result.highlightActive then
			slotMachine.result.ht = (slotMachine.result.ht or 0) + dt

			if slotMachine.result.ht >= (slotMachine.result.hd or 0.35) then
				slotMachine.result.highlightActive = false
			end
		end

		local doubleLedgerCascade = slotMachine._doubleLedgerCascade

		if doubleLedgerCascade and doubleLedgerCascade.active then
			doubleLedgerCascade.t = (doubleLedgerCascade.t or 0) + (dt or 0)

			if doubleLedgerCascade.phase == "fuse" and doubleLedgerCascade.t >= (doubleLedgerCascade.fuseDur or 0.4) then
				doubleLedgerCascade.phase = "vanish"
				doubleLedgerCascade.t = 0

				if type(slotMachine.onBlastBurst) == "function" then
					pcall(slotMachine.onBlastBurst, doubleLedgerCascade)
				end
			elseif doubleLedgerCascade.phase == "vanish" and doubleLedgerCascade.t >= (doubleLedgerCascade.vanishDur or 0.3) then
				doubleLedgerCascade.phase = "drop"
				doubleLedgerCascade.t = 0

				slotMachine:carryPayoutTokens(doubleLedgerCascade)

				slotMachine.grid = doubleLedgerCascade.finalGrid

				if doubleLedgerCascade.kind == "blast" then
					slotMachine:carryGoldenCellThroughBlast(doubleLedgerCascade)
				end

				slotMachine:resolveGoldenLeverCell(slotMachine.grid)

				for i = 1, slotMachine.ui.slot.cols or 3 do
					local reels = slotMachine.reels and slotMachine.reels[i]

					if reels then
						reels.finalSymbols = {
							slotMachine.grid[1] and slotMachine.grid[1][i],
							slotMachine.grid[2] and slotMachine.grid[2][i],
							slotMachine.grid[3] and slotMachine.grid[3][i]
						}
					end
				end
			elseif doubleLedgerCascade.phase == "drop" then
				local dropTravelDur = doubleLedgerCascade.dropTravelDur or 0.42
				local dropStagger = doubleLedgerCascade.dropStagger or 0.075
				local dropContactRatio = doubleLedgerCascade.dropContactRatio or 0.76

				for j = 1, slotMachine.ui.slot.cols or 3 do
					local v4 = (j - 1) * dropStagger + dropTravelDur * dropContactRatio
					local v5 = doubleLedgerCascade.kind ~= "blast" or doubleLedgerCascade.landCols and doubleLedgerCascade.landCols[j]
					local v6 = doubleLedgerCascade.kind == "blast" and doubleLedgerCascade.lastLandCol or slotMachine.ui.slot.cols or 3

					if v4 <= doubleLedgerCascade.t and not doubleLedgerCascade.dropImpactPlayed[j] then
						doubleLedgerCascade.dropImpactPlayed[j] = true

						local reels2 = v5 and slotMachine.reels and slotMachine.reels[j]

						if reels2 then
							reels2.hit = reels2.hit or {}
							reels2.hit.active = true
							reels2.hit.t = 0
							reels2.hit.dur = 0.24
							reels2.hit.amp = (doubleLedgerCascade.rise and -1 or 1) * (0.15 + (j == v6 and 0.04 or 0))
							reels2.hit.offset = 0
							reels2.hit.squashX = 1
							reels2.hit.squashY = 1
						end

						if v5 and type(slotMachine.onDoubleLedgerDropImpact) == "function" then
							pcall(slotMachine.onDoubleLedgerDropImpact, j, j == v6)
						end
					end
				end

				if doubleLedgerCascade.t >= (doubleLedgerCascade.dropDur or 0.54) then
					doubleLedgerCascade.phase = "impact"
					doubleLedgerCascade.t = 0
				end
			elseif doubleLedgerCascade.phase == "impact" and doubleLedgerCascade.t >= (doubleLedgerCascade.impactDur or 0.12) then
				local v7, v8, v9 = fn4(slotMachine.grid)
				local seen = {}
				local list = {}

				for k, beforeWinningLine in ipairs(doubleLedgerCascade.beforeWinningLines or {}) do
					seen[beforeWinningLine] = true
				end

				local function fn10(a2)
					local v43 = v2[a2]

					if not v43 then
						return false
					end

					for i24, item5 in ipairs(v43) do
						local v44 = item5[1]
						local v45 = item5[2]
						local dropMap = doubleLedgerCascade.dropMap and doubleLedgerCascade.dropMap[v45] and doubleLedgerCascade.dropMap[v45][v44]

						if dropMap and (dropMap.isNew or dropMap.fromRow ~= v44) then
							return true
						end
					end

					return false
				end

				for i2, item in ipairs(v7 or {}) do
					if not seen[item] or fn10(item) then
						table.insert(list, item)
					end
				end

				if slotMachine._payoutTokens and slotMachine._payoutTokens.cycleUsed then
					list = slotMachine:unpaidWinningLines(list)
				end

				local symbol = v8

				symbol = list[1] and v9 and v9[list[1]] or symbol

				if doubleLedgerCascade.kind ~= "blast" then
					local v10 = {
						fxStarted = false,
						_doubleLedgerCascade = true,
						hd = 0.35,
						ht = 0,
						highlightActive = false,
						awarded = false,
						checked = true,
						won = #list > 0,
						winningLines = list,
						newWinningLines = list,
						allWinningLinesAfterCascade = v7,
						symbol = symbol,
						symbolsByLine = v9,
						_jackpot = slotMachine.result and slotMachine.result._jackpot == true
					}

					v10._jackpot = M.isJackpotResult(v10, v7, slotMachine.grid)
					slotMachine.previousWinningLines = v7
					slotMachine.result = v10
					doubleLedgerCascade.active = false
					slotMachine._doubleLedgerCascade = nil

					if #v7 > 0 then
						local list2 = {}

						for i3, item2 in ipairs(v7) do
							table.insert(list2, item2)
						end

						slotMachine._doubleLedgerCascadePending = {
							chained = true,
							lineId = list2[1],
							lineIds = list2
						}
					end

					if type(slotMachine.onDoubleLedgerCascadeComplete) == "function" then
						pcall(slotMachine.onDoubleLedgerCascadeComplete, v10)
					end
				else
					doubleLedgerCascade.active = false
					slotMachine._doubleLedgerCascade = nil

					slotMachine:completeBlast(doubleLedgerCascade, v7, list, v9, symbol)
				end
			end
		end

		for i4 = 1, slotMachine.ui.slot.cols do
			local reels3 = slotMachine.reels[i4]

			if reels3 and reels3.spinSpark then
				if not reels3.spinning or reels3.state ~= "accelerate" and reels3.state ~= "cruise" then
					reels3.spinSpark = nil
				else
					reels3.spinSpark.t = (reels3.spinSpark.t or 0) + dt
				end
			end

			if reels3 and reels3.hit and reels3.hit.active then
				reels3.hit.t = (reels3.hit.t or 0) + dt

				local dur = reels3.hit.dur or 0.35

				if not (dur <= reels3.hit.t) then
					local v11 = math.max(0, math.min(1, reels3.hit.t / dur))
					local amp = reels3.hit.amp or 0.35

					if v11 < 0.3 then
						local v12 = v11 / 0.3
						local v13 = v12 * v12

						reels3.hit.offset = amp * v13

						local v14 = 0.2 * v13

						reels3.hit.squashX = 1 + v14 * 0.5
						reels3.hit.squashY = 1 - v14
					elseif v11 < 0.65 then
						local v15 = (v11 - 0.3) / 0.35
						local v16 = 1 - (1 - v15) * (1 - v15) * (1 - v15)
						local sinA = math.sin(v15 * math.pi) * 0.15

						reels3.hit.offset = amp * (1 - v16) - sinA * amp

						local v17 = 0.23 * (1 - v15)

						reels3.hit.squashX = 1 - v17
						reels3.hit.squashY = 1 + v17 * 0.4
					else
						local v18 = (v11 - 0.65) / 0.35
						local v19 = 1 - (1 - v18) * (1 - v18) * (1 - v18) * (1 - v18)

						reels3.hit.offset = reels3.hit.offset * (1 - v19)
						reels3.hit.squashX = 1 + (reels3.hit.squashX - 1) * (1 - v19)
						reels3.hit.squashY = 1 + (reels3.hit.squashY - 1) * (1 - v19)
					end
				else
					reels3.hit.active = false
					reels3.hit.offset = 0
					reels3.hit.squashX = 1
					reels3.hit.squashY = 1
				end
			end

			local cellMorph = reels3 and reels3.cellMorph

			if cellMorph and cellMorph.active and cellMorph.phase == "impact" then
				cellMorph.t = (cellMorph.t or 0) + dt

				if cellMorph.t >= (cellMorph.impactDur or 0.3) then
					reels3.cellMorph = nil
				end
			end
		end

		for i5 = 1, slotMachine.ui.slot.cols do
			local reels4 = slotMachine.reels[i5]
			local nudge = reels4 and reels4.nudge

			if nudge and nudge.active and (not nudge.ownerCol or nudge.ownerCol == i5) then
				nudge.t = (nudge.t or 0) + dt

				for i6, column in ipairs(nudge.columns or {
					i5
				}) do
					local nudge2 = slotMachine.reels[column] and slotMachine.reels[column].nudge

					if nudge2 then
						nudge2.t = nudge.t
					end
				end

				if (nudge.dur or 0.18) <= (nudge.t or 0) then
					slotMachine:carryPayoutTokens(nudge)

					slotMachine.grid = nudge.finalGrid

					local seen2 = {}

					for i7, column2 in ipairs(nudge.columns) do
						seen2[column2] = true
						slotMachine.reels[column2].finalSymbols = {
							slotMachine.grid[1][column2],
							slotMachine.grid[2][column2],
							slotMachine.grid[3][column2]
						}
						slotMachine.reels[column2].nudge = nil
					end

					local coreSpinMods = slotMachine._coreSpinMods
					local goldenCell = coreSpinMods and coreSpinMods.goldenCell

					if goldenCell and seen2[tonumber(goldenCell.col)] then
						local row = nudge.moved[tonumber(goldenCell.col)][tonumber(goldenCell.row)]

						if row then
							goldenCell.row = row
						else
							coreSpinMods.goldenCell = nil
						end
					end

					nudge.goldenMoved = true

					if nudge.kind ~= "magic_lamp" then
						local v20, v21, v22 = fn4(slotMachine.grid)
						local list3 = {}
						local list4 = {}

						for i8, item3 in ipairs(v20) do
							local v23 = false

							for i9, column3 in ipairs(nudge.columns) do
								if fn3(item3, column3) then
									v23 = true

									break
								end
							end

							if v23 then
								table.insert(list3, item3)

								if (nudge.winningSymbolsBefore or {})[item3] ~= v22[item3] then
									table.insert(list4, item3)
								end
							end
						end

						if slotMachine._payoutTokens and slotMachine._payoutTokens.cycleUsed then
							list3 = slotMachine:unpaidWinningLines(list3)
							list4 = slotMachine:unpaidWinningLines(list4)
						end

						nudge.resolved = true
						nudge.newRewardWinningLines = list4

						if nudge.kind ~= "magic_lamp" then
							require("src.game.achievements").onNudge(#list3)
						end

						nudge.freshWinningLines = slotMachine:unpaidWinningLines(list3)

						local copycapPending = slotMachine._copycapPending

						if copycapPending and slotMachine.result == copycapPending.result then
							local v24 = {}

							for k2, v in pairs(slotMachine.result) do
								v24[k2] = v
							end

							slotMachine.result = v24
						end

						slotMachine.result.checked = true
						slotMachine.result.won = #list3 > 0
						slotMachine.result.winningLines = list3
						slotMachine.result.allWinningLinesAfterNudge = v20
						slotMachine.result._jackpot = M.isJackpotResult(slotMachine.result, v20, slotMachine.grid)
						slotMachine.result.newWinningLines = list3
						slotMachine.result.symbol = list3[1] and v22[list3[1]] or v21
						slotMachine.result.symbolsByLine = v22
						slotMachine.result.awarded = false
						slotMachine.result.fxStarted = false
						slotMachine.result.highlightActive = false
						slotMachine.result.ht = 0
						slotMachine.result.winSeq = nil
						slotMachine.result.visibleWinningLines = nil
						slotMachine.previousWinningLines = v20

						if type(slotMachine.onNudgeComplete) == "function" then
							pcall(slotMachine.onNudgeComplete, slotMachine.result, #list3 > 0, {
								goldenMoved = true,
								nudgeCol = i5,
								nudgeEvent = nudge,
								isReboundAxisFollowup = nudge.isReboundAxisFollowup == true
							})
						end

						if #list3 > 0 and type(slotMachine.onWin) == "function" then
							slotMachine:recordPaidWinningLines(slotMachine.result.newWinningLines or slotMachine.result.winningLines)
							pcall(slotMachine.onWin, slotMachine.result)

							slotMachine.result.awarded = true
						end

						if copycapPending then
							copycapPending.nudged = true
							copycapPending.nudgeWon = copycapPending.nudgeWon or #list3 > 0

							for i10, item4 in ipairs(list3) do
								copycapPending.paidWinningSymbols[item4] = v22[item4]
							end
						end
					else
						local magicLampTIMING = require("src.game.cores").magic_lamp.TIMING
						local ownerCol = slotMachine.reels[nudge.ownerCol or i5]

						if ownerCol then
							ownerCol.hit = {
								active = true,
								offset = 0,
								squashY = 1,
								squashX = 1,
								t = 0,
								dur = magicLampTIMING.knockDur,
								amp = magicLampTIMING.knockAmp * (nudge.direction == -1 and -1 or 1)
							}
						end

						slotMachine:completeMagicLampShift()
					end
				end
			end
		end

		for i11, reel in ipairs(slotMachine.reels or {}) do
			if reel.nudge and reel.nudge.active and reel.nudge.kind == "magic_lamp" then
				return
			end
		end

		if slotMachine._copycapPending then
			local copycapPending2 = slotMachine._copycapPending

			if not copycapPending2.ready then
				return
			end

			for i12, reel2 in ipairs(slotMachine.reels) do
				if reel2.nudge and reel2.nudge.active then
					return
				end
			end

			if slotMachine.result.winSeq and slotMachine.result.winSeq.active then
				return
			end

			slotMachine.result = copycapPending2.result
			slotMachine._copycapPending = nil
			copycapPending2.opts.paidWinningSymbols = copycapPending2.paidWinningSymbols
			copycapPending2.opts.nudgeWon = copycapPending2.nudgeWon

			local row2 = copycapPending2.row
			local col = copycapPending2.col
			local targetSymbol = copycapPending2.targetSymbol

			if copycapPending2.nudged and type(copycapPending2.opts.recheck) == "function" then
				local v25, v26, v27, v28 = pcall(copycapPending2.opts.recheck, slotMachine.grid)

				if v25 then
					row2, col, targetSymbol = v26, v27, v28
				end
			end

			if not row2 or not col or not targetSymbol then
				slotMachine:endCopycapWithoutCopy(copycapPending2.opts)

				return
			end

			slotMachine:startCellIconMorph(row2, col, targetSymbol, copycapPending2.opts)

			if type(copycapPending2.opts.onStart) == "function" then
				pcall(copycapPending2.opts.onStart)
			end

			return
		end

		if slotMachine._cellIconMorph then
			local cellIconMorph = slotMachine._cellIconMorph

			cellIconMorph.t = (cellIconMorph.t or 0) + (dt or 0)

			local col2 = slotMachine.reels[cellIconMorph.col]

			if col2 and col2.cellMorph then
				col2.cellMorph.t = cellIconMorph.t
			end

			if cellIconMorph.phase == "cycle" then
				if cellIconMorph.t < cellIconMorph.dur then
					if cellIconMorph.t >= (cellIconMorph.nextCycleT or 0) then
						local weightedSymbol = pickWeightedSymbol()
						local count = 0

						while weightedSymbol == cellIconMorph.targetSymbol and count < 8 do
							weightedSymbol = pickWeightedSymbol()
							count = count + 1
						end

						slotMachine.grid[cellIconMorph.row][cellIconMorph.col] = weightedSymbol

						if col2 and col2.finalSymbols then
							col2.finalSymbols[cellIconMorph.row] = weightedSymbol
						end

						local cycleInterval = cellIconMorph.cycleInterval or 0.045
						local dur2 = math.max(0, math.min(1, cellIconMorph.t / math.max(0.001, cellIconMorph.dur)))

						cellIconMorph.nextCycleT = cellIconMorph.t + math.max(0.025, cycleInterval + dur2 * 0.035)
					end

					return
				end

				slotMachine.grid[cellIconMorph.row][cellIconMorph.col] = cellIconMorph.targetSymbol

				slotMachine:resolveGoldenLeverCell(slotMachine.grid)

				if col2 and col2.finalSymbols then
					col2.finalSymbols[cellIconMorph.row] = cellIconMorph.targetSymbol
				end

				cellIconMorph.phase = "windup"
				cellIconMorph.t = 0

				if col2 and col2.cellMorph then
					col2.cellMorph.phase = "windup"
					col2.cellMorph.t = 0
					col2.cellMorph.windupDur = cellIconMorph.windupDur
				end

				return
			end

			if cellIconMorph.phase == "windup" then
				if cellIconMorph.t < cellIconMorph.windupDur then
					return
				end

				cellIconMorph.phase = "slam"
				cellIconMorph.t = 0

				if col2 and col2.cellMorph then
					col2.cellMorph.phase = "slam"
					col2.cellMorph.t = 0
					col2.cellMorph.slamDur = cellIconMorph.slamDur
				end

				return
			end

			if cellIconMorph.phase == "slam" and cellIconMorph.t < cellIconMorph.slamDur then
				return
			end

			slotMachine.grid[cellIconMorph.row][cellIconMorph.col] = cellIconMorph.targetSymbol

			slotMachine:resolveGoldenLeverCell(slotMachine.grid)

			if col2 and col2.finalSymbols then
				col2.finalSymbols[cellIconMorph.row] = cellIconMorph.targetSymbol
			end

			if col2 then
				col2.cellMorph = {
					active = true,
					phase = "impact",
					t = 0,
					row = cellIconMorph.row,
					impactDur = cellIconMorph.impactDur or 0.3
				}
			end

			slotMachine._cellIconMorph = nil

			slotMachine:replacePayoutToken(cellIconMorph.row, cellIconMorph.col)
			slotMachine:evaluateWin()

			if cellIconMorph.paidWinningSymbols then
				local list5 = {}

				for i13, winningLine in ipairs(slotMachine.result.winningLines or {}) do
					if cellIconMorph.paidWinningSymbols[winningLine] ~= slotMachine.result.symbolsByLine[winningLine] then
						list5[#list5 + 1] = winningLine
					end
				end

				slotMachine.result.winningLines = list5
				slotMachine.result.newWinningLines = list5
				slotMachine.result.symbol = list5[1] and slotMachine.result.symbolsByLine[list5[1]] or nil
				slotMachine.result.won = slotMachine.result.won or cellIconMorph.nudgeWon == true
			end

			slotMachine.result._corePostEvaluateComplete = true
			slotMachine.result._copycapApplied = true
			slotMachine._cellIconMorphImpactDelay = math.max(0, tonumber(cellIconMorph.settleDelay or 0.08) or 0.08)

			if type(slotMachine.onCopycapImpact) == "function" then
				pcall(slotMachine.onCopycapImpact, {
					row = cellIconMorph.row,
					col = cellIconMorph.col,
					symbol = cellIconMorph.targetSymbol,
					result = slotMachine.result
				})
			end

			return
		end

		if slotMachine._cellIconMorphImpactDelay then
			slotMachine._cellIconMorphImpactDelay = math.max(0, (slotMachine._cellIconMorphImpactDelay or 0) - (dt or 0))

			if slotMachine._cellIconMorphImpactDelay > 0 then
				return
			end

			slotMachine._cellIconMorphImpactDelay = nil
			slotMachine.spin.active = false

			if type(slotMachine.onPostEvaluate) == "function" then
				pcall(slotMachine.onPostEvaluate, slotMachine.result)
			end

			if slotMachine.result.won and not slotMachine.result.awarded then
				if type(slotMachine.onWin) == "function" then
					slotMachine:recordPaidWinningLines(slotMachine.result.newWinningLines or slotMachine.result.winningLines)
					pcall(slotMachine.onWin, slotMachine.result)
				end

				slotMachine.result.awarded = true
			end

			if slotMachine.result.won and not slotMachine.result.fxStarted then
				slotMachine.result.highlightActive = true
				slotMachine.result.ht = 0
				slotMachine.result.hd = slotMachine.result.hd or 0.35
				slotMachine.result.fxStarted = true
			end

			if type(slotMachine.onSpinEnd) == "function" then
				pcall(slotMachine.onSpinEnd, slotMachine.result)
			end

			return
		end

		if not slotMachine.spin.active then
			return
		end

		if slotMachine._singleReelRespin and not slotMachine._singleReelRespin.started then
			local singleReelRespin = slotMachine._singleReelRespin

			singleReelRespin.delay = math.max(0, (singleReelRespin.delay or 0) - (dt or 0))

			if singleReelRespin.delay > 0 then
				return
			end

			singleReelRespin.started = true

			if singleReelRespin.reels then
				for i14, reel3 in ipairs(singleReelRespin.reels) do
					fn2(slotMachine, reel3.col, reel3.targetFinalSymbols, reel3.timing or singleReelRespin.timing)
				end
			else
				fn2(slotMachine, singleReelRespin.col, singleReelRespin.targetFinalSymbols, singleReelRespin.timing)
			end

			if slotMachine._luckyNail and slotMachine._luckyNail.stopQueued then
				local col3 = slotMachine.reels and slotMachine.reels[slotMachine._luckyNail.col]

				if col3 and col3.manualStop then
					col3.manualStopRequested = true

					if col3.state == "accelerate" then
						col3.state = "cruise"
					end
				end
			end

			slotMachine.spin.t = 0
		end

		slotMachine.spin.t = slotMachine.spin.t + dt

		local v29 = true

		for i15 = 1, slotMachine.ui.slot.cols do
			local reels5 = slotMachine.reels[i15]

			if reels5 and reels5.spinning then
				if reels5.state == "accelerate" then
					reels5.t = reels5.t + dt

					local accelTime = math.min(1, reels5.t / reels5.accelTime)

					reels5.speed = reels5.vmax * fn6(accelTime)
					reels5.pos = reels5.pos + reels5.speed * dt

					if reels5.hammerFate then
						require("src.game.cores").hammer_fate.refreshPassed(reels5, slotMachine.ui.slot.rows)
					end

					if accelTime >= 1 then
						reels5.state = "cruise"
						reels5.t = 0
						reels5.speed = reels5.vmax
					end

					v29 = false
				elseif reels5.state == "cruise" then
					reels5.speed = reels5.vmax
					reels5.pos = reels5.pos + reels5.speed * dt

					if reels5.hammerFate then
						require("src.game.cores").hammer_fate.refreshPassed(reels5, slotMachine.ui.slot.rows)
					end

					if reels5.manualStop and reels5.manualStopRequested then
						local pos = math.floor((reels5.pos or 0) + 0.5)

						local function fn11(a2)
							return (a2 - 1) % reels5.stripLen + 1
						end

						local v30 = {}

						for i16 = 1, 3 do
							local v31 = i16 - pos
							local v32 = fn11(reels5.stripStart + (v31 - 1))

							v30[i16] = reels5.strip[v32]
						end

						reels5.targetFinalSymbols = v30
						reels5.targetShift = pos
						reels5.manualStopRequestPos = reels5.pos
						reels5.pos = pos
						reels5.state = "settle"
						reels5.speed = 0
						reels5.t = 0
						reels5.startPos = pos

						if not reels5.hit then
							reels5.hit = {}
						end

						reels5.hit.active = true
						reels5.hit.t = 0
						reels5.hit.offset = 0
						reels5.hit.squashX = 1
						reels5.hit.squashY = 1

						fn5(slotMachine, reels5, i15)

						v29 = false
					elseif reels5.hammerFate and slotMachine:isHammerFateTimedOut() or not reels5.hammerFate and slotMachine.spin.t >= reels5.stopAt then
						local v33 = 4 + (i15 - 1)
						local v34 = 6 + (i15 - 1)
						local roll = love.math.random(v33, v34)

						reels5.targetShift = math.floor(reels5.pos) + roll

						if reels5.strip and reels5.stripLen and reels5.stripStart then
							local function fn12(a2)
								return (a2 - 1) % reels5.stripLen + 1
							end

							local v35 = fn12(reels5.stripStart - reels5.targetShift)

							reels5.stopIndex = v35

							local targetFinalSymbols = reels5.targetFinalSymbols

							if targetFinalSymbols then
								reels5.strip[v35] = targetFinalSymbols[1]
								reels5.strip[fn12(v35 + 1)] = targetFinalSymbols[2]
								reels5.strip[fn12(v35 + 2)] = targetFinalSymbols[3]
								reels5.finalSymbols = {
									targetFinalSymbols[1],
									targetFinalSymbols[2],
									targetFinalSymbols[3]
								}
							end

							slotMachine.reelStripPos[i15] = v35

							if not reels5.hammerFate then
								local targetShift = math.max(reels5.sequenceLen or 0, reels5.targetShift + 3)
								local v36 = {}

								for i17 = 1, targetShift do
									v36[i17] = reels5.strip[fn12(v35 + (i17 - 1) - reels5.targetShift)]
								end

								v36[0] = reels5.strip[fn12(v35 - reels5.targetShift - 1)]
								reels5.sequence = v36
								reels5.sequenceLen = targetShift
							end
						end

						if not reels5.hardStop then
							reels5.state = "decelerate"
							reels5.t = 0
							reels5.startPos = reels5.pos
							reels5.speed = reels5.vmax

							local pos2 = math.max(0, (reels5.targetShift or reels5.pos) - reels5.pos)

							if not (pos2 <= 0) then
								reels5.decelAcc = reels5.speed * reels5.speed / (2 * pos2)

								if not reels5.decelAcc or not (reels5.decelAcc > 0) then
									reels5.decelAcc = reels5.vmax / math.max(0.001, reels5.decelTime)
								end
							else
								reels5.state = "settle"
								reels5.t = 0
								reels5.startPos = reels5.pos
								reels5.speed = 0
							end
						else
							reels5.pos = reels5.targetShift or reels5.pos
							reels5.state = "settle"
							reels5.t = 0
							reels5.startPos = reels5.pos
							reels5.speed = 0

							if not reels5.hit then
								reels5.hit = {}
							end

							reels5.hit.active = true
							reels5.hit.t = 0
							reels5.hit.offset = 0
							reels5.hit.squashX = 1
							reels5.hit.squashY = 1
							reels5.spinSpark = nil

							fn5(slotMachine, reels5, i15)
						end
					end

					v29 = false
				elseif reels5.state == "manual_stop" then
					reels5.speed = reels5.vmax
					reels5.pos = reels5.pos + reels5.speed * dt

					if reels5.pos >= (reels5.targetShift or reels5.pos) then
						reels5.pos = reels5.targetShift or reels5.pos
						reels5.speed = 0
						reels5.state = "settle"
						reels5.t = 0
						reels5.startPos = reels5.pos

						if not reels5.hit then
							reels5.hit = {}
						end

						reels5.hit.active = true
						reels5.hit.t = 0
						reels5.hit.offset = 0
						reels5.hit.squashX = 1
						reels5.hit.squashY = 1

						fn5(slotMachine, reels5, i15)
					end

					v29 = false
				elseif reels5.state == "decelerate" then
					local decelAcc = reels5.decelAcc or reels5.vmax / math.max(0.001, reels5.decelTime)
					local v37 = reels5.speed * dt - 0.5 * decelAcc * dt * dt

					if v37 < 0 then
						v37 = 0
					end

					reels5.pos = reels5.pos + v37
					reels5.speed = reels5.speed - decelAcc * dt

					local targetShift2 = reels5.targetShift or reels5.pos

					if (reels5.targetShift or reels5.pos) - reels5.pos <= 0.15 then
						if not reels5.hit then
							reels5.hit = {}
						end

						if not reels5.hit.active then
							reels5.hit.active = true
							reels5.hit.t = 0
							reels5.hit.dur = reels5.hit.dur or 0.5
							reels5.hit.amp = reels5.hit.amp or 0.2
							reels5.hit.offset = 0
							reels5.hit.squashX = 1
							reels5.hit.squashY = 1
						end
					end

					if reels5.speed <= 0 or targetShift2 <= reels5.pos then
						if targetShift2 < reels5.pos then
							reels5.pos = targetShift2
						end

						reels5.speed = 0
						reels5.state = "settle"
						reels5.t = 0
						reels5.startPos = reels5.pos

						fn5(slotMachine, reels5, i15)

						if not reels5.hit then
							reels5.hit = {}
						end

						if not reels5.hit.active then
							reels5.hit.active = true
							reels5.hit.t = 0
							reels5.hit.dur = 0.5
							reels5.hit.amp = 0.2
							reels5.hit.offset = 0
							reels5.hit.squashX = 1
							reels5.hit.squashY = 1
						end
					end

					v29 = false
				elseif reels5.state == "settle" then
					reels5.t = reels5.t + dt

					local settleTime = math.min(1, reels5.t / reels5.settleTime)
					local v38 = fn7(settleTime)
					local targetShift3 = reels5.targetShift or reels5.startPos

					reels5.pos = reels5.startPos + (targetShift3 - reels5.startPos) * v38

					if settleTime >= 1 then
						reels5.pos = targetShift3
						reels5.state = "stopped"
						reels5.spinning = false

						fn5(slotMachine, reels5, i15)

						if reels5.strip and reels5.stripLen and reels5.stripStart then
							local function fn13(a2)
								return (a2 - 1) % reels5.stripLen + 1
							end

							local v39 = targetShift3
							local v40 = 1 - v39
							local v41 = 2 - v39
							local v42 = 3 - v39

							reels5.finalSymbols = {
								reels5.strip[fn13(reels5.stripStart + (v40 - 1))],
								reels5.strip[fn13(reels5.stripStart + (v41 - 1))],
								reels5.strip[fn13(reels5.stripStart + (v42 - 1))]
							}
						end

						if reels5.hammerFate then
							slotMachine:updateHammerFateGoldenCell(i15)
						end
					end

					v29 = false
				end
			end
		end

		if v29 and (slotMachine.spin.winHold or 0) > 0 then
			slotMachine.spin.reelsStopped = true
			slotMachine.spin.winHold = slotMachine.spin.winHold - dt
			v29 = false
		end

		if v29 then
			slotMachine.spin.active = false

			local rows = slotMachine.ui.slot.rows
			local cols = slotMachine.ui.slot.cols
			local grid = {}

			for i18 = 1, rows do
				grid[i18] = {}
			end

			for i19 = 1, cols do
				local reels6 = slotMachine.reels[i19]

				if reels6 and reels6.finalSymbols then
					grid[1][i19] = reels6.finalSymbols[1]
					grid[2][i19] = reels6.finalSymbols[2]
					grid[3][i19] = reels6.finalSymbols[3]
				elseif reels6 and reels6.strip and reels6.stripLen and slotMachine.reelStripPos and slotMachine.reelStripPos[i19] then
					local stripLen = reels6.stripLen

					local function fn14(reelStripPos2)
						return (reelStripPos2 - 1) % stripLen + 1
					end

					local reelStripPos = slotMachine.reelStripPos[i19]

					grid[1][i19] = reels6.strip[fn14(reelStripPos)]
					grid[2][i19] = reels6.strip[fn14(reelStripPos + 1)]
					grid[3][i19] = reels6.strip[fn14(reelStripPos + 2)]
				elseif slotMachine.pendingGrid then
					grid[1][i19] = slotMachine.pendingGrid[1] and slotMachine.pendingGrid[1][i19]
					grid[2][i19] = slotMachine.pendingGrid[2] and slotMachine.pendingGrid[2][i19]
					grid[3][i19] = slotMachine.pendingGrid[3] and slotMachine.pendingGrid[3][i19]
				end
			end

			slotMachine.grid = grid
			slotMachine.pendingGrid = nil

			if slotMachine._singleReelRespin then
				for i20, reel4 in ipairs(slotMachine._singleReelRespin.reels or {}) do
					for i21 = 1, 3 do
						slotMachine:replacePayoutToken(i21, reel4.col)
					end
				end
			end

			slotMachine:finishHammerFateSpin()

			for i22 = 1, slotMachine.ui.slot.cols do
				local reels7 = slotMachine.reels[i22]

				if reels7 then
					reels7.sequence = nil
					reels7.sequenceLen = nil
					reels7.pos = 0
					reels7.speed = 0
				end
			end

			if not slotMachine.result.checked then
				local singleReelRespin2 = slotMachine._singleReelRespin

				slotMachine:evaluateWin()

				if singleReelRespin2 and singleReelRespin2.coreKey == "LuckyNail" then
					slotMachine.result._luckyNailResolved = true
					slotMachine.result._luckyNailRespin = true
					slotMachine._luckyNail = nil

					if slotMachine.result.won ~= true then
						singleReelRespin2.allowPostEvaluateChain = true
					end
				end

				if singleReelRespin2 and singleReelRespin2.newWinsOnly then
					local list6 = {}

					for i23, winningLine2 in ipairs(slotMachine.result.winningLines or {}) do
						table.insert(list6, winningLine2)
					end

					slotMachine.result.newWinningLines = list6
					slotMachine.result._twinCherriesApplied = true
				end

				if slotMachine._preRevealOutcomeMeta then
					for k3, v3 in pairs(slotMachine._preRevealOutcomeMeta) do
						slotMachine.result[k3] = v3
					end

					slotMachine._preRevealOutcomeMeta = nil
				end

				if slotMachine._skipPostEvaluateHookOnce then
					slotMachine._skipPostEvaluateHookOnce = nil
					slotMachine._singleReelRespin = nil
					slotMachine.result._corePostEvaluateComplete = true
					slotMachine.result._completedCoreRespinKey = singleReelRespin2 and singleReelRespin2.coreKey or nil
					slotMachine.result._completedCoreRespinPhase = singleReelRespin2 and singleReelRespin2.coreRespinPhase or nil
					slotMachine.result._allowCorePostEvaluateChain = singleReelRespin2 and singleReelRespin2.allowPostEvaluateChain == true or nil
				end

				if type(slotMachine.onPostEvaluate) == "function" then
					local ok, res = pcall(slotMachine.onPostEvaluate, slotMachine.result)

					if ok and res then
						return
					end
				end

				if slotMachine.result.won and not slotMachine.result.awarded then
					if type(slotMachine.onWin) == "function" then
						slotMachine:recordPaidWinningLines(slotMachine.result.newWinningLines or slotMachine.result.winningLines)
						pcall(slotMachine.onWin, slotMachine.result)
					end

					slotMachine.result.awarded = true
				end
			end

			if slotMachine.result.won and not slotMachine.result.fxStarted then
				slotMachine.result.highlightActive = true
				slotMachine.result.ht = 0
				slotMachine.result.hd = slotMachine.result.hd or 0.35
				slotMachine.result.fxStarted = true
			end

			if type(slotMachine.onSpinEnd) == "function" then
				pcall(slotMachine.onSpinEnd, slotMachine.result)
			end
		end
	end

	return instance
end

return M
