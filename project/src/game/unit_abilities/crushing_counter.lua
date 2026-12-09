-- Submodule: src.game.unit_abilities.crushing_counter

local M = {}
local s1 = {
	0.16,
	0.18,
	0.2,
	0.15,
	0.12,
	0.13,
	0.16
}

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying
end

local function fn1(unit)
	return isUnitAlive(unit) and (unit.stunT or 0) <= 0 and not unit._venomMawSwallowed and not unit._cosmicPressure and not unit._caveBasiliskPetrified and not unit._oathHelmStone and not unit._wastelandPiperCharm and not unit._succubusCharm
end

local function fn2(unit)
	return fn1(unit) and unit.skill and unit.skill.kind == "CrushingCounter" and unit.skill.state == "active" and unit.skill.counterCast and unit.anim and unit.anim.name == "attack2"
end

local function fn3(unit)
	local skill = unit.skill

	skill.counterCast, skill.state, skill.active, skill.cdT = nil, nil, false, require("src.game.combat").chain_casting.reset(skill)
	unit._casting, unit._suppressAttack = false, false
	unit._forceAnim, unit._forceAnimT = nil, 0
end

function M.frameDuration(unit, a1)
	if not fn2(unit) then
		return a1
	end

	if unit.anim.frame == 3 then
		return unit.skill.counterCast.guardDuration or s1[3]
	end

	return s1[unit.anim.frame or 1] or a1
end

function M.presentation(unit)
	if not fn2(unit) then
		return nil
	end

	local counterCast = unit.skill.counterCast
	local frame = unit.anim.frame or 1
	local v1 = unit.anim.t or 0

	for i = 1, math.min(7, frame - 1) do
		v1 = v1 + (i == 3 and (counterCast.guardDuration or s1[3]) or s1[i])
	end

	return counterCast, v1
end

function M.releaseGuardOnHit(unit, a1)
	if (tonumber(a1) or 0) <= 0 or not fn2(unit) or unit.anim.frame ~= 3 then
		return
	end

	local counterCast = unit.skill.counterCast

	counterCast.guardEntered, counterCast.guardDuration = true, unit.anim.t or 0
	unit.anim.frame, unit.anim.t = 4, 0
end

function M.tryBlock(unit, a1, opts)
	if not opts or opts.basicAttack ~= true or opts.skillDamage or opts.battleSkillDamage or opts.skillBig or opts.forceSkillBig or opts.dot or opts.isDot or opts.periodic or opts.reflected or (tonumber(a1) or 0) <= 0 or not fn2(unit) then
		return false
	end

	local counterCast = unit.skill.counterCast
	local frame = unit.anim.frame or 1

	if counterCast.blocked or counterCast.fired or frame ~= 3 then
		return false
	end

	counterCast.blocked = true

	M.releaseGuardOnHit(unit, a1)

	unit.blockT = math.max(unit.blockT or 0, 0.4)
	unit.hitFlash = {
		t = 0,
		dur = 0.12,
		color = {
			0.85,
			0.9,
			1
		}
	}

	return true
end

function M.updateCast(bf, unit, dt, fn, distFn)
	local skill = unit.skill

	if skill.state == "active" then
		if not fn2(unit) then
			fn3(unit)

			return
		end

		unit._casting, unit._suppressAttack = true, true
		unit._forceAnim, unit._forceAnimT = "attack2", math.max(0.2, dt + 0.1)
		unit.facing, unit._attackFacing = skill.counterCast.facing, skill.counterCast.facing

		return
	end

	skill.counterCast = nil
	skill.cdT = (skill.cdT or 0) + dt

	if skill.cdT < (skill.cd or 6) then
		return
	end

	skill.ready = true

	if not fn1(unit) or not unit.anim then
		return
	end

	local v1 = (tonumber(unit.distance) or 50) + 1
	local v2
	local v3 = v1 * v1

	for i, unit2 in ipairs(bf.enemies or {}) do
		if isUnitAlive(unit2) and fn(unit2, unit, bf) then
			local v4 = (unit2.x or 0) - (unit.x or 0)
			local v5 = (unit2.y or 0) - (unit.y or 0)
			local skillReachSquared = require("src.game.combat").skill_reach.squared(unit, unit2, distFn and distFn(unit, unit2) or v4 * v4 + v5 * v5)

			if skillReachSquared <= v3 then
				v2, v3 = unit2, skillReachSquared
			end
		end
	end

	if not v2 then
		return
	end

	local v6 = (v2.x or 0) >= (unit.x or 0) and 1 or -1

	require("src.game.combat").chain_casting.begin(unit)

	skill.state, skill.active, skill.ready, skill.cdT = "active", true, false, require("src.game.combat").chain_casting.reset(skill)
	skill.counterCast = {
		blocked = false,
		fired = false,
		facing = v6
	}
	unit._pendingSpearHit, unit.pendingTarget, unit.shotPending = nil, nil, false
	unit._casting, unit._suppressAttack = true, true
	unit._forceAnim, unit._forceAnimT = "attack2", math.max(0.2, dt + 0.1)
	unit.facing, unit._attackFacing = v6, v6
	unit.anim.name, unit.anim.frame, unit.anim.t, unit.anim.reverse = "attack2", 1, 0
	unit.anim._desynced = true
end

