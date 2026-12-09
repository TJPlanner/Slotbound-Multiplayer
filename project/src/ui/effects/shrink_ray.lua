-- Submodule: src.ui.effects.shrink_ray

local abyssal_ray = require("src.ui.effects.abyssal_ray")
local moon_bolt = require("src.ui.effects.moon_bolt")

local M = setmetatable({}, {
	__index = function(a1, a2)
		return require("src.game.projectiles").shrink_ray[a2]
	end
})
local floor = math.floor
local max = math.max
local min = math.min
local abs = math.abs
local sin = math.sin
local cos = math.cos
local sqrt = math.sqrt
local s1 = math.pi * 2

local function fn1(a1, a2, a3)
	return {
		min(1, (a1 + 0.25) / 255),
		min(1, (a2 + 0.25) / 255),
		min(1, (a3 + 0.25) / 255)
	}
end

local s2 = {
	ink = fn1(43, 41, 40),
	night = fn1(57, 0, 115),
	deep = fn1(115, 16, 173),
	purple = fn1(147, 67, 217),
	light = fn1(174, 98, 240),
	lilac = fn1(198, 141, 247),
	white = fn1(255, 255, 255),
	gold = fn1(240, 213, 10),
	yellow = fn1(247, 247, 87),
	gem = fn1(235, 209, 10),
	orange = fn1(224, 145, 40),
	ember = fn1(224, 84, 13),
	red = fn1(208, 16, 0),
	blood = fn1(144, 16, 0)
}

M.P = s2
M.IMPACT, M.FLASH = 0.5, 0.22

local function fn2()
	return abyssal_ray
end

local function fn3(a1)
	love.graphics.setColor(a1[1], a1[2], a1[3], 1)
end

local function fn4(lg, a1, a2, a3)
	fn2().cell(lg, a1, a2, a3)
end

local function fn5(a1)
	local sinA = sin(a1 * 12.9898 + 78.233) * 43758.5453

	return sinA - floor(sinA)
end

function M.begin(lg)
	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")
end

function M.since(ctx)
	return ctx.hitT and (ctx.t or 0) - ctx.hitT
end

function M.beam(ctx, a1)
	local v1, v2 = fn2().cellOf(a1, ctx.x, ctx.y)
	local v3 = max(abs(v1), abs(v2))
	local elapsed = ctx.t or 0
	local v4 = 0
	local v5 = min(1, elapsed / 0.06)

	if ctx.state == "fade" then
		local v6 = min(1, (elapsed - (ctx.endT or elapsed)) / M.FADE)

		v4, v5 = floor(v3 * v6 * v6 + 0.5), 1 - v6
	elseif ctx.state == "mark" then
		v4, v5 = v3 + 1, 0
	end

	return v1, v2, v3, v4, v5
end

function M.at(a1, a2, a3, a4, a5)
	local v1 = a3 > 0 and floor(a1 * a4 / a3 + 0.5) or 0
	local v2 = a3 > 0 and floor(a2 * a4 / a3 + 0.5) or 0

	if abs(a1) >= abs(a2) then
		return v1, v2 + (a5 or 0)
	end

	return v1 + (a5 or 0), v2
end

function M.band(lg, a1, a2, a3, a4, a5, a6, a7, a8)
	if a7 < 0 or a6 < a5 then
		return
	end

	fn3(a8)

	for i = max(0, a5), min(a4, a6) do
		for j = -a7, a7 do
			local v1, v2 = M.at(a2, a3, a4, i, j)

			fn4(lg, a1, v1, v2)
		end
	end
end

function M.flash(lg, a1, elapsed, a2, a3, a4)
	if elapsed >= M.FLASH then
		return
	end

	local v1 = elapsed / M.FLASH
	local v2 = floor((1 - v1) * 4 + 0.5)

	fn2().star(lg, a1, 0, 0, v2, a3, a2)

	if v2 > 1 then
		fn2().star(lg, a1, 0, 0, v2 - 2, a2, nil, true)
	end

	fn3(a2)
	fn4(lg, a1, 0, 0)
	fn2().ring(lg, a1, 0, 0, 2 + floor(v1 * 5), 1, a4, 0.8)
end

function M.head(ctx)
	return ctx.mx or ctx.x, (ctx.my or ctx.y) - (ctx.half or 16)
end

function M.markLeft(ctx)
	return ctx.shrink and (ctx.shrink.dur or 0) or 0
end

