-- Submodule: src.game.projectiles.shrink_ray

local space_hunter_projectile = require("src.game.projectiles.space_hunter_projectile")
local spellblade_vortex = require("src.game.projectiles.spellblade_vortex")

local M = {
	SPEED = 700,
	FADE = 0.24,
	FRAME = 7,
	HOLD = 0.24,
	MARKER = {
		235,
		209,
		10
	}
}

function M.marker(a1, a2)
	a2 = a2 or M.MARKER

	return space_hunter_projectile.findAttackMarker(a1, {
		exactPixel = true,
		animation = "attack2",
		cacheKey = ("_shrinkRayMarker%02x%02x%02x"):format(a2[1], a2[2], a2[3]),
		frame = M.FRAME,
		r = a2[1],
		g = a2[2],
		b = a2[3]
	})
end

function M.pixel(bf, unit, a1, a2, a3)
	local battle = bf.ui and bf.ui.battle
	local allySize32 = battle and battle.allySize32 or 32
	local v1 = _G.__slotBattleSpriteAirLift and _G.__slotBattleSpriteAirLift(unit, allySize32) or 0
	local v2 = {
		x = unit.x,
		y = (unit.y or 0) - v1,
		sym = unit.sym,
		isFlameSpirit = unit.isFlameSpirit
	}
	local v3, v4, v5, v6 = require("src.ui.widgets").sprite_anchor.allyTransform(v2, a1, allySize32, battle)
	local hitShake = unit.hitShake

	if hitShake and hitShake.t and hitShake.dur then
		local dur = math.max(0, math.min(1, hitShake.t / math.max(0.001, hitShake.dur)))

		v3 = v3 + math.floor((hitShake.amp or 2) * (1 - dur) + 0.5) * (math.floor(hitShake.t * 60) % 2 == 0 and -1 or 1)
	end

	local frameW = a1.frameW or 32

	if (unit.facing or 1) < 0 then
		a2 = frameW - a2
	end

	return v3 + a2 * v5, v4 + a3 * v6 - (unit._jumpYOffset or 0)
end

function M.origin(bf, unit, a1)
	a1 = a1 or bf.getUnitAssetForAlly and bf:getUnitAssetForAlly(unit)

	local runtime = unit.primarySkillDef and unit.primarySkillDef.runtime
	local v1
	local v2

	if a1 then
		v1, v2 = M.marker(a1, runtime and runtime.marker)
	end

	if not v1 then
		return nil
	end

	return M.pixel(bf, unit, a1, v1, v2)
end

local function isUnitAlive(unit)
	return unit ~= nil and unit.alive and not unit.dying and (unit.hp or 0) > 0
end

local function fn1(a1, a2, unit, fn)
	return isUnitAlive(unit) and (not fn or fn(unit, a2, a1))
end

function M.launch(bf, unit, target, atk, a1, style, a2, a3, a4, a5)
	if not a2 then
		a2, a3 = M.origin(bf, unit)
	end

	local v1 = (unit.facing or 1) < 0 and -1 or 1

	if not a2 then
		a2, a3 = (unit.x or 0) + v1 * 10, (unit.y or 0) - 20
	end

	local v2 = {
		state = "beam",
		hold = true,
		t = 0,
		kind = "shrink_ray",
		dur = math.huge,
		owner = unit,
		target = target,
		atk = atk,
		dmgMul = a1,
		style = style,
		index = a4 or 1,
		twins = a5 or 1,
		ox = a2,
		oy = a3,
		x = a2,
		y = a3,
		face = v1,
		pixel = math.max(1, math.floor(spellblade_vortex.drawSize(bf) / 32 + 0.5))
	}

	if not target then
		v2.tx, v2.ty, v2.lost = a2 + v1 * 150, a3 + 30, true
	else
		v2.tx, v2.ty = spellblade_vortex.targetPoint(bf, target)
	end

	bf.vfx = bf.vfx or {}
	bf.vfx[#bf.vfx + 1] = v2

	return v2
end

local function fn2(a1, ctx)
	local target = ctx.target

	ctx.mx, ctx.my = spellblade_vortex.targetPoint(a1, target)

	local v1 = spellblade_vortex.targetCover(a1, target)

	ctx.half = v1 and v1.half or 16

	if a1.entityGroundPoint then
		local v2, v3 = a1:entityGroundPoint(target)

		ctx.footY = v3
	end

	ctx.footY = ctx.footY or (target.y or 0) + 16
end

function M.update(a1, ctx, fn, a2)
	if ctx.finished then
		return
	end

	if ctx.hold then
		ctx.hold, ctx.t, ctx.lastT = nil, 0, 0

		return
	end

	local elapsed = ctx.t or 0

	if ctx.state == "beam" then
		local v1 = M.SPEED * math.max(0, elapsed - (ctx.lastT or 0))

		ctx.lastT = elapsed

		if not ctx.lost then
			if fn1(a1, ctx.owner, ctx.target, fn) then
				ctx.tx, ctx.ty = spellblade_vortex.targetPoint(a1, ctx.target)
			else
				ctx.lost = true
			end
		end

		local v2 = ctx.tx - ctx.x
		local v3 = ctx.ty - ctx.y
		local dist = math.sqrt(v2 * v2 + v3 * v3)

		if dist <= v1 + 1e-06 then
			ctx.x, ctx.y, ctx.hitT, ctx.state, ctx.endT = ctx.tx, ctx.ty, elapsed, ctx.lost and "fade" or "hold", elapsed

			if not ctx.lost then
				ctx.shrink = require("src.game.unit_abilities").shrink_ray.strike(a1, ctx, ctx.target, a2)

				if ctx.shrink then
					fn2(a1, ctx)
				end
			end
		else
			ctx.x, ctx.y = ctx.x + v2 / dist * v1, ctx.y + v3 / dist * v1
		end
	elseif ctx.state == "hold" then
		if ctx.shrink and isUnitAlive(ctx.target) then
			fn2(a1, ctx)
		end

		if elapsed - ctx.endT >= M.HOLD then
			ctx.state, ctx.endT = "fade", elapsed
		end
	elseif ctx.state == "fade" then
		if ctx.shrink and isUnitAlive(ctx.target) then
			fn2(a1, ctx)
		end

		if elapsed - ctx.endT >= M.FADE then
			if ctx.shrink and isUnitAlive(ctx.target) and ctx.target._shrinkRay == ctx.shrink then
				ctx.state, ctx.endT = "mark", elapsed
			else
				ctx.finished = true
			end
		end
	elseif ctx.state == "mark" then
		if not isUnitAlive(ctx.target) or ctx.target._shrinkRay ~= ctx.shrink then
			ctx.finished = true

			return
		end

		fn2(a1, ctx)
	end
end

function M.endBattle(bf)
	for i, item in ipairs(bf and bf.vfx or {}) do
		if item.kind == "shrink_ray" then
			item.finished = true
		end
	end
end

return M
