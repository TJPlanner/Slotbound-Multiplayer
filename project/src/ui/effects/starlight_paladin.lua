-- Submodule: src.ui.effects.starlight_paladin

local M = {}
local floor = math.floor
local max = math.max
local min = math.min
local sin = math.sin
local cos = math.cos
local pi = math.pi
local abs = math.abs
local sqrt = math.sqrt

local function fn1(a1)
	return {
		(tonumber(a1:sub(1, 2), 16) + 0.25) / 255,
		(tonumber(a1:sub(3, 4), 16) + 0.25) / 255,
		(tonumber(a1:sub(5, 6), 16) + 0.25) / 255
	}
end

local s1 = {
	gold = fn1("F7F757"),
	amber = fn1("DFC76F"),
	ochre = fn1("BFA71F"),
	white = {
		1,
		1,
		1
	},
	lilac = fn1("C68DF7"),
	purple = fn1("9343D9"),
	blue = fn1("7FAEF0"),
	deep = fn1("4275BD"),
	sky = fn1("6098E8"),
	pale = fn1("B5D6DE"),
	ink = fn1("2B2928"),
	grey = fn1("73716F"),
	steel = fn1("8CADC6"),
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
	"star_reaver",
	"constellation",
	"golden_stigma",
	"heavens_seal",
	"plain"
}
M.STYLE = "constellation"
M.RETURN = 0.9

function M.hides(a1)
	return (a1 or M.STYLE) ~= "plain"
end

local function fn2(unit)
	return unit and unit._starlightLook or M.STYLE
end

M.lookOf = fn2

function M.isPaladin(unit)
	if not unit then
		return false
	end

	for i, item in ipairs({
		unit.skin,
		unit.kind
	}) do
		if item == "Starlight Paladin" or item == "별빛 성기사" or item == "별빛 성기사 (Starlight Paladin)" then
			return true
		end
	end

	return false
end

local function fn3(a1)
	a1 = max(0, min(1, a1))

	return a1 * a1 * (3 - 2 * a1)
end

local function fn4(a1)
	local sinA = sin(a1 * 12.9898 + 3.719) * 43758.5453

	return sinA - floor(sinA)
end

local function fn5(a1, a2)
	return floor((tonumber(a1) or 0) / a2 + 0.5) * a2
end

local function fn6(lg, a1, a2, a3, a4, a5, a6, a7)
	if a7 <= 0.01 then
		return
	end

	a3, a4 = max(a5, fn5(a3, a5)), max(a5, fn5(a4, a5))

	lg.setColor(a6[1], a6[2], a6[3], min(1, a7))
	lg.rectangle("fill", fn5(a1 - a3 * 0.5, a5), fn5(a2 - a4 * 0.5, a5), a3, a4)
end

local function fn7(lg, a1, a2, a3, a4, a5, a6)
	if a6 <= 0.01 or a3 < 1 then
		return
	end

	local v1 = (a3 * 2 + 1) * a4

	lg.setColor(a5[1], a5[2], a5[3], min(1, a6))
	lg.rectangle("fill", fn5(a1, a4) - a3 * a4, fn5(a2, a4), v1, a4)
	lg.rectangle("fill", fn5(a1, a4), fn5(a2, a4) - a3 * a4, a4, v1)
end

local function fn8(lg, a1, a2, a3, a4, a5, a6)
	if a6 <= 0.01 then
		return
	end

	lg.setColor(a5[1], a5[2], a5[3], min(1, a6))

	for i = -a3, a3 do
		local v1 = a3 - abs(i)

		lg.rectangle("fill", fn5(a1, a4) - v1 * a4, fn5(a2, a4) + i * a4, (v1 * 2 + 1) * a4, a4)
	end
end

local s2 = {
	"....#....",
	"...###...",
	"#########",
	".#######.",
	"..#####..",
	".###.###.",
	"##.....##"
}

local function fn9(lg, a1, a2, a3, a4, a5, a6, a7)
	if a6 <= 0.01 then
		return
	end

	local count = #s2
	local v1 = #s2[1]
	local v2 = fn5(a1, a3) - floor(v1 / 2) * a3
	local v3 = fn5(a2, a3) - floor(count / 2) * a3

	local function fn36(a8, a9)
		local v6 = s2[a9 + 1]

		return v6 and v6:sub(a8 + 1, a8 + 1) == "#"
	end

	for i = 0, count - 1 do
		for j = 0, v1 - 1 do
			if fn36(j, i) then
				local v4 = not fn36(j - 1, i) or not fn36(j + 1, i) or not fn36(j, i - 1) or not fn36(j, i + 1)

				if v4 or not a7 then
					local v5 = v4 and a5 or a4

					lg.setColor(v5[1], v5[2], v5[3], min(1, a6))
					lg.rectangle("fill", v2 + j * a3, v3 + i * a3, a3, a3)
				end
			end
		end
	end
