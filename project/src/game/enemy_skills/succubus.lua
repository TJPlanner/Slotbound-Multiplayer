-- Submodule: src.game.enemy_skills.succubus

local M = {}
local Power = require("src.game.power")
local s1 = 7
local s2 = 1.2
local s3 = 1
local s4 = 6
local s5 = 5
local s6 = 0.12
local s7 = s4 * s6

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and (tonumber(unit.hp) or 0) > 0
end

local function fn1(ally)
	for k, v in pairs(ally and ally.imprints or {}) do
		if v and v.id == "timeless" then
			return true
		end
	end

	return false
end

local function fn2(bf, ally)
	return bf and (tonumber(bf.timeStopT) or 0) > 0 and not fn1(ally)
end

local function fn3(unit, a1, a2)
	if not unit or not unit.anim then
		return
	end

	if unit.anim.name ~= a1 then
		unit.anim.name = a1
		unit.anim.frame = 1
		unit.anim.t = 0
	end

	if a2 ~= nil then
		unit.anim.frame = math.max(1, math.floor(tonumber(a2) or 1))
		unit.anim.t = 0
	end
end

local function fn4(unit, target)
	if not unit or not target then
		return
	end

	local v1 = (tonumber(target.x) or 0) - (tonumber(unit.x) or 0)

	if math.abs(v1) > 0.05 then
		unit.facing = v1 >= 0 and 1 or -1
	end
end

local function canCastSkill(unit)
	return unit and ((tonumber(unit.stunT) or 0) > 0 or (tonumber(unit.fearT) or 0) > 0 or (tonumber(unit.bindingT) or 0) > 0 or unit._kb ~= nil)
end

