-- Submodule: src.game.enemy_skills.high_demon

local M = {}
local s1 = 5
local s2 = 35
local s3 = 2
local s4 = 38
local s5 = 0.35
local s6 = 0.08
local s7 = 14
local s8 = 7
local s9 = 2
local s10 = 4
local s11 = {
	["Rascal Imp"] = true,
	["불씨 임프 (Ember Imp)"] = true,
	["불씨 임프"] = true,
	["Ember Imp"] = true,
	Succubus = true,
	임프 = true,
	Imp = true,
	["임프 (Imp)"] = true,
	["지옥 마녀"] = true,
	["지옥 마녀 (Hell Witch)"] = true,
	["Demon Lord"] = true,
	마왕 = true,
	["마왕 (Demon Lord)"] = true,
	["발톱 악마 (Clawed Demon)"] = true,
	["발톱 악마"] = true,
	["Clawed Demon"] = true,
	["지옥 집행관 (Hell Enforcer)"] = true,
	["지옥 집행관"] = true,
	["Hell Enforcer"] = true,
	["서큐버스 (Succubus)"] = true,
	서큐버스 = true,
	["Hell Witch"] = true,
	["지옥 파수꾼 (Hell Warden)"] = true,
	["지옥 파수꾼"] = true,
	["Hell Warden"] = true,
	["상급 악마 (High Demon)"] = true,
	["상급 악마"] = true,
	["High Demon"] = true,
	["악동 임프 (Rascal Imp)"] = true,
	["악동 임프"] = true
}

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and (tonumber(unit.hp) or 0) > 0
end

local function fn1(unit, a1)
	if not unit then
		return false
	end

	return a1[tostring(unit.kind or "")] or a1[tostring(unit.skin or "")]
end

local function fn2(enemy)
	return isUnitAlive(enemy) and fn1(enemy, s11) and not enemy._tricksterCharm
end

local function fn3(unit, a1)
	if not unit or not unit.anim then
		return
	end

	unit.anim.name = "attack"
	unit.anim.frame = math.max(1, math.min(s8, math.floor(tonumber(a1) or 1)))
	unit.anim.t = 0
end

local function fn4(unit)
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

local function fn5(bf, a1, highDemonDriveRadius)
	local list = {}
	local v1 = tonumber(a1 and a1.x) or 0
	local v2 = tonumber(a1 and a1.y) or 0
	local v3 = highDemonDriveRadius * highDemonDriveRadius

	for i, enemy in ipairs(bf and bf.enemies or {}) do
		if enemy ~= a1 and fn2(enemy) and not require("src.game.unit_abilities").dimensional_duel.separated(bf, a1, enemy) then
			local v4 = (tonumber(enemy.x) or 0) - v1
			local v5 = (tonumber(enemy.y) or 0) - v2
			local distSq = v4 * v4 + v5 * v5

			if distSq <= v3 then
				list[#list + 1] = {
					unit = enemy,
					distanceSq = distSq
				}
			end
		end
	end

	table.sort(list, function(a, b)
		return a.distanceSq < b.distanceSq
	end)

	return list
end

