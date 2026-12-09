-- Submodule: src.game.projectiles.space_hunter_gravity_arrow

local M = {}
local s1 = "SpaceHunterGravityArrow"
local s2 = "SpaceHunterGravityArrowGone"
local s3 = 241
local s4 = 241
local s5 = 84
local s6 = 6
local s7 = 140
local s8 = 18

local function fn1(a1)
	return math.floor((tonumber(a1) or 0) * 255 + 0.5)
end

local function fn2(target)
	if target and target._bodyColX and target._bodyColY and target._bodyColW and target._bodyColH then
		return target._bodyColX + target._bodyColW * 0.5, target._bodyColY + target._bodyColH * 0.5
	end

	if target and target.colX and target.colY and target.colW and target.colH then
		return target.colX + target.colW * 0.5, target.colY + target.colH * 0.5
	end

	return tonumber(target and target.x) or 0, tonumber(target and target.y) or 0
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

local function fn4(unit)
	local hitShake = unit and unit.hitShake

	if not hitShake or not hitShake.t or not hitShake.dur then
		return 0
	end

	local dur = math.max(0, math.min(1, (tonumber(hitShake.t) or 0) / math.max(1e-09, tonumber(hitShake.dur) or 0.11)))
	local amp = math.floor((tonumber(hitShake.amp) or 2) * (1 - dur) + 0.5)

	if amp <= 0 then
		return 0
	end

	return math.floor((tonumber(hitShake.t) or 0) * 60) % 2 == 0 and -amp or amp
end

local function fn5(unit, scale)
	local v1 = scale
	local v2 = scale
	local braceSquash = unit and unit.braceSquash

	if braceSquash and braceSquash.t and braceSquash.dur then
		local dur = math.max(0, math.min(1, (tonumber(braceSquash.t) or 0) / math.max(1e-09, tonumber(braceSquash.dur) or 0.18)))
		local v3 = (tonumber(braceSquash.amt) or 0.25) * math.sin(dur * math.pi)

		v1 = v1 * (1 + v3)
		v2 = v2 * (1 - v3)
	end

	local curseSquash = unit and unit.curseSquash

	if curseSquash and curseSquash.t and curseSquash.dur then
		local dur2 = math.max(0, math.min(1, (tonumber(curseSquash.t) or 0) / math.max(1e-09, tonumber(curseSquash.dur) or 0.22)))
		local v4 = (tonumber(curseSquash.amt) or 0.16) * math.sin(dur2 * math.pi)

		v1 = v1 * (1 + v4)
		v2 = v2 * (1 - v4 * 0.72)
	end

	return v1, v2
end

local function fn6(a1)
	local v1 = a1 and a1._spaceHunterGravityArrowMarker

	if v1 then
		return v1.x, v1.y, v1.count
	end

	local frameW = tonumber(a1 and a1.frameW) or 32
	local frameH = tonumber(a1 and a1.frameH) or 32
	local attack2 = a1 and a1.animations and a1.animations.attack2
	local imageData = a1 and a1.imageData

	if not attack2 or not imageData then
		return nil
	end

	local v2 = (s6 - 1) * frameW
	local v3 = tonumber(attack2.y) or (math.max(1, tonumber(attack2.row) or 1) - 1) * frameH
	local imgW, imgH = imageData:getDimensions()

	if v2 < 0 or v3 < 0 or imgW < v2 + frameW or imgH < v3 + frameH then
		return nil
	end

	local total = 0
	local total2 = 0
	local count = 0

	for i = 0, frameH - 1 do
		for j = 0, frameW - 1 do
			local pxR, pxG, pxB, pxA = imageData:getPixel(v2 + j, v3 + i)

			if pxA and pxA > 0 and fn1(pxR) == s3 and fn1(pxG) == s4 and fn1(pxB) == s5 then
				total = total + j + 0.5
				total2 = total2 + i + 0.5
				count = count + 1
			end
		end
	end

	if count <= 0 then
		return nil
	end

	local v4 = {
		x = total / count,
		y = total2 / count,
		count = count
	}

	a1._spaceHunterGravityArrowMarker = v4

	return v4.x, v4.y, v4.count
end

local function fn7(bf, unit)
	local units = bf and bf.assets and bf.assets.units

	return units and (units[unit and unit.skin or ""] or units[unit and unit.kind or ""] or units["Space Hunter"] or units["우주 사냥꾼 (Space Hunter)"])
end

