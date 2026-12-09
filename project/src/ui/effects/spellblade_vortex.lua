-- Submodule: src.ui.effects.spellblade_vortex

local M = {}
local floor = math.floor
local max = math.max
local min = math.min
local sin = math.sin
local cos = math.cos
local sqrt = math.sqrt
local atan2 = math.atan2
local s1 = math.pi * 2
local s2 = {
	ink = {
		0.13,
		0.02,
		0.25
	},
	deep = {
		0.22,
		0,
		0.45
	},
	mid = {
		0.45,
		0.06,
		0.68
	},
	mid2 = {
		0.58,
		0.26,
		0.85
	},
	light = {
		0.78,
		0.55,
		0.97
	},
	core = {
		0.96,
		0.9,
		1
	},
	goldDeep = {
		0.55,
		0.4,
		0.12
	},
	gold = {
		0.87,
		0.78,
		0.44
	},
	goldLight = {
		0.97,
		0.97,
		0.34
	}
}
local s3 = {
	d = s2.mid,
	m = s2.mid2,
	l = s2.light,
	c = s2.core,
	h = s2.deep,
	g = s2.gold,
	y = s2.goldLight,
	j = s2.goldLight
}
local s4 = {
	d = s2.mid2,
	m = s2.light,
	l = s2.core,
	c = s2.core,
	h = s2.mid,
	g = s2.goldLight,
	y = s2.core,
	j = s2.core
}
local s5 = {
	{
		".y.",
		"yyy",
		".y."
	},
	{
		"y.y",
		".y.",
		"y.y"
	},
	{
		"yy.",
		".y.",
		".yy"
	},
	{
		"y..",
		"yyy",
		"..y"
	}
}
local s6 = {
	"...y.........",
	"...glllllll..",
	"jhhgccccccccl",
	"...gmmmmmmm..",
	"...y........."
}
local s7 = {
	0,
	8,
	2,
	10,
	12,
	4,
	14,
	6,
	3,
	11,
	1,
	9,
	15,
	7,
	13,
	5
}
local s8 = {}

local function fn1(a1)
	return max(0, min(1, a1))
end

local function fn2(a1, a2)
	local sinA = sin(a1 * 0.0131 + a2 * 12.9898) * 43758.5453

	return sinA - floor(sinA)
end

local function fn3(a1, a2, a3)
	if a3 >= 1 then
		return true
	end

	if a3 <= 0 then
		return false
	end

	return a3 > (s7[a2 % 4 * 4 + a1 % 4 + 1] + 0.5) / 16
end

local function fn4(lg, a1, a2)
	lg.setColor(a1[1], a1[2], a1[3], a2 or 1)
end

local function fn5(lg, a1, a2, pixel)
	lg.rectangle("fill", a1 * pixel, a2 * pixel, pixel, pixel)
end

local function fn6(a1, pixel)
	return floor(a1 / pixel + 0.5)
end

local function fn7(a1, a2, a3, pixel)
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

local function fn8(angle)
	local v1 = floor(angle / s1 * 64 + 0.5) % 64
	local v2 = s8[v1]

	if v2 then
		return v2
	end

	local v3 = v1 / 64 * s1
	local cosA = cos(v3)
	local sinA = sin(v3)
	local list = {}
	local seen = {}

	for i = -8, 8 do
		for j = -8, 8 do
			local v4 = j * cosA + i * sinA
			local v5 = -j * sinA + i * cosA
			local v6 = s6[floor(v5 + 2.5) + 1]
			local v7 = floor(v4 + 6.5) + 1
			local v8 = v6 and v7 >= 1 and v6:sub(v7, v7) or "."

			if v8 ~= "." and v8 ~= "" then
				list[#list + 1] = {
					x = j,
					y = i,
					k = v8
				}
				seen[i * 64 + j] = true
			end
		end
	end

	local function fn17(a1, a2)
		local list2 = {}

		for k, item in ipairs(a1) do
			for i2 = -1, 1 do
				for i3 = -1, 1 do
					if (i3 ~= 0 or i2 ~= 0) and (a2 or i3 == 0 or i2 == 0) then
						local v11 = (item.y + i2) * 64 + item.x + i3

						if not seen[v11] then
							seen[v11] = true
							list2[#list2 + 1] = {
								x = item.x + i3,
								y = item.y + i2
							}
						end
					end
				end
			end
		end

		return list2
	end

	local v9 = fn17(list, false)
	local v10 = {
		cells = list,
		ring1 = v9,
		ring2 = fn17(v9, true)
	}

	s8[v1] = v10

	return v10
