-- Submodule: src.game.unit_abilities.condemning_strike

local duelist_skill_targeting = require("src.game.unit_abilities.duelist_skill_targeting")

local M = {}

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and (unit.hp or 1) > 0
end

function M.blocked(self)
	return self and (tonumber(self._condemningSealT) or 0) > 0 or false
end

function M.updateSeal(unit, a1)
	if not unit or not unit._condemningSealT then
		return
	end

	local v1 = unit._condemningSealT - math.max(0, a1)

	unit._condemningSealT = isUnitAlive(unit) and v1 > 1e-09 and v1 or nil

	if not unit._condemningSealT and isUnitAlive(unit) and unit._hellWitchSoulQueue and _G.__slotStartNextHellWitchSoulAbduction then
		_G.__slotStartNextHellWitchSoulAbduction(unit)
	end
end

function M.seal(unit, a1, a2)
	if not isUnitAlive(unit) then
		return
	end

	local finalBoss = (unit.isBoss or unit.isFinalBoss or unit.finalBoss) and (a2 or 1) or a1 or 2

	unit._condemningSealT = math.max(unit._condemningSealT or 0, finalBoss)
end

local function canCastSkill(unit)
	return isUnitAlive(unit) and (unit.stunT or 0) <= 0 and (unit.fearT or 0) <= 0 and not unit._venomMawSwallowed and not unit._caveBasiliskPetrified and not unit._oathHelmStone and not unit._succubusCharm and not unit._wastelandPiperCharm and not unit._cosmicPressure
end

local function fn1(bf, unit, enemy, fn, distFn)
	if not isUnitAlive(enemy) or fn and not fn(enemy, unit, bf) then
		return false
	end

	if _G.__slotStage6RiftTargetAllowed and not _G.__slotStage6RiftTargetAllowed(bf, unit, enemy) then
		return false
	end

	local v1 = (enemy.x or 0) - (unit.x or 0)
	local v2 = (enemy.y or 0) - (unit.y or 0)

	if duelist_skill_targeting.inContact(unit, enemy) then
		return true
	end

	local skillReachSquared = require("src.game.combat").skill_reach.squared(unit, enemy, distFn and distFn(unit, enemy) or v1 * v1 + v2 * v2)

	return require("src.game.awakening").skillMetric(unit, enemy, skillReachSquared) <= (unit.skill and unit.skill.range or 40)^2
end

function M.needsApproach(bf, unit, unit2, fn, distFn)
	local skill = unit and unit.skill

	if not skill or skill.kind ~= "CondemningStrike" and skill.kind ~= "JudgmentsRadiance" and skill.kind ~= "FrostSpike" and skill.kind ~= "GlacialShatter" or not canCastSkill(unit) or skill.state == "active" or (skill.cdT or 0) < (skill.cd or 6) or unit._lizardWarlordSkillBlocked or unit._pendingDuelistHit or unit._dimensionalPocket or not isUnitAlive(unit2) or fn and not fn(unit2, unit, bf) then
		return false
	end

	if _G.__slotStage6RiftTargetAllowed and not _G.__slotStage6RiftTargetAllowed(bf, unit, unit2) then
		return false
	end

	return not fn1(bf, unit, unit2, fn, distFn)
end

function M.approach(self, a1, a2, a3, a4, a5)
	local v1 = (a2.x or 0) - (a1.x or 0)
	local v2 = (a2.y or 0) - (a1.y or 0)

	if self.entityGroundPoint then
		local v3, v4 = self:entityGroundPoint(a1, a4)
		local v5, v6 = self:entityGroundPoint(a2, a5)

		v2 = v6 - v4
	end

	local dist = math.sqrt(v1 * v1 + v2 * v2)

	if dist <= 1e-09 then
		return
	end

	local v7 = math.min(math.max(0, a3), dist)

	a1.x, a1.y = a1.x + v1 / dist * v7, a1.y + v2 / dist * v7
end

function M.finish(unit)
	local skill = unit.skill

	if not skill then
		return
	end

	if skill.kind == "JudgmentsRadiance" and skill.condemningCast and skill.condemningCast.impactT then
		unit._judgmentAfterglow = skill.condemningCast
	end

	skill.state, skill.active, skill.condemningCast, skill.cdT = nil, false, nil, require("src.game.combat").chain_casting.reset(skill)
	unit._casting, unit._suppressAttack = false, false
	unit._forceAnim, unit._forceAnimT = nil, 0
end

function M.updateAfterglow(unit, a1)
	local judgmentAfterglow = unit._judgmentAfterglow

	if not judgmentAfterglow then
		return
	end

	judgmentAfterglow.impactT = judgmentAfterglow.impactT + math.max(0, a1)

	if not isUnitAlive(unit) or judgmentAfterglow.impactT >= 2.2 then
		unit._judgmentAfterglow = nil
	end
end

