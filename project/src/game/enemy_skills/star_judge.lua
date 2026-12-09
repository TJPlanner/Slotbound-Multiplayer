-- Submodule: src.game.enemy_skills.star_judge

local M = {}
local s1 = 0.6
local s2 = 0.22
local s3 = 0.5
local s4 = 14
local s5 = 44

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and (tonumber(unit.hp) or 0) > 0 and not unit.isUndyingSoul and not unit._venomMawSwallowed
end

local function fn1(unit, a1, a2)
	unit.anim = unit.anim or {}
	unit.anim.name, unit.anim.frame, unit.anim.t = a1, a2, 0
	unit.anim.reverse, unit.anim._desynced = nil, true
	unit.facing = unit._starJudgeScaleFacing or unit.facing or -1
end

local function fn2(unit)
	unit.shotPending, unit.pendingTarget = false
	unit._meleeLoop, unit._pendingEnemyBasicHit = false
	unit._pendingGoblinHit = nil
end

local function fn3(unit)
	unit._starJudgeScaleState, unit._starJudgeScaleLift = nil
	unit._starJudgeScaleAirborne, unit._starJudgeScaleFacing = nil
	unit._bossSkillBusy, unit._bossSkillManualAnim = nil

	fn2(unit)

	if isUnitAlive(unit) then
		fn1(unit, "idle", 1)
	end
end

