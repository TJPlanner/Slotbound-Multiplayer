-- Submodule: src.game.combat.scatter_scope

local predatory_instinct = require("src.game.combat.predatory_instinct")

return {
	beginBattle = function(bf)
		for i, ally in ipairs(bf.allies or {}) do
			ally._scatterScope = nil
		end
	end,
	select = function(bf, a1, a2, fn, a3, a4)
		local v1

		for i, item in ipairs(bf.ui and bf.ui._itemPurchased or {}) do
			if item.key == "ScatterScope" then
				v1 = item

				break
			end
		end

		if not v1 or bf.mode ~= "battle" then
			return a3 or a2, 0
		end

		local list = {}

		for j, enemy in ipairs(bf.enemies or {}) do
			if fn(enemy) then
				list[#list + 1] = enemy
			end
		end

		if #list == 0 then
			return a2, 0
		end

		local scatterScope = a1._scatterScope or {
			visited = {}
		}

		a1._scatterScope = scatterScope

		local v2 = {}

		for k, item2 in ipairs(list) do
			v2[item2] = scatterScope.visited[item2]
		end

		scatterScope.visited = v2

		local v3

		for i2, item3 in ipairs(list) do
			if not v2[item3] and item3 ~= scatterScope.last then
				v3 = v3 or item3

				if item3 == a2 then
					v3 = item3

					break
				end
			end
		end

		if not v3 then
			scatterScope.visited = {}

			for i3, item4 in ipairs(list) do
				if item4 ~= scatterScope.last then
					v3 = item4

					break
				end
			end
		end

		v3 = v3 or list[1]
		v3 = predatory_instinct.has(a1) and predatory_instinct.choose(a1, list, scatterScope, a4) or v3

		if a3 and fn(a3) then
			v3 = a3
		end

		local v4 = #list > 1 and scatterScope.last ~= nil and v3 ~= scatterScope.last

		scatterScope.last, scatterScope.visited[v3] = v3, true

		local v5 = v4 and require("src.game.item").levelValue(v1, "damageBonus", v1.damageBonus or {
			0.15,
			0.25
		}) or 0

		if v5 > 0 and _G.__slotTriggerItemPanelEffect then
			__slotTriggerItemPanelEffect(bf, "ScatterScope", false)
		end

		return v3, v5
	end
}
