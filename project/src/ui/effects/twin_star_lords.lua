-- Submodule: src.ui.effects.twin_star_lords

local twin_star_barrier = require("src.ui.effects.twin_star_barrier")

local M = {}
local floor = math.floor
local max = math.max
local min = math.min
local sin = math.sin
local cos = math.cos
local pi = math.pi
local abs = math.abs
local sqrt = math.sqrt
local atan2 = math.atan2

local function fn1(a1)
	return {
		(tonumber(a1:sub(1, 2), 16) + 0.25) / 255,
		(tonumber(a1:sub(3, 4), 16) + 0.25) / 255,
		(tonumber(a1:sub(5, 6), 16) + 0.25) / 255
	}
end

local s1 = {
	gold = fn1("F8E93D"),
	ochre = fn1("B39524"),
	cream = fn1("FFF688"),
	blue = fn1("52A6E7"),
	navy = fn1("2754A0"),
	pale = fn1("90D5F6"),
	pink = fn1("F5C3FF"),
	blush = fn1("FDF1FF"),
	white = {
		1,
		1,
		1
	},
	purple = fn1("8034CD"),
	wine = fn1("9B3D45"),
	lilac = fn1("C68DF7"),
	rose = fn1("F2A9D2"),
	neon = {
		0.05,
		0.88,
		1
	},
	ndeep = {
		0.04,
		0.48,
		0.85
	},
	npurple = {
		0.65,
		0.22,
		0.98
	}
}

M.P = s1
M.STYLES = {
	"crescent_bulwark",
	"twin_orbit",
	"star_rampart",
	"twin_bond",
	"plain"
}
M.STYLE = "twin_orbit"

function M.hides(a1)
	return (a1 or M.STYLE) ~= "plain"
end

local function fn2(unit)
	return unit and unit._twinLook or M.STYLE
end

M.lookOf = fn2

function M.isLord(unit)
	if not unit then
		return false
	end

	local kind = unit.kind
	local skin = unit.skin

	return unit._twinStarHealth ~= nil or kind == "Twin Star Lords" or kind == "쌍성 군주" or kind == "쌍성 군주 (Twin Star Lords)" or skin == "Twin Star Lords 2" or skin == "쌍성 군주 (Twin Star Lords)"
end

function twin_star_barrier.replaced(unit)
	return M.hides(fn2(unit))
end

local s2 = 6
local s3 = 0.36
local s4 = 3
local s5 = 0.18
local s6 = s3 + s4
local s7 = s6 + s5
local s8 = 0.9

local function fn3(a1)
	a1 = max(0, min(1, a1))

	return a1 * a1 * (3 - 2 * a1)
end

local function fn4(a1)
	local sinA = sin(a1 * 12.9898 + 3.719) * 43758.5453

	return sinA - floor(sinA)
end

local function fn5(cx, a1)
	return floor((tonumber(cx) or 0) / a1 + 0.5) * a1
end

local function fn6(unit)
	local twinStarHealth = unit and unit._twinStarHealth

	if not twinStarHealth or not twinStarHealth.members or twinStarHealth.dead then
		return nil
	end

	local members = #twinStarHealth.members
	local v1

	for i, member in ipairs(twinStarHealth.members) do
		if member == unit then
			v1 = i
		end
	end

	if not v1 then
		return nil
	end

	local barrierClock = tonumber(twinStarHealth.barrierClock) or 0
	local v2 = floor((barrierClock + 1e-06) / s2)
	local v3

	if v1 <= v2 then
		v3 = barrierClock - (v2 - (v2 - v1) % members) * s2
	end

	return {
		since = v3,
		clock = barrierClock,
		idx = v1,
		pool = twinStarHealth,
		n = members
	}
end

local function fn7(twinStarHealth)
	local members = #twinStarHealth.members
	local barrierClock = tonumber(twinStarHealth.barrierClock) or 0
	local v1 = floor((barrierClock + 1e-06) / s2)

	if v1 < 1 then
		return {
			holder = 1,
			mode = "standby",
			a = fn3(barrierClock / 1.2),
			wake = fn3(barrierClock - (s2 - 1)),
			clock = barrierClock
		}
	end

	local v2 = barrierClock - v1 * s2
	local v3 = (v1 - 1) % members + 1
	local v4 = v1 % members + 1

	if v2 < s7 then
		return {
			mode = "orbit",
			holder = v3,
			since = v2,
			clock = barrierClock
		}
	end

	if v2 < s7 + s8 then
		return {
			mode = "fly",
			from = v3,
			to = v4,
			u = (v2 - s7) / s8,
			clock = barrierClock
		}
	end

	return {
		a = 1,
		mode = "standby",
		holder = v4,
		wake = fn3(v2 - (s2 - 1)),
		clock = barrierClock
	}
end

M.turnOf, M.starsOf = fn6, fn7

local function fn8(since)
	if not since or since >= s7 + 0.3 then
		return 0
	end

	if since < s6 then
		return fn3(since / s3)
	end

	return 1 - fn3((since - s6) / 0.3)
end

local function fn9(unit, a1, a2, a3, a4, a5, a6, a7)
	if not unit or not a1 then
		return nil
	end

	a4, a5, a6, a7 = a4 or 1, a5 or 1, a6 or 0, a7 or 0

	local qx, qy, qw, qh = a1:getViewport()
	local v1 = abs(a4)
	local v2 = abs(a5)
	local v3 = {
		cx = a2 + (qw * 0.5 - a6) * a4,
		cy = a3 + (qh * 0.5 - a7) * a5,
		gx = a2 + (24 - a6) * a4,
		gy = a3 + (18 - a7) * a5,
		rx = 7 * v1,
		ry = 12.5 * v2,
		front = a4 < 0 and -1 or 1,
		foot = a3 + (31 - a7) * a5,
		p = max(1, floor(v1 + 0.5))
	}

	v3.bx, v3.by = v3.gx, v3.gy + v3.p * 0.5
	unit._twinGeom = v3

	return v3
