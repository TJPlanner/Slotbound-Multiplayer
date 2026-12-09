-- Submodule: src.game.combat.rockfall

local M = {
	beginBattle = function(a1)
		a1._rockfall = nil

		for i, item in ipairs(a1.ui and a1.ui._itemPurchased or {}) do
			if item.key == "Rockfall" then
				local byId = require("src.game.item").getById("49")

				a1._rockfall = {
					applied = false,
					count = require("src.game.item").levelValue(item, "delayedEnemyCount", byId.delayedEnemyCount),
					duration = byId.spawnDelaySec,
					minimum = byId.minimumEnemyCount
				}

				break
			end
		end
	end,
	applyOpening = function(bf)
		local rockfall = bf._rockfall

		if not rockfall or rockfall.applied or bf.mode ~= "battle" then
			return
		end

		rockfall.applied = true

		local count = 0
		local list = {}

		for i, enemy in ipairs(bf.enemies or {}) do
			if enemy._waveSpawnEnemy and enemy.alive and not enemy.dying and not enemy.isSummon and not enemy.isHusk then
				count = count + 1

				if not enemy.isBoss and not enemy.isFinalBoss and not enemy.finalBoss then
					list[#list + 1] = {
						enemy = enemy,
						index = i
					}
				end
			end
		end

		if count < rockfall.minimum or #list == 0 then
			return
		end

		table.sort(list, function(a, b)
			local v2 = a.enemy.x or 0
			local v3 = b.enemy.x or 0

			if v2 == v3 then
				return a.index < b.index
			end

			return v3 < v2
		end)

		local v1 = {}

		for j = 1, math.min(rockfall.count, #list) do
			v1[list[j].enemy] = true
		end

		rockfall.pending, rockfall.remaining = {}, rockfall.duration

		for k, enemy2 in ipairs(bf.enemies) do
			if v1[enemy2] then
				rockfall.pending[#rockfall.pending + 1] = {
					enemy = enemy2,
					x = enemy2.x,
					y = enemy2.y
				}
			end
		end

		for i2 = #bf.enemies, 1, -1 do
			if v1[bf.enemies[i2]] then
				table.remove(bf.enemies, i2)
			end
		end

		if _G.__slotTriggerItemPanelEffect then
			__slotTriggerItemPanelEffect(bf, "Rockfall", true)
		end
	end,
	hasPending = function(a1)
		local rockfall = a1._rockfall

		return rockfall ~= nil and rockfall.pending ~= nil and #rockfall.pending > 0
	end
}

function M.update(bf, dt)
	if not M.hasPending(bf) or bf.mode ~= "battle" or bf.gameOver or bf._judgementIntroLockActive then
		return
	end

	local rockfall = bf._rockfall

	rockfall.remaining = rockfall.remaining - math.max(0, tonumber(dt) or 0)

	if rockfall.remaining > 1e-09 then
		return
	end

	for i, item in ipairs(rockfall.pending) do
		item.enemy.x, item.enemy.y = item.x, item.y
		bf.enemies[#bf.enemies + 1] = item.enemy
	end

	rockfall.pending = nil
end

return M
