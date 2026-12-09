-- Submodule: src.ui.effects.crystal_guard

local crystal_guard_barrier = require("src.ui.effects.crystal_guard_barrier")

local M = {}
local floor = math.floor
local max = math.max
local min = math.min
local sin = math.sin
local cos = math.cos
local pi = math.pi
local abs = math.abs
local sqrt = math.sqrt

local function fn1(a1)
	return {
		(tonumber(a1:sub(1, 2), 16) + 0.25) / 255,
		(tonumber(a1:sub(3, 4), 16) + 0.25) / 255,
		(tonumber(a1:sub(5, 6), 16) + 0.25) / 255
	}
end

local s1 = {
	neon = {
		0.05,
		0.88,
		1
	},
	deep = {
		0.04,
		0.48,
		0.85
	},
	purple = {
		0.65,
		0.22,
		0.98
	},
	cyanLight = {
		0.65,
		0.95,
		1
	},
	gold = {
		1,
		0.88,
		0.3
	},
	white = {
		1,
		1,
		1
	},
	lilac = fn1("C68DF7"),
	amethyst = fn1("9343D9"),
	violet = fn1("7310AD"),
	sky = fn1("7FAEF0"),
	blue = fn1("4275BD"),
	pale = fn1("B5D6DE"),
	cyan = fn1("27FFF8"),
	ink = fn1("2B2928"),
	steel = fn1("5A7B94"),
	dust = fn1("8CADC6")
}

M.P = s1
M.STYLES = {
	"crescent_prism",
	"amethyst_spikes",
	"outlined_crystal",
	"aurora_crystal",
	"plain"
}
M.STYLE = "plain"

function M.hides(a1)
	return (a1 or M.STYLE) ~= "plain"
end

local function fn2(unit)
	if not unit then
		return M.STYLE
	end

	return unit._crystalLook or unit._crystalGuardOwner and unit._crystalGuardOwner._crystalLook or M.STYLE
end

M.lookOf = fn2

function M.isGuard(unit)
	if not unit or unit.isCrystalGuardWall then
		return false
	end

	for i, item in ipairs({
		unit.skin,
		unit.kind
	}) do
		if item == "Crystal Guard" or item == "수정 근위병" or item == "수정 근위병 (Crystal Guard)" then
			return true
		end
	end

	return false
end

local function fn3(a1)
	a1 = max(0, min(1, a1))

	return a1 * a1 * (3 - 2 * a1)
end

local function fn4(a1)
	local sinA = sin(a1 * 12.9898 + 3.719) * 43758.5453

	return sinA - floor(sinA)
end

local function fn5(a1, a2)
	return floor((tonumber(a1) or 0) / a2 + 0.5) * a2
end

local function fn6(a1, a2, a3)
	return {
		a1[1] + (a2[1] - a1[1]) * a3,
		a1[2] + (a2[2] - a1[2]) * a3,
		a1[3] + (a2[3] - a1[3]) * a3
	}
end

local function fn7(lg, a1, a2, a3, a4, a5, a6, a7)
	if a7 <= 0.01 then
		return
	end

	a3, a4 = max(a5, fn5(a3, a5)), max(a5, fn5(a4, a5))

	lg.setColor(a6[1], a6[2], a6[3], min(1, a7))
	lg.rectangle("fill", fn5(a1 - a3 * 0.5, a5), fn5(a2 - a4 * 0.5, a5), a3, a4)
end

local function fn8(lg, a1, a2, a3, a4, a5, a6)
	if a6 <= 0.01 then
		return
	end

	local v1 = (a3 * 2 + 1) * a4

	lg.setColor(a5[1], a5[2], a5[3], min(1, a6))
	lg.rectangle("fill", fn5(a1 - a3 * a4, a4), fn5(a2, a4), v1, a4)
	lg.rectangle("fill", fn5(a1, a4), fn5(a2 - a3 * a4, a4), a4, v1)
end

local function fn9(lg, a1, a2, a3, a4, a5, a6)
	if a6 <= 0.01 then
		return
	end

	lg.setColor(a5[1], a5[2], a5[3], min(1, a6))

	for i = -a3, a3 do
		local v1 = a3 - abs(i)

		lg.rectangle("fill", fn5(a1 - v1 * a4, a4), fn5(a2 + i * a4, a4), (v1 * 2 + 1) * a4, a4)
	end
end

