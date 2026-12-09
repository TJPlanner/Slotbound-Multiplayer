-- Submodule: src.game.combat.overtime

local M = {
	HEAL = 0.5,
	RAMP = 0.06,
	START = 60,
	FROM_WAVE = 31,
	MAX_MUL = 1000000000
}

function M.applies(self)
	if not self or self.mode ~= "battle" then
		return false
	end

	if not require("src.game.endless").isActive(self) then
		return false
	end

	return (tonumber(self.wave and self.wave.id) or 0) >= M.FROM_WAVE
end

function M.elapsed(self)
	if not M.applies(self) then
		return 0
	end

	return math.max(0, (tonumber(self._waveTimeAcc) or 0) - M.START)
end

function M.active(a1)
	return M.elapsed(a1) > 0
end

function M.damageMul(a1)
	local v1 = M.elapsed(a1)

	if v1 <= 0 then
		return 1
	end

	return math.min(M.MAX_MUL, (1 + M.RAMP)^v1)
end

function M.healMul(a1)
	return M.active(a1) and M.HEAL or 1
end

function M.unramped(a1, a2)
	return (tonumber(a2) or 0) / M.damageMul(a1)
end

return M