end

M.place = fn9

local s9 = 0.48

local function fn10(unit)
	local twinStarBarrierSparks = unit._twinStarBarrierSparks
	local list = {}

	if not twinStarBarrierSparks then
		return list
	end

	for i, twinStarBarrierSpark in ipairs(twinStarBarrierSparks) do
		local v1 = twinStarBarrierSparks[i - 1]
		local v2 = v1 and (tonumber(v1.t) or 0) - (tonumber(twinStarBarrierSpark.t) or 0) or 1

		list[#list + 1] = {
			v = min(1, (tonumber(twinStarBarrierSpark.t) or 0) / s9),
			t = tonumber(twinStarBarrierSpark.t) or 0,
			seed = tonumber(twinStarBarrierSpark.seed) or i,
			calm = v2 >= 0.3333333333333333 and 1 or max(0.25, v2 * 3)
		}
	end

	return list
end

local function fn11(twinGeom, a1)
	local v1 = fn4(a1 * 1.7)

	return twinGeom.bx + twinGeom.front * twinGeom.rx * 0.8, twinGeom.by - twinGeom.ry * (0.35 - 0.6 * v1)
end

local function fn12(lg, cx, a1, cx2, cx3, a2, a3, a4)
	if a4 <= 0.01 then
		return
	end

	cx2, cx3 = max(a2, fn5(cx2, a2)), max(a2, fn5(cx3, a2))

	lg.setColor(a3[1], a3[2], a3[3], min(1, a4))
	lg.rectangle("fill", fn5(cx - cx2 * 0.5, a2), fn5(a1 - cx3 * 0.5, a2), cx2, cx3)
end

local function fn13(lg, cx, cx2, a1, a2, a3, a4)
	if a4 <= 0.01 or a1 < 1 then
		return
	end

	local v1 = (a1 * 2 + 1) * a2

	lg.setColor(a3[1], a3[2], a3[3], min(1, a4))
	lg.rectangle("fill", fn5(cx, a2) - a1 * a2, fn5(cx2, a2), v1, a2)
	lg.rectangle("fill", fn5(cx, a2), fn5(cx2, a2) - a1 * a2, a2, v1)
end

local function fn14(lg, cx, cx2, a1, a2, a3, a4, a5)
	if a4 <= 0.01 then
		return
	end

	lg.setColor(a3[1], a3[2], a3[3], min(1, a4))

	for i = -a1, a1 do
		local v1 = a1 - abs(i)

		if not a5 then
			lg.rectangle("fill", fn5(cx, a2) - v1 * a2, fn5(cx2, a2) + i * a2, (v1 * 2 + 1) * a2, a2)
		else
			lg.rectangle("fill", fn5(cx, a2) - v1 * a2, fn5(cx2, a2) + i * a2, a2, a2)

			if v1 > 0 then
				lg.rectangle("fill", fn5(cx, a2) + v1 * a2, fn5(cx2, a2) + i * a2, a2, a2)
			end
		end
	end
end

local s10 = {
	"....#....",
	"...###...",
	"#########",
	".#######.",
	"..#####..",
	".###.###.",
	"##.....##"
}

local function fn15(lg, cx, cx2, a1, a2, a3, a4)
	if a4 <= 0.01 then
		return
	end

	local count = #s10
	local v1 = #s10[1]
	local v2 = fn5(cx, a1) - floor(v1 / 2) * a1
	local v3 = fn5(cx2, a1) - floor(count / 2) * a1

	local function fn36(a5, a6)
		local v5 = s10[a6 + 1]

		return v5 and v5:sub(a5 + 1, a5 + 1) == "#"
	end

	for i = 0, count - 1 do
		for j = 0, v1 - 1 do
			if fn36(j, i) then
				local v4 = fn36(j - 1, i) and fn36(j + 1, i) and fn36(j, i - 1) and fn36(j, i + 1) and a2 or a3

				lg.setColor(v4[1], v4[2], v4[3], min(1, a4))
				lg.rectangle("fill", v2 + j * a1, v3 + i * a1, a1, a1)
			end
		end
	end
end

local function fn16(lg, a1, a2, a3, a4, a5, a6, a7, a8, a9)
	if a9 <= 0.01 or a8 >= 1 then
		return
	end

	local v1 = a9 * (1 - a8 * a8)
	local v2 = a6 + a7 * min(1, a8 * 1.4)
	local v3 = abs(a7) * min(0.5, 0.16 + a8 * 0.5) * (a7 < 0 and -1 or 1)

	for i = 0, 12 do
		local v4 = i / 12
		local v5 = v2 - v4 * v3
		local cx = a2 + cos(v5) * a4
		local v6 = a3 + sin(v5) * a5
		local v7 = 1 - v4

		if i ~= 0 or not (a8 < 0.6) then
			local v8 = v7 > 0.45 and 2 or 1
			local v9 = v7 > 0.65 and s1.neon or v7 > 0.3 and s1.ndeep or s1.npurple
			local v10 = v1 * (0.35 + v7 * 0.65)

			fn12(lg, cx, v6, a1 * v8, a1 * v8, a1, v9, v10)

			if v7 > 0.4 then
				fn12(lg, cx, v6 - a1, a1, a1, a1, s1.white, v10 * 0.8)
			end
		else
			fn13(lg, cx, v6, 2, a1, s1.white, v1 * 0.55)
			fn14(lg, cx, v6, 1, a1, s1.gold, v1 * 0.95)
		end
	end
