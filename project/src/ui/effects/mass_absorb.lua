-- Submodule: src.ui.effects.mass_absorb

local item_effects = require("src.ui.effects.item_effects")

local M = {
	CLIMAX = 0.7,
	WHITE_MAX = 0.55,
	STYLE = "soul",
	STYLES = {
		"soul",
		"drawn",
		"dissolve",
		"ink"
	},
	UNIT = {
		dissolve = 0.78,
		soul = 0.62,
		ink = 0.82,
		drawn = 0.58
	}
}
local floor = math.floor
local min = math.min
local max = math.max
local sin = math.sin
local cos = math.cos
local pi = math.pi
local sqrt = math.sqrt

local function fn1(a1)
	return a1 < 0 and 0 or a1 > 1 and 1 or a1
end

local function fn2(a1)
	a1 = fn1(a1)

	return a1 * a1 * (3 - 2 * a1)
end

local function fn3(a1)
	local sinA = sin(a1 * 12.9898 + 78.233) * 43758.5453

	return sinA - floor(sinA)
end

local function fn4(a1, a2, a3)
	return {
		(a1 + 0.25) / 255,
		(a2 + 0.25) / 255,
		(a3 + 0.25) / 255
	}
end

local s1 = {
	inkDeep = fn4(36, 22, 54),
	deep = fn4(59, 35, 87),
	violet = fn4(123, 75, 179),
	lilac = fn4(195, 154, 240),
	gold = fn4(242, 210, 122),
	cream = fn4(255, 243, 196),
	outline = fn4(43, 41, 40)
}
local s2
local s3
local s4
local s5

local function fn5()
	if s3 == nil then
		local ok, res = pcall(love.graphics.newShader, "      extern vec3 c0; extern vec3 c1; extern vec3 c2; extern vec3 c3;\n      vec4 effect(vec4 color, Image tex, vec2 uv, vec2 sc) {\n        vec4 t = Texel(tex, uv);\n        float l = dot(t.rgb, vec3(0.299, 0.587, 0.114));\n        vec3 c = c3;\n        if (l < 0.22) { c = c0; } else if (l < 0.42) { c = c1; } else if (l < 0.66) { c = c2; }\n        return vec4(c, t.a * color.a);\n      }\n    ")

		s3 = ok and res or false

		if s3 then
			s3:send("c0", {
				0.1411764705882353,
				0.08627450980392157,
				0.21176470588235294
			})
			s3:send("c1", {
				0.2823529411764706,
				0.17254901960784313,
				0.43137254901960786
			})
			s3:send("c2", {
				0.4823529411764706,
				0.29411764705882354,
				0.7019607843137254
			})
			s3:send("c3", {
				0.7647058823529411,
				0.6039215686274509,
				0.9411764705882353
			})
		end
	end

	return s3 or nil
end

local function fn6()
	if s2 == nil then
		local ok, res = pcall(love.graphics.newShader, "      vec4 effect(vec4 color, Image tex, vec2 uv, vec2 sc) {\n        return vec4(color.rgb, color.a * step(0.01, Texel(tex, uv).a));\n      }\n    ")

		s2 = ok and res or false
	end

	return s2 or nil
end

local function fn7()
	if not s4 then
		local imgData = love.image.newImageData(64, 64)

		imgData:mapPixel(function(a1, a2)
			local v1 = sqrt((a1 - 31.5)^2 + (a2 - 31.5)^2) / 32
			local v2 = fn1(1 - v1)

			return 1, 1, 1, v2 * v2 * (3 - 2 * v2)
		end)

		s4 = love.graphics.newImage(imgData)

		s4:setFilter("linear", "linear")
	end

	return s4
end

local function fn8()
	if not s5 then
		local imgData = love.image.newImageData(1, 1)

		imgData:setPixel(0, 0, 1, 1, 1, 1)

		s5 = love.graphics.newImage(imgData)

		s5:setFilter("nearest", "nearest")
	end

	return s5
end

local function fn9(a1, a2, a3, a4, a5)
	if a5 <= 0.002 or a3 <= 0 then
		return
	end

	local lg = love.graphics

	lg.setColor(a4[1], a4[2], a4[3], a5)
	lg.draw(fn7(), a1, a2, 0, a3 / 32, a3 / 32, 32, 32)
