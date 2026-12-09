-- Submodule: src.game.unit_abilities.flash_slash

local chain_spear = require("src.game.unit_abilities.chain_spear")
local shadow_step = require("src.game.unit_abilities.shadow_step")
local dimensional_duel = require("src.game.unit_abilities.dimensional_duel")

local M = {
	GAP = 4,
	LINGER = 0.5,
	MARGIN = 14,
	VANISH = 6,
	canAct = chain_spear.canAct
}

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and (unit.hp or 0) > 0
end

local function fn1(bf)
	return require("src.game.combat").battle_speed.x1Now(bf)
end

local function fn2(bf, fx, a1)
	local v1 = fn1(bf)

	a1.gap, fx.flashX1 = v1 - (fx.flashX1 or -9), v1

	return v1
end

function M.runtime(unit)
	return require("src.game.awakening").runtime(unit)
end

function M.matches(unit)
	return unit ~= nil and unit.skill ~= nil and unit.skill.kind == "FlashSlash"
end

function M.charges(unit)
	return math.max(1, math.floor(tonumber(M.runtime(unit).charges) or 7))
end

function M.maxTargets(unit)
	return math.max(1, math.floor(tonumber(M.runtime(unit).maxTargets) or 1))
end

function M.onBasic(unit)
	if not M.matches(unit) or unit.skill.flashCast then
		return
	end

	local skill = unit.skill

	skill.flashCharge = math.min(M.charges(unit), (skill.flashCharge or 0) + 1)
end

function M.barFill(unit)
	local skill = unit and unit.skill

	if not skill or skill.flashCast then
		return 0
	end

	return (skill.flashCharge or 0) / M.charges(unit)
end

function M.targetable(bf, unit, enemy, fn)
	if not isUnitAlive(enemy) or fn and not fn(enemy, unit, bf) then
		return false
	end

	if _G.__slotStage6RiftTargetAllowed and not _G.__slotStage6RiftTargetAllowed(bf, unit, enemy) then
		return false
	end

	local area = bf.area

	return enemy._enteredBattlefield == true or not area or not area.w or (enemy.x or 0) <= area.x + area.w - M.MARGIN and (enemy.x or 0) >= area.x + M.MARGIN
end

function M.farthest(bf, unit, fn, distFn)
	local v1
	local v2

	for i, enemy in ipairs(bf.enemies or {}) do
		if M.targetable(bf, unit, enemy, fn) then
			local v3 = distFn and distFn(unit, enemy) or ((enemy.x or 0) - (unit.x or 0))^2 + ((enemy.y or 0) - (unit.y or 0))^2

			if not v2 or v3 > v2 + 1e-09 then
				v1, v2 = enemy, v3
			end
		end
	end

	return v1
end

function M.nextTarget(bf, unit, flashCast, fn)
	local battle = bf.ui and bf.ui.battle
	local rangeEllipseYScale = math.max(0.1, math.min(1, tonumber(battle and battle.rangeEllipseYScale) or 0.5))
	local v1
	local v2

	for i, enemy in ipairs(bf.enemies or {}) do
		if not flashCast.struck[enemy] and M.targetable(bf, unit, enemy, fn) then
			local v3 = ((enemy.x or 0) - flashCast.homeX)^2 + (((enemy.y or 0) - flashCast.homeY) / rangeEllipseYScale)^2

			if not v2 or v3 > v2 + 1e-09 then
				v1, v2 = enemy, v3
			end
		end
	end

	return v1
end

local function fn3(unit)
	return unit._bodyColX and unit._bodyColW and unit._bodyColX + unit._bodyColW * 0.5 or unit.x or 0, unit._bodyColW or 24
end

function M.behind(bf, unit, unit2, a1)
	local v1, v2 = fn3(unit)
	local v3, v4 = fn3(unit2)
	local v5 = v3 + (v3 >= (a1 or v1) and 1 or -1) * ((v4 + v2) * 0.5 + M.GAP)
	local v6 = (unit.x or 0) + v5 - v1
	local v7 = unit2.y or unit.y or 0
	local area = bf.area

	if area and area.w then
		local v8 = (unit.x or 0) - v1

		v6 = math.max(area.x + M.MARGIN + v2 * 0.5 + v8, math.min(area.x + area.w - M.MARGIN - v2 * 0.5 + v8, v6))
	end

	local v9, v10 = require("src.game.combat").stage6_rift.clampDestinationToLane(bf, unit, v6, v7)

	v7 = v10 or v7

	local v11 = v6 <= (unit2.x or 0) and 1 or -1

	return v6, v7, v11
