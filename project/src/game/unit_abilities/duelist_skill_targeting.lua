-- Submodule: src.game.unit_abilities.duelist_skill_targeting

local M = {
	CONTACT_PAD = 8,
	DEFAULT_RANGE = 35
}

function M.getRange(self)
	return math.max(1, tonumber(self and self.range) or M.DEFAULT_RANGE)
end

function M.inContact(unit, a1)
	local bodyColX = unit._bodyColX
	local bodyColY = unit._bodyColY
	local bodyColW = unit._bodyColW
	local bodyColH = unit._bodyColH
	local bodyColX2 = a1._bodyColX
	local bodyColY2 = a1._bodyColY
	local bodyColW2 = a1._bodyColW
	local bodyColH2 = a1._bodyColH

	if not bodyColX or not bodyColY or not bodyColW or not bodyColH or not bodyColX2 or not bodyColY2 or not bodyColW2 or not bodyColH2 then
		return false
	end

	if a1.isHusk or a1._venomMawSwallowed or a1.isCrystalGuardWall then
		return false
	end

	local CONTACT_PAD = M.CONTACT_PAD

	return not (bodyColX2 > bodyColX + bodyColW + CONTACT_PAD) and not (bodyColX2 + bodyColW2 < bodyColX - CONTACT_PAD) and not (bodyColY2 > bodyColY + bodyColH + CONTACT_PAD) and not (bodyColY2 + bodyColH2 < bodyColY - CONTACT_PAD)
end

function M.measure(unit, a1, a2)
	if not unit or not a1 then
		return false, math.huge
	end

	local v1 = (unit._attackFacing or unit.facing or 1) >= 0 and 1 or -1
	local v2 = ((tonumber(a1.x) or 0) - (tonumber(unit.x) or 0)) * v1
	local v3 = (tonumber(a1.y) or 0) - (tonumber(unit.y) or 0)
	local distSq = v2 * v2 + v3 * v3
	local awakeningSkillMetric = require("src.game.awakening").skillMetric(unit, a1, distSq)
	local range = M.getRange(a2)
	local v4 = v2 >= -8 and awakeningSkillMetric <= range * range

	if not v4 and M.inContact(unit, a1) then
		v4 = require("src.game.combat").separation.bodyDeltaX(unit, a1) * v1 >= -8
	end

	return v4, awakeningSkillMetric
end

return M