local function fn10(lg, a1, a2, a3, a4, a5, a6, a7, pi2, a8, a9, a10)
	if a9 <= 0.01 or a8 >= 1 then
		return
	end

	local v1 = a9 * (1 - a8 * a8)
	local v2 = a7 + pi2 * min(1, a8 * 1.7)
	local v3 = pi2 * min(0.68, 0.2 + a8 * 0.65)
	local v4 = 12

	for i = 0, v4 do
		local v5 = i / v4
		local v6 = v2 - v5 * v3
		local v7 = a2 + cos(v6) * a4
		local v8 = a3 + sin(v6) * a5 + cos(v6) * a6
		local v9 = 1 - v5

		if i ~= 0 or not (a8 < 0.55) then
			local v10 = v9 > 0.45 and 2 or 1
			local v11 = a10 or {
				s1.neon,
				s1.deep,
				s1.purple
			}
			local v12 = v9 > 0.65 and v11[1] or v9 > 0.3 and v11[2] or v11[3]
			local v13 = v1 * (0.35 + v9 * 0.65)

			fn7(lg, v7, v8, a1 * (v10 + 1), a1 * v10, a1, v12, v13)

			if v9 > 0.4 then
				fn7(lg, v7, v8 - a1, a1 * v10, a1, a1, s1.white, v13 * 0.9)
			end
		else
			fn8(lg, v7, v8, 2, a1, s1.white, v1 * 1.1)
			fn9(lg, v7, v8, 1, a1, s1.gold, v1 * 0.95)
		end
	end
end

local s2 = {}

local function fn11(a1, a2, a3, distFn)
	if s2[a1] == nil then
		local ok, res = pcall(function()
			local imgData = love.image.newImageData(a2, a3)

			imgData:mapPixel(function(a4, a5)
				local v1 = (a4 + 0.5) / (a2 / 2) - 1
				local v2 = (a5 + 0.5) / (a3 / 2) - 1

				return 1, 1, 1, max(0, min(1, distFn(v1, v2)))
			end)

			local img = love.graphics.newImage(imgData)

			img:setFilter("linear", "linear")

			return img
		end)

		s2[a1] = ok and res or false
	end

	return s2[a1] or nil
end

local function fn12()
	return fn11("glow", 64, 64, function(a1, a2)
		return math.exp(-(a1 * a1 + a2 * a2) * 3.2) - 0.04
	end)
end

local function fn13()
	return fn11("beam", 32, 64, function(a1, a2)
		local v1 = (a2 + 1) / 2

		return math.exp(-a1 * a1 * 4.5) * v1 * v1 * (3 - 2 * v1)
	end)
end

local function fn14()
	return fn11("ring", 64, 64, function(a1, a2)
		return math.exp(-((math.sqrt(a1 * a1 + a2 * a2) - 0.8) / 0.1)^2)
	end)
end

local function fn15(lg, a1, a2, a3, a4, a5, a6, a7)
	local v1 = fn12()

	if not v1 or a6 <= 0.003 or a3 <= 0 or a4 <= 0 then
		return
	end

	lg.setBlendMode(a7 and "add" or "alpha", "alphamultiply")
	lg.setColor(a5[1], a5[2], a5[3], min(1, a6))
	lg.draw(v1, a1, a2, 0, a3 / 32, a4 / 32, 32, 32)
	lg.setBlendMode("alpha", "alphamultiply")
end

local function fn16(lg, a1, a2, a3, a4, a5, a6)
	local v1 = fn14()

	if not v1 or a6 <= 0.003 or a3 <= 0 then
		return
	end

	lg.setColor(a5[1], a5[2], a5[3], min(1, a6))
	lg.draw(v1, a1, a2, 0, a3 / 25.6, a4 / 25.6, 32, 32)
end

local function fn17(lg, a1, a2, a3, a4, a5, a6, a7)
	local v1 = fn13()

	if not v1 or a7 <= 0.003 or a4 <= 1 then
		return
	end

	lg.setColor(a6[1], a6[2], a6[3], min(1, a7))
	lg.draw(v1, a1, a2, a3 + pi / 2, a5 / 32, a4 / 64, 16, 64)
end

local function fn18(unit, a1)
	local v1 = crystal_guard_barrier
	local v2, v3, v4, height = v1.geometry(unit, a1)
	local seen = {}
	local list = {}
	local huge = math.huge
	local v5 = -math.huge

	for i, solidRect in ipairs(v1.solidRects(unit, a1)) do
		local v6 = floor(solidRect.x / v4 + 0.5)
		local v7 = floor(solidRect.y / v4 + 0.5)
		local v8 = v6 + max(1, floor(solidRect.w / v4 + 0.5)) - 1
		local v9 = v7 + max(1, floor(solidRect.h / v4 + 0.5)) - 1

		for j = v6, v8 do
			for k = v7, v9 do
				local v10 = j * 65536 + k

				if not seen[v10] then
					seen[v10] = true
					list[#list + 1] = {
						j,
						k
					}

					if k < huge then
						huge = k
					end

					if v5 < k then
						v5 = k
					end
				end
			end
		end
	end

	return {
		cx = v2,
		cy = v3,
		p = v4,
		height = height,
		set = seen,
		list = list,
		top = huge,
		bottom = v5,
		mid = floor(v2 / v4 + 0.5),
		foot = fn5((tonumber(unit.y) or 0) + a1 * 0.4, v4)
	}
