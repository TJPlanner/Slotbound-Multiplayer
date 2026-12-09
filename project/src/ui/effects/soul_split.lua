-- Submodule: src.ui.effects.soul_split

local shadow_step = require("src.ui.effects.shadow_step")
local reapers_dance = require("src.ui.effects.reapers_dance")

local M = {}
local s1
local s2 = {
	A = {
		0.38,
		0.72,
		0.78
	},
	B = {
		0.62,
		0.48,
		0.78
	},
	C = {
		0.76,
		0.65,
		0.38
	}
}

function M.alpha(a1, a2)
	local v1 = math.max(0, math.min(1, (a1 or 0) / 0.2, (a2 or 0) / 0.35))

	return 0.48 * v1 * v1 * (3 - 2 * v1)
end

function M.sprite(a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11)
	local lg = love.graphics

	if not s1 then
		s1 = lg.newShader("    extern vec3 soulTint;\n    vec4 effect(vec4 color, Image tex, vec2 uv, vec2 screen) {\n      vec4 p=Texel(tex,uv);\n      float light=dot(p.rgb,vec3(.299,.587,.114));\n      return vec4(soulTint*(.65+.35*light),p.a*color.a);\n    }\n  ")
	end

	lg.push("all")
	lg.setShader(s1)
	s1:send("soulTint", s2[a9 or "A"] or s2.A)
	lg.setColor(1, 1, 1, M.alpha(a7, a8))
	lg.draw(a1, a2, a3, a4, 0, a5, a6, a10 or 0, a11 or 0)
	lg.pop()
end

function M.link(a1, a2, a3, a4, a5, a6, a7)
	local lg = love.graphics
	local v1 = s2[a7 or "A"] or s2.A

	lg.push("all")
	lg.setShader()
	lg.setColor(v1[1], v1[2], v1[3], M.alpha(a5, a6) * 0.35)

	local v2 = math.max(1, math.floor(math.sqrt((a3 - a1)^2 + (a4 - a2)^2) / 5))

	for i = 1, v2 do
		local v3 = i / (v2 + 1)

		lg.rectangle("fill", math.floor((a1 + (a3 - a1) * v3) / 2) * 2, math.floor((a2 + (a4 - a2) * v3) / 2) * 2, 2, 2)
	end

	lg.pop()
end

M.STYLE = "soulfire"
M.NEW = {
	glass = true,
	wraith = true,
	soulfire = true,
	tether = true
}

local floor = math.floor
local max = math.max
local min = math.min
local sin = math.sin
local cos = math.cos
local pi = math.pi
local abs = math.abs
local sqrt = math.sqrt
local s3 = 0.55

local function fn1(a1)
	local function fn18(a2)
		return min(1, (tonumber(a1:sub(a2, a2 + 1), 16) + 0.25) / 255)
	end

	return {
		fn18(1),
		fn18(3),
		fn18(5)
	}
end

local function fn2(a1)
	return max(0, min(1, a1))
end

local function fn3(a1)
	a1 = fn2(a1)

	return a1 * a1 * (3 - 2 * a1)
end

local function fn4(a1)
	a1 = fn2(a1)

	return 1 - (1 - a1) * (1 - a1)
end

local function fn5(a1)
	local sinA = sin(a1 * 12.9898 + 4.1414) * 43758.5453

	return sinA - floor(sinA)
end

local function fn6(core, a1)
	love.graphics.setColor(core[1], core[2], core[3], min(1, max(0, a1 or 1)))
end

