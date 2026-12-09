-- Submodule: src.game.projectiles.flame_descent

local M = {}

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and (unit.hp or 0) > 0
end

function M.launch(bf, unit, a1, a2, a3)
	local v1, v2 = require("src.ui.effects").fire_spirit_burst.anchor(bf, a1)
	local v3 = a2.colX and a2.colX + a2.colW * 0.5 or a2.x
	local v4 = a2.colY and a2.colY + a2.colH * 0.5 or a2.y
	local v5 = v3 - v1
	local v6 = v4 - v2
	local dist = math.sqrt(v5 * v5 + v6 * v6)

	if not (dist > 0.001) then
		v5, v6 = unit.facing or 1, 0
	else
		v5, v6 = v5 / dist, v6 / dist
	end

	local allySize32 = bf.ui and bf.ui.battle and bf.ui.battle.allySize32 or 32
	local awakeningSkillScale = require("src.game.awakening").skillScale(unit)
	local v7 = {
		alive = true,
		traveled = 0,
		holdSpawnPosition = true,
		side = "ally",
		age = 0,
		flameDescent = true,
		speed = 170,
		battleSkillDamage = true,
		kind = "projectile",
		basicAttack = false,
		owner = unit,
		awakeningCast = unit._awakening and unit._awakening.cast,
		chainCast = require("src.game.combat").chain_casting.capture(unit),
		spirit = a1,
		x = v1,
		y = v2,
		dirX = v5,
		dirY = v6,
		radius = 10 * allySize32 / 32 * awakeningSkillScale,
		awakeningScale = awakeningSkillScale,
		pixel = math.max(1, math.floor(allySize32 / 32 + 0.5)),
		maxTravel = math.max(160, dist + 55) * (require("src.game.awakening").isV10(unit) and 1 or awakeningSkillScale),
		dmg = a3 * 1.1,
		burnATK = a1.dmg or 18,
		hitTargets = {},
		awakeningPoint = a2.awakeningPoint and {
			x = v3,
			y = v4,
			distance = dist
		} or nil
	}

	bf.projectiles = bf.projectiles or {}
	bf.projectiles[#bf.projectiles + 1] = v7

	return v7
end

function M.overlaps(fx, enemy)
	local colX = enemy.colX or enemy.x - 8
	local colY = enemy.colY or enemy.y - 8
	local colW = enemy.colW or 16
	local colH = enemy.colH or 16
	local v1 = math.max(colX, math.min(colX + colW, fx.x))
	local v2 = math.max(colY, math.min(colY + colH, fx.y))

	return (v1 - fx.x)^2 + (v2 - fx.y)^2 <= fx.radius^2
end

function M.explode(bf, opts, fn, fn2, enemy)
	if not opts.alive then
		return
	end

	opts.alive = false

	require("src.ui.effects").flame_descent.burst(bf, opts.x, opts.y, opts.pixel, opts.awakeningScale)

	if not enemy and not opts.awakeningPoint then
		return
	end

	local list = {}
	local v1 = 45 * (opts.awakeningScale or 1)

	for i, unit in ipairs(bf.enemies or {}) do
		if isUnitAlive(unit) and fn(unit, opts.owner, bf) then
			local dx = unit.x - opts.x
			local dy = unit.y - opts.y
			local distSq = dx * dx + dy * dy

			if unit == enemy or distSq <= v1 * v1 then
				list[#list + 1] = {
					e = unit,
					d = unit == enemy and -1 or distSq
				}
			end
		end
	end

	table.sort(list, function(a, b)
		return a.d < b.d
	end)

	for j = 1, math.min(3, #list) do
		local v2 = list[j].e

		if not opts.hitTargets[v2] then
			opts.hitTargets[v2] = true

			fn2(v2, opts.dmg, opts.owner, nil, {
				battleSkillDamage = true,
				awakeningCast = opts.awakeningCast,
				projectile = opts,
				chainCast = opts.chainCast or false
			})
			require("src.game.unit_abilities").flame_call.applyBurn(v2, opts.spirit, opts.burnATK)
		end
	end
end

function M.update(bf, unit, a1, fn, fn2)
	if not unit.alive or a1 <= 0 then
		return
	end

	if unit.holdSpawnPosition then
		unit.holdSpawnPosition = nil

		return
	end

	local v1 = a1

	while v1 > 1e-09 and unit.alive do
		local speed = math.min(v1, 1 / unit.speed)

		v1 = v1 - speed
		unit.age = unit.age + speed

		local traveled = math.min(unit.speed * speed, unit.maxTravel - unit.traveled)

		unit.x = unit.x + unit.dirX * traveled
		unit.y = unit.y + unit.dirY * traveled
		unit.traveled = unit.traveled + traveled

		for i, unit2 in ipairs(bf.enemies or {}) do
			if isUnitAlive(unit2) and fn(unit2, unit.owner, bf) and M.overlaps(unit, unit2) then
				M.explode(bf, unit, fn, fn2, unit2)

				break
			end
		end

		if unit.alive and unit.awakeningPoint and unit.traveled >= unit.awakeningPoint.distance then
			unit.x = unit.awakeningPoint.x
			unit.y = unit.awakeningPoint.y

			M.explode(bf, unit, fn, fn2)
		end

		if unit.alive and unit.traveled >= unit.maxTravel - 1e-09 then
			M.explode(bf, unit, fn, fn2)
		end
	end
end

return M
