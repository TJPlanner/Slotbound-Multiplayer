if jit then
	jit.off(true, true)
end

local Constants = require("src.data.constants")
local M = {}

local function getAspdTau()
	return (Constants and Constants.power or {}).aspdTau or 0.1
end

-- 攻速递减收益函数：eff = aspd / (1 + tau * aspd)，防止高攻速无限膨胀
local function effectiveAspd(aspd)
	local clamped = math.max(0, aspd or 0)

	return clamped / (1 + getAspdTau() * clamped)
end

local function effectiveAspdDeriv(aspd)
	local clamped = math.max(0, aspd or 0)
	local denom = 1 + getAspdTau() * clamped

	return 1 / (denom * denom)
end

local function getBaseline()
	local power = Constants and Constants.power or {}
	local baseline = power and power.baseline or {}

	return {
		alpha = power.alpha or 0.6,
		betaAtk = power.betaAtk or 0.7,
		betaASPD = power.betaASPD or 1.05,
		HP0 = baseline.HP0 or power.HP0 or 70,
		ATK0 = baseline.ATK0 or power.ATK0 or 9,
		ASPD0 = baseline.ASPD0 or power.ASPD0 or 1.5
	}
end

function M.powerSimple(hp, atk, aspd)
	local clampedHp = math.max(0, hp or 0)
	local clampedAtk = math.max(0, atk or 0)
	local effAspd = effectiveAspd(aspd)

	return math.sqrt(clampedHp * clampedAtk * effAspd)
end

function M.computePartials(hp, atk, aspd)
	local safeHp = math.max(1e-09, hp or 1)
	local safeAtk = math.max(1e-09, atk or 1)
	local effAspd = math.max(1e-09, effectiveAspd(aspd))
	local dEffAspd = effectiveAspdDeriv(aspd)
	local dPowerHp = 0.5 * math.sqrt(safeAtk * effAspd / safeHp)
	local dPowerAtk = 0.5 * math.sqrt(safeHp * effAspd / safeAtk)
	local dPowerAspd = 0.5 * math.sqrt(safeHp * safeAtk / effAspd) * dEffAspd

	return dPowerHp, dPowerAtk, dPowerAspd
end

function M.computeBalancedIncrease(hp, atk, aspd, targetDeltaPower, symbol)
	local dPowerHp, dPowerAtk, dPowerAspd = M.computePartials(hp, atk, aspd)
	local minDeltaHp = 15
	local minDeltaAtk = 2
	local minDeltaAspd = 0.2
	local deltaHp = 0
	local deltaAtk = 0
	local deltaAspd = 0

	if symbol == "W" or symbol == "warrior" then
		deltaHp = math.max(minDeltaHp, targetDeltaPower / dPowerHp)
	elseif symbol == "S" or symbol == "lancer" then
		deltaAtk = math.max(minDeltaAtk, targetDeltaPower / dPowerAtk)
	elseif symbol == "A" or symbol == "archer" then
		deltaAspd = math.max(minDeltaAspd, targetDeltaPower / dPowerAspd)
	end

	return deltaHp, deltaAtk, deltaAspd
end

function M.dps(atk, aspd)
	return math.max(0, atk or 0) * effectiveAspd(aspd)
end

function M.norms(hp, atk, aspd)
	local base = getBaseline()
	local HP0 = math.max(1e-09, base.HP0)
	local ATK0 = math.max(1e-09, base.ATK0)
	local ASPD0 = math.max(1e-09, base.ASPD0)
	local normHp = math.max(0, hp or 0) / HP0
	local normAtk = math.max(0, atk or 0) / ATK0
	local normAspd = effectiveAspd(aspd) / ASPD0

	return normHp, normAtk, normAspd, base
end

-- 单位基础属性综合战力公式：100 * (HP/HP0)^alpha * (ATK/ATK0)^betaAtk * (effASPD/ASPD0)^betaASPD
function M.power(hp, atk, aspd)
	local normHp, normAtk, normAspd, base = M.norms(hp, atk, aspd)
	local rawScore = 0

	if normHp > 0 and normAtk >= 0 and normAspd >= 0 then
		local offenseTerm = normAtk^(base.betaAtk or 1) * normAspd^(base.betaASPD or 1)

		rawScore = normHp^(base.alpha or 1) * offenseTerm
	end

	return 100 * rawScore
end

local function getSkillWeights()
	local power = Constants and Constants.power or {}
	local skill = power and power.skill or {}

	return {
		encounterHorizon = math.max(1, tonumber(skill.encounterHorizon) or 12),
		expectedSecondaryTargetRate = math.max(0, math.min(1, tonumber(skill.expectedSecondaryTargetRate) or 0.45)),
		utilityWeight = math.max(0, tonumber(skill.utilityWeight) or 0.75),
		maxUtilityRatio = math.max(0, tonumber(skill.maxUtilityRatio) or 0.45)
	}
