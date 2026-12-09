-- Submodule: src.game.unit_abilities.combustion_blast

local M = {}

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and not unit._venomMawSwallowed
end

local function fn1(bf, unit, fn)
	local range = tonumber(unit.skill and unit.skill.range) or 135
	local v1
	local v2 = range * range

	for i, unit2 in ipairs(bf.enemies or {}) do
		if isUnitAlive(unit2) and fn(unit2, unit, bf) then
			local v3 = (unit2.x or 0) - (unit.x or 0)
			local v4 = (unit2.y or 0) - (unit.y or 0)
			local distSq = v3 * v3 + v4 * v4

			if distSq <= v2 then
				v1, v2 = unit2, distSq
			end
		end
	end

	return v1
end

local function fn2(unit)
	local skill = unit.skill

	skill.state, skill.active, skill.combustionCast, skill.cdT = nil, false, nil, require("src.game.combat").chain_casting.reset(skill)
	unit._casting, unit._suppressAttack = false, false
	unit._forceAnim, unit._forceAnimT = nil, 0
end

function M.updateCast(bf, unit, dt, fn)
	local skill = unit.skill

	if skill.state == "active" then
		if not isUnitAlive(unit) or not unit.anim or unit.anim.name ~= "attack3" or not skill.combustionCast then
			fn2(unit)

			return
		end

		unit._casting, unit._suppressAttack = true, true
		unit._forceAnim, unit._forceAnimT = "attack3", math.max(0.2, dt + 0.1)

		return
	end

	skill.cdT = (skill.cdT or 0) + dt

	if skill.cdT < (skill.cd or 6) then
		return
	end

	skill.ready = true

	local target = fn1(bf, unit, fn)

	if not isUnitAlive(unit) or not target or not unit.anim then
		return
	end

	require("src.game.combat").chain_casting.begin(unit)

	skill.state, skill.active, skill.ready, skill.cdT = "active", true, false, require("src.game.combat").chain_casting.reset(skill)
	skill.combustionCast = {
		fired = false,
		target = target
	}
	unit._pendingWarriorHit = nil
	unit._casting, unit._suppressAttack = true, true
	unit._forceAnim, unit._forceAnimT = "attack3", math.max(0.2, dt + 0.1)
	unit.anim.name, unit.anim.frame, unit.anim.t, unit.anim.reverse = "attack3", 1, 0
	unit.facing = (target.x or 0) >= (unit.x or 0) and 1 or -1
end

function M.onAnimation(bf, unit, a1, a2, a3, fn)
	local skill = unit.skill
	local combustionCast = skill and skill.combustionCast

	if not isUnitAlive(unit) or not combustionCast or skill.state ~= "active" or not unit.anim or unit.anim.name ~= "attack3" then
		return
	end

	if (unit.anim.frame or 1) >= 7 and not combustionCast.fired then
		unit.anim.frame, unit.anim.t = 7, 0
		combustionCast.fired = true

		local target = combustionCast.target
		local range = tonumber(skill.range) or 135

		if not isUnitAlive(target) or not fn(target, unit, bf) or ((target.x or 0) - (unit.x or 0))^2 + ((target.y or 0) - (unit.y or 0))^2 > range * range then
			target = fn1(bf, unit, fn)
		end

		if target then
			require("src.game.projectiles").combustion_blast_projectile.launch(bf, unit, a1, a2, target, a3)
		end
	end

	if (unit.anim.frame or 1) > (a1 and a1.animations and a1.animations.attack3 and a1.animations.attack3.frames or 10) then
		fn2(unit)
	end
end

local s1 = {
	"_flameEruptionBurn",
	"firebreatherBurn",
	"dragonkinBurn",
	"doomDragonBurn"
}

function M.consumeBurn(unit)
	local v1 = false

	for i, item in ipairs(s1) do
		local v2 = unit[item]

		if v2 and (tonumber(v2.t) or 0) > 0 then
			v1 = true
		end
	end

	if v1 then
		for j, item2 in ipairs(s1) do
			unit[item2] = nil
		end
	end

	return v1
end

function M.impact(bf, skill, a1, fn, fn3)
	if skill._combustionApplied then
		return
	end

	skill._combustionApplied = true

	local v1 = {
		a1
	}
	local list = {}

	for i, unit in ipairs(bf.enemies or {}) do
		if unit ~= a1 and isUnitAlive(unit) and fn3(unit, skill.owner, bf) then
			local v2 = (unit.x or 0) - (a1.x or 0)
			local v3 = (unit.y or 0) - (a1.y or 0)
			local distSq = v2 * v2 + v3 * v3

			if distSq <= (skill.splashRadius or 65)^2 then
				list[#list + 1] = {
					unit = unit,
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

	for j = 1, math.min(#list, require("src.game.combat").branching_bloom.limit(bf, skill.owner, skill.maxTargets or 3) - 1) do
		v1[#v1 + 1] = list[j].unit
	end

	require("src.game.awakening").skillCircle(bf, skill.owner, a1, skill.splashRadius or 65, skill.maxTargets or 3, v1)

	bf.vfx = bf.vfx or {}

	for k, unit2 in ipairs(v1) do
		if isUnitAlive(unit2) and not require("src.game.combat").branching_bloom.extra(bf, skill.owner, k, skill.maxTargets or 3, unit2, skill.dmg, fn) then
			local v4 = M.consumeBurn(unit2)

			fn(unit2, skill.dmg or 0, skill.owner, nil, {
				battleSkillDamage = true,
				chainCast = skill.chainCast or false
			})

			if v4 then
				require("src.ui.effects").combustion_blast.burst(bf, unit2)

				if isUnitAlive(unit2) then
					fn(unit2, (skill.baseATK or 0) * (skill.explosionMul or 0.8), skill.owner, nil, {
						battleSkillDamage = true,
						chainCast = skill.chainCast or false
					})
				end
			elseif isUnitAlive(unit2) then
				require("src.game.unit_abilities").flame_eruption.applyBurn(unit2, skill.owner, skill.baseATK or 0, skill.chainCast or false)
			end
		end
	end
end

return M
