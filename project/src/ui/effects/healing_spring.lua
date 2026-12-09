-- Submodule: src.ui.effects.healing_spring

local M = {
	B = 2
}

local function fn1(a1, a2, a3)
	return {
		a1 / 255,
		a2 / 255,
		a3 / 255
	}
end

local s1 = fn1(0, 139, 145)
local s2 = fn1(0, 177, 156)
local s3 = fn1(35, 248, 226)

local function fn2(a1)
	a1 = math.max(0, math.min(1, a1))

	return a1 * a1 * (3 - 2 * a1)
end

local function fn3(a1)
	local sinA = math.sin(a1 * 12.9898) * 43758.5453

	return sinA - math.floor(sinA)
end

local function fn4(a1, a2, a3)
	local v1 = math.abs(a3) / (a2 + 0.5)

	if v1 >= 1 then
		return -1
	end

	return math.floor(a1 * math.sqrt(1 - v1 * v1) + 0.5)
end

M.halfAt = fn4

local function fn5(a1, a2, a3, a4, a5)
	love.graphics.rectangle("fill", a1 + a3 * M.B, a2 + a4 * M.B, (a5 or 1) * M.B, M.B)
end

local s4

local function fn6()
	if s4 ~= nil then
		return s4 or nil
	end

	local ok, res = pcall(function()
		local v1 = 64
		local v2 = 32
		local imgData = love.image.newImageData(v1, v2)

		for i = 0, v2 - 1 do
			for j = 0, v1 - 1 do
				local v3 = (j + 0.5 - v1 / 2) / (v1 / 2)
				local v4 = (i + 0.5 - v2 / 2) / (v2 / 2)

				imgData:setPixel(j, i, 1, 1, 1, 1 - fn2(math.sqrt(v3 * v3 + v4 * v4)))
			end
		end

		local img = love.graphics.newImage(imgData)

		img:setFilter("linear", "linear")

		return img
	end)

	s4 = ok and res or false

	return s4 or nil
end

local function fn7(a1, a2)
	local v1 = {}

	for i = -a2, a2 do
		v1[i] = fn4(a1, a2, i)
	end

	local list = {}
	local list2 = {}

	for j = -a2, a2 do
		local v2 = v1[j]

		if v2 >= 0 then
			if j ~= -a2 and j ~= a2 then
				local v3 = math.max(1, v2 - math.min(v1[j - 1], v1[j + 1]))

				list[#list + 1] = {
					j,
					-v2,
					v3
				}
				list[#list + 1] = {
					j,
					v2 - v3 + 1,
					v3
				}

				local v4 = v2 - v3

				if v4 >= 0 then
					if j ~= -a2 + 1 and j ~= a2 - 1 then
						list2[#list2 + 1] = {
							j,
							-v4,
							1
						}

						if v4 > 0 then
							list2[#list2 + 1] = {
								j,
								v4,
								1
							}
						end
					else
						list2[#list2 + 1] = {
							j,
							-v4,
							v4 * 2 + 1
						}
					end
				end
			else
				list[#list + 1] = {
					j,
					-v2,
					v2 * 2 + 1
				}
			end
		end
	end

	return list, list2
end

M.rimRuns = fn7

local function fn8(a1, a2, a3, a4, now, a5)
	local lg = love.graphics
	local v1 = 0.5 + 0.5 * math.sin(now * 2 * math.pi * 0.4)
	local v2 = a5 and 1 - fn2(a5) or 0

	lg.setColor(s2[1], s2[2], s2[3], 0.2 + 0.04 * v1 + 0.1 * v2)

	for i = -a4, a4 do
		local v3 = fn4(a3, a4, i)

		if v3 >= 0 then
			fn5(a1, a2, -v3, i, v3 * 2 + 1)
		end
	end

	local v4 = fn6()

	if v4 then
		local v5 = a3 * 1.8 * M.B
		local v6 = a4 * 1.8 * M.B

		lg.setBlendMode("add", "alphamultiply")
		lg.setColor(s3[1], s3[2], s3[3], 0.26 + 0.06 * v1 + 0.18 * v2)
		lg.draw(v4, a1 + M.B * 0.5 - v5 / 2, a2 + M.B * 0.5 - v6 / 2, 0, v5 / 64, v6 / 32)
		lg.setBlendMode("alpha")
	end

	local v7, v8 = fn7(a3, a4)

	lg.setColor(s2[1], s2[2], s2[3], 0.3 + 0.05 * v1 + 0.1 * v2)

	for j, item in ipairs(v8) do
		fn5(a1, a2, item[2], item[1], item[3])
	end

	lg.setColor(s3[1], s3[2], s3[3], 0.78 + 0.06 * v1 + 0.16 * v2)

	for k, item2 in ipairs(v7) do
		fn5(a1, a2, item2[2], item2[1], item2[3])
	end

	lg.setBlendMode("add", "alphamultiply")

	for i2 = 1, 5 do
		local v9 = (now / 2.6 + i2 / 5) % 1
		local v10 = math.min(fn2(v9 / 0.2), 1 - fn2((v9 - 0.6) / 0.4)) * 0.45

		if v10 > 0 then
			local v11 = math.floor((fn3(i2 * 5.3) - 0.5) * a3 * 1.3)
			local v12 = math.floor((fn3(i2 * 9.1) - 0.5) * a4 * 1)

			lg.setColor(s3[1], s3[2], s3[3], v10)
			fn5(a1, a2, v11, v12 - math.floor(v9 * 9), 1)
		end
	end
end

function M.drawAt(healingSpringSpot, now, a1, a2)
	if not healingSpringSpot then
		return
	end

	local v1 = a1 and fn2((now - a1) / 0.7) or 1

	if v1 <= 0 then
		return
	end

	local v2 = math.max(2, math.floor(healingSpringSpot.rx / M.B * v1 + 0.5))
	local v3 = math.max(1, math.floor(healingSpringSpot.ry / M.B * v1 + 0.5))
	local v4 = math.floor((healingSpringSpot.x - M.B * 0.5) / M.B + 0.5) * M.B
	local v5 = math.floor((healingSpringSpot.y - M.B * 0.5) / M.B + 0.5) * M.B
	local v6

	if a2 then
		local v7 = (now - a2) / 0.8

		if v7 >= 0 and v7 <= 1 then
			v6 = v7
		end
	end

	love.graphics.push("all")
	fn8(v4, v5, v2, v3, now, v6)
	love.graphics.pop()
end

function M.draw(self, a1)
	local healingSpringSpot = require("src.game.combat").healing_spring.spot(self)

	if not healingSpringSpot then
		return
	end

	local now = love.timer and love.timer.getTime and love.timer.getTime() or 0

	M.drawAt(healingSpringSpot, now, self._healingSpringBornAt, self._healingSpringPulseAt)
end

return M
