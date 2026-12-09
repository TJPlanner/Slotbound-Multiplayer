-- Submodule: src.game.unit_abilities.ferret_courier

local M = {}

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and not unit._venomMawSwallowed and (tonumber(unit.hp) or 1) > 0
end

local function fn1(skill)
	if not skill then
		return false
	end

	local state = skill.state

	return skill.active == true or state == "active" or state == "casting" or state == "precast" or state == "pre"
end

function M.remainingCooldown(a1, unit)
	if unit == a1 or not isUnitAlive(unit) then
		return nil
	end

	local skill = unit.skill
	local cd = tonumber(skill and skill.cd) or 0

	if cd <= 0 or fn1(skill) or skill.ready == true then
		return nil
	end

	local v1 = cd - (tonumber(skill.cdT) or 0)

	if v1 <= 0 then
		return nil
	end

	return v1
end

local function fn2(awakeningBattle, ferretCourierTarget)
	local stage6RiftEntityLane = require("src.game.combat").stage6_rift.entityLane(awakeningBattle, ferretCourierTarget)

	if stage6RiftEntityLane == nil then
		stage6RiftEntityLane = ferretCourierTarget._stage6WaveLane == "upper" and -1 or ferretCourierTarget._stage6WaveLane == "lower" and 1 or nil
	end

	return stage6RiftEntityLane
end

function M.sameLane(ferretCourierTarget, ferretCourierTarget2)
	if not ferretCourierTarget or not ferretCourierTarget2 then
		return true
	end

	local awakeningBattle = ferretCourierTarget._awakeningBattle or ferretCourierTarget2._awakeningBattle or rawget(_G, "battlefield")

	if not awakeningBattle or tonumber(awakeningBattle.stage or awakeningBattle.currentStage or 1) ~= 6 then
		return true
	end

	local v1 = fn2(awakeningBattle, ferretCourierTarget)

	return v1 == nil or fn2(awakeningBattle, ferretCourierTarget2) == v1
end

function M.isValidTarget(a1, ferretCourierTarget)
	return M.remainingCooldown(a1, ferretCourierTarget) ~= nil and not require("src.game.unit_abilities").dimensional_duel.separated(nil, a1, ferretCourierTarget) and M.sameLane(a1, ferretCourierTarget)
end

