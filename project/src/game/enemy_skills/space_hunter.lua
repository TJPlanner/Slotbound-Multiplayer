-- Submodule: src.game.enemy_skills.space_hunter

local M = {}
local SpaceHunterGravityArrow = require("src.game.projectiles").space_hunter_gravity_arrow
local s1 = 4
local s2 = 7
local s3 = 3
local s4 = 55
local s5 = 0.12
local s6 = 6
local s7 = 0.34
local s8 = "attack2"
local s9 = 17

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

local function fn2(unit, a1)
	if not unit or not unit.anim then
		return
	end

	unit.anim.name = s8
	unit.anim.frame = math.max(1, math.min(s9, math.floor(tonumber(a1) or 1)))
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

local function fn5(unit)
	if not unit then
		return false
	end

	local role = tostring(unit.role or "")

	if role == "archer" or role == "mage" or role == "ranged" then
		return true
	end

	if unit.ranged == true or unit.isRanged == true or unit.attackType == "ranged" then
		return true
	end

	local distance = tonumber(unit.distance) or 0
	local spaceHunterGravityRange = unit._spaceHunterGravityRange

	distance = spaceHunterGravityRange and spaceHunterGravityRange.originalDistance ~= nil and tonumber(spaceHunterGravityRange.originalDistance) or distance

	return distance >= 70
end

function M.matches(unit)
	if not unit then
		return false
	end

	local kind = tostring(unit.kind or "")
	local skin = tostring(unit.skin or "")

	return kind == "Space Hunter" or kind == "우주 사냥꾼" or kind == "우주 사냥꾼 (Space Hunter)" or skin == "Space Hunter" or skin == "우주 사냥꾼" or skin == "우주 사냥꾼 (Space Hunter)"
end

function M.findTarget(bf, unit, a1)
	a1 = require("src.game.combat").wooden_watchtower.targets(unit, a1, nil, bf)

	if not bf or not isUnitAlive(unit) then
		return nil
	end

	local v1
	local v2

	for i, unit2 in ipairs(a1 or {}) do
		if unit2.side == "ally" and isUnitAlive(unit2) and fn5(unit2) and not require("src.game.unit_abilities").dimensional_duel.separated(bf, unit, unit2) then
			local v3 = fn4(bf, unit, unit2)

			if v2 == nil or v2 < v3 then
				v1 = unit2
				v2 = v3
			end
		end
	end

	return v1, v2
end

local function fn6(unit, target, spaceHunterGravityArrowCd)
	unit._spaceHunterGravityCast = {
		t = 0,
		fired = false,
		target = target
	}
	unit._spaceHunterGravityNext = unit._spaceHunterGravityClock + spaceHunterGravityArrowCd
	unit._bossSkillBusy = true
	unit._bossSkillManualAnim = true

	fn1(unit)

	unit.facing = (tonumber(target.x) or 0) >= (tonumber(unit.x) or 0) and 1 or -1

	fn2(unit, 1)
end

local function fn7(unit)
	unit._spaceHunterGravityCast = nil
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
	local spaceHunterGravityArrowCd = math.max(0.1, tonumber(unit.spaceHunterGravityArrowCd) or s2)

	unit._spaceHunterGravityClock = tonumber(unit._spaceHunterGravityClock) or 0
	unit._spaceHunterGravityNext = tonumber(unit._spaceHunterGravityNext) or math.max(0.1, tonumber(unit.spaceHunterGravityArrowFirstDelay) or s1)

	if a4 then
		unit._spaceHunterGravityClock = unit._spaceHunterGravityClock + v1
	end

	local spaceHunterGravityCast = unit._spaceHunterGravityCast

	if not spaceHunterGravityCast then
		unit._bossSkillBusy = nil
		unit._bossSkillManualAnim = nil

		if a4 and unit._spaceHunterGravityClock >= unit._spaceHunterGravityNext then
			local target = M.findTarget(bf, unit, bf.allies)

			if target then
				fn6(unit, target, spaceHunterGravityArrowCd)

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

	spaceHunterGravityCast.t = (tonumber(spaceHunterGravityCast.t) or 0) + v1

	local v2 = math.max(0.01, tonumber(unit.spaceHunterGravityArrowFrameDur) or s5)
	local v3 = math.max(1, math.min(s9, math.floor(tonumber(unit.spaceHunterGravityArrowReleaseFrame) or s6)))
	local v4 = math.min(s9, 1 + math.floor(spaceHunterGravityCast.t / v2 + 1e-06))

	if not spaceHunterGravityCast.fired and v3 <= v4 then
		v4 = v3
	end

	fn2(unit, v4)

	if v4 == v3 and not spaceHunterGravityCast.fired then
		local target2 = M.findTarget(bf, unit, bf.allies)

		if target2 then
			unit.facing = (tonumber(target2.x) or 0) >= (tonumber(unit.x) or 0) and 1 or -1

			SpaceHunterGravityArrow.spawn(bf, unit, target2)
		end

		spaceHunterGravityCast.fired = true
	end

	if spaceHunterGravityCast.t >= v2 * s9 then
		fn7(unit)
	end

	return true
