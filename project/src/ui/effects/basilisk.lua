-- Submodule: src.ui.effects.basilisk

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
	blue = fn1("566987"),
	deep = fn1("373757"),
	belly = fn1("885749"),
	tan = fn1("AE947A"),
	bone = fn1("CCC099"),
	stone = fn1("A89A8D"),
	purple = fn1("765183"),
	shade = fn1("51345B"),
	lilac = fn1("C6A9D1"),
	white = fn1("FFFFFF"),
	dusk = fn1("C2B8A6"),
	smoke = fn1("9E8780")
}

M.P = s1
M.BITES = {
	"fang_snap",
	"stone_chips",
	"lunge_dust",
	"impact_flash",
	"plain"
}
M.GAZES = {
	"ray",
	"stone_shell",
	"eye_charge",
	"purple_haze",
	"bar"
}
M.BITE, M.GAZE = "fang_snap", "bar"

local function fn2(a1)
	love.graphics.setColor(a1[1], a1[2], a1[3], 1)
end

function M.eye(a1, a2, a3)
	return a1 + 31 * a3, a2 + 7
end

local s2 = {
	"dbd",
	"dwd",
	".w.",
	".w."
}

local function fn3(lg, a1, a2, a3, a4)
	local list = {}
	local v1 = {}

	for i = 1, 4 do
		for j = 1, 3 do
			local v2 = s2[i]:sub(j, j)

			if v2 ~= "." then
				local v3 = a2 + j - 2
				local v4 = a4 and a3 + i - 1 or a3 - i + 1

				list[#list + 1] = {
					v3,
					v4,
					v2
				}
				v1[v3 * 512 + v4] = true
			end
		end
	end

	fn2(s1.ink)

	for k, item in ipairs(list) do
		for i2, item2 in ipairs({
			{
				1,
				0
			},
			{
				-1,
				0
			},
			{
				0,
				1
			},
			{
				0,
				-1
			}
		}) do
			local v5 = item[1] + item2[1]
			local v6 = item[2] + item2[2]

			if not v1[v5 * 512 + v6] then
				cell(lg, a1, v5, v6)
			end
		end
	end

	for i3, item3 in ipairs(list) do
		fn2(item3[3] == "w" and s1.white or item3[3] == "b" and s1.bone or s1.stone)
		cell(lg, a1, item3[1], item3[2])
	end
end

local function fn4(lg, unit, a1)
	local v1 = stepOf(unit.t)

	if not v1 then
		return
	end

	local side = unit.side or -1

	if a1 == "fang_snap" then
		local v2 = grid(unit.x, unit.y)
		local v3 = ({
			5,
			3,
			1
		})[v1 + 1]

		if v3 then
			for i, item in ipairs({
				-2,
				2
			}) do
				fn3(lg, v2, item, -v3 - 3, true)
				fn3(lg, v2, item, v3 + 3, false)
			end
		elseif v1 <= 4 then
			for j = 1, 6 do
				local v4 = floor((hash(j * 3.1) - 0.5) * 9 + 0.5)
				local v5 = floor((hash(j * 5.7) - 0.5) * 4 - (v1 - 3) + 0.5)

				fn2(j % 2 == 0 and s1.bone or s1.white)
				cell(lg, v2, v4, v5)
			end
		end
	elseif a1 == "stone_chips" then
		local v6 = grid(unit.x, unit.y)
		local v7 = floor(((unit.footY or unit.y + 26) - unit.y) / 2 + 0.5)

		if v1 <= 7 then
			for k = 1, 7 do
				local v8 = side * (1 + hash(k * 2.3) * 2.2)
				local v9 = -(1.6 + hash(k * 4.9) * 2)
				local v10 = floor(v8 * v1 + 0.5)
				local v11 = floor(v9 * v1 + 0.55 * v1 * v1 + 0.5)

				if v11 < v7 then
					fn2(({
						s1.stone,
						s1.blue,
						s1.deep,
						s1.tan
					})[(k - 1) % 4 + 1])
					cell(lg, v6, v10, v11)

					if v1 <= 3 and k % 2 == 1 then
						cell(lg, v6, v10 - side, v11)
					end
				elseif v1 <= 6 then
					fn2(s1.deep)
					cell(lg, v6, v10, v7 - 1)
				end
			end
		end
	elseif a1 == "lunge_dust" then
		local v12 = ({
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
				2.3
			},
			{
				"fill",
				2.5
			},
			{
				"outline",
				2.6
			},
			{
				"specks",
				2.6
			}
		})[v1 + 1]

		if v12 then
			local face = unit.face or side
			local v13 = grid(unit.bx + face * 14, unit.by + 34)

			cloud(lg, v13, {
				{
					face * (1 + v1 * 0.8),
					-v1 * 0.3,
					v12[2]
				},
				{
					-face * (2 + v1 * 0.6),
					-v1 * 0.2,
					v12[2] * 0.8
				}
			}, s1.dusk, s1.smoke, v12[1])

			local v14 = grid(unit.x, unit.footY or unit.y + 26)

			cloud(lg, v14, {
				{
					side * v1 * 0.6,
					-v1 * 0.3,
					v12[2] * 0.7
				}
			}, s1.dusk, s1.smoke, v12[1])
		end
	elseif a1 == "impact_flash" then
		local v15 = grid(unit.x - side * 4, unit.y)

		if v1 == 0 then
			disc(lg, v15, 0, 0, 1.5, s1.white, s1.deep)
		elseif v1 == 1 then
			disc(lg, v15, 0, 0, 2.5, s1.bone, s1.deep)
		elseif v1 == 2 then
			band(lg, v15, 0, 0, 3.5, 1.5, s1.deep, s1.blue, 1, 0.25)
		elseif v1 == 3 then
			for i2 = 1, 6 do
				local v16 = hash(i2 * 7.1) * 2 * pi
				local v17 = 3.5 + hash(i2 * 2.9) * 2

				fn2(i2 % 2 == 0 and s1.blue or s1.deep)
				cell(lg, v15, floor(cos(v16) * v17 + 0.5), floor(sin(v16) * v17 + 0.5))
			end
		end
	end
