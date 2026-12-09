-- Submodule: src.game.unit_abilities.call_of_the_dead

local M = {
	LINGER = 0.6,
	STAGGER = 0.08,
	ROSTERS = {
		lich = {
			{
				key = "brute",
				dx = 48,
				dy = 0,
				sym = "언데드 거한 (Undead Brute)"
			},
			{
				key = "undead",
				dx = 34,
				dy = -20,
				sym = "망자 (Undead)"
			},
			{
				key = "rotter",
				dx = 34,
				dy = 20,
				sym = "부패자 (Rotter)"
			}
		},
		lich_lord = {
			{
				key = "butcher",
				dx = 50,
				dy = 0,
				sym = "망자 도살자 (Undead Butcher)"
			},
			{
				key = "sword1",
				dx = 36,
				dy = -22,
				sym = "망자 검병 (Undead Swordman)"
			},
			{
				key = "abomination",
				dx = 70,
				dy = 12,
				sym = "언데드 흉물 (Undead Abomination)"
			}
		}
	}
}

M.SLOTS = M.ROSTERS.lich

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and (unit.hp or 0) > 0
end

local function canCastSkill(unit)
	return isUnitAlive(unit) and (unit.stunT or 0) <= 0 and (unit.fearT or 0) <= 0 and not unit._caveBasiliskPetrified and not unit._oathHelmStone and not unit._venomMawSwallowed and not unit._succubusCharm and not unit._wastelandPiperCharm
end

function M.runtime(unit)
	return require("src.game.awakening").runtime(unit)
end

function M.matches(unit)
	return unit ~= nil and unit.skill ~= nil and unit.skill.kind == "CallOfTheDead"
end

function M.waitingForSummons(unit)
	local callOfTheDeadFx = unit and unit._callOfTheDeadFx

	if not M.matches(unit) or not isUnitAlive(unit) or not callOfTheDeadFx then
		return false
	end

	for i, riser in ipairs(callOfTheDeadFx.risers or {}) do
		if not riser.stoodAt and isUnitAlive(riser.unit) then
			return true
		end
	end

	return false
end

function M.roster(unit)
	return M.ROSTERS[M.runtime(unit).roster or "lich"] or M.SLOTS
end

function M.slots(unit)
	unit._deadSlots = unit._deadSlots or {}

	return unit._deadSlots
end

