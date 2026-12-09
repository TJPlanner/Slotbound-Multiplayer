-- Submodule: src.ui.effects.flash_slash

local abyssal_ray = require("src.ui.effects.abyssal_ray")
local moon_bolt = require("src.ui.effects.moon_bolt")
local shadow_step = require("src.ui.effects.shadow_step")
local reapers_dance = require("src.ui.effects.reapers_dance")

local M = {}
local floor = math.floor
local max = math.max
local min = math.min
local abs = math.abs
local sin = math.sin
local cos = math.cos
local sqrt = math.sqrt
local s1 = math.pi * 2

local function fn1(a1, a2, a3)
	return {
		min(1, (a1 + 0.25) / 255),
		min(1, (a2 + 0.25) / 255),
		min(1, (a3 + 0.25) / 255)
	}
end

local s2 = {
	ink = fn1(43, 41, 40),
	armor = fn1(65, 64, 77),
	dark = fn1(47, 47, 57),
	ice = fn1(216, 248, 248),
	frost = fn1(234, 253, 253),
	white = fn1(255, 255, 255),
	cyan = fn1(161, 223, 252),
	steel = fn1(140, 173, 198),
	silver = fn1(165, 172, 190),
	slate = fn1(91, 112, 146),
	blue = fn1(88, 129, 179),
	lilac = fn1(204, 137, 244),
	gold = fn1(240, 213, 10),
	ember = fn1(224, 84, 13),
	amber = fn1(224, 145, 40)
}
local s3 = {
	fn1(255, 107, 139),
	fn1(255, 179, 92),
	fn1(255, 230, 107),
	fn1(125, 240, 154),
	fn1(107, 200, 255),
	fn1(181, 140, 255)
}

M.P, M.HUES = s2, s3

local function fn2()
	return abyssal_ray
end

local function fn3(a1, a2, pixel)
	return moon_bolt.grid(a1, a2, pixel)
end

local function fn4(a1, a2)
	love.graphics.setColor(a1[1], a1[2], a1[3], a2 or 1)
end

local function fn5(lg, a1, a2, a3)
	fn2().cell(lg, a1, a2, a3)
end

local function fn6(a1)
	local sinA = sin(a1 * 12.9898 + 78.233) * 43758.5453

	return sinA - floor(sinA)
end

local function fn7(a1)
	a1 = max(0, min(1, a1))

	return 1 - (1 - a1)^3
end

local function fn8(a1)
	a1 = max(0, min(1, a1))

	return a1 * a1 * (3 - 2 * a1)
end

local function fn9(lg)
	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")
end

local function fn10(a1, a2)
	local at = a1.at and a1.at[a2]

	return at and (a1.t or 0) - at or nil
end

M.since = fn10

local function fn11(elapsed, a1, a2)
	return s3[(floor(elapsed * (a1 or 12)) + (a2 or 0)) % 6 + 1]
end

local function fn12(a1, a2, a3)
	return setmetatable({
		x0 = a1.x0 + (a2 or 0),
		y0 = a1.y0 + (a3 or 0),
		mask = shadow_step.mask(a1)
	}, {
		__index = a1
	})
end

local function fn13(lg, pose, a1, a2, a3)
	local v1 = pose and shadow_step.mask(pose)

	if not v1 then
		return
	end

	fn4(a1, a2)

	for i, ring in ipairs(reapers_dance.rings(v1)[a3 or 1]) do
		shadow_step.rect(lg, pose, ring.c, ring.r)
	end
end

local function fn14(lg, pose, a1, a2)
	local v1 = pose and shadow_step.mask(pose)

	if not v1 or a2 <= 0 then
		return
	end

	lg.setBlendMode("add", "alphamultiply")
	fn4(a1, a2)

	for i, cell in ipairs(v1.cells) do
		shadow_step.rect(lg, pose, cell.c, cell.r)
	end

	lg.setBlendMode("alpha", "alphamultiply")
end

local function fn15(a1)
	local list = {}

	if a1.legs then
		local elapsed = a1.t or 0

		for i, item in ipairs(a1.legs) do
			if item.from then
				local v1 = elapsed - item.vanishT

				if item.appearT then
					v1 = min(v1, item.appearT - item.vanishT)
				end

				list[#list + 1] = {
					from = item.from,
					to = item.to,
					vanish = v1,
					appear = item.appearT and elapsed - item.appearT,
					pose = item.pose,
					gone = item.appearT ~= nil,
					x1 = item.appearX1,
					gap = item.gap
				}
			end
		end

		return list
	end

	local v2 = fn10(a1, "out")
	local v3 = fn10(a1, "in")

	if v2 and a1.home then
		list[#list + 1] = {
			from = a1.home,
			to = a1.dest,
			vanish = v3 and min(v2, a1.at["in"] - a1.at.out) or v2,
			appear = v3,
			pose = a1.homePose,
			gone = v3 ~= nil
		}
	end

	local v4 = fn10(a1, "back")
	local v5 = fn10(a1, "home")

	if v4 and a1.dest then
		list[#list + 1] = {
			from = a1.dest,
			to = a1.back,
			vanish = v5 and min(v4, a1.at.home - a1.at.back) or v4,
			appear = v5,
			pose = a1.slashPose or a1.homePose,
			gone = v5 ~= nil
		}
	end

	return list
