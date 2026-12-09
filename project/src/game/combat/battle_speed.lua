-- Submodule: src.game.combat.battle_speed

local M = {
	tripleAllowed = function(a1)
		if type(a1) ~= "table" or type(a1.endless) ~= "table" or a1.sandboxMode then
			return false
		end

		local loaded = package.loaded["src.ui.upgrade"]

		return type(loaded) == "table" and type(loaded.isBattleSpeed3Unlocked) == "function" and loaded.isBattleSpeed3Unlocked() == true
	end
}

local function fn1()
	local loaded = package.loaded["src.ui.tutorial"]

	return type(loaded) == "table" and type(loaded.isRunning) == "function" and loaded.isRunning() == true
end

function M.level(self)
	if type(self) ~= "table" or self.battleFastForward ~= true then
		return 1
	end

	if fn1() then
		return 1
	end

	if self.battleFastForwardLevel == 3 and M.tripleAllowed(self) then
		return 3
	end

	return 2
end

local s1 = 1

function M.preferred()
	return s1
end

function M.setPreferred(a1)
	a1 = math.floor(tonumber(a1) or 1)
	s1 = (a1 == 2 or a1 == 3) and a1 or 1

	return s1
end

function M.restore(self)
	if type(self) ~= "table" then
		return 1
	end

	self.battleFastForward = s1 > 1
	self.battleFastForwardLevel = s1 > 1 and s1 or nil

	return M.level(self)
end

function M.noteStart(a1)
	local v1 = M.level(a1)

	if v1 > 1 then
		require("src.game.run_report").noteOn(a1, "speed", v1)
	end

	return v1
end

local function fn2(a1)
	return type(a1) == "table" and a1.mode == "battle" and a1.wave and a1.wave.active == true and (not a1.victoryPending or a1.victoryPending.active ~= true)
end

function M.multiplier(self)
	if not fn2(self) or self._speedSubStep then
		return 1
	end

	local v1 = M.level(self)

	return v1 == 3 and 1 or v1
end

M.RUSH = {
	ramp = 0.5,
	delay = 1,
	level = 4
}

function M.noteWipe(self, a1, a2)
	if type(self) ~= "table" then
		return
	end

	self._wipedOut = a1 == true and not a2 and not self.suddenDeathWave and not require("src.game.combat").last_stand.inFlight(self) or nil
end

function M.rushFactor(self)
	local valType = type(self) == "table" and self._wipeRush

	return type(valType) == "table" and valType.factor or nil
end

local function fn3(a1, a2)
	if a1._wipedOut ~= true or a1.sandboxMode or fn1() then
		a1._wipeRush = nil

		return nil
	end

	local wipeRush = a1._wipeRush

	if type(wipeRush) ~= "table" then
		wipeRush = {
			carry = 0,
			held = 0
		}
		a1._wipeRush = wipeRush
	end

	wipeRush.held = wipeRush.held + math.max(0, tonumber(a2) or 0)

	local v1 = (wipeRush.held - M.RUSH.delay) / M.RUSH.ramp

	if v1 <= 0 then
		wipeRush.factor = nil

		return nil
	end

	local v2 = math.min(1, v1)
	local v3 = v2 * v2 * (3 - 2 * v2)
	local v4 = M.level(a1)

	wipeRush.factor = v4 + (math.max(v4, M.RUSH.level) - v4) * v3

	return wipeRush.factor
end

function M.steps(self, a1)
	if type(self) == "table" and self._speedSubStep then
		return 1
	end

	if not fn2(self) then
		if type(self) == "table" then
			self._wipeRush, self._wipedOut = nil
		end

		return 1
	end

	local v1 = fn3(self, a1)

	if v1 then
		local wipeRush = self._wipeRush

		wipeRush.carry = wipeRush.carry + v1

		local carry = math.max(1, math.floor(wipeRush.carry))

		wipeRush.carry = math.max(0, wipeRush.carry - carry)
		wipeRush.from = carry > 1 and (tonumber(self._waveTimeAcc) or 0) or nil

		return carry
	end

	return M.level(self) == 3 and 3 or 1
end

function M.rushed(self, a1)
	local valType = type(self) == "table" and self._wipeRush

	if type(valType) ~= "table" or not valType.from then
		return
	end

	local v1 = (tonumber(self._waveTimeAcc) or 0) - valType.from

	valType.from = nil

	if v1 > 0 then
		require("src.game.run_report").rush(self, v1, a1)
	end
end

function M.x1Share(a1)
	if not fn2(a1) then
		return 1
	end

	return 1 / math.max(M.level(a1), M.rushFactor(a1) or 1)
end

function M.x1Now(bf)
	return type(bf) == "table" and tonumber(bf._x1Clock) or 0
end

local s2 = {
	hitShake = "_hitShakeSeen",
	hitFlash = "_hitFlashSeen"
}
local s3 = {
	hitShake = "_hitShakeX1",
	hitFlash = "_hitFlashX1"
}

local function fn4(a1, a2, a3, a4, fn6)
	local v1 = a1[a2]
	local v2 = s2[a2]
	local v3 = s3[a2]
	local v4 = rawget(a1, v2)

	if not v1 or v1 == v4 or not fn6(v1) then
		return
	end

	local v5 = rawget(a1, v3)

	if v5 and a3 - v5 < 0.3333333333333333 then
		a1[a2] = v4 and (tonumber(v4.t) or 0) < (tonumber(v4.dur) or a4) and v4 or nil
		a1[v2] = a1[a2]
	else
		a1[v3], a1[v2] = a3, v1
	end
end

local function fn()
	return true
end

local function fn5(a1)
	return not a1.lifeSapWindup
end

function M.calmHits(bf)
	if type(bf) ~= "table" then
		return
	end

	local v1 = M.x1Now(bf)

	for i, item in ipairs({
		bf.allies or {},
		bf.enemies or {}
	}) do
		for j, item2 in ipairs(item) do
			fn4(item2, "hitFlash", v1, 0.16, fn)
			fn4(item2, "hitShake", v1, 0.18, fn5)
		end
	end
end

function M.cycle(self)
	local v1 = M.level(self) + 1

	if v1 > 3 or v1 == 3 and not M.tripleAllowed(self) then
		v1 = 1
	end

	self.battleFastForward = v1 > 1
	self.battleFastForwardLevel = v1 > 1 and v1 or nil

	require("src.game.run_report").noteOn(self, "speed", v1)

	s1 = v1

	if type(M.onChoice) == "function" then
		M.onChoice(v1)
	end

	return v1
end

return M
