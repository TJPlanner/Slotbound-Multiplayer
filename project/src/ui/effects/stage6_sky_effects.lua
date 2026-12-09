-- Submodule: src.ui.effects.stage6_sky_effects

local stage6_nebula = require("src.ui.effects.stage6_nebula")
local stage6_stars = require("src.ui.effects.stage6_stars")

local M = {}
local s1
local s2 = false

local function fn1()
	if s1 then
		return s1
	end

	if s2 then
		return nil
	end

	local ok, res = pcall(love.graphics.newShader, "    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n      if (Texel(tex, tc).a < 0.01) discard;\n      return vec4(1.0);\n    }\n  ")

	if ok and res then
		s1 = res

		return res
	end

	s2 = true

	return nil
end

local function fn2(a1, rect, a2)
	stage6_nebula.draw(a1, rect, a2)
	stage6_stars.draw(a1, rect, a2)
end

function M.draw(a1, rect, a2, img)
	if not rect or not img or not love or not love.graphics or not love.graphics.stencil or not love.graphics.setStencilTest then
		fn2(a1, rect, a2)

		return
	end

	local v1 = fn1()

	if not v1 then
		fn2(a1, rect, a2)

		return
	end

	local imgW, imgH = img:getDimensions()

	love.graphics.push("all")

	if pcall(love.graphics.stencil, function()
		love.graphics.setShader(v1)
		love.graphics.setColor(1, 1, 1, 1)
		love.graphics.draw(img, rect.x, rect.y, 0, rect.w / math.max(1, imgW), rect.h / math.max(1, imgH))
		love.graphics.setShader()
	end, "replace", 1) then
		love.graphics.setStencilTest("equal", 1)
	end

	fn2(a1, rect, a2)
	love.graphics.pop()
end

return M
