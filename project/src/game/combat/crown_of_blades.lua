-- Submodule: src.game.combat.crown_of_blades

local M = {
	attackTiming = {
		cutEnd = 0.22,
		duration = 0.6,
		returnStart = 0.28,
		cutStart = 0.14,
		hitTime = 0.18
	}
}

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and (unit.hp or 0) > 0
end

function M.beginBattle(bf)
	bf._crownOfBlades = nil

	local v1

	for i, item in ipairs(bf.ui and bf.ui._itemPurchased or {}) do
		if item.key == "CrownOfBlades" then
			v1 = item

			break
		end
	end

	if not v1 then
		return
	end

	local owner
	local v2

	for j, unit in ipairs(bf.allies or {}) do
		if isUnitAlive(unit) and unit.side == "ally" and not unit.isSummon and not unit.isShadowMinion and not unit.isFireSpirit and not unit.isUndyingSoul and not unit.isTower and not unit.isClone then
			local rosterIndex = bf.rosterUnits and bf.rosterUnits[unit.rosterIndex]
			local absorbLV = tonumber(unit.absorbLV or rosterIndex and rosterIndex.absorbLV) or 1

			if not owner or v2 < absorbLV then
				owner, v2 = unit, absorbLV
			end
		end
	end

	if owner then
		bf._crownOfBlades = {
			spawnTime = 0,
			time = 0,
			owner = owner,
			bladeDamage = require("src.game.item").levelValue(v1, "bladeDamage", v1.bladeDamage or 0.3),
			blades = {
				{
					cooldown = 1.5
				},
				{
					cooldown = 1.65
				}
			},
			source = {
				isItemEffect = true,
				side = "ally",
				itemKey = "CrownOfBlades",
				_itemOwner = owner
			}
		}

		if _G.__slotTriggerItemPanelEffect then
			__slotTriggerItemPanelEffect(bf, "CrownOfBlades", true)
		end
	end
end

function M.canAct(bf, unit)
	return isUnitAlive(unit) and bf.mode == "battle" and not bf.gameOver and not bf._judgementIntroLockActive and (bf.timeStopT or 0) <= 0 and not unit._suppressAttack and not unit._oathHelmStone and not unit._caveBasiliskPetrified and not unit._venomMawSwallowed and not unit._venomMawTransition and not unit._succubusCharm and not unit._wastelandPiperCharm and (unit.stunT or 0) <= 0 and (unit.fearT or 0) <= 0 and (unit._frostSpikeFreezeT or 0) <= 0 and not unit._starJudgeScaleAirborne
end

function M.update(bf, a1, fn, distFn, distFn2, fn2)
	local crownOfBlades = bf._crownOfBlades

	if not crownOfBlades or bf.mode ~= "battle" or bf.gameOver then
		return
	end

	if not isUnitAlive(crownOfBlades.owner) then
		bf._crownOfBlades = nil

		return
	end

	if (bf.timeStopT or 0) <= 0 then
		crownOfBlades.spawnTime = math.min(0.9, (crownOfBlades.spawnTime or 0) + math.max(0, a1 or 0))
	end

	if not M.canAct(bf, crownOfBlades.owner) then
		return
	end

	a1 = math.max(0, a1 or 0)

	if a1 <= 0 then
		return
	end

	crownOfBlades.time = crownOfBlades.time + a1

	local owner = crownOfBlades.owner

	local function fn1(unit)
		return unit and unit.side == "enemy" and fn(unit, owner, bf) and distFn(owner, unit) and distFn2(owner, unit) <= 4225
	end

	local function fn3(a2)
		local v1
		local v2
		local v3

		for j, unit in ipairs(bf.enemies or {}) do
			if fn1(unit) then
				v3 = v3 or unit

				local v4 = distFn2(owner, unit)

				if unit ~= a2 and (not v1 or v4 < v2) then
					v1, v2 = unit, v4
				end
			end
		end

		return v1 or v3
	end

	for i, blade in ipairs(crownOfBlades.blades) do
		blade.cooldown = math.max(0, blade.cooldown - a1)

		if blade.attack then
			local attack = blade.attack

			attack.t = attack.t + a1

			if not attack.hit and fn1(attack.target) then
				attack.x, attack.y = attack.target.x, attack.target.y
			end

			if not attack.hit and attack.t >= M.attackTiming.hitTime then
				attack.hit = true

				if fn1(attack.target) then
					crownOfBlades.source.x, crownOfBlades.source.y = owner.x, owner.y

					local dmg = math.max(0, (owner.dmg or 0) * (owner._dmgBuffMul or 1) * (owner._forestDmgMul or 1))

					fn2(attack.target, dmg * (crownOfBlades.bladeDamage or 0.3), crownOfBlades.source, nil, {
						basicAttack = false,
						itemDamage = true,
						battleSkillDamage = false
					})
				end
			end

			if attack.t >= M.attackTiming.duration then
				blade.attack = nil
			end
		end

		if not blade.attack and blade.cooldown <= 0 then
			local blades = crownOfBlades.blades[3 - i]
			local target = fn3(blades.attack and blades.attack.target or blades.lastTarget)

			if target then
				blade.attack = {
					t = 0,
					target = target,
					x = target.x,
					y = target.y
				}
				blade.lastTarget, blade.cooldown = target, 1.5
			end
		end
	end
end

return M
