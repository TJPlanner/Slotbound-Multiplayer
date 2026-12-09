-- Submodule: src.ui.effects.space_cavalry

local M = {}
local floor = math.floor
local max = math.max
local min = math.min
local sin = math.sin
local cos = math.cos
local pi = math.pi
local abs = math.abs

local function fn1(a1)
	return {
		(tonumber(a1:sub(1, 2), 16) + 0.25) / 255,
		(tonumber(a1:sub(3, 4), 16) + 0.25) / 255,
		(tonumber(a1:sub(5, 6), 16) + 0.25) / 255
	}
end

local s1 = {
	sky = fn1("98D8F8"),
	mid = fn1("6098E8"),
	deep = fn1("4058C0"),
	gold = fn1("F7F757"),
	amber = fn1("DFC76F"),
	purple = fn1("9343D9"),
	lilac = fn1("C68DF7"),
	cyan = fn1("27FFF8"),
	white = {
		1,
		1,
		1
	}
}

M.P = s1
M.STYLES = {
	"gravity_flip",
	"star_trail",
	"rift_bridge",
	"star_wings",
	"plain"
}
M.STYLE = "gravity_flip"
M.LANDED = 0.9

function M.hides(a1)
	return (a1 or M.STYLE) ~= "plain"
end

local function fn2(unit)
	return unit and unit._cavalryLook or M.STYLE
end

function M.isCavalry(unit)
	if not unit then
		return false
	end

	for i, item in ipairs({
		unit.skin,
		unit.kind
	}) do
		if item == "Space Cavalry" or item == "우주 기병" or item == "우주 기병 (Space Cavalry)" then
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

local s2 = {}

local function fn5(a1, a2, a3, distFn)
	if s2[a1] == nil then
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

		s2[a1] = ok and res or false
	end

	return s2[a1] or nil
end

local function fn6()
	return fn5("glow", 64, 64, function(a1, a2)
		return math.exp(-(a1 * a1 + a2 * a2) * 3.2) - 0.04
	end)
end

local function fn7()
	return fn5("beam", 32, 64, function(a1, a2)
		local v1 = (a2 + 1) / 2

		return math.exp(-a1 * a1 * 4.5) * v1 * v1 * (3 - 2 * v1)
	end)
end

local function fn8()
	return fn5("ring", 64, 64, function(a1, a2)
		return math.exp(-((math.sqrt(a1 * a1 + a2 * a2) - 0.8) / 0.1)^2)
	end)
end

local function fn9(lg, a1, a2, a3, a4, a5, a6, a7)
	local v1 = fn6()

	if not v1 or a6 <= 0.003 or a3 <= 0 or a4 <= 0 then
		return
	end

	lg.setBlendMode(a7 and "add" or "alpha", "alphamultiply")
	lg.setColor(a5[1], a5[2], a5[3], min(1, a6))
	lg.draw(v1, a1, a2, 0, a3 / 32, a4 / 32, 32, 32)
end

local function fn10(lg, a1, a2, a3, a4, a5, a6)
	local v1 = fn8()

	if not v1 or a6 <= 0.003 or a3 <= 0 then
		return
	end

	lg.setBlendMode("alpha", "alphamultiply")
	lg.setColor(a5[1], a5[2], a5[3], min(1, a6))
	lg.draw(v1, a1, a2, 0, a3 / 25.6, a4 / 25.6, 32, 32)
end

local function fn11(lg, a1, a2, a3, a4, a5, a6, a7, a8)
	local v1 = fn7()

	if not v1 or a7 <= 0.003 or a4 <= 1 then
		return
	end

	lg.setBlendMode(a8 and "add" or "alpha", "alphamultiply")
	lg.setColor(a6[1], a6[2], a6[3], min(1, a7))
	lg.draw(v1, a1, a2, a3 + pi / 2, a5 / 32, a4 / 64, 16, 64)
end

local function fn12(lg, a1, a2, a3, a4, a5)
	fn9(lg, a1, a2, a3, a3 * 0.24, a4, a5)
	fn9(lg, a1, a2, a3 * 0.24, a3, a4, a5)
	fn9(lg, a1, a2, a3 * 0.35, a3 * 0.35, s1.white, a5 * 0.45, true)
end

