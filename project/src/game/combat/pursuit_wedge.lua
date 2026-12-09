-- Submodule: src.game.combat.pursuit_wedge

local decoy_dummy = require("src.game.combat.decoy_dummy")

local M = {
	isPassThrough = function(unit)
		return unit and (unit.passThrough == true or unit.kind == "Eye Bat" or unit.kind == "눈알박쥐" or unit.kind == "눈알박쥐 (Eye Bat)" or unit.skin == "Eye Bat") or false
	end
}

function M.eligible(self, unit)
	if not self or self.mode ~= "battle" or not unit or unit.side ~= "enemy" or not unit.alive or unit.dying or not ((unit.hp or 0) - math.max(0, unit._storedDamage or 0) > 0) or not M.isPassThrough(unit) then
		return false
	end

	if unit.target and unit.target.alive and not unit.target.dying then
		return false
	end

	if unit._tricksterCharm or unit._kb or unit._posLerp or (unit.speed or 0) <= 0 or (unit.stunT or 0) > 0 or (unit.bindingT or 0) > 0 or (unit.fearT or 0) > 0 or (unit._ankleTrapT or 0) > 0 or (unit._gateNetT or 0) > 0 then
		return false
	end

	return not decoy_dummy.target(self, unit)
end

function M.bonus(self, unit)
	if not unit or not unit.alive or unit.dying or unit.side ~= "ally" or unit.target ~= unit._pursuitWedgeSelection or not M.eligible(self, unit._pursuitWedgeTarget) then
		return 0
	end

	for i, item in ipairs(self.ui and self.ui._itemPurchased or {}) do
		if item.key == "PursuitWedge" then
			return require("src.game.item").levelValue(item, "attackSpeedBonus", require("src.game.item").getById("55").attackSpeedBonus)
		end
	end

	return 0
end

function M.reset(self)
	self._pursuitWedgeTarget, self._pursuitWedgeSelection = nil
end

function M.advance(a1, unit, a2, a3)
	unit._pursuitWedgeTarget, unit._pursuitWedgeSelection = a2, unit.target

	local bonus = M.bonus(a1, unit)

	if bonus > 0 and a3 > 0 then
		unit.coolTicks = math.max(0, (unit.coolTicks or 0) - a3 * bonus)
	end
end

function M.applyStatPreview(unit, unit2, a1)
	local bonus = M.bonus(a1, unit2)

	if bonus > 0 then
		unit.aspd = (unit.aspd or 0) * (1 + bonus)
		unit.aspdBuffActive = true
		unit.pursuitWedgeActive = true
	end
end

return M
