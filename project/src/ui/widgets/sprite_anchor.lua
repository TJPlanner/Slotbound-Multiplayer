-- Submodule: src.ui.widgets.sprite_anchor

local M = {
	uniformScale = function(a1, a2)
		local frameH = tonumber(a1 and (a1.pixelScaleBase or a1.frameH)) or 32

		return (tonumber(a2) or 32) / (frameH > 0 and frameH or 32)
	end,
	classCardY = function(a1, a2, a3, a4, a5)
		local v1 = math.min(a3 / 32, a4 / 32)

		if v1 >= 1 then
			v1 = math.floor(v1)
		end

		local v2 = 32 * v1
		local v3 = a5 + math.floor((a4 - v2) * 0.5 + 0.5) + v2
		local idle = a1 and a1.bounds and a1.bounds.idle
		local v4 = idle and idle[1]

		return v3 - (v4 and v4.y + v4.h or a1 and a1.frameH or 32) * a2, v3
	end
}

function M.classCardShadow(self, symbol, a1, a2, a3, a4, a5)
	a4 = a4 or {}

	local shadow = a4.shadow or {}
	local frameW = self.frameW or 32
	local frameH = math.max(1, self.frameH or 32)
	local allySize32 = tonumber(a4.allySize32) or 64

	if allySize32 <= 0 then
		allySize32 = 64
	end

	local v1 = M.uniformScale(self, allySize32)

	if M.quantized(symbol, self) then
		v1 = (frameW >= 48 or frameH >= 48) and math.max(1, math.ceil(allySize32 / frameW - 1e-06)) or math.max(1, math.floor(allySize32 / frameW + 0.5))
	elseif type(symbol) == "string" and symbol:find("ENEMY_", 1, true) then
		v1 = M.enemyScale(allySize32)
	end

	local v2 = v1
	local v3 = frameW * 0.5
	local v4 = frameH

	if symbol ~= "W" and symbol ~= "A" and symbol ~= "S" and symbol ~= "M" and symbol ~= "D" and symbol ~= "H" then
		v1 = M.isEnemySym(symbol) and M.enemyScale(allySize32) or math.max(1, math.floor(allySize32 / frameW + 0.5))

		local v5 = math.floor((allySize32 - frameW * v1) * 0.5 + 0.5)

		v3 = (math.floor((allySize32 - frameW * v2) * 0.5 + 0.5) + frameW * v2 * 0.5 - v5) / v1
	end

	local idle = self.bounds and self.bounds.idle and self.bounds.idle[1]

	if a5 then
		local magnusSpriteOffset = a4.magnusSpriteOffset or {}

		v3 = (idle and idle.x + idle.w * 0.5 or v3) - math.floor((magnusSpriteOffset.x or -3) * v1 + 0.5) / v1
		v4 = (allySize32 - (idle and math.floor(allySize32 - (idle.y + idle.h) * v1 + 0.5) or 0) - math.floor((magnusSpriteOffset.y or -1) * v1 + 0.5)) / v1
	end

	if self.shadowFromIdleFoot then
		v3 = v3 + M.footOffsetX(self, v2 / v1, 1)
	end

	local v6 = v3 + (symbol == "H" and (shadow.cavalryOffsetXPx or 0) or 0) / v1
	local v7 = v4 + (shadow.yOffsetPx or 0) / v1

	return a1 + v6 * a3, a2 + v7 * a3, a3 * v2 / v1
end

