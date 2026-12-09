-- Submodule: src.game.unit_abilities.sprite_basic_mask

local M = {}
local proxy = setmetatable({}, {
	__mode = "k"
})

local function fn1(a1, a2, a3)
	local getUnitAssetForAlly = a1.getUnitAssetForAlly and a1:getUnitAssetForAlly(a2)
	local attack = getUnitAssetForAlly and getUnitAssetForAlly.quads and getUnitAssetForAlly.quads.attack
	local v1 = attack and attack[a3]

	if not v1 or not getUnitAssetForAlly.imageData then
		return nil
	end

	local v2 = proxy[getUnitAssetForAlly]

	if not v2 then
		v2 = {}
		proxy[getUnitAssetForAlly] = v2
	end

	local v3 = v2[v1]

	if not v3 then
		local qx, qy, qw, qh = v1:getViewport()

		v3 = {}

		for i = 0, qh - 1 do
			for j = 0, qw - 1 do
				local pxR, pxG, pxB, pxA = getUnitAssetForAlly.imageData:getPixel(qx + j, qy + i)

				if pxA > 0 then
					v3[#v3 + 1] = {
						j,
						i
					}
				end
			end
		end

		v2[v1] = v3
	end

	return getUnitAssetForAlly, v3
end

local function fn2(a1, a2, a3, a4, a5, a6, a7, a8, a9, a10)
	if not a6 then
		a6, a7 = fn1(a1, a2, a4)
	end

	if not a6 then
		return false
	end

	local SpellbladeVortex = require("src.game.projectiles").spellblade_vortex
	local v1 = SpellbladeVortex.targetCover(a1, a3)

	if not v1 or v1.ux == 0 or v1.uy == 0 then
		return false
	end

	if a8 then
		local unitAssetForEnemy = a1:getUnitAssetForEnemy(a3)
		local quads = unitAssetForEnemy and unitAssetForEnemy.quads and unitAssetForEnemy.quads[a8]
		local v2 = quads and quads[a9 or 1]

		if not v2 then
			return false
		end

		v1.qx, v1.qy, v1.qw, v1.qh = v2:getViewport()
	end

	if a10 then
		local unitAssetForEnemy2 = a1:getUnitAssetForEnemy(a3)

		v1.ox, v1.oy = SpellbladeVortex.spritePoint(a1, a3, unitAssetForEnemy2, 0, 0, true, true)

		local px, py = SpellbladeVortex.spritePoint(a1, a3, unitAssetForEnemy2, 1, 1, true, true)

		v1.ux, v1.uy = px - v1.ox, py - v1.oy
	end

	local px2, py2 = SpellbladeVortex.spritePoint(a1, a2, a6, 0, 0, false, a10)
	local px3, py3 = SpellbladeVortex.spritePoint(a1, a2, a6, 1, 1, false, a10)

	if not a10 then
		local wastelandCamelSeatLift = require("src.game.combat").wasteland_camel.seatLift(a2)

		py2, py3 = py2 + wastelandCamelSeatLift, py3 + wastelandCamelSeatLift
	end

	local v3 = px3 - px2
	local v4 = py3 - py2

	if v3 == 0 or v4 == 0 then
		return false
	end

	local v5 = px2 + (a5 or 0) * (v3 < 0 and -1 or 1)

	return true, a7, v1, v5, py2, v3, v4
end

local function fn3(a1, a2, a3, a4, a5, a6)
	for i, item in ipairs(a1) do
		local v1 = a3 + item[1] * a5
		local v2 = a3 + (item[1] + 1) * a5
		local v3 = a4 + item[2] * a6
		local v4 = a4 + (item[2] + 1) * a6
		local v5, v6 = (v1 - a2.ox) / a2.ux, (v2 - a2.ox) / a2.ux
		local v7, v8 = (v3 - a2.oy) / a2.uy, (v4 - a2.oy) / a2.uy
		local v9 = math.max(0, math.floor(math.min(v5, v6) + 1e-09))
		local qw = math.min(a2.qw - 1, math.ceil(math.max(v5, v6) - 1e-09) - 1)
		local v10 = math.max(0, math.floor(math.min(v7, v8) + 1e-09))
		local qh = math.min(a2.qh - 1, math.ceil(math.max(v7, v8) - 1e-09) - 1)

		for j = v10, qh do
			for k = v9, qw do
				local pxR, pxG, pxB, pxA = a2.data:getPixel(a2.qx + k, a2.qy + j)

				if pxA > 0 then
					return true
				end
			end
		end
	end

	return false
end

local proxy2 = setmetatable({}, {
	__mode = "k"
})

local function fn4(a1)
	local v1 = proxy2[a1]

	if v1 then
		return v1
	end

	local v2 = {}
	local total = 0
	local v3
	local v4
	local v5

	for i, item in ipairs(a1) do
		local v6 = item[1]
		local v7 = item[2]

		if v3 ~= nil and v7 == v3 and v6 == v5 + 1 then
			v5 = v6
		else
			if v3 ~= nil then
				v2[total + 1], v2[total + 2], v2[total + 3] = v3, v4, v5
				total = total + 3
			end

			v3, v4, v5 = v7, v6, v6
		end
	end

	if v3 ~= nil then
		v2[total + 1], v2[total + 2], v2[total + 3] = v3, v4, v5
	end

	proxy2[a1] = v2

	return v2
