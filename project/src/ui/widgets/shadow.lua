-- Submodule: src.ui.widgets.shadow

local M = {}
local s1 = {}

local function fn1(a1)
	if a1 < 0 then
		return 0
	end

	if a1 > 1 then
		return 1
	end

	return a1
end

local function fn2(a1, a2, a3)
	local imgData = love.image.newImageData(a1, a2)
	local v1 = (a1 - 1) * 0.5
	local v2 = (a2 - 1) * 0.62
	local v3 = math.max(1, (a1 - 2) * 0.5)
	local v4 = math.max(1, (a2 - 2) * 0.5)
	local v5 = a3 or 2

	for i = 0, a2 - 1 do
		for j = 0, a1 - 1 do
			local v6 = (j - v1) / v3
			local v7 = (i - v2) / v4
			local v8 = math.pow(math.abs(v6), v5) + math.pow(math.abs(v7), v5)
			local v9 = 0

			if i < a2 - 1 and v8 <= 1 then
				v9 = 0.36
			end

			imgData:setPixel(j, i, 0, 0, 0, v9)
		end
	end

	local img = love.graphics.newImage(imgData)

	img:setFilter("nearest", "nearest")

	return img
end

local function fn3(a1, a2, a3)
	return tostring(a1) .. "x" .. tostring(a2) .. "p" .. tostring(a3 or 2)
end

function M.get(a1, a2, a3)
	a1 = math.max(1, math.floor(a1 or 1))
	a2 = math.max(1, math.floor(a2 or 1))

	local v1 = fn3(a1, a2, a3)
	local v2 = s1[v1]

	if not v2 then
		v2 = fn2(a1, a2, a3)
		s1[v1] = v2
	end

	return v2, a1, a2
end

function M.draw(a1, a2, a3, a4, a5, a6, a7, a8)
	if not a5 or a5 <= 0 then
		return
	end

	local v1, v2, v3 = M.get(a3, a4, a8)

	if not v1 then
		return
	end

	a6 = fn1(a6 or 1)

	local prevBlend, prevAlphaMode = love.graphics.getBlendMode()

	love.graphics.setBlendMode("alpha")

	local v4 = 1
	local v5 = 1
	local v6 = 1

	if a7 and type(a7) == "table" then
		v4 = a7[1] or 1
		v5 = a7[2] or 1
		v6 = a7[3] or 1
	end

	love.graphics.setColor(v4, v5, v6, a6)
	love.graphics.draw(v1, math.floor(a1 + 0.5), math.floor(a2 + 0.5), 0, a5, a5, v2 / 2, v3)
	love.graphics.setColor(1, 1, 1, 1)

	if prevBlend then
		love.graphics.setBlendMode(prevBlend, prevAlphaMode)
	end
end

return M
