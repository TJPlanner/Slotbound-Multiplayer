-- Submodule: src.game.combat.demon_pact

local M = {
	COUNT = 2
}

local function fn1(bf)
	for i, item in ipairs(bf and bf.ui and bf.ui._itemPurchased or {}) do
		if item.key == "DemonPact" or tostring(item.id) == "76" then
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
	local byId = Item.getById("76") or v1

	return tonumber(Item.levelValue(v1, "hpCost", byId.hpCost or {
		0.15,
		0.1
	})) or 0
end

local function fn2(unit)
	return unit ~= nil and not unit.isSummon and not unit.isClone and not unit.isMirror and not unit.isShadowMinion and not unit.isFireSpirit and not unit.isUndyingSoul and not unit.isTower and not unit.isWoodenWatchtower and not unit.isDecoyDummy and not unit.isGuardianGolem and not unit.isSoulSplit and not unit.summonOwner and not unit.cloneOwner and (type(unit.sym) ~= "string" or not unit.sym:find("ENEMY_", 1, true))
end

function M.eligible(unit)
	if not fn2(unit) or unit.side ~= "ally" or unit.alive == false or unit.dying or not unit.skill then
		return false
	end

	local skillGet = require("src.data.skill").get(unit.skill._skillDataId) or unit.primarySkillDef

	return skillGet ~= nil and skillGet.activationType == "active" and skillGet.runtime ~= nil and (tonumber(unit.skill.cd) or 0) > 0 and (unit.rank or 1) >= (tonumber(unit.skill.minRank) or 3)
end

local function fn3(rosterUnit)
	if not fn2(rosterUnit) then
		return false
	end

	local skillsForUnit = require("src.data.skill").getSkillsForUnit(rosterUnit)[1]
	local runtime = skillsForUnit and skillsForUnit.runtime

	return skillsForUnit ~= nil and skillsForUnit.activationType == "active" and runtime ~= nil and (tonumber(runtime.cooldown or skillsForUnit.cooldown) or 0) > 0 and (rosterUnit.rank or 1) >= (tonumber(runtime.minRank or skillsForUnit.minRank) or 3)
end

local function fn4(a1, fn)
	local list = {}

	for i, item in ipairs(a1) do
		list[#list + 1] = {
			u = item,
			atk = fn(item),
			order = i
		}
	end

	table.sort(list, function(a, b)
		if a.atk == b.atk then
			return a.order < b.order
		end

		return a.atk > b.atk
	end)

	local v1 = {}

	for j = 1, math.min(M.COUNT, #list) do
		v1[j] = list[j].u
	end

	return v1
end

function M.targets(bf)
	if not bf or not fn1(bf) then
		return {}
	end

	if bf.mode == "battle" then
		return bf._demonPact and bf._demonPact.units or {}
	end

	local list = {}

	for i, rosterUnit in ipairs(bf.rosterUnits or {}) do
		if fn3(rosterUnit) then
			list[#list + 1] = rosterUnit
		end
	end

	return fn4(list, function(unit)
		return tonumber(unit.stats and unit.stats.atk or unit.atk or unit.dmg) or 0
	end)
end

function M.spent(self)
	local demonPact = self and self._demonPact

	return demonPact ~= nil and (demonPact.paid or demonPact.void) or false
end

function M.beginBattle(bf)
	for i, ally in ipairs(bf.allies or {}) do
		ally._demonPact = nil
	end

	bf._demonPact = nil

	if not fn1(bf) then
		return
	end

	local list = {}

	for j, unit in ipairs(bf.allies or {}) do
		if M.eligible(unit) then
			list[#list + 1] = unit
		end
	end

	local v1 = fn4(list, function(a1)
		return tonumber(a1.dmg) or 0
	end)

	bf._demonPact = {
		units = v1
	}

	for k, item in ipairs(v1) do
		item._demonPact = {
			paid = false
		}
		item.skill.cdT = math.max(tonumber(item.skill.cdT) or 0, tonumber(item.skill.cd) or 0)
		item.skill._initDelayApplied = true
	end
end

function M.update(self)
	local demonPact = self and self._demonPact

	if not demonPact then
		return
	end

	for i, unit in ipairs(demonPact.units) do
		local demonPact2 = unit._demonPact

		if demonPact2 and not demonPact2.paid and (not unit.alive or unit.dying or (tonumber(unit.hp) or 0) <= 0) then
			demonPact2.void = true
		end
	end
end

function M.onCast(bf, unit)
	local demonPact = unit and unit._demonPact

	if not demonPact or demonPact.paid or demonPact.void or not bf or bf.mode ~= "battle" then
		return 0
	end

	demonPact.paid = true

	local hp = tonumber(unit.hp) or 0
	local v1 = math.min(math.max(0, hp - 1), math.floor(hp * M.ratio(bf) + 0.5))

	if v1 <= 0 then
		return 0
	end

	unit.hp = hp - v1
	unit.hpbarShowT = 2
	unit.damagePopups = unit.damagePopups or {}

	table.insert(unit.damagePopups, {
		t = 0,
		dur = 0.7,
		amt = v1,
		stackIdx = math.min(1, #unit.damagePopups)
	})

	if #unit.damagePopups > 2 then
		table.remove(unit.damagePopups, 1)
	end

	demonPact.amount = v1

	return v1
end

return M
