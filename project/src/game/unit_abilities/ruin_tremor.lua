-- Submodule: src.game.unit_abilities.ruin_tremor

local shadow_harvest = require("src.game.unit_abilities.shadow_harvest")

local M = {}

M.RADIUS = 64
M.KILL_PAUSE, M.CALM, M.GIVE_UP = 0.45, 0.2, 1.5

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and (unit.hp or 1) > 0 and not unit._venomMawSwallowed
end

local function canCastSkill(unit)
	return isUnitAlive(unit) and (unit.stunT or 0) <= 0 and (unit.fearT or 0) <= 0 and not unit._caveBasiliskPetrified and not unit._oathHelmStone and not unit._cosmicPressure and not unit._succubusCharm and not unit._wastelandPiperCharm and not unit._lizardWarlordSkillBlocked
end

local function distSq(unit, enemy, distFn)
	return distFn and distFn(unit, enemy) or ((unit.x or 0) - (enemy.x or 0))^2 + ((unit.y or 0) - (enemy.y or 0))^2
end

function M.matches(unit)
	return unit ~= nil and unit.skill ~= nil and unit.skill.kind == "RuinTremor"
end

function M.barFill(unit)
	if not M.matches(unit) then
		return 1
	end

	local skill = unit.skill

	if skill.state == "active" then
		return 1
	end

	return math.max(0, math.min(1, (skill.cdT or 0) / math.max(0.001, skill.cd or 5)))
end

function M.targetable(bf, unit, enemy, fn)
	return isUnitAlive(enemy) and (not fn or fn(enemy, unit, bf)) and (not _G.__slotStage6RiftTargetAllowed or _G.__slotStage6RiftTargetAllowed(bf, unit, enemy))
end

function M.beginBattle(bf)
	for i, unit in ipairs(bf and bf.allies or {}) do
		if M.matches(unit) then
			local skill = unit.skill

			skill.cdT, skill.tremorQueued, skill.tremorCalm, skill.tremorCast, skill.state, skill.active = skill.cd or 5, nil, nil, nil, nil, false
		end
	end
end

function M.onKill(self, unit, a1, a2)
	if not self or self.mode ~= "battle" or not M.matches(unit) or not isUnitAlive(unit) then
		return
	end

	if a2 and a2.ruinTremor then
		return
	end

	local skill = unit.skill

	if (unit.rank or 1) < (tonumber(skill.minRank) or 3) or skill.state == "active" or (skill.cdT or 0) < (skill.cd or 5) then
		return
	end

	if not skill.tremorQueued then
		skill.tremorQueued, skill.tremorCalm = 0, 0
	end
end

function M.finish(unit)
	local skill = unit.skill

	skill.state, skill.active, skill.tremorCast = nil, false
	unit._casting, unit._suppressAttack, unit._tremorHold = false, false
	unit._forceAnim, unit._forceAnimT = nil, 0
end

function M.updateCast(a1, unit, dt, a2, a3)
	local skill = unit.skill

	skill.cdT = math.min(skill.cd or 5, (skill.cdT or 0) + dt)

	if skill.state == "active" then
		if not canCastSkill(unit) or not unit.anim or unit.anim.name ~= (skill.activeAnim or "attack3") then
			M.finish(unit)

			return
		end

		unit._casting, unit._suppressAttack = true, true
		unit._forceAnim, unit._forceAnimT = skill.activeAnim or "attack3", math.max(0.2, dt + 0.1)

		return
	end

	if not skill.tremorQueued then
		return
	end

	skill.tremorQueued = skill.tremorQueued + dt

	local v1 = canCastSkill(unit) and unit.anim ~= nil

	if skill.tremorQueued > M.GIVE_UP or not v1 then
		if unit._tremorHold then
			unit._casting, unit._tremorHold = false
		end

		if skill.tremorQueued > M.GIVE_UP then
			skill.tremorQueued, skill.tremorCalm = nil
		end

		return
	end

	if tostring(unit.anim.name):sub(1, 6) == "attack" then
		skill.tremorCalm = 0

		return
	end

	skill.tremorCalm = (skill.tremorCalm or 0) + dt
	unit._casting, unit._tremorHold = true, true

	if skill.tremorQueued < M.KILL_PAUSE or skill.tremorCalm < M.CALM then
		return
	end

	skill.tremorQueued, skill.tremorCalm, unit._tremorHold = nil
	skill.state, skill.active, skill.cdT = "active", true, 0
	skill.tremorCast = {
		fired = false
	}

	require("src.game.awakening").skillBegin(unit)

	unit._pendingWarriorHit, unit.shotPending, unit.pendingTarget = nil, false
	unit._casting, unit._suppressAttack = true, true
	unit._forceAnim, unit._forceAnimT = skill.activeAnim or "attack3", math.max(0.2, dt + 0.1)
	unit.anim.name, unit.anim.frame, unit.anim.t, unit.anim.reverse = unit._forceAnim, 1, 0
	unit.anim._desynced = true
end

