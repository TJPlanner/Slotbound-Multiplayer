-- Submodule: src.game.combat.guardian_totem

local stage6_rift = require("src.game.combat.stage6_rift")
local healing_spring = require("src.game.combat.healing_spring")

local M = {
	FOOT_RY = 4,
	FOOT_RX = 10,
	OFFSET = 22,
	INTERVAL = 2,
	LIFT = 8,
	UP = 10,
	HEIGHT = 34
}

local function fn1(bf)
	for i, item in ipairs(bf and bf.ui and bf.ui._itemPurchased or {}) do
		if item.key == "GuardianTotem" or tostring(item.id) == "24" then
			return item
		end
	end
end

M.owned = fn1

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and (tonumber(unit.hp) or 0) - math.max(0, tonumber(unit._storedDamage) or 0) > 0
end

function M.spot(bf, rect)
	local v1 = fn1(bf)

	rect = rect or bf and bf.area

	if not v1 or not rect or not rect.w or not (rect.w > 0) or not bf.getRosterClamp then
		return nil
	end

	local selectedStage = math.max(1, math.floor(tonumber(bf.stage or bf.currentStage or bf.selectedStage or 1) or 1))
	local guardianTotemSpot = bf._guardianTotemSpot

	if guardianTotemSpot and guardianTotemSpot.item == v1 and guardianTotemSpot.stage == selectedStage and guardianTotemSpot.puddles == bf._stage4PuddleLayout and guardianTotemSpot.ax == rect.x and guardianTotemSpot.ay == rect.y and guardianTotemSpot.aw == rect.w and guardianTotemSpot.ah == rect.h then
		return guardianTotemSpot
	end

	local v2, v3, v4, v5 = bf:getRosterClamp(rect)
	local allySize32 = tonumber(bf.ui and bf.ui.battle and bf.ui.battle.allySize32) or 32
	local v6 = math.floor(math.max(32, math.floor(allySize32 / 32) * 32) * 0.5)
	local v7 = v4 + v6
	local v8 = v5 + v6
	local v9 = rect.x + M.OFFSET
	local v10 = v7 - M.UP
	local v11 = v8 + 4
	local LIFT = math.max(v7, math.min(v8, math.floor((v7 - 2 + M.HEIGHT + v11) * 0.5 + 0.5) - M.LIFT))
	local v12 = stage6_rift.blockedRect(bf, rect)
	local v13 = LIFT

	for i = 0, v8 - v7, 2 do
		local v14

		for j, item in ipairs({
			LIFT + i,
			LIFT - i
		}) do
			if v7 <= item and item <= v8 and not v14 and (not v12 or not (item + 8 > v12.y) or not (item - M.HEIGHT < v12.y + v12.h)) and not healing_spring.groundBlocked(bf, v9, item, M.FOOT_RX, M.FOOT_RY, 2) then
				v14 = item
			end
		end

		if v14 then
			v13 = v14

			break
		end
	end

	local v15 = {
		x = v9,
		footY = v13,
		top = v10,
		bottom = v11,
		rift = v12,
		item = v1,
		stage = selectedStage,
		puddles = bf._stage4PuddleLayout,
		ax = rect.x,
		ay = rect.y,
		aw = rect.w,
		ah = rect.h
	}

	bf._guardianTotemSpot = v15

	return v15
end

function M.touches(enemy, a1)
	local bodyColX = enemy._bodyColX
	local bodyColW = enemy._bodyColW

	if not bodyColX or not bodyColW then
		bodyColX, bodyColW = enemy.colX, enemy.colW
	end

	if not bodyColX or not bodyColW then
		bodyColX, bodyColW = (tonumber(enemy.x) or 0) - 8, 16
	end

	return bodyColX <= a1.x + 1 and bodyColX + bodyColW >= a1.x - 1
end

