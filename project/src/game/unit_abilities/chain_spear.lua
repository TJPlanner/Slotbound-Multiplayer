-- Submodule: src.game.unit_abilities.chain_spear

local collision_drive = require("src.game.unit_abilities.collision_drive")
local spellblade_vortex = require("src.game.unit_abilities.spellblade_vortex")
local arrow_rain = require("src.game.unit_abilities.arrow_rain")
local hollow_arrow = require("src.game.unit_abilities.hollow_arrow")

local M = {
	LIFT = 3,
	PULL_TO = 55,
	RANGE = 180
}
local s1 = spellblade_vortex

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and (unit.hp or 1) > 0 and not unit._venomMawSwallowed
end

function M.canAct(unit)
	return isUnitAlive(unit) and (unit.stunT or 0) <= 0 and (unit.fearT or 0) <= 0 and not unit._caveBasiliskPetrified and not unit._oathHelmStone and not unit._cosmicPressure and not unit._succubusCharm and not unit._wastelandPiperCharm and not unit._lizardWarlordSkillBlocked
end

M.targetable = s1.targetable

local function distSq(unit, enemy, distFn)
	return distFn and distFn(unit, enemy) or ((enemy.x or 0) - (unit.x or 0))^2 + ((enemy.y or 0) - (unit.y or 0))^2
end

function M.range(unit)
	return tonumber(unit.skill and unit.skill.range) or M.RANGE
end

function M.inRange(bf, unit, enemy, a1, distFn)
	if not s1.targetable(bf, unit, enemy, a1) then
		return false
	end

	local v1 = M.range(unit)

	return require("src.game.awakening").skillMetric(unit, enemy, distSq(unit, enemy, distFn)) <= v1 * v1
end

function M.farthest(bf, unit, a1, distFn)
	local v1
	local v2

	for i, enemy in ipairs(bf.enemies or {}) do
		if M.inRange(bf, unit, enemy, a1, distFn) then
			local v3 = distSq(unit, enemy, distFn)

			if not v2 or v2 < v3 then
				v1, v2 = enemy, v3
			end
		end
	end

	return v1
end

function M.finish(unit)
	local skill = unit.skill

	skill.state, skill.active, skill.spearCast, skill.targetRef, skill.cdT = nil, false, nil, nil, require("src.game.combat").chain_casting.reset(skill)
	unit._casting, unit._suppressAttack = false, false
	unit._forceAnim, unit._forceAnimT = nil, 0
end

function M.updateCast(bf, unit, dt, a1, distFn)
	local skill = unit.skill

	if not M.canCast(unit) then
		if skill.state == "active" then
			M.finish(unit)
		end

		return
	end

	if skill.state == "active" then
		if not skill.spearCast or not unit.anim or unit.anim.name ~= (skill.activeAnim or "attack2") then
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

	local target = M.farthest(bf, unit, a1, distFn)

	if not target then
		return
	end

	require("src.game.combat").chain_casting.begin(unit)

	skill.state, skill.active, skill.ready, skill.cdT = "active", true, false, require("src.game.combat").chain_casting.reset(skill)
	skill.spearCast = {
		fired = false,
		target = target
	}
	skill.targetRef = target
	unit._pendingSpearHit, unit.shotPending, unit.pendingTarget = nil, false
	unit._casting, unit._suppressAttack = true, true
	unit._forceAnim, unit._forceAnimT = skill.activeAnim or "attack2", math.max(0.2, dt + 0.1)
	unit.anim.name, unit.anim.frame, unit.anim.t, unit.anim.reverse = unit._forceAnim, 1, 0
	unit.anim._desynced = true
	unit.facing = (target.x or 0) >= (unit.x or 0) and 1 or -1
	unit._attackFacing = unit.facing
end

M.canCast = M.canAct

function M.onAnimation(bf, unit, a1, a2, a3, distFn)
	local skill = unit.skill
	local spearCast = skill and skill.spearCast

	if not spearCast then
		return
	end

	if not M.canCast(unit) or not unit.anim or unit.anim.name ~= (skill.activeAnim or "attack2") then
		M.finish(unit)

		return
	end

	local releaseFrame = skill.releaseFrame or 3

	if not spearCast.fired and releaseFrame <= (unit.anim.frame or 1) then
		unit.anim.frame, unit.anim.t = releaseFrame, 0
		spearCast.fired = true

		local target = spearCast.target

		if not M.targetable(bf, unit, target, a3) then
			target = M.farthest(bf, unit, a3, distFn) or hollow_arrow.nearestAny(bf, unit, a3, distFn)
		end

		if target then
			unit.facing = (target.x or 0) >= (unit.x or 0) and 1 or -1
			unit._attackFacing = unit.facing
		end

		spearCast.spear = require("src.game.projectiles").chain_spear.launch(bf, unit, target, a2, a1)
	end

	if spearCast.fired and spearCast.spear and not spearCast.spear.finished then
		unit.anim.frame, unit.anim.t = releaseFrame, 0
	end

	local activeAnim = a1 and a1.animations and a1.animations[skill.activeAnim or "attack2"]

	if unit.anim.frame > (activeAnim and activeAnim.frames or 6) then
		M.finish(unit)
	end
