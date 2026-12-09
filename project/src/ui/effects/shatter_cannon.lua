-- Submodule: src.ui.effects.shatter_cannon

local M = {}

local function fn1(unit)
	return require("src.game.unit_abilities").suppressive_round.shatterPresentation(unit)
end

function M.offset(unit, a1)
	local v1, v2, v3 = fn1(unit)

	a1 = math.abs(a1 or 1)

	if v1 == "charge" then
		return math.sin(v2 * math.pi * 24) * (0.25 + v3 * 0.8) * a1
	elseif v1 == "recoil" and v2 < 0.38 then
		local v4

		if not (v2 < 0.045) then
			v4 = (1 - (v2 - 0.045) / 0.335)^2
		else
			v4 = 1 - (1 - v2 / 0.045)^2
		end

		return -((unit._attackFacing or unit.facing or 1) < 0 and -1 or 1) * 3.5 * v4 * a1
	end

	return 0
end

function M.chargeAnchor(self, a1, a2, a3, a4, a5, a6, a7, a8)
	if not self or not self.imageData or not a1 then
		return
	end

	local qx, qy, qw, qh = a1:getViewport()
	local v1 = qx .. ":" .. qy .. ":" .. qw .. ":" .. qh
	local shatterChargeMarkers = self._shatterChargeMarkers

	if not shatterChargeMarkers then
		shatterChargeMarkers = {}
		self._shatterChargeMarkers = shatterChargeMarkers
	end

	local shatterChargeMarker = shatterChargeMarkers[v1]

	if shatterChargeMarker == nil then
		local v2 = 0
		local v3 = 0
		local v4 = 0
		local imgW, imgH = self.imageData:getDimensions()

		if qx >= 0 and qy >= 0 and imgW >= qx + qw and imgH >= qy + qh then
			for i = 0, qh - 1 do
				for j = 0, qw - 1 do
					local pxR, pxG, pxB, pxA = self.imageData:getPixel(qx + j, qy + i)

					if pxA > 0 and math.floor(pxR * 255 + 0.5) == 40 and math.floor(pxG * 255 + 0.5) == 38 and math.floor(pxB * 255 + 0.5) == 37 then
						v2, v3, v4 = v2 + j, v3 + i, v4 + 1
					end
				end
			end
		end

		shatterChargeMarker = v4 > 0 and {
			x = v2 / v4 + 0.5,
			y = v3 / v4 + 0.5
		} or false
		shatterChargeMarkers[v1] = shatterChargeMarker
	end

	if not shatterChargeMarker then
		return
	end

	local v5 = (shatterChargeMarker.x - (a7 or 0)) * (a5 or 1)
	local v6 = (shatterChargeMarker.y - (a8 or 0)) * (a6 or 1)
	local cosA = math.cos(a4 or 0)
	local sinA = math.sin(a4 or 0)

	return a2 + v5 * cosA - v6 * sinA, a3 + v5 * sinA + v6 * cosA
end

local function fn2(a1)
	local sinA = math.sin(a1 * 12.9898 + 78.233) * 43758.5453

	return sinA - math.floor(sinA)
end

local s1

local function fn3()
	if s1 then
		return s1
	end

	local v1 = 64
	local imgData = love.image.newImageData(v1, v1)

	for i = 0, v1 - 1 do
		local v2 = (i + 0.5) / v1 * 2 - 1

		for j = 0, v1 - 1 do
			local v3 = (j + 0.5) / v1 * 2 - 1
			local distSq = v3 * v3 + v2 * v2
			local v4 = 0

			if distSq < 1 then
				v4 = math.max(0, math.exp(-distSq * 3.8) - 0.02) / 0.98
			end

			imgData:setPixel(j, i, 1, 1, 1, v4)
		end
	end

	s1 = love.graphics.newImage(imgData)

	s1:setFilter("linear", "linear")
	imgData:release()

	return s1
end

