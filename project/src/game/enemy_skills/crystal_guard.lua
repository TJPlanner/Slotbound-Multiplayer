-- Submodule: src.game.enemy_skills.crystal_guard

local M = {}
local Stage6Rift = require("src.game.combat").stage6_rift
local s1 = 8
local s2 = 8
local s3 = 0.11
local s4 = 4
local s5 = 8
local s6 = 1100
local s7 = 6
local s8 = 34
local s9 = 0.48
local s10 = 35
local s11 = 0.6
local s12 = 0.3

local function isUnitAlive(unit)
	return unit and unit.alive == true and unit.dying ~= true and (tonumber(unit.hp) or 0) > 0
end

local function fn1(unit)
	return isUnitAlive(unit) and unit.isCrystalGuardWall == true
end

local function fn2(a1)
	if a1 and a1.colX and a1.colY and a1.colW and a1.colH then
		return a1.colX + a1.colW * 0.5, a1.colY + a1.colH * 0.5
	end

	return tonumber(a1 and a1.x) or 0, tonumber(a1 and a1.y) or 0
end

local function fn3(unit)
	unit.target, unit.pendingTarget = nil
	unit.shotPending, unit._meleeLoop = false, false
	unit._pendingGoblinHit, unit._pendingOrcHit = nil
	unit._pendingHowlHit, unit._pendingJesterPrankHit = nil
end

local function fn4(unit, a1)
	unit.anim = unit.anim or {}
	unit.anim.name = "attack2"
	unit.anim.frame = math.max(1, math.min(s5, a1))
	unit.anim.t = 0
	unit.anim.reverse = nil
	unit.anim._desynced = true
end

function M.matches(unit)
	if not unit or unit.isCrystalGuardWall then
		return false
	end

	local kind = tostring(unit.kind or "")
	local skin = tostring(unit.skin or "")

	return kind == "Crystal Guard" or skin == "Crystal Guard" or kind == "수정 근위병" or skin == "수정 근위병" or kind == "수정 근위병 (Crystal Guard)" or skin == "수정 근위병 (Crystal Guard)"
end

function M.hasCombatOpponentInLane(bf, unit)
	if require("src.game.unit_abilities").dimensional_duel.of(unit) then
		return false
	end

	local v1 = Stage6Rift.entityLane(bf, unit)

	if v1 == nil then
		return false
	end

	for i, unit2 in ipairs(bf and bf.allies or {}) do
		if unit2.side == "ally" and isUnitAlive(unit2) and not unit2.isUndyingSoul and not unit2._venomMawSwallowed and not unit2._wastelandPiperCharm and not unit2._greatswordDismountLocked and Stage6Rift.entityLane(bf, unit2) == v1 then
			return true
		end
	end

	return false
end

function M.hasLivingTeammate(bf, unit)
	for i, unit2 in ipairs(bf.enemies or {}) do
		if unit2 ~= unit and isUnitAlive(unit2) and not unit2.isCrystalGuardWall and not unit2.isHusk and not unit2._tricksterCharm and unit2.side ~= "ally" then
			return true
		end
	end

	return false
end

local function fn5(bf)
	for i, enemy in ipairs(bf and bf.enemies or {}) do
		enemy._crystalGuardBarrierProtectedBy = nil
	end

	for j, unit in ipairs(bf and bf.enemies or {}) do
		if unit.side == "enemy" and not unit.isCrystalGuardWall and isUnitAlive(unit) then
			unit._crystalGuardBarrierProtectedBy = Stage6Rift.findProtectingCrystalWall(bf, unit)
		end
	end
end

