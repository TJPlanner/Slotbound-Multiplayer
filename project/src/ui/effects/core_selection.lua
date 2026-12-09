-- Submodule: src.ui.effects.core_selection

local M = {
	PROMPT_DURATION = 1.4,
	SHAKE_DURATION = 0.36
}

function M.sample(a1)
	if not a1 or a1 < 0 or a1 >= M.PROMPT_DURATION then
		return 0, 1, 0
	end

	local v1 = 0

	if a1 < M.SHAKE_DURATION then
		v1 = math.floor(3 * (1 - a1 / M.SHAKE_DURATION) * math.sin(a1 * 12 * math.pi * 2) + 0.5)
	end

	local v2 = 0.5 - 0.5 * math.cos(a1 * 2.5 * math.pi * 2)
	local v3 = (1 - a1 / M.PROMPT_DURATION) * (0.35 + 0.65 * v2)

	return v1, 1 + 0.18 * v3, v3
end

function M.trigger(self, a1)
	if not require("src.ui.flow").core_select.hasPending(self) then
		return false
	end

	self._coreSelectDeniedAt = a1 or love.timer.getTime()

	return true
end

function M.values(self, a1)
	if not self or not self._coreSelectDeniedAt or not require("src.ui.flow").core_select.hasPending(self) then
		return 0, 1, 0
	end

	return M.sample((a1 or love.timer.getTime()) - self._coreSelectDeniedAt)
end

function M.shakeX(a1, a2)
	return (M.values(a1, a2))
end

return M
