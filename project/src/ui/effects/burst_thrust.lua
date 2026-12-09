-- Submodule: src.ui.effects.burst_thrust

local M = {
	anchor = function(a1, a2, a3, a4, a5, a6, a7, a8, a9)
		if not a1 or not a1.imageData or not a2 then
			return
		end

		local qx, qy, qw, qh = a2:getViewport()
		local burstThrustMarkers = a1._burstThrustMarkers

		if not burstThrustMarkers then
			burstThrustMarkers = {}
			a1._burstThrustMarkers = burstThrustMarkers
		end

		local v1 = qx .. ":" .. qy
		local burstThrustMarker = burstThrustMarkers[v1]

		if burstThrustMarker == nil then
			local v2 = 0
			local v3 = 0
			local v4 = 0

			for i = 0, qh - 1 do
				for j = 0, qw - 1 do
					local pxR, pxG, pxB, pxA = a1.imageData:getPixel(qx + j, qy + i)

					if pxA > 0 and math.floor(pxR * 255 + 0.5) == 249 and math.floor(pxG * 255 + 0.5) == 249 and math.floor(pxB * 255 + 0.5) == 249 then
						v2, v3, v4 = v2 + j, v3 + i, v4 + 1
					end
				end
			end

			burstThrustMarker = v4 > 0 and {
				x = v2 / v4 + 0.5,
				y = v3 / v4 + 0.5
			} or false
			burstThrustMarkers[v1] = burstThrustMarker
		end

		if not burstThrustMarker then
			return
		end

		local v5 = (burstThrustMarker.x - (a8 or 0)) * (a6 or 1)
		local v6 = (burstThrustMarker.y - (a9 or 0)) * (a7 or 1)
		local cosA = math.cos(a5 or 0)
		local sinA = math.sin(a5 or 0)

		return a3 + v5 * cosA - v6 * sinA, a4 + v5 * sinA + v6 * cosA
	end,
	airflow = function(unit, a1, a2, a3, a4)
		local burstCast = unit.skill.burstCast
		local tipMotion = burstCast.tipMotion

		if not tipMotion or a3 < tipMotion.clock then
			tipMotion = {
				vx = 0,
				vy = 0,
				x = a1,
				y = a2,
				clock = a3
			}
			burstCast.tipMotion = tipMotion
		end

		local v1 = a3 - tipMotion.clock

		if v1 > 0 then
			local v2 = 1 / math.max(0.001, a4 or 1)
			local v3 = (a1 - tipMotion.x) * v2 / v1
			local v4 = (a2 - tipMotion.y) * v2 / v1
			local dist = math.sqrt(v3 * v3 + v4 * v4)

			if dist > 180 then
				v3, v4 = v3 * 180 / dist, v4 * 180 / dist
			end

			local v5 = 1 - math.exp(-v1 / 0.045)

			tipMotion.vx = tipMotion.vx + (v3 - tipMotion.vx) * v5
			tipMotion.vy = tipMotion.vy + (v4 - tipMotion.vy) * v5
			tipMotion.x, tipMotion.y, tipMotion.clock = a1, a2, a3
		end

		local v6 = -tipMotion.vx * 0.075
		local v7 = -tipMotion.vy * 0.075 - 4
		local dist2 = math.sqrt(v6 * v6 + v7 * v7)

		return math.atan2(v7, v6), math.min(14, dist2)
	end
}
local s1

local function fn1()
	if s1 then
		return s1
	end

	if not love.graphics then
		return nil
	end

	local v1 = 48
	local imgData = love.image.newImageData(v1, v1)

	for i = 0, v1 - 1 do
		local v2 = (i + 0.5) / v1 * 2 - 1

		for j = 0, v1 - 1 do
			local v3 = (j + 0.5) / v1 * 2 - 1
			local distSq = v3 * v3 + v2 * v2
			local v4 = 0

			if distSq < 1 then
				v4 = math.max(0, math.exp(-distSq * 3.6) - 0.02) / 0.98
			end

			imgData:setPixel(j, i, 1, 1, 1, v4)
		end
	end

	s1 = love.graphics.newImage(imgData)

	s1:setFilter("linear", "linear")
	imgData:release()

	return s1
