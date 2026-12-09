-- Submodule: src.ui.effects.lich_bolt

local abyssal_ray = require("src.ui.effects.abyssal_ray")
local moon_bolt = require("src.ui.effects.moon_bolt")

local M = {
	SIZE = 16,
	FRAMES = 4,
	SPEED = 0.1,
	STYLE = "lich_comet"
}
local floor = math.floor
local max = math.max
local min = math.min
local sin = math.sin
local cos = math.cos
local pi = math.pi
local sqrt = math.sqrt
local abs = math.abs

local function fn1()
	return love.graphics
end

local function fn2(a1)
	return {
		tonumber(a1:sub(1, 2), 16) / 255,
		tonumber(a1:sub(3, 4), 16) / 255,
		tonumber(a1:sub(5, 6), 16) / 255
	}
end

local s1 = {
	ink = fn2("2B2928"),
	green = fn2("48D060"),
	deep = fn2("209830"),
	bone = fn2("D8F8F8"),
	steel = fn2("98C0D0"),
	gold = fn2("F7F757"),
	ochre = fn2("DFC76F"),
	navy = fn2("373757"),
	dusk = fn2("4F4F77")
}

M.C = s1

local s2 = 0.08
local s3 = 0.55

local function fn3(a1)
	return max(0, min(1, a1))
end

local function fn4(a1)
	a1 = fn3(a1)

	return a1 * a1 * (3 - 2 * a1)
end

local function fn5(a1)
	return fn4((a1 or 0) / s2)
end

local function fn6(a1, a2, a3)
	return fn5(a1) * (1 - fn4((a1 - s2 - (a2 or 0)) / (a3 or 0.3)))
end

local function fn7(a1)
	return sin(a1 * 12.9898 + 4.1414) * 43758.5453 % 1
end

local function fn8(a1, a2, a3)
	return {
		a1[1] + (a2[1] - a1[1]) * a3,
		a1[2] + (a2[2] - a1[2]) * a3,
		a1[3] + (a2[3] - a1[3]) * a3
	}
end

local s4 = {
	SKULL = {
		".ooooo.",
		"oBBBBBo",
		"oGGBGGo",
		"oBBoBBo",
		".oBBBo.",
		".oSSSo.",
		"..ooo.."
	}
}
local s5 = {
	o = s1.ink,
	B = s1.bone,
	G = s1.green,
	S = s1.steel
}

local function fn9(a1, a2, a3, a4)
	if a2 >= 0 and a2 < 16 and a3 >= 0 and a3 < 16 then
		a1[#a1 + 1] = {
			a2,
			a3,
			a4
		}
	end
end

function s4.soul_skull(a1, a2)
	local v1 = {}
	local v2 = 8
	local v3 = 4

	if not a1 then
		for i = 0, 7 do
			local sinA = sin(a2 * 1.57 + i * 0.9)
			local v4 = 1 + i * 0.42 + sinA * 0.7
			local v5 = 7.5 + sin(a2 * 1.57 + i * 0.7) * 0.6

			for j = 0, 15 do
				local v6 = abs(j + 0.5 - v5)

				if v6 <= v4 then
					fn9(v1, i + 1, j, v6 <= v4 - 1 and s1.green or s1.deep)
				end
			end
		end
	end

	for k, item in ipairs(s4.SKULL) do
		for i2 = 1, #item do
			local v7 = s5[item:sub(i2, i2)]

			if v7 then
				local v8 = v2 + i2 - 1
				local v9 = v3 + k - 1

				if not a1 then
					fn9(v1, v8, v9, v7)
				elseif fn7(v8 * 31 + v9 * 7) > (a2 - 1) * 0.24 then
					local v10 = a2 * 0.45

					fn9(v1, floor(v8 + (v8 - 11) * v10 + 0.5), floor(v9 + (v9 - 7) * v10 + 0.5), a2 >= 3 and (v7 == s1.bone and s1.steel or s1.deep) or v7)
				end
			end
		end
	end

	return v1
end

function s4.wraith_comet(a1, a2)
	if not a1 then
		return s4.wraith_comet_nova(false, a2)
	end

	local v1 = {}
	local v2 = 10
	local v3 = 8

	for i = 0, 15 do
		for j = 0, 15 do
			local v4 = j + 0.5 - v2
			local v5 = i + 0.5 - v3
			local dist = sqrt(v4 * v4 + v5 * v5)

			if dist <= 3.4 and fn7(j * 17 + i * 3) > (a2 - 1) * 0.26 then
				local v6 = dist <= 1.3 and s1.bone or dist <= 2.4 and s1.green or s1.deep

				if a2 >= 3 then
					v6 = v6 == s1.bone and s1.green or s1.deep
				end

				local v7 = fn7(j * 7 + i * 13) * 2 * pi
				local v8 = a2 * (0.5 + fn7(j * 29 + i * 5)) * 0.9

				fn9(v1, floor(j + cos(v7) * v8 - a2 * 0.4 + 0.5), floor(i + sin(v7) * v8 * 0.6 - a2 * 0.7 + 0.5), v6)
			end
		end
	end

	return v1
end

function s4.wraith_comet_nova(a1, a2)
	local v1 = {}
	local v2 = 10
	local v3 = 8

	for i = 0, 15 do
		for j = 0, 15 do
			local v4 = j + 0.5 - v2
			local v5 = i + 0.5 - v3
			local dist = sqrt(v4 * v4 + v5 * v5)

			if not a1 then
				local v6 = 3.4 + ((a2 == 2 or a2 == 4) and 0.45 or 0)

				if dist <= 1.3 then
					fn9(v1, j, i, s1.bone)
				elseif dist <= 2.4 then
					fn9(v1, j, i, s1.green)
				elseif dist <= v6 then
					fn9(v1, j, i, s1.deep)
				elseif dist <= v6 + 0.9 and v4 > -1 then
					fn9(v1, j, i, s1.ink)
				elseif v4 < 0 and abs(v5) <= (1 - (-v4 - v6) / 6) * 1.6 and -v4 - v6 < 6 then
					fn9(v1, j, i, (j + a2) % 2 == 0 and s1.green or s1.deep)
				end
			else
				local v7 = 2.5 + a2

				if abs(dist - v7) <= 0.55 and fn7(j * 17 + i * 3 + a2) > (a2 - 1) * 0.2 then
					fn9(v1, j, i, a2 >= 3 and s1.deep or s1.green)
				end

				if a2 == 1 and dist <= 1.3 then
					fn9(v1, j, i, s1.bone)
				end
			end
		end
	end

	return v1
end

function s4.death_crescent(a1, a2)
	local v1 = {}
	local v2 = 8
	local v3 = 8
	local v4 = (a2 - 1) * pi / 2 + pi / 4
	local v5 = v2 - cos(v4) * 2.6
	local v6 = v3 - sin(v4) * 2.6

	for i = 0, 15 do
		for j = 0, 15 do
			local v7 = j + 0.5
			local v8 = i + 0.5
			local v9 = sqrt((v7 - v2)^2 + (v8 - v3)^2)
			local v10 = sqrt((v7 - v5)^2 + (v8 - v6)^2)

			if v9 <= 6.3 and v10 > 5.3 then
				local v11 = v9 > 5.3 and s1.bone or v10 < 6.3 and s1.deep or s1.green

				if not a1 then
					fn9(v1, j, i, v11)
				elseif fn7(j * 13 + i * 29) > (a2 - 1) * 0.25 then
					local v12 = v7 < v2 and -1 or 1

					fn9(v1, floor(j + v12 * a2 * 0.8 + 0.5), floor(i - a2 * 0.5 + 0.5), a2 >= 3 and s1.deep or v11)
				end
			end
		end
	end

	return v1
end

function s4.cursed_sigil(a1, a2)
	local v1 = {}
	local v2 = 8
	local v3 = 8

	for i = 0, 15 do
		for j = 0, 15 do
			local v4 = j + 0.5 - v2
			local v5 = i + 0.5 - v3
			local dist = sqrt(v4 * v4 + v5 * v5)
			local angle = math.atan2(v5, v4)

			if not a1 then
				if abs(dist - 5) <= 0.55 then
					fn9(v1, j, i, s1.gold)
				elseif dist > 5.6 and dist <= 7.2 then
					local v6 = (a2 - 1) * pi / 4

					for k = 0, 3 do
						local v7 = (angle - v6 - k * pi / 2 + pi) % (2 * pi) - pi

						if abs(v7) * dist < 0.7 then
							fn9(v1, j, i, s1.ochre)
						end
					end
				elseif dist <= 0.9 then
					fn9(v1, j, i, s1.bone)
				elseif dist <= 1.9 then
					fn9(v1, j, i, s1.green)
				elseif dist <= 2.6 then
					fn9(v1, j, i, s1.deep)
				end
			else
				local v8 = 5 + a2 * 0.8

				if abs(dist - v8) <= 0.55 and fn7(j * 7 + i * 23 + a2 * 5) > (a2 - 1) * 0.22 then
					fn9(v1, j, i, a2 >= 3 and s1.ochre or s1.gold)
				end

				if a2 <= 2 and dist <= 1.9 then
					fn9(v1, j, i, a2 == 1 and s1.green or s1.deep)
				end
			end
		end
	end

	return v1
end

M.STYLES = {
	"soul_skull",
	"wraith_comet",
	"death_crescent",
	"cursed_sigil",
	"wraith_comet_nova"
}

local s6 = {
	shade = fn2("186820"),
	sky = fn2("8CADC6"),
	slate = fn2("608898"),
	white = fn2("FFFFFF")
}

M.LC = s6
M.LORD_STYLE = "lord_comet"
M.LORD_STYLES = {
	"lord_comet",
	"lord_twin",
	"lord_skull",
	"lord_legion"
}
s4.SIZE = {
	lord_legion = 24,
	lord_comet = 24,
	lord_skull = 24,
	lord_twin = 24
}

local function fn10(a1, a2, a3, a4)
	if a2 >= 0 and a2 < 24 and a3 >= 0 and a3 < 24 then
		a1[#a1 + 1] = {
			a2,
			a3,
			a4
		}
	end
end

function s4.lordOrb(a1, a2, a3, a4, a5, a6)
	for i = 0, 23 do
		for j = 0, 23 do
			local v1 = j + 0.5 - a3
			local v2 = i + 0.5 - a4
			local dist = sqrt(v1 * v1 + v2 * v2)

			if dist <= a5 * 0.38 then
				fn10(a1, j, i, s1.bone)
			elseif dist <= a5 * 0.62 then
				fn10(a1, j, i, s1.green)
			elseif dist <= a5 * 0.85 then
				fn10(a1, j, i, s1.deep)
			elseif dist <= a5 then
				fn10(a1, j, i, s6.shade)
			elseif dist <= a5 + 0.9 and v1 > -1.5 then
				fn10(a1, j, i, s1.ink)
			elseif a6 and v1 < 0 and a6 > -v1 - a5 and abs(v2) <= (1 - (-v1 - a5) / a6) * a5 * 0.55 then
				fn10(a1, j, i, (j + a2) % 2 == 0 and s1.green or s1.deep)
			end
		end
	end
