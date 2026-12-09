-- Submodule: src.game.projectiles.combustion_blast_projectile

local M = {
	marker = function(a1)
		if not a1 then
			return nil
		end

		if a1._combustionMarker ~= nil then
			return a1._combustionMarker or nil
		end

		local attack3 = a1.quads and a1.quads.attack3 and a1.quads.attack3[7]

		if not attack3 or not a1.imageData then
			return nil
		end

		local qx, qy, qw, qh = attack3:getViewport()
		local v1 = 0
		local v2 = 0
		local v3 = 0

		for i = 0, qh - 1 do
			for j = 0, qw - 1 do
				local pxR, pxG, pxB, pxA = a1.imageData:getPixel(qx + j, qy + i)

				if pxA > 0 and math.floor(pxR * 255 + 0.5) == 235 and math.floor(pxG * 255 + 0.5) == 209 and math.floor(pxB * 255 + 0.5) == 10 then
					v1, v2, v3 = v1 + j + 0.5, v2 + i + 0.5, v3 + 1
				end
			end
		end

		a1._combustionMarker = v3 > 0 and {
			x = v1 / v3,
			y = v2 / v3
		} or false

		return a1._combustionMarker or nil
	end
}

function M.launch(bf, unit, a1, a2, a3, a4)
	local v1 = M.marker(a1)

	if not v1 or not a3 then
		return nil
	end

	local scale = a2 / math.max(1, a1.frameH or 32)
	local frameW = a1.frameW or 40
	local v2 = (unit.facing or 1) < 0 and -1 or 1
	local v3 = _G.__slotBattleSpriteAirLift and _G.__slotBattleSpriteAirLift(unit, a2) or 0
	local v4 = math.floor((unit.x or 0) - frameW * scale * 0.5) + (v2 > 0 and v1.x or frameW - v1.x) * scale + require("src.ui.widgets").sprite_anchor.turnShift(unit, a1, scale)
	local v5 = math.floor((unit.y or 0) - v3 - a2 * 0.5) + v1.y * scale - (unit._jumpYOffset or 0)
	local hitShake = unit.hitShake

	if hitShake and hitShake.t and hitShake.dur then
		local dur = math.max(0, math.min(1, hitShake.t / math.max(0.001, hitShake.dur)))

		v4 = v4 + math.floor((hitShake.amp or 2) * (1 - dur) + 0.5) * (math.floor(hitShake.t * 60) % 2 == 0 and -1 or 1)
	end

	local v6 = a3.colX and a3.colW and a3.colX + a3.colW * 0.5 or a3.x or v4 + v2
	local v7 = a3.colY and a3.colH and a3.colY + a3.colH * 0.5 or a3.y or v5
	local v8 = v6 - v4
	local v9 = v7 - v5
	local dist = math.sqrt(v8 * v8 + v9 * v9)

	if dist < 0.0001 then
		v8, v9, dist = v2, 0, 1
	end

	local nx, ny = v8 / dist, v9 / dist
	local CombustionBlastProjectile = bf.assets and bf.assets.projectiles and bf.assets.projectiles.CombustionBlastProjectile
	local effects = unit.primarySkillDef and unit.primarySkillDef.effects or {}
	local v10 = {
		frame = 1,
		holdSpawnPosition = true,
		side = "ally",
		life = 2.5,
		asset = "CombustionBlastProjectile",
		combustionBlast = true,
		battleSkillDamage = true,
		animT = 0,
		kind = "projectile",
		animFrames = 4,
		state = "flight",
		alive = true,
		owner = unit,
		awakeningCast = unit._awakening and unit._awakening.cast,
		chainCast = require("src.game.combat").chain_casting.capture(unit),
		x = v4,
		y = v5,
		startX = v4,
		startY = v5,
		vx = nx * (CombustionBlastProjectile and CombustionBlastProjectile.travelSpeed or 220),
		vy = ny * (CombustionBlastProjectile and CombustionBlastProjectile.travelSpeed or 220),
		dirX = nx,
		dirY = ny,
		rot = math.atan2(ny, nx),
		scale = scale,
		hitTargets = {},
		baseATK = a4,
		dmg = a4 * (unit.skill.dmgMul or 1),
		maxTargets = unit.skill.maxTargets or 3,
		splashRadius = unit.skill.radius or 65,
		explosionMul = effects.explosionMul or 0.8
	}

	bf.projectiles = bf.projectiles or {}
	bf.projectiles[#bf.projectiles + 1] = v10

	require("src.ui.effects").combustion_blast.launchFlash(bf, v10)

	return v10
end

function M.startAfterglow(fx)
	if fx.state == "combustion_afterglow" then
		return
	end

	fx.state, fx.visualOnly = "combustion_afterglow", true
	fx._combustionAfterglow = {
		dur = 0.18,
		t = 0,
		x = fx.x,
		y = fx.y,
		alpha = fx.alpha or 1,
		distance = math.max(12, math.min(22, 10 * (fx.scale or 1)))
	}
	fx.vx, fx.vy = 0, 0
	fx.life = math.max(fx.life or 0, 0.23)
end

function M.updateAfterglow(unit, a1)
	local combustionAfterglow = unit._combustionAfterglow

	if not combustionAfterglow then
		return
	end

	combustionAfterglow.t = math.min(combustionAfterglow.dur, combustionAfterglow.t + math.max(0, a1))

	local v1 = combustionAfterglow.t / combustionAfterglow.dur
	local v2 = combustionAfterglow.distance * (1 - (1 - v1)^2)

	unit.x, unit.y = combustionAfterglow.x + (unit.dirX or 1) * v2, combustionAfterglow.y + (unit.dirY or 0) * v2

	local v3 = math.max(0, math.min(1, (v1 - 0.15) / 0.85))

	unit.alpha = combustionAfterglow.alpha * (1 - v3 * v3 * (3 - 2 * v3))

	if v1 >= 1 then
		unit.alive = false
	end
end

return M
