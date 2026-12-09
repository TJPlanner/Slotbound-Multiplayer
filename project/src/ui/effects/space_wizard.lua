-- Submodule: src.ui.effects.space_wizard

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
	blue = fn1("7FAEF0"),
	deep = fn1("4275BD"),
	purple = fn1("9343D9"),
	violet = fn1("7310AD"),
	lilac = fn1("C68DF7"),
	orchid = fn1("AE62F0"),
	pale = fn1("B5D6DE"),
	gold = fn1("F7F757"),
	amber = fn1("DFC76F"),
	cyan = fn1("27FFF8"),
	white = {
		1,
		1,
		1
	},
	dusk = {
		0.16,
		0.07,
		0.3
	}
}

M.P = s1
M.STYLES = {
	"star_bubble",
	"tele_threads",
	"twin_stars",
	"space_gates",
	"plain"
}
M.STYLE = "star_bubble"
M.LANDED = 0.8

function M.hides(a1)
	return (a1 or M.STYLE) ~= "plain"
end

local function fn2(unit)
	return unit and unit._wizardLook or M.STYLE
end

M.lookOf = fn2

function M.replaces(unit)
	return unit ~= nil and M.hides(fn2(unit))
end

function M.isWizard(unit)
	if not unit then
		return false
	end

	for i, item in ipairs({
		unit.skin,
		unit.kind
	}) do
		if item == "Space Wizard" or item == "우주 마법사" or item == "우주 마법사 (Space Wizard)" then
			return true
		end
	end

	return false
end

local s2 = 0.45
local s3 = 0.9
local s4 = 0.45
local s5 = 0.66

local function fn3(a1)
	a1 = max(0, min(1, a1))

	return a1 * a1 * (3 - 2 * a1)
end

local function fn4(a1)
	local sinA = sin(a1 * 12.9898 + 3.719) * 43758.5453

	return sinA - floor(sinA)
end

local s6 = {}

local function fn5(a1, a2, a3, distFn)
	if s6[a1] == nil then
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

		s6[a1] = ok and res or false
	end

	return s6[a1] or nil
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
		return math.exp(-((math.sqrt(a1 * a1 + a2 * a2) - 0.8) / 0.09)^2)
	end)
end

local function fn9(lg, planted, planted2, a1, a2, a3, a4, a5)
	local v1 = fn6()

	if not v1 or a4 <= 0.003 or a1 <= 0 or a2 <= 0 then
		return
	end

	lg.setBlendMode(a5 and "add" or "alpha", "alphamultiply")
	lg.setColor(a3[1], a3[2], a3[3], min(1, a4))
	lg.draw(v1, planted, planted2, 0, a1 / 32, a2 / 32, 32, 32)
end

local function fn10(lg, planted, planted2, a1, a2, a3, a4)
	local v1 = fn8()

	if not v1 or a4 <= 0.003 or a1 <= 0 then
		return
	end

	lg.setBlendMode("alpha", "alphamultiply")
	lg.setColor(a3[1], a3[2], a3[3], min(1, a4))
	lg.draw(v1, planted, planted2, 0, a1 / 25.6, a2 / 25.6, 32, 32)
end

local function fn11(lg, planted, a1, a2, a3, a4, a5, a6, a7)
	local v1 = fn7()

	if not v1 or a6 <= 0.003 or a3 <= 1 then
		return
	end

	lg.setBlendMode(a7 and "add" or "alpha", "alphamultiply")
	lg.setColor(a5[1], a5[2], a5[3], min(1, a6))
	lg.draw(v1, planted, a1, a2 + pi / 2, a4 / 32, a3 / 64, 16, 64)
end

local function fn12(lg, planted, planted2, a1, a2, a3)
	fn9(lg, planted, planted2, a1, a1 * 0.24, a2, a3)
	fn9(lg, planted, planted2, a1 * 0.24, a1, a2, a3)
	fn9(lg, planted, planted2, a1 * 0.35, a1 * 0.35, s1.white, a3 * 0.45, true)
end

local s7

