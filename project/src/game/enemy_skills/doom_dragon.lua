-- Submodule: src.game.enemy_skills.doom_dragon

local M = {}
local s1 = {
	["Doom Dragon"] = true,
	["파멸 드래곤 (Doom Dragon)"] = true,
	["파멸 드래곤"] = true
}
local s2 = 4
local s3 = 16
local s4 = 0.08
local s5 = 9
local s6 = 0.12
local s7 = 3
local s8 = {
	"_pendingTwinBolt",
	"_pendingTripleShot",
	"_pendingPrecisionShot",
	"_pendingHeadshot"
}
local s9 = {
	TwinBolt = true,
	Headshot = true,
	PrecisionShot = true,
	TripleShot = true
}

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and not unit._venomMawSwallowed and not unit.isUndyingSoul and (tonumber(unit.hp) or 0) > 0
end

function M.matches(unit)
	return unit ~= nil and (s1[unit.kind] == true or s1[unit.skin] == true)
end

local function fn1(skill)
	return skill and (skill.state == "casting" or skill.state == "precast" or skill.state == "active" or skill.active == true) or false
end

local function fn2(unit, target)
	local skill = unit.skill or {}

	target.skill = unit.skill
	target.inProgress = fn1(skill)
	target.ready = skill.ready == true
	target.cdT = tonumber(skill.cdT) or 0
	target.initialized = skill._initDelayApplied == true
	target.pending = target.pending or {}

	for i, item in ipairs(s8) do
		target.pending[item] = unit[item]
	end
end

function M.observeSkillUse(unit)
	local doomDragonBurn = unit and unit.doomDragonBurn

	if not doomDragonBurn then
		return false
	end

	local skill = unit.skill or {}
	local v1 = false

	if doomDragonBurn.skill == unit.skill then
		v1 = not doomDragonBurn.inProgress and fn1(skill) or not doomDragonBurn.inProgress and doomDragonBurn.ready and skill.ready == false

		if not doomDragonBurn.inProgress and doomDragonBurn.initialized and not s9[skill.kind] and (tonumber(skill.cdT) or 0) >= 0 and (tonumber(skill.cdT) or 0) < doomDragonBurn.cdT - 1e-06 then
			v1 = true
		end

		for i, item in ipairs(s8) do
			if unit[item] and unit[item] ~= doomDragonBurn.pending[item] then
				v1 = true
			end
		end
	end

	if v1 then
		unit.doomDragonBurn = nil

		return true
	end

	fn2(unit, doomDragonBurn)

	return false
end

function M.applyBurn(unit, source)
	if require("src.game.combat").status_effects.blindMiss(source) then
		return
	end

	if not isUnitAlive(unit) then
		return
	end

	local target = {
		visualT = 0,
		t = 4,
		tickT = 0,
		source = source,
		tickDamage = math.max(0, math.floor((tonumber(source.dmg) or 0) * 0.25 + 0.5))
	}

	fn2(unit, target)

	unit.doomDragonBurn = target

	require("src.game.combat").spitecap.onDebuff(unit, nil, "doomDragonBurn")
end

function M.findTarget(bf, unit)
	local target = unit and unit.target

	if not isUnitAlive(unit) or not isUnitAlive(target) or target.side ~= "ally" then
		return
	end

	if require("src.game.unit_abilities").dimensional_duel.separated(bf, unit, target) then
		return
	end

	local v1 = false

	for i, ally in ipairs(bf.allies or {}) do
		if ally == target then
			v1 = true

			break
		end
	end

	if not v1 then
		return
	end

	local rangeEllipseYScale = math.max(0.1, math.min(1, tonumber(bf.ui and bf.ui.battle and bf.ui.battle.rangeEllipseYScale) or 0.5))
	local v2 = (target.x or 0) - (unit.x or 0)
	local v3 = ((target.y or 0) - (unit.y or 0)) / rangeEllipseYScale

	if v2 * v2 + v3 * v3 <= math.max(1, tonumber(unit.distance) or 60)^2 then
		return target
	end
end

