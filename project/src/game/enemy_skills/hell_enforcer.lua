-- Submodule: src.game.enemy_skills.hell_enforcer

local M = {}
local s1 = 6
local s2 = 100
local s3 = 0.6
local s4 = 0.24
local s5 = 0.9
local s6 = 6
local s7 = 0.4
local s8 = 12

local function fn1(unit, a1, a2)
	local v1 = unit and tonumber(unit[a1])

	if v1 == nil then
		return a2
	end

	return v1
end

function M.matches(unit)
	if not unit then
		return false
	end

	local kind = tostring(unit.kind or "")
	local skin = tostring(unit.skin or "")

	return kind == "Hell Enforcer" or kind == "지옥 집행관" or kind == "지옥 집행관 (Hell Enforcer)" or skin == "Hell Enforcer" or skin == "지옥 집행관" or skin == "지옥 집행관 (Hell Enforcer)"
end

local function fn2(unit, unit2)
	return unit and unit.side == "ally" and unit.alive and not unit.dying and not unit._venomMawSwallowed and (tonumber(unit.hp) == nil or (tonumber(unit.hp) or 0) > 0) and (not unit2 or not require("src.game.unit_abilities").dimensional_duel.separated(nil, unit2, unit))
end

local function fn3(unit, a1, a2)
	if not unit.anim then
		return
	end

	if unit.anim.name ~= a1 then
		unit.anim.name = a1
		unit.anim.t = 0
		unit.anim.reverse = nil
	end

	unit.anim.frame = math.max(1, math.floor(tonumber(a2) or 1))
	unit.anim._desynced = true
end

local function fn4(unit, hellEnforcerExecution)
	local target = hellEnforcerExecution and hellEnforcerExecution.target
	local hellEnforcerExecutionLock = target and target._hellEnforcerExecutionLock

	if hellEnforcerExecutionLock and hellEnforcerExecutionLock.source == unit and hellEnforcerExecutionLock.state == hellEnforcerExecution then
		target._hellEnforcerExecutionLock = nil
	end
end

local function fn5(unit, hellEnforcerExecution)
	fn4(unit, hellEnforcerExecution)

	unit._hellEnforcerExecution = nil
	unit._hellEnforcerExecutionManualAnim = nil
	unit.target = nil
	unit.pendingTarget = nil
	unit.shotPending = false
	unit._meleeLoop = false
	unit._pendingGoblinHit = nil
	unit._pendingOrcHit = nil
	unit._pendingHowlHit = nil
	unit.coolTicks = 0

	fn3(unit, "idle", 1)

	return false
end

function M.cancel(unit)
	if not unit then
		return false
	end

	local hellEnforcerExecution = unit._hellEnforcerExecution

	if hellEnforcerExecution then
		fn5(unit, hellEnforcerExecution)
	end

	return hellEnforcerExecution ~= nil
end

function M.validateTargetLock(self)
	local hellEnforcerExecutionLock = self and self._hellEnforcerExecutionLock

	if not hellEnforcerExecutionLock then
		return false
	end

	local source = hellEnforcerExecutionLock.source

	if not source or not source.alive or source.dying or source._hellEnforcerExecution ~= hellEnforcerExecutionLock.state or require("src.game.unit_abilities").dimensional_duel.separated(nil, source, self) then
		self._hellEnforcerExecutionLock = nil

		return false
	end

	return true
end

local function fn6(unit, hellEnforcerExecution)
	local target = hellEnforcerExecution.target

	if not fn2(target, unit) then
		return false
	end

	local hellEnforcerExecutionLock = target._hellEnforcerExecutionLock

	if not hellEnforcerExecutionLock or hellEnforcerExecutionLock.source ~= unit or hellEnforcerExecutionLock.state ~= hellEnforcerExecution then
		hellEnforcerExecutionLock = {
			source = unit,
			state = hellEnforcerExecution,
			x = tonumber(target.x) or 0,
			y = tonumber(target.y) or 0
		}
		target._hellEnforcerExecutionLock = hellEnforcerExecutionLock

		require("src.game.combat").spitecap.onDebuff(target, nil, "_hellEnforcerExecutionLock")
	end

	target.x = hellEnforcerExecutionLock.x
	target.y = hellEnforcerExecutionLock.y
	target._kb = nil
	target._posLerp = nil

	return true