local function fn13()
	if s7 == nil then
		local ok, res = pcall(love.graphics.newShader, "extern vec4 u_rect;\nextern vec2 u_px;\nextern vec3 u_low;\nextern vec3 u_high;\nvec4 effect(vec4 color, Image tex, vec2 uv, vec2 sc) {\n  vec4 t = Texel(tex, uv);\n  if (t.a < 0.01) { discard; }\n  vec2 lo = u_rect.xy + u_px * 0.5;\n  vec2 hi = u_rect.xy + u_rect.zw - u_px * 0.5;\n  float n = min(min(Texel(tex, clamp(uv + vec2(u_px.x, 0.0), lo, hi)).a, Texel(tex, clamp(uv - vec2(u_px.x, 0.0), lo, hi)).a),\n                min(Texel(tex, clamp(uv + vec2(0.0, u_px.y), lo, hi)).a, Texel(tex, clamp(uv - vec2(0.0, u_px.y), lo, hi)).a));\n  float v = clamp((uv.y - u_rect.y) / max(u_rect.w, 0.0001), 0.0, 1.0);\n  return vec4(mix(u_high, u_low, v), color.a * step(0.5, t.a - n));\n}\n")

		s7 = ok and res or false
	end

	return s7 or nil
end

local function fn14(lg, img, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10)
	local v1 = fn13()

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

local function fn15(a1, a2, a3, a4, a5, a6, a7)
	local qx, qy, qw, qh = a1:getViewport()

	return a2 + (qw * 0.5 - (a6 or 0)) * (a4 or 1), a3 + (qh * 0.5 - (a7 or 0)) * (a5 or 1)
end

local function fn16(a1)
	local spaceWizardExchangeMotion = a1._spaceWizardExchangeMotion

	if spaceWizardExchangeMotion then
		local v1 = max(0, tonumber(spaceWizardExchangeMotion.t) or 0)

		return {
			air = true,
			t = v1,
			role = spaceWizardExchangeMotion.exchangeRole,
			phase = spaceWizardExchangeMotion.phase,
			env = fn3(v1 / 0.12)
		}
	end

	local spaceWizardLanded = a1._spaceWizardLanded

	if spaceWizardLanded then
		local v2 = max(0, tonumber(spaceWizardLanded.t) or 0)

		return {
			air = false,
			t = v2,
			role = spaceWizardLanded.role,
			env = fn3(1 - v2 / 0.35),
			owner = spaceWizardLanded.owner
		}
	end
end

local function fn17(a1)
	if a1 == "upper" then
		return s1.gold, s1.amber
	end

	return s1.lilac, s1.purple
end

local function fn18(a1, a2)
	local v1 = a1 * 2.4 + (a2 == "upper" and 0 or pi)

	return v1, sin(v1)
end

local function fn19(a1, a2, a3, a4, a5, a6, a7, a8)
	local wizardBodyAt = a1._wizardBodyAt

	if wizardBodyAt and wizardBodyAt.ox then
		return a2 + wizardBodyAt.ox, a3 + wizardBodyAt.oy, wizardBodyAt.w, wizardBodyAt.h
	end

	local v1, v2 = fn15(a4, a2, a3, a5, a6, a7, a8)
	local qx, qy, qw, qh = a4:getViewport()

	return v1, v2 + 2 * abs(a6 or 2), qw * abs(a5 or 2) * 0.5, qh * abs(a6 or 2) * 0.6
end

function M.drawUnitBehind(unit, a1, a2, a3, a4, a5, a6, a7, a8)
	if not unit or not a1 or not a2 then
		return
	end

	local v1 = fn16(unit)

	if not v1 then
		return
	end

	local v2 = fn2(unit)

	if not M.hides(v2) then
		return
	end

	local lg = love.graphics
	local planted, planted2, v3, v4 = fn19(unit, a3, a4, a2, a5, a6, a7, a8)
	local v5 = max(v3, v4) * 0.5 + 7

	lg.push("all")
	lg.setShader()

	if v2 == "star_bubble" then
		if v1.air then
			local v6 = v5 * (0.55 + 0.45 * fn3(v1.t / 0.2)) * (1 + 0.025 * sin(v1.t * 4))

			fn9(lg, planted, planted2, v6 * 1.05, v6 * 1.12, s1.purple, 0.28 * v1.env)
			fn9(lg, planted, planted2, v6 * 0.7, v6 * 0.8, s1.deep, 0.2 * v1.env)
		end
	elseif v2 == "tele_threads" then
		fn9(lg, planted, planted2, v5 * 0.85, v5, s1.lilac, 0.2 * v1.env)
	elseif v2 == "twin_stars" then
		local v7 = fn17(v1.role)

		fn9(lg, planted, planted2, v5 * 0.8, v5 * 0.95, v7, 0.2 * v1.env)

		local v8, v9 = fn18(v1.t, v1.role)

		if v9 < 0 and v1.air then
			fn12(lg, planted + cos(v8) * v5 * 0.95, planted2 + sin(v8) * v5 * 0.3 - 4, 6, v7, 0.8 * v1.env)
		end
	elseif v2 == "space_gates" then
		fn9(lg, planted, planted2, v5 * 0.85, v5, s1.purple, 0.26 * v1.env)
	end

	lg.pop()