local s4 = {
	wraith = {
		a = 0.55,
		core = fn1("8FE8E4"),
		rim = fn1("E4FFFC"),
		deep = fn1("2E8C97"),
		dark = fn1("2E8C97"),
		light = fn1("E4FFFC")
	},
	tether = {
		a = 0.8,
		core = fn1("3A2350"),
		rim = fn1("B07CFF"),
		deep = fn1("6B3FA0"),
		hot = fn1("F2E2FF"),
		dark = fn1("2A1840"),
		light = fn1("C9A6FF")
	},
	glass = {
		a = 0.6,
		core = fn1("CFEFFF"),
		rim = fn1("FFFFFF"),
		deep = fn1("6FA8D8"),
		dark = fn1("6FA8D8"),
		light = fn1("F4FCFF")
	},
	soulfire = {
		a = 0.8,
		core = fn1("0F3A3A"),
		rim = fn1("3FE0B8"),
		deep = fn1("1C7F6E"),
		tip = fn1("CFFFF0"),
		dark = fn1("0A2A2A"),
		light = fn1("7FF2D6")
	}
}

M.PAL = s4

local function fn7(a1, bodyPose, a2, a3)
	shadow_step.rect(a1, bodyPose, a2, a3)
end

local s5

local function fn8(a1, bodyPose, a2, a3, a4)
	local image = bodyPose.asset and bodyPose.asset.image

	if not image or a3 <= 0.02 then
		return
	end

	if s5 == nil then
		local ok, res = pcall(love.graphics.newShader, "      extern vec3 dark;\n      extern vec3 light;\n      extern number cutV;\n      vec4 effect(vec4 color, Image tex, vec2 uv, vec2 sc) {\n        vec4 p = Texel(tex, uv);\n        if (uv.y > cutV) return vec4(0.0);\n        float l = dot(p.rgb, vec3(0.299, 0.587, 0.114));\n        return vec4(mix(dark, light, clamp(l * 1.35, 0.0, 1.0)), p.a * color.a);\n      }\n    ")

		s5 = ok and res or false
	end

	if not s5 then
		return
	end

	local qx, qy, qw, qh = bodyPose.quad:getViewport()
	local imgW, imgH = image:getDimensions()

	pcall(s5.send, s5, "dark", a2.dark)
	pcall(s5.send, s5, "light", a2.light)
	pcall(s5.send, s5, "cutV", a4 and (qy + a4 + 1) / imgH or 2)
	a1.setShader(s5)
	a1.setColor(1, 1, 1, min(1, a3))
	a1.draw(image, bodyPose.quad, bodyPose.x0, bodyPose.y0, 0, bodyPose.dx, bodyPose.dy)
	a1.setShader()
end

local function fn9(bodyPose, a1, a2)
	return bodyPose.x0 + (a1 + 0.5) * bodyPose.dx, bodyPose.y0 + (a2 + 0.5) * bodyPose.dy
end

local function fn10(bodyPose, a1, a2)
	return {
		asset = bodyPose.asset,
		quad = bodyPose.quad,
		x0 = bodyPose.x0 + a1,
		y0 = bodyPose.y0 + a2,
		dx = bodyPose.dx,
		dy = bodyPose.dy
	}
end

local function fn11(a1, a2)
	if not a1.hitAt then
		return 0
	end

	local v1 = a1.age - a1.hitAt

	return fn3(v1 / 0.06) * (1 - fn3((v1 - 0.06) / (a2 or 0.25)))
end

local function fn12(a1, a2, a3, a4, a5)
	a1.rectangle("fill", floor(a2 / a4 + 0.5) * a4 - a4 * 0.5, floor(a3 / a4 + 0.5) * a4 - a4 * 0.5, a4 * (a5 or 1), a4 * (a5 or 1))
end

local function fn13(a1, a2, bodyPose, a3, a4)
	local flash = a2.flash

	if not flash or not flash.t or not flash.dur or a4 <= 0.02 then
		return
	end

	local v1 = (1 - fn2(flash.t / flash.dur)) * min(s3, a2.flashMax or 0.6) * a4

	if v1 <= 0.01 then
		return
	end

	local color = flash.color or {
		1,
		1,
		1
	}

	a1.setColor(color[1], color[2], color[3], v1)

	for i, cell in ipairs(a3.cells) do
		fn7(a1, bodyPose, cell.c, cell.r)
	end
end

M.flashOver = fn13