end

local function readProfileNum(unit, entry, key, defaultVal)
	if type(entry) ~= "table" then
		return defaultVal
	end

	local fieldName = entry[key .. "Field"]

	if fieldName and unit then
		local unitVal = tonumber(unit[fieldName])

		if unitVal ~= nil then
			return unitVal
		end
	end

	local entryVal = tonumber(entry[key])

	if entryVal ~= nil then
		return entryVal
	end

	return defaultVal
end

local function asList(value)
	if type(value) ~= "table" then
		return {}
	end

	if value[1] ~= nil then
		return value
	end

	return {
		value
	}
end

-- 完整实战战力评估：在基础属性战力上叠加周期技能 DPS、回血/减伤/格挡、召唤物与控制效用
function M.combatPower(unit, statsOverride)
	unit = unit or {}
	statsOverride = statsOverride or {}

	local skillCfg = getSkillWeights()
	local powerProfile = unit.powerProfile or statsOverride.powerProfile or {}

	if type(powerProfile) ~= "table" then
		powerProfile = {}
	end

	local hp = math.max(0, tonumber(statsOverride.hp or unit.maxhp or unit.hp or 0) or 0)
	local atk = math.max(0, tonumber(statsOverride.atk or unit.dmg or unit.atk or 0) or 0)
	local aspd = tonumber(statsOverride.aspd)

	if aspd == nil then
		local atkPeriod = tonumber(unit.atkPeriod)
		local atkTicks = tonumber(unit.atkTicks)

		if atkPeriod and atkPeriod > 0 then
			aspd = 1 / atkPeriod
		elseif atkTicks and atkTicks > 0 then
			aspd = 60 / atkTicks
		else
			aspd = 0
		end
	end

	local clampedAspd = math.max(0, aspd or 0)
	local statPower = M.power(hp, atk, clampedAspd)
	local basicDps = atk * clampedAspd
	local bonusDps = 0

	for i, entry in ipairs(asList(powerProfile.periodicAttacks)) do
		local directMul = readProfileNum(unit, entry, "directMul", readProfileNum(unit, entry, "damageMul", 0))
		local splashMul = readProfileNum(unit, entry, "splashMul", 0)
		local splashTargets = math.max(0, readProfileNum(unit, entry, "splashTargets", readProfileNum(unit, entry, "maxTargets", 0)))
		local secondaryRate = math.max(0, math.min(1, readProfileNum(unit, entry, "expectedSecondaryTargetRate", skillCfg.expectedSecondaryTargetRate)))
		local dotMul = readProfileNum(unit, entry, "dotMul", 0)
		local ticks = math.max(0, readProfileNum(unit, entry, "ticks", 0))
		local skillDamage = atk * math.max(0, directMul + splashMul * splashTargets * secondaryRate + dotMul * ticks)
		local replacedDmg = 0

		if entry.replacesBasic ~= false then
			replacedDmg = atk * math.max(0, readProfileNum(unit, entry, "replacedBasicMul", 1))
		end

		local netExtraDmg = math.max(0, skillDamage - replacedDmg)
		local uses = readProfileNum(unit, entry, "uses", nil)

		if uses ~= nil then
			local horizon = math.max(0.1, readProfileNum(unit, entry, "horizon", skillCfg.encounterHorizon))

			bonusDps = bonusDps + netExtraDmg * math.max(0, uses) / horizon
		else
			bonusDps = bonusDps + netExtraDmg / math.max(0.1, readProfileNum(unit, entry, "cooldown", skillCfg.encounterHorizon))
		end
	end

	local offenseRatio = 0

	if basicDps > 0 then
		offenseRatio = math.max(0, bonusDps / basicDps)
	end

	local normHp, normAtk, normAspd, base = M.norms(hp, atk, clampedAspd)
	local offenseMul = (1 + offenseRatio)^(base.betaAtk or 0.7)
	local ehpMul = 1
	local mitigation = 0

	for j, defEntry in ipairs(asList(powerProfile.defenses)) do
		local kind = defEntry.kind

		if kind == "heal" then
			local maxHpFrac = math.max(0, readProfileNum(unit, defEntry, "maxHpFrac", 0))
			local defUses = math.max(0, readProfileNum(unit, defEntry, "uses", 1))
			local actRate = math.max(0, math.min(1, readProfileNum(unit, defEntry, "activationRate", 1)))

			ehpMul = ehpMul + maxHpFrac * defUses * actRate
		elseif kind == "dodge" or kind == "damageReduction" then
			local chance = math.max(0, math.min(0.95, readProfileNum(unit, defEntry, "chance", readProfileNum(unit, defEntry, "reduction", 0))))
			local duration = math.max(0, readProfileNum(unit, defEntry, "duration", 0))
			local interval = readProfileNum(unit, defEntry, "interval", nil)
			local uptime

			if not interval or not (interval > 0) then
				local defHorizon = math.max(0.1, readProfileNum(unit, defEntry, "horizon", skillCfg.encounterHorizon))

				uptime = math.min(1, duration / defHorizon)
			else
				uptime = math.min(1, duration / interval)
			end

			mitigation = 1 - (1 - mitigation) * (1 - chance * uptime)
		elseif kind == "block" then
			local charges = math.max(0, readProfileNum(unit, defEntry, "charges", 0))
			local reduction = math.max(0, math.min(0.95, readProfileNum(unit, defEntry, "reduction", 0)))
			local hitFrac = math.max(0, readProfileNum(unit, defEntry, "expectedHitFrac", 0.08))

			ehpMul = ehpMul + charges * reduction * hitFrac
		end
	end

	if mitigation > 0 then
		ehpMul = ehpMul / math.max(0.05, 1 - mitigation)
	end

	local defenseMul = ehpMul^(base.alpha or 0.6)
	local summonPower = 0

	for k, sumEntry in ipairs(asList(powerProfile.summons)) do
		local sumCount = math.max(0, readProfileNum(unit, sumEntry, "count", readProfileNum(unit, sumEntry, "maxAlive", 0)))
		local unitPower = math.max(0, readProfileNum(unit, sumEntry, "unitPower", 0))
		local availability = math.max(0, math.min(1, readProfileNum(unit, sumEntry, "availability", 1)))
		local replaceFactor = math.max(0, readProfileNum(unit, sumEntry, "replacementFactor", 0))

		summonPower = summonPower + sumCount * unitPower * availability * (1 + replaceFactor)
	end

	local objectivePower = math.max(0, tonumber(powerProfile.objectivePower) or 0)
	local utilityRatio = math.max(0, tonumber(powerProfile.targetPriorityRatio) or 0) + math.max(0, tonumber(powerProfile.utilityRatio) or 0)

	for i2, ccEntry in ipairs(asList(powerProfile.controlEffects)) do
		local severity = math.max(0, readProfileNum(unit, ccEntry, "severity", 0))
		local ccDuration = math.max(0, readProfileNum(unit, ccEntry, "duration", 0))
		local ccInterval = readProfileNum(unit, ccEntry, "interval", nil)

		if ccEntry.perBasic == true then
			ccInterval = clampedAspd > 0 and 1 / clampedAspd or skillCfg.encounterHorizon
		end

		local encounterHorizon = math.max(0.1, ccInterval or skillCfg.encounterHorizon)
		local ccUptime = math.min(1, ccDuration / encounterHorizon)
		local ccTargets = math.max(0, readProfileNum(unit, ccEntry, "directTargets", 1)) + math.max(0, readProfileNum(unit, ccEntry, "secondaryTargets", 0)) * math.max(0, math.min(1, readProfileNum(unit, ccEntry, "expectedSecondaryTargetRate", skillCfg.expectedSecondaryTargetRate)))
		local allyWeight = math.max(0, readProfileNum(unit, ccEntry, "allyWeight", 1))

		utilityRatio = utilityRatio + skillCfg.utilityWeight * severity * ccUptime * ccTargets * allyWeight
	end

	local maxUtilityRatio = math.min(skillCfg.maxUtilityRatio, utilityRatio)
	local calculatedPower = (statPower * offenseMul * defenseMul + summonPower + objectivePower) * (1 + maxUtilityRatio) * math.max(0, tonumber(powerProfile.deliveryMultiplier) or 1)
	local breakdown = {
		statPower = statPower,
		calculatedPower = calculatedPower,
		bonusDps = bonusDps,
		offenseRatio = offenseRatio,
		offenseMultiplier = offenseMul,
		effectiveHpMultiplier = ehpMul,
		defenseMultiplier = defenseMul,
		summonPower = summonPower,
		objectivePower = objectivePower,
		utilityRatio = maxUtilityRatio
	}
	local fixedPower = tonumber(unit.fixedPower)

	if fixedPower ~= nil then
		breakdown.authoredBasePower = fixedPower

		if unit.fixedPowerIncludesSkills == true then
			breakdown.skillContribution = math.max(0, calculatedPower - statPower)
			breakdown.calibratedPower = fixedPower
			breakdown.fixedPowerIncludesSkills = true

			return fixedPower, statPower, breakdown
		end

		if next(powerProfile) ~= nil then
			local skillContribution = math.max(0, calculatedPower - statPower)
			local calibratedPower = fixedPower + skillContribution

			breakdown.skillContribution = skillContribution
			breakdown.calibratedPower = calibratedPower

			return calibratedPower, statPower, breakdown
		end

		return fixedPower, statPower, breakdown
	end

	return calculatedPower, statPower, breakdown
