-- Submodule: src.game.unit_abilities.dimensional_duel

local chain_spear = require("src.game.unit_abilities.chain_spear")
local shadow_step = require("src.game.unit_abilities.shadow_step")
local bramble_prison = require("src.game.unit_abilities.bramble_prison")

local M = {
	OUT = 0.2,
	LIFT = 70,
	HALF = 60,
	STEP_IN = 12,
	CHARGE = 0.35,
	LINGER = 0.7,
	CONTACT = 3,
	TRAIL_N = 6,
	TRAIL = 0.05,
	SLASH = 0.45,
	IN = 0.28,
	canAct = chain_spear.canAct
}

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and (unit.hp or 0) > 0
end

local function fn1(owner)
	if owner.isMirror then
		return true
	end

	for k, v in pairs(owner.imprints or {}) do
		if v and v.id == "timeless" then
			return true
		end
	end

	return false
end

function M.runtime(unit)
	return require("src.game.awakening").runtime(unit)
end

function M.anim(unit)
	return unit.skill and unit.skill.activeAnim or M.runtime(unit).activeAnim or "attack2"
end

function M.matches(unit)
	return unit ~= nil and unit.skill ~= nil and unit.skill.kind == "DimensionalDuel"
end

M.isBoss = bramble_prison.isBoss

function M.of(unit)
	local valType = type(unit) == "table" and rawget(unit, "_dimensionalDuel") or nil

	if valType and valType.over then
		unit._dimensionalDuel = nil
		valType = nil
	end

	return valType or type(unit) == "table" and rawget(unit, "_skyborne") or nil
end

function M.separated(a1, unit, unit2)
	if unit == unit2 then
		return false
	end

	return M.of(unit) ~= M.of(unit2)
end

function M.together(a1, a2)
	if not a1 or not a2 or a1 == a2 then
		return false
	end

	local v1 = rawget(a1, "_dimensionalPocket")

	return v1 ~= nil and not v1.over and v1.stage == "away" and rawget(a2, "_dimensionalPocket") == v1
end

function M.blocks(a1, unit, unit2, opts)
	if not unit or unit == unit2 then
		return false
	end

	if not M.of(unit) and not M.of(unit2) then
		return false
	end

	if opts and (opts.dot or opts.burn or opts.poison or opts.bleed or opts.damageOverTime or opts.directDamage == false or opts.combatExperienceReplay) then
		return false
	end

	return M.separated(a1, unit, unit2)
end

function M.targetable(bf, unit, unit2, fn)
	return isUnitAlive(unit2) and (not fn or fn(unit2, unit, bf)) and (not _G.__slotStage6RiftTargetAllowed or _G.__slotStage6RiftTargetAllowed(bf, unit, unit2))
end

function M.reachedBy(a1, a2, a3)
	if not a3 then
		return true
	end

	for i, item in ipairs(a3) do
		if (tonumber(item.t) or 0) > 0 and isUnitAlive(item.owner) and not M.separated(a1, item.owner, a2) then
			return true
		end
	end

	return false
end

function M.last(bf, unit)
	local Rockfall = require("src.game.combat").rockfall

	if Rockfall and Rockfall.hasPending and Rockfall.hasPending(bf) then
		return false
	end

	if bf._enemySpawnQueue and not bf._enemySpawned then
		return false
	end

	for i, unit2 in ipairs(bf.enemies or {}) do
		if unit2 ~= unit and isUnitAlive(unit2) and not unit2.isHusk and not unit2._tricksterCharm and not unit2.isCrystalGuardWall and (not M.of(unit2) or M.of(unit2) == M.of(unit)) then
			return false
		end
	end

	return true
end

function M.pick(bf, unit, fn, distFn)
	distFn = distFn or bf._awakeningMetric

	local range = tonumber(M.runtime(unit).range) or 70

	local function distSq(enemy2)
		return require("src.game.combat").skill_reach.squared(unit, enemy2, distFn and distFn(unit, enemy2) or ((enemy2.x or 0) - (unit.x or 0))^2 + ((enemy2.y or 0) - (unit.y or 0))^2)
	end

	local target = unit.target
	local v1
	local v2
	local v3

	for i, enemy in ipairs(bf.enemies or {}) do
		if M.targetable(bf, unit, enemy, fn) then
			local v4 = distSq(enemy)

			if enemy == target and v4 <= range * range then
				return target
			end

			if v4 <= range * range and (not v1 or v4 < v2 or v4 == v2 and i < v3) then
				v1, v2, v3 = enemy, v4, i
			end
		end
	end

	return v1
end

function M.finish(unit)
	local skill = unit.skill

	if skill then
		skill.state, skill.active, skill.duelCast, skill.cdT = nil, false, nil, require("src.game.combat").chain_casting.reset(skill)
	end

	unit._casting, unit._suppressAttack = false, false
	unit._forceAnim, unit._forceAnimT = nil, 0
end

