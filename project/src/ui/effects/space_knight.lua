-- Submodule: src.ui.effects.space_knight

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
	blue = fn1("7FAEF0"),
	deep = fn1("4275BD"),
	white = fn1("D8F8F8"),
	purple = fn1("9343D9"),
	lilac = fn1("C68DF7"),
	gold = fn1("F7F757"),
	amber = fn1("DFC76F"),
	cyan = fn1("27FFF8"),
	dusk = {
		0.16,
		0.07,
		0.3
	}
}

M.P = s1
M.STYLES = {
	"comet_rim",
	"shield_ram",
	"star_dash",
	"gravity_ram",
	"plain"
}
M.STYLE = "comet_rim"

function M.hides(owner)
	return (owner or M.STYLE) ~= "plain"
end

local function fn2(unit)
	return unit and unit._knightLook or M.STYLE
end

function M.replaces(unit)
	return unit ~= nil and M.hides(fn2(unit))
end

function M.isKnight(unit)
	local kind = unit and (unit.skin or unit.kind)

	return kind == "Space Knight" or kind == "우주 기사" or kind == "우주 기사 (Space Knight)"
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

local function fn8(lg, a1, a2, a3, a4, a5, a6, a7)
	local v1 = fn6()

	if not v1 or a6 <= 0.003 then
		return
	end

	lg.setBlendMode(a7 and "add" or "alpha", "alphamultiply")
	lg.setColor(a5[1], a5[2], a5[3], min(1, a6))
	lg.draw(v1, a1, a2, 0, a3 / 32, a4 / 32, 32, 32)
end

local function fn9(lg, a1, a2, a3, a4, a5, a6, a7, a8)
	local v1 = fn7()

	if not v1 or a7 <= 0.003 or a4 <= 1 then
		return
	end

	lg.setBlendMode(a8 and "add" or "alpha", "alphamultiply")
	lg.setColor(a6[1], a6[2], a6[3], min(1, a7))
	lg.draw(v1, a1, a2, a3 + pi / 2, a5 / 32, a4 / 64, 16, 64)
end

local function fn10(lg, a1, a2, a3, a4, a5)
	fn8(lg, a1, a2, a3, a3 * 0.22, a4, a5)
	fn8(lg, a1, a2, a3 * 0.22, a3, a4, a5)
	fn8(lg, a1, a2, a3 * 0.35, a3 * 0.35, {
		1,
		1,
		1
	}, a5 * 0.5, true)
end

local s3
local s4

local function fn11()
	if s3 == nil then
		local ok, res = pcall(love.graphics.newShader, "vec4 effect(vec4 color, Image tex, vec2 uv, vec2 sc) {\n  return vec4(color.rgb, color.a * Texel(tex, uv).a);\n}\n")

		s3 = ok and res or false
	end

	return s3 or nil
end

local function fn12()
	if s4 == nil then
		local ok, res = pcall(love.graphics.newShader, "extern vec4 u_rect;\nextern vec2 u_px;\nvec4 effect(vec4 color, Image tex, vec2 uv, vec2 sc) {\n  vec4 t = Texel(tex, uv);\n  if (t.a < 0.01) { discard; }\n  vec2 lo = u_rect.xy + u_px * 0.5;\n  vec2 hi = u_rect.xy + u_rect.zw - u_px * 0.5;\n  float n = min(min(Texel(tex, clamp(uv + vec2(u_px.x, 0.0), lo, hi)).a, Texel(tex, clamp(uv - vec2(u_px.x, 0.0), lo, hi)).a),\n                min(Texel(tex, clamp(uv + vec2(0.0, u_px.y), lo, hi)).a, Texel(tex, clamp(uv - vec2(0.0, u_px.y), lo, hi)).a));\n  return vec4(color.rgb, color.a * step(0.5, t.a - n));\n}\n")

		s4 = ok and res or false
	end

	return s4 or nil
end

local function fn13(lg, shader, img, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13)
	if not shader or a10 <= 0.003 then
		return
	end

	lg.setShader(shader)

	if shader == s4 then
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

	lg.setBlendMode("alpha", "alphamultiply")
	lg.setColor(a9[1], a9[2], a9[3], min(1, a10))

	if not a11 or a11 == 1 then
		lg.draw(img, a1, a2 + a8, a3, 0, a4, a5, a6, a7)
	else
		lg.push()
		lg.translate(a12, a13)
		lg.scale(a11, a11)
		lg.translate(-a12, -a13)
		lg.draw(img, a1, a2 + a8, a3, 0, a4, a5, a6, a7)
		lg.pop()
	end

	lg.setShader()
