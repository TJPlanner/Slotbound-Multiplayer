-- Submodule: src.ui.effects.self_destruct

local M = {}

M.STYLE = "blaze"
M.STYLES = {
	"plain",
	"blaze",
	"chain",
	"plume",
	"shock"
}
M.DUR = {
	shock = 0.74,
	plume = 0.9,
	chain = 0.72,
	blaze = 0.66
}

local floor = math.floor
local max = math.max
local min = math.min
local sin = math.sin
local cos = math.cos
local pi = math.pi
local abs = math.abs
local sqrt = math.sqrt
local s1 = 2
local s2 = 0.55

local function fn1(a1)
	local function fn11(a2)
		return min(1, (tonumber(a1:sub(a2, a2 + 1), 16) + 0.25) / 255)
	end

	return {
		fn11(1),
		fn11(3),
		fn11(5)
	}
end

local s3 = {
	deep = fn1("F2690F"),
	fire = fn1("FF8A1C"),
	flame = fn1("FFE033"),
	hot = fn1("FFF2A6"),
	ember = fn1("F27326"),
	smoke = fn1("8C757A"),
	smokeD = fn1("665259"),
	scorch = fn1("3D2B2E")
}

M.P = s3

local function fn2(a1)
	return max(0, min(1, a1))
end

local function fn3(a1)
	a1 = fn2(a1)

	return 1 - (1 - a1) * (1 - a1)
end

local function fn4(a1, a2)
	local sinA = sin(a1 * 12.9898 + (a2 or 0) * 78.233 + 4.1414) * 43758.5453

	return sinA - floor(sinA)
end

local s4

local function fn5(a1, a2, a3, a4, a5, a6)
	if (a6 or 1) <= 0 then
		return
	end

	s4.setColor(a5[1], a5[2], a5[3], min(1, a6 or 1))
	s4.rectangle("fill", a1 + a3 * s1, a2 + a4 * s1, s1, s1)
end

local function fn6(a1, a2, a3, a4, a5, a6, a7)
	if a5 < 0 or (a7 or 1) <= 0 then
		return
	end

	s4.setColor(a6[1], a6[2], a6[3], min(1, a7 or 1))

	local v1 = a5 * a5 + 0.5

	for i = -a5, a5 do
		local v2 = floor(sqrt(max(0, v1 - i * i)))

		s4.rectangle("fill", a1 + (a3 - v2) * s1, a2 + (a4 + i) * s1, (2 * v2 + 1) * s1, s1)
	end
end

local function fn7(a1, a2, a3, a4, a5, a6)
	if a3 < 1 or (a6 or 1) <= 0 then
		return
	end

	s4.setColor(a5[1], a5[2], a5[3], min(1, a6 or 1))

	local seen = {}

	local function fn11(a7, a8)
		local v3 = a7 * 4096 + a8

		if not seen[v3] then
			seen[v3] = true

			s4.rectangle("fill", a1 + a7 * s1, a2 + a8 * s1, s1, s1)
		end
	end

	a4 = max(0.5, a4)

	for i = -floor(a3 + 0.5), floor(a3 + 0.5) do
		local v1 = floor(a4 * sqrt(max(0, 1 - (i / a3)^2)) + 0.5)

		fn11(i, v1)
		fn11(i, -v1)
	end

	for j = -floor(a4 + 0.5), floor(a4 + 0.5) do
		local v2 = floor(a3 * sqrt(max(0, 1 - (j / a4)^2)) + 0.5)

		fn11(v2, j)
		fn11(-v2, j)
	end
end