end

local function fn10(lg, a1, a2, a3, a4, a5, a6, a7, a8, a9)
	if a9 <= 0.01 or a8 >= 1 then
		return
	end

	local v1 = a9 * (1 - a8 * a8)
	local v2 = a6 + a7 * min(1, a8 * 1.7)
	local v3 = a7 * min(0.68, 0.2 + a8 * 0.65)

	for i = 0, 12 do
		local v4 = i / 12
		local v5 = v2 - v4 * v3
		local v6 = a2 + cos(v5) * a4
		local v7 = a3 + sin(v5) * a5
		local v8 = 1 - v4

		if i == 0 and a8 < 0.55 then
			fn7(lg, v6, v7, 2, a1, s1.white, v1)
			fn8(lg, v6, v7, 1, a1, s1.gold, v1 * 0.95)
		else
			local v9 = v8 > 0.45 and 2 or 1
			local v10 = v8 > 0.65 and s1.neon or v8 > 0.3 and s1.ndeep or s1.npurple
			local v11 = v1 * (0.35 + v8 * 0.65)

			fn6(lg, v6, v7, a1 * (v9 + 1), a1 * v9, a1, v10, v11)

			if v8 > 0.4 then
				fn6(lg, v6, v7 - a1, a1 * v9, a1, a1, s1.white, v11 * 0.9)
			end
		end
	end
end

local s3 = {}

local function fn11(a1, a2, a3, distFn)
	if s3[a1] == nil then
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

		s3[a1] = ok and res or false
	end

	return s3[a1] or nil
end

local function fn12()
	return fn11("glow", 64, 64, function(a1, a2)
		return math.exp(-(a1 * a1 + a2 * a2) * 3.2) - 0.04
	end)
end

local function fn13()
	return fn11("beam", 32, 64, function(a1, a2)
		local v1 = (a2 + 1) / 2

		return math.exp(-a1 * a1 * 4.5) * v1 * v1 * (3 - 2 * v1)
	end)
end

local function fn14()
	return fn11("pillar", 32, 64, function(a1, a2)
		local v1 = (a2 + 1) / 2

		return math.exp(-a1 * a1 * 3.5) * fn3(v1 / 0.25)
	end)
end

local function fn15()
	return fn11("ring", 64, 64, function(a1, a2)
		return math.exp(-((math.sqrt(a1 * a1 + a2 * a2) - 0.8) / 0.1)^2)
	end)
end

local function fn16(lg, a1, a2, a3, a4, a5, a6, a7)
	local v1 = fn12()

	if not v1 or a6 <= 0.003 or a3 <= 0 or a4 <= 0 then
		return
	end

	lg.setBlendMode(a7 and "add" or "alpha", "alphamultiply")
	lg.setColor(a5[1], a5[2], a5[3], min(1, a6))
	lg.draw(v1, a1, a2, 0, a3 / 32, a4 / 32, 32, 32)
	lg.setBlendMode("alpha", "alphamultiply")
end

local function fn17(lg, a1, a2, a3, a4, a5, a6)
	local v1 = fn15()

	if not v1 or a6 <= 0.003 or a3 <= 0 then
		return
	end

	lg.setColor(a5[1], a5[2], a5[3], min(1, a6))
	lg.draw(v1, a1, a2, 0, a3 / 25.6, a4 / 25.6, 32, 32)
end

local function fn18(lg, a1, a2, a3, a4, a5, a6, a7)
	local v1 = fn13()

	if not v1 or a7 <= 0.003 or a4 <= 1 then
		return
	end

	lg.setColor(a6[1], a6[2], a6[3], min(1, a7))
	lg.draw(v1, a1, a2, a3 + pi / 2, a5 / 32, a4 / 64, 16, 64)
end

local function fn19(lg, a1, a2, a3, a4, a5)
	fn16(lg, a1, a2, a3, a3 * 0.24, a4, a5)
	fn16(lg, a1, a2, a3 * 0.24, a3, a4, a5)
	fn16(lg, a1, a2, a3 * 0.35, a3 * 0.35, s1.white, a5 * 0.45, true)
end

local s4
local s5

local function fn20()
	if s4 == nil then
		local ok, res = pcall(love.graphics.newShader, "vec4 effect(vec4 color, Image tex, vec2 uv, vec2 sc) {\n  return vec4(color.rgb, color.a * Texel(tex, uv).a);\n}\n")

		s4 = ok and res or false
	end

	return s4 or nil
end

