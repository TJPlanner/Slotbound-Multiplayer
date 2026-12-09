-- Submodule: src.ui.effects.meteor

local M = {
	BLAST = 75,
	GROUND = 1.3,
	GROUND_STYLE = "pool",
	GROUND_STYLES = {
		"ring",
		"ripple",
		"pool",
		"burn"
	}
}
local floor = math.floor
local max = math.max
local min = math.min
local sin = math.sin
local cos = math.cos
local pi = math.pi
local abs = math.abs
local sqrt = math.sqrt
local atan2 = math.atan2
local s1 = 0.55
local s2 = 0.42
local s3 = 2

local function fn1(a1)
	local function fn26(a2)
		return min(1, (tonumber(a1:sub(a2, a2 + 1), 16) + 0.25) / 255)
	end

	return {
		fn26(1),
		fn26(3),
		fn26(5)
	}
end

local s4 = fn1("FFFFFF")

local function fn2(a1)
	return max(0, min(1, a1))
end

local function fn3(a1)
	a1 = fn2(a1)

	return a1 * a1 * (3 - 2 * a1)
end

local function fn4(a1)
	a1 = fn2(a1)

	return 1 - (1 - a1) * (1 - a1)
end

local function fn5(a1)
	local sinA = sin(a1 * 12.9898 + 4.1414) * 43758.5453

	return sinA - floor(sinA)
end

local function fn6(a1, a2)
	love.graphics.setColor(a1[1], a1[2], a1[3], min(1, max(0, a2 or 1)))
end

local function fn7(a1, a2, a3)
	local cosA = cos(a3)
	local sinA = sin(a3)

	return a1 * cosA - a2 * sinA, a1 * sinA + a2 * cosA
end

local function fn8(a1, a2, a3)
	local v1 = s3 * (a3 or 1)

	return {
		ox = floor(a1 / v1 + 0.5) * v1 - v1 * 0.5,
		oy = floor(a2 / v1 + 0.5) * v1 - v1 * 0.5,
		px = v1
	}
end

local function fn9(a1, a2, a3)
	return {
		ox = a1.ox + floor(a2 + 0.5) * a1.px,
		oy = a1.oy + floor(a3 + 0.5) * a1.px,
		px = a1.px
	}
end

local function fn10(lg, a1, a2, a3)
	lg.rectangle("fill", a1.ox + floor(a2 + 0.5) * a1.px, a1.oy + floor(a3 + 0.5) * a1.px, a1.px, a1.px)
end

local function fn11(lg, a1, a2, a3, a4)
	a2, a3 = floor(a2 + 0.5), floor(a3 + 0.5)

	if a2 <= a3 then
		lg.rectangle("fill", a1.ox + a2 * a1.px, a1.oy + floor(a4 + 0.5) * a1.px, (a3 - a2 + 1) * a1.px, a1.px)
	end
end

local function fn12(lg, a1, a2, a3)
	if a2 < 0.5 then
		return
	end

	a3 = max(0.5, a3)

	for i = -floor(a3 + 0.5), floor(a3 + 0.5) do
		local v1 = i / (a3 + 0.5)
		local v2 = floor(a2 * sqrt(max(0, 1 - v1 * v1)) + 0.5)

		fn11(lg, a1, -v2, v2, i)
	end
end

local s5

local function fn13(lg, a1, a2, a3, a4, a5, a6, a7)
	if a6 <= 0.004 or a3 <= 0 then
		return
	end

	if not s5 then
		local imgData = love.image.newImageData(64, 64)

		imgData:mapPixel(function(a8, a9)
			local v1 = (a8 + 0.5 - 32) / 32
			local v2 = (a9 + 0.5 - 32) / 32
			local v3 = max(0, 1 - sqrt(v1 * v1 + v2 * v2))

			return 1, 1, 1, v3 * v3
		end)

		s5 = love.graphics.newImage(imgData)

		s5:setFilter("linear", "linear")
	end

	if a7 then
		lg.setBlendMode("add", "alphamultiply")
	end

	lg.setColor(a5[1], a5[2], a5[3], min(1, a6))
	lg.draw(s5, a1, a2, 0, a3 / 32, a4 / 32, 32, 32)

	if a7 then
		lg.setBlendMode("alpha")
	end
