-- Submodule: src.game.unit_abilities.spellblade_vortex

local M = {}

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and (unit.hp or 1) > 0 and not unit._venomMawSwallowed
end

local function canCastSkill(unit)
	return isUnitAlive(unit) and (unit.stunT or 0) <= 0 and (unit.fearT or 0) <= 0 and not unit._caveBasiliskPetrified and not unit._oathHelmStone and not unit._cosmicPressure and not unit._succubusCharm and not unit._wastelandPiperCharm and not unit._lizardWarlordSkillBlocked
end

function M.targetable(bf, unit, target, fn)
	return isUnitAlive(target) and (not fn or fn(target, unit, bf)) and (not _G.__slotStage6RiftTargetAllowed or _G.__slotStage6RiftTargetAllowed(bf, unit, target))
end

local function distSq(target, enemy, distFn)
	return distFn and distFn(target, enemy) or ((target.x or 0) - (enemy.x or 0))^2 + ((target.y or 0) - (enemy.y or 0))^2
end

function M.farthest(bf, unit, fn, distFn)
	local v1
	local v2 = -1

	for i, enemy in ipairs(bf.enemies or {}) do
		if M.targetable(bf, unit, enemy, fn) then
			local v3 = distSq(unit, enemy, distFn)

			if not v1 or require("src.game.awakening").param(unit, "W23", "primary_target_policy") == "closest" and v3 < v2 or require("src.game.awakening").param(unit, "W23", "primary_target_policy") ~= "closest" and v2 < v3 then
				v1, v2 = enemy, v3
			end
		end
	end

	return v1
end

function M.finish(unit)
	local skill = unit.skill

	skill.state, skill.active, skill.vortexCast, skill.targetRef, skill.cdT = nil, false, nil, nil, require("src.game.combat").chain_casting.reset(skill)
	unit._casting, unit._suppressAttack = false, false
	unit._forceAnim, unit._forceAnimT = nil, 0
end

function M.updateCast(bf, unit, dt, fn, distFn)
	local skill = unit.skill

	if not canCastSkill(unit) then
		if skill.state == "active" then
			M.finish(unit)
		end

		return
	end

	if skill.state == "active" then
		if not skill.vortexCast or not unit.anim or unit.anim.name ~= (skill.activeAnim or "attack2") then
			M.finish(unit)

			return
		end

		unit._casting, unit._suppressAttack = true, true
		unit._forceAnim, unit._forceAnimT = skill.activeAnim or "attack2", math.max(0.2, dt + 0.1)

		return
	end

	skill.cdT = math.min(skill.cd or 6, (skill.cdT or 0) + dt)

	if skill.cdT < (skill.cd or 6) then
		return
	end

	skill.ready = true

	if not unit.anim then
		return
	end

	local target = M.farthest(bf, unit, fn, distFn)

	if not target then
		return
	end

	require("src.game.combat").chain_casting.begin(unit)

	skill.state, skill.active, skill.ready, skill.cdT = "active", true, false, require("src.game.combat").chain_casting.reset(skill)
	skill.vortexCast = {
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

function M.onAnimation(bf, unit, a1, a2, fn, distFn, a3)
	local skill = unit.skill
	local vortexCast = skill and skill.vortexCast

	if not vortexCast then
		return
	end

	if not canCastSkill(unit) or not unit.anim or unit.anim.name ~= (skill.activeAnim or "attack2") then
		M.finish(unit)

		return
	end

	if not vortexCast.fired and (unit.anim.frame or 1) >= (skill.releaseFrame or 3) then
		unit.anim.frame, unit.anim.t = skill.releaseFrame or 3, 0
		vortexCast.fired = true

		local target = vortexCast.target

		if not M.targetable(bf, unit, target, fn) then
			target = M.farthest(bf, unit, fn, distFn)
		end

		if target then
			(a3 or require("src.game.projectiles").spellblade_vortex.launch)(bf, unit, target, a2, distFn, a1)
		end
	end

	local activeAnim = a1 and a1.animations and a1.animations[skill.activeAnim or "attack2"]

	if unit.anim.frame > (activeAnim and activeAnim.frames or 8) then
		M.finish(unit)
	end
end

function M.impact(bf, opts, fn, fn2)
	if opts.applied then
		return
	end

	opts.applied = true

	local target = opts.target

	if not M.targetable(bf, opts.owner, target, fn) then
		opts.finished = true

		return
	end

	local candidates = {}
	local v1 = {
		[target] = true
	}

	for i, enemy in ipairs(bf.enemies or {}) do
		if not v1[enemy] and M.targetable(bf, opts.owner, enemy, fn) then
			v1[enemy] = true
			candidates[#candidates + 1] = {
				target = enemy,
				d = distSq(target, enemy, opts.metric),
				index = i
			}
		end
	end

	table.sort(candidates, function(a, b)
		if a.d == b.d then
			return a.index < b.index
		end

		return a.d < b.d
	end)

	local v2 = {
		target
	}
	local BranchingBloom = require("src.game.combat").branching_bloom

	for j = 1, math.min(#candidates, BranchingBloom.limit(bf, opts.owner, 2) - 1) do
		v2[#v2 + 1] = candidates[j].target
	end

	opts.victims = v2

	local target2 = v2[2]

	if target2 and not target2.isBoss and not target2.isFinalBoss and not target2.finalBoss then
		local v3 = (target.x or 0) - (target2.x or 0)
		local v4 = (target.y or 0) - (target2.y or 0)
		local dist = math.sqrt(v3 * v3 + v4 * v4)

		if dist > 1e-06 then
			local pullDistance = math.min(opts.pullDistance or 50, dist)

			opts.pull = {
				progress = 0,
				target = target2,
				dx = v3 / dist * pullDistance,
				dy = v4 / dist * pullDistance
			}
		end
	end

	require("src.game.awakening").skillTargets(bf, opts.owner, v2, 2, function(target3)
		return M.targetable(bf, opts.owner, target3, fn)
	end)

	for k, item in ipairs(v2) do
		local v5 = (opts.atk or 0) * (k == 1 and (opts.dmgMul or 1.4) or opts.splashDmgMul or 0.8)

		if not BranchingBloom.extra(bf, opts.owner, k, 2, item, v5, fn2) then
			fn2(item, v5, opts.owner, nil, {
				battleSkillDamage = true,
				basicAttack = false,
				chainCast = opts.chainCast or false,
				awakeningCast = opts.awakeningCast
			})
		end
	end
end

function M.advancePull(bf, a1, a2, fn)
	local pull = a1.pull

	if not pull then
		return
	end

	local target = pull.target

	if not M.targetable(bf, a1.owner, target, fn) or target.isBoss or target.isFinalBoss or target.finalBoss then
		a1.pull = nil

		return
	end

	local progress = math.max(pull.progress, math.min(1, a2))
	local v1 = pull.progress * pull.progress * (3 - 2 * pull.progress)
	local v2 = progress * progress * (3 - 2 * progress)

	target.x, target.y = (target.x or 0) + pull.dx * (v2 - v1), (target.y or 0) + pull.dy * (v2 - v1)
	pull.progress = progress
end

return M
