-- Submodule: src.game.unit_abilities.prism_spear_basic

local lance_extension = require("src.game.unit_abilities.lance_extension")
local sprite_basic_mask = require("src.game.unit_abilities.sprite_basic_mask")

local M = {
	frame = 4,
	limit = function(a1)
		if not a1 or a1.sym ~= "S" then
			return nil
		end

		for i, item in ipairs({
			"subclass",
			"subclassName",
			"subclassKey"
		}) do
			local v1 = a1[item]

			if (a1.rank or 1) == 2 and (v1 == "창술사" or v1 == "Spear Adept" or v1 == "창술사 (Spear Adept)") then
				return 2
			end

			if (a1.rank or 1) == 3 and (v1 == "랜스마스터" or v1 == "Lance Master" or v1 == "랜스마스터 (Lance Master)") then
				return 3
			end
		end
	end
}

function M.touches(bf, unit, enemy, a1, a2)
	if a2 == nil then
		a2 = require("src.game.awakening").rangeBonus(bf, unit, enemy, false)
	end

	if a1 == "lance" or a1 == nil and lance_extension.extended(unit) then
		local getUnitAssetForAlly = bf.getUnitAssetForAlly and bf:getUnitAssetForAlly(unit)
		local v1 = lance_extension.composite(getUnitAssetForAlly, lance_extension.runtime(unit))

		if v1 and v1.hit[1] then
			return sprite_basic_mask.touches(bf, unit, enemy, M.frame, a2, getUnitAssetForAlly, v1.hit)
		end

		if a1 == "lance" then
			return false
		end
	end

	return sprite_basic_mask.touches(bf, unit, enemy, M.frame, a2)
end

function M.targets(bf, unit, a1, fn, distFn, a2)
	local v1 = M.limit(unit)

	if not v1 then
		return {}
	end

	v1 = a2 == "lance" and tonumber(lance_extension.runtime(unit).maxTargets) or v1

	local candidates = {}
	local seen = {}
	local v2 = (unit.facing or 1) < 0 and -1 or 1

	for i, enemy in ipairs(bf.enemies or {}) do
		if not seen[enemy] and enemy.alive and (not fn or fn(enemy, unit, bf)) and ((enemy.x or 0) - (unit.x or 0)) * v2 >= 0 and (not distFn or distFn(unit, enemy)) and require("src.game.combat").stage6_rift.targetAllowed(bf, unit, enemy) and M.touches(bf, unit, enemy, a2) then
			seen[enemy] = true
			candidates[#candidates + 1] = {
				target = enemy,
				distance = math.abs((enemy.x or 0) - (unit.x or 0)),
				order = i
			}
		end
	end

	table.sort(candidates, function(a, b)
		if a.target == a1 ~= (b.target == a1) then
			return a.target == a1
		end

		if a.distance ~= b.distance then
			return a.distance < b.distance
		end

		return a.order < b.order
	end)

	local v3 = {}

	for j = 1, math.min(v1, #candidates) do
		v3[j] = candidates[j].target
	end

	return v3
end

return M