end

local function fn14(a1, a2, heat)
	return {
		a1[1] + (a2[1] - a1[1]) * heat,
		a1[2] + (a2[2] - a1[2]) * heat,
		a1[3] + (a2[3] - a1[3]) * heat
	}
end

local function fn15(unit)
	local spaceKnightBurn = unit._spaceKnightBurn
	local spaceKnightBashCast = unit._spaceKnightBashCast

	if not spaceKnightBurn and not spaceKnightBashCast then
		return nil
	end

	local v1 = spaceKnightBurn and (tonumber(spaceKnightBurn.u) or 0) or 0
	local dir = spaceKnightBurn and spaceKnightBurn.dir or spaceKnightBashCast and spaceKnightBashCast.dir or (unit.facing or -1) < 0 and -1 or 1

	return {
		heat = v1,
		dir = dir < 0 and -1 or 1,
		phase = spaceKnightBashCast and spaceKnightBashCast.phase or "after",
		t = spaceKnightBashCast and (tonumber(spaceKnightBashCast.t) or 0) or 0,
		flash = spaceKnightBurn and (tonumber(spaceKnightBurn.flash) or 0) or 0
	}
end

local function fn16(a1, a2, a3, a4, a5, a6, a7)
	local qx, qy, qw, qh = a1:getViewport()

	return a2 + (qw * 0.5 - (a6 or 0)) * (a4 or 1), a3 + (qh * 0.5 - (a7 or 0)) * (a5 or 1)
end

function M.drawBehind(unit, img, a1, a2, a3, a4, a5, a6, a7)
	if not M.isKnight(unit) or unit.dying then
		return
	end

	local owner = fn2(unit)

	if not M.hides(owner) then
		return
	end

	local v1 = fn15(unit)

	if not v1 or not img or not a1 then
		return
	end

	local lg = love.graphics
	local v2, v3 = fn16(a1, a2, a3, a4, a5, a6, a7)
	local v4 = v1.dir < 0 and 0 or pi
	local heat = v1.heat

	lg.push("all")
	lg.setShader()

	if owner == "comet_rim" then
		if v1.phase == "charge" or v1.phase == "after" then
			fn9(lg, v2 - v1.dir * 2, v3 + 2, v4, 18 + 80 * heat, 30 * heat + 6, s1.amber, 0.45 * heat)
			fn9(lg, v2 - v1.dir * 2, v3 + 2, v4, 14 + 60 * heat, 14, s1.gold, 0.7 * heat)
			fn9(lg, v2 - v1.dir * 2, v3 + 2, v4, 10 + 40 * heat, 5, {
				1,
				1,
				1
			}, 0.35 * heat, true)
		end
	elseif owner == "shield_ram" then
		if v1.phase == "charge" then
			for i = 1, 4 do
				local v5 = (i - 2.5) * 9

				fn9(lg, v2 - v1.dir * 8, v3 + v5, v4, (20 + 30 * heat) * (1 - abs(i - 2.5) * 0.2), 3, s1.white, 0.55 * heat)
			end
		end
	elseif owner == "star_dash" then
		if v1.phase == "charge" or v1.phase == "after" then
			local shader = fn12()

			for j = 1, 2 do
				fn13(lg, shader, img, a1, a2, a3, a4, a5, a6, a7, -v1.dir * j * 13 * heat, fn14(s1.blue, s1.gold, heat), (0.85 - j * 0.3) * heat)
			end

			for k = 1, 6 do
				fn10(lg, v2 - v1.dir * (10 + k * 9) * heat, v3 + (fn4(k * 5.1) - 0.5) * 30, 3 + 2 * fn4(k), s1.gold, 0.7 * heat * (1 - k / 8))
			end
		end
	elseif owner == "gravity_ram" then
		local shader2 = fn11()
		local v6 = 0.25 + 0.75 * heat
		local phase = (v1.phase == "charge" or v1.phase == "after") and heat or 0

		fn13(lg, shader2, img, a1, a2, a3, a4, a5, a6, a7, -v1.dir * 14 * phase, s1.dusk, 0.45 * v6, 1.3, v2, v3)
		fn13(lg, shader2, img, a1, a2, a3, a4, a5, a6, a7, -v1.dir * 8 * phase, s1.purple, 0.5 * v6, 1.2, v2, v3)
		fn13(lg, shader2, img, a1, a2, a3, a4, a5, a6, a7, -v1.dir * 3 * phase, s1.lilac, 0.55 * v6, 1.1, v2, v3)
	end

	lg.pop()
