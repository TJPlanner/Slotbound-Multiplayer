-- Submodule: src.game.projectiles.hollow_arrow

local space_hunter_projectile = require("src.game.projectiles.space_hunter_projectile")
local spellblade_vortex = require("src.game.projectiles.spellblade_vortex")

local M = {
	POP = 0.08,
	IMPACT = 0.45,
	SPEED = 180,
	SHEET = "src/sprites/units/ArcherMan/04Legend/02LegendArcherMan_02Skill.png",
	FRAME = 0.1,
	SINK = 6,
	BODY_R = 12,
	HALF = 5,
	TAIL = 7,
	TIP = 7,
	GROW = 0.25,
	FADE = 0.3,
	RANGE = 300,
	SUCK = 0.15,
	SNAP = math.rad(8)
}
local s1 = {}

function M.cellsOf(self)
	local v1 = {}

	for i = 1, math.floor(self:getWidth() / 16) do
		local list = {}

		for j = 0, 15 do
			for k = 0, 15 do
				local pxR, pxG, pxB, pxA = self:getPixel((i - 1) * 16 + k, j)

				if pxA > 0 then
					list[#list + 1] = {
						k,
						j
					}
				end
			end
		end

		v1[i] = list
	end

	return v1
end

function M.useSheet(a1, a2)
	s1[a1] = M.cellsOf(a2)
end

function M.cells(a1)
	a1 = a1 or M.SHEET

	if s1[a1] == nil then
		local ok, res = pcall(function()
			return love.image.newImageData(a1)
		end)

		s1[a1] = ok and res and M.cellsOf(res) or false
	end

	return s1[a1] or nil
end

function M.frame(elapsed)
	return 1 + math.floor(math.max(0, elapsed or 0) / M.FRAME) % 4
end

function M.grown(fx, elapsed)
	local count = 0

	for i, swallow in ipairs(fx.swallows or {}) do
		if elapsed >= swallow.t + M.SUCK then
			count = count + 1
		end
	end

	return count
end

function M.density()
	local v1 = tonumber(rawget(_G, "__slotGameplayCanvasDensity"))

	return v1 and v1 > 0 and v1 or 1
end

function M.texel(fx, elapsed, a1)
	local v1 = a1 or M.density()
	local v2 = M.grown(fx, elapsed)
	local texelPixels = require("src.game.unit_abilities").shrink_imprint.growTexelPixels(fx.pixel or 2, v1, M.GROW, v2 + (fx.sizeStep or 0))
	local swallows = fx.swallows and fx.swallows[v2]

	if swallows and elapsed < swallows.t + M.SUCK + M.POP then
		texelPixels = math.floor(texelPixels + 0.0001) + 1
	end

	return texelPixels / v1, v2
end

function M.pose(fx)
	local v1 = (fx.dirX or 1) < 0 and -1 or 1
	local angle = math.atan2((fx.dirY or 0) * v1, (fx.dirX or 1) * v1)

	if math.abs(angle) < M.SNAP then
		angle = 0
	end

	local cosA = math.cos(angle)
	local sinA = math.sin(angle)

	return angle, v1, cosA * v1, sinA * v1, -sinA, cosA
end

function M.at(fx, a1, a2, a3, a4, a5)
	local v1, v2, v3, v4, v5, v6 = M.pose(fx)

	return a1 + (v3 * a3 + v5 * a4) * a5, a2 + (v4 * a3 + v6 * a4) * a5
end

function M.mouth(fx, a1, a2, a3)
	return M.at(fx, a2 or fx.x, a3 or fx.y, M.TIP - 3, 0, a1)
end

function M.snap(fx, a1, a2)
	if M.pose(fx) ~= 0 then
		return a1, a2
	end

	local v1 = M.density()

	return math.floor(a1 * v1 + 0.5) / v1, math.floor(a2 * v1 + 0.5) / v1
end

function M.launch(bf, unit, target, atk, a1)
	local skill = unit.skill or {}

	a1 = a1 or bf.getUnitAssetForAlly and bf:getUnitAssetForAlly(unit)

	local v1, v2 = space_hunter_projectile.findAttackMarker(a1, {
		g = 241,
		r = 209,
		exactPixel = true,
		cacheKey = "_hollowArrowLaunchMarker",
		b = 241,
		animation = skill.activeAnim or "attack2",
		frame = skill.releaseFrame or 8
	})

	if not v1 then
		return nil
	end

	local px, py = spellblade_vortex.spritePoint(bf, unit, a1, v1, v2, false)
	local v3
	local v4

	if target then
		v3, v4 = spellblade_vortex.targetPoint(bf, target)
	else
		v3, v4 = px + ((unit.facing or 1) < 0 and -100 or 100), py
	end

	return M.spawn(bf, unit, target, atk, px, py, v3, v4)
