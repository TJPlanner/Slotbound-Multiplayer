-- Submodule: src.ui.effects.salvation_arrow

local M = {}
local floor = math.floor
local max = math.max
local min = math.min
local sin = math.sin
local cos = math.cos
local pi = math.pi

local function fn1()
	return require("src.game.unit_abilities").salvation_arrow
end

local function fn2(a1, a2, a3)
	return {
		(a1 + 0.25) / 255,
		(a2 + 0.25) / 255,
		(a3 + 0.25) / 255
	}
end

local weight = {
	1,
	1,
	1
}

M.LOOKS = {
	heaven = {
		glow = fn2(255, 196, 56),
		light = fn2(253, 246, 75),
		core = fn2(255, 245, 209)
	},
	prism = {
		glow = fn2(180, 220, 255),
		light = fn2(202, 224, 246),
		core = weight
	},
	heart = {
		glow = fn2(255, 76, 156),
		light = fn2(255, 140, 196),
		core = fn2(255, 224, 238)
	},
	wings = {
		glow = fn2(140, 204, 255),
		light = fn2(216, 240, 255),
		core = weight
	}
}

local function fn3(salvationFx)
	return M.LOOKS[salvationFx.style] or M.LOOKS.heaven
end

local function fn4(a1)
	return a1 < 0 and 0 or a1 > 1 and 1 or a1
end

local function fn5(a1)
	a1 = fn4(a1)

	return a1 * a1 * (3 - 2 * a1)
end

local function fn6(a1)
	a1 = 1 - fn4(a1)

	return 1 - a1 * a1 * a1
end

local function fn7(elapsed)
	elapsed = elapsed % 1 * 6

	local v1 = floor(elapsed)
	local v2 = elapsed - floor(elapsed)
	local v3 = ({
		{
			1,
			v2,
			0
		},
		{
			1 - v2,
			1,
			0
		},
		{
			0,
			1,
			v2
		},
		{
			0,
			1 - v2,
			1
		},
		{
			v2,
			0,
			1
		},
		{
			1,
			0,
			1 - v2
		}
	})[v1 % 6 + 1]

	return {
		0.4 + 0.6 * v3[1],
		0.4 + 0.6 * v3[2],
		0.4 + 0.6 * v3[3]
	}
end

local function fn8(salvationFx, elapsed, a1)
	if salvationFx.style == "prism" then
		return fn7(elapsed * 0.9 + (a1 or 0))
	end

	return fn3(salvationFx).light
end

local s1 = {}

function M.useImage(a1, a2)
	s1[a1] = a2 or false
end

local function fn9(a1)
	if not a1 then
		return nil
	end

	if s1[a1] == nil then
		local ok, res = pcall(love.graphics.newImage, a1)

		if ok and res then
			res:setFilter("nearest", "nearest")
		end

		s1[a1] = ok and res or false
	end

	return s1[a1] or nil
end

local s2 = {}

local function fn10(img, a1, a2, a3, a4)
	local v1 = tostring(img) .. ":" .. a1 .. "," .. a2 .. "," .. a3 .. "," .. a4

	if not s2[v1] then
		s2[v1] = love.graphics.newQuad(a1, a2, a3, a4, img:getDimensions())
	end

	return s2[v1]
end

local s3 = {}

local function fn11(a1, a2)
	if s3[a1] == nil then
		local ok, res = pcall(love.graphics.newShader, a2)

		s3[a1] = ok and res or false
	end

	return s3[a1] or nil
end

local function fn12()
	return fn11("flat", "    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) { return vec4(color.rgb, Texel(tex, tc).a * color.a); }\n  ")
end

local function fn13()
	return fn11("premul", "    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) { float a = Texel(tex, tc).a * color.a; return vec4(color.rgb * a, a); }\n  ")
end

local s4 = {}

local function fn14(a1, a2, a3, distFn)
	if s4[a1] == nil then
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

		s4[a1] = ok and res or false
	end

	return s4[a1] or nil
end

local function fn15()
	return fn14("glow", 64, 64, function(a1, a2)
		local distSq = a1 * a1 + a2 * a2

		return math.exp(-distSq * 3.2) - 0.04
	end)
end

local function fn16()
	return fn14("ring", 64, 64, function(a1, a2)
		return math.exp(-((math.sqrt(a1 * a1 + a2 * a2) - 0.8) / 0.09)^2)
	end)
end

local function fn17()
	return fn14("beam", 64, 8, function(a1)
		return math.exp(-a1 * a1 * 5) - 0.03
	end)
end

local s5

local function fn18()
	s5.setBlendMode("add", "alphamultiply")
end

local function fn19()
	s5.setBlendMode("alpha", "alphamultiply")
end

local function fn20(a1, a2, a3, a4, weight3, a5)
	local v1 = fn15()

	if not v1 or a5 <= 0 or a3 <= 0 then
		return
	end

	fn18()
	s5.setColor(weight3[1], weight3[2], weight3[3], min(1, a5))
	s5.draw(v1, a1, a2, 0, a3 / 32, a4 / 32, 32, 32)
	fn19()
end

local function fn21(arrowX, a1, a2, a3, weight3, a4)
	local v1 = fn16()

	if not v1 or a4 <= 0 or a2 <= 0 then
		return
	end

	fn18()
	s5.setColor(weight3[1], weight3[2], weight3[3], min(1, a4))
	s5.draw(v1, arrowX, a1, 0, a2 / 25.6, a3 / 25.6, 32, 32)
	fn19()
end

local function fn22(arrowX, skyY, footY, a1, weight3, a2)
	local v1 = fn17()

	if not v1 or a2 <= 0 or footY <= skyY then
		return
	end

	fn18()
	s5.setColor(weight3[1], weight3[2], weight3[3], min(1, a2))
	s5.draw(v1, arrowX, skyY, 0, a1 / 32, (footY - skyY) / 8, 32, 0)
	fn19()
end

local function fn23(a1, a2, a3, a4)
	s5.setColor(a3[1], a3[2], a3[3], a4 or 1)
	s5.rectangle("fill", floor(a1 * 0.5) * 2, floor(a2 * 0.5) * 2, 2, 2)
end

local function fn24(ax, a1, a2, weight3, weight4, a3)
	for i4 = 1, a2 do
		local v1 = i4 == a2 and weight3 or weight4 or weight

		fn23(ax - 1 + i4 * 2, a1 - 1, v1, a3)
		fn23(ax - 1 - i4 * 2, a1 - 1, v1, a3)
		fn23(ax - 1, a1 - 1 + i4 * 2, v1, a3)
		fn23(ax - 1, a1 - 1 - i4 * 2, v1, a3)
	end

	fn23(ax - 1, a1 - 1, weight4 or weight, a3)
end

local function fn25(a1, a2, a3, a4, a5, a6, a7)
	local count = #a1
	local v1 = #a1[1]
	local v2 = floor(a2 * 0.5) * 2
	local v3 = floor(a3 * 0.5) * 2

	for i4 = 1, count do
		local v4 = a1[i4]

		for i5 = 1, math.min(v1, a7 or v1) do
			local v5 = a4[v4:sub(i5, i5)]

			if v5 then
				local v6 = a6 and v2 - i5 * 2 or v2 + (i5 - 1) * 2

				s5.setColor(v5[1], v5[2], v5[3], a5 or 1)
				s5.rectangle("fill", v6, v3 + (i4 - 1) * 2, 2, 2)
			end
		end
	end
end

local s6 = {
	".x.x.",
	"xxxxx",
	".xxx.",
	"..x.."
}
local s7 = {
	"x.x",
	"xxx",
	".x."
}
local s8 = 23
local s9 = 21
local grid = {}

for i = 1, s9 do
	grid[i] = {}
end

for j = 0, 719 do
	local s10 = j / 720 * 2 * pi
	local s11 = 16 * sin(s10)^3
	local s12 = 13 * cos(s10) - 5 * cos(2 * s10) - 2 * cos(3 * s10) - cos(4 * s10)
	local s13 = floor((s11 + 16) / 32 * (s8 - 1) + 0.5) + 1
	local s14 = floor((12 - s12) / 29 * (s9 - 1) + 0.5) + 1

	if grid[s14] then
		grid[s14][s13] = true
	end
end

local s15 = {}

for k = 1, s9 do
	local s16 = {}

	for i2 = 1, s8 do
		s16[i2] = grid[k][i2] and "x" or "."
	end

	s15[k] = table.concat(s16)
end

local s17 = {
	".w",
	"ww",
	"wl",
	"l."
}
local s18 = {
	"........eee.",
	"......eewwle",
	"....eewwwwl.",
	"..eewwwwwll.",
	".ewwwwwwll..",
	"ewwwwwll.l..",
	"ewwwll.l.l..",
	"ewll.l......",
	".l.l........"
}

