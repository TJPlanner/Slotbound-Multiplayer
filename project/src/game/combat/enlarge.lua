-- Submodule: src.game.combat.enlarge

return {
	stats = function(a1)
		local enlargeLevels = require("src.data.constants").imprint.definitions.enlarge.levels

		if a1 and a1.level then
			return enlargeLevels[math.max(1, math.min(#enlargeLevels, math.floor(tonumber(a1.level) or 1)))].stats
		end

		return a1 and a1.stats or enlargeLevels[1].stats
	end
}
