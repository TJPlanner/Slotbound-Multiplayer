-- Submodule: src.game.combat.antidote_fruit

local M = {}
local proxy = setmetatable({}, {
	__mode = "k"
})
local s1 = {
	"stingerPoison",
	"poison",
	"gazerAtkDown",
	"battleCryAtkDown",
	"chill",
	"observerSlow",
	"guardThrustSlow",
	"heavyKickSlow",
	"shackleArrowSlow",
	"galeBowSlow",
	"shrinkDebuff"
}

local function isUnitAlive(unit)
	return unit and unit.side == "ally" and unit.alive and not unit.dying and (unit.hp or 0) > 0 and not unit.isDecoyDummy and not unit.isItemEffect and not unit._itemOwner
end

function M.clear(bf)
	for k, v in pairs(proxy) do
		if v.bf == bf then
			proxy[k] = nil
		end
	end
end

function M.bind(bf)
	for i, unit in ipairs(bf.allies or {}) do
		if not isUnitAlive(unit) then
			proxy[unit] = nil
		elseif not proxy[unit] or proxy[unit].bf ~= bf then
			proxy[unit] = {
				bf = bf
			}
		end
	end
end

function M.beginBattle(bf)
	M.clear(bf)
	M.bind(bf)
end

function M.onDebuff(unit, a1)
	if not isUnitAlive(unit) then
		return false
	end

	local v1 = proxy[unit]

	a1 = a1 or v1 and v1.bf

	if not a1 or a1.mode ~= "battle" then
		return false
	end

	local v2

	for i, item in ipairs(a1.ui and a1.ui._itemPurchased or {}) do
		if item.key == "AntidoteFruit" then
			v2 = item

			break
		end
	end

	if not v2 then
		return false
	end

	if not v1 or v1.bf ~= a1 then
		v1 = {
			bf = a1
		}
		proxy[unit] = v1
	end

	local waveTimeAcc = a1._waveTimeAcc or 0

	if waveTimeAcc + 1e-09 < (v1.readyAt or 0) then
		return false
	end

	local v3 = false

	for j, item2 in ipairs(s1) do
		local v4 = unit[item2]

		if type(v4) == "table" and (tonumber(v4.dur) or 0) > 0 then
			require("src.game.unit_abilities").cleansing_wave.cleanseOne(unit, item2)

			v3 = true
		end
	end

	if require("src.game.enemy_skills").starlight_paladin.cleanseCombatStats(unit) then
		v3 = true
	end

	if not v3 then
		return false
	end

	v1.readyAt = waveTimeAcc + require("src.game.item").levelValue(v2, "triggerCooldown", require("src.game.item").getById("59").triggerCooldown)
	unit.poisonHitFlash = nil

	require("src.ui.effects").healing_feedback.cleanse(unit)

	if _G.__slotTriggerItemPanelEffect then
		__slotTriggerItemPanelEffect(a1, "AntidoteFruit", false)
	end

	return true
end

return M
