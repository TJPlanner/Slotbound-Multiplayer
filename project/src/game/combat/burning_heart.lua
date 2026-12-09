-- Submodule: src.game.combat.burning_heart

local M = {
	HP = 0.8
}

local function fn1(bf)
	for i, item in ipairs(bf and bf.ui and bf.ui._itemPurchased or {}) do
		if item.key == "BurningHeart" or tostring(item.id) == "48" then
			return item
		end
	end
end

M.owned = fn1

function M.bonus(bf)
	local v1 = fn1(bf)

	if not v1 then
		return 0
	end

	local Item = require("src.game.item")
	local byId = Item.getById("48") or v1

	return tonumber(Item.levelValue(v1, "basicAttackBonus", byId.basicAttackBonus or 0.5)) or 0
end

local function fn2(unit)
	return unit and not unit.isSummon and not unit.isClone and not unit.isMirror and not unit.isShadowMinion and not unit.isFireSpirit and not unit.isUndyingSoul and not unit.isTower and not unit.isWoodenWatchtower and not unit.isDecoyDummy and not unit.isGuardianGolem and (type(unit.sym) ~= "string" or not unit.sym:find("ENEMY_", 1, true))
end

local function isUnitAlive(unit)
	return fn2(unit) and unit.side == "ally" and unit.alive and not unit.dying
end

local function fn3(hp)
	return math.max(1, math.floor(math.max(1, tonumber(hp) or 1) * M.HP + 0.5))
end

function M.beginBattle(bf)
	if not fn1(bf) then
		return
	end

	for i, unit in ipairs(bf.allies or {}) do
		if isUnitAlive(unit) then
			local hp = math.max(1, tonumber(unit.maxhp or unit.hp) or 1)
			local v1 = fn3(hp)
			local hp2 = tonumber(unit.hp) or hp

			unit.maxhp = v1
			unit.hp = math.max(1, math.min(v1, math.floor(hp2 * v1 / hp + 0.5)))
		end
	end
end

function M.applyStatPreview(unit, unit2, a1, a2)
	if not unit or not unit2 or a1 and a1.mode == "battle" or not fn2(unit2) then
		return
	end

	if not fn1(a2 and {
		ui = a2
	} or a1 or {
		ui = rawget(_G, "ui")
	}) then
		return
	end

	local v1 = fn3(unit.hpMax or unit.hp)

	unit.hpMax, unit.hp = v1, v1
	unit.burningHeartActive = true
end

return M
