-- Submodule: src.game.combat.magic_circle

local healing_spring = require("src.game.combat.healing_spring")

local M = {
	RADIUS = 28,
	HURT = 0.1,
	MARGIN = 4
}

local function fn1(bf)
	for i, item in ipairs(bf and bf.ui and bf.ui._itemPurchased or {}) do
		if item.key == "MagicCircle" or tostring(item.id) == "40" then
			return item
		end
	end
end

M.owned = fn1

function M.radii(bf)
	local rangeEllipseYScale = tonumber(bf and bf.ui and bf.ui.battle and bf.ui.battle.rangeEllipseYScale) or 0.5
	local v1 = math.max(0.1, math.min(1, rangeEllipseYScale))

	return M.RADIUS, M.RADIUS * v1
end

function M.peek(bf)
	local v1 = fn1(bf)
	local area = bf and bf.area
	local circleX = v1 and tonumber(v1.circleX)
	local circleY = v1 and tonumber(v1.circleY)

	if not circleX or not circleY or not area then
		return nil
	end

	return {
		x = area.x + circleX,
		y = area.y + circleY,
		r = M.RADIUS
	}
end

function M.blocked(bf, a1, a2)
	local v1, v2 = M.radii(bf)

	return healing_spring.groundBlocked(bf, a1, a2, v1, v2, M.MARGIN) or healing_spring.overlaps(bf, a1, a2, M.RADIUS, healing_spring.peek(bf), M.MARGIN)
end

function M.spot(bf)
	local v1 = fn1(bf)
	local area = bf and bf.area

	if not v1 or not area or not area.w or not (area.w > 0) or not bf.getRosterClamp then
		return nil
	end

	local v2, v3 = M.radii(bf)
	local selectedStage = math.max(1, math.floor(tonumber(bf.stage or bf.currentStage or bf.selectedStage or 1) or 1))

	if selectedStage == 4 and not bf._stage4PuddleLayout then
		local v4 = rawget(_G, "__slotStage4PuddleActiveLayout")

		if type(v4) == "function" then
			pcall(v4, bf)
		end
	end

	local v5 = selectedStage == 4 and bf._stage4PuddleLayout or selectedStage
	local circleX = tonumber(v1.circleX)
	local circleY = tonumber(v1.circleY)
	local magicCircleChecked = bf._magicCircleChecked

	if not circleX or not circleY or not magicCircleChecked or magicCircleChecked.item ~= v1 or magicCircleChecked.terrain ~= v5 or magicCircleChecked.x ~= circleX or magicCircleChecked.y ~= circleY then
		if not circleX or not circleY or M.blocked(bf, area.x + circleX, area.y + circleY) then
			local v6, v7 = healing_spring.pick(bf, v2, v3, M.blocked)

			if not v6 then
				return nil
			end

			v1.circleX = math.floor((v6 - area.x) / 2) * 2 + 1
			v1.circleY = math.floor((v7 - area.y) / 2) * 2 + 1
			circleX, circleY = v1.circleX, v1.circleY
			bf._magicCircleBornAt = love and love.timer and love.timer.getTime and love.timer.getTime() or 0
		end

		bf._magicCircleChecked = {
			item = v1,
			terrain = v5,
			x = circleX,
			y = circleY
		}
	end

	return {
		x = area.x + circleX,
		y = area.y + circleY,
		rx = v2,
		ry = v3,
		item = v1
	}
end

local function isUnitAlive(unit)
	return unit and unit.side == "ally" and unit.sym == "M" and unit.alive and not unit.dying and (tonumber(unit.hp) or 0) > 0 and not unit.isSummon and not unit.isClone and not unit.isMirror and not unit.isShadowMinion and not unit.isUndyingSoul and not unit._venomMawSwallowed and not unit._dimensionalPocket and not unit._marshDriveAir
end

function M.inside(bf, ally, a1)
	if not bf or bf.mode ~= "battle" or not isUnitAlive(ally) then
		return false
	end

	a1 = a1 or M.spot(bf)

	return a1 ~= nil and healing_spring.contains(bf, ally, a1)
end

function M.cut(bf)
	local v1 = fn1(bf)

	if not v1 then
		return 0
	end

	local Item = require("src.game.item")
	local byId = Item.getById("40") or v1

	return tonumber(Item.levelValue(v1, "cooldownCut", byId.cooldownCut or {
		0.2,
		0.3
	})) or 0
end

function M.beginBattle(bf)
	bf._magicCircleOn = nil

	for i, ally in ipairs(bf.allies or {}) do
		ally._magicCircleOn = nil
	end

	M.spot(bf)
end

function M.update(bf, dt)
	if not bf or bf.mode ~= "battle" or not not bf.gameOver then
		return
	end

	local v1 = M.spot(bf)

	if not v1 then
		return
	end

	local v2 = M.cut(bf)
	local gSlotGetSkillCooldownMul = rawget(_G, "__slotGetSkillCooldownMul")
	local v3 = false

	for i, ally in ipairs(bf.allies or {}) do
		local v4 = M.inside(bf, ally, v1)

		ally._magicCircleOn = v4 or nil

		if v4 then
			v3 = true

			local skill = ally.skill
			local cd = skill and tonumber(skill.cd) or 0
			local cdT = skill and tonumber(skill.cdT) or 0

			if (dt or 0) > 0 and cd > 0 and cdT < cd and not skill.active and skill.state ~= "active" and skill.state ~= "casting" and skill.state ~= "precast" then
				local v5 = 1 - (gSlotGetSkillCooldownMul and gSlotGetSkillCooldownMul(ally) or 1)
				local v6 = (1 - v5) / math.max(0.05, 1 - v5 - v2)

				skill.cdT = math.min(cd, cdT + dt * (v6 - 1))
			end
		end
	end

	bf._magicCircleOn = v3 or nil
end

function M.damageTaken(bf, ally, damage)
	if M.inside(bf, ally) then
		return damage * (1 + M.HURT)
	end

	return damage
end

return M
