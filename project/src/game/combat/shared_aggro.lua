-- Submodule: src.game.combat.shared_aggro

local M = {
	rule = "deeper",
	MARGIN = 24
}

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and not unit._wastelandPiperCharm and not unit._tricksterCharm
end

function M.attacked(self, unit)
	if not self or not unit or not unit.alive or not not unit.dying or unit._wastelandPiperCharm then
		return false
	end

	self.allyDetectUnlocked = true

	local globalAggroTarget = self.globalAggroTarget

	if globalAggroTarget == unit then
		return true
	end

	if M.rule ~= "every" and isUnitAlive(globalAggroTarget) and not ((tonumber(unit.x) or 0) < (tonumber(globalAggroTarget.x) or 0) - M.MARGIN) then
		return false
	end

	self.globalAggroTarget = unit

	return true
end

return M