end

function M.spawn(bf, unit, target, atk, px, py, a1, a2)
	local skill = unit.skill or {}
	local runtime = require("src.game.awakening").runtime(unit)
	local v1 = a1 - px
	local v2 = a2 - py
	local dist = math.sqrt(v1 * v1 + v2 * v2)

	if dist < 1e-06 then
		v1, v2, dist = (unit.facing or 1) < 0 and -1 or 1, 0, 1
	end

	local v3 = math.max(1, math.floor(spellblade_vortex.drawSize(bf) / 32 + 0.5))
	local fx = {
		t = 0,
		state = "flight",
		holdSpawnPosition = true,
		lastUpdateT = 0,
		kind = "hollow_arrow",
		travel = 0,
		sx = px,
		sy = py,
		dirX = v1 / dist,
		dirY = v2 / dist,
		speed = M.SPEED,
		range = M.RANGE,
		dur = M.RANGE / M.SPEED + M.FADE,
		owner = unit,
		target = target,
		atk = atk,
		dmgMul = skill.dmgMul or tonumber(runtime.dmgMul) or 1.7,
		swallowDmgMul = tonumber(runtime.swallowDmgMul or skill.swallowDmgMul) or 0.3,
		maxSwallow = tonumber(runtime.maxProjectiles or skill.maxProjectiles) or 2,
		swallows = {},
		pixel = v3,
		sizeStep = tonumber(runtime.sizeStep) or 0,
		sheet = runtime.sheet or M.SHEET,
		style = runtime.style,
		chainCast = require("src.game.combat").chain_casting.capture(unit),
		awakeningCast = unit._awakening and unit._awakening.cast
	}
	local v4 = M.texel(fx, 0)

	fx.x, fx.y = px + fx.dirX * M.TAIL * v4, py + fx.dirY * M.TAIL * v4
	bf.vfx = bf.vfx or {}
	bf.vfx[#bf.vfx + 1] = fx

	return fx
end

function M.touches(self, a1, a2, a3)
	if a3 then
		local ux = math.floor((a1 - a3.ox) / a3.ux)
		local uy = math.floor((a2 - a3.oy) / a3.uy)

		if ux < 0 or uy < 0 or ux >= a3.qw or uy >= a3.qh then
			return false
		end

		local pxR, pxG, pxB, pxA = a3.data:getPixel(a3.qx + ux, a3.qy + uy)

		return pxA > 0
	end

	local v1 = a1 - (self.x or 0)
	local v2 = a2 - (self.y or 0)

	return v1 * v1 + v2 * v2 <= M.BODY_R * M.BODY_R
end

local function fn1(a1, a2, a3, a4, a5)
	local v1 = (a2 - a1.ox) / a1.ux
	local v2 = (a4 - a1.ox) / a1.ux
	local v3 = (a3 - a1.oy) / a1.uy
	local v4 = (a5 - a1.oy) / a1.uy
	local v5 = math.max(0, math.floor(math.min(v1, v2) + 1e-06))
	local qw = math.min(a1.qw - 1, math.ceil(math.max(v1, v2) - 1e-06) - 1)
	local v6 = math.max(0, math.floor(math.min(v3, v4) + 1e-06))
	local qh = math.min(a1.qh - 1, math.ceil(math.max(v3, v4) - 1e-06) - 1)

	for i = v6, qh do
		for j = v5, qw do
			local pxR, pxG, pxB, pxA = a1.data:getPixel(a1.qx + j, a1.qy + i)

			if pxA > 0 then
				return true
			end
		end
	end

	return false
end

M.coverOverlaps = fn1

local s2 = {
	{
		0.5,
		0.5
	},
	{
		0.08,
		0.08
	},
	{
		0.92,
		0.08
	},
	{
		0.08,
		0.92
	},
	{
		0.92,
		0.92
	}
}

function M.overlaps(fx, a1, a2, a3, a4, a5, a6)
	local v1 = M.cells(fx.sheet)
	local v2, v3, v4, v5, v6, v7 = M.pose(fx)

	if not v1 then
		local v8, v9 = M.at(fx, a1, a2, M.TIP, 0, a3)
		local v10, v11 = M.at(fx, a1, a2, M.TIP - 3, -M.HALF, a3)
		local v12, v13 = M.at(fx, a1, a2, M.TIP - 3, M.HALF, a3)

		return M.touches(a5, v8, v9, a6) or M.touches(a5, v10, v11, a6) or M.touches(a5, v12, v13, a6)
	end

	a1, a2 = M.snap(fx, a1, a2)

	for i, item in ipairs(v1[a4] or v1[1]) do
		if v2 ~= 0 then
			for j, item2 in ipairs(s2) do
				local v14 = item[1] - 8 + item2[1]
				local v15 = item[2] - 8 + item2[2]

				if M.touches(a5, a1 + (v4 * v14 + v6 * v15) * a3, a2 + (v5 * v14 + v7 * v15) * a3, a6) then
					return true
				end
			end
		else
			local v16 = a1 + (item[1] - 8) * a3 * v3
			local v17 = a1 + (item[1] - 7) * a3 * v3

			if v17 < v16 then
				v16, v17 = v17, v16
			end

			local v18 = a2 + (item[2] - 8) * a3

			if a6 then
				if fn1(a6, v16, v18, v17, v18 + a3) then
					return true
				end
			elseif M.touches(a5, (v16 + v17) * 0.5, v18 + a3 * 0.5) then
				return true
			end
		end
	end

	return false
end

function M.firstHit(bf, fx, a1, a2, a3, a4, a5)
	local HollowArrow = require("src.game.unit_abilities").hollow_arrow
	local elapsed = fx.t or 0
	local v1 = M.texel(fx, elapsed)
	local v2 = M.frame(elapsed)
	local v3 = math.sqrt((a3 - a1)^2 + (a4 - a2)^2)
	local v4 = 9 * v1
	local v5 = math.min(a1, a3) - v4
	local v6 = math.max(a1, a3) + v4
	local v7 = math.min(a2, a4) - v4
	local v8 = math.max(a2, a4) + v4
	local list = {}

	for i, enemy in ipairs(bf.enemies or {}) do
		if HollowArrow.targetable(bf, fx.owner, enemy, a5) and (not fx.awakeningHits or not fx.awakeningHits[enemy]) then
			local v9 = spellblade_vortex.targetCover(bf, enemy)
			local v10
			local v11
			local v12
			local v13

			if not v9 then
				v10, v11, v12, v13 = (enemy.x or 0) - M.BODY_R, (enemy.x or 0) + M.BODY_R, (enemy.y or 0) - M.BODY_R, (enemy.y or 0) + M.BODY_R
			else
				v10, v11 = math.min(v9.ox, v9.ox + v9.qw * v9.ux), math.max(v9.ox, v9.ox + v9.qw * v9.ux)
				v12, v13 = math.min(v9.oy, v9.oy + v9.qh * v9.uy), math.max(v9.oy, v9.oy + v9.qh * v9.uy)
			end

			if v5 <= v11 and v10 <= v6 and v7 <= v13 and v12 <= v8 then
				list[#list + 1] = enemy
				list[enemy] = v9 or false
			end
		end
	end

	if #list == 0 then
		return nil
	end

	local v14 = math.max(1, math.ceil(v3))

	for j = 0, v14 do
		local v15 = j / v14
		local v16 = a1 + (a3 - a1) * v15
		local v17 = a2 + (a4 - a2) * v15

		for k, item in ipairs(list) do
			if M.overlaps(fx, v16, v17, v1, v2, item, list[item] or nil) then
				return item, v15
			end
		end
	end
end

function M.swallow(bf, fx, a1, a2, a3, a4, a5)
	local HollowArrow = require("src.game.unit_abilities").hollow_arrow

	if fx.awakeningPierced then
		return
	end

	local v1 = (fx.maxSwallow or 2) - #fx.swallows

	if v1 <= 0 then
		return
	end

	local v2 = M.texel(fx, fx.t or 0)
	local v3, v4 = M.mouth(fx, v2, a1, a2)
	local v5, v6 = M.mouth(fx, v2, a3, a4)
	local v7 = (M.HALF + 3) * v2
	local list = {}

	for i, proj in ipairs(bf.projectiles or {}) do
		if HollowArrow.swallowable(proj) then
			local holdSpawnPosition = proj.holdSpawnPosition and 0 or a5
			local v8 = proj.x or 0
			local v9 = proj.y or 0
			local v10 = v8 - (proj.vx or 0) * holdSpawnPosition
			local v11 = v9 - (proj.vy or 0) * holdSpawnPosition
			local v12 = v10 - v3
			local v13 = v11 - v4
			local v14 = v8 - v10 - (v5 - v3)
			local v15 = v9 - v11 - (v6 - v4)
			local distSq = v14 * v14 + v15 * v15
			local v16 = distSq > 1e-09 and math.max(0, math.min(1, -(v12 * v14 + v13 * v15) / distSq)) or 0
			local v17 = v12 + v14 * v16
			local v18 = v13 + v15 * v16

			if v17 * v17 + v18 * v18 <= v7 * v7 then
				list[#list + 1] = {
					q = proj,
					u = v16,
					x = v10 + (v8 - v10) * v16,
					y = v11 + (v9 - v11) * v16
				}
			end
		end
	end

	table.sort(list, function(a, b)
		return a.u < b.u
	end)

	for j = 1, math.min(v1, #list) do
		local v19 = list[j]
		local v20 = v19.q

		fx.swallows[#fx.swallows + 1] = {
			t = (fx.t or 0) - a5 * (1 - v19.u),
			x = v19.x,
			y = v19.y,
			rot = v20.rot or math.atan2(v20.vy or 0, v20.vx or -1),
			frame = v20.frame or 1,
			scale = v20.scale or 1,
			sheet = bf.assets and bf.assets.projectiles and bf.assets.projectiles[v20.asset or "HumanArrow"]
		}
		v20._hollowArrowSwallowed = true
		v20.alive, v20.didDamage, v20.visualOnly, v20.basicAttack = false, true, true, false
	end
end

local function fn2(bf, fx, a1, a2, a3)
	a1 = math.min(a1, fx.sinkLeft)
	fx.x, fx.y, fx.travel = fx.x + fx.dirX * a1, fx.y + fx.dirY * a1, fx.travel + a1
	fx.sinkLeft = fx.sinkLeft - a1

	if fx.sinkLeft > 1e-09 then
		return
	end

	fx.hitX, fx.hitY = M.at(fx, fx.x, fx.y, M.TIP, 0, M.texel(fx, fx.t))
	fx.state, fx.endT, fx.dur = "impact", fx.t, fx.t + M.IMPACT
	fx.struck = require("src.game.unit_abilities").hollow_arrow.strike(bf, fx, fx.victim, a2, a3)

	if not fx.awakeningPierced and require("src.game.awakening").param(fx.owner, "A23", "rear_target_atk_pct") > 0 then
		fx.awakeningPierced = true
		fx.awakeningHits = {
			[fx.victim] = true
		}
		fx.victim = nil
		fx.state = "flight"
		fx.dur = math.huge
	end
end

function M.update(bf, fx, a1, a2)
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

	if fx.state == "flight" and v1 > 0 and fx.victim then
		fn2(bf, fx, fx.speed * v1, a1, a2)
	elseif fx.state == "flight" and v1 > 0 then
		local travel = math.min(fx.speed * v1, fx.range - fx.travel)
		local v2 = fx.x
		local v3 = fx.y
		local v4 = v2 + fx.dirX * travel
		local v5 = v3 + fx.dirY * travel

		M.swallow(bf, fx, v2, v3, v4, v5, v1)

		local v6, v7 = M.firstHit(bf, fx, v2, v3, v4, v5, a1)

		if v6 then
			fx.x, fx.y, fx.travel = v2 + (v4 - v2) * v7, v3 + (v5 - v3) * v7, fx.travel + travel * v7
			fx.victim, fx.contactX, fx.contactY, fx.contactT = v6, fx.x, fx.y, fx.t
			fx.sinkLeft = M.SINK * M.texel(fx, fx.t)
			fx.dur = math.max(fx.dur, fx.t + fx.sinkLeft / fx.speed + M.IMPACT)

			fn2(bf, fx, fx.speed * v1 * (1 - v7), a1, a2)
		else
			fx.x, fx.y, fx.travel = v4, v5, fx.travel + travel

			if fx.travel >= fx.range - 1e-09 then
				fx.state, fx.endT, fx.dur = "fade", fx.t, fx.t + M.FADE
			end
		end
	end

	if fx.state ~= "flight" and (fx.t or 0) >= fx.dur - 1e-09 then
		fx.finished = true
	end
end

return M
