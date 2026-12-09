-- Submodule: src.game.combat.magnet_boots

local M = {}

local function fn1(bf)
	for i, item in ipairs(bf and bf.ui and bf.ui._itemPurchased or {}) do
		if item.key == "MagnetBoots" or tostring(item.id) == "79" then
			return item
		end
	end
end

M.owned = fn1

function M.multiplier(bf)
	local v1 = fn1(bf)

	if not v1 then
		return 1
	end

	local Item = require("src.game.item")
	local byId = Item.getById("79") or v1
	local v2 = tonumber(Item.levelValue(v1, "knockbackReduction", byId.knockbackReduction or {
		0.4,
		0.6,
		0.8
	})) or 0

	return math.max(0, math.min(1, 1 - v2))
end

function M.update(bf)
	local v1 = M.multiplier(bf)

	for i, ally in ipairs(bf and bf.allies or {}) do
		ally._magnetBoots = v1 < 1 and v1 or nil
	end
end

M.beginBattle = M.update

function M.of(unit)
	if not unit or unit.side == "enemy" then
		return 1
	end

	return tonumber(unit._magnetBoots) or 1
end

function M.landing(unit, a1, a2, a3, a4)
	local v1 = M.of(unit)

	if v1 >= 1 or not tonumber(a1) or not tonumber(a2) or not tonumber(a3) or not tonumber(a4) then
		return a3, a4
	end

	return a1 + (a3 - a1) * v1, a2 + (a4 - a2) * v1
end

return M
