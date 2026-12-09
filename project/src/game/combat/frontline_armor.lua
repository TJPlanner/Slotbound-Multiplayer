-- Submodule: src.game.combat.frontline_armor

local M = {}

local function fn1(bf)
	for i, item in ipairs(bf and bf.ui and bf.ui._itemPurchased or {}) do
		if item.key == "FrontlineArmor" or item.id == "06" then
			return item
		end
	end
end

local function fn2(unit)
	return unit and not unit.isSummon and not unit.isShadowMinion and not unit.isFireSpirit and not unit.isUndyingSoul and not unit._watchtowerSeated and not unit._watchtower and not unit.isWoodenWatchtower and (not unit.sym or not unit.sym:find("ENEMY_", 1, true))
end

local function fn3(bf)
	local v1
	local v2
	local v3
	local v4

	for i, unit in ipairs(bf.rosterUnits or {}) do
		if fn2(unit) then
			local v5 = tonumber(unit.x) or 0
			local v6 = tonumber(unit.y) or 0

			if not v1 or v3 < v5 or v5 == v3 and v4 < v6 then
				v1, v2, v3, v4 = unit, i, v5, v6
			end
		end
	end

	return v1, v2
end

function M.target(bf)
	if not bf then
		return nil
	end

	if bf.mode == "battle" then
		return bf._frontlineArmorTarget
	end

	if fn1(bf) then
		return fn3(bf)
	end
end

function M.beginBattle(bf)
	bf._frontlineArmorTarget, bf._frontlineArmorReduction = nil

	local v1 = fn1(bf)

	if not v1 then
		return
	end

	local v2, v3 = fn3(bf)
	local v4

	if v2 then
		for i, unit in ipairs(bf.allies or {}) do
			if unit.rosterIndex == v3 and fn2(unit) then
				v4 = unit

				break
			end
		end
	else
		local v5
		local v6

		for j, unit2 in ipairs(bf.allies or {}) do
			if fn2(unit2) and unit2.alive and not unit2.dying and (unit2.hp or 0) > 0 then
				local v7 = tonumber(unit2.x) or 0
				local v8 = tonumber(unit2.y) or 0

				if not v4 or v5 < v7 or v7 == v5 and v6 < v8 then
					v4, v5, v6 = unit2, v7, v8
				end
			end
		end
	end

	if not v4 then
		return
	end

	local itemLevelValue = require("src.game.item").levelValue(v1, "damageReduction", v1.damageReduction or {
		0.1,
		0.15,
		0.2
	})

	bf._frontlineArmorTarget = v4
	bf._frontlineArmorReduction = math.max(0, math.min(1, itemLevelValue or 0))
end

function M.direct(self, opts)
	if not self then
		return false
	end

	opts = opts or {}

	if self.isPoison or self.isFirebreatherBurn or self.isDragonkinBurn or self.isDamageOverTime or self.isReflection or self.reflected or opts.dot or opts.poison or opts.bleed or opts.burn or opts.damageOverTime or opts.indirect or opts.directDamage == false or opts.reflected or opts.reflection or opts.hpCost or opts.hpLoss or opts.selfDamage or opts.healthCost or opts.factionAbyssShared or opts.sharedDamage or opts.damageShared then
		return false
	end

	return true
end

function M.reduction(self, unit, a1, opts)
	if not self or self.mode ~= "battle" or not unit or unit ~= self._frontlineArmorTarget or not unit.alive or unit.dying or not ((unit.hp or 0) > 0) or not a1 then
		return 0
	end

	if not M.direct(a1, opts) then
		return 0
	end

	return self._frontlineArmorReduction or 0
end

return M
