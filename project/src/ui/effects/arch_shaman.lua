-- Submodule: src.ui.effects.arch_shaman

local moon_bolt = require("src.ui.effects.moon_bolt")
local howl_roar = require("src.ui.effects.howl_roar")

local M = {
	SPLASH_R = 26,
	STEP = 0.06
}
local floor = math.floor
local max = math.max
local min = math.min
local sin = math.sin
local cos = math.cos
local pi = math.pi
local abs = math.abs
local sqrt = math.sqrt
local exp = math.exp

local function fn1(a1)
	return {
		(tonumber(a1:sub(1, 2), 16) + 0.25) / 255,
		(tonumber(a1:sub(3, 4), 16) + 0.25) / 255,
		(tonumber(a1:sub(5, 6), 16) + 0.25) / 255
	}
end

local s1 = {
	red = fn1("DF3E23"),
	orange = fn1("FA6A0A"),
	amber = fn1("F9A31B"),
	yellow = fn1("FFD541"),
	pale = fn1("FFFC40"),
	smoke = fn1("9E8780"),
	soot = fn1("9C5D4A"),
	dusk = fn1("C2B8A6")
}

M.P = s1
M.SHOTS = {
	"muzzle_burst",
	"ember_trail",
	"smoke_trail",
	"spark_spray",
	"rings"
}
M.RUNES = {
	"ground_mark",
	"sky_ember",
	"staff_flare",
	"fire_splash",
	"plain"
}
M.SHOT, M.RUNE = "muzzle_burst", "ground_mark"

local STEP = M.STEP
local s2 = {
	s1.pale,
	s1.yellow,
	s1.amber,
	s1.orange,
	s1.red
}

local function fn2(a1)
	local sinA = sin(a1 * 12.9898 + 3.719) * 43758.5453

	return sinA - floor(sinA)
end

local function fn3(a1)
	love.graphics.setColor(a1[1], a1[2], a1[3], 1)
end

local function fn4(elapsed, a1)
	return elapsed and elapsed >= 0 and floor(elapsed / (a1 or STEP)) or nil
end

local function grid(a1, a2)
	return moon_bolt.grid(floor(a1 + 0.5), floor(a2 + 0.5), 2)
end

local function fn5(lg, a1, a2, a3)
	lg.rectangle("fill", a1.ox + (a2 - 0.5) * a1.px, a1.oy + (a3 - 0.5) * a1.px, a1.px, a1.px)
end

local function fn6(lg, a1, a2, a3, a4, a5)
	howl_roar.cloud(lg, a1, a2, a3, a4, a5, false)
end

local function fn7(lg, a1, a2, a3, a4, a5, a6, a7)
	a7 = a7 or 1

	for i = -floor(a4 * a7 + 0.5), floor(a4 * a7 + 0.5) do
		for j = -floor(a4 + 0.5), floor(a4 + 0.5) do
			local dist = sqrt(j * j + (i / a7)^2)

			if dist <= a4 + 0.2 then
				fn3(a6 and dist > a4 - 1 and a6 or a5)
				fn5(lg, a1, a2 + j, a3 + i)
			end
		end
	end
end

local function fn8(lg, a1, a2, a3, a4, a5, a6, a7, a8, a9)
	a8 = a8 or 1

	for i = -floor(a4 * a8 + 0.5), floor(a4 * a8 + 0.5) do
		for j = -floor(a4 + 0.5), floor(a4 + 0.5) do
			local dist = sqrt(j * j + (i / a8)^2)

			if dist <= a4 + 0.2 and a5 < dist and (not a9 or not (a9 > fn2(j * 7.3 + i * 3.1 + a4))) then
				fn3(dist > a4 - 1 and a6 or a7)
				fn5(lg, a1, a2 + j, a3 + i)
			end
		end
	end
end

local s3 = {
	{
		"...",
		"...",
		".d.",
		"dbd",
		"cac"
	},
	{
		".e.",
		".d.",
		"dcd",
		"cbc",
		"cac"
	},
	{
		"e..",
		".d.",
		"dc.",
		"cbd",
		"cac"
	},
	{
		"...",
		".e.",
		".d.",
		"dcd",
		".c."
	},
	{
		"...",
		"...",
		"...",
		".e.",
		".d."
	}
}
local s4 = {
	a = s1.pale,
	b = s1.yellow,
	c = s1.amber,
	d = s1.orange,
	e = s1.red
}

