-- Submodule: src.game.combat.lifesteal

local M = {
	rate = function(a1)
		local stats = a1 and a1.stats

		if a1 and a1.level then
			local definitionsLifesteal = require("src.data.constants").imprint.definitions.lifesteal
			local level = math.max(1, math.min(#definitionsLifesteal.levels, math.floor(tonumber(a1.level) or 1)))

			stats = definitionsLifesteal.levels[level].stats
		end

		return math.max(0, tonumber(stats and stats.stealFrac) or 0)
	end
}

function M.healAmount(self, a1, a2, opts, a3, a4)
	opts = opts or {}

	local projectile = opts.projectile
	local v1 = a3 or a4 or opts.basicAttack ~= true or opts.imprintDamage or opts.area_damage or opts.areaDamage or opts.aoe or opts.explosion or self and (self._inChainProcess or self._inTransferProcess or self._inAnnihilationProcess) or projectile and projectile.pierce and projectile.pierce._primaryHitDone
	local randomOptionBattleFervorMul = math.max(0, tonumber(a2) or 0) / math.max(1, tonumber(self and self._randomOptionBattleFervorMul) or 1)

	return math.floor(randomOptionBattleFervorMul * M.rate(a1) * (v1 and 0.3333333333333333 or 1) + 0.5)
end

return M