end

local function fn9(lg, a1, a2, angle, a3, pixel)
	local v1 = fn6(a1, pixel)
	local v2 = fn6(a2, pixel)
	local v3 = fn8(angle)

	if a3.glow and (a3.glowAlpha or 0.4) > 0 then
		fn4(lg, a3.glow, min(1, a3.glowAlpha or 0.4))

		for i, item in ipairs(v3.ring2) do
			fn5(lg, v1 + item.x, v2 + item.y, pixel)
		end
	end

	if a3.outline then
		fn4(lg, a3.outline)

		for j, item2 in ipairs(v3.ring1) do
			if fn3(v1 + item2.x, v2 + item2.y, a3.cover or 1) then
				fn5(lg, v1 + item2.x, v2 + item2.y, pixel)
			end
		end
	end

	for k, cell in ipairs(v3.cells) do
		if fn3(v1 + cell.x, v2 + cell.y, a3.cover or 1) then
			fn4(lg, a3.solid or a3.colors[cell.k])
			fn5(lg, v1 + cell.x, v2 + cell.y, pixel)
		end
	end
end

local function fn10(lg, a1, a2, pixel, a3, a4, a5, a6)
	if a3 < 0 then
		return
	end

	fn4(lg, a3 > 0 and a4 or a5)
	fn5(lg, a1, a2, pixel)

	for i = 1, a3 do
		fn4(lg, i >= 2 and i == a3 and a6 or a5)
		fn5(lg, a1 + i, a2, pixel)
		fn5(lg, a1 - i, a2, pixel)
		fn5(lg, a1, a2 + i, pixel)
		fn5(lg, a1, a2 - i, pixel)
	end
end

local function fn11(lg, a1, a2, pixel, a3, a4)
	fn4(lg, a4)

	for i, item in ipairs(a3) do
		for j = 1, 3 do
			if item:sub(j, j) == "y" then
				fn5(lg, a1 + j - 2, a2 + i - 2, pixel)
			end
		end
	end
end

local function fn12(fx)
	local elapsed = fx.t or 0
	local v1 = fx.dur and fx.dur - (fx.spinDuration or 0.8) or fx.flight or 0.25
	local dirX = fx.dirX or (fx.x or 0) - (fx.sx or 0)
	local dirY = fx.dirY or (fx.y or 0) - (fx.sy or 0)
	local dist = sqrt(dirX * dirX + dirY * dirY)

	if dist < 1e-06 then
		dirX, dirY, dist = 1, 0, 1
	end

	local v2 = sqrt(((fx.x or 0) - (fx.sx or fx.x or 0))^2 + ((fx.y or 0) - (fx.sy or fx.y or 0))^2)

	return fn1(elapsed / max(0.001, elapsed, v1)), dirX / dist, dirY / dist, v2, v1
end

local function fn13(fx, a1, a2, a3, a4, a5, fn)
	local elapsed = fx.t or 0
	local flight = (fx.state == "vortex" or elapsed >= (fx.flight or elapsed)) and (fx.flight or elapsed) or elapsed
	local speed = fx.speed or 220

	for i = max(0, floor((elapsed - a5) / a4)), floor(flight / a4) do
		local v1 = i * a4
		local v2 = elapsed - v1

		if a3 <= v1 and v1 <= flight and v2 >= 0 and v2 < a5 then
			local v3 = speed * (flight - v1)

			fn(i, v2 / a5, (fx.x or 0) - a1 * v3, (fx.y or 0) - a2 * v3)
		end
	end
end

