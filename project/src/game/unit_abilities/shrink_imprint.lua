-- Submodule: src.game.unit_abilities.shrink_imprint

local M = {}
local s1 = 3
local s2 = 0.1
local s3 = 0.75
local s4 = 0.016666666666666666
local s5 = 0.4

local function fn1(a1, a2, a3)
	a1 = tonumber(a1) or a2

	if a1 < a2 then
		return a2
	end

	if a3 < a1 then
		return a3
	end

	return a1
end

local function fn2(a1)
	if not a1 then
		return nil
	end

	local atkPeriod = tonumber(a1.atkPeriod)

	if atkPeriod and atkPeriod > 0 then
		return atkPeriod
	end

	local atkTicks = tonumber(a1.atkTicks)

	if atkTicks and atkTicks > 0 then
		return atkTicks / 60
	end

	return nil
end

local function fn3(unit)
	if not unit or not unit.imprints or unit.isUndyingSoul then
		return nil
	end

	for k, v in pairs(unit.imprints) do
		if v and v.id == "shrink" then
			if v.level then
				local shrinkLevels = require("src.data.constants").imprint.definitions.shrink.levels
				local level = shrinkLevels[math.max(1, math.min(#shrinkLevels, math.floor(tonumber(v.level) or 1)))]

				if level and level.stats then
					return level.stats
				end
			end

			return v.stats or {}
		end
	end

	return nil
end

function M.tryApply(unit, target, a1)
	if not unit or not target or not unit.alive or not target.alive or target.dying or unit.side ~= "ally" then
		return false
	end

	local v1 = fn3(unit)

	if not v1 then
		return false
	end

	if fn1(v1.chance or 0.1, 0, 1) <= (a1 or love and love.math and love.math.random or math.random)() then
		return false
	end

	local v2 = fn2(unit) or 1
	local v3 = fn2(target) or 1
	local v4 = v2 + s4
	local v5 = 1
	local visualScale = M.getVisualScale(target) < 0.999

	if v3 < v4 then
		v5 = fn1(v3 / v4, 0.05, 1)
	end

	target.shrinkDebuff = {
		dur = math.max(0, tonumber(v1.duration) or s1),
		atkReduction = fn1(v1.atkReduction or s2, 0, 1),
		attackSpeedMultiplier = v5,
		visualScale = fn1(v1.visualScale or s3, 0.1, 1),
		source = unit,
		sourceAttackPeriod = v2
	}

	if not visualScale then
		target._shrinkScalePoof = {
			kind = "shrink",
			t = 0,
			dur = s5
		}
	end

	require("src.game.combat").antidote_fruit.onDebuff(target)

	return true
end

function M.update(target, dt)
	local v1 = math.max(0, tonumber(dt) or 0)
	local shrinkScalePoof = target and target._shrinkScalePoof

	if shrinkScalePoof then
		shrinkScalePoof.t = (tonumber(shrinkScalePoof.t) or 0) + v1

		if shrinkScalePoof.t >= (tonumber(shrinkScalePoof.dur) or s5) then
			target._shrinkScalePoof = nil
		end
	end

	if not target or not target.shrinkDebuff and not target._shrinkRay then
		return false
	end

	local visualScale = M.getVisualScale(target) < 0.999
	local shrinkRay = target._shrinkRay

	if shrinkRay then
		shrinkRay.dur = (tonumber(shrinkRay.dur) or 0) - v1

		if shrinkRay.dur <= 0 then
			target._shrinkRay = nil
		end
	end

	local shrinkDebuff = target.shrinkDebuff

	if shrinkDebuff then
		shrinkDebuff.dur = (tonumber(shrinkDebuff.dur) or 0) - v1

		if shrinkDebuff.dur <= 0 then
			target.shrinkDebuff = nil
		end
	end

	local v2 = target.shrinkDebuff ~= nil or target._shrinkRay ~= nil

	if visualScale and not v2 then
		target._shrinkScalePoof = {
			kind = "grow",
			t = 0,
			dur = s5
		}
	end

	return target.shrinkDebuff ~= nil
end

function M.direct(self, opts)
	if self and (self.isFirebreatherBurn or self.isPoison or self.isDamageOverTime) then
		return false
	end

	opts = opts or {}

	return not opts.dot and not opts.burn and not opts.poison and not opts.bleed and not opts.damageOverTime and not opts.reflected and not opts.indirect and opts.directDamage ~= false
end

function M.getAttackMultiplier(self, a1, opts)
	local v1 = 0
	local shrinkDebuff = self and self.shrinkDebuff

	if shrinkDebuff and (tonumber(shrinkDebuff.dur) or 0) > 0 then
		v1 = fn1(shrinkDebuff.atkReduction or s2, 0, 1)
	end

	local shrinkRay = self and self._shrinkRay

	if shrinkRay and (tonumber(shrinkRay.dur) or 0) > 0 and M.direct(self, opts) then
		v1 = math.max(v1, fn1(shrinkRay.cut or 0, 0, 1))
	end

	return 1 - v1
end

function M.getAttackSpeedMultiplier(self)
	local shrinkDebuff = self and self.shrinkDebuff

	if not shrinkDebuff or (tonumber(shrinkDebuff.dur) or 0) <= 0 then
		return 1
	end

	local v1 = fn2(self) or 1
	local v2 = (fn2(shrinkDebuff.source) or tonumber(shrinkDebuff.sourceAttackPeriod) or 1) + s4

	if v2 <= v1 then
		return 1
	end

	return fn1(v1 / v2, 0.05, 1)
end

function M.getVisualScale(target)
	local v1 = 1
	local shrinkDebuff = target and target.shrinkDebuff

	if shrinkDebuff and (tonumber(shrinkDebuff.dur) or 0) > 0 then
		v1 = fn1(shrinkDebuff.visualScale or s3, 0.1, 1)
	end

	local shrinkRay = target and target._shrinkRay

	if shrinkRay and (tonumber(shrinkRay.dur) or 0) > 0 then
		v1 = math.min(v1, fn1(shrinkRay.scale or 1, 0.1, 1))
	end

	return v1
end

function M.getPixelPerfectVisualScale(target, a1, a2)
	local visualScale = M.getVisualScale(target)

	return M.snapVisualScale(visualScale, math.max(1, tonumber(a1) or 32) / 32, a2)
end

function M.snapVisualScale(visualScale, a1, a2)
	if visualScale >= 0.999 then
		return visualScale
	end

	local v1 = a1 * math.max(0.01, tonumber(a2) or 1)

	if v1 < 3.9999 then
		return visualScale
	end

	local v2 = math.max(1, math.floor(v1 * visualScale + 0.5))

	return fn1(v2 / v1, 0.1, 1)
end

function M.growTexelPixels(a1, a2, a3, a4)
	local v1 = math.max(0.01, tonumber(a2) or 1)
	local v2 = math.max(1, math.floor(a1 * v1 + 0.5))
	local v3 = v2

	for i = 1, math.max(0, math.floor(tonumber(a4) or 0)) do
		v3 = math.max(math.floor(v3 + 0.0001) + 1, math.floor(v2 * (1 + a3 * i) + 0.5))
	end

	return v3, v3 / v2
end

return M