end

local function fn10(massAbsorbFX, units, a1)
	return massAbsorbFX.units[units].t0 or (units - 1) * a1
end

function M.timing(massAbsorbFX)
	local units = #massAbsorbFX.units
	local hold = massAbsorbFX.hold and 0.08 or min(0.07, 0.8 / max(1, units - 1))
	local style = M.UNIT[massAbsorbFX.style] or 0.6

	return hold, style, (units - 1) * hold + style
end

local function fn11(a1, a2, a3)
	if not a1.image or not a1.quad or not a1.x0 then
		return
	end

	local lg = love.graphics
	local qx, qy, qw, qh = a1.quad:getViewport()

	lg.setColor(1, 1, 1, a2 or 1)

	if not a3 then
		lg.draw(a1.image, a1.quad, a1.x0, a1.y0, 0, a1.dx, a1.dy)
	else
		local v1 = a3[1]
		local v2 = a3[2]
		local v3 = a3[3] or 0

		if v2 < v1 then
			return
		end

		a1._rowQuads = a1._rowQuads or {}

		local v4 = v1 * 1000 + v2
		local rowQuads = a1._rowQuads[v4]

		if not rowQuads then
			local imgW, imgH = a1.image:getDimensions()

			rowQuads = love.graphics.newQuad(qx, qy + v1, qw, v2 - v1 + 1, imgW, imgH)
			a1._rowQuads[v4] = rowQuads
		end

		lg.draw(a1.image, rowQuads, a1.x0, a1.y0 + (v1 + v3) * a1.dy, 0, a1.dx, a1.dy)
	end
end

local function fn12(a1, a2, a3, a4, a5)
	local v1 = fn6()

	if not v1 or not a1.image or not a1.quad then
		return
	end

	local lg = love.graphics
	local prevShader = lg.getShader()

	lg.setShader(v1)
	lg.setColor(a2[1], a2[2], a2[3], a3)
	lg.draw(a1.image, a1.quad, a1.x0 + (a4 or 0), a1.y0 + (a5 or 0), 0, a1.dx, a1.dy)
	lg.setShader(prevShader)
end

local function fn13(fx, a1, a2, a3)
	local v1 = rawget(_G, "__slotDrawFerretCourierUnitShadow")
	local gUi = rawget(_G, "ui")

	if v1 and fx.asset and a1 > 0.01 then
		v1(fx.asset, math.abs(fx.dx or 2), a2 or fx.footX, a3 or fx.footY, a1, gUi and gUi.battle and gUi.battle.shadow)
	end
end

local proxy = setmetatable({}, {
	__mode = "k"
})

local function fn14(fx)
	if not fx.imageData or not fx.quad then
		return {}
	end

	local quad = proxy[fx.quad]

	if quad then
		return quad
	end

	local list = {}
	local qx, qy, qw, qh = fx.quad:getViewport()
	local v1 = qh

	for i = 0, qh - 1 do
		for j = 0, qw - 1 do
			local pxR, pxG, pxB, pxA = fx.imageData:getPixel(qx + j, qy + i)

			if pxA > 0.05 then
				list[#list + 1] = {
					c = j,
					r = i,
					col = {
						pxR,
						pxG,
						pxB
					}
				}
				v1 = min(v1, i)
			end
		end
	end

	list.top, list.h = v1, qh
	proxy[fx.quad] = list

	return list
end

local function fn15(a1, a2, a3, a4, a5, a6)
	local v1 = (a1 + a3) * 0.5
	local v2 = min(a2, a4) - a5
	local v3 = (1 - a6) * (1 - a6)
	local v4 = 2 * (1 - a6) * a6

	return v3 * a1 + v4 * v1 + a6 * a6 * a3, v3 * a2 + v4 * v2 + a6 * a6 * a4
end

