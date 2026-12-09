-- Submodule: src.game.projectiles.spectral_rush

local space_hunter_projectile = require("src.game.projectiles.space_hunter_projectile")
local spellblade_vortex = require("src.game.projectiles.spellblade_vortex")
local hollow_arrow = require("src.game.projectiles.hollow_arrow")

local M = {
	AFTER = 0.45,
	RETURN_MIN = 0.35,
	LAUNCH = 0.15,
	SPEED = 180,
	SPEAR_ROW = 17.5,
	ANCHOR_Y = 19.5,
	ANCHOR_X = 15.5,
	REACH = 200,
	RETURN_SPEED = 170,
	FLIP = 0.4,
	DRIFT = 4,
	TURN = 0.28,
	CREEP = 18,
	BRAKE = 330,
	OVERSHOOT = 100,
	FRAME = 0.1,
	SINK = 6,
	BODY_R = 12,
	SHEET = "src/sprites/units/SpearMan/04Legend/02LegendSpearMan_02Skill.png",
	FADE = 0.25,
	MARKER = {
		45,
		43,
		42
	}
}
local s1 = {}

function M.cellsOf(self)
	local v1 = {}

	for i = 1, math.floor(self:getWidth() / 32) do
		local list = {}

		for j = 0, 31 do
			for k = 0, 31 do
				local pxR, pxG, pxB, pxA = self:getPixel((i - 1) * 32 + k, j)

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
	s1[a1 or M.SHEET] = M.cellsOf(a2)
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

function M.frame(a1)
	return 1 + math.floor(math.max(0, a1 or 0) / M.FRAME) % 4
end

function M.rushTravel(a1)
	a1 = math.max(0, a1 or 0)

	if a1 < M.LAUNCH then
		return M.SPEED * a1 * a1 / (2 * M.LAUNCH)
	end

	return M.SPEED * (M.LAUNCH * 0.5 + a1 - M.LAUNCH)
end

function M.cellRect(sound, a1, a2, a3, a4)
	local pixel = sound.pixel or 2
	local anchorX = sound.anchorX or M.ANCHOR_X
	local anchorY = sound.anchorY or M.ANCHOR_Y
	local v1

	if (sound.face or 1) < 0 then
		v1 = a1 + (anchorX - a3 - 1) * pixel
	else
		v1 = a1 + (a3 - anchorX) * pixel
	end

	local v2 = a2 + (a4 - anchorY) * pixel

	return v1, v2, v1 + pixel, v2 + pixel
end

function M.aimPoint(unit, target, px, py)
	local v1 = 0
	local v2 = 0

	if target then
		v1, v2 = (target.x or 0) - (unit.x or 0), (target.y or 0) - (unit.y or 0)
	end

	local dist = math.sqrt(v1 * v1 + v2 * v2)

	if dist < 1e-06 then
		v1, v2, dist = (unit.facing or 1) < 0 and -1 or 1, 0, 1
	end

	return px + v1 / dist * M.REACH, py + v2 / dist * M.REACH
end

function M.overlaps(sound, a1, a2, a3, a4)
	local v1 = hollow_arrow
	local v2 = M.cells(sound.sheet)

	if not v2 then
		for i, item in ipairs({
			6,
			12,
			18,
			24,
			27
		}) do
			local v3, v4, v5, v6 = M.cellRect(sound, a1, a2, item, 17)

			if v1.touches(a3, (v3 + v5) * 0.5, (v4 + v6) * 0.5, a4) then
				return true
			end
		end

		return false
	end

	for j, item2 in ipairs(v2[M.frame(sound.t)] or v2[1]) do
		local v7, v8, v9, v10 = M.cellRect(sound, a1, a2, item2[1], item2[2])

		if a4 then
			if v1.coverOverlaps(a4, v7, v8, v9, v10) then
				return true
			end
		elseif v1.touches(a3, (v7 + v9) * 0.5, (v8 + v10) * 0.5) then
			return true
		end
	end

	return false
end

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and (unit.hp or 1) > 0
end

function M.marker(bf, unit, a1)
	local skill = unit.skill or {}
	local runtime = require("src.game.awakening").runtime(unit).marker or M.MARKER

	a1 = a1 or bf and bf.getUnitAssetForAlly and bf:getUnitAssetForAlly(unit)

	if not a1 then
		return nil
	end

	return space_hunter_projectile.findAttackMarker(a1, {
		exactPixel = true,
		cacheKey = "_spectralRushMarker",
		animation = skill.activeAnim or "attack2",
		frame = skill.releaseFrame or 4,
		r = runtime[1],
		g = runtime[2],
		b = runtime[3]
	})
