-- Submodule: src.game.unit_abilities.salvation_arrow

local chain_spear = require("src.game.unit_abilities.chain_spear")
local shadow_step = require("src.game.unit_abilities.shadow_step")
local dimensional_duel = require("src.game.unit_abilities.dimensional_duel")

local M = {
	OUT = 0.08,
	STAND = 0.15,
	FORM = 0.16,
	UP = 0.2,
	FADE = 0.3,
	FALL = 0.42,
	FLASHES = {
		0,
		0.15,
		0.3,
		0.44
	},
	canAct = chain_spear.canAct
}

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and (unit.hp or 0) > 0
end

local function fn1(a1)
	return a1 < 0 and 0 or a1 > 1 and 1 or a1
end

function M.runtime(unit)
	return require("src.game.awakening").runtime(unit)
end

function M.anim(unit)
	return unit.skill and unit.skill.activeAnim or M.runtime(unit).activeAnim or "attack2"
end

function M.callAt()
	return M.OUT + M.UP
end

function M.fallAt()
	return M.callAt() + M.FORM
end

function M.landAt()
	return M.fallAt() + M.FALL
end

function M.endAt(fx)
	return M.landAt() + (fx and fx.stand or M.STAND) + (fx and fx.fade or M.FADE)
end

local s1 = {
	"isSummon",
	"isShadowMinion",
	"isGuardianGolem",
	"isDecoyDummy",
	"isClone",
	"isFireSpirit",
	"isUndyingSoul",
	"isHusk"
}

function M.eligible(unit)
	if not unit or unit.side ~= "ally" or unit._salvationRevived or not not unit._salvation then
		return false
	end

	for i, item in ipairs(s1) do
		if unit[item] then
			return false
		end
	end

	for k, v in pairs(unit.imprints or {}) do
		if v and v.id == "self_destruct" then
			return false
		end
	end

	return true
end

function M.saver(bf, opts)
	for i, unit in ipairs(bf and bf.allies or {}) do
		if unit ~= opts and isUnitAlive(unit) and unit.skill and unit.skill.kind == "SalvationArrow" and not unit._salvationUsed and (not dimensional_duel.of(unit) or not dimensional_duel.separated(bf, unit, opts)) then
			return unit
		end
	end
end

function M.intercept(bf, opts, fn)
	if not M.eligible(opts) then
		return false
	end

	local unit = M.saver(bf, opts)

	if not unit then
		return false
	end

	unit._salvationUsed, opts._salvationRevived = true, true

	local runtime = M.runtime(unit)

	opts._salvation = {
		state = "down",
		owner = unit,
		hpFrac = tonumber(runtime.hpFrac) or 0.4,
		refresh = runtime.refreshSkill == true
	}
	opts.dying, opts.hp, opts.invuln, opts.coolTicks, opts.deathT = true, 0, true, 999999

	if fn then
		fn(opts)
	end

	opts.fearT, opts.poison, opts._poisonVisualT = nil
	opts.firebreatherBurn, opts.doomDragonBurn, opts.dragonkinBurn, opts._dragonkinBoilingTouched = nil

	if opts.anim then
		opts.anim.name, opts.anim.t, opts.anim.frame, opts.anim.reverse = "death", 0, 1
	end

	unit.skill.salvation = {
		target = opts
	}

	return true
end

local function fn2(bf)
	return math.max(1, math.floor(require("src.game.projectiles").spellblade_vortex.drawSize(bf) / 32 + 0.5))
end

function M.arrowPoint(bf, unit)
	local runtime = M.runtime(unit)
	local arrowX = tonumber(runtime.arrowX) or 14
	local arrowY = tonumber(runtime.arrowY) or 0
	local v1 = shadow_step.pose(bf, unit)

	if v1.x0 and v1.dx and v1.dx ~= 0 then
		return v1.x0 + v1.dx * arrowX, v1.y0 + v1.dy * arrowY, math.abs(v1.dx), v1.dx < 0 and -1 or 1
	end

	local v2 = fn2(bf)
	local v3 = (unit.facing or 1) < 0 and -1 or 1

	return (unit.x or 0) + (arrowX - 16) * v2 * v3, (unit.y or 0) + (arrowY - 16) * v2, v2, v3
end

