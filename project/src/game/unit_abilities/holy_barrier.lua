-- Submodule: src.game.unit_abilities.holy_barrier

local M = {
	matches = function(unit)
		return unit and unit.skill and unit.skill._skillDataId == "holy_barrier"
	end
}

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and (unit.hp or 0) > 0 and not unit.isUndyingSoul and not unit._venomMawSwallowed and not unit._succubusCharm and not unit._wastelandPiperCharm
end

function M.begin(unit, a1)
	if not M.matches(unit) then
		return
	end

	unit.skill.holyBlocked = 0
	unit.skill.holyGuardReady = false
	unit.skill.activeT = 0
	unit._holyGuardLastHP = nil
	unit.invuln, unit._casting, unit._suppressAttack = false, true, true
	unit.hitFlash, unit._fortifyPulseStart = nil

	require("src.ui.effects").holy_barrier.begin(unit, a1)
end

function M.onGuardFrame(unit)
	if not M.matches(unit) or unit.skill.state ~= "active" or not unit.alive or unit.dying or not unit.anim or unit.anim.name ~= "shield" or not ((unit.anim.frame or 1) >= 3) then
		return
	end

	unit.anim.frame, unit.anim.t = 3, 0

	if unit.skill.holyGuardReady then
		return
	end

	unit.skill.holyGuardReady = true
	unit.skill.activeT = 0
	unit._holyGuardLastHP = unit.hp
	unit.invuln = true
	unit.hitFlash, unit._fortifyPulseStart = nil
end

function M.advanceGuard(unit, a1)
	if not M.matches(unit) then
		return
	end

	if unit.skill.holyGuardReady then
		unit.skill.activeT = (unit.skill.activeT or 0) + math.max(0, a1 or 0)
	end

	unit.invuln = unit.skill.holyGuardReady == true
end

function M.block(unit, a1)
	if not M.matches(unit) or unit.skill.state ~= "active" or not unit.skill.holyGuardReady or not unit.alive or not not unit.dying then
		return false
	end

	unit.hitFlash, unit._fortifyPulseStart = nil
	unit.skill.holyBlocked = (unit.skill.holyBlocked or 0) + math.max(0, tonumber(a1) or 0)

	if (tonumber(a1) or 0) > 0 then
		require("src.ui.effects").holy_barrier.hit(unit, true)
	end

	return true
end

function M.absorb(unit, a1, a2, a3, a4)
	local v1 = math.max(0, tonumber(a1) or 0)
	local holyBarrierShield = unit and unit._holyBarrierShield

	if not holyBarrierShield or holyBarrierShield.t <= 0 then
		return v1
	end

	local hp = math.min(v1, holyBarrierShield.hp)

	holyBarrierShield.hp = holyBarrierShield.hp - hp
	holyBarrierShield.lastHP = (unit.hp or 0) - (v1 - hp)

	if hp > 0 then
		require("src.game.combat").battle_meter.shieldFrom(unit, hp, holyBarrierShield.by and "skill" or "other", holyBarrierShield.by)

		unit._factionShieldHitT = 0.35

		require("src.ui.effects").holy_barrier.hit(unit, false)
	end

	if holyBarrierShield.hp <= 0 then
		unit._holyBarrierShield = nil

		require("src.game.combat").shield_break.depleted(a2, unit, holyBarrierShield, holyBarrierShield.origin or "HolyBarrier", hp, a3, a4)
	end

	return v1 - hp
end

function M.poll(unit)
	if not unit or unit.dying then
		return 0
	end

	local total = 0

	if M.matches(unit) and unit.skill.state == "active" and unit.skill.holyGuardReady then
		total = math.max(0, (unit._holyGuardLastHP or unit.hp or 0) - (unit.hp or 0))

		if total > 0 then
			M.block(unit, total)

			unit.hp = unit.hp + total
		end

		unit._holyGuardLastHP = unit.hp
	else
		unit._holyGuardLastHP = nil
	end

	local holyBarrierShield = unit._holyBarrierShield

	if holyBarrierShield and holyBarrierShield.t > 0 then
		local hp = math.max(0, (holyBarrierShield.lastHP or unit.hp or 0) - (unit.hp or 0))
		local hp2 = math.min(hp, holyBarrierShield.hp)

		holyBarrierShield.hp = holyBarrierShield.hp - hp2
		unit.hp = (unit.hp or 0) + hp2
		holyBarrierShield.lastHP = unit.hp
		total = total + hp2

		if hp2 > 0 then
			require("src.ui.effects").holy_barrier.hit(unit, false)
		end

		if holyBarrierShield.hp <= 0 then
			unit._holyBarrierShield = nil
		end
	end

	return total
end

function M.finish(bf, unit)
	if not M.matches(unit) then
		return
	end

	M.poll(unit)

	local effects = unit.primarySkillDef and unit.primarySkillDef.effects or {}
	local maxhp = math.min((unit.skill.holyBlocked or 0) * (effects.shieldDamageRatio or 1), (unit.maxhp or 0) * (effects.shieldMaxHpRatio or 0.4))

	unit.skill.holyBlocked, unit._holyGuardLastHP = nil
	unit.skill.holyGuardReady = nil

	if not isUnitAlive(unit) or maxhp <= 0 then
		return
	end

	local v1

	for i, unit2 in ipairs(bf.allies or {}) do
		if unit2 ~= unit and not unit2.isDecoyDummy and isUnitAlive(unit2) and not require("src.game.unit_abilities").dimensional_duel.separated(bf, unit, unit2) and (not v1 or unit2.hp < v1.hp) then
			v1 = unit2
		end
	end

	if not v1 then
		return
	end

	local holyBarrierShield = v1._holyBarrierShield
	local hp = math.max(maxhp, holyBarrierShield and holyBarrierShield.hp or 0)

	v1._holyBarrierShield = {
		fresh = true,
		hp = hp,
		max = hp,
		t = effects.shieldDuration or 3,
		lastHP = v1.hp,
		by = unit
	}

	require("src.game.combat").shield_break.register(bf, v1._holyBarrierShield, "HolyBarrier")

	v1.hpbarShowT = math.max(v1.hpbarShowT or 0, 3)
	v1._factionShieldHitT = 0.35

	require("src.ui.effects").holy_barrier.receive(v1)

	return v1, hp
end

function M.update(unit, dt)
	require("src.ui.effects").holy_barrier.update(unit, dt)

	local holyBarrierShield = unit and unit._holyBarrierShield

	if not holyBarrierShield then
		return
	end

	if not unit.alive or unit.dying then
		unit._holyBarrierShield = nil

		return
	end

	if holyBarrierShield.fresh then
		holyBarrierShield.fresh = nil

		return
	end

	holyBarrierShield.t = holyBarrierShield.t - math.max(0, tonumber(dt) or 0)

	if holyBarrierShield.t <= 0 or holyBarrierShield.hp <= 0 then
		unit._holyBarrierShield = nil
	end
end

return M