end

local s6 = 2048
local s7 = 4096
local s8 = {
	s7,
	-s7,
	1,
	-1
}

local function fn14()
	return {
		n = 0,
		v = {},
		ks = {}
	}
end

local function fn15(a1, a2, a3, a4)
	a2, a3 = floor(a2 + 0.5), floor(a3 + 0.5)

	local v1 = (a2 + s6) * s7 + a3 + s6
	local v2 = a1.v[v1]

	if not v2 then
		a1.n = a1.n + 1
		a1.ks[a1.n] = v1
		a1.v[v1] = a4
	elseif v2 < a4 then
		a1.v[v1] = a4
	end
end

local function fn16(a1, a2, a3, a4, a5, distFn)
	for i = floor(a4), floor(a5) + 1 do
		for j = floor(a2), floor(a3) + 1 do
			local v1 = distFn(j, i)

			if v1 then
				fn15(a1, j, i, v1)
			end
		end
	end
end

local function fn17(lg, a1, a2, a3, a4, a5)
	if a4 <= 0.02 or a2.n == 0 then
		return
	end

	if a5 then
		fn6(a5, a4)

		local seen = {}

		for i = 1, a2.n do
			local ks = a2.ks[i]

			for j = 1, 4 do
				local v1 = ks + s8[j]

				if not a2.v[v1] and not seen[v1] then
					seen[v1] = true

					lg.rectangle("fill", a1.ox + (floor(v1 / s7) - s6) * a1.px, a1.oy + (v1 % s7 - s6) * a1.px, a1.px, a1.px)
				end
			end
		end
	end

	for k = 1, a2.n do
		local ks2 = a2.ks[k]
		local v2 = a3[a2.v[ks2]]

		if v2 then
			fn6(v2, a4)
			lg.rectangle("fill", a1.ox + (floor(ks2 / s7) - s6) * a1.px, a1.oy + (ks2 % s7 - s6) * a1.px, a1.px, a1.px)
		end
	end
end

local function fn18(a1, a2, a3, a4)
	if a2 < 0.5 then
		return
	end

	local v1 = a2 * s2

	for i = -floor(v1 + a3 + 1), floor(v1 + a3 + 1) do
		for j = -floor(a2 + a3 + 1), floor(a2 + a3 + 1) do
			local v2 = i / s2
			local dist = sqrt(j * j + v2 * v2)

			if dist > 0.01 then
				local v3 = j / dist
				local v4 = v2 / (s2 * dist)

				if a3 >= abs(dist - a2) / sqrt(v3 * v3 + v4 * v4) then
					fn15(a1, j, i, a4)
				end
			end
		end
	end
end

local function fn19(a1, a2, a3, a4, a5)
	local v1 = fn14()
	local v2 = {}

	for i = 1, 3 do
		local v3 = fn5(a4 + i * 2.1) * 2 * pi + a5
		local v4 = a1 * (0.2 + 0.45 * fn5(a4 + i * 3.7))

		v2[i] = {
			cos(v3) * v4,
			sin(v3) * v4,
			0.7 + 0.7 * fn5(a4 + i * 5.3)
		}
	end

	for j = -a1 - 2, a1 + 2 do
		for k = -a1 - 2, a1 + 2 do
			local angle = atan2(j, k)
			local v5 = a1 + 0.5 + 0.5 * sin((angle - a5) * 5 + a4) + 0.3 * sin((angle - a5) * 3 - a4 * 1.7)
			local dist = sqrt(k * k + j * j)

			if dist <= v5 then
				local v6 = (k * a2 + j * a3) / v5
				local v7 = (-k * 0.6 - j * 0.8) / v5
				local v8 = v7 > 0.3 and 3 or v7 < -0.3 and 1 or 2

				for i2, item in ipairs(v2) do
					local v9 = k - item[1]
					local v10 = j - item[2]
					local distSq = v9 * v9 + v10 * v10

					if distSq <= item[3] * item[3] then
						v8 = 1
					elseif v10 > 0 and distSq <= (item[3] + 1)^2 then
						v8 = 3
					end
				end

				if dist > v5 - 1.6 and v6 > 0.4 then
					v8 = 6
				end

				if dist > v5 - 1.1 and v6 > 0.72 then
					v8 = 7
				end

				fn15(v1, k, j, v8)
			end
		end
	end

	return v1