local function fn14(a1, a2, bodyPose, a3, a4)
	local wraith = s4.wraith
	local v1 = abs(bodyPose.dx)
	local v2 = fn3(a2.remaining / 0.45)

	bodyPose = fn10(bodyPose, 0, floor(sin(a2.age * 2.2) * 1 + 0.5) * abs(bodyPose.dy) - (1 - v2) * 8 * abs(bodyPose.dy))

	local v3 = a3.bottom - a3.top + 1
	local v4 = a3.top + v3 * 0.62 * (v2 * 0.9 + 0.1)

	fn8(a1, bodyPose, wraith, wraith.a * a4, floor(v4))

	local v5 = reapers_dance.rings(a3)
	local v6 = fn11(a2)

	for i, item in ipairs(v5[1]) do
		if item.r <= v4 + 1 then
			fn6(wraith.rim, 0.88 * a4)
			fn7(a1, bodyPose, item.c, item.r)
		end
	end

	if v6 > 0.02 then
		for j, item2 in ipairs(v5[1]) do
			if item2.r <= v4 + 1 then
				fn6({
					1,
					1,
					1
				}, s3 * v6 * a4)
				fn7(a1, bodyPose, item2.c, item2.r)
			end
		end
	end

	local v7 = a3.right - a3.left + 1

	for k = 1, 4 do
		local v8 = a3.left + v7 * (k / 5)
		local v9 = floor((7 + 4 * fn5(k * 3.1)) * v2 + 0.5)

		for i2 = 1, v9 do
			local v10 = i2 / (v9 + 1)
			local v11 = floor(sin(a2.age * 2.4 + k * 1.9 + i2 * 0.5) * v10 * 1.6 + 0.5)
			local v12 = v10 < 0.45 and 1 or 0

			fn6(i2 < 3 and wraith.rim or i2 < v9 * 0.6 and wraith.core or wraith.deep, (1 - v10 * 0.7) * 0.9 * a4)

			for i3 = -v12, v12 do
				fn7(a1, bodyPose, v8 + v11 + i3, v4 + i2)
			end
		end
	end
end

local function fn15(a1, a2, bodyPose, a3, a4)
	local tether = s4.tether
	local v1 = abs(bodyPose.dx)
	local v2, v3 = fn9(bodyPose, (a3.left + a3.right) * 0.5, (a3.top + a3.bottom) * 0.5)

	fn8(a1, bodyPose, tether, tether.a * a4)

	local v4 = reapers_dance.rings(a3)

	for i, item in ipairs(v4[1]) do
		fn6(tether.rim, 0.9 * a4)
		fn7(a1, bodyPose, item.c, item.r)
	end

	local bx = a2.bx
	local by = a2.by
	local v5 = bx - v2
	local v6 = by - v3
	local dist = sqrt(v5 * v5 + v6 * v6)

	if dist > v1 * 2 then
		local v7 = -v6 / dist
		local v8 = v5 / dist
		local v9 = floor(dist / v1 * 1.4)

		local function fn18(a5)
			local sinA = sin(a5 * pi * 3 - a2.age * 3) * sin(a5 * pi) * 3 * v1

			return v2 + v5 * a5 + v7 * sinA, v3 + v6 * a5 + v8 * sinA
		end

		for j = 0, v9 do
			local v10, v11 = fn18(j / v9)

			fn6(tether.deep, 0.85 * a4)
			fn12(a1, v10, v11 + v1, v1)
			fn6(tether.rim, 0.9 * a4)
			fn12(a1, v10, v11, v1)
		end

		for k = 1, 2 do
			local v12 = (a2.age * 0.7 + k * 0.5) % 1
			local v13, v14 = fn18(v12)

			fn6(tether.hot, 0.8 * a4 * sin(v12 * pi))
			fn12(a1, v13, v14, v1)
		end

		if a2.hitAt and a2.age - a2.hitAt < 0.25 then
			local v15 = fn4((a2.age - a2.hitAt) / 0.25)
			local v16, v17 = fn18(v15)

			fn6(tether.hot, a4)
			fn12(a1, v16 - v1, v17 - v1, v1, 2)
			fn6({
				1,
				1,
				1
			}, s3 * a4)
			fn12(a1, v16, v17, v1)
		end
	end

	local v18 = 1.2 + 0.5 * sin(a2.age * 2.5)

	for i2 = -2, 2 do
		for i3 = -2, 2 do
			local dist2 = sqrt(i2 * i2 + i3 * i3)

			if dist2 <= v18 + 0.5 then
				fn6(dist2 <= v18 - 0.6 and tether.hot or tether.rim, a4)
				fn12(a1, v2 + i2 * v1, v3 + i3 * v1, v1)
			end
		end
	end

	local bodyPose2 = a2.bodyPose
	local v19 = bodyPose2 and shadow_step.mask(bodyPose2)

	if v19 and a2.hitAt then
		local v20 = a2.age - a2.hitAt - 0.25
		local v21 = fn3(v20 / 0.05) * (1 - fn3((v20 - 0.05) / 0.25))

		if v21 > 0.02 then
			fn6(tether.rim, 0.9 * v21 * a4)

			for i4, ring in ipairs(reapers_dance.rings(v19)[1]) do
				fn7(a1, bodyPose2, ring.c, ring.r)
			end
		end
	end
