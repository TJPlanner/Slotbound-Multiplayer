-- Submodule: src.ui.effects.arcane_collapse

local M = {}
local floor = math.floor
local max = math.max
local min = math.min
local sin = math.sin
local cos = math.cos
local sqrt = math.sqrt
local atan2 = math.atan2
local mlog = math.log
local abs = math.abs
local ceil = math.ceil
local s1 = math.pi * 2
local s2 = {
	ink = {
		0.03,
		0.14,
		0.07
	},
	deep = {
		0.06,
		0.33,
		0.13
	},
	mid = {
		0.125,
		0.596,
		0.188
	},
	light = {
		0.282,
		0.816,
		0.376
	},
	core = {
		0.72,
		0.97,
		0.66
	},
	white = {
		0.95,
		1,
		0.92
	}
}

local function fn1(a1)
	return max(0, min(1, a1))
end

local function fn2(a1)
	a1 = fn1(a1)

	return a1 * a1 * (3 - 2 * a1)
end

local function fn3(a1)
	a1 = fn1(a1)

	return 1 - (1 - a1)^3
end

local function fn4(a1, a2)
	local sinA = sin(a1 * 0.0131 + a2 * 12.9898) * 43758.5453

	return sinA - floor(sinA)
end

local function fn5(lg, a1)
	lg.setColor(a1[1], a1[2], a1[3], 1)
end

local function fn6(lg, a1, a2, pixel)
	lg.rectangle("fill", a1 * pixel, a2 * pixel, pixel, pixel)
end

local function fn7(a1, pixel)
	return floor(a1 / pixel + 0.5)
end

local function fn8(lg, a1, a2, pixel, a3)
	fn5(lg, a3)
	fn6(lg, fn7(a1, pixel), fn7(a2, pixel), pixel)
end

local function fn9(lg, a1, a2, pixel, a3, a4, a5, a6)
	fn5(lg, a3 > 0 and a4 or a5)
	fn6(lg, a1, a2, pixel)

	for i = 1, a3 do
		fn5(lg, i >= 2 and i == a3 and a6 or a5)
		fn6(lg, a1 + i, a2, pixel)
		fn6(lg, a1 - i, a2, pixel)
		fn6(lg, a1, a2 + i, pixel)
		fn6(lg, a1, a2 - i, pixel)
	end
end

local function fn10(lg, a1, a2, pixel, a3, a4)
	local v1 = fn7(a1, pixel)
	local v2 = fn7(a2, pixel)
	local v3 = floor(a3 / pixel + 0.5)
	local v4 = floor(a4 / pixel + 0.5)

	for i, item in ipairs({
		{
			1,
			0
		},
		{
			-1,
			0
		},
		{
			0,
			1
		},
		{
			0,
			-1
		}
	}) do
		for j = 0, v3 do
			local v5 = j / max(1, v3)

			fn5(lg, v5 < 0.3 and s2.white or v5 < 0.7 and s2.core or s2.light)
			fn6(lg, v1 + item[1] * j, v2 + item[2] * j, pixel)

			if v5 < 0.22 then
				fn6(lg, v1 + item[1] * j + item[2], v2 + item[2] * j + item[1], pixel)
				fn6(lg, v1 + item[1] * j - item[2], v2 + item[2] * j - item[1], pixel)
			end
		end
	end

	for k, item2 in ipairs({
		{
			1,
			1
		},
		{
			-1,
			1
		},
		{
			1,
			-1
		},
		{
			-1,
			-1
		}
	}) do
		for i2 = 1, v4 do
			fn5(lg, i2 / max(1, v4) < 0.5 and s2.core or s2.light)
			fn6(lg, v1 + item2[1] * i2, v2 + item2[2] * i2, pixel)
		end
	end
end