local function fn8(a1, a2, a3, a4, a5, a6)
	local function fn11(a7)
		return floor(a7 * a4 + 0.5)
	end

	local v1 = a6 or s3.hot

	if a3 < 0.16666666666666666 then
		local v2 = fn2(a3 * 6)
		local v3 = max(1, floor(1 + v2 * fn11(3)))

		fn6(a1, a2, 0, 0, v3, s3.fire, v2)
		fn6(a1, a2, 0, 0, max(0, v3 - 1), s3.flame, v2)
		fn6(a1, a2, 0, 0, max(0, v3 - 2), v1, s2 * v2 * a5)
	elseif a3 < 0.3333333333333333 then
		fn6(a1, a2, 0, 0, fn11(6), s3.deep)
		fn6(a1, a2, 0, 0, fn11(4), s3.flame)
		fn6(a1, a2, 0, 0, fn11(2), v1, s2 * a5)

		for i, item in ipairs({
			{
				-1,
				0
			},
			{
				1,
				0
			},
			{
				0,
				-1
			},
			{
				0,
				1
			}
		}) do
			fn5(a1, a2, item[1] * fn11(7), item[2] * fn11(7), s3.fire)
		end
	elseif a3 < 0.5 then
		local v4 = {
			{
				0,
				0,
				6
			},
			{
				-4,
				-3,
				5
			},
			{
				4,
				-3,
				5
			},
			{
				-4,
				3,
				5
			},
			{
				4,
				3,
				5
			},
			{
				0,
				-5,
				4
			},
			{
				0,
				5,
				4
			}
		}

		for j, item2 in ipairs(v4) do
			fn6(a1, a2, fn11(item2[1]), fn11(item2[2]), fn11(item2[3]), s3.deep)
		end

		for k, item3 in ipairs(v4) do
			if item3[3] >= 5 then
				fn6(a1, a2, fn11(item3[1]), fn11(item3[2]), fn11(item3[3]) - 2, s3.flame)
			end
		end

		local v5 = fn2(1 - (a3 - 0.3333333333333333) * 6)

		fn6(a1, a2, 0, 0, fn11(2), v1, s2 * 0.7 * v5 * a5)
	elseif a3 < 0.6666666666666666 then
		local v6 = {
			{
				-6,
				-5,
				4,
				s3.fire
			},
			{
				6,
				-5,
				4,
				s3.fire
			},
			{
				-6,
				5,
				4,
				s3.deep
			},
			{
				6,
				5,
				4,
				s3.deep
			},
			{
				0,
				-7,
				3,
				s3.fire
			},
			{
				0,
				7,
				3,
				s3.deep
			}
		}

		for i2, item4 in ipairs(v6) do
			fn6(a1, a2, fn11(item4[1]), fn11(item4[2]), fn11(item4[3]), item4[4], 0.95)

			if item4[3] >= 4 then
				fn6(a1, a2, fn11(item4[1]), fn11(item4[2]), fn11(item4[3]) - 2, s3.flame, 0.95)
			end
		end

		fn6(a1, a2, fn11(-1), 0, fn11(3), s3.smokeD, 0.95)
	elseif a3 < 0.8333333333333334 then
		local v7 = 0.75 - (a3 - 0.6666666666666666) * 6 * 0.3

		for i3, item5 in ipairs({
			{
				-9,
				-7,
				3
			},
			{
				9,
				-7,
				3
			},
			{
				-8,
				8,
				3
			},
			{
				8,
				8,
				3
			},
			{
				0,
				-10,
				2
			},
			{
				0,
				10,
				2
			},
			{
				-3,
				-1,
				2
			},
			{
				3,
				1,
				2
			}
		}) do
			fn6(a1, a2, fn11(item5[1]), fn11(item5[2]), fn11(item5[3]), s3.smoke, v7)

			if item5[3] >= 3 then
				fn5(a1, a2, fn11(item5[1]), fn11(item5[2]), s3.ember, v7)
			end
		end
	elseif a3 < 1 then
		local v8 = 0.45 * (1 - (a3 - 0.8333333333333334) * 6)

		for i4, item6 in ipairs({
			{
				-11,
				-9,
				s3.smoke
			},
			{
				11,
				-8,
				s3.smoke
			},
			{
				-10,
				10,
				s3.smoke
			},
			{
				10,
				11,
				s3.smoke
			},
			{
				-2,
				-12,
				s3.ember
			},
			{
				3,
				12,
				s3.ember
			},
			{
				-5,
				2,
				s3.smokeD
			},
			{
				6,
				-2,
				s3.smokeD
			}
		}) do
			fn5(a1, a2, fn11(item6[1]), fn11(item6[2]), item6[3], v8)
		end
	end
end

local function fn9(fx)
	local footY = fx.footY or (fx.y or 0) + 24

	return floor((fx.x or 0) / s1 + 0.5) * s1, floor((footY - 20) / s1 + 0.5) * s1, floor(footY / s1 + 0.5) * s1
