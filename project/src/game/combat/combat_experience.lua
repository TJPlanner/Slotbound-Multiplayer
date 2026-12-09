-- Submodule: src.game.combat.combat_experience

local bounty = require("src.game.combat.bounty")

local M = {}
local Randomoption = require("src.data.randomoption")

local function fn1(unit)
	for i, item in ipairs(unit and (unit.randomOptions or unit.randomOption and {
		unit.randomOption
	}) or {}) do
		if tostring(item.id) == "24" then
			return item
		end
	end
end

function M.directSource(bf, unit, opts)
	if bf and bf._combatExperienceContext and bf._combatExperienceContext.excluded then
		return nil
	end

	if opts and opts.combatExperienceSource ~= nil then
		unit = opts.combatExperienceSource
	end

	if not unit or unit.side ~= "ally" or unit.isItemEffect or unit.isSummon or unit.isClone or unit.isShadowMinion or unit.isUndyingSoul or unit.isFireSpirit or unit.isTower or unit.isDecoyDummy or unit.isGuardianGolem or opts and (opts.itemDamage or opts.fromItem) then
		return nil
	end

	return unit
end

function M.basicDamage(bf, unit, damage, opts)
	if not opts or opts.basicAttack ~= true or opts.battleSkillDamage or opts.skillDamage or opts.skillAttack or opts.skillBig or opts.dot or opts.combatExperienceReplay then
		return damage
	end

	local v1 = fn1(M.directSource(bf, unit, opts))

	if not v1 then
		return damage
	end

	return damage * (1 + Randomoption.getCombatExperienceProgress(v1) * 0.01)
end

function M.recordDamage(bf, target, damage, unit, opts)
	bounty.recordDamage(bf, target, damage, unit, opts)

	if not target or target.side ~= "enemy" or target.dying or (damage or 0) <= 0 or opts and opts.combatExperienceReplay or target._combatExperienceKiller ~= nil then
		return
	end

	local effectiveHp = (target.hp or 0) - ((bf.timeStopT or 0) > 0 and (target._storedDamage or 0) or 0)

	if effectiveHp > 0 and effectiveHp <= damage then
		target._combatExperienceKiller = M.directSource(bf, unit, opts) or false
	end
end

function M.onDeath(bf, unit)
	bounty.onDeath(bf, unit)

	if not unit or unit.side ~= "enemy" then
		return
	end

	local greatswordDismountParent = unit._greatswordDismountParent or unit

	if greatswordDismountParent._combatExperienceDeathCounted then
		return
	end

	greatswordDismountParent._combatExperienceDeathCounted = true

	if not greatswordDismountParent._waveSpawnEnemy or unit.isSummon or unit.isClone or unit.isHusk or unit.isStructure or unit.isTower or unit.isCrystalGuardWall or unit._batMatronSummon then
		return
	end

	local combatExperienceKiller = unit._combatExperienceKiller
	local v1 = fn1(combatExperienceKiller or nil)

	if not v1 then
		return
	end

	local v2, v3, v4 = Randomoption.getCombatExperienceProgress(v1)

	v1.combatExperienceKills = v4 + 1

	local rosterIndex = combatExperienceKiller.rosterIndex
	local rosterUnits = rosterIndex and bf.rosterUnits and bf.rosterUnits[rosterIndex]
	local v5 = fn1(rosterUnits)

	if v5 then
		v5.combatExperienceKills = v1.combatExperienceKills
	end

	local rosterSpawnMeta = rosterIndex and bf.rosterSpawnMeta and bf.rosterSpawnMeta[rosterIndex]
	local v6 = fn1(rosterSpawnMeta)

	if v6 then
		v6.combatExperienceKills = v1.combatExperienceKills
	end
end

function M.wrapDamage(bf, fn)
	return function(a1, a2, unit, a3, opts)
		local combatExperienceContext = bf._combatExperienceContext
		local v1 = M.directSource(bf, unit, opts)

		bf._combatExperienceContext = {
			source = unit,
			excluded = not v1,
			bountySource = bounty.source(bf, unit, opts) or false
		}

		local v2 = fn(a1, a2, unit, a3, opts)

		bf._combatExperienceContext = combatExperienceContext

		return v2
	end
end

return M
