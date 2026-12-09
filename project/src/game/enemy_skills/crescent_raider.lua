-- Submodule: src.game.enemy_skills.crescent_raider

local M = {}
local Stage6Rift = require("src.game.combat").stage6_rift
local s1 = 4
local s2 = 8
local s3 = 2
local s4 = 0.08
local s5 = 0.4
local s6 = 2
local s7 = 5
local s8 = 6
local s9 = 10
local s10 = {
	"_pendingCavalryHit",
	"_pendingDuelistHit",
	"_pendingWarriorHit",
	"_pendingSpearHit",
	"_pendingBoarHit",
	"_pendingPantherHit",
	"_pendingColossusHit",
	"_pendingHowlHit",
	"_pendingBerserkHit",
	"_pendingOrcHit",
	"_pendingGoblinHit",
	"_pendingJesterPrankHit",
	"_pendingFirebreatherHit"
}

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and not unit._venomMawSwallowed and not unit.isUndyingSoul and (tonumber(unit.hp) == nil or (tonumber(unit.hp) or 0) > 0)
end

local function fn1(unit, a1)
	if not unit or not unit.anim then
		return
	end

	unit.anim.name = "attack3"
	unit.anim.frame = math.max(1, math.min(s9, math.floor(tonumber(a1) or 1)))
	unit.anim.t = 0
	unit.anim.reverse = nil
	unit.anim._desynced = true
end

local function fn2(unit)
	if not unit then
		return
	end

	unit.target, unit.pendingTarget, unit.shotPending = nil, nil, false
	unit._meleeLoop = false
	unit._pendingGoblinHit, unit._pendingOrcHit = nil
	unit._pendingHowlHit, unit._pendingJesterPrankHit = nil
end

local function fn3(a1, a2)
	if math.atan2 then
		return math.atan2(a2, a1)
	end

	if a1 == 0 then
		return a2 >= 0 and math.pi * 0.5 or -math.pi * 0.5
	end

	local v1 = math.atan(a2 / a1)

	if a1 < 0 then
		v1 = v1 + math.pi
	end

	return v1
end

local function fn4(ally)
	if ally and ally.colX and ally.colY and ally.colW and ally.colH then
		return ally.colX + ally.colW * 0.5, ally.colY + ally.colH * 0.5
	end

	return tonumber(ally and ally.x) or 0, tonumber(ally and ally.y) or 0
end

