-- Submodule: src.game.enemy_skills.skeleton_dragon

local M = {}
local s1 = 3
local s2 = 6
local s3 = 1.2
local s4 = 0.5
local s5 = 55
local s6 = 2
local s7 = 2.5
local s8 = 0.6
local s9 = 0.25
local s10 = "attack2"
local s11 = 14
local s12 = 0.08
local s13 = 3
local s14 = "SkeletonDragonSkill"
local s15 = 9
local s16 = 0.12
local s17 = 3
local s18 = 37
local s19 = 35
local s20 = 34
local s21 = 55.5
local s22 = 19.5
local s23 = 9.5
local s24 = 19.5

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and not unit._venomMawSwallowed and not unit.isUndyingSoul and (tonumber(unit.hp) == nil or (tonumber(unit.hp) or 0) > 0)
end

local function fn1(unit)
	unit.pendingTarget = nil
	unit.shotPending = false
	unit._meleeLoop = nil
	unit._pendingGoblinHit = nil
	unit._pendingEnemyBasicHit = nil
	unit._pendingOrcHit = nil
	unit._pendingHowlHit = nil
	unit._pendingJesterPrankHit = nil
end

local function fn2(unit, a1)
	if not unit or not unit.anim then
		return
	end

	unit.anim.name = s10
	unit.anim.frame = math.max(1, math.min(s11, math.floor(tonumber(a1) or 1)))
	unit.anim.t = 0
	unit.anim.reverse = nil
	unit.anim._desynced = true
end

local function fn3(bf)
	local allySize32 = tonumber(bf and bf.ui and bf.ui.battle and bf.ui.battle.allySize32) or 32

	return math.max(1, math.floor(allySize32 / 32 + 0.5))
end

local function fn4(bf, unit, unit2)
	local rangeEllipseYScale = tonumber(bf and bf.ui and bf.ui.battle and bf.ui.battle.rangeEllipseYScale) or 0.5
	local v1 = math.max(0.1, math.min(1, rangeEllipseYScale))
	local v2 = (tonumber(unit2 and unit2.x) or 0) - (tonumber(unit and unit.x) or 0)
	local v3 = ((tonumber(unit2 and unit2.y) or 0) - (tonumber(unit and unit.y) or 0)) / v1

	return v2 * v2 + v3 * v3
end

function M.matches(unit)
	if not unit then
		return false
	end

	local kind = tostring(unit.kind or "")
	local skin = tostring(unit.skin or "")

	return kind == "Skeleton Dragon" or kind == "해골 드래곤" or kind == "해골 드래곤 (Skeleton Dragon)" or skin == "Skeleton Dragon" or skin == "해골 드래곤" or skin == "해골 드래곤 (Skeleton Dragon)"
end

function M.findTarget(bf, unit, a1, distance)
	a1 = require("src.game.combat").wooden_watchtower.targets(unit, a1, nil, bf)

	if not bf or not isUnitAlive(unit) then
		return nil
	end

	local distance2 = math.max(1, tonumber(distance) or tonumber(unit.distance) or 60)
	local v1 = distance2 * distance2
	local v2
	local v3
	local v4

	for i, unit2 in ipairs(a1 or {}) do
		if unit2.side == "ally" and isUnitAlive(unit2) and not require("src.game.unit_abilities").dimensional_duel.separated(bf, unit, unit2) then
			local v5 = fn4(bf, unit, unit2)

			if v5 <= v1 then
				local dmg = math.max(0, tonumber(unit2.dmg) or 0)

				if v2 == nil or v3 < dmg or dmg == v3 and v5 < v4 then
					v2 = unit2
					v3 = dmg
					v4 = v5
				end
			end
		end
	end

	return v2
end

