-- Submodule: src.game.combat.vanguard_drum

local M = {}

local function isUnitAlive(unit)
	return unit and unit.side == "ally" and unit.alive and not unit.dying and (unit.hp or 0) > 0 and not unit.isSummon and not unit.isShadowMinion and not unit.isFireSpirit and not unit.isUndyingSoul and (not unit.sym or not unit.sym:find("ENEMY_", 1, true))
end

function M.beginBattle(bf)
	bf._vanguardDrumUsed = nil

	for i, ally in ipairs(bf.allies or {}) do
		ally._vanguardDrumCharge, ally._vanguardDrumFX = nil
	end
end

function M.onDeath(bf, unit)
	if not bf or bf.mode ~= "battle" or bf._vanguardDrumUsed or not unit or unit.side ~= "enemy" or not ((unit.hp or 1) <= 0) or not unit._waveSpawnEnemy or unit.isSummon or not not unit.noBaseDamage then
		return false
	end

	local v1

	for i, item in ipairs(bf.ui and bf.ui._itemPurchased or {}) do
		if item.key == "VanguardDrum" then
			v1 = item

			break
		end
	end

	if not v1 then
		return false
	end

	local itemLevelValue = require("src.game.item").levelValue(v1, "basicAttackBonus", v1.basicAttackBonus or {
		0.25,
		0.4,
		0.55
	})
	local v2 = (bf._waveTimeAcc or 0) + (v1.buffDuration or 5)

	bf._vanguardDrumUsed = true

	for j, unit2 in ipairs(bf.allies or {}) do
		if isUnitAlive(unit2) then
			unit2._vanguardDrumCharge = {
				bonus = itemLevelValue,
				expires = v2
			}

			require("src.ui.effects").vanguard_drum.spawn(bf, unit2, j)
		end
	end

	if _G.__slotTriggerItemPanelEffect then
		__slotTriggerItemPanelEffect(bf, "VanguardDrum", true)
	end

	require("src.audio.procedural_audio").playVanguardDrum(bf.ui)

	return true
end

function M.consume(self, unit, a1)
	if not self or self.mode ~= "battle" or not isUnitAlive(unit) then
		return 0
	end

	local vanguardDrumCharge = unit._vanguardDrumCharge

	if not vanguardDrumCharge then
		return 0
	end

	unit._vanguardDrumCharge = nil

	if (self._waveTimeAcc or 0) >= vanguardDrumCharge.expires then
		return 0
	end

	return math.max(0, tonumber(a1) or 0) * vanguardDrumCharge.bonus
end

return M
