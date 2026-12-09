-- Submodule: src.game.combat.reapers_hourglass

local M = {
	RATIO = 0.3,
	ICD = 8
}

local function fn1(a1)
	for i, item in ipairs(a1 and a1.ui and a1.ui._itemPurchased or {}) do
		if item.key == "ReapersHourglass" or tostring(item.id) == "28" then
			return item
		end
	end
end

M.owned = fn1

function M.ratio(a1)
	local v1 = fn1(a1)

	if not v1 then
		return nil
	end

	local Item = require("src.game.item")
	local byId = Item.getById("28") or v1

	return tonumber(Item.levelValue(v1, "refundRatio", byId.refundRatio or M.RATIO)) or M.RATIO
end

function M.beginBattle(bf)
	for i, ally in ipairs(bf.allies or {}) do
		ally._hourglassAt = nil
	end
end

function M.refund(self, a1, skill, a2)
	local ratio = M.ratio(self)

	if not ratio or not a1 or not skill or self.mode ~= "battle" then
		return 0
	end

	local waveTimeAcc = tonumber(self._waveTimeAcc) or 0
	local hourglassAt = a1._hourglassAt

	if hourglassAt and hourglassAt <= waveTimeAcc and waveTimeAcc - hourglassAt < M.ICD - 1e-09 then
		return 0
	end

	local cd = math.max(0, tonumber(skill.cd) or 0)

	if cd <= 0 then
		return 0
	end

	local v1 = cd * ratio
	local cdT = tonumber(skill.cdT) or 0

	if cdT < cd then
		v1 = math.min(v1, cd - cdT)
		skill.cdT = cdT + v1

		if a2 then
			a2.hourglassDirect = v1
		end
	elseif a2 then
		a2.hourglassPending = v1
	else
		return 0
	end

	require("src.game.awakening").externalCooldown(a1, v1)

	a1._hourglassAt = waveTimeAcc
	a1.hpbarShowT = math.max(a1.hpbarShowT or 0, 1.2)

	if _G.__slotTriggerItemPanelEffect then
		__slotTriggerItemPanelEffect(self, "ReapersHourglass", false)
	end

	return v1
end

return M