end

local function fn4(unit, a1, a2)
	unit.x, unit.y = (unit.x or 0) + a1, (unit.y or 0) + a2

	for i, item in ipairs({
		"colX",
		"_bodyColX"
	}) do
		if unit[item] then
			unit[item] = unit[item] + a1
		end
	end

	for j, item2 in ipairs({
		"colY",
		"_bodyColY"
	}) do
		if unit[item2] then
			unit[item2] = unit[item2] + a2
		end
	end

	unit._posLerp = nil
end

local function fn5(bf, unit, fx)
	local v1 = shadow_step.pose(bf, unit)
	local v2 = {
		x = v1.footX,
		y = v1.footY,
		face = (unit.facing or 1) < 0 and -1 or 1
	}
	local asset = v1.asset
	local idle = asset and (asset.bodyBounds or asset.bounds and asset.bounds.idle and asset.bounds.idle[1])

	if not idle or not v1.x0 then
		v2.cx, v2.cy = v2.x, v2.y - 22
	else
		v2.cx = v1.x0 + (idle.x + idle.w * 0.5) * (v1.dx or 2)
		v2.cy = v1.y0 + (idle.y + idle.h * 0.5) * (v1.dy or 2)
	end

	if fx then
		fx.pose, fx.cx, fx.cy = v1, v2.cx, v2.cy
	end

	return v2
end

M.spot = fn5

function M.finish(unit)
	local skill = unit.skill
	local flashCast = skill and skill.flashCast

	if flashCast and flashCast.fx and flashCast.fx.phase ~= "done" then
		flashCast.fx.phase, flashCast.fx.at.done = "done", flashCast.fx.t or 0
	end

	if skill then
		skill.state, skill.active, skill.flashCast, skill.cdT = nil, false, nil, require("src.game.combat").chain_casting.reset(skill)
	end

	unit._casting, unit._suppressAttack = false, false
	unit._forceAnim, unit._forceAnimT = nil, 0
end

local function fn6(unit, a1, a2)
	unit.anim.name, unit.anim.frame, unit.anim.t, unit.anim.reverse = a1, a2 or 1, 0
	unit.anim._desynced = true
	unit._forceAnim = a1
end

