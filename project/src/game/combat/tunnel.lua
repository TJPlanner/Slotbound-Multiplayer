-- Submodule: src.game.combat.tunnel

local stage6_rift = require("src.game.combat.stage6_rift")
local wooden_watchtower = require("src.game.combat.wooden_watchtower")
local wasteland_camel = require("src.game.combat.wasteland_camel")
local dust_cloak = require("src.game.combat.dust_cloak")

local M = {
	ENTRY = 30,
	WAIT = 2,
	IN = 0.5,
	UNDER = 2,
	OUT = 0.4,
	RISE_BEHIND = 25
}

local function fn1(bf)
	for i, item in ipairs(bf and bf.ui and bf.ui._itemPurchased or {}) do
		if item.key == "Tunnel" or tostring(item.id) == "27" then
			return item
		end
	end
end

M.owned = fn1

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and (tonumber(unit.hp) or 0) - math.max(0, tonumber(unit._storedDamage) or 0) > 0
end

function M.eligible(unit)
	return unit and unit.side ~= "enemy" and unit.alive and not unit.dying and not unit.isSummon and not unit.isClone and not unit.isMirror and not unit.isShadowMinion and not unit.isFireSpirit and not unit.isUndyingSoul and not unit.isTower and not unit.isWoodenWatchtower and not unit.isDecoyDummy and not unit.isGuardianGolem and not unit.isSoulSplit and (type(unit.sym) ~= "string" or not unit.sym:find("ENEMY_", 1, true)) and not wooden_watchtower.mounted(unit) and dust_cloak.baseRange(unit) < 100
end

function M.digger(bf)
	local v1

	for i, unit in ipairs(bf.allies or {}) do
		if M.eligible(unit) and not wasteland_camel.rides(bf, unit) and (not v1 or (unit.x or 0) < (v1.x or 0)) then
			v1 = unit
		end
	end

	return v1
end

local function fn2(bf, a1)
	local EnemyEntry = require("src.game.combat").enemy_entry
	local DimensionalDuel = require("src.game.unit_abilities").dimensional_duel
	local v1

	for i, unit in ipairs(bf.enemies or {}) do
		if isUnitAlive(unit) and not unit._tricksterCharm and not unit._venomMawSwallowed and not unit._shadowConsumed and not unit.isCrystalGuardWall and not DimensionalDuel.of(unit) and (a1 or EnemyEntry.canBeTargeted(bf, unit)) and (not v1 or (unit.x or 0) > (v1.x or 0)) then
			v1 = unit
		end
	end

	return v1
end

function M.target(bf)
	return fn2(bf, false)
end

function M.coming(bf)
	if bf._enemySpawnQueue and not bf._enemySpawned then
		return true
	end

	local EnemyEntry = require("src.game.combat").enemy_entry

	for i, unit in ipairs(bf.enemies or {}) do
		if isUnitAlive(unit) and not EnemyEntry.canBeTargeted(bf, unit) then
			return true
		end
	end

	return false
end

function M.destination(bf, target)
	local area = bf.area or {
		x = 0,
		w = 0
	}
	local allyBattleMaxX = tonumber(bf.allyBattleMaxX) or (area.x or 0) + (area.w or 0) - 22
	local allyBattleMinX = tonumber(bf.allyBattleMinX) or (area.x or 0) + 22
	local RISE_BEHIND = math.max(allyBattleMinX, math.min(allyBattleMaxX, (target.x or 0) + M.RISE_BEHIND))
	local v1 = target.y or 0

	if bf.getRosterClamp then
		local v2, v3, v4, v5 = bf:getRosterClamp(area)

		v1 = math.max(v4, math.min(v5, v1))
	end

	return RISE_BEHIND, v1
end

local function fn3(bf, unit)
	if bf.entityGroundPoint then
		local v1, v2 = bf:entityGroundPoint(unit)

		if v1 and v2 then
			return v1, v2
		end
	end

	return unit.x or 0, (unit.y or 0) + 32
end

local function fn4(unit, a1, a2)
	unit.x, unit.y = (unit.x or 0) + a1, (unit.y or 0) + a2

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

local function fn5(unit)
	local tunnel = unit._tunnel

	if tunnel and rawget(unit, "_skyborne") == tunnel.sky then
		unit._skyborne = nil
	end

	unit._tunnelBusy, unit._tunnelHidden = nil

	if tunnel then
		tunnel.phase, tunnel.sink.finished = "done", true
	end
end

