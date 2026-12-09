-- Submodule: src.ui.effects.arrow_rain

local M = {
	ANCHOR_Y = 30,
	ANCHOR_X = 16,
	SHEET = "src/sprites/units/ArcherMan/04Legend/02LegendArcherMan_01Skill.png"
}
local floor = math.floor
local max = math.max
local min = math.min
local s1

function M.useSheet(a1)
	M._data, s1 = a1
end

function M.cells()
	if s1 then
		return s1
	end

	local data = M._data or love.image.newImageData(M.SHEET)

	s1 = {}

	for i = 1, 6 do
		local list = {}

		for j = 0, 31 do
			for k = 0, 31 do
				local pxR, pxG, pxB, pxA = data:getPixel((i - 1) * 32 + k, j)

				if pxA > 0 then
					list[#list + 1] = {
						k,
						j,
						pxR,
						pxG,
						pxB
					}
				end
			end
		end

		s1[i] = list
	end

	return s1
end

function M.drawFrame(a1, a2, a3, pixel, a4, facing, a5, a6)
	local v1 = (a6 or M.cells())[a1]

	if not v1 then
		return
	end

	local lg = love.graphics
	local v2 = floor(a2 / pixel + 0.5)
	local v3 = floor(a3 / pixel + 0.5)

	facing = facing or 1

	if a5 then
		lg.setColor(a5[1], a5[2], a5[3], 1)
	end

	for i, item in ipairs(v1) do
		local v4 = item[2] - M.ANCHOR_Y
		local v5 = (item[1] - M.ANCHOR_X + floor(v4 * (a4 or 0) + 0.5)) * facing

		if not a5 then
			lg.setColor(item[3], item[4], item[5], 1)
		end

		lg.rectangle("fill", (v2 + v5) * pixel, (v3 + v4 - 1) * pixel, pixel, pixel)
	end
end

function M.timing(unit)
	local ArrowRain = require("src.game.projectiles").arrow_rain

	if not unit or not unit.fall and not unit.height then
		return ArrowRain
	end

	if not unit._timing then
		unit._timing = setmetatable({
			FALL = unit.fall or ArrowRain.FALL,
			HEIGHT = unit.height or ArrowRain.HEIGHT
		}, {
			__index = ArrowRain
		})
	end

	return unit._timing
end

function M.state(unit, fx, a1)
	local v1 = M.timing(unit)
	local v2 = (a1 or unit.t or 0) - (fx.at or 0)

	if v2 < 0 or v2 >= v1.SPAWN + v1.FALL + v1.IMPACT or not fx.x then
		return nil
	end

	local facing = unit.facing or 1
	local v3 = v1.LEAN / v1.HEIGHT
	local v4 = fx.x - facing * v1.LEAN
	local v5 = fx.footY - v1.HEIGHT

	if v2 < v1.SPAWN then
		return "form", v2 / v1.SPAWN, v4, v5, v3
	end

	if v2 < v1.SPAWN + v1.FALL then
		local v6 = ((v2 - v1.SPAWN) / v1.FALL)^1.6

		return "fall", (v2 - v1.SPAWN) / v1.FALL, v4 + (fx.x - v4) * v6, v5 + (fx.footY - v5) * v6, v3
	end

	return "impact", (v2 - v1.SPAWN - v1.FALL) / v1.IMPACT, fx.x, fx.footY, 0
end

local s2 = {
	mid = {
		0.451,
		0.063,
		0.678
	},
	mid2 = {
		0.576,
		0.263,
		0.851
	},
	light = {
		0.682,
		0.384,
		0.941
	},
	pale = {
		0.776,
		0.553,
		0.969
	},
	core = {
		0.875,
		0.741,
		0.988
	}
}

local function fn1(lg, a1)
	lg.setColor(a1[1], a1[2], a1[3], 1)
end

local function fn2(lg, a1, a2, pixel)
	lg.rectangle("fill", a1 * pixel, a2 * pixel, pixel, pixel)
end

local function fn3(a1, pixel)
	return floor(a1 / pixel + 0.5)
end

local function fn4(a1)
	a1 = max(0, min(1, a1))

	return 1 - (1 - a1)^3
end

local function fn5(unit, a1)
	local v1 = M.timing(unit)
	local v2 = (unit.t or 0) - (a1.at or 0) - v1.SPAWN - v1.FALL

	return v2 >= 0 and v2 or nil
end

local function fn6(lg, a1, a2, a3, groundScale, pixel, a4, a5, a6)
	local v1 = fn3(a1, pixel)
	local v2 = fn3(a2, pixel)
	local v3 = a3 / pixel
	local v4 = max(0.5, a3 * groundScale / pixel)

	if v3 < 1 then
		return
	end

	for i = -math.ceil(v4), math.ceil(v4) do
		for j = -math.ceil(v3), math.ceil(v3) do
			local v5 = i >= 0
			local v6 = max(0.01, v3 - (v5 and a6 or 1))
			local v7 = max(0.01, v4 - (v5 and a6 or 1))

			if (j / v3)^2 + (i / v4)^2 <= 1 and (j / v6)^2 + (i / v7)^2 > 1 then
				fn1(lg, v5 and a4 or a5)
				fn2(lg, v1 + j, v2 + i, pixel)
			end
		end
	end
end

