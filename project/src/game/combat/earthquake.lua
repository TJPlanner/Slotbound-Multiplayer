-- Submodule: src.game.combat.earthquake

local area_first_hit = require("src.game.combat.area_first_hit")

local M = {
	params = function(a1)
		if not a1 or a1.isUndyingSoul then
			return
		end

		for k, v in pairs(a1.imprints or {}) do
			if v and v.id == "earthquake" then
				local stats = v.stats

				if v.level then
					local earthquakeLevels = require("src.data.constants").imprint.definitions.earthquake.levels

					stats = earthquakeLevels[math.max(1, math.min(#earthquakeLevels, math.floor(tonumber(v.level) or 1)))].stats
				end

				stats = stats or {}

				return tonumber(stats.damageMult) or 1.5, 0.12, tonumber(stats.icd) or 7, tonumber(stats.stunDur) or 0.8
			end
		end
	end
}

function M.onHit(self, unit, target, a1, opts, a2, a3)
	opts = opts or {}

	if not self or not unit or not unit.alive or unit.dying or not target or not target.alive or target.dying or not ((tonumber(target.hp) or 0) > 0) or not ((tonumber(a1) or 0) > 0) or opts.basicAttack ~= true or a2 or a3 or opts.battleSkillDamage or opts.skillDamage or opts.skillAttack or opts.imprintDamage or area_first_hit.blocks(self, unit, target, opts, "earthquake") or opts.indirect or opts.dot or opts.damageOverTime or opts.burn or opts.poison or opts.bleed or opts.itemDamage or opts.fromItem or opts.reflected or opts.reflection or opts.combatExperienceReplay or unit._inChainProcess or unit._inTransferProcess or unit._inAnnihilationProcess then
		return
	end

	local projectile = opts.projectile

	if projectile and projectile.pierce and projectile.pierce._primaryHitDone then
		return
	end

	local v1, v2, v3, v4 = M.params(unit)

	if not v1 then
		return
	end

	local waveTimeAcc = tonumber(self._waveTimeAcc) or 0
	local earthquakeWave = self._earthquakeWave or self

	if unit._earthquakeWave == earthquakeWave and waveTimeAcc + 1e-09 < (unit._earthquakeReadyAt or 0) then
		return
	end

	if v2 <= love.math.random() then
		return
	end

	unit._earthquakeWave, unit._earthquakeReadyAt = earthquakeWave, waveTimeAcc + v3

	return v1, v4
end

function M.stunDuration(self, a1, a2)
	return ((tonumber(a1) or 0) + (tonumber(a2) or 0)) * (self and self.isBoss and 0.5 or 1)
end

return M