end

function M.drawUnitFront(unit, img, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11)
	if not unit or not img or not a1 then
		return
	end

	if a8 and a9 then
		unit._wizardBodyAt = {
			ox = a8 - a2,
			oy = a9 - a3,
			w = a10 or 24,
			h = a11 or 40,
			x = a8,
			y = a9
		}
	end

	local v1 = fn16(unit)

	if not v1 then
		return
	end

	local v2 = fn2(unit)

	if not M.hides(v2) then
		return
	end

	local lg = love.graphics
	local planted, planted2, weight, v3 = fn19(unit, a2, a3, a1, a4, a5, a6, a7)

	if not a8 or not a9 then
		unit._wizardBodyAt = {
			ox = planted - a2,
			oy = planted2 - a3,
			w = weight,
			h = v3,
			x = planted,
			y = planted2
		}
	end

	local v4 = max(weight, v3) * 0.5 + 7

	lg.push("all")
	lg.setShader()

	if v2 == "star_bubble" then
		if v1.air then
			local v5 = v4 * (0.55 + 0.45 * fn3(v1.t / 0.2)) * (1 + 0.025 * sin(v1.t * 4))

			fn10(lg, planted, planted2, v5, v5 * 1.08, s1.blue, 0.8 * v1.env)
			fn10(lg, planted, planted2, v5 * 0.9, v5 * 0.97, s1.lilac, 0.35 * v1.env)
			fn9(lg, planted - v5 * 0.45, planted2 - v5 * 0.55, v5 * 0.22, v5 * 0.12, s1.white, 0.4 * v1.env, true)

			local v6 = v1.t * 1.1

			fn9(lg, planted + cos(v6) * v5 * 0.95, planted2 + sin(v6) * v5 * 1.02, 3, 3, s1.pale, 0.5 * v1.env)

			for i = 1, 3 do
				local v7 = v1.t * (0.7 + 0.2 * i) + i * 2.1
				local v8 = 0.55 + 0.45 * sin(v1.t * 1.6 + i * 2)

				fn12(lg, planted + cos(v7) * v5 * 0.5, planted2 + sin(v7) * v5 * 0.55, 2.6 + fn4(i), i == 2 and s1.gold or s1.pale, 0.7 * v1.env * v8)
			end
		else
			local v9 = fn3(v1.t / 0.4)
			local v10 = v4 * (1 + 0.4 * v9)

			fn10(lg, planted, planted2, v10, v10 * 1.08, s1.blue, 0.85 * (1 - v9))
			fn9(lg, planted, planted2, v4 * 0.9, v4, s1.lilac, 0.25 * (1 - v9))

			for j = 0, 7 do
				local v11 = j / 8 * 2 * pi + 0.3
				local v12 = v4 * (0.9 + 0.8 * v9)

				fn9(lg, planted + cos(v11) * v12, planted2 + sin(v11) * v12 * 1.05, 2.6, 2.6, j % 2 == 0 and s1.pale or s1.lilac, 0.8 * fn3(v1.t / 0.06) * (1 - v9))
			end
		end
	elseif v2 == "tele_threads" then
		fn14(lg, img, a1, a2, a3, a4, a5, a6, a7, s1.gold, s1.lilac, 0.9 * v1.env)
		fn9(lg, planted, planted2 - v3 * 0.45, 6, 4, s1.gold, 0.45 * v1.env)
	elseif v2 == "twin_stars" then
		local v13, v14 = fn17(v1.role)

		fn14(lg, img, a1, a2, a3, a4, a5, a6, a7, v13, v14, 0.9 * v1.env)

		local v15, v16 = fn18(v1.t, v1.role)

		if v16 >= 0 and v1.air then
			fn12(lg, planted + cos(v15) * v4 * 0.95, planted2 + sin(v15) * v4 * 0.3 - 4, 6, v13, 0.9 * v1.env)
		end
	elseif v2 == "space_gates" then
		fn14(lg, img, a1, a2, a3, a4, a5, a6, a7, s1.blue, s1.purple, 0.85 * v1.env)

		for k = 1, 6 do
			local v17 = ((v1.air and v1.t or 1.8 + v1.t) * 0.7 + fn4(k)) % 1
			local v18 = v1.env * fn3(v17 / 0.2) * fn3((1 - v17) / 0.3)

			fn9(lg, planted + (fn4(k * 3.3) - 0.5) * weight * 1.1, planted2 + v3 * 0.5 - v17 * (v3 + 10), 3, 3, k % 2 == 0 and s1.lilac or s1.blue, 0.7 * v18)
		end
	end

	lg.pop()