function M.weighLanes(bf, unit)
	local Stage6Rift = require("src.game.combat").stage6_rift
	local v1 = {
		[-1] = {},
		{}
	}
	local DimensionalDuel = require("src.game.unit_abilities").dimensional_duel

	for i, unit2 in ipairs(bf.allies or {}) do
		if isUnitAlive(unit2) and not DimensionalDuel.separated(bf, unit, unit2) then
			local v2 = Stage6Rift.entityLane(bf, unit2)

			if v1[v2] then
				v1[v2][#v1[v2] + 1] = {
					unit = unit2,
					order = i
				}
			end
		end
	end

	local v3 = #v1[-1]
	local v4 = #v1[1]
	local v5 = v4 < v3 and -1 or v3 < v4 and 1 or nil
	local v6 = {}

	if v5 then
		table.sort(v1[v5], function(a, b)
			local v8 = ((a.unit.x or 0) - (unit.x or 0))^2 + ((a.unit.y or 0) - (unit.y or 0))^2
			local v9 = ((b.unit.x or 0) - (unit.x or 0))^2 + ((b.unit.y or 0) - (unit.y or 0))^2

			return v8 == v9 and a.order < b.order or v8 < v9
		end)

		for j = 1, math.min(3, #v1[v5]) do
			v6[j] = v1[v5][j].unit
		end
	end

	local v7 = {
		[-1] = {},
		{}
	}

	for k, v in pairs(v1) do
		for i2, item in ipairs(v) do
			v7[k][i2] = item.unit
		end
	end

	return v5, v6, v3, v4, v7
end

function M.canBeTargeted(self, unit)
	if not self or not self._starJudgeScaleAirborne or not unit or unit.side ~= "ally" and not unit._tricksterCharm then
		return true
	end

	return require("src.game.combat").stage6_rift.isRangedCombatant(unit)
end

function M.blocksDamageToEnemy(a1, a2, damage, opts)
	if opts and opts.dot then
		return false
	end

	return not M.canBeTargeted(a2, damage)
end

function M.modifyDamageToEnemy(self, a1)
	local starJudgeVulnerable = self and self._starJudgeVulnerable

	return (tonumber(a1) or 0) * (starJudgeVulnerable and starJudgeVulnerable.t < starJudgeVulnerable.dur and 1.2 or 1)
end

local function fn4(bf, unit, starJudgeScaleState, fn)
	starJudgeScaleState.released = true

	local StarJudgeScales = require("src.ui.effects").star_judge_scales
	local count = 0

	if not starJudgeScaleState.lane then
		unit._starJudgeVulnerable = {
			t = 0,
			dur = 3,
			fresh = true
		}

		StarJudgeScales.emitVerdict(bf, unit, true, unit)
	else
		local Stage6Rift = require("src.game.combat").stage6_rift
		local dmg = math.max(0, math.floor((tonumber(unit.dmg) or 48) * 1.2 + 0.5))

		for i, unit2 in ipairs(starJudgeScaleState.targets) do
			if isUnitAlive(unit2) and Stage6Rift.entityLane(bf, unit2) == starJudgeScaleState.lane and not require("src.game.unit_abilities").dimensional_duel.separated(bf, unit, unit2) then
				StarJudgeScales.emitVerdict(bf, unit2, false, unit)
				fn(unit2, dmg, unit, {
					skillBig = true,
					skillDamage = true,
					hitFlashColor = {
						1,
						0.96,
						0.72
					}
				})

				count = count + 1
			end
		end
	end

	if starJudgeScaleState.lane and count == 0 then
		return
	end

	local v1 = 0.055
	local v2 = 2
	local v3 = 0.16

	if count > 0 then
		v1, v2, v3 = 0.09, 3.5, 0.2
	end

	bf.hitStopT = math.max(tonumber(bf.hitStopT) or 0, v1)

	local cameraShake = bf.cameraShake
	local dur = cameraShake and math.max(0, 1 - (cameraShake.t or 0) / math.max(0.001, cameraShake.dur or 0.16)) or 0

	if v2 > (cameraShake and cameraShake.ampY or 0) * dur then
		bf.cameraShake = {
			t = 0,
			dur = v3,
			ampY = v2
		}
	end
end

function M.update(bf, unit, a1, fn, a2, a3)
	if not bf or not M.matches(unit) or not isUnitAlive(unit) then
		return false
	end

	local v1 = math.max(0, math.min(0.2, tonumber(a1) or 0))

	unit._starJudgeScaleClock = tonumber(unit._starJudgeScaleClock) or 0
	unit._starJudgeScaleNext = tonumber(unit._starJudgeScaleNext) or 7

	if a3 then
		unit._starJudgeScaleClock = unit._starJudgeScaleClock + v1
	end

	local starJudgeScaleState = unit._starJudgeScaleState

	if not starJudgeScaleState then
		if not a3 or unit._starJudgeScaleClock + 1e-06 < unit._starJudgeScaleNext then
			return false
		end

		local v2, v3, v4, v5, v6 = M.weighLanes(bf, unit)

		starJudgeScaleState = {
			t = 0,
			lane = v2,
			targets = v3,
			upper = v4,
			lower = v5,
			weighed = v6
		}
		unit._starJudgeScaleState = starJudgeScaleState
		unit._starJudgeScaleNext = unit._starJudgeScaleClock + 7
		unit._starJudgeScaleFacing = unit.facing or -1
		unit._bossSkillBusy, unit._bossSkillManualAnim = true, true
		unit._starJudgeScaleLift = 0

		fn2(unit)
		fn1(unit, "idle", 1)

		return true
	end

	unit._bossSkillBusy, unit._bossSkillManualAnim = true, true

	fn2(unit)

	if not a3 then
		return true
	end

	starJudgeScaleState.t = starJudgeScaleState.t + v1

	if starJudgeScaleState.t < s1 then
		local v7 = starJudgeScaleState.t / s1

		unit._starJudgeScaleLift = s4 * v7 * v7 * (3 - 2 * v7)

		fn1(unit, "idle", 1 + math.floor(starJudgeScaleState.t / 0.18) % 4)
	elseif starJudgeScaleState.t < s1 + 7 * s2 then
		unit._starJudgeScaleLift = s4

		local v8 = math.min(7, 1 + math.floor((starJudgeScaleState.t - s1) / s2 + 1e-06))

		fn1(unit, "attack2", v8)

		if v8 >= 6 and not starJudgeScaleState.released then
			fn4(bf, unit, starJudgeScaleState, fn)
		end
	else
		local v9 = math.min(1, (starJudgeScaleState.t - s1 - 7 * s2) / s3)

		unit._starJudgeScaleLift = s4 * (1 - v9 * v9 * (3 - 2 * v9))

		fn1(unit, "idle", 1 + math.floor((starJudgeScaleState.t - s1 - 7 * s2) / 0.18) % 4)

		if v9 >= 1 then
			fn3(unit)

			return false
		end
	end

	unit._starJudgeScaleAirborne = unit._starJudgeScaleLift > 0.001 or nil

	return true
end

function M.releaseOnDeath(unit)
	if not unit then
		return
	end

	fn3(unit)

	unit._starJudgeVulnerable = nil
end

function M.matches(unit)
	return unit and unit.starJudgeProjectile == true or false
end

function M.updateWorld(bf, a1)
	local v1 = math.max(0, tonumber(a1) or 0)

	if (tonumber(bf and bf.timeStopT) or 0) > 0 or bf and bf._judgementIntroLockActive then
		v1 = 0
	end

	require("src.ui.effects").star_judge_impact.update(bf, v1)
	require("src.ui.effects").star_judge_scales.update(bf, v1)

	for i, unit in ipairs(bf and bf.enemies or {}) do
		if M.matches(unit) and unit.alive and not unit.dying then
			if unit._tricksterCharm and unit._starJudgeScaleState then
				fn3(unit)
			end

			local starJudgeVulnerable = unit._starJudgeVulnerable

			if starJudgeVulnerable then
				if not starJudgeVulnerable.fresh then
					starJudgeVulnerable.t = starJudgeVulnerable.t + v1
				else
					starJudgeVulnerable.fresh = nil
				end

				if starJudgeVulnerable.t >= starJudgeVulnerable.dur then
					unit._starJudgeVulnerable = nil
				end
			end

			require("src.game.combat").stage6_rift.enforceCenterLane(bf, unit)
		end
	end
end

function M.drawAbove(a1)
	require("src.ui.effects").star_judge_impact.draw(a1)
	require("src.ui.effects").star_judge_scales.draw(a1)
	require("src.ui.effects").star_judge.drawAbove(a1)
end

function M.finishVisualImpact(a1, a2)
	if not a2 or not a2._starJudgePendingBurst then
		return false
	end

	a2._starJudgePendingBurst = nil

	require("src.ui.effects").star_judge_impact.emit(a1, a2.x or 0, a2.y or 0, s5, a2._starJudgeKnockbackProc)

	return true
end

function M.impact(bf, fx, a1, fn)
	if not bf or not fx or not a1 or not fn or fx._starJudgeImpactDone then
		return 0
	end

	fx._starJudgeImpactDone = true

	local starJudgeImpactX = tonumber(fx._starJudgeImpactX) or tonumber(fx.x) or a1.x or 0
	local starJudgeImpactY = tonumber(fx._starJudgeImpactY) or tonumber(fx.y) or a1.y or 0
	local v1 = s5
	local roll = (love and love.math and love.math.random or math.random)() < 0.3

	fx._starJudgeKnockbackProc = roll
	fx._starJudgePendingBurst = true

	require("src.ui.effects").star_judge_impact.emitHit(bf, a1, starJudgeImpactX, starJudgeImpactY, fx.vx, fx.vy, roll)

	bf.hitStopT = math.max(tonumber(bf.hitStopT) or 0, roll and 0.04 or 0.028)

	local cameraShake = bf.cameraShake
	local dur = cameraShake and math.max(0, 1 - (tonumber(cameraShake.t) or 0) / math.max(0.001, tonumber(cameraShake.dur) or 0.1)) or 0
	local v2 = roll and 1.8 or 1.2

	if v2 > (tonumber(cameraShake and cameraShake.ampY) or 0) * dur then
		bf.cameraShake = {
			t = 0,
			dur = 0.1,
			ampY = v2
		}
	end

	if a1.hitFlash then
		a1.hitFlash.color = {
			1,
			0.94,
			0.72
		}
		a1.hitFlash.dur = math.max(tonumber(a1.hitFlash.dur) or 0, 0.18)
	end

	if a1.hitShake then
		a1.hitShake.amp = math.max(tonumber(a1.hitShake.amp) or 0, 5)
		a1.hitShake.dur = math.max(tonumber(a1.hitShake.dur) or 0, 0.2)
	end

	if not roll then
		return 0
	end

	local count = 0
	local owner = fx.owner
	local DimensionalDuel = require("src.game.unit_abilities").dimensional_duel

	for i, ally in ipairs(bf.allies or {}) do
		if ally.alive and not ally.dying and (tonumber(ally.hp) or 0) > 0 and not ally._venomMawSwallowed and not ally._caveBasiliskPetrified and not ally._oathHelmStone and (not owner or not DimensionalDuel.separated(bf, owner, ally)) then
			local v3 = ally.colX and ally.colX + (ally.colW or 0) * 0.5 or ally.x or 0
			local v4 = ally.colY and ally.colY + (ally.colH or 0) * 0.5 or ally.y or 0
			local v5 = v3 - starJudgeImpactX
			local v6 = v4 - starJudgeImpactY
			local dist = math.sqrt(v5 * v5 + v6 * v6)
			local colX = ally.colX and math.max(ally.colX, math.min(starJudgeImpactX, ally.colX + (ally.colW or 0))) or v3
			local colY = ally.colY and math.max(ally.colY, math.min(starJudgeImpactY, ally.colY + (ally.colH or 0))) or v4

			if ally == a1 or (colX - starJudgeImpactX)^2 + (colY - starJudgeImpactY)^2 <= v1^2 then
				local v7 = 18 - 4 * math.min(1, dist / v1)

				if dist < 0.001 then
					v5, v6 = tonumber(fx.vx) or -1, tonumber(fx.vy) or 0
					dist = math.sqrt(v5 * v5 + v6 * v6)

					if dist < 0.001 then
						v5, v6, dist = -1, 0, 1
					end
				end

				if not ally._marshDriveAir then
					local v8, v9 = require("src.game.combat").stage6_rift.clampDestinationToLane(bf, ally, (ally.x or 0) + v5 / dist * v7, (ally.y or 0) + v6 / dist * v7)

					fn(ally, 0.46, 12, v8, v9)

					count = count + 1
				end
			end
		end
	end

	return count
end

return M
