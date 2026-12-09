-- Submodule: src.game.enemy_skills.space_knight

local M = {}
local s1 = 7
local s2 = 7
local s3 = 0.44
local s4 = 14
local s5 = "walk"
local s6 = 6
local s7 = 0.13
local s8 = 4
local s9 = "attack2"
local s10 = 8
local s11 = 1.15
local s12 = 26
local s13 = 1
local s14 = 0.55
local s15 = 0.45
local s16 = 0.52

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and not unit._venomMawSwallowed and not unit.isUndyingSoul and (tonumber(unit.hp) == nil or (tonumber(unit.hp) or 0) > 0)
end

local function fn1(unit)
	unit.target = nil
	unit.pendingTarget = nil
	unit.shotPending = false
	unit._meleeLoop = nil
	unit._pendingGoblinHit = nil
	unit._pendingOrcHit = nil
	unit._pendingHowlHit = nil
	unit._pendingJesterPrankHit = nil
end

local function fn2(unit, a1, a2)
	if not unit or not unit.anim then
		return
	end

	unit.anim.name = a1
	unit.anim.frame = math.max(1, math.floor(tonumber(a2) or 1))
	unit.anim.t = 0
	unit.anim.reverse = nil
	unit.anim._desynced = true
end

local function fn3(a1)
	a1 = math.max(0, math.min(1, tonumber(a1) or 0))

	return a1 * a1 * (3 - 2 * a1)
end

function M.matches(unit)
	if not unit then
		return false
	end

	local kind = tostring(unit.kind or "")
	local skin = tostring(unit.skin or "")

	return kind == "Space Knight" or kind == "우주 기사" or kind == "우주 기사 (Space Knight)" or skin == "Space Knight" or skin == "우주 기사" or skin == "우주 기사 (Space Knight)"
end

local function fn4(unit, a1, a2)
	local spaceKnightBurn = unit._spaceKnightBurn

	if not spaceKnightBurn then
		spaceKnightBurn = {
			u = 0,
			tail = 0,
			flash = 0,
			dir = a2 or -1
		}
		unit._spaceKnightBurn = spaceKnightBurn
	end

	spaceKnightBurn.u = math.max(0, math.min(1, tonumber(a1) or 0))
	spaceKnightBurn.dir = a2 or spaceKnightBurn.dir
	spaceKnightBurn.tail = 0

	return spaceKnightBurn
end

local function fn5(unit, a1, a2)
	local spaceKnightBurn = unit._spaceKnightBurn

	if not spaceKnightBurn then
		return
	end

	spaceKnightBurn.flash = math.max(0, (tonumber(spaceKnightBurn.flash) or 0) - a1 / 0.2)

	if a2 then
		return
	end

	spaceKnightBurn.tail = (tonumber(spaceKnightBurn.tail) or 0) + a1
	spaceKnightBurn.u = (tonumber(spaceKnightBurn.u) or 0) * math.max(0, 1 - a1 / s14)

	if spaceKnightBurn.tail >= s14 or spaceKnightBurn.u <= 0.01 then
		unit._spaceKnightBurn = nil
	end
end

local function fn6(a1, unit, target)
	local rangeEllipseYScale = tonumber(a1 and a1.ui and a1.ui.battle and a1.ui.battle.rangeEllipseYScale) or 0.5
	local v1 = math.max(0.1, math.min(1, rangeEllipseYScale))
	local v2 = (tonumber(target.x) or 0) - (tonumber(unit.x) or 0)
	local v3 = ((tonumber(target.y) or 0) - (tonumber(unit.y) or 0)) / v1

	return math.sqrt(v2 * v2 + v3 * v3)
end

local function fn7(bf, unit)
	local target = unit.target

	if not isUnitAlive(target) or target.side ~= "ally" then
		return nil
	end

	if target._marshDriveAir then
		return nil
	end

	if require("src.game.unit_abilities").dimensional_duel.separated(bf, unit, target) then
		return nil
	end

	local distance = math.max(1, tonumber(unit.distance) or 55)

	if fn6(bf, unit, target) > distance * 1.15 then
		return nil
	end

	return target