end

function s4.lordScatter(a1, a2)
	local v1 = {}

	for i, item in ipairs(a1) do
		local v2 = item[1]
		local v3 = item[2]
		local v4 = item[3]

		if fn7(v2 * 17 + v3 * 3 + 101) > (a2 - 1) * 0.26 then
			local v5 = fn7(v2 * 7 + v3 * 13 + 5) * 2 * pi
			local v6 = a2 * (0.6 + fn7(v2 * 29 + v3 * 5 + 9)) * 1.1

			if a2 >= 3 then
				v4 = (v4 == s1.bone or v4 == s6.white) and s1.green or v4 == s1.ink and s6.shade or s1.deep
			end

			fn10(v1, floor(v2 + cos(v5) * v6 - a2 * 0.5 + 0.5), floor(v3 + sin(v5) * v6 * 0.6 - a2 * 0.8 + 0.5), v4)
		end
	end

	return v1
end

function s4.lord_comet(a1, a2)
	local v1 = {}
	local v2 = 5 + ((a2 == 2 or a2 == 4) and 0.5 or 0)

	s4.lordOrb(v1, a2, 15, 13, v2, 9)

	for i = -1, 1 do
		local v3 = i == 0 and 4 or 3

		for j = 0, v3 - 1 do
			fn10(v1, 14 + i * 3, 12 - floor(v2) - j, j == v3 - 1 and s1.gold or s1.ochre)
		end
	end

	if a1 then
		return s4.lordScatter(v1, a2)
	end

	return v1
end

function s4.lord_twin(a1, a2)
	local v1 = {}
	local v2 = (a2 - 1) * pi / 2

	for i = 0, 1 do
		local v3 = 14 + cos(v2 + i * pi) * 3.6
		local v4 = 12 + sin(v2 + i * pi) * 3.6

		for j = 0, 23 do
			for k = 0, 23 do
				local v5 = sqrt((k + 0.5 - v3)^2 + (j + 0.5 - v4)^2)

				if v5 <= 1.1 then
					fn10(v1, k, j, s1.bone)
				elseif v5 <= 2.2 then
					fn10(v1, k, j, i == 0 and s1.green or s1.steel)
				elseif v5 <= 3.2 then
					fn10(v1, k, j, i == 0 and s1.deep or s6.slate)
				elseif v5 <= 3.9 then
					fn10(v1, k, j, s1.ink)
				end
			end
		end
	end

	if a1 then
		return s4.lordScatter(v1, a2)
	end

	return v1
end

s4.LORD_SKULL = {
	"..y.y.y..",
	"..yyyyy..",
	".ooooooo.",
	"oBBBBBBBo",
	"oBGGBGGBo",
	"oBGGBGGBo",
	"oBBBoBBBo",
	".oBBBBBo.",
	".oSoSoSo.",
	"..ooooo.."
}

local s7 = {
	y = s1.gold,
	o = s1.ink,
	B = s1.bone,
	G = s1.green,
	S = s1.steel
}

function s4.lord_skull(a1, a2)
	local v1 = {}

	for i = 0, 11 do
		local sinA = sin(a2 * 1.57 + i * 0.8)
		local v2 = 1.2 + i * 0.45 + sinA * 0.8
		local v3 = 12 + sin(a2 * 1.57 + i * 0.6) * 0.7

		for j = 0, 23 do
			local v4 = abs(j + 0.5 - v3)

			if v4 <= v2 then
				fn10(v1, i + 1, j, v4 <= v2 - 1.2 and s1.green or v4 <= v2 - 0.5 and s1.deep or s6.shade)
			end
		end
	end

	for k, item in ipairs(s4.LORD_SKULL) do
		for i2 = 1, #item do
			local v5 = s7[item:sub(i2, i2)]

			if v5 then
				fn10(v1, 10 + i2, 6 + k, v5)
			end
		end
	end

	if a1 then
		return s4.lordScatter(v1, a2)
	end

	return v1
end

function s4.lord_legion(a1, a2)
	local v1 = {}

	s4.lordOrb(v1, a2, 15, 12, 5.5, 8)

	local v2 = (a2 - 1) * pi / 2

	for i = 0, 1 do
		for j = 1, 5 do
			local v3 = v2 + i * pi + j * 0.5
			local v4 = 1 + j * 0.7

			fn10(v1, floor(15 + cos(v3) * v4), floor(12 + sin(v3) * v4), s6.shade)
		end
	end

	if a1 then
		return s4.lordScatter(v1, a2)
	end

	return v1
end

local s8 = {}

function M.sheet(a1)
	a1 = s4[a1] and a1 or M.STYLE

	if s8[a1] then
		return s8[a1]
	end

	local SIZE = s4.SIZE[a1] or 16
	local imgData = love.image.newImageData(SIZE * M.FRAMES, SIZE * 2)

	for i = 0, 1 do
		for j = 1, M.FRAMES do
			for k, item in ipairs(s4[a1](i == 1, j)) do
				local v1 = item[3]

				imgData:setPixel((j - 1) * SIZE + item[1], i * SIZE + item[2], v1[1], v1[2], v1[3], 1)
			end
		end
	end

	s8[a1] = imgData

	return imgData
end

function M.register(a1, a2, a3, a4)
	a4 = a4 or "Lich"

	local v1 = a4 == "LichLord" and M.LORD_STYLE or M.STYLE

	a3 = s4[a3 or ""] and a3 or v1

	local SIZE = s4.SIZE[a3] or 16
	local v2 = M.sheet(a3)
	local v3 = fn1().newImage(v2)

	v3:setFilter("nearest", "nearest")

	local imgW, imgH = v2:getDimensions()

	for i, item in ipairs({
		a4 .. "Projectile",
		a4 .. "ProjectileGone"
	}) do
		local v4 = {}
		local v5 = {}

		for j = 1, M.FRAMES do
			local v6 = (j - 1) * SIZE
			local v7 = (i - 1) * SIZE

			v4[j] = fn1().newQuad(v6, v7, SIZE, SIZE, imgW, imgH)

			local v8 = SIZE
			local v9 = SIZE
			local v10 = -1
			local v11 = -1

			for k = 0, SIZE - 1 do
				for i2 = 0, SIZE - 1 do
					local pxR, pxG, pxB, pxA = v2:getPixel(v6 + i2, v7 + k)

					if pxA > 0 then
						v8, v9, v10, v11 = min(v8, i2), min(v9, k), max(v10, i2), max(v11, k)
					end
				end
			end

			v5[j] = v8 <= v10 and {
				x = v8,
				y = v9,
				w = v10 - v8 + 1,
				h = v11 - v9 + 1
			} or {
				y = 0,
				x = 0,
				w = SIZE,
				h = SIZE
			}
		end

		a1[item] = {
			dmgMul = 1,
			preciseAlphaCollision = true,
			image = v3,
			imageData = v2,
			frameW = SIZE,
			frameH = SIZE,
			frames = M.FRAMES,
			speed = M.SPEED,
			quads = v4,
			bounds = v5,
			travelSpeed = i == 1 and 180 or 0,
			animation = i == 1 and "idle" or "gone",
			rowY = (i - 1) * SIZE,
			lichStyle = a3
		}

		if a2 then
			a2[item] = {
				found = true,
				used = "generated:" .. a3,
				iw = imgW,
				ih = imgH,
				frameW = SIZE,
				frameH = SIZE,
				rowY = (i - 1) * SIZE
			}
		end
	end

	return a1[a4 .. "Projectile"]
end

local s9 = {}

local function fn11(a1, a2, a3, distFn)
	if s9[a1] == nil then
		local ok, res = pcall(function()
			local imgData = love.image.newImageData(a2, a3)

			imgData:mapPixel(function(a4, a5)
				local v2 = (a4 + 0.5) / (a2 / 2) - 1
				local v3 = (a5 + 0.5) / (a3 / 2) - 1

				return 1, 1, 1, fn3(distFn(v2, v3))
			end)

			local v1 = fn1().newImage(imgData)

			v1:setFilter("linear", "linear")

			return v1
		end)

		s9[a1] = ok and res or false
	end

	return s9[a1] or nil
end

local function fn12()
	return fn11("glow", 64, 64, function(a1, a2)
		return math.exp(-(a1 * a1 + a2 * a2) * 3.2) - 0.04
	end)
end

local function fn13()
	return fn11("line", 8, 64, function(a1)
		return math.exp(-a1 * a1 * 5) - 0.03
	end)
end

local s10

local function fn14()
	if s10 == nil then
		local ok, res = pcall(fn1().newShader, "vec4 effect(vec4 color, Image tex, vec2 uv, vec2 sc) {\n  return vec4(color.rgb, color.a * Texel(tex, uv).a);\n}\n")

		s10 = ok and res or false
	end

	return s10 or nil
end

local function fn15(a1, a2, a3, a4, a5, a6)
	local v1 = fn12()

	if not v1 or a5 <= 0 or a3 <= 0 then
		return
	end

	if a6 then
		fn1().setBlendMode("alpha")
		fn1().setColor(a6[1], a6[2], a6[3], min(0.75, a5 * 1.1))
		fn1().draw(v1, a1, a2, 0, a3 * 1.15 / 32, a3 * 1.15 / 32, 32, 32)
	end

	fn1().setBlendMode("add")
	fn1().setColor(a4[1], a4[2], a4[3], min(0.8, a5))
	fn1().draw(v1, a1, a2, 0, a3 / 32, a3 / 32, 32, 32)
	fn1().setBlendMode("alpha")
end

local s11 = {}

