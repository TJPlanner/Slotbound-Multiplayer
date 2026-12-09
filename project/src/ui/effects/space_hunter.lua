-- Submodule: src.ui.effects.space_hunter

local arch_shaman = require("src.ui.effects.arch_shaman")

local M = {
	STEP = 0.06
}
local floor = math.floor
local max = math.max
local min = math.min
local sin = math.sin
local cos = math.cos
local pi = math.pi
local abs = math.abs
local kit = arch_shaman.kit
local grid = kit.grid
local cell = kit.cell
local stepOf = kit.stepOf
local hash = kit.hash

local function fn1(a1)
	return {
		(tonumber(a1:sub(1, 2), 16) + 0.25) / 255,
		(tonumber(a1:sub(3, 4), 16) + 0.25) / 255,
		(tonumber(a1:sub(5, 6), 16) + 0.25) / 255
	}
end

local s1 = {
	yellow = fn1("F7F757"),
	gold = fn1("DFC76F"),
	white = fn1("FFFFFF"),
	purple = fn1("AE62F0"),
	deep = fn1("7310AD"),
	navy = fn1("2E5285"),
	ink = fn1("2B2928")
}

M.P = s1
M.STYLES = {
	"gravity_well",
	"stuck_arrow",
	"gravity_pull",
	"reach_mark",
	"gravity_vortex",
	"pressure_beam",
	"gravity_orbit",
	"gravity_aura",
	"reach_ring",
	"reach_veil",
	"reach_lens",
	"reach_line",
	"reach_echo",
	"gravity_rim",
	"short_sight",
	"gravity_orb",
	"plain"
}
M.STYLE = "gravity_rim"

local STEP = M.STEP

local function fn2(a1)
	love.graphics.setColor(a1[1], a1[2], a1[3], 1)
end

local function fn3(spaceHunterGravityRange)
	return spaceHunterGravityRange and spaceHunterGravityRange.owner and spaceHunterGravityRange.owner._hunterLook or M.STYLE
end

function M.hides(a1)
	return (a1 or M.STYLE) ~= "plain"
end

function M.replaces(spaceHunterGravityRange)
	return spaceHunterGravityRange ~= nil and M.hides(fn3(spaceHunterGravityRange))
end

M.SKILL_KEYS = {
	"_suppressiveRound",
	"_shatterCannon"
}
M.SKILL_STYLE = "gravity_rim"

local function fn4(fx)
	return fx and fx.source and fx.source._reachCutLook or M.SKILL_STYLE
end

function M.replacesSkill(fx)
	return fx ~= nil and M.hides(fn4(fx))
end

local function fn5(fx)
	local v1 = max(0, tonumber(fx.t) or 0)
	local v2 = max(0.01, tonumber(fx.dur) or v1)

	return max(0, v2 - v1) + max(0, tonumber(fx.lookAge) or 0), v1
end

local s2 = {}

function M.statusOf(unit)
	if not unit or unit.alive == false or unit.dying then
		return nil
	end

	local spaceHunterGravityRange = unit._spaceHunterGravityRange

	if spaceHunterGravityRange and (tonumber(spaceHunterGravityRange.t) or 0) > 0 and fn3(spaceHunterGravityRange) ~= "gravity_rim" then
		return spaceHunterGravityRange, fn3(spaceHunterGravityRange)
	end

	local v1 = 0
	local v2 = 0
	local v3 = 0
	local v4 = 0
	local v5

	for k = 0, #M.SKILL_KEYS do
		local fx = k == 0 and spaceHunterGravityRange or unit[M.SKILL_KEYS[k]]

		if fx and (tonumber(fx.t) or 0) > 0 and (k == 0 or fn4(fx) == "gravity_rim") then
			local v6, v7 = fn5(fx)

			v1, v5 = v1 + 1, fx
			v2, v3, v4 = max(v2, v6), max(v3, v7), max(v4, tonumber(fx.hitT) or 0)
		end
	end

	if v1 == 0 then
		return nil
	end

	if v1 == 1 then
		return v5, "gravity_rim"
	end

	s2.t, s2.dur, s2.hitT, s2.lookAge = v3, v2 + v3, v4

	return s2, "gravity_rim"
end

local s3 = {
	{
		-3,
		-3
	},
	{
		-11,
		-2
	},
	{
		-10,
		-2
	},
	{
		-2,
		-2
	},
	{
		-10,
		-1
	},
	{
		-9,
		-1
	},
	{
		-2,
		-1
	},
	{
		-1,
		-1
	},
	{
		-10,
		0
	},
	{
		-9,
		0
	},
	{
		-8,
		0
	},
	{
		-7,
		0
	},
	{
		-6,
		0
	},
	{
		-5,
		0
	},
	{
		-4,
		0
	},
	{
		-3,
		0
	},
	{
		-2,
		0
	},
	{
		-1,
		0
	},
	{
		0,
		0
	},
	{
		-10,
		1
	},
	{
		-9,
		1
	},
	{
		-2,
		1
	},
	{
		-1,
		1
	},
	{
		-11,
		2
	},
	{
		-10,
		2
	},
	{
		-2,
		2
	},
	{
		-3,
		3
	}
}
local s4 = {
	{
		{
			0,
			-2
		},
		{
			1,
			-2
		},
		{
			-1,
			-1
		},
		{
			0,
			-1
		},
		{
			1,
			-1
		},
		{
			2,
			-1
		},
		{
			-2,
			0
		},
		{
			-1,
			0
		},
		{
			0,
			0
		},
		{
			1,
			0
		},
		{
			2,
			0
		},
		{
			3,
			0
		},
		{
			-2,
			1
		},
		{
			-1,
			1
		},
		{
			0,
			1
		},
		{
			1,
			1
		},
		{
			2,
			1
		},
		{
			3,
			1
		},
		{
			-1,
			2
		},
		{
			0,
			2
		},
		{
			1,
			2
		},
		{
			2,
			2
		},
		{
			0,
			3
		},
		{
			1,
			3
		}
	},
	{
		{
			-3,
			-2
		},
		{
			-1,
			-2
		},
		{
			0,
			-2
		},
		{
			2,
			-2
		},
		{
			-2,
			-1
		},
		{
			1,
			-1
		},
		{
			-3,
			0
		},
		{
			2,
			0
		},
		{
			-3,
			1
		},
		{
			2,
			1
		},
		{
			-2,
			2
		},
		{
			1,
			2
		},
		{
			-3,
			3
		},
		{
			-1,
			3
		},
		{
			0,
			3
		},
		{
			2,
			3
		}
	},
	{
		{
			-4,
			-3
		},
		{
			0,
			-3
		},
		{
			3,
			-3
		},
		{
			-3,
			-2
		},
		{
			2,
			-2
		},
		{
			-4,
			0
		},
		{
			3,
			1
		},
		{
			-3,
			3
		},
		{
			2,
			3
		},
		{
			-4,
			4
		},
		{
			-1,
			4
		},
		{
			3,
			4
		}
	}
}