end

local function fn8(bf, target)
	local allyBattleMinX = tonumber(bf and bf.allyBattleMinX)

	if allyBattleMinX then
		return allyBattleMinX
	end

	local area = bf and bf.area

	if area and tonumber(area.x) then
		return (tonumber(area.x) or 0) + 10
	end

	return tonumber(target and target.x) or 0
end

local function fn9(unit, target, a1)
	local distance = math.max(8, (tonumber(unit.distance) or 55) * 0.45)

	return (tonumber(target.x) or 0) - a1 * distance
end

local function fn10(unit, target, spaceKnightBashCd)
	local v1 = (tonumber(target.x) or 0) - (tonumber(unit.x) or 0) >= 0 and 1 or -1

	unit._spaceKnightBashCast = {
		impacted = false,
		phase = "windup",
		t = 0,
		target = target,
		dir = v1,
		targetFacing = v1,
		retreatDir = -v1,
		braceX = tonumber(unit.x) or 0
	}
	unit._spaceKnightBashNext = unit._spaceKnightBashClock + spaceKnightBashCd
	unit._bossSkillBusy = true
	unit._bossSkillManualAnim = true
	unit.facing = v1
	unit._spaceKnightWindupFacing = v1

	fn1(unit)
	fn2(unit, s5, s6)
end

local function fn11(unit)
	unit._spaceKnightBashCast = nil
	unit._spaceKnightWindupFacing = nil
	unit._bossSkillBusy = nil
	unit._bossSkillManualAnim = nil

	if isUnitAlive(unit) then
		fn2(unit, "idle", 1)
	end
end

local function fn12(bf, owner, spaceKnightBashCast, fn)
	local target = spaceKnightBashCast.target

	fn4(owner, 1, spaceKnightBashCast.dir).flash = 1

	if not isUnitAlive(target) then
		return false
	end

	if require("src.game.unit_abilities").dimensional_duel.separated(bf, owner, target) then
		return false
	end

	local v1 = tonumber(target.x) or 0
	local v2 = tonumber(target.y) or 0
	local v3 = fn8(bf, target)
	local spaceKnightBashFlightDur = math.max(0.05, tonumber(owner.spaceKnightBashFlightDur) or s11)
	local spaceKnightBashFlightHeight = math.max(0, tonumber(owner.spaceKnightBashFlightHeight) or s12)
	local gSlotBeginMarshDriveAirborne = rawget(_G, "__slotBeginMarshDriveAirborne")

	if type(gSlotBeginMarshDriveAirborne) == "function" then
		gSlotBeginMarshDriveAirborne(target, spaceKnightBashFlightDur, spaceKnightBashFlightHeight, v3, v2)

		target._spaceKnightLaunch = {
			startX = v1,
			owner = owner
		}
	else
		target.x = v3
		target._spaceKnightLaunch = nil
	end

	local spaceKnightBashDmgMul = math.max(0, tonumber(owner.spaceKnightBashDmgMul) or s13)

	if spaceKnightBashDmgMul > 0 and type(fn) == "function" then
		fn(target, math.max(0, (tonumber(owner.dmg) or 0) * spaceKnightBashDmgMul), owner, {
			skillBig = true
		})
	end

	target.hitShake = {
		t = 0,
		dur = 0.35,
		amp = 6
	}
	target.hitFlash = {
		t = 0,
		dur = 0.25
	}
	owner.hitShake = {
		t = 0,
		dur = 0.12,
		amp = 3
	}
	owner._spaceKnightBashImpact = {
		t = 0,
		dur = s16,
		x = v1,
		y = v2,
		dir = spaceKnightBashCast.dir
	}

	return true
end

