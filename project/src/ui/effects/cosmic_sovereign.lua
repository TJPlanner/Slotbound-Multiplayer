-- Submodule: src.ui.effects.cosmic_sovereign

local cosmic_pressure = require("src.ui.effects.cosmic_pressure")

local M = {}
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
		(tonumber(a1:sub(1, 2), 16) + 0.25) / 255,
		(tonumber(a1:sub(3, 4), 16) + 0.25) / 255,
		(tonumber(a1:sub(5, 6), 16) + 0.25) / 255
	}
end

local s1 = {
	gold = fn1("F8E93D"),
	ochre = fn1("B39524"),
	ice = fn1("A3DAF9"),
	white = fn1("F5FCFD"),
	blue = fn1("7FAEF0"),
	deep = fn1("4275BD"),
	violet = fn1("7164BD"),
	lilac = fn1("AC60F5"),
	navy = fn1("22286E"),
	ink = fn1("2B2928"),
	neon = {
		0.05,
		0.88,
		1
	},
	ndeep = {
		0.04,
		0.48,
		0.85
	},
	npurple = {
		0.65,
		0.22,
		0.98
	}
}

M.P = s1
M.STYLES = {
	"sovereign_hand",
	"colossus",
	"blade_crown",
	"celestial_halo",
	"starfall_rift",
	"crescent_tyranny",
	"galaxy_press",
	"star_weight",
	"cosmic_hand",
	"plain"
}
M.STYLE = "sovereign_hand"

function M.hides(a1)
	return (a1 or M.STYLE) ~= "plain"
end

local function fn2(unit)
	return unit and unit._sovereignLook or M.STYLE
end

local s2 = {
	galaxy_press = true,
	crescent_tyranny = true,
	cosmic_hand = true,
	star_weight = true
}
local s3 = {}

M.lookOf = fn2

function M.isSovereign(enemy)
	return enemy and enemy.cosmicSovereignProjectile == true or false
end

local s4 = 1.2857142857142858
local s5 = 0.42857142857142855

local function fn3(blow)
	blow = max(0, min(1, blow))

	return blow * blow * (3 - 2 * blow)
end

local function fn4(a1)
	local sinA = sin(a1 * 12.9898 + 3.719) * 43758.5453

	return sinA - floor(sinA)
end

local function fn5(a1, a2)
	return floor((tonumber(a1) or 0) / a2 + 0.5) * a2
end

local function lerp(a, b, t)
	return a + (b - a) * t
end

local function fn6(a1)
	return {
		t = a1,
		gather = fn3(a1 / 0.5) * (1 - fn3((a1 - s4) / 0.35)),
		descend = fn3((a1 - s5) / (s4 - s5)),
		blow = a1 - s4,
		hold = fn3((a1 - s4) / 0.1) * (1 - fn3((a1 - 2.45) / 0.45)),
		release = fn3((a1 - 2.45) / 0.5),
		whole = fn3(a1 / 0.4) * (1 - fn3((a1 - 2.5) / 0.5))
	}
end

local function fn7(lg, a1, a2, a3, a4, a5, a6, a7)
	if a7 <= 0.01 then
		return
	end

	a3, a4 = max(a5, fn5(a3, a5)), max(a5, fn5(a4, a5))

	lg.setColor(a6[1], a6[2], a6[3], min(1, a7))
	lg.rectangle("fill", fn5(a1 - a3 * 0.5, a5), fn5(a2 - a4 * 0.5, a5), a3, a4)
end

local function fn8(lg, a1, a2, a3, a4, a5, a6)
	if a6 <= 0.01 or a3 < 1 then
		return
	end

	local v1 = (a3 * 2 + 1) * a4

	lg.setColor(a5[1], a5[2], a5[3], min(1, a6))
	lg.rectangle("fill", fn5(a1, a4) - a3 * a4, fn5(a2, a4), v1, a4)
	lg.rectangle("fill", fn5(a1, a4), fn5(a2, a4) - a3 * a4, a4, v1)
end

local function fn9(lg, a1, a2, a3, a4, a5, a6)
	if a6 <= 0.01 then
		return
	end

	lg.setColor(a5[1], a5[2], a5[3], min(1, a6))

	for i = -a3, a3 do
		local v1 = a3 - abs(i)

		lg.rectangle("fill", fn5(a1, a4) - v1 * a4, fn5(a2, a4) + i * a4, (v1 * 2 + 1) * a4, a4)
	end
end

local s6 = {
	"....#....",
	"...###...",
	"#########",
	".#######.",
	"..#####..",
	".###.###.",
	"##.....##"
}

local function fn10(lg, a1, a2, a3, a4, a5, a6)
	if a6 <= 0.01 then
		return
	end

	local count = #s6
	local v1 = #s6[1]
	local v2 = fn5(a1, a3) - floor(v1 / 2) * a3
	local v3 = fn5(a2, a3) - floor(count / 2) * a3

	local function fn46(a7, a8)
		local v5 = s6[a8 + 1]

		return v5 and v5:sub(a7 + 1, a7 + 1) == "#"
	end

	for i = 0, count - 1 do
		for j = 0, v1 - 1 do
			if fn46(j, i) then
				local v4 = fn46(j - 1, i) and fn46(j + 1, i) and fn46(j, i - 1) and fn46(j, i + 1) and a4 or a5

				lg.setColor(v4[1], v4[2], v4[3], min(1, a6))
				lg.rectangle("fill", v2 + j * a3, v3 + i * a3, a3, a3)
			end
		end
	end
end

local function fn11(lg, a1, a2, a3, a4, a5, a6, a7, a8, a9)
	if a9 <= 0.01 or a8 >= 1 then
		return
	end

	local v1 = a9 * (1 - a8 * a8)
	local v2 = a6 + a7 * min(1, a8 * 1.5)
	local v3 = a7 * min(0.6, 0.2 + a8 * 0.55)

	for i = 0, 12 do
		local v4 = i / 12
		local v5 = v2 - v4 * v3
		local v6 = a2 + cos(v5) * a4
		local v7 = a3 + sin(v5) * a5
		local v8 = 1 - v4

		if i == 0 and a8 < 0.55 then
			fn8(lg, v6, v7, 2, a1, s1.white, v1 * 0.55)
			fn9(lg, v6, v7, 1, a1, s1.gold, v1 * 0.95)
		else
			local v9 = v8 > 0.45 and 2 or 1
			local v10 = v8 > 0.65 and s1.neon or v8 > 0.3 and s1.ndeep or s1.npurple
			local v11 = v1 * (0.35 + v8 * 0.65)

			fn7(lg, v6, v7, a1 * v9, a1 * v9, a1, v10, v11)

			if v8 > 0.4 then
				fn7(lg, v6, v7 - a1, a1, a1, a1, s1.white, v11 * 0.8)
			end
		end
	end
end

local function fn12(lg, a1, a2, a3, a4, a5, a6, a7, a8)
	if a8 <= 0.01 then
		return
	end

	for i = 0, 14 do
		local v1 = i / 14
		local v2 = a6 + v1 * a7
		local v3 = a2 + cos(v2) * a4
		local v4 = a3 + sin(v2) * a5
		local v5 = v1 > 0.25 and v1 < 0.75 and 2 or 1
		local v6 = v1 > 0.7 and s1.neon or v1 > 0.35 and s1.ndeep or s1.npurple

		fn7(lg, v3, v4, a1 * v5, a1 * v5, a1, v6, a8 * (0.4 + 0.6 * v1))

		if v1 > 0.55 then
			fn7(lg, v3, v4 - a1, a1, a1, a1, s1.white, a8 * 0.7 * v1)
		end
	end
end

local function fn13(lg, a1, a2, a3, a4, a5, a6)
	if a6 <= 0.01 then
		return
	end

	local v1 = {
		"#..#..#",
		"##.#.##",
		"#######",
		"#######"
	}
	local v2 = fn5(a1, a3) - 3 * a3
	local v3 = fn5(a2, a3) - 2 * a3

	for i = 0, #v1 - 1 do
		for j = 0, 6 do
			if v1[i + 1]:sub(j + 1, j + 1) == "#" then
				lg.setColor(a4[1], a4[2], a4[3], min(1, a6))
				lg.rectangle("fill", v2 + j * a3, v3 + i * a3, a3, a3)
			end
		end
	end

	if a5 then
		lg.setColor(a5[1], a5[2], a5[3], min(1, a6))
		lg.rectangle("fill", v2 - a3, v3 + 2 * a3, a3, 2 * a3)
		lg.rectangle("fill", v2 + 7 * a3, v3 + 2 * a3, a3, 2 * a3)
		lg.rectangle("fill", v2, v3 + 4 * a3, 7 * a3, a3)
		fn7(lg, a1, a2 + a3, a3, a3, a3, s1.white, a6 * 0.8)
	end
end

local s7 = {}

local function fn14(a1, a2, a3, distFn)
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

local function fn15()
	return fn14("glow", 64, 64, function(a1, a2)
		return math.exp(-(a1 * a1 + a2 * a2) * 3.2) - 0.04
	end)
end

local function fn16()
	return fn14("beam", 32, 64, function(a1, a2)
		local v1 = (a2 + 1) / 2

		return math.exp(-a1 * a1 * 4.5) * v1 * v1 * (3 - 2 * v1)
	end)
end

local function fn17()
	return fn14("line", 32, 8, function(a1, a2)
		return math.exp(-a2 * a2 * 4.5)
	end)
end

