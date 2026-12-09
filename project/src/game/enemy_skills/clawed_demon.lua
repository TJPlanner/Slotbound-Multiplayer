-- Submodule: src.game.enemy_skills.clawed_demon

local M = {}
local s1 = 6
local s2 = 80
local s3 = 1.5
local s4 = 0.08
local s5 = 0.85
local s6 = 42
local s7 = 0.08
local s8 = 5

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and (tonumber(unit.hp) or 0) > 0
end

local function fn1(target, unit)
	return isUnitAlive(target) and not target.isUndyingSoul and not target._venomMawSwallowed and (not unit or not require("src.game.unit_abilities").dimensional_duel.separated(nil, unit, target))
end

local function fn2(unit, a1)
	if not unit or not unit.anim then
		return
	end

	unit.anim.name = "attack2"
	unit.anim.frame = math.max(1, math.floor(tonumber(a1) or 1))
	unit.anim.t = 0
end

local function fn3(unit)
	if not unit then
		return
	end

	unit._pendingGoblinHit = nil
	unit._pendingOrcHit = nil
	unit._pendingHowlHit = nil
	unit._pendingJesterPrankHit = nil
	unit.shotPending = false
	unit.pendingTarget = nil
	unit.target = nil
	unit._meleeLoop = false
	unit._kb = nil
end

function M.matches(unit)
	if not unit then
		return false
	end

	local kind = tostring(unit.kind or "")
	local skin = tostring(unit.skin or "")

	return kind == "Clawed Demon" or kind == "발톱 악마" or kind == "발톱 악마 (Clawed Demon)" or skin == "Clawed Demon" or skin == "발톱 악마" or skin == "발톱 악마 (Clawed Demon)"
end

local function fn4(unit, a1, clawedLeapMaxDistance)
	local v1
	local v2
	local v3 = clawedLeapMaxDistance * clawedLeapMaxDistance
	local v4 = tonumber(unit and unit.x) or 0
	local v5 = tonumber(unit and unit.y) or 0

	for i, target in ipairs(a1 or {}) do
		if fn1(target, unit) then
			local v6 = (tonumber(target.x) or 0) - v4
			local v7 = (tonumber(target.y) or 0) - v5
			local distSq = v6 * v6 + v7 * v7

			if distSq <= v3 and (not v2 or distSq < v2) then
				v1 = target
				v2 = distSq
			end
		end
	end

	return v1
end

local function fn5(bf, a1, a2)
	local area = bf and bf.area

	if not area then
		return a1, a2
	end

	local v1 = 16

	if tonumber(area.x) and tonumber(area.w) then
		a1 = math.max(area.x + v1, math.min(area.x + area.w - v1, a1))
	end

	if tonumber(area.y) and tonumber(area.h) then
		a2 = math.max(area.y + v1, math.min(area.y + area.h - v1, a2))
	end

	return a1, a2
end

local function fn6(bf, unit, target)
	if not M.matches(unit) or not fn1(target, unit) then
		return false
	end

	local v1 = tonumber(unit.x) or 0
	local v2 = tonumber(unit.y) or 0
	local v3 = tonumber(target.x) or v1
	local v4 = tonumber(target.y) or v2
	local v5 = v3 - v1
	local v6 = v4 - v2
	local dist = math.sqrt(v5 * v5 + v6 * v6)
	local clawedLeapMaxDistance = math.max(1, tonumber(unit.clawedLeapMaxDistance) or s2)

	if clawedLeapMaxDistance < dist and dist > 0.001 then
		v3 = v1 + v5 / dist * clawedLeapMaxDistance
		v4 = v2 + v6 / dist * clawedLeapMaxDistance
	end

	local v7, v8 = fn5(bf, v3, v4)

	unit._clawedDemonLeap = {
		t = 0,
		dustSpawned = false,
		damaged = false,
		phase = "windup",
		target = target,
		startX = v1,
		startY = v2,
		landingX = v7,
		landingY = v8
	}
	unit._clawedDemonLeapGroundX = v1
	unit._clawedDemonLeapGroundY = v2
	unit._bossSkillBusy = true
	unit._bossSkillManualAnim = true

	fn3(unit)

	if math.abs(v7 - v1) > 0.05 then
		unit.facing = v1 <= v7 and 1 or -1
	end

	fn2(unit, 1)

	return true