local function fn9(lg, a1, a2, a3, a4, a5)
	local v1 = s3[a4]

	if not v1 then
		return
	end

	for i = 1, 5 do
		for j = 1, 3 do
			local v2 = v1[i]:sub(a5 and 4 - j or j, a5 and 4 - j or j)

			if v2 ~= "." then
				fn3(s4[v2])
				fn5(lg, a1, a2 + j - 2, a3 - (5 - i))
			end
		end
	end
end

function M.splashR(a1, a2)
	local v1 = min(1, (a1 or 0) / max(0.001, a2 or 0.46) / 0.82)

	return 7 + 19 * (1 - (1 - v1) * (1 - v1))
end

local function fn10(lg, a1, a2, a3, a4)
	if a2 == 0 then
		fn7(lg, a1, 0, 0, max(1, a3 * 0.45), s1.pale)
	elseif a2 == 1 then
		fn7(lg, a1, 0, 0, max(1.5, a3 * 0.7), s1.yellow, s1.amber)
	elseif a2 == 2 then
		fn8(lg, a1, 0, 0, a3, a3 * 0.5, s1.orange, s1.amber, 1, 0.08)
	elseif a2 == 3 then
		fn8(lg, a1, 0, 0, a3, a3 * 0.7, s1.red, s1.orange, 1, 0.2)
	elseif a2 <= 7 then
		local v1 = {}
		local v2 = 6

		for i = 1, v2 do
			local v3 = (i + fn2(a4 + i) * 0.6) / v2 * 2 * pi
			local v4 = a3 * 0.85 + (a2 - 4) * 0.3

			v1[i] = {
				cos(v3) * v4,
				sin(v3) * v4 - (a2 - 4) * 0.6,
				max(1, a3 * 0.24)
			}
		end

		fn6(lg, a1, v1, s1.dusk, s1.smoke, a2 <= 5 and "fill" or a2 == 6 and "outline" or "specks")
	end
end

