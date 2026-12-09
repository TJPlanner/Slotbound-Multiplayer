-- Submodule: src.game.unit_abilities.shadow_step

local M = {
	OUT = 0.4,
	COOLDOWN = 3,
	MAX = 130,
	REACH_MAX = 150,
	REACH_MIN = 60,
	IN = 0.5,
	FX = 1.2,
	GAP = 3
}
local s1 = {
	셰이드 = true,
	["셰이드 (Shade)"] = true,
	Shade = true
}

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and (unit.hp or 1) > 0
end

function M.matches(unit)
	return unit ~= nil and unit.sym == "D" and (tonumber(unit.rank or unit.star) or 1) <= 1 and (s1[unit.subclass] or s1[unit.subclassName] or s1[unit.subclassKey]) == true
end

function M.held(unit)
	return (unit.stunT or 0) > 0 or (unit.fearT or 0) > 0 or (unit.bindingT or 0) > 0 or (unit.rootT or 0) > 0 or (unit._ankleTrapT or 0) > 0 or (unit._gateNetT or 0) > 0 or (unit.freezeT or 0) > 0 or (unit._frostSpikeFreezeT or 0) > 0 or unit._caveBasiliskPetrified or unit._oathHelmStone or unit._cosmicPressure or unit._succubusCharm or unit._wastelandPiperCharm or unit._marshDriveAir or unit._hellEnforcerExecutionLock or unit._spaceWizardExchangeMotion or unit._escapeCloakRetreat or unit._venomMawSwallowed or unit._collisionDrivePassenger or unit._kb or unit._posLerp or unit._dimensionalPocket or rawget(unit, "_dimensionalDuel") or false
end

function M.ready(bf, unit)
	local waveTimeAcc = bf._waveTimeAcc or 0
	local shadowStepAt = unit._shadowStepAt

	return shadowStepAt == nil or waveTimeAcc < shadowStepAt or waveTimeAcc - shadowStepAt >= M.COOLDOWN - 1e-09
end

function M.busy(bf, unit)
	if unit and unit._tunnelBusy and require("src.game.combat").tunnel.busy(bf, unit) then
		return true
	end

	local shadowStep = unit and unit._shadowStep

	if not shadowStep then
		return false
	end

	local waveTimeAcc = bf and bf._waveTimeAcc or 0

	if not isUnitAlive(unit) or waveTimeAcc < shadowStep.at or waveTimeAcc - shadowStep.at > shadowStep.outT + shadowStep.inT + 0.5 or shadowStep.fx.finished then
		unit._shadowStep = nil

		return false
	end

	return true
end

function M.protected(bf, unit)
	if unit and unit._tunnelBusy and require("src.game.combat").tunnel.protected(bf, unit) then
		return true
	end

	local shadowStep = unit and unit._shadowStep

	if not shadowStep or not isUnitAlive(unit) or shadowStep.fx.finished then
		return false
	end

	if bf and not M.busy(bf, unit) then
		return false
	end

	return (shadowStep.fx.t or 0) < shadowStep.outT + shadowStep.inT
end

function M.pose(bf, unit)
	local getUnitAssetForAlly = bf.getUnitAssetForAlly and bf:getUnitAssetForAlly(unit)
	local v1
	local v2

	if bf.entityGroundPoint then
		v1, v2 = bf:entityGroundPoint(unit)
	end

	local v3 = {
		footX = v1 or unit.x or 0,
		footY = v2 or (unit.y or 0) + 16,
		w = unit._bodyColW or 24
	}

	if not getUnitAssetForAlly then
		return v3
	end

	local SpellbladeVortex = require("src.game.projectiles").spellblade_vortex

	v3.x0, v3.y0 = SpellbladeVortex.spritePoint(bf, unit, getUnitAssetForAlly, 0, 0, false)

	local px, py = SpellbladeVortex.spritePoint(bf, unit, getUnitAssetForAlly, 1, 1, false)

	v3.dx, v3.dy = px - v3.x0, py - v3.y0

	local name = unit.anim and unit.anim.name or "idle"

	if not getUnitAssetForAlly.animations or not getUnitAssetForAlly.animations[name] then
		name = "idle"
	end

	local frames = getUnitAssetForAlly.animations and getUnitAssetForAlly.animations[name] and getUnitAssetForAlly.animations[name].frames or 1
	local quads = getUnitAssetForAlly.quads and getUnitAssetForAlly.quads[name]

	v3.asset, v3.quad = getUnitAssetForAlly, quads and quads[math.max(1, math.min(frames, unit.anim and unit.anim.frame or 1))]

	return v3
end

