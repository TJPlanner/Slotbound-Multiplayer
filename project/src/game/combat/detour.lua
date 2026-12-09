-- Submodule: src.game.combat.detour

local M = {
	enabled = true,
	RETRY = 0.6,
	COOLDOWN = 0.25,
	STALL = 0.45,
	MAX_T = 4,
	SIDE_SPEED = 1,
	HOLD = 0.15,
	SMOOTH = 0.12,
	PROGRESS = 0.6
}

local function isUnitAlive(unit)
	return unit and unit.alive ~= false and not unit.dying and (unit.hp == nil or (tonumber(unit.hp) or 0) > 0)
end

function M.eligible(unit)
	if not isUnitAlive(unit) or unit.isDecoyDummy or unit.isTower or unit.isHusk or unit.isSoulSplit then
		return false
	end

	if unit._entryAttackBlocked or unit._waveSpawnEnemy and not unit._enteredBattlefield or require("src.game.combat").pursuit_wedge.isPassThrough(unit) then
		return false
	end

	return not unit._kb and not unit._posLerp and not unit._marshDriveAir and not unit._collisionWindup and not unit._collisionDrive and not unit._collisionDrivePassenger and not unit._escapeCloakRetreat and not unit._greatswordRiderMarshLeap and not unit._starJudgeScaleAirborne and not unit._spaceWizardExchangeMotion and not unit._spaceCavalryGravityJump and not unit._highDemonDrive and not unit._clawedDemonLeap and not unit._hellEnforcerExecution and not unit._hellEnforcerExecutionLock and not unit._venomMawSwallowed and not unit._tunnelBusy and not unit._dimensionalPocket and not unit.riftCenterLane and not unit.starJudgeProjectile and not unit._watchtower and not unit._backlineThrustTarget
end

local function fn1(a1, a2, a3)
	if a3 == "enemy" then
		if a1.enemyHalfOf then
			return math.max(1, tonumber(a1.enemyHalfOf(a2)) or a1.enemyHalf)
		end

		return a1.enemyHalf
	end

	return a1.allyHalf
end

function M.clearance(self, unit, a1, ally, a2, a3, a4)
	if a1 == a2 then
		return math.max(fn1(self, unit, a1), fn1(self, ally, a2)) * 0.5 + 1
	end

	if math.abs(a4 or 1) >= math.abs(a3 or 0) then
		return (self.allyHalf + self.enemyHalf) * 0.35 + 1
	end

	local bodyColW = tonumber(unit._bodyColW) or fn1(self, unit, a1)
	local bodyColW2 = tonumber(ally._bodyColW) or fn1(self, ally, a2)

	return math.max(4, (bodyColW + bodyColW2) * 0.5 - 4)
end

local function fn2(a1, unit, a2, a3, a4)
	local v1 = fn1(a1, unit, a2)
	local v2 = a1.top + v1
	local v3 = a1.bot - v1

	if v3 < v2 then
		v2, v3 = (a1.top + a1.bot) * 0.5, (a1.top + a1.bot) * 0.5
	end

	return a4 >= v2 - 0.01 and a4 <= v3 + 0.01 and (not a1.minX or a3 >= a1.minX - 0.01) and (not a1.maxX or a3 <= a1.maxX + 0.01), v2, v3
end

local function fn3(a1, unit, a2, blocker, a3)
	return math.max(fn1(a1, unit, a2), fn1(a1, blocker, a3)) * 1.2 + 4
end

function M.blocker(bf, a1, unit, a2, a3, a4)
	local v1 = -a4
	local v2 = a3
	local v3
	local v4
	local v5
	local Stage6Rift = require("src.game.combat").stage6_rift

	for i = 1, 2 do
		local allies = bf.allies
		local v6 = "ally"

		if i == 2 then
			allies, v6 = bf.enemies, "enemy"
		end

		local PursuitWedge = require("src.game.combat").pursuit_wedge

		for j, unit2 in ipairs(allies or {}) do
			if unit2 ~= unit and isUnitAlive(unit2) and not unit2._venomMawSwallowed and (unit2 ~= unit.target or unit._lizardBruteMarshDriveReady == true and unit._lizardBruteSetupGaveUp ~= unit2) and not Stage6Rift.acrossRift(bf, unit, unit2) and not PursuitWedge.isPassThrough(unit2) then
				local v7 = (unit2.x or 0) - (unit.x or 0)
				local v8 = (unit2.y or 0) - (unit.y or 0)
				local v9 = v7 * a3 + v8 * a4

				if v9 > -1 and v9 <= fn3(a1, unit, a2, unit2, v6) and math.abs(v7 * v1 + v8 * v2) < M.clearance(a1, unit, a2, unit2, v6, v1, v2) + 1 and (not v5 or v9 < v5) then
					v3, v4, v5 = unit2, v6, v9
				end
			end
		end
	end

	return v3, v4