function M.updateCast(bf, unit, dt, fn, distFn)
	local skill = unit.skill

	if not M.canAct(unit) then
		if skill.duelCast then
			M.finish(unit)
		end

		return
	end

	local v1 = M.anim(unit)

	if skill.duelCast then
		if not unit.anim or unit.anim.name ~= v1 then
			M.finish(unit)

			return
		end

		unit._casting, unit._suppressAttack = true, true
		unit._forceAnim, unit._forceAnimT = v1, math.max(0.2, dt + 0.1)

		return
	end

	skill.cdT = math.min(skill.cd or 8, (skill.cdT or 0) + dt)

	if skill.cdT < (skill.cd or 8) then
		return
	end

	skill.ready = true

	local target = unit.anim and M.pick(bf, unit, fn, distFn)

	if not target then
		return
	end

	require("src.game.combat").chain_casting.begin(unit)

	skill.state, skill.active, skill.ready, skill.cdT = "active", true, false, require("src.game.combat").chain_casting.reset(skill)
	skill.duelCast = {
		struck = false,
		target = target
	}
	unit._pendingDuelistHit, unit.shotPending, unit.pendingTarget = nil, false
	unit._casting, unit._suppressAttack = true, true
	unit._forceAnim, unit._forceAnimT = v1, math.max(0.2, dt + 0.1)
	unit.anim.name, unit.anim.frame, unit.anim.t, unit.anim.reverse = v1, 1, 0
	unit.anim._desynced = true

	local v2 = (target.x or 0) >= (unit.x or 0) and 1 or -1

	unit.facing, unit._attackFacing = v2, v2

	if M.runtime(unit).charge then
		skill.duelCast.charge = M.chargeEntry(bf, unit)
	end
end

function M.frameDuration(unit, a1, a2)
	local skill = unit.skill
	local name = unit.anim and unit.anim.name

	if skill and skill.duelCast and name == M.anim(unit) then
		return tonumber(skill.animationSpeed) or tonumber(M.runtime(unit).animationSpeed) or 0.08, 1
	end

	if name == "attack" and (unit._aspdBuffT or 0) > 0 then
		return a1, a2 * (1 + math.max(0, tonumber(unit._aspdBuff) or 0))
	end

	return a1, a2
end