end

local proxy3 = setmetatable({}, {
	__mode = "k"
})

local function fn5(img, a1, a2, a3, a4)
	if type(img) ~= "userdata" or type(a1) ~= "number" or type(a2) ~= "number" or type(a3) ~= "number" or type(a4) ~= "number" then
		return nil
	end

	if not (a3 >= 1) or not (a4 >= 1) or not (a3 < 1024) or not (a4 < 1024) or not (a1 >= 0) or not (a2 >= 0) or not (a1 < 16384) or not (a2 < 16384) or a1 % 1 ~= 0 or a2 % 1 ~= 0 or a3 % 1 ~= 0 or a4 % 1 ~= 0 then
		return nil
	end

	local v1 = proxy3[img]

	if not v1 then
		v1 = {}
		proxy3[img] = v1
	end

	local v2 = ((a2 * 16384 + a1) * 1024 + a3) * 1024 + a4
	local v3 = v1[v2]

	if v3 == nil then
		v3 = false

		local imgW, imgH = img:getDimensions()

		if imgW >= a1 + a3 and imgH >= a2 + a4 then
			local okFfi, ffi = pcall(require, "ffi")
			local v4 = a3 + 1

			if not okFfi then
				v3 = {}
			else
				v3 = ffi.new("uint16_t[?]", a4 * v4)
			end

			local v5 = okFfi and img.getFFIPointer and img.getFormat and img:getFormat() == "rgba8" and ffi.cast("const uint8_t*", img:getFFIPointer()) or nil

			for i = 0, a4 - 1 do
				local count = 0
				local v6 = i * v4

				v3[v6] = 0

				for j = 0, a3 - 1 do
					local v7

					if v5 then
						v7 = v5[((a2 + i) * imgW + a1 + j) * 4 + 3] > 0
					else
						local pxR, pxG, pxB, pxA = img:getPixel(a1 + j, a2 + i)

						v7 = pxA > 0
					end

					if v7 then
						count = count + 1
					end

					v3[v6 + j + 1] = count
				end
			end
		end

		v1[v2] = v3
	end

	return v3 or nil
end

local function fn6(a1)
	return a1 == a1 and a1 > -1000000000000 and a1 < 1000000000000
end

local function fn7(a1, a2, a3, a4, a5, a6, a7)
	local ox = a3.ox
	local oy = a3.oy
	local ux = a3.ux
	local uy = a3.uy
	local qw = a3.qw
	local qh = a3.qh
	local v1 = qw + 1
	local floor = math.floor
	local ceil = math.ceil
	local min = math.min
	local max = math.max
	local v2
	local v3
	local v4

	for i = 1, #a1, 3 do
		local v5 = a1[i]

		if v5 ~= v2 then
			v2 = v5

			local v6 = a5 + v5 * a7
			local v7 = a5 + (v5 + 1) * a7
			local v8, v9 = (v6 - oy) / uy, (v7 - oy) / uy

			v3 = max(0, floor(min(v8, v9) + 1e-09))
			v4 = min(qh - 1, ceil(max(v8, v9) - 1e-09) - 1)
		end

		if v3 <= v4 then
			local v10 = a4 + a1[i + 1] * a6
			local v11 = a4 + (a1[i + 2] + 1) * a6
			local v12, v13 = (v10 - ox) / ux, (v11 - ox) / ux
			local v14 = max(0, floor(min(v12, v13) + 1e-09))
			local v15 = min(qw - 1, ceil(max(v12, v13) - 1e-09) - 1)

			if v14 <= v15 then
				for j = v3, v4 do
					local v16 = j * v1

					if a2[v16 + v15 + 1] - a2[v16 + v14] > 0 then
						return true
					end
				end
			end
		end
	end

	return false
end

function M.touches(a1, a2, a3, a4, a5, a6, a7, a8, a9, a10)
	local v1, v2, v3, v4, v5, v6, v7 = fn2(a1, a2, a3, a4, a5, a6, a7, a8, a9, a10)

	if not v1 then
		return false
	end

	if type(v2) == "table" and fn6(v4) and fn6(v5) and fn6(v6) and fn6(v7) and fn6(v3.ox) and fn6(v3.oy) and fn6(v3.ux) and fn6(v3.uy) and math.abs(v6) >= math.abs(v3.ux) * 0.001 and math.abs(v7) >= math.abs(v3.uy) * 0.001 then
		local v8 = fn5(v3.data, v3.qx, v3.qy, v3.qw, v3.qh)

		if v8 then
			M.byRuns = (M.byRuns or 0) + 1

			return fn7(fn4(v2), v8, v3, v4, v5, v6, v7)
		end
	end

	return fn3(v2, v3, v4, v5, v6, v7)
end

function M.reference(a1, a2, a3, a4, a5, a6, a7, a8, a9, a10)
	local v1, v2, v3, v4, v5, v6, v7 = fn2(a1, a2, a3, a4, a5, a6, a7, a8, a9, a10)

	if not v1 then
		return false
	end

	return fn3(v2, v3, v4, v5, v6, v7)
end

return M
