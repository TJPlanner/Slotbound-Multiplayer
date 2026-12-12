if jit then
	jit.off(true, true)
end

local s1
-- 原生 C 概率与保底动态库 (native/slotbound_luck.dll) 的 LuaJIT FFI 桥接层
local nativeBridge = {}
local webBuild = require("src.web_menu_build").enabled
local okFfi, ffi
if not webBuild then
	okFfi, ffi = pcall(require, "ffi")
end

if okFfi then
	if not pcall(ffi.typeof, "SbPityState") then
		ffi.cdef("      typedef struct {\n        double missedWaves; double currentWave;\n        int currentWavePresent; int currentWaveHadSpin;\n        int currentWaveWon; int guaranteePending;\n      } SbPityState;\n      unsigned int SbLuckAbi(unsigned int pitySize);\n      double SbLuckChance(double wave, double streak, int used, double earned,\n        double maxPermanent, const double *chances, unsigned int count);\n      unsigned int SbLuckChoose(const double *weights, unsigned int weightCount,\n        const double *candidateWeights, unsigned int count, double roll);\n      void SbPityReset(SbPityState *state);\n      int SbPityImport(SbPityState *state, double missed, int pending, double current,\n        int present, int hadSpin, int won);\n      int SbPityNote(SbPityState *state, double wave, int won, int excluded);\n      int SbPityFinish(SbPityState *state, double wave);\n      int SbPityEligible(const SbPityState *state, double wave, int excluded, int alreadyForced);\n      int SbPityForce(SbPityState *state, double futureSpins, double roll);\n    ")
	end

	local ok, res = pcall(function()
		local lib = ffi.C
		local okHost, abi = pcall(function()
			return lib.SbLuckAbi(ffi.sizeof("SbPityState"))
		end)

		if not okHost or abi ~= 1 then
			local okRel, loaded = pcall(ffi.load, "./native/slotbound_luck.dll")

			if not okRel or not loaded then
				local okSibling, sib = pcall(ffi.load, "./slotbound_luck.dll")

				if okSibling and sib then
					loaded = sib
				else
					local base = love and love.filesystem and love.filesystem.getSource and love.filesystem.getSource() or "."

					loaded = ffi.load(base .. "/native/slotbound_luck.dll")
				end
			end

			lib = loaded
			nativeBridge._nativeLib = lib

			if lib.SbLuckAbi(ffi.sizeof("SbPityState")) ~= 1 then
				error("SB_NATIVE_LUCK_ABI")
			end
		end

		local v1 = {}

		for i, item in ipairs({
			"SbLuckChance",
			"SbLuckChoose",
			"SbPityReset",
			"SbPityImport",
			"SbPityNote",
			"SbPityFinish",
			"SbPityEligible",
			"SbPityForce"
		}) do
			v1[item] = lib[item]
		end

		return v1
	end)

	if ok then
		nativeBridge.api, nativeBridge.ffi = res, ffi
	end
end

if webBuild then
	nativeBridge.api = require("src.game.web_luck")
elseif not nativeBridge.api then
	error("SB_NATIVE_LUCK_UNAVAILABLE", 0)
end

function nativeBridge.weights(count)
	return nativeBridge.ffi and nativeBridge.ffi.new("double[?]", count) or {}
end

function nativeBridge.pityBuffer()
	return nativeBridge.ffi and nativeBridge.ffi.new("SbPityState[1]") or {}
end

function nativeBridge.flag(value)
	return value == true and 1 or 0
end

function nativeBridge.number(value, fallback)
	local num = tonumber(value)

	if not num or num ~= num or num == math.huge or num == -math.huge then
		return fallback or 0
	end

	return num
end

function nativeBridge.result(value)
	local num = tonumber(value)

	if not num or num < 0 then
		error("SB_NATIVE_LUCK_INPUT", 0)
	end

	return num
end

local bridge = nativeBridge
local s5
local M = {}
local Constants = require("src.data.constants")
local SYMBOLS = {
	"W",
	"A",
	"S",
	"M",
	"H",
	"D"
}
local JOKER_SET = {
	J = true,
	Joker = true
}
local luckState

