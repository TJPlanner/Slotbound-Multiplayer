-- Submodule: src.game.combat.stage6_rift

local M = {}
local s1 = 191
local s2 = 130
local s3 = 101
local s4 = 108
local s5
local s6 = {
	["Orc Berserker"] = true,
	["Orc Axe Raider"] = true,
	["Cave Basilisk"] = true,
	["Venom Maw"] = true,
	["Hell Witch"] = true,
	Succubus = true,
	["Orc Arch Shaman"] = true,
	["Eye Warlock"] = true,
	Beholder = true,
	["Razorscale Elder"] = true,
	["Dragonkin Shaman"] = true,
	["Lizard Shaman"] = true,
	["Cackle Shaman"] = true,
	["Rascal Imp"] = true,
	["Ember Imp"] = true,
	["Gnoll Archer"] = true,
	Gazer = true,
	Observer = true,
	Firebreather = true,
	["Lizard Hunter"] = true
}

local function fn1(snapshot)
	if (snapshot and snapshot.stage) == 6 then
		return 6
	end

	return math.max(1, math.floor(tonumber(snapshot and (snapshot.stage or snapshot.currentStage or snapshot.selectedStage) or 1) or 1))
end

local function fn2(unit)
	if not unit then
		return false
	end

	if unit.flying == true or unit.isFlying == true or unit.airborne == true or unit._airborne == true then
		return true
	end

	if unit._marshDriveAir or unit._greatswordRiderMarshLeap or unit._spaceCavalryGravityJump or unit._spaceWizardExchangeMotion then
		return true
	end

	local highDemonDrive = unit._highDemonDrive

	if highDemonDrive and highDemonDrive.airborne then
		return true
	end

	local clawedDemonLeap = unit._clawedDemonLeap

	if clawedDemonLeap and clawedDemonLeap.phase == "flight" then
		return true
	end

	local hellEnforcerExecution = unit._hellEnforcerExecution

	return hellEnforcerExecution and hellEnforcerExecution.phase == "leap" or false
end

local function fn3()
	if s5 then
		return s5
	end

	local v1 = s1
	local height = s2
	local v2 = {}
	local v3 = {}
	local v4 = {}

	for i = s3, s4 - 1 do
		for j = 0, v1 - 1 do
			v2[i * v1 + j + 1] = true
		end
	end

	for k = 1, v1 do
		v3[k] = s3
		v4[k] = s4 - 1
	end

	s5 = {
		width = v1,
		height = height,
		opaque = v2,
		columnMin = v3,
		columnMax = v4
	}

	return s5
end

local function fn4(a1, rect, a2, a3)
	if not a1 or not rect or not tonumber(rect.w) or not tonumber(rect.h) or rect.w <= 0 or rect.h <= 0 then
		return nil, nil
	end

	return ((tonumber(a2) or 0) - (tonumber(rect.x) or 0)) * a1.width / rect.w, ((tonumber(a3) or 0) - (tonumber(rect.y) or 0)) * a1.height / rect.h
end

local function fn5(a1, a2, a3)
	local width = math.max(0, math.min(a1.width - 1, math.floor(tonumber(a2) or 0)))
	local v1 = math.floor(tonumber(a3) or -1)

	if v1 < 0 or v1 >= a1.height then
		return false
	end

	return a1.opaque[v1 * a1.width + width + 1] == true
end

local function fn6(a1, area, a2, a3)
	local v1, v2 = fn4(a1, area, a2, a3)

	if not v1 then
		return false
	end

	return fn5(a1, v1, v2)
end

local function fn7(a1, area, a2, a3, a4, a5)
	local v1, v2 = fn4(a1, area, a2, a3)
	local v3, v4 = fn4(a1, area, a4, a5)

	if not v1 or not v3 then
		return false, 1
	end

	local v5 = math.max(math.abs(v3 - v1), math.abs(v4 - v2))
	local v6 = math.max(1, math.ceil(v5 * 2))
	local v7 = 0

	for i = 1, v6 do
		local v8 = i / v6
		local v9 = a2 + (a4 - a2) * v8
		local v10 = a3 + (a5 - a3) * v8

		if fn6(a1, area, v9, v10) then
			return true, v7
		end

		v7 = v8
	end

	return false, 1