end

local function fn19(a1, a2, a3)
	return a1.set[a2 * 65536 + a3]
end

local function fn20(lg, a1, a2, a3, a4, a5, a6, a7)
	if a5 <= 0.01 then
		return
	end

	lg.setColor(a4[1], a4[2], a4[3], min(1, a5))
	lg.rectangle("fill", a2 * a1.p + (a6 or 0), a3 * a1.p + (a7 or 0), a1.p, a1.p)
end

local function fn21(unit)
	local v1 = max(0.01, tonumber(unit._crystalGuardWallRiseDur) or 0.48)
	local crystalGuardWallT = tonumber(unit._crystalGuardWallT) or 0
	local v2 = {
		rise = min(1, (tonumber(unit._crystalGuardWallRiseT) or 0) / v1),
		t = crystalGuardWallT,
		death = unit.dying and min(1, (tonumber(unit.deathT) or 0) / 0.28) or 0,
		front = (tonumber(unit._crystalGuardFrontDirection) or -1) >= 0 and 1 or -1
	}
	local crystalGuardBlockPulseT = tonumber(unit._crystalGuardBlockPulseT) or 0

	if crystalGuardBlockPulseT > 0 then
		local v3 = crystalGuardWallT - (0.18 - crystalGuardBlockPulseT)

		if not unit._cgBlockAt or v3 - unit._cgBlockAt > 0.34 then
			unit._cgBlockAt = v3
		end
	end

	v2.block = unit._cgBlockAt and crystalGuardWallT - unit._cgBlockAt or nil

	if v2.block and v2.block > 0.6 then
		v2.block = nil
	end

	v2.flash = unit.hitFlash and unit.hitFlash.t and unit.hitFlash.dur and 1 - min(1, unit.hitFlash.t / max(0.01, unit.hitFlash.dur)) or 0

	return v2
end

local function fn22(lg, unit, a1, a2, a3)
	local v1 = a1.p
	local v2 = max(1, a1.bottom - a1.top)
	local v3 = a2.t * 0.7 % 1
	local v4 = a1.top + v2 * (v3 * 1.4 - 0.2)
	local death = a2.death

	for i, item in ipairs(a1.list) do
		local v5 = item[1]
		local v6 = item[2]
		local v7 = (v6 - a1.top) / v2
		local v8 = v7 < 0.3 and s1.neon or v7 < 0.7 and s1.deep or s1.purple

		if v5 < a1.mid then
			v8 = fn6(v8, s1.deep, 0.35)
		end

		local v9 = not fn19(a1, v5, v6 - 1)
		local v10 = not fn19(a1, v5 + 1, v6)
		local v11 = not fn19(a1, v5 - 1, v6)

		if v9 or v10 then
			v8 = s1.white
		elseif v11 then
			v8 = s1.purple
		end

		if abs(v6 - v4 + (v5 - a1.mid) * 0.6) < 1.2 and not v11 then
			v8 = fn6(v8, s1.white, 0.75)
		end

		if a2.flash > 0 then
			v8 = fn6(v8, s1.cyanLight, a2.flash * 0.35)
		end

		if not (death > 0) then
			fn20(lg, a1, v5, v6, v8, a3)
		elseif i % 2 == 0 then
			local v12 = (v5 - a1.mid) * v1
			local v13 = (v6 - (a1.top + v2 * 0.5)) * v1
			local v14 = death * 22
			local v15 = max(1, sqrt(v12 * v12 + v13 * v13))

			fn20(lg, a1, v5, v6, v8, a3 * (1 - death), v12 / v15 * v14, v13 / v15 * v14 - death * 6)
		end
	end

	local v16 = (a1.top + v2 * 0.5) * v1
	local v17 = a1.mid * v1

	if a2.rise < 1 then
		fn10(lg, v1, v17, v16 + 4, 20, v2 * v1 * 0.55, 0, pi * 0.5, -pi, a2.rise, a3)
		fn10(lg, v1, v17, v16 + 4, 20, v2 * v1 * 0.55, 0, pi * 0.5, pi, a2.rise, a3)
	elseif a2.t < 0.88 then
		local v18 = (a2.t - 0.48) / 0.4

		fn8(lg, v17, a1.top * v1 - v1 * 2, 2, v1, s1.white, a3 * (1 - fn3(v18)))
		fn9(lg, v17, a1.top * v1 - v1 * 2, 1, v1, s1.gold, a3 * (1 - fn3(v18)))
	end

	if a2.block and death == 0 then
		local v19 = a2.block / 0.22
		local v20 = a2.front > 0 and -pi * 0.45 or pi * 1.45

		fn10(lg, v1, v17 + a2.front * 4, v16, 16, v2 * v1 * 0.4, 0, v20, a2.front * pi * 0.9, v19, a3)
	end

	if death > 0 and death < 0.6 then
		local v21 = death / 0.6

		fn10(lg, v1, v17, v16, 22, v2 * v1 * 0.5, 6, -pi * 0.8, pi * 1.2, v21, a3)
		fn10(lg, v1, v17, v16, 22, v2 * v1 * 0.5, -6, -pi * 0.2, -pi * 1.2, v21, a3)
	end
