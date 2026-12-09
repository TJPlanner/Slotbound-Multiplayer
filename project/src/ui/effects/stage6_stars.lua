-- Submodule: src.ui.effects.stage6_stars

local M = {}
local s1 = 2147483647
local s2 = 5
local s3 = {
	{
		0.68,
		0.74,
		0.86
	},
	{
		0.64,
		0.78,
		0.9
	},
	{
		0.78,
		0.7,
		0.88
	},
	{
		0.9,
		0.82,
		0.68
	}
}

local function fn1(a1)
	a1.seed = a1.seed * 48271 % s1

	return a1.seed / s1
end

local function fn2(snapshot)
	local now = love and love.timer and love.timer.getTime and love.timer.getTime() or 0
	local v1 = math.floor(now * 1000003 % (s1 - 1)) + 1
	local v2 = {
		seed = v1,
		stars = {},
		version = s2
	}
	local v3 = 44

	for i = 1, v3 do
		local v4
		local v5

		for j = 1, 18 do
			v4 = 0.018 + fn1(v2) * 0.964
			v5 = 0.035 + fn1(v2) * 0.665

			local v6 = true

			for k, star in ipairs(v2.stars) do
				local v7 = (v4 - star.x) * 190
				local v8 = (v5 - star.y) * 90

				if v7 * v7 + v8 * v8 < 20 then
					v6 = false

					break
				end
			end

			if v6 then
				break
			end
		end

		local v9 = fn1(v2)
		local v10 = v9 < 0.62 and 1 or v9 < 0.95 and 2 or 3
		local v11 = 0.13 + fn1(v2) * 0.09
		local v12 = 0.3 + fn1(v2) * 0.16

		if v10 > 1 then
			v11 = v11 + 0.06
		end

		v2.stars[#v2.stars + 1] = {
			x = v4,
			y = v5,
			kind = v10,
			color = math.max(1, math.min(#s3, math.floor(fn1(v2) * #s3) + 1)),
			baseAlpha = v11,
			pulseAlpha = v12,
			speed = 0.65 + fn1(v2) * 0.75,
			phase = fn1(v2) * math.pi * 2
		}
	end

	snapshot._stage6StarField = v2

	return v2
end

function M.draw(ui, rect, snapshot)
	if not ui or not rect or not snapshot or not love or not love.graphics then
		return
	end

	if math.max(1, math.floor(tonumber(snapshot.stage or snapshot.currentStage or snapshot.selectedStage or 1) or 1)) ~= 6 then
		return
	end

	local stage6StarField = snapshot._stage6StarField

	if not stage6StarField or stage6StarField.version ~= s2 then
		stage6StarField = fn2(snapshot)
	end

	local allySize32 = tonumber(ui.battle and ui.battle.allySize32) or 32
	local v1 = math.max(1, math.floor(allySize32 / 32 + 0.5))
	local now = love.timer and love.timer.getTime and love.timer.getTime() or 0

	love.graphics.push("all")
	love.graphics.setShader()
	love.graphics.setBlendMode("alpha", "alphamultiply")

	for i, star in ipairs(stage6StarField.stars) do
		local v2 = 0.5 + 0.5 * math.sin(now * star.speed + star.phase)
		local v3 = v2 * v2 * (3 - 2 * v2)
		local v4 = v3^3.2
		local pulseAlpha = math.min(0.92, star.baseAlpha + star.pulseAlpha * v3 + v4 * 0.25)
		local color = s3[star.color] or s3[1]
		local v5 = 0.1 * v3 + 0.24 * v4
		local v6 = color[1] + (1 - color[1]) * v5
		local v7 = color[2] + (1 - color[2]) * v5
		local v8 = color[3] + (1 - color[3]) * v5
		local v9 = math.floor(rect.x + rect.w * star.x - v1 * 0.5 + 0.5)
		local v10 = math.floor(rect.y + rect.h * star.y - v1 * 0.5 + 0.5)

		if star.kind > 1 then
			local v11 = pulseAlpha * (0.18 + v3 * 0.38 + v4 * 0.32)

			love.graphics.setColor(v6, v7, v8, v11)
			love.graphics.rectangle("fill", v9 - v1, v10, v1, v1)
			love.graphics.rectangle("fill", v9 + v1, v10, v1, v1)
			love.graphics.rectangle("fill", v9, v10 - v1, v1, v1)
			love.graphics.rectangle("fill", v9, v10 + v1, v1, v1)
			love.graphics.setColor(v6, v7, v8, pulseAlpha * (0.02 + v4 * (star.kind == 3 and 0.58 or 0.38)))
			love.graphics.rectangle("fill", v9 - v1 * 2, v10, v1, v1)
			love.graphics.rectangle("fill", v9 + v1 * 2, v10, v1, v1)
			love.graphics.rectangle("fill", v9, v10 - v1 * 2, v1, v1)
			love.graphics.rectangle("fill", v9, v10 + v1 * 2, v1, v1)

			if star.kind == 3 then
				love.graphics.setColor(v6, v7, v8, pulseAlpha * (0.02 + v4 * 0.28))
				love.graphics.rectangle("fill", v9 - v1, v10 - v1, v1, v1)
				love.graphics.rectangle("fill", v9 + v1, v10 - v1, v1, v1)
				love.graphics.rectangle("fill", v9 - v1, v10 + v1, v1, v1)
				love.graphics.rectangle("fill", v9 + v1, v10 + v1, v1, v1)
			end
		end

		love.graphics.setColor(v6, v7, v8, pulseAlpha)
		love.graphics.rectangle("fill", v9, v10, v1, v1)
	end

	love.graphics.pop()
end

return M
