-- Submodule: src.game.combat.blast_shield

local M = {}

local function fn1(a1)
	for i, item in ipairs(a1 and a1.ui and a1.ui._itemPurchased or {}) do
		if item.key == "BlastShield" or tostring(item.id) == "78" then
			return item
		end
	end
end

M.owned = fn1

function M.multipliers(a1)
	local v1 = fn1(a1)

	if not v1 then
		return 1, 1
	end

	local Item = require("src.game.item")
	local byId = Item.getById("78") or v1
	local v2 = tonumber(Item.levelValue(v1, "allyCut", byId.allyCut or 0.25)) or 0
	local v3 = tonumber(Item.levelValue(v1, "enemyBonus", byId.enemyBonus or 0.25)) or 0

	return math.max(0, 1 - v2), 1 + math.max(0, v3)
end

function M.tag(a1, a2)
	if a2 then
		a2.allyMul, a2.enemyMul = M.multipliers(a1)
	end

	return a2
end

return M
