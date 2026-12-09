-- Submodule: src.ui.effects.space_guardian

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
local sqrt = math.sqrt
local kit = arch_shaman.kit
local grid = kit.grid
local cell = kit.cell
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
	yellow = fn1("F7F757"),
	gold = fn1("DFC76F"),
	white = fn1("FFFFFF"),
	cyan = fn1("27FFF8"),
	sky = fn1("7FAEF0"),
	blue = fn1("4275BD"),
	navy = fn1("2E5285")
}

M.P = s1
M.STYLES = {
	"star_outline",
	"star_orbit",
	"star_crest",
	"star_wall",
	"plain"
}
M.STYLE = "star_outline"

local STEP = M.STEP

local function fn2(gold)
	love.graphics.setColor(gold[1], gold[2], gold[3], 1)
end

function M.hides(a1)
	return (a1 or M.STYLE) ~= "plain"
end

local function fn3(unit)
	return unit and unit._guardLook or M.STYLE
end

function M.isGuardian(unit)
	local kind = unit and (unit.skin or unit.kind)

	return kind == "Space Guardian" or kind == "우주 수호자" or kind == "우주 수호자 (Space Guardian)"
end

local function fn4(a1, a2)
	return {
		px = 2,
		ox = floor(a1 + 0.5) + 1,
		oy = floor(a2 + 0.5) + 1
	}
end

local function fn5(a1, a2, a3)
	return a3 > 0 and a1 - 16 or 15 - a1, a2 - 16
end

local function fn6(unit)
	local spaceGuardianShieldT = tonumber(unit._spaceGuardianShieldT) or 0
	local v1 = unit._spaceGuardianShieldSpawnBurst

	if (not unit._spaceGuardianShieldActive or not (spaceGuardianShieldT > 0)) and not v1 then
		return nil
	end

	local spaceGuardianShieldMaxDur = tonumber(unit._spaceGuardianShieldMaxDur) or 2.5
	local v2 = {
		age = max(0, spaceGuardianShieldMaxDur - spaceGuardianShieldT),
		left = spaceGuardianShieldT,
		end_ = spaceGuardianShieldT < 0.22 and 1 - spaceGuardianShieldT / 0.22 or 0
	}

	if v1 then
		v2.rise = min(1, (tonumber(v1.t) or 0) / max(0.01, tonumber(v1.dur) or 0.35))
	end

	local spaceGuardianShieldHitT = tonumber(unit._spaceGuardianShieldHitT) or 0

	if spaceGuardianShieldHitT > 0 then
		v2.hit = spaceGuardianShieldHitT / 0.18

		local v3 = (tonumber(unit._spaceGuardianShieldHitX) or (unit.x or 0) - 100) - (unit.x or 0)
		local v4 = (tonumber(unit._spaceGuardianShieldHitY) or unit.y or 0) - (unit.y or 0)
		local dist = sqrt(v3 * v3 + v4 * v4) + 0.01

		v2.hx, v2.hy = v3 / dist, v4 / dist
	end

	return v2
end

local function fn7(lg, a1, a2, a3, a4, a5)
	if a4 <= 0 then
		fn2(a5 and s1.white or s1.yellow)
		cell(lg, a1, a2, a3)

		return
	end

	local v1 = a4 >= 2 and 2 or 1

	if a4 >= 3 then
		v1 = 3
	end

	for i = 1, v1 do
		fn2(i == v1 and s1.gold or s1.yellow)
		cell(lg, a1, a2 + i, a3)
		cell(lg, a1, a2 - i, a3)
		cell(lg, a1, a2, a3 + i)
		cell(lg, a1, a2, a3 - i)
	end

	if a4 >= 3 then
		fn2(s1.gold)
		cell(lg, a1, a2 + 1, a3 + 1)
		cell(lg, a1, a2 - 1, a3 + 1)
		cell(lg, a1, a2 + 1, a3 - 1)
		cell(lg, a1, a2 - 1, a3 - 1)
		fn2(s1.yellow)
		cell(lg, a1, a2, a3 - 4)
	end

	fn2((a5 or a4 >= 2) and s1.white or s1.yellow)
	cell(lg, a1, a2, a3)
end

local function fn8(a1)
	return a1 > 0 and -1.5 or 0.5, -4.5
end

