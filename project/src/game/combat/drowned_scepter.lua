-- Submodule: src.game.combat.drowned_scepter

local M = {
	COOLDOWN = 8,
	IMMUNE = 4,
	RISE = 0.3,
	COUNT = 2
}

local function fn1(bf)
	for i, item in ipairs(bf and bf.ui and bf.ui._itemPurchased or {}) do
		if item.key == "DrownedScepter" or tostring(item.id) == "72" then
			return item
		end
	end
end

M.owned = fn1

function M.duration(bf)
	local v1 = fn1(bf)

	if not v1 then
		return 0
	end

	local Item = require("src.game.item")
	local byId = Item.getById("72") or v1

	return tonumber(Item.levelValue(v1, "holdDuration", byId.holdDuration or 1)) or 0
end

function M.beginBattle(bf)
	bf._drownedScepter = nil

	for i, enemy in ipairs(bf.enemies or {}) do
		enemy._drownedHold = nil
	end

	if not fn1(bf) then
		return
	end

	bf._drownedScepter = {
		clock = 0,
		readyAt = 0,
		free = setmetatable({}, {
			__mode = "k"
		}),
		casts = {}
	}
end

function M.caster(unit)
	return unit ~= nil and unit.side == "ally" and unit.alive ~= false and not unit.dying and (tonumber(unit.hp) or 1) > 0 and not unit.isSummon and not unit.isClone and not unit.isMirror and not unit.isShadowMinion and not unit.isFireSpirit and not unit.isUndyingSoul and not unit.isTower and not unit.isWoodenWatchtower and not unit.isDecoyDummy and not unit.isGuardianGolem and not unit.isSoulSplit and not unit.summonOwner and not unit.cloneOwner and (type(unit.sym) ~= "string" or not unit.sym:find("ENEMY_", 1, true))
end

local function fn2(enemy)
	return enemy.isBoss or enemy.isFinalBoss or enemy.finalBoss or enemy.isMiniBoss
end

function M.busy(unit)
	local name = unit.anim and unit.anim.name

	return unit._bossSkillBusy or unit._venomMawBusy or unit._spineCarapaceCasting or unit._huntingCommandCasting or unit._fireBreathReady or unit._lizardBruteMarshDriveReady or unit._berserkPending or unit._casting or unit.skill and (unit.skill.state == "casting" or unit.skill.state == "active" or unit.skill.state == "precast") or name == "attack2" or name == "attack3" or name == "cast" or name == "skill"
end

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and (tonumber(unit.hp) or 0) - math.max(0, tonumber(unit._storedDamage) or 0) > 0
end

local function fn3(bf)
	local enemyEntrySize = tonumber(bf._enemyEntrySize) or tonumber(bf.ui and bf.ui.battle and bf.ui.battle.allySize32) or 64

	return math.max(32, math.floor(enemyEntrySize / 32) * 32)
end

local function fn4(bf, enemy, a1)
	if bf.entityMarshFootPoint then
		return bf:entityMarshFootPoint(enemy, a1)
	end

	return tonumber(enemy.x) or 0, tonumber(enemy.y) or 0
end

function M.onCast(bf, unit)
	local drownedScepter = bf and bf._drownedScepter

	if not drownedScepter or bf.mode ~= "battle" or not M.caster(unit) or not unit._stage4MarshActive then
		return nil
	end

	local primarySkillDef = unit.primarySkillDef

	if primarySkillDef and primarySkillDef.activationType and primarySkillDef.activationType ~= "active" then
		return nil
	end

	if drownedScepter.clock + 1e-09 < drownedScepter.readyAt then
		return nil
	end

	local v1 = fn3(bf)
	local list = {}

	for i, slotGetStage4ActivePuddle in ipairs(__slotGetStage4ActivePuddles(bf)) do
		if __slotIsEntityInsideStage4SpecificPuddle(bf, slotGetStage4ActivePuddle, unit, v1) then
			list[#list + 1] = slotGetStage4ActivePuddle
		end
	end

	if not list[1] then
		return nil
	end

	local rangeEllipseYScale = tonumber(bf.ui and bf.ui.battle and bf.ui.battle.rangeEllipseYScale) or 0.5
	local v2 = math.max(0.1, math.min(1, rangeEllipseYScale))
	local v3, v4 = fn4(bf, unit, v1)
	local EnemyEntry = require("src.game.combat").enemy_entry
	local DimensionalDuel = require("src.game.unit_abilities").dimensional_duel
	local list2 = {}

	for j, unit2 in ipairs(bf.enemies or {}) do
		if isUnitAlive(unit2) and not fn2(unit2) and not M.busy(unit2) and not unit2._tricksterCharm and not unit2._venomMawSwallowed and (drownedScepter.free[unit2] or 0) <= drownedScepter.clock + 1e-09 and EnemyEntry.canBeTargeted(bf, unit2) and not DimensionalDuel.separated(bf, unit, unit2) then
			for k, item in ipairs(list) do
				if __slotIsEntityInsideStage4SpecificPuddle(bf, item, unit2, v1) then
					local v5, v6 = fn4(bf, unit2, v1)

					list2[#list2 + 1] = {
						e = unit2,
						d = (v5 - v3)^2 + ((v6 - v4) / v2)^2,
						x = v5,
						y = v6,
						order = #list2
					}

					break
				end
			end
		end
	end

	if not list2[1] then
		return nil
	end

	table.sort(list2, function(a, b)
		if a.d == b.d then
			return a.order < b.order
		end

		return a.d < b.d
	end)

	local v7 = M.duration(bf)
	local list3 = {}

	for i2 = 1, math.min(M.COUNT, #list2) do
		local v8 = list2[i2].e

		v8.stunT = math.max(tonumber(v8.stunT) or 0, v7)
		v8._drownedHold = {
			t = 0,
			dur = v7
		}
		drownedScepter.free[v8] = drownedScepter.clock + v7 + M.IMMUNE
		list3[#list3 + 1] = {
			e = v8,
			x = list2[i2].x,
			y = list2[i2].y
		}
	end

	drownedScepter.readyAt = drownedScepter.clock + M.COOLDOWN
	drownedScepter.casts[#drownedScepter.casts + 1] = {
		t = 0,
		x = v3,
		y = v4,
		targets = list3,
		seed = math.floor(v3 * 7 + v4)
	}

	if _G.__slotTriggerItemPanelEffect then
		__slotTriggerItemPanelEffect(bf, "DrownedScepter", false)
	end

	return list3
end

function M.update(bf, dt)
	local drownedScepter = bf and bf._drownedScepter

	if not drownedScepter then
		return
	end

	dt = math.max(0, tonumber(dt) or 0)
	drownedScepter.clock = drownedScepter.clock + dt

	for i, enemy in ipairs(bf.enemies or {}) do
		local drownedHold = enemy._drownedHold

		if drownedHold then
			drownedHold.t = drownedHold.t + dt

			if drownedHold.t >= drownedHold.dur + M.RISE or not enemy.alive or enemy.dying then
				enemy._drownedHold = nil
			end
		end
	end

	local list = {}

	for j, cast in ipairs(drownedScepter.casts) do
		cast.t = cast.t + dt

		if cast.t < 1.2 then
			list[#list + 1] = cast
		end
	end

	drownedScepter.casts = list
end

function M.held(self)
	local drownedHold = self and self._drownedHold

	return drownedHold ~= nil and drownedHold.t < drownedHold.dur
end

return M