end

local function fn16(a1, a2, bodyPose, a3, a4, a5, a6)
	local glass = s4.glass
	local v1 = abs(bodyPose.dx)
	local v2 = (a3.left + a3.right) * 0.5
	local v3 = (a3.top + a3.bottom) * 0.5
	local v4 = a3.right - a3.left + 1
	local v5 = a3.bottom - a3.top + 1
	local v6 = a2.age * 9 % (v4 + v5 + 24) - 12

	local function fn18(a7, a8)
		return shadow_step.opaque(a3, a7, a8)
	end

	local v7 = a5 >= 1 and a6 <= 0

	if v7 then
		fn8(a1, bodyPose, glass, glass.a * a4)
	end

	for i, cell in ipairs(a3.cells) do
		local v8 = not fn18(cell.c - 1, cell.r) or not fn18(cell.c + 1, cell.r) or not fn18(cell.c, cell.r - 1) or not fn18(cell.c, cell.r + 1)
		local v9 = cell.c - a3.left + (cell.r - a3.top) * 0.6 - v6
		local core = glass.core
		local v10 = 0.45

		if v8 then
			core, v10 = glass.deep, 0.75
		end

		if v9 >= 0 and v9 < 2.5 and not v8 then
			core, v10 = glass.rim, 0.6
		end

		if v7 then
			v10 = v9 >= 0 and v9 < 2.5 and not v8 and 0.5 or v8 and 0.55 or 0
		end

		local v11 = 0
		local v12 = 0

		if a5 < 1 then
			local v13 = (1 - a5) * (0.6 + 0.4 * fn5(i))

			v11, v12 = (a2.bx - a2.cx) * v13 + (fn5(i * 3.3) - 0.5) * 16 * v13, (fn5(i * 5.1) - 0.5) * 20 * v13
		end

		if a6 > 0 then
			if i % 2 ~= 0 then
				v10 = 0
			else
				local v14 = cell.c - v2
				local v15 = cell.r - v3

				v11 = v14 * v1 * 2.5 * fn4(a6) + (fn5(i) - 0.5) * 10 * a6
				v12 = v15 * v1 * 1.5 * fn4(a6) + 40 * a6 * a6
				v10 = v10 * (1 - fn3((a6 - 0.4) / 0.6))
			end
		end

		if v10 > 0 then
			fn6(core, v10 * a4)
			a1.rectangle("fill", bodyPose.x0 + cell.c * bodyPose.dx + (bodyPose.dx < 0 and bodyPose.dx or 0) + v11, bodyPose.y0 + cell.r * bodyPose.dy + v12, abs(bodyPose.dx), bodyPose.dy)
		end
	end

	if a6 > 0 then
		return
	end

	local v16 = reapers_dance.rings(a3)

	for j, item in ipairs(v16[1]) do
		fn6(glass.rim, 0.65 * a4 * a5)
		fn7(a1, bodyPose, item.c, item.r)
	end

	local v17 = min(5, a2.hits or 0)

	for k = 1, v17 do
		local v18 = floor(a3.left + v4 * (0.25 + 0.5 * fn5(k * 7.7)))
		local v19 = floor(a3.top + v5 * (0.2 + 0.5 * fn5(k * 3.9)))
		local v20 = fn5(k * 1.3) < 0.5 and -1 or 1

		for i2 = 1, 7 do
			if fn18(v18, v19) then
				fn6(glass.rim, 0.85 * a4)
				fn7(a1, bodyPose, v18, v19)
			end

			v19 = v19 + 1

			if fn5(k * 11 + i2) < 0.5 then
				v18 = v18 + v20
			end
		end
	end

	local v21 = a2.hitAt and a2.age - a2.hitAt or 9

	if v21 < 0.35 then
		local v22, v23 = fn9(bodyPose, v2, v3)

		for i3 = 1, 3 do
			local v24 = v21 / 0.35

			fn6(glass.rim, (1 - v24) * a4)
			fn12(a1, v22 + (fn5(i3 + (a2.hits or 0)) - 0.5) * 24 * v24, v23 - 10 * v24 + 20 * v24 * v24, v1)
		end
	end