local s3
local s4

local function fn13()
	if s3 == nil then
		local ok, res = pcall(love.graphics.newShader, "vec4 effect(vec4 color, Image tex, vec2 uv, vec2 sc) {\n  return vec4(color.rgb, color.a * Texel(tex, uv).a);\n}\n")

		s3 = ok and res or false
	end

	return s3 or nil
end

local function fn14()
	if s4 == nil then
		local ok, res = pcall(love.graphics.newShader, "extern vec4 u_rect;\nextern vec2 u_px;\nextern vec3 u_low;\nextern vec3 u_high;\nvec4 effect(vec4 color, Image tex, vec2 uv, vec2 sc) {\n  vec4 t = Texel(tex, uv);\n  if (t.a < 0.01) { discard; }\n  vec2 lo = u_rect.xy + u_px * 0.5;\n  vec2 hi = u_rect.xy + u_rect.zw - u_px * 0.5;\n  float n = min(min(Texel(tex, clamp(uv + vec2(u_px.x, 0.0), lo, hi)).a, Texel(tex, clamp(uv - vec2(u_px.x, 0.0), lo, hi)).a),\n                min(Texel(tex, clamp(uv + vec2(0.0, u_px.y), lo, hi)).a, Texel(tex, clamp(uv - vec2(0.0, u_px.y), lo, hi)).a));\n  float v = clamp((uv.y - u_rect.y) / max(u_rect.w, 0.0001), 0.0, 1.0);\n  return vec4(mix(u_high, u_low, v), color.a * step(0.5, t.a - n));\n}\n")

		s4 = ok and res or false
	end

	return s4 or nil
end

local function fn15(lg, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13)
	local v1 = fn13()

	if not v1 or a10 <= 0.003 then
		return
	end

	lg.setShader(v1)
	lg.setBlendMode("alpha", "alphamultiply")
	lg.setColor(a9[1], a9[2], a9[3], min(1, a10))
	lg.push()
	lg.translate(a12, a13)
	lg.scale(a11, a11)
	lg.translate(-a12, -a13)
	lg.draw(a1, a2, a3, a4, 0, a5, a6, a7, a8)
	lg.pop()
	lg.setShader()
end

local function fn16(lg, img, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10)
	local v1 = fn14()

	if not v1 or a10 <= 0.003 then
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
	v1:send("u_low", {
		a9[1],
		a9[2],
		a9[3]
	})
	v1:send("u_high", {
		a8[1],
		a8[2],
		a8[3]
	})
	lg.setBlendMode("alpha", "alphamultiply")
	lg.setColor(1, 1, 1, min(1, a10))
	lg.draw(img, a1, a2, a3, 0, a4, a5, a6, a7)
	lg.setShader()
end

local function fn17(a1, a2, a3, a4, a5, a6, a7)
	local qx, qy, qw, qh = a1:getViewport()

	return a2 + (qw * 0.5 - (a6 or 0)) * (a4 or 1), a3 + (qh * 0.5 - (a7 or 0)) * (a5 or 1)
end

local function fn18(a1)
	a1 = max(0, min(1, a1))

	if a1 < 0.5 then
		local v1 = a1 * 2

		return 0.5 * (1 - (1 - v1) * (1 - v1))
	end

	local v2 = (a1 - 0.5) * 2

	return 0.5 + 0.5 * v2 * v2
end

local function fn19(unit)
	local v1 = max(0.06, (tonumber(unit.spaceCavalryGravityJumpFrameDur) or 0.35) * 3)
	local spaceCavalryGravityJump = unit._spaceCavalryGravityJump

	if spaceCavalryGravityJump then
		local v2 = max(0, tonumber(spaceCavalryGravityJump.t) or 0)
		local startX = tonumber(spaceCavalryGravityJump.startX) or tonumber(unit.x) or 0
		local startY = tonumber(spaceCavalryGravityJump.startY) or tonumber(unit.y) or 0

		return {
			air = true,
			t = v2,
			p = min(1, v2 / v1),
			dur = v1,
			sx = startX,
			sy = startY,
			ex = tonumber(spaceCavalryGravityJump.endX) or startX,
			ey = tonumber(spaceCavalryGravityJump.endY) or startY,
			h = max(0, tonumber(spaceCavalryGravityJump.height) or 18),
			env = fn3(v2 / 0.1)
		}
	end

	local spaceCavalryLanded = unit._spaceCavalryLanded

	if spaceCavalryLanded then
		local v3 = max(0, tonumber(spaceCavalryLanded.t) or 0)
		local v4 = tonumber(spaceCavalryLanded.x) or tonumber(unit.x) or 0
		local v5 = tonumber(spaceCavalryLanded.y) or tonumber(unit.y) or 0

		return {
			p = 1,
			air = false,
			t = v3,
			dur = v1,
			sx = tonumber(spaceCavalryLanded.fromX) or v4,
			sy = tonumber(spaceCavalryLanded.fromY) or v5,
			ex = v4,
			ey = v5,
			h = max(0, tonumber(spaceCavalryLanded.height) or 18),
			env = fn3(1 - v3 / 0.4)
		}
	end
