-- Submodule: src.game.projectiles.spellblade_vortex

local space_hunter_projectile = require("src.game.projectiles.space_hunter_projectile")

local M = {
	speed = 220,
	drawSize = function(bf)
		local v1 = (bf.ui or {}).battle or {}

		if (v1.allySize32 or 0) > 0 then
			return math.max(32, math.floor(v1.allySize32 / 32) * 32)
		end

		local area = bf.area or {}

		return 32 * math.max(1, math.ceil(math.floor(math.min(area.w or 320, area.h or 320) * 0.12 * (v1.unitScale or 1)) / 32))
	end
}

function M.spritePoint(bf, unit, a1, a2, a3, a4, a5)
	local v1 = M.drawSize(bf)
	local frameW = a1.frameW or 32
	local frameH = a1.frameH or 32
	local v2 = a4 and math.max(1, math.floor(v1 / 32 + 0.5)) or require("src.ui.widgets").sprite_anchor.uniformScale(a1, v1)
	local v3 = not a5 and _G.__slotBattleSpriteAirLift and _G.__slotBattleSpriteAirLift(unit, v1) or 0
	local spaceKnightWindupFacing = tonumber(unit._spaceKnightWindupFacing) or tonumber(unit._twinStarBarrierFacing) or tonumber(unit._starJudgeScaleFacing) or unit.facing or a4 and -1 or 1
	local v4 = v2
	local v5 = v2
	local v6
	local v7

	if a4 then
		v6, v7 = math.floor((unit.x or 0) + 0.5), math.floor((unit.y or 0) - v3 + 0.5)

		if a5 or not _G.__slotApplyEnemyHitShake then
			v6 = v6 + (tonumber(unit._enemyTurnX) or 0)
		else
			v6, v7 = _G.__slotApplyEnemyHitShake(unit, v6, v7)
		end

		for i, item in ipairs({
			{
				"braceSquash",
				0.25,
				0.18,
				1
			},
			{
				"curseSquash",
				0.16,
				0.22,
				0.72
			}
		}) do
			local v8 = unit[item[1]]

			if v8 and v8.t and v8.dur then
				local dur = math.max(0, math.min(1, v8.t / math.max(0.001, v8.dur or item[3])))
				local v9 = (v8.amt or item[2]) * math.sin(dur * math.pi)

				v4, v5 = v4 * (1 + v9), v5 * (1 - v9 * item[4])
			end
		end

		a2, a3 = a2 - frameW * 0.5, a3 - frameH * 0.5
	else
		local prevX = not a5 and unit.promoteVis and unit.promoteVis.prevX or unit.x or 0

		v6 = math.floor(prevX - frameW * v2 * 0.5)
		v7 = math.floor((not a5 and unit.promoteVis and unit.promoteVis.prevY or (unit.y or 0) - v3) - v1 * 0.5)

		if a1.pixelScaleBase then
			v7 = v7 + v1 - frameH * v2
		end

		local v10, v11 = require("src.ui.widgets").sprite_anchor.allyShift(unit, a1, v1, bf.ui and bf.ui.battle, prevX)

		v6, v7 = v6 + v10, v7 + v11

		local hitShake = unit.hitShake

		if not a5 and hitShake and hitShake.t and hitShake.dur then
			local dur2 = math.max(0, math.min(1, hitShake.t / math.max(0.001, hitShake.dur)))

			v6 = v6 + math.floor((hitShake.amp or 2) * (1 - dur2) + 0.5) * (math.floor(hitShake.t * 60) % 2 == 0 and -1 or 1)
		end

		if not a5 then
			v6, v7, v4, v5 = require("src.game.awakening").basicVisual(unit, v6, v7, v4, v5)
		end

		if spaceKnightWindupFacing < 0 then
			v6 = v6 + frameW * v4
			a2 = -a2
		end
	end

	if a4 and spaceKnightWindupFacing < 0 then
		a2 = -a2
	end

	local v12, v13 = v6 + a2 * v4, v7 + a3 * v5 - (not a5 and unit._jumpYOffset or 0)
	local v14 = _G.Render2 and _G.Render2.getUnitVisualScale and _G.Render2.getUnitVisualScale(unit, v1) or 1
	local v15 = (unit.enlargeScale or 1) * v14

	if math.abs(v15 - 1) > 0.001 then
		local v16 = (tonumber(unit.demonLordDominionScale) or 1) > 1.0001 and frameH * v2 or v1
		local v17 = math.floor(unit.x or 0)
		local v18 = math.floor((unit.y or 0) + v16 * 0.5)

		if math.abs(v14 - 1) > 0.001 then
			v17, v18 = math.floor((unit.x or 0) + 0.5), math.floor((unit.y or 0) + 0.5) + math.floor(v16 * 0.5 + 0.5)
		end

		v12, v13 = v17 + (v12 - v17) * v15, v18 + (v13 - v18) * v15
	end

	return v12, v13
