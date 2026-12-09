-- Submodule: src.game.unit_abilities.abyssal_ray

local spellblade_vortex = require("src.game.unit_abilities.spellblade_vortex")
local arrow_rain = require("src.game.unit_abilities.arrow_rain")
local chain_spear = require("src.game.unit_abilities.chain_spear")

local M = {
	SWAY_PERIOD = 0.6,
	WINDUP = 0.4,
	SWAY_EASE = 0.25,
	SWAY = {
		0.7,
		1.2
	}
}
local s1 = spellblade_vortex

M.canAct = chain_spear.canAct
M.targetable = s1.targetable

function M.runtime(unit)
	return require("src.game.awakening").runtime(unit)
end

function M.nearest(a1, unit, a2, a3)
	local candidate = arrow_rain.candidates(a1, unit, a2, a3)[1]

	return candidate and candidate.target
end

function M.pick(bf, unit, a1, distFn, a2)
	local v1
	local v2
	local v3

	for i, enemy in ipairs(bf.enemies or {}) do
		if M.targetable(bf, unit, enemy, a1) then
			local v4 = a2 and a2[enemy] or 0
			local v5 = distFn and distFn(unit, enemy) or ((enemy.x or 0) - (unit.x or 0))^2 + ((enemy.y or 0) - (unit.y or 0))^2

			if not v1 or v4 < v2 or v4 == v2 and v5 < v3 then
				v1, v2, v3 = enemy, v4, v5
			end
		end
	end

	return v1
end

function M.retarget(bf, unit, a1, distFn)
	return M.pick(bf, unit, a1, distFn)
end

function M.targets(bf, unit, a1, distFn, a2, a3)
	local v1 = {}
	local v2 = {}

	for i = 1, a2 do
		local v3 = i == 1 and a3 and M.targetable(bf, unit, a3, a1) and a3 or M.pick(bf, unit, a1, distFn, v1)

		v2[i] = v3

		if v3 then
			v1[v3] = (v1[v3] or 0) + 1
		end
	end

	return v2
end

function M.face(unit, target)
	local v1 = (target.x or 0) >= (unit.x or 0) and 1 or -1

	unit.facing, unit._attackFacing = v1, v1

	local rayCast = unit.skill and unit.skill.rayCast

	if rayCast then
		rayCast.facing = v1
	end
end

function M.holding(unit, a1)
	local skill = unit and unit.skill
	local v1 = skill and skill.state == "active" and skill.rayCast

	return v1 and v1.ray == a1 and (v1.phase == "windup" or v1.phase == "beam") and M.canAct(unit) or false
end

function M.finish(unit)
	local skill = unit.skill
	local rayCast = skill.rayCast

	if rayCast and rayCast.ray then
		require("src.game.projectiles").abyssal_ray.stop(rayCast.ray)
	end

	skill.state, skill.active, skill.rayCast, skill.targetRef, skill.cdT = nil, false, nil, nil, require("src.game.combat").chain_casting.reset(skill)
	unit._casting, unit._suppressAttack = false, false
	unit._forceAnim, unit._forceAnimT = nil, 0
end

function M.updateCast(a1, unit, dt, a2, a3)
	local skill = unit.skill

	if not M.canAct(unit) then
		if skill.state == "active" then
			M.finish(unit)
		end

		return
	end

	local activeAnim = skill.activeAnim or "attack2"

	if skill.state == "active" then
		local rayCast = skill.rayCast

		if not rayCast or not unit.anim or unit.anim.name ~= activeAnim then
			M.finish(unit)

			return
		end

		unit._casting, unit._suppressAttack = true, true
		unit.facing = rayCast.facing

		if rayCast.phase == "beam" then
			local releaseFrame = skill.releaseFrame or 4

			unit.anim.frame, unit.anim.t = releaseFrame, 0
			rayCast.beamT = rayCast.beamT + dt

			if not rayCast.ray or rayCast.ray.state ~= "beam" then
				rayCast.phase = "recover"
			end
		end

		unit._forceAnim, unit._forceAnimT = activeAnim, math.max(0.2, dt + 0.1)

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

	local target = M.nearest(a1, unit, a2, a3)

	if not target then
		return
	end

	require("src.game.combat").chain_casting.begin(unit)

	skill.state, skill.active, skill.ready, skill.cdT = "active", true, false, require("src.game.combat").chain_casting.reset(skill)

	local runtime = M.runtime(unit)

	skill.rayCast = {
		phase = "windup",
		beamT = 0,
		target = target,
		beam = tonumber(runtime.beam) or 3
	}
	skill.targetRef = target
	unit._pendingWarriorHit, unit.shotPending, unit.pendingTarget = nil, false
	unit._casting, unit._suppressAttack = true, true
	unit._forceAnim, unit._forceAnimT = activeAnim, math.max(0.2, dt + 0.1)
	unit.anim.name, unit.anim.frame, unit.anim.t, unit.anim.reverse = activeAnim, 1, 0
	unit.anim._desynced = true

	M.face(unit, target)

	skill.rayCast.ray = require("src.game.projectiles").abyssal_ray.spawn(a1, unit, target, a3)