local function fn26(a1, a2, a3, a4, a5)
	fn25(a1, a2 - #a1[1], a3 - #a1, a4, a5)
end

local function fn27(a1, a2, a3, a4, a5)
	fn18()
	fn26(a1, a2, a3, a4, a5)
	fn19()
end

local s19 = 16.5
local s20 = 30
local s21 = 29

local function fn28(fx, arrowX, a1, a2, a3, a4)
	local v1 = fn9(fx.sheet)

	if not v1 or a2 <= 0 then
		return
	end

	local pixel = fx.pixel or 2

	arrowX, a1 = floor(arrowX + 0.5), floor(a1 + 0.5)

	s5.setShader()
	s5.setColor(1, 1, 1, min(1, a2))
	s5.draw(v1, arrowX, a1, 0, pixel, pixel, s19, s20)

	if a3 and a3 > 0 and fn12() then
		s5.setShader(fn12())

		local v2 = a4 or weight

		s5.setColor(v2[1], v2[2], v2[3], min(1, a3 * a2))
		s5.draw(v1, arrowX, a1, 0, pixel, pixel, s19, s20)
		s5.setShader()
	end
end

local function fn29(fx, arrowX, a1, a2, a3)
	local v1 = fn9(fx.sheet)
	local v2 = fn12()

	if not v1 or not v2 or a3 <= 0 then
		return
	end

	local pixel = fx.pixel or 2

	arrowX, a1 = floor(arrowX + 0.5), floor(a1 + 0.5)

	s5.setShader(v2)
	fn18()
	s5.setColor(a2[1], a2[2], a2[3], min(1, a3))

	for i4, item in ipairs({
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
		s5.draw(v1, arrowX + item[1] * pixel, a1 + item[2] * pixel, 0, pixel, pixel, s19, s20)
	end

	fn19()
	s5.setShader()
end

function M.tips(fx)
	local pixel = fx.pixel or 2
	local v1 = (fx.footY or 0) + 3 * pixel
	local v2 = (fx.skyY or v1 - 220) + (fx.skyMargin or 18) + s21 * pixel

	return max(v2, v1 - 180), v1
end

function M.tipAt(fx, elapsed)
	local v1 = fn1()
	local v2, v3 = M.tips(fx)

	if elapsed < v1.fallAt() then
		return v2
	end

	local v4 = fn4((elapsed - v1.fallAt()) / v1.FALL)

	return v2 + (v3 - v2) * v4 * v4
end

local s22 = {
	235,
	96,
	6,
	12,
	3
}

local function fn30(fx, elapsed)
	local v1 = fn1()
	local v2 = (elapsed - v1.OUT) / v1.UP

	if v2 < 0 or v2 >= 1 then
		return
	end

	local v3 = fx.s or fx.pixel or 2
	local face = fx.face or 1
	local bodyQuad = fx.bodyQuad or s22
	local ay = fx.ay or 0
	local v4 = (fx.skyY or ay - 200) + 4
	local v5 = ay - (ay - (v4 - bodyQuad[4] * v3)) * v2^1.7
	local weight3 = fn8(fx, elapsed)
	local v6 = v5 + bodyQuad[4] * v3

	fn22(fx.ax, max(v4, v6), ay + bodyQuad[4] * v3, 3 + 3 * (1 - v2), weight3, 0.55 * (1 - v2))
	fn22(fx.ax, max(v4, v6), ay + bodyQuad[4] * v3, 1.2, weight, 0.5 * (1 - v2))

	if v5 < v4 then
		return
	end

	local img = fn9(fx.body)

	fn20(fx.ax, v5 + bodyQuad[4] * 0.5 * v3, 9, 12, weight3, 0.7)

	if img then
		s5.setColor(1, 1, 1, 1)
		s5.draw(img, fn10(img, bodyQuad[1], bodyQuad[2], bodyQuad[3], bodyQuad[4]), floor(fx.ax + 0.5), floor(v5 + 0.5), 0, v3 * face, v3, bodyQuad[5], 0)
	end
end

local function fn31(fx, elapsed)
	local v1 = fx.s or fx.pixel or 2
	local ax = fx.ax or 0
	local v2 = (fx.ay or 0) + 14 * v1
	local v3 = fn3(fx)
	local v4 = fn4(elapsed / 0.56)

	fn20(ax, v2, 12 + 10 * v4, 14 + 10 * v4, v3.glow, 0.15 + 0.35 * v4)

	for i4 = 0, 5 do
		local v5 = (elapsed * 1.8 + i4 / 6) % 1
		local v6 = 26 * (1 - v5)
		local v7 = i4 * pi / 3 + elapsed * 2.4
		local v8 = fx.style == "prism" and fn7(i4 / 6 + elapsed) or v5 > 0.6 and v3.core or v3.light

		fn23(ax + cos(v7) * v6 - 1, v2 + sin(v7) * v6 * 0.8 - 1, v8, 0.9)
	end
end

local function fn32(fx, elapsed)
	if elapsed >= 0.16 then
		return
	end

	local v1 = fx.s or fx.pixel or 2
	local v2 = fn3(fx)
	local v3 = elapsed / 0.16
	local ax = fx.ax or 0
	local v4 = (fx.ay or 0) + 6 * v1

	fn20(ax, v4, 20, 20, fx.style == "prism" and fn7(elapsed * 3) or v2.glow, 0.8 * (1 - v3))
	fn24(ax, v4, v3 < 0.5 and 4 or 2, v2.light, weight, 1)
end

local function fn33(salvationFx, a1, arrowX, a2, footY)
	local v1 = fn1()
	local v2 = a1 - v1.callAt()
	local v3 = fn3(salvationFx)
	local v4 = fn6(v2 / v1.FORM)
	local v5 = 1 - fn4((a1 - v1.landAt() - 0.15) / 0.3)

	if v5 <= 0 then
		return
	end

	fn22(arrowX, a2 - 4, footY, 16 * v4, v3.glow, 0.32 * v5)
	fn22(arrowX, a2 - 4, footY, 5 * v4, v3.core, 0.35 * v5)
	fn21(arrowX, a2 - 6, 20 * v4, 7 * v4, v3.light, 0.9 * v5)
	fn21(arrowX, a2 - 6, 15 * v4, 5 * v4, v3.core, 0.7 * v5)
	fn20(arrowX, a2 - 6, 26 * v4, 12 * v4, v3.glow, 0.35 * v5)
end

local function fn34(a1, a2, a3, a4)
	local v1 = fn1()
	local v2 = a2 - v1.callAt()

	if v2 >= v1.FORM + 0.2 then
		return
	end

	local v3 = fn4(v2 / (v1.FORM + 0.2))
	local v4 = 6 + 22 * fn6(v3)

	for i4 = 0, 7 do
		local v5 = i4 * pi / 4 + 0.2
		local v6 = fn7(i4 / 8 + a2)

		for i5 = 0, 3 do
			local v7 = v4 * (0.4 + i5 * 0.2)

			fn23(a3 + cos(v5) * v7 - 1, a4 + 8 + sin(v5) * v7 - 1, v6, 1 - v3)
		end
	end

	fn20(a3, a4 + 8, 18, 18, fn7(a2 * 2), 0.6 * (1 - v3))
end

local function fn35(a1, elapsed, a2, a3, a4)
	local v1 = fn1()
	local v2 = elapsed - v1.callAt()
	local v3 = fn3(a1)

	if elapsed >= v1.landAt() then
		return
	end

	local v4 = M.tipAt(a1, elapsed) - s21 * (a1.pixel or 2) * 0.5
	local v5 = floor(elapsed * 8) % 2
	local v6 = {
		x = v5 == 0 and v3.light or v3.core
	}
	local v7 = fn4(v2 / v1.FORM)

	fn20(a2, v4, 26, 24, v3.glow, 0.3 * v7)

	if v7 < 1 then
		local v8 = {}
		local v9 = math.max(1, math.ceil(#s15 * v7))

		for i4 = 1, #s15 do
			v8[i4] = i4 <= v9 and s15[i4] or string.rep(".", #s15[1])
		end

		fn26(v8, a2, v4, v6, 1)
	else
		fn26(s15, a2, v4, v6, 1)
	end
end

local function fn36(salvationFx, a1, arrowX, a2)
	local v1 = fn1()
	local v2 = a1 - v1.callAt()

	if v2 >= v1.FORM + 0.3 then
		return
	end

	local v3 = fn3(salvationFx)
	local v4 = fn4(v2 / (v1.FORM + 0.3))

	fn20(arrowX, a2 + 6, 16, 16, v3.glow, 0.5 * (1 - v4))
	fn21(arrowX, a2 + 2, 10 + 6 * v4, 3.5 + 2 * v4, v3.light, 0.8 * (1 - v4))

	for i4 = 0, 5 do
		local v5 = -pi / 2 + (i4 - 2.5) * 0.6
		local v6 = 6 + 20 * fn6(v4)

		fn27(s17, arrowX + cos(v5) * v6, a2 + 6 + sin(v5) * v6 * 0.7 + 14 * v4 * v4, {
			w = v3.core,
			l = v3.light
		}, 1 - v4 * v4)
	end
end

local s23 = {
	heaven = fn33,
	prism = fn34,
	heart = fn35,
	wings = fn36
}

local function fn37(fx, elapsed, arrowX, a1, a2)
	local pixel = fx.pixel or 2
	local v1 = fn3(fx)
	local v2 = a1 - s21 * pixel
	local v3 = fn1()
	local v4 = fn4((elapsed - v3.fallAt()) / v3.FALL)

	if fx.style == "heaven" then
		fn22(arrowX, a2 - s21 * pixel, v2 + 4, 5, v1.light, 0.6)
		fn22(arrowX, a2 - s21 * pixel, v2 + 4, 2, weight, 0.5)
	elseif fx.style == "prism" then
		local v5 = min(v2 - (a2 - s21 * pixel), 26 + 110 * v4)

		for i4 = 0, 10 do
			local v6 = v2 - v5 * i4 / 10
			local v7 = 1 - i4 / 10

			fn20(arrowX, v6, 4 + 7 * v7, 6 + 4 * v7, fn7(elapsed * 1.4 + i4 * 0.09), 0.55 * v7)
		end

		fn22(arrowX, v2 - v5, v2 + 4, 2.4, weight, 0.7)
	elseif fx.style == "heart" then
		for i5 = 0, 7 do
			local v8 = v3.fallAt() + i5 * 0.05
			local v9 = elapsed - v8

			if v9 >= 0 and v9 < 0.36 then
				local v10 = fn4((v8 - v3.fallAt()) / v3.FALL)
				local v11, v12 = M.tips(fx)
				local v13 = a2 + (v12 - a2) * v10 * v10 - s21 * pixel * 0.6
				local v14 = i5 % 2 == 0 and 1 or -1
				local v15 = v9 / 0.36
				local v16 = v15 < 0.6 and s6 or s7

				fn26(v16, arrowX + v14 * (6 + 16 * fn6(v15)), v13 - 6 * v15, {
					x = v15 < 0.3 and v1.core or v1.light
				}, 1)
			end
		end

		fn22(arrowX, a2 - s21 * pixel, v2 + 4, 3, v1.light, 0.35)
	elseif fx.style == "wings" then
		for i6 = 0, 6 do
			local v17 = v3.fallAt() + i6 * 0.06
			local v18 = elapsed - v17

			if v18 >= 0 and v18 < 0.5 then
				local v19 = fn4((v17 - v3.fallAt()) / v3.FALL)
				local v20, v21 = M.tips(fx)
				local v22 = a2 + (v21 - a2) * v19 * v19 - s21 * pixel * 0.7
				local v23 = i6 % 2 == 0 and 1 or -1
				local v24 = v18 / 0.5

				fn27(s17, arrowX + v23 * (4 + 14 * fn6(v24)), v22 + 10 * v24, {
					w = v1.core,
					l = v1.light
				}, 1 - v24 * v24)
			end
		end

		fn22(arrowX, a2 - s21 * pixel, v2 + 4, 3, v1.light, 0.4)
	end
end

local function fn38(fx, a1, arrowX, a2)
	if a1 < 0 or a1 >= 0.6 then
		return
	end

	local v1 = fn3(fx)
	local v2 = a2 - 6 * (fx.pixel or 2)

	if a1 < 0.2 then
		fn20(arrowX, v2, 30, 22, fx.style == "prism" and fn7(a1 * 4) or v1.glow, 0.85 * (1 - a1 / 0.2))
	end

	if a1 < 0.1 then
		fn24(arrowX, v2, 5, v1.light, weight, 1)
	end

	local v3 = fn4(a1 / 0.4)

	if fx.style == "heaven" or fx.style == "prism" then
		if v3 < 1 then
			for i4 = 0, 7 do
				local v4 = i4 * pi / 4 + pi / 8
				local v5 = fx.style == "prism" and fn7(i4 / 8 + a1) or i4 % 2 == 0 and v1.light or v1.core

				for i5 = 0, 2 do
					local v6 = 8 + 26 * fn6(v3) - i5 * 5

					if v6 > 6 then
						fn23(arrowX + cos(v4) * v6 - 1, v2 + sin(v4) * v6 * 0.7 - 1, v5, 1 - v3)
					end
				end
			end
		end

		for i6 = 0, 5 do
			local v7 = a1 - i6 * 0.05

			if v7 >= 0 and v7 < 0.5 then
				local v8 = fx.style == "prism" and fn7(i6 / 6 + a1) or v1.core

				fn23(arrowX + (i6 - 2.5) * 7, v2 - 4 - 50 * v7, v8, 1 - v7 / 0.5)
			end
		end
	elseif fx.style == "heart" then
		for i7 = 0, 7 do
			local v9 = i7 * pi / 4
			local v10 = 6 + 30 * fn6(v3)
			local v11 = v3 < 0.6 and s6 or s7

			if v3 < 1 then
				fn26(v11, arrowX + cos(v9) * v10, v2 + sin(v9) * v10 * 0.75, {
					x = i7 % 2 == 0 and v1.light or v1.core
				}, 1)
			end
		end
	elseif fx.style == "wings" then
		for i8 = 0, 7 do
			local v12 = i8 * pi / 4 + 0.3
			local v13 = 6 + 28 * fn6(v3)

			if v3 < 1 then
				fn27(s17, arrowX + cos(v12) * v13, v2 + sin(v12) * v13 * 0.7 + 12 * v3 * v3, {
					w = v1.core,
					l = v1.light
				}, 1 - v3 * v3)
			end
		end
	end
end

function M.draw(fx)
	if fx.finished then
		return
	end

	s5 = love.graphics

	s5.push("all")
	s5.setShader()
	fn19()

	local elapsed = fx.t or 0

	if M.SERAPH[fx.style] then
		M.drawSeraph(fx)
		s5.pop()

		return
	end

	if fx.state == "charge" then
		fn31(fx, elapsed)
		s5.pop()

		return
	end

	local v1 = fn1()
	local pixel = fx.pixel or 2

	fn32(fx, elapsed)
	fn30(fx, elapsed)

	local arrowX = fx.arrowX or fx.x or 0
	local v2, v3 = M.tips(fx)

	if elapsed >= v1.callAt() then
		local v4 = v2 - s21 * pixel

		;(s23[fx.style] or fn33)(fx, elapsed, arrowX, v4, v3)

		if elapsed < v1.fallAt() then
			local v5 = fn4((elapsed - v1.callAt()) / v1.FORM)
			local v6 = v2 - s21 * pixel * 0.5

			fn20(arrowX, v6, 12, 24, fn8(fx, elapsed), 0.3 + 0.4 * v5)

			if not (v5 < 0.35) then
				fn28(fx, arrowX, v2, 1, 1 - (v5 - 0.35) / 0.65 * 0.7, fx.style == "heart" and fn3(fx).core or nil)
			else
				fn24(arrowX, v6, v5 < 0.18 and 2 or 4, fn8(fx, elapsed), weight, 1)
			end
		elseif elapsed < v1.landAt() then
			local v7 = M.tipAt(fx, elapsed)

			fn37(fx, elapsed, arrowX, v7, v2)
			fn20(arrowX, v7 - s21 * pixel * 0.5, 12, 28, fn8(fx, elapsed), 0.55)

			if fx.style == "prism" then
				fn29(fx, arrowX, v7, fn7(elapsed * 1.2), 0.9)
			end

			fn28(fx, arrowX, v7, 1, 0.35)
		end
	end

	fn38(fx, elapsed - v1.landAt(), arrowX, v3)

	if fx.style == "wings" then
		local v8 = elapsed - v1.landAt()

		if v8 >= 0 and v8 < 0.7 then
			local v9 = fn3(fx)
			local v10 = 1 - fn4((v8 - 0.35) / 0.35)
			local arrowX2 = fx.x or arrowX

			fn21(arrowX2, v3 - 64, 9, 3, v9.light, 0.9 * v10)
			fn21(arrowX2, v3 - 64, 6, 2, weight, 0.7 * v10)
		end
	end

	s5.pop()
end

function M.drawStanding(fx)
	local v1 = fn1()
	local elapsed = fx.t or 0

	if fx.finished or fx.state ~= "release" or elapsed < v1.landAt() then
		return
	end

	s5 = love.graphics

	s5.push("all")
	s5.setShader()
	fn19()

	if M.SERAPH[fx.style] then
		M.seraphStanding(fx, elapsed)
		s5.pop()

		return
	end

	local pixel = fx.pixel or 2
	local v2, v3 = M.tips(fx)
	local arrowX = fx.arrowX or fx.x or 0
	local v4 = elapsed - v1.landAt()
	local STAND = v1.STAND
	local v5 = fn4((v4 - STAND) / v1.FADE)
	local v6 = fn3(fx)
	local v7 = fn8(fx, elapsed)

	fn20(arrowX, v3 - s21 * pixel * 0.5, 10, 30, fx.style == "heart" and v6.glow or v7, (0.45 + 0.1 * sin(v4 * 9)) * (1 - v5))

	if fx.style == "prism" then
		fn29(fx, arrowX, v3, fn7(elapsed * 0.8), 0.8 * (1 - v5))
	end

	fn28(fx, arrowX, v3, 1 - v5, max(0.15 * (1 - v4 / 0.2), v5), v6.core)

	if v5 > 0 then
		for i4 = 0, 5 do
			local v8 = v3 - s21 * pixel * (i4 / 6) - 30 * v5

			fn23(arrowX + (i4 % 2 == 0 and 4 or -6) + sin(i4 + elapsed * 6) * 2, v8, fx.style == "prism" and fn7(i4 / 6 + elapsed) or v6.core, 1 - v5)
		end
	end

	s5.pop()
end

local function fn39(a1)
	M.drawStanding(a1.fx)
end

function M.appendDepthEntries(bf, a1, a2, fn, a3)
	local v1 = fn1()

	for i4, item in ipairs(bf and bf.vfx or {}) do
		if item.kind == "salvation_arrow" and not item.finished and item.state == "release" and (item.t or 0) >= v1.landAt() then
			local depthPart = item._depthPart or {
				fx = item,
				drawDepthPart = fn39
			}

			item._depthPart = depthPart
			depthPart.x, depthPart.depthY, depthPart.opaqueDepthY = item.arrowX or item.x, item.footY - (a3 or 64) / 2 - 0.5, item.footY - 0.5
			a2 = a2 + 1

			fn(bf, a1, a2, depthPart.depthY, "vfx", depthPart)
		end
	end

	return a2
end

function M.drawGround(bf)
	local v1 = fn1()

	for i4, salvationFx in ipairs(bf and bf.vfx or {}) do
		if salvationFx.kind == "salvation_arrow" and not salvationFx.finished and salvationFx.state == "release" then
			local elapsed = salvationFx.t or 0

			s5 = love.graphics

			s5.push("all")
			s5.setShader()
			fn19()

			local arrowX = salvationFx.arrowX or salvationFx.x or 0
			local v2 = (salvationFx.footY or 0) + 1
			local v3 = fn3(salvationFx)
			local style = M.SERAPH[salvationFx.style]

			if style then
				style.ground(salvationFx, elapsed, arrowX, v2)
			end

			if not style and elapsed >= v1.callAt() and elapsed < v1.landAt() then
				local v4 = fn4((elapsed - v1.callAt()) / (v1.landAt() - v1.callAt()))
				local weight3 = fn8(salvationFx, elapsed)

				fn21(arrowX, v2, 26 - 14 * v4, (26 - 14 * v4) * 0.36, weight3, 0.35 + 0.45 * v4)
				fn20(arrowX, v2, 20, 7, v3.glow, 0.25 + 0.3 * v4)
			end

			local v5 = elapsed - v1.landAt()

			if not style and v5 >= 0 and v5 < 0.6 then
				local v6 = v5 / 0.6
				local weight4 = salvationFx.style == "prism" and fn7(elapsed) or v3.light

				fn21(arrowX, v2, 10 + 40 * fn6(v6), (10 + 40 * fn6(v6)) * 0.36, weight4, 0.9 * (1 - v6))

				if v5 >= 0.08 then
					local v7 = (v5 - 0.08) / 0.52
					local weight5 = salvationFx.style == "prism" and fn7(elapsed + 0.5) or v3.core

					fn21(arrowX, v2, 8 + 26 * fn6(v7), (8 + 26 * fn6(v7)) * 0.36, weight5, 0.7 * (1 - v7))
				end

				fn20(arrowX, v2, 34, 12, v3.glow, 0.5 * (1 - v6))
			end

			s5.pop()
		end
	end
end

local s24 = {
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
	},
	{
		1,
		1
	},
	{
		-1,
		1
	},
	{
		1,
		-1
	},
	{
		-1,
		-1
	}
}

function M.drawBody(self, a1, a2, a3, a4, a5, a6, a7, a8)
	local salvationFx = self and self._salvationFx

	if not salvationFx or salvationFx.finished or salvationFx.state ~= "release" or not a1 or not a2 then
		return
	end

	if M.SERAPH[salvationFx.style] then
		s5 = love.graphics

		s5.push("all")
		M.seraphBody(salvationFx, a1, a2, a3, a4, a5, a6, a7, a8)
		s5.pop()

		return
	end

	local v1 = fn1()
	local elapsed = salvationFx.t or 0

	if elapsed < v1.callAt() then
		return
	end

	local v2 = fn4((elapsed - v1.callAt()) / (v1.landAt() - v1.callAt()))
	local v3 = fn4((elapsed - v1.landAt()) / 0.4)
	local v4 = fn5(v2 * 1.6) * (1 - v3)

	if v4 <= 0 then
		return
	end

	s5 = love.graphics

	s5.push("all")

	local v5 = fn3(salvationFx)

	if salvationFx.style == "wings" then
		s5.setShader()
		fn19()

		local v6 = (salvationFx.footY or 0) - 8 - 28 * fn5(v2)
		local v7 = elapsed >= v1.landAt() and elapsed < v1.landAt() + 0.16 and -4 or 0
		local v8 = elapsed < v1.landAt() + 0.16 and fn4(v2 * 1.4) or 1 - fn4((elapsed - v1.landAt() - 0.16) / 0.24)
		local v9 = math.ceil(#s18[1] * v8)

		if v9 > 0 then
			local v10 = {
				w = v5.core,
				l = v5.light,
				e = v5.glow
			}

			fn20(salvationFx.x, v6 - 4 + v7, 34 * v8, 18 * v8, v5.glow, 0.45 * v8)
			fn25(s18, salvationFx.x + 4, v6 - 12 + v7, v10, 1, false, v9)
			fn25(s18, salvationFx.x - 4, v6 - 12 + v7, v10, 1, true, v9)
		end

		s5.pop()

		return
	end

	local v11 = fn13()

	if v11 then
		local v12 = math.abs(a5 or 1)
		local v13 = math.abs(a6 or 1)
		local v14 = fn8(salvationFx, elapsed)

		s5.setShader(v11)
		s5.setBlendMode("lighten", "premultiplied")
		s5.setColor(v5.glow[1], v5.glow[2], v5.glow[3], 0.55 * v4)

		for i4, item in ipairs(s24) do
			s5.draw(a1, a2, a3 + item[1] * 2 * v12, a4 + item[2] * 2 * v13, 0, a5, a6, a7 or 0, a8 or 0)
		end

		s5.setColor(v14[1], v14[2], v14[3], 0.95 * v4)

		for i5, item2 in ipairs(s24) do
			s5.draw(a1, a2, a3 + item2[1] * v12, a4 + item2[2] * v13, 0, a5, a6, a7 or 0, a8 or 0)
		end

		s5.setShader()
	end

	fn19()
	fn20(salvationFx.x, (salvationFx.footY or 0) - 10 - 18 * fn5(v2), 26 * v4, 26 * v4, v5.glow, 0.4 * v4)
	s5.pop()
end

local s25 = {
	gold = fn2(253, 246, 75),
	pale = fn2(251, 225, 140),
	cream = fn2(254, 235, 165),
	ivory = fn2(255, 245, 209),
	amber = fn2(255, 196, 56),
	blue = fn2(90, 116, 230)
}

M.LOOKS.seraph_gate = {
	glow = s25.amber,
	light = s25.gold,
	core = s25.ivory
}
M.LOOKS.seraph_wings = {
	glow = s25.amber,
	light = s25.gold,
	core = s25.ivory
}
M.LOOKS.seraph_aurora = {
	glow = fn2(180, 220, 255),
	light = fn2(202, 224, 246),
	core = weight
}
M.LOOKS.seraph_seal = {
	glow = s25.amber,
	light = s25.gold,
	core = s25.ivory
}

local s26 = {}

M.SERAPH = s26

local function fn40(fx, elapsed, a1)
	return fx.style == "seraph_aurora" and fn7(elapsed * 0.9 + (a1 or 0)) or s25.gold
end

local function fn41(a1)
	return fn14("sun" .. a1, 128, 128, function(a2, a3)
		local dist = math.sqrt(a2 * a2 + a3 * a3)

		if dist >= 1 then
			return 0
		end

		return (0.5 + 0.5 * cos(a1 * math.atan2(a3, a2)))^6 * (1 - dist)^1.4 * min(1, dist * 5)
	end)
end

local function fn42(arrowX, a1, a2, a3, a4, a5, a6, a7, a8)
	local v1 = fn41(a5)

	if not v1 or a7 <= 0 or a2 <= 0 then
		return
	end

	s5.push()
	s5.translate(arrowX, a1)
	s5.scale(1, a3)

	if a8 then
		fn19()
		s5.setColor(a8[1], a8[2], a8[3], min(1, a7 * 0.55))
		s5.draw(v1, 0, 0, a4, a2 / 64, a2 / 64, 64, 64)
	end

	fn18()
	s5.setColor(a6[1], a6[2], a6[3], min(1, a7))
	s5.draw(v1, 0, 0, a4, a2 / 64, a2 / 64, 64, 64)
	fn19()
	s5.pop()
end

local function fn43()
	return fn14("ray", 16, 64, function(a1, a2)
		return math.exp(-a1 * a1 * 5) * (1 - (a2 + 1) * 0.5)^1.3
	end)
end

local function fn44(ax, a1, a2, a3, a4, a5, a6)
	local v1 = fn43()

	if not v1 or a6 <= 0 or a3 <= 0 then
		return
	end

	fn18()
	s5.setColor(a5[1], a5[2], a5[3], min(1, a6))
	s5.draw(v1, ax, a1, a2 - pi / 2, a4 / 8, a3 / 64, 8, 0)
	fn19()
end

local function fn45(a1, a2, a3, a4, a5, a6)
	local v1 = fn15()

	if not v1 or a6 <= 0 or a3 <= 0 then
		return
	end

	fn19()
	s5.setColor(a5[1], a5[2], a5[3], min(1, a6))
	s5.draw(v1, a1, a2, 0, a3 / 32, a4 / 32, 32, 32)
end

local function fn46(ax, a1, a2, a3, a4, a5, a6)
	local v1 = fn43()

	if not v1 or a6 <= 0 or a3 <= 0 then
		return
	end

	fn19()
	s5.setColor(a5[1], a5[2], a5[3], min(1, a6))
	s5.draw(v1, ax, a1, a2 - pi / 2, a4 / 8, a3 / 64, 8, 0)
end

local function fn47(arrowX, skyY, footY, a1, a2, a3)
	local v1 = fn17()

	if not v1 or a3 <= 0 or footY <= skyY then
		return
	end

	fn19()
	s5.setColor(a2[1], a2[2], a2[3], min(1, a3))
	s5.draw(v1, arrowX, skyY, 0, a1 / 32, (footY - skyY) / 8, 32, 0)
end

local function fn48(arrowX, a1, a2, a3, weight3, a4, a5, a6, a7)
	if a4 <= 0 or a2 < 1 then
		return
	end

	a6, a7 = a6 or 0, a7 or 2 * pi

	if a7 <= a6 then
		return
	end

	local valType = type(weight3) == "function" and weight3

	if not valType then
		s5.setColor(weight3[1], weight3[2], weight3[3], min(1, a4))
	end

	local seen = {}

	for i4 = 0, (a5 or 1) - 1 do
		local v1 = a2 - i4 * 2
		local v2 = max(0, a3 - i4 * 2)

		if v1 > 0 then
			local v3 = max(8, math.ceil((a7 - a6) * max(v1, v2) / 1.5))

			for i5 = 0, v3 do
				local v4 = a6 + (a7 - a6) * i5 / v3
				local v5 = floor((arrowX + cos(v4) * v1) * 0.5)
				local v6 = floor((a1 + sin(v4) * v2) * 0.5)
				local v7 = v5 * 65536 + v6

				if not seen[v7] then
					seen[v7] = true

					if valType then
						local v8 = valType(v4)

						s5.setColor(v8[1], v8[2], v8[3], min(1, a4))
					end

					s5.rectangle("fill", v5 * 2, v6 * 2, 2, 2)
				end
			end
		end
	end
end

local function fn49(a1, a2, a3, a4, a5, a6)
	if a6 <= 0 then
		return
	end

	s5.setColor(a5[1], a5[2], a5[3], min(1, a6))

	local v1 = max(1, math.ceil(max(math.abs(a3 - a1), math.abs(a4 - a2)) / 2))
	local seen = {}

	for i4 = 0, v1 do
		local v2 = floor((a1 + (a3 - a1) * i4 / v1) * 0.5)
		local v3 = floor((a2 + (a4 - a2) * i4 / v1) * 0.5)
		local v4 = v2 * 65536 + v3

		if not seen[v4] then
			seen[v4] = true

			s5.rectangle("fill", v2 * 2, v3 * 2, 2, 2)
		end
	end
end

local function fn50(arrowX, a1, a2, weight3, a3)
	fn23(arrowX - 3, a1 - 1, a2, a3)
	fn23(arrowX + 1, a1 - 1, a2, a3)
	fn23(arrowX - 1, a1 - 3, a2, a3)
	fn23(arrowX - 1, a1 + 1, a2, a3)
	fn23(arrowX - 1, a1 - 1, weight3 or weight, a3)
end

local function fn51(a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11)
	local v1 = fn13()

	if not v1 or a11 <= 0 then
		return
	end

	local v2 = math.abs(a5 or 1)
	local v3 = math.abs(a6 or 1)

	s5.setShader(v1)
	s5.setBlendMode("lighten", "premultiplied")
	s5.setColor(a9[1], a9[2], a9[3], 0.6 * a11)

	for i4, item in ipairs(s24) do
		s5.draw(a1, a2, a3 + item[1] * 2 * v2, a4 + item[2] * 2 * v3, 0, a5, a6, a7 or 0, a8 or 0)
	end

	s5.setColor(a10[1], a10[2], a10[3], 0.95 * a11)

	for i5, item2 in ipairs(s24) do
		s5.draw(a1, a2, a3 + item2[1] * v2, a4 + item2[2] * v3, 0, a5, a6, a7 or 0, a8 or 0)
	end

	s5.setShader()
	fn19()
end

local s27 = {
	"..............eee.",
	"...........eeewwwe",
	".........eewwwwwe.",
	".......eewwwwwwe..",
	".....eewwwwwwwe...",
	"...eewwwwwwwlle...",
	".eewwwwwwwlle.....",
	"ewwwwwwwlle.e.....",
	"ewwwwwlle.ele.....",
	".ewwlle.ele.......",
	"..ele.ele.........",
	"...e.ele..........",
	".....e............"
}
local list = {}

for i3 = #s18, 1, -1 do
	list[#list + 1] = s18[i3]
end

local s28 = {
	e = s25.gold,
	w = weight,
	l = s25.cream
}

local function fn52(a1, a2, a3, a4, a5, a6, a7)
	if a6 <= 0 then
		return
	end

	local v1 = a3 - (a5 - 0.5) * 2

	fn25(a1, a2 + a4, v1, s28, a7, false, a6)
	fn25(a1, a2 - a4, v1, s28, a7, true, a6)
end

local function fn53(a1, a2, a3, a4)
	fn27(s17, a1, a2, {
		w = a4 and a4.core or s25.ivory,
		l = a4 and a4.light or s25.gold
	}, a3)
end

local function fn54(fx, elapsed)
	local v1 = fx.s or fx.pixel or 2
	local ax = fx.ax or 0
	local v2 = (fx.ay or 0) + 16 * v1
	local v3 = fn4(elapsed / 0.56)
	local v4 = fx.style == "seraph_aurora"

	fn20(ax, v2, 16 + 16 * v3, 18 + 16 * v3, v4 and fn7(elapsed) or s25.amber, 0.12 + 0.26 * v3)
	fn20(ax, v2, 6 + 5 * v3, 6 + 5 * v3, weight, 0.12 + 0.28 * v3)

	for i4 = 0, 7 do
		local v5 = (elapsed * (1.5 + v3) + i4 / 8) % 1
		local v6 = 8 + 36 * (1 - v5)
		local v7 = i4 * pi / 4 + elapsed * 2.6 + v5 * 1.1
		local v8 = ax + cos(v7) * v6
		local v9 = v2 + sin(v7) * v6 * 0.75
		local v10 = v4 and fn7(i4 / 8 + elapsed) or v5 > 0.55 and s25.ivory or s25.gold

		fn44(v8, v9, v7, 8 + 10 * v5, 3.5, v10, 0.7 * v5)
		fn23(v8 - 1, v9 - 1, v5 > 0.7 and weight or v10, 0.4 + 0.6 * v5)
	end
end

local function fn55(fx, elapsed)
	if elapsed >= 0.22 then
		return
	end

	local v1 = fx.s or fx.pixel or 2
	local v2 = elapsed / 0.22
	local ax = fx.ax or 0
	local v3 = (fx.ay or 0) + 6 * v1

	fn20(ax, v3, 26, 26, fx.style == "seraph_aurora" and fn7(elapsed * 3) or s25.amber, 0.75 * (1 - v2))
	fn20(ax, v3, 10, 10, weight, 0.75 * (1 - v2))
	fn22(ax, v3 - 64 * (1 - v2 * 0.5), v3 + 30, 5 * (1 - v2), weight, 0.75 * (1 - v2))
	fn24(ax, v3, v2 < 0.35 and 6 or v2 < 0.7 and 4 or 2, s25.gold, weight, 1)
end

local function fn56(fx, elapsed)
	local v1 = fn1()
	local v2 = (elapsed - v1.OUT) / v1.UP

	if v2 < 0 or v2 >= 1.4 then
		return
	end

	local v3 = fx.s or fx.pixel or 2
	local bodyQuad = fx.bodyQuad or {
		0,
		0,
		6,
		12,
		3
	}
	local ay = fx.ay or 0
	local v4 = (fx.skyY or ay - 200) + 4
	local v5 = ay - (ay - (v4 - bodyQuad[4] * v3)) * min(1, v2)^1.7
	local v6 = 1 - fn4((v2 - 1) / 0.4)
	local weight3 = fn40(fx, elapsed)
	local skyY = max(v4, v5 + bodyQuad[4] * v3)
	local footY = ay + bodyQuad[4] * v3

	fn22(fx.ax, skyY, footY, 12 * (1 - 0.4 * min(1, v2)), weight3, 0.5 * v6)
	fn22(fx.ax, skyY, footY, 4, s25.ivory, 0.5 * v6)
	fn22(fx.ax, skyY, footY, 1.6, weight, 0.75 * v6)

	if v2 < 1 then
		fn30(fx, elapsed)
	end
end

local function fn57(fx, elapsed)
	local v1 = elapsed - fn1().landAt() - 0.1

	if not fx.refreshed or v1 < 0 or v1 >= 0.8 then
		return
	end

	local v2 = 1 - fn4((v1 - 0.5) / 0.3)
	local v3 = fx.x or 0
	local v4 = (fx.topY or (fx.footY or 0) - 52) - 16 - 8 * fn6(v1 / 0.8)
	local weight3 = fn40(fx, elapsed)

	fn20(v3, v4, 16, 16, fx.style == "seraph_aurora" and weight3 or s25.amber, 0.6 * v2)

	if v1 < 0.3 then
		fn21(v3, v4, 6 + 26 * fn6(v1 / 0.3), 6 + 26 * fn6(v1 / 0.3), weight3, 0.8 * (1 - v1 / 0.3))
	end

	fn24(v3, v4, v1 < 0.1 and 4 or 3, weight3, weight, v2)
end

local function fn58(fx)
	local pixel = fx.pixel or 2
	local v1, v2 = M.tips(fx)

	return pixel, fx.arrowX or fx.x or 0, v1, v2, v1 - s21 * pixel
end

s26.seraph_gate = {
	sky = function(a1, a2, arrowX, a3, a4)
		local v1 = fn1()
		local v2 = a2 - (v1.callAt() - 0.12)
		local v3 = 1 - fn4((a2 - v1.landAt() - 0.08) / 0.34)

		if v2 < 0 or v3 <= 0 then
			return
		end

		local v4 = fn6(v2 / 0.26) * v3
		local v5 = a3 - 8
		local v6 = fn6((a2 - v1.callAt()) / (v1.FORM + 0.08))

		if v6 > 0 then
			local v7 = fn4((a2 - v1.landAt()) / 0.38)
			local skyY = v5 + 4
			local footY = skyY + (a4 - skyY) * (v6 - 0.9 * v7 * v7)
			local v8 = 1 - 0.6 * v7

			if footY > skyY + 2 then
				fn47(arrowX, skyY, footY, 30 * v8, s25.amber, 0.34 * v3)
				fn47(arrowX, skyY, footY, 14 * v8, s25.gold, 0.3 * v3)
				fn22(arrowX, skyY, footY, 26 * v8, s25.gold, 0.28 * v3)
				fn22(arrowX, skyY, footY, 10 * v8, s25.ivory, 0.45 * v3)
				fn22(arrowX, skyY, footY, 3 * v8, weight, 0.65 * v3)
			end
		end

		fn42(arrowX, v5, 80 * v4, 0.5, a2 * 0.4, 12, s25.gold, 0.6 * v4, s25.amber)
		fn42(arrowX, v5, 50 * v4, 0.5, -a2 * 0.6 + 0.2, 8, s25.ivory, 0.55 * v4, s25.gold)
		fn45(arrowX, v5, 44 * v4, 16 * v4, s25.amber, 0.3 * v4)
		fn20(arrowX, v5, 44 * v4, 16 * v4, s25.gold, 0.4 * v4)
		fn20(arrowX, v5, 16 * v4, 7 * v4, weight, 0.55 * v4)
		fn48(arrowX, v5, 38 * v4, 12 * v4, s25.gold, min(1, v4 * 1.4), 2)
		fn48(arrowX, v5, 30 * v4, 9 * v4, s25.ivory, min(1, v4 * 1.4), 1)

		if v4 > 0.55 then
			local v9 = min(1, (v4 - 0.55) / 0.3)

			fn50(arrowX - 37 * v4, v5, s25.blue, weight, v9)
			fn50(arrowX + 37 * v4, v5, s25.blue, weight, v9)
			fn50(arrowX, v5 - 12 * v4, s25.blue, weight, v9)
			fn50(arrowX, v5 + 12 * v4, s25.blue, weight, v9)
		end
	end,
	trail = function(a1, a2, arrowX, a3, a4)
		local pixel = a1.pixel or 2

		fn22(arrowX, a4 - s21 * pixel, a3 - s21 * pixel + 6, 9, s25.gold, 0.55)
		fn22(arrowX, a4 - s21 * pixel, a3 - s21 * pixel + 6, 3, weight, 0.65)
	end,
	landing = function(a1, a2, ax, a3)
		if a2 < 0 or a2 >= 0.3 then
			return
		end

		local v1 = a3 - 8 * (a1.pixel or 2)
		local v2 = a2 / 0.3

		fn20(ax, v1, 50, 36, s25.amber, 0.85 * (1 - v2))
		fn20(ax, v1, 22, 18, weight, 0.9 * (1 - v2))

		if a2 < 0.2 then
			fn24(ax, v1, a2 < 0.1 and 7 or 4, s25.gold, weight, 1)
		end
	end,
	ground = function(a1, a2, a3, a4)
		local v1 = fn1()

		if a2 >= v1.callAt() and a2 < v1.landAt() then
			local v2 = fn4((a2 - v1.callAt()) / (v1.landAt() - v1.callAt()))

			fn45(a3, a4, 32, 11, s25.amber, 0.22 + 0.22 * v2)
			fn20(a3, a4, 32, 11, s25.gold, 0.3 + 0.3 * v2)
			fn48(a3, a4, 30 - 10 * v2, (30 - 10 * v2) * 0.36, s25.gold, 0.5 + 0.5 * v2, 1)
		end

		local v3 = a2 - v1.landAt()

		if v3 >= 0 and v3 < 0.6 then
			local v4 = v3 / 0.6
			local v5 = 14 + 54 * fn6(v4)

			fn48(a3, a4, v5, v5 * 0.36, s25.gold, 1 - v4, 2)

			if v3 >= 0.08 then
				local v6 = (v3 - 0.08) / 0.52
				local v7 = 10 + 36 * fn6(v6)

				fn48(a3, a4, v7, v7 * 0.36, s25.ivory, 1 - v6, 1)
			end

			fn45(a3, a4, 46, 15, s25.amber, 0.3 * (1 - v4))
			fn20(a3, a4, 46, 15, s25.gold, 0.5 * (1 - v4))
		end
	end,
	body = function(fx, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11)
		local v1 = a1 - fn1().landAt()

		if v1 >= -0.06 and v1 < 0.6 then
			local v2 = fn4((v1 + 0.06) / 0.66)
			local v3 = (fx.topY or fx.footY - 52) * 0.55 + (fx.footY or 0) * 0.45

			fn42(fx.x, v3, 40 + 50 * fn6(v2), 1, a1 * 0.5, 12, s25.gold, 0.85 * (1 - v2), s25.amber)
			fn20(fx.x, v3, 32, 32, s25.amber, 0.45 * (1 - v2))
		end

		fn51(a2, a3, a4, a5, a6, a7, a8, a9, s25.amber, s25.gold, a11)
		fn20(fx.x, (fx.footY or 0) - 12 - 20 * fn5(a10), 30 * a11, 30 * a11, s25.amber, 0.4 * a11)
	end
}

local function fn59(a1, a2, a3, a4, a5, a6)
	local pixel = a1.pixel or 2
	local v1 = a4 + s21 * pixel * 0.5
	local v2 = 1

	fn45(a3, v1, 50 * a5, 28 * a5, s25.amber, 0.3 * a5)
	fn20(a3, v1, 56 * a5, 30 * a5, s25.gold, 0.4 * a5)
	fn52(s18, a3, a4 + 16 + a6 * 0.5, 3, 7, math.ceil(#s18[1] * a5), v2)
	fn52(list, a3, a4 + s21 * pixel - 16 + a6 * 0.5, 3, 3, math.ceil(#list[1] * a5), v2)
	fn52(s27, a3, v1 + a6, 3, 8, math.ceil(#s27[1] * a5), v2)
end

s26.seraph_wings = {
	sky = function(a1, a2, a3, a4, a5)
		local v1 = fn1()
		local v2
		local v3 = a2 - (v1.callAt() - 0.1)

		if v3 < 0 then
			return
		end

		local v4 = (a2 - v1.fallAt() - 0.12) / 0.22

		if not (v4 >= 1) then
			v2 = min(fn6(v3 / 0.22), 1 - fn4(v4))
		else
			v2 = 0
		end

		local v5 = a2 - v1.fallAt() + 0.04
		local v6 = v5 >= 0 and v5 < 0.16 and 4 * sin(v5 / 0.16 * pi) or 0

		if v2 > 0 then
			fn59(a1, a2, a3, a4, v2, v6)
		end

		for i4 = 0, 5 do
			local v7 = a2 - v1.fallAt() - i4 * 0.03

			if v7 >= 0 and v7 < 0.55 then
				local v8 = v7 / 0.55
				local v9 = a3 + (i4 % 2 == 0 and 1 or -1) * (14 + i4 % 3 * 9 + 18 * fn6(v8))
				local v10 = a4 + 20 + i4 % 3 * 14 + 36 * v8

				fn53(v9, v10, 1 - v8 * v8)
			end
		end
	end,
	trail = function(fx, a1, arrowX, a2, a3)
		local v1 = fn1()
		local pixel = fx.pixel or 2

		fn22(arrowX, a3 - s21 * pixel, a2 - s21 * pixel + 6, 6, s25.gold, 0.45)
		fn22(arrowX, a3 - s21 * pixel, a2 - s21 * pixel + 6, 2.2, weight, 0.55)

		for i4 = 0, 7 do
			local v2 = v1.fallAt() + i4 * 0.05
			local v3 = a1 - v2

			if v3 >= 0 and v3 < 0.5 then
				local v4 = fn4((v2 - v1.fallAt()) / v1.FALL)
				local v5, v6 = M.tips(fx)
				local v7 = a3 + (v6 - a3) * v4 * v4 - s21 * pixel * 0.7
				local v8 = i4 % 2 == 0 and 1 or -1
				local v9 = v3 / 0.5

				fn53(arrowX + v8 * (5 + 16 * fn6(v9)), v7 + 12 * v9, 1 - v9 * v9)
			end
		end
	end,
	landing = function(a1, a2, ax, a3)
		if a2 < 0 or a2 >= 0.55 then
			return
		end

		local v1 = a3 - 8 * (a1.pixel or 2)

		if a2 < 0.24 then
			fn20(ax, v1, 44, 32, s25.amber, 0.8 * (1 - a2 / 0.24))
			fn20(ax, v1, 18, 16, weight, 0.85 * (1 - a2 / 0.24))
		end

		if a2 < 0.12 then
			fn24(ax, v1, 6, s25.gold, weight, 1)
		end

		local v2 = fn4(a2 / 0.5)

		for i4 = 0, 9 do
			local v3 = i4 * pi / 5 + 0.3
			local v4 = 8 + 34 * fn6(v2)

			fn53(ax + cos(v3) * v4, v1 + sin(v3) * v4 * 0.7 + 14 * v2 * v2, 1 - v2 * v2)
		end
	end,
	ground = function(a1, a2, a3, a4)
		local v1 = fn1()

		if a2 >= v1.callAt() and a2 < v1.landAt() then
			local v2 = fn4((a2 - v1.callAt()) / (v1.landAt() - v1.callAt()))

			fn20(a3, a4, 28, 9, s25.gold, 0.25 + 0.3 * v2)
		end

		local v3 = a2 - v1.landAt()

		if v3 >= 0 and v3 < 0.5 then
			local v4 = v3 / 0.5
			local v5 = 12 + 44 * fn6(v4)

			fn48(a3, a4, v5, v5 * 0.36, s25.gold, 1 - v4, 1)
			fn20(a3, a4, 40, 13, s25.gold, 0.45 * (1 - v4))
		end
	end,
	body = function(fx, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11)
		local v1 = fn1().landAt()
		local v2

		if a1 < v1 + 0.22 then
			v2 = fn4((a10 - 0.3) / 0.6)
		else
			v2 = 1 - fn4((a1 - v1 - 0.22) / 0.28)
		end

		if v2 <= 0 then
			fn51(a2, a3, a4, a5, a6, a7, a8, a9, s25.amber, s25.ivory, a11 * 0.7)

			return
		end

		local v3 = a1 - v1
		local v4 = v3 >= 0 and v3 < 0.18 and -5 * sin(v3 / 0.18 * pi) or 0
		local v5 = (fx.topY or (fx.footY or 0) - 52) + 16

		fn20(fx.x, v5 + v4, 46 * v2, 26 * v2, s25.amber, 0.5 * v2)
		fn52(s27, fx.x, v5 + v4, 4, 8, math.ceil(#s27[1] * v2), 1)
		fn51(a2, a3, a4, a5, a6, a7, a8, a9, s25.amber, s25.ivory, a11 * 0.7)
	end,
	front = function(fx, a1)
		local v1 = a1 - fn1().landAt()

		if v1 < 0 or v1 >= 0.75 then
			return
		end

		local v2 = 1 - fn4((v1 - 0.4) / 0.35)
		local v3 = fx.x or 0
		local v4 = (fx.topY or (fx.footY or 0) - 52) - 6

		fn20(v3, v4, 16, 7, s25.amber, 0.5 * v2)
		fn48(v3, v4, 11, 3.5, s25.gold, v2, 2)
	end
}

local function weight2(a1)
	return fn7(a1 / (2 * pi))
end

s26.seraph_aurora = {
	sky = function(a1, elapsed, ax, a2, a3)
		local v1 = fn1()
		local v2 = elapsed - (v1.callAt() - 0.1)

		if v2 < 0 or elapsed >= v1.fallAt() + 0.3 then
			return
		end

		local v3 = fn4(v2 / (v1.FORM + 0.4))
		local v4 = 1 - fn4((elapsed - v1.fallAt()) / 0.3)
		local v5 = a2 + 8

		for i4 = 0, 7 do
			local v6 = i4 * pi / 4 + elapsed * 0.8
			local v7 = (26 + 34 * fn6(v3)) * (i4 % 2 == 0 and 1 or 0.6)
			local v8 = fn7(i4 / 8 + elapsed * 0.5)

			fn46(ax, v5, v6, v7, 8, v8, 0.45 * v4)
			fn44(ax, v5, v6, v7, 8, v8, 0.8 * v4)
		end

		fn45(ax, v5, 22, 22, fn7(elapsed), 0.35 * v4)
		fn20(ax, v5, 30, 30, fn7(elapsed), 0.5 * v4)
		fn20(ax, v5, 12, 12, weight, 0.8 * v4)
		fn24(ax, v5, 4, fn7(elapsed * 2), weight, v4)
	end,
	trail = function(a1, a2, arrowX, a3, a4)
		local v1 = fn1()
		local pixel = a1.pixel or 2
		local v2 = a3 - s21 * pixel
		local v3 = fn4((a2 - v1.fallAt()) / v1.FALL)
		local v4 = min(v2 - (a4 - s21 * pixel) + 24, 40 + 150 * v3)

		for i4 = 0, 13 do
			local v5 = 1 - i4 / 13

			fn20(arrowX, v2 + 10 - v4 * i4 / 13, 5 + 12 * v5, 7 + 5 * v5, fn7(a2 * 1.4 + i4 * 0.07), 0.6 * v5)
		end

		fn22(arrowX, v2 - v4, v2 + 6, 3, weight, 0.75)
	end,
	landing = function(a1, a2, ax, a3)
		if a2 < 0 or a2 >= 0.45 then
			return
		end

		local v1 = a3 - 8 * (a1.pixel or 2)
		local v2 = a2 / 0.45

		if a2 < 0.22 then
			fn20(ax, v1, 46, 34, fn7(a2 * 4), 0.8 * (1 - a2 / 0.22))
			fn20(ax, v1, 20, 16, weight, 0.9 * (1 - a2 / 0.22))
		end

		if a2 < 0.12 then
			fn24(ax, v1, 6, fn7(a2 * 5), weight, 1)
		end

		for i4 = 0, 7 do
			local v3 = i4 * pi / 4 + pi / 8
			local v4 = fn7(i4 / 8 + a2)

			fn46(ax, v1, v3, 18 + 44 * fn6(v2), 8, v4, 0.45 * (1 - v2))
			fn44(ax, v1, v3, 18 + 44 * fn6(v2), 8, v4, 0.85 * (1 - v2))
		end
	end,
	ground = function(a1, a2, arrowX, a3)
		local v1 = fn1()
		local v2 = v1.callAt() - 0.06

		if v2 <= a2 then
			local skyY = a1.skyY or a3 - 200
			local v3 = fn4((a2 - v2) / (v1.fallAt() + 0.12 - v2))
			local v4 = fn4((a2 - v1.landAt()) / 0.36)
			local v5 = (a3 - skyY) * v3 * v3 * (1 - v4 * v4)

			if v5 > 4 then
				local UnitSpawn = require("src.ui.effects").unit_spawn

				s5.push()
				s5.translate(0, skyY)
				fn19()
				UnitSpawn.drawPrismBeam("aurora", arrowX, v5, 0.62, 0.5, a2)
				fn18()
				UnitSpawn.drawPrismBeam("aurora", arrowX, v5, 0.62, 0.55, a2)
				fn19()
				s5.pop()
				s5.setShader()
				fn22(arrowX, skyY, skyY + v5, 5, weight, 0.3)
				fn20(arrowX, skyY + v5, 38, 11, weight, 0.35 * (1 - v4))
			end
		end

		local v6 = a2 - v1.landAt()

		if v6 >= 0 and v6 < 0.6 then
			local v7 = v6 / 0.6
			local v8 = 14 + 54 * fn6(v7)

			fn48(arrowX, a3, v8, v8 * 0.36, weight2, 1 - v7, 2)

			if v6 >= 0.1 then
				local v9 = (v6 - 0.1) / 0.5
				local v10 = 10 + 34 * fn6(v9)

				fn48(arrowX, a3, v10, v10 * 0.36, function(a4)
					return weight2(a4 + pi)
				end, 1 - v9, 1)
			end
		end
	end,
	body = function(fx, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11)
		fn51(a2, a3, a4, a5, a6, a7, a8, a9, fn7(a1 * 0.9 + 0.3), fn7(a1 * 0.9), a11)
		fn20(fx.x, (fx.footY or 0) - 12 - 20 * fn5(a10), 30 * a11, 30 * a11, fn7(a1 * 0.7), 0.4 * a11)
	end
}

local function fn60(a1, a2, a3, a4, a5, a6)
	local v1 = 0.36

	fn48(a1, a2, a3, a3 * v1, s25.gold, a6, 2, pi / 2, pi / 2 + 2 * pi * a4)
	fn48(a1, a2, a3 - 8, (a3 - 8) * v1, s25.ivory, a6, 1, -pi / 2, -pi / 2 + 2 * pi * a4)

	if a4 < 1 then
		return
	end

	for i4 = 0, 7 do
		local v2 = a5 + i4 * pi / 4

		fn50(a1 + cos(v2) * (a3 - 1), a2 + sin(v2) * (a3 - 1) * v1, s25.blue, weight, a6)
	end

	local v3 = a3 - 13

	for i5 = 0, 1 do
		local v4 = {}

		for i6 = 0, 2 do
			local v5 = -a5 * 1.3 + i5 * pi / 3 + i6 * 2 * pi / 3

			v4[i6 + 1] = {
				a1 + cos(v5) * v3,
				a2 + sin(v5) * v3 * v1
			}
		end

		for i7 = 1, 3 do
			local v6 = v4[i7]
			local v7 = v4[i7 % 3 + 1]

			fn49(v6[1], v6[2], v7[1], v7[2], s25.gold, a6)
		end
	end
end

local s29 = 3

local function fn61(fx, a1, a2)
	local v1 = fn1()
	local v2 = a1 - (v1.fallAt() - 0.02 + a2 * 0.13)

	if v2 < 0 then
		return nil
	end

	local footY = fx.footY or 0
	local v3 = (fx.topY or footY - 52) - 6
	local v4 = 0.42
	local v5 = fn4(v2 / v4)
	local v6 = footY + (v3 - footY) * fn6(v5)
	local v7 = 24 - 12 * fn6(v5)
	local v8

	if a2 == s29 - 1 then
		v8 = 1 - fn4((a1 - v1.landAt() - 0.35) / 0.3)
	else
		v8 = 1 - fn4((v2 - v4 * 0.7) / (v4 * 0.3))
	end

	if v8 <= 0 then
		return nil
	end

	return fx.x or 0, v6, v7, v7 * 0.34, v5 < 0.5 and s25.gold or s25.ivory, v8
end

local function fn62(fx, a1, a2)
	for i4 = 0, s29 - 1 do
		local v1, v2, v3, v4, weight3, v5 = fn61(fx, a1, i4)

		if v1 then
			if a2 then
				fn20(v1, v2 + v4 * 0.5, v3 + 4, v4 + 4, s25.amber, 0.35 * v5)
			end

			fn48(v1, v2, v3, v4, weight3, v5, 2, a2 and 0 or pi, a2 and pi or 2 * pi)
		end
	end
end

s26.seraph_seal = {
	sky = function(a1, a2, a3, a4, a5)
		local v1 = fn1()
		local v2 = a2 - (v1.callAt() - 0.06)

		if v2 < 0 or a2 >= v1.fallAt() + 0.2 then
			return
		end

		local v3 = 1 - fn4((a2 - v1.fallAt()) / 0.2)
		local v4 = fn6(v2 / 0.2)
		local v5 = a4 + 10

		for i4 = 0, 3 do
			fn44(a3, v5, i4 * pi / 2, (i4 % 2 == 0 and 34 or 22) * v4, 6, s25.gold, 0.8 * v3)
		end

		fn20(a3, v5, 26, 20, s25.amber, 0.55 * v3)
		fn20(a3, v5, 10, 10, weight, 0.7 * v3)
	end,
	trail = function(a1, a2, arrowX, a3, a4)
		local pixel = a1.pixel or 2

		fn22(arrowX, a4 - s21 * pixel, a3 - s21 * pixel + 6, 8, s25.gold, 0.5)
		fn22(arrowX, a4 - s21 * pixel, a3 - s21 * pixel + 6, 2.6, weight, 0.65)
	end,
	landing = function(fx, a1, arrowX, a2)
		if a1 < 0 or a1 >= 0.45 then
			return
		end

		local v1 = a2 - 8 * (fx.pixel or 2)

		if a1 < 0.22 then
			fn20(arrowX, v1, 42, 30, s25.amber, 0.8 * (1 - a1 / 0.22))
			fn20(arrowX, v1, 18, 16, weight, 0.9 * (1 - a1 / 0.22))
		end

		if a1 < 0.12 then
			fn24(arrowX, v1, 6, s25.gold, weight, 1)
		end

		local v2 = a1 / 0.45
		local footY = fx.footY or a2
		local v3 = 170 * fn6(min(1, a1 / 0.14))
		local v4 = 36 * (1 - v2 * v2)

		fn47(arrowX, footY - v3, footY, v4, s25.amber, 0.36 * (1 - v2))
		fn47(arrowX, footY - v3, footY, v4 * 0.5, s25.gold, 0.3 * (1 - v2))
		fn22(arrowX, footY - v3, footY, v4, s25.gold, 0.35 * (1 - v2))
		fn22(arrowX, footY - v3, footY, v4 * 0.3, weight, 0.65 * (1 - v2))
	end,
	ground = function(a1, a2, a3, a4)
		local v1 = fn1()
		local v2 = v1.callAt() - 0.1

		if a2 < v2 then
			return
		end

		local v3 = 1 - fn4((a2 - v1.landAt() - 0.2) / 0.35)

		if v3 <= 0 then
			return
		end

		local v4 = fn4((a2 - v2) / 0.3)
		local v5 = a2 - v1.landAt()
		local v6 = 38 + (v5 >= 0 and 6 * fn6(v5 / 0.3) or 0)

		fn45(a3, a4, v6 + 8, (v6 + 8) * 0.4, s25.amber, 0.22 * v3)
		fn20(a3, a4, v6 + 6, (v6 + 6) * 0.4, s25.gold, (0.3 + (v5 >= 0 and v5 < 0.2 and 0.4 * (1 - v5 / 0.2) or 0)) * v3)
		fn60(a3, a4, v6, v4, a2 * 0.7, v3)

		if v5 >= 0 and v5 < 0.55 then
			local v7 = v5 / 0.55

			if v5 < 0.12 then
				fn48(a3, a4, v6, v6 * 0.36, weight, 1 - v5 / 0.12, 2)
			end

			local v8 = v6 + 40 * fn6(v7)

			fn48(a3, a4, v8, v8 * 0.36, s25.gold, 1 - v7, 2)
		end
	end,
	body = function(fx, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11)
		fn62(fx, a1, false)
		fn51(a2, a3, a4, a5, a6, a7, a8, a9, s25.amber, s25.gold, a11 * 0.8)
	end,
	front = function(fx, a1)
		fn62(fx, a1, true)
	end
}

local function fn63(fx)
	local elapsed = fx.t or 0

	if fx.state == "charge" then
		fn54(fx, elapsed)

		return
	end

	local v1 = fn1()
	local style = s26[fx.style]
	local v2, arrowX, v3, v4, v5 = fn58(fx)

	fn55(fx, elapsed)
	fn56(fx, elapsed)
	style.sky(fx, elapsed, arrowX, v5, v4)

	if elapsed >= v1.callAt() then
		if elapsed < v1.fallAt() then
			local v6 = fn4((elapsed - v1.callAt()) / v1.FORM)
			local v7 = v3 - s21 * v2 * 0.5

			fn20(arrowX, v7, 16, 30, fn40(fx, elapsed), 0.35 + 0.4 * v6)

			if not (v6 < 0.35) then
				fn28(fx, arrowX, v3, 1, 1 - (v6 - 0.35) / 0.65 * 0.7)
			else
				fn24(arrowX, v7, v6 < 0.18 and 3 or 5, fn40(fx, elapsed), weight, 1)
			end
		elseif elapsed < v1.landAt() then
			local v8 = M.tipAt(fx, elapsed)

			style.trail(fx, elapsed, arrowX, v8, v3)
			fn20(arrowX, v8 - s21 * v2 * 0.5, 14, 32, fn40(fx, elapsed), 0.6)

			if fx.style == "seraph_aurora" then
				fn29(fx, arrowX, v8, fn7(elapsed * 1.2), 0.9)
			end

			fn28(fx, arrowX, v8, 1, 0.3)
		end
	end

	if style.front then
		style.front(fx, elapsed)
	end

	style.landing(fx, elapsed - v1.landAt(), arrowX, v4)
	fn57(fx, elapsed)
end

local function fn64(fx, elapsed)
	local v1 = fn1()
	local pixel = fx.pixel or 2
	local v2, v3 = M.tips(fx)
	local arrowX = fx.arrowX or fx.x or 0
	local v4 = elapsed - v1.landAt()
	local v5 = fn4((v4 - (fx.stand or v1.STAND)) / (fx.fade or v1.FADE))
	local weight3 = fn40(fx, elapsed)

	fn20(arrowX, v3 - s21 * pixel * 0.5, 12, 34, fx.style == "seraph_aurora" and weight3 or s25.amber, (0.5 + 0.12 * sin(v4 * 9)) * (1 - v5))

	if fx.style == "seraph_aurora" then
		fn29(fx, arrowX, v3, fn7(elapsed * 0.8), 0.85 * (1 - v5))
	end

	fn28(fx, arrowX, v3, 1 - v5, max(0.2 * (1 - v4 / 0.2), v5), s25.ivory)

	if v5 > 0 then
		local v6 = v3 - s21 * pixel

		fn22(arrowX, v6 - 60 * v5, v6 + s21 * pixel * (1 - v5), 5 * (1 - v5), weight3, 0.6 * (1 - v5))
		fn22(arrowX, v6 - 60 * v5, v6 + s21 * pixel * (1 - v5), 1.6, weight, 0.6 * (1 - v5))
	end
end

local function fn65(a1, a2, a3, a4, a5, a6, a7, a8, a9)
	local v1 = fn1()
	local elapsed = a1.t or 0

	if elapsed < v1.callAt() then
		return
	end

	local v2 = fn4((elapsed - v1.callAt()) / (v1.landAt() - v1.callAt()))
	local v3 = fn4((elapsed - v1.landAt()) / 0.45)
	local v4 = fn5(v2 * 1.6) * (1 - v3)

	s26[a1.style].body(a1, elapsed, a2, a3, a4, a5, a6, a7, a8, a9, v2, v4)
end

M.drawSeraph, M.seraphStanding, M.seraphBody = fn63, fn64, fn65

return M
