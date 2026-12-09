-- Submodule: src.game.unit_abilities.spectral_rush

local spellblade_vortex = require("src.game.unit_abilities.spellblade_vortex")
local arrow_rain = require("src.game.unit_abilities.arrow_rain")
local hollow_arrow = require("src.game.unit_abilities.hollow_arrow")
local chain_spear = require("src.game.unit_abilities.chain_spear")

local M = {
	PUSH = 18,
	HUSK_IDLE = 0.24,
	RANGE = 150,
	PATH_HALF = 16,
	PUSH_HOP = 2,
	PUSH_DUR = 0.25
}
local s1 = spellblade_vortex

M.canAct = chain_spear.canAct
M.targetable = s1.targetable

local function distSq(unit, enemy, distFn)
	return distFn and distFn(unit, enemy) or ((enemy.x or 0) - (unit.x or 0))^2 + ((enemy.y or 0) - (unit.y or 0))^2
end

function M.range(unit)
	return tonumber(unit.skill and unit.skill.range) or M.RANGE
end

function M.inRange(bf, unit, enemy, a1, distFn)
	if not s1.targetable(bf, unit, enemy, a1) then
		return false
	end

	local v1 = M.range(unit)

	return require("src.game.awakening").skillMetric(unit, enemy, distSq(unit, enemy, distFn)) <= v1 * v1
end

function M.lineCount(bf, unit, enemy, a1)
	local v1 = unit.x or 0
	local v2 = unit.y or 0
	local v3 = (enemy.x or 0) - v1
	local v4 = (enemy.y or 0) - v2
	local dist = math.sqrt(v3 * v3 + v4 * v4)

	if dist < 1e-06 then
		return 1
	end

	local nx, ny = v3 / dist, v4 / dist
	local spectralRushREACH = require("src.game.projectiles").spectral_rush.REACH
	local count = 0

	for i, enemy2 in ipairs(bf.enemies or {}) do
		if s1.targetable(bf, unit, enemy2, a1) then
			local v5 = (enemy2.x or 0) - v1
			local v6 = (enemy2.y or 0) - v2
			local v7 = v5 * nx + v6 * ny

			if v7 >= 0 and v7 <= spectralRushREACH and math.abs(v5 * ny - v6 * nx) <= M.PATH_HALF then
				count = count + 1
			end
		end
	end

	return count
end

function M.aim(bf, unit, a1, distFn)
	local v1
	local v2
	local v3

	for i, enemy in ipairs(bf.enemies or {}) do
		if M.inRange(bf, unit, enemy, a1, distFn) then
			local v4 = M.lineCount(bf, unit, enemy, a1)
			local v5 = distSq(unit, enemy, distFn)

			if not v1 or v2 < v4 or v4 == v2 and v5 < v3 then
				v1, v2, v3 = enemy, v4, v5
			end
		end
	end

	return v1
end

function M.finish(unit)
	local skill = unit.skill

	skill.state, skill.active, skill.wraithCast, skill.targetRef, skill.cdT = nil, false, nil, nil, require("src.game.combat").chain_casting.reset(skill)
	unit._casting, unit._suppressAttack = false, false
	unit._forceAnim, unit._forceAnimT = nil, 0

	if unit.anim and unit.anim.reverse then
		unit.anim.reverse = nil
	end
end

function M.merge(unit, a1)
	local skill = unit.skill
	local wraithCast = skill.wraithCast

	wraithCast.phase, wraithCast.mergeT, wraithCast.mergeDur = "merge", 0, a1 * (skill.animationSpeed or 0.1)
	unit.anim.name, unit.anim.frame, unit.anim.t, unit.anim.reverse = skill.activeAnim or "attack2", a1, 0, true
end