local function fn6(a1, a2, a3, a4, a5, a6, a7)
	local qx, qy, qw, qh = a1:getViewport()
	local v1 = a2 + (qw * 0.5 - (a6 or 0)) * (a4 or 1)
	local v2 = a3 + (qh * 0.5 - (a7 or 0)) * (a5 or 1)

	return v1, v2, v2 + qh * 0.5 * abs(a5 or 1) - 3
end

local function fn7(bf, ally)
	if bf and type(bf.entityGroundPoint) == "function" then
		local v1, v2 = bf:entityGroundPoint(ally, 64)

		if v1 and v2 then
			return v1, v2
		end
	end

	return ally.x or 0, (ally.y or 0) + 29
end

local function fn8(lg, a1, a2, a3, a4, a5, a6)
	local v1 = floor(a3 + (a4 - a3) * a5 * a5 + 0.5)

	fn2(s1.gold)
	cell(lg, a1, a2, v1 - 1)
	fn2(a6 or s1.yellow)
	cell(lg, a1, a2, v1)
end

local function fn9(lg, fx, a1, a2, a3, a4, a5)
	local v1, v2 = fn5(fx)
	local v3 = min(1, v1 / 0.2)
	local v4 = v2 < 0.3 and 1 - v2 / 0.3 or 0

	if a1 == "gravity_well" then
		local v5 = grid(a2, a3)
		local v6 = floor((a4 - a3) / 2 + 0.5)

		for k = 1, 3 do
			local v7 = (v1 / 0.8 + k / 3) % 1

			if v4 < hash(k * 2.1) then
				fn8(lg, v5, (k - 2) * 4, -8 + k, v6, v7)
			end
		end
	elseif a1 == "stuck_arrow" then
		local v8 = (tonumber(fx.arrowVX) or -1) < 0 and -1 or 1
		local v9 = grid(a2, a3 - 2)

		if not (v4 <= 0) then
			local v10 = s4[min(3, 1 + floor(v4 * 3))]

			fn2(s1.yellow)

			for i2, item in ipairs(v10) do
				cell(lg, v9, item[1] - v8 * 4, item[2])
			end
		else
			for i3, item2 in ipairs(s3) do
				if item2[1] <= -4 then
					fn2(item2[1] <= -9 and s1.gold or s1.yellow)
					cell(lg, v9, item2[1] * v8 + v8 * 3, item2[2])
				end
			end

			local v11 = floor((a4 - (a3 - 2)) / 2 + 0.5)

			for i4 = 1, 2 do
				local v12 = (v1 / 0.7 + i4 * 0.5) % 1

				fn8(lg, v9, (-5 - i4 * 2) * v8 + v8 * 3, 1, v11, v12)
			end
		end
	elseif a1 == "gravity_pull" then
		local v13 = grid(a2, a3)
		local v14 = floor((a4 - a3) / 2 + 0.5)

		for i5 = 1, 5 do
			local v15 = (v1 / 0.7 + hash(i5 * 3.7)) % 1

			if v4 < hash(i5 * 1.9) and v3 > hash(i5 * 5.3) then
				fn8(lg, v13, floor((hash(i5 * 2.9) - 0.5) * 12 + 0.5), -16, v14, v15, i5 % 2 == 0 and s1.white or s1.yellow)
			end
		end
	elseif a1 == "reach_mark" then
		local range = tonumber(fx.range) or 55
		local originalDistance = tonumber(fx.originalDistance) or range + 90
		local v16 = range

		if v1 < 0.34 then
			local v17 = 1 - v1 / 0.34

			v16 = range + (originalDistance - range) * v17 * v17
		end

		if v4 > 0 then
			v16 = range + 40 * v4 * v4
		end

		local v18 = grid(a2 + a5 * v16, a3 + 4)
		local v19 = floor(v1 / 0.8) % 2 == 1

		for i6 = -9, 9 do
			if not (v4 > 0) or not (v4 > hash(i6 * 3.3)) then
				local v20 = -a5 * floor((i6 / 9)^2 * 3 + 0.5)

				fn2(s1.gold)
				cell(lg, v18, v20 + a5, i6)
				fn2(v19 and abs(i6) <= 2 and s1.white or s1.yellow)
				cell(lg, v18, v20, i6)
			end
		end

		if v4 <= 0 then
			for i7, item3 in ipairs({
				-1,
				1
			}) do
				fn2(s1.gold)
				cell(lg, v18, -a5 * 4, item3 * 10)
				cell(lg, v18, -a5 * 5, item3 * 11)
			end
		end
	end
