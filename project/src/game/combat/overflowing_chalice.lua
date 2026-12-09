-- Submodule: src.game.combat.overflowing_chalice

local shield_break = require("src.game.combat.shield_break")

local M = {
	DURATION = 5,
	HOLD = 2,
	RATE = 0.08,
	CAP = 0.15
}

local function fn1(a1)
	return tonumber(a1 and a1._waveTimeAcc) or 0
end

local function fn2(a1)
	for i, item in ipairs(a1 and a1.ui and a1.ui._itemPurchased or {}) do
		if item.key == "OverflowingChalice" or tostring(item.id) == "23" then
			return item
		end
	end
end

M.owned = fn2

function M.hasShield(self)
	return self ~= nil and self._chaliceShield ~= nil and self._chaliceShield.hp > 0
end

local function isUnitAlive(unit)
	return unit and unit.side == "ally" and unit.alive and not unit.dying and not unit.isDecoyDummy and not unit.isTower and not unit.isGuardianGolem and not unit.isUndyingSoul and (tonumber(unit.maxhp) or 0) > 0
end

function M.beginBattle(bf)
	for i, ally in ipairs(bf.allies or {}) do
		ally._chaliceShield, ally._chaliceBudget, ally._chaliceHurtUntil = nil
	end
end

function M.held(a1, unit)
	local chaliceHurtUntil = unit._chaliceHurtUntil
	local v1 = fn1(a1)

	return chaliceHurtUntil ~= nil and v1 < chaliceHurtUntil and chaliceHurtUntil - v1 <= M.HOLD
end

function M.onOverflow(self, unit, a1)
	local v1 = fn2(self)

	a1 = tonumber(a1) or 0

	if not v1 or self.mode ~= "battle" or not (a1 > 0) or not isUnitAlive(unit) then
		return 0
	end

	local Item = require("src.game.item")
	local byId = Item.getById("23") or v1
	local v2 = tonumber(Item.levelValue(v1, "overflowRatio", byId.overflowRatio or 0.75)) or 0
	local maxhp = tonumber(unit.maxhp) or 0
	local chaliceShield = unit._chaliceShield
	local chaliceBudget = unit._chaliceBudget

	if chaliceBudget == nil then
		chaliceBudget = maxhp * M.RATE
	end

	local CAP = math.min(a1 * v2, chaliceBudget, maxhp * M.CAP - (chaliceShield and chaliceShield.hp or 0))

	if chaliceShield then
		chaliceShield.t = M.DURATION
	end

	if CAP <= 0 or M.held(self, unit) then
		return 0
	end

	unit._chaliceBudget = chaliceBudget - CAP

	if not chaliceShield then
		chaliceShield = {
			hp = 0,
			max = 0,
			t = M.DURATION
		}

		shield_break.register(self, chaliceShield, "Chalice")

		unit._chaliceShield = chaliceShield

		if not unit._chaliceFx then
			unit._chaliceFx = require("src.ui.effects").holy_barrier.newSturdyShieldFX()
		end
	end

	chaliceShield.hp = chaliceShield.hp + CAP
	chaliceShield.max = math.max(chaliceShield.max, chaliceShield.hp)
	chaliceShield.t = M.DURATION
	unit.hpbarShowT = math.max(unit.hpbarShowT or 0, 1.2)

	return CAP, v2 > 0 and math.min(a1, CAP / v2) or 0
end

function M.update(bf, dt)
	dt = math.max(0, tonumber(dt) or 0)

	for i, ally in ipairs(bf and bf.allies or {}) do
		if ally._chaliceShield or ally._chaliceBudget then
			if bf.mode ~= "battle" or not ally.alive or ally.dying then
				ally._chaliceShield, ally._chaliceBudget = nil
			else
				local maxhp = tonumber(ally.maxhp) or 0

				if ally._chaliceBudget then
					ally._chaliceBudget = math.min(maxhp * M.RATE, ally._chaliceBudget + maxhp * M.RATE * dt)
				end

				local chaliceShield = ally._chaliceShield

				if chaliceShield then
					chaliceShield.t = chaliceShield.t - dt

					if chaliceShield.t <= 0 or chaliceShield.hp <= 0 then
						ally._chaliceShield = nil
					end
				end
			end
		end
	end
end

function M.markHurt(a1, a2, a3, opts)
	if opts and (opts.hpCost or opts.hpLoss or opts.selfDamage) then
		return
	end

	if (tonumber(a3) or 0) > 0 and a2 and a1 and fn2(a1) then
		a2._chaliceHurtUntil = fn1(a1) + M.HOLD
	end
end

function M.absorb(self, a1, opts, a2, a3)
	local v1 = math.max(0, tonumber(a1) or 0)

	if opts and (opts.hpCost or opts.hpLoss or opts.selfDamage) then
		return v1
	end

	M.markHurt(a2, self, v1, opts)

	if not M.hasShield(self) then
		return v1
	end

	local chaliceShield = self._chaliceShield
	local hp = math.min(v1, chaliceShield.hp)

	chaliceShield.hp = chaliceShield.hp - hp

	if hp > 0 then
		require("src.game.combat").battle_meter.shieldFrom(self, hp, "item:OverflowingChalice")

		self._factionShieldHitT = 0.35

		require("src.ui.effects").holy_barrier.hit(self, false, "_chaliceFx")
	end

	if chaliceShield.hp <= 0 then
		self._chaliceShield = nil

		shield_break.depleted(a2, self, chaliceShield, "Chalice", hp, a3, opts)
	end

	return v1 - hp
end

return M
