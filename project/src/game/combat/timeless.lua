-- Submodule: src.game.combat.timeless

local M = {
	LOCKOUT = 2
}

local function fn1(bf)
	return tonumber(bf and bf._waveTimeAcc) or 0
end

local function fn2(a1, opts)
	if a1.isPoison or a1.isFirebreatherBurn or a1.isDamageOverTime then
		return false
	end

	opts = opts or {}

	return not opts.dot and not opts.burn and not opts.burning and not opts.poison and not opts.stingerPoison and not opts.bleed and not opts.damageOverTime and not opts.indirect and not opts.awakeningDamage and not opts.hpCost and not opts.hpLoss and not opts.selfDamage and opts.directDamage ~= false
end

function M.beginBattle(self)
	self._timelessBattle = (self._timelessBattle or 0) + 1
	self._timelessEndCooldown, self._timelessLockUntil = nil
end

function M.roll(bf, a1, opts, a2)
	if not bf or not a1 or (bf.timeStopT or 0) > 0 or not fn2(a1, opts) then
		return false
	end

	if a1._timelessBattle ~= bf._timelessBattle then
		a1._timelessBattle, a1._timelessICD, a1._timelessRollStep = bf._timelessBattle
	end

	local v1 = fn1(bf)

	if v1 < (a1._timelessICD or 0) or v1 < (bf._timelessLockUntil or 0) then
		return false
	end

	local geoEpoch = bf._geoEpoch

	if geoEpoch ~= nil and a1._timelessRollStep == geoEpoch then
		return false
	end

	a1._timelessRollStep = geoEpoch

	return love.math.random() < (tonumber(a2) or 0)
end

function M.started(self, source, a1)
	source._timelessICD = math.huge
	self._timelessEndCooldown = {
		source = source,
		icd = a1
	}
end

function M.ended(bf)
	local v1 = fn1(bf)
	local timelessEndCooldown = bf._timelessEndCooldown

	if timelessEndCooldown and timelessEndCooldown.source then
		timelessEndCooldown.source._timelessICD = v1 + (tonumber(timelessEndCooldown.icd) or 0)
	end

	bf._timelessEndCooldown = nil
	bf._timelessLockUntil = v1 + M.LOCKOUT
end

return M