end

local s5 = {
	pressure_beam = true,
	gravity_vortex = true,
	gravity_aura = true,
	gravity_orbit = true
}
local s6 = {
	reach_veil = true,
	reach_ring = true,
	reach_line = true,
	reach_lens = true
}

for i in pairs(s6) do
	s5[i] = true
end

local s7 = {}

local function fn10(a1, a2, a3, distFn)
	if s7[a1] == nil then
		local ok, res = pcall(function()
			local imgData = love.image.newImageData(a2, a3)

			imgData:mapPixel(function(a4, a5)
				local v1 = (a4 + 0.5) / (a2 / 2) - 1
				local v2 = (a5 + 0.5) / (a3 / 2) - 1

				return 1, 1, 1, max(0, min(1, distFn(v1, v2)))
			end)

			local img = love.graphics.newImage(imgData)

			img:setFilter("linear", "linear")

			return img
		end)

		s7[a1] = ok and res or false
	end

	return s7[a1] or nil
end

local function fn11()
	return fn10("glow", 64, 64, function(a1, a2)
		return math.exp(-(a1 * a1 + a2 * a2) * 3.2) - 0.04
	end)
end

local function fn12()
	return fn10("beam", 32, 64, function(a1, a2)
		local v1 = (a2 + 1) / 2

		return math.exp(-a1 * a1 * 4.5) * v1 * v1 * (3 - 2 * v1)
	end)
end

local function fn13(a1)
	return fn10("ring" .. a1, 64, 64, function(a2, a3)
		if a1 == "far" == (a3 > 0.02) then
			return 0
		end

		local dist = math.sqrt(a2 * a2 + a3 * a3)

		return math.exp(-((dist - 0.82) / 0.1)^2)
	end)
end

local s8

local function fn14()
	if s8 == nil then
		local ok, res = pcall(love.graphics.newShader, "vec4 effect(vec4 color, Image tex, vec2 uv, vec2 sc) {\n  return vec4(color.rgb, color.a * Texel(tex, uv).a);\n}\n")

		s8 = ok and res or false
	end

	return s8 or nil
end

local function fn15(a1)
	a1 = max(0, min(1, a1))

	return a1 * a1 * (3 - 2 * a1)
end

local yellow = s1.yellow
local gold = s1.gold
local purple = s1.purple
local deep = s1.deep
local yellow2 = {
	0.16,
	0.07,
	0.3
}

local function fn16(lg, a1, a2, a3, a4, yellow3, a5, a6)
	local v1 = fn11()

	if not v1 or a5 <= 0.003 then
		return
	end

	lg.setBlendMode(a6 and "add" or "alpha", "alphamultiply")
	lg.setColor(yellow3[1], yellow3[2], yellow3[3], min(1, a5))
	lg.draw(v1, a1, a2, 0, a3 / 32, a4 / 32, 32, 32)
end

local proxy = setmetatable({}, {
	__mode = "k"
})

local function fn17(a1, a2)
	local v1 = proxy[a2]

	if v1 ~= nil then
		return v1 or nil
	end

	local v2 = false

	if a1 and a1.imageData then
		local qx, qy, qw, qh = a2:getViewport()
		local imgW, imgH = a1.imageData:getDimensions()
		local v3
		local v4
		local v5
		local v6

		if qx >= 0 and qy >= 0 and imgW >= qx + qw and imgH >= qy + qh then
			for k = 0, qh - 1 do
				for i2 = 0, qw - 1 do
					local pxR, pxG, pxB, pxA = a1.imageData:getPixel(qx + i2, qy + k)

					if pxA > 0 then
						v3, v4 = min(v3 or i2, i2), max(v4 or i2, i2)
						v5 = v5 or k
						v6 = k
					end
				end
			end
		end

		if v3 then
			v2 = {
				l = v3,
				r = v4,
				t = v5,
				b = v6
			}
		end
	end

	proxy[a2] = v2

	return v2 or nil
end

local function fn18(fx)
	local v1, v2 = fn5(fx)
	local v3 = fn15(v1 / 0.2) * fn15(v2 / 0.35)
	local v4 = max(0, tonumber(fx.hitT) or 0) / 0.34

	return v1, v2, v3, v4
end

local function fn19(lg, a1, a2, spaceHunterGravityRange)
	local v1, v2, v3, v4 = fn18(spaceHunterGravityRange)
	local v5 = v3 * (1 - 0.25 * v4)

	fn16(lg, a1, a2, 46 * v5, 15 * v5, deep, 0.3 * v3)
	fn16(lg, a1, a2, 34 * v5, 11 * v5, purple, 0.3 * v3)

	for k = 0, 2 do
		for i2 = 1, 14 do
			local v6 = -v1 * 3.2 + k * 2 * pi / 3 + i2 * 0.42
			local v7 = (1 - i2 / 15) * 40 * v5
			local v8 = a1 + cos(v6) * v7
			local v9 = a2 + sin(v6) * v7 * 0.34

			fn16(lg, v8, v9, (12 - i2 * 0.5) * v5, (7 - i2 * 0.3) * v5, i2 < 5 and gold or yellow, (0.45 + i2 * 0.035) * v3)
		end
	end

	fn16(lg, a1, a2, 13 * v5, 6 * v5, yellow, 0.9 * v3)
	fn16(lg, a1, a2, 7 * v5, 3.5 * v5, s1.white, 0.5 * v3, true)