end

local function fn20(a1, a2, a3, a4, a5)
	local v1 = a3 * sin(a2)

	if abs(a1) > abs(v1) + a4 then
		return nil
	end

	local v2 = a5 > 0.72 and 4 or a5 > 0.45 and 3 or a5 > 0.2 and 2 or 1

	if a4 < abs(a1 - (cos(a2) >= 0 and v1 or -v1)) then
		v2 = max(1, v2 - 1)
	end

	return v2
end

local function fn21(fx)
	local v1 = {
		t = fx.t or 0,
		fall = fx.fallDur or 1.3,
		x = fx.x or 0,
		ground = (fx.y or 0) + 14,
		seed = fx.seed or ((fx.x or 0) * 0.37 + (fx.y or 0) * 0.11) % 7,
		scale = max(0.1, (tonumber(fx.radius) or M.BLAST) / M.BLAST)
	}

	v1.s = v1.t - v1.fall
	v1.u = fn2(v1.t / v1.fall)
	v1.drop = fx.drop or 1
	v1.tl = max(0.35, v1.drop)

	return v1
end

local function fn22(a1, a2, a3, a4, a5, a6)
	local v1 = a2^1.35
	local dist = sqrt(a3 * a3 + a4 * a4)

	return a1.x + (a5 or 0) + a3 * a1.drop * (1 - v1), a1.ground + (a6 or 0) + a4 * a1.drop * (1 - v1), a3 / dist, a4 / dist
end

local function fn23(lg, a1, a2, a3, a4, a5)
	local v1 = fn3(a3 / 0.08) * (1 - fn3((a3 - 0.08) / 0.3))

	if v1 <= 0.01 then
		return
	end

	fn13(lg, a1, a2, 50 * a5, 30 * a5, a4, 0.4 * v1)
	fn13(lg, a1, a2, 16 * a5, 11 * a5, s4, min(s1, 0.45 * v1), true)
end

