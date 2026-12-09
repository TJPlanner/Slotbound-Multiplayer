-- Submodule: src.ui.effects.crushing_counter

local M = {
	markers = function(a1, a2)
		if not a1 or not a1.imageData or not a2 then
			return nil
		end

		local qx, qy, qw, qh = a2:getViewport()

		a1._crushingCounterMarkers = a1._crushingCounterMarkers or {}

		local v1 = qx .. ":" .. qy .. ":" .. qw .. ":" .. qh
		local crushingCounterMarkers = a1._crushingCounterMarkers[v1]

		if crushingCounterMarkers then
			return crushingCounterMarkers
		end

		local list = {}
		local list2 = {}
		local v2 = 0
		local v3 = 0
		local v4 = 0

		for i = 0, qh - 1 do
			for j = 0, qw - 1 do
				local pxR, pxG, pxB, pxA = a1.imageData:getPixel(qx + j, qy + i)
				local v5, v6, v7 = math.floor(pxR * 255 + 0.5), math.floor(pxG * 255 + 0.5), math.floor(pxB * 255 + 0.5)

				if pxA > 0 then
					if v5 == 247 and v6 == 247 and v7 == 247 then
						list[#list + 1] = {
							x = j,
							y = i
						}
					end

					local v8 = v5 == 222 and v6 == 226 and v7 == 233 or v5 == 151 and v6 == 156 and v7 == 168

					if v8 or v5 == 244 and v6 == 251 and v7 == 252 then
						list2[#list2 + 1] = {
							x = j,
							y = i
						}

						if v8 then
							v2, v3, v4 = v2 + j + 0.5, v3 + i + 0.5, v4 + 1
						end
					end
				end
			end
		end

		local v9 = {
			shield = list,
			spear = list2
		}

		if #list > 0 then
			local v10 = 0
			local v11 = 0
			local v12 = qw
			local v13 = qh
			local v14 = 0
			local v15 = 0

			for k, item in ipairs(list) do
				v10, v11 = v10 + item.x + 0.5, v11 + item.y + 0.5
				v12, v13, v14, v15 = math.min(v12, item.x), math.min(v13, item.y), math.max(v14, item.x), math.max(v15, item.y)
			end

			v9.shieldAnchor = {
				x = v10 / #list,
				y = v11 / #list,
				w = v14 - v12 + 1,
				h = v15 - v13 + 1
			}
		end

		if v4 > 0 then
			v9.spearAnchor = {
				x = v2 / v4,
				y = v3 / v4
			}
		end

		a1._crushingCounterMarkers[v1] = v9

		return v9
	end
}
local s1

local function fn1()
	if s1 then
		return s1
	end

	if not love.graphics or not love.image or not love.graphics.newImage then
		return nil
	end

	local ok, res = pcall(function()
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

		return love.graphics.newImage(imgData)
	end)

	if ok and res then
		s1 = res

		return s1
	end

	return nil
end

local function fn2(lg, ...)
	if lg.line then
		lg.line(...)
	end
end

local function fn3(lg, a1, a2, a3, a4)
	if lg.circle then
		lg.circle(a1, a2, a3, a4)
	elseif lg.rectangle and a1 == "fill" then
		local v1 = math.max(1, math.floor(a4 * 2))

		lg.rectangle("fill", math.floor(a2 - a4), math.floor(a3 - a4), v1, v1)
	end
end

local function fn4(lg, a1, a2, a3, a4, a5, a6, a7, a8)
	if lg.draw and a1 then
		lg.draw(a1, a2, a3, a4, a5, a6, a7, a8)
	end
end

local function fn5(lg, a1, a2, a3, a4, a5)
	if lg.ellipse then
		lg.ellipse(a1, a2, a3, a4, a5)
	elseif lg.polygon then
		lg.polygon(a1, a2 + a4, a3, a2 + a4 * 0.7, a3 + a5 * 0.7, a2, a3 + a5, a2 - a4 * 0.7, a3 + a5 * 0.7, a2 - a4, a3, a2 - a4 * 0.7, a3 - a5 * 0.7, a2, a3 - a5, a2 + a4 * 0.7, a3 - a5 * 0.7)
	end
end

