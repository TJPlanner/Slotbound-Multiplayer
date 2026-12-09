-- Submodule: src.ui.effects.pause_motion

local M = {}

local function fn1(a1, a2, a3)
	a2 = a2 or {}

	local hiddenY = tonumber(a2.hiddenY) or -(tonumber(a3) or 128)
	local visibleY = tonumber(a2.visibleY) or 0

	return tonumber(a1 and a1.y) or hiddenY, hiddenY, visibleY
end

function M.progress(a1, a2, a3)
	local v1, v2, v3 = fn1(a1, a2, a3)
	local v4 = math.max(1e-06, math.abs(v3 - v2))

	return math.max(0, math.min(1, (v1 - v2) / v4))
end

function M.isVisible(self, a1, a2)
	if not self then
		return false
	end

	if self.active == true then
		return true
	end

	return M.progress(self, a1, a2) > 0.0001
end

return M