function M.markerPoint(bf, unit)
	local units = bf.assets and bf.assets.units
	local kind = units and (units[unit.skin] or units[unit.kind] or units["Doom Dragon"])

	if not kind then
		return
	end

	local doomDragonMouthMarker = kind._doomDragonMouthMarker

	if not doomDragonMouthMarker then
		local attack2 = kind.quads and kind.quads.attack2 and kind.quads.attack2[s2]

		if not attack2 or not kind.imageData then
			return
		end

		local qx, qy, qw, qh = attack2:getViewport()

		for i = 0, qh - 1 do
			for j = 0, qw - 1 do
				local pxR, pxG, pxB, pxA = kind.imageData:getPixel(qx + j, qy + i)

				if pxA > 0 and math.floor(pxR * 255 + 0.5) == 37 and math.floor(pxG * 255 + 0.5) == 35 and math.floor(pxB * 255 + 0.5) == 34 then
					doomDragonMouthMarker = {
						x = j + 0.5,
						y = i + 0.5
					}

					break
				end
			end

			if doomDragonMouthMarker then
				break
			end
		end

		if not doomDragonMouthMarker then
			return
		end

		kind._doomDragonMouthMarker = doomDragonMouthMarker
	end

	local allySize32 = tonumber(bf.ui and bf.ui.battle and bf.ui.battle.allySize32) or 32
	local v1 = math.max(1, math.floor(allySize32 / 32 + 0.5)) * (tonumber(unit.enlargeScale) or 1)

	if _G.Render2 and _G.Render2.getUnitVisualScale then
		v1 = v1 * _G.Render2.getUnitVisualScale(unit, allySize32)
	end

	local v2 = (tonumber(unit.facing) or -1) < 0 and -1 or 1

	return (unit.x or 0) + (doomDragonMouthMarker.x - kind.frameW / 2) * v1 * v2, (unit.y or 0) + (doomDragonMouthMarker.y - kind.frameH / 2) * v1, v1, v2
end

local function fn3(unit)
	unit.pendingTarget, unit.shotPending, unit._meleeLoop = nil, false
	unit._pendingGoblinHit, unit._pendingEnemyBasicHit = nil
	unit._pendingOrcHit, unit._pendingHowlHit = nil
end

local function fn4(unit, a1, a2)
	unit.anim = unit.anim or {}
	unit.anim.name, unit.anim.frame, unit.anim.t = a1, a2, 0
	unit.anim.reverse, unit.anim._desynced = nil, true
end

function M.releaseOnDeath(unit)
	unit._doomDragonCast = nil
	unit._bossSkillBusy, unit._bossSkillManualAnim = nil
end

function M.update(bf, unit, a1, a2, a3, a4)
	if not M.matches(unit) or not isUnitAlive(unit) then
		return false
	end

	local v1 = math.max(0, tonumber(a1) or 0)

	unit._doomDragonClock = tonumber(unit._doomDragonClock) or 0
	unit._doomDragonNext = tonumber(unit._doomDragonNext) or 4

	if a4 then
		unit._doomDragonClock = unit._doomDragonClock + v1
	end

	local doomDragonCast = unit._doomDragonCast

	if not doomDragonCast then
		if not a4 or unit._doomDragonClock + 1e-06 < unit._doomDragonNext then
			return false
		end

		local target = M.findTarget(bf, unit)

		if not target or not M.markerPoint(bf, unit) then
			return false
		end

		doomDragonCast = {
			t = 0,
			target = target
		}
		unit._doomDragonCast = doomDragonCast
		unit._doomDragonNext = unit._doomDragonClock + 7
		unit.facing = (target.x or 0) >= (unit.x or 0) and 1 or -1
		unit._bossSkillBusy, unit._bossSkillManualAnim = true, true

		fn3(unit)
		fn4(unit, "attack2", 1)

		return true
	end

	unit._bossSkillBusy, unit._bossSkillManualAnim = true, true

	fn3(unit)

	if not a4 then
		return true
	end

	doomDragonCast.t = doomDragonCast.t + v1

	local v2 = math.min(s3, 1 + math.floor(doomDragonCast.t / s4 + 1e-06))

	fn4(unit, "attack2", v2)

	if v2 >= s2 and not doomDragonCast.fired then
		local v3, v4, scale, v5 = M.markerPoint(bf, unit)

		if v3 then
			bf.vfx = bf.vfx or {}
			bf.vfx[#bf.vfx + 1] = {
				originY = 19.5,
				t = 0,
				sprite = "DoomDragonSkill",
				originX = 11.5,
				kind = "doom_dragon_burn",
				_damagePending = true,
				x = v3,
				y = v4,
				scale = scale,
				facing = v5,
				owner = unit,
				target = doomDragonCast.target,
				attack = tonumber(unit.dmg) or 0,
				anim = {
					t = 0,
					loop = false,
					frame = 1,
					name = "doom_burn",
					frames = s5,
					speed = s6
				}
			}
		end

		doomDragonCast.fired = true
	end

	if doomDragonCast.t + 1e-06 >= s3 * s4 then
		M.releaseOnDeath(unit)
		fn4(unit, "idle", 1)
	end

	return true
end