end

function M.onAnimation(bf, unit, a1, a2, a3, distFn)
	local skill = unit.skill
	local rayCast = skill and skill.rayCast

	if not rayCast then
		return
	end

	if not M.canAct(unit) or not unit.anim or unit.anim.name ~= (skill.activeAnim or "attack2") then
		M.finish(unit)

		return
	end

	local releaseFrame = skill.releaseFrame or 4

	if rayCast.phase == "windup" and releaseFrame <= (unit.anim.frame or 1) then
		unit.anim.frame, unit.anim.t = releaseFrame, 0

		local targets = M.targets(bf, unit, a3, distFn, rayCast.ray and rayCast.ray.beams or 1, rayCast.target)

		if targets[1] then
			M.face(unit, targets[1])
		end

		rayCast.phase, rayCast.beamT = "beam", 0

		if not rayCast.ray or not require("src.game.projectiles").abyssal_ray.release(bf, rayCast.ray, targets, a2) then
			M.finish(unit)
		end

		return
	end

	if rayCast.phase == "beam" then
		unit.anim.frame, unit.anim.t = releaseFrame, 0

		return
	end

	local activeAnim = a1 and a1.animations and a1.animations[skill.activeAnim or "attack2"]

	if unit.anim.frame > (activeAnim and activeAnim.frames or 10) then
		M.finish(unit)
	end
end

function M.frameDuration(unit, a1, a2)
	local skill = unit.skill
	local v1 = skill and skill.state == "active" and skill.rayCast

	if not v1 or not unit.anim or unit.anim.name ~= (skill.activeAnim or "attack2") then
		return a1, a2
	end

	local releaseFrame = skill.releaseFrame or 4

	if v1.phase ~= "recover" and releaseFrame <= (unit.anim.frame or 1) then
		return math.huge, 1
	end

	if v1.phase == "windup" then
		return (tonumber(M.runtime(unit).windup) or M.WINDUP) / math.max(1, releaseFrame - 1), 1
	end

	return skill.animationSpeed or 0.08, 1
end

function M.sway(unit, a1, a2)
	local skill = unit and unit.skill
	local v1 = skill and skill.kind == "AbyssalRay" and skill.state == "active" and skill.rayCast

	if not v1 or v1.phase ~= "beam" or not unit.anim or unit.anim.frame ~= (skill.releaseFrame or 4) then
		return 0
	end

	local beamT = v1.beamT or 0
	local beam = v1.beam or 3

	a2 = a2 or M.runtime(unit)

	local swayPeriod = a2.swayPeriod or M.SWAY_PERIOD
	local sway = a2.sway or M.SWAY
	local SWAY_EASE = math.max(0, math.min(1, beamT / M.SWAY_EASE, (beam - beamT) / M.SWAY_EASE))
	local v2 = sway[1] + (sway[2] - sway[1]) * math.max(0, math.min(1, beamT / beam))

	return math.floor(math.sin(2 * math.pi * beamT / swayPeriod) * v2 * SWAY_EASE * math.abs(a1 or 2) + 0.5)
end

function M.strike(a1, opts, a2, a3, a4, fn)
	if not s1.targetable(a1, opts.owner, a2, a4) then
		return false
	end

	fn(a2, (opts.atk or 0) * a3, opts.owner, nil, {
		abyssalRay = true,
		battleSkillDamage = true,
		basicAttack = false,
		chainCast = opts.chainCast or false,
		awakeningCast = opts.awakeningCast
	})

	return true
end

function M.endBattle(bf)
	for i, unit in ipairs(bf and bf.allies or {}) do
		if unit.skill and unit.skill.kind == "AbyssalRay" and unit.skill.rayCast then
			M.finish(unit)
		end
	end

	for j, item in ipairs(bf and bf.vfx or {}) do
		if item.kind == "abyssal_ray" then
			item.finished = true
		end
	end
end

return M