local function fn21()
	if s5 == nil then
		local ok, res = pcall(love.graphics.newShader, "extern vec4 u_rect;\nextern vec2 u_px;\nvec4 effect(vec4 color, Image tex, vec2 uv, vec2 sc) {\n  vec4 t = Texel(tex, uv);\n  if (t.a < 0.01) { discard; }\n  vec2 lo = u_rect.xy + u_px * 0.5;\n  vec2 hi = u_rect.xy + u_rect.zw - u_px * 0.5;\n  float n = min(min(Texel(tex, clamp(uv + vec2(u_px.x, 0.0), lo, hi)).a, Texel(tex, clamp(uv - vec2(u_px.x, 0.0), lo, hi)).a),\n                min(Texel(tex, clamp(uv + vec2(0.0, u_px.y), lo, hi)).a, Texel(tex, clamp(uv - vec2(0.0, u_px.y), lo, hi)).a));\n  return vec4(color.rgb, color.a * step(0.5, t.a - n));\n}\n")

		s5 = ok and res or false
	end

	return s5 or nil
end

local function fn22(lg, shader, img, a1, a2, a3, a4, a5, a6, a7, a8, a9)
	if not shader or a9 <= 0.003 then
		return
	end

	lg.setShader(shader)

	if shader == s5 then
		local qx, qy, qw, qh = a1:getViewport()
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

	lg.setColor(a8[1], a8[2], a8[3], min(1, a9))
	lg.draw(img, a1, a2, a3, 0, a4, a5, a6, a7)
	lg.setShader()
end

local s6 = {
	{
		22,
		27
	},
	{
		22,
		20
	},
	{
		22,
		20
	},
	{
		22,
		20
	},
	{
		16,
		3
	},
	{
		21,
		25
	},
	{
		24,
		25
	},
	{
		25,
		25
	}
}

local function fn23(a1, a2, a3, a4, a5, a6, a7)
	local qx, qy, qw, qh = a1:getViewport()

	return a2 + (qw * 0.5 - (a6 or 0)) * (a4 or 1), a3 + (qh * 0.5 - (a7 or 0)) * (a5 or 1)
end

local function fn24(ally)
	local starlightBodyAt = ally and ally._starlightBodyAt

	if starlightBodyAt then
		return starlightBodyAt.x, starlightBodyAt.y, starlightBodyAt.h or 40
	end

	return tonumber(ally and ally.x) or 0, tonumber(ally and ally.y) or 0, 40
end

local function fn25(ally)
	local v1, v2 = fn24(ally)

	return v1, v2 - 30
end

local function fn26(a1, a2, a3, a4, a5, a6)
	local v1 = a5 * a5 * (3 - 2 * a5)

	return a1 + (a3 - a1) * v1, a2 + (a4 - a2) * v1 - sin(pi * a5) * (a6 or 40)
end

local s7 = 0.55
local s8 = 0.45

local function fn27(lg, a1, a2, a3, a4, a5, a6)
	local v1 = 2

	if a1 == "star_reaver" then
		fn8(lg, a2, a3, a6 and 4 or 3, v1, s1.gold, a4)
		fn8(lg, a2, a3, a6 and 2 or 1, v1, s1.amber, a4)
		fn7(lg, a2, a3, a6 and 6 or 5, v1, s1.white, a4 * 0.9)
		fn6(lg, a2, a3, v1, v1, v1, s1.white, a4)
	elseif a1 == "constellation" then
		fn16(lg, a2, a3, 24, 24, s1.amber, 0.55 * a4)
		fn19(lg, a2, a3, a6 and 21 or 17, s1.gold, a4)
	elseif a1 == "golden_stigma" then
		fn9(lg, a2, a3, v1 * 2, s1.gold, s1.white, a4)
	elseif a1 == "heavens_seal" then
		fn16(lg, a2, a3, 20, 20, s1.gold, 0.45 * a4)
		fn8(lg, a2, a3, 3, v1, s1.gold, a4)
		fn19(lg, a2, a3, a6 and 15 or 12, s1.white, 0.55 * a4)
	end
end

