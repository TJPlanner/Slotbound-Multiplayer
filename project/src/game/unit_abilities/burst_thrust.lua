-- Submodule: src.game.unit_abilities.burst_thrust

local duelist_skill_targeting = require("src.game.unit_abilities.duelist_skill_targeting")

local M = {}
local s1 = {
	0.16,
	0.18,
	0.32,
	0.12,
	0.14,
	0.14,
	0.16
}

function M.frameDuration(unit, a1)
	if unit and unit.skill and unit.skill.kind == "BurstThrust" and unit.skill.state == "active" and unit.anim and unit.anim.name == "attack2" then
		return s1[unit.anim.frame or 1] or a1
	end

	return a1
end

function M.presentationTime(unit)
	local frame = unit.anim.frame or 1
	local v1 = math.max(0, math.min(unit.anim.t or 0, s1[frame] or 0.12))

	for i = 1, math.min(frame - 1, #s1) do
		v1 = v1 + s1[i]
	end

	return v1
end

function M.windupOffset(unit, a1)
	if not unit or not unit.alive or unit.dying or not unit.skill or unit.skill.kind ~= "BurstThrust" or unit.skill.state ~= "active" or not unit.skill.burstCast or unit.skill.burstCast.fired or not unit.anim or unit.anim.name ~= "attack2" or unit.anim.frame ~= 3 then
		return 0
	end

	local v1 = math.max(0, math.min(1, (unit.anim.t or 0) / s1[3]))

	return math.sin(v1 * math.pi * 8) * math.sin(v1 * math.pi) * 1.25 * (a1 or 1)
end

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying
end

local function fn1(bf, unit, fn, distFn, a1)
	local list = {}
	local v1 = unit.skill.kind == "CollisionDrive" and (tonumber(unit.skill.range) or 35) or (tonumber(unit.distance) or 50) + 1
	local attackFacing = unit._attackFacing or unit.facing or 1

	for i, unit2 in ipairs(bf.enemies or {}) do
		if isUnitAlive(unit2) and fn(unit2, unit, bf) then
			local v2 = (unit2.x or 0) - (unit.x or 0)
			local v3 = (unit2.y or 0) - (unit.y or 0)
			local skillReachSquared = require("src.game.combat").skill_reach.squared(unit, unit2, distFn and distFn(unit, unit2) or v2 * v2 + v3 * v3)

			if (skillReachSquared <= v1 * v1 or unit.skill.kind == "CollisionDrive" and duelist_skill_targeting.inContact(unit, unit2)) and (not a1 or v2 * attackFacing >= 0) then
				list[#list + 1] = {
					unit = unit2,
					distance = skillReachSquared,
					index = i
				}
			end
		end
	end

	table.sort(list, function(a, b)
		if a.distance == b.distance then
			return a.index < b.index
		end

		return a.distance < b.distance
	end)

	return list
end

local function fn2(unit)
	local skill = unit.skill

	skill.state, skill.active, skill.burstCast, skill.cdT = nil, false, nil, require("src.game.combat").chain_casting.reset(skill)
	unit._casting, unit._suppressAttack = false, false
	unit._forceAnim, unit._forceAnimT = nil, 0
end

function M.updateCast(bf, unit, dt, fn, distFn)
	local skill = unit.skill

	if skill.state == "active" then
		if not isUnitAlive(unit) or not unit.anim or unit.anim.name ~= "attack2" or not skill.burstCast then
			fn2(unit)

			return
		end

		unit._casting, unit._suppressAttack = true, true
		unit._forceAnim, unit._forceAnimT = "attack2", math.max(0.2, dt + 0.1)

		return
	end

	skill.cdT = (skill.cdT or 0) + dt

	if skill.cdT < (skill.cd or 5) then
		return
	end

	skill.ready = true

	local v1 = fn1(bf, unit, fn, distFn, false)

	if not isUnitAlive(unit) or not unit.anim or not v1[1] then
		return
	end

	local unit2 = v1[1].unit

	require("src.game.combat").chain_casting.begin(unit)

	skill.state, skill.active, skill.ready, skill.cdT = "active", true, false, require("src.game.combat").chain_casting.reset(skill)
	skill.burstCast = {
		fired = false,
		target = unit2
	}
	unit._pendingSpearHit = nil
	unit.shotPending, unit.pendingTarget = false
	unit._casting, unit._suppressAttack = true, true
	unit._forceAnim, unit._forceAnimT = "attack2", math.max(0.2, dt + 0.1)
	unit.anim.name, unit.anim.frame, unit.anim.t, unit.anim.reverse = "attack2", 1, 0
	unit.anim._desynced = true
	unit.facing = (unit2.x or 0) >= (unit.x or 0) and 1 or -1
	unit._attackFacing = unit.facing
end

function M.lift(unit, a1)
	if not isUnitAlive(unit) or unit.isBoss or unit.isFinalBoss or unit.finalBoss then
		return false
	end

	unit._burstThrustAir = {
		height = 12,
		t = a1,
		dur = a1
	}
	unit.stunT = math.max(unit.stunT or 0, a1)
	unit._casting, unit._suppressAttack = false, true
	unit._forceAnim, unit._forceAnimT = nil, 0
	unit._meleeLoop, unit.shotPending, unit.pendingTarget = false, false
	unit._pendingOrcHit, unit._pendingHowlHit, unit._pendingGoblinHit = nil
	unit._summonPending, unit._summonFired = false, false
	unit._howlPending, unit._howlApplied, unit._berserkPending, unit._berserkApplied = false, false, false, false
	unit._kb = nil

	if unit.anim then
		unit.anim.name, unit.anim.frame, unit.anim.t, unit.anim.reverse = "idle", 1, 0
		unit._stunIdleApplied = true
	end

	return true
end

function M.updateAir(unit, a1)
	local burstThrustAir = unit._burstThrustAir

	if not burstThrustAir then
		return
	end

	burstThrustAir.t = math.max(0, burstThrustAir.t - math.max(0, a1))

	if not isUnitAlive(unit) or burstThrustAir.t <= 0 then
		unit._burstThrustAir = nil
	end
end

function M.airLift(unit, a1)
	local burstThrustAir = unit and unit._burstThrustAir

	if not burstThrustAir or not isUnitAlive(unit) then
		return 0
	end

	local dur = math.max(0, math.min(1, 1 - burstThrustAir.t / burstThrustAir.dur))

	return 4 * dur * (1 - dur) * burstThrustAir.height * (a1 or 1)
end

function M.onAnimation(bf, unit, a1, a2, fn, distFn, fn3)
	if unit.skill and unit.skill.kind == "CollisionDrive" then
		return require("src.game.unit_abilities").collision_drive.onAnimation(bf, unit, a1, a2, fn, distFn, fn3)
	end

	local skill = unit.skill
	local burstCast = skill and skill.burstCast

	if not isUnitAlive(unit) or not burstCast or not unit.anim or unit.anim.name ~= "attack2" then
		return
	end

	if unit.anim.frame >= 4 and not burstCast.fired then
		unit.anim.frame, unit.anim.t = 4, 0
		burstCast.fired = true

		local v1 = fn1(bf, unit, fn, distFn, true)

		for i = 1, math.min(require("src.game.combat").branching_bloom.limit(bf, unit, 2), #v1) do
			local unit2 = v1[i].unit

			if not require("src.game.combat").branching_bloom.extra(bf, unit, i, 2, unit2, a2 * (skill.dmgMul or 1.2), fn3) then
				fn3(unit2, a2 * (skill.dmgMul or 1.2), unit, nil, {
					battleSkillDamage = true
				})
				M.lift(unit2, skill.dur or 0.5)
			end
		end
	end

	if unit.anim.frame > (a1 and a1.animations and a1.animations.attack2 and a1.animations.attack2.frames or 7) then
		fn2(unit)
	end
end

M.finishCast = fn2

return M