end

local function solveMonotonicBisect(_basePower, evalDeltaFn, targetDelta, lo, hi)
	if targetDelta <= 0 then
		return 0
	end

	local maxIters = 20
	local expansions = 0

	while expansions < 16 and targetDelta > evalDeltaFn(hi) do
		hi = hi * 2
		expansions = expansions + 1

		if hi > 1000000000 then
			break
		end
	end

	if targetDelta > evalDeltaFn(hi) then
		return hi
	end

	for i = 1, maxIters do
		local mid = (lo + hi) * 0.5
		local midVal = evalDeltaFn(mid)

		if math.abs(midVal - targetDelta) <= 0.01 then
			return mid
		end

		if not (midVal < targetDelta) then
			hi = mid
		else
			lo = mid
		end
	end

	return (lo + hi) * 0.5
end

-- 二分求解：要提升 targetDelta 点战力需要额外增加多少 HP / ATK / ASPD（供单位吸收数值平衡）
function M.solveDeltaHP(hp, atk, aspd, targetDelta)
	local rawBase = M.power(hp, atk, aspd)
	local basePower = type(rawBase) == "table" and rawBase[1] or rawBase

	local function evalHpDelta(delta)
		local rawNext = M.power(hp + math.max(0, delta), atk, aspd)
		local nextPower = type(rawNext) == "table" and rawNext[1] or rawNext

		return math.max(0, nextPower - basePower)
	end

	local base = getBaseline()
	local HP0 = math.max(1, (base.HP0 or 70) * 2)

	return solveMonotonicBisect(basePower, evalHpDelta, targetDelta, 0, HP0)