end

function M.drawFront(unit, img, a1, a2, a3, a4, a5, a6, a7)
	if not M.isKnight(unit) or unit.dying then
		return
	end

	local owner = fn2(unit)

	if not M.hides(owner) then
		return
	end

	local v1 = fn15(unit)

	if not v1 or not img or not a1 then
		return
	end

	local lg = love.graphics
	local v2, v3 = fn16(a1, a2, a3, a4, a5, a6, a7)
	local heat = v1.heat

	lg.push("all")
	lg.setShader()

	if owner == "comet_rim" then
		fn13(lg, fn12(), img, a1, a2, a3, a4, a5, a6, a7, 0, fn14(s1.blue, s1.gold, fn3(heat * 1.3)), 0.45 + 0.55 * min(1, heat * 2))
	elseif owner == "shield_ram" then
		local v4 = v2 + v1.dir * 11

		fn8(lg, v4, v3 + 2, 8 + 10 * heat, 12 + 10 * heat, s1.gold, 0.35 + 0.5 * heat)
		fn8(lg, v4, v3 + 2, 4 + 4 * heat, 6 + 4 * heat, {
			1,
			1,
			1
		}, 0.25 + 0.25 * heat, true)

		if v1.phase == "charge" then
			local v5 = 14 + 4 * heat

			for i = 0, 10 do
				local v6 = (i / 10 - 0.5) * 2.2
				local sinA = sin(pi * i / 10)

				fn8(lg, v2 + v1.dir * (8 + cos(v6) * v5), v3 + 2 + sin(v6) * v5 * 1.2, 4.5, 4.5, i % 2 == 0 and s1.white or s1.gold, 0.55 * heat * sinA)
			end
		end
	elseif owner == "star_dash" then
		if v1.phase == "windup" then
			local v7 = min(1, v1.t / 0.44)

			for j = 1, 6 do
				local v8 = j * 1.05 + v7 * 2
				local v9 = 26 * (1 - v7) + 4

				fn10(lg, v2 + cos(v8) * v9, v3 + sin(v8) * v9 * 0.8, 3.5, s1.gold, 0.8 * fn3(v7 / 0.2))
			end
		end

		fn13(lg, fn12(), img, a1, a2, a3, a4, a5, a6, a7, 0, fn14(s1.blue, s1.gold, heat), 0.3 + 0.6 * heat)
	elseif owner == "gravity_ram" then
		fn8(lg, v2, v3, 10 + 6 * heat, 14 + 6 * heat, s1.purple, 0.2 + 0.25 * heat)
	end

	lg.pop()
end

local function fn17(lg, fx, owner)
	local v1 = tonumber(fx.t) or 0
	local dur = tonumber(fx.dur) or 0.52
	local v2 = min(1, v1 / dur)
	local v3 = fn3(v1 / 0.06)
	local v4 = fn3((dur - v1) / 0.4)
	local v5 = v3 * v4
	local v6 = tonumber(fx.x) or 0
	local v7 = (tonumber(fx.y) or 0) - 4
	local v8 = (tonumber(fx.dir) or 1) < 0 and -1 or 1

	if owner == "comet_rim" then
		fn8(lg, v6, v7, 34 * (0.6 + 0.4 * v2), 26 * (0.6 + 0.4 * v2), s1.amber, 0.5 * v5)

		for i = 0, 5 do
			local v9 = i / 6 * 2 * pi + 0.3

			fn9(lg, v6 + cos(v9) * 6, v7 + sin(v9) * 6, v9 + pi, 18 + 30 * v2, 6, s1.gold, 0.7 * v5)
		end

		fn8(lg, v6, v7, 12, 12, {
			1,
			1,
			1
		}, 0.45 * v5, true)
	elseif owner == "shield_ram" then
		local v10 = 14 + 60 * fn3(v2)

		for j = 0, 14 do
			local v11 = (j / 14 - 0.5) * 2
			local sinA = sin(pi * j / 14)

			fn8(lg, v6 + v8 * cos(v11) * v10, v7 + sin(v11) * v10 * 1.1, 6, 6, j % 2 == 0 and s1.white or s1.gold, 0.6 * v5 * sinA)
		end

		fn8(lg, v6, v7, 16, 16, s1.gold, 0.45 * v5)
	elseif owner == "star_dash" then
		for k = 1, 9 do
			local v12 = k / 9 * 2 * pi + fn4(k) * 0.5
			local v13 = 6 + 46 * fn3(v2) * (0.6 + 0.4 * fn4(k * 2.3))

			fn10(lg, v6 + cos(v12) * v13, v7 + sin(v12) * v13 * 0.7, 5 * (1 - v2 * 0.5), k % 3 == 0 and s1.white or s1.gold, 0.9 * v5)
		end

		fn8(lg, v6, v7, 14, 14, s1.gold, 0.4 * v5)
	elseif owner == "gravity_ram" then
		local v14 = v1 < 0.1 and 1 - v1 / 0.1 or 0
		local v15 = v1 >= 0.1 and fn3((v1 - 0.1) / 0.3) or 0

		fn8(lg, v6, v7, 30 * v14 + 8, 30 * v14 + 8, s1.purple, 0.55 * v3 * (v14 > 0 and 1 or v4))
		fn8(lg, v6, v7, 10 + 36 * v15, 8 + 26 * v15, s1.purple, 0.5 * v5 * v15)
		fn8(lg, v6, v7, 6 + 20 * v15, 5 + 14 * v15, s1.gold, 0.55 * v5 * v15)
		fn8(lg, v6, v7, 6, 6, s1.dusk, 0.8 * v3 * (1 - v15))
	end
