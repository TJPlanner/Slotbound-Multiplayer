-- Submodule: src.game.unit_abilities.guardian_oath

local M = {}

local function isUnitAlive(unit)
	return unit and not unit.isDecoyDummy and unit.alive and not unit.dying and not unit.isUndyingSoul and not unit._venomMawSwallowed and not unit._succubusCharm and not unit._wastelandPiperCharm
end

function M.shieldStats(unit)
	local total = 0
	local total2 = 0

	if not isUnitAlive(unit) then
		return total, total2
	end

	for i, guardianOathShield in ipairs(unit._guardianOathShields or {}) do
		if guardianOathShield.t > 0 and guardianOathShield.hp > 0 then
			total = total + guardianOathShield.hp
			total2 = total2 + guardianOathShield.max
		end
	end

	return total, total2
end

function M.hasShield(unit)
	return M.shieldStats(unit) > 0
end

function M.recordHP(unit)
	if not unit or not unit._guardianOathShields then
		return
	end

	unit._guardianOathLastHP = unit.hp
	unit._factionShieldLastHP = unit.hp

	if unit._holyBarrierShield then
		unit._holyBarrierShield.lastHP = unit.hp
	end
end

local function fn1(guardianOathPool)
	guardianOathPool.t = 0

	for i, member in ipairs(guardianOathPool.members) do
		local guardianOathShields = member._guardianOathShields or {}

		for j = #guardianOathShields, 1, -1 do
			if guardianOathShields[j] == guardianOathPool then
				table.remove(guardianOathShields, j)
			end
		end

		if #guardianOathShields == 0 then
			member._guardianOathShields = nil
			member._guardianOathLastHP = nil
		end
	end
end

function M.heldByOther(ally, owner)
	for i, guardianOathShield in ipairs(ally and ally._guardianOathShields or {}) do
		if guardianOathShield.owner ~= owner and guardianOathShield.t > 0 and guardianOathShield.hp > 0 then
			return true
		end
	end

	return false
end