local function fn18()
	return fn14("column", 32, 64, function(a1, a2)
		local v1 = (a2 + 1) / 2

		return math.exp(-a1 * a1 * 4) * fn3(v1 / 0.35)
	end)
end

local function fn19()
	return fn14("ring", 64, 64, function(a1, a2)
		return math.exp(-((math.sqrt(a1 * a1 + a2 * a2) - 0.8) / 0.1)^2)
	end)
end

local function fn20(lg, a1, a2, a3, a4, a5, a6, a7)
	local v1 = fn15()

	if not v1 or a6 <= 0.003 or a3 <= 0 or a4 <= 0 then
		return
	end

	lg.setBlendMode(a7 and "add" or "alpha", "alphamultiply")
	lg.setColor(a5[1], a5[2], a5[3], min(1, a6))
	lg.draw(v1, a1, a2, 0, a3 / 32, a4 / 32, 32, 32)
	lg.setBlendMode("alpha", "alphamultiply")
end

local function fn21(lg, a1, a2, a3, a4, a5, a6)
	local v1 = fn19()

	if not v1 or a6 <= 0.003 or a3 <= 0 then
		return
	end

	lg.setColor(a5[1], a5[2], a5[3], min(1, a6))
	lg.draw(v1, a1, a2, 0, a3 / 25.6, a4 / 25.6, 32, 32)
end

local function fn22(lg, a1, a2, a3, a4, a5, a6, a7)
	local v1 = fn17()
	local v2 = sqrt((a3 - a1)^2 + (a4 - a2)^2)

	if not v1 or a7 <= 0.003 or v2 < 1 then
		return
	end

	lg.setColor(a6[1], a6[2], a6[3], min(1, a7))
	lg.draw(v1, a1, a2, atan2(a4 - a2, a3 - a1), v2 / 32, a5 / 8, 0, 4)
end

local function fn23(lg, a1, a2, a3, a4, a5, a6, a7)
	local v1 = fn16()

	if not v1 or a7 <= 0.003 or a4 <= 1 then
		return
	end

	lg.setColor(a6[1], a6[2], a6[3], min(1, a7))
	lg.draw(v1, a1, a2, a3 + pi / 2, a5 / 32, a4 / 64, 16, 64)
end

local function fn24(lg, a1, a2, a3, a4, a5, a6)
	local v1 = fn18()

	if not v1 or a6 <= 0.003 or a3 <= a2 then
		return
	end

	lg.setColor(a5[1], a5[2], a5[3], min(1, a6))
	lg.draw(v1, a1, a2, 0, a4 / 32, (a3 - a2) / 64, 16, 0)
end

local function fn25(lg, a1, a2, a3, a4, a5)
	fn20(lg, a1, a2, a3 * 0.9, a3 * 0.9, s1.violet, 0.38 * a5)
	fn20(lg, a1, a2, a3, a3 * 0.26, a4, a5)
	fn20(lg, a1, a2, a3 * 0.26, a3, a4, a5)
	fn20(lg, a1, a2, a3 * 0.45, a3 * 0.45, a4, a5)
	fn20(lg, a1, a2, a3 * 0.3, a3 * 0.3, s1.white, min(0.55, a5 * 0.5), true)
end

local function fn26(lg, a1, a2, a3, a4, a5)
	if a5 <= 0.01 then
		return
	end

	fn20(lg, a1, a2, a3 * 1.1, a3 * 0.55, s1.navy, 0.45 * a5)
	fn20(lg, a1, a2, a3 * 0.8, a3 * 0.4, s1.violet, 0.45 * a5)

	for i = 0, 2 do
		for j = 0, 11 do
			local v1 = j / 11
			local v2 = a4 + i * 2 * pi / 3 + v1 * 2.6
			local v3 = a3 * (0.1 + 0.9 * v1)
			local v4 = a1 + cos(v2) * v3
			local v5 = a2 + sin(v2) * v3 * 0.45
			local v6 = v1 < 0.35 and s1.white or v1 < 0.7 and s1.ice or s1.lilac

			fn20(lg, v4, v5, 7 - 3 * v1, 5 - 2 * v1, v6, a5 * (0.85 - 0.55 * v1), true)
		end
	end

	fn20(lg, a1, a2, a3 * 0.3, a3 * 0.2, s1.gold, 0.55 * a5, true)
end

local s8
local s9

local function fn27()
	if s8 == nil then
		local ok, res = pcall(love.graphics.newShader, "vec4 effect(vec4 color, Image tex, vec2 uv, vec2 sc) {\n  return vec4(color.rgb, color.a * Texel(tex, uv).a);\n}\n")

		s8 = ok and res or false
	end

	return s8 or nil
end

local function fn28()
	if s9 == nil then
		local ok, res = pcall(love.graphics.newShader, "extern vec4 u_rect;\nextern vec2 u_px;\nvec4 effect(vec4 color, Image tex, vec2 uv, vec2 sc) {\n  vec4 t = Texel(tex, uv);\n  if (t.a < 0.01) { discard; }\n  vec2 lo = u_rect.xy + u_px * 0.5;\n  vec2 hi = u_rect.xy + u_rect.zw - u_px * 0.5;\n  float n = min(min(Texel(tex, clamp(uv + vec2(u_px.x, 0.0), lo, hi)).a, Texel(tex, clamp(uv - vec2(u_px.x, 0.0), lo, hi)).a),\n                min(Texel(tex, clamp(uv + vec2(0.0, u_px.y), lo, hi)).a, Texel(tex, clamp(uv - vec2(0.0, u_px.y), lo, hi)).a));\n  return vec4(color.rgb, color.a * step(0.5, t.a - n));\n}\n")

		s9 = ok and res or false
	end

	return s9 or nil
end

local function fn29(lg, shader, img, quads, a1, a2, a3, scale, a4, a5, a6, a7)
	if not shader or a7 <= 0.003 then
		return
	end

	lg.setShader(shader)

	if shader == s9 then
		local qx, qy, qw, qh = quads:getViewport()
		local imgW, imgH = img:getDimensions()

		shader:send("u_rect", {
			qx / imgW,
			qy / imgH,
			qw / imgW,
			qh / imgH
		})
		shader:send("u_px", {
			1 / imgW,
			1 / imgH
		})
	end

	lg.setColor(a6[1], a6[2], a6[3], min(1, a7))
	lg.draw(img, quads, a1, a2, 0, a3, scale, a4, a5)
	lg.setShader()
end

local function fn30(bf, a1)
	local allySize32 = bf.ui and bf.ui.battle and bf.ui.battle.allySize32 or 64
	local v1
	local v2
	local v3
	local v4

	if bf.entitySpriteBoundsWorld then
		v1, v2, v3, v4 = bf:entitySpriteBoundsWorld(a1, allySize32, true)
	end

	local weight

	weight, v4 = v3 or allySize32 * 0.45, v4 or allySize32 * 0.6

	local v5

	v5, v2 = v1 or (a1.x or 0) - weight * 0.5, v2 or (a1.y or 0) - v4 * 0.5

	local v6 = v2 + v4
	local v7, v8 = cosmic_pressure.unitScale(a1)

	return {
		x = v5 + weight * 0.5,
		foot = v6,
		top = v6 - v4 * v8,
		h = v4,
		w = weight,
		cy = v6 - v4 * v8 * 0.5
	}
end

local function isUnitAlive(unit)
	return unit and unit.alive ~= false and not unit.dying and (tonumber(unit.hp) or 1) > 0
end