function M.destination(bf, a1, target)
	if not a1._bodyColX or not a1._bodyColW or not target._bodyColX or not target._bodyColW then
		return nil
	end

	local separationBodyDeltaX = require("src.game.combat").separation.bodyDeltaX(a1, target) >= 0 and 1 or -1
	local v1 = target._bodyColX + target._bodyColW * 0.5 - separationBodyDeltaX * ((target._bodyColW + a1._bodyColW) * 0.5 + M.GAP)
	local v2 = (a1.x or 0) + v1 - (a1._bodyColX + a1._bodyColW * 0.5)
	local v3 = target.y or a1.y or 0
	local battle = bf.ui and bf.ui.battle
	local rangeEllipseYScale = math.max(0.1, math.min(1, tonumber(battle and battle.rangeEllipseYScale) or 0.5))
	local v4 = v2 - (a1.x or 0)
	local v5 = v3 - (a1.y or 0)

	if v4 * separationBodyDeltaX < 0 or v4 * v4 + (v5 / rangeEllipseYScale)^2 > M.MAX * M.MAX then
		return nil
	end

	for i, unit in ipairs(bf.enemies or {}) do
		if unit ~= target and unit.isCrystalGuardWall and isUnitAlive(unit) and ((unit.x or 0) - (a1.x or 0)) * ((unit.x or 0) - v2) <= 0 then
			return nil
		end
	end

	local v6, v7 = require("src.game.combat").stage6_rift.clampDestinationToLane(bf, a1, v2, v3)

	if math.abs((v7 or v3) - v3) > 0.5 then
		return nil
	end

	return v2, v3, separationBodyDeltaX
end

local function fn1(unit, a1, a2)
	unit.x, unit.y = unit.x + a1, unit.y + a2

	for i, item in ipairs({
		"colX",
		"_bodyColX"
	}) do
		if unit[item] then
			unit[item] = unit[item] + a1
		end
	end

	for j, item2 in ipairs({
		"colY",
		"_bodyColY"
	}) do
		if unit[item2] then
			unit[item2] = unit[item2] + a2
		end
	end
end

function M.try(bf, unit, target, a1)
	if M.busy(bf, unit) then
		return true
	end

	if not M.matches(unit) or not isUnitAlive(unit) or not isUnitAlive(target) or M.held(unit) or not M.ready(bf, unit) then
		return false
	end

	if not a1 or a1 <= M.REACH_MIN or a1 > M.REACH_MAX then
		return false
	end

	local v1, v2, v3 = M.destination(bf, unit, target)

	if not v1 then
		return false
	end

	local v4 = unit.x
	local v5 = unit.y

	fn1(unit, v1 - v4, v2 - v5)

	local awakeningMeleeContact = bf._awakeningMeleeContact
	local v6 = not awakeningMeleeContact or awakeningMeleeContact(unit, target)
	local v7 = v6 and M.pose(bf, unit)

	fn1(unit, v4 - unit.x, v5 - unit.y)

	if not v6 then
		return false
	end

	unit.facing, unit._walkAnimGraceT = v3

	local waveTimeAcc = bf._waveTimeAcc or 0
	local v8 = {
		t = 0,
		kind = "shadow_step",
		dur = M.FX,
		owner = unit,
		face = v3,
		outT = M.OUT,
		inT = M.IN,
		from = M.pose(bf, unit),
		landX = v7.footX,
		landY = v7.footY
	}

	unit._shadowStepAt = waveTimeAcc
	unit._shadowStep = {
		at = waveTimeAcc,
		target = target,
		toX = v1,
		toY = v2,
		outT = M.OUT,
		inT = M.IN,
		fx = v8
	}
	bf.vfx = bf.vfx or {}
	bf.vfx[#bf.vfx + 1] = v8

	return true
end

function M.track(bf, a1)
	local owner = a1.owner
	local shadowStep = owner and owner._shadowStep

	if not shadowStep or shadowStep.fx ~= a1 then
		return
	end

	if not isUnitAlive(owner) then
		owner._shadowStep = nil

		return
	end

	local elapsed = a1.t or 0

	if not shadowStep.moved and elapsed >= shadowStep.outT then
		shadowStep.moved = true

		local toX = shadowStep.toX
		local toY = shadowStep.toY

		if isUnitAlive(shadowStep.target) then
			local v1, v2 = M.destination(bf, owner, shadowStep.target)

			if v1 then
				toX, toY = v1, v2
			end
		end

		fn1(owner, toX - owner.x, toY - owner.y)

		a1.to = M.pose(bf, owner)
		a1.landX, a1.landY = a1.to.footX, a1.to.footY
	end

	if shadowStep.moved then
		a1.to = M.pose(bf, owner)
	else
		a1.from = M.pose(bf, owner)
	end

	if elapsed >= shadowStep.outT + shadowStep.inT then
		owner._shadowStep = nil
	end
end

return M
