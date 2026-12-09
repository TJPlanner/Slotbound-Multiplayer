-- Submodule: src.game.unit_abilities.heavens_judgment

local chain_spear = require("src.game.unit_abilities.chain_spear")

local M = {
	LINGER = 2,
	canAct = chain_spear.canAct
}

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and (unit.hp or 0) > 0
end

function M.runtime(unit)
	return require("src.game.awakening").runtime(unit)
end

function M.anim(unit)
	return unit.skill and unit.skill.activeAnim or M.runtime(unit).activeAnim or "attack2"
end

function M.matches(unit)
	return unit ~= nil and unit.skill ~= nil and unit.skill.kind == "HeavensJudgment"
end

function M.state(unit)
	local v1 = rawget(unit, "_heavensJudgment")

	if not v1 then
		v1 = {
			stage = 0
		}
		unit._heavensJudgment = v1
	end

	return v1
end

function M.stageFor(unit, target)
	local state = M.state(unit)
	local v1 = #(M.runtime(unit).dmgMul or {
		4,
		5.5,
		7
	})

	if state.last == target and isUnitAlive(target) then
		return math.min(v1, (state.stage or 0) + 1)
	end

	return 1
end

function M.pick(bf, unit, fn, distFn)
	distFn = distFn or bf._awakeningMetric

	local range = tonumber(M.runtime(unit).range) or 150

	local function distSq(a1)
		return distFn and distFn(unit, a1) or ((a1.x or 0) - (unit.x or 0))^2 + ((a1.y or 0) - (unit.y or 0))^2
	end

	local function fn2(unit3)
		return isUnitAlive(unit3) and (not fn or fn(unit3, unit, bf)) and (not _G.__slotStage6RiftTargetAllowed or _G.__slotStage6RiftTargetAllowed(bf, unit, unit3))
	end

	local state = M.state(unit).last

	if state and fn2(state) and distSq(state) <= range * range then
		return state
	end

	local v1
	local v2

	for i, unit2 in ipairs(bf.enemies or {}) do
		if fn2(unit2) then
			local v3 = distSq(unit2)

			if v3 <= range * range and (not v1 or v3 < v2) then
				v1, v2 = unit2, v3
			end
		end
	end

	return v1
end

function M.finish(unit)
	local skill = unit.skill

	if skill then
		skill.state, skill.active, skill.judgeCast, skill.cdT = nil, false, nil, require("src.game.combat").chain_casting.reset(skill)
	end

	unit._casting, unit._suppressAttack = false, false
	unit._forceAnim, unit._forceAnimT = nil, 0
end