end

local s11 = {}

local function fn17(a1, a2, a3)
	local v1 = floor(a1 * 4 + 0.5) .. ":" .. floor(a2 * 4 + 0.5) .. ":" .. a3
	local v2 = s11[v1]

	if v2 then
		return v2
	end

	local list = {}
	local v3 = floor(a1 / a3) + 2
	local v4 = floor(a2 / a3) + 2
	local v5 = max(a3 * 0.5, a1 - a3)
	local v6 = max(a3 * 0.5, a2 - a3)

	for i = -v4, v4 do
		for j = -v3, v3 do
			local v7 = (j + 0.5) * a3
			local v8 = i * a3

			if (v7 / a1)^2 + (v8 / a2)^2 <= 1 and (v7 / v5)^2 + (v8 / v6)^2 > 1 then
				list[#list + 1] = {
					x = j * a3,
					y = i * a3,
					cx = v7,
					cy = v8,
					i = j,
					j = i
				}
			end
		end
	end

	s11[v1] = list

	return list
end

local function fn18(a1, a2)
	return atan2(a1.cy, a1.cx * a2)
end

local function fn19(lg, twinGeom, a1, a2, a3, a4, fn)
	if a4 <= 0.01 then
		return
	end

	lg.setColor(a3[1], a3[2], a3[3], min(1, a4))

	for i, item in ipairs(fn17(a1, a2, twinGeom.p)) do
		if not fn or fn(item) then
			lg.rectangle("fill", twinGeom.gx + item.x, twinGeom.gy + item.y, twinGeom.p, twinGeom.p)
		end
	end
end

local s12 = {}

local function fn20(a1, a2, a3, distFn)
	if s12[a1] == nil then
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

		s12[a1] = ok and res or false
	end

	return s12[a1] or nil
end

local function fn21()
	return fn20("glow", 64, 64, function(a1, a2)
		return math.exp(-(a1 * a1 + a2 * a2) * 3.2) - 0.04
	end)
end

local function fn22()
	return fn20("beam", 32, 64, function(a1, a2)
		local v1 = (a2 + 1) / 2

		return math.exp(-a1 * a1 * 4.5) * v1 * v1 * (3 - 2 * v1)
	end)
end

local function fn23()
	return fn20("column", 32, 64, function(a1, a2)
		local v1 = (a2 + 1) / 2

		return math.exp(-a1 * a1 * 4) * fn3(v1 / 0.35) * (1 - fn3((v1 - 0.9) / 0.1))
	end)
end

local function fn24()
	return fn20("ring", 64, 64, function(a1, a2)
		return math.exp(-((math.sqrt(a1 * a1 + a2 * a2) - 0.8) / 0.1)^2)
	end)
end

local function fn25(lg, cx, a1, a2, a3, a4, a5, a6)
	local v1 = fn21()

	if not v1 or a5 <= 0.003 or a2 <= 0 or a3 <= 0 then
		return
	end

	lg.setBlendMode(a6 and "add" or "alpha", "alphamultiply")
	lg.setColor(a4[1], a4[2], a4[3], min(1, a5))
	lg.draw(v1, cx, a1, 0, a2 / 32, a3 / 32, 32, 32)
	lg.setBlendMode("alpha", "alphamultiply")
end

local function fn26(lg, cx, a1, a2, a3, a4, a5, a6)
	local v1 = fn24()

	if not v1 or a5 <= 0.003 or a2 <= 0 then
		return
	end

	lg.setBlendMode(a6 and "add" or "alpha", "alphamultiply")
	lg.setColor(a4[1], a4[2], a4[3], min(1, a5))
	lg.draw(v1, cx, a1, 0, a2 / 25.6, a3 / 25.6, 32, 32)
	lg.setBlendMode("alpha", "alphamultiply")
end

local function fn27(lg, bx, by, angle, dist, a1, a2, a3)
	local v1 = fn22()

	if not v1 or a3 <= 0.003 or dist <= 1 then
		return
	end

	lg.setColor(a2[1], a2[2], a2[3], min(1, a3))
	lg.draw(v1, bx, by, angle + pi / 2, a1 / 32, dist / 64, 16, 64)
end

local function fn28(lg, a1, a2, a3, a4, a5, a6)
	local v1 = fn23()

	if not v1 or a6 <= 0.003 or a3 <= a2 then
		return
	end

	lg.setBlendMode("add", "alphamultiply")
	lg.setColor(a5[1], a5[2], a5[3], min(1, a6))
	lg.draw(v1, a1, a2, 0, a4 / 32, (a3 - a2) / 64, 16, 0)
	lg.setBlendMode("alpha", "alphamultiply")
end

local function fn29(lg, bx, by, a1, a2, a3)
	fn25(lg, bx, by, a1 * 0.9, a1 * 0.9, s1.purple, 0.38 * a3)
	fn25(lg, bx, by, a1, a1 * 0.26, a2, a3)
	fn25(lg, bx, by, a1 * 0.26, a1, a2, a3)
	fn25(lg, bx, by, a1 * 0.45, a1 * 0.45, a2, a3)
	fn25(lg, bx, by, a1 * 0.3, a1 * 0.3, s1.white, min(0.55, a3 * 0.5), true)
end

local s13 = {
	s1.gold,
	s1.lilac
}

local function fn30(twinGeom, a1, a2, a3)
	local v1 = a2 * (1.4 + 0.8 * a3) + (a1 - 1) * pi
	local cx = twinGeom.cx
	local v2 = twinGeom.cy - 2 - (1 - a3) * 28
	local v3 = 9 + 19 * a3
	local v4 = 3 + 7 * a3

	return cx + cos(v1) * v3, v2 + sin(v1) * v4, sin(v1), v1