function M.drawGolden(ctx)
	local lg = love.graphics
	local pixel = ctx.pixel or 2

	M.begin(lg)

	local v1 = moon_bolt.grid(ctx.ox, ctx.oy, pixel)
	local elapsed = ctx.t or 0
	local v2, v3, v4, v5, v6 = M.beam(ctx, v1)

	if v6 > 0 then
		local v7 = floor(elapsed * 30) % 2 == 0
		local v8 = v6 > 0.66 and 2 or v6 > 0.33 and 1 or 0

		M.band(lg, v1, v2, v3, v4, v5, v4, v8, v7 and s2.gold or s2.orange)
		M.band(lg, v1, v2, v3, v4, v5, v4, v8 - 1, s2.yellow)
		M.band(lg, v1, v2, v3, v4, v5, v4, 0, v6 > 0.5 and s2.white or s2.yellow)

		for i = 0, 12 do
			local v9 = i * 0.07
			local v10 = (elapsed - v9) / 0.25

			if v10 >= 0 and v10 <= 1 and v9 <= (ctx.hitT or elapsed) then
				local v11 = floor(v10 * v4 + 0.5)

				if v5 <= v11 then
					local v12 = floor(5 - v10 * 3 + 0.5)

					fn3(v10 < 0.5 and s2.gold or s2.orange)

					for j = -v12, v12 do
						if abs(j) >= v12 - 1 then
							local v13, v14 = M.at(v2, v3, v4, v11, j)

							fn4(lg, v1, v13, v14)

							if abs(j) == v12 then
								local v15, v16 = M.at(v2, v3, v4, v11 + 1, j)

								fn4(lg, v1, v15, v16)
							end
						end
					end
				end
			end
		end
	end

	M.flash(lg, v1, elapsed, s2.white, s2.yellow, s2.gold)

	local v17 = M.since(ctx)

	if v17 and v17 < M.IMPACT and not ctx.lost then
		local v18 = moon_bolt.grid(ctx.x, ctx.y, pixel)
		local v19 = v17 / M.IMPACT
		local v20 = floor(11 - min(1, v19 / 0.6) * 8 + 0.5)

		if v19 < 0.75 then
			fn2().ring(lg, v18, 0, 0, v20, 1, v19 < 0.3 and s2.yellow or s2.gold)
		end

		if v19 < 0.6 then
			fn2().ring(lg, v18, 0, 0, v20 + 2, 1, s2.orange, 0.8)
		end

		for k = 0, 7 do
			local v21 = k / 8 * s1 + 0.2
			local v22 = 12 * (1 - min(1, v19 / 0.55))

			if v22 > 1 then
				fn3(k % 2 == 0 and s2.white or s2.yellow)
				fn4(lg, v18, floor(cos(v21) * v22 + 0.5), floor(sin(v21) * v22 * 0.8 + 0.5))
			end
		end

		if v19 > 0.5 and v19 < 0.75 then
			fn2().disc(lg, v18, 0, 0, 2, s2.yellow)
			fn3(s2.white)
			fn4(lg, v18, 0, 0)
		end
	end

	if ctx.state ~= "beam" and ctx.shrink and not ctx.lost and (M.markLeft(ctx) > 0.3 or floor(elapsed * 10) % 2 == 0) then
		local v23, v24 = M.head(ctx)
		local v25 = moon_bolt.grid(v23, v24, pixel)

		for i2 = 0, 2 do
			local v26 = elapsed * 4 + i2 / 3 * s1

			fn3(i2 == 0 and s2.yellow or i2 == 1 and s2.gold or s2.orange)
			fn4(lg, v25, floor(cos(v26) * 5 + 0.5), -2 + floor(sin(v26) * 1.6 + 0.5))
		end
	end

	lg.pop()
end

local s3 = {
	".Y...Y...Y.",
	".YY.YGY.YY.",
	"GYYYGRGYYYG",
	"GGYGGGGGYGG",
	"OGGGGGGGGGO",
	"OOOOOOOOOOO"
}
local s4 = {
	"Y.Y.Y",
	"GYRYG",
	"OOOOO"
}
local s5 = {
	Y = s2.yellow,
	G = s2.gold,
	R = s2.red,
	O = s2.orange,
	W = s2.white
}

local function fn6(lg, a1, a2, a3, a4, a5)
	local count = #a2
	local v1 = #a2[1]
	local v2 = floor(v1 / 2)

	for i = 1, count do
		for j = 1, v1 do
			local v3 = (a5 or s5)[a2[i]:sub(j, j)]

			if v3 then
				fn3(v3)
				fn4(lg, a1, j - 1 - v2 + a3, i - count + a4)
			end
		end
	end
end

