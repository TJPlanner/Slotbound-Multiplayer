-- Submodule: src.game.enemy_skills.space_cavalry

local M = {}
local Stage6Rift = require("src.game.combat").stage6_rift
local s1 = 0.35
local s2 = 18
local s3 = "jump"
local s4 = 3
local s5 = 0.9

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and not unit._venomMawSwallowed and not unit.isUndyingSoul and (tonumber(unit.hp) == nil or (tonumber(unit.hp) or 0) > 0)
end

function M.matches(unit)
	if not unit then
		return false
	end

	local kind = tostring(unit.kind or "")
	local skin = tostring(unit.skin or "")

	return kind == "Space Cavalry" or kind == "우주 기병" or kind == "우주 기병 (Space Cavalry)" or skin == "Space Cavalry" or skin == "우주 기병" or skin == "우주 기병 (Space Cavalry)"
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

	unit.anim.name = s3
	unit.anim.frame = math.max(1, math.min(s4, math.floor(tonumber(a1) or 1)))
	unit.anim.t = 0
	unit.anim.reverse = nil
	unit.anim._desynced = true
end

local function clamp(val, minVal, maxVal)
	return math.max(minVal, math.min(maxVal, tonumber(val) or minVal))
end

local function fn3(a1)
	a1 = clamp(a1, 0, 1)

	if a1 < 0.5 then
		local v1 = a1 * 2

		return 0.5 * (1 - (1 - v1) * (1 - v1))
	end

	local v2 = (a1 - 0.5) * 2

	return 0.5 + 0.5 * v2 * v2
end

function M.oppositeLanePosition(bf, unit)
	local v1 = tonumber(unit and unit.x) or 0
	local v2 = tonumber(unit and unit.y) or 0
	local v3 = Stage6Rift.blockedRect(bf)

	if not v3 then
		return v1, v2, nil
	end

	local allySize32 = tonumber(bf and bf.ui and bf.ui.battle and bf.ui.battle.allySize32) or 32
	local v4 = math.max(1, allySize32 * 0.5)
	local groundTopY = tonumber(bf and bf.groundTopY) or tonumber(bf and bf.area and bf.area.y) or 0
	local groundBotY = tonumber(bf and bf.groundBotY) or (tonumber(bf and bf.area and bf.area.y) or 0) + (tonumber(bf and bf.area and bf.area.h) or 0)
	local v5 = groundTopY + v4
	local v6 = (tonumber(v3.y) or v2) - v4
	local v7 = (tonumber(v3.y) or v2) + (tonumber(v3.h) or 0) + v4
	local v8 = groundBotY - v4
	local v9 = Stage6Rift.entityLane(bf, unit, allySize32)

	if v9 == -1 then
		local v10 = math.max(0.001, v6 - v5)
		local v11 = clamp((v6 - v2) / v10, 0, 1)

		return v1, v7 + (v8 - v7) * v11, 1
	elseif v9 == 1 then
		local v12 = math.max(0.001, v8 - v7)
		local v13 = clamp((v2 - v7) / v12, 0, 1)

		return v1, v6 - (v6 - v5) * v13, -1
	end

	local v14 = (tonumber(v3.y) or v2) + (tonumber(v3.h) or 0) * 0.5

	return v1, v14 * 2 - v2, v2 <= v14 and 1 or -1
end

function M.countLivingAlliesByLane(bf)
	local v1 = {
		[-1] = 0,
		[1] = 0
	}

	for i, unit in ipairs(bf and bf.allies or {}) do
		if unit.side == "ally" and isUnitAlive(unit) then
			local v2 = Stage6Rift.entityLane(bf, unit)

			if v2 == -1 or v2 == 1 then
				v1[v2] = v1[v2] + 1
			end
		end
	end

	return v1
end

local function fn4(bf, unit, a1)
	local v1, v2, v3 = M.oppositeLanePosition(bf, unit)

	if v3 == nil or v3 == a1 then
		return false
	end

	unit._spaceCavalryGravityJump = {
		t = 0,
		startX = tonumber(unit.x) or 0,
		startY = tonumber(unit.y) or 0,
		endX = v1,
		endY = v2,
		fromLane = a1,
		toLane = v3,
		height = math.max(0, tonumber(unit.spaceCavalryGravityJumpHeight) or s2)
	}
	unit._bossSkillBusy = true
	unit._bossSkillManualAnim = true

	fn1(unit)
	fn2(unit, 1)

	return true