local function fn7(flashCast, a1)
	flashCast.phase = a1

	local fx = flashCast.fx

	if fx then
		fx.phase = a1
		fx.at[a1] = fx.t or 0

		if a1 == "hop" or a1 == "back" then
			fx.slashPose = fx.pose

			local to = fx.legs[#fx.legs] and fx.legs[#fx.legs].to

			fx.legs[#fx.legs + 1] = {
				from = to,
				pose = fx.pose,
				vanishT = fx.t or 0
			}
		end
	end
end

function M.teleportAnim(unit)
	return M.runtime(unit).teleportAnim or "attack3"
end

function M.slashAnim(unit)
	return M.runtime(unit).activeAnim or "attack2"
end

function M.animOf(unit, flashCast)
	return flashCast.phase == "slash" and M.slashAnim(unit) or M.teleportAnim(unit)
end

function M.updateCast(bf, unit, a1, fn, distFn)
	local skill = unit.skill

	if not M.canAct(unit) then
		if skill.flashCast then
			M.finish(unit)
		end

		return
	end

	local flashCast = skill.flashCast

	if flashCast then
		if not unit.anim or unit.anim.name ~= M.animOf(unit, flashCast) then
			M.finish(unit)

			return
		end

		unit._casting, unit._suppressAttack = true, true
		unit._forceAnim, unit._forceAnimT = unit.anim.name, math.max(0.2, a1 + 0.1)
		unit.facing = flashCast.face

		return
	end

	if (skill.flashCharge or 0) < M.charges(unit) or unit._pendingWarriorHit or not unit.anim or dimensional_duel.of(unit) then
		return
	end

	local target = M.farthest(bf, unit, fn, distFn)

	if not target then
		return
	end

	require("src.game.combat").chain_casting.begin(unit)

	skill.state, skill.active, skill.flashCharge = "active", true, 0
	unit._pendingWarriorHit, unit.shotPending, unit.pendingTarget = nil, false
	unit._casting, unit._suppressAttack = true, true
	unit._forceAnimT = math.max(0.2, a1 + 0.1)

	fn6(unit, M.teleportAnim(unit), 1)

	local v1 = (unit.facing or 1) < 0 and -1 or 1
	local v2 = {
		count = 0,
		phase = "out",
		target = target,
		homeX = unit.x,
		homeY = unit.y,
		homeBodyX = fn3(unit),
		homeFace = v1,
		face = v1,
		struck = {}
	}

	skill.flashCast = v2
	v2.awakeningMissing = require("src.game.awakening").missingSlashes(bf, unit, fn)

	local runtime = M.runtime(unit)
	local fx = {
		t = 0,
		kind = "flash_slash",
		phase = "out",
		dur = math.huge,
		at = {
			out = 0
		},
		owner = unit,
		target = target,
		style = runtime.style,
		legs = {},
		strikes = {},
		pixel = math.max(1, math.floor(require("src.game.projectiles").spellblade_vortex.drawSize(bf) / 32 + 0.5)),
		x1 = fn1(bf)
	}

	fx.home = fn5(bf, unit, fx)
	fx.homePose = fx.pose
	fx.legs[1] = {
		vanishT = 0,
		from = fx.home,
		pose = fx.pose
	}
	fx.animFrame, fx.animName, fx.face = 1, unit.anim.name, v1
	v2.fx = fx
	bf.vfx = bf.vfx or {}
	bf.vfx[#bf.vfx + 1] = fx
end

function M.frameDuration(unit, a1, a2)
	local skill = unit.skill

	if not skill or not skill.flashCast then
		return a1, a2
	end

	return tonumber(skill.animationSpeed) or tonumber(M.runtime(unit).animationSpeed) or 0.08, 1
end

local function fn8(bf, unit, flashCast)
	local fx = flashCast.fx

	if not fx then
		return
	end

	local v1 = fn5(bf, unit, fx)
	local legs = fx.legs[#fx.legs]

	if legs then
		legs.to, legs.appearT = v1, fx.t or 0
		legs.appearX1 = fn2(bf, fx, legs)
	end

	if flashCast.phase == "in" then
		if flashCast.count == 0 then
			fx.dest = v1
		end
	else
		fx.back = v1
	end
end

function M.onAnimation(bf, unit, a1, a2, fn, distFn, fn9)
	local skill = unit.skill
	local flashCast = skill and skill.flashCast

	if not flashCast then
		return
	end

	if not M.canAct(unit) or not unit.anim or unit.anim.name ~= M.animOf(unit, flashCast) then
		M.finish(unit)

		return
	end

	local frame = unit.anim.frame or 1
	local fx = flashCast.fx

	if flashCast.phase == "out" or flashCast.phase == "hop" or flashCast.phase == "back" then
		if frame <= M.VANISH then
			return
		end

		local enemy

		if flashCast.phase ~= "back" then
			enemy = flashCast.target

			if flashCast.count > 0 or not M.targetable(bf, unit, enemy, fn) then
				enemy = flashCast.count == 0 and M.farthest(bf, unit, fn, distFn) or M.nextTarget(bf, unit, flashCast, fn)
			end
		end

		if enemy then
			flashCast.target = enemy

			local v1, v2, v3 = M.behind(bf, unit, enemy, flashCast.homeBodyX)

			fn4(unit, v1 - unit.x, v2 - unit.y)

			flashCast.face = v3

			fn7(flashCast, "in")

			if fx then
				fx.target = enemy
			end
		else
			fn4(unit, flashCast.homeX - unit.x, flashCast.homeY - unit.y)

			flashCast.face = flashCast.homeFace

			fn7(flashCast, "home")
		end

		unit.facing = flashCast.face
		unit.anim.frame, unit.anim.t = M.VANISH + 1, 0

		fn8(bf, unit, flashCast)

		return
	end

	local frames = a1 and a1.animations and a1.animations[unit.anim.name] and a1.animations[unit.anim.name].frames or 10

	if flashCast.phase == "in" then
		if frames < frame then
			fn7(flashCast, "slash")
			fn6(unit, M.slashAnim(unit), 1)

			flashCast.hit = false

			if fx then
				fx.strikes[#fx.strikes + 1] = {
					target = flashCast.target,
					k = flashCast.count + 1,
					gatherT = fx.t or 0,
					face = flashCast.face
				}
			end
		end

		return
	end

	if flashCast.phase == "slash" then
		local runtime = M.runtime(unit)
		local releaseFrame = tonumber(skill.releaseFrame) or tonumber(runtime.releaseFrame) or 6

		if not flashCast.hit and releaseFrame <= frame then
			unit.anim.frame, unit.anim.t = releaseFrame, 0
			flashCast.hit = true
			flashCast.count = flashCast.count + 1

			local target = flashCast.target

			flashCast.struck[target] = true

			local strikes = fx and fx.strikes[#fx.strikes]

			if fx then
				fx.at.hit = fx.t or 0
			end

			if strikes then
				strikes.hitT = fx.t or 0
				strikes.hitX1 = fn2(bf, fx, strikes)
			end

			if M.targetable(bf, unit, target, fn) then
				local SpellbladeVortex = require("src.game.projectiles").spellblade_vortex
				local px, py = SpellbladeVortex.targetPoint(bf, target)
				local v4 = SpellbladeVortex.targetCover(bf, target)
				local v5 = {
					x = px,
					y = py,
					half = v4 and v4.half or 16,
					target = target
				}

				if strikes then
					strikes.hit = v5
				end

				if fx and flashCast.count == 1 then
					fx.hit = v5
				end

				local v6 = flashCast.count == 1 and (tonumber(runtime.dmgMul) or 1.5) or tonumber(runtime.extraDmgMul) or tonumber(runtime.dmgMul) or 1.5

				if fn9 then
					fn9(target, (a2 or 0) * (v6 + (flashCast.count == 1 and flashCast.awakeningMissing or 0)), unit, nil, {
						flashSlash = true,
						battleSkillDamage = true,
						basicAttack = false
					})
				end
			end

			return
		end

		if frames < frame then
			local v7 = flashCast.count < M.maxTargets(unit) and M.nextTarget(bf, unit, flashCast, fn)

			fn7(flashCast, v7 and "hop" or "back")
			fn6(unit, M.teleportAnim(unit), 1)
		end

		return
	end

	if flashCast.phase == "home" and frames < frame then
		if fx then
			fx.at.done, fx.at.doneX1 = fx.t or 0, fn1(bf)
			fx.phase = "done"
		end

		M.finish(unit)

		unit.anim.name, unit.anim.frame, unit.anim.t = "idle", 1, 0
	end
end

function M.track(bf, fx)
	local owner = fx.owner

	fx.x1 = fn1(bf)

	if fx.phase ~= "done" and isUnitAlive(owner) then
		fn5(bf, owner, fx)

		fx.animFrame, fx.animName, fx.face = owner.anim and owner.anim.frame or 1, owner.anim and owner.anim.name, (owner.facing or 1) < 0 and -1 or 1
	elseif fx.phase ~= "done" then
		fx.phase, fx.at.done = "done", fx.t or 0
	end

	if fx.phase == "done" then
		fx.at.doneX1 = fx.at.doneX1 or fx.x1

		if (fx.t or 0) - (fx.at.done or 0) >= M.LINGER and fx.x1 - fx.at.doneX1 >= M.LINGER then
			fx.finished = true
		end
	end
end

function M.endBattle(bf)
	for i, unit in ipairs(bf and bf.allies or {}) do
		if M.matches(unit) then
			if unit.skill.flashCast then
				M.finish(unit)
			end

			unit.skill.flashCharge = 0
		end
	end

	for j, item in ipairs(bf and bf.vfx or {}) do
		if item.kind == "flash_slash" then
			item.finished = true
		end
	end
end

return M
