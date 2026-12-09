-- Submodule: src.game.combat.wooden_watchtower

local stage6_rift = require("src.game.combat.stage6_rift")
local placement_area = require("src.game.combat.placement_area")

local M = {}

M.key = "WoodenWatchtower"
M.seatMarker = {
	x = 24.5,
	y = 48
}

local s1

local function isUnitAlive(unit)
	return unit and unit.alive ~= false and not unit.dying and (tonumber(unit.hp) or 1) > 0
end

function M.item(bf)
	for i, item in ipairs(bf and bf.ui and bf.ui._itemPurchased or {}) do
		if item.key == M.key then
			return item
		end
	end
end

function M.eligible(unit)
	if not unit or unit.isSummon or unit.isClone or unit.isShadowMinion or unit.isFireSpirit or unit.isUndyingSoul or unit.isTower then
		return false
	end

	if require("src.game.unit_abilities").cavalry_attack.isRanged(unit) then
		return true
	end

	local role = unit.role or unit.stats and unit.stats.role or unit.base and unit.base.role

	if role then
		return role == "archer" or role == "mage" or role == "ranged"
	end

	local sym = unit.sym

	return (sym == "A" or sym == "M" or sym == "Joker" or sym == "J") and require("src.game.combat").dust_cloak.baseRange(unit) >= 100
end

function M.mounted(unit)
	local watchtower = unit and unit._watchtower

	return watchtower and watchtower.owner == unit and not watchtower.destroyed and (watchtower.hp or 0) > 0 or false
end

function M.rect(bf, rect)
	local v1 = M.item(bf)

	rect = rect or bf and bf.area

	if not v1 or not rect then
		return
	end

	local allySize32 = math.max(1, math.floor((tonumber(bf.ui and bf.ui.battle and bf.ui.battle.allySize32) or 64) / 32))
	local v2
	local v3
	local v4
	local v5

	if bf.getRosterClamp then
		v2, v3, v4, v5 = bf:getRosterClamp(rect)
	end

	local v6 = math.max(rect.x + 26 * allySize32, v2 or rect.x)
	local v7 = math.max(v6, math.min(rect.x + rect.w - 26 * allySize32, v3 or rect.x + rect.w))
	local v8

	v8, v5 = v4 or rect.y + rect.h * 0.5, v5 or rect.y + rect.h * 0.85

	local v9 = math.floor(math.max(v6, math.min(v7, rect.x + rect.w * 0.2)) + 0.5)
	local v10 = v8
	local v11 = math.floor(v10 + 12 * allySize32 + 0.5)

	if stage6_rift.blocksWorldPoint(bf, v9, v11) then
		v9, v11 = placement_area.clampPoint(bf, v9, v11, 0, 0)
		v10 = v11 - 12 * allySize32
	end

	return {
		x = v9 - 25 * allySize32,
		y = v11 - 70 * allySize32,
		w = 50 * allySize32,
		h = 70 * allySize32,
		cx = v9,
		footY = v11,
		centerY = v10,
		scale = allySize32,
		minX = v6,
		maxX = v7,
		minY = v8,
		maxY = v5
	}
end

function M.contains(bf, a1, a2, rect)
	local v1 = M.rect(bf, rect)

	return v1 and a1 >= v1.x and a1 <= v1.x + v1.w and a2 >= v1.y + 10 * v1.scale and a2 < v1.y + v1.h * 0.6 or false
end

function M.visualY(unit, a1)
	return (a1 or unit and unit.y or 0) - (unit and unit._watchtowerSeatLift or 0) - (unit and unit._held and unit.lift and math.floor((unit.lift.offset or 0) + 0.5) or 0)
end

function M.canBoard(bf, unit)
	if not bf or bf.mode == "battle" or not M.item(bf) or not M.eligible(unit) then
		return false
	end

	local v1 = false

	for i, rosterUnit in ipairs(bf.rosterUnits or {}) do
		if rosterUnit == unit then
			v1 = true
		end

		if rosterUnit ~= unit and rosterUnit._watchtowerSeated then
			return false
		end
	end

	return v1
end

function M.frameBox(bf, unit, getUnitAssetForAlly, a1, a2, a3)
	local v1 = unit.x
	local v2 = unit.y

	unit.x, unit.y = a1, a2

	local v3, v4, v5 = require("src.ui.widgets").sprite_anchor.allyTransform(unit, getUnitAssetForAlly, a3, bf and bf.ui and bf.ui.battle)

	unit.x, unit.y = v1, v2

	return v3, v4, v5
