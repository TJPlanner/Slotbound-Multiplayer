-- Submodule: src.game.projectiles.chain_snipe

local space_hunter_projectile = require("src.game.projectiles.space_hunter_projectile")
local spellblade_vortex = require("src.game.projectiles.spellblade_vortex")
local hollow_arrow = require("src.game.projectiles.hollow_arrow")

local M = {
	IMPACT = 0.55,
	TAIL = 4,
	TIP = 4,
	SPEED = 560,
	FADE = 0.2,
	RANGE = 460,
	SINK = 3,
	SHEET = "src/sprites/units/ArcherMan/05Prism/02PrismArcherMan_02Skill.png"
}
local s1 = hollow_arrow

function M.useSheet(a1, a2)
	s1.useSheet(a1 or M.SHEET, a2)
end

function M.cells(a1)
	return s1.cells(a1 or M.SHEET)
end

function M.extent(a1)
	local v1 = M.cells(a1)
	local v2 = v1 and v1[1]

	if not v2 or not v2[1] then
		return M.TAIL, M.TIP
	end

	local v3 = 99
	local v4 = -1

	for i, item in ipairs(v2) do
		v3, v4 = math.min(v3, item[1]), math.max(v4, item[1])
	end

	return 8 - v3, v4 + 1 - 8
end

function M.multiplier(unit, a1)
	local skill = unit.skill or {}
	local runtime = require("src.game.awakening").runtime(unit)
	local shotMuls = runtime.shotMuls

	if shotMuls and shotMuls[a1] then
		return tonumber(shotMuls[a1])
	end

	if a1 >= 2 then
		return tonumber(runtime.chainDmgMul or skill.chainDmgMul) or 1.6
	end

	return tonumber(runtime.dmgMul or skill.dmgMul) or 2.4
end

function M.texel(fx, a1)
	return s1.texel({
		pixel = fx.pixel
	}, 0, a1)
end

M.pose, M.snap = s1.pose, s1.snap

function M.at(fx, a1, a2, a3, a4, a5)
	return s1.at(fx, a1, a2, a3, a4, a5)
end

function M.muzzle(bf, unit, a1)
	local skill = unit.skill or {}

	a1 = a1 or bf.getUnitAssetForAlly and bf:getUnitAssetForAlly(unit)

	local v1, v2 = space_hunter_projectile.findAttackMarker(a1, {
		g = 194,
		r = 103,
		exactPixel = true,
		cacheKey = "_chainSnipeLaunchMarker",
		b = 249,
		animation = skill.activeAnim or "attack2",
		frame = skill.releaseFrame or 5
	})

	if not v1 then
		return nil
	end

	return spellblade_vortex.spritePoint(bf, unit, a1, v1, v2, false)
end

function M.launch(bf, unit, target, atk, a1, a2)
	local v1, v2 = M.muzzle(bf, unit, a1)

	if not v1 then
		return nil
	end

	local v3
	local v4

	if not target then
		v3, v4 = v1 + ((unit.facing or 1) < 0 and -100 or 100), v2
	else
		v3, v4 = spellblade_vortex.targetPoint(bf, target)
	end

	return M.spawn(bf, unit, target, atk, v1, v2, v3, v4, a2)
end

