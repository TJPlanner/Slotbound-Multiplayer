-- Submodule: src.game.combat.rift_star

local stage6_rift = require("src.game.combat.stage6_rift")

local M = {}

local function fn1(a1)
	for i, item in ipairs(a1 and a1.ui and a1.ui._itemPurchased or {}) do
		if item.key == "RiftStar" or tostring(item.id) == "84" then
			return item
		end
	end
end

M.owned = fn1

function M.ratios(a1)
	local v1 = fn1(a1)

	if not v1 then
		return 0, 0
	end

	local Item = require("src.game.item")
	local byId = Item.getById("84") or v1
	local v2 = tonumber(Item.levelValue(v1, "allyCut", byId.allyCut or 0.25)) or 0
	local v3 = tonumber(Item.levelValue(v1, "enemyBonus", byId.enemyBonus or 0.25)) or 0

	return math.max(0, math.min(1, v2)), math.max(0, v3)
end

function M.leftOut(target)
	return target.isBoss == true or target.isFinalBoss == true or target.finalBoss == true or target._stage6CrossLane == true or target.starJudgeProjectile or target.riftCenterLane or target._starJudgeScaleAirborne or require("src.game.enemy_skills").twin_star_lords.matches(target)
end

function M.across(a1, a2, target)
	if not a2 or not target or not tonumber(a2.x) or not tonumber(target.x) or M.leftOut(target) then
		return false
	end

	if a2._stage6CrossLane == true or stage6_rift.entityStandingOnRift(a1, a2) then
		return stage6_rift.entityLane(a1, target) ~= nil
	end

	local v1 = stage6_rift.entityLane(a1, a2)
	local v2 = stage6_rift.entityLane(a1, target)

	return v1 ~= nil and v2 ~= nil and v1 ~= v2
end

local function fn2(target, opts)
	opts = opts or {}

	return not target.isPoison and not target.isFirebreatherBurn and not target.isDragonkinBurn and not target.isDamageOverTime and not opts.dot and not opts.poison and not opts.bleed and not opts.burn and not opts.damageOverTime and not opts.hpCost and not opts.hpLoss and not opts.selfDamage and not opts.healthCost and not opts.factionAbyssShared and not opts.sharedDamage and not opts.damageShared
end

function M.reduction(a1, unit, target, opts)
	if not unit or unit.side ~= "ally" or not target or target.side ~= "enemy" then
		return 0
	end

	local v1 = M.ratios(a1)

	if v1 <= 0 or not fn2(target, opts) or not M.across(a1, unit, target) then
		return 0
	end

	return v1
end

function M.damage(a1, target, damage, target2, opts)
	if not target or target.side ~= "enemy" or not target2 or target2.side ~= "ally" then
		return damage
	end

	local v1, v2 = M.ratios(a1)

	if v2 <= 0 or not fn2(target2, opts) or not M.across(a1, target2, target) then
		return damage
	end

	return (tonumber(damage) or 0) * (1 + v2)
end

return M
