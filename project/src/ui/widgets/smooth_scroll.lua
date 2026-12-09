-- Submodule: src.ui.widgets.smooth_scroll

local M = {}

local function fn1(a1, a2)
	return math.max(0, math.min(a2, a1))
end

local function fn2(a1, a2, a3)
	a3 = math.max(0, tonumber(a3) or 0)

	local target = tonumber(a1[a2]) or 0
	local scrollMotion = a1._scrollMotion

	if not scrollMotion or scrollMotion.key ~= a2 or scrollMotion.shown ~= target then
		scrollMotion = {
			key = a2,
			position = target,
			target = target,
			shown = target
		}
		a1._scrollMotion = scrollMotion
	end

	scrollMotion.position, scrollMotion.target = fn1(scrollMotion.position, a3), fn1(scrollMotion.target, a3)
	scrollMotion.maximum = a3

	return scrollMotion
end

local function fn3(a1, a2)
	a2.shown = fn1(math.floor(a2.position + 0.5), a2.maximum)
	a1[a2.key] = a2.shown
end

function M.to(a1, a2, a3, a4)
	local v1 = fn2(a1, a2, a4)

	v1.target = fn1(a3, v1.maximum)
end

function M.shift(a1, a2, a3, a4, a5)
	local v1 = fn2(a1, a2, a4)
	local v2 = v1.target + a3

	if a5 and a5 > 0 then
		v2 = math.floor(v2 / a5 + 0.5) * a5
	end

	v1.target = fn1(v2, v1.maximum)
end

function M.snap(a1, a2, a3, a4)
	local v1 = fn2(a1, a2, a4)

	v1.position, v1.target = fn1(a3, v1.maximum), fn1(a3, v1.maximum)

	fn3(a1, v1)
end

function M.stop(self, a1)
	if self._scrollMotion and self._scrollMotion.key == a1 then
		self._scrollMotion = nil
	end
end

function M.update(a1, a2, a3, a4)
	local v1 = fn2(a1, a2, a4)
	local v2 = v1.target - v1.position

	v1.position = v1.position + v2 * (1 - math.exp(-22 * math.max(0, a3 or 0)))

	if math.abs(v1.target - v1.position) < 0.05 then
		v1.position = v1.target
	end

	fn3(a1, v1)
end

return M