end

local function fn31(lg, twinGeom, a1, a2, a3, a4)
	for i = 1, 2 do
		local v1, v2, v3 = fn30(twinGeom, i, a1, a2)

		if v3 > 0 == a4 then
			for j = 6, 1, -1 do
				local v4, v5 = fn30(twinGeom, i, a1 - j * 0.045, a2)

				fn25(lg, v4, v5, 5.5 - j * 0.6, 5.5 - j * 0.6, s1.purple, a3 * (0.3 - j * 0.04))
				fn25(lg, v4, v5, 4.5 - j * 0.5, 4.5 - j * 0.5, s13[i], a3 * (0.75 - j * 0.1))
			end

			local v6 = 0.8 + 0.2 * v3

			fn29(lg, v1, v2, (10 + 5 * a2) * v6, s13[i], a3 * (0.8 + 0.2 * v6))
		end
	end
end

local function fn32(a1, a2)
	if a2.mode == "standby" and a2.holder == a1 then
		return 0.7 * (a2.a or 1) + 0.3 * (a2.wake or 0), 0.12 * (a2.wake or 0)
	end

	return 0, 0
end

local function fn33(lg, unit, twinGeom, a1, a2)
	local v1 = fn7(a1.pool)

	if v1.mode == "orbit" and v1.holder == a1.idx then
		local since = v1.since
		local v2 = since < s3 + 0.25 and fn3(since / (s3 + 0.25)) or since < s6 and 1 or 1 - 0.3 * fn3((since - s6) / s5)

		fn31(lg, twinGeom, v1.clock, v2, 1, a2)
	else
		local v3, v4 = fn32(a1.idx, v1)

		if v3 > 0.01 then
			fn31(lg, twinGeom, v1.clock, v4, v3, a2)
		end
	end
end

local function fn34(lg, cx, a1, a2, a3, a4, a5)
	if a3 <= 0.01 then
		return
	end

	local v1 = 30 * a2
	local v2 = 9 * a2

	fn25(lg, cx, a1, v1 * 1.2, v2 * 1.4, s1.purple, 0.3 * a3)
	fn26(lg, cx, a1, v1, v2, s1.lilac, 0.8 * a3)
	fn26(lg, cx, a1, v1 * 0.96, v2 * 0.96, s1.blush, 0.45 * a3, true)

	local v3 = {}

	for i = 0, 4 do
		local v4 = a4 * 0.75 + i * 2 * pi / 5

		v3[i] = {
			cx + cos(v4) * v1 * 0.92,
			a1 + sin(v4) * v2 * 0.92
		}
	end

	for j = 0, 4 do
		local v5 = v3[j]
		local v6 = v3[(j + 2) % 5]
		local v7 = sqrt((v6[1] - v5[1])^2 + (v6[2] - v5[2])^2)
		local v8 = max(2, floor(v7 / (3 * a5)))

		for k = 1, v8 - 1 do
			local v9 = k / v8

			fn12(lg, v5[1] + (v6[1] - v5[1]) * v9, v5[2] + (v6[2] - v5[2]) * v9, a5, a5, a5, s1.gold, 0.55 * a3)
		end
	end

	for i2 = 0, 4 do
		fn13(lg, v3[i2][1], v3[i2][2], a2 > 0.7 and 1 or 0, a5, s1.cream, 0.9 * a3)
		fn12(lg, v3[i2][1], v3[i2][2], a5, a5, a5, s1.white, 0.5 * a3)
	end
end

function M.drawGround(bf)
	if not bf or not love or not love.graphics then
		return
	end

	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	for i, unit in ipairs(bf.enemies or {}) do
		local v1 = fn2(unit)
		local twinGeom = unit._twinGeom

		if twinGeom and M.hides(v1) and M.isLord(unit) and unit.alive ~= false and not unit.dying then
			local v2 = fn6(unit)

			if v2 then
				local v3 = twinGeom.p
				local v4 = fn8(v2.since)

				if v1 == "star_rampart" and v4 > 0.01 then
					local since = v2.since
					local v5 = since < 0.32 and (floor(since / 0.08) + 1) / 4 or 1

					if since >= s6 then
						v5 = max(0.25, 1 - floor((since - s6) / 0.08) * 0.25)
					end

					local v6 = 26 * v5
					local v7 = 7 * v5
					local v8 = twinGeom.cx + twinGeom.front * 4
					local v9 = max(12, floor((v6 + v7) * 0.9))

					lg.setColor(s1.pink[1], s1.pink[2], s1.pink[3], 0.6 * v4)

					for j = 0, v9 - 1 do
						if j % 2 == 0 then
							local v10 = j / v9 * 2 * pi

							lg.rectangle("fill", fn5(v8 + cos(v10) * v6, v3), fn5(twinGeom.foot - 1 + sin(v10) * v7, v3), v3, v3)
						end
					end

					lg.setColor(s1.pink[1], s1.pink[2], s1.pink[3], 0.14 * v4)

					for k = -floor(v7 / v3) + 1, floor(v7 / v3) - 1 do
						local v11 = v6 * sqrt(max(0, 1 - (k * v3 / v7)^2)) * 0.9

						if v3 <= v11 then
							lg.rectangle("fill", fn5(v8 - v11, v3), fn5(twinGeom.foot - 1, v3) + k * v3, fn5(2 * v11, v3), v3)
						end
					end
				elseif v1 == "twin_bond" then
					local v12 = fn7(v2.pool)

					if v12.mode ~= "orbit" or v12.holder ~= v2.idx then
						local v13 = fn32(v2.idx, v12)

						if v13 > 0.01 then
							fn34(lg, twinGeom.cx, twinGeom.foot - 1, 0.55 + 0.15 * (v12.wake or 0), v13, v12.clock, v3)
						end
					else
						local since2 = v12.since
						local v14 = 0.45 + 0.55 * fn3(since2 / (s3 + 0.2))
						local v15 = since2 < s6 and 1 or 1 - fn3((since2 - s6) / s5)

						fn34(lg, twinGeom.cx, twinGeom.foot - 1, v14, v15, v12.clock, v3)
					end
				end
			end
		end
	end

	lg.pop()
