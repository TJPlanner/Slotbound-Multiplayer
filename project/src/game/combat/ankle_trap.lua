-- Submodule: src.game.combat.ankle_trap

local M = {
	beginBattle = function(bf)
		for i, enemy in ipairs(bf.enemies or {}) do
			enemy._ankleTrapUsed, enemy._ankleTrapT, enemy._ankleTrapMoving = nil
			enemy._ankleTrapStepX, enemy._ankleTrapStepY = nil
		end
	end,
	isMoving = function(bf, unit)
		if not bf or bf.mode ~= "battle" or not unit or unit.side ~= "enemy" or not unit.alive or unit.dying or not ((unit.hp or 0) > 0) then
			return false
		end

		if (unit._ankleTrapT or 0) > 0 or (unit._gateNetT or 0) > 0 or (unit.bindingT or 0) > 0 or (unit.stunT or 0) > 0 or unit._collisionDrive or unit._collisionDrivePassenger or unit._kb then
			return false
		end

		if (bf.timeStopT or 0) > 0 and not unit.isMirror then
			local v1 = false

			for k, v in pairs(unit.imprints or {}) do
				if v and v.id == "timeless" then
					v1 = true

					break
				end
			end

			if not v1 then
				return false
			end
		end

		if unit._ankleTrapMoving ~= nil then
			return unit._ankleTrapMoving
		end

		return unit.anim and unit.anim.name == "walk" or false
	end
}

function M.onHit(self, a1, unit, a2, opts)
	if not unit or unit.side ~= "ally" or not opts or opts.basicAttack ~= true or opts.dot or opts.battleSkillDamage or not ((a2 or 0) > 0) or not M.isMoving(self, a1) or not not a1._ankleTrapUsed then
		return false
	end

	local v1

	for i, item in ipairs(self.ui and self.ui._itemPurchased or {}) do
		if item.key == "AnkleTrap" then
			v1 = item

			break
		end
	end

	if not v1 then
		return false
	end

	local isBoss = a1.isBoss or a1.isFinalBoss or a1.finalBoss

	a1._ankleTrapT = require("src.game.item").levelValue(v1, "bindDuration", v1.bindDuration or {
		0.8,
		1.2,
		1.6
	}) * (isBoss and 0.5 or 1)
	a1._ankleTrapUsed, a1._ankleTrapMoving = true, false

	if _G.__slotTriggerItemPanelEffect then
		__slotTriggerItemPanelEffect(self, "AnkleTrap", false)
	end

	return true
end

function M.beginStep(self)
	self._ankleTrapStepX, self._ankleTrapStepY = self.x, self.y
end

function M.finishStep(unit, a1)
	local ankleTrapStepX = unit._ankleTrapStepX
	local ankleTrapStepY = unit._ankleTrapStepY

	if ankleTrapStepX == nil or ankleTrapStepY == nil then
		return
	end

	if not ((unit._ankleTrapT or 0) > 0) and not ((unit._gateNetT or 0) > 0) then
		unit._ankleTrapMoving = math.abs((unit.x or ankleTrapStepX) - ankleTrapStepX) > 0.001 or math.abs((unit.y or ankleTrapStepY) - ankleTrapStepY) > 0.001
	else
		unit.x, unit.y = ankleTrapStepX, ankleTrapStepY

		if unit._ankleTrapT then
			unit._ankleTrapT = math.max(0, unit._ankleTrapT - a1)
		end

		if unit._gateNetT then
			unit._gateNetT = math.max(0, unit._gateNetT - a1)
		end

		unit._ankleTrapMoving, unit._walkAnimGraceT = false

		if unit.anim and unit.anim.name == "walk" then
			unit.anim.name = "idle"
		end
	end

	unit._ankleTrapStepX, unit._ankleTrapStepY = nil
end

return M
