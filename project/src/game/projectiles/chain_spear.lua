-- Submodule: src.game.projectiles.chain_spear

local space_hunter_projectile = require("src.game.projectiles.space_hunter_projectile")
local spellblade_vortex = require("src.game.projectiles.spellblade_vortex")

local M = {
	DRAG_BASE = 0.18,
	BITE = 0.14,
	SHEET = "src/sprites/units/SpearMan/04Legend/02LegendSpearMan_01Projectile.png",
	SPEED = 340,
	TIP = 26,
	CUT = 21,
	ROW = 16.5,
	CHAIN_X = 8.5,
	REACH = 180,
	RETRACT = 0.2,
	DRAG_SPEED = 300
}

M.GEO = {
	sheet = M.SHEET,
	chainX = M.CHAIN_X,
	row = M.ROW,
	cut = M.CUT,
	tip = M.TIP
}

local proxy = setmetatable({}, {
	__mode = "k"
})

function M.geometry(runtime)
	local spear = runtime and runtime.spear

	if not spear then
		return M.GEO
	end

	local v1 = proxy[spear]

	if not v1 then
		v1 = {
			sheet = spear.sheet or M.SHEET,
			chainX = spear.chainX or M.CHAIN_X,
			row = spear.row or M.ROW,
			cut = spear.cut or M.CUT,
			tip = spear.tip or M.TIP
		}
		proxy[spear] = v1
	end

	return v1
end

local function fn1(fx)
	local geo = fx.geo or M.GEO

	return (geo.cut - geo.chainX) * (fx.pixel or 2)
end

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and (unit.hp or 1) > 0
end

function M.launch(bf, unit, target, atk, a1)
	local skill = unit.skill or {}
	local runtime = require("src.game.awakening").runtime(unit).marker or {
		174,
		207,
		214
	}

	a1 = a1 or bf.getUnitAssetForAlly and bf:getUnitAssetForAlly(unit)

	local v1, v2 = space_hunter_projectile.findAttackMarker(a1, {
		exactPixel = true,
		cacheKey = "_chainSpearLaunchMarker",
		animation = skill.activeAnim or "attack2",
		frame = skill.releaseFrame or 3,
		r = runtime[1],
		g = runtime[2],
		b = runtime[3]
	})

	if not v1 then
		return nil
	end

	local px, py = spellblade_vortex.spritePoint(bf, unit, a1, v1, v2, false)
	local v3
	local v4

	if not target then
		v3, v4 = px + ((unit.facing or 1) < 0 and -M.REACH or M.REACH), py
	else
		v3, v4 = spellblade_vortex.targetPoint(bf, target)
	end

	return M.spawn(bf, unit, target, atk, px, py, v3, v4, {
		asset = a1,
		x = v1,
		y = v2
	})
end

