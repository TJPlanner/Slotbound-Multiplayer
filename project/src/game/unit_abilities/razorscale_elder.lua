-- Submodule: src.game.unit_abilities.razorscale_elder

local M = {}

local function isUnitAlive(unit)
	return unit and unit.alive ~= false and not unit.dying and not unit._venomMawSwallowed and not unit.isUndyingSoul and (tonumber(unit.hp) or 1) > 0
end

local function fn1(a1)
	if a1 and a1.colX and a1.colY and a1.colW and a1.colH then
		return a1.colX + a1.colW * 0.5, a1.colY + a1.colH * 0.5
	end

	return tonumber(a1 and a1.x) or 0, tonumber(a1 and a1.y) or 0
end

local function fn2(razorscaleBladeNearMin, razorscaleBladeNearMax)
	local roll = love and love.math and love.math.random or math.random

	return razorscaleBladeNearMin + (razorscaleBladeNearMax - razorscaleBladeNearMin) * roll()
end

local function fn3(bf, owner)
	local roll = love and love.math and love.math.random or math.random
	local list = {}
	local seen = {}

	for i, unit in ipairs(bf and bf.allies or {}) do
		if isUnitAlive(unit) then
			list[#list + 1] = unit
			seen[unit] = true
		end
	end

	if #list <= 0 then
		return nil
	end

	local list2 = {}

	for j, item in ipairs(owner._razorscaleRainTargetBag or {}) do
		if seen[item] then
			list2[#list2 + 1] = item
		end
	end

	if #list2 <= 0 then
		for k, item2 in ipairs(list) do
			list2[#list2 + 1] = item2
		end
	end

	local v1 = roll(#list2)
	local v2 = table.remove(list2, v1)

	owner._razorscaleRainTargetBag = list2

	return v2
end

local function fn4(bf, a1, a2, a3, a4)
	local PlacementArea = require("src.game.combat").placement_area
	local v1 = PlacementArea and PlacementArea.regions and PlacementArea.regions(bf, a3, a4) or {}

	if #v1 > 0 then
		local v2 = tonumber(a2) or 0
		local v3
		local v4

		for i, item in ipairs(v1) do
			local maxY = math.max(item.minY, math.min(item.maxY, v2))
			local v5 = math.abs(maxY - v2)

			if v4 == nil or v5 < v4 then
				v3, v4 = maxY, v5
			end
		end

		a2 = v3 or a2
	end

	local area = bf and bf.area

	if area then
		local v6 = math.max(0, tonumber(a3) or 0)
		local v7 = (tonumber(area.x) or 0) + v6
		local v8 = (tonumber(area.x) or 0) + (tonumber(area.w) or 0) - v6

		if v7 <= v8 then
			a1 = math.max(v7, math.min(v8, tonumber(a1) or v7))
		end
	end

	return a1, a2
end

local function fn5(a1, a2)
	if math.atan2 then
		return math.atan2(a2, a1)
	end

	if a1 == 0 then
		return a2 >= 0 and math.pi * 0.5 or -math.pi * 0.5
	end

	local v1 = math.atan(a2 / a1)

	if a1 < 0 then
		v1 = v1 + math.pi
	end

	return v1
end

local function fn6(a1, a2, a3, a4, a5, a6, a7, a8)
	local v1 = a3 - a1
	local v2 = a4 - a2
	local v3 = 0
	local v4 = 1

	local function fn9(a9, a10, a11, a12)
		if math.abs(a10) < 1e-08 then
			return a11 <= a9 and a9 <= a12
		end

		local v5 = (a11 - a9) / a10
		local v6 = (a12 - a9) / a10

		if v6 < v5 then
			v5, v6 = v6, v5
		end

		if v5 > v3 then
			v3 = v5
		end

		if v6 < v4 then
			v4 = v6
		end

		return v3 <= v4
	end

	return fn9(a1, v1, a5, a7) and fn9(a2, v2, a6, a8), v3
end

local function fn7(bf, unit, a1, a2, a3, a4, a5, fn, a6, a7)
	if type(fn) ~= "function" then
		return 0
	end

	local scale = math.max(3, (tonumber(unit.scale) or 1) * 4)
	local v1 = math.max(8, (tonumber(a6) or 32) * 0.28)
	local list = {}

	for i, unit2 in ipairs(bf and bf.allies or {}) do
		if isUnitAlive(unit2) and not a5[unit2] then
			local v2
			local v3
			local v4
			local v5

			if not unit2.colX or not unit2.colY or not unit2.colW or not unit2.colH then
				local v6, v7 = fn1(unit2)

				v2, v3 = v6 - v1 - scale, v7 - v1 - scale
				v4, v5 = v6 + v1 + scale, v7 + v1 + scale
			else
				v2 = unit2.colX - scale
				v3 = unit2.colY - scale
				v4 = unit2.colX + unit2.colW + scale
				v5 = unit2.colY + unit2.colH + scale
			end

			local v8, v9 = fn6(a1, a2, a3, a4, v2, v3, v4, v5)

			if v8 then
				list[#list + 1] = {
					ally = unit2,
					t = tonumber(v9) or 0,
					index = i
				}
			end
		end
	end

	table.sort(list, function(a, b)
		if a.t ~= b.t then
			return a.t < b.t
		end

		return a.index < b.index
	end)

	local count = 0
	local v10 = math.max(1, math.floor(tonumber(a7) or #list))

	for j, item in ipairs(list) do
		local ally = item.ally

		a5[ally] = true

		fn(ally, unit.dmg or 1, unit.owner, {
			skillBig = true,
			projectile = unit,
			hitFlashColor = {
				0.88,
				0.92,
				1
			}
		})

		count = count + 1

		if v10 <= count then
			break
		end
	end

	return count
end

function M.matches(unit)
	return unit and ((tonumber(unit.razorscaleRainCd) or 0) > 0 or unit.kind == "Razorscale Elder" or unit.kind == "칼비늘 장로" or unit.kind == "칼비늘 장로 (Razorscale Elder)" or unit.skin == "칼비늘 장로 (Razorscale Elder)")
end

function M.getProjectileAnchor(unit, a1, a2, a3, a4)
	local frameW = tonumber(a1 and a1.frameW) or 32
	local frameH = tonumber(a1 and a1.frameH) or 32
	local animations = a1 and a1.animations and a1.animations[a3 or "attack"]
	local imageData = a1 and a1.imageData
	local total = 0
	local total2 = 0
	local count = 0

	if imageData and animations then
		local v1 = (math.max(1, math.min(math.floor(tonumber(a4) or 1), tonumber(animations.frames) or 1)) - 1) * frameW
		local v2 = tonumber(animations.y) or (math.max(1, tonumber(animations.row) or 1) - 1) * frameH
		local width = imageData:getWidth()
		local height = imageData:getHeight()

		if v1 >= 0 and v2 >= 0 and width >= v1 + frameW and height >= v2 + frameH then
			for i = 0, frameH - 1 do
				for j = 0, frameW - 1 do
					local pxR, pxG, pxB, pxA = imageData:getPixel(v1 + j, v2 + i)

					if pxA and pxA > 0 and math.floor((pxR or 0) * 255 + 0.5) == 162 and math.floor((pxG or 0) * 255 + 0.5) == 32 and math.floor((pxB or 0) * 255 + 0.5) == 18 then
						total = total + j + 0.5
						total2 = total2 + i + 0.5
						count = count + 1
					end
				end
			end
		end
	end

	local v3
	local v4

	if not (count > 0) then
		v3, v4 = frameW * 0.796875, frameH * 0.265625
	else
		v3, v4 = total / count, total2 / count
	end

	if (tonumber(unit and unit.facing) or -1) < 0 then
		v3 = frameW - v3
	end

	local v5 = (tonumber(a2) or 32) / math.max(1, frameW)
	local v6 = (tonumber(unit and unit.x) or 0) - frameW * v5 * 0.5
	local v7 = (tonumber(unit and unit.y) or 0) - frameH * v5 * 0.5

	return v6 + v3 * v5, v7 + v4 * v5, count
end

local function fn8(bf, owner, a1)
	bf.projectiles = bf.projectiles or {}

	local razorscaleBladeFallDur = math.max(0.1, tonumber(owner.razorscaleBladeFallDur) or 0.45)
	local razorscaleBladeFallHeight = math.max(40, tonumber(owner.razorscaleBladeFallHeight) or 84)
	local scale = math.max(1, (tonumber(a1) or 32) / 32)
	local dmg = math.max(1, math.floor((tonumber(owner.dmg) or 0) * (tonumber(owner.razorscaleBladeDmgMul) or 0.5) + 0.5))
	local roll = love and love.math and love.math.random or math.random
	local v1 = fn3(bf, owner)

	if not v1 then
		return false
	end

	local v2, v3 = fn1(v1)
	local razorscaleBladeNearChance = math.max(0, math.min(1, tonumber(owner.razorscaleBladeNearChance) or 0.6)) > roll()
	local razorscaleBladeNearMin = razorscaleBladeNearChance and math.max(0, tonumber(owner.razorscaleBladeNearMin) or 2) or math.max(0, tonumber(owner.razorscaleBladeMissMin) or 12)
	local razorscaleBladeNearMax = razorscaleBladeNearChance and math.max(razorscaleBladeNearMin, tonumber(owner.razorscaleBladeNearMax) or 10) or math.max(razorscaleBladeNearMin, tonumber(owner.razorscaleBladeMissMax) or 24)
	local v4 = fn2(razorscaleBladeNearMin, razorscaleBladeNearMax)
	local v5 = fn2(0, math.pi * 2)
	local v6 = v2 + math.cos(v5) * v4
	local v7 = v3 + math.sin(v5) * v4
	local v8, v9 = fn4(bf, v6, v7, 8 * scale + scale, 20 * scale)
	local v10 = tonumber(bf.area and bf.area.y) or 0
	local v11 = 8 * scale
	local v12 = math.min(v9 - razorscaleBladeFallHeight, v10 - v11 - 2)
	local v13 = math.max(1, v9 - v12)
	local v14 = {
		razorscaleState = "falling",
		razorscaleBlade = true,
		alive = true,
		battleSkillDamage = true,
		visualOnly = true,
		animFrames = 4,
		animT = 0,
		kind = "arrow",
		frame = 1,
		side = "enemy",
		life = 30,
		vx = 0,
		asset = "RazorscaleElderProjectile",
		x = v8,
		y = v12,
		startX = v8,
		startY = v12,
		groundX = v8,
		groundY = v9,
		vy = v13 / razorscaleBladeFallDur,
		rot = math.pi * 0.5,
		dmg = dmg,
		scale = scale,
		owner = owner,
		chainCast = require("src.game.combat").chain_casting.capture(owner),
		razorscaleSerial = tonumber(owner._razorscaleRainSerial) or 0,
		razorscaleNearDrop = razorscaleBladeNearChance,
		razorscaleTarget = v1,
		razorscaleReturnSpeed = math.max(40, tonumber(owner.razorscaleBladeReturnSpeed) or 230),
		razorscaleFallHits = {},
		razorscaleReturnHits = {}
	}

	bf.projectiles[#bf.projectiles + 1] = v14

	require("src.game.enemy_skills").razorscale.blade(owner, v14)

	return true
end

function M.updateSkill(bf, unit, a1, a2, a3)
	if not bf or not M.matches(unit) then
		return false
	end

	local v1 = math.max(0, tonumber(a1) or 0)

	if unit.alive == false or unit.dying or (tonumber(unit.hp) or 0) <= 0 then
		unit._razorscaleRainActive = false
		unit._razorscaleRainCasting = false
		unit._razorscaleRainReleasing = false

		return false
	end

	local v2 = false

	for i, unit2 in ipairs(bf.allies or {}) do
		if isUnitAlive(unit2) then
			v2 = true

			break
		end
	end

	if not v2 then
		unit._razorscaleRainCdT = 0
		unit._razorscaleRainActive = false
		unit._razorscaleRainCasting = false
		unit._razorscaleRainReleasing = false
		unit._razorscaleRainFirstTriggered = false
		unit._razorscaleRainRecallSerial = unit._razorscaleRainSerial
		unit._razorscaleRainRecallT = nil
		unit._razorscaleRainWaitingSerial = nil

		return false
	end

	if unit._razorscaleRainRecallT then
		unit._razorscaleRainRecallT = math.max(0, (tonumber(unit._razorscaleRainRecallT) or 0) - v1)

		if unit._razorscaleRainRecallT <= 0 then
			unit._razorscaleRainRecallSerial = unit._razorscaleRainWaitingSerial
			unit._razorscaleRainRecallT = nil
			unit._razorscaleRainWaitingSerial = nil
		end
	end

	local razorscaleRainCd = unit._razorscaleRainFirstTriggered and math.max(0.1, tonumber(unit.razorscaleRainCd) or 9) or math.max(0.1, tonumber(unit.razorscaleRainFirstDelay) or 5)

	unit._razorscaleRainCdT = math.min(razorscaleRainCd, (tonumber(unit._razorscaleRainCdT) or 0) + v1)

	if not unit._razorscaleRainActive and not unit._razorscaleRainCasting and not unit._razorscaleRainReleasing and a3 ~= false then
		local name = unit.anim and unit.anim.name or "idle"
		local v3 = name == "attack" or name == "attack2" or name == "attack3" or name == "skill" or name == "jump"

		if razorscaleRainCd <= unit._razorscaleRainCdT and not v3 and (tonumber(unit.stunT) or 0) <= 0 then
			unit._razorscaleRainCdT = 0
			unit._razorscaleRainFirstTriggered = true
			unit._razorscaleRainCasting = true
			unit._razorscaleRainActive = false
			unit._razorscaleRainSerial = (tonumber(unit._razorscaleRainSerial) or 0) + 1
			unit._razorscaleRainTargetBag = nil
			unit._razorscaleRainRecallT = nil
			unit._razorscaleRainWaitingSerial = nil
			unit._razorscaleRainT = 0
			unit._razorscaleRainVolleysFired = 0
			unit._razorscaleRainLandedCount = 0

			require("src.game.enemy_skills").razorscale.rain(bf, unit)

			unit._meleeLoop = false
			unit._pendingGoblinHit = nil
			unit._pendingOrcHit = nil
			unit._pendingHowlHit = nil
			unit.shotPending = false
			unit.pendingTarget = nil

			local razorscaleRainDur = math.max(0.1, tonumber(unit.razorscaleRainDur) or 4)

			unit.coolTicks = math.max(tonumber(unit.coolTicks) or 0, math.floor(razorscaleRainDur * 60 + 0.5))

			local v4

			for j, unit3 in ipairs(bf.allies or {}) do
				if isUnitAlive(unit3) then
					v4 = unit3

					break
				end
			end

			if v4 then
				unit.facing = (tonumber(v4.x) or 0) >= (tonumber(unit.x) or 0) and 1 or -1
			end

			if unit.anim then
				unit.anim.name = "attack2"
				unit.anim.frame = 1
				unit.anim.t = 0
			end
		end
	end

	if unit._razorscaleRainCasting then
		if unit.anim and unit.anim.name == "attack2" and (tonumber(unit.anim.frame) or 1) >= 4 then
			unit.anim.frame = 4
			unit.anim.t = 0
			unit._razorscaleRainCasting = false
			unit._razorscaleRainActive = true
		elseif unit.anim and unit.anim.name ~= "attack2" then
			unit.anim.name = "attack2"
			unit.anim.frame = 1
			unit.anim.t = 0
		end
	end

	if unit._razorscaleRainActive then
		local razorscaleRainDur2 = math.max(0.1, tonumber(unit.razorscaleRainDur) or 4)
		local razorscaleRainVolleys = math.max(1, math.floor(tonumber(unit.razorscaleRainVolleys) or 8))
		local razorscaleRainInterval = math.max(0.05, tonumber(unit.razorscaleRainInterval) or 0.5)

		unit._razorscaleRainT = math.min(razorscaleRainDur2, (tonumber(unit._razorscaleRainT) or 0) + v1)

		while razorscaleRainVolleys > (tonumber(unit._razorscaleRainVolleysFired) or 0) and unit._razorscaleRainT >= ((tonumber(unit._razorscaleRainVolleysFired) or 0) + 1) * razorscaleRainInterval do
			fn8(bf, unit, a2)

			unit._razorscaleRainVolleysFired = (tonumber(unit._razorscaleRainVolleysFired) or 0) + 1
		end

		if razorscaleRainDur2 <= unit._razorscaleRainT then
			unit._razorscaleRainActive = false
			unit._razorscaleRainReleasing = true

			if unit.anim then
				unit.anim.name = "attack2"
				unit.anim.frame = 4
				unit.anim.t = 0
			end

			unit._razorscaleRainWaitingSerial = unit._razorscaleRainSerial

			if razorscaleRainVolleys <= (tonumber(unit._razorscaleRainLandedCount) or 0) then
				unit._razorscaleRainRecallT = math.max(0.1, tonumber(unit.razorscaleBladeGroundDur) or 2)
			end

			unit._razorscaleRainT = nil
			unit._razorscaleRainVolleysFired = nil
		end
	end

	return unit._razorscaleRainActive == true
end

function M.updateProjectile(bf, unit, a1, fn, a2)
	if not bf or not unit or not unit.razorscaleBlade then
		return false
	end

	local owner = unit.owner

	if not owner or owner.alive == false or owner.dying or not ((tonumber(owner.hp) or 0) > 0) then
		unit.alive = false

		return true
	end

	local v1 = math.max(0, tonumber(a1) or 0)
	local v2 = tonumber(unit.x) or 0
	local v3 = tonumber(unit.y) or 0
	local razorscaleState = unit.razorscaleState or "falling"

	if razorscaleState == "falling" then
		local groundY = tonumber(unit.groundY) or v3

		unit.y = math.min(groundY, v3 + (tonumber(unit.vy) or 0) * v1)

		if not unit.razorscaleFallHitDone and fn7(bf, unit, v2, v3, unit.x, unit.y, unit.razorscaleFallHits, fn, a2, 1) > 0 then
			unit.razorscaleFallHitDone = true
		end

		if groundY <= unit.y then
			unit.x = tonumber(unit.groundX) or unit.x
			unit.y = groundY
			unit.vx, unit.vy = 0, 0
			unit.razorscaleState = "grounded"

			local roll = love and love.math and love.math.random or math.random
			local v4 = roll() < 0.5 and -1 or 1
			local v5 = math.rad(fn2(7, 16)) * v4

			unit.razorscaleGroundRot = math.pi * 0.5 + v5
			unit.razorscaleGroundFrame = roll() < 0.5 and 2 or 4
			unit.rot = unit.razorscaleGroundRot
			unit.frame = unit.razorscaleGroundFrame
			unit.animT = 0

			if not unit._razorscaleLandingCounted and tonumber(unit.razorscaleSerial) == tonumber(owner._razorscaleRainSerial) then
				unit._razorscaleLandingCounted = true
				owner._razorscaleRainLandedCount = (tonumber(owner._razorscaleRainLandedCount) or 0) + 1

				local razorscaleRainVolleys = math.max(1, math.floor(tonumber(owner.razorscaleRainVolleys) or 8))

				if tonumber(owner._razorscaleRainWaitingSerial) == tonumber(unit.razorscaleSerial) and razorscaleRainVolleys <= owner._razorscaleRainLandedCount and not owner._razorscaleRainRecallT then
					owner._razorscaleRainRecallT = math.max(0.1, tonumber(owner.razorscaleBladeGroundDur) or 2)
				end
			end
		end
	elseif razorscaleState == "grounded" then
		unit.rot = unit.razorscaleGroundRot or unit.rot
		unit.frame = unit.razorscaleGroundFrame or unit.frame
		unit.animT = 0

		if tonumber(owner._razorscaleRainRecallSerial) == tonumber(unit.razorscaleSerial) then
			unit.razorscaleState = "returning"
			unit.razorscaleGroundFrame = nil
			unit.razorscaleGroundRot = nil
		end
	elseif razorscaleState == "returning" then
		local v6, v7 = fn1(owner)
		local v8 = v6 - v2
		local v9 = v7 - v3
		local dist = math.sqrt(v8 * v8 + v9 * v9)
		local razorscaleReturnSpeed = tonumber(unit.razorscaleReturnSpeed) or 230
		local v10 = razorscaleReturnSpeed * v1

		if dist <= math.max(5, v10) then
			unit.x, unit.y = v6, v7

			if not unit.razorscaleReturnHitDone and fn7(bf, unit, v2, v3, unit.x, unit.y, unit.razorscaleReturnHits, fn, a2, 1) > 0 then
				unit.razorscaleReturnHitDone = true
			end

			unit.alive = false
		elseif dist > 1e-06 then
			local v11 = v8 / dist
			local v12 = v9 / dist

			unit.x = v2 + v11 * v10
			unit.y = v3 + v12 * v10
			unit.vx, unit.vy = v11 * razorscaleReturnSpeed, v12 * razorscaleReturnSpeed
			unit.rot = fn5(v11, v12)

			if not unit.razorscaleReturnHitDone and fn7(bf, unit, v2, v3, unit.x, unit.y, unit.razorscaleReturnHits, fn, a2, 1) > 0 then
				unit.razorscaleReturnHitDone = true
			end
		end
	end

	return true
end

return M