end

local function fn20(a1, a2, a3)
	local v1 = fn18(a2)

	return a1.sx + (a1.ex - a1.sx) * v1, a1.sy + (a1.ey - a1.sy) * v1 - a1.h * a3 * 4 * a2 * (1 - a2)
end

local function fn21(unit, a1, a2, a3, a4)
	local v1 = a1.air and a1.h * a4 * 4 * a1.p * (1 - a1.p) or 0

	return a2 - (tonumber(unit.x) or 0), a3 - ((tonumber(unit.y) or 0) - v1)
end

local function fn22(lg, a1, a2, a3)
	local v1
	local v2

	if a3.air then
		v1, v2 = fn3(a3.t / 0.18), fn3(a3.t / 0.1)
	else
		v1, v2 = 1 - fn3(a3.t / 0.25), fn3(1 - a3.t / 0.35)
	end

	if v2 <= 0.003 then
		return
	end

	local v3 = 0

	if a3.air then
		local v4 = (a3.p - 0.1) / 0.55

		if v4 > 0 and v4 < 1 then
			v3 = sin(pi * v4)
		end
	end

	fn9(lg, a1, a2 - 2, 16, 10, s1.sky, 0.25 * v2)

	for i = -1, 1, 2 do
		local v5 = -pi / 2 + i * (0.3 + 0.6 * v1 + 0.5 * v3 * v1)
		local v6 = 25 * (0.55 + 0.45 * v1)
		local v7 = a1 + i * 3
		local v8 = a2 - 1
		local cosA = cos(v5)
		local sinA = sin(v5)
		local v9 = v7 + cosA * v6 * 0.55 + cos(v5 + i * 1.2) * 7
		local v10 = v8 + sinA * v6 * 0.55 + sin(v5 + i * 1.2) * 7

		lg.push()
		lg.translate(v9, v10)
		lg.rotate(v5)
		fn9(lg, 0, 0, v6 * 0.62, 9, s1.mid, 0.32 * v2)
		fn9(lg, 0, 0, v6 * 0.45, 5, s1.sky, 0.3 * v2)
		lg.pop()

		for j = 0, 5 do
			local v11 = (j + 1) / 6
			local v12 = v7 + cosA * v6 * v11
			local v13 = v8 + sinA * v6 * v11
			local v14 = v5 + i * (1.25 - j * 0.13)
			local v15 = (7 + j * 2.6) * (0.6 + 0.4 * v1)
			local v16 = v12 + cos(v14) * v15
			local v17 = v13 + sin(v14) * v15

			fn11(lg, v16, v17, v14 + pi, v15 + 2, 10, j % 2 == 0 and s1.sky or s1.mid, 0.72 * v2)
			fn11(lg, v16, v17, v14 + pi, v15 * 0.7, 3, s1.white, 0.22 * v2, true)
			fn9(lg, v16, v17, 2.2, 2.2, j >= 4 and s1.gold or s1.sky, 0.6 * v2)
		end

		local v18 = v7 + cosA * v6
		local v19 = v8 + sinA * v6

		fn11(lg, v18, v19, v5 + pi, v6, 7, s1.sky, 0.85 * v2)
		fn11(lg, v18, v19, v5 + pi, v6 * 0.9, 2.5, s1.white, 0.3 * v2, true)
		fn9(lg, v18, v19, 3.2, 3.2, s1.gold, 0.7 * v2)
	end