end

function M.side(bf, a1, unit, a2, blocker, a3, a4, a5, a6)
	local v1 = -a5
	local v2 = a4
	local v3 = M.clearance(a1, unit, a2, blocker, a3, v1, v2)
	local v4 = ((unit.x or 0) - (blocker.x or 0)) * v1 + ((unit.y or 0) - (blocker.y or 0)) * v2
	local target = unit.target
	local v5 = fn3(a1, unit, a2, blocker, a3) + 8
	local Stage6Rift = require("src.game.combat").stage6_rift
	local v6
	local v7

	for i = -1, 1, 2 do
		if not a6 or i == a6 then
			local v8 = i * v3 - v4
			local v9 = (unit.x or 0) + v1 * v8
			local v10 = (unit.y or 0) + v2 * v8
			local v11, v12, v13 = fn2(a1, unit, a2, v9, v10)

			v11 = v11 and Stage6Rift.staysOnBank(bf, unit, v9, v10)

			local v14 = v11 and 0 or 100

			if v4 * i >= 1 then
				v14 = v14 - 4
			end

			if target and target ~= blocker and target.x and target.y and ((target.x - (unit.x or 0)) * v1 + (target.y - (unit.y or 0)) * v2) * i > 2 then
				v14 = v14 - 2
			end

			if math.abs(v2) >= math.abs(v1) then
				v14 = v14 - 0.01 * (v2 * i > 0 and v13 - (unit.y or 0) or (unit.y or 0) - v12)
			end

			for j = 1, 2 do
				local allies = bf.allies
				local v15 = "ally"

				if j == 2 then
					allies, v15 = bf.enemies, "enemy"
				end

				for k, unit2 in ipairs(allies or {}) do
					if unit2 ~= unit and unit2 ~= blocker and isUnitAlive(unit2) and not Stage6Rift.acrossRift(bf, unit, unit2) and not require("src.game.combat").pursuit_wedge.isPassThrough(unit2) then
						local v16 = ((unit2.x or 0) - (unit.x or 0)) * a4 + ((unit2.y or 0) - (unit.y or 0)) * a5

						if v16 > -4 and v16 < v5 and math.abs(((unit2.x or 0) - v9) * v1 + ((unit2.y or 0) - v10) * v2) < M.clearance(a1, unit, a2, unit2, v15, v1, v2) then
							v14 = v14 + 10
						end
					end
				end
			end

			if v14 < 100 and (not v7 or v14 < v7) then
				v6, v7 = i, v14
			end
		end
	end

	return v6, v3
end

local function fn4(unit)
	unit._detour = nil
	unit._detourCool = M.COOLDOWN
end

function M.begin(bf)
	local v1 = bf.mode == "battle"
	local v2 = (bf._detourFrame or 0) + 1

	bf._detourFrame = v2

	for i = 1, 2 do
		local allies = bf.allies

		if i == 2 then
			allies = bf.enemies
		end

		for j, ally in ipairs(allies or {}) do
			local detourShown = ally._detourShown

			if detourShown then
				ally._detourShown = nil

				local anim = ally.anim

				if anim and anim.name == "idle" then
					anim.name, anim.frame, anim.t = "walk", detourShown.frame, detourShown.t
				end
			end

			if v1 then
				ally._detourX0, ally._detourY0, ally._detourF = ally.x, ally.y, v2
			end
		end
	end
end

function M.mid(bf)
	local detourFrame = bf._detourFrame

	for i = 1, 2 do
		local allies = bf.allies

		if i == 2 then
			allies = bf.enemies
		end

		for j, ally in ipairs(allies or {}) do
			if ally._detourF == detourFrame then
				ally._detourX1, ally._detourY1 = ally.x, ally.y
			end
		end
	end
