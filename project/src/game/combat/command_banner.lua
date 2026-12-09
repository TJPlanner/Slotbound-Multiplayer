-- Submodule: src.game.combat.command_banner

local M = {}

local function isUnitAlive(unit)
	return unit and unit.side == "enemy" and unit.alive and not unit.dying and (unit.hp or 0) > 0 and not unit.isUndyingSoul and not unit._venomMawSwallowed and not unit._tricksterCharm
end

function M.beginBattle(bf)
	bf._commandBanner = nil

	local v1 = 0

	for i, item in ipairs(bf.ui and bf.ui._itemPurchased or {}) do
		if item.key == "CommandBanner" then
			v1 = math.max(v1, require("src.game.item").levelValue(item, "focusDuration", item.focusDuration or {
				2,
				3
			}))
		end
	end

	for j, ally in ipairs(bf.allies or {}) do
		ally._commandBannerParticipant = v1 > 0 and ally.side == "ally" and ally.alive and not ally.dying and (ally.hp or 0) > 0 and not ally.isSummon and not ally.isShadowMinion and not ally.isUndyingSoul and not ally.isFireSpirit and not ally.isTower
	end

	if v1 > 0 then
		local v2 = 6

		bf._commandBanner = {
			readyAt = v2,
			duration = v1,
			interval = v2
		}
	end
end

function M.update(bf)
	local commandBanner = bf._commandBanner

	if not commandBanner or bf.mode ~= "battle" or bf.gameOver or bf._judgementIntroLockActive then
		return
	end

	local waveTimeAcc = bf._waveTimeAcc or 0

	if waveTimeAcc + 1e-09 < commandBanner.readyAt then
		return
	end

	local count = 0

	for i, unit in ipairs(bf.enemies or {}) do
		if isUnitAlive(unit) then
			count = count + 1
		end
	end

	if count < 2 then
		return
	end

	commandBanner.untilTime, commandBanner.readyAt = waveTimeAcc + commandBanner.duration, waveTimeAcc + commandBanner.interval

	if _G.__slotTriggerItemPanelEffect then
		__slotTriggerItemPanelEffect(bf, "CommandBanner", false)
	end
end

function M.select(bf, unit, a1, fn)
	local commandBanner = bf and bf._commandBanner

	if not commandBanner or bf.mode ~= "battle" or bf.gameOver or not commandBanner.untilTime or (bf._waveTimeAcc or 0) >= commandBanner.untilTime or not unit or not unit._commandBannerParticipant or not unit.alive or unit.dying or (unit.hp or 0) <= 0 or unit._suppressAttack or unit._succubusCharm or unit._wastelandPiperCharm then
		return a1
	end

	local v1

	for i, unit2 in ipairs(bf.enemies or {}) do
		if isUnitAlive(unit2) and (not v1 or (unit2.x or 0) < (v1.x or 0)) then
			v1 = unit2
		end
	end

	if v1 and fn(v1) then
		return v1
	end

	return a1
end

return M