end

local function fn8(a1)
	a1._stage6RiftSafeX = nil
	a1._stage6RiftSafeY = nil
	a1._stage6RiftSlideSign = nil
end

local function fn9(bf, unit, a1)
	local v1 = tonumber(unit.x) or 0
	local v2 = tonumber(unit.y) or 0
	local entityMarshFootPoint = bf.entityMarshFootPoint or bf.entityFootPoint

	if type(entityMarshFootPoint) ~= "function" then
		return 0, 0
	end

	local v3, v4 = entityMarshFootPoint(bf, unit, a1)

	return (tonumber(v3) or v1) - v1, (tonumber(v4) or v2) - v2
end

local function fn10(a1, a2, a3)
	local width = math.max(0, math.min(a1.width - 1, math.floor(tonumber(a2) or 0)))
	local height = math.max(0, math.min(a1.height - 1, math.floor(tonumber(a3) or 0)))
	local v1
	local v2
	local v3

	for i = 0, a1.height - 1 do
		for j = 0, a1.width - 1 do
			if not fn5(a1, j, i) then
				local v4 = j - width
				local v5 = i - height
				local distSq = v4 * v4 + v5 * v5

				if v3 == nil or distSq < v3 then
					v1, v2, v3 = j, i, distSq
				end
			end
		end
	end

	return v1, v2
end

local function fn11(unit, a1, rect, a2, a3, a4, a5, a6)
	if not a6 or not (a6 < 0) and not (a6 >= a1.width) then
		unit.x = (tonumber(rect.x) or 0) + (a2 + 0.5) * rect.w / a1.width - a4
	end

	unit.y = (tonumber(rect.y) or 0) + (a3 + 0.5) * rect.h / a1.height - a5
end

function M.blocksWorldPoint(bf, a1, a2)
	if fn1(bf) ~= 6 then
		return false
	end

	local v1 = fn3(bf)
	local area = bf and bf.area

	return v1 and area and fn6(v1, area, a1, a2) or false
end

function M.blockedRect(bf, a1)
	if fn1(bf) ~= 6 then
		return nil
	end

	local v1 = a1 or bf and bf.area

	if not v1 or not tonumber(v1.w) or not tonumber(v1.h) or not (v1.w > 0) or not (v1.h > 0) then
		return nil
	end

	return {
		x = tonumber(v1.x) or 0,
		y = (tonumber(v1.y) or 0) + v1.h * s3 / s2,
		w = v1.w,
		h = v1.h * (s4 - s3) / s2
	}
end

local function fn12(a1, area, a2, a3)
	local v1, v2 = fn4(a1, area, a2, a3)

	if not v1 then
		return nil
	end

	local width = math.max(0, math.min(a1.width - 1, math.floor(v1)))
	local columnMin = a1.columnMin[width + 1]
	local columnMax = a1.columnMax[width + 1]

	if columnMin == nil then
		for i = 1, a1.width - 1 do
			local v3 = width - i
			local v4 = width + i

			if v3 >= 0 and a1.columnMin[v3 + 1] ~= nil then
				columnMin, columnMax = a1.columnMin[v3 + 1], a1.columnMax[v3 + 1]

				break
			end

			if v4 < a1.width and a1.columnMin[v4 + 1] ~= nil then
				columnMin, columnMax = a1.columnMin[v4 + 1], a1.columnMax[v4 + 1]

				break
			end
		end
	end

	if columnMin == nil then
		return nil
	end

	return v2 <= (columnMin + columnMax + 1) * 0.5 and -1 or 1
end