local function fn4(a1, a2)
	local lg = love.graphics
	local v1 = fn3()
	local v2 = a1^1.2
	local v3 = v2 * 12 / 32

	lg.setColor(1, 0.25, 0.04, v2 * 0.55)
	lg.draw(v1, -a2 * 5, 0, 0, v3 * 1.5, v3 * 0.8, 32, 32)
end

local function fn5(a1, a2)
	local lg = love.graphics
	local v1 = 8

	for i = 1, v1 do
		local v2 = (a2 * (2.2 + i % 3 * 0.5) + i * 0.125) % 1
		local v3 = 15 * (1 - v2)^1.5
		local v4 = i * 2.39996 + math.sin(v2 * math.pi) * 0.4
		local cosA = math.cos(v4) * v3
		local sinA = math.sin(v4) * v3
		local sinA2 = math.sin(v2 * math.pi) * a1 * 0.95

		if v3 > 0.5 then
			lg.setColor(1, 0.7 + v2 * 0.28, 0.18, sinA2)
			lg.rectangle("fill", math.floor(cosA - 0.5), math.floor(sinA - 0.5), 1.5, 1.5)
		end
	end
end

local function fn6(a1, a2)
	local lg = love.graphics
	local v1 = fn3()
	local v2 = a1^1.25 * 5.5

	if v2 <= 0.1 then
		return
	end

	local v3 = v2 * 2.2 / 32

	lg.setColor(1, 0.35, 0.05, a1 * 0.55)
	lg.draw(v1, 0, 0, 0, v3, v3, 32, 32)

	local v4 = v2 * 1.2 / 32

	lg.setColor(1, 0.85, 0.22, a1 * 0.85)
	lg.draw(v1, 0, 0, 0, v4, v4, 32, 32)

	local v5 = v2 * 0.45 / 32

	lg.setColor(1, 1, 0.95, math.min(1, a1 * 1.3))
	lg.draw(v1, 0, 0, 0, v5, v5, 32, 32)
end

local function fn7(a1)
	if a1 < 0.75 then
		return
	end

	local lg = love.graphics
	local v1 = fn3()
	local v2 = (a1 - 0.75) / 0.25
	local v3 = v2 * 8 / 32

	lg.setColor(1, 0.95, 0.75, v2 * 0.85)
	lg.draw(v1, 0, 0, 0, v3, v3, 32, 32)
end

function M.drawCharge(unit, a1, a2, a3, a4, a5, a6, a7, a8, a9)
	local v1, v2, v3 = fn1(unit)

	if v1 ~= "charge" then
		return
	end

	if not v3 or v3 <= 0.03 then
		return
	end

	local v4 = math.max(0, math.min(1, (v3 - 0.03) / 0.97))
	local px, py = M.chargeAnchor(a1, a2, a3, a4, a5, a6, a7, a8, a9)

	if not px then
		return
	end

	local v5 = (unit._attackFacing or unit.facing or 1) < 0 and -1 or 1
	local v6 = (math.abs(a6 or 1) + math.abs(a7 or 1)) * 0.5

	love.graphics.push("all")
	love.graphics.setShader()
	love.graphics.translate(px, py)
	love.graphics.scale(v6, v6)
	love.graphics.setBlendMode("add", "alphamultiply")
	fn4(v4, v5)
	fn5(v4, v2)
	fn6(v4, v2)
	fn7(v4)
	love.graphics.pop()
end

