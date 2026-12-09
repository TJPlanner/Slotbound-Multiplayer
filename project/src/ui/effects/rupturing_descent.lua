-- Submodule: src.ui.effects.rupturing_descent

local shadow_step = require("src.ui.effects.shadow_step")
local reapers_dance = require("src.ui.effects.reapers_dance")

local M = {
	STYLE = "shadow_wings",
	STYLES = {
		"fallen_halo",
		"abyss_spikes",
		"crimson_hellfire",
		"shadow_wings",
		"doom_wings",
		"ruin_star"
	},
	METEOR = {
		ruin_star = true,
		shadow_wings = true,
		doom_wings = true
	}
}
local floor = math.floor
local max = math.max
local min = math.min
local sin = math.sin
local cos = math.cos
local pi = math.pi
local abs = math.abs
local sqrt = math.sqrt
local s1 = 0.55

local function fn1(a1)
	local function fn60(a2)
		return min(1, (tonumber(a1:sub(a2, a2 + 1), 16) + 0.25) / 255)
	end

	return {
		fn60(1),
		fn60(3),
		fn60(5)
	}
end

local s2 = {
	ink = fn1("2B2928"),
	shade = fn1("41404D"),
	smoke = fn1("5F597B"),
	grey = fn1("9491A9"),
	deep = fn1("761142"),
	mid = fn1("A12650"),
	crimson = fn1("C2204F"),
	rose = fn1("E8608A"),
	pale = fn1("E4E1EE"),
	white = fn1("FFFFFF"),
	violet = fn1("8567CD")
}

M.P = s2

local function fn2(a1)
	return max(0, min(1, a1))
end

local function fn3(a1)
	a1 = fn2(a1)

	return a1 * a1 * (3 - 2 * a1)
end

local function fn4(a1)
	a1 = fn2(a1)

	return 1 - (1 - a1) * (1 - a1)
end

local function fn5(a1)
	local sinA = sin(a1 * 12.9898 + 4.1414) * 43758.5453

	return sinA - floor(sinA)
end

local function fn6(a1, a2)
	love.graphics.setColor(a1[1], a1[2], a1[3], a2 or 1)
end

local function fn7()
	return require("src.game.unit_abilities").rupturing_descent
end

local function fn8(a1, a2, a3)
	return {
		ox = floor(a1 / a3 + 0.5) * a3 - a3 * 0.5,
		oy = floor(a2 / a3 + 0.5) * a3 - a3 * 0.5,
		px = a3
	}
end

local function fn9(lg, a1, sinA, sinA2)
	lg.rectangle("fill", a1.ox + floor(sinA + 0.5) * a1.px, a1.oy + floor(sinA2 + 0.5) * a1.px, a1.px, a1.px)
end

local function fn10(a1, a2, a3, a4, sinA)
	a3, a4 = floor(a3 + 0.5), floor(a4 + 0.5)

	if a4 < a3 then
		return
	end

	a1.rectangle("fill", a2.ox + a3 * a2.px, a2.oy + floor(sinA + 0.5) * a2.px, (a4 - a3 + 1) * a2.px, a2.px)
end

local function fn11(lg, a1, a2, a3, a4)
	if a2 < 0.5 then
		return
	end

	a3 = max(0.5, a3)

	local v1 = floor(a3 + 0.5)

	for i = -v1, v1 do
		local v2 = i / (a3 + 0.5)
		local v3 = floor(a2 * sqrt(max(0, 1 - v2 * v2)) + 0.5)
		local v4 = -1

		if a4 then
			local v5 = a2 - a4
			local v6 = a3 - a4 * a3 / a2

			if v5 > 0.5 and v6 > 0.3 then
				local v7 = i / (v6 + 0.5)

				if abs(v7) < 1 then
					v4 = floor(v5 * sqrt(1 - v7 * v7) + 0.5)
				end
			end
		end

		if v4 < 0 then
			fn10(lg, a1, -v3, v3, i)
		elseif v4 < v3 then
			fn10(lg, a1, v4 + 1, v3, i)
			fn10(lg, a1, -v3, -v4 - 1, i)
		end
	end
end

local s3

local function fn12()
	if s3 then
		return s3
	end

	local imgData = love.image.newImageData(64, 64)

	imgData:mapPixel(function(a1, a2)
		local v1 = (a1 + 0.5 - 32) / 32
		local v2 = (a2 + 0.5 - 32) / 32
		local v3 = max(0, 1 - sqrt(v1 * v1 + v2 * v2))

		return 1, 1, 1, v3 * v3
	end)

	s3 = love.graphics.newImage(imgData)

	s3:setFilter("linear", "linear")

	return s3
end

local function fn13(lg, a1, a2, a3, a4, a5, a6, a7)
	if a6 <= 0.004 or a3 <= 0 then
		return
	end

	if a7 then
		lg.setBlendMode("add", "alphamultiply")
	end

	lg.setColor(a5[1], a5[2], a5[3], min(1, a6))
	lg.draw(fn12(), a1, a2, 0, a3 / 32, a4 / 32, 32, 32)

	if a7 then
		lg.setBlendMode("alpha")
	end
end

local function fn14(pose)
	return pose and pose.quad and shadow_step.mask(pose)
end

local function fn15(a1, pose, a2, a3)
	shadow_step.rect(a1, pose, a2, a3)
end

local function fn16(pose, a1, a2)
	local dx = pose.dx or 2
	local dy = pose.dy or 2

	return pose.x0 + (a1 + 0.5) * dx, pose.y0 + (a2 + 0.5) * dy
end

local function fn17(pose)
	local v1 = fn14(pose)

	if not v1 then
		return nil
	end

	return fn16(pose, (v1.left + v1.right) * 0.5, (v1.top + v1.bottom) * 0.5)
end

local function fn18(a1, a2, a3)
	if not a1 or a2 == 0 and a3 == 0 then
		return a1
	end

	return {
		asset = a1.asset,
		quad = a1.quad,
		x0 = a1.x0 + a2,
		y0 = a1.y0 + a3,
		dx = a1.dx,
		dy = a1.dy,
		mask = a1.mask
	}
end

local function fn19(lg, pose, a1, a2, a3, a4, a5)
	local v1 = fn14(pose)

	if not v1 or a1 <= 0.05 then
		return
	end

	local v2 = reapers_dance.rings(v1)

	fn6(a1 > 0.6 and a3[1] or a3[2])

	for i, item in ipairs(v2[1]) do
		fn15(lg, pose, item.c, item.r)
	end

	if a1 > 0.85 then
		fn6(a3[2], fn3((a1 - 0.85) / 0.15))

		for j, item2 in ipairs(v2[2]) do
			fn15(lg, pose, item2.c, item2.r)
		end
	end

	if (a4 or 0) <= 0 then
		return
	end

	for k, item3 in ipairs(v2[1]) do
		if item3.top and item3.c % (a5 or 3) == 0 then
			local v3 = floor(min(1, a1) * a4 * (0.45 + 0.55 * sin(a2 * 2.4 + item3.c * 0.9)) + 0.5)

			for i2 = 1, v3 do
				fn6(i2 == v3 and a3[3] or i2 > v3 * 0.5 and a3[2] or a3[1])
				fn15(lg, pose, item3.c, item3.r - i2)
			end
		end
	end
end

local function fn20(a1, pose, a2, a3, a4, a5, a6, a7, a8)
	local v1 = fn14(pose)

	if not v1 or a3 <= 0.02 then
		return
	end

	fn6(a2, a3)

	local dx = pose.dx or 2
	local dy = pose.dy or 2

	a6 = a6 or 1

	for i, cell in ipairs(v1.cells) do
		local v2 = pose.x0 + cell.c * dx + (dx < 0 and dx or 0)
		local v3 = pose.y0 + cell.r * dy

		if a6 ~= 1 then
			v2, v3 = a7 + (v2 - a7) * a6, a8 + (v3 - a8) * a6
		end

		a1.rectangle("fill", v2 + (a4 or 0), v3 + (a5 or 0), abs(dx) * a6, dy * a6)
	end