local function fn16(massAbsorbFX, fx, elapsed, a1, a2)
	local units2 = #massAbsorbFX.units
	local count = 0

	for units = 1, units2 do
		if elapsed >= fn10(massAbsorbFX, units, a1) + a2 then
			count = count + 1
		end
	end

	local v1 = fn2(count / (massAbsorbFX.hold and 12 or max(1, units2)))
	local v2 = units2 > 0 and fn10(massAbsorbFX, units2, a1) + a2 or 0

	if massAbsorbFX.hold and not massAbsorbFX.ended then
		v2 = math.huge
	end

	local v3 = elapsed - v2
	local v4 = v3 >= 0 and (v3 < 0.1 and fn2(v3 / 0.1) or 1 - fn2((v3 - 0.1) / (M.CLIMAX - 0.1))) or 0
	local lg = love.graphics
	local prevBlend, prevAlphaMode = lg.getBlendMode()

	lg.setBlendMode("add", "alphamultiply")

	local v5 = massAbsorbFX.style == "ink" and s1.violet or s1.gold

	if v1 > 0 and v3 < M.CLIMAX then
		local v6 = v3 >= 0 and 1 - fn2(v3 / M.CLIMAX) or 1

		fn9(fx.cx, fx.cy, 16 + 10 * v1, v5, (0.08 + 0.16 * v1) * v6)
	end

	if v4 > 0 then
		fn9(fx.cx, fx.cy, 28, v5, 0.3 * v4)
		fn9(fx.cx, fx.cy, 8, s1.cream, M.WHITE_MAX * 0.7 * v4)
		fn12(fx, s1.cream, 0.14 * v4)
	end

	lg.setBlendMode(prevBlend, prevAlphaMode)

	return v3
end

local function fn17(unit, a1, fx, a2, a3, a4)
	local lg = love.graphics
	local v1 = 1 - fn2((a1 - 0.12) / 0.18)

	if a1 < 0.3 then
		fn13(unit, 0.9 * v1)
		fn11(unit, v1)

		local prevBlend, prevAlphaMode = lg.getBlendMode()

		lg.setBlendMode("add", "alphamultiply")
		fn12(unit, s1.cream, 0.5 * fn2(a1 / 0.16) * v1)
		lg.setBlendMode(prevBlend, prevAlphaMode)
	end

	local v2 = (a1 - 0.16) / (a2 - 0.16)

	if v2 < 0 or v2 > 1.05 then
		return
	end

	local v3 = 18 + sqrt((fx.cx - unit.cx)^2 + (fx.cy - unit.cy)^2) * 0.28 + a3 * 10
	local prevBlend2, prevAlphaMode2 = lg.getBlendMode()

	lg.setBlendMode("add", "alphamultiply")

	local v4 = M.HIT ~= "none"
	local v5 = v4 and fn1(v2)^2.4 or fn2(v2)
	local v6 = fn2(v2 / 0.2)

	for i = 9, 1, -1 do
		local v7 = v5 - i * 0.035

		if v7 > 0 then
			local v8, v9 = fn15(unit.cx, unit.cy, fx.cx, fx.cy, v3, v7)
			local v10 = (1 - i / 10)^1.6

			fn9(v8, v9, 4 + 6 * v10, s1.gold, 0.32 * v10 * v6)
		end
	end

	local v11, v12 = fn15(unit.cx, unit.cy, fx.cx, fx.cy, v3, v5)
	local v13 = 1 - fn2((v2 - (v4 and 0.96 or 0.85)) / (v4 and 0.09 or 0.2))

	fn9(v11, v12, 13, s1.gold, 0.55 * v6 * v13 * a4)
	fn9(v11, v12, 4, s1.cream, M.WHITE_MAX * v6 * v13 * a4)
	lg.setBlendMode(prevBlend2, prevAlphaMode2)
end