function M.place(bf, fx)
	local owner = fx.owner

	if owner and owner.alive and (fx.state == "charge" or (fx.t or 0) < M.OUT) then
		fx.ax, fx.ay, fx.s, fx.face = M.arrowPoint(bf, owner)
	end

	local ally = fx.ally

	if ally then
		local v1 = ally.x or 0
		local v2

		if bf.entityGroundPoint then
			v2 = select(2, bf:entityGroundPoint(ally))
		end

		local getUnitAssetForAlly = bf.getUnitAssetForAlly and bf:getUnitAssetForAlly(ally)
		local SpriteAnchor = require("src.ui.widgets").sprite_anchor
		local v3 = SpriteAnchor.idleFootX(getUnitAssetForAlly)
		local v4

		if v3 then
			local spellbladeVortexDrawSize = require("src.game.projectiles").spellblade_vortex.drawSize(bf)
			local v5, v6, v7 = SpriteAnchor.allyTransform(ally, getUnitAssetForAlly, spellbladeVortexDrawSize, bf.ui and bf.ui.battle)

			if (ally.facing or 1) < 0 then
				v3 = (getUnitAssetForAlly.frameW or 32) - v3
			end

			v1 = v5 + v3 * v7

			local idle = getUnitAssetForAlly.bounds and getUnitAssetForAlly.bounds.idle and getUnitAssetForAlly.bounds.idle[1]

			if idle then
				v4 = v6 + idle.y * v7
			end
		end

		fx.x, fx.footY = v1, v2 or (ally.y or 0) + 32
		fx.arrowX = v1
		fx.topY = v4 or fx.footY - 52
	end

	fx.skyY = bf.area and bf.area.y and bf.area.y + 2 or (fx.footY or 0) - 200
end

local function fn3(bf, owner, runtime, releaseFrame)
	local arrowQuad = runtime.arrowQuad
	local getUnitAssetForAlly = arrowQuad and bf.getUnitAssetForAlly and bf:getUnitAssetForAlly(owner)
	local v1 = getUnitAssetForAlly and getUnitAssetForAlly.animations and getUnitAssetForAlly.animations[M.anim(owner)]

	if not v1 or not v1.y then
		return nil
	end

	local frameW = getUnitAssetForAlly.frameW or 32

	return {
		(releaseFrame - 1) * frameW + arrowQuad[1],
		v1.y + arrowQuad[2],
		arrowQuad[3],
		arrowQuad[4],
		(tonumber(runtime.arrowX) or arrowQuad[1]) - arrowQuad[1]
	}
end