end

local function fn20(unit, a1, a2, a3, a4, a5, a6, a7)
	local v1, v2 = fn15(a1, a2, a3, a4, a5, a6, a7)
	local v3 = abs(a5 or 2)
	local v4 = (a4 or 1) < 0 and -1 or 1

	return v1 + v4 * 4 * v3, v2, v1 + v4 * 6 * v3, v2 + 9 * v3, v1 + v4 * 5 * v3, v2 - 2 * v3
end

local function fn21(unit)
	local spaceWizardExchangeCast = unit._spaceWizardExchangeCast

	if not spaceWizardExchangeCast then
		return nil
	end

	local v1 = max(0, tonumber(spaceWizardExchangeCast.t) or 0)
	local exchange = spaceWizardExchangeCast.exchange

	return {
		t = v1,
		charge = min(1, v1 / s5),
		planted = v1 >= s5,
		since = max(0, v1 - s5),
		ex = exchange,
		exT = exchange and max(0, tonumber(exchange.t) or 0) or nil
	}
end

function M.drawBehind(unit, a1, a2, a3, a4, a5, a6, a7, a8)
	if not M.isWizard(unit) or unit.dying or not a1 or not a2 then
		return
	end

	local v1 = fn2(unit)

	if not M.hides(v1) then
		return
	end

	local v2 = fn21(unit)

	if not v2 then
		return
	end

	local lg = love.graphics
	local v3, v4, planted, v5 = fn20(unit, a2, a3, a4, a5, a6, a7, a8)

	lg.push("all")
	lg.setShader()

	if v1 == "space_gates" and v2.planted then
		local v6 = fn3(v2.since / 0.2) * (v2.ex and 1 or fn3(1 - v2.since / 0.5))

		fn9(lg, planted, v5 + 4, 20 * v6, 6 * v6, s1.dusk, 0.7 * v6)
		fn10(lg, planted, v5 + 4, 18 * v6, 6 * v6, s1.lilac, 0.85 * v6)
	end

	lg.pop()
end

