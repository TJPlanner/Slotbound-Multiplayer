-- Submodule: src.ui.effects.razorscale

local arch_shaman = require("src.ui.effects.arch_shaman")

local M = {
	STEP = 0.06
}
local floor = math.floor
local max = math.max
local min = math.min
local sin = math.sin
local cos = math.cos
local pi = math.pi
local abs = math.abs
local sqrt = math.sqrt
local atan2 = math.atan2
local kit = arch_shaman.kit
local disc = kit.disc
local band = kit.band
local grid = kit.grid
local cell = kit.cell
local cloud = kit.cloud
local stepOf = kit.stepOf
local hash = kit.hash

local function fn1(a1)
	return {
		(tonumber(a1:sub(1, 2), 16) + 0.25) / 255,
		(tonumber(a1:sub(3, 4), 16) + 0.25) / 255,
		(tonumber(a1:sub(5, 6), 16) + 0.25) / 255
	}
end

local s1 = {
	ink = fn1("2B2928"),
	deep = fn1("383857"),
	plate = fn1("777798"),
	light = fn1("A5ACBE"),
	red = fn1("A82113"),
	darkred = fn1("650714"),
	gold = fn1("F8E93D"),
	pale = fn1("FFF795"),
	ochre = fn1("A07D1E"),
	white = fn1("FFFFFF"),
	steel = fn1("7C7E9D"),
	ice = fn1("B9D3DA"),
	dusk = fn1("C2B8A6"),
	smoke = fn1("9E8780")
}

M.P = s1
M.SHOTS = {
	"orb_flare",
	"blade_wind",
	"crimson_orb",
	"silver_shards"
}
M.RAINS = {
	"sky_rift",
	"orb_storm",
	"landing_marks",
	"blade_gale",
	"plain"
}
M.SHOT, M.RAIN = "orb_flare", "plain"

local STEP = M.STEP

local function fn2(a1)
	love.graphics.setColor(a1[1], a1[2], a1[3], 1)
end

function M.orb(unit)
	local v1 = (unit.facing or -1) < 0 and -1 or 1

	return (unit.x or 0) + -19 * v1, (unit.y or 0) + -20
end

local s2 = {
	s1.white,
	s1.ice,
	s1.light,
	s1.steel,
	s1.deep
}
local s3 = {
	s1.white,
	s1.pale,
	s1.gold,
	s1.red,
	s1.darkred
}
local s4 = {
	s1.pale,
	s1.gold,
	s1.red,
	s1.red,
	s1.darkred
}

local function fn3(lg, a1, a2, a3, a4, a5)
	if not a2 then
		return
	end

	if a2 == 0 then
		disc(lg, a1, 0, 0, max(1, a3 * 0.4), a4[1])
	elseif a2 == 1 then
		disc(lg, a1, 0, 0, max(1.5, a3 * 0.65), a4[2], a4[3])
	elseif a2 == 2 then
		band(lg, a1, 0, 0, a3 * 0.85, a3 * 0.45, a4[3], a4[2], 1, 0.1)
	elseif a2 == 3 then
		band(lg, a1, 0, 0, a3, a3 * 0.7, a4[5], a4[4], 1, 0.3)
	elseif a2 == 4 then
		for i = 1, 8 do
			local v1 = hash((a5 or 0) + i * 3.3) * 2 * pi
			local v2 = a3 * (0.9 + hash((a5 or 0) + i * 1.9) * 0.5)

			fn2(i % 2 == 0 and a4[3] or a4[4])
			cell(lg, a1, floor(cos(v1) * v2 + 0.5), floor(sin(v1) * v2 + 0.5))
		end
	end
end

