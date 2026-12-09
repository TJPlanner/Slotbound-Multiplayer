-- Submodule: src.ui.effects.chain_snipe

local M = {}
local floor = math.floor
local max = math.max
local min = math.min
local sin = math.sin
local cos = math.cos
local pi = math.pi
local sqrt = math.sqrt
local abs = math.abs

local function fn1(a1, a2, a3)
	return {
		(a1 + 0.25) / 255,
		(a2 + 0.25) / 255,
		(a3 + 0.25) / 255
	}
end

local s1 = {
	cyan = fn1(105, 198, 255),
	sky = fn1(135, 208, 255),
	pale = fn1(190, 226, 255),
	ice = fn1(223, 250, 255),
	deep = fn1(91, 151, 193),
	navy = fn1(53, 55, 87),
	white = {
		1,
		1,
		1
	}
}

M.P = s1

local function fn2()
	return require("src.game.projectiles").chain_snipe
end

local function fn3(a1)
	return a1 < 0 and 0 or a1 > 1 and 1 or a1
end

local function fn4(a1)
	a1 = 1 - fn3(a1)

	return 1 - a1 * a1 * a1
end

local function fn5(a1)
	a1 = a1 % 1 * 6

	local v1 = floor(a1)
	local v2 = a1 - floor(a1)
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
		0.35 + 0.65 * v3[1],
		0.35 + 0.65 * v3[2],
		0.35 + 0.65 * v3[3]
	}
end

local s2

local function fn6()
	s2.setBlendMode("add", "alphamultiply")
end

local function fn7()
	s2.setBlendMode("alpha", "alphamultiply")
end

local s3 = {}

local function fn8(a1, a2, a3, distFn)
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

local function fn9()
	return fn8("glow", 64, 64, function(a1, a2)
		return math.exp(-(a1 * a1 + a2 * a2) * 3.2) - 0.04
	end)
end

local function fn10()
	return fn8("ring", 64, 64, function(a1, a2)
		return math.exp(-((sqrt(a1 * a1 + a2 * a2) - 0.8) / 0.09)^2)
	end)
end

local function fn11()
	return fn8("line", 8, 64, function(a1)
		return math.exp(-a1 * a1 * 5) - 0.03
	end)
end

local function fn12(hitX, hitY, a1, a2, a3, a4)
	local v1 = fn9()

	if not v1 or a4 <= 0 or a1 <= 0 then
		return
	end

	fn6()
	s2.setColor(a3[1], a3[2], a3[3], min(1, a4))
	s2.draw(v1, hitX, hitY, 0, a1 / 32, a2 / 32, 32, 32)
	fn7()
end

local function fn13(tx, hitY, a1, a2, a3, a4)
	local v1 = fn9()

	if not v1 or a4 <= 0 or a1 <= 0 then
		return
	end

	fn7()
	s2.setColor(a3[1], a3[2], a3[3], min(1, a4))
	s2.draw(v1, tx, hitY, 0, a1 / 32, a2 / 32, 32, 32)
end

local function fn14(hitX, hitY, a1, a2, a3, a4)
	local v1 = fn10()

	if not v1 or a4 <= 0 or a1 <= 0 then
		return
	end

	fn6()
	s2.setColor(a3[1], a3[2], a3[3], min(1, a4))
	s2.draw(v1, hitX, hitY, 0, a1 / 25.6, a2 / 25.6, 32, 32)
	fn7()
end

local function fn15(hitX, hitY, tx, ty, a1, a2, a3, a4)
	local v1 = fn11()
	local v2 = sqrt((tx - hitX)^2 + (ty - hitY)^2)

	if not v1 or a3 <= 0 or v2 < 0.5 or a1 <= 0 then
		return
	end

	local angle = math.atan2(ty - hitY, tx - hitX) - pi / 2

	if a4 then
		fn7()
		s2.setColor(a2[1], a2[2], a2[3], min(1, a3 * a4))
		s2.draw(v1, hitX, hitY, angle, a1 / 8, v2 / 64, 4, 0)
	end

	fn6()
	s2.setColor(a2[1], a2[2], a2[3], min(1, a3))
	s2.draw(v1, hitX, hitY, angle, a1 / 8, v2 / 64, 4, 0)
	fn7()
end

local function fn16(a1, a2, a3, a4)
	s2.setColor(a3[1], a3[2], a3[3], a4 or 1)
	s2.rectangle("fill", floor(a1 * 0.5) * 2, floor(a2 * 0.5) * 2, 2, 2)
end

local function fn17(hitX, hitY, a1, a2, a3, a4)
	for i = 1, a1 do
		local v1 = i == a1 and a2 or a3 or s1.white

		fn16(hitX - 1 + i * 2, hitY - 1, v1, a4)
		fn16(hitX - 1 - i * 2, hitY - 1, v1, a4)
		fn16(hitX - 1, hitY - 1 + i * 2, v1, a4)
		fn16(hitX - 1, hitY - 1 - i * 2, v1, a4)
	end

	fn16(hitX - 1, hitY - 1, a3 or s1.white, a4)
end

local function fn18(hitX, hitY, tx, ty, a1, a2)
	if a2 <= 0 then
		return
	end

	s2.setColor(a1[1], a1[2], a1[3], min(1, a2))

	local v1 = max(1, math.ceil(max(abs(tx - hitX), abs(ty - hitY)) / 2))
	local seen = {}

	for i = 0, v1 do
		local v2 = floor((hitX + (tx - hitX) * i / v1) * 0.5)
		local v3 = floor((hitY + (ty - hitY) * i / v1) * 0.5)
		local v4 = v2 * 65536 + v3

		if not seen[v4] then
			seen[v4] = true

			s2.rectangle("fill", v2 * 2, v3 * 2, 2, 2)
		end
	end
end

local function fn19(hitX, hitY, a1, a2, a3, a4, a5)
	if a4 <= 0 or a1 < 1 then
		return
	end

	local valType = type(a3) == "function" and a3

	if not valType then
		s2.setColor(a3[1], a3[2], a3[3], min(1, a4))
	end

	local seen = {}

	for i = 0, (a5 or 1) - 1 do
		local v1 = a1 - i * 2
		local v2 = max(0, a2 - i * 2)

		if v1 > 0 then
			local v3 = max(8, math.ceil(2 * pi * max(v1, v2) / 1.5))

			for j = 0, v3 do
				local v4 = 2 * pi * j / v3
				local v5 = floor((hitX + cos(v4) * v1) * 0.5)
				local v6 = floor((hitY + sin(v4) * v2) * 0.5)
				local v7 = v5 * 65536 + v6

				if not seen[v7] then
					seen[v7] = true

					if valType then
						local v8 = valType(v4)

						s2.setColor(v8[1], v8[2], v8[3], min(1, a4))
					end

					s2.rectangle("fill", v5 * 2, v6 * 2, 2, 2)
				end
			end
		end
	end
end

local function fn20(tx, ty, a1, a2)
	fn16(tx - 3, ty - 1, a1, a2)
	fn16(tx + 1, ty - 1, a1, a2)
	fn16(tx - 1, ty - 3, a1, a2)
	fn16(tx - 1, ty + 1, a1, a2)
	fn16(tx - 1, ty - 1, s1.white, a2)
end

local s4 = {}
local s5 = {}

function M.useSheet(a1, a2)
	s4[a1] = a2 or false
end