end

function M.onProjectileHit(self, fx, unit)
	if not fx or not fx.spaceHunterGravityArrow or not unit or not isUnitAlive(unit) then
		return false
	end

	if require("src.game.combat").wooden_watchtower.mounted(unit) then
		return false
	end

	if self and require("src.game.unit_abilities").dimensional_duel.separated(nil, self, unit) then
		return false
	end

	local spaceHunterGravityRange = unit._spaceHunterGravityRange

	if not spaceHunterGravityRange then
		spaceHunterGravityRange = {
			originalDistance = tonumber(unit.distance)
		}
		unit._spaceHunterGravityRange = spaceHunterGravityRange
	end

	spaceHunterGravityRange.owner = self
	spaceHunterGravityRange.t = math.max(0.1, tonumber(self and self.spaceHunterGravityArrowRangeDur) or s3)
	spaceHunterGravityRange.range = math.max(1, tonumber(self and self.spaceHunterGravityArrowReducedRange) or s4)
	spaceHunterGravityRange.dur = spaceHunterGravityRange.t
	spaceHunterGravityRange.hitT = s7
	spaceHunterGravityRange.arrowVX, spaceHunterGravityRange.arrowVY = tonumber(fx.vx), tonumber(fx.vy)
	unit.distance = spaceHunterGravityRange.range

	require("src.game.combat").spitecap.onDebuff(unit, nil, "_spaceHunterGravityRange")

	return true
end

function M.updateWorld(bf, a1)
	if not bf then
		return
	end

	local v1 = math.max(0, tonumber(a1) or 0)

	for i, unit in ipairs(bf.allies or {}) do
		local spaceHunterGravityRange = unit._spaceHunterGravityRange

		if spaceHunterGravityRange then
			if isUnitAlive(unit) and (tonumber(spaceHunterGravityRange.t) or 0) > 0 then
				spaceHunterGravityRange.t = math.max(0, (tonumber(spaceHunterGravityRange.t) or 0) - v1)

				if (tonumber(spaceHunterGravityRange.hitT) or 0) > 0 then
					spaceHunterGravityRange.hitT = math.max(0, (tonumber(spaceHunterGravityRange.hitT) or 0) - v1)
				end

				if spaceHunterGravityRange.t > 0 then
					unit.distance = math.max(1, tonumber(spaceHunterGravityRange.range) or s4)
				else
					if spaceHunterGravityRange.originalDistance ~= nil then
						unit.distance = spaceHunterGravityRange.originalDistance
					end

					unit._spaceHunterGravityRange = nil
				end
			else
				if isUnitAlive(unit) and spaceHunterGravityRange.originalDistance ~= nil then
					unit.distance = spaceHunterGravityRange.originalDistance
				end

				unit._spaceHunterGravityRange = nil
			end
		end
	end
end

function M.releaseOnDeath(self)
	if not self then
		return
	end

	self._spaceHunterGravityCast = nil
	self._bossSkillBusy = nil
	self._bossSkillManualAnim = nil
end

M.constants = {
	FIRST_DELAY = s1,
	COOLDOWN = s2,
	RANGE_DURATION = s3,
	REDUCED_RANGE = s4,
	FRAME_DURATION = s5,
	RELEASE_FRAME = s6,
	IMPACT_FLASH_DURATION = s7,
	CAST_ANIMATION = s8,
	CAST_FINAL_FRAME = s9
}

return M