end

local function fn21(lg, pose, a1, a2, a3, a4, a5, a6, a7)
	local v1 = fn14(pose)

	if not v1 or a2 <= 0.02 then
		return
	end

	fn6(a1, a2)

	local dx = pose.dx or 2
	local dy = pose.dy or 2

	a5 = a5 or 1

	for i, ring in ipairs(reapers_dance.rings(v1)[1]) do
		local v2 = pose.x0 + ring.c * dx + (dx < 0 and dx or 0)
		local v3 = pose.y0 + ring.r * dy

		if a5 ~= 1 then
			v2, v3 = a6 + (v2 - a6) * a5, a7 + (v3 - a7) * a5
		end

		lg.rectangle("fill", v2 + (a3 or 0), v3 + (a4 or 0), abs(dx) * a5, dy * a5)
	end
end

local function fn22(lg, a1, a2, a3, a4, a5, a6, a7, a8)
	if a5 <= 0.02 or a2 < 1 then
		return
	end

	a4 = max(1, floor(a4 + 0.5))

	fn6(a6, a5)
	fn11(lg, a1, a2, a2 * a3, a4)
	fn6(a7, a5)
	fn11(lg, a1, a2, a2 * a3, 1)

	if a8 and a8 > 0.02 and a4 >= 2 then
		fn6(s2.white, min(s1, a5 * a8))
		fn11(lg, a1, a2 - 1, (a2 - 1) * a3, 1)
	end
end

local function fn23(a1, a2, sinA, a3, a4, a5, a6)
	a4 = floor(a4 + 0.5)

	if a4 < 1 or a6 <= 0.02 then
		return
	end

	for i = 0, a4 - 1 do
		local v1 = floor(a5 * (1 - i / a4) + 0.5)
		local sinA2 = a3 - i

		fn6(s2.ink, a6)
		fn10(a1, a2, sinA - v1, sinA + v1, sinA2)
		fn6(s2.crimson, a6)
		fn9(a1, a2, sinA - v1, sinA2)

		if v1 > 0 then
			fn6(s2.deep, a6)
			fn9(a1, a2, sinA + v1, sinA2)
		end
	end

	fn6(s2.pale, a6)
	fn9(a1, a2, sinA, a3 - a4)
end

local function fn24(a1, a2, a3, a4, a5, a6, a7, a8, a9)
	a5 = floor(a5 + 0.5)

	if a5 < 1 or a7 <= 0.02 then
		return
	end

	for i = 0, a5 - 1 do
		local v1 = i / a5
		local v2 = floor(a6 * (1 - v1)^0.7 + 0.5)
		local v3 = floor(sin(a8 * 2.6 + a9 + i * 0.45) * v1 * 1.6 + 0.5)
		local sinA = a4 - i
		local v4 = a3 + v3

		if not (i >= a5 - 2) then
			fn6(s2.ink, a7)
			fn10(a1, a2, v4 - v2, v4 + v2, sinA)
			fn6(s2.crimson, a7)
			fn9(a1, a2, v4 - v2, sinA)
			fn9(a1, a2, v4 + v2, sinA)

			if v1 > 0.55 then
				fn6(s2.deep, a7)
				fn10(a1, a2, v4 - v2 + 1, v4 + v2 - 1, sinA)
			end
		else
			fn6(i == a5 - 1 and s2.pale or s2.crimson, a7)
			fn10(a1, a2, v4 - v2, v4 + v2, sinA)
		end
	end
end

local function fn25(lg, a1, a2, a3, a4, a5, a6, a7)
	if a4 < 0.5 or a5 <= 0.02 then
		return
	end

	fn6(a6, a5)
	fn11(lg, a1, a4, a4 * 0.55)

	if a4 >= 1.5 then
		fn6(a7, a5)
		fn10(lg, a1, a2 - floor(a4 * 0.5), a2 + floor(a4 * 0.3), a3 - floor(a4 * 0.55 + 0.5))
	end
end

local s4 = {
	{
		1,
		0,
		3
	},
	{
		0,
		1,
		1
	},
	{
		1,
		1,
		2
	},
	{
		0,
		2,
		1
	},
	{
		1,
		2,
		1
	},
	{
		-1,
		3,
		1
	}
}

local function fn26(a1, a2, a3, a4, a5, a6)
	if a6 <= 0.02 then
		return
	end

	for i, item in ipairs(s4) do
		fn6(item[3] == 1 and s2.ink or item[3] == 2 and s2.smoke or s2.crimson, a6)
		fn9(a1, a2, a3 + a5 * item[1], a4 + item[2])
	end
end

local function fn27(lg, a1, a2, a3, a4, a5, a6, a7, a8, a9)
	if a2 < 0 or a6 < a2 or a8 <= 0.02 then
		return
	end

	for i = 1, a3 do
		local v1 = fn5(a7 + i * 3.1)
		local v2 = fn5(a7 + i * 5.3)
		local v3 = fn5(a7 + i * 7.7)

		if not a9 or v3 < 0.5 == (a9 < 0) then
			local v4 = (v1 - 0.5) * 2
			local v5 = fn4(a2 / (a6 * 0.4))
			local v6 = v4 * a4 * v5 + sin(a2 * 4 + i * 1.7) * 1.5 * v5
			local v7 = -a5 * (0.35 + 0.65 * v2) * v5 + a2 * a2 * 11 * (0.5 + v3)
			local v8 = a8 * (1 - fn3((a2 - a6 * 0.55) / (a6 * 0.45)))

			fn26(lg, a1, v6, v7, v4 >= 0 and 1 or -1, v8)
		end
	end
end

local function fn28(a1)
	local v1 = a1.a

	if not v1 or not v1.mx then
		return nil
	end

	local v2 = fn7()
	local v3 = v2.T
	local pixel = a1.pixel or 2

	if not a1.ox then
		a1.ox, a1.oy = v1.mx, v1.feet
	end

	local v4 = {
		px = pixel,
		t = a1.t or 0,
		T = v3,
		face = v1.face or 1,
		seed = a1.seed or 0,
		U = v2
	}

	v4.s = a1.impactAt and v4.t - a1.impactAt or nil
	v4.cast = v4.s and v3.slam + v4.s or a1.cast or v4.t
	v4.pre = v4.s and 1 - fn3(v4.s / 0.25) or a1.cutAt and 1 - fn3((v4.t - a1.cutAt) / 0.5) or 1

	local gone = v1.gone and 0 or v1.lift or 0

	v4.x, v4.mid, v4.top, v4.feet, v4.ground, v4.lift = v1.mx, v1.mid - gone, v1.top - gone, v1.feet - gone, v1.feet, gone
	v4.pose = not v1.gone and fn18(v1.pose, v1.shake or 0, 0) or nil
	v4.gather = fn3((v4.cast - 0.1) / (v3.rise - 0.1))
	v4.air = fn3((v4.cast - v3.rise) / 0.3)
	v4.charge = fn3((v4.cast - v3.air) / (v3.fall - v3.air))
	v4.dive = fn2((v4.cast - v3.fall) / (v3.slam - v3.fall))
	v4.R, v4.FLAT, v4.SWEEP, v4.ER, v4.ET = a1.reach or v2.REACH, v2.FLAT, v2.SWEEP, a1.echoR or v2.ECHO_R, v2.ECHO_T
	v4.lx, v4.ly = a1.lx or v4.x, a1.ly or v4.ground

	local swordCell = a1.swordCell

	if v4.pose then
		v4.sx, v4.sy = fn16(v4.pose, swordCell and swordCell[1] or 19, swordCell and swordCell[2] or 30)
	else
		v4.sx, v4.sy = v4.x, v4.mid + 10
	end

	return v4
end

local function fn29(a1, a2)
	return a1.R * fn4(a2 / a1.SWEEP)
end

