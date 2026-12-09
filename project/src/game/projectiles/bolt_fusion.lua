-- Submodule: src.game.projectiles.bolt_fusion

local gunslinger_bullet = require("src.game.projectiles.gunslinger_bullet")

local M = {
	GROW = 0.08,
	REACH = 6,
	LIFE = 4,
	SIZE = 2,
	MUL = 2.4,
	GIANT = 180,
	FAST = 270,
	SLOW = 75,
	matches = function(a1)
		return gunslinger_bullet.isForbiddenMage(a1)
	end,
	setSpeed = function(fx, a1)
		fx.speedStart, fx.speedFinal = a1, a1
		fx.vx, fx.vy = (fx.dirX or 1) * a1, (fx.dirY or 0) * a1
	end
}

function M.launched(bf, a1, a2)
	if not bf or not bf.projectiles or not M.matches(a1) then
		return nil
	end

	for i = #bf.projectiles, 1, -1 do
		local projectiles = bf.projectiles[i]

		if projectiles.owner == a1 and projectiles.asset == "ForbiddenMageProjectile" and projectiles.basicAttack and not projectiles.boltFusion then
			return M.tag(projectiles, a1, a2)
		end
	end

	return nil
end

function M.tag(fx, a1, a2)
	local v1 = a1._boltFusionFast == true

	a1._boltFusionFast = not v1
	a1._boltFusionSeq = (a1._boltFusionSeq or 0) + 1
	fx.boltFusion, fx.boltFusionTarget, fx.boltFusionSeq = v1 and "fast" or "slow", a2, a1._boltFusionSeq

	M.setSpeed(fx, v1 and M.FAST or M.SLOW)

	if not v1 then
		fx.life = math.max(fx.life or 0, M.LIFE)
	end

	return fx
end

function M.flying(unit)
	return unit.alive ~= false and (unit.state == nil or unit.state == "flight") and not unit.visualOnly
end

function M.caught(proj, proj2)
	local v1 = (proj.x or 0) - (proj2.x or 0)
	local v2 = (proj.y or 0) - (proj2.y or 0)
	local dirX = proj2.dirX or 1
	local dirY = proj2.dirY or 0
	local v3 = M.REACH * (proj2.scale or 1)

	return v3 >= v1 * dirX + v2 * dirY and math.abs(v2 * dirX - v1 * dirY) <= v3 * 1.5
end

function M.fuse(proj, unit, a1, a2)
	local scale = proj.scale or 1

	proj.dmg = ((proj.dmg or 0) + (unit.dmg or 0)) * M.MUL / 2
	proj.boltFusion, proj.boltFusionX, proj.boltFusionY, proj.boltFusionBase = "giant", proj.x, proj.y, scale
	proj.growFrom, proj.growTo, proj.growDur, proj.growT = scale, scale * M.SIZE, M.GROW, 0

	if a1 and a2 then
		local v1 = a1 - (proj.x or 0)
		local v2 = a2 - (proj.y or 0)
		local dist = math.sqrt(v1 * v1 + v2 * v2)

		if dist > 1e-06 then
			proj.dirX, proj.dirY, proj.rot = v1 / dist, v2 / dist, math.atan2(v2, v1)
		end
	end

	M.setSpeed(proj, M.GIANT)

	unit.alive, unit.boltFusion = false, "fused"

	return proj
end

function M.update(bf)
	local projectiles = bf and bf.projectiles

	if not projectiles then
		return
	end

	for i, unit in ipairs(projectiles) do
		if unit.boltFusion == "fast" and M.flying(unit) then
			for j, unit2 in ipairs(projectiles) do
				if unit2.boltFusion == "slow" and unit2.owner == unit.owner and unit2.boltFusionTarget == unit.boltFusionTarget and (unit2.boltFusionSeq or 0) < (unit.boltFusionSeq or 0) and M.flying(unit2) and M.caught(unit2, unit) then
					local boltFusionTarget = unit.boltFusionTarget
					local v1
					local v2

					if boltFusionTarget and boltFusionTarget.alive and boltFusionTarget.colX and boltFusionTarget.colW and boltFusionTarget.colY and boltFusionTarget.colH then
						v1, v2 = boltFusionTarget.colX + boltFusionTarget.colW / 2, boltFusionTarget.colY + boltFusionTarget.colH / 2
					end

					M.fuse(unit2, unit, v1, v2)

					break
				end
			end
		end
	end
end

return M