function M.charge(bf, unit, target)
	local runtime = M.runtime(unit)
	local releaseFrame = tonumber(runtime.releaseFrame) or 8
	local fx = {
		state = "charge",
		t = 0,
		kind = "salvation_arrow",
		dur = math.huge,
		owner = unit,
		ally = target,
		style = runtime.style,
		pixel = fn2(bf),
		sheet = runtime.sheet,
		body = runtime.bodySheet,
		releaseFrame = releaseFrame,
		bodyQuad = fn3(bf, unit, runtime, releaseFrame),
		stand = tonumber(runtime.stand),
		fade = tonumber(runtime.fade),
		skyMargin = tonumber(runtime.skyMargin)
	}

	M.place(bf, fx)

	bf.vfx = bf.vfx or {}
	bf.vfx[#bf.vfx + 1] = fx

	return fx
end

local function fn4(unit)
	unit._casting, unit._suppressAttack = false, false
	unit._forceAnim, unit._forceAnimT = nil, 0
end

function M.stop(unit)
	local salvation = unit.skill and unit.skill.salvation

	if salvation then
		salvation.started = nil

		if salvation.fx then
			salvation.fx.finished = true
			salvation.fx = nil
		end
	end

	if unit.skill then
		unit.skill.state, unit.skill.active = nil, false
	end

	fn4(unit)
end

function M.finish(unit)
	local skill = unit.skill
	local salvation = skill and skill.salvation

	if salvation and salvation.fx and salvation.fx.state == "charge" then
		salvation.fx.finished = true
	end

	if skill then
		skill.salvation, skill.state, skill.active = nil, nil, false
	end

	fn4(unit)
end

function M.updateCast(bf, unit, a1)
	local skill = unit.skill
	local salvation = skill and skill.salvation

	if not salvation then
		return
	end

	local v1 = M.anim(unit)

	if salvation.released then
		if not unit.anim or unit.anim.name ~= v1 or not M.canAct(unit) then
			M.finish(unit)
		else
			unit._casting, unit._suppressAttack = true, true
			unit._forceAnim, unit._forceAnimT = v1, math.max(0.2, a1 + 0.1)
		end

		return
	end

	local target = salvation.target
	local salvation2 = target and target._salvation

	if not target or not target.alive or not salvation2 or salvation2.owner ~= unit then
		M.finish(unit)

		return
	end

	if not M.canAct(unit) or not unit.anim then
		if salvation.started then
			M.stop(unit)
		end

		return
	end

	if salvation.started and unit.anim.name ~= v1 then
		M.stop(unit)
	end

	if not salvation.started then
		salvation.started = true
		skill.state, skill.active = "active", true
		unit._pendingWarriorHit, unit.shotPending, unit.pendingTarget = nil, false
		unit.anim.name, unit.anim.frame, unit.anim.t, unit.anim.reverse = v1, 1, 0
		unit.anim._desynced = true
		salvation.fx = M.charge(bf, unit, target)
	end

	unit._casting, unit._suppressAttack = true, true
	unit._forceAnim, unit._forceAnimT = v1, math.max(0.2, a1 + 0.1)
end

function M.frameDuration(unit, a1, a2)
	local skill = unit.skill
	local salvation = skill and skill.salvation

	if not salvation or not salvation.started and not salvation.released or not unit.anim or unit.anim.name ~= M.anim(unit) then
		return a1, a2
	end

	return tonumber(skill.animationSpeed) or tonumber(M.runtime(unit).animationSpeed) or 0.08, 1
end

function M.release(bf, unit, salvation)
	local fx = salvation.fx

	if not fx or not not fx.finished then
		fx = M.charge(bf, unit, salvation.target)
		salvation.fx = fx
	end

	fx.state, fx.t = "release", 0

	M.place(bf, fx)

	local target = salvation.target

	if target and target._salvation then
		target._salvation.fx = fx
	end

	if target then
		target._salvationFx = fx
	end
end

function M.onAnimation(bf, unit, a1)
	local skill = unit.skill
	local salvation = skill and skill.salvation

	if not salvation or not salvation.started and not salvation.released then
		return
	end

	local v1 = M.anim(unit)

	if not unit.anim or unit.anim.name ~= v1 then
		return
	end

	local releaseFrame = tonumber(skill.releaseFrame) or tonumber(M.runtime(unit).releaseFrame) or 8

	if not salvation.released and releaseFrame <= (unit.anim.frame or 1) then
		unit.anim.frame, unit.anim.t = releaseFrame, 0
		salvation.released = true

		M.release(bf, unit, salvation)

		return
	end

	local animations = a1 and a1.animations and a1.animations[v1]

	if salvation.released and (unit.anim.frame or 1) > (animations and animations.frames or 11) then
		M.finish(unit)
	end
end

function M.revive(bf, unit)
	local salvation = unit and unit._salvation

	if not salvation then
		return false
	end

	unit._salvation = nil

	if not unit.alive then
		return false
	end

	unit.dying, unit.deathT = false
	unit.hp = math.max(1, math.floor((unit.maxhp or 1) * (salvation.hpFrac or 0.4) + 0.5))
	unit.coolTicks, unit.shotPending, unit._forceAnim, unit._forceAnimT = 0, false
	unit.target, unit.pendingTarget = nil

	if unit.anim then
		unit.anim.name, unit.anim.t, unit.anim.frame, unit.anim.reverse = "idle", 0, 1
	end

	unit._invulnT, unit.invuln = 0.5, true
	unit.hpbarShowT = math.max(unit.hpbarShowT or 0, 1.2)

	if salvation.refresh and M.refreshSkill(unit) and salvation.fx then
		salvation.fx.refreshed = true
	end

	require("src.game.awakening").shield(bf, unit, "A24", (unit.maxhp or 0) * require("src.game.awakening").param(salvation.owner, "A24", "revived_target_maxhp_shield_pct") / 100, nil, salvation.owner)

	return true
end

function M.refreshSkill(unit)
	local skill = unit and unit.skill
	local primarySkillDef = unit and unit.primarySkillDef
	local cd = tonumber(skill and skill.cd) or 0

	if not skill or not (cd > 0) or skill.kind == "VictorySignal" or not primarySkillDef or primarySkillDef.activationType ~= "active" then
		return false
	end

	local cdT = tonumber(skill.cdT) or 0

	skill._initDelayApplied = true

	if skill.state then
		skill.state, skill.active, skill.activeT = nil, false, 0
	end

	skill.cdT, skill.ready = cd, true

	if cdT < cd then
		require("src.game.awakening").externalCooldown(unit, cd - cdT)
	end

	return true
end

function M.barFill(self)
	return self and self._salvationUsed and 0 or 1
end

function M.giveUp(unit)
	unit._salvation, unit._salvationFx = nil
	unit.invuln, unit.deathT = nil, 0

	if unit.anim and unit.anim.name == "death" then
		unit.anim.reverse = nil
	end
end

function M.updateAlly(a1, unit)
	local salvation = unit._salvation

	if not salvation or salvation.fx then
		return
	end

	local owner = salvation.owner
	local salvation2 = owner and owner.skill and owner.skill.salvation

	if not isUnitAlive(owner) or not salvation2 or salvation2.target ~= unit then
		M.giveUp(unit)
	end
end

M.FLASH = {
	heaven = {
		1,
		0.95,
		0.62
	},
	prism = {
		0.9,
		0.96,
		1
	},
	heart = {
		1,
		0.72,
		0.86
	},
	wings = {
		1,
		1,
		0.9
	},
	seraph_gate = {
		1,
		0.96,
		0.6
	},
	seraph_wings = {
		1,
		1,
		0.88
	},
	seraph_aurora = {
		0.92,
		0.96,
		1
	},
	seraph_seal = {
		1,
		0.92,
		0.55
	}
}

function M.track(bf, fx)
	if fx.finished then
		return
	end

	if fx.state == "charge" then
		local owner = fx.owner
		local salvation = owner and owner.skill and owner.skill.salvation

		if not salvation or salvation.fx ~= fx then
			fx.finished = true

			return
		end

		M.place(bf, fx)

		return
	end

	local elapsed = fx.t or 0

	M.place(bf, fx)

	local ally = fx.ally
	local salvation2 = ally and ally._salvation

	if salvation2 and salvation2.fx == fx then
		if elapsed >= M.callAt() and salvation2.state == "down" then
			salvation2.state, salvation2.from, salvation2.flashed = "rising", ally.anim and ally.anim.frame or 4, {}
		end

		if salvation2.state == "rising" and ally.anim then
			local v1 = fn1((elapsed - M.callAt()) / (M.landAt() - M.callAt()))

			ally.anim.name, ally.anim.reverse = "death", true
			ally.anim.frame = math.max(1, salvation2.from - math.floor(v1 * salvation2.from + 1e-09))

			for i, item in ipairs(M.FLASHES) do
				if not salvation2.flashed[i] and elapsed - M.callAt() >= item - 1e-09 then
					salvation2.flashed[i] = true
					ally.hitFlash = {
						t = 0,
						dur = 0.12,
						color = M.FLASH[fx.style] or M.FLASH.heaven
					}
				end
			end
		end

		if elapsed >= M.landAt() - 1e-09 then
			M.revive(bf, ally)
		end
	end

	if elapsed >= M.endAt(fx) then
		fx.finished = true

		if ally and ally._salvationFx == fx then
			ally._salvationFx = nil
		end
	end
end

function M.endBattle(bf)
	for i, unit in ipairs(bf and bf.allies or {}) do
		if unit.skill and unit.skill.kind == "SalvationArrow" and unit.skill.salvation then
			M.finish(unit)
		end

		local salvation = unit._salvation

		if salvation then
			if not salvation.fx then
				M.giveUp(unit)
			else
				M.revive(bf, unit)
			end
		end

		unit._salvationFx = nil
	end

	for j, item in ipairs(bf and bf.vfx or {}) do
		if item.kind == "salvation_arrow" then
			item.finished = true
		end
	end
end

return M