function M.spawn(bf, unit, target, atk, a1, a2, a3, a4, a5)
	local runtime = require("src.game.awakening").runtime(unit)
	local v1 = a3 - a1
	local v2 = a4 - a2
	local dist = math.sqrt(v1 * v1 + v2 * v2)

	if dist < 1e-06 then
		v1, v2, dist = (unit.facing or 1) < 0 and -1 or 1, 0, 1
	end

	a5 = a5 or 1

	local fx = {
		travel = 0,
		t = 0,
		state = "flight",
		lastUpdateT = 0,
		holdSpawnPosition = true,
		kind = "chain_snipe",
		sx = a1,
		sy = a2,
		tx = a3,
		ty = a4,
		dirX = v1 / dist,
		dirY = v2 / dist,
		speed = M.SPEED,
		range = M.RANGE,
		dur = M.RANGE / M.SPEED + M.FADE,
		owner = unit,
		target = target,
		atk = atk,
		shot = a5,
		dmgMul = M.multiplier(unit, a5),
		pixel = math.max(1, math.floor(spellblade_vortex.drawSize(bf) / 32 + 0.5)),
		sheet = runtime.sheet or M.SHEET,
		style = runtime.style,
		chainCast = require("src.game.combat").chain_casting.capture(unit),
		awakeningCast = unit._awakening and unit._awakening.cast
	}

	fx.tail, fx.tip = M.extent(fx.sheet)

	local v3 = M.texel(fx)

	fx.x, fx.y = a1 + fx.dirX * fx.tail * v3, a2 + fx.dirY * fx.tail * v3
	bf.vfx = bf.vfx or {}
	bf.vfx[#bf.vfx + 1] = fx

	return fx
end

function M.contact(a1, fx, a2, a3, a4, a5, a6)
	local target = fx.target
	local ChainSnipe = require("src.game.unit_abilities").chain_snipe

	if not target or not ChainSnipe.targetable(a1, fx.owner, target, a6) then
		return nil
	end

	local v1 = M.texel(fx)
	local v2 = spellblade_vortex.targetCover(a1, target)
	local v3 = 9 * v1
	local v4
	local v5
	local v6
	local v7

	if v2 then
		v4, v5 = math.min(v2.ox, v2.ox + v2.qw * v2.ux), math.max(v2.ox, v2.ox + v2.qw * v2.ux)
		v6, v7 = math.min(v2.oy, v2.oy + v2.qh * v2.uy), math.max(v2.oy, v2.oy + v2.qh * v2.uy)
	else
		v4, v5, v6, v7 = (target.x or 0) - s1.BODY_R, (target.x or 0) + s1.BODY_R, (target.y or 0) - s1.BODY_R, (target.y or 0) + s1.BODY_R
	end

	if v5 < math.min(a2, a4) - v3 or v4 > math.max(a2, a4) + v3 or v7 < math.min(a3, a5) - v3 or v6 > math.max(a3, a5) + v3 then
		return nil
	end

	local v8 = math.max(1, math.ceil(math.sqrt((a4 - a2)^2 + (a5 - a3)^2)))

	for i = 0, v8 do
		local v9 = i / v8

		if s1.overlaps(fx, a2 + (a4 - a2) * v9, a3 + (a5 - a3) * v9, v1, 1, target, v2) then
			return v9
		end
	end
end

local function fn1(a1, fx, a2, a3, a4)
	a2 = math.min(a2, fx.sinkLeft)
	fx.x, fx.y, fx.travel = fx.x + fx.dirX * a2, fx.y + fx.dirY * a2, fx.travel + a2
	fx.sinkLeft = fx.sinkLeft - a2

	if fx.sinkLeft > 1e-09 then
		return
	end

	fx.hitX, fx.hitY = M.at(fx, fx.x, fx.y, fx.tip or M.TIP, 0, M.texel(fx))
	fx.state, fx.endT, fx.dur = "impact", fx.t, fx.t + M.IMPACT
	fx.struck = require("src.game.unit_abilities").chain_snipe.strike(a1, fx, a3, a4)
end

function M.update(a1, fx, a2, a3)
	if fx.finished then
		return
	end

	if fx.holdSpawnPosition then
		fx.holdSpawnPosition = nil
		fx.t = 0
		fx.lastUpdateT = 0

		return
	end

	local v1 = math.max(0, (fx.t or 0) - (fx.lastUpdateT or 0))

	fx.lastUpdateT = fx.t or 0

	if fx.state == "flight" and v1 > 0 and fx.contactT then
		fn1(a1, fx, fx.speed * v1, a2, a3)
	elseif fx.state == "flight" and v1 > 0 then
		local travel = math.min(fx.speed * v1, fx.range - fx.travel)
		local v2 = fx.x
		local v3 = fx.y
		local v4 = v2 + fx.dirX * travel
		local v5 = v3 + fx.dirY * travel
		local v6 = M.contact(a1, fx, v2, v3, v4, v5, a2)

		if not v6 then
			fx.x, fx.y, fx.travel = v4, v5, fx.travel + travel

			if fx.travel >= fx.range - 1e-09 then
				fx.state, fx.endT, fx.dur = "fade", fx.t, fx.t + M.FADE
			end
		else
			fx.x, fx.y, fx.travel = v2 + (v4 - v2) * v6, v3 + (v5 - v3) * v6, fx.travel + travel * v6
			fx.contactX, fx.contactY, fx.contactT = fx.x, fx.y, fx.t
			fx.sinkLeft = M.SINK * M.texel(fx)
			fx.dur = math.max(fx.dur, fx.t + fx.sinkLeft / fx.speed + M.IMPACT)

			fn1(a1, fx, fx.speed * v1 * (1 - v6), a2, a3)
		end
	end

	if fx.state ~= "flight" and (fx.t or 0) >= fx.dur - 1e-09 then
		fx.finished = true
	end
end

return M