local function fn5(bf, unit)
	local units = bf and bf.assets and bf.assets.units
	local kind = units and (units[unit.skin] or units[unit.kind] or units["Skeleton Dragon"])
	local v1 = kind and kind._skeletonDragonSoulBackflowMarker

	if not v1 then
		local v2 = 0
		local v3 = 0
		local v4 = 0
		local attack2 = kind and kind.quads and kind.quads.attack2 and kind.quads.attack2[s13]
		local imageData = kind and kind.imageData

		if attack2 and imageData then
			local qx, qy, qw, qh = attack2:getViewport()

			for i = 0, qh - 1 do
				for j = 0, qw - 1 do
					local pxR, pxG, pxB, pxA = imageData:getPixel(qx + j, qy + i)

					if pxA and pxA > 0.05 and math.floor((pxR or 0) * 255 + 0.5) == s18 and math.floor((pxG or 0) * 255 + 0.5) == s19 and math.floor((pxB or 0) * 255 + 0.5) == s20 then
						v2, v3, v4 = v2 + j, v3 + i, v4 + 1
					end
				end
			end
		end

		v1 = {
			x = v4 > 0 and v2 / v4 + 0.5 or s21,
			y = v4 > 0 and v3 / v4 + 0.5 or s22
		}

		if kind then
			kind._skeletonDragonSoulBackflowMarker = v1
		end
	end

	local frameW = tonumber(kind and kind.frameW) or 96
	local frameH = tonumber(kind and kind.frameH) or 32
	local v5 = v1.x
	local v6 = (tonumber(unit.facing) or -1) < 0 and -1 or 1

	if v6 < 0 then
		v5 = frameW - v5
	end

	local v7 = fn3(bf)

	return (tonumber(unit.x) or 0) + (v5 - frameW * 0.5) * v7, (tonumber(unit.y) or 0) + (v1.y - frameH * 0.5) * v7, v7, v6
end