end

local function fn23(lg, a1, a2, a3)
	local v1 = a1.p
	local foot = a1.foot
	local v2 = {
		{
			-9,
			5
		},
		{
			9,
			6
		},
		{
			-15,
			3
		},
		{
			15,
			4
		}
	}

	for i, item in ipairs(v2) do
		local v3 = fn3((a2.rise * 0.48 - (i - 1) * 0.06) / 0.14)
		local death = a2.death
		local v4 = floor(item[2] * v3 * (1 - death) + 0.5)

		if v4 > 0 then
			local v5 = a1.mid * v1 + item[1] * v1 * 0.5

			for j = 0, v4 - 1 do
				local v6 = max(1, floor((v4 - j) * 0.6 + 0.5))
				local v7 = foot - (j + 1) * v1

				for k = -v6 + 1, v6 - 1 do
					local v8 = j == v4 - 1 and s1.white or k < 0 and s1.violet or k == 0 and s1.lilac or s1.amethyst

					lg.setColor(v8[1], v8[2], v8[3], a3)
					lg.rectangle("fill", fn5(v5, v1) + k * v1, v7, v1, v1)
				end
			end
		end
	end
end

local function fn24(lg, unit, a1, a2, a3)
	local v1 = a1.p
	local v2 = max(1, a1.bottom - a1.top)

	fn23(lg, a1, a2, a3)

	for i, item in ipairs(a1.list) do
		local v3 = item[1]
		local v4 = item[2]
		local v5 = floor((v3 - a1.mid - (v4 - a1.top) * 0.6) / 2.5) % 3
		local v6 = v5 == 0 and s1.lilac or v5 == 1 and s1.amethyst or s1.violet
		local v7 = not fn19(a1, v3, v4 - 1)
		local v8 = not fn19(a1, v3 + 1, v4)
		local v9 = not fn19(a1, v3 - 1, v4)

		if v7 or v8 then
			v6 = s1.white
		elseif v9 then
			v6 = s1.violet
		end

		if a2.flash > 0 then
			v6 = fn6(v6, s1.lilac, a2.flash * 0.35)
		end

		if not (a2.death > 0) then
			fn20(lg, a1, v3, v4, v6, a3)
		elseif i % 3 ~= 0 then
			fn20(lg, a1, v3, v4, v6, a3 * (1 - a2.death * 1.6))
		end
	end

	local v10 = a1.mid * v1
	local v11 = (a1.top + v2 * 0.5) * v1

	if a2.death == 0 then
		for j = 1, 3 do
			local v12 = (a2.t * 0.55 + j / 3) % 1
			local v13 = j % 2 == 0 and 1 or -1

			fn8(lg, v10 + v13 * (8 + 4 * fn4(j)) * v1 * 0.5, (a1.bottom - v2 * v12) * v1, 1, v1, j == 2 and s1.white or s1.lilac, a3 * 0.8 * sin(pi * v12))
		end
	end

	if a2.block and a2.death == 0 then
		local v14 = a2.block / 0.3

		for k = 0, 3 do
			local v15 = (k - 1.5) * 0.5
			local v16 = 4 + 18 * fn3(v14)

			fn7(lg, v10 + a2.front * (6 + cos(v15) * v16), v11 + sin(v15) * v16 - 10 * v14 * (1 - v14), v1 * 2, v1, v1, k % 2 == 0 and s1.lilac or s1.white, a3 * (1 - v14))
		end

		fn8(lg, v10 + a2.front * 8, v11, 2, v1, s1.white, a3 * (1 - fn3(v14 / 0.6)))
	end

	if a2.death > 0 then
		for i2 = 0, 11 do
			local v17 = i2 / 12 * 2 * pi + 0.2
			local v18 = 6 + 34 * fn3(a2.death)
			local cosA = cos(v17)
			local sinA = sin(v17) * 0.8

			for i3 = 0, 3 do
				local v19 = i3 == 0 and s1.white or i3 == 1 and s1.lilac or s1.amethyst

				fn7(lg, v10 + cosA * (v18 - i3 * 3), v11 + sinA * (v18 - i3 * 3), v1, v1, v1, v19, a3 * (1 - a2.death) * (1 - i3 * 0.2))
			end
		end
	end
end