local function fn16(a1, a2, a3)
	local count = #a1

	if count < 2 or a2 <= 0 then
		return
	end

	local list = {}

	for i = 1, count do
		local v1 = a1[i]
		local v2 = a1[max(1, i - 1)]
		local v3 = a1[min(count, i + 1)]
		local v4 = v3[1] - v2[1]
		local v5 = v3[2] - v2[2]
		local dist = sqrt(v4 * v4 + v5 * v5)

		if dist < 1e-06 then
			v4, v5, dist = 1, 0, 1
		end

		local v6 = -v5 / dist * v1[3] * 0.5
		local v7 = v4 / dist * v1[3] * 0.5
		local v8 = v1[5]
		local v9 = fn3(v1[4] * a2)
		local v10 = (i - 1) / (count - 1)

		list[#list + 1] = {
			v1[1] + v6,
			v1[2] + v7,
			0,
			v10,
			v8[1],
			v8[2],
			v8[3],
			v9
		}
		list[#list + 1] = {
			v1[1] - v6,
			v1[2] - v7,
			1,
			v10,
			v8[1],
			v8[2],
			v8[3],
			v9
		}
	end

	local v11 = s11[#list]

	if v11 == nil then
		local ok, res = pcall(fn1().newMesh, #list, "strip", "stream")

		v11 = ok and res or false
		s11[#list] = v11
	end

	if not v11 then
		return
	end

	v11:setVertices(list)

	local v12 = fn13()

	if v12 then
		v11:setTexture(v12)
	end

	fn1().setBlendMode(a3 == "alpha" and "alpha" or "add")
	fn1().setColor(1, 1, 1, 1)
	fn1().draw(v11)
	fn1().setBlendMode("alpha")
end

local function fn17(a1, a2, a3, a4, a5, fn44)
	local list = {}
	local v1 = a3 - a1
	local v2 = a4 - a2
	local dist = sqrt(v1 * v1 + v2 * v2)
	local v3 = 0
	local v4 = 0

	if dist > 1e-06 then
		v3, v4 = -v2 / dist, v1 / dist
	end

	for i = 0, a5 do
		local v5 = i / a5
		local v6, v7, v8, v9 = fn44(v5)

		v9 = v9 or 0
		list[#list + 1] = {
			a1 + v1 * v5 + v3 * v9,
			a2 + v2 * v5 + v4 * v9,
			v6,
			v7,
			v8
		}
	end

	return list
end

local function fn18(a1, a2, a3, a4, a5)
	if a5 <= 0 then
		return
	end

	fn1().setColor(a4[1], a4[2], a4[3], min(1, a5))
	fn1().rectangle("fill", floor(a1 / a3) * a3, floor(a2 / a3) * a3, a3, a3)
end

local function fn19(a1, a2, a3, a4, a5, a6, a7, a8)
	if a6 <= 0 or a3 <= 0 then
		return
	end

	local list = {}

	for i = 0, 28 do
		local v1 = i / 28 * 2 * pi

		list[#list + 1] = {
			a1 + cos(v1) * a3,
			a2 + sin(v1) * a3 * (a7 or 1),
			a4,
			1,
			a5
		}
	end

	fn16(list, a6, a8)
end

local function fn20(a1, quads, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11)
	local v1 = fn14()

	if not v1 or not a1 or not quads or a10 <= 0 then
		return
	end

	fn1().setShader(v1)
	fn1().setBlendMode(a11 == "alpha" and "alpha" or "add")
	fn1().setColor(a9[1], a9[2], a9[3], min(1, a10))
	fn1().draw(a1, quads, a2, a3, a4, a5, a6, a7, a8)
	fn1().setShader()
	fn1().setBlendMode("alpha")
end

local function fn21(a1, a2, ha, a3, a4, a5, a6, a7, a8)
	if a7 <= 0 or ha < 0 or ha >= 0.4 then
		return
	end

	local v1 = ha / 0.4

	for i = 1, a3 do
		local v2 = (i / a3 + fn7(i + a8) * 0.3) * 2 * pi
		local v3 = a4 * (0.55 + 0.45 * fn7(i * 3.3 + a8)) * (1 - (1 - v1)^2)
		local v4 = a6[(i - 1) % #a6 + 1]

		fn18(a1 + cos(v2) * v3, a2 + sin(v2) * v3 * 0.8 + 10 * a5 * v1 * v1, a5, v4, a7 * (1 - v1) * (v4 == s1.bone and s3 * 1.4 or 1))
	end
end

function M.calm(a1)
	return max(0.25, fn3((tonumber(a1) or 9) * 3)^2)
end

M.LOOKS = {}

local function fn22(a1, a2, a3, a4, a5, fn44, a6, fn45, a7)
	a7 = a7 or s1.green

	fn16(fn17(a1, a2, a3, a4, a5, function(a8)
		return fn44(a8) * 2.2 + 4, a8^1.1, s1.navy, fn45 and fn45(a8)
	end), a6, "alpha")
	fn16(fn17(a1, a2, a3, a4, a5, function(a8)
		return fn44(a8), fn4(a8 / 0.3) * 0.95, fn8(s1.deep, a7, a8), fn45 and fn45(a8)
	end), a6, "alpha")
	fn16(fn17(a1, a2, a3, a4, a5, function(a8)
		return fn44(a8) * 0.45, fn4(a8 / 0.4) * s3, fn8(s1.green, s1.bone, a8 * 0.5), fn45 and fn45(a8)
	end), a6)
end

local function fn23(a1, a2, a3, a4, a5, a6, a7)
	fn19(a1, a2, a3, a4 * 2.4 + 2, s1.navy, 0.8 * a6, a7, "alpha")
	fn19(a1, a2, a3, a4, a5, 0.95 * a6, a7, "alpha")
	fn19(a1, a2, a3, a4 * 0.4, s1.bone, s3 * 0.8 * a6, a7)
end

M.LOOKS.soul_skull = {
	back = function(a1)
		local v1 = a1.T
		local v2 = a1.len(26 * v1)

		if v1 < v2 then
			local v3 = a1.x - a1.dx * v2
			local v4 = a1.y - a1.dy * v2

			fn22(v3, v4, a1.x, a1.y, 12, function(a2)
				return (1.5 + 6 * a2) * v1
			end, a1.a)

			for i = 0, 1 do
				fn16(fn17(v3, v4, a1.x, a1.y, 12, function(a2)
					return 1.3 * v1, fn4(a2 / 0.3) * (1 - a2 * 0.4), s1.green, sin(a2 * 9 - a1.age * 12 + i * pi) * 2.8 * v1 * (1 - a2 * 0.6)
				end), a1.a, "alpha")
			end

			for j = 0, 4 do
				local v5 = (a1.age * 1.4 + j / 5) % 1
				local v6 = 1 - v5

				fn18(a1.x - a1.dx * v2 * v6 + -a1.dy * sin(v5 * 7 + j) * 4 * v1, a1.y - a1.dy * v2 * v6 + a1.dx * sin(v5 * 7 + j) * 4 * v1, v1, j % 2 == 0 and s1.green or s1.bone, sin(pi * v5) * a1.a)
			end
		end

		if not a1.hit then
			for k = 1, 2 do
				fn20(a1.image, a1.quad, a1.x - a1.dx * 7 * k * v1, a1.y - a1.dy * 7 * k * v1, a1.rot, a1.sx, a1.sy, a1.ox, a1.oy, s1.deep, 0.55 / k * a1.a, "alpha")
			end
		end
	end,
	front = function(a1)
		local v1 = a1.T

		if not a1.hit then
			fn15(a1.x, a1.y, 9 * v1, s1.green, 0.4 * a1.a)

			return
		end

		local ha = a1.ha
		local v2 = fn6(a1.ha, 0.05, 0.3) * a1.calm
		local v3 = fn4(ha / 0.3)

		fn15(a1.hx, a1.hy, 16 * v1, s1.green, 0.5 * v2, s1.navy)
		fn23(a1.hx, a1.hy, (3 + 12 * v3) * v1, 2.2 * v1, s1.green, v2, 0.9)

		for i = 1, 6 do
			local v4 = -pi / 2 + (i - 3.5) * 0.36
			local v5 = (6 + 10 * fn4(ha / 0.25)) * v1

			fn22(a1.hx, a1.hy, a1.hx + cos(v4) * v5, a1.hy + sin(v4) * v5, 8, function(a2)
				return (2.4 - 1.6 * a2) * v1
			end, (1 - fn4((ha - 0.1) / 0.3)) * a1.calm, function(a2)
				return sin(a2 * 6 - ha * 14 + i) * 1.5 * v1 * a2
			end)
		end

		fn21(a1.hx, a1.hy, ha, 9, 16 * v1, v1, {
			s1.bone,
			s1.steel,
			s1.bone
		}, a1.calm, 3)
	end
}
M.LOOKS.wraith_comet_nova = {
	back = function(a1)
		local v1 = a1.T
		local v2 = a1.len(40 * v1)

		if v2 <= v1 then
			return
		end

		local v3 = a1.x - a1.dx * v2
		local v4 = a1.y - a1.dy * v2

		fn22(v3, v4, a1.x, a1.y, 14, function(a2)
			return (1 + 5 * a2) * v1
		end, a1.a)

		local v5 = v2 / (12 * v1)

		for i = 0, 1 do
			fn16(fn17(v3, v4, a1.x, a1.y, 18, function(a2)
				return 1.3 * v1, fn4(a2 / 0.2) * a2, i == 0 and s1.green or s1.steel, sin(2 * pi * v5 * a2 - a1.age * 10 + i * pi) * 3.2 * v1 * a2
			end), a1.a, "alpha")
		end

		for j = 0, 5 do
			local v6 = (a1.age * 1.1 + j / 6) % 1
			local v7 = 1 - v6

			fn18(a1.x - a1.dx * v2 * v7 - a1.dy * (j - 2.5) * v6 * 2 * v1, a1.y - a1.dy * v2 * v7 + a1.dx * (j - 2.5) * v6 * 2 * v1, v1, j % 3 == 0 and s1.bone or s1.green, (1 - v6) * a1.a)
		end
	end,
	front = function(a1)
		local v1 = a1.T

		if not a1.hit then
			fn15(a1.x, a1.y, 10 * v1, s1.green, 0.45 * a1.a)
			fn15(a1.x, a1.y, 4 * v1, s1.bone, s3 * 0.7 * a1.a)

			return
		end

		local ha = a1.ha
		local v2 = fn6(a1.ha, 0.05, 0.3) * a1.calm
		local v3 = fn4(ha / 0.3)

		fn15(a1.hx, a1.hy, 17 * v1, s1.green, 0.5 * v2, s1.navy)
		fn23(a1.hx, a1.hy, (4 + 14 * v3) * v1, (3 - 1.5 * v3) * v1, s1.green, v2, 0.85)

		if ha > 0.06 then
			fn23(a1.hx, a1.hy, (2 + 19 * fn4((ha - 0.06) / 0.3)) * v1, 1.2 * v1, s1.steel, 0.85 * v2, 0.85)
		end

		fn21(a1.hx, a1.hy, ha, 10, 18 * v1, v1, {
			s1.green,
			s1.bone,
			s1.green,
			s1.steel
		}, a1.calm, 5)

		local v4 = (8 + 18 * fn4(ha / 0.35)) * v1

		fn22(a1.hx, a1.hy, a1.hx, a1.hy - v4, 10, function(a2)
			return (2.6 - 1.6 * a2) * v1
		end, (1 - fn4((ha - 0.12) / 0.3)) * a1.calm, function(a2)
			return sin(a2 * 5 - ha * 9) * 3 * v1 * a2
		end, s1.steel)
	end
}
M.LOOKS.wraith_comet = {
	back = M.LOOKS.wraith_comet_nova.back,
	front = function(a1)
		local v1 = a1.T

		if not a1.hit then
			fn15(a1.x, a1.y, 10 * v1, s1.green, 0.45 * a1.a)
			fn15(a1.x, a1.y, 4 * v1, s1.bone, s3 * 0.7 * a1.a)

			return
		end

		fn21(a1.hx, a1.hy, a1.ha, 12, 18 * v1, v1, {
			s1.green,
			s1.bone,
			s1.green,
			s1.steel
		}, a1.calm, 5)
	end
}
M.LOOKS.death_crescent = {
	back = function(a1)
		local v1 = a1.T
		local v2 = a1.len(18 * v1)

		if v1 < v2 then
			fn22(a1.x - a1.dx * v2, a1.y - a1.dy * v2, a1.x, a1.y, 8, function(a2)
				return (1 + 2 * a2) * v1
			end, a1.a)
		end

		if a1.hit then
			return
		end

		for i = 1, 2 do
			local quads = a1.asset and a1.asset.quads and a1.asset.quads[(a1.frame - 1 - i) % #a1.asset.quads + 1]

			fn20(a1.image, quads, a1.x - a1.dx * 5 * i * v1, a1.y - a1.dy * 5 * i * v1, a1.rot, a1.sx, a1.sy, a1.ox, a1.oy, s1.deep, 0.6 / i * a1.a, "alpha")
		end

		local v3 = -a1.age * 2 * pi * 2.5 * (a1.sx < 0 and -1 or 1)
		local list = {}
		local list2 = {}

		for j = 0, 12 do
			local v4 = j / 12
			local v5 = v3 - 2.2 * (1 - v4)
			local v6 = a1.x + cos(v5) * 7.5 * v1
			local v7 = a1.y + sin(v5) * 7.5 * v1

			list[#list + 1] = {
				v6,
				v7,
				(1 + 2 * v4) * v1,
				v4 * 0.95,
				fn8(s1.deep, s1.green, v4)
			}
			list2[#list2 + 1] = {
				v6,
				v7,
				(0.4 + 0.8 * v4) * v1,
				v4 * 0.7,
				s1.bone
			}
		end

		fn16(list, a1.a, "alpha")
		fn16(list2, s3 * a1.a)
	end,
	front = function(a1)
		local v1 = a1.T

		if not a1.hit then
			fn15(a1.x, a1.y, 8 * v1, s1.green, 0.35 * a1.a)

			return
		end

		local ha = a1.ha
		local v2 = fn6(a1.ha, 0.05, 0.3) * a1.calm

		fn15(a1.hx, a1.hy, 15 * v1, s1.green, 0.45 * v2, s1.navy)

		local v3 = 1 - fn4((ha - 0.12) / 0.28)

		for i = 0, 1 do
			local v4 = fn4((ha - i * 0.05) / 0.08)

			if v4 > 0 then
				local v5 = i == 0 and 1 or -1
				local v6 = 12 * v1
				local v7 = a1.hx - v6
				local v8 = a1.hy - v5 * v6
				local v9 = a1.hx - v6 + 2 * v6 * v4
				local v10 = a1.hy - v5 * v6 + 2 * v5 * v6 * v4

				fn16(fn17(v7, v8, v9, v10, 8, function(a2)
					return 4.8 * v1 * sin(pi * a2), 1, s1.navy
				end), 0.65 * v3 * a1.calm, "alpha")
				fn16(fn17(v7, v8, v9, v10, 8, function(a2)
					return 3 * v1 * sin(pi * a2), 1, s1.green
				end), 0.95 * v3 * a1.calm, "alpha")
				fn16(fn17(v7, v8, v9, v10, 8, function(a2)
					return 1 * v1 * sin(pi * a2), 1, s1.bone
				end), s3 * v3 * a1.calm)
			end
		end

		fn21(a1.hx, a1.hy, ha, 10, 17 * v1, v1, {
			s1.green,
			s1.deep,
			s1.bone
		}, a1.calm, 9)
	end
}
M.LOOKS.cursed_sigil = {
	back = function(a1)
		local v1 = a1.T
		local v2 = a1.len(30 * v1)

		if v2 <= v1 then
			return
		end

		local v3 = a1.x - a1.dx * v2
		local v4 = a1.y - a1.dy * v2

		fn22(v3, v4, a1.x, a1.y, 10, function(a2)
			return (1 + 2 * a2) * v1
		end, 0.9 * a1.a)

		for i = 1, 9 do
			local v5 = i * 3.2 * v1

			if v5 < v2 then
				local sinA = sin(i * 1.7 + a1.age * 3) * 2.5 * v1

				fn18(a1.x - a1.dx * v5 - a1.dy * sinA, a1.y - a1.dy * v5 + a1.dx * sinA, v1, i % 2 == 0 and s1.gold or s1.ochre, (1 - i / 10) * a1.a)
			end
		end
	end,
	front = function(a1)
		local v1 = a1.T

		if not a1.hit then
			fn15(a1.x, a1.y, 9 * v1, s1.green, 0.35 * a1.a)
			fn23(a1.x, a1.y, 8 * v1, 1.1 * v1, s1.gold, 0.85 * a1.a)

			for i = 0, 5 do
				local v2 = a1.age * 1.2 + i * pi / 3

				fn18(a1.x + cos(v2) * 8 * v1, a1.y + sin(v2) * 8 * v1, v1, s1.ochre, a1.a)
			end

			for j = 0, 2 do
				local v3 = -a1.age * 3 + j * 2 * pi / 3

				fn18(a1.x + cos(v3) * 5.5 * v1, a1.y + sin(v3) * 5.5 * v1, v1, s1.green, a1.a)
			end

			return
		end

		local ha = a1.ha
		local v4 = fn6(a1.ha, 0.06, 0.3) * a1.calm
		local v5 = fn4(ha / 0.25)
		local v6 = (1 - fn4((ha - 0.14) / 0.28)) * a1.calm

		fn15(a1.hx, a1.hy, 16 * v1, s1.green, 0.45 * v4, s1.navy)

		local v7 = (6 + 9 * v5) * v1

		fn23(a1.hx, a1.hy, v7, 1.6 * v1, s1.gold, v6, 0.85)
		fn23(a1.hx, a1.hy, (3 + 5 * v5) * v1, 1.4 * v1, s1.green, 0.9 * v6, 0.85)

		for k = 0, 7 do
			local v8 = ha * 0.9 + k * pi / 4
			local v9 = a1.hx + cos(v8) * (v7 + 2.5 * v1)
			local v10 = a1.hy + sin(v8) * (v7 + 2.5 * v1) * 0.85

			fn18(v9, v10, v1, s1.ochre, v6)
			fn18(v9 + cos(v8) * v1, v10 + sin(v8) * v1 * 0.85, v1, s1.gold, v6)
		end

		fn21(a1.hx, a1.hy, ha, 8, 16 * v1, v1, {
			s1.gold,
			s1.ochre,
			s1.bone
		}, a1.calm, 11)
	end
}

local function fn24(a1, a2, ha, a3, a4, a5, a6, a7, a8)
	if a7 <= 0 or ha < 0 or ha > 0.4 then
		return
	end

	local v1 = fn4(ha / 0.08)
	local v2 = 1 - fn4((ha - 0.06) / 0.3)

	for i = 1, a3 do
		local v3 = (i / a3 + (fn7(i + a8) - 0.5) * 0.35) * 2 * pi
		local v4 = a4 * 0.8 * (0.6 + 0.4 * fn7(i * 2.7 + a8)) * v1

		fn22(a1, a2, a1 + cos(v3) * v4, a2 + sin(v3) * v4 * 0.85, 6, function(a9)
			return (4 - 3.4 * a9) * a5
		end, v2 * a7, nil, a6[(i - 1) % #a6 + 1])
	end
end

local function fn25(a1, a2, ha, a3, a4, a5, a6, a7, a8)
	fn21(a1, a2, ha, a3, a4, 2 * a5, a6, a7, a8)
end

local function fn26(a1, a2, a3, a4, a5, a6, a7, a8, a9, a10)
	local v1 = a5 / (12 * a6)

	for i, item in ipairs(a8) do
		local v2 = (i - 1) * 2 * pi / #a8

		fn16(fn17(a1, a2, a3, a4, 20, function(a11)
			return 1.5 * a6, fn4(a11 / 0.2) * a11, item, sin(2 * pi * v1 * a11 - a7 * 10 + v2) * a9 * a11
		end), a10, "alpha")
	end
end

local function fn27(a1, a2, a3, a4)
	local v1 = a1.T

	for i = 0, a3 - 1 do
		local v2 = (a1.age * 1.1 + i / a3) % 1
		local v3 = 1 - v2
		local v4 = (i - (a3 - 1) / 2) * v2 * 2 * v1
		local v5 = a4[i % #a4 + 1]

		fn18(a1.x - a1.dx * a2 * v3 - a1.dy * v4, a1.y - a1.dy * a2 * v3 + a1.dx * v4, v1, v5, (1 - v2) * a1.a * (v5 == s1.bone and s3 * 1.4 or 1))
	end
end

local function fn28(a1, a2, a3, a4)
	fn15(a1, a2, 12 * a3, s1.green, 0.45 * a4)
	fn15(a1, a2, 5 * a3, s1.bone, s3 * 0.7 * a4)
end

M.LOOKS.lord_comet = {
	back = function(a1)
		local v1 = a1.T
		local v2 = a1.len(56 * v1)

		if v1 < v2 then
			local v3 = a1.x - a1.dx * v2
			local v4 = a1.y - a1.dy * v2

			fn22(v3, v4, a1.x, a1.y, 16, function(a2)
				return (2 + 8 * a2) * v1
			end, a1.a)
			fn26(v3, v4, a1.x, a1.y, v2, v1, a1.age, {
				s1.green,
				s1.steel,
				s1.gold
			}, 4.2 * v1, a1.a)
			fn27(a1, v2, 8, {
				s1.green,
				s1.bone,
				s1.gold,
				s1.green
			})
		end
	end,
	front = function(a1)
		local v1 = a1.T

		if not a1.hit then
			fn28(a1.x, a1.y, v1, a1.a)

			for i = 0, 1 do
				local v2 = a1.age * 6 + i * pi
				local v3 = a1.x + cos(v2) * 10 * v1
				local v4 = a1.y + sin(v2) * 6 * v1

				fn15(v3, v4, 4 * v1, s1.green, 0.4 * a1.a)
				fn18(v3, v4, v1, s1.bone, s3 * 1.4 * a1.a)
				fn18(v3 - v1, v4, v1, s1.green, a1.a)
			end

			return
		end

		fn25(a1.hx, a1.hy, a1.ha, 16, 26 * v1, v1, {
			s1.bone,
			s1.green,
			s1.gold,
			s1.steel
		}, a1.calm, 5)
		fn24(a1.hx, a1.hy, a1.ha, 7, 16 * v1, v1, {
			s1.green,
			s1.gold,
			s1.green,
			s1.steel
		}, a1.calm, 3)
	end
}

local function fn29(a1)
	local v1 = (a1.frame - 1) * pi / 2
	local cosA = cos(a1.rot)
	local sinA = sin(a1.rot)
	local v2 = {}

	for i = 0, 1 do
		local v3 = (14 + cos(v1 + i * pi) * 3.6 - a1.ox) * a1.sx
		local v4 = (12 + sin(v1 + i * pi) * 3.6 - a1.oy) * a1.sy

		v2[i + 1] = {
			a1.x + v3 * cosA - v4 * sinA,
			a1.y + v3 * sinA + v4 * cosA
		}
	end

	return v2
end

M.LOOKS.lord_twin = {
	back = function(a1)
		local v1 = a1.T
		local v2 = a1.len(48 * v1)

		if v2 <= v1 then
			return
		end

		local v3 = a1.hit and {
			{
				a1.x,
				a1.y
			},
			{
				a1.x,
				a1.y
			}
		} or fn29(a1)

		for i = 1, 2 do
			local v4 = v3[i]
			local v5 = v4[1] - a1.dx * v2
			local v6 = v4[2] - a1.dy * v2

			fn22(v5, v6, v4[1], v4[2], 14, function(a2)
				return (2.5 + 6 * a2) * v1
			end, a1.a, function(a2)
				return sin(2 * pi * v2 / (14 * v1) * a2 - a1.age * 9 + (i - 1) * pi) * 3.5 * v1 * a2
			end, i == 1 and s1.green or s1.steel)
		end

		fn27(a1, v2, 8, {
			s1.green,
			s1.steel,
			s1.bone
		})
	end,
	front = function(a1)
		local v1 = a1.T

		if not a1.hit then
			for i, item in ipairs(fn29(a1)) do
				fn15(item[1], item[2], 7 * v1, i == 1 and s1.green or s1.steel, 0.45 * a1.a)
			end

			return
		end

		for j = 0, 1 do
			local ha = a1.ha - j * 0.05
			local v2 = (j == 0 and -1 or 1) * 4 * v1
			local v3 = a1.hx - a1.dy * v2
			local v4 = a1.hy + a1.dx * v2

			fn25(v3, v4, ha, 10, 20 * v1, v1, j == 0 and {
				s1.green,
				s1.bone,
				s1.deep
			} or {
				s1.steel,
				s1.bone,
				s6.sky
			}, a1.calm, 7 + j)
			fn24(v3, v4, ha, 5, 13 * v1, v1, j == 0 and {
				s1.green,
				s1.deep
			} or {
				s1.steel,
				s6.sky
			}, a1.calm, 11 + j)
		end
	end
}
M.LOOKS.lord_skull = {
	back = function(a1)
		local v1 = a1.T
		local v2 = a1.len(48 * v1)

		if v1 < v2 then
			local v3 = a1.x - a1.dx * v2
			local v4 = a1.y - a1.dy * v2

			fn22(v3, v4, a1.x, a1.y, 14, function(a2)
				return (2 + 9 * a2) * v1
			end, a1.a)

			for i = 0, 2 do
				fn16(fn17(v3 + a1.dx * v2 * 0.35, v4 + a1.dy * v2 * 0.35, a1.x, a1.y, 10, function(a2)
					return (1.2 + 1.8 * a2) * v1, fn4(a2 / 0.3) * (1 - a2 * 0.3), i == 1 and s1.deep or s1.green, sin(a2 * 8 - a1.age * 11 + i * 2.1) * 3.5 * v1 * (1 - a2 * 0.5)
				end), a1.a, "alpha")
			end

			fn27(a1, v2, 7, {
				s1.green,
				s1.gold,
				s1.bone
			})
		end

		if not a1.hit then
			for j = 1, 2 do
				fn20(a1.image, a1.quad, a1.x - a1.dx * 8 * j * v1, a1.y - a1.dy * 8 * j * v1, a1.rot, a1.sx, a1.sy, a1.ox, a1.oy, s1.deep, 0.5 / j * a1.a, "alpha")
			end
		end
	end,
	front = function(a1)
		local v1 = a1.T

		if not a1.hit then
			fn28(a1.x, a1.y, v1, a1.a)

			return
		end

		fn25(a1.hx, a1.hy, a1.ha, 16, 24 * v1, v1, {
			s1.bone,
			s1.steel,
			s1.gold,
			s1.bone
		}, a1.calm, 13)
		fn24(a1.hx, a1.hy, a1.ha, 6, 15 * v1, v1, {
			s1.green,
			s1.green,
			s1.gold
		}, a1.calm, 17)
	end
}

local function fn30(a1, a2)
	local v1 = a1.T
	local v2 = (10 + a2 * 8) * v1
	local v3 = (a2 % 2 == 0 and 1 or -1) * (5 + a2 * 1.5) * v1 + sin(a1.age * 4 + a2 * 1.7) * 1.5 * v1

	return v2, v3
end

M.LOOKS.lord_legion = {
	back = function(a1)
		local v1 = a1.T
		local v2 = a1.len(44 * v1)

		if v2 <= v1 then
			return
		end

		fn22(a1.x - a1.dx * v2, a1.y - a1.dy * v2, a1.x, a1.y, 14, function(a2)
			return (2 + 7 * a2) * v1
		end, a1.a)
		fn26(a1.x - a1.dx * v2, a1.y - a1.dy * v2, a1.x, a1.y, v2, v1, a1.age, {
			s1.green,
			s1.steel
		}, 3.5 * v1, a1.a)

		for i = 1, 3 do
			local v3, v4 = fn30(a1, i)
			local hit = a1.hit and fn4(a1.ha / (0.04 + 0.05 * i)) or 0
			local hx = a1.hit and a1.hx or a1.x
			local hy = a1.hit and a1.hy or a1.y
			local v5 = hx - a1.dx * v3 * (1 - hit) - a1.dy * v4 * (1 - hit)
			local v6 = hy - a1.dy * v3 * (1 - hit) + a1.dx * v4 * (1 - hit)

			if hit < 1 then
				local v7 = min(16 * v1, v2)

				fn22(v5 - a1.dx * v7, v6 - a1.dy * v7, v5, v6, 8, function(a2)
					return (2 + 4 * a2) * v1
				end, 0.95 * a1.a, nil, i == 2 and s1.steel or s1.green)
				fn15(v5, v6, 6 * v1, s1.green, 0.5 * a1.a)
				fn18(v5 - v1, v6 - v1, 2 * v1, s1.deep, a1.a)
				fn18(v5, v6, v1, s1.bone, s3 * 1.4 * a1.a)
			end
		end
	end,
	front = function(a1)
		local v1 = a1.T

		if not a1.hit then
			fn28(a1.x, a1.y, v1, a1.a)

			return
		end

		fn25(a1.hx, a1.hy, a1.ha, 12, 22 * v1, v1, {
			s1.bone,
			s1.green,
			s1.steel
		}, a1.calm, 19)
		fn24(a1.hx, a1.hy, a1.ha, 6, 14 * v1, v1, {
			s1.green,
			s1.steel
		}, a1.calm, 23)

		for i = 1, 3 do
			local v2, v3 = fn30(a1, i)
			local ha = a1.ha - (0.04 + 0.05 * i)
			local v4 = a1.hx - a1.dy * v3 * 0.3
			local v5 = a1.hy + a1.dx * v3 * 0.3

			fn21(v4, v5, ha, 6, 13 * v1, v1, {
				s1.green,
				s1.bone,
				i == 2 and s1.steel or s1.deep
			}, 0.9 * a1.calm, 29 + i)
			fn24(v4, v5, ha, 3, 9 * v1, v1, {
				i == 2 and s1.steel or s1.green
			}, 0.9 * a1.calm, 31 + i)
		end
	end
}

local s12 = {}

s12.SHELL = 5

local function fn31()
	return abyssal_ray
end

local function fn32(a1, a2)
	return floor(fn3(a1) * a2 + 1e-06)
end

local function fn33(a1)
	local v1 = moon_bolt.grid(a1.x, a1.y, a1.T)
	local v2 = (a1.dx or 1) < 0 and -1 or 1
	local v3 = 0
	local v4 = 1

	if abs(a1.dy or 0) > abs(a1.dx or 1) then
		v3, v4 = 1, 0
	end

	return v1, v2, v3, v4
end

local function fn34(a1, a2, a3, a4, fn44, a5, a6)
	local v1 = fn31()

	for i = a4, 2, -1 do
		local v2 = floor(-a2.dx * i + 0.5)
		local v3 = floor(-a2.dy * i + 0.5)
		local v4 = {
			fn44(i)
		}

		for j = #v4, 1, -1 do
			v1.color(v4[j])
			v1.cell(a1, a3, v2 + a5 * (j - 1), v3 + a6 * (j - 1))
			v1.cell(a1, a3, v2 - a5 * (j - 1), v3 - a6 * (j - 1))
		end
	end
end

local function fn35(a1, a2)
	return (floor(min(a2, a1.len(a2 * a1.T) / a1.T) + 0.5))
end

local function fn36(a1, a2, ha, a3)
	local v1 = fn31()

	if ha < 0.06 then
		v1.disc(a1, a2, 0, 0, 3, a3[1])
	elseif ha < 0.14 then
		v1.disc(a1, a2, 0, 0, 3, a3[2])
		v1.disc(a1, a2, 0, 0, 1, a3[1])
	elseif ha < 0.22 then
		v1.disc(a1, a2, 0, 0, 2, a3[3])
		v1.color(a3[2])
		v1.cell(a1, a2, 0, 0)
	elseif ha < 0.3 then
		v1.disc(a1, a2, 0, 0, 1, a3[4])
		v1.color(a3[3])
		v1.cell(a1, a2, 0, 0)
	elseif ha < 0.38 then
		v1.color(a3[4])
		v1.cell(a1, a2, 0, 0)
	end
end

local function fn37(a1, a2, ha, a3, a4, a5, a6)
	local v1 = fn31()

	if ha < 0.05 or ha > 0.42 then
		return
	end

	local v2 = (ha - 0.05) / 0.37

	for i = 1, a4 do
		local v3 = -math.pi / 2 - a3 * (fn7(i * 3.1 + a5) * 1.3 - 0.25)
		local v4 = 2 + (1 - (1 - v2)^3) * (5 + fn7(i * 7.7 + a5) * 4)

		v1.color(a6[min(#a6, 1 + fn32(v2, #a6))])
		v1.cell(a1, a2, floor(cos(v3) * v4 + 0.5), floor(sin(v3) * v4 - v2 * 3 + 0.5))
	end
end

local function fn38(a1, a2, a3, a4, a5, a6, a7)
	local v1 = fn31()

	a7 = a7 or 0

	for i = 100, 260, 8 do
		local v2 = math.rad(i)

		if not (i >= 172 and i <= 188) or not a4 then
			local v3 = floor(cos(v2) * s12.SHELL * a3 + 0.5)
			local v4 = floor(sin(v2) * s12.SHELL + 0.5)
			local v5 = (v4 < 0 and -1 or 1) * a7

			v1.color(a6)
			v1.cell(a1, a2, v3, v4 + v5)
			v1.color(a5)
			v1.cell(a1, a2, v3 + a3, v4 + v5)
		end
	end
end

local function fn(a1)
	if a1 <= 4 then
		return s1.bone, s1.green
	end

	if a1 <= 9 then
		return s1.green, s1.deep
	end

	if a1 <= 15 then
		return s1.deep, s6.shade
	end

	return s6.shade
end

M.LOOKS.lord_soul = {
	palette = false,
	grid = true,
	back = function()
		return
	end,
	front = function(a1)
		local v1 = fn1()

		v1.push("all")
		v1.setShader()
		v1.setBlendMode("alpha")

		local v2 = fn31()
		local v3, v4, v5, v6 = fn33(a1)
		local v7 = fn35(a1, 22)

		fn34(v1, a1, v3, v7, fn, v5, v6)

		for i = 0, 1 do
			v2.color(i == 0 and s1.green or s6.sky)

			for j = 4, v7 do
				local v8 = floor(sin(j * 0.55 - a1.age * 9 + i * math.pi) * 2.6 + 0.5)

				if abs(v8) >= 2 then
					v2.cell(v1, v3, floor(-a1.dx * j + 0.5) + v5 * v8, floor(-a1.dy * j + 0.5) + v6 * v8)
				end
			end
		end

		if not a1.hit then
			for k = 0, 3 do
				local v9 = floor(a1.age / 0.06) - k
				local v10 = a1.age - v9 * 0.06

				if v9 >= 2 and v10 < 0.2 then
					local v11 = 6 + floor(v10 * 40)
					local v12 = (fn7(v9 * 1.3) < 0.5 and -1 or 1) * (3 + floor(fn7(v9 * 2.1) * 2))

					v2.color(v10 < 0.08 and s1.bone or v10 < 0.14 and s1.green or s1.deep)
					v2.cell(v1, v3, floor(-a1.dx * v11 + 0.5) + v5 * v12, floor(-a1.dy * v11 + 0.5) + v6 * v12)
				end
			end

			fn38(v1, v3, v4, floor(a1.age / 0.1) % 2 == 0, s1.green, s1.bone)
			v2.disc(v1, v3, 0, 0, 3, s1.deep)
			v2.disc(v1, v3, 0, 0, 2, s1.green)
			v2.disc(v1, v3, 0, 0, 1, s1.bone)
			v2.color(s6.white)
			v2.cell(v1, v3, v4, -1)
		else
			local ha = a1.ha

			if ha < 0.3 then
				local v13 = ha / 0.3

				fn38(v1, v3, v4, true, ha < 0.05 and s6.white or v13 < 0.5 and s1.green or s1.deep, ha < 0.05 and s6.white or v13 < 0.5 and s1.bone or s1.green, 1 + fn32(v13, 5))
			end

			fn36(v1, v3, ha, {
				s6.white,
				s1.bone,
				s1.green,
				s1.deep
			})
			fn37(v1, v3, ha, v4, 8, 3, {
				s1.bone,
				s1.green,
				s1.green,
				s1.deep
			})
		end

		v1.pop()
	end
}

local s13 = {
	".tt.....",
	"...ti...",
	"....ibo.",
	".....ibo",
	".....ibo",
	".....ibo",
	".....ibo",
	".....ibo",
	"....ibo.",
	"...ibo..",
	"..io....",
	".t......"
}

local function fn39(a1, a2, a3, a4)
	local v1 = fn31()
	local v2 = {
		o = s1.bone,
		b = s1.green,
		i = s1.deep,
		t = s6.shade
	}
	local count = #s13
	local v3 = #s13[1]

	for i = 1, count do
		for j = 1, v3 do
			local v4 = s13[i]:sub(j, j)

			if v4 ~= "." then
				v1.color(a4 or v2[v4])
				v1.cell(a1, a2, (j - 1 - floor(v3 / 2) + 1) * a3, i - 1 - floor(count / 2))
			end
		end
	end
end

local function fn40(a1, a2, a3, a4, a5, a6)
	local v1 = fn31()

	v1.color(a6)

	local v2 = a3 * a3 + a3

	for i = -a3, a3 do
		for j = -a3, a3 do
			local v3 = j * a5

			if v2 >= j * j + i * i and v2 < (v3 + a4) * (v3 + a4) + i * i and (not (i > a3 * 0.55) or not (v3 < 0)) then
				v1.cell(a1, a2, j + a5, i)
			end
		end
	end
end

local function fn41(a1)
	if a1 <= 4 then
		return s1.bone, s1.green
	end

	if a1 <= 9 then
		return s1.green, s1.deep
	end

	if a1 <= 14 then
		return s1.deep
	end

	return s6.shade
end

local s14 = {
	{
		1,
		-1
	},
	{
		1,
		1
	},
	{
		0,
		1
	},
	{
		-1,
		1
	}
}

M.LOOKS.lord_scythe = {
	palette = false,
	grid = true,
	back = function()
		return
	end,
	front = function(a1)
		local v1 = fn1()

		v1.push("all")
		v1.setShader()
		v1.setBlendMode("alpha")

		local v2 = fn31()
		local v3, v4, v5, v6 = fn33(a1)
		local v7 = fn35(a1, 18)

		for i = min(v7, 12), 2, -1 do
			v2.color(i <= 4 and s1.green or i <= 8 and s1.deep or s6.shade)

			for j, item in ipairs({
				-1,
				1
			}) do
				local v8 = item * (i <= 5 and 5 or 4)

				v2.cell(v1, v3, floor(-a1.dx * i + 0.5) - v4 + v5 * v8, floor(-a1.dy * i + 0.5) + v6 * v8)
			end
		end

		fn34(v1, a1, v3, v7, fn41, v5, v6)

		if not not a1.hit then
			local ha = a1.ha

			if ha < 0.05 then
				fn39(v1, v3, v4, s6.white)
			elseif ha < 0.42 then
				local v9 = (ha - 0.05) / 0.37

				fn40(v1, v3, 7 + floor((1 - (1 - v9)^3) * 6), v9 < 0.3 and 3 or v9 < 0.6 and 2 or 1, v4, v9 < 0.15 and s6.white or v9 < 0.55 and s1.bone or v9 < 0.8 and s1.green or s1.deep)
			end

			fn36(v1, v3, ha, {
				s6.white,
				s1.bone,
				s1.green,
				s1.deep
			})

			if ha > 0.04 and ha < 0.4 then
				local v10 = (ha - 0.04) / 0.36
				local v11 = 3 + floor((1 - (1 - v10)^3) * 6)

				for k, item2 in ipairs(s14) do
					v2.color(v10 < 0.5 and s1.green or s1.deep)
					v2.cell(v1, v3, item2[1] * v4 * v11, item2[2] * floor(v11 * 0.7 + 0.5) + floor(v10 * v10 * 6))
				end
			end
		else
			fn39(v1, v3, v4)
			v2.disc(v1, v3, 0, 0, 2, s1.green)
			v2.disc(v1, v3, 0, 0, 1, s1.bone)
			v2.color(s6.white)
			v2.cell(v1, v3, 0, 0)
		end

		v1.pop()
	end
}

local function fn42(a1, a2, a3, a4, a5, a6, a7, a8)
	local v1 = fn31()
	local v2 = -a4
	local v3 = a3

	for i = -a6, a5 do
		local v4

		if not (i <= 0) then
			v4 = a6 * (1 - i / (a5 + 1)) + sin(i * 1.3 + a7 * 2.1) * 0.7
		else
			v4 = math.sqrt(math.max(0, a6 * a6 - i * i))
		end

		local v5 = i > 0 and sin(i * 0.9 - a7 * 1.7) * min(1.5, i * 0.25) or 0

		for j = -floor(v4 + 0.5), floor(v4 + 0.5) do
			local v6 = abs(j - v5)

			if v6 <= v4 then
				local v7 = v6 <= v4 - 2.2 and a8[1] or v6 <= v4 - 1 and a8[2] or a8[3]

				v1.color(v7)
				v1.cell(a1, a2, floor(a3 * i + v2 * j + 0.5), floor(a4 * i + v3 * j + 0.5))
			end
		end
	end
end

M.LOOKS.lord_flame = {
	palette = false,
	grid = true,
	back = function()
		return
	end,
	front = function(a1)
		local v1 = fn1()

		v1.push("all")
		v1.setShader()
		v1.setBlendMode("alpha")

		local v2 = fn31()
		local v3, v4 = fn33(a1)
		local v5 = -(a1.dx or 1)
		local v6 = -(a1.dy or 0)
		local v7 = floor(a1.age / 0.1)
		local v8 = fn35(a1, 16)

		for i = 0, 5 do
			local v9 = floor(a1.age / 0.05) - i
			local v10 = a1.age - v9 * 0.05

			if v9 >= 1 and v10 < 0.3 and (not a1.hit or v10 < 0.2) then
				local v11 = 5 + floor(fn7(v9 * 1.7) * 4) + floor(v10 * 20)

				if v11 <= v8 + 4 then
					v2.color(v10 < 0.1 and s1.green or v10 < 0.2 and s1.deep or s6.shade)
					v2.cell(v1, v3, floor(v5 * v11 + 0.5) + (fn7(v9) < 0.5 and 0 or v4), floor(v6 * v11 + 0.5) - 2 - floor(v10 * 18) + floor(fn7(v9 * 3.3) * 3))
				end
			end
		end

		if not a1.hit then
			fn42(v1, v3, v5, v6, 9, 3, v7, {
				s1.bone,
				s1.green,
				s1.deep
			})
			v2.color(s6.white)
			v2.cell(v1, v3, 0, 0)
		else
			local ha = a1.ha

			if ha < 0.32 then
				local v12 = ha < 0.12 and ha / 0.12 or 1 - (ha - 0.12) / 0.2
				local v13 = floor(4 + v12 * 12 + 0.5)

				fn42(v1, v3, 0, -1, v13, 2 + floor(v12 * 2 + 0.5), floor(ha / 0.08), ha < 0.05 and {
					s6.white,
					s1.bone,
					s1.green
				} or {
					s1.bone,
					s1.green,
					s1.deep
				})
			end

			if ha > 0.2 and ha < 0.45 then
				local v14 = (ha - 0.2) / 0.25

				for j = 1, 6 do
					v2.color(v14 < 0.4 and s1.bone or v14 < 0.7 and s1.green or s1.deep)
					v2.cell(v1, v3, (j % 2 == 0 and 1 or -1) * floor(1 + fn7(j * 5.5) * 3), -12 - floor(v14 * 7) - floor(fn7(j * 2.3) * 4))
				end
			end

			fn36(v1, v3, ha, {
				s6.white,
				s1.bone,
				s1.green,
				s1.deep
			})
		end

		v1.pop()
	end
}

local function fn43(a1)
	if a1 <= 5 then
		return s1.deep, s6.shade
	end

	if a1 <= 11 then
		return s6.shade, s1.navy
	end

	return s1.navy
end

M.LOOKS.lord_rift = {
	palette = false,
	grid = true,
	back = function()
		return
	end,
	front = function(a1)
		local v1 = fn1()

		v1.push("all")
		v1.setShader()
		v1.setBlendMode("alpha")

		local v2 = fn31()
		local v3, v4, v5, v6 = fn33(a1)
		local v7 = fn35(a1, 18)

		fn34(v1, a1, v3, v7, fn43, v5, v6)

		for i = 0, 4 do
			local v8 = (a1.age * 1.6 + i / 5) % 1
			local v9 = floor((1 - v8) * max(4, v7) + 2)

			if v9 <= v7 then
				local v10 = (i % 2 == 0 and -1 or 1) * floor(1 + (1 - v8) * 3 + 0.5)

				v2.color(v8 > 0.7 and s1.bone or s1.green)
				v2.cell(v1, v3, floor(-a1.dx * v9 + 0.5) + v5 * v10, floor(-a1.dy * v9 + 0.5) + v6 * v10)
			end
		end

		if not a1.hit then
			v2.disc(v1, v3, 0, 0, 3, s1.green)
			v2.disc(v1, v3, 0, 0, 2, s1.deep)
			v2.disc(v1, v3, 0, 0, 1, s1.ink)
			v2.color(s1.bone)
			v2.cell(v1, v3, v4 * 2, -2)
		else
			local ha = a1.ha
			local v11 = ha < 0.08 and ha / 0.08 or ha < 0.25 and 1 or max(0, 1 - (ha - 0.25) / 0.15)
			local v12 = floor(5 + v11 * 8 + 0.5)
			local v13 = v11 * 3.4

			for j = -v12, v12 do
				local v14 = v13 * (1 - (j / (v12 + 1))^2)
				local v15 = floor(v14 + 0.5)

				if v15 >= 1 then
					for k = -v15, v15 do
						local v16 = abs(k) == v15

						v2.color(v16 and (k * v4 > 0 and s1.bone or s1.green) or s1.ink)
						v2.cell(v1, v3, k, j)
					end
				elseif v11 > 0 then
					v2.color(s1.green)
					v2.cell(v1, v3, 0, j)
				end
			end

			if ha < 0.12 then
				local v17 = 2 - floor(ha / 0.06)

				if v17 >= 1 then
					v2.disc(v1, v3, 0, 0, v17, s1.green)
				end

				v2.color(s1.ink)
				v2.cell(v1, v3, 0, 0)
			end

			if ha < 0.3 then
				local v18 = ha / 0.3

				for i2 = 1, 5 do
					local v19 = i2 / 5 * 2 * math.pi + 0.4
					local v20 = (1 - v18) * (6 + fn7(i2 * 4.1) * 3)

					v2.color(v18 < 0.5 and s1.bone or s1.green)
					v2.cell(v1, v3, floor(cos(v19) * v20 + 0.5), floor(sin(v19) * v20 * 0.8 + 0.5))
				end
			end
		end

		v1.pop()
	end
}
M.LORD_STYLES = {
	"lord_soul",
	"lord_scythe",
	"lord_flame",
	"lord_rift",
	"lord_comet",
	"lord_twin",
	"lord_skull",
	"lord_legion"
}
M.LORD_STYLE = "lord_soul"
s4.SIZE.lord_soul, s4.SIZE.lord_scythe, s4.SIZE.lord_flame, s4.SIZE.lord_rift = 24, 24, 24, 24

function s4.lord_soul(a1, a2)
	local v1 = {}

	s4.lordOrb(v1, a2, 12, 12, 4, nil)

	if a1 then
		return s4.lordScatter(v1, a2)
	end

	return v1
end

s4.lord_scythe, s4.lord_flame, s4.lord_rift = s4.lord_soul, s4.lord_soul, s4.lord_soul

local s15 = {
	INK = {
		G = s1.green,
		d = s1.deep,
		B = s1.bone,
		s = s1.steel,
		n = s1.navy
	},
	HOT = {
		s1.bone,
		s1.green,
		s1.deep,
		s1.navy
	}
}

function s15.pattern(a1, a2, a3, a4, a5, a6, a7)
	local v1 = fn31()
	local count = #a3
	local v2 = #a3[1]

	for i = 1, count do
		for j = 1, v2 do
			local INK = s15.INK[a3[i]:sub(j, j)]

			if INK then
				v1.color(a7 or INK)
				v1.cell(a1, a2, ((a5 or 0) + j - 1 - floor(v2 / 2)) * a4, (a6 or 0) + i - 1 - floor(count / 2))
			end
		end
	end
end

function s15.burn(a1, a2, ha, a3, a4, a5)
	local v1 = fn31()
	local v2 = (a5 or 1) < 0.7 and a4[2] or a4[1]

	if ha < 0.06 then
		v1.disc(a1, a2, 0, 0, a3, v2)

		return
	end

	local v3 = 1 + floor((ha - 0.06) / 0.08)
	local v4 = a3 - v3 + 1

	if v4 >= 1 then
		v1.disc(a1, a2, 0, 0, v4, a4[min(4, v3 + 1)])
	end

	if v4 >= 0 then
		v1.color(a4[min(4, v3)])
		v1.cell(a1, a2, 0, 0)
	end
end

function s15.cut(a1, a2, a3, a4, a5, a6)
	local v1 = fn31()

	v1.color(a6)

	local v2 = a3 * a3 + a3

	for i = -a3, a3 do
		for j = -a3, a3 do
			local v3 = j * a5

			if v2 >= j * j + i * i and v2 < (v3 + a4) * (v3 + a4) + i * i then
				v1.cell(a1, a2, j + a5, i)
			end
		end
	end
end

s15.HEAD = {
	".dGG.",
	"dGGBG",
	"dGBGG",
	"dGGGG",
	".dGG."
}

function s15.cometTail(a1)
	if a1 <= 3 then
		return s1.bone, s1.green
	end

	if a1 <= 7 then
		return s1.green, s1.deep
	end

	if a1 <= 11 then
		return s1.deep
	end

	return s1.navy
end

M.LOOKS.lich_comet = {
	palette = false,
	grid = true,
	back = function()
		return
	end,
	front = function(a1)
		local v1 = fn1()

		v1.push("all")
		v1.setShader()
		v1.setBlendMode("alpha")

		local v2 = fn31()
		local v3, v4, v5, v6 = fn33(a1)
		local v7 = fn35(a1, 14)

		fn34(v1, a1, v3, v7, s15.cometTail, v5, v6)

		for i = 0, 1 do
			v2.color(i == 0 and s1.green or s1.steel)

			for j = 3, v7 do
				local v8 = floor(sin(j * 0.6 - a1.age * 8 + i * pi) * 2.4 + 0.5)

				if abs(v8) >= 2 then
					v2.cell(v1, v3, floor(-a1.dx * j + 0.5) + v5 * v8, floor(-a1.dy * j + 0.5) + v6 * v8)
				end
			end
		end

		if not a1.hit then
			s15.pattern(v1, v3, s15.HEAD, v4)
		else
			s15.burn(v1, v3, a1.ha, 2, s15.HOT, a1.calm)
			fn37(v1, v3, a1.ha, v4, 4, 5, {
				s1.bone,
				s1.green,
				s1.deep
			})
		end

		v1.pop()
	end
}
s15.CRESCENT = {
	"d.....",
	".dG...",
	"..dGG.",
	"...dGB",
	"...dGB",
	"...dGB",
	"..dGG.",
	".dG...",
	"d....."
}

function s15.crescentTail(a1)
	if a1 <= 2 then
		return s1.bone, s1.green
	end

	if a1 <= 5 then
		return s1.green, s1.deep
	end

	if a1 <= 8 then
		return s1.deep
	end

	return s1.navy
end

M.LOOKS.lich_crescent = {
	palette = false,
	grid = true,
	back = function()
		return
	end,
	front = function(a1)
		local v1 = fn1()

		v1.push("all")
		v1.setShader()
		v1.setBlendMode("alpha")

		local v2 = fn31()
		local v3, v4, v5, v6 = fn33(a1)
		local v7 = fn35(a1, 10)

		for i = min(v7, 8), 2, -1 do
			v2.color(i <= 3 and s1.green or s1.deep)

			for j, item in ipairs({
				-1,
				1
			}) do
				local v8 = item * (i <= 4 and 4 or 3)

				v2.cell(v1, v3, floor(-a1.dx * i + 0.5) - v4 + v5 * v8, floor(-a1.dy * i + 0.5) + v6 * v8)
			end
		end

		fn34(v1, a1, v3, v7, s15.crescentTail, v5, v6)

		local v9 = a1.calm < 0.7 and s1.green or s1.bone

		if not a1.hit then
			s15.pattern(v1, v3, s15.CRESCENT, v4, 2, 0)
			v2.disc(v1, v3, 0, 0, 1, s1.green)
			v2.color(s1.bone)
			v2.cell(v1, v3, 0, 0)
		else
			local ha = a1.ha

			if ha < 0.05 then
				s15.pattern(v1, v3, s15.CRESCENT, v4, 2, 0, v9)
			elseif ha < 0.38 then
				local v10 = (ha - 0.05) / 0.33

				s15.cut(v1, v3, 5 + floor((1 - (1 - v10)^3) * 4), v10 < 0.35 and 2 or 1, v4, v10 < 0.15 and v9 or v10 < 0.6 and s1.green or s1.deep)
			end

			s15.burn(v1, v3, ha, 1, s15.HOT, a1.calm)
		end

		v1.pop()
	end
}
s15.FIRE = {
	{
		".G.......",
		".GG.G....",
		"..GGGGGG.",
		"..dGGGGGG",
		"...dGGBGG",
		"...ddGGGG",
		".....dGG."
	},
	{
		"..G......",
		"G.GG.....",
		".GGGGGGG.",
		".ddGGGGGG",
		"...dGGBGG",
		"...ddGGGG",
		".....dGG."
	},
	{
		"....G....",
		".G.GG....",
		".GGGGGGG.",
		"..dGGGGGG",
		"..ddGGBGG",
		"...ddGGGG",
		".....dGG."
	}
}
s15.FLARE = {
	{
		".G..",
		".GG.",
		"GGGG",
		"GGBd",
		"dGdd",
		".dd."
	},
	{
		"...G..",
		"..GG..",
		".GGG.G",
		".GGGGG",
		"GGGBGG",
		"GGBBGd",
		"dGGGdd",
		".dGdd.",
		"..dd.."
	}
}
M.LOOKS.lich_flame = {
	palette = false,
	grid = true,
	back = function()
		return
	end,
	front = function(a1)
		local v1 = fn1()

		v1.push("all")
		v1.setShader()
		v1.setBlendMode("alpha")

		local v2 = fn31()
		local v3, v4 = fn33(a1)
		local v5 = -(a1.dx or 1)
		local v6 = -(a1.dy or 0)
		local v7 = fn35(a1, 10)

		for i = 0, 2 do
			local v8 = floor(a1.age / 0.08) - i
			local v9 = a1.age - v8 * 0.08

			if v8 >= 1 and v9 < 0.24 and (not a1.hit or v9 < 0.16) then
				local v10 = 4 + floor(fn7(v8 * 1.9) * 3) + floor(v9 * 16)

				if v10 <= v7 + 3 then
					v2.color(v9 < 0.1 and s1.green or s1.deep)

					local v11 = floor(v5 * v10 + 0.5)
					local v12 = floor(v6 * v10 + 0.5) - 3 - floor(v9 * 14)

					v2.cell(v1, v3, v11, v12)

					if fn7(v8 * 4.3) < 0.5 then
						v2.cell(v1, v3, v11 - v4, v12 + 1)
					end
				end
			end
		end

		if not a1.hit then
			s15.pattern(v1, v3, s15.FIRE[floor(a1.age / 0.12) % 3 + 1], v4, -2, -1)
		else
			local ha = a1.ha

			if ha < 0.05 then
				s15.pattern(v1, v3, s15.FLARE[1], v4, 0, 0, a1.calm >= 0.7 and s1.bone or nil)
			elseif ha < 0.2 then
				s15.pattern(v1, v3, s15.FLARE[2], v4, 0, -2)
			elseif ha < 0.28 then
				s15.pattern(v1, v3, s15.FLARE[1], v4, 0, 0)
			elseif ha < 0.34 then
				s15.pattern(v1, v3, s15.FLARE[1], v4, 0, 0, s1.deep)
			end

			if ha > 0.2 and ha < 0.42 then
				local v13 = (ha - 0.2) / 0.22

				for j = 1, 3 do
					v2.color(v13 < 0.5 and s1.green or s1.deep)
					v2.cell(v1, v3, (j - 2) * 2 + (j == 2 and v4 or 0), -7 - floor(v13 * 5) - floor(fn7(j * 2.7) * 3))
				end
			end
		end

		v1.pop()
	end
}
s15.GEM = {
	"..d..",
	".dGB.",
	"dGBGd",
	".dGd.",
	"..d.."
}
s15.GEM_EDGE = {
	".d.",
	"dGB",
	"dBd",
	"dGd",
	".d."
}
s15.GEM_TOP = {
	"..d..",
	".dGB."
}
s15.GEM_LOW = {
	".dGd.",
	"..d.."
}
M.LOOKS.lich_gem = {
	palette = false,
	grid = true,
	back = function()
		return
	end,
	front = function(a1)
		local v1 = fn1()

		v1.push("all")
		v1.setShader()
		v1.setBlendMode("alpha")

		local v2 = fn31()
		local v3, v4, v5, v6 = fn33(a1)

		if not not a1.hit then
			local ha = a1.ha
			local v7 = a1.calm < 0.7 and s1.green or s1.bone

			if ha < 0.05 then
				s15.pattern(v1, v3, s15.GEM, v4, 0, 0, v7)
			elseif ha < 0.4 then
				local v8 = (ha - 0.05) / 0.35
				local v9 = 1 + floor(v8 * 3)
				local v10 = floor(v8 * v8 * 3)
				local v11 = v8 >= 0.6 and s1.deep or nil

				s15.pattern(v1, v3, s15.GEM_TOP, v4, -floor(v8 * 2), -1 - v9 + v10, v11)
				s15.pattern(v1, v3, s15.GEM_LOW, v4, -floor(v8 * 2), 2 + v9 + v10, v11)

				if ha < 0.12 then
					v2.color(v7)

					for i = -2, 2 do
						v2.cell(v1, v3, i, 0)
					end
				end
			end

			s15.burn(v1, v3, ha, 1, s15.HOT, a1.calm)
		else
			local v12 = a1.len(1000000000) / a1.T

			for j = 0, 3 do
				local v13 = floor(a1.age / 0.05) - j
				local v14 = a1.age - v13 * 0.05

				if v13 >= 2 and v14 < 0.2 then
					local v15 = floor(v14 * a1.speed / a1.T + 0.5) + 2

					if v15 <= v12 then
						local v16 = (fn7(v13 * 1.7) < 0.5 and -1 or 1) * (1 + floor(fn7(v13 * 3.1) * 2))

						v2.color(v14 < 0.1 and s1.green or s1.deep)
						v2.cell(v1, v3, floor(-a1.dx * v15 + 0.5) + v5 * v16, floor(-a1.dy * v15 + 0.5) + v6 * v16)
					end
				end
			end

			s15.pattern(v1, v3, floor(a1.age / 0.2) % 2 == 0 and s15.GEM or s15.GEM_EDGE, v4)
		end

		v1.pop()
	end
}

function s4.lich_core(a1, a2)
	if a1 then
		return s4.wraith_comet(true, a2)
	end

	local v1 = {}

	for i = 0, 15 do
		for j = 0, 15 do
			local v2 = sqrt((j + 0.5 - 8)^2 + (i + 0.5 - 8)^2)

			if v2 <= 1.2 then
				fn9(v1, j, i, s1.bone)
			elseif v2 <= 2.3 then
				fn9(v1, j, i, s1.green)
			elseif v2 <= 3.3 then
				fn9(v1, j, i, s1.deep)
			end
		end
	end

	return v1
end

s4.lich_comet, s4.lich_crescent, s4.lich_flame, s4.lich_gem = s4.lich_core, s4.lich_core, s4.lich_core, s4.lich_core
M.STYLES = {
	"lich_comet",
	"lich_crescent",
	"lich_flame",
	"lich_gem",
	"soul_skull",
	"wraith_comet",
	"death_crescent",
	"cursed_sigil",
	"wraith_comet_nova"
}

function M.draw(unit, a1, a2, a3, a4, fn44, a5)
	if not unit or not a1 or not a1.quads or unit.alive == false then
		return
	end

	local v1 = max(1, min(unit.frame or 1, a1.frames or #a1.quads))
	local quads = a1.quads[v1]

	if not quads then
		return
	end

	local bounds = a1.bounds and a1.bounds[v1]
	local v2 = bounds and bounds.x + bounds.w / 2 or 8
	local v3 = bounds and bounds.y + bounds.h / 2 or 8

	a3 = a3 or (unit.scale or 1) * (unit.flipX and -1 or 1)
	a4 = a4 or (unit.scale or 1) * (unit.flipY and -1 or 1)

	local now = unit.lichNow or love.timer.getTime()

	unit._lichBorn = unit._lichBorn or now

	local v4 = unit.state == "post_hit_travel" or unit.state == "dying"

	if v4 and not unit._lichHitAt then
		unit._lichHitAt, unit._lichHX, unit._lichHY = now, unit.x, unit.y

		local owner = unit.owner or unit

		unit._lichCalm = M.calm(owner._lichFlashAt and now - owner._lichFlashAt or 9)
		owner._lichFlashAt = now
	end

	local dirX = unit.dirX or 1
	local dirY = unit.dirY or 0
	local v5 = sqrt(((unit.x or 0) - (unit.startX or unit.x or 0))^2 + ((unit.y or 0) - (unit.startY or unit.y or 0))^2)
	local v6 = max(1, tonumber(unit.speedFinal) or a1.travelSpeed ~= 0 and a1.travelSpeed or 180)
	local v7 = v5 / v6
	local v8 = 0

	if unit.lichNow then
		v7 = unit.lichNow - unit._lichBorn
		v8 = v4 and unit.lichNow - unit._lichHitAt or 0
	elseif unit.state == "post_hit_travel" then
		v8 = max(0, (8 * abs(unit.scale or 1) - (unit._cannoneerRemaining or 0)) / v6)
	elseif unit.state == "dying" then
		v8 = 8 * abs(unit.scale or 1) / v6 + (unit.animT or 0)
	end

	if v4 then
		v7 = v7 + v8
	end

	local v9 = {
		p = unit,
		asset = a1,
		image = a2 or a1.image,
		quad = quads,
		frame = v1,
		x = unit.x,
		y = unit.y,
		dx = dirX,
		dy = dirY,
		rot = unit.rot or 0,
		sx = a3,
		sy = a4,
		ox = v2,
		oy = v3,
		T = abs(unit.scale or 1),
		age = v7,
		hit = v4,
		ha = v8,
		hx = unit._lichHX,
		hy = unit._lichHY,
		calm = unit._lichCalm or 1,
		a = unit.alpha or 1,
		speed = v6,
		len = function(a6)
			return min(a6, v5) * (v4 and 1 - fn4(v8 / 0.2) or 1)
		end
	}
	local STYLE = M.LOOKS[unit.lichStyle or a1.lichStyle or M.STYLE] or M.LOOKS[M.STYLE]
	local prevR, prevG, prevB, prevA = fn1().getColor()

	if STYLE.grid then
		STYLE.front(v9)
		fn1().setBlendMode("alpha")
		fn1().setColor(prevR, prevG, prevB, prevA)

		return
	end

	if not v4 then
		local v10 = fn12()

		if v10 then
			fn1().setBlendMode("alpha")
			fn1().setColor(s1.navy[1], s1.navy[2], s1.navy[3], 0.5 * v9.a)
			fn1().draw(v10, unit.x, unit.y, 0, 9 * v9.T / 32, 9 * v9.T / 32, 32, 32)
		end
	end

	STYLE.back(v9)
	fn1().setBlendMode("alpha")
	fn1().setColor(prevR, prevG, prevB, prevA)

	if fn44 then
		fn44(v9.image, quads, unit.x, unit.y, a3, a4, unit.rot or 0, nil, a5, v2, v3)
	else
		fn1().setColor(1, 1, 1, unit.alpha or 1)
		fn1().draw(v9.image, quads, unit.x, unit.y, unit.rot or 0, a3, a4, v2, v3)
	end

	STYLE.front(v9)
	fn1().setBlendMode("alpha")
	fn1().setColor(prevR, prevG, prevB, prevA)
end

M.P = s4
M.LICH = s15

return M
