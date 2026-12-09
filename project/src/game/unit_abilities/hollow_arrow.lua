-- Submodule: src.game.unit_abilities.hollow_arrow

local spear_cyclone = require("src.game.unit_abilities.spear_cyclone")
local spellblade_vortex = require("src.game.unit_abilities.spellblade_vortex")
local arrow_rain = require("src.game.unit_abilities.arrow_rain")

local M = {
	CHARGE_FRAMES = {
		nil,
		nil,
		nil,
		nil,
		0.22,
		0.26,
		0.3
	}
}
local s1 = spellblade_vortex

function M.frameDuration(unit, a1)
	local skill = unit and unit.skill

	if skill and skill.kind == "HollowArrow" and skill.state == "active" and skill.hollowCast and not skill.hollowCast.fired and unit.anim and unit.anim.name == (skill.activeAnim or "attack2") then
		return M.CHARGE_FRAMES[unit.anim.frame] or a1
	end

	return a1
end

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and (unit.hp or 1) > 0 and not unit._venomMawSwallowed
end

local function canCastSkill(unit)
	return isUnitAlive(unit) and (unit.stunT or 0) <= 0 and (unit.fearT or 0) <= 0 and not unit._caveBasiliskPetrified and not unit._oathHelmStone and not unit._cosmicPressure and not unit._succubusCharm and not unit._wastelandPiperCharm and not unit._lizardWarlordSkillBlocked
end

M.targetable = s1.targetable

function M.nearest(bf, unit, a1, distFn)
	local candidate = arrow_rain.candidates(bf, unit, a1, distFn)[1]

	return candidate and candidate.target
end

function M.nearestAny(bf, unit, a1, distFn)
	local v1
	local v2

	for i, enemy in ipairs(bf.enemies or {}) do
		if s1.targetable(bf, unit, enemy, a1) then
			local v3 = distFn and distFn(unit, enemy) or ((enemy.x or 0) - (unit.x or 0))^2 + ((enemy.y or 0) - (unit.y or 0))^2

			if not v2 or v3 < v2 then
				v1, v2 = enemy, v3
			end
		end
	end

	return v1
end

function M.finish(unit)
	local skill = unit.skill

	skill.state, skill.active, skill.hollowCast, skill.targetRef, skill.cdT = nil, false, nil, nil, require("src.game.combat").chain_casting.reset(skill)
	unit._casting, unit._suppressAttack = false, false
	unit._forceAnim, unit._forceAnimT = nil, 0
end

function M.updateCast(bf, unit, dt, a1, distFn)
	local skill = unit.skill

	if not canCastSkill(unit) then
		if skill.state == "active" then
			M.finish(unit)
		end

		return
	end

	if skill.state == "active" then
		if not skill.hollowCast or not unit.anim or unit.anim.name ~= (skill.activeAnim or "attack2") then
			M.finish(unit)

			return
		end

		unit._casting, unit._suppressAttack = true, true
		unit._forceAnim, unit._forceAnimT = skill.activeAnim or "attack2", math.max(0.2, dt + 0.1)

		return
	end

	skill.cdT = math.min(skill.cd or 7, (skill.cdT or 0) + dt)

	if skill.cdT < (skill.cd or 7) then
		return
	end

	skill.ready = true

	if not unit.anim then
		return
	end

	local target = M.nearest(bf, unit, a1, distFn)

	if not target then
		return
	end

	require("src.game.combat").chain_casting.begin(unit)

	skill.state, skill.active, skill.ready, skill.cdT = "active", true, false, require("src.game.combat").chain_casting.reset(skill)
	skill.hollowCast = {
		fired = false,
		target = target
	}
	skill.targetRef = target
	unit._pendingWarriorHit, unit.shotPending, unit.pendingTarget = nil, false
	unit._casting, unit._suppressAttack = true, true
	unit._forceAnim, unit._forceAnimT = skill.activeAnim or "attack2", math.max(0.2, dt + 0.1)
	unit.anim.name, unit.anim.frame, unit.anim.t, unit.anim.reverse = unit._forceAnim, 1, 0
	unit.anim._desynced = true
	unit.facing = (target.x or 0) >= (unit.x or 0) and 1 or -1
	unit._attackFacing = unit.facing
end

function M.onAnimation(bf, unit, a1, a2, a3, distFn)
	local skill = unit.skill
	local hollowCast = skill and skill.hollowCast

	if not hollowCast then
		return
	end

	if not canCastSkill(unit) or not unit.anim or unit.anim.name ~= (skill.activeAnim or "attack2") then
		M.finish(unit)

		return
	end

	if not hollowCast.fired and (unit.anim.frame or 1) >= (skill.releaseFrame or 8) then
		unit.anim.frame, unit.anim.t = skill.releaseFrame or 8, 0
		hollowCast.fired = true

		local target = hollowCast.target

		if not M.targetable(bf, unit, target, a3) then
			target = M.nearest(bf, unit, a3, distFn) or M.nearestAny(bf, unit, a3, distFn)
		end

		if target then
			unit.facing = (target.x or 0) >= (unit.x or 0) and 1 or -1
			unit._attackFacing = unit.facing
		end

		hollowCast.arrow = require("src.game.projectiles").hollow_arrow.launch(bf, unit, target, a2, a1)
	end

	local activeAnim = a1 and a1.animations and a1.animations[skill.activeAnim or "attack2"]

	if unit.anim.frame > (activeAnim and activeAnim.frames or 10) then
		M.finish(unit)
	end
end

function M.swallowable(self)
	return spear_cyclone.isBasicProjectile(self) and not self.anchoredLaser and not self._spearCycloneDeflect and not self._hollowArrowSwallowed and (self.spawnDelay or 0) <= 0 and self.state ~= "dying" and self.state ~= "post_hit_travel"
end

function M.multiplier(skill)
	local v1 = math.min(skill.maxSwallow or 2, #(skill.swallows or {}))

	return (skill.dmgMul or 1.7) + (skill.swallowDmgMul or 0.3) * v1
end

function M.strike(a1, opts, a2, a3, fn)
	if not s1.targetable(a1, opts.owner, a2, a3) then
		return false
	end

	if opts.awakeningPierced then
		require("src.game.awakening").extra(a1, opts.owner, a2, (opts.atk or 0) * require("src.game.awakening").param(opts.owner, "A23", "rear_target_atk_pct") / 100)

		return true
	end

	fn(a2, (opts.atk or 0) * M.multiplier(opts), opts.owner, nil, {
		hollowArrow = true,
		battleSkillDamage = true,
		basicAttack = false,
		chainCast = opts.chainCast or false,
		awakeningCast = opts.awakeningCast
	})

	return true
end

return M
