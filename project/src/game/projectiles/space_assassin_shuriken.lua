-- Submodule: src.game.projectiles.space_assassin_shuriken

local M = {}
local s1 = "SpaceAssassinShuriken"
local s2 = "SpaceAssassinShurikenGone"
local s3 = 120
local s4 = 18
local s5 = 123
local s6 = 168
local s7 = 232
local s8 = 8
local s9 = 26.5
local s10 = 21.5

local function fn1(a1)
	return math.floor((tonumber(a1) or 0) * 255 + 0.5)
end

local function fn2(unit)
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

local function fn3(unit, a1)
	local v1 = a1
	local v2 = a1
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

local function fn4(target)
	if target and target.colX and target.colY and target.colW and target.colH then
		return target.colX + target.colW * 0.5, target.colY + target.colH * 0.5
	end

	return tonumber(target and target.x) or 0, tonumber(target and target.y) or 0
end

local function fn5(a1, a2)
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

function M.findLaunchMarker(bf, unit, a1, scale)
	local assets = bf and bf.assets
	local units = assets and assets.units
	local kind = units and (units[unit and unit.skin or ""] or units[unit and unit.kind or ""] or units["Space Assassin"] or units["우주 암살자 (Space Assassin)"])
	local frameW = tonumber(kind and kind.frameW) or 32
	local frameH = tonumber(kind and kind.frameH) or 32
	local v1 = s9
	local v2 = s10
	local spaceAssassinShurikenMarker = kind and kind._spaceAssassinShurikenMarker

	if not spaceAssassinShurikenMarker then
		local attack2 = kind and kind.animations and kind.animations.attack2
		local attack3 = kind and kind.quads and kind.quads.attack2 and kind.quads.attack2[s8]

		if attack2 and kind.imageData and attack3 then
			local qx, qy = attack3:getViewport()
			local total = 0
			local total2 = 0
			local count = 0

			for i = 0, frameH - 1 do
				for j = 0, frameW - 1 do
					local pxR, pxG, pxB, pxA = kind.imageData:getPixel(qx + j, qy + i)

					if pxA and pxA > 0 and fn1(pxR) == s5 and fn1(pxG) == s6 and fn1(pxB) == s7 then
						total = total + j + 0.5
						total2 = total2 + i + 0.5
						count = count + 1
					end
				end
			end

			if count > 0 then
				v1 = total / count
				v2 = total2 / count
			end
		end

		if kind then
			kind._spaceAssassinShurikenMarker = {
				x = v1,
				y = v2
			}
		end
	else
		v1, v2 = spaceAssassinShurikenMarker.x, spaceAssassinShurikenMarker.y
	end

	local v3, v4 = fn3(unit, math.max(1, tonumber(scale) or 1))
	local v5 = (tonumber(a1) or tonumber(unit and unit.facing) or -1) < 0 and -1 or 1
	local v6 = math.floor((tonumber(unit and unit.x) or 0) + 0.5) + fn2(unit)
	local v7 = math.floor((tonumber(unit and unit.y) or 0) + 0.5)

	return v6 + (v1 - frameW * 0.5) * v3 * v5, v7 + (v2 - frameH * 0.5) * v4
end

