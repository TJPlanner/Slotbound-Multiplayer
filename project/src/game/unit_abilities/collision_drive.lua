-- Submodule: src.game.unit_abilities.collision_drive

local duelist_skill_targeting = require("src.game.unit_abilities.duelist_skill_targeting")
local burst_thrust = require("src.game.unit_abilities.burst_thrust")

local M = {}

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying
end

local function fn1(target)
	return target.isBoss or target.isFinalBoss or target.finalBoss
end

local function fn2(unit)
	unit._casting, unit._suppressAttack = false, true
	unit._forceAnim, unit._forceAnimT = nil, 0
	unit.shotPending, unit.pendingTarget, unit._meleeLoop = false, nil, false
	unit._pendingOrcHit, unit._pendingHowlHit, unit._pendingGoblinHit = nil
	unit._summonPending, unit._summonFired, unit._howlPending, unit._howlApplied = false, false, false, false
	unit._berserkPending, unit._berserkApplied = false, false

	if unit.anim then
		unit.anim.name, unit.anim.frame, unit.anim.t, unit.anim.reverse = "idle", 1, 0
	end
end

M.interrupt = fn2

local function fn3(unit)
	local collisionDrive = unit._collisionDrive
	local contactTarget = collisionDrive and collisionDrive.contactTarget

	if contactTarget and contactTarget._collisionDrivePassenger and contactTarget._collisionDrivePassenger.drive == collisionDrive then
		contactTarget._collisionDrivePassenger = nil

		if (contactTarget.stunT or 0) <= 0 and not contactTarget._casting then
			contactTarget._suppressAttack = false
		end
	end

	unit._collisionDrive = nil

	if (unit.stunT or 0) <= 0 and not unit._casting then
		unit._suppressAttack = false
	end
end

function M.impact(unit, target, atk, fn, a1)
	fn(target, atk * (unit.skill.dmgMul or 1.3), unit, nil, {
		battleSkillDamage = true
	})

	if not isUnitAlive(target) or fn1(target) then
		return
	end

	local v1 = (target.x or 0) - (unit.x or 0)
	local v2 = ((target.y or 0) - (unit.y or 0)) * 0.5
	local dist = math.sqrt(v1 * v1 + v2 * v2)

	if not (dist < 0.001) then
		v1, v2 = v1 / dist, v2 / dist
	else
		v1, v2 = unit._attackFacing or unit.facing or 1, 0
	end

	if a1 and target._collisionDrive and target._collisionDrive.owner == unit then
		target._collisionDrive.atk = atk

		return
	end

	target._collisionDrive = {
		t = 0,
		distance = 12,
		owner = unit,
		chainCast = require("src.game.combat").chain_casting.capture(unit),
		atk = atk,
		dur = unit.skill.dur or 0.5,
		nx = v1,
		ny = v2,
		stunDur = unit.skill.stunDur or 0.5
	}

	if a1 then
		target._collisionDrive.phase = "windup"
	end

	target._kb = nil

	fn2(target)
end

local function fn4(enemy)
	return enemy._bodyColX or enemy.colX or (enemy.x or 0) - 8, enemy._bodyColY or enemy.colY or (enemy.y or 0) - 8, enemy._bodyColW or enemy.colW or 16, enemy._bodyColH or enemy.colH or 16
end

local function fn5(a1, a2, a3, a4, a5, a6, enemy)
	local v1, v2, v3, v4 = fn4(enemy)
	local v5 = 0
	local v6 = 1

	for i, item in ipairs({
		{
			a1,
			a5,
			v1 - a3,
			v1 + v3
		},
		{
			a2,
			a6,
			v2 - a4,
			v2 + v4
		}
	}) do
		local v7 = item[1]
		local v8 = item[2]
		local v9 = item[3]
		local v10 = item[4]

		if math.abs(v8) < 1e-06 then
			if v7 < v9 or v10 < v7 then
				return
			end
		else
			local v11 = (v9 - v7) / v8
			local v12 = (v10 - v7) / v8

			if v12 < v11 then
				v11, v12 = v12, v11
			end

			v5, v6 = math.max(v5, v11), math.min(v6, v12)

			if v6 < v5 then
				return
			end
		end
	end

	return v5
end

