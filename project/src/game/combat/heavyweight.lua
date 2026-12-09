-- Submodule: src.game.combat.heavyweight

local M = {
	has = function(unit, a1)
		for i, item in ipairs(unit and (unit.randomOptions or unit.randomOption and {
			unit.randomOption
		}) or {}) do
			if tostring(item.id) == a1 then
				return true
			end
		end

		return false
	end,
	isRosterUnit = function(unit)
		local sym = unit and unit.sym

		return unit ~= nil and not unit.isShadowMinion and not unit.isSummon and not unit.isClone and not unit.isFireSpirit and not unit.isTower and not unit.isDecoyDummy and not unit.isGuardianGolem and not unit.isItemEffect and (type(sym) ~= "string" or sym:find("ENEMY_") ~= 1)
	end
}

function M.slotCost(a1)
	if not M.isRosterUnit(a1) then
		return 0
	end

	if M.has(a1, "32") then
		return 2
	end

	if M.has(a1, "14") then
		return 0
	end

	return 1
end

function M.count(a1, a2)
	local total = 0

	for i, item in ipairs(a1 or {}) do
		total = total + (a2 and (M.isRosterUnit(item) and 1 or 0) or M.slotCost(item))
	end

	return total
end

function M.canAcquire(bf, a1)
	if not bf or not M.isRosterUnit(a1) or M.has(a1, "14") or M.has(a1, "32") then
		return false
	end

	local v1 = false

	for i, rosterUnit in ipairs(bf.rosterUnits or {}) do
		if rosterUnit == a1 then
			v1 = true

			break
		end
	end

	if not v1 then
		return false
	end

	local Upgrade = require("src.ui.upgrade")

	return 5 + (Upgrade.getMaxUnitBonus and Upgrade.getMaxUnitBonus() or 0) >= M.count(bf.rosterUnits) + 2 - M.slotCost(a1)
end

function M.choiceAllowed(bf, a1, unit)
	local randomOption = unit and unit.randomOption

	if not randomOption then
		return true
	end

	if tostring(randomOption.id) == "32" then
		return M.canAcquire(bf, a1)
	end

	if tostring(randomOption.id) == "14" then
		return not M.has(a1, "32")
	end

	return true
end

return M