local function fn6(bf, unit)
	if not bf or not isUnitAlive(unit) then
		return nil
	end

	local v1 = (tonumber(unit.facing) or -1) >= 0 and 1 or -1
	local crystalGuardWallHp = math.max(1, math.floor(tonumber(unit.crystalGuardWallHp) or s6))
	local v2 = {
		_crystalGuardWallRiseT = 0,
		spawnT = 1,
		_baseDmg = 0,
		atkTicks = 999999,
		atkPeriod = 999999,
		hpbarShowT = 0,
		sym = "C",
		distance = 0,
		spawnRamp = 0.01,
		nameKo = "수정 장벽",
		displayName = "수정 장벽",
		isCrystalGuardWall = true,
		dying = false,
		alive = true,
		speed = 0,
		coolTicks = 999999,
		dmg = 0,
		fixedPower = 0,
		power = 0,
		kind = "Crystal Wall",
		_bossSkillBusy = true,
		side = "enemy",
		_crystalGuardWallT = 0,
		hp = crystalGuardWallHp,
		maxhp = crystalGuardWallHp,
		facing = v1,
		x = (tonumber(unit.x) or 0) + v1 * (tonumber(unit.crystalGuardWallOffset) or s8),
		y = tonumber(unit.y) or 0,
		anim = {
			t = 0,
			frame = 1,
			name = "idle"
		},
		_baseMaxHP = crystalGuardWallHp,
		_crystalGuardOwner = unit,
		_crystalGuardFrontDirection = v1,
		_crystalGuardWallRiseDur = math.max(0.1, tonumber(unit.crystalGuardWallRiseDur) or s9),
		_crystalGuardWallDur = math.max(0.1, tonumber(unit.crystalGuardWallDuration) or s7),
		_crystalGuardShardRange = math.max(1, tonumber(unit.crystalGuardShardRange) or s10)
	}

	Stage6Rift.resolveSpawn(bf, v2)

	v2._crystalGuardWallAnchorX = v2.x
	v2._crystalGuardWallAnchorY = v2.y
	bf.enemies[#bf.enemies + 1] = v2
	unit._crystalGuardWall = v2

	fn5(bf)

	return v2
end

local function fn7(unit, crystalGuardBarrierCd)
	fn3(unit)

	unit._crystalGuardBarrierState = {
		t = 0,
		created = false,
		phase = "startup"
	}
	unit._crystalGuardBarrierNext = unit._crystalGuardBarrierClock + crystalGuardBarrierCd
	unit._bossSkillBusy, unit._bossSkillManualAnim = true, true

	fn4(unit, 1)
end

local function fn8(unit)
	unit._crystalGuardBarrierState = nil
	unit._crystalGuardBarrierHoldX = nil
	unit._crystalGuardBarrierHoldY = nil
	unit._bossSkillBusy, unit._bossSkillManualAnim = nil

	if isUnitAlive(unit) and unit.anim then
		unit.anim.name, unit.anim.frame, unit.anim.t = "idle", 1, 0
		unit.anim.reverse = nil
		unit.anim._desynced = true
	end
end

function M.update(bf, unit, a1, a2, a3, a4)
	if not bf or not M.matches(unit) or not isUnitAlive(unit) then
		return false
	end

	local v1 = math.max(0, tonumber(a1) or 0)
	local crystalGuardBarrierCd = math.max(0.1, tonumber(unit.crystalGuardBarrierCd) or s2)
	local crystalGuardBarrierFrameDur = math.max(0.03, tonumber(unit.crystalGuardBarrierFrameDur) or s3)

	unit._crystalGuardBarrierClock = tonumber(unit._crystalGuardBarrierClock) or 0
	unit._crystalGuardBarrierNext = tonumber(unit._crystalGuardBarrierNext) or math.max(0.1, tonumber(unit.crystalGuardBarrierFirstDelay) or s1)

	if a4 then
		unit._crystalGuardBarrierClock = unit._crystalGuardBarrierClock + v1
	end

	local crystalGuardBarrierState = unit._crystalGuardBarrierState

	if not M.hasLivingTeammate(bf, unit) then
		if crystalGuardBarrierState then
			fn8(unit)
		end

		return false
	end

	if not crystalGuardBarrierState then
		unit._bossSkillBusy, unit._bossSkillManualAnim = nil

		if a4 and unit._crystalGuardBarrierClock >= unit._crystalGuardBarrierNext and not fn1(unit._crystalGuardWall) and M.hasCombatOpponentInLane(bf, unit) then
			fn7(unit, crystalGuardBarrierCd)

			return true
		end

		return false
	end

	unit._bossSkillBusy, unit._bossSkillManualAnim = true, true

	fn3(unit)

	if crystalGuardBarrierState.phase == "hold" then
		unit.x = tonumber(unit._crystalGuardBarrierHoldX) or unit.x
		unit.y = tonumber(unit._crystalGuardBarrierHoldY) or unit.y
		unit._kb = nil

		fn4(unit, s4)

		if fn1(unit._crystalGuardWall) then
			return true
		end

		crystalGuardBarrierState.phase, crystalGuardBarrierState.t = "recovery", 0
	end

	if not a4 then
		return true
	end

	crystalGuardBarrierState.t = (tonumber(crystalGuardBarrierState.t) or 0) + v1

	if crystalGuardBarrierState.phase == "startup" then
		local v2 = math.min(s4, math.floor(crystalGuardBarrierState.t / crystalGuardBarrierFrameDur) + 1)

		fn4(unit, v2)

		if not crystalGuardBarrierState.created and v2 >= s4 then
			crystalGuardBarrierState.created = true

			if fn6(bf, unit) then
				crystalGuardBarrierState.phase, crystalGuardBarrierState.t = "hold", 0
				unit._crystalGuardBarrierHoldX = unit.x
				unit._crystalGuardBarrierHoldY = unit.y

				fn4(unit, s4)

				return true
			end

			crystalGuardBarrierState.phase, crystalGuardBarrierState.t = "recovery", 0
		end
	end

	if crystalGuardBarrierState.phase == "recovery" then
		local v3 = s5 - s4

		if crystalGuardBarrierState.t >= crystalGuardBarrierFrameDur * v3 then
			fn8(unit)

			return false
		end

		fn4(unit, s4 + 1 + math.min(v3 - 1, math.floor(crystalGuardBarrierState.t / crystalGuardBarrierFrameDur)))
	end

	return true
end

local function fn9(bf, a1)
	local v1, v2 = fn2(a1)
	local crystalGuardShardRange = math.max(1, tonumber(a1._crystalGuardShardRange) or s10)
	local list = {}
	local v3 = a1
	local DimensionalDuel = require("src.game.unit_abilities").dimensional_duel

	for i, unit in ipairs(bf and bf.allies or {}) do
		if unit.side == "ally" and isUnitAlive(unit) and not unit._venomMawSwallowed and not DimensionalDuel.separated(bf, v3, unit) then
			local v4, v5 = fn2(unit)
			local v6 = v4 - v1
			local v7 = (v5 - v2) / 0.5
			local distSq = v6 * v6 + v7 * v7

			if distSq <= crystalGuardShardRange * crystalGuardShardRange then
				list[#list + 1] = {
					entity = unit,
					distanceSq = distSq,
					x = v4,
					y = v5
				}
			end
		end
	end

	table.sort(list, function(a, b)
		return a.distanceSq < b.distanceSq
	end)

	while #list > 2 do
		table.remove(list)
	end

	return list, v1, v2
end

local function fn10(bf, a1)
	local v1, v2, v3 = fn9(bf, a1)

	bf._crystalGuardShards = bf._crystalGuardShards or {}

	local crystalGuardOwner = a1._crystalGuardOwner
	local source = crystalGuardOwner

	if not crystalGuardOwner or require("src.game.unit_abilities").dimensional_duel.separated(bf, crystalGuardOwner, a1) then
		source = a1
	end

	local dmg = tonumber(crystalGuardOwner and crystalGuardOwner.dmg) or 0
	local crystalGuardShardDamageFrac = math.max(1, math.floor(dmg * math.max(0, tonumber(crystalGuardOwner and crystalGuardOwner.crystalGuardShardDamageFrac) or s11) + 0.5))

	for i = 1, 2 do
		local v4 = v1[i]
		local v5 = v2 + (tonumber(a1._crystalGuardFrontDirection) or -1) * s10 * (0.65 + i * 0.12)
		local v6 = v3 + (i == 1 and -12 or 12)

		bf._crystalGuardShards[#bf._crystalGuardShards + 1] = {
			t = 0,
			dur = s12 + (i - 1) * 0.04,
			startX = v2 + (i == 1 and -3 or 3),
			startY = v3 - 8,
			x = v2,
			y = v3 - 8,
			endX = v4 and v4.x or v5,
			endY = v4 and v4.y or v6,
			target = v4 and v4.entity or nil,
			source = source,
			damage = crystalGuardShardDamageFrac,
			spin = i == 1 and -1 or 1
		}
	end
end

function M.onEnemyDeath(bf, a1)
	if not bf or not a1 or not a1.isCrystalGuardWall or a1._crystalGuardShattered then
		return false
	end

	a1._crystalGuardShattered = true

	local crystalGuardOwner = a1._crystalGuardOwner

	if crystalGuardOwner and crystalGuardOwner._crystalGuardWall == a1 then
		crystalGuardOwner._crystalGuardWall = nil

		local crystalGuardBarrierState = crystalGuardOwner._crystalGuardBarrierState

		if crystalGuardBarrierState and crystalGuardBarrierState.phase == "hold" then
			crystalGuardBarrierState.phase, crystalGuardBarrierState.t = "recovery", 0
		end
	end

	fn10(bf, a1)
	fn5(bf)

	return true
end

function M.blocksDamageToEnemyGlobal(a1, a2, target)
	if not target or target.side ~= "ally" then
		return false
	end

	local protectingCrystalWall = Stage6Rift.findProtectingCrystalWall(a1, a2)

	if not protectingCrystalWall then
		return false
	end

	protectingCrystalWall._crystalGuardBlockPulseT = 0.18
	protectingCrystalWall.hitFlash = {
		t = 0,
		dur = 0.14,
		color = {
			0.42,
			0.94,
			1
		}
	}
	protectingCrystalWall.hpbarShowT = math.max(tonumber(protectingCrystalWall.hpbarShowT) or 0, 0.55)

	return true
end

function M.modifyDamageToEnemyGlobal(self, a1, target)
	local unit = self and self._crystalGuardBarrierProtectedBy

	if target and target.side == "ally" and fn1(unit) then
		return 0
	end

	return tonumber(a1) or 0
end

function M.updateWorld(bf, a1, fn, a2, fn11)
	if not bf then
		return
	end

	local v1 = math.max(0, tonumber(a1) or 0)
	local v2 = (tonumber(bf.timeStopT) or 0) > 0 and 0 or v1

	for i, unit in ipairs(bf.enemies or {}) do
		if unit.isCrystalGuardWall then
			unit._bossSkillBusy = true
			unit.x = tonumber(unit._crystalGuardWallAnchorX) or unit.x
			unit.y = tonumber(unit._crystalGuardWallAnchorY) or unit.y
			unit._kb = nil
			unit._crystalGuardWallT = (tonumber(unit._crystalGuardWallT) or 0) + v2

			if unit._crystalGuardWallT >= (tonumber(unit._crystalGuardWallDur) or s7) then
				unit.hp = 0

				if not unit.dying and type(fn11) == "function" then
					fn11(unit)
				end
			end

			unit._crystalGuardWallRiseT = math.min(tonumber(unit._crystalGuardWallRiseDur) or s9, (tonumber(unit._crystalGuardWallRiseT) or 0) + v2)

			if (tonumber(unit._crystalGuardBlockPulseT) or 0) > 0 then
				unit._crystalGuardBlockPulseT = math.max(0, unit._crystalGuardBlockPulseT - v2)
			end

			require("src.game.combat").crystal_barrier.updateCollider(bf, unit)
		elseif M.matches(unit) then
			local crystalGuardBarrierState = unit._crystalGuardBarrierState

			if crystalGuardBarrierState and crystalGuardBarrierState.phase == "hold" and fn1(unit._crystalGuardWall) then
				unit.x = tonumber(unit._crystalGuardBarrierHoldX) or unit.x
				unit.y = tonumber(unit._crystalGuardBarrierHoldY) or unit.y
				unit._kb = nil
				unit._bossSkillBusy, unit._bossSkillManualAnim = true, true

				fn4(unit, s4)
			end
		end
	end

	fn5(bf)

	local list = {}

	for j, crystalGuardShard in ipairs(bf._crystalGuardShards or {}) do
		crystalGuardShard.t = (tonumber(crystalGuardShard.t) or 0) + v2

		local dur = math.max(0.05, tonumber(crystalGuardShard.dur) or s12)
		local v3 = math.max(0, math.min(1, crystalGuardShard.t / dur))
		local target = crystalGuardShard.target

		if isUnitAlive(target) then
			crystalGuardShard.endX, crystalGuardShard.endY = fn2(target)
		end

		local v4 = v3 * v3 * (3 - 2 * v3)

		crystalGuardShard.x = crystalGuardShard.startX + (crystalGuardShard.endX - crystalGuardShard.startX) * v4
		crystalGuardShard.y = crystalGuardShard.startY + (crystalGuardShard.endY - crystalGuardShard.startY) * v4 - math.sin(v3 * math.pi) * 7
		crystalGuardShard.angle = math.atan2 and math.atan2(crystalGuardShard.endY - crystalGuardShard.startY, crystalGuardShard.endX - crystalGuardShard.startX) or 0

		if not (v3 >= 1) then
			list[#list + 1] = crystalGuardShard
		elseif isUnitAlive(target) and type(fn) == "function" then
			fn(target, crystalGuardShard.damage, crystalGuardShard.source, {
				skillBig = true,
				skillDamage = true
			})
		end
	end

	bf._crystalGuardShards = list
end

function M.releaseOnDeath(self)
	if not self then
		return
	end

	self._crystalGuardBarrierState = nil
	self._crystalGuardBarrierHoldX = nil
	self._crystalGuardBarrierHoldY = nil
	self._bossSkillBusy, self._bossSkillManualAnim = nil
end

M.constants = {
	FIRST_DELAY = s1,
	COOLDOWN = s2,
	FRAME_DURATION = s3,
	CREATE_FRAME = s4,
	WALL_HP = s6,
	WALL_DURATION = s7,
	SHARD_RANGE = s10,
	SHARD_DAMAGE_FRAC = s11
}

return M