end

local function fn7(unit, a1, a2)
	a1 = require("src.game.combat").wooden_watchtower.targets(unit, a1)

	local v1
	local v2
	local v3 = a2 * a2

	for i, unit2 in ipairs(a1 or {}) do
		if fn2(unit2, unit) and not unit2._hellEnforcerExecutionLock then
			local v4 = (tonumber(unit2.x) or 0) - (tonumber(unit.x) or 0)
			local v5 = (tonumber(unit2.y) or 0) - (tonumber(unit.y) or 0)
			local distSq = v4 * v4 + v5 * v5

			if distSq <= v3 and (v2 == nil or v2 < distSq) then
				v1 = unit2
				v2 = distSq
			end
		end
	end

	return v1
end

local function fn8(unit, target)
	local v1 = {
		phase = "leap",
		t = 0,
		hits = 0,
		target = target,
		fromX = tonumber(unit.x) or 0,
		fromY = tonumber(unit.y) or 0
	}

	unit._hellEnforcerExecution = v1
	unit._hellEnforcerExecutionManualAnim = true
	unit._hellEnforcerExecutionCdT = 0
	unit.target = target
	unit.pendingTarget = nil
	unit.shotPending = false
	unit._meleeLoop = false
	unit._pendingGoblinHit = nil
	unit._pendingOrcHit = nil
	unit._pendingHowlHit = nil
	unit._kb = nil
	unit.facing = (tonumber(target.x) or 0) >= (tonumber(unit.x) or 0) and 1 or -1

	fn3(unit, "jump", 1)

	return v1
end

local function fn9(unit, hellEnforcerExecution, a1)
	local target = hellEnforcerExecution.target
	local v1 = math.max(0.05, fn1(unit, "hellEnforcerExecutionLeapDur", s3))

	hellEnforcerExecution.t = hellEnforcerExecution.t + a1

	local v2 = math.min(1, hellEnforcerExecution.t / v1)
	local v3 = v2 * v2 * (3 - 2 * v2)
	local v4 = (tonumber(target.x) or 0) >= (tonumber(unit.x) or 0) and 1 or -1

	unit.facing = v4

	local v5 = (tonumber(target.x) or 0) - v4 * fn1(unit, "hellEnforcerExecutionGrabOffset", s8)
	local v6 = tonumber(target.y) or 0

	unit.x = hellEnforcerExecution.fromX + (v5 - hellEnforcerExecution.fromX) * v3
	unit.y = hellEnforcerExecution.fromY + (v6 - hellEnforcerExecution.fromY) * v3

	fn3(unit, "jump", math.min(3, math.floor(v2 * 3) + 1))

	if v2 < 1 then
		return true
	end

	hellEnforcerExecution.phase = "grab"
	hellEnforcerExecution.t = 0

	if not fn6(unit, hellEnforcerExecution) then
		return false
	end

	fn3(unit, "attack3", 1)

	return true
end

local function fn10(unit, hellEnforcerExecution, a1)
	if not fn6(unit, hellEnforcerExecution) then
		return false
	end

	local target = hellEnforcerExecution.target
	local v1 = math.max(0.05, fn1(unit, "hellEnforcerExecutionGrabDur", s4))

	hellEnforcerExecution.t = hellEnforcerExecution.t + a1

	local v2 = math.min(1, hellEnforcerExecution.t / v1)

	unit.facing = (tonumber(target.x) or 0) >= (tonumber(unit.x) or 0) and 1 or -1
	unit.x = target._hellEnforcerExecutionLock.x - unit.facing * fn1(unit, "hellEnforcerExecutionGrabOffset", s8)
	unit.y = target._hellEnforcerExecutionLock.y

	fn3(unit, "attack3", math.min(3, math.floor(v2 * 3) + 1))

	if v2 < 1 then
		return true
	end

	hellEnforcerExecution.phase = "barrage"
	hellEnforcerExecution.t = 0
	hellEnforcerExecution.hits = 0

	fn3(unit, "attack", 1)

	return true
