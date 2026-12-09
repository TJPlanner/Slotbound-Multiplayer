-- Submodule: src.game.enemy_skills.space_assassin

local M = {}
local Stage6Rift = require("src.game.combat").stage6_rift
local SpaceAssassinShuriken = require("src.game.projectiles").space_assassin_shuriken
local s1 = 5
local s2 = 5
local s3 = 140
local s4 = 0.11
local s5 = 6
local s6 = "attack2"
local s7 = 11

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and not unit._venomMawSwallowed and not unit.isUndyingSoul and (tonumber(unit.hp) == nil or (tonumber(unit.hp) or 0) > 0)
end

local function fn1(unit)
	unit.target = nil
	unit.pendingTarget = nil
	unit.shotPending = false
	unit._meleeLoop = false
	unit._pendingGoblinHit = nil
	unit._pendingOrcHit = nil
	unit._pendingHowlHit = nil
	unit._pendingJesterPrankHit = nil
end

local function fn2(unit, a1)
	if not unit or not unit.anim then
		return
	end

	unit.anim.name = s6
	unit.anim.frame = math.max(1, math.min(s7, math.floor(tonumber(a1) or 1)))
	unit.anim.t = 0
	unit.anim.reverse = nil
	unit.anim._desynced = true
end

local function fn3(bf, unit)
	local allySize32 = tonumber(bf and bf.ui and bf.ui.battle and bf.ui.battle.allySize32) or 32

	if bf and type(bf.entityGroundPoint) == "function" then
		local v1, v2 = bf:entityGroundPoint(unit, allySize32)

		if v1 and v2 then
			return v1, v2
		end
	end

	return tonumber(unit and unit.x) or 0, tonumber(unit and unit.y) or 0
end

local function fn4(bf, unit, unit2)
	local v1, v2 = fn3(bf, unit)
	local v3, v4 = fn3(bf, unit2)
	local rangeEllipseYScale = tonumber(bf and bf.ui and bf.ui.battle and bf.ui.battle.rangeEllipseYScale) or 0.5
	local v5 = math.max(0.1, math.min(1, rangeEllipseYScale))
	local v6 = v3 - v1
	local v7 = (v4 - v2) / v5

	return v6 * v6 + v7 * v7
end

function M.matches(unit)
	if not unit then
		return false
	end

	local kind = tostring(unit.kind or "")
	local skin = tostring(unit.skin or "")

	return kind == "Space Assassin" or kind == "우주 암살자" or kind == "우주 암살자 (Space Assassin)" or skin == "Space Assassin" or skin == "우주 암살자" or skin == "우주 암살자 (Space Assassin)"
end

function M.findTarget(bf, unit, a1, spaceAssassinShurikenRange)
	a1 = require("src.game.combat").wooden_watchtower.targets(unit, a1, nil, bf)

	if not bf or not isUnitAlive(unit) then
		return nil
	end

	local v1 = Stage6Rift.entityLane(bf, unit)

	if v1 == nil then
		return nil
	end

	local v2 = math.max(1, tonumber(spaceAssassinShurikenRange) or s3)
	local v3 = v2 * v2
	local v4
	local v5

	for i, unit2 in ipairs(a1 or {}) do
		if unit2.side == "ally" and isUnitAlive(unit2) and not require("src.game.unit_abilities").dimensional_duel.separated(bf, unit, unit2) then
			local v6 = Stage6Rift.entityLane(bf, unit2)

			if v6 ~= nil and v6 ~= v1 then
				local v7 = fn4(bf, unit, unit2)

				if v7 <= v3 and (v5 == nil or v7 < v5) then
					v4 = unit2
					v5 = v7
				end
			end
		end
	end

	return v4, v5
end

local function fn5(unit, target)
	unit._spaceAssassinShurikenCast = {
		t = 0,
		fired = false,
		target = target
	}
	unit._bossSkillBusy = true
	unit._bossSkillManualAnim = true

	fn1(unit)

	unit.facing = (tonumber(target.x) or 0) >= (tonumber(unit.x) or 0) and 1 or -1

	fn2(unit, 1)
end

local function fn6(unit)
	unit._spaceAssassinShurikenCast = nil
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

function M.update(bf, unit, a1, a2, a3, a4)
	if not bf or not M.matches(unit) or not isUnitAlive(unit) then
		return false
	end

	local v1 = math.max(0, tonumber(a1) or 0)
	local spaceAssassinShurikenCd = math.max(0.1, tonumber(unit.spaceAssassinShurikenCd) or s2)
	local spaceAssassinShurikenRange = math.max(1, tonumber(unit.spaceAssassinShurikenRange) or s3)

	unit._spaceAssassinShurikenClock = tonumber(unit._spaceAssassinShurikenClock) or 0
	unit._spaceAssassinShurikenNext = tonumber(unit._spaceAssassinShurikenNext) or math.max(0.1, tonumber(unit.spaceAssassinShurikenFirstDelay) or s1)

	if a4 then
		unit._spaceAssassinShurikenClock = unit._spaceAssassinShurikenClock + v1
	end

	local spaceAssassinShurikenCast = unit._spaceAssassinShurikenCast

	if not spaceAssassinShurikenCast then
		unit._bossSkillBusy = nil
		unit._bossSkillManualAnim = nil

		if a4 and unit._spaceAssassinShurikenClock >= unit._spaceAssassinShurikenNext then
			local target = M.findTarget(bf, unit, bf.allies, spaceAssassinShurikenRange)

			if target then
				fn5(unit, target)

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

	spaceAssassinShurikenCast.t = (tonumber(spaceAssassinShurikenCast.t) or 0) + v1

	local v2 = math.max(0.01, tonumber(unit.spaceAssassinShurikenFrameDur) or s4)
	local v3 = math.max(1, math.min(s7, math.floor(tonumber(unit.spaceAssassinShurikenReleaseFrame) or s5)))
	local v4 = math.min(s7, 1 + math.floor(spaceAssassinShurikenCast.t / v2 + 1e-06))

	fn2(unit, v4)

	if v3 <= v4 and not spaceAssassinShurikenCast.fired then
		local target2 = M.findTarget(bf, unit, bf.allies, spaceAssassinShurikenRange)

		if target2 then
			unit.facing = (tonumber(target2.x) or 0) >= (tonumber(unit.x) or 0) and 1 or -1

			if SpaceAssassinShuriken.spawn(bf, unit, target2) then
				unit._spaceAssassinShurikenNext = unit._spaceAssassinShurikenClock + spaceAssassinShurikenCd
			end
		end

		spaceAssassinShurikenCast.fired = true
	end

	if spaceAssassinShurikenCast.t >= v2 * s7 then
		fn6(unit)
	end

	return true
end

function M.releaseOnDeath(self)
	if not self then
		return
	end

	self._spaceAssassinShurikenCast = nil
	self._bossSkillBusy = nil
	self._bossSkillManualAnim = nil
end

M.constants = {
	FIRST_DELAY = s1,
	COOLDOWN = s2,
	RANGE = s3,
	FRAME_DURATION = s4,
	RELEASE_FRAME = s5,
	CAST_ANIMATION = s6,
	CAST_FINAL_FRAME = s7
}

return M