end

local s5 = {
	blaze = function(fx, a1)
		local v1, v2 = fn9(fx)

		fn8(v1, v2, a1 / M.DUR.blaze, 1.4, 1)
	end,
	chain = function(fx, a1)
		local v1, v2, v3 = fn9(fx)

		fn8(v1, v2, a1 / 0.48, 1.05, 1)

		for i = 0, 4 do
			local v4 = -pi / 2 + i * 2 * pi / 5 + 0.35
			local v5 = 17 + fn4(i, 1) * 3
			local v6 = 7 + fn4(i, 2) * 2
			local v7 = (a1 - (0.05 + i * 0.022)) / 0.4

			if v7 >= 0 and v7 < 1 then
				fn8(v1 + floor(cos(v4) * v5 + 0.5) * s1, v3 - 4 * s1 + floor(sin(v4) * v6 + 0.5) * s1, v7, 0.62, 0, s3.flame)
			end
		end
	end,
	plume = function(fx, a1)
		local v1, v2, v3 = fn9(fx)

		if a1 < 0.3 then
			fn8(v1, v2, a1 / 0.6, 1.3, 1)
		end

		local v4 = fn2((a1 - 0.16) / 0.7)

		if a1 >= 0.16 and v4 < 1 then
			local v5 = fn3(v4) * 22
			local v6 = 1 - fn2((v4 - 0.45) / 0.4)

			for i = 0, 5 do
				local v7 = v5 * i / 5
				local v8 = floor(7 - i * 0.8 + 0.5)

				fn6(v1, v2, floor(sin(a1 * 7 + i) * 0.6 + 0.5), -floor(v7 + 0.5), v8, i < 2 and s3.deep or s3.fire, v6)

				if v8 >= 3 then
					fn6(v1, v2, 0, -floor(v7 + 0.5), v8 - 2, s3.flame, v6 * (1 - v4))
				end
			end

			local v9 = floor(5 + fn3(v4) * 5 + 0.5)
			local v10 = -floor(v5 + 4 + 0.5)
			local v11 = min(1, v4 * 3) * (1 - fn2((v4 - 0.7) / 0.3))

			fn6(v1, v2, -4, v10 + 1, v9 - 1, s3.smokeD, v11)
			fn6(v1, v2, 4, v10 + 1, v9 - 1, s3.smokeD, v11)
			fn6(v1, v2, 0, v10 - 2, v9, s3.smoke, v11)
			fn6(v1, v2, 0, v10, max(0, v9 - 3), s3.fire, v6 * (1 - v4) * 0.9)
		end

		local v12 = fn2((a1 - 0.2) / 0.7)

		if a1 >= 0.2 and v12 < 1 then
			for j = -1, 1, 2 do
				fn6(v1, v3, j * floor(5 + fn3(v12) * 6 + 0.5), -2, 3, s3.smoke, 0.8 * (1 - v12))
			end

			for k = 1, 6 do
				local v13 = k % 2 == 0 and 1 or -1
				local v14 = a1 - 0.22 - k * 0.03

				if v14 > 0 then
					local v15 = v13 * (3 + fn4(k, 3) * 4 + v14 * (14 + fn4(k, 4) * 10))
					local v16 = -14 - fn4(k, 5) * 6 + v14 * v14 * 60 - v14 * 10

					if v16 < (v3 - v2) / s1 - 1 then
						fn5(v1, v2, floor(v15 + 0.5), floor(v16 + 0.5), k % 3 == 0 and s3.flame or s3.ember, 1 - fn2(v14 / 0.6))
					end
				end
			end
		end
	end,
	shock = function(fx, a1)
		local v1, v2, v3 = fn9(fx)
		local v4 = max(10, floor((fx.radius or 70) / s1 + 0.5))
		local v5 = fn2(a1 / 0.15) * (1 - fn2((a1 - 0.45) / 0.3))

		if v5 > 0 then
			for i = -2, 2 do
				local v6 = floor(7 - abs(i) * 2 + 0.5)

				s4.setColor(s3.scorch[1], s3.scorch[2], s3.scorch[3], 0.55 * v5)
				s4.rectangle("fill", v1 - v6 * s1, v3 + (i - 1) * s1, (2 * v6 + 1) * s1, s1)
			end
		end

		local v7 = fn2((a1 - 0.06) / 0.5)

		if a1 >= 0.06 and v7 < 1 then
			local v8 = 4 + (v4 - 4) * fn3(v7)
			local v9 = v8 * 0.3

			fn7(v1, v3 - s1, v8, v9, s3.fire, 0.85 * (1 - v7))
			fn7(v1, v3 - s1, v8 - 1, v9 - 0.5, s3.deep, 0.85 * (1 - v7))
			fn7(v1, v3 - s1, v8 * 0.82, v9 * 0.82, s3.flame, 0.7 * (1 - v7) * (1 - v7))
			fn7(v1, v3 - s1, v8 * 0.64, v9 * 0.64, s3.smoke, 0.5 * (1 - v7))

			if v7 > 0.25 then
				for j = 0, 7 do
					local v10 = j / 8 * 2 * pi + 0.2
					local v11 = 0.55 + fn4(j, 6) * 0.15

					fn6(v1 + floor(cos(v10) * v8 * v11 + 0.5) * s1, v3 - s1 + floor(sin(v10) * v9 * v11 + 0.5) * s1, 0, -1, 1 + floor(fn4(j, 7) * 1.5), s3.smoke, 0.6 * (1 - v7))
				end
			end
		end

		fn8(v1, v2, a1 / 0.58, 1.2, 1)
	end
}

