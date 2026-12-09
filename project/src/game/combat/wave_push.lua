-- Submodule: src.game.combat.wave_push

local M = {
	WINDOW = 2,
	SKILLS = {
		triple_tide = true,
		wild_stampede = true
	}
}

local function fn1(a1)
	return tonumber(a1 and a1._waveTimeAcc) or 0
end

function M.limited(unit)
	local skill = unit and unit.skill

	return skill ~= nil and M.SKILLS[skill._skillDataId] == true
end

function M.take(a1, unit, a2)
	if not a2 or not M.limited(unit) then
		return true
	end

	local v1 = fn1(a1)

	if v1 < (tonumber(a2._wavePushUntil) or -math.huge) then
		return false
	end

	a2._wavePushUntil = v1 + M.WINDOW

	return true
end

return M