local s1 = {
	0.22,
	0.24,
	0.26,
	0.28,
	0.18,
	0.2
}

function M.frameDuration(unit, a1)
	return s1[unit.anim and unit.anim.frame or 1] or a1
end

local function fn6(unit, a1, a2)
	unit.x, unit.y = (unit.x or 0) + a1, (unit.y or 0) + a2

	for i, item in ipairs({
		"colX",
		"_bodyColX"
	}) do
		if unit[item] then
			unit[item] = unit[item] + a1
		end
	end

	for j, item2 in ipairs({
		"colY",
		"_bodyColY"
	}) do
		if unit[item2] then
			unit[item2] = unit[item2] + a2
		end
	end
end

local function fn7(unit, burstCast)
	local target = burstCast and burstCast.target

	if target and target._collisionDrive and target._collisionDrive.cast == burstCast and target._collisionDrive.phase == "windup" then
		fn3(target)
	end
end

local function fn8(bf, unit, burstCast, distFn)
	local target = burstCast.target
	local v1 = (target.x or 0) - (unit.x or 0)
	local v2 = (target.y or 0) - (unit.y or 0)

	if burstCast.rangeGroundDy == nil then
		local v3 = distFn and distFn(unit, target) or v1 * v1 + v2 * v2

		burstCast.rangeYScale = distFn and math.max(0.1, math.min(1, tonumber(bf.ui and bf.ui.battle and bf.ui.battle.rangeEllipseYScale) or 0.5)) or 1
		burstCast.rangeStartY = v2
		burstCast.rangeGroundDy = math.sqrt(math.max(0, v3 - v1 * v1)) * (v2 < 0 and -1 or 1)
	end

	local v4 = burstCast.rangeGroundDy + (v2 - burstCast.rangeStartY) / burstCast.rangeYScale

	if duelist_skill_targeting.inContact(unit, target) then
		return 0
	end

	local skillReachDx = require("src.game.combat").skill_reach.dx(unit, target)

	return skillReachDx * skillReachDx + v4 * v4
end

function M.advance(bf, unit, burstCast, fn, distFn)
	if burstCast.released or not isUnitAlive(burstCast.target) or not fn(burstCast.target, unit, bf) then
		return
	end

	local range = tonumber(unit.skill.range) or 35

	if fn8(bf, unit, burstCast, distFn) > range * range then
		fn7(unit, burstCast)

		return
	end

	local frame = unit.anim.frame or 1
	local total = 0

	for i = 1, math.min(4, frame - 1) do
		total = total + s1[i]
	end

	if frame <= 4 then
		total = total + math.min(unit.anim.t or 0, s1[frame])
	end

	local v1 = math.min(1, total)
	local v2 = math.max(0, v1 - (burstCast.walkProgress or 0)) * 16

	burstCast.walkProgress = v1

	if v2 <= 0 then
		return
	end

	local target = burstCast.target
	local v3 = burstCast.nx * v2
	local v4 = burstCast.ny * v2

	if fn1(target) then
		local v5 = math.sqrt(((target.x or 0) - (unit.x or 0))^2 + ((target.y or 0) - (unit.y or 0))^2)
		local v6 = math.min(v2, math.max(0, v5 - 18))

		fn6(unit, burstCast.nx * v6, burstCast.ny * v6)

		return
	end

	local collisionDrive = target._collisionDrive

	if not collisionDrive or collisionDrive.cast ~= burstCast then
		return
	end

	local v7, v8, v9, v10 = fn4(target)
	local v11 = 1
	local unit3

	for j, unit2 in ipairs(bf.enemies or {}) do
		if unit2 ~= target and isUnitAlive(unit2) and fn(unit2, unit, bf) then
			local v12, v13, v14, v15 = fn4(unit2)

			if (v12 + v14 * 0.5 - (v7 + v9 * 0.5)) * burstCast.nx + (v13 + v15 * 0.5 - (v8 + v10 * 0.5)) * burstCast.ny >= 0 then
				local v16 = fn5(v7, v8, v9, v10, v3, v4, unit2)

				if v16 and (v16 < v11 or v16 == v11 and unit2 == collisionDrive.contactTarget) then
					v11, unit3 = v16, unit2
				end
			end
		end
	end

	if unit3 and not fn1(unit3) then
		local contactTarget = collisionDrive.contactTarget

		if contactTarget and contactTarget ~= unit3 and contactTarget._collisionDrivePassenger and contactTarget._collisionDrivePassenger.drive == collisionDrive then
			contactTarget._collisionDrivePassenger = nil

			if (contactTarget.stunT or 0) <= 0 and not contactTarget._casting then
				contactTarget._suppressAttack = false
			end
		end

		collisionDrive.contactTarget = unit3
		unit3._collisionDrivePassenger = {
			driver = target,
			drive = collisionDrive
		}

		fn2(unit3)
		fn6(unit3, v3 * (1 - v11), v4 * (1 - v11))
		fn6(target, v3, v4)
		fn6(unit, v3, v4)
	else
		fn6(target, v3 * v11, v4 * v11)
		fn6(unit, v3 * v11, v4 * v11)
	end
