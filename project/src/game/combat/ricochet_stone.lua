-- Submodule: src.game.combat.ricochet_stone

local stage6_rift = require("src.game.combat.stage6_rift")

local M = {
	COOLDOWN = 1.5,
	RADIUS = 70,
	SPEED = 200
}

local function fn1(bf)
	for i, item in ipairs(bf and bf.ui and bf.ui._itemPurchased or {}) do
		if item.key == "RicochetStone" or tostring(item.id) == "17" then
			return item
		end
	end
end

M.owned = fn1

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and (tonumber(unit.hp) or 0) - math.max(0, tonumber(unit._storedDamage) or 0) > 0
end

local function fn2(bf, enemy)
	if bf.entityMarshFootPoint then
		local allySize32 = tonumber(bf.ui and bf.ui.battle and bf.ui.battle.allySize32) or 32

		return bf:entityMarshFootPoint(enemy, allySize32)
	end

	return tonumber(enemy.x) or 0, tonumber(enemy.y) or 0
end

local function fn3(bf, target)
	if target.colX and target.colY and target.colW and target.colH then
		return target.colX + target.colW * 0.5, target.colY + target.colH * 0.5
	end

	return tonumber(target.x) or 0, tonumber(target.y) or 0
end

M.bodyPoint = fn3

function M.beginBattle(bf)
	bf._ricochetStones, bf._ricochetClock = {}, 0

	for i, ally in ipairs(bf.allies or {}) do
		ally._ricochetReadyAt = nil
	end
end

function M.target(bf, target)
	local rangeEllipseYScale = tonumber(bf.ui and bf.ui.battle and bf.ui.battle.rangeEllipseYScale) or 0.5
	local v1 = math.max(0.1, math.min(1, rangeEllipseYScale))
	local v2, v3 = fn2(bf, target)
	local v4 = stage6_rift.entityLane(bf, target)
	local EnemyEntry = require("src.game.combat").enemy_entry
	local v5
	local v6

	for i, unit in ipairs(bf.enemies or {}) do
		if unit ~= target and isUnitAlive(unit) and not unit._tricksterCharm and not unit._venomMawSwallowed and (not v4 or stage6_rift.entityLane(bf, unit) == v4) and not require("src.game.unit_abilities").dimensional_duel.separated(bf, target, unit) and EnemyEntry.canBeTargeted(bf, unit) then
			local v7, v8 = fn2(bf, unit)
			local v9 = v7 - v2
			local v10 = (v8 - v3) / v1
			local distSq = v9 * v9 + v10 * v10

			if distSq <= M.RADIUS * M.RADIUS and (not v6 or distSq < v6) then
				v5, v6 = unit, distSq
			end
		end
	end

	return v5
end

function M.onKill(bf, unit, target, a1, opts, a2)
	local v1 = fn1(bf)

	if not v1 or bf.mode ~= "battle" or not unit or unit.side ~= "ally" or not target then
		return nil
	end

	opts = opts or {}

	if opts.basicAttack ~= true and not a2 then
		return nil
	end

	if opts.ricochetStone or opts.itemDamage or opts.noProcs or opts.indirect or opts.directDamage == false or opts.dot or opts.poison or opts.burn or opts.bleed or opts.damageOverTime or opts.reflected or opts.reflection or opts.imprintDamage or unit._inChainProcess then
		return nil
	end

	local v2 = math.min(math.max(0, tonumber(a1) or 0), math.max(0, -(tonumber(target.hp) or 0)))

	if v2 <= 0 then
		return nil
	end

	local ricochetClock = bf._ricochetClock or 0

	if ricochetClock < (unit._ricochetReadyAt or 0) then
		return nil
	end

	local Item = require("src.game.item")
	local byId = Item.getById("17") or v1
	local v3 = tonumber(Item.levelValue(v1, "overkillRatio", byId.overkillRatio or {
		0.5,
		0.8
	})) or 0
	local v4 = tonumber(Item.levelValue(v1, "atkCap", byId.atkCap or {
		1.2,
		2
	})) or 0
	local v5 = (tonumber(unit.dmg) or 0) * (tonumber(unit._dmgBuffMul) or 1)
	local damage = math.floor(math.min(v2 * v3, v5 * v4) + 0.5)

	if damage < 1 then
		return nil
	end

	local target2 = M.target(bf, target)

	if not target2 then
		return nil
	end

	unit._ricochetReadyAt = ricochetClock + M.COOLDOWN

	local v6, v7 = fn3(bf, target)
	local v8, v9 = fn3(bf, target2)
	local v10 = math.sqrt((v8 - v6)^2 + (v9 - v7)^2)
	local v11 = {
		t = 0,
		owner = unit,
		target = target2,
		damage = damage,
		sx = v6,
		sy = v7,
		x = v6,
		y = v7,
		tx = v8,
		ty = v9,
		dur = math.max(0.18, v10 / M.SPEED),
		seed = (#(bf._ricochetStones or {}) + 1) * 7 + math.floor(v6)
	}

	bf._ricochetStones = bf._ricochetStones or {}

	table.insert(bf._ricochetStones, v11)

	if _G.__slotTriggerItemPanelEffect then
		__slotTriggerItemPanelEffect(bf, "RicochetStone", false)
	end

	return v11
end

function M.update(bf, a1, fn)
	local ricochetStones = bf and bf._ricochetStones

	if not ricochetStones then
		return
	end

	if bf.mode ~= "battle" then
		bf._ricochetStones = {}

		return
	end

	a1 = math.max(0, tonumber(a1) or 0)
	bf._ricochetClock = (bf._ricochetClock or 0) + a1

	local list = {}

	for i, ricochetStone in ipairs(ricochetStones) do
		if ricochetStone.landedT then
			ricochetStone.landedT = ricochetStone.landedT + a1

			if ricochetStone.landedT < 0.45 then
				list[#list + 1] = ricochetStone
			end
		else
			ricochetStone.t = ricochetStone.t + a1

			local v1 = isUnitAlive(ricochetStone.target)

			if v1 then
				ricochetStone.tx, ricochetStone.ty = fn3(bf, ricochetStone.target)
			end

			local dur = math.min(1, ricochetStone.t / ricochetStone.dur)

			ricochetStone.x = ricochetStone.sx + ((ricochetStone.tx or ricochetStone.sx) - ricochetStone.sx) * dur
			ricochetStone.y = ricochetStone.sy + ((ricochetStone.ty or ricochetStone.sy) - ricochetStone.sy) * dur

			if dur >= 1 then
				if v1 and fn then
					fn(ricochetStone.target, ricochetStone.damage, ricochetStone.owner, nil, {
						ricochetStone = true,
						battleSkillDamage = false,
						basicAttack = false,
						itemDamage = true,
						itemKey = "RicochetStone"
					})

					ricochetStone.hit = true
				end

				ricochetStone.landedT = 0
			end

			list[#list + 1] = ricochetStone
		end
	end

	bf._ricochetStones = list
end

return M
