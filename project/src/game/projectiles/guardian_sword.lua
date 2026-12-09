-- Submodule: src.game.projectiles.guardian_sword

local spellblade_vortex = require("src.game.projectiles.spellblade_vortex")
local hollow_arrow = require("src.game.projectiles.hollow_arrow")
local white_wave = require("src.game.projectiles.white_wave")

local M = {
	BLADE_X = 15.5,
	FH = 32,
	FW = 32,
	SHEET = "src/sprites/units/SwordMan/05Prism/02PrismSwordMan_02Skill.png",
	SINK = 3
}
local s1 = {}

function M.cellsOf(self)
	local v1 = {
		bottom = -1,
		right = -1,
		top = math.huge,
		left = math.huge
	}

	for i = 0, M.FH - 1 do
		for j = 0, M.FW - 1 do
			local pxR, pxG, pxB, pxA = self:getPixel(j, i)

			if pxA > 0 then
				v1[#v1 + 1] = {
					j,
					i
				}
				v1.top, v1.bottom = math.min(v1.top, i), math.max(v1.bottom, i)
				v1.left, v1.right = math.min(v1.left, j), math.max(v1.right, j)
			end
		end
	end

	return v1
end

function M.useSheet(a1, a2)
	s1[a1 or M.SHEET] = M.cellsOf(a2)
end

function M.cells(a1)
	a1 = a1 or M.SHEET

	if s1[a1] == nil then
		local ok, res = pcall(function()
			return love.image.newImageData(a1)
		end)

		s1[a1] = ok and res and M.cellsOf(res) or false
	end

	return s1[a1] or nil
end

function M.frame(fx, a1, a2, a3)
	local v1 = M.cells(fx.sheet)
	local pixel = fx.pixel or 2
	local bottom = v1 and v1.bottom or 30
	local v2, v3 = white_wave.snap(a1 - M.BLADE_X * pixel, a2 - (bottom + 1 - M.SINK) * pixel - (a3 or 0))

	return v2, v3, pixel
end

function M.eachCell(fx, a1, a2, a3, fn)
	local v1 = M.cells(fx.sheet)

	if not v1 then
		return
	end

	local v2, v3, v4 = M.frame(fx, a1, a2, a3)

	for i, item in ipairs(v1) do
		local v5 = v3 + item[2] * v4

		if v5 + v4 <= a2 + 1e-06 then
			fn(v2 + item[1] * v4, v5, v4)
		end
	end
end

local function fn1(bf, a1, unit, fn)
	return unit ~= nil and unit.alive and not unit.dying and (unit.hp or 0) > 0 and (not fn or fn(unit, a1, bf))
end

function M.nearEdge(a1, a2, a3)
	local v1 = spellblade_vortex.targetCover(a1, a2)

	if v1 then
		local v2

		for i = 0, v1.qh - 1 do
			for j = 0, v1.qw - 1 do
				local pxR, pxG, pxB, pxA = v1.data:getPixel(v1.qx + j, v1.qy + i)

				if pxA > 0 then
					local v3 = v1.ox + j * v1.ux
					local v4 = v1.ox + (j + 1) * v1.ux
					local v5 = a3 > 0 and math.min(v3, v4) or math.max(v3, v4)

					if not v2 or a3 > 0 and v5 < v2 or a3 < 0 and v2 < v5 then
						v2 = v5
					end
				end
			end
		end

		if v2 then
			return v2
		end
	end

	return (a2.x or 0) - a3 * hollow_arrow.BODY_R
end

function M.touching(bf, fx, fn, a1, a2)
	local candidates = {}

	for i, unit in ipairs(bf.enemies or {}) do
		if (not a1 or not a1[unit]) and fn1(bf, fx.owner, unit, fn) then
			local v1 = spellblade_vortex.targetCover(bf, unit)
			local v2 = 0
			local v3 = 0
			local v4 = 0

			M.eachCell(fx, fx.x, fx.footY, 0, function(a3, a4, a5)
				local v7

				if v1 then
					v7 = hollow_arrow.coverOverlaps(v1, a3, a4, a3 + a5, a4 + a5)
				else
					v7 = hollow_arrow.touches(unit, a3 + a5 * 0.5, a4 + a5 * 0.5)
				end

				if v7 then
					v2, v3, v4 = v2 + a3 + a5 * 0.5, v3 + a4 + a5 * 0.5, v4 + 1
				end
			end)

			if v4 > 0 then
				local v5 = spellblade_vortex.targetPoint(bf, unit)

				candidates[#candidates + 1] = {
					target = unit,
					x = v2 / v4,
					y = v3 / v4,
					d = math.abs((v5 or unit.x or 0) - fx.x),
					index = i
				}
			end
		end
	end

	table.sort(candidates, function(a, b)
		if a.d ~= b.d then
			return a.d < b.d
		end

		return a.index < b.index
	end)

	local v6 = {}

	for j = 1, math.min(a2 or 2, #candidates) do
		v6[j] = {
			target = candidates[j].target,
			x = candidates[j].x,
			y = candidates[j].y
		}
	end

	return v6
end

return M
