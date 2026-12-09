-- Submodule: src.game.projectiles.imp_explosion

local M = {}
local s1 = {}

local function fn1(a1)
	if a1 >= 0 then
		return math.floor(a1 + 0.5)
	end

	return math.ceil(a1 - 0.5)
end

function M.getVisualOffsetX(unit)
	if not unit or not unit.hitShake or not unit.hitShake.t or not unit.hitShake.dur then
		return 0
	end

	local dur = math.max(0, math.min(1, (unit.hitShake.t or 0) / math.max(1e-09, unit.hitShake.dur or 0.11)))
	local amp = math.floor((unit.hitShake.amp or 2) * (1 - dur) + 0.5)

	if amp <= 0 then
		return 0
	end

	return amp * (math.floor((unit.hitShake.t or 0) * 60) % 2 == 0 and -1 or 1)
end

function M.getWorldRect(fx, a1, a2, a3, a4)
	local v1 = math.floor((fx and fx.x or 0) + 0.5)
	local v2 = math.floor((fx and fx.y or 0) + 0.5)
	local footprintScale = math.max(1, math.floor(tonumber(fx and fx.scale) or 1)) * math.max(0.25, math.min(1, tonumber(fx and fx.footprintScale) or 1))
	local v3 = v1 + fn1(a1 * footprintScale)
	local v4 = v2 + fn1(a2 * footprintScale)
	local v5 = v1 + fn1((a1 + (a3 or 1)) * footprintScale)
	local v6 = v2 + fn1((a2 + (a4 or 1)) * footprintScale)

	if v5 <= v3 then
		v5 = v3 + 1
	end

	if v6 <= v4 then
		v6 = v4 + 1
	end

	return v3, v4, v5 - v3, v6 - v4
end

function M.getOpaqueSpriteCenter(unit, a1, a2)
	if not unit or not a1 then
		return unit and unit.x or 0, unit and unit.y or 0
	end

	local frameW = a1.frameW or 32
	local frameH = a1.frameH or 32
	local name = unit.anim and unit.anim.name or "idle"

	if a1.animations and not a1.animations[name] then
		name = "idle"
	end

	local frames = a1.animations and a1.animations[name] and a1.animations[name].frames or 1
	local frame = math.max(1, math.min(unit.anim and unit.anim.frame or 1, frames))
	local quads = a1.quads and a1.quads[name] and a1.quads[name][frame]
	local v1
	local v2

	if a1.imageData and quads then
		local qx, qy, qw, qh = quads:getViewport()
		local total = 0
		local total2 = 0
		local count = 0

		for i = 0, qh - 1 do
			for j = 0, qw - 1 do
				local pxR, pxG, pxB, pxA = a1.imageData:getPixel(qx + j, qy + i)

				if pxA and pxA > 0 then
					total = total + j + 0.5
					total2 = total2 + i + 0.5
					count = count + 1
				end
			end
		end

		if count > 0 then
			v1, v2 = total / count, total2 / count
		end
	end

	if not v1 then
		local bounds = a1.bounds and a1.bounds[name] and a1.bounds[name][frame]

		if not bounds then
			v1, v2 = frameW * 0.5, frameH * 0.5
		else
			v1 = (bounds.x or 0) + (bounds.w or frameW) * 0.5
			v2 = (bounds.y or 0) + (bounds.h or frameH) * 0.5
		end
	end

	local v3 = math.max(1, tonumber(a2) or 1)
	local v4 = (unit.facing or 1) < 0 and -v3 or v3
	local v5 = (unit.x or 0) + (v1 - frameW * 0.5) * v4 + M.getVisualOffsetX(unit)
	local v6 = (unit.y or 0) + (v2 - frameH * 0.5) * v3

	return v5, v6
end

function M.getFrameInfo(a1, a2)
	a1 = math.max(0, tonumber(a1) or 0)
	a2 = math.max(0.01, tonumber(a2) or 0.42)

	local v1 = math.max(0, math.min(1, a1 / a2))

	if v1 >= 1 then
		return nil, nil, v1
	end

	local v2 = math.min(6, math.floor(v1 * 6) + 1)

	return v2, v1 * 6 - (v2 - 1), v1
end