function M.consumeEffectDamage(bf, target, fn)
	if not target or target.kind ~= "doom_dragon_burn" or not target._damagePending or not target.anim or not (target.anim.frame >= s7) then
		return false
	end

	target._damagePending = false

	local target2 = target.target
	local owner = target.owner

	if not isUnitAlive(owner) or not target2 or type(fn) ~= "function" then
		return false
	end

	local candidates = {}
	local doomBurnSplashRadius = math.max(0, tonumber(owner.doomBurnSplashRadius) or 55)
	local DimensionalDuel = require("src.game.unit_abilities").dimensional_duel

	for i, unit in ipairs(bf.allies or {}) do
		if unit ~= target2 and unit.side == "ally" and isUnitAlive(unit) and not DimensionalDuel.separated(bf, owner, unit) then
			local v1 = ((unit.x or 0) - (target2.x or 0))^2 + ((unit.y or 0) - (target2.y or 0))^2

			if v1 <= doomBurnSplashRadius * doomBurnSplashRadius then
				candidates[#candidates + 1] = {
					target = unit,
					d2 = v1,
					index = i
				}
			end
		end
	end

	table.sort(candidates, function(a, b)
		if a.d2 == b.d2 then
			return a.index < b.index
		end

		return a.d2 < b.d2
	end)

	local function fn5(target3, a1, a2)
		if not isUnitAlive(target3) then
			return
		end

		local attack = math.max(0, math.floor(target.attack * a1 + 0.5))
		local v2 = fn(target3, attack, owner, {
			skillDamage = true,
			area_damage = true,
			skillBig = a2,
			hitFlashColor = {
				1,
				0.47,
				0.12
			}
		})

		if (tonumber(v2) or 0) > 0 then
			M.applyBurn(target3, owner)

			target._doomImpactAt = target._doomImpactAt or target.t or 0
			target._doomImpactTargets = target._doomImpactTargets or {}
			target._doomImpactTargets[#target._doomImpactTargets + 1] = {
				x = target3.colX and target3.colX + (target3.colW or 0) * 0.5 or target3.x or 0,
				y = target3.colY and target3.colY + (target3.colH or 0) * 0.5 or target3.y or 0,
				width = target3.colW or 24 * (target.scale or 1),
				height = target3.colH or 28 * (target.scale or 1)
			}
		end
	end

	fn5(target2, 1.4, true)

	for j = 1, math.min(3, #candidates) do
		fn5(candidates[j].target, 0.7, false)
	end

	if target._doomImpactAt then
		bf.hitStopT = math.max(tonumber(bf.hitStopT) or 0, 0.055)

		local cameraShake = bf.cameraShake
		local dur = cameraShake and math.max(0, 1 - (cameraShake.t or 0) / math.max(0.001, cameraShake.dur or 0.2)) or 0

		if (tonumber(cameraShake and cameraShake.ampY) or 0) * dur < 3 then
			bf.cameraShake = {
				t = 0,
				dur = 0.2,
				ampY = 3
			}
		end
	end

	return true
end

function M.updateBurns(bf, a1, fn)
	local v1 = math.max(0, tonumber(a1) or 0)

	for i, unit in ipairs(bf.allies or {}) do
		M.observeSkillUse(unit)

		local doomDragonBurn = unit.doomDragonBurn

		if doomDragonBurn then
			if not isUnitAlive(unit) then
				unit.doomDragonBurn = nil
			else
				local v2 = math.min(v1, math.max(0, doomDragonBurn.t))

				doomDragonBurn.t = math.max(0, doomDragonBurn.t - v1)
				doomDragonBurn.visualT = doomDragonBurn.visualT + v2
				doomDragonBurn.tickT = doomDragonBurn.tickT + v2

				while doomDragonBurn.tickT + 1e-06 >= 1 and isUnitAlive(unit) do
					doomDragonBurn.tickT = math.max(0, doomDragonBurn.tickT - 1)

					fn(unit, doomDragonBurn.tickDamage, doomDragonBurn.source, {
						burn = true,
						noHitShake = true,
						dot = true,
						hitFlashColor = {
							1,
							0.47,
							0.12
						}
					})
				end

				if doomDragonBurn.t <= 0 then
					unit.doomDragonBurn = nil
				end
			end
		end
	end
end

function M.drawAbove(bf)
	local DoomDragonFx = require("src.ui.effects").doom_dragon_fx

	for i, unit in ipairs(bf.enemies or {}) do
		local doomDragonCast = unit._doomDragonCast

		if doomDragonCast and not doomDragonCast.fired and isUnitAlive(unit) then
			local v1, v2, v3, v4 = M.markerPoint(bf, unit)

			if v1 then
				local v5 = ({
					{
						-9,
						-7
					},
					{
						-7,
						-6
					},
					{
						-3,
						-2
					}
				})[math.max(1, math.min(3, unit.anim and unit.anim.frame or 1))]

				DoomDragonFx.drawCharge(v1 + v5[1] * v3 * v4, v2 + v5[2] * v3, v3, v4, doomDragonCast.t / ((s2 - 1) * s4))
			end
		end
	end

	for j, item in ipairs(bf.vfx or {}) do
		if item.kind == "doom_dragon_burn" then
			DoomDragonFx.drawEffect(item, bf)
		end
	end
end

return M
