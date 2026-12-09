-- Submodule: src.game.combat.branching_bloom

local M = {
	ratio = function(a1, unit, a2)
		if not a1 or a1.mode ~= "battle" or not unit or unit.side ~= "ally" or unit.isSummon or unit.isClone or unit.isShadowMinion or unit.isFireSpirit or unit.isFlameSpirit or unit.isHusk or unit.isUndyingSoul or unit._itemOwner then
			return 0
		end

		local definitions = a2 and require("src.data.skill").definitions[a2] or unit.primarySkillDef or unit.skill and require("src.data.skill").definitions[unit.skill._skillDataId]

		if not definitions then
			return 0
		end

		local category = definitions.category or ""
		local runtime = definitions.runtime or {}
		local effects = definitions.effects or {}

		if (tonumber(definitions.maxTargets or runtime.maxTargets) or 0) < 2 or not (definitions.target or ""):find("enemy", 1, true) or not category:find("attack", 1, true) and not category:find("aoe", 1, true) or category:find("summon", 1, true) or category:find("heal", 1, true) or effects.shieldMaxHpRatio or effects.shieldDuration or runtime.shieldMaxHpRatio then
			return 0
		end

		for i, item in ipairs(a1.ui and a1.ui._itemPurchased or {}) do
			if item.key == "BranchingBloom" then
				return require("src.game.item").levelValue(item, "extraTargetDamageRatio", require("src.game.item").getById("52").extraTargetDamageRatio)
			end
		end

		return 0
	end
}

function M.limit(a1, a2, a3, a4)
	return a3 + (M.ratio(a1, a2, a4) > 0 and 1 or 0)
end

function M.extra(bf, unit, a1, a2, target, a3, fn, a4)
	a2 = a2 or 1

	if a1 <= a2 then
		return false
	end

	local ratio = M.ratio(bf, unit, a4)

	if ratio > 0 and a1 == a2 + 1 and target and target.alive and not target.dying then
		local v1 = {
			side = "ally",
			alive = unit.alive,
			x = unit.x,
			y = unit.y,
			dmg = unit.dmg,
			_itemOwner = unit,
			stage6Lane = unit.stage6Lane
		}

		fn(target, math.max(0, (tonumber(a3) or 0) * ratio), v1, nil, {
			battleSkillDamage = true,
			basicAttack = false,
			itemDamage = true,
			branchingBloom = true,
			itemKey = "BranchingBloom"
		})

		if _G.__slotTriggerItemPanelEffect then
			__slotTriggerItemPanelEffect(bf, "BranchingBloom", false)
		end
	end

	return true
end

function M.prepareProjectile(a1, skill)
	if skill._bloomPrepared then
		return
	end

	skill._bloomPrepared = true

	if not skill.battleSkillDamage or skill.basicAttack or M.ratio(a1, skill.owner) <= 0 then
		return
	end

	if skill.pierce then
		skill._bloomBase = (skill.pierce.additionalHits or 0) + 1
		skill.pierce.additionalHits = (skill.pierce.additionalHits or 0) + 1
	elseif skill.asset == "PiercingThrustProjectile" then
		skill._bloomBase = 2
		skill.pierce = {
			additionalHits = 1
		}
	elseif skill.asset == "ElfKnightSword" or skill.asset == "BladeWave" or skill.asset == "StormBlade" then
		skill._bloomBase = skill.maxTargets or 2
		skill.maxTargets = skill._bloomBase + 1
	end

	if skill._bloomBase then
		skill.hitTargets = skill.hitTargets or {}
	end
end

function M.projectileExtra(bf, a1, target, a2, fn)
	a1._branchingBloomHit = false

	if a1._bloomVolleyBonus then
		a1._branchingBloomHit = true

		if not a1._bloomVolleySpent and target == a1.targetOnly then
			a1._bloomVolleySpent = true

			M.extra(bf, a1.owner, 2, 1, target, a2, fn)
		end

		return true
	end

	if not a1._bloomBase then
		return false
	end

	local v1 = 1

	for i in pairs(a1.hitTargets or {}) do
		if i ~= target then
			v1 = v1 + 1
		end
	end

	a1._branchingBloomHit = M.extra(bf, a1.owner, v1, a1._bloomBase, target, a2, fn)

	return a1._branchingBloomHit
end

