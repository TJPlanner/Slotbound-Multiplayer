-- Submodule: src.game.unit_abilities.fallen_wings

local M = {
	OUT = 0.6,
	ASPD = 0.4,
	BURST = 0.9,
	HALF = 0.5,
	IN = 0.7
}
local s1 = {
	["천사 (Angel)"] = true,
	Angel = true,
	천사 = true
}

function M.matches(unit)
	return type(unit) == "table" and unit.side ~= "enemy" and (tonumber(unit.rank or unit.star) or 1) == 1 and (s1[unit.subclass] or s1[unit.subclassKey] or s1[unit.subclassName]) == true
end

function M.update(a1, unit, a2)
	if not M.matches(unit) then
		if rawget(unit, "_fallenWings") or rawget(unit, "_fallenWingsASPD") then
			unit._fallenWings, unit._fallenWingsASPD = nil
		end

		return
	end

	local maxhp = tonumber(unit.maxhp) or 0
	local v1 = maxhp > 0 and (tonumber(unit.hp) or 0) <= maxhp * M.HALF
	local fallenWings = unit._fallenWings

	if not fallenWings then
		fallenWings = {
			k = 0
		}
		unit._fallenWings = fallenWings
	end

	if v1 and not fallenWings.on then
		fallenWings.burstT = 0
	end

	fallenWings.on = v1
	unit._fallenWingsASPD = v1 and M.ASPD or nil
	fallenWings.k = math.max(0, math.min(1, fallenWings.k + (v1 and a2 / M.IN or -a2 / M.OUT)))

	if fallenWings.burstT then
		fallenWings.burstT = fallenWings.burstT + a2

		if fallenWings.burstT > M.BURST then
			fallenWings.burstT = nil
		end
	end
end

return M
