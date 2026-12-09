-- Submodule: src.game.enemy_skills.hell_warden

local M = {}
local s1 = 3
local s2 = 6
local s3 = 0.8
local s4 = 0.08
local s5 = 0.18
local s6 = 0.3
local s7 = "attack2"
local s8 = 5
local s9 = 7

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and (tonumber(unit.hp) or 0) > 0
end

local function fn1(unit, a1)
	if not unit or not unit.anim then
		return
	end

	unit.anim.name = s7
	unit.anim.frame = math.max(1, math.min(s9, math.floor(tonumber(a1) or 1)))
	unit.anim.t = 0
end

local function fn2(unit)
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
end

local function fn3(bf, ally)
	local DimensionalDuel = require("src.game.unit_abilities").dimensional_duel

	for i, hellWardenBlackout in ipairs(bf._hellWardenBlackouts or {}) do
		if isUnitAlive(hellWardenBlackout.owner) and (tonumber(hellWardenBlackout.t) or 0) > 0 and not DimensionalDuel.separated(bf, hellWardenBlackout.owner, ally) then
			return true
		end
	end

	return false
end

local function fn4(bf)
	if not bf then
		return
	end

	local v1 = (tonumber(bf._hellWardenBlackoutT) or 0) > 0

	for i, ally in ipairs(bf.allies or {}) do
		local v2 = v1 and fn3(bf, ally)

		if v2 and not ally._hellWardenBlackoutBlocked then
			require("src.game.combat").spitecap.onDebuff(ally, bf, "_hellWardenBlackoutBlocked")
		end

		ally._hellWardenBlackoutBlocked = v2 or nil
	end
end

local function fn5(bf)
	if not bf then
		return
	end

	local v1 = 0

	for i, hellWardenBlackout in ipairs(bf._hellWardenBlackouts or {}) do
		if isUnitAlive(hellWardenBlackout.owner) then
			v1 = math.max(v1, tonumber(hellWardenBlackout.t) or 0)
		end
	end

	bf._hellWardenBlackoutT = v1 > 0 and v1 or nil

	fn4(bf)
end

local function fn6(bf, owner)
	if not bf or not isUnitAlive(owner) then
		return false
	end

	local hellWardenBlackoutDur = math.max(0.05, tonumber(owner.hellWardenBlackoutDur) or s3)

	bf._hellWardenBlackouts = bf._hellWardenBlackouts or {}

	for i = #bf._hellWardenBlackouts, 1, -1 do
		if bf._hellWardenBlackouts[i].owner == owner then
			table.remove(bf._hellWardenBlackouts, i)
		end
	end

	bf._hellWardenBlackouts[#bf._hellWardenBlackouts + 1] = {
		fresh = true,
		owner = owner,
		t = hellWardenBlackoutDur
	}
	bf._hellWardenBlackoutT = math.max(tonumber(bf._hellWardenBlackoutT) or 0, hellWardenBlackoutDur)
	owner._hellWardenBlackoutBattlefield = bf

	fn4(bf)

	return true
end

local function fn7(bf, unit)
	unit._hellWardenBlackoutCast = {
		t = 0,
		blackoutApplied = false
	}
	unit._bossSkillBusy = true
	unit._bossSkillManualAnim = true

	fn2(unit)
	fn1(unit, 1)
end

local function fn8(unit)
	unit._hellWardenBlackoutCast = nil
	unit._bossSkillBusy = nil
	unit._bossSkillManualAnim = nil

	if isUnitAlive(unit) and unit.anim then
		unit.anim.name = "walk"
		unit.anim.frame = 1
		unit.anim.t = 0
	end
end

function M.matches(unit)
	if not unit then
		return false
	end

	local kind = tostring(unit.kind or "")
	local skin = tostring(unit.skin or "")

	return kind == "Hell Warden" or kind == "지옥 파수꾼" or kind == "지옥 파수꾼 (Hell Warden)" or skin == "Hell Warden" or skin == "지옥 파수꾼" or skin == "지옥 파수꾼 (Hell Warden)"
end