end

function M.drawBehind(unit, a1, a2, a3, a4, a5, a6, a7, a8)
	if not M.isLord(unit) or not a2 then
		return
	end

	local twinGeom = fn9(unit, a2, a3, a4, a5, a6, a7, a8)
	local v1 = fn2(unit)

	if not M.hides(v1) or unit.dying or unit.alive == false then
		return
	end

	local v2 = fn6(unit)

	if not v2 then
		return
	end

	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	local since = v2.since
	local v3 = twinGeom.p
	local v4 = fn8(since)

	if v1 == "crescent_bulwark" then
		if since and since >= 0.18 and since < s6 then
			local v5 = pi * fn3((since - 0.18) / 0.34)

			local function fn(a9)
				return abs(fn18(a9, twinGeom.front)) <= v5
			end

			fn19(lg, twinGeom, twinGeom.rx + 2 * v3, twinGeom.ry + 2 * v3, s1.ndeep, 0.95, fn)
			fn19(lg, twinGeom, twinGeom.rx + v3, twinGeom.ry + v3, s1.neon, 1, fn)
			fn19(lg, twinGeom, twinGeom.rx, twinGeom.ry, s1.neon, 1, fn)

			local v6 = v2.clock * 1.6 % (2 * pi) - pi

			fn19(lg, twinGeom, twinGeom.rx + v3, twinGeom.ry + v3, s1.white, 0.8, function(a9)
				local v12 = fn18(a9, twinGeom.front)

				return abs(v12) <= v5 and (a9.cy < -twinGeom.ry * 0.72 or abs(v12 - v6) < 0.22)
			end)
		end
	elseif v1 == "twin_orbit" then
		if v4 > 0.01 then
			local v7 = 1 + 0.08 * sin(v2.clock * pi)

			fn25(lg, twinGeom.bx, twinGeom.by, twinGeom.rx * 2.4 * v7, twinGeom.ry * 1.55 * v7, s1.lilac, 0.5 * v4)
			fn25(lg, twinGeom.bx, twinGeom.by, twinGeom.rx * 1.7, twinGeom.ry * 1.25, s1.pink, 0.55 * v4)
		end

		fn33(lg, unit, twinGeom, v2, false)
	elseif v1 == "star_rampart" then
		if since and v4 > 0.01 then
			local v8 = 1

			if not (since < s6) then
				v8 = max(0.4, 1 - 0.2 * floor((since - s6) / 0.08))
			else
				v8 = min(1, 0.55 + 0.15 * floor(since / 0.08))
			end

			local v9 = (twinGeom.rx + 4 * v3) * v8
			local v10 = (twinGeom.ry + 3 * v3) * v8

			fn19(lg, twinGeom, v9, v10, s1.pink, 0.85 * v4, function(a9)
				return (a9.i + a9.j) % 2 == 0
			end)
			fn19(lg, twinGeom, v9 + v3, v10 + v3, s1.blush, 0.3 * v4, function(a9)
				return (a9.i + a9.j) % 4 == 0
			end)
		end
	elseif v1 == "twin_bond" and v4 > 0.01 then
		local v11 = twinGeom.by - twinGeom.ry - 46

		fn28(lg, twinGeom.cx, v11, twinGeom.foot, 46, s1.lilac, 0.28 * v4)
		fn28(lg, twinGeom.cx, v11 + 10, twinGeom.foot, 18, s1.cream, 0.16 * v4)
		fn25(lg, twinGeom.bx, twinGeom.by, twinGeom.rx * 2, twinGeom.ry * 1.4, s1.lilac, 0.45 * v4)
	end

	lg.pop()
end

