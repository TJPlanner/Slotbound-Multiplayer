-- Submodule: src.ui.widgets.core_button

local M = {}
local s1 = 21
local s2 = 15
local s3 = 6
local s4 = 31
local proxy = setmetatable({}, {
	__mode = "k"
})

function M.draw(img, a1, a2, a3, a4)
	a4 = a4 or 0

	if a4 <= 0 then
		love.graphics.draw(img, a1, a2, 0, a3, a3)

		return
	end

	local imgW, imgH = img:getDimensions()
	local v1 = proxy[img]

	if not v1 then
		v1 = {}
		proxy[img] = v1
	end

	local function fn1(a5, a6)
		local v5 = a5 * 100 + a6

		if not v1[v5] then
			v1[v5] = love.graphics.newQuad(a5, 0, a6, imgH, imgW, imgH)
		end

		return v1[v5]
	end

	love.graphics.draw(img, fn1(0, s1), a1, a2, 0, a3, a3)

	local v2 = a1 + s1 * a3
	local v3 = a4

	while v3 > 0 do
		local v4 = math.min(s3, v3)

		love.graphics.draw(img, fn1(s2, v4), v2, a2, 0, a3, a3)

		v2, v3 = v2 + v4 * a3, v3 - v4
	end

	love.graphics.draw(img, fn1(s1, imgW - s1), v2, a2, 0, a3, a3)
end

function M.sourceX(a1, a2)
	a2 = a2 or 0

	if a2 <= 0 or a1 < s1 then
		return a1
	end

	if a1 < s1 + a2 then
		return s2 + (a1 - s1) % s3
	end

	return a1 - a2
end

function M.extraFor(a1, a2)
	a2 = a2 or 1

	return math.max(0, math.ceil((a1 + 16 - s4 * a2) / a2))
end

return M
