-- Submodule: src.game.combat.shadow_wing

local stage6_rift = require("src.game.combat.stage6_rift")
local wasteland_camel = require("src.game.combat.wasteland_camel")
local gale_sword = require("src.game.combat.gale_sword")

local M = {
	LAND = 0.4,
	WARN = 1
}

M.LOOK = "sink"
M.LOOKS = {
	sink = {
		{
			dur = 0.3,
			sink = "down"
		},
		{
			move = true,
			dur = 0.5,
			hidden = true
		},
		{
			dur = 0.32,
			sink = "up"
		}
	}
}

local function fn1(dur)
	dur = math.max(0, math.min(1, dur))

	return dur * dur * (3 - 2 * dur)
end

local function fn2(bf)
	for i, item in ipairs(bf and bf.ui and bf.ui._itemPurchased or {}) do
		if item.key == "ShadowWing" or tostring(item.id) == "83" then
			return item
		end
	end
end

M.owned = fn2

function M.count(bf)
	local v1 = fn2(bf)

	if not v1 then
		return 0
	end

	local Item = require("src.game.item")
	local byId = Item.getById("83") or v1

	return math.max(1, math.floor(tonumber(Item.levelValue(v1, "crossCount", byId.crossCount or 2)) or 2))
end

local function fn3(snapshot)
	return math.floor(tonumber(snapshot and (snapshot.stage or snapshot.currentStage or snapshot.selectedStage) or 1) or 1) == 6
end

function M.enemyLanes(bf)
	local v1 = {
		[-1] = false,
		[1] = false
	}
	local TwinStarLords = require("src.game.enemy_skills").twin_star_lords

	for i, enemy in ipairs(bf.enemies or {}) do
		if enemy.alive and not enemy.dying and (tonumber(enemy.hp) or 0) > 0 and not enemy._tricksterCharm and not enemy.isCrystalGuardWall then
			local v2 = stage6_rift.entityLane(bf, enemy)

			if v2 == nil or enemy._stage6CrossLane or enemy.starJudgeProjectile or enemy.riftCenterLane or TwinStarLords.matches(enemy) then
				v1[-1], v1[1] = true, true
			else
				v1[v2] = true
			end
		end
	end

	return v1
end

local function fn4(ally)
	return gale_sword.eligible(ally) and gale_sword.free(ally) and not ally._marshDriveAir and not ally._shadowWing and not wasteland_camel.riding(ally)
end