end

function M.dragRegion(bf, unit, a1, a2, rect)
	if not M.canBoard(bf, unit) then
		return false
	end

	local v1 = M.rect(bf, rect)

	if not v1 then
		return false
	end

	local getUnitAssetForAlly = bf.getUnitAssetForAlly and bf:getUnitAssetForAlly(unit)

	a2 = M.visualY(unit, a2)

	local v2
	local v3
	local v4
	local v5

	if getUnitAssetForAlly then
		local v6
		local v7

		v2, v3, v7 = M.frameBox(bf, unit, getUnitAssetForAlly, a1, a2, 32 * v1.scale)
		v4, v5 = (getUnitAssetForAlly.frameW or 32) * v7, (getUnitAssetForAlly.frameH or 32) * v7
	else
		v2, v3, v4, v5 = a1 - 16 * v1.scale, a2 - 16 * v1.scale, 32 * v1.scale, 32 * v1.scale
	end

	return v2 + v4 >= v1.x and v2 <= v1.x + v1.w and v3 + v5 >= v1.y and v3 <= v1.footY
end

function M.overlaps(bf, unit, a1, a2, rect)
	if not unit then
		return false
	end

	a1, a2 = a1 or unit.x or 0, a2 or unit.y or 0

	if not M.dragRegion(bf, unit, a1, a2, rect) then
		return false
	end

	local v1 = M.rect(bf, rect)
	local getUnitAssetForAlly = bf.getUnitAssetForAlly and bf:getUnitAssetForAlly(unit)
	local name = unit.anim and unit.anim.name or "idle"
	local frame = unit.anim and unit.anim.frame or 1
	local quads = getUnitAssetForAlly and getUnitAssetForAlly.quads and getUnitAssetForAlly.quads[name] and getUnitAssetForAlly.quads[name][frame]

	if not quads and getUnitAssetForAlly and getUnitAssetForAlly.quads and getUnitAssetForAlly.quads.idle then
		quads = getUnitAssetForAlly.quads.idle[1]
	end

	if not quads or not getUnitAssetForAlly.imageData then
		return M.contains(bf, a1, M.visualY(unit, a2), rect)
	end

	if not s1 then
		s1 = love.image.newImageData("src/sprites/background/mainbackground/Watchtower.png")
	end

	local qx, qy, qw, qh = quads:getViewport()
	local v2, v3, v4 = M.frameBox(bf, unit, getUnitAssetForAlly, a1, M.visualY(unit, a2), 32 * v1.scale)
	local v5 = math.max(v2, v1.x)
	local v6 = math.min(v2 + qw * v4, v1.x + v1.w)
	local v7 = math.max(v3, v1.y)
	local v8 = math.min(v3 + qh * v4, v1.y + v1.h * 0.6)

	for i = v7, v8 - 1 do
		for j = v5, v6 - 1 do
			local scale = math.floor((j - v1.x) / v1.scale)
			local scale2 = math.floor((i - v1.y) / v1.scale)
			local pxR, pxG, pxB, pxA = s1:getPixel(scale, scale2)

			if pxA > 0.01 then
				local v9 = math.floor((j - v2) / v4)
				local v10 = math.floor((i - v3) / v4)

				if (unit.facing or 1) < 0 then
					v9 = qw - 1 - v9
				end

				local pxR2, pxG2, pxB2, pxA2 = getUnitAssetForAlly.imageData:getPixel(qx + v9, qy + v10)

				if pxA2 > 0.01 then
					return true
				end
			end
		end
	end

	return false
end

function M.unboard(bf, rosterUnit)
	if not bf or bf.mode == "battle" or not rosterUnit then
		return false
	end

	rosterUnit._watchtowerSeated, rosterUnit._watchtowerSeatLift = nil

	return true
end

function M.board(bf, unit, a1, a2, rect)
	if not M.canBoard(bf, unit) then
		return false
	end

	local getUnitAssetForAlly = bf.getUnitAssetForAlly and bf:getUnitAssetForAlly(unit)

	if getUnitAssetForAlly and getUnitAssetForAlly.imageData then
		if not M.overlaps(bf, unit, nil, nil, rect) then
			return false
		end
	elseif not M.contains(bf, a1, a2, rect) then
		return false
	end

	unit._watchtowerSeated = true
	unit._held, unit.lift = false

	M.update(bf, 0, rect)

	return true
end

