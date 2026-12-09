-- Submodule: src.game.projectiles.timed_keg

local gunslinger_bullet = require("src.game.projectiles.gunslinger_bullet")
local grenadier_bomb = require("src.game.projectiles.grenadier_bomb")

local M = {
	anchor = function(a1, unit, a2)
		local getUnitAssetForEnemy = a1.getUnitAssetForEnemy and a1:getUnitAssetForEnemy(unit)
		local name = unit.anim and unit.anim.name or "idle"

		if getUnitAssetForEnemy and getUnitAssetForEnemy.animations and not getUnitAssetForEnemy.animations[name] then
			name = "idle"
		end

		local frames = math.max(1, math.min(unit.anim and unit.anim.frame or 1, getUnitAssetForEnemy and getUnitAssetForEnemy.animations and getUnitAssetForEnemy.animations[name] and getUnitAssetForEnemy.animations[name].frames or 1))
		local quads = getUnitAssetForEnemy and getUnitAssetForEnemy.quads and getUnitAssetForEnemy.quads[name] and getUnitAssetForEnemy.quads[name][frames]
		local bounds = getUnitAssetForEnemy and getUnitAssetForEnemy.bounds and getUnitAssetForEnemy.bounds[name] and getUnitAssetForEnemy.bounds[name][frames]

		if quads and bounds and getUnitAssetForEnemy.imageData and unit.colX and unit.colY and unit.colW and unit.colH then
			getUnitAssetForEnemy._kegAnchors = getUnitAssetForEnemy._kegAnchors or {}

			local v1 = name .. ":" .. frames
			local kegAnchors = getUnitAssetForEnemy._kegAnchors[v1]

			if not kegAnchors then
				local qx, qy, qw, qh = quads:getViewport()
				local v2 = qh
				local v3 = -1
				local v4 = qw
				local v5 = -1

				for i = 0, qh - 1 do
					local v6 = qw
					local v7 = -1

					for j = 0, qw - 1 do
						local pxR, pxG, pxB, pxA = getUnitAssetForEnemy.imageData:getPixel(qx + j, qy + i)

						if pxA > 0 then
							v6 = math.min(v6, j)
							v7 = math.max(v7, j)
						end
					end

					if v7 >= 0 then
						v2 = math.min(v2, i)
						v3 = i
						v4, v5 = v6, v7
					end
				end

				kegAnchors = v3 >= 0 and {
					x = (v4 + v5 + 1) * 0.5,
					y = (v2 + v3 + 1) * 0.5
				} or false
				getUnitAssetForEnemy._kegAnchors[v1] = kegAnchors
			end

			if kegAnchors then
				local v8 = unit.colW / math.max(1, bounds.w)
				local v9 = unit.colH / math.max(1, bounds.h)
				local dx = kegAnchors.x - bounds.x

				if (unit.facing or -1) < 0 then
					dx = bounds.w - dx
				end

				return unit.colX + dx * v8, unit.colY + (kegAnchors.y - bounds.y) * v9
			end
		end

		return unit.colX and unit.colX + (unit.colW or 0) * 0.5 or unit.x or 0, unit.colY and unit.colY + (unit.colH or 0) * 0.5 or unit.y or 0
	end
}

