-- Submodule: src.game.combat.execute

local area_first_hit = require("src.game.combat.area_first_hit")

local M = {
	params = function(a1)
		if not a1 or a1.isUndyingSoul then
			return
		end

		for k, v in pairs(a1.imprints or {}) do
			if v and v.id == "execute" then
				local stats = v.stats

				if v.level then
					local executeLevels = require("src.data.constants").imprint.definitions.execute.levels

					stats = executeLevels[math.max(1, math.min(#executeLevels, math.floor(tonumber(v.level) or 1)))].stats
				end

				return tonumber(stats and stats.threshold) or 0.1, tonumber(stats and stats.icd) or 1.5
			end
		end
	end
}

function M.damage(self, a1, target, a2, opts, a3, a4)
	opts = opts or {}

	if not self or not a1 or not target or not target.alive or target.dying or target.isBoss or not ((tonumber(target.hp) or 0) > 0) or not ((tonumber(target.maxhp) or 0) > 0) or not ((tonumber(a2) or 0) > 0) or opts.basicAttack ~= true or a3 or a4 or opts.battleSkillDamage or opts.skillDamage or opts.skillAttack or opts.imprintDamage or area_first_hit.blocks(self, a1, target, opts, "execute") or opts.indirect or opts.dot or opts.damageOverTime or opts.burn or opts.poison or opts.bleed or opts.itemDamage or opts.fromItem or opts.reflected or opts.reflection or opts.combatExperienceReplay or a1._inChainProcess or a1._inTransferProcess or a1._inAnnihilationProcess then
		return 0
	end

	local projectile = opts.projectile

	if projectile and projectile.pierce and projectile.pierce._primaryHitDone then
		return 0
	end

	local params = M.params(a1)

	if not params then
		return 0
	end

	local waveTimeAcc = tonumber(self._waveTimeAcc) or 0
	local executeWave = self._executeWave or self

	if a1._executeWave == executeWave and waveTimeAcc + 1e-09 < (a1._executeReadyAt or 0) then
		return 0
	end

	if params < target.hp / target.maxhp then
		return 0
	end

	return target.hp
end

function M.onSuccess(self, a1)
	local v1, v2 = M.params(a1)

	a1._executeWave = self._executeWave or self
	a1._executeReadyAt = (tonumber(self._waveTimeAcc) or 0) + (v2 or 1.5)
end

return M
