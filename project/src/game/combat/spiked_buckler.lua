-- Submodule: src.game.combat.spiked_buckler

local dust_cloak = require("src.game.combat.dust_cloak")

local M = {
	DUR = 3
}

local function fn1(a1)
	for i, item in ipairs(a1 and a1.ui and a1.ui._itemPurchased or {}) do
		if item.key == "SpikedBuckler" or tostring(item.id) == "64" then
			return item
		end
	end
end

M.owned = fn1

local function fn2(a1, a2, a3)
	local v1 = fn1(a1)

	if not v1 then
		return 0
	end

	local Item = require("src.game.item")
	local byId = Item.getById("64") or v1

	return tonumber(Item.levelValue(v1, a2, byId[a2] or a3)) or 0
end

local function fn3(unit)
	return unit and unit.side == "ally" and not unit.isTower and not unit.isWoodenWatchtower and not unit.isDecoyDummy and not unit.isGuardianGolem and (type(unit.sym) ~= "string" or not unit.sym:find("ENEMY_", 1, true)) and dust_cloak.baseRange(unit) < 100
end

M.melee = fn3

function M.bonus(a1, unit)
	if not fn3(unit) then
		return 0
	end

	return fn2(a1, "basicAttackBonus", {
		0.08,
		0.12
	})
end

function M.cut(a1)
	return fn2(a1, "healCut", {
		0.3,
		0.5
	})
end

function M.onHit(self, unit, unit2, a1, opts)
	if not self or self.mode ~= "battle" or not unit or unit.side ~= "enemy" or not unit.alive or unit.dying or not unit2 or not opts or opts.basicAttack ~= true or opts.imprintDamage or opts.battleSkillDamage or opts.skillDamage or opts.dot or opts.itemDamage or opts.fromItem or not ((tonumber(a1) or 0) > 0) then
		return false
	end

	if unit2.target ~= nil and unit2.target ~= unit then
		return false
	end

	if not fn3(unit2) then
		return false
	end

	local v1 = M.cut(self)

	if v1 <= 0 then
		return false
	end

	unit._bucklerCut = {
		ratio = v1,
		t = M.DUR
	}

	return true
end

function M.update(bf, dt)
	dt = math.max(0, tonumber(dt) or 0)

	for i, enemy in ipairs(bf and bf.enemies or {}) do
		local bucklerCut = enemy._bucklerCut

		if bucklerCut then
			bucklerCut.t = bucklerCut.t - dt

			if bucklerCut.t <= 0 then
				enemy._bucklerCut = nil
			end
		end
	end
end

function M.healMul(self)
	local bucklerCut = self and self._bucklerCut

	if bucklerCut and bucklerCut.t > 0 then
		return math.max(0, 1 - bucklerCut.ratio)
	end

	return 1
end

function M.enemyHeal(a1, a2)
	local v1 = M.healMul(a1)

	if v1 >= 1 then
		return a2
	end

	return math.max(0, math.floor((tonumber(a2) or 0) * v1 + 0.5))
end

return M