end

function M.draw(unit, a1, a2, a3, a4, a5, a6, a7, a8, a9)
	if not unit.alive or unit.dying or not unit.anim or unit.anim.name ~= "attack2" or not unit.skill or not unit.skill.burstCast then
		return
	end

	local lg = love.graphics

	if not lg then
		return
	end

	local burstCast = unit.skill.burstCast
	local frame = unit.anim.frame or 1
	local v1 = math.abs(a6 or 1)
	local v2 = (unit._attackFacing or unit.facing or 1) < 0 and -1 or 1
	local v3, v4 = M.anchor(a1, a2, a3, a4, a5, a6, a7, a8, a9)

	if v3 then
		burstCast.lastTipX = v3
		burstCast.lastTipY = v4
		burstCast.lastFacing = v2
	end

	local presentationTime = require("src.game.unit_abilities").burst_thrust.presentationTime(unit)

	if (frame >= 4 or burstCast.fired) and not burstCast.burstOriginX then
		burstCast.burstOriginX = v3 or burstCast.lastTipX
		burstCast.burstOriginY = v4 or burstCast.lastTipY
		burstCast.burstClock = presentationTime
		burstCast.burstFacing = burstCast.lastFacing or v2
	end

	if not v3 and not burstCast.burstOriginX then
		return
	end

	local v5 = fn1()

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("add", "alphamultiply")

	if frame < 4 and v3 then
		local v6 = math.min(1, presentationTime / 0.3)
		local v7, v8 = M.airflow(unit, v3, v4, presentationTime, v1)

		if v8 > 0.5 then
			local v9 = (4 + v8 * 0.9) * v1
			local cosA = math.cos(v7)
			local sinA = math.sin(v7)
			local v10 = v3 + cosA * v9
			local v11 = v4 + sinA * v9

			lg.setColor(1, 0.45, 0.08, 0.4 * v6)
			lg.line(v3, v4, v10, v11)
			lg.setColor(1, 0.88, 0.3, 0.65 * v6)
			lg.line(v3, v4, v3 + cosA * (v9 * 0.6), v4 + sinA * (v9 * 0.6))
		end

		for i = 1, 5 do
			local v12 = (presentationTime * 3.2 + i * 0.2) % 1
			local v13 = 12 * (1 - v12)^1.4 * v1
			local v14 = i * 2.39996 + v12 * 4.2
			local v15 = v3 + math.cos(v14) * v13
			local v16 = v4 + math.sin(v14) * v13
			local sinA2 = math.sin(v12 * math.pi) * v6 * 0.85

			lg.setColor(1, 0.8 + v12 * 0.18, 0.22, sinA2)
			lg.rectangle("fill", math.floor(v15 - 0.5), math.floor(v16 - 0.5), 1.5, 1.5)
		end

		local v17 = (3.5 + v6 * 3) * v1

		lg.setColor(1, 0.4, 0.06, 0.45 * v6)
		lg.draw(v5, v3, v4, 0, v17 * 2.2 / 24, v17 * 2.2 / 24, 24, 24)
		lg.setColor(1, 0.88, 0.28, 0.8 * v6)
		lg.draw(v5, v3, v4, 0, v17 * 1.1 / 24, v17 * 1.1 / 24, 24, 24)
		lg.setColor(1, 1, 0.95, 0.95 * v6)
		lg.circle("fill", v3, v4, math.max(1, 1.2 * v1))

		if frame == 3 then
			local v18 = math.max(0, math.min(1, (unit.anim.t or 0) / 0.32))
			local v19 = 1 + 0.3 * math.sin(presentationTime * 38)
			local v20 = (12 + 8 * v18) * v19 * v1
			local v21 = (6 + 4 * v18) * v19 * v1

			lg.setColor(1, 0.75, 0.18, 0.7)
			lg.line(v3 - v20, v4, v3 + v20, v4)
			lg.line(v3, v4 - v21, v3, v4 + v21)
			lg.setColor(1, 1, 0.95, 0.95)
			lg.line(v3 - v20 * 0.6, v4, v3 + v20 * 0.6, v4)
			lg.line(v3, v4 - v21 * 0.6, v3, v4 + v21 * 0.6)

			local v22 = 0.55 + 0.45 * math.sin(presentationTime * 24)

			lg.setColor(1, 0.85, 0.3, v22 * 0.75)
			lg.ellipse("line", v3, v4, 5 * v1, 2.2 * v1)
		end
	end

	if burstCast.burstOriginX then
		local v23 = math.max(0, presentationTime - (burstCast.burstClock or presentationTime)) / 0.22

		if v23 < 1 then
			local burstOriginX = burstCast.burstOriginX
			local burstOriginY = burstCast.burstOriginY
			local burstFacing = burstCast.burstFacing or v2
			local v24 = (1 - v23)^1.4

			if v23 < 0.28 then
				local v25 = 1 - v23 / 0.28
				local v26 = 5 * v1 * v25

				lg.setColor(1, 0.45, 0.08, v25 * v24 * 0.75)
				lg.draw(v5, burstOriginX, burstOriginY, 0, v26 * 1.6 / 24, v26 * 1.6 / 24, 24, 24)
				lg.setColor(1, 1, 0.95, v25 * v24 * 0.95)
				lg.draw(v5, burstOriginX, burstOriginY, 0, v26 * 0.7 / 24, v26 * 0.7 / 24, 24, 24)
			end

			local v27 = (7 + v23^0.5 * 17) * v1
			local v28 = burstOriginX + burstFacing * v27
			local v29 = v28 - burstFacing * (4 * v1)
			local v30 = 1.5 * v1

			lg.setColor(1, 0.92, 0.36, v24 * 0.8)
			lg.polygon("fill", v28, burstOriginY, v29, burstOriginY - v30, v29 + burstFacing * (1 * v1), burstOriginY, v29, burstOriginY + v30)
			lg.setColor(1, 1, 0.95, v24 * 0.95)
			lg.line(burstOriginX, burstOriginY, v28, burstOriginY)
			lg.setColor(1, 0.82, 0.25, v24 * 0.55)
			lg.line(burstOriginX, burstOriginY - 0.6 * v1, burstOriginX + burstFacing * (v27 * 0.85), burstOriginY - 0.6 * v1)
			lg.line(burstOriginX, burstOriginY + 0.6 * v1, burstOriginX + burstFacing * (v27 * 0.85), burstOriginY + 0.6 * v1)

			local v31 = math.min(1, v23 * 1.35)
			local v32 = burstOriginX + burstFacing * (v31^0.6 * 11 * v1)
			local v33 = (1.8 + v31^0.55 * 4.8) * v1
			local v34 = (0.9 + v31^0.55 * 1.8) * v1
			local sinA3 = math.sin(v31 * math.pi) * v24 * 0.75

			lg.setColor(1, 0.88, 0.35, sinA3)
			lg.ellipse("line", v32, burstOriginY, v34, v33)

			for j = 1, 4 do
				local v35 = (j - 2.5) * 0.18
				local v36 = 0.8 + j % 3 * 0.15
				local v37 = v23^0.5 * 18 * v36 * v1
				local v38 = burstOriginX + burstFacing * math.cos(v35) * v37
				local v39 = burstOriginY + math.sin(v35) * v37
				local v40 = math.max(1, math.floor(2.5 * (1 - v23))) * v1
				local v41 = v24 * (1 - v23 * 0.5)

				lg.setColor(1, 0.5, 0.1, v41 * 0.6)
				lg.line(v38, v39, v38 - burstFacing * math.cos(v35) * v40, v39 - math.sin(v35) * v40)
				lg.setColor(1, 0.95, 0.6, v41 * 0.9)
				lg.rectangle("fill", math.floor(v38), math.floor(v39), 1, 1)
			end
		end
	end

	lg.pop()
end

return M