function M.spawn(bf, unit, target, atk, px, py, a1, a2, a3)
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
		lastUpdateT = 0,
		holdSpawnPosition = true,
		dur = 1,
		t = 0,
		state = "flight",
		kind = "chain_spear",
		stateT = 0,
		dirX = v1 / dist,
		dirY = v2 / dist,
		hx = px,
		hy = py,
		hand = a3,
		aimX = a1,
		aimY = a2,
		owner = unit,
		target = target,
		atk = atk,
		dmgMul = skill.dmgMul or tonumber(runtime.dmgMul) or 1.5,
		pullTo = tonumber(runtime.pullTo) or 55,
		speed = M.SPEED,
		pixel = v3,
		geo = M.geometry(runtime),
		style = runtime.style,
		chainCast = require("src.game.combat").chain_casting.capture(unit),
		awakeningCast = unit._awakening and unit._awakening.cast
	}

	if runtime.bleedDur then
		fx.bleed = {
			mul = tonumber(runtime.bleedDmgMulPerTick) or 0.1,
			interval = tonumber(runtime.bleedTickInterval) or 0.5,
			dur = tonumber(runtime.bleedDur) or 3
		}
	end

	local v4 = fn1(fx)

	fx.x, fx.y = px + fx.dirX * v4, py + fx.dirY * v4
	bf.vfx = bf.vfx or {}
	bf.vfx[#bf.vfx + 1] = fx

	return fx
end

function M.chainEnd(fx)
	local v1 = fn1(fx)

	return fx.x - fx.dirX * v1, fx.y - fx.dirY * v1
end

local function fn2(fx)
	local ChainSpear = require("src.game.unit_abilities").chain_spear

	if fx.target then
		ChainSpear.release(fx.target, fx)
	end

	if fx.stuckX then
		fx.restX, fx.restY = fx.x - fx.stuckX, fx.y - fx.stuckY + (fx.footDY or 14)
	end

	fx.state, fx.stateT, fx.retractX, fx.retractY = "retract", fx.t, fx.x, fx.y
end

local function fn3(a1, fx)
	local px, py = spellblade_vortex.targetPoint(a1, fx.target, "idle", 1)

	fx.x, fx.y = px + fx.stuckX, py + fx.stuckY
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

	local ChainSpear = require("src.game.unit_abilities").chain_spear
	local owner = fx.owner

	fx.dur = (fx.t or 0) + 1

	if fx.hand and isUnitAlive(owner) then
		fx.hx, fx.hy = spellblade_vortex.spritePoint(a1, owner, fx.hand.asset, fx.hand.x, fx.hand.y, false)
	end

	if fx.state ~= "retract" and not ChainSpear.canAct(owner) then
		fn2(fx)
	end

	if fx.state == "flight" then
		local target = fx.target

		if target and ChainSpear.targetable(a1, owner, target, a2) then
			fx.aimX, fx.aimY = spellblade_vortex.targetPoint(a1, target)
		else
			fx.lost = true
		end

		local v2 = fx.aimX - fx.x
		local v3 = fx.aimY - fx.y
		local dist = math.sqrt(v2 * v2 + v3 * v3)
		local v4 = fx.speed * v1

		if dist > 1e-06 then
			fx.dirX, fx.dirY = v2 / dist, v3 / dist
		end

		if not (dist <= v4 + 1e-09) then
			fx.x, fx.y = fx.x + fx.dirX * v4, fx.y + fx.dirY * v4

			require("src.game.awakening").pathExtra(a1, owner, target, fx, "S20", "chain_path_atk_pct")
		else
			fx.x, fx.y = fx.aimX, fx.aimY

			require("src.game.awakening").pathExtra(a1, owner, target, fx, "S20", "chain_path_atk_pct")

			if not target or not not fx.lost then
				fn2(fx)
			else
				local px, py = spellblade_vortex.targetPoint(a1, target, "idle", 1)

				fx.stuckX, fx.stuckY = fx.x - px, fx.y - py

				local v5 = spellblade_vortex.targetCover(a1, target, nil, "idle", 1)

				fx.footDY = v5 and v5.half or 14
				fx.state, fx.stateT, fx.hitT = "bite", fx.t, fx.t
				fx.struck = ChainSpear.bite(a1, fx, a2, a3)
			end
		end
	elseif fx.state == "bite" then
		if not not ChainSpear.targetable(a1, owner, fx.target, a2) then
			fn3(a1, fx)

			if fx.t - fx.stateT >= M.BITE - 1e-09 then
				local v6, v7 = ChainSpear.dragGoal(a1, fx, a2)

				if v6 then
					local target2 = fx.target

					fx.state, fx.stateT, fx.progress, fx.dragged = "drag", fx.t, 0, true
					fx.fromX, fx.fromY, fx.toX, fx.toY = target2.x or 0, target2.y or 0, v6, v7
					fx.dragDur = M.DRAG_BASE + math.sqrt((v6 - fx.fromX)^2 + (v7 - fx.fromY)^2) / M.DRAG_SPEED

					ChainSpear.seize(target2, fx, fx.dragDur)
				else
					fn2(fx)
				end
			end
		else
			fn2(fx)
		end
	elseif fx.state == "drag" then
		local target3 = fx.target

		if not ChainSpear.targetable(a1, owner, target3, a2) then
			fn2(fx)
		else
			local dragDur = math.min(1, (fx.t - fx.stateT) / fx.dragDur)
			local v8 = dragDur * dragDur * (3 - 2 * dragDur) - fx.progress * fx.progress * (3 - 2 * fx.progress)

			fx.progress = dragDur
			target3.x, target3.y = (target3.x or 0) + (fx.toX - fx.fromX) * v8, (target3.y or 0) + (fx.toY - fx.fromY) * v8

			if target3._chainSpearDrag then
				target3._chainSpearDrag.t = fx.t - fx.stateT
			end

			fn3(a1, fx)

			if dragDur >= 1 then
				fn2(fx)
			end
		end
	end

	if fx.state == "retract" then
		local RETRACT = math.min(1, (fx.t - fx.stateT) / M.RETRACT)
		local v9 = fn1(fx)
		local v10 = fx.hx + fx.dirX * v9
		local v11 = fx.hy + fx.dirY * v9
		local v12 = RETRACT * RETRACT

		fx.x, fx.y = fx.retractX + (v10 - fx.retractX) * v12, fx.retractY + (v11 - fx.retractY) * v12

		if RETRACT >= 1 then
			fx.finished = true
		end
	end
end

return M