local function createTelemetry()
	return {
		noCandidate = 0,
		longTermCorrections = 0,
		wave3Corrections = 0,
		wave2Corrections = 0,
		correctionWins = 0,
		nudgeWins = 0,
		automaticCoreWins = 0,
		naturalWins = 0,
		totalEligibleSpins = 0,
		totalPaidSpins = 0,
		probabilityMiss = 0
	}
end

function M.reset()
	luckState = {
		wonThisWave = false,
		totalCorrections = 0,
		permanentUnitsEarnedThisRun = 0,
		totalEligibleSpins = 0,
		paidSpinsThisWave = 0,
		earlyCorrectionUsedThisWave = false,
		luckDebt = 0,
		paidLossStreak = 0,
		telemetry = createTelemetry()
	}

	return luckState
end

M.reset()

local function getHiddenLuck()
	return Constants and Constants.hiddenLuck or {}
end

local function clamp(val, minVal, maxVal)
	return math.max(minVal, math.min(maxVal, val))
end

local function cloneGrid(grid)
	local copy = {}

	for i = 1, #grid do
		copy[i] = {}

		for j = 1, #(grid[i] or {}) do
			copy[i][j] = grid[i][j]
		end
	end

	return copy
end

local function serializeGrid(grid)
	local list = {}

	for i = 1, #grid do
		for j = 1, #(grid[i] or {}) do
			list[#list + 1] = tostring(grid[i][j])
		end
	end

	return table.concat(list, "\x1F")
end

local function formatGrid(grid)
	local rows = {}

	for i = 1, #grid do
		rows[i] = table.concat(grid[i], ",")
	end

	return table.concat(rows, "/")
end

local function getLineKind(lineId)
	if lineId <= 3 then
		return "horizontal"
	end

	if lineId <= 5 then
		return "diagonal"
	end

	return "vertical"
end

function M.getState()
	return luckState
end

function M.importState(savedState)
	M.reset()

	if type(savedState) ~= "table" then
		return false
	end

	for k, v in pairs(savedState) do
		if type(v) ~= "function" and type(v) ~= "userdata" and type(v) ~= "thread" then
			luckState[k] = v
		end
	end

	luckState.telemetry = type(luckState.telemetry) == "table" and luckState.telemetry or createTelemetry()

	return true
end

function M.onWaveStart()
	luckState.earlyCorrectionUsedThisWave = false
	luckState.paidSpinsThisWave = 0
	luckState.wonThisWave = false
end

function M.resetDebtAfterWave1Guarantee()
	luckState.paidLossStreak = 0
	luckState.luckDebt = 0
end

function M.recordPermanentUnits(count)
	local delta = math.max(0, math.floor(tonumber(count or 0) or 0))

	luckState.permanentUnitsEarnedThisRun = luckState.permanentUnitsEarnedThisRun + delta
end

function M.beginPaidSpin(eligible, waveId, endless)
	luckState.telemetry.totalPaidSpins = luckState.telemetry.totalPaidSpins + 1

	local spinCtx = {
		finalized = false,
		eligible = eligible == true,
		endless = endless == true,
		waveId = math.max(1, math.floor(tonumber(waveId or 1) or 1)),
		prospectiveLossStreak = luckState.paidLossStreak + 1,
		prospectiveLuckDebt = luckState.luckDebt + (tonumber(getHiddenLuck().naturalWinProbability) or 0.2274)
	}

	if spinCtx.eligible then
		luckState.totalEligibleSpins = luckState.totalEligibleSpins + 1
		luckState.telemetry.totalEligibleSpins = luckState.telemetry.totalEligibleSpins + 1
		luckState.paidSpinsThisWave = (tonumber(luckState.paidSpinsThisWave) or 0) + 1
		spinCtx.waveSpinIndex = luckState.paidSpinsThisWave
	end

	return spinCtx
end

function M.getRoundChance(opts)
	local round = getHiddenLuck().round

	if type(round) ~= "table" or not opts or not opts.eligible then
		return nil
	end

	local waveId = tonumber(opts.waveId) or 0
	local chances = tonumber(round.chances and round.chances[waveId])

	if chances == nil and opts.endless == true then
		local roundEndless = getHiddenLuck().roundEndless

		if type(roundEndless) == "table" and waveId >= (tonumber(roundEndless.fromWave) or 8) then
			chances = tonumber(roundEndless.chance)
		end
	end

	if not chances then
		return nil
	end

	if luckState.wonThisWave then
		return 0
	end

	if math.floor(tonumber(opts.waveSpinIndex) or 0) < (tonumber(round.fromSpin) or 3) then
		return 0
	end

	return clamp(chances, 0, 1)
end

function M.getStreakChance(opts)
	local streak = getHiddenLuck().streak

	if type(streak) ~= "table" or not opts then
		return nil
	end

	local waveId = tonumber(opts.waveId) or 0

	if waveId < (tonumber(streak.minWave) or 4) or getHiddenLuck().early and getHiddenLuck().early[waveId] then
		return nil
	end

	local prospectiveLossStreak = math.floor(tonumber(opts.prospectiveLossStreak) or 0)

	if prospectiveLossStreak >= (tonumber(streak.certainAt) or math.huge) then
		return 1
	end

	return math.max(0, math.min(1, tonumber(streak.chances and streak.chances[prospectiveLossStreak]) or 0))
end

function M.noteWin()
	luckState.paidLossStreak = 0
	luckState.wonThisWave = true
end

function M.getCorrectionChance(context)
	local chance, reason = M.getWaveRuleChance(context)
	local roundChance = M.getRoundChance(context)

	if roundChance and roundChance > (tonumber(chance) or 0) then
		return roundChance, "round"
	end

	return chance, reason
end

function M.getWaveRuleChance(opts)
	if opts and opts.eligible then
		local streakChance = M.getStreakChance(opts)

		if streakChance ~= nil then
			return streakChance, streakChance > 0 and "streak" or nil
		end
	end

	if bridge.api then
		if not opts or not opts.eligible then
			return 0, nil
		end

		local waveId = opts.waveId
		local early = getHiddenLuck().early and getHiddenLuck().early[waveId]

		if not early then
			return 0, nil
		end

		local chancesBuf = bridge.weights(6)

		for i = 1, 6 do
			chancesBuf[i - 1] = bridge.number(early.chances and early.chances[i])
		end

		local nativeChance = tonumber(bridge.api.SbLuckChance(waveId, opts.prospectiveLossStreak, bridge.flag(luckState.earlyCorrectionUsedThisWave), luckState.permanentUnitsEarnedThisRun, bridge.number(early.maxPermanentUnits, -1), chancesBuf, 6))

		if nativeChance == -2 then
			return 0, nil
		end

		return bridge.result(nativeChance), "wave" .. tostring(waveId)
	end
end

function M.collectSingleCellCorrectionCandidates(grid, lines, evaluateFn, protectedCells)
	local candidates = {}
	local seen = {}

	if not grid or not lines or not evaluateFn then
		return candidates
	end

	local existingWins = evaluateFn(grid)

	if existingWins and #existingWins > 0 then
		return candidates
	end

	for i, line in ipairs(lines) do
		local symbolCounts = {}
		local hasJoker = false

		for j, coord in ipairs(line) do
			local sym = grid[coord[1]] and grid[coord[1]][coord[2]]

			if JOKER_SET[sym] then
				hasJoker = true
			end

			symbolCounts[sym] = (symbolCounts[sym] or 0) + 1
		end

		if not hasJoker then
			for targetSym, symCount in pairs(symbolCounts) do
				if symCount == 2 and not JOKER_SET[targetSym] and targetSym ~= "Blank" then
					for i2, cellCoord in ipairs(line) do
						local row = cellCoord[1]
						local col = cellCoord[2]
						local origSym = grid[row] and grid[row][col]
						local isProtected = protectedCells and protectedCells[tostring(row) .. ":" .. tostring(col)]

						if origSym ~= targetSym and origSym ~= "Blank" and not JOKER_SET[origSym] and not isProtected then
							local trialGrid = cloneGrid(grid)

							trialGrid[row][col] = targetSym

							local winLines, winSym = evaluateFn(trialGrid)

							if winLines and #winLines == 1 then
								local gridKey = serializeGrid(trialGrid)

								if not seen[gridKey] then
									seen[gridKey] = true
									candidates[#candidates + 1] = {
										row = row,
										col = col,
										from = origSym,
										symbol = targetSym,
										lineId = winLines[1],
										lineKind = getLineKind(winLines[1]),
										grid = trialGrid,
										winSymbol = winSym or targetSym
									}
								end
							end
						end
					end
				end
			end
		end
	end

	return candidates
end

function M.chooseWeightedCorrectionCandidate(correctionCandidates, rng)
	if bridge.api then
		if not correctionCandidates or #correctionCandidates == 0 then
			return nil
		end

		rng = rng or math.random

		local symbolWeights = Constants and Constants.slot and Constants.slot.symbolWeights or {}
		local symbolWeightsBuf = bridge.weights(6)
		local candidateWeightsBuf = bridge.weights(#correctionCandidates)

		for i, symbol in ipairs(SYMBOLS) do
			symbolWeightsBuf[i - 1] = math.max(0, bridge.number(symbolWeights[symbol]))
		end

		for j, cand in ipairs(correctionCandidates) do
			candidateWeightsBuf[j - 1] = math.max(0, bridge.number(symbolWeights[cand.symbol]))
		end

		local pickedIdx = bridge.result(bridge.api.SbLuckChoose(symbolWeightsBuf, 6, candidateWeightsBuf, #correctionCandidates, rng()))

		if pickedIdx == 0 then
			error("SB_NATIVE_LUCK_INPUT", 0)
		end

		return correctionCandidates[pickedIdx]
	end
end

-- 尝试执行单格隐藏幸运补正：依据连败/波次概率抽取最优单格改写方案
function M.tryCorrection(slotMachine)
	local context = slotMachine and slotMachine.context
	local chance, reason = M.getCorrectionChance(context)

	if chance <= 0 then
		return nil
	end

	local roll = slotMachine and slotMachine.random or math.random

	if chance <= roll() then
		luckState.telemetry.probabilityMiss = luckState.telemetry.probabilityMiss + 1

		return nil
	end

	local beforeGrid = cloneGrid(slotMachine.grid)
	local correctionCandidates = M.collectSingleCellCorrectionCandidates(slotMachine.grid, slotMachine.lines, slotMachine.evaluate, slotMachine.protectedCells)
	local correctionCandidate = M.chooseWeightedCorrectionCandidate(correctionCandidates, roll)

	if not correctionCandidate then
		luckState.telemetry.noCandidate = luckState.telemetry.noCandidate + 1

		return nil
	end

	for i = 1, #correctionCandidate.grid do
		for j = 1, #correctionCandidate.grid[i] do
			slotMachine.grid[i][j] = correctionCandidate.grid[i][j]
		end
	end

	if reason == "wave2" or reason == "wave3" then
		luckState.earlyCorrectionUsedThisWave = true
	end

	luckState.totalCorrections = luckState.totalCorrections + 1
	luckState.telemetry.correctionWins = luckState.telemetry.correctionWins + 1

	if reason == "wave2" then
		luckState.telemetry.wave2Corrections = luckState.telemetry.wave2Corrections + 1
	elseif reason == "wave3" then
		luckState.telemetry.wave3Corrections = luckState.telemetry.wave3Corrections + 1
	elseif reason == "round" then
		luckState.telemetry.roundCorrections = (luckState.telemetry.roundCorrections or 0) + 1
	else
		luckState.telemetry.longTermCorrections = luckState.telemetry.longTermCorrections + 1
	end

	luckState.telemetry.lastCorrection = {
		lossStreak = context.prospectiveLossStreak,
		luckDebt = context.prospectiveLuckDebt,
		symbol = correctionCandidate.symbol,
		lineId = correctionCandidate.lineId,
		lineKind = correctionCandidate.lineKind,
		beforeGrid = formatGrid(beforeGrid),
		afterGrid = formatGrid(correctionCandidate.grid),
		correctionType = reason
	}

	if getHiddenLuck().debugLogs then
		print(("[hidden-luck] %s streak=%d debt=%.4f symbol=%s line=%d before=%s after=%s"):format(reason, context.prospectiveLossStreak, context.prospectiveLuckDebt, correctionCandidate.symbol, correctionCandidate.lineId, luckState.telemetry.lastCorrection.beforeGrid, luckState.telemetry.lastCorrection.afterGrid))
	end

	return correctionCandidate
end

-- 结算付费转盘结果：未中奖累积幸运债与连败计数，中奖则回扣债务并记录遥测
function M.finalizePaidSpinOutcome(spinCtx, won, winSource)
	if not spinCtx or spinCtx.finalized then
		return false
	end

	spinCtx.finalized = true

	if spinCtx.eligible then
		local hiddenLuck = getHiddenLuck()
		local naturalWinProbability = tonumber(hiddenLuck.naturalWinProbability) or 0.2274
		local debtMin = tonumber(hiddenLuck.debtMin) or -3
		local debtMax = tonumber(hiddenLuck.debtMax) or 3

		if not won then
			luckState.paidLossStreak = luckState.paidLossStreak + 1
			luckState.luckDebt = clamp(luckState.luckDebt + naturalWinProbability, debtMin, debtMax)
		else
			luckState.paidLossStreak = 0
			luckState.luckDebt = clamp(luckState.luckDebt - (1 - naturalWinProbability), debtMin, debtMax)
		end
	elseif won then
		luckState.paidLossStreak = 0
	end

	if won then
		luckState.wonThisWave = true

		if winSource == "nudge" then
			luckState.telemetry.nudgeWins = luckState.telemetry.nudgeWins + 1
		elseif winSource == "core" then
			luckState.telemetry.automaticCoreWins = luckState.telemetry.automaticCoreWins + 1
		elseif winSource == "natural" then
			luckState.telemetry.naturalWins = luckState.telemetry.naturalWins + 1
		end
	end

	return true
end

local hidden = M
local s7
-- 第 4 波起生效的原生 C 保底状态机封装（连续 3 波无中奖则触发下一波必中保底）
local pityApi = {}

if bridge.api then
	local api = bridge.api
	local pityState = bridge.pityBuffer()

	function pityApi.reset()
		api.SbPityReset(pityState)
	end

	function pityApi.noteSpinResult(waveId, won, opts)
		return bridge.result(api.SbPityNote(pityState, bridge.number(waveId), bridge.flag(won), bridge.flag(opts and opts.exclude))) == 1
	end

	function pityApi.finishWave(waveId)
		local activeWave = pityState[0].currentWavePresent ~= 0 and tonumber(pityState[0].currentWave) or 0

		return bridge.result(api.SbPityFinish(pityState, bridge.number(waveId or activeWave))) == 1
	end

	function pityApi.shouldForceSpin(opts)
		opts = opts or {}

		if bridge.result(api.SbPityEligible(pityState, bridge.number(opts.waveId), bridge.flag(opts.excluded), bridge.flag(opts.alreadyForced))) ~= 1 then
			return false
		end

		local futureSpins = math.max(0, math.floor(bridge.number(opts.futureSpins)))
		local rng = opts.random or love and love.math and love.math.random or math.random
		local roll = futureSpins > 0 and rng() or 0

		return bridge.result(api.SbPityForce(pityState, futureSpins, roll)) == 1
	end

	function pityApi.getState()
		local state = pityState[0]

		return {
			missedWavesRequired = 3,
			minWave = 4,
			missedWaves = tonumber(state.missedWaves),
			guaranteePending = state.guaranteePending ~= 0,
			currentWave = state.currentWavePresent ~= 0 and tonumber(state.currentWave) or nil,
			currentWaveHadSpin = state.currentWaveHadSpin ~= 0,
			currentWaveWon = state.currentWaveWon ~= 0
		}
	end

	function pityApi.importState(savedState)
		pityApi.reset()

		if type(savedState) ~= "table" then
			return false
		end

		local currentWave = tonumber(savedState.currentWave)

		bridge.result(api.SbPityImport(pityState, bridge.number(savedState.missedWaves), bridge.flag(savedState.guaranteePending), bridge.number(currentWave), currentWave and 1 or 0, bridge.flag(savedState.currentWaveHadSpin), bridge.flag(savedState.currentWaveWon)))

		return true
	end

	pityApi.reset()
end

local pity = pityApi
local s9
local gradeApi = {}
local Constants2 = require("src.data.constants")
local gradeState
local gradeResearch = {
	rare = false,
	full = false,
	legendaryTier = 0
}

local function getGradeConfig()
	local hiddenLuck = Constants2.hiddenLuck

	return type(hiddenLuck) == "table" and type(hiddenLuck.grade) == "table" and hiddenLuck.grade or {}
end

local function toNonNegInt(value)
	return math.max(0, math.floor(tonumber(value) or 0))
end

function gradeApi.reset()
	gradeState = {
		unitsSinceLegendary = 0,
		unitsSinceRare = 0
	}
end

gradeApi.reset()

function gradeApi.getState()
	return gradeState
end

function gradeApi.importState(savedState)
	gradeApi.reset()

	if type(savedState) ~= "table" then
		return false
	end

	gradeState.unitsSinceRare = toNonNegInt(savedState.unitsSinceRare)
	gradeState.unitsSinceLegendary = toNonNegInt(savedState.unitsSinceLegendary)

	return true
end

function gradeApi.setResearch(research)
	research = type(research) == "table" and research or {}
	gradeResearch.full = research.full == true
	gradeResearch.rare = research.rare == true
	gradeResearch.legendaryTier = math.max(0, math.min(3, math.floor(tonumber(research.legendaryTier) or 0)))
end

function gradeApi.getResearch()
	return gradeResearch
end

function gradeApi.legendaryStart()
	local legendary = getGradeConfig().legendary

	if not gradeResearch.full or gradeResearch.legendaryTier <= 0 or type(legendary) ~= "table" then
		return nil
	end

	local start = legendary.start

	if type(start) ~= "table" then
		return tonumber(start)
	end

	return tonumber(start[math.min(#start, gradeResearch.legendaryTier)] or start[#start])
end

function gradeApi.rareStart()
	local rare = getGradeConfig().rare

	if not gradeResearch.full or not gradeResearch.rare or type(rare) ~= "table" then
		return nil
	end

	return tonumber(rare.start)
end

-- 单位品级软保底：按未出稀有/传说累计召唤数，从普通/高级概率池平移权重
function gradeApi.boostedProbs(baseProbs)
	if type(baseProbs) ~= "table" or not gradeResearch.full then
		return nil
	end

	local legendaryBoost = 0
	local rareBoost = 0
	local legStart = gradeApi.legendaryStart()

	if legStart and legStart <= gradeState.unitsSinceLegendary then
		legendaryBoost = (tonumber(getGradeConfig().legendary.step) or 0) * (gradeState.unitsSinceLegendary - legStart + 1)
	end

	local rareStart = gradeApi.rareStart()

	if rareStart and rareStart <= gradeState.unitsSinceRare then
		local rare = getGradeConfig().rare
		local cap = math.max(0, (tonumber(rare.cap) or 1) - (tonumber(baseProbs.rare) or 0))

		rareBoost = math.min(cap, (tonumber(rare.step) or 0) * (gradeState.unitsSinceRare - rareStart + 1))
	end

	if legendaryBoost <= 0 and rareBoost <= 0 then
		return nil
	end

	local adjusted = {}

	for k, v in pairs(baseProbs) do
		adjusted[k] = v
	end

	local normal = tonumber(adjusted.normal) or 0
	local advanced = tonumber(adjusted.advanced) or 0
	local reduciblePool = normal + advanced
	local requestedBoost = legendaryBoost + rareBoost
	local appliedBoost = math.min(requestedBoost, reduciblePool)

	if appliedBoost <= 0 then
		return nil
	end

	local scale = appliedBoost / requestedBoost
	local appliedLeg, appliedRare = legendaryBoost * scale, rareBoost * scale
	local normalReduction = math.min(normal, appliedBoost)

	adjusted.normal = math.max(0, normal - normalReduction)
	adjusted.advanced = math.max(0, advanced - (appliedBoost - normalReduction))
	adjusted.legendary = (tonumber(adjusted.legendary) or 0) + appliedLeg
	adjusted.rare = (tonumber(adjusted.rare) or 0) + appliedRare

	return adjusted, {
		legendary = appliedLeg > 0,
		rare = appliedRare > 0
	}
end

function gradeApi.noteSpawn(gradeName)
	if gradeName == "legendary" or gradeName == "prism" then
		gradeState.unitsSinceLegendary = 0
		gradeState.unitsSinceRare = 0
	elseif gradeName == "rare" then
		gradeState.unitsSinceRare = 0
		gradeState.unitsSinceLegendary = gradeState.unitsSinceLegendary + 1
	else
		gradeState.unitsSinceRare = gradeState.unitsSinceRare + 1
		gradeState.unitsSinceLegendary = gradeState.unitsSinceLegendary + 1
	end
end

local grade = gradeApi

return {
	hidden = hidden,
	pity = pity,
	grade = grade
}
