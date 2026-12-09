-- Submodule: src.game.combat.broken_shield

local M = {}

local function isUnitAlive(unit)
	return unit and unit.side == "ally" and unit.alive and not unit.dying and (unit.hp or 0) > 0 and not unit.isSummon and not unit.isShadowMinion and not unit.isUndyingSoul and not unit._venomMawSwallowed and not unit._succubusCharm and not unit._wastelandPiperCharm
end

local function fn1(snapshot, ally, ally2)
	if require("src.game.unit_abilities").dimensional_duel.separated(snapshot, ally, ally2) then
		return false
	end

	if tonumber(snapshot.stage or snapshot.currentStage or 1) ~= 6 then
		return true
	end

	local Stage6Rift = require("src.game.combat").stage6_rift
	local v1 = Stage6Rift.entityLane(snapshot, ally)
	local v2 = Stage6Rift.entityLane(snapshot, ally2)

	local function fn2(ally3)
		return ally3._stage6WaveLane == "upper" and -1 or ally3._stage6WaveLane == "lower" and 1 or nil
	end

	local v3

	v3, v2 = v1 or fn2(ally), v2 or fn2(ally2)

	return v3 ~= nil and v2 ~= nil and v3 == v2
end

function M.beginBattle(bf)
	bf._brokenShieldCooldown = 0
	bf._brokenShieldUsed = nil

	for i, ally in ipairs(bf.allies or {}) do
		ally._brokenShield, ally._brokenShieldFx, ally._brokenShieldDR = nil
	end
end

function M.hasShield(ally)
	local brokenShield = ally and ally._brokenShield

	return brokenShield ~= nil and brokenShield.hp > 0 and brokenShield.t > 0
end

function M.onBreak(bf, a1)
	if not bf or bf.mode ~= "battle" or not a1 or not a1.unit or a1.origin == "BrokenShield" or a1.origin == "Faction" or (bf._brokenShieldCooldown or 0) > 1e-09 then
		return
	end

	local v1

	for i, item in ipairs(bf.ui and bf.ui._itemPurchased or {}) do
		if item.key == "BrokenShield" then
			v1 = item

			break
		end
	end

	if not v1 then
		return
	end

	local ally
	local v2

	for j, unit in ipairs(bf.allies or {}) do
		if unit ~= a1.unit and isUnitAlive(unit) and fn1(bf, a1.unit, unit) then
			local v3 = unit.hp / math.max(1, unit.maxhp or 1)

			if not v2 or v3 < v2 then
				ally, v2 = unit, v3
			end
		end
	end

	if not ally then
		return
	end

	local v4 = (ally.maxhp or 1) * require("src.game.item").levelValue(v1, "shieldMaxHpRatio", v1.shieldMaxHpRatio or {
		0.06,
		0.09,
		0.12
	})
	local brokenShield = M.hasShield(ally) and ally._brokenShield or nil
	local hp = math.max(v4, brokenShield and brokenShield.hp or 0)
	local v5 = {
		hp = hp,
		max = hp,
		t = v1.shieldDuration or 4
	}

	require("src.game.combat").shield_break.register(bf, v5, "BrokenShield")

	ally._brokenShield = v5
	ally._brokenShieldFx = require("src.ui.effects").holy_barrier.newSturdyShieldFX()
	ally.hpbarShowT = math.max(ally.hpbarShowT or 0, v5.t)
	bf._brokenShieldCooldown = v1.triggerCooldown or 3

	if _G.__slotTriggerItemPanelEffect then
		__slotTriggerItemPanelEffect(bf, "BrokenShield", false)
	end

	return ally, v5
end

function M.absorb(ally, a1, a2, a3, opts)
	local v1 = math.max(0, tonumber(a1) or 0)

	if not M.hasShield(ally) or opts and (opts.hpCost or opts.hpLoss or opts.selfDamage) then
		return v1
	end

	local brokenShield = ally._brokenShield
	local hp = math.min(v1, brokenShield.hp)

	brokenShield.hp = brokenShield.hp - hp

	if hp > 0 then
		require("src.game.combat").battle_meter.shieldFrom(ally, hp, "item:BrokenShield")

		ally._factionShieldHitT = 0.35

		require("src.ui.effects").holy_barrier.hit(ally, false, "_brokenShieldFx")
	end

	if brokenShield.hp <= 0 then
		ally._brokenShield = nil

		require("src.game.combat").shield_break.depleted(a2, ally, brokenShield, "BrokenShield", hp, a3, opts)
	end

	return v1 - hp
end

function M.update(bf, dt)
	local v1 = math.max(0, tonumber(dt) or 0)

	bf._brokenShieldCooldown = math.max(0, (bf._brokenShieldCooldown or 0) - v1)

	for i, ally in ipairs(bf.allies or {}) do
		ally._brokenShieldDR = nil

		if bf.mode ~= "battle" or not ally.alive or ally.dying then
			ally._brokenShield, ally._brokenShieldFx = nil
		elseif ally._brokenShield then
			ally._brokenShield.t = ally._brokenShield.t - v1

			if not M.hasShield(ally) then
				ally._brokenShield = nil
			end
		end
	end
end

return M
