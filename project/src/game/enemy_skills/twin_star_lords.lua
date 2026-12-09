-- Submodule: src.game.enemy_skills.twin_star_lords

local M = {}
local s1 = 6
local s2 = 3
local s3 = 0.35
local s4 = 0.18
local s5 = s4 * 2

function M.matches(unit)
	if not unit then
		return false
	end

	local kind = unit.kind
	local skin = unit.skin

	return unit._twinStarHealth ~= nil or kind == "Twin Star Lords" or kind == "쌍성 군주" or kind == "쌍성 군주 (Twin Star Lords)" or skin == "Twin Star Lords 2" or skin == "쌍성 군주 (Twin Star Lords)"
end

local function fn1(unit)
	unit._twinStarBarrierActive = nil
	unit._twinStarBarrierPosing = nil
	unit._twinStarBarrierFacing = nil
	unit._twinStarBarrierHitT = nil
	unit._twinStarBarrierHitFresh = nil
	unit._bossSkillBusy = nil
	unit._bossSkillManualAnim = nil

	if unit.anim and unit.anim.name == "shield" and not unit.dying then
		unit.anim.name, unit.anim.frame, unit.anim.t = "idle", 1, 0
	end
end

local function fn2(bf, unit)
	local Stage6Rift = require("src.game.combat").stage6_rift

	local function isUnitAlive(unit3)
		return unit3 and unit3.alive and not unit3.dying and (tonumber(unit3.hp) or 0) > 0 and not unit3._venomMawSwallowed and unit3.side ~= "enemy" and Stage6Rift.targetAllowed(bf, unit, unit3)
	end

	local target = isUnitAlive(unit.target) and unit.target or nil

	if not target then
		local huge = math.huge

		for i, unit2 in ipairs(bf.allies or {}) do
			if isUnitAlive(unit2) then
				local v1 = (unit2.x or 0) - (unit.x or 0)
				local v2 = (unit2.y or 0) - (unit.y or 0)
				local distSq = v1 * v1 + v2 * v2

				if distSq < huge then
					target, huge = unit2, distSq
				end
			end
		end
	end

	local v3 = (tonumber(unit.facing) or -1) < 0 and -1 or 1

	if target then
		local v4 = (target.x or 0) - (unit.x or 0)

		if math.abs(v4) > 0.05 then
			v3 = v4 < 0 and -1 or 1
		end
	end

	unit._twinStarBarrierFacing = v3
	unit.facing = v3
end

local function fn3(unit, a1, a2)
	unit.facing = unit._twinStarBarrierFacing or unit.facing or -1
	unit._twinStarBarrierActive = a2 or nil
	unit._twinStarBarrierPosing = true
	unit._bossSkillBusy = true
	unit._bossSkillManualAnim = true
	unit._pendingGoblinHit = nil
	unit._pendingOrcHit = nil
	unit._pendingHowlHit = nil
	unit._meleeLoop = false
	unit.shotPending = false
	unit.pendingTarget = nil

	if unit.anim then
		unit.anim.name = "shield"
		unit.anim.frame = a1
		unit.anim.t = 0
		unit.anim.reverse = nil
	end
end

function M.notifyEnemyDamaged(unit, a1, damage)
	if not unit or not unit._twinStarBarrierActive or (tonumber(damage) or 0) <= 0 then
		return false
	end

	unit._twinStarBarrierHitT = s4
	unit._twinStarBarrierHitFresh = true
	unit.hitFlash = nil
	unit.poisonHitFlash = nil
	unit.bleedHitFlash = nil

	fn3(unit, 6, true)
	require("src.ui.effects").twin_star_barrier.emit(unit)

	return true
end

function M.modifyDamageToEnemy(self, a1, damage, a2)
	if a2 and a2.twinStarDamageAlreadyReduced then
		return a1
	end

	if self and self._twinStarBarrierActive then
		return (tonumber(a1) or 0) * s3
	end

	return tonumber(a1) or 0
end

