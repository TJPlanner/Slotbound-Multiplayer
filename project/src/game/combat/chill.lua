-- Submodule: src.game.combat.chill

local slow_effects = require("src.game.combat.slow_effects")

local M = {
	params = function(a1, a2)
		if not a1 or a1.isUndyingSoul then
			return
		end

		local v1

		for k, v in pairs(a1.imprints or {}) do
			if v and v.id == "chill" then
				local stats = v.stats

				if v.level then
					local chillLevels = require("src.data.constants").imprint.definitions.chill.levels

					stats = chillLevels[math.max(1, math.min(#chillLevels, math.floor(tonumber(v.level) or 1)))].stats
				end

				local slowFrac = tonumber(stats and stats.slowFrac) or 0.25

				if a2 and a2.isBoss then
					slowFrac = tonumber(stats and stats.bossSlowFrac) or slowFrac * 0.5
				end

				v1 = math.max(v1 or 0, slowFrac)
			end
		end

		return v1, 2
	end
}

function M.apply(a1, unit)
	if not unit or not unit.alive or unit.dying or not ((tonumber(unit.hp) or 0) > 0) then
		return false
	end

	local v1, v2 = M.params(a1, unit)

	if not v1 then
		return false
	end

	slow_effects.apply(unit, "chill", v1, v2)

	return true
end

return M
