-- Submodule: src.game.unit_abilities.suppressive_round

local M = {}
local s1 = {
	0.26,
	0.3,
	0.38,
	0.12,
	0.14,
	0.14,
	0.16
}

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and not unit._venomMawSwallowed
end

function M.shatterFrameDuration(unit, a1)
	local skill = unit and unit.skill

	if skill and skill.kind == "ShatterCannon" and skill.state == "active" and unit.anim and unit.anim.name == "attack2" then
		return s1[unit.anim.frame or 1] or a1
	end

	return a1
end

function M.shatterPresentation(unit)
	local skill = unit and unit.skill
	local suppressiveCast = skill and skill.suppressiveCast

	if not isUnitAlive(unit) or not skill or skill.kind ~= "ShatterCannon" or skill.state ~= "active" or not suppressiveCast or not unit.anim or unit.anim.name ~= "attack2" then
		return
	end

	local frame = unit.anim.frame or 1

	if frame < 1 or frame > 7 then
		return
	end

	local v1 = math.max(0, math.min(unit.anim.t or 0, s1[frame]))

	if frame <= 3 and not suppressiveCast.fired then
		for i = 1, frame - 1 do
			v1 = v1 + s1[i]
		end

		return "charge", v1, math.min(1, v1 / 0.94)
	elseif frame >= 4 and suppressiveCast.launched then
		for j = 4, frame - 1 do
			v1 = v1 + s1[j]
		end

		return "recoil", v1
	end
end

local function fn1(bf, unit, fn)
	local v1
	local v2 = -math.huge
	local huge = math.huge

	for i, unit2 in ipairs(bf.enemies or {}) do
		if isUnitAlive(unit2) and fn(unit2, unit, bf) then
			local distance = tonumber(unit2.distance) or 0
			local v3 = ((unit2.x or 0) - (unit.x or 0))^2 + ((unit2.y or 0) - (unit.y or 0))^2

			if v2 < distance or distance == v2 and v3 < huge then
				v1, v2, huge = unit2, distance, v3
			end
		end
	end

	return v1
end

local function fn2(unit)
	local skill = unit.skill

	skill.state, skill.active, skill.suppressiveCast, skill.cdT = nil, false, nil, require("src.game.combat").chain_casting.reset(skill)
	unit._casting, unit._suppressAttack = false, false
	unit._forceAnim, unit._forceAnimT = nil, 0
end

function M.updateCast(bf, unit, dt, fn)
	local skill = unit.skill
	local activeAnim = skill.activeAnim or skill.kind == "ShatterCannon" and "attack2" or "attack"

	if skill.state == "active" then
		if not isUnitAlive(unit) or not unit.anim or unit.anim.name ~= activeAnim or not skill.suppressiveCast then
			fn2(unit)

			return
		end

		unit._casting, unit._suppressAttack = true, true
		unit._forceAnim, unit._forceAnimT = activeAnim, math.max(0.2, dt + 0.1)

		return
	end

	skill.cdT = (skill.cdT or 0) + dt

	if skill.cdT < (skill.cd or 5) then
		return
	end

	skill.ready = true

	local target = fn1(bf, unit, fn)

	if not isUnitAlive(unit) or not target or not unit.anim then
		return
	end

	require("src.game.combat").chain_casting.begin(unit)

	skill.state, skill.active, skill.ready, skill.cdT = "active", true, false, require("src.game.combat").chain_casting.reset(skill)
	skill.suppressiveCast = {
		fired = false,
		target = target
	}

	if skill.kind == "ShatterCannon" then
		unit._shatterChargeCastCount = (unit._shatterChargeCastCount or 0) + 1
	end

	unit.shotPending, unit.pendingTarget, unit._volleyFollowup = false
	unit._casting, unit._suppressAttack = true, true
	unit._forceAnim, unit._forceAnimT = activeAnim, math.max(0.2, dt + 0.1)
	unit.anim.name, unit.anim.frame, unit.anim.t, unit.anim.reverse = activeAnim, 1, 0
	unit.anim._desynced = true
	unit.facing = skill.kind == "CallOfThePlains" and 1 or (target.x or 0) >= (unit.x or 0) and 1 or -1
	unit._attackFacing = unit.facing
