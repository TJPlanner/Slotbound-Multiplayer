-- Submodule: src.game.combat.ancient_boomerang

local stage6_rift = require("src.game.combat.stage6_rift")
local dust_cloak = require("src.game.combat.dust_cloak")

local M = {
	STEP = 4,
	EVERY = 5,
	SPEED = 230,
	RADIUS = 6,
	GAP = 0.34,
	CATCH = 0.25
}

local function fn1(a1)
	for i, item in ipairs(a1 and a1.ui and a1.ui._itemPurchased or {}) do
		if item.key == "AncientBoomerang" or tostring(item.id) == "70" then
			return item
		end
	end
end

M.owned = fn1

function M.ratio(a1)
	local v1 = fn1(a1)

	if not v1 then
		return 0
	end

	local Item = require("src.game.item")
	local byId = Item.getById("70") or v1

	return tonumber(Item.levelValue(v1, "atkRatio", byId.atkRatio or {
		0.5,
		0.8
	})) or 0
end

function M.eligible(unit)
	return unit ~= nil and unit.side ~= "enemy" and unit.alive ~= false and not unit.dying and not unit.isSummon and not unit.isClone and not unit.isMirror and not unit.isShadowMinion and not unit.isFireSpirit and not unit.isUndyingSoul and not unit.isTower and not unit.isWoodenWatchtower and not unit.isDecoyDummy and not unit.isGuardianGolem and not unit.isSoulSplit and not unit.summonOwner and not unit.cloneOwner and (type(unit.sym) ~= "string" or not unit.sym:find("ENEMY_", 1, true)) and dust_cloak.baseRange(unit) >= 100
end

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and (tonumber(unit.hp) or 0) - math.max(0, tonumber(unit._storedDamage) or 0) > 0
end

local function fn2(owner)
	if owner._bodyColX and owner._bodyColW and owner._bodyColY and owner._bodyColH then
		return owner._bodyColX + owner._bodyColW * 0.5, owner._bodyColY + owner._bodyColH * 0.5
	end

	if owner.colX and owner.colY and owner.colW and owner.colH then
		return owner.colX + owner.colW * 0.5, owner.colY + owner.colH * 0.5
	end

	return tonumber(owner.x) or 0, tonumber(owner.y) or 0
end

M.bodyPoint = fn2

local function fn3(enemy, a1, a2)
	local bodyColX = enemy._bodyColX
	local bodyColY = enemy._bodyColY
	local bodyColW = enemy._bodyColW
	local bodyColH = enemy._bodyColH

	if not bodyColX or not bodyColY or not bodyColW or not bodyColH then
		bodyColX, bodyColY, bodyColW, bodyColH = enemy.colX, enemy.colY, enemy.colW, enemy.colH
	end

	if not bodyColX or not bodyColY or not bodyColW or not bodyColH then
		local v1 = tonumber(enemy.x) or 0
		local v2 = tonumber(enemy.y) or 0

		bodyColX, bodyColY, bodyColW, bodyColH = v1 - 10, v2 - 16, 20, 32
	end

	local RADIUS = M.RADIUS

	return a1 >= bodyColX - RADIUS and a1 <= bodyColX + bodyColW + RADIUS and a2 >= bodyColY - RADIUS and a2 <= bodyColY + bodyColH + RADIUS
end

M.touches = fn3

function M.beginBattle(bf)
	bf._boomerangs = {}

	for i, ally in ipairs(bf.allies or {}) do
		ally._boomerangCount = nil
	end
end

function M.onRelease(self, owner, owner2, a1)
	if not self or self.mode ~= "battle" or not owner2 or not fn1(self) or not M.eligible(owner) then
		return nil
	end

	owner._boomerangCount = (owner._boomerangCount or 0) + 1

	if owner._boomerangCount < M.EVERY then
		return nil
	end

	owner._boomerangCount = 0
	a1 = tonumber(a1) or (tonumber(owner.dmg) or 0) * (tonumber(owner._dmgBuffMul) or 1)

	local damage = math.max(1, math.floor(a1 * M.ratio(self) + 0.5))
	local v1, v2 = fn2(owner)
	local v3, v4 = fn2(owner2)
	local v5 = math.sqrt((v3 - v1)^2 + (v4 - v2)^2)
	local v6 = {
		phase = "out",
		age = 0,
		t = 0,
		owner = owner,
		damage = damage,
		sx = v1,
		sy = v2,
		x = v1,
		y = v2,
		tx = v3,
		ty = v4,
		homeX = v1,
		homeY = v2,
		outDur = math.max(0.2, v5 / M.SPEED),
		facing = v1 <= v3 and 1 or -1,
		lane = stage6_rift.entityLane(self, owner),
		out = {},
		back = {},
		due = {},
		seed = #(self._boomerangs or {}) * 7 + math.floor(v1),
		source = {
			side = "ally",
			isItemEffect = true,
			itemKey = "AncientBoomerang",
			_itemOwner = owner,
			dmg = owner.dmg,
			x = owner.x,
			y = owner.y
		}
	}

	self._boomerangs = self._boomerangs or {}

	table.insert(self._boomerangs, v6)

	return v6
