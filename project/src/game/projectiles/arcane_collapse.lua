-- Submodule: src.game.projectiles.arcane_collapse

local space_hunter_projectile = require("src.game.projectiles.space_hunter_projectile")
local spellblade_vortex = require("src.game.projectiles.spellblade_vortex")

local M = {
	burst = 0.65,
	speed = 200,
	targetPoint = function(a1, a2)
		return spellblade_vortex.targetPoint(a1, a2, "idle", 1)
	end
}

function M.launch(bf, unit, target, atk, metric, a1)
	local skill = unit.skill or {}

	a1 = a1 or bf.getUnitAssetForAlly and bf:getUnitAssetForAlly(unit)

	local v1, v2 = space_hunter_projectile.findAttackMarker(a1, {
		g = 208,
		r = 72,
		cacheKey = "_arcaneCollapseLaunchMarker",
		animation = "attack3",
		b = 96,
		frame = skill.releaseFrame or 5
	})

	if not v1 then
		return nil
	end

	local px, py = spellblade_vortex.spritePoint(bf, unit, a1, v1, v2, false)
	local px2, py2 = M.targetPoint(bf, target)
	local dur = skill.dur or 1
	local v3 = math.sqrt((px2 - px)^2 + (py2 - py)^2) / M.speed
	local v4 = {
		t = 0,
		lastUpdateT = 0,
		state = "flight",
		holdSpawnPosition = true,
		kind = "arcane_collapse",
		x = px,
		y = py,
		sx = px,
		sy = py,
		pixel = math.max(1, math.floor(spellblade_vortex.drawSize(bf) / 32 + 0.5)),
		speed = M.speed,
		dirX = px2 - px,
		dirY = py2 - py,
		flight = v3,
		collapse = dur,
		burst = M.burst,
		dur = v3 + dur + M.burst,
		owner = unit,
		target = target,
		atk = atk,
		dmgMul = skill.dmgMul or 0.9,
		maxTargets = skill.maxTargets or 3,
		radius = skill.radius or 90,
		pullDistance = skill.pullDistance or 50,
		metric = metric,
		burstRadius = require("src.game.unit_abilities").arcane_collapse.BURST_RADIUS,
		groundScale = math.max(0.1, math.min(1, tonumber(bf.ui and bf.ui.battle and bf.ui.battle.rangeEllipseYScale) or 0.5)),
		chainCast = require("src.game.combat").chain_casting.capture(unit),
		awakeningCast = unit._awakening and unit._awakening.cast
	}

	bf.vfx = bf.vfx or {}
	bf.vfx[#bf.vfx + 1] = v4

	return v4
end

function M.update(a1, fx, a2, a3)
	if fx.finished then
		return
	end

	local ArcaneCollapse = require("src.game.unit_abilities").arcane_collapse

	if fx.holdSpawnPosition then
		fx.holdSpawnPosition = nil
		fx.t = 0
		fx.lastUpdateT = 0

		return
	end

	local v1 = math.max(0, (fx.t or 0) - (fx.lastUpdateT or 0))

	fx.lastUpdateT = fx.t or 0

	if fx.state == "flight" then
		if not ArcaneCollapse.targetable(a1, fx.owner, fx.target, a2) then
			fx.finished = true

			return
		end

		local px, py = M.targetPoint(a1, fx.target)
		local v2 = px - fx.x
		local v3 = py - fx.y
		local dist = math.sqrt(v2 * v2 + v3 * v3)
		local v4 = fx.speed * v1

		fx.dirX, fx.dirY = v2, v3

		if dist <= v4 + 1e-07 then
			fx.x, fx.y = px, py
			fx.flight = (fx.t or 0) - v1 + dist / fx.speed
			fx.dur = fx.flight + fx.collapse + fx.burst
			fx.state = "collapse"

			ArcaneCollapse.gather(a1, fx, a2)
		else
			fx.x, fx.y = fx.x + v2 / dist * v4, fx.y + v3 / dist * v4
			fx.dur = (fx.t or 0) + dist / fx.speed + fx.collapse + fx.burst
		end
	end

	if fx.state == "collapse" then
		if not ArcaneCollapse.targetable(a1, fx.owner, fx.target, a2) then
			fx.cover = nil
		else
			fx.x, fx.y = M.targetPoint(a1, fx.target)
			fx.cover = spellblade_vortex.targetCover(a1, fx.target, fx.cover, "idle", 1)
		end

		local collapse = math.max(0, math.min(1, ((fx.t or 0) - fx.flight) / fx.collapse))

		ArcaneCollapse.advancePull(a1, fx, collapse, a2)

		if collapse >= 1 then
			ArcaneCollapse.explode(a1, fx, a2, a3)

			fx.state = "burst"
		end
	end

	if fx.state == "burst" and (fx.t or 0) >= fx.flight + fx.collapse + fx.burst then
		fx.finished = true
	end
end

return M