end

M.blinks = fn15

local function fn16(a1)
	local elapsed = a1.t or 0

	if a1.strikes then
		local list = {}

		for i, strike in ipairs(a1.strikes) do
			list[#list + 1] = {
				gather = not strike.hitT and elapsed - strike.gatherT or nil,
				h = strike.hitT and elapsed - strike.hitT,
				hit = strike.hit,
				k = strike.k,
				face = strike.face or a1.face,
				x1 = strike.hitX1,
				gap = strike.gap
			}
		end

		return list
	end

	local v1 = fn10(a1, "slash")
	local v2 = fn10(a1, "hit")

	if not v1 then
		return {}
	end

	return {
		{
			k = 1,
			gather = not v2 and not fn10(a1, "back") and v1 or nil,
			h = v2,
			hit = a1.hit,
			face = a1.face
		}
	}
end

M.strikes = fn16

local function fn17(a1)
	local v1 = fn16(a1)
	local v2 = v1[#v1]

	if not v2 then
		return nil, nil
	end

	return v2.gather, v2.h
end

local function fn18(lg, a1, a2)
	local v1, v2 = fn17(a1)
	local pose = a1.pose

	if not pose then
		return
	end

	if v1 then
		fn13(lg, pose, fn11(a1.t or 0, 10), min(1, v1 / 0.15))

		if v1 > 0.25 and not a2 then
			fn13(lg, pose, fn11(a1.t or 0, 10, 3), 0.5, 2)
		end
	elseif v2 and v2 < 0.2 then
		fn13(lg, pose, v2 < 0.08 and s2.white or s2.cyan, 1)

		if v2 < 0.12 then
			fn13(lg, pose, fn11(a1.t or 0, 14), 1, 2)
		end
	end
end

local function fn19(a1, a2)
	return a2[min(#a2, 1 + floor(a1 * #a2))]
end

local function fn20(lg, a1, a2, a3, a4, a5, a6, a7, a8)
	a7 = a7 or 1

	for i = 1, a2 do
		local v1 = (i - 1) / a2 * s1 + fn6(a5 + i) * 0.7
		local v2 = (1.5 + a3 * fn7(a4)) * (0.7 + 0.5 * fn6(a5 + i * 3))
		local v3 = floor(cos(v1) * v2 + 0.5)
		local v4 = floor(sin(v1) * v2 * 0.8 + (a6 or 0) * a4 * a4 + 0.5)
		local v5 = s3[(i - 1) % 6 + 1]

		fn4(v5, (1 - a4 * a4) * a7)
		fn5(lg, a1, v3, v4)

		if a4 < 0.4 then
			fn4(s2.white, min(a8 or 1, (1 - a4) * a7))
			fn5(lg, a1, v3, v4 - 1)
		end
	end
end

local function fn21(lg, a1, a2, pixel, a3, elapsed, a4)
	if a3 < 1 or a4 <= 0 then
		return
	end

	local v1 = fn3(a1, a2, pixel)
	local v2 = fn11(elapsed, 12)

	for i = -a3, a3 do
		local v3 = abs(i) / a3

		fn4(s2.white, a4)
		fn5(lg, v1, 0, i)

		if v3 < 0.85 then
			fn4(s2.cyan, a4)
			fn5(lg, v1, -1, i)
			fn5(lg, v1, 1, i)
		end

		if v3 < 0.55 then
			fn4(v2, a4)
			fn5(lg, v1, -2, i)
			fn5(lg, v1, 2, i)
		end
	end

	fn4(s2.frost, a4)
	fn5(lg, v1, 0, -a3 - 1)
	fn5(lg, v1, 0, a3 + 1)
end

local function fn22(lg, a1, a2, pixel)
	local vanish = a2.vanish
	local v1 = fn8((vanish - 0.05) / 0.15)

	if a2.appear then
		v1 = 1 - fn8((a2.appear - 0.12) / 0.2)
	end

	if v1 > 0 then
		fn21(lg, a2.from.cx, a2.from.cy, pixel, floor(15 * (a2.appear and 1 - fn8(a2.appear / 0.12) or v1) + 0.5), a1.t or 0, 1)

		if not a2.appear then
			local v2 = fn3(a2.from.cx, a2.from.cy, pixel)

			for i = 1, 6 do
				local v3 = (vanish * 2.4 + i / 6) % 1
				local v4 = i / 6 * s1
				local v5 = 11 * (1 - v3)

				fn4(s3[i], 1)
				fn5(lg, v2, floor(cos(v4) * v5 + 0.5), floor(sin(v4) * v5 + 0.5))
			end
		end
	end

	if a2.appear and a2.to then
		fn21(lg, a2.to.cx, a2.to.cy, pixel, floor(15 * (1 - fn8((a2.appear - 0.1) / 0.22)) + 0.5), a1.t or 0, 1)
	end
end

function M.drawRift(self)
	if self.finished then
		return
	end

	local lg = love.graphics
	local pixel = self.pixel or 2

	fn9(lg)

	for i, item in ipairs(fn15(self)) do
		fn22(lg, self, item, pixel)
	end

	fn18(lg, self)

	for j, item2 in ipairs(fn16(self)) do
		local v1 = item2.h

		if v1 and item2.hit and v1 < 0.45 then
			local v2 = fn3(item2.hit.x, item2.hit.y, pixel)
			local face = item2.face or -1
			local v3 = floor(11 * fn7(v1 / 0.08) + 0.5)
			local v4 = v1 > 0.12 and floor((v1 - 0.12) / 0.07) + 1 or 0
			local v5 = v1 / 0.45

			for k = -v3, v3 do
				local v6 = k * face
				local v7 = floor(k * 0.75 + 0.5)
				local v8 = k < 0 and -v4 or v4

				fn4(fn19(v5, {
					s2.white,
					s2.frost,
					s2.cyan,
					s2.steel
				}), 1)
				fn5(lg, v2, v6, v7 + v8)
				fn4(s2.cyan, 1)
				fn5(lg, v2, v6, v7 + v8 - 1)

				if abs(k) < v3 * 0.6 then
					fn4(fn11(self.t or 0, 14, k), 1 - v5)
					fn5(lg, v2, v6, v7 + v8 + 1)
				end
			end

			fn20(lg, v2, 8, 12, v5, 5, 6)
		end
	end

	lg.pop()
end

local function fn23(lg, a1, a2, a3, a4, pixel, a5, elapsed)
	if a5 >= 1 then
		return
	end

	local v1 = a3 - a1
	local v2 = a4 - a2
	local dist = sqrt(v1 * v1 + v2 * v2)

	if dist < 1 then
		return
	end

	local v3 = floor(dist / pixel)
	local v4 = fn7(a5)
	local v5 = fn3(a1, a2, pixel)
	local v6 = fn11(elapsed, 14)

	for i = floor(v3 * v4), v3 do
		local v7 = i / v3
		local v8 = floor(v1 * v7 / pixel + 0.5)
		local v9 = floor(v2 * v7 / pixel + 0.5)
		local v10 = 1 - (v7 - v4) / max(0.01, 1 - v4)

		fn4(s2.white, 1)
		fn5(lg, v5, v8, v9)
		fn4(s2.cyan, 1)
		fn5(lg, v5, v8, v9 - 1)
		fn5(lg, v5, v8, v9 + 1)

		if v10 < 0.7 then
			fn4(v6, 1)
			fn5(lg, v5, v8, v9 - 2)
			fn5(lg, v5, v8, v9 + 2)
		end
	end
end

local function fn24(lg, a1, a2, pixel)
	local vanish = a2.vanish

	if not a2.gone and vanish > 0.2 and vanish < 0.4 then
		fn2().star(lg, fn3(a2.from.cx, a2.from.cy, pixel), 0, 0, floor((vanish - 0.2) / 0.2 * 5 + 1), s2.cyan, s2.white, floor(vanish * 30) % 2 == 0)
	end

	if a2.appear and a2.to then
		local v1 = a2.appear / 0.38

		fn23(lg, a2.from.cx, a2.from.cy, a2.to.cx, a2.to.cy, pixel, v1, a1.t or 0)

		if a2.pose and a2.from.cx and v1 < 1 then
			for i = 1, 2 do
				local v2 = i / 3
				local v3 = (a2.to.cx - a2.from.cx) * v2
				local v4 = (a2.to.cy - a2.from.cy) * v2
				local pose = fn12(a2.pose, v3, v4)

				fn14(lg, pose, i == 1 and s2.cyan or s2.lilac, 0.5 * (1 - v1)^3)
				fn13(lg, pose, i == 1 and s2.frost or s2.lilac, 1 - v1)
			end
		end

		if a2.appear < 0.18 then
			fn2().star(lg, fn3(a2.to.cx, a2.to.cy, pixel), 0, 0, floor((1 - a2.appear / 0.18) * 6 + 0.5), s2.cyan, s2.white)
		end
	end
end

function M.drawStreak(self)
	if self.finished then
		return
	end

	local lg = love.graphics
	local pixel = self.pixel or 2

	fn9(lg)

	for i, item in ipairs(fn15(self)) do
		fn24(lg, self, item, pixel)
	end

	fn18(lg, self)

	for j, item2 in ipairs(fn16(self)) do
		local v1 = item2.h

		if v1 and item2.hit and v1 < 0.45 then
			local v2 = fn3(item2.hit.x, item2.hit.y, pixel)
			local v3 = v1 / 0.45
			local face = item2.face or -1
			local v4 = face > 0 and 0 or math.pi
			local v5 = max(1, floor(4 * (1 - v3) + 0.5))

			reapers_dance.crescent(lg, v2, -face * 3, 0, v4, 12, v5, fn19(v3, {
				s2.white,
				s2.frost,
				s2.cyan
			}), v3 < 0.5 and s2.cyan or s2.steel, fn11(self.t or 0, 14))
			fn20(lg, v2, 10, 14, v3, 11, 4)
		end
	end

	lg.pop()
end

local function fn25(lg, a1, a2, a3, a4, a5)
	fn4(a4, a5)
	fn5(lg, a1, a2, a3)
	fn5(lg, a1, a2, a3 + 1)
	fn5(lg, a1, a2 - 1, a3)
	fn5(lg, a1, a2 + 1, a3)
	fn4(s2.white, a5)
	fn5(lg, a1, a2, a3 - 1)
end

local function fn26(lg, a1, a2, pixel)
	local vanish = a2.vanish

	if vanish < 0.14 then
		return
	end

	local v1 = 12
	local v2 = fn3(a2.from.cx, a2.from.cy, pixel)

	for i = 1, v1 do
		local v3 = (i - 1) / v1 * s1 + fn6(i * 7) * 0.5
		local v4 = 4 + 7 * fn6(i * 13)
		local v5 = fn7((vanish - 0.14) / 0.22)
		local cosA = cos(v3) * v4 * v5
		local sinA = sin(v3) * v4 * 0.8 * v5 + sin((a1.t or 0) * 6 + i) * 0.6
		local v6 = i % 3 == 0 and s2.lilac or i % 3 == 1 and s2.cyan or s3[i % 6 + 1]

		if a2.appear and a2.to then
			local v7 = fn8((a2.appear - 0.02 * (i % 4)) / 0.2)

			if v7 < 1 then
				local v8 = (a2.to.cx - a2.from.cx) / pixel
				local v9 = (a2.to.cy - a2.from.cy) / pixel
				local v10 = (cosA + v8) * 0.5
				local v11 = (sinA + v9) * 0.5 - 8 - 6 * fn6(i * 5)
				local v12 = (1 - v7)^2 * cosA + 2 * (1 - v7) * v7 * v10 + v7 * v7 * v8
				local v13 = (1 - v7)^2 * sinA + 2 * (1 - v7) * v7 * v11 + v7 * v7 * v9

				fn25(lg, v2, floor(v12 + 0.5), floor(v13 + 0.5), v6, 1)
			end
		elseif not a2.gone then
			fn25(lg, v2, floor(cosA + 0.5), floor(sinA + 0.5), v6, 1)
		end
	end

	if a2.appear and a2.appear < 0.2 then
		fn2().star(lg, fn3(a2.to.cx, a2.to.cy, pixel), 0, 0, floor(a2.appear / 0.2 * 4 + 1), s2.lilac, s2.white, true)
	end
end

function M.drawShards(self)
	if self.finished then
		return
	end

	local lg = love.graphics
	local pixel = self.pixel or 2

	fn9(lg)

	for i, item in ipairs(fn15(self)) do
		fn26(lg, self, item, pixel)
	end

	fn18(lg, self)

	for j, item2 in ipairs(fn16(self)) do
		local v1 = item2.h

		if v1 and item2.hit and v1 < 0.5 then
			local v2 = fn3(item2.hit.x, item2.hit.y, pixel)
			local v3 = v1 / 0.5
			local v4 = floor(9 * fn7(v1 / 0.1) + 0.5)

			reapers_dance.cross(lg, v2, 0, 0, 9, v4 / 9, fn19(v3, {
				s2.frost,
				s2.cyan,
				s2.lilac,
				s2.slate
			}), v3 < 0.4 and s2.white or s2.ice)

			for k = 1, 8 do
				local v5 = (k - 1) / 8 * s1 + 0.3
				local v6 = 2 + 11 * fn7(v3)
				local v7 = k % 2 == 0 and s2.lilac or s3[k % 6 + 1]

				fn25(lg, v2, floor(cos(v5) * v6 + 0.5), floor(sin(v5) * v6 * 0.8 + 10 * v3 * v3 + 0.5), v7, 1 - v3 * v3)
			end
		end
	end

	lg.pop()
end

local function fn27(lg, a1, a2, pixel, a3, a4, elapsed)
	if a3 <= 0 then
		return
	end

	local v1 = fn3(a1, a2, pixel)
	local v2 = floor(10 * a3 + 0.5)

	fn2().ring(lg, v1, 0, 0, v2, 1, s2.cyan, 0.35)
	fn2().ring(lg, v1, 0, 0, max(0, v2 - 2), 1, s2.frost, 0.35)

	for i = 0, 3 do
		local v3 = i / 4 * s1 + elapsed * 1.5
		local v4 = floor(cos(v3) * v2 + 0.5)
		local v5 = floor(sin(v3) * v2 * 0.35 + 0.5)

		fn2().star(lg, v1, v4, v5, 1, fn11(elapsed, 10, i), s2.white)
	end

	if a4 > 0 then
		local v6 = floor(30 * a4 + 0.5)

		for j = 1, v6 do
			local v7 = j / v6

			fn4(s2.white, 1 - v7 * 0.6)
			fn5(lg, v1, 0, -j)
			fn4(s2.cyan, (1 - v7) * 0.9)
			fn5(lg, v1, -1, -j)
			fn5(lg, v1, 1, -j)

			if v7 < 0.4 then
				fn4(fn11(elapsed, 12), 1 - v7 * 2)
				fn5(lg, v1, -2, -j)
				fn5(lg, v1, 2, -j)
			end
		end
	end
end

local function fn28(lg, a1, a2, pixel)
	local vanish = a2.vanish

	if not a2.gone then
		local v1 = fn8(vanish / 0.15)
		local v2 = fn8((vanish - 0.15) / 0.15) * (1 - fn8((vanish - 0.38) / 0.12))

		fn27(lg, a2.from.x, a2.from.y, pixel, v1, v2, a1.t or 0)
	elseif a2.appear and a2.to then
		local v3 = 1 - fn8((a2.appear - 0.15) / 0.17)
		local v4 = 1 - fn8(a2.appear / 0.2)

		fn27(lg, a2.to.x, a2.to.y, pixel, v3, v4, a1.t or 0)

		if a2.from then
			fn27(lg, a2.from.x, a2.from.y, pixel, 1 - fn8(a2.appear / 0.12), 0, a1.t or 0)
		end
	end
end

function M.drawGate(self)
	if self.finished then
		return
	end

	local lg = love.graphics
	local pixel = self.pixel or 2

	fn9(lg)

	for i, item in ipairs(fn15(self)) do
		fn28(lg, self, item, pixel)
	end

	fn18(lg, self)

	for j, item2 in ipairs(fn16(self)) do
		local v1 = item2.h

		if v1 and item2.hit and v1 < 0.45 then
			local v2 = fn3(item2.hit.x, item2.hit.y, pixel)
			local v3 = v1 / 0.45
			local v4 = floor(9 * (1 - v3) + 1)

			fn2().star(lg, v2, 0, 0, v4, fn19(v3, {
				s2.gold,
				s2.cyan,
				s2.lilac
			}), s2.white, floor(v1 / 0.05) % 2 == 1)
			fn2().ring(lg, v2, 0, 0, floor(3 + 9 * fn7(v3)), 1, v3 < 0.5 and s2.cyan or s2.slate, 0.8)
			fn20(lg, v2, 6, 10, v3, 17, 3)
		end
	end

	lg.pop()
end

local s4 = {
	deep = fn1(64, 57, 119),
	violet = fn1(139, 93, 182),
	lavender = fn1(161, 115, 226),
	pink = fn1(255, 189, 246),
	orchid = fn1(226, 152, 248),
	sky = fn1(193, 237, 253)
}

M.PH = s4

local function fn29(lg, a1, a2, elapsed, a3, a4)
	a3 = a3 or 1

	if a2 <= 0 or a3 <= 0 then
		return
	end

	local v1 = floor(38 * a2 + 0.5)

	for i = 1, v1 do
		local v2 = i / v1

		fn4(s2.white, min(a4 or 1, (1 - v2 * 0.5) * a3))
		fn5(lg, a1, 0, -i)
		fn4(s2.cyan, (1 - v2) * 0.95 * a3)
		fn5(lg, a1, -1, -i)
		fn5(lg, a1, 1, -i)

		if v2 < 0.6 then
			fn4(fn11(elapsed, 12), (1 - v2 * 1.5) * a3)
			fn5(lg, a1, -2, -i)
			fn5(lg, a1, 2, -i)
		end

		if v2 < 0.3 then
			fn4(s4.lavender, (1 - v2 * 3) * a3)
			fn5(lg, a1, -3, -i)
			fn5(lg, a1, 3, -i)
		end
	end
end

local function fn(lg, a1, a2, pixel, a3, a4, elapsed)
	if a3 <= 0 then
		return
	end

	local v1 = fn3(a1, a2, pixel)
	local v2 = floor(13 * a3 + 0.5)

	fn2().ring(lg, v1, 0, 0, v2, 1, s2.cyan, 0.35)
	fn2().ring(lg, v1, 0, 0, max(0, v2 - 2), 1, s4.lavender, 0.35)
	fn2().ring(lg, v1, 0, 0, max(0, v2 - 4), 1, s2.frost, 0.35)

	for i = 0, 5 do
		local v3 = i / 6 * s1 + elapsed * 1.8
		local v4 = floor(cos(v3) * v2 + 0.5)
		local v5 = floor(sin(v3) * v2 * 0.35 + 0.5)

		fn2().star(lg, v1, v4, v5, i % 2 == 0 and 2 or 1, fn11(elapsed, 10, i), s2.white)
	end

	fn29(lg, v1, a4, elapsed)
end

M.grandGate = fn

local function fn30(lg, a1, a2, pixel, fn39)
	local vanish = a2.vanish

	if not a2.gone then
		fn39(lg, a2.from.x, a2.from.y, pixel, fn8(vanish / 0.12), fn8((vanish - 0.12) / 0.12) * (1 - fn8((vanish - 0.3) / 0.1)), a1.t or 0)
	elseif a2.appear and a2.to then
		fn39(lg, a2.to.x, a2.to.y, pixel, 1 - fn8((a2.appear - 0.15) / 0.17), 1 - fn8(a2.appear / 0.2), a1.t or 0)

		if a2.from then
			fn39(lg, a2.from.x, a2.from.y, pixel, 1 - fn8(a2.appear / 0.12), 0, a1.t or 0)
		end
	end
end

local function fn31(lg, a1, pixel, elapsed, a2)
	if not a1.appear or not a1.to or not a1.from or a1.appear > 0.9 then
		return
	end

	local v1 = a1.appear / 0.9
	local v2 = fn3(a1.from.x, a1.from.y, pixel)
	local v3 = (a1.to.x - a1.from.x) / pixel
	local v4 = (a1.to.y - a1.from.y) / pixel
	local v5 = floor(sqrt(v3 * v3 + v4 * v4) / 5)

	for i = 1, v5 - 1 do
		local v6 = i / v5

		if v6 > v1 * 1.2 - 0.2 then
			local v7 = floor(v3 * v6 + 0.5)
			local v8 = floor(v4 * v6 + 0.5)
			local v9 = fn11(elapsed, 8, i)

			fn2().star(lg, v2, v7, v8, (i + floor(elapsed * (a2 or 10))) % 3 == 0 and 1 or 0, v9, s2.white)
		end
	end
end

function M.drawGrandGate(self)
	if self.finished then
		return
	end

	local lg = love.graphics
	local pixel = self.pixel or 2

	fn9(lg)

	for i, item in ipairs(fn15(self)) do
		fn31(lg, item, pixel, self.t or 0)
		fn30(lg, self, item, pixel, fn)
	end

	fn18(lg, self, true)

	for j, item2 in ipairs(fn16(self)) do
		local v1 = item2.h

		if v1 and item2.hit and v1 < 0.55 then
			local v2 = fn3(item2.hit.x, item2.hit.y, pixel)
			local v3 = v1 / 0.55
			local v4 = floor(12 * (1 - v3) + 1)

			fn2().star(lg, v2, 0, 0, v4, fn19(v3, {
				s2.white,
				s2.gold,
				s2.cyan,
				s4.lavender
			}), s2.white, floor(v1 / 0.05) % 2 == 1)
			fn2().star(lg, v2, 0, 0, max(1, floor(v4 * 0.6)), s4.pink, s2.white, floor(v1 / 0.05) % 2 == 0)
			fn2().ring(lg, v2, 0, 0, floor(4 + 11 * fn7(v3)), 1, v3 < 0.5 and s2.cyan or s2.slate, 0.8)
			fn2().ring(lg, v2, 0, 0, floor(2 + 7 * fn7(v3)), 1, v3 < 0.5 and s4.lavender or s4.deep, 0.8)
			fn20(lg, v2, 10, 13, v3, 23 + item2.k, 3)

			if item2.k == 1 and v1 < 0.3 then
				local v5 = 1 - v1 / 0.3

				for k = -floor(26 * v5), 2 do
					fn4(s2.white, v5)
					fn5(lg, v2, 0, k)
					fn4(s2.cyan, v5)
					fn5(lg, v2, -1, k)
					fn5(lg, v2, 1, k)
				end
			end
		end
	end

	lg.pop()
end

local s5 = 0.08
local s6 = 0.55

M.SOFT, M.WHITE_MAX = s5, s6

local function fn32(a1)
	local v1 = max(0, min(1, (tonumber(a1) or 9) * 3))

	return max(0.25, v1 * v1)
end

M.calmOf = fn32

local function fn33(a1, a2)
	return fn8(a1 / s5) * (1 - fn8((a1 - s5) / a2))
end

local function fn34(a1, a2, a3)
	if a2 and a1.x1 then
		return a1.x1 - a2
	end

	return a3
end

local function fn35(lg, a1, a2, a3, a4, a5, a6, a7, a8)
	fn4(a5, a5 == s2.white and min(s6, a8) or a8)

	for i = 1, a4 do
		if not a7 then
			fn5(lg, a1, a2 + i, a3)
			fn5(lg, a1, a2 - i, a3)
			fn5(lg, a1, a2, a3 + i)
			fn5(lg, a1, a2, a3 - i)
		else
			fn5(lg, a1, a2 + i, a3 + i)
			fn5(lg, a1, a2 - i, a3 + i)
			fn5(lg, a1, a2 + i, a3 - i)
			fn5(lg, a1, a2 - i, a3 - i)
		end
	end

	a6 = a6 or a5

	fn4(a6, a6 == s2.white and min(s6, a8) or a8)
	fn5(lg, a1, a2, a3)
end

local function fn36(lg, a1, a2, pixel)
	local elapsed = a1.t or 0

	if not a2.gone then
		fn(lg, a2.from.x, a2.from.y, pixel, fn8(a2.vanish / 0.12), 0, elapsed)
	elseif a2.appear and a2.to then
		fn(lg, a2.to.x, a2.to.y, pixel, 1 - fn8((a2.appear - 0.15) / 0.17), 0, elapsed)

		if a2.from then
			fn(lg, a2.from.x, a2.from.y, pixel, 1 - fn8(a2.appear / 0.12), 0, elapsed)
		end

		local v1 = fn34(a1, a2.x1, a2.appear)

		fn29(lg, fn3(a2.to.x, a2.to.y, pixel), 1 - 0.5 * fn8((v1 - s5) / 0.25), elapsed, fn33(v1, 0.25) * fn32(a2.gap), s6)
	end
end

local function fn37(lg, a1)
	local v1 = fn16(a1)
	local v2 = v1[#v1]
	local pose = a1.pose

	if not v2 or not pose then
		return
	end

	if v2.gather then
		fn13(lg, pose, fn11(a1.t or 0, 10), min(1, v2.gather / 0.15))

		return
	end

	local v3 = v2.h and fn34(a1, v2.x1, v2.h)

	if v3 and v3 < s5 + 0.25 then
		local v4 = fn33(v3, 0.25) * fn32(v2.gap)

		fn13(lg, pose, v3 < 0.12 and s2.white or s2.cyan, v3 < 0.12 and min(s6, v4) or v4)
		fn13(lg, pose, fn11(a1.t or 0, 14), v4, 2)
	end
end

function M.drawGrandGateCalm(self)
	if self.finished then
		return
	end

	local lg = love.graphics
	local pixel = self.pixel or 2

	fn9(lg)

	for i, item in ipairs(fn15(self)) do
		fn31(lg, item, pixel, self.t or 0, 5)
		fn36(lg, self, item, pixel)
	end

	fn37(lg, self)

	for j, item2 in ipairs(fn16(self)) do
		local v1 = item2.h and fn34(self, item2.x1, item2.h)

		if v1 and item2.hit and v1 < 0.55 then
			local v2 = fn3(item2.hit.x, item2.hit.y, pixel)
			local v3 = v1 / 0.55
			local v4 = fn32(item2.gap)
			local v5 = fn33(v1, 0.47) * v4
			local v6 = floor(12 * (1 - v3) + 1)

			fn35(lg, v2, 0, 0, v6, fn19(v3, {
				s2.white,
				s2.gold,
				s2.cyan,
				s4.lavender
			}), s2.white, false, v5)
			fn35(lg, v2, 0, 0, max(1, floor(v6 * 0.6)), s4.pink, s4.pink, true, v5)
			fn4(v3 < 0.5 and s2.cyan or s2.slate, v5)
			fn2().ring(lg, v2, 0, 0, floor(4 + 11 * fn7(v3)), 1, nil, 0.8)
			fn4(v3 < 0.5 and s4.lavender or s4.deep, v5)
			fn2().ring(lg, v2, 0, 0, floor(2 + 7 * fn7(v3)), 1, nil, 0.8)
			fn20(lg, v2, 10, 13, v3, 23 + item2.k, 3, v5, s6)

			local v7 = item2.k == 1 and fn33(v1, 0.25) * v4 or 0

			if v7 > 0 then
				for k = -floor(26 * (1 - 0.5 * fn8((v1 - s5) / 0.25)) + 0.5), 2 do
					fn4(s2.white, min(s6, v7))
					fn5(lg, v2, 0, k)
					fn4(s2.cyan, v7)
					fn5(lg, v2, -1, k)
					fn5(lg, v2, 1, k)
				end
			end
		end
	end

	lg.pop()
end

local function fn38(lg, a1, pixel, a2)
	if not a1.appear or not a1.to or a1.appear > 0.3 then
		return
	end

	local v1 = a1.appear / 0.16
	local v2 = fn3(a1.to.x, a1.to.y, pixel)
	local v3 = ((a1.from and a1.from.x or a1.to.x - 1) < a1.to.x and -1 or 1) * 24
	local v4 = -56

	if not (v1 < 1) then
		local v5 = (a1.appear - 0.16) / 0.14

		fn2().ring(lg, v2, 0, 0, floor(4 + 8 * v5), 1, s2.frost, 0.35)
		fn2().star(lg, v2, 0, -2, floor(5 * (1 - v5)), s2.gold, s2.white, true)
	else
		local v6 = v3 * (1 - v1)
		local v7 = v4 * (1 - v1)
		local dist = sqrt(v3 * v3 + v4 * v4)

		for i = 0, 16 do
			local v8 = i / 16
			local v9 = floor(v6 + v3 / dist * i * 1.5 + 0.5)
			local v10 = floor(v7 + v4 / dist * i * 1.5 + 0.5)
			local v11 = i < 2 and s2.white or i < 5 and s2.frost or s3[(i + floor(a2 * 12)) % 6 + 1]

			fn4(v11, 1 - v8 * 0.7)
			fn5(lg, v2, v9, v10)

			if i < 10 then
				fn5(lg, v2, v9 + 1, v10)
				fn5(lg, v2, v9, v10 - 1)
			end
		end

		fn2().disc(lg, v2, floor(v6 + 0.5), floor(v7 + 0.5), 2, s2.cyan)
		fn2().star(lg, v2, floor(v6 + 0.5), floor(v7 + 0.5), 4, s2.frost, s2.white)
	end
end

function M.drawStarfallGate(self)
	if self.finished then
		return
	end

	local lg = love.graphics
	local pixel = self.pixel or 2

	fn9(lg)

	for i, item in ipairs(fn15(self)) do
		fn30(lg, self, item, pixel, function(lg2, a1, a2, pixel2, a3, a4, a5)
			fn27(lg2, a1, a2, pixel2, a3 * 1.2, a4, a5)
		end)
		fn38(lg, item, pixel, self.t or 0)
	end

	fn18(lg, self, true)

	local done = self.at and self.at.done

	for j, item2 in ipairs(fn16(self)) do
		local v1 = item2.h

		if v1 and item2.hit then
			local v2 = fn3(item2.hit.x, item2.hit.y, pixel)

			if v1 < 0.5 then
				local v3 = v1 / 0.5
				local v4 = floor(11 * (1 - v3) + 1)

				fn2().star(lg, v2, 0, 0, v4, fn19(v3, {
					s2.gold,
					s2.cyan,
					s4.orchid
				}), s2.white, floor(v1 / 0.05) % 2 == 1)
				fn2().ring(lg, v2, 0, 0, floor(3 + 10 * fn7(v3)), 1, v3 < 0.5 and s2.cyan or s4.violet, 0.8)
				fn20(lg, v2, 8, 12, v3, 29 + item2.k, 4)
			end

			local v5 = done and max(0, 1 - ((self.t or 0) - done) / 0.45) or 1

			if v1 > 0.12 and v5 > 0 then
				local v6 = -floor((item2.hit.half or 16) / pixel) - 5
				local v7 = floor((self.t or 0) * 6 + item2.k) % 2

				fn2().star(lg, v2, 0, v6, v5 > 0.5 and 1 + v7 or 0, fn11(self.t or 0, 6, item2.k), s2.white, false)
			end
		end
	end

	lg.pop()
end

function M.draw(self)
	if self.style == "grand_gate" then
		return M.drawGrandGateCalm(self)
	end

	if self.style == "starfall_gate" then
		return M.drawStarfallGate(self)
	end

	if self.style == "rift" then
		return M.drawRift(self)
	end

	if self.style == "streak" then
		return M.drawStreak(self)
	end

	if self.style == "shards" then
		return M.drawShards(self)
	end

	return M.drawGate(self)
end

return M