local function fn9(lg, a1, a2, a3, a4)
	if #a2.rim == 0 then
		return
	end

	local top = a2.top or 0
	local v1 = (a2.bottom or 31) - top + 8
	local v2 = top - 2 + floor(a4.age / 0.05) % v1
	local v3 = a4.rise and top + (a2.bottom - top + 3) * a4.rise or 99

	for i, item in ipairs(a2.rim) do
		if v3 >= item.r and (not (a4.end_ > 0) or not (hash(i * 3.7) < a4.end_)) then
			local v4, v5 = fn5(item.c, item.r, a3)
			local gold = s1.gold

			if item.r == v2 then
				gold = s1.white
			elseif item.r == v2 - 1 or item.r == v2 + 1 then
				gold = s1.yellow
			end

			if a4.hit and a4.hx and v4 * a4.hx + v5 * a4.hy > 2 then
				gold = a4.hit > 0.5 and s1.white or s1.yellow
			end

			fn2(gold)
			cell(lg, a1, v4, v5)
		end
	end
end

local function fn10(lg, a1, a2, a3)
	for i = 1, 3 do
		local v1 = a2.age * 2.1 + i * 2 * pi / 3
		local rise = a2.rise and a2.rise or 1
		local v2 = 12 * rise
		local v3 = 3.5 * rise
		local sinA = sin(v1)

		if sinA >= 0 == a3 then
			local v4 = floor(cos(v1) * v2 + 0.5)
			local v5 = floor(sinA * v3 - 1 + 0.5)

			for j = 1, 2 do
				local v6 = v1 - j * 0.32

				fn2(j == 1 and s1.gold or s1.navy)
				cell(lg, a1, floor(cos(v6) * v2 + 0.5), floor(sin(v6) * v3 - 1 + 0.5))
			end

			local v7 = a3 and 2 or 1

			if a2.end_ > 0 then
				v7 = a2.end_ > 0.6 and 0 or 1
			end

			local v8 = false

			if a2.hit and a2.hx and v4 * a2.hx + v5 * a2.hy > 0 then
				v7, v8 = 3, a2.hit > 0.5
			end

			fn7(lg, a1, v4, v5, v7, v8)
		end
	end
end

local function fn11(lg, enemy, a1, a2)
	local v1 = grid(enemy.x or 0, enemy.y or 0)
	local v2, v3 = fn8(a2)
	local rise = a1.rise or 1
	local v4 = floor(v2 * (1 - rise) + 0.5)
	local v5 = floor(v3 + (-13 - v3) * rise + 0.5) + floor(sin(a1.age * 2.4) * 0.9 + 0.5)
	local v6 = 3

	if a1.end_ > 0 then
		v6 = a1.end_ > 0.6 and 1 or 2
	end

	local v7 = floor(a1.age / 0.3) % 2 == 1 and v6 >= 3
	local v8 = a1.hit and a1.hit > 0.4

	fn7(lg, v1, v4, v5, v6, v8)

	if v7 or v8 then
		fn2(s1.gold)
		cell(lg, v1, v4 - 4, v5)
		cell(lg, v1, v4 + 4, v5)
		cell(lg, v1, v4, v5 + 4)
	end

	if v6 >= 3 then
		for i = 1, 2 do
			if (floor(a1.age / 0.4) + i) % 3 ~= 0 then
				fn2(i == 1 and s1.yellow or s1.cyan)
				cell(lg, v1, v4 + (i == 1 and -6 or 5), v5 + (i == 1 and 2 or -3))
			end
		end
	end

	if a1.hit and a1.hx then
		local v9 = floor(4 + a1.hit * 6)

		for j = 2, v9 do
			fn2(j > v9 - 2 and s1.gold or s1.yellow)
			cell(lg, v1, v4 + floor(a1.hx * j + 0.5), v5 + floor(a1.hy * j + 0.5))
		end
	end
end

local s2 = {
	".a.",
	"aba",
	"bwb",
	"aba",
	".a."
}