local function fn1(bf, owner, target)
	local runtime = M.runtime(owner)
	local fx = {
		t = 0,
		_spellEchoSeen = false,
		kind = "heavens_judgment",
		dur = math.huge,
		owner = owner,
		target = target,
		style = runtime.style,
		stage = M.stageFor(owner, target),
		seed = math.floor((owner.x or 0) * 3 + (owner.y or 0) * 7) % 89
	}

	bf.vfx = bf.vfx or {}
	bf.vfx[#bf.vfx + 1] = fx

	M.place(bf, fx)

	return fx
end

function M.updateCast(bf, unit, dt, fn, distFn)
	local skill = unit.skill

	if not M.canAct(unit) then
		if skill.judgeCast then
			M.finish(unit)
		end

		return
	end

	local v1 = M.anim(unit)

	if skill.judgeCast then
		if not unit.anim or unit.anim.name ~= v1 then
			M.finish(unit)

			return
		end

		unit._casting, unit._suppressAttack = true, true
		unit._forceAnim, unit._forceAnimT = v1, math.max(0.2, dt + 0.1)

		return
	end

	skill.cdT = math.min(skill.cd or 8, (skill.cdT or 0) + dt)

	if skill.cdT < (skill.cd or 8) then
		return
	end

	skill.ready = true

	local target = unit.anim and M.pick(bf, unit, fn, distFn)

	if not target then
		return
	end

	require("src.game.combat").chain_casting.begin(unit)

	skill.state, skill.active, skill.ready, skill.cdT = "active", true, false, require("src.game.combat").chain_casting.reset(skill)
	skill.judgeCast = {
		struck = false,
		target = target
	}
	unit._pendingDuelistHit, unit.shotPending, unit.pendingTarget = nil, false
	unit._casting, unit._suppressAttack = true, true
	unit._forceAnim, unit._forceAnimT = v1, math.max(0.2, dt + 0.1)
	unit.anim.name, unit.anim.frame, unit.anim.t, unit.anim.reverse = v1, 1, 0
	unit.anim._desynced = true

	local v2 = (target.x or 0) >= (unit.x or 0) and 1 or -1

	unit.facing, unit._attackFacing = v2, v2
	skill.judgeCast.fx = fn1(bf, unit, target)
end

function M.frameDuration(unit, a1, a2)
	local skill = unit.skill

	if skill and skill.judgeCast and unit.anim and unit.anim.name == M.anim(unit) then
		return tonumber(skill.animationSpeed) or tonumber(M.runtime(unit).animationSpeed) or 0.09, 1
	end

	return a1, a2
end

function M.onAnimation(bf, unit, a1, a2, fn, distFn, fn2)
	local skill = unit.skill
	local judgeCast = skill and skill.judgeCast

	if not judgeCast then
		return
	end

	local v1 = M.anim(unit)

	if not M.canAct(unit) or not unit.anim or unit.anim.name ~= v1 then
		M.finish(unit)

		return
	end

	local runtime = M.runtime(unit)
	local releaseFrame = tonumber(runtime.releaseFrame) or 6

	if not judgeCast.struck and releaseFrame <= (unit.anim.frame or 1) then
		unit.anim.frame, unit.anim.t = releaseFrame, 0
		judgeCast.struck = true

		local target = judgeCast.target
		local fx = judgeCast.fx

		if not isUnitAlive(target) or fn and not fn(target, unit, bf) then
			target = M.pick(bf, unit, fn, distFn)

			if fx then
				fx.target = target

				if target then
					fx.stage = M.stageFor(unit, target)
				end
			end
		end

		if not target then
			if fx then
				fx.releaseT = fx.t or 0
				fx.missed = true
			end

			return
		end

		local state = M.state(unit)
		local v2 = M.stageFor(unit, target)

		state.last, state.stage = target, v2

		local v3 = (runtime.dmgMul or {
			4,
			5.5,
			7
		})[v2] or 4

		if fx then
			fx.stage, fx.releaseT, fx.target = v2, fx.t or 0, target

			M.place(bf, fx)
		end

		if fn2 then
			fn2(target, (a2 or 0) * v3, unit, nil, {
				battleSkillDamage = true,
				basicAttack = false,
				heavensJudgment = v2
			})
		end

		require("src.game.awakening").judgmentExtra(bf, unit, target, a2)

		return
	end

	local animations = a1 and a1.animations and a1.animations[v1]

	if (unit.anim.frame or 1) > (animations and animations.frames or 9) then
		M.finish(unit)
	end
end

function M.place(bf, fx)
	local owner = fx.owner

	if isUnitAlive(owner) then
		local dimensionalDuelPose = require("src.game.unit_abilities").dimensional_duel.pose(bf, owner, false)

		fx.a = {
			x = dimensionalDuelPose.footX,
			y = dimensionalDuelPose.footY,
			pose = dimensionalDuelPose.quad and dimensionalDuelPose or nil,
			frame = owner.anim and owner.anim.name == M.anim(owner) and owner.anim.frame or nil
		}

		local spriteAnchorIdleMark = require("src.ui.widgets").sprite_anchor.idleMark
		local v1, v2 = spriteAnchorIdleMark(bf, owner, 1)
		local v3, v4 = spriteAnchorIdleMark(bf, owner, 0)

		if v1 then
			fx.a.mx, fx.a.feet, fx.a.top = require("src.game.unit_abilities").rupturing_descent.bodyX(bf, owner) or v1, v2, v4
		end
	elseif fx.a then
		fx.a.gone = true
	end

	local target = fx.target

	if target and (target.alive or not fx.b) then
		local v5 = target.x or 0
		local v6 = (target.y or 0) + 16

		if bf.entityGroundPoint then
			v5, v6 = bf:entityGroundPoint(target)
		end

		local v7 = 20
		local SpellbladeVortex = require("src.game.projectiles").spellblade_vortex
		local v8 = SpellbladeVortex.targetCover and SpellbladeVortex.targetCover(bf, target)

		if v8 and v8.half then
			v7 = v8.half
		end

		local v9 = v5
		local v10 = v6 - v7

		if SpellbladeVortex.targetPoint then
			v9, v10 = SpellbladeVortex.targetPoint(bf, target)
		end

		fx.b = {
			x = v5,
			y = v6,
			cx = v9,
			cy = v10,
			half = v7
		}

		local spriteAnchorIdleMark2 = require("src.ui.widgets").sprite_anchor.idleMark
		local v11, v12 = spriteAnchorIdleMark2(bf, target, 1)
		local v13, v14 = spriteAnchorIdleMark2(bf, target, 0.5)

		if v11 then
			fx.b.x, fx.b.cx, fx.b.y, fx.b.cy = v11, v11, v12, v14
		end
	end
end

function M.track(bf, fx)
	local elapsed = fx.t or 0
	local skill = fx.owner and fx.owner.skill

	if not fx.releaseT and (not skill or not skill.judgeCast or skill.judgeCast.fx ~= fx) then
		fx.releaseT, fx.missed = elapsed, true
	end

	if not fx.releaseT or elapsed - fx.releaseT < 0.5 then
		M.place(bf, fx)
	end

	if fx.releaseT and elapsed - fx.releaseT > M.LINGER then
		fx.finished = true
	end
end

function M.endBattle(bf)
	for i, unit in ipairs(bf and bf.allies or {}) do
		if M.matches(unit) and unit.skill.judgeCast then
			M.finish(unit)
		end

		unit._heavensJudgment = nil
	end

	for j, item in ipairs(bf and bf.vfx or {}) do
		if item.kind == "heavens_judgment" then
			item.finished = true
		end
	end
end

return M
