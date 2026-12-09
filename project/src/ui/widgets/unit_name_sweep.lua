-- Submodule: src.ui.widgets.unit_name_sweep

local M = {}
local s1
local proxy = setmetatable({}, {
	__mode = "k"
})

local function fn1()
	if s1 ~= nil then
		return s1 or nil
	end

	local ok, res = pcall(love.graphics.newShader, "    extern number u_time;\n    extern number u_cycle;\n    extern number u_alpha;\n    extern number u_width;\n    extern vec3 u_tint;\n\n    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n      float mask = Texel(tex, tc).a;\n      if (mask <= 0.001) return vec4(0.0);\n      float width = max(0.001, u_width);\n      float diagonal = tc.x + tc.y * 0.35;\n      float center = fract(u_time / max(0.001, u_cycle)) * (1.35 + 2.0 * width) - width;\n      float distanceToBand = abs(diagonal - center);\n      float band = 1.0 - smoothstep(width * 0.15, width, distanceToBand);\n      return vec4(u_tint, mask * color.a * clamp(u_alpha, 0.0, 1.0) * band * band);\n    }\n  ")

	s1 = ok and res or false

	return s1 or nil
end

local function fn2(a1, a2)
	local v1 = proxy[a1]

	if not v1 then
		v1 = {}
		proxy[a1] = v1
	end

	if v1[a2] then
		return v1[a2]
	end

	local v2 = math.max(1, math.ceil(a1:getWidth(a2)) + 2)
	local v3 = math.max(1, math.ceil(a1:getHeight()) + 2)
	local ok, res = pcall(love.graphics.newCanvas, v2, v3, {
		dpiscale = 1
	})

	if not ok or not res then
		return nil
	end

	res:setFilter("nearest", "nearest")
	love.graphics.push("all")
	love.graphics.origin()
	love.graphics.setCanvas(res)
	love.graphics.clear(0, 0, 0, 0)
	love.graphics.setScissor()
	love.graphics.setStencilTest()
	love.graphics.setShader()
	love.graphics.setBlendMode("alpha", "alphamultiply")
	love.graphics.setColor(1, 1, 1, 1)
	love.graphics.setFont(a1)
	love.graphics.print(a2, 0, 0)
	love.graphics.pop()

	v1[a2] = res

	return res
end

function M.draw(a1, a2, a3, a4, a5, a6, a7, a8, a9)
	if a6 ~= "legendary" and a6 ~= "prism" then
		return false
	end

	a1 = tostring(a1 or "")

	if a1 == "" or (a7 or 1) <= 0 then
		return false
	end

	a8 = a8 or love.graphics.getFont()

	if not a8 then
		return false
	end

	local v1 = fn1()

	if not v1 then
		return false
	end

	local v2 = fn2(a8, a1)

	if not v2 then
		return false
	end

	love.graphics.push("all")
	love.graphics.setShader(v1)
	love.graphics.setBlendMode("alpha", "alphamultiply")
	love.graphics.setColor(1, 1, 1, 1)
	v1:send("u_time", a9 or love.timer and love.timer.getTime and love.timer.getTime() or 0)
	v1:send("u_cycle", a6 == "prism" and 3.6 or 4.4)
	v1:send("u_alpha", (a6 == "prism" and 0.11 or 0.18) * (a7 or 1))
	v1:send("u_width", 0.18)
	v1:send("u_tint", a6 == "prism" and {
		0.94,
		0.93,
		1
	} or {
		1,
		0.91,
		0.67
	})
	love.graphics.draw(v2, a2, a3, 0, a4 or 1, a5 or a4 or 1)
	love.graphics.pop()

	return true
end

return M