end

local function fn23(lg, a1, a2, a3)
	local v1 = fn3(a3 / 0.1) * fn3((M.LANDED - a3) / 0.45)

	if v1 <= 0.003 then
		return
	end

	for i = 1, 7 do
		local v2 = i % 2 == 0 and 1 or -1
		local v3 = a3 / M.LANDED
		local v4 = a1 + v2 * (8 + 18 * fn4(i * 2.7)) + sin(v3 * 5 + i) * 3
		local v5 = a2 - 22 + 10 * fn4(i * 1.3) + 26 * v3
		local v6 = pi / 2 + sin(v3 * 4 + i * 1.7) * 0.6

		fn11(lg, v4, v5, v6, 8, 4, i % 3 == 0 and s1.gold or s1.sky, 0.7 * v1)
	end
end

function M.drawBehind(unit, a1, a2, a3, a4, a5, a6, a7, a8)
	if not M.isCavalry(unit) or unit.dying then
		return
	end

	local v1 = fn2(unit)

	if not M.hides(v1) or not a1 or not a2 then
		return
	end

	local v2 = fn19(unit)

	if not v2 or v2.env <= 0.003 and v1 ~= "star_trail" then
		return
	end

	local lg = love.graphics
	local v3, v4 = fn17(a2, a3, a4, a5, a6, a7, a8)
	local v5 = abs(a6 or 2)

	lg.push("all")
	lg.setShader()

	if v1 == "gravity_flip" then
		fn15(lg, a1, a2, a3, a4, a5, a6, a7, a8, s1.purple, 0.3 * v2.env, 1.14, v3, v4)
		fn9(lg, v3, v4 + 4, 26, 22, s1.purple, 0.2 * v2.env)
	elseif v1 == "star_trail" then
		local v6, v7 = fn21(unit, v2, v3, v4, v5)
		local air = v2.air and 0.32 or 0.32 * (1 - fn3(v2.t / 0.35))
		local env = v2.air and v2.env or fn3(1 - v2.t / 0.35)
		local v8 = 12

		for i = 0, v8 do
			local v9 = v2.p - air * i / v8

			if v9 >= 0 and env > 0.003 then
				local v10, v11 = fn20(v2, v9, v5)
				local v12, v13 = fn20(v2, max(0, v9 - 0.03), v5)
				local v14 = min(1, math.sqrt((v10 - v12)^2 + (v11 - v13)^2) / 3)
				local v15 = 1 - i / v8

				fn9(lg, v10 + v6, v11 + v7, 12 * v15 + 3, 12 * v15 + 3, s1.amber, 0.32 * v15 * env * v14)
				fn9(lg, v10 + v6, v11 + v7, 7 * v15 + 2, 7 * v15 + 2, s1.gold, 0.55 * v15 * env * v14)
			end
		end
	elseif v1 == "rift_bridge" then
		fn9(lg, v3, v4 + 13 * v5, 22, 8, s1.cyan, 0.45 * v2.env)
		fn9(lg, v3, v4 + 13 * v5, 11, 4, s1.sky, 0.45 * v2.env)
	elseif v1 == "star_wings" then
		fn22(lg, v3, v4, v2)
	end

	lg.pop()
end