end

local function fn5(a1, unit)
	local spaceCavalryGravityJump = unit and unit._spaceCavalryGravityJump

	if spaceCavalryGravityJump then
		unit.x = tonumber(spaceCavalryGravityJump.endX) or unit.x
		unit.y = tonumber(spaceCavalryGravityJump.endY) or unit.y
		unit._spaceCavalryLanded = {
			t = 0,
			x = unit.x,
			y = unit.y,
			fromX = spaceCavalryGravityJump.startX,
			fromY = spaceCavalryGravityJump.startY,
			height = spaceCavalryGravityJump.height
		}

		if not spaceCavalryGravityJump.dustSpawned then
			local gSlotSpawnBossLandingDust = rawget(_G, "__slotSpawnBossLandingDust")

			if type(gSlotSpawnBossLandingDust) == "function" then
				gSlotSpawnBossLandingDust(a1, unit, spaceCavalryGravityJump.startX)
			end

			spaceCavalryGravityJump.dustSpawned = true
		end
	end

	unit._spaceCavalryGravityJump = nil
	unit._bossSkillBusy = nil
	unit._bossSkillManualAnim = nil

	if isUnitAlive(unit) and unit.anim then
		unit.anim.name = "idle"
		unit.anim.frame = 1
		unit.anim.t = 0
		unit.anim.reverse = nil
	end
end

function M.update(a1, unit, a2, a3, a4, a5)
	if not a1 or not M.matches(unit) or not isUnitAlive(unit) then
		return false
	end

	local spaceCavalryGravityJump = unit._spaceCavalryGravityJump

	if not spaceCavalryGravityJump then
		unit._bossSkillBusy = nil
		unit._bossSkillManualAnim = nil

		return false
	end

	unit._bossSkillBusy = true
	unit._bossSkillManualAnim = true

	fn1(unit)

	local v1 = math.max(0.02, tonumber(unit.spaceCavalryGravityJumpFrameDur) or s1)
	local v2 = v1 * s4

	if a5 then
		spaceCavalryGravityJump.t = (tonumber(spaceCavalryGravityJump.t) or 0) + math.max(0, tonumber(a2) or 0)
	end

	local v3 = math.min(1, (tonumber(spaceCavalryGravityJump.t) or 0) / v2)
	local v4 = fn3(v3)

	unit.x = spaceCavalryGravityJump.startX + (spaceCavalryGravityJump.endX - spaceCavalryGravityJump.startX) * v4
	unit.y = spaceCavalryGravityJump.startY + (spaceCavalryGravityJump.endY - spaceCavalryGravityJump.startY) * v4

	fn2(unit, math.min(s4, 1 + math.floor((tonumber(spaceCavalryGravityJump.t) or 0) / v1 + 1e-06)))

	if v3 >= 1 then
		fn5(a1, unit)
	end

	return true
end

function M.afterBasicAttackHit(bf, unit)
	if not bf or not M.matches(unit) or not isUnitAlive(unit) or not not unit._spaceCavalryGravityJumpChecked then
		return false
	end

	unit._spaceCavalryGravityJumpChecked = true

	local v1 = Stage6Rift.entityLane(bf, unit)

	if v1 ~= -1 and v1 ~= 1 then
		return false
	end

	local v2 = M.countLivingAlliesByLane(bf)

	if v2[-v1] >= v2[v1] then
		return false
	end

	return fn4(bf, unit, v1)
end

function M.updateWorld(bf, a1)
	for i, enemy in ipairs(bf and bf.enemies or {}) do
		local spaceCavalryLanded = enemy._spaceCavalryLanded

		if spaceCavalryLanded then
			spaceCavalryLanded.t = (tonumber(spaceCavalryLanded.t) or 0) + math.max(0, tonumber(a1) or 0)

			if spaceCavalryLanded.t >= s5 or not enemy.alive then
				enemy._spaceCavalryLanded = nil
			end
		end
	end
end

function M.releaseOnDeath(self)
	if not self then
		return
	end

	self._spaceCavalryGravityJump = nil
	self._spaceCavalryLanded = nil
	self._bossSkillBusy = nil
	self._bossSkillManualAnim = nil
end

M.constants = {
	FRAME_DURATION = s1,
	JUMP_HEIGHT = s2,
	JUMP_ANIMATION = s3,
	JUMP_FRAMES = s4
}

return M