local function fn4(lg, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10)
	local v1 = max(abs(a4 - a2), abs(a5 - a3))

	if v1 < 1 then
		return
	end

	local v2 = abs(a4 - a2) >= abs(a5 - a3)

	for i = 0, v1 do
		if not a9 or not (a9 > hash((a10 or 0) + i * 2.7)) then
			local v3 = floor(a2 + (a4 - a2) * i / v1 + 0.5)
			local v4 = floor(a3 + (a5 - a3) * i / v1 + 0.5)

			if a6 > 1 then
				fn2(a8)

				if v2 then
					cell(lg, a1, v3, v4 - 1)
					cell(lg, a1, v3, v4 + 1)
				else
					cell(lg, a1, v3 - 1, v4)
					cell(lg, a1, v3 + 1, v4)
				end
			end

			fn2(a7)
			cell(lg, a1, v3, v4)
		end
	end
end

local function fn5(lg, a1, a2, a3, a4, a5, a6, a7, a8, a9)
	local v1 = max(6, floor(a2 * a4 * 2.4))
	local seen = {}

	for i = 0, v1 do
		local v2 = a3 - a4 + 2 * a4 * i / v1

		for j = 0, a5 - 1 do
			local v3 = floor(cos(v2) * (a2 - j) + 0.5)
			local v4 = floor(sin(v2) * (a2 - j) + 0.5)
			local v5 = v3 * 512 + v4

			if not seen[v5] and (not a8 or not (a8 > hash((a9 or 0) + i * 1.3))) then
				seen[v5] = true

				fn2(j == 0 and a6 or a7)
				cell(lg, a1, v3, v4)
			end
		end
	end
end

local function fn6(lg, a1, elapsed, a2, a3, fn)
	local v1 = -1

	for i, item in ipairs(a1 or {}) do
		local v2 = floor(item.t / a2)

		if v2 ~= v1 then
			v1 = v2

			local v3 = stepOf(elapsed - item.t)

			if v3 and v3 < a3 then
				fn(lg, item, v3, v2)
			end
		end
	end
end

local function fn7(lg, unit, style)
	local v1 = stepOf(unit.t)
	local v2 = grid(unit.x0, unit.y0)
	local dirX = unit.dirX or -1
	local dirY = unit.dirY or 0

	if style == "orb_flare" then
		fn3(lg, v2, v1, 5, s3, 3)
	elseif style == "blade_wind" then
		if v1 and v1 <= 4 then
			fn5(lg, grid(unit.x0 + dirX * 6, unit.y0 + dirY * 6), 4 + v1 * 1.5, atan2(dirY, dirX), 0.9, v1 < 2 and 2 or 1, v1 < 3 and s1.white or s1.ice, s1.ice, v1 >= 3 and 0.35 or nil, 5)
		end
	elseif style == "crimson_orb" then
		fn3(lg, v2, v1, 4.5, s4, 7)

		if v1 and v1 <= 6 then
			for i = 1, 6 do
				local v3 = hash(i * 4.7) * 2 * pi
				local v4 = 2 + v1 * (1 + hash(i * 2.1))

				fn2(i % 2 == 0 and s1.gold or s1.red)
				cell(lg, v2, floor(cos(v3) * v4 + 0.5), floor(sin(v3) * v4 + 0.3 * v1 * v1 / 2 + 0.5))
			end
		end
	elseif style == "silver_shards" then
		if v1 == 0 then
			disc(lg, v2, 0, 0, 1.5, s1.white)
		end

		if v1 and v1 <= 7 then
			for j = 1, 8 do
				local v5 = hash(j * 5.3) * 2 * pi
				local v6 = 1.2 + hash(j * 3.9) * 1.4
				local v7 = floor(cos(v5) * v6 * v1 + 0.5)
				local v8 = floor(sin(v5) * v6 * v1 + 0.4 * v1 * v1 + 0.5)

				fn2(({
					s1.white,
					s1.ice,
					s1.steel
				})[(j - 1) % 3 + 1])
				cell(lg, v2, v7, v8)

				if v1 <= 3 then
					cell(lg, v2, v7 + (cos(v5) > 0 and 1 or -1), v8)
				end
			end
		end
	end
end

