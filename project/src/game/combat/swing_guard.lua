-- Submodule: src.game.combat.swing_guard

local M = {}
local s1 = {
	"_pendingTwinBolt",
	"_pendingTripleShot",
	"_pendingPrecisionShot",
	"_pendingHeadshot"
}

function M.shotStaged(unit)
	local anim = unit and unit.anim

	if not anim or anim.name ~= "attack" then
		return false
	end

	for i = 1, #s1 do
		if unit[s1[i]] then
			return true
		end
	end

	return false
end

function M.hitStaged(unit)
	local name = unit and unit.anim and unit.anim.name

	if type(name) ~= "string" or name:sub(1, 6) ~= "attack" then
		return false
	end

	local PENDINGHITS = require("src.game.awakening").PENDING_HITS

	for i = 1, #PENDINGHITS do
		if type(unit[PENDINGHITS[i]]) == "table" then
			return true
		end
	end

	return false
end

return M