function M.footOffset(bf, unit, getUnitAssetForAlly, a1)
	local SpriteAnchor = require("src.ui.widgets").sprite_anchor
	local v1 = SpriteAnchor.idleFootScan(getUnitAssetForAlly)
	local v2 = SpriteAnchor.idleFootX(getUnitAssetForAlly)

	if not v1 or not v2 then
		return nil
	end

	local v3, v4, v5 = M.frameBox(bf, unit, getUnitAssetForAlly, 0, 0, a1)

	if (tonumber(unit.facing) or 1) < 0 then
		v2 = (tonumber(getUnitAssetForAlly.frameW) or 32) - v2
	end

	return v3 + v2 * v5, v4 + (v1.row + 1) * v5
end

function M.anchor(bf, unit, fx)
	if not unit or not fx then
		return
	end

	local v1 = fx.scale * 32
	local v2 = 0
	local v3 = v1 * 0.375
	local getUnitAssetForAlly = bf.getUnitAssetForAlly and bf:getUnitAssetForAlly(unit)
	local v4
	local v5

	if getUnitAssetForAlly then
		v4, v5 = M.footOffset(bf, unit, getUnitAssetForAlly, v1)
	end

	if v4 then
		v2, v3 = v4, v5
	elseif bf.entitySpriteBoundsWorld then
		local v6, v7, v8, v9 = bf:entitySpriteBoundsWorld(unit, v1, true)

		if v6 and v7 and v8 and v9 then
			v2, v3 = v6 + v8 * 0.5 - (unit.x or 0), v7 + v9 - (unit.y or 0)
		end
	end

	unit.x = math.floor(fx.x + M.seatMarker.x * fx.scale - v2 + 0.5)
	unit.y = math.floor(fx.footY - v3 + 0.5)
	unit._watchtowerSeatLift = fx.footY - (fx.y + M.seatMarker.y * fx.scale)

	if M.mounted(unit) then
		unit._watchtower.rect = fx
	end

	unit._kb, unit._posLerp, unit._stage6RiftPlacementSafeX, unit._stage6RiftPlacementSafeY = nil

	if unit.promoteVis then
		unit.promoteVis.prevX, unit.promoteVis.prevY = unit.x, unit.y
	end
end

function M.attackPoint(unit)
	local rect = M.mounted(unit) and unit._watchtower.rect

	if not rect then
		return
	end

	if not s1 then
		s1 = love.image.newImageData("src/sprites/background/mainbackground/Watchtower.png")
	end

	local v1
	local v2
	local v3

	for i = 0, math.floor(s1:getHeight() * 0.9) - 1 do
		for j = 0, s1:getWidth() - 1 do
			local pxR, pxG, pxB, pxA = s1:getPixel(j, i)

			if pxA > 0.05 then
				local v4 = (j + 0.5 - M.seatMarker.x)^2 + (i + 0.5 - M.seatMarker.y)^2

				if not v3 or v4 < v3 then
					v1, v2, v3 = j, i, v4
				end
			end
		end
	end

	if v1 then
		return rect.x + (v1 + 0.5) * rect.scale, rect.y + (v2 + 0.5) * rect.scale
	end
end

function M.updateCollider(bf, a1, a2)
	local v1 = M.rect(bf)

	if not v1 then
		return
	end

	a1.colX, a1.colY, a1.colW, a1.colH = v1.x + 3 * v1.scale, v1.y + 10 * v1.scale, 44 * v1.scale, 53 * v1.scale
	a1._bodyColX, a1._bodyColY = v1.x + 3 * v1.scale, v1.y + 40 * v1.scale
	a1._bodyColW, a1._bodyColH = 44 * v1.scale, 23 * v1.scale
	a1._visWidth = a1._bodyColW
	a1._visCenterXOff, a1._visCenterYOff = v1.cx - a1.x, v1.footY - 20 * v1.scale - a1.y
end