end

function M.solveDeltaATK(hp, atk, aspd, targetDelta)
	local rawBase = M.power(hp, atk, aspd)
	local basePower = type(rawBase) == "table" and rawBase[1] or rawBase

	local function evalAtkDelta(delta)
		local rawNext = M.power(hp, atk + math.max(0, delta), aspd)
		local nextPower = type(rawNext) == "table" and rawNext[1] or rawNext

		return math.max(0, nextPower - basePower)
	end

	local base = getBaseline()
	local ATK0 = math.max(1, (base.ATK0 or 9) * 2)

	return solveMonotonicBisect(basePower, evalAtkDelta, targetDelta, 0, ATK0)
end

function M.solveDeltaASPD(hp, atk, aspd, targetDelta)
	local clampedTarget = math.max(0, targetDelta or 0)

	if clampedTarget <= 0 then
		return 0
	end

	local safeHp = math.max(0, hp or 0)
	local safeAtk = math.max(0, atk or 0)

	if safeHp <= 0 or safeAtk <= 0 then
		return 0
	end

	local rawBase = M.power(hp, atk, aspd)
	local basePower = type(rawBase) == "table" and rawBase[1] or rawBase
	local evolution = Constants and Constants.evolution or {}
	local aspdGrowth = evolution and evolution.aspdGrowth or {}
	local internalScale = aspdGrowth.internalScale or 1

	if internalScale <= 0 then
		internalScale = 1
	end

	local function evalAspdDelta(delta)
		local rawNext = M.power(hp, atk, aspd + math.max(0, delta))
		local nextPower = type(rawNext) == "table" and rawNext[1] or rawNext

		return math.max(0, nextPower - basePower)
	end

	local base = getBaseline()
	local ASPD0 = math.max(0.25, (base.ASPD0 or 1.5) * 2)
	local rawDeltaAspd = solveMonotonicBisect(basePower, evalAspdDelta, clampedTarget, 0, ASPD0)
	local maxDeltaPerAbsorb = aspdGrowth.maxDeltaPerAbsorb or aspdGrowth.maxSolveDelta or 1.2
	local maxDeltaRel = aspdGrowth.maxDeltaRel or 0
	local relCap = 0

	if maxDeltaRel and maxDeltaRel > 0 then
		relCap = maxDeltaRel * math.max(0.05, aspd or 0)
	end

	local effectiveCap = maxDeltaPerAbsorb

	if relCap > 0 then
		effectiveCap = math.min(maxDeltaPerAbsorb, relCap)
	end

	local safeCap = math.max(1e-06, effectiveCap)

	return safeCap * math.tanh(rawDeltaAspd / safeCap) / internalScale
end

return M