function M.updateCast(bf, unit, dt, a1, distFn)
	local skill = unit.skill

	if not M.canAct(unit) then
		if skill.state == "active" then
			M.finish(unit)
		end

		return
	end

	if skill.state == "active" then
		local wraithCast = skill.wraithCast
		local activeAnim = skill.activeAnim or "attack2"

		if not wraithCast or not unit.anim then
			M.finish(unit)

			return
		end

		unit._casting, unit._suppressAttack = true, true
		unit.facing = wraithCast.facing

		if wraithCast.phase == "emerge" then
			if unit.anim.name ~= activeAnim then
				M.finish(unit)

				return
			end

			wraithCast.chargeT = (wraithCast.chargeT or 0) + dt
		elseif wraithCast.phase == "hollow" then
			local wraith = wraithCast.wraith

			if unit.anim.name ~= "idle" then
				unit.anim.name, unit.anim.frame, unit.anim.t, unit.anim.reverse = "idle", 1, 0
			end

			if not wraith or wraith.merged or wraith.finished then
				M.merge(unit, 3)
			elseif wraith.arriveT and wraith.arriveT - (wraith.t or 0) <= (skill.animationSpeed or 0.1) + 1e-09 then
				M.merge(unit, 4)
			end
		elseif wraithCast.phase == "merge" then
			if unit.anim.name ~= activeAnim then
				unit.anim.name, unit.anim.frame, unit.anim.t = activeAnim, 1, 0
			end

			unit.anim.reverse = true
			wraithCast.mergeT = wraithCast.mergeT + dt

			if wraithCast.mergeT >= wraithCast.mergeDur - 1e-09 then
				M.finish(unit)

				unit.anim.name, unit.anim.frame, unit.anim.t = "idle", 1, 0

				return
			end
		end

		unit._forceAnim, unit._forceAnimT = unit.anim.name, math.max(0.2, dt + 0.1)

		return
	end

	skill.cdT = math.min(skill.cd or 7, (skill.cdT or 0) + dt)

	if skill.cdT < (skill.cd or 7) then
		return
	end

	skill.ready = true

	if not unit.anim then
		return
	end

	local target = M.aim(bf, unit, a1, distFn)

	if not target then
		return
	end

	require("src.game.combat").chain_casting.begin(unit)

	skill.state, skill.active, skill.ready, skill.cdT = "active", true, false, require("src.game.combat").chain_casting.reset(skill)

	local v1 = (target.x or 0) >= (unit.x or 0) and 1 or -1
	local runtime = require("src.game.awakening").runtime(unit)

	skill.wraithCast = {
		phase = "emerge",
		chargeT = 0,
		fired = false,
		target = target,
		facing = v1,
		style = runtime.style
	}
	skill.targetRef = target
	skill.wraithCast.mx, skill.wraithCast.my = require("src.game.projectiles").spectral_rush.marker(bf, unit)
	unit._spectralRushRim = nil
	unit._pendingSpearHit, unit.shotPending, unit.pendingTarget = nil, false
	unit._casting, unit._suppressAttack = true, true
	unit._forceAnim, unit._forceAnimT = skill.activeAnim or "attack2", math.max(0.2, dt + 0.1)
	unit.anim.name, unit.anim.frame, unit.anim.t, unit.anim.reverse = unit._forceAnim, 1, 0
	unit.anim._desynced = true
	unit.facing, unit._attackFacing = v1, v1
end

function M.onAnimation(bf, unit, a1, a2, a3, distFn)
	local skill = unit.skill
	local wraithCast = skill and skill.wraithCast

	if not wraithCast or wraithCast.phase ~= "emerge" then
		return
	end

	if not M.canAct(unit) or not unit.anim or unit.anim.name ~= (skill.activeAnim or "attack2") then
		M.finish(unit)

		return
	end

	local releaseFrame = skill.releaseFrame or 4

	if not wraithCast.fired and releaseFrame <= (unit.anim.frame or 1) then
		unit.anim.frame, unit.anim.t = releaseFrame, 0
		wraithCast.fired = true

		local target = wraithCast.target

		if not M.targetable(bf, unit, target, a3) then
			target = M.aim(bf, unit, a3, distFn) or hollow_arrow.nearestAny(bf, unit, a3, distFn)
		end

		if target then
			wraithCast.facing = (target.x or 0) >= (unit.x or 0) and 1 or -1
			unit.facing, unit._attackFacing = wraithCast.facing, wraithCast.facing
		end

		wraithCast.wraith = require("src.game.projectiles").spectral_rush.launch(bf, unit, target, a2, a1)

		if not wraithCast.wraith then
			M.finish(unit)
		end

		return
	end

	local activeAnim = a1 and a1.animations and a1.animations[skill.activeAnim or "attack2"]

	if wraithCast.fired and unit.anim.frame > (activeAnim and activeAnim.frames or 4) then
		wraithCast.phase = "hollow"
		unit.anim.name, unit.anim.frame, unit.anim.t, unit.anim.reverse = "idle", 1, 0
	end