local function fn25(lg, unit, a1, a2, a3)
	local v1 = a1.p
	local v2 = max(1, a1.bottom - a1.top)

	local function fn33(a4, a5)
		local v27 = (a5 - a1.top) / v2

		return (a4 < a1.mid and 0 or 1) + (v27 < 0.33 and 0 or v27 < 0.66 and 2 or 4)
	end

	local death = a2.death

	local function fn34(a4, a5)
		if death <= 0 then
			return 0, 0
		end

		local v27 = fn33(a4, a5)
		local v28 = v27 % 2 == 0 and -1 or 1
		local v29 = floor(v27 / 2)

		return v28 * (1 + v29 * 0.5) * death * 6, death * death * 26 - (2 - v29) * death * 4
	end

	local v3 = death > 0.75 and 1 - (death - 0.75) / 0.25 or 1

	for i, item in ipairs(a1.list) do
		local v4 = item[1]
		local v5 = item[2]
		local v6, v7 = fn34(v4, v5)

		for j = -1, 1 do
			for k = -1, 1 do
				if (j ~= 0 or k ~= 0) and not fn19(a1, v4 + j, v5 + k) then
					fn20(lg, a1, v4 + j, v5 + k, s1.ink, a3 * v3, v6, v7)
				end
			end
		end
	end

	local v8 = a1.top + a2.t * 1 % 1 * v2

	for i2, item2 in ipairs(a1.list) do
		local v9 = item2[1]
		local v10 = item2[2]
		local v11 = (v10 - a1.top) / v2
		local v12

		if v11 > 0.72 then
			v12 = s1.violet
		elseif v9 < a1.mid then
			v12 = s1.lilac
		else
			v12 = s1.amethyst
		end

		if not fn19(a1, v9 - 1, v10 - 1) and v11 < 0.72 then
			v12 = s1.white
		end

		if abs(v9 - a1.mid) <= 1 and abs(v10 - (a1.top + v2 * 0.5)) <= 1 then
			v12 = s1.cyan
		end

		if v9 == a1.mid and abs(v10 - v8) < 0.6 then
			v12 = s1.white
		end

		if a2.flash > 0 then
			v12 = fn6(v12, s1.white, a2.flash * 0.3)
		end

		local v13, v14 = fn34(v9, v10)

		fn20(lg, a1, v9, v10, v12, a3 * v3, v13, v14)
	end

	local v15 = a1.mid * v1

	if a2.rise < 1 or a2.t < 0.7 then
		local v16 = min(1, a2.t / 0.7)

		for i3 = -1, 1, 2 do
			for i4 = 0, 1 do
				local v17 = fn5(v15 + i3 * (12 + 12 * v16 + i4 * 7), v1)
				local v18 = fn5(a1.foot - 4 - 5 * v16 - i4 * 3, v1)
				local v19 = i4 == 0 and 2 or 1
				local v20 = a3 * (1 - fn3(v16))

				for i5 = 1, 2 do
					local v21 = i5 == 1 and s1.ink or i4 == 0 and s1.pale or s1.dust
					local v22 = i5 == 1 and 1 or 0

					lg.setColor(v21[1], v21[2], v21[3], v20)
					lg.rectangle("fill", v17 - (v19 + v22) * v1, v18 - (v19 - 1 + v22) * v1, (2 * (v19 + v22) + 1) * v1, (2 * (v19 - 1 + v22) + 1) * v1)
					lg.rectangle("fill", v17 - (v19 - 1 + v22) * v1, v18 - (v19 + v22) * v1, (2 * (v19 - 1 + v22) + 1) * v1, (2 * (v19 + v22) + 1) * v1)
				end
			end
		end
	end

	if a2.block and death == 0 then
		local v23 = a2.block / 0.4
		local v24 = (a1.top + v2 * 0.45) * v1

		for i6 = 0, 1 do
			local v25 = v15 + a2.front * (8 + 10 * v23 + i6 * 4)
			local v26 = v24 - 6 + 30 * v23 * v23 - 14 * v23 + i6 * 4

			lg.setColor(s1.ink[1], s1.ink[2], s1.ink[3], a3 * (1 - fn3((v23 - 0.7) / 0.3)))
			lg.rectangle("fill", fn5(v25, v1) - v1, fn5(v26, v1) - v1, v1 * 4, v1 * 4)
			lg.setColor(s1.lilac[1], s1.lilac[2], s1.lilac[3], a3 * (1 - fn3((v23 - 0.7) / 0.3)))
			lg.rectangle("fill", fn5(v25, v1), fn5(v26, v1), v1 * 2, v1 * 2)
		end
	end
end

