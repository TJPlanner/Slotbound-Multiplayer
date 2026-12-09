-- Submodule: src.ui.widgets.rope_button

local M = {
	bounds = function(a1, a2, a3, a4, a5, a6)
		a4 = a4 or 1

		local v1 = 0

		if a6 and a6.enabled ~= false and (tonumber(a6.periodSec) or 0) > 0 then
			v1 = math.ceil(math.abs(tonumber(a6.amplitudePx) or 0))
		end

		local v2 = math.ceil(math.max(0, tonumber(a5) or 6))

		return a2, a3 - v1, a1:getWidth() * a4, a1:getHeight() * a4 + v1 * 2 + v2, v1, v2
	end
}

function M.hit(a1, a2, a3, a4, a5, a6, a7, a8, a9)
	if not a1 then
		return false
	end

	a7 = a7 or 1

	if a7 <= 0 then
		return false
	end

	local v1, v2, v3, v4, v5, v6 = M.bounds(a1, a5, a6, a7, a8, a9)

	if a3 < v1 or a3 >= v1 + v3 or a4 < v2 or a4 >= v2 + v4 then
		return false
	end

	if not a2 then
		return true
	end

	local v7 = math.floor((a3 - a5) / a7)
	local v8 = math.max(0, math.floor((a4 - a6 - v5 - v6) / a7))
	local v9 = math.min(a2:getHeight() - 1, math.floor((a4 - a6 + v5) / a7))

	if v7 >= a2:getWidth() then
		return false
	end

	for i = v8, v9 do
		local pxR, pxG, pxB, pxA = a2:getPixel(v7, i)

		if (pxA or 0) > 0.05 then
			return true
		end
	end

	return false
end

return M