local function fn5(unit)
	if not unit then
		return
	end

	local list = {}

	for k, v in pairs(unit) do
		if type(k) == "string" and string.sub(k, 1, 8) == "_pending" then
			list[#list + 1] = k
		end
	end

	for i, item in ipairs(list) do
		unit[item] = nil
	end

	unit.target = nil
	unit.pendingTarget = nil
	unit.shotPending = false
	unit._meleeLoop = false
	unit._casting = false
end

local function fn6(a1)
	return math.max(1, tonumber(a1 and (a1._bodyColW or a1._visWidth)) or 16)
end

local function fn7(owner, ally, succubusCharm)
	local v1 = tonumber(owner and owner.x) or 0
	local v2 = tonumber(owner and owner.y) or 0
	local v3 = tonumber(ally and ally.x) or 0
	local approachSide = tonumber(succubusCharm and succubusCharm.approachSide)

	if approachSide ~= -1 and approachSide ~= 1 then
		approachSide = v1 <= v3 and 1 or -1

		if succubusCharm then
			succubusCharm.approachSide = approachSide
		end
	end

	local succubusCharmFrontGap = math.max(0, tonumber(owner and owner.succubusCharmFrontGap) or s3)

	return v1 + approachSide * ((fn6(owner) + fn6(ally)) * 0.5 + succubusCharmFrontGap), v2, approachSide
end

function M.matches(unit)
	if not unit then
		return false
	end

	local kind = tostring(unit.kind or "")
	local skin = tostring(unit.skin or "")

	return kind == "Succubus" or kind == "서큐버스" or kind == "서큐버스 (Succubus)" or skin == "Succubus" or skin == "서큐버스 (Succubus)"
end

function M.currentPower(target)
	if not target then
		return 0
	end

	if Power and Power.combatPower then
		local v1 = Power.combatPower(target)

		if tonumber(v1) then
			return math.max(0, tonumber(v1))
		end
	end

	return math.max(0, tonumber(target.power or target._powerRaw or target.fixedPower) or 0)
end

function M.canCharm(target, owner)
	return isUnitAlive(target) and not target.isUndyingSoul and not target._venomMawSwallowed and not target._caveBasiliskPetrified and not target._oathHelmStone and not target._wastelandPiperCharm and not target._succubusCharm and (not owner or not require("src.game.unit_abilities").dimensional_duel.separated(nil, owner, target))
end

function M.createWhipHit(unit, target)
	if not M.matches(unit) or not target then
		return nil
	end

	return {
		succubusWhip = true,
		triggerFrame = 5,
		anim = "attack",
		target = target,
		dmg = math.max(0, tonumber(unit.dmg) or 0)
	}
end

function M.applyWhipKnockback(unit, unit2)
	if not M.matches(unit) or not isUnitAlive(unit2) then
		return false
	end

	if require("src.game.unit_abilities").dimensional_duel.separated(nil, unit, unit2) then
		return false
	end

	local v1 = (tonumber(unit2.x) or 0) - (tonumber(unit.x) or 0)
	local v2

	if math.abs(v1) > 0.05 then
		v2 = v1 >= 0 and 1 or -1
	else
		v2 = (tonumber(unit.facing) or -1) >= 0 and 1 or -1
	end

	local succubusWhipKnockbackSpeed = math.max(0, tonumber(unit.succubusWhipKnockbackSpeed) or 36)
	local succubusWhipKnockbackDur = math.max(0.01, tonumber(unit.succubusWhipKnockbackDur) or 0.14)
	local kb = unit2._kb

	unit2._kb = {
		t = 0,
		vx = (tonumber(kb and kb.vx) or 0) + v2 * succubusWhipKnockbackSpeed,
		vy = tonumber(kb and kb.vy) or 0,
		dur = math.max(succubusWhipKnockbackDur, tonumber(kb and kb.dur) or 0)
	}

	return true
end

function M.findHighestPowerAlly(unit, a1)
	local v1
	local v2
	local v3
	local v4

	for i, target in ipairs(a1 or {}) do
		if M.canCharm(target, unit) then
			local v5 = M.currentPower(target)
			local v6 = (tonumber(target.x) or 0) - (tonumber(unit and unit.x) or 0)
			local v7 = (tonumber(target.y) or 0) - (tonumber(unit and unit.y) or 0)
			local distSq = v6 * v6 + v7 * v7

			if not v1 or v2 < v5 or v5 == v2 and distSq < v3 or v5 == v2 and distSq == v3 and i < v4 then
				v1 = target
				v2 = v5
				v3 = distSq
				v4 = i
			end
		end
	end

	return v1, v2 or 0
end

function M.releaseCharm(ally)
	local succubusCharm = ally and ally._succubusCharm

	if not succubusCharm then
		return false
	end

	local owner = succubusCharm.owner

	ally._succubusCharm = nil

	fn5(ally)

	ally._forceRetarget = true

	if not ally._wastelandPiperCharm and not ally._caveBasiliskPetrified and not ally._oathHelmStone and not ally._marshDriveAir then
		ally._suppressAttack = nil
	end

	if owner and owner._succubusCharmedTarget == ally then
		owner._succubusCharmedTarget = nil
	end

	if isUnitAlive(ally) then
		fn3(ally, "idle")
	end

	return true
end

function M.applyCharm(owner, target, a1)
	if not M.matches(owner) or not M.canCharm(target, owner) then
		return false
	end

	if owner._succubusCharmedTarget then
		M.releaseCharm(owner._succubusCharmedTarget)
	end

	fn5(target)

	target._succubusCharm = {
		t = 0,
		owner = owner,
		duration = math.max(0.1, tonumber(a1) or s2),
		approachSide = (tonumber(target.x) or 0) >= (tonumber(owner.x) or 0) and 1 or -1
	}
	target._suppressAttack = true
	target.hpbarShowT = math.max(tonumber(target.hpbarShowT) or 0, math.max(0.1, tonumber(a1) or s2))
	owner._succubusCharmedTarget = target

	require("src.game.combat").spitecap.onDebuff(target, nil, "_succubusCharm")
	fn3(target, "walk")
	require("src.game.combat").piper_mask.guard(target)

	return true
end

local function fn8(unit, target)
	if not M.matches(unit) or not M.canCharm(target, unit) then
		return false
	end

	fn5(unit)

	unit._succubusCharmState = {
		t = 0,
		applied = false,
		target = target
	}
	unit._bossSkillBusy = true
	unit._bossSkillManualAnim = true

	fn4(unit, target)
	fn3(unit, "attack2", 1)

	return true
end

local function fn9(unit)
	if not unit then
		return
	end

	unit._succubusCharmState = nil
	unit._succubusCharmRecovery = nil
	unit._bossSkillBusy = nil
	unit._bossSkillManualAnim = nil

	fn5(unit)

	if isUnitAlive(unit) then
		fn3(unit, "idle", 1)
	end
end

function M.update(bf, unit, a1, a2, a3, a4)
	if not M.matches(unit) or not isUnitAlive(unit) then
		return false
	end

	local v1 = math.max(0, tonumber(a1) or 0)
	local succubusCharmCd = math.max(0.1, tonumber(unit.succubusCharmCd) or s1)

	unit._succubusCharmClock = tonumber(unit._succubusCharmClock) or 0
	unit._succubusCharmNext = tonumber(unit._succubusCharmNext) or math.max(0.1, tonumber(unit.succubusCharmFirstDelay) or succubusCharmCd)

	if a4 then
		unit._succubusCharmClock = unit._succubusCharmClock + v1
	end

	if unit._succubusCharmRecovery then
		unit._succubusCharmRecovery = nil
		unit._bossSkillBusy = nil
		unit._bossSkillManualAnim = nil

		return false
	end

	local succubusCharmState = unit._succubusCharmState

	if succubusCharmState then
		unit._bossSkillBusy = true
		unit._bossSkillManualAnim = true

		fn5(unit)

		if canCastSkill(unit) then
			fn9(unit)

			return false
		end

		if a4 then
			succubusCharmState.t = (tonumber(succubusCharmState.t) or 0) + v1

			local v2 = math.min(s4, math.max(1, math.floor(succubusCharmState.t / s6 + 1e-06) + 1))
			local target = succubusCharmState.target

			if M.canCharm(target, unit) then
				fn4(unit, target)
			end

			fn3(unit, "attack2", v2)

			if not succubusCharmState.applied and v2 >= s5 then
				if not M.canCharm(target, unit) then
					target = M.findHighestPowerAlly(unit, bf and bf.allies)
					succubusCharmState.target = target
				end

				succubusCharmState.applied = true

				if target then
					fn4(unit, target)
					M.applyCharm(unit, target, tonumber(unit.succubusCharmDur) or s2)
				end
			end

			if succubusCharmState.t >= s7 then
				unit._succubusCharmState = nil
				unit._succubusCharmRecovery = true
				unit._bossSkillBusy = true
				unit._bossSkillManualAnim = nil

				fn3(unit, "idle", 1)
			end
		end

		return true
	end

	unit._bossSkillBusy = nil
	unit._bossSkillManualAnim = nil

	if a4 and unit._succubusCharmClock >= unit._succubusCharmNext then
		local highestPowerAlly = M.findHighestPowerAlly(unit, bf and bf.allies)

		if highestPowerAlly and fn8(unit, highestPowerAlly) then
			unit._succubusCharmNext = unit._succubusCharmClock + succubusCharmCd

			return true
		end

		unit._succubusCharmNext = unit._succubusCharmClock + succubusCharmCd
	end

	return false
end

function M.updateWorld(bf, a1)
	if not bf then
		return
	end

	local v1 = math.max(0, tonumber(a1) or 0)

	for i, unit in ipairs(bf.allies or {}) do
		local succubusCharm = unit._succubusCharm

		if succubusCharm then
			local owner = succubusCharm.owner

			if not isUnitAlive(unit) or not isUnitAlive(owner) or not M.matches(owner) or unit._venomMawSwallowed then
				M.releaseCharm(unit)
			elseif not fn2(bf, unit) then
				succubusCharm.t = (tonumber(succubusCharm.t) or 0) + v1

				fn5(unit)

				unit._suppressAttack = true

				if succubusCharm.t >= (tonumber(succubusCharm.duration) or s2) then
					M.releaseCharm(unit)
				else
					local v2, v3, v4 = fn7(owner, unit, succubusCharm)
					local v5 = v2 - (tonumber(unit.x) or 0)
					local v6 = v3 - (tonumber(unit.y) or 0)
					local dist = math.sqrt(v5 * v5 + v6 * v6)

					if dist > 0.001 then
						local speed = math.max(0, tonumber(unit.speed) or 30)
						local v7 = math.min(dist, speed * v1)

						unit.x = (tonumber(unit.x) or 0) + v5 / dist * v7
						unit.y = (tonumber(unit.y) or 0) + v6 / dist * v7
						unit.facing = v4 < 0 and 1 or -1

						if not (dist <= v7 + 0.001) then
							fn3(unit, "walk")
						else
							unit.x = v2
							unit.y = v3

							fn3(unit, "idle")
						end
					else
						unit.x = v2
						unit.y = v3
						unit.facing = v4 < 0 and 1 or -1

						fn3(unit, "idle")
					end
				end
			end
		end
	end
end

function M.releaseOnDeath(self)
	if not self then
		return
	end

	self._succubusCharmState = nil
	self._succubusCharmRecovery = nil
	self._bossSkillBusy = nil
	self._bossSkillManualAnim = nil

	if self._succubusCharmedTarget then
		M.releaseCharm(self._succubusCharmedTarget)
	end
end

M.constants = {
	INTERVAL = s1,
	DURATION = s2,
	FRONT_GAP = s3,
	CHARM_ANIM_FRAMES = s4,
	CHARM_TRIGGER_FRAME = s5,
	CHARM_FRAME_DURATION = s6
}

return M
