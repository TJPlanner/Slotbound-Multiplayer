-- Submodule: src.game.combat.healing_spring

local stage6_rift = require("src.game.combat.stage6_rift")
local wooden_watchtower = require("src.game.combat.wooden_watchtower")

local M = {
	RADIUS = 30,
	LAYOUT = 2,
	MARGIN = 4,
	FRONT = {
		0.44,
		0.56
	}
}

local function fn1(bf)
	for i, item in ipairs(bf and bf.ui and bf.ui._itemPurchased or {}) do
		if item.key == "HealingSpring" or tostring(item.id) == "11" then
			return item
		end
	end
end

M.owned = fn1

local function fn2(snapshot)
	return math.max(1, math.floor(tonumber(snapshot and (snapshot.stage or snapshot.currentStage or snapshot.selectedStage) or 1) or 1))
end

function M.radii(bf)
	local rangeEllipseYScale = tonumber(bf and bf.ui and bf.ui.battle and bf.ui.battle.rangeEllipseYScale) or 0.5
	local v1 = math.max(0.1, math.min(1, rangeEllipseYScale))

	return M.RADIUS, M.RADIUS * v1
end

local function fn3(bf)
	local allySize32 = tonumber(bf and bf.ui and bf.ui.battle and bf.ui.battle.allySize32) or 32

	return math.max(32, math.floor(allySize32 / 32) * 32)
end

local function fn4(bf)
	if fn2(bf) ~= 4 then
		return nil
	end

	if not bf._stage4PuddleLayout then
		local v1 = rawget(_G, "__slotStage4PuddleActiveLayout")

		if type(v1) == "function" then
			pcall(v1, bf)
		end
	end

	return bf._stage4PuddleLayout
end

function M.blocked(bf, a1, a2)
	local v1, v2 = M.radii(bf)

	return M.groundBlocked(bf, a1, a2, v1, v2, M.MARGIN) or M.overlaps(bf, a1, a2, M.RADIUS, require("src.game.combat").magic_circle.peek(bf), M.MARGIN)
end

function M.overlaps(bf, a1, a2, a3, a4, a5)
	if not a4 then
		return false
	end

	local rangeEllipseYScale = tonumber(bf and bf.ui and bf.ui.battle and bf.ui.battle.rangeEllipseYScale) or 0.5
	local v1 = math.max(0.1, math.min(1, rangeEllipseYScale))
	local v2 = a1 - a4.x
	local v3 = (a2 - a4.y) / v1
	local v4 = a3 + a4.r + (a5 or 0)

	return v2 * v2 + v3 * v3 < v4 * v4
end

function M.peek(bf)
	local v1 = fn1(bf)
	local area = bf and bf.area
	local springX = v1 and tonumber(v1.springX)
	local springY = v1 and tonumber(v1.springY)

	if not springX or not springY or not area then
		return nil
	end

	return {
		x = area.x + springX,
		y = area.y + springY,
		r = M.RADIUS
	}
end

function M.groundBlocked(bf, a1, a2, a3, a4, a5)
	local area = bf and bf.area

	if not area then
		return true
	end

	a5 = a5 or 0

	if a1 - a3 < area.x + 2 or a1 + a3 > area.x + area.w - 2 then
		return true
	end

	local v1 = stage6_rift.blockedRect(bf, area)

	if v1 and a2 + a4 + a5 > v1.y and a2 - a4 - a5 < v1.y + v1.h then
		return true
	end

	local v2 = fn4(bf)

	if v2 then
		local v3 = area.w / 190
		local v4 = area.h / 130
		local v5 = a3 + a5
		local v6 = a4 + a5

		for i, item in ipairs(v2) do
			for j, row in ipairs(item.rows or {}) do
				local v7 = area.y + row.y * v4
				local v8 = (math.max(v7, math.min(v7 + v4, a2)) - a2) / v6

				if v8 * v8 < 1 then
					local v9 = v5 * math.sqrt(1 - v8 * v8)
					local v10 = area.x + (item.cx + (row.shift or 0) - row.half) * v3

					if area.x + (item.cx + (row.shift or 0) + row.half + 1) * v3 > a1 - v9 and v10 < a1 + v9 then
						return true
					end
				end
			end
		end
	end

	return false
end

local function fn5(bf, a1, a2)
	local area = bf.area
	local v1, v2, v3, v4 = bf:getRosterClamp(area)
	local v5 = math.floor(fn3(bf) * 0.5)
	local v6 = v3 + v5
	local v7 = v4 + v5
	local v8 = v3 - v5
	local v9 = v4 + v5
	local v10 = math.max(v6, v8 + a2 + 1)
	local v11 = math.min(v7, v9 - a2 - 1)

	return {
		{
			v1,
			v2,
			v10,
			v11
		},
		{
			area.x + a1 + 2,
			area.x + area.w * 0.6,
			v10,
			v11
		},
		{
			area.x + a1 + 2,
			area.x + area.w * 0.6,
			math.max(v8 + a2 + 1, v6 - a2),
			v11
		}
	}
end

local function fn6(bf, a1, a2)
	local area = bf.area
	local v1 = fn5(bf, a1, a2)
	local v2 = v1[1][3]
	local v3 = v1[1][4]
	local v4 = v1[3][3]
	local v5 = area.x + area.w * M.FRONT[1]
	local v6 = area.x + area.w * M.FRONT[2]
	local v7 = area.x + area.w * 0.34
	local v8 = area.x + area.w * 0.66

	table.insert(v1, 1, {
		v7,
		v8,
		v4,
		v3
	})
	table.insert(v1, 1, {
		v7,
		v8,
		v2,
		v3
	})
	table.insert(v1, 1, {
		v5,
		v6,
		v2,
		v3
	})

	return v1
