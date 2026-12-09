-- Submodule: src.ui.effects.dark_lord

local howl_roar = require("src.ui.effects.howl_roar")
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
local kit = arch_shaman.kit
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
	deep = fn1("373757"),
	plate = fn1("4F4F77"),
	steel = fn1("777797"),
	blade = fn1("8CADC6"),
	ice = fn1("B5D6DE"),
	white = fn1("FFFFFF"),
	p1 = fn1("7310AD"),
	p2 = fn1("9343D9"),
	p3 = fn1("AE62F0"),
	p4 = fn1("C68DF7"),
	p5 = fn1("DFBDFC"),
	stone = fn1("3E3B39"),
	rock = fn1("4E4B49"),
	dusk = fn1("C2B8A6"),
	smoke = fn1("9E8780")
}

M.P = s1
M.SLASHES = {
	"amethyst_crescent",
	"steel_sparks",
	"shadow_puff",
	"dread_tear"
}
M.STRIKES = {
	"dark_charge",
	"slam_dust",
	"dread_flames",
	"dread_aura",
	"plain"
}
M.SLASH, M.STRIKE = "shadow_puff", "dark_charge"

local function fn2(a1)
	love.graphics.setColor(a1[1], a1[2], a1[3], 1)
end

function M.isDarkLord(unit)
	local kind = unit and (unit.skin or unit.kind)

	return kind == "Dark Lord" or kind == "암흑 군주" or kind == "암흑 군주 (Dark Lord)"
end

local function fn3(a1, a2)
	return {
		px = 2,
		ox = floor(a1 + 0.5) + 1,
		oy = floor(a2 + 0.5) + 1
	}
end

local function fn4(a1, a2, a3)
	return a3 > 0 and a1 - 20 or 19 - a1, a2 - 16
end

local s2 = {
	{
		"...",
		"...",
		".d.",
		"dbd",
		"cac"
	},
	{
		".e.",
		".d.",
		"dcd",
		"cbc",
		"cac"
	},
	{
		"e..",
		".d.",
		"dc.",
		"cbd",
		"cac"
	},
	{
		"...",
		".e.",
		".d.",
		"dcd",
		".c."
	},
	{
		"...",
		"...",
		"...",
		".e.",
		".d."
	}
}
local s3 = {
	a = s1.p5,
	b = s1.p4,
	c = s1.p3,
	d = s1.p2,
	e = s1.p1
}

local function fn5(lg, a1, a2, a3, a4, a5)
	local v1 = s2[a4]

	if not v1 then
		return
	end

	for i = 1, 5 do
		for j = 1, 3 do
			local v2 = v1[i]:sub(a5 and 4 - j or j, a5 and 4 - j or j)

			if v2 ~= "." then
				fn2(s3[v2])
				cell(lg, a1, a2 + j - 2, a3 - (5 - i))
			end
		end
	end
end

local function fn6(lg, a1, a2, a3, a4, a5, fn, a6, a7, a8)
	local v1 = max(abs(a4 - a2), abs(a5 - a3))

	if v1 < 1 then
		return
	end

	local v2 = {}

	for i = 0, v1 do
		local v3 = i / v1
		local v4 = floor(a2 + (a4 - a2) * v3 + 0.5)
		local v5 = floor(a3 + (a5 - a3) * v3 + 0.5)
		local v6 = fn(v3)

		for j = -v6 - 1, v6 + 1 do
			local v7 = (v4 + j) * 512 + v5
			local v8
			local v9

			if abs(j) <= v6 - 1 then
				v8, v9 = a6, 3
			elseif v6 >= abs(j) then
				v8, v9 = a7, 2
			else
				v8, v9 = a8, 1
			end

			if v8 and (v2[v7] == nil or v9 > v2[v7][2]) then
				v2[v7] = {
					v8,
					v9,
					v4 + j,
					v5
				}
			end
		end
	end

	for k = 1, 3 do
		for k2, v in pairs(v2) do
			if v[2] == k then
				fn2(v[1])
				cell(lg, a1, v[3], v[4])
			end
		end
	end
