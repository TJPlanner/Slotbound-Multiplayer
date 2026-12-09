-- Submodule: src.game.combat.hunting_mask

return {
	beginBattle = function(bf)
		bf._huntingMask = nil

		local v1

		for i, item in ipairs(bf.ui and bf.ui._itemPurchased or {}) do
			if item.key == "HuntingMask" then
				v1 = item

				break
			end
		end

		if not v1 then
			return
		end

		local owner

		for j, ally in ipairs(bf.allies or {}) do
			if ally.alive and not ally.dying and ally.side == "ally" and not ally.isSummon and not ally.isClone and not ally.isUndyingSoul and not ally.isShadowMinion and not ally.isFireSpirit and not ally.isTower and not ally.isDecoyDummy and (not owner or (ally.dmg or 0) > (owner.dmg or 0)) then
				owner = ally
			end
		end

		if owner then
			bf._huntingMask = {
				owner = owner,
				bonus = require("src.game.item").levelValue(v1, "damageBonus", require("src.game.item").getById("53").damageBonus)
			}

			if _G.__slotTriggerItemPanelEffect then
				__slotTriggerItemPanelEffect(bf, "HuntingMask", false)
			end
		end
	end,
	select = function(a1, unit, a2, fn, distFn, distFn2)
		local huntingMask = a1._huntingMask

		if not huntingMask or huntingMask.owner ~= unit then
			return
		end

		local v1
		local v2

		if unit.alive and not unit.dying then
			local distance = math.max(0, unit.distance or 50)

			for i, item in ipairs(a2 or {}) do
				if fn(item, unit, a1) then
					local v3 = distFn(unit, item)
					local v4

					if distFn2 then
						v4 = distFn2(item, v3)
					else
						v4 = v3 <= distance * distance
					end

					if v4 and (not v1 or (item.maxhp or 0) > (v1.maxhp or 0) or (item.maxhp or 0) == (v1.maxhp or 0) and v3 < v2) then
						v1, v2 = item, v3
					end
				end
			end
		end

		huntingMask.target = v1

		return v1, v2 and math.sqrt(v2) or math.huge
	end,
	damage = function(a1, a2, a3, a4, opts)
		local huntingMask = a1._huntingMask

		if a1.mode ~= "battle" or not huntingMask or a4 ~= huntingMask.owner or a2 ~= huntingMask.target or opts and (opts.itemDamage or opts.fromItem) or a4 and a4.isItemEffect then
			return a3
		end

		return a3 * (1 + (huntingMask.bonus or require("src.game.item").getById("53").damageBonus))
	end
}