end

local function fn5(bf, a1, unit, a2, a3, SMOOTH)
	local detourX0 = unit._detourX0
	local detourY0 = unit._detourY0
	local detourX1 = unit._detourX1
	local detourY1 = unit._detourY1

	unit._detourX1, unit._detourY1 = nil

	local v1 = (detourX1 or 0) - (detourX0 or 0)
	local v2 = (detourY1 or 0) - (detourY0 or 0)
	local dist = math.sqrt(v1 * v1 + v2 * v2)

	if not detourX0 or not detourX1 or not unit.anim or unit.anim.name ~= "walk" or not M.eligible(unit) then
		unit._detour, unit._detourWait, unit._detourHeld, unit._detourProg = nil, nil, 0, 1

		return
	end

	unit._detourLen = dist

	if dist < 0.001 then
		local v3 = (unit._detourProg or 1) * (1 - SMOOTH)

		unit._detourProg, unit._detour = v3

		if v3 < M.PROGRESS then
			unit._detourHeld = (unit._detourHeld or 0) + a3

			if unit._detourHeld >= M.HOLD then
				unit._detourWait = true
			end
		end

		return
	end

	local v4 = v1 / dist
	local v5 = v2 / dist
	local v6 = (((unit.x or 0) - detourX0) * v4 + ((unit.y or 0) - detourY0) * v5) / dist
	local detourProg = unit._detourProg or 1
	local v7 = detourProg + (v6 - detourProg) * SMOOTH

	unit._detourProg = v7
	unit._detourCool = math.max(0, (unit._detourCool or 0) - a3)

	local v8 = v7 < M.PROGRESS

	if v8 then
		unit._detourHeld = (unit._detourHeld or 0) + a3
	else
		unit._detourHeld, unit._detourWait = 0
	end

	local detour = unit._detour

	if detour then
		local blocker = detour.blocker

		detour.t = detour.t + a3

		if not isUnitAlive(blocker) or detour.t > M.MAX_T then
			fn4(unit)

			return
		end

		local v9 = (blocker.x or 0) - (unit.x or 0)
		local v10 = (blocker.y or 0) - (unit.y or 0)
		local v11 = v9 * detour.dx + v10 * detour.dy

		if v11 < -1 then
			unit._detour, unit._detourHeld, unit._detourCool = nil, 0, M.COOLDOWN

			return
		end

		if v11 > fn3(a1, unit, a2, blocker, detour.vs) * 1.5 or v4 * detour.dx + v5 * detour.dy < 0.5 then
			unit._detour, unit._detourHeld = nil, 0

			return
		end

		local v12 = -(v9 * detour.px + v10 * detour.py) * detour.side
		local v13 = detour.clear - v12

		if v13 > 0 then
			local side = math.min(v13, dist * M.SIDE_SPEED) * detour.side
			local v14 = unit.x or 0
			local v15 = unit.y or 0
			local v16 = v14 + detour.px * side
			local v17 = v15 + detour.py * side
			local v18, v19, v20 = fn2(a1, unit, a2, v16, v17)
			local v21 = math.max(v19, math.min(v20, v17))

			if a1.minX then
				v16 = math.max(math.min(a1.minX, v14), v16)
			end

			if a1.maxX then
				v16 = math.min(math.max(a1.maxX, v14), v16)
			end

			unit.x, unit.y = v16, v21

			if v12 > detour.best + 0.5 then
				detour.best, detour.stall = v12, 0
			else
				detour.stall = detour.stall + a3
			end

			if math.abs(v16 - v14) + math.abs(v21 - v15) < 0.01 or detour.stall > M.STALL then
				local v22 = v12 < detour.clear * 0.75 and not detour.flipped and M.side(bf, a1, unit, a2, blocker, detour.vs, detour.dx, detour.dy, -detour.side)

				if v12 >= detour.clear * 0.75 then
					detour.clear, detour.stall = v12, 0
				elseif v22 then
					detour.side, detour.flipped, detour.best, detour.stall = v22, true, -(v9 * detour.px + v10 * detour.py) * v22, 0
				else
					fn4(unit)

					if v8 then
						unit._detourWait, unit._detourRetry = true, M.RETRY
					end
				end
			end
		elseif v8 then
			detour.held = (detour.held or 0) + a3

			if detour.held > M.HOLD * 2 then
				unit._detour, unit._detourHeld, unit._detourCool = nil, 0, 0
			end
		else
			detour.held = 0
		end

		return
	end

	if unit._detourWait then
		unit._detourRetry = (unit._detourRetry or 0) - a3

		if unit._detourRetry > 0 then
			return
		end
	end

	if unit._detourCool > 0 then
		return
	end

	local v23 = (unit._detourHeld or 0) >= M.HOLD
	local blocker2, v24 = M.blocker(bf, a1, unit, a2, v4, v5)

	if blocker2 and (v23 or v24 ~= a2) then
		local v25, v26 = M.side(bf, a1, unit, a2, blocker2, v24, v4, v5)

		if v25 then
			unit._detour = {
				t = 0,
				stall = 0,
				blocker = blocker2,
				vs = v24,
				side = v25,
				clear = v26,
				dx = v4,
				dy = v5,
				px = -v5,
				py = v4,
				best = (((unit.x or 0) - (blocker2.x or 0)) * -v5 + ((unit.y or 0) - (blocker2.y or 0)) * v4) * v25
			}
			unit._detourWait = nil

			return
		end
	end

	if v23 then
		unit._detourWait = true
		unit._detourRetry = M.RETRY
	end