local s9 = {
	ink = fn1("5A1810"),
	c1 = fn1("B83426"),
	c2 = fn1("E04A30"),
	c3 = fn1("FF7444"),
	c4 = fn1("FFAE68"),
	c5 = fn1("FFE6C0"),
	scorch = fn1("4A2A22")
}
local s10 = {
	s9.c1,
	s9.c2,
	s9.c3,
	s9.c4,
	s9.c5
}
local s11 = {
	fn1("5A2E28"),
	fn1("84483A"),
	fn1("B0664E"),
	s9.c2,
	s9.c3,
	s9.c3,
	s9.c4
}
local s12 = {
	ring = function(lg, a1, a2)
		if a2 > 0.8 then
			return
		end

		local v1 = 4 + 20 * fn4(a2 / 0.45)
		local v2 = fn14()

		fn18(v2, v1, 1.1 - 0.45 * fn3(a2 / 0.5), 1)
		fn17(lg, a1, v2, {
			s9.c3
		}, 1 - fn3((a2 - 0.25) / 0.5))
	end,
	ripple = function(lg, a1, a2)
		for i = 0, 2 do
			local v1 = (a2 - i * 0.15) / 0.7

			if v1 > 0 and v1 < 1 then
				local v2 = fn14()

				fn18(v2, 3 + 20 * fn4(v1) * (1 - 0.15 * i), 0.7, 1)
				fn17(lg, a1, v2, {
					i == 0 and s9.c3 or s9.c2
				}, (1 - fn3((v1 - 0.3) / 0.7)) * (1 - 0.2 * i))
			end
		end
	end,
	pool = function(lg, a1, a2)
		local v1 = fn3((a2 - 0.3) / 0.6)
		local v2 = 14 * fn4(a2 / 0.3) * (1 - 0.3 * v1)
		local v3 = 0.8 * (1 - fn3((a2 - 0.75) / 0.35))

		if v2 < 1 or v3 <= 0.02 then
			return
		end

		local v4 = fn14()

		fn16(v4, -v2 - 1, v2 + 1, -v2 * s2 - 1, v2 * s2 + 1, function(a3, a4)
			local v5 = a4 / s2
			local dist = sqrt(a3 * a3 + v5 * v5) / v2

			if dist > 1 then
				return nil
			end

			local v6 = (1 - dist) * (1 - v1)

			return v6 > 0.55 and 3 or v6 > 0.25 and 2 or 1
		end)
		fn17(lg, a1, v4, {
			s9.c2,
			s9.c3,
			s9.c4
		}, v3)
	end,
	burn = function(lg, a1, a2, a3)
		local v1 = 3 + 19 * fn4(a2 / 0.5)
		local v2 = 1 - fn3((a2 - 0.55) / 0.5)

		if v2 <= 0.02 then
			return
		end

		fn6(s9.scorch, 0.5 * v2)
		fn12(lg, a1, v1, v1 * s2)

		local v3 = fn14()

		fn18(v3, v1, 0.9, 1)
		fn17(lg, a1, v3, {
			s9.c3
		}, 1 - fn3((a2 - 0.3) / 0.4))

		for i = 1, 10 do
			local v4 = fn2((a2 - 0.05 * (i % 5)) / 0.6)

			if v4 > 0 and v4 < 1 then
				local v5 = fn5(i * 3.1 + a3) * 2 * pi
				local v6 = 3 + 19 * fn4(v4)

				fn6(v4 < 0.5 and s9.c4 or s9.c3, 1 - fn3((v4 - 0.6) / 0.4))
				fn10(lg, a1, cos(v5) * v6, sin(v5) * v6 * s2 - 6 * v4)
			end
		end
	end
}

