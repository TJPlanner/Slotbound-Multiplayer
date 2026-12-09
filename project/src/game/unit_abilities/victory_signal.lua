-- Submodule: src.game.unit_abilities.victory_signal

local timed_keg = require("src.game.unit_abilities.timed_keg")

local M = {
	save = function(unit)
		local skill = unit and unit.skill

		if not skill or skill.kind ~= "VictorySignal" then
			return
		end

		local v1 = {
			charge = skill.victoryCharge or 0,
			bossHits = skill.victoryBossHits or 0,
			awaitEngagement = skill.victoryAwaitEngagement == true
		}

		unit._victorySignalReserve = v1

		local victorySignalRoster = unit._victorySignalRoster

		if victorySignalRoster then
			victorySignalRoster._victorySignalReserve = v1

			if victorySignalRoster.skill and victorySignalRoster.skill.kind == "VictorySignal" then
				victorySignalRoster.skill.victoryCharge = v1.charge
				victorySignalRoster.skill.victoryBossHits = v1.bossHits
				victorySignalRoster.skill.victoryAwaitEngagement = v1.awaitEngagement
			end
		end
	end
}

function M.restore(unit, target)
	if not unit or not unit.skill or unit.skill.kind ~= "VictorySignal" then
		return
	end

	if target then
		unit._victorySignalRoster = target
	end

	local victorySignalReserve = target and target._victorySignalReserve or unit._victorySignalReserve

	if not victorySignalReserve and target and target.skill and target.skill.kind == "VictorySignal" then
		M.save(target)

		victorySignalReserve = target._victorySignalReserve
	end

	if victorySignalReserve then
		unit.skill.victoryCharge = victorySignalReserve.charge
		unit.skill.victoryBossHits = victorySignalReserve.bossHits
		unit.skill.victoryAwaitEngagement = victorySignalReserve.awaitEngagement
	end
end

function M.clearBuff(self)
	self._victorySignalBuffs = nil
	self._victorySignalT, self._victorySignalASPD, self._victorySignalSPD = nil
	self._victorySignalTrace, self._victorySignalFX, self._victorySignalFlash = nil
end

function M.onDeath(unit)
	if unit.skill and unit.skill.kind == "VictorySignal" then
		if unit.skill.victoryCast then
			M.finish(unit)
		end

		unit.skill.victoryCharge, unit.skill.victoryBossHits = 0, 0
		unit.skill.victoryAwaitEngagement = nil
		unit.skill.victoryForced = nil

		M.save(unit)
	end

	M.clearBuff(unit)
end

function M.beginBattle(bf)
	for i, unit in ipairs(bf.allies or {}) do
		M.clearBuff(unit)
		M.restore(unit, bf.rosterUnits and bf.rosterUnits[unit.rosterIndex])
	end
end

function M.endBattle(bf)
	for i, rosterUnit in ipairs(bf.rosterUnits or {}) do
		local allyRef = rosterUnit.allyRef

		if allyRef then
			if allyRef.alive == false or allyRef.dying or (allyRef.hp or 0) <= 0 then
				M.onDeath(allyRef)
			elseif allyRef.skill and allyRef.skill.kind == "VictorySignal" then
				if allyRef.skill.victoryCast then
					M.finish(allyRef)
				end

				allyRef.skill.victoryAwaitEngagement = (allyRef.skill.victoryCharge or 0) >= require("src.game.awakening").param(allyRef, "H18", "charge_threshold", 4)

				M.save(allyRef)
			end

			M.clearBuff(allyRef)
		end

		M.clearBuff(rosterUnit)
	end

	for j, ally in ipairs(bf.allies or {}) do
		M.clearBuff(ally)
	end
end

local function fn1(ally)
	local v1 = 0
	local v2 = 0
	local v3 = 0

	for k, v in pairs(ally._victorySignalBuffs or {}) do
		v1, v2 = v1 + v.aspd, v2 + v.spd
		v3 = math.max(v3, v.t)
	end

	if not (v3 > 0) then
		M.clearBuff(ally)
	else
		ally._victorySignalASPD, ally._victorySignalSPD, ally._victorySignalT = v1, v2, v3
	end
end

function M.barState(unit)
	local awakeningParam = require("src.game.awakening").param(unit, "H18", "charge_threshold", 4)
	local v1 = (unit._victorySignalFlash or 0) > 0 and 1 or math.max(0, math.min(awakeningParam, math.floor(unit.skill.victoryCharge or 0))) / awakeningParam

	return true, true, v1
end

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and (unit.hp or 0) > 0
end

