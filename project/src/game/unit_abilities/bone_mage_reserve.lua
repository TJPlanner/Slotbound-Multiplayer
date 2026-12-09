-- Submodule: src.game.unit_abilities.bone_mage_reserve

local M = {
	maxAmmo = 3,
	burstGap = 0.12,
	matches = function(a1)
		return require("src.game.projectiles").gunslinger_bullet.isBoneMage(a1)
	end,
	state = function(a1)
		local boneMageReserve = a1._boneMageReserve

		if not boneMageReserve then
			boneMageReserve = {
				rewind = false,
				burst = false,
				engaged = false,
				followup = false,
				count = 0
			}
			a1._boneMageReserve = boneMageReserve
		end

		return boneMageReserve
	end,
	blocked = function(unit)
		return not unit or unit.alive == false or unit.dying or (unit.hp or 1) <= 0 or (unit.stunT or 0) > 0 or (unit.fearT or 0) > 0 or unit._wastelandPiperCharm or unit._succubusCharm or unit._cosmicPressure or unit._caveBasiliskPetrified or unit._oathHelmStone or unit._venomMawSwallowed or unit._marshDriveAir or unit._spaceWizardExchangeMotion or unit._hellEnforcerExecutionLock or unit._suppressAttack or unit._forceAnim or unit._casting
	end,
	target = function(bf, a1, fn, distFn, fn2)
		local anchoredStanceRange = require("src.game.combat").anchored_stance.range(a1) + 1
		local v1
		local v2 = anchoredStanceRange * anchoredStanceRange

		for i, enemy in ipairs(bf.enemies or {}) do
			if fn(enemy, a1, bf) and (not fn2 or fn2(bf, a1, enemy)) then
				local v3 = distFn(a1, enemy)

				if v3 <= v2 then
					v1, v2 = enemy, v3
				end
			end
		end

		return v1
	end
}

function M.update(self, a1, a2, a3, a4, a5, a6)
	if not M.matches(a1) then
		return
	end

	local state = M.state(a1)

	if state.burst and not a1.shotPending then
		state.burst, state.rewind, state.followup = false, false, false
	end

	if self.mode ~= "battle" or a6 or a2 <= 0 or M.blocked(a1) or not state.engaged or a1.shotPending or state.burst or state.count >= M.maxAmmo then
		return
	end

	if M.target(self, a1, a3, a4, a5) then
		return
	end

	if (a1.coolTicks or 0) <= 0 then
		state.count = state.count + 1
		a1.coolTicks = math.max(1, state.periodTicks or a1.atkTicks or 48)
	end
end

function M.ready(self)
	return M.matches(self) and self._boneMageReserve and self._boneMageReserve.count > 0 and not self.shotPending and not M.blocked(self)
end

function M.begin(self)
	if not M.matches(self) then
		return
	end

	local state = M.state(self)

	state.burst = state.count > 0
	state.rewind, state.followup = false, false
	state.periodTicks = math.max(1, self.coolTicks or self.atkTicks or 48)
end

function M.released(self, a1)
	if not M.matches(self) or a1 then
		return
	end

	local state = M.state(self)

	state.engaged = true

	if not state.burst then
		return
	end

	state.count = math.max(0, state.count - 1)

	if not (state.count > 0) then
		state.burst, state.followup = false, false
		self.coolTicks = state.periodTicks or self.atkTicks or 48
	else
		state.rewind = true
	end
end

function M.prepare(a1, unit, a2, a3, a4, a5)
	local boneMageReserve = unit._boneMageReserve

	if not boneMageReserve or not boneMageReserve.rewind then
		return
	end

	if a5 then
		return
	end

	boneMageReserve.rewind = false

	if M.blocked(unit) or not unit.shotPending or not unit.anim or unit.anim.name ~= "attack" then
		boneMageReserve.burst, boneMageReserve.followup = false, false
		unit.shotPending = false

		return
	end

	local v1 = M.target(a1, unit, a2, a3, a4)

	if not v1 then
		boneMageReserve.burst, boneMageReserve.followup = false, false
		unit.shotPending = false
		unit.pendingTarget = nil

		return
	end

	unit.pendingTarget = v1
	unit._attackFacing = (v1.x or 0) >= (unit.x or 0) and 1 or -1
	unit.facing = unit._attackFacing
	unit.anim.frame, unit.anim.t = 3, 0
	boneMageReserve.followup = true

	require("src.game.awakening").basicStart(a1, unit, v1)
end

function M.releaseTarget(a1, unit, a2, fn, distFn, fn2)
	local boneMageReserve = unit._boneMageReserve

	if not boneMageReserve or not boneMageReserve.burst or unit._isVolleyShot then
		return a2
	end

	local anchoredStanceRange = require("src.game.combat").anchored_stance.range(unit) + 1

	if not M.blocked(unit) then
		if a2 and fn(a2, unit, a1) and (not fn2 or fn2(a1, unit, a2)) and distFn(unit, a2) <= anchoredStanceRange * anchoredStanceRange then
			return a2
		end

		a2 = M.target(a1, unit, fn, distFn, fn2)

		if a2 then
			unit._attackFacing = (a2.x or 0) >= (unit.x or 0) and 1 or -1
			unit.facing = unit._attackFacing

			return a2
		end
	end

	boneMageReserve.burst, boneMageReserve.rewind, boneMageReserve.followup = false, false, false
	unit.pendingTarget = nil

	return nil
end

function M.animation(unit, a1, a2)
	local boneMageReserve = unit._boneMageReserve

	if boneMageReserve and boneMageReserve.followup and unit.anim and unit.anim.name == "attack" and unit.anim.frame == 3 then
		return M.burstGap, 1
	end

	return a1, a2
end

function M.pending(self)
	local boneMageReserve = self._boneMageReserve

	return boneMageReserve and boneMageReserve.rewind or false
end

return M
