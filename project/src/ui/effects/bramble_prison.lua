-- Submodule: src.ui.effects.bramble_prison

local moon_bolt = require("src.ui.effects.moon_bolt")

local M = {
	ELDER_GROW = 0.42,
	STYLE = "antler_cage",
	FALL = 0.45,
	GROW = 0.22,
	LAG = 0.06,
	ROOT = 0.1,
	SHATTER = 0.5,
	WITHER = 0.35,
	STYLES = {
		"antler_cage",
		"thorn_vine",
		"timber_cage",
		"grove_ward"
	},
	ROOTED = {
		fissure = true,
		root = true
	}
}
local floor = math.floor
local max = math.max
local min = math.min
local sin = math.sin
local cos = math.cos
local pi = math.pi
local abs = math.abs

local function fn1(a1)
	return {
		tonumber(a1:sub(1, 2), 16) / 255,
		tonumber(a1:sub(3, 4), 16) / 255,
		tonumber(a1:sub(5, 6), 16) / 255
	}
end

local s1 = {
	ink = fn1("2B2928"),
	soil = fn1("554330"),
	bark = fn1("7A4224"),
	barkD = fn1("6C3F21"),
	wood = fn1("9B713E"),
	woodL = fn1("A47B44"),
	straw = fn1("B89840"),
	ochre = fn1("C6883D"),
	deep = fn1("548618"),
	leaf = fn1("93B431"),
	moss = fn1("50973D"),
	lime = fn1("9DCE2A"),
	gold = fn1("F5E86C"),
	cream = fn1("F9F6E9"),
	beige = fn1("B9AA90")
}

M.P = s1

local s2 = 0.55

local function fn2(a1)
	return max(0, min(1, a1))
end

local function fn3(a1)
	a1 = fn2(a1)

	return a1 * a1 * (3 - 2 * a1)
end

local function fn4(a1)
	local sinA = sin(a1 * 12.9898 + 4.1414) * 43758.5453

	return sinA - floor(sinA)
end

local function fn5(a1, a2)
	love.graphics.setColor(a1[1], a1[2], a1[3], a2 or 1)
end

local function fn6(lg, a1, a2, front)
	lg.rectangle("fill", a1.ox + (floor(a2 + 0.5) - 0.5) * a1.px, a1.oy + (floor(front + 0.5) - 0.5) * a1.px, a1.px, a1.px)
end

function M.dims(self)
	local pixel = self.pixel or 2
	local box = self.box
	local v1 = box and (box.x1 - box.x0) * 0.5 / pixel or 8
	local v2 = box and ((self.gy or 0) - box.y0) / pixel or 20
	local v3 = max(9, floor(v1 + 4.5))

	return v3, max(3, floor(v3 * 0.32 + 0.5)), max(14, floor(v2 + 3.5))
end

local function fn7(a1, a2, fn, a3, sinA, unit)
	local seen2 = {}
	local v1 = max(8, floor(a3 * 3))

	for j = 0, v1 do
		local v2 = j / v1
		local v3, v4, v5 = fn(v2)

		if v5 == nil then
			v5 = sinA
		end

		local v6 = floor(v3 + 0.5)
		local v7 = floor(v4 + 0.5)
		local v8 = v6 * 4096 + v7

		if not seen2[v8] then
			seen2[v8] = true
			a1[#a1 + 1] = {
				kind = "wood",
				x = v6,
				y = v7,
				s = v2,
				k = a2,
				front = v5,
				c = (v7 + a2) % 5 == 0 and unit.hi or unit.c
			}

			if v2 < (unit.thick or 0.5) then
				local v9 = v6 + (unit.side or 1)

				if not seen2[v9 * 4096 + v7] then
					seen2[v9 * 4096 + v7] = true
					a1[#a1 + 1] = {
						kind = "wood",
						x = v9,
						y = v7,
						s = v2,
						k = a2,
						front = v5,
						c = unit.shade
					}
				end
			end
		end
	end
end

local function fn8(a1, a2, a3, a4, a5, sinA, a6, a7, a8)
	a1[#a1 + 1] = {
		x = floor(a2 + 0.5),
		y = floor(a3 + 0.5),
		s = a4,
		k = a5,
		front = sinA,
		c = a6,
		kind = a7 or "leaf",
		a = a8
	}
end

local function fn9(a1, a2, a3, a4, a5, sinA, a6)
	fn8(a1, a2, a3 - 1, a4, a5, sinA, s1.leaf)
	fn8(a1, a2 + a6, a3, a4, a5, sinA, s1.deep)
	fn8(a1, a2 + a6, a3 - 1, a4, a5, sinA, s1.lime)
end