local function fn13(unit)
	if not unit then
		return false
	end

	if unit.ranged == true or unit.isRanged == true or unit.attackType == "ranged" then
		return true
	end

	local role = tostring(unit.role or "")

	if role == "archer" or role == "mage" then
		return true
	end

	if s6[tostring(unit.kind or "")] or s6[tostring(unit.skin or "")] then
		return true
	end

	return (tonumber(unit.distance) or 0) >= 70
end

function M.entityLane(bf, unit, a1)
	if fn1(bf) ~= 6 or not unit then
		return nil
	end

	local v1 = fn3(bf)
	local area = bf and bf.area

	if not v1 or not area then
		return nil
	end

	local geoEpoch = bf._geoEpoch
	local laneMemo = geoEpoch and unit._laneMemo

	if laneMemo and laneMemo.epoch == geoEpoch and laneMemo.x == unit.x and laneMemo.y == unit.y and laneMemo.size == a1 and laneMemo.kind == unit.kind and laneMemo.side == unit.side and laneMemo.area == area then
		return laneMemo.lane
	end

	local v2, v3 = fn9(bf, unit, a1)
	local v4 = fn12(v1, area, (tonumber(unit.x) or 0) + v2, (tonumber(unit.y) or 0) + v3)

	if geoEpoch then
		laneMemo = laneMemo or {}
		unit._laneMemo = laneMemo
		laneMemo.epoch, laneMemo.x, laneMemo.y, laneMemo.size = geoEpoch, unit.x, unit.y, a1
		laneMemo.kind, laneMemo.side, laneMemo.area, laneMemo.lane = unit.kind, unit.side, area, v4
	end

	return v4
end

function M.bodyLane(bf, unit)
	if fn1(bf) ~= 6 or not unit or unit._stage6CrossLane == true or unit.riftCenterLane or unit.starJudgeProjectile or fn2(unit) then
		return nil
	end

	return M.entityLane(bf, unit)
end

function M.acrossRift(bf, unit, unit2)
	local v1 = M.bodyLane(bf, unit)

	if v1 == nil then
		return false
	end

	local v2 = M.bodyLane(bf, unit2)

	return v2 ~= nil and v1 ~= v2
end

function M.staysOnBank(bf, unit, a1, a2)
	local v1 = M.bodyLane(bf, unit)

	if v1 == nil then
		return true
	end

	local v2 = fn3(bf)
	local area = bf and bf.area

	if not v2 or not area then
		return true
	end

	local v3, v4 = fn9(bf, unit)
	local v5 = (tonumber(a1) or 0) + v3
	local v6 = (tonumber(a2) or 0) + v4

	return not fn6(v2, area, v5, v6) and fn12(v2, area, v5, v6) == v1
end