function M.drawCrown(ctx)
	local lg = love.graphics
	local pixel = ctx.pixel or 2

	M.begin(lg)

	local v1 = moon_bolt.grid(ctx.ox, ctx.oy, pixel)
	local elapsed = ctx.t or 0
	local v2, v3, v4, v5, v6 = M.beam(ctx, v1)

	if v6 > 0 then
		local v7 = v6 > 0.66 and 3 or v6 > 0.33 and 2 or 1

		M.band(lg, v1, v2, v3, v4, v5, v4, v7, s2.gold)
		M.band(lg, v1, v2, v3, v4, v5, v4, v7 - 1, s2.deep)
		M.band(lg, v1, v2, v3, v4, v5, v4, v7 - 2, floor(elapsed * 24) % 2 == 0 and s2.purple or s2.light)
		M.band(lg, v1, v2, v3, v4, v5, v4, 0, v6 > 0.5 and s2.white or s2.lilac)

		for i = 0, 14 do
			local v8 = i * 0.09
			local v9 = (elapsed - v8) / 0.3

			if v9 >= 0 and v9 <= 1 and v8 <= (ctx.hitT or elapsed) then
				local v10 = floor(v9 * v4 + 0.5)

				if v5 <= v10 and v10 <= v4 then
					local v11, v12 = M.at(v2, v3, v4, v10, 0)

					fn3(s2.yellow)
					fn4(lg, v1, v11 - 1, v12)
					fn4(lg, v1, v11 + 1, v12)
					fn4(lg, v1, v11, v12 - 1)
					fn4(lg, v1, v11, v12 + 1)
					fn3(s2.white)
					fn4(lg, v1, v11, v12)
				end
			end
		end
	end

	if elapsed < M.FLASH + 0.08 then
		local v13 = elapsed / (M.FLASH + 0.08)

		fn2().ring(lg, v1, 0, 0, 2 + floor(v13 * 5), 1, v13 < 0.5 and s2.lilac or s2.purple, 0.8)

		if v13 < 0.8 then
			fn6(lg, v1, s4, 0, -3 - floor(v13 * 3))
		end

		fn3(s2.white)
		fn4(lg, v1, 0, 0)
	end

	local v14 = M.since(ctx)

	if v14 and v14 < M.IMPACT + 0.1 and not ctx.lost then
		local v15 = v14 / (M.IMPACT + 0.1)
		local v16, v17 = M.head(ctx)
		local v18 = moon_bolt.grid(v16, v17, pixel)
		local v19 = floor(max(0, 1 - v15 / 0.3)^2 * 10 + 0.5)

		if v15 < 0.85 then
			fn6(lg, v18, s3, 0, -v19 + (v15 > 0.3 and v15 < 0.4 and 1 or 0))
		end

		if v15 > 0.3 and v15 < 0.8 then
			local v20 = (v15 - 0.3) / 0.5
			local v21 = moon_bolt.grid(ctx.mx or ctx.x, ctx.footY or ctx.y, pixel)

			fn2().ring(lg, v21, 0, 0, 3 + floor(v20 * 9), 1, v20 < 0.5 and s2.light or s2.deep, 0.45)

			for j = 0, 5 do
				local v22 = j / 6 * s1

				fn3(v20 < 0.5 and s2.lilac or s2.purple)
				fn4(lg, v18, floor(cos(v22) * (4 + v20 * 8) + 0.5), floor(sin(v22) * (2 + v20 * 4) + 0.5) - 2)
			end
		end
	end

	if ctx.state ~= "beam" and ctx.shrink and not ctx.lost and (not v14 or v14 >= M.IMPACT) and (M.markLeft(ctx) > 0.3 or floor(elapsed * 10) % 2 == 0) then
		local v23, v24 = M.head(ctx)
		local v25 = moon_bolt.grid(v23, v24, pixel)

		fn6(lg, v25, s4, 0, -2 + floor(elapsed * 3) % 2)
	end

	lg.pop()
end

function M.drawHelix(ctx)
	local lg = love.graphics
	local pixel = ctx.pixel or 2

	M.begin(lg)

	local v1 = moon_bolt.grid(ctx.ox, ctx.oy, pixel)
	local elapsed = ctx.t or 0
	local v2, v3, v4, v5, v6 = M.beam(ctx, v1)

	if v6 > 0 then
		local v7 = 1 + 2 * v6

		for i = max(0, v5), v4 do
			if i % 2 == 0 then
				fn3(s2.white)

				local v8, v9 = M.at(v2, v3, v4, i, 0)

				fn4(lg, v1, v8, v9)
			end

			local v10 = i / 14 * s1 - elapsed * 18
			local v11 = floor(sin(v10) * v7 + 0.5)
			local v12 = floor(sin(v10 + math.pi) * v7 + 0.5)
			local cosA = cos(v10) > 0
			local v13, v14 = M.at(v2, v3, v4, i, v11)
			local v15, v16 = M.at(v2, v3, v4, i, v12)

			if cosA then
				fn3(s2.deep)
				fn4(lg, v1, v15, v16)
				fn3(s2.gold)
				fn4(lg, v1, v13, v14)
			else
				fn3(s2.orange)
				fn4(lg, v1, v13, v14)
				fn3(s2.light)
				fn4(lg, v1, v15, v16)
			end
		end
	end

	if elapsed < M.FLASH then
		local v17 = elapsed / M.FLASH

		for j = 0, 5 do
			local v18 = j / 6 * s1 + v17 * 6

			fn3(j % 2 == 0 and s2.yellow or s2.light)
			fn4(lg, v1, floor(cos(v18) * (1 + v17 * 4) + 0.5), floor(sin(v18) * (1 + v17 * 4) + 0.5))
		end

		fn3(s2.white)
		fn4(lg, v1, 0, 0)
	end

	local v19 = M.since(ctx)

	if v19 and v19 < M.IMPACT and not ctx.lost then
		local v20 = moon_bolt.grid(ctx.x, ctx.y, pixel)
		local v21 = v19 / M.IMPACT
		local v22 = 10 * (1 - min(1, v21 / 0.7)) + 2

		for k = 0, 23 do
			local v23 = k / 24
			local v24 = v23 * s1 * 1.5 + v21 * 9
			local v25 = v22 * (1 - v23 * 0.6)
			local v26 = floor(cos(v24) * v25 + 0.5)
			local v27 = floor(sin(v24) * v25 * 0.8 + 0.5)

			fn3(k % 2 == 0 and s2.gold or s2.purple)
			fn4(lg, v20, v26, v27)

			local v28 = floor(cos(v24 + math.pi) * v25 + 0.5)
			local v29 = floor(sin(v24 + math.pi) * v25 * 0.8 + 0.5)

			fn3(k % 2 == 0 and s2.light or s2.yellow)
			fn4(lg, v20, v28, v29)
		end

		if v21 > 0.6 and v21 < 0.85 then
			fn2().disc(lg, v20, 0, 0, 2, s2.lilac)
			fn2().star(lg, v20, 0, 0, 3, s2.yellow, s2.white)
		end
	end

	if ctx.state ~= "beam" and ctx.shrink and not ctx.lost and (not v19 or v19 >= M.IMPACT * 0.7) and (M.markLeft(ctx) > 0.3 or floor(elapsed * 10) % 2 == 0) then
		local v30 = moon_bolt.grid(ctx.mx or ctx.x, ctx.my or ctx.y, pixel)
		local v31 = elapsed * 5

		fn3(s2.gold)
		fn4(lg, v30, floor(cos(v31) * 6 + 0.5), floor(sin(v31) * 2 + 0.5))
		fn3(s2.light)
		fn4(lg, v30, floor(cos(v31 + math.pi) * 6 + 0.5), floor(sin(v31 + math.pi) * 2 + 0.5))
	end

	lg.pop()