local function fn6(bf, unit)
	local highDemonDriveRadius = math.max(1, tonumber(unit.highDemonDriveRadius) or s2)
	local highDemonDriveMaxTargets = math.max(0, math.floor(tonumber(unit.highDemonDriveMaxTargets) or s3))
	local highDemonDriveDistance = math.max(0, tonumber(unit.highDemonDriveDistance) or s4)
	local highDemonDrivePushDur = math.max(0.05, tonumber(unit.highDemonDrivePushDur) or s5)
	local v1 = 6
	local v2 = (1 - math.exp(-v1 * highDemonDrivePushDur)) / v1
	local v3 = v2 > 0 and highDemonDriveDistance / v2 or 0
	local v4 = fn5(bf, unit, highDemonDriveRadius)
	local count = 0

	for i = 1, math.min(highDemonDriveMaxTargets, #v4) do
		local unit2 = v4[i].unit
		local v5 = (tonumber(unit2.facing) or -1) >= 0 and 1 or -1

		unit2._kb = {
			t = 0,
			vy = 0,
			vx = v5 * v3,
			dur = highDemonDrivePushDur
		}
		count = count + 1
	end

	return count
end

local function fn7(unit)
	local v1 = tonumber(unit.x) or 0
	local v2 = tonumber(unit.y) or 0

	unit._highDemonDrive = {
		t = 0,
		dustSpawned = false,
		landed = false,
		airborne = false,
		groundX = v1,
		groundY = v2
	}
	unit._highDemonDriveGroundX = v1
	unit._highDemonDriveGroundY = v2
	unit._bossSkillBusy = true
	unit._bossSkillManualAnim = true

	fn4(unit)
	fn3(unit, 1)
end

local function fn8(bf, unit, highDemonDrive)
	unit.x = tonumber(highDemonDrive.groundX) or unit.x
	unit.y = tonumber(highDemonDrive.groundY) or unit.y
	unit._highDemonDriveGroundX = unit.x
	unit._highDemonDriveGroundY = unit.y
	highDemonDrive.airborne = false

	if highDemonDrive.landed then
		return
	end

	highDemonDrive.landed = true
	highDemonDrive.landingT = tonumber(highDemonDrive.t) or 0
	highDemonDrive.pushed = fn6(bf, unit)

	if not highDemonDrive.dustSpawned then
		local gSlotSpawnBossLandingDust = rawget(_G, "__slotSpawnBossLandingDust")

		if type(gSlotSpawnBossLandingDust) == "function" then
			gSlotSpawnBossLandingDust(bf, unit, highDemonDrive.groundX)
		end

		highDemonDrive.dustSpawned = true
	end

	if bf then
		bf.hitStopT = math.max(tonumber(bf.hitStopT) or 0, 0.05)
		bf.cameraShake = {
			t = 0,
			dur = 0.13,
			ampY = 1.6
		}
	end
end

local function fn9(unit)
	local highDemonDrive = unit and unit._highDemonDrive

	if highDemonDrive then
		unit.x = tonumber(highDemonDrive.groundX) or unit.x
		unit.y = tonumber(highDemonDrive.groundY) or unit.y
	end

	unit._highDemonDrive = nil
	unit._highDemonDriveGroundX = nil
	unit._highDemonDriveGroundY = nil
	unit._bossSkillBusy = nil
	unit._bossSkillManualAnim = nil

	if isUnitAlive(unit) and unit.anim then
		unit.anim.name = "idle"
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

	return kind == "High Demon" or kind == "상급 악마" or kind == "상급 악마 (High Demon)" or skin == "High Demon" or skin == "상급 악마" or skin == "상급 악마 (High Demon)"
end

function M.update(bf, unit, a1, a2, a3, a4)
	if not M.matches(unit) or not isUnitAlive(unit) then
		return false
	end

	local v1 = math.max(0, tonumber(a1) or 0)
	local highDemonDriveCd = math.max(0.1, tonumber(unit.highDemonDriveCd) or s1)

	unit._highDemonDriveClock = tonumber(unit._highDemonDriveClock) or 0
	unit._highDemonDriveNext = tonumber(unit._highDemonDriveNext) or math.max(0.1, tonumber(unit.highDemonDriveFirstDelay) or highDemonDriveCd)

	if a4 then
		unit._highDemonDriveClock = unit._highDemonDriveClock + v1
	end

	local highDemonDrive = unit._highDemonDrive

	if not highDemonDrive then
		unit._bossSkillBusy = nil
		unit._bossSkillManualAnim = nil

		if a4 and unit._highDemonDriveClock >= unit._highDemonDriveNext then
			fn7(unit)

			unit._highDemonDriveNext = unit._highDemonDriveClock + highDemonDriveCd

			return true
		end

		return false
	end

	unit._bossSkillBusy = true
	unit._bossSkillManualAnim = true

	fn4(unit)

	if not a4 then
		return true
	end

	highDemonDrive.t = (tonumber(highDemonDrive.t) or 0) + v1

	local highDemonDriveFrameDur = math.max(0.01, tonumber(unit.highDemonDriveFrameDur) or s6)
	local v2 = math.min(s8, 1 + math.floor(highDemonDrive.t / highDemonDriveFrameDur + 1e-06))
	local v3 = highDemonDriveFrameDur * (s9 - 1)
	local v4 = highDemonDriveFrameDur * (s10 - 1)

	if v3 <= highDemonDrive.t and v4 > highDemonDrive.t then
		local v5 = math.max(0, math.min(1, (highDemonDrive.t - v3) / math.max(0.01, v4 - v3)))
		local highDemonDriveJumpHeight = math.max(0, tonumber(unit.highDemonDriveJumpHeight) or s7)

		highDemonDrive.airborne = true
		unit.x = tonumber(highDemonDrive.groundX) or unit.x
		unit.y = (tonumber(highDemonDrive.groundY) or unit.y) - math.sin(v5 * math.pi) * highDemonDriveJumpHeight
	elseif v4 <= highDemonDrive.t then
		fn8(bf, unit, highDemonDrive)
	else
		unit.x = tonumber(highDemonDrive.groundX) or unit.x
		unit.y = tonumber(highDemonDrive.groundY) or unit.y
	end

	fn3(unit, v2)

	if highDemonDrive.t >= highDemonDriveFrameDur * s8 then
		fn9(unit)
	end

	return true
end

function M.releaseOnDeath(unit)
	if not unit then
		return
	end

	fn9(unit)
end

function M.drawAbove(bf)
	if not bf or not love or not love.graphics then
		return
	end

	local lg = love.graphics
	local prevR, prevG, prevB, prevA = lg.getColor()
	local prevBlend, prevAlphaMode = lg.getBlendMode()

	lg.setBlendMode("add", "alphamultiply")

	for i, unit in ipairs(bf.enemies or {}) do
		local highDemonDrive = unit._highDemonDrive

		if highDemonDrive and isUnitAlive(unit) then
			local v1 = tonumber(highDemonDrive.t) or 0
			local v2 = 0.55 + 0.35 * math.sin(v1 * 28)^2
			local v3 = math.floor((tonumber(unit.x) or 0) + 0.5)
			local v4 = math.floor((tonumber(unit.y) or 0) - 10 + 0.5)

			lg.setColor(0.5647058823529412, 0.06274509803921569, 0, v2)

			for j = 1, 4 do
				local v5 = v1 * 5 + j * math.pi * 0.5
				local v6 = 10 + 3 * math.sin(v1 * 7 + j)
				local v7 = math.floor(v3 + math.cos(v5) * v6 + 0.5)
				local v8 = math.floor(v4 + math.sin(v5) * v6 * 0.65 + 0.5)

				lg.rectangle("fill", v7 - 3, v8, 7, 1)
				lg.rectangle("fill", v7, v8 - 3, 1, 7)
				lg.setColor(1, 0.28, 0.12, v2)
				lg.points(v7, v8)
				lg.setColor(0.5647058823529412, 0.06274509803921569, 0, v2)
			end

			if highDemonDrive.landed and highDemonDrive.landingT then
				local v9 = v1 - highDemonDrive.landingT

				if v9 >= 0 and v9 <= 0.24 then
					local v10 = 7 + v9 * 70
					local v11 = 1 - v9 / 0.24
					local groundY = tonumber(highDemonDrive.groundY) or tonumber(unit.y) or 0

					lg.setColor(0.5647058823529412, 0.06274509803921569, 0, v11 * 0.75)
					lg.rectangle("fill", v3 - v10, groundY + 15, v10 * 0.7, 1)
					lg.rectangle("fill", v3 + v10 * 0.3, groundY + 15, v10 * 0.7, 1)
				end
			end
		end
	end

	lg.setBlendMode(prevBlend, prevAlphaMode)
	lg.setColor(prevR, prevG, prevB, prevA)
end

M.constants = {
	COOLDOWN = s1,
	RADIUS = s2,
	MAX_TARGETS = s3,
	PUSH_DISTANCE = s4,
	PUSH_DURATION = s5,
	FRAME_DURATION = s6,
	JUMP_HEIGHT = s7,
	TAKEOFF_FRAME = s9,
	LANDING_FRAME = s10
}

return M