end

function M.pick(bf, a1, a2, fn, a3)
	local roll = love and love.math and love.math.random or math.random

	for i, item in ipairs(a3 or fn5(bf, a1, a2)) do
		local v1 = item[1]
		local v2 = item[2]
		local v3 = item[3]
		local v4 = item[4]

		if v1 <= v2 and v3 <= v4 then
			for j = 1, 160 do
				local v5 = v1 + (v2 - v1) * roll()
				local v6 = v3 + (v4 - v3) * roll()

				if not fn(bf, v5, v6) then
					return v5, v6
				end
			end

			local list = {}

			for k = math.floor(v3), math.floor(v4), 2 do
				for i2 = math.floor(v1), math.floor(v2), 2 do
					if not fn(bf, i2, k) then
						list[#list + 1] = {
							i2,
							k
						}
					end
				end
			end

			if #list > 0 then
				local v7 = list[math.floor(roll() * #list) + 1] or list[1]

				return v7[1], v7[2]
			end
		end
	end
end

function M.spot(bf)
	local v1 = fn1(bf)
	local area = bf and bf.area

	if not v1 or not area or not area.w or not (area.w > 0) or not bf.getRosterClamp then
		return nil
	end

	local v2, v3 = M.radii(bf)
	local v4 = fn2(bf) == 4 and fn4(bf) or fn2(bf)
	local springX = tonumber(v1.springX)
	local springY = tonumber(v1.springY)
	local healingSpringChecked = bf._healingSpringChecked

	if not springX or not springY or not healingSpringChecked or healingSpringChecked.item ~= v1 or healingSpringChecked.terrain ~= v4 or healingSpringChecked.x ~= springX or healingSpringChecked.y ~= springY then
		if not springX or not springY or v1.springLayout ~= M.LAYOUT or M.blocked(bf, area.x + springX, area.y + springY) then
			local v5, v6 = M.pick(bf, v2, v3, M.blocked, fn6(bf, v2, v3))

			if not v5 then
				return nil
			end

			v1.springX = math.floor((v5 - area.x) / 2) * 2 + 1
			v1.springY = math.floor((v6 - area.y) / 2) * 2 + 1
			v1.springLayout = M.LAYOUT
			springX, springY = v1.springX, v1.springY
			bf._healingSpringBornAt = love and love.timer and love.timer.getTime and love.timer.getTime() or 0
		end

		bf._healingSpringChecked = {
			item = v1,
			terrain = v4,
			x = springX,
			y = springY
		}
	end

	return {
		x = area.x + springX,
		y = area.y + springY,
		rx = v2,
		ry = v3,
		item = v1
	}
end

function M.contains(bf, ally, a1)
	a1 = a1 or M.spot(bf)

	if not a1 or not ally then
		return false
	end

	local v1
	local v2

	if bf.entityMarshFootPoint then
		v1, v2 = bf:entityMarshFootPoint(ally, fn3(bf))
	else
		v1, v2 = tonumber(ally.x) or 0, (tonumber(ally.y) or 0) + fn3(bf) * 0.5
	end

	local v3 = (v1 - a1.x) / a1.rx
	local v4 = (v2 - a1.y) / a1.ry

	return v3 * v3 + v4 * v4 <= 1
end

local function fn7(bf, unit)
	return unit and unit.side == "ally" and unit.alive and not unit.dying and (tonumber(unit.hp) or 0) > 0 and not unit.isDecoyDummy and not unit.isTower and not unit.isUndyingSoul and not unit.isGuardianGolem and not unit._venomMawSwallowed and not unit._dimensionalPocket and not unit._marshDriveAir and not unit._spaceCavalryGravityJump and not wooden_watchtower.mounted(unit)
end

function M.beginBattle(bf)
	bf._healingSpringT, bf._healingSpringPulseAt, bf._healingSpringFirst = 0

	M.spot(bf)
end

function M.update(bf, dt)
	if not bf or bf.mode ~= "battle" or bf.gameOver or not ((dt or 0) > 0) then
		return
	end

	local v1 = M.spot(bf)

	if not v1 then
		return
	end

	bf._healingSpringT = (bf._healingSpringT or 0) + dt

	while bf._healingSpringT >= 1 do
		bf._healingSpringT = bf._healingSpringT - 1

		M.tick(bf, v1)
	end
end

function M.tick(bf, a1)
	a1 = a1 or M.spot(bf)

	if not a1 then
		return 0
	end

	local Item = require("src.game.item")
	local byId = Item.getById("11") or a1.item
	local v1 = tonumber(Item.levelValue(a1.item, "healPerSecond", byId.healPerSecond or {
		0.015,
		0.025
	})) or 0
	local total = 0

	for i, unit in ipairs(bf.allies or {}) do
		if fn7(bf, unit) and M.contains(bf, unit, a1) then
			local maxhp = math.max(1, math.floor((tonumber(unit.maxhp) or 0) * v1 + 0.5))
			local guardianGolemHeal = require("src.game.combat").guardian_golem.heal(bf, unit, maxhp, nil, nil, nil, "HealingSpring")

			if guardianGolemHeal > 0 then
				total = total + guardianGolemHeal

				require("src.ui.effects").healing_feedback.apply(unit, guardianGolemHeal)
			end
		end
	end

	if total > 0 then
		bf._healingSpringPulseAt = love and love.timer and love.timer.getTime and love.timer.getTime() or 0

		if not bf._healingSpringFirst and _G.__slotTriggerItemPanelEffect then
			bf._healingSpringFirst = true

			__slotTriggerItemPanelEffect(bf, "HealingSpring", true)
		end
	end

	return total
end

return M