local function fn26(lg, unit, a1, a2, a3)
	local v1 = a1.p
	local v2 = max(1, a1.bottom - a1.top)
	local v3 = a1.mid * v1
	local v4 = (a1.top + v2 * 0.5) * v1
	local v5 = a3 * (1 - a2.death)

	fn15(lg, v3, a1.foot, 28 * (0.4 + 0.6 * a2.rise), 8, s1.lilac, 0.45 * a3 * (1 - a2.death))
	fn15(lg, v3, v4, 24, v2 * v1 * 0.62, s1.amethyst, 0.38 * v5)
	fn17(lg, v3, a1.foot, -pi / 2, v2 * v1 * 1.1, 18, s1.pale, 0.25 * v5)

	local v6 = a1.bottom - a2.t * 0.6 % 1.3 * v2

	for i, item in ipairs(a1.list) do
		local v7 = item[1]
		local v8 = item[2]
		local v9 = (v8 - a1.top) / v2
		local v10 = fn6(s1.pale, s1.lilac, fn3(v9))
		local v11 = (not fn19(a1, v7 + 1, v8) or not fn19(a1, v7 - 1, v8) or not fn19(a1, v7, v8 - 1) or not fn19(a1, v7, v8 + 1)) and 0.92 or 0.55
		local v12 = max(0, 1 - abs(v8 - v6) / 3)

		if v12 > 0 then
			v10 = fn6(v10, s1.white, v12 * 0.7)
		end

		if a2.flash > 0 then
			v11 = v11 + a2.flash * 0.2
		end

		fn20(lg, a1, v7, v8, v10, v11 * v5 * (0.4 + 0.6 * a2.rise))
	end

	fn15(lg, v3 - 3, a1.top * v1 + v2 * v1 * 0.2, 5, 3, s1.white, 0.35 * v5, true)

	if a2.block and a2.death == 0 then
		local v13 = fn3(a2.block / 0.45)

		fn16(lg, v3 + a2.front * 6, v4, 6 + 14 * v13, (6 + 14 * v13) * 1.4, s1.lilac, 0.7 * a3 * (1 - v13) * fn3(a2.block / 0.08))
		fn15(lg, v3 + a2.front * 6, v4, 10, 14, s1.pale, 0.3 * a3 * (1 - v13))
	end

	if a2.death > 0 then
		for j = 1, 10 do
			local death = a2.death
			local v14 = v3 + (fn4(j) - 0.5) * 28 + (fn4(j * 2) - 0.5) * 16 * death
			local v15 = v4 + (fn4(j * 3) - 0.5) * v2 * v1 * 0.8 - 20 * death

			fn15(lg, v14, v15, 3, 3, j % 2 == 0 and s1.lilac or s1.pale, 0.8 * a3 * (1 - death))
		end
	end
end

function M.drawWall(unit, a1, a2)
	if not unit or not unit.isCrystalGuardWall then
		return false
	end

	local v1 = fn2(unit)

	if not M.hides(v1) then
		return false
	end

	local v2 = max(0, min(1, a2 == nil and 1 or a2))
	local v3 = fn18(unit, a1)
	local v4 = fn21(unit)
	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	if v1 == "crescent_prism" then
		fn22(lg, unit, v3, v4, v2)
	elseif v1 == "amethyst_spikes" then
		fn24(lg, unit, v3, v4, v2)
	elseif v1 == "outlined_crystal" then
		fn25(lg, unit, v3, v4, v2)
	elseif v1 == "aurora_crystal" then
		fn26(lg, unit, v3, v4, v2)
	end

	lg.pop()

	return true
end

local function fn27(lg, slotMachine, a1, a2, a3, a4, a5, a6)
	local v1 = 1 - a2 * 0.15
	local v2 = (slotMachine.spin or 1) * a2 * 14

	fn10(lg, a1, a3, a4, 6, 4, 0, v2, pi * 1.1, 0.3, v1)

	for i = 1, 3 do
		fn7(lg, a3 - a5 * i * 4 * a1 * 0.5, a4 - a6 * i * 4 * a1 * 0.5, a1 * 2, a1, a1, i == 1 and s1.neon or i == 2 and s1.deep or s1.purple, v1 * (1 - i * 0.25))
	end

	fn8(lg, a3 - a5 * 14, a4 - a6 * 14, 1, a1, s1.white, v1 * 0.6 * sin(pi * a2))
end

local function fn28(lg, crystalGuardShard, a1, a2, a3, a4, a5, a6)
	local v1 = 1 - a2 * 0.15

	for i = -2, 2 do
		local v2 = i == 2 and s1.white or i >= 0 and s1.lilac or s1.amethyst

		fn7(lg, a3 + a5 * i * a1, a4 + a6 * i * a1, a1, a1, a1, v2, v1)
	end

	fn7(lg, a3 - a6 * a1, a4 + a5 * a1, a1, a1, a1, s1.violet, v1)
	fn7(lg, a3 + a6 * a1, a4 - a5 * a1, a1, a1, a1, s1.lilac, v1)

	for j = 1, 3 do
		local v3 = a2 - j * 0.12

		if v3 > 0 then
			local v4 = (tonumber(crystalGuardShard.startX) or a3) + ((tonumber(crystalGuardShard.endX) or a3) - (tonumber(crystalGuardShard.startX) or a3)) * v3
			local v5 = (tonumber(crystalGuardShard.startY) or a4) + ((tonumber(crystalGuardShard.endY) or a4) - (tonumber(crystalGuardShard.startY) or a4)) * v3 - sin(v3 * pi) * 7

			fn8(lg, v4, v5, 1, a1, j == 1 and s1.white or s1.lilac, v1 * (1 - j * 0.25))
		end
	end