local function fn6(bf, owner, target)
	if not bf or not owner or not target then
		return nil
	end

	local v1, v2, scale, v3 = fn5(bf, owner)
	local v4 = {
		t = 0,
		_damagePending = true,
		kind = "skeleton_dragon_soul_backflow",
		sprite = s14,
		x = v1,
		y = v2,
		scale = scale,
		facing = v3,
		originX = s23,
		originY = s24,
		owner = owner,
		target = target,
		_damageFrame = s17,
		anim = {
			t = 0,
			loop = false,
			frame = 1,
			name = "soul_backflow",
			frames = s15,
			speed = s16
		}
	}

	bf.vfx = bf.vfx or {}
	bf.vfx[#bf.vfx + 1] = v4

	return v4
end

local function fn7(unit, target, soulBackflowCd)
	unit._skeletonDragonSoulBackflowCast = {
		t = 0,
		fired = false,
		target = target
	}
	unit._skeletonDragonSoulBackflowNext = unit._skeletonDragonSoulBackflowClock + soulBackflowCd
	unit._bossSkillBusy = true
	unit._bossSkillManualAnim = true

	fn1(unit)

	unit.facing = (tonumber(target.x) or 0) >= (tonumber(unit.x) or 0) and 1 or -1

	fn2(unit, 1)
end

local function fn8(unit)
	unit._skeletonDragonSoulBackflowCast = nil
	unit._bossSkillBusy = nil
	unit._bossSkillManualAnim = nil

	if isUnitAlive(unit) and unit.anim then
		unit.anim.name = "idle"
		unit.anim.frame = 1
		unit.anim.t = 0
		unit.anim.reverse = nil
		unit.anim._desynced = true
	end
end

local function fn9(target, unit)
	if not isUnitAlive(target) or not isUnitAlive(unit) then
		return false
	end

	if require("src.game.unit_abilities").dimensional_duel.separated(nil, unit, target) then
		return false
	end

	local v1 = unit._skeletonDragonSoulBackflowTarget

	if v1 and v1 ~= target and v1._skeletonDragonSoulBackflow and v1._skeletonDragonSoulBackflow.owner == unit then
		v1._skeletonDragonSoulBackflow = nil
	end

	local hp = math.max(1, tonumber(unit.maxhp or unit.hp) or 1)

	target._skeletonDragonSoulBackflow = {
		visualT = 0,
		owner = unit,
		t = math.max(0.1, tonumber(unit.soulBackflowDuration) or s7),
		healRemaining = hp * math.max(0, tonumber(unit.soulBackflowHealMaxHpFrac) or s9)
	}
	unit._skeletonDragonSoulBackflowTarget = target

	require("src.game.combat").spitecap.onDebuff(target, nil, "_skeletonDragonSoulBackflow")

	return true
end

local function fn10(bf, target, fn)
	target._damagePending = false

	local owner = target.owner
	local target2 = target.target

	if not isUnitAlive(owner) or not isUnitAlive(target2) or type(fn) ~= "function" then
		return false
	end

	local soulBackflowPrimaryDamageMul = math.max(0, math.floor((tonumber(owner.dmg) or 0) * math.max(0, tonumber(owner.soulBackflowPrimaryDamageMul) or s3) + 0.5))

	target._soulImpactAt = tonumber(target.t) or 0
	target._soulImpactTargets = {
		target2
	}

	fn(target2, soulBackflowPrimaryDamageMul, owner, {
		skillBig = true,
		skillDamage = true,
		area_damage = true,
		hitFlashColor = {
			0.6470588235294118,
			0.9725490196078431,
			0.8549019607843137
		}
	})

	if isUnitAlive(target2) then
		fn9(target2, owner)
	end

	local soulBackflowSplashRadius = math.max(0, tonumber(owner.soulBackflowSplashRadius) or s5)
	local candidates = {}

	for i, unit in ipairs(bf and bf.allies or {}) do
		if unit ~= target2 and unit.side == "ally" and isUnitAlive(unit) and not require("src.game.unit_abilities").dimensional_duel.separated(bf, owner, unit) then
			local v1 = (tonumber(unit.x) or 0) - (tonumber(target2.x) or 0)
			local v2 = (tonumber(unit.y) or 0) - (tonumber(target2.y) or 0)
			local distSq = v1 * v1 + v2 * v2

			if distSq <= soulBackflowSplashRadius * soulBackflowSplashRadius then
				candidates[#candidates + 1] = {
					target = unit,
					distanceSquared = distSq,
					index = i
				}
			end
		end
	end

	table.sort(candidates, function(a, b)
		if a.distanceSquared == b.distanceSquared then
			return a.index < b.index
		end

		return a.distanceSquared < b.distanceSquared
	end)

	local soulBackflowSplashDamageMul = math.max(0, math.floor((tonumber(owner.dmg) or 0) * math.max(0, tonumber(owner.soulBackflowSplashDamageMul) or s4) + 0.5))
	local soulBackflowSplashMaxTargets = math.max(0, math.floor(tonumber(owner.soulBackflowSplashMaxTargets) or s6))

	for j = 1, math.min(soulBackflowSplashMaxTargets, #candidates) do
		local target3 = candidates[j].target

		target._soulImpactTargets[#target._soulImpactTargets + 1] = target3

		fn(target3, soulBackflowSplashDamageMul, owner, {
			skillDamage = true,
			area_damage = true,
			hitFlashColor = {
				0.2235294117647059,
				0.9372549019607843,
				0.6784313725490196
			}
		})
	end

	bf.hitStopT = math.max(tonumber(bf.hitStopT) or 0, 0.045)

	local cameraShake = bf.cameraShake
	local dur = cameraShake and math.max(0, 1 - (tonumber(cameraShake.t) or 0) / math.max(0.001, tonumber(cameraShake.dur) or 0.12)) or 0

	if (tonumber(cameraShake and cameraShake.ampY) or 0) * dur < 1.5 then
		bf.cameraShake = {
			t = 0,
			dur = 0.12,
			ampY = 1.5
		}
	end

	return true
end

function M.update(bf, unit, a1, a2, a3, a4)
	if not bf or not M.matches(unit) or not isUnitAlive(unit) then
		return false
	end

	local v1 = math.max(0, tonumber(a1) or 0)
	local soulBackflowCd = math.max(0.1, tonumber(unit.soulBackflowCd) or s2)
	local distance = math.max(1, tonumber(unit.soulBackflowRange) or tonumber(unit.distance) or 60)

	unit._skeletonDragonSoulBackflowClock = tonumber(unit._skeletonDragonSoulBackflowClock) or 0
	unit._skeletonDragonSoulBackflowNext = tonumber(unit._skeletonDragonSoulBackflowNext) or math.max(0.1, tonumber(unit.soulBackflowFirstDelay) or s1)

	if a4 then
		unit._skeletonDragonSoulBackflowClock = unit._skeletonDragonSoulBackflowClock + v1
	end

	local v2 = unit._skeletonDragonSoulBackflowCast

	if not v2 then
		unit._bossSkillBusy = nil
		unit._bossSkillManualAnim = nil

		if a4 and unit._skeletonDragonSoulBackflowClock >= unit._skeletonDragonSoulBackflowNext then
			local target = M.findTarget(bf, unit, bf.allies, distance)

			if target then
				fn7(unit, target, soulBackflowCd)

				return true
			end
		end

		return false
	end

	unit._bossSkillBusy = true
	unit._bossSkillManualAnim = true

	fn1(unit)

	if not a4 then
		return true
	end

	v2.t = (tonumber(v2.t) or 0) + v1

	local v3 = math.min(s11, 1 + math.floor(v2.t / s12 + 1e-06))

	fn2(unit, v3)

	if v3 >= s13 and not v2.fired then
		fn6(bf, unit, v2.target)

		v2.fired = true
	end

	if v2.t >= s11 * s12 then
		fn8(unit)
	end

	return true
end

function M.updateWorld(bf, a1, a2)
	if not bf then
		return
	end

	local v1 = math.max(0, tonumber(a1) or 0)

	for i, enemy in ipairs(bf.enemies or {}) do
		local soulBackflowFlows = enemy._soulBackflowFlows

		if soulBackflowFlows then
			local list = {}

			for j, soulBackflowFlow in ipairs(soulBackflowFlows) do
				soulBackflowFlow.age = (tonumber(soulBackflowFlow.age) or 0) + v1

				if soulBackflowFlow.age < 0.8 then
					list[#list + 1] = soulBackflowFlow
				end
			end

			enemy._soulBackflowFlows = #list > 0 and list or nil
		end
	end

	for k, unit in ipairs(bf.allies or {}) do
		local skeletonDragonSoulBackflow = unit._skeletonDragonSoulBackflow

		if skeletonDragonSoulBackflow then
			skeletonDragonSoulBackflow.visualT = (tonumber(skeletonDragonSoulBackflow.visualT) or 0) + math.min(v1, math.max(0, tonumber(skeletonDragonSoulBackflow.t) or 0))
			skeletonDragonSoulBackflow.t = math.max(0, (tonumber(skeletonDragonSoulBackflow.t) or 0) - v1)

			if skeletonDragonSoulBackflow.t <= 0 or not isUnitAlive(unit) or not isUnitAlive(skeletonDragonSoulBackflow.owner) then
				if skeletonDragonSoulBackflow.owner and skeletonDragonSoulBackflow.owner._skeletonDragonSoulBackflowTarget == unit then
					skeletonDragonSoulBackflow.owner._skeletonDragonSoulBackflowTarget = nil
				end

				unit._skeletonDragonSoulBackflow = nil
			end
		end
	end
end

function M.consumeEffectDamage(bf, target, damage)
	if not target or target.kind ~= "skeleton_dragon_soul_backflow" or not target._damagePending or not target.anim or not ((tonumber(target.anim.frame) or 1) >= (tonumber(target._damageFrame) or s17)) then
		return false
	end

	return fn10(bf, target, damage)
end

function M.drawAbove(bf)
	if not bf then
		return
	end

	local SkeletonDragon = require("src.ui.effects").skeleton_dragon

	if SkeletonDragon.hides() then
		return SkeletonDragon.drawAbove(bf, function(unit2)
			return fn5(bf, unit2)
		end)
	end

	local SoulBackflowImpact = require("src.ui.effects").soul_backflow_impact

	for i, unit in ipairs(bf.enemies or {}) do
		local v1 = unit._skeletonDragonSoulBackflowCast

		if v1 and not v1.fired and isUnitAlive(unit) then
			local v2, v3, v4, v5 = fn5(bf, unit)

			SoulBackflowImpact.drawCharge(v2, v3, v4, v5, (tonumber(v1.t) or 0) / ((s13 - 1) * s12))
		end
	end

	for j, item in ipairs(bf.vfx or {}) do
		if item.kind == "skeleton_dragon_soul_backflow" then
			SoulBackflowImpact.drawEffect(item, bf)
		end
	end
end

function M.consumeAllyBasicAttack(unit, a1)
	local skeletonDragonSoulBackflow = unit and unit._skeletonDragonSoulBackflow
	local owner = skeletonDragonSoulBackflow and skeletonDragonSoulBackflow.owner

	if not skeletonDragonSoulBackflow or not ((tonumber(skeletonDragonSoulBackflow.t) or 0) > 0) or not isUnitAlive(unit) or not isUnitAlive(owner) then
		if unit and skeletonDragonSoulBackflow then
			unit._skeletonDragonSoulBackflow = nil
		end

		return false
	end

	if require("src.game.unit_abilities").dimensional_duel.separated(nil, unit, owner) then
		return false
	end

	local healRemaining = math.max(0, tonumber(skeletonDragonSoulBackflow.healRemaining) or 0)
	local hp = math.max(0, (tonumber(owner.maxhp) or tonumber(owner.hp) or 0) - (tonumber(owner.hp) or 0))
	local soulBackflowHealDamageMul = math.max(0, math.floor((tonumber(a1) or 0) * math.max(0, tonumber(owner.soulBackflowHealDamageMul) or s8) + 0.5))
	local spikedBucklerHealMul = require("src.game.combat").spiked_buckler.healMul(owner)
	local v1 = math.min(soulBackflowHealDamageMul, healRemaining, spikedBucklerHealMul > 0 and math.floor(hp / spikedBucklerHealMul) or 0)
	local amount = spikedBucklerHealMul >= 1 and v1 or math.min(hp, math.floor(v1 * spikedBucklerHealMul + 0.5))

	if amount > 0 then
		owner.hp = math.min(tonumber(owner.maxhp) or owner.hp, (tonumber(owner.hp) or 0) + amount)
		skeletonDragonSoulBackflow.healRemaining = healRemaining - v1
		owner.hpbarShowT = math.max(tonumber(owner.hpbarShowT) or 0, 1.2)
		owner.healPlus = {
			t = 0,
			dur = 0.72,
			spriteAlpha = 0.9,
			spriteTint = true,
			amount = amount,
			spriteColor = {
				0.22,
				0.9,
				0.48
			}
		}
		owner.damagePopups = owner.damagePopups or {}
		owner.damagePopups[#owner.damagePopups + 1] = {
			kind = "heal",
			t = 0,
			dur = 0.8,
			amt = amount,
			stackIdx = math.min(1, #owner.damagePopups)
		}

		if #owner.damagePopups > 2 then
			table.remove(owner.damagePopups, 1)
		end
	end

	owner._soulBackflowFlows = owner._soulBackflowFlows or {}
	owner._soulBackflowFlows[#owner._soulBackflowFlows + 1] = {
		age = 0,
		from = unit
	}

	return true
end

function M.releaseOnDeath(self)
	if not self then
		return
	end

	local v1 = self._skeletonDragonSoulBackflowTarget

	if v1 and v1._skeletonDragonSoulBackflow and v1._skeletonDragonSoulBackflow.owner == self then
		v1._skeletonDragonSoulBackflow = nil
	end

	self._skeletonDragonSoulBackflowTarget = nil
	self._skeletonDragonSoulBackflowCast = nil
	self._bossSkillBusy = nil
	self._bossSkillManualAnim = nil
end

M.constants = {
	FIRST_DELAY = s1,
	COOLDOWN = s2,
	PRIMARY_DAMAGE_MUL = s3,
	SPLASH_DAMAGE_MUL = s4,
	SPLASH_RADIUS = s5,
	SPLASH_MAX_TARGETS = s6,
	BACKFLOW_DURATION = s7,
	HEAL_DAMAGE_MUL = s8,
	HEAL_MAX_HP_FRAC = s9,
	CAST_ANIMATION = s10,
	CAST_FRAMES = s11,
	RELEASE_FRAME = s13,
	EFFECT_FRAMES = s15,
	EFFECT_DAMAGE_FRAME = s17
}

return M