local function fn14(lg, a1, a2, a3, pixel)
	local pull = a1.pull
	local target = pull and pull.target

	if not target or not target.x or not target.y or (pull.progress or 0) >= 1 or a2 > a3 * 0.8 then
		return
	end

	local v1 = (a1.x or 0) - target.x
	local v2 = (a1.y or 0) - target.y
	local dist = sqrt(v1 * v1 + v2 * v2)

	if dist < 12 then
		return
	end

	local v3 = v1 / dist
	local v4 = v2 / dist

	for i = 0, 2 do
		local v5 = (a2 / 0.26 + i / 3) % 1

		if v5 < 0.8 then
			local sinA = sin(v5 * math.pi) * 4 * (i == 1 and -1 or 1)
			local v6 = target.x + v1 * v5 - v4 * sinA
			local v7 = target.y + v2 * v5 + v3 * sinA

			for j = 0, 2 do
				fn4(lg, j == 0 and s2.light or j == 1 and s2.mid2 or s2.mid)
				fn5(lg, fn6(v6 - v3 * j * pixel, pixel), fn6(v7 - v4 * j * pixel, pixel), pixel)
			end
		end
	end
end

local function fn15(lg, fx, pixel)
	local v1, v2, v3, v4, v5 = fn12(fx)
	local elapsed = fx.t or 0
	local v6 = fx.x or 0
	local v7 = fx.y or 0
	local v8 = -v3
	local v9 = v2
	local angle = atan2(v3, v2)

	fn13(fx, v2, v3, v5 * 0.45, 0.07, 0.34, function(a1, a2, a3, a4)
		local v21 = (fn2(a1, 3) - 0.5) * 14
		local v22 = fn6(a3 + v8 * v21, pixel)
		local v23 = fn6(a4 + v9 * v21 - a2 * 10, pixel)

		if fn3(v22, v23, 1.2 - a2) then
			fn11(lg, v22, v23, pixel, s5[1 + floor(fn2(a1, 7) * 4)], a2 < 0.35 and s2.goldLight or a2 < 0.7 and s2.gold or s2.goldDeep)
		end
	end)

	if v1 > 0.12 then
		local v10 = min(v4, 8 + 50 * v1)
		local v11 = 1 + 5 * v1

		for i = 0, 1 do
			local v12

			for j = 5, v10 do
				local v13 = elapsed * 24 + i * math.pi - j * 0.21
				local sinA = sin(v13) * v11 * min(1, (j - 5) / 8)
				local v14 = fn6(v6 - v2 * j + v8 * sinA, pixel)
				local v15 = fn6(v7 - v3 * j + v9 * sinA, pixel)
				local v16 = v15 * 8192 + v14

				if v16 ~= v12 then
					v12 = v16

					local v17 = 1 - j / (v10 + 1)

					if fn3(v14, v15, v17 * 1.6) then
						local cosA = cos(v13) > 0

						fn4(lg, cosA and (v17 > 0.55 and s2.light or s2.mid2) or v17 > 0.55 and s2.mid or s2.deep)
						fn5(lg, v14, v15, pixel)
					end
				end
			end
		end
	end

	local v18 = floor(1 + v1 * 4)

	for k = v18, 1, -1 do
		local v19 = k * 5

		if v19 < v4 then
			fn9(lg, v6 - v2 * v19, v7 - v3 * v19, angle, {
				solid = k == 1 and s2.mid2 or k == 2 and s2.mid or s2.deep,
				cover = (1 - k / (v18 + 1)) * 0.9
			}, pixel)
		end
	end

	local v20 = v1 > 0.85 and floor(elapsed / 0.06) % 2 == 0

	fn9(lg, v6, v7, angle, {
		colors = v20 and s4 or s3,
		outline = v1 < 0.3 and s2.ink or v1 < 0.6 and s2.deep or v1 < 0.85 and s2.mid2 or s2.light,
		glow = v1 > 0.55 and s2.mid2 or nil,
		glowAlpha = (v1 - 0.55) / 0.45 * 0.5
	}, pixel)

	if v1 > 0.7 then
		fn10(lg, fn6(v6 + v2 * 7 * pixel, pixel), fn6(v7 + v3 * 7 * pixel, pixel), pixel, floor(elapsed / 0.05) % 3 == 0 and 2 or 1, s2.core, s2.light, s2.mid2)
	end
end

