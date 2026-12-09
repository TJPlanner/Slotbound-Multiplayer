-- Submodule: src.ui.effects.twilight_barrage

local arrow_rain = require("src.ui.effects.arrow_rain")

local M = {
	SHEET = "src/sprites/units/ArcherMan/04Legend/03LegendArcherMan_01_01Skill.png"
}
local floor = math.floor
local max = math.max
local min = math.min
local abs = math.abs
local s1 = {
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
	},
	white = {
		1,
		1,
		1
	},
	gold = {
		0.875,
		0.78,
		0.435
	}
}
local s2

function M.useSheet(a1)
	M._data, s2 = a1
end

function M.cells()
	if s2 then
		return s2
	end

	local data = M._data or love.image.newImageData(M.SHEET)

	s2 = {}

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

		s2[i] = list
	end

	return s2
end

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

local function fn5(fx)
	return arrow_rain.timing(fx)
end

local function fn6(fx, a1)
	local v1 = fn5(fx)
	local v2 = (fx.t or 0) - (a1.at or 0) - v1.SPAWN - v1.FALL

	return v2 >= 0 and v2 or nil
end

local function fn7(fx)
	local v1
	local v2
	local v3
	local v4

	for i, arrow in ipairs(fx.arrows or {}) do
		if arrow.x then
			v1, v2 = min(v1 or arrow.x, arrow.x), max(v2 or arrow.x, arrow.x)
			v3, v4 = min(v3 or arrow.footY, arrow.footY), max(v4 or arrow.at, arrow.at)
		end
	end

	return v1, v2, v3, v4
end

local function fn8(lg, a1, a2, a3, groundScale, pixel, a4, a5, a6)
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

local function fn9(lg)
	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")
end

function M.drawGate(fx)
	local v1 = fn5(fx)
	local v2, v3, v4, v5 = fn7(fx)

	if not v2 then
		return
	end

	local elapsed = fx.t or 0
	local v6 = v5 + v1.SPAWN + v1.FALL * 0.3
	local v7

	if elapsed < 0 then
		return
	elseif elapsed < 0.2 then
		v7 = fn4(elapsed / 0.2)
	elseif elapsed < v6 then
		v7 = 1
	elseif elapsed < v6 + 0.25 then
		v7 = 1 - (elapsed - v6) / 0.25
	else
		return
	end

	local lg = love.graphics
	local pixel = fx.pixel or 2
	local v8 = fn3((v2 + v3) / 2, pixel)
	local v9 = fn3(v4 - v1.HEIGHT, pixel) - 25
	local v10 = ((v3 - v2) / 2 / pixel + 14) * v7
	local v11 = 3.5 * math.sqrt(v7)

	if v10 < 2 then
		return
	end

	fn9(lg)

	for i = -math.ceil(v11), math.ceil(v11) do
		for j = -math.ceil(v10), math.ceil(v10) do
			local v12 = v11 * (1 - (abs(j) / v10)^6)

			if abs(i) <= v12 + 0.35 then
				local v13 = i == 0 and s1.mid or s1.mid2

				if abs(i) > v12 - 0.65 then
					if not (i < 0) then
						v13 = s1.light
					else
						v13 = (v8 + j) % 4 == 0 and s1.gold or s1.pale
					end
				end

				if abs(j) >= v10 - 1.5 then
					v13 = s1.core
				end

				fn1(lg, v13)
				fn2(lg, v8 + j, v9 + i, pixel)
			end
		end
	end

	for k, arrow in ipairs(fx.arrows or {}) do
		local v14 = elapsed - (arrow.at or 0)

		if arrow.x and v14 > 0.02 and v14 < v1.SPAWN + 0.04 then
			local v15 = fn3(arrow.x, pixel)

			fn1(lg, s1.white)

			for i2 = -3, 3 do
				fn2(lg, v15 + i2, v9, pixel)
			end

			fn1(lg, s1.core)
			fn2(lg, v15 - 4, v9, pixel)
			fn2(lg, v15 + 4, v9, pixel)
		end
	end

	lg.pop()
end

function M.drawGround(fx)
	local lg = love.graphics
	local pixel = fx.pixel or 2
	local groundScale = fx.groundScale or 0.5

	fn9(lg)

	for i, arrow in ipairs(fx.arrows or {}) do
		local v1 = arrow.x and fn6(fx, arrow)

		if v1 and v1 < 0.42 then
			fn8(lg, arrow.x, arrow.footY, (4 + 13 * fn4(v1 / 0.42)) * pixel, groundScale, pixel, v1 < 0.1 and s1.white or s1.light, s1.mid2, v1 < 0.2 and 2 or 1)
		end
	end

	lg.pop()
end