local function fn11(lg, a1, a2, a3, a4, pixel, a5, a6)
	local v1 = fn7(a1, pixel)
	local v2 = fn7(a2, pixel)
	local v3 = a3 / pixel
	local v4 = max(0.5, a4 / pixel)

	if v3 < 1 then
		return
	end

	local v5 = max(0.01, v3 - a5)
	local v6 = max(0.01, v4 - a5)

	fn5(lg, a6)

	for i = -ceil(v4), ceil(v4) do
		for j = -ceil(v3), ceil(v3) do
			if (j / v3)^2 + (i / v4)^2 <= 1 and (j / v5)^2 + (i / v6)^2 > 1 then
				fn6(lg, v1 + j, v2 + i, pixel)
			end
		end
	end
end

local function fn12(lg, a1, a2, pixel, a3)
	local v1 = fn7(a1, pixel)
	local v2 = fn7(a2, pixel)
	local v3 = ceil(a3)

	for i = -v3, v3 do
		for j = -v3, v3 do
			local dist = sqrt(j * j + i * i) / max(0.001, a3)

			if dist <= 1 then
				fn5(lg, dist > 0.78 and s2.mid or (dist < 0.35 or j <= 0 and i <= 0 and dist < 0.7) and s2.core or s2.light)
				fn6(lg, v1 + j, v2 + i, pixel)
			end
		end
	end

	fn5(lg, s2.white)
	fn6(lg, v1 - 1, v2 - 1, pixel)
end

local function fn13(a1, a2, a3, pixel)
	local v1 = (a2 + 0.5) * pixel
	local v2 = (a3 + 0.5) * pixel

	if a1.occluder then
		return a1.occluder(v1, v2)
	end

	local cover = a1.cover

	if not cover or not cover.data or cover.ux == 0 or cover.uy == 0 then
		return false
	end

	local v3 = floor((v1 - cover.ox) / cover.ux)
	local v4 = floor((v2 - cover.oy) / cover.uy)

	if v3 < 0 or v4 < 0 or v3 >= cover.qw or v4 >= cover.qh then
		return false
	end

	local pxR, pxG, pxB, pxA = cover.data:getPixel(cover.qx + v3, cover.qy + v4)

	return pxA > 0
end

local function fn14(fx)
	local dirX = fx.dirX or 1
	local dirY = fx.dirY or 0
	local dist = sqrt(dirX * dirX + dirY * dirY)

	if dist < 1e-06 then
		return 1, 0, 0
	end

	local v1 = fx.x or 0
	local v2 = fx.y or 0

	return dirX / dist, dirY / dist, sqrt((v1 - (fx.sx or v1))^2 + (v2 - (fx.sy or v2))^2)
end

local function fn15(fx)
	local elapsed = fx.t or 0
	local flight = fx.flight or 0.3
	local collapse = fx.collapse or 1
	local burst = fx.burst or 0.65

	if fx.state == "flight" or not fx.state and elapsed < flight then
		return "flight", elapsed, fn1(elapsed / max(0.001, elapsed, (fx.dur or flight + collapse + burst) - collapse - burst))
	end

	if fx.state == "collapse" or not fx.state and elapsed < flight + collapse then
		return "collapse", elapsed - flight, fn1((elapsed - flight) / collapse)
	end

	return "burst", elapsed - flight - collapse, fn1((elapsed - flight - collapse) / burst)
end

local function fn16(fx)
	return fx.cover and fx.cover.half or fx.bodyHalf or 14
end

local function fn17(fx)
	return max(0.1, min(1, fx.groundScale or 0.5))
end

local function fn18(lg, fx, pixel, a1, a2, a3, a4, a5, a6)
	local v1 = fn7(a1, pixel)
	local v2 = fn7(a2, pixel)
	local v3 = a3 / pixel
	local v4 = max(0.5, a3 * fn17(fx) / pixel)

	if v3 < 1 then
		return
	end

	for i = -floor(v4) - 1, floor(v4) + 1 do
		for j = -floor(v3) - 1, floor(v3) + 1 do
			local v5 = j / v3
			local v6 = i / v4
			local dist = sqrt(v5 * v5 + v6 * v6)

			if dist <= 1 and i >= 0 == a5 then
				local v7 = v1 + j
				local v8 = v2 + i
				local cosA = cos(3 * atan2(v6, v5) + 4.6 * mlog(max(0.08, dist)) - a4)
				local v9

				if cosA > 0.5 then
					v9 = a6 and s2.white or dist < 0.35 and s2.core or dist < 0.7 and s2.light or s2.mid
				elseif cosA > 0.15 then
					v9 = s2.deep
				end

				if v9 and (a5 or not fn13(fx, v7, v8, pixel)) then
					fn5(lg, v9)
					fn6(lg, v7, v8, pixel)
				end
			end
		end
	end