end

function M.updateCast(bf, unit, a1, fn, distFn)
	local collisionWindup = unit._collisionWindup

	burst_thrust.updateCast(bf, unit, a1, fn, distFn)

	local burstCast = unit.skill.burstCast

	if collisionWindup and collisionWindup ~= burstCast then
		fn7(unit, collisionWindup)
	end

	unit._collisionWindup = burstCast

	if not burstCast then
		return
	end

	if not burstCast.initialized then
		burstCast.initialized = true

		fn8(bf, unit, burstCast, distFn)

		local target = burstCast.target
		local v1 = (target.x or 0) - (unit.x or 0)
		local v2 = ((target.y or 0) - (unit.y or 0)) * 0.5
		local dist = math.sqrt(v1 * v1 + v2 * v2)

		if dist < 0.001 then
			v1, v2 = unit._attackFacing or 1, 0
		else
			v1, v2 = v1 / dist, v2 / dist
		end

		burstCast.nx, burstCast.ny = v1, v2

		if not fn1(target) then
			target._collisionDrive = {
				t = 0,
				distance = 12,
				phase = "windup",
				owner = unit,
				chainCast = require("src.game.combat").chain_casting.capture(unit),
				cast = burstCast,
				nx = v1,
				ny = v2,
				dur = unit.skill.dur or 0.5,
				stunDur = unit.skill.stunDur or 0.5
			}
			target._kb = nil

			fn2(target)
		end
	end

	if a1 > 0 then
		M.advance(bf, unit, burstCast, fn, distFn)
	end
end

function M.onAnimation(bf, unit, a1, atk, fn, distFn, fn9)
	local burstCast = unit.skill and unit.skill.burstCast

	if not isUnitAlive(unit) or not burstCast or not unit.anim or unit.anim.name ~= "attack2" then
		return
	end

	if unit.anim.frame >= 4 and not burstCast.fired then
		unit.anim.frame, unit.anim.t = 4, 0

		M.advance(bf, unit, burstCast, fn, distFn)

		burstCast.fired = true

		local target = burstCast.target
		local range = tonumber(unit.skill.range) or 35
		local v1 = target and fn8(bf, unit, burstCast, distFn)

		if not isUnitAlive(target) or not fn(target, unit, bf) or not (v1 <= range * range) then
			fn7(unit, burstCast)
		else
			M.impact(unit, target, atk, fn9, true)

			if not isUnitAlive(target) or fn1(target) then
				require("src.game.combat").branching_bloom.nearby(bf, unit, {
					[target] = true
				}, atk * (unit.skill.dmgMul or 1.3), fn, fn9, range)
			end
		end
	elseif unit.anim.frame >= 5 and not burstCast.released then
		unit.anim.frame, unit.anim.t = 5, 0

		M.advance(bf, unit, burstCast, fn, distFn)

		burstCast.released = true

		local target2 = burstCast.target
		local collisionDrive = target2 and target2._collisionDrive

		if collisionDrive and collisionDrive.cast == burstCast and collisionDrive.atk then
			collisionDrive.phase, collisionDrive.checkContact = "release", true

			M.update(bf, target2, 0, fn, fn9)
		else
			fn7(unit, burstCast)
		end
	end

	if unit.anim.frame > (a1 and a1.animations and a1.animations.attack2 and a1.animations.attack2.frames or 6) then
		fn7(unit, burstCast)

		unit._collisionWindup = nil

		burst_thrust.finishCast(unit)
	end
end