end

local function fn20(lg, a1, a2, a3, fx)
	local v1, v2, v3, v4 = fn18(fx)
	local v5 = fn12()

	if not v5 then
		return
	end

	local v6 = fn15(v1 / 0.14)
	local v7 = a3 - (a3 - a2 + 90) * v6
	local v8 = a3 - v7

	if v8 <= 1 then
		return
	end

	lg.setBlendMode("alpha", "alphamultiply")
	lg.setColor(purple[1], purple[2], purple[3], 0.3 * v3)
	lg.draw(v5, a1, v7, 0, 1.875, v8 / 64, 16, 0)
	lg.setColor(gold[1], gold[2], gold[3], 0.6 * v3)
	lg.draw(v5, a1, v7, 0, 1.375, v8 / 64, 16, 0)
	lg.setColor(yellow[1], yellow[2], yellow[3], 0.8 * v3)
	lg.draw(v5, a1, v7, 0, 0.6875, v8 / 64, 16, 0)
	lg.setBlendMode("add", "alphamultiply")
	lg.setColor(1, 1, 1, (0.3 + 0.25 * v4) * v3)
	lg.draw(v5, a1, v7, 0, 0.25, v8 / 64, 16, 0)

	for k = 1, 5 do
		local v9 = (v1 * 0.9 + k / 5) % 1
		local v10 = v7 + v8 * v9 * v9

		fn16(lg, a1 + (k - 3) * 6, v10, 4, 13, yellow, 0.75 * v3 * fn15(v9 / 0.2) * fn15((1 - v9) / 0.2))
	end

	fn16(lg, a1, a2 + 2, 20, 10, yellow, 0.6 * v3)
end

local function fn21(lg, a1, a2, spaceHunterGravityRange)
	local v1, v2, v3, v4 = fn18(spaceHunterGravityRange)

	fn16(lg, a1, a2, 38 + 10 * v4, 12 + 3 * v4, gold, 0.6 * v3)
	fn16(lg, a1, a2, 20, 6, yellow, 0.8 * v3)
	fn16(lg, a1, a2, 8, 3, s1.white, 0.35 * v3, true)
end

local function fn22(lg, a1, a2, fx, a3)
	local v1, v2, v3, v4 = fn18(fx)
	local v5 = fn13(a3)

	if not v5 then
		return
	end

	local v6 = 1 - 0.12 * fn15(v1 / 3)
	local v7 = (28 + 34 * (1 - fn15(v1 / 0.25))) * v6
	local v8 = v7 * 0.3

	lg.setBlendMode("alpha", "alphamultiply")
	lg.setColor(deep[1], deep[2], deep[3], 0.35 * v3)
	lg.draw(v5, a1, a2, 0, (v7 + 6) / 26, (v8 + 3) / 26, 32, 32)
	lg.setColor(yellow[1], yellow[2], yellow[3], 0.85 * v3)
	lg.draw(v5, a1, a2, 0, v7 / 26, v8 / 26, 32, 32)

	for k = 0, 1 do
		local v9 = v1 * 2.6 + k * pi
		local sinA = sin(v9)

		if sinA < 0 == (a3 == "far") then
			local v10 = a1 + cos(v9) * v7
			local v11 = a2 + sinA * v8

			fn16(lg, v10, v11, 7, 7, yellow, 0.75 * v3)
			fn16(lg, v10, v11, 3, 3, s1.white, (0.4 + 0.2 * v4) * v3, true)
		end
	end
end

local function fn23(lg, img, a1, a2, a3, a4, a5, a6, a7, a8, a9, fx)
	local v1, v2, v3, v4 = fn18(fx)
	local v5 = fn14()

	if not v5 then
		return
	end

	local v6 = 0.5 + 0.5 * sin(v1 * 5)

	fn16(lg, a8, a9, 30, 38, yellow, (0.3 + 0.1 * v6) * v3)
	lg.setShader(v5)

	local v7 = {
		{
			1.36 + 0.1 * v4,
			deep,
			0.45
		},
		{
			1.24,
			purple,
			0.55
		},
		{
			1.14 + 0.03 * v6,
			gold,
			0.7
		},
		{
			1.07,
			yellow,
			0.85 + 0.1 * v4
		}
	}

	for k, item in ipairs(v7) do
		lg.setBlendMode("alpha", "alphamultiply")
		lg.setColor(item[2][1], item[2][2], item[2][3], item[3] * v3)
		lg.push()
		lg.translate(a8, a9)
		lg.scale(item[1], item[1])
		lg.translate(-a8, -a9)
		lg.draw(img, a1, a2, a3, 0, a4, a5, a6, a7)
		lg.pop()
	end

	lg.setShader()
end

local function fn24(lg, a1, a2, a3, fx, a4)
	local v1, v2, v3 = fn18(fx)

	for k = 1, a4 do
		local v4 = (v1 / 1.1 + k / a4) % 1
		local v5 = a1 + sin(k * 2.3 + v1) * 12 * (1 - v4)
		local v6 = a2 - 14 + (a3 - a2 + 14) * v4 * v4

		fn16(lg, v5, v6, 4, 4, yellow, 0.7 * v3 * fn15(v4 / 0.15) * fn15((1 - v4) / 0.15))
		fn16(lg, v5, v6, 1.6, 1.6, s1.white, 0.35 * v3 * fn15((1 - v4) / 0.15), true)
	end
end

local function fn25(lg, a1, a2, fx)
	local v1, v2, v3, v4 = fn18(fx)

	if v4 <= 0 then
		return
	end

	local v5 = fn15((1 - v4) / 0.25) * v4

	fn16(lg, a1, a2, 34, 34, yellow, 0.55 * v5)
	fn16(lg, a1, a2, 12, 12, s1.white, 0.45 * v5, true)
