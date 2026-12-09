-- Submodule: src.game.enemy_skills.space_wizard

local M = {}
local Stage6Rift = require("src.game.combat").stage6_rift
local s1 = 5
local s2 = 8
local s3 = 0.11
local s4 = 7
local s5 = 0.45
local s6 = 0.9
local s7 = 0.45
local s8 = 18
local s9 = 6
local s10 = 0.8
local s11 = "attack2"
local s12 = 11

local function isUnitAlive(unit)
	return unit and unit.side == "ally" and unit.alive and not unit.dying and not unit._venomMawSwallowed and not unit.isUndyingSoul and (tonumber(unit.hp) == nil or (tonumber(unit.hp) or 0) > 0)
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

local function fn2(unit, a1)
	if not unit or not unit.anim then
		return
	end

	unit.anim.name = s11
	unit.anim.frame = math.max(1, math.min(s12, math.floor(tonumber(a1) or 1)))
	unit.anim.t = 0
	unit.anim.reverse = nil
	unit.anim._desynced = true
end

local function fn3(a1)
	if not a1 or #a1 == 0 then
		return nil
	end

	return a1[(love and love.math and love.math.random or math.random)(1, #a1)]
end

function M.matches(unit)
	if not unit then
		return false
	end

	local kind = tostring(unit.kind or "")
	local skin = tostring(unit.skin or "")

	return kind == "Space Wizard" or kind == "우주 마법사" or kind == "우주 마법사 (Space Wizard)" or skin == "Space Wizard" or skin == "우주 마법사" or skin == "우주 마법사 (Space Wizard)"
end

local function fn4(bf, ally, unit)
	local DimensionalDuel = require("src.game.unit_abilities").dimensional_duel

	return not DimensionalDuel.of(ally) and (not unit or not DimensionalDuel.separated(bf, unit, ally))
end

function M.pickTargets(bf, unit)
	local list = {}
	local list2 = {}

	for i, unit2 in ipairs(bf and bf.allies or {}) do
		if isUnitAlive(unit2) and not unit2._spaceWizardExchangeMotion and fn4(bf, unit2, unit) then
			local v1 = Stage6Rift.entityLane(bf, unit2)

			if v1 == -1 then
				list[#list + 1] = unit2
			elseif v1 == 1 then
				list2[#list2 + 1] = unit2
			end
		end
	end

	if #list == 0 or #list2 == 0 then
		return nil, nil
	end

	return fn3(list), fn3(list2)
end

local function fn5(unit, px, py, spaceWizardExchangeCd)
	unit._spaceWizardExchangeCast = {
		t = 0,
		exchanged = false,
		upper = px,
		lower = py
	}
	unit._spaceWizardExchangeNext = unit._spaceWizardExchangeClock + spaceWizardExchangeCd
	unit._bossSkillBusy = true
	unit._bossSkillManualAnim = true

	fn1(unit)
	fn2(unit, 1)
end

local function fn6(bf, unit, a1, unit2)
	return isUnitAlive(unit) and not unit._spaceWizardExchangeMotion and fn4(bf, unit, unit2) and Stage6Rift.entityLane(bf, unit) == a1
end

local function fn7(a1)
	local v1 = math.max(0, math.min(1, tonumber(a1) or 0))

	return v1 * v1 * (3 - 2 * v1)
end

local function fn8(unit)
	if not unit then
		return
	end

	if unit.baseX ~= nil then
		unit.baseX = unit.x
	end

	if unit.baseY ~= nil then
		unit.baseY = unit.y
	end

	unit._stage6RiftSafeX, unit._stage6RiftSafeY = unit.x, unit.y
	unit._stage6RiftPlacementSafeX = unit.x
	unit._stage6RiftPlacementSafeY = unit.y
end

local function fn9(unit, a1)
	if not unit or not a1 then
		return
	end

	a1.previousSuppressAttack = unit._suppressAttack
	unit._spaceWizardExchangeMotion = a1
	unit.target = nil
	unit.pendingTarget = nil
	unit.shotPending = false
	unit._casting = false
	unit._meleeLoop = false
	unit._kb = nil
	unit._posLerp = nil
	unit._suppressAttack = true
	unit._forceRetarget = true

	if unit.anim then
		unit.anim.name = "idle"
		unit.anim.frame = 1
		unit.anim.t = 0
		unit.anim.reverse = nil
	end
end

local function fn10(unit, a1, a2)
	if not unit then
		return
	end

	local spaceWizardExchangeMotion = unit._spaceWizardExchangeMotion

	if tonumber(a1) then
		unit.x = a1
	end

	if tonumber(a2) then
		unit.y = a2
	end

	unit._spaceWizardExchangeMotion = nil
	unit._suppressAttack = spaceWizardExchangeMotion and spaceWizardExchangeMotion.previousSuppressAttack or nil
	unit._forceRetarget = true

	fn8(unit)

	if isUnitAlive(unit) and unit.anim then
		unit.anim.name = "idle"
		unit.anim.frame = 1
		unit.anim.t = 0
		unit.anim.reverse = nil
	end
end

local function fn11(bf, a1, a2, a3)
	if not a1 or a1.done then
		return
	end

	a1.done = true

	local lowerX = a2 and a1.lowerX or a1.upperX
	local lowerY = a2 and a1.lowerY or a1.upperY
	local upperX = a2 and a1.upperX or a1.lowerX
	local upperY = a2 and a1.upperY or a1.lowerY

	fn10(a1.upper, lowerX, lowerY)
	fn10(a1.lower, upperX, upperY)

	if a2 then
		if a1.upper then
			a1.upper._spaceWizardLanded = {
				role = "upper",
				t = 0,
				fromX = a1.upperX,
				fromY = a1.upperY,
				owner = a1.owner
			}
		end

		if a1.lower then
			a1.lower._spaceWizardLanded = {
				role = "lower",
				t = 0,
				fromX = a1.lowerX,
				fromY = a1.lowerY,
				owner = a1.owner
			}
		end
	end

	if a3 and bf then
		local gSlotSpawnBossLandingDust = rawget(_G, "__slotSpawnBossLandingDust")

		if type(gSlotSpawnBossLandingDust) == "function" then
			if isUnitAlive(a1.upper) then
				gSlotSpawnBossLandingDust(bf, a1.upper, a1.upperX)
			end

			if isUnitAlive(a1.lower) then
				gSlotSpawnBossLandingDust(bf, a1.lower, a1.lowerX)
			end
		end
	end
end

function M.exchangeTargets(bf, upper, lower, owner)
	if not fn6(bf, upper, -1, owner) or not fn6(bf, lower, 1, owner) then
		return nil
	end

	local v1 = tonumber(upper.x) or 0
	local v2 = tonumber(upper.y) or 0
	local v3 = tonumber(lower.x) or 0
	local v4 = tonumber(lower.y) or 0
	local v5 = {
		t = 0,
		owner = owner,
		upper = upper,
		lower = lower,
		upperX = v1,
		upperY = v2,
		lowerX = v3,
		lowerY = v4,
		liftDuration = math.max(0.05, tonumber(owner and owner.spaceWizardExchangeLiftDur) or s5),
		crossDuration = math.max(0.05, tonumber(owner and owner.spaceWizardExchangeCrossDur) or s6),
		lowerDuration = math.max(0.05, tonumber(owner and owner.spaceWizardExchangeLowerDur) or s7),
		height = math.max(0, tonumber(owner and owner.spaceWizardExchangeLiftHeight) or s8),
		sway = math.max(0, tonumber(owner and owner.spaceWizardExchangeCrossSway) or s9)
	}

	fn9(upper, {
		t = 0,
		lift = 0,
		exchangeRole = "upper",
		phase = "lift"
	})
	fn9(lower, {
		t = 0,
		lift = 0,
		exchangeRole = "lower",
		phase = "lift"
	})

	return v5
end

function M.updateExchangeTargets(bf, a1, a2)
	if not a1 or a1.done then
		return true
	end

	if not isUnitAlive(a1.upper) or not isUnitAlive(a1.lower) then
		fn11(bf, a1, false, false)

		return true
	end

	a1.t = (tonumber(a1.t) or 0) + math.max(0, tonumber(a2) or 0)

	local liftDuration = a1.liftDuration
	local crossDuration = a1.crossDuration
	local lowerDuration = a1.lowerDuration
	local v1 = liftDuration
	local v2 = liftDuration + crossDuration
	local v3 = v2 + lowerDuration
	local spaceWizardExchangeMotion = a1.upper._spaceWizardExchangeMotion
	local spaceWizardExchangeMotion2 = a1.lower._spaceWizardExchangeMotion

	if not spaceWizardExchangeMotion or not spaceWizardExchangeMotion2 then
		fn11(bf, a1, false, false)

		return true
	end

	spaceWizardExchangeMotion.t, spaceWizardExchangeMotion2.t = a1.t, a1.t

	if v1 > a1.t then
		local v4 = fn7(a1.t / liftDuration)

		spaceWizardExchangeMotion.phase, spaceWizardExchangeMotion2.phase = "lift", "lift"
		spaceWizardExchangeMotion.lift, spaceWizardExchangeMotion2.lift = a1.height * v4, a1.height * v4
		a1.upper.x, a1.upper.y = a1.upperX, a1.upperY
		a1.lower.x, a1.lower.y = a1.lowerX, a1.lowerY
	elseif v2 > a1.t then
		local v5 = (a1.t - v1) / crossDuration
		local v6 = fn7(v5)
		local sinA = math.sin(math.pi * math.max(0, math.min(1, v5))) * a1.sway

		spaceWizardExchangeMotion.phase, spaceWizardExchangeMotion2.phase = "cross", "cross"
		spaceWizardExchangeMotion.lift = a1.height + math.sin(math.pi * v5) * 2
		spaceWizardExchangeMotion2.lift = spaceWizardExchangeMotion.lift
		a1.upper.x = a1.upperX + (a1.lowerX - a1.upperX) * v6 + sinA
		a1.upper.y = a1.upperY + (a1.lowerY - a1.upperY) * v6
		a1.lower.x = a1.lowerX + (a1.upperX - a1.lowerX) * v6 - sinA
		a1.lower.y = a1.lowerY + (a1.upperY - a1.lowerY) * v6
	else
		local v7 = fn7((a1.t - v2) / lowerDuration)

		spaceWizardExchangeMotion.phase, spaceWizardExchangeMotion2.phase = "lower", "lower"
		spaceWizardExchangeMotion.lift, spaceWizardExchangeMotion2.lift = a1.height * (1 - v7), a1.height * (1 - v7)
		a1.upper.x, a1.upper.y = a1.lowerX, a1.lowerY
		a1.lower.x, a1.lower.y = a1.upperX, a1.upperY
	end

	a1.upper._kb, a1.upper._posLerp = nil
	a1.lower._kb, a1.lower._posLerp = nil

	if v3 <= a1.t then
		fn11(bf, a1, true, true)

		return true
	end

	return false
end

local function fn12(unit)
	unit._spaceWizardExchangeCast = nil
	unit._bossSkillBusy = nil
	unit._bossSkillManualAnim = nil

	if unit and unit.alive and not unit.dying and unit.anim then
		unit.anim.name = "idle"
		unit.anim.frame = 1
		unit.anim.t = 0
		unit.anim.reverse = nil
		unit.anim._desynced = true
	end
end

function M.update(bf, unit, a1, a2, a3, a4)
	if not bf or not M.matches(unit) or not unit.alive or not not unit.dying then
		return false
	end

	local v1 = math.max(0, tonumber(a1) or 0)
	local spaceWizardExchangeCd = math.max(0.1, tonumber(unit.spaceWizardExchangeCd) or s2)

	unit._spaceWizardExchangeClock = tonumber(unit._spaceWizardExchangeClock) or 0
	unit._spaceWizardExchangeNext = tonumber(unit._spaceWizardExchangeNext) or math.max(0.1, tonumber(unit.spaceWizardExchangeFirstDelay) or s1)

	if a4 then
		unit._spaceWizardExchangeClock = unit._spaceWizardExchangeClock + v1
	end

	local spaceWizardExchangeCast = unit._spaceWizardExchangeCast

	if not spaceWizardExchangeCast then
		unit._bossSkillBusy = nil
		unit._bossSkillManualAnim = nil

		if a4 and unit._spaceWizardExchangeClock >= unit._spaceWizardExchangeNext then
			local px, py = M.pickTargets(bf, unit)

			if px and py then
				fn5(unit, px, py, spaceWizardExchangeCd)

				return true
			end
		end

		return false
	end

	unit._bossSkillBusy = true
	unit._bossSkillManualAnim = true

	fn1(unit)

	if not a4 then
		return true
	end

	spaceWizardExchangeCast.t = (tonumber(spaceWizardExchangeCast.t) or 0) + v1

	local spaceWizardExchangeFrameDur = math.max(0.01, tonumber(unit.spaceWizardExchangeFrameDur) or s3)
	local v2 = math.max(1, math.min(s12, math.floor(tonumber(unit.spaceWizardExchangeTriggerFrame) or s4)))
	local v3 = math.min(s12, 1 + math.floor(spaceWizardExchangeCast.t / spaceWizardExchangeFrameDur + 1e-06))

	if not spaceWizardExchangeCast.exchanged and v2 <= v3 then
		v3 = v2
	end

	fn2(unit, v3)

	if v3 == v2 and not spaceWizardExchangeCast.exchanged then
		local upper = spaceWizardExchangeCast.upper
		local lower = spaceWizardExchangeCast.lower

		if not fn6(bf, upper, -1, unit) or not fn6(bf, lower, 1, unit) then
			upper, lower = M.pickTargets(bf, unit)
		end

		if upper and lower then
			spaceWizardExchangeCast.exchange = M.exchangeTargets(bf, upper, lower, unit)
		end

		spaceWizardExchangeCast.exchanged = true
		spaceWizardExchangeCast.motionDone = spaceWizardExchangeCast.exchange == nil
	end

	if spaceWizardExchangeCast.exchange then
		spaceWizardExchangeCast.motionDone = M.updateExchangeTargets(bf, spaceWizardExchangeCast.exchange, v1)

		if spaceWizardExchangeCast.motionDone then
			spaceWizardExchangeCast.exchange = nil
		end
	end

	if spaceWizardExchangeCast.t >= spaceWizardExchangeFrameDur * s12 and spaceWizardExchangeCast.motionDone ~= false then
		fn12(unit)
	end

	return true
end

function M.updateWorld(bf, a1)
	for i, ally in ipairs(bf and bf.allies or {}) do
		local spaceWizardLanded = ally._spaceWizardLanded

		if spaceWizardLanded then
			spaceWizardLanded.t = (tonumber(spaceWizardLanded.t) or 0) + math.max(0, tonumber(a1) or 0)

			if spaceWizardLanded.t >= s10 or not ally.alive then
				ally._spaceWizardLanded = nil
			end
		end
	end
end

function M.drawAbove(a1)
	local SpaceWizard = require("src.ui.effects").space_wizard

	if SpaceWizard.hides() then
		return SpaceWizard.drawAbove(a1, M.matches)
	end
end

function M.releaseOnDeath(self)
	if not self then
		return
	end

	local spaceWizardExchangeCast = self._spaceWizardExchangeCast

	if spaceWizardExchangeCast and spaceWizardExchangeCast.exchange then
		fn11(nil, spaceWizardExchangeCast.exchange, false, false)
	end

	self._spaceWizardExchangeCast = nil
	self._bossSkillBusy = nil
	self._bossSkillManualAnim = nil
end

M.constants = {
	FIRST_DELAY = s1,
	COOLDOWN = s2,
	FRAME_DURATION = s3,
	TRIGGER_FRAME = s4,
	LIFT_DURATION = s5,
	CROSS_DURATION = s6,
	LOWER_DURATION = s7,
	LIFT_HEIGHT = s8,
	CROSS_SWAY = s9,
	CAST_ANIMATION = s11,
	CAST_FINAL_FRAME = s12
}

return M
