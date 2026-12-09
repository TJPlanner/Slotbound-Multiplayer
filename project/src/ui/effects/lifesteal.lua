-- Submodule: src.ui.effects.lifesteal

local M = {
	style = "motes_surge"
}

local function fn1(a1, a2, a3)
	return {
		(a1 + 0.25) / 255,
		(a2 + 0.25) / 255,
		(a3 + 0.25) / 255
	}
end

local s1 = {
	1,
	1,
	1
}
local s2 = {
	glow = fn1(232, 32, 64),
	mid = fn1(255, 92, 112),
	core = fn1(255, 220, 226),
	rim = fn1(255, 60, 84),
	deep = fn1(156, 16, 48)
}

M.C = s2

local function fn2(a1)
	return a1 < 0 and 0 or a1 > 1 and 1 or a1
end

local function fn3(a1, a2)
	return fn2(a1)^(a2 or 2.2)
end

local function fn4(a1)
	a1 = 1 - fn2(a1)

	return 1 - a1 * a1
end

local function fn5(a1)
	a1 = fn2(a1)

	return a1 * a1 * (3 - 2 * a1)
end

local function fn6(a1, a2, a3, a4)
	love.graphics.setColor(a3[1], a3[2], a3[3], a4 or 1)
	love.graphics.rectangle("fill", math.floor(a1 * 0.5) * 2, math.floor(a2 * 0.5) * 2, 2, 2)
end