end

local s9

local function fn26()
	if s9 == nil then
		local ok, res = pcall(love.graphics.newShader, "extern vec4 u_rect;\nextern vec2 u_px;\nextern number u_time;\nextern vec3 u_low;\nextern vec3 u_high;\nvec4 effect(vec4 color, Image tex, vec2 uv, vec2 sc) {\n  vec4 t = Texel(tex, uv);\n  if (t.a < 0.01) { discard; }\n  vec2 lo = u_rect.xy + u_px * 0.5;\n  vec2 hi = u_rect.xy + u_rect.zw - u_px * 0.5;\n  float n = min(min(Texel(tex, clamp(uv + vec2(u_px.x, 0.0), lo, hi)).a, Texel(tex, clamp(uv - vec2(u_px.x, 0.0), lo, hi)).a),\n                min(Texel(tex, clamp(uv + vec2(0.0, u_px.y), lo, hi)).a, Texel(tex, clamp(uv - vec2(0.0, u_px.y), lo, hi)).a));\n  float edge = step(0.5, t.a - n);\n  float v = clamp((uv.y - u_rect.y) / max(u_rect.w, 0.0001), 0.0, 1.0);\n  vec3 c = mix(u_high, u_low, v);\n  float wave = 0.7 + 0.3 * sin(u_time * 3.0 - v * 7.0);\n  return vec4(c, color.a * edge * wave);\n}\n")

		s9 = ok and res or false
	end

	return s9 or nil
end

local s10 = {
	gravity_rim = true,
	reach_echo = true,
	gravity_orb = true,
	short_sight = true
}

for j in pairs(s10) do
	s5[j] = true
end

local function fn27(a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12)
	local v1 = fn14()

	if not v1 or a12 <= 0.003 then
		return
	end

	a1.setShader(v1)
	a1.setBlendMode("alpha", "alphamultiply")
	a1.setColor(a11[1], a11[2], a11[3], min(1, a12))
	a1.draw(a2, a3, a4 + a10, a5, 0, a6, a7, a8, a9)
	a1.setShader()
end

local function fn28(lg, img, a1, a2, a3, a4, a5, a6, a7, a8, purple2, yellow3, a9, a10)
	local v1 = fn26()

	if not v1 or a9 <= 0.003 then
		return
	end

	local qx, qy, qw, qh = a1:getViewport()
	local imgW, imgH = img:getDimensions()

	lg.setShader(v1)
	v1:send("u_rect", {
		qx / imgW,
		qy / imgH,
		qw / imgW,
		qh / imgH
	})
	v1:send("u_px", {
		1 / imgW,
		1 / imgH
	})
	v1:send("u_time", a10)
	v1:send("u_low", {
		purple2[1],
		purple2[2],
		purple2[3]
	})
	v1:send("u_high", {
		yellow3[1],
		yellow3[2],
		yellow3[3]
	})
	lg.setBlendMode("alpha", "alphamultiply")
	lg.setColor(1, 1, 1, min(1, a9))
	lg.draw(img, a1, a2 + a8, a3, 0, a4, a5, a6, a7)
	lg.setShader()
end

local function fn29(lg, img, a1, a2, a3, a4, a5, a6, a7, a8, fx)
	local v1, v2, v3, v4 = fn18(fx)

	for k = 0, 2 do
		local v5 = (v1 / 1.05 + k / 3) % 1
		local v6 = a8 * 22 * (1 - v5)^1.5

		fn28(lg, img, a1, a2, a3, a4, a5, a6, a7, v6, purple, yellow, 0.95 * v3 * fn15(v5 / 0.12) * (1 - v5 * v5), v1)
	end

	if v4 > 0 then
		fn28(lg, img, a1, a2, a3, a4, a5, a6, a7, a8 * 46 * (1 - fn15(1 - v4)), purple, yellow, v4, v1)
	end
end

local function fn30(lg, img, a1, a2, a3, a4, a5, a6, a7, fx)
	local v1, v2, v3, v4 = fn18(fx)
	local v5 = fn26()

	if not v5 then
		return
	end

	local qx, qy, qw, qh = a1:getViewport()
	local imgW, imgH = img:getDimensions()

	lg.setShader(v5)
	v5:send("u_rect", {
		qx / imgW,
		qy / imgH,
		qw / imgW,
		qh / imgH
	})
	v5:send("u_px", {
		1 / imgW,
		1 / imgH
	})
	v5:send("u_time", v1)
	v5:send("u_low", {
		purple[1],
		purple[2],
		purple[3]
	})
	v5:send("u_high", {
		yellow[1],
		yellow[2],
		yellow[3]
	})
	lg.setBlendMode("alpha", "alphamultiply")
	lg.setColor(1, 1, 1, (0.9 + 0.1 * v4) * v3)
	lg.draw(img, a1, a2, a3, 0, a4, a5, a6, a7)
	lg.setShader()
end

local function fn31(lg, a1, a2, a3, fx)
	local v1, v2, v3, v4 = fn18(fx)
	local v5 = a2 + 9

	for k = 0, 5 do
		local v6 = v1 * 1.6 + k * 2 * pi / 6

		fn16(lg, a1 + cos(v6) * 11, v5 + sin(v6) * 4, 9, 6, k % 2 == 0 and purple or deep, 0.3 * v3)
	end

	local v7 = a1 + a3 * 10
	local v8 = v5 + 1

	fn16(lg, v7, v8, 8 + 2 * v4, 8 + 2 * v4, yellow2, 0.55 * v3)

	for i2 = 0, 7 do
		local v9 = -v1 * 4 + i2 * 2 * pi / 8
		local v10 = 6

		fn16(lg, v7 + cos(v9) * v10 * 0.6, v8 + sin(v9) * v10, 2.2, 2.2, i2 % 2 == 0 and yellow or gold, (0.55 + 0.3 * sin(i2 + v1 * 3)) * v3)
	end

	fn16(lg, v7, v8, 2, 2, s1.white, 0.35 * v3, true)
