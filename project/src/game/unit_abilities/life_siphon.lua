-- Submodule: src.game.unit_abilities.life_siphon

local spellblade_vortex = require("src.game.unit_abilities.spellblade_vortex")
local arrow_rain = require("src.game.unit_abilities.arrow_rain")
local hollow_arrow = require("src.game.unit_abilities.hollow_arrow")
local chain_spear = require("src.game.unit_abilities.chain_spear")

local M = {}
local s1 = spellblade_vortex

M.canAct = chain_spear.canAct
M.targetable = s1.targetable

function M.runtime(unit)
	return require("src.game.awakening").runtime(unit)
end

function M.candidates(bf, unit, a1, distFn)
	local range = tonumber(M.runtime(unit).range)

	if not range then
		return arrow_rain.candidates(bf, unit, a1, distFn)
	end

	local candidates = {}

	for i, enemy in ipairs(bf.enemies or {}) do
		if s1.targetable(bf, unit, enemy, a1) then
			local v1 = distFn and distFn(unit, enemy) or ((enemy.x or 0) - (unit.x or 0))^2 + ((enemy.y or 0) - (unit.y or 0))^2

			if require("src.game.awakening").skillMetric(unit, enemy, v1) <= range * range then
				candidates[#candidates + 1] = {
					target = enemy,
					d = v1,
					index = i
				}
			end
		end
	end

	table.sort(candidates, function(a, b)
		if a.d == b.d then
			return a.index < b.index
		end

		return a.d < b.d
	end)

	return candidates
end

function M.healthiest(bf, unit, a1, distFn)
	local v1

	for i, candidate in ipairs(M.candidates(bf, unit, a1, distFn)) do
		if not v1 or (candidate.target.hp or 0) > (v1.hp or 0) then
			v1 = candidate.target
		end
	end

	return v1
end

