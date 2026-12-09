-- Submodule: src.game.projectiles.abyssal_ray

local space_hunter_projectile = require("src.game.projectiles.space_hunter_projectile")
local spellblade_vortex = require("src.game.projectiles.spellblade_vortex")

local M = {
	INTERVAL = 0.5,
	BEAM = 3,
	FADE = 0.25,
	SWING = 0.15,
	STEPS = {
		0.4,
		0.4,
		0.8,
		0.8,
		1.2,
		1.2
	},
	MARKER = {
		214,
		182,
		241
	}
}

function M.marker(bf, unit, a1)
	local skill = unit.skill or {}
	local runtime = require("src.game.awakening").runtime(unit).marker or M.MARKER

	a1 = a1 or bf and bf.getUnitAssetForAlly and bf:getUnitAssetForAlly(unit)

	if not a1 then
		return nil
	end

	return space_hunter_projectile.findAttackMarker(a1, {
		exactPixel = true,
		cacheKey = "_abyssalRayMarker",
		animation = skill.activeAnim or "attack2",
		frame = skill.releaseFrame or 4,
		r = runtime[1],
		g = runtime[2],
		b = runtime[3]
	})
end

function M.origin(bf, owner, a1)
	a1 = a1 or bf and bf.getUnitAssetForAlly and bf:getUnitAssetForAlly(owner)

	local v1, v2 = M.marker(bf, owner, a1)

	if not v1 then
		return nil
	end

	local px, py = spellblade_vortex.spritePoint(bf, owner, a1, v1, v2, false)
	local v3 = math.max(1, math.floor(spellblade_vortex.drawSize(bf) / 32 + 0.5))

	return px + require("src.game.unit_abilities").abyssal_ray.sway(owner, v3), py
end