end

local function fn5(lg, a1, a2, a3, a4)
	local v1 = grid(a1, a2)
	local v2 = floor((a3 - a1) / 2 + 0.5)
	local v3 = floor((a4 - a2) / 2 + 0.5)
	local v4 = max(abs(v2), abs(v3))

	if v4 < 1 then
		return
	end

	local v5 = abs(v2) >= abs(v3)

	for i = 0, v4 do
		local v6 = floor(v2 * i / v4 + 0.5)
		local v7 = floor(v3 * i / v4 + 0.5)
		local v8 = i > 2

		fn2(s1.purple)

		if v8 then
			if not v5 then
				cell(lg, v1, v6 - 1, v7)
				cell(lg, v1, v6 + 1, v7)
			else
				cell(lg, v1, v6, v7 - 1)
				cell(lg, v1, v6, v7 + 1)
			end
		end

		fn2(i < 2 and s1.purple or s1.lilac)
		cell(lg, v1, v6, v7)
	end

	fn2(s1.shade)

	for j = -2, 2 do
		if not v5 then
			cell(lg, v1, v2 + j, v3 + (v3 > 0 and 1 or -1))
		else
			cell(lg, v1, v2 + (v2 > 0 and 1 or -1), v3 + j)
		end
	end

	fn2(s1.white)
	cell(lg, v1, v2, v3)
end