local function fn7(x2, a1)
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
		fn6(x2 - 1 + item[1] * 2, a1 - 1 + item[2] * 2, s2.mid)
	end

	for j, item2 in ipairs({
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
		fn6(x2 - 1 + item2[1] * 2, a1 - 1 + item2[2] * 2, s2.core)
	end

	fn6(x2 - 1, a1 - 1, s1)
end

local s3 = {}

local function fn8(a1, fn)
	if s3[a1] == nil then
		local ok, res = pcall(function()
			local imgData = love.image.newImageData(64, 64)

			imgData:mapPixel(function(a2, a3)
				local v1 = (a2 + 0.5) / 32 - 1
				local v2 = (a3 + 0.5) / 32 - 1

				return 1, 1, 1, math.max(0, math.min(1, fn(math.sqrt(v1 * v1 + v2 * v2))))
			end)

			local img = love.graphics.newImage(imgData)

			img:setFilter("linear", "linear")

			return img
		end)

		s3[a1] = ok and res or false
	end

	return s3[a1] or nil
end

local function fn9(x2, a1, a2, a3, a4)
	local v1 = fn8("glow", function(a5)
		return math.exp(-a5 * a5 * 3.2) - 0.04
	end)

	if not v1 or a4 <= 0 or a2 <= 0 then
		return
	end

	love.graphics.setBlendMode("add", "alphamultiply")
	love.graphics.setColor(a3[1], a3[2], a3[3], math.min(1, a4))
	love.graphics.draw(v1, x2, a1, 0, a2 / 32, a2 / 32, 32, 32)
	love.graphics.setBlendMode("alpha", "alphamultiply")
end

local function fn10(a1, a2, a3, a4, a5)
	local v1 = fn8("ring", function(a6)
		return math.exp(-((a6 - 0.8) / 0.09)^2)
	end)

	if not v1 or a5 <= 0 or a3 <= 0 then
		return
	end

	love.graphics.setBlendMode("add", "alphamultiply")
	love.graphics.setColor(a4[1], a4[2], a4[3], math.min(1, a5))
	love.graphics.draw(v1, a1, a2, 0, a3 / 25.6, a3 / 25.6, 32, 32)
	love.graphics.setBlendMode("alpha", "alphamultiply")
end

local function fn11(a1, a2, a3, y2, a4, a5)
	local v1 = (a1 + a3) * 0.5
	local v2 = math.min(a2, y2) - a4
	local v3 = 1 - a5

	return v3 * v3 * a1 + 2 * v3 * a5 * v1 + a5 * a5 * a3, v3 * v3 * a2 + 2 * v3 * a5 * v2 + a5 * a5 * y2
end

local function fn12(a1, a2, unit, a3, a4)
	return fn11(a1, a2, unit.x2, unit.y2, a3, a4)
end

local function fn13(a1, a2, a3)
	if a3 < 0 or a3 >= 1 then
		return
	end

	local v1 = 4 + 12 * (1 - fn4(a3))

	for i, item in ipairs({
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
	}) do
		fn6(a1 - 1 + item[1] * v1, a2 - 1 + item[2] * v1, s2.core)
		fn6(a1 - 1 + item[1] * (v1 + 2), a2 - 1 + item[2] * (v1 + 2), s2.mid)
		fn6(a1 - 1 + item[1] * (v1 + 4), a2 - 1 + item[2] * (v1 + 4), s2.glow)
	end
end

local function fn14(unit, a1, a2)
	if a1 < 0 then
		return
	end

	local v1 = a2 or 1

	if a1 < 0.16 then
		fn9(unit.x2, unit.y2, 10 * v1 * (1 - a1 / 0.32), s2.glow, 0.7 * (1 - a1 / 0.16))
	end

	if a1 < 0.12 then
		fn10(unit.x2, unit.y2, (9 - 6 * fn4(a1 / 0.12)) * v1, s2.mid, 0.65 * (1 - a1 / 0.2))
	end
end

M.RISE, M.FADE = 0.04, 0.24

local function fn15(lifestealGlow)
	local v1 = lifestealGlow.t

	if v1 < M.RISE then
		return v1 / M.RISE
	end

	return 1 - fn5((v1 - M.RISE - (lifestealGlow.hold or 0)) / (lifestealGlow.fade or M.FADE))
end

function M.light(unit, a1, a2, a3, a4)
	if not unit or not unit.alive or not not unit.dying then
		return
	end

	a1, a2 = a1 or "rim", a2 or 0.06

	local lifestealGlow = unit._lifestealGlow

	if lifestealGlow and lifestealGlow.mode == "rim" and a1 == "rim" then
		if lifestealGlow.t < M.RISE + (lifestealGlow.hold or 0) then
			lifestealGlow.hold = math.max(lifestealGlow.hold or 0, lifestealGlow.t - M.RISE + a2)
		else
			lifestealGlow.t, lifestealGlow.hold = M.RISE * fn15(lifestealGlow), a2 + M.RISE * (1 - fn15(lifestealGlow))
		end

		lifestealGlow.fade = math.max(lifestealGlow.fade or M.FADE, a3 or M.FADE)
		lifestealGlow.profile = a4 or lifestealGlow.profile

		return
	end

	unit._lifestealGlow = {
		t = 0,
		mode = a1,
		hold = a2,
		fade = a3,
		profile = a4
	}
end

function M.glowDuration(lifestealGlow)
	return lifestealGlow.mode == "wave" and 0.42 or M.RISE + (lifestealGlow.hold or 0) + (lifestealGlow.fade or M.FADE)
end

function M.tick(self, dt)
	local lifestealGlow = self and self._lifestealGlow

	if not lifestealGlow then
		return
	end

	lifestealGlow.t = lifestealGlow.t + dt

	if lifestealGlow.t >= M.glowDuration(lifestealGlow) then
		self._lifestealGlow = nil
	end
end

local s4

local function fn16()
	if s4 == nil then
		local ok, res = pcall(love.graphics.newShader, "      vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n        float a = Texel(tex, tc).a * color.a;\n        return vec4(color.rgb * a, a);\n      }\n    ")

		s4 = ok and res or false
	end

	return s4 or nil
end

local s5 = {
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
local s6 = {
	{
		2,
		0
	},
	{
		-2,
		0
	},
	{
		0,
		2
	},
	{
		0,
		-2
	},
	{
		2,
		1
	},
	{
		-2,
		1
	},
	{
		2,
		-1
	},
	{
		-2,
		-1
	},
	{
		1,
		2
	},
	{
		-1,
		2
	},
	{
		1,
		-2
	},
	{
		-1,
		-2
	}
}
local s7
local proxy = setmetatable({}, {
	__mode = "k"
})

local function fn17(lg, img, a1, a2, a3, a4, a5, a6, a7, a8)
	if s7 == nil then
		local ok, res = pcall(lg.newShader, "      extern vec2 texelSize;\n      extern vec4 frameBounds;\n      extern vec4 rimColor;\n      extern vec4 haloColor;\n      float spriteAlpha(Image tex, vec2 p) {\n        if (p.x < frameBounds.x || p.y < frameBounds.y ||\n            p.x >= frameBounds.z || p.y >= frameBounds.w) return 0.0;\n        return Texel(tex, p).a;\n      }\n      vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n        float centre = spriteAlpha(tex, tc);\n        float inner = 0.0;\n        float outer = 0.0;\n        // Float offsets: the game renders through ANGLE (GLSL ES), which\n        // has no integer abs() -- an int abs() here failed to compile there\n        // and the outline silently fell back to the faint max-blended one.\n        for (int iy = -2; iy <= 2; iy++) {\n          for (int ix = -2; ix <= 2; ix++) {\n            float fx = float(ix);\n            float fy = float(iy);\n            if (abs(fx) + abs(fy) < 3.5) {\n              float sampleAlpha = spriteAlpha(tex, tc + vec2(fx, fy) * texelSize);\n              if (abs(fx) < 1.5 && abs(fy) < 1.5) inner = max(inner, sampleAlpha);\n              outer = max(outer, sampleAlpha);\n            }\n          }\n        }\n        float ia = max(0.0, inner - centre) * rimColor.a;\n        float oa = max(0.0, outer - max(inner, centre)) * haloColor.a;\n        float alpha = ia + oa * (1.0 - ia);\n        vec3 rgb = (rimColor.rgb * ia + haloColor.rgb * oa * (1.0 - ia)) / max(alpha, 0.00001);\n        return vec4(rgb, alpha);\n      }\n    ")

		s7 = ok and res or false
	end

	if not s7 then
		return false
	end

	local qx, qy, qw, qh = a1:getViewport()
	local imgW, imgH = img:getDimensions()
	local v1 = proxy[a1]

	if not v1 or v1.x ~= qx or v1.y ~= qy or v1.w ~= qw or v1.h ~= qh or v1.iw ~= imgW or v1.ih ~= imgH then
		v1 = {
			x = qx,
			y = qy,
			w = qw,
			h = qh,
			iw = imgW,
			ih = imgH,
			quad = lg.newQuad(qx - 2, qy - 2, qw + 4, qh + 4, imgW, imgH)
		}
		proxy[a1] = v1
	end

	local v2 = s7

	v2:send("texelSize", {
		1 / imgW,
		1 / imgH
	})
	v2:send("frameBounds", {
		qx / imgW,
		qy / imgH,
		(qx + qw) / imgW,
		(qy + qh) / imgH
	})
	v2:send("rimColor", {
		s2.glow[1],
		s2.glow[2],
		s2.glow[3],
		a8
	})
	v2:send("haloColor", {
		s2.deep[1],
		s2.deep[2],
		s2.deep[3],
		0.55 * a8
	})
	lg.setShader(v2)
	lg.setBlendMode("alpha", "alphamultiply")
	lg.setColor(1, 1, 1, 1)
	lg.draw(img, v1.quad, a2, a3, 0, a4 or 1, a5 or 1, (a6 or 0) + 2, (a7 or 0) + 2)

	return true
end

function M.drawBody(self, img, a1, a2, a3, a4, a5, a6, a7)
	local lifestealGlow = self and self._lifestealGlow

	if not lifestealGlow and (not self or not self._lifestealIntake) or not img or not a1 then
		return
	end

	local v1 = fn16()

	if not v1 then
		return
	end

	local lg = love.graphics
	local v2 = math.abs(a4 or 1)
	local v3 = math.abs(a5 or 1)

	local function fn26(a8, a9, a10, a11)
		if a11 <= 0.01 then
			return
		end

		lg.setColor(a10[1], a10[2], a10[3], math.min(1, a11))

		for k, item2 in ipairs(a8) do
			lg.draw(img, a1, a2 + item2[1] * a9 * v2, a3 + item2[2] * a9 * v3, 0, a4, a5, a6 or 0, a7 or 0)
		end
	end

	lg.push("all")

	local v4 = {
		image = img,
		quad = a1,
		x = a2,
		y = a3,
		sx = a4 or 1,
		sy = a5 or 1,
		ox = a6,
		oy = a7
	}

	for i in pairs(self._lifestealIntake or {}) do
		if i.look and i.t < i.dur then
			if i.look.intake then
				i.look.intake(i)
			end

			if i.look.behind then
				i.look.behind(i, v4)
			end
		end
	end

	if not lifestealGlow then
		lg.pop()

		return
	end

	if lifestealGlow.profile == "absorb" and lifestealGlow.mode ~= "wave" and fn17(lg, img, a1, a2, a3, a4, a5, a6, a7, fn15(lifestealGlow)) then
		lg.pop()

		return
	end

	lg.setShader(v1)
	lg.setBlendMode("lighten", "premultiplied")

	if lifestealGlow.mode == "wave" then
		for j, item in ipairs({
			0,
			0.17
		}) do
			local v5 = (lifestealGlow.t - item) / 0.22

			if v5 >= 0 and v5 < 1 then
				fn26(s5, 1 + math.floor(v5 * 3), s2.glow, 0.7 * (1 - v5))
			end
		end

		local v6 = fn2(lifestealGlow.t / 0.03) * (1 - fn5((lifestealGlow.t - 0.08) / 0.3))

		fn26(s6, 1, s2.deep, 0.45 * v6)
		fn26(s5, 1, s2.glow, 0.6 * v6)
	elseif lifestealGlow.profile == "absorb" then
		local v7 = fn15(lifestealGlow)

		lg.setBlendMode("alpha", "premultiplied")
		fn26(s6, 1, s2.deep, 0.55 * v7)
		fn26(s5, 1, s2.glow, v7)
	else
		local v8 = fn15(lifestealGlow)

		fn26(s6, 1, s2.deep, 0.35 * v8)
		fn26(s5, 1, s2.glow, 0.75 * v8)
	end

	lg.pop()
end

function M.drawOver(self, a1, a2, a3, a4, a5, a6, a7, a8)
	local lifestealIntake = self and self._lifestealIntake

	if not lifestealIntake or not a1 or not a2 then
		return
	end

	local v1 = {
		image = a1,
		quad = a2,
		x = a3,
		y = a4,
		sx = a5 or 1,
		sy = a6 or 1,
		ox = a7,
		oy = a8
	}

	love.graphics.push("all")

	for i in pairs(lifestealIntake) do
		if i.look and i.look.over and i.t < i.dur then
			i.look.over(i, v1)
		end
	end

	love.graphics.pop()
end

function M.pulseScale(fx)
	local v1 = fn2((fx.t or 0) / math.max(0.001, fx.dur or 0.16))

	if v1 < 0.34 then
		local v2 = fn5(v1 / 0.34)

		return 0.945 + 0.08100000000000007 * v2, 1.105 + -0.137 * v2
	elseif v1 < 0.68 then
		local v3 = fn5((v1 - 0.34) / 0.34)

		return 1.026 + -0.040000000000000036 * v3, 0.968 + 0.05600000000000005 * v3
	end

	local v4 = fn5((v1 - 0.68) / 0.32)

	return 0.986 + 0.014000000000000012 * v4, 1.024 + -0.02400000000000002 * v4
end

local s8 = {}

local function fn18(fx)
	local v1 = fx.x1 - fx.x2
	local v2 = fx.y1 - fx.y2
	local v3 = math.max(0.001, math.sqrt(v1 * v1 + v2 * v2))

	return fx.x2 + v1 / v3 * fx.entryRadius, fx.y2 + v2 / v3 * fx.entryRadius
end

s8.orb = {
	init = function(fx)
		local dist = math.max(1, fx.dist)

		fx.ux, fx.uy = (fx.x2 - fx.x1) / dist, (fx.y2 - fx.y1) / dist
		fx.tear = 0.08
		fx.lift = 6 + math.min(fx.dist * 0.12, 22)
		fx.arrive = fx.tear + fx.flight
		fx.intake = 0.2
		fx.entryRadius = math.min(9, fx.dist * 0.3)
		fx.beats = {
			fx.arrive + 0.06
		}
		fx.dur = fx.arrive + fx.intake
	end,
	draw = function(fx)
		local v1 = fx.t

		if v1 < 0 or v1 >= fx.dur then
			return
		end

		local v2 = fx.x1 + fx.ux * 8
		local v3 = fx.y1 + fx.uy * 8 - 2
		local v4, y2 = fn18(fx)

		if v1 < fx.tear then
			local v5 = v1 / fx.tear
			local x2 = fx.x1 + (v2 - fx.x1) * v5
			local v6 = fx.y1 + (v3 - fx.y1) * v5

			fn9(fx.x1, fx.y1, 8, s2.glow, 0.5)
			fn9(x2, v6, 6 + 3 * v5, s2.glow, 0.7)
			fn6(fx.x1 + (x2 - fx.x1) * 0.5 - 1, fx.y1 + (v6 - fx.y1) * 0.5 - 1, s2.mid)

			if v5 < 0.45 then
				fn6(x2 - 1, v6 - 1, s2.core)
			else
				fn7(x2, v6)
			end
		elseif v1 < fx.arrive then
			local function fn26(a1)
				return fn11(v2, v3, v4, y2, fx.lift, fn5((a1 - fx.tear) / fx.flight))
			end

			local v7 = v1 - fx.tear

			if v7 < 0.1 then
				fn10(fx.x1, fx.y1, 3 + 6 * fn4(v7 / 0.1), s2.mid, 0.5 * (1 - v7 / 0.1))
			end

			for i = 3, 1, -1 do
				local x3, v8 = fn26(math.max(fx.tear, v1 - 0.02 * i))

				fn9(x3, v8, 7 - i, s2.glow, 0.55 - 0.12 * i)
			end

			local x4, v9 = fn26(v1)

			fn9(x4, v9, 10, s2.glow, 0.8)
			fn7(x4, v9)
		end
	end,
	intake = function(fx)
		local v1 = fx.t

		if v1 < fx.arrive or v1 >= fx.dur then
			return
		end

		local v2, v3 = fn18(fx)
		local v4 = fn2((v1 - fx.arrive) / fx.intake)
		local v5 = fn5(v4)
		local x2 = v2 + (fx.x2 - v2) * v5
		local v6 = v3 + (fx.y2 - v3) * v5
		local v7 = 1 - v5

		fn9(fx.x2, fx.y2, 18, s2.glow, 0.75 * (1 - v4))
		fn9(x2, v6, 10 * v7, s2.glow, 0.8 * v7)

		local v8 = 1 - fn5(v4 / 0.65)
		local v9 = 1 - fn5(v4 / 0.38)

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
			fn6(x2 - 1 + item[1] * 2 * v7, v6 - 1 + item[2] * 2 * v7, s2.mid, v9)
		end

		for j, item2 in ipairs({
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
			fn6(x2 - 1 + item2[1] * 2 * v7, v6 - 1 + item2[2] * 2 * v7, s2.core, v8)
		end

		fn6(x2 - 1, v6 - 1, s2.mid, v7)
	end,
	beat = function(a1, a2, unit)
		M.light(unit, "rim", 0.1, 0.38, "absorb")
	end
}

local s9 = fn1(90, 16, 36)

local function fn19(a1)
	local qx, qy, qw, qh = a1.quad:getViewport()
	local v1 = a1.x - (a1.ox or 0) * a1.sx
	local v2 = a1.x + (qw - (a1.ox or 0)) * a1.sx
	local v3 = a1.y - (a1.oy or 0) * a1.sy
	local v4 = a1.y + (qh - (a1.oy or 0)) * a1.sy

	return math.min(v1, v2), math.min(v3, v4), math.max(v1, v2), math.max(v3, v4)
end

local function fn20(a1, a2, a3, a4, a5, a6)
	local v1 = fn8("glow", function(a7)
		return math.exp(-a7 * a7 * 3.2) - 0.04
	end)

	if not v1 or a6 <= 0 or a3 <= 0 or a4 <= 0 then
		return
	end

	love.graphics.setBlendMode("alpha", "alphamultiply")
	love.graphics.setColor(a5[1], a5[2], a5[3], math.min(1, a6))
	love.graphics.draw(v1, a1, a2, 0, a3 / 32, a4 / 32, 32, 32)
end

local function fn21(a1, a2, a3, a4, a5)
	fn20(a1, a2, 6, 6, s2.glow, 0.45 * (a5 or 1))
	fn6(a1 - 3, a2 - 1, a3, a5)
	fn6(a1 + 1, a2 - 1, a3, a5)
	fn6(a1 - 1, a2 - 3, a3, a5)
	fn6(a1 - 1, a2 + 1, a3, a5)
	fn6(a1 - 1, a2 - 1, a4, a5)
end

local function fn22(a1, a2)
	local sinA = math.sin((a1.seed or 1) * 12.9898 + a2 * 78.233) * 43758.5453

	return sinA - math.floor(sinA)
end

local s10 = {
	motes = {
		dur = 0.78,
		front = function(a1, a2)
			for i = 0, 4 do
				local v1 = a2 - i * 0.05

				if v1 >= 0 and v1 < 0.52 then
					local v2 = v1 / 0.52
					local v3 = a1.x2 + (i - 2) * 5 + (fn22(a1, i) - 0.5) * 4 + math.sin(v1 * 8 + i) * 2
					local v4 = a1.y2 + 4 - fn22(a1, i + 7) * 12 - 38 * fn4(v2)

					if not (v2 < 0.7) then
						fn6(v3 - 1, v4 - 1, v2 < 0.85 and s2.glow or s2.deep)
					else
						fn21(v3, v4, v2 < 0.35 and s2.mid or s2.glow, v2 < 0.35 and s1 or s2.core)
					end
				end
			end
		end
	}
}
local s11

local function fn23()
	if s11 == nil then
		local ok, res = pcall(love.graphics.newShader, "      extern vec4 frameUV;\n      extern float rows;\n      extern float band;\n      extern float width;\n      vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n        float a = Texel(tex, tc).a;\n        float fy = (tc.y - frameUV.y) / frameUV.w;\n        float up = 1.0 - (floor(fy * rows) + 0.5) / rows;\n        float k = clamp(1.0 - abs(up - band) / width, 0.0, 1.0);\n        return vec4(color.rgb, a * k * k * color.a);\n      }\n    ")

		s11 = ok and res or false
	end

	return s11 or nil
end

local function fn24(a1, a2, a3, a4)
	local v1 = fn23()
	local v2 = a4

	if not v1 or v2 <= a2 then
		return
	end

	local qx, qy, qw, qh = a3.quad:getViewport()
	local imgW, imgH = a3.image:getDimensions()
	local lg = love.graphics

	v1:send("frameUV", {
		qx / imgW,
		qy / imgH,
		qw / imgW,
		qh / imgH
	})
	v1:send("rows", qh)
	v1:send("band", 0.08 + 0.92 * fn5(a2 / v2))
	lg.setShader(v1)
	lg.setBlendMode("alpha", "alphamultiply")
	v1:send("width", 0.2)
	lg.setColor(s2.glow[1], s2.glow[2], s2.glow[3], 0.7)
	lg.draw(a3.image, a3.quad, a3.x, a3.y, 0, a3.sx, a3.sy, a3.ox or 0, a3.oy or 0)
	v1:send("width", 0.06)
	lg.setColor(s2.core[1], s2.core[2], s2.core[3], 0.85)
	lg.draw(a3.image, a3.quad, a3.x, a3.y, 0, a3.sx, a3.sy, a3.ox or 0, a3.oy or 0)
	lg.setShader()
end

s10.surge = {
	dur = 0.5,
	over = function(a1, a2, a3)
		fn24(a1, a2, a3, 0.34)
	end,
	front = function(a1, a2)
		local v1 = a2 - 0.3

		if v1 < 0 or v1 >= 0.2 then
			return
		end

		local x2 = a1.x2
		local v2 = a1.y2 - 34

		fn9(x2, v2, 7, s2.glow, 0.6 * (1 - v1 / 0.2))

		if v1 < 0.1 then
			fn6(x2 - 3, v2 - 1, s2.mid)
			fn6(x2 + 1, v2 - 1, s2.mid)
			fn6(x2 - 1, v2 - 3, s2.mid)
			fn6(x2 - 1, v2 + 1, s2.mid)
		end

		fn6(x2 - 1, v2 - 1, v1 < 0.12 and s1 or s2.core)
	end
}
s10.pillar = {
	dur = 0.62,
	behind = function(a1, a2, a3)
		local v1, v2, v3, v4 = fn19(a3)
		local v5 = (v1 + v3) * 0.5
		local v6 = v4 - 2
		local v7 = a1.y2 - 52
		local v8 = fn4(a2 / 0.12)
		local v9 = 1 - fn2((a2 - 0.22) / 0.3)

		if v9 <= 0 then
			return
		end

		local v10 = (v6 - v7) * v8
		local v11 = (v6 - v7) * (1 - v9) * 0.8
		local v12 = v6 - v11 - (v10 - v11) * 0.5
		local v13 = math.max(1, (v10 - v11) * 0.5)

		fn20(v5, v12, 11, v13 * 1.1, s2.glow, 0.6 * v9)
		fn20(v5, v12, 6, v13, s2.mid, 0.5 * v9)

		local lg = love.graphics

		lg.setBlendMode("alpha", "alphamultiply")
		lg.setColor(s2.core[1], s2.core[2], s2.core[3], 0.85 * v9)
		lg.rectangle("fill", math.floor(v5 * 0.5) * 2 - 1, math.floor(v12 - v13 + 0.5), 2, math.max(0, math.floor(v13 * 2)))
	end,
	front = function(a1, a2)
		for i = 0, 2 do
			local v1 = a2 - 0.06 - i * 0.08

			if v1 >= 0 and v1 < 0.42 then
				local v2 = v1 / 0.42
				local v3 = a1.x2 + (i - 1) * 4
				local v4 = a1.y2 - 30 - 32 * fn4(v2)

				if not (v2 < 0.7) then
					fn6(v3 - 1, v4 - 1, s2.glow)
				else
					fn21(v3, v4, s2.mid, v2 < 0.35 and s1 or s2.core)
				end
			end
		end
	end
}
s10.cross = {
	dur = 0.6,
	front = function(a1, a2)
		for i = 0, 1 do
			local v1 = a2 - i * 0.1

			if v1 >= 0 and v1 < 0.46 then
				local v2 = v1 / 0.46
				local v3 = a1.x2 + (i == 0 and -4 or 6)
				local v4 = a1.y2 - 6 - (i == 0 and 0 or 6) - 30 * fn4(v2)

				if not (v2 < 0.82) then
					fn6(v3 - 1, v4 - 1, s2.glow)
				else
					local v5 = v2 < 0.6 and s2.glow or s2.deep

					for j, item in ipairs({
						{
							-2,
							0
						},
						{
							2,
							0
						},
						{
							0,
							-2
						},
						{
							0,
							2
						}
					}) do
						fn6(v3 - 1 + item[1] * 2, v4 - 1 + item[2] * 2, s9)
					end

					for k, item2 in ipairs({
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
						fn6(v3 - 1 + item2[1] * 2, v4 - 1 + item2[2] * 2, s9)
					end

					for i2, item3 in ipairs({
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
						fn6(v3 - 1 + item3[1] * 2, v4 - 1 + item3[2] * 2, v5)
					end

					fn6(v3 - 1, v4 - 1, v2 < 0.3 and s1 or s2.mid)
				end
			end
		end
	end
}
s10.motes_surge = {
	dur = 0.8,
	front = s10.motes.front,
	over = function(a1, a2, a3)
		fn24(a1, a2, a3, 0.62)
	end
}
M.REACT = s10

local function fn25(a1)
	local v1 = s10[a1]
	local orb = s8.orb

	return {
		react = a1,
		init = function(fx, rng)
			orb.init(fx, rng)

			fx.seed = math.floor((rng and rng() or math.random()) * 9973) + 1
			fx.reactAt = fx.arrive + 0.04
			fx.beats = {}
			fx.dur = math.max(fx.dur, fx.reactAt + v1.dur)
		end,
		draw = function(a2)
			orb.draw(a2)

			if v1.front and a2.t >= a2.reactAt then
				v1.front(a2, a2.t - a2.reactAt)
			end
		end,
		intake = function(a2)
			if a2.t < a2.arrive + a2.intake then
				orb.intake(a2)
			end
		end,
		behind = v1.behind and function(a2, a3)
			if a2.t >= a2.reactAt then
				v1.behind(a2, a2.t - a2.reactAt, a3)
			end
		end or nil,
		over = v1.over and function(a2, a3)
			if a2.t >= a2.reactAt then
				v1.over(a2, a2.t - a2.reactAt, a3)
			end
		end or nil
	}
end

s8.motes = fn25("motes")
s8.surge = fn25("surge")
s8.pillar = fn25("pillar")
s8.cross = fn25("cross")
s8.motes_surge = fn25("motes_surge")
s8.swirl = {
	init = function(unit, rng)
		unit.side = unit.x1 >= unit.x2 and 1 or -1
		unit.motes = {}

		local v1 = 0

		for i = 1, 4 do
			local v2 = math.rad(-90 + (i - 2.5) * 50 + (rng() - 0.5) * 16)
			local v3 = {
				orbit = 0.24,
				pop = 0.06,
				start = (i - 1) * 0.04,
				px = math.cos(v2) * 7,
				py = math.sin(v2) * 7,
				fly = unit.flight * (0.75 + 0.1 * rng()),
				lift = 6 + math.min(unit.dist * 0.1, 18) + rng() * 4
			}

			v3.arrive = v3.start + v3.pop + v3.fly + v3.orbit
			unit.motes[i] = v3
			v1 = math.max(v1, v3.arrive)
		end

		unit.beats = {
			unit.motes[1].arrive - unit.motes[1].orbit * 0.5
		}
		unit.dur = v1 + 0.16
	end,
	draw = function(unit)
		local v1 = unit.t
		local v2 = 16
		local v3 = 7

		for i, mote in ipairs(unit.motes) do
			local function fn26(a1)
				a1 = a1 - mote.start

				if a1 < mote.pop then
					local v12 = fn4(a1 / mote.pop)

					return unit.x1 + mote.px * v12, unit.y1 + mote.py * v12, true
				end

				a1 = a1 - mote.pop

				local v13 = unit.x2 + unit.side * v2
				local y2 = unit.y2

				if a1 < mote.fly then
					return fn11(unit.x1 + mote.px, unit.y1 + mote.py, v13, y2, mote.lift, fn3(a1 / mote.fly, 2))
				end

				local v14 = fn2((a1 - mote.fly) / mote.orbit)
				local v15 = (unit.side > 0 and 0 or math.pi) + unit.side * v14 * math.pi * 2
				local v16 = 1 - fn5(v14)
				local v17 = unit.x2 + math.cos(v15) * v2 * v16
				local v18 = unit.y2 + math.sin(v15) * v3 * v16

				return v17, v18, math.sin(v15) >= -0.2
			end

			local v4 = v1 - mote.start

			if v4 >= 0 and v4 < mote.arrive - mote.start then
				local v5 = {
					s2.mid,
					s2.glow
				}

				for j = 2, 1, -1 do
					local v6, v7, v8 = fn26(math.max(mote.start, v1 - 0.02 * j))

					if v8 then
						fn6(v6 - 1, v7 - 1, v5[j])
					end
				end

				local x2, v9, v10 = fn26(v1)

				fn9(x2, v9, 6, s2.glow, v10 and 0.6 or 0.3)

				if v10 then
					fn6(x2 - 1, v9 - 1, s2.core)
				end
			elseif v4 >= mote.arrive - mote.start then
				local v11 = v4 - (mote.arrive - mote.start)

				if v11 < 0.1 then
					fn9(unit.x2, unit.y2, 7, s2.glow, 0.5 * (1 - v11 / 0.1))
				end
			end
		end

		fn14(unit, v1 - (unit.dur - 0.16), 1)
	end,
	beat = function(a1, a2, unit)
		M.light(unit, "rim", 0.16)
	end
}
s8.stream = {
	init = function(fx, rng)
		fx.motes = {}
		fx.beats = {}

		local v1 = 0

		for i = 1, 8 do
			local v2 = {
				start = (i - 1) * 0.028,
				lift = 8 + math.min(fx.dist * 0.14, 22) + (rng() - 0.5) * 6,
				fly = fx.flight
			}

			v2.arrive = v2.start + v2.fly
			fx.motes[i] = v2
			fx.beats[i] = v2.arrive
			v1 = math.max(v1, v2.arrive)
		end

		fx.flowEnd = fx.motes[#fx.motes].start
		fx.dur = v1 + 0.18
	end,
	draw = function(unit)
		local v1 = unit.t

		if v1 < unit.flowEnd + 0.06 then
			local v2 = v1 / (unit.flowEnd + 0.06)

			fn9(unit.x1, unit.y1, 7 + 2 * math.sin(v2 * math.pi), s2.glow, 0.55 * (1 - v2 * 0.5))
			fn6(unit.x1 - 1, unit.y1 - 1, s2.mid)
		end

		for i, mote in ipairs(unit.motes) do
			local v3 = v1 - mote.start

			if v3 >= 0 and v3 < mote.fly then
				local v4 = fn3(v3 / mote.fly, 1.8)
				local x2, v5 = fn12(unit.x1, unit.y1, unit, mote.lift, v4)

				fn9(x2, v5, 5, s2.glow, 0.5)
				fn6(x2 - 1, v5 - 1, v4 > 0.6 and s2.core or s2.mid)
			elseif v3 >= mote.fly and v3 < mote.fly + 0.06 then
				fn9(unit.x2, unit.y2, 7, s2.glow, 0.45)
			end
		end

		fn14(unit, v1 - unit.motes[#unit.motes].arrive, 1)
	end,
	beat = function(a1, a2, unit)
		M.light(unit, "rim", 0.04)
	end
}
s8.beat = {
	init = function(fx)
		fx.gather = 0.07
		fx.zip = math.max(0.1, math.min(0.2, 0.08 + fx.dist / 1400))
		fx.lift = 4 + math.min(fx.dist * 0.06, 12)
		fx.arrive = fx.gather + fx.zip
		fx.beats = {
			fx.arrive
		}
		fx.dur = fx.arrive + 0.16
	end,
	draw = function(unit)
		local v1 = unit.t

		fn13(unit.x1, unit.y1, v1 / unit.gather)

		local v2 = v1 - unit.gather

		if v2 >= 0 and v2 < 0.07 then
			fn9(unit.x1, unit.y1, 8, s2.glow, 0.6 * (1 - v2 / 0.07))
		end

		local v3 = v2 / unit.zip

		if v2 >= 0 and v3 < 1.4 then
			local v4 = fn2(v3)^1.3
			local v5 = fn2(v3 - 0.4)^1.3

			if v5 < v4 then
				local x2, v6 = fn12(unit.x1, unit.y1, unit, unit.lift, v4)
				local v7, v8 = fn12(unit.x1, unit.y1, unit, unit.lift, v5)
				local v9 = math.max(2, math.ceil(math.sqrt((x2 - v7)^2 + (v6 - v8)^2) / 2))

				for i = 0, v9 do
					local v10 = i / v9
					local v11, v12 = fn12(unit.x1, unit.y1, unit, unit.lift, v5 + (v4 - v5) * v10)

					fn6(v11 - 1, v12 - 1, v10 > 0.7 and s2.mid or s2.glow)
				end

				if v3 < 1 then
					fn9(x2, v6, 7, s2.glow, 0.7)
					fn6(x2 - 1, v6 - 1, s1)
				end
			end
		end

		fn14(unit, v1 - unit.arrive, 0.9)
	end,
	beat = function(a1, a2, unit)
		M.light(unit, "wave")
	end
}
M.LOOKS = s8

function M.new(a1, a2, a3, a4, a5, a6, a7)
	local valType = type(a6) == "table" and a6 or s8[a6 or M.style] or s8[M.style]

	a7 = a7 or love and love.math and love.math.random or math.random

	local v1 = a3 - a1
	local v2 = a4 - a2
	local v3 = {
		type = "lifesteal",
		t = 0,
		x1 = a1,
		y1 = a2,
		x2 = a3,
		y2 = a4,
		look = valType,
		fired = {},
		receiver = a5,
		dist = math.sqrt(v1 * v1 + v2 * v2),
		receiverOffsetX = a5 and a5.x and a3 - a5.x or nil,
		receiverOffsetY = a5 and a5.y and a4 - a5.y or nil
	}

	v3.flight = math.max(0.2, math.min(0.46, 0.17 + v3.dist / 800))

	valType.init(v3, a7)

	return v3
end

function M.update(fx)
	local receiver = fx.receiver

	if receiver and receiver.x and receiver.y then
		fx.x2 = receiver.x + (fx.receiverOffsetX or 0)
		fx.y2 = receiver.y + (fx.receiverOffsetY or 0)
	end

	for i, beat in ipairs(fx.beats or {}) do
		if not fx.fired[i] and beat <= fx.t then
			fx.fired[i] = true

			if fx.look.beat then
				fx.look.beat(fx, i, receiver)
			end
		end
	end

	if receiver and fx.look.intake then
		local v1 = fx.t >= (fx.arrive or math.huge) and fx.t < fx.dur and receiver.alive and not receiver.dying
		local lifestealIntake = receiver._lifestealIntake

		if v1 and (not lifestealIntake or not lifestealIntake[fx]) then
			lifestealIntake = lifestealIntake or setmetatable({}, {
				__mode = "k"
			})
			lifestealIntake[fx], receiver._lifestealIntake = true, lifestealIntake
		elseif not v1 and lifestealIntake and lifestealIntake[fx] then
			lifestealIntake[fx] = nil

			if next(lifestealIntake) == nil then
				receiver._lifestealIntake = nil
			end
		end
	end
end

function M.draw(fx)
	if not fx.look then
		return
	end

	love.graphics.push("all")
	love.graphics.setShader()
	love.graphics.setBlendMode("alpha")
	fx.look.draw(fx)
	love.graphics.pop()
end

function M.warm()
	fn16()
	fn23()
end

return M