local function fn31(bf)
	local list = {}

	for i, unit in ipairs(bf.enemies or {}) do
		if M.isSovereign(unit) and isUnitAlive(unit) and unit._cosmicPressureState and M.hides(fn2(unit)) then
			list[#list + 1] = unit
		end
	end

	if #list == 0 then
		return nil
	end

	local list2 = {}
	local list3 = {}

	for j, unit2 in ipairs(bf.allies or {}) do
		if isUnitAlive(unit2) and not unit2._venomMawSwallowed and not unit2.isUndyingSoul then
			if not unit2._cosmicPressure then
				list3[#list3 + 1] = unit2
			else
				list2[#list2 + 1] = unit2
			end
		end
	end

	if #list2 == 0 then
		list3 = {}
	end

	return list, list2, list3
end

M.scene = fn31

local function fn32(a1)
	local list = {}

	for i, item in ipairs(a1) do
		local v1

		for j, item2 in ipairs(list) do
			if abs(item2.y - item.foot) < 24 then
				v1 = item2
			end
		end

		if v1 then
			v1.x0, v1.x1 = min(v1.x0, item.x), max(v1.x1, item.x)
		else
			list[#list + 1] = {
				y = item.foot,
				x0 = item.x,
				x1 = item.x
			}
		end
	end

	return list
end

local function fn33(a1)
	local v1 = 0
	local v2 = 0

	for i, item in ipairs(a1) do
		v1, v2 = v1 + item.x, v2 + item.foot
	end

	return v1 / max(1, #a1), v2 / max(1, #a1)
end

local function fn34(bf, unit)
	local v1 = max(1, floor((bf.ui and bf.ui.battle and bf.ui.battle.allySize32 or 32) / 32 + 0.5))
	local v2 = (unit.facing or -1) < 0 and -1 or 1
	local v3, v4 = cosmic_pressure.handAppearance(unit._cosmicPressureState.t, v1)
	local v5 = 0
	local ok, res = pcall(function()
		return require("src.game.combat").stage6_rift.hoverLift(unit, v1)
	end)

	if ok then
		v5 = res or 0
	end

	return (unit.x or 0) + v2 * 50 * v1, (unit.y or 0) - 19 * v1 + v4 - v5, v1, v2
end

local function fn35(lg, unit, a1, a2)
	local cosmicPressureState = unit._cosmicPressureState
	local sovereignAt = unit._sovereignAt
	local shot = M._shot

	if not cosmicPressureState or not sovereignAt or not shot or not shot.image or not shot.quads then
		return
	end

	local v1 = fn6(cosmicPressureState.t)
	local whole = v1.whole

	if whole <= 0.01 then
		return
	end

	local v2 = fn3(cosmicPressureState.t / 0.6)
	local v3 = v1.blow >= 0 and 18 * sin(min(1, v1.blow / 0.5) * pi) or 0
	local frames = shot.frames or #shot.quads

	for i = 0, 3 do
		local v4 = cosmicPressureState.t * 2.4 + i * pi / 2

		if sin(v4) > 0 == a2 then
			local v5 = 26 + 32 * v2 + v3
			local v6 = 10 + 10 * v2 + v3 * 0.3
			local v7 = sovereignAt.x + cos(v4) * v5
			local v8 = sovereignAt.y + 4 + sin(v4) * v6
			local v9 = (floor(cosmicPressureState.t * 14) + i * 2) % frames + 1
			local quads = shot.quads[v9]
			local bounds = shot.bounds and shot.bounds[v9]
			local v10 = bounds and bounds.x + bounds.w / 2 or 11
			local v11 = bounds and bounds.y + bounds.h / 2 or 11
			local v12 = 0.85 + 0.15 * sin(v4)

			if a1 == "crescent_tyranny" then
				for j = 1, 4 do
					local v13 = v4 - j * 0.16

					fn7(lg, sovereignAt.x + cos(v13) * v5, sovereignAt.y + 4 + sin(v13) * v6, 2 * (j < 3 and 2 or 1), 2, 2, j < 2 and s1.neon or j < 4 and s1.ndeep or s1.npurple, whole * (1 - j / 5))
				end
			elseif a1 == "galaxy_press" then
				fn20(lg, v7, v8, 16, 16, s1.violet, 0.45 * whole)

				for k = 1, 5 do
					local v14 = v4 - k * 0.12

					fn20(lg, sovereignAt.x + cos(v14) * v5, sovereignAt.y + 4 + sin(v14) * v6, 6 - k, 6 - k, s1.ice, whole * (0.5 - k * 0.08), true)
				end
			elseif a1 == "star_weight" then
				for i2 = 2, 1, -1 do
					local v15 = v4 - i2 * 0.22

					fn29(lg, fn27(), shot.image, quads, fn5(sovereignAt.x + cos(v15) * v5, 2), fn5(sovereignAt.y + 4 + sin(v15) * v6, 2), 2 * v12, 2 * v12, v10, v11, i2 == 1 and s1.blue or s1.violet, whole * (i2 == 1 and 0.55 or 0.3))
				end
			else
				fn20(lg, v7, v8, 16, 16, s1.violet, 0.4 * whole)
				fn8(lg, v7, v8 - 14, 1, 2, s1.gold, whole * (0.5 + 0.5 * sin(cosmicPressureState.t * 5 + i)))
			end

			lg.setColor(1, 1, 1, whole)
			lg.draw(shot.image, quads, floor(v7 + 0.5), floor(v8 + 0.5), 0, 2 * v12, 2 * v12, v10, v11)
		end
	end
end

function s3.drawGround(bf)
	if not bf or not love or not love.graphics then
		return
	end

	local v1, v2 = fn31(bf)

	if not v1 then
		return
	end

	local unit = v1[1]
	local v3 = fn2(unit)
	local v4 = fn6(unit._cosmicPressureState.t)
	local lg = love.graphics
	local v5 = 2
	local v6 = {}

	for i, item in ipairs(v2) do
		v6[i] = fn30(bf, item)
	end

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	if v3 == "star_weight" and #v6 > 0 then
		local CosmicSovereignSkill = bf.assets and bf.assets.projectiles and bf.assets.projectiles.CosmicSovereignSkill

		if CosmicSovereignSkill and CosmicSovereignSkill.image then
			local v7, v8, v9, v10 = fn34(bf, unit)
			local v11, v12 = fn33(v6)
			local v13 = min(7, 1 + floor(v4.t / s5))
			local v14 = max(v4.descend, v4.hold) * (1 - v4.release)

			fn29(lg, fn27(), CosmicSovereignSkill.image, CosmicSovereignSkill.quads[v13], fn5(v11, v5), fn5(v12 + 6, v5), 2 * v9 * v10, 0.8 * v9, 24, 40, s1.navy, 0.42 * v14)
		end
	elseif v3 == "cosmic_hand" and #v6 > 0 then
		local v15, v16 = fn33(v6)
		local v17 = max(v4.descend * 0.8, v4.hold) * (1 - v4.release)

		fn20(lg, v15, v16, 120 * (0.4 + 0.6 * v4.descend), 28, s1.navy, 0.45 * v17)
		fn21(lg, v15, v16, 104 * (0.4 + 0.6 * v4.descend), 24, s1.lilac, 0.6 * v17)
	end

	for j, item2 in ipairs(v6) do
		if v3 == "galaxy_press" then
			local v18 = max(v4.descend * 0.7, v4.hold) * (1 - v4.release)

			fn20(lg, item2.x, item2.foot - 2, 40, 12, s1.navy, 0.5 * v18)
			fn20(lg, item2.x, item2.foot - 2, 30, 9, s1.violet, 0.6 * v18)
			fn21(lg, item2.x, item2.foot - 2, 32, 9, s1.lilac, 0.8 * v18)
			fn21(lg, item2.x, item2.foot - 2, 20 + 6 * sin(v4.t * 2 + j), 6, s1.ice, 0.5 * v18)
		elseif v3 == "star_weight" then
			if v4.blow >= 0 and v4.blow < 0.45 then
				local v19 = min(4, floor(v4.blow / 0.08))
				local v20 = 14 + 9 * v19
				local v21 = 4 + 2.5 * v19
				local v22 = max(12, floor((v20 + v21) * 0.9))

				lg.setColor(s1.ice[1], s1.ice[2], s1.ice[3], 0.95 * (1 - v19 / 5))

				for k = 0, v22 - 1, 2 do
					local v23 = k / v22 * 2 * pi

					lg.rectangle("fill", fn5(item2.x + cos(v23) * v20, v5), fn5(item2.foot - 2 + sin(v23) * v21, v5), v5, v5)
				end
			end

			local v24 = v4.hold * (1 - v4.release)

			if v24 > 0.01 then
				for i2 = -1, 1, 2 do
					local v25 = item2.x
					local v26 = item2.foot - 1

					for i3 = 1, 6 do
						v25 = v25 + i2 * 3
						v26 = v26 + (i3 % 2 == 0 and v5 or -v5) * 0.5

						fn7(lg, v25, v26, v5, v5, v5, s1.ink, 0.8 * v24)
					end
				end
			end
		elseif v3 == "cosmic_hand" then
			local v27 = v4.hold * (1 - v4.release)

			if v27 > 0.01 then
				fn21(lg, item2.x, item2.foot - 2, 22, 7, s1.gold, 0.8 * v27)

				for i4 = 0, 4 do
					local v28 = i4 * 2 * pi / 5 + v4.t * 0.9

					fn8(lg, item2.x + cos(v28) * 21, item2.foot - 2 + sin(v28) * 6, 1, v5, s1.gold, 0.95 * v27)
				end
			end
		elseif v3 == "crescent_tyranny" then
			local v29 = max(v4.descend * 0.6, v4.hold) * (1 - v4.release)

			if v29 > 0.01 then
				local v30 = 22
				local v31 = 6

				for i5 = 0, 27 do
					if i5 % 4 ~= 0 then
						local v32 = i5 / 28 * 2 * pi + v4.t * 0.8
						local v33 = i5 % 4 == 1 and s1.neon or i5 % 4 == 2 and s1.ndeep or s1.npurple

						fn7(lg, item2.x + cos(v32) * v30, item2.foot - 2 + sin(v32) * v31, v5, v5, v5, v33, 0.9 * v29)
					end
				end
			end
		end
	end

	lg.pop()
end

function s3.drawBehind(unit, a1, a2, a3, a4, a5, a6, a7, a8)
	if not M.isSovereign(unit) or not a2 then
		return
	end

	local qx, qy, qw, qh = a2:getViewport()
	local v1 = a3 + (qw * 0.5 - (a7 or 0)) * (a5 or 1)
	local v2 = a4 + (qh * 0.5 - (a8 or 0)) * (a6 or 1)

	unit._sovereignAt = {
		x = v1,
		y = v2,
		crownY = v2 - 18 * abs(a6 or 1)
	}

	local v3 = fn2(unit)
	local cosmicPressureState = unit._cosmicPressureState

	if not M.hides(v3) or not cosmicPressureState or unit.dying or unit.alive == false then
		return
	end

	local v4 = fn6(cosmicPressureState.t)
	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	if v3 == "galaxy_press" or v3 == "cosmic_hand" then
		fn26(lg, v1, v2 + 4, 50 + 30 * v4.descend, cosmicPressureState.t * 0.9, v4.whole)
	elseif v3 == "star_weight" and cosmicPressureState.t < 0.7 then
		local v5 = 2

		for i = 0, 2 do
			local v6 = floor((cosmicPressureState.t - i * 0.14) / 0.08)

			if v6 >= 0 and v6 < 6 then
				local v7 = 22 + 10 * v6
				local v8 = 15 + 6 * v6
				local v9 = max(16, floor((v7 + v8) * 0.9))

				lg.setColor(s1.gold[1], s1.gold[2], s1.gold[3], 0.95 * (1 - v6 / 6))

				for j = 0, v9 - 1, 2 do
					local v10 = j / v9 * 2 * pi

					lg.rectangle("fill", fn5(v1 + cos(v10) * v7, v5), fn5(v2 + sin(v10) * v8, v5), v5, v5)
				end
			end
		end
	elseif v3 == "crescent_tyranny" then
		fn20(lg, v1, v2, 50, 40, s1.navy, 0.35 * v4.whole)
	end

	fn35(lg, unit, v3, false)
	lg.pop()
end

function s3.drawFront(unit, a1, a2, a3, a4, a5, a6, a7, a8)
	if not M.isSovereign(unit) or not a2 then
		return
	end

	local v1 = fn2(unit)
	local cosmicPressureState = unit._cosmicPressureState

	if not M.hides(v1) or not cosmicPressureState or unit.dying or unit.alive == false then
		return
	end

	local sovereignAt = unit._sovereignAt

	if not sovereignAt then
		return
	end

	local v2 = fn6(cosmicPressureState.t)
	local lg = love.graphics
	local v3 = 2

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")
	fn35(lg, unit, v1, true)

	if v1 == "crescent_tyranny" then
		if v2.blow >= 0 and v2.blow < 0.5 then
			fn8(lg, sovereignAt.x, sovereignAt.crownY, floor(2 + 4 * fn3(v2.blow / 0.2) + 0.5), v3, s1.white, 0.55 * (1 - fn3(v2.blow / 0.5)))
			fn9(lg, sovereignAt.x, sovereignAt.crownY, 2, v3, s1.gold, 1 - fn3(v2.blow / 0.5))
		end
	elseif v1 == "cosmic_hand" then
		for i = 0, 5 do
			local v4 = cosmicPressureState.t * 2.2 + i * pi / 3

			fn8(lg, sovereignAt.x + cos(v4) * 60, sovereignAt.y + sin(v4) * 26, 1, v3, s1.gold, 0.9 * v2.whole)
		end

		fn25(lg, sovereignAt.x, sovereignAt.crownY, 14 + 8 * fn3(v2.blow / 0.1) * (1 - fn3(v2.blow / 0.6)), s1.gold, v2.whole)
	elseif v1 == "galaxy_press" then
		fn25(lg, sovereignAt.x, sovereignAt.crownY, 14 + 8 * fn3(v2.blow / 0.1) * (1 - fn3(v2.blow / 0.6)), s1.gold, v2.whole)
	elseif v1 == "star_weight" and v2.blow >= 0 and v2.blow < 0.33 then
		fn10(lg, sovereignAt.x, sovereignAt.crownY - floor(v2.blow / 0.11) * 2, v3, s1.gold, s1.ink, 1)
	end

	lg.pop()
end

function s3.drawProjectile(fx, bf, a1)
	if not fx or fx.asset ~= "CosmicSovereignProjectile" then
		return false
	end

	local CosmicSovereignProjectile = bf and bf.projectiles and bf.projectiles.CosmicSovereignProjectile

	if CosmicSovereignProjectile then
		M._shot = CosmicSovereignProjectile
	end

	local owner = fx.owner
	local v1 = fn2(owner)

	if not M.hides(v1) then
		return false
	end

	if fx.state == "cosmic_impact" and owner and not fx._sovereignBurst then
		fx._sovereignBurst = true

		local sovereignBursts = owner._sovereignBursts or {}

		owner._sovereignBursts = sovereignBursts

		if #sovereignBursts >= 6 then
			table.remove(sovereignBursts, 1)
		end

		sovereignBursts[#sovereignBursts + 1] = {
			x = fx.x or 0,
			y = fx.y or 0,
			at = (owner.spawnT or 0) - (fx._cosmicImpactT or 0),
			ang = atan2(fx.vy or 0, fx.vx or -1),
			seed = #sovereignBursts + floor((fx.x or 0) * 0.37)
		}
	end

	if fx.state == "cosmic_impact" then
		return false
	end

	local lg = love.graphics
	local vx = fx.vx or 0
	local vy = fx.vy or 0
	local dist = sqrt(vx * vx + vy * vy)

	if dist < 1 then
		return false
	end

	local v2 = -vx / dist
	local v3 = -vy / dist
	local v4 = sqrt(((fx.x or 0) - (fx.startX or fx.x or 0))^2 + ((fx.y or 0) - (fx.startY or fx.y or 0))^2)
	local v5 = min(64, v4)
	local v6 = fx.x or 0
	local v7 = fx.y or 0
	local v8 = 2
	local alpha = fx.alpha or 1
	local spawnT = owner and owner.spawnT or 0

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	if v1 == "crescent_tyranny" then
		for i = 1, 12 do
			local v9 = i * 5

			if v9 <= v5 then
				local v10 = i / 12
				local v11 = v10 < 0.3 and s1.neon or v10 < 0.65 and s1.ndeep or s1.npurple
				local sinA = sin(spawnT * 20 + i) * 2.5
				local v12 = v10 < 0.4 and 3 or v10 < 0.7 and 2 or 1

				fn7(lg, v6 + v2 * v9 - v3 * sinA, v7 + v3 * v9 + v2 * sinA, v8 * v12, v8 * v12, v8, v11, alpha * (1 - v10 * 0.7))

				if v10 < 0.4 then
					fn7(lg, v6 + v2 * v9, v7 + v3 * v9 - v8 * 2, v8, v8, v8, s1.white, alpha * 0.7 * (1 - v10))
				end
			end
		end

		fn8(lg, v6, v7, 2, v8, s1.white, 0.4 * alpha)
	elseif v1 == "galaxy_press" then
		fn23(lg, v6, v7, atan2(-v3, -v2), v5 + 14, 22, s1.violet, 0.5 * alpha)
		fn23(lg, v6, v7, atan2(-v3, -v2), v5 + 8, 10, s1.ice, 0.85 * alpha)
		fn20(lg, v6, v7, 18, 18, s1.lilac, 0.45 * alpha)

		for j = 1, 5 do
			local v13 = (spawnT * 2.5 + j / 5) % 1

			fn25(lg, v6 + v2 * v5 * v13 + (fn4(j) - 0.5) * 10, v7 + v3 * v5 * v13 + (fn4(j * 3) - 0.5) * 10, 4, s1.gold, alpha * (1 - v13))
		end
	elseif v1 == "star_weight" then
		local frames = CosmicSovereignProjectile and CosmicSovereignProjectile.frames or 8
		local v14 = ((fx.frame or 1) - 1) % frames + 1
		local quads = CosmicSovereignProjectile and CosmicSovereignProjectile.quads and CosmicSovereignProjectile.quads[v14]

		if quads then
			local bounds = CosmicSovereignProjectile.bounds and CosmicSovereignProjectile.bounds[v14]
			local v15 = bounds and bounds.x + bounds.w / 2 or 11
			local v16 = bounds and bounds.y + bounds.h / 2 or 11
			local scale = fx.scale or 2
			local v17 = fx.flipX == true and -abs(scale) or scale

			for k = 3, 1, -1 do
				local v18 = k * 10

				if v18 <= v5 then
					fn29(lg, fn27(), CosmicSovereignProjectile.image, quads, fn5(v6 + v2 * v18, v8), fn5(v7 + v3 * v18, v8), v17, scale, v15, v16, k == 1 and s1.blue or k == 2 and s1.violet or s1.navy, alpha * (k == 1 and 0.6 or k == 2 and 0.4 or 0.25))
				end
			end
		end
	else
		fn23(lg, v6, v7, atan2(-v3, -v2), v5 + 12, 20, s1.violet, 0.45 * alpha)
		fn23(lg, v6, v7, atan2(-v3, -v2), v5 + 6, 8, s1.gold, 0.8 * alpha)

		for i2 = 1, 8 do
			local v19 = i2 * 6

			if v19 <= v5 then
				fn7(lg, v6 + v2 * v19, v7 + v3 * v19, v8 * (i2 < 3 and 2 or 1), v8, v8, i2 < 3 and s1.white or s1.ice, alpha * (1 - i2 / 9))
			end
		end
	end

	lg.pop()

	return false
end

local function fn36(lg, a1, sovereignBursts, a2)
	local v1 = 2
	local blow = min(1, a2 / 0.5)
	local v2 = 1 - fn3(blow)

	if a1 == "crescent_tyranny" then
		fn8(lg, sovereignBursts.x, sovereignBursts.y, floor(2 + 4 * fn3(a2 / 0.15) + 0.5), v1, s1.white, 0.55 * v2)
		fn11(lg, v1, sovereignBursts.x, sovereignBursts.y, 18, 18, -pi * 0.75, pi * 0.9, min(0.99, a2 / 0.45), 1)
		fn11(lg, v1, sovereignBursts.x, sovereignBursts.y, 18, 18, pi * 0.25, pi * 0.9, min(0.99, a2 / 0.45), 1)

		for i = 1, 7 do
			local v3 = sovereignBursts.ang + pi + (i - 4) * 0.45
			local v4 = 4 + 26 * fn3(a2 / 0.4)

			fn7(lg, sovereignBursts.x + cos(v3) * v4, sovereignBursts.y + sin(v3) * v4, v1 * (a2 < 0.2 and 2 or 1), v1, v1, i % 2 == 0 and s1.neon or s1.npurple, v2)
		end
	elseif a1 == "galaxy_press" then
		fn20(lg, sovereignBursts.x, sovereignBursts.y, 24, 24, s1.lilac, 0.55 * v2)
		fn21(lg, sovereignBursts.x, sovereignBursts.y, 8 + 26 * fn3(blow * 1.3), 8 + 26 * fn3(blow * 1.3), s1.ice, 0.75 * v2)
		fn25(lg, sovereignBursts.x, sovereignBursts.y, 16 * (1 - 0.5 * blow), s1.gold, v2)

		for j = 1, 5 do
			local v5 = j * 2 * pi / 5 + sovereignBursts.ang

			fn25(lg, sovereignBursts.x + cos(v5) * 22 * fn3(blow), sovereignBursts.y + sin(v5) * 22 * fn3(blow), 4, s1.ice, v2)
		end
	elseif a1 == "star_weight" then
		if a2 < 0.33 then
			local v6 = floor(a2 / 0.11)

			fn10(lg, sovereignBursts.x, sovereignBursts.y, v1, v6 == 0 and s1.white or s1.ice, s1.ink, 1 - v6 / 3)
		end

		for k = 1, 8 do
			local v7 = k * pi / 4 + pi / 8
			local v8 = 8 + 7 * min(3, floor(a2 / 0.08))

			fn7(lg, sovereignBursts.x + cos(v7) * v8, sovereignBursts.y + sin(v7) * v8, v1, v1, v1, k % 2 == 0 and s1.gold or s1.ice, v2)
		end
	else
		fn20(lg, sovereignBursts.x, sovereignBursts.y, 24, 24, s1.violet, 0.5 * v2)
		fn10(lg, sovereignBursts.x, sovereignBursts.y, v1, s1.gold, s1.white, v2)
		fn21(lg, sovereignBursts.x, sovereignBursts.y, 10 + 26 * fn3(blow * 1.3), 10 + 26 * fn3(blow * 1.3), s1.gold, 0.65 * v2)

		for i2 = 1, 8 do
			local v9 = i2 * pi / 4 + sovereignBursts.ang
			local v10 = 8 + 24 * fn3(a2 / 0.4)

			fn7(lg, sovereignBursts.x + cos(v9) * v10, sovereignBursts.y + sin(v9) * v10, v1, v1, v1, i2 % 2 == 0 and s1.ice or s1.gold, v2)
		end
	end
end

function s3.drawAbove(bf)
	if not bf or not love or not love.graphics then
		return
	end

	local lg = love.graphics
	local CosmicSovereignProjectile = bf.assets and bf.assets.projectiles and bf.assets.projectiles.CosmicSovereignProjectile

	if CosmicSovereignProjectile then
		M._shot = CosmicSovereignProjectile
	end

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	local v1 = 2

	for i, enemy in ipairs(bf.enemies or {}) do
		local v2 = fn2(enemy)

		if M.isSovereign(enemy) and M.hides(v2) and enemy._sovereignBursts then
			local spawnT = enemy.spawnT or 0

			for j = #enemy._sovereignBursts, 1, -1 do
				local sovereignBursts = enemy._sovereignBursts[j]
				local v3 = spawnT - sovereignBursts.at

				if v3 > 0.6 or v3 < -1 then
					table.remove(enemy._sovereignBursts, j)
				elseif v3 >= 0 then
					fn36(lg, v2, sovereignBursts, v3)
				end
			end
		end
	end

	local v4, v5, v6 = fn31(bf)

	if not v4 then
		lg.pop()

		return
	end

	local unit = v4[1]
	local v7 = fn2(unit)
	local v8 = fn6(unit._cosmicPressureState.t)
	local v9, v10, v11, v12 = fn34(bf, unit)
	local v13 = {}

	for k, item in ipairs(v5) do
		v13[k] = fn30(bf, item)
	end

	local v14 = fn32(v13)
	local area = bf.area

	if v7 == "galaxy_press" and area then
		local v15 = max(v8.descend, v8.hold) * (1 - v8.release)
		local v16 = area.y + area.h * (0.25 + 0.45 * v8.descend)

		fn20(lg, area.x + area.w * 0.5, area.y, area.w * 0.75, v16 - area.y, s1.navy, 0.32 * v15)
		fn20(lg, area.x + area.w * 0.5, area.y, area.w * 0.6, (v16 - area.y) * 0.8, s1.violet, 0.22 * v15)

		if v8.hold > 0.01 or v8.descend > 0.5 then
			for i2 = 1, 28 do
				local v17 = area.x + fn4(i2 * 1.3) * area.w
				local v18 = (v8.t * (0.45 + 0.3 * fn4(i2)) + fn4(i2 * 2.7)) % 1
				local v19 = area.y + 20 + v18 * (area.h - 40)

				fn25(lg, v17, v19, 3 + 2 * fn4(i2 * 5), i2 % 3 == 0 and s1.gold or s1.ice, 0.8 * v15 * sin(v18 * pi))
			end
		end

		if v8.blow >= 0 and v8.blow < 0.9 then
			local blow = v8.blow / 0.9

			for i3, item2 in ipairs(v14) do
				fn21(lg, v9, item2.y, 30 + 300 * fn3(blow), 6 + 20 * fn3(blow), s1.ice, 0.7 * (1 - blow))
				fn21(lg, v9, item2.y, 20 + 220 * fn3(blow), 4 + 14 * fn3(blow), s1.lilac, 0.55 * (1 - blow))
			end
		end
	elseif v7 == "crescent_tyranny" and v8.blow >= 0 and v8.blow < 0.7 then
		local blow2 = v8.blow
		local v20 = fn3(blow2 / 0.25)
		local v21 = 1 - fn3((blow2 - 0.3) / 0.4)

		for i4, item3 in ipairs(v14) do
			local v22 = v9
			local v23 = item3.x0 - 40
			local v24 = floor(abs(v22 - v23) / 4)

			for i5 = 0, floor(v24 * v20) do
				local v25 = v22 + (v23 - v22) * i5 / max(1, v24)
				local v26 = item3.y - 1 + (floor(i5 / 3) % 2 == 0 and 0 or -v1)

				fn7(lg, v25, v26, v1 * 2, v1, v1, i5 % 5 == 0 and s1.white or s1.neon, v21)

				if i5 % 2 == 0 then
					fn7(lg, v25, v26 + v1, v1 * 2, v1, v1, s1.ndeep, v21 * 0.8)
				end
			end

			local v27 = v22 + (v23 - v22) * v20

			for i6 = 1, 5 do
				local v28 = (blow2 * 2 + i6 / 5) % 1

				fn7(lg, v27 + (fn4(i6 + i4) - 0.5) * 14, item3.y - 4 - 24 * v28, v1, v1, v1, i6 % 2 == 0 and s1.neon or s1.npurple, v21 * (1 - v28))
			end
		end
	elseif v7 == "cosmic_hand" and #v13 > 0 then
		local CosmicSovereignSkill = bf.assets and bf.assets.projectiles and bf.assets.projectiles.CosmicSovereignSkill

		if CosmicSovereignSkill and CosmicSovereignSkill.image then
			local v29, v30 = fn33(v13)
			local v31 = min(7, 1 + floor(v8.t / s5))
			local quads = CosmicSovereignSkill.quads[v31]
			local scale = v11 * 2
			local whole = v8.whole

			lg.setColor(1, 1, 1, 0.42 * whole)
			lg.draw(CosmicSovereignSkill.image, quads, floor(v29 + 0.5), floor(v30 + 6), 0, scale * v12, scale, 24, 47)
			fn29(lg, fn27(), CosmicSovereignSkill.image, quads, floor(v29 + 0.5), floor(v30 + 6), scale * v12, scale, 24, 47, s1.lilac, 0.18 * whole)
			fn29(lg, fn28(), CosmicSovereignSkill.image, quads, floor(v29 + 0.5), floor(v30 + 6), scale * v12, scale, 24, 47, s1.ice, 0.85 * whole)
		end
	end

	for i7, item4 in ipairs(v13) do
		local v32 = i7 * 7.3

		if v7 == "crescent_tyranny" then
			if v8.descend > 0 and v8.blow < 0 then
				for i8 = 0, 2 do
					local v33 = (floor(v8.t / 0.08) + i8) % 4
					local v34 = item4.top - 40 + v33 * 8 + i8 * 2
					local v35 = v8.descend * (1 - v33 / 4)

					for i9 = -4, 4 do
						fn7(lg, item4.x + i9 * v1, v34 - abs(i9) * v1, v1, v1 * 2, v1, i8 == 0 and s1.white or s1.neon, v35)
					end
				end
			end

			if v8.blow >= 0 and v8.blow < 0.55 then
				local blow3 = v8.blow

				fn8(lg, item4.x, item4.foot - 6, floor(2 + 4 * fn3(blow3 / 0.15) + 0.5), v1, s1.white, 0.55 * (1 - fn3(blow3 / 0.5)))
				fn11(lg, v1, item4.x, item4.foot - 3, 32, 6, pi * 0.5, pi * 0.95, min(0.99, blow3 / 0.5), 1)
				fn11(lg, v1, item4.x, item4.foot - 3, 32, 6, pi * 0.5, -pi * 0.95, min(0.99, blow3 / 0.5), 1)

				for i10 = 1, 6 do
					local v36 = -pi * 0.5 + (i10 - 3.5) * 0.45
					local v37 = 4 + 28 * fn3(blow3 / 0.4)

					fn7(lg, item4.x + cos(v36) * v37, item4.foot - 6 + sin(v36) * v37 + 30 * blow3 * blow3, v1 * 2, v1, v1, i10 % 2 == 0 and s1.neon or s1.npurple, 1 - fn3(blow3 / 0.5))
				end
			end

			local v38 = v8.hold * (1 - v8.release)

			if v38 > 0.01 then
				local v39 = max(14, item4.w * 0.7)
				local v40 = item4.top - 4

				for i11 = -v39, v39, v1 do
					fn7(lg, item4.x + i11, v40, v1, v1 * 2, v1, s1.neon, v38)
				end

				fn7(lg, item4.x - v39, v40 + 4, v1 * 2, 8, v1, s1.ndeep, v38)
				fn7(lg, item4.x + v39, v40 + 4, v1 * 2, 8, v1, s1.ndeep, v38)
				fn7(lg, item4.x, v40 - 4, v1 * 5, v1, v1, s1.white, 0.5 * v38)
				fn9(lg, item4.x, v40 - 6, 1, v1, s1.gold, v38)

				for i12 = 1, 4 do
					local v41 = (v8.t * 0.9 + i12 / 4 + v32) % 1

					fn7(lg, item4.x + (fn4(i12 + v32) - 0.5) * v39 * 2, v40 - 30 + 26 * v41, v1, v1 * 2, v1, s1.npurple, v38 * (1 - v41))
				end
			end

			if v8.release > 0 and v8.release < 1 then
				local v42 = max(14, item4.w * 0.7)

				for i13 = 0, 7 do
					fn7(lg, item4.x - v42 + i13 * v42 * 2 / 7, item4.top - 4 - 26 * v8.release + i13 % 2 * 4, v1, v1, v1, i13 % 2 == 0 and s1.neon or s1.ndeep, 1 - v8.release)
				end
			end
		elseif v7 == "galaxy_press" then
			if v8.descend > 0 then
				local v43 = v8.descend * (1 - v8.release)

				fn22(lg, v9, v10, item4.x, item4.top - 6, 12, s1.violet, 0.3 * v43)
				fn22(lg, v9, v10, item4.x, item4.top - 6, 4, s1.ice, 0.6 * v43)

				for i14 = 0, 1 do
					local t = (v8.t * 1.2 + i7 * 0.3 + i14 * 0.5) % 1

					fn25(lg, lerp(v9, item4.x, t), lerp(v10, item4.top - 6, t), 5, s1.ice, v43 * sin(t * pi))
				end
			end

			if v8.blow < 0.1 then
				for i15 = 0, 2 do
					local v44 = (v8.t * 1.6 + i15 / 3) % 1

					fn21(lg, item4.x, item4.top - 36 + 32 * v44, 22 - 8 * v44, 7 - 3 * v44, s1.lilac, 0.8 * v8.descend * sin(v44 * pi))
				end
			end

			if v8.blow >= 0 and v8.blow < 0.7 then
				local v45 = v8.blow / 0.7

				fn21(lg, item4.x, item4.foot - 2, 12 + 44 * fn3(v45 * 1.3), 4 + 12 * fn3(v45 * 1.3), s1.ice, 0.85 * (1 - v45))
				fn20(lg, item4.x, item4.foot - 4, 26, 12, s1.gold, 0.5 * (1 - fn3(v45 * 2)), true)
			end

			local v46 = v8.hold * (1 - v8.release)

			if v46 > 0.01 then
				for i16 = 1, 6 do
					local v47 = (v8.t * 0.8 + i16 / 6 + v32) % 1
					local v48 = i16 * 1.3 + v47 * 4
					local v49 = 28 * (1 - v47)

					fn25(lg, item4.x + cos(v48) * v49, item4.foot - 4 + sin(v48) * v49 * 0.35 - 18 * (1 - v47), 4, s1.ice, v46 * sin(v47 * pi))
				end
			end

			if v8.release > 0 and v8.release < 1 then
				for i17 = 1, 4 do
					fn25(lg, item4.x + (i17 - 2.5) * 7, item4.top - 24 * v8.release - i17 * 3, 5, s1.gold, 1 - v8.release)
				end
			end
		elseif v7 == "star_weight" then
			local v50 = item4.top - 2
			local v51

			if v8.blow < 0 then
				v51 = v50 - 48 + floor(v8.descend * 3 + 1e-06) * 16
			elseif v8.release > 0 then
				v51 = v50 - min(2, floor(v8.release * 3)) * 14
			else
				v51 = v50 + (floor(v8.t / 0.3) % 2 == 0 and 0 or -v1)
			end

			local v52 = max(v8.descend, v8.hold) * (v8.release > 0.66 and 0 or 1)

			if v52 > 0.01 then
				local v53 = 24

				fn7(lg, item4.x, v51 - 8, v53 + 2 * v1, 18, v1, s1.ink, v52)
				fn7(lg, item4.x, v51 - 8, v53, 14, v1, s1.blue, v52)
				fn7(lg, item4.x, v51 - 9, v53, 4, v1, s1.gold, v52)
				fn7(lg, item4.x, v51 - 11, v53, 2, v1, s1.ochre, v52)
				fn7(lg, item4.x + v53 * 0.25, v51 - 4, v53 * 0.4, 2, v1, s1.deep, v52)
				fn7(lg, item4.x, v51 - 19, 10, 6, v1, s1.ink, v52)
				fn7(lg, item4.x, v51 - 19, 4, 2, v1, s1.ice, v52)

				local v54 = item4.x - v53 * 0.5 + floor(v8.t / 0.1) % 9 * v1 * 1.3

				fn7(lg, v54, v51 - 9, v1, 2 * v1, v1, s1.white, v52 * 0.9)
			end

			if v8.blow >= 0 and v8.blow < 0.45 then
				local v55 = min(4, floor(v8.blow / 0.08))

				for i18 = -1, 1, 2 do
					local v56 = item4.x + i18 * (12 + v55 * 8)

					fn7(lg, v56, item4.foot - 5 - v55 * 2, 8 - v55, 6, v1, s1.white, 1 - v55 / 5)
					fn7(lg, v56 + i18 * 6, item4.foot - 10 - v55 * 3, 6 - v55, 4, v1, s1.ice, 1 - v55 / 5)
				end
			end
		else
			local v57 = v8.hold * (1 - v8.release)

			if v57 > 0.01 then
				fn10(lg, item4.x, item4.top - 12 + 2 * sin(v8.t * 3 + i7), v1, s1.gold, s1.white, v57)
			end

			if v8.blow >= 0 and v8.blow < 0.6 then
				local v58 = v8.blow / 0.6

				fn21(lg, item4.x, item4.foot - 2, 12 + 34 * fn3(v58 * 1.3), 4 + 10 * fn3(v58 * 1.3), s1.gold, 0.85 * (1 - v58))
				fn20(lg, item4.x, item4.foot - 4, 26, 12, s1.lilac, 0.5 * (1 - fn3(v58 * 2)))
			end
		end
	end

	if v7 == "cosmic_hand" and #v13 > 0 and v8.blow >= 0 and v8.blow < 0.8 then
		local v59, v60 = fn33(v13)
		local blow4 = v8.blow / 0.8

		fn21(lg, v59, v60, 30 + 130 * fn3(blow4 * 1.2), 8 + 30 * fn3(blow4 * 1.2), s1.ice, 0.75 * (1 - blow4))

		for i19 = 0, 13 do
			local v61 = i19 * pi / 7

			fn8(lg, v59 + cos(v61) * (24 + 110 * fn3(blow4)), v60 + sin(v61) * (6 + 28 * fn3(blow4)), 1, v1, s1.gold, 1 - blow4)
		end
	end

	local v62 = max(v8.descend, v8.hold) * (1 - v8.release)

	for i20, item5 in ipairs(v6) do
		local v63 = fn30(bf, item5)

		if v62 > 0.01 then
			if v7 == "crescent_tyranny" then
				fn13(lg, v63.x, v63.top - 12, v1, s1.gold, s1.ochre, v62)

				local v64 = floor(v63.h * 0.5 / v1) + 3

				for i21, item6 in ipairs({
					{
						-1,
						-1
					},
					{
						1,
						-1
					},
					{
						-1,
						1
					},
					{
						1,
						1
					}
				}) do
					local v65 = fn5(v63.x, v1) + item6[1] * v64 * v1
					local v66 = fn5(v63.cy, v1) + item6[2] * v64 * v1

					fn7(lg, v65, v66, v1, v1, v1, s1.gold, v62)
					fn7(lg, v65 - item6[1] * v1, v66, v1, v1, v1, s1.gold, v62)
					fn7(lg, v65, v66 - item6[2] * v1, v1, v1, v1, s1.gold, v62)
				end
			elseif v7 == "galaxy_press" then
				fn24(lg, v63.x, v63.top - 60, v63.foot, 30, s1.gold, 0.28 * v62)
				fn20(lg, v63.x, v63.cy, v63.w * 0.9 + 8, v63.h * 0.6, s1.gold, 0.3 * v62, true)

				for i22 = 0, 1 do
					local v67 = v8.t * 2.4 + i22 * pi

					fn25(lg, v63.x + cos(v67) * 16, v63.top - 8 + sin(v67) * 5, 7, s1.gold, v62)
				end
			elseif v7 == "star_weight" then
				fn13(lg, v63.x, v63.top - 10 - floor(v8.t / 0.25) % 2 * v1, v1, s1.gold, s1.ink, v62)

				local v68 = floor(v8.t / 0.2) % 3

				fn7(lg, v63.x + (v68 - 1) * 12, v63.top - 2 - v68 * 3, v1, v1, v1, s1.gold, v62)
			else
				fn24(lg, v63.x, v63.top - 70, v63.foot, 34, s1.gold, 0.32 * v62)
				fn24(lg, v63.x, v63.top - 60, v63.foot, 12, s1.white, 0.32 * v62)
				fn13(lg, v63.x, v63.top - 12, v1, s1.gold, s1.ochre, v62)
			end
		end
	end

	lg.pop()
end

local s10 = {
	starfall_rift = true,
	colossus = true,
	celestial_halo = true,
	blade_crown = true,
	sovereign_hand = true
}

M.NEW = s10

local s11 = {}

local function fn37(lg, bf, a1, a2, a3, a4)
	local CosmicSovereignSkill = bf.assets and bf.assets.projectiles and bf.assets.projectiles.CosmicSovereignSkill

	if not CosmicSovereignSkill or not CosmicSovereignSkill.image or not (#a2 > 0) then
		return
	end

	local v1, v2 = fn33(a2)
	local v3 = min(7, 1 + floor(a1.t / s5))
	local quads = CosmicSovereignSkill.quads[v3]
	local scale = a3 * 2
	local whole = a1.whole

	lg.setColor(1, 1, 1, 0.42 * whole)
	lg.draw(CosmicSovereignSkill.image, quads, floor(v1 + 0.5), floor(v2 + 6), 0, scale * a4, scale, 24, 47)
	fn29(lg, fn27(), CosmicSovereignSkill.image, quads, floor(v1 + 0.5), floor(v2 + 6), scale * a4, scale, 24, 47, s1.lilac, 0.18 * whole)
	fn29(lg, fn28(), CosmicSovereignSkill.image, quads, floor(v1 + 0.5), floor(v2 + 6), scale * a4, scale, 24, 47, s1.ice, 0.85 * whole)
end

M.greatHand = fn37

local function fn38(lg, bf, a1, a2)
	local sovereignSprite = a1._sovereignSprite
	local sovereignAt = a1._sovereignAt
	local area = bf.area

	if not sovereignSprite or not sovereignAt or not sovereignSprite.quad then
		return
	end

	local v1 = fn3(a2.t / 0.6) * (1 - fn3((a2.t - 2.45) / 0.5))

	if v1 <= 0.01 then
		return
	end

	local v2 = 1.7
	local v3 = sovereignSprite.sx * v2
	local scale = sovereignSprite.sy * v2
	local qx, qy, qw, qh = sovereignSprite.quad:getViewport()
	local v4 = area and area.x + area.w * 0.46 or sovereignAt.x - 120
	local v5 = (area and area.y + 80 or sovereignAt.y - 40) + 22 * (1 - fn3(a2.t / 0.7))

	fn20(lg, v4, v5, 130, 100, s1.navy, 0.45 * v1)
	fn20(lg, v4, v5 - 6, 90, 76, s1.violet, 0.32 * v1)
	lg.setColor(1, 1, 1, 0.34 * v1)
	lg.draw(sovereignSprite.image, sovereignSprite.quad, v4, v5, 0, v3, scale, qw / 2, qh / 2)
	fn29(lg, fn27(), sovereignSprite.image, sovereignSprite.quad, v4, v5, v3, scale, qw / 2, qh / 2, s1.violet, 0.16 * v1)
	fn29(lg, fn28(), sovereignSprite.image, sovereignSprite.quad, v4, v5, v3, scale, qw / 2, qh / 2, s1.ice, 0.85 * v1)

	local v6 = v4 + (25.5 - qw / 2) * v3
	local v7 = v5 + (26.5 - qh / 2) * scale
	local v8 = a2.blow >= 0 and fn3(a2.blow / 0.1) * (1 - fn3((a2.blow - 0.1) / 0.5)) or 0
	local v9 = 0.8 + 0.2 * sin(a2.t * 3)

	fn20(lg, v6, v7, 30 + 24 * v8, 30 + 24 * v8, s1.lilac, (0.4 + 0.2 * v8) * v1 * v9)
	fn25(lg, v6, v7, 16 + 14 * v8, s1.ice, v1)

	local v10 = v5 + (14 - qh / 2) * scale

	for i = -1, 1, 2 do
		fn20(lg, v4 + (24.5 - qw / 2) * v3 + i * 7, v10, 9, 4, s1.gold, 0.7 * v1 * v9)
		fn20(lg, v4 + (24.5 - qw / 2) * v3 + i * 7, v10, 4, 2, s1.white, 0.5 * v1 * v9, true)
	end
end

local function fn39(lg, unit, a1, a2)
	local sovereignAt = unit._sovereignAt
	local shot = M._shot

	if not sovereignAt or not shot or not shot.image or not shot.quads then
		return
	end

	local whole = a1.whole

	if whole <= 0.01 then
		return
	end

	local v1 = 2
	local v2 = fn3(a1.t / 0.7)
	local v3 = a1.blow >= 0 and 18 * sin(min(1, a1.blow / 0.6) * pi) or 0
	local v4 = 44 + 66 * v2 + v3
	local v5 = 16 + 26 * v2 + v3 * 0.35
	local v6 = sovereignAt.y + 6

	for i = 0, 47 do
		local v7 = i / 48 * 2 * pi - a1.t * 0.5

		if sin(v7) > 0 == a2 and i % 2 == 0 then
			fn7(lg, sovereignAt.x + cos(v7) * v4, v6 + sin(v7) * v5, v1, v1, v1, i % 4 == 0 and s1.gold or s1.ice, 0.6 * whole)
		end
	end

	local frames = shot.frames or #shot.quads

	for j = 0, 7 do
		local v8 = -a1.t * 1.5 + j * pi / 4

		if sin(v8) > 0 == a2 then
			local v9 = sovereignAt.x + cos(v8) * v4
			local v10 = v6 + sin(v8) * v5
			local v11 = 0.85 + 0.15 * sin(v8)
			local v12 = (floor(a1.t * 14) + j) % frames + 1
			local quads = shot.quads[v12]
			local bounds = shot.bounds and shot.bounds[v12]
			local v13 = bounds and bounds.x + bounds.w / 2 or 11
			local v14 = bounds and bounds.y + bounds.h / 2 or 11

			fn20(lg, v9, v10, 18, 18, s1.violet, 0.45 * whole)
			lg.setColor(1, 1, 1, whole)
			lg.draw(shot.image, quads, floor(v9 + 0.5), floor(v10 + 0.5), 0, 2 * v11, 2 * v11, v13, v14)

			local v15 = 0.5 + 0.5 * sin(a1.t * 4 + j * 1.3)

			fn8(lg, v9, v10 - 16, 1, v1, s1.gold, whole * (0.35 + 0.6 * v15))

			if a1.blow >= 0 and a1.blow < 0.6 then
				local v16 = fn3(a1.blow / 0.1) * (1 - fn3((a1.blow - 0.1) / 0.5))

				fn8(lg, v9, v10, 3, v1, s1.white, 0.55 * v16 * whole)
				fn9(lg, v9, v10, 1, v1, s1.gold, v16 * whole)
			end
		end
	end
end

local function fn40(lg, a1, a2)
	local sovereignAt = a1._sovereignAt

	if not sovereignAt then
		return
	end

	local whole = a2.whole

	if whole <= 0.01 then
		return
	end

	local v1 = 2
	local v2 = sovereignAt.x
	local v3 = sovereignAt.y - 8
	local v4 = fn3(a2.t / 0.6)
	local v5 = a2.blow >= 0 and fn3(a2.blow / 0.12) * (1 - fn3((a2.blow - 0.12) / 0.6)) or 0

	fn20(lg, v2, v3, 150 * v4, 150 * v4, s1.navy, 0.32 * whole)
	fn20(lg, v2, v3, 96 * v4, 96 * v4, s1.violet, 0.3 * whole)

	for i = 0, 13 do
		local v6 = a2.t * 0.18 + i * 2 * pi / 14
		local v7 = (110 + 50 * fn4(i + 1)) * v4 + 50 * v5
		local v8 = i % 3 == 0 and s1.gold or i % 3 == 1 and s1.ice or s1.lilac

		fn23(lg, v2, v3, v6 + pi, v7, 16 + 10 * fn4(i * 3 + 1), v8, (0.28 + 0.1 * v5) * whole)
	end

	for j, item in ipairs({
		58,
		88,
		118
	}) do
		local v9 = item * v4

		fn21(lg, v2, v3, v9, v9, j == 1 and s1.gold or j == 2 and s1.ice or s1.lilac, (0.55 - j * 0.1) * whole)
	end

	for k = 0, 11 do
		local v10 = -a2.t * 0.6 + k * pi / 6

		fn8(lg, v2 + cos(v10) * 88 * v4, v3 + sin(v10) * 88 * v4, 1, v1, s1.gold, 0.85 * whole)
	end

	for i2 = 0, 7 do
		local v11 = a2.t * 0.4 + i2 * pi / 4

		fn25(lg, v2 + cos(v11) * 118 * v4, v3 + sin(v11) * 118 * v4, 6, s1.ice, 0.8 * whole)
	end

	if a2.blow >= 0 and a2.blow < 1 then
		local blow = a2.blow

		fn21(lg, v2, v3, 40 + 230 * fn3(blow), 40 + 230 * fn3(blow), s1.ice, 0.5 * (1 - blow))
	end
end

local function fn41(a1)
	return fn3(a1.t / 0.8) * (1 - fn3((a1.t - 2.45) / 0.45))
end

local function fn42(bf, a1, unit)
	local area = bf.area

	return #a1 > 0 and fn33(a1) or (unit.x or 0) - 140, (area and area.y or 0) + 80
end

local function fn43(lg, bf, a1, a2, a3)
	local v1 = fn41(a2)

	if v1 <= 0.01 then
		return
	end

	local v2 = 2
	local v3, v4 = fn42(bf, a3, a1)
	local v5 = 170 * v1
	local v6 = 34 * v1
	local v7 = floor(v5 / v2)

	for i = 0, 1 do
		for j = -v7, v7 do
			local v8 = j / max(1, v7)
			local v9 = v6 * (1 - v8 * v8)^0.6 * (0.65 + 0.35 * fn4(floor((j + 400) / 3)))

			if v2 <= v9 then
				local v10 = fn5(v3 + j * v2, v2)
				local v11 = fn5(v4 - v9, v2)
				local v12 = fn5(v4 + v9 * 0.8, v2)

				if i == 0 then
					lg.setColor(s1.ink[1], s1.ink[2], s1.ink[3], 1)
					lg.rectangle("fill", v10, v11 - 2 * v2, v2, v12 - v11 + 4 * v2)
				else
					lg.setColor(s1.ice[1], s1.ice[2], s1.ice[3], 1)
					lg.rectangle("fill", v10, v11 - v2, v2, v12 - v11 + 2 * v2)
					lg.setColor(0.05, 0.06, 0.2, 1)
					lg.rectangle("fill", v10, v11, v2, v12 - v11)

					if fn4(j * 1.7) > 0.78 then
						local v13 = v11 + floor(fn4(j * 3.1) * max(1, (v12 - v11) / v2)) * v2
						local v14 = 0.5 + 0.5 * sin(a2.t * 3 + j)

						lg.setColor(1, 1, 1, 0.5 + 0.5 * v14)
						lg.rectangle("fill", v10, v13, v2, v2)
					elseif fn4(j * 2.3) > 0.9 then
						lg.setColor(s1.lilac[1], s1.lilac[2], s1.lilac[3], 0.9)
						lg.rectangle("fill", v10, fn5(v4, v2), v2, v2)
					end
				end
			end
		end
	end

	fn20(lg, v3, v4 + v6, v5 * 0.9, 40, s1.violet, 0.35 * v1)
end

local function fn44(lg, bf, unit, a1, a2)
	local v1 = fn41(a1)

	if v1 <= 0.01 or #a2 == 0 then
		return
	end

	local v2 = 2
	local v3, v4 = fn42(bf, a2, unit)
	local v5 = 170 * v1

	for i = 1, 12 do
		local v6 = (a1.t * 0.9 + fn4(i * 1.9)) % 1
		local v7 = floor(v6 * 8) / 8
		local v8 = a2[(i - 1) % #a2 + 1]
		local v9 = v3 + (fn4(i * 2.7) - 0.5) * v5 * 1.4
		local v10 = v9 + (v8.x - v9) * v7
		local v11 = v4 + (v8.top - 6 - v4) * v7
		local v12 = i % 3 == 0 and 2 or 1

		fn9(lg, v10, v11, v12 + 1, v2, s1.ink, v1 * (1 - v7 * 0.5))
		fn9(lg, v10, v11, v12, v2, i % 2 == 0 and s1.gold or s1.ice, v1 * (1 - v7 * 0.5))
	end

	if a1.blow >= 0 and a1.blow < 0.5 then
		local v13 = min(3, floor(a1.blow / 0.1))

		for j = 0, 9 do
			local v14 = j * pi / 5
			local v15 = v3 + cos(v14) * (v5 * 0.5 + v13 * 12)
			local v16 = v4 + sin(v14) * (14 + v13 * 8)

			fn9(lg, v15, v16, 2, v2, s1.ink, 1 - v13 / 4)
			fn9(lg, v15, v16, 1, v2, j % 2 == 0 and s1.white or s1.gold, 1 - v13 / 4)
		end
	end
end

function s11.drawGround(bf)
	local v1, v2 = fn31(bf)

	if not v1 then
		return
	end

	local unit = v1[1]
	local v3 = fn2(unit)
	local v4 = fn6(unit._cosmicPressureState.t)
	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	if v3 == "colossus" then
		fn38(lg, bf, unit, v4)
	elseif v3 == "celestial_halo" then
		fn40(lg, unit, v4)
	elseif v3 == "starfall_rift" then
		local v5 = {}

		for i, item in ipairs(v2) do
			v5[i] = fn30(bf, item)
		end

		fn43(lg, bf, unit, v4, v5)
	end

	lg.pop()
end

function M.note(unit, a1, a2, a3, a4, a5, a6, a7, a8)
	if not unit or not a2 then
		return
	end

	local qx, qy, qw, qh = a2:getViewport()
	local v1 = a3 + (qw * 0.5 - (a7 or 0)) * (a5 or 1)
	local v2 = a4 + (qh * 0.5 - (a8 or 0)) * (a6 or 1)

	unit._sovereignAt = {
		x = v1,
		y = v2,
		crownY = v2 - 18 * abs(a6 or 1)
	}
	unit._sovereignSprite = {
		image = a1,
		quad = a2,
		sx = a5 or 1,
		sy = a6 or 1
	}
end

function s11.drawBehind(unit, a1, a2, a3, a4, a5, a6, a7, a8)
	M.note(unit, a1, a2, a3, a4, a5, a6, a7, a8)

	local v1 = fn2(unit)
	local cosmicPressureState = unit._cosmicPressureState

	if not M.hides(v1) or not cosmicPressureState or unit.dying or unit.alive == false then
		return
	end

	local v2 = fn6(cosmicPressureState.t)
	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	if v1 == "blade_crown" then
		fn39(lg, unit, v2, false)
	end

	fn35(lg, unit, "cosmic_hand", false)
	lg.pop()
end

function s11.drawFront(unit, a1, a2, a3, a4, a5, a6, a7, a8)
	local v1 = fn2(unit)
	local cosmicPressureState = unit._cosmicPressureState

	if not M.hides(v1) or not cosmicPressureState or unit.dying or unit.alive == false or not unit._sovereignAt then
		return
	end

	local v2 = fn6(cosmicPressureState.t)
	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")
	fn35(lg, unit, "cosmic_hand", true)

	if v1 == "blade_crown" then
		fn39(lg, unit, v2, true)
	end

	lg.pop()
end

function s11.drawAbove(bf)
	local CosmicSovereignProjectile = bf.assets and bf.assets.projectiles and bf.assets.projectiles.CosmicSovereignProjectile

	if CosmicSovereignProjectile then
		M._shot = CosmicSovereignProjectile
	end

	local v1, v2 = fn31(bf)

	if not v1 then
		return
	end

	local unit = v1[1]
	local v3 = fn2(unit)
	local v4 = fn6(unit._cosmicPressureState.t)
	local v5, v6, v7, v8 = fn34(bf, unit)
	local v9 = {}

	for i, item in ipairs(v2) do
		v9[i] = fn30(bf, item)
	end

	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")
	fn37(lg, bf, v4, v9, v7, v8)

	if v3 == "starfall_rift" then
		fn44(lg, bf, unit, v4, v9)
	end

	if v3 == "blade_crown" and v4.blow >= 0 and v4.blow < 0.7 and unit._sovereignAt then
		local blow = v4.blow / 0.7

		for j = 0, 15 do
			local v10 = j * pi / 8

			fn8(lg, unit._sovereignAt.x + cos(v10) * (30 + 150 * fn3(blow)), unit._sovereignAt.y + 6 + sin(v10) * (12 + 56 * fn3(blow)), 1, 2, s1.gold, 1 - blow)
		end
	end

	lg.pop()
end

local function fn45(bf)
	for i, enemy in ipairs(bf.enemies or {}) do
		if M.isSovereign(enemy) then
			return fn2(enemy)
		end
	end

	return M.STYLE
end

function M.drawGround(bf)
	if not bf or not love or not love.graphics then
		return
	end

	if s2[fn45(bf)] then
		return s3.drawGround(bf)
	end

	return s11.drawGround(bf)
end

function M.drawBehind(unit, a1, a2, a3, a4, a5, a6, a7, a8)
	if not M.isSovereign(unit) or not a2 then
		return
	end

	if s2[fn2(unit)] then
		return s3.drawBehind(unit, a1, a2, a3, a4, a5, a6, a7, a8)
	end

	return s11.drawBehind(unit, a1, a2, a3, a4, a5, a6, a7, a8)
end

function M.drawFront(unit, a1, a2, a3, a4, a5, a6, a7, a8)
	if not M.isSovereign(unit) or not a2 then
		return
	end

	if s2[fn2(unit)] then
		return s3.drawFront(unit, a1, a2, a3, a4, a5, a6, a7, a8)
	end

	return s11.drawFront(unit, a1, a2, a3, a4, a5, a6, a7, a8)
end

function M.drawProjectile(fx, bf, a1)
	if not fx or fx.asset ~= "CosmicSovereignProjectile" then
		return false
	end

	if s2[fn2(fx.owner)] then
		return s3.drawProjectile(fx, bf, a1)
	end

	local CosmicSovereignProjectile = bf and bf.projectiles and bf.projectiles.CosmicSovereignProjectile

	if CosmicSovereignProjectile then
		M._shot = CosmicSovereignProjectile
	end

	return false
end

function M.drawAbove(bf)
	if not bf or not love or not love.graphics then
		return
	end

	if s2[fn45(bf)] then
		return s3.drawAbove(bf)
	end

	return s11.drawAbove(bf)
end

return M
