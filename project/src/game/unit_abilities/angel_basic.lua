-- Submodule: src.game.unit_abilities.angel_basic

local sprite_basic_mask = require("src.game.unit_abilities.sprite_basic_mask")

local M = {
	frame = 3,
	gap = 8,
	minimumGap = 5,
	contactSlack = 5
}
local s1 = {
	["파멸의 천사 (Angel of Ruin)"] = 3,
	["Angel of Ruin"] = 3,
	["파멸의 천사"] = 3,
	["타락천사 (Fallen Angel)"] = 2,
	["Fallen Angel"] = 2,
	타락천사 = 2
}

function M.limit(unit)
	if unit and unit.sym == "D" then
		return s1[unit.subclass] or s1[unit.subclassName] or s1[unit.subclassKey]
	end
end

local s2 = {
	["도미니온 (Dominion)"] = true,
	Dominion = true,
	도미니온 = true,
	["대천사 (Archangel)"] = true,
	Archangel = true,
	대천사 = true,
	["천사 (Angel)"] = true,
	Angel = true,
	천사 = true
}

function M.matches(unit)
	return unit and unit.sym == "D" and (M.limit(unit) ~= nil or s2[unit.subclass] or s2[unit.subclassName] or s2[unit.subclassKey]) or false
end

local function fn1(bf, unit, a1)
	local v1

	if a1 then
		v1 = bf:getUnitAssetForEnemy(unit)
	else
		v1 = bf:getUnitAssetForAlly(unit)
	end

	local idle = v1 and (v1.bodyBounds or v1.bounds and v1.bounds.idle and v1.bounds.idle[1])

	if idle then
		local SpellbladeVortex = require("src.game.projectiles").spellblade_vortex
		local px, py = SpellbladeVortex.spritePoint(bf, unit, v1, idle.x, idle.y, a1, true)
		local px2, py2 = SpellbladeVortex.spritePoint(bf, unit, v1, idle.x + idle.w, idle.y + idle.h, a1, true)

		return math.min(px, px2), math.min(py, py2), math.max(px, px2), math.max(py, py2)
	end

	local bodyColX = unit._bodyColX or unit.colX
	local bodyColY = unit._bodyColY or unit.colY
	local bodyColW = unit._bodyColW or unit.colW
	local bodyColH = unit._bodyColH or unit.colH

	if bodyColX and bodyColY and bodyColW and bodyColH then
		return bodyColX, bodyColY, bodyColX + bodyColW, bodyColY + bodyColH
	end
end

function M.closeEnough(bf, unit, enemy)
	if not unit or not enemy then
		return false
	end

	local v1, v2, v3, v4 = fn1(bf, unit, false)
	local v5, v6, v7, v8 = fn1(bf, enemy, true)

	return v1 ~= nil and v5 ~= nil and math.min(v3, v7) + M.gap >= math.max(v1, v5) and math.min(v4, v8) >= math.max(v2, v6)
end

function M.approachStep(a1, unit, unit2, a2, a3)
	if not M.matches(unit) then
		return a2, a3
	end

	local v1, v2, v3 = fn1(a1, unit, false)
	local v4, v5, v6 = fn1(a1, unit2, true)

	if not v1 or not v4 then
		return a2, a3
	end

	local minimumGap = math.max(0, math.max(v1, v4) - math.min(v3, v6) - M.minimumGap)

	return math.max(-minimumGap, math.min(minimumGap, a2)), a3
end

function M.slack(bf, unit)
	local unitAssetForAlly = bf:getUnitAssetForAlly(unit)

	if not unitAssetForAlly then
		return M.contactSlack
	end

	local SpellbladeVortex = require("src.game.projectiles").spellblade_vortex
	local v1 = SpellbladeVortex.spritePoint(bf, unit, unitAssetForAlly, 0, 0, false)
	local v2 = SpellbladeVortex.spritePoint(bf, unit, unitAssetForAlly, 1, 0, false)

	return M.contactSlack * math.abs(v2 - v1)
end

function M.touches(bf, unit, enemy, a1, a2, a3)
	local v1 = (unit._attackFacing or unit.facing or 1) < 0 and -1 or 1

	if ((enemy.x or 0) - (unit.x or 0)) * v1 < 0 then
		return false
	end

	local unitAssetForEnemy = bf:getUnitAssetForEnemy(enemy)

	if not unitAssetForEnemy or not unitAssetForEnemy.imageData then
		return not M.limit(unit) and M.closeEnough(bf, unit, enemy)
	end

	return sprite_basic_mask.touches(bf, unit, enemy, M.frame, nil, nil, nil, a1, a2, a3) or sprite_basic_mask.touches(bf, unit, enemy, M.frame, M.slack(bf, unit), nil, nil, a1, a2, a3)
end

function M.canStart(bf, unit, enemy)
	if not M.closeEnough(bf, unit, enemy) then
		return false
	end

	local unitAssetForEnemy = bf:getUnitAssetForEnemy(enemy)

	if not unitAssetForEnemy or not unitAssetForEnemy.imageData then
		return not M.limit(unit)
	end

	if not M.touches(bf, unit, enemy, nil, nil, true) then
		return false
	end

	for i in ipairs(unitAssetForEnemy.quads and unitAssetForEnemy.quads.idle or {}) do
		if not M.touches(bf, unit, enemy, "idle", i, true) then
			return false
		end
	end

	return true
end

function M.targets(bf, unit, a1, fn)
	local v1 = M.limit(unit) or M.matches(unit) and 1

	if not v1 then
		return {}
	end

	local candidates = {}
	local seen = {}

	for i, enemy in ipairs(bf.enemies or {}) do
		if not seen[enemy] and enemy.alive and not enemy.dying and (enemy.hp or 0) > 0 and (not fn or fn(enemy, unit, bf)) and require("src.game.combat").stage6_rift.targetAllowed(bf, unit, enemy) and M.touches(bf, unit, enemy) then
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

	local v2 = {}

	for j = 1, math.min(v1, #candidates) do
		v2[j] = candidates[j].target
	end

	return v2
end

return M
