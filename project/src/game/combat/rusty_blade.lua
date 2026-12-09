-- Submodule: src.game.combat.rusty_blade

local tunnel = require("src.game.combat.tunnel")

local M = {
	DUR = 3,
	TICK = 1
}

local function fn1(a1)
	for i, item in ipairs(a1 and a1.ui and a1.ui._itemPurchased or {}) do
		if item.key == "RustyBlade" or tostring(item.id) == "61" then
			return item
		end
	end
end

M.owned = fn1

function M.ratio(bf)
	local v1 = fn1(bf)

	if not v1 then
		return 0
	end

	local Item = require("src.game.item")
	local byId = Item.getById("61") or v1

	return tonumber(Item.levelValue(v1, "bleedRatio", byId.bleedRatio or {
		0.2,
		0.3,
		0.4
	})) or 0
end

function M.beginBattle(self)
	self._rustyBladeCut = setmetatable({}, {
		__mode = "k"
	})
end

local function fn2(bf, a1)
	if bf.computePreciseMarkAnchor then
		local v1, v2, v3 = pcall(bf.computePreciseMarkAnchor, bf, a1)

		if v1 and v2 then
			return v2, v3
		end
	end

	return a1.x or 0, a1.y or 0
end

function M.onHit(bf, unit, a1, a2, opts)
	if not bf or bf.mode ~= "battle" or not unit or unit.side ~= "enemy" or not unit.alive or unit.dying or not a1 or not opts or opts.basicAttack ~= true or opts.imprintDamage or opts.battleSkillDamage or opts.skillDamage or opts.dot or opts.itemDamage or opts.fromItem or not ((tonumber(a2) or 0) > 0) then
		return false
	end

	if a1.target ~= nil and a1.target ~= unit then
		return false
	end

	if not tunnel.eligible(a1) then
		return false
	end

	local rustyBladeCut = bf._rustyBladeCut

	if not rustyBladeCut then
		rustyBladeCut = setmetatable({}, {
			__mode = "k"
		})
		bf._rustyBladeCut = rustyBladeCut
	end

	if rustyBladeCut[unit] then
		return false
	end

	local ratio = M.ratio(bf)

	if ratio <= 0 then
		return false
	end

	rustyBladeCut[unit] = true
	unit._rustyBleed = {
		t = 0,
		dmg = math.max(1, math.floor((tonumber(a1.dmg) or 0) * ratio + 0.5)),
		dur = M.DUR,
		tickInterval = M.TICK,
		nextTick = M.TICK,
		source = {
			isItemEffect = true,
			side = "ally",
			itemKey = "RustyBlade",
			_itemOwner = a1
		}
	}

	if _G.Render2 and _G.Render2.addBleedSlashEffect then
		_G.Render2.addBleedSlashEffect(fn2(bf, unit))
	end

	if _G.__slotTriggerItemPanelEffect then
		__slotTriggerItemPanelEffect(bf, "RustyBlade", false)
	end

	return true
end

function M.update(bf, a1, fn)
	if not bf or bf.mode ~= "battle" then
		return
	end

	a1 = math.max(0, tonumber(a1) or 0)

	for i, enemy in ipairs(bf.enemies or {}) do
		local rustyBleed = enemy._rustyBleed

		if rustyBleed then
			if enemy.alive and not enemy.dying and not ((enemy.hp or 0) <= 0) then
				rustyBleed.t = rustyBleed.t + a1

				local tickInterval = math.floor(rustyBleed.dur / rustyBleed.tickInterval + 0.5)
				local tickInterval2 = math.min(tickInterval, math.floor((rustyBleed.t + 1e-06) / rustyBleed.tickInterval))

				while tickInterval2 > (rustyBleed.done or 0) do
					rustyBleed.done = (rustyBleed.done or 0) + 1

					fn(enemy, rustyBleed.dmg, rustyBleed.source, nil, {
						itemDamage = true,
						fromItem = true,
						rustyBlade = true,
						battleSkillDamage = false,
						basicAttack = false,
						dot = true,
						bleed = true
					})

					if _G.Render2 and _G.Render2.addBleedTickEffect then
						_G.Render2.addBleedTickEffect(fn2(bf, enemy))
					end

					enemy.bleedHitFlash = {
						dur = 0.32,
						t = 0
					}
					enemy.hpbarShowT = 2

					if not enemy.alive or (enemy.hp or 0) <= 0 then
						break
					end
				end

				rustyBleed.nextTick = ((rustyBleed.done or 0) + 1) * rustyBleed.tickInterval - rustyBleed.t

				if tickInterval <= (rustyBleed.done or 0) then
					enemy._rustyBleed = nil
				end
			else
				enemy._rustyBleed = nil
			end
		end
	end
end

return M