local function fn24(lg, fx, a1, a2)
	local v1 = fn8(a1.x, a1.ground, a1.scale)
	local v2 = a1.t

	if a1.s < 0 then
		if not a2 then
			fn6(s9.scorch, 0.08 + 0.24 * a1.u)
			fn12(lg, v1, 5 + 12 * a1.u, (5 + 12 * a1.u) * s2)

			return
		end

		local v3, v4, v5, v6 = fn22(a1, a1.u, 120, -300, 0, -18)
		local v7 = fn3(v2 / 0.12)
		local v8 = fn8(v3, v4, a1.scale)
		local v9 = 6
		local v10 = 12
		local v11 = (28 + 10 * a1.u) * a1.tl
		local v12 = v2 * 3.4
		local v13 = fn14()
		local v14 = v5 * (v11 + 4)
		local v15 = v6 * (v11 + 4)

		fn16(v13, min(-v10, v14 - 7) - 1, max(v10, v14 + 7) + 1, min(-v10, v15 - 7) - 1, max(v10, v15 + 7) + 1, function(a3, a4)
			local v25
			local dist = sqrt(a3 * a3 + a4 * a4)

			if dist <= v10 then
				local v26 = (dist - v9) / (v10 - v9)

				if v26 < 0.3 then
					v25 = 4
				elseif cos(3 * (atan2(a4, a3) + v12) - dist * 0.5) > -0.1 + 0.9 * v26 then
					v25 = v26 < 0.55 and 3 or v26 < 0.8 and 2 or 1
				end
			end

			local v27 = a3 * v5 + a4 * v6
			local v28 = -a3 * v6 + a4 * v5

			if v27 > v9 * 0.3 and v27 < v11 then
				local v29 = fn20(v28, v27 * 0.4 - v2 * 9, 2.6 * min(1, v27 / 6) * (1 - 0.4 * v27 / v11), 2.6 * (1 - v27 / v11)^0.6 + 0.6, 1 - v27 / v11)

				if v29 then
					v25 = max(v25 or 0, v29)
				end
			end

			return v25
		end)
		fn17(lg, v8, v13, s10, v7, s9.ink)
		fn17(lg, v8, fn19(v9, -v5, -v6, a1.seed, v2 * 3), s11, v7, s9.ink)

		return
	end

	local v16 = a1.s

	if not a2 then
		fn6(s9.scorch, 0.45 * (1 - fn3((v16 - 0.75) / 0.55)))
		fn12(lg, v1, 12, 12 * s2)

		local ground = fx.ground and s12[fx.ground] and fx.ground or M.GROUND_STYLE

		s12[ground](lg, v1, v16, a1.seed)

		return
	end

	local v17 = fn9(v1, 0, -10)

	fn23(lg, v17.ox, v17.oy, v16, s9.c4, 0.7 * a1.scale)

	local v18 = fn4(v16 / 0.22)
	local v19 = 1 - fn3((v16 - 0.45) / 0.45)

	if v19 > 0.01 then
		local v20 = 34 * v18 * (0.55 + 0.45 * v19)
		local v21 = fn14()

		fn16(v21, -17, 17, -v20 - 3, 1, function(a3, a4)
			local v25 = -a4

			if v25 < 0 or v25 > v20 then
				return nil
			end

			local v26 = v25 / v20
			local sinA = sin(v26 * 2.4 - v16 * 5) * 2.5 * v26
			local v27 = (1.5 + 6 * v26^1.2) * v19^0.5 * (1 + 0.18 * sin(v25 * 0.8 - v16 * 14) + 0.1 * sin(v25 * 1.7 + v16 * 9)) * min(1, (1 - v26) * 5)
			local v28 = fn20(a3 - sinA, v25 * 0.3 - v16 * 11, (1 + 2 * v26) * v19, v27, (1 - v26 * 0.8) * (0.45 + 0.55 * v19))

			if v28 and v26 < 0.1 and v19 > 0.5 then
				v28 = 5
			end

			return v28
		end)
		fn17(lg, v1, v21, s10, 1, s9.ink)
	end

	for i = 1, 18 do
		local v22 = fn2((v16 - i % 4 * 0.05) / 1)

		if v22 > 0 and v22 < 1 then
			local v23 = i * 2.4 + v22 * 7
			local v24 = 4 + 10 * v22

			fn6(v22 < 0.4 and s9.c4 or s9.c3, 1 - fn3((v22 - 0.7) / 0.3))
			fn10(lg, v1, cos(v23) * v24, -4 - 36 * v22 + sin(v23) * v24 * s2)
		end
	end
end

function M.draw(fx, a1)
	if not fx then
		return
	end

	local v1 = fn21(fx)
	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha")
	fn24(lg, fx, v1, a1)
	lg.pop()
end

local function fn25(a1)
	a1.fx._drewDepth = true

	M.draw(a1.fx, true)
end

function M.appendDepthEntries(a1, a2, a3, fn)
	local loaded = package.loaded["src.ui.render2"] or rawget(_G, "Render2")
	local v1 = loaded and loaded.itemEffects and loaded.itemEffects()

	for i, item in ipairs(v1 or {}) do
		if item.type == "meteor" and (item.t or 0) < (item.dur or 0) then
			local depthPart = item._depthPart

			if not depthPart then
				depthPart = {
					fx = item,
					drawDepthPart = fn25
				}
				item._depthPart = depthPart
			end

			depthPart.x, depthPart.depthY, depthPart.opaqueDepthY = item.x or 0, (item.y or 0) + 0.5, (item.y or 0) + 14.5 * ((tonumber(item.radius) or M.BLAST) / M.BLAST)
			a3 = a3 + 1

			fn(a1, a2, a3, depthPart.depthY, "vfx", depthPart)
		end
	end

	return a3
end

return M
