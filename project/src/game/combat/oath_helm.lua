-- Submodule: src.game.combat.oath_helm

local M = {
	active = function(a1)
		return a1 and a1._oathHelmStone ~= nil
	end
}

function M.protect(unit)
	if not M.active(unit) or not unit.alive or not not unit.dying then
		return false
	end

	unit.hp, unit.invuln = 1, true
	unit._factionShieldLastHP, unit._factionForestLastHP = 1, 1

	require("src.game.unit_abilities").guardian_oath.recordHP(unit)

	return true
end

function M.holdPose(unit)
	if not M.protect(unit) then
		return false
	end

	local oathHelmStone = unit._oathHelmStone

	unit.x, unit.y = oathHelmStone.x, oathHelmStone.y
	unit._suppressAttack = true
	unit.hitFlash, unit.hitShake = nil

	require("src.game.bossSkill").holdStonePose(unit, oathHelmStone)

	return true
end

function M.beginBattle(bf)
	bf._oathHelmUsed = false

	for i, ally in ipairs(bf.allies or {}) do
		if ally._oathHelmStone then
			ally.invuln = ally._oathHelmStone.wasInvuln
		end

		ally._oathHelmStone, ally._oathHelmT = nil
	end
end

function M.tryTrigger(self, unit)
	if M.protect(unit) then
		return true
	end

	if not self or self.mode ~= "battle" or self._oathHelmUsed or not unit or unit.side ~= "ally" or not unit.alive or unit.dying or not ((unit.hp or 1) <= 0) then
		return false
	end

	local v1

	for i, item in ipairs(self.ui and self.ui._itemPurchased or {}) do
		if item.key == "OathHelm" then
			v1 = item

			break
		end
	end

	if not v1 then
		return false
	end

	unit._oathHelmStone = {
		riseDuration = 0.18,
		t = 0,
		duration = require("src.game.item").levelValue(v1, "survivalDuration", v1.survivalDuration or {
			1.5,
			2
		}),
		healPct = require("src.game.item").levelValue(v1, "healPct", v1.healPct or {
			0.15,
			0.22
		}),
		x = unit.x,
		y = unit.y,
		wasInvuln = unit.invuln == true and (unit._invulnT or 0) <= 0
	}
	unit._oathHelmT = unit._oathHelmStone.duration
	self._oathHelmUsed = true

	require("src.game.bossSkill").cancelStoneActions(unit)

	unit._kb, unit._posLerp = nil

	M.holdPose(unit)

	if _G.__slotTriggerItemPanelEffect then
		__slotTriggerItemPanelEffect(self, "OathHelm", true)
	end

	return true
end

function M.update(bf, dt)
	if not bf or bf.mode ~= "battle" then
		return
	end

	for i, unit in ipairs(bf.allies or {}) do
		local oathHelmStone = unit._oathHelmStone

		if oathHelmStone then
			if unit.alive and not unit.dying then
				M.holdPose(unit)

				oathHelmStone.t = oathHelmStone.t + math.max(0, dt or 0)
				unit._oathHelmT = math.max(0, oathHelmStone.duration - oathHelmStone.t)

				if oathHelmStone.t >= oathHelmStone.duration then
					unit._oathHelmStone, unit._oathHelmT = nil
					unit.invuln = (unit._invulnT or 0) > 0 or oathHelmStone.wasInvuln or false
					unit._suppressAttack = unit._caveBasiliskPetrified and true or nil

					if unit.anim and not unit._caveBasiliskPetrified then
						unit.anim.name, unit.anim.frame, unit.anim.t = "idle", 1, 0
						unit.anim.reverse = nil
						unit.anim._desynced = true
					end

					local maxhp = math.max(1, unit.maxhp or 1)
					local v1 = oathHelmStone.healPct * require("src.game.combat").faction.healMultiplier(bf, unit)
					local v2 = math.min(maxhp - 1, math.max(1, math.floor(maxhp * v1 + 0.5)))

					unit.hp = 1 + v2

					require("src.game.combat").battle_meter.healed(unit, v2, "OathHelm")
					require("src.game.combat").guardian_golem.share(bf, unit, v2)

					unit._factionShieldLastHP, unit._factionForestLastHP = unit.hp, unit.hp

					require("src.game.unit_abilities").guardian_oath.recordHP(unit)
					require("src.ui.effects").healing_feedback.apply(unit, v2)
					require("src.ui.effects").healing_feedback.healerPlus(bf, unit)
				end
			else
				unit._oathHelmStone, unit._oathHelmT = nil
			end
		end
	end
end

return M
