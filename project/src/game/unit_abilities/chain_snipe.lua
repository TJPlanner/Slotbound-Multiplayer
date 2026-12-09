-- Submodule: src.game.unit_abilities.chain_snipe

local spellblade_vortex = require("src.game.unit_abilities.spellblade_vortex")
local chain_spear = require("src.game.unit_abilities.chain_spear")

local M = {}
local s1 = spellblade_vortex

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and (unit.hp or 1) > 0 and not unit._venomMawSwallowed
end

M.canCast = chain_spear.canAct
M.targetable = s1.targetable

function M.runtime(unit)
	return require("src.game.awakening").runtime(unit)
end

function M.maxShots(unit)
	local runtime = M.runtime(unit)

	return tonumber(runtime.maxTargets) or runtime.shotMuls and #runtime.shotMuls or 2
end

local function distSq(unit, enemy, distFn)
	return distFn and distFn(unit, enemy) or ((enemy.x or 0) - (unit.x or 0))^2 + ((enemy.y or 0) - (unit.y or 0))^2
end

function M.engaged(bf, unit, a1, distFn)
	local distance = tonumber(unit.distance) or 200

	for i, enemy in ipairs(bf.enemies or {}) do
		if s1.targetable(bf, unit, enemy, a1) and require("src.game.awakening").skillMetric(unit, enemy, distSq(unit, enemy, distFn)) <= distance * distance then
			return true
		end
	end

	return false
end

function M.weakest(bf, unit, a1, distFn, a2)
	local v1
	local v2
	local v3

	for i, enemy in ipairs(bf.enemies or {}) do
		if s1.targetable(bf, unit, enemy, a1) and (not a2 or not a2[enemy]) then
			local hp = tonumber(enemy.hp) or 0
			local v4 = distSq(unit, enemy, distFn)

			if not v1 or hp < v2 or hp == v2 and v4 < v3 then
				v1, v2, v3 = enemy, hp, v4
			end
		end
	end

	return v1
end

local function fn1(unit, target)
	if not target then
		return
	end

	unit.facing = (target.x or 0) >= (unit.x or 0) and 1 or -1
	unit._attackFacing = unit.facing
end

local function fn2(unit, skill, dt)
	unit._casting, unit._suppressAttack = true, true
	unit._forceAnim, unit._forceAnimT = skill.activeAnim or "attack2", math.max(0.2, (dt or 0) + 0.1)
end

function M.finish(unit)
	local skill = unit.skill
	local snipeCast = skill and skill.snipeCast

	if snipeCast and snipeCast.fx then
		snipeCast.fx.finished = true
	end

	skill.state, skill.active, skill.snipeCast, skill.targetRef, skill.cdT = nil, false, nil, nil, require("src.game.combat").chain_casting.reset(skill)
	unit._casting, unit._suppressAttack = false, false
	unit._forceAnim, unit._forceAnimT = nil, 0
end

function M.mark(bf, unit, snipeCast)
	local fx = snipeCast.fx

	if not fx then
		return
	end

	fx.mx, fx.my = require("src.game.projectiles").chain_snipe.muzzle(bf, unit)

	local target = snipeCast.target

	if target and isUnitAlive(target) then
		local SpellbladeVortex = require("src.game.projectiles").spellblade_vortex

		fx.tx, fx.ty = SpellbladeVortex.targetPoint(bf, target)

		local v1 = SpellbladeVortex.targetCover(bf, target, fx.cover)

		fx.cover = v1
		fx.th = v1 and v1.half or 12
	end

	fx.shot, fx.phase, fx.fired, fx.aimAt, fx.from = snipeCast.shot, snipeCast.phase, snipeCast.fired, snipeCast.aimAt, snipeCast.from
	fx.bullet = snipeCast.bullet
end

local function fn3(bf, unit, snipeCast, target)
	snipeCast.target, snipeCast.fired, snipeCast.bullet, snipeCast.phase = target, false, nil, "aim"
	snipeCast.aimAt = snipeCast.fx and snipeCast.fx.t or 0
	unit.skill.targetRef = target
	unit.anim.frame, unit.anim.t, unit.anim.reverse = 1, 0

	fn1(unit, target)

	local runtime = M.runtime(unit).chargeSound

	if runtime and bf then
		local v1, v2 = require("src.audio.procedural_audio").playSkillSound(bf.assets, bf.ui, runtime)

		snipeCast.chargeVoice = v2
	end
end