function M.volley(bf, unit, a1, a2, fn)
	if M.ratio(bf, unit) <= 0 then
		return
	end

	local projectiles = bf.projectiles[a1]

	if not projectiles then
		return
	end

	local list = {}
	local attackFacing = unit._attackFacing or unit.facing or 1

	for i, enemy in ipairs(bf.enemies or {}) do
		if enemy.alive and not enemy.dying and (not fn or fn(enemy, unit, bf)) then
			local v1 = (enemy.x or 0) - (unit.x or 0)
			local v2 = (enemy.y or 0) - (unit.y or 0)
			local distSq = v1 * v1 + v2 * v2

			if distSq <= 22500 and v1 * attackFacing >= 0 and (distSq < 0.001 or v1 * attackFacing / math.sqrt(distSq) >= math.cos(math.pi * 0.3)) then
				list[#list + 1] = {
					enemy = enemy,
					d2 = distSq,
					index = i
				}
			end
		end
	end

	table.sort(list, function(a, b)
		if a.d2 == b.d2 then
			return a.index < b.index
		end

		return a.d2 < b.d2
	end)

	local v3 = list[a2 - a1 + 2]
	local enemy2 = v3 and v3.enemy
	local v4 = math.sqrt((projectiles.vx or 0)^2 + (projectiles.vy or 0)^2)
	local rot = projectiles.rot or 0

	for j = a1, a2 do
		local projectiles2 = bf.projectiles[j]

		projectiles2._bloomReservedTarget = enemy2

		if math.sin(projectiles2.rot or 0) < math.sin(rot) then
			rot = projectiles2.rot or 0
		end
	end

	local v5 = rot - attackFacing * math.pi / 12
	local v6 = {
		maxTargets = 1,
		alive = true,
		_bloomPrepared = true,
		side = "ally",
		_bloomVolleyBonus = true,
		battleSkillDamage = true,
		basicAttack = false,
		animT = 0,
		frame = 1,
		kind = projectiles.kind,
		asset = projectiles.asset,
		x = projectiles.x,
		y = projectiles.y,
		vx = math.cos(v5) * v4,
		vy = math.sin(v5) * v4,
		rot = v5,
		scale = projectiles.scale,
		owner = unit,
		dmg = projectiles.dmg,
		hitTargets = {},
		life = projectiles.life or 2,
		targetOnly = enemy2,
		visualOnly = not enemy2
	}

	if enemy2 then
		local v7 = enemy2.colX and enemy2.colX + (enemy2.colW or 0) * 0.5 or enemy2.x
		local v8 = enemy2.colY and enemy2.colY + (enemy2.colH or 0) * 0.5 or enemy2.y
		local v9 = math.sqrt((v7 - projectiles.x)^2 + (v8 - projectiles.y)^2)

		v6._bloomFlight = {
			t = 0,
			x = projectiles.x,
			y = projectiles.y,
			dur = math.max(0.12, v9 / math.max(1, v4)),
			face = attackFacing
		}
	end

	bf.projectiles[#bf.projectiles + 1] = v6

	return v6
end

function M.updateVolleyProjectile(a1, unit, a2, fn)
	local bloomFlight = unit._bloomFlight

	if not bloomFlight or not unit.alive or a2 <= 0 then
		return
	end

	local targetOnly = unit.targetOnly

	if not targetOnly or not targetOnly.alive or targetOnly.dying or not fn(targetOnly, unit.owner, a1) then
		unit._bloomFlight = nil
		unit.visualOnly = true

		return
	end

	bloomFlight.t = math.min(bloomFlight.dur, bloomFlight.t + a2)

	local v1 = bloomFlight.t / bloomFlight.dur
	local v2 = targetOnly.colX and targetOnly.colX + (targetOnly.colW or 0) * 0.5 or targetOnly.x
	local v3 = targetOnly.colY and targetOnly.colY + (targetOnly.colH or 0) * 0.5 or targetOnly.y
	local v4 = bloomFlight.x + (v2 - bloomFlight.x) * v1
	local v5 = bloomFlight.y + (v3 - bloomFlight.y) * v1 - math.sin(math.pi * v1) * 16

	unit.vx, unit.vy = (v4 - unit.x) / a2, (v5 - unit.y) / a2

	if math.abs(unit.vx) + math.abs(unit.vy) > 0.001 then
		unit.rot = math.atan2(unit.vy, unit.vx)
	end
end

function M.nearby(bf, unit, a1, a2, fn, fn2, a3)
	if M.ratio(bf, unit) <= 0 then
		return
	end

	local target
	local huge = math.huge

	for i, enemy in ipairs(bf.enemies or {}) do
		if not a1[enemy] and fn(enemy, unit, bf) then
			local v1 = (enemy.x or 0) - (unit.x or 0)
			local v2 = (enemy.y or 0) - (unit.y or 0)
			local distSq = v1 * v1 + v2 * v2

			if distSq <= a3 * a3 and distSq < huge then
				target, huge = enemy, distSq
			end
		end
	end

	if target then
		M.extra(bf, unit, 2, 1, target, a2, fn2)
	end
end

return M