function M.drawFront(unit, a1, a2, a3, a4, a5, a6, a7, a8)
	if not M.isWizard(unit) or unit.dying or not a1 or not a2 then
		return
	end

	local v1 = fn2(unit)

	if not M.hides(v1) then
		return
	end

	local planted, planted2, v2, v3, planted3, planted4 = fn20(unit, a2, a3, a4, a5, a6, a7, a8)
	local v4 = fn21(unit)

	if not v4 then
		unit._wizardStaffAt = nil

		return
	end

	unit._wizardStaffAt = {
		x = v4.planted and planted3 or planted,
		y = v4.planted and planted4 or planted2
	}

	local lg = love.graphics
	local v5 = fn3(v4.charge)
	local ex = v4.planted and (v4.ex and 1 or 0) or 1

	lg.push("all")
	lg.setShader()

	if v1 == "star_bubble" then
		if not v4.planted then
			fn9(lg, planted, planted2, 4 + 6 * v5, 4 + 6 * v5, s1.purple, 0.45 * v5)
			fn10(lg, planted, planted2, 3 + 6 * v5, 3 + 6 * v5, s1.blue, 0.7 * v5)
			fn9(lg, planted - 2, planted2 - 3, 2, 1.4, s1.white, 0.35 * v5, true)

			for i = 1, 3 do
				local v6 = v4.t * 5 + i * 2.1
				local v7 = 18 * (1 - v5) + 6

				fn9(lg, planted + cos(v6) * v7, planted2 + sin(v6) * v7, 2.4, 2.4, s1.pale, 0.7 * fn3(v4.t / 0.15))
			end
		else
			local v8 = fn3(v4.since / 0.45)

			fn10(lg, planted, planted2, 9 + 22 * v8, 9 + 22 * v8, s1.blue, 0.8 * (1 - v8))
			fn9(lg, planted, planted2, 10, 10, s1.purple, 0.35 * (1 - v8))
			fn9(lg, planted3, planted4, 6, 6, s1.lilac, 0.4 * ex * fn3(v4.since / 0.2))
		end
	elseif v1 == "tele_threads" then
		local planted5 = v4.planted and planted3 or planted
		local planted6 = v4.planted and planted4 or planted2
		local planted7 = v4.planted and ex or v5

		fn9(lg, planted5, planted6, 7 + 5 * planted7, 7 + 5 * planted7, s1.lilac, 0.45 * planted7)
		fn9(lg, planted5, planted6, 4, 4, s1.gold, 0.7 * planted7)
		fn9(lg, planted5, planted6, 2, 2, s1.white, 0.35 * planted7, true)

		if not v4.planted then
			for j = 0, 3 do
				local v9 = j * pi / 2 + 0.4
				local v10 = 6 + 18 * (1 - v5)

				fn11(lg, planted5 + cos(v9) * v10, planted6 + sin(v9) * v10, v9, 10 * (1 - v5) + 3, 4, s1.gold, 0.6 * fn3(v4.t / 0.1))
			end
		end
	elseif v1 == "twin_stars" then
		if not not v4.planted then
			local v11 = fn3(v4.since / 0.35)

			for k = 0, 1 do
				local v12 = -pi / 2 + (k == 0 and -0.6 or 0.6)

				fn12(lg, planted + cos(v12) * 30 * v11, planted2 + sin(v12) * 30 * v11, 4.5, k == 0 and s1.gold or s1.lilac, 0.9 * (1 - v11))
			end

			fn9(lg, planted, planted2, 10, 10, s1.lilac, 0.45 * (1 - v11))
		else
			for i2 = 0, 1 do
				local v13 = v4.t * (5 + 6 * v5) + i2 * pi
				local v14 = 15 * (1 - v5) + 5

				fn12(lg, planted + cos(v13) * v14, planted2 + sin(v13) * v14 * 0.7, 3.5 + 1.5 * v5, i2 == 0 and s1.gold or s1.lilac, 0.9 * fn3(v4.t / 0.12))
			end

			fn9(lg, planted, planted2, 5 + 4 * v5, 5 + 4 * v5, s1.lilac, 0.35 * v5)
		end
	elseif v1 == "space_gates" then
		if not not v4.planted then
			fn9(lg, planted3, planted4, 6, 6, s1.purple, 0.45 * ex * fn3(v4.since / 0.2))
		else
			fn9(lg, planted, planted2, 4 + 6 * v5, 4 + 6 * v5, s1.purple, 0.5 * v5)
			fn9(lg, planted, planted2, 3, 3, s1.lilac, 0.6 * v5)
		end
	end

	lg.pop()
end

local function fn22(ally)
	local wizardBodyAt = ally and ally._wizardBodyAt

	if wizardBodyAt and wizardBodyAt.x then
		return wizardBodyAt.x, wizardBodyAt.y
	end

	return tonumber(ally and ally.x) or 0, tonumber(ally and ally.y) or 0
end

local function fn23(lg, a1, a2, a3, a4, a5, a6, exT, a7)
	if a7 <= 0.003 then
		return
	end

	local v1 = (a1 + a3) * 0.5
	local v2 = min(a2, a4) - 28 - abs(a3 - a1) * 0.08
	local v3 = max(12, floor((abs(a3 - a1) + abs(a4 - a2) + 40) / 2.5))

	for i = 0, v3 do
		local v4 = i / v3

		if a5 <= v4 and v4 <= a6 then
			local v5 = 1 - v4
			local planted = v5 * v5 * a1 + 2 * v5 * v4 * v1 + v4 * v4 * a3
			local planted2 = v5 * v5 * a2 + 2 * v5 * v4 * v2 + v4 * v4 * a4 + sin(exT * 2 + v4 * 5) * 2 * v4 * (1 - v4) * 4

			fn9(lg, planted, planted2, 3.6, 3.6, s1.lilac, 0.2 * a7)
			fn9(lg, planted, planted2, 1.5, 1.5, s1.gold, 0.38 * a7)
		end
	end

	for j = 0, 1 do
		local v6 = (exT * 0.8 + j * 0.5) % 1

		if a5 <= v6 and v6 <= a6 then
			local v7 = 1 - v6
			local planted3 = v7 * v7 * a1 + 2 * v7 * v6 * v1 + v6 * v6 * a3
			local planted4 = v7 * v7 * a2 + 2 * v7 * v6 * v2 + v6 * v6 * a4 + sin(exT * 2 + v6 * 5) * 2 * v6 * (1 - v6) * 4

			fn9(lg, planted3, planted4, 4.5, 4.5, s1.gold, 0.7 * a7 * fn3(v6 / 0.1) * fn3((1 - v6) / 0.1))
		end
	end
