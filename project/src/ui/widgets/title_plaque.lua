-- Submodule: src.ui.widgets.title_plaque

local text_fit = require("src.ui.widgets.text_fit")

local M = {}
local s1 = 19
local s2 = 84
local s3 = 60
local s4 = 8
local s5 = 120
local proxy = setmetatable({}, {
	__mode = "k"
})
local proxy2 = setmetatable({}, {
	__mode = "k"
})

function M.fit(a1, a2, a3)
	a1 = tostring(a1 or "")
	a3 = a3 or _G.currentGameLang or "ko"

	local v1 = proxy[a2]

	if not v1 then
		v1 = {}
		proxy[a2] = v1
	end

	local v2 = a3 .. "\x00" .. a1
	local v3 = v1[v2]

	if v3 then
		return v3[1], v3[2], v3[3]
	end

	local v4 = a2
	local v5 = 1
	local width = a2:getWidth(a1)

	if width + s4 * 2 - s2 > s5 then
		local v6, v7 = text_fit.smallFont(a3, a2)

		if v6 and v6 ~= a2 then
			v4, v5, width = v6, v7, math.ceil(v6:getWidth(a1) * v7)
		end
	end

	local v8 = math.max(0, width + s4 * 2 - s2)
	local v9 = v8 + v8 % 2

	v1[v2] = {
		v9,
		v4,
		v5
	}

	return v9, v4, v5
end

function M.draw(a1, a2, rect, a3, a4, a5)
	a5 = a5 or 0

	if a5 <= 0 then
		love.graphics.draw(a1, a2, rect.x * a3, rect.y * a4, 0, a3, a4)

		return
	end

	local v1 = rect.x + s3
	local v2 = proxy2[a1]
	local v3 = rect.x .. ":" .. rect.y .. ":" .. rect.w .. ":" .. rect.h

	if not v2 or v2.key ~= v3 then
		v2 = {
			key = v3,
			left = love.graphics.newQuad(rect.x, rect.y, s3, rect.h, rect.iw, rect.ih),
			mid = love.graphics.newQuad(v1, rect.y, 1, rect.h, rect.iw, rect.ih),
			right = love.graphics.newQuad(v1 + 1, rect.y, rect.x + rect.w - v1 - 1, rect.h, rect.iw, rect.ih)
		}
		proxy2[a1] = v2
	end

	local v4 = a5 / 2
	local v5 = rect.y * a4

	love.graphics.draw(a1, v2.left, rect.x * a3 - v4, v5, 0, a3, a4)
	love.graphics.draw(a1, v2.mid, v1 * a3 - v4, v5, 0, a3 + a5, a4)
	love.graphics.draw(a1, v2.right, (v1 + 1) * a3 + v4, v5, 0, a3, a4)
end

M.PAPER_X, M.PAPER_W = s1, s2

return M
