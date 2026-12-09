-- Submodule: src.game.enemy_skills.star_priestess

local M = {}
local StarPriestessHammer = require("src.game.projectiles").star_priestess_hammer
local s1 = 3
local s2 = 5
local s3 = 8
local s4 = 0.375
local s5 = 3
local s6 = "attack2"
local s7 = 8
local s8 = 0.1

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and (tonumber(unit.hp) or 1) > 0
end

local function fn1(unit)
	unit.shotPending = false
	unit.pendingTarget = nil
	unit._pendingGoblinHit = nil
	unit._pendingEnemyBasicHit = nil
end

local function fn2(unit, a1)
	if not unit.anim then
		return
	end

	unit.anim.name = s6
	unit.anim.frame = math.max(1, math.min(s7, math.floor(tonumber(a1) or 1)))
	unit.anim.t = 0
	unit.anim.reverse = nil
	unit.anim._desynced = true
end

local function fn3(unit, hammerRainCd)
	local roll = love and love.math and love.math.random or math.random

	unit._hammerRainCast = {
		nextHammer = 1,
		t = 0,
		regionOffset = roll(0, 1)
	}
	unit._hammerRainNext = unit._hammerRainClock + hammerRainCd
	unit._bossSkillBusy = true
	unit._bossSkillManualAnim = true

	fn1(unit)
	fn2(unit, 1)
end

local function fn4(unit)
	unit._hammerRainCast = nil
	unit._bossSkillBusy = nil
	unit._bossSkillManualAnim = nil

	if isUnitAlive(unit) and unit.anim then
		unit.anim.name = "idle"
		unit.anim.frame = 1
		unit.anim.t = 0
		unit.anim.reverse = nil
		unit.anim._desynced = true
	end
end

function M.matches(unit)
	if not unit then
		return false
	end

	local kind = tostring(unit.kind or "")
	local skin = tostring(unit.skin or "")

	return kind == "Star Priestess" or kind == "별의 여사제" or kind == "별의 여사제 (Star Priestess)" or skin == "Star Priestess" or skin == "별의 여사제" or skin == "별의 여사제 (Star Priestess)"
end

function M.update(bf, unit, a1, a2, a3, a4)
	if not bf or not M.matches(unit) or not isUnitAlive(unit) then
		return false
	end

	local v1 = false

	for i, unit2 in ipairs(bf.allies or {}) do
		if isUnitAlive(unit2) and not unit2.isUndyingSoul and not unit2._venomMawSwallowed and not unit2._wastelandPiperCharm and not unit2._succubusCharm then
			v1 = true

			break
		end
	end

	if not v1 then
		if unit._hammerRainCast then
			fn4(unit)
		end

		return false
	end

	local v2 = math.max(0, tonumber(a1) or 0)
	local hammerRainCd = math.max(0.1, tonumber(unit.hammerRainCd) or s2)
	local hammerRainCount = math.max(1, math.floor(tonumber(unit.hammerRainCount) or s3))
	local hammerRainSequenceDuration = math.max(0, tonumber(unit.hammerRainSequenceDuration) or s5)

	unit._hammerRainClock = tonumber(unit._hammerRainClock) or 0
	unit._hammerRainNext = tonumber(unit._hammerRainNext) or math.max(0.1, tonumber(unit.hammerRainFirstDelay) or s1)

	if a4 then
		unit._hammerRainClock = unit._hammerRainClock + v2
	end

	local hammerRainCast = unit._hammerRainCast

	if not hammerRainCast then
		unit._bossSkillBusy = nil
		unit._bossSkillManualAnim = nil

		if a4 and unit._hammerRainClock >= unit._hammerRainNext then
			fn3(unit, hammerRainCd)

			return true
		end

		return false
	end

	unit._bossSkillBusy = true
	unit._bossSkillManualAnim = true

	fn1(unit)

	if not a4 then
		return true
	end

	hammerRainCast.t = (tonumber(hammerRainCast.t) or 0) + v2

	local v3 = math.min(s7, 1 + math.floor(hammerRainCast.t / s8 + 1e-06))

	fn2(unit, v3)

	local hammerRainInterval = math.max(0.01, tonumber(unit.hammerRainInterval) or s4)

	while hammerRainCount >= hammerRainCast.nextHammer and hammerRainCast.t + 1e-06 >= hammerRainCast.nextHammer * hammerRainInterval do
		StarPriestessHammer.spawn(bf, unit, nil, hammerRainCast.nextHammer + (tonumber(hammerRainCast.regionOffset) or 0))

		hammerRainCast.nextHammer = hammerRainCast.nextHammer + 1
	end

	if math.max(hammerRainSequenceDuration, hammerRainCount * hammerRainInterval, s7 * s8) <= hammerRainCast.t then
		fn4(unit)
	end

	return true
end

function M.drawAbove(a1)
	local StarPriestess = require("src.ui.effects").star_priestess

	if StarPriestess.hides() then
		return StarPriestess.drawAbove(a1)
	end
end

function M.releaseOnDeath(self)
	if not self then
		return
	end

	self._hammerRainCast = nil
	self._bossSkillBusy = nil
	self._bossSkillManualAnim = nil
end

M.constants = {
	DAMAGE_MUL = 0.9,
	FIRST_DELAY = s1,
	COOLDOWN = s2,
	HAMMER_COUNT = s3,
	HAMMER_INTERVAL = s4,
	SEQUENCE_DURATION = s5
}

return M
