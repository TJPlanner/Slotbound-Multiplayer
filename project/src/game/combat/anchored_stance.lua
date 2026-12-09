-- Submodule: src.game.combat.anchored_stance

local M = {}

local function fn1(unit)
	local randomOptions = unit.randomOptions

	if randomOptions then
		for i, opt in ipairs(randomOptions) do
			if tostring(opt.id) == "29" then
				return true
			end
		end

		return false
	end

	local randomOption = unit.randomOption

	return randomOption and tostring(randomOption.id) == "29" and true or false
end

function M.has(unit)
	if not unit or unit.side and unit.side ~= "ally" or unit.isItemEffect or unit.isGuardianGolem or unit.isHusk or not fn1(unit) then
		return false
	end

	return require("src.data.randomoption").canBasicAttack(unit) and true or false
end

function M.bonus(unit)
	return M.has(unit) and 40 or 0
end

function M.range(unit)
	local v1 = (tonumber(unit and (unit.distance or unit.stats and unit.stats.distance)) or 50) + M.bonus(unit)

	if unit and unit._awakeningBattle then
		return require("src.game.awakening").basicRange(unit._awakeningBattle, unit, unit.pendingTarget or unit._awakening and unit._awakening.target, v1, false)
	end

	return v1
end

function M.active(self, unit)
	return self and self.mode == "battle" and M.has(unit)
end

function M.applyStatPreview(unit, unit2)
	if unit then
		unit.distance = (unit.distance or 0) + M.bonus(unit2)
	end
end

function M.skillTargetAllowed(unit, enemy, distFn, a1)
	if not M.has(unit) then
		return true
	end

	if not enemy then
		return false
	end

	a1 = a1 or unit.skill and unit.skill.range or unit.distance or 50

	return distFn(unit, enemy) <= (a1 + 1)^2
end

function M.hasSkillTarget(bf, unit, fn, distFn, a1)
	if not M.has(unit) then
		return true
	end

	for i, enemy in ipairs(bf.enemies or {}) do
		if fn(enemy, unit, bf) and M.skillTargetAllowed(unit, enemy, distFn, a1) then
			return true
		end
	end

	return false
end

function M.reachable(a1, unit, a2, a3, fn, fn2)
	if not M.active(a1, unit) then
		return a2
	end

	if a2 and fn(a2) then
		return a2
	end

	local list = {}

	for i, item in ipairs(a3 or {}) do
		if item ~= a2 and fn(item) then
			list[#list + 1] = item
		end
	end

	if #list == 0 then
		return a2
	end

	return fn2(list) or a2
end

return M