end

local s1 = {
	fromItem = true,
	ancientBoomerang = true,
	battleSkillDamage = false,
	basicAttack = false,
	itemDamage = true,
	noProcs = true
}

local function fn4(boomerang, enemy, fn)
	if fn then
		local v1 = {}

		for k, v in pairs(s1) do
			v1[k] = v
		end

		fn(enemy, boomerang.damage, boomerang.source, nil, v1)
	end
end

local function fn5(bf, boomerang, a1, a2, a3, fn)
	local v1 = boomerang.x - a1
	local v2 = boomerang.y - a2
	local STEP = math.max(1, math.ceil(math.sqrt(v1 * v1 + v2 * v2) / M.STEP))
	local EnemyEntry = require("src.game.combat").enemy_entry
	local DimensionalDuel = require("src.game.unit_abilities").dimensional_duel

	for i, unit in ipairs(bf.enemies or {}) do
		if not a3[unit] and isUnitAlive(unit) and not unit._tricksterCharm and not unit._venomMawSwallowed and (not boomerang.lane or stage6_rift.entityLane(bf, unit) == boomerang.lane) and not DimensionalDuel.separated(bf, boomerang.owner, unit) and EnemyEntry.canBeTargeted(bf, unit) then
			for j = 1, STEP do
				local v3 = j / STEP

				if fn3(unit, a1 + v1 * v3, a2 + v2 * v3) then
					a3[unit] = boomerang.age

					local v4 = a3 == boomerang.back and boomerang.out[unit]

					if v4 and boomerang.age - v4 < M.GAP then
						boomerang.due[#boomerang.due + 1] = {
							e = unit,
							at = v4 + M.GAP
						}

						break
					end

					fn4(boomerang, unit, fn)

					break
				end
			end
		end
	end
end

function M.update(bf, a1, fn)
	local boomerangs = bf and bf._boomerangs

	if not boomerangs then
		return
	end

	if bf.mode ~= "battle" then
		bf._boomerangs = {}

		return
	end

	a1 = math.max(0, tonumber(a1) or 0)

	local list = {}

	for i, boomerang in ipairs(boomerangs) do
		boomerang.age = boomerang.age + a1

		local owner = boomerang.owner

		if owner and owner.alive and not owner.dying then
			boomerang.homeX, boomerang.homeY = fn2(owner)
		end

		for j = #boomerang.due, 1, -1 do
			local due = boomerang.due[j]

			if boomerang.age + 1e-09 >= due.at then
				table.remove(boomerang.due, j)

				if isUnitAlive(due.e) then
					fn4(boomerang, due.e, fn)
				end
			end
		end

		if boomerang.phase ~= "caught" then
			local v1 = boomerang.x
			local v2 = boomerang.y

			boomerang.t = boomerang.t + a1

			if boomerang.phase ~= "out" then
				local backDur = math.min(1, boomerang.t / boomerang.backDur)
				local v3 = 1 - math.cos(backDur * math.pi * 0.5)

				boomerang.x, boomerang.y = boomerang.tx + (boomerang.homeX - boomerang.tx) * v3, boomerang.ty + (boomerang.homeY - boomerang.ty) * v3

				fn5(bf, boomerang, v1, v2, boomerang.back, fn)

				if backDur >= 1 then
					boomerang.phase, boomerang.t = "caught", 0
				end
			else
				local outDur = math.min(1, boomerang.t / boomerang.outDur)
				local sinA = math.sin(outDur * math.pi * 0.5)

				boomerang.x, boomerang.y = boomerang.sx + (boomerang.tx - boomerang.sx) * sinA, boomerang.sy + (boomerang.ty - boomerang.sy) * sinA

				fn5(bf, boomerang, v1, v2, boomerang.out, fn)

				if outDur >= 1 then
					boomerang.phase, boomerang.t = "back", 0
					boomerang.backDur = math.max(0.2, math.sqrt((boomerang.homeX - boomerang.tx)^2 + (boomerang.homeY - boomerang.ty)^2) / M.SPEED)
				end
			end

			list[#list + 1] = boomerang
		else
			boomerang.t = boomerang.t + a1
			boomerang.x, boomerang.y = boomerang.homeX, boomerang.homeY

			if boomerang.t < M.CATCH or boomerang.due[1] then
				list[#list + 1] = boomerang
			end
		end
	end

	bf._boomerangs = list
end

return M