end

local function fn7(lg, a1, a2, a3, a4, distFn, a5, a6, a7, a8)
	for i = 1, a3 do
		local v1, v2 = distFn(i, a4)
		local v3 = floor(v1 * a2 + 0.5)
		local v4 = floor(v2 * a2 + a5 * a2 * a2 + 0.5)

		if v4 < (a8 or 99) then
			fn2(a6[min(#a6, a2 + 1)])
			cell(lg, a1, v3, v4)

			if a2 >= 1 and a2 <= (a7 or 0) then
				local v5 = floor(v1 * (a2 - 0.6) + 0.5)
				local v6 = floor(v2 * (a2 - 0.6) + a5 * (a2 - 0.6)^2 + 0.5)

				if v5 ~= v3 or v6 ~= v4 then
					fn2(a6[min(#a6, a2 + 2)])
					cell(lg, a1, v5, v6)
				end
			end
		end
	end
end

local function fn8(lg, unit, a1)
	local v1 = stepOf(unit.t)

	if not v1 then
		return
	end

	local side = unit.side or -1
	local v2 = grid(unit.x, unit.y)

	if a1 == "amethyst_crescent" then
		if v1 >= 1 and v1 <= 6 then
			for i = 1, 8 do
				local v3 = v1 - 1 - i % 2

				if v3 >= 0 then
					fn2(v3 < 2 and s1.p3 or v3 < 4 and s1.p2 or s1.p1)
					cell(lg, v2, floor(side * (1 + hash(i * 3.7) * 4) + 0.5), floor((hash(i * 5.1) - 0.5) * 14 + v3 * 1.4 + 0.5))
				end
			end
		end
	elseif a1 == "steel_sparks" then
		if v1 <= 7 then
			local v4 = grid(unit.x + side * 2, unit.y - 2)

			fn7(lg, v4, v1, 12, unit.x, function(a2)
				local v15 = -1.2 + hash(a2 * 2.3) * 1.7
				local v16 = 2.2 + hash(a2 * 4.1) * 1.4

				return side * cos(v15) * v16, sin(v15) * v16
			end, 0.32, {
				s1.white,
				s1.white,
				s1.p5,
				s1.p4,
				s1.p3,
				s1.p2,
				s1.p1,
				s1.p1
			}, 4, 16)
		end
	elseif a1 == "shadow_puff" then
		local v5 = ({
			{
				"fill",
				1.2
			},
			{
				"fill",
				1.8
			},
			{
				"fill",
				2.2
			},
			{
				"fill",
				2.4
			},
			{
				"fill",
				2.4
			},
			{
				"outline",
				2.5
			},
			{
				"specks",
				2.5
			}
		})[v1 + 1]

		if v5 then
			local v6 = {
				{
					side * (3 + v1 * 0.9),
					-1 - v1 * 0.5,
					v5[2]
				},
				{
					side * (6 + v1 * 1.3),
					-2 - v1 * 0.8,
					v5[2] * 0.7
				},
				{
					side * (2.5 + v1 * 0.5),
					2 - v1 * 0.2,
					v5[2] * 0.6
				}
			}

			if v1 >= 2 then
				v6[4] = {
					side * (4 + v1 * 0.6),
					-4 - v1 * 0.8,
					v5[2] * 0.55
				}
			end

			cloud(lg, v2, v6, s1.p2, s1.p1, v5[1])

			if v1 <= 1 then
				fn2(s1.p4)
				cell(lg, v2, side * 3, -1)
				cell(lg, v2, side * 4, -2)
			end
		end
	elseif a1 == "dread_tear" then
		local v7 = side * 2
		local v8 = -9
		local v9 = -side * 2
		local v10 = 8
		local v11 = ({
			0,
			1,
			2,
			2,
			1.4,
			0
		})[v1 + 1]

		if v1 == 0 then
			fn6(lg, v2, v7, v8, v9, v10, function()
				return 0
			end, s1.white, s1.white, s1.p1)
		elseif v11 then
			local v12 = v1 <= 4 and s1.ink or s1.p1

			fn6(lg, v2, v7, v8, v9, v10, function(a2)
				return floor(v11 * sin(pi * a2) + 0.5)
			end, v12, v1 <= 3 and s1.p1 or s1.p2, v1 <= 4 and s1.p4 or nil)
		elseif v1 <= 7 then
			for j = 1, 4 do
				fn2(j % 2 == 0 and s1.p2 or s1.p1)
				cell(lg, v2, floor((hash(j * 4.3) - 0.5) * 4 + 0.5), floor((hash(j * 2.9) - 0.5) * 14 + 0.5))
			end
		end

		if v1 >= 2 and v1 <= 5 then
			for k = 1, 5 do
				local v13 = 7 - (v1 - 2) * 1.7
				local v14 = k / 5 * 2 * pi + 0.5

				fn2(k % 2 == 0 and s1.p4 or s1.p5)
				cell(lg, v2, floor(cos(v14) * v13 + 0.5), floor(sin(v14) * v13 * 1.2 + 0.5))
			end
		end
	end
end

local proxy = setmetatable({}, {
	__mode = "k"
})

local function fn9(a1, a2)
	local v1 = proxy[a2]

	if v1 then
		return v1
	end

	local list = {}
	local qx, qy, qw, qh = a2:getViewport()

	for i = 0, qh - 1 do
		for j = 0, qw - 1 do
			local pxR, pxG, pxB, pxA = a1.imageData:getPixel(qx + j, qy + i)

			if pxA > 0 and pxR > 0.98 and pxG > 0.98 and pxB > 0.98 then
				list[#list + 1] = {
					j,
					i
				}
			end
		end
	end

	proxy[a2] = list

	return list
end

local s4 = {
	[4] = {
		"p1"
	},
	[5] = {
		"p1"
	},
	[6] = {
		"p1"
	},
	[7] = {
		"p1"
	},
	[8] = {
		"p1"
	},
	[9] = {
		"p1"
	},
	[10] = {
		"p1"
	},
	[11] = {
		"p2"
	},
	[12] = {
		"p2"
	},
	[13] = {
		"p2"
	},
	[14] = {
		"p2"
	},
	[15] = {
		"p3",
		"p1"
	},
	[16] = {
		"p3",
		"p1"
	},
	[17] = {
		"p2"
	},
	[18] = {
		"p2"
	},
	[19] = {
		"p1"
	},
	[20] = {
		"p1"
	}
}

function M.drawBehind(unit, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11)
	a10, a11 = a10 or M.SLASH, a11 or M.STRIKE

	if not M.isDarkLord(unit) or unit.dying then
		return
	end

	local anim = unit.anim

	if not anim or not a2 or not a9 or not a9.imageData then
		return
	end

	local frame = anim.frame or 1
	local v1 = (a5 or 1) < 0 and -1 or 1
	local v2 = fn3(a3, a4)
	local lg = love.graphics

	if a10 == "amethyst_crescent" and anim.name == "attack" and frame >= 6 and frame <= 8 then
		lg.push("all")
		lg.setShader()
		lg.setBlendMode("alpha", "alphamultiply")

		local v3 = fn9(a9, a2)
		local v4 = ({
			[6] = {
				{
					2,
					s1.p1
				},
				{
					1,
					s1.p3
				}
			},
			[7] = {
				{
					2,
					s1.p1
				},
				{
					1,
					s1.p2
				}
			},
			[8] = {
				{
					1,
					s1.p1
				}
			}
		})[frame]

		for i, item in ipairs(v4) do
			fn2(item[2])

			for j, item2 in ipairs(v3) do
				local v5, v6 = fn4(item2[1], item2[2], v1)

				for k = -item[1], item[1] do
					for i2 = -item[1], item[1] do
						if abs(i2) + abs(k) <= item[1] + (item[1] > 1 and 0 or 1) then
							cell(lg, v2, v5 + i2, v6 + k)
						end
					end
				end
			end
		end

		lg.pop()
	elseif a11 == "dread_aura" and anim.name == "attack2" and unit._darkLordFearStrikeCast and s4[frame] then
		local v7 = howl_roar.frame(a9, a2)

		if not v7 then
			return
		end

		lg.push("all")
		lg.setShader()
		lg.setBlendMode("alpha", "alphamultiply")

		local v8 = s4[frame]

		if v8[2] then
			fn2(s1[v8[2]])

			for i3, item3 in ipairs(v7.rim2) do
				local v9, v10 = fn4(item3.c, item3.r, v1)

				cell(lg, v2, v9, v10)
			end
		end

		fn2(s1[v8[1]])

		for i4, item4 in ipairs(v7.rim) do
			local v11, v12 = fn4(item4.c, item4.r, v1)

			cell(lg, v2, v11, v12)
		end

		lg.pop()
	end
end

local function fn10(lg, unit, style)
	if not unit.hitT then
		return
	end

	local v1 = stepOf((unit.t or 0) - unit.hitT)

	if not v1 then
		return
	end

	local v2 = grid(unit.sx, unit.sy)

	if style == "dark_charge" then
		if v1 <= 2 then
			local v3 = ({
				4,
				7,
				8
			})[v1 + 1]

			for i = -v3, v3 do
				fn2(abs(i) <= v3 - 2 and v1 < 2 and (v1 == 0 and s1.p5 or s1.p4) or v1 < 2 and s1.p3 or s1.p2)

				if v1 ~= 2 or not (hash(i * 3.3) < 0.35) then
					cell(lg, v2, i, 0)
				end
			end
		end

		if v1 <= 9 then
			fn7(lg, v2, v1, 16, 7, function(a1)
				return (hash(a1 * 2.9) - 0.5) * 3.2, -(2.4 + hash(a1 * 5.7) * 2.6)
			end, 0.4, {
				s1.p5,
				s1.p5,
				s1.p4,
				s1.p4,
				s1.p3,
				s1.p3,
				s1.p2,
				s1.p2,
				s1.p1,
				s1.p1
			}, 3, 1)
		end

		local v4 = ({
			{
				"fill",
				1.4
			},
			{
				"fill",
				2
			},
			{
				"fill",
				2.4
			},
			{
				"fill",
				2.6
			},
			{
				"outline",
				2.7
			},
			{
				"specks",
				2.7
			}
		})[v1]

		if v4 then
			cloud(lg, v2, {
				{
					-5 - v1 * 0.8,
					1 - v1 * 0.2,
					v4[2]
				},
				{
					5 + v1 * 0.8,
					1 - v1 * 0.2,
					v4[2]
				}
			}, s1.dusk, s1.smoke, v4[1])
		end
	elseif style == "slam_dust" then
		local v5 = ({
			{
				"fill",
				2.2
			},
			{
				"fill",
				3
			},
			{
				"fill",
				3.6
			},
			{
				"fill",
				4
			},
			{
				"fill",
				4.2
			},
			{
				"fill",
				4.2
			},
			{
				"fill",
				4.2
			},
			{
				"outline",
				4.3
			},
			{
				"specks",
				4.3
			}
		})[v1 + 1]

		if v5 then
			local v6 = {
				{
					0,
					-v1 * 0.3,
					v5[2] * 0.8
				}
			}

			for j, item in ipairs({
				-1,
				1
			}) do
				v6[#v6 + 1] = {
					item * (3 + v1 * 1.6),
					-v1 * 0.3,
					v5[2]
				}

				if v1 >= 1 then
					v6[#v6 + 1] = {
						item * (7 + v1 * 2.2),
						0.5 - v1 * 0.25,
						v5[2] * 0.8
					}
				end

				if v1 >= 3 then
					v6[#v6 + 1] = {
						item * (11 + v1 * 2.4),
						1 - v1 * 0.2,
						v5[2] * 0.6
					}
				end
			end

			cloud(lg, v2, v6, s1.dusk, s1.smoke, v5[1])
		end

		if v1 <= 9 then
			for k = 1, 10 do
				local v7 = (hash(k * 2.7) - 0.5) * 4
				local v8 = -(1.8 + hash(k * 5.3) * 2.4)
				local v9 = floor(v7 * v1 + 0.5)
				local v10 = floor(-2 + v8 * v1 + 0.45 * v1 * v1 + 0.5)

				if v10 < 2 then
					fn2(({
						s1.rock,
						s1.stone,
						s1.plate,
						s1.p2
					})[(k - 1) % 4 + 1])
					cell(lg, v2, v9, v10)

					if v1 <= 5 and k % 3 ~= 0 then
						cell(lg, v2, v9 + 1, v10)
						cell(lg, v2, v9, v10 + 1)
						cell(lg, v2, v9 + 1, v10 + 1)
					end
				end
			end
		end
	elseif style == "dread_flames" then
		local v11 = {
			1,
			2,
			3,
			2,
			3,
			4,
			5
		}

		for i2, item2 in ipairs(unit.hits or {}) do
			local v12 = grid(item2.x, item2.footY - 2)

			for i3, item3 in ipairs({
				-4,
				0,
				4
			}) do
				local v13 = v11[v1 - (i3 + i2) % 2 + 1]

				if v1 - (i3 + i2) % 2 >= 0 and v13 then
					fn5(lg, v12, item3, i3 == 2 and 1 or 0, v13, item3 < 0)
				end
			end

			if v1 >= 4 and v1 <= 9 then
				for i4 = 1, 2 do
					fn2(v1 <= 6 and s1.p3 or s1.p1)
					cell(lg, v12, i4 == 1 and -2 or 2, -5 - (v1 - 4) * 1.5 - i4)
				end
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

	if unit.kind == "dark_slash" then
		fn8(lg, unit, unit.style or M.SLASH)
	elseif unit.kind == "dark_strike" then
		local style = unit.style or M.STRIKE

		if style ~= "plain" then
			fn10(lg, unit, style)
		end
	end

	lg.pop()
end

local s5 = {
	[11] = {
		36,
		2
	},
	[12] = {
		36,
		2
	},
	[13] = {
		14,
		2
	},
	[14] = {
		14,
		2
	}
}

function M.drawFront(unit, a1, a2, a3, a4, a5, a6, a7, a8, a9)
	a9 = a9 or M.STRIKE

	if a9 ~= "dark_charge" or not M.isDarkLord(unit) or unit.dying then
		return
	end

	local anim = unit.anim

	if not unit._darkLordFearStrikeCast or not anim or anim.name ~= "attack2" then
		return
	end

	local frame = anim.frame or 1

	if frame < 4 or frame > 14 then
		return
	end

	local v1 = (a5 or 1) < 0 and -1 or 1
	local v2 = fn3(a3, a4)
	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	if not (frame <= 10) then
		local v3 = s5[frame]
		local v4, v5 = fn4(v3[1], v3[2], v1)

		for i = 1, 4 do
			local v6 = i / 4 * 2 * pi + frame * 0.9

			fn2(i % 2 == 0 and s1.p5 or s1.p3)
			cell(lg, v2, v4 + floor(cos(v6) * 3 + 0.5), v5 + floor(sin(v6) * 2 + 0.5))
		end
	else
		local v7, v8 = fn4(5, 10, v1)
		local v9 = (frame - 4) / 6

		for j = 1, 6 do
			local v10 = j / 6 * 2 * pi + v9 * 1.4
			local v11 = 9 * (1 - v9) + 2.5

			fn2(j % 2 == 0 and s1.p4 or s1.p3)
			cell(lg, v2, v7 + floor(cos(v10) * v11 + 0.5), v8 + floor(sin(v10) * v11 * 0.8 + 0.5))
		end
	end

	lg.pop()
end

return M
