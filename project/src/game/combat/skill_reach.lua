-- Submodule: src.game.combat.skill_reach

local M = {
	BODY_HALF = 16
}

function M.x(self, a1)
	local v1 = tonumber(a1 and a1.x) or 0

	if not self or not a1 then
		return v1
	end

	local bodyColX = a1._bodyColX
	local bodyColW = a1._bodyColW

	if not bodyColX or not bodyColW or bodyColW <= M.BODY_HALF * 2 or a1.isCrystalGuardWall then
		return v1
	end

	local v2 = tonumber(self.x) or 0
	local v3 = bodyColX + M.BODY_HALF
	local v4 = bodyColX + bodyColW - M.BODY_HALF
	local v5 = v2 < v3 and v3 or v4 < v2 and v4 or v2

	if math.abs(v5 - v2) < math.abs(v1 - v2) then
		return v5
	end

	return v1
end

function M.dx(self, a1)
	return M.x(self, a1) - (tonumber(self and self.x) or 0)
end

function M.squared(self, a1, a2)
	if not self or not a1 then
		return a2
	end

	local v1 = tonumber(self.x) or 0
	local v2 = (tonumber(a1.x) or 0) - v1
	local v3 = M.x(self, a1) - v1

	if v3 == v2 then
		return a2
	end

	return math.max(0, a2 - v2 * v2 + v3 * v3)
end

return M