end

local function fn7(bf, unit, clawedDemonLeap, fn)
	unit.x = tonumber(clawedDemonLeap.landingX) or tonumber(unit.x) or 0
	unit.y = tonumber(clawedDemonLeap.landingY) or tonumber(unit.y) or 0
	unit._clawedDemonLeapGroundX = unit.x
	unit._clawedDemonLeapGroundY = unit.y

	fn2(unit, 3)

	if not clawedDemonLeap.dustSpawned then
		local gSlotSpawnBossLandingDust = rawget(_G, "__slotSpawnBossLandingDust")

		if type(gSlotSpawnBossLandingDust) == "function" then
			gSlotSpawnBossLandingDust(bf, unit, clawedDemonLeap.startX)
		end

		clawedDemonLeap.dustSpawned = true
	end

	if not clawedDemonLeap.damaged and type(fn) == "function" then
		local target = clawedDemonLeap.target

		if not fn1(target, unit) then
			target = fn4(unit, bf and bf.allies, math.max(1, tonumber(unit.clawedLeapMaxDistance) or s2))
			clawedDemonLeap.target = target
		end

		if fn1(target, unit) then
			local clawedLeapDmgMul = math.max(0, tonumber(unit.clawedLeapDmgMul) or s3)
			local dmg = math.max(0, math.floor((tonumber(unit.dmg) or 0) * clawedLeapDmgMul + 0.5))

			if dmg > 0 then
				fn(target, dmg, unit, {
					skillBig = true
				})
			end
		end

		clawedDemonLeap.damaged = true
	end
end

local function fn8(unit)
	unit._clawedDemonLeap = nil
	unit._clawedDemonLeapGroundX = nil
	unit._clawedDemonLeapGroundY = nil
	unit._bossSkillBusy = nil
	unit._bossSkillManualAnim = nil

	if isUnitAlive(unit) and unit.anim then
		unit.anim.name = "idle"
		unit.anim.frame = 1
		unit.anim.t = 0
	end
end

