-- Submodule: src.game.combat.escape_cloak

local M = {
	clear = function(bf)
		bf._escapeCloak = nil

		for i, ally in ipairs(bf.allies or {}) do
			ally._escapeCloakUsed, ally._escapeCloakLastHP = nil
			ally._escapeCloakShield, ally._escapeCloakFx, ally._escapeCloakRetreat = nil
		end
	end
}

function M.beginBattle(bf)
	M.clear(bf)

	for i, item in ipairs(bf.ui and bf.ui._itemPurchased or {}) do
		if item.key == "EscapeCloak" then
			local byId = require("src.game.item").getById("50")

			bf._escapeCloak = {
				ratio = require("src.game.item").levelValue(item, "shieldMaxHpRatio", byId.shieldMaxHpRatio),
				threshold = byId.hpThreshold,
				distance = byId.retreatDistance,
				duration = byId.retreatDuration
			}

			break
		end
	end

	for j, ally in ipairs(bf.allies or {}) do
		ally._escapeCloakLastHP = ally.hp
	end
end

function M.hasShield(self)
	return self and self._escapeCloakShield ~= nil and self._escapeCloakShield.hp > 0
end

function M.tryTrigger(self, unit, a1, opts)
	if not unit or unit.isDecoyDummy then
		return false
	end

	local hp = tonumber(unit.hp) or 0
	local maxhp = tonumber(unit.maxhp) or 0

	unit._escapeCloakLastHP = hp

	local escapeCloak = self and self._escapeCloak

	if not escapeCloak or self.mode ~= "battle" or self.gameOver or unit.side ~= "ally" or not unit.alive or unit.dying or unit._escapeCloakUsed or unit._oathHelmStone or unit.isTower or hp <= 0 or maxhp <= 0 or hp > maxhp * escapeCloak.threshold or hp >= (tonumber(a1) or hp) or opts and (opts.hpCost or opts.hpLoss or opts.selfDamage) then
		return false
	end

	unit._escapeCloakUsed = true

	local hp2 = maxhp * escapeCloak.ratio

	unit._escapeCloakShield = {
		t = 1,
		hp = hp2,
		max = hp2
	}

	require("src.game.combat").shield_break.register(self, unit._escapeCloakShield, "EscapeCloak")

	unit._escapeCloakFx = require("src.ui.effects").holy_barrier.newSturdyShieldFX()
	unit.hpbarShowT = math.max(unit.hpbarShowT or 0, 2)

	if not unit._dimensionalPocket then
		unit._escapeCloakRetreat = {
			t = 0,
			distance = escapeCloak.distance,
			duration = escapeCloak.duration,
			facing = unit.facing or 1
		}
	end

	if _G.__slotTriggerItemPanelEffect then
		__slotTriggerItemPanelEffect(self, "EscapeCloak", false)
	end

	return true
end

function M.absorb(self, a1, opts, a2, a3)
	local v1 = math.max(0, tonumber(a1) or 0)

	if not M.hasShield(self) or opts and (opts.hpCost or opts.hpLoss or opts.selfDamage) then
		return v1
	end

	local escapeCloakShield = self._escapeCloakShield
	local hp = math.min(v1, escapeCloakShield.hp)

	escapeCloakShield.hp = escapeCloakShield.hp - hp

	if hp > 0 then
		require("src.game.combat").battle_meter.shieldFrom(self, hp, "item:EscapeCloak")

		self._factionShieldHitT = 0.35

		require("src.ui.effects").holy_barrier.hit(self, false, "_escapeCloakFx")
	end

	if escapeCloakShield.hp <= 0 then
		self._escapeCloakShield = nil

		require("src.game.combat").shield_break.depleted(a2, self, escapeCloakShield, "EscapeCloak", hp, a3, opts)
	end

	return v1 - hp
end

function M.observe(a1, unit)
	return M.tryTrigger(a1, unit, unit._escapeCloakLastHP)
end

function M.update(bf)
	for i, ally in ipairs(bf.allies or {}) do
		if bf.mode ~= "battle" or not ally.alive or ally.dying then
			ally._escapeCloakShield, ally._escapeCloakFx, ally._escapeCloakRetreat = nil
		end
	end
end

function M.retreat(self, unit, a1, a2)
	local escapeCloakRetreat = unit._escapeCloakRetreat

	if not escapeCloakRetreat or self._judgementIntroLockActive or (a1 or 0) <= 0 then
		return
	end

	if unit._spaceWizardExchangeMotion or unit._marshDriveAir or unit._cosmicPressure or unit._caveBasiliskPetrified or unit._oathHelmStone or unit._hellEnforcerExecutionLock or unit._collisionDrive or unit._collisionDrivePassenger or unit._collisionWindup or unit._starJudgeScaleAirborne or unit._venomMawSwallowed then
		return
	end

	if not escapeCloakRetreat.fromX then
		escapeCloakRetreat.fromX, escapeCloakRetreat.y = unit.x or 0, unit.y or 0
		escapeCloakRetreat.toX = math.min(escapeCloakRetreat.fromX, math.max(tonumber(a2) or escapeCloakRetreat.fromX, escapeCloakRetreat.fromX - escapeCloakRetreat.distance))

		require("src.game.bossSkill").cancelStoneActions(unit)

		unit._forceAnim, unit._forceAnimT = nil

		if unit.anim then
			unit.anim.name, unit.anim.frame, unit.anim.t = "walk", 1, 0
		end
	end

	unit._kb, unit._posLerp = nil
	unit.target, unit.pendingTarget, unit.shotPending = nil, nil, false
	unit._suppressAttack = true
	escapeCloakRetreat.t = math.min(escapeCloakRetreat.duration, escapeCloakRetreat.t + math.max(0, a1 or 0))

	local v1 = escapeCloakRetreat.t / escapeCloakRetreat.duration

	unit.x = escapeCloakRetreat.fromX + (escapeCloakRetreat.toX - escapeCloakRetreat.fromX) * (v1 * v1 * (3 - 2 * v1))
	unit.y, unit.facing = escapeCloakRetreat.y, escapeCloakRetreat.facing

	if escapeCloakRetreat.t >= escapeCloakRetreat.duration then
		unit._escapeCloakRetreat = nil
		unit._suppressAttack = nil
	end
end

return M