local function fn11(lg, unit, style)
	local v1 = fn4(unit.t)

	if not v1 then
		return
	end

	local dirX = unit.dirX or -1
	local dirY = unit.dirY or 0

	if style == "muzzle_burst" then
		local v2 = grid(unit.x0 + dirX * 6, unit.y0 + dirY * 6)

		if v1 == 0 then
			fn7(lg, v2, 0, 0, 1.5, s1.pale)
		elseif v1 == 1 then
			fn7(lg, v2, 0, 0, 2.5, s1.yellow, s1.amber)
		elseif v1 == 2 then
			fn8(lg, v2, 0, 0, 3.5, 1.5, s1.orange, s1.amber, 1, 0.25)
		elseif v1 == 3 then
			for i = 1, 6 do
				local v3 = fn2(i * 4.1) * 2 * pi
				local v4 = 3 + fn2(i * 9.3) * 2.5

				fn3(i % 2 == 0 and s1.orange or s1.red)
				fn5(lg, v2, floor(cos(v3) * v4 + 0.5), floor(sin(v3) * v4 + 0.5))
			end
		end
	elseif style == "ember_trail" then
		local v5 = grid(unit.x0, unit.y0)

		if v1 == 0 then
			fn7(lg, v5, 0, 0, 1.2, s1.yellow)
		elseif v1 == 1 then
			fn8(lg, v5, 0, 0, 2, 0.8, s1.orange, s1.amber, 1, 0.3)
		end
	elseif style == "smoke_trail" then
		local v6 = grid(unit.x0 - dirX * 4, unit.y0 - 2)
		local v7 = ({
			{
				"fill",
				{
					{
						0,
						0,
						1
					}
				}
			},
			{
				"fill",
				{
					{
						0,
						-0.5,
						1.6
					},
					{
						-dirX * 1.8,
						0.2,
						1.1
					}
				}
			},
			{
				"fill",
				{
					{
						-dirX * 0.6,
						-1,
						1.9
					},
					{
						-dirX * 2.4,
						-0.2,
						1.3
					}
				}
			},
			{
				"outline",
				{
					{
						-dirX * 0.8,
						-1.6,
						1.9
					},
					{
						-dirX * 2.8,
						-0.6,
						1.3
					}
				}
			},
			{
				"specks",
				{
					{
						-dirX,
						-2,
						1.9
					},
					{
						-dirX * 3,
						-1,
						1.3
					}
				}
			}
		})[v1 + 1]

		if v7 then
			fn6(lg, v6, v7[2], s1.dusk, s1.smoke, v7[1])
		end

		if v1 <= 1 then
			fn7(lg, grid(unit.x0, unit.y0), 0, 0, 1, v1 == 0 and s1.pale or s1.amber)
		end
	elseif style == "spark_spray" then
		local v8 = grid(unit.x0, unit.y0)

		if v1 <= 5 then
			for j = 1, 8 do
				local angle = math.atan2(dirY, dirX) + (fn2(j * 3.7) - 0.5) * 1.2
				local v9 = (4 + fn2(j * 5.9) * 5) * (1 - exp(-(unit.t or 0) * 7)) * 1.4

				fn3(s2[min(#s2, v1 + 1)])

				local v10 = floor(cos(angle) * v9 + 0.5)
				local v11 = floor(sin(angle) * v9 + 0.5)

				fn5(lg, v8, v10, v11)

				if v1 <= 2 then
					fn5(lg, v8, floor(cos(angle) * (v9 - 1) + 0.5), floor(sin(angle) * (v9 - 1) + 0.5))
				end
			end
		end
	end
end

local function fn12(lg, unit, a1, a2, fn)
	local v1 = -1

	for i, item in ipairs(unit.path or {}) do
		local v2 = floor(item.t / a1)

		if v2 ~= v1 then
			v1 = v2

			local v3 = fn4((unit.t or 0) - item.t)

			if v3 and v3 < a2 then
				fn(lg, item, v3, v2)
			end
		end
	end
end

local function fn13(lg, unit, style)
	local dirX = unit.dirX or -1
	local dirY = unit.dirY or 0

	if style == "ember_trail" then
		fn12(lg, unit, 0.035, 5, function(lg2, a1, a2, a3)
			local v1 = grid(a1.x - dirX * 7, a1.y - dirY * 7 + (fn2(a3 * 2.3) - 0.5) * 6)

			fn3(s2[min(#s2, a2 + 2)])
			fn5(lg2, v1, 0, floor(a2 / 2))

			if a2 <= 1 and a3 % 2 == 0 then
				fn5(lg2, v1, 1, floor(a2 / 2))
			end
		end)
	elseif style == "smoke_trail" then
		fn12(lg, unit, 0.07, 5, function(lg2, a1, a2, a3)
			local v1 = grid(a1.x - dirX * 8, a1.y - dirY * 8)
			local v2 = ({
				{
					"fill",
					0.8
				},
				{
					"fill",
					1.2
				},
				{
					"fill",
					1.4
				},
				{
					"outline",
					1.5
				},
				{
					"specks",
					1.5
				}
			})[a2 + 1]

			fn6(lg2, v1, {
				{
					0,
					-a2 * 0.4,
					v2[2]
				}
			}, s1.dusk, s1.smoke, v2[1])
		end)
	elseif style == "spark_spray" then
		fn12(lg, unit, 0.08, 4, function(lg2, a1, a2, a3)
			local v1 = grid(a1.x - dirX * 6, a1.y - dirY * 6)

			for i = -1, 1, 2 do
				fn3(s2[min(#s2, a2 + 2)])
				fn5(lg2, v1, floor(-dirX * a2 * 0.8 + 0.5), floor(i * (1 + a2) + 0.5))
			end
		end)
	end
end

local function fn14(fx)
	local dur = math.max(0.001, fx.dur or 0.46)
	local v1 = math.max(0, math.min(1, (fx.t or 0) / dur))
	local v2 = 1 - v1 * v1 * (3 - 2 * v1)
	local v3 = math.max(0, 1 - v1 / 0.18)
	local v4 = math.max(0, v2)

	if not (v4 > 0.02) or not fx.x or not fx.y then
		return
	end

	local lg = love.graphics
	local v5 = math.floor(fx.x + 0.5)
	local v6 = math.floor(fx.y + 0.5)

	lg.setBlendMode("add")

	local v7 = {
		0.976,
		0.639,
		0.106
	}
	local v8 = {
		1,
		0.5,
		0.08
	}
	local v9 = {
		1,
		0.82,
		0.36
	}
	local v10 = math.max(3, math.floor(9 - 4 * v1 + 0.5))

	lg.setColor(v9[1], v9[2], v9[3], math.min(1, 0.45 + v3 * 0.75) * v4)
	lg.rectangle("fill", v5 - math.floor(v10 / 2), v6 - math.floor(v10 / 2), v10, v10)
	lg.setColor(v7[1], v7[2], v7[3], v4 * 0.34)
	lg.circle("fill", v5, v6, 9 + 3 * v3)

	local v11 = math.min(1, v1 / 0.82)
	local v12 = math.max(6, math.floor(7 + 19 * (1 - (1 - v11) * (1 - v11)) + 0.5))

	lg.setLineWidth(3)
	lg.setColor(v7[1], v7[2], v7[3], v4 * 0.72)
	lg.circle("line", v5, v6, v12)
	lg.setLineWidth(1)
	lg.setColor(v9[1], v9[2], v9[3], v4 * 0.38)
	lg.circle("line", v5, v6, math.max(4, v12 - 4))

	local v13 = math.max(0, math.min(1, (v1 - 0.16) / 0.68))

	if v13 > 0 then
		lg.setLineWidth(2)
		lg.setColor(v8[1], v8[2], v8[3], (1 - v13) * v4 * 0.58)
		lg.circle("line", v5, v6, math.floor(9 + 15 * v13 + 0.5))
	end

	lg.setLineWidth(1)

	local v14 = {
		{
			-12,
			-4,
			1
		},
		{
			10,
			-6,
			2
		},
		{
			-7,
			9,
			2
		},
		{
			12,
			7,
			1
		},
		{
			0,
			-13,
			1
		},
		{
			-14,
			2,
			2
		},
		{
			6,
			13,
			1
		},
		{
			-2,
			12,
			2
		}
	}

	for i = 1, #v14 do
		local v15 = v14[i]
		local v16 = 0.4 + 0.44 * v11
		local v17 = math.floor(v5 + v15[1] * v16 + 0.5)
		local v18 = math.floor(v6 + v15[2] * v16 + 0.5)
		local v19 = v15[3] or 2
		local v20 = v4 * (i % 2 == 0 and 0.62 or 0.8)

		lg.setColor(v7[1], v7[2], v7[3], v20)
		lg.rectangle("fill", v17 - math.floor(v19 / 2), v18 - math.floor(v19 / 2), v19, v19)

		if i % 3 == 0 then
			lg.setColor(v9[1], v9[2], v9[3], v20 * 0.55)
			lg.rectangle("fill", v17, v18, 1, 1)
		end
	end
end

function M.drawSplash(fx, a1)
	a1 = a1 or fx.style or M.SHOT

	if not fx or not fx.x or not fx.y or fx.finished then
		return
	end

	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	if a1 == "rings" then
		fn14(fx)
		lg.pop()

		return
	end

	local elapsed = fx.t or 0
	local v1 = fn4(elapsed)
	local v2 = M.splashR(v1 * STEP, fx.dur) / 2
	local v3 = grid(fx.x, fx.y)
	local v4 = floor(fx.x * 3 + fx.y * 7)

	if a1 == "muzzle_burst" then
		fn10(lg, v3, v1, v2, v4)
	elseif a1 == "ember_trail" then
		if v1 <= 1 then
			fn7(lg, v3, 0, 0, v1 == 0 and 1.5 or 2, v1 == 0 and s1.pale or s1.yellow, s1.amber)
		end

		for i = 1, 8 do
			local v5 = (i + fn2(v4 + i * 1.7) * 0.7) / 8 * 2 * pi
			local v6 = 4 + 9 * fn2(v4 + i * 4.3)
			local v7 = 0

			for j = 0, 7 do
				if v6 <= M.splashR(j * STEP, fx.dur) / 2 then
					v7 = j

					break
				end
			end

			local v8 = v1 - v7 + 1

			if v8 >= 1 and v8 <= 5 then
				fn9(lg, v3, floor(cos(v5) * v6 + 0.5), floor(sin(v5) * v6 * 0.7 + 0.5), v8, i % 2 == 0)
			end
		end
	elseif a1 == "smoke_trail" then
		if v1 <= 1 then
			fn7(lg, v3, 0, 0, v1 == 0 and 2 or 1.5, v1 == 0 and s1.amber or s1.orange)
		end

		if v1 >= 1 and v1 <= 8 then
			local v9 = {}

			for k = 1, 7 do
				local v10 = (k + fn2(v4 + k) * 0.5) / 7 * 2 * pi

				v9[k] = {
					cos(v10) * v2,
					sin(v10) * v2 * 0.8 - max(0, v1 - 5) * 0.5,
					max(1, 0.2 * v2 + 0.5)
				}
			end

			fn6(lg, v3, v9, s1.dusk, s1.smoke, v1 <= 5 and "fill" or v1 <= 6 and "outline" or "specks")
		end
	elseif a1 == "spark_spray" then
		if v1 <= 1 then
			fn7(lg, v3, 0, 0, v1 == 0 and 2 or 1.2, s1.pale, v1 == 0 and s1.yellow or nil)
		end

		if v1 <= 8 then
			for i2 = 1, 16 do
				local v11 = fn2(v4 + i2 * 2.9) * 2 * pi
				local v12 = 13 * (0.55 + 0.45 * fn2(v4 + i2 * 6.1)) * (M.splashR(v1 * STEP, fx.dur) - 7) / 19
				local v13 = floor(cos(v11) * v12 + 0.5)
				local v14 = floor(sin(v11) * v12 * 0.8 + 0.5)

				fn3(s2[min(#s2, floor(v1 / 2) + 1)])
				fn5(lg, v3, v13, v14)

				if v1 <= 3 then
					fn5(lg, v3, floor(cos(v11) * (v12 - 1) + 0.5), floor(sin(v11) * (v12 - 1) * 0.8 + 0.5))
				end
			end
		end
	end

	lg.pop()
end

local function fn15(lg, unit, a1)
	local elapsed = unit.t or 0

	if a1 == "ground_mark" then
		local v1 = grid(unit.tx, unit.groundY)

		if unit.impactT then
			local v2 = fn4(elapsed - unit.impactT)

			if v2 == 0 then
				fn7(lg, v1, 0, 0, 5, s1.yellow, s1.amber, 0.42)
			elseif v2 and v2 <= 7 then
				local v3 = grid(unit.tx, unit.groundY - 8)

				fn10(lg, v3, v2, 6, floor(unit.tx))
			end
		end
	elseif a1 == "sky_ember" then
		local v4 = fn4(elapsed)

		if v4 and v4 <= 7 then
			fn10(lg, grid(unit.tx, unit.spawnY + 20), v4, 5, floor(unit.tx) + 5)
		end

		if unit.fallT and not unit.impactT then
			fn12(lg, unit, 0.05, 5, function(lg2, a2, a3, a4)
				local v24 = grid(a2.x + (fn2(a4 * 3.3) - 0.5) * 14, a2.y - 40 - a3 * 3)

				fn3(s2[min(#s2, a3 + 2)])
				fn5(lg2, v24, 0, 0)
			end)
		end

		if unit.impactT then
			local v5 = fn4(elapsed - unit.impactT)
			local v6 = v5 and ({
				{
					"fill",
					1.2
				},
				{
					"fill",
					1.8
				},
				{
					"fill",
					2.2
				},
				{
					"fill",
					2.4
				},
				{
					"outline",
					2.5
				},
				{
					"specks",
					2.5
				}
			})[v5 + 1]

			if v6 then
				local v7 = grid(unit.tx, unit.groundY - 2)

				fn6(lg, v7, {
					{
						-3 - v5 * 0.8,
						-1 - v5 * 0.3,
						v6[2]
					},
					{
						3 + v5 * 0.8,
						-1 - v5 * 0.3,
						v6[2]
					}
				}, s1.dusk, s1.smoke, v6[1])
			end
		end
	elseif a1 == "staff_flare" then
		if unit.staffX then
			local v8 = 0.22

			if elapsed < v8 then
				local v9 = elapsed / v8
				local v10 = 1 - (1 - v9) * (1 - v9)
				local v11 = unit.staffX + (unit.tx - unit.staffX) * v10
				local v12 = unit.staffY + (unit.spawnY + 20 - unit.staffY) * v10 - sin(v9 * pi) * 18
				local v13 = grid(v11, v12)

				fn7(lg, v13, 0, 0, 1.2, s1.pale, s1.yellow)

				for i = 1, 5 do
					local v14 = max(0, v9 - i * 0.05)
					local v15 = 1 - (1 - v14) * (1 - v14)
					local v16 = unit.staffX + (unit.tx - unit.staffX) * v15
					local v17 = unit.staffY + (unit.spawnY + 20 - unit.staffY) * v15 - sin(v14 * pi) * 18

					fn3(s2[min(#s2, i)])
					lg.rectangle("fill", floor(v16 / 2 + 0.5) * 2 - 1, floor(v17 / 2 + 0.5) * 2 - 1, 2, 2)
				end
			else
				local v18 = fn4(elapsed - v8)
				local v19 = grid(unit.tx, unit.spawnY + 20)

				if v18 == 0 then
					fn7(lg, v19, 0, 0, 2.5, s1.yellow, s1.amber)
				elseif v18 == 1 then
					fn8(lg, v19, 0, 0, 3.5, 1.5, s1.orange, s1.amber, 1, 0.3)
				end
			end
		end
	elseif a1 == "fire_splash" and unit.impactT then
		local v20 = fn4(elapsed - unit.impactT)
		local v21 = grid(unit.tx, unit.groundY)

		for j = 1, 4 do
			local v22 = v20 and v20 - (j - 1) + 1 or 0

			if v22 >= 1 and v22 <= 5 then
				fn9(lg, v21, -(3 + j * 3), 0, v22, false)
				fn9(lg, v21, 3 + j * 3, 0, v22, true)
			end
		end

		local v23 = v20 and ({
			[3] = {
				"fill",
				1.6
			},
			[4] = {
				"fill",
				2.2
			},
			[5] = {
				"fill",
				2.6
			},
			[6] = {
				"fill",
				2.8
			},
			[7] = {
				"outline",
				2.8
			},
			[8] = {
				"specks",
				2.8
			}
		})[v20 + 1]

		if v23 then
			fn6(lg, grid(unit.tx, unit.groundY - 18 - v20 * 2), {
				{
					0,
					0,
					v23[2]
				},
				{
					-2.6,
					1.2,
					v23[2] * 0.7
				},
				{
					2.6,
					1.2,
					v23[2] * 0.7
				}
			}, s1.dusk, s1.smoke, v23[1])
		end
	end
end

local function fn16(lg, a1)
	if a1.impactT or a1.finished then
		return
	end

	local v1 = grid(a1.tx, a1.groundY)
	local v2 = 3 + floor(min(1, (a1.t or 0) / 1.3) * 6 + 0.5)

	fn8(lg, v1, 0, 0, v2, v2 - 1, s1.orange, s1.orange, 0.42)
	fn8(lg, v1, 0, 0, v2 - 2, v2 - 3, s1.red, s1.red, 0.42, 0.35)
end

function M.drawGround(bf)
	local lg = love.graphics

	for i, item in ipairs(bf and bf.vfx or {}) do
		if item.kind == "arch_rune" and (item.style or M.RUNE) == "ground_mark" then
			lg.push("all")
			lg.setShader()
			lg.setBlendMode("alpha", "alphamultiply")
			fn16(lg, item)
			lg.pop()
		end
	end
end

function M.draw(unit)
	if not unit or unit.finished then
		return
	end

	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	if unit.kind == "arch_shot" then
		local style = unit.style or M.SHOT

		fn11(lg, unit, style)
		fn13(lg, unit, style)
	elseif unit.kind == "arch_rune" then
		fn15(lg, unit, unit.style or M.RUNE)
	end

	lg.pop()
end

function M.isShaman(unit)
	local kind = unit and (unit.skin or unit.kind)

	return kind == "Orc Arch Shaman" or kind == "오크 대주술사" or kind == "오크 대주술사 (Orc Arch Shaman)"
end

function M.staffTop(a1, a2, a3, a4)
	return a1 + -6.5 * a3, a2 + -10 * (a4 or 2)
end

function M.drawFront(unit, a1, a2, a3, a4, a5, a6, a7, a8, a9)
	a9 = a9 or M.RUNE

	if a9 ~= "staff_flare" or not M.isShaman(unit) or unit.dying then
		return
	end

	local anim = unit.anim

	if not unit._archRunePending or not anim or anim.name ~= "attack2" then
		return
	end

	local frame = anim.frame or 1

	if frame < 2 or frame > 6 then
		return
	end

	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	local v1, v2 = M.staffTop(a3, a4, a5, a6)
	local v3 = grid(v1, v2)

	fn9(lg, v3, 0, 0, frame == 2 and 1 or frame == 6 and 4 or frame % 2 == 0 and 2 or 3, (a5 or 1) < 0)
	lg.pop()
end

M.kit = {
	disc = fn7,
	band = fn8,
	grid = grid,
	cell = fn5,
	cloud = fn6,
	stepOf = fn4,
	hash = fn2,
	tongue = fn9
}

return M