local function fn10()
	local Assets = require("src.data.assets")

	return Assets and Assets.projectiles and Assets.projectiles.ExplosionEffect or nil
end

function M.duration(a1)
	a1 = a1 or M.STYLE

	if M.DUR[a1] then
		return M.DUR[a1]
	end

	local v1 = fn10()

	return v1 and v1.frames and v1.speed and v1.frames * v1.speed or 0.64
end

function M.draw(fx, a1)
	a1 = a1 or fx.style or M.STYLE

	local v1 = max(0, fx.t or 0)
	local v2 = s5[a1]

	s4 = love.graphics

	s4.push("all")
	s4.setBlendMode("alpha")

	if not v2 then
		local v3 = fn10()

		if v3 then
			local v4 = max(1, min(v3.frames, floor(v1 / max(0.001, fx.dur or M.duration("plain")) * v3.frames) + 1))

			s4.setColor(1, 1, 1, 1)
			s4.draw(v3.image, v3.quads[v4], floor(fx.x), floor(fx.y), 0, 2, 2, v3.frameW / 2, v3.frameH / 2)
		end
	elseif v1 < M.DUR[a1] then
		v2(fx, v1)
	end

	s4.pop()
end

local s6 = {
	s3.deep,
	s3.fire,
	s3.flame,
	s3.hot,
	s3.ember
}

function M.forEachFireRect(self, a1, fn)
	a1 = a1 or self.style or M.STYLE

	local v1 = s5[a1]
	local v2 = max(0, self.t or 0)

	if not v1 or v2 >= M.DUR[a1] then
		return false
	end

	local v3 = 0
	local v4 = 0
	local v5 = 0
	local v6 = 0
	local v7 = false
	local v8

	s4, v8 = {
		setColor = function(a2, a3, a4, a5)
			v3, v4, v5, v6 = a2, a3, a4, a5 or 1
		end,
		rectangle = function(a2, a3, a4, a5, a6)
			if v7 or v6 <= 0 then
				return
			end

			for i, item in ipairs(s6) do
				if item[1] == v3 and item[2] == v4 and item[3] == v5 then
					if fn(a3, a4, a3 + a5, a4 + a6) == true then
						v7 = true
					end

					return
				end
			end
		end
	}, s4

	local ok, res = pcall(v1, self, v2)

	s4 = v8

	if not ok then
		error(res, 0)
	end

	return v7
end

function M.blastTime(fx)
	return (fx.t or 0) * (fx.lookDur or 1) / math.max(0.001, fx.dur or 1)
end

function M.drawBlast(fx)
	M.draw({
		x = fx.x,
		y = fx.y,
		footY = fx.footY,
		t = M.blastTime(fx),
		radius = fx.radius
	}, fx.look)
end

return M