end

local function fn19(lg, fx, pixel, a1, a2, a3, a4, a5, a6, a7)
	for i = 0, 1 do
		local v1

		for j = 0, 80 do
			local v2 = j / 80
			local v3 = a4 + i * math.pi + v2 * 1.6 * s1
			local sinA = sin(v3) > 0

			if sinA == a6 then
				local v4 = (6 + 10 * v2) * a5
				local v5 = fn7(a1 + cos(v3) * v4, pixel)
				local v6 = fn7(a2 + (a3 - a2) * v2 + sin(v3) * v4 * 0.3, pixel)
				local v7 = v6 * 8192 + v5

				if v7 ~= v1 and (sinA or not fn13(fx, v5, v6, pixel)) then
					v1 = v7

					fn5(lg, a7 and s2.white or sinA and (v2 > 0.6 and s2.core or s2.light) or s2.mid)
					fn6(lg, v5, v6, pixel)

					if sinA then
						fn5(lg, a7 and s2.core or s2.mid)
						fn6(lg, v5, v6 + 1, pixel)
					end
				end
			end
		end
	end
end

local function fn20(lg, fx, pixel, a1, a2)
	local v1, v2, v3 = fn14(fx)
	local v4 = fx.x or 0
	local v5 = fx.y or 0
	local v6 = -v2
	local v7 = v1
	local speed = fx.speed or 200

	for i = max(0, floor((a1 - 0.2) / 0.04)), floor(a1 / 0.04) do
		local v8 = i * 0.04
		local v9 = (a1 - v8) / 0.2

		if v9 >= 0 and v9 < 1 and fn4(i, 1) < 0.35 + 0.65 * a2 then
			local v10 = speed * (a1 - v8)
			local v11 = (fn4(i, 2) - 0.5) * (6 + 8 * a2)

			fn9(lg, fn7(v4 - v1 * v10 - v2 * v11, pixel), fn7(v5 - v2 * v10 + v1 * v11, pixel), pixel, v9 < 0.3 and 1 or 0, v9 < 0.3 and s2.white or v9 < 0.6 and s2.core or s2.light, s2.light, s2.mid)
		end
	end

	local v12 = min(v3, 8 + 44 * a2)
	local v13 = 1.5 + 4 * a2

	for j = 0, 1 do
		local v14

		for k = 4, v12 do
			local v15 = a1 * 22 + j * math.pi - k * 0.24
			local sinA = sin(v15) * v13 * min(1, (k - 4) / 6)
			local v16 = fn7(v4 - v1 * k + v6 * sinA, pixel)
			local v17 = fn7(v5 - v2 * k + v7 * sinA, pixel)
			local v18 = v17 * 8192 + v16
			local v19 = k / (v12 + 1)

			if v18 ~= v14 and (v19 < 0.7 or floor(k / pixel) % 2 == 0) then
				v14 = v18

				fn5(lg, cos(v15) > 0 and (v19 < 0.4 and s2.core or s2.light) or v19 < 0.4 and s2.mid or s2.deep)
				fn6(lg, v16, v17, pixel)
			end
		end
	end

	fn12(lg, v4, v5, pixel, 2.6 + a2)
end