end

local function fn18(lg, ally, owner)
	local marshDriveAir = ally._marshDriveAir

	if not marshDriveAir then
		return
	end

	local v1 = max(0.05, tonumber(marshDriveAir.dur) or 1.15)
	local v2 = min(1, (tonumber(marshDriveAir.t) or 0) / v1)

	local function fn19(a1)
		local v9 = a1 * a1 * (3 - 2 * a1)
		local v10 = (tonumber(marshDriveAir.startX) or 0) + ((tonumber(marshDriveAir.landingX) or 0) - (tonumber(marshDriveAir.startX) or 0)) * v9
		local v11 = (tonumber(marshDriveAir.startY) or 0) + ((tonumber(marshDriveAir.landingY) or 0) - (tonumber(marshDriveAir.startY) or 0)) * v9

		return v10, v11 - (tonumber(marshDriveAir.height) or 26) * 2 * 4 * a1 * (1 - a1)
	end

	local v3 = fn3((1 - v2) / 0.25)
	local v4 = 10

	for i = 0, v4 do
		local v5 = v2 - 0.3 * i / v4

		if v5 > 0 then
			local v6, v7 = fn19(v5)
			local v8 = 1 - i / v4

			if owner == "comet_rim" then
				fn8(lg, v6, v7, 9 * v8 + 2, 9 * v8 + 2, s1.gold, 0.55 * v8 * v3)
			elseif owner == "shield_ram" then
				fn8(lg, v6, v7, 10 * v8 + 2, 4 * v8 + 1, s1.white, 0.5 * v8 * v3)
			elseif owner == "star_dash" then
				if i % 2 == 0 then
					fn10(lg, v6 + (fn4(i) - 0.5) * 8, v7 + (fn4(i * 3) - 0.5) * 8, 4 * v8 + 1, s1.gold, 0.8 * v8 * v3)
				end
			elseif owner == "gravity_ram" then
				fn8(lg, v6, v7, 10 * v8 + 2, 10 * v8 + 2, s1.purple, 0.5 * v8 * v3)
			end
		end
	end
end

function M.drawAbove(bf, fn)
	if not bf then
		return
	end

	local lg = love.graphics

	lg.push("all")
	lg.setShader()

	for i, unit in ipairs(bf.enemies or {}) do
		local spaceKnightBashImpact = unit._spaceKnightBashImpact

		if spaceKnightBashImpact and (fn and fn(unit) or M.isKnight(unit)) then
			local owner = fn2(unit)

			if M.hides(owner) then
				fn17(lg, spaceKnightBashImpact, owner)
			end
		end
	end

	for j, ally in ipairs(bf.allies or {}) do
		local spaceKnightLaunch = ally._spaceKnightLaunch

		if spaceKnightLaunch and ally._marshDriveAir then
			local owner2 = spaceKnightLaunch.owner and fn2(spaceKnightLaunch.owner) or M.STYLE

			if M.hides(owner2) then
				fn18(lg, ally, owner2)
			end
		end
	end

	lg.pop()
end

return M