local function fn14(a1, a2, a3, a4)
	for i, item in ipairs(a3 or {}) do
		local v1 = item and item[1]
		local v2 = math.max(0, math.floor(tonumber(item and item[2]) or 0))

		for j = 1, v2 do
			a1[#a1 + 1] = v1
			a2[#a2 + 1] = a4
		end
	end
end

function M.makeWaveLayout(a1, a2, a3)
	local v1 = {}
	local v2 = {}
	local v3 = a3 and "lower" or "upper"
	local v4 = a3 and "upper" or "lower"

	fn14(v1, v2, a1, v3)
	fn14(v1, v2, a2, v4)

	v1._stage6Lanes = v2
	v1._stage6Mirrored = a3 == true

	return v1
end

function M.forceWaveLayoutLane(self, a1)
	if type(self) ~= "table" or a1 ~= "upper" and a1 ~= "lower" then
		return self
	end

	self._stage6Lanes = self._stage6Lanes or {}

	for i = 1, #self do
		self._stage6Lanes[i] = a1
	end

	return self
end

function M.majorityPlayerLane(bf)
	if fn1(bf) ~= 6 then
		return nil, 0, 0, 0
	end

	local allies = bf and bf.allies or nil
	local v1 = allies and #allies > 0 and allies or bf and bf.rosterUnits or {}
	local count = 0
	local count2 = 0

	for i, unit in ipairs(v1) do
		local sym = unit and unit.sym
		local isShadowMinion = unit and (unit.isShadowMinion == true or type(sym) == "string" and sym:find("ENEMY_", 1, true) == 1)

		if unit and unit.dying ~= true and unit.alive ~= false and (tonumber(unit.hp) or 1) > 0 and not isShadowMinion then
			local v2 = M.entityLane(bf, unit)

			if v2 == -1 then
				count = count + 1
			elseif v2 == 1 then
				count2 = count2 + 1
			end
		end
	end

	local v3 = count + count2

	if count2 < count then
		return "upper", v3, count, count2
	elseif count < count2 then
		return "lower", v3, count, count2
	end

	return nil, v3, count, count2
end

function M.placeEntityInLane(bf, unit, a1, a2, a3, a4)
	if fn1(bf) ~= 6 or not unit then
		return false
	end

	if a1 ~= "upper" and a1 ~= "lower" and a1 ~= "center" then
		return false
	end

	local v1 = fn3(bf)
	local area = bf and bf.area

	if not v1 or not area then
		return false
	end

	local v2, v3 = fn9(bf, unit, a2)
	local v4 = (tonumber(area.y) or 0) + area.h * s3 / v1.height
	local v5 = (tonumber(area.y) or 0) + area.h * s4 / v1.height
	local v6 = tonumber(a3) or tonumber(area.y) or 0
	local v7 = tonumber(a4) or (tonumber(area.y) or 0) + area.h

	if a1 ~= "center" then
		local v8 = v6
		local v9 = v7

		if a1 ~= "upper" then
			v8 = math.max(v8, v5 - v3 + 1)
		else
			v9 = math.min(v9, v4 - v3 - 1)
		end

		if not (v9 < v8) then
			local roll = 0.2 + ((love and love.math and love.math.random or math.random)() or 0.5) * 0.6

			unit.y = v8 + (v9 - v8) * roll
		else
			unit.y = math.max(v6, math.min(v7, (v8 + v9) * 0.5))
		end

		unit._stage6CrossLane = nil
	else
		local v10 = (v4 + v5) * 0.5

		if unit.starJudgeProjectile or unit.riftCenterLane then
			v10 = math.min(v10 + 2, v5)
		end

		unit.y = v10 - v3
		unit._stage6CrossLane = true
	end

	unit._stage6WaveLane = a1

	if unit.baseY ~= nil then
		unit.baseY = unit.y
	end

	return true
end

function M.hoverLift(self, a1)
	local hoverHeight = tonumber(self and self.hoverHeight) or 0

	if hoverHeight <= 0 then
		return 0
	end

	local hoverBobAmplitude = math.max(0, math.min(hoverHeight, tonumber(self.hoverBobAmplitude) or 0))
	local hoverBobSpeed = math.max(0, tonumber(self.hoverBobSpeed) or 2.4)
	local v1 = hoverHeight + hoverBobAmplitude * math.sin((tonumber(self.spawnT) or 0) * hoverBobSpeed)

	if a1 then
		return math.floor(v1 * a1 + 0.5)
	end

	return v1
end

function M.enforceCenterLane(bf, unit, a1)
	if not bf or not unit or not unit.starJudgeProjectile and not unit.riftCenterLane or fn1(bf) ~= 6 then
		return false
	end

	if not M.placeEntityInLane(bf, unit, "center", a1) then
		return false
	end

	if unit._kb then
		unit._kb.vy = 0
	end

	return true
end

local function isUnitAlive(unit)
	return unit and unit.isCrystalGuardWall == true and unit.alive == true and unit.dying ~= true and (tonumber(unit.hp) or 0) > 0
end

function M.findProtectingCrystalWall(bf, unit)
	if fn1(bf) ~= 6 or not unit or unit.side ~= "enemy" or unit.isCrystalGuardWall == true then
		return nil
	end

	local v1 = M.entityLane(bf, unit)

	if v1 == nil then
		return nil
	end

	local v2
	local v3

	for i, unit2 in ipairs(bf and bf.enemies or {}) do
		if isUnitAlive(unit2) and M.entityLane(bf, unit2) == v1 and not require("src.game.unit_abilities").dimensional_duel.separated(bf, unit2, unit) then
			local v4 = (tonumber(unit2._crystalGuardFrontDirection) or -1) >= 0 and 1 or -1

			if unit == unit2._crystalGuardOwner or ((tonumber(unit.x) or 0) - (tonumber(unit2.x) or 0)) * v4 <= -2 then
				local v5 = math.abs((tonumber(unit.x) or 0) - (tonumber(unit2.x) or 0))

				if v3 == nil or v5 < v3 then
					v2, v3 = unit2, v5
				end
			end
		end
	end

	return v2
end

function M.targetAllowed(bf, unit, target)
	if not require("src.game.combat").enemy_entry.canBeTargeted(bf, target) then
		return false
	end

	if target and target._starJudgeScaleAirborne and not require("src.game.enemy_skills").star_judge.canBeTargeted(target, unit) then
		return false
	end

	if unit and target and (unit._dimensionalDuel or target._dimensionalDuel or unit._skyborne or target._skyborne) and require("src.game.unit_abilities").dimensional_duel.separated(bf, unit, target) then
		return false
	end

	if fn1(bf) ~= 6 or not unit or not target then
		return true
	end

	if unit.side == "ally" and target.side == "enemy" and M.findProtectingCrystalWall(bf, target) then
		return false
	end

	if unit._stage6CrossLane == true or target._stage6CrossLane == true then
		return true
	end

	if unit.side == "enemy" and target.side == "ally" then
		local v1 = M.entityLane(bf, unit)
		local v2 = M.entityLane(bf, target)

		return v1 == nil or v2 == nil or v1 == v2
	end

	if fn2(unit) or fn13(unit) then
		return true
	end

	local v3 = M.entityLane(bf, unit)
	local v4 = M.entityLane(bf, target)

	return v3 == nil or v4 == nil or v3 == v4
end

function M.clampGroundPointToLane(bf, a1, a2, a3)
	local area = bf and bf.area

	if fn1(bf) ~= 6 or not a1 or not area or not tonumber(area.h) or not (area.h > 0) then
		return a2, a3
	end

	local v1 = a1 < 0 and s3 - 0.5 or s4 + 0.5
	local v2 = (tonumber(area.y) or 0) + v1 * area.h / s2

	return a2, a1 < 0 and math.min(a3, v2) or math.max(a3, v2)
end

function M.clampDestinationToLane(bf, unit, a1, a2, a3)
	if fn1(bf) ~= 6 or not unit or unit._stage6CrossLane == true then
		return a1, a2
	end

	local v1 = M.entityLane(bf, unit, a3)
	local area = bf and bf.area

	if not v1 or not area or not tonumber(area.h) or not (area.h > 0) then
		return a1, a2
	end

	local v2, v3 = fn9(bf, unit, a3)
	local v4 = v1 < 0 and s3 - 0.5 or s4 + 0.5
	local v5 = (tonumber(area.y) or 0) + v4 * area.h / s2 - v3

	return a1, v1 < 0 and math.min(a2, v5) or math.max(a2, v5)
end

function M.adjustRangedChaseVector(bf, unit, unit2, a1, a2, a3)
	local v1 = tonumber(a1) or 0
	local v2 = tonumber(a2) or 0

	if unit and (unit.starJudgeProjectile or unit.riftCenterLane) and fn1(bf) == 6 then
		return v1, 0
	end

	if a3 ~= true or fn1(bf) ~= 6 or not unit or not unit2 or fn2(unit) or unit._stage6CrossLane == true then
		return v1, v2
	end

	local v3 = M.entityLane(bf, unit)
	local v4 = M.entityLane(bf, unit2)

	if v3 ~= nil and v4 ~= nil and (v3 ~= v4 or unit2._stage6CrossLane == true) then
		local area = bf and bf.area
		local v5 = fn3(bf)

		if area and v5 and tonumber(area.h) and area.h > 0 then
			local v6, v7 = fn9(bf, unit)
			local v8 = v3 < 0 and s3 - 0.5 or s4 + 0.5
			local v9 = (tonumber(area.y) or 0) + v8 * area.h / v5.height - v7

			return v1, v9 - (tonumber(unit.y) or 0)
		end
	end

	return v1, v2
end

function M.entityStandingOnRift(bf, unit, a1)
	if fn1(bf) ~= 6 or not unit or fn2(unit) or unit._stage6CrossLane == true then
		return false
	end

	local v1 = fn3(bf)
	local area = bf and bf.area

	if not v1 or not area then
		return false
	end

	local v2, v3 = fn9(bf, unit, a1)

	return fn6(v1, area, (tonumber(unit.x) or 0) + v2, (tonumber(unit.y) or 0) + v3)
end

function M.resolvePlacement(bf, unit, a1)
	if not M.entityStandingOnRift(bf, unit, a1) then
		return false
	end

	local v1 = fn3(bf)
	local area = bf.area
	local v2, v3 = fn9(bf, unit, a1)
	local stage6RiftPlacementSafeX = tonumber(unit._stage6RiftPlacementSafeX)
	local stage6RiftPlacementSafeY = tonumber(unit._stage6RiftPlacementSafeY)

	if stage6RiftPlacementSafeX and stage6RiftPlacementSafeY and not fn6(v1, area, stage6RiftPlacementSafeX + v2, stage6RiftPlacementSafeY + v3) then
		unit.x, unit.y = stage6RiftPlacementSafeX, stage6RiftPlacementSafeY
	else
		local v4, v5 = fn4(v1, area, (tonumber(unit.x) or 0) + v2, (tonumber(unit.y) or 0) + v3)
		local v6, v7 = fn10(v1, v4, v5)

		if v6 then
			fn11(unit, v1, area, v6, v7, v2, v3, v4)
		end
	end

	return true
end

function M.resolveSpawn(bf, unit, a1)
	if M.enforceCenterLane(bf, unit, a1) then
		return true
	end

	if fn1(bf) ~= 6 or not unit or fn2(unit) then
		return false
	end

	local placement = M.resolvePlacement(bf, unit, a1)
	local v1 = tonumber(unit.x) or 0
	local v2 = tonumber(unit.y) or 0

	unit._stage6RiftSafeX = v1
	unit._stage6RiftSafeY = v2
	unit._stage6RiftPlacementSafeX = v1
	unit._stage6RiftPlacementSafeY = v2

	if unit.baseX ~= nil then
		unit.baseX = v1
	end

	if unit.baseY ~= nil then
		unit.baseY = v2
	end

	return placement
end

function M.resolveEntity(bf, unit, a1)
	if not bf or not unit then
		return false
	end

	if M.enforceCenterLane(bf, unit, a1) then
		return true
	end

	if fn1(bf) ~= 6 or fn2(unit) then
		fn8(unit)

		return false
	end

	if unit._stage6CrossLane == true then
		unit._stage6RiftSafeX = tonumber(unit.x) or 0
		unit._stage6RiftSafeY = tonumber(unit.y) or 0

		return false
	end

	local v1 = fn3(bf)
	local area = bf.area

	if not v1 or not area or not area.w or not area.h or not (area.w > 0) or not (area.h > 0) then
		fn8(unit)

		return false
	end

	local v2 = tonumber(unit.x) or 0
	local v3 = tonumber(unit.y) or 0
	local stage6RiftSafeX = tonumber(unit._stage6RiftSafeX) or v2
	local stage6RiftSafeY = tonumber(unit._stage6RiftSafeY) or v3
	local v4, v5 = fn9(bf, unit, a1)
	local v6 = stage6RiftSafeX + v4
	local v7 = stage6RiftSafeY + v5
	local v8 = v2 + v4
	local v9 = v3 + v5
	local v10 = false

	if fn6(v1, area, v6, v7) then
		local v11, v12 = fn4(v1, area, v8, v9)
		local v13, v14 = fn10(v1, v11, v12)

		if v13 then
			fn11(unit, v1, area, v13, v14, v4, v5, v11)

			v10 = true
		end
	else
		local v15, v16 = fn7(v1, area, v6, v7, v8, v9)

		if not v15 then
			unit._stage6RiftSlideSign = nil
		else
			v10 = true

			local v17 = v2 - stage6RiftSafeX
			local v18 = v3 - stage6RiftSafeY
			local v19
			local v20
			local v21

			if not fn7(v1, area, v6, v7, v2 + v4, v7) and math.abs(v17) > 0.0001 then
				v19, v20 = v2, stage6RiftSafeY
				v21 = v17 * v17
			end

			local v22 = fn7(v1, area, v6, v7, v6, v3 + v5)
			local v23 = v18 * v18

			if not v22 and math.abs(v18) > 0.0001 and (v21 == nil or v21 < v23) then
				v19, v20 = stage6RiftSafeX, v3
				v21 = v23
			end

			if v21 == nil and math.abs(v17) > 0.0001 then
				local dist = math.sqrt(v17 * v17 + v18 * v18)

				if dist > 0.0001 then
					local stage6RiftSlideSign = tonumber(unit._stage6RiftSlideSign)

					if stage6RiftSlideSign ~= -1 and stage6RiftSlideSign ~= 1 then
						stage6RiftSlideSign = math.floor((stage6RiftSafeX + stage6RiftSafeY) * 10) % 2 == 0 and -1 or 1
					end

					local v24 = -v18 / dist
					local v25 = v17 / dist

					for i = 1, 2 do
						local v26 = i == 1 and stage6RiftSlideSign or -stage6RiftSlideSign
						local v27 = stage6RiftSafeX + v24 * dist * v26
						local v28 = stage6RiftSafeY + v25 * dist * v26

						if not fn7(v1, area, v6, v7, v27 + v4, v28 + v5) then
							v19, v20 = v27, v28
							unit._stage6RiftSlideSign = v26

							break
						end
					end
				end
			end

			if v19 then
				unit.x, unit.y = v19, v20
			else
				unit.x = stage6RiftSafeX + v17 * v16
				unit.y = stage6RiftSafeY + v18 * v16
			end
		end
	end

	if v10 then
		unit._kb = nil
		unit._posLerp = nil
	end

	unit._stage6RiftSafeX = tonumber(unit.x) or v2
	unit._stage6RiftSafeY = tonumber(unit.y) or v3

	return v10
end

function M.resolveAll(bf, a1, a2)
	if not bf then
		return 0
	end

	if fn1(bf) ~= 6 then
		for i, ally in ipairs(bf.allies or {}) do
			fn8(ally)
		end

		for j, enemy in ipairs(bf.enemies or {}) do
			fn8(enemy)
		end

		return 0
	end

	local count = 0

	for k, unit in ipairs(bf.allies or {}) do
		if unit and unit.alive ~= false and not unit.dying and M.resolveEntity(bf, unit, a1) then
			count = count + 1
		end
	end

	for i2, unit2 in ipairs(bf.enemies or {}) do
		if unit2 and unit2.alive ~= false and not unit2.dying and M.resolveEntity(bf, unit2, a2) then
			count = count + 1
		end
	end

	return count
end

function M.resolveRosterAll(bf)
	if not bf then
		return 0
	end

	local count = 0

	for i, unit in ipairs(bf.rosterUnits or {}) do
		if unit and not unit._held then
			if M.resolveEntity(bf, unit) then
				count = count + 1
			end

			unit._stage6RiftPlacementSafeX = tonumber(unit.x)
			unit._stage6RiftPlacementSafeY = tonumber(unit.y)
		end
	end

	return count
end

M.isFlying = fn2
M.isRangedCombatant = fn13

return M