function M.update(bf, unit, a1, fn, a2, a3)
	if not bf or not M.matches(unit) or not isUnitAlive(unit) then
		return false
	end

	local v1 = math.max(0, tonumber(a1) or 0)
	local spaceKnightBashCd = math.max(0.1, tonumber(unit.spaceKnightBashCd) or s2)

	unit._spaceKnightBashClock = tonumber(unit._spaceKnightBashClock) or 0
	unit._spaceKnightBashNext = tonumber(unit._spaceKnightBashNext) or math.max(0.1, tonumber(unit.spaceKnightBashFirstDelay) or s1)

	if a3 then
		unit._spaceKnightBashClock = unit._spaceKnightBashClock + v1
	end

	local spaceKnightBashImpact = unit._spaceKnightBashImpact

	if spaceKnightBashImpact then
		spaceKnightBashImpact.t = (tonumber(spaceKnightBashImpact.t) or 0) + v1

		if spaceKnightBashImpact.t >= (tonumber(spaceKnightBashImpact.dur) or s16) then
			unit._spaceKnightBashImpact = nil
		end
	end

	local spaceKnightBashCast = unit._spaceKnightBashCast

	fn5(unit, v1, spaceKnightBashCast ~= nil)

	if spaceKnightBashCast then
		unit._bossSkillBusy = true
		unit._bossSkillManualAnim = true

		fn1(unit)

		if not a3 then
			return true
		end

		spaceKnightBashCast.t = (tonumber(spaceKnightBashCast.t) or 0) + v1

		if spaceKnightBashCast.phase == "windup" then
			local targetFacing = spaceKnightBashCast.targetFacing or spaceKnightBashCast.dir

			unit.facing = targetFacing
			unit._spaceKnightWindupFacing = targetFacing

			local spaceKnightBashWindupDur = math.max(0.05, tonumber(unit.spaceKnightBashWindupDur) or s3)
			local spaceKnightBashWindupBack = math.max(0, tonumber(unit.spaceKnightBashWindupBack) or s4)
			local v2 = math.min(1, spaceKnightBashCast.t / spaceKnightBashWindupDur)

			unit.x = spaceKnightBashCast.braceX + (spaceKnightBashCast.retreatDir or -spaceKnightBashCast.dir) * spaceKnightBashWindupBack * fn3(v2)

			fn2(unit, s5, math.max(1, s6 - math.floor(v2 * (s6 - 1) + 1e-06)))

			local v3 = 0.2 * (v2 * v2)

			fn4(unit, v3, spaceKnightBashCast.dir)

			if spaceKnightBashWindupDur <= spaceKnightBashCast.t then
				spaceKnightBashCast.phase = "charge"
				spaceKnightBashCast.t = 0
				spaceKnightBashCast.chargeX = tonumber(unit.x) or 0
				unit._spaceKnightWindupFacing = nil
				unit.facing = spaceKnightBashCast.dir

				fn2(unit, s9, 1)
			end

			return true
		end

		unit._spaceKnightWindupFacing = nil
		unit.facing = spaceKnightBashCast.dir

		local spaceKnightBashFrameDur = math.max(0.01, tonumber(unit.spaceKnightBashFrameDur) or s7)
		local spaceKnightBashImpactFrame = math.max(1, math.min(s10, math.floor(tonumber(unit.spaceKnightBashImpactFrame) or s8)))
		local v4 = math.min(s10, 1 + math.floor(spaceKnightBashCast.t / spaceKnightBashFrameDur + 1e-06))

		if not spaceKnightBashCast.impacted and spaceKnightBashImpactFrame < v4 then
			v4 = spaceKnightBashImpactFrame
		end

		fn2(unit, s9, v4)

		if not not spaceKnightBashCast.impacted then
			local v5 = spaceKnightBashCast.t - (tonumber(spaceKnightBashCast.impactT) or spaceKnightBashCast.t)

			fn4(unit, math.max(0, 1 - v5 / s15), spaceKnightBashCast.dir)
		else
			local v6 = math.max(0.01, spaceKnightBashFrameDur * (spaceKnightBashImpactFrame - 1))
			local v7 = math.max(0, math.min(1, spaceKnightBashCast.t / v6))^1.5
			local target = spaceKnightBashCast.target

			if isUnitAlive(target) then
				local chargeX = tonumber(spaceKnightBashCast.chargeX) or tonumber(unit.x) or 0

				unit.x = chargeX + (fn9(unit, target, spaceKnightBashCast.dir) - chargeX) * v7
			end

			local v8 = 0.2 + 0.8 * v7^1.3

			fn4(unit, v8, spaceKnightBashCast.dir)

			if spaceKnightBashImpactFrame <= v4 then
				spaceKnightBashCast.impacted = true
				spaceKnightBashCast.impactT = spaceKnightBashCast.t

				fn12(bf, unit, spaceKnightBashCast, fn)
			end
		end

		if spaceKnightBashCast.t >= spaceKnightBashFrameDur * s10 then
			fn11(unit)
		end

		return true
	end

	unit._spaceKnightWindupFacing = nil
	unit._bossSkillBusy = nil
	unit._bossSkillManualAnim = nil

	if not a3 then
		return false
	end

	if unit._spaceKnightBashClock < unit._spaceKnightBashNext then
		return false
	end

	local target2 = fn7(bf, unit)

	if not target2 then
		return false
	end

	fn10(unit, target2, spaceKnightBashCd)

	return true