function M.finish(unit)
	local skill = unit.skill

	if skill.victoryCast and skill.victoryCast.applied then
		skill.victoryCharge = math.max(0, (skill.victoryCharge or 4) - require("src.game.awakening").param(unit, "H18", "charge_cost", 4))
	end

	skill.victoryCast, skill.state, skill.active = nil, nil, false
	unit._casting, unit._suppressAttack = false, false
	unit._forceAnim, unit._forceAnimT = nil, 0

	M.save(unit)
end

function M.updateCast(bf, unit, a1, distFn)
	local skill = unit.skill

	if not isUnitAlive(unit) or timed_keg.callBlocked(unit) then
		if skill.victoryCast then
			M.finish(unit)
		end

		return
	end

	if skill.victoryCast then
		if not unit.anim or unit.anim.name ~= "skill" then
			M.finish(unit)

			return
		end

		unit._casting, unit._suppressAttack = true, true
		unit._forceAnim, unit._forceAnimT = "skill", math.max(0.2, a1 + 0.1)

		return
	end

	local awakeningParam = require("src.game.awakening").param(unit, "H18", "charge_threshold", 4)

	if awakeningParam < (skill.victoryCharge or 0) then
		skill.victoryCharge = awakeningParam
	end

	if awakeningParam > (skill.victoryCharge or 0) or not unit.anim then
		return
	end

	if not skill.victoryForced then
		local v1 = false
		local v2 = false

		for i, unit2 in ipairs(bf.enemies or {}) do
			if isUnitAlive(unit2) then
				v1 = true

				if skill.victoryAwaitEngagement then
					for j, unit3 in ipairs(bf.allies or {}) do
						if isUnitAlive(unit3) and unit3.x and unit2.x then
							local dx = unit3.x - unit2.x
							local v3 = (unit3.y or 0) - (unit2.y or 0)
							local distance = math.max(unit3.distance or 0, unit2.distance or 0)
							local v4 = distFn and distFn(unit3, unit2) or dx * dx + v3 * v3

							if (not _G.__slotStage6RiftTargetAllowed or _G.__slotStage6RiftTargetAllowed(bf, unit3, unit2)) and v4 <= distance * distance then
								v2 = true

								break
							end
						end
					end
				end
			end
		end

		if not v1 then
			skill.victoryAwaitEngagement = true

			M.save(unit)

			return
		end

		if skill.victoryAwaitEngagement and not v2 then
			return
		end
	end

	skill.victoryForced, skill.victoryAwaitEngagement = nil
	skill.victoryCast = {
		applied = false
	}

	require("src.game.combat").chain_casting.begin(unit)

	skill.state, skill.active = "active", true
	skill.activeAnim = "skill"
	unit._pendingCavalryHit, unit.shotPending, unit.pendingTarget = nil, false
	unit._casting, unit._suppressAttack = true, true
	unit._forceAnim, unit._forceAnimT = "skill", math.max(0.2, a1 + 0.1)
	unit.anim = {
		frame = 1,
		name = "skill",
		t = 0
	}
end

function M.forceCharge(unit)
	if unit.skill.victoryCast then
		M.finish(unit)
	end

	unit.skill.victoryCharge = require("src.game.awakening").param(unit, "H18", "charge_threshold", 4)
	unit.skill.victoryBossHits = 0
	unit.skill.victoryForced = true
	unit._victorySignalFlash = nil

	M.save(unit)
end

function M.frameDuration(unit, a1)
	if unit.skill and unit.skill.victoryCast and unit.anim.name == "skill" then
		return unit.anim.frame == 3 and 0.4 or 0.2
	end

	return a1
end

function M.offset(unit, a1)
	if not unit.skill or not unit.skill.victoryCast or not unit.anim or unit.anim.name ~= "skill" or unit.anim.frame ~= 3 then
		return 0
	end

	local v1 = unit.anim.t or 0

	return math.sin(v1 * 85) * 0.7 * (a1 or 1) * math.max(0, 1 - v1 / 0.4)
end

function M.onAnimation(bf, unit, a1)
	local skill = unit.skill
	local victoryCast = skill and skill.victoryCast

	if not victoryCast then
		return
	end

	if not isUnitAlive(unit) or timed_keg.callBlocked(unit) or unit.anim.name ~= "skill" then
		M.finish(unit)

		return
	end

	if unit.anim.frame >= 3 and not victoryCast.applied then
		unit.anim.frame, unit.anim.t = 3, 0
		victoryCast.applied = true

		M.activate(bf, unit)
	end

	if unit.anim.frame > (a1 and a1.animations and a1.animations.skill and a1.animations.skill.frames or 6) then
		M.finish(unit)
	end