function M.beginBattle(bf)
	bf._tunnel = nil

	for i, unit in ipairs(bf.allies or {}) do
		if unit._tunnel then
			fn5(unit)
		end

		unit._tunnel, unit._tunnelStrike = nil
	end

	if not fn1(bf) then
		return
	end

	local unit2 = M.digger(bf)

	if not unit2 then
		return
	end

	local v1, v2 = fn3(bf, unit2)
	local v3 = {
		phase = "dig",
		t = 0,
		unit = unit2,
		bf = bf,
		sky = {
			tunnel = true
		},
		from = {
			x = v1,
			footY = v2
		},
		sink = {
			t = 0,
			outT = M.OUT,
			inT = M.IN
		}
	}

	unit2._tunnel, unit2._tunnelBusy = v3, true
	unit2._skyborne = v3.sky
	unit2.target, unit2.pendingTarget, unit2.shotPending, unit2._meleeLoop = nil, nil, false, false
	bf._tunnel = v3

	if _G.__slotTriggerItemPanelEffect then
		__slotTriggerItemPanelEffect(bf, "Tunnel", false)
	end
end

function M.busy(a1, a2)
	local tunnel = a2 and a2._tunnel

	return tunnel ~= nil and tunnel.phase ~= "done" and a2._tunnelBusy == true
end

M.protected = M.busy

function M.update(bf, dt)
	local tunnel = bf and bf._tunnel

	if not tunnel then
		return
	end

	local unit = tunnel.unit

	if tunnel.phase == "done" then
		tunnel.t = tunnel.t + math.max(0, dt or 0)

		if tunnel.t - (tunnel.riseAt or 0) > 2 then
			bf._tunnel = nil
		end

		return
	end

	if bf.mode ~= "battle" or not unit or not unit.alive or unit.dying or unit._tunnel ~= tunnel then
		if unit and unit._tunnel == tunnel then
			fn5(unit)
		end

		bf._tunnel = nil

		return
	end

	dt = math.max(0, dt or 0)
	tunnel.t = tunnel.t + dt
	unit.target, unit.pendingTarget, unit.shotPending, unit._meleeLoop = nil, nil, false, false

	local ShadowStep = require("src.game.unit_abilities").shadow_step

	if tunnel.phase == "dig" then
		tunnel.sink.t = tunnel.t
		tunnel.sink.from = ShadowStep.pose(bf, unit)

		if tunnel.t >= M.OUT then
			tunnel.phase, unit._tunnelHidden = "under", true
		end
	end

	if tunnel.phase == "under" then
		tunnel.sink.t = M.OUT

		local v1 = M.target(bf)
		local v2 = not v1 and M.coming(bf)

		if v1 then
			tunnel.found = true
		end

		local target = v1 or not tunnel.found and v2 and fn2(bf, true) or nil

		if target then
			local v3, v4 = M.destination(bf, target)
			local v5, v6 = fn3(bf, unit)

			tunnel.dest = {
				x = v5 + (v3 - unit.x),
				footY = v6 + (v4 - unit.y),
				cx = v3,
				cy = v4,
				target = target
			}
		end

		if tunnel.t >= M.UNDER and (tunnel.found or tunnel.t - M.UNDER >= (v2 and M.ENTRY or M.WAIT)) then
			if tunnel.found and tunnel.dest then
				fn4(unit, tunnel.dest.cx - unit.x, tunnel.dest.cy - unit.y)

				local v7, v8 = stage6_rift.clampDestinationToLane(bf, unit, unit.x, unit.y)

				fn4(unit, (v7 or unit.x) - unit.x, (v8 or unit.y) - unit.y)

				unit.facing, unit._attackFacing = -1, -1
			end

			local v9, v10 = fn3(bf, unit)

			tunnel.dest = {
				x = v9,
				footY = v10,
				cx = unit.x,
				cy = unit.y
			}
			tunnel.phase, tunnel.riseAt, unit._tunnelHidden = "rise", tunnel.t
		end
	end

	if tunnel.phase == "rise" then
		tunnel.sink.t = M.OUT + (tunnel.t - tunnel.riseAt)
		tunnel.sink.to = ShadowStep.pose(bf, unit)

		if tunnel.t - tunnel.riseAt >= M.IN then
			local Item = require("src.game.item")
			local byId = Item.getById("27") or fn1(bf) or {}

			unit._tunnelStrike = tonumber(Item.levelValue(fn1(bf) or byId, "strikeBonus", byId.strikeBonus or 0.8)) or 0.8

			fn5(unit)
		end
	end
end

function M.damage(self, a1, damage, a2, opts)
	local tunnelStrike = a2 and a2._tunnelStrike

	if not tunnelStrike or self.mode ~= "battle" then
		return damage
	end

	if opts and (opts.itemDamage or opts.fromItem or opts.noProcs or opts.indirect or opts.dot or opts.burn or opts.poison or opts.bleed or opts.damageOverTime or opts.reflected or opts.reflection or opts.imprintDamage or opts.awakeningDamage or opts.directDamage == false) then
		return damage
	end

	a2._tunnelStrike = nil

	return damage * (1 + tunnelStrike)
end

return M