function M.forEachRect(a1, a2, fn)
	if type(fn) ~= "function" then
		return false
	end

	local v1, v2 = M.getFrameInfo(a1, a2)

	if not v1 then
		return false
	end

	local function fn3(a3, a4, a5, a6, a7, a8, a9, a10, a11)
		if a11 == nil then
			a11 = true
		end

		return fn(a3, a4, a5 or 1, a6 or 1, a7, a8, a9, a10 or 1, a11) == true
	end

	local function fn4(a3, a4, a5, a6, a7, a8, a9, a10)
		for i4 = -a5, a5 do
			for i5 = -a5, a5 do
				if i5 * i5 + i4 * i4 <= a5 * a5 + 0.5 and fn3(a3 + i5, a4 + i4, 1, 1, a6, a7, a8, a9, a10) then
					return true
				end
			end
		end

		return false
	end

	if v1 == 1 then
		local v3 = 1

		if fn3(-3, 0, 1, 1, 1, 0.55, 0.1, v3) then
			return true
		end

		if fn3(3, 0, 1, 1, 1, 0.55, 0.1, v3) then
			return true
		end

		if fn3(0, -3, 1, 1, 1, 0.55, 0.1, v3) then
			return true
		end

		if fn3(0, 3, 1, 1, 1, 0.55, 0.1, v3) then
			return true
		end

		if fn3(-2, -1, 5, 3, 1, 0.9, 0.2, v3) then
			return true
		end

		if fn3(-1, -2, 3, 5, 1, 0.9, 0.2, v3) then
			return true
		end

		return fn3(-1, -1, 3, 3, 1, 1, 1, v3)
	elseif v1 == 2 then
		local v4 = 1

		if fn4(0, 0, 6, 1, 0.45, 0.05, v4) then
			return true
		end

		if fn4(0, 0, 4, 1, 0.88, 0.15, v4) then
			return true
		end

		if fn4(0, 0, 2, 1, 1, 1, v4) then
			return true
		end

		if fn3(-7, 0, 1, 1, 1, 0.6, 0.1, v4) then
			return true
		end

		if fn3(7, 0, 1, 1, 1, 0.6, 0.1, v4) then
			return true
		end

		if fn3(0, -7, 1, 1, 1, 0.6, 0.1, v4) then
			return true
		end

		return fn3(0, 7, 1, 1, 1, 0.6, 0.1, v4)
	elseif v1 == 3 then
		local v5 = 1
		local v6 = {
			{
				0,
				0,
				6
			},
			{
				-4,
				-3,
				5
			},
			{
				4,
				-3,
				5
			},
			{
				-4,
				3,
				5
			},
			{
				4,
				3,
				5
			},
			{
				0,
				-5,
				4
			},
			{
				0,
				5,
				4
			}
		}

		for i, item in ipairs(v6) do
			if fn4(item[1], item[2], item[3], 1, 0.48, 0.06, v5) then
				return true
			end
		end

		for j, item2 in ipairs(v6) do
			if item2[3] >= 5 and fn4(item2[1], item2[2], item2[3] - 2, 1, 0.88, 0.2, v5) then
				return true
			end
		end

		return fn4(0, 0, 2, 1, 1, 0.9, v5)
	elseif v1 == 4 then
		local v7 = 0.95
		local v8 = {
			{
				-6,
				-5,
				4,
				1,
				0.55,
				0.1
			},
			{
				6,
				-5,
				4,
				1,
				0.55,
				0.1
			},
			{
				-6,
				5,
				4,
				0.95,
				0.42,
				0.08
			},
			{
				6,
				5,
				4,
				0.95,
				0.42,
				0.08
			},
			{
				0,
				-7,
				3,
				1,
				0.65,
				0.15
			},
			{
				0,
				7,
				3,
				0.88,
				0.38,
				0.06
			},
			{
				-1,
				0,
				3,
				0.6,
				0.28,
				0.18,
				false
			}
		}

		for k, item3 in ipairs(v8) do
			if fn4(item3[1], item3[2], item3[3], item3[4], item3[5], item3[6], v7, item3[7]) then
				return true
			end

			if item3[3] >= 4 and fn4(item3[1], item3[2], item3[3] - 2, 1, 0.85, 0.25, v7) then
				return true
			end
		end
	elseif v1 == 5 then
		local v9 = 0.75 - v2 * 0.3
		local v10 = {
			{
				-9,
				-7,
				3
			},
			{
				9,
				-7,
				3
			},
			{
				-8,
				8,
				3
			},
			{
				8,
				8,
				3
			},
			{
				0,
				-10,
				2
			},
			{
				0,
				10,
				2
			},
			{
				-3,
				-1,
				2
			},
			{
				3,
				1,
				2
			}
		}

		for i2, item4 in ipairs(v10) do
			if fn4(item4[1], item4[2], item4[3], 0.55, 0.46, 0.48, v9, false) then
				return true
			end

			if item4[3] >= 3 and fn3(item4[1], item4[2], 1, 1, 0.95, 0.45, 0.15, v9) then
				return true
			end
		end
	else
		local v11 = math.max(0, 0.45 * (1 - v2))
		local v12 = {
			{
				-11,
				-9,
				1,
				1,
				0.5,
				0.42,
				0.45,
				false
			},
			{
				11,
				-8,
				1,
				1,
				0.5,
				0.42,
				0.45,
				false
			},
			{
				-10,
				10,
				1,
				1,
				0.5,
				0.42,
				0.45,
				false
			},
			{
				10,
				11,
				1,
				1,
				0.5,
				0.42,
				0.45,
				false
			},
			{
				-2,
				-12,
				1,
				1,
				1,
				0.55,
				0.15,
				true
			},
			{
				3,
				12,
				1,
				1,
				1,
				0.55,
				0.15,
				true
			},
			{
				-5,
				2,
				1,
				1,
				0.4,
				0.32,
				0.35,
				false
			},
			{
				6,
				-2,
				1,
				1,
				0.4,
				0.32,
				0.35,
				false
			}
		}

		for i3, item5 in ipairs(v12) do
			if fn3(item5[1], item5[2], item5[3], item5[4], item5[5], item5[6], item5[7], v11, item5[8]) then
				return true
			end
		end
	end

	return false
