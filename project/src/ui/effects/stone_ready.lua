-- Submodule: src.ui.effects.stone_ready

local M = {}

local function fn1(a1, a2, a3)
	return {
		(a1 + 0.25) / 255,
		(a2 + 0.25) / 255,
		(a3 + 0.25) / 255
	}
end

M.INK = fn1(62, 53, 70)
M.SHEEN = {
	top = fn1(255, 207, 58),
	deep = fn1(154, 68, 16),
	band = fn1(255, 241, 184)
}
M.MEDAL = {
	{
		top = fn1(255, 207, 58),
		deep = fn1(208, 112, 28),
		band = fn1(255, 241, 184)
	},
	{
		top = fn1(241, 246, 252),
		deep = fn1(126, 134, 152),
		band = fn1(248, 251, 255)
	},
	{
		top = fn1(240, 190, 140),
		deep = fn1(160, 90, 50),
		band = fn1(255, 226, 192)
	}
}
M.CROWN_INK = fn1(102, 89, 105)
M.CROWN_SPAN, M.CROWN_TOL = {
	0.25,
	0.7083333333333334
}, 0.04

local s1

local function fn2()
	if s1 ~= nil then
		return s1 or nil
	end

	local ok, res = pcall(love.graphics.newShader, "    extern number u_band;\n    extern vec2 u_span;\n    extern number u_tol;\n    extern vec3 u_ink;\n    extern vec3 u_gold;\n    extern vec3 u_deep;\n    extern vec3 u_cream;\n    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n      vec4 p = Texel(tex, tc);\n      if (p.a < 0.5 || distance(p.rgb, u_ink) > u_tol) discard;\n      vec3 base = mix(u_gold, u_deep, smoothstep(u_span.x, u_span.y, tc.y));\n      float band = 1.0 - smoothstep(0.04, 0.14, abs(tc.x * 0.8 + tc.y - u_band));\n      return vec4(mix(base, u_cream, band * 0.6), 1.0) * color;\n    }\n  ")

	s1 = ok and res or false

	return s1 or nil
end

function M.draw(a1, a2, a3, a4, a5, a6, a7)
	local v1 = fn2()

	if not v1 or not a1 then
		return
	end

	a7 = a7 or {}

	local v2 = a5 % 2.4
	local pal = a7.pal or M.SHEEN
	local lg = love.graphics

	lg.push("all")
	v1:send("u_band", v2 < 0.7 and -0.25 + 2.3 * v2 / 0.7 or -9)
	v1:send("u_span", a7.span or {
		0.15,
		0.85
	})
	v1:send("u_tol", a7.tol or 0.06)
	v1:send("u_ink", a7.ink or M.INK)
	v1:send("u_gold", pal.top)
	v1:send("u_deep", pal.deep)
	v1:send("u_cream", pal.band)
	lg.setShader(v1)
	lg.setColor(1, 1, 1, a6 or 1)
	lg.draw(a1, a2, a3, 0, a4 or 1, a4 or 1, a7.ox or 0, a7.oy or 0)
	lg.pop()
end

function M.drawMedal(a1, a2, a3, a4, a5, a6, a7, a8, a9)
	local MEDAL = M.MEDAL[tonumber(a7) or 0]

	if not a1 or not MEDAL then
		return false
	end

	M.draw(a1, a2, a3, a4, a8, a9, {
		ink = M.CROWN_INK,
		pal = MEDAL,
		span = M.CROWN_SPAN,
		tol = M.CROWN_TOL,
		ox = a5,
		oy = a6
	})

	return true
end

return M
