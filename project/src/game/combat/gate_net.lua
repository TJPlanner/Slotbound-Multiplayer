-- Submodule: src.game.combat.gate_net

local M = {
	clear = function(bf)
		bf._gateNet = nil

		for i, enemy in ipairs(bf.enemies or {}) do
			enemy._gateNetT = nil
		end
	end
}

function M.beginBattle(self)
	M.clear(self)

	for i, item in ipairs(self.ui and self.ui._itemPurchased or {}) do
		if item.key == "GateNet" then
			local byId = require("src.game.item").getById("GateNet")

			self._gateNet = {
				cooldown = 0,
				used = 0,
				targets = require("src.game.item").levelValue(item, "bindTargets", byId.bindTargets),
				duration = byId.bindDuration,
				bossDuration = byId.bossBindDuration,
				maxActivations = byId.maxActivations,
				interval = byId.triggerCooldown,
				range = byId.triggerDistanceFraction
			}

			return
		end
	end
end

function M.update(bf, dt)
	local gateNet = bf._gateNet

	if bf.mode ~= "battle" or not bf.area or not gateNet or dt <= 0 then
		return
	end

	gateNet.cooldown = math.max(0, gateNet.cooldown - dt)

	if gateNet.used >= gateNet.maxActivations or gateNet.cooldown > 1e-07 then
		return
	end

	local v1 = bf.area.x or 0
	local v2 = v1 + (bf.area.w or 0) * gateNet.range
	local list = {}

	for i, enemy in ipairs(bf.enemies or {}) do
		if enemy.alive and not enemy.dying and (enemy.hp or 0) - math.max(0, enemy._storedDamage or 0) > 0 and not enemy._tricksterCharm and enemy.x and v1 <= enemy.x and v2 >= enemy.x then
			list[#list + 1] = {
				unit = enemy,
				index = i
			}
		end
	end

	table.sort(list, function(a, b)
		if a.unit.x == b.unit.x then
			return a.index < b.index
		end

		return a.unit.x < b.unit.x
	end)

	if #list == 0 then
		return
	end

	for j = 1, math.min(gateNet.targets, #list) do
		local unit = list[j].unit
		local bossDuration = (unit.isBoss or unit.isFinalBoss or unit.finalBoss) and gateNet.bossDuration or gateNet.duration

		unit._gateNetT = math.max(unit._gateNetT or 0, bossDuration)
	end

	gateNet.used = gateNet.used + 1
	gateNet.cooldown = gateNet.interval

	if _G.__slotTriggerItemPanelEffect then
		__slotTriggerItemPanelEffect(bf, "GateNet", false)
	end
end

return M