end

function M.forEachResolvedPixel(a1, a2, fn)
	if type(fn) ~= "function" then
		return false
	end

	local v1 = {}
	local list = {}

	M.forEachRect(a1, a2, function(a3, a4, a5, a6, a7, a8, a9, a10, a11)
		for j = a4, a4 + a6 - 1 do
			for k = a3, a3 + a5 - 1 do
				local v2 = tostring(k) .. ":" .. tostring(j)
				local v3 = v1[v2]

				if not v3 then
					v3 = {}
					v1[v2] = v3
					list[#list + 1] = v3
				end

				v3.x, v3.y = k, j
				v3.r, v3.g, v3.b, v3.a = a7, a8, a9, a10
				v3.damaging = a11 == true
			end
		end
	end)

	for i, item in ipairs(list) do
		if fn(item.x, item.y, item.r, item.g, item.b, item.a, item.damaging) == true then
			return true
		end
	end

	return false
end

local function fn2(a1, a2)
	local frameInfo = M.getFrameInfo(a1, a2)

	if not frameInfo then
		return nil
	end

	local v1 = s1[frameInfo]

	if not v1 then
		v1 = {}

		local v2 = (frameInfo - 1 + 0.5) / 6

		M.forEachResolvedPixel(v2, 1, function(a3, a4, a5, a6, a7, a8, a9)
			if a9 and a8 and a8 > 0 then
				v1[#v1 + 1] = {
					x = a3,
					y = a4
				}
				v1.minX = math.min(v1.minX or a3, a3)
				v1.maxX = math.max(v1.maxX or a3, a3)
				v1.minY = math.min(v1.minY or a4, a4)
				v1.maxY = math.max(v1.maxY or a4, a4)
			end
		end)

		s1[frameInfo] = v1
	end

	return v1
end

function M.forEachDamagePixel(a1, a2, distFn)
	if type(distFn) ~= "function" then
		return false
	end

	local v1 = fn2(a1, a2)

	if not v1 then
		return false
	end

	for i, item in ipairs(v1) do
		if distFn(item.x, item.y) == true then
			return true
		end
	end

	return false
end

function M.mayTouch(fx, unit)
	if not fx or not unit or not unit.colX or not unit.colY or not unit.colW or not unit.colH then
		return false
	end

	local v1 = fn2(fx.t, fx.dur)

	if not v1 or not v1.minX then
		return false
	end

	local v2, v3 = M.getWorldRect(fx, v1.minX, v1.minY, 1, 1)
	local v4, v5, v6, v7 = M.getWorldRect(fx, v1.maxX, v1.maxY, 1, 1)
	local v8 = v4 + v6
	local v9 = v5 + v7
	local v10 = unit.colX + M.getVisualOffsetX(unit)

	return not (v8 <= v10) and not (v2 >= v10 + unit.colW) and not (v9 <= unit.colY) and not (v3 >= unit.colY + unit.colH)
end

function M.targetMask(unit, a1)
	if not unit or not a1 or not a1.imageData or not a1.quads or not a1.bounds or not unit.colX or not unit.colY or not unit.colW or not unit.colH then
		return nil
	end

	local name = unit.anim and unit.anim.name or "idle"

	if a1.animations and not a1.animations[name] then
		name = "idle"
	end

	local frames = a1.animations and a1.animations[name] and a1.animations[name].frames or 1
	local frame = math.max(1, math.min(unit.anim and unit.anim.frame or 1, frames))
	local bounds = a1.bounds[name] and a1.bounds[name][frame]
	local quads = a1.quads[name] and a1.quads[name][frame]

	if not bounds or not quads or not ((bounds.w or 0) > 0) or not ((bounds.h or 0) > 0) then
		return nil
	end

	local v1 = unit.colW / bounds.w
	local v2 = unit.colH / bounds.h

	if v1 <= 0 or v2 <= 0 then
		return nil
	end

	local qx, qy = quads:getViewport()
	local v3 = unit.colX + M.getVisualOffsetX(unit)

	return {
		imageData = a1.imageData,
		bounds = bounds,
		qx = qx,
		qy = qy,
		scaleX = v1,
		scaleY = v2,
		facing = unit.facing or 1,
		left = v3,
		top = unit.colY,
		right = v3 + unit.colW,
		bottom = unit.colY + unit.colH
	}
end

function M.maskContact(unit, a1, a2, a3, a4)
	local left = math.max(a1, unit.left)
	local top = math.max(a2, unit.top)
	local right = math.min(a3, unit.right)
	local bottom = math.min(a4, unit.bottom)

	if right <= left or bottom <= top then
		return false
	end

	local bounds = unit.bounds
	local v1 = math.ceil(left - 0.5)
	local v2 = math.ceil(top - 0.5)
	local v3 = math.ceil(right - 0.5) - 1
	local v4 = math.ceil(bottom - 0.5) - 1

	for i = v2, v4 do
		for j = v1, v3 do
			local v5 = (j + 0.5 - unit.left) / unit.scaleX
			local v6 = (i + 0.5 - unit.top) / unit.scaleY

			if v5 >= 0 and v6 >= 0 and v5 < bounds.w and v6 < bounds.h then
				if unit.facing < 0 then
					v5 = bounds.w - 1e-09 - v5
				end

				local qx = math.floor(unit.qx + (bounds.x or 0) + v5)
				local qy = math.floor(unit.qy + (bounds.y or 0) + v6)
				local pxR, pxG, pxB, pxA = unit.imageData:getPixel(qx, qy)

				if pxA and pxA > 0 then
					return true, j + 0.5, i + 0.5
				end
			end
		end
	end

	return false
end

function M.hitsTarget(fx, unit, a1)
	if not fx then
		return false
	end

	local unit2 = M.targetMask(unit, a1)

	if not unit2 then
		return false
	end

	local radius = math.max(0, tonumber(fx.radius) or 0)

	if radius > 0 then
		local v1 = tonumber(fx.x) or 0
		local v2 = tonumber(fx.y) or 0
		local right = math.max(unit2.left, math.min(v1, unit2.right))
		local bottom = math.max(unit2.top, math.min(v2, unit2.bottom))
		local v3 = right - v1
		local v4 = bottom - v2

		if v3 * v3 + v4 * v4 <= radius * radius then
			return true, right, bottom
		end

		return false
	end

	if not M.mayTouch(fx, unit) then
		return false
	end

	local v5
	local v6

	return M.forEachDamagePixel(fx.t, fx.dur, function(a2, a3)
		local v7, v8, v9, v10 = M.getWorldRect(fx, a2, a3, 1, 1)
		local v11, v12, v13 = M.maskContact(unit2, v7, v8, v7 + v9, v8 + v10)

		if v11 then
			v5, v6 = v12, v13
		end

		return v11
	end), v5, v6
end

return M