function M.spawn(bf, unit, target)
	if not bf or not unit or not target or not target.alive or not not target.dying then
		return nil
	end

	local v1 = fn7(bf, unit)
	local v2, v3 = fn6(v1)

	if not v2 then
		return nil
	end

	local frameW = tonumber(v1 and v1.frameW) or 32
	local frameH = tonumber(v1 and v1.frameH) or 32
	local allySize32 = tonumber(bf.ui and bf.ui.battle and bf.ui.battle.allySize32) or 32
	local scale = math.max(1, math.floor(allySize32 / 32 + 0.5))
	local v4, v5 = fn2(target)
	local v6 = v4 >= (tonumber(unit.x) or 0) and 1 or -1

	unit.facing = v6

	local v7, v8 = fn5(unit, scale)
	local v9 = math.floor((tonumber(unit.x) or 0) + 0.5) + fn4(unit) + (v2 - frameW * 0.5) * v7 * v6
	local v10 = math.floor((tonumber(unit.y) or 0) + 0.5) + (v3 - frameH * 0.5) * v8
	local v11 = v4 - v9
	local v12 = v5 - v10
	local dist = math.sqrt(v11 * v11 + v12 * v12)

	if dist <= 1e-05 then
		return nil
	end

	local v13 = v11 / dist
	local v14 = v12 / dist
	local projectiles = bf.assets and bf.assets.projectiles and bf.assets.projectiles[s1]
	local bounds = projectiles and projectiles.bounds and projectiles.bounds[1]
	local v15 = (tonumber(bounds and bounds.w) or tonumber(projectiles and projectiles.frameW) or 32) * scale * 0.5
	local v16 = v9 + v13 * v15
	local v17 = v10 + v14 * v15
	local spaceHunterGravityArrowSpeed = math.max(1, tonumber(unit.spaceHunterGravityArrowSpeed) or s7)
	local dmg = math.max(1, math.floor((tonumber(unit.dmg) or 0) * (tonumber(unit.spaceHunterGravityArrowDmgMul) or 1) + 0.5))
	local v18 = {
		alive = true,
		frame = 1,
		animT = 0,
		side = "enemy",
		life = 3,
		state = "flight",
		battleSkillDamage = true,
		kind = "projectile",
		animFrames = 4,
		spaceHunterGravityArrow = true,
		asset = s1,
		x = v16,
		y = v17,
		startX = v16,
		startY = v17,
		vx = v13 * spaceHunterGravityArrowSpeed,
		vy = v14 * spaceHunterGravityArrowSpeed,
		dirX = v13,
		dirY = v14,
		rot = fn3(v13, v14),
		dmg = dmg,
		scale = scale,
		owner = unit,
		awakeningCast = unit._awakening and unit._awakening.cast,
		chainCast = require("src.game.combat").chain_casting.capture(unit),
		targetOnly = target,
		hitTargets = {}
	}

	bf.projectiles = bf.projectiles or {}
	bf.projectiles[#bf.projectiles + 1] = v18

	return v18
end

function M.startPostHitTravel(fx, a1)
	if not fx or fx.asset ~= s1 or fx.state == "dying" then
		return false
	end

	fx.state = "post_hit_travel"
	fx.visualOnly = true
	fx.targetOnly = nil
	fx.hitTargets = nil
	fx.spaceHunterGravityPostHitStartX = tonumber(fx.x) or 0
	fx.spaceHunterGravityPostHitStartY = tonumber(fx.y) or 0
	fx.spaceHunterGravityPostHitDistance = math.max(1, tonumber(a1) or s8)
	fx.life = math.max(tonumber(fx.life) or 0, 0.8)

	return true
end

function M.startGone(fx)
	if not fx or fx.asset ~= s1 or fx.state == "dying" then
		return false
	end

	fx.asset = s2
	fx.state = "dying"
	fx.frame = 1
	fx.animT = 0
	fx.animFrames = 4
	fx.vx, fx.vy = 0, 0
	fx.rot = 0
	fx.visualOnly = true
	fx.spaceHunterGravityGoneT = 0
	fx.life = math.max(tonumber(fx.life) or 0, 0.8)

	return true
end

function M.updatePostHitTravel(fx)
	if not fx or fx.asset ~= s1 or fx.state ~= "post_hit_travel" then
		return false
	end

	local v1 = (tonumber(fx.x) or 0) - (tonumber(fx.spaceHunterGravityPostHitStartX) or 0)
	local v2 = (tonumber(fx.y) or 0) - (tonumber(fx.spaceHunterGravityPostHitStartY) or 0)
	local v3 = math.max(1, tonumber(fx.spaceHunterGravityPostHitDistance) or s8)

	if v1 * v1 + v2 * v2 >= v3 * v3 then
		return M.startGone(fx)
	end

	return false
end

function M.updateGone(unit, a1, a2)
	if not unit or unit.asset ~= s2 or unit.state ~= "dying" then
		return false
	end

	unit.spaceHunterGravityGoneT = (tonumber(unit.spaceHunterGravityGoneT) or 0) + math.max(0, tonumber(a1) or 0)

	if math.max(0.01, tonumber(a2) or 0.1) * 4 <= unit.spaceHunterGravityGoneT then
		unit.alive = false

		return false
	end

	return true
end

M.constants = {
	FLIGHT_ASSET = s1,
	GONE_ASSET = s2,
	MARKER_FRAME = s6,
	SPEED = s7,
	POST_HIT_DISTANCE = s8
}

return M