local function fn5(bf, unit)
	local v1 = Stage6Rift.entityLane(bf, unit)

	if v1 ~= -1 and v1 ~= 1 then
		return nil
	end

	local list = {}

	for i, unit2 in ipairs(bf and bf.allies or {}) do
		if unit2.side == "ally" and isUnitAlive(unit2) and Stage6Rift.entityLane(bf, unit2) == -v1 and not require("src.game.unit_abilities").dimensional_duel.separated(bf, unit, unit2) then
			list[#list + 1] = unit2
		end
	end

	if #list == 0 then
		return nil
	end

	return list[(love and love.math and love.math.random or math.random)(1, #list)]
end

local function fn6(opts, ally)
	if type(opts) ~= "table" or opts.skillDamage == true or opts.battleSkillDamage == true or opts.basicAttack == false then
		return false
	end

	if opts.target == ally then
		return true
	end

	for i, target in ipairs(opts.targets or {}) do
		if target == ally then
			return true
		end
	end

	return false
end

local function fn7(opts, ally)
	if not opts or not opts.alive or opts.side == "enemy" or opts.basicAttack ~= true then
		return false
	end

	if opts.targetOnly then
		return opts.targetOnly == ally
	end

	local v1, v2 = fn4(ally)
	local v3 = v1 - (tonumber(opts.x) or 0)
	local v4 = v2 - (tonumber(opts.y) or 0)
	local vx = tonumber(opts.vx) or 0
	local vy = tonumber(opts.vy) or 0
	local distSq = vx * vx + vy * vy
	local v5 = v3 * vx + v4 * vy

	if distSq <= 0.0001 or v5 <= 0 then
		return false
	end

	local v6 = math.max(0, v3 * v3 + v4 * v4 - v5 * v5 / distSq)
	local colH = math.max(10, (tonumber(ally.colW) or 20) * 0.5, (tonumber(ally.colH) or 20) * 0.5)

	return v6 <= colH * colH
end

local function fn8(bf, ally)
	for i, unit in ipairs(bf and bf.allies or {}) do
		if unit.side == "ally" and isUnitAlive(unit) then
			if unit.shotPending and unit.pendingTarget == ally then
				return true
			end

			for j, item in ipairs(s10) do
				if fn6(unit[item], ally) then
					return true
				end
			end

			if unit.target == ally then
				local v1, v2 = fn4(unit)
				local v3, v4 = fn4(ally)
				local v5 = v3 - v1
				local v6 = v4 - v2
				local distance = math.max(1, tonumber(unit.distance) or 50) + 6

				if v5 * v5 + v6 * v6 <= distance * distance then
					return true
				end
			end
		end
	end

	for k, opts in ipairs(bf and bf.projectiles or {}) do
		if fn7(opts, ally) then
			return true
		end
	end

	return false
end

local function fn9(bf, fx)
	if not bf then
		return
	end

	bf.vfx = bf.vfx or {}

	local v1 = tonumber(fx.x) or 0
	local v2 = tonumber(fx.y) or 0
	local v3 = fn3(tonumber(fx.vx) or 1, tonumber(fx.vy) or 0)

	bf.vfx[#bf.vfx + 1] = {
		kind = "crescent_deflect",
		isProjectile = true,
		t = 0,
		dur = 0.26,
		x = v1,
		y = v2,
		ang = v3
	}
end

local function fn10(bf, ally, damage)
	if not bf then
		return
	end

	bf.vfx = bf.vfx or {}

	local v1, v2 = fn4(ally)
	local v3
	local v4

	if not damage then
		v3, v4 = v1 - 20, v2
	else
		v3, v4 = fn4(damage)
	end

	local v5 = fn3(v3 - v1, v4 - v2)
	local v6 = v1 + math.cos(v5) * 12
	local v7 = v2 + math.sin(v5) * 12

	bf.vfx[#bf.vfx + 1] = {
		kind = "crescent_deflect",
		isMelee = true,
		t = 0,
		dur = 0.22,
		x = v6,
		y = v7,
		ang = v5
	}
end

function M.matches(unit)
	if not unit then
		return false
	end

	local kind = tostring(unit.kind or "")
	local skin = tostring(unit.skin or "")

	return kind == "Crescent Raider" or kind == "초승달 약탈자" or kind == "초승달 약탈자 (Crescent Raider)" or skin == "Crescent Raider" or skin == "초승달 약탈자" or skin == "초승달 약탈자 (Crescent Raider)"
end

function M.isActive(unit)
	return M.matches(unit) and unit._crescentRaiderFlurryActive == true
end

local function fn11(unit, crescentRaiderFlurryCd)
	fn2(unit)

	unit._crescentRaiderFlurryState = {
		t = 0,
		phase = "startup"
	}
	unit._crescentRaiderFlurryNext = unit._crescentRaiderFlurryClock + crescentRaiderFlurryCd
	unit._crescentRaiderFlurryActive = nil
	unit._bossSkillBusy, unit._bossSkillManualAnim = true, true

	fn1(unit, 1)
end

local function fn12(unit)
	unit._crescentRaiderFlurryState = nil
	unit._crescentRaiderFlurryActive = nil
	unit._bossSkillBusy, unit._bossSkillManualAnim = nil

	if isUnitAlive(unit) and unit.anim then
		unit.anim.name, unit.anim.frame, unit.anim.t = "idle", 1, 0
		unit.anim.reverse = nil
		unit.anim._desynced = true
	end
end

function M.update(a1, unit, a2, a3, a4, a5)
	if not a1 or not M.matches(unit) or not isUnitAlive(unit) then
		return false
	end

	local v1 = math.max(0, tonumber(a2) or 0)
	local crescentRaiderFlurryCd = math.max(0.1, tonumber(unit.crescentRaiderFlurryCd) or s2)
	local crescentRaiderFlurryDur = math.max(0.1, tonumber(unit.crescentRaiderFlurryDur) or s3)
	local crescentRaiderFlurryFrameDur = math.max(0.02, tonumber(unit.crescentRaiderFlurryFrameDur) or s4)

	unit._crescentRaiderFlurryClock = tonumber(unit._crescentRaiderFlurryClock) or 0
	unit._crescentRaiderFlurryNext = tonumber(unit._crescentRaiderFlurryNext) or math.max(0.1, tonumber(unit.crescentRaiderFlurryFirstDelay) or s1)

	if a5 then
		unit._crescentRaiderFlurryClock = unit._crescentRaiderFlurryClock + v1
	end

	local crescentRaiderFlurryState = unit._crescentRaiderFlurryState

	if not crescentRaiderFlurryState then
		unit._crescentRaiderFlurryActive = nil
		unit._bossSkillBusy, unit._bossSkillManualAnim = nil

		if a5 and unit._crescentRaiderFlurryClock >= unit._crescentRaiderFlurryNext then
			fn11(unit, crescentRaiderFlurryCd)

			return true
		end

		return false
	end

	unit._bossSkillBusy, unit._bossSkillManualAnim = true, true

	fn2(unit)

	if not a5 then
		return true
	end

	crescentRaiderFlurryState.t = (tonumber(crescentRaiderFlurryState.t) or 0) + v1

	if crescentRaiderFlurryState.phase == "startup" then
		fn1(unit, 1)

		if crescentRaiderFlurryFrameDur <= crescentRaiderFlurryState.t then
			crescentRaiderFlurryState.phase, crescentRaiderFlurryState.t = "spin", crescentRaiderFlurryState.t - crescentRaiderFlurryFrameDur
			unit._crescentRaiderFlurryActive = true
		end
	end

	if crescentRaiderFlurryState.phase == "spin" then
		if crescentRaiderFlurryDur <= crescentRaiderFlurryState.t then
			crescentRaiderFlurryState.phase, crescentRaiderFlurryState.t = "recovery", crescentRaiderFlurryState.t - crescentRaiderFlurryDur
			unit._crescentRaiderFlurryActive = nil
		else
			fn1(unit, s6 + math.floor(crescentRaiderFlurryState.t / crescentRaiderFlurryFrameDur) % (s7 - s6 + 1))

			return true
		end
	end

	if crescentRaiderFlurryState.phase == "recovery" then
		local v2 = s9 - s8 + 1

		if crescentRaiderFlurryState.t >= crescentRaiderFlurryFrameDur * v2 then
			fn12(unit)

			return false
		end

		fn1(unit, s8 + math.min(v2 - 1, math.floor(crescentRaiderFlurryState.t / crescentRaiderFlurryFrameDur)))
	end

	return true
end

function M.blocksDamageToEnemy(bf, unit, damage, a1)
	if not bf or not M.isActive(unit) then
		return false
	end

	local valType = type(a1) == "table" and a1 or {}

	if valType.battleSkillDamage == true or valType.skillDamage == true or valType.skillAttack == true or valType.skillBig == true or valType.forceSkillBig == true or valType.basicAttack ~= true then
		return false
	end

	unit.hitFlash = {
		t = 0,
		dur = 0.12,
		color = {
			0.2,
			0.88,
			1
		}
	}

	fn10(bf, unit, damage)

	return true
end

function M.tryDeflectProjectile(bf, opts, unit)
	if not bf or not opts or not opts.alive or not M.isActive(unit) or opts.side == "enemy" or opts.basicAttack ~= true or opts.battleSkillDamage == true or opts.crescentRaiderDeflected or not not opts.visualOnly then
		return false
	end

	local ally = fn5(bf, unit)

	fn9(bf, opts)

	unit.hitFlash = {
		t = 0,
		dur = 0.12,
		color = {
			0.38,
			0.82,
			1
		}
	}

	if not ally then
		opts.alive = false

		return true
	end

	local vx = tonumber(opts.vx) or 0
	local vy = tonumber(opts.vy) or 0
	local dist = math.sqrt(vx * vx + vy * vy)
	local v1 = math.max(200, math.min(360, dist > 1 and dist or 260))
	local v2, v3 = fn4(ally)
	local v4 = v2 - (tonumber(opts.x) or 0)
	local v5 = v3 - (tonumber(opts.y) or 0)
	local dist2 = math.sqrt(v4 * v4 + v5 * v5)

	if not (dist2 > 0.0001) then
		v4 = dist > 1 and -vx / dist or -1
		v5 = dist > 1 and -vy / dist or 0
	else
		v4, v5 = v4 / dist2, v5 / dist2
	end

	opts.crescentRaiderDeflected = true
	opts.crescentRaiderDeflectTarget = ally
	opts.side, opts.owner = "enemy", unit
	opts.targetOnly = ally
	opts.dmg = math.max(1, math.floor((tonumber(opts.dmg) or 0) * math.max(0, tonumber(unit.crescentRaiderFlurryReflectFrac) or s5) + 0.5))
	opts.hitTargets, opts.pierce, opts.knockback = {}
	opts.basicAttack, opts.battleSkillDamage = nil
	opts.basicAttackCounted, opts.maxTargets = true, 1
	opts.overdriveChop, opts.isBrace = nil
	opts.shackleSlowFrac, opts.bindingDur = nil
	opts.galeBowSlowFrac, opts.deadlyBulletDamageTakenFrac = nil
	opts.stingerPoison, opts.dragonkinFlameMud = nil
	opts.caveBasiliskPetrify, opts.gazerGaze = nil
	opts.eyeWarlockDarkOrb, opts.spaceHunterGravityArrow = nil
	opts.bloodMoonSlash = nil
	opts.state, opts.phase, opts.targetsRef = "flight"
	opts.didDamage, opts.maxTravel = false
	opts.startX, opts.startY = opts.x, opts.y
	opts.minHitTravel = 8
	opts.life = math.max(tonumber(opts.life) or 0, 2.5)
	opts.x = (tonumber(opts.x) or 0) + v4 * 4
	opts.y = (tonumber(opts.y) or 0) + v5 * 4
	opts.vx, opts.vy = v4 * v1, v5 * v1
	opts.dirX, opts.dirY = v4, v5
	opts.rot = fn3(v4, v5)

	return true
end

function M.updateDeflectedProjectile(a1, a2)
	if not a1 or not a2 or not a2.crescentRaiderDeflected then
		return false
	end

	return isUnitAlive(a2.crescentRaiderDeflectTarget)
end

function M.releaseOnDeath(self)
	if not self then
		return
	end

	self._crescentRaiderFlurryState = nil
	self._crescentRaiderFlurryActive = nil
	self._bossSkillBusy, self._bossSkillManualAnim = nil
end

M.constants = {
	FIRST_DELAY = s1,
	COOLDOWN = s2,
	DURATION = s3,
	FRAME_DURATION = s4,
	REFLECT_DAMAGE_FRAC = s5
}

return M