local function fn30(a1, a2)
	a1._trail = a1._trail or {}

	local trail = a1._trail

	if a2.pose and (#trail == 0 or trail[#trail].pose ~= a2.pose) then
		trail[#trail + 1] = {
			pose = a2.pose,
			t = a2.t
		}

		if #trail > 14 then
			table.remove(trail, 1)
		end
	end
end

local function fn31(a1, a2)
	local trail = a1._trail

	return trail and trail[#trail - a2] and trail[#trail - a2].pose or nil
end

local s5 = {
	s2.ink,
	s2.deep,
	s2.crimson
}

local function fn32(lg, a1, a2, a3, a4)
	local v1 = (a2.gather * 0.75 + a2.air * 0.25) * a2.pre

	if v1 <= 0.02 then
		return
	end

	if not a3 then
		local v2 = a2.gather * (1 - fn3((a2.cast - a2.T.rise) / 0.3)) * a2.pre

		if v2 > 0.02 then
			local v3 = fn8(a1.ox, a1.oy, a2.px)

			fn6(s2.ink, 0.8 * v2)
			fn11(lg, v3, 9 * v2, 3.5 * v2)
			fn6(s2.deep, 0.8 * v2)
			fn11(lg, v3, 9 * v2, 3.5 * v2, 1)

			for i = 1, 6 do
				local v4 = ((a2.cast - 0.1) * 1.6 + fn5(i * 2.1 + a2.seed)) % 1
				local v5 = fn8(a1.ox + (fn5(i * 4.7) - 0.5) * 30 * (1 - v4), a1.oy - v4 * 40, a2.px)

				fn6(i % 2 == 0 and s2.crimson or s2.ink, v2 * sin(v4 * pi))
				fn9(lg, v5, 0, 0)
			end
		end

		return
	end

	fn19(lg, a2.pose, min(0.8, v1), a2.t, {
		s2.ink,
		s2.deep,
		s2.crimson
	}, a4 or 2, 3)
end

local function fn33(lg, a1, a2)
	local v1 = a2.charge * a2.pre

	if v1 <= 0.02 or not a2.pose then
		return
	end

	fn13(lg, a2.sx, a2.sy, 14 + 8 * v1, 14 + 8 * v1, s2.crimson, 0.45 * v1)

	for i = 1, 8 do
		local v2 = (a2.cast * 1.8 + fn5(i * 1.9 + a2.seed)) % 1
		local v3 = i / 8 * 2 * pi + a2.seed
		local v4 = 22 * (1 - fn4(v2)) + 2
		local v5 = fn8(a2.sx + cos(v3) * v4 * a2.px, a2.sy + sin(v3) * v4 * a2.px * 0.8, a2.px)
		local v6 = v1 * sin(v2 * pi)

		fn6(v2 > 0.7 and s2.pale or s2.crimson, v6)
		fn9(lg, v5, 0, 0)
		fn6(s2.deep, v6 * 0.8)
		fn9(lg, v5, floor(cos(v3) + 0.5), floor(sin(v3) * 0.8 + 0.5))
	end

	local v7 = fn8(a2.sx, a2.sy, a2.px)

	fn6(s2.white, min(1, v1))
	fn9(lg, v7, 0, 0)
	fn6(s2.pale, v1 * 0.9)
	fn9(lg, v7, 0, -1)
	fn9(lg, v7, 0, 1)
end

local function fn34(lg, a1, a2, a3)
	local v1 = a2.cast - a2.T.rise

	if v1 < 0 or v1 > 1.2 then
		return
	end

	local v2 = fn8(a1.ox, a1.oy, a2.px)

	if not a3 then
		local v3 = fn4(v1 / 0.3)
		local v4 = 1 - fn3((v1 - 0.15) / 0.3)

		fn22(lg, v2, 4 + 12 * v3, a2.FLAT, 2 - v3, v4, s2.shade, s2.grey, nil)

		for i = 1, 6 do
			local v5 = (i - 0.5) / 6 * 2 * pi + a2.seed
			local v6 = fn8(a1.ox + cos(v5) * (8 + 14 * v3) * a2.px, a1.oy + sin(v5) * (8 + 14 * v3) * a2.px * a2.FLAT - v3 * 4, a2.px)

			fn25(lg, v6, 0, 0, 2.5 * (1 - fn3((v1 - 0.1) / 0.5)), 0.9, s2.grey, s2.pale)
		end

		fn27(lg, v2, v1, 6, 12, 14, 1.1, a2.seed + 11, 1, -1)

		if v1 < 0.35 and not M.METEOR[a1.style or M.STYLE] then
			fn21(lg, fn31(a1, 3), s2.crimson, 1 - fn3(v1 / 0.35))
		end

		return
	end

	fn27(lg, v2, v1, 6, 12, 14, 1.1, a2.seed + 11, 1, 1)
end

local function fn35(lg, a1, a2, a3)
	if a2.dive <= 0 or M.METEOR[a1.style or M.STYLE] then
		return
	end

	local v1 = a2.s and 1 - fn3(a2.s / 0.2) or 1

	if not a3 then
		fn21(lg, fn31(a1, 3), s2.crimson, v1)
		fn21(lg, fn31(a1, 6), s2.deep, v1 * 0.85)

		return
	end

	for i = 1, 6 do
		local v2 = (i % 2 == 0 and 1 or -1) * (7 + 4 * fn5(i * 3.3 + a2.seed) + (i > 2 and 4 or 0))
		local v3 = floor(6 + 8 * fn5(i * 5.1) + 6 * a2.dive)
		local v4 = fn8(a2.x + v2 * a2.px, a2.mid - (4 + 6 * fn5(i)) * a2.px, a2.px)

		for j = 0, v3 - 1 do
			fn6(j == 0 and s2.pale or j < v3 * 0.5 and s2.crimson or s2.deep, v1 * (1 - j / v3))
			fn9(lg, v4, 0, -j)
		end
	end
end

local function fn36(lg, a1, a2, a3)
	local v1 = a2.s

	if not v1 or v1 > 1.6 then
		return
	end

	local v2 = fn8(a1.ix or a2.x, a1.iy or a2.ground, a2.px)
	local v3 = 1 - fn3((v1 - 0.4) / 0.6)

	if not a3 then
		local v4 = fn29(a2, v1)
		local style = a1.style and M.LOOK[a1.style] and a1.style or M.STYLE

		fn6(s2.ink, 0.55 * v3)
		fn11(lg, v2, v4 * 0.75, v4 * 0.75 * a2.FLAT)

		if style ~= "fallen_halo" then
			fn22(lg, v2, v4, a2.FLAT, 3 - 2 * fn3((v1 - 0.1) / 0.5), v3, s2.ink, s2.crimson, 1 - fn3((v1 - 0.05) / 0.2))
		end

		if v1 > 0.06 then
			fn22(lg, v2, fn29(a2, v1 - 0.06) * 0.62, a2.FLAT, 2, v3 * 0.9, s2.deep, s2.crimson, nil)
		end

		M.crown(lg, fn8(v2.ox, v2.oy - 4 * a2.px, a2.px), v1, 7, a2.R * 0.4, a2.seed)

		for i = 1, 8 do
			local v5 = (i - 0.5) / 8 * 2 * pi + a2.seed

			if sin(v5) < 0 then
				local v6 = fn8(v2.ox + cos(v5) * v4 * a2.px, v2.oy + sin(v5) * v4 * a2.FLAT * a2.px - fn4(v1 / 0.6) * 5, a2.px)

				fn25(lg, v6, 0, 0, 2.5 * (1 - fn3((v1 - 0.1) / 0.7)), 0.9, s2.grey, s2.pale)
			end
		end

		fn27(lg, v2, v1, 8, a2.R * 0.65, 22, 1.5, a2.seed + 23, 1, -1)

		return
	end

	local v7 = fn3(v1 / 0.08) * (1 - fn3((v1 - 0.08) / 0.32))

	fn13(lg, v2.ox, v2.oy - 6, 34, 20, s2.crimson, 0.35 * v7)
	fn13(lg, v2.ox, v2.oy - 6, 16, 10, s2.pale, min(s1, 0.5 * v7), true)

	local v8 = fn29(a2, v1)

	for j = 1, 8 do
		local v9 = (j - 0.5) / 8 * 2 * pi + a2.seed

		if sin(v9) >= 0 then
			local v10 = fn8(v2.ox + cos(v9) * v8 * a2.px, v2.oy + sin(v9) * v8 * a2.FLAT * a2.px - fn4(v1 / 0.6) * 5, a2.px)

			fn25(lg, v10, 0, 0, 2.5 * (1 - fn3((v1 - 0.1) / 0.7)), 0.9, s2.grey, s2.pale)
		end
	end

	for k = 1, 7 do
		local v11 = (fn5(k * 2.3 + a2.seed) - 0.5) * 2
		local v12 = fn2(v1 / 0.7)
		local sinA = v11 * (10 + 14 * fn5(k * 4.4)) * v12
		local sinA2 = -(14 + 10 * fn5(k * 6.1)) * v12 + 30 * v12 * v12
		local v13 = 1 - fn3((v12 - 0.7) / 0.3)

		fn6(s2.ink, v13)
		fn9(lg, v2, sinA, sinA2)
		fn9(lg, v2, sinA + 1, sinA2)
		fn6(s2.grey, v13)
		fn9(lg, v2, sinA, sinA2 - 1)
	end

	fn27(lg, v2, v1, 8, a2.R * 0.65, 22, 1.5, a2.seed + 23, 1, 1)
end

local function fn37(lg, a1, a2, a3)
	local v1 = {}

	for i, item in ipairs(a1.hits or {}) do
		v1[item.target] = item
	end

	for j, echoe in ipairs(a1.echoes or {}) do
		local v2 = a2.t - echoe.at
		local src = v1[echoe.src]

		if v2 > -a2.U.ECHO_DELAY and v2 < 1.2 then
			local v3 = fn8(echoe.x, echoe.y, a2.px)

			if not a3 then
				if v2 >= 0 then
					local v4 = v2 / a2.ET
					local v5 = 1 - fn3((v2 - a2.ET * 0.7) / 0.45)

					fn22(lg, v3, a2.ER * fn4(v4), a2.FLAT, 2.5 - 1.5 * v4, v5, s2.ink, s2.crimson, 1 - fn3(v2 / 0.12))

					for k = 1, 4 do
						local v6 = (k - 0.25) / 4 * 2 * pi + j
						local v7 = fn8(echoe.x + cos(v6) * 10 * fn4(v2 / 0.5) * a2.px, echoe.cy + sin(v6) * 6 * fn4(v2 / 0.5) * a2.px - v2 * 10, a2.px)

						fn25(lg, v7, 0, 0, 2.5 * (1 - fn3((v2 - 0.1) / 0.55)), 0.85, s2.ink, s2.shade)
					end
				end
			elseif src and src.pose then
				local v8 = v2 < 0 and fn3((v2 + a2.U.ECHO_DELAY) / 0.1) or 1 - fn3((v2 - 0.05) / 0.3)

				if v8 > 0.02 then
					fn21(lg, src.pose, v2 < 0.1 and s2.crimson or s2.deep, v8)
				end
			end
		end
	end

	if not a3 then
		return
	end

	for i2, echoHit in ipairs(a1.echoHits or {}) do
		local v9 = a2.t - echoHit.at
		local target = v1[echoHit.target]

		if target and target.pose and v9 >= 0 and v9 < 0.22 then
			fn21(lg, target.pose, s2.crimson, 1 - fn3((v9 - 0.04) / 0.18))
		end
	end
end

local s6 = {}
local s7 = {}

local function fn38(a1, a2, a3)
	a1 = floor(a1 + 0.5)

	local v1 = a1 .. ":" .. a2 .. ":" .. a3
	local v2 = s7[v1]

	if v2 then
		return v2
	end

	local list = {}
	local v3 = max(0.5, a1 * a2)

	for i = -floor(v3 + 0.5), floor(v3 + 0.5) do
		for j = -a1, a1 do
			local v4 = sqrt((j / (a1 + 0.5))^2 + (i / (v3 + 0.5))^2)

			if v4 <= 1 then
				local v5 = floor((1 - v4) * (a1 + 0.5))

				if v5 < a3 then
					local angle = math.atan2(j / (a1 + 0.5), -i / (v3 + 0.5)) / (2 * pi)

					list[#list + 1] = {
						i = j,
						j = i,
						k = v5,
						u = angle < 0 and angle + 1 or angle
					}
				end
			end
		end
	end

	s7[v1] = list

	return list
end

local function fn39(a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11)
	local v1 = a5 - a3
	local v2 = a6 - a4
	local dist = sqrt(v1 * v1 + v2 * v2)

	if dist < 0.5 or a11 <= 0.02 then
		return
	end

	local v3 = v1 / dist
	local v4 = v2 / dist
	local v5 = -v4
	local v6 = v3
	local total = 0

	while total <= dist do
		local v7 = a7 * (1 - total / dist)
		local v8 = a3 + v3 * total
		local v9 = a4 + v4 * total

		fn6(total > dist - 1.5 and a10 or a8, a11)

		for i = -floor(v7 + 0.5), floor(v7 + 0.5) do
			fn9(a1, a2, v8 + v5 * i, v9 + v6 * i)
		end

		if v7 >= 0.5 then
			fn6(a9, a11)
			fn9(a1, a2, v8 - v5 * (floor(v7 + 0.5) + 1), v9 - v6 * (floor(v7 + 0.5) + 1))
		end

		total = total + 0.6
	end
end

local function fn40(a1, a2, a3, a4, a5, a6)
	if a3 < 0 or a3 > 0.55 then
		return
	end

	local v1 = fn4(a3 / 0.12)
	local v2 = fn3((a3 - 0.12) / 0.4)

	for i = 1, a4 do
		local v3 = -pi / 2 + (i - (a4 + 1) * 0.5) * (2.4 / a4) + (fn5(i * 2.9 + a6) - 0.5) * 0.2
		local v4 = a5 * (0.7 + 0.5 * fn5(i * 1.7 + a6))
		local v5 = v4 * v2
		local v6 = v4 * v1

		if v6 > v5 + 0.5 then
			fn39(a1, a2, cos(v3) * v5, sin(v3) * v5, cos(v3) * v6, sin(v3) * v6, 1.2 * (1 - v2), s2.ink, s2.crimson, s2.pale, 1)
		end
	end
end

M.crown = fn40

local function fn41(a1, a2, a3, a4, a5, a6, a7)
	if a3 < 3 or a5 <= 0.02 or a4 <= 0 then
		return
	end

	local v1 = a6 * 0.05

	for i, item in ipairs(fn38(a3, 1, 4)) do
		local v2 = (item.u - v1) % 1
		local v3 = v2 > 0.31 and v2 < 0.345 or v2 > 0.81 and v2 < 0.835

		if a4 >= item.u and not v3 then
			fn6(item.k == 0 and s2.ink or item.k == 3 and s2.ink or item.k == 2 and s2.deep or s2.crimson, a5)
			fn9(a1, a2, item.i, item.j)
		end
	end

	for j = 1, 8 do
		local v4 = ((j - 0.5) / 8 + v1) % 1

		if v4 <= a4 then
			local v5 = v4 * 2 * pi
			local sinA = math.sin(v5)
			local v6 = -math.cos(v5)
			local v7 = j % 2 == 0 and 5 or 3

			fn39(a1, a2, sinA * (a3 + 0.5), v6 * (a3 + 0.5), sinA * (a3 + 0.5 + v7), v6 * (a3 + 0.5 + v7), 1.4, s2.ink, s2.crimson, s2.crimson, a5)
		end
	end

	if a4 < 1 then
		local v8 = a4 * 2 * pi
		local sinA2 = math.sin(v8) * (a3 - 1.5)
		local sinA3 = -math.cos(v8) * (a3 - 1.5)

		fn6(s2.pale, a5)
		fn9(a1, a2, sinA2, sinA3)
		fn9(a1, a2, sinA2 + 1, sinA3)
		fn9(a1, a2, sinA2, sinA3 + 1)
		fn6(s2.white, min(1, a5))
		fn9(a1, a2, sinA2, sinA3)
	end
end

function s6.fallen_halo(a1, a2, a3, a4)
	local v1 = a3.air * a3.pre

	if not a4 and v1 > 0.02 then
		local v2 = a3.cast < a3.T.air and 0.12 * a3.air or 0.12 + 0.88 * a3.charge
		local v3 = (18 + 4 * a3.charge) * (1 - 0.45 * a3.dive)
		local v4 = fn8(a3.x, a3.mid - 2 * a3.px, a3.px)

		fn13(a1, v4.ox, v4.oy, v3 * a3.px * 1.25, v3 * a3.px * 1.25, s2.crimson, 0.22 * v1 * a3.charge)
		fn41(a1, v4, v3, v2, v1, a3.t, a3.seed)
	end

	if a3.s and not a4 then
		local v5 = a3.s
		local v6 = fn8(a2.ix or a3.x, a2.iy or a3.ground, a3.px)
		local v7 = 1 - fn3((v5 - 0.45) / 0.6)
		local v8 = fn29(a3, v5)
		local v9 = max(2, floor(4 - 2 * fn3((v5 - 0.15) / 0.5) + 0.5))

		for i, item in ipairs(fn38(v8, a3.FLAT, v9)) do
			local v10 = (item.u - a3.t * 0.05) % 1

			if (not (v10 > 0.31) or not (v10 < 0.345)) and (not (v10 > 0.81) or not (v10 < 0.835)) then
				fn6(item.k == 0 and s2.ink or item.k == 1 and s2.crimson or item.k == v9 - 1 and s2.ink or s2.deep, v7)
				fn9(a1, v6, item.i, item.j)
			end
		end

		if v5 < 0.2 then
			fn6(s2.white, s1 * (1 - v5 / 0.2))
			fn11(a1, v6, v8 - 1, (v8 - 1) * a3.FLAT, 1)
		end

		for j = 1, 16 do
			local v11 = (j - 0.5) / 16 * 2 * pi + a3.seed
			local v12 = 0.03 + (1 - abs(cos(v11))) * 0.04
			local v13 = fn3((v5 - v12) / 0.08) * (1 - fn3((v5 - v12 - 0.4) / 0.3))

			fn23(a1, v6, cos(v11) * (v8 + 1), sin(v11) * (v8 + 1) * a3.FLAT, (3 + 4 * fn5(j * 3.1)) * v13, 1, v7)
		end
	end
end

local function fn42(a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11)
	for i = 1, a6 do
		local v1 = (i - 0.5) / a6 * 2 * pi + a10
		local sinA = sin(v1)

		if sinA >= 0 == a11 then
			local v2 = (1 - abs(cos(v1))) * 0.05
			local v3 = fn3((a4 - v2) / 0.08) * (1 - fn3((a4 - v2 - 0.5) / 0.35))

			fn23(a1, a2, cos(v1) * a5, sinA * a5 * a3.FLAT, (a7 + a8 * fn5(i * 3.7 + a10)) * v3, a9, 1)
		end
	end
end

function s6.abyss_spikes(a1, a2, a3, a4)
	local v1 = a3.charge * a3.pre

	if not a4 and v1 > 0.02 then
		local v2 = fn8(a3.lx, a3.ly, a3.px)
		local v3 = a3.R * 0.62 * fn4(a3.charge)

		fn6(s2.ink, 0.92 * v1)
		fn11(a1, v2, v3, v3 * a3.FLAT)
		fn6(s2.deep, v1)
		fn11(a1, v2, v3, v3 * a3.FLAT, 1)
		fn6(s2.crimson, v1)
		fn11(a1, v2, v3 + 1, (v3 + 1) * a3.FLAT, 1)

		for i = 1, 12 do
			if i / 12 <= a3.charge then
				local v4 = (i - 0.5) / 12 * 2 * pi + a3.t * 0.3
				local cosA = cos(v4) * (v3 + 3)
				local sinA = sin(v4) * (v3 + 3) * a3.FLAT

				fn6(i % 3 == 0 and s2.pale or s2.crimson, v1)
				fn9(a1, v2, cosA, sinA)
				fn9(a1, v2, cosA + 1, sinA)
			end
		end

		for j = 1, 8 do
			local v5 = (j - 0.5) / 8 * 2 * pi + a3.seed

			fn23(a1, v2, cos(v5) * v3 * 0.7, sin(v5) * v3 * 0.7 * a3.FLAT, (2 + 5 * a3.charge) * (0.6 + 0.4 * fn5(j)), 1, v1)
		end
	end

	if a3.s then
		local v6 = a3.s
		local v7 = fn8(a2.ix or a3.x, a2.iy or a3.ground, a3.px)

		fn42(a1, v7, a3, v6, fn29(a3, v6) * 0.9, 12, 9, 9, 2, a3.seed, a4)
		fn42(a1, v7, a3, v6 - 0.04, 10, 6, 14, 10, 2, a3.seed + 1.3, a4)

		for k, echoe in ipairs(a2.echoes or {}) do
			local v8 = a3.t - echoe.at

			if v8 >= 0 and v8 < 1 then
				fn42(a1, fn8(echoe.x, echoe.y, a3.px), a3, v8, a3.ER * fn4(v8 / a3.ET) * 0.7, 5, 5, 4, 1, a3.seed + k * 3, a4)
			end
		end
	end
end

function s6.crimson_hellfire(a1, a2, a3, a4)
	local v1 = a3.air * a3.pre
	local pose = a3.pose
	local v2 = fn14(pose)

	if v1 > 0.02 and v2 and a3.dive < 0.6 then
		local v3 = v1 * (1 - a3.dive / 0.6)
		local v4 = {}

		for i, cell in ipairs(v2.cells) do
			if cell.edge and not v4[cell.c] then
				v4[cell.c] = true

				local v5, v6 = fn16(pose, cell.c, cell.r)
				local v7 = cell.c % 4 == 1

				if cell.c % 2 == 1 and v7 ~= a4 then
					local v8 = (4 + 8 * a3.charge) * (0.5 + 0.5 * sin(a3.t * 2.2 + cell.c * 0.7)) * (v7 and 1.3 or 1)

					fn24(a1, fn8(v5, v6, a3.px), 0, 0, v8 * min(1, a3.air * 1.5), v7 and 2 or 1.3, v3, a3.t, cell.c)
				end
			end
		end

		if a4 then
			for j = 1, 8 do
				local v9 = (a3.t * 0.7 + fn5(j * 2.7)) % 1
				local v10 = fn8(a3.x + (fn5(j * 4.1) - 0.5) * 44 + sin(a3.t * 2 + j) * 3, a3.mid - v9 * 56, a3.px)

				fn6(v9 < 0.5 and s2.crimson or s2.deep, v3 * sin(v9 * pi))
				fn9(a1, v10, 0, 0)
			end
		end
	end

	if not a4 and a3.dive > 0 and (not a3.s or not (a3.s > 0.2)) then
		local v11 = fn8(a3.x, a3.mid, a3.px)
		local v12 = a3.s and 1 - fn3(a3.s / 0.2) or 1

		for k = -1, 1 do
			fn24(a1, v11, k * 4, -4, (18 + 10 * (1 - abs(k))) * (0.6 + 0.4 * a3.dive), 3 - abs(k), v12, a3.t * 2, k)
		end
	end

	if a3.s then
		local v13 = a3.s
		local v14 = fn8(a2.ix or a3.x, a2.iy or a3.ground, a3.px)
		local v15 = fn29(a3, v13) * 0.9

		for i2 = 1, 14 do
			local v16 = (i2 - 0.5) / 14 * 2 * pi + a3.seed
			local sinA = sin(v16)

			if sinA >= 0 == a4 then
				local v17 = (1 - abs(cos(v16))) * 0.05
				local v18 = fn3((v13 - v17) / 0.08) * (1 - fn3((v13 - v17 - 0.5) / 0.45))

				fn24(a1, v14, cos(v16) * v15, sinA * v15 * a3.FLAT, (7 + 7 * fn5(i2 * 3.1)) * v18, 2, 1, a3.t, i2)
			end
		end

		if not a4 then
			local v19 = fn3(v13 / 0.06) * (1 - fn3((v13 - 0.3) / 0.5))

			fn24(a1, v14, 0, 0, 34 * v19, 6, 1, a3.t, 5)

			for i3, echoe in ipairs(a2.echoes or {}) do
				local v20 = a3.t - echoe.at

				if v20 >= 0 and v20 < 0.9 then
					local v21 = fn3(v20 / 0.06) * (1 - fn3((v20 - 0.2) / 0.5))

					fn24(a1, fn8(echoe.x, echoe.y, a3.px), 0, 0, 24 * v21, 3.5, 1, a3.t, i3 * 2)
				end
			end
		end
	end
end

local function fn43()
	return {
		at = {},
		list = {},
		mark = {}
	}
end

local function fn44(a1, a2, a3, a4)
	a2, a3 = floor(a2 + 0.5), floor(a3 + 0.5)

	local v1 = a2 * 4096 + a3

	if not a1.at[v1] then
		a1.at[v1] = true
		a1.list[#a1.list + 1] = {
			a2,
			a3
		}
	end

	if a4 then
		a1.mark[v1] = a4
	end
end

local s8 = {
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
}

local function fn45(a1, a2, a3, a4, a5, a6, a7)
	if a6 <= 0.02 then
		return
	end

	fn6(a4, a6)

	local seen = {}

	for i, item in ipairs(a3.list) do
		for j, item2 in ipairs(s8) do
			local sinA = item[1] + item2[1]
			local sinA2 = item[2] + item2[2]
			local v1 = sinA * 4096 + sinA2

			if not a3.at[v1] and not seen[v1] then
				seen[v1] = true

				fn9(a1, a2, sinA, sinA2)
			end
		end
	end

	for k, item3 in ipairs(a3.list) do
		local mark = a3.mark[item3[1] * 4096 + item3[2]]

		fn6(mark and a7[mark] or a5, a6)
		fn9(a1, a2, item3[1], item3[2])
	end
end

local function fn46(a1, a2, a3, a4, a5, a6, a7)
	local v1 = a4 - a2
	local v2 = a5 - a3
	local dist = sqrt(v1 * v1 + v2 * v2)

	if dist < 0.5 then
		return
	end

	local v3 = v1 / dist
	local v4 = v2 / dist
	local total = 0

	while total <= dist do
		local v5 = a6 * (1 - total / dist)^0.9
		local v6 = a2 + v3 * total
		local v7 = a3 + v4 * total
		local v8 = -v5

		while v8 <= v5 do
			fn44(a1, v6 - v4 * v8, v7 + v3 * v8)

			v8 = v8 + 0.5
		end

		if a7 and v5 > 0.9 and total > 0.8 then
			fn44(a1, v6, v7, a7)
		end

		total = total + 0.5
	end
end

local function fn47(a1, a2, a3, a4, a5)
	local v1 = a2 * 13 * a3 * (1 - 0.5 * a4)
	local v2 = -11 * a3 - 10 * a4 + a5
	local v3 = a2 * 25 * a3 * (1 - 0.7 * a4)
	local v4 = -5 * a3 - 24 * a4 + a5 * 1.5

	for i = 9, 1, -1 do
		local v5 = i / 9
		local v6 = v5 < 0.5 and v1 * v5 * 2 or v1 + (v3 - v1) * (v5 - 0.5) * 2
		local v7 = v5 < 0.5 and v2 * v5 * 2 or v2 + (v4 - v2) * (v5 - 0.5) * 2
		local v8 = (7 + 12 * v5 * v5) * a3 * (1 - 0.4 * a4)
		local v9 = pi / 2 - a2 * (0.1 + 0.95 * v5) * (1 - 0.6 * a4) + a2 * 0.4 * a4

		fn46(a1, v6, v7, v6 + cos(v9) * v8, v7 + sin(v9) * v8, 1.7, "shaft")
	end

	fn46(a1, 0, 0, v1, v2, 2.4, "arm")
	fn46(a1, v1, v2, v3, v4, 1.8, "arm")
end

local s9 = {
	shaft = s2.shade,
	arm = s2.smoke
}

local function fn48(a1, a2, a3, a4, a5, a6, a7, a8)
	local v1 = -a5
	local v2 = a4
	local total = 0

	while total <= a6 do
		local v3 = total / a6
		local v4 = a7 * (1 - v3)^0.7
		local v5 = -v4

		while v5 <= v4 do
			local v6 = floor(a2 + a4 * total + v1 * v5 + 0.5)
			local v7 = floor(a3 + a5 * total + v2 * v5 + 0.5)
			local v8 = v6 * 4096 + v7
			local v9 = a8 * (1 - v3) * (1 - abs(v5) / max(0.5, v4) * 0.85)

			if not a1.at[v8] then
				a1.at[v8] = v9
				a1.list[#a1.list + 1] = {
					v6,
					v7
				}
			elseif v9 > a1.at[v8] then
				a1.at[v8] = v9
			end

			v5 = v5 + 0.5
		end

		total = total + 0.5
	end
end

local s10 = {
	{
		0.7,
		s2.white
	},
	{
		0.5,
		s2.pale
	},
	{
		0.34,
		s2.rose
	},
	{
		0.16,
		s2.crimson
	},
	{
		-1,
		s2.deep
	}
}

local function fn49(a1, a2, a3, a4)
	if a4 <= 0.02 then
		return
	end

	for i, item in ipairs(a3.list) do
		local at = a3.at[item[1] * 4096 + item[2]]

		for j, item2 in ipairs(s10) do
			if at > item2[1] then
				fn6(item2[2], item2[2] == s2.white and min(s1 + 0.3, a4) or a4)
				fn9(a1, a2, item[1], item[2])

				break
			end
		end
	end
end

local function fn50(a1, a2, a3, a4, a5, a6, a7, a8, a9)
	if a7 <= 0.02 or a5 < 1 then
		return
	end

	local v1 = {
		at = {},
		list = {}
	}

	fn48(v1, 0, 0, a3, a4, a5, a6, 1)

	for i = 1, 5 do
		local v2 = 0.08 + 0.14 * i
		local v3 = i % 2 == 0 and 1 or -1
		local angle = math.atan2(a4, a3) + v3 * (0.28 + 0.12 * sin(a8 * 3 + i * 1.7 + a9))
		local v4 = a3 * a5 * v2 - a4 * v3 * a6 * 0.5 * (1 - v2)
		local v5 = a4 * a5 * v2 + a3 * v3 * a6 * 0.5 * (1 - v2)

		fn48(v1, v4, v5, cos(angle), sin(angle), a5 * (0.45 - 0.05 * i) * (0.85 + 0.15 * sin(a8 * 4 + i)), a6 * 0.55 * (1 - v2), 0.8 * (1 - v2))
	end

	fn49(a1, a2, v1, a7)
end

local function fn51(a1, a2, a3, a4, a5, a6)
	if a6 <= 0.02 then
		return
	end

	local angle = math.atan2(a4, a3)

	for i = -5, 5 do
		local v1 = angle + i * 0.19

		for j = 0, 1 do
			fn6(j == 0 and abs(i) <= 1 and s2.pale or (j == 0 or abs(i) <= 1) and s2.rose or s2.crimson, a6)
			fn9(a1, a2, cos(v1) * (a5 + j - abs(i) * 0.35), sin(v1) * (a5 + j - abs(i) * 0.35))
		end
	end
end

local function fn52(a1, a2)
	local v1 = a2.T

	if a2.cast >= v1.rise and a2.cast < v1.air + 0.18 then
		local v2 = fn2((a2.cast - v1.rise) / (v1.air - v1.rise))
		local v3 = (a2.lx - (a1.ox or a2.x)) / a2.px
		local v4 = -(a1.heightCells or a2.U.HEIGHT)
		local dist = sqrt(v3 * v3 + v4 * v4)
		local v5 = fn3((a2.cast - v1.rise) / 0.04) * (1 - fn3((a2.cast - v1.air) / 0.18))

		return v3 / dist, v4 / dist, 1 - v2 * 0.7, v5
	end

	if a2.dive > 0 then
		return 0, 1, 0.4 + 0.6 * a2.dive, a2.s and 1 - fn3(a2.s / 0.15) or fn3(a2.dive / 0.3)
	end
end

function s6.shadow_wings(a1, a2, a3, a4)
	local v1, v2, v3, v4 = fn52(a2, a3)
	local v5 = a3.x
	local v6 = a3.mid - 2 * a3.px

	if a4 then
		fn19(a1, a3.pose, a3.air * a3.pre * 0.7, a3.t, {
			s2.ink,
			s2.deep,
			s2.crimson
		}, 0)

		if v4 and v4 > 0.02 then
			local v7 = fn8(v5, v6, a3.px)

			fn51(a1, v7, v1, v2, 13, v4)

			for i = 1, 4 do
				local v8 = (i <= 2 and -1 or 1) * (9 + 3 * (i % 2))
				local v9 = floor(8 + 10 * v3 + 4 * fn5(i * 3.1))
				local v10 = -v2 * v8 - v1 * (2 + 3 * fn5(i))
				local v11 = v1 * v8 - v2 * (2 + 3 * fn5(i))

				for j = 0, v9 - 1 do
					fn6(j < 2 and s2.pale or j < v9 * 0.5 and s2.crimson or s2.deep, v4 * (1 - j / v9))
					fn9(a1, v7, v10 - v1 * j, v11 - v2 * j)
				end
			end
		end

		if a3.s then
			fn27(a1, fn8(a2.ix or a3.x, (a2.iy or a3.ground) - 16, a3.px), a3.s - 0.02, 10, a3.R * 0.6, 24, 1.6, a3.seed + 41, 1, 1)
		end

		return
	end

	if v4 and v4 > 0.02 then
		fn50(a1, fn8(v5 + v1 * 8 * a3.px, v6 + v2 * 8 * a3.px, a3.px), -v1, -v2, 22 + 40 * v3, 9, v4, a3.t, a3.seed)
	end

	local v12 = a3.air * a3.pre * (1 - fn3(a3.dive / 0.5))

	if v12 > 0.02 and not a3.s then
		local v13 = fn3((a3.cast - a3.T.rise - 0.1) / 0.3)
		local v14 = max(a3.dive, 1 - fn3((a3.cast - a3.T.air + 0.05) / 0.2))
		local v15 = fn8(a3.x - a3.face * 2 * a3.px, a3.mid - 6 * a3.px, a3.px)
		local v16 = fn43()
		local v17 = floor(sin(a3.t * 2) * 1.2 + 0.5)

		for k = -1, 1, 2 do
			fn47(v16, k, (0.35 + 0.65 * v13) * (0.85 + 0.15 * a3.charge), v14, v17)
		end

		fn45(a1, v15, v16, s2.crimson, s2.ink, v12, s9)
		fn27(a1, v15, (a3.cast - a3.T.air) % 1.2, 4, 30, -8, 1.2, a3.seed + floor((a3.cast - a3.T.air) / 1.2) * 7, 0.9 * a3.charge * (1 - a3.dive), -1)
	end

	if a3.s then
		fn27(a1, fn8(a2.ix or a3.x, (a2.iy or a3.ground) - 16, a3.px), a3.s - 0.02, 10, a3.R * 0.6, 24, 1.6, a3.seed + 41, 1, -1)
	end
end

local s11 = {
	shaft = s2.deep,
	arm = s2.smoke
}

local function fn53(a1, a2, a3, a4, a5, a6, a7, a8, a9)
	local v1 = 1 - a7
	local v2 = a8 + a2 * 13 * a3 * (1 - 0.5 * a4) * a6
	local v3 = a9 + ((-11 * v1 + 3 * a7) * a3 - 10 * a4) * a6 + a5
	local v4 = a8 + a2 * 25 * a3 * (1 - 0.7 * a4) * a6
	local v5 = a9 + ((-5 * v1 + 8 * a7) * a3 - 24 * a4) * a6 + a5 * 1.5

	for i = 9, 1, -1 do
		local v6 = i / 9
		local v7 = v6 < 0.5 and a8 + (v2 - a8) * v6 * 2 or v2 + (v4 - v2) * (v6 - 0.5) * 2
		local v8 = v6 < 0.5 and a9 + (v3 - a9) * v6 * 2 or v3 + (v5 - v3) * (v6 - 0.5) * 2
		local v9 = (7 + 12 * v6 * v6) * a3 * (1 - 0.4 * a4) * a6 * (1 - 0.25 * a7)
		local v10 = pi / 2 - a2 * (0.1 + 0.95 * v6) * (1 - 0.6 * a4) * (1 - 0.45 * a7) + a2 * 0.4 * a4

		fn46(a1, v7, v8, v7 + cos(v10) * v9, v8 + sin(v10) * v9, 1.7 * a6^0.5, "shaft")
	end

	fn46(a1, a8, a9, v2, v3, 2.4 * a6^0.5, "arm")
	fn46(a1, v2, v3, v4, v5, 1.8 * a6^0.5, "arm")
end

local function fn54(a1, a2, a3, a4)
	if a3 < 1 or a4 <= 0.02 then
		return
	end

	local v1 = fn43()

	for i = -a3, a3 do
		local v2 = floor((1 - abs(i) / (a3 + 1))^2.2 * (a3 * 0.32) + 0.5)

		for j = -v2, v2 do
			local v3 = abs(i) + abs(j) <= 1 and "white" or abs(i) <= a3 * 0.3 and j == 0 and "pale" or nil

			fn44(v1, i, j, v3)
			fn44(v1, j, i, v3)
		end
	end

	fn45(a1, a2, v1, s2.ink, s2.crimson, a4, {
		white = s2.white,
		pale = s2.pale
	})
end

local function fn55(a1, a2, a3, a4, a5, a6, a7, a8)
	if a6 <= 0.02 then
		return
	end

	for i = 1, 7 do
		local v1 = (a7 * 1.6 + fn5(i * 2.3 + a8)) % 1
		local v2 = a5 * (0.25 + 0.7 * v1)
		local v3 = (fn5(i * 5.1 + a8) - 0.5) * 2 * (5 + 7 * v1)

		fn6(v1 < 0.4 and s2.pale or v1 < 0.75 and s2.rose or s2.crimson, a6 * (1 - v1))
		fn9(a1, a2, -a3 * v2 - a4 * v3, -a4 * v2 + a3 * v3)
	end
end

local function fn56(a1, a2, a3)
	local v1 = {}
	local v2 = {}

	for i, echoe in ipairs(a2.echoes or {}) do
		v1[echoe.src] = echoe
	end

	for j, item in ipairs(a2.hits or {}) do
		v2[item.target] = item
	end

	for k, echoHit in ipairs(a2.echoHits or {}) do
		local v3 = a3.t - echoHit.at
		local from = v1[echoHit.from]
		local target = v2[echoHit.target]

		if from and target and v3 >= -0.05 and v3 < 0.3 then
			local v4 = fn8(from.x, from.cy, a3.px)
			local v5 = (target.x - v4.ox) / a3.px
			local v6 = (target.cy - v4.oy) / a3.px
			local v7 = v5 * 0.5
			local v8 = v6 * 0.5 - 8 - 3 * fn5(k)
			local v9 = fn4((v3 + 0.05) / 0.12)
			local v10 = fn3((v3 - 0.08) / 0.2)
			local v11 = floor(sqrt(v5 * v5 + v6 * v6) * 1.4) + 4

			for i2 = 0, v11 do
				local v12 = i2 / v11

				if v10 <= v12 and v12 <= v9 then
					local sinA = (1 - v12)^2 * 0 + 2 * (1 - v12) * v12 * v7 + v12 * v12 * v5
					local sinA2 = (1 - v12)^2 * 0 + 2 * (1 - v12) * v12 * v8 + v12 * v12 * v6

					fn6(v9 - v12 < 0.06 and s2.pale or s2.crimson)
					fn9(a1, v4, sinA, sinA2)
				end
			end
		end
	end
end

local function fn57(a1, a2, a3, a4, fn, a5)
	local v1, v2, v3, v4 = fn52(a2, a3)
	local v5 = a3.x
	local v6 = a3.mid - 2 * a3.px

	if a4 then
		fn19(a1, a3.pose, a3.air * a3.pre * 0.8, a3.t, {
			s2.ink,
			s2.deep,
			s2.crimson
		}, 1, 3)

		if v4 and v4 > 0.02 then
			local v7 = fn8(v5, v6, a3.px)

			fn51(a1, v7, v1, v2, 15, v4)

			for i = 1, 6 do
				local v8 = (i % 2 == 0 and -1 or 1) * (10 + 2 * floor((i - 1) / 2) + fn5(i * 1.3) * 2)
				local v9 = floor(10 + 12 * v3 + 5 * fn5(i * 3.1))
				local v10 = -v2 * v8 - v1 * (2 + 4 * fn5(i))
				local v11 = v1 * v8 - v2 * (2 + 4 * fn5(i))

				for j = 0, v9 - 1 do
					fn6(j < 2 and s2.pale or j < v9 * 0.5 and s2.crimson or s2.deep, v4 * (1 - j / v9))
					fn9(a1, v7, v10 - v1 * j, v11 - v2 * j)
				end
			end
		end

		if a5 then
			local v12 = a3.air * a3.pre

			if v12 > 0.02 then
				local v13 = floor(3 + 7 * a3.charge * (1 - 0.4 * a3.dive) + 0.5)
				local v14 = a3.top - (6 + 2 * a3.charge) * a3.px

				fn13(a1, a3.x, v14, v13 * a3.px * 2, v13 * a3.px * 2, s2.crimson, 0.3 * v12 * a3.charge)
				fn54(a1, fn8(a3.x, v14, a3.px), v13, v12)
			end
		end

		if a3.s then
			fn27(a1, fn8(a2.ix or a3.x, (a2.iy or a3.ground) - 16, a3.px), a3.s - 0.02, 14, a3.R * 0.7, 30, 1.7, a3.seed + 41, 1, 1)

			if a5 and a3.s < 0.6 then
				local v15 = a3.s
				local v16 = fn3(v15 / 0.05) * (1 - fn3((v15 - 0.1) / 0.45))
				local v17 = fn8(a2.ix or a3.x, (a2.iy or a3.ground) - 2 * a3.px, a3.px)
				local v18 = a3.R * fn4(v15 / 0.2)

				for sinA = -floor(v18), floor(v18) do
					local v19 = 1 - abs(sinA) / (v18 + 1)

					fn6(abs(sinA) < v18 * 0.3 and s2.pale or s2.crimson, v16 * v19)
					fn9(a1, v17, sinA, 0)

					if abs(sinA) < v18 * 0.5 then
						fn6(s2.deep, v16 * v19)
						fn9(a1, v17, sinA, 1)
					end
				end

				for k = 1, floor(v18 * 0.7) do
					local v20 = 1 - k / (v18 * 0.7 + 1)

					fn6(k < 3 and s2.pale or s2.crimson, v16 * v20)
					fn9(a1, v17, 0, -k)
				end
			end
		end

		fn56(a1, a2, a3)

		return
	end

	if v4 and v4 > 0.02 then
		local v21 = 26 + 50 * v3
		local v22 = fn8(v5 + v1 * 8 * a3.px, v6 + v2 * 8 * a3.px, a3.px)

		fn50(a1, v22, -v1, -v2, v21, 11, v4, a3.t, a3.seed)
		fn55(a1, v22, v1, v2, v21, v4, a3.t, a3.seed)
	end

	local v23 = a3.air * a3.pre * (1 - fn3(a3.dive / 0.5))

	if v23 > 0.02 and not a3.s then
		local v24 = fn3((a3.cast - a3.T.rise - 0.1) / 0.3)
		local v25 = max(a3.dive, 1 - fn3((a3.cast - a3.T.air + 0.05) / 0.2))
		local v26 = fn8(a3.x - a3.face * 2 * a3.px, a3.mid - 6 * a3.px, a3.px)
		local v27 = fn43()
		local v28 = floor(sin(a3.t * 2) * 1.2 + 0.5)

		fn(v27, (0.35 + 0.65 * v24) * (0.85 + 0.15 * a3.charge), v25, v28)
		fn45(a1, v26, v27, s2.crimson, s2.ink, v23, s11)
		fn27(a1, v26, (a3.cast - a3.T.air) % 1.2, 6, 40, -8, 1.2, a3.seed + floor((a3.cast - a3.T.air) / 1.2) * 7, 0.9 * a3.charge * (1 - a3.dive), -1)
	end

	if a3.s then
		local v29 = a3.s

		if v29 > 0.1 then
			fn22(a1, fn8(a2.ix or a3.x, a2.iy or a3.ground, a3.px), a3.R * 0.85 * fn4((v29 - 0.1) / 0.25), a3.FLAT, 1, 1 - fn3((v29 - 0.3) / 0.4), s2.deep, s2.crimson, nil)
		end

		fn27(a1, fn8(a2.ix or a3.x, (a2.iy or a3.ground) - 16, a3.px), v29 - 0.02, 14, a3.R * 0.7, 30, 1.7, a3.seed + 41, 1, -1)
	end
end

function s6.doom_wings(a1, a2, a3, a4)
	fn57(a1, a2, a3, a4, function(a5, a6, a7, a8)
		for i = -1, 1, 2 do
			fn53(a5, i, a6 * 0.85, a7, a8, 0.8, 1, 0, 11)
			fn53(a5, i, a6, a7, a8, 1.2, 0, 0, 0)
		end
	end, false)
end

function s6.ruin_star(a1, a2, a3, a4)
	fn57(a1, a2, a3, a4, function(a5, a6, a7, a8)
		for i = -1, 1, 2 do
			fn53(a5, i, a6, a7, a8, 1.4, 0, 0, 0)
		end
	end, true)
end

M.LOOK = s6

local function fn58(a1)
	return a1.style and s6[a1.style] and a1.style or M.STYLE
end

local function fn59(lg, a1, a2, a3)
	if not a3 then
		fn30(a1, a2)
		fn32(lg, a1, a2, false)
		fn34(lg, a1, a2, false)
		fn35(lg, a1, a2, false)
		fn36(lg, a1, a2, false)
		fn37(lg, a1, a2, false)
		s6[fn58(a1)](lg, a1, a2, false)

		return
	end

	local v1 = fn58(a1)

	if v1 == "fallen_halo" or v1 == "abyss_spikes" or a2.cast < a2.T.rise then
		fn32(lg, a1, a2, true)
	end

	s6[fn58(a1)](lg, a1, a2, true)
	fn33(lg, a1, a2)
	fn34(lg, a1, a2, true)
	fn35(lg, a1, a2, true)
	fn36(lg, a1, a2, true)
	fn37(lg, a1, a2, true)
end

function M.drawGround(bf)
	for i, item in ipairs(bf and bf.vfx or {}) do
		if item.kind == "rupturing_descent" and not item.finished then
			local v1 = fn28(item)

			if v1 then
				local lg = love.graphics

				lg.push("all")
				lg.setShader()
				lg.setBlendMode("alpha")
				fn59(lg, item, v1, false)
				lg.pop()
			end
		end
	end
end

function M.draw(self)
	if not self or self.finished then
		return
	end

	local v1 = fn28(self)

	if not v1 then
		return
	end

	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha")
	fn59(lg, self, v1, true)
	lg.pop()
end

return M