local function fn21(lg, fx, pixel, a1, a2)
	local v1 = fx.x or 0
	local v2 = fx.y or 0
	local v3 = v2 + fn16(fx)
	local v4 = fn3(a1 / 0.2)
	local v5 = fn2((a2 - 0.8) / 0.2)
	local v6 = (10 + 22 * v4) * (1 - 0.55 * v5)
	local v7 = a1 * (6 + 12 * a2)
	local v8 = v2 - fn16(fx) - 16
	local v9 = v4 * (1 - 0.6 * v5)

	fn18(lg, fx, pixel, v1, v3, v6, v7, false, v5 > 0.5)
	fn19(lg, fx, pixel, v1, v3, v8, v7 * 1.6, v9, false, v5 > 0.5)

	if a2 < 0.9 then
		for i, pull in ipairs(fx.pulls or {}) do
			local target = pull.target

			if target and target.x then
				for j = 0, 6 do
					local v10 = (j / 7 + a1 * 2 + i * 0.4) % 1

					fn8(lg, target.x + (v1 - target.x) * v10, v3 - 1 + sin(v10 * 9 + a1 * 8) * 1.5, pixel, v10 > 0.6 and s2.core or s2.light)
				end
			end
		end
	end

	fn18(lg, fx, pixel, v1, v3, v6, v7, true, v5 > 0.5)
	fn19(lg, fx, pixel, v1, v3, v8, v7 * 1.6, v9, true, v5 > 0.5)

	local sinA = sin(a1 * 9) * 1.5

	fn12(lg, v1, v8 - 4 + sinA, pixel, 2.6 + 1.2 * a2)

	if a2 > 0.6 then
		fn10(lg, v1, v8 - 4 + sinA, pixel, 6 + 6 * a2, 3)
	end
end

local function fn22(lg, fx, pixel, a1, a2)
	local v1 = fx.x or 0
	local v2 = (fx.y or 0) + fn16(fx)
	local v3 = 30 + 44 * fn3(a2 / 0.2)
	local v4 = v2 - v3
	local v5 = a2 < 0.06 and 2 or a2 < 0.3 and 4 or a2 < 0.45 and 3 or a2 < 0.6 and 2 or a2 < 0.75 and 1 or 0

	if v5 > 0 then
		local v6 = fn7(v1, pixel)

		for i = fn7(v4, pixel), fn7(v2, pixel) do
			local v7 = (i + floor(a1 / 0.04)) % 6 == 0 and 1 or 0

			for j = -(v5 + v7), v5 + v7 do
				local v8 = abs(j) / max(1, v5)

				fn5(lg, v8 == 0 and s2.white or v8 < 0.5 and s2.core or v8 <= 1 and s2.light or s2.mid)
				fn6(lg, v6 + j, i, pixel)
			end
		end

		fn10(lg, v1, v4, pixel, 8 + 10 * (1 - a2), 4)
	end

	if a2 < 0.6 then
		local v9 = fn3(a2 / 0.6)
		local v10 = 10 + ((fx.burstRadius or 36) - 10) * v9

		fn11(lg, v1, v2, v10, v10 * fn17(fx), pixel, v9 < 0.5 and 2 or 1, v9 < 0.4 and s2.core or v9 < 0.75 and s2.light or s2.mid)
	end

	fn18(lg, fx, pixel, v1, v2, 22 * (1 - fn3(a2 / 0.35)), a1 * 24, true, a2 < 0.2)

	for k = 0, 7 do
		local v11 = k % 2 == 0 and -1 or 1
		local v12 = 8 + 70 * ((fn4(k, 7) + a2 * 1.4) % 1)

		if a2 < 0.9 and v12 < v3 then
			fn8(lg, v1 + v11 * (v5 + 2 + k % 3) * pixel, v2 - v12, pixel, a2 < 0.5 and s2.core or s2.light)
		end
	end
end

function M.draw(fx)
	if fx.finished then
		return
	end

	local v1, v2, v3 = fn15(fx)

	if v1 == "burst" and v3 >= 1 then
		return
	end

	local lg = love.graphics
	local pixel = fx.pixel or 2

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	if v1 == "flight" then
		fn20(lg, fx, pixel, v2, v3)
	elseif v1 == "collapse" then
		fn21(lg, fx, pixel, v2, v3)
	else
		fn22(lg, fx, pixel, v2, v3)
	end

	lg.pop()
end

return M
