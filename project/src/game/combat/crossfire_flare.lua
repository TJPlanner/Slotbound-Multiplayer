-- Submodule: src.game.combat.crossfire_flare

local M = {}

local function isUnitAlive(unit)
	return unit and unit.side == "ally" and unit.alive and not unit.dying and (unit.hp or 0) > 0 and not unit.isSummon and not unit.isShadowMinion and not unit.isFireSpirit and not unit.isUndyingSoul and not unit.isTower and not unit.isClone and not unit._succubusCharm and not unit._wastelandPiperCharm
end

function M.beginBattle(bf)
	bf._crossfireFlare, bf._crossfireDamageContext = nil

	for i, ally in ipairs(bf.allies or {}) do
		ally._crossfireAttackMotion = nil
	end

	for j, enemy in ipairs(bf.enemies or {}) do
		enemy._crossfireKillCounted, enemy._crossfireDeferred, enemy._crossfireDirectCredit = nil
	end

	local v1

	for k, item in ipairs(bf.ui and bf.ui._itemPurchased or {}) do
		if item.key == "CrossfireFlare" then
			v1 = math.min(v1 or math.huge, require("src.game.item").levelValue(item, "triggerInterval", item.triggerInterval or {
				4,
				3
			}))
		end
	end

	if not v1 then
		return
	end

	local v2 = {
		readyAt = 0,
		interval = v1,
		members = {}
	}

	bf._crossfireFlare = v2

	for i2, unit in ipairs(bf.allies or {}) do
		if isUnitAlive(unit) then
			v2.members[unit] = {
				ranged = unit.role == "archer" or unit.role == "mage" or (unit.distance or 0) >= 70,
				atk = tonumber(unit.dmg) or 0,
				canBasic = not unit.skill or unit.skill.kind ~= "SavageTusk" and unit.skill.kind ~= "MountainRoar"
			}
		end
	end
end

local function fn1(bf, a1)
	local v1
	local v2

	for i, unit in ipairs(bf.allies or {}) do
		local members = bf._crossfireFlare.members[unit]

		if members and members.canBasic and members.ranged == a1 and isUnitAlive(unit) and (not v1 or v2 < members.atk) then
			v1, v2 = unit, members.atk
		end
	end

	return v1
end

function M.onDeath(bf, unit)
	local crossfireFlare = bf._crossfireFlare
	local crossfireDirectCredit = unit and unit._crossfireDirectCredit or bf._crossfireDamageContext

	if not crossfireFlare or bf.mode ~= "battle" or bf.gameOver or not crossfireDirectCredit or crossfireDirectCredit.blocked or not unit or unit.side ~= "enemy" or (unit.hp or 1) > 0 or unit._crossfireKillCounted then
		return
	end

	unit._crossfireKillCounted = true

	local source = crossfireFlare.members[crossfireDirectCredit.source]

	if not source or crossfireDirectCredit.source._succubusCharm or crossfireDirectCredit.source._wastelandPiperCharm or crossfireFlare.pending or (bf._waveTimeAcc or 0) + 1e-09 < crossfireFlare.readyAt then
		return
	end

	local unit2 = fn1(bf, not source.ranged)

	if unit2 then
		crossfireFlare.pending = {
			unit = unit2,
			ranged = not source.ranged
		}
	end
end

function M.wrapDamage(bf, fn)
	return function(unit, a1, source, a2, opts)
		if not bf._crossfireFlare then
			return fn(unit, a1, source, a2, opts)
		end

		local crossfireDamageContext = bf._crossfireDamageContext
		local v1 = {
			source = source,
			blocked = crossfireDamageContext and crossfireDamageContext.blocked or not bf._crossfireFlare.members[source] or opts and (opts.crossfireAttack or opts.itemDamage or opts.fromItem) or false
		}

		if opts and opts.crossfireDeferred then
			v1 = opts.crossfireDeferred
		end

		bf._crossfireDamageContext = v1

		local v2 = fn(unit, a1, source, a2, opts)

		if unit and (bf.timeStopT or 0) > 0 and not unit._crossfireDeferred and (unit._storedDamage or 0) > 0 and (unit.hp or 0) <= unit._storedDamage then
			unit._crossfireDeferred = v1
		end

		bf._crossfireDamageContext = crossfireDamageContext

		return v2
	end
end

function M.creditDirectDamage(bf, target, damage)
	if not bf._crossfireFlare or not damage then
		return
	end

	if (bf.timeStopT or 0) > 0 then
		if not target._crossfireDeferred and (target._storedDamage or 0) >= (target.hp or 0) then
			target._crossfireDeferred = damage
		end
	elseif (target.hp or 0) <= 0 then
		target._crossfireDirectCredit = damage
	end
end

function M.hasPending(bf, unit)
	local crossfireFlare = bf._crossfireFlare

	if not crossfireFlare or not crossfireFlare.pending then
		return false
	end

	if not isUnitAlive(crossfireFlare.pending.unit) then
		crossfireFlare.pending.unit = fn1(bf, crossfireFlare.pending.ranged)
	end

	return crossfireFlare.pending.unit == unit
end

function M.select(bf, unit, a1, fn)
	if bf.mode ~= "battle" or bf.gameOver or not M.hasPending(bf, unit) then
		return nil
	end

	if unit._casting or unit._forceAnim or unit.shotPending or unit._volleyFollowup or unit._suppressAttack or unit._oathHelmStone or unit._caveBasiliskPetrified or (unit.stunT or 0) > 0 or unit.skill and unit.skill.state == "active" then
		return nil
	end

	local name = unit.anim and unit.anim.name

	if name and name ~= "idle" and name ~= "walk" then
		return nil
	end

	if a1 and fn(a1) then
		return a1
	end

	for i, enemy in ipairs(bf.enemies or {}) do
		if fn(enemy) then
			return enemy
		end
	end
end

function M.commit(bf, unit)
	if not M.hasPending(bf, unit) then
		return false
	end

	local crossfireFlare = bf._crossfireFlare

	crossfireFlare.pending, crossfireFlare.readyAt = nil, (bf._waveTimeAcc or 0) + crossfireFlare.interval

	if _G.__slotTriggerItemPanelEffect then
		__slotTriggerItemPanelEffect(bf, "CrossfireFlare", true)
	end

	return true
end

return M