local function fn18(fx, a1, fx2, a2)
	local v1 = fn2(a1 / 0.18)
	local v2 = fn1((a1 - 0.1) / (a2 - 0.1))
	local v3 = v2 * v2 * (3 - 2 * v2) * 0.35 + v2 * v2 * 0.65
	local v4 = floor((fx2.footX - fx.footX) * v3 + 0.5)
	local v5 = floor((fx2.footY - fx.footY) * v3 + 0.5)
	local v6 = 1 - fn2((v2 - 0.78) / 0.22)

	if v6 <= 0 then
		return
	end

	local v7 = {
		image = fx.image,
		quad = fx.quad,
		x0 = fx.x0 + v4,
		y0 = fx.y0 + v5,
		dx = fx.dx,
		dy = fx.dy
	}

	fn13(fx, 0.9 * v6, fx.footX + v4, fx.footY + v5)

	local dx = math.abs(fx.dx or 2)
	local dy = math.abs(fx.dy or 2)

	for i, item in ipairs({
		{
			-1,
			0
		},
		{
			1,
			0
		},
		{
			0,
			-1
		},
		{
			0,
			1
		}
	}) do
		fn12(v7, s1.outline, v1 * v6, item[1] * dx, item[2] * dy)
	end

	fn11(v7, v6 * (1 - v1))

	local v8 = fn5()

	if v8 and v1 > 0 and fx.image and fx.quad then
		local lg = love.graphics
		local prevShader = lg.getShader()

		lg.setShader(v8)
		lg.setColor(1, 1, 1, v1 * v6)
		lg.draw(fx.image, fx.quad, v7.x0, v7.y0, 0, fx.dx, fx.dy)
		lg.setShader(prevShader)
	end
end