end

local function fn32(lg, a1, a2, a3, fx, a4)
	local v1, v2, v3, v4 = fn18(fx)
	local v5 = a1 + a3 * 17
	local v6 = a2 - 4 + sin(v1 * 2.2) * 2
	local v7 = fn13(a4)

	if a4 == "far" then
		fn16(lg, v5, v6, 15, 15, purple, 0.3 * v3)

		if v7 then
			lg.setBlendMode("alpha", "alphamultiply")
			lg.setColor(yellow[1], yellow[2], yellow[3], 0.85 * v3)
			lg.draw(v7, v5, v6, -0.35 * a3, 0.38461538461538464, 0.13076923076923078, 32, 32)
		end

		return
	end

	fn16(lg, v5, v6, 6.5 + v4 * 3, 6.5 + v4 * 3, yellow2, 0.95 * v3)
	fn16(lg, v5, v6, 4, 4, {
		0.05,
		0.02,
		0.1
	}, 0.9 * v3)

	if v7 then
		lg.setBlendMode("alpha", "alphamultiply")
		lg.setColor(yellow[1], yellow[2], yellow[3], 0.9 * v3)
		lg.draw(v7, v5, v6, -0.35 * a3, 0.38461538461538464, 0.13076923076923078, 32, 32)
	end

	for k = 1, 5 do
		local v8 = (v1 / 0.8 + k / 5) % 1
		local v9 = a1 + a3 * 4
		local v10 = a2 - 12 + k * 5
		local v11 = v9 + (v5 - v9) * v8 * v8
		local v12 = v10 + (v6 - v10) * v8 * v8 + sin(v8 * pi) * (k - 3) * 2

		fn16(lg, v11, v12, 2.6, 2.6, yellow, 0.7 * v3 * fn15(v8 / 0.2) * fn15((1 - v8) / 0.2))
	end
end

function M.drawBehind(unit, img, a1, a2, a3, a4, a5, a6, a7, a8)
	local fx, v1 = M.statusOf(unit)

	if not fx or not a1 or not img then
		return false
	end

	if not s5[v1] or v1 == "gravity_vortex" or s6[v1] then
		return false
	end

	local v2 = fn17(a8, a1)
	local qx, qy, qw, qh = a1:getViewport()
	local v3 = v2 and v2.l or 0
	local v4 = v2 and v2.r or qw - 1
	local v5 = v2 and v2.t or 0
	local v6 = v2 and v2.b or qh - 1
	local v7 = a2 + ((v3 + v4 + 1) * 0.5 - (a6 or 0)) * (a4 or 1)
	local v8 = a3 + (v5 - (a7 or 0)) * (a5 or 1)
	local v9 = a3 + (v6 + 1 - (a7 or 0)) * (a5 or 1)
	local v10 = (v8 + v9) * 0.5
	local lg = love.graphics
	local v11 = (unit.facing or 1) < 0 and -1 or 1

	lg.push("all")
	lg.setShader()

	if v1 == "reach_echo" then
		fn29(lg, img, a1, a2, a3, a4, a5, a6, a7, v11, fx)
	elseif v1 == "gravity_rim" then
		local v12, v13, v14 = fn18(fx)

		fn16(lg, v7, v10, 20, 30, purple, 0.28 * v14)
	elseif v1 == "gravity_orb" then
		fn32(lg, v7, v10, v11, fx, "far")
	elseif v1 == "short_sight" then
		-- block empty
	elseif v1 == "pressure_beam" then
		fn20(lg, v7, v8, v9, fx)
	elseif v1 == "gravity_orbit" then
		fn22(lg, v7, v10 - 2, fx, "far")
	elseif v1 == "gravity_aura" then
		fn23(lg, img, a1, a2, a3, a4, a5, a6, a7, v7, v10, fx)
	end

	lg.pop()

	return true
end

local function fn33()
	return fn10("veil", 32, 64, function(a1, a2)
		local v1 = (a2 + 1) / 2

		return math.exp(-a1 * a1 * 3) * math.sin(math.pi * v1)^1.4
	end)
end

local function fn34(fx)
	local v1, v2 = fn5(fx)
	local range = tonumber(fx.range) or 55
	local originalDistance = math.min(220, tonumber(fx.originalDistance) or range + 95)
	local v3 = fn15(v1 / 0.45)
	local v4 = originalDistance + (range - originalDistance) * v3

	if v2 < 0.4 then
		v4 = range + (originalDistance - range) * fn15(1 - v2 / 0.4)
	end

	return v4, range, originalDistance, fn15(v1 / 0.2) * fn15(v2 / 0.4 + 0.25)
end