function M.drawFront(unit, a1, a2, a3, a4, a5, a6, a7, a8)
	if not M.isLord(unit) or not a2 then
		return
	end

	local v1 = fn2(unit)

	if not M.hides(v1) or unit.dying or unit.alive == false then
		return
	end

	local twinGeom = unit._twinGeom or fn9(unit, a2, a3, a4, a5, a6, a7, a8)
	local v2 = fn6(unit)

	if not twinGeom or not v2 then
		return
	end

	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	local since = v2.since
	local v3 = twinGeom.p
	local clock = v2.clock
	local v4 = fn8(since)
	local v5 = since and since < s7 and fn10(unit) or {}
	local front = twinGeom.front

	if v1 == "crescent_bulwark" then
		if since and since < s3 + 0.5 then
			local v6 = since / (s3 + 0.5)
			local v7 = front > 0 and 0 or pi

			fn16(lg, v3, twinGeom.bx, twinGeom.by, twinGeom.rx + 2 * v3, twinGeom.ry + 2 * v3, v7, -pi * front, v6, 1)
			fn16(lg, v3, twinGeom.bx, twinGeom.by, twinGeom.rx + 2 * v3, twinGeom.ry + 2 * v3, v7, pi * front, v6, 1)
		end

		if since and since >= s3 and since < s6 then
			local v8 = {
				{
					0.55,
					-0.62
				},
				{
					0.1,
					-1.08
				},
				{
					1.12,
					0.05
				},
				{
					0.7,
					0.72
				}
			}

			for i, item in ipairs(v8) do
				local v9 = 0.5 + 0.5 * sin(clock * 3.4 + i * 1.7)
				local cx = twinGeom.bx + front * item[1] * (twinGeom.rx + 2 * v3)
				local v10 = twinGeom.by + item[2] * (twinGeom.ry + 2 * v3)

				fn13(lg, cx, v10, 1, v3, s1.gold, (0.35 + 0.5 * v9) * v4)
				fn12(lg, cx, v10, v3, v3, v3, s1.white, 0.45 * v9 * v4)
			end

			for j = 1, 3 do
				local v11 = (clock + j * 0.41) % 1.2 / 1.2
				local v12 = twinGeom.bx + front * (fn4(j * 3.1) - 0.3) * twinGeom.rx
				local v13 = twinGeom.by - twinGeom.ry - 2 * v3 - v11 * 18
				local v14 = v11 < 0.4 and s1.neon or v11 < 0.75 and s1.ndeep or s1.npurple

				fn12(lg, v12, v13, v3 * (v11 < 0.5 and 2 or 1), v3, v3, v14, v4 * fn3(v11 / 0.15) * (1 - v11))
			end
		end

		for k, item2 in ipairs(v5) do
			local cx2, v15 = fn11(twinGeom, item2.seed)
			local v16 = item2.v

			fn13(lg, cx2, v15, floor(2 + 3 * v16 + 0.5), v3, s1.white, 0.55 * (1 - v16) * item2.calm)
			fn14(lg, cx2, v15, 1, v3, s1.gold, 0.9 * (1 - v16) * item2.calm)

			for i2 = 1, 6 do
				local v17 = (i2 - 3.5) * 0.3 + (fn4(item2.seed + i2) - 0.5) * 0.2
				local v18 = 6 + 28 * fn3(v16 * 1.2) * (0.7 + 0.3 * fn4(item2.seed * 2 + i2))
				local v19 = cx2 + front * cos(v17) * v18
				local v20 = v15 + sin(v17) * v18 + 10 * v16 * v16
				local v21 = v16 < 0.35 and s1.neon or v16 < 0.7 and s1.ndeep or s1.npurple

				fn12(lg, v19, v20, v3 * (v16 < 0.4 and 2 or 1), v3, v3, v21, (1 - v16) * (0.6 + 0.4 * item2.calm))
			end

			fn16(lg, v3, cx2 + front * 6, v15, 10, 14, front > 0 and -pi * 0.5 or pi * 1.5, pi * front, min(0.99, v16 * 1.25), 0.9 * item2.calm)
		end

		if since and since >= s6 and since < s6 + 0.6 then
			local v22 = since - s6
			local v23 = 1 - v22 / 0.6

			for i3, item3 in ipairs(fn17(twinGeom.rx + v3, twinGeom.ry + v3, v3)) do
				if (item3.i * 3 + item3.j) % 3 == 0 then
					local v24 = item3.cx / (twinGeom.rx + v3) * 10 * v22
					local v25 = item3.cy * 0.15 * v22 + 70 * v22 * v22
					local v26 = (item3.i + item3.j) % 2 == 0 and s1.neon or s1.npurple

					fn12(lg, twinGeom.gx + item3.x + v3 * 0.5 + v24, twinGeom.gy + item3.y + v3 * 0.5 + v25, v3, v3, v3, v26, v23)
				end
			end
		end
	elseif v1 == "twin_orbit" then
		if v4 > 0.01 then
			fn26(lg, twinGeom.bx, twinGeom.by, twinGeom.rx + 4, twinGeom.ry + 4, s1.lilac, 0.55 * v4)
			fn26(lg, twinGeom.bx, twinGeom.by, twinGeom.rx + 2, twinGeom.ry + 2, s1.blush, 0.4 * v4, true)
		end

		if since and since < s3 + 0.4 then
			local v27 = since / (s3 + 0.4)

			fn26(lg, twinGeom.bx, twinGeom.by, twinGeom.rx * (1 + 1.6 * v27), twinGeom.ry * (1 + 0.6 * v27), s1.lilac, 0.7 * (1 - v27))
		end

		for i4, item4 in ipairs(v5) do
			local cx3, v28 = fn11(twinGeom, item4.seed)
			local v29 = item4.v

			fn26(lg, cx3, v28, 4 + twinGeom.rx * 1.5 * fn3(v29 * 1.1), 4 + twinGeom.ry * 0.85 * fn3(v29 * 1.1), s1.lilac, 0.75 * (1 - v29))
			fn25(lg, cx3, v28, 14 + 6 * v29, 14 + 6 * v29, s1.cream, 0.5 * (1 - v29)^2 * item4.calm, true)

			for i5 = 1, 4 do
				local v30 = (i5 - 2.5) * 0.5
				local v31 = 6 + 24 * fn3(v29)

				fn29(lg, cx3 + front * cos(v30) * v31, v28 + sin(v30) * v31 - 6 * v29, 5, s13[i5 % 2 + 1], 0.9 * (1 - v29))
			end
		end

		if since and since >= s6 and since < s6 + 0.5 then
			local v32 = (since - s6) / 0.5

			fn26(lg, twinGeom.bx, twinGeom.by, twinGeom.rx * (1 + 0.8 * v32), twinGeom.ry * (1 + 0.3 * v32), s1.lilac, 0.6 * (1 - v32))

			for i6 = 1, 5 do
				fn29(lg, twinGeom.bx + front * (fn4(i6) - 0.4) * twinGeom.rx * 1.4, twinGeom.by + (fn4(i6 * 2) - 0.5) * twinGeom.ry * 1.6 - 20 * v32, 5, s1.pink, 0.8 * (1 - v32))
			end
		end

		fn33(lg, unit, twinGeom, v2, true)
	elseif v1 == "star_rampart" then
		if since and since < s3 + 0.32 then
			local v33 = floor(since / 0.08)

			for i7 = 0, 1 do
				local v34 = v33 - i7 * 2

				if v34 >= 0 and v34 < 5 then
					local v35 = 0.6 + v34 * 0.3

					fn19(lg, twinGeom, twinGeom.rx * v35 + v3, twinGeom.ry * v35 + v3, i7 == 0 and s1.pink or s1.blush, 0.8 * (1 - v34 / 5), function(a9)
						return (a9.i + a9.j) % 2 == 0
					end)
				end
			end
		end

		if since and since >= s3 * 0.5 and since < s6 then
			local v36 = {
				{
					0.5,
					-0.8
				},
				{
					-0.1,
					-1.12
				},
				{
					1.15,
					-0.2
				},
				{
					0.95,
					0.55
				},
				{
					-0.85,
					-0.6
				}
			}

			for i8, item5 in ipairs(v36) do
				local v37 = (clock + i8 * 0.29) % 1.45 / 1.45
				local v38 = fn3(v37 / 0.1) * (1 - fn3((v37 - 0.3) / 0.4))

				if v38 > 0.01 then
					local cx4 = twinGeom.bx + front * item5[1] * (twinGeom.rx + 4 * v3)
					local v39 = twinGeom.by + item5[2] * (twinGeom.ry + 3 * v3)

					fn13(lg, cx4, v39, v37 < 0.22 and 2 or 1, v3, s1.pink, 0.9 * v38 * v4)
					fn12(lg, cx4, v39, v3, v3, v3, s1.white, 0.55 * v38 * v4)
				end
			end
		end

		for i9, item6 in ipairs(v5) do
			local v40, v41 = fn11(twinGeom, item6.seed)
			local v42 = item6.v
			local v43 = floor(item6.t / 0.08)

			fn14(lg, v40, v41, 2 + v43 * 2, v3, s1.pink, 0.85 * (1 - v42), true)

			if v43 >= 1 then
				fn14(lg, v40, v41, v43 * 2, v3, s1.blush, 0.5 * (1 - v42), true)
			end

			if v42 < 0.5 then
				fn14(lg, v40, v41, 1, v3, s1.white, 0.55 * (1 - v42 * 2) * item6.calm)
			end

			local v44 = 0.55 * (1 - fn3(v42 * 1.4)) * item6.calm
			local v45 = v40
			local v46 = v41

			for i10 = 1, 4 do
				v45, v46 = v45 - front * v3, v46 + (i10 % 2 == 0 and v3 or -v3) * (fn4(item6.seed + i10) > 0.5 and 1 or -1)

				fn12(lg, v45, v46, v3, v3, v3, s1.white, v44)
			end

			for i11 = 1, 4 do
				local v47 = min(1, item6.t / 0.4)
				local v48 = (i11 - 2.5) * 0.45
				local v49 = v40 + front * (4 + 20 * v47) * cos(v48)
				local v50 = v41 + (4 + 16 * v47) * sin(v48) - 22 * v47 * (1 - v47) * 2

				fn12(lg, v49, v50, v3, v3, v3, i11 % 2 == 0 and s1.white or s1.blush, (1 - v47) * (0.5 + 0.4 * item6.calm))
			end
		end

		if since and since >= s6 + 0.16 and since < s6 + 0.7 then
			local v51 = (since - s6 - 0.16) / 0.54

			for i12 = 1, 6 do
				local v52 = i12 / 6 * 2 * pi + 0.3
				local cx5 = twinGeom.bx + cos(v52) * (twinGeom.rx + 6 + 12 * v51)
				local v53 = twinGeom.by + sin(v52) * (twinGeom.ry * 0.8 + 8 * v51) - 10 * v51 * (1 - v51) * 2

				fn13(lg, cx5, v53, v51 < 0.4 and 1 or 0, v3, s1.pink, 0.9 * (1 - v51))
				fn12(lg, cx5, v53, v3, v3, v3, s1.white, 0.5 * (1 - v51))
			end
		end
	elseif v1 == "twin_bond" then
		if v4 > 0.01 then
			fn26(lg, twinGeom.bx, twinGeom.by, twinGeom.rx + 3, twinGeom.ry + 3, s1.blush, 0.3 * v4, true)

			for i13 = 1, 3 do
				local v54 = 0.5 + 0.5 * sin(clock * 2.6 + i13 * 2.1)
				local cx6 = twinGeom.bx + front * ({
					0.9,
					0.3,
					1.15
				})[i13] * twinGeom.rx
				local v55 = twinGeom.by + ({
					-0.75,
					-1.05,
					0.1
				})[i13] * twinGeom.ry

				fn13(lg, cx6, v55, 1, v3, s1.cream, (0.25 + 0.6 * v54) * v4)
				fn12(lg, cx6, v55, v3, v3, v3, s1.white, 0.45 * v54 * v4)
			end
		end

		for i14, item7 in ipairs(v5) do
			local cx7, v56 = fn11(twinGeom, item7.seed)
			local v57 = item7.v

			fn25(lg, cx7, v56, 16 + 8 * v57, 16 + 8 * v57, s1.lilac, 0.45 * (1 - v57) * item7.calm, true)
			fn26(lg, cx7, v56, 6 + 20 * fn3(v57), 6 + 22 * fn3(v57), s1.cream, 0.5 * (1 - v57), true)
			fn15(lg, cx7, v56 - 4 * v57, v3, s1.gold, s1.white, 0.95 * (1 - fn3(v57 * 1.2)) * (0.45 + 0.55 * item7.calm))
		end

		if since and since >= s6 and since < s6 + 0.45 then
			local v58 = (since - s6) / 0.45

			fn25(lg, twinGeom.cx, twinGeom.foot - 6, 24 * (1 - v58) + 6, 10 * (1 - v58) + 4, s1.cream, 0.4 * (1 - v58), true)
		end
	end

	lg.pop()