function M.impactGroundPoint(bf, unit, a1)
	if not a1 or not a1.imageData or not a1.animations or not a1.animations.attack2 then
		return nil
	end

	local crushingGroundMarker = a1._crushingGroundMarker
	local frameW = a1.frameW or 32
	local frameH = a1.frameH or 32

	if crushingGroundMarker == nil then
		local v1 = a1.animations.attack2.y or 128
		local v2 = 0
		local v3 = 0
		local v4 = 0

		for i = 0, frameH - 1 do
			for j = 0, frameW - 1 do
				local pxR, pxG, pxB, pxA = a1.imageData:getPixel(5 * frameW + j, v1 + i)

				if pxA > 0 and math.floor(pxR * 255 + 0.5) == 242 and math.floor(pxG * 255 + 0.5) == 247 and math.floor(pxB * 255 + 0.5) == 247 then
					v2, v3, v4 = v2 + j + 0.5, v3 + i + 0.5, v4 + 1
				end
			end
		end

		crushingGroundMarker = v4 > 0 and {
			x = v2 / v4,
			y = v3 / v4
		} or false
		a1._crushingGroundMarker = crushingGroundMarker
	end

	if not crushingGroundMarker then
		return nil
	end

	local allySize32 = bf.ui and bf.ui.battle and bf.ui.battle.allySize32 or 32
	local v5 = allySize32 / frameH
	local attackFacing = unit._attackFacing or unit.facing or 1
	local v6 = math.floor((unit.x or 0) - frameW * v5 * 0.5) + (attackFacing < 0 and frameW - crushingGroundMarker.x or crushingGroundMarker.x) * v5 + require("src.ui.widgets").sprite_anchor.turnShift(unit, a1, v5)
	local v7 = math.floor((unit.y or 0) - allySize32 * 0.5) + crushingGroundMarker.y * v5
	local v8

	if bf.entityGroundPoint then
		local v9
		local v10

		v10, v8 = bf:entityGroundPoint(unit, allySize32)
	end

	v8 = v8 or unit.colY and unit.colH and unit.colY + unit.colH or (unit.y or 0) + allySize32 * 0.5

	return v6, math.max(v7, v8)
end

function M.onAnimation(bf, unit, a1, a2, fn, fn4, distFn)
	if not fn2(unit) then
		return
	end

	local skill = unit.skill
	local counterCast = unit.skill.counterCast

	if unit.anim.frame >= 3 and not counterCast.guardEntered then
		unit.anim.frame, unit.anim.t, counterCast.guardEntered = 3, 0, true
		counterCast.guardDuration = s1[3]

		local v1 = (tonumber(unit.distance) or 50) + 1

		for i, unit2 in ipairs(bf.enemies or {}) do
			if isUnitAlive(unit2) and fn(unit2, unit, bf) then
				local v2 = (unit2.x or 0) - (unit.x or 0)
				local v3 = (unit2.y or 0) - (unit.y or 0)
				local skillReachSquared = require("src.game.combat").skill_reach.squared(unit, unit2, distFn and distFn(unit, unit2) or v2 * v2 + v3 * v3)

				if v2 * counterCast.facing >= 0 and skillReachSquared <= v1 * v1 then
					counterCast.guardDuration = 1

					break
				end
			end
		end

		return
	end

	if unit.anim.frame >= 6 and not counterCast.fired then
		unit.anim.frame, unit.anim.t, counterCast.fired = 6, 0, true
		counterCast.x, counterCast.y = unit.x or 0, unit.y or 0

		local list = {}
		local seen = {}

		for j, unit3 in ipairs(bf.enemies or {}) do
			if isUnitAlive(unit3) and not seen[unit3] and fn(unit3, unit, bf) then
				seen[unit3] = true

				local v4 = ((unit3.x or 0) - counterCast.x) * counterCast.facing
				local v5 = (unit3.y or 0) - counterCast.y

				if v4 >= 0 and v4 <= 90 and math.abs(v5) <= 22.5 then
					list[#list + 1] = {
						unit = unit3,
						d2 = v4 * v4 + v5 * v5,
						index = j
					}
				end
			end
		end

		table.sort(list, function(a, b)
			if a.d2 == b.d2 then
				return a.index < b.index
			end

			return a.d2 < b.d2
		end)

		counterCast.hitTargets, counterCast.groundSpots = {}, {}
		counterCast.groundReleased, counterCast.groundFrame = true, 6

		local px, py = M.impactGroundPoint(bf, unit, a1)

		if px then
			counterCast.groundSpots[1] = {
				x = px,
				y = py
			}
		end

		for k = 1, math.min(require("src.game.combat").branching_bloom.limit(bf, unit, skill.maxTargets or 2), #list) do
			local unit4 = list[k].unit

			counterCast.hitTargets[k] = {
				dx = ((unit4.x or 0) - counterCast.x) * counterCast.facing,
				dy = (unit4.y or 0) - counterCast.y,
				unit = unit4
			}

			if not require("src.game.combat").branching_bloom.extra(bf, unit, k, skill.maxTargets or 2, unit4, a2 * (skill.dmgMul or 1.5), fn4) then
				fn4(unit4, a2 * (skill.dmgMul or 1.5), unit, nil, {
					battleSkillDamage = true
				})
			end
		end
	end

	if (a1 and a1.animations and a1.animations.attack2 and a1.animations.attack2.frames or 7) < unit.anim.frame then
		fn3(unit)
	end
end

function M.wave(unit)
	if not fn2(unit) then
		return nil
	end

	local counterCast = unit.skill.counterCast

	if not counterCast.fired then
		return nil
	end

	local v1 = unit.anim.t or 0

	for i = 6, math.min(7, (unit.anim.frame or 6) - 1) do
		v1 = v1 + s1[i]
	end

	return counterCast, math.min(1, v1 / 0.35)
end

function M.groundWave(unit)
	if not fn2(unit) then
		return nil
	end

	local counterCast = unit.skill.counterCast

	if not counterCast.groundReleased then
		return nil
	end

	local v1 = unit.anim.t or 0

	for i = 6, math.min(7, (unit.anim.frame or 6) - 1) do
		v1 = v1 + s1[i]
	end

	return counterCast, math.min(1, v1 / (s1[6] + s1[7]))
end

return M
