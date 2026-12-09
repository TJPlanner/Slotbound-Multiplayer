-- Submodule: src.game.projectiles.star_judge_projectile

local space_hunter_projectile = require("src.game.projectiles.space_hunter_projectile")

local M = {}
local s1 = {
	g = 227,
	r = 227,
	cacheKey = "_starJudgeProjectileMarker",
	frame = 4,
	b = 227
}

function M.findAttackMarker(a1)
	return space_hunter_projectile.findAttackMarker(a1, s1)
end

function M.getProjectileLaunch(a1, a2, a3, a4, a5)
	return space_hunter_projectile.getProjectileLaunch(a1, a2, a3, a4, a5, s1)
end

function M.startPostHitTravel(fx)
	if not fx or fx.asset ~= "StarJudgeProjectile" or fx.state == "post_hit_travel" then
		return false
	end

	local vx = tonumber(fx.vx) or 0
	local vy = tonumber(fx.vy) or 0
	local dist = math.sqrt(vx * vx + vy * vy)

	fx._starJudgePostHit = {
		x = tonumber(fx.x) or 0,
		y = tonumber(fx.y) or 0,
		dx = dist > 0 and vx / dist or 0,
		dy = dist > 0 and vy / dist or 0,
		distance = dist > 0 and 12 * math.max(1, tonumber(fx.scale) or 1) or 0
	}
	fx.state = "post_hit_travel"
	fx.visualOnly = true
	fx.targetOnly = nil
	fx.life = math.max(tonumber(fx.life) or 0, 0.8)

	return true
end

function M.updatePostHitTravel(unit)
	local starJudgePostHit = unit and unit._starJudgePostHit

	if not starJudgePostHit or unit.state ~= "post_hit_travel" then
		return false
	end

	local v1 = (unit.x or 0) - starJudgePostHit.x
	local v2 = (unit.y or 0) - starJudgePostHit.y

	if v1 * starJudgePostHit.dx + v2 * starJudgePostHit.dy + 1e-06 < starJudgePostHit.distance then
		return false
	end

	unit.x = starJudgePostHit.x + starJudgePostHit.dx * starJudgePostHit.distance
	unit.y = starJudgePostHit.y + starJudgePostHit.dy * starJudgePostHit.distance
	unit.alive = false
	unit._starJudgePostHit = nil

	return true
end

return M
