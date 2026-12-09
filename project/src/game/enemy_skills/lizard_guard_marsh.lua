-- Submodule: src.game.enemy_skills.lizard_guard_marsh

local M = {
	GAIN = 2,
	STALL = 3,
	LEAVE = 1
}

local function isUnitAlive(unit)
	return unit and unit.alive ~= false and not unit.dying and (unit.hp == nil or (tonumber(unit.hp) or 0) > 0)
end

local function fn1(unit)
	local role = unit.role or unit.base and unit.base.role
	local distance = tonumber(unit.distance or unit.base and unit.base.distance or 0) or 0

	return role == "archer" or role == "mage" or distance >= 70
end

function M.inReach(bf, unit)
	if not bf or not unit then
		return nil
	end

	local distance = math.max(1, tonumber(unit.distance) or 55)
	local valType = type(bf._awakeningMetric) == "function" and bf._awakeningMetric or nil
	local DimensionalDuel = require("src.game.unit_abilities").dimensional_duel
	local v1
	local v2
	local v3

	for i, unit2 in ipairs(bf.allies or {}) do
		if isUnitAlive(unit2) and not unit2.isUndyingSoul and not DimensionalDuel.separated(bf, unit, unit2) then
			local v4

			if valType then
				v4 = valType(unit, unit2)
			else
				local v5 = (tonumber(unit2.x) or 0) - (tonumber(unit.x) or 0)
				local v6 = ((tonumber(unit2.y) or 0) - (tonumber(unit.y) or 0)) * 2

				v4 = v5 * v5 + v6 * v6
			end

			if v4 <= distance * distance then
				local v7 = fn1(unit2)

				if not v1 or v3 and not v7 or v3 == v7 and v4 < v2 then
					v1, v2, v3 = unit2, v4, v7
				end
			end
		end
	end

	return v1, v1 and math.sqrt(v2) or nil
end

function M.goOut(self)
	if not self then
		return
	end

	self._lizardGuardOutFight = true
	self._lizardGuardMarshSeeking = nil
	self._lizardGuardMarshClaimed = nil
	self._lizardGuardMarshSettled = nil
	self._lizardGuardMarshAnchorX, self._lizardGuardMarshAnchorY = nil
	self._lizardGuardSeekWalk, self._lizardGuardMarshIdleT = nil
end

function M.isOut(self)
	return self ~= nil and self._lizardGuardOutFight == true
end

function M.seekStep(self, a1, a2)
	local lizardGuardSeekWalk = self._lizardGuardSeekWalk

	a1 = tonumber(a1) or 0

	if not lizardGuardSeekWalk then
		lizardGuardSeekWalk = {
			stall = 0,
			best = a1
		}
		self._lizardGuardSeekWalk = lizardGuardSeekWalk
	end

	if a1 < lizardGuardSeekWalk.best - M.GAIN then
		lizardGuardSeekWalk.best, lizardGuardSeekWalk.stall = a1, 0
	else
		lizardGuardSeekWalk.stall = lizardGuardSeekWalk.stall + math.max(0, tonumber(a2) or 0)
	end

	return lizardGuardSeekWalk.stall >= M.STALL
end

function M.marshWait(bf, unit, a1)
	unit._lizardGuardSeekWalk = nil

	if M.inReach(bf, unit) then
		unit._lizardGuardMarshIdleT = 0

		return false
	end

	unit._lizardGuardMarshIdleT = (tonumber(unit._lizardGuardMarshIdleT) or 0) + math.max(0, tonumber(a1) or 0)

	return unit._lizardGuardMarshIdleT >= M.LEAVE
end

return M