function M.update(bf, unit, a1, fn, a2, a3)
	if not M.matches(unit) or not isUnitAlive(unit) then
		return false
	end

	local v1 = math.max(0, tonumber(a1) or 0)
	local clawedLeapCd = math.max(0.1, tonumber(unit.clawedLeapCd) or s1)

	unit._clawedLeapClock = tonumber(unit._clawedLeapClock) or 0
	unit._clawedLeapNext = tonumber(unit._clawedLeapNext) or math.max(0.1, tonumber(unit.clawedLeapFirstDelay) or clawedLeapCd)

	if a3 then
		unit._clawedLeapClock = unit._clawedLeapClock + v1
	end

	local clawedDemonLeap = unit._clawedDemonLeap

	if clawedDemonLeap then
		unit._bossSkillBusy = true
		unit._bossSkillManualAnim = true

		fn3(unit)

		if not a3 then
			return true
		end

		if clawedDemonLeap.phase == "windup" then
			clawedDemonLeap.t = (tonumber(clawedDemonLeap.t) or 0) + v1
			unit.x = tonumber(clawedDemonLeap.startX) or unit.x
			unit.y = tonumber(clawedDemonLeap.startY) or unit.y
			unit._clawedDemonLeapGroundX = unit.x
			unit._clawedDemonLeapGroundY = unit.y

			fn2(unit, 1)

			if math.max(0.01, tonumber(unit.clawedLeapWindupDur) or s4) <= clawedDemonLeap.t then
				clawedDemonLeap.phase = "flight"
				clawedDemonLeap.t = 0

				fn2(unit, 2)
			end

			return true
		end

		if clawedDemonLeap.phase == "flight" then
			clawedDemonLeap.t = (tonumber(clawedDemonLeap.t) or 0) + v1

			local clawedLeapFlightDur = math.max(0.05, tonumber(unit.clawedLeapFlightDur) or s5)
			local clawedLeapHeight = math.max(0, tonumber(unit.clawedLeapHeight) or s6)
			local startX = tonumber(clawedDemonLeap.startX) or tonumber(unit.x) or 0
			local startY = tonumber(clawedDemonLeap.startY) or tonumber(unit.y) or 0
			local landingX = tonumber(clawedDemonLeap.landingX) or startX
			local landingY = tonumber(clawedDemonLeap.landingY) or startY
			local v2 = math.max(0, math.min(1, clawedDemonLeap.t / clawedLeapFlightDur))

			unit._clawedDemonLeapGroundX = startX + (landingX - startX) * v2
			unit._clawedDemonLeapGroundY = startY + (landingY - startY) * v2

			local v3 = rawget(_G, "__slotBossFixedLandingFlightPosition")

			if type(v3) ~= "function" then
				unit.x = startX + (landingX - startX) * v2
				unit.y = startY + (landingY - startY) * v2 - math.sin(v2 * math.pi) * clawedLeapHeight
			else
				unit.x, unit.y = v3(startX, startY, landingX, landingY, clawedDemonLeap.t, clawedLeapFlightDur, clawedLeapHeight)
			end

			fn2(unit, 2)

			if v2 >= 1 then
				fn7(bf, unit, clawedDemonLeap, fn)

				clawedDemonLeap.phase = "recovery"
				clawedDemonLeap.t = 0
			end

			return true
		end

		clawedDemonLeap.t = (tonumber(clawedDemonLeap.t) or 0) + v1

		local clawedLeapFrameDur = math.max(0.01, tonumber(unit.clawedLeapFrameDur) or s7)
		local v4 = math.min(s8, 3 + math.floor(clawedDemonLeap.t / clawedLeapFrameDur))

		fn2(unit, v4)

		if clawedDemonLeap.t >= clawedLeapFrameDur * 3 then
			fn8(unit)
		end

		return true
	end

	unit._bossSkillBusy = nil
	unit._bossSkillManualAnim = nil

	if a3 and unit._clawedLeapClock >= unit._clawedLeapNext then
		local clawedLeapMaxDistance = math.max(1, tonumber(unit.clawedLeapMaxDistance) or s2)
		local target = fn4(unit, bf and bf.allies, clawedLeapMaxDistance)

		if target and fn6(bf, unit, target) then
			unit._clawedLeapNext = unit._clawedLeapClock + clawedLeapCd

			return true
		end
	end

	return false
end

function M.releaseOnDeath(self)
	if not self then
		return
	end

	local clawedDemonLeap = self._clawedDemonLeap

	if clawedDemonLeap then
		self.x = tonumber(self._clawedDemonLeapGroundX) or tonumber(clawedDemonLeap.landingX) or self.x
		self.y = tonumber(self._clawedDemonLeapGroundY) or tonumber(clawedDemonLeap.landingY) or self.y
	end

	self._clawedDemonLeap = nil
	self._clawedDemonLeapGroundX = nil
	self._clawedDemonLeapGroundY = nil
	self._bossSkillBusy = nil
	self._bossSkillManualAnim = nil
end

M.constants = {
	COOLDOWN = s1,
	MAX_DISTANCE = s2,
	DAMAGE_MULTIPLIER = s3,
	WINDUP_DURATION = s4,
	FLIGHT_DURATION = s5,
	FLIGHT_HEIGHT = s6,
	FRAME_DURATION = s7
}

return M
