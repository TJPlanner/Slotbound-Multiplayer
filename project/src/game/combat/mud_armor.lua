-- Submodule: src.game.combat.mud_armor

local frontline_armor = require("src.game.combat.frontline_armor")

local M = {}

local function fn1(a1)
	for i, item in ipairs(a1 and a1.ui and a1.ui._itemPurchased or {}) do
		if item.key == "MudArmor" or tostring(item.id) == "68" then
			return item
		end
	end
end

M.owned = fn1

function M.ratio(a1)
	local v1 = fn1(a1)

	if not v1 then
		return 0
	end

	local Item = require("src.game.item")
	local byId = Item.getById("68") or v1

	return math.max(0, math.min(1, tonumber(Item.levelValue(v1, "marshDamageReduction", byId.marshDamageReduction or {
		0.15,
		0.2,
		0.25
	})) or 0))
end

function M.reduction(self, unit, a1, a2)
	if not self or self.mode ~= "battle" or not unit or unit.side ~= "ally" or not unit._stage4MarshActive or unit.alive == false or not not unit.dying then
		return 0
	end

	if not frontline_armor.direct(a1, a2) then
		return 0
	end

	return M.ratio(self)
end

return M