end

local function fn35(cx, a1, cx2, a2, a3, a4)
	local v1 = (cx + cx2) * 0.5
	local v2 = min(a1, a2) - a4
	local v3 = (1 - a3) * (1 - a3)
	local v4 = 2 * (1 - a3) * a3

	return v3 * cx + v4 * v1 + a3 * a3 * cx2, v3 * a1 + v4 * v2 + a3 * a3 * a2
end

function M.drawAbove(bf)
	if not bf or not love or not love.graphics then
		return
	end

	local lg = love.graphics
	local seen = {}

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	for i, unit in ipairs(bf.enemies or {}) do
		local twinStarHealth = unit._twinStarHealth
		local v1 = fn2(unit)

		if twinStarHealth and not seen[twinStarHealth] and twinStarHealth.members and M.hides(v1) and not twinStarHealth.dead then
			seen[twinStarHealth] = true

			local v2 = fn7(twinStarHealth)

			if v1 == "twin_orbit" and v2.mode == "fly" then
				local from = twinStarHealth.members[v2.from]
				local to = twinStarHealth.members[v2.to]
				local twinGeom = from and from._twinGeom
				local twinGeom2 = to and to._twinGeom

				if twinGeom and twinGeom2 then
					for j = 1, 2 do
						local v3 = fn3(min(1, max(0, (v2.u - (j - 1) * 0.1) / 0.9)))
						local cx, v4 = fn30(twinGeom, j, v2.clock, 1)
						local cx2, v5 = fn30(twinGeom2, j, v2.clock, 0)
						local bx, by = fn35(cx, v4, cx2, v5, v3, 26)
						local v6, v7 = fn35(cx, v4, cx2, v5, max(0, v3 - 0.12), 26)
						local angle = atan2(by - v7, bx - v6)
						local v8 = sqrt((bx - v6)^2 + (by - v7)^2)

						fn27(lg, bx, by, angle, v8 + 18, 14, s1.purple, 0.35)
						fn27(lg, bx, by, angle, v8 + 14, 8, s13[j], 0.85)
						fn29(lg, bx, by, 13, s13[j], 1)
					end
				end
			elseif v1 == "twin_bond" then
				local members = #twinStarHealth.members

				if v2.mode == "orbit" then
					local holder = twinStarHealth.members[v2.holder]
					local holder2 = twinStarHealth.members[v2.holder % members + 1]
					local twinGeom3 = holder and holder._twinGeom
					local twinGeom4 = holder2 and holder2._twinGeom
					local since = v2.since
					local v9 = fn3(since / s3) * (1 - fn3((since - s6) / 0.2))

					if twinGeom3 and twinGeom4 and v9 > 0.01 and holder2.alive ~= false and not holder2.dying then
						local cx3 = twinGeom4.cx
						local v10 = twinGeom4.cy - 4
						local bx2 = twinGeom3.bx
						local by2 = twinGeom3.by
						local v11 = bx2 - cx3
						local v12 = by2 - v10
						local dist = sqrt(v11 * v11 + v12 * v12)
						local angle2 = atan2(v12, v11)

						fn27(lg, bx2, by2, angle2, dist, 12, s1.purple, 0.3 * v9)
						fn27(lg, bx2, by2, angle2, dist, 6, s1.lilac, 0.45 * v9)

						local v13 = twinGeom3.p
						local v14 = 8

						for k = v2.clock * 14 % v14, dist - 4, v14 do
							local v15 = k / dist

							fn12(lg, cx3 + v11 * v15, v10 + v12 * v15, v13, v13, v13, s1.cream, 0.95 * v9 * fn3(v15 / 0.1) * fn3((1 - v15) / 0.1))
						end

						for i2 = 0, 1 do
							local v16 = (v2.clock * 0.45 + i2 * 0.5) % 1

							fn29(lg, cx3 + v11 * v16, v10 + v12 * v16, 7, s1.gold, 0.9 * v9 * sin(v16 * pi))
						end

						fn13(lg, cx3, v10, 1, v13, s1.cream, 0.8 * v9)
					end
				elseif v2.mode == "fly" then
					local from2 = twinStarHealth.members[v2.from]
					local to2 = twinStarHealth.members[v2.to]
					local twinGeom5 = from2 and from2._twinGeom
					local twinGeom6 = to2 and to2._twinGeom

					if twinGeom5 and twinGeom6 then
						local v17 = fn3(v2.u)
						local cx4 = twinGeom5.cx
						local v18 = twinGeom5.foot - 4
						local cx5 = twinGeom6.cx
						local v19 = twinGeom6.foot - 2
						local v20, v21 = fn35(cx4, v18, cx5, v19, v17, 22)
						local v22 = twinGeom5.p

						for i3 = 1, 8 do
							local v23, v24 = fn35(cx4, v18, cx5, v19, max(0, v17 - i3 * 0.03), 22)

							fn12(lg, v23, v24, v22 * (i3 < 4 and 2 or 1), v22 * (i3 < 4 and 2 or 1), v22, i3 < 3 and s1.cream or s1.gold, 0.9 * (1 - i3 / 9))
						end

						fn29(lg, v20, v21, 14, s1.gold, 1)
						fn15(lg, v20, v21, v22, s1.gold, s1.white, 0.9)

						if v2.u > 0.8 then
							local v25 = (v2.u - 0.8) / 0.2

							fn26(lg, cx5, v19, 10 + 20 * v25, 4 + 6 * v25, s1.lilac, 0.7 * (1 - v25))
						end
					end
				end
			end
		end
	end

	lg.pop()
end

return M