local function fn19(unit, a1, fx, a2, units, a3)
	local v1 = fn14(unit)
	local top = v1.top or 0
	local v2 = max(1, (v1.h or 32) - (v1.top or 0))
	local dx = math.abs(unit.dx or 2)
	local dy = math.abs(unit.dy or 2)
	local list = {}

	for i, item in ipairs(v1) do
		local v3 = fn3(units * 131 + i)
		local v4 = 0.04 + (item.r - top) / v2 * 0.3 + v3 * 0.06
		local v5 = unit.x0 + (item.c + (unit.dx < 0 and 1 or 0)) * unit.dx
		local v6 = unit.y0 + item.r * unit.dy

		if a1 < v4 then
			list[#list + 1] = item
		else
			local v7 = 0.3 + v3 * 0.14
			local v8 = (a1 - v4) / v7

			if v8 < 1 then
				local v9 = v8 * v8 * (3 - 2 * v8)
				local v10 = fx.cx + (fn3(i * 7 + units) - 0.5) * 14
				local v11 = fx.cy + (fn3(i * 13 + units) - 0.5) * 18
				local v12 = 10 + v3 * 26
				local v13, v14 = fn15(v5, v6, v10, v11, v12, v9)
				local v15 = v8 < 0.35 and item.col or v8 < 0.7 and s1.lilac or v8 < 0.88 and s1.gold or s1.cream

				a3:setColor(v15[1], v15[2], v15[3], 1)
				a3:add(floor(v13 / dx + 0.5) * dx, floor(v14 / dy + 0.5) * dy, 0, dx, dy)
			end
		end
	end

	if #list > 0 then
		local v16 = #list == #v1

		fn13(unit, 0.9 * (#list / max(1, #v1)))

		if not v16 then
			for j, item2 in ipairs(list) do
				a3:setColor(item2.col[1], item2.col[2], item2.col[3], 1)
				a3:add(unit.x0 + (item2.c + (unit.dx < 0 and 1 or 0)) * unit.dx, unit.y0 + item2.r * unit.dy, 0, dx, dy)
			end
		else
			fn11(unit, 1)
		end
	end
end

local function fn20(fx, a1, fx2, a2, a3)
	local lg = love.graphics
	local dx = math.abs(fx.dx or 2)
	local v1 = fn2(a1 / 0.24)
	local v2 = fn2((a1 - 0.22) / 0.3)
	local v3 = fn2((a1 - 0.52) / (a2 - 0.52))
	local footX = fx2.footX
	local footY = fx2.footY
	local footX2 = fx.footX
	local footY2 = fx.footY
	local v4 = footX2 + (footX - footX2) * v3
	local v5 = footY2 + (footY - footY2) * v3
	local v6 = v1
	local v7 = 0

	if v3 > 0 then
		v6 = 1 - v3
	end

	local v8 = sqrt((footX2 - footX)^2 + (footY2 - footY)^2)
	local v9 = max(2, floor(v8 * v6 / dx))

	for i = 0, v9 do
		local v10 = v7 + (v6 - v7) * (i / v9)
		local v11 = footX + (footX2 - footX) * v10
		local v12 = footY + (footY2 - footY) * v10 + sin(v10 * 9 + a3 * 6) * 3 * (1 - v10) * v10 * 4
		local v13 = i == v9 and 1 or 2

		lg.setColor(s1.deep[1], s1.deep[2], s1.deep[3], 0.95)
		lg.rectangle("fill", floor(v11 / dx) * dx, floor(v12 / dx) * dx - dx, dx * v13, dx * 2)
		lg.setColor(s1.violet[1], s1.violet[2], s1.violet[3], 0.85)
		lg.rectangle("fill", floor(v11 / dx) * dx, floor(v12 / dx) * dx - dx, dx, dx)
	end

	if fx.quad and v2 < 1 then
		local v14 = fn14(fx)
		local qx, qy, qw, qh = fx.quad:getViewport()
		local v15 = qh - (v14.top or 0)
		local v16 = floor(v15 * v2 + 0.5)

		fn13(fx, 0.9)
		fn11(fx, 1, {
			0,
			qh - 1 - v16,
			v16
		})
	end

	if v2 > 0 then
		local v17 = (9 + 3 * (1 - v3)) * v2
		local v18 = 1 - fn2((v3 - 0.85) / 0.15)

		lg.setColor(s1.inkDeep[1], s1.inkDeep[2], s1.inkDeep[3], 0.75 * v18)
		lg.ellipse("fill", floor(v4 + 0.5), floor(v5 + 0.5), v17, v17 * 0.38)
		lg.setColor(s1.violet[1], s1.violet[2], s1.violet[3], 0.45 * v18)
		lg.ellipse("line", floor(v4 + 0.5), floor(v5 + 0.5), v17, v17 * 0.38)
	end
end

M.HIT = "body"
M.HITS = {
	"none",
	"body",
	"shards",
	"ring",
	"count"
}
M.BIG_GAP = 0.3333333333333333

local s6 = {
	dust = fn4(176, 156, 130),
	dustDark = fn4(96, 84, 88),
	deepGold = fn4(201, 138, 58),
	square = function(a1, a2, a3, a4, a5)
		if a4 <= 0.01 then
			return
		end

		a5 = a5 or 2

		love.graphics.setColor(a3[1], a3[2], a3[3], a4)
		love.graphics.rectangle("fill", floor(a1 / 2) * 2, floor(a2 / 2) * 2, a5, a5)
	end
}

function s6.chip(a1, a2, a3, a4, a5)
	s6.square(a1, a2 + 2, s1.outline, a4 * 0.7, a5)
	s6.square(a1, a2, a3, a4, a5)
end

function M.landPitch(a1)
	return 2^(min(12, a1 - 1) / 12)
end

s6.VOICES = 6
s6.voices = {}

function s6.sound(bf, a1)
	local absorbLand = bf.assets and bf.assets.audio and bf.assets.audio.absorbLand

	if not absorbLand then
		return
	end

	if s6.voices.base ~= absorbLand then
		s6.voices = {
			base = absorbLand
		}
	end

	local voices = s6.voices
	local v1

	for i = 1, s6.VOICES do
		voices[i] = voices[i] or absorbLand:clone()

		if not v1 and not voices[i]:isPlaying() then
			v1 = voices[i]
		end
	end

	if not v1 then
		voices.turn = (voices.turn or 0) % s6.VOICES + 1
		v1 = voices[voices.turn]

		v1:stop()
	end

	local menuSettings = bf.ui and bf.ui.menuSettings
	local absorbLand2 = bf.assets.audioBaseGain and bf.assets.audioBaseGain.absorbLand or 1

	v1:setVolume((menuSettings and menuSettings.sfxVolume or 1) * absorbLand2 * (0.92 + 0.08 * fn3(a1 * 3.1)))
	v1:setPitch(M.landPitch(a1) * 2^((fn3(a1 * 7.7) - 0.5) * 20 / 1200))
	v1:play()
end

function s6.land(bf, massAbsorbFX, fx, unit)
	local elapsed = massAbsorbFX.t or 0

	massAbsorbFX.landed = (massAbsorbFX.landed or 0) + 1

	local v1 = fn2(massAbsorbFX.landed / 10)
	local v2 = elapsed - (massAbsorbFX.lastBig or -9) >= M.BIG_GAP

	if v2 then
		massAbsorbFX.lastBig = elapsed
	end

	local loaded = package.loaded["src.ui.imprint"]
	local absorbAllRect = bf.imprintModal and loaded and loaded._absorbAllRect

	massAbsorbFX.hits = massAbsorbFX.hits or {}
	massAbsorbFX.hits[#massAbsorbFX.hits + 1] = {
		t = elapsed,
		n = massAbsorbFX.landed,
		power = v1,
		big = v2,
		gain = unit.gain,
		cx = fx.cx,
		cy = fx.cy,
		footX = fx.footX,
		footY = fx.footY,
		minY = absorbAllRect and absorbAllRect.y + absorbAllRect.h + 2 or nil
	}

	if M.HIT == "none" then
		return
	end

	s6.sound(bf, massAbsorbFX.landed)

	if M.HIT == "body" then
		if v2 then
			massAbsorbFX.absorber.absorbPulse = {
				steady = true,
				dur = 0.26,
				beats = 1,
				t = 0,
				amp = 0.09 + 0.07 * v1
			}
		elseif not massAbsorbFX.absorber.absorbPulse then
			massAbsorbFX.absorber.absorbPulse = {
				steady = true,
				dur = 0.14,
				amp = 0.04,
				beats = 1,
				t = 0
			}
		end
	elseif v2 then
		massAbsorbFX.absorber.absorbPulse = {
			steady = true,
			dur = 0.2,
			amp = 0.05,
			beats = 1,
			t = 0
		}
	end

	if M.HIT == "ring" and v2 then
		bf.cameraShake = {
			dur = 0.14,
			t = 0,
			ampY = 2 + v1
		}
	end

	massAbsorbFX.total = (massAbsorbFX.total or 0) + (tonumber(unit.gain) or 0)
	massAbsorbFX.stampT = elapsed
end

function s6.arrivals(bf, massAbsorbFX, fx)
	local v1, v2 = M.timing(massAbsorbFX)
	local elapsed = massAbsorbFX.t or 0

	for units, unit in ipairs(massAbsorbFX.units) do
		if not unit.landed and elapsed >= fn10(massAbsorbFX, units, v1) + v2 - 0.02 then
			unit.landed = true

			s6.land(bf, massAbsorbFX, fx, unit)
		end
	end
end

function s6.body(self, a1, a2)
	if not self.big or not a2 or a1 >= 0.33 then
		return
	end

	local v1 = fn2(a1 / 0.08) * (1 - fn2((a1 - 0.08) / 0.25))
	local lg = love.graphics
	local prevBlend, prevAlphaMode = lg.getBlendMode()

	lg.setBlendMode("add", "alphamultiply")
	fn12(a2, s1.gold, (0.3 + 0.22 * self.power) * v1)
	lg.setBlendMode(prevBlend, prevAlphaMode)
end

function s6.shards(self, a1)
	local v1 = 0.55

	if v1 <= a1 then
		return
	end

	local v2 = self.big and 16 + floor(14 * self.power) or 5

	for i = 1, v2 do
		local v3 = fn3(self.n * 5.1 + i)
		local v4 = fn3(self.n * 9.7 + i * 2)
		local v5 = -pi / 2 + (v3 - 0.5) * pi * 1.9
		local v6 = (self.big and 130 or 80) + 120 * v4 + 70 * self.power
		local v7 = v1 * (0.6 + 0.4 * v4)

		if a1 < v7 then
			local v8 = fn2(a1 / 0.08) * (1 - fn2((a1 - v7 + 0.22) / 0.22))
			local v9 = i % 4 == 0 and s1.cream or i % 2 == 0 and s1.gold or s6.deepGold
			local v10 = self.cx + cos(v5) * (14 + v6 * a1)
			local v11 = self.cy + sin(v5) * (14 + v6 * a1) * 0.85 + 340 * a1 * a1

			s6.chip(v10, v11, v9, v9 == s1.cream and v8 * 0.8 or v8, self.big and a1 < v7 * 0.55 and 4 or 2)
		end
	end

	if self.big then
		local v12 = fn2(a1 / 0.08) * (1 - fn2((a1 - 0.08) / 0.25))
		local v13 = 8 + floor(14 * fn2(a1 / 0.12))

		for j = -v13, v13, 2 do
			s6.square(self.cx + j, self.cy, s1.cream, v12 * M.WHITE_MAX, 2)
			s6.square(self.cx, self.cy + j, s1.cream, v12 * M.WHITE_MAX, 2)
		end
	end
end

function s6.band(fx, a1, a2, a3)
	local v1 = 0.4
	local v2 = a1 - a2

	if v2 <= 0 or v1 <= v2 then
		return
	end

	local v3 = v2 / v1
	local v4 = 1 - (1 - v3)^3
	local v5 = 12 + (46 + 26 * fx.power) * v4
	local v6 = fn2(v2 / 0.08) * (1 - fn2((v3 - 0.25) / 0.75)) * a3
	local v7 = max(20, floor(v5 * 0.9))
	local v8 = pi / 4

	for i = 0, v7 - 1 do
		if i % 5 ~= 4 then
			local v9 = i / v7 * pi * 2
			local cosA = cos(v8 / 2) / cos(v9 % v8 - v8 / 2)
			local v10 = fx.footX + cos(v9) * v5 * cosA
			local v11 = fx.footY + sin(v9) * v5 * cosA * 0.38

			s6.chip(v10, v11, i % 2 == 0 and s1.gold or s6.deepGold, v6, 4)
		end
	end
end

function s6.ring(fx, a1)
	if not fx.big then
		return
	end

	s6.band(fx, a1, 0, 1)
	s6.band(fx, a1, 0.08, 0.55)
end

function s6.counter(massAbsorbFX, fx, a1)
	local total = massAbsorbFX.total or 0
	local gUi = rawget(_G, "ui")
	local font = gUi and gUi.font or love.graphics.getFont()

	if total <= 0 or not font then
		return
	end

	local lg = love.graphics
	local v1 = (massAbsorbFX.t or 0) - (massAbsorbFX.stampT or 0)
	local v2 = a1 and a1 >= 0 and 1 - fn2((a1 - 0.25) / 0.4) or 1

	if v2 <= 0 then
		return
	end

	local v3 = (total >= 20 and 4 or total >= 8 and 3 or 2) + (v1 < 0.07 and 1 or 0)
	local v4 = "+" .. total
	local width = font:getWidth(v4) * v3
	local v5 = fx.cx < 390 and 1 or -1
	local v6 = floor(fx.cx + v5 * 42 - (v5 < 0 and width or 0) + 0.5)
	local v7 = floor(fx.cy - 26 - (v1 < 0.14 and (1 - v1 / 0.14) * 8 or 0) + 0.5)
	local loaded = package.loaded["src.ui.imprint"]
	local absorbAllRect = massAbsorbFX.hold and not massAbsorbFX.ended and loaded and loaded._absorbAllRect

	if absorbAllRect then
		v7 = max(v7, absorbAllRect.y + absorbAllRect.h + 2)
	end

	lg.setFont(font)
	lg.setColor(s1.outline[1], s1.outline[2], s1.outline[3], v2)

	for i, item in ipairs({
		{
			-1,
			0
		},
		{
			1,
			0
		},
		{
			0,
			-1
		},
		{
			0,
			1
		},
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
		lg.print(v4, v6 + item[1] * v3, v7 + item[2] * v3, 0, v3, v3)
	end

	local v8 = v1 < 0.1 and s1.cream or s1.gold

	lg.setColor(v8[1], v8[2], v8[3], v2)
	lg.print(v4, v6, v7, 0, v3, v3)
end

function s6.draw(massAbsorbFX, fx, a1)
	if M.HIT == "count" then
		s6.counter(massAbsorbFX, fx, a1)
	end

	local hits = massAbsorbFX.hits
	local v1 = M.HIT ~= "count" and s6[M.HIT] or nil

	if not hits then
		return
	end

	local elapsed = massAbsorbFX.t or 0

	for i = #hits, 1, -1 do
		local v2 = elapsed - hits[i].t

		if v2 > 0.8 then
			table.remove(hits, i)
		elseif v1 then
			v1(hits[i], v2, fx)
		end
	end
end

function M.drawLook(massAbsorbFX, fx)
	if not massAbsorbFX or not fx or not massAbsorbFX.units then
		return
	end

	local lg = love.graphics
	local v1, v2 = M.timing(massAbsorbFX)
	local elapsed = massAbsorbFX.t or 0

	lg.push("all")

	if massAbsorbFX.style == "ink" then
		local units3 = #massAbsorbFX.units
		local count = 0

		for units = 1, units3 do
			if elapsed >= fn10(massAbsorbFX, units, v1) + v2 then
				count = count + 1
			end
		end

		local v3 = massAbsorbFX.hold and not massAbsorbFX.ended and -1 or elapsed - (fn10(massAbsorbFX, units3, v1) + v2)
		local v4 = v3 > 0 and 1 - fn2(v3 / M.CLIMAX) or 1
		local v5 = 10 + 8 * fn2(count / max(1, units3))

		lg.setColor(s1.inkDeep[1], s1.inkDeep[2], s1.inkDeep[3], 0.7 * v4 * fn2(elapsed / 0.2))
		lg.ellipse("fill", floor(fx.footX + 0.5), floor(fx.footY + 0.5), v5, v5 * 0.38)
	end

	local v6

	if massAbsorbFX.style == "dissolve" then
		massAbsorbFX._batch = massAbsorbFX._batch or love.graphics.newSpriteBatch(fn8(), 4096, "stream")
		v6 = massAbsorbFX._batch

		v6:clear()
	end

	for units2, fx2 in ipairs(massAbsorbFX.units) do
		local v7 = elapsed - fn10(massAbsorbFX, units2, v1)

		if v7 < 0 then
			fn13(fx2, 0.9)
			fn11(fx2, 1)
		elseif v7 <= v2 + 0.05 then
			local v8 = fn3(units2 * 3.7)

			if massAbsorbFX.style == "soul" then
				fn17(fx2, v7, fx, v2, v8, min(1, v1 / 0.07))
			elseif massAbsorbFX.style == "drawn" then
				fn18(fx2, v7, fx, v2)
			elseif massAbsorbFX.style == "dissolve" then
				fn19(fx2, v7, fx, v2, units2, v6)
			elseif massAbsorbFX.style == "ink" then
				fn20(fx2, v7, fx, v2, v8)
			end
		end
	end

	if v6 then
		lg.setColor(1, 1, 1, 1)
		lg.draw(v6)
	end

	local v9 = fn16(massAbsorbFX, fx, elapsed, v1, v2)

	s6.draw(massAbsorbFX, fx, v9)
	lg.pop()

	return v9
end

function M.draw(bf)
	local massAbsorbFX = bf and bf._massAbsorbFX

	if not massAbsorbFX then
		return
	end

	local absorber = massAbsorbFX.absorber
	local v1 = false

	for i, rosterUnit in ipairs(bf.rosterUnits or {}) do
		if rosterUnit == absorber then
			v1 = true

			break
		end
	end

	if not v1 or bf.mode == "battle" then
		bf._massAbsorbFX = nil

		return
	end

	local MassAbsorb = require("src.game.combat").mass_absorb
	local fx = MassAbsorb.capture(bf, absorber)
	local v2, v3, v4 = MassAbsorb.pulse(bf, absorber)

	if v2 and v3 and fx.x0 then
		fx.x0, fx.y0, fx.dx, fx.dy = v3 + (fx.x0 - v3) * v2, v4 + (fx.y0 - v4) * v2, fx.dx * v2, fx.dy * v2
	end

	s6.arrivals(bf, massAbsorbFX, fx)

	local v5 = M.drawLook(massAbsorbFX, fx)

	if v5 and v5 >= 0 and v5 < M.CLIMAX and not massAbsorbFX.swept then
		massAbsorbFX.swept = true
		absorber.absorbSweep = {
			dur = 0.9,
			alpha = 1,
			band = 0.28,
			t = 0,
			color = {
				1,
				0.93,
				0.55
			}
		}
		absorber.absorbPulse = {
			steady = true,
			dur = 0.8,
			amp = 0.06,
			beats = 1,
			t = 0
		}
	end

	if v5 and v5 >= M.CLIMAX then
		bf._massAbsorbFX = nil
	end
end

M.arrivals = s6.arrivals
item_effects.mass_absorb = M


return M