end

function M.finish(bf, a1, a2, a3, a4, a5, a6, a7, a8)
	a1 = tonumber(a1) or 0

	if not M.enabled or bf.mode ~= "battle" or a1 <= 0 then
		return
	end

	local v1 = {
		top = tonumber(a2) or 0,
		bot = tonumber(a3) or 0,
		allyHalf = tonumber(a4) or 16,
		enemyHalf = tonumber(a5) or 16,
		enemyHalfOf = a6,
		minX = tonumber(a7),
		maxX = tonumber(a8)
	}
	local SMOOTH = math.min(1, a1 / M.SMOOTH)
	local detourFrame = bf._detourFrame

	for i = 1, 2 do
		local allies = bf.allies
		local v2 = "ally"

		if i == 2 then
			allies, v2 = bf.enemies, "enemy"
		end

		for j, unit in ipairs(allies or {}) do
			if unit._detourF == detourFrame then
				fn5(bf, v1, unit, v2, a1, SMOOTH)
			end
		end
	end
end

function M.present(bf, a1)
	if not M.enabled or bf.mode ~= "battle" then
		return
	end

	a1 = math.max(0, tonumber(a1) or 0)

	for i = 1, 2 do
		local allies = bf.allies
		local getUnitAssetForAlly = bf.getUnitAssetForAlly

		if i == 2 then
			allies, getUnitAssetForAlly = bf.enemies, bf.getUnitAssetForEnemy
		end

		for j, unit in ipairs(allies or {}) do
			local anim = unit.anim
			local v1 = unit._detourF == bf._detourFrame and math.abs((unit.x or 0) - (unit._detourX0 or 0)) + math.abs((unit.y or 0) - (unit._detourY0 or 0)) < math.max(0.05, (unit._detourLen or 0) * 0.4)

			if unit._detourWait and v1 and (unit._detourProg or 1) < M.PROGRESS and anim and anim.name == "walk" and isUnitAlive(unit) and type(getUnitAssetForAlly) == "function" then
				local v2 = getUnitAssetForAlly(bf, unit)
				local idle = v2 and v2.animations and v2.animations.idle

				if idle then
					local frames = math.max(1, math.floor(tonumber(idle.frames) or 1))
					local speed = math.max(0.01, tonumber(idle.speed) or 0.15)
					local detourIdle = unit._detourIdle or {
						frame = 1,
						t = 0
					}

					unit._detourIdle = detourIdle
					detourIdle.t = detourIdle.t + a1

					while speed <= detourIdle.t do
						detourIdle.t = detourIdle.t - speed
						detourIdle.frame = detourIdle.frame % frames + 1
					end

					if frames < detourIdle.frame then
						detourIdle.frame = 1
					end

					unit._detourShown = {
						frame = anim.frame,
						t = anim.t
					}
					anim.name, anim.frame, anim.t = "idle", detourIdle.frame, detourIdle.t
				end
			elseif not unit._detourWait then
				unit._detourIdle = nil
			end
		end
	end
end

return M
