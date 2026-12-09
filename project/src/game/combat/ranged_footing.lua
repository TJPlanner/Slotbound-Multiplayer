-- Submodule: src.game.combat.ranged_footing

local M = {
	MARGIN = 6,
	applies = function(a1)
		return require("src.game.projectiles").gunslinger_bullet.isWarlock(a1)
	end
}

function M.canAttack(unit)
	if not M.applies(unit) then
		return true
	end

	return not unit.anim or unit.anim.name ~= "walk"
end

function M.reach(unit, a1)
	if not M.applies(unit) then
		return a1
	end

	if unit._footingHold then
		return math.huge
	end

	if unit.anim and unit.anim.name == "walk" then
		return math.max(1, a1 - M.MARGIN)
	end

	return a1
end

return M