local s3 = {
	antler_cage = function(a1, a2, a3, a4)
		local v1 = {}
		local v2 = {}
		local v3 = max(6, min(8, floor(a1 * 0.6 + 0.5)))

		for j = 1, v3 do
			local v4 = (j - 0.5) / v3 * 2 * pi + (fn4(a4 + j) - 0.5) * 0.3
			local cosA = cos(v4) * a1
			local sinA = sin(v4) * a2
			local sinA2 = sin(v4) >= 0
			local v5 = cosA >= 0 and 1 or -1
			local v6 = a3 * (0.88 + 0.12 * fn4(a4 + j * 3))
			local v7 = cosA * 1.08
			local v8 = sinA - v6 * 0.55
			local v9 = cosA * 0.3
			local v10 = sinA * 0.4 - v6

			local function fn(a5)
				local v19 = 1 - a5

				return v19 * v19 * cosA + 2 * v19 * a5 * v7 + a5 * a5 * v9, v19 * v19 * sinA + 2 * v19 * a5 * v8 + a5 * a5 * v10
			end

			fn7(v1, j, fn, v6, sinA2, {
				thick = 0.7,
				c = s1.wood,
				hi = s1.woodL,
				shade = s1.soil,
				side = -v5
			})

			for k, item2 in ipairs({
				0.5,
				0.76
			}) do
				local v11, v12 = fn(item2)
				local v13, v14 = floor(v11 + 0.5), floor(v12 + 0.5)
				local v15 = k == 1 and {
					{
						1,
						-1
					},
					{
						2,
						-2
					},
					{
						2,
						-3
					}
				} or {
					{
						1,
						-1
					},
					{
						1,
						-2
					}
				}

				for i2, item3 in ipairs(v15) do
					fn8(v1, v13 + v5 * item3[1], v14 + item3[2], item2 + 0.02 * i2, j, sinA2, i2 == #v15 and s1.straw or s1.woodL, "wood")
				end

				local v16 = v15[#v15]

				if k == 2 then
					fn9(v1, v13 + v5 * v16[1], v14 + v16[2], item2 + 0.12, j, sinA2, v5)
				end
			end

			local v17, v18 = fn(1)

			fn9(v1, v17, v18, 0.98, j, sinA2, -v5)

			v2[j] = {
				x = cosA,
				front = sinA2
			}
		end

		return v1, v2
	end,
	thorn_vine = function(a1, a2, a3, a4)
		local v1 = {}
		local v2 = {}
		local v3 = 6

		for j = 1, v3 do
			local v4 = (j - 0.5) / v3 * 2 * pi + (fn4(a4 + j) - 0.5) * 0.3
			local cosA = cos(v4) * a1
			local sinA = sin(v4) * a2
			local sinA2 = sin(v4) >= 0
			local v5 = cosA >= 0 and 1 or -1
			local v6 = a3 * (0.82 + 0.14 * fn4(a4 + j * 5))
			local v7 = fn4(a4 + j * 7) * 2 * pi

			local function fn(a5)
				local v20 = cosA * (1 - 0.2 * a5) + sin(a5 * 2.4 * pi + v7) * 1.2
				local v21 = sinA - a5 * v6

				if a5 > 0.8 then
					local v22 = (a5 - 0.8) / 0.2

					v20 = v20 - v5 * (sin(v22 * pi * 0.9) * 3)
					v21 = v21 + (1 - cos(v22 * pi * 0.9)) * 2.2
				end

				return v20, v21
			end

			fn7(v1, j, fn, v6 + 6, sinA2, {
				thick = 0.45,
				c = s1.bark,
				hi = s1.wood,
				shade = s1.soil,
				side = -v5
			})

			for k = 1, 4 do
				local v8 = k / 5.2
				local v9, v10 = fn(v8)
				local v11 = k % 2 == 0 and v5 or -v5

				fn8(v1, v9 + v11 * (v8 < 0.45 and 2 or 1), v10 - 1, v8 + 0.01, j, sinA2, s1.soil, "thorn")
			end

			local v12, v13 = fn(0.62)

			fn8(v1, v12 + v5, v13, 0.63, j, sinA2, s1.leaf)
			fn8(v1, v12 + v5, v13 - 1, 0.63, j, sinA2, s1.deep)

			if j % 2 == 1 then
				local v14, v15 = fn(1)
				local v16, v17 = floor(v14 + 0.5), floor(v15 + 0.5)

				fn8(v1, v16, v17 - 1, 1, j, sinA2, s1.cream, "flower", 0.9)
				fn8(v1, v16 + 1, v17 - 1, 1, j, sinA2, s1.cream, "flower", 0.9)
				fn8(v1, v16, v17 - 2, 1, j, sinA2, s1.cream, "flower", 0.9)
				fn8(v1, v16 + 1, v17 - 2, 1, j, sinA2, s1.gold, "flower")
				fn8(v1, v16 - 1, v17 - 2, 1, j, sinA2, s1.beige, "flower")
				fn8(v1, v16 + 1, v17 - 3, 1, j, sinA2, s1.beige, "flower")
			else
				local v18, v19 = fn(1)

				fn9(v1, v18, v19, 1, j, sinA2, -v5)
			end

			v2[j] = {
				x = cosA,
				front = sinA2
			}
		end

		return v1, v2
	end,
	timber_cage = function(a1, a2, a3, a4)
		local v1 = {}
		local v2 = {}
		local v3 = 8
		local v4 = {}

		for j = 1, v3 do
			local v5 = (j - 0.5) / v3 * 2 * pi
			local cosA = cos(v5) * a1
			local sinA = sin(v5) * a2
			local sinA2 = sin(v5) >= 0
			local v6 = cosA >= 0 and 1 or -1
			local v7 = a3 * (0.95 + 0.05 * fn4(a4 + j))

			local function fn(a5)
				return cosA * (1 - 0.25 * a5), sinA * (1 - 0.25 * a5) - a5 * v7
			end

			v4[j] = fn

			fn7(v1, j, fn, v7, sinA2, {
				thick = 1.01,
				c = s1.wood,
				hi = s1.straw,
				shade = s1.soil,
				side = v6
			})

			local v8, v9 = fn(1)

			fn8(v1, v8, v9 - 1, 1, j, sinA2, s1.lime, "wood")
			fn8(v1, v8, v9 - 2, 1, j, sinA2, s1.gold, "tip")

			v2[j] = {
				x = cosA,
				front = sinA2
			}
		end

		for k = 1, v3 do
			local v10 = k % v3 + 1

			for i2, item2 in ipairs({
				0.34,
				0.68
			}) do
				local v11, v12 = v4[k](item2)
				local v13, v14 = v4[v10](item2)
				local sinA3 = sin((k + 0.5 - 0.5) / v3 * 2 * pi) >= 0
				local v15 = max(2, floor(abs(v13 - v11) + abs(v14 - v12) + 0.5))

				for i3 = 0, v15 do
					local v16 = i3 / v15

					fn8(v1, v11 + (v13 - v11) * v16, v12 + (v14 - v12) * v16 + ((i3 + i2) % 2 == 0 and 0 or -1), item2 + 0.05, k, sinA3, i3 % 2 == 0 and s1.straw or s1.ochre, "wood")
				end
			end
		end

		for i4 = 0, 28 do
			local v17 = (fn4(a4 * 3 + i4) - 0.5) * 2 * a1 * 0.7
			local v18 = -a3 - 1 - floor(fn4(i4 * 5.3 + a4) * (3 - abs(v17) / a1 * 3) + 0.5)
			local v19 = i4 % 4 == 0 and s1.lime or i4 % 3 == 0 and s1.deep or s1.leaf

			fn8(v1, v17, v18, 0.97, i4 % v3 + 1, true, v19)
		end

		return v1, v2
	end,
	grove_ward = function(a1, a2, a3, a4)
		local v1 = {}
		local v2 = {}
		local v3 = 4
		local count = 0

		for j = 1, v3 do
			local v4 = (j - 0.5) / v3 * pi + (fn4(a4 + j) - 0.5) * 0.2

			for k = 0, 1 do
				count = count + 1

				local v5 = k == 0 and 1 or -1
				local cosA = cos(v4) * a1 * v5
				local sinA = sin(v4) * a2 * v5

				local function fn(a5)
					local v10 = a5 * 0.5
					local sinA4 = sin(v4) * v5 * (1 - 2 * v10)

					return cosA * (1 - 2 * v10), sinA * (1 - 2 * v10) - sin(pi * v10) * a3 * 1.05, sinA4 >= 0
				end

				fn7(v1, count, fn, a3 + a1, nil, {
					thick = 0.75,
					c = s1.wood,
					hi = s1.woodL,
					shade = s1.soil,
					side = cosA >= 0 and 1 or -1
				})

				for i2, item2 in ipairs({
					0.3,
					0.62
				}) do
					local v6, v7, sinA2 = fn(item2)

					fn8(v1, v6, v7, item2 + 0.02, count, sinA2, s1.lime, "rune")
					fn8(v1, v6, v7 - 1, item2 + 0.02, count, sinA2, s1.lime, "rune")
				end

				local v8, v9, sinA3 = fn(0.45)

				fn9(v1, v8, v9, 0.5, count, sinA3, cosA >= 0 and 1 or -1)

				v2[count] = {
					x = cosA,
					front = sin(v4) * v5 >= 0
				}
			end
		end

		return v1, v2
	end
}
local s4 = {
	gold = fn1("F7CE65"),
	pale = fn1("EEFF8B"),
	mint = fn1("B3EBBC"),
	forest = fn1("386739"),
	night = fn1("1C4225"),
	bark = fn1("7B4A2D"),
	woodL = fn1("AF8652"),
	amber = fn1("BE7F3A"),
	sprout = fn1("539915")
}

M.Q = s4
M.ELDER_STYLE = "elder_antler"
M.ELDER_STYLES = {
	"elder_antler",
	"elder_bloom",
	"elder_shrine",
	"elder_roots"
}

local seen = {}

for i, item in ipairs(M.ELDER_STYLES) do
	seen[item] = true
end

M.ELDER = seen

local function fn10(a1, weight, lit)
	if weight <= 1 then
		return {
			a1
		}
	end

	if weight == 2 then
		return {
			a1 + lit,
			a1
		}
	end

	if weight == 3 then
		return {
			a1 + lit,
			a1,
			a1 - lit
		}
	end

	return {
		a1 + lit,
		a1,
		a1 - lit,
		a1 - 2 * lit
	}
end

local function fn11(a1, a2, fn, a3, sinA, a4)
	local seen2 = {}
	local v1 = {}
	local v2 = max(12, floor(a3 * 3))
	local lit = a4.lit or 1
	local wf = a4.wf or function(a5)
		return a5 < 0.25 and 4 or a5 < 0.6 and 3 or a5 < 0.92 and 2 or 1
	end
	local s0 = a4.s0 or 0
	local s10 = a4.s1 or 1

	for j = 0, v2 do
		local v3 = j / v2
		local v4, v5, v6 = fn(v3)

		if v6 == nil then
			v6 = sinA
		end

		local v7 = floor(v4 + 0.5)
		local v8 = floor(v5 + 0.5)
		local weight = wf(v3)
		local v9 = s0 + (s10 - s0) * v3
		local v10 = fn10(v7, weight, lit)

		if not v1[v8] then
			v1[v8] = {
				x = v7,
				w = weight,
				s = v9,
				xs = v10,
				front = v6
			}
		end

		for k, item2 in ipairs(v10) do
			local v11 = item2 * 4096 + v8

			if not seen2[v11] then
				seen2[v11] = true

				local v12 = k == 1 and weight > 1 and (a4.hi or s4.woodL) or k == #v10 and weight > 2 and (a4.shade or s1.barkD) or a4.c or s1.wood

				if weight > 2 and k > 1 and k < #v10 and (v8 + k + a2) % (a4.groove or 6) == 0 then
					v12 = s4.bark
				end

				a1[#a1 + 1] = {
					kind = "wood",
					x = item2,
					y = v8,
					s = v9,
					k = a2,
					front = v6,
					c = v12,
					heart = k == 2 or weight <= 2 and k == 1
				}
			end
		end

		if v3 < 0.07 and s0 == 0 then
			for i2, item3 in ipairs({
				v10[1] + lit,
				v10[#v10] - lit
			}) do
				local v13 = item3 * 4096 + v8

				if not seen2[v13] then
					seen2[v13] = true
					a1[#a1 + 1] = {
						kind = "wood",
						x = item3,
						y = v8,
						s = v9,
						k = a2,
						front = v6,
						c = s1.soil
					}
				end
			end
		end
	end

	return v1
end

local function fn12(a1, a2)
	local v1
	local v2

	for k, v in pairs(a1) do
		local v3 = abs(v.s - a2)

		if not v2 or v3 < v2 or v3 == v2 and k < v1 then
			v1, v2 = k, v3
		end
	end

	return v1, v1 and a1[v1]
end

local function fn13(a1, a2, a3, a4)
	local v1

	for j, item2 in ipairs({
		0.3 + fn4(a4 + a2 * 5) * 0.12,
		0.56 + fn4(a4 + a2 * 9) * 0.1
	}) do
		local v2, v3 = fn12(a3, item2)

		if v3 then
			if j == 2 then
				v1 = {
					s = v3.s,
					x = v3.x,
					y = v2
				}
			end

			for k, item3 in ipairs(v3.xs) do
				local v4 = v2 + k % 2

				a1[#a1 + 1] = {
					kind = "crack",
					x = item3,
					y = v4,
					s = v3.s,
					k = a2,
					front = v3.front,
					c = s1.ink,
					ci = j,
					j = k
				}

				if j == 2 then
					a1[#a1 + 1] = {
						kind = "crack",
						x = item3,
						y = v4 - 1,
						s = v3.s,
						k = a2,
						front = v3.front,
						c = s1.ink,
						ci = j,
						j = k + 4
					}
				end

				if k > 1 and k < #v3.xs or #v3.xs <= 2 then
					a1[#a1 + 1] = {
						kind = "crackglow",
						x = item3,
						y = v4 + 1,
						s = v3.s,
						k = a2,
						front = v3.front,
						c = k % 2 == 0 and s4.mint or s4.pale,
						ci = j,
						j = k
					}
				end
			end
		end
	end

	return v1
end

local s5 = {
	s1.lime,
	s1.leaf,
	s1.deep,
	s4.forest,
	s4.night
}
local s6 = {
	s4.pale,
	s4.gold,
	s4.amber,
	s4.forest,
	s4.night
}

local function fn14(a1, a2, a3, a4, a5, sinA, a6, a7, a8, a9)
	local v1 = a7 and s6 or s5
	local v2 = max(1, a4 * 0.75)

	for j = -floor(v2 + 0.5), floor(v2 + 0.5) do
		for k = -floor(a4 + 0.5), floor(a4 + 0.5) do
			local v3 = (k / a4)^2 + (j / v2)^2

			if v3 <= 1 and (not (v3 > 0.82) or not (fn4(a6 + k * 7.3 + j * 13.1 + a8) > 0.7)) then
				local v4 = (j + v2) / (2 * v2)
				local v5 = v4 < 0.15 and v1[1] or v4 < 0.42 and v1[2] or v4 < 0.72 and v1[3] or v4 < 0.9 and v1[4] or v1[5]

				a1[#a1 + 1] = {
					kind = "leaf",
					x = floor(a2 + k + 0.5),
					y = floor(a3 + j + 0.5),
					s = (a9 or 0.86) + v3 * 0.1,
					k = a5,
					front = sinA,
					c = v5,
					clump = a8
				}
			end
		end
	end

	local v6 = floor(a2 + a4 * 0.35 + 0.5)
	local v7 = floor(a3 - v2 + 0.5)

	for i2, item2 in ipairs({
		{
			0,
			0,
			s4.gold
		},
		{
			1,
			0,
			s4.gold
		},
		{
			0,
			1,
			s4.amber
		},
		{
			1,
			1,
			s4.pale
		}
	}) do
		a1[#a1 + 1] = {
			kind = "bud",
			x = v6 + item2[1],
			y = v7 + item2[2] - 1,
			s = (a9 or 0.86) + 0.12,
			k = a5,
			front = sinA,
			c = item2[3],
			clump = a8
		}
	end
end

local function fn15(cosA, sinA, a1, a2, a3, a4)
	return function(a5)
		local v1 = 1 - a5

		return v1 * v1 * cosA + 2 * v1 * a5 * a1 + a5 * a5 * a3, v1 * v1 * sinA + 2 * v1 * a5 * a2 + a5 * a5 * a4
	end
end

local s7 = {
	pi * 0.2,
	pi * 0.8,
	pi * 1.2,
	pi * 1.8
}

local function fn16(a1)
	return a1 < 0.45 and 3 or a1 < 0.85 and 2 or 1
end

local function fn17(a1, a2, a3, a4, a5, a6, a7, a8)
	local v1 = 0

	for j in pairs(a2) do
		v1 = max(v1, j)
	end

	local sinA = a5 + 1
	local v2 = {}

	for k, item2 in ipairs({
		-1,
		1
	}) do
		if a3 == "elder_antler" then
			local cosA = item2 * a4 * 0.36
			local v3 = a6 * 0.98

			v2[k] = {
				tines = true,
				f = fn15(cosA, sinA, cosA * 1.15, sinA - v3 * 0.5, item2 * 1.5, sinA * 0.2 - v3),
				side = item2
			}
		elseif a3 == "elder_bloom" then
			local v4 = item2 * a4 * 0.5
			local v5 = -item2 * a4 * 0.3
			local v6 = a6 * 0.88

			v2[k] = {
				thorns = true,
				bloom = true,
				side = item2,
				f = function(a9)
					local v27 = v4 + (v5 - v4) * a9 + sin(a9 * pi) * item2 * 1.5
					local v28 = sinA - a9 * v6

					if a9 > 0.85 then
						local v29 = (a9 - 0.85) / 0.15

						v27 = v27 + item2 * sin(v29 * pi * 0.9) * 3
						v28 = v28 + (1 - cos(v29 * pi * 0.9)) * 1.5
					end

					return v27, v28
				end
			}
		elseif a3 == "elder_shrine" then
			local v7 = item2 * a4 * 0.3
			local v8 = a6 * 1.02 * 0.82 + 5

			v2[k] = {
				vine = true,
				side = item2,
				f = function(a9)
					return v7 + sin(a9 * pi * 2 + k) * 0.6, sinA - a9 * v8
				end
			}
		elseif a3 == "elder_roots" then
			local cosA2 = item2 * (a4 + 1) * 0.7
			local v9 = a6 * 0.8

			v2[k] = {
				vine = true,
				f = fn15(cosA2, sinA * 0.6, cosA2 * 0.1, sinA - v9 * 0.7, -item2 * a4 * 0.35, sinA - v9),
				side = item2
			}
		end
	end

	for i2, item3 in ipairs(v2) do
		local v10 = v1 + i2
		local fn = item3.f
		local side = item3.side
		local v11 = fn11(a1, v10, fn, a6, true, {
			lit = a8,
			wf = fn16
		})

		if item3.tines then
			for i3, item4 in ipairs({
				0.55,
				0.78
			}) do
				local v12, v13 = fn(item4)
				local v14, v15 = floor(v12 + 0.5), floor(v13 + 0.5)
				local v16 = i3 == 1 and 4 or 3

				for i4 = 1, v16 do
					local v17 = v14 + side * (1 + floor(i4 * 0.3 + 0.5))

					fn8(a1, v17, v15 - i4, item4 + 0.025 * i4, v10, true, i4 == v16 and s4.gold or i4 == 1 and s1.wood or s4.woodL, i4 == v16 and "tip" or "wood")
				end
			end
		end

		if item3.thorns then
			local list = {}

			for idx in pairs(v11) do
				list[#list + 1] = idx
			end

			table.sort(list, function(a, b)
				return b < a
			end)

			for i5, item5 in ipairs(list) do
				local v18 = v11[item5]

				if i5 % 4 == 3 and v18.s > 0.12 and v18.s < 0.8 then
					local v19 = i5 % 8 == 3 and side or -side
					local v20 = v19 == a8 and v18.xs[1] or v18.xs[#v18.xs]

					fn8(a1, v20 + v19, item5, v18.s, v10, true, s1.barkD, "wood")
					fn8(a1, v20 + v19 * 2, item5 - 1, v18.s, v10, true, s1.ink, "thorn")
				end
			end
		end

		if item3.bloom then
			local v21, v22 = fn(1)

			for i6, item6 in ipairs({
				{
					-1,
					-1,
					s4.pale
				},
				{
					0,
					-1,
					s4.gold
				},
				{
					1,
					-1,
					s4.pale
				},
				{
					0,
					0,
					s4.amber
				}
			}) do
				fn8(a1, v21 + item6[1], v22 + item6[2], 0.99, v10, true, item6[3], "flower")
			end
		end

		if item3.vine then
			for i7 = 0, 30 do
				local v23 = i7 / 30
				local v24, v25 = fn(v23)

				fn8(a1, v24 + sin(v23 * 5 * pi + i2) * 1.4, v25, v23 + 0.02, v10, true, i7 % 4 == 0 and s1.leaf or s4.sprout, "vine")
			end
		end

		local v26 = fn(0)

		a2[v10] = {
			front = true,
			x = v26,
			dir = side,
			cut = fn13(a1, v10, v11, a7)
		}
	end
end

function s3.elder_antler(a1, a2, a3, a4, a5)
	local v1 = {}
	local v2 = {}

	for j, item2 in ipairs(s7) do
		local cosA = cos(item2) * a1
		local sinA = sin(item2) * a2
		local sinA2 = sin(item2) >= 0
		local v3 = cosA >= 0 and 1 or -1
		local v4 = a3 * (1 + 0.04 * (fn4(a4 + j * 3) - 0.5))
		local fn = fn15(cosA, sinA, cosA * 1.25, sinA - v4 * 0.45, cosA * 0.4, sinA * 0.3 - v4 * 1.05)
		local v5 = sinA2 and {
			lit = a5
		} or {
			lit = a5,
			c = s4.bark,
			hi = s1.wood,
			shade = s1.soil
		}
		local v6 = fn11(v1, j, fn, v4 * 1.2, sinA2, v5)

		for k, item3 in ipairs({
			0.4,
			0.6,
			0.8
		}) do
			local v7, v8 = fn(item3)
			local v9, v10 = floor(v7 + 0.5), floor(v8 + 0.5)
			local v11 = ({
				6,
				5,
				4
			})[k]

			for i2 = 1, v11 do
				local v12 = v9 + v3 * (1 + floor(i2 * 0.3 + 0.5))
				local v13 = item3 + 0.025 * i2

				if i2 <= 3 then
					fn8(v1, v12, v10 - i2, v13, j, sinA2, sinA2 and s1.wood or s4.bark, "wood")
					fn8(v1, v12 + v3, v10 - i2, v13, j, sinA2, s1.barkD, "wood")
				elseif i2 < v11 then
					fn8(v1, v12, v10 - i2, v13, j, sinA2, s4.woodL, "wood")
				else
					fn8(v1, v12, v10 - i2, v13, j, sinA2, s4.gold, "tip")
					fn8(v1, v12, v10 - i2 - 1, v13, j, sinA2, s4.pale, "tip")
				end
			end

			if k >= 2 then
				local v14 = v9 + v3 * (1 + floor(v11 * 0.3 + 0.5))

				for i3, item4 in ipairs({
					{
						0,
						-2,
						s4.gold
					},
					{
						v3,
						-2,
						s4.gold
					},
					{
						0,
						-1,
						s4.amber
					},
					{
						v3,
						-1,
						s4.pale
					}
				}) do
					fn8(v1, v14 + item4[1], v10 - v11 + item4[2], item3 + 0.2, j, sinA2, item4[3], "bud")
				end
			end

			if k == 2 then
				fn14(v1, v9 + v3 * 3, v10 - 3, 2, j, sinA2, a4, false, j * 10 + k, item3 + 0.1)
			end
		end

		local v15 = fn13(v1, j, v6, a4)

		v2[j] = {
			x = cosA,
			front = sinA2,
			dir = v3,
			cut = v15
		}
	end

	fn17(v1, v2, "elder_antler", a1, a2, a3, a4, a5)

	return v1, v2
end

function s3.elder_bloom(a1, a2, a3, a4, a5)
	local v1 = {}
	local v2 = {}

	for j, item2 in ipairs(s7) do
		local cosA = cos(item2) * a1
		local sinA = sin(item2) * a2
		local sinA2 = sin(item2) >= 0
		local v3 = cosA >= 0 and 1 or -1
		local v4 = a3 * 0.95
		local v5 = fn4(a4 + j * 7) * 2 * pi

		local function fn(a6)
			local v19 = cosA * (1 - 0.15 * a6) + sin(a6 * pi + v5) * 0.8
			local v20 = sinA - a6 * v4

			if a6 > 0.82 then
				local v21 = (a6 - 0.82) / 0.18

				v19 = v19 - v3 * sin(v21 * pi * 0.9) * 5
				v20 = v20 + (1 - cos(v21 * pi * 0.9)) * 2.5
			end

			return v19, v20
		end

		local v6 = sinA2 and {
			lit = a5
		} or {
			lit = a5,
			c = s4.bark,
			hi = s1.wood,
			shade = s1.soil
		}
		local v7 = fn11(v1, j, fn, v4 * 1.15, sinA2, v6)
		local list = {}

		for idx in pairs(v7) do
			list[#list + 1] = idx
		end

		table.sort(list, function(a, b)
			return b < a
		end)

		for k, item3 in ipairs(list) do
			local v8 = v7[item3]

			if k % 4 == 2 and v8.s > 0.1 and v8.s < 0.8 then
				local v9 = k % 8 == 2 and v3 or -v3
				local v10 = v9 == a5 and v8.xs[1] or v8.xs[#v8.xs]

				fn8(v1, v10 + v9, item3, v8.s, j, sinA2, s1.barkD, "wood")
				fn8(v1, v10 + v9 * 2, item3 - 1, v8.s, j, sinA2, s1.ink, "thorn")
			end
		end

		local v11, v12 = fn(1)
		local v13, v14 = floor(v11 + 0.5), floor(v12 + 0.5)
		local v15 = {
			{
				-1,
				-2,
				s4.pale
			},
			{
				0,
				-2,
				s4.pale
			},
			{
				1,
				-2,
				s4.pale
			},
			{
				-2,
				-1,
				s4.pale
			},
			{
				-1,
				-1,
				s4.gold
			},
			{
				0,
				-1,
				s4.gold
			},
			{
				1,
				-1,
				s4.gold
			},
			{
				2,
				-1,
				s4.pale
			},
			{
				-1,
				0,
				s4.amber
			},
			{
				0,
				0,
				s4.amber
			},
			{
				1,
				0,
				s4.pale
			}
		}
		local v16 = floor(cosA * 0.55 + 0.5)
		local v17 = floor(sinA * 0.3 - v4 - 3 + 0.5)

		fn14(v1, v16, v17, 3 + (sinA2 and 0 or 1), j, sinA2, a4, false, j * 10, 0.9)

		for i2, item4 in ipairs(v15) do
			fn8(v1, v13 + item4[1], v14 + item4[2] + 1, 0.99, j, sinA2, item4[3], "flower")
		end

		for i3, item5 in ipairs(v15) do
			fn8(v1, v16 + item5[1] - 1, v17 + item5[2] - 1, 1, j, sinA2, item5[3], "flower")
		end

		local v18 = fn13(v1, j, v7, a4)

		v2[j] = {
			x = cosA,
			front = sinA2,
			dir = v3,
			cut = v18
		}
	end

	fn17(v1, v2, "elder_bloom", a1, a2, a3, a4, a5)

	return v1, v2
end

function s3.elder_shrine(a1, a2, a3, a4, a5)
	local v1 = {}
	local v2 = {}
	local v3 = {
		pi * 0.25,
		pi * 0.75,
		pi * 1.25,
		pi * 1.75
	}
	local v4 = a3 * 1.02
	local v5 = {}
	local v6 = {}

	for j, item2 in ipairs(v3) do
		local cosA = cos(item2) * (a1 + 1)
		local sinA = sin(item2) * (a2 + 1)

		v5[j] = {
			bx = cosA,
			by = sinA,
			front = sin(item2) >= 0,
			side = cosA >= 0 and 1 or -1
		}
	end

	for k, item3 in ipairs(v5) do
		local function fn44(a6)
			return item3.bx * (1 + 0.08 * a6), item3.by - a6 * v4
		end

		local v7 = item3.front and {
			lit = a5,
			wf = function(a6)
				return a6 < 0.3 and 4 or a6 < 0.85 and 3 or 2
			end
		} or {
			lit = a5,
			c = s4.bark,
			hi = s1.wood,
			shade = s1.soil,
			wf = function(a6)
				return a6 < 0.3 and 4 or a6 < 0.85 and 3 or 2
			end
		}

		v7.s1 = 0.8

		local v8 = fn11(v1, k, function(a6)
			return fn44(a6 * 0.82)
		end, v4, item3.front, v7)

		for i2 = 1, 3 do
			fn8(v1, item3.bx + item3.side * (2 + i2), item3.by - 1 + floor(i2 * 0.5), 0.02 * i2, k, item3.front, i2 == 3 and s4.bark or s1.soil, "wood")
			fn8(v1, item3.bx + item3.side * (2 + i2), item3.by + floor(i2 * 0.5), 0.02 * i2, k, item3.front, s1.soil, "wood")
		end

		local v9, v10 = fn44(0.82)

		v6[k] = {
			x = floor(v9 + 0.5),
			y = floor(v10 + 0.5)
		}

		local v11 = fn13(v1, k, v8, a4)

		v2[k] = {
			x = item3.bx,
			front = item3.front,
			dir = item3.side,
			cut = v11
		}
	end

	local v12 = {
		{
			1,
			2
		},
		{
			4,
			3
		}
	}

	for i3, item4 in ipairs(v12) do
		local v13 = v6[item4[1]]
		local v14 = v6[item4[2]]
		local v15 = (v13.x + v14.x) * 0.5
		local v16 = min(v13.y, v14.y) - 7
		local front = v5[item4[1]].front and v5[item4[2]].front

		for i4 = 1, 2 do
			local v17 = item4[i4]
			local v18 = v6[v17]
			local v19 = fn15(v18.x, v18.y, v18.x * 0.75 + v15 * 0.25, v18.y - 6, v15, v16)

			fn11(v1, v17, function(a6)
				return v19(a6)
			end, 10, front, {
				s1 = 1,
				s0 = 0.8,
				lit = a5,
				c = front and s1.wood or s4.bark,
				hi = front and s4.woodL or s1.wood,
				shade = s1.soil,
				wf = function(a6)
					return a6 < 0.4 and 3 or a6 < 0.85 and 2 or 1
				end
			})
		end

		if front then
			for i5, item5 in ipairs({
				0.12,
				0.88
			}) do
				local v20 = floor(v13.x + (v14.x - v13.x) * item5 + 0.5)
				local v21 = floor(min(v13.y, v14.y) - 1 + 0.5)

				for i6 = 1, 4 do
					fn8(v1, v20 + (i6 == 3 and 1 or 0), v21 + i6, 0.97, item4[item5 < 0.5 and 1 or 2], true, i6 == 4 and s1.lime or i6 % 2 == 0 and s1.leaf or s4.forest)
				end
			end
		end
	end

	for i7, item6 in ipairs(v6) do
		fn14(v1, item6.x, item6.y - 4, 4, i7, v5[i7].front, a4, false, i7 * 10, 0.92)
	end

	local v22 = min(v6[1].y, v6[2].y) - 10

	fn14(v1, 0, v22, 4, 1, true, a4, false, 77, 0.97)
	fn14(v1, 0, v22 + 1, 4, 3, false, a4, false, 78, 0.97)
	fn17(v1, v2, "elder_shrine", a1, a2, a3, a4, a5)

	return v1, v2
end

function s3.elder_roots(a1, a2, a3, a4, a5)
	local list = {}
	local v1 = {}
	local v2 = a1 + 1
	local v3 = -(a3 + 3)
	local count = 0
	local count2 = 0

	for j = 1, 2 do
		local sinA = j == 1
		local v4 = sinA and a2 * 0.6 or -a2 * 0.6

		for k = 1, 2 do
			count = count + 1

			local v5 = k == 1 and -1 or 1

			local function fn(a6)
				return v5 * v2 * (1 - a6) * (1 + 0.1 * sin(a6 * pi)), v4 + (v3 - v4) * sin(a6 * pi * 0.5)
			end

			local function fn44(a6)
				return a6 < 0.3 and 4 or a6 < 0.65 and 3 or 2
			end

			local v6 = fn11(list, count, fn, a3 + v2, sinA, sinA and {
				groove = 3,
				lit = a5,
				wf = fn44
			} or {
				groove = 3,
				lit = a5,
				c = s4.bark,
				hi = s1.wood,
				shade = s1.soil,
				wf = fn44
			})

			for i2 = 0, 2 do
				local v7 = 7 - i2 * 2

				for i3 = -floor(v7 / 2), floor(v7 / 2) do
					fn8(list, v5 * v2 + i3, v4 - i2 + 1, 0.01 * i2, count, sinA, i2 == 0 and s1.soil or s4.bark, "wood")
				end
			end

			for i4 = 1, 3 do
				fn8(list, v5 * (v2 + 3 + i4), v4 + 1 + floor(i4 * 0.4), 0.03, count, sinA, s1.soil, "wood")
				fn8(list, v5 * (v2 - 3 - i4), v4 + 1 + floor(i4 * 0.4), 0.03, count, sinA, s1.soil, "wood")
			end

			if sinA then
				for i5 = 0, 40 do
					local v8 = i5 / 40
					local v9, v10 = fn(v8)
					local sinA2 = sin(v8 * 3 * pi + k) * 1.6

					fn8(list, v9 + sinA2, v10 + i5 % 2, v8 + 0.02, count, sinA, i5 % 4 == 0 and s1.leaf or s4.sprout, "vine")
				end

				for i6, item2 in ipairs({
					0.25,
					0.55,
					0.82
				}) do
					count2 = count2 + 1

					local v11, v12 = fn(item2)
					local v13, v14 = floor(v11 + 0.5), floor(v12 + 0.5)

					for i7, item3 in ipairs({
						{
							0,
							0
						},
						{
							0,
							1
						},
						{
							v5,
							-1
						}
					}) do
						list[#list + 1] = {
							front = true,
							kind = "rune",
							x = v13 + item3[1],
							y = v14 + item3[2],
							s = item2 + 0.03,
							k = count,
							c = s4.mint,
							gi = k == 1 and count2 or 10 - count2
						}
					end
				end
			end

			local v15 = fn13(list, count, v6, a4)

			v1[count] = {
				x = v5 * v2,
				front = sinA,
				dir = v5,
				cut = v15
			}
		end
	end

	for i8 = -1, 1 do
		for i9 = -2, 1 do
			fn8(list, i9, v3 + i8, 0.99, 1, true, (i9 + i8) % 3 == 0 and s4.bark or s1.wood, "wood")
		end
	end

	for i10, item4 in ipairs({
		{
			-2,
			-2
		},
		{
			0,
			-3
		},
		{
			2,
			-2
		}
	}) do
		fn8(list, item4[1], v3 + item4[2], 1, 1, true, s4.gold, "bud")
		fn8(list, item4[1], v3 + item4[2] + 1, 1, 1, true, s4.amber, "bud")
	end

	fn14(list, -4, v3 - 1, 2, 1, true, a4, false, 91, 0.95)
	fn14(list, 4, v3 - 1, 2, 3, true, a4, false, 92, 0.95)
	fn17(list, v1, "elder_roots", a1, a2, a3, a4, a5)

	return list, v1
end

local s8 = {
	bud = true,
	tip = true,
	flower = true,
	thorn = true,
	leaf = true,
	vine = true,
	wood = true
}

local function fn18(a1)
	local v1 = {}

	for j, item2 in ipairs(a1) do
		v1[(item2.front and 1 or 2) * 10000000 + (item2.x + 1000) * 4096 + (item2.y + 1000)] = true
	end

	local list = {}
	local seen2 = {}

	for k, item3 in ipairs(a1) do
		if s8[item3.kind] then
			for i2, item4 in ipairs({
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
				local v2 = item3.x + item4[1]
				local v3 = item3.y + item4[2]
				local v4 = (item3.front and 1 or 2) * 10000000 + (v2 + 1000) * 4096 + (v3 + 1000)

				if not v1[v4] and not seen2[v4] then
					seen2[v4] = true

					local v5 = item3.kind == "leaf" or item3.kind == "bud" or item3.kind == "flower" or item3.kind == "vine"

					list[#list + 1] = {
						kind = "edge",
						x = v2,
						y = v3,
						s = item3.s,
						k = item3.k,
						front = item3.front,
						c = v5 and s4.night or s1.ink,
						clump = item3.clump
					}
				end
			end
		end
	end

	for i3 = 1, #a1 do
		list[#list + 1] = a1[i3]
	end

	return list
end

local function fn19(a1)
	local style = s3[a1.style or ""] and a1.style or M.STYLE

	if not a1._cells or a1._cellsStyle ~= style then
		local v1, v2, v3 = M.dims(a1)
		local v4 = seen[style] == true

		if v4 then
			v1, v3 = v1 + 2, floor(v3 * 1.3 + 0.5)
		end

		local v5 = (a1.face or 1) >= 0 and 1 or -1
		local v6, v7 = s3[style](v1, v2, v3, a1.seed or 0, v5)

		if v4 then
			v6 = fn18(v6)
		end

		a1._cells, a1._meta = v6, v7
		a1._cellsStyle, a1._rx, a1._ry, a1._ht, a1._elder = style, v1, v2, v3, v4

		local list = {}

		for j in pairs(v7) do
			list[#list + 1] = j
		end

		table.sort(list, function(a, b)
			local v9 = v7[a].x * (a1.face or 1)
			local v10 = v7[b].x * (a1.face or 1)

			if v9 == v10 then
				return a < b
			end

			return v10 < v9
		end)

		a1._order, a1._rank = list, {}

		for k, item2 in ipairs(list) do
			a1._rank[item2] = k
		end

		a1._arrive = M.LAG + (v4 and ((a1.k or 1) - 1) * 0.05 or 0)

		if v4 and a1.fromX and M.ROOTED[a1.stompStyle or "none"] then
			local pixel = a1.pixel or 2
			local v8 = math.sqrt(((a1.fromX - (a1.gx or 0)) / pixel)^2 + ((a1.fromY - (a1.gy or 0)) / pixel)^2)

			a1._arrive = max(0.1, min(0.32, v8 * pixel / 260))
		end
	end

	return a1._cells, style
end

local function fn20(a1)
	return a1._elder and M.ELDER_GROW or M.GROW
end

local function fn21(a1, a2)
	return fn3(((a1.t or 0) - (a1._arrive or M.LAG) - fn4(a2 * 1.3) * 0.08) / fn20(a1))
end

local function fn22(a1, a2)
	return (a1._arrive or M.LAG) + fn4(a2 * 1.3) * 0.08 + fn20(a1) + ((a1._rank and a1._rank[a2] or 1) - 1) * (a1._elder and 0.05 or 0)
end

local function fn23(a1)
	local v1 = {}
	local prison = a1.prison

	if not prison or not a1._order or not a1.hits or not (#a1.hits > 0) then
		return v1
	end

	local v2 = floor(#a1._order * 0.5)
	local count = 0

	for j, item2 in ipairs(a1.hits) do
		local v3 = min(v2, floor((1 - (item2.hp or 0) / max(1, prison.maxhp)) * v2 * 1.2))

		while count < v3 do
			count = count + 1

			local order = a1._order[count]

			v1[order] = {
				t = item2.t,
				cut = 0.45 + fn4(order * 2.7) * 0.2,
				dir = a1._meta[order].x >= 0 and 1 or -1
			}
		end
	end

	return v1
end

local function fn24(a1)
	local v1 = {}
	local prison = a1.prison

	if not a1._elder or not prison or not a1._order or not a1.hits or not (#a1.hits > 0) then
		return v1
	end

	local order = #a1._order
	local v2 = 3 + 2 * (order - 1)

	for j, item2 in ipairs(a1.hits) do
		local v3 = (1 - (item2.hp or 0) / max(1, prison.maxhp)) * v2

		for k, item3 in ipairs(a1._order) do
			local v4 = v3 - 2 * (k - 1)
			local v5 = v1[item3] or {}

			if v4 >= 1 and not v5.c1 then
				v5.c1 = item2.t
			end

			if v4 >= 2 and not v5.c2 then
				v5.c2 = item2.t
			end

			if v4 >= 3 and not v5.br and k < order then
				v5.br = item2.t
			end

			v1[item3] = v5
		end
	end

	return v1
end

local function fn25(a1, a2)
	for j, item2 in ipairs(a1._order or {}) do
		if not a2[item2] or not a2[item2].br then
			return item2
		end
	end
end

local function fn26(a1, cut, a2, a3)
	local v1 = fn3(a3) * 1.1 * a2
	local dx = a1.x - cut.x
	local dy = a1.y - cut.y

	return floor(cut.x + dx * cos(v1) - dy * sin(v1) + 0.5), floor(cut.y + dx * sin(v1) + dy * cos(v1) + a3 * a3 * 10 + 0.5)
end

local s9 = {
	s4.forest,
	s4.sprout,
	s4.mint,
	s4.pale,
	s4.mint,
	s4.sprout,
	s4.forest,
	s4.forest
}

local function fn27(lg, a1, a2, a3, a4, elapsed, a5)
	local v1 = fn24(a2)
	local meta = a2._meta
	local hits = a2.hits and a2.hits[#a2.hits]
	local v2 = not a5 and hits and elapsed - hits.t < 0.08 and fn25(a2, v1) or nil
	local face = a2.face or 1

	for j, item2 in ipairs(a4) do
		local v3 = item2.front == a3 and fn21(a2, item2.k) or 0

		if v3 > 0 and item2.s <= v3 + 1e-06 then
			local v4 = v1[item2.k]
			local v5 = meta[item2.k]
			local v6 = true
			local v7 = item2.a or 1
			local v8 = item2.c
			local v9

			if item2.kind == "crack" or item2.kind == "crackglow" then
				local c2 = v4 and (item2.ci == 1 and v4.c1 or v4.c2)

				v9 = c2 and c2 + (item2.j - 1) * 0.02
				v6 = v9 ~= nil and v9 <= elapsed
			end

			if v6 then
				local v10 = item2.x
				local front = item2.y

				if item2.k == v2 then
					v10 = v10 + face
				end

				if item2.clump and not a5 and sin(elapsed * 2 * pi / 2.6 + item2.clump * 1.9) > 0.7 then
					v10 = v10 + 1
				end

				local cut = v5 and v5.cut
				local v11 = cut and item2.s > cut.s

				if v4 and v4.br and v11 then
					local v12 = (elapsed - v4.br) / 0.6

					if not (v12 >= 1) then
						v10, front = fn26({
							x = v10,
							y = front
						}, cut, v5.dir, v12)
						v7 = v7 * (1 - fn3((v12 - 0.6) / 0.4))
					else
						v7 = 0
					end
				elseif a5 and a2.how == "break" then
					local v13 = (a5 - ((a2._rank and a2._rank[item2.k] or 1) - 1) * 0.07) / 0.6

					if v11 and v13 > 0 then
						if not (v13 >= 1) then
							v10, front = fn26({
								x = v10,
								y = front
							}, cut, v5.dir, v13)
							v7 = v7 * (1 - fn3((v13 - 0.6) / 0.4))
						else
							v7 = 0
						end
					elseif not v11 then
						v7 = v7 * (1 - fn3((a5 - 0.25) / 0.4))
					end
				elseif a5 then
					if item2.kind == "leaf" or item2.kind == "bud" or item2.kind == "flower" then
						local v14 = a5 / 0.5

						v10 = v10 + floor(sin(v14 * 5 + item2.k) + 0.5)
						front = front + floor(v14 * v14 * 12 + 0.5)
						v7 = v7 * (1 - fn3(v14))
					elseif item2.s > 1 - fn3(a5 / M.WITHER) then
						v7 = 0
					end
				end

				if v7 > 0 then
					if item2.kind == "rune" then
						v8 = s9[(floor(elapsed / 0.35) - (item2.gi or 0)) % 8 + 1]
					elseif item2.kind == "crackglow" then
						v7 = v7 * 0.9 * fn3((elapsed - v9) / 0.12)
					elseif item2.heart and item2.kind == "wood" and not a5 and elapsed > fn22(a2, item2.k) then
						local v15 = (elapsed * 0.4 + item2.k * 0.37) % 1 * 0.6 + 0.05

						if abs(item2.s - v15) < 0.02 then
							v8 = s4.mint
						elseif abs(item2.s - (v15 - 0.045)) < 0.02 then
							v8 = s4.sprout
						end
					end

					fn5(v8, v7)
					fn6(lg, a1, v10, front)

					if not a5 and (item2.kind == "wood" and item2.c == s4.woodL or item2.kind == "bud") then
						local v16 = (elapsed - fn22(a2, item2.k)) / 0.35

						if item2.kind == "bud" then
							local v17 = fn22(a2, item2.k) + 0.25 + item2.y % 3 * 0.02
							local v18 = fn3((elapsed - v17) / 0.1) * (1 - fn3((elapsed - v17 - 0.1) / 0.5))

							if v18 > 0 then
								fn5(s4.pale, v7 * 0.5 * v18)
								fn6(lg, a1, v10, front)
							end
						elseif v16 > 0 and v16 < 1 then
							if abs(item2.s - v16) < 0.04 then
								fn5(s4.gold, v7 * 0.55)
								fn6(lg, a1, v10, front)
							elseif item2.s < v16 - 0.04 and item2.s > v16 - 0.14 then
								fn5(s4.amber, v7 * 0.35)
								fn6(lg, a1, v10, front)
							end
						end
					end
				end
			end
		end
	end
end

local function fn28(a1)
	local hits = a1.hits and a1.hits[#a1.hits]

	if hits and (a1.t or 0) - hits.t < 0.1 then
		return a1.face or 1
	end

	return 0
end

local function fn29(lg, a1, a2, a3, a4, a5, elapsed, a6)
	local v1 = fn23(a2)
	local v2 = a6 and 0 or fn28(a2)
	local gold = (a5 == "thorn_vine" or a5 == "grove_ward") and s1.gold or s1.lime

	for j, item2 in ipairs(a4) do
		local v3 = item2.front == a3 and fn21(a2, item2.k) or 0

		if v3 > 0 and item2.s <= v3 + 1e-06 then
			local v4 = item2.x + v2
			local front = item2.y
			local v5 = item2.a or 1
			local v6 = item2.c
			local v7 = item2.kind == "leaf" or item2.kind == "flower"

			if v7 and not a6 and sin(elapsed * 2 + item2.k * 1.7 + item2.y) > 0.8 then
				v4 = v4 + 1
			end

			local v8 = v1[item2.k]

			if v8 and item2.s > v8.cut then
				local v9 = (elapsed - v8.t) / M.FALL

				if not (v9 >= 1) then
					v4 = v4 + v8.dir * floor(v9 * 3 + 0.5)
					front = front + floor(v9 * v9 * 12 + 0.5)
					v5 = v5 * (1 - fn3(v9))
				else
					v5 = 0
				end
			end

			if a6 and v5 > 0 then
				if a2.how == "break" then
					local v10 = a6 / M.SHATTER
					local v11 = fn4(item2.k * 7.1 + floor(item2.s * 4))

					v4 = v4 + (item2.x >= 0 and 1 or -1) * floor(v10 * (3 + v11 * 5) + 0.5)
					front = front + floor(-v10 * (2 + v11 * 3) + v10 * v10 * 14 + 0.5)
					v5 = v5 * (1 - fn3(v10))
				elseif v7 then
					local v12 = a6 / 0.5

					v4 = v4 + floor(sin(v12 * 5 + item2.k) + 0.5)
					front = front + floor(v12 * v12 * 12 + 0.5)
					v5 = v5 * (1 - fn3(v12))
				elseif item2.s > 1 - fn3(a6 / M.WITHER) then
					v5 = 0
				end
			end

			if v5 > 0 then
				if item2.kind == "rune" then
					v5 = v5 * (0.45 + 0.4 * (0.5 + 0.5 * sin(elapsed * 2 * pi / 1.8 + item2.k)))
				elseif item2.kind == "wood" and not a6 then
					local v13 = (elapsed - fn22(a2, item2.k)) / 0.35

					if v13 > 0 and v13 < 1 and abs(item2.s - v13) < 0.07 then
						v6 = gold
					end
				end

				fn5(v6, item2.kind == "flower" and v6 == s1.cream and min(v5 * 0.9, s2) or v5)
				fn6(lg, a1, v4, front)
			end
		end
	end
end

local function fn30(lg, a1, a2, a3)
	local v1, v2 = fn19(a2)
	local elapsed = a2.t or 0
	local v3 = a2.endT and elapsed >= a2.endT and elapsed - a2.endT or nil

	if a2._elder then
		fn27(lg, a1, a2, a3, v1, elapsed, v3)
	else
		fn29(lg, a1, a2, a3, v1, v2, elapsed, v3)
	end
end

local function fn31(a1)
	if not a1.prison then
		return 0
	end

	local elapsed = a1.t or 0

	if a1.endT and elapsed >= a1.endT then
		return 1 - fn3((elapsed - a1.endT) / 0.3)
	end

	return 1
end

local function fn32(lg, a1, a2)
	local elapsed = a2.t or 0
	local rx = a2._rx or 10
	local ht = a2._ht or 20
	local arrive = a2._arrive or 0

	if elapsed - arrive < 0.55 and arrive <= elapsed then
		local elder = a2._elder and 8 or 12

		for j = 1, elder do
			local v1 = fn2((elapsed - arrive - j * 0.008) / 0.5)

			if v1 > 0 and v1 < 1 then
				local v2 = floor((fn4(j * 3.1 + (a2.seed or 0)) - 0.5) * rx * 1.6 + 0.5)
				local v3 = 3 + fn4(j * 5.7) * 6
				local v4 = j % 4 == 0 and s1.leaf or j % 3 == 0 and s1.bark or s1.soil
				local v5 = v2 + (v2 >= 0 and 1 or -1) * floor(v1 * 4 + 0.5)
				local front = floor(-v1 * v3 * 2 + v1 * v1 * v3 * 2.2 + 0.5)

				fn5(v4, 1 - fn3(v1))
				fn6(lg, a1, v5, front)

				if a2._elder then
					fn6(lg, a1, v5 + 1, front)
					fn6(lg, a1, v5, front - 1)
					fn6(lg, a1, v5 + 1, front - 1)
				end
			end
		end
	end

	if a2._elder then
		return
	end

	for k = 1, 8 do
		local v6 = (elapsed - 0.18 - k * 0.04) / 0.5

		if v6 > 0 and v6 < 1 then
			local v7 = floor((fn4(k * 4.9 + (a2.seed or 0)) - 0.5) * rx * 1.8 + 0.5)
			local front2 = -floor(fn4(k * 8.3) * ht * 0.9 + 2)

			fn5(k % 2 == 0 and s1.gold or s1.lime, sin(v6 * pi) * 0.9)
			fn6(lg, a1, v7, front2)
		end
	end
end

local function fn33(lg, a1, a2)
	local elapsed = a2.t or 0
	local face = a2.face or 1
	local rx = a2._rx or 10
	local ht = a2._ht or 20
	local elder = a2._elder and fn24(a2) or nil

	for j, item2 in ipairs(a2.hits or {}) do
		local v1 = (elapsed - item2.t) / 0.4

		if v1 >= 0 and v1 < 1 then
			if not a2._elder then
				for k = 1, 4 do
					local v2 = floor(face * rx * 0.9 + face * (v1 * (2 + k)) + 0.5)
					local front = -floor(ht * (0.35 + 0.1 * k) + 0.5) + floor(-v1 * 3 + v1 * v1 * 12 + 0.5)

					fn5(k == 4 and s1.leaf or k % 2 == 0 and s1.woodL or s1.barkD, 1 - fn3(v1))
					fn6(lg, a1, v2, front)
				end
			else
				local order = a2._order and a2._order[1]

				for i2, item3 in ipairs(a2._order or {}) do
					if not elder[item3] or not elder[item3].br or not (elder[item3].br < item2.t) then
						order = item3

						break
					end
				end

				local meta = order and a2._meta[order]
				local v3 = meta and meta.x or face * rx
				local v4 = meta and meta.cut and meta.cut.y + 4 or -floor(ht * 0.4)

				for i3 = 1, 6 do
					local v5 = floor(v3 + face * (1 + v1 * (2 + i3 * 0.8)) + 0.5)
					local front2 = floor(v4 - v1 * (2 + i3 % 3) + v1 * v1 * 12 + 0.5)

					fn5(i3 % 3 == 0 and s1.leaf or i3 % 2 == 0 and s4.woodL or s1.barkD, 1 - fn3(v1))
					fn6(lg, a1, v5, front2)

					if i3 <= 3 then
						fn5(s1.ink, (1 - fn3(v1)) * 0.9)
						fn6(lg, a1, v5 + face, front2)
					end
				end
			end
		end
	end
end

local function fn34(lg, a1, a2)
	local elapsed = a2.t or 0

	if a2._elder and not M.ROOTED[a2.stompStyle or "none"] then
		return
	end

	local arrive = a2._arrive and a2._elder and a2._arrive or M.ROOT

	if not a2.fromX or elapsed > arrive + 0.45 then
		return
	end

	local pixel = a2.pixel or 2
	local v1 = (a2.fromX - (a2.gx or 0)) / pixel
	local v2 = (a2.fromY - (a2.gy or 0)) / pixel
	local dist = math.sqrt(v1 * v1 + v2 * v2)

	if dist < 2 then
		return
	end

	local v3 = floor(dist)
	local v4 = fn2(elapsed / arrive)
	local v5 = 1 - fn3((elapsed - arrive) / 0.4)
	local v6 = 1 - fn3((elapsed - arrive) / 0.25)
	local seen2 = {}

	for j = 0, v3 do
		local v7 = j / v3

		if v4 >= 1 - v7 then
			local v8 = floor(v1 * v7 + sin(v7 * 9 + (a2.seed or 0)) * 0.8 + 0.5)
			local v9 = floor(v2 * v7 + 0.5)
			local v10 = v8 * 4096 + v9

			if not seen2[v10] then
				seen2[v10] = true

				local v11 = abs(1 - v7 - v4) < 2.5 / v3

				if not a2._elder then
					fn5(j % 4 == 0 and s1.bark or s1.soil, 0.9 * v5)
					fn6(lg, a1, v8, v9 + (j % 3 == 1 and -1 or 0))

					if v11 and v6 > 0 then
						fn5(s1.lime, v6 * v5)
						fn6(lg, a1, v8, v9 + (j % 3 == 1 and -1 or 0))
					end

					if j % 5 == 2 and not v11 then
						fn5(s1.leaf, 0.8 * v5)
						fn6(lg, a1, v8, v9 - 1)
					end
				else
					local v12 = j % 6 == 3 and -1 or 0

					fn5(s4.woodL, 0.95 * v5)
					fn6(lg, a1, v8, v9 - 1 + v12)
					fn5(s1.wood, 0.95 * v5)
					fn6(lg, a1, v8, v9 + v12)
					fn5(s1.soil, 0.95 * v5)
					fn6(lg, a1, v8, v9 + 1)

					if v11 and v6 > 0 then
						fn5(s4.gold, v6 * v5)
						fn6(lg, a1, v8, v9 - 1 + v12)
						fn6(lg, a1, v8, v9 + v12)
						fn5(s4.pale, 0.8 * v6 * v5)
						fn6(lg, a1, v8, v9 - 2 + v12)
					end

					if j % 7 == 4 then
						local v13 = v5 * (1 - fn3((elapsed - arrive - 0.1) / 0.3))

						fn5(s4.sprout, 0.9 * v13)
						fn6(lg, a1, v8, v9 - 2)
						fn5(s1.lime, 0.9 * v13)
						fn6(lg, a1, v8 + 1, v9 - 3)
					end
				end
			end
		end
	end
end

local function fn35(lg, a1, a2, a3)
	if a2._elder then
		return
	end

	local elapsed = a2.t or 0
	local rx = a2._rx or 10
	local ry = a2._ry or 3
	local ht = a2._ht or 20

	for j = 1, 10 do
		local v1 = (elapsed - 0.12 - j * 0.025) / 0.7

		if v1 > 0 and v1 < 1 then
			local v2 = j * 2.4 + v1 * 5

			if sin(v2) >= 0 == a3 then
				local v3 = floor(cos(v2) * (rx + 1 + v1 * 3) + 0.5)
				local front = floor(sin(v2) * (ry + 1) - v1 * (ht + 6) + 0.5)

				fn5(j % 3 == 0 and s1.lime or j % 2 == 0 and s1.leaf or s1.deep, (a3 and 1 or 0.7) * (1 - fn3((v1 - 0.6) / 0.4)))
				fn6(lg, a1, v3, front)
			end
		end
	end

	local v4 = fn31(a2) * fn3((elapsed - 0.6) / 0.4)

	if a3 and v4 > 0 then
		for k = 1, 3 do
			local v5 = (elapsed - 0.6) / 1.6 + k / 3
			local v6 = v5 % 1
			local v7 = floor((fn4(k * 6.1 + floor(v5)) - 0.5) * rx * 1.6 + sin(v6 * 6 + k) + 0.5)
			local front2 = floor(-ht - 2 + v6 * (ht + 2) + 0.5)

			fn5(k == 2 and s1.straw or s1.leaf, sin(v6 * pi) * 0.9 * v4)
			fn6(lg, a1, v7, front2)
		end
	end
end

local function fn36(lg, a1, a2)
	local elapsed = a2.t or 0
	local rx = a2._rx or 10
	local ht = a2._ht or 20
	local v1 = fn31(a2) * fn3((elapsed - fn22(a2, 1)) / 0.3)

	if v1 <= 0 then
		return
	end

	if a2._elder then
		for j = 1, 3 do
			local v2 = elapsed * 2 * pi / 3.2 + j * 2.1
			local v3 = floor(cos(v2) * (rx + 3) + 0.5)
			local front = floor(-ht * 0.55 + sin(v2 * 0.7 + j) * ht * 0.25 + 0.5)
			local v4 = v1 * (0.55 + 0.4 * (0.5 + 0.5 * sin(elapsed * 2 * pi / 2 + j * 1.9)))

			fn5(s4.gold, v4)
			fn6(lg, a1, v3, front)
			fn5(s4.amber, v4 * 0.8)
			fn6(lg, a1, v3 - (cos(v2) >= 0 and 1 or -1), front)
		end

		return
	end

	for k = 1, 5 do
		local v5 = floor(sin(elapsed * 0.9 + k * 2.1) * rx * 0.55 + 0.5)
		local front2 = -floor(ht * (0.3 + 0.45 * fn4(k * 3.3)) + sin(elapsed * 1.3 + k) * 2 + 0.5)

		fn5(s1.gold, v1 * (0.4 + 0.45 * (0.5 + 0.5 * sin(elapsed * 2 * pi / 2 + k * 1.9))))
		fn6(lg, a1, v5, front2)
	end
end

local function fn37(lg, a1)
	local elapsed = a1.t or 0

	if elapsed > 0.8 then
		return
	end

	local v1 = (a1.gx or a1.fromX) >= a1.fromX and 1 or -1
	local v2 = moon_bolt.grid(a1.fromX + v1 * 6 * (a1.pixel or 2), a1.fromY, a1.pixel or 2)

	for j = 1, 2 do
		local v3 = (elapsed - (j - 1) * 0.12) / 0.55

		if v3 > 0 and v3 < 1 then
			local v4 = 4 + fn3(v3) * (j == 1 and 20 or 13)
			local v5 = v4 * 0.3
			local v6 = (1 - fn3(v3)) * fn3(v3 / 0.16) * (j == 1 and 0.6 or 0.42)
			local seen2 = {}
			local v7 = floor(v4 * 7)

			for k = 0, v7 - 1 do
				local v8 = k / v7 * 2 * pi
				local v9 = floor(cos(v8) * v4 + 0.5)
				local front = floor(sin(v8) * v5 + 0.5)
				local v10 = v9 * 4096 + front

				if not seen2[v10] then
					seen2[v10] = true

					fn5(front >= 0 and s1.soil or s1.bark, v6 * (front >= 0 and 1 or 0.75))
					fn6(lg, v2, v9, front)
				end
			end

			if j == 1 then
				for i2 = 1, 4 do
					local v11 = floor(v1 * v4 * (0.6 + i2 * 0.1) + 0.5)
					local front2 = floor(v5 * (i2 % 2 == 0 and 0.5 or -0.5) - v3 * (2 + i2 % 2) + 0.5)

					fn5(s1.soil, v6 * 0.8)
					fn6(lg, v2, v11, front2)
				end
			end
		end
	end
end

local function fn38(lg, a1)
	local elapsed = a1.t or 0

	if not a1.stomp or not a1.fromX or elapsed > 0.9 then
		return
	end

	local stompStyle = a1.stompStyle or "none"

	if stompStyle == "wave" then
		return fn37(lg, a1)
	end

	if stompStyle ~= "fissure" then
		return
	end

	local pixel = a1.pixel or 2
	local v1 = moon_bolt.grid(a1.fromX, a1.fromY, pixel)
	local angle = math.atan2(((a1.gy or a1.fromY) - a1.fromY) / pixel, ((a1.gx or a1.fromX) - a1.fromX) / pixel)
	local v2 = 1 - fn3((elapsed - 0.3) / 0.55)
	local v3 = fn3(elapsed / 0.14)
	local v4 = fn3(elapsed / 0.08) * (1 - fn3((elapsed - 0.08) / 0.35))

	if v4 > 0 then
		for front = -1, 0 do
			for j = -4, 4 do
				local v5 = (j / 4.5)^2 + (front / 1.2)^2

				if v5 <= 1 then
					fn5(s4.forest, 0.3 * v4)
					fn6(lg, v1, j, front)
					fn5(s4.gold, 0.35 * v4 * (1 - v5 * 0.6))
					fn6(lg, v1, j, front)
				end
			end
		end
	end

	for k = 1, 3 do
		local v6 = angle + (k - 2) * 0.38
		local v7 = floor((14 + fn4(k * 3.7) * 6) * v3 + 0.5)
		local total = 0
		local total2 = 0
		local v8 = {}

		for i2 = 1, v7 do
			total = total + cos(v6)
			total2 = total2 + sin(v6) * 0.5 + (i2 % 3 == 0 and (fn4(k * 9 + i2) > 0.5 and 0.6 or -0.6) or 0)

			local v9 = floor(total + 0.5)
			local front2 = floor(total2 + 0.5)

			if not v8[v9 * 4096 + front2] then
				v8[v9 * 4096 + front2] = true

				local v10 = v2 * (1 - i2 / (v7 + 6))

				fn5(s4.night, v10)
				fn6(lg, v1, v9, front2)
				fn5(s1.soil, v10)
				fn6(lg, v1, v9, front2 + 1)

				if i2 % 5 == 0 then
					fn5(s1.wood, v10)
					fn6(lg, v1, v9, front2 - 1)
					fn5(s4.woodL, v10)
					fn6(lg, v1, v9 + 1, front2 - 1)
				end
			end
		end
	end

	local cosA = cos(angle) >= 0 and 1 or -1

	for i3 = 1, 6 do
		local v11 = fn2((elapsed - i3 * 0.012) / 0.5)

		if v11 > 0 and v11 < 1 then
			local v12 = floor(cosA * fn4(i3 * 4.1) * 5 + (fn4(i3 * 2.3) - 0.5) * 4 + cosA * v11 * 3 + 0.5)
			local v13 = 4 + fn4(i3 * 6.7) * 5
			local front3 = floor(-v11 * v13 * 2 + v11 * v11 * v13 * 2.2 + 0.5)

			fn5(i3 % 3 == 0 and s1.leaf or i3 % 2 == 0 and s4.bark or s1.soil, 1 - fn3(v11))
			fn6(lg, v1, v12, front3)
			fn6(lg, v1, v12 + 1, front3)
			fn6(lg, v1, v12, front3 - 1)
			fn6(lg, v1, v12 + 1, front3 - 1)
		end
	end
end

local function fn39(lg, a1, a2)
	if not a2.prison then
		return
	end

	local elapsed = a2.t or 0
	local rx = a2._rx or 10
	local ht = a2._ht or 20
	local v1 = fn22(a2, 1) + 0.02

	if a2.endT and v1 >= a2.endT then
		return
	end

	for j = 1, 8 do
		local v2 = (elapsed - v1 - j * 0.02) / 0.9

		if v2 > 0 and v2 < 1 then
			local v3 = j % 2 == 0 and 1 or -1
			local v4 = floor(v3 * (rx * 0.55 + fn4(j * 7.3) * rx * 0.6) * fn3(v2 * 2) + sin(v2 * 6 + j) * 0.8 + 0.5)
			local front = floor(-ht - 2 - fn3(v2 * 1.6) * 3 + v2 * v2 * (ht + 4) + 0.5)
			local v5 = fn3(v2 / 0.1) * (1 - fn3((v2 - 0.55) / 0.45)) * fn31(a2)

			fn5(s4.gold, v5)
			fn6(lg, a1, v4, front)
			fn5(s4.amber, v5)
			fn6(lg, a1, v4 + v3, front)
		end
	end
end

local function fn40(lg, a1, a2)
	local elapsed = a2.t or 0
	local rx = a2._rx or 10
	local ht = a2._ht or 20
	local v1 = fn31(a2) * fn3((elapsed - fn22(a2, 1)) / 0.4)

	if v1 <= 0 then
		return
	end

	local v2 = (a2.face or 1) >= 0 and 1 or -1

	for j = 1, 3 do
		local v3 = elapsed / 2.4 + j / 3
		local v4 = v3 % 1
		local v5 = floor(v2 * (rx - 1 + fn4(j * 5.3 + floor(v3)) * 3) + sin(v4 * 5 + j) * 0.8 + 0.5)
		local front = -floor(2 + v4 * (ht - 2) + 0.5)
		local v6 = v1 * sin(v4 * pi) * 0.85

		fn5(s4.mint, v6)
		fn6(lg, a1, v5, front)
		fn5(s4.pale, v6 * 0.8)
		fn6(lg, a1, v5, front - 1)
	end
end

local function fn41(lg, a1, a2)
	local elapsed = a2.t or 0
	local rx = a2._rx or 10
	local ht = a2._ht or 20
	local v1 = fn31(a2) * fn3((elapsed - fn22(a2, 1) - 0.3) / 0.4)

	if v1 <= 0 then
		return
	end

	for j = 1, 5 do
		local v2 = elapsed / 2 + j / 5
		local v3 = v2 % 1
		local v4 = j % 2 == 0 and 1 or -1
		local v5 = floor(v4 * (rx * 0.75 + fn4(j * 7.7 + floor(v2)) * rx * 0.5) + sin(v3 * 7 + j) * 1.2 + 0.5)
		local front = floor(-ht - 1 + v3 * (ht + 1) + 0.5)
		local v6 = v1 * sin(v3 * pi)

		fn5(s4.gold, v6)
		fn6(lg, a1, v5, front)
		fn5(s4.amber, v6 * 0.9)
		fn6(lg, a1, v5, front + 1)
	end
end

local function fn42(a1)
	return moon_bolt.grid(a1.gx or 0, a1.gy or 0, a1.pixel or 2)
end

local function fn43(lg, a1)
	local v1 = fn42(a1)
	local v2, v3 = fn19(a1)

	if not not a1._elder then
		fn38(lg, a1)
	else
		local v4 = a1.endT and (a1.t or 0) >= a1.endT and (a1.t or 0) - a1.endT or nil
		local v5 = fn3((a1.t or 0) / 0.12) * (v4 and 1 - fn3(v4 / 0.4) or 1)

		for k, v in pairs(a1._meta) do
			local v6 = floor(v.x + 0.5)
			local front = v.front and 1 or -1

			fn5(s1.soil, v5 * 0.85)
			fn6(lg, v1, v6 - 1, front)
			fn6(lg, v1, v6, front)
			fn6(lg, v1, v6 + 1, front)
			fn5(s1.bark, v5 * 0.7)
			fn6(lg, v1, v6, front + 1)
		end
	end

	fn34(lg, v1, a1)
	fn30(lg, v1, a1, false)
	fn35(lg, v1, a1, false)
end

function M.drawGround(bf)
	for j, item2 in ipairs(bf and bf.vfx or {}) do
		if item2.kind == "bramble_prison" and not item2.finished and not item2._spellEcho then
			local lg = love.graphics

			lg.push("all")
			lg.setShader()
			lg.setBlendMode("alpha")
			fn43(lg, item2)
			lg.pop()
		end
	end
end

function M.draw(self)
	if not self or self.finished then
		return
	end

	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha")

	if self._spellEcho then
		fn43(lg, self)
	end

	local v1 = fn42(self)
	local v2, v3 = fn19(self)

	fn30(lg, v1, self, true)
	fn33(lg, v1, self)
	fn32(lg, v1, self)
	fn35(lg, v1, self, true)

	if v3 == "grove_ward" or v3 == "elder_shrine" then
		fn36(lg, v1, self)
	end

	if self._elder then
		fn40(lg, v1, self)
		fn39(lg, v1, self)
	end

	if v3 == "elder_bloom" then
		fn41(lg, v1, self)
	end

	lg.pop()
end

return M