function M.drawProjectile(unit)
	if not unit or not unit.shatterCannon or unit.alive == false then
		return
	end

	local scale = math.max(0.01, math.abs(unit.scale or 1))
	local animT = unit.animT or 0
	local v1 = unit.state == "dying"
	local v2 = v1 and math.min(1, math.max(0, animT / 0.4)) or 0
	local v3 = (1 - v2)^1.4 * (unit.alpha or 1)

	if v3 <= 0 then
		return
	end

	local lg = love.graphics
	local v4 = fn3()

	lg.push("all")
	lg.setShader()
	lg.translate(unit.x, unit.y)
	lg.rotate(unit.rot or 0)
	lg.scale(scale)
	lg.setBlendMode("add", "alphamultiply")

	if not v1 then
		local v5 = math.sqrt(((unit.x or 0) - (unit.startX or unit.x or 0))^2 + ((unit.y or 0) - (unit.startY or unit.y or 0))^2) / scale
		local v6 = math.min(22, math.max(6, v5 * 0.65))

		lg.setColor(1, 0.42, 0.06, v3 * 0.32)
		lg.draw(v4, 0, 0, 0, 0.5, 0.4375, 32, 32)
		lg.setColor(1, 0.32, 0.04, v3 * 0.55)
		lg.draw(v4, -v6 * 0.42 - 2, 0, 0, v6 * 0.65 / 32, 0.28125, 32, 32)
		lg.setColor(1, 0.8, 0.15, v3 * 0.8)
		lg.draw(v4, -v6 * 0.28 - 1, 0, 0, v6 * 0.42 / 32, 0.15625, 32, 32)

		local v7 = math.floor(v6 * 0.8)

		if v7 >= 2 then
			for i = 0, v7 do
				local v8 = i / v7
				local v9 = math.max(1, math.floor((1 - v8) * 2.4 + 0.5))

				lg.setColor(1, 0.3, 0.04, v3 * (1 - v8 * 0.5) * 0.55)
				lg.rectangle("fill", -i - 3, -v9, 1, v9 * 2)

				if v8 < 0.65 then
					local v10 = math.max(1, math.floor((1 - v8 / 0.65) * 1.5 + 0.5))

					lg.setColor(1, 0.85, 0.22, v3 * 0.85 * (1 - v8 * 0.4))
					lg.rectangle("fill", -i - 3, -v10, 1, v10 * 2)
				end

				if v8 < 0.32 then
					lg.setColor(1, 1, 0.85, v3 * 0.95 * (1 - v8 / 0.32))
					lg.rectangle("fill", -i - 3, 0, 1, 1)
				end
			end
		end

		for j = 1, 3 do
			local v11 = (animT * 2.4 + j * 0.33) % 1
			local v12 = v6 * 0.5 + v11 * 16
			local sinA = math.sin(j * 4.2 + v11 * 8) * (1 + v11 * 2.8)
			local sinA2 = math.sin(v11 * math.pi) * v3 * 0.85

			if v12 < v5 then
				lg.setColor(1, 0.78, 0.2, sinA2)
				lg.rectangle("fill", math.floor(-v12), math.floor(sinA), 1.5, 1.5)
			end
		end
	else
		if v2 < 0.26 then
			local v13 = 1 - v2 / 0.26

			lg.setColor(1, 0.9, 0.4, v13 * v3 * 0.85)
			lg.draw(v4, 0, 0, 0, 0.3125, 0.3125, 32, 32)
			lg.setColor(1, 0.42, 0.05, v13 * v3 * 0.6)
			lg.draw(v4, 0, 0, 0, 0.5, 0.5, 32, 32)
		end

		local v14 = 8

		for k = 1, v14 do
			local v15 = k * (math.pi * 2 / v14) + 0.35 + math.sin(k * 2.5) * 0.22
			local v16 = 0.75 + k * 3 % 5 * 0.11
			local v17 = 2 + v2^0.65 * 22 * v16
			local cosA = math.cos(v15) * v17
			local sinA3 = math.sin(v15) * v17
			local v18 = v3 * (1 - v2 * 0.75)
			local v19 = math.max(1, math.floor(3 * (1 - v2)))

			lg.setColor(1, 0.35, 0.05, v18 * 0.65)
			lg.line(cosA, sinA3, cosA - math.cos(v15) * v19, sinA3 - math.sin(v15) * v19)
			lg.setColor(1, 0.85, 0.25, v18 * 0.9)
			lg.rectangle("fill", math.floor(cosA - 0.5), math.floor(sinA3 - 0.5), 1.5, 1.5)
			lg.setColor(1, 1, 0.85, v18 * 0.95)
			lg.rectangle("fill", math.floor(cosA), math.floor(sinA3), 1, 1)
		end
	end

	lg.pop()
end

return M
