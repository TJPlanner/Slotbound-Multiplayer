if jit then
	jit.off(true, true)
end

local Constants = require("src.data.constants")
-- 老虎机自然中奖率与保底强制概率蒙特卡洛模拟器（供数值平衡调参验证）
local M = {}

local function randomFloat()
	if love and love.math and love.math.random then
		return love.math.random()
	end

	return math.random()
end

local function pickWeightedSymbol()
	local symbolWeights = Constants and Constants.slot and Constants.slot.symbolWeights or {}
	local candidates = {}
	local totalWeight = 0

	for k, v in pairs(symbolWeights) do
		local weight = tonumber(v or 0) or 0

		if weight > 0 then
			candidates[#candidates + 1] = {
				key = k,
				w = weight
			}
			totalWeight = totalWeight + weight
		end
	end

	if totalWeight <= 1e-12 or #candidates == 0 then
		local SYMBOLS = {
			"W",
			"A",
			"S",
			"M",
			"H",
			"D"
		}

		return SYMBOLS[math.max(1, math.min(#SYMBOLS, math.floor(randomFloat() * #SYMBOLS) + 1))]
	end

	local v1 = randomFloat() * totalWeight

	for i = 1, #candidates do
		local candidate = candidates[i]

		if v1 < candidate.w then
			return candidate.key
		end

		v1 = v1 - candidate.w
	end

	return candidates[#candidates].key
end

local function rollGrid()
	local grid = {
		{},
		{},
		{}
	}

	for i = 1, 3 do
		for j = 1, 3 do
			grid[i][j] = pickWeightedSymbol()
		end
	end

	return grid
end

local function countWinLines(grid)
	local WIN_LINES = {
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
	local winLines = 0

	for i, line in ipairs(WIN_LINES) do
		local c1 = grid[line[1][1]][line[1][2]]
		local c2 = grid[line[2][1]][line[2][2]]
		local c3 = grid[line[3][1]][line[3][2]]

		if c1 and c1 == c2 and c2 == c3 then
			winLines = winLines + 1
		end
	end

	return winLines
end

-- 运行 trials 次纯自然抽签模拟，返回至少中 1 线的概率与期望连线数
function M.simulate(trials)
	trials = math.max(1, math.floor(tonumber(trials or 100000) or 100000))

	local forceWinProb = Constants and Constants.slot and Constants.slot.forceWinProb or 0

	if Constants and Constants.slot then
		Constants.slot.forceWinProb = 0
	end

	local winCount = 0
	local totalLines = 0

	for i = 1, trials do
		local grid = rollGrid()
		local lineCount = countWinLines(grid)

		totalLines = totalLines + lineCount

		if lineCount > 0 then
			winCount = winCount + 1
		end
	end

	if Constants and Constants.slot then
		Constants.slot.forceWinProb = forceWinProb
	end

	local naturalWinRate = winCount / trials
	local expectedLines = totalLines / trials

	return {
		trials = trials,
		naturalAtLeastOne = naturalWinRate,
		expectedLinesPerSpin = expectedLines
	}
end

function M.simulateEffective(trials, suppressProb)
	trials = math.max(1, math.floor(tonumber(trials or 100000) or 100000))
	suppressProb = 0

	local forceWinProb = Constants and Constants.slot and Constants.slot.forceWinProb or 0

	if Constants and Constants.slot then
		Constants.slot.forceWinProb = 0
	end

	local naturalWins = 0
	local effectiveWins = 0
	local totalLines = 0

	for i = 1, trials do
		local grid = rollGrid()
		local lineCount = countWinLines(grid)

		if lineCount > 0 then
			naturalWins = naturalWins + 1
		end

		if lineCount > 0 then
			effectiveWins = effectiveWins + 1
		end

		totalLines = totalLines + lineCount
	end

	if Constants and Constants.slot then
		Constants.slot.forceWinProb = forceWinProb
	end

	return {
		trials = trials,
		winSuppressProb = suppressProb,
		naturalAtLeastOne = naturalWins / trials,
		effectiveAtLeastOne = effectiveWins / trials,
		expectedLinesPerSpin = totalLines / trials
	}
end

-- 反推达到目标总中奖率所需的 forceWinProb 建议值
function M.suggestForceProb(rawTargetProb, trials)
	local simRes = M.simulate(trials)
	local naturalAtLeastOne = simRes.naturalAtLeastOne or 0
	local targetProb = math.max(0, math.min(1, tonumber(rawTargetProb or 0.25) or 0.25))
	local missProb = 1 - naturalAtLeastOne

	if missProb <= 1e-09 then
		return {
			note = "Natural win is ~100%; forcing not needed",
			suggested = 0,
			natural = naturalAtLeastOne
		}
	end

	local rawForceProb = (targetProb - naturalAtLeastOne) / missProb
	local suggested = math.max(0, math.min(1, rawForceProb))

	return {
		suggested = suggested,
		natural = naturalAtLeastOne,
		inputTarget = targetProb,
		trials = simRes.trials
	}
end

return M
