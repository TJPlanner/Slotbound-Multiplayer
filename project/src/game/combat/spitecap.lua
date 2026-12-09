-- Submodule: src.game.combat.spitecap

local M = {}
local proxy = setmetatable({}, {
	__mode = "k"
})

local function isUnitAlive(unit)
	return unit and unit.side == "ally" and unit.alive and not unit.dying and (unit.hp or 0) > 0 and not unit.isDecoyDummy and not unit.isItemEffect and not unit._itemOwner
end

local function fn1(a1)
	for i, item in ipairs(a1.ui and a1.ui._itemPurchased or {}) do
		if item.key == "Spitecap" then
			return item
		end
	end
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

function M.onDebuff(unit, a1, a2)
	if not isUnitAlive(unit) or not require("src.game.unit_abilities").debuffs.isActive(unit, a2) then
		return false
	end

	local v1 = proxy[unit]

	a1 = a1 or v1 and v1.bf

	if not a1 or a1.mode ~= "battle" then
		return false
	end

	if not v1 or v1.bf ~= a1 then
		v1 = {
			bf = a1
		}
		proxy[unit] = v1
	end

	local v2 = fn1(a1)

	if not v2 then
		v1.bonus = nil

		return false
	end

	local waveTimeAcc = a1._waveTimeAcc or 0

	if waveTimeAcc + 1e-09 < (v1.readyAt or 0) then
		return false
	end

	local byId = require("src.game.item").getById("56")

	v1.bonus = require("src.game.item").levelValue(v2, "basicAttackBonus", byId.basicAttackBonus)
	v1.readyAt = waveTimeAcc + byId.triggerCooldown

	if _G.__slotTriggerItemPanelEffect then
		__slotTriggerItemPanelEffect(a1, "Spitecap", false)
	end

	return true
end

function M.consume(self, unit, a1)
	local v1 = proxy[unit]

	if not v1 or v1.bf ~= self or self.mode ~= "battle" or not isUnitAlive(unit) then
		return 0
	end

	local bonus = v1.bonus

	v1.bonus = nil

	if not bonus or not fn1(self) then
		return 0
	end

	return math.max(0, tonumber(a1) or 0) * bonus
end

return M
