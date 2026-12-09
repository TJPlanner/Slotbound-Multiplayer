-- Submodule: src.ui.effects.shadow_minion

local M = {}
local max = math.max
local floor = math.floor

local function fn1(a1)
	local v1 = {}

	for i, item in ipairs(a1) do
		local v2 = item[2]

		v1[i] = {
			item[1],
			tonumber(v2:sub(1, 2), 16) / 255,
			tonumber(v2:sub(3, 4), 16) / 255,
			tonumber(v2:sub(5, 6), 16) / 255
		}
	end

	return v1
end

M.PALETTES = {
	minion = fn1({
		{
			0.165,
			"2B2928"
		},
		{
			0.24,
			"2D1F30"
		},
		{
			0.36,
			"39273E"
		},
		{
			0.5,
			"4C3554"
		},
		{
			0.6,
			"64466F"
		},
		{
			0.68,
			"9668A5"
		},
		{
			0.73,
			"C083D0"
		},
		{
			0.85,
			"DFA6EE"
		},
		{
			0.96,
			"F7D9FF"
		}
	}),
	boss = fn1({
		{
			0.165,
			"2B2928"
		},
		{
			0.24,
			"20272A"
		},
		{
			0.36,
			"2A3439"
		},
		{
			0.46,
			"39474D"
		},
		{
			0.55,
			"43585E"
		},
		{
			0.62,
			"516A71"
		},
		{
			0.7,
			"6A8891"
		},
		{
			0.78,
			"8BBECC"
		},
		{
			0.88,
			"ABDBE8"
		},
		{
			0.97,
			"D8F8F8"
		}
	})
}

function M.brightness(a1, a2, a3)
	return (0.299 * a1 + 0.587 * a2 + 0.114 * a3) * 0.5 + max(a1, a2, a3) * 0.5
end

function M.tierOf(self, a1)
	if self and (self.isBoss or self.isFinalBoss or self.finalBoss) then
		return "boss"
	end

	if a1 and a1.isBoss then
		return "boss"
	end

	return "minion"
end

function M.shade(a1, a2, a3, a4)
	local PALETTES = M.PALETTES[a1] or M.PALETTES.minion
	local v1 = M.brightness(a2, a3, a4)
	local v2 = PALETTES[1]

	if v1 <= v2[1] then
		return v2[2], v2[3], v2[4]
	end

	for i = 2, #PALETTES do
		local v3 = PALETTES[i]

		if v1 <= v3[1] then
			local v4 = (v1 - v2[1]) / (v3[1] - v2[1])

			return v2[2] + (v3[2] - v2[2]) * v4, v2[3] + (v3[3] - v2[3]) * v4, v2[4] + (v3[4] - v2[4]) * v4
		end

		v2 = v3
	end

	return v2[2], v2[3], v2[4]
end

function M.recolorData(self, a1)
	local v1 = self:clone()
	local imgW, imgH = v1:getDimensions()
	local v2 = {}

	local function fn3(a2, a3, a4)
		local v5 = a2 * 65536 + a3 * 256 + a4
		local v6 = v2[v5]

		if not v6 then
			local v7, v8, v9 = M.shade(a1, a2 / 255, a3 / 255, a4 / 255)

			v6 = {
				floor(v7 * 255 + 0.5),
				floor(v8 * 255 + 0.5),
				floor(v9 * 255 + 0.5)
			}
			v2[v5] = v6
		end

		return v6
	end

	local okFfi, ffi = pcall(require, "ffi")

	if not okFfi or not v1.getFFIPointer or v1:getFormat() ~= "rgba8" then
		v1:mapPixel(function(a2, a3, a4, a5, a6, a7)
			if a7 <= 0 then
				return a4, a5, a6, a7
			end

			local v5 = fn3(floor(a4 * 255 + 0.5), floor(a5 * 255 + 0.5), floor(a6 * 255 + 0.5))

			return v5[1] / 255, v5[2] / 255, v5[3] / 255, a7
		end)
	else
		local v3 = ffi.cast("uint8_t*", v1:getFFIPointer())

		for i = 0, imgW * imgH * 4 - 4, 4 do
			if v3[i + 3] > 0 then
				local v4 = fn3(v3[i], v3[i + 1], v3[i + 2])

				v3[i], v3[i + 1], v3[i + 2] = v4[1], v4[2], v4[3]
			end
		end
	end

	return v1
end

if jit then
	jit.on(M.recolorData, true)
end

local s1 = {}

local function fn2(a1)
	local Assets = require("src.data.assets")
	local units = Assets.units and Assets.units[a1]

	if units and units.imageData then
		return units.imageData
	end

	local unitsMeta = Assets.unitsMeta and Assets.unitsMeta[a1]
	local used = unitsMeta and unitsMeta.used

	if used and love.filesystem.getInfo(used) then
		local ok, res = pcall(love.image.newImageData, used)

		if ok then
			return res
		end
	end

	return nil
end

function M.image(a1, a2)
	if not a1 then
		return nil
	end

	a2 = a2 == "boss" and "boss" or "minion"

	local v1 = tostring(a1) .. "|" .. a2
	local v2 = s1[v1]

	if v2 == nil then
		v2 = false

		local v3 = fn2(a1)

		if v3 then
			local ok, res = pcall(M.recolorData, v3, a2)

			if ok and res then
				local ok2, res2 = pcall(love.graphics.newImage, res)

				if ok2 and res2 then
					res2:setFilter("nearest", "nearest")

					v2 = res2
				end
			end
		end

		s1[v1] = v2
	end

	return v2 or nil
end

local s2 = {}

function M.projectileImage(a1, a2, a3)
	if not a1 or not a3 or not a3.imageData then
		return nil
	end

	a2 = a2 == "boss" and "boss" or "minion"

	local v1 = tostring(a1) .. "|" .. a2
	local v2 = s2[v1]

	if v2 == nil then
		v2 = false

		local ok, res = pcall(M.recolorData, a3.imageData, a2)

		if ok and res then
			local ok2, res2 = pcall(love.graphics.newImage, res)

			if ok2 and res2 then
				res2:setFilter("nearest", "nearest")

				v2 = res2
			end
		end

		s2[v1] = v2
	end

	return v2 or nil
end

function M.apply(unit)
	if not unit or not unit.isShadowMinion then
		return nil
	end

	unit.customImage = M.image(unit.skin, unit.shadowTier)

	return unit.customImage
end

return M
