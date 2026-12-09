-- Submodule: src.game.projectiles.cosmic_sovereign_projectile

local space_hunter_projectile = require("src.game.projectiles.space_hunter_projectile")

local M = {}
local s1 = {
	attack = {
		g = 111,
		r = 111,
		exactPixel = true,
		cacheKey = "_cosmicAttackMarker",
		hover = true,
		animation = "attack",
		frame = 4,
		b = 111
	},
	attack2 = {
		g = 112,
		r = 113,
		exactPixel = true,
		cacheKey = "_cosmicAttack2Marker",
		hover = true,
		animation = "attack2",
		frame = 4,
		b = 112
	}
}

function M.getProjectileLaunch(a1, a2, a3, a4, a5, a6)
	if not s1[a6] then
		return nil
	end

	return space_hunter_projectile.getProjectileLaunch(a1, a2, a3, a4, a5, s1[a6])
end

function M.startImpact(fx)
	if fx.state == "cosmic_impact" then
		return
	end

	fx.state, fx.visualOnly = "cosmic_impact", true
	fx._cosmicImpactT, fx._cosmicImpactAlpha = 0, fx.alpha or 1
	fx.vx, fx.vy = (fx.vx or 0) * 0.25, (fx.vy or 0) * 0.25
	fx.life = math.max(fx.life or 0, 0.2)
end

function M.updateImpact(unit, a1)
	unit._cosmicImpactT = (unit._cosmicImpactT or 0) + a1

	local cosmicImpactT = math.min(1, math.max(0, (unit._cosmicImpactT - 0.04) / 0.12))

	unit.alpha = (unit._cosmicImpactAlpha or 1) * (1 - cosmicImpactT * cosmicImpactT * (3 - 2 * cosmicImpactT))

	if cosmicImpactT >= 1 then
		unit.alive = false
	end
end

return M
