-- Submodule: src.game.projectiles.grenadier_bomb

local gunslinger_bullet = require("src.game.projectiles.gunslinger_bullet")

local M = {}

local function clamp(val, minVal, maxVal)
	return math.max(minVal, math.min(maxVal, val))
end

local function fn1(unit, flightAsset)
	local frame = flightAsset and flightAsset.bounds and flightAsset.bounds[unit.frame]
	local v1 = (frame and frame.w or 16) * unit.scale
	local v2 = (frame and frame.h or 16) * unit.scale

	if unit.state == "explode" and unit.groundY then
		unit.y = math.floor(unit.groundY - v2 * 0.5 + 0.5)
	end

	unit.colX, unit.colY, unit.colW, unit.colH = unit.x - v1 * 0.5, unit.y - v2 * 0.5, v1, v2
end

local function fn2(skill, flightAsset, enemy, fn)
	if not enemy.colX or not enemy.colY or not enemy.colW or not enemy.colH then
		return false
	end

	if skill.colX >= enemy.colX + enemy.colW or skill.colX + skill.colW <= enemy.colX or skill.colY >= enemy.colY + enemy.colH or skill.colY + skill.colH <= enemy.colY then
		return false
	end

	return fn(skill, flightAsset, enemy)
end

function M.launch(bf, a1, a2, a3, a4, damage, a5, opts)
	opts = opts or {}

	local grenadierTarget = opts.grenadierTarget

	if grenadierTarget then
		if bf.entityGroundPoint then
			a3, a4 = bf:entityGroundPoint(grenadierTarget, (a5 or 1) * 32)
		elseif grenadierTarget.colY and grenadierTarget.colH then
			a4 = grenadierTarget.colY + grenadierTarget.colH
		end
	end

	local v1 = math.sqrt((a3 - a1)^2 + (a4 - a2)^2)
	local v2 = {
		animT = 0,
		alive = true,
		holdSpawnPosition = true,
		frame = 1,
		kind = "projectile",
		hitCount = 0,
		flightT = 0,
		grenadierBomb = true,
		side = "ally",
		rot = 0,
		asset = "GrenadierBomb",
		battleSkillDamage = false,
		state = "flight",
		animFrames = 4,
		x = a1,
		y = a2,
		startX = a1,
		startY = a2,
		endX = a3,
		endY = a4,
		groundY = a4,
		flightDur = clamp(v1 / 200, 0.35, 0.85),
		arcHeight = clamp(v1 * 0.35, 24, 65),
		owner = opts.owner,
		chainCast = opts.chainCast or require("src.game.combat").chain_casting.capture(opts.owner),
		target = opts.grenadierTarget,
		dmg = damage,
		scale = a5 or 1,
		hitTargets = {},
		basicAttack = opts.basicAttack,
		basicAttackAtkMul = opts.basicAttackAtkMul,
		knockback = opts.knockback,
		crossfireAttack = opts.crossfireAttack
	}

	bf.projectiles = bf.projectiles or {}
	bf.projectiles[#bf.projectiles + 1] = v2

	require("src.game.awakening").projectile(bf, v2, grenadierTarget)

	return v2
end

function M.launchConcussion(bf, unit, a1, a2, a3, a4)
	local v1, v2 = gunslinger_bullet.anchor(unit, a1, a2, 4, 40, 38, 37, "attack2")
	local v3 = M.launch(bf, v1, v2, a3.x, a3.y, a4 * (unit.skill.dmgMul or 1.4), a2 / (a1 and a1.frameH or 32), {
		owner = unit,
		awakeningCast = unit._awakening and unit._awakening.cast,
		chainCast = require("src.game.combat").chain_casting.capture(unit),
		grenadierTarget = a3
	})

	v3.asset, v3.flightAsset, v3.explosionAsset = "ConcussionBomb", "ConcussionBomb", "ConcussionBombExplosion"
	v3.concussionBomb, v3.battleSkillDamage = true, true
	v3.maxTargets, v3.stunDur = tonumber(unit.skill.maxTargets) or 3, unit.skill.stunDur or 0.5

	return v3
end

local function fn3(unit, explosionAsset)
	unit.state, unit.asset, unit.frame, unit.animFrames, unit.animT = "explode", unit.explosionAsset or "GrenadierExplosion", 1, 6, 0
	unit.primary = unit.target

	fn1(unit, explosionAsset)
end

local function fn4(bf, skill, flightAsset, fn, fn5, fn6)
	fn1(skill, flightAsset)

	local list = {}

	for i, enemy in ipairs(bf.enemies or {}) do
		if not skill.hitTargets[enemy] and fn(enemy, skill.owner, bf) and fn2(skill, flightAsset, enemy, fn5) then
			list[#list + 1] = {
				unit = enemy,
				index = i,
				distance = ((enemy.x or 0) - skill.x)^2 + ((enemy.y or 0) - skill.y)^2
			}
		end
	end

	table.sort(list, function(a, b)
		if a.unit == b.unit then
			return false
		end

		if a.unit == skill.primary then
			return true
		end

		if b.unit == skill.primary then
			return false
		end

		if a.distance == b.distance then
			return a.index < b.index
		end

		return a.distance < b.distance
	end)

	for j, item in ipairs(list) do
		if skill.hitCount >= (skill.battleSkillDamage and require("src.game.combat").branching_bloom.limit(bf, skill.owner, skill.maxTargets or 4) or skill.maxTargets or 4) then
			break
		end

		local unit = item.unit

		if skill.basicAttack and not skill.basicAttackCounted then
			skill.dmg = __slotPrepareClassTrainingBasicAttack(skill.owner, unit, skill.dmg, skill.basicAttackAtkMul or 1, bf)
			skill.basicAttackCounted = true
		end

		skill.hitTargets[unit], skill.hitCount = true, skill.hitCount + 1

		local v1 = skill.concussionBomb and require("src.game.unit_abilities").timed_keg.hasDebuff(unit)

		if not skill.battleSkillDamage or not require("src.game.combat").branching_bloom.extra(bf, skill.owner, skill.hitCount, skill.maxTargets or 4, unit, skill.dmg, fn6) then
			fn6(unit, skill.dmg, skill.owner, skill.knockback, {
				explosion = true,
				basicAttack = skill.basicAttack == true,
				projectile = skill,
				awakeningAction = skill.awakeningAction,
				awakeningCast = skill.awakeningCast,
				impactX = skill.x,
				impactY = skill.y,
				explosionRadius = math.min(30, (skill.colW or 60) * 0.5, (skill.colH or 60) * 0.5),
				chainCast = skill.chainCast or false,
				battleSkillDamage = skill.battleSkillDamage == true,
				crossfireAttack = skill.crossfireAttack
			})

			if v1 and unit.alive and not unit.dying then
				unit.stunT = math.max(unit.stunT or 0, skill.stunDur or 0.5)
			end
		end
	end
end

function M.update(bf, unit, a1, fn, fn5, fn6)
	if unit.timedKeg then
		return require("src.game.projectiles").timed_keg.update(bf, unit, a1, fn, fn5, fn6)
	end

	if not unit.alive or a1 <= 0 then
		return
	end

	if unit.holdSpawnPosition then
		unit.holdSpawnPosition = nil

		return
	end

	local projectiles = bf.assets and bf.assets.projectiles or {}
	local flightAsset = projectiles[unit.flightAsset or "GrenadierBomb"]
	local explosionAsset = projectiles[unit.explosionAsset or "GrenadierExplosion"]

	if unit.state == "flight" then
		unit.flightT = math.min(unit.flightDur, unit.flightT + a1)

		local v1 = unit.flightT / unit.flightDur

		unit.x = math.floor(unit.startX + (unit.endX - unit.startX) * v1 + 0.5)
		unit.frame = math.floor(unit.flightT / (flightAsset and flightAsset.speed or 0.1)) % 4 + 1

		local frame = flightAsset and flightAsset.bounds[unit.frame]
		local v2 = (frame and frame.h or 16) * unit.scale * 0.5

		unit.y = math.floor(unit.startY + (unit.endY - v2 - unit.startY) * v1 - 4 * unit.arcHeight * v1 * (1 - v1) + 0.5)

		fn1(unit, flightAsset)

		if unit.flightT >= unit.flightDur then
			fn3(unit, explosionAsset)
			require("src.game.awakening").explosionStarted(bf, unit, explosionAsset)

			if not unit.concussionBomb then
				require("src.audio.procedural_audio").playGrenadeExplosion(bf.assets, bf.ui)
			else
				require("src.audio.procedural_audio").playBigGrenadeExplosion(bf.assets, bf.ui)
			end
		end

		return
	end

	local flightAsset2 = explosionAsset
	local speed = flightAsset2 and flightAsset2.speed or 0.1
	local v3 = unit.animT + a1

	if unit.frame < 2 and speed <= v3 then
		v3 = speed
	end

	unit.animT = v3
	unit.frame = math.floor(v3 / speed) + 1

	if unit.frame > 6 then
		unit.alive = false

		return
	end

	fn1(unit, flightAsset2)

	if unit.frame == 2 then
		fn4(bf, unit, flightAsset2, fn, fn5, fn6)
	end
end

M.explosionDamage = fn4
M.geometry = fn1

return M