function M.launch(bf, unit, a1, a2, target, a3)
	local v1, v2 = gunslinger_bullet.anchor(unit, a1, a2, 6, 177, 210, 218, "attack2")
	local v3, v4 = M.anchor(bf, target, a2)
	local v5 = math.sqrt((v3 - v1)^2 + (v4 - v2)^2)
	local v6 = {
		animT = 0,
		alive = true,
		maxTargets = 3,
		side = "ally",
		holdSpawnPosition = true,
		state = "flight",
		battleSkillDamage = true,
		frame = 1,
		kind = "projectile",
		basicAttack = false,
		hitCount = 0,
		flightT = 0,
		grenadierBomb = true,
		fuse = 1.5,
		attachedT = 0,
		rot = 0,
		asset = "TimedKeg",
		timedKeg = true,
		animFrames = 8,
		owner = unit,
		awakeningCast = unit._awakening and unit._awakening.cast,
		chainCast = require("src.game.combat").chain_casting.capture(unit),
		target = target,
		primary = target,
		x = v1,
		y = v2,
		startX = v1,
		startY = v2,
		endX = v3,
		endY = v4,
		scale = a2 / (a1.frameH or 32),
		flightDur = math.max(0.35, math.min(0.85, v5 / 240)),
		arcHeight = math.max(20, math.min(55, v5 * 0.25)),
		dmg = a3 * (unit.skill.dmgMul or 1.1),
		knockback = {
			dist = 12
		},
		hitTargets = {}
	}

	bf.projectiles = bf.projectiles or {}
	bf.projectiles[#bf.projectiles + 1] = v6

	return v6
end

local function fn1(a1, unit)
	unit.state, unit.asset, unit.frame, unit.animFrames, unit.animT = "explode", "TimedKegExplosion", 1, 6, 0

	require("src.audio.procedural_audio").playBigGrenadeExplosion(a1.assets, a1.ui)
end

function M.blink(self)
	if self.state ~= "attached" then
		return 0
	end

	local attachedT = math.max(0, math.min(self.fuse, self.attachedT or 0))
	local v1 = 1.5 * attachedT + 8.5 * attachedT * attachedT / (2 * self.fuse)

	return (0.5 - 0.5 * math.cos(v1 * math.pi * 2))^3
end

function M.update(self, unit, a1, a2, a3, a4)
	if not unit.alive or a1 <= 0 then
		return
	end

	local projectiles = self.assets and self.assets.projectiles or {}

	if unit.state ~= "explode" and (not unit.target or not unit.target.alive or unit.target.dying or not ((unit.target.hp or 1) > 0)) then
		fn1(self, unit)

		return
	end

	if unit.holdSpawnPosition then
		unit.holdSpawnPosition = nil

		return
	end

	if unit.state == "flight" then
		unit.flightT = math.min(unit.flightDur, unit.flightT + a1)

		local v1 = unit.flightT / unit.flightDur
		local v2, v3 = M.anchor(self, unit.target, unit.scale * 32)

		unit.x = math.floor(unit.startX + (v2 - unit.startX) * v1 + 0.5)
		unit.y = math.floor(unit.startY + (v3 - unit.startY) * v1 - 4 * unit.arcHeight * v1 * (1 - v1) + 0.5)
		unit.frame = math.floor(unit.flightT / 0.1) % 8 + 1

		if v1 >= 1 then
			unit.state, unit.frame, unit.animFrames, unit.attachedT = "attached", 1, 8, 0
			unit.x, unit.y = math.floor(v2 + 0.5), math.floor(v3 + 0.5)
		end

		return
	end

	if unit.state == "attached" then
		local v4, v5 = M.anchor(self, unit.target, unit.scale * 32)

		unit.x, unit.y = math.floor(v4 + 0.5), math.floor(v5 + 0.5)
		unit.attachedT = math.min(unit.fuse, unit.attachedT + a1)

		if unit.attachedT >= unit.fuse then
			fn1(self, unit)
		end

		return
	end

	local TimedKegExplosion = projectiles.TimedKegExplosion
	local speed = TimedKegExplosion and TimedKegExplosion.speed or 0.1
	local v6 = unit.animT + a1

	if unit.frame < 2 and speed <= v6 then
		v6 = speed
	end

	unit.animT, unit.frame = v6, math.floor(v6 / speed) + 1

	if unit.frame > 6 then
		unit.alive = false

		return
	end

	grenadier_bomb.geometry(unit, TimedKegExplosion)

	if unit.frame == 2 then
		grenadier_bomb.explosionDamage(self, unit, TimedKegExplosion, a2, a3, a4)
	end
end

return M