function M.spawn(bf, unit, target)
	if not bf or not unit or not target or not target.alive or not not target.dying then
		return nil
	end

	local v1, v2 = fn4(target)
	local v3 = v1 >= (tonumber(unit.x) or 0) and 1 or -1
	local allySize32 = tonumber(bf.ui and bf.ui.battle and bf.ui.battle.allySize32) or 32
	local scale = math.max(1, math.floor(allySize32 / 32 + 0.5))

	unit.facing = v3

	local v4, v5 = M.findLaunchMarker(bf, unit, v3, scale)
	local v6 = v1 - v4
	local v7 = v2 - v5
	local dist = math.sqrt(v6 * v6 + v7 * v7)

	if dist <= 1e-05 then
		return nil
	end

	local v8 = v6 / dist
	local v9 = v7 / dist
	local projectiles = bf.assets and bf.assets.projectiles
	local v10 = projectiles and projectiles[s1]
	local bounds = v10 and v10.bounds and v10.bounds[1]
	local v11 = (tonumber(bounds and bounds.w) or tonumber(v10 and v10.frameW) or 32) * scale * 0.5
	local v12 = v4 + v8 * v11
	local v13 = v5 + v9 * v11
	local spaceAssassinShurikenSpeed = math.max(1, tonumber(unit.spaceAssassinShurikenSpeed) or s3)
	local dmg = math.max(1, math.floor((tonumber(unit.dmg) or 0) * (tonumber(unit.spaceAssassinShurikenDmgMul) or 0.7) + 0.5))
	local v14 = {
		alive = true,
		frame = 1,
		animT = 0,
		side = "enemy",
		life = 2.5,
		state = "flight",
		battleSkillDamage = true,
		spaceAssassinShuriken = true,
		kind = "projectile",
		animFrames = 4,
		asset = s1,
		x = v12,
		y = v13,
		startX = v12,
		startY = v13,
		vx = v8 * spaceAssassinShurikenSpeed,
		vy = v9 * spaceAssassinShurikenSpeed,
		dirX = v8,
		dirY = v9,
		rot = fn5(v8, v9),
		dmg = dmg,
		scale = scale,
		owner = unit,
		awakeningCast = unit._awakening and unit._awakening.cast,
		chainCast = require("src.game.combat").chain_casting.capture(unit),
		targetOnly = target,
		hitTargets = {}
	}

	bf.projectiles = bf.projectiles or {}
	bf.projectiles[#bf.projectiles + 1] = v14

	return v14
end

function M.startPostHitTravel(fx, a1)
	if not fx or fx.asset ~= s1 or fx.state == "dying" then
		return false
	end

	fx.state = "post_hit_travel"
	fx.visualOnly = true
	fx.targetOnly = nil
	fx.hitTargets = nil
	fx.spaceAssassinPostHitStartX = tonumber(fx.x) or 0
	fx.spaceAssassinPostHitStartY = tonumber(fx.y) or 0
	fx.spaceAssassinPostHitDistance = math.max(1, tonumber(a1) or s4)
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
	fx.spaceAssassinGoneT = 0
	fx.life = math.max(tonumber(fx.life) or 0, 0.8)

	return true
end

function M.updatePostHitTravel(fx)
	if not fx or fx.asset ~= s1 or fx.state ~= "post_hit_travel" then
		return false
	end

	local v1 = (tonumber(fx.x) or 0) - (tonumber(fx.spaceAssassinPostHitStartX) or 0)
	local v2 = (tonumber(fx.y) or 0) - (tonumber(fx.spaceAssassinPostHitStartY) or 0)
	local spaceAssassinPostHitDistance = math.max(1, tonumber(fx.spaceAssassinPostHitDistance) or s4)

	if v1 * v1 + v2 * v2 >= spaceAssassinPostHitDistance * spaceAssassinPostHitDistance then
		return M.startGone(fx)
	end

	return false
end

function M.updateGone(unit, a1, a2)
	if not unit or unit.asset ~= s2 or unit.state ~= "dying" then
		return false
	end

	unit.spaceAssassinGoneT = (tonumber(unit.spaceAssassinGoneT) or 0) + math.max(0, tonumber(a1) or 0)

	if math.max(0.01, tonumber(a2) or 0.08) * 4 <= unit.spaceAssassinGoneT then
		unit.alive = false

		return false
	end

	return true
end

M.constants = {
	FLIGHT_ASSET = s1,
	GONE_ASSET = s2,
	SPEED = s3,
	POST_HIT_DISTANCE = s4,
	MARKER_R = s5,
	MARKER_G = s6,
	MARKER_B = s7,
	MARKER_FRAME = s8
}

return M
