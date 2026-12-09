-- Submodule: src.game.unit_abilities.shrink_ray

local shrink_imprint = require("src.game.unit_abilities.shrink_imprint")
local chain_spear = require("src.game.unit_abilities.chain_spear")

local M = {
	canAct = chain_spear.canAct
}

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and (unit.hp or 0) > 0
end

function M.runtime(unit)
	return require("src.game.awakening").runtime(unit)
end

function M.matches(unit)
	return unit ~= nil and unit.sym == "D" and unit.skill ~= nil and unit.skill.kind == "ShrinkRay"
end

function M.isBoss(unit)
	return unit ~= nil and (unit.isBoss == true or unit.isFinalBoss == true or unit.finalBoss == true)
end

function M.anim(unit)
	return M.runtime(unit).activeAnim or "attack2"
end

function M.cooldown(unit)
	return tonumber(M.runtime(unit).cooldown) or 7
end

function M.targetable(bf, unit, enemy, fn)
	return isUnitAlive(enemy) and (not fn or fn(enemy, unit, bf)) and (not _G.__slotStage6RiftTargetAllowed or _G.__slotStage6RiftTargetAllowed(bf, unit, enemy))
end

function M.picks(bf, unit, enemy, fn, distFn)
	distFn = distFn or bf._awakeningMetric

	local runtime = M.runtime(unit)
	local range = tonumber(runtime.range) or 150
	local maxTargets = math.max(1, math.floor(tonumber(runtime.maxTargets) or 1))
	local list = {}

	for i, enemy2 in ipairs(bf.enemies or {}) do
		if M.targetable(bf, unit, enemy2, fn) then
			local v1 = distFn and distFn(unit, enemy2) or ((enemy2.x or 0) - (unit.x or 0))^2 + ((enemy2.y or 0) - (unit.y or 0))^2

			if v1 <= range * range then
				list[#list + 1] = {
					e = enemy2,
					d = v1
				}
			end
		end
	end

	table.sort(list, function(a, b)
		return a.d > b.d
	end)

	local list2 = {}

	if list[1] then
		local v2 = (list[1].e.x or 0) >= (unit.x or 0) and 1 or -1

		for j, item in ipairs(list) do
			if maxTargets <= #list2 then
				break
			end

			if #list2 == 0 or ((item.e.x or 0) - (unit.x or 0)) * v2 >= 0 then
				list2[#list2 + 1] = item.e
			end
		end
	elseif M.targetable(bf, unit, enemy, fn) then
		list2[1] = enemy
	end

	return list2
end

function M.pick(bf, unit, enemy, fn, distFn)
	return M.picks(bf, unit, enemy, fn, distFn)[1]
end

function M.barFill(unit)
	local skill = unit.skill

	if skill.state == "active" then
		return 1
	end

	return math.max(0, math.min(1, (skill.cdT or 0) / math.max(0.001, skill.cd or M.cooldown(unit))))
end

function M.roll(bf, unit, opts)
	local skill = unit and unit.skill

	if not M.matches(unit) or not opts or opts.basicAttack ~= true or not isUnitAlive(unit) then
		return false
	end

	local runtime = M.runtime(unit)

	if runtime.castOnCooldown then
		return false
	end

	if skill.state == "active" or (unit.rank or 1) < (tonumber(runtime.minRank) or 2) then
		return false
	end

	if opts.crossfireAttack or opts.overdriveChop or unit._isBraceAttack or not M.canAct(unit) then
		return false
	end

	if _G.__slotIsAllySkillBlockedByLizardWarlord and _G.__slotIsAllySkillBlockedByLizardWarlord(bf, unit) then
		return false
	end

	if not skill.rayForced and (skill.cdT or 0) < (skill.cd or M.cooldown(unit)) - 1e-09 then
		return false
	end

	skill.rayForced = nil

	M.begin(bf, unit, opts.target)

	return true
end

function M.begin(bf, unit, a1)
	local skill = unit.skill

	skill.rayForced = nil
	skill.cd, skill.cdT = M.cooldown(unit), 0
	skill.state, skill.active = "active", true
	unit._pendingDuelistHit = nil
	unit._casting, unit._suppressAttack = true, true

	local v1 = M.anim(unit)

	unit._forceAnim, unit._forceAnimT = v1, 0.2
	unit.anim = unit.anim or {}
	unit.anim.name, unit.anim.frame, unit.anim.t, unit.anim.reverse = v1, 1, 0
	unit.anim._desynced = true

	local target = M.pick(bf, unit, a1)

	skill.rayCast = {
		fired = false,
		fallback = a1,
		target = target,
		anim = v1
	}
	skill.targetRef = target

	if target then
		local v2 = (target.x or 0) >= (unit.x or 0) and 1 or -1

		unit.facing, unit._attackFacing = v2, v2
	end

	return skill.rayCast
end

function M.finish(unit)
	local skill = unit.skill

	if skill then
		skill.state, skill.active, skill.rayCast, skill.targetRef = nil, false
	end

	unit._casting, unit._suppressAttack = false, false
	unit._forceAnim, unit._forceAnimT = nil, 0
end

function M.updateCast(bf, unit, a1, fn, distFn, a2)
	local skill = unit.skill

	skill.cd = M.cooldown(unit)

	local waveTimeAcc = bf._waveTimeAcc or 0

	if skill.rayBattle ~= bf or waveTimeAcc < (skill.rayClock or 0) then
		skill.cdT = skill.cd
	end

	skill.rayBattle, skill.rayClock = bf, waveTimeAcc

	if a2 then
		skill.rayForced = true
	end

	skill.cdT = math.min(skill.cd, (skill.cdT or 0) + math.max(0, a1 or 0))

	if skill.state ~= "active" then
		local runtime = M.runtime(unit)

		if not runtime.castOnCooldown or (a1 or 0) <= 0 or not M.matches(unit) or not M.canAct(unit) or (unit.rank or 1) < (tonumber(runtime.minRank) or 2) or unit._pendingDuelistHit or unit._casting then
			return
		end

		if _G.__slotIsAllySkillBlockedByLizardWarlord and _G.__slotIsAllySkillBlockedByLizardWarlord(bf, unit) then
			return
		end

		if not skill.rayForced and (skill.cdT or 0) < skill.cd - 1e-09 then
			return
		end

		local v1 = M.pick(bf, unit, nil, fn, distFn)

		if not v1 then
			return
		end

		M.begin(bf, unit, v1)

		return
	end

	local rayCast = skill.rayCast

	if not M.canAct(unit) or not rayCast or not unit.anim or unit.anim.name ~= rayCast.anim then
		M.finish(unit)

		return
	end

	unit._casting, unit._suppressAttack = true, true
	unit._forceAnim, unit._forceAnimT = rayCast.anim, math.max(0.2, (a1 or 0) + 0.1)
end

function M.frameDuration(unit, a1, a2)
	local skill = unit.skill
	local rayCast = skill and skill.rayCast

	if not rayCast or not unit.anim or unit.anim.name ~= rayCast.anim then
		return a1, a2
	end

	return tonumber(M.runtime(unit).animationSpeed) or 0.08, 1
end

function M.onAnimation(bf, unit, a1, a2, fn, distFn)
	local skill = unit.skill
	local rayCast = skill and skill.rayCast

	if not rayCast then
		return
	end

	if not M.canAct(unit) or not unit.anim or unit.anim.name ~= rayCast.anim then
		M.finish(unit)

		return
	end

	local runtime = M.runtime(unit)
	local releaseFrame = tonumber(runtime.releaseFrame) or 7

	if not rayCast.fired and releaseFrame <= (unit.anim.frame or 1) then
		unit.anim.frame, unit.anim.t = releaseFrame, 0
		rayCast.fired = true

		local v1 = M.picks(bf, unit, rayCast.fallback, fn, distFn)

		if v1[1] then
			local v2 = (v1[1].x or 0) >= (unit.x or 0) and 1 or -1

			unit.facing, unit._attackFacing = v2, v2
		end

		local ShrinkRay = require("src.game.projectiles").shrink_ray
		local v3, v4 = ShrinkRay.origin(bf, unit, a1)

		rayCast.beams = {}

		for i = 1, math.max(1, #v1) do
			rayCast.beams[i] = ShrinkRay.launch(bf, unit, v1[i], a2, tonumber(runtime.dmgMul) or 1.4, runtime.style, v3, v4, i, math.max(1, #v1))
		end

		rayCast.beam = rayCast.beams[1]

		return
	end

	if (a1 and a1.animations and a1.animations[rayCast.anim] and a1.animations[rayCast.anim].frames or 12) < (unit.anim.frame or 1) then
		M.finish(unit)
	end
end

function M.strike(a1, unit, unit2, fn)
	local owner = unit.owner

	if fn then
		fn(unit2, (unit.atk or 0) * (unit.dmgMul or 1.4), owner, nil, {
			shrinkRay = true,
			battleSkillDamage = true,
			basicAttack = false
		})
	end

	if not isUnitAlive(unit2) then
		return nil
	end

	return M.shrink(unit2, owner)
end

function M.shrink(unit, source)
	local runtime = M.runtime(source)
	local v1 = M.isBoss(unit)
	local visualScale = shrink_imprint.getVisualScale(unit) < 0.999

	unit._shrinkRay = {
		dur = tonumber(runtime.duration) or 3,
		cut = v1 and (tonumber(runtime.bossCut) or 0.1) or tonumber(runtime.cut) or 0.3,
		scale = v1 and (tonumber(runtime.bossScale) or 0.9) or tonumber(runtime.scale) or 0.75,
		source = source,
		boss = v1
	}

	if not visualScale then
		unit._shrinkScalePoof = {
			kind = "shrink",
			t = 0,
			dur = 0.4
		}
	end

	require("src.game.combat").antidote_fruit.onDebuff(unit)

	return unit._shrinkRay
end

function M.endBattle(bf)
	for i, unit in ipairs(bf and bf.allies or {}) do
		if M.matches(unit) then
			if unit.skill.rayCast then
				M.finish(unit)
			end

			unit.skill.rayForced, unit.skill.rayBattle = nil
		end
	end

	for j, enemy in ipairs(bf and bf.enemies or {}) do
		enemy._shrinkRay = nil
	end
end

return M