function M.begin(bf, owner)
	if not isUnitAlive(owner) then
		return
	end

	local list = {}

	for i, unit in ipairs(bf.allies or {}) do
		if unit ~= owner and isUnitAlive(unit) and (unit.hp or 0) > 0 and not M.heldByOther(unit, owner) and not require("src.game.unit_abilities").dimensional_duel.separated(bf, owner, unit) then
			list[#list + 1] = {
				unit = unit,
				index = i
			}
		end
	end

	table.sort(list, function(a, b)
		if a.unit.hp == b.unit.hp then
			return a.index < b.index
		end

		return a.unit.hp < b.unit.hp
	end)

	local effects = owner.primarySkillDef and owner.primarySkillDef.effects or {}
	local maxhp = math.max(0, (owner.maxhp or 0) * (effects.shieldMaxHpRatio or 0.4)) * (1 + (require("src.game.awakening").param(owner, "W19", "pool_bonus_pct") + require("src.game.awakening").param(owner, "W20", "pool_bonus_pct")) / 100)
	local v1 = {
		fresh = true,
		hp = maxhp,
		max = maxhp,
		t = effects.shieldDuration or 3,
		owner = owner,
		chainCast = require("src.game.combat").chain_casting.capture(owner),
		members = {
			owner
		}
	}

	require("src.game.combat").shield_break.register(bf, v1, "GuardianOath")

	for j = 1, math.min(2 + require("src.game.awakening").param(owner, "W19", "extra_allies"), #list) do
		v1.members[#v1.members + 1] = list[j].unit
	end

	bf._guardianOathPools = bf._guardianOathPools or {}

	for k = #bf._guardianOathPools, 1, -1 do
		if bf._guardianOathPools[k].owner == owner then
			fn1(bf._guardianOathPools[k])
			table.remove(bf._guardianOathPools, k)
		end
	end

	bf._guardianOathPools[#bf._guardianOathPools + 1] = v1

	for i2, unit2 in ipairs(v1.members) do
		unit2._guardianOathShields = unit2._guardianOathShields or {}
		unit2._guardianOathShields[#unit2._guardianOathShields + 1] = v1

		M.recordHP(unit2)

		unit2.hpbarShowT = math.max(unit2.hpbarShowT or 0, v1.t)
		unit2._factionShieldHitT = 0.35

		require("src.ui.effects").holy_barrier.receive(unit2, true)
	end

	return v1
end

function M.absorb(unit, hp, a1, a2, a3)
	local v1 = math.max(0, tonumber(hp) or 0)

	if not isUnitAlive(unit) then
		return v1
	end

	local total = 0

	for i, guardianOathShield in ipairs(unit._guardianOathShields or {}) do
		if guardianOathShield.t > 0 and guardianOathShield.hp > 0 and v1 > 0 and not require("src.game.unit_abilities").dimensional_duel.separated(a1, guardianOathShield.owner, unit) then
			local hp2 = math.min(v1, guardianOathShield.hp)

			guardianOathShield.hp = guardianOathShield.hp - hp2
			v1 = v1 - hp2
			total = total + hp2

			require("src.game.combat").battle_meter.shieldFrom(unit, hp2, "skill", guardianOathShield.owner)

			for j, member in ipairs(guardianOathShield.members) do
				member._factionShieldHitT = 0.35
			end

			if guardianOathShield.hp <= 0 then
				require("src.game.combat").shield_break.depleted(a1, unit, guardianOathShield, "GuardianOath", hp2, a2, a3)
			end
		end
	end

	if unit._guardianOathShields then
		unit._guardianOathLastHP = (unit.hp or 0) - v1
	end

	if total > 0 then
		require("src.ui.effects").holy_barrier.hit(unit, false)
	end

	return v1
end

function M.poll(unit)
	if not unit or not unit._guardianOathShields then
		return 0
	end

	local hp = math.max(0, (unit._guardianOathLastHP or unit.hp or 0) - (unit.hp or 0))
	local v1 = hp - M.absorb(unit, hp)

	unit.hp = (unit.hp or 0) + v1

	M.recordHP(unit)

	return v1
end

function M.updateWorld(self, a1)
	local guardianOathPools = self._guardianOathPools

	if not guardianOathPools then
		return
	end

	for i = #guardianOathPools, 1, -1 do
		local guardianOathPool = guardianOathPools[i]

		if guardianOathPool.fresh then
			guardianOathPool.fresh = nil
		else
			guardianOathPool.t = guardianOathPool.t - math.max(0, a1)
		end

		for j = #guardianOathPool.members, 1, -1 do
			local members = guardianOathPool.members[j]

			if not isUnitAlive(members) then
				local guardianOathShields = members._guardianOathShields or {}

				for k = #guardianOathShields, 1, -1 do
					if guardianOathShields[k] == guardianOathPool then
						table.remove(guardianOathShields, k)
					end
				end

				if #guardianOathShields == 0 then
					members._guardianOathShields = nil
					members._guardianOathLastHP = nil
				end

				table.remove(guardianOathPool.members, j)
			end
		end

		if guardianOathPool.t <= 0 or guardianOathPool.hp <= 0 or #guardianOathPool.members == 0 then
			fn1(guardianOathPool)
			table.remove(guardianOathPools, i)
		end
	end

	if #guardianOathPools == 0 then
		self._guardianOathPools = nil
	end
end

function M.onRoarFrame(unit, a1, bf)
	local skill = unit and unit.skill

	if not bf or not skill or skill.kind ~= "GuardianOath" or skill.state ~= "active" or skill.oathRoared or not unit.anim or unit.anim.name ~= "attack2" then
		return
	end

	if require("src.ui.effects").holy_barrier.roar(unit, a1) then
		skill.oathRoared = true

		M.begin(bf, unit)
	end
end

function M.updateCast(bf, unit, dt, a1, fn)
	local skill = unit.skill

	skill.cdT = (skill.cdT or 0) + dt

	if skill.state == "active" then
		skill.activeT = (skill.activeT or 0) + dt

		if not (skill.activeT >= (skill.oathCastDuration or 0.9)) then
			unit._casting, unit._suppressAttack = true, true
			unit._forceAnim, unit._forceAnimT = "attack2", dt + 0.1
		else
			skill.state, skill.active = nil, false
			unit._casting, unit._suppressAttack = false, false
			unit._forceAnim, unit._forceAnimT = nil, 0
		end

		return
	end

	if skill.cdT < (skill.cd or 6) then
		return
	end

	local v1

	for i, enemy in ipairs(bf.enemies or {}) do
		if fn(enemy, unit, bf) then
			v1 = enemy

			break
		end
	end

	if not v1 then
		return
	end

	require("src.game.combat").chain_casting.begin(unit)

	skill.state, skill.active, skill.activeT, skill.cdT = "active", true, 0, require("src.game.combat").chain_casting.reset(skill)
	skill.oathRoared = false

	local attack2 = a1 and a1.animations and a1.animations.attack2

	skill.oathCastDuration = (attack2 and attack2.frames or 5) * (skill.animationSpeed or 0.18)
	unit._pendingWarriorHit = nil
	unit._casting, unit._suppressAttack = true, true
	unit._forceAnim, unit._forceAnimT = "attack2", dt + 0.1

	if unit.anim then
		unit.anim.name, unit.anim.frame, unit.anim.t, unit.anim.reverse = "attack2", 1, 0
	end
end

return M