local function fn21(a1)
	if s4[a1] == nil then
		local ok, res = pcall(love.graphics.newImage, a1)

		if ok and res then
			res:setFilter("nearest", "nearest")
		end

		s4[a1] = ok and res or false
	end

	local v1 = s4[a1]

	if not v1 then
		return nil
	end

	if not s5[a1] then
		s5[a1] = love.graphics.newQuad(0, 0, 16, 16, v1:getDimensions())
	end

	return v1, s5[a1]
end

local s6

local function fn22()
	if s6 == nil then
		local ok, res = pcall(love.graphics.newShader, "      vec4 effect(vec4 color, Image tex, vec2 uv, vec2 sc) { return vec4(color.rgb, color.a * step(0.5, Texel(tex, uv).a)); }\n    ")

		s6 = ok and res or false
	end

	return s6 or nil
end

local function fn23(unit, a1, a2, a3, a4)
	local v1, v2 = fn21(unit.sheet or fn2().SHEET)

	if not v1 or a3 <= 0 then
		return
	end

	local v3, v4 = fn2().pose(unit)
	local v5 = fn2().texel(unit)

	a1, a2 = fn2().snap(unit, a1, a2)

	if a4 then
		local v6 = fn22()

		if not v6 then
			return
		end

		s2.setShader(v6)
		s2.setColor(a4[1], a4[2], a4[3], min(1, a3))
	else
		s2.setShader()
		s2.setColor(1, 1, 1, min(1, a3))
	end

	s2.draw(v1, v2, a1, a2, v3, v5 * v4, v5, 8, 8)
	s2.setShader()
end