function M.strongest(bf)
	local v1

	for i, ally in ipairs(bf.allies or {}) do
		if ally.alive and not ally.dying and not ally.isDecoyDummy and not ally.isTower and not ally.isWoodenWatchtower and not ally.isGuardianGolem and not ally.isUndyingSoul and not ally.isMirror then
			local v2 = (tonumber(ally.dmg) or 0) * (tonumber(ally._dmgBuffMul) or 1)

			if not v1 or v1 < v2 then
				v1 = v2
			end
		end
	end

	return v1 or bf._guardianTotemAtk or 0
end

function M.beginBattle(bf)
	bf._guardianTotemClock, bf._guardianTotemHits = 0, {}
	bf._guardianTotemReady = setmetatable({}, {
		__mode = "k"
	})
	bf._guardianTotemAtk = nil
	bf._guardianTotemAtk = fn1(bf) and M.strongest(bf) or nil

	M.spot(bf)
end

function M.update(bf, a1, fn)
	local guardianTotemHits = bf and bf._guardianTotemHits

	a1 = math.max(0, tonumber(a1) or 0)

	if guardianTotemHits then
		local list = {}

		for i, guardianTotemHit in ipairs(guardianTotemHits) do
			guardianTotemHit.t = guardianTotemHit.t + a1

			if guardianTotemHit.t < 0.6 then
				list[#list + 1] = guardianTotemHit
			end
		end

		bf._guardianTotemHits = list
	end

	if not bf or bf.mode ~= "battle" or bf.gameOver or not (a1 > 0) or not fn then
		return
	end

	local v1 = M.spot(bf)

	if not v1 then
		return
	end

	bf._guardianTotemClock = (bf._guardianTotemClock or 0) + a1
	bf._guardianTotemReady = bf._guardianTotemReady or setmetatable({}, {
		__mode = "k"
	})
	bf._guardianTotemHits = bf._guardianTotemHits or {}

	local Item = require("src.game.item")
	local byId = Item.getById("24") or v1.item
	local v2 = tonumber(Item.levelValue(v1.item, "atkRatio", byId.atkRatio or 0.8)) or 0
	local v3 = math.floor(M.strongest(bf) * v2 + 0.5)

	if v3 < 1 then
		return
	end

	local guardianTotemClock = bf._guardianTotemClock
	local EnemyEntry = require("src.game.combat").enemy_entry
	local DimensionalDuel = require("src.game.unit_abilities").dimensional_duel
	local guardianTotemSource = bf._guardianTotemSource

	if not guardianTotemSource then
		guardianTotemSource = {
			isItemEffect = true,
			side = "ally",
			itemKey = "GuardianTotem"
		}
		bf._guardianTotemSource = guardianTotemSource
	end

	guardianTotemSource.x, guardianTotemSource.y = v1.x, v1.footY

	local v4 = false

	for j, unit in ipairs(bf.enemies or {}) do
		if isUnitAlive(unit) and not unit._tricksterCharm and not unit._venomMawSwallowed and not unit._shadowConsumed and guardianTotemClock >= (bf._guardianTotemReady[unit] or -1) and not DimensionalDuel.of(unit) and EnemyEntry.canBeTargeted(bf, unit) and M.touches(unit, v1) then
			bf._guardianTotemReady[unit] = guardianTotemClock + M.INTERVAL

			fn(unit, v3, guardianTotemSource, nil, {
				fromItem = true,
				battleSkillDamage = false,
				basicAttack = false,
				itemDamage = true,
				guardianTotem = true
			})

			local v5 = (tonumber(unit.y) or v1.footY) + 32

			if bf.entityMarshFootPoint then
				local allySize32 = tonumber(bf.ui and bf.ui.battle and bf.ui.battle.allySize32) or 32
				local v6, v7 = bf:entityMarshFootPoint(unit, allySize32)

				v5 = v7 or v5
			end

			table.insert(bf._guardianTotemHits, {
				t = 0,
				x = v1.x,
				y = math.max(v1.top + 8, math.min(v1.bottom - 2, v5)),
				seed = #bf._guardianTotemHits + math.floor(guardianTotemClock * 7)
			})

			v4 = true
		end
	end

	if v4 and _G.__slotTriggerItemPanelEffect then
		__slotTriggerItemPanelEffect(bf, "GuardianTotem", false)
	end
end

return M
