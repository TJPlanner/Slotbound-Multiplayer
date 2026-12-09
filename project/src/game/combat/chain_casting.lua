-- Submodule: src.game.combat.chain_casting

local combat_experience = require("src.game.combat.combat_experience")

local M = {}
local Skill = require("src.data.skill")

-- 读取单位随机词条 #30（连锁施法）的冷却返还比例（上限 35%）
local function getRandomOptionBonus(unit)
	for i, item in ipairs(unit and (unit.randomOptions or unit.randomOption and {
		unit.randomOption
	}) or {}) do
		if tostring(item.id) == "30" then
			return math.max(0, math.min(0.35, math.abs(tonumber(tostring(item.variant and item.variant.value or ""):match("[-+]?%d+%.?%d*")) or 15) / 100))
		end
	end
end

-- 技能起手钩子：通知觉醒/遗物系统，并为攻击类技能建立本次施法的连锁追踪上下文
function M.begin(unit)
	require("src.game.awakening").skillBegin(unit)
	require("src.game.unit_abilities").rift_arsenal.allyCast(unit)
	require("src.game.unit_abilities").spell_echo.allyCast(unit)
	require("src.game.combat").drowned_scepter.onCast(unit and unit._awakeningBattle, unit)
	require("src.game.combat").demon_pact.onCast(unit and unit._awakeningBattle, unit)

	local skill = unit and unit.skill
	local randomOptionBonus = getRandomOptionBonus(unit)
	local reapersHourglassRatio = require("src.game.combat").reapers_hourglass.ratio(unit and unit._awakeningBattle)

	if not skill or not randomOptionBonus and not reapersHourglassRatio or not combat_experience.directSource(nil, unit) or not Skill.isAttackSkillKind(skill.kind) then
		return
	end

	if skill._chainCast and (skill.state == "active" or skill.state == "casting" or skill.state == "precast") then
		return skill._chainCast
	end

	skill._chainCast = {
		used = false,
		owner = unit,
		skill = skill
	}
	skill._chainResetCredit = nil

	if randomOptionBonus then
		skill.cdT = 0
	end

	return skill._chainCast
end

function M.capture(unit)
	return unit and unit.skill and unit.skill._chainCast or false
end

-- 结算并返回本次施法累积的冷却返还值（合并词条返还与死神沙漏结余）
function M.reset(skill)
	local chainResetCredit = skill and skill._chainResetCredit or 0
	local chainCast = skill and skill._chainCast
	local hourglassCredit = 0

	if chainCast and chainCast.hourglassPending then
		hourglassCredit, chainCast.hourglassPending = chainCast.hourglassPending
	elseif chainCast and chainCast.hourglassDirect and (tonumber(skill.cdT) or 0) < (tonumber(skill.cd) or 0) then
		hourglassCredit, chainCast.hourglassDirect = chainCast.hourglassDirect
	end

	if hourglassCredit > 0 then
		chainResetCredit = math.min(math.max(chainResetCredit, tonumber(skill.cd) or 0), chainResetCredit + hourglassCredit)
	end

	return chainResetCredit
end

-- 在致死一击发生前标记击杀来源，仅统计直接攻击技能伤害（排除普攻/DOT/反伤）
function M.recordDamage(bf, target, damage, source, opts, isIndirect)
	if not target or target.side ~= "enemy" or target.dying or (damage or 0) <= 0 or target._chainCastingLethal ~= nil or opts and opts.combatExperienceReplay then
		return
	end

	local effectiveHp = (target.hp or 0) - ((bf.timeStopT or 0) > 0 and (target._storedDamage or 0) or 0)

	if effectiveHp <= 0 or damage < effectiveHp then
		return
	end

	target._chainCastingLethal = false

	if isIndirect or not opts or not opts.battleSkillDamage and not opts.skillDamage and not opts.skillAttack or opts.basicAttack or opts.itemDamage or opts.fromItem or opts.imprintDamage or opts.indirect or opts.reflected or opts.reflection then
		return
	end

	source = combat_experience.directSource(bf, source, opts)

	if not source or source._inChainProcess or source._inTransferProcess then
		return
	end

	local chainCast = opts.chainCast

	if chainCast == nil and not opts.dot and not opts.burn and not opts.bleed and not opts.poison then
		chainCast = M.capture(source)
	end

	if chainCast and chainCast.owner == source then
		target._chainCastingLethal = chainCast
		target._chainCastingDirect = not opts.dot and not opts.burn and not opts.bleed and not opts.poison and not opts.damageOverTime
	end
end

-- 敌人阵亡时触发：按剩余冷却 × 词条比例返还冷却，并同步驱动死神沙漏与觉醒计数
function M.onDeath(victim)
	if not victim or victim.side ~= "enemy" or victim._chainCastingDeathHandled then
		return
	end

	victim._chainCastingDeathHandled = true

	local chainCastingLethal = victim._chainCastingLethal

	if not chainCastingLethal then
		return
	end

	local owner = chainCastingLethal.owner
	local skill = chainCastingLethal.skill

	if not owner or owner.skill ~= skill then
		return
	end

	if not chainCastingLethal.hourglass and victim._chainCastingDirect and require("src.game.combat").reapers_hourglass.refund(owner._awakeningBattle, owner, skill, chainCastingLethal) > 0 then
		chainCastingLethal.hourglass = true
	end

	if chainCastingLethal.used then
		return
	end

	local randomOptionBonus = getRandomOptionBonus(owner)

	if not randomOptionBonus then
		return
	end

	chainCastingLethal.used = true

	local cd = math.max(0, tonumber(skill.cd) or 0)
	local cdT = tonumber(skill.cdT) or 0
	local remainingCd = math.max(0, cd - cdT)

	if remainingCd <= 0 then
		return
	end

	local refundCd = remainingCd * randomOptionBonus

	skill.cdT = cdT + refundCd

	require("src.game.awakening").externalCooldown(owner, refundCd)

	skill._chainResetCredit = (skill._chainResetCredit or 0) + refundCd
end

return M