local function fn24(unit, a1, a2)
	local v1 = fn2().texel(unit)

	fn6()

	for i, item in ipairs({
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
		fn23(unit, unit.x + item[1] * v1, unit.y + item[2] * v1, a2, a1)
	end

	fn7()
end

local function fn25(unit)
	return fn2().at(unit, unit.x, unit.y, unit.tip or fn2().TIP, 0, fn2().texel(unit))
end

local function fn26(unit)
	return fn2().at(unit, unit.x, unit.y, -(unit.tail or fn2().TAIL), 0, fn2().texel(unit))
end

local s7 = 0.32

local function fn27(unit)
	local v1 = (unit.t or 0) - (unit.aimAt or 0)

	return v1, fn3(v1 / s7)
end

local function fn28(ctx)
	local v1 = max(10, ctx.th or 12)

	return v1 * 0.8, v1
end

local function fn29(a1, a2, a3, a4, a5, a6, a7)
	for i = 0, a5 - 1 do
		fn16(a1 - 1 + a3 * i * 2, a2 - 1, a6, a7)
		fn16(a1 - 1, a2 - 1 + a4 * i * 2, a6, a7)
	end
end

local function fn30(a1, a2, a3, a4, a5, a6, a7)
	for i, item in ipairs({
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
		local v1 = a1 + item[1] * a3
		local v2 = a2 + item[2] * a4

		fn29(v1, v2, -item[1], -item[2], 3, a5, a7)
		fn16(v1 - 1, v2 - 1, a6, a7)
	end
end

local function fn31(ctx, a1, a2)
	if not ctx.tx then
		return
	end

	local v1, v2 = fn28(ctx)
	local v3 = fn4(a2)
	local v4 = v1 + 16 * (1 - v3)
	local v5 = v2 + 12 * (1 - v3)
	local v6 = a2 >= 0.75
	local tx = ctx.tx
	local ty = ctx.ty

	if ctx.shot == 2 and ctx.from and a1 < 0.16 then
		local v7 = fn4(a1 / 0.16)

		tx, ty = ctx.from.x + (ctx.tx - ctx.from.x) * v7, ctx.from.y + (ctx.ty - ctx.from.y) * v7 - 18 * sin(v7 * pi)
		v4, v5 = v1 + 16, v2 + 12

		fn15(ctx.from.x, ctx.from.y, tx, ty, 3, s1.cyan, 0.5 * (1 - v7), 0.6)
	end

	local v8 = v6 and floor((ctx.t or 0) / 0.04) % 2 == 0 and s1.white or s1.cyan

	fn13(tx, ty, v4 + 6, v5 + 6, s1.cyan, 0.12 + 0.12 * v3)
	fn30(tx, ty, v4, v5, v8, s1.white, 1)

	if not v6 then
		fn16(tx - 1, ty - 1, s1.white, 1)
	else
		fn20(tx, ty, s1.cyan, 1)
	end

	if ctx.mx and a1 > 0.12 then
		local v9 = fn3((a1 - 0.12) / 0.12)

		fn15(ctx.mx, ctx.my, tx, ty, 1.6, s1.cyan, (0.35 + 0.25 * (floor((ctx.t or 0) / 0.05) % 2)) * v9, 0.5)
	end
end

local function fn32(unit)
	local elapsed = unit.t or 0
	local tx, ty = fn26(unit)
	local v1 = unit.state == "flight" and 1 or 1 - fn3(((unit.t or 0) - (unit.endT or 0)) / 0.25)

	if v1 <= 0 then
		return
	end

	fn15(unit.sx, unit.sy, tx, ty, 6, s1.cyan, 0.45 * v1, 0.5)
	fn15(unit.sx, unit.sy, tx, ty, 2, s1.white, 0.8 * v1)

	if unit.state == "flight" then
		fn12(unit.x, unit.y, 10, 6, s1.cyan, 0.55)
		fn24(unit, s1.ice, 0.8)
		fn23(unit, unit.x, unit.y, 1)
	end

	if elapsed < 0.12 then
		local v2 = elapsed / 0.12

		fn12(unit.sx, unit.sy, 16, 16, s1.cyan, 0.8 * (1 - v2))
		fn14(unit.sx, unit.sy, 6 + 14 * v2, 6 + 14 * v2, s1.ice, 0.8 * (1 - v2))
	end
end

local function fn33(a1, a2)
	local hitX = a1.hitX or a1.x
	local hitY = a1.hitY or a1.y
	local v1 = fn3(a2 / 0.5)

	if a2 < 0.14 then
		fn12(hitX, hitY, 26, 26, s1.cyan, 0.8 * (1 - a2 / 0.14))
		fn17(hitX, hitY, a2 < 0.07 and 5 or 3, s1.cyan, s1.white, 1)
	end

	if a2 < 0.12 then
		fn30(hitX, hitY, 10 * (1 - a2 / 0.12) + 3, 10 * (1 - a2 / 0.12) + 3, s1.white, s1.cyan, 1)
	end

	for i = 0, 7 do
		local v2 = i * pi / 4 + 0.35 + i % 2 * 0.2
		local v3 = 6 + 30 * fn4(v1) * (i % 2 == 0 and 1 or 0.7)
		local v4 = hitX + cos(v2) * v3
		local v5 = hitY + sin(v2) * v3 * 0.8 + 26 * v1 * v1

		if v1 < 1 then
			fn16(v4 - 1, v5 - 1, v1 < 0.5 and s1.white or s1.pale, 1 - v1)
			fn16(v4 - 1 - cos(v2) * 2, v5 - 1 - sin(v2) * 2, s1.cyan, (1 - v1) * 0.8)
		end
	end

	local v6 = fn3(a2 / 0.3)

	if v6 < 1 then
		fn14(hitX, hitY, 6 + 18 * fn4(v6), 6 + 14 * fn4(v6), s1.ice, 0.6 * (1 - v6))
	end
end

local function fn34(ctx, a1, a2)
	if not ctx.tx then
		return
	end

	local v1, v2 = fn28(ctx)
	local tx = ctx.tx
	local ty = ctx.ty

	if ctx.shot == 2 and ctx.from and a1 < 0.2 then
		local v3 = fn4(a1 / 0.2)

		for i = 0, 16 do
			local v4 = i / 16

			if v4 <= v3 then
				local hitX = ctx.from.x + (ctx.tx - ctx.from.x) * v4
				local hitY = ctx.from.y + (ctx.ty - ctx.from.y) * v4 - 30 * sin(v4 * pi)

				fn12(hitX, hitY, 5, 5, fn5(v4 + (ctx.t or 0)), 0.8 * (1 - fn3((a1 - 0.12) / 0.08)))
			end
		end
	end

	local v5 = (v1 + v2) * 0.8 + 22 * (1 - fn4(a2))

	fn19(tx, ty, v5, v5 * 0.8, function(a3)
		return fn5(a3 / (2 * pi) + (ctx.t or 0) * 0.8)
	end, 0.9, 1)
	fn14(tx, ty, v5, v5 * 0.8, fn5((ctx.t or 0) * 1.2), 0.5)

	if a2 >= 0.75 then
		fn17(tx, ty, 2, fn5((ctx.t or 0) * 2), s1.white, 1)
	end

	if ctx.mx then
		local v6 = fn5((ctx.t or 0) * 1.5)

		fn12(ctx.mx, ctx.my, 8 + 10 * a2, 8 + 10 * a2, v6, 0.3 + 0.4 * a2)

		if a2 > 0.4 then
			fn17(ctx.mx, ctx.my, a2 > 0.8 and 3 or 2, v6, s1.white, 1)
		end
	end
end

local function fn35(unit)
	local elapsed = unit.t or 0

	if unit.state == "flight" then
		local tx, ty = fn26(unit)
		local v1 = min(unit.travel or 0, 30 + 260 * elapsed)

		for i = 0, 13 do
			local v2 = 1 - i / 13
			local hitX = tx - unit.dirX * v1 * i / 13
			local hitY = ty - unit.dirY * v1 * i / 13

			fn12(hitX, hitY, 3 + 8 * v2, 3 + 6 * v2, fn5(elapsed * 1.6 + i * 0.07), 0.65 * v2)
		end

		fn15(tx - unit.dirX * v1, ty - unit.dirY * v1, tx, ty, 2, s1.white, 0.7)
		fn24(unit, fn5(elapsed * 2), 0.9)
		fn23(unit, unit.x, unit.y, 1)
	end

	if elapsed < 0.14 then
		local v3 = elapsed / 0.14

		fn12(unit.sx, unit.sy, 18, 18, fn5(elapsed * 4), 0.8 * (1 - v3))

		for j = 0, 5 do
			local v4 = j * pi / 3

			fn15(unit.sx, unit.sy, unit.sx + cos(v4) * (6 + 18 * v3), unit.sy + sin(v4) * (6 + 18 * v3), 3, fn5(j / 6), 0.8 * (1 - v3))
		end
	end
end

local function fn36(a1, a2)
	local hitX = a1.hitX or a1.x
	local hitY = a1.hitY or a1.y
	local v1 = fn3(a2 / 0.45)

	if a2 < 0.16 then
		fn12(hitX, hitY, 30, 30, s1.white, 0.75 * (1 - a2 / 0.16))
		fn17(hitX, hitY, a2 < 0.08 and 5 or 3, fn5(a2 * 6), s1.white, 1)
	end

	for i = 0, 7 do
		local v2 = i * pi / 4 + pi / 8
		local v3 = fn5(i / 8 + a2)
		local v4 = 10 + 34 * fn4(v1)

		fn15(hitX, hitY, hitX + cos(v2) * v4, hitY + sin(v2) * v4, 5 * (1 - v1) + 1, v3, 0.85 * (1 - v1), 0.5)
	end

	local v5 = 8 + 30 * fn4(v1)

	fn19(hitX, hitY, v5, v5 * 0.75, function(a3)
		return fn5(a3 / (2 * pi) + a2)
	end, 1 - v1, 1)
end

local function fn37(ctx)
	local v1 = (ctx.tx or 0) - (ctx.mx or 0)
	local v2 = (ctx.ty or 0) - (ctx.my or 0)
	local dist = sqrt(v1 * v1 + v2 * v2)

	if dist < 1 then
		return 1, 0
	end

	return v1 / dist, v2 / dist
end

local function fn38(hitX, hitY, a1, a2, a3, a4, a5)
	local v1 = max(2, a3 * 0.3)
	local v2 = a3
	local v3 = 18
	local v4

	for i = 0, v3 do
		local v5 = i / v3 * 2 * pi
		local cosA = cos(v5) * v1
		local sinA = sin(v5) * v2
		local v6 = hitX + a1 * cosA - a2 * sinA
		local v7 = hitY + a2 * cosA + a1 * sinA

		if v4 then
			fn18(v4[1], v4[2], v6, v7, a4, a5)
		end

		v4 = {
			v6,
			v7
		}
	end
end

local function fn39(ctx, a1, a2, a3)
	if not ctx.tx or not ctx.mx then
		return
	end

	local v1, v2 = fn37(ctx)

	if (ctx.shot or 1) > 1 and ctx.from and a1 < 0.18 then
		local v3 = fn3(a1 / 0.18)
		local v4 = 7
		local v5 = ctx.from.x
		local v6 = ctx.from.y

		for i = 1, v4 do
			local v7 = i / v4
			local v8 = ctx.from.x + (ctx.tx - ctx.from.x) * v7
			local v9 = ctx.from.y + (ctx.ty - ctx.from.y) * v7 + (i < v4 and ((i * 7 + floor((ctx.t or 0) * 40)) % 5 - 2) * 3 or 0)

			fn18(v5, v6, v8, v9, i % 2 == 0 and s1.white or s1.cyan, 1 - v3)

			v5, v6 = v8, v9
		end

		fn12(ctx.tx, ctx.ty, 14, 14, s1.cyan, 0.6 * (1 - v3))
	end

	for j = 0, a3 and -1 or 2 do
		local v10 = fn3((a2 - j * 0.25) / 0.25)

		if v10 > 0 then
			local v11 = 10 + j * 12
			local hitX = ctx.mx + v1 * v11
			local hitY = ctx.my + v2 * v11
			local v12 = (6 + j * 2) * fn4(v10)

			fn12(hitX, hitY, v12 * 0.6, v12 * 1.2, s1.cyan, 0.35 * v10)
			fn38(hitX, hitY, v1, v2, v12, (floor((ctx.t or 0) / 0.05) + j) % 2 == 0 and s1.white or s1.cyan, 1)
		end
	end

	if a2 >= 0.75 then
		fn15(ctx.mx, ctx.my, ctx.tx, ctx.ty, 1.4, s1.cyan, 0.35, 0.5)
	end
end

local function fn40(unit)
	local elapsed = unit.t or 0
	local range = unit.range or 460
	local tx = unit.sx + unit.dirX * range
	local ty = unit.sy + unit.dirY * range
	local v1 = 1 - fn3(elapsed / 0.22)

	if v1 > 0 then
		fn15(unit.sx, unit.sy, tx, ty, 12 * v1 + 2, s1.cyan, 0.6 * v1, 0.4)
		fn15(unit.sx, unit.sy, tx, ty, 3 * v1 + 1, s1.white, 0.9 * v1)
	end

	if unit.state == "flight" then
		local tx2, ty2 = fn26(unit)
		local v2 = max(0, (unit.travel or 0) - 70)

		fn15(unit.sx + unit.dirX * v2, unit.sy + unit.dirY * v2, tx2, ty2, 5, s1.cyan, 0.6, 0.5)
		fn15(unit.sx + unit.dirX * v2, unit.sy + unit.dirY * v2, tx2, ty2, 2, s1.white, 0.8)

		for i = 0, 2 do
			local v3 = fn3(elapsed / 0.3 - i * 0.15)

			if v3 > 0 and v3 < 1 then
				local v4 = 10 + i * 12 + 120 * v3

				fn38(unit.sx + unit.dirX * v4, unit.sy + unit.dirY * v4, unit.dirX, unit.dirY, (6 + i * 2) * (1 + v3), s1.cyan, 1 - v3)
			end
		end

		fn12(unit.x, unit.y, 10, 7, s1.white, 0.6)
		fn24(unit, s1.cyan, 0.9)
		fn23(unit, unit.x, unit.y, 1)
	end
end

local function fn41(a1, a2)
	local hitX = a1.hitX or a1.x
	local hitY = a1.hitY or a1.y
	local v1 = fn3(a2 / 0.4)

	if a2 < 0.12 then
		fn12(hitX, hitY, 22, 30, s1.white, 0.85 * (1 - a2 / 0.12))
		fn15(hitX + a1.dirY * 22, hitY - a1.dirX * 22, hitX - a1.dirY * 22, hitY + a1.dirX * 22, 3, s1.white, 0.9 * (1 - a2 / 0.12))
	end

	for i = 0, 8 do
		local v2 = (i - 4) * 0.16
		local cosA = cos(v2)
		local sinA = sin(v2)
		local v3 = a1.dirX * cosA - a1.dirY * sinA
		local v4 = a1.dirY * cosA + a1.dirX * sinA
		local v5 = 4 + 44 * fn4(v1) * (0.6 + i % 3 * 0.2)

		if v1 < 1 then
			local tx = hitX + v3 * v5
			local ty = hitY + v4 * v5 + 10 * v1 * v1

			fn15(tx - v3 * 6, ty - v4 * 6, tx, ty, 2, i % 2 == 0 and s1.white or s1.cyan, 1 - v1)
		end
	end

	fn14(hitX, hitY, 4 + 16 * fn4(v1), 8 + 26 * fn4(v1), s1.cyan, 0.7 * (1 - v1))
end

local s8 = {
	"......w......",
	".....wcw.....",
	"....wcpcw....",
	".c.wcpwpcw.c.",
	"cpcwcpwpcwcpc",
	".c.wcpwpcw.c.",
	"....wcpcw....",
	".....wcw.....",
	"......w......"
}
local s9 = {
	w = s1.white,
	c = s1.cyan,
	p = s1.pale
}

local function fn42(a1, hitY, a2, a3, a4)
	local count = #s8
	local v1 = (count + 1) / 2
	local v2 = a2 * v1
	local v3 = floor(a1 * 0.5) * 2 - 13
	local v4 = floor(hitY * 0.5) * 2 - 9

	for i = 1, count do
		if v2 >= abs(i - v1) then
			local v5 = s8[i]

			for j = 1, #v5 do
				local v6 = v5:sub(j, j)
				local v7 = s9[v6]

				if v7 then
					if a4 and v6 == "c" then
						v7 = a4
					end

					s2.setColor(v7[1], v7[2], v7[3], a3)
					s2.rectangle("fill", v3 + (j - 1) * 2, v4 + (i - 1) * 2, 2, 2)
				end
			end
		end
	end
end

local function fn43(ctx, a1, a2)
	if not ctx.tx then
		return
	end

	local v1, v2 = fn28(ctx)
	local tx = ctx.tx
	local hitY = ctx.ty - v2 - 14

	if ctx.shot == 2 and ctx.from and a1 < 0.2 then
		local v3 = fn4(a1 / 0.2)

		for i = 0, 5 do
			local v4 = i * pi / 3
			local v5 = ctx.from.x + cos(v4) * 14
			local v6 = ctx.from.y - 20 + sin(v4) * 10
			local hitX = v5 + (tx - v5) * v3
			local hitY2 = v6 + (hitY - v6) * v3 - 16 * sin(v3 * pi)

			fn16(hitX - 1, hitY2 - 1, i % 2 == 0 and s1.white or s1.cyan, 1)
			fn12(hitX, hitY2, 5, 5, s1.cyan, 0.5)
		end

		if a1 < 0.12 then
			return
		end
	end

	local v7 = fn4(a2 * 1.4)
	local v8 = a2 >= 0.75 and floor((ctx.t or 0) / 0.06) % 2 == 0 and s1.white or nil

	fn13(tx, hitY, 20, 16, s1.cyan, 0.22 * v7)
	fn12(tx, hitY, 22, 18, s1.cyan, 0.4 * v7)

	local v9 = 14 + 10 * (1 - fn4(a2))

	fn19(tx, hitY, v9, v9 * 0.7, s1.pale, v7, 1)

	for j = 0, 3 do
		local v10 = j * pi / 2 + (ctx.t or 0) * 2.4

		fn20(tx + cos(v10) * v9, hitY + sin(v10) * v9 * 0.7, s1.cyan, v7)
	end

	fn42(tx, hitY, v7, 1, v8)

	if v7 > 0.6 then
		fn15(tx, hitY + 9, ctx.tx, ctx.ty - v2 + 4, 1.4, s1.pale, 0.4 * v7)
	end
end

local function fn44(unit)
	local elapsed = unit.t or 0

	if unit.state == "flight" then
		for i = 1, 6 do
			local v1 = i * 14

			if v1 < (unit.travel or 0) then
				local v2, v3 = fn26(unit)
				local hitX = v2 - unit.dirX * v1
				local hitY = v3 - unit.dirY * v1 + (i % 2 == 0 and 3 or -3)
				local v4 = 1 - i / 7

				fn16(hitX - 1, hitY - 1, i % 2 == 0 and s1.white or s1.pale, v4)

				if i <= 2 then
					fn12(hitX, hitY, 4, 4, s1.cyan, 0.4 * v4)
				end
			end
		end

		fn12(unit.x, unit.y, 9, 6, s1.cyan, 0.5)
		fn24(unit, s1.pale, 0.8)
		fn23(unit, unit.x, unit.y, 1)
	end

	if elapsed < 0.12 then
		local v5 = elapsed / 0.12

		fn12(unit.sx, unit.sy, 14, 14, s1.cyan, 0.8 * (1 - v5))
		fn17(unit.sx, unit.sy, v5 < 0.5 and 3 or 2, s1.cyan, s1.white, 1)
	end
end

local function fn45(a1, a2)
	local hitX = a1.hitX or a1.x
	local hitY = a1.hitY or a1.y
	local v1 = fn3(a2 / 0.45)

	if a2 < 0.12 then
		fn12(hitX, hitY, 22, 22, s1.white, 0.8 * (1 - a2 / 0.12))
		fn17(hitX, hitY, 4, s1.cyan, s1.white, 1)
	end

	local v2 = (a1.aimTop or hitY - 16) - 14

	for i = 0, 9 do
		local v3 = i * pi / 5 + 0.2
		local v4 = 4 + 30 * fn4(v1)
		local tx = hitX + cos(v3) * v4
		local ty = v2 + sin(v3) * v4 * 0.7 + 30 * v1 * v1

		if v1 < 1 then
			fn20(tx, ty, i % 2 == 0 and s1.cyan or s1.pale, 1 - v1)
		end
	end

	if a2 < 0.1 then
		fn42(hitX, v2, 1, 1 - a2 / 0.1, s1.white)
	end
end

local s10 = {
	ink = fn1(43, 41, 40),
	night = fn1(41, 59, 108),
	dusk = fn1(74, 104, 159),
	gold = fn1(247, 240, 161),
	cream = fn1(255, 252, 216),
	amber = fn1(168, 141, 85),
	cyan = fn1(105, 198, 255),
	ice = fn1(152, 215, 254),
	white = {
		1,
		1,
		1
	}
}

M.E = s10

local function fn46(a1)
	return fn8("sun" .. a1, 128, 128, function(a2, a3)
		local dist = sqrt(a2 * a2 + a3 * a3)

		if dist >= 1 then
			return 0
		end

		return (0.5 + 0.5 * cos(a1 * math.atan2(a3, a2)))^6 * (1 - dist)^1.4 * min(1, dist * 4)
	end)
end

local function fn47(hitX, hitY, a1, a2, a3, a4, a5, a6)
	local v1 = fn46(a3)

	if not v1 or a5 <= 0 or a1 <= 0 then
		return
	end

	if a6 then
		fn7()
		s2.setColor(a6[1], a6[2], a6[3], min(1, a5 * 0.5))
		s2.draw(v1, hitX, hitY, a2, a1 / 64, a1 / 64, 64, 64)
	end

	fn6()
	s2.setColor(a4[1], a4[2], a4[3], min(1, a5))
	s2.draw(v1, hitX, hitY, a2, a1 / 64, a1 / 64, 64, 64)
	fn7()
end

local function fn48(hitX, hitY, a1, a2, a3)
	if a3 <= 0 or a1 < 1 then
		return
	end

	s2.setColor(a2[1], a2[2], a2[3], min(1, a3))

	local v1 = floor(hitX * 0.5)
	local v2 = floor(hitY * 0.5)
	local v3 = a1 * 0.5

	for i = -math.ceil(v3), math.ceil(v3) do
		for j = -math.ceil(v3), math.ceil(v3) do
			if (j + 0.5)^2 + (i + 0.5)^2 <= v3 * v3 then
				s2.rectangle("fill", (v1 + j) * 2, (v2 + i) * 2, 2, 2)
			end
		end
	end
end

local function fn49(hitX, hitY, a1, a2, elapsed, a3)
	if a2 <= 0 or a1 < 1 then
		return
	end

	fn47(hitX, hitY, a1 * 3.2, elapsed * 0.6, 8, s10.gold, 0.55 * a2, s10.amber)
	fn12(hitX, hitY, a1 * 2.2, a1 * 2.2, s10.gold, 0.5 * a2)

	local v1 = a3 or 1

	if not (v1 < 1) then
		fn48(hitX, hitY, a1, s10.ink, a2)
	else
		fn48(hitX, hitY, a1, s10.cream, a2)
		fn48(hitX - a1 * 1.9 * (1 - v1), hitY, a1, s10.ink, a2)
	end

	fn19(hitX, hitY, a1 + 1, a1 + 1, s10.cream, a2, 1)
end

local function fn50(ctx, a1)
	local v1, v2 = fn37(ctx)

	return (ctx.mx or 0) + v1 * a1, (ctx.my or 0) + v2 * a1, v1, v2
end

local function fn51(ctx, a1, a2)
	if not ctx.tx or not ctx.mx then
		return
	end

	local elapsed = ctx.t or 0
	local v1, v2 = fn37(ctx)

	if (ctx.shot or 1) > 1 and ctx.from and a1 < 0.2 then
		local v3 = fn3(a1 / 0.2)
		local v4 = 9
		local hitX = ctx.from.x
		local hitY = ctx.from.y

		for i = 1, v4 do
			local v5 = i / v4
			local tx = ctx.from.x + (ctx.tx - ctx.from.x) * v5
			local ty = ctx.from.y + (ctx.ty - ctx.from.y) * v5 - 22 * sin(v5 * pi) + (i < v4 and ((i * 7 + floor(elapsed * 40)) % 5 - 2) * 2 or 0)

			fn15(hitX, hitY, tx, ty, 5, s10.gold, 0.6 * (1 - v3), 0.5)
			fn18(hitX, hitY, tx, ty, i % 2 == 0 and s10.white or s10.cyan, 1 - v3)

			hitX, hitY = tx, ty
		end

		fn14(ctx.tx, ctx.ty, 18 * (1 - v3) + 6, 18 * (1 - v3) + 6, s10.gold, 0.8 * (1 - v3))
	end

	for j = 0, 4 do
		local v6 = fn3((a2 - j * 0.15) / 0.25)

		if v6 > 0 then
			local hitX2, hitY2 = fn50(ctx, 12 + j * 11)
			local v7 = (7 + j * 1.5) * fn4(v6)

			fn12(hitX2, hitY2, v7 * 0.7, v7 * 1.3, j % 2 == 0 and s10.gold or s10.cyan, 0.4 * v6)
			fn38(hitX2, hitY2, v1, v2, v7, (floor(elapsed / 0.05) + j) % 2 == 0 and s10.white or j % 2 == 0 and s10.gold or s10.cyan, 1)
		end
	end

	fn49(ctx.mx - v1 * 2, ctx.my - v2 * 2, 4 + 2 * a2, 0.5 + 0.5 * a2, elapsed, min(1, a2 * 1.25))

	local v8 = 14 + 10 * (1 - fn4(a2))

	fn19(ctx.tx, ctx.ty, v8, v8, s10.gold, 0.8, 1)

	if a2 >= 0.6 then
		fn15(ctx.mx, ctx.my, ctx.tx, ctx.ty, 3, s10.gold, 0.3, 0.4)
		fn15(ctx.mx, ctx.my, ctx.tx, ctx.ty, 1.2, s10.cyan, 0.6)
	end
end

local function fn52(unit)
	local elapsed = unit.t or 0
	local range = unit.range or 460
	local tx = unit.sx + unit.dirX * range
	local ty = unit.sy + unit.dirY * range
	local v1 = 1 - fn3(elapsed / 0.26)

	if v1 > 0 then
		fn15(unit.sx, unit.sy, tx, ty, 26 * v1 + 3, s10.gold, 0.45 * v1, 0.45)
		fn15(unit.sx, unit.sy, tx, ty, 12 * v1 + 2, s10.cyan, 0.7 * v1, 0.4)
		fn15(unit.sx, unit.sy, tx, ty, 4 * v1 + 1, s10.white, 1 * v1)
		fn17(unit.sx, unit.sy, elapsed < 0.08 and 6 or 4, s10.gold, s10.white, v1)
		fn47(unit.sx, unit.sy, 40 * v1 + 10, elapsed * 3, 4, s10.cream, 0.9 * v1)
	end

	if unit.state == "flight" then
		local tx2, ty2 = fn26(unit)
		local v2 = max(0, (unit.travel or 0) - 90)

		fn15(unit.sx + unit.dirX * v2, unit.sy + unit.dirY * v2, tx2, ty2, 9, s10.gold, 0.45, 0.45)
		fn15(unit.sx + unit.dirX * v2, unit.sy + unit.dirY * v2, tx2, ty2, 4, s10.cyan, 0.7)
		fn15(unit.sx + unit.dirX * v2, unit.sy + unit.dirY * v2, tx2, ty2, 1.6, s10.white, 0.9)

		for i = 0, 4 do
			local v3 = fn3(elapsed / 0.32 - i * 0.1)

			if v3 > 0 and v3 < 1 then
				local v4 = 12 + i * 11 + 150 * v3

				fn38(unit.sx + unit.dirX * v4, unit.sy + unit.dirY * v4, unit.dirX, unit.dirY, (7 + i * 1.5) * (1 + 0.8 * v3), i % 2 == 0 and s10.gold or s10.cyan, 1 - v3)
			end
		end

		fn12(unit.x, unit.y, 14, 9, s10.white, 0.65)
		fn24(unit, s10.gold, 0.9)
		fn23(unit, unit.x, unit.y, 1)
	end
end

local function fn53(a1, a2)
	local hitX = a1.hitX or a1.x
	local hitY = a1.hitY or a1.y
	local v1 = fn3(a2 / 0.5)

	if a2 < 0.08 then
		fn48(hitX, hitY, 12, s10.ink, 1 - a2 / 0.08)
		fn19(hitX, hitY, 13, 13, s10.cream, 1, 1)
	end

	if a2 >= 0.05 and a2 < 0.2 then
		local v2 = (a2 - 0.05) / 0.15

		fn12(hitX, hitY, 34, 40, s10.white, 0.9 * (1 - v2))
		fn15(hitX + a1.dirY * 34, hitY - a1.dirX * 34, hitX - a1.dirY * 34, hitY + a1.dirX * 34, 4, s10.white, 0.9 * (1 - v2))
	end

	local v3 = 8 + 40 * fn4(v1)

	fn19(hitX, hitY, v3, v3 * 0.8, s10.ink, 1 - v1, 2)
	fn19(hitX, hitY, v3 + 3, (v3 + 3) * 0.8, s10.gold, 1 - v1, 1)
	fn14(hitX, hitY, v3 + 6, (v3 + 6) * 0.8, s10.gold, 0.6 * (1 - v1))

	for i = 0, 12 do
		local v4 = (i - 6) * 0.13
		local cosA = cos(v4)
		local sinA = sin(v4)
		local v5 = a1.dirX * cosA - a1.dirY * sinA
		local v6 = a1.dirY * cosA + a1.dirX * sinA
		local v7 = 6 + 64 * fn4(v1) * (0.55 + i % 3 * 0.22)

		if v1 < 1 then
			local tx = hitX + v5 * v7
			local ty = hitY + v6 * v7 + 12 * v1 * v1

			fn15(tx - v5 * 8, ty - v6 * 8, tx, ty, 2.4, i % 3 == 0 and s10.gold or i % 3 == 1 and s10.white or s10.cyan, 1 - v1)
		end
	end
end

local function fn54(ctx)
	local v1, v2 = fn28(ctx)

	return ctx.tx, ctx.ty - v2 - 16
end

local function fn55(ctx, a1, a2)
	if not ctx.tx then
		return
	end

	local elapsed = ctx.t or 0
	local hitX, hitY = fn54(ctx)

	if (ctx.shot or 1) > 1 and ctx.from and a1 < 0.2 then
		local v1 = fn4(a1 / 0.2)
		local hitX2 = ctx.from.x
		local hitY2 = ctx.from.y - 26
		local hitX3 = hitX2 + (hitX - hitX2) * v1
		local hitY3 = hitY2 + (hitY - hitY2) * v1 - 20 * sin(v1 * pi)

		fn15(hitX2, hitY2, hitX3, hitY3, 3, s10.gold, 0.5 * (1 - v1), 0.5)
		fn17(hitX3, hitY3, 4, s10.gold, s10.white, 1)
		fn12(hitX3, hitY3, 12, 12, s10.cream, 0.8)

		if a1 < 0.12 then
			return
		end
	end

	local v2 = fn4(a2 * 1.3)

	fn49(hitX, hitY, 8, v2, elapsed, 1)

	local v3 = -pi / 2 + elapsed * 5
	local hitX4 = hitX + cos(v3) * 9
	local hitY4 = hitY + sin(v3) * 9

	if not (a2 < 0.75) then
		local v4 = (a2 - 0.75) / 0.25

		hitX4, hitY4 = hitX + 7, hitY - 7

		local v5 = 18 + 40 * v4

		for i = 0, 3 do
			local v6 = i * pi / 2

			fn15(hitX4, hitY4, hitX4 + cos(v6) * v5, hitY4 + sin(v6) * v5, 5, s10.cream, 0.8, 0.5)
			fn15(hitX4, hitY4, hitX4 + cos(v6) * v5, hitY4 + sin(v6) * v5, 1.6, s10.white, 1)
		end

		fn12(hitX4, hitY4, 16, 16, s10.white, 0.9)
		fn17(hitX4, hitY4, 3, s10.gold, s10.white, 1)
	else
		fn17(hitX4, hitY4, 2, s10.gold, s10.white, v2)
		fn12(hitX4, hitY4, 8, 8, s10.cream, 0.7 * v2)
	end

	fn15(hitX, hitY + 10, ctx.tx, ctx.ty - 6, 1.4, s10.gold, 0.4 * v2)
end

local function fn56(unit)
	local elapsed = unit.t or 0

	if elapsed < 0.16 then
		local v1 = elapsed / 0.16

		fn12(unit.sx, unit.sy, 24, 24, s10.gold, 0.8 * (1 - v1))

		for i = 0, 3 do
			local v2 = i * pi / 2 + pi / 4

			fn15(unit.sx, unit.sy, unit.sx + cos(v2) * (14 + 26 * v1), unit.sy + sin(v2) * (14 + 26 * v1), 3, s10.cream, 0.8 * (1 - v1))
		end

		fn17(unit.sx, unit.sy, 5, s10.gold, s10.white, 1 - v1)
	end

	if unit.state == "flight" then
		local tx, ty = fn26(unit)
		local v3 = min(unit.travel or 0, 50 + 300 * elapsed)

		for j = 0, 9 do
			local v4 = 1 - j / 9
			local hitX = tx - unit.dirX * v3 * j / 9
			local hitY = ty - unit.dirY * v3 * j / 9

			fn12(hitX, hitY, 3 + 9 * v4, 3 + 6 * v4, s10.gold, 0.55 * v4)
		end

		fn15(tx - unit.dirX * v3, ty - unit.dirY * v3, tx, ty, 2, s10.white, 0.8)

		local hitX2, hitY2 = fn25(unit)

		fn17(hitX2, hitY2, floor(elapsed * 20) % 2 == 0 and 3 or 2, s10.gold, s10.white, 1)
		fn24(unit, s10.gold, 0.9)
		fn23(unit, unit.x, unit.y, 1)
	end
end

local function fn57(a1, a2)
	local hitX = a1.hitX or a1.x
	local hitY = a1.hitY or a1.y
	local v1 = fn3(a2 / 0.5)
	local v2 = 1 - fn3(a2 / 0.35)

	if v2 > 0 then
		local v3 = 20 + 70 * fn4(a2 / 0.25)

		for i = 0, 3 do
			local v4 = i * pi / 2

			fn15(hitX, hitY, hitX + cos(v4) * v3, hitY + sin(v4) * v3, 7 * v2 + 1, s10.cream, 0.8 * v2, 0.5)
			fn15(hitX, hitY, hitX + cos(v4) * v3, hitY + sin(v4) * v3, 2, s10.white, v2)
		end

		for j = 0, 3 do
			local v5 = j * pi / 2 + pi / 4

			fn15(hitX, hitY, hitX + cos(v5) * v3 * 0.45, hitY + sin(v5) * v3 * 0.45, 3, s10.gold, 0.7 * v2)
		end

		fn12(hitX, hitY, 30, 30, s10.white, 0.8 * v2)
	end

	local v6 = 8 + 36 * fn4(v1)

	fn19(hitX, hitY, v6, v6 * 0.85, s10.gold, 1 - v1, 2)

	local v7 = (a1.aimTop or hitY - 16) - 16

	for k = 0, 7 do
		local v8 = k * pi / 4 + 0.3
		local v9 = 4 + 26 * fn4(v1)
		local v10 = hitX + cos(v8) * v9
		local v11 = v7 + sin(v8) * v9 * 0.7 + 30 * v1 * v1

		if v1 < 1 then
			fn16(v10 - 1, v11 - 1, s10.ink, 1 - v1)
			fn16(v10 + 1, v11 - 1, s10.cream, 1 - v1)
		end
	end
end

local s11 = {
	"..eee...",
	".ekke...",
	"ekke....",
	"ekk.....",
	"ekk.....",
	"ekke....",
	".ekke...",
	"..eee..."
}

local function fn58(a1, hitY, a2, a3)
	local v1 = {
		e = s10.gold,
		k = s10.ink
	}
	local v2 = floor(a1 * 0.5) * 2 - 8
	local v3 = floor(hitY * 0.5) * 2 - 8

	for i = 1, #s11 do
		local v4 = s11[i]

		for j = 1, #v4 do
			local v5 = v1[v4:sub(j, j)]

			if v5 then
				s2.setColor(v5[1], v5[2], v5[3], a2)
				s2.rectangle("fill", a3 and v2 + (8 - j) * 2 or v2 + (j - 1) * 2, v3 + (i - 1) * 2, 2, 2)
			end
		end
	end
end

local function fn59(ctx, a1, a2)
	if not ctx.tx then
		return
	end

	local elapsed = ctx.t or 0
	local v1, v2 = fn28(ctx)

	if (ctx.shot or 1) > 1 and ctx.from and a1 < 0.22 then
		local v3 = fn4(a1 / 0.22)
		local v4 = ctx.from.x + (ctx.tx - ctx.from.x) * v3
		local hitY = ctx.from.y + (ctx.ty - ctx.from.y) * v3 - 30 * sin(v3 * pi)

		fn13(v4, hitY, 14, 14, s10.ink, 0.35)
		fn12(v4, hitY, 12, 12, s10.gold, 0.4)
		fn58(v4, hitY, 1, ctx.tx < ctx.from.x)

		if a1 < 0.14 then
			return
		end
	end

	local v5 = ctx.ty + v2

	fn13(ctx.tx, v5, 26, 8, s10.ink, 0.35 * a2)

	local v6 = (v1 + v2) * 0.75 + 26 * (1 - fn4(a2))

	fn19(ctx.tx, ctx.ty, v6, v6 * 0.85, s10.ink, 0.9, 2)
	fn19(ctx.tx, ctx.ty, v6 + 2, (v6 + 2) * 0.85, s10.gold, 0.9, 1)

	if a2 >= 0.75 then
		fn17(ctx.tx, ctx.ty, 2, s10.gold, s10.white, 1)
	end

	if ctx.mx then
		for i = 0, 7 do
			local v7 = (elapsed * 1.8 + i / 8) % 1
			local v8 = 6 + 30 * (1 - v7)
			local v9 = i * pi / 4 + elapsed * 3 + v7 * 1.4
			local tx = ctx.mx + cos(v9) * v8
			local v10 = ctx.my + sin(v9) * v8 * 0.8

			fn13(tx, v10, 5, 5, s10.ink, 0.5 * v7)
			fn16(tx - 1, v10 - 1, v7 > 0.6 and s10.gold or s10.night, 0.5 + 0.5 * v7)
		end

		fn49(ctx.mx, ctx.my, 3 + 2 * a2, 0.4 + 0.6 * a2, elapsed, min(1, a2 * 1.2))
	end
end

local function fn60(unit)
	local elapsed = unit.t or 0

	if elapsed < 0.14 then
		local v1 = elapsed / 0.14

		fn13(unit.sx, unit.sy, 22, 22, s10.ink, 0.6 * (1 - v1))
		fn14(unit.sx, unit.sy, 8 + 20 * v1, 8 + 20 * v1, s10.gold, 0.9 * (1 - v1))
	end

	if unit.state == "flight" then
		local tx, ty = fn26(unit)
		local v2 = min(unit.travel or 0, 40 + 280 * elapsed)

		fn15(tx - unit.dirX * v2, ty - unit.dirY * v2, tx, ty, 12, s10.gold, 0.35)

		local v3 = fn11()

		if v3 then
			local angle = math.atan2(unit.dirY, unit.dirX) - pi / 2

			fn7()
			s2.setColor(s10.ink[1], s10.ink[2], s10.ink[3], 0.75)
			s2.draw(v3, tx - unit.dirX * v2, ty - unit.dirY * v2, angle, 0.875, v2 / 64, 4, 0)
		end

		fn15(tx - unit.dirX * v2, ty - unit.dirY * v2, tx, ty, 1.4, s10.cream, 0.7)

		local hitX = unit.x
		local hitY = unit.y

		fn13(hitX, hitY, 14, 12, s10.ink, 0.6)
		fn14(hitX, hitY, 11, 9, s10.gold, 0.9)
		fn48(hitX, hitY, 6, s10.ink, 1)
		fn19(hitX, hitY, 7, 7, s10.cream, 1, 1)
		fn23(unit, unit.x, unit.y, 0.9)
	end
end

local function fn61(a1, a2)
	local hitX = a1.hitX or a1.x
	local hitY = a1.hitY or a1.y
	local v1 = fn3(a2 / 0.55)

	if a2 < 0.12 then
		fn13(hitX, hitY, 40, 36, s10.ink, 0.7 * (1 - a2 / 0.12))
		fn12(hitX, hitY, 16, 16, s10.white, 1 - a2 / 0.12)
	end

	local v2 = 10 + 50 * fn4(v1)

	fn19(hitX, hitY, v2, v2 * 0.8, s10.ink, 1 - v1, 2)
	fn19(hitX, hitY, v2 + 3, (v2 + 3) * 0.8, s10.gold, 1 - v1, 1)
	fn14(hitX, hitY, v2 + 5, (v2 + 5) * 0.8, s10.cream, 0.5 * (1 - v1))

	for i = 0, 5 do
		local v3 = i * pi / 3 + 0.4
		local v4 = 8 + 34 * fn4(v1)

		if v1 < 1 then
			fn58(hitX + cos(v3) * v4, hitY + sin(v3) * v4 * 0.8 + 18 * v1 * v1, 1 - v1, i % 2 == 0)
		end
	end
end

local function fn62(ctx, a1, a2)
	if not ctx.tx then
		return
	end

	local elapsed = ctx.t or 0
	local v1, v2 = fn28(ctx)

	if (ctx.shot or 1) > 1 and ctx.from and a1 < 0.22 then
		local v3 = fn4(a1 / 0.22)

		for i = 0, 20 do
			local v4 = i / 20

			if v4 <= v3 then
				local hitX = ctx.from.x + (ctx.tx - ctx.from.x) * v4
				local hitY = ctx.from.y + (ctx.ty - ctx.from.y) * v4 - 36 * sin(v4 * pi)

				fn12(hitX, hitY, 7, 7, fn5(v4 + elapsed), 0.85 * (1 - fn3((a1 - 0.14) / 0.08)))
			end
		end

		fn17(ctx.tx, ctx.ty, 4, fn5(elapsed * 2), s10.white, 1 - v3)
	end

	local v5 = (v1 + v2) * 0.8 + 28 * (1 - fn4(a2))

	for j = 0, 11 do
		local v6 = j * pi / 6 + elapsed * 1.2
		local v7 = fn5(j / 12 + elapsed * 0.5)
		local hitX2 = ctx.tx + cos(v6) * v5
		local hitY2 = ctx.ty + sin(v6) * v5 * 0.85

		fn15(hitX2, hitY2, hitX2 + cos(v6) * (8 + 8 * a2), hitY2 + sin(v6) * (8 + 8 * a2) * 0.85, 4, v7, 0.8, 0.5)
	end

	fn19(ctx.tx, ctx.ty, v5, v5 * 0.85, function(a3)
		return fn5(a3 / (2 * pi) + elapsed * 0.8)
	end, 1, 2)
	fn19(ctx.tx, ctx.ty, v5 * 0.6, v5 * 0.6 * 0.85, function(a3)
		return fn5(a3 / (2 * pi) - elapsed)
	end, 0.8, 1)

	if a2 >= 0.75 then
		fn17(ctx.tx, ctx.ty, 3, fn5(elapsed * 2), s10.white, 1)
	end

	if ctx.mx then
		local v8 = fn5(elapsed * 1.5)

		fn47(ctx.mx, ctx.my, 18 + 26 * a2, elapsed * 2, 6, v8, 0.5 + 0.4 * a2)
		fn12(ctx.mx, ctx.my, 10 + 10 * a2, 10 + 10 * a2, s10.white, 0.4 + 0.4 * a2)
		fn17(ctx.mx, ctx.my, a2 > 0.6 and 4 or 2, v8, s10.white, 1)
	end
end

local function fn63(unit)
	local elapsed = unit.t or 0

	if elapsed < 0.18 then
		local v1 = elapsed / 0.18

		fn12(unit.sx, unit.sy, 28, 28, s10.white, 0.8 * (1 - v1))

		for i = 0, 7 do
			local v2 = i * pi / 4

			fn15(unit.sx, unit.sy, unit.sx + cos(v2) * (10 + 30 * v1), unit.sy + sin(v2) * (10 + 30 * v1), 4, fn5(i / 8), 0.9 * (1 - v1))
		end
	end

	if unit.state == "flight" then
		local tx, ty = fn26(unit)
		local v3 = min(unit.travel or 0, 50 + 380 * elapsed)

		for j = 0, 19 do
			local v4 = 1 - j / 19
			local hitX = tx - unit.dirX * v3 * j / 19
			local hitY = ty - unit.dirY * v3 * j / 19

			fn12(hitX, hitY, 4 + 14 * v4, 4 + 9 * v4, fn5(elapsed * 1.8 + j * 0.05), 0.7 * v4)
		end

		fn15(tx - unit.dirX * v3, ty - unit.dirY * v3, tx, ty, 3, s10.white, 0.8)
		fn12(unit.x, unit.y, 16, 10, s10.white, 0.7)
		fn24(unit, fn5(elapsed * 3), 1)
		fn23(unit, unit.x, unit.y, 1)
	end
end

local function fn64(a1, a2)
	local hitX = a1.hitX or a1.x
	local hitY = a1.hitY or a1.y
	local v1 = fn3(a2 / 0.55)

	if a2 < 0.18 then
		fn12(hitX, hitY, 44, 44, s10.white, 0.85 * (1 - a2 / 0.18))
		fn17(hitX, hitY, a2 < 0.09 and 6 or 4, fn5(a2 * 6), s10.white, 1)
	end

	for i = 0, 11 do
		local v2 = i * pi / 6 + pi / 12
		local v3 = 14 + 56 * fn4(v1) * (i % 2 == 0 and 1 or 0.7)

		fn15(hitX, hitY, hitX + cos(v2) * v3, hitY + sin(v2) * v3, 6 * (1 - v1) + 1.5, fn5(i / 12 + a2), 0.9 * (1 - v1), 0.5)
	end

	local v4 = 10 + 44 * fn4(v1)

	fn19(hitX, hitY, v4, v4 * 0.8, function(a3)
		return fn5(a3 / (2 * pi) + a2)
	end, 1 - v1, 2)

	if a2 >= 0.08 then
		local v5 = fn3((a2 - 0.08) / 0.47)
		local v6 = 6 + 30 * fn4(v5)

		fn19(hitX, hitY, v6, v6 * 0.8, function(a3)
			return fn5(a3 / (2 * pi) - a2 + 0.5)
		end, 1 - v5, 1)
	end
end

local function fn65(ctx, a1, a2)
	fn39(ctx, a1, a2, true)

	if not ctx.mx then
		return
	end

	local elapsed = ctx.t or 0

	fn47(ctx.mx, ctx.my, 18 + 26 * a2, elapsed * 2, 6, s1.cyan, 0.5 + 0.4 * a2)
	fn12(ctx.mx, ctx.my, 10 + 10 * a2, 10 + 10 * a2, s1.white, 0.4 + 0.4 * a2)
	fn17(ctx.mx, ctx.my, a2 > 0.6 and 4 or 2, s1.cyan, s1.white, 1)
end

local function fn66(unit)
	local elapsed = unit.t or 0

	if elapsed < 0.18 then
		local v1 = elapsed / 0.18

		fn12(unit.sx, unit.sy, 28, 28, s1.white, 0.8 * (1 - v1))

		for i = 0, 7 do
			local v2 = i * pi / 4

			fn15(unit.sx, unit.sy, unit.sx + cos(v2) * (10 + 30 * v1), unit.sy + sin(v2) * (10 + 30 * v1), 4, i % 2 == 0 and s1.cyan or s1.ice, 0.9 * (1 - v1))
		end
	end

	fn40(unit)
end

local s12 = {
	frost_scope = {
		aim = fn31,
		flight = fn32,
		impact = fn33
	},
	prism_comet = {
		aim = fn34,
		flight = fn35,
		impact = fn36
	},
	rail_flash = {
		aim = fn39,
		flight = fn40,
		impact = fn41
	},
	execution_mark = {
		aim = fn43,
		flight = fn44,
		impact = fn45
	},
	eclipse_rail = {
		aim = fn51,
		flight = fn52,
		impact = fn53
	},
	diamond_ring = {
		aim = fn55,
		flight = fn56,
		impact = fn57
	},
	umbra = {
		aim = fn59,
		flight = fn60,
		impact = fn61
	},
	prism_corona = {
		aim = fn62,
		flight = fn63,
		impact = fn64
	},
	eclipse_flare = {
		aim = fn65,
		flight = fn66,
		impact = fn41
	}
}

M.LOOKS = s12

local function fn67(unit)
	return s12[unit.style] or s12.frost_scope
end

function M.draw(unit)
	if unit.finished then
		return
	end

	s2 = love.graphics

	s2.push("all")
	s2.setShader()
	fn7()

	local v1 = fn67(unit)

	if unit.kind == "chain_snipe_cast" then
		if not unit.fired then
			local v2, v3 = fn27(unit)

			v1.aim(unit, v2, v3)
		end
	elseif unit.kind == "chain_snipe" then
		v1.flight(unit)

		if unit.state == "fade" then
			local v4 = fn3(((unit.t or 0) - (unit.endT or 0)) / fn2().FADE)

			fn23(unit, unit.x, unit.y, 1 - v4)
		end

		if unit.state == "impact" then
			v1.impact(unit, (unit.t or 0) - (unit.endT or 0))
		end
	end

	s2.pop()
end

return M
