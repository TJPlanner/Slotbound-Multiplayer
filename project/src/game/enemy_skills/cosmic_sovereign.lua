-- Submodule: src.game.enemy_skills.cosmic_sovereign

local M = {
	matches = function(a1)
		return a1 and a1.cosmicSovereignProjectile == true or false
	end,
	releaseOnDeath = function(a1)
		a1._cosmicPressureState = nil
	end,
	pressureImpact = function(a1)
		a1.hitStopT = math.max(tonumber(a1.hitStopT) or 0, 0.04)

		local cameraShake = a1.cameraShake
		local dur = cameraShake and math.max(0, 1 - (cameraShake.t or 0) / math.max(0.001, cameraShake.dur or 0.2)) or 0

		if (cameraShake and cameraShake.ampY or 0) * dur < 1.8 then
			a1.cameraShake = {
				t = 0,
				dur = 0.2,
				ampY = 1.8
			}
		end

		local cosmicPressure = a1.assets and a1.assets.audio and a1.assets.audio.cosmicPressure
		local battleVolume = require("src.audio.procedural_audio").battleVolume(a1.ui)

		if cosmicPressure and battleVolume > 0 then
			cosmicPressure:stop()
			require("src.audio.procedural_audio").setBattleGain(cosmicPressure, a1.ui, 0.55)
			cosmicPressure:play()
		end
	end
}

local function fn1(bf, a1, ally)
	local DimensionalDuel = require("src.game.unit_abilities").dimensional_duel

	for i, item in ipairs(a1) do
		if not DimensionalDuel.separated(bf, item, ally) then
			return true
		end
	end

	return false
end

function M.updatePressure(bf, a1)
	local v1 = math.max(0, tonumber(a1) or 0)

	if (bf.timeStopT or 0) > 0 or bf._judgementIntroLockActive then
		v1 = 0
	end

	local v2 = false
	local list = {}

	for i, enemy in ipairs(bf.enemies or {}) do
		if M.matches(enemy) then
			if enemy.alive and not enemy.dying and not ((enemy.hp or 0) <= 0) and not enemy._tricksterCharm then
				local cosmicPressureState = enemy._cosmicPressureState

				if cosmicPressureState then
					cosmicPressureState.t = cosmicPressureState.t + v1

					if v1 > 0 and cosmicPressureState.t >= 1.2857142857142858 and cosmicPressureState.t < 3 and not cosmicPressureState.impact then
						cosmicPressureState.impact = true

						M.pressureImpact(bf)
					end

					if cosmicPressureState.t + 1e-06 >= 3 then
						enemy._cosmicPressureState = nil
					end
				end

				enemy._cosmicPressureClock = (enemy._cosmicPressureClock or 0) + v1

				local cosmicPressureNext = enemy._cosmicPressureNext or 6

				if v1 > 0 and cosmicPressureNext <= enemy._cosmicPressureClock + 1e-06 and (enemy.stunT or 0) <= 0 and (enemy.bindingT or 0) <= 0 and (enemy.fearT or 0) <= 0 then
					enemy._cosmicPressureState = {
						t = 0
					}
					enemy._cosmicPressureNext = enemy._cosmicPressureClock + 10
				end

				if enemy._cosmicPressureState then
					v2 = true
					list[#list + 1] = enemy
				end
			else
				M.releaseOnDeath(enemy)
			end
		end
	end

	local v3
	local seen = {}

	for j, ally in ipairs(bf.allies or {}) do
		if v2 and ally.alive and not ally.dying and (ally.hp or 0) > 0 and not ally._venomMawSwallowed and not ally.isUndyingSoul and fn1(bf, list, ally) then
			seen[ally] = true

			if not v3 or (ally.x or 0) > (v3.x or 0) then
				v3 = ally
			end
		end
	end

	for k, ally2 in ipairs(bf.allies or {}) do
		if seen[ally2] and ally2 ~= v3 and not ally2._cosmicPressure then
			require("src.game.combat").spitecap.onDebuff(ally2, bf, "_cosmicPressure")
		end

		ally2._cosmicPressure = seen[ally2] and ally2 ~= v3 or nil
	end

	require("src.ui.effects").cosmic_pressure.update(bf, v1)
end

function M.beginBasicAttack(unit, a1)
	local v1 = unit._cosmicLastBasicAnim == "attack" and "attack2" or "attack"

	unit._cosmicLastBasicAnim, unit._cosmicBasicAnim = v1, v1
	unit.shotPending, unit.pendingTarget = true, a1
	unit.anim = unit.anim or {}
	unit.anim.name, unit.anim.frame, unit.anim.t = v1, 1, 0
	unit.anim.reverse, unit.anim._desynced = nil, true

	if a1 then
		unit.facing = a1.x >= unit.x and 1 or -1
	end
end

function M.releaseBasicShot(bf, unit, a1, fn, distFn)
	if not unit.cosmicSovereignProjectile or not unit.shotPending then
		return false
	end

	local cosmicBasicAnim = unit._cosmicBasicAnim

	if not unit.anim or unit.anim.name ~= cosmicBasicAnim then
		unit.shotPending, unit.pendingTarget, unit._cosmicBasicAnim = false

		return false
	end

	if (unit.anim.frame or 1) < 4 then
		return false
	end

	local pendingTarget = unit.pendingTarget
	local DimensionalDuel = require("src.game.unit_abilities").dimensional_duel

	if not pendingTarget or not pendingTarget.alive or not not pendingTarget.dying or DimensionalDuel.separated(bf, unit, pendingTarget) then
		pendingTarget = distFn and distFn(unit, bf.allies)
	end

	unit.shotPending, unit.pendingTarget, unit._cosmicBasicAnim = false

	local CosmicSovereignProjectile = bf.assets and bf.assets.projectiles and bf.assets.projectiles.CosmicSovereignProjectile

	if not CosmicSovereignProjectile or not pendingTarget or not pendingTarget.alive or not not pendingTarget.dying or DimensionalDuel.separated(bf, unit, pendingTarget) then
		return false
	end

	local v1, v2 = bf:computePreciseMarkAnchor(pendingTarget)
	local v3, v4, v5, v6, v7 = require("src.game.projectiles").cosmic_sovereign_projectile.getProjectileLaunch(unit, bf:getUnitAssetForEnemy(unit), a1, {
		x = v1,
		y = v2
	}, CosmicSovereignProjectile, cosmicBasicAnim)

	if not v3 then
		return false
	end

	fn(v3, v4, v1, v2, unit.dmg or 60, v7, "CosmicSovereignProjectile", {
		state = "flight",
		basicAttack = true,
		side = "enemy",
		owner = unit,
		flipX = cosmicBasicAnim == "attack"
	})

	return true
end

return M