function M.update(bf, unit, a1, a2, a3, a4)
	if not M.matches(unit) or not isUnitAlive(unit) then
		return false
	end

	local v1 = math.max(0, tonumber(a1) or 0)
	local hellWardenBlackoutCd = math.max(0.1, tonumber(unit.hellWardenBlackoutCd) or s2)

	unit._hellWardenBlackoutClock = tonumber(unit._hellWardenBlackoutClock) or 0
	unit._hellWardenBlackoutNext = tonumber(unit._hellWardenBlackoutNext) or math.max(0.1, tonumber(unit.hellWardenBlackoutFirstDelay) or s1)

	if a4 then
		unit._hellWardenBlackoutClock = unit._hellWardenBlackoutClock + v1
	end

	local hellWardenBlackoutCast = unit._hellWardenBlackoutCast

	if not hellWardenBlackoutCast then
		unit._bossSkillBusy = nil
		unit._bossSkillManualAnim = nil

		if a4 and unit._hellWardenBlackoutClock >= unit._hellWardenBlackoutNext then
			fn7(bf, unit)

			unit._hellWardenBlackoutNext = unit._hellWardenBlackoutClock + hellWardenBlackoutCd

			return true
		end

		return false
	end

	unit._bossSkillBusy = true
	unit._bossSkillManualAnim = true

	fn2(unit)

	if not a4 then
		return true
	end

	hellWardenBlackoutCast.t = (tonumber(hellWardenBlackoutCast.t) or 0) + v1

	local hellWardenBlackoutFrameDur = math.max(0.01, tonumber(unit.hellWardenBlackoutFrameDur) or s4)
	local v2 = math.min(s9, 1 + math.floor(hellWardenBlackoutCast.t / hellWardenBlackoutFrameDur + 1e-06))

	fn1(unit, v2)

	if v2 >= s8 and not hellWardenBlackoutCast.blackoutApplied then
		hellWardenBlackoutCast.blackoutApplied = fn6(bf, unit)
	end

	if hellWardenBlackoutCast.t >= hellWardenBlackoutFrameDur * s9 then
		fn8(unit)
	end

	return true
end

function M.updateWorld(bf, a1)
	if not bf then
		return
	end

	local v1 = math.max(0, tonumber(a1) or 0)
	local hellWardenBlackouts = bf._hellWardenBlackouts or {}
	local list = {}

	for i, hellWardenBlackout in ipairs(hellWardenBlackouts) do
		if isUnitAlive(hellWardenBlackout.owner) and (tonumber(hellWardenBlackout.t) or 0) > 0 then
			if not hellWardenBlackout.fresh then
				hellWardenBlackout.t = math.max(0, (tonumber(hellWardenBlackout.t) or 0) - v1)
			else
				hellWardenBlackout.fresh = nil
			end

			if hellWardenBlackout.t > 0 then
				list[#list + 1] = hellWardenBlackout
			end
		end
	end

	bf._hellWardenBlackouts = list

	fn5(bf)

	local v2 = (tonumber(bf._hellWardenBlackoutT) or 0) > 0 and 1 or 0
	local hellWardenBlackoutBlend = math.max(0, math.min(1, tonumber(bf._hellWardenBlackoutBlend) or 0))

	if hellWardenBlackoutBlend < v2 then
		hellWardenBlackoutBlend = math.min(v2, hellWardenBlackoutBlend + v1 / s5)
	elseif v2 < hellWardenBlackoutBlend then
		hellWardenBlackoutBlend = math.max(v2, hellWardenBlackoutBlend - v1 / s6)
	end

	bf._hellWardenBlackoutBlend = hellWardenBlackoutBlend > 0 and hellWardenBlackoutBlend or nil
end

function M.releaseOnDeath(unit)
	if not unit then
		return
	end

	fn8(unit)

	local bf = unit._hellWardenBlackoutBattlefield

	if bf then
		local list = {}

		for i, hellWardenBlackout in ipairs(bf._hellWardenBlackouts or {}) do
			if hellWardenBlackout.owner ~= unit and isUnitAlive(hellWardenBlackout.owner) and (tonumber(hellWardenBlackout.t) or 0) > 0 then
				list[#list + 1] = hellWardenBlackout
			end
		end

		bf._hellWardenBlackouts = list

		fn5(bf)
	end

	unit._hellWardenBlackoutBattlefield = nil
end

M.constants = {
	FIRST_DELAY = s1,
	COOLDOWN = s2,
	BLACKOUT_DURATION = s3,
	FRAME_DURATION = s4,
	FADE_IN_DURATION = s5,
	FADE_OUT_DURATION = s6,
	CAST_ANIMATION = s7,
	CAST_TRIGGER_FRAME = s8,
	CAST_FINAL_FRAME = s9
}

return M
