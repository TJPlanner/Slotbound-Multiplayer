-- Submodule: src.ui.effects.flame_descent

local fire_spirit_burst = require("src.ui.effects.fire_spirit_burst")

local M = {}
local s1 = {
	{
		0.8156862745098039,
		0.06274509803921569,
		0
	},
	{
		0.8784313725490196,
		0.32941176470588235,
		0.050980392156862744
	},
	{
		0.9411764705882353,
		0.8352941176470589,
		0.0392156862745098
	}
}

local function fn1(a1, a2, radius, a3, pixel, a4, a5, age)
	love.graphics.setColor(a4[1], a4[2], a4[3], a5)

	local v1 = math.floor(-a3 / pixel)
	local v2 = math.ceil(a3 / pixel)

	for i = v1, v2 do
		local v3 = (i + 0.5) * pixel / a3

		if math.abs(v3) < 1 then
			local v4 = radius * math.sqrt(1 - v3 * v3)
			local v5 = (i + age) % 4 == 0 and pixel or 0
			local v6 = math.max(pixel, math.floor((2 * v4 - v5) / pixel) * pixel)

			love.graphics.rectangle("fill", math.floor((a1 - v6 * 0.5) / pixel) * pixel, math.floor(a2 / pixel) * pixel + i * pixel, v6, pixel)
		end
	end
end

function M.drawProjectile(fx)
	love.graphics.push("all")
	love.graphics.setBlendMode("alpha")

	local pixel = fx.pixel or 1
	local radius = fx.radius or 10
	local age = math.floor((fx.age or 0) * 12)

	for i = 3, 1, -1 do
		fn1(fx.x - fx.dirX * i * radius * 0.48, fx.y - fx.dirY * i * radius * 0.48, radius * (0.6 - i * 0.1), radius * (0.5 - i * 0.08), pixel, s1[1], 0.85, age + i)
	end

	fn1(fx.x, fx.y, radius, radius * 0.85, pixel, s1[1], 1, age)
	fn1(fx.x + fx.dirX * pixel, fx.y - pixel, radius * 0.78, radius * 0.64, pixel, s1[2], 1, age + 1)
	fn1(fx.x + fx.dirX * pixel * 2, fx.y - pixel * 2, radius * 0.45, radius * 0.38, pixel, s1[3], 1, age + 2)
	love.graphics.pop()
end

function M.burst(a1, a2, a3, a4, a5)
	return fire_spirit_burst.spawnAt(a1, a2, a3, 60 * (a5 or 1), true, a4)
end

function M.drawBurst(a1)
	fire_spirit_burst.draw(a1)
end

return M
