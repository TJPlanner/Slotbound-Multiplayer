-- Submodule: src.game.projectiles.star_priestess_hammer

local M = {}
local s1 = "StarPriestessHammer"
local s2 = 3
local s3 = 4
local s4 = 7
local s5 = 0.2
local s6 = 0.65

local function fn1(target)
	if target and target.colX and target.colY and target.colW and target.colH then
		return target.colX + target.colW * 0.5, target.colY + target.colH * 0.5
	end

	return tonumber(target and target.x) or 0, tonumber(target and target.y) or 0
end

local function randomFloat()
	if love and love.math and love.math.random then
		return love.math.random()
	end

	return math.random()
end

function M.getLandingRegions(bf)
	if not bf then
		return {}, 0, 0, 1
	end

	local allySize32 = tonumber(bf.ui and bf.ui.battle and bf.ui.battle.allySize32) or 32
	local v1 = math.max(1, math.floor(allySize32 / 32 + 0.5))
	local projectiles = bf.assets and bf.assets.projectiles and bf.assets.projectiles[s1]
	local v2 = 32

	if projectiles and projectiles.bounds then
		v2 = 1

		for i = s2, s4 do
			local bounds = projectiles.bounds[i]

			v2 = math.max(v2, tonumber(bounds and bounds.h) or 0)
		end
	end

	local v3 = v2 * v1 * 0.5 + v1
	local v4 = 12 * v1
	local PlacementArea = require("src.game.combat").placement_area
	local v5 = PlacementArea and PlacementArea.regions and PlacementArea.regions(bf, v3, v4) or {}

	if v5[1] then
		v5[1].minY = math.min(v5[1].maxY, v5[1].minY + 14 * v1)
	end

	if v5[2] then
		v5[2].minY = math.max(0, v5[2].minY - 4 * v1)
	end

	return v5, v3, v4, v1
end

function M.spawn(bf, unit, target, a1)
	if not bf or not unit then
		return nil
	end

	local area = bf.area or {
		y = 0,
		x = 0,
		h = 360,
		w = 640
	}
	local v1, v2, v3, scale = M.getLandingRegions(bf)
	local PlacementArea = require("src.game.combat").placement_area
	local v4
	local v5

	if not target or not target.alive or not not target.dying then
		if #v1 > 0 then
			local v6 = v1[(math.max(1, math.floor(tonumber(a1) or 1)) - 1) % #v1 + 1]

			v4 = v6.minX + (v6.maxX - v6.minX) * randomFloat()
			v5 = v6.minY + (v6.maxY - v6.minY) * randomFloat()
		elseif PlacementArea and PlacementArea.randomPoint then
			v4, v5 = PlacementArea.randomPoint(bf, v2, v3)
		end

		if v4 == nil or v5 == nil then
			if type(bf.getRosterClamp) == "function" then
				local v7, v8, v9, v10 = bf:getRosterClamp()

				v4 = v7 + (v8 - v7) * randomFloat()
				v5 = v9 + (v10 - v9) * randomFloat()
			else
				v4 = area.x + area.w * (0.18 + randomFloat() * 0.28)
				v5 = area.y + area.h * (0.58 + randomFloat() * 0.25)
			end
		end

		target = nil
	else
		v4, v5 = fn1(target)
	end

	if PlacementArea and PlacementArea.clampPoint then
		v4, v5 = PlacementArea.clampPoint(bf, v4, v5, v2, v3)
	elseif type(bf.clampToRosterArea) == "function" then
		v4, v5 = bf:clampToRosterArea(v4, v5)
	end

	local v11 = area.y + 18 * scale
	local v12 = {
		rot = 0,
		alive = true,
		frame = 1,
		animT = 0,
		side = "enemy",
		life = 2.5,
		vy = 0,
		vx = 0,
		phase = "appear",
		visualOnly = false,
		phaseT = 0,
		battleSkillDamage = true,
		starPriestessHammer = true,
		kind = "projectile",
		animFrames = 7,
		asset = s1,
		x = v4,
		y = v11,
		startX = v4,
		startY = v11,
		groundY = v5,
		dmg = math.max(1, math.floor((tonumber(unit.dmg) or 0) * math.max(0, tonumber(unit.hammerRainDmgMul) or 0.9) + 0.5)),
		scale = scale,
		owner = unit,
		awakeningCast = unit._awakening and unit._awakening.cast,
		chainCast = require("src.game.combat").chain_casting.capture(unit),
		targetOnly = target,
		hitTargets = {}
	}

	bf.projectiles = bf.projectiles or {}
	bf.projectiles[#bf.projectiles + 1] = v12

	return v12
end

function M.update(unit, a1, a2)
	if not unit or not unit.starPriestessHammer or unit.asset ~= s1 or not unit.alive then
		return false
	end

	local v1 = math.max(0.01, tonumber(a2) or 0.07)

	if unit.phase == "appear" then
		unit.vx, unit.vy = 0, 0
		unit.phaseT = (tonumber(unit.phaseT) or 0) + math.max(0, tonumber(a1) or 0)
		unit.frame = math.min(s2, 1 + math.floor(unit.phaseT / s5))
		unit.animT = 0

		if unit.phaseT >= s5 * 2 then
			unit.phase = "fall"
			unit.frame = s2
			unit.animT = 0
			unit.vy = math.max(0, (tonumber(unit.groundY) or 0) - (tonumber(unit.y) or 0)) / s6
		end
	elseif unit.phase == "fall" then
		unit.frame = s2
		unit.animT = 0

		if (tonumber(unit.y) or 0) >= (tonumber(unit.groundY) or 0) then
			unit.y = unit.groundY
			unit.phase = "vanish"
			unit.frame = s3
			unit.animT = 0
			unit.vx, unit.vy = 0, 0
			unit.visualOnly = true
			unit.vanishT = 0
		end
	elseif unit.phase == "vanish" then
		unit.vx, unit.vy = 0, 0
		unit.vanishT = (tonumber(unit.vanishT) or 0) + math.max(0, tonumber(a1) or 0)

		local vanishT = math.floor(unit.vanishT / v1)

		unit.frame = math.min(s4, s3 + vanishT)
		unit.animT = 0

		if unit.vanishT >= v1 * 4 then
			unit.alive = false

			return false
		end
	end

	return true
end

function M.markHit(self, a1)
	if not self or not self.starPriestessHammer or self.phase ~= "fall" then
		return false
	end

	self.didDamage = true
	self.visualOnly = true
	self.hitTargets = self.hitTargets or {}

	if a1 then
		self.hitTargets[a1] = true
	end

	return true
end

M.constants = {
	ASSET = s1,
	FALL_FRAME = s2,
	APPEAR_FRAME_DURATION = s5,
	FALL_DURATION = s6,
	VANISH_FIRST_FRAME = s3,
	VANISH_LAST_FRAME = s4
}

return M