function M.drawEquipment(unit, a1, a2, a3, a4, a5, a6, a7, a8, a9)
	local v1, v2 = require("src.game.unit_abilities").crushing_counter.presentation(unit)

	if not v1 then
		return
	end

	local v3 = M.markers(a1, a2)

	if not v3 then
		return
	end

	local frame = unit.anim.frame or 1
	local lg = love.graphics
	local v4 = fn1()

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("add", "alphamultiply")
	lg.translate(a3, a4)
	lg.rotate(a5 or 0)
	lg.scale(a6 or 1, a7 or 1)
	lg.translate(-(a8 or 0), -(a9 or 0))

	local shieldAnchor = v3.shieldAnchor

	if frame == 3 and not v1.blocked and shieldAnchor then
		local v5 = shieldAnchor.x
		local v6 = shieldAnchor.y
		local v7 = 0.85 + 0.15 * math.sin(v2 * 10)

		lg.setColor(1, 0.45, 0.08, 0.3 * v7)
		fn4(lg, v4, v5 + 1.5, v6, 0, 0.75, 0.8333333333333334, 24, 24)
		lg.setColor(1, 0.82, 0.25, 0.6 * v7)
		fn4(lg, v4, v5 + 1.5, v6, 0, 0.4166666666666667, 0.5, 24, 24)
		lg.setColor(1, 0.8, 0.22, 0.45 * v7)
		fn5(lg, "fill", v5 + 1.5, v6, 6.2, 7.5)
		lg.setLineWidth(1.3)
		lg.setColor(1, 0.8, 0.22, 0.85 * v7)
		fn5(lg, "line", v5 + 1.5, v6, 6.2, 7.5)
		lg.setLineWidth(0.7)
		lg.setColor(1, 0.95, 0.6, 0.9 * v7)
		fn5(lg, "line", v5 + 1.5, v6, 5, 6.2)
		lg.setLineWidth(1.3)
		lg.setColor(1, 0.92, 0.35, 0.95 * v7)
		fn2(lg, v5 - 1.2, v6 + 3.2, v5 + 1.2, v6 - 3.2)
		fn2(lg, v5 + 1.2, v6 - 3.2, v5 + 3.6, v6 + 3.2)
		lg.setLineWidth(0.6)
		lg.setColor(1, 1, 0.95, 0.9 * v7)
		fn2(lg, v5 - 1.2, v6 + 3.2, v5 + 1.2, v6 - 3.2)
		fn2(lg, v5 + 1.2, v6 - 3.2, v5 + 3.6, v6 + 3.2)

		for i = 1, 3 do
			local v8 = (v2 * 2.8 + i * 0.33) % 1
			local v9 = v6 - 5 + v8 * 10
			local v10 = v5 + 5.5 + math.sin(v2 * 6 + i * 2) * 1.5
			local sinA = math.sin(v8 * math.pi) * 0.8 * v7

			lg.setColor(1, 0.85, 0.25, sinA)
			lg.rectangle("fill", math.floor(v10), math.floor(v9), 1, 1)
		end
	end

	if v1.blocked then
		if not v1.parryClock then
			v1.parryClock = v2
		end

		local v11 = v2 - v1.parryClock
		local v12 = 0.22

		if v11 >= 0 and v11 < v12 then
			local v13 = v11 / v12
			local v14 = (1 - v13)^1.5
			local v15 = (shieldAnchor and shieldAnchor.x or 20) + 3.5
			local v16 = shieldAnchor and shieldAnchor.y or 26

			if v13 < 0.25 then
				local v17 = 1 - v13 / 0.25
				local v18 = 8 * v17

				lg.setColor(1, 0.5, 0.1, v17 * v14 * 0.8)
				fn4(lg, v4, v15, v16, 0, v18 * 1.8 / 24, v18 * 1.8 / 24, 24, 24)
				lg.setColor(1, 1, 0.95, v17 * v14 * 0.95)
				fn4(lg, v4, v15, v16, 0, v18 * 0.8 / 24, v18 * 0.8 / 24, 24, 24)
			end

			local v19 = 11 * (1 - v13 * 0.5)
			local v20 = 6.5 * (1 - v13 * 0.5)

			lg.setColor(1, 0.8, 0.2, v14 * 0.75)
			fn2(lg, v15 - v19, v16, v15 + v19, v16)
			fn2(lg, v15, v16 - v20, v15, v16 + v20)
			lg.setColor(1, 1, 0.95, v14 * 0.95)
			fn2(lg, v15 - v19 * 0.55, v16, v15 + v19 * 0.55, v16)
			fn2(lg, v15, v16 - v20 * 0.55, v15, v16 + v20 * 0.55)

			local v21 = 3 + v13^0.6 * 11

			lg.setLineWidth(1.2)
			lg.setColor(1, 0.85, 0.3, v14 * 0.85)
			fn5(lg, "line", v15 + v13 * 4, v16, v21 * 0.55, v21)

			for j = 1, 5 do
				local v22 = (j - 3) * 0.28
				local v23 = 0.8 + j % 3 * 0.18
				local v24 = v13^0.5 * 18 * v23
				local v25 = v15 + math.cos(v22) * v24
				local v26 = v16 + math.sin(v22) * v24
				local v27 = math.max(1, math.floor(2.5 * (1 - v13)))
				local v28 = v14 * (1 - v13 * 0.4)

				lg.setColor(1, 0.55, 0.12, v28 * 0.6)
				fn2(lg, v25, v26, v25 - math.cos(v22) * v27, v26 - math.sin(v22) * v27)
				lg.setColor(1, 0.95, 0.65, v28 * 0.95)
				lg.rectangle("fill", math.floor(v25), math.floor(v26), 1, 1)
			end
		end
	end

	local spearAnchor = v3.spearAnchor

	if spearAnchor then
		local v29 = frame <= 5 and 1 or math.max(0, 1 - (v2 - (0.33999999999999997 + (v1.guardDuration or 0.2) + 0.15 + 0.12)) / 0.29)
		local v30 = math.min(1, 0.3 + v2 * 0.9)
		local v31 = v29 * (0.35 + 0.3 * v30)

		lg.setColor(1, 0.45, 0.08, v31 * 0.4)

		for k, item in ipairs(v3.spear) do
			lg.rectangle("fill", item.x - 0.5, item.y - 0.5, 2, 2)
		end

		lg.setColor(1, 0.88, 0.3, v31 * 0.75)

		for i2, item2 in ipairs(v3.spear) do
			lg.rectangle("fill", item2.x, item2.y, 1, 1)
		end

		local v32 = 3.5 + v30 * 2

		lg.setColor(1, 0.4, 0.06, 0.45 * v31)
		fn4(lg, v4, spearAnchor.x, spearAnchor.y, 0, v32 * 2 / 24, v32 * 2 / 24, 24, 24)
		lg.setColor(1, 0.88, 0.28, 0.8 * v31)
		fn4(lg, v4, spearAnchor.x, spearAnchor.y, 0, v32 * 1 / 24, v32 * 1 / 24, 24, 24)
		lg.setColor(1, 1, 0.95, 0.95 * v31)
		fn3(lg, "fill", spearAnchor.x, spearAnchor.y, 1)

		if frame == 4 or frame == 5 then
			local v33 = frame == 4 and 9 or 15

			lg.setLineWidth(1.6)
			lg.setColor(1, 1, 0.95, v31 * 0.92)
			fn2(lg, spearAnchor.x, spearAnchor.y - v33, spearAnchor.x, spearAnchor.y)
			lg.setLineWidth(0.8)
			lg.setColor(1, 0.85, 0.25, v31 * 0.75)
			fn2(lg, spearAnchor.x - 1, spearAnchor.y - v33 * 0.85, spearAnchor.x - 1, spearAnchor.y)
			fn2(lg, spearAnchor.x + 1, spearAnchor.y - v33 * 0.85, spearAnchor.x + 1, spearAnchor.y)
		end
	end

	lg.pop()
