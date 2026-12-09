-- Submodule: src.game.enemy_skills.lizard_brute_setup

local M = {
	GAIN = 2,
	STALL = 3,
	NEAR = 48,
	ROUND_T = 4
}

function M.step(self, target, a1, a2, a3, a4)
	local v1 = math.sqrt((a1.x - a2)^2 + (a1.y - a3)^2)
	local lizardBruteSetupWalk = self._lizardBruteSetupWalk

	if not lizardBruteSetupWalk or lizardBruteSetupWalk.target ~= target then
		lizardBruteSetupWalk = {
			stall = 0,
			round = 0,
			target = target,
			best = v1
		}
		self._lizardBruteSetupWalk = lizardBruteSetupWalk
	end

	a4 = math.max(0, tonumber(a4) or 0)

	local targetX = tonumber(a1.targetX) or a2
	local targetY = tonumber(a1.targetY) or a3

	if (targetX - a2)^2 + (targetY - a3)^2 <= M.NEAR * M.NEAR then
		lizardBruteSetupWalk.round = lizardBruteSetupWalk.round + a4
	end

	if not (v1 < lizardBruteSetupWalk.best - M.GAIN) then
		lizardBruteSetupWalk.stall = lizardBruteSetupWalk.stall + a4
	else
		lizardBruteSetupWalk.best, lizardBruteSetupWalk.stall = v1, 0
	end

	if lizardBruteSetupWalk.round >= M.ROUND_T or lizardBruteSetupWalk.stall >= M.STALL then
		self._lizardBruteSetupWalk = nil
		self._lizardBruteSetupGaveUp = target

		return true
	end

	return false
end

function M.gaveUp(self, a1)
	return a1 ~= nil and self ~= nil and self._lizardBruteSetupGaveUp == a1
end

function M.castPuddle(a1, a2, a3, a4, a5)
	if not M.gaveUp(a1, a2) or not a3 then
		return a3
	end

	local v1 = tonumber(a3.x)
	local v2 = tonumber(a4)
	local v3 = tonumber(a5)

	if v1 and v2 and v3 and (v3 - v2) * (v1 - v3) > 0 then
		return a3
	end

	return nil
end

function M.reset(self)
	if self then
		self._lizardBruteSetupWalk, self._lizardBruteSetupGaveUp = nil
	end
end

return M