end

local function fn7(lg, a1, a2, a3, a4, a5, a6, a7)
	fn3(a7)

	for i = 0, a6 - 1 do
		fn4(lg, a1, a2 + a4 * i, a3)
		fn4(lg, a1, a2, a3 + a5 * i)
	end
end

function M.drawCrimson(ctx)
	local lg = love.graphics
	local pixel = ctx.pixel or 2

	M.begin(lg)

	local v1 = moon_bolt.grid(ctx.ox, ctx.oy, pixel)
	local elapsed = ctx.t or 0
	local v2, v3, v4, v5, v6 = M.beam(ctx, v1)

	if v6 > 0 then
		local v7 = v6 > 0.5 and 2 or 1

		M.band(lg, v1, v2, v3, v4, v5, v4, v7, s2.ember)
		M.band(lg, v1, v2, v3, v4, v5, v4, v7 - 1, s2.orange)
		M.band(lg, v1, v2, v3, v4, v5, v4, 0, v6 > 0.5 and s2.yellow or s2.gold)

		for i = max(0, v5), v4 do
			if fn5(i + floor(elapsed * 20) * 7) > 0.82 then
				local v8 = (fn5(i * 3 + floor(elapsed * 20)) > 0.5 and 1 or -1) * (v7 + 1)

				fn3(fn5(i) > 0.5 and s2.red or s2.ember)

				local v9, v10 = M.at(v2, v3, v4, i, v8)

				fn4(lg, v1, v9, v10)
			end
		end

		for j = 0, 10 do
			local v11 = j * 0.1
			local v12 = (elapsed - v11) / 0.3

			if v12 >= 0 and v12 <= 1 and v11 <= (ctx.hitT or elapsed) then
				local v13 = floor(v12 * v4 + 0.5)

				if v5 <= v13 then
					local v14, v15 = M.at(v2, v3, v4, v13, 0)
					local v16 = {
						ox = v1.ox + v14 * v1.px,
						oy = v1.oy + v15 * v1.px,
						px = v1.px
					}
					local v17 = 4

					fn3(v12 < 0.6 and s2.red or s2.blood)

					for k = 0, 11 do
						if k % 2 == 0 then
							local v18 = k / 12 * s1

							fn4(lg, v16, floor(cos(v18) * 1.5 + 0.5), floor(sin(v18) * v17 + 0.5))
						end
					end
				end
			end
		end
	end

	M.flash(lg, v1, elapsed, s2.yellow, s2.orange, s2.red)

	local v19 = M.since(ctx)

	if v19 and v19 < M.IMPACT and not ctx.lost then
		local v20 = v19 / M.IMPACT
		local v21 = moon_bolt.grid(ctx.mx or ctx.x, ctx.my or ctx.y, pixel)
		local v22 = floor((ctx.half or 16) / pixel + 0.5)
		local v23 = max(4, floor(v22 * 0.8 + 0.5))
		local v24 = min(1, v20 / 0.45)
		local v25 = floor(v23 + 8 * (1 - v24) + 0.5)
		local v26 = floor(v22 + 6 * (1 - v24) + 0.5)

		if v20 < 0.85 then
			local v27 = v20 > 0.45 and v20 < 0.55 and s2.white or v20 < 0.45 and s2.yellow or s2.gold

			fn7(lg, v21, -v25, -v26, 1, 1, 4, v27)
			fn7(lg, v21, v25, -v26, -1, 1, 4, v27)
			fn7(lg, v21, -v25, v26, 1, -1, 4, v27)
			fn7(lg, v21, v25, v26, -1, -1, 4, v27)
		end

		if v20 > 0.45 and v20 < 0.9 then
			local v28 = (v20 - 0.45) / 0.45
			local v29 = floor(v22 * 0.7 + v28 * 6 + 0.5)

			fn3(v28 < 0.5 and s2.red or s2.blood)

			for i2 = 0, 23 do
				if i2 % 2 == 0 then
					local v30 = i2 / 24 * s1

					fn4(lg, v21, floor(cos(v30) * v29 + 0.5), floor(sin(v30) * v29 + 0.5))
				end
			end
		end
	end

	if ctx.state ~= "beam" and ctx.shrink and not ctx.lost and (not v19 or v19 >= M.IMPACT * 0.85) and (M.markLeft(ctx) > 0.3 or floor(elapsed * 10) % 2 == 0) then
		local v31 = moon_bolt.grid(ctx.mx or ctx.x, ctx.my or ctx.y, pixel)
		local v32 = floor((ctx.half or 16) / pixel + 0.5)
		local v33 = max(4, floor(v32 * 0.8 + 0.5))
		local v34 = floor(elapsed * 4) % 2 == 0 and s2.red or s2.ember

		fn7(lg, v31, -v33, -v32, 1, 1, 2, v34)
		fn7(lg, v31, v33, -v32, -1, 1, 2, v34)
		fn7(lg, v31, -v33, v32, 1, -1, 2, v34)
		fn7(lg, v31, v33, v32, -1, -1, 2, v34)
	end

	lg.pop()