end

function M.launch(bf, unit, target, atk, a1)
	a1 = a1 or bf.getUnitAssetForAlly and bf:getUnitAssetForAlly(unit)

	local v1, v2 = M.marker(bf, unit, a1)

	if not v1 then
		return nil
	end

	local px, py = spellblade_vortex.spritePoint(bf, unit, a1, v1, v2, false)
	local px2, py2 = M.aimPoint(unit, target, px, py)

	return M.spawn(bf, unit, target, atk, px, py, px2, py2, {
		asset = a1,
		x = v1,
		y = v2
	})
end

function M.spawn(bf, unit, target, atk, px, py, px2, py2, a1)
	local skill = unit.skill or {}
	local runtime = require("src.game.awakening").runtime(unit)
	local v1 = px2 - px
	local v2 = py2 - py
	local dist = math.sqrt(v1 * v1 + v2 * v2)

	if dist < 1e-06 then
		v1, v2, dist = (unit.facing or 1) < 0 and -1 or 1, 0, 1
	end

	local maxTargets = tonumber(skill.maxTargets or runtime.maxTargets) or 3
	local v3 = {
		stateT = 0,
		holdSpawnPosition = true,
		distinct = 0,
		lastUpdateT = 0,
		kind = "spectral_rush",
		backTravel = 0,
		dur = 1,
		t = 0,
		state = "rush",
		travel = 0,
		x = px,
		y = py,
		sx = px,
		sy = py,
		homeX = px,
		homeY = py,
		dirX = v1 / dist,
		dirY = v2 / dist,
		face = v1 < -1e-06 and -1 or v1 > 1e-06 and 1 or (unit.facing or 1) < 0 and -1 or 1,
		stop = tonumber(runtime.reach) or M.REACH,
		owner = unit,
		target = target,
		atk = atk,
		dmgMul = skill.dmgMul or tonumber(runtime.dmgMul) or 1.3,
		base = maxTargets,
		limit = require("src.game.combat").branching_bloom.limit(bf, unit, maxTargets),
		order = {},
		contacts = {},
		struck = {},
		hits = {},
		home = a1,
		pixel = math.max(1, math.floor(spellblade_vortex.drawSize(bf) / 32 + 0.5)),
		sheet = runtime.sheet or M.SHEET,
		style = runtime.style,
		streaks = runtime.streaks,
		anchorX = tonumber(runtime.anchorX),
		anchorY = tonumber(runtime.anchorY),
		returnDmgMul = tonumber(runtime.returnDmgMul),
		turnDur = tonumber(runtime.turn),
		backOrder = {},
		backContacts = {},
		backStruck = {},
		backHits = {},
		chainCast = require("src.game.combat").chain_casting.capture(unit),
		awakeningCast = unit._awakening and unit._awakening.cast
	}

	bf.vfx = bf.vfx or {}
	bf.vfx[#bf.vfx + 1] = v3
	unit._spectralRushWraith = v3

	return v3
end

local function fn1(bf, sound, a1, a2, a3)
	sound.struck[a1] = true
	sound.distinct = (sound.distinct or 0) + 1

	local v1 = #sound.hits + 1
	local px, py = spellblade_vortex.targetPoint(bf, a1)

	sound.hits[v1] = {
		e = a1,
		t = sound.t,
		x = px,
		y = py,
		wx = sound.x,
		wy = sound.y,
		index = v1,
		bloom = v1 > sound.base,
		ex = a1.x or 0,
		ey = a1.y or 0,
		cover = spellblade_vortex.targetCover(bf, a1)
	}

	require("src.game.unit_abilities").spectral_rush.strike(bf, sound, a1, v1, a2, a3)

	if not (v1 >= sound.limit) then
		sound.stop = math.max(sound.stop, sound.travel + M.OVERSHOOT)
	else
		sound.stop = sound.travel + M.OVERSHOOT
	end
end

local function fn2(fx)
	fx.state, fx.stateT, fx.turnT, fx.turnX, fx.turnY = "turn", fx.t, fx.t, fx.x, fx.y
end

local function fn3(fx)
	fx.state, fx.stateT, fx.fromX, fx.fromY = "return", fx.t, fx.x, fx.y

	if not fx.flipT then
		fx.flipT, fx.flipX, fx.flipY, fx.face = fx.t, fx.x, fx.y, -(fx.face or 1)
	end

	local v1 = math.sqrt((fx.homeX - fx.x)^2 + (fx.homeY - fx.y)^2)

	fx.retDur = math.max(M.RETURN_MIN, v1 / M.RETURN_SPEED)
	fx.arriveT = fx.t + fx.retDur
end

local function fn4(bf, sound, a1, a2, a3, a4, a5, a6)
	local SpectralRush = require("src.game.unit_abilities").spectral_rush
	local pixel = sound.pixel or 2
	local v1 = math.min(a1, a3) - 17 * pixel
	local v2 = math.max(a1, a3) + 17 * pixel
	local v3 = math.min(a2, a4) - 10 * pixel
	local v4 = math.max(a2, a4) + 3 * pixel
	local list = {}

	for i, enemy in ipairs(bf.enemies or {}) do
		if not a6[enemy] and SpectralRush.targetable(bf, sound.owner, enemy, a5) then
			local v5 = spellblade_vortex.targetCover(bf, enemy)
			local v6
			local v7
			local v8
			local v9

			if not v5 then
				v6, v7, v8, v9 = (enemy.x or 0) - M.BODY_R, (enemy.x or 0) + M.BODY_R, (enemy.y or 0) - M.BODY_R, (enemy.y or 0) + M.BODY_R
			else
				v6, v7 = math.min(v5.ox, v5.ox + v5.qw * v5.ux), math.max(v5.ox, v5.ox + v5.qw * v5.ux)
				v8, v9 = math.min(v5.oy, v5.oy + v5.qh * v5.uy), math.max(v5.oy, v5.oy + v5.qh * v5.uy)
			end

			if v1 <= v7 and v6 <= v2 and v3 <= v9 and v8 <= v4 then
				list[#list + 1] = enemy
				list[enemy] = v5 or false
			end
		end
	end

	return list
end

local function fn5(sound)
	local v1 = M.SPEED * math.min(1, (sound.t - sound.stateT) / M.LAUNCH)
	local v2 = math.sqrt(2 * M.BRAKE * math.max(0, sound.stop - sound.travel))

	return math.min(v1, math.max(M.CREEP, v2))
end

local function fn6(bf, sound, a1, a2, a3)
	local v1 = a1 - sound.travel

	if v1 <= 0 then
		return
	end

	local v2 = fn4(bf, sound, sound.x, sound.y, sound.sx + sound.dirX * a1, sound.sy + sound.dirY * a1, a2, sound.contacts)
	local v3 = M.SINK * (sound.pixel or 2)
	local v4 = math.max(1, math.ceil(v1))
	local travel = sound.travel

	for i = 1, v4 do
		local stop = math.min(sound.stop, travel + v1 * i / v4)

		sound.travel, sound.x, sound.y = stop, sound.sx + sound.dirX * stop, sound.sy + sound.dirY * stop

		for j, item in ipairs(v2) do
			if #sound.order >= sound.limit then
				break
			end

			if not sound.contacts[item] and M.overlaps(sound, sound.x, sound.y, item, v2[item] or nil) then
				sound.contacts[item] = stop
				sound.order[#sound.order + 1] = item
			end
		end

		for k, item2 in ipairs(sound.order) do
			if not sound.struck[item2] and stop >= sound.contacts[item2] + v3 - 1e-09 then
				fn1(bf, sound, item2, a2, a3)
			end
		end

		if stop >= sound.stop - 1e-09 then
			break
		end
	end
end

local function fn7(bf, fx, a1, a2, a3)
	fx.backStruck[a1] = true

	local v1 = false

	if fx.struck[a1] then
		for i, item in ipairs(fx.hits) do
			if item.e == a1 then
				v1 = item.bloom
			end
		end
	else
		fx.distinct = (fx.distinct or 0) + 1
		v1 = fx.distinct > fx.base
	end

	local px, py = spellblade_vortex.targetPoint(bf, a1)
	local v2 = #fx.backHits + 1

	fx.backHits[v2] = {
		back = true,
		e = a1,
		t = fx.t,
		x = px,
		y = py,
		wx = fx.x,
		wy = fx.y,
		index = v2,
		bloom = v1,
		ex = a1.x or 0,
		ey = a1.y or 0,
		cover = spellblade_vortex.targetCover(bf, a1)
	}

	require("src.game.unit_abilities").spectral_rush.strikeBack(bf, fx, a1, v1, a2, a3)
end

local function fn8(bf, fx, a1, a2, a3, a4, a5, a6)
	local v1 = math.sqrt((a3 - a1)^2 + (a4 - a2)^2)

	if v1 <= 1e-09 then
		return
	end

	local v2 = fn4(bf, fx, a1, a2, a3, a4, a5, fx.backContacts)
	local v3 = M.SINK * (fx.pixel or 2)
	local v4 = math.max(1, math.ceil(v1))
	local backTravel = fx.backTravel

	for i = 1, v4 do
		local v5 = i / v4
		local v6 = a1 + (a3 - a1) * v5
		local v7 = a2 + (a4 - a2) * v5
		local v8 = backTravel + v1 * v5

		fx.backTravel = v8

		for j, item in ipairs(v2) do
			if not fx.backContacts[item] then
				local struck = not fx.struck[item]

				if (not struck or (fx.distinct or 0) + (fx.backFresh or 0) < fx.limit) and M.overlaps(fx, v6, v7, item, v2[item] or nil) then
					fx.backContacts[item] = v8
					fx.backOrder[#fx.backOrder + 1] = item

					if struck then
						fx.backFresh = (fx.backFresh or 0) + 1
					end
				end
			end
		end

		for k, item2 in ipairs(fx.backOrder) do
			if not fx.backStruck[item2] and v8 >= fx.backContacts[item2] + v3 - 1e-09 then
				if not fx.struck[item2] then
					fx.backFresh = fx.backFresh - 1
				end

				fn7(bf, fx, item2, a5, a6)
			end
		end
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

	local SpectralRush = require("src.game.unit_abilities").spectral_rush
	local owner = fx.owner

	fx.dur = (fx.t or 0) + 1

	if fx.state == "home" then
		if fx.t - fx.mergeT >= M.AFTER - 1e-09 then
			fx.finished = true
		end

		return
	end

	if fx.state ~= "fade" and not isUnitAlive(owner) then
		fx.state, fx.stateT = "fade", fx.t

		SpectralRush.release(owner, fx)
	end

	if fx.state == "fade" then
		if fx.t - fx.stateT >= M.FADE - 1e-09 then
			fx.finished = true
		end

		return
	end

	if fx.home then
		fx.homeX, fx.homeY = spellblade_vortex.spritePoint(bf, owner, fx.home.asset, fx.home.x, fx.home.y, false)
	end

	if fx.state == "rush" then
		if not SpectralRush.canAct(owner) then
			fx.stop, fx.v, fx.awakeningCancelled = fx.travel, 0, true
		else
			fx.v = fn5(fx)

			fn6(bf, fx, math.min(fx.stop, fx.travel + fx.v * v1), a1, a2)
		end

		if fx.travel >= fx.stop - 1e-09 then
			for i, item in ipairs(fx.order) do
				if not fx.struck[item] and SpectralRush.targetable(bf, owner, item, a1) then
					fn1(bf, fx, item, a1, a2)
				end
			end

			fn2(fx)
		end
	end

	if fx.state == "turn" then
		local stateT = math.min(1, (fx.t - fx.stateT) / (fx.turnDur or M.TURN))
		local v2 = 1 - (1 - stateT) * (1 - stateT)

		fx.x, fx.y = fx.turnX + fx.dirX * M.DRIFT * v2, fx.turnY + fx.dirY * M.DRIFT * v2

		if stateT >= M.FLIP and not fx.flipT then
			fx.flipT, fx.flipX, fx.flipY, fx.face = fx.t, fx.x, fx.y, -(fx.face or 1)
		end

		if stateT >= 1 then
			fn3(fx)
		end
	end

	if fx.state == "return" then
		local retDur = math.min(1, (fx.t - fx.stateT) / fx.retDur)
		local v3 = retDur * retDur * (3 - 2 * retDur)
		local v4 = fx.x
		local v5 = fx.y

		fx.x, fx.y = fx.fromX + (fx.homeX - fx.fromX) * v3, fx.fromY + (fx.homeY - fx.fromY) * v3

		if not SpectralRush.canAct(owner) then
			fx.awakeningCancelled = true
		end

		if fx.returnDmgMul and SpectralRush.canAct(owner) then
			fn8(bf, fx, v4, v5, fx.x, fx.y, a1, a2)
		end

		if retDur >= 1 then
			for j, item2 in ipairs(fx.backOrder) do
				if not fx.backStruck[item2] and SpectralRush.targetable(bf, owner, item2, a1) then
					if not fx.struck[item2] then
						fx.backFresh = fx.backFresh - 1
					end

					fn7(bf, fx, item2, a1, a2)
				end
			end

			fx.state, fx.merged, fx.mergeT = "home", true, fx.t

			SpectralRush.merged(owner, fx)
		end
	end
end

return M