function M.updateCast(bf, unit, dt, a1, distFn)
	local skill = unit.skill

	if not M.canCast(unit) then
		if skill.state == "active" then
			M.finish(unit)
		end

		return
	end

	local activeAnim = skill.activeAnim or "attack2"

	if skill.state == "active" then
		local snipeCast = skill.snipeCast

		if not snipeCast or not unit.anim or unit.anim.name ~= activeAnim then
			M.finish(unit)

			return
		end

		fn2(unit, skill, dt)
		M.mark(bf, unit, snipeCast)

		if snipeCast.phase ~= "wait" then
			return
		end

		local bullet = snipeCast.bullet

		if bullet and not bullet.finished and bullet.state == "flight" then
			return
		end

		if bullet and bullet.killed and snipeCast.shot < M.maxShots(unit) then
			local target = M.weakest(bf, unit, a1, distFn, snipeCast.hit)

			if target then
				snipeCast.shot, snipeCast.from = snipeCast.shot + 1, {
					x = bullet.hitX or bullet.x,
					y = bullet.hitY or bullet.y
				}

				fn3(bf, unit, snipeCast, target)

				return
			end
		end

		M.finish(unit)

		return
	end

	skill.cdT = math.min(skill.cd or 7, (skill.cdT or 0) + dt)

	if skill.cdT < (skill.cd or 7) then
		return
	end

	skill.ready = true

	if not unit.anim or not M.engaged(bf, unit, a1, distFn) then
		return
	end

	local target2 = M.weakest(bf, unit, a1, distFn)

	if not target2 then
		return
	end

	require("src.game.combat").chain_casting.begin(unit)

	skill.state, skill.active, skill.ready, skill.cdT = "active", true, false, require("src.game.combat").chain_casting.reset(skill)

	local snipeCast2 = {
		shot = 1,
		hit = {}
	}

	skill.snipeCast = snipeCast2
	snipeCast2.fx = {
		t = 0,
		kind = "chain_snipe_cast",
		dur = math.huge,
		owner = unit,
		cast = snipeCast2,
		style = M.runtime(unit).style,
		pixel = math.max(1, math.floor(require("src.game.projectiles").spellblade_vortex.drawSize(bf) / 32 + 0.5))
	}
	bf.vfx = bf.vfx or {}
	bf.vfx[#bf.vfx + 1] = snipeCast2.fx
	unit._pendingWarriorHit, unit.shotPending, unit.pendingTarget = nil, false

	fn2(unit, skill, dt)

	unit.anim.name = activeAnim
	unit.anim._desynced = true

	fn3(bf, unit, snipeCast2, target2)
	M.mark(bf, unit, snipeCast2)
end

function M.onAnimation(bf, unit, a1, a2, a3, distFn)
	local skill = unit.skill
	local snipeCast = skill and skill.snipeCast

	if not snipeCast then
		return
	end

	local activeAnim = skill.activeAnim or "attack2"

	if not M.canCast(unit) or not unit.anim or unit.anim.name ~= activeAnim then
		M.finish(unit)

		return
	end

	local releaseFrame = skill.releaseFrame or 5

	if not snipeCast.fired and releaseFrame <= (unit.anim.frame or 1) then
		unit.anim.frame, unit.anim.t = releaseFrame, 0
		snipeCast.fired = true

		local target = snipeCast.target

		if not M.targetable(bf, unit, target, a3) or snipeCast.hit[target] then
			target = M.weakest(bf, unit, a3, distFn, snipeCast.hit)
		end

		fn1(unit, target)

		snipeCast.target = target

		if target then
			snipeCast.hit[target] = true
		end

		snipeCast.bullet = require("src.game.projectiles").chain_snipe.launch(bf, unit, target, a2, a1, snipeCast.shot)

		local ProceduralAudio = require("src.audio.procedural_audio")

		ProceduralAudio.stopSkillSound(snipeCast.chargeVoice)

		snipeCast.chargeVoice = nil

		ProceduralAudio.playSkillSound(bf.assets, bf.ui, M.runtime(unit).shotSound)

		local fx = snipeCast.fx

		if snipeCast.bullet and fx and fx.ty and fx.th then
			snipeCast.bullet.aimTop = fx.ty - math.max(10, fx.th)
		end
	end

	local animations = a1 and a1.animations and a1.animations[activeAnim]
	local frames = animations and animations.frames or 8

	if snipeCast.fired and frames < unit.anim.frame then
		unit.anim.frame, unit.anim.t = frames, 0
		snipeCast.phase = "wait"
	end
end

function M.strike(a1, opts, a2, fn)
	local target = opts.target

	if not s1.targetable(a1, opts.owner, target, a2) then
		return false
	end

	fn(target, (opts.atk or 0) * (opts.dmgMul or 2.4), opts.owner, nil, {
		battleSkillDamage = true,
		basicAttack = false,
		chainSnipe = true,
		chainCast = opts.chainCast or false,
		awakeningCast = opts.awakeningCast
	})

	opts.killed = not isUnitAlive(target)

	if opts.killed then
		require("src.game.awakening").snipeKill(opts.owner)
	end

	return true
end

return M