end

function M.activate(bf, unit)
	require("src.game.awakening").cleanseSignal(bf, unit)

	local skill = unit.skill

	unit._victorySignalFlash = 0.45

	for i, unit2 in ipairs(bf.allies or {}) do
		if isUnitAlive(unit2) then
			unit2._victorySignalBuffs = unit2._victorySignalBuffs or {}
			unit2._victorySignalBuffs[unit] = {
				t = (skill.dur or 4) + (require("src.game.awakening").isV8Family(unit, bf) and 0 or require("src.game.awakening").value(unit, "H12")),
				aspd = skill.aspdBonus or 0.15,
				spd = skill.moveBonus or 0
			}

			fn1(unit2)

			unit2._victorySignalTrace = nil

			local victorySignalFX = unit2._victorySignalFX

			if unit2 == unit or not victorySignalFX or not victorySignalFX.large or not (victorySignalFX.t < victorySignalFX.dur) then
				local v1 = skill._skillDataId == "wings_of_victory"

				unit2._victorySignalFX = {
					t = 0,
					dur = v1 and 1.45 or 1.25,
					large = unit2 == unit,
					winged = v1
				}
			end
		end
	end
end

function M.onKill(a1, unit, target)
	local skill = unit and unit.skill

	if not isUnitAlive(unit) or not skill or skill.kind ~= "VictorySignal" or not target or not ((unit.rank or 2) >= (skill.minRank or 2)) then
		return
	end

	if (target.hp or 0) <= 0 and not target.dying and not target._victorySignalKillCredited then
		target._victorySignalKillCredited = true
		skill.victoryCharge = math.min(require("src.game.awakening").param(unit, "H18", "charge_threshold", 4), (skill.victoryCharge or 0) + 1)

		M.save(unit)
	end
end

function M.onDamage(a1, target, target2, a2, opts)
	local skill = target and target.skill

	if not isUnitAlive(target) or not skill or skill.kind ~= "VictorySignal" or not ((target.rank or 2) >= (skill.minRank or 2)) or not target2 or not a2 or not (a2 > 0) then
		return
	end

	if (skill.victoryCharge or 0) >= require("src.game.awakening").param(target, "H18", "charge_threshold", 4) then
		return
	end

	M.onKill(a1, target, target2)

	local awakeningVictoryHit = require("src.game.awakening").victoryHit(a1, target, target2, opts, target2._victorySignalKillCredited == true)

	if (target2.isBoss or target2.isFinalBoss or target2.finalBoss) and opts and opts.basicAttack == true and not opts.battleSkillDamage and not opts.dot and not opts.imprintDamage and not opts.additionalHit and not opts.extraHit and not opts.secondaryDamage and not target._inChainProcess and not target._inTransferProcess and not target._inAnnihilationProcess then
		skill.victoryBossHits = (skill.victoryBossHits or 0) + 1

		if skill.victoryBossHits >= 6 then
			skill.victoryBossHits = skill.victoryBossHits - 6
			awakeningVictoryHit = awakeningVictoryHit + 1
		end
	end

	skill.victoryCharge = math.min(require("src.game.awakening").param(target, "H18", "charge_threshold", 4), (skill.victoryCharge or 0) + awakeningVictoryHit)

	M.save(target)
end

function M.update(unit, dt)
	dt = math.max(0, dt)

	if not isUnitAlive(unit) then
		M.onDeath(unit)

		return
	end

	if unit._victorySignalFX then
		local victorySignalFX = unit._victorySignalFX

		victorySignalFX.t = victorySignalFX.t + dt

		if victorySignalFX.t >= victorySignalFX.dur or not isUnitAlive(unit) then
			unit._victorySignalFX = nil
		end
	end

	if unit._victorySignalBuffs then
		for k, v in pairs(unit._victorySignalBuffs) do
			v.t = v.t - dt

			if v.t <= 1e-09 then
				unit._victorySignalBuffs[k] = nil
			end
		end

		fn1(unit)
	elseif unit._victorySignalT then
		unit._victorySignalT = math.max(0, unit._victorySignalT - dt)

		if unit._victorySignalT <= 1e-09 or not isUnitAlive(unit) then
			unit._victorySignalT, unit._victorySignalASPD, unit._victorySignalSPD = nil
			unit._victorySignalTrace = nil
		end
	end

	if unit._victorySignalFlash then
		unit._victorySignalFlash = math.max(0, unit._victorySignalFlash - dt)

		if unit._victorySignalFlash <= 0 then
			unit._victorySignalFlash = nil
		end
	end
end

return M
