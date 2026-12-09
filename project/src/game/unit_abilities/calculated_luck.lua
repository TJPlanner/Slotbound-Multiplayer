-- Submodule: src.game.unit_abilities.calculated_luck

local M = {}
local Randomoption = require("src.data.randomoption")

function M.onNudgeComplete(bf, unit)
	if not bf or type(unit) ~= "table" or unit.kind ~= "nudge" and unit.kind ~= "blast" or unit.resolved ~= true or unit._calculatedLuckProcessed then
		return 0
	end

	unit._calculatedLuckProcessed = true

	if type(unit.newRewardWinningLines) ~= "table" or #unit.newRewardWinningLines == 0 then
		return 0
	end

	local count = 0
	local seen = {}

	for i, rosterUnit in ipairs(bf.rosterUnits or {}) do
		if not rosterUnit.isSummon then
			local randomOptions = rosterUnit.randomOptions or rosterUnit.randomOption and {
				rosterUnit.randomOption
			} or {}

			for j, opt in ipairs(randomOptions) do
				if opt and tostring(opt.id) == "23" and not seen[opt] then
					seen[opt] = true
					opt.calculatedLuckStacks = Randomoption.getCalculatedLuckStacks(opt) + 1
					count = count + 1
					rosterUnit.randomOptions = randomOptions
					rosterUnit.randomOption = randomOptions[1]

					local rosterSpawnMeta = bf.rosterSpawnMeta and bf.rosterSpawnMeta[i]

					if rosterSpawnMeta then
						rosterSpawnMeta.randomOptions, rosterSpawnMeta.randomOption = randomOptions, randomOptions[1]
					end
				end
			end
		end
	end

	return count
end

return M