end

local function fn1(bf, unit, a1, a2)
	local getUnitAssetForEnemy = bf.getUnitAssetForEnemy and bf:getUnitAssetForEnemy(unit) or bf.assets and bf.assets.units and bf.assets.units[unit.skin or unit.kind]

	if not getUnitAssetForEnemy or not getUnitAssetForEnemy.imageData then
		return nil
	end

	local v1 = a1 or unit.anim and unit.anim.name or "idle"

	if not getUnitAssetForEnemy.animations or not getUnitAssetForEnemy.animations[v1] then
		v1 = getUnitAssetForEnemy.animations and getUnitAssetForEnemy.animations.walk and "walk" or "idle"
	end

	local quads = getUnitAssetForEnemy.quads and getUnitAssetForEnemy.quads[v1]
	local frame = quads and quads[math.max(1, math.min(#quads, a2 or unit.anim and unit.anim.frame or 1))]

	if not frame then
		return nil
	end

	local qx, qy, qw, qh = frame:getViewport()
	local v2 = qx .. ":" .. qy .. ":" .. qw .. ":" .. qh

	getUnitAssetForEnemy._spellbladeAnchors = getUnitAssetForEnemy._spellbladeAnchors or {}

	local spellbladeAnchors = getUnitAssetForEnemy._spellbladeAnchors[v2]

	if not spellbladeAnchors then
		local v3
		local v4
		local v5
		local v6

		for i = 0, qh - 1 do
			local v7
			local v8

			for j = 0, qw - 1 do
				local pxR, pxG, pxB, pxA = getUnitAssetForEnemy.imageData:getPixel(qx + j, qy + i)

				if pxA > 0 then
					v7 = v7 or j
					v8 = j
				end
			end

			if v7 then
				v3 = v3 or i
				v4 = i
				v5, v6 = v7, v8
			end
		end

		if v3 then
			spellbladeAnchors = {
				x = (v5 + v6 + 1) * 0.5,
				y = (v3 + v4 + 1) * 0.5,
				half = (v4 - v3 + 1) * 0.5
			}
			getUnitAssetForEnemy._spellbladeAnchors[v2] = spellbladeAnchors
		end
	end

	return getUnitAssetForEnemy, frame, spellbladeAnchors
end

function M.targetPoint(bf, target, a1, a2)
	local v1, v2, v3 = fn1(bf, target, a1, a2)

	if v3 then
		return M.spritePoint(bf, target, v1, v3.x, v3.y, true)
	end

	return target.x or 0, target.y or 0
end

function M.targetCover(bf, unit, a1, a2, a3)
	local v1, v2, v3 = fn1(bf, unit)

	if not v3 then
		return nil
	end

	if a2 then
		local v4, v5, v6 = fn1(bf, unit, a2, a3)

		v3 = v6 or v3
	end

	a1 = a1 or {}

	local px, py = M.spritePoint(bf, unit, v1, 0, 0, true)
	local px2, py2 = M.spritePoint(bf, unit, v1, 1, 1, true)

	a1.data, a1.ox, a1.oy, a1.ux, a1.uy = v1.imageData, px, py, px2 - px, py2 - py
	a1.qx, a1.qy, a1.qw, a1.qh = v2:getViewport()
	a1.half = v3.half * math.abs(py2 - py)

	return a1
end

function M.launch(bf, unit, target, atk, metric, a1)
	local skill = unit.skill or {}

	a1 = a1 or bf.getUnitAssetForAlly and bf:getUnitAssetForAlly(unit)

	local v1, v2 = space_hunter_projectile.findAttackMarker(a1, {
		g = 171,
		r = 139,
		exactPixel = true,
		cacheKey = "_spellbladeLaunchMarker",
		animation = "attack2",
		frame = 3,
		b = 195
	})

	if not v1 then
		return nil
	end

	local px, py = M.spritePoint(bf, unit, a1, v1, v2, false)
	local px2, py2 = M.targetPoint(bf, target)
	local v3 = math.sqrt((px2 - px)^2 + (py2 - py)^2) / M.speed
	local v4 = {
		t = 0,
		lastUpdateT = 0,
		state = "flight",
		holdSpawnPosition = true,
		kind = "spellblade_vortex",
		x = px,
		y = py,
		sx = px,
		sy = py,
		pixel = math.max(1, math.floor(M.drawSize(bf) / 32 + 0.5)),
		speed = M.speed,
		dirX = px2 - px,
		dirY = py2 - py,
		flight = v3,
		spinDuration = skill.dur or 0.8,
		dur = v3 + (skill.dur or 0.8),
		owner = unit,
		target = target,
		atk = atk,
		dmgMul = skill.dmgMul or 1.4,
		splashDmgMul = skill.splashDmgMul or 0.8,
		pullDistance = skill.pullDistance or 50,
		metric = metric,
		chainCast = require("src.game.combat").chain_casting.capture(unit),
		awakeningCast = unit._awakening and unit._awakening.cast
	}

	bf.vfx = bf.vfx or {}
	bf.vfx[#bf.vfx + 1] = v4

	return v4
end

function M.update(bf, fx, a1, a2)
	if fx.finished then
		return
	end

	local SpellbladeVortex = require("src.game.unit_abilities").spellblade_vortex

	if fx.holdSpawnPosition then
		fx.holdSpawnPosition = nil
		fx.t = 0
		fx.lastUpdateT = 0

		return
	end

	local v1 = math.max(0, (fx.t or 0) - (fx.lastUpdateT or 0))

	fx.lastUpdateT = fx.t or 0

	if not fx.applied then
		if not SpellbladeVortex.targetable(bf, fx.owner, fx.target, a1) then
			fx.finished = true

			return
		end

		local px, py = M.targetPoint(bf, fx.target)
		local v2 = px - fx.x
		local v3 = py - fx.y
		local dist = math.sqrt(v2 * v2 + v3 * v3)
		local v4 = fx.speed * v1

		fx.dirX, fx.dirY = v2, v3

		if not (dist <= v4 + 1e-07) then
			fx.x, fx.y = fx.x + v2 / dist * v4, fx.y + v3 / dist * v4
			fx.dur = (fx.t or 0) + dist / fx.speed + fx.spinDuration
		else
			fx.x, fx.y = px, py
			fx.flight = (fx.t or 0) - v1 + dist / fx.speed
			fx.dur = fx.flight + fx.spinDuration
			fx.state = "vortex"

			SpellbladeVortex.impact(bf, fx, a1, a2)
		end
	end

	if fx.applied and not fx.finished then
		fx.x, fx.y = M.targetPoint(bf, fx.target)
		fx.cover = M.targetCover(bf, fx.target, fx.cover)

		local spinDuration = math.max(0, math.min(1, ((fx.t or 0) - fx.flight) / fx.spinDuration))

		SpellbladeVortex.advancePull(bf, fx, spinDuration, a1)

		if spinDuration >= 1 then
			fx.finished = true
		end
	end
end

return M
