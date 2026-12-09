-- Submodule: src.game.projectiles.call_of_the_plains

local cannoneer_projectile = require("src.game.projectiles.cannoneer_projectile")
local cleansing_wave = require("src.game.projectiles.cleansing_wave")

local M = {
	launch = function(bf, unit, a1, a2, a3, a4)
		local scale = a2 / (a1 and a1.frameH or 32)
		local v1 = 1
		local v2 = a3 and a3.x or unit.x
		local area = bf.area or {
			x = math.min(unit.x, v2) - 160,
			w = math.abs(v2 - unit.x) + 320
		}
		local v3 = 32 * scale
		local v4 = math.min(area.x - 6 * scale, unit.x - v3)
		local v5 = unit.y + a2 * 0.5

		if bf.entityGroundPoint then
			local v6, v7 = bf:entityGroundPoint(unit, a2)

			v5 = v7
		end

		local PlainsHorse = bf.assets and bf.assets.projectiles and bf.assets.projectiles.PlainsHorse
		local travelSpeed = PlainsHorse and PlainsHorse.travelSpeed or 120
		local roll = (0.02 + love.math.random() * 0.02) * (love.math.random() < 0.5 and -1 or 1)
		local Stage6Rift = require("src.game.combat").stage6_rift
		local v8 = Stage6Rift.entityLane(bf, unit, a2)
		local horseCount = unit.skill.horseCount or 2
		local branchingBloomRatio = require("src.game.combat").branching_bloom.ratio(bf, unit) > 0
		local v9 = {
			hitCount = 0,
			hitTargets = {},
			maxTargets = unit.skill.maxTargets or 3,
			knockbackOnce = unit.skill.knockbackOncePerTarget == true
		}
		local v10 = {}

		bf.projectiles = bf.projectiles or {}

		local v11 = horseCount + (branchingBloomRatio and 1 or 0)

		local function fn1(a5)
			if a5 > horseCount then
				return -(horseCount + 1) * 4 * scale
			end

			return (horseCount == 2 and (a5 == 1 and -5 or 5) or (a5 - (horseCount + 1) * 0.5) * 7) * scale
		end

		local v12 = 0

		if bf.getRosterClamp then
			local v13, v14, v15, v16 = bf:getRosterClamp()
			local v17 = v15 + (v5 - unit.y)
			local v18 = v16 + (v5 - unit.y)

			if v17 < v18 then
				local v19 = fn1(1)
				local v20 = fn1(1)

				for i = 2, v11 do
					v19 = math.min(v19, fn1(i))
					v20 = math.max(v20, fn1(i))
				end

				local v21 = v17 - (v5 + v19)
				local v22 = v18 - (v5 + v20)

				v12 = v21 <= v22 and math.min(v22, math.max(v21, 0)) or (v21 + v22) * 0.5
			end
		end

		for j = 1, v11 do
			local v23 = travelSpeed * (1 + roll * (j % 2 == 1 and 1 or -1) * (j <= 2 and 1 or 0.5))
			local v24 = fn1(j) + v12
			local v25 = ((j - 1) * 2 + (j == 4 and 1 or 0)) % 6

			if v8 then
				local px, py = Stage6Rift.clampGroundPointToLane(bf, v8, unit.x, v5 + v24)

				v24 = py - v5
			end

			local v26 = {
				traveled = 0,
				holdSpawnPosition = true,
				opaqueBottomAnchor = true,
				kind = "arrow",
				basicAttack = false,
				exactSpritePosition = true,
				plainsHorse = true,
				side = "ally",
				rot = 0,
				vy = 0,
				asset = "PlainsHorse",
				dirY = 0,
				battleSkillDamage = true,
				animFrames = 6,
				alive = true,
				branchingBloomHorse = horseCount < j,
				alternateHorseCoat = j == 2,
				horseCoat = j,
				owner = unit,
				awakeningCast = unit._awakening and unit._awakening.cast,
				chainCast = require("src.game.combat").chain_casting.capture(unit),
				x = v4,
				y = v5 + v24,
				groundLockedY = v5 + v24,
				depthY = unit.y + v24,
				stage6Lane = v8,
				dirX = v1,
				vx = v1 * v23,
				flipX = v1 < 0,
				scale = scale,
				frame = v25 + 1,
				animT = v25 * (PlainsHorse and PlainsHorse.speed or 0.09),
				spawnDelay = (j - 1) * 0.1,
				hoofbeatLeader = j == 1,
				maxTravel = area.x + area.w + v3 - v4,
				castBudget = v9,
				hitTargets = v9.hitTargets,
				contactTargets = {},
				dmg = a4 * (unit.skill.dmgMul or 1.2)
			}

			cleansing_wave.alignGround(v26, PlainsHorse)

			v10[j] = v26
			bf.projectiles[#bf.projectiles + 1] = v26
		end

		return v10
	end,
	contact = function(bf, opts, a1, fn, fn2)
		local castBudget = opts.castBudget

		if not cannoneer_projectile.geometry(opts, a1) then
			return
		end

		opts.contactTargets = opts.contactTargets or {}

		for i, enemy in ipairs(bf.enemies or {}) do
			if enemy.alive and not enemy.dying and (enemy.hp or 0) > 0 and not opts.contactTargets[enemy] and fn(enemy, opts.owner, bf) and (not castBudget.knockbackOnce or not castBudget.hitTargets[enemy]) and (opts.branchingBloomHorse and not castBudget.hitTargets[enemy] and castBudget.hitCount == castBudget.maxTargets or not opts.branchingBloomHorse and (castBudget.hitTargets[enemy] or castBudget.hitCount < castBudget.maxTargets)) and (not opts.stage6Lane or require("src.game.combat").stage6_rift.entityLane(bf, enemy) == opts.stage6Lane) and enemy.colX and enemy.colY and enemy.colW and enemy.colH and enemy.colX <= opts.colX + opts.colW and enemy.colX + enemy.colW >= opts.colX and enemy.colY <= opts.colY + opts.colH and enemy.colY + enemy.colH >= opts.colY then
				local getUnitAssetForEnemy = bf.getUnitAssetForEnemy and bf:getUnitAssetForEnemy(enemy)

				if cannoneer_projectile.hitsOpaque(opts, a1, enemy, getUnitAssetForEnemy) then
					local v1
					local isBoss = enemy.isBoss or enemy.isFinalBoss or enemy.finalBoss

					if not isBoss and enemy ~= castBudget.bloomTarget and (castBudget.hitTargets[enemy] or castBudget.hitCount < castBudget.maxTargets) and (castBudget.knockbackOnce or (enemy._plainsHorseKnockbackT or 0) <= 0) and require("src.game.combat").wave_push.take(bf, opts.owner, enemy) then
						v1 = {
							dist = 24,
							noImpactEffect = true,
							waveHop = true,
							height = 5,
							dur = 0.28,
							dirY = 0,
							dirX = opts.dirX
						}

						if not castBudget.knockbackOnce then
							enemy._plainsHorseKnockbackT = 0.3
						end
					end

					if v1 or isBoss then
						opts.contactTargets[enemy] = true
					end

					if not castBudget.hitTargets[enemy] then
						castBudget.hitTargets[enemy] = true
						castBudget.hitCount = castBudget.hitCount + 1

						if require("src.game.combat").branching_bloom.extra(bf, opts.owner, castBudget.hitCount, castBudget.maxTargets, enemy, opts.dmg, fn2) then
							castBudget.bloomTarget = enemy
							opts.contactTargets[enemy] = true
						else
							fn2(enemy, opts.dmg, opts.owner, v1, {
								battleSkillDamage = true,
								basicAttack = false,
								awakeningCast = opts.awakeningCast,
								projectile = opts,
								chainCast = opts.chainCast or false
							})

							if not require("src.game.awakening").canMoveTarget(enemy) then
								require("src.game.awakening").extra(bf, opts.owner, enemy, (opts.owner.dmg or 0) * require("src.game.awakening").param(opts.owner, "H17", "immune_target_additional_atk_pct") / 100)
							end
						end
					elseif v1 then
						v1.t = 0
						enemy._kb = v1
					end
				end
			end
		end
	end
}

function M.update(bf, unit, a1, a2, a3)
	if not unit.alive or a1 <= 0 then
		return
	end

	local spawnDelay = math.min(a1, unit.spawnDelay or 0)

	unit.spawnDelay = (unit.spawnDelay or 0) - spawnDelay
	a1 = a1 - spawnDelay

	if a1 <= 0 then
		return
	end

	if unit.holdSpawnPosition then
		unit.holdSpawnPosition = nil

		return
	end

	local asset = bf.assets and bf.assets.projectiles and bf.assets.projectiles[unit.asset]

	if not asset then
		unit.alive = false

		return
	end

	local vx = math.abs(unit.vx)
	local traveled = math.floor(unit.traveled / math.max(1, vx * 0.18))
	local v1 = a1

	while v1 > 1e-09 and unit.alive do
		local v2 = math.min(v1, 0.01, 0.5 / math.max(1, vx))

		v1 = v1 - v2

		cleansing_wave.alignGround(unit, asset)
		M.contact(bf, unit, asset, a2, a3)

		local traveled2 = math.min(vx * v2, unit.maxTravel - unit.traveled)

		unit.x = unit.x + unit.dirX * traveled2
		unit.traveled = unit.traveled + traveled2
		unit.animT = unit.animT + v2
		unit.frame = 1 + math.floor((unit.animT + 1e-09) / (asset.speed or 0.09)) % 6

		cleansing_wave.alignGround(unit, asset)
		M.contact(bf, unit, asset, a2, a3)

		if unit.traveled >= unit.maxTravel - 1e-09 then
			unit.alive = false
		end
	end

	if unit.hoofbeatLeader and unit.alive and bf.area and unit.x >= bf.area.x and unit.x <= bf.area.x + bf.area.w and traveled < math.floor(unit.traveled / math.max(1, vx * 0.18)) then
		local cameraShake = bf.cameraShake

		if (cameraShake and (cameraShake.ampY or 0) * math.max(0, 1 - (cameraShake.t or 0) / math.max(0.001, cameraShake.dur or 0.1)) or 0) < 0.65 then
			bf.cameraShake = {
				dur = 0.08,
				t = 0,
				ampY = 0.65
			}
		end
	end
end

return M
