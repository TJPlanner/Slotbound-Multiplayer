-- Submodule: src.game.projectiles.ferret_tamer_projectile

local M = {}
local s1 = 252
local s2 = 239
local s3 = 170

function M.getAnchor(unit, a1, a2)
	local frameW = tonumber(a1 and a1.frameW) or 32
	local frameH = tonumber(a1 and a1.frameH) or 32
	local attack = a1 and a1.animations and a1.animations.attack
	local imageData = a1 and a1.imageData
	local v1 = 24.5
	local v2 = 20.5
	local count = 0
	local ferretTamerProjectileAnchor = a1 and a1._ferretTamerProjectileAnchor

	if ferretTamerProjectileAnchor then
		v1, v2, count = ferretTamerProjectileAnchor.x, ferretTamerProjectileAnchor.y, ferretTamerProjectileAnchor.count or 0
	elseif imageData and attack then
		local v3 = (math.min(3, tonumber(attack.frames) or 3) - 1) * frameW
		local v4 = ((attack.row or 1) - 1) * frameH
		local imgW, imgH = imageData:getDimensions()
		local total = 0
		local total2 = 0

		if v3 >= 0 and v4 >= 0 and imgW >= v3 + frameW and imgH >= v4 + frameH then
			for i = 0, frameH - 1 do
				for j = 0, frameW - 1 do
					local pxR, pxG, pxB, pxA = imageData:getPixel(v3 + j, v4 + i)

					if pxA and pxA > 0.05 then
						local v5 = math.floor((pxR or 0) * 255 + 0.5)
						local v6 = math.floor((pxG or 0) * 255 + 0.5)
						local v7 = math.floor((pxB or 0) * 255 + 0.5)

						if v5 == s1 and v6 == s2 and v7 == s3 then
							total = total + j
							total2 = total2 + i
							count = count + 1
						end
					end
				end
			end
		end

		if count > 0 then
			v1 = total / count + 0.5
			v2 = total2 / count + 0.5
		end

		if a1 then
			a1._ferretTamerProjectileAnchor = {
				x = v1,
				y = v2,
				count = count
			}
		end
	end

	local v8 = tonumber(a2) or 32
	local v9 = v8 / math.max(1, frameW)
	local v10 = v8 / math.max(1, frameH)

	if ((unit and (unit._attackFacing or unit.facing) or 1) < 0 and -1 or 1) < 0 then
		v1 = frameW - v1
	end

	local v11 = (unit and unit.x or 0) - v8 * 0.5 + v1 * v9
	local v12 = (unit and unit.y or 0) - v8 * 0.5 + v2 * v10

	return v11, v12, count, v1, v2
end

function M.startPostHitTravel(fx, a1)
	if not fx or fx.asset ~= "FerretTamerProjectile" or fx.state == "dying" then
		return false
	end

	fx.state = "post_hit_travel"
	fx.visualOnly = true
	fx.pierce = nil
	fx.ferretPostHitStartX = tonumber(fx.x) or 0
	fx.ferretPostHitStartY = tonumber(fx.y) or 0
	fx.ferretPostHitDistance = math.max(1, tonumber(a1) or 18)
	fx.life = math.max(tonumber(fx.life) or 0, 0.8)

	return true
end

function M.updatePostHitTravel(fx)
	if not fx or fx.asset ~= "FerretTamerProjectile" or fx.state ~= "post_hit_travel" then
		return false
	end

	local v1 = (tonumber(fx.x) or 0) - (tonumber(fx.ferretPostHitStartX) or 0)
	local v2 = (tonumber(fx.y) or 0) - (tonumber(fx.ferretPostHitStartY) or 0)
	local ferretPostHitDistance = math.max(1, tonumber(fx.ferretPostHitDistance) or 18)

	if v1 * v1 + v2 * v2 >= ferretPostHitDistance * ferretPostHitDistance then
		return M.startVanish(fx)
	end

	return false
end

function M.startVanish(fx)
	if not fx or fx.asset ~= "FerretTamerProjectile" or fx.state == "dying" then
		return false
	end

	fx.asset = "FerretTamerProjectileVanish"
	fx.state = "dying"
	fx.frame = 1
	fx.animT = 0
	fx.vx, fx.vy = 0, 0
	fx.rot = 0
	fx.animFrames = 4
	fx.ferretVanishT = 0
	fx.visualOnly = true
	fx.life = math.max(tonumber(fx.life) or 0, 0.8)

	return true
end

function M.updateVanish(unit, a1, a2)
	if not unit or unit.asset ~= "FerretTamerProjectileVanish" or unit.state ~= "dying" then
		return false
	end

	unit.ferretVanishT = (unit.ferretVanishT or 0) + math.max(0, tonumber(a1) or 0)

	if math.max(0.01, tonumber(a2) or 0.1) * 4 <= unit.ferretVanishT then
		unit.alive = false

		return false
	end

	return true
end

return M
