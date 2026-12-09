-- Submodule: src.game.combat.overdrive

return {
	boost = function(a1)
		for k, v in pairs(a1 and a1.imprints or {}) do
			if v and v.id == "overdrive" then
				local stats = v.stats

				if v.level then
					local overdriveLevels = require("src.data.constants").imprint.definitions.overdrive.levels

					stats = overdriveLevels[math.max(1, math.min(#overdriveLevels, math.floor(tonumber(v.level) or 1)))].stats
				end

				return tonumber(stats and stats.killDamageBoost) or 1
			end
		end

		return 1
	end
}
