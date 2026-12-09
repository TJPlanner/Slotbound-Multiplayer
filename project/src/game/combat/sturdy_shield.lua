-- Submodule: src.game.combat.sturdy_shield

local M = {
	removeLegacyBonus = function(bf)
		for i, ally in ipairs(bf and bf.allies or {}) do
			local sturdyShieldHpBonus = math.max(0, tonumber(ally._sturdyShieldHpBonus) or 0)

			if sturdyShieldHpBonus > 0 then
				ally.maxhp = math.max(1, (ally.maxhp or ally.hp or 1) - sturdyShieldHpBonus)
				ally.hp = math.min(ally.maxhp, math.max((ally.hp or 0) > 0 and 1 or 0, (ally.hp or 0) - sturdyShieldHpBonus))
			end

			ally._sturdyShieldHpBonus, ally._sturdyShieldBaseMaxHp = nil
		end
	end
}

function M.beginBattle(bf)
	M.removeLegacyBonus(bf)

	local v1

	for i, item in ipairs(bf.ui and bf.ui._itemPurchased or {}) do
		if item.key == "SturdyShield" then
			v1 = item

			break
		end
	end

	for j, ally in ipairs(bf.allies or {}) do
		ally._sturdyShield, ally._sturdyShieldReady, ally._sturdyShieldFx = nil

		if v1 and ally.side == "ally" and ally.alive and not ally.dying and (ally.hp or 0) > 0 then
			local itemLevelValue = require("src.game.item").levelValue(v1, "shieldMaxHpRatio", v1.shieldMaxHpRatio or {
				0.08,
				0.12,
				0.16
			})
			local maxhp = math.max(0, (tonumber(ally.maxhp) or 0) * itemLevelValue)

			if maxhp > 0 then
				ally._sturdyShield = {
					started = false,
					hp = maxhp,
					max = maxhp,
					t = v1.shieldDuration or 5
				}

				require("src.game.combat").shield_break.register(bf, ally._sturdyShield, "SturdyShield")
				require("src.ui.effects").holy_barrier.receiveSturdyShield(ally)
			end
		end
	end
end

function M.hasShield(ally)
	local sturdyShield = ally and ally._sturdyShield

	return sturdyShield ~= nil and sturdyShield.t > 0 and sturdyShield.hp > 0
end

function M.absorb(ally, a1, opts, a2, a3)
	local v1 = math.max(0, tonumber(a1) or 0)

	if not M.hasShield(ally) or opts and (opts.hpCost or opts.hpLoss or opts.selfDamage) then
		return v1
	end

	local sturdyShield = ally._sturdyShield
	local hp = math.min(v1, sturdyShield.hp)

	sturdyShield.hp = sturdyShield.hp - hp

	if hp > 0 then
		require("src.game.combat").battle_meter.shieldFrom(ally, hp, "item:SturdyShield")

		sturdyShield.started = true
		ally._factionShieldHitT = 0.35

		require("src.ui.effects").holy_barrier.hit(ally, false, true)
	end

	if sturdyShield.hp <= 0 then
		ally._sturdyShield = nil

		require("src.game.combat").shield_break.depleted(a2, ally, sturdyShield, "SturdyShield", hp, a3, opts)
	end

	return v1 - hp
end

function M.update(bf, dt)
	M.removeLegacyBonus(bf)

	for i, ally in ipairs(bf.allies or {}) do
		if bf.mode ~= "battle" or not ally.alive or ally.dying then
			ally._sturdyShield, ally._sturdyShieldReady, ally._sturdyShieldFx = nil
		elseif ally._sturdyShield then
			if ally._sturdyShield.started then
				ally._sturdyShield.t = ally._sturdyShield.t - math.max(0, tonumber(dt) or 0)
			end

			if not M.hasShield(ally) then
				ally._sturdyShield = nil
			end
		end
	end
end

return M
