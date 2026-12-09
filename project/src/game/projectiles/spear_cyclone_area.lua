-- Submodule: src.game.projectiles.spear_cyclone_area

local M = {
	anchor = function(a1, a2, a3, a4, a5, a6, a7, a8)
		if not a1 or not a1.imageData or not a1.animations or not a1.animations.attack2 then
			return nil
		end

		local spearCycloneMarker = a1._spearCycloneMarker

		if spearCycloneMarker == nil then
			local frameW = a1.frameW or 32
			local frameH = a1.frameH or 32
			local v1 = a1.animations.attack2.y or 128
			local v2 = 0
			local v3 = 0
			local v4 = 0

			for i = 0, frameH - 1 do
				for j = 0, frameW - 1 do
					local pxR, pxG, pxB, pxA = a1.imageData:getPixel(frameW + j, v1 + i)

					if pxA > 0 and math.floor(pxR * 255 + 0.5) == 88 and math.floor(pxG * 255 + 0.5) == 57 and math.floor(pxB * 255 + 0.5) == 33 then
						v2, v3, v4 = v2 + j + 0.5, v3 + i + 0.5, v4 + 1
					end
				end
			end

			spearCycloneMarker = v4 > 0 and {
				x = v2 / v4,
				y = v3 / v4
			} or false
			a1._spearCycloneMarker = spearCycloneMarker
		end

		if not spearCycloneMarker then
			return nil
		end

		local v5 = (spearCycloneMarker.x - (a7 or 0)) * (a5 or 1)
		local v6 = (spearCycloneMarker.y - (a8 or 0)) * (a6 or 1)
		local cosA = math.cos(a4 or 0)
		local sinA = math.sin(a4 or 0)

		return a2 + v5 * cosA - v6 * sinA, a3 + v5 * sinA + v6 * cosA
	end
}

function M.worldAnchor(self, unit)
	local getUnitAssetForAlly = self.getUnitAssetForAlly and self:getUnitAssetForAlly(unit)

	if not getUnitAssetForAlly then
		return nil
	end

	local size = unit.skill and unit.skill.cycloneCast and unit.skill.cycloneCast.size or math.max(32, math.floor((self.ui and self.ui.battle and self.ui.battle.allySize32 or 32) / 32) * 32)
	local v1 = size / (getUnitAssetForAlly.frameH or 32)
	local v2 = math.floor((unit.x or 0) - (getUnitAssetForAlly.frameW or 32) * v1 * 0.5)
	local v3 = math.floor((unit.y or 0) - size * 0.5) - (unit._jumpYOffset or 0)
	local hitShake = unit.hitShake

	if hitShake and hitShake.t and hitShake.dur then
		local dur = math.max(0, math.min(1, hitShake.t / hitShake.dur))

		v2 = v2 + math.floor((hitShake.amp or 2) * (1 - dur) + 0.5) * (math.floor(hitShake.t * 60) % 2 == 0 and -1 or 1)
	end

	local attackFacing = unit._attackFacing or unit.facing or 1

	return M.anchor(getUnitAssetForAlly, v2, v3, 0, attackFacing < 0 and -v1 or v1, v1, attackFacing < 0 and (getUnitAssetForAlly.frameW or 32) or 0, 0)
end