local function fn8(lg, unit, style)
	local dirX = unit.dirX or -1
	local dirY = unit.dirY or 0
	local elapsed = unit.t or 0

	if style == "orb_flare" then
		fn6(lg, unit.path, elapsed, 0.03, 4, function(lg2, a1, a2)
			local v6 = grid(a1.x - dirX * 8, a1.y - dirY * 8)

			fn4(lg2, v6, 0, 0, floor(-dirX * 3 + 0.5), floor(-dirY * 3 + 0.5), 1, ({
				s1.white,
				s1.ice,
				s1.steel,
				s1.deep
			})[a2 + 1], s1.ice)
		end)
	elseif style == "blade_wind" then
		fn6(lg, unit.path, elapsed, 0.04, 3, function(lg2, a1, a2)
			local v6 = -dirY
			local v7 = dirX

			for j = -1, 1, 2 do
				local v8 = grid(a1.x + v6 * 6 * j - dirX * 6, a1.y + v7 * 6 * j - dirY * 6)

				fn4(lg2, v8, 0, 0, floor(-dirX * (3 - a2) + 0.5), floor(-dirY * (3 - a2) + 0.5), 1, a2 == 0 and s1.white or s1.ice, s1.ice)
			end
		end)
	elseif style == "crimson_orb" then
		local v1 = unit.p

		if v1 and v1.alive ~= false and not unit.deadT then
			local v2 = grid(v1.x, v1.y)
			local v3 = elapsed * 9

			for i = 0, 1 do
				local v4 = v3 + i * pi

				fn2(i == 0 and s1.gold or s1.red)
				cell(lg, v2, floor(cos(v4) * 3 + 0.5), floor(sin(v4) * 2 + 0.5))
			end
		end

		fn6(lg, unit.path, elapsed, 0.04, 5, function(a1, a2, a3, a4)
			local v6 = grid(a2.x - dirX * 6, a2.y - dirY * 6)

			fn2(s4[min(#s4, a3 + 2)])
			cell(a1, v6, floor((hash(a4 * 3.1) - 0.5) * 3 + 0.5), floor(a3 * 0.6 + (hash(a4 * 1.7) - 0.5) * 3 + 0.5))
		end)
	elseif style == "silver_shards" then
		local v5 = unit.p

		if v5 and v5.alive ~= false and not unit.deadT and floor(elapsed / 0.1) % 2 == 0 then
			fn2(s1.white)
			cell(lg, grid(v5.x, v5.y), 0, -1)
		end

		fn6(lg, unit.path, elapsed, 0.06, 5, function(a1, a2, a3, a4)
			local v6 = grid(a2.x - dirX * 6, a2.y - dirY * 6)

			fn2(({
				s1.ice,
				s1.steel,
				s1.steel,
				s1.deep,
				s1.deep
			})[a3 + 1])
			cell(a1, v6, 0, a3)
		end)
	end
end

local function fn9(lg, unit, style)
	if not unit.deadT then
		return
	end

	local v1 = stepOf((unit.t or 0) - unit.deadT)

	if not v1 or v1 > 8 then
		return
	end

	local v2 = grid(unit.hx, unit.hy)
	local dirX = unit.dirX or -1
	local dirY = unit.dirY or 0

	if style == "orb_flare" then
		local v3 = ({
			4,
			8,
			8,
			8
		})[v1 + 1]

		if v3 then
			local v4 = -dirY
			local v5 = dirX
			local v6 = floor((dirX * 0.6 + v4) * v3 + 0.5)
			local v7 = floor((dirY * 0.6 + v5) * v3 + 0.5)

			fn4(lg, v2, -v6, -v7, v6, v7, 2, v1 <= 1 and s1.white or s1.ice, v1 <= 1 and s1.ice or s1.steel, v1 == 3 and 0.45 or nil, 9)
		end

		if v1 >= 1 and v1 <= 4 then
			for i = 1, 5 do
				local v8 = hash(i * 6.1 + unit.hx) * 2 * pi

				fn2(i % 2 == 0 and s1.gold or s1.pale)
				cell(lg, v2, floor(cos(v8) * (2 + v1 * 1.2) + 0.5), floor(sin(v8) * (2 + v1 * 1.2) + 0.5))
			end
		end
	elseif style == "blade_wind" then
		if v1 <= 4 then
			fn5(lg, v2, 7, atan2(dirY, dirX) + pi, 0.95, v1 <= 1 and 2 or 1, v1 <= 1 and s1.white or s1.ice, s1.ice, v1 >= 3 and 0.4 or nil, 11)
		end
	elseif style == "crimson_orb" then
		fn3(lg, v2, min(v1, 3), 7, s4, 13)

		if v1 >= 4 and v1 <= 7 then
			local v9 = {}

			for j = 1, 5 do
				local v10 = (j + hash(j * 2.2) * 0.6) / 5 * 2 * pi

				v9[j] = {
					cos(v10) * 5,
					sin(v10) * 4 - (v1 - 4) * 0.6,
					1.6
				}
			end

			cloud(lg, v2, v9, s1.dusk, s1.smoke, v1 <= 5 and "fill" or v1 == 6 and "outline" or "specks")
		end
	elseif style == "silver_shards" then
		if v1 == 0 then
			disc(lg, v2, 0, 0, 2.5, s1.white, s1.ice)
		end

		for k = 1, 14 do
			local v11 = hash(k * 7.7 + unit.hx * 0.1) * 2 * pi
			local v12 = 1 + hash(k * 4.3) * 1.6
			local v13 = floor(cos(v11) * v12 * v1 + 0.5)
			local v14 = floor(sin(v11) * v12 * v1 + 0.45 * v1 * v1 + 0.5)

			if v14 < 14 then
				fn2(({
					s1.white,
					s1.ice,
					s1.steel,
					s1.light
				})[(k - 1) % 4 + 1])
				cell(lg, v2, v13, v14)

				if v1 <= 2 then
					cell(lg, v2, v13 + 1, v14)
				end
			end
		end
	end
end

local function fn10(lg, unit, blade, style, elapsed)
	local v1 = blade.p

	if not v1 or blade.landT or v1.alive == false then
		return
	end

	local v2 = grid(v1.x, v1.y - 12)
	local v3 = style == "blade_gale" and 14 or 8

	if style == "orb_storm" then
		v3 = 6
	end

	for i = 1, v3 do
		local v4 = i <= 2 and s1.white or i <= v3 * 0.6 and s1.ice or s1.steel

		if style == "orb_storm" then
			v4 = i <= 1 and s1.pale or i <= 2 and s1.gold or s1.red
		end

		fn2(v4)
		cell(lg, v2, 0, -i)
	end
end

local function fn11(lg, unit, blade, style, elapsed)
	if not blade.landT then
		return
	end

	local v1 = stepOf(elapsed - blade.landT)

	if not v1 or v1 > 8 then
		return
	end

	local v2 = grid(blade.x, blade.groundY)

	if style ~= "orb_storm" then
		local v3 = style == "blade_gale" and 6.5 or 4.5

		fn3(lg, grid(blade.x, blade.groundY - 6), min(v1, 4), v3, s2, floor(blade.x))

		local v4 = ({
			{
				"fill",
				1
			},
			{
				"fill",
				1.5
			},
			{
				"fill",
				1.9
			},
			{
				"fill",
				2.1
			},
			{
				"outline",
				2.2
			},
			{
				"specks",
				2.2
			}
		})[v1 + 1]

		if v4 then
			local v5 = style == "blade_gale" and 1.4 or 1

			cloud(lg, v2, {
				{
					-2.5 * v5 - v1 * 0.5,
					-v1 * 0.3,
					v4[2] * v5
				},
				{
					2.5 * v5 + v1 * 0.5,
					-v1 * 0.3,
					v4[2] * v5
				}
			}, s1.dusk, s1.smoke, v4[1])
		end
	else
		fn3(lg, grid(blade.x, blade.groundY - 6), v1, 5.5, s4, floor(blade.x))

		local v6 = v1 >= 3 and ({
			{
				"fill",
				1.6
			},
			{
				"fill",
				2
			},
			{
				"outline",
				2.1
			},
			{
				"specks",
				2.1
			}
		})[v1 - 2]

		if v6 then
			cloud(lg, grid(blade.x, blade.groundY - 10), {
				{
					-2,
					-(v1 - 3) * 0.6,
					v6[2]
				},
				{
					2,
					-(v1 - 3) * 0.6,
					v6[2]
				}
			}, s1.dusk, s1.smoke, v6[1])
		end
	end
end

local function fn12(lg, unit, blade, style, elapsed)
	if not blade.retT then
		return
	end

	local v1 = style == "sky_rift" and {
		s1.pale,
		s1.gold,
		s1.ochre
	} or style == "orb_storm" and {
		s1.gold,
		s1.red,
		s1.darkred
	} or style == "blade_gale" and {
		s1.white,
		s1.ice,
		s1.steel
	} or {
		s1.light,
		s1.steel,
		s1.deep
	}

	fn6(lg, blade.path, elapsed, 0.025, 3, function(a1, a2, a3)
		fn2(v1[a3 + 1])
		cell(a1, grid(a2.x, a2.y), 0, 0)
	end)

	if style == "landing_marks" then
		local v2 = stepOf(elapsed - blade.retT)
		local v3 = v2 and ({
			{
				"fill",
				1
			},
			{
				"fill",
				1.5
			},
			{
				"outline",
				1.6
			},
			{
				"specks",
				1.6
			}
		})[v2 + 1]

		if v3 then
			cloud(lg, grid(blade.x, blade.groundY), {
				{
					0,
					-v2 * 0.4,
					v3[2]
				}
			}, s1.dusk, s1.smoke, v3[1])
		end
	end
end

local function fn13(lg, unit, style)
	local elapsed = unit.t or 0
	local owner = unit.owner

	if style == "sky_rift" and unit.x0 and unit.x1 then
		local v1 = min(1, elapsed / 0.5) * (1 - min(1, max(0, elapsed - (unit.closeT or 99)) / 0.4))

		if v1 > 0 then
			local v2 = grid((unit.x0 + unit.x1) / 2, (unit.areaTop or 0) + 6)
			local v3 = floor((unit.x1 - unit.x0) / 4 * v1 + 6)

			for i = -v3, v3 do
				local v4 = floor((hash(i * 1.7) - 0.5) * 3 + 0.5)
				local v5 = abs(i) < v3 - 2 and (abs(i) < v3 - 6 and 2 or 1) or 0

				fn2(s1.pale)
				cell(lg, v2, i, v4 - v5 - 1)
				fn2(s1.gold)
				cell(lg, v2, i, v4 - v5)

				for j = -v5 + 1, v5 do
					fn2(j <= 0 and s1.darkred or s1.red)
					cell(lg, v2, i, v4 + j)
				end

				fn2(s1.gold)
				cell(lg, v2, i, v4 + v5 + 1)
			end
		end
	end

	if style == "orb_storm" and owner and owner.x and not owner.dying then
		local v6, v7 = M.orb(owner)

		for k, blade in ipairs(unit.blades) do
			local v8 = stepOf(elapsed - blade.at)

			if v8 and v8 <= 4 then
				band(lg, grid(v6, v7), 0, 0, 2.5 + v8 * 1.8, 1 + v8 * 1.8, v8 < 2 and s1.gold or s1.red, s1.red, 1, v8 >= 3 and 0.4 or nil)

				local v9 = grid(v6, v7)

				for i2 = 0, 5 do
					fn2(({
						s1.white,
						s1.pale,
						s1.gold,
						s1.gold,
						s1.red,
						s1.darkred
					})[i2 + 1])
					cell(lg, v9, 0, -v8 * 9 - i2)

					if i2 <= 1 then
						cell(lg, v9, 1, -v8 * 9 - i2)
					end
				end
			end
		end
	end

	if style == "blade_gale" and owner and owner.x and elapsed < 1.2 then
		local v10 = grid(owner.x, owner.y + 10)

		for i3 = 1, 14 do
			local v11 = elapsed * 7 + i3 / 14 * 2 * pi
			local v12 = max(0, elapsed - 0.4) * 180
			local v13 = floor(cos(v11) * 16 + 0.5)
			local v14 = floor(sin(v11) * 5 - v12 / 2 - i3 * 0.4 + 0.5)

			fn2(({
				s1.white,
				s1.ice,
				s1.steel
			})[(i3 - 1) % 3 + 1])
			cell(lg, v10, v13, v14)
			cell(lg, v10, v13 + (cos(v11) > 0 and 1 or -1), v14)
		end
	end

	for i4, blade2 in ipairs(unit.blades) do
		if style == "sky_rift" then
			local v15 = stepOf(elapsed - blade2.at)

			if v15 and v15 <= 4 then
				fn3(lg, grid(blade2.x, (unit.areaTop or 0) + 8), v15, 4.5, s3, floor(blade2.x))
			end
		end

		fn10(lg, unit, blade2, style, elapsed)
		fn11(lg, unit, blade2, style, elapsed)
		fn12(lg, unit, blade2, style, elapsed)

		if blade2.endT and (style == "sky_rift" or style == "blade_gale") then
			local v16 = stepOf(elapsed - blade2.endT)

			if v16 and v16 <= 4 then
				fn3(lg, grid(blade2.ex, blade2.ey), v16, style == "blade_gale" and 4 or 3.5, style == "sky_rift" and s3 or s2, floor(blade2.ex))
			end
		end
	end

	if style == "blade_gale" and unit.allHomeT and owner and owner.x then
		local v17 = stepOf(elapsed - unit.allHomeT)

		if v17 and v17 <= 5 then
			band(lg, grid(owner.x, owner.y), 0, 0, 8 + v17 * 2.5, 6 + v17 * 2.5, s1.ice, s1.steel, 0.8, v17 >= 3 and 0.45 or 0.15)
		end
	end
end

local function fn14(lg, a1)
	local elapsed = a1.t or 0

	for i, blade in ipairs(a1.blades) do
		if not blade.landT then
			local v1 = min(1, (elapsed - blade.at) / 0.45)
			local v2 = 2 + floor(v1 * 4) * 1.1

			band(lg, grid(blade.x, blade.groundY), 0, 0, v2, v2 - 1, s1.ice, s1.ice, 0.42)

			if v2 > 2.5 then
				band(lg, grid(blade.x, blade.groundY), 0, 0, v2 - 1.5, v2 - 2.5, s1.steel, s1.steel, 0.42, 0.3)
			end
		end
	end
end

function M.draw(unit)
	if not unit or unit.finished then
		return
	end

	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	if unit.kind == "razor_shot" then
		local style = unit.style or M.SHOT

		fn7(lg, unit, style)
		fn8(lg, unit, style)
		fn9(lg, unit, style)
	elseif unit.kind == "razor_rain" then
		local style2 = unit.style or M.RAIN

		if style2 ~= "plain" then
			fn13(lg, unit, style2)
		end
	end

	lg.pop()
end

function M.drawGround(bf)
	local lg = love.graphics

	for i, item in ipairs(bf and bf.vfx or {}) do
		if item.kind == "razor_rain" and not item.finished and (item.style or M.RAIN) == "landing_marks" then
			lg.push("all")
			lg.setShader()
			lg.setBlendMode("alpha", "alphamultiply")
			fn14(lg, item)
			lg.pop()
		end
	end
end

return M