end

local function fn29(lg, slotMachine, a1, a2, a3, a4)
	local v1 = 1 - a2 * 0.15
	local v2 = floor(a2 * 6 + (slotMachine.spin or 1) * 2) % 2
	local v3 = v2 == 0 and 3 or 2
	local v4 = v2 == 0 and 2 or 3

	lg.setColor(s1.ink[1], s1.ink[2], s1.ink[3], v1)
	lg.rectangle("fill", fn5(a3, a1) - a1 * (v3 * 0.5 + 1), fn5(a4, a1) - a1 * (v4 * 0.5 + 1), a1 * (v3 + 2), a1 * (v4 + 2))
	lg.setColor(s1.lilac[1], s1.lilac[2], s1.lilac[3], v1)
	lg.rectangle("fill", fn5(a3, a1) - a1 * v3 * 0.5, fn5(a4, a1) - a1 * v4 * 0.5, a1 * v3, a1 * v4)
	lg.setColor(s1.white[1], s1.white[2], s1.white[3], v1)
	lg.rectangle("fill", fn5(a3, a1) - a1 * v3 * 0.5, fn5(a4, a1) - a1 * v4 * 0.5, a1, a1)
end

local function fn30(lg, crystalGuardShard, a1, a2, a3, a4, a5, a6)
	local v1 = 1 - a2 * 0.15

	fn17(lg, a3, a4, math.atan2(-a6, -a5), 22, 9, s1.lilac, 0.55 * v1)
	fn15(lg, a3, a4, 7, 7, s1.amethyst, 0.45 * v1)
	fn15(lg, a3, a4, 3, 3, s1.white, 0.4 * v1, true)
end

function M.drawShards(self, a1)
	local crystalGuardShards = self and self._crystalGuardShards

	if not crystalGuardShards or #crystalGuardShards == 0 then
		return false
	end

	local v1 = fn2(crystalGuardShards[1].source)

	if not M.hides(v1) then
		return false
	end

	local v2 = max(1, floor(max(24, tonumber(a1) or 32) / 32 + 0.5))
	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	for i, slotMachine in ipairs(crystalGuardShards) do
		local v3 = max(0, min(1, (tonumber(slotMachine.t) or 0) / max(0.05, tonumber(slotMachine.dur) or 0.3)))
		local v4 = tonumber(slotMachine.x) or 0
		local v5 = tonumber(slotMachine.y) or 0
		local v6 = (tonumber(slotMachine.endX) or v4) - (tonumber(slotMachine.startX) or v4)
		local v7 = (tonumber(slotMachine.endY) or v5) - (tonumber(slotMachine.startY) or v5)
		local dist = sqrt(v6 * v6 + v7 * v7)
		local v8 = dist > 0.001 and v6 / dist or -1
		local v9 = dist > 0.001 and v7 / dist or 0

		if v1 == "crescent_prism" then
			fn27(lg, slotMachine, v2, v3, v4, v5, v8, v9)
		elseif v1 == "amethyst_spikes" then
			fn28(lg, slotMachine, v2, v3, v4, v5, v8, v9)
		elseif v1 == "outlined_crystal" then
			fn29(lg, slotMachine, v2, v3, v4, v5)
		elseif v1 == "aurora_crystal" then
			fn30(lg, slotMachine, v2, v3, v4, v5, v8, v9)
		end
	end

	lg.pop()

	return true
end

local function fn31(unit)
	local crystalGuardBarrierState = unit._crystalGuardBarrierState

	if not crystalGuardBarrierState then
		return nil
	end

	local v1 = unit.anim and unit.anim.name == "attack2" and (tonumber(unit.anim.frame) or 1) or 1

	return {
		phase = crystalGuardBarrierState.phase,
		t = tonumber(crystalGuardBarrierState.t) or 0,
		frame = v1,
		wall = unit._crystalGuardWall
	}
end

local function fn32(a1, a2, a3, a4, a5, a6, a7)
	local qx, qy, qw, qh = a1:getViewport()

	return a2 + (qw * 0.5 - (a6 or 0)) * (a4 or 1), a3 + (qh * 0.5 - (a7 or 0)) * (a5 or 1)
end

