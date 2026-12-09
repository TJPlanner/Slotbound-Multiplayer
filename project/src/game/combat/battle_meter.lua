-- Submodule: src.game.combat.battle_meter

local M = {
	reset = function(a1)
		a1._battleTaken, a1._battleTakenShield = 0, 0
		a1._battleShieldSrc, a1._battleShieldFrom = nil
		a1._battleHealed, a1._battleHealedItem, a1._battleHealedItemBy = 0, 0
		a1._battleHealSrc, a1._battleHealTo = nil
		a1._battleKills = 0
	end
}

local function fn1(unit)
	return unit and unit.side == "ally" and not unit.isShadowMinion and not unit.isGuardianGolem and not unit.isDecoyDummy
end

function M.shielded(unit, a1)
	a1 = tonumber(a1) or 0

	if a1 > 0 and fn1(unit) then
		unit._battleTakenShield = (unit._battleTakenShield or 0) + a1
	end
end

function M.shieldFrom(unit, a1, a2, a3)
	a1 = tonumber(a1) or 0

	if a1 <= 0 or not fn1(unit) then
		return
	end

	if type(a3) == "table" and a3 ~= unit then
		local battleShieldFrom = unit._battleShieldFrom or {}

		unit._battleShieldFrom = battleShieldFrom
		battleShieldFrom[a3] = (battleShieldFrom[a3] or 0) + a1
	else
		local battleShieldSrc = unit._battleShieldSrc or {}

		unit._battleShieldSrc = battleShieldSrc
		a2 = a2 or "other"
		battleShieldSrc[a2] = (battleShieldSrc[a2] or 0) + a1
	end
end

function M.hit(unit, a1, a2)
	local v1 = math.min(math.max(0, tonumber(a2) or 0), math.max(0, tonumber(a1) or 0))

	if v1 > 0 and fn1(unit) then
		unit._battleTaken = (unit._battleTaken or 0) + v1
	end
end

function M.healed(unit, a1, a2, a3, a4)
	a1 = tonumber(a1) or 0

	if a1 <= 0 or not fn1(unit) then
		return
	end

	unit._battleHealed = (unit._battleHealed or 0) + a1

	if a2 then
		unit._battleHealedItem = (unit._battleHealedItem or 0) + a1
		unit._battleHealedItemBy = unit._battleHealedItemBy or {}
		unit._battleHealedItemBy[a2] = (unit._battleHealedItemBy[a2] or 0) + a1
	end

	local v1 = a2 and "item:" .. tostring(a2) or a3 or "skill"
	local battleHealSrc = unit._battleHealSrc or {}

	unit._battleHealSrc = battleHealSrc
	battleHealSrc[v1] = (battleHealSrc[v1] or 0) + a1
	a4 = type(a4) == "table" and a4 or unit

	local battleHealTo = unit._battleHealTo or {}

	unit._battleHealTo = battleHealTo
	battleHealTo[a4] = (battleHealTo[a4] or 0) + a1
end

function M.kill(bf, a1)
	if a1.isStructure or a1.isTower or a1.isCrystalGuardWall or a1.isHusk then
		return
	end

	local killCredit = a1._killCredit

	if killCredit == nil and a1._twinStarHealth then
		killCredit = a1._twinStarHealth._killCredit
	end

	if not fn1(killCredit) then
		return
	end

	killCredit._battleKills = (killCredit._battleKills or 0) + 1

	local rosterIndex = killCredit.rosterIndex and bf.rosterUnits and bf.rosterUnits[killCredit.rosterIndex] or killCredit

	rosterIndex.runKills = (rosterIndex.runKills or 0) + 1
end

function M.fill(self, a1)
	local function fn2(a2)
		return math.max(0, math.floor((tonumber(a2) or 0) + 0.5))
	end

	self.kills, self.runKills = fn2(a1._battleKills), fn2((self.unit or a1).runKills)
	self.taken, self.takenShield = fn2(a1._battleTaken), fn2(a1._battleTakenShield)
	self.shieldSrc, self.shieldFrom = a1._battleShieldSrc, a1._battleShieldFrom
	self.healed, self.healedItem, self.healedItemBy = fn2(a1._battleHealed), fn2(a1._battleHealedItem), a1._battleHealedItemBy
	self.healSrc, self.healTo = a1._battleHealSrc, a1._battleHealTo

	return self
end

return M
