-- Submodule: src.game.combat.necklace_of_unity

local stage6_rift = require("src.game.combat.stage6_rift")

local M = {}
local s1 = {
	A = true,
	W = true,
	M = true,
	D = true,
	S = true,
	H = true
}

function M.engaged(bf, unit, unit2)
	if not unit or not s1[unit.sym] or unit.side ~= "ally" or not unit.alive or unit.dying or not ((unit.hp or 0) > 0) then
		return false
	end

	if unit.isSummon or unit.isClone or unit.isShadowMinion or unit.isFireSpirit or unit.isFlameSpirit or unit.isHusk or unit.isUndyingSoul or unit.isTower or unit.summonOwner or unit.cloneOwner or unit._suppressAttack or unit._succubusCharm or unit._wastelandPiperCharm or unit._oathHelmStone or unit._caveBasiliskPetrified or unit._venomMawSwallowed or unit._venomMawTransition or unit._cosmicPressure or unit._starJudgeScaleAirborne or (unit.stunT or 0) > 0 or (unit.fearT or 0) > 0 or (unit._frostSpikeFreezeT or 0) > 0 then
		return false
	end

	if (unit.pendingTarget or unit.target) ~= unit2 then
		return false
	end

	if not stage6_rift.targetAllowed(bf, unit, unit2) then
		return false
	end

	if unit._bodyColX and unit2._bodyColX and unit._bodyColX <= unit2._bodyColX + (unit2._bodyColW or 0) and unit2._bodyColX <= unit._bodyColX + (unit._bodyColW or 0) and unit._bodyColY <= unit2._bodyColY + (unit2._bodyColH or 0) and unit2._bodyColY <= unit._bodyColY + (unit._bodyColH or 0) then
		return true
	end

	local v1 = unit.x or 0
	local v2 = unit.y or 0
	local v3 = unit2.x or 0
	local v4 = unit2.y or 0

	if bf.entityGroundPoint then
		v1, v2 = bf:entityGroundPoint(unit)
		v3, v4 = bf:entityGroundPoint(unit2)
	end

	local rangeEllipseYScale = math.max(0.1, math.min(1, tonumber(bf.ui and bf.ui.battle and bf.ui.battle.rangeEllipseYScale) or 0.5))
	local v5 = v3 - v1
	local v6 = (v4 - v2) / rangeEllipseYScale
	local distance = math.max(0, tonumber(unit.distance) or 0)

	return v5 * v5 + v6 * v6 <= distance * distance
end

function M.bonus(bf, unit)
	if not bf or bf.mode ~= "battle" or bf.gameOver or not unit or not unit.alive or unit.dying or not ((unit.hp or 0) > 0) then
		return 0, 0
	end

	local v1

	for i, item in ipairs(bf.ui and bf.ui._itemPurchased or {}) do
		if item.key == "NecklaceOfUnity" then
			v1 = item

			break
		end
	end

	if not v1 then
		return 0, 0
	end

	local v2 = {}
	local v3 = 0

	for j, unit2 in ipairs(bf.allies or {}) do
		if not v2[unit2.sym] and M.engaged(bf, unit2, unit) then
			v2[unit2.sym], v3 = true, v3 + 1
		end
	end

	return math.max(0, math.min(3, v3 - 1)) * require("src.game.item").levelValue(v1, "damagePerType", v1.damagePerType or 0.08), v3
end

function M.modifyDamage(bf, unit, damage)
	local bonus = M.bonus(bf, unit)

	return (tonumber(damage) or 0) * (1 + bonus)
end

return M