function M.projectileHit(self, a1, a2)
	local rect = a2 and a2._watchtower and a2._watchtower.rect

	if not rect then
		return false
	end

	if not s1 then
		s1 = love.image.newImageData("src/sprites/background/mainbackground/Watchtower.png")
	end

	local frame = a1 and a1.quads and a1.quads[self.frame or 1]

	if not a1 or not a1.imageData or not frame then
		local scale = math.floor(((self.x or 0) - rect.x) / rect.scale)
		local scale2 = math.floor(((self.y or 0) - rect.y) / rect.scale)

		if scale < 0 or scale2 < 0 or scale >= s1:getWidth() or scale2 >= math.floor(s1:getHeight() * 0.9) then
			return false
		end

		local pxR, pxG, pxB, pxA = s1:getPixel(scale, scale2)

		return pxA > 0.05
	end

	local qx, qy, qw, qh = frame:getViewport()
	local scale3 = tonumber(self.scale) or 2
	local cosA = math.cos(self.rot or 0)
	local sinA = math.sin(self.rot or 0)

	for i = 0, qh - 1 do
		for j = 0, qw - 1 do
			local pxR2, pxG2, pxB2, pxA2 = a1.imageData:getPixel(qx + j, qy + i)

			if pxA2 > 0.05 then
				local v1 = (j + 0.5 - qw * 0.5) * scale3
				local v2 = (i + 0.5 - qh * 0.5) * scale3
				local v3 = (self.x or 0) + v1 * cosA - v2 * sinA
				local v4 = (self.y or 0) + v1 * sinA + v2 * cosA
				local scale4 = math.floor((v3 - rect.x) / rect.scale)
				local scale5 = math.floor((v4 - rect.y) / rect.scale)

				if scale4 >= 0 and scale5 >= 0 and scale4 < s1:getWidth() and scale5 < math.floor(s1:getHeight() * 0.9) then
					local pxR3, pxG3, pxB3, pxA3 = s1:getPixel(scale4, scale5)

					if pxA3 > 0.05 then
						return true, v3, v4
					end
				end
			end
		end
	end

	return false
end

function M.laserHit(self, a1)
	local rect = a1 and a1._watchtower and a1._watchtower.rect

	if not rect then
		return
	end

	if not s1 then
		s1 = love.image.newImageData("src/sprites/background/mainbackground/Watchtower.png")
	end

	local startX = self.startX or self.x or 0
	local startY = self.startY or self.y or 0
	local v1 = (self.x or startX) - startX
	local v2 = (self.y or startY) - startY
	local dist = math.sqrt(v1 * v1 + v2 * v2)

	if dist < 0.001 then
		return
	end

	for i = math.max(0, self.minHitTravel or 0), dist do
		local v3 = startX + v1 * i / dist
		local v4 = startY + v2 * i / dist
		local scale = math.floor((v3 - rect.x) / rect.scale)
		local scale2 = math.floor((v4 - rect.y) / rect.scale)

		if scale >= 0 and scale2 >= 0 and scale < s1:getWidth() and scale2 < math.floor(s1:getHeight() * 0.9) then
			local pxR, pxG, pxB, pxA = s1:getPixel(scale, scale2)

			if pxA > 0.05 then
				return v3, v4
			end
		end
	end
end

function M.beginBattle(bf)
	bf._woodenWatchtower = nil

	if not M.item(bf) then
		return
	end

	local v1 = {
		hp = 0,
		maxhp = 0,
		destroyed = false,
		ui = bf.ui
	}

	bf._woodenWatchtower = v1

	for i, unit in ipairs(bf.allies or {}) do
		local rosterIndex = bf.rosterUnits and bf.rosterUnits[unit.rosterIndex]

		if rosterIndex and rosterIndex._watchtowerSeated and M.eligible(unit) and isUnitAlive(unit) then
			v1.owner = unit
			v1.hp = math.max(1, (tonumber(unit.maxhp) or 1) * 0.6)
			v1.maxhp = v1.hp
			v1.range = require("src.game.item").levelValue(M.item(bf), "rangeBonus", M.item(bf).rangeBonus or 100)
			unit._watchtower = v1
			unit.distance = (tonumber(unit.distance) or 50) + v1.range

			M.anchor(bf, unit, M.rect(bf))

			break
		end
	end
end

function M.destroy(unit, a1)
	if not M.mounted(unit) then
		return false
	end

	local watchtower = unit._watchtower

	watchtower.destroyed, watchtower.hp, watchtower.breakT = true, 0, 0.4

	if not a1 then
		require("src.audio.procedural_audio").playWatchtowerCollapse(watchtower.ui)
	end

	local range = watchtower.range or 100

	unit.distance = math.max(0, (tonumber(unit.distance) or range) - range)
	unit._watchtowerSeatLift, unit._watchtower = nil

	return true
end