end

function M.onAnimation(bf, unit, a1, a2, a3, fn)
	local skill = unit.skill
	local suppressiveCast = skill and skill.suppressiveCast
	local kind = skill and (skill.activeAnim or skill.kind == "ShatterCannon" and "attack2" or "attack")

	if not isUnitAlive(unit) or not suppressiveCast or skill.state ~= "active" or not unit.anim or unit.anim.name ~= kind then
		return
	end

	local releaseFrame = skill.releaseFrame or skill.kind == "ShatterCannon" and 4 or 1

	if not suppressiveCast.fired and releaseFrame <= (unit.anim.frame or 1) then
		unit.anim.frame, unit.anim.t = releaseFrame, 0
		suppressiveCast.fired = true

		local target = suppressiveCast.target

		if not isUnitAlive(target) or not fn(target, unit, bf) then
			target = fn1(bf, unit, fn)
		end

		if target then
			require("src.game.projectiles").gunslinger_bullet.launchSuppressive(bf, unit, a1, a2, target, a3)

			local ProceduralAudio = require("src.audio.procedural_audio")

			if skill.kind ~= "ShatterCannon" then
				ProceduralAudio.playArcherAttack(bf.assets, bf.ui)
			else
				ProceduralAudio.playCannonAttack(bf.assets, bf.ui)
			end

			suppressiveCast.launched = true
		end
	end

	if (unit.anim.frame or 1) > (a1 and a1.animations and a1.animations[kind] and a1.animations[kind].frames or 10) then
		fn2(unit)
	end
end

local function fn3(unit, a1)
	local v1 = a1

	if unit._suppressiveRound then
		v1 = math.min(v1, unit._suppressiveRound.baseDistance * 0.65)
	end

	if unit._shatterCannon then
		v1 = math.min(v1, 60)
	end

	unit.distance = v1
end

function M.impact(opts, unit, fn, a1)
	if opts._suppressiveApplied then
		return
	end

	opts._suppressiveApplied = true

	if a1 and not opts.shatterCannon then
		require("src.ui.effects").suppressive_round.impact(a1, opts, unit)
	end

	require("src.game.awakening").pathExtra(a1, opts.owner, unit, opts, "A17", "extra_target_atk_pct", true)
	fn(unit, opts.dmg or 0, opts.owner, nil, {
		battleSkillDamage = true,
		projectile = opts,
		awakeningCast = opts.awakeningCast,
		chainCast = opts.chainCast or false
	})

	if isUnitAlive(unit) then
		local shatterCannon = opts.shatterCannon and "_shatterCannon" or "_suppressiveRound"
		local v1 = unit[shatterCannon]

		if not v1 then
			local suppressiveRound = unit._suppressiveRound or unit._shatterCannon

			v1 = {
				baseDistance = suppressiveRound and suppressiveRound.baseDistance or unit.distance or 0
			}
			unit[shatterCannon] = v1
		end

		fn3(unit, v1.baseDistance)

		if (v1.t or 0) > 0 then
			v1.lookAge = (v1.lookAge or 0) + math.max(0, (v1.dur or v1.t) - v1.t)
		end

		v1.source = opts.owner
		v1.t = opts.debuffDuration or opts.shatterCannon and 4 or 3
		v1.dur = v1.t
		v1.hitT = 0.34
	end
end

function M.updateDebuff(unit, a1)
	local v1

	for i = 1, 2 do
		local v2 = i == 1 and "_suppressiveRound" or "_shatterCannon"
		local v3 = unit[v2]

		if v3 then
			v1 = v3.baseDistance
			v3.t = math.max(0, v3.t - math.max(0, a1))
			v3.hitT = math.max(0, (v3.hitT or 0) - math.max(0, a1))

			if v3.t <= 0 then
				unit[v2] = nil
			end
		end
	end

	if v1 ~= nil then
		fn3(unit, v1)
	end
end

return M