function M.idleFootScan(self)
	if not self then
		return nil
	end

	if self._idleFootScan ~= nil then
		return self._idleFootScan or nil
	end

	local idle = self.quads and self.quads.idle and self.quads.idle[1]

	if not idle or not self.imageData then
		return nil
	end

	self._idleFootScan = false

	local imageData = self.imageData
	local qx, qy, qw, qh = idle:getViewport()
	local v1 = {}
	local v2 = {}
	local v3
	local row
	local v4 = qw
	local v5 = -1

	for i = 0, qh - 1 do
		local list = {}
		local count = 0

		while count < qw do
			local pxR, pxG, pxB, pxA = imageData:getPixel(qx + count, qy + i)

			if pxA > 0 then
				local v6 = count

				while qw > count + 1 and select(4, imageData:getPixel(qx + count + 1, qy + i)) > 0 do
					count = count + 1
				end

				list[#list + 1] = {
					l = v6,
					r = count
				}

				for j = v6, count do
					v1[i * qw + j] = true
				end

				v4, v5 = math.min(v4, v6), math.max(v5, count)
			end

			count = count + 1
		end

		v2[i] = list

		if #list > 0 then
			v3 = v3 or i
			row = i
		end
	end

	if not row then
		self._idleFootCenterX = false

		return nil
	end

	local v7 = v2[row]
	local v8 = {
		foot = (v7[1].l + v7[#v7].r + 1) * 0.5,
		row = row,
		lowest = (v7[1].l + v7[#v7].r + 1) * 0.5
	}
	local v9 = {}
	local v10 = 0

	local function fn2(a1, a2)
		if a1 < 0 or a2 < 0 or a1 >= qw or a2 >= qh then
			return 0
		end

		return v9[a2 * qw + a1]
	end

	for k = 0, qh - 1 do
		for i2 = 0, qw - 1 do
			v9[k * qw + i2] = v1[k * qw + i2] and math.min(fn2(i2 - 1, k), fn2(i2 - 1, k - 1), fn2(i2, k - 1), fn2(i2 + 1, k - 1)) + 1 or 0
		end
	end

	for i3 = qh - 1, 0, -1 do
		for i4 = qw - 1, 0, -1 do
			local v11 = i3 * qw + i4

			if v9[v11] > 0 then
				v9[v11] = math.min(v9[v11], fn2(i4 + 1, i3) + 1, fn2(i4 + 1, i3 + 1) + 1, fn2(i4, i3 + 1) + 1, fn2(i4 - 1, i3 + 1) + 1)
				v10 = math.max(v10, v9[v11])
			end
		end
	end

	local v12 = math.max(2, math.ceil(v10 * 0.5))
	local list2 = {}

	for k2, v in pairs(v9) do
		if v12 <= v then
			list2[#list2 + 1] = k2 % qw
		end
	end

	if #list2 > 0 then
		table.sort(list2)

		local v13 = list2[math.floor((#list2 + 1) / 2)] + 0.5

		v8.mid = v13

		local v14 = math.max(3, (v5 - v4 + 1) * 0.2)

		local function fn3(a1)
			return math.max(0, a1.l - v13, v13 - (a1.r + 1))
		end

		local v15 = {}

		for i5 = row, row - math.floor((row - v3 + 1) * 0.5), -1 do
			local list3 = {}
			local list4 = {}
			local v16 = false
			local v17
			local v18

			for i6, item in ipairs(v2[i5]) do
				local v19 = false

				for i7, item2 in ipairs(v15) do
					if item.r >= item2.l - 1 and item.l <= item2.r + 1 then
						v19 = true
					end
				end

				if not v19 then
					list3[#list3 + 1] = item

					if v14 >= fn3(item) then
						v16 = true
					end

					v17, v18 = math.min(v17 or item.l, item.l), math.max(v18 or item.r, item.r)
				else
					list4[#list4 + 1] = item
				end
			end

			if v16 or v17 and v17 <= v13 and v13 <= v18 + 1 then
				v8.foot, v8.row = (v17 + v18 + 1) * 0.5, i5

				break
			end

			for i8, item3 in ipairs(list3) do
				list4[#list4 + 1] = item3
			end

			v15 = list4
		end
	end

	self._idleFootScan = v8
	self._idleFootCenterX = v8.foot

	return v8
end

function M.idleBodyTop(self)
	if not self then
		return nil
	end

	if self._idleBodyTop ~= nil then
		return self._idleBodyTop or nil
	end

	local idle = self.quads and self.quads.idle and self.quads.idle[1]

	if not idle or not self.imageData then
		return nil
	end

	self._idleBodyTop = false

	local imageData = self.imageData
	local qx, qy, qw, qh = idle:getViewport()

	for i = 0, qh - 1 do
		local count = 0

		for j = 0, qw - 1 do
			if select(4, imageData:getPixel(qx + j, qy + i)) > 0 then
				count = count + 1
			end
		end

		if count >= 6 then
			self._idleBodyTop = i

			return i
		end
	end

	return nil
end

function M.idleFootX(self)
	if not self then
		return nil
	end

	if self.reviewedFootX then
		return self.reviewedFootX
	end

	local v1 = M.idleFootScan(self)

	return v1 and v1.foot or nil
end

function M.idleMark(self, unit, a1)
	if not self or not unit then
		return nil
	end

	local v1 = unit.side == "ally"
	local v2

	if v1 then
		v2 = self.getUnitAssetForAlly and self:getUnitAssetForAlly(unit)
	else
		v2 = self.getUnitAssetForEnemy and self:getUnitAssetForEnemy(unit)
	end

	local v3 = v2 and M.idleFootX(v2)

	if not v3 then
		return nil
	end

	local frameW = v2.frameW or 32
	local frameH = v2.frameH or 32
	local idle = v2.bounds and v2.bounds.idle and v2.bounds.idle[1]
	local v4 = idle and idle.y + idle.h * (a1 or 0.66) or frameH * (a1 or 0.66)
	local battle = self.ui and self.ui.battle
	local allySize32 = tonumber(battle and battle.allySize32) or 64

	if allySize32 <= 0 then
		allySize32 = 64
	end

	if v1 then
		local v5, v6, v7 = M.allyTransform(unit, v2, allySize32, battle)

		if (tonumber(unit.facing) or 1) < 0 then
			v3 = frameW - v3
		end

		return v5 + v3 * v7, v6 + v4 * v7
	end

	local v8 = math.max(1, math.floor(allySize32 / 32 + 0.5))

	if (tonumber(unit.facing) or -1) < 0 then
		v3 = frameW - v3
	end

	return (unit.x or 0) + (v3 - frameW * 0.5) * v8 + (tonumber(unit._enemyTurnX) or 0), (unit.y or 0) + (v4 - frameH * 0.5) * v8
end

function M.footOffsetX(self, a1, a2)
	local v1 = M.idleFootX(self)

	if not v1 then
		return 0
	end

	local v2 = (tonumber(a2) or 1) < 0 and -1 or 1

	return (v1 - (self.frameW or 32) * 0.5) * math.abs(a1 or 1) * v2
end

function M.turnPx(self)
	if not self then
		return nil
	end

	if self._turnPx == nil then
		local valType = type(self.shadowFootAnchor) == "table" and tonumber(self.shadowFootAnchor.x) or M.idleFootX(self)

		self._turnPx = valType and 2 * valType - (tonumber(self.frameW) or 32) or false
	end

	return self._turnPx or nil
end

function M.enemyTurnX(unit, a1, a2)
	if not unit or not a1 then
		return 0
	end

	if (tonumber(unit._spaceKnightWindupFacing) or tonumber(unit._twinStarBarrierFacing) or tonumber(unit._starJudgeScaleFacing) or tonumber(unit.facing) or -1) < 0 then
		return 0
	end

	local v1 = M.turnPx(a1)

	if not v1 then
		return 0
	end

	return -math.floor(v1 * math.abs(tonumber(a2) or 1) + 0.5)
end

function M.turnShift(unit, a1, a2)
	if not unit or not a1 then
		return 0
	end

	if (tonumber(unit._spaceKnightWindupFacing) or tonumber(unit.facing) or 1) >= 0 then
		return 0
	end

	local v1 = M.turnPx(a1)

	if not v1 then
		return 0
	end

	return math.floor(v1 * math.abs(tonumber(a2) or 1) + 0.5)
end

local function fn1(unit, a1, allySize32, battle, a2)
	if not (unit.subclass == "마그누스" or unit.subclassName == "마그누스" or unit.subclassKey == "마그누스") then
		return 0, 0
	end

	local promoteVis = unit.promoteVis

	if promoteVis and (promoteVis.t or 0) < (promoteVis.hold or 0.45) then
		return 0, 0
	end

	allySize32 = tonumber(allySize32) or 32
	a2 = tonumber(a2) or tonumber(unit.x) or 0

	local frameW = a1.frameW or 32
	local v1 = allySize32 / math.max(1, a1.frameH or 32)
	local v2 = frameW * v1
	local idle = a1.bounds and a1.bounds.idle and a1.bounds.idle[1]
	local v3 = idle and (idle.x + idle.w * 0.5 - frameW * 0.5) * v1 or 0
	local v4 = math.floor(a2 - allySize32 / 2) + math.floor((allySize32 - v2) / 2 + 0.5) - v3 - math.floor(a2 - v2 * 0.5)
	local v5 = idle and math.floor(allySize32 - (idle.y + idle.h) * v1 + 0.5) or 0
	local magnusSpriteOffset = battle and battle.magnusSpriteOffset
	local v6 = v4 + math.floor((magnusSpriteOffset and magnusSpriteOffset.x or -3) * v1 + 0.5)
	local v7 = v5 + math.floor((magnusSpriteOffset and magnusSpriteOffset.y or -1) * v1 + 0.5)

	return v6, v7
end

function M.allyShift(unit, a1, a2, a3, a4, a5)
	if not unit or not a1 then
		return 0, 0
	end

	local v1, v2 = fn1(unit, a1, a2, a3, a4)

	return v1 + M.turnShift(unit, a1, a5 or M.uniformScale(a1, a2)), v2
end

function M.isEnemySym(self)
	return type(self) == "string" and self:find("ENEMY_", 1, true) == 1
end

function M.enemyScale(allySize32)
	return math.max(1, math.floor((tonumber(allySize32) or 32) / 32 + 0.5))
end

function M.allyTransform(unit, a1, allySize32, battle)
	local v1, v2, v3 = M.allyFrame(unit, a1, allySize32, battle)

	if unit then
		unit._turnShiftPx = M.turnPx(a1)
	end

	return v1 + M.turnShift(unit, a1, v3), v2, v3, v3
end

function M.allyFrame(unit, a1, allySize32, battle)
	unit, a1 = unit or {}, a1 or {}
	allySize32 = tonumber(allySize32) or 32

	local frameW = tonumber(a1.frameW) or 32
	local frameH = math.max(1, tonumber(a1.frameH) or 32)
	local v1 = tonumber(unit.x) or 0
	local v2 = tonumber(unit.y) or 0
	local sym = unit.sym
	local v3 = M.uniformScale(a1, allySize32)
	local v4 = math.floor(v1 - allySize32 * 0.5)
	local v5 = math.floor(v2 - allySize32 * 0.5)

	if a1.pixelScaleBase then
		v4 = math.floor(v1 - frameW * v3 * 0.5)
		v5 = v5 + allySize32 - frameH * v3
	elseif sym == "W" or sym == "S" or unit.isFlameSpirit then
		v4 = math.floor(v1 - frameW * v3 * 0.5)

		if sym == "W" then
			local v6, v7 = fn1(unit, a1, allySize32, battle, v1)

			v4, v5 = v4 + v6, v5 + v7
		end
	elseif sym == "M" or sym == "D" then
		if frameW >= 40 or frameH >= 40 then
			local v8 = allySize32 / math.max(1, frameW)

			v3 = (frameW >= 48 or frameH >= 48) and math.max(1, math.ceil(v8 - 1e-06)) or math.max(1, math.floor(v8 + 0.5))
			v4 = math.floor(v1 - frameW * v3 * 0.5)
			v5 = v5 + allySize32 - frameH * v3
		end
	elseif sym ~= "A" and sym ~= "H" then
		v3 = M.isEnemySym(sym) and M.enemyScale(allySize32) or math.max(1, math.floor(allySize32 / math.max(1, frameW) + 0.5))
		v4 = math.floor(v1 - frameW * v3 * 0.5)
		v5 = v5 + allySize32 - frameH * v3
	end

	return v4, v5, v3, v3
end

function M.quantized(symbol, a1)
	return (symbol == "D" or symbol == "M") and a1 ~= nil and not a1.pixelScaleBase and ((tonumber(a1.frameW) or 0) >= 40 or (tonumber(a1.frameH) or 0) >= 40)
end

function M.rosterOffset(self, a1, a2, a3)
	return math.floor((a1 - self.frameW * a2 * a3) * 0.5 + 0.5), a1 - self.frameH * a2 - math.floor(self.frameH * a2 * (a3 - 1) * 0.5 + 0.5)
end

return M