function M.updateWorld(bf, a1)
	if not bf then
		return
	end

	local v1 = math.max(0, tonumber(a1) or 0)

	if (tonumber(bf.timeStopT) or 0) > 0 or bf._judgementIntroLockActive then
		v1 = 0
	end

	local seen = {}

	for i, enemy in ipairs(bf.enemies or {}) do
		require("src.ui.effects").twin_star_barrier.update(enemy, v1)

		local twinStarHealth = enemy._twinStarHealth

		if twinStarHealth and not seen[twinStarHealth] and not twinStarHealth.dead then
			seen[twinStarHealth] = true
			twinStarHealth.barrierClock = (twinStarHealth.barrierClock or 0) + v1

			local barrierClock = math.floor((twinStarHealth.barrierClock + 1e-06) / s1)
			local v2 = twinStarHealth.barrierClock - barrierClock * s1
			local v3 = barrierClock > 0 and v2 < s5 + s2 + s4 - 1e-06 and (barrierClock - 1) % #twinStarHealth.members + 1 or nil

			for j, unit in ipairs(twinStarHealth.members) do
				if j == v3 and unit.alive and not unit.dying and (tonumber(unit.hp) or 0) > 0 then
					if not unit._twinStarBarrierPosing then
						fn2(bf, unit)
					end

					if v2 < s5 - 1e-06 then
						fn3(unit, math.min(2, 1 + math.floor(math.max(0, v2) / s4 + 1e-06)), false)
					elseif v2 < s5 + s2 - 1e-06 then
						if not unit._twinStarBarrierHitFresh then
							unit._twinStarBarrierHitT = math.max(0, (unit._twinStarBarrierHitT or 0) - v1)
						else
							unit._twinStarBarrierHitFresh = nil
						end

						unit.hitFlash = nil
						unit.poisonHitFlash = nil
						unit.bleedHitFlash = nil

						fn3(unit, (unit._twinStarBarrierHitT or 0) > 0 and 6 or 3, true)
					else
						unit._twinStarBarrierHitT = nil
						unit._twinStarBarrierHitFresh = nil
						unit.hitFlash = nil
						unit.poisonHitFlash = nil
						unit.bleedHitFlash = nil

						fn3(unit, 7, false)
					end
				elseif unit._twinStarBarrierPosing then
					fn1(unit)
				end
			end
		end
	end
end

function M.releaseOnDeath(unit)
	fn1(unit)

	unit._twinStarBarrierSparks = nil
end

function M.drawAbove(a1)
	require("src.ui.effects").twin_star_barrier.drawAbove(a1)
	require("src.ui.effects").twin_star_lords.drawAbove(a1)
end

local s6 = {
	__index = function(a1, a2)
		if a2 == "hp" or a2 == "maxhp" then
			return a1._twinStarHealth[a2]
		end
	end,
	__newindex = function(a1, a2, a3)
		if a2 ~= "hp" and a2 ~= "maxhp" then
			rawset(a1, a2, a3)
		else
			local twinStarHealth = a1._twinStarHealth

			if a2 == "hp" and twinStarHealth.dead then
				a3 = 0
			end

			twinStarHealth[a2] = a3
		end
	end
}

function M.linkPair(unit, enemy)
	if not unit or not enemy or unit == enemy then
		return nil
	end

	if unit._twinStarHealth or enemy._twinStarHealth then
		return nil
	end

	assert(getmetatable(unit) == nil and getmetatable(enemy) == nil, "Twin Star Lords must be plain runtime entities before linking")

	local v1 = {
		barrierClock = 0,
		hp = unit.hp,
		maxhp = unit.maxhp,
		members = {
			unit,
			enemy
		}
	}

	for i, member in ipairs(v1.members) do
		member._twinStarHealth = v1

		rawset(member, "hp", nil)
		rawset(member, "maxhp", nil)
		setmetatable(member, s6)
	end

	return v1
end

function M.linkWave(bf)
	local unit

	for i, enemy in ipairs(bf.enemies or {}) do
		if enemy.kind == "Twin Star Lords" and enemy._waveSpawnEnemy and enemy.alive and not enemy.dying and not enemy._twinStarHealth then
			if unit then
				return M.linkPair(unit, enemy)
			end

			unit = enemy
		end
	end
end

function M.finishDeath(self, fn)
	local twinStarHealth = self and self._twinStarHealth

	if not twinStarHealth or twinStarHealth.dead then
		return
	end

	twinStarHealth.dead = true
	twinStarHealth.hp = 0

	for i, member in ipairs(twinStarHealth.members) do
		if member ~= self and member.alive and not member.dying then
			fn(member)
		end
	end
end

return M
