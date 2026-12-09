-- Submodule: src.game.combat.battle_results

local heavyweight = require("src.game.combat.heavyweight")

local M = {}
local Power = require("src.game.power")

function M.isRosterUnit(unit)
	return heavyweight.isRosterUnit(unit) and not unit.isUndyingSoul and not unit.isFlameSpirit and not unit.isHusk and not unit.isWildBeast and not unit.isMirror and not unit.isWoodenWatchtower and not unit.isSoulSplit and not unit.summonOwner and not unit.cloneOwner and not unit._itemOwner and not unit._waveSpawnEnemy and not unit._tricksterCharm and not unit._tricksterCharmControlled and unit.side ~= "enemy"
end

function M.bestUnit(bf)
	local v1
	local v2 = -1

	for i, unit in ipairs(bf and bf.rosterUnits or {}) do
		if M.isRosterUnit(unit) then
			local stats = unit.stats or {}
			local v3 = Power.powerSimple(stats.hp or 0, stats.atk or 0, stats.aspd or 0)

			if v2 < v3 then
				v1, v2 = unit, v3
			end
		end
	end

	return v1
end

return M