end

local function fn17(a1, a2, bodyPose, a3, a4)
	local soulfire = s4.soulfire
	local v1 = abs(bodyPose.dx)
	local v2 = fn3(a2.remaining / 0.45)
	local v3 = fn11(a2, 0.35)

	fn8(a1, bodyPose, soulfire, soulfire.a * a4)

	local v4 = reapers_dance.rings(a3)

	for i, item in ipairs(v4[1]) do
		fn6(soulfire.rim, 0.9 * a4)
		fn7(a1, bodyPose, item.c, item.r)
	end

	for j, item2 in ipairs(v4[1]) do
		if item2.top and item2.c % 2 == 0 then
			local v5 = floor((2 + 2 * sin(a2.age * 2.3 + item2.c * 0.9)) * (1 + 1.2 * v3) * v2 + 0.5)

			for k = 1, v5 do
				fn6(k == v5 and soulfire.tip or k > v5 * 0.5 and soulfire.rim or soulfire.deep, a4)
				fn7(a1, bodyPose, item2.c, item2.r - k)
			end
		end
	end

	local v6, v7 = fn9(bodyPose, (a3.left + a3.right) * 0.5, a3.top)

	for i2 = 1, 4 do
		local v8 = (a2.age * 0.8 + fn5(i2 * 2.7)) % 1

		fn6(v8 < 0.5 and soulfire.tip or soulfire.rim, a4 * sin(v8 * pi) * v2)
		fn12(a1, v6 + (fn5(i2 * 4.1) - 0.5) * (a3.right - a3.left) * v1 + sin(a2.age * 2 + i2) * 2, v7 - v8 * 26, v1)
	end

	fn13(a1, a2, bodyPose, a3, a4)
end