function M.empty(unit)
	local list = {}
	local v1 = M.slots(unit)

	for i, item in ipairs(M.roster(unit)) do
		if not isUnitAlive(v1[item.key]) then
			list[#list + 1] = item
		end
	end

	return list
end

function M.prime(unit)
	local skill = unit and unit.skill

	if not skill then
		return
	end

	skill.cd = tonumber(skill.cd) or 8
	skill.cdT, skill.state, skill.active, skill.deadCall, skill.calledOnce = skill.cd, nil, false
	skill._initDelayApplied = true
	unit._deadSlots = {}
end

function M.finish(unit)
	local skill = unit.skill
	local fx = skill and skill.deadCall and skill.deadCall.fx

	if fx and not fx.endAt then
		fx.endAt = fx.t or 0
	end

	if skill then
		skill.state, skill.active, skill.deadCall, skill.cdT = nil, false, nil, require("src.game.combat").chain_casting.reset(skill)
	end

	unit._casting, unit._suppressAttack = false, false
	unit._forceAnim, unit._forceAnimT = nil, 0
end

local function fn1(unit, a1)
	unit._casting, unit._suppressAttack = true, true
	unit._forceAnim, unit._forceAnimT = "attack2", math.max(0.2, (a1 or 0) + 0.1)
end

function M.begin(bf, unit, a1)
	local skill = unit.skill
	local runtime = M.runtime(unit)

	skill.state, skill.active, skill.ready = "active", true, false
	skill.calledOnce = true

	local v1 = {
		t = 0,
		kind = "call_of_the_dead",
		owner = unit,
		dur = math.huge,
		style = runtime.style,
		risers = {},
		pixel = math.max(1, require("src.game.projectiles").spellblade_vortex.drawSize(bf) / 32),
		asset = bf.getUnitAssetForAlly and bf:getUnitAssetForAlly(unit),
		charge = ((tonumber(runtime.releaseFrame) or 5) - 1) * (tonumber(runtime.animationSpeed) or 0.12)
	}

	v1.gx, v1.gy = unit.x or 0, (unit.y or 0) + 15 * v1.pixel

	if bf.entityGroundPoint then
		v1.gx, v1.gy = bf:entityGroundPoint(unit)
	end

	bf.vfx = bf.vfx or {}
	bf.vfx[#bf.vfx + 1] = v1
	unit._callOfTheDeadFx = v1
	skill.deadCall = {
		released = false,
		fill = a1,
		fx = v1
	}
	unit.shotPending, unit.pendingTarget, unit._volleyFollowup = false
	unit.anim = unit.anim or {}
	unit.anim.name, unit.anim.frame, unit.anim.t, unit.anim.reverse = "attack2", 1, 0
	unit.anim._desynced = true
	unit._attackFacing = unit.facing or 1

	return v1
end

function M.updateCast(bf, unit, a1, a2)
	local skill = unit.skill

	if not canCastSkill(unit) then
		if skill.state then
			M.finish(unit)
		end

		return
	end

	if skill.state == "active" then
		if not unit.anim or unit.anim.name ~= "attack2" then
			M.finish(unit)

			return
		end

		fn1(unit, a1)

		return
	end

	skill.cdT = math.min(skill.cd or 8, (skill.cdT or 0) + (a1 or 0))

	if skill.cdT < (skill.cd or 8) then
		return
	end

	skill.ready = true

	local v1 = M.empty(unit)

	if #v1 == 0 or not unit.anim then
		return
	end

	local runtime = M.runtime(unit)
	local refill = skill.calledOnce and (tonumber(runtime.refill) or 2) or tonumber(runtime.summons) or #M.roster(unit)
	local v2 = {}

	for i = 1, math.min(refill, #v1) do
		v2[i] = v1[i]
	end

	require("src.game.combat").chain_casting.begin(unit)

	skill.cdT = require("src.game.combat").chain_casting.reset(skill)

	M.begin(bf, unit, v2)
	fn1(unit, a1)
end

function M.beginBattle(bf)
	for i, unit in ipairs(bf.allies or {}) do
		if M.matches(unit) then
			M.updateCast(bf, unit, 0)

			if unit.skill.state == "active" then
				unit._posLerp = nil
			end
		end
	end
end

function M.frameDuration(unit, a1, a2)
	local skill = unit.skill

	if not skill or not skill.deadCall or not unit.anim or unit.anim.name ~= "attack2" then
		return a1, a2
	end

	return skill.animationSpeed or tonumber(M.runtime(unit).animationSpeed) or 0.12, 1
end

function M.ratios(unit)
	local subclassBaseStats = require("src.game.promotion_stats").getSubclassBaseStats({
		id = unit.subclass or unit.subclassKey,
		name = unit.subclassName or unit.subclass,
		sym = unit.sym
	})
	local hp = subclassBaseStats and tonumber(subclassBaseStats.hp)
	local atk = subclassBaseStats and tonumber(subclassBaseStats.atk)

	return hp and hp > 0 and math.max(1, (tonumber(unit.maxhp) or hp) / hp) or 1, atk and atk > 0 and math.max(1, (tonumber(unit.dmg) or atk) / atk) or 1
end

function M.place(bf, unit, a1)
	local v1 = (unit._attackFacing or unit.facing or 1) < 0 and -1 or 1
	local v2 = (unit.x or 0) + v1 * a1.dx
	local v3 = (unit.y or 0) + a1.dy
	local groundTopY = tonumber(bf.groundTopY)
	local groundBotY = tonumber(bf.groundBotY)

	if groundTopY and groundBotY and groundTopY < groundBotY then
		v3 = math.max(groundTopY + 4, math.min(groundBotY - 4, v3))
	end

	return v2, v3, v1
end

function M.spawn(bf, unit, a1, fn)
	local v1, v2, v3 = M.place(bf, unit, a1)
	local v4

	bf._allySpawnIndex, v4 = bf._allySpawnIndex, fn(a1.sym, v1, v2, true)
	v4.isSummon, v4.master, v4.deadSlot = true, unit, a1.key
	v4.life = math.huge
	v4.randomOptions, v4.randomOption, v4.imprints, v4.skill, v4.spawnVFX = nil, nil, {}

	local v5, v6 = M.ratios(unit)

	v4.maxhp = math.max(1, math.floor((tonumber(v4.maxhp or v4.hp) or 1) * v5 + 0.5))
	v4.hp = v4.maxhp
	v4.dmg = math.max(1, math.floor((tonumber(v4.dmg) or 1) * v6 + 0.5))
	v4._baseMaxHP, v4._baseDmg = v4.maxhp, v4.dmg
	v4.power, v4._powerRaw, v4._powerMeta = require("src.game.power").power(v4.maxhp, v4.dmg, 1 / (v4.atkPeriod or 1))
	v4.facing = v3
	v4._deadRising = {
		p = 0,
		x = v1,
		y = v2
	}
	v4._casting, v4._suppressAttack = true, true
	v4._forceAnim, v4._forceAnimT = "spawn", 1
	v4.anim = {
		frame = 1,
		name = "spawn",
		t = 0
	}

	require("src.game.awakening").summon(bf, unit, v4)

	bf.allies[#bf.allies + 1] = v4
	M.slots(unit)[a1.key] = v4

	return v4
end

function M.onAnimation(bf, unit, a1, fn)
	local skill = unit.skill
	local deadCall = skill and skill.deadCall

	if not deadCall then
		return
	end

	if not canCastSkill(unit) or not unit.anim or unit.anim.name ~= "attack2" then
		M.finish(unit)

		return
	end

	local runtime = M.runtime(unit)

	if not deadCall.released and (unit.anim.frame or 1) >= (tonumber(runtime.releaseFrame) or 5) then
		deadCall.released = true

		M.release(bf, unit, deadCall.fx, deadCall.fill, fn)
	end

	local attack2 = a1 and a1.animations and a1.animations.attack2

	if unit.anim.frame > (attack2 and attack2.frames or 6) then
		M.finish(unit)
	end
end

function M.release(bf, unit, a1, a2, fn)
	a1.releaseAt = a1.t or 0

	for i, item in ipairs(a2) do
		local unit2 = M.spawn(bf, unit, item, fn)
		local getUnitAssetForAlly = bf.getUnitAssetForAlly and bf:getUnitAssetForAlly(unit2)
		local spawn = getUnitAssetForAlly and getUnitAssetForAlly.animations and getUnitAssetForAlly.animations.spawn

		a1.risers[#a1.risers + 1] = {
			unit = unit2,
			slot = item.key,
			index = i,
			at = a1.releaseAt + (i - 1) * M.STAGGER,
			x = unit2.x,
			y = unit2.y,
			frames = spawn and spawn.frames or 8,
			speed = spawn and spawn.speed or 0.1
		}
	end

	return a1
end

function M.shadow(self)
	local v1 = math.max(0, math.min(1, tonumber(self and self._deadRising and self._deadRising.p) or 1))
	local v2 = v1 * v1 * (3 - 2 * v1)

	return 0.25 + 0.75 * v2, v2
end

function M.track(a1, a2)
	if a2.finished then
		return
	end

	local elapsed = a2.t or 0
	local v1 = false

	for i, riser in ipairs(a2.risers or {}) do
		local unit = riser.unit

		if not riser.stoodAt then
			if not not isUnitAlive(unit) then
				v1 = true

				local v2 = elapsed - riser.at
				local v3 = riser.frames * riser.speed

				unit.x, unit.y, unit._kb = riser.x, riser.y
				unit._casting, unit._suppressAttack = true, true
				unit._forceAnim, unit._forceAnimT = "spawn", 1
				unit.shotPending, unit.pendingTarget, unit._pendingSummonHit = false
				unit.anim = unit.anim or {}

				if unit._deadRising then
					unit._deadRising.p = math.max(0, math.min(1, v2 / v3))
				end

				if v2 < 0 then
					unit.anim.name, unit.anim.frame, unit.anim.t = "spawn", 1, 0
				else
					local speed = math.floor(v2 / riser.speed) + 1

					if speed <= riser.frames then
						unit.anim.name, unit.anim.frame, unit.anim.t = "spawn", speed, v2 - (speed - 1) * riser.speed
					else
						riser.stoodAt = elapsed
						unit._deadRising = nil
						unit._casting, unit._suppressAttack = false, false
						unit._forceAnim, unit._forceAnimT = nil, 0
						unit.anim.name, unit.anim.frame, unit.anim.t = "idle", 1, 0
					end
				end
			else
				riser.stoodAt = elapsed
			end
		end
	end

	local owner = a2.owner

	if not a2.endAt and (not owner or not owner.skill or not owner.skill.deadCall or owner.skill.deadCall.fx ~= a2) then
		a2.endAt = elapsed
	end

	if not v1 and a2.endAt then
		local endAt = a2.endAt

		for j, riser2 in ipairs(a2.risers or {}) do
			endAt = math.max(endAt, riser2.stoodAt or 0)
		end

		if elapsed - endAt > M.LINGER then
			a2.finished = true

			if owner and owner._callOfTheDeadFx == a2 then
				owner._callOfTheDeadFx = nil
			end
		end
	end
end

return M