end

M.PR = {
	ink = s2.ink,
	night = s2.night,
	deep = s2.deep,
	purple = s2.purple,
	light = s2.light,
	lilac = s2.lilac,
	white = s2.white,
	cream = fn1(255, 255, 223),
	yellow = s2.yellow,
	bronze = fn1(169, 137, 48),
	gem = fn1(218, 141, 39),
	orange = s2.orange,
	ember = s2.ember,
	red = s2.red,
	blood = s2.blood
}

local PR = M.PR

M.TITAN_IMPACT = 0.62

local s6 = {
	"......BBBBB......",
	"...BBBYYYYYBBB...",
	".BBYCCCCCCCCCYBB.",
	"BYCCCCPPPPPCCCCYB",
	"BYCCCPPLWLPPCCCYB",
	"BYCCCCPPPPPCCCCYB",
	".BBYCCCCCCCCCYBB.",
	"...BBBYYYYYBBB...",
	"......BBBBB......"
}
local s7 = {
	".BYYYB.",
	"YCPWPCY",
	".BYYYB."
}
local s8 = {
	B = PR.bronze,
	Y = PR.yellow,
	C = PR.cream,
	P = PR.purple,
	L = PR.lilac,
	W = PR.white
}

local function fn8(lg, a1, a2, a3, a4, a5)
	local count = #a2
	local v1 = #a2[1]
	local v2 = floor(count / 2)
	local v3 = floor(count / 2)
	local v4 = floor(a5 * v3 + 0.5)

	for i = 1, count do
		if v4 >= abs(i - 1 - v2) then
			local v5 = a2[i]

			for j = 1, v1 do
				local v6 = s8[v5:sub(j, j)]

				if v6 then
					fn3(v6)
					fn4(lg, a1, j - 1 - floor(v1 / 2) + a3, i - 1 - v2 + a4)
				end
			end
		end
	end

	if v4 == 0 then
		fn3(PR.bronze)

		for k = 1, v1 do
			if a2[v2 + 1]:sub(k, k) ~= "." then
				fn4(lg, a1, k - 1 - floor(v1 / 2) + a3, a4)
			end
		end
	end
end

local function fn9(ctx)
	return (ctx.index or 1) == 1, ctx.t or 0
end

local function fn10(lg, a1, a2, a3, a4, a5)
	if a3 < 0 then
		return
	end

	for i = -a2, a2 do
		local v1 = floor(a3 * (1 - (i / a2)^2) + 0.5)

		fn3(a4)
		fn4(lg, a1, i, -v1)
		fn4(lg, a1, i, v1)

		if a5 and a2 > abs(i) then
			fn3(a5)
			fn4(lg, a1, i, -v1 - 1)
			fn4(lg, a1, i, v1 + 1)
		end
	end
end

