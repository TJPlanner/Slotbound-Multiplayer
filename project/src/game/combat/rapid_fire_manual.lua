-- Submodule: src.game.combat.rapid_fire_manual

local M = {}

local function isUnitAlive(unit)
	return unit and unit.sym == "A" and unit.side == "ally" and unit.alive and not unit.dying and (unit.hp or 0) > 0 and not unit.isSummon and not unit.isClone and not unit.isShadowMinion and not unit.isUndyingSoul and not unit.isItemEffect and not unit.summonOwner and not unit.cloneOwner
end

local function fn1(unit)
	return unit._twinBoltReady or unit._tripleShotReady or unit._precisionShotReady or unit._headshotReady or unit.skill and unit.skill.ready
end

function M.clear(bf)
	bf._rapidFireManual = nil
end

function M.beginBattle(bf)
	M.clear(bf)

	for i, item in ipairs(bf.ui and bf.ui._itemPurchased or {}) do
		if item.key == "RapidFireManual" then
			local byId = require("src.game.item").getById("38")
			local v1 = {
				members = {},
				bonus = require("src.game.item").levelValue(item, "attackSpeedBonus", byId.attackSpeedBonus),
				burst = byId.burstDuration,
				reload = byId.reloadDuration
			}

			bf._rapidFireManual = v1

			for j, unit in ipairs(bf.allies or {}) do
				if isUnitAlive(unit) then
					v1.members[unit] = {}
				end
			end

			return
		end
	end
end

function M.state(self, unit)
	local v1 = self and self.mode == "battle" and self._rapidFireManual
	local members = v1 and v1.members[unit]

	if not members or not isUnitAlive(unit) then
		return
	end

	if members.startedAt == nil then
		return members, "ready", v1.burst
	end

	local v2 = (math.max(0, (self._waveTimeAcc or 0) - members.startedAt) + 1e-08) % (v1.burst + v1.reload)

	if v2 < v1.burst then
		return members, "burst", v1.burst - v2
	end

	return members, "reload", v1.burst + v1.reload - v2
end

function M.canStart(a1, unit)
	local v1, v2 = M.state(a1, unit)

	return v2 ~= "reload" or not not fn1(unit)
end

function M.startAttack(self, unit)
	local state = M.state(self, unit)

	if not state then
		return
	end

	state.basicMotion = not fn1(unit)

	if not state.basicMotion then
		return
	end

	state.lastBasicAttackAt = self._waveTimeAcc or 0

	if state.startedAt == nil then
		state.startedAt = state.lastBasicAttackAt

		if _G.__slotTriggerItemPanelEffect then
			__slotTriggerItemPanelEffect(self, "RapidFireManual", true)
		end
	end
end

function M.bonus(self, unit)
	local v1, v2 = M.state(self, unit)

	return v2 == "burst" and self._rapidFireManual.bonus or 0
end

function M.attackBonus(a1, unit)
	local state = M.state(a1, unit)

	if not state or not state.basicMotion or fn1(unit) or unit._casting or unit._forceAnim or unit.skill and (unit.skill.state == "active" or unit.skill.state == "casting" or unit.skill.state == "precast") then
		return 0
	end

	return M.bonus(a1, unit)
end

function M.animationMultiplier(a1, unit)
	local name = unit.anim and unit.anim.name

	if name ~= "attack" and name ~= "attack2" and name ~= "throw" and name ~= "reload" then
		return 1
	end

	return 1 + M.attackBonus(a1, unit)
end

function M.applyStatPreview(unit, unit2, a1)
	local bonus = M.bonus(a1, unit2)

	if bonus > 0 then
		unit.aspd = (unit.aspd or 0) * (1 + bonus)
		unit.aspdBuffActive = true
	end
end

return M
