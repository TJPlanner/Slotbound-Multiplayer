-- Submodule: src.ui.effects.dimensional_duel

local moon_bolt = require("src.ui.effects.moon_bolt")
local shadow_step = require("src.ui.effects.shadow_step")
local reapers_dance = require("src.ui.effects.reapers_dance")

local M = {
	HOLD = 0.06,
	FADE = 0.32,
	STYLE = "prism_fault",
	OPEN = 0.32,
	SWEEP = 0.08,
	SEAL = 0.4,
	MARGIN = 9,
	STYLES = {
		"rift_tear",
		"time_curtain",
		"prism_fault",
		"shard_rift"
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

local function fn1(a1)
	return {
		tonumber(a1:sub(1, 2), 16) / 255,
		tonumber(a1:sub(3, 4), 16) / 255,
		tonumber(a1:sub(5, 6), 16) / 255
	}
end

local s1 = {
	ink = fn1("2B2928"),
	navy = fn1("373A64"),
	deep = fn1("4F32AC"),
	violet = fn1("A36CF8"),
	magenta = fn1("D15AF5"),
	cyan = fn1("5ED0F2"),
	blue = fn1("597FE3"),
	steel = fn1("A5ACBE"),
	white = fn1("FFFFFF"),
	gold = fn1("FBCD72"),
	cream = fn1("EFD8A1"),
	plum = fn1("953DB3"),
	abyss = fn1("0E1460")
}

M.P = s1

local s2 = 0.55

local function fn2(a1)
	return max(0, min(1, a1))
end

local function fn3(a1)
	a1 = fn2(a1)

	return a1 * a1 * (3 - 2 * a1)
end

local function fn4(a1)
	local sinA = sin(a1 * 12.9898 + 4.1414) * 43758.5453

	return sinA - floor(sinA)
end

local function color(a1, a2)
	love.graphics.setColor(a1[1], a1[2], a1[3], a2 or 1)
end

local function fn5(lg, a1, a2, a3)
	lg.rectangle("fill", a1.ox + (floor(a2 + 0.5) - 0.5) * a1.px, a1.oy + (floor(a3 + 0.5) - 0.5) * a1.px, a1.px, a1.px)
end

local function fn6(a1, a2, a3, a4, a5)
	if a4 < a3 then
		return
	end

	a1.rectangle("fill", a2.ox + (a3 - 0.5) * a2.px, a2.oy + (a5 - 0.5) * a2.px, (a4 - a3 + 1) * a2.px, a2.px)
end

function M.open(self)
	if not self.openT then
		return 0
	end

	local elapsed = self.t or 0
	local v1 = fn3((elapsed - self.openT - 0.04) / M.OPEN)

	if self.endT then
		v1 = v1 * (1 - fn3((elapsed - self.endT) / M.SEAL))
	end

	return v1
end

function M.haste(self)
	local elapsed = self.t or 0

	return fn3(elapsed / 0.12) * (1 - fn3((elapsed - (self.hasteEnd or 0)) / 0.3))
end

local function fn7(a1, pixel)
	local pose = a1.pose
	local v1 = pose and shadow_step.mask(pose)

	if v1 then
		return pose.y0 + v1.top * abs(pose.dy or pixel)
	end

	return a1.top or a1.y - 28 * pixel
end

local function fn8(a1)
	local v1 = a1.a
	local v2 = a1.b

	if not v1 or not v2 then
		return nil
	end

	local pixel = a1.pixel or 2
	local v3 = min(v1.x, v2.x)
	local v4 = max(v1.x, v2.x)
	local v5 = min(v1.y, v2.y)
	local v6 = max(v1.y, v2.y)
	local v7 = max(v1.y - fn7(v1, pixel), v2.y - fn7(v2, pixel))
	local v8 = a1.c

	if v8 and (not a1.allyHomeT or not ((a1.t or 0) >= a1.allyHomeT)) then
		v3, v4, v5, v6 = min(v3, v8.x), max(v4, v8.x), min(v5, v8.y), max(v6, v8.y)
		v7 = max(v7, v8.y - fn7(v8, pixel))
	end

	local v9 = (v3 + v4) * 0.5
	local v10 = (v5 + v6) * 0.5
	local v11 = (v4 - v3) * 0.5 / pixel + M.MARGIN
	local v12 = v7 / pixel + 4
	local v13 = (v6 - v5) * 0.5 / pixel + 4
	local pocket = a1._pocket
	local elapsed = a1.t or 0

	if pocket and a1.homeT and elapsed >= a1.homeT then
		return pocket.cx, pocket.gy, floor(pocket.hw + 0.5), floor(pocket.ht + 0.5), floor(pocket.ry + 0.5)
	end

	if not pocket then
		pocket = {
			cx = v9,
			gy = v10,
			hw = v11,
			ht = v12,
			ry = v13,
			t = elapsed
		}
		a1._pocket = pocket
	elseif elapsed > pocket.t then
		local v14 = min(1, (elapsed - pocket.t) * 6)

		pocket.cx, pocket.gy = pocket.cx + (v9 - pocket.cx) * v14, pocket.gy + (v10 - pocket.gy) * v14
		pocket.hw, pocket.ht, pocket.ry = pocket.hw + (v11 - pocket.hw) * v14, pocket.ht + (v12 - pocket.ht) * v14, pocket.ry + (v13 - pocket.ry) * v14
		pocket.t = elapsed
	end

	return pocket.cx, pocket.gy, floor(pocket.hw + 0.5), floor(pocket.ht + 0.5), floor(pocket.ry + 0.5)
end

M.pocket = fn8

local function fn9(lg, a1)
	local elapsed = a1.t or 0

	if not a1.hit or elapsed > M.SWEEP + M.HOLD + M.FADE then
		return
	end

	local pixel = a1.pixel or 2
	local v1 = moon_bolt.grid(a1.hit.x, a1.hit.y, pixel)
	local face = a1.face or 1
	local v2 = max(11, floor((a1.hit.half or 20) / pixel + 5.5))
	local v3 = fn3(elapsed / M.SWEEP)
	local v4 = fn3((elapsed - M.SWEEP - M.HOLD) / M.FADE)
	local v5 = fn3(elapsed / 0.08) * (1 - v4)

	if v5 <= 0 then
		return
	end

	local v6 = -face * v2 * 0.72
	local v7 = v6 - face * v2 * 0.42
	local v8 = v2 * 0.92

	for i = -v2, v2 do
		if v3 >= (i + v2) / (2 * v2) then
			local v9 = sqrt(max(0, v2 * v2 - i * i))

			for j = floor(v6 - v9 + 0.5), floor(v6 + v9 + 0.5) do
				local dist = sqrt((j - v7)^2 + i * i) - v8

				if dist > 0 then
					local v10 = v2 - sqrt((j - v6)^2 + i * i)
					local v11 = min(dist, v10)

					if fn4(j * 3.7 + i * 1.3) > v4 * 1.25 - (1 - abs(i) / v2) * 0.35 then
						if v11 < 1 then
							color(v4 < 0.5 and s1.cyan or s1.violet, (v4 < 0.5 and 0.95 or 0.6) * v5)
						elseif v4 < 0.35 then
							color(s1.white, s2 * v5)
						else
							color(s1.violet, 0.45 * v5)
						end

						fn5(lg, v1, j, i)
					end
				end
			end
		end
	end
end

local function fn10(lg, a1, a2, a3, a4, a5, a6, a7)
	if a4 <= 0 then
		return
	end

	for i = -a3, a3 do
		local v1 = floor(a2 * sqrt(max(0, 1 - (i / (a3 + 0.5))^2)) + 0.5)

		for j = -v1, v1 do
			local v2 = max(abs(j) / max(1, a2), abs(i) / (a3 + 0.5))

			if v2 < 0.72 or fn4(j * 7.31 + i * 3.17) > (v2 - 0.72) * 3.4 then
				color(v2 < 0.5 and a6 or a5, a4 * (a7 or 0.3) * (1 - fn3((v2 - 0.6) / 0.4)))
				fn5(lg, a1, j, i)
			end
		end
	end
end

local function fn11(lg, a1, a2, a3, a4, a5, a6, a7, a8, a9, distFn)
	if a3 <= 0 then
		return
	end

	local elapsed = a2.t or 0

	for i = 1, a9 or 8 do
		local v1 = elapsed / 2.4 + fn4(i * 3.7)
		local v2 = v1 % 1
		local v3 = i * 11 + floor(v1)

		if fn4(v3 * 1.3) > 0.5 == a6 then
			local v4 = floor((fn4(v3 * 7.7) * 2 - 1) * a4 * 0.8 * (1 - 0.25 * v2) + 0.5)
			local v5 = -floor(1 + v2 * a5 * 0.95 + 0.5)

			if not distFn or distFn(v4, v5) then
				local v6 = a3 * sin(v2 * pi) * 0.85

				color(a7, v6)
				fn5(lg, a1, v4, v5)

				if a8 then
					color(a8, v6 * 0.8)
					fn5(lg, a1, v4, v5 - 1)
				end
			end
		end
	end
end

local function fn12(a1)
	if not a1.leaveT or not a1.cutT then
		return 1
	end

	local v1 = (a1.leaveT - a1.cutT) * require("src.game.combat").battle_speed.x1Share(rawget(_G, "battlefield"))

	return 0.35 + 0.65 * fn3((v1 - 0.34) / 0.66)
end

local function fn13(lg, a1, a2, a3, a4)
	if not a2.endT then
		return
	end

	local v1 = (a2.t or 0) - a2.endT - M.SEAL * 0.55
	local v2 = fn3(v1 / 0.08) * (1 - fn3((v1 - 0.08) / 0.25)) * fn12(a2)

	if v2 <= 0 then
		return
	end

	color(s1.white, v2 * s2)
	fn5(lg, a1, 0, a3)
	color(a4, v2 * 0.8)
	fn5(lg, a1, -1, a3)
	fn5(lg, a1, 1, a3)
end

local s3 = {}

local function fn14(a1, a2, a3, a4, seed)
	local v1 = (a2 + a3) * 0.5
	local v2 = (a3 - a2) * 0.5
	local v3 = (a1 - v1) / v2

	if abs(v3) > 1 then
		return -1
	end

	local v4 = 1 - abs(v3)^1.6

	return max(0, floor(a4 * v4^0.9 + (fn4(floor((a1 + 400) / 2) * 1.9 + seed) - 0.5) * 4.4 * v4 + 0.5))
end

function s3.rift_tear(lg, a1, a2, a3)
	local v1, v2, v3, v4 = fn8(a1)

	if not v1 then
		return
	end

	local pixel = a1.pixel or 2
	local elapsed = a1.t or 0
	local seed = a1.seed or 0
	local v5 = moon_bolt.grid(v1, v2, pixel)
	local v6 = -floor(v4 * 1.22 + 0.5)
	local v7 = 3
	local v8 = floor((v6 + v7) * 0.5 + 0.5)

	if a3 then
		return
	end

	local v9 = fn3(a2 * 1.7)
	local v10 = fn3(a2 * 1.35 - 0.2)
	local v11 = (v7 - v6) * 0.5 * v9
	local v12 = (a1.face or 1) >= 0 and -1 or 1
	local v13 = min(1, a2 * 2)

	for i = v6, v7 do
		if v11 >= abs(i - v8) then
			local v14 = floor(fn14(i, v6, v7, v3, seed) * v10 + 0.5)

			color(s1.navy, 0.66 * a2)
			fn6(lg, v5, -v14 + 1, -v14 + 2, i)
			fn6(lg, v5, v14 - 2, v14 - 1, i)
			color(s1.abyss, 0.74 * a2)
			fn6(lg, v5, -v14 + 3, v14 - 3, i)

			if i >= -1 and i <= 2 then
				color(s1.deep, 0.45 * a2)
				fn6(lg, v5, -v14 + 2, v14 - 2, i)
			end

			color(s1.cyan, 0.92 * v13)
			fn5(lg, v5, -v14, i)

			if v14 > 0 then
				fn5(lg, v5, v14, i)
			end

			if ((i - v6) / max(1, v7 - v6) * 2.2 - elapsed * 0.45) % 1 < 0.3 then
				color(s1.cream, 0.8 * v13)
				fn5(lg, v5, v12 * (v14 - 1), i)
			end

			color(s1.violet, 0.45 * a2)
			fn5(lg, v5, -v14 - 1, i)
			fn5(lg, v5, v14 + 1, i)
		end
	end

	for j = v6 + 2, v7 - 2 do
		if abs(j - v8) <= v11 - 2 and floor(fn14(j, v6, v7, v3, seed) * v10 + 0.5) >= 4 then
			local v15 = floor((fn4(floor((j + 400) / 3) * 3.3 + seed) - 0.5) * 2.4 + 0.5)
			local v16 = ((j - v6) / max(1, v7 - v6) * 1.6 + elapsed * 0.5) % 1 < 0.18

			color(s1.cyan, 0.55 * a2)
			fn5(lg, v5, v15 - 1, j)
			fn5(lg, v5, v15 + 1, j)

			if v16 then
				color(s1.white, s2 * a2)
			else
				color(s1.cream, 0.8 * a2)
			end

			fn5(lg, v5, v15, j)
		end
	end

	local v17 = floor(v3 * 0.82 * v10 + 0.5)

	if v17 > 2 then
		color(s1.deep, 0.6 * a2)
		fn6(lg, v5, -v17 + 1, v17 - 1, 0)
		fn6(lg, v5, -v17 + 2, v17 - 2, 1)
		color(s1.navy, 0.55 * a2)
		fn6(lg, v5, -v17 + 3, v17 - 3, 2)
		color(s1.abyss, 0.4 * a2)
		fn6(lg, v5, -v17 + 5, v17 - 5, 3)

		for k = -v17, v17 do
			local v18 = (k / max(1, v17) * 0.5 - elapsed * 0.35) % 1 < 0.12

			color(v18 and s1.cream or s1.cyan, (v18 and 0.85 or 0.7) * min(1, a2 * 1.5))
			fn5(lg, v5, k, -1)
		end
	end

	for i2 = 1, 12 do
		local v19 = elapsed / 3 + fn4(i2 * 5.1)
		local v20 = v19 % 1
		local v21 = i2 * 13 + floor(v19)
		local v22 = floor(v7 - 3 - v20 * (v7 - v6 - 6) + 0.5)
		local v23 = floor(fn14(v22, v6, v7, v3, seed) * v10 + 0.5)

		if v23 > 4 then
			local v24 = floor((fn4(v21 * 2.9) * 2 - 1) * (v23 - 4) + 0.5)

			color(i2 % 3 == 0 and s1.violet or s1.cyan, 0.7 * a2 * sin(v20 * pi))
			fn5(lg, v5, v24, v22)
		end
	end
end

function s3.time_curtain(lg, a1, a2, a3)
	local v1, v2, v3, v4, v5 = fn8(a1)

	if not v1 then
		return
	end

	local pixel = a1.pixel or 2
	local elapsed = a1.t or 0
	local v6 = moon_bolt.grid(v1, v2, pixel)

	if not a3 then
		fn10(lg, v6, v3, v5, a2, s1.navy, s1.abyss, 0.6)
	end

	for i = -v3, v3 do
		local v7 = i / v3
		local v8 = floor((v5 + 0.5) * sqrt(max(0, 1 - v7 * v7)) + 0.5)
		local v9 = a3 and 1 or -1
		local v10 = i * 3.1 + v9
		local v11 = v4 * (a3 and 0.38 or 1.1) * (0.72 + 0.28 * fn4(v10)) * (1 - 0.2 * v7 * v7)
		local v12 = fn3(a2 * 1.7 - abs(v7) * 0.7)
		local v13 = floor(v11 * v12 * (0.9 + 0.1 * sin(elapsed * 1.2 + i * 0.4)) + 0.5)
		local v14 = (fn4(v10 * 2.3) - elapsed * 0.5) % 1

		for j = 0, v13 do
			local v15 = j / max(1, v13)
			local v16 = (1 - v15 * v15) * (a3 and 0.4 or 0.82) * (0.8 + 0.2 * fn4(v10 * 1.7)) * min(1, a2 * 1.4)
			local v17 = abs(v15 - v14) < 0.07

			color(v17 and s1.cream or v15 < 0.3 and s1.cyan or v15 < 0.7 and s1.violet or s1.magenta, v17 and min(0.8, v16 * 1.2) or v16)
			fn5(lg, v6, i, v9 * v8 - j)
		end
	end

	fn11(lg, v6, a1, a2, v3, v4, a3, s1.gold, nil, 12)
end

local function fn15(lg, a1, a2, a3, a4, a5, a6, a7)
	local elapsed = a2.t or 0

	for i = -a4, a4 do
		local v1 = floor((fn4(floor((i + 400) / 4) * 2.1 + a3 + (a2.seed or 0)) - 0.5) * 2 + 0.5)
		local v2 = abs(i) - (a4 - 4)

		if v2 <= 0 or fn4(i * 5.1 + a3) > v2 / 5 then
			local v3 = (i / max(1, a5) * 0.5 - elapsed * 0.4) % 1 < 0.05
			local v4 = min(1, a7 * 1.5)

			color(v3 and s1.white or s1.cyan, (v3 and s2 or 0.95) * v4)
			fn5(lg, a1, i, a3 + v1)
			color(s1.cyan, 0.6 * v4)
			fn5(lg, a1, i, a3 + v1 - a6)
			color(s1.magenta, 0.7 * v4)
			fn5(lg, a1, i, a3 + v1 + a6)
		end
	end
end

function s3.prism_fault(self, a1, a2, a3)
	local v1, v2, v3, v4, v5 = fn8(a1)

	if not v1 then
		return
	end

	local pixel = a1.pixel or 2
	local elapsed = a1.t or 0
	local v6 = moon_bolt.grid(v1, v2, pixel)
	local v7 = -v4 - 3
	local v8 = v5 + 1
	local v9 = floor(v3 * fn3(a2 * 1.25) + 0.5)

	if v9 < 1 then
		return
	end

	if not a3 then
		for i = v7 + 1, v8 - 1 do
			local v10 = floor((fn4(i * 1.7 + (a1.seed or 0)) - 0.5) * 4 + 0.5)
			local v11 = v9 - 2 + v10

			color(s1.abyss, 0.5 * a2)
			fn6(self, v6, -v11, v11, i)
		end

		for j = -v9 + 2, v9 - 2 do
			if (j + floor(elapsed * 2.5)) % 6 == 0 then
				color(s1.violet, 0.22 * a2)
				self.rectangle("fill", v6.ox + (j - 0.5) * pixel, v6.oy + (v7 + 0.5) * pixel, pixel, (v8 - v7 - 1) * pixel)
			end
		end

		fn15(self, v6, a1, v7, v9, v3, -1, a2)
	else
		fn15(self, v6, a1, v8, v9, v3, 1, a2)
	end

	fn11(self, v6, a1, a2, v3, v4, a3, s1.magenta, s1.cyan, 8)
end

local s4 = {
	{
		-1.02,
		0.3,
		false
	},
	{
		-0.84,
		0.78,
		false
	},
	{
		-0.5,
		1.1,
		false
	},
	{
		-0.12,
		1.26,
		false
	},
	{
		0.3,
		1.18,
		false
	},
	{
		0.66,
		1,
		false
	},
	{
		0.96,
		0.66,
		false
	},
	{
		1.1,
		0.2,
		true
	},
	{
		-1.12,
		0.14,
		true
	},
	{
		0.1,
		0.9,
		false
	},
	{
		-0.3,
		0.66,
		false
	}
}

local function fn16(lg, a1, a2, a3, a4, a5, a6, a7)
	local v1 = 3 + a2 % 3
	local v2 = {}

	for i = 1, v1 do
		local v3 = a6 + (i - 1) / v1 * 2 * pi + (fn4(a2 * 9.1 + i) - 0.5) * 0.9
		local v4 = a5 * (0.75 + 0.5 * fn4(a2 * 4.3 + i))

		v2[i] = {
			cos(v3) * v4,
			sin(v3) * v4 * 0.9
		}
	end

	local function fn30(a8, a9)
		local v9

		for i2 = 1, v1 do
			local v10 = v2[i2]
			local v11 = v2[i2 % v1 + 1]
			local v12 = (v11[1] - v10[1]) * (a9 - v10[2]) - (v11[2] - v10[2]) * (a8 - v10[1])

			if v12 ~= 0 then
				local v13 = v12 > 0

				if v9 == nil then
					v9 = v13
				elseif v9 ~= v13 then
					return false
				end
			end
		end

		return true
	end

	local v5 = floor(a5 * 1.3 + 1)
	local v6
	local v7

	for j = -v5, v5 do
		for k = -v5, v5 do
			if fn30(k, j) then
				local v8 = not fn30(k - 1, j) or not fn30(k + 1, j) or not fn30(k, j - 1) or not fn30(k, j + 1)

				color(v8 and s1.cyan or s1.navy, a7 * (v8 and 0.95 or 0.85))
				fn5(lg, a1, a3 + k, a4 + j)

				if not v6 or j < v6 then
					v6, v7 = j, k
				end
			end
		end
	end

	if v6 then
		color(s1.cream, a7 * 0.85)
		fn5(lg, a1, a3 + v7, a4 + v6)
	end
end

function s3.shard_rift(a1, a2, a3, a4)
	local v1, v2, v3, v4, v5 = fn8(a2)

	if not v1 then
		return
	end

	local pixel = a2.pixel or 2
	local elapsed = a2.t or 0
	local v6 = moon_bolt.grid(v1, v2, pixel)

	if not a4 then
		local v7 = floor(v4 * 0.62 + 0.5)

		for i = -2 * v7, 2 do
			local v8 = (i + v7) / (v7 + 2)
			local v9 = floor((v3 - 2) * sqrt(max(0, 1 - v8 * v8)) * a3 + 0.5)

			if v9 > 0 then
				color(s1.navy, 0.55 * a3)
				fn6(a1, v6, -v9, -v9 + 1, i)
				fn6(a1, v6, v9 - 1, v9, i)
				color(s1.abyss, 0.62 * a3)
				fn6(a1, v6, -v9 + 2, v9 - 2, i)
			end
		end
	end

	if a3 <= 0 then
		return
	end

	local v10 = 0
	local v11 = -v4 * 0.5

	if a2.hit then
		v10, v11 = (a2.hit.x - v1) / pixel, (a2.hit.y - v2) / pixel
	end

	for j, item in ipairs(s4) do
		if item[3] == a4 then
			local v12 = item[1] * (v3 - 3)
			local v13 = -item[2] * v4
			local v14 = fn3(a3)
			local v15 = floor(v10 + (v12 - v10) * v14 + sin(elapsed * 1.1 + j) * 0.7 + 0.5)
			local v16 = floor(v11 + (v13 - v11) * v14 + sin(elapsed * 0.9 + j * 2.3) * 1.3 + 0.5)

			fn16(a1, v6, j, v15, v16, (3 + j % 3) * (0.4 + 0.6 * v14), elapsed * 0.3 * (j % 2 == 0 and 1 or -1) + j, min(1, a3 * 1.4))
		end
	end
end

local s5 = {
	rift_tear = function(a1)
		return {
			floor((-floor(a1 * 1.22 + 0.5) + 3) * 0.5 + 0.5)
		}, s1.cyan
	end,
	time_curtain = function(a1)
		return {
			-floor(a1 * 0.55 + 0.5)
		}, s1.gold
	end,
	prism_fault = function(a1, a2)
		return {
			-a1 - 3,
			a2 + 1
		}, s1.cyan
	end,
	shard_rift = function(a1)
		return {
			-floor(a1 * 0.5 + 0.5)
		}, s1.cyan
	end
}

local function fn17(lg, a1, a2)
	if not a1.openT or not a1.endT then
		return
	end

	local v1, v2, v3, v4, v5 = fn8(a1)

	if not v1 then
		return
	end

	local v6 = moon_bolt.grid(v1, v2, a1.pixel or 2)
	local v7, v8 = s5[a2](v4, v5)

	for i, item in ipairs(v7) do
		fn13(lg, v6, a1, item, v8)
	end
end

local function fn18(lg, a1, a2)
	if a2 <= 0.02 then
		return
	end

	for i = 1, 3 do
		local v1 = i == 1 and a1.a or i == 2 and a1.b or a1.c
		local pose = v1 and not v1.gone and v1.pose
		local v2 = pose and shadow_step.mask(pose)
		local v3 = M.slit(i == 1 and a1.owner or i == 2 and a1.target or a1.ally)

		if v2 and v3 > 0.02 then
			color(s1.cyan, 0.55 * a2 * v3)

			for j, ring in ipairs(reapers_dance.rings(v2)[1]) do
				shadow_step.rect(lg, pose, ring.c, ring.r)
			end
		end
	end
end

local function fn19(lg, a1)
	local v1 = M.haste(a1) * M.slit(a1.owner)^2
	local pose = a1.a and not a1.a.gone and a1.a.pose

	if v1 <= 0 or not pose then
		return
	end

	local trail = a1.trail or {}

	for i, item in ipairs({
		{
			2,
			3,
			s1.cyan,
			0.36
		},
		{
			4,
			6,
			s1.violet,
			0.22
		}
	}) do
		local v2 = trail[#trail - item[1] + 1]
		local pose2 = v2 and v2.pose or pose
		local v3 = shadow_step.mask(pose2)

		if v3 then
			local dx = pose2.dx or 2
			local dy = pose2.dy or 2
			local v4 = (dx < 0 and 1 or -1) * item[2] * abs(dx)

			color(item[3], item[4] * v1)

			for j, cell in ipairs(v3.cells) do
				lg.rectangle("fill", pose2.x0 + cell.c * dx + (dx < 0 and dx or 0) + v4, pose2.y0 + cell.r * dy, abs(dx), dy)
			end
		end
	end
end

local function fn20(a1)
	local style = a1.style

	return s3[style] and style or M.STYLE
end

M.GO, M.ARRIVE = 0.2, 0.28

local function fn21(valType, a1)
	if a1 and valType.allyHomeT and (not valType.homeT or not (valType.homeT < valType.allyHomeT)) then
		return valType.allyLeaveT, valType.allyHomeT
	end

	return valType.leaveT, valType.homeT
end

local function fn22(valType, elapsed, a1)
	local v1, v2 = fn21(valType, a1)

	if v2 and v2 <= elapsed then
		return fn3((elapsed - v2) / M.ARRIVE)
	end

	if v1 and v1 <= elapsed then
		return 1 - fn3((elapsed - v1) / M.GO)
	end

	if valType.homeA and valType.goT and elapsed >= valType.goT then
		return fn3((elapsed - valType.goT) / M.ARRIVE)
	end

	if valType.cutT and elapsed >= valType.cutT then
		return 1 - fn3((elapsed - valType.cutT) / M.GO)
	end

	return 1
end

function M.slit(a1)
	local valType = type(a1) == "table" and rawget(a1, "_dimensionalSlit") or nil

	if not valType or valType.finished then
		return 1
	end

	return fn22(valType, valType.t or 0, a1 == valType.ally)
end

function M.beginUnit(self)
	local v1 = M.slit(self)

	if v1 >= 0.999 then
		return
	end

	local lg = love.graphics
	local v2 = lg.transformPoint(self.x or 0, 0)
	local v3 = lg.transformPoint((self.x or 0) + 1, 0)
	local v4 = max(0, floor(v1 * 34 * abs(v3 - v2) + 0.5))
	local scissorX, scissorY, scissorW, scissorH = lg.getScissor()

	self._dimensionalSlitDraw = {
		x = scissorX,
		y = scissorY,
		w = scissorW,
		h = scissorH
	}

	lg.intersectScissor(floor(v2 + 0.5) - v4, -100000, v4 * 2, 200000)
end

function M.endUnit(self)
	local valType = type(self) == "table" and rawget(self, "_dimensionalSlitDraw") or nil

	if not valType then
		return
	end

	self._dimensionalSlitDraw = nil

	if valType.x then
		love.graphics.setScissor(valType.x, valType.y, valType.w, valType.h)
	else
		love.graphics.setScissor()
	end
end

local function fn23(lg, pixel, a1, a2, a3, a4, a5, a6)
	if a4 <= 0.01 then
		return
	end

	local v1 = moon_bolt.grid(a1, a2, pixel)
	local v2 = a6 and a6[1] or s1.violet
	local v3 = a6 and a6[2] or s1.cyan
	local v4 = a6 and a6[3] or s1.cream

	for i = 0, a3 do
		local sinA = sin(pi * min(1, (i + 0.5) / (a3 + 1)))
		local v5 = floor((fn4(floor((i + 400) / 3) * 2.7 + a5) - 0.5) * 1.6 + 0.5)
		local v6 = sinA > 0.5 and 1 or 0

		color(v2, 0.4 * a4 * sinA)
		fn5(lg, v1, v5 - v6 - 1, -i)
		fn5(lg, v1, v5 + v6 + 1, -i)

		if v6 > 0 then
			color(v3, 0.85 * a4 * sinA)
			fn5(lg, v1, v5 - 1, -i)
			fn5(lg, v1, v5 + 1, -i)
		end

		color(v4, 0.85 * a4 * sinA)
		fn5(lg, v1, v5, -i)

		if sinA > 0.7 and a4 > 0.6 then
			color(s1.white, s2 * sinA * fn3((a4 - 0.6) / 0.4))
			fn5(lg, v1, v5, -i)
		end
	end
end

local s6 = 0.3
local s7 = 0.3

local function fn24(valType, a1)
	if not a1 or not valType.cutT then
		return 1
	end

	local v1 = (a1 - valType.cutT) * require("src.game.combat").battle_speed.x1Share(rawget(_G, "battlefield"))

	return 0.35 + 0.65 * fn3((v1 - 0.34) / 0.66)
end

local function fn25(valType, elapsed, a1)
	local v1, v2 = fn21(valType, a1)
	local v3 = valType.homeA and valType.goT and elapsed >= valType.goT and (not a1 or valType.homeC ~= nil)
	local v4 = v3 and 1 - fn3((elapsed - valType.goT) / s7) or 0

	if v2 and v2 <= elapsed then
		return max(v4, (v1 and fn24(valType, v1) or 1) * (1 - fn22(valType, elapsed, a1)))
	end

	if v1 and v1 <= elapsed then
		return max(v4, s6 + (fn24(valType, v1) - s6) * fn3((elapsed - v1) / M.GO))
	end

	if v3 then
		return max(s6, v4)
	end

	if valType.cutT and elapsed >= valType.cutT then
		return 1 - fn22(valType, elapsed, a1)
	end

	return 0
end

local function fn26(valType, elapsed, a1)
	if not valType.awayA or not valType.goT or not (elapsed >= valType.goT) then
		return 0
	end

	local v1, v2 = fn21(valType, a1)
	local v3 = elapsed - valType.goT
	local v4 = fn3(v3 / 0.08) * (1 - fn3((v3 - 0.06) / s7))

	if v2 and v2 <= elapsed then
		return max(v4, fn24(valType, v1) * (1 - fn3((elapsed - v2) / M.ARRIVE)))
	end

	if v1 and v1 <= elapsed then
		return max(v4, fn24(valType, v1) * (1 - fn22(valType, elapsed, a1)))
	end

	return v4
end

local s8 = {
	"a",
	"b",
	"c"
}
local s9 = {
	b = "homeB",
	a = "homeA",
	c = "homeC"
}
local s10 = {
	b = "awayB",
	a = "awayA",
	c = "awayC"
}

local function fn27(lg, valType, a1)
	if not valType.cutT then
		return
	end

	local elapsed = valType.t or 0
	local pixel = valType.pixel or 2
	local v1 = max(18, floor((valType.hit and valType.hit.half or 26) * 2 / pixel + 4))

	for i, item in ipairs(s8) do
		local v2 = item == "c"
		local v3 = valType[s9[item]] or valType[item] and (not valType.homeA or v2 and valType.allyHomeT) and valType[item]
		local v4 = fn25(valType, elapsed, v2)

		if v3 and v4 > 0.01 then
			fn23(lg, pixel, v3.x, v3.y, v1, v4, (valType.seed or 0) + i * 13, a1)
		end

		local v5 = valType[s10[item]]
		local v6 = v5 and fn26(valType, elapsed, v2) or 0

		if v6 > 0.01 then
			fn23(lg, pixel, v5.x, v5.y, v1, v6, (valType.seed or 0) + i * 29, a1)
		end
	end
end

M.kit = {
	smooth = fn3,
	hash = fn4,
	color = color,
	cell = fn5,
	span = fn6,
	pocket = fn8,
	topOf = fn7,
	floorGlow = fn10,
	motes = fn11,
	seam = fn15,
	slitLine = fn23,
	slits = fn27,
	calmOf = fn24,
	slitAt = fn22,
	rims = fn18,
	WHITE_MAX = s2
}

local function fn28(a1)
	local v1 = rawget(M, "chrono")

	return v1 and v1.owns(a1) and v1 or nil
end

local function fn29(lg, a1)
	local v1 = fn28(a1)

	if v1 then
		return v1.groundParts(lg, a1)
	end

	if a1.part == "slash" or a1.part == "charge" then
		return
	end

	local v2 = M.open(a1)

	if v2 > 0 then
		s3[fn20(a1)](lg, a1, v2, false)
	end

	fn19(lg, a1)
end

function M.drawGround(bf)
	for i, item in ipairs(bf and bf.vfx or {}) do
		if item.kind == "dimensional_duel" and not item.finished and not item._spellEcho then
			local lg = love.graphics

			lg.push("all")
			lg.setShader()
			lg.setBlendMode("alpha")
			fn29(lg, item)
			lg.pop()
		end
	end
end

function M.hudFade(bf, a1, a2, a3, a4)
	local v1 = 1

	for i, item in ipairs(bf and bf.vfx or {}) do
		local awayA = item.awayA
		local awayB = item.awayB
		local awayC = item.awayC

		if item.kind == "dimensional_duel" and item.part == "duel" and not item.finished and awayA and awayB and item.goT then
			local elapsed = item.t or 0
			local v2 = fn3((elapsed - item.goT) / 0.25) * (item.homeT and 1 - fn3((elapsed - item.homeT) / 0.3) or 1)
			local v3 = min(awayA.x, awayB.x) - 30
			local v4 = max(awayA.x, awayB.x) + 30
			local v5 = max(awayA.y, awayB.y)

			if awayC then
				v3, v4, v5 = min(v3, awayC.x - 30), max(v4, awayC.x + 30), max(v5, awayC.y)
			end

			if v2 > 0 and v3 < a1 + a3 and a1 < v4 and v5 - 80 < a2 + a4 and a2 < v5 then
				v1 = min(v1, 1 - 0.7 * v2)
			end
		end
	end

	return v1
end

function M.draw(self)
	if not self or self.finished then
		return
	end

	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha")

	if self._spellEcho then
		fn29(lg, self)
	end

	local v1 = fn28(self)

	if v1 then
		v1.draw(lg, self)
	elseif self.part == "charge" then
		-- block empty
	elseif self.part == "slash" then
		fn9(lg, self)
	else
		local v2 = M.open(self)

		if v2 > 0 then
			s3[fn20(self)](lg, self, v2, true)
			fn18(lg, self, v2)
		end

		fn17(lg, self, fn20(self))
		fn27(lg, self)
	end

	lg.pop()
end

return M
