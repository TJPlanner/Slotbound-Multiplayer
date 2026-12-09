-- Submodule: src.ui.effects.heavens_judgment

local moon_bolt = require("src.ui.effects.moon_bolt")
local shadow_step = require("src.ui.effects.shadow_step")
local reapers_dance = require("src.ui.effects.reapers_dance")

local M = {
	LIFE = 1.1,
	STYLE = "halo_pillar",
	STYLES = {
		"halo_pillar",
		"judgment_sword",
		"seraph_wings",
		"divine_bolt"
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
	local function fn53(a2)
		return min(1, (tonumber(a1:sub(a2, a2 + 1), 16) + 0.25) / 255)
	end

	return {
		fn53(1),
		fn53(3),
		fn53(5)
	}
end

local s2 = {
	gold = fn1("F0E830"),
	bright = fn1("F7F757"),
	pale = fn1("DFC76F"),
	deep = fn1("B8B028"),
	white = fn1("FFFFFF"),
	wing = fn1("D8F8F8"),
	shade = fn1("98C0D0"),
	blue = fn1("4058C0"),
	sky = fn1("6098E8"),
	ink = fn1("2B2928")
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
	local sinA = sin(a1 * 12.9898 + 4.1414) * 43758.5453

	return sinA - floor(sinA)
end

local function fn5(a1, a2)
	love.graphics.setColor(a1[1], a1[2], a1[3], a2 or 1)
end

local function fn6(lg, a1, cosA, sinA)
	lg.rectangle("fill", a1.ox + (floor(cosA + 0.5) - 0.5) * a1.px, a1.oy + (floor(sinA + 0.5) - 0.5) * a1.px, a1.px, a1.px)
end

local function fn7(a1, a2, a3, a4, sinA)
	if a4 < a3 then
		return
	end

	a1.rectangle("fill", a2.ox + (a3 - 0.5) * a2.px, a2.oy + (sinA - 0.5) * a2.px, (a4 - a3 + 1) * a2.px, a2.px)
end

local function fn8(a1)
	return a1.style and M.LOOK[a1.style] and a1.style or M.STYLE
end

local function fn9(snapshot)
	return snapshot.releaseT and (snapshot.t or 0) - snapshot.releaseT or nil
end

local function fn10(snapshot)
	return snapshot.releaseT and 1 or fn2((snapshot.t or 0) / 0.45)
end

local function fn11(lg, snapshot)
	local pose = snapshot.a and not snapshot.a.gone and snapshot.a.pose
	local v1 = pose and shadow_step.mask(pose)

	if not v1 then
		return
	end

	local v3 = fn9(snapshot)
	local v4 = v3 and 1 - fn3((v3 - 0.05) / 0.4) or fn3((snapshot.t or 0) / 0.4)

	if v4 <= 0.01 then
		return
	end

	local v5 = reapers_dance.rings(v1)

	fn5(s2.pale, 0.3 * v4)

	for i2, item in ipairs(v5[2]) do
		shadow_step.rect(lg, pose, item.c, item.r)
	end

	fn5(s2.gold, 0.62 * v4)

	for i3, item2 in ipairs(v5[1]) do
		shadow_step.rect(lg, pose, item2.c, item2.r)
	end
end

local function fn12(snapshot)
	local pose = snapshot.a and snapshot.a.pose
	local v1 = pose and shadow_step.mask(pose)

	if not v1 then
		return nil
	end

	local v3

	for i2, cell in ipairs(v1.cells) do
		if cell.r == v1.top then
			v3 = v3 and (v3 + cell.c) * 0.5 or cell.c
		end
	end

	v3 = v3 or (v1.left + v1.right) * 0.5

	local dx = pose.dx or 2
	local dy = pose.dy or 2

	return pose.x0 + (v3 + 0.5) * dx, pose.y0 + v1.top * dy, abs(dx)
end

local function fn13(lg, snapshot)
	local v1, v3, v4 = fn12(snapshot)

	if not v1 then
		return
	end

	local v5 = moon_bolt.grid(v1, v3, v4)
	local elapsed = snapshot.t or 0
	local v6 = fn9(snapshot)

	if not v6 then
		for i2 = 1, 12 do
			local v7 = (elapsed - fn4(i2 * 3.7 + (snapshot.seed or 0)) * 0.3) / 0.18

			if v7 > 0 and v7 < 1 then
				local v8 = i2 / 12 * 2 * pi + fn4(i2) * 0.5
				local v9 = (1 - fn3(v7)) * (12 + 6 * fn4(i2 * 5.3))
				local sinA = sin(v7 * pi) * 0.9

				for i3 = 0, 2 do
					fn5(i2 % 3 == 0 and s2.white or s2.gold, sinA * (1 - i3 * 0.35) * (i2 % 3 == 0 and s1 or 1))
					fn6(lg, v5, cos(v8) * (v9 + i3), sin(v8) * (v9 + i3) * 0.8 + 4)
				end
			end
		end
	elseif v6 < 0.5 then
		local v10 = fn3(v6 / 0.08) * (1 - fn3((v6 - 0.1) / 0.38))
		local v11 = floor(36 + 30 * fn3(v6 / 0.15))

		for i4 = 0, v11 do
			local v12 = 1 - i4 / v11

			fn5(s2.gold, 0.55 * v10 * v12)
			fn6(lg, v5, -1, -i4)
			fn6(lg, v5, 1, -i4)
			fn5(s2.bright, 0.9 * v10 * v12)
			fn6(lg, v5, 0, -i4)

			if i4 < v11 * 0.4 then
				fn5(s2.white, s1 * v10 * v12)
				fn6(lg, v5, 0, -i4)
			end
		end
	end
end

local function fn14(lg, snapshot, a1)
	local v1 = snapshot.b

	if not v1 then
		return
	end

	local v3 = 2
	local v4 = fn9(snapshot)
	local v5 = v4 and 1 - fn3(v4 / 0.12) or fn3((snapshot.t or 0) / 0.12)

	if v5 <= 0.01 then
		return
	end

	local v6 = v4 and 1 or fn3(fn10(snapshot))
	local stage = snapshot.stage or 1
	local v7 = moon_bolt.grid(v1.cx or v1.x, v1.cy or v1.y - 20, v3)
	local v8 = (v1.half or 20) / v3

	for i2 = 1, stage do
		local v9 = i2 == 1 and 0 or i2 == 2 and -v8 * 0.7 or v8 * 0.55
		local v10 = v8 * (2.4 - 0.3 * i2) - v8 * 1.2 * v6
		local v11 = v10 * 0.32
		local v12 = (snapshot.t or 0) * (i2 % 2 == 0 and -0.6 or 0.6)
		local v13 = floor(v10 * 6)

		for i3 = 0, v13 do
			local v14 = i3 / v13 * 2 * pi + v12
			local cosA = cos(v14) * v10
			local sinA = sin(v14) * v11 + v9
			local v15 = v5 * (sin(v14) < 0 and 0.45 or 1)

			if a1 == "blades" then
				if i3 % floor(max(1, v13 / 8)) == 0 then
					local v16 = -cos(v14)
					local v17 = -sin(v14) * 0.32

					for i4 = 0, 3 do
						fn5(i4 == 0 and s2.white or s2.gold, v15 * (i4 == 0 and s1 or 0.9))
						fn6(lg, v7, cosA + v16 * i4, sinA + v17 * i4)
					end
				end
			elseif a1 == "feathers" then
				if i3 % 2 == 0 then
					fn5(s2.wing, v15 * 0.9)
					fn6(lg, v7, cosA, sinA)
					fn5(s2.shade, v15 * 0.7)
					fn6(lg, v7, cosA, sinA + 1)
				end
			else
				fn5(s2.gold, 0.95 * v15)
				fn6(lg, v7, cosA, sinA)
				fn5(s2.pale, 0.5 * v15)
				fn6(lg, v7, cosA, sinA + (sinA < v9 and -1 or 1))
			end
		end
	end
end

local s3 = {}

M.LOOK = s3

function s3.halo_pillar(lg, snapshot)
	fn14(lg, snapshot, "ring")

	local v1 = fn9(snapshot)
	local v3 = snapshot.b

	if not v1 or not v3 or not not snapshot.missed then
		return
	end

	local v4 = 2
	local stage = snapshot.stage or 1
	local v5 = moon_bolt.grid(v3.x, v3.y, v4)
	local v6 = fn3(v1 / 0.1)
	local v7 = fn3(v1 / 0.08) * (1 - fn3((v1 - 0.25) / 0.6))
	local v8 = 3 + stage
	local v9 = -floor(90 + 10 * stage)
	local v10 = floor(v9 * v6 + 0.5)

	for i2 = 0, -v10 do
		local v11 = -i2

		if v10 <= v11 then
			local v12 = 1 - i2 / -v9 * 0.6
			local v13 = v8 - (i2 > -v9 * 0.8 and 1 or 0)

			fn5(s2.gold, 0.5 * v7 * v12)
			fn7(lg, v5, -v13 - 1, v13 + 1, v11)
			fn5(s2.bright, 0.8 * v7 * v12)
			fn7(lg, v5, -v13 + 1, v13 - 1, v11)
			fn5(s2.white, s1 * v7 * v12)
			fn7(lg, v5, -max(0, v13 - 3), max(0, v13 - 3), v11)
		end
	end

	local v14 = floor((7 + 3 * stage) * fn3(v1 / 0.12))

	for i3 = -2, 2 do
		local v15 = floor(v14 * sqrt(max(0, 1 - (i3 / 2.5)^2)))

		fn5(s2.gold, 0.55 * v7)
		fn7(lg, v5, -v15, v15, i3)
	end

	for i4 = 1, 6 + 4 * stage do
		local v16 = (v1 - 0.1 - fn4(i4) * 0.3) / 0.7

		if v16 > 0 and v16 < 1 then
			fn5(i4 % 2 == 0 and s2.bright or s2.wing, sin(v16 * pi) * 0.9)
			fn6(lg, v5, (fn4(i4 * 7.3) - 0.5) * (v8 * 2 + 8), -v16 * 40 - 4)
		end
	end
end

function s3.judgment_sword(lg, snapshot)
	fn14(lg, snapshot, "blades")

	local v1 = fn9(snapshot)
	local v3 = snapshot.b

	if not v1 or not v3 or not not snapshot.missed then
		return
	end

	local v4 = 2
	local stage = snapshot.stage or 1
	local v5 = moon_bolt.grid(v3.x, v3.y, v4)
	local v6 = 1 + 0.25 * (stage - 1)
	local v7 = floor(30 * v6)
	local v8 = (1 - fn3(v1 / 0.12)) * 60
	local v9 = fn3(v1 / 0.06) * (1 - fn3((v1 - 0.35) / 0.5))
	local v10 = 2 - v8
	local v11 = v10 - v7

	for i2 = 0, v7 do
		local sinA = v10 - i2
		local v12 = i2 < 4 and floor(i2 / 2) or floor(2 * v6 + 0.5)

		fn5(s2.gold, 0.9 * v9)
		fn6(lg, v5, -v12 - 1, sinA)
		fn6(lg, v5, v12 + 1, sinA)
		fn5(s2.bright, 0.85 * v9)
		fn7(lg, v5, -v12, v12, sinA)

		if v12 > 0 then
			fn5(s2.white, s1 * v9)
			fn7(lg, v5, -v12 + 1, v12 - 1, sinA)
		end
	end

	local v13 = floor(6 * v6)

	fn5(s2.deep, 0.95 * v9)
	fn7(lg, v5, -v13, v13, v11 - 1)
	fn5(s2.gold, 0.95 * v9)
	fn7(lg, v5, -v13 + 1, v13 - 1, v11 - 2)
	fn5(s2.deep, 0.9 * v9)

	for i3 = 3, 7 do
		fn6(lg, v5, 0, v11 - i3)
	end

	fn5(s2.bright, 0.95 * v9)
	fn6(lg, v5, 0, v11 - 8)
	fn6(lg, v5, -1, v11 - 8)
	fn6(lg, v5, 1, v11 - 8)

	if v1 > 0.1 then
		local v14 = (v1 - 0.1) / 0.6

		for i4 = -1, 1, 2 do
			for i5 = 0, floor(6 + 4 * stage) do
				local v15 = i5 / (6 + 4 * stage)

				fn5(s2.gold, 0.7 * v9 * (1 - v15) * (1 - v14))
				fn6(lg, v5, i4 * (3 + i5 + v14 * 6), 1)
			end
		end
	end
end

function s3.seraph_wings(lg, snapshot)
	fn14(lg, snapshot, "feathers")

	local v1 = snapshot.b

	if not v1 or snapshot.missed then
		return
	end

	local v3 = 2
	local stage = snapshot.stage or 1
	local v4 = moon_bolt.grid(v1.cx or v1.x, v1.cy or v1.y - 20, v3)
	local v5 = fn9(snapshot)
	local v6 = v5 and 1 or fn3(fn10(snapshot))
	local v7 = v5 and 1 - fn3((v5 - 0.3) / 0.5) or fn3((snapshot.t or 0) / 0.15)

	if v7 <= 0.01 then
		return
	end

	local v8 = (v1.half or 20) / v3
	local v9 = 1 + 0.2 * (stage - 1)

	for i2 = -1, 1, 2 do
		local v10 = (1 - v6) * 16

		for i3 = 1, 5 do
			local v11 = (-0.7 + i3 * 0.28) * (1 - 0.45 * v6)
			local v12 = floor((10 + i3 * 2) * v9)
			local v13 = i2 * (v8 * 0.4 + v10)

			for i4 = 0, v12 do
				local cosA = v13 + i2 * cos(v11) * i4 * 0.9
				local sinA = -sin(v11) * i4 * 0.9 - 2 - i3
				local v14 = i4 > v12 - 3

				fn5(v14 and s2.shade or s2.wing, v7 * (v14 and 0.8 or 0.85))
				fn6(lg, v4, cosA, sinA)

				if i4 % 3 == 0 then
					fn5(s2.gold, v7 * 0.7)
					fn6(lg, v4, cosA, sinA + 1)
				end
			end
		end
	end

	if v5 then
		local v15 = fn3(v5 / 0.08) * (1 - fn3((v5 - 0.12) / 0.4))

		for i5 = -floor(v8 * 1.6), floor(v8 * 1.4) do
			fn5(s2.bright, 0.8 * v15)
			fn7(lg, v4, -1 - stage, 1 + stage, i5)
			fn5(s2.white, s1 * v15)
			fn7(lg, v4, -stage + 1, stage - 1, i5)
		end

		for i6 = 1, 6 + 3 * stage do
			local v16 = (v5 - fn4(i6) * 0.2) / 0.9

			if v16 > 0 and v16 < 1 then
				local v17 = i6 % 2 == 0 and 1 or -1
				local cosA2 = v17 * (v8 * 0.5 + v16 * (14 + fn4(i6 * 3) * 12))
				local sinA2 = -v8 + v16 * v16 * 24 + sin(v16 * 6 + i6) * 2

				fn5(s2.wing, sin(v16 * pi) * 0.9)
				fn6(lg, v4, cosA2, sinA2)
				fn6(lg, v4, cosA2 + v17, sinA2 + 1)
				fn5(s2.shade, sin(v16 * pi) * 0.8)
				fn6(lg, v4, cosA2 + 2 * v17, sinA2 + 2)
			end
		end
	end
end

function s3.divine_bolt(lg, snapshot)
	fn14(lg, snapshot, "ring")

	local v1 = fn9(snapshot)
	local v3 = snapshot.b

	if not v1 or not v3 or not not snapshot.missed then
		return
	end

	local v4 = 2
	local stage = snapshot.stage or 1
	local v5 = moon_bolt.grid(v3.x, v3.y, v4)
	local v6 = fn3(v1 / 0.06) * (1 - fn3((v1 - 0.2) / 0.5))
	local v7 = floor(v1 / 0.08)
	local v8 = -(90 + 10 * stage)
	local v9 = 0

	local function fn53(a1, a2, a3)
		local v12 = 0

		for sinA = v8, 0 do
			local v13 = (sinA - v8) / -v8

			if (sinA - v8) % 4 == 0 then
				v12 = (fn4(a1 + sinA * 1.7 + v7 * 13) - 0.5) * 8 * sin(pi * v13)
			end

			fn5(s2.gold, 0.7 * a3)
			fn7(lg, v5, floor(v12) - a2 - 1, floor(v12) + a2 + 1, sinA)
			fn5(s2.bright, 0.9 * a3)
			fn7(lg, v5, floor(v12) - a2, floor(v12) + a2, sinA)

			if a2 > 0 then
				fn5(s2.white, s1 * a3)
				fn6(lg, v5, floor(v12), sinA)
			end
		end
	end

	fn53(1, stage >= 2 and 1 or 0, v6)

	if stage >= 3 then
		fn53(7, 0, v6 * 0.6)
	end

	for i2 = -1, 1, 2 do
		for i3 = 1, 1 + stage do
			local v10 = floor((8 + 4 * stage) * fn3(v1 / 0.15))
			local v11 = 0

			for i4 = 0, v10 do
				if i4 % 3 == 0 then
					v11 = floor((fn4(i3 * 5 + i2 + i4 + v7 * 7) - 0.5) * 3)
				end

				fn5(i4 % 2 == 0 and s2.bright or s2.gold, 0.85 * v6 * (1 - i4 / max(1, v10)))
				fn6(lg, v5, i2 * (2 + i4), v11 + i3 - 1)
			end
		end
	end
end

local s4 = {
	solar_verdict = true,
	seraph_plumes = true,
	heaven_lances = true,
	sacred_sigil = true
}

M.NEW = s4

local s5

local function fn15()
	if s5 then
		return s5
	end

	local imgData = love.image.newImageData(64, 64)

	imgData:mapPixel(function(a1, a2)
		local v1 = (a1 + 0.5 - 32) / 32
		local v3 = (a2 + 0.5 - 32) / 32
		local v4 = max(0, 1 - sqrt(v1 * v1 + v3 * v3))

		return 1, 1, 1, v4 * v4
	end)

	s5 = love.graphics.newImage(imgData)

	s5:setFilter("linear", "linear")

	return s5
end

local function fn16(lg, cx, a1, a2, a3, a4, a5)
	if a5 <= 0.004 or a2 <= 0 then
		return
	end

	lg.setColor(a4[1], a4[2], a4[3], min(1, a5))
	lg.draw(fn15(), cx, a1, 0, a2 / 32, a3 / 32, 32, 32)
end

local s6

local function fn17(lg, a1, a2, a3, a4, a5, a6, a7, a8, a9)
	if a8 <= 0.004 and a9 <= 0.004 then
		return
	end

	local v1 = a3 - a1
	local v3 = a4 - a2
	local dist = sqrt(v1 * v1 + v3 * v3)

	if dist < 0.01 then
		return
	end

	s6 = s6 or love.graphics.newMesh(12, "triangles", "stream")

	local v4 = -v3 / dist
	local v5 = v1 / dist
	local v6 = a7[1]
	local v7 = a7[2]
	local v8 = a7[3]

	local function fn53(a10, a11, a12)
		return {
			a10,
			a11,
			0,
			0,
			v6,
			v7,
			v8,
			a12
		}
	end

	local v9 = fn53(a1 + v4 * a5, a2 + v5 * a5, 0)
	local v10 = fn53(a3 + v4 * a6, a4 + v5 * a6, 0)
	local v11 = fn53(a1 - v4 * a5, a2 - v5 * a5, 0)
	local v12 = fn53(a3 - v4 * a6, a4 - v5 * a6, 0)
	local v13 = fn53(a1, a2, min(1, a8))
	local v14 = fn53(a3, a4, min(1, a9))

	s6:setVertices({
		v9,
		v13,
		v10,
		v13,
		v14,
		v10,
		v13,
		v11,
		v14,
		v11,
		v12,
		v14
	})
	lg.setColor(1, 1, 1, 1)
	lg.draw(s6)
end

local function fn18(lg)
	lg.setBlendMode("add", "alphamultiply")
end

local function fn19(lg)
	lg.setBlendMode("alpha")
end

local function fn20(a1)
	return a1 and fn3(a1 / 0.08) * (1 - fn3((a1 - 0.1) / 0.35)) or 0
end

local function fn21(snapshot)
	return 0.85 + 0.15 * min(3, snapshot.stage or 1)
end

local function fn22(lg, cx, a1, a2, a3, a4)
	fn19(lg)
	fn16(lg, cx, a1, a2 * 1.6, a2 * 1.3, s2.pale, 0.42 * a3)
	fn16(lg, cx, a1, a2, a2 * 0.85, s2.wing, 0.55 * a3)
	fn18(lg)
	fn16(lg, cx, a1, a2 * 0.45, a2 * 0.4, s2.white, (a4 or 0.35) * a3)
	fn19(lg)
end

local function fn23(lg, a1, a2, a3, a4)
	if a4 <= 0.01 then
		return
	end

	fn19(lg)
	fn17(lg, a1, -60, a1, a2, a3 * 1.4, a3 * 1.8, s2.pale, 0, 0.5 * a4)
	fn17(lg, a1, -60, a1, a2, a3 * 0.7, a3, s2.wing, 0, 0.6 * a4)
	fn18(lg)
	fn17(lg, a1, -60, a1, a2, a3 * 0.22, a3 * 0.32, s2.white, 0, 0.4 * a4)
	fn19(lg)
end

local function fn24(lg, cx, a1, a2, a3, a4, a5, a6, a7, elapsed, a8)
	if a7 <= 0.01 or a4 <= a3 then
		return
	end

	fn19(lg)

	for i2 = 1, a2 do
		local v1 = (i2 / a2 + elapsed * (a8 or 0.05)) * 2 * pi
		local v3 = a3 + (a4 - a3) * (0.7 + 0.3 * sin(i2 * 2.3))

		fn17(lg, cx + cos(v1) * a3, a1 + sin(v1) * a3 * 0.8, cx + cos(v1) * v3, a1 + sin(v1) * v3 * 0.8, a5 * 0.5, a5, a6, a7, 0)
	end
end

local s7 = {
	["98C0D0"] = 2,
	D8F8F8 = 1
}
local proxy = setmetatable({}, {
	__mode = "k"
})

local function fn25(pose)
	local quad = pose and pose.quad
	local imageData = pose and pose.asset and pose.asset.imageData

	if not quad or not imageData then
		return nil
	end

	local v1 = proxy[quad]

	if v1 then
		return v1
	end

	local qx, qy, qw, qh = quad:getViewport()
	local list = {}

	for i2 = 0, qh - 1 do
		for i3 = 0, qw - 1 do
			local pxR, pxG, pxB, pxA = imageData:getPixel(qx + i3, qy + i2)

			if pxA > 0 and s7[("%02X%02X%02X"):format(floor(pxR * 255 + 0.5), floor(pxG * 255 + 0.5), floor(pxB * 255 + 0.5))] then
				list[#list + 1] = {
					c = i3,
					r = i2
				}
			end
		end
	end

	proxy[quad] = list

	return list
end

local s8 = {
	[2] = {
		20.5,
		13
	},
	[3] = {
		21,
		12
	},
	[4] = {
		20.5,
		11
	},
	[5] = {
		20.5,
		11
	},
	[6] = {
		20.5,
		9
	}
}

local function fn26(snapshot)
	local pose = snapshot.a and not snapshot.a.gone and snapshot.a.pose

	if not pose then
		return nil
	end

	local frame = s8[snapshot.a.frame or 0]

	if not frame then
		local v1 = shadow_step.mask(pose)

		if not v1 then
			return nil
		end

		frame = {
			(v1.left + v1.right) * 0.5 + 0.5,
			v1.top + 6
		}
	end

	local dx = pose.dx or 2
	local dy = pose.dy or 2

	return pose.x0 + frame[1] * dx, pose.y0 + frame[2] * dy, abs(dx)
end

local function fn27(lg, snapshot)
	local pose = snapshot.a and not snapshot.a.gone and snapshot.a.pose
	local v1 = pose and shadow_step.mask(pose)
	local elapsed = snapshot.t or 0
	local v3 = fn9(snapshot)
	local v4 = v3 and 1 - fn3((v3 - 0.05) / 0.45) or fn3(elapsed / 0.4)
	local cx, v5, v6 = fn26(snapshot)
	local v7 = v3 and 1 - fn3((v3 - 0.02) / 0.35) or fn3((elapsed - 0.08) / 0.35)

	if cx then
		fn22(lg, cx, v5, 10 + 12 * v7, v7)
	end

	if v1 and v4 > 0.01 then
		local v8 = reapers_dance.rings(v1)

		fn5(s2.pale, 0.4 * v4)

		for i2, item in ipairs(v8[2]) do
			shadow_step.rect(lg, pose, item.c, item.r)
		end

		fn5(s2.wing, 0.85 * v4)

		for i3, item2 in ipairs(v8[1]) do
			shadow_step.rect(lg, pose, item2.c, item2.r)
		end

		local v9 = fn25(pose)

		if v9 then
			fn18(lg)
			fn5(s2.white, 0.22 * v4)

			for i4, item3 in ipairs(v9) do
				shadow_step.rect(lg, pose, item3.c, item3.r)
			end

			fn19(lg)
		end
	end

	if not cx then
		return
	end

	if v3 then
		local v10 = fn3(v3 / 0.25)
		local v11 = v5 - v10 * (v5 + 60)

		fn19(lg)
		fn17(lg, cx, v11, cx, -60, 5 * v6, 3 * v6, s2.wing, 0.6 * (1 - v10), 0)
	else
		fn19(lg)
		fn17(lg, cx, v5, cx, -60, 4 * v6 * v7 + 1, 2 * v6, s2.pale, 0.55 * v7, 0)
		fn18(lg)
		fn17(lg, cx, v5, cx, -60, 1.2 * v6 * v7, 0.6 * v6, s2.white, 0.4 * v7, 0)
		fn19(lg)

		local v12 = moon_bolt.grid(cx, v5, v6)

		for i5 = 1, 14 do
			local v13 = ((elapsed - 0.05) * 1.5 + fn4(i5 * 3.1)) % 1
			local v14 = fn4(i5 * 7.3) * 2 * pi
			local v15 = (1 - fn3(v13)) * (14 + 8 * fn4(i5 * 5.9))
			local sinA = sin(v13 * pi) * v7

			fn5(i5 % 3 == 0 and s2.wing or s2.bright, 0.95 * sinA)
			fn6(lg, v12, cos(v14) * v15, sin(v14) * v15 * 0.8)
			fn5(s2.pale, 0.5 * sinA)
			fn6(lg, v12, cos(v14) * (v15 + 1.3), sin(v14) * (v15 + 1.3) * 0.8)
		end
	end
end

local function fn28(lg, a1, a2, a3, a4, a5, elapsed, a6)
	if a4 <= 0.01 or a2 < 1 then
		return
	end

	local v1 = max(24, floor(a2 * 8))
	local v3

	for i2 = 0, v1 - 1 do
		local v4 = i2 / v1 * 2 * pi
		local sinA = sin(v4)

		if sinA >= 0 == a5 then
			local cosA = floor(cos(v4) * a2 + 0.5)
			local sinA2 = floor(sinA * a3 + 0.5)
			local v5 = cosA * 997 + sinA2

			if v5 ~= v3 then
				v3 = v5

				local v6 = (i2 / v1 - elapsed * 0.3 + (a6 or 0)) % 1 < 0.1

				fn5(s2.deep, 0.75 * a4)
				fn6(lg, a1, cosA, sinA2 + 2)
				fn5(s2.gold, 0.95 * a4)
				fn6(lg, a1, cosA, sinA2 + 1)
				fn5(v6 and s2.white or s2.bright, (v6 and s1 or 0.95) * a4)
				fn6(lg, a1, cosA, sinA2)
			end
		end
	end
end

local s9 = {
	sacred_sigil = function(lg, snapshot, a1)
		local v1 = snapshot.b

		if not v1 then
			return
		end

		local elapsed = snapshot.t or 0
		local v3 = fn9(snapshot)
		local v4 = min(3, snapshot.stage or 1)
		local v5 = fn21(snapshot)
		local v6 = v3 and 1 - fn3((v3 - 0.45) / 0.55) or 1
		local v7 = fn20(v3)
		local v8 = v3 and fn3(v3 / 0.22) or 0

		if not a1 then
			fn24(lg, v1.cx, v1.cy, 12, 10, (64 + 14 * v4) * v8, 10, s2.pale, 0.55 * v6 * v8, elapsed, 0.035)
			fn16(lg, v1.x, v1.y, 56 * v5, 15 * v5, s2.pale, 0.55 * v6 * v8)
		end

		for i2 = 1, v4 do
			local v9 = v3 and 1 or fn3((elapsed - (i2 - 1) * 0.07) / 0.45)
			local v10 = (30 + 4 * i2) * (1 - v9) + (9 + 3 * i2) * v9
			local v11 = moon_bolt.grid(v1.x, v1.cy - 4 + (i2 - (v4 + 1) * 0.5) * 8 * 2, 2)
			local v12 = v3 and 1 - fn3((v3 - 0.2) / 0.4) or fn3(elapsed / 0.2)

			fn28(lg, v11, v10, v10 * 0.3, v12, a1, elapsed, i2 * 0.3)
		end

		if v3 and a1 then
			fn23(lg, v1.cx, v1.y + 4, 14 * v5, v6 * (0.5 + 0.5 * v7))
			fn22(lg, v1.cx, v1.cy, 30 * v5, v7, 0.3)

			local v13 = moon_bolt.grid(v1.cx, v1.y, 2)

			for i3 = 1, 10 + 3 * v4 do
				local v14 = (v3 * 0.8 + fn4(i3 * 2.7)) % 1
				local cosA = floor((fn4(i3 * 4.9) - 0.5) * 26 + 0.5)

				fn5(i3 % 3 == 0 and s2.white or s2.bright, (i3 % 3 == 0 and s1 or 0.9) * v6 * sin(v14 * pi))
				fn6(lg, v13, cosA, floor(-v14 * 44 + 0.5))
			end
		end
	end
}

local function fn29(lg, a1, cosA, a2, a3, a4, a5)
	if a4 <= 0.01 then
		return
	end

	a5 = a5 or 0

	for i2 = 4, a3 do
		fn5(s2.deep, 0.7 * a4)
		fn6(lg, a1, cosA - a5 - 1, a2 - i2)
		fn6(lg, a1, cosA + a5 + 1, a2 - i2)
		fn5(s2.wing, 0.95 * a4)
		fn7(lg, a1, cosA - a5, cosA + a5, a2 - i2)

		if i2 % 5 ~= 0 then
			fn5(s2.white, s1 * a4)
			fn6(lg, a1, cosA, a2 - i2)
		end
	end

	for i3 = 0, 3 do
		local v1 = floor((a5 + 1) * i3 / 3 + 0.5)

		fn5(s2.deep, 0.8 * a4)
		fn6(lg, a1, cosA - v1 - 1, a2 - i3)
		fn6(lg, a1, cosA + v1 + 1, a2 - i3)
		fn5(s2.gold, 0.97 * a4)
		fn7(lg, a1, cosA - v1, cosA + v1, a2 - i3)
	end

	fn5(s2.bright, 0.95 * a4)
	fn7(lg, a1, cosA - a5 - 2, cosA + a5 + 2, a2 - 4)
end

function s9.heaven_lances(lg, snapshot, a1)
	local v1 = snapshot.b

	if not v1 then
		return
	end

	local elapsed = snapshot.t or 0
	local v3 = fn9(snapshot)
	local v4 = min(3, snapshot.stage or 1)
	local v5 = fn21(snapshot)
	local v6 = 3 + 2 * v4
	local v7 = v3 and 1 - fn3((v3 - 0.5) / 0.5) or 1
	local v8 = moon_bolt.grid(v1.x, v1.y, 2)
	local v9 = fn20(v3)

	for i2 = 1, v6 do
		local v10 = (i2 - 0.5) / v6 * 2 * pi + 0.3
		local sinA = sin(v10)

		if sinA >= 0 == a1 then
			local v11 = v3 and 1 or fn3((elapsed - 0.05) / 0.4)
			local v12 = 34 * (1 - v11) + 16 * v11
			local cosA = cos(v10) * v12
			local v13 = sinA * v12 * 0.32
			local v14 = v3 and fn3((v3 - (i2 - 1) * 0.022) / 0.1) or 0
			local v15 = v13 - 62 * (1 - v14)
			local v16 = v3 and v7 or fn3((elapsed - 0.03 * i2) / 0.22)

			if v3 and v14 > 0 and v14 < 1 then
				fn17(lg, v8.ox + cosA * 2, v8.oy + (v15 - 44) * 2, v8.ox + cosA * 2, v8.oy + (v15 - 16) * 2, 1, 5, s2.wing, 0, 0.6 * v16)
			end

			fn16(lg, v8.ox + cosA * 2, v8.oy + (v15 - 9) * 2, 10, 26, s2.pale, 0.3 * v16)
			fn29(lg, v8, floor(cosA + 0.5), floor(v15 + 0.5), 18, v16, 0)

			if v14 >= 1 then
				fn16(lg, v8.ox + cosA * 2, v8.oy + v13 * 2, 16, 6, s2.pale, 0.6 * v7)
			end
		end
	end

	if a1 then
		local v17 = v3 and fn3((v3 - v6 * 0.022) / 0.1) or 0
		local v18 = v3 and v7 or fn3((elapsed - 0.15) / 0.25)
		local v19 = 4 - 70 * (1 - v17)
		local v20 = moon_bolt.grid(v1.cx, v1.y, 2)

		if v3 and v17 < 1 then
			fn17(lg, v1.cx, v20.oy + (v19 - 70) * 2, v1.cx, v20.oy + (v19 - 28) * 2, 2, 10, s2.wing, 0, 0.65 * v18)
		end

		fn16(lg, v1.cx, v20.oy + (v19 - 15) * 2, 16, 40, s2.pale, 0.35 * v18)
		fn29(lg, v20, 0, v19, 32, v18, 1)

		if v3 then
			fn16(lg, v1.x, v1.y, 60 * v5, 16 * v5, s2.pale, 0.6 * v7)
			fn22(lg, v1.cx, v1.cy, 30 * v5, v9, 0.3)
		end
	end
end

local function fn30(lg, a1, a2, a3, a4, a5, a6)
	a6 = a6 or 8

	local cosA = cos(a4)
	local sinA = sin(a4)

	for i2 = 0, a6 do
		local cosA2 = floor(a2 + cosA * i2 + 0.5)
		local sinA2 = floor(a3 + sinA * i2 + 0.5)
		local v1 = (i2 == 0 or i2 == a6) and 0 or 1

		fn5(s2.shade, 0.95 * a5)
		fn6(lg, a1, cosA2 - sinA * v1, sinA2 + cosA * v1)
		fn5(i2 < 2 and s2.white or s2.wing, (i2 < 2 and s1 or 0.95) * a5)
		fn6(lg, a1, cosA2, sinA2)
		fn5(s2.bright, 0.85 * a5)
		fn6(lg, a1, cosA2 + sinA * v1, sinA2 - cosA * v1)
	end
end

function s9.seraph_plumes(lg, snapshot, a1)
	local v1 = snapshot.b
	local elapsed = snapshot.t or 0
	local v3 = fn9(snapshot)
	local v4 = min(3, snapshot.stage or 1)
	local v5 = fn21(snapshot)
	local pose = snapshot.a and not snapshot.a.gone and snapshot.a.pose
	local v6 = pose and fn25(pose)

	if v6 and not a1 then
		local v7 = v3 and 1 - fn3((v3 - 0.15) / 0.55) or fn3(elapsed / 0.35)

		if v7 > 0.01 then
			local dx = pose.dx or 2
			local dy = pose.dy or 2
			local v8 = 20
			local v9 = 19

			for i2 = 1, 2 do
				local v10 = i2 == 1 and 2.8 or 2.1

				fn5(i2 == 1 and s2.pale or s2.wing, (i2 == 1 and 0.3 or 0.55) * v7)

				for i3, item in ipairs(v6) do
					local v11 = pose.x0 + (v8 + (item.c + 0.5 - v8) * v10) * dx
					local v12 = pose.y0 + (v9 + (item.r + 0.5 - v9) * v10 - 3) * abs(dy)

					lg.rectangle("fill", floor(v11 - abs(dx) * v10 * 0.5 + 0.5), floor(v12 - abs(dy) * v10 * 0.5 + 0.5), floor(abs(dx) * v10 + 0.5), floor(abs(dy) * v10 + 0.5))
				end
			end
		end
	end

	if not v1 then
		return
	end

	local v13 = moon_bolt.grid(v1.cx, v1.cy, 2)
	local v14 = 6 + 2 * v4
	local v15 = v3 and 1 - fn3((v3 - 0.4) / 0.5) or 1
	local v16 = fn20(v3)

	for i4 = 1, v14 do
		local v17 = v3 and 0 or elapsed * 1.2
		local v18 = (i4 - 0.5) / v14 * 2 * pi + v17
		local sinA = sin(v18)

		if sinA >= 0 == a1 then
			local v19 = v3 and 1 or fn3((elapsed - 0.05) / 0.42)
			local v20 = 36 * (1 - v19) + 14 * v19

			if v3 then
				v20 = v20 * (1 - fn3(v3 / 0.1))
			end

			local v21 = v3 and 1 - fn3(v3 / 0.12) or fn3((elapsed - 0.025 * i4) / 0.2)

			fn30(lg, v13, cos(v18) * v20, sinA * v20 * 0.45, v18 + pi, v21, 9)
		end
	end

	if v3 then
		if not not a1 then
			fn22(lg, v1.cx, v1.cy, 28 * v5, v16, 0.3)

			for i5 = 1, 5 + 2 * v4 do
				local v22 = v3 / 1.1
				local v23 = (fn4(i5 * 3.3) - 0.5) * 50 + sin(v3 * 3 + i5) * 3
				local v24 = -16 + v22 * 34 + (fn4(i5 * 5.1) - 0.5) * 14

				fn30(lg, v13, v23, v24, 0.9 + sin(v3 * 2 + i5) * 0.5, v15 * 0.85, 6)
			end
		else
			fn16(lg, v1.cx, v1.cy, 64 * v5, 52 * v5, s2.wing, 0.6 * v15)
			fn24(lg, v1.cx, v1.cy, 8 + 2 * v4, 8, (58 + 10 * v4) * fn3(v3 / 0.2), 9, s2.wing, 0.6 * v15, elapsed, -0.03)
		end
	end
end

function s9.solar_verdict(lg, snapshot, a1)
	local v1 = snapshot.b

	if not v1 then
		return
	end

	local elapsed = snapshot.t or 0
	local v3 = fn9(snapshot)
	local v4 = min(3, snapshot.stage or 1)
	local v5 = fn21(snapshot)
	local v6 = v3 and 1 or fn3((elapsed - 0.05) / 0.42)
	local v7 = v3 and fn3(v3 / 0.12) or 0
	local v8 = v1.cy - 70
	local cx = v1.cx
	local v9 = v8 + (v1.cy - v8) * v7
	local v10 = v3 and 1 - fn3((v3 - 0.45) / 0.55) or 1
	local v11 = fn20(v3)
	local v12 = (7 + v4) * v6 * (1 - 0.6 * v7)

	if not a1 then
		fn24(lg, cx, v9, 10 + 2 * v4, v12 * 2 + 4, (34 + 8 * v4) * v6 + 50 * v7, 10, s2.pale, 0.55 * v10 * v6, elapsed, 0.06)
		fn16(lg, cx, v9, v12 * 6 + 30, v12 * 6 + 30, s2.pale, 0.35 * v10 * v6)

		if v3 then
			fn16(lg, v1.x, v1.y, 60 * v5, 16 * v5, s2.pale, 0.6 * v10)
		end

		return
	end

	if not v3 or v3 < 0.14 then
		local v13 = moon_bolt.grid(cx, v9, 2)
		local v14 = floor(v12 + 0.5)

		for sinA = -v14 - 1, v14 + 1 do
			for cosA = -v14 - 1, v14 + 1 do
				local dist = sqrt(cosA * cosA + sinA * sinA)

				if dist <= v14 + 0.5 then
					local v15 = dist > v14 - 0.8 and s2.deep or dist > v14 - 2 and s2.gold or dist < v14 * 0.5 and s2.white or s2.bright

					fn5(v15, (v15 == s2.white and s1 or 0.97) * v6)
					fn6(lg, v13, cosA, sinA)
				end
			end
		end

		for i2 = 1, v4 do
			local v16 = v14 + 3 + i2 * 3

			for i3 = 0, 59 do
				local v17 = i3 / 60 * 2 * pi + elapsed * (i2 % 2 == 0 and -0.5 or 0.5)

				fn5(s2.bright, 0.8 * v6)
				fn6(lg, v13, cos(v17) * v16, sin(v17) * v16)
				fn5(s2.deep, 0.5 * v6)
				fn6(lg, v13, cos(v17) * (v16 + 1), sin(v17) * (v16 + 1))
			end
		end
	end

	if v3 then
		fn23(lg, v1.cx, v1.y + 2, 12 * v5, v10)
		fn22(lg, v1.cx, v1.cy, 32 * v5, v11, 0.32)
	end
end

local s10 = {
	holy_seal = true,
	heaven_blade = true,
	judgment_comets = true,
	archangel_avatar = true
}

for i in pairs(s10) do
	s4[i] = true
end

M.R3 = s10

local function fn31(lg, a1, a2, a3, a4, a5, distFn, distFn2, a6)
	if a6 <= 0.01 then
		return
	end

	for sinA = a4, a5 do
		for cosA = a2, a3 do
			if distFn(cosA, sinA) then
				if distFn(cosA - 1, sinA) and distFn(cosA + 1, sinA) and distFn(cosA, sinA - 1) and not not distFn(cosA, sinA + 1) then
					local v1, v3 = distFn2(cosA, sinA)

					fn5(v1, (v3 or 0.95) * a6)
				else
					fn5(s2.pale, 0.97 * a6)
				end

				fn6(lg, a1, cosA, sinA)
			elseif distFn(cosA - 1, sinA) or distFn(cosA + 1, sinA) or distFn(cosA, sinA - 1) or distFn(cosA, sinA + 1) then
				fn5(s2.deep, 0.85 * a6)
				fn6(lg, a1, cosA, sinA)
			end
		end
	end
end

local function fn32(a1, a2, a3, a4, a5, a6, a7)
	if a7 <= 0.01 or a3 < 2 then
		return
	end

	local v1 = a3 + a5 + 1

	local function distFn(a8, a9)
		local dist = sqrt(a8 * a8 + a9 * a9)

		if dist >= a3 - 1 and dist <= a3 + 1 then
			return true
		end

		if dist > a3 + 1 and dist <= a3 + 1 + a5 then
			local angle = math.atan2(a9, a8) / (2 * pi) * a4 - a6 * a4

			return abs(angle - floor(angle + 0.5)) < 0.12 * (1 - (dist - a3 - 1) / (a5 + 1)) + 0.02
		end

		return false
	end

	fn31(a1, a2, -v1 - 1, v1 + 1, -v1 - 1, v1 + 1, distFn, function(a8, a9)
		local dist = sqrt(a8 * a8 + a9 * a9)

		return dist > a3 + 1 and s2.bright or s2.white, dist > a3 + 1 and 0.95 or s1
	end, a7)
end

local function fn33(lg, a1, a2, a3, a4, a5, a6, a7)
	if a6 <= 0.01 or a3 < 0 then
		return
	end

	local v1 = moon_bolt.grid(a1, a2, 2)

	for i2 = 1, a4 do
		local v3 = -pi * (0.08 + 0.84 * fn4(i2 * 3.7 + (a7 or 0)))
		local v4 = a5 * (0.55 + 0.45 * fn4(i2 * 5.3))
		local v5 = min(1, a3 / 0.7)
		local cosA = cos(v3) * v4 * fn3(v5)
		local sinA = sin(v3) * v4 * fn3(v5) + v5 * v5 * 18
		local v6 = a6 * (1 - fn3((v5 - 0.45) / 0.55))

		for i3 = 0, 2 do
			local v7 = i3 * 1.3

			fn5(i3 == 0 and s2.white or i3 == 1 and s2.wing or s2.pale, (i3 == 0 and s1 or 0.9) * v6)
			fn6(lg, v1, cosA - cos(v3) * v7, sinA - sin(v3) * v7)
		end
	end
end

local function fn34(snapshot)
	local pose = snapshot.a and not snapshot.a.gone and snapshot.a.pose
	local v1 = pose and shadow_step.mask(pose)

	if not v1 then
		return nil
	end

	local dx = pose.dx or 2
	local dy = pose.dy or 2

	return pose.x0 + (v1.left + v1.right + 1) * 0.5 * dx, pose.y0 + (v1.top - 9) * abs(dy)
end

local function fn35(a1, snapshot)
	local cx, v1 = fn34(snapshot)

	if not cx then
		return
	end

	local elapsed = snapshot.t or 0
	local v3 = fn9(snapshot)
	local v4 = v3 and 1 - fn3((v3 - 0.1) / 0.5) or fn3(elapsed / 0.35)

	fn24(a1, cx, v1 + 18, 10, 6, 70 * v4, 10, s2.pale, 0.45 * v4, elapsed, 0.03)
	fn16(a1, cx, v1 + 18, 50 * v4, 44 * v4, s2.wing, 0.4 * v4)
end

local function fn36(a1, snapshot)
	local v1, v3 = fn34(snapshot)

	if not v1 then
		return
	end

	local elapsed = snapshot.t or 0
	local v4 = fn9(snapshot)
	local v5 = v4 and 1 - fn3((v4 - 0.1) / 0.5) or fn3(elapsed / 0.35)
	local v6 = moon_bolt.grid(v1, v3, 2)

	fn32(a1, v6, 4 + 3 * v5, 10, 3, elapsed * 0.12, v5)
end

local function fn37(a1)
	return function(a2, a3)
		local v1 = a2 / a1
		local v3 = -a3 / a1

		if v3 < 0 then
			return false
		end

		if v3 <= 44 then
			return (v3 < 9 and v3 * 3.6 / 9 or 3.6) >= abs(v1)
		end

		local v4 = abs(v1)

		if v3 <= 49 + 3.5 * (v4 / 13)^2 and v4 <= 13 then
			return v3 > 44
		end

		if v3 <= 57 then
			return v4 <= 1.6
		end

		return v1 * v1 + (v3 - 60)^2 <= 10
	end
end

local function fn38(a1)
	return function(a2, a3)
		local v1 = a2 / a1
		local v3 = -a3 / a1

		if v3 <= 44 then
			if v3 > 8 and v3 < 43 and abs(v1) < 0.7 then
				return s2.sky, 0.95
			end

			if v3 < 7 then
				return s2.white, s1
			end

			return abs(v1) < 1.8 and s2.white or s2.wing, abs(v1) < 1.8 and s1 or 0.95
		end

		if v3 <= 52.5 and abs(v1) > 1.6 then
			return v3 > 48 and s2.bright or s2.pale, 0.97
		end

		if v3 <= 57 then
			return s2.blue, 0.95
		end

		return v1 * v1 + (v3 - 60)^2 <= 2 and s2.white or s2.pale, 0.97
	end
end

local function fn39(a1, a2, a3, a4, a5, a6)
	local v1 = moon_bolt.grid(a2, a3, 2)
	local v3 = fn37(a4)
	local v4 = floor(-62 * a4)
	local v5 = a6 and floor(v4 + (1 - v4) * a6) or 1

	local function fn53(a7, a8)
		return a8 <= v5 and v3(a7, a8)
	end

	fn31(a1, v1, floor(-15 * a4), floor(15 * a4), v4 - 1, 1, a6 and fn53 or v3, fn38(a4), a5)
end

function s9.heaven_blade(lg, snapshot, a1)
	local v1 = snapshot.b

	if not v1 then
		return
	end

	local elapsed = snapshot.t or 0
	local v3 = fn9(snapshot)
	local v4 = min(3, snapshot.stage or 1)
	local v5 = fn21(snapshot)
	local v6 = 0.82 + 0.06 * v4
	local v7 = v1.cy - 34
	local v8 = v3 and fn3(v3 / 0.09) or 0
	local v9 = v7 + (v1.y + 6 - v7) * v8
	local v10 = v3 and fn3((v3 - 0.55) / 0.45) or 0
	local v11 = v3 and 1 - fn3((v3 - 0.6) / 0.4) or fn3(elapsed / 0.15)
	local v12 = v3 and 1 or fn3((elapsed - 0.02) / 0.38)
	local v13 = v9 - 46 * v6 * 2
	local v14 = fn20(v3)

	if not a1 then
		fn16(lg, v1.cx, v13, 60, 60, s2.wing, 0.35 * v11)
		fn24(lg, v1.cx, v13, 12, 8, 64 * v12, 9, s2.pale, 0.4 * v11 * (1 - v8 * 0.5), elapsed, 0.04)

		if v3 then
			fn24(lg, v1.cx, v1.cy, 14, 10, (100 + 20 * v4) * fn3(v3 / 0.2), 12, s2.pale, 0.55 * (1 - fn3((v3 - 0.4) / 0.5)), elapsed, 0.03)
			fn16(lg, v1.x, v1.y, 80 * v5, 20 * v5, s2.pale, 0.6 * (1 - fn3((v3 - 0.5) / 0.5)))
		end

		return
	end

	for i2 = 1, (v4 - 1) * 2 do
		local v15 = (i2 % 2 == 0 and 1 or -1) * (18 + 14 * floor((i2 - 1) / 2))
		local v16 = v3 and fn3((v3 + 0.04) / 0.09) or 0
		local v17 = v7 + 14 + (v1.y + 2 - v7 - 14) * v16

		fn39(lg, v1.cx + v15 * 2, v17 - v10 * 40, v6 * 0.5, v11 * 0.95, v12)
	end

	local v18 = moon_bolt.grid(v1.cx, v13 - v10 * 60, 2)

	fn32(lg, v18, 9, 12, 4, -elapsed * 0.08, v11 * v12)
	fn39(lg, v1.cx, v9 - v10 * 60, v6, v11, v12 < 1 and v12 or nil)

	if v3 then
		fn18(lg)
		fn17(lg, v1.cx, v13, v1.cx, v1.y, 6, 10, s2.white, 0.3 * v11, 0.45 * v11)
		fn19(lg)
		fn22(lg, v1.cx, v1.cy, 42 * v5, v14, 0.32)
		fn33(lg, v1.cx, v1.y - 6, v3, 10 + 4 * v4, 50 + 10 * v4, 1 - fn3((v3 - 0.3) / 0.5), 3)
	end
end

local function fn40(lg, a1, a2, a3, a4, a5, a6, a7, a8)
	if a5 <= 0.01 then
		return
	end

	local v1 = max(40, floor(a2 * 9))
	local v3

	for i2 = 0, v1 - 1 do
		local v4 = i2 / v1

		if v4 <= a8 then
			local v5 = v4 * 2 * pi - pi * 0.5
			local cosA = cos(v5)
			local sinA = sin(v5)

			for i3 = 0, a4 - 1 do
				local cosA2 = floor(cosA * (a2 - i3) + 0.5)
				local sinA2 = floor(sinA * (a3 - i3 * a3 / a2) + 0.5)

				fn5(i3 == 0 and s2.pale or i3 == a4 - 1 and s2.deep or s2.bright, 0.95 * a5)
				fn6(lg, a1, cosA2, sinA2)
			end
		end
	end

	for i4 = 1, a7 do
		local v6 = (i4 / a7 + a6) % 1

		if v6 <= a8 then
			local v7 = v6 * 2 * pi - pi * 0.5
			local v8 = a2 - a4 - 2
			local cosA3 = floor(cos(v7) * v8 + 0.5)
			local sinA3 = floor(sin(v7) * v8 * a3 / a2 + 0.5)

			fn5(s2.white, s1 * a5)
			fn6(lg, a1, cosA3, sinA3)
			fn5(s2.bright, 0.95 * a5)
			fn6(lg, a1, cosA3 - 1, sinA3)
			fn6(lg, a1, cosA3 + 1, sinA3)
			fn5(s2.deep, 0.7 * a5)
			fn6(lg, a1, cosA3, sinA3 + 1)
		end
	end
end

local function fn41(lg, a1, a2, a3, a4, a5)
	for i2 = 0, 1 do
		for i3 = 0, 2 do
			local v1 = (i3 / 3 + i2 / 6 + a5) * 2 * pi
			local v3 = ((i3 + 1) / 3 + i2 / 6 + a5) * 2 * pi
			local cosA = cos(v1) * a2
			local sinA = sin(v1) * a3
			local cosA2 = cos(v3) * a2
			local sinA2 = sin(v3) * a3
			local v4 = floor(max(abs(cosA2 - cosA), abs(sinA2 - sinA)) + 1)

			for i4 = 0, v4 do
				local v5 = i4 / v4

				fn5(s2.bright, 0.85 * a4)
				fn6(lg, a1, cosA + (cosA2 - cosA) * v5, sinA + (sinA2 - sinA) * v5)
			end
		end
	end
end

function s9.holy_seal(lg, snapshot, a1)
	local v1 = snapshot.b

	if not v1 then
		return
	end

	local elapsed = snapshot.t or 0
	local v3 = fn9(snapshot)
	local v4 = min(3, snapshot.stage or 1)
	local v5 = fn21(snapshot)
	local v6 = v3 and 1 or fn3((elapsed - 0.02) / 0.35)
	local v7 = v3 and 1 - fn3((v3 - 0.55) / 0.45) or fn3(elapsed / 0.12)
	local v8 = fn20(v3)
	local v9 = v1.cy - 76

	if not a1 then
		local v10 = moon_bolt.grid(v1.x, v1.y, 2)
		local v11 = 30 + 4 * v4

		fn16(lg, v1.x, v1.y, v11 * 2.6, v11 * 0.8, s2.pale, (0.35 + 0.3 * v8) * v7)

		for i2 = 1, v4 do
			fn40(lg, v10, v11 - (i2 - 1) * 7, (v11 - (i2 - 1) * 7) * 0.3, 2, v7 * (1 + 0.3 * v8), elapsed * (i2 % 2 == 0 and -0.06 or 0.06), 12, v6)
		end

		fn41(lg, v10, v11 - 7 * v4 - 2, (v11 - 7 * v4 - 2) * 0.3, v7 * v6, elapsed * 0.05)

		if v3 then
			fn24(lg, v1.cx, v9, 14, 12, 90 * fn3(v3 / 0.2), 12, s2.pale, 0.5 * (1 - fn3((v3 - 0.4) / 0.5)), elapsed, 0.03)
		end

		return
	end

	local v12 = moon_bolt.grid(v1.cx, v9, 2)
	local v13 = 16 + 3 * v4

	fn16(lg, v1.cx, v9, v13 * 4, v13 * 4, s2.wing, 0.45 * v7)
	fn40(lg, v12, v13, v13, 3, v7, -elapsed * 0.08, 8 + 2 * v4, v6)
	fn40(lg, v12, v13 - 6, v13 - 6, 2, v7, elapsed * 0.1, 6, v6)
	fn41(lg, v12, v13 - 9, v13 - 9, v7 * v6, -elapsed * 0.07)
	fn32(lg, v12, 3, 8, 2, elapsed * 0.2, v7 * v6)

	if not v3 then
		for i3 = 1, 8 do
			local v14 = i3 / 8 * 2 * pi + elapsed * 0.4
			local v15 = v1.x + cos(v14) * (30 + 4 * v4) * 2
			local v16 = v1.y + sin(v14) * (30 + 4 * v4) * 0.6

			fn17(lg, v15, v16, v15, v16 - 40 * v6, 3, 1, s2.pale, 0.5 * v7 * v6, 0)
		end
	end

	if v3 then
		local v17 = 1 - fn3((v3 - 0.45) / 0.5)

		fn19(lg)
		fn17(lg, v1.cx, v9, v1.cx, v1.y + 4, 26 * v5, 30 * v5, s2.pale, 0.55 * v17, 0.5 * v17)
		fn17(lg, v1.cx, v9, v1.cx, v1.y + 4, 13 * v5, 15 * v5, s2.wing, 0.7 * v17, 0.65 * v17)
		fn18(lg)
		fn17(lg, v1.cx, v9, v1.cx, v1.y + 4, 5 * v5, 6 * v5, s2.white, 0.4 * v17, 0.45 * v17)
		fn19(lg)
		fn22(lg, v1.cx, v1.cy, 40 * v5, v8, 0.3)
		fn33(lg, v1.x, v1.y - 4, v3, 12 + 4 * v4, 54, v17, 9)
	end
end

local function fn42(a1, snapshot, a2)
	local pose = snapshot.a and not snapshot.a.gone and snapshot.a.pose
	local v1 = pose and shadow_step.mask(pose)

	if not v1 or not (a2 > 0.01) then
		return
	end

	local v3 = 2
	local dx = pose.dx or 2
	local dy = pose.dy or 2
	local v4 = (v1.left + v1.right + 1) * 0.5
	local v5 = pose.x0 + v4 * dx
	local v6 = pose.y0 + (v1.bottom + 1) * abs(dy) + 2
	local v7 = abs(dx) * v3
	local opaque = shadow_step.opaque

	for i2, cell in ipairs(v1.cells) do
		local v8 = v5 + (pose.x0 + cell.c * dx + (dx < 0 and dx or 0) - v5) * v3
		local v9 = v6 + (pose.y0 + cell.r * abs(dy) - v6) * v3
		local v10 = not opaque(v1, cell.c - 1, cell.r) or not opaque(v1, cell.c + 1, cell.r) or not opaque(v1, cell.c, cell.r - 1) or not opaque(v1, cell.c, cell.r + 1)
		local v11 = (cell.r - v1.top) / max(1, v1.bottom - v1.top)

		if v10 then
			fn5(s2.deep, 0.9 * a2)
		elseif cell.ink then
			fn5(s2.bright, 0.9 * a2)
		else
			fn5(v11 < 0.3 and s2.wing or s2.pale, (v11 < 0.3 and 0.75 or 0.6) * a2 * (1 - 0.3 * v11))
		end

		a1.rectangle("fill", floor(v8 + 0.5), floor(v9 + 0.5), v7, abs(dy) * v3)
	end
end

local function fn43(lg, a1, a2, a3, a4)
	local v1 = floor(34 * a4)
	local v3 = moon_bolt.grid(a1.cx, a1.cy, 2)
	local v4 = fn3(a3 / 0.1)
	local v5 = fn3((a3 - 0.2) / 0.45)
	local v6 = fn3(a3 / 0.06) * (1 - v5)

	if v6 <= 0.01 then
		return
	end

	local v7 = -a2 * v1 * 0.7
	local v8 = v7 - a2 * v1 * 0.4
	local v9 = v1 * 0.9

	for sinA = -v1, v1 do
		if v4 >= (sinA + v1) / (2 * v1) then
			local v10 = sqrt(max(0, v1 * v1 - sinA * sinA))

			for cosA = floor(v7 - v10), floor(v7 + v10) do
				local v11 = v1 - sqrt((cosA - v7)^2 + sinA * sinA)
				local dist = sqrt((cosA - v8)^2 + sinA * sinA) - v9

				if v11 >= 0 and dist > 0 then
					local v12 = min(v11, dist)

					if v12 < 1 then
						fn5(s2.deep, 0.85 * v6)
					elseif v12 < 2 then
						fn5(s2.pale, 0.97 * v6)
					elseif v12 < 3.2 then
						fn5(s2.wing, 0.95 * v6)
					else
						fn5(s2.white, s1 * v6)
					end

					fn6(lg, v3, cosA, sinA)
				end
			end
		end
	end
end

function s9.archangel_avatar(lg, snapshot, a1)
	local elapsed = snapshot.t or 0
	local v1 = fn9(snapshot)
	local v3 = min(3, snapshot.stage or 1)
	local v4 = fn21(snapshot)
	local v5 = v1 and 1 - fn3((v1 - 0.2) / 0.5) or fn3(elapsed / 0.3)

	if not a1 then
		if snapshot.a and not snapshot.a.gone and snapshot.a.pose then
			local cx, v6 = fn34(snapshot)

			if cx then
				fn16(lg, cx, v6 + 30, 80, 90, s2.pale, 0.5 * v5)
				fn16(lg, cx, v6 + 20, 50, 60, s2.wing, 0.45 * v5)
			end
		end

		lg.push()

		local v7 = 1 - fn3(elapsed / 0.35)

		lg.translate(0, v7 * 12)
		fn42(lg, snapshot, v5)
		lg.pop()

		local v8 = snapshot.b

		if v1 and v8 then
			fn24(lg, v8.cx, v8.cy, 14, 10, (96 + 16 * v3) * fn3(v1 / 0.2), 12, s2.pale, 0.55 * (1 - fn3((v1 - 0.4) / 0.5)), elapsed, 0.03)
			fn16(lg, v8.x, v8.y, 80 * v4, 20 * v4, s2.pale, 0.55 * (1 - fn3((v1 - 0.5) / 0.5)))
		end

		return
	end

	local v9 = snapshot.b

	if v1 and v9 then
		local v10 = v9.x >= (snapshot.a and snapshot.a.x or 0) and 1 or -1

		fn43(lg, v9, v10, v1, v4 * (0.9 + 0.1 * v3))

		if v3 >= 2 then
			fn43(lg, v9, -v10, v1 - 0.1, v4 * 0.8)
		end

		fn22(lg, v9.cx, v9.cy, 40 * v4, fn20(v1), 0.3)
		fn33(lg, v9.cx, v9.cy, v1, 12 + 4 * v3, 56, 1 - fn3((v1 - 0.3) / 0.5), 5)
	end
end

local function fn44(lg, a1, a2, a3, a4, a5, a6, a7)
	if a6 <= 0.01 or a5 <= 0 then
		return
	end

	local v1 = a1 + (a3 - a1) * a5
	local v3 = a2 + (a4 - a2) * a5
	local v4 = a1 + (a3 - a1) * max(0, a5 - 0.8)
	local v5 = a2 + (a4 - a2) * max(0, a5 - 0.8)

	fn19(lg)
	fn17(lg, v4, v5, v1, v3, 1, 9 * a7, s2.pale, 0, 0.55 * a6)
	fn17(lg, v4, v5, v1, v3, 0.5, 4.5 * a7, s2.wing, 0, 0.7 * a6)
	fn18(lg)
	fn17(lg, v4, v5, v1, v3, 0.3, 1.6 * a7, s2.white, 0, 0.35 * a6)
	fn19(lg)

	local v6 = moon_bolt.grid(v1, v3, 2)
	local v7 = floor(2 * a7 + 0.5)

	for sinA = -v7 - 1, v7 + 1 do
		for cosA = -v7 - 1, v7 + 1 do
			local dist = sqrt(cosA * cosA + sinA * sinA)

			if dist <= v7 + 0.6 then
				fn5(dist > v7 - 0.5 and s2.pale or dist < v7 * 0.5 and s2.white or s2.wing, (dist < v7 * 0.5 and s1 or 0.97) * a6)
				fn6(lg, v6, cosA, sinA)
			elseif dist <= v7 + 1.4 then
				fn5(s2.deep, 0.7 * a6)
				fn6(lg, v6, cosA, sinA)
			end
		end
	end
end

function s9.judgment_comets(lg, snapshot, a1)
	local v1 = snapshot.b

	if not v1 then
		return
	end

	local elapsed = snapshot.t or 0
	local v3 = fn9(snapshot)
	local v4 = min(3, snapshot.stage or 1)
	local v5 = fn21(snapshot)
	local v6 = 1 + 2 * v4
	local cx = v1.cx - 50
	local v7 = v1.cy - 96
	local v8 = v3 and 1 - fn3((v3 - 0.5) / 0.4) or fn3((elapsed - 0.02) / 0.35)

	if not a1 then
		fn16(lg, cx, v7, 70, 50, s2.wing, 0.5 * v8)
		fn24(lg, cx, v7, 12, 10, 70 * v8, 10, s2.pale, 0.45 * v8, elapsed, 0.05)

		if v3 then
			fn24(lg, v1.cx, v1.cy, 14, 10, (96 + 16 * v4) * fn3((v3 - v6 * 0.045) / 0.2), 12, s2.pale, 0.5 * (1 - fn3((v3 - 0.5) / 0.5)), elapsed, 0.03)
			fn16(lg, v1.x, v1.y, 80 * v5, 20 * v5, s2.pale, 0.55 * (1 - fn3((v3 - 0.55) / 0.5)))
		end

		return
	end

	local v9 = moon_bolt.grid(cx, v7, 2)
	local v10 = floor(22 * v8 + 0.5)
	local v11 = floor(9 * v8 + 0.5)

	if v10 > 1 then
		fn31(lg, v9, -v11 - 1, v11 + 1, -v10 - 1, v10 + 1, function(a2, a3)
			local v19 = a3 / v10

			return abs(v19) <= 1 and abs(a2) <= v11 * (1 - v19 * v19)^0.8
		end, function(a2, a3)
			return abs(a2) < v11 * 0.4 and s2.white or s2.wing, abs(a2) < v11 * 0.4 and s1 or 0.9
		end, v8)
		fn32(lg, v9, floor(12 * v8 + 0.5), 12, 3, elapsed * 0.1, v8)
	end

	for i2 = 1, v6 do
		local v12 = i2 == v6
		local v13 = (i2 - 1) * 0.045
		local v14 = v3 and fn3((v3 - v13) / 0.12) or 0
		local v15 = v12 and 0 or (fn4(i2 * 3.1) - 0.5) * 40
		local v16 = v3 and 1 - fn3((v3 - v13 - 0.12) / 0.1) or 0

		fn44(lg, cx + v15 * 0.3, v7, v1.cx + v15, v1.cy + (v12 and 0 or (fn4(i2 * 7.7) - 0.5) * 16), v14, v16, v12 and 2.6 or 1.5)

		if v3 and v3 > v13 + 0.1 then
			local v17 = 1 - fn3((v3 - v13 - 0.1) / 0.3)

			fn16(lg, v1.cx + v15, v1.cy, 24, 20, s2.pale, 0.5 * v17)
		end
	end

	if v3 then
		local v18 = v3 - v6 * 0.045

		fn22(lg, v1.cx, v1.cy, 44 * v5, fn20(v18), 0.3)
		fn33(lg, v1.cx, v1.cy, v18, 12 + 4 * v4, 56, 1 - fn3((v18 - 0.3) / 0.5), 7)
	end
end

M.castBack, M.castFront = fn35, fn36

local s11 = 0.62
local s12 = {
	holy_descent = true,
	sun_judgment = true,
	halo_judgment = true,
	seraphic_wings = true
}

for j in pairs(s12) do
	s4[j] = true
end

M.R4 = s12

local s13 = "extern number mode;\nextern number time;\nextern number len;\nextern number seed;\nextern vec3 tint;\nvec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n  vec2 p = tc * 2.0 - 1.0;\n  if (mode < 0.5) {\n    float bx = p.x / 0.45;\n    float hx = p.x / 0.12;\n    float body = exp(-bx * bx);\n    float heart = exp(-hx * hx);\n    float y = tc.y * len;\n    float flow = 0.72 + 0.28 * sin(y / 21.0 - time * 8.0 + p.x * 3.0 + seed) * sin(y / 57.0 - time * 3.5);\n    float top = smoothstep(0.0, 0.4, tc.y);\n    vec3 col = mix(tint, vec3(1.0), heart * 0.85);\n    float a = (body * 0.8 * flow + heart * 0.45) * top * (1.0 - smoothstep(0.8, 1.0, abs(p.x)));\n    return vec4(col, a) * color;\n  }\n  float r = length(p);\n  float ang = atan(p.y, p.x);\n  if (mode < 1.5) {\n    float ray = pow(0.5 + 0.5 * cos(ang * 12.0 + time * 0.5 + sin(ang * 3.0 + seed) * 1.3), 7.0);\n    float ray2 = pow(0.5 + 0.5 * cos(ang * 7.0 - time * 0.3 + seed * 2.0), 12.0);\n    float fall = exp(-r * 2.4) * (1.0 - smoothstep(0.8, 1.0, r));\n    float cr = r / 0.17;\n    float core = exp(-cr * cr);\n    float sr = r / 0.45;\n    float soft1 = exp(-sr * sr);\n    vec3 col = mix(tint, vec3(1.0), clamp(core * 0.9 + 0.25 * ray, 0.0, 1.0));\n    float a = max(ray, ray2 * 0.75) * fall + core * 0.85 + soft1 * 0.4;\n    return vec4(col, min(a, 1.0)) * color;\n  }\n  if (mode < 2.5) {\n    float d = (r - 0.78) / 0.055;\n    float band = exp(-d * d);\n    float d2 = (r - 0.78) / 0.2;\n    float halo = exp(-d2 * d2) * 0.4;\n    float run = 0.55 + 0.45 * pow(0.5 + 0.5 * cos(ang * 2.0 - time * 2.6 + seed), 4.0);\n    vec3 col = mix(tint, vec3(1.0), band * 0.65 * run);\n    float a = (band * run + halo) * (1.0 - smoothstep(0.94, 1.0, r));\n    return vec4(col, a) * color;\n  }\n  // a wing: a few broad, overlapping feathers of light fanning up and out\n  // from its root (bottom left), their tips curving, soft all over\n  vec2 q = vec2(tc.x, 1.0 - tc.y) - vec2(0.04, 0.12);\n  float rr = length(q);\n  float an = atan(q.y, q.x) - 0.25 * rr;\n  float u = clamp((an + 0.1) / 1.5, 0.0, 1.0);\n  float f = u * 5.0;\n  float fi = floor(f);\n  float fr = f - fi;\n  float vane = exp(-((fr - 0.5) / 0.38) * ((fr - 0.5) / 0.38));\n  float lenf = 0.58 + 0.4 * sin(3.14159 * (fi + 0.5) / 5.0);\n  float along = rr / lenf;\n  float tip = 1.0 - smoothstep(0.7, 1.0, along);\n  float root = smoothstep(0.0, 0.15, rr);\n  float inside = smoothstep(-0.12, -0.02, an) * (1.0 - smoothstep(1.32, 1.42, an));\n  float shimmer = 0.85 + 0.15 * sin(along * 7.0 - time * 2.5 + fi);\n  float body = exp(-((rr - 0.25) / 0.35) * ((rr - 0.25) / 0.35));\n  vec3 col = mix(tint, vec3(1.0), 0.55 * (1.0 - along) + 0.25 * vane);\n  float a = (vane * 0.7 + body * 0.35) * tip * root * inside * shimmer;\n  return vec4(col, a) * color;\n}\n"
local s14
local s15

local function fn45()
	if s14 == nil then
		local ok, res = pcall(love.graphics.newShader, s13)

		s14 = ok and res or false
	end

	return s14 or nil
end

local function fn46()
	if s15 == nil then
		local ok, res = pcall(function()
			local imgData = love.image.newImageData(1, 1)

			imgData:setPixel(0, 0, 1, 1, 1, 1)

			return love.graphics.newImage(imgData)
		end)

		s15 = ok and res or false
	end

	return s15 or nil
end

local s16 = {
	1,
	0.9,
	0.55
}
local s17 = {
	1,
	0.82,
	0.42
}
local s18 = {
	0.86,
	0.97,
	1
}

local function fn47(a1, a2, cx, a3, a4, a5, a6, a7, a8, elapsed, a9, a10, a11)
	if a8 <= 0.004 or a4 <= 0 or a5 <= 0 then
		return
	end

	local v1 = fn45()
	local v3 = fn46()

	if not v1 or not v3 then
		fn16(a1, cx, a3, a4 * 0.5, a5 * 0.5, s2.bright, a8 * 0.6)

		return
	end

	pcall(function()
		v1:send("mode", a2)
		v1:send("time", elapsed or 0)
		v1:send("len", a5)
		v1:send("seed", a10 or 0)
		v1:send("tint", a7 or s16)
	end)
	a1.setBlendMode(a9 and "add" or "alpha", "alphamultiply")
	a1.setShader(v1)
	a1.setColor(1, 1, 1, min(1, a8))

	if a2 ~= 0 then
		a1.draw(v3, cx, a3, a6 or 0, a11 and -a4 or a4, a5, 0.5, 0.5)
	else
		a1.draw(v3, cx, a3, a6 or 0, a4, a5, 0.5, 0)
	end

	a1.setShader()
	a1.setBlendMode("alpha")
end

local function fn48(a1, cx, a2, a3, a4, elapsed, a5)
	local v1 = -40

	fn47(a1, 0, cx, v1, a3, a2 - v1, 0, a5 or s16, a4, elapsed, false, 1)
	fn47(a1, 0, cx, v1, a3 * 0.35, a2 - v1, 0, {
		1,
		1,
		1
	}, a4 * 0.55, elapsed, true, 2)
end

local function fn49(lg, a1, a2, a3, a4, a5, a6, elapsed, a7)
	if a6 <= 0.01 then
		return
	end

	for i2 = 1, a3 do
		local v1 = (elapsed * 0.6 + fn4(i2 * 3.3 + (a7 or 0))) % 1
		local cx = a1 + (fn4(i2 * 5.7 + (a7 or 0)) - 0.5) * a4 + sin(elapsed * 2 + i2) * 4
		local v3 = a2 - v1 * a5
		local v4 = a6 * sin(v1 * pi)

		fn16(lg, cx, v3, 7, 7, s2.bright, 0.5 * v4)
		fn18(lg)
		fn16(lg, cx, v3, 3, 3, s2.white, 0.5 * v4)
		fn19(lg)
	end
end

local function fn50(snapshot)
	local v1 = snapshot.a

	if v1 and not v1.gone and v1.mx then
		return v1.mx, v1.top - 6, v1.feet
	end

	local pose = snapshot.a and not snapshot.a.gone and snapshot.a.pose
	local v3 = pose and shadow_step.mask(pose)

	if not v3 then
		return nil
	end

	local dx = pose.dx or 2
	local dy = pose.dy or 2

	return pose.x0 + (v3.left + v3.right + 1) * 0.5 * dx, pose.y0 + (v3.top - 3) * abs(dy), pose.y0 + (v3.bottom + 1) * abs(dy)
end

local function fn51(a1, snapshot, a2)
	local cx, v1, v3 = fn50(snapshot)

	if not cx then
		return
	end

	local elapsed = snapshot.t or 0
	local v4 = fn9(snapshot)
	local v5 = v4 and 1 - fn3((v4 - 0.7) / 0.6) or fn3(elapsed / 0.35)

	if not a2 then
		fn16(a1, cx, (v1 + v3) * 0.5, 46, 52, s2.pale, 0.4 * v5)
		fn47(a1, 1, cx, (v1 + v3) * 0.5 - 4, 150 * v5, 150 * v5, 0, s16, 0.45 * v5, elapsed, false, 3)

		return
	end

	fn47(a1, 2, cx, v1 - 4, 40 + 10 * v5, 14 + 3 * v5, 0, s16, 0.9 * v5, elapsed, false, 1)

	local cx2 = cx
	local v6 = v1 + 6 + (v3 - v1 - 6) * 0.3
	local v7 = v4 and 1 - fn3((v4 - 0.2) / 0.5) or fn3((elapsed - 0.08) / (s11 - 0.05))

	fn47(a1, 1, cx2, v6, 60 * v7 + 10, 60 * v7 + 10, 0, s16, 0.9 * v7, elapsed, false, 5)

	if v4 then
		local v8 = fn3(v4 / 0.6)

		fn47(a1, 0, cx2, -40, 16 * (1 - v8 * 0.5), v6 - v8 * (v6 + 40) + 40, 0, s16, 0.7 * (1 - v8), elapsed, false, 6)
	else
		fn47(a1, 0, cx2, -40, 14 * v7 + 2, v6 + 40, 0, s16, 0.65 * v7, elapsed, false, 6)
	end
end

local s19 = {
	holy_descent = function(lg, snapshot, a1)
		local v1 = snapshot.b

		if not v1 then
			return
		end

		local elapsed = snapshot.t or 0
		local v3 = fn9(snapshot)
		local v4 = min(3, snapshot.stage or 1)
		local v5 = fn21(snapshot)
		local v6 = v3 and 1 - fn3((v3 - 1) / 0.8) or 1
		local v7 = fn20(v3)
		local v8 = v3 and 1 or fn3((elapsed - 0.02) / s11)

		if not a1 then
			fn47(lg, 1, v1.cx, v1.cy - 100, 60 + 80 * v8, 60 + 80 * v8, 0, s16, 0.55 * v8 * (v3 and 1 - fn3(v3 / 0.3) or 1), elapsed, false, 2)

			if v3 then
				fn47(lg, 1, v1.cx, v1.cy, (190 + 30 * v4) * fn3(v3 / 0.3), (170 + 30 * v4) * fn3(v3 / 0.3), 0, s16, 0.75 * v6, elapsed, false, 4)
				fn47(lg, 1, v1.cx, v1.cy, (280 + 40 * v4) * fn3(v3 / 0.5), (250 + 40 * v4) * fn3(v3 / 0.5), 0, s18, 0.45 * v6, -elapsed * 0.6, false, 14)
				fn47(lg, 2, v1.x, v1.y, (90 + 90 * fn3(v3 / 0.6)) * v5, (26 + 26 * fn3(v3 / 0.6)) * v5, 0, s16, 0.8 * v6, elapsed, false, 15)
				fn16(lg, v1.x, v1.y, 110 * v5, 26 * v5, s2.pale, 0.6 * v6)
			end
		end

		for i2 = 1, v4 do
			local v9 = v3 and 1 or fn3((elapsed - (i2 - 1) * 0.08) / s11)
			local v10 = (120 + 16 * i2) * (1 - v9) + (46 + 10 * i2) * v9
			local v11 = v1.cy - 6 + (i2 - (v4 + 1) * 0.5) * 14
			local v12 = v3 and 1 - fn3((v3 - 0.3) / 0.5) or fn3(elapsed / 0.2)

			if a1 then
				fn47(lg, 2, v1.cx, v11, v10, v10 * 0.3, 0, s16, 0.85 * v12, elapsed, false, i2)
			end
		end

		if v3 and a1 then
			fn48(lg, v1.cx, v1.y + 6, 80 * v5, v6 * (0.55 + 0.45 * v7), elapsed)
			fn18(lg)
			fn16(lg, v1.cx, v1.cy, 34 * v5, 34 * v5, s2.white, 0.4 * v7)
			fn19(lg)
			fn49(lg, v1.cx, v1.y, 16 + 4 * v4, 90, 120, v6, elapsed, 1)
		end
	end,
	seraphic_wings = function(lg, snapshot, a1)
		local elapsed = snapshot.t or 0
		local v1 = fn9(snapshot)
		local v3 = min(3, snapshot.stage or 1)
		local v4 = fn21(snapshot)

		if not a1 then
			local v5, v6, v7 = fn50(snapshot)

			if v5 then
				local v8 = v1 and 1 - fn3((v1 - 0.9) / 0.7) or fn3(elapsed / 0.35)
				local v9 = 0.35 + 0.65 * v8
				local v10 = (v6 + v7) * 0.5 - 2

				for i2 = -1, 1, 2 do
					fn47(lg, 3, v5 + i2 * 58 * v9, v10 - 30 * v9, 120 * v9, 110 * v9, i2 * 0.1, s16, 0.75 * v8, elapsed, false, i2, i2 < 0)
				end
			end
		end

		local v11 = snapshot.b

		if not v11 then
			return
		end

		local v12 = v1 and 1 - fn3((v1 - 0.95) / 0.8) or 1
		local v13 = fn20(v1)
		local v14 = v1 and 1 or fn3((elapsed - 0.02) / s11)
		local v15 = v1 and fn3(v1 / 0.14) or 0
		local v16 = v1 and 1 - fn3((v1 - 0.3) / 0.45) or v14

		if not a1 then
			for i3 = -1, 1, 2 do
				local v17 = 1 - 0.7 * v15

				fn47(lg, 3, v11.cx + i3 * 52 * v17, v11.cy - 24, 110 * (0.6 + 0.4 * v17), 104, i3 * (0.4 * (1 - v15) - 0.6 * v15), s16, 0.75 * v16, elapsed, false, i3 + 3, i3 < 0)
			end

			if v1 then
				fn47(lg, 1, v11.cx, v11.cy, (180 + 30 * v3) * fn3(v1 / 0.3), (160 + 30 * v3) * fn3(v1 / 0.3), 0, s18, 0.7 * v12, elapsed, false, 6)
				fn47(lg, 1, v11.cx, v11.cy, (260 + 40 * v3) * fn3(v1 / 0.5), (230 + 40 * v3) * fn3(v1 / 0.5), 0, s16, 0.4 * v12, -elapsed * 0.6, false, 18)
				fn16(lg, v11.x, v11.y, 100 * v4, 24 * v4, s2.wing, 0.55 * v12)
			end
		elseif v1 then
			fn18(lg)
			fn16(lg, v11.cx, v11.cy, 36 * v4, 36 * v4, s2.white, 0.42 * v13)
			fn19(lg)

			for i4 = 1, 6 + 2 * v3 do
				local v18 = v1 / 1.9
				local cx = v11.cx + (fn4(i4 * 3.3) - 0.5) * 110 + sin(v1 * 2.4 + i4) * 8
				local v19 = v11.cy - 40 + v18 * 60 + (fn4(i4 * 5.1) - 0.5) * 30

				fn47(lg, 0, cx, v19 - 10, 6, 22, 0.5 + sin(v1 * 2 + i4) * 0.5, s18, 0.8 * v12, elapsed, false, i4)
			end
		end
	end,
	halo_judgment = function(lg, snapshot, a1)
		local v1 = snapshot.b

		if not v1 then
			return
		end

		local elapsed = snapshot.t or 0
		local v3 = fn9(snapshot)
		local v4 = min(3, snapshot.stage or 1)
		local v5 = fn21(snapshot)
		local v6 = v3 and 1 - fn3((v3 - 1) / 0.8) or 1
		local v7 = fn20(v3)
		local v8 = v3 and 1 or fn3((elapsed - 0.02) / s11)
		local v9 = v3 and fn3(v3 / 0.1) or 0
		local v10 = v1.cy - 110 + (v1.cy - 60 - (v1.cy - 110)) * v8
		local v11 = v10 + (v1.y - v10) * v9
		local v12 = (150 - 70 * v9) * (0.9 + 0.1 * v4)

		if not a1 then
			fn47(lg, 1, v1.cx, v11, 120 + 60 * v8, 120 + 60 * v8, 0, s16, 0.45 * v8 * (1 - v9 * 0.5), elapsed, false, 8)

			if v3 then
				fn47(lg, 1, v1.cx, v1.cy, (200 + 30 * v4) * fn3(v3 / 0.3), (180 + 30 * v4) * fn3(v3 / 0.3), 0, s16, 0.7 * v6, elapsed, false, 9)
				fn47(lg, 1, v1.cx, v1.cy, (280 + 40 * v4) * fn3(v3 / 0.5), (250 + 40 * v4) * fn3(v3 / 0.5), 0, s18, 0.45 * v6, -elapsed * 0.6, false, 16)
				fn16(lg, v1.x, v1.y, 120 * v5, 28 * v5, s2.pale, 0.65 * v6)
			end
		end

		local v13 = v3 and 1 - fn3((v3 - 0.7) / 0.6) or fn3(elapsed / 0.2)

		for i2 = 1, v4 do
			local v14 = v12 * (1 - (i2 - 1) * 0.16)

			fn47(lg, 2, v1.cx, v11 - (i2 - 1) * 4, v14, v14 * (0.32 + 0.1 * (1 - v9)), 0, s16, (a1 and 0.55 or 0.9) * v13, elapsed, false, i2 * 2)
		end

		if v3 and a1 then
			fn48(lg, v1.cx, v1.y + 6, 70 * v5, v6 * (0.5 + 0.5 * v7), elapsed)
			fn18(lg)
			fn16(lg, v1.cx, v1.cy, 34 * v5, 34 * v5, s2.white, 0.4 * v7)
			fn19(lg)
			fn49(lg, v1.cx, v1.y, 16 + 4 * v4, 100, 130, v6, elapsed, 2)
		end
	end,
	sun_judgment = function(lg, snapshot, a1)
		local v1 = snapshot.b

		if not v1 then
			return
		end

		local elapsed = snapshot.t or 0
		local v3 = fn9(snapshot)
		local v4 = min(3, snapshot.stage or 1)
		local v5 = fn21(snapshot)
		local v6 = v3 and 1 or fn3((elapsed - 0.02) / s11)
		local v7 = v3 and fn3(v3 / 0.1) or 0
		local v8 = v1.cy - 90
		local cx = v1.cx
		local v9 = v8 + (v1.cy - v8) * v7
		local v10 = v3 and 1 - fn3((v3 - 1) / 0.8) or 1
		local v11 = fn20(v3)
		local v12 = (60 + 50 * v6 + 14 * v4) * (1 - 0.5 * v7)

		if not a1 then
			fn47(lg, 1, cx, v9, v12 * 2.2, v12 * 2.2, 0, s17, 0.55 * v6 * v10, elapsed, false, 11)

			if v3 then
				fn47(lg, 1, v1.cx, v1.cy, (230 + 30 * v4) * fn3(v3 / 0.3), (200 + 30 * v4) * fn3(v3 / 0.3), 0, s17, 0.75 * v10, elapsed, false, 12)
				fn47(lg, 1, v1.cx, v1.cy, (300 + 40 * v4) * fn3(v3 / 0.5), (260 + 40 * v4) * fn3(v3 / 0.5), 0, s18, 0.45 * v10, -elapsed * 0.6, false, 17)
				fn16(lg, v1.x, v1.y, 120 * v5, 28 * v5, s2.pale, 0.65 * v10)
			end

			return
		end

		if not v3 or v3 < 0.12 then
			fn47(lg, 1, cx, v9, v12, v12, 0, s17, 0.95 * v6, elapsed, false, 13)

			for i2 = 1, v4 do
				fn47(lg, 2, cx, v9, v12 * (1 + 0.28 * i2), v12 * (1 + 0.28 * i2), elapsed * 0.2 * i2, s17, 0.6 * v6, elapsed, false, i2)
			end

			fn18(lg)
			fn16(lg, cx, v9, v12 * 0.2, v12 * 0.2, s2.white, 0.45 * v6)
			fn19(lg)
		end

		if v3 then
			fn48(lg, v1.cx, v1.y + 6, 60 * v5, v10 * (0.4 + 0.6 * v11), elapsed, s17)
			fn18(lg)
			fn16(lg, v1.cx, v1.cy, 36 * v5, 36 * v5, s2.white, 0.42 * v11)
			fn19(lg)
			fn49(lg, v1.cx, v1.y, 16 + 4 * v4, 100, 130, v10, elapsed, 3)
		end
	end
}

for k, v in pairs(s19) do
	s9[k] = v
end

M.cast4 = fn51

local s20 = {
	absolute_descent = true,
	winged_dawn = true,
	celestial_court = true
}

for idx in pairs(s20) do
	s4[idx] = true
	s12[idx] = true
end

M.R5 = s20

local s21 = 0.5

local function fn52(a1, snapshot, a2)
	local cx, v1, v3 = fn50(snapshot)

	if not cx then
		return
	end

	local elapsed = snapshot.t or 0
	local v4 = fn9(snapshot)
	local v5 = v4 and 1 - fn3((v4 - 0.8) / 0.7) or fn3(elapsed / 0.3)
	local v6 = (v1 + v3) * 0.5

	if not a2 then
		for i2 = -1, 1, 2 do
			fn47(a1, 3, cx + i2 * 78 * (0.4 + 0.6 * v5), v6 - 44 * v5, 170 * (0.4 + 0.6 * v5), 150 * (0.4 + 0.6 * v5), i2 * 0.12, s16, 0.8 * v5, elapsed, false, i2 + 7, i2 < 0)
		end

		fn47(a1, 1, cx, v6 - 6, 230 * v5, 230 * v5, 0, s18, 0.4 * v5, -elapsed * 0.5, false, 19)

		return
	end

	fn47(a1, 2, cx, v1 - 8, 62 + 10 * v5, 20 + 3 * v5, 0, s16, 0.7 * v5, -elapsed, false, 21)
end

local s22 = {
	absolute_descent = function(lg, snapshot, a1)
		local v1 = snapshot.b

		if not v1 then
			return
		end

		local elapsed = snapshot.t or 0
		local v3 = fn9(snapshot)
		local v4 = min(3, snapshot.stage or 1)
		local v5 = fn21(snapshot) * 1.15
		local v6 = v3 and 1 - fn3((v3 - 1) / 0.8) or 1
		local v7 = fn20(v3)
		local v8 = v3 and 1 or fn3((elapsed - 0.02) / s21)
		local cx = v1.cx
		local v9 = v1.cy - 120

		if not a1 then
			fn47(lg, 1, cx, v9, 90 + 130 * v8, 90 + 130 * v8, 0, s16, 0.6 * v8 * (v3 and 1 - fn3((v3 - 0.2) / 0.5) or 1), elapsed, false, 22)
			fn47(lg, 2, cx, v9, 70 + 40 * v8, 24 + 12 * v8, 0, s16, 0.8 * v8 * (v3 and 1 - fn3((v3 - 0.2) / 0.5) or 1), elapsed, false, 23)

			if v3 then
				local v10 = fn3(v3 / 0.3)

				fn47(lg, 1, v1.cx, v1.cy, (230 + 40 * v4) * v10, (200 + 40 * v4) * v10, 0, s16, 0.8 * v6, elapsed, false, 24)
				fn47(lg, 1, v1.cx, v1.cy, (330 + 50 * v4) * fn3(v3 / 0.5), (290 + 50 * v4) * fn3(v3 / 0.5), 0, s18, 0.3 * v6, -elapsed * 0.6, false, 25)
				fn47(lg, 1, v1.cx, v1.cy, (150 + 30 * v4) * v10, (150 + 30 * v4) * v10, 0, s17, 0.6 * v6, elapsed * 1.4, false, 26)
				fn47(lg, 2, v1.x, v1.y, (110 + 130 * fn3(v3 / 0.6)) * v5, (30 + 34 * fn3(v3 / 0.6)) * v5, 0, s16, 0.85 * v6, elapsed, false, 27)
				fn16(lg, v1.x, v1.y, 140 * v5, 32 * v5, s2.pale, 0.65 * v6)
			end
		end

		for i2 = 1, v4 do
			local v11 = v3 and 1 or fn3((elapsed - (i2 - 1) * 0.07) / s21)
			local v12 = (150 + 20 * i2) * (1 - v11) + (56 + 12 * i2) * v11
			local v13 = v1.cy - 8 + (i2 - (v4 + 1) * 0.5) * 16
			local v14 = v3 and 1 - fn3((v3 - 0.3) / 0.5) or fn3(elapsed / 0.2)

			if a1 then
				fn47(lg, 2, v1.cx, v13, v12, v12 * 0.3, 0, s16, 0.9 * v14, elapsed, false, i2 + 30)
			end
		end

		if v3 and a1 then
			local v15 = fn3(v3 / 0.2)

			for i3 = -1, 1, 2 do
				local cx2 = v1.cx + i3 * 90 * (1 - v15)

				fn47(lg, 0, cx2, -40, 40 * v5, v1.y + 46, i3 * 0.25 * (1 - v15), s16, 0.55 * v6 * (1 - fn3((v3 - 0.4) / 0.4)), elapsed, false, i3 + 40)
			end

			fn48(lg, v1.cx, v1.y + 6, 110 * v5, v6 * (0.55 + 0.45 * v7), elapsed)
			fn18(lg)
			fn16(lg, v1.cx, v1.cy, 40 * v5, 40 * v5, s2.white, 0.42 * v7)
			fn19(lg)
			fn49(lg, v1.cx, v1.y, 24 + 4 * v4, 130, 150, v6, elapsed, 4)
		end
	end,
	celestial_court = function(lg, snapshot, a1)
		local v1 = snapshot.b

		if not v1 then
			return
		end

		local elapsed = snapshot.t or 0
		local v3 = fn9(snapshot)
		local v4 = min(3, snapshot.stage or 1)
		local v5 = fn21(snapshot) * 1.15
		local v6 = v3 and 1 - fn3((v3 - 1) / 0.8) or 1
		local v7 = fn20(v3)
		local v8 = v3 and 1 or fn3((elapsed - 0.02) / s21)
		local v9 = v3 and fn3(v3 / 0.22) or 0

		for i2 = 1, 8 do
			local v10 = (i2 - 0.5) / 8 * 2 * pi + elapsed * 0.15
			local sinA = sin(v10)

			if sinA >= 0 == a1 then
				local v11 = 78 * (1 - v9)
				local cx = v1.cx + cos(v10) * v11
				local v12 = v1.y + sinA * v11 * 0.3
				local v13 = 170 * v8
				local v14 = (v3 and 1 - fn3((v3 - 0.15) / 0.35) or fn3(elapsed / 0.2)) * (a1 and 1 or 0.8)

				fn47(lg, 0, cx, v12 - v13, 22, v13 + 4, 0, s16, 0.7 * v14, elapsed, false, i2 + 50)
				fn16(lg, cx, v12, 26, 8, s2.pale, 0.6 * v14)
			end
		end

		local v15 = v1.cy - 110 + 70 * (v3 and fn3(v3 / 0.15) or 0)
		local v16 = v3 and 1 - fn3((v3 - 0.2) / 0.5) or v8

		for i3 = 1, 3 do
			local v17 = (120 - i3 * 18) * (0.6 + 0.4 * v8)

			fn47(lg, 2, v1.cx, v15 - (i3 - 2) * 10, v17, v17 * 0.32, 0, s16, (a1 and 0.55 or 0.85) * v16, elapsed * (i3 % 2 == 0 and -1 or 1), false, i3 + 60)
		end

		if not a1 then
			fn47(lg, 1, v1.cx, v15, 160 * v8, 160 * v8, 0, s16, 0.5 * v16, elapsed, false, 64)

			if v3 then
				fn47(lg, 1, v1.cx, v1.cy, (250 + 40 * v4) * fn3(v3 / 0.3), (220 + 40 * v4) * fn3(v3 / 0.3), 0, s16, 0.8 * v6, elapsed, false, 65)
				fn47(lg, 1, v1.cx, v1.cy, (340 + 50 * v4) * fn3(v3 / 0.5), (300 + 50 * v4) * fn3(v3 / 0.5), 0, s18, 0.3 * v6, -elapsed * 0.6, false, 66)
				fn47(lg, 2, v1.x, v1.y, (130 + 120 * fn3(v3 / 0.6)) * v5, (36 + 30 * fn3(v3 / 0.6)) * v5, 0, s16, 0.85 * v6, elapsed, false, 67)
			end

			return
		end

		if v3 then
			fn48(lg, v1.cx, v1.y + 6, 120 * v5, v6 * (0.55 + 0.45 * v7), elapsed)
			fn18(lg)
			fn16(lg, v1.cx, v1.cy, 40 * v5, 40 * v5, s2.white, 0.42 * v7)
			fn19(lg)
			fn49(lg, v1.cx, v1.y, 24 + 4 * v4, 140, 150, v6, elapsed, 5)
		end
	end,
	winged_dawn = function(lg, snapshot, a1)
		local v1 = snapshot.b

		if not v1 then
			return
		end

		local elapsed = snapshot.t or 0
		local v3 = fn9(snapshot)
		local v4 = min(3, snapshot.stage or 1)
		local v5 = fn21(snapshot) * 1.15
		local v6 = v3 and 1 or fn3((elapsed - 0.02) / s21)
		local v7 = v3 and fn3(v3 / 0.12) or 0
		local v8 = v1.cy - 110
		local cx = v1.cx
		local v9 = v8 + (v1.cy - v8) * v7
		local v10 = v3 and 1 - fn3((v3 - 1) / 0.8) or 1
		local v11 = fn20(v3)
		local v12 = (80 + 60 * v6 + 18 * v4) * (1 - 0.5 * v7)

		if not a1 then
			local v13 = v3 and 1 + 0.6 * fn3(v3 / 0.3) or 1
			local v14 = v3 and 1 - fn3((v3 - 0.3) / 0.6) or v6

			for i2 = -1, 1, 2 do
				fn47(lg, 3, cx + i2 * v12 * 0.55 * v13, v9 - v12 * 0.25, v12 * 1.3 * v13, v12 * 1.1, i2 * 0.1, s17, 0.8 * v14, elapsed, false, i2 + 70, i2 < 0)
			end

			fn47(lg, 1, cx, v9, v12 * 2.4, v12 * 2.4, 0, s17, 0.55 * v6 * v10, elapsed, false, 71)

			if v3 then
				fn47(lg, 1, v1.cx, v1.cy, (260 + 40 * v4) * fn3(v3 / 0.3), (230 + 40 * v4) * fn3(v3 / 0.3), 0, s17, 0.8 * v10, elapsed, false, 72)
				fn47(lg, 1, v1.cx, v1.cy, (350 + 50 * v4) * fn3(v3 / 0.5), (310 + 50 * v4) * fn3(v3 / 0.5), 0, s18, 0.3 * v10, -elapsed * 0.6, false, 73)
				fn47(lg, 2, v1.x, v1.y, (130 + 120 * fn3(v3 / 0.6)) * v5, (36 + 30 * fn3(v3 / 0.6)) * v5, 0, s17, 0.85 * v10, elapsed, false, 74)
			end

			return
		end

		if not v3 or v3 < 0.14 then
			fn47(lg, 1, cx, v9, v12, v12, 0, s17, 0.95 * v6, elapsed, false, 75)

			for i3 = 1, v4 + 1 do
				fn47(lg, 2, cx, v9, v12 * (1 + 0.25 * i3), v12 * (1 + 0.25 * i3), elapsed * 0.2 * i3, s17, 0.6 * v6, elapsed, false, i3 + 76)
			end

			fn18(lg)
			fn16(lg, cx, v9, v12 * 0.22, v12 * 0.22, s2.white, 0.45 * v6)
			fn19(lg)
		end

		if v3 then
			fn48(lg, v1.cx, v1.y + 6, 100 * v5, v10 * (0.45 + 0.55 * v11), elapsed, s17)
			fn18(lg)
			fn16(lg, v1.cx, v1.cy, 40 * v5, 40 * v5, s2.white, 0.42 * v11)
			fn19(lg)
			fn49(lg, v1.cx, v1.y, 24 + 4 * v4, 140, 150, v10, elapsed, 6)
		end
	end
}

for k2, v2 in pairs(s22) do
	s9[k2] = v2
end

M.dominionCast = fn52
M.NEWLOOK = s9

function M.drawGround(bf)
	for i2, item in ipairs(bf and bf.vfx or {}) do
		if item.kind == "heavens_judgment" and not item.finished and not item._spellEcho and s4[item.style] then
			local lg = love.graphics

			lg.push("all")
			lg.setShader()
			lg.setBlendMode("alpha")

			if M.R3[item.style] then
				M.castBack(lg, item)
			end

			if M.R4[item.style] then
				M.cast4(lg, item, false)
			end

			if M.R5[item.style] then
				M.dominionCast(lg, item, false)
			end

			s9[item.style](lg, item, false)
			lg.pop()
		end
	end
end

function M.draw(snapshot)
	if not snapshot or snapshot.finished then
		return
	end

	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha")

	if s4[snapshot.style] then
		if snapshot._spellEcho then
			s9[snapshot.style](lg, snapshot, false)
		end

		s9[snapshot.style](lg, snapshot, true)

		if not M.R4[snapshot.style] then
			fn27(lg, snapshot)
		else
			M.cast4(lg, snapshot, true)
		end

		if M.R5[snapshot.style] then
			M.dominionCast(lg, snapshot, true)
		end

		if M.R3[snapshot.style] then
			M.castFront(lg, snapshot)
		end
	else
		fn11(lg, snapshot)
		fn13(lg, snapshot)
		s3[fn8(snapshot)](lg, snapshot)
	end

	lg.pop()
end

function M.warm()
	fn45()
	fn46()
end

return M