function M.findTargets(self, a1, a2, ferretDeliveredTargets)
	a2 = math.max(1, math.floor(tonumber(a2) or 1))

	local v1 = tonumber(self and self.x) or 0
	local v2 = tonumber(self and self.y) or 0
	local list = {}

	for i, unit in ipairs(a1 or {}) do
		local v3 = M.remainingCooldown(self, unit)

		if v3 and (not ferretDeliveredTargets or not ferretDeliveredTargets[unit]) and M.sameLane(self, unit) then
			local v4 = (tonumber(unit.x) or 0) - v1
			local v5 = (tonumber(unit.y) or 0) - v2
			local distSq = v4 * v4 + v5 * v5

			list[#list + 1] = {
				ally = unit,
				remaining = v3,
				distance = distSq
			}
		end
	end

	table.sort(list, function(a, b)
		if a.remaining ~= b.remaining then
			return a.remaining > b.remaining
		end

		return a.distance < b.distance
	end)

	local v6 = {}

	for j = 1, math.min(a2, #list) do
		v6[j] = list[j].ally
	end

	return v6
end

function M.findTarget(a1, a2, ferretDeliveredTargets)
	local target = M.findTargets(a1, a2, 1, ferretDeliveredTargets)[1]

	return target, target and M.remainingCooldown(a1, target) or nil
end

function M.apply(unit, a1)
	if not M.isValidTarget(nil, unit) then
		return false, 0
	end

	local skill = unit.skill
	local cd = tonumber(skill.cd) or 0
	local cdT = tonumber(skill.cdT) or 0
	local v1 = math.max(0, tonumber(a1) or 2)
	local v2 = math.min(cd, cdT + v1)
	local v3 = math.max(0, v2 - cdT)

	if v3 <= 0 then
		return false, 0
	end

	skill.cdT = v2

	require("src.game.awakening").externalCooldown(unit, v3)

	if cd <= v2 then
		skill.ready = true
	end

	unit.hitFlash = {
		t = 0,
		dur = 0.22,
		color = {
			0.96,
			0.82,
			0.35
		}
	}

	return true, v3
end

local function fn3(unit, a1, a2, a3)
	unit.ferretAnim = a1
	unit.animFrames = a2
	unit.ferretAnimSpeed = a3
	unit.frame = 1
	unit.animT = 0
end

local function fn4(fx, ferretBaseX, ferretBaseY, a1, a2, a3)
	local v1 = tonumber(fx.x) or 0
	local v2 = tonumber(fx.y) or 0
	local v3 = ferretBaseX - v1
	local v4 = ferretBaseY - v2
	local dist = math.sqrt(v3 * v3 + v4 * v4)

	if dist <= math.max(0, a3 or 0) then
		fx.x, fx.y = ferretBaseX, ferretBaseY
		fx.vx, fx.vy = 0, 0

		return true, 0
	end

	local v5 = v3 / dist
	local v6 = v4 / dist
	local v7 = math.min(dist, math.max(0, a1 or 0) * math.max(0, a2 or 0))

	fx.x, fx.y = v1 + v5 * v7, v2 + v6 * v7
	fx.vx, fx.vy = v5 * (a1 or 0), v6 * (a1 or 0)
	fx.dirX, fx.dirY = v5, v6

	if math.abs(v3) > 0.001 then
		fx.ferretFacing = v3 >= 0 and 1 or -1
	end

	fx.rot = 0

	return dist <= v7, math.max(0, dist - v7)
end

local function fn5(a1)
	local v1 = math.max(0, math.min(1, tonumber(a1) or 0))

	return v1 * v1 * (3 - 2 * v1)
end

local function fn6(unit, a1, ferretDeliveredTargets)
	local v1
	local huge = math.huge
	local v2 = tonumber(unit and unit.x) or 0
	local v3 = tonumber(unit and unit.y) or 0

	for i, unit2 in ipairs(a1 or {}) do
		if unit2 ~= unit.owner and isUnitAlive(unit2) and (not ferretDeliveredTargets or not ferretDeliveredTargets[unit2]) and M.sameLane(unit.owner, unit2) then
			local v4 = (tonumber(unit2.x) or 0) - v2
			local v5 = (tonumber(unit2.y) or 0) - v3
			local distSq = v4 * v4 + v5 * v5

			if distSq < huge then
				v1, huge = unit2, distSq
			end
		end
	end

	if v1 then
		return v1
	end

	if isUnitAlive(unit and unit.owner) then
		return unit.owner
	end

	return nil
end

local function fn7(fx)
	fx.ferretCourierState = "poof"
	fx.ferretPoofT = 0
	fx.alpha = 1
	fx.frame = math.max(1, tonumber(fx.frame) or 1)
	fx.animT = 0
	fx.ferretAnimSpeed = math.huge
	fx.vx, fx.vy = 0, 0
	fx._shrinkScalePoof = {
		kind = "shrink",
		t = 0,
		dur = 0.4
	}
end

local function fn8(unit, a1)
	unit.ferretDeliveredTargets = unit.ferretDeliveredTargets or {}

	if a1 then
		unit.ferretDeliveredTargets[a1] = true
	end

	unit.ferretDeliveriesCompleted = (tonumber(unit.ferretDeliveriesCompleted) or 0) + 1
end

local function fn9(unit, a1)
	local ferretDeliveredTargets = unit.ferretDeliveredTargets or {}

	if unit._awakeningOriginalDeliveries and (unit.ferretDeliveriesCompleted or 0) >= unit._awakeningOriginalDeliveries then
		local awakeningDelivery = unit._awakeningDelivery

		return awakeningDelivery and not ferretDeliveredTargets[awakeningDelivery] and M.isValidTarget(unit.owner, awakeningDelivery) and awakeningDelivery or nil
	end

	for i, ferretCourierTarget in ipairs(unit.ferretCourierTargets or {}) do
		if not ferretDeliveredTargets[ferretCourierTarget] and ferretCourierTarget ~= unit._awakeningDelivery and M.isValidTarget(unit.owner, ferretCourierTarget) then
			return ferretCourierTarget
		end
	end

	local ferretDeliveredTargets2 = {}

	for k, v in pairs(ferretDeliveredTargets) do
		ferretDeliveredTargets2[k] = v
	end

	if unit._awakeningDelivery then
		ferretDeliveredTargets2[unit._awakeningDelivery] = true
	end

	local target = M.findTarget(unit.owner, a1, ferretDeliveredTargets2)

	if target then
		return target
	end

	for j, unit2 in ipairs(unit.ferretCourierTargets or {}) do
		if unit2 ~= unit._awakeningDelivery and not ferretDeliveredTargets[unit2] and isUnitAlive(unit2) and M.sameLane(unit.owner, unit2) then
			return unit2
		end
	end

	return nil
end

function M.updateVisual(unit, a1, a2, a3)
	if not unit or not unit.alive then
		return false
	end

	a2 = math.max(0, tonumber(a2) or 0)
	a3 = math.max(1, tonumber(a3) or 32)

	local ferretCourierState = unit.ferretCourierState or "emerge"

	if ferretCourierState == "emerge" then
		unit.vx, unit.vy = 0, 0
		unit.ferretAnim = "idle"
		unit.animFrames = 4
		unit.ferretAnimSpeed = unit.ferretIdleAnimSpeed or 0.18
		unit.ferretStateT = (unit.ferretStateT or 0) + a2

		local ferretEmergenceDuration = math.max(0.01, unit.ferretEmergenceDuration or 0.85)

		unit.ferretReveal = fn5(unit.ferretStateT / ferretEmergenceDuration)
		unit.ferretRiseOffset = 0
		unit.alpha = 1

		if ferretEmergenceDuration <= unit.ferretStateT then
			unit.ferretCourierState = "outbound"
			unit.ferretStateT = 0
			unit.ferretReveal = 1

			fn3(unit, "walk", 6, unit.ferretWalkAnimSpeed or 0.16)
		end

		return true
	end

	if ferretCourierState == "outbound" then
		local ferretBaseX = tonumber(unit.ferretBaseX) or tonumber(unit.x) or 0
		local ferretBaseY = tonumber(unit.ferretBaseY) or tonumber(unit.y) or 0
		local v1 = fn4(unit, ferretBaseX, ferretBaseY, unit.ferretMoveSpeed or 84, a2, math.max(2, a3 * 0.05))

		unit.alpha = 1

		if v1 then
			unit.ferretCourierState = "pickup"
			unit.ferretStateT = 0
			unit.alpha = 1
			unit.vx, unit.vy = 0, 0
		end

		return true
	end

	if ferretCourierState == "pickup" then
		unit.vx, unit.vy = 0, 0
		unit.alpha = 1
		unit.ferretStateT = (unit.ferretStateT or 0) + a2

		if unit.ferretStateT >= (unit.ferretPickupDuration or 0.42) then
			unit.ferretCourierState = "return"
			unit.ferretStateT = 0
			unit.ferretBaseDepartX = tonumber(unit.x) or 0
			unit.ferretBaseDepartY = tonumber(unit.y) or 0
			unit.alpha = 1

			fn3(unit, "walk2", 6, unit.ferretWalkAnimSpeed or 0.16)
		end

		return true
	end

	if ferretCourierState == "return" then
		local ferretCourierTarget = unit.ferretCourierTarget
		local ferretDeliveredTargets = unit.ferretDeliveredTargets
		local ferretDeliveredTargets2 = ferretDeliveredTargets

		if unit._awakeningDelivery and unit._awakeningOriginalDeliveries and (unit.ferretDeliveriesCompleted or 0) < unit._awakeningOriginalDeliveries then
			ferretDeliveredTargets2 = {}

			for k, v in pairs(ferretDeliveredTargets or {}) do
				ferretDeliveredTargets2[k] = v
			end

			ferretDeliveredTargets2[unit._awakeningDelivery] = true
		end

		if unit._awakeningDelivery == ferretCourierTarget and unit._awakeningOriginalDeliveries and (unit.ferretDeliveriesCompleted or 0) >= unit._awakeningOriginalDeliveries then
			if not M.isValidTarget(unit.owner, ferretCourierTarget) then
				fn7(unit)

				return true
			end
		elseif not isUnitAlive(ferretCourierTarget) then
			ferretCourierTarget = M.findTarget(unit.owner, a1, ferretDeliveredTargets2)

			if not ferretCourierTarget and ferretDeliveredTargets2 ~= ferretDeliveredTargets then
				ferretCourierTarget = M.findTarget(unit.owner, a1, ferretDeliveredTargets)

				if ferretCourierTarget and ferretCourierTarget == unit._awakeningDelivery then
					unit._awakeningDelivery = nil
				end
			end

			ferretCourierTarget = ferretCourierTarget or fn6(unit, a1, ferretDeliveredTargets2)
		elseif not M.isValidTarget(unit.owner, ferretCourierTarget) then
			local target = M.findTarget(unit.owner, a1, ferretDeliveredTargets2)

			if not target and ferretDeliveredTargets2 ~= ferretDeliveredTargets then
				target = M.findTarget(unit.owner, a1, ferretDeliveredTargets)

				if target and target == unit._awakeningDelivery then
					unit._awakeningDelivery = nil
				end
			end

			ferretCourierTarget = target or M.sameLane(unit.owner, ferretCourierTarget) and ferretCourierTarget or fn6(unit, a1, ferretDeliveredTargets2)
		end

		unit.ferretCourierTarget = ferretCourierTarget

		if not ferretCourierTarget then
			fn7(unit)

			return true
		end

		local v2 = tonumber(unit.x) or 0
		local v3 = tonumber(ferretCourierTarget.x) or 0
		local ferretBaseY2 = tonumber(ferretCourierTarget.y) or 0
		local v4 = v2 <= v3 and 1 or -1
		local ferretBaseX2 = v3 - v4 * a3 * 0.34
		local v5 = fn4(unit, ferretBaseX2, ferretBaseY2, unit.ferretMoveSpeed or 84, a2, math.max(2, a3 * 0.05))

		unit.alpha = 1

		if v5 then
			unit.ferretCourierState = "give"
			unit.ferretStateT = 0
			unit.ferretGiveT = 0
			unit.ferretDelivered = false
			unit.ferretFacing = v4
			unit.alpha = 1
			unit.vx, unit.vy = 0, 0

			fn3(unit, "give", 5, unit.ferretGiveAnimSpeed or 0.18)
		end

		return true
	end

	if ferretCourierState == "give" then
		unit.vx, unit.vy = 0, 0
		unit.alpha = 1
		unit.ferretGiveT = (unit.ferretGiveT or 0) + a2

		local ferretGiveAnimSpeed = math.max(0.01, unit.ferretGiveAnimSpeed or 0.18)

		if not unit.ferretDelivered and unit.ferretGiveT >= ferretGiveAnimSpeed * 2 then
			if M.isValidTarget(unit.owner, unit.ferretCourierTarget) then
				require("src.game.awakening").deliver(unit.owner._awakeningBattle, unit, unit.ferretCourierTarget, M.apply)
			end

			unit.ferretDelivered = true
		end

		if unit.ferretGiveT >= ferretGiveAnimSpeed * 5 then
			unit.frame = 5

			fn8(unit, unit.ferretCourierTarget)

			local ferretMaxDeliveries = math.max(1, math.floor(tonumber(unit.ferretMaxDeliveries) or 1))
			local v6

			if ferretMaxDeliveries > (unit.ferretDeliveriesCompleted or 0) then
				v6 = fn9(unit, a1)
			end

			if v6 then
				unit.ferretCourierTarget = v6
				unit.ferretCourierState = "return"
				unit.ferretStateT = 0
				unit.ferretGiveT = 0
				unit.ferretDelivered = false

				fn3(unit, "walk2", 6, unit.ferretWalkAnimSpeed or 0.16)
			else
				fn7(unit)
			end
		end

		return true
	end

	if ferretCourierState == "poof" then
		unit.vx, unit.vy = 0, 0
		unit.ferretPoofT = (unit.ferretPoofT or 0) + a2
		unit.alpha = unit.ferretPoofT < 0.04 and 1 or 0

		if unit._shrinkScalePoof then
			unit._shrinkScalePoof.t = unit.ferretPoofT
		end

		if unit.ferretPoofT >= 0.4 then
			unit._shrinkScalePoof = nil
			unit.alive = false
		end

		return unit.alive ~= false
	end

	unit.alive = false

	return false
end

return M