local function fn11(lg, a1, a2, a3, a4, a5, a6)
	for i = 0, a4 - 1 do
		local v1 = a5 + i / a4 * s1

		fn3(a6[i % #a6 + 1])
		fn4(lg, a1, floor(cos(v1) * a2 + 0.5), floor(sin(v1) * a2 * a3 + 0.5))
	end
end

local function fn12(ctx, a1)
	local mx = ctx.mx or ctx.x
	local my = ctx.my or ctx.y

	if a1 then
		my = my - (ctx.half or 16)
	end

	return moon_bolt.grid(mx, my, ctx.pixel or 2)
end

local function fn13(ctx, elapsed)
	return M.markLeft(ctx) > 0.3 or floor(elapsed * 10) % 2 == 0
end

function M.drawTitanEye(ctx)
	local lg = love.graphics
	local pixel = ctx.pixel or 2

	M.begin(lg)

	local v1 = moon_bolt.grid(ctx.ox, ctx.oy, pixel)
	local elapsed = ctx.t or 0
	local v2, v3, v4, v5, v6 = M.beam(ctx, v1)

	if v6 > 0 then
		local v7 = v6 > 0.75 and 3 or v6 > 0.5 and 2 or v6 > 0.25 and 1 or 0

		M.band(lg, v1, v2, v3, v4, v5, v4, v7, floor(elapsed * 30) % 2 == 0 and PR.bronze or PR.gem)
		M.band(lg, v1, v2, v3, v4, v5, v4, v7 - 1, PR.yellow)
		M.band(lg, v1, v2, v3, v4, v5, v4, v7 - 2, PR.cream)
		M.band(lg, v1, v2, v3, v4, v5, v4, 0, PR.white)

		for i = 0, 14 do
			local v8 = i * 0.06
			local v9 = (elapsed - v8) / 0.24

			if v9 >= 0 and v9 <= 1 and v8 <= (ctx.hitT or elapsed) then
				local v10 = floor(v9 * v4 + 0.5)

				if v5 <= v10 then
					local v11 = floor(7 - v9 * 4 + 0.5)

					fn3(v9 < 0.5 and PR.yellow or PR.gem)

					for j = -v11, v11 do
						if abs(j) >= v11 - 1 then
							local v12, v13 = M.at(v2, v3, v4, v10, j)

							fn4(lg, v1, v12, v13)

							local v14, v15 = M.at(v2, v3, v4, v10 + 1, j)

							fn4(lg, v1, v14, v15)
						end
					end
				end
			end
		end

		for k = max(0, v5), v4 do
			local v16 = fn5(k * 5 + floor(elapsed * 16))

			if v16 > 0.86 then
				local v17 = (fn5(k + floor(elapsed * 16) * 3) > 0.5 and 1 or -1) * (v7 + 1 + floor(v16 * 3))

				fn3(v16 > 0.93 and PR.white or PR.cream)

				local v18, v19 = M.at(v2, v3, v4, k, v17)

				fn4(lg, v1, v18, v19)
			end
		end
	end

	if fn9(ctx) and elapsed < 0.7 then
		local v20 = elapsed < 0.1 and elapsed / 0.1 or elapsed < 0.55 and 1 or max(0, 1 - (elapsed - 0.55) / 0.15)
		local v21 = max(0, 1 - elapsed / 0.35)

		if v21 > 0 then
			for i2 = 0, 7 do
				local v22 = i2 / 8 * s1
				local v23 = floor(4 + v21 * 6 + 0.5)

				fn3(i2 % 2 == 0 and PR.yellow or PR.cream)

				for i3 = 9, 9 + v23 do
					fn4(lg, v1, floor(cos(v22) * i3 + 0.5), floor(sin(v22) * i3 * 0.7 + 0.5) - 1)
				end
			end

			fn2().ring(lg, v1, 0, -1, 6 + floor((1 - v21) * 8), 1, PR.bronze, 0.7)
		end

		fn8(lg, v1, s6, 0, -1, v20)
	end

	local v24 = M.since(ctx)

	if v24 and v24 < M.TITAN_IMPACT and not ctx.lost then
		local v25 = v24 / M.TITAN_IMPACT
		local v26 = moon_bolt.grid(ctx.mx or ctx.x, ctx.my or ctx.y, pixel)
		local v27 = floor((ctx.half or 16) / pixel + 0.5)
		local v28 = min(1, v25 / 0.38)

		if not (v25 < 0.45) then
			local v29 = (v25 - 0.45) / 0.55
			local v30 = floor((1 - v29) * 9 + 0.5)

			fn2().star(lg, v26, 0, 0, v30, PR.yellow, PR.white)
			fn2().star(lg, v26, 0, 0, floor(v30 * 0.6), PR.cream, PR.white, true)
			fn2().ring(lg, v26, 0, 0, 3 + floor(v29 * 12), 1, v29 < 0.5 and PR.gem or PR.bronze, 0.8)

			if v29 < 0.4 then
				fn2().disc(lg, v26, 0, 0, 2, PR.cream)
				fn3(PR.white)
				fn4(lg, v26, 0, 0)
			end
		else
			fn10(lg, v26, v27 + 8, floor((v27 + 5) * (1 - v28 * v28) + 0.5), PR.yellow, PR.bronze)
			fn2().ring(lg, v26, 0, 0, floor(14 - v28 * 10 + 0.5), 1, PR.yellow)
			fn2().ring(lg, v26, 0, 0, floor(17 - v28 * 11 + 0.5), 1, PR.bronze, 0.85)

			for i4 = 0, 9 do
				local v31 = i4 / 10 * s1 + 0.3
				local v32 = 15 * (1 - v28)

				if v32 > 1 then
					fn3(i4 % 2 == 0 and PR.white or PR.cream)
					fn4(lg, v26, floor(cos(v31) * v32 + 0.5), floor(sin(v31) * v32 * 0.8 + 0.5))
				end
			end
		end
	end

	if ctx.state ~= "beam" and ctx.shrink and not ctx.lost and (not v24 or v24 >= M.TITAN_IMPACT * 0.6) and fn13(ctx, elapsed) then
		local v33 = fn12(ctx, true)
		local v34 = elapsed % 1.1 < 0.12

		fn8(lg, v33, s7, 0, -3 + floor(elapsed * 2.5) % 2, v34 and 0 or 1)
	end

	lg.pop()
end

function M.drawTitanPillar(ctx)
	local lg = love.graphics
	local pixel = ctx.pixel or 2

	M.begin(lg)

	local v1 = moon_bolt.grid(ctx.ox, ctx.oy, pixel)
	local elapsed = ctx.t or 0
	local v2, v3, v4, v5, v6 = M.beam(ctx, v1)

	if v6 > 0 then
		local v7 = v6 > 0.66 and 3 or v6 > 0.33 and 2 or 1

		M.band(lg, v1, v2, v3, v4, v5, v4, v7, PR.bronze)
		M.band(lg, v1, v2, v3, v4, v5, v4, v7 - 1, PR.deep)
		M.band(lg, v1, v2, v3, v4, v5, v4, v7 - 2, floor(elapsed * 24) % 2 == 0 and PR.purple or PR.light)
		M.band(lg, v1, v2, v3, v4, v5, v4, 0, v6 > 0.5 and PR.cream or PR.lilac)

		for i = 0, 14 do
			local v8 = i * 0.08
			local v9 = (elapsed - v8) / 0.28

			if v9 >= 0 and v9 <= 1 and v8 <= (ctx.hitT or elapsed) then
				local v10 = floor(v9 * v4 + 0.5)

				if v5 <= v10 and v10 <= v4 then
					local v11, v12 = M.at(v2, v3, v4, v10, 0)

					fn3(PR.yellow)

					for j = 1, 2 do
						fn4(lg, v1, v11 - j, v12)
						fn4(lg, v1, v11 + j, v12)
					end

					fn4(lg, v1, v11, v12 - 1)
					fn4(lg, v1, v11, v12 + 1)
					fn3(PR.white)
					fn4(lg, v1, v11, v12)
				end
			end
		end
	end

	if fn9(ctx) and elapsed < 0.6 then
		local v13 = elapsed / 0.6
		local v14 = floor(min(1, elapsed / 0.12) * 16 + 0.5)
		local v15 = v13 < 0.7 and 1 or 0

		for k = 1, v14 do
			fn3(PR.bronze)
			fn4(lg, v1, -v15 - 1, -k)
			fn4(lg, v1, v15 + 1, -k)
			fn3(k < v14 - 2 and PR.cream or PR.yellow)

			for i2 = -v15, v15 do
				fn4(lg, v1, i2, -k)
			end
		end

		fn3(PR.white)
		fn4(lg, v1, 0, -v14)
		fn2().ring(lg, v1, 0, 0, 3 + floor(v13 * 8), 1, v13 < 0.5 and PR.lilac or PR.purple, 0.7)
		fn2().star(lg, v1, 0, 0, floor((1 - v13) * 5 + 0.5), PR.yellow, PR.white)
	end

	local v16 = M.since(ctx)

	if v16 and v16 < M.TITAN_IMPACT + 0.1 and not ctx.lost then
		local v17 = v16 / (M.TITAN_IMPACT + 0.1)
		local mx = ctx.mx or ctx.x
		local v18 = (ctx.my or ctx.y) - (ctx.half or 16)
		local v19 = moon_bolt.grid(mx, ctx.footY or (ctx.my or ctx.y) + (ctx.half or 16), pixel)
		local v20 = moon_bolt.grid(mx, v18, pixel)
		local v21 = floor(((ctx.footY or (ctx.my or ctx.y) + (ctx.half or 16)) - v18) / pixel + 0.5)
		local v22 = min(1, v17 / 0.12)

		if v17 < 0.75 then
			local v23 = floor((1 - max(0, (v17 - 0.12) / 0.63)) * 3 + 0.5)
			local v24 = 34
			local v25 = -v24
			local v26 = floor(-v24 + v22 * (v24 + v21) + 0.5)

			for i3 = v25, v26 do
				fn3(PR.bronze)
				fn4(lg, v20, -v23 - 1, i3)
				fn4(lg, v20, v23 + 1, i3)

				for i4 = -v23, v23 do
					fn3(abs(i4) == 0 and PR.white or abs(i4) == 1 and PR.cream or PR.yellow)
					fn4(lg, v20, i4, i3)
				end
			end

			if v22 >= 1 then
				fn2().star(lg, v20, 0, -v24, 3, PR.cream, PR.white)
			end
		end

		if v17 > 0.1 then
			local v27 = (v17 - 0.1) / 0.9

			fn2().ring(lg, v19, 0, 0, 3 + floor(v27 * 14), 1, v27 < 0.4 and PR.yellow or PR.bronze, 0.42)

			if v27 < 0.6 then
				fn2().ring(lg, v19, 0, 0, 2 + floor(v27 * 8), 1, PR.cream, 0.42)
			end

			for i5 = 0, 7 do
				local v28 = -math.pi * (i5 + 0.5) / 8
				local v29 = 2 + v27 * 12

				fn3(i5 % 2 == 0 and PR.cream or PR.yellow)

				if v27 < 0.85 then
					fn4(lg, v19, floor(cos(v28) * v29 + 0.5), floor(sin(v28) * v29 * 0.8 + v27 * v27 * 6 + 0.5))
				end
			end
		end
	end

	if ctx.state ~= "beam" and ctx.shrink and not ctx.lost and (not v16 or v16 >= M.TITAN_IMPACT * 0.7) and fn13(ctx, elapsed) then
		local v30 = fn12(ctx, true)
		local v31 = floor(elapsed * 2.5) % 2

		fn11(lg, v30, 5, 0.3, 14, elapsed * 2, {
			PR.yellow,
			PR.bronze
		})
		fn3(PR.cream)
		fn4(lg, v30, 0, -3 + v31)
		fn3(PR.white)
		fn4(lg, v30, 0, -4 + v31)
	end

	lg.pop()
end

function M.drawTitanCollapse(ctx)
	local lg = love.graphics
	local pixel = ctx.pixel or 2

	M.begin(lg)

	local v1 = moon_bolt.grid(ctx.ox, ctx.oy, pixel)
	local elapsed = ctx.t or 0
	local v2, v3, v4, v5, v6 = M.beam(ctx, v1)

	if v6 > 0 then
		local v7 = v6 > 0.66 and 3 or v6 > 0.33 and 2 or 1

		M.band(lg, v1, v2, v3, v4, v5, v4, v7, PR.night)
		M.band(lg, v1, v2, v3, v4, v5, v4, v7 - 1, PR.deep)
		M.band(lg, v1, v2, v3, v4, v5, v4, v7 - 2, PR.purple)
		M.band(lg, v1, v2, v3, v4, v5, v4, 0, PR.lilac)

		local v8 = v7 + 1

		for i = max(0, v5), v4 do
			local v9 = i / 12 * s1 - elapsed * 20
			local v10 = floor(sin(v9) * v8 + 0.5)
			local v11 = floor(sin(v9 + math.pi) * v8 + 0.5)
			local v12, v13 = M.at(v2, v3, v4, i, v10)
			local v14, v15 = M.at(v2, v3, v4, i, v11)

			fn3(cos(v9) > 0 and PR.yellow or PR.bronze)
			fn4(lg, v1, v12, v13)
			fn3(cos(v9) > 0 and PR.light or PR.cream)
			fn4(lg, v1, v14, v15)
		end
	end

	if fn9(ctx) and elapsed < 0.5 then
		local v16 = elapsed / 0.5
		local v17 = 9 * (1 - v16)

		for j = 0, 11 do
			local v18 = j / 12 * s1 + v16 * 8

			fn3(j % 3 == 0 and PR.yellow or j % 3 == 1 and PR.lilac or PR.light)
			fn4(lg, v1, floor(cos(v18) * v17 + 0.5), floor(sin(v18) * v17 * 0.8 + 0.5))
		end

		fn2().disc(lg, v1, 0, 0, v16 < 0.5 and 2 or 1, PR.night)
		fn3(PR.lilac)
		fn4(lg, v1, 0, 0)

		if v16 > 0.3 then
			fn2().ring(lg, v1, 0, 0, 2 + floor((v16 - 0.3) * 14), 1, PR.purple, 0.8)
		end
	end

	local v19 = M.since(ctx)

	if v19 and v19 < M.TITAN_IMPACT and not ctx.lost then
		local v20 = v19 / M.TITAN_IMPACT
		local v21 = moon_bolt.grid(ctx.mx or ctx.x, ctx.my or ctx.y, pixel)
		local v22 = min(1, v20 / 0.5)

		if v20 < 0.55 then
			fn2().disc(lg, v21, 0, 0, floor(2 + (1 - v22) * 3 + 0.5), PR.night)
			fn3(PR.deep)
			fn4(lg, v21, 0, 0)
			fn11(lg, v21, 16 * (1 - v22) + 3, 0.8, 16, v20 * 10, {
				PR.lilac,
				PR.light
			})
			fn11(lg, v21, 12 * (1 - v22) + 2, 0.8, 12, -v20 * 12, {
				PR.yellow,
				PR.cream
			})
			fn11(lg, v21, 8 * (1 - v22) + 1, 0.8, 10, v20 * 14, {
				PR.purple,
				PR.lilac
			})
		else
			local v23 = (v20 - 0.55) / 0.45

			fn2().star(lg, v21, 0, 0, floor((1 - v23) * 8 + 0.5), PR.cream, PR.white)
			fn2().star(lg, v21, 0, 0, floor((1 - v23) * 5 + 0.5), PR.lilac, PR.white, true)
			fn2().ring(lg, v21, 0, 0, 2 + floor(v23 * 13), 1, v23 < 0.5 and PR.light or PR.deep, 0.85)
		end
	end

	if ctx.state ~= "beam" and ctx.shrink and not ctx.lost and (not v19 or v19 >= M.TITAN_IMPACT * 0.6) and fn13(ctx, elapsed) then
		local v24 = fn12(ctx, false)

		fn11(lg, v24, 7, 0.35, 6, elapsed * 3, {
			PR.lilac,
			PR.yellow
		})
	end

	lg.pop()
end

function M.draw(ctx)
	if ctx.finished or not ctx.ox then
		return
	end

	if ctx.style == "titan" then
		return M.drawTitanEye(ctx)
	end

	if ctx.style == "pillar" then
		return M.drawTitanPillar(ctx)
	end

	if ctx.style == "collapse" then
		return M.drawTitanCollapse(ctx)
	end

	if ctx.style == "crown" then
		return M.drawCrown(ctx)
	end

	if ctx.style == "helix" then
		return M.drawHelix(ctx)
	end

	if ctx.style == "crimson" then
		return M.drawCrimson(ctx)
	end

	return M.drawGolden(ctx)
end

return M
