-- Submodule: src.game.projectiles.hunters_lens

local M = {}
local s1 = {
	GrenadierExplosion = true,
	GrenadierBomb = true,
	AssaultBarrierAttack = true,
	StormBlade = true,
	BladeWaveFrankenstein = true,
	BladeWave = true,
	ShadowSorcererAttack2 = true,
	PierceProjectile = true,
	AbyssArrow2 = true,
	ObserverLaser = true,
	DarkOrbCrash = true,
	ArcaneOrb = true
}

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and (tonumber(unit.hp) or 0) > 0
end

local function fn1(enemy)
	return enemy.colX and enemy.colW and enemy.colX + enemy.colW * 0.5 or enemy.x or 0, enemy.colY and enemy.colH and enemy.colY + enemy.colH * 0.5 or enemy.y or 0
end

function M.attach(self, opts, target)
	if not self or not opts or not opts.alive or opts.kind ~= "arrow" or opts.side ~= "ally" or opts.basicAttack ~= true or not isUnitAlive(target) then
		return false
	end

	if opts.battleSkillDamage or opts.visualOnly or opts.anchoredLaser or opts.grenadierBomb or opts.explosionRadius or opts.splashRadius or opts.beam or opts.laser or (tonumber(opts.maxTargets) or 1) > 1 or s1[opts.asset] then
		return false
	end

	for i, item in ipairs(self.ui and self.ui._itemPurchased or {}) do
		if item.key == "HuntersLens" then
			opts._huntersLens = {
				target = target,
				radius = item.retargetRadius or 90,
				bonus = require("src.game.item").levelValue(item, "retargetDamageBonus", item.retargetDamageBonus or {
					0.2,
					0.35,
					0.5
				})
			}

			return true
		end
	end

	return false
end

function M.update(bf, unit, fn, fn2)
	local huntersLens = unit and unit._huntersLens

	if not huntersLens or not unit.alive or unit.side ~= "ally" or (unit.life or 0) <= 0 or unit.spineReflected or unit.crescentRaiderDeflected or unit.visualOnly or unit.state == "dying" or unit.state == "post_hit_travel" or unit.didDamage or unit.basicAttackCounted or next(unit.hitTargets or {}) then
		return false
	end

	if not huntersLens.searched then
		if isUnitAlive(huntersLens.target) then
			return false
		end

		huntersLens.searched = true

		local v1
		local v2 = (huntersLens.radius or 90)^2

		for i, unit2 in ipairs(bf.enemies or {}) do
			if unit2 ~= huntersLens.target and isUnitAlive(unit2) and unit2.side ~= "ally" and not unit2._tricksterCharm and not unit2.isUndyingSoul and not unit2._venomMawSwallowed and (not fn or fn(unit2, unit.owner, bf)) then
				local v3, v4 = fn1(unit2)
				local v5 = v3 - (unit.x or 0)
				local v6 = v4 - (unit.y or 0)
				local distSq = v5 * v5 + v6 * v6

				if distSq <= v2 and (not v1 or distSq < v2) then
					v1, v2 = unit2, distSq
				end
			end
		end

		if not v1 then
			return false
		end

		huntersLens.target, huntersLens.redirected = v1, true

		if fn2 then
			fn2(bf, "HuntersLens", false)
		end
	end

	if not huntersLens.redirected or not isUnitAlive(huntersLens.target) or fn and not fn(huntersLens.target, unit.owner, bf) then
		return false
	end

	local v7, v8 = fn1(huntersLens.target)
	local v9 = v7 - (unit.x or 0)
	local v10 = v8 - (unit.y or 0)
	local dist = math.sqrt(v9 * v9 + v10 * v10)
	local v11 = math.sqrt((unit.vx or 0)^2 + (unit.vy or 0)^2)

	if dist > 0.0001 and v11 > 0 then
		unit.dirX, unit.dirY = v9 / dist, v10 / dist
		unit.vx, unit.vy = unit.dirX * v11, unit.dirY * v11
		unit.rot = math.atan2(unit.dirY, unit.dirX)
	end

	return true
end

function M.damage(target, a1, damage)
	local huntersLens = target and target._huntersLens

	if huntersLens and huntersLens.redirected and a1 == huntersLens.target and target.side == "ally" and not target.spineReflected and not target.crescentRaiderDeflected then
		return damage * (1 + (huntersLens.bonus or 0))
	end

	return damage
end

return M