function M.updatePassenger(unit)
	local collisionDrivePassenger = unit._collisionDrivePassenger

	if collisionDrivePassenger and (not isUnitAlive(unit) or not isUnitAlive(collisionDrivePassenger.driver) or collisionDrivePassenger.driver._collisionDrive ~= collisionDrivePassenger.drive or collisionDrivePassenger.drive.contactTarget ~= unit) then
		unit._collisionDrivePassenger = nil

		if (unit.stunT or 0) <= 0 and not unit._casting then
			unit._suppressAttack = false
		end
	end
end

function M.update(bf, target, a1, fn, fn9)
	local collisionDrive = target._collisionDrive

	if not collisionDrive then
		return
	end

	if not isUnitAlive(target) or fn1(target) then
		fn3(target)

		return
	end

	if collisionDrive.phase == "windup" then
		if not isUnitAlive(collisionDrive.owner) or not collisionDrive.owner.skill or collisionDrive.owner.skill.burstCast ~= collisionDrive.cast or not collisionDrive.owner.anim or collisionDrive.owner.anim.name ~= "attack2" then
			fn3(target)
		end

		return
	end

	if a1 <= 0 and not collisionDrive.checkContact then
		return
	end

	collisionDrive.checkContact = nil

	local dur = math.min(1, collisionDrive.t / collisionDrive.dur)

	collisionDrive.t = math.min(collisionDrive.dur, collisionDrive.t + a1)

	local v1 = collisionDrive.t / collisionDrive.dur
	local v2 = ((1 - dur)^2 - (1 - v1)^2) * collisionDrive.distance
	local v3 = collisionDrive.nx * v2
	local v4 = collisionDrive.ny * v2
	local v5, v6, v7, v8 = fn4(target)
	local v9
	local huge = math.huge

	for i, unit in ipairs(bf.enemies or {}) do
		if unit ~= target and isUnitAlive(unit) and not fn1(unit) and fn(unit, collisionDrive.owner, bf) then
			local v10, v11, v12, v13 = fn4(unit)

			if (v10 + v12 * 0.5 - (v5 + v7 * 0.5)) * collisionDrive.nx + (v11 + v13 * 0.5 - (v6 + v8 * 0.5)) * collisionDrive.ny >= 0 then
				local v14 = fn5(v5, v6, v7, v8, v3, v4, unit)

				if v14 and (v14 < huge or v14 == huge and unit == collisionDrive.contactTarget) then
					v9, huge = unit, v14
				end
			end
		end
	end

	if v9 then
		v3, v4 = v3 * huge, v4 * huge
	end

	target.x, target.y = (target.x or 0) + v3, (target.y or 0) + v4

	for j, item in ipairs({
		"colX",
		"_bodyColX"
	}) do
		if target[item] then
			target[item] = target[item] + v3
		end
	end

	for k, item2 in ipairs({
		"colY",
		"_bodyColY"
	}) do
		if target[item2] then
			target[item2] = target[item2] + v4
		end
	end

	if v9 then
		fn3(target)
		require("src.game.combat").branching_bloom.nearby(bf, collisionDrive.owner, {
			[target] = true,
			[v9] = true
		}, collisionDrive.atk * 0.6, fn, fn9, collisionDrive.owner.skill.range or 35)

		for i2, unit2 in ipairs({
			target,
			v9
		}) do
			if isUnitAlive(unit2) then
				fn9(unit2, collisionDrive.atk * 0.6, collisionDrive.owner, nil, {
					battleSkillDamage = true
				})

				if isUnitAlive(unit2) then
					unit2.stunT = math.max(unit2.stunT or 0, collisionDrive.stunDur)
					unit2._kb = nil

					fn2(unit2)

					unit2.hitFlash = {
						t = 0,
						dur = 0.16
					}
					unit2.hitShake = {
						t = 0,
						amp = 2,
						dur = 0.18
					}
				end
			end
		end
	elseif collisionDrive.t >= collisionDrive.dur then
		require("src.game.combat").branching_bloom.nearby(bf, collisionDrive.owner, {
			[target] = true
		}, collisionDrive.atk * (collisionDrive.owner.skill.dmgMul or 1.3), fn, fn9, collisionDrive.owner.skill.range or 35)
		fn3(target)
	end
end

return M
