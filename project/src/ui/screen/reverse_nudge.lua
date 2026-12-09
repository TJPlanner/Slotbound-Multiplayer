-- Submodule: src.ui.screen.reverse_nudge

local M = {}

M.SPLIT_Y = 13
M.DRAW_Y = -1

local function fn1(a1, a2, a3)
	return math.floor(a1.x + a2 + 0.5), math.floor(a1.y + a3 + 0.5)
end

function M.halfAt(a1, a2, a3, a4, a5)
	local v1, v2 = fn1(a1, a2, a3)

	return a5 < v2 + M.SPLIT_Y and "up" or "down"
end

function M.extraHit(a1, a2, a3, a4, a5)
	local v1, v2 = fn1(a1, a2, a3)

	return a4 >= v1 + 2 and a4 < v1 + 37 and a5 >= v2 + 1 and a5 < v2 + 27
end

function M.padTargets(a1, a2, a3, a4, rng)
	local v1, v2 = fn1(a2, a3, a4)

	rng({
		w = 35,
		id = "nudge" .. a1 .. "u",
		x = v1 + 2,
		y = v2 + 1,
		h = M.SPLIT_Y - 1
	})
	rng({
		w = 35,
		id = "nudge" .. a1 .. "d",
		x = v1 + 2,
		y = v2 + M.SPLIT_Y,
		h = 27 - M.SPLIT_Y
	})
end

return M