local function fn28(lg, a1, a2, a3)
	for i, item in ipairs(a2) do
		local v1 = 1 - i / (#a2 + 1)

		if a1 == "star_reaver" then
			local v2 = i <= 2 and s1.neon or i <= 4 and s1.ndeep or s1.npurple

			fn6(lg, item[1], item[2], 4, 2, 2, v2, a3 * v1)

			if i % 3 == 0 then
				fn7(lg, item[1], item[2] - 4, 1, 2, s1.gold, a3 * v1)
			end
		elseif a1 == "constellation" then
			fn16(lg, item[1], item[2], 9 * v1 + 3, 9 * v1 + 3, s1.gold, 0.5 * a3 * v1)

			if i % 2 == 0 then
				fn19(lg, item[1] + sin(i * 2.3) * 5, item[2] + cos(i * 1.9) * 5, 4, s1.pale, 0.7 * a3 * v1)
			end
		elseif a1 == "golden_stigma" then
			if i % 2 == 0 then
				fn6(lg, item[1], item[2], 2, 2, 2, i % 4 == 0 and s1.white or s1.gold, a3 * v1)
			end
		elseif a1 == "heavens_seal" then
			local v3 = i <= 3 and s1.gold or i <= 6 and s1.lilac or s1.blue

			fn16(lg, item[1], item[2], 8 * v1 + 3, 8 * v1 + 3, v3, 0.45 * a3 * v1)
		end
	end
end

local function fn29(lg, a1, a2, a3, a4, a5, a6, a7, a8)
	local v1 = a6

	if a1 == "golden_stigma" then
		v1 = floor(a6 * 10) / 10
	end

	local list = {}

	for i = 1, 9 do
		local v2 = v1 - i * 0.04

		if v2 > 0 then
			local v3, v4 = fn26(a2, a3, a4, a5, v2, a8)

			list[#list + 1] = {
				v3,
				v4
			}
		end
	end

	fn28(lg, a1, list, a7)

	local v5, v6 = fn26(a2, a3, a4, a5, v1, a8)

	fn27(lg, a1, v5, v6, a7, a6, true)
end

local function fn30(lg, a1, unit, a2, a3, a4)
	local v1, v2 = fn25(unit)
	local v3 = v2 + sin(a2 * 2.2) * 2 - 6

	if a1 == "star_reaver" then
		fn27(lg, a1, v1, v3, a3, a2, true)

		for i = 0, 1 do
			local v4 = a2 * 3 + i * pi

			fn6(lg, v1 + cos(v4) * 14, v3 + sin(v4) * 5, 6, 2, 2, i == 0 and s1.neon or s1.npurple, a3 * 0.9)
		end
	elseif a1 == "constellation" then
		local v5 = {}

		for j = 0, 3 do
			local v6 = a2 * 0.8 + j * pi / 2

			v5[j + 1] = {
				v1 + cos(v6) * 26,
				v3 + sin(v6) * 9
			}
		end

		for k = 1, 4 do
			local v7 = v5[k]
			local v8 = v5[k % 4 + 1]

			for i2 = 1, 6 do
				local v9 = i2 / 7

				fn16(lg, v7[1] + (v8[1] - v7[1]) * v9, v7[2] + (v8[2] - v7[2]) * v9, 2, 2, s1.pale, 0.45 * a3)
			end

			fn19(lg, v7[1], v7[2], 6.5, s1.pale, 0.85 * a3)
		end

		fn27(lg, a1, v1, v3, a3, a2, true)
	elseif a1 == "golden_stigma" then
		fn9(lg, v1, v3, 4, s1.gold, s1.white, a3)
	elseif a1 == "heavens_seal" then
		fn17(lg, v1, v3 + 6, 24, 7.5, s1.amber, 0.8 * a3)
		fn17(lg, v1, v3 + 6, 18, 5.6, s1.white, 0.35 * a3)
		fn27(lg, a1, v1, v3 - 4, a3, a2, true)
	end
end

local function fn31(lg, a1, ally, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11)
	local v1, v2, v3 = fn24(ally)

	if a1 == "constellation" then
		fn16(lg, v1, v2, 22, 28, s1.purple, 0.3 * a10)
	elseif a1 == "heavens_seal" then
		local v4 = v2 + v3 * 0.5
		local v5 = a11 * 0.9

		fn17(lg, v1, v4, 24, 8, s1.amber, 0.6 * a10)
		fn17(lg, v1, v4, 17, 5.6, s1.lilac, 0.45 * a10)

		for i = 0, 5 do
			local v6 = v5 + i * pi / 3

			fn16(lg, v1 + cos(v6) * 20, v4 + sin(v6) * 6.6, 2.6, 2.6, s1.gold, 0.7 * a10)
		end
	end
end

local function fn32(lg, a1, ally, img, a2, a3, a4, a5, a6, a7, a8, a9, a10)
	local v1, v2, v3 = fn24(ally)
	local v4 = v2 - v3 * 0.5 - 10

	if a1 == "star_reaver" then
		fn22(lg, fn21(), img, a2, a3, a4, a5, a6, a7, a8, s1.steel, 0.75 * a9)

		for i = 1, 4 do
			local v5 = (a10 * 0.9 + i / 4) % 1
			local v6 = v1 + (fn4(i * 3.3) - 0.5) * 22
			local v7 = v2 - v3 * 0.2 + v5 * v3 * 0.6

			fn6(lg, v6, v7, i % 2 == 0 and 4 or 2, 2, 2, i % 3 == 0 and s1.pale or s1.steel, a9 * sin(pi * v5))
		end
	elseif a1 == "constellation" then
		fn22(lg, fn20(), img, a2, a3, a4, a5, a6, a7, a8, s1.purple, 0.3 * a9)

		for j = 1, 7 do
			local v8 = (a10 * 0.5 + j / 7) % 1
			local v9 = v1 + (fn4(j * 2.7) - 0.5) * 30 + sin(v8 * 4 + j) * 3
			local v10 = v2 + v3 * 0.2 - v8 * v3 * 1

			fn16(lg, v9, v10, 3.2, 3.2, j % 2 == 0 and s1.pale or s1.gold, 0.85 * a9 * sin(pi * v8))
		end
	elseif a1 == "golden_stigma" then
		fn9(lg, v1, v2 - v3 * 0.05, 2, s1.grey, s1.pale, a9, true)
	elseif a1 == "heavens_seal" then
		fn22(lg, fn21(), img, a2, a3, a4, a5, a6, a7, a8, s1.lilac, 0.6 * a9)
	end
end

local function fn33(lg, a1, a2, a3, a4)
	local v1 = fn14()
	local v2 = fn3(a3 / 0.18) * (1 - fn3((a3 - 0.55) / 0.45))

	if v1 and v2 > 0.003 then
		lg.setBlendMode("alpha", "alphamultiply")
		lg.setColor(s1.amber[1], s1.amber[2], s1.amber[3], 0.45 * a4 * v2)
		lg.draw(v1, a1, a2, 0, 1.25, 2.03125, 16, 64)
		lg.setColor(s1.white[1], s1.white[2], s1.white[3], 0.3 * a4 * v2)
		lg.draw(v1, a1, a2, 0, 0.4375, 2.03125, 16, 64)
	end

	fn17(lg, a1, a2, 14 + 12 * fn3(a3), 4.5 + 4 * fn3(a3), s1.gold, 0.7 * a4 * v2)
end

local function fn34(lg, a1, a2, a3, a4, a5)
	local v1 = 2

	if a1 == "star_reaver" then
		local v2 = floor(4 + 5 * a4 + 0.5)

		fn7(lg, a2, a3, v2, v1, s1.white, a5 * (1 - a4))
		fn8(lg, a2, a3, floor(3 + a4 + 0.5), v1, s1.gold, a5 * (1 - a4))

		for i = 0, 7 do
			local v3 = i * pi / 4 + 0.4
			local v4 = 8 + 30 * fn3(a4)

			fn6(lg, a2 + cos(v3) * v4, a3 + sin(v3) * v4 * 0.8, 6, 2, v1, i % 2 == 0 and s1.neon or s1.gold, a5 * (1 - a4))

			if i % 2 == 1 then
				fn7(lg, a2 + cos(v3) * v4 * 0.7, a3 + sin(v3) * v4 * 0.55, 1, v1, s1.white, a5 * (1 - a4))
			end
		end
	elseif a1 == "constellation" then
		fn16(lg, a2, a3, 26 + 18 * a4, 26 + 18 * a4, s1.amber, 0.5 * a5 * (1 - a4) * fn3(a4 / 0.15))

		for j = 0, 7 do
			local v5 = j * pi / 4
			local v6 = 10 + 34 * fn3(a4)

			fn19(lg, a2 + cos(v5) * v6, a3 + sin(v5) * v6, 6.5, j % 2 == 0 and s1.gold or s1.pale, 0.9 * a5 * (1 - a4))
		end
	elseif a1 == "golden_stigma" then
		local v7 = min(3, floor(a4 * 4))

		lg.setColor(s1.gold[1], s1.gold[2], s1.gold[3], a5)

		if v7 ~= 0 then
			local v8 = 4 + v7 * 4

			for k = 0, 11 do
				local v9 = k * pi / 6
				local v10 = v7 == 1 and 2 or 1

				if v7 < 3 or k % 2 == 0 then
					lg.rectangle("fill", fn5(a2 + cos(v9) * v8 * v1, v1), fn5(a3 + sin(v9) * v8 * v1, v1), v10 * v1, v10 * v1)
				end
			end

			if v7 == 1 then
				lg.setColor(s1.white[1], s1.white[2], s1.white[3], a5)
				lg.rectangle("fill", fn5(a2, v1) - 2 * v1, fn5(a3, v1) - 2 * v1, 4 * v1, 4 * v1)
			end
		else
			lg.rectangle("fill", fn5(a2, v1) - 4 * v1, fn5(a3, v1) - 2 * v1, 8 * v1, 4 * v1)
			lg.rectangle("fill", fn5(a2, v1) - 2 * v1, fn5(a3, v1) - 4 * v1, 4 * v1, 8 * v1)
			lg.setColor(1, 1, 1, a5)
			lg.rectangle("fill", fn5(a2, v1) - v1, fn5(a3, v1) - v1, 2 * v1, 2 * v1)
		end
	elseif a1 == "heavens_seal" then
		fn17(lg, a2, a3 + 10, 12 + 34 * fn3(a4), (12 + 34 * fn3(a4)) * 0.34, s1.gold, 0.85 * a5 * (1 - a4))
		fn17(lg, a2, a3 + 10, 8 + 22 * fn3(a4), (8 + 22 * fn3(a4)) * 0.34, s1.lilac, 0.6 * a5 * (1 - a4))
		fn19(lg, a2, a3, 18 * (1 - a4 * 0.4), s1.gold, 0.9 * a5 * (1 - a4))
	end
end

function M.drawBehind(unit, a1, a2, a3, a4, a5, a6, a7, a8)
	if not M.isPaladin(unit) or unit.dying or not a2 then
		return
	end

	local v1, v2 = fn23(a2, a3, a4, a5, a6, a7, a8)

	unit._starlightBodyAt = {
		h = 40,
		x = v1,
		y = v2
	}

	local v3 = fn2(unit)

	if not M.hides(v3) then
		return
	end

	local starlightTheftCast = unit._starlightTheftCast

	if not starlightTheftCast then
		return
	end

	local v4 = tonumber(starlightTheftCast.t) or 0
	local lg = love.graphics

	lg.push("all")
	lg.setShader()

	if v3 == "constellation" or v3 == "heavens_seal" then
		local v5 = fn3(v4 / 0.4) * (1 - fn3((v4 - 0.56) / 0.3))

		fn16(lg, v1, v2, v3 == "constellation" and 28 or 22, v3 == "constellation" and 32 or 26, v3 == "constellation" and s1.purple or s1.amber, 0.3 * v5)
	end

	lg.pop()
end

function M.drawFront(unit, a1, a2, a3, a4, a5, a6, a7, a8)
	if not M.isPaladin(unit) or unit.dying or not a2 then
		return
	end

	local v1 = fn2(unit)

	if not M.hides(v1) then
		return
	end

	local starlightTheftCast = unit._starlightTheftCast

	if not starlightTheftCast then
		return
	end

	local v2 = tonumber(starlightTheftCast.t) or 0
	local v3, v4 = fn23(a2, a3, a4, a5, a6, a7, a8)
	local v5 = abs(a6 or 2)
	local v6 = (a5 or 1) < 0 and -1 or 1
	local frame = unit.anim and (tonumber(unit.anim.frame) or 1) or 1
	local v7 = s6[min(#s6, max(1, frame))] or {
		22,
		22
	}
	local v8 = v3 + v6 * (v7[1] - 16) * v5
	local v9 = v4 + (v7[2] - 16) * v5
	local v10 = max(1, floor(v5 + 0.5))
	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	local v11 = min(1, v2 / 0.4)
	local v12 = v2 - 0.4

	if v1 == "star_reaver" then
		if v12 < 0 then
			for i = 0, 3 do
				local v13 = i * pi / 2 + 0.6
				local v14 = 24 * (1 - v11) + 2

				fn7(lg, v8 + cos(v13) * v14, v9 + sin(v13) * v14, 1, v10, s1.gold, fn3(v2 / 0.1))
			end

			fn8(lg, v8, v9, max(1, floor(1 + 2 * v11 + 0.5)), v10, s1.gold, 0.9)
			fn6(lg, v8, v9, v10, v10, v10, s1.white, 1)
		elseif v12 < 0.24 then
			fn10(lg, v10, v8 - v6 * 4, v9 - 4, 16, 12, -pi * 0.6 * v6 - (v6 < 0 and pi or 0), v6 * pi * 0.9, v12 / 0.24, 1)
		end
	elseif v1 == "constellation" then
		local v15 = fn3(v2 / 0.15) * (1 - fn3((v2 - 0.5) / 0.25))

		for j = 1, 6 do
			local v16 = v2 * 6 + j * pi / 3
			local v17 = 26 * (1 - v11) + 3

			fn16(lg, v8 + cos(v16) * v17, v9 + sin(v16) * v17 * 0.8, 3.4, 3.4, j % 2 == 0 and s1.pale or s1.gold, 0.85 * v15)
		end

		fn19(lg, v8, v9, 5 + 8 * v11, s1.gold, 0.85 * v15)
	elseif v1 == "golden_stigma" then
		local v18 = min(3, floor(v2 / 0.1))

		if v12 < 0.16 then
			local v19 = 2 + v18 * 2

			lg.setColor(s1.gold[1], s1.gold[2], s1.gold[3], 1)

			for k = 0, 7 do
				local v20 = k * pi / 4
				local v21 = k % 2 == 0 and v19 or floor(v19 * 0.6)

				for i2 = 2, v21 do
					lg.rectangle("fill", fn5(v8 + cos(v20) * i2 * v10, v10), fn5(v9 + sin(v20) * i2 * v10, v10), v10, v10)
				end
			end

			lg.setColor(1, 1, 1, 1)
			lg.rectangle("fill", fn5(v8, v10) - v10, fn5(v9, v10) - v10, v10 * 3, v10 * 3)
		end
	elseif v1 == "heavens_seal" then
		local v22 = fn3(v2 / 0.15) * (1 - fn3((v2 - 0.5) / 0.3))

		fn16(lg, v8, v9, 8 + 8 * v11, 8 + 8 * v11, s1.gold, 0.5 * v22)
		fn7(lg, v8, v9, max(1, floor(1 + 3 * v11 + 0.5)), v10, s1.white, 0.8 * v22)

		if v12 > 0 and v12 < 0.45 then
			local v23 = fn3(v12 / 0.45)

			fn17(lg, v8, v9, 6 + 24 * v23, 6 + 24 * v23, s1.amber, 0.7 * (1 - v23))
		end
	end

	lg.pop()
end

function M.drawProjectile(self, bf, a1)
	if not self or not self.starlightTheftProjectile then
		return false
	end

	local v1 = fn2(self.owner)

	if not M.hides(v1) then
		return false
	end

	local lg = love.graphics
	local v2 = tonumber(self.x) or 0
	local v3 = tonumber(self.y) or 0
	local rot = tonumber(self.rot) or 0
	local cosA = cos(rot)
	local sinA = sin(rot)
	local v4 = self.state == "dying" or self.asset == "StarlightPaladinProjectileGone"

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	if v4 then
		local v5 = min(1, (tonumber(self.starlightTheftGoneT) or 0) / 0.4)

		if v1 == "heavens_seal" then
			fn33(lg, v2, v3 + 22, v5 * 0.6, 1)
		end

		fn34(lg, v1, v2, v3, v5, 1)
	else
		local asset = bf and bf.projectiles and bf.projectiles[self.asset]
		local v6 = true

		if v1 == "star_reaver" then
			for i = 1, 6 do
				local v7 = i <= 2 and s1.neon or i <= 4 and s1.ndeep or s1.npurple

				fn6(lg, v2 - cosA * (8 + i * 6), v3 - sinA * (8 + i * 6) + sin(i * 1.7 + v2 * 0.05) * 2, 6, 2, 2, v7, 1 - i * 0.13)
			end

			local v8 = v2 * 0.04 % 1

			fn7(lg, v2 - cosA * (20 + 16 * v8), v3 - sinA * (20 + 16 * v8) - 5, 1, 2, s1.gold, sin(pi * v8))
		elseif v1 == "constellation" then
			fn18(lg, v2 - cosA * 6, v3 - sinA * 6, rot + pi, 84, 22, s1.amber, 0.5)
			fn18(lg, v2 - cosA * 6, v3 - sinA * 6, rot + pi, 60, 8, s1.gold, 0.6)
			fn16(lg, v2, v3, 18, 16, s1.amber, 0.45)

			for j = 1, 5 do
				local v9 = 18 + j * 14
				local v10 = v2 - cosA * v9
				local v11 = v3 - sinA * v9 + sin(j * 2.1) * 8

				fn19(lg, v10, v11, 6, j % 2 == 0 and s1.gold or s1.pale, 0.9 * (1 - j * 0.14))

				if j > 1 then
					local v12 = 18 + (j - 1) * 14
					local v13 = v2 - cosA * v12
					local v14 = v3 - sinA * v12 + sin((j - 1) * 2.1) * 8

					for k = 1, 4 do
						fn16(lg, v13 + (v10 - v13) * k / 5, v14 + (v11 - v14) * k / 5, 2, 2, s1.pale, 0.6 * (1 - j * 0.14))
					end
				end
			end
		elseif v1 == "golden_stigma" then
			local startX = tonumber(self.startX) or v2
			local startY = tonumber(self.startY) or v3
			local v15 = sqrt((v2 - startX)^2 + (v3 - startY)^2)

			for i2 = 1, 3 do
				local v16 = floor(v15 / 36) * 36 - (i2 - 1) * 36

				if v16 > 0 then
					local v17 = (v15 - v16) / 170
					local v18 = min(3, floor(v17 / 0.08))

					if v18 < 3 then
						local v19 = startX + cosA * v16
						local v20 = startY + sinA * v16

						lg.setColor(s1.gold[1], s1.gold[2], s1.gold[3], 1)

						local v21 = 3 + v18 * 2

						for i3 = 0, 7 do
							local v22 = i3 * pi / 4

							lg.rectangle("fill", fn5(v19 + cos(v22) * v21 * 2, 2), fn5(v20 + sin(v22) * v21 * 2, 2), 2, 2)
						end
					end
				end
			end
		elseif v1 == "heavens_seal" then
			fn16(lg, v2, v3, 14, 10, s1.amber, 0.45)
			fn18(lg, v2, v3, rot + pi, 40, 14, s1.gold, 0.4)

			for i4 = 1, 3 do
				local v23 = i4 == 1 and s1.gold or i4 == 2 and s1.lilac or s1.blue

				fn16(lg, v2 - cosA * (14 + i4 * 9), v3 - sinA * (14 + i4 * 9), 5, 5, v23, 0.45)
			end
		end

		if v6 and asset and asset.image then
			local animFrames = self.animFrames or asset.frames or 1
			local v24 = ((self.frame or 1) - 1) % animFrames + 1
			local quads = asset.quads and asset.quads[v24]

			if quads then
				local bounds = asset.bounds and asset.bounds[v24]
				local v25 = bounds and bounds.x + bounds.w / 2 or (asset.frameW or 32) / 2
				local v26 = bounds and bounds.y + bounds.h / 2 or (asset.frameH or 32) / 2
				local scale = tonumber(self.scale) or 2

				lg.setColor(1, 1, 1, 1)
				lg.draw(asset.image, quads, floor(v2 + 0.5), floor(v3 + 0.5), rot, scale, scale, v25, v26)
			end
		end
	end

	lg.pop()

	return true
end

local function fn35(ally)
	local starlightTheft = ally._starlightTheft

	if starlightTheft then
		local v1 = max(0.1, tonumber(starlightTheft.dur) or 4)
		local v2 = max(0, tonumber(starlightTheft.t) or 0)
		local v3 = v1 - v2

		return starlightTheft.owner, v3, fn3(v3 / 0.25) * fn3(v2 / 0.3)
	end
end

function M.drawUnitBehind(ally, a1, a2, a3, a4, a5, a6, a7, a8)
	local unit, v1, v2 = fn35(ally)

	if not unit then
		return
	end

	local v3 = fn2(unit)

	if not M.hides(v3) or not a2 then
		return
	end

	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	fn31(lg, v3, ally, a1, a2, a3, a4, a5, a6, a7, a8, v2, v1)
	lg.pop()
end

function M.drawUnitFront(ally, img, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11)
	if a8 and a9 then
		ally._starlightBodyAt = {
			x = a8,
			y = a9,
			h = a11 or 40
		}
	end

	local unit, v1, v2 = fn35(ally)

	if not unit then
		return
	end

	local v3 = fn2(unit)

	if not M.hides(v3) or not a1 then
		return
	end

	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	fn32(lg, v3, ally, img, a1, a2, a3, a4, a5, a6, a7, v2, v1)
	lg.pop()
end

function M.drawAbove(bf, a1)
	if not bf then
		return
	end

	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	for i, ally in ipairs(bf.allies or {}) do
		local unit, v1, v2 = fn35(ally)

		if unit then
			local v3 = fn2(unit)

			if M.hides(v3) then
				local v4, v5, v6 = fn24(ally)
				local v7, v8 = fn25(unit)
				local v9 = unit.alive ~= false and not unit.dying

				if v3 == "heavens_seal" and v1 < 0.7 then
					fn33(lg, v4, v5 + v6 * 0.5, v1 / 0.7, 1)
				end

				if v1 < s7 then
					local v10 = v3 == "heavens_seal" and v5 - 30 * fn3(v1 / 0.2) or v5

					if not v9 then
						fn27(lg, v3, v4, v5 - 20 * v1, 1 - v1 / s7, v1)
					else
						fn29(lg, v3, v4, v10, v7, v8, v1 / s7, 1, v3 == "heavens_seal" and 60 or 40)
					end
				elseif v9 then
					fn30(lg, v3, unit, v1, v2, 1)

					if v1 < s7 + 0.3 then
						fn34(lg, v3, v7, v8, (v1 - s7) / 0.3, 0.8)
					end
				end
			end
		end

		local starlightReturn = ally._starlightReturn

		if starlightReturn and starlightReturn.owner then
			local v11 = fn2(starlightReturn.owner)

			if M.hides(v11) then
				local v12 = max(0, tonumber(starlightReturn.t) or 0)
				local v13, v14, v15 = fn24(ally)
				local v16, v17 = fn25(starlightReturn.owner)

				if v12 < s8 then
					fn29(lg, v11, v16, v17, v13, v14, v12 / s8, 1, v11 == "heavens_seal" and 50 or 34)
				elseif v12 < s8 + 0.4 then
					local v18 = (v12 - s8) / 0.4

					if v11 == "heavens_seal" then
						fn33(lg, v13, v14 + v15 * 0.5, 0.3 + v18 * 0.7, 1)
					end

					if v11 == "star_reaver" and v18 < 0.6 then
						fn10(lg, 2, v13, v14, 18, 14, -pi * 0.8, pi * 1.2, v18 / 0.6, 1)
						fn10(lg, 2, v13, v14, 18, 14, -pi * 0.2, -pi * 1.2, v18 / 0.6, 1)
					end

					fn34(lg, v11, v13, v14, v18, 1)
				end
			end
		end
	end

	lg.pop()
end

return M