function M.drawBehind(unit, a1, a2, a3, a4, a5, a6, a7, a8)
	if not M.isGuard(unit) or unit.dying or not a2 then
		return
	end

	local v1 = fn2(unit)

	if not M.hides(v1) or v1 ~= "aurora_crystal" then
		return
	end

	local v2 = fn31(unit)

	if not v2 then
		return
	end

	local v3, v4 = fn32(a2, a3, a4, a5, a6, a7, a8)
	local v5 = abs(a6 or 2)
	local v6 = (a5 or 1) < 0 and -1 or 1
	local lg = love.graphics

	lg.push("all")
	lg.setShader()

	local v7 = v2.phase == "startup" and fn3(v2.t / 0.3) or v2.phase == "hold" and 1 or 1 - fn3(v2.t / 0.3)

	fn15(lg, v3 - v6 * 0.5 * v5, v4 + 7 * v5, 12, 12, s1.lilac, 0.4 * v7)
	lg.pop()
end

function M.drawFront(unit, a1, a2, a3, a4, a5, a6, a7, a8)
	if not M.isGuard(unit) or unit.dying or not a2 then
		return
	end

	local v1 = fn2(unit)

	if not M.hides(v1) then
		return
	end

	local v2 = fn31(unit)

	if not v2 then
		return
	end

	local v3, v4 = fn32(a2, a3, a4, a5, a6, a7, a8)
	local v5 = abs(a6 or 2)
	local v6 = (a5 or 1) < 0 and -1 or 1
	local v7 = max(1, floor(v5 + 0.5))
	local v8 = v3 - v6 * 0.5 * v5
	local v9 = v4 + 7 * v5
	local v10 = v3 + v6 * 4 * v5
	local v11 = v4
	local v12 = (tonumber(unit.facing) or -1) >= 0 and 1 or -1
	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	local v13 = v2.phase == "startup"
	local v14 = v13 and min(1, v2.t / 0.33) or 1
	local v15 = v2.phase == "hold" and v2.t or v2.phase == "recovery" and v2.t + 0.3 or 0

	if v1 == "crescent_prism" then
		if v13 then
			fn8(lg, v8, v9, max(1, floor(3 * v14 + 0.5)), v7, s1.white, 1.1 * (1 - v14 * 0.2))
			fn9(lg, v8, v9, max(1, floor(2 * v14 + 0.5)), v7, s1.gold, 0.9)
		elseif v15 < 0.22 then
			fn10(lg, v7, v8 + v12 * 18, v9 - 6, 18, 12, 0, -pi * 0.5 - v12 * 0.3, v12 * pi * 0.8, v15 / 0.22, 1)
		end
	elseif v1 == "amethyst_spikes" then
		if v13 then
			fn9(lg, v10, v11, max(1, floor(2 * v14 + 0.5)), v7, s1.lilac, 0.9)
			fn7(lg, v10, v11, v7, v7, v7, s1.white, 1)
		elseif v15 < 0.2 then
			local v16 = v15 / 0.2

			for i = 0, 4 do
				local v17 = (i + 1) * 7

				if v17 / 34 <= v16 + 0.1 then
					fn7(lg, v8 + v12 * v17, v9 + 8 * v5 * 0.5, v7 * 3, v7, v7, i % 2 == 0 and s1.lilac or s1.amethyst, 1 - v16 * 0.6)
				end
			end
		end
	elseif v1 == "outlined_crystal" then
		if not v13 and v15 < 0.3 then
			local v18 = v15 / 0.3

			for j = 0, 3 do
				local v19 = -pi / 2 + (j - 1.5) * 0.6
				local v20 = v8 + cos(v19) * 10 * v18
				local v21 = v9 + sin(v19) * 10 * v18 + 20 * v18 * v18

				lg.setColor(s1.ink[1], s1.ink[2], s1.ink[3], 1 - v18)
				lg.rectangle("fill", fn5(v20, v7) - v7, fn5(v21, v7) - v7, v7 * 3, v7 * 3)
				lg.setColor(s1.lilac[1], s1.lilac[2], s1.lilac[3], 1 - v18)
				lg.rectangle("fill", fn5(v20, v7), fn5(v21, v7), v7, v7)
			end
		end
	elseif v1 == "aurora_crystal" then
		local v22 = v13 and fn3(v2.t / 0.3) or v2.phase == "hold" and 1 or 1 - fn3(v2.t / 0.3)

		fn15(lg, v8, v9, 6, 6, s1.pale, 0.45 * v22, true)

		local wall = v2.wall

		if wall and wall.alive and not wall.dying and v2.phase == "hold" then
			local v23 = tonumber(wall.x) or v8
			local v24 = 10

			for k = 1, v24 - 1 do
				local v25 = k / v24
				local v26 = v8 + (v23 - v8) * v25
				local v27 = v9 + sin(v25 * pi) * -6 + sin(v2.t * 2 + v25 * 6) * 1.5

				fn15(lg, v26, v27, 2.6, 2.6, s1.lilac, 0.35 * v22 * sin(v25 * pi))
			end
		end
	end

	lg.pop()
end

crystal_guard_barrier.replaced = M.drawWall
crystal_guard_barrier.replacedShards = M.drawShards

return M