end

function M.updateWorld(bf, a1)
	if not bf then
		return
	end

	for i, unit in ipairs(bf.allies or {}) do
		local spaceKnightLaunch = unit and unit._spaceKnightLaunch

		if spaceKnightLaunch then
			local marshDriveAir = unit._marshDriveAir

			if not marshDriveAir then
				unit._spaceKnightLaunch = nil
			elseif marshDriveAir.landed == true then
				if isUnitAlive(unit) then
					local gSlotSpawnBossLandingDust = rawget(_G, "__slotSpawnBossLandingDust")

					if type(gSlotSpawnBossLandingDust) == "function" then
						gSlotSpawnBossLandingDust(bf, unit, spaceKnightLaunch.startX)
					end
				end

				unit._spaceKnightLaunch = nil
			end
		end
	end
end

function M.releaseOnDeath(self)
	if not self then
		return
	end

	self._spaceKnightBashCast = nil
	self._spaceKnightWindupFacing = nil
	self._spaceKnightBashImpact = nil
	self._spaceKnightBurn = nil
	self._bossSkillBusy = nil
	self._bossSkillManualAnim = nil
end

function M.drawAbove(bf)
	local SpaceKnight = require("src.ui.effects").space_knight

	if SpaceKnight.hides() then
		return SpaceKnight.drawAbove(bf, M.matches)
	end

	if not bf or not love or not love.graphics then
		return
	end

	local v1 = false

	for i, unit in ipairs(bf.enemies or {}) do
		if M.matches(unit) and unit._spaceKnightBashImpact then
			v1 = true

			break
		end
	end

	if not v1 then
		return
	end

	love.graphics.push("all")
	love.graphics.setBlendMode("add", "alphamultiply")

	for j, unit2 in ipairs(bf.enemies or {}) do
		local spaceKnightBashImpact = M.matches(unit2) and unit2._spaceKnightBashImpact or nil

		if spaceKnightBashImpact then
			local dur = math.max(0.01, tonumber(spaceKnightBashImpact.dur) or s16)
			local v2 = math.max(0, math.min(1, (tonumber(spaceKnightBashImpact.t) or 0) / dur))
			local v3 = math.floor(tonumber(spaceKnightBashImpact.x) or 0)
			local v4 = math.floor(tonumber(spaceKnightBashImpact.y) or 0)
			local v5 = (tonumber(spaceKnightBashImpact.dir) or -1) >= 0 and 1 or -1
			local v6 = (1 - v2) * (1 - v2)
			local v7 = v4 - 10

			if v2 < 0.4 then
				local v8 = v2 / 0.4
				local v9 = (1 - v8) * (1 - v8)
				local v10 = math.floor(18 + v8 * 32)
				local v11 = math.floor(12 + v8 * 22)

				love.graphics.setColor(1, 1, 1, v9 * 0.98)
				love.graphics.rectangle("fill", v3 - 4, v7 - 4, 9, 9)
				love.graphics.setColor(1, 0.95, 0.6, v9 * 0.95)
				love.graphics.rectangle("fill", v3 - v10, v7 - 1, v10 * 2 + 1, 3)
				love.graphics.rectangle("fill", v3 - 1, v7 - v10, 3, v10 * 2 + 1)
				love.graphics.setColor(1, 1, 1, v9)
				love.graphics.rectangle("fill", v3 - math.floor(v10 * 0.6), v7, math.floor(v10 * 0.6) * 2 + 1, 1)
				love.graphics.rectangle("fill", v3, v7 - math.floor(v10 * 0.6), 1, math.floor(v10 * 0.6) * 2 + 1)
				love.graphics.setColor(0.35, 0.85, 1, v9 * 0.9)

				for k = -v11, v11, 2 do
					love.graphics.rectangle("fill", v3 + k, v7 + k, 2, 2)
					love.graphics.rectangle("fill", v3 + k, v7 - k, 2, 2)
				end
			end

			for i2 = 1, 18 do
				local sinA = math.sin(i2 * 37.19 + 17.23) * 43758.5453
				local v12 = sinA - math.floor(sinA)
				local cosA = math.cos(i2 * 53.83 + 29.41) * 31415.9265
				local v13 = cosA - math.floor(cosA)
				local v14 = i2 / 18 * 6.283 + (v12 * 0.4 - 0.2)
				local v15 = 55 + v13 * 110
				local v16 = v3 + math.cos(v14) * v15 * v2 + v5 * (20 * v2)
				local v17 = v7 + math.sin(v14) * v15 * v2 * 0.7 + 26 * v2 * v2
				local v18 = v6 * (0.8 + 0.2 * v12)
				local v19 = i2 % 3 == 0 and 3 or 2

				if i2 % 2 ~= 0 then
					love.graphics.setColor(0.3, 0.85, 1, v18 * 0.95)
				else
					love.graphics.setColor(1, 0.92, 0.4, v18 * 0.95)
				end

				love.graphics.rectangle("fill", math.floor(v16), math.floor(v17), v19, v19)
				love.graphics.setColor(1, 1, 1, v18)
				love.graphics.rectangle("fill", math.floor(v16), math.floor(v17), 1, 1)
			end

			if v2 < 0.65 then
				local v20 = v2 / 0.65
				local v21 = (1 - v20) * (1 - v20)
				local v22 = math.floor(10 + v20 * 42)

				love.graphics.setColor(0.35, 0.85, 1, v21 * 0.75)
				love.graphics.rectangle("fill", v3 - v22, v4 - 1, v22 * 2 + 1, 3)
				love.graphics.setColor(1, 1, 1, v21 * 0.95)
				love.graphics.rectangle("fill", v3 - math.floor(v22 * 0.5), v4, math.floor(v22 * 0.5) * 2 + 1, 1)
			end
		end
	end

	love.graphics.pop()
end

M.constants = {
	FIRST_DELAY = s1,
	COOLDOWN = s2,
	WINDUP_DURATION = s3,
	WINDUP_BACK = s4,
	FRAME_DURATION = s7,
	IMPACT_FRAME = s8,
	FLIGHT_DURATION = s11,
	FLIGHT_HEIGHT = s12,
	DAMAGE_MUL = s13,
	EMBER_TAIL = s14,
	CAST_ANIMATION = s9,
	CAST_FINAL_FRAME = s10,
	WINDUP_ANIMATION = s5
}

return M
