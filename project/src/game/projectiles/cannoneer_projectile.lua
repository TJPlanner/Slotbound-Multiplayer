-- Submodule: src.game.projectiles.cannoneer_projectile

local gunslinger_bullet = require("src.game.projectiles.gunslinger_bullet")

local M = {
	geometry = function(a1, a2)
		local frame = a2 and a2.bounds and a2.bounds[a1.frame or 1]

		if not frame then
			return false
		end

		local scale = a1.scale or 1
		local v1 = math.abs(math.cos(a1.rot or 0))
		local v2 = math.abs(math.sin(a1.rot or 0))
		local v3 = (v1 * frame.w + v2 * frame.h) * scale
		local v4 = (v2 * frame.w + v1 * frame.h) * scale
		local v5 = a1.x
		local v6 = a1.y

		a1.colX, a1.colY, a1.colW, a1.colH = v5 - v3 / 2, v6 - v4 / 2, v3, v4

		return true
	end
}

function M.hitsOpaque(self, a1, unit, a2)
	if not a1 or not a1.imageData or not unit or not unit.colX or not unit.colY or not unit.colW or not (unit.colW > 0) or not unit.colH or not (unit.colH > 0) or not a2 or not a2.imageData or not a2.quads or not a2.bounds then
		return false
	end

	local name = unit.anim and unit.anim.name or "idle"

	if not a2.quads[name] or not a2.bounds[name] then
		name = "idle"
	end

	local quads = a2.quads[name]
	local bounds = a2.bounds[name]
	local frame = math.max(1, math.min(unit.anim and unit.anim.frame or 1, quads and #quads or 1))
	local v1 = quads and quads[frame]
	local v2 = bounds and bounds[frame]
	local frame2 = a1.quads and a1.quads[self.frame or 1]
	local frame3 = a1.bounds and a1.bounds[self.frame or 1]

	if not v1 or not v2 or not (v2.w > 0) or not (v2.h > 0) or not frame2 or not frame3 or not M.geometry(self, a1) then
		return false
	end

	local qx, qy = frame2:getViewport()
	local qx2, qy2 = v1:getViewport()
	local v3 = frame3.x + frame3.w / 2
	local v4 = frame3.y + frame3.h / 2
	local v5 = unit.colW / v2.w
	local v6 = unit.colH / v2.h
	local scale = math.max(0.0001, self.scale or 1)
	local cosA = math.cos(self.rot or 0)
	local sinA = math.sin(self.rot or 0)
	local v7 = self.x
	local v8 = self.y

	for i = math.floor(math.max(self.colY, unit.colY)), math.ceil(math.min(self.colY + self.colH, unit.colY + unit.colH)) - 1 do
		for j = math.floor(math.max(self.colX, unit.colX)), math.ceil(math.min(self.colX + self.colW, unit.colX + unit.colW)) - 1 do
			local v9 = j + 0.5 - v7
			local v10 = i + 0.5 - v8
			local v11 = (cosA * v9 + sinA * v10) / scale
			local v12 = (-sinA * v9 + cosA * v10) / scale

			if self.flipX then
				v11 = -v11
			end

			if self.flipY then
				v12 = -v12
			end

			local v13, v14 = math.floor(v3 + v11), math.floor(v4 + v12)
			local colX = math.floor((j + 0.5 - unit.colX) / v5)
			local colY = math.floor((i + 0.5 - unit.colY) / v6)

			if v13 >= frame3.x and v13 < frame3.x + frame3.w and v14 >= frame3.y and v14 < frame3.y + frame3.h and colX >= 0 and colX < v2.w and colY >= 0 and colY < v2.h then
				if (unit.facing or 1) < 0 then
					colX = v2.w - 1 - colX
				end

				local pxR, pxG, pxB, pxA = a1.imageData:getPixel(qx + v13, qy + v14)
				local pxR2, pxG2, pxB2, pxA2 = a2.imageData:getPixel(qx2 + v2.x + colX, qy2 + v2.y + colY)

				if pxA > 0 and pxA2 > 0 then
					return true, j + 0.5, i + 0.5
				end
			end
		end
	end

	return false
end

function M.move(fx, a1)
	fx._cannoneerPrevX, fx._cannoneerPrevY = fx.x, fx.y

	if fx.state == "dying" then
		return
	end

	local v1 = (fx.vx or 0) * a1
	local v2 = (fx.vy or 0) * a1

	if fx.state == "post_hit_travel" then
		local dist = math.sqrt(v1 * v1 + v2 * v2)
		local cannoneerRemaining = fx._cannoneerRemaining or 0

		if cannoneerRemaining <= dist and dist > 0 then
			v1, v2 = v1 * cannoneerRemaining / dist, v2 * cannoneerRemaining / dist
			fx.x, fx.y = fx.x + v1, fx.y + v2

			local v3 = fx.asset == "ArcanistProjectile"
			local v4 = fx.asset == "FlamecallerProjectile"
			local v5 = fx.asset == "BoneMageProjectile"
			local v6 = fx.asset == "AbyssMageProjectile"
			local v7 = fx.asset == "ArchmageProjectile"
			local v8 = fx.asset == "WarlockProjectile"
			local v9 = fx.asset == "ForbiddenMageProjectile"
			local v10 = fx.asset == "DivinerProjectile"
			local v11 = fx.asset == "LichProjectile"
			local v12 = fx.asset == "LichLordProjectile"
			local v13 = fx.asset == "OracleProjectile"

			fx.asset, fx.state = v13 and "OracleProjectileGone" or v10 and "DivinerProjectileGone" or v11 and "LichProjectileGone" or v12 and "LichLordProjectileGone" or v9 and "ForbiddenMageProjectileGone" or v8 and "WarlockProjectileGone" or v7 and "ArchmageProjectileGone" or v3 and "ArcanistProjectile" or v6 and "AbyssMageProjectileGone" or v5 and "BoneMageProjectileGone" or v4 and "FlamecallerProjectileGone" or "CannoneerProjectileGone", "dying"
			fx.frame, fx.animT, fx.animFrames = v3 and 3 or 1, 0, (v10 or v11 or v12) and 4 or (v7 or v9 or v13) and 3 or (v5 or v6 or v8) and 2 or v4 and 4 or 5
			fx.vx, fx.vy = 0, 0
			fx._cannoneerGoneStarted = true

			return
		end

		fx._cannoneerRemaining = cannoneerRemaining - dist
	end

	fx.x, fx.y = fx.x + v1, fx.y + v2
end

function M.animate(unit, a1, a2)
	if unit._cannoneerGoneStarted then
		unit._cannoneerGoneStarted = nil

		return
	end

	local speed = a2 and a2.speed or 0.08
	local v1 = unit.asset == "ArcanistProjectile"
	local v2 = v1 and unit.state == "dying" and 3 or 1
	local v3 = unit.state == "dying" and (v1 and 3 or unit.asset == "BoneMageProjectileGone" and 2 or unit.asset == "FlamecallerProjectileGone" and 4 or 5) or (v1 or unit.asset == "CrystalMageProjectile" or unit.asset == "UndineProjectile") and 2 or 4

	if unit.asset == "AbyssMageProjectile" then
		v3 = 3
	elseif unit.asset == "AbyssMageProjectileGone" then
		v3 = 2
	elseif unit.asset == "ArchmageProjectileGone" or unit.asset == "ForbiddenMageProjectileGone" or unit.asset == "OracleProjectileGone" then
		v3 = 3
	end

	if unit.asset == "DarkMageProjectile" then
		v3 = 2
	end

	if unit.asset == "DivinerProjectileGone" or unit.asset == "LichProjectileGone" or unit.asset == "LichLordProjectileGone" then
		v3 = 4
	end

	if unit.asset == "WarlockProjectile" or unit.asset == "WarlockProjectileGone" then
		v3 = a2 and a2.frames or unit.animFrames or 2
	end

	unit.animT = (unit.animT or 0) + a1

	local animT = math.floor((unit.animT + 1e-09) / speed) + 1

	if unit.state == "dying" then
		unit.frame = v2 + math.min(animT, v3) - 1

		if v3 < animT then
			unit.alive = false
		end
	else
		unit.frame = (animT - 1) % v3 + 1
	end
end

function M.startPostHit(fx)
	fx.state, fx.visualOnly = "post_hit_travel", true
	fx._cannoneerRemaining = ((fx.asset == "BoneMageProjectile" or fx.asset == "AbyssMageProjectile" or fx.asset == "WarlockProjectile" or fx.asset == "ForbiddenMageProjectile" or fx.asset == "DivinerProjectile" or fx.asset == "LichProjectile" or fx.asset == "LichLordProjectile" or fx.asset == "OracleProjectile") and 8 or fx.asset == "FlamecallerProjectile" and gunslinger_bullet.isSalamander(fx.owner) and 6 or 4) * (fx.boltFusionBase or fx.scale or 1)
	fx.life = math.max(fx.life or 0, 0.6 + fx._cannoneerRemaining / 250)
end

function M.sweepHit(a1, a2, a3, a4, fn, fn2)
	if not M.geometry(a2, a3) then
		return nil
	end

	local v1 = a2.x
	local v2 = a2.y
	local cannoneerPrevX = a2._cannoneerPrevX or v1
	local cannoneerPrevY = a2._cannoneerPrevY or v2
	local v3 = v1 - cannoneerPrevX
	local v4 = v2 - cannoneerPrevY
	local list = {}
	local v5 = a2.colW / 2 + 1
	local v6 = a2.colH / 2 + 1

	for i, item in ipairs(a4 or {}) do
		if fn(item, a2.owner, a1) and (not a2.targetOnly or a2.targetOnly == item) and (not a2.hitTargets or not a2.hitTargets[item]) and item.colX and item.colY and item.colW and item.colH and item.colX + item.colW >= math.min(cannoneerPrevX, v1) - v5 and item.colX <= math.max(cannoneerPrevX, v1) + v5 and item.colY + item.colH >= math.min(cannoneerPrevY, v2) - v6 and item.colY <= math.max(cannoneerPrevY, v2) + v6 then
			list[#list + 1] = item
		end
	end

	if #list == 0 then
		return nil
	end

	local v7 = math.max(1, math.ceil(math.sqrt(v3 * v3 + v4 * v4) / 0.5))

	for j = 0, v7 do
		a2.x, a2.y = cannoneerPrevX + v3 * j / v7, cannoneerPrevY + v4 * j / v7

		M.geometry(a2, a3)

		for k, item2 in ipairs(list) do
			if fn2(a2, a3, item2) then
				return item2
			end
		end
	end

	a2.x, a2.y = v1, v2

	M.geometry(a2, a3)

	return nil
end

return M