local function fn35(lg, a1, a2, fx)
	local v1, v2, v3, v4 = fn34(fx)
	local v5 = fn5(fx)
	local v6 = 1 + 0.04 * sin(v5 * 3)
	local v7 = v1 * v6
	local v8 = v1 * 0.5 * v6

	for k, item in ipairs({
		"far",
		"near"
	}) do
		local v9 = fn13(item)

		if v9 then
			lg.setBlendMode("alpha", "alphamultiply")
			lg.setColor(purple[1], purple[2], purple[3], 0.22 * v4)
			lg.draw(v9, a1, a2, 0, (v7 + 4) / 26, (v8 + 3) / 26, 32, 32)
			lg.setColor(yellow[1], yellow[2], yellow[3], 0.42 * v4)
			lg.draw(v9, a1, a2, 0, v7 / 26, v8 / 26, 32, 32)
		end
	end

	for i2 = 1, 6 do
		local v10 = (v5 / 1.6 + i2 / 6) % 1
		local v11 = i2 * 1.05 + 0.3
		local v12 = v1 + (v3 - v2) * 0.55 * (1 - v10)

		fn16(lg, a1 + cos(v11) * v12, a2 + sin(v11) * v12 * 0.5, 3.2, 2.2, yellow, 0.45 * v4 * fn15(v10 / 0.2) * fn15((1 - v10) / 0.25))
	end
end

local function fn36(lg, a1, a2, a3, a4, fx)
	local v1, v2, v3, v4 = fn34(fx)
	local v5 = fn5(fx)
	local v6 = fn33()

	if not v6 then
		return
	end

	local v7 = a1 + a4 * v1
	local v8 = 70
	local sinA = sin(v5 * 1.7) * 2

	lg.setBlendMode("alpha", "alphamultiply")
	lg.setColor(deep[1], deep[2], deep[3], 0.26 * v4)
	lg.draw(v6, v7 + sinA, a3 - v8 + 6, 0, 0.8125, v8 / 64, 16, 0)
	lg.setColor(purple[1], purple[2], purple[3], 0.28 * v4)
	lg.draw(v6, v7 + sinA * 0.6, a3 - v8 + 10, 0, 0.375, (v8 - 8) / 64, 16, 0)
	lg.setColor(yellow[1], yellow[2], yellow[3], 0.22 * v4)
	lg.draw(v6, v7, a3 - v8 + 16, 0, 0.125, (v8 - 20) / 64, 16, 0)
	fn16(lg, v7, a3, 16, 5, purple, 0.25 * v4)

	for k = 1, 5 do
		local v9 = (v5 / 1.3 + k / 5) % 1
		local v10 = a3 - 8 - k * 11 % (v8 - 14)

		fn16(lg, v7 - a4 * (4 + v9 * 16), v10, 2.4, 2.4, yellow, 0.5 * v4 * fn15(v9 / 0.2) * fn15((1 - v9) / 0.3))
	end
end

local function fn37(lg, a1, a2, a3, a4, fx)
	local v1, v2, v3, v4 = fn34(fx)
	local v5 = fn5(fx)
	local v6 = a1
	local v7 = a2 + 6

	for k = 0, 1 do
		local v8 = v1 + 3 * sin(v5 * 2.4 + k * 1.6) + k * 5
		local v9 = 16

		for i2 = 0, v9 do
			local v10 = (i2 / v9 - 0.5) * 1.7
			local sinA = sin(math.pi * i2 / v9)
			local v11 = v6 + a4 * cos(v10) * v8
			local v12 = v7 + sin(v10) * v8 * 0.55

			fn16(lg, v11, v12, 6, 6, k == 0 and yellow or purple, (k == 0 and 0.42 or 0.32) * v4 * sinA)
		end
	end

	for i3 = 1, 6 do
		local v13 = (v5 / 1.4 + i3 / 6) % 1
		local v14 = (hash(i3 * 3.7) - 0.5) * 1.4
		local v15 = v1 + (v3 - v2 + 40) * (1 - v13)

		fn16(lg, v6 + a4 * cos(v14) * v15, v7 + sin(v14) * v15 * 0.55, 2.6, 2.6, yellow, 0.55 * v4 * fn15(v13 / 0.25) * fn15((1 - v13) / 0.15))
	end
end

local function fn38(lg, a1, a2, a3, fx)
	local v1, v2, v3, v4 = fn34(fx)
	local v5 = fn5(fx)
	local v6 = fn12()

	if not v6 then
		return
	end

	local v7 = a3 > 0 and math.pi / 2 or -math.pi / 2

	lg.setBlendMode("alpha", "alphamultiply")
	lg.setColor(purple[1], purple[2], purple[3], 0.25 * v4)
	lg.draw(v6, a1, a2, v7, 0.28125, v1 / 64, 16, 64)
	lg.setColor(yellow[1], yellow[2], yellow[3], 0.62 * v4)
	lg.draw(v6, a1, a2, v7, 0.15625, v1 / 64, 16, 64)

	local v8 = a1 + a3 * v1

	fn16(lg, v8, a2, 7 + sin(v5 * 3), 3.5, yellow, 0.65 * v4)
	fn16(lg, v8, a2, 2.5, 1.5, s1.white, 0.35 * v4, true)

	for k = 1, 5 do
		local v9 = (v5 / 1.8 + k / 5) % 1
		local v10 = v1 + 8 + (v3 - v2) * (k / 5) + v9 * 10

		fn16(lg, a1 + a3 * v10, a2 - v9 * 4, 2.5, 1.6, gold, 0.32 * v4 * (1 - k / 6) * fn15(v9 / 0.2) * fn15((1 - v9) / 0.3))
	end
end

local function fn39(lg, fx, a1, a2, a3, a4, a5, a6)
	if s6[a1] then
		if a1 == "reach_veil" then
			fn36(lg, a2, a3, a5, a6, fx)
		elseif a1 == "reach_lens" then
			fn37(lg, a2, a3, a5, a6, fx)
		end

		return
	end

	if a1 == "gravity_vortex" then
		fn24(lg, a2, a4, a5, fx, 5)
	elseif a1 == "gravity_orbit" then
		fn22(lg, a2, a3 - 2, fx, "near")
	elseif a1 == "gravity_aura" then
		fn24(lg, a2, a4, a5, fx, 3)
	end

	fn25(lg, a2, a3, fx)
