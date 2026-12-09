-- Submodule: src.game.combat.tense_string

return {
	beginBattle = function(bf)
		local v1 = 0
		local v2 = 1
		local v3 = 1

		for i, item in ipairs(bf.ui and bf.ui._itemPurchased or {}) do
			if item.key == "TenseString" then
				v1 = math.max(v1, require("src.game.item").levelValue(item, "basicAttackDamageBonus", item.basicAttackDamageBonus or {
					0.45,
					0.65
				}))
				v2, v3 = item.attackIntervalMul or 1.3333333333333333, item.projectileVisualScale or 1.15
			end
		end

		for j, ally in ipairs(bf.allies or {}) do
			ally._tenseStringBonus, ally._tenseStringInterval, ally._tenseStringVisualScale = nil

			if v1 > 0 and ally.side == "ally" and ally.alive and not ally.dying and (ally.hp or 0) > 0 and not ally.isSummon and not ally.isShadowMinion and not ally.isUndyingSoul and not ally.isFireSpirit and not ally.isTower and (ally.role == "archer" or ally.role == "mage" or (ally.distance or 0) >= 70) then
				ally._tenseStringBonus, ally._tenseStringInterval, ally._tenseStringVisualScale = v1, v2, v3
			end
		end
	end,
	applyStatPreview = function(unit, target, a1, a2)
		if not unit or not target then
			return
		end

		local tenseStringBonus = target._tenseStringBonus or 0
		local tenseStringInterval = target._tenseStringInterval or 1

		if a1 or a2 then
			tenseStringBonus, tenseStringInterval = 0, 1

			if not target.isSummon and not target.isShadowMinion and not target.isUndyingSoul and not target.isFireSpirit and not target.isTower and (target.role == "archer" or target.role == "mage" or target.sym == "A" or target.sym == "M" or (unit.distance or 0) >= 70) then
				for i, item in ipairs(a1 and a1.ui and a1.ui._itemPurchased or a2 and a2._itemPurchased or {}) do
					if item.key == "TenseString" then
						tenseStringBonus = math.max(tenseStringBonus, require("src.game.item").levelValue(item, "basicAttackDamageBonus", item.basicAttackDamageBonus or {
							0.45,
							0.65
						}))
						tenseStringInterval = item.attackIntervalMul or 1.3333333333333333
					end
				end
			end
		end

		if tenseStringBonus <= 0 then
			return
		end

		unit.atk = (unit.atk or 0) * (1 + tenseStringBonus)
		unit.aspd = (unit.aspd or 0) / math.max(0.01, tenseStringInterval)
		unit.tenseStringActive = true
		unit.aspdDebuffActive = true
	end
}
