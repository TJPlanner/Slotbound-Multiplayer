-- Submodule: src.ui.effects.class_card_exit

local M = {}
local s1 = 0.8
local s2 = 0.15

function M.opensAt(fx, a1)
	fx = fx or {}
	a1 = math.max(1, math.min(3, a1 or 1))

	return math.max(s1, (fx.dur or 0.25) + (a1 - 1) * (fx.delay or 0) + s2)
end

function M.duration(fx, a1)
	return math.max(0.001, (fx and fx.dur or 0.25) * (a1 and a1.outDurMul or 0.7))
end

function M.totalDuration(fx, a1, a2)
	fx, a1 = fx or {}, a1 or {}
	a2 = math.max(1, math.min(3, a2 or 1))

	return math.max(M.duration(fx, a1), ((fx.dur or 0.25) + (a2 - 1) * (fx.delay or 0)) * (a1.outTotalMul or a1.outDurMul or 0.7))
end

function M.pose(self, a1, fx)
	local resolving = self and self.resolving

	if not resolving or resolving.chosenIndex == a1 then
		return
	end

	fx = fx or {}

	local dur = math.max(0.001, resolving.outDur or resolving.dur or 0.25)
	local v1 = math.max(0, math.min(1, (resolving.t or 0) / dur))
	local v2 = v1 * v1 * (3 - 2 * v1)
	local startedAt = resolving.startedAt or self.t or 0
	local v3 = 1 - (1 - math.max(0, math.min(1, (startedAt - (a1 - 1) * (fx.delay or 0)) / math.max(0.001, fx.dur or 0.25))))^3
	local offsetPx = fx.offsetPx or 24

	return v3 * (1 - v2), math.floor(offsetPx * (1 - v3) + 0.5) + math.floor(offsetPx * v2 + 0.5)
end

return M