function M.drawFront(unit, img, a1, a2, a3, a4, a5, a6, a7)
	if not M.isCavalry(unit) or unit.dying then
		return
	end

	local v1 = fn2(unit)

	if not M.hides(v1) or not img or not a1 then
		return
	end

	local v2 = fn19(unit)

	if not v2 then
		return
	end

	local lg = love.graphics
	local v3, v4 = fn17(a1, a2, a3, a4, a5, a6, a7)
	local v5 = abs(a5 or 2)

	lg.push("all")
	lg.setShader()

	if v1 == "gravity_flip" then
		fn16(lg, img, a1, a2, a3, a4, a5, a6, a7, s1.sky, s1.lilac, 0.9 * v2.env)

		local v6 = v2.air and v2.t or v2.dur + v2.t

		for i = 1, 10 do
			local v7 = (v6 * 0.8 + fn4(i)) % 1
			local v8 = v3 + (fn4(i * 3.1) - 0.5) * 42
			local v9 = v4 + 22 - v7 * 54
			local v10 = v2.env * fn3(v7 / 0.2) * fn3((1 - v7) / 0.35)

			fn9(lg, v8, v9, 4, 4, i % 2 == 0 and s1.lilac or s1.sky, 0.8 * v10)
			fn9(lg, v8, v9, 1.6, 1.6, s1.white, 0.35 * v10, true)
		end
	elseif v1 == "star_trail" then
		local v11, v12 = fn21(unit, v2, v3, v4, v5)
		local v13 = v2.air and v2.t or v2.dur + v2.t

		for j = 1, 7 do
			local v14 = j / 8
			local v15 = v13 - v14 * v2.dur

			if v15 > 0 then
				local v16 = fn3(v15 / 0.1) * fn3((0.75 - v15) / 0.35)

				if v16 > 0.003 then
					local v17, v18 = fn20(v2, v14, v5)

					fn12(lg, v17 + v11 + (fn4(j * 4.3) - 0.5) * 26, v18 + v12 + (fn4(j * 2.1) - 0.5) * 14, 4.5 + 2 * fn4(j), j % 3 == 0 and s1.white or s1.gold, 0.9 * v16)
				end
			end
		end

		fn16(lg, img, a1, a2, a3, a4, a5, a6, a7, s1.gold, s1.amber, 0.85 * v2.env)
	elseif v1 == "rift_bridge" then
		fn16(lg, img, a1, a2, a3, a4, a5, a6, a7, s1.sky, s1.cyan, 0.55 * v2.env)
	elseif v1 == "star_wings" and not v2.air then
		local v19, v20 = fn21(unit, v2, v3, v4, v5)

		fn23(lg, v2.ex + v19, v2.ey + v20, v2.t)
	end

	lg.pop()
end

local function fn24(bf, enemy)
	if bf.entityGroundPoint then
		local v1, v2 = bf:entityGroundPoint(enemy)

		if v1 and v2 then
			return v1 - (tonumber(enemy.x) or 0), v2 - (tonumber(enemy.y) or 0)
		end
	end

	return 0, 29
end

local function fn25(bf, a1, a2)
	local ok, res = pcall(function()
		return require("src.game.combat").stage6_rift.blockedRect(bf)
	end)

	if ok and res then
		return res.y + res.h * 0.5
	end

	return (a1 + a2) * 0.5
end