end

local function fn11(unit, hellEnforcerExecution, a1, fn)
	if not fn6(unit, hellEnforcerExecution) then
		return false
	end

	local target = hellEnforcerExecution.target
	local v1 = math.max(0.1, fn1(unit, "hellEnforcerExecutionBarrageDur", s5))
	local v2 = math.max(1, math.floor(fn1(unit, "hellEnforcerExecutionHitCount", s6)))
	local v3 = 6
	local v4 = v1 / v2
	local v5 = v4 / v3

	hellEnforcerExecution.t = hellEnforcerExecution.t + a1

	while v2 > hellEnforcerExecution.hits and hellEnforcerExecution.t >= hellEnforcerExecution.hits * v4 + v5 * 2 do
		hellEnforcerExecution.hits = hellEnforcerExecution.hits + 1

		fn(target, (tonumber(unit.dmg) or 0) * fn1(unit, "hellEnforcerExecutionHitMul", s7), unit, require("src.game.awakening").isV8Family(unit) and {
			melee = true,
			skillDamage = true,
			skillBig = true,
			nativeActionHitCount = v2,
			awakeningCast = unit._awakening and unit._awakening.cast
		} or nil)

		if not fn2(target, unit) then
			return false
		end
	end

	local v6 = math.min(hellEnforcerExecution.t, math.max(0, v1 - 1e-06))
	local v7 = v6 - math.min(v2 - 1, math.floor(v6 / v4)) * v4
	local v8 = math.min(v3, math.floor(v7 / v5) + 1)

	fn3(unit, "attack", v8)

	unit.facing = (tonumber(target.x) or 0) >= (tonumber(unit.x) or 0) and 1 or -1
	unit.x = target._hellEnforcerExecutionLock.x - unit.facing * fn1(unit, "hellEnforcerExecutionGrabOffset", s8)
	unit.y = target._hellEnforcerExecutionLock.y

	if v1 <= hellEnforcerExecution.t then
		return false
	end

	return true
end

function M.update(bf, unit, a1, fn, a2)
	if not bf or not M.matches(unit) or not unit.alive or not not unit.dying then
		return false
	end

	local v1 = math.max(0, tonumber(a1) or 0)
	local hellEnforcerExecution = unit._hellEnforcerExecution

	if hellEnforcerExecution then
		if not fn2(hellEnforcerExecution.target, unit) then
			return fn5(unit, hellEnforcerExecution)
		end

		if not a2 then
			return true
		end

		local v2

		if hellEnforcerExecution.phase == "leap" then
			v2 = fn9(unit, hellEnforcerExecution, v1)
		elseif hellEnforcerExecution.phase == "grab" then
			v2 = fn10(unit, hellEnforcerExecution, v1)
		else
			v2 = fn11(unit, hellEnforcerExecution, v1, fn)
		end

		if not v2 then
			return fn5(unit, hellEnforcerExecution)
		end

		return true
	end

	local v3 = math.max(0.1, fn1(unit, "hellEnforcerExecutionCd", s1))

	unit._hellEnforcerExecutionCdT = math.min(v3, (tonumber(unit._hellEnforcerExecutionCdT) or 0) + v1)

	if v3 > unit._hellEnforcerExecutionCdT or not a2 then
		return false
	end

	local v4 = math.max(1, fn1(unit, "hellEnforcerExecutionRadius", s2))
	local target = fn7(unit, bf.allies, v4)

	if not target then
		return false
	end

	fn8(unit, target)

	return true
end

return M
