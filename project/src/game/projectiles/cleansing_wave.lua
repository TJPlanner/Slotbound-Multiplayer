-- Submodule: src.game.projectiles.cleansing_wave

local gunslinger_bullet = require("src.game.projectiles.gunslinger_bullet")
local cannoneer_projectile = require("src.game.projectiles.cannoneer_projectile")

local M = {}

M.MAX_SLOPE = 0.25

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and (unit.hp or 1) > 0
end

function M.launch(bf, unit, a1, a2, a3, a4, a5, a6)
	local releaseFrame = unit.skill.releaseFrame or 9
	local v1 = a2 / (a1 and a1.frameH or 32)
	local attackFacing = unit._attackFacing or unit.facing or 1
	local v2 = unit.skill.kind == "TripleTide"
	local v3 = unit.x

	if not v2 then
		v3 = gunslinger_bullet.anchor(unit, a1, a2, releaseFrame, 24, 71, 190, unit.skill.activeAnim or "attack3")
	elseif require("src.ui.effects").cleansing_wave.tideStyleOf(unit) ~= "plain" then
		v3 = v3 + attackFacing * 12 * v1
	end

	local v4 = unit.y + a2 * 0.5

	if bf.entityGroundPoint then
		local v5, v6 = bf:entityGroundPoint(unit, a2)

		v4 = v6
	end

	local v7 = v4
	local v8 = attackFacing
	local v9 = 0

	if a3 then
		local v10 = a3.x or v3 + attackFacing
		local v11 = (a3.y or unit.y) + a2 * 0.5

		if bf.entityGroundPoint then
			v10, v11 = bf:entityGroundPoint(a3, a2)
		end

		local v12 = math.sqrt((v10 - v3)^2 + (v11 - v4)^2)

		if v12 > 0.001 then
			v8, v9 = (v10 - v3) / v12, (v11 - v4) / v12
		end

		if math.abs(v9) > M.MAX_SLOPE * math.abs(v8) then
			v8 = v8 < 0 and -1 or v8 > 0 and 1 or attackFacing
			v9 = (v9 < 0 and -1 or 1) * M.MAX_SLOPE

			local dist = math.sqrt(v8 * v8 + v9 * v9)

			v8, v9 = v8 / dist, v9 / dist
		end
	end

	local CleansingWave = require("src.ui.effects").cleansing_wave
	local v13
	local v14

	if v2 then
		v13, v14 = CleansingWave.tideAssetFor(bf, unit, v8, v9)
	else
		v13, v14 = CleansingWave.assetFor(bf, unit, v8, v9)
	end

	local projectiles = bf.assets and bf.assets.projectiles and bf.assets.projectiles[v13]
	local travelSpeed = projectiles and projectiles.travelSpeed or 90
	local opts = {
		cleansed = false,
		holdSpawnPosition = true,
		traveled = 0,
		alive = true,
		opaqueBottomAnchor = true,
		cleansingWave = true,
		frame = 1,
		battleSkillDamage = true,
		kind = "arrow",
		basicAttack = false,
		hitCount = 0,
		side = "ally",
		rot = 0,
		state = "growing",
		animT = 0,
		asset = v13,
		waveLook = v14 and v14 ~= "plain" and v14 or nil,
		owner = unit,
		awakeningCast = unit._awakening and unit._awakening.cast,
		chainCast = require("src.game.combat").chain_casting.capture(unit),
		x = v3,
		y = v7,
		startX = v3,
		startY = v7,
		vx = v8 * travelSpeed,
		vy = v9 * travelSpeed,
		dirX = v8,
		dirY = v9,
		groundLockedY = v4,
		depthY = unit.y,
		spawnDelay = a6 or 0,
		flipX = v8 < 0,
		scale = v1 * require("src.game.awakening").skillScale(unit),
		nativeScale = v1,
		animFrames = projectiles and projectiles.frames or 9,
		maxTravel = math.max(96, (unit.distance or 140) + 32) * (require("src.game.awakening").isV10(unit) and 1 or require("src.game.awakening").skillScale(unit)),
		dmg = a4 * (unit.skill.dmgMul or 1.1),
		hitTargets = a5 and a5.hitTargets or {},
		castBudget = a5
	}

	opts.maxTargets = 2

	M.alignGround(opts, projectiles)

	bf.projectiles = bf.projectiles or {}
	bf.projectiles[#bf.projectiles + 1] = opts

	if opts.waveLook and not a5 then
		CleansingWave.onRelease(bf, unit, opts)
	end

	return opts
end

function M.launchTriple(bf, unit, a1, a2, a3, a4)
	local v1 = {
		hitCount = 0,
		maxTargets = 3,
		allyCount = 0,
		hitTargets = {},
		allyTargets = {},
		maxAllies = require("src.game.awakening").healCapacity(unit, 2)
	}
	local v2 = {}
	local v3 = {
		{
			y = -5.5,
			x = -2,
			anim = 1.04,
			delay = 0.035
		},
		{
			y = 0.5,
			x = 1,
			anim = 0.93,
			delay = 0
		},
		{
			y = 5,
			x = -4,
			anim = 1.14,
			delay = 0.085
		}
	}

	for i = 1, 3 do
		local v4 = v3[i]
		local opts = M.launch(bf, unit, a1, a2, a3, a4, v1, v4.delay)
		local roll = (love.math.random() - 0.5) * 1.2
		local v5 = (v4.y + roll) * opts.scale
		local v6 = (v4.x + roll) * opts.scale

		opts.x = opts.x + opts.dirX * v6
		opts.startX = opts.x
		opts.waveAnimRate = v4.anim
		opts.groundLockedY = opts.groundLockedY + v5
		opts.startY = opts.startY + v5
		opts.depthY = opts.depthY + v5

		M.alignGround(opts, bf.assets and bf.assets.projectiles and bf.assets.projectiles[opts.asset])

		v2[i] = opts
	end

	if v2[2].waveLook then
		require("src.ui.effects").cleansing_wave.onRelease(bf, unit, v2[2])
	end

	return v2
end

function M.alignGround(opts, asset)
	local frame = asset and asset.bounds and asset.bounds[opts.frame or 1]
	local frame2 = frame and asset.floorRow and asset.floorRow[opts.frame or 1]

	if frame2 then
		opts.y = opts.groundLockedY - (frame2 - (frame.y + frame.h * 0.5)) * (opts.scale or 1)
	elseif frame then
		opts.y = opts.groundLockedY - frame.h * (opts.scale or 1) * 0.5
	end
end

local function fn1(bf, opts, asset, ally, a1)
	if not ally.colX or not ally.colY or not ally.colW or not ally.colH then
		return false
	end

	if ally.colX > opts.colX + opts.colW or ally.colX + ally.colW < opts.colX or ally.colY > opts.colY + opts.colH or ally.colY + ally.colH < opts.colY then
		return false
	end

	local getUnitAssetForAlly = a1 and bf.getUnitAssetForAlly and bf:getUnitAssetForAlly(ally) or not a1 and bf.getUnitAssetForEnemy and bf:getUnitAssetForEnemy(ally)

	return cannoneer_projectile.hitsOpaque(opts, asset, ally, getUnitAssetForAlly)
end

local function fn2(bf, opts, fn)
	for i, unit in ipairs(bf.enemies or {}) do
		if isUnitAlive(unit) and not opts.hitTargets[unit] and fn(unit, opts.owner, bf) then
			local v1 = unit.colX and unit.colX + unit.colW * 0.5 or unit.x
			local v2 = unit.colY and unit.colY + unit.colH * 0.5 or unit.y
			local v3 = v1 - opts.x
			local v4 = v2 - opts.y
			local v5 = v3 * opts.dirX + v4 * opts.dirY
			local dirX = math.abs(v3 * opts.dirY - v4 * opts.dirX)
			local scale = math.max(unit.colW or 16, unit.colH or 16) * 0.5 + 16 * opts.scale

			if v5 >= -scale and v5 <= opts.maxTravel - opts.traveled + scale and dirX <= scale then
				return true
			end
		end
	end

	return false
end

local function fn3(bf, opts, asset, fn, fn4)
	M.alignGround(opts, asset)
	cannoneer_projectile.geometry(opts, asset)

	local castBudget = opts.castBudget or opts

	if not opts.finishRequested and castBudget.hitCount < require("src.game.combat").branching_bloom.limit(bf, opts.owner, castBudget.maxTargets or 2) then
		for i, unit in ipairs(bf.enemies or {}) do
			if isUnitAlive(unit) and not opts.hitTargets[unit] and fn(unit, opts.owner, bf) and fn1(bf, opts, asset, unit, false) then
				opts.hitTargets[unit] = true
				castBudget.hitCount = castBudget.hitCount + 1

				local isBoss = unit.isBoss or unit.isFinalBoss or unit.finalBoss
				local v1

				if not isBoss and require("src.game.combat").wave_push.take(bf, opts.owner, unit) then
					v1 = {
						noImpactEffect = true,
						waveHop = true,
						height = 5,
						dur = 0.28,
						dist = require("src.game.awakening").param(opts.owner, "M26", "knockback_distance", 24),
						dirX = opts.dirX,
						dirY = opts.dirY
					}
				end

				if not require("src.game.combat").branching_bloom.extra(bf, opts.owner, castBudget.hitCount, castBudget.maxTargets or 2, unit, opts.dmg, fn4) then
					fn4(unit, opts.dmg, opts.owner, v1, {
						battleSkillDamage = true,
						awakeningCast = opts.awakeningCast,
						projectile = opts,
						chainCast = opts.chainCast or false
					})
				end

				if opts.waveLook then
					require("src.ui.effects").cleansing_wave.onHit(bf, opts, unit)
				end

				if castBudget.hitCount >= require("src.game.combat").branching_bloom.limit(bf, opts.owner, castBudget.maxTargets or 2) then
					opts.finishRequested = true

					break
				end
			end
		end

		if castBudget.hitCount > 0 and not fn2(bf, opts, fn) then
			opts.finishRequested = true
		end
	end

	local scale = opts.scale

	if opts.nativeScale and opts.nativeScale ~= scale then
		opts.scale = opts.nativeScale

		M.alignGround(opts, asset)
		cannoneer_projectile.geometry(opts, asset)
	end

	if opts.castBudget then
		M.support(bf, opts, asset)
	elseif not opts.cleansed then
		local CleansingWave = require("src.game.unit_abilities").cleansing_wave

		for j, unit2 in ipairs(bf.allies or {}) do
			if isUnitAlive(unit2) and CleansingWave.debuffKey(unit2) and fn1(bf, opts, asset, unit2, true) and CleansingWave.cleanseOne(unit2) then
				opts.cleansed = true

				if opts.waveLook then
					require("src.ui.effects").cleansing_wave.onCleanse(bf, opts, unit2)
				end

				break
			end
		end
	end

	if opts.scale ~= scale then
		opts.scale = scale

		M.alignGround(opts, asset)
		cannoneer_projectile.geometry(opts, asset)
	end
end

function M.support(bf, opts, asset)
	local castBudget = opts.castBudget

	if castBudget.allyCount >= castBudget.maxAllies then
		return
	end

	local scale = opts.scale

	if opts.nativeScale and opts.nativeScale ~= scale then
		opts.scale = opts.nativeScale

		M.alignGround(opts, asset)
		cannoneer_projectile.geometry(opts, asset)
	end

	local CleansingWave = require("src.game.unit_abilities").cleansing_wave
	local v1 = {
		nativeMaxTargets = 2,
		injured = 0,
		multi = true
	}

	for i, unit in ipairs(bf.allies or {}) do
		if isUnitAlive(unit) and not unit.isDecoyDummy and not unit.isGuardianGolem and (unit.hp or 0) < (unit.maxhp or 1) and not require("src.game.unit_abilities").dimensional_duel.separated(bf, opts.owner, unit) and fn1(bf, opts, asset, unit, true) then
			v1.injured = v1.injured + 1
		end
	end

	for j, unit2 in ipairs(bf.allies or {}) do
		local maxhp = unit2.maxhp or unit2.hp or 1

		if isUnitAlive(unit2) and not unit2.isDecoyDummy and not unit2.isGuardianGolem and not castBudget.allyTargets[unit2] and not require("src.game.unit_abilities").dimensional_duel.separated(bf, opts.owner, unit2) and (maxhp > (unit2.hp or 0) or CleansingWave.debuffKey(unit2)) and fn1(bf, opts, asset, unit2, true) then
			castBudget.allyTargets[unit2] = true
			castBudget.allyCount = castBudget.allyCount + 1

			local awakeningNativeHeal = require("src.game.awakening").nativeHeal(bf, opts.owner, unit2, math.max(1, math.floor(maxhp * 0.06 + 0.5)), v1)

			if awakeningNativeHeal > 0 then
				require("src.ui.effects").healing_feedback.apply(unit2, awakeningNativeHeal)
				require("src.ui.effects").healing_feedback.healerPlus(bf, unit2)
			end

			if opts.waveLook then
				require("src.ui.effects").cleansing_wave.onCleanse(bf, opts, unit2)
			end

			CleansingWave.cleanseOne(unit2)

			if require("src.game.awakening").param(opts.owner, "M25", "extra_cleanse_count") > 0 then
				CleansingWave.cleanseOne(unit2)
			end

			if castBudget.allyCount >= castBudget.maxAllies then
				break
			end
		end
	end

	if opts.scale ~= scale then
		opts.scale = scale

		M.alignGround(opts, asset)
		cannoneer_projectile.geometry(opts, asset)
	end
end

function M.update(bf, unit, a1, fn, fn4)
	if not unit.alive or a1 <= 0 then
		return
	end

	if unit.spawnDelay and unit.spawnDelay > 0 then
		local spawnDelay = math.min(a1, unit.spawnDelay)

		unit.spawnDelay = unit.spawnDelay - spawnDelay
		a1 = a1 - spawnDelay

		if a1 <= 0 then
			return
		end
	end

	unit.fxT = (unit.fxT or 0) + a1

	if unit.holdSpawnPosition then
		unit.holdSpawnPosition = nil

		return
	end

	local asset = bf.assets and bf.assets.projectiles and bf.assets.projectiles[unit.asset]

	if not asset then
		unit.alive = false

		return
	end

	local v1 = (asset.speed or 0.12) * (unit.waveAnimRate or 1)
	local growFrames = asset.growFrames or 6
	local loopFirst = asset.loopFirst or 3
	local loopFrames = asset.loopFrames or 3
	local goneFirst = asset.goneFirst or 7
	local v2 = (asset.goneFirst or 7) + (asset.goneFrames or 3) - 1
	local dist = math.sqrt(unit.vx * unit.vx + unit.vy * unit.vy)
	local v3 = a1

	while v3 > 1e-09 and unit.alive do
		local v4 = math.min(v3, 0.01, 0.5 / math.max(1, dist))

		v3 = v3 - v4

		if unit.state ~= "gone" then
			fn3(bf, unit, asset, fn, fn4)

			if unit.castBudget and not unit.castBudget.finishTravel and (unit.finishRequested or unit.castBudget.hitCount >= unit.castBudget.maxTargets or unit.traveled >= unit.maxTravel) then
				unit.castBudget.finishTravel = math.max(unit.traveled, growFrames * v1 * dist) + 36 * unit.scale
			end

			local v5 = dist * v4

			if unit.castBudget and unit.castBudget.finishTravel then
				v5 = math.min(v5, math.max(0, unit.castBudget.finishTravel - unit.traveled))
			end

			if unit.state == "post_hit_travel" then
				v5 = math.min(v5, unit.postRemaining)
			end

			unit.x = unit.x + unit.dirX * v5
			unit.groundLockedY = unit.groundLockedY + unit.dirY * v5
			unit.depthY = (unit.depthY or unit.startY) + unit.dirY * v5
			unit.traveled = unit.traveled + v5

			fn3(bf, unit, asset, fn, fn4)

			if unit.traveled >= unit.maxTravel then
				unit.finishRequested = true
			end

			if unit.state == "post_hit_travel" then
				unit.postRemaining = unit.postRemaining - v5

				if asset.loopFirst then
					unit.animT = unit.animT + v4
					unit.frame = loopFirst + math.floor((unit.animT + 1e-09) / v1) % loopFrames
				end

				if unit.postRemaining <= 1e-09 then
					unit.state, unit.frame, unit.animT = "gone", goneFirst, 0
				end
			else
				unit.animT = unit.animT + v4

				if unit.state ~= "growing" then
					unit.frame = loopFirst + math.floor((unit.animT + 1e-09) / v1) % loopFrames
				else
					unit.frame = math.min(growFrames, 1 + math.floor((unit.animT + 1e-09) / v1))

					if unit.animT + 1e-09 >= growFrames * v1 then
						unit.state, unit.frame, unit.animT = "flight", loopFirst, 0
					end
				end

				if unit.state == "flight" and unit.finishRequested and not unit.castBudget then
					unit.state, unit.postRemaining = "post_hit_travel", 36 * unit.scale
				end
			end
		else
			unit.animT = unit.animT + v4

			local v6 = goneFirst + math.floor((unit.animT + 1e-09) / v1)

			unit.frame = math.min(v2, v6)

			if v2 < v6 then
				unit.alive = false
			end
		end

		if unit.castBudget and unit.castBudget.finishTravel and unit.state ~= "gone" and unit.traveled >= unit.castBudget.finishTravel - 1e-09 then
			unit.state, unit.frame, unit.animT = "gone", goneFirst, 0
		end

		M.alignGround(unit, asset)
	end
end

return M
