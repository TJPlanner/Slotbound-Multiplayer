-- Submodule: src.game.unit_abilities.bramble_prison

local chain_spear = require("src.game.unit_abilities.chain_spear")

local M = {
	STRUCK = 0.55,
	LINGER = 0.8,
	GROW = 0.22,
	canAct = chain_spear.canAct
}

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and (unit.hp or 0) > 0
end

function M.runtime(unit)
	return require("src.game.awakening").runtime(unit)
end

function M.anim(unit)
	return unit.skill and unit.skill.activeAnim or M.runtime(unit).activeAnim or "attack2"
end

function M.isBoss(self)
	return self ~= nil and (self.isBoss == true or self.isFinalBoss == true or self.finalBoss == true)
end

function M.now(bf)
	return bf and bf._waveTimeAcc or 0
end

function M.targetable(bf, unit, unit2, fn)
	return isUnitAlive(unit2) and (not fn or fn(unit2, unit, bf)) and (not _G.__slotStage6RiftTargetAllowed or _G.__slotStage6RiftTargetAllowed(bf, unit, unit2))
end

function M.cageable(bf, enemy)
	return isUnitAlive(enemy) and not enemy._bramblePrison and M.now(bf) >= (enemy._brambleFreeAt or -math.huge)
end

function M.picks(bf, unit, fn, distFn, seen)
	distFn = distFn or bf._awakeningMetric

	local runtime = M.runtime(unit)
	local range = tonumber(runtime.range) or 70
	local maxTargets = math.max(1, math.floor(tonumber(runtime.maxTargets) or 1))
	local v1 = {}
	local v2 = {}

	local function distSq(enemy2)
		return require("src.game.combat").skill_reach.squared(unit, enemy2, distFn and distFn(unit, enemy2) or ((enemy2.x or 0) - (unit.x or 0))^2 + ((enemy2.y or 0) - (unit.y or 0))^2)
	end

	for i, enemy in ipairs(bf.enemies or {}) do
		if (not seen or not seen[enemy]) and M.targetable(bf, unit, enemy, fn) then
			local v3 = distSq(enemy)

			if v3 <= range * range then
				local v4 = M.cageable(bf, enemy) and v1 or v2

				v4[#v4 + 1] = {
					e = enemy,
					d = v3,
					index = i,
					cur = enemy == unit.target
				}
			end
		end
	end

	local function fn1(a1, a2)
		if a1.cur ~= a2.cur then
			return a1.cur
		end

		if a1.d == a2.d then
			return a1.index < a2.index
		end

		return a1.d < a2.d
	end

	table.sort(v1, fn1)
	table.sort(v2, function(a, b)
		if a.d == b.d then
			return a.index < b.index
		end

		return a.d < b.d
	end)

	local list = {}

	for j, item in ipairs(v1) do
		if maxTargets > #list then
			list[#list + 1] = item.e
		end
	end

	for k, item2 in ipairs(v2) do
		if maxTargets > #list then
			list[#list + 1] = item2.e
		end
	end

	return list
end

function M.pick(bf, unit, fn, distFn)
	return M.picks(bf, unit, fn, distFn)[1]
end

function M.finish(unit)
	local skill = unit.skill

	if skill then
		skill.state, skill.active, skill.prisonCast, skill.cdT = nil, false, nil, require("src.game.combat").chain_casting.reset(skill)
	end

	unit._casting, unit._suppressAttack = false, false
	unit._forceAnim, unit._forceAnimT = nil, 0
end

function M.updateCast(bf, unit, dt, fn, distFn)
	local skill = unit.skill

	if not M.canAct(unit) then
		if skill.prisonCast then
			M.finish(unit)
		end

		return
	end

	local v1 = M.anim(unit)

	if skill.prisonCast then
		if not unit.anim or unit.anim.name ~= v1 then
			M.finish(unit)

			return
		end

		unit._casting, unit._suppressAttack = true, true
		unit._forceAnim, unit._forceAnimT = v1, math.max(0.2, dt + 0.1)

		return
	end

	skill.cdT = math.min(skill.cd or 7, (skill.cdT or 0) + dt)

	if skill.cdT < (skill.cd or 7) then
		return
	end

	skill.ready = true

	local v2 = unit.anim and M.picks(bf, unit, fn, distFn) or {}
	local target = v2[1]

	if not target then
		return
	end

	require("src.game.combat").chain_casting.begin(unit)

	skill.state, skill.active, skill.ready, skill.cdT = "active", true, false, require("src.game.combat").chain_casting.reset(skill)
	skill.prisonCast = {
		struck = false,
		target = target,
		targets = v2
	}
	unit._pendingDuelistHit, unit.shotPending, unit.pendingTarget = nil, false
	unit._casting, unit._suppressAttack = true, true
	unit._forceAnim, unit._forceAnimT = v1, math.max(0.2, dt + 0.1)
	unit.anim.name, unit.anim.frame, unit.anim.t, unit.anim.reverse = v1, 1, 0
	unit.anim._desynced = true

	local v3 = (target.x or 0) >= (unit.x or 0) and 1 or -1

	unit.facing, unit._attackFacing = v3, v3
end

function M.frameDuration(unit, a1, a2)
	local skill = unit.skill

	if not skill or not skill.prisonCast or not unit.anim or unit.anim.name ~= M.anim(unit) then
		return a1, a2
	end

	local runtime = M.runtime(unit)
	local frameSpeeds = runtime.frameSpeeds

	if frameSpeeds and frameSpeeds[unit.anim.frame or 1] then
		return tonumber(frameSpeeds[unit.anim.frame or 1]), 1
	end

	return tonumber(skill.animationSpeed) or tonumber(runtime.animationSpeed) or 0.09, 1
end

function M.measure(bf, enemy, a1)
	local v1 = enemy.x or 0
	local v2 = (enemy.y or 0) + 16

	if bf.entityGroundPoint then
		v1, v2 = bf:entityGroundPoint(enemy)
	end

	a1.gx, a1.gy = v1, v2

	local targetCover = require("src.game.projectiles").spellblade_vortex.targetCover(bf, enemy, nil, "idle", 1)

	if targetCover and targetCover.data then
		local v3
		local v4
		local v5
		local v6

		for i = 0, targetCover.qh - 1 do
			for j = 0, targetCover.qw - 1 do
				local pxR, pxG, pxB, pxA = targetCover.data:getPixel(targetCover.qx + j, targetCover.qy + i)

				if pxA > 0 then
					local v7 = targetCover.ox + targetCover.ux * (j + 0.5)
					local v8 = targetCover.oy + targetCover.uy * (i + 0.5)

					v3, v5 = math.min(v3 or v7, v7), math.max(v5 or v7, v7)
					v4, v6 = math.min(v4 or v8, v8), math.max(v6 or v8, v8)
				end
			end
		end

		if v3 then
			a1.box = {
				x0 = v3,
				x1 = v5,
				y0 = v4,
				y1 = v6
			}
		end
	end

	if not a1.box then
		local spellbladeVortexDrawSize = require("src.game.projectiles").spellblade_vortex.drawSize(bf)

		a1.box = {
			x0 = v1 - spellbladeVortexDrawSize * 0.3,
			x1 = v1 + spellbladeVortexDrawSize * 0.3,
			y0 = v2 - spellbladeVortexDrawSize * 0.8,
			y1 = v2
		}
	end
end

function M.imprison(bf, owner, enemy, a1)
	local runtime = M.runtime(owner)
	local v1 = M.isBoss(enemy)
	local maxhp = math.max(1, math.floor((tonumber(owner.maxhp) or 100) * (tonumber(runtime.cageHp) or 0.15) + 0.5))
	local v2 = {
		t = 0,
		hp = maxhp,
		maxhp = maxhp,
		dur = v1 and (tonumber(runtime.bossDuration) or 1) or tonumber(runtime.duration) or 3,
		x = enemy.x,
		y = enemy.y,
		owner = owner,
		boss = v1,
		immune = tonumber(runtime.immune) or 4
	}

	enemy._bramblePrison = v2
	enemy.shotPending, enemy.pendingTarget, enemy._pendingGoblinHit, enemy._pendingOrcHit, enemy._meleeLoop = false, nil, nil, nil, false
	enemy._pendingHowlHit, enemy._pendingFirebreatherHit, enemy._pendingLizardHunterThrow, enemy._pendingJesterPrankHit = nil
	enemy._kb = nil
	a1.prison, a1.state = v2, "hold"

	return v2
end

function M.onAnimation(bf, unit, a1, a2, fn, distFn, fn2)
	local skill = unit.skill
	local prisonCast = skill and skill.prisonCast

	if not prisonCast then
		return
	end

	local v1 = M.anim(unit)

	if not M.canAct(unit) or not unit.anim or unit.anim.name ~= v1 then
		M.finish(unit)

		return
	end

	local runtime = M.runtime(unit)
	local releaseFrame = tonumber(skill.releaseFrame) or tonumber(runtime.releaseFrame) or 5

	if not prisonCast.struck and releaseFrame <= (unit.anim.frame or 1) then
		unit.anim.frame, unit.anim.t = releaseFrame, 0
		prisonCast.struck = true

		local maxTargets = math.max(1, math.floor(tonumber(runtime.maxTargets) or 1))
		local list = {}
		local seen = {}

		for i, unit2 in ipairs(prisonCast.targets or {
			prisonCast.target
		}) do
			if maxTargets > #list and M.targetable(bf, unit, unit2, fn) then
				list[#list + 1] = unit2
				seen[unit2] = true
			end
		end

		if maxTargets > #list then
			for j, pick in ipairs(M.picks(bf, unit, fn, distFn, seen)) do
				if maxTargets > #list then
					list[#list + 1] = pick
				end
			end
		end

		if not list[1] then
			return
		end

		local v2 = unit.x or 0
		local v3 = (unit.y or 0) + 16

		if bf.entityGroundPoint then
			v2, v3 = bf:entityGroundPoint(unit)
		end

		local v4 = math.max(1, math.floor(require("src.game.projectiles").spellblade_vortex.drawSize(bf) / 32 + 0.5))
		local v5 = (list[1].x or 0) >= (unit.x or 0) and 1 or -1

		prisonCast.fxs = {}

		for k, enemy in ipairs(list) do
			local v6 = {
				t = 0,
				state = "gone",
				how = "wither",
				kind = "bramble_prison",
				dur = math.huge,
				owner = unit,
				target = enemy,
				style = runtime.style,
				hits = {},
				seed = math.floor((enemy.x or 0) * 7 + (enemy.y or 0) * 3) % 97,
				k = k,
				stomp = k == 1,
				stompStyle = runtime.stomp,
				face = (unit.x or 0) >= (enemy.x or 0) and 1 or -1,
				pixel = v4
			}

			M.measure(bf, enemy, v6)

			v6.fromX, v6.fromY = v2 + v5 * 8 * v4, v3
			bf.vfx = bf.vfx or {}
			bf.vfx[#bf.vfx + 1] = v6
			prisonCast.fxs[k] = v6

			if fn2 then
				fn2(enemy, (a2 or 0) * (tonumber(runtime.dmgMul) or 1.2), unit, nil, {
					bramblePrison = true,
					battleSkillDamage = true,
					basicAttack = false
				})
			end

			if not M.cageable(bf, enemy) then
				v6.endT = M.STRUCK
			else
				M.imprison(bf, unit, enemy, v6)
			end
		end

		prisonCast.fx = prisonCast.fxs[1]

		return
	end

	local animations = a1 and a1.animations and a1.animations[v1]

	if (unit.anim.frame or 1) > (animations and animations.frames or 6) then
		M.finish(unit)
	end
end

function M.release(bf, a1, a2)
	local prison = a1.prison
	local target = a1.target

	if target and prison and target._bramblePrison == prison then
		target._bramblePrison = nil
		target._brambleFreeAt = M.now(bf) + (prison.immune or 4)
	end

	a1.state, a1.how, a1.endT = "gone", a2, a1.t or 0
end

function M.swing(bf, unit, target, a1)
	local anim = unit.anim

	if not anim then
		return
	end

	if target.swing then
		if anim.name ~= "attack" then
			target.swing = nil

			return
		end

		if (anim.frame or 1) < target.swing then
			return
		end

		target.swing = nil

		local cut = unit._shrinkRay and tonumber(unit._shrinkRay.cut) or 0

		target.hp = math.max(0, target.hp - math.max(1, (tonumber(unit.dmg) or 1) * (1 - cut)))
		a1.hits[#a1.hits + 1] = {
			t = a1.t or 0,
			hp = target.hp
		}

		return
	end

	if (unit.coolTicks or 0) > 0 or (unit.stunT or 0) > 0 or (unit.fearT or 0) > 0 then
		return
	end

	if anim.name ~= "idle" and anim.name ~= "walk" then
		return
	end

	if unit.noBasicAttack == true or require("src.game.combat").pursuit_wedge.isPassThrough(unit) then
		return
	end

	for i, ally in ipairs(bf.allies or {}) do
		if ally and ally.alive and not ally.dying and ally._overloadDischargeAnimLock then
			return
		end
	end

	local getUnitAssetForEnemy = bf.getUnitAssetForEnemy and bf:getUnitAssetForEnemy(unit)
	local attack = getUnitAssetForEnemy and getUnitAssetForEnemy.animations and getUnitAssetForEnemy.animations.attack

	if not attack then
		return
	end

	local basicAttackFramesGet = require("src.game.enemy_skills").basic_attack_frames.get(unit)

	target.swing = math.max(1, math.min(attack.frames or 1, basicAttackFramesGet or math.ceil((attack.frames or 4) * 0.6)))
	unit.coolTicks = unit.atkTicks or 60
	unit.facing = a1.face
	anim.name, anim.frame, anim.t, anim.reverse = "attack", 1, 0
end

function M.track(bf, a1)
	local elapsed = a1.t or 0
	local v1 = math.max(0, elapsed - (a1.lastT or elapsed))

	a1.lastT = elapsed

	if a1.state == "hold" then
		local target = a1.target
		local prison = a1.prison

		if not isUnitAlive(target) or target._bramblePrison ~= prison then
			M.release(bf, a1, "wither")

			return
		end

		prison.t = prison.t + v1

		if target._bossSkillBusy or target._berserkPending or target._fireBreathReady or target._lizardBruteMarshDriveReady then
			M.release(bf, a1, "break")

			return
		end

		target.x, target.y, target._kb = prison.x, prison.y

		M.swing(bf, target, prison, a1)

		if prison.hp <= 0 then
			M.release(bf, a1, "break")
		elseif prison.t >= prison.dur then
			M.release(bf, a1, "wither")
		end
	elseif elapsed - (a1.endT or 0) > M.LINGER then
		a1.finished = true
	end
end

function M.endBattle(bf)
	for i, unit in ipairs(bf and bf.allies or {}) do
		if unit.skill and unit.skill.kind == "BramblePrison" and unit.skill.prisonCast then
			M.finish(unit)
		end
	end

	for j, enemy in ipairs(bf and bf.enemies or {}) do
		enemy._bramblePrison, enemy._brambleFreeAt = nil
	end

	for k, item in ipairs(bf and bf.vfx or {}) do
		if item.kind == "bramble_prison" then
			item.finished = true
		end
	end
end

return M