local function fn6(lg, unit, style)
	local v1 = unit.p

	if v1 and v1.alive ~= false and not unit.hitT then
		fn5(lg, unit.sx or v1.startX or v1.x, unit.sy or v1.startY or v1.y, v1.x, v1.y)
	elseif v1 and v1.alive ~= false and unit.hitT and v1.state == "dying" then
		local v2 = max(0, min(1, (v1.laserShrinkT or 0) / (v1.laserShrinkDur or 0.16)))
		local v3 = unit.sx + (unit.hx - unit.sx) * v2
		local v4 = unit.sy + (unit.hy - unit.sy) * v2

		fn5(lg, v3, v4, unit.hx, unit.hy)
	end

	if unit.hitT then
		local v5 = stepOf((unit.t or 0) - unit.hitT)
		local v6 = grid(unit.hx, unit.hy)

		if v5 == 0 then
			disc(lg, v6, 0, 0, 1.5, s1.lilac)
		elseif v5 == 1 then
			disc(lg, v6, 0, 0, 2.5, s1.purple, s1.shade)
		elseif v5 == 2 then
			band(lg, v6, 0, 0, 3.5, 1.5, s1.shade, s1.purple, 1, 0.25)
		elseif v5 == 3 then
			for i = 1, 5 do
				local v7 = hash(i * 6.3) * 2 * pi

				fn2(s1.shade)
				cell(lg, v6, floor(cos(v7) * 4 + 0.5), floor(sin(v7) * 4 + 0.5))
			end
		end
	end

	if style == "stone_shell" and unit.target then
		local target = unit.target

		if unit.petT then
			local v8 = (unit.t or 0) - unit.petT
			local v9 = stepOf(v8)
			local v10 = v9 and ({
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
					"outline",
					2.5
				},
				{
					"specks",
					2.5
				}
			})[v9 + 1]
			local px = unit.px or target.x or 0
			local v11 = (unit.py or target.y or 0) + 26

			if v10 then
				cloud(lg, grid(px, v11), {
					{
						-3 - v9 * 0.5,
						-v9 * 0.3,
						v10[2]
					},
					{
						3 + v9 * 0.5,
						-v9 * 0.3,
						v10[2]
					}
				}, s1.dusk, s1.smoke, v10[1])
			end

			if v8 < 1.2 and not unit.relT then
				local v12 = grid(px, v11)

				for j = 1, 6 do
					local v13 = (v8 - j * 0.12) / 0.5

					if v13 > 0 and v13 < 1 then
						fn2(j % 2 == 0 and s1.stone or s1.deep)
						cell(lg, v12, floor((hash(j * 3.3) - 0.5) * 12 + 0.5), floor(-2 - v13 * 16 - hash(j * 1.7) * 4 + 0.5))
					end
				end
			end
		end

		if unit.relT then
			local v14 = stepOf((unit.t or 0) - unit.relT)

			if v14 and v14 <= 7 then
				local v15 = grid(unit.rx or target.x or 0, unit.ry or target.y or 0)
				local v16 = 13

				for k = 1, 9 do
					local v17 = (hash(k * 2.7) - 0.5) * 3
					local v18 = -(1 + hash(k * 5.1) * 2.4)
					local v19 = floor(v17 * v14 + 0.5)
					local v20 = floor(v18 * v14 + 0.5 * v14 * v14 + 0.5)

					fn2(({
						s1.stone,
						s1.dusk,
						s1.smoke
					})[(k - 1) % 3 + 1])

					if v20 < v16 then
						cell(lg, v15, v19, v20)

						if v14 <= 2 then
							cell(lg, v15, v19 + 1, v20)
						end
					end
				end
			end
		end
	elseif style == "eye_charge" and unit.ex then
		local v21 = stepOf(unit.t or 0)
		local v22 = grid(unit.ex, unit.ey)

		if v21 == 0 then
			disc(lg, v22, 0, 0, 2, s1.lilac, s1.purple)
		elseif v21 == 1 then
			band(lg, v22, 0, 0, 3, 1, s1.shade, s1.purple, 1, 0.3)
		end
	elseif style == "purple_haze" then
		local v23 = stepOf(unit.t or 0)
		local v24 = v23 and ({
			{
				"fill",
				1
			},
			{
				"fill",
				1.6
			},
			{
				"fill",
				2
			},
			{
				"fill",
				2.2
			},
			{
				"outline",
				2.3
			},
			{
				"specks",
				2.3
			}
		})[v23 + 1]

		if v24 and unit.ex then
			cloud(lg, grid(unit.ex, unit.ey), {
				{
					0,
					-v23 * 0.5,
					v24[2]
				},
				{
					(unit.face or -1) * 2,
					0.5 - v23 * 0.3,
					v24[2] * 0.7
				}
			}, s1.purple, s1.shade, v24[1])
		end

		if unit.hitT then
			local v25 = stepOf((unit.t or 0) - unit.hitT)
			local v26 = v25 and ({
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
					"outline",
					2.4
				},
				{
					"specks",
					2.4
				}
			})[v25 + 1]

			if v26 then
				local v27 = {}

				for i2 = 1, 5 do
					local v28 = (i2 + hash(i2 * 4.4) * 0.5) / 5 * 2 * pi

					v27[i2] = {
						cos(v28) * (3 + v25 * 0.5),
						sin(v28) * (3 + v25 * 0.5) * 0.8 - v25 * 0.3,
						v26[2]
					}
				end

				cloud(lg, grid(unit.hx, unit.hy), v27, s1.purple, s1.shade, v26[1])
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

	if unit.kind == "basilisk_bite" then
		fn4(lg, unit, unit.style or M.BITE)
	elseif unit.kind == "basilisk_gaze" then
		local style = unit.style or M.GAZE

		if style ~= "bar" then
			fn6(lg, unit, style)
		end
	end

	lg.pop()
end

function M.hidesLaser(self, a1)
	return self and self.caveBasiliskPetrify and (a1 or self._gazeFx and self._gazeFx.style or M.GAZE) ~= "bar"
end

function M.isBasilisk(unit)
	local kind = unit and (unit.skin or unit.kind)

	return kind == "Cave Basilisk" or kind == "암굴 바실리스크" or kind == "암굴 바실리스크 (Cave Basilisk)"
end

function M.drawFront(unit, a1, a2, a3, a4, a5, a6, a7, a8, a9)
	a9 = a9 or M.GAZE

	if a9 ~= "eye_charge" or not M.isBasilisk(unit) or unit.dying then
		return
	end

	local caveBasiliskState = unit._caveBasiliskState
	local anim = unit.anim

	if not caveBasiliskState or caveBasiliskState.kind ~= "gaze" or not anim or anim.name ~= "attack2" then
		return
	end

	local frame = anim.frame or 1

	if frame < 2 or frame > 6 then
		return
	end

	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	local v1, v2 = M.eye(a3, a4, (a5 or 1) < 0 and -1 or 1)
	local v3 = grid(v1, v2)
	local v4 = (frame - 2) / 4

	for i = 1, 6 do
		local v5 = i / 6 * 2 * pi + 0.4
		local v6 = 9 * (1 - v4) + 1

		fn2(i % 2 == 0 and s1.lilac or s1.purple)
		cell(lg, v3, floor(cos(v5) * v6 + 0.5), floor(sin(v5) * v6 * 0.8 + 0.5))
	end

	lg.pop()
end

return M