end

local function fn24(ex, a1, exT, a2)
	local v1 = (tonumber(ex.height) or 18) * a2
	local sway = tonumber(ex.sway) or 6
	local upperX = tonumber(ex.upperX) or 0
	local upperY = tonumber(ex.upperY) or 0
	local lowerX = tonumber(ex.lowerX) or 0
	local lowerY = tonumber(ex.lowerY) or 0
	local v2 = upperX
	local v3 = upperY
	local v4 = lowerX
	local v5 = lowerY
	local v6 = 1

	if a1 == "lower" then
		v2, v3, v4, v5, v6 = lowerX, lowerY, upperX, upperY, -1
	end

	if exT < s2 then
		return v2, v3 - v1 * fn3(exT / s2)
	end

	if exT < s2 + s3 then
		local v7 = (exT - s2) / s3
		local v8 = fn3(v7)

		return v2 + (v4 - v2) * v8 + v6 * sin(pi * v7) * sway, v3 + (v5 - v3) * v8 - v1 - sin(pi * v7) * 2 * a2
	end

	return v4, v5 - v1 * (1 - fn3((exT - s2 - s3) / s4))
end

local function fn25(lg, bf, enemy, a1)
	local v1 = fn21(enemy)
	local wizardStaffAt = enemy._wizardStaffAt
	local v2 = max(1, (tonumber(bf.ui and bf.ui.battle and bf.ui.battle.allySize32) or 64) / 32)

	if v1 and v1.ex then
		local ex = v1.ex
		local exT = v1.exT

		for i, item in ipairs({
			"upper",
			"lower"
		}) do
			local ally = ex[item]

			if ally then
				local v3, v4 = fn22(ally)

				if a1 == "tele_threads" and wizardStaffAt then
					fn23(lg, wizardStaffAt.x, wizardStaffAt.y, v3, v4 - 6, 0, fn3(exT / 0.2), exT, fn3(exT / 0.1))
				elseif a1 == "twin_stars" and exT >= s2 then
					local v5, v6 = fn24(ex, item, exT, v2)
					local v7 = v3 - v5
					local v8 = v4 - v6
					local v9 = fn17(item)
					local v10 = 1 - fn3((exT - s2 - s3) / 0.3)

					for j = 1, 10 do
						local exT2 = exT - j * 0.035

						if exT2 >= s2 then
							local v11, v12 = fn24(ex, item, exT2, v2)
							local v13 = 1 - j / 11

							fn9(lg, v11 + v7, v12 + v8, 12 * v13 + 3, 12 * v13 + 3, v9, 0.5 * v13 * v10)
							fn9(lg, v11 + v7, v12 + v8, 4 * v13 + 1, 4 * v13 + 1, s1.white, 0.25 * v13 * v10, true)
						end
					end
				end
			end
		end

		if a1 == "twin_stars" then
			local v14 = (exT - s2) / s3
			local v15 = fn3(1 - abs(v14 - 0.5) / 0.22)

			if v15 > 0.003 and ex.upper and ex.lower then
				local v16, v17 = fn22(ex.upper)
				local v18, v19 = fn22(ex.lower)
				local planted = (v16 + v18) * 0.5
				local planted2 = (v17 + v19) * 0.5

				fn9(lg, planted, planted2, 22, 18, s1.lilac, 0.35 * v15)
				fn9(lg, planted, planted2, 14, 12, s1.gold, 0.4 * v15)
				fn12(lg, planted, planted2, 12, s1.white, 0.7 * v15)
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
		if unit._spaceWizardExchangeCast and (fn and fn(unit) or M.isWizard(unit)) then
			local v1 = fn2(unit)

			if M.hides(v1) then
				fn25(lg, bf, unit, v1)
			end
		end
	end

	for j, ally in ipairs(bf.allies or {}) do
		local spaceWizardLanded = ally._spaceWizardLanded
		local owner = spaceWizardLanded and spaceWizardLanded.owner

		if owner and fn2(owner) == "tele_threads" and owner._wizardStaffAt then
			local v2 = max(0, tonumber(spaceWizardLanded.t) or 0)
			local v3, v4 = fn22(ally)

			fn23(lg, owner._wizardStaffAt.x, owner._wizardStaffAt.y, v3, v4 - 6, 0, 1 - fn3(v2 / 0.35), 1.8 + v2, fn3(1 - v2 / 0.35))
		end
	end

	lg.pop()