end

function M.draw(unit, a1, a2, a3, a4, a5, a6, a7, a8, a9)
	M.drawEquipment(unit, a1, a2, a3, a4, a5, a6, a7, a8, a9)

	local v1, v2 = require("src.game.unit_abilities").crushing_counter.groundWave(unit)

	if not v1 or v2 >= 1 or #(v1.groundSpots or {}) == 0 then
		return
	end

	local lg = love.graphics
	local v3 = fn1()
	local v4 = (1 - v2)^1.4

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("add", "alphamultiply")

	for i, groundSpot in ipairs(v1.groundSpots) do
		local v5 = groundSpot.x
		local v6 = groundSpot.y

		if v2 < 0.24 then
			local v7 = 1 - v2 / 0.24
			local v8 = 9.5 * v7

			lg.setColor(1, 0.45, 0.08, v7 * v4 * 0.8)
			fn4(lg, v3, v5, v6, 0, v8 * 2 / 24, v8 * 1.2 / 24, 24, 24)
			lg.setColor(1, 1, 0.95, v7 * v4 * 0.95)
			fn4(lg, v3, v5, v6, 0, v8 * 0.8 / 24, v8 * 0.5 / 24, 24, 24)
			fn3(lg, "fill", v5, v6, 2 * v7)

			local v9 = 13 * v7

			lg.setColor(1, 0.92, 0.4, v7 * v4 * 0.9)
			fn2(lg, v5 - v9, v6, v5 + v9, v6)
			fn2(lg, v5, v6 - v9 * 0.45, v5, v6 + v9 * 0.3)
		end

		if v2 < 0.8 then
			local v10 = (1 - v2 / 0.8)^1.2
			local v11 = math.min(1, v2 * 5)
			local v12 = v5
			local v13 = v6
			local v14 = v5 - 6 * v11
			local v15 = v6 - 1 * v11
			local v16 = v5 - 12 * v11
			local v17 = v6 + 1.2 * v11
			local v18 = v5 - 18 * v11
			local v19 = v6 + 0.2 * v11
			local v20 = v5
			local v21 = v6
			local v22 = v5 + 7 * v11
			local v23 = v6 + 1 * v11
			local v24 = v5 + 14 * v11
			local v25 = v6 - 1.2 * v11
			local v26 = v5 + 22 * v11
			local v27 = v6 + 0.4 * v11
			local v28 = v5 + 9 * v11
			local v29 = v6 + 0.5 * v11
			local v30 = v5 + 15 * v11
			local v31 = v6 + 2.8 * v11

			lg.setLineWidth(2)
			lg.setColor(1, 0.4, 0.05, v10 * 0.5)
			fn2(lg, v12, v13, v14, v15, v16, v17, v18, v19)
			fn2(lg, v20, v21, v22, v23, v24, v25, v26, v27)
			lg.setLineWidth(1)
			lg.setColor(1, 0.85, 0.25, v10 * 0.85)
			fn2(lg, v12, v13, v14, v15, v16, v17, v18, v19)
			fn2(lg, v20, v21, v22, v23, v24, v25, v26, v27)
			fn2(lg, v28, v29, v30, v31)
			lg.setLineWidth(0.6)
			lg.setColor(1, 1, 0.95, v10 * 0.95)
			fn2(lg, v12, v13, v14, v15)
			fn2(lg, v20, v21, v22, v23)
		end

		local v32 = v2^0.52 * 27
		local sinA = math.sin(v2 * math.pi) * v4 * 0.85

		lg.setLineWidth(1.4)
		lg.setColor(1, 0.88, 0.3, sinA)
		fn5(lg, "line", v5, v6, v32 * 1.25, v32 * 0.5)
		lg.setLineWidth(0.8)
		lg.setColor(1, 1, 0.95, sinA * 0.95)
		fn5(lg, "line", v5, v6, v32 * 1.25, v32 * 0.5)

		if v2 > 0.08 then
			local v33 = (v2 - 0.08) / 0.92
			local v34 = v33^0.58 * 19
			local sinA2 = math.sin(v33 * math.pi) * v4 * 0.55

			lg.setLineWidth(1)
			lg.setColor(1, 0.65, 0.15, sinA2)
			fn5(lg, "line", v5, v6, v34 * 1.25, v34 * 0.5)
		end

		for j = 1, 8 do
			local v35 = -math.pi * (0.15 + (j - 1) * 0.1)
			local v36 = 0.85 + j * 3 % 5 * 0.12
			local v37 = v2^0.55 * 29 * v36
			local v38 = v5 + math.cos(v35) * v37
			local v39 = v6 + math.sin(v35) * v37 + v2^2 * 12
			local v40 = math.max(1, math.floor(3 * (1 - v2)))
			local v41 = v4 * (1 - v2 * 0.4)

			lg.setColor(1, 0.5, 0.1, v41 * 0.6)
			fn2(lg, v38, v39, v38 - math.cos(v35) * v40, v39 - math.sin(v35) * v40)
			lg.setColor(1, 0.95, 0.6, v41 * 0.95)
			lg.rectangle("fill", math.floor(v38), math.floor(v39), 1.5, 1.5)
			lg.setColor(1, 1, 1, v41 * 0.95)
			lg.rectangle("fill", math.floor(v38), math.floor(v39), 1, 1)
		end

		for k = 1, 4 do
			local v42 = v5 + (k <= 2 and -1 or 1) * (v2^0.5 * (10 + k % 2 * 5)) * 1.2
			local v43 = v6 + (k % 2 - 0.5) * 3 * v2^0.6
			local v44 = 2 + v2 * 3.8

			lg.setColor(0.9, 0.75, 0.35, v4 * 0.28)
			fn3(lg, "fill", v42, v43, v44)
		end
	end

	lg.pop()
end

return M