function M.absorb(unit, a1, a2, opts)
	local v1 = math.max(0, tonumber(a1) or 0)

	if not M.mounted(unit) or a2 == unit or opts and (opts.hpCost or opts.hpLoss or opts.healthCost or opts.selfDamage or opts.battlefieldLock) then
		return v1, 0
	end

	local watchtower = unit._watchtower
	local hp = math.min(v1, watchtower.hp)

	if hp > 0 then
		watchtower.hitT = 0.18
	end

	if hp >= watchtower.hp then
		M.destroy(unit)
	else
		watchtower.hp = watchtower.hp - hp
	end

	return v1 - hp, hp
end

function M.specialTarget(unit, a1)
	if not M.mounted(unit) then
		return false
	end

	unit._watchtower.lastCause = a1

	return M.destroy(unit)
end

function M.targets(unit, a1, fn, bf)
	if not unit or unit.side ~= "enemy" then
		return a1
	end

	if not require("src.game.combat").decoy_dummy.canTarget(unit) then
		local v1

		for i, item in ipairs(a1 or {}) do
			if item.isDecoyDummy then
				if not v1 then
					v1 = {}

					for j = 1, i - 1 do
						v1[#v1 + 1] = a1[j]
					end
				end
			elseif v1 then
				v1[#v1 + 1] = item
			end
		end

		a1 = v1 or a1
	end

	local decoyDummyTarget = require("src.game.combat").decoy_dummy.target(bf, unit)

	if decoyDummyTarget and (not fn or fn(decoyDummyTarget)) then
		return {
			decoyDummyTarget
		}
	end

	local v2 = false

	for k, unit2 in ipairs(a1 or {}) do
		if M.mounted(unit2) then
			v2 = true

			break
		end
	end

	if not v2 then
		return a1
	end

	local v3 = {}
	local v4 = {}

	for i2, unit3 in ipairs(a1 or {}) do
		if isUnitAlive(unit3) and not unit3.isUndyingSoul and not unit3._venomMawSwallowed and not unit3._wastelandPiperCharm and (not fn or fn(unit3)) then
			local v5 = M.mounted(unit3) and v4 or v3

			v5[#v5 + 1] = unit3
		end
	end

	for i3, unit4 in ipairs(bf and bf.allies or a1 or {}) do
		if isUnitAlive(unit4) and not M.mounted(unit4) and not unit4.isUndyingSoul and not unit4._venomMawSwallowed and not unit4._wastelandPiperCharm and (not unit4.isDecoyDummy or require("src.game.combat").decoy_dummy.canTarget(unit)) then
			return v3
		end
	end

	return v4
end

function M.update(bf, a1, rect)
	if not bf then
		return
	end

	local fx = M.rect(bf, rect)

	if bf.mode == "battle" then
		local woodenWatchtower = bf._woodenWatchtower

		if not woodenWatchtower then
			return
		end

		woodenWatchtower.hitT = math.max(0, (woodenWatchtower.hitT or 0) - a1)
		woodenWatchtower.breakT = math.max(0, (woodenWatchtower.breakT or 0) - a1)

		if woodenWatchtower.owner and M.mounted(woodenWatchtower.owner) then
			for i, unit in ipairs(bf.enemies or {}) do
				if unit.pendingTarget == woodenWatchtower.owner and #M.targets(unit, {
					woodenWatchtower.owner
				}, nil, bf) == 0 then
					unit.pendingTarget, unit.shotPending = nil, false
				end
			end

			if not isUnitAlive(woodenWatchtower.owner) then
				M.destroy(woodenWatchtower.owner)
			elseif fx then
				M.anchor(bf, woodenWatchtower.owner, fx)
			end
		end
	else
		for j, unit2 in ipairs(bf.rosterUnits or {}) do
			if not unit2._watchtowerSeated then
				unit2._watchtowerSeatLift = nil
			elseif fx and M.eligible(unit2) and not unit2._held then
				M.anchor(bf, unit2, fx)
			elseif not fx or not M.eligible(unit2) then
				M.unboard(bf, unit2)
			end
		end
	end
end

function M.endBattle(self)
	local woodenWatchtower = self._woodenWatchtower

	if woodenWatchtower and woodenWatchtower.owner then
		M.destroy(woodenWatchtower.owner, true)
	end

	self._woodenWatchtower = nil
end

function M.applyStatPreview(unit, a1, bf)
	if unit and a1 and a1._watchtowerSeated and M.item(bf) and bf.mode ~= "battle" then
		unit.distance = (unit.distance or 0) + require("src.game.item").levelValue(M.item(bf), "rangeBonus", M.item(bf).rangeBonus or 100)
	end
end

return M
