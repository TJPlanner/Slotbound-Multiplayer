-- Submodule: src.ui.effects.prophetic_mirror

local moon_bolt = require("src.ui.effects.moon_bolt")
local spell_echo = require("src.ui.effects.spell_echo")

local M = {
	RIM = 8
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

local function fn1(a1)
	return {
		tonumber(a1:sub(1, 2), 16) / 255,
		tonumber(a1:sub(3, 4), 16) / 255,
		tonumber(a1:sub(5, 6), 16) / 255
	}
end

local s1 = {
	ink = fn1("2B2928"),
	deep = fn1("372A5F"),
	violet = fn1("674BA0"),
	blue = fn1("839ED8"),
	star = fn1("FBFAFF"),
	lilac = fn1("EBC3FF"),
	pink = fn1("F9A2CC"),
	lavender = fn1("C7B0F6"),
	white = fn1("FFFFFF"),
	gold = fn1("FBF080"),
	bronze = fn1("C88850"),
	ochre = fn1("CFAB58"),
	night = fn1("45295A"),
	plum = fn1("714686"),
	sky = fn1("B9CBF2"),
	cream = fn1("FFF6C8"),
	dawn = fn1("FFE3F1")
}

M.P = s1

local s2 = 0.08
local s3 = 0.55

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

local function fn6(a1, lit, a2)
	return {
		a1[1] + (lit[1] - a1[1]) * a2,
		a1[2] + (lit[2] - a1[2]) * a2,
		a1[3] + (lit[3] - a1[3]) * a2
	}
end

local function fn7(lg, a1, a2, a3)
	lg.rectangle("fill", a1.ox + (a2 - 0.5) * a1.px, a1.oy + (a3 - 0.5) * a1.px, a1.px, a1.px)
end

M.ORB = {
	"...ooo...",
	"..oddvo..",
	".odvvsvo.",
	"odvvsssvo",
	"obvvvsvvo",
	"obbvvvvvo",
	".obbbbbo.",
	"..obbbo.."
}
M.ARCH = {
	".......o.......",
	"......oEo......",
	".....oEOEo.....",
	"....oEGOGEo....",
	"...oEG...GEo...",
	"..oEG.....GEo..",
	".oEG.......GEo.",
	"oEG.........GEo",
	"oEG.........GEo",
	"oEO.........OEo",
	"oEG.........GEo",
	"oEG.........GEo",
	"oEEEEEEEEEEEEEo",
	".ooooooooooooo."
}
M.MINI_ARCH = {
	"...o...",
	"..oEo..",
	".oEGEo.",
	"oEG.GEo",
	"oE...Eo",
	"oG...Go",
	"oEEEEEo"
}
M.STYLES = {
	"oracle_orb",
	"gilded_mirror",
	"star_oracle",
	"prism_veil"
}
M.STYLE = "oracle_orb"
M.LOOKS = {
	oracle_orb = {
		alpha = 0.55,
		hit = "frame",
		ambient = "glint",
		orb = {
			o = s1.ink,
			d = s1.deep,
			v = s1.violet,
			b = s1.blue,
			s = s1.star
		},
		lit = {
			d = s1.violet,
			v = s1.lavender,
			b = s1.lilac,
			s = s1.white
		},
		rim = {
			s1.violet,
			s1.pink
		},
		frame = {
			s1.lilac,
			s1.violet
		},
		ribbon = {
			s1.pink,
			s1.lilac,
			s1.blue
		},
		tail = s1.violet,
		pillar = {
			edge = s1.violet,
			body = s1.lilac,
			side = s1.pink,
			core = s1.white
		},
		mote = {
			s1.lilac,
			s1.pink,
			s1.blue
		},
		spiral = {
			{
				s1.violet,
				s1.pink
			},
			{
				s1.deep,
				s1.blue
			}
		},
		wash = s1.lilac,
		fringe = {
			{
				-1,
				0,
				s1.pink,
				0.32
			},
			{
				1,
				0,
				s1.blue,
				0.32
			}
		}
	},
	gilded_mirror = {
		alpha = 0.55,
		hit = "arch",
		ambient = "sheen",
		orb = {
			o = s1.ink,
			d = s1.deep,
			v = s1.violet,
			b = s1.blue,
			s = s1.star
		},
		lit = {
			d = s1.violet,
			v = s1.lavender,
			b = s1.sky,
			s = s1.white
		},
		arch = {
			o = s1.ink,
			E = s1.gold,
			G = s1.bronze,
			O = s1.ochre
		},
		frame = {
			s1.gold,
			s1.bronze
		},
		ribbon = {
			s1.gold,
			s1.cream,
			s1.ochre
		},
		tail = s1.bronze,
		pillar = {
			edge = s1.bronze,
			body = s1.gold,
			side = s1.ochre,
			core = s1.cream
		},
		mote = {
			s1.gold,
			s1.cream,
			s1.lilac
		},
		spiral = {
			{
				s1.bronze,
				s1.gold
			},
			{
				s1.violet,
				s1.cream
			}
		},
		wash = s1.cream,
		fringe = {
			{
				-1,
				0,
				s1.gold,
				0.3
			},
			{
				1,
				0,
				s1.lilac,
				0.26
			}
		}
	},
	star_oracle = {
		alpha = 0.55,
		hit = "star",
		ambient = "stars",
		orb = {
			o = s1.ink,
			d = s1.night,
			v = s1.deep,
			b = s1.violet,
			s = s1.gold
		},
		lit = {
			d = s1.deep,
			v = s1.violet,
			b = s1.blue,
			s = s1.cream
		},
		rim = {
			s1.deep,
			s1.blue
		},
		frame = {
			s1.gold,
			s1.deep
		},
		ribbon = {
			s1.blue,
			s1.gold,
			s1.violet
		},
		tail = s1.deep,
		pillar = {
			edge = s1.deep,
			body = s1.blue,
			side = s1.sky,
			core = s1.cream
		},
		mote = {
			s1.gold,
			s1.sky,
			s1.lilac
		},
		spiral = {
			{
				s1.deep,
				s1.gold
			},
			{
				s1.night,
				s1.sky
			}
		},
		wash = s1.blue,
		fringe = {
			{
				-1,
				0,
				s1.lilac,
				0.3
			},
			{
				1,
				0,
				s1.gold,
				0.24
			}
		}
	},
	prism_veil = {
		alpha = 0.5,
		hit = "spectrum",
		ambient = "facets",
		orb = {
			o = s1.ink,
			d = s1.violet,
			v = s1.lavender,
			b = s1.sky,
			s = s1.white
		},
		lit = {
			d = s1.lavender,
			v = s1.lilac,
			b = s1.dawn,
			s = s1.white
		},
		bands = {
			s1.pink,
			s1.lilac,
			s1.sky
		},
		sectors = {
			s1.pink,
			s1.lilac,
			s1.sky
		},
		sectorDeep = {
			s1.plum,
			s1.violet,
			s1.blue
		},
		frame = {
			s1.white,
			s1.violet
		},
		ribbon = {
			s1.pink,
			s1.lilac,
			s1.sky
		},
		tail = s1.violet,
		pillar = {
			edge = s1.violet,
			body = s1.lilac,
			side = s1.pink,
			side2 = s1.sky,
			core = s1.white
		},
		mote = {
			s1.pink,
			s1.lilac,
			s1.sky
		},
		spiral = {
			{
				s1.plum,
				s1.pink
			},
			{
				s1.blue,
				s1.sky
			}
		},
		wash = s1.lilac,
		fringe = {
			{
				-1,
				0,
				s1.pink,
				0.4
			},
			{
				1,
				0,
				s1.sky,
				0.4
			},
			{
				0,
				-1,
				s1.lavender,
				0.2
			}
		}
	}
}

function M.look(self)
	return M.LOOKS[self and self.style or ""] or M.LOOKS[M.STYLE]
end

local function fn8(lg, a1, a2, a3, a4, a5, a6, a7)
	local count = #a2
	local v1 = #a2[1]
	local v2 = floor(v1 / 2)
	local v3 = floor(count / 2)

	for i = 1, count do
		local v4 = a2[i]

		for j = 1, v1 do
			local v5 = v4:sub(j, j)
			local v6 = a3[v5]

			if v6 then
				local v7 = a4 + j - 1 - v2
				local v8 = a5 + i - 1 - v3

				if not a7 or not a7.keep or a7.keep(v7, v8, v5) then
					v6 = a7 and a7.tint and a7.tint(v7, v8, v5) or v6

					local lit = a7 and a7.lit and a7.lit[v5]

					if lit and (a7.u or 0) > 0 then
						v6 = fn6(v6, lit, a7.u)
					end

					fn5(v6, a6)
					fn7(lg, a1, v7, v8)
				end
			end
		end
	end
end

local s4 = {}

local function fn9(a1)
	local v1 = s4[a1]

	if v1 then
		return v1
	end

	local list = {}

	for i = -a1 - 1, a1 + 1 do
		for j = -a1 - 1, a1 + 1 do
			if abs(sqrt(j * j + i * i) - a1) < 0.5 then
				list[#list + 1] = {
					j,
					i,
					atan2(i, j)
				}
			end
		end
	end

	s4[a1] = list

	return list
end

local function fn10(lg, a1, a2, a3, a4, elapsed)
	if a4 <= 0 or a3 < 2 then
		return
	end

	for i = 0, 1 do
		for j, item in ipairs(fn9(a3 - i)) do
			local v1

			if not a2.sectors then
				v1 = a2.rim[i + 1]
			else
				local v2 = floor((item[3] + (elapsed or 0) * 2 * pi / 3.6) / (2 * pi) * 3 % 3) + 1

				v1 = i == 0 and a2.sectorDeep[v2] or a2.sectors[v2]
			end

			fn5(v1, a4)
			fn7(lg, a1, item[1], item[2])
		end
	end
end

local function fn11(lg, a1, a2, a3, a4, a5, a6, elapsed)
	if a3 < 0 or a6 < a3 then
		return
	end

	local v1 = a3 / a6

	fn10(lg, a1, a2, floor(a4 + (a5 - a4) * fn3(v1 / 0.6) + 0.5), fn3(a3 / s2) * (1 - fn3((v1 - 0.35) / 0.65)), elapsed)
end

local function fn12(a1)
	return a1.texel or a1.pixel or 2
end

local function fn13(lg, a1, a2, a3, a4, a5, a6, a7, a8)
	local v1 = moon_bolt.grid(a3, a4, fn12(a1))
	local v2

	if a2.bands then
		local v3 = floor((a1.t or 0) / 0.6)

		function v2(a9, a10, a11)
			if a11 == "d" or a11 == "v" or a11 == "b" then
				return fn6(a2.orb[a11], a2.bands[(a9 - a10 + v3) % 3 + 1], 0.55)
			end
		end
	end

	fn8(lg, v1, M.ORB, a2.orb, 0, 0, a5, {
		lit = a2.lit,
		u = a6,
		keep = a7,
		tint = v2
	})

	if a8 and a2.arch then
		fn8(lg, v1, M.ARCH, a2.arch, 0, -1, a5, {
			keep = a7
		})
	end

	return v1
end

local function fn14(a1)
	local state = a1.state
	local v1 = (state == "watch" or state == "capture" or state == "arm") and floor(sin((a1.t or 0) * 2 * pi / 1.4) + 0.5) or 0

	return a1.x or 0, (a1.y or 0) + v1 * fn12(a1)
end

local function fn15(a1, a2)
	local v1 = fn12(a1)
	local fromX = a1.fromX or a1.sx or 0
	local fromY = a1.fromY or a1.sy or 0
	local v2 = a1.x or fromX
	local v3 = a1.y or fromY
	local v4 = 1 - (1 - a2) * (1 - a2)

	return fromX + (v2 - fromX) * v4, fromY + (v3 - fromY) * v4 - sin(a2 * pi) * (12 + ((a1.index or 1) - 1) * 7) * v1
end

local function fn16(lg, a1, a2, a3, a4, a5, a6, a7, a8)
	for i = 1, a3 do
		local v1 = fn4(a4 + i * 3.1) * 2 * pi
		local v2 = (0.35 + fn4(a4 + i * 7.7) * 0.65) * a5 * fn3(a6)

		fn5(a2[(i - 1) % #a2 + 1], a7 * (1 - fn3((a6 - 0.45) / 0.55)))
		fn7(lg, a1, floor(cos(v1) * v2 + 0.5), floor(sin(v1) * v2 * 0.8 + a6 * a6 * (a8 or 0) + 0.5))
	end
end

local function fn17(lg, a1, a2, a3, a4, a5, a6)
	local v1 = a3 * 4096 + a4

	if a2[v1] then
		return
	end

	a2[v1] = true

	fn5(a5, a6)
	fn7(lg, a1, a3, a4)
end

local function fn18(lg, a1, a2)
	local sx = a1.sx
	local sy = a1.sy

	if not sx then
		return
	end

	local v1 = moon_bolt.grid(sx, sy, a1.pixel or 2)
	local elapsed = a1.t or 0
	local v2 = fn2(elapsed / 0.45)
	local v3 = fn3(elapsed / s2)
	local v4 = 17 - 8 * fn3(v2)
	local v5 = {}

	for i = 0, 1 do
		local spiral = a2.spiral[i + 1]

		for j = 2, 1, -1 do
			for k = 0, 47 do
				local v6 = k / 47
				local v7 = i * pi + v6 * 3.4 - elapsed * 5
				local v8 = v4 * (1 - v6 * 0.62) + (j == 1 and 1 or 0)
				local v9 = v3 * fn3((v6 + 0.05) / 0.35)

				fn17(lg, v1, v5, floor(cos(v7) * v8 + 0.5), floor(sin(v7) * v8 * 0.8 + 0.5), spiral[j == 2 and 2 or 1], v9)
			end
		end
	end
end

local function fn19(lg, a1, a2, a3)
	if a3 > 0.6 then
		return
	end

	local v1 = moon_bolt.grid(a1.fromX or a1.sx or 0, a1.fromY or a1.sy or 0, a1.pixel or 2)
	local v2 = fn3(a3 / s2) * (1 - fn3((a3 - 0.08) / 0.4))
	local v3 = floor(5 + 2 * fn3(a3 / 0.2) + 0.5)

	for i = -v3, v3 do
		for j = -v3, v3 do
			local dist = sqrt(j * j + i * i * 1.1)

			if dist <= v3 then
				local v4 = dist > v3 - 1 and (a2.rim and a2.rim[1] or a2.frame[2]) or dist > v3 - 2.5 and (a2.rim and a2.rim[2] or a2.frame[1]) or s1.lilac

				fn5(v4, v2 * (dist > v3 - 1 and 0.8 or 0.6))
				fn7(lg, v1, j, i)
			end
		end
	end

	fn5(s1.white, v2 * s3)

	for k = -1, 1 do
		for i2 = -1, 1 do
			if abs(i2) + abs(k) < 2 then
				fn7(lg, v1, i2, k)
			end
		end
	end

	fn16(lg, v1, a2.mote, 14, 11, 20, fn2(a3 / 0.6), v2)
end

local function fn20(lg, a1, a2)
	local v1 = fn2(((a1.t or 0) - (a1.flyAt or 0)) / (a1.fly or 0.42))
	local v2 = fn12(a1)
	local v3, v4 = fn15(a1, v1)
	local v5 = moon_bolt.grid(v3, v4, v2)
	local v6 = {}

	fn13(lg, a1, a2, v3, v4, 1, 0.6 * (1 - v1))

	for i = -4, 4 do
		for j = -4, 4 do
			v6[i * 4096 + j] = true
		end
	end

	local v7 = v3
	local v8 = v4
	local v9 = 0.34

	for k = 1, 60 do
		local v10 = v1 - k * v9 / 60

		if v10 <= 0 then
			break
		end

		local v11, v12 = fn15(a1, v10)
		local v13 = v7 - v11
		local v14 = v8 - v12
		local dist = sqrt(v13 * v13 + v14 * v14)
		local v15 = dist > 0 and -v14 / dist or 0
		local v16 = dist > 0 and v13 / dist or 1
		local v17 = (v11 - v5.ox) / v2
		local v18 = (v12 - v5.oy) / v2
		local v19 = k / 60
		local v20 = 1 - v19 * v19

		if v19 < 0.55 then
			fn17(lg, v5, v6, floor(v17 + 0.5), floor(v18 + 0.5), a2.ribbon[2], v20)
			fn17(lg, v5, v6, floor(v17 - v15 + 0.5), floor(v18 - v16 + 0.5), a2.ribbon[1], v20)
			fn17(lg, v5, v6, floor(v17 + v15 + 0.5), floor(v18 + v16 + 0.5), a2.ribbon[3], v20)
		else
			fn17(lg, v5, v6, floor(v17 + 0.5), floor(v18 + 0.5), a2.tail, v20)
		end

		if k % 9 == 4 then
			local v21 = fn4(k * 1.7 + (a1.index or 1)) < 0.5 and -1 or 1

			fn17(lg, v5, v6, floor(v17 + v15 * v21 * 3 + 0.5), floor(v18 + v16 * v21 * 3 + 1 + 0.5), a2.mote[k % #a2.mote + 1], v20 * 0.9)
		end

		v7, v8 = v11, v12
	end
end

local function fn21(lg, a1, a2, a3, a4)
	if a4 <= 0 then
		return
	end

	local pillar = a2.pillar
	local v1 = (a1.orbY or 18) + 2
	local elapsed = a1.t or 0
	local v2 = {
		[3] = {
			pillar.edge,
			0.75
		},
		[2] = {
			pillar.side,
			0.85
		},
		{
			pillar.body,
			0.9
		}
	}

	for i = 4, v1 do
		local v3 = (i - 4) / (v1 - 4)
		local v4 = a4 * fn3((i - 3) / 2) * (1 - fn3((v3 - 0.8) / 0.2) * 0.6)
		local v5 = 0.88 + 0.12 * sin(i * 0.5 - elapsed * 7)

		for j = -3, 3 do
			local v6 = v2[abs(j)]

			if v6 then
				local v7 = v6[1]

				if j > 0 and abs(j) == 2 and pillar.side2 then
					v7 = pillar.side2
				end

				fn5(v7, v4 * v6[2] * v5)
				fn7(lg, a3, j, i)
			end
		end

		fn5(pillar.body, v4 * 0.9 * v5)
		fn7(lg, a3, 0, i)
		fn5(pillar.core, v4 * s3 * v5)
		fn7(lg, a3, 0, i)
	end

	for k = 1, 6 do
		local v8 = k % 2 == 0 and -1 or 1
		local v9 = (elapsed * 0.9 + k * 0.19) % 1

		fn5(a2.mote[(k - 1) % #a2.mote + 1], a4 * (1 - v9))
		fn7(lg, a3, v8 * floor(4 + v9 * 5 + 0.5), floor(v1 - 2 + v9 * 3 + 0.5))
	end
end

local function fn22(lg, a1, a2, a3)
	local ally = a1.ally

	if not ally then
		return
	end

	local v1 = fn12(a1)
	local v2 = ((ally.y or 0) - a3.oy) / v1
	local v3 = ((ally.x or 0) - a3.ox) / v1
	local elapsed = a1.t or 0

	for i = 0, 9 do
		local v4 = (elapsed * 1.4 + i / 10) % 1
		local v5 = (fn4(i * 5.3) - 0.5) * 14 * (1 - v4)

		fn5(a2.mote[i % #a2.mote + 1], fn3(v4 / 0.2) * (1 - fn3((v4 - 0.8) / 0.2)))
		fn7(lg, a3, floor(v3 * (1 - v4) + v5 + 0.5), floor(5 + (v2 - 5) * (1 - v4) + 0.5))
	end
end

local function fn23(lg, a1, a2, a3, elapsed)
	if a2.ambient == "sheen" then
		local v1 = elapsed % 2 / 2

		if v1 < 0.45 then
			fn5(s1.white, s3 * sin(v1 / 0.45 * pi))

			local v2 = floor(-6 + v1 / 0.45 * 12 + 0.5)

			for i = -3, 2 do
				local v3 = v2 - i

				if v3 >= -3 and v3 <= 3 then
					fn7(lg, a3, v3, i)
				end
			end
		end

		local sinA = sin(elapsed % 2.4 / 2.4 * pi)^2

		fn5(s1.cream, 0.5 * sinA)
		fn7(lg, a3, 0, -7)
		fn7(lg, a3, -6, 0)
		fn7(lg, a3, 6, 0)
	elseif a2.ambient == "stars" then
		for j = 0, 5 do
			local v4 = pi + (j + 0.5) / 6 * pi
			local v5 = floor(cos(v4) * 13 + 0.5)
			local v6 = floor(sin(v4) * 11 + 0.5)
			local sinA2 = sin((elapsed + j * 0.41) % 2.4 / 2.4 * pi)^2

			fn5(s1.deep, 0.5 + 0.3 * sinA2)
			fn7(lg, a3, v5 + 1, v6 + 1)
			fn5(j % 2 == 0 and s1.gold or s1.sky, 0.35 + 0.65 * sinA2)
			fn7(lg, a3, v5, v6)

			if sinA2 > 0.5 then
				fn5(s1.cream, (sinA2 - 0.5) / 0.5 * 0.5)
				fn7(lg, a3, v5 + 1, v6)
				fn7(lg, a3, v5, v6 - 1)
			end
		end
	else
		local sinA3 = sin(elapsed % 1.6 / 1.6 * pi)^2

		fn5(s1.white, sinA3 * s3)
		fn7(lg, a3, 1, -1)

		if a2.ambient == "facets" then
			for k = 0, 2 do
				local v7 = -elapsed * 2 * pi / 3 + k / 3 * 2 * pi
				local v8 = floor(cos(v7) * 12 + 0.5)
				local v9 = floor(sin(v7) * 6 + 0.5)

				fn5(a2.sectorDeep[k + 1])
				fn7(lg, a3, v8, v9 + 1)
				fn5(a2.sectors[k + 1])
				fn7(lg, a3, v8, v9)
			end
		end
	end
end

local function fn24(lg, a1, a2, a3)
	local ARCH = M.ARCH

	for i = 1, #ARCH do
		local v1 = fn3((a3 - (#ARCH - i) * 0.015) / 0.18)

		if v1 > 0 then
			fn8(lg, a2, {
				ARCH[i]
			}, a1.arch, 0, i - 9 - floor((1 - v1) * 6 + 0.5), v1)
		end
	end
end

local function fn25(lg, a1, a2, a3, a4, a5)
	if a4 < 0 or a4 > 0.7 then
		return
	end

	local target = a3.target
	local v1 = target and target.x or a3.x or 0
	local v2 = target and target.y or a3.y or 0
	local v3 = moon_bolt.grid(v1, v2, fn12(a1))
	local v4 = fn3(a4 / s2) * (1 - fn3((a4 - 0.2) / 0.5)) * a5

	if a3.heal then
		for i = 0, 2 do
			fn5(a2.mote[i + 1], v4)
			fn7(lg, v3, (i - 1) * 3, floor(-4 - a4 * 18 - i))
		end

		return
	end

	if a2.hit == "frame" then
		fn16(lg, v3, a2.mote, 6, 3 + (a3.at or 0), 7, fn2(a4 / 0.6), v4, 5)
	elseif a2.hit == "arch" then
		fn8(lg, v3, M.MINI_ARCH, a2.arch, 0, floor(-9 + 3 * fn3(a4 / 0.15) + 0.5), v4)

		local v5 = fn2((a4 - 0.12) / 0.22)

		if v5 > 0 and v5 < 1 then
			fn5(s1.white, v4 * s3 * sin(v5 * pi))

			local v6 = floor(-4 + v5 * 8 + 0.5)

			for j = -2, 2 do
				fn7(lg, v3, v6 - j, j - 9)
			end
		end
	elseif a2.hit == "star" then
		local v7 = fn2(a4 / 0.14)

		if not (v7 < 1) then
			fn16(lg, v3, {
				s1.gold,
				s1.sky,
				s1.cream
			}, 6, 5 + (a3.at or 0), 6, fn2((a4 - 0.14) / 0.5), v4, 6)
		else
			local v8 = floor(-16 + 14 * v7 + 0.5)

			for k = 3, 1, -1 do
				fn5(k == 1 and s1.gold or s1.sky, v4 * (1 - k / 4))
				fn7(lg, v3, -k, v8 - k)
			end

			fn5(s1.deep, v4)
			fn7(lg, v3, 1, v8 + 1)
			fn5(s1.cream, v4)
			fn7(lg, v3, 0, v8)
		end
	else
		local v9 = fn2(a4 / 0.2)

		for i2 = -1, 1 do
			local v10 = floor(-7 + 14 * v9 + 0.5)

			for i3 = -3, 3 do
				fn5(a2.mote[i2 + 2], v4 * (1 - abs(i3) / 4))
				fn7(lg, v3, v10 + i3 + i2 * 2, -i3 + i2 * 2)
			end
		end
	end
end

local function fn26(lg, a1, a2)
	local v1

	for i, item in ipairs(a1.hits or {}) do
		local v2 = v1 and max(0.25, fn2(((item.at or 0) - v1) * 3)^2) or 1

		fn25(lg, a1, a2, item, (a1.t or 0) - (item.at or 0), v2)

		v1 = item.at
	end
end

function M.draw(self)
	if not self or self.finished then
		return
	end

	local lg = love.graphics
	local v1 = M.look(self)

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha")

	local state = self.state
	local elapsed = self.t or 0
	local v2 = (self.index or 1) == 1

	if state == "cast" then
		if v2 then
			fn18(lg, self, v1)
		end
	elseif state == "fly" then
		if v2 then
			fn19(lg, self, v1, elapsed - (self.flyAt or 0))
		end

		fn20(lg, self, v1)
	elseif state == "watch" or state == "capture" or state == "arm" or state == "echo" then
		local v3, v4 = fn14(self)
		local v5 = moon_bolt.grid(v3, v4, fn12(self))
		local v6 = elapsed - (self.watchAt or elapsed)
		local v7 = 0
		local v8 = 0
		local v9 = 0

		if state == "capture" then
			v7 = fn3((elapsed - (self.captureAt or elapsed)) / 0.15)
		elseif state == "arm" then
			v7 = 1
			v8 = fn3((elapsed - (self.armAt or elapsed)) / 0.15)
			v9 = v8
		elseif state == "echo" then
			local v10 = elapsed - (self.echoAt or elapsed)

			v7 = 1 - 0.4 * fn3(v10 / 1.5)
			v8 = 1 - fn3((v10 - 0.5) / 0.6)
			v9 = 1 - fn3((v10 - 0.7) / 0.35)
		end

		fn21(lg, self, v1, v5, v9)

		local armAt = self.armAt

		if v1.arch then
			if v6 < 0.35 then
				fn24(lg, v1, v5, v6)
			else
				fn8(lg, v5, M.ARCH, v1.arch, 0, -1, 1)
			end

			local v11 = max(v8, v7 * 0.5, 1 - fn3(v6 / 0.5))

			if v11 > 0 then
				for i = -4, 3 do
					for j = -4, 4 do
						if abs(j) + abs(i + 0.5) * 0.9 < 5.5 then
							fn5(s1.cream, 0.45 * v11)
							fn7(lg, v5, j, i)
						end
					end
				end
			end
		else
			fn11(lg, v5, v1, v6, 4, M.RIM + 1, 0.5, elapsed)

			if armAt then
				fn11(lg, v5, v1, elapsed - armAt, 5, M.RIM + 3, 0.6, elapsed)
			end
		end

		fn13(lg, self, v1, v3, v4, 1, v7)

		if state == "watch" then
			fn23(lg, self, v1, v5, elapsed)
		elseif state == "capture" then
			fn22(lg, self, v1, v5)
		end

		fn26(lg, self, v1)
	elseif state == "break" or state == "fade" then
		local v12 = elapsed - (self.endAt or elapsed)
		local v13 = self.x or 0
		local v14 = self.y or 0
		local v15 = moon_bolt.grid(v13, v14, fn12(self))

		if state ~= "break" then
			local v16 = fn2(v12 / 0.5)

			local function fn27(a1, a2)
				return fn4(a1 * 17 + a2 * 5) > v16
			end

			fn13(lg, self, v1, v13, v14, 1 - v16, 0, fn27, true)
		else
			local v17 = fn2(v12 / 0.55)

			for k, item in ipairs({
				{
					M.ORB,
					v1.orb,
					0
				},
				v1.arch and {
					M.ARCH,
					v1.arch,
					-1
				} or nil
			}) do
				local v18 = item[1]
				local v19 = item[2]
				local count = #v18
				local v20 = #v18[1]

				for i2 = 1, count do
					for i3 = 1, v20 do
						local v21 = v19[v18[i2]:sub(i3, i3)]

						if v21 then
							local v22 = i3 - 1 - floor(v20 / 2)
							local v23 = item[3] + i2 - 1 - floor(count / 2)
							local v24 = fn4(v22 * 13 + v23 * 7)
							local v25 = fn4(v22 * 5 - v23 * 11)

							fn5(v21, 1 - fn3((v17 - 0.3) / 0.7))
							fn7(lg, v15, floor(v22 * (1 + v17 * (0.4 + v25)) + (v24 - 0.5) * v17 * 6 + 0.5), floor(v23 + v17 * v17 * (6 + v24 * 10) + 0.5))
						end
					end
				end
			end

			fn26(lg, self, v1)
		end
	end

	lg.pop()
end

spell_echo.oracle = M

return M