function M.spawn(bf, unit, target, metric)
	local runtime = require("src.game.awakening").runtime(unit)
	local v1 = {
		ticks = 0,
		state = "charge",
		t = 0,
		kind = "abyssal_ray",
		dur = math.huge,
		owner = unit,
		target = target,
		metric = metric,
		beam = tonumber(runtime.beam) or M.BEAM,
		interval = tonumber(runtime.interval) or M.INTERVAL,
		steps = runtime.steps or M.STEPS,
		beams = math.max(1, tonumber(runtime.beams) or 1),
		style = runtime.style,
		awakeningVariant = runtime.awakeningVariant,
		awakeningReverse = runtime.awakeningReverse,
		hits = {},
		rays = {},
		face = unit.facing or 1,
		windup = tonumber(runtime.windup) or require("src.game.unit_abilities").abyssal_ray.WINDUP,
		pixel = math.max(1, math.floor(spellblade_vortex.drawSize(bf) / 32 + 0.5)),
		asset = bf.getUnitAssetForAlly and bf:getUnitAssetForAlly(unit) or nil
	}

	v1.ox, v1.oy = M.origin(bf, unit, v1.asset)

	if target then
		v1.tx, v1.ty = spellblade_vortex.targetPoint(bf, target)
	end

	v1.ex, v1.ey = v1.tx, v1.ty
	bf.vfx = bf.vfx or {}
	bf.vfx[#bf.vfx + 1] = v1

	return v1
end

local function fn1(opts)
	local rays = opts.rays[1]

	if not rays then
		return
	end

	opts.target, opts.tx, opts.ty, opts.ex, opts.ey = rays.target, rays.tx, rays.ty, rays.ex, rays.ey
	opts.swingT, opts.swingX, opts.swingY = rays.swingT, rays.swingX, rays.swingY
end

function M.release(bf, opts, a1, a2)
	if opts.finished or opts.state ~= "charge" then
		return false
	end

	local owner = opts.owner
	local v1 = a1 and (a1[1] ~= nil and a1 or a1.x and {
		a1
	}) or {}

	opts.state, opts.releaseT, opts.atk = "beam", opts.t or 0, a2
	opts.face = owner.facing or opts.face or 1
	opts.chainCast = require("src.game.combat").chain_casting.capture(owner)
	opts.awakeningCast = owner._awakening and owner._awakening.cast

	local v2, v3 = M.origin(bf, owner, opts.asset)

	if v2 then
		opts.ox, opts.oy = v2, v3
	end

	opts.rays = {}

	for i = 1, opts.beams do
		local v4 = {
			index = i,
			target = v1[i]
		}

		if v4.target then
			v4.tx, v4.ty = spellblade_vortex.targetPoint(bf, v4.target)
		elseif i == 1 and opts.ox then
			v4.tx, v4.ty = opts.ox + opts.face * 120, opts.oy
		end

		v4.ex, v4.ey = v4.tx, v4.ty
		opts.rays[i] = v4
	end

	fn1(opts)

	return true
end

function M.stop(fx)
	if fx.finished then
		return
	end

	if fx.state == "charge" then
		fx.finished = true

		return
	end

	if fx.state ~= "beam" then
		return
	end

	fx.state, fx.endT = "fade", fx.t or 0
	fx.cut = (fx.t or 0) - (fx.releaseT or 0) < fx.beam - 1e-06
	fx.dur = fx.endT + M.FADE
end

function M.beamTime(fx)
	return fx.releaseT and (fx.t or 0) - fx.releaseT or nil
end

function M.update(bf, fx, a1, a2)
	if fx.finished then
		return
	end

	local owner = fx.owner
	local AbyssalRay = require("src.game.unit_abilities").abyssal_ray

	if fx.state == "fade" then
		if (fx.t or 0) - (fx.endT or 0) >= M.FADE then
			fx.finished = true
		end

		return
	end

	if not AbyssalRay.holding(owner, fx) then
		M.stop(fx)

		return
	end

	local v1, v2 = M.origin(bf, owner, fx.asset)

	if v1 then
		fx.ox, fx.oy = v1, v2
	end

	if fx.state ~= "beam" then
		return
	end

	fx.face = owner.facing or fx.face

	local v3 = {}
	local v4 = false

	for i, item in ipairs(fx.rays) do
		if item.target and not AbyssalRay.targetable(bf, owner, item.target, a1) then
			item.target = nil
		end

		if item.target then
			v3[item.target] = (v3[item.target] or 0) + 1
		end
	end

	for j, item2 in ipairs(fx.rays) do
		if not item2.target then
			local v5 = AbyssalRay.pick(bf, owner, a1, fx.metric, v3)

			if v5 then
				if item2.ex then
					item2.swingT, item2.swingX, item2.swingY = fx.t, item2.ex, item2.ey
				end

				item2.target, v3[v5], v4 = v5, (v3[v5] or 0) + 1, true
			end
		end
	end

	if v4 and fx.rays[1] and fx.rays[1].target then
		AbyssalRay.face(owner, fx.rays[1].target)

		fx.face = owner.facing
	end

	for k, item3 in ipairs(fx.rays) do
		if item3.target then
			item3.tx, item3.ty = spellblade_vortex.targetPoint(bf, item3.target)
		elseif not item3.tx and fx.ox then
			item3.tx, item3.ty = fx.ox + fx.face * 120, fx.oy
		end

		local SWING = item3.swingT and math.min(1, ((fx.t or 0) - item3.swingT) / M.SWING) or 1

		if not (SWING < 1) or not item3.swingX then
			item3.ex, item3.ey = item3.tx, item3.ty
		else
			local v6 = SWING * SWING * (3 - 2 * SWING)

			item3.ex, item3.ey = item3.swingX + (item3.tx - item3.swingX) * v6, item3.swingY + (item3.ty - item3.swingY) * v6
		end
	end

	fn1(fx)

	local v7 = M.beamTime(fx)

	while fx.ticks < #fx.steps and v7 >= (fx.ticks + 1) * fx.interval - 1e-06 do
		fx.ticks = fx.ticks + 1

		local ticks = fx.steps[fx.ticks]
		local v8 = {}
		local list = {}

		for i2, item4 in ipairs(fx.rays) do
			local target = item4.target or item4
			local v9 = v8[target]

			if not v9 then
				v9 = {
					count = 0,
					mul = 0,
					t = fx.releaseT + fx.ticks * fx.interval,
					index = fx.ticks,
					rays = {},
					x = item4.tx,
					y = item4.ty
				}
				v8[target], list[#list + 1] = v9, {
					h = v9,
					e = item4.target
				}
			end

			v9.mul, v9.count, v9.rays[#v9.rays + 1] = v9.mul + ticks, v9.count + 1, i2
		end

		for i3, item5 in ipairs(list) do
			if item5.e and AbyssalRay.strike(bf, fx, item5.e, item5.h.mul, a1, a2) then
				item5.h.e = item5.e
			end

			fx.hits[#fx.hits + 1] = item5.h
		end
	end

	if v7 >= fx.beam - 1e-06 then
		M.stop(fx)
	end
end

return M