function M.targets(bf, unit, a1, distFn, a2, a3)
	local list = {}

	for i, candidate in ipairs(M.candidates(bf, unit, a1, distFn)) do
		list[#list + 1] = candidate
	end

	table.sort(list, function(a, b)
		local hp = a.target.hp or 0
		local hp2 = b.target.hp or 0

		if hp ~= hp2 then
			return hp2 < hp
		end

		if a.d ~= b.d then
			return a.d < b.d
		end

		return a.index < b.index
	end)

	local list2 = {}
	local v1 = {}

	if a3 and M.targetable(bf, unit, a3, a1) then
		list2[1], v1[a3] = a3, true
	end

	for j, item in ipairs(list) do
		if a2 <= #list2 then
			break
		end

		if not v1[item.target] then
			list2[#list2 + 1], v1[item.target] = item.target, true
		end
	end

	return list2
end

function M.finish(unit)
	local skill = unit.skill
	local siphonCast = skill.siphonCast

	if siphonCast and siphonCast.bolt and siphonCast.bolt.state == "charge" then
		siphonCast.bolt.finished = true
	end

	skill.state, skill.active, skill.siphonCast, skill.targetRef, skill.cdT = nil, false, nil, nil, require("src.game.combat").chain_casting.reset(skill)
	unit._casting, unit._suppressAttack = false, false
	unit._forceAnim, unit._forceAnimT = nil, 0
end

function M.updateCast(bf, unit, dt, a1, distFn)
	local skill = unit.skill

	if not M.canAct(unit) then
		if skill.state == "active" then
			M.finish(unit)
		end

		return
	end

	local activeAnim = skill.activeAnim or "attack"

	if skill.state == "active" then
		if not skill.siphonCast or not unit.anim or unit.anim.name ~= activeAnim then
			M.finish(unit)

			return
		end

		unit._casting, unit._suppressAttack = true, true
		unit._forceAnim, unit._forceAnimT = activeAnim, math.max(0.2, dt + 0.1)

		return
	end

	unit._footingHold = nil
	skill.cdT = math.min(skill.cd or 6, (skill.cdT or 0) + dt)

	if skill.cdT < (skill.cd or 6) then
		return
	end

	skill.ready = true

	if not unit.anim then
		return
	end

	local target = M.healthiest(bf, unit, a1, distFn)

	if not target then
		return
	end

	local RangedFooting = require("src.game.combat").ranged_footing

	if RangedFooting.applies(unit) and not RangedFooting.canAttack(unit) then
		unit._footingHold = true

		return
	end

	require("src.game.combat").chain_casting.begin(unit)

	skill.state, skill.active, skill.ready, skill.cdT = "active", true, false, require("src.game.combat").chain_casting.reset(skill)
	skill.siphonCast = {
		fired = false,
		target = target,
		count = math.max(1, tonumber(M.runtime(unit).maxTargets) or 1)
	}
	skill.targetRef = target
	unit._pendingWarriorHit, unit.shotPending, unit.pendingTarget = nil, false
	unit._casting, unit._suppressAttack = true, true
	unit._forceAnim, unit._forceAnimT = activeAnim, math.max(0.2, dt + 0.1)
	unit.anim.name, unit.anim.frame, unit.anim.t, unit.anim.reverse = activeAnim, 1, 0
	unit.anim._desynced = true
	unit.facing = (target.x or 0) >= (unit.x or 0) and 1 or -1
	unit._attackFacing = unit.facing
	skill.siphonCast.bolt = require("src.game.projectiles").life_siphon.spawn(bf, unit, target)
end

function M.onAnimation(bf, unit, a1, a2, a3, distFn)
	local skill = unit.skill
	local siphonCast = skill and skill.siphonCast

	if not siphonCast then
		return
	end

	if not M.canAct(unit) or not unit.anim or unit.anim.name ~= (skill.activeAnim or "attack") then
		M.finish(unit)

		return
	end

	local releaseFrame = skill.releaseFrame or 5

	if not siphonCast.fired and releaseFrame <= (unit.anim.frame or 1) then
		unit.anim.frame, unit.anim.t = releaseFrame, 0
		siphonCast.fired = true

		local targets = M.targets(bf, unit, a3, distFn, siphonCast.count or 1, siphonCast.target)

		if not targets[1] then
			targets[1] = hollow_arrow.nearestAny(bf, unit, a3, distFn)
		end

		if targets[1] then
			unit.facing = (targets[1].x or 0) >= (unit.x or 0) and 1 or -1
			unit._attackFacing = unit.facing
		end

		siphonCast.bolts = M.volley(bf, unit, targets, a2, a1, siphonCast.bolt)
		siphonCast.bolt = siphonCast.bolts[1]

		return
	end

	local activeAnim = a1 and a1.animations and a1.animations[skill.activeAnim or "attack"]

	if unit.anim.frame > (activeAnim and activeAnim.frames or 7) then
		M.finish(unit)
	end
end

function M.volley(bf, unit, targets, a1, a2, a3)
	local v1 = {}

	for i = 1, #targets do
		v1[i] = i
	end

	table.sort(v1, function(a, b)
		return (targets[a].y or 0) < (targets[b].y or 0)
	end)

	local bend = tonumber(M.runtime(unit).bend) or 0
	local v2 = {}

	for j, item in ipairs(v1) do
		v2[item] = #targets > 1 and bend * ((j - 1) / (#targets - 1) * 2 - 1) or 0
	end

	local LifeSiphon = require("src.game.projectiles").life_siphon

	if not a3 or not LifeSiphon.release(bf, a3, targets[1], a1, v2[1] or 0) then
		a3 = LifeSiphon.launch(bf, unit, targets[1], a1, a2, v2[1] or 0)
	end

	local v3 = {
		a3
	}

	for k = 2, #targets do
		v3[k] = LifeSiphon.launch(bf, unit, targets[k], a1, a2, v2[k])
	end

	return v3
end

function M.strike(a1, opts, unit, a2, fn)
	if not s1.targetable(a1, opts.owner, unit, a2) then
		return 0
	end

	local hp = math.max(0, tonumber(unit.hp) or 0)

	fn(unit, (opts.atk or 0) * (opts.dmgMul or 1.6), opts.owner, nil, {
		lifeSiphon = true,
		battleSkillDamage = true,
		basicAttack = false,
		chainCast = opts.chainCast or false,
		awakeningCast = opts.awakeningCast
	})

	return math.max(0, hp - math.max(0, tonumber(unit.hp) or 0))
end

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and (unit.hp or 0) > 0
end

function M.standing(unit)
	return isUnitAlive(unit) and true or false
end

local function fn1(unit, a1)
	return ((unit.hp or 0) + (a1 and a1[unit] or 0)) / math.max(1e-09, tonumber(unit.maxhp) or 0)
end

function M.wounded(bf, a1, a2, a3)
	local v1
	local v2

	for i, unit in ipairs(bf and bf.allies or {}) do
		local maxhp = tonumber(unit.maxhp) or 0

		if isUnitAlive(unit) and maxhp > 0 and not unit.isDecoyDummy and not unit.isGuardianGolem and (not a3 or not require("src.game.unit_abilities").dimensional_duel.separated(bf, a3, unit)) then
			local v3 = fn1(unit, a2)

			if v3 <= (a1 or 0.7) + 1e-09 and (not v2 or v3 < v2) then
				v1, v2 = unit, v3
			end
		end
	end

	return v1
end

function M.woundedEnough(unit, a1, a2)
	return fn1(unit, a2) <= (a1 or 0.7) + 1e-09
end

function M.healable(unit)
	return isUnitAlive(unit) and not unit.isDecoyDummy and not unit.isGuardianGolem
end

function M.heal(a1, a2, a3)
	local awakeningNativeHeal = require("src.game.awakening").nativeHeal(a1, a2.owner, a3, math.max(0, a2.amount or 0), {})

	if not a2.awakeningShieldUsed then
		a2.awakeningShieldUsed = true

		require("src.game.awakening").shield(a1, a3, "M31", (a2.awakeningATK or 0) * require("src.game.awakening").param(a2.owner, "M31", "orb_shield_atk_pct") / 100, nil, a2.owner)
	end

	if awakeningNativeHeal > 0 then
		require("src.ui.effects").healing_feedback.apply(a3, awakeningNativeHeal)
		require("src.ui.effects").healing_feedback.healerPlus(a1, a3)
	end

	return awakeningNativeHeal
end

function M.endBattle(bf)
	for i, unit in ipairs(bf and bf.allies or {}) do
		if unit.skill and unit.skill.kind == "LifeSiphon" and unit.skill.siphonCast then
			M.finish(unit)
		end

		unit._lifeOrb, unit._lifeOrbs = nil
	end

	for j, item in ipairs(bf and bf.vfx or {}) do
		if item.kind == "life_siphon" or item.kind == "life_orb" then
			item.finished = true
		end
	end
end

return M
