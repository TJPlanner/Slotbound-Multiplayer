-- Submodule: src.game.projectiles.space_wizard_projectile

local M = {}
local s1 = "SpaceWizardProjectile"
local s2 = "SpaceWizardProjectileGone"
local s3 = 139
local s4 = 17
local s5 = 1
local s6 = 7
local s7 = 8

local function fn1(a1)
	return math.floor((tonumber(a1) or 0) * 255 + 0.5)
end

local function fn2(a1)
	if a1 and a1._bodyColX and a1._bodyColY and a1._bodyColW and a1._bodyColH then
		return a1._bodyColX + a1._bodyColW * 0.5, a1._bodyColY + a1._bodyColH * 0.5
	end

	if a1 and a1.colX and a1.colY and a1.colW and a1.colH then
		return a1.colX + a1.colW * 0.5, a1.colY + a1.colH * 0.5
	end

	return tonumber(a1 and a1.x) or 0, tonumber(a1 and a1.y) or 0
end

local function fn3(unit)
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

local function fn4(unit, a1)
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

function M.matches(unit)
	if not unit then
		return false
	end

	return unit.kind == "Space Wizard" or unit.kind == "우주 마법사" or unit.kind == "우주 마법사 (Space Wizard)" or unit.skin == "Space Wizard" or unit.skin == "우주 마법사" or unit.skin == "우주 마법사 (Space Wizard)"
end

function M.findAttackMarker(self)
	local spaceWizardProjectileMarker = self and self._spaceWizardProjectileMarker

	if spaceWizardProjectileMarker then
		return spaceWizardProjectileMarker.x, spaceWizardProjectileMarker.y, spaceWizardProjectileMarker.count
	end

	local frameW = tonumber(self and self.frameW) or 32
	local frameH = tonumber(self and self.frameH) or 32
	local attack = self and self.animations and self.animations.attack
	local imageData = self and self.imageData

	if not attack or not imageData then
		return nil
	end

	local v1 = (s6 - 1) * frameW
	local v2 = tonumber(attack.y) or (math.max(1, tonumber(attack.row) or 1) - 1) * frameH
	local imgW, imgH = imageData:getDimensions()

	if v1 < 0 or v2 < 0 or imgW < v1 + frameW or imgH < v2 + frameH then
		return nil
	end

	local total = 0
	local total2 = 0
	local count = 0

	for i = 0, frameH - 1 do
		for j = 0, frameW - 1 do
			local pxR, pxG, pxB, pxA = imageData:getPixel(v1 + j, v2 + i)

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

	local v3 = {
		x = total / count,
		y = total2 / count,
		count = count
	}

	self._spaceWizardProjectileMarker = v3

	return v3.x, v3.y, v3.count
end

function M.getProjectileLaunch(unit, a1, a2, a3, a4)
	local v1, v2, v3 = M.findAttackMarker(a1)

	if not v1 then
		return nil
	end

	local frameW = tonumber(a1 and a1.frameW) or 32
	local frameH = tonumber(a1 and a1.frameH) or 32
	local v4 = math.max(1, math.floor((tonumber(a2) or 32) / 32 + 0.5))
	local v5, v6 = fn4(unit, v4)
	local v7 = (tonumber(unit and unit.facing) or -1) < 0 and -1 or 1
	local v8 = math.floor((tonumber(unit and unit.x) or 0) + 0.5) + fn3(unit)
	local v9 = math.floor((tonumber(unit and unit.y) or 0) + 0.5)
	local v10 = v8 + (v1 - frameW * 0.5) * v5 * v7
	local v11 = v9 + (v2 - frameH * 0.5) * v6
	local v12, v13 = fn2(a3)
	local v14 = v12 - v10
	local v15 = v13 - v11
	local dist = math.sqrt(v14 * v14 + v15 * v15)

	if dist <= 1e-05 then
		return nil
	end

	local v16 = v14 / dist
	local v17 = v15 / dist
	local bounds = a4 and a4.bounds and a4.bounds[1]
	local v18 = (tonumber(bounds and bounds.w) or tonumber(a4 and a4.frameW) or 32) * v4 * 0.5

	return v10 + v16 * v18, v11 + v17 * v18, v12, v13, v4, v3, v10, v11
end

function M.startPostHitTravel(fx, a1)
	if not fx or fx.asset ~= s1 or fx.state == "dying" then
		return false
	end

	fx.state = "post_hit_travel"
	fx.visualOnly = true
	fx.targetOnly = nil
	fx.hitTargets = nil
	fx.spaceWizardPostHitStartX = tonumber(fx.x) or 0
	fx.spaceWizardPostHitStartY = tonumber(fx.y) or 0
	fx.spaceWizardPostHitDistance = math.max(1, tonumber(a1) or s7)
	fx.life = math.max(tonumber(fx.life) or 0, 0.9)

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
	fx.spaceWizardGoneT = 0
	fx.life = math.max(tonumber(fx.life) or 0, 0.9)

	return true
end

function M.updatePostHitTravel(fx)
	if not fx or fx.asset ~= s1 or fx.state ~= "post_hit_travel" then
		return false
	end

	local v1 = (tonumber(fx.x) or 0) - (tonumber(fx.spaceWizardPostHitStartX) or 0)
	local v2 = (tonumber(fx.y) or 0) - (tonumber(fx.spaceWizardPostHitStartY) or 0)
	local spaceWizardPostHitDistance = math.max(1, tonumber(fx.spaceWizardPostHitDistance) or s7)

	if v1 * v1 + v2 * v2 >= spaceWizardPostHitDistance * spaceWizardPostHitDistance then
		return M.startGone(fx)
	end

	return false
end

function M.updateGone(unit, a1, a2)
	if not unit or unit.asset ~= s2 or unit.state ~= "dying" then
		return false
	end

	unit.spaceWizardGoneT = (tonumber(unit.spaceWizardGoneT) or 0) + math.max(0, tonumber(a1) or 0)

	if math.max(0.01, tonumber(a2) or 0.11) * 4 <= unit.spaceWizardGoneT then
		unit.alive = false

		return false
	end

	return true
end

M.constants = {
	FLIGHT_ASSET = s1,
	GONE_ASSET = s2,
	ATTACK_FRAME = s6,
	POST_HIT_DISTANCE = s7
}

return M