local function fn7(lg, unit, fx, pixel)
	local v1 = M.timing(unit)
	local v2 = (unit.t or 0) - (fx.at or 0)
	local v3

	if v2 < 0 then
		return
	elseif v2 < v1.SPAWN then
		v3 = fn4(v2 / v1.SPAWN)
	elseif v2 < v1.SPAWN + v1.FALL * 0.3 then
		v3 = 1
	elseif v2 < v1.SPAWN + v1.FALL * 0.8 then
		v3 = 1 - (v2 - v1.SPAWN - v1.FALL * 0.3) / (v1.FALL * 0.5)
	else
		return
	end

	local v4 = fn3(fx.x - (unit.facing or 1) * v1.LEAN, pixel)
	local v5 = fn3(fx.footY - v1.HEIGHT, pixel) - 24
	local v6 = 13 * v3
	local v7 = 3 * v3

	if v6 < 1.5 then
		return
	end

	for i = -math.ceil(v7), math.ceil(v7) do
		for j = -math.ceil(v6), math.ceil(v6) do
			local v8 = v7 * (1 - (j / v6)^2)

			if math.abs(i) <= v8 + 0.35 then
				local v9 = i == 0 and s2.mid or s2.mid2

				if math.abs(i) > v8 - 0.65 then
					v9 = i < 0 and s2.pale or s2.light
				end

				if math.abs(j) >= v6 - 1.5 then
					v9 = s2.core
				end

				fn1(lg, v9)
				fn2(lg, v4 + j, v5 + i, pixel)
			end
		end
	end

	if v2 > v1.SPAWN * 0.3 and v2 < v1.SPAWN + 0.05 then
		fn1(lg, s2.core)

		for k = -4, 4 do
			fn2(lg, v4 + k, v5, pixel)
		end
	end
end

function M.drawGround(fx)
	local lg = love.graphics
	local pixel = fx.pixel or 2
	local groundScale = fx.groundScale or 0.5

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	for i, arrow in ipairs(fx.arrows or {}) do
		local v1 = arrow.x and fn5(fx, arrow)

		if v1 and v1 < 0.4 then
			fn6(lg, arrow.x, arrow.footY, (4 + 12 * fn4(v1 / 0.4)) * pixel, groundScale, pixel, v1 < 0.1 and s2.core or s2.light, s2.mid2, v1 < 0.2 and 2 or 1)
		end
	end

	lg.pop()
end

function M.drawArrow(unit, fx)
	local v1 = M.timing(unit)
	local v2 = (unit.t or 0) - (fx.at or 0)

	if not fx.x or v2 < 0 or v2 >= v1.SPAWN + v1.FALL + max(v1.IMPACT, v1.AFTER) then
		return
	end

	local lg = love.graphics
	local pixel = unit.pixel or 2
	local facing = unit.facing or 1

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")
	fn7(lg, unit, fx, pixel)

	for i, item in ipairs({
		s2.mid2,
		s2.light
	}) do
		local v3, v4, v5, v6, v7 = M.state(unit, fx, (unit.t or 0) - (3 - i) * 0.04)

		if v3 == "fall" then
			M.drawFrame(3, v5, v6, pixel, v7, facing, item)
		end
	end

	local v8, v9, v10, v11, v12 = M.state(unit, fx)

	if v8 then
		M.drawFrame(v8 == "form" and (v9 < 0.5 and 1 or 2) or v8 == "fall" and 3 or 4 + min(2, floor(v9 * 3)), v10, v11, pixel, v12, facing)
	end

	local v13 = fn5(unit, fx)

	if v13 and v13 < 0.45 then
		for j = 1, 3 do
			local v14 = (j - 2) * 60 + (fx.index or 0) * 4
			local v15 = -120 - (j == 2 and 30 or 0)
			local v16 = fx.x + v14 * v13
			local v17 = fx.footY - 6 + v15 * v13 + 480 * v13 * v13

			if v17 <= fx.footY then
				local v18 = fn3(v16, pixel)
				local v19 = fn3(v17, pixel)

				fn1(lg, s2.core)
				fn2(lg, v18, v19, pixel)
				fn1(lg, s2.light)
				fn2(lg, v18, v19 + 1, pixel)
			end
		end
	end

	lg.pop()
end

function M.draw(fx)
	M.drawGround(fx)

	for i, fx2 in ipairs(fx.arrows or {}) do
		M.drawArrow(fx, fx2)
	end
end

local function fn8(a1)
	M.drawArrow(a1.fx, a1.arrow)
end

local function fn9(a1)
	M.drawGround(a1.fx)
end

function M.appendDepthEntries(bf, a1, a2, fn, a3)
	for i, unit in ipairs(bf and bf.vfx or {}) do
		local v1 = M.timing(unit)

		if unit.kind == "arrow_rain" and not unit.style and not unit.finished then
			unit._groundPart = unit._groundPart or {
				opaqueDepthY = -1000000000,
				depthY = -1000000000,
				fx = unit,
				drawDepthPart = fn9
			}
			a2 = a2 + 1

			fn(bf, a1, a2, -1000000000, "vfx", unit._groundPart)

			for j, arrow in ipairs(unit.arrows or {}) do
				local v2 = (unit.t or 0) - (arrow.at or 0)

				if arrow.x and v2 >= 0 and v2 < v1.SPAWN + v1.FALL + max(v1.IMPACT, v1.AFTER) then
					local depthPart = arrow._depthPart or {
						fx = unit,
						arrow = arrow,
						drawDepthPart = fn8
					}

					arrow._depthPart = depthPart
					depthPart.x, depthPart.depthY, depthPart.opaqueDepthY = arrow.x, arrow.footY - (a3 or 64) / 2, arrow.footY

					local target = arrow.target

					depthPart.depthTarget = target and target.alive and not target.dying and target or nil
					a2 = a2 + 1

					fn(bf, a1, a2, depthPart.depthY, "vfx", depthPart)
				end
			end
		end
	end

	return a2
end

return M
