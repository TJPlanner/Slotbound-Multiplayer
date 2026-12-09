-- Submodule: src.ui.widgets.awakening_star

local M = {
	mask = {
		{
			0,
			0,
			0,
			1,
			0,
			0,
			0
		},
		{
			0,
			0,
			1,
			1,
			1,
			0,
			0
		},
		{
			1,
			1,
			1,
			1,
			1,
			1,
			1
		},
		{
			0,
			1,
			1,
			1,
			1,
			1,
			0
		},
		{
			0,
			0,
			1,
			1,
			1,
			0,
			0
		},
		{
			0,
			1,
			1,
			0,
			1,
			1,
			0
		},
		{
			0,
			1,
			0,
			0,
			0,
			1,
			0
		}
	}
}
local s1 = {
	{
		0.31,
		0.78,
		0.72
	},
	{
		0.26,
		0.75,
		0.71
	},
	{
		0.22,
		0.72,
		0.7
	},
	{
		0.2,
		0.69,
		0.68
	},
	{
		0.18,
		0.66,
		0.66
	},
	{
		0.17,
		0.63,
		0.64
	},
	{
		0.16,
		0.6,
		0.62
	}
}
local s2
local s3
local s4

local function fn1()
	if s2 then
		return
	end

	local imgData = love.image.newImageData(7, 7)

	for i, item in ipairs(M.mask) do
		for j, item2 in ipairs(item) do
			if item2 == 1 then
				local v1 = s1[i]

				imgData:setPixel(j - 1, i - 1, v1[1], v1[2], v1[3], 1)
			end
		end
	end

	s2 = love.graphics.newImage(imgData)

	s2:setFilter("nearest", "nearest")
	imgData:release()

	local imgData2 = love.image.newImageData(44, 44)

	for k = 0, 43 do
		for i2 = 0, 43 do
			local v2 = (i2 + 0.5) / 4 - 2
			local v3 = (k + 0.5) / 4 - 2
			local huge = math.huge

			for i3, item3 in ipairs(M.mask) do
				for i4, item4 in ipairs(item3) do
					if item4 == 1 then
						local v4 = math.max(i4 - 1 - v2, 0, v2 - i4)
						local v5 = math.max(i3 - 1 - v3, 0, v3 - i3)

						huge = math.min(huge, v4 * v4 + v5 * v5)
					end
				end
			end

			imgData2:setPixel(i2, k, 1, 1, 1, huge < 4 and math.exp(-huge / 0.72) or 0)
		end
	end

	s3 = love.graphics.newImage(imgData2)

	s3:setFilter("linear", "linear")
	imgData2:release()

	local ok, res = pcall(love.graphics.newShader, "    extern number u_center;\n    extern number u_lift;\n    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n      vec4 pixel = Texel(tex, tc);\n      float diagonal = tc.x + tc.y * 0.35;\n      float band = 1.0 - smoothstep(0.07, 0.32, abs(diagonal - u_center));\n      vec3 base = pixel.rgb + vec3(0.35, 0.60, 0.65) * u_lift;\n      vec3 sheen = mix(base, vec3(0.62, 0.98, 0.90), band * 0.78);\n      return vec4(sheen, pixel.a) * color;\n    }\n  ")

	s4 = ok and res or false
end

function M.draw(a1, a2, a3, a4, a5, a6, a7, a8)
	a3 = math.max(1, math.floor((tonumber(a3) or 1) + 0.5))
	a6 = math.max(0, math.min(1, tonumber(a6) or 1))

	local v1 = a4 and a6 or a6 * 0.22

	if v1 == 0 then
		return
	end

	local lg = love.graphics

	if a4 and a5 then
		fn1()

		local now = tonumber(a7) or love.timer and love.timer.getTime and love.timer.getTime() or 0
		local v2 = 0.5 + 0.5 * math.sin(now * 1.2)

		lg.push("all")
		lg.setShader()
		lg.setBlendMode("alpha", "alphamultiply")
		lg.setColor(0.1, 0.85, 0.75, v1 * (0.16 + v2 * 0.07))
		lg.draw(s3, a1 - 2 * a3, a2 - 2 * a3, 0, a3 / 4, a3 / 4)

		if s4 then
			lg.setShader(s4)
			s4:send("u_center", -0.3 + (now % 4.4 - 0.65) / 1.65 * 1.95)
			s4:send("u_lift", 0.01 + v2 * 0.018)
		end

		lg.setColor(1, 1, 1, v1)
		lg.draw(s2, a1, a2, 0, a3, a3)
		lg.pop()

		return
	end

	if not a8 then
		lg.setColor(1, 1, 1, v1)
	else
		lg.setColor(a8[1], a8[2], a8[3], v1 * (a8[4] or 1))
	end

	for i, item in ipairs(M.mask) do
		for j, item2 in ipairs(item) do
			if item2 == 1 then
				lg.rectangle("fill", a1 + (j - 1) * a3, a2 + (i - 1) * a3, a3, a3)
			end
		end
	end
end

return M