local function fn12(lg, enemy, a1, a2)
	local v1 = grid(enemy.x or 0, enemy.y or 0)
	local v2, v3 = fn8(a2)
	local rise = a1.rise or 1

	for i, item in ipairs({
		-9,
		-3,
		3,
		9
	}) do
		local v4 = a2 * 9 + (i % 2 == 0 and a2 or 0)
		local v5 = item + floor(sin(a1.age * 2 + i * 1.3) * 0.9 + 0.5)
		local v6 = floor(v2 + (v4 - v2) * rise + 0.5)
		local v7 = floor(v3 + (v5 - v3) * rise + 0.5)
		local v8 = a1.hit and a1.hy and abs(v7 - a1.hy * 12) < 5

		if not (a1.end_ > 0) then
			for j = 1, 5 do
				for k = 1, 3 do
					local v9 = s2[j]:sub(k, k)

					if v9 ~= "." then
						local gold = v9 == "a" and s1.gold or v9 == "b" and s1.yellow or s1.white

						if v8 and a1.hit > 0.5 then
							gold = v9 == "a" and s1.yellow or s1.white
						end

						fn2(gold)
						cell(lg, v1, v6 + k - 2, v7 + j - 3)
					end
				end
			end

			if i < 4 then
				fn2(s1.cyan)
				cell(lg, v1, v6, v7 + 3)
			end

			if v8 then
				for i2 = 1, 4 do
					local v10 = 3 + (1 - a1.hit) * 6

					fn2(i2 % 2 == 0 and s1.white or s1.yellow)
					cell(lg, v1, v6 + floor(a1.hx * v10 + (hash(i2 * 4.1) - 0.5) * 4 + 0.5), v7 + floor(a1.hy * v10 + (hash(i2 * 2.7) - 0.5) * 4 + 0.5))
				end
			end
		else
			local v11 = floor(a1.end_ * 5)

			for i3 = 1, 4 do
				fn2(i3 % 2 == 0 and s1.gold or s1.yellow)
				cell(lg, v1, v6 + floor((hash(i * 3 + i3) - 0.5) * 2 * v11 + 0.5), v7 + floor(v11 * v11 * 0.4 * (0.5 + hash(i + i3 * 2.3)) + 0.5))
			end
		end
	end
end

local function fn13(lg, enemy, a1, a2)
	if not a1.hit or not a1.hx then
		return
	end

	local v1 = grid(enemy.x or 0, enemy.y or 0)
	local v2 = 9 + (1 - a1.hit) * 6
	local v3 = floor(a1.hx * v2 + 0.5)
	local v4 = floor(a1.hy * v2 * 0.7 - 2 + 0.5)

	if a2 == "star_outline" then
		fn7(lg, v1, v3, v4, a1.hit > 0.5 and 2 or 1, a1.hit > 0.7)
	end

	for i = 1, 3 do
		local v5 = v2 + 2 + (1 - a1.hit) * 5 + i
		local v6 = (hash(i * 5.3) - 0.5) * 1.2
		local v7 = a1.hx * cos(v6) - a1.hy * sin(v6)
		local v8 = a1.hx * sin(v6) + a1.hy * cos(v6)

		fn2(i == 2 and s1.white or s1.yellow)
		cell(lg, v1, floor(v7 * v5 + 0.5), floor(v8 * v5 * 0.7 - 2 + 0.5))
	end
end

function M.drawAbove(bf, fn)
	if not bf then
		return
	end

	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	for i, unit in ipairs(bf.enemies or {}) do
		if (fn and fn(unit) or not fn and M.isGuardian(unit)) and unit.alive ~= false and not unit.dying then
			local v1 = fn3(unit)
			local v2 = fn6(unit)

			if v2 and M.hides(v1) then
				local v3 = (unit.facing or -1) < 0 and -1 or 1

				if v1 == "star_crest" then
					fn11(lg, unit, v2, v3)
				elseif v1 == "star_wall" then
					fn12(lg, unit, v2, v3)
				else
					fn13(lg, unit, v2, v1)
				end
			end
		end
	end

	lg.pop()
end

function M.drawBehind(unit, a1, a2, a3, a4, a5, a6, a7, a8, a9)
	if not M.isGuardian(unit) or unit.dying then
		return
	end

	local v1 = fn3(unit)

	if v1 ~= "star_outline" and v1 ~= "star_orbit" then
		return
	end

	local v2 = fn6(unit)

	if not v2 then
		return
	end

	local lg = love.graphics
	local v3 = (a5 or 1) < 0 and -1 or 1

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	if v1 ~= "star_outline" then
		fn10(lg, fn4(a3, a4), v2, false)
	else
		local v4 = a9 and a2 and howl_roar.frame(a9, a2)

		if v4 then
			fn9(lg, fn4(a3, a4), v4, v3, v2)
		end
	end

	lg.pop()
end

function M.drawFront(unit, a1, a2, a3, a4, a5, a6, a7, a8)
	if not M.isGuardian(unit) or unit.dying or fn3(unit) ~= "star_orbit" then
		return
	end

	local v1 = fn6(unit)

	if not v1 then
		return
	end

	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")
	fn10(lg, fn4(a3, a4), v1, true)
	lg.pop()
end

return M
