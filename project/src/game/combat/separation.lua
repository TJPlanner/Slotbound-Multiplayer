-- Submodule: src.game.combat.separation

local M = {
	bodyDeltaX = function(a1, a2)
		local v1 = a1 and a1._bodyColX and a1._bodyColW and a1._bodyColX + a1._bodyColW * 0.5 or a1 and a1.x or 0

		return (a2 and a2._bodyColX and a2._bodyColW and a2._bodyColX + a2._bodyColW * 0.5 or a2 and a2.x or 0) - v1
	end,
	setPlacementSummon = function(a1, a2, a3)
		a1._placementSummons = a1._placementSummons or {}
		a1._placementSummons[a2] = a3
	end,
	placementUnits = function(bf)
		local rosterUnits = bf.rosterUnits or {}

		if bf.mode == "battle" or not next(bf._placementSummons or {}) then
			return rosterUnits
		end

		local list = {}
		local seen = {}

		for i, rosterUnit in ipairs(rosterUnits) do
			list[#list + 1] = rosterUnit
			seen[rosterUnit] = true
		end

		local list2 = {}

		for j in pairs(bf._placementSummons) do
			list2[#list2 + 1] = j
		end

		table.sort(list2)

		for k, item in ipairs(list2) do
			local placementSummons = bf._placementSummons[item]

			if placementSummons and not seen[placementSummons] and placementSummons.alive ~= false and not placementSummons.dying then
				list[#list + 1] = placementSummons
				seen[placementSummons] = true
			end
		end

		return list
	end
}
local s1 = 5
local s2 = 5
local s3 = 0.6
local s4 = 0.05
local s5 = 2

local function fn1(a1)
	return a1 and (a1.isBoss == true or a1.isFinalBoss == true or a1.finalBoss == true)
end

local function fn2(unit)
	if not unit or unit.alive == false or unit.dying or unit.isHusk or unit.isSoulSplit or unit._venomMawSwallowed or unit._marshDriveAir or unit._greatswordRiderMarshLeap or unit._starJudgeScaleAirborne or unit._collisionWindup or unit._collisionDrive or unit._collisionDrivePassenger or unit._spaceWizardExchangeMotion or unit._escapeCloakRetreat or unit._tunnelBusy then
		return false
	end

	if require("src.game.combat").pursuit_wedge.isPassThrough(unit) then
		return false
	end

	if unit._entryAttackBlocked then
		return false
	end

	if unit._lizardGuardMarshSeeking == true and unit._stage4MarshActive ~= true then
		return false
	end

	local highDemonDrive = unit._highDemonDrive

	if highDemonDrive and highDemonDrive.airborne then
		return false
	end

	local clawedDemonLeap = unit._clawedDemonLeap

	if clawedDemonLeap and clawedDemonLeap.phase == "flight" then
		return false
	end

	local hellEnforcerExecution = unit._hellEnforcerExecution

	if hellEnforcerExecution and hellEnforcerExecution.phase == "leap" then
		return false
	end

	return unit.hp == nil or (tonumber(unit.hp) or 0) > 0
end

local function fn3(unit)
	if not unit then
		return nil
	end

	local v1 = tonumber(unit.x) or 0
	local v2 = tonumber(unit.y) or 0
	local colX = tonumber(unit._bodyColX or unit.colX)
	local colY = tonumber(unit._bodyColY or unit.colY)
	local colW = tonumber(unit._bodyColW or unit.colW)
	local colH = tonumber(unit._bodyColH or unit.colH)

	if not colX or not colY or not colW or not colH or colW <= 0 or colH <= 0 then
		return nil
	end

	return {
		offsetX = colX - v1,
		offsetY = colY - v2,
		width = colW,
		height = colH
	}
end

local function fn4(a1, a2)
	local v1 = (tonumber(a1.x) or 0) + a2.offsetX
	local v2 = (tonumber(a1.y) or 0) + a2.offsetY

	return v1, v2, v1 + a2.width, v2 + a2.height
end

local function fn5(a1, a2, a3)
	if tonumber(a2) then
		a1 = math.max(a2, a1)
	end

	if tonumber(a3) then
		a1 = math.min(a3, a1)
	end

	return a1
end

function M.isPassiveAnchored(unit, a1, width)
	if not unit then
		return false
	end

	if unit.isDecoyDummy or unit._anchoredStanceActive then
		return true
	end

	local name = unit.anim and unit.anim.name or ""

	return not not unit._posLerp or unit._boneSpearPulls ~= nil or unit._boneSpearPullStep == true or (unit._ankleTrapT or 0) > 0 or (unit._gateNetT or 0) > 0 or unit._oathHelmStone ~= nil or unit.shotPending == true or unit._casting == true or unit._bossSkillBusy == true or unit._hellWitchSoulCasting or unit._hellEnforcerExecution or unit._hellEnforcerExecutionLock or (tonumber(unit._frostSpikeFreezeT) or 0) > 0 or name:sub(1, 6) == "attack" or name == "throw" or name == "shield" or a1 ~= nil and M.isCombatResting(unit) and a1 <= (width or 0)
end

function M.isCombatResting(unit)
	if not unit or not unit.anim or unit.anim.name ~= "idle" then
		return false
	end

	local target = unit.target

	return unit._meleeLoop == true or (tonumber(unit.coolTicks) or 0) > 0 or target and target.alive and not target.dying
end

function M.passiveStep(unit, a1, a2, width, a3, a4)
	if M.isPassiveAnchored(unit, a2, width) then
		return 0
	end

	if not M.isCombatResting(unit) then
		return a1
	end

	local v1 = a4[unit] or 0
	local v2 = math.min(a1, math.max(0, a2 - width), math.max(0, 2 * math.max(0, math.min(a3, 0.03333333333333333)) - v1))

	a4[unit] = v1 + v2

	return v2
end

local function fn6(unit, a1, a2, a3, a4)
	if not unit or M.isPassiveAnchored(unit) or a2 <= 0 then
		return 0
	end

	local v1 = tonumber(unit.x) or 0

	unit.x = fn5(v1 + a1 * a2, tonumber(a3) and math.min(a3, v1), tonumber(a4) and math.max(a4, v1))

	return math.abs((tonumber(unit.x) or v1) - v1)
end

local function fn7(unit, a1, a2, a3, a4, a5, a6, a7, a8, width, a9)
	a2 = M.passiveStep(unit, a2, a8, width, a7, a9)

	if fn1(unit) then
		local v1 = tonumber(a5[unit]) or 0

		a2 = math.min(a2, math.max(0, a6 - v1))
	end

	local v2 = fn6(unit, a1, a2, a3, a4)

	if fn1(unit) and v2 > 0 then
		a5[unit] = (tonumber(a5[unit]) or 0) + v2
	end

	return v2
end

local function fn8(ally, enemy, a1, a2, a3, a4, a5, a6, allowedOverlap, baseSpeed, penetrationGain, bossShare, a7, a8, a9)
	if a4 < math.abs((tonumber(ally.y) or 0) - (tonumber(enemy.y) or 0)) then
		return false
	end

	local v1, v2, v3, v4 = fn4(ally, a1)
	local v5, v6, v7, v8 = fn4(enemy, a2)

	if math.min(v4, v8) - math.max(v2, v6) <= 0 then
		return false
	end

	local v9 = math.min(v3, v7) - math.max(v1, v5) - allowedOverlap

	if v9 <= 0 then
		return false
	end

	local width = math.max(0, math.min(a1.width, a2.width) * 0.5 - allowedOverlap)
	local v10 = M.isPassiveAnchored(ally, v9, width)
	local v11 = M.isPassiveAnchored(enemy, v9, width)

	if v10 and v11 then
		return false
	end

	local v12 = (tonumber(ally.x) or 0) <= (tonumber(enemy.x) or 0) and -1 or 1
	local v13 = (baseSpeed + v9 * penetrationGain) * a3
	local v14 = math.min(v9, math.max(0, v13))

	if v14 <= 0 then
		return false
	end

	local v15 = v14 * 0.5
	local v16 = v14 * 0.5
	local v17 = fn1(ally)

	if v17 ~= fn1(enemy) then
		if v17 then
			v15, v16 = v14 * bossShare, v14 * (1 - bossShare)
		else
			v15, v16 = v14 * (1 - bossShare), v14 * bossShare
		end
	end

	if v10 then
		v15, v16 = 0, v14
	elseif v11 then
		v15, v16 = v14, 0
	end

	local v18 = fn7(ally, v12, v15, a5, a6, a7, a8, a3, v9, width, a9)
	local v19 = fn7(enemy, -v12, v16, a5, a6, a7, a8, a3, v9, width, a9)
	local v20 = v14 - v18 - v19

	if v20 > 0.0001 then
		local v21 = v14 - (v18 + fn7(ally, v12, v20, a5, a6, a7, a8, a3, v9, width, a9)) - v19

		if v21 > 0.0001 then
			fn7(enemy, -v12, v21, a5, a6, a7, a8, a3, v9, width, a9)
		end
	end

	return true
end

function M.apply(bf, a1, a2, a3, a4, a5)
	if not bf then
		return 0
	end

	local allies = bf.allies or {}
	local enemies = bf.enemies or {}

	if #allies == 0 or #enemies == 0 then
		return 0
	end

	local combatSeparation = bf.ui and bf.ui.battle and bf.ui.battle.combatSeparation or {}

	if combatSeparation.enabled == false then
		return 0
	end

	local allowedOverlap = math.max(0, tonumber(combatSeparation.allowedOverlap) or s1)
	local baseSpeed = math.max(0, tonumber(combatSeparation.baseSpeed) or s2)
	local penetrationGain = math.max(0, tonumber(combatSeparation.penetrationGain) or s3)
	local bossShare = math.max(0, math.min(0.5, tonumber(combatSeparation.bossShare) or s4))
	local bossMaxSpeed = math.max(0, tonumber(combatSeparation.bossMaxSpeed) or s5)
	local v1 = math.max(0, math.min(tonumber(a1) or 0, 0.03333333333333333))
	local v2 = math.max(1, tonumber(a2) or 22)

	if v1 <= 0 then
		return 0
	end

	local v3 = {}
	local v4 = {}

	for i, unit in ipairs(allies) do
		if fn2(unit) then
			v3[i] = fn3(unit)
		end
	end

	for j, unit2 in ipairs(enemies) do
		if fn2(unit2) then
			v4[j] = fn3(unit2)
		end
	end

	local Stage6Rift = require("src.game.combat").stage6_rift
	local v5 = {}
	local v6 = {}

	for k, ally in ipairs(allies) do
		if v3[k] then
			v5[k] = Stage6Rift.bodyLane(bf, ally)
		end
	end

	for i2, enemy in ipairs(enemies) do
		if v4[i2] then
			v6[i2] = Stage6Rift.bodyLane(bf, enemy)
		end
	end

	local count = 0

	a5 = a5 or {}

	local v7 = {}
	local v8 = bossMaxSpeed * v1

	for i3, unit3 in ipairs(allies) do
		if fn2(unit3) then
			local v9 = v3[i3]

			if v9 then
				local v10 = v5[i3]

				for i4, unit4 in ipairs(enemies) do
					if fn2(unit4) then
						local v11 = v4[i4]
						local v12 = v6[i4]
						local v13 = v10 ~= nil and v12 ~= nil and v10 ~= v12

						if v11 and not v13 and fn8(unit3, unit4, v9, v11, v1, v2, a3, a4, allowedOverlap, baseSpeed, penetrationGain, bossShare, v7, v8, a5) then
							count = count + 1
						end
					end
				end
			end
		end
	end

	return count
end

M.constants = {
	ALLOWED_OVERLAP = s1,
	BASE_SPEED = s2,
	PENETRATION_GAIN = s3,
	BOSS_SHARE = s4,
	BOSS_MAX_SPEED = s5
}

return M