local function fn1(a1, a2, a3)
	a2.style = a3
	a2.minX, a2.minY, a2.maxX, a2.maxY = math.huge, math.huge, -math.huge, -math.huge

	for i = 1, #a2, 2 do
		a2.minX = math.min(a2.minX, a2[i])
		a2.maxX = math.max(a2.maxX, a2[i])
		a2.minY = math.min(a2.minY, a2[i + 1])
		a2.maxY = math.max(a2.maxY, a2[i + 1])
	end

	a1[#a1 + 1] = a2
end

function M.shapes(a1, a2, a3, a4)
	local v1 = {}

	for i = 1, 2 do
		local v2 = a3 * 1.05 * (i == 1 and 1 + 0.06 * math.sin(a4 * 26) or 0.65)
		local v3 = v2 * 0.58
		local v4 = i == 1 and 0.7 or 0.5

		for j = 0, 95 do
			local v5 = j * math.pi / 48
			local v6 = (j + 1) * math.pi / 48

			local function fn2(a5, a6)
				local cosA = math.cos(a5)
				local sinA = math.sin(a5)
				local v24 = cosA / v2
				local v25 = sinA / v3
				local dist = math.sqrt(v24 * v24 + v25 * v25)

				return a1 + v2 * cosA + a6 * v4 * v24 / dist, a2 + v3 * sinA + a6 * v4 * v25 / dist
			end

			local v7, v8 = fn2(v5, 1)
			local v9, v10 = fn2(v6, 1)
			local v11, v12 = fn2(v6, -1)
			local v13, v14 = fn2(v5, -1)

			fn1(v1, {
				v7,
				v8,
				v9,
				v10,
				v11,
				v12,
				v13,
				v14
			}, i)
		end
	end

	for k = 0, 1 do
		local v15 = a4 * 16 * math.pi + k * math.pi

		for i2 = 0, 17 do
			local function fn3(a5, a6)
				local v24 = v15 - (1 - a5) * math.pi * 0.78
				local v25 = a3 * (0.8 + a5 * 0.2) + a6 * a5^0.6 * 2.1

				return a1 + math.cos(v24) * v25, a2 + math.sin(v24) * v25 * 0.58
			end

			local v16, v17 = fn3(i2 / 18, 1)
			local v18, v19 = fn3((i2 + 1) / 18, 1)
			local v20, v21 = fn3((i2 + 1) / 18, -1)
			local v22, v23 = fn3(i2 / 18, -1)

			fn1(v1, {
				v16,
				v17,
				v18,
				v19,
				v20,
				v21,
				v22,
				v23
			}, 3)
		end
	end

	return v1
end

function M.overlaps(self, a1, a2, a3, a4)
	if a1 > self.maxX or a1 + a3 < self.minX or a2 > self.maxY or a2 + a4 < self.minY then
		return false
	end

	for i = 1, #self, 2 do
		local v1 = i + 2

		if v1 > #self then
			v1 = 1
		end

		local v2 = -(self[v1 + 1] - self[i + 1])
		local v3 = self[v1] - self[i]
		local huge = math.huge
		local v4 = -math.huge

		for j = 1, #self, 2 do
			local v5 = self[j] * v2 + self[j + 1] * v3

			huge = math.min(huge, v5)
			v4 = math.max(v4, v5)
		end

		local v6 = (a1 + a3 * 0.5) * v2 + (a2 + a4 * 0.5) * v3
		local v7 = math.abs(v2) * a3 * 0.5 + math.abs(v3) * a4 * 0.5

		if huge > v6 + v7 or v4 < v6 - v7 then
			return false
		end
	end

	return true
end

function M.hitsTarget(a1, unit, a2)
	if not a2 or not a2.imageData or not a2.bounds or not a2.quads or not unit.colX or not unit.colY or not unit.colW or not unit.colH then
		return false
	end

	local name = unit.anim and unit.anim.name or "idle"

	if not a2.quads[name] then
		name = "idle"
	end

	local quads = a2.quads[name]

	if not quads then
		return false
	end

	local frame = math.max(1, math.min(unit.anim and unit.anim.frame or 1, #quads))
	local bounds = a2.bounds[name] and a2.bounds[name][frame]
	local quad = quads[frame]

	if not bounds or not quad or not (bounds.w > 0) or not (bounds.h > 0) then
		return false
	end

	local qx, qy = quad:getViewport()
	local v1 = unit.colW / bounds.w
	local v2 = unit.colH / bounds.h

	if v1 <= 0 or v2 <= 0 then
		return false
	end

	local v3 = (unit.facing or -1) < 0

	for i, item in ipairs(a1) do
		if M.overlaps(item, unit.colX, unit.colY, unit.colW, unit.colH) then
			local colX = math.max(0, math.floor((item.minX - unit.colX) / v1))
			local colX2 = math.min(bounds.w - 1, math.floor((item.maxX - unit.colX) / v1))
			local colY = math.max(0, math.floor((item.minY - unit.colY) / v2))
			local colY2 = math.min(bounds.h - 1, math.floor((item.maxY - unit.colY) / v2))

			for j = colY, colY2 do
				for k = colX, colX2 do
					local pxR, pxG, pxB, pxA = a2.imageData:getPixel(qx + bounds.x + (v3 and bounds.w - 1 - k or k), qy + bounds.y + j)

					if pxA > 0 and M.overlaps(item, unit.colX + k * v1, unit.colY + j * v2, v1, v2) then
						return true
					end
				end
			end
		end
	end

	return false
end

return M