local function fn1(bf, unit)
	local skill = unit.skill
	local primarySkillDef = unit.primarySkillDef
	local shieldMaxHpRatio = tonumber(primarySkillDef and primarySkillDef.effects and primarySkillDef.effects.shieldMaxHpRatio) or 0.15
	local maxhp = math.floor((tonumber(unit.maxhp) or 0) * shieldMaxHpRatio + 0.5)

	if maxhp <= 0 then
		return
	end

	local dur = tonumber(skill.dur) or 3
	local holyBarrierShield = unit._holyBarrierShield
	local v1 = not holyBarrierShield or holyBarrierShield.origin == "RuinTremor" or maxhp >= (holyBarrierShield.hp or 0)

	if holyBarrierShield and v1 then
		holyBarrierShield.hp, holyBarrierShield.max, holyBarrierShield.t, holyBarrierShield.lastHP, holyBarrierShield.origin, holyBarrierShield.by = maxhp, maxhp, dur, unit.hp, "RuinTremor", unit
		holyBarrierShield._breakReported = nil
		holyBarrierShield.pool_id = nil

		require("src.game.combat").shield_break.register(bf, holyBarrierShield, "RuinTremor")
	elseif holyBarrierShield then
		holyBarrierShield.t = math.max(holyBarrierShield.t or 0, dur)
	else
		local v2 = {
			fresh = true,
			origin = "RuinTremor",
			hp = maxhp,
			max = maxhp,
			t = dur,
			lastHP = unit.hp,
			by = unit
		}

		unit._holyBarrierShield = v2

		require("src.game.combat").shield_break.register(bf, v2, "RuinTremor")
	end

	unit.hpbarShowT = math.max(unit.hpbarShowT or 0, dur)
	unit._factionShieldHitT = 0.35

	if v1 then
		require("src.ui.effects").holy_barrier.receive(unit)

		unit._holyWardFx.ramp = "shadow"
	end
end

function M.stomp(bf, unit, a1, fn, distFn, fn2)
	local skill = unit.skill
	local radius = tonumber(skill.radius) or M.RADIUS
	local candidates = {}

	for i, enemy in ipairs(bf.enemies or {}) do
		if M.targetable(bf, unit, enemy, fn) then
			local v1 = distSq(unit, enemy, distFn)

			if v1 <= radius * radius then
				candidates[#candidates + 1] = {
					target = enemy,
					d = v1,
					index = i
				}
			end
		end
	end

	table.sort(candidates, function(a, b)
		if a.d == b.d then
			return a.index < b.index
		end

		return a.d < b.d
	end)

	local maxTargets = tonumber(skill.maxTargets) or 3
	local v2 = {}

	for j = 1, math.min(#candidates, maxTargets) do
		v2[j] = candidates[j].target
	end

	require("src.game.awakening").skillTargets(bf, unit, v2, maxTargets, function(enemy2)
		return M.targetable(bf, unit, enemy2, fn) and distSq(unit, enemy2, distFn) <= radius * radius
	end)

	for k, item in ipairs(v2) do
		fn2(item, (a1 or 0) * (skill.dmgMul or 0.7), unit, nil, {
			ruinTremor = true,
			battleSkillDamage = true,
			basicAttack = false,
			awakeningCast = unit._awakening and unit._awakening.cast
		})
	end

	fn1(bf, unit)
	require("src.game.awakening").ruinShield(bf, unit, unit._holyBarrierShield)

	skill.tremorHits = v2

	local RuinTremor = require("src.ui.effects").ruin_tremor
	local footPoint = shadow_harvest.footPoint
	local v3, v4 = footPoint(bf, unit, false)
	local v5 = {}

	for i2, item2 in ipairs(v2) do
		local v6, v7 = footPoint(bf, item2, true)

		v5[i2] = {
			x = v6,
			footY = v7,
			target = item2
		}
	end

	local spellbladeVortexDrawSize = require("src.game.projectiles").spellblade_vortex.drawSize(bf)
	local v8 = {
		t = 0,
		kind = "ruin_tremor",
		dur = RuinTremor.duration,
		owner = unit,
		x = v3,
		footY = v4,
		radius = radius,
		hits = v5,
		groundScale = math.max(0.1, math.min(1, tonumber(bf.ui and bf.ui.battle and bf.ui.battle.rangeEllipseYScale) or 0.5)),
		pixel = math.max(1, math.floor(spellbladeVortexDrawSize / 32 + 0.5))
	}

	bf.vfxList = bf.vfxList or {}
	bf.vfxList[#bf.vfxList + 1] = v8
	bf.cameraShake = {
		t = 0,
		dur = RuinTremor.SHAKE_DUR,
		ampY = RuinTremor.SHAKE_AMP
	}

	return v2
end

function M.onAnimation(bf, unit, a1, a2, fn, distFn, fn2)
	local skill = unit.skill
	local tremorCast = skill and skill.tremorCast

	if not tremorCast then
		return
	end

	if not canCastSkill(unit) or not unit.anim or unit.anim.name ~= (skill.activeAnim or "attack3") then
		M.finish(unit)

		return
	end

	if not tremorCast.fired and (unit.anim.frame or 1) >= (skill.releaseFrame or 3) then
		unit.anim.frame, unit.anim.t = skill.releaseFrame or 3, 0
		tremorCast.fired = true

		M.stomp(bf, unit, a2, fn, distFn, fn2)
	end

	local activeAnim = a1 and a1.animations and a1.animations[skill.activeAnim or "attack3"]

	if unit.anim.frame > (activeAnim and activeAnim.frames or 9) then
		M.finish(unit)
	end
end

return M