function M.updateCast(bf, unit, dt, fn, distFn)
	local skill = unit.skill

	if not canCastSkill(unit) then
		if skill.state == "active" then
			M.finish(unit)
		end

		return
	end

	if skill.state == "active" then
		if skill.condemningCast and skill.condemningCast.impactT then
			skill.condemningCast.impactT = skill.condemningCast.impactT + math.max(0, dt)
		end

		if not unit.anim or unit.anim.name ~= (skill.activeAnim or "attack3") then
			M.finish(unit)

			return
		end

		unit._casting, unit._suppressAttack = true, true
		unit._forceAnim, unit._forceAnimT = skill.activeAnim or "attack3", math.max(0.2, dt + 0.1)

		return
	end

	skill.cdT = math.min(skill.cd or 6, (skill.cdT or 0) + dt)

	if skill.cdT < (skill.cd or 6) then
		return
	end

	skill.ready = true

	if not unit.anim or unit._pendingDuelistHit then
		return
	end

	local target
	local huge = math.huge

	for i, enemy in ipairs(bf.enemies or {}) do
		if fn1(bf, unit, enemy, fn, distFn) then
			local v1 = distFn and distFn(unit, enemy) or ((enemy.x or 0) - (unit.x or 0))^2 + ((enemy.y or 0) - (unit.y or 0))^2

			if v1 < huge then
				target, huge = enemy, v1
			end
		end
	end

	if not target then
		return
	end

	require("src.game.combat").chain_casting.begin(unit)

	skill.state, skill.active, skill.ready, skill.cdT = "active", true, false, require("src.game.combat").chain_casting.reset(skill)
	skill.condemningCast = {
		fired = false,
		target = target
	}
	unit.shotPending, unit.pendingTarget, unit._volleyFollowup = false
	unit._casting, unit._suppressAttack = true, true
	unit._forceAnim, unit._forceAnimT = skill.activeAnim or "attack3", math.max(0.2, dt + 0.1)
	unit.anim.name, unit.anim.frame, unit.anim.t, unit.anim.reverse = unit._forceAnim, 1, 0
	unit.anim._desynced = true
	unit.facing = (target.x or 0) >= (unit.x or 0) and 1 or -1
	unit._attackFacing = unit.facing
end

function M.onAnimation(bf, unit, a1, a2, fn, distFn, fn2)
	local skill = unit.skill
	local condemningCast = skill and skill.condemningCast

	if not condemningCast then
		return
	end

	if not canCastSkill(unit) or not unit.anim or unit.anim.name ~= (skill.activeAnim or "attack3") then
		M.finish(unit)

		return
	end

	if not condemningCast.fired and unit.anim.frame >= (skill.releaseFrame or 5) then
		unit.anim.frame, unit.anim.t = skill.releaseFrame or 5, 0
		condemningCast.fired = true

		local list = {}

		if skill.kind == "FrostSpike" or skill.kind == "GlacialShatter" then
			require("src.game.unit_abilities").frost_spike.release(bf, unit, a2, fn, distFn)
		elseif skill.kind == "JudgmentsRadiance" then
			local candidates = {}

			for i, enemy in ipairs(bf.enemies or {}) do
				if fn1(bf, unit, enemy, fn, distFn) then
					local v1 = distFn and distFn(unit, enemy) or ((enemy.x or 0) - (unit.x or 0))^2 + ((enemy.y or 0) - (unit.y or 0))^2

					candidates[#candidates + 1] = {
						target = enemy,
						d = v1,
						index = i
					}
				end
			end

			table.sort(candidates, function(a, b)
				if a.d == b.d then
					return a.index < b.index
				end

				return a.d < b.d
			end)

			local v2 = {}

			for j, item in ipairs(candidates) do
				if not v2[item.target] then
					list[#list + 1] = item.target
					v2[item.target] = true

					if #list >= require("src.game.combat").branching_bloom.limit(bf, unit, math.max(1, skill.maxTargets or 2)) then
						break
					end
				end
			end
		elseif fn1(bf, unit, condemningCast.target, fn, distFn) then
			list[1] = condemningCast.target
		end

		for k, unit2 in ipairs(list) do
			if not require("src.game.combat").branching_bloom.extra(bf, unit, k, skill.maxTargets or 2, unit2, a2 * (skill.dmgMul or 1.8), fn2) then
				fn2(unit2, a2 * (skill.dmgMul or 1.8), unit, nil, {
					battleSkillDamage = true,
					basicAttack = false,
					hitFlashColor = {
						1,
						1,
						0.75
					}
				})
				M.seal(unit2, skill.dur or 2, skill.bossDuration or 1)
				require("src.game.awakening").sealApplied(bf, unit2, unit)
			end

			if unit2.isBoss or unit2.isFinalBoss or unit2.finalBoss then
				condemningCast.effectTarget = unit2
			end
		end

		if #list > 0 then
			condemningCast.impactT = 0
			bf.hitStopT = math.max(bf.hitStopT or 0, skill.kind == "JudgmentsRadiance" and 0.1 or 0.065)

			if skill.kind == "JudgmentsRadiance" then
				local cameraShake = bf.cameraShake
				local dur = cameraShake and math.max(0, 1 - (cameraShake.t or 0) / math.max(0.001, cameraShake.dur or 0.16)) or 0

				if (cameraShake and cameraShake.ampY or 0) * dur < 3 then
					bf.cameraShake = {
						t = 0,
						dur = 0.16,
						ampY = 3
					}
				end
			end
		end
	end

	local activeAnim = a1 and a1.animations and a1.animations[skill.activeAnim or "attack3"]

	if unit.anim.frame > (activeAnim and activeAnim.frames or 10) then
		M.finish(unit)
	end
end

return M