end

function M.frameDuration(unit, a1, a2)
	local skill = unit.skill
	local v1 = skill and skill.state == "active" and skill.wraithCast

	if not v1 or not unit.anim then
		return a1, a2
	end

	if unit.anim.name == (skill.activeAnim or "attack2") then
		return skill.animationSpeed or 0.1, 1
	end

	if unit.anim.name == "idle" and v1.phase == "hollow" then
		return M.HUSK_IDLE, 1
	end

	return a1, a2
end

function M.wraith(self)
	local spectralRushWraith = self and self._spectralRushWraith

	if spectralRushWraith and not spectralRushWraith.merged and not spectralRushWraith.finished and spectralRushWraith.state ~= "fade" then
		return spectralRushWraith
	end

	return nil
end

function M.release(self, a1)
	if self and self._spectralRushWraith == a1 then
		self._spectralRushWraith = nil
	end
end

function M.merged(self, a1)
	if self and not a1.awakeningHealed and not a1.awakeningCancelled then
		a1.awakeningHealed = true

		require("src.game.awakening").heal(self._awakeningBattle, self, (self.maxhp or 0) * require("src.game.awakening").param(self, "S22", "heal_maxhp_pct") / 100, self, "S22")
	end

	M.release(self, a1)

	if self then
		self._spectralRushRim = a1
	end
end

function M.endBattle(bf)
	for i, ally in ipairs(bf and bf.allies or {}) do
		ally._spectralRushWraith, ally._spectralRushRim = nil
	end

	for j, item in ipairs(bf and bf.vfx or {}) do
		if item.kind == "spectral_rush" then
			item.finished = true
		end
	end
end

function M.strike(a1, opts, a2, a3, a4, fn)
	if not s1.targetable(a1, opts.owner, a2, a4) then
		return false
	end

	local v1 = (opts.atk or 0) * (opts.dmgMul or 1.3)

	if a3 > (opts.base or 3) then
		require("src.game.combat").branching_bloom.extra(a1, opts.owner, a3, opts.base or 3, a2, v1, fn)

		return true
	end

	if arrow_rain.pushable(a2) then
		a2._kb = {
			t = 0,
			dirY = 0,
			waveHop = true,
			dur = M.PUSH_DUR,
			dist = M.PUSH,
			dirX = opts.face or 1,
			height = M.PUSH_HOP
		}
	end

	fn(a2, v1, opts.owner, nil, {
		spectralRush = true,
		battleSkillDamage = true,
		basicAttack = false,
		chainCast = opts.chainCast or false,
		awakeningCast = opts.awakeningCast
	})

	return true
end

function M.strikeBack(a1, opts, a2, a3, a4, fn)
	if not s1.targetable(a1, opts.owner, a2, a4) then
		return false
	end

	local v1 = (opts.atk or 0) * (opts.returnDmgMul or 0.8)

	if a3 then
		local base = opts.base or 3

		require("src.game.combat").branching_bloom.extra(a1, opts.owner, base + 1, base, a2, v1, fn)

		return true
	end

	fn(a2, v1, opts.owner, nil, {
		spectralReturn = true,
		spectralRush = true,
		battleSkillDamage = true,
		basicAttack = false,
		chainCast = opts.chainCast or false,
		awakeningCast = opts.awakeningCast
	})

	return true
end

return M