local function fn10(unit, fx, a1, a2)
	local v1, v2, v3, v4, v5 = arrow_rain.state(unit, fx, a1)

	if not v1 then
		return nil
	end

	arrow_rain.drawFrame(v1 == "form" and (v2 < 0.5 and 1 or 2) or v1 == "fall" and 3 or 4 + min(2, floor(v2 * 3)), v3, v4, unit.pixel or 2, v5, unit.facing or 1, a2, M.cells())

	return v1
end

function M.drawArrow(fx, fx2)
	local v1 = fn5(fx)
	local v2 = (fx.t or 0) - (fx2.at or 0)

	if not fx2.x or v2 < 0 or v2 >= v1.SPAWN + v1.FALL + max(v1.IMPACT, v1.AFTER) then
		return
	end

	local lg = love.graphics
	local pixel = fx.pixel or 2

	fn9(lg)

	for i, item in ipairs({
		s1.mid2,
		s1.pale
	}) do
		local v3 = (fx.t or 0) - (3 - i) * 0.035

		if arrow_rain.state(fx, fx2, v3) == "fall" then
			fn10(fx, fx2, v3, item)
		end
	end

	fn10(fx, fx2, fx.t)

	local v4 = fn6(fx, fx2)

	if v4 and v4 < v1.AFTER then
		local v5 = fn3(fx2.x, pixel)
		local v6 = fn3(fx2.footY, pixel) - 1

		if v4 < 0.09 then
			local v7 = floor(14 * (1 - v4 / 0.09) + 0.5)

			for j = 0, v7 - 1 do
				fn1(lg, s1.white)
				fn2(lg, v5, v6 - j, pixel)
				fn1(lg, j < v7 - 3 and s1.core or s1.pale)
				fn2(lg, v5 - 1, v6 - j, pixel)
				fn2(lg, v5 + 1, v6 - j, pixel)
			end
		end

		for k = 1, 4 do
			local v8 = k - 2.5
			local v9 = v8 * 48 + (fx2.index or 0) * 3
			local v10 = -130 + abs(v8) * 18
			local v11 = fx2.x + v9 * v4
			local v12 = fx2.footY - 6 + v10 * v4 + 520 * v4 * v4

			if v12 <= fx2.footY then
				local v13 = fn3(v11, pixel)
				local v14 = fn3(v12, pixel)

				fn1(lg, s1.white)
				fn2(lg, v13, v14, pixel)
				fn1(lg, s1.pale)
				fn2(lg, v13, v14 + 1, pixel)
			end
		end
	end

	lg.pop()
end

function M.draw(fx)
	M.drawGround(fx)
	M.drawGate(fx)

	for i, fx2 in ipairs(fx.arrows or {}) do
		M.drawArrow(fx, fx2)
	end
end

local function fn11(a1)
	M.drawArrow(a1.fx, a1.arrow)
end

local function fn12(a1)
	M.drawGround(a1.fx)
end

local function fn13(a1)
	M.drawGate(a1.fx)
end

function M.appendDepthEntries(bf, a1, a2, fn, a3)
	local v1 = (a3 or 64) / 2

	for i, fx in ipairs(bf and bf.vfx or {}) do
		local v2 = fn5(fx)

		if fx.kind == "arrow_rain" and fx.style == "twilight" and not fx.finished then
			fx._groundPart = fx._groundPart or {
				opaqueDepthY = -1000000000,
				depthY = -1000000000,
				fx = fx,
				drawDepthPart = fn12
			}
			a2 = a2 + 1

			fn(bf, a1, a2, -1000000000, "vfx", fx._groundPart)

			local v3

			for j, arrow in ipairs(fx.arrows or {}) do
				if arrow.x then
					v3 = max(v3 or arrow.footY, arrow.footY)
				end

				local v4 = (fx.t or 0) - (arrow.at or 0)

				if arrow.x and v4 >= 0 and v4 < v2.SPAWN + v2.FALL + max(v2.IMPACT, v2.AFTER) then
					local depthPart = arrow._depthPart or {
						fx = fx,
						arrow = arrow,
						drawDepthPart = fn11
					}

					arrow._depthPart = depthPart
					depthPart.x, depthPart.depthY, depthPart.opaqueDepthY = arrow.x, arrow.footY - v1, arrow.footY

					local target = arrow.target

					depthPart.depthTarget = target and target.alive and not target.dying and target or nil
					a2 = a2 + 1

					fn(bf, a1, a2, depthPart.depthY, "vfx", depthPart)
				end
			end

			if v3 then
				fx._gatePart = fx._gatePart or {
					fx = fx,
					drawDepthPart = fn13
				}
				fx._gatePart.depthY, fx._gatePart.opaqueDepthY = v3 - v1 + 0.02, v3 + 0.02
				a2 = a2 + 1

				fn(bf, a1, a2, fx._gatePart.depthY, "vfx", fx._gatePart)
			end
		end
	end

	return a2
end

return M
