-- Submodule: src.game.combat.slow_effects

local M = {}
local s1 = {
	{
		"chill",
		0.25
	},
	{
		"heavyKickSlow",
		0.3
	},
	{
		"shackleArrowSlow",
		0.35
	},
	{
		"galeBowSlow",
		0.25
	}
}
local s2 = {
	{
		"chill",
		0.25
	},
	{
		"guardThrustSlow",
		0.15
	},
	{
		"observerSlow",
		0.2
	}
}

local function fn1(unit, a1)
	local v1 = 0

	for i, item in ipairs(a1) do
		local v2 = unit and unit[item[1]]

		if v2 and (tonumber(v2.dur) or 0) > 0 then
			v1 = math.max(v1, math.max(0, math.min(0.95, tonumber(v2.slowFrac) or item[2])))
		end
	end

	return 1 - v1
end

function M.movementMultiplier(unit)
	local v1 = fn1(unit, s1)

	if v1 < 1 and unit and unit.side == "ally" then
		local awakeningSlowRelief = require("src.game.awakening").slowRelief(unit)

		if awakeningSlowRelief > 0 then
			v1 = 1 - (1 - v1) * (1 - awakeningSlowRelief)
		end
	end

	return v1
end

function M.attackMultiplier(unit)
	local v1 = fn1(unit, s2)

	if unit and unit.shrinkDebuff and (tonumber(unit.shrinkDebuff.dur) or 0) > 0 then
		v1 = math.min(v1, require("src.game.unit_abilities").shrink_imprint.getAttackSpeedMultiplier(unit))
	end

	return v1
end

function M.apply(a1, a2, a3, a4)
	local v1 = a1[a2]
	local v2 = v1 and (tonumber(v1.dur) or 0) > 0 and (tonumber(v1.slowFrac) or 0) or 0

	a1[a2] = {
		slowFrac = math.max(v2, math.max(0, math.min(0.95, tonumber(a3) or 0))),
		dur = math.max(0, tonumber(a4) or 0)
	}

	return a1[a2]
end

return M