local function fn16(lg, fx, pixel, a1, a2)
	local v1 = fx.x or 0
	local v2 = fx.y or 0
	local v3 = 1 - (1 - fn1(a1 / 0.12))^3
	local v4 = fn1((a1 - (a2 - 0.2)) / 0.2)
	local v5 = 1 - fn1((a1 - (a2 - 0.06)) / 0.06)
	local v6 = a1 * (11 + 12 * a1)
	local half = fx.cover and fx.cover.half or fx.bodyHalf or 14
	local v7 = min(1.6, max(1, half / 14))
	local v8 = v2 + half - 1
	local v9 = v2 - half - 3
	local v10 = 1 - 0.8 * v4 * v4

	local function fn17(a3)
		for i = 0, 1 do
			local v13

			for j = 0, 96 do
				local v14 = j / 96
				local v15 = v6 + i * math.pi + v14 * 1.3 * s1
				local sinA = sin(v15) > 0

				if v14 <= v3 and sinA == a3 then
					local v16 = (8 + 12 * v14) * v7 * v10
					local v17 = v8 + (v9 - v8) * v14
					local v18 = v17 + (v2 - v17) * v4 * v4
					local v19 = fn6(v1 + cos(v15) * v16, pixel)
					local v20 = fn6(v18 + sin(v15) * v16 * 0.32, pixel)
					local v21 = v20 * 8192 + v19

					if v21 ~= v13 then
						v13 = v21

						if fn3(v19, v20, v5) and (sinA or not fn7(fx, v19, v20, pixel)) then
							local v22 = v3 - v14 < 0.07
							local v23

							if v4 > 0.55 then
								v23 = sinA and s2.core or s2.light
							elseif v22 then
								v23 = s2.goldLight
							elseif sinA then
								v23 = v14 > 0.6 and s2.core or v14 > 0.25 and s2.light or s2.mid2
							else
								v23 = v14 > 0.5 and s2.mid2 or s2.mid
							end

							fn4(lg, v23)
							fn5(lg, v19, v20, pixel)

							if sinA and v4 <= 0.55 then
								fn4(lg, v22 and s2.gold or s2.mid2)
								fn5(lg, v19, v20 + 1, pixel)
							end
						end
					end
				end
			end
		end
	end

	local function fn18(a3)
		for i = 0, 5 do
			local v13 = (a1 / 0.42 + i / 6) % 1
			local v14 = v6 * 0.7 + i * 2.1 + v13 * 1.3 * s1
			local sinA = sin(v14) > 0

			if sinA == a3 and v4 < 0.5 and v13 <= v3 then
				local v15 = (10 + 12 * v13) * v7 * v10
				local v16 = fn6(v1 + cos(v14) * v15, pixel)
				local v17 = fn6(v8 + (v9 - v8) * v13 + sin(v14) * v15 * 0.32, pixel)

				if sinA or not fn7(fx, v16, v17, pixel) then
					fn10(lg, v16, v17, pixel, floor((a1 + i * 0.05) / 0.06) % 3 == 1 and 1 or 0, s2.goldLight, s2.gold, s2.goldDeep)
				end
			end
		end
	end

	fn17(false)
	fn18(false)
	fn14(lg, fx, a1, a2, pixel)
	fn9(lg, v1, v2, v6 * 1.35, {
		colors = (a1 < 0.06 or v4 > 0.7) and s4 or s3,
		outline = s2.deep,
		cover = v5
	}, pixel)
	fn17(true)
	fn18(true)

	local v11 = fn6(v1, pixel)
	local v12 = fn6(v2, pixel)

	if a1 < 0.1 then
		fn10(lg, v11, v12, pixel, 3 - floor(a1 / 0.035), s2.core, s2.light, s2.mid2)
	end

	if v4 > 0.75 and v5 > 0 then
		fn10(lg, v11, v12, pixel, v4 > 0.9 and 3 or 2, s2.core, s2.goldLight, s2.gold)
	end
end

function M.draw(fx)
	if fx.finished then
		return
	end

	local lg = love.graphics
	local pixel = fx.pixel or 2
	local elapsed = fx.t or 0
	local flight = fx.flight or 0.25

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	if fx.state == "vortex" or not fx.state and flight <= elapsed then
		fn16(lg, fx, pixel, max(0, elapsed - flight), fx.spinDuration or 0.8)
	else
		fn15(lg, fx, pixel)
	end

	lg.pop()
end

return M