end

function M.bite(a1, opts, a2, fn)
	local target = opts.target

	if not s1.targetable(a1, opts.owner, target, a2) then
		return false
	end

	fn(target, (opts.atk or 0) * (opts.dmgMul or 1.5), opts.owner, nil, {
		chainSpear = true,
		battleSkillDamage = true,
		basicAttack = false,
		chainCast = opts.chainCast or false,
		awakeningCast = opts.awakeningCast
	})

	if opts.bleed and isUnitAlive(target) then
		M.bleed(opts, target)
		require("src.game.awakening").bleedBurst(a1, opts.owner, target)
	end

	return true
end

function M.bleed(opts, target)
	local bleed = opts.bleed
	local mul = math.max(1, math.floor((opts.atk or 0) * bleed.mul + 0.5))
	local bleed2 = target._bleed

	if bleed2 and (bleed2.t or 0) < (bleed2.dur or 3) then
		bleed2.t, bleed2.dur = 0, bleed2.awakeningCompressed and bleed.dur * 0.5 or bleed.dur

		if mul > (bleed2.dmg or 0) then
			if bleed2.awakeningCompressed then
				bleed2.dur, bleed2.tickInterval, bleed2.nextTick = bleed.dur, bleed.interval, math.min(bleed2.nextTick or bleed.interval, bleed.interval)
			end

			bleed2.dmg, bleed2.source, bleed2.chainCast, bleed2.awakeningCompressed = mul, opts.owner, opts.chainCast or false
		end

		return bleed2
	end

	target._bleed = {
		t = 0,
		dmg = mul,
		dur = bleed.dur,
		tickInterval = bleed.interval,
		nextTick = bleed.interval,
		source = opts.owner,
		chainCast = opts.chainCast or false
	}

	return target._bleed
end

function M.dragGoal(a1, a2, a3)
	local target = a2.target
	local owner = a2.owner

	if not s1.targetable(a1, owner, target, a3) or not arrow_rain.pushable(target) then
		return nil
	end

	local v1 = (target.x or 0) - (owner.x or 0)
	local v2 = (target.y or 0) - (owner.y or 0)
	local dist = math.sqrt(v1 * v1 + v2 * v2)
	local pullTo = a2.pullTo or M.PULL_TO

	if dist <= pullTo + 1 then
		return nil
	end

	return (owner.x or 0) + v1 / dist * pullTo, (owner.y or 0) + v2 / dist * pullTo
end

function M.seize(self, a1, a2)
	self._chainSpearDrag = {
		age = 0,
		t = 0,
		spear = a1,
		dur = a2
	}
	self._kb = nil

	collision_drive.interrupt(self)
end

function M.release(unit, a1)
	local chainSpearDrag = unit and unit._chainSpearDrag

	if chainSpearDrag and (not a1 or chainSpearDrag.spear == a1) then
		unit._chainSpearDrag = nil

		if (unit.stunT or 0) <= 0 and not unit._casting then
			unit._suppressAttack = false
		end
	end
end

function M.tick(unit, dt)
	local chainSpearDrag = unit._chainSpearDrag

	if not chainSpearDrag then
		return
	end

	chainSpearDrag.age = chainSpearDrag.age + math.max(0, dt or 0)

	if chainSpearDrag.spear.finished or chainSpearDrag.age > chainSpearDrag.dur + 0.5 or not isUnitAlive(unit) then
		M.release(unit)
	end
end

function M.dragLift(self, a1)
	local chainSpearDrag = self and self._chainSpearDrag

	if not chainSpearDrag then
		return 0
	end

	local dur = math.max(0, math.min(1, chainSpearDrag.t / math.max(0.001, chainSpearDrag.dur)))

	return 4 * dur * (1 - dur) * M.LIFT * (a1 or 1)
end

return M