function M.crossers(bf, a1)
	local list = {}

	for i, ally in ipairs(bf.allies or {}) do
		if fn4(ally) and stage6_rift.entityLane(bf, ally) == a1 then
			list[#list + 1] = ally
		end
	end

	table.sort(list, function(a, b)
		return (a.x or 0) > (b.x or 0)
	end)

	for j = #list, M.count(bf) + 1, -1 do
		list[j] = nil
	end

	return list
end

function M.landing(bf, unit, a1)
	local v1 = tonumber(unit.x) or 0
	local px, py = stage6_rift.clampGroundPointToLane(bf, -1, v1, 1000000000)
	local px2, py2 = stage6_rift.clampGroundPointToLane(bf, 1, v1, -1000000000)
	local v2 = tonumber(unit.y) or 0

	if bf.entityMarshFootPoint then
		local v3

		v3, v2 = bf:entityMarshFootPoint(unit)
	end

	local v4 = v2 - (tonumber(unit.y) or 0)
	local v5 = a1 > 0 and py - (v2 - py2) or py2 + (py - v2)
	local v6 = {
		side = "ally",
		x = v1,
		y = v5 - v4
	}
	local v7 = a1 > 0 and -1 or 1

	for i = 1, 40 do
		if stage6_rift.entityLane(bf, v6) == -a1 and not stage6_rift.entityStandingOnRift(bf, v6) then
			break
		end

		v6.y = v6.y + v7
	end

	local area = bf.area

	if area and tonumber(area.y) then
		v6.y = math.max(area.y, math.min(area.y + (area.h or 0), v6.y))
	end

	return v1, v6.y
end

function M.beginBattle(bf)
	bf._shadowWing = nil

	for i, ally in ipairs(bf.allies or {}) do
		ally._shadowWing, ally._shadowWingHidden = nil
	end

	if not fn2(bf) then
		return
	end

	bf._shadowWing = {
		seen = {
			[-1] = false,
			[1] = false
		}
	}
end

local function fn5(a1)
	a1._stage6RiftSafeX, a1._stage6RiftSafeY, a1._stage6RiftSlideSign = nil
end

local function fn6(a1, fx)
	local seg = (M.LOOKS[fx.look] or M.LOOKS.dash)[fx.seg]
	local v1 = tonumber(a1.x) or 0
	local v2 = tonumber(a1.y) or 0
	local v3 = v1
	local v4 = v2

	if seg.move then
		v3, v4 = fx.toX, fx.toY
	end

	a1._marshDriveAir = {
		height = 0,
		shadowWing = true,
		t = 0,
		dur = seg.dur,
		startX = v1,
		startY = v2,
		landingX = v3,
		landingY = v4
	}
	a1._shadowWingHidden = seg.hidden or nil
end

function M.sinkK(self)
	local shadowWing = self and self._shadowWing

	if not shadowWing or shadowWing.phase ~= "fly" then
		return 0
	end

	local v1 = (M.LOOKS[shadowWing.look] or {})[shadowWing.seg]
	local marshDriveAir = self._marshDriveAir

	if not v1 or not marshDriveAir or not marshDriveAir.shadowWing then
		return 0
	end

	local dur = math.max(0, math.min(1, (tonumber(marshDriveAir.t) or 0) / math.max(0.01, tonumber(marshDriveAir.dur) or 1)))

	if v1.sink == "down" then
		return fn1(dur)
	end

	if v1.sink == "up" then
		return 1 - fn1(dur)
	end

	return v1.hidden and shadowWing.look == "sink" and 1 or 0
end

local function fn7(bf, unit, a1)
	local v1, v2 = M.landing(bf, unit, a1)

	unit._shadowWing = {
		seg = 1,
		phase = "fly",
		t = 0,
		look = M.LOOKS[M.LOOK] and M.LOOK or "dash",
		bf = bf,
		fromX = unit.x,
		fromY = unit.y,
		toX = v1,
		toY = v2,
		lane = a1
	}

	fn6(unit, unit._shadowWing)

	unit._kb, unit._posLerp = nil
	unit._suppressAttack, unit._casting, unit._meleeLoop, unit.shotPending = true, false, false, false
	unit.pendingTarget, unit.target = nil

	local name = unit.anim and tostring(unit.anim.name or "") or ""

	if unit.anim and (name:sub(1, 6) == "attack" or name == "throw" or name == "reload") then
		unit.anim.name, unit.anim.frame, unit.anim.t = "idle", 1, 0
	end

	fn5(unit)
end

function M.update(bf, dt)
	local shadowWing = bf and bf._shadowWing

	if not shadowWing or bf.mode ~= "battle" or not fn3(bf) then
		return
	end

	dt = math.max(0, tonumber(dt) or 0)

	for i, ally in ipairs(bf.allies or {}) do
		local shadowWing2 = ally._shadowWing

		if shadowWing2 then
			shadowWing2.t = shadowWing2.t + dt

			if shadowWing2.phase == "fly" then
				local marshDriveAir = ally._marshDriveAir

				fn5(ally)

				if not ally.alive or not not ally.dying then
					ally._shadowWing, ally._shadowWingHidden = nil
				elseif marshDriveAir and marshDriveAir.shadowWing and marshDriveAir.landed and shadowWing2.seg < #(M.LOOKS[shadowWing2.look] or M.LOOKS.dash) then
					shadowWing2.seg = shadowWing2.seg + 1

					fn6(ally, shadowWing2)
				elseif not marshDriveAir or marshDriveAir.landed or not marshDriveAir.shadowWing then
					ally._shadowWingHidden = nil
					ally._shadowWing = {
						phase = "land",
						t = 0,
						x = ally.x,
						y = ally.y,
						lane = shadowWing2.lane,
						look = shadowWing2.look,
						flightT = shadowWing2.t,
						fromX = shadowWing2.fromX,
						fromY = shadowWing2.fromY,
						toX = shadowWing2.toX,
						toY = shadowWing2.toY,
						bf = bf
					}
					ally.target, ally.pendingTarget = nil
				end
			elseif shadowWing2.phase == "land" and shadowWing2.t >= M.LAND then
				ally._shadowWing = nil
			end
		end
	end

	local v1 = M.enemyLanes(bf)

	for j, item in ipairs({
		-1,
		1
	}) do
		if v1[item] then
			shadowWing.seen[item] = true
		end
	end

	local warn = shadowWing.warn

	if warn then
		warn.t = warn.t + dt

		local list = {}

		for k, unit in ipairs(warn.units) do
			if unit._shadowWing and unit._shadowWing.phase == "warn" and unit.alive and not unit.dying and gale_sword.free(unit) then
				list[#list + 1] = unit
				unit._shadowWing.t = warn.t
			elseif unit._shadowWing and unit._shadowWing.phase == "warn" then
				unit._shadowWing = nil
			end
		end

		warn.units = list

		if v1[warn.lane] or not list[1] then
			for i2, item2 in ipairs(list) do
				item2._shadowWing = nil
			end

			shadowWing.warn = nil
		elseif warn.t >= M.WARN then
			for i3, unit2 in ipairs(list) do
				fn7(bf, unit2, warn.lane)
			end

			shadowWing.warn, shadowWing.done = nil, true
		end

		return
	end

	if shadowWing.done then
		return
	end

	for i4, item3 in ipairs({
		-1,
		1
	}) do
		if shadowWing.seen[item3] and not v1[item3] and v1[-item3] then
			local v2 = M.crossers(bf, item3)

			if v2[1] then
				for i5, item4 in ipairs(v2) do
					item4._shadowWing = {
						phase = "warn",
						t = 0,
						lane = item3
					}
				end

				shadowWing.warn = {
					t = 0,
					lane = item3,
					units = v2
				}

				return
			end
		end
	end
end

return M