end

local function fn40(lg, a1, a2, spaceHunterGravityRange, a3, a4)
	if a3 == "reach_ring" then
		fn35(lg, a1, a2, spaceHunterGravityRange)
	elseif a3 == "reach_line" then
		fn38(lg, a1, a2, a4 or 1, spaceHunterGravityRange)
	elseif a3 == "gravity_vortex" then
		fn19(lg, a1, a2, spaceHunterGravityRange)
	elseif a3 == "pressure_beam" then
		fn21(lg, a1, a2, spaceHunterGravityRange)
	elseif a3 == "gravity_aura" or a3 == "gravity_orbit" then
		local v1, v2, v3 = fn18(spaceHunterGravityRange)

		fn16(lg, a1, a2, 22, 7, deep, 0.3 * v3)
	end
end

function M.drawMark(unit, img, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11)
	local fx, v1 = M.statusOf(unit)

	if not fx or not a1 then
		return false
	end

	if not M.hides(v1) then
		return false
	end

	local v2, v3, v4 = fn6(a1, a2, a3, a4, a5, a6, a7)

	if a8 and a9 then
		v2, v3, v4 = a8, a9, a9 + (a11 or 48) * 0.5 - 1
	end

	local v5 = (unit.facing or 1) < 0 and -1 or 1
	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	if s10[v1] then
		local v6 = a11 or 48
		local v7 = v3 - v6 * 0.5
		local v8 = v3 + v6 * 0.5 - 1

		if v1 == "gravity_rim" then
			fn30(lg, img, a1, a2, a3, a4, a5, a6, a7, fx)
			fn24(lg, v2, v7, v8, fx, 3)
		elseif v1 == "short_sight" then
			fn31(lg, v2, v7, v5, fx)
		elseif v1 == "gravity_orb" then
			fn32(lg, v2, v3, v5, fx, "near")
		end
	elseif s5[v1] then
		local v9 = a11 or 48

		fn39(lg, fx, v1, v2, v3, v3 - v9 * 0.5, v3 + v9 * 0.5 - 1, v5)
	else
		fn9(lg, fx, v1, v2, v3, v4, v5)
	end

	lg.pop()

	return true
end

function M.drawGround(bf)
	if not bf then
		return
	end

	local lg

	for k, ally in ipairs(bf.allies or {}) do
		local spaceHunterGravityRange = ally._spaceHunterGravityRange
		local v1 = spaceHunterGravityRange and fn3(spaceHunterGravityRange)

		if spaceHunterGravityRange and (tonumber(spaceHunterGravityRange.t) or 0) > 0 and ally.alive ~= false and not ally.dying and s5[v1] then
			lg = lg or love.graphics

			lg.push("all")
			lg.setShader()

			local v2, v3 = fn7(bf, ally)

			fn40(lg, v2, v3, spaceHunterGravityRange, v1, (ally.facing or 1) < 0 and -1 or 1)
			lg.pop()
		elseif spaceHunterGravityRange and (tonumber(spaceHunterGravityRange.t) or 0) > 0 and ally.alive ~= false and not ally.dying and (v1 == "gravity_well" or v1 == "gravity_pull") then
			lg = lg or love.graphics

			lg.push("all")
			lg.setShader()
			lg.setBlendMode("alpha", "alphamultiply")

			local v4, v5 = fn5(spaceHunterGravityRange)
			local v6 = min(1, v4 / 0.2) * min(1, v5 / 0.3)
			local v7, v8 = fn7(bf, ally)
			local v9 = grid(v7, v8)

			if v1 ~= "gravity_well" then
				local v10 = 8 * v6
				local v11 = 2.4 * v6

				for i2 = -floor(v11 + 0.5), floor(v11 + 0.5) do
					for i3 = -floor(v10 + 0.5), floor(v10 + 0.5) do
						local v12 = (i3 / (v10 + 0.3))^2 + (i2 / (v11 + 0.3))^2

						if v12 <= 1 then
							fn2(v12 > 0.55 and s1.navy or s1.ink)
							cell(lg, v9, i3, i2)
						end
					end
				end

				for i4 = 1, 4 do
					local v13 = i4 / 4 * 2 * pi + 0.4

					fn2(s1.gold)
					cell(lg, v9, floor(cos(v13) * (v10 + 1) + 0.5), floor(sin(v13) * (v11 + 0.6) + 0.5))
				end
			else
				local v14 = max(1, 3 * v6)

				for i5 = -1, 1 do
					for i6 = -floor(v14 + 0.5), floor(v14 + 0.5) do
						if (i6 / (v14 + 0.5))^2 + i5 * i5 <= 1.1 then
							fn2(abs(i5) == 1 and s1.navy or s1.ink)
							cell(lg, v9, i6, i5)
						end
					end
				end

				for i7 = 0, 1 do
					local v15 = (v4 / 0.9 + i7 * 0.5) % 1
					local v16 = (2 + 10 * (1 - v15)) * v6
					local v17 = v16 * 0.32
					local v18 = max(8, floor(v16 * 2.6))

					for i8 = 0, v18 - 1 do
						if hash(i8 * 7.1 + i7 * 3) > 0.25 then
							local v19 = i8 / v18 * 2 * pi

							fn2(v15 > 0.6 and s1.yellow or s1.gold)
							cell(lg, v9, floor(cos(v19) * v16 + 0.5), floor(sin(v19) * v17 + 0.5))
						end
					end
				end
			end

			lg.pop()
		end
	end
end

return M