function M.render(self, a1, a2)
	local v1 = 0
	local shake = a1.shake

	if shake and shake.t and shake.dur then
		local v2 = fn2(shake.t / shake.dur)
		local v3 = floor((shake.amp or 2) * (1 - v2) + 0.5)

		if v3 > 0 then
			v1 = v3 * (floor(shake.t * 60) % 2 == 0 and -1 or 1)
		end
	end

	local bodyPose = {
		asset = a1.asset,
		quad = a1.quad,
		x0 = a1.x + v1,
		y0 = a1.y,
		dx = a1.sx,
		dy = a1.sy
	}
	local v4 = shadow_step.mask(bodyPose)

	if not v4 then
		return
	end

	local v5 = fn3(a1.age / 0.2)
	local v6 = fn3(a1.remaining / 0.35)
	local v7 = fn4(a1.age / 0.3)

	self.push("all")
	self.setShader()
	self.setBlendMode("alpha")

	if a2 == "glass" then
		fn16(self, a1, bodyPose, v4, v5, v7, a1.remaining < 0.45 and 1 - a1.remaining / 0.45 or 0)
	elseif a2 == "tether" then
		local v8 = 1 - fn3(a1.remaining / 0.4)
		local v9 = max(1 - v7, v8)

		fn15(self, a1, fn10(bodyPose, (a1.bx - a1.cx) * v9, (a1.by - a1.cy) * v9), v4, v5 * v6)
	elseif a2 == "soulfire" then
		if a1.age < 0.35 then
			local v10 = abs(bodyPose.dx)
			local v11 = a1.age / 0.35

			for i = 1, 6 do
				local v12 = -pi / 2 + (i - 3.5) * 0.3

				fn6(s4.soulfire.rim, 1 - v11)
				fn12(self, a1.bx + cos(v12) * 30 * fn4(v11), a1.by + sin(v12) * 26 * fn4(v11), v10)
			end
		end

		fn17(self, a1, fn10(bodyPose, (a1.bx - a1.cx) * (1 - v7), 0), v4, v5 * (0.35 + 0.65 * v6))
	else
		if a1.age < 0.3 then
			for j = 1, 2 do
				local v13 = 1 - v7 + j * 0.25 * (1 - v7)

				fn6(s4.wraith.rim, 0.35 * (1 - v7))

				for k, ring in ipairs(reapers_dance.rings(v4)[1]) do
					fn7(self, fn10(bodyPose, (a1.bx - a1.cx) * v13, 0), ring.c, ring.r)
				end
			end
		end

		fn14(self, a1, fn10(bodyPose, (a1.bx - a1.cx) * (1 - v7), 0), v4, v5 * v6)
	end

	self.pop()
end

function M.draw(self, unit, a1)
	if not require("src.game.combat").soul_split.living(unit) then
		return
	end

	local skin = self.assets and self.assets.units and self.assets.units[unit.skin]

	if not skin or not skin.image or not skin.quads then
		return
	end

	local v1 = (skin.quads.idle or skin.quads.walk or {})[1]

	if not v1 then
		return
	end

	local soulBody = unit._soulBody
	local spritePoint = require("src.game.projectiles").spellblade_vortex.spritePoint
	local v2, v3 = spritePoint(self, unit, skin, 0, 0, true, true)
	local v4 = spritePoint(self, unit, skin, 1, 0, true, true)
	local v5, v6 = spritePoint(self, unit, skin, 0, 1, true, true)
	local v7, v8 = require("src.game.projectiles").spellblade_vortex.targetPoint(self, unit, "idle", 1)
	local v9, v10 = require("src.game.projectiles").spellblade_vortex.targetPoint(self, soulBody, "idle", 1)

	if M.NEW[M.STYLE] then
		M.render(love.graphics, {
			asset = skin,
			quad = v1,
			x = v2,
			y = v3,
			sx = v4 - v2,
			sy = v6 - v3,
			cx = v7,
			cy = v8,
			bx = v9,
			by = v10,
			bodyPose = require("src.game.unit_abilities").rupturing_descent.enemyPose(self, soulBody),
			age = unit._soulAge,
			remaining = unit._soulRemaining,
			hitAt = rawget(unit, "_soulHitAt"),
			hits = rawget(unit, "_soulHits"),
			flash = rawget(unit, "_soulFlash"),
			shake = rawget(unit, "_soulShake"),
			flashMax = self.ui and self.ui.battle and self.ui.battle.hitFlashMaxAlpha
		}, M.STYLE)

		return
	end

	M.link(v7, v8, v9, v10, unit._soulAge, unit._soulRemaining)
	M.sprite(skin.image, v1, v2, v3, v4 - v2, v6 - v3, unit._soulAge, unit._soulRemaining)
end

return M