function M.pose(bf, unit, a1)
	local v1

	if not a1 then
		v1 = bf.getUnitAssetForAlly and bf:getUnitAssetForAlly(unit)
	else
		v1 = bf.getUnitAssetForEnemy and bf:getUnitAssetForEnemy(unit)
	end

	local v2
	local v3

	if bf.entityGroundPoint then
		v2, v3 = bf:entityGroundPoint(unit)
	end

	local v4 = {
		footX = v2 or unit.x or 0,
		footY = v3 or (unit.y or 0) + 16
	}

	if not v1 or not v1.quads or not v1.imageData then
		return v4
	end

	local SpellbladeVortex = require("src.game.projectiles").spellblade_vortex

	v4.x0, v4.y0 = SpellbladeVortex.spritePoint(bf, unit, v1, 0, 0, a1 == true)

	local px, py = SpellbladeVortex.spritePoint(bf, unit, v1, 1, 1, a1 == true)

	v4.dx, v4.dy = px - v4.x0, py - v4.y0

	local name = unit.anim and unit.anim.name or "idle"

	if not v1.animations or not v1.animations[name] then
		name = v1.animations and v1.animations.walk and "walk" or "idle"
	end

	local quads = v1.quads[name]

	v4.asset, v4.quad = v1, quads and quads[math.max(1, math.min(#quads, unit.anim and unit.anim.frame or 1))]

	return v4
end

local function fn2(fx, a1, elapsed, a2)
	if not a2.quad or elapsed - (fx[a1 .. "T"] or -1) < M.TRAIL then
		return
	end

	fx[a1 .. "T"] = elapsed

	local v1 = fx[a1] or {}

	fx[a1] = v1
	v1[#v1 + 1] = {
		t = elapsed,
		pose = a2
	}

	if #v1 > M.TRAIL_N then
		table.remove(v1, 1)
	end
end

function M.place(bf, fx)
	local elapsed = fx.t or 0
	local owner = fx.owner

	if isUnitAlive(owner) then
		local v1 = M.pose(bf, owner, false)

		fx.a = {
			x = v1.footX,
			y = v1.footY,
			pose = v1.quad and v1 or nil
		}

		if v1.quad and elapsed - (fx.trailT or -1) >= M.TRAIL then
			fx.trailT = elapsed
			fx.trail = fx.trail or {}
			fx.trail[#fx.trail + 1] = {
				t = elapsed,
				pose = v1
			}

			if #fx.trail > M.TRAIL_N then
				table.remove(fx.trail, 1)
			end
		end
	elseif fx.a then
		fx.a.gone = true
	end

	local runtime = M.runtime(owner).charge
	local enemy = fx.duel and fx.duel.enemy or fx.target

	if enemy and isUnitAlive(enemy) then
		local v2 = M.pose(bf, enemy, true)

		fx.b = {
			x = v2.footX,
			y = v2.footY,
			pose = v2.quad and v2 or nil
		}

		if runtime then
			fn2(fx, "trailB", elapsed, v2)
		end
	elseif fx.b then
		fx.b.gone = true
	end

	local ally = fx.duel and fx.duel.ally or fx.ally

	if ally and isUnitAlive(ally) and (not fx.allyHomeT or not (elapsed >= fx.allyHomeT)) then
		local v3 = M.pose(bf, ally, false)

		fx.c = {
			x = v3.footX,
			y = v3.footY,
			pose = v3.quad and v3 or nil
		}

		if runtime then
			fn2(fx, "trailC", elapsed, v3)
		end
	elseif fx.c then
		fx.c.gone = true
	end
end

function M.entry(bf, owner)
	for i, item in ipairs(bf.vfx or {}) do
		if item.kind == "dimensional_duel" and item.part == "duel" and item.owner == owner and not item.finished and not item.endT then
			return item
		end
	end

	for j, item2 in ipairs(bf.vfx or {}) do
		if item2.kind == "dimensional_duel" and item2.part == "duel" and item2.owner == owner and not item2.finished then
			item2.hasteEnd = math.min(item2.hasteEnd or 0, item2.t or 0)
		end
	end

	local runtime = M.runtime(owner)
	local fx = {
		t = 0,
		part = "duel",
		_spellEchoSeen = false,
		kind = "dimensional_duel",
		dur = math.huge,
		owner = owner,
		style = runtime.style,
		seed = math.floor((owner.x or 0) * 3 + (owner.y or 0) * 7) % 89,
		pixel = math.max(1, math.floor(require("src.game.projectiles").spellblade_vortex.drawSize(bf) / 32 + 0.5))
	}

	bf.vfx = bf.vfx or {}
	bf.vfx[#bf.vfx + 1] = fx

	M.place(bf, fx)

	return fx
end

function M.chargeEntry(bf, unit)
	local runtime = M.runtime(unit)
	local v1 = {
		t = 0,
		part = "charge",
		_spellEchoSeen = false,
		kind = "dimensional_duel",
		dur = math.huge,
		owner = unit,
		style = runtime.style,
		seed = math.floor((unit.x or 0) * 3 + (unit.y or 0) * 7) % 89,
		pixel = math.max(1, math.floor(require("src.game.projectiles").spellblade_vortex.drawSize(bf) / 32 + 0.5))
	}
	local v2 = M.pose(bf, unit, false)

	v1.a = {
		x = v2.footX,
		y = v2.footY,
		pose = v2.quad and v2 or nil
	}
	bf.vfx = bf.vfx or {}
	bf.vfx[#bf.vfx + 1] = v1

	return v1
end

local s1 = {
	"shotPending",
	"pendingTarget",
	"_pendingGoblinHit",
	"_pendingOrcHit",
	"_meleeLoop",
	"_pendingHowlHit",
	"_pendingFirebreatherHit",
	"_pendingLizardHunterThrow",
	"_pendingJesterPrankHit"
}

local function fn3(enemy)
	for i, item in ipairs(s1) do
		if item ~= "shotPending" and item == "_meleeLoop" then
			-- block empty
		end

		enemy[item] = nil
	end
end

function M.sever(bf, a1)
	local ally2 = a1.ally

	local function fn7(ally3)
		return ally3 ~= nil and (ally3 == a1.owner or ally3 == ally2)
	end

	for i, enemy in ipairs(bf.enemies or {}) do
		if enemy ~= a1.enemy and (fn7(enemy.target) or fn7(enemy.pendingTarget)) then
			fn3(enemy)

			enemy.target = nil
		end
	end

	local enemy2 = a1.enemy

	if not fn7(enemy2.target) then
		fn3(enemy2)

		enemy2.target = nil
	end

	if enemy2.pendingTarget and not fn7(enemy2.pendingTarget) then
		fn3(enemy2)
	end

	for j, ally in ipairs(bf.allies or {}) do
		if not fn7(ally) and ally.target == a1.enemy then
			ally.target = nil
		end
	end

	if ally2 and (ally2.target ~= enemy2 or ally2.pendingTarget and ally2.pendingTarget ~= enemy2) then
		ally2.target, ally2.shotPending, ally2.pendingTarget = nil, false
	end

	for k, proj in ipairs(bf.projectiles or {}) do
		if proj.owner == a1.enemy or proj.owner == a1.owner then
			proj.alive = false
		end
	end

	if enemy2._bramblePrison then
		for i2, item in ipairs(bf.vfx or {}) do
			if item.kind == "bramble_prison" and item.prison == enemy2._bramblePrison then
				bramble_prison.release(bf, item, "break")
			end
		end
	end

	if enemy2._batSummonCasting then
		enemy2._batSummonCasting, enemy2._batSummonFired, enemy2._batSummonT, enemy2._batSkillManualAdvanced = false, false, nil, false

		if enemy2.anim and enemy2.anim.name == "skill" then
			enemy2.anim.name, enemy2.anim.frame, enemy2.anim.t = "idle", 1, 0
		end
	end

	if enemy2._summonPending then
		enemy2._summonPending, enemy2._summonFired = false, false

		if enemy2.anim and enemy2.anim.name == "attack2" then
			enemy2.anim.name, enemy2.anim.frame, enemy2.anim.t = "idle", 1, 0
		end
	end

	if enemy2._succubusCharmedTarget then
		require("src.game.enemy_skills").succubus.releaseCharm(enemy2._succubusCharmedTarget)
	end
end

function M.settle(unit)
	if not unit then
		return
	end

	if unit._marshDriveAir then
		unit._marshDriveAir.landed = true
	end

	local EnemySkills = require("src.game.enemy_skills")
	local clawedDemonLeap = unit._clawedDemonLeap or unit._highDemonDrive or unit._spaceKnightBashCast or unit._spaceCavalryGravityJump or unit._crystalGuardBarrierState or unit._greatswordRiderMarshLeap or unit._hellEnforcerExecution

	if unit._hellEnforcerExecution then
		EnemySkills.hell_enforcer.cancel(unit)
	end

	if unit._clawedDemonLeap then
		EnemySkills.clawed_demon.releaseOnDeath(unit)
	end

	if unit._highDemonDrive then
		EnemySkills.high_demon.releaseOnDeath(unit)
	end

	if unit._spaceKnightBashCast then
		EnemySkills.space_knight.releaseOnDeath(unit)
	end

	if unit._spaceCavalryGravityJump then
		EnemySkills.space_cavalry.releaseOnDeath(unit)
	end

	if unit._crystalGuardBarrierState then
		EnemySkills.crystal_guard.releaseOnDeath(unit)
	end

	if unit._greatswordRiderMarshLeap then
		unit._greatswordRiderMarshLeap, unit._greatswordRiderMarshLeapGroundX, unit._greatswordRiderMarshLeapGroundY = nil
	end

	if type(unit._pendingGoblinHit) == "table" and unit._pendingGoblinHit.marshDrivePuddle then
		unit._pendingGoblinHit = nil
	end

	if clawedDemonLeap and isUnitAlive(unit) and unit.anim then
		unit.anim.name, unit.anim.frame, unit.anim.t, unit.anim.reverse, unit.anim._desynced = "idle", 1, 0, nil, true
	end
end

local function fn4(ally, a1, a2)
	local v1 = a1 - (ally.x or 0)
	local v2 = a2 - (ally.y or 0)

	ally.x, ally.y = a1, a2
	ally._awakeningTeleported = true

	for i, item in ipairs({
		"colX",
		"_bodyColX"
	}) do
		if ally[item] then
			ally[item] = ally[item] + v1
		end
	end

	for j, item2 in ipairs({
		"colY",
		"_bodyColY"
	}) do
		if ally[item2] then
			ally[item2] = ally[item2] + v2
		end
	end

	ally._posLerp, ally._kb, ally._lizardBruteAttackLock, ally._hellEnforcerExecutionLock = nil
	ally._stage6RiftSafeX, ally._stage6RiftSafeY = a1, a2

	if ally._stage6RiftPlacementSafeX ~= nil then
		ally._stage6RiftPlacementSafeX, ally._stage6RiftPlacementSafeY = a1, a2
	end
end

M.moveTo = fn4

local function fn5(bf, owner)
	if bf.entityGroundPoint then
		local v1, v2 = bf:entityGroundPoint(owner)

		if v2 then
			return v2 - (owner.y or 0)
		end
	end

	return 30
end

local function fn6(a1)
	local v1 = math.min(a1.a.x, a1.b.x)
	local v2 = math.max(a1.a.x, a1.b.x)

	if a1.c then
		v1, v2 = math.min(v1, a1.c.x), math.max(v2, a1.c.x)
	end

	return (v1 + v2) * 0.5
end

function M.slots(bf, owner, enemy, ally)
	local v1 = (enemy.x or 0) >= (owner.x or 0) and 1 or -1
	local v2 = ((owner.x or 0) + (enemy.x or 0)) * 0.5
	local area = bf.area
	local v3 = -math.huge
	local huge = math.huge

	if area and area.w then
		v3, huge = area.x + area.w * 0.16 + M.HALF, area.x + area.w * 0.85 - M.HALF
	end

	local v4 = math.max(v3, math.min(huge, v2))
	local list = {}

	for i, item in ipairs(bf.vfx or {}) do
		local v5 = item.kind == "dimensional_duel" and item.part == "duel" and item.duel

		if v5 and not v5.over and v5.slots and v5.owner ~= owner then
			list[#list + 1] = fn6(v5.slots)
		end
	end

	if #list > 0 then
		local v6 = M.HALF * 2 + 8
		local v7 = v4
		local v8
		local v9 = {
			v4,
			v3,
			huge
		}

		for j, item2 in ipairs(list) do
			v9[#v9 + 1] = item2 - v6
			v9[#v9 + 1] = item2 + v6
		end

		for k, item3 in ipairs(v9) do
			item3 = math.max(v3, math.min(huge, item3))

			local huge2 = math.huge

			for i2, item4 in ipairs(list) do
				huge2 = math.min(huge2, math.abs(item3 - item4))
			end

			local v10 = v6 <= huge2 and -math.abs(item3 - v4) or huge2 - 1000000000

			if item3 > -math.huge and item3 < math.huge and (not v8 or v8 < v10) then
				v7, v8 = item3, v10
			end
		end

		v4 = v7
	end

	local groundTopY = tonumber(bf.groundTopY)
	local v11 = groundTopY and groundTopY - 4 - fn5(bf, owner) or math.min(owner.y or 0, enemy.y or 0) - M.LIFT

	local function fn7(a1)
		local bodyColW = a1._bodyColW or 24

		return bodyColW, (a1._bodyColX and a1._bodyColX + bodyColW * 0.5 or a1.x or 0) - (a1.x or 0)
	end

	local v12, v13 = fn7(owner)
	local v14, v15 = fn7(enemy)
	local v16 = (v12 + v14) * 0.5 - M.CONTACT

	if not ally then
		return {
			x = v4 - v1 * v16 * 0.5 - v13,
			y = v11,
			face = v1
		}, {
			x = v4 + v1 * v16 * 0.5 - v15,
			y = v11,
			face = -v1
		}
	end

	local v17, v18 = fn7(ally)
	local v19 = (v14 + v17) * 0.5 - M.CONTACT
	local v20 = v4 + v1 * (v16 - v19) * 0.5

	return {
		x = v20 - v1 * v16 - v13,
		y = v11,
		face = v1
	}, {
		x = v20 - v15,
		y = v11,
		face = -v1
	}, {
		x = v20 + v1 * v19 - v18,
		y = v11,
		face = -v1
	}
end

function M.hold(bf, snapshot)
	local v1 = snapshot.stage == "away" or snapshot.stage == "leave"

	for i, item in ipairs({
		"a",
		"b",
		"c"
	}) do
		local ally = item == "a" and snapshot.owner or item == "b" and snapshot.enemy or snapshot.ally
		local homes = (v1 and snapshot.slots or snapshot.homes)[item]

		if ally and ally.alive and homes then
			fn4(ally, homes.x, homes.y)

			if v1 then
				ally.facing = homes.face

				if item == "b" and snapshot.ally and ally.target == snapshot.ally then
					ally.facing = -homes.face
				end
			end
		end
	end
end

function M.go(bf, snapshot)
	local fx = snapshot.fx
	local v1 = snapshot.fx.t or 0
	local owner = snapshot.owner
	local enemy = snapshot.enemy
	local ally = snapshot.ally

	snapshot.slots = {}
	snapshot.slots.a, snapshot.slots.b, snapshot.slots.c = M.slots(bf, owner, enemy, ally)

	local v2 = owner.x or 0
	local v3 = (owner.y or 0) + fn5(bf, owner)
	local v4 = enemy.x or 0
	local v5 = (enemy.y or 0) + fn5(bf, enemy)

	if bf.entityGroundPoint then
		v2, v3 = bf:entityGroundPoint(owner)
		v4, v5 = bf:entityGroundPoint(enemy)
	end

	fx.homeA, fx.homeB = {
		x = v2,
		y = v3
	}, {
		x = v4,
		y = v5
	}
	snapshot.stage = "away"
	owner._dimensionalPocket, enemy._dimensionalPocket = snapshot, snapshot

	M.settle(owner)
	M.settle(enemy)

	local function fn7(owner2)
		if bf.entityGroundPoint then
			return bf:entityGroundPoint(owner2)
		end

		return owner2.x or 0, (owner2.y or 0) + fn5(bf, owner2)
	end

	if ally then
		local v6, v7 = fn7(ally)

		fx.homeC = {
			x = v6,
			y = v7
		}
		ally._dimensionalPocket = snapshot

		M.settle(ally)

		if ally._shadowStep then
			ally._shadowStep.fx.finished = true
			ally._shadowStep = nil
		end
	end

	M.hold(bf, snapshot)

	owner.target, enemy.target = enemy, owner

	if ally then
		ally.target = enemy

		M.stepIn(bf, snapshot)
	end

	local v8, v9 = fn7(owner)
	local v10, v11 = fn7(enemy)

	fx.awayA, fx.awayB = {
		x = v8,
		y = v9
	}, {
		x = v10,
		y = v11
	}

	if ally then
		local v12, v13 = fn7(ally)

		fx.awayC = {
			x = v12,
			y = v13
		}
	end

	fx.openT, fx._pocket, fx.trail, fx.trailT = v1, nil, {}
	fx.trailB, fx.trailBT, fx.trailC, fx.trailCT = nil
end

function M.leave(bf, snapshot)
	local fx = snapshot.fx
	local v1 = snapshot.fx.t or 0

	snapshot.stage = "leave"

	local IN = fx.goT and math.max(0, math.min(1, (v1 - fx.goT) / M.IN)) or 1

	fx.leaveT, fx.endT = v1 - M.OUT * (1 - IN), v1
	fx.homeT = fx.leaveT + M.OUT
end

function M.back(bf, snapshot)
	local fx = snapshot.fx

	if snapshot.stage == "away" or snapshot.stage == "leave" then
		for i, item in ipairs({
			"a",
			"b",
			"c"
		}) do
			local unit = item == "a" and snapshot.owner or item == "b" and snapshot.enemy or snapshot.ally
			local homes = snapshot.homes[item]

			if unit and unit.alive and homes then
				M.settle(unit)
				fn4(unit, homes.x, homes.y)

				unit.facing = homes.face
			end
		end

		fx.homeT, fx.trail, fx.trailT = fx.t or 0, {}
		fx.trailB, fx.trailBT, fx.trailC, fx.trailCT = nil
	end

	snapshot.owner._dimensionalPocket, snapshot.enemy._dimensionalPocket = nil
	snapshot.over = true

	if rawget(snapshot.owner, "_dimensionalDuel") == snapshot then
		snapshot.owner._dimensionalDuel = nil
	end

	if rawget(snapshot.enemy, "_dimensionalDuel") == snapshot then
		snapshot.enemy._dimensionalDuel = nil
	end

	local ally = snapshot.ally

	if ally then
		if rawget(ally, "_dimensionalPocket") == snapshot then
			ally._dimensionalPocket = nil
		end

		if rawget(ally, "_dimensionalDuel") == snapshot then
			ally._dimensionalDuel = nil
		end
	end

	if fx.openT and not fx.endT then
		fx.endT = fx.t or 0
	end
end

local s2 = {
	"isSummon",
	"isClone",
	"isShadowMinion",
	"isFireSpirit",
	"isFlameSpirit",
	"isHusk",
	"isUndyingSoul",
	"isDecoyDummy",
	"isGuardianGolem",
	"isWildBeast",
	"isWoodenWatchtower",
	"isItemEffect",
	"_itemOwner",
	"isMirror",
	"isTower"
}

function M.companionOk(bf, unit, unit2)
	if not unit2 or unit2 == unit or unit2.side and unit2.side ~= "ally" or not isUnitAlive(unit2) then
		return false
	end

	for i, item in ipairs(s2) do
		if unit2[item] then
			return false
		end
	end

	if unit2._venomMawSwallowed or unit2._succubusCharm or unit2._wastelandPiperCharm or unit2._tricksterCharm or unit2._caveBasiliskPetrified or unit2._oathHelmStone or unit2._hellEnforcerExecutionLock or unit2._spaceWizardExchangeMotion or unit2._marshDriveAir or unit2._spaceKnightLaunch or unit2._cosmicPressure or unit2._starJudgeScaleAirborne or unit2._escapeCloakRetreat or unit2._collisionDrivePassenger then
		return false
	end

	if require("src.game.combat").wooden_watchtower.mounted(unit2) then
		return false
	end

	local skill = unit2.skill

	if unit2._casting or unit2._forceAnim or unit2._collisionWindup or shadow_step.busy(bf, unit2) or skill and (skill.flashCast or skill.burstCast or skill.state == "casting" or skill.state == "precast") then
		return false
	end

	return not M.of(unit2) and not rawget(unit2, "_dimensionalPocket") and not rawget(unit2, "_dimensionalSlit")
end

function M.companion(bf, unit, distFn)
	local allyRange = tonumber(M.runtime(unit).allyRange)

	if not allyRange or allyRange <= 0 then
		return nil
	end

	distFn = distFn or bf._awakeningMetric

	local currentStage = tonumber(bf.stage or bf.currentStage or 1) == 6
	local Stage6Rift = require("src.game.combat").stage6_rift

	local function fn7(ally)
		local v5 = Stage6Rift.entityLane(bf, ally)

		if v5 == nil then
			v5 = ally._stage6WaveLane == "upper" and -1 or ally._stage6WaveLane == "lower" and 1 or nil
		end

		return v5
	end

	local v1 = currentStage and fn7(unit)
	local v2
	local v3

	for i, unit2 in ipairs(bf.allies or {}) do
		if M.companionOk(bf, unit, unit2) and (not currentStage or v1 ~= nil and fn7(unit2) == v1) then
			local v4 = distFn and distFn(unit, unit2) or ((unit2.x or 0) - (unit.x or 0))^2 + ((unit2.y or 0) - (unit.y or 0))^2

			if v4 <= allyRange * allyRange and (not v3 or v4 < v3) then
				v2, v3 = unit2, v4
			end
		end
	end

	return v2
end

function M.stepIn(bf, snapshot)
	local ally = snapshot.ally
	local enemy = snapshot.enemy
	local v1 = snapshot.slots and snapshot.slots.c

	if not ally or not v1 or not ally.alive then
		return
	end

	local UnitAbilities = require("src.game.unit_abilities")

	local function fn7()
		if UnitAbilities.prism_spear_basic.limit(ally) then
			return UnitAbilities.prism_spear_basic.touches(bf, ally, enemy)
		end

		if UnitAbilities.angel_basic.matches(ally) then
			return UnitAbilities.angel_basic.canStart(bf, ally, enemy)
		end

		return true
	end

	if fn7() then
		return
	end

	local v2 = v1.x

	for i = 1, M.STEP_IN do
		fn4(ally, v2 + v1.face * i, v1.y)

		if fn7() then
			v1.x = ally.x

			return
		end
	end

	fn4(ally, v2, v1.y)
end

function M.part(bf, snapshot)
	local fx = snapshot.fx
	local v1 = snapshot.fx.t or 0

	if snapshot.stage == "out" then
		local OUT = math.max(0, math.min(1, (v1 - (fx.cutT or 0)) / M.OUT))

		fx.allyHomeT = v1 - M.IN * (1 - OUT)

		M.unhook(bf, snapshot)
	elseif snapshot.stage == "away" then
		local IN = fx.goT and math.max(0, math.min(1, (v1 - fx.goT) / M.IN)) or 1

		fx.allyLeaveT = v1 - M.OUT * (1 - IN)
		fx.allyHomeT = fx.allyLeaveT + M.OUT
		snapshot.allyLeaving = true
	end
end

function M.unhook(bf, snapshot)
	local ally = snapshot.ally

	if snapshot.stage ~= "out" and ally.alive and snapshot.homes.c then
		M.settle(ally)
		fn4(ally, snapshot.homes.c.x, snapshot.homes.c.y)

		ally.facing = snapshot.homes.c.face
		snapshot.fx.trailC, snapshot.fx.trailCT = nil
	end

	if rawget(ally, "_dimensionalPocket") == snapshot then
		ally._dimensionalPocket = nil
	end

	if rawget(ally, "_dimensionalDuel") == snapshot then
		ally._dimensionalDuel = nil
	end

	snapshot.ally, snapshot.allyLeaving = nil

	if snapshot.slots then
		snapshot.slots.c = nil
	end
end

function M.begin(bf, unit, target, a1, duration, distFn)
	local v1 = M.of(unit)

	if v1 then
		if v1.owner ~= unit or v1.enemy ~= target or v1.stage == "leave" then
			return nil
		end

		v1.t, v1.dur = 0, duration
		a1.duelDur = duration

		return v1
	end

	if M.of(target) then
		return nil
	end

	local v2 = M.companion(bf, unit, distFn)
	local elapsed = a1.t or 0
	local v3 = {
		t = 0,
		stage = "out",
		owner = unit,
		enemy = target,
		ally = v2,
		dur = duration,
		fx = a1,
		homes = {
			a = {
				x = unit.x or 0,
				y = unit.y or 0,
				face = (unit.facing or 1) < 0 and -1 or 1
			},
			b = {
				x = target.x or 0,
				y = target.y or 0,
				face = (target.facing or -1) < 0 and -1 or 1
			},
			c = v2 and {
				x = v2.x or 0,
				y = v2.y or 0,
				face = (v2.facing or 1) < 0 and -1 or 1
			} or nil
		}
	}

	unit._dimensionalDuel, target._dimensionalDuel = v3, v3
	unit._dimensionalSlit, target._dimensionalSlit = a1, a1

	if a1.ally and a1.ally ~= v2 and rawget(a1.ally, "_dimensionalSlit") == a1 then
		a1.ally._dimensionalSlit = nil
	end

	if v2 then
		v2._dimensionalDuel, v2._dimensionalSlit = v3, a1
	end

	a1.duel, a1.target, a1.ally, a1.duelDur = v3, target, v2, duration
	a1.cutT, a1.goT, a1.openT, a1.endT, a1.leaveT, a1.homeT, a1.homeA, a1.homeB = elapsed, elapsed + M.OUT
	a1.awayA, a1.awayB, a1._pocket = nil
	a1.c, a1.homeC, a1.awayC, a1.allyLeaveT, a1.allyHomeT = nil
	a1.trailB, a1.trailBT, a1.trailC, a1.trailCT = nil

	M.sever(bf, v3)

	return v3
end

function M.close(bf, snapshot)
	if snapshot.over then
		return
	end

	if snapshot.stage == "away" then
		M.leave(bf, snapshot)
	elseif snapshot.stage == "out" then
		local OUT = math.max(0, math.min(1, ((snapshot.fx.t or 0) - (snapshot.fx.cutT or 0)) / M.OUT))

		snapshot.fx.homeT = (snapshot.fx.t or 0) - M.IN * (1 - OUT)

		M.back(bf, snapshot)
	end
end

function M.onAnimation(bf, unit, a1, a2, fn, distFn, fn7)
	local skill = unit.skill
	local duelCast = skill and skill.duelCast

	if not duelCast then
		return
	end

	local v1 = M.anim(unit)

	if not M.canAct(unit) or not unit.anim or unit.anim.name ~= v1 then
		M.finish(unit)

		return
	end

	local runtime = M.runtime(unit)
	local releaseFrame = tonumber(skill.releaseFrame) or tonumber(runtime.releaseFrame) or 6

	if not duelCast.struck and releaseFrame <= (unit.anim.frame or 1) then
		unit.anim.frame, unit.anim.t = releaseFrame, 0
		duelCast.struck = true

		if duelCast.charge and not duelCast.charge.releaseT then
			duelCast.charge.releaseT = duelCast.charge.t or 0
		end

		local target = duelCast.target

		if not M.targetable(bf, unit, target, fn) then
			target = M.pick(bf, unit, fn, distFn)
		end

		if not target then
			return
		end

		local SpellbladeVortex = require("src.game.projectiles").spellblade_vortex
		local px, py = SpellbladeVortex.targetPoint(bf, target)
		local v2 = SpellbladeVortex.targetCover(bf, target)
		local v3 = (target.x or 0) >= (unit.x or 0) and 1 or -1
		local v4 = math.max(1, math.floor(SpellbladeVortex.drawSize(bf) / 32 + 0.5))

		bf.vfx = bf.vfx or {}
		bf.vfx[#bf.vfx + 1] = {
			part = "slash",
			t = 0,
			kind = "dimensional_duel",
			dur = math.huge,
			owner = unit,
			target = target,
			style = runtime.style,
			pixel = v4,
			face = v3,
			hit = {
				x = px,
				y = py,
				half = v2 and v2.half or 20
			},
			life = tonumber(runtime.slashLife)
		}

		if fn7 then
			fn7(target, (a2 or 0) * (tonumber(runtime.dmgMul) or 2), unit, nil, {
				battleSkillDamage = true,
				basicAttack = false,
				dimensionalDuel = true
			})
		end

		local duration = tonumber(runtime.duration) or 2.5

		unit._aspdBuff, unit._aspdBuffT, unit._aspdBuffDur = tonumber(runtime.aspdBonus) or 0.5, duration, duration

		require("src.game.awakening").temporalSupport(bf, unit, nil, duration)

		local v5 = M.entry(bf, unit)

		v5.hasteEnd = (v5.t or 0) + duration
		v5.hit = v5.hit or {
			x = px,
			y = py,
			half = v2 and v2.half or 20
		}

		if isUnitAlive(target) and not M.isBoss(target) and not target.isCrystalGuardWall and not M.last(bf, target) and M.begin(bf, unit, target, v5, duration, distFn) then
			v5.hit = {
				x = px,
				y = py,
				half = v2 and v2.half or 20
			}

			require("src.game.awakening").temporalSupport(bf, unit, M.of(unit) and M.of(unit).ally, duration)
		end

		return
	end

	local animations = a1 and a1.animations and a1.animations[v1]

	if (unit.anim.frame or 1) > (animations and animations.frames or 9) then
		M.finish(unit)
	end
end

function M.trackCharge(bf, fx)
	local elapsed = fx.t or 0
	local v1 = math.max(0, elapsed - (fx.lastT or elapsed))

	fx.lastT = elapsed

	local owner = fx.owner

	if not isUnitAlive(owner) then
		fx.finished = true

		return
	end

	if fx.releaseT and (bf.timeStopT or 0) > 0 and not fn1(owner) then
		fx.releaseT = fx.releaseT + v1
	end

	local duelCast = owner.skill and owner.skill.duelCast

	if not fx.releaseT and (not duelCast or duelCast.charge ~= fx) then
		fx.releaseT = elapsed
	end

	local v2 = M.pose(bf, owner, false)

	fx.a = {
		x = v2.footX,
		y = v2.footY,
		pose = v2.quad and v2 or nil
	}

	if fx.releaseT and elapsed - fx.releaseT >= M.CHARGE then
		fx.finished = true
	end
end

function M.track(bf, fx)
	local elapsed = fx.t or 0

	if fx.part == "slash" then
		if elapsed > (fx.life or M.SLASH) then
			fx.finished = true
		end

		return
	end

	if fx.part == "charge" then
		M.trackCharge(bf, fx)

		return
	end

	local v1 = math.max(0, elapsed - (fx.lastT or elapsed))

	fx.lastT = elapsed

	if (bf.timeStopT or 0) > 0 and (not fx.owner or not fn1(fx.owner)) then
		for i, item in ipairs({
			"hasteEnd",
			"goT",
			"homeT",
			"leaveT",
			"endT",
			"openT",
			"cutT",
			"allyLeaveT",
			"allyHomeT"
		}) do
			if fx[item] then
				fx[item] = fx[item] + v1
			end
		end

		v1 = 0
	end

	local duel = fx.duel

	if duel and not duel.over then
		duel.t = duel.t + v1

		local enemy = duel.enemy
		local ally = duel.ally

		if ally and not duel.allyLeaving and (not isUnitAlive(ally) or ally._succubusCharm or ally._wastelandPiperCharm) then
			M.part(bf, duel)
		end

		if duel.ally and duel.allyLeaving and elapsed >= (fx.allyHomeT or 0) then
			M.unhook(bf, duel)
		end

		local v2 = not isUnitAlive(duel.owner) or not isUnitAlive(enemy) or enemy._tricksterCharm or enemy._succubusCharm or M.isBoss(enemy) or M.last(bf, enemy)

		if duel.stage == "out" then
			if v2 then
				M.close(bf, duel)
			elseif elapsed >= (fx.goT or 0) then
				M.go(bf, duel)
			end
		elseif duel.stage == "away" and (v2 or duel.t >= duel.dur - M.OUT) then
			M.leave(bf, duel)
		end

		if not duel.over and duel.stage == "leave" and elapsed >= (fx.homeT or 0) then
			M.back(bf, duel)
		end

		if not duel.over then
			M.hold(bf, duel)
		end
	end

	if fx.homeT and elapsed > fx.homeT + M.IN then
		for j, item2 in ipairs({
			fx.owner,
			fx.target
		}) do
			if item2 and rawget(item2, "_dimensionalSlit") == fx then
				item2._dimensionalSlit = nil
			end
		end
	end

	local ally2 = fx.ally

	if ally2 and rawget(ally2, "_dimensionalSlit") == fx and (fx.allyHomeT and elapsed > fx.allyHomeT + M.IN or fx.homeT and elapsed > fx.homeT + M.IN) then
		ally2._dimensionalSlit = nil
	end

	if not isUnitAlive(fx.owner) then
		fx.hasteEnd = math.min(fx.hasteEnd or elapsed, elapsed)
	end

	M.place(bf, fx)

	if not (duel and not duel.over) and elapsed - math.max(fx.hasteEnd or 0, fx.endT or 0, (fx.homeT or 0) + M.IN) > M.LINGER then
		fx.finished = true

		for k, item3 in ipairs({
			fx.owner,
			fx.target
		}) do
			if item3 and rawget(item3, "_dimensionalSlit") == fx then
				item3._dimensionalSlit = nil
			end
		end

		if ally2 and rawget(ally2, "_dimensionalSlit") == fx then
			ally2._dimensionalSlit = nil
		end
	end
end

function M.endBattle(bf)
	for i, item in ipairs(bf and bf.vfx or {}) do
		local snapshot = item.kind == "dimensional_duel" and item.duel

		if snapshot and not snapshot.over then
			snapshot.stage = snapshot.stage == "out" and "out" or "leave"

			M.back(bf, snapshot)
		end
	end

	for j, unit in ipairs(bf and bf.allies or {}) do
		if M.matches(unit) and unit.skill.duelCast then
			M.finish(unit)
		end

		unit._dimensionalDuel, unit._dimensionalPocket, unit._dimensionalSlit = nil
	end

	for k, enemy in ipairs(bf and bf.enemies or {}) do
		enemy._dimensionalDuel, enemy._dimensionalPocket, enemy._dimensionalSlit = nil
	end

	for i2, item2 in ipairs(bf and bf.vfx or {}) do
		if item2.kind == "dimensional_duel" then
			item2.finished = true
		end
	end
end

return M
