-- Submodule: src.game.unit_abilities.timed_keg

local debuffs = require("src.game.unit_abilities.debuffs")

local M = {
	callBlocked = function(unit)
		return (unit.stunT or 0) > 0 or (unit.fearT or 0) > 0 or unit._caveBasiliskPetrified or unit._oathHelmStone or unit._venomMawSwallowed or unit._wastelandPiperCharm or unit._succubusCharm or unit._cosmicPressure or unit._marshDriveAir or unit._spaceWizardExchangeMotion or unit._lizardWarlordSkillBlocked
	end,
	hasDebuff = function(a1)
		return debuffs.has(a1)
	end
}

local function fn1(unit, a1, distFn)
	if unit.skill.kind ~= "ConcussionBomb" and unit.skill.kind ~= "CleansingWave" and unit.skill.kind ~= "TripleTide" and unit.skill.kind ~= "CallOfThePlains" then
		return true
	end

	local v1 = (tonumber(unit.distance) or 50) + 1

	return (distFn and distFn(unit, a1) or ((a1.x or 0) - (unit.x or 0))^2 + ((a1.y or 0) - (unit.y or 0))^2) <= v1 * v1
end

local function fn2(bf, unit, fn, distFn)
	local v1
	local v2 = -1
	local huge = math.huge

	for i, enemy in ipairs(bf.enemies or {}) do
		if enemy.alive and not enemy.dying and fn(enemy, unit, bf) and fn1(unit, enemy, distFn) then
			local kind = (unit.skill.kind == "ConcussionBomb" or unit.skill.kind == "CleansingWave" or unit.skill.kind == "TripleTide" or unit.skill.kind == "CallOfThePlains") and 0 or tonumber(enemy.hp) or 0
			local v3 = ((enemy.x or 0) - (unit.x or 0))^2 + ((enemy.y or 0) - (unit.y or 0))^2

			if v2 < kind or kind == v2 and v3 < huge then
				v1, v2, huge = enemy, kind, v3
			end
		end
	end

	return v1
end

local function fn3(unit)
	local skill = unit.skill

	skill.state, skill.active, skill.kegCast, skill.cdT = nil, false, nil, require("src.game.combat").chain_casting.reset(skill)
	unit._casting, unit._suppressAttack = false, false
	unit._forceAnim, unit._forceAnimT = nil, 0
end

function M.updateCast(bf, unit, dt, fn, distFn, a1)
	local skill = unit.skill
	local activeAnim = skill.activeAnim or skill.kind == "CleansingWave" and "attack3" or "attack2"

	if skill.kind == "CallOfThePlains" and M.callBlocked(unit) then
		if skill.state == "active" then
			fn3(unit)
		end

		return
	end

	if (skill.kind == "CleansingWave" or skill.kind == "TripleTide" or skill.kind == "CallOfThePlains") and ((unit.stunT or 0) > 0 or (unit.fearT or 0) > 0 or unit._caveBasiliskPetrified or unit._oathHelmStone or unit._venomMawSwallowed or unit._wastelandPiperCharm or unit._succubusCharm) then
		if skill.state == "active" then
			fn3(unit)
		end

		return
	end

	if skill.state == "active" then
		if not unit.alive or unit.dying or not unit.anim or unit.anim.name ~= activeAnim or not skill.kegCast then
			fn3(unit)

			return
		end

		if skill.kegCast.callAge then
			skill.kegCast.callAge = skill.kegCast.callAge + math.max(0, dt)
		end

		unit._casting, unit._suppressAttack = true, true
		unit._forceAnim, unit._forceAnimT = activeAnim, math.max(0.2, dt + 0.1)

		return
	end

	skill.cdT = (skill.cdT or 0) + dt

	if skill.cdT < (skill.cd or 6) then
		return
	end

	skill.ready = true

	local target

	if skill.kind ~= "CallOfThePlains" then
		target = fn2(bf, unit, fn, distFn)
	end

	if skill.kind == "TripleTide" then
		target = require("src.game.awakening").waveAim(bf, unit, target, fn, distFn)
	end

	if not target and skill.kind ~= "CallOfThePlains" or not unit.alive or unit.dying or not unit.anim then
		return
	end

	require("src.game.combat").chain_casting.begin(unit)

	skill.state, skill.active, skill.ready, skill.cdT = "active", true, false, require("src.game.combat").chain_casting.reset(skill)
	skill.kegCast = {
		target = target
	}

	require("src.game.awakening").trackSkill(bf, unit, skill.kegCast)

	if skill.kind == "CallOfThePlains" then
		skill.kegCast.atk = a1 or unit.dmg or 5
	end

	unit.shotPending, unit.pendingTarget, unit._volleyFollowup = false
	unit._casting, unit._suppressAttack = true, true
	unit._forceAnim, unit._forceAnimT = activeAnim, math.max(0.2, dt + 0.1)
	unit.anim.name, unit.anim.frame, unit.anim.t, unit.anim.reverse = activeAnim, 1, 0
	unit.facing = skill.kind == "CallOfThePlains" and 1 or (target.x or 0) >= (unit.x or 0) and 1 or -1
	unit._attackFacing = unit.facing
end

function M.onAnimation(bf, unit, a1, a2, a3, fn, distFn)
	local skill = unit.skill
	local activeAnim = skill.activeAnim or skill.kind == "CleansingWave" and "attack3" or "attack2"
	local kegCast = skill and skill.kegCast

	if not unit.alive or unit.dying or not kegCast or unit.anim.name ~= activeAnim then
		return
	end

	if skill.kind == "CallOfThePlains" and M.callBlocked(unit) then
		fn3(unit)

		return
	end

	if skill.kind == "CallOfThePlains" and not kegCast.callAge and unit.anim.frame >= 2 then
		unit.anim.frame, unit.anim.t = 2, 0
		kegCast.callAge = 0
	end

	local v1 = skill.kind == "CallOfThePlains" and 2 or skill.releaseFrame or skill.kind == "CleansingWave" and 9 or 6

	if v1 <= unit.anim.frame and not kegCast.fired then
		unit.anim.frame, unit.anim.t = v1, 0
		kegCast.fired = true

		if skill.kind ~= "CallOfThePlains" then
			require("src.game.awakening").trackSkill(bf, unit, kegCast)

			local target = kegCast.target

			if (not target or not target.awakeningPoint) and (not target or not target.alive or target.dying or not fn(target, unit, bf) or not fn1(unit, target, distFn)) then
				target = fn2(bf, unit, fn, distFn)
			end

			if target then
				if skill.kind == "TripleTide" then
					require("src.game.projectiles").cleansing_wave.launchTriple(bf, unit, a1, a2, target, a3)
				elseif skill.kind == "CleansingWave" then
					require("src.game.projectiles").cleansing_wave.launch(bf, unit, a1, a2, target, a3)
				elseif skill.kind == "ConcussionBomb" then
					require("src.game.projectiles").grenadier_bomb.launchConcussion(bf, unit, a1, a2, target, a3)
				else
					require("src.game.projectiles").timed_keg.launch(bf, unit, a1, a2, target, a3)
				end
			end
		else
			require("src.game.projectiles").call_of_the_plains.launch(bf, unit, a1, a2, nil, kegCast.atk)
		end
	end

	if unit.anim.frame > (a1 and a1.animations and a1.animations[activeAnim] and a1.animations[activeAnim].frames or 9) then
		fn3(unit)
	end
end

return M
