-- Submodule: src.game.unit_abilities.flame_eruption

local M = {}

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and not unit._venomMawSwallowed
end

local function fn1(bf, unit, fn)
	local list = {}
	local radius = unit.skill.radius or 110

	for i, unit2 in ipairs(bf.enemies or {}) do
		if isUnitAlive(unit2) and fn(unit2, unit, bf) then
			local v1 = (unit2.x or 0) - (unit.x or 0)
			local v2 = (unit2.y or 0) - (unit.y or 0)
			local distSq = v1 * v1 + v2 * v2

			if distSq <= radius * radius then
				list[#list + 1] = {
					unit = unit2,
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

	return list
end

function M.updateCast(bf, unit, dt, fn)
	local skill = unit.skill

	if skill.state == "active" then
		if not unit.anim or unit.anim.name ~= "attack2" or not skill.flameCast then
			skill.state, skill.active, skill.flameCast, skill.cdT = nil, false, nil, require("src.game.combat").chain_casting.reset(skill)
			unit._casting, unit._suppressAttack = false, false
			unit._forceAnim, unit._forceAnimT = nil, 0

			return
		end

		unit._casting, unit._suppressAttack = true, true
		unit._forceAnim, unit._forceAnimT = "attack2", math.max(0.2, dt + 0.1)

		return
	end

	skill.cdT = (skill.cdT or 0) + dt

	if skill.cdT < (skill.cd or 5) then
		return
	end

	skill.ready = true

	local v1 = fn1(bf, unit, fn)

	if #v1 == 0 or not unit.anim then
		return
	end

	require("src.game.combat").chain_casting.begin(unit)

	skill.state, skill.active, skill.ready, skill.cdT = "active", true, false, require("src.game.combat").chain_casting.reset(skill)
	skill.flameCast = {
		frame = 1,
		fired = false
	}
	unit._pendingWarriorHit = nil
	unit._casting, unit._suppressAttack = true, true
	unit._forceAnim, unit._forceAnimT = "attack2", math.max(0.2, dt + 0.1)
	unit.anim.name, unit.anim.frame, unit.anim.t, unit.anim.reverse = "attack2", 1, 0
	unit.facing = (v1[1].unit.x or 0) >= (unit.x or 0) and 1 or -1
end

function M.applyBurn(unit, source, a1, chainCast, a2)
	if require("src.game.combat").status_effects.blindMiss(source) then
		return
	end

	local effects = source.primarySkillDef and source.primarySkillDef.effects or {}
	local burnDuration = effects.burnDuration or 3
	local flameEruptionBurn = unit._flameEruptionBurn

	if flameEruptionBurn and flameEruptionBurn.t > 0 then
		flameEruptionBurn.t = burnDuration

		if not a2 then
			require("src.game.awakening").burnStart(source._awakeningBattle, source, unit, flameEruptionBurn)
		end

		return flameEruptionBurn
	end

	if chainCast == nil then
		chainCast = require("src.game.combat").chain_casting.capture(source)
	end

	local v1 = {
		visualT = 0,
		tickT = 0,
		fresh = true,
		t = burnDuration,
		source = source,
		chainCast = chainCast,
		awakeningDerived = a2 ~= nil,
		damage = math.max(0, a1 * (a2 or effects.burnTickMul or 0.15))
	}

	unit._flameEruptionBurn = v1

	if not a2 then
		require("src.game.awakening").burnStart(source._awakeningBattle, source, unit, v1)
	end

	return v1
end

function M.onAnimation(bf, unit, fn, a1, fn2, a2)
	local skill = unit.skill
	local flameCast = skill and skill.flameCast

	if not isUnitAlive(unit) or not flameCast or skill.state ~= "active" or not unit.anim or unit.anim.name ~= "attack2" then
		return
	end

	flameCast.frame = unit.anim.frame or 1

	if flameCast.frame >= 5 and not flameCast.fired then
		flameCast.fired = true

		local v1 = fn1(bf, unit, fn2)

		bf.vfx = bf.vfx or {}

		for i = 1, math.min(require("src.game.combat").branching_bloom.limit(bf, unit, skill.maxTargets or 3), #v1) do
			local unit2 = v1[i].unit
			local v2, v3 = bf:entityGroundPoint(unit2, a2)

			bf.vfx[#bf.vfx + 1] = {
				scale = 2,
				opaqueBottomAnchor = true,
				kind = "flame_eruption",
				sprite = "FireCone",
				owner = unit,
				chainCast = require("src.game.combat").chain_casting.capture(unit),
				flameCast = flameCast,
				x = v2,
				y = v3,
				anim = {
					name = "play",
					frames = 10,
					t = 0,
					speed = 0.08,
					frame = 1,
					loop = false
				}
			}

			if not require("src.game.combat").branching_bloom.extra(bf, unit, i, skill.maxTargets or 3, unit2, a1 * (skill.dmgMul or 1.1), fn) then
				fn(unit2, a1 * (skill.dmgMul or 1.1), unit, nil, {
					battleSkillDamage = true
				})

				if isUnitAlive(unit2) then
					M.applyBurn(unit2, unit, a1)
				end
			end
		end
	end

	if flameCast.frame > 15 then
		skill.state, skill.active, skill.flameCast, skill.cdT = nil, false, nil, require("src.game.combat").chain_casting.reset(skill)
		unit._casting, unit._suppressAttack = false, false
		unit._forceAnim, unit._forceAnimT = nil, 0
	end
end

function M.updateEffect(unit)
	local owner = unit.owner
	local flameCast = unit.flameCast

	if not isUnitAlive(owner) or not flameCast or not owner.skill or owner.skill.flameCast ~= flameCast or not owner.anim or owner.anim.name ~= "attack2" then
		unit.finished = true

		return
	end

	local v1 = flameCast.frame - 4

	if v1 < 1 or v1 > 10 then
		unit.finished = true

		return
	end

	unit.anim.frame, unit.anim.t = v1, 0
end

function M.updateBurn(unit, a1, fn)
	local flameEruptionBurn = unit._flameEruptionBurn

	if not flameEruptionBurn then
		return
	end

	if not isUnitAlive(unit) then
		unit._flameEruptionBurn = nil

		return
	end

	if flameEruptionBurn.fresh then
		flameEruptionBurn.fresh = nil

		return
	end

	local v1 = math.max(0, math.min(a1, flameEruptionBurn.t))

	flameEruptionBurn.t = math.max(0, flameEruptionBurn.t - math.max(0, a1))
	flameEruptionBurn.tickT, flameEruptionBurn.visualT = flameEruptionBurn.tickT + v1, flameEruptionBurn.visualT + v1

	while flameEruptionBurn.tickT >= 0.999999999 do
		flameEruptionBurn.tickT = math.max(0, flameEruptionBurn.tickT - 1)

		if not flameEruptionBurn._awakeningSkipFirst then
			fn(unit, flameEruptionBurn.damage, flameEruptionBurn.source, nil, {
				burn = true,
				noCounterReflect = true,
				battleSkillDamage = true,
				dot = true,
				chainCast = flameEruptionBurn.chainCast or false,
				awakeningDamage = flameEruptionBurn.awakeningDerived,
				indirect = flameEruptionBurn.awakeningDerived,
				noProcs = flameEruptionBurn.awakeningDerived
			})
		else
			flameEruptionBurn._awakeningSkipFirst = nil
		end

		if not isUnitAlive(unit) then
			break
		end
	end

	if flameEruptionBurn.t <= 1e-09 or not isUnitAlive(unit) then
		unit._flameEruptionBurn = nil
	end
end

return M