local function fn26(lg, bf, enemy, fx, a1, a2, a3)
	local v1 = fx.sx + a2
	local v2 = fx.sy + a3
	local v3 = fx.ex + a2
	local v4 = fx.ey + a3

	if a1 == "gravity_flip" then
		if fx.air and fx.t < 0.55 then
			local v5 = fn3(fx.t / 0.55)
			local v6 = 32 * (1 - 0.65 * v5)
			local v7 = fn3(fx.t / 0.08) * (1 - v5)

			fn9(lg, v1, v2, v6 + 4, (v6 + 4) * 0.36, s1.purple, 0.45 * v7)
			fn10(lg, v1, v2, v6, v6 * 0.36, s1.lilac, v7)
			fn10(lg, v1, v2, v6 * 0.7, v6 * 0.7 * 0.36, s1.sky, 0.7 * v7)
		end

		if not fx.air then
			local v8 = fn3(fx.t / 0.6)
			local v9 = fn3(fx.t / 0.08) * (1 - v8)

			fn9(lg, v3, v4, 32 * (1 - 0.3 * v8), 11, s1.purple, 0.5 * v9)
			fn10(lg, v3, v4, 10 + 32 * v8, (10 + 32 * v8) * 0.36, s1.lilac, v9)

			local v10 = fn3((fx.t - 0.08) / 0.6)

			fn10(lg, v3, v4, 6 + 24 * v10, (6 + 24 * v10) * 0.36, s1.sky, 0.75 * fn3(fx.t / 0.16) * (1 - v10))
		end
	elseif a1 == "star_trail" then
		if fx.air and fx.t < 0.4 then
			fn9(lg, v1, v2, 20, 7, s1.gold, 0.45 * fn3(fx.t / 0.08) * (1 - fn3(fx.t / 0.4)))
		end

		if not fx.air then
			local v11 = fn3(fx.t / 0.35)
			local v12 = fn3(fx.t / 0.08) * fn3((0.65 - fx.t) / 0.35)

			fn9(lg, v3, v4, 30, 10, s1.amber, 0.45 * v12)

			for i = 0, 7 do
				local v13 = i / 8 * 2 * pi + 0.2
				local v14 = 10 + 22 * v11
				local cosA = cos(v13)
				local sinA = sin(v13) * 0.42
				local dist = math.sqrt(cosA * cosA + sinA * sinA)

				fn11(lg, v3 + cosA * (4 + v14), v4 + sinA * (4 + v14), math.atan2(-sinA, -cosA), v14 * dist, 5, s1.gold, 0.75 * v12)
			end

			fn9(lg, v3, v4, 8, 4, s1.white, 0.4 * v12, true)
		end
	elseif a1 == "rift_bridge" then
		local v15 = fx.air and fn3(fx.t / 0.2) * 1.15 or 1.15
		local v16 = fx.air and -0.2 or fn3(fx.t / 0.55) * 1.25 - 0.15
		local v17 = math.sqrt((v3 - v1)^2 + (v4 - v2)^2)
		local v18 = max(4, floor(v17 / 4))

		local function fn27(a4)
			return fn3((v15 - a4) / 0.15) * fn3((a4 - v16) / 0.15)
		end

		for j = 0, v18 do
			local v19 = j / v18
			local v20 = fn27(v19)

			if v20 > 0.003 then
				local v21 = v1 + (v3 - v1) * v19
				local v22 = v2 + (v4 - v2) * v19

				fn9(lg, v21, v22, 11, 4.5, s1.mid, 0.22 * v20)
				fn9(lg, v21, v22, 5, 2.2, s1.sky, 0.3 * v20)
			end
		end

		local v23 = fx.air and fx.t or fx.dur + fx.t

		for k = 0, 1 do
			local v24 = (v23 * 0.9 + k * 0.5) % 1
			local v25 = fn27(v24)

			fn9(lg, v1 + (v3 - v1) * v24, v2 + (v4 - v2) * v24, 9, 4, s1.cyan, 0.55 * v25 * fn3(v24 / 0.1) * fn3((1 - v24) / 0.1))
		end

		local v26 = fn25(bf, v2, v4)
		local air = fx.air and fn3(fx.t / 0.15) or fn3(1 - fx.t / 0.5)

		fn9(lg, v1 + (v3 - v1) * 0.5, v26, 48, 6, s1.cyan, 0.45 * air)
		fn9(lg, v1 + (v3 - v1) * 0.5, v26, 20, 3, s1.sky, 0.5 * air)

		if fx.air then
			fn9(lg, (tonumber(enemy.x) or 0) + a2, (tonumber(enemy.y) or 0) + a3, 14, 5, s1.cyan, 0.5 * fx.env)
		else
			local v27 = fn3(fx.t / 0.45)

			fn10(lg, v3, v4, 8 + 18 * v27, (8 + 18 * v27) * 0.34, s1.cyan, 0.7 * fn3(fx.t / 0.08) * (1 - v27))
		end
	elseif a1 == "star_wings" then
		if fx.air and fx.t < 0.35 then
			fn9(lg, v1, v2, 22, 7, s1.sky, 0.4 * fn3(fx.t / 0.08) * (1 - fn3(fx.t / 0.35)))
		end

		if not fx.air then
			local v28 = fn3(fx.t / 0.5)

			fn9(lg, v3, v4, 16 + 14 * v28, 6 + 4 * v28, s1.sky, 0.45 * fn3(fx.t / 0.08) * (1 - v28))
		end
	end
end

function M.drawGround(bf)
	if not bf or not bf.enemies then
		return
	end

	for i, unit in ipairs(bf.enemies) do
		if (unit._spaceCavalryGravityJump or unit._spaceCavalryLanded) and not unit.dying and M.isCavalry(unit) then
			local v1 = fn2(unit)
			local fx = M.hides(v1) and fn19(unit)

			if fx then
				local lg = love.graphics
				local v2, v3 = fn24(bf, unit)

				lg.push("all")
				lg.setShader()
				fn26(lg, bf, unit, fx, v1, v2, v3)
				lg.pop()
			end
		end
	end
end

return M
