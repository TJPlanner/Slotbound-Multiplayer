-- Submodule: src.game.combat.brimstone_gust

local M = {
	FADE = 0.6,
	DIST = 40,
	DUR = 0.3
}

local function fn1(bf)
	for i, item in ipairs(bf and bf.ui and bf.ui._itemPurchased or {}) do
		if item.key == "BrimstoneGust" or tostring(item.id) == "75" then
			return item
		end
	end
end

M.owned = fn1

function M.ratio(bf)
	local v1 = fn1(bf)

	if not v1 then
		return 0
	end

	local Item = require("src.game.item")
	local byId = Item.getById("75") or v1

	return tonumber(Item.levelValue(v1, "hpThreshold", byId.hpThreshold or {
		0.3,
		0.4
	})) or 0
end

function M.beginBattle(bf)
	bf._brimstoneGust = nil

	if not fn1(bf) then
		return
	end

	bf._brimstoneGust = {
		done = setmetatable({}, {
			__mode = "k"
		}),
		gusts = {}
	}
end

local function isUnitAlive(unit)
	return unit and unit.side == "enemy" and unit.alive and not unit.dying and (tonumber(unit.hp) or 0) - math.max(0, tonumber(unit._storedDamage) or 0) > 0
end

function M.free(bf, enemy)
	return not enemy._kb and not enemy._collisionDrive and not enemy._collisionDrivePassenger and not enemy._chainSpearDrag and not enemy._posLerp and not enemy._venomMawSwallowed and not rawget(enemy, "_dimensionalDuel") and not enemy._greatswordRiderMarshLeap and require("src.game.combat").enemy_entry.canBeTargeted(bf, enemy)
end

local function fn2(unit)
	if unit._bodyColX and unit._bodyColW and unit._bodyColY and unit._bodyColH then
		return unit._bodyColX + unit._bodyColW * 0.5, unit._bodyColY + unit._bodyColH * 0.5
	end

	return tonumber(unit.x) or 0, tonumber(unit.y) or 0
end

function M.push(bf, unit)
	local brimstoneGust = bf._brimstoneGust

	brimstoneGust.done[unit] = true
	unit._kb = {
		t = 0,
		height = 0,
		brimstone = true,
		dirY = 0,
		dirX = 1,
		waveHop = true,
		dur = M.DUR,
		dist = M.DIST
	}
	unit.stunT = math.max(tonumber(unit.stunT) or 0, M.DUR)
	unit._brimstoneGust = {
		t = 0
	}

	local v1, v2 = fn2(unit)

	brimstoneGust.gusts[#brimstoneGust.gusts + 1] = {
		t = 0,
		e = unit,
		x = v1,
		y = v2,
		seed = math.floor(v1 * 7 + v2 * 3)
	}
end

function M.update(bf, dt)
	local brimstoneGust = bf and bf._brimstoneGust

	if not brimstoneGust then
		return
	end

	if bf.mode ~= "battle" then
		brimstoneGust.gusts = {}

		return
	end

	dt = math.max(0, tonumber(dt) or 0)

	local ratio = M.ratio(bf)
	local arrowRainPushable = require("src.game.unit_abilities").arrow_rain.pushable

	for i, unit in ipairs(bf.enemies or {}) do
		if not brimstoneGust.done[unit] and isUnitAlive(unit) and arrowRainPushable(unit) then
			local maxhp = tonumber(unit.maxhp) or 0
			local effectiveHp = (tonumber(unit.hp) or 0) - math.max(0, tonumber(unit._storedDamage) or 0)

			if maxhp > 0 and effectiveHp <= maxhp * ratio + 1e-09 and M.free(bf, unit) then
				M.push(bf, unit)
			end
		end
	end

	local list = {}

	for j, gust in ipairs(brimstoneGust.gusts) do
		gust.t = gust.t + dt

		if gust.e._brimstoneGust then
			gust.e._brimstoneGust.t = gust.t

			if gust.t >= M.DUR then
				gust.e._brimstoneGust = nil
			end
		end

		if gust.t < M.FADE then
			list[#list + 1] = gust
		end
	end

	brimstoneGust.gusts = list
end

function M.pushing(self)
	local brimstoneGust = self and self._brimstoneGust

	return brimstoneGust ~= nil and brimstoneGust.t < M.DUR
end

return M
