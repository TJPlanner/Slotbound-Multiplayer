-- Submodule: src.game.unit_abilities.reapers_dance

local chain_spear = require("src.game.unit_abilities.chain_spear")

local M = {
	LINGER = 0.9,
	canAct = chain_spear.canAct
}

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and (unit.hp or 0) > 0
end

function M.runtime(unit)
	return require("src.game.awakening").runtime(unit)
end

function M.anim(unit)
	return unit.skill and unit.skill.activeAnim or M.runtime(unit).activeAnim or "attack3"
end

function M.targetable(bf, unit, enemy, fn)
	return isUnitAlive(enemy) and (not fn or fn(enemy, unit, bf)) and (not _G.__slotStage6RiftTargetAllowed or _G.__slotStage6RiftTargetAllowed(bf, unit, enemy))
end

function M.targets(bf, unit, fn, distFn)
	distFn = distFn or bf._awakeningMetric

	local runtime = M.runtime(unit)
	local radius = tonumber(runtime.radius) or 70
	local maxTargets = math.max(1, math.floor(tonumber(runtime.maxTargets) or 3))
	local list = {}

	for i, enemy in ipairs(bf.enemies or {}) do
		if M.targetable(bf, unit, enemy, fn) then
			local skillReachSquared = require("src.game.combat").skill_reach.squared(unit, enemy, distFn and distFn(unit, enemy) or ((enemy.x or 0) - (unit.x or 0))^2 + ((enemy.y or 0) - (unit.y or 0))^2)

			if skillReachSquared <= radius * radius then
				list[#list + 1] = {
					e = enemy,
					d = skillReachSquared,
					index = i
				}
			end
		end
	end

	table.sort(list, function(a, b)
		if a.d == b.d then
			return a.index < b.index
		end

		return a.d < b.d
	end)

	local v1 = {}

	for j = 1, math.min(maxTargets, #list) do
		v1[j] = list[j].e
	end

	return v1
end

function M.finish(unit)
	local skill = unit.skill
	local danceCast = skill and skill.danceCast

	if danceCast and danceCast.fx and danceCast.fx.state == "charge" then
		danceCast.fx.finished = true
	end

	if skill then
		skill.state, skill.active, skill.danceCast, skill.cdT = nil, false, nil, require("src.game.combat").chain_casting.reset(skill)
	end

	unit._casting, unit._suppressAttack = false, false
	unit._forceAnim, unit._forceAnimT = nil, 0
end

function M.pose(bf, unit, fx)
	local getUnitAssetForAlly = bf.getUnitAssetForAlly and bf:getUnitAssetForAlly(unit)

	if not getUnitAssetForAlly or not getUnitAssetForAlly.animations then
		fx.pose = nil

		return
	end

	local ShrinkRay = require("src.game.projectiles").shrink_ray
	local v1, v2 = ShrinkRay.pixel(bf, unit, getUnitAssetForAlly, 0, 0)
	local v3, v4 = ShrinkRay.pixel(bf, unit, getUnitAssetForAlly, 1, 1)
	local name = unit.anim and unit.anim.name or "idle"

	if not getUnitAssetForAlly.animations[name] then
		name = getUnitAssetForAlly.animationAliases and getUnitAssetForAlly.animationAliases[name] or "idle"
	end

	if not getUnitAssetForAlly.animations[name] then
		name = "idle"
	end

	local frames = getUnitAssetForAlly.animations[name] and getUnitAssetForAlly.animations[name].frames or 1
	local quads = getUnitAssetForAlly.quads and getUnitAssetForAlly.quads[name]

	fx.pose = {
		x0 = v1,
		y0 = v2,
		dx = v3 - v1,
		dy = v4 - v2,
		asset = getUnitAssetForAlly,
		quad = quads and quads[math.max(1, math.min(frames, unit.anim and unit.anim.frame or 1))]
	}

	local bodyBounds = getUnitAssetForAlly.bodyBounds or getUnitAssetForAlly.bounds and getUnitAssetForAlly.bounds.idle and getUnitAssetForAlly.bounds.idle[1]

	if bodyBounds then
		fx.cx, fx.cy = ShrinkRay.pixel(bf, unit, getUnitAssetForAlly, bodyBounds.x + bodyBounds.w * 0.5, bodyBounds.y + bodyBounds.h * 0.5)
	end
end

function M.place(bf, unit, fx)
	local v1
	local v2

	if bf.entityGroundPoint then
		v1, v2 = bf:entityGroundPoint(unit)
	end

	fx.x, fx.footY = v1 or unit.x or 0, v2 or (unit.y or 0) + 32
	fx.y = fx.footY - 10 * (fx.pixel or 2)
	fx.face = (unit.facing or 1) < 0 and -1 or 1

	M.pose(bf, unit, fx)

	fx.cx, fx.cy = fx.cx or fx.x, fx.cy or fx.y
end

function M.charge(bf, unit)
	local runtime = M.runtime(unit)
	local fx = {
		state = "charge",
		t = 0,
		kind = "reapers_dance",
		dur = math.huge,
		owner = unit,
		style = runtime.style,
		hits = {},
		radius = tonumber(runtime.radius) or 70,
		linger = tonumber(runtime.linger),
		pixel = math.max(1, math.floor(require("src.game.projectiles").spellblade_vortex.drawSize(bf) / 32 + 0.5))
	}

	M.place(bf, unit, fx)

	bf.vfx = bf.vfx or {}
	bf.vfx[#bf.vfx + 1] = fx

	return fx
end

function M.updateCast(bf, unit, dt, fn, distFn)
	local skill = unit.skill

	if not M.canAct(unit) then
		if skill.danceCast then
			M.finish(unit)
		end

		return
	end

	local v1 = M.anim(unit)

	if skill.danceCast then
		if not unit.anim or unit.anim.name ~= v1 then
			M.finish(unit)

			return
		end

		unit._casting, unit._suppressAttack = true, true
		unit._forceAnim, unit._forceAnimT = v1, math.max(0.2, dt + 0.1)

		return
	end

	skill.cdT = math.min(skill.cd or 7, (skill.cdT or 0) + dt)

	if skill.cdT < (skill.cd or 7) then
		return
	end

	skill.ready = true

	if not unit.anim or not M.targets(bf, unit, fn, distFn)[1] then
		return
	end

	require("src.game.combat").chain_casting.begin(unit)

	skill.state, skill.active, skill.ready, skill.cdT = "active", true, false, require("src.game.combat").chain_casting.reset(skill)
	skill.danceCast = {
		struck = false
	}
	unit._pendingDuelistHit, unit.shotPending, unit.pendingTarget = nil, false
	unit._casting, unit._suppressAttack = true, true
	unit._forceAnim, unit._forceAnimT = v1, math.max(0.2, dt + 0.1)
	unit.anim.name, unit.anim.frame, unit.anim.t, unit.anim.reverse = v1, 1, 0
	unit.anim._desynced = true
	skill.danceCast.fx = M.charge(bf, unit)
end

function M.frameDuration(unit, a1, a2)
	local skill = unit.skill

	if not skill or not skill.danceCast or not unit.anim or unit.anim.name ~= M.anim(unit) then
		return a1, a2
	end

	return tonumber(skill.animationSpeed) or tonumber(M.runtime(unit).animationSpeed) or 0.08, 1
end

function M.onAnimation(bf, unit, a1, a2, fn, distFn, fn2)
	local skill = unit.skill
	local danceCast = skill and skill.danceCast

	if not danceCast then
		return
	end

	local v1 = M.anim(unit)

	if not M.canAct(unit) or not unit.anim or unit.anim.name ~= v1 then
		M.finish(unit)

		return
	end

	local runtime = M.runtime(unit)
	local releaseFrame = tonumber(skill.releaseFrame) or tonumber(runtime.releaseFrame) or 7

	if not danceCast.struck and releaseFrame <= (unit.anim.frame or 1) then
		unit.anim.frame, unit.anim.t = releaseFrame, 0
		danceCast.struck = true

		local fx = danceCast.fx

		if not fx or not not fx.finished then
			fx = M.charge(bf, unit)
			danceCast.fx = fx
		end

		M.place(bf, unit, fx)

		fx.state, fx.sweepT = "sweep", fx.t
		fx.sweepPose, fx.sweepCx, fx.sweepCy = fx.pose, fx.cx, fx.cy

		local SpellbladeVortex = require("src.game.projectiles").spellblade_vortex

		for i, target in ipairs(M.targets(bf, unit, fn, distFn)) do
			local px, py = SpellbladeVortex.targetPoint(bf, target)
			local v2 = SpellbladeVortex.targetCover(bf, target)

			fx.hits[#fx.hits + 1] = {
				target = target,
				x = px,
				y = py,
				half = v2 and v2.half or 16
			}

			if fn2 then
				fn2(target, (a2 or 0) * (tonumber(runtime.dmgMul) or 1.6), unit, nil, {
					reapersDance = true,
					battleSkillDamage = true,
					basicAttack = false
				})
			end
		end

		return
	end

	local animations = a1 and a1.animations and a1.animations[v1]

	if (unit.anim.frame or 1) > (animations and animations.frames or 12) then
		M.finish(unit)
	end
end

function M.track(bf, fx)
	if fx.state == "charge" then
		if isUnitAlive(fx.owner) then
			M.place(bf, fx.owner, fx)
		end
	elseif fx.state == "sweep" then
		if isUnitAlive(fx.owner) then
			M.pose(bf, fx.owner, fx)
		else
			fx.pose = nil
		end

		if (fx.t or 0) - (fx.sweepT or 0) >= (fx.linger or M.LINGER) then
			fx.finished = true
		end
	end
end

function M.endBattle(bf)
	for i, unit in ipairs(bf and bf.allies or {}) do
		if unit.skill and unit.skill.kind == "ReapersDance" and unit.skill.danceCast then
			M.finish(unit)
		end
	end

	for j, item in ipairs(bf and bf.vfx or {}) do
		if item.kind == "reapers_dance" then
			item.finished = true
		end
	end
end

return M