end

local function fn26(bf, ally)
	if bf.entityGroundPoint then
		local v1, v2 = bf:entityGroundPoint(ally)

		if v1 and v2 then
			return v1 - (tonumber(ally.x) or 0), v2 - (tonumber(ally.y) or 0)
		end
	end

	return 0, 29
end

local function fn27(lg, planted, planted2, a1, exT)
	if a1 <= 0.003 then
		return
	end

	fn9(lg, planted, planted2, 26 * a1, 8 * a1, s1.dusk, 0.75 * a1)
	fn9(lg, planted, planted2, 20 * a1, 6 * a1, s1.violet, 0.45 * a1)
	fn10(lg, planted, planted2, 22 * a1, 7 * a1, s1.lilac, 0.9 * a1)
	fn10(lg, planted, planted2, 15 * a1, 5 * a1, s1.blue, 0.45 * a1 * (0.75 + 0.25 * sin(exT * 2.5)))
	fn11(lg, planted, planted2 - 2, -pi / 2, 72 * a1, 30 * a1, s1.purple, 0.32 * a1)
	fn11(lg, planted, planted2 - 2, -pi / 2, 54 * a1, 12 * a1, s1.lilac, 0.38 * a1)
end

function M.drawGround(bf)
	if not bf then
		return
	end

	local lg = love.graphics

	lg.push("all")
	lg.setShader()

	for i, unit in ipairs(bf.enemies or {}) do
		local spaceWizardExchangeCast = unit._spaceWizardExchangeCast and fn21(unit)

		if spaceWizardExchangeCast and spaceWizardExchangeCast.ex and fn2(unit) == "space_gates" and M.isWizard(unit) then
			local ex = spaceWizardExchangeCast.ex
			local exT = spaceWizardExchangeCast.exT
			local v1, v2 = fn26(bf, ex.upper or unit)
			local v3 = fn3(exT / 0.2)

			fn27(lg, (tonumber(ex.upperX) or 0) + v1, (tonumber(ex.upperY) or 0) + v2, v3, exT)
			fn27(lg, (tonumber(ex.lowerX) or 0) + v1, (tonumber(ex.lowerY) or 0) + v2, v3, exT + 1.3)
		end
	end

	for j, ally in ipairs(bf.allies or {}) do
		local spaceWizardLanded = ally._spaceWizardLanded
		local owner = spaceWizardLanded and spaceWizardLanded.owner
		local v4 = owner and fn2(owner) or M.STYLE

		if spaceWizardLanded and M.hides(v4) then
			local v5 = max(0, tonumber(spaceWizardLanded.t) or 0)
			local v6, v7 = fn26(bf, ally)
			local planted = (tonumber(ally.x) or 0) + v6
			local planted2 = (tonumber(ally.y) or 0) + v7

			if v4 == "space_gates" then
				fn27(lg, planted, planted2, 1 - fn3(v5 / 0.35), 1.8 + v5)
			elseif v4 == "twin_stars" then
				local v8 = fn17(spaceWizardLanded.role)
				local v9 = fn3(v5 / 0.45)

				fn10(lg, planted, planted2, 8 + 20 * v9, (8 + 20 * v9) * 0.34, v8, 0.8 * fn3(v5 / 0.08) * (1 - v9))
			elseif v4 == "tele_threads" then
				fn9(lg, planted, planted2, 18, 6, s1.gold, 0.4 * fn3(v5 / 0.08) * (1 - fn3(v5 / 0.4)))
			elseif v4 == "star_bubble" then
				fn9(lg, planted, planted2, 18, 6, s1.lilac, 0.35 * fn3(v5 / 0.08) * (1 - fn3(v5 / 0.4)))
			end
		end
	end

	lg.pop()
end

return M
