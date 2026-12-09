-- Submodule: src.game.combat.status_effects

return {
	blindMiss = function(a1, opts)
		if not a1 or (a1.blindT or 0) <= 0 then
			return false
		end

		opts = opts or {}

		return not opts.dot and not opts.burn and not opts.poison and not opts.bleed and not opts.damageOverTime and opts.directDamage ~= false and not opts.resolvedDamage and not opts.combatExperienceReplay and not opts.selfDamage and not opts.hpCost and not opts.hpLoss
	end
}
