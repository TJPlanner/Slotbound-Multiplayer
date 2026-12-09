-- Submodule: src.ui.effects.reapers_dance

local abyssal_ray = require("src.ui.effects.abyssal_ray")
local moon_bolt = require("src.ui.effects.moon_bolt")
local shadow_step = require("src.ui.effects.shadow_step")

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
	soot = fn1(62, 59, 57),
	dusk = fn1(55, 55, 87),
	navy = fn1(79, 79, 119),
	slate = fn1(90, 123, 148),
	steel = fn1(140, 173, 198),
	sky = fn1(152, 192, 208),
	ice = fn1(181, 214, 222),
	pale = fn1(216, 248, 248),
	white = fn1(255, 255, 255),
	green = fn1(72, 208, 96),
	moss = fn1(32, 152, 48)
}

M.P = s2

local function fn2()
	return abyssal_ray
end

local function fn3(a1)
	love.graphics.setColor(a1[1], a1[2], a1[3], 1)
end

local function fn4(lg, a1, a2, a3)
	fn2().cell(lg, a1, a2, a3)
end

local function fn5(a1)
	local sinA = sin(a1 * 12.9898 + 78.233) * 43758.5453

	return sinA - floor(sinA)
end

function M.begin(lg)
	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")
end

function M.since(fx)
	return fx.state == "sweep" and (fx.t or 0) - (fx.sweepT or 0) or nil
end

function M.radii(fx)
	local v1 = (fx.radius or 70) / (fx.pixel or 2)

	return v1, v1 * 0.5
end

function M.on(fx, a1, a2)
	local v1, v2 = M.radii(fx)

	return floor(cos(a1) * v1 * (a2 or 1) * (fx.face or 1) + 0.5), floor(sin(a1) * v2 * (a2 or 1) + 0.5)
end

function M.arc(lg, a1, fx, a2, a3, a4, a5, fn)
	local v1 = M.radii(fx) * a2
	local v2 = max(2, floor(abs(a4 - a3) * v1 * 1.2 + 0.5))

	for i = 0, v2 do
		local v3 = i / v2
		local v4 = a3 + (a4 - a3) * v3
		local v5 = fn(v3)

		if v5 then
			fn3(v5)

			for j = 0, a5 - 1 do
				local v6, v7 = M.on(fx, v4, a2 + j / max(1, v1))

				fn4(lg, a1, v6, v7)
			end
		end
	end
end

function M.crescent(lg, a1, a2, a3, a4, a5, a6, a7, a8, a9)
	local v1 = -cos(a4) * a6
	local v2 = -sin(a4) * a6

	for i = -a5, a5 do
		for j = -a5, a5 do
			local distSq = j * j + i * i
			local v3 = (j - v1)^2 + (i - v2)^2

			if distSq <= a5 * a5 + a5 and v3 > a5 * a5 + a5 then
				local v4 = sqrt(distSq)
				local v5 = sqrt(v3) - a5

				fn3(v4 > a5 - 1 and a7 or v5 < 1 and a9 or a8)
				fn4(lg, a1, a2 + j, a3 + i)
			end
		end
	end
end

function M.cross(lg, a1, a2, a3, a4, a5, a6, a7)
	local v1 = floor(a4 * a5 + 0.5)

	for i = -v1, v1 do
		fn3(abs(i) <= 1 and a7 or a6)
		fn4(lg, a1, a2 + i, a3 + i)
		fn4(lg, a1, a2 + i, a3 - i)
	end
end

local function fn6(lg, a1, fx, a2, a3, a4)
	local v1 = min(1, (fx.t or 0) / 0.5)

	for i = 0, a2 - 1 do
		local v2 = i / a2 * s1 + v1 * 5
		local v3 = a3 * (1 - v1) + 2

		fn3(a4[i % #a4 + 1])
		fn4(lg, a1, floor(cos(v2) * v3 + 0.5), floor(sin(v2) * v3 * 0.7 + 0.5))
		fn3(a4[(i + 1) % #a4 + 1])
		fn4(lg, a1, floor(cos(v2 - 0.25) * (v3 + 1) + 0.5), floor(sin(v2 - 0.25) * (v3 + 1) * 0.7 + 0.5))
	end

	if v1 > 0.7 then
		fn2().star(lg, a1, 0, 0, floor((v1 - 0.7) / 0.3 * 3 + 0.5), s2.pale, s2.white)
	end
end

function M.drawCircle(fx)
	local lg = love.graphics
	local pixel = fx.pixel or 2

	M.begin(lg)

	local v1 = moon_bolt.grid(fx.x, fx.y, pixel)
	local v2 = moon_bolt.grid(fx.x, fx.footY, pixel)
	local v3 = M.since(fx)

	if not v3 then
		fn6(lg, v1, fx, 6, 18, {
			s2.green,
			s2.pale,
			s2.moss
		})
	end

	if v3 then
		local v4 = min(1, v3 / 0.2)
		local v5 = v4 * s1

		if v3 < 0.55 and v5 > 0 then
			local v6 = max(0, v5 - 5)

			M.arc(lg, v2, fx, 1, v6, v5, 1, function(a1)
				local v17 = (1 - a1) * (v5 - v6) / s1 * 0.2 + max(0, v3 - 0.2)

				if v17 > 0.35 then
					return nil
				end

				return v17 < 0.06 and s2.pale or v17 < 0.16 and s2.green or v17 < 0.26 and s2.moss or s2.dusk
			end)
		end

		if v4 < 1 then
			local v7, v8 = M.on(fx, v5, 1)

			fn2().disc(lg, v2, v7, v8, 2, s2.ice)
			fn2().disc(lg, v2, v7, v8, 1, s2.white)

			local v9, v10 = M.on(fx, v5, 0.8)

			fn3(s2.pale)
			fn4(lg, v2, v9, v10)
		elseif v3 < 0.45 then
			local v11 = (v3 - 0.2) / 0.25

			M.arc(lg, v2, fx, 1 + v11 * 0.08, 0, s1, 1, function()
				return v11 < 0.4 and s2.ice or s2.steel
			end)
			M.arc(lg, v2, fx, 0.92, 0, s1, 1, function()
				return v11 < 0.5 and s2.green or nil
			end)
		end

		if v3 < 0.25 then
			local v12 = v3 / 0.25

			fn2().star(lg, v1, 0, 0, floor((1 - v12) * 6 + 0.5), s2.ice, s2.white)
			fn2().star(lg, v1, 0, 0, floor((1 - v12) * 4 + 0.5), s2.green, s2.white, true)
		end

		for i, item in ipairs(fx.hits or {}) do
			local v13 = moon_bolt.grid(item.x, item.y, pixel)
			local v14 = (v3 - (0.05 + (i - 1) * 0.05)) / 0.35

			if v14 >= 0 and v14 < 1 then
				M.cross(lg, v13, 0, 0, 7, min(1, v14 / 0.3), v14 < 0.4 and s2.pale or v14 < 0.7 and s2.green or s2.moss, v14 < 0.5 and s2.white or s2.ice)

				for j = 0, 5 do
					local v15 = j / 6 * s1 + i
					local v16 = 2 + v14 * 9

					fn3(j % 2 == 0 and s2.green or s2.pale)
					fn4(lg, v13, floor(cos(v15) * v16 + 0.5), floor(sin(v15) * v16 * 0.8 - v14 * v14 * 4 + 0.5))
				end
			end
		end
	end

	lg.pop()
end

function M.drawTwin(fx)
	local lg = love.graphics
	local pixel = fx.pixel or 2

	M.begin(lg)

	local v1 = moon_bolt.grid(fx.x, fx.y, pixel)
	local v2 = moon_bolt.grid(fx.x, fx.footY, pixel)
	local v3 = M.since(fx)

	if not v3 then
		local v4 = min(1, (fx.t or 0) / 0.5)
		local v5 = floor((fx.t or 0) * 12) % 2

		for i = -1, 1, 2 do
			M.crescent(lg, v1, i * (6 + v5), -2, i > 0 and 0 or math.pi, 3 + floor(v4 * 2), 2, s2.pale, s2.green, s2.moss)
		end
	end

	if v3 and v3 < 0.5 then
		local v6 = min(1, v3 / 0.38) * s1 * 1.25

		for j = 0, 1 do
			for k = 3, 0, -1 do
				local v7 = v6 + j * math.pi - k * 0.35

				if v7 >= j * math.pi then
					local v8, v9 = M.on(fx, v7, 0.82)
					local v10 = v9 - 6

					if k ~= 0 then
						M.crescent(lg, v2, v8, v10, v7 + math.pi / 2 * (fx.face or 1), 4, 2, k == 1 and s2.pale or s2.sky, k == 1 and s2.green or s2.moss, s2.dusk)
					else
						M.crescent(lg, v2, v8, v10, v7 + math.pi / 2 * (fx.face or 1), 5, 2, s2.white, s2.ice, s2.green)
					end
				end
			end
		end

		M.arc(lg, v2, fx, 0.95, 0, s1, 1, function(a1)
			return floor(a1 * 40) % 2 == 0 and s2.moss or nil
		end)
	end

	if v3 and v3 < 0.3 then
		fn2().ring(lg, v1, 0, 0, 2 + floor(v3 / 0.3 * 6), 1, s2.green, 0.8)
	end

	for i2, item in ipairs(fx.hits or {}) do
		local v11 = v3 and (v3 - 0.06 - (i2 - 1) * 0.06) / 0.32

		if v11 and v11 >= 0 and v11 < 1 then
			local v12 = moon_bolt.grid(item.x, item.y, pixel)
			local v13 = floor(5 + v11 * 3 + 0.5)

			M.crescent(lg, v12, 0, 0, i2 % 2 == 0 and math.pi or 0, v13, max(1, 3 - floor(v11 * 3)), v11 < 0.4 and s2.white or s2.pale, v11 < 0.5 and s2.ice or s2.green, s2.moss)
		end
	end

	lg.pop()
end

function M.drawSpectral(fx)
	local lg = love.graphics
	local pixel = fx.pixel or 2

	M.begin(lg)

	local v1 = moon_bolt.grid(fx.x, fx.y, pixel)
	local v2 = moon_bolt.grid(fx.x, fx.footY, pixel)
	local v3 = M.since(fx)

	if not v3 then
		local v4 = min(1, (fx.t or 0) / 0.5)

		for i = 0, 7 do
			local v5 = i / 8 * s1 + v4 * 4
			local v6 = 6 + (1 - v4) * 6
			local v7 = floor(cos(v5) * v6 + 0.5)
			local v8 = floor(sin(v5) * v6 * 0.45 + 0.5)

			fn2().disc(lg, v2, v7, v8, 1, i % 2 == 0 and s2.dusk or s2.soot)
		end

		if floor((fx.t or 0) * 6) % 3 ~= 0 then
			fn3(s2.green)
			fn4(lg, v2, -2, -1)
			fn4(lg, v2, 2, -1)
		end
	end

	if v3 and v3 < 0.6 then
		local v9 = v3 / 0.6

		for j = 0, 13 do
			local v10 = j / 14 * s1
			local v11, v12 = M.on(fx, v10, 0.15 + 0.85 * min(1, v9 / 0.5))
			local v13 = v9 < 0.5 and 2 or v9 < 0.8 and 1 or 0

			fn2().disc(lg, v2, v11, v12, v13, j % 2 == 0 and s2.navy or s2.dusk)

			if v13 > 0 then
				fn3(s2.slate)
				fn4(lg, v2, v11 - 1, v12 - v13)
			end
		end

		if v9 < 0.6 then
			for k = 0, 4 do
				local v14 = (k - 2) * 2
				local v15 = floor(v9 * 14 + fn5(k) * 4 + 0.5)

				fn3(k % 2 == 0 and s2.green or s2.pale)
				fn4(lg, v1, v14, -v15)
				fn3(s2.moss)
				fn4(lg, v1, v14, -v15 + 1)
			end
		end
	end

	for i2, item in ipairs(fx.hits or {}) do
		local v16 = v3 and (v3 - 0.05 - (i2 - 1) * 0.05) / 0.45

		if v16 and v16 >= 0 and v16 < 1 then
			local v17 = moon_bolt.grid(item.x, item.y, pixel)
			local v18 = floor((item.half or 16) / pixel + 0.5)

			if v16 < 0.7 then
				local v19 = min(1, v16 / 0.35)
				local v20 = math.pi * 0.75 - v19 * math.pi * 1.1
				local v21 = floor(cos(v20) * 4 + 0.5)
				local v22 = v18 - floor(v19 * (v18 + 4) + 0.5)

				M.crescent(lg, v17, v21, v22, v20, 7, 3, s2.white, s2.pale, s2.green)
				fn3(s2.slate)

				for i3 = 1, 6 do
					fn4(lg, v17, v21 - floor(cos(v20) * (7 + i3) + 0.5), v22 - floor(sin(v20) * (7 + i3) + 0.5))
				end
			end

			if v16 > 0.4 then
				local v23 = (v16 - 0.4) / 0.6

				for i4 = 0, 7 do
					local v24 = i4 / 8 * s1 + i2

					fn3(i4 % 2 == 0 and s2.green or s2.pale)
					fn4(lg, v17, floor(cos(v24) * (3 + v23 * 7) + 0.5), floor(sin(v24) * (3 + v23 * 5) - v23 * 6 + 0.5))
				end
			end
		end
	end

	lg.pop()
end

function M.drawWaltz(fx)
	local lg = love.graphics
	local pixel = fx.pixel or 2

	M.begin(lg)

	local v1 = moon_bolt.grid(fx.x, fx.y, pixel)
	local v2 = moon_bolt.grid(fx.x, fx.footY, pixel)
	local v3 = M.since(fx)

	if not v3 then
		local v4 = min(1, (fx.t or 0) / 0.5)

		for i = 0, 2 do
			local v5 = i / 3 * s1 + (fx.t or 0) * 7
			local v6 = floor(cos(v5) * 9 + 0.5)
			local v7 = floor(sin(v5) * 5 + 0.5)

			M.crescent(lg, v1, v6, v7, v5, 2 + floor(v4 + 0.5), 1, s2.pale, s2.ice, s2.green)
		end
	end

	if v3 and v3 < 0.6 then
		local v8 = v3 / 0.6
		local v9 = 1 + max(0, v8 - 0.6) * 0.5
		local v10 = {
			{
				0.45,
				1,
				s2.green,
				s2.pale
			},
			{
				0.72,
				-1,
				s2.ice,
				s2.white
			},
			{
				1,
				1,
				s2.steel,
				s2.pale
			}
		}

		for j, item in ipairs(v10) do
			local v11 = item[1] * v9
			local v12 = item[2]

			for k = 0, 2 do
				local v13 = k / 3 * s1 + v12 * v8 * 6 + j

				M.arc(lg, v2, fx, v11, v13, v13 + s1 / 6, v8 < 0.6 and 2 or 1, function(a1)
					if v8 > 0.8 and a1 < 0.5 then
						return nil
					end

					return a1 > 0.8 and item[4] or v8 < 0.5 and item[3] or s2.moss
				end)
			end
		end

		for i2 = 0, 9 do
			local v14 = fn5(i2) * s1 + v8 * 3
			local v15, v16 = M.on(fx, v14, 0.3 + fn5(i2 + 5) * 0.7)

			if floor((v3 + fn5(i2)) * 12) % 2 == 0 then
				fn3(i2 % 2 == 0 and s2.white or s2.ice)
				fn4(lg, v2, v15, v16 - floor(v8 * 6))
			end
		end
	end

	for i3, item2 in ipairs(fx.hits or {}) do
		local v17 = v3 and (v3 - 0.08 - (i3 - 1) * 0.05) / 0.35

		if v17 and v17 >= 0 and v17 < 1 then
			local v18 = moon_bolt.grid(item2.x, item2.y, pixel)

			M.crescent(lg, v18, 0, 0, math.pi * 0.25 + i3, floor(5 + v17 * 2), max(1, 2 - floor(v17 * 2)), v17 < 0.4 and s2.white or s2.pale, v17 < 0.5 and s2.ice or s2.sky, s2.green)

			for i4 = 0, 3 do
				local v19 = i4 / 4 * s1 + 0.8

				fn3(v17 < 0.5 and s2.pale or s2.ice)
				fn4(lg, v18, floor(cos(v19) * (4 + v17 * 8) + 0.5), floor(sin(v19) * (4 + v17 * 8) + 0.5))
			end
		end
	end

	lg.pop()
end

local proxy = setmetatable({}, {
	__mode = "k"
})

function M.rings(self)
	local v1 = proxy[self]

	if v1 then
		return v1
	end

	local v2 = {
		{},
		{},
		{}
	}
	local opaque = shadow_step.opaque

	for i = self.top - 3, self.bottom + 3 do
		for j = self.left - 3, self.right + 3 do
			if not opaque(self, j, i) then
				for k = 1, 3 do
					local v3 = false

					for i2 = -k, k do
						for i3 = -k, k do
							if (abs(i3) == k or abs(i2) == k) and opaque(self, j + i3, i + i2) then
								v3 = true

								break
							end
						end

						if v3 then
							break
						end
					end

					if v3 then
						v2[k][#v2[k] + 1] = {
							c = j,
							r = i,
							top = opaque(self, j, i + 1)
						}

						break
					end
				end
			end
		end
	end

	proxy[self] = v2

	return v2
end

function M.aura(fx)
	local v1 = M.since(fx)

	if not v1 then
		return min(1, (fx.t or 0) / 0.45)
	end

	if v1 < 0.1 then
		return 1.4
	end

	return max(0, 1.4 - (v1 - 0.1) * 1.9)
end

function M.drawAura(lg, fx, a1, a2, a3)
	local pose = fx.pose
	local v1 = pose and shadow_step.mask(pose)

	if not v1 or a1 <= 0.05 then
		return
	end

	local v2 = M.rings(v1)
	local v3 = M.since(fx)

	fn3(v3 and v3 < 0.06 and a2[3] or a1 > 0.75 and a2[1] or a2[2])

	for i, item in ipairs(v2[1]) do
		shadow_step.rect(lg, pose, item.c, item.r)
	end

	if v3 and v3 < 0.16 then
		fn3(a2[2])

		for j, item2 in ipairs(v2[2]) do
			shadow_step.rect(lg, pose, item2.c, item2.r)
		end
	end

	local v4 = min(2, a3 or 2)

	for k, item3 in ipairs(v2[1]) do
		if item3.top and item3.c % 3 == 0 then
			local v5 = floor(min(1, a1) * v4 * (0.5 + 0.5 * sin((fx.t or 0) * 2.2 + item3.c * 0.9)) + 0.5)

			for i2 = 1, v5 do
				fn3(i2 == v5 and a2[3] or a2[1])
				shadow_step.rect(lg, pose, item3.c, item3.r - i2)
			end
		end
	end
end

function M.drawAuraV2(lg, fx, a1, a2, a3)
	local pose = fx.pose
	local v1 = pose and shadow_step.mask(pose)

	if not v1 or a1 <= 0.05 then
		return
	end

	local v2 = M.rings(v1)
	local v3 = floor((fx.t or 0) * 14)

	for i, item in ipairs(v2[1]) do
		if fn5(item.c * 7.1 + item.r * 3.3 + v3) > 0.18 then
			fn3(a1 > 0.75 and a2[1] or a2[2])
			shadow_step.rect(lg, pose, item.c, item.r)
		end
	end

	if a1 > 0.5 then
		for j, item2 in ipairs(v2[2]) do
			if fn5(item2.c * 5.3 + item2.r * 9.7 + v3 * 3) > 0.62 then
				fn3(a2[2])
				shadow_step.rect(lg, pose, item2.c, item2.r)
			end
		end
	end

	if a1 > 0.9 then
		for k, item3 in ipairs(v2[3]) do
			if fn5(item3.c * 2.9 + item3.r * 4.1 + v3 * 5) > 0.9 then
				fn3(a2[4])
				shadow_step.rect(lg, pose, item3.c, item3.r)
			end
		end
	end

	for i2, item4 in ipairs(v2[1]) do
		if item4.top then
			local v4 = floor(min(1.2, a1) * (a3 or 3) * fn5(item4.c * 11.3 + floor((fx.t or 0) * 9) * 1.7) + 0.5)

			for i3 = 1, v4 do
				fn3(i3 == v4 and a2[3] or a2[2 - (i3 == 1 and 1 or 0)])
				shadow_step.rect(lg, pose, item4.c, item4.r - i3)
			end
		end
	end
end

local function fn7(cosA, sinA, a1, a2, a3, a4, a5)
	local v1 = (1 - a5)^2
	local v2 = 2 * (1 - a5) * a5
	local v3 = a5 * a5

	return v1 * cosA + v2 * a1 + v3 * a3, v1 * sinA + v2 * a2 + v3 * a4
end

function M.stroke(lg, a1, cosA, sinA, a2, a3, a4, a5, a6, a7, a8, a9)
	if a6 <= a5 then
		return
	end

	local v1 = a2 - cosA
	local v2 = a3 - sinA
	local dist = sqrt(v1 * v1 + v2 * v2)

	if dist < 1e-06 then
		return
	end

	local v3 = (cosA + a2) * 0.5 - v2 * a4
	local v4 = (sinA + a3) * 0.5 + v1 * a4
	local v5 = max(3, floor(dist * (a6 - a5) * 2.2))
	local count = #a8
	local list = {}

	for i = 0, v5 do
		local v6 = a5 + (a6 - a5) * i / v5
		local v7, v8 = fn7(cosA, sinA, v3, v4, a2, a3, v6)
		local v9 = 2 * (1 - v6) * (v3 - cosA) + 2 * v6 * (a2 - v3)
		local v10 = 2 * (1 - v6) * (v4 - sinA) + 2 * v6 * (a3 - v4)
		local dist2 = sqrt(v9 * v9 + v10 * v10)
		local v11 = dist2 > 0 and -v10 / dist2 or 0
		local v12 = dist2 > 0 and v9 / dist2 or 1
		local v13 = a7 * sin(math.pi * v6)
		local v14 = floor(v13 * 2 + 0.5) / 2

		for j = -v14, v14, 0.5 do
			local v15 = v14 > 0 and abs(j) / (v14 + 0.5) or 0.5
			local v16 = max(1, min(count, count - floor(v15 * count)))

			if v16 == count and v13 < a7 * 0.45 then
				v16 = count - 1
			end

			list[#list + 1] = {
				floor(v7 + v11 * j + 0.5),
				floor(v8 + v12 * j + 0.5),
				v16
			}
		end
	end

	if a9 then
		for k, item in ipairs(list) do
			a9[#a9 + 1] = {
				item[1],
				item[2],
				item[3] / count,
				a8[item[3]]
			}
		end

		return
	end

	for i2 = 1, count do
		fn3(a8[i2])

		for i3, item2 in ipairs(list) do
			if item2[3] == i2 then
				fn4(lg, a1, item2[1], item2[2])
			end
		end
	end
end

function M.flush(lg, a1, a2)
	table.sort(a2, function(a, b)
		return a[3] < b[3]
	end)

	for i, item in ipairs(a2) do
		fn3(item[4])
		fn4(lg, a1, item[1], item[2])
	end
end

local function fn8(a1, a2)
	return a1 < 0.07 and a2[1] or a1 < 0.17 and a2[2] or a2[3]
end

local function fn9(a1, a2, a3, a4, a5)
	local v1 = a1 - a2

	if v1 <= 0 then
		return 0, 0
	end

	local v2 = 1 - (1 - min(1, v1 / a3))^3

	return a4 < v1 and min(1, ((v1 - a4) / a5)^1.6) or 0, v2
end

local function fn10(fx, a1, a2)
	local v1 = (fx.radius or 70) / (fx.pixel or 2)

	return cos(a1) * v1 * (a2 or 1) * (fx.face or 1), sin(a1) * v1 * 0.5 * (a2 or 1)
end

local function fn11(a1, a2)
	return cos(a1) * 7 * a2, sin(a1) * 9
end

local function fn12(fx)
	return moon_bolt.grid(fx.cx or fx.x, fx.cy or fx.y, fx.pixel or 2)
end

M.RAKE = {
	{
		s2.green,
		s2.pale,
		s2.white
	},
	{
		s2.moss,
		s2.green,
		s2.pale
	},
	{
		s2.dusk,
		s2.moss,
		s2.green
	}
}
M.CLAW = {
	{
		s2.green,
		s2.white
	},
	{
		s2.green,
		s2.pale
	},
	{
		s2.moss,
		s2.green
	}
}

function M.drawRake(fx, a1)
	local lg = love.graphics
	local pixel = fx.pixel or 2

	M.begin(lg)
	;(a1 or M.drawAura)(lg, fx, M.aura(fx), {
		s2.green,
		s2.moss,
		s2.pale,
		s2.white
	}, 3)

	local v1 = M.since(fx)

	if v1 then
		local v2 = fn12(fx)
		local v3 = {}

		for i = 0, 4 do
			local v4 = i / 5 * s1 + 0.63
			local v5, v6 = fn11(v4, fx.face or 1)
			local v7, v8 = fn10(fx, v4, 0.95)
			local v9 = v7 - v5
			local v10 = v8 - v6
			local dist = sqrt(v9 * v9 + v10 * v10)
			local v11 = -v10 / dist
			local v12 = v9 / dist

			for j = -1, 1 do
				local v13 = i * 0.015 + abs(j) * 0.02
				local v14, v15 = fn9(v1, v13, 0.1, 0.08, 0.26)
				local v16 = j == 0 and 1 or 0.8

				M.stroke(lg, v2, v5 + v11 * j * 3.2, v6 + v12 * j * 3.2, v5 + v9 * v16 + v11 * j * 4.2, v6 + v10 * v16 + v12 * j * 4.2, 0.14, v14, v15, j == 0 and 1.5 or 1, fn8(v1 - v13, M.CLAW), v3)
			end
		end

		M.flush(lg, v2, v3)
	end

	for k, item in ipairs(fx.hits or {}) do
		local v17 = v1 and v1 - 0.06 - (k - 1) * 0.04

		if v17 and v17 > 0 and v17 < 0.5 then
			local v18 = moon_bolt.grid(item.x, item.y, pixel)
			local v19 = item.x >= (fx.cx or fx.x) and 1 or -1
			local v20 = max(6, floor((item.half or 16) / pixel + 0.5))
			local v21 = {}

			for i2 = -1, 1 do
				local v22, v23 = fn9(v17, abs(i2) * 0.03, 0.08, 0.07, 0.2)

				M.stroke(lg, v18, (-4 + i2 * 4) * v19, -v20 * 0.8, (4 + i2 * 4) * v19, v20 * 0.8, 0.15 * v19, v22, v23, i2 == 0 and 1.5 or 1, fn8(v17 - abs(i2) * 0.03, M.CLAW), v21)
			end

			M.flush(lg, v18, v21)

			if v17 < 0.3 then
				for i3 = 0, 5 do
					local v24 = i3 / 6 * s1 + k
					local v25 = 3 + v17 * 22

					fn3(i3 % 2 == 0 and s2.green or s2.pale)
					fn4(lg, v18, floor(cos(v24) * v25 * v19 + 0.5), floor(sin(v24) * v25 * 0.7 + 0.5))
				end
			end
		end
	end

	lg.pop()
end

M.REND = {
	{
		s2.navy,
		s2.sky,
		s2.white
	},
	{
		s2.dusk,
		s2.navy,
		s2.sky
	},
	{
		s2.ink,
		s2.dusk,
		s2.navy
	}
}

function M.drawRend(fx)
	local lg = love.graphics
	local pixel = fx.pixel or 2

	M.begin(lg)
	M.drawAuraV2(lg, fx, M.aura(fx), {
		s2.navy,
		s2.dusk,
		s2.slate,
		s2.pale
	}, 4)

	local v1 = M.since(fx)

	if v1 then
		local v2 = fn12(fx)

		for i = 0, 4 do
			local v3 = i / 5 * s1 + 0.2
			local cosA, sinA = fn11(v3, fx.face or 1)
			local v4, v5 = fn10(fx, v3 + 0.25, 1)
			local v6, v7 = fn9(v1, i * 0.025, 0.11, 0.09, 0.3)

			M.stroke(lg, v2, cosA, sinA, v4, v5, 0.28 * (fx.face or 1), v6, v7, 2.5, fn8(v1 - i * 0.025, M.REND))
		end

		if v1 < 0.16 then
			fn2().ring(lg, v2, 0, 0, 4 + floor(v1 / 0.16 * 6), 1, s2.navy, 0.8)
		end
	end

	for j, item in ipairs(fx.hits or {}) do
		local v8 = v1 and v1 - 0.07 - (j - 1) * 0.04

		if v8 and v8 > 0 and v8 < 0.55 then
			local v9 = moon_bolt.grid(item.x, item.y, pixel)
			local v10 = max(6, floor((item.half or 16) / pixel + 0.5))

			for k = 0, 1 do
				local v11 = k == 0 and 1 or -1
				local v12, v13 = fn9(v8, k * 0.05, 0.08, 0.09, 0.22)

				M.stroke(lg, v9, -6 * v11, -v10 * 0.85, 6 * v11, v10 * 0.85, 0.2 * v11, v12, v13, 2, fn8(v8 - k * 0.05, M.REND))
			end
		end
	end

	lg.pop()
end

M.GALE = {
	{
		s2.ice,
		s2.white
	},
	{
		s2.steel,
		s2.ice
	},
	{
		s2.slate,
		s2.steel
	}
}

function M.drawGale(fx)
	local lg = love.graphics
	local pixel = fx.pixel or 2

	M.begin(lg)
	M.drawAuraV2(lg, fx, M.aura(fx), {
		s2.ice,
		s2.sky,
		s2.white,
		s2.pale
	}, 2)

	local v1 = M.since(fx)

	if v1 then
		local v2 = fn12(fx)

		for i = 0, 10 do
			local v3 = i / 11 * s1
			local cosA, sinA = fn11(v3, fx.face or 1)
			local v4, v5 = fn10(fx, v3 + 0.7, 0.9 + fn5(i) * 0.12)
			local v6, v7 = fn9(v1, i * 0.01, 0.13, 0.1, 0.28)

			M.stroke(lg, v2, cosA, sinA, v4, v5, 0.42 * (fx.face or 1), v6, v7, 1, fn8(v1 - i * 0.01, M.GALE))

			if v7 > 0.3 and v1 < 0.7 then
				local v8 = v4 - cosA
				local v9 = v5 - sinA

				for j = 1, 3 do
					local v10 = j / 4

					if v10 < v7 and floor((v1 + j * 0.07 + i) * 14) % 2 == 0 then
						local v11 = (cosA + v4) * 0.5 - v9 * 0.42 * (fx.face or 1)
						local v12 = (sinA + v5) * 0.5 + v8 * 0.42 * (fx.face or 1)
						local v13, v14 = fn7(cosA, sinA, v11, v12, v4, v5, v10)

						fn3(j % 2 == 0 and s2.white or s2.pale)
						fn4(lg, v2, floor(v13 + 0.5), floor(v14 + 0.5) - floor(v1 * 6))
					end
				end
			end
		end
	end

	for k, item in ipairs(fx.hits or {}) do
		local v15 = v1 and v1 - 0.05 - (k - 1) * 0.03

		if v15 and v15 > 0 and v15 < 0.5 then
			local v16 = moon_bolt.grid(item.x, item.y, pixel)
			local v17 = max(6, floor((item.half or 16) / pixel + 0.5))

			for i2 = 0, 1 do
				local v18 = i2 == 0 and 1 or -1
				local v19, v20 = fn9(v15, i2 * 0.04, 0.07, 0.07, 0.2)

				M.stroke(lg, v16, -7 * v18, -v17 * 0.6, 7 * v18, v17 * 0.6, 0.1 * v18, v19, v20, 1.1, fn8(v15 - i2 * 0.04, M.GALE))
			end

			for i3 = 0, 3 do
				local v21 = i3 / 4 * s1 + 0.8
				local v22 = 3 + v15 * 18

				fn3(v15 < 0.25 and s2.white or s2.ice)
				fn4(lg, v16, floor(cos(v21) * v22 + 0.5), floor(sin(v21) * v22 * 0.8 + 0.5))
			end
		end
	end

	lg.pop()
end

function M.drawTalons(fx)
	local lg = love.graphics
	local pixel = fx.pixel or 2

	M.begin(lg)
	M.drawAuraV2(lg, fx, M.aura(fx), {
		s2.green,
		s2.moss,
		s2.pale,
		s2.white
	}, 5)

	local v1 = M.since(fx)

	if v1 then
		local v2 = fn12(fx)

		for i = 0, 1 do
			local v3 = i == 0 and -0.55 or math.pi - 0.55

			for j = 0, 3 do
				local v4 = v3 + j * 0.36
				local cosA, sinA = fn11(v4, fx.face or 1)
				local v5, v6 = fn10(fx, v4 + 0.45, 1 - abs(j - 1.5) * 0.06)
				local v7, v8 = fn9(v1, i * 0.06 + j * 0.018, 0.12, 0.1, 0.3)

				M.stroke(lg, v2, cosA, sinA, v5, v6, 0.3 * (fx.face or 1), v7, v8, 2, fn8(v1 - i * 0.06 - j * 0.018, M.RAKE))
			end
		end
	end

	for k, item in ipairs(fx.hits or {}) do
		local v9 = v1 and v1 - 0.07 - (k - 1) * 0.04

		if v9 and v9 > 0 and v9 < 0.5 then
			local v10 = moon_bolt.grid(item.x, item.y, pixel)
			local v11 = item.x >= (fx.cx or fx.x) and 1 or -1
			local v12 = max(6, floor((item.half or 16) / pixel + 0.5))

			for i2 = 0, 3 do
				local v13 = (i2 - 1.5) * 2.6
				local v14, v15 = fn9(v9, i2 * 0.015, 0.08, 0.07, 0.2)

				M.stroke(lg, v10, (-5 + v13) * v11, -v12 * 0.85, (3 + v13) * v11, v12 * 0.85, 0.22 * v11, v14, v15, 1.3, fn8(v9 - i2 * 0.015, M.RAKE))
			end
		end
	end

	lg.pop()
end

M.SOUL = {
	s2.green,
	s2.moss,
	s2.pale,
	s2.white
}

local function fn13(lg, sweepPose, a1, a2, a3, a4, a5, a6, a7)
	local dx = sweepPose.dx or 2
	local dy = sweepPose.dy or 2

	a5 = a5 or 1

	local v1 = sweepPose.x0 + ((a6 or 0) + (a1 - (a6 or 0)) * a5) * dx
	local v2 = sweepPose.y0 + ((a7 or 0) + (a2 - (a7 or 0)) * a5) * dy

	lg.rectangle("fill", v1 + (dx < 0 and dx * a5 or 0) + (a3 or 0), v2 + (a4 or 0), abs(dx) * a5, dy * a5)
end

M.WHIRL = {
	go = 0.22,
	fade = 0.3,
	lag = 0.1,
	turn = s1 * 1.15
}

function M.drawWhirl(fx)
	local lg = love.graphics
	local pixel = fx.pixel or 2

	M.begin(lg)
	M.drawAura(lg, fx, M.aura(fx), M.SOUL, 3)

	local v1 = M.since(fx)

	if v1 then
		local v2 = fn12(fx)
		local WHIRL = M.WHIRL
		local face = fx.face or 1
		local v3 = (fx.radius or 70) / pixel
		local v4 = 7
		local v5 = 1 - (1 - min(1, v1 / WHIRL.go))^3
		local v6 = v1 > WHIRL.lag and min(1, ((v1 - WHIRL.lag) / WHIRL.fade)^1.4) or 0
		local v7 = -0.4
		local v8 = v7 + WHIRL.turn * v5
		local v9 = v7 + WHIRL.turn * v6

		if v9 < v8 then
			local list = {}
			local v10 = max(4, floor((v8 - v9) * v3 * 1.4))

			for i = 0, v10 do
				local v11 = v9 + (v8 - v9) * i / v10
				local v12 = (v11 - v7) / WHIRL.turn
				local v13 = v4 + (v3 - v4) * v12
				local cosA = cos(v11) * v13 * face
				local sinA = sin(v11) * v13 * 0.5
				local cosA2 = cos(v11) * face
				local sinA2 = sin(v11) * 0.5
				local dist = sqrt(cosA2 * cosA2 + sinA2 * sinA2)
				local nx, ny = cosA2 / dist, sinA2 / dist
				local v14 = v1 - WHIRL.go * (1 - (1 - min(1, v12))^0.3333333333333333)
				local v15 = 2.8 * max(0, 1 - v14 / 0.3) * (0.45 + 0.55 * v12)
				local v16 = floor(v15 * 2 + 0.5) / 2

				for j = -v16, v16, 0.5 do
					local v17 = v16 > 0 and abs(j) / (v16 + 0.5) or 0.5
					local v18

					if v17 < 0.34 then
						v18 = v14 < 0.05 and s2.white or v14 < 0.11 and s2.pale or v14 < 0.2 and s2.green or s2.moss
					elseif v17 < 0.67 then
						v18 = v14 < 0.08 and s2.pale or v14 < 0.17 and s2.green or s2.moss
					else
						v18 = v14 < 0.12 and s2.green or v14 < 0.22 and s2.moss or s2.dusk
					end

					list[#list + 1] = {
						floor(cosA + nx * j + 0.5),
						floor(sinA + ny * j + 0.5),
						v18,
						v17
					}
				end
			end

			table.sort(list, function(a, b)
				return a[4] > b[4]
			end)

			for k, item in ipairs(list) do
				fn3(item[3])
				fn4(lg, v2, item[1], item[2])
			end

			if v5 < 1 then
				local v19 = v4 + (v3 - v4) * v5
				local cosA3 = cos(v8) * v19 * face
				local sinA3 = sin(v8) * v19 * 0.5

				for i2 = 0, 3 do
					local v20 = 2 + i2 * 2 + floor(v1 * 40) % 2
					local v21 = v8 + math.pi / 2

					fn3(i2 < 2 and s2.white or s2.pale)
					fn4(lg, v2, floor(cosA3 + cos(v21) * v20 * face + fn5(i2 + floor(v1 * 30)) * 2 + 0.5), floor(sinA3 + sin(v21) * v20 * 0.5 + 0.5))
				end
			end
		end
	end

	for i3, item2 in ipairs(fx.hits or {}) do
		local v22 = v1 and v1 - 0.08 - (i3 - 1) * 0.05

		if v22 and v22 > 0 and v22 < 0.45 then
			local v23 = moon_bolt.grid(item2.x, item2.y, pixel)
			local v24 = max(6, floor((item2.half or 16) / pixel + 0.5))
			local v25, v26 = fn9(v22, 0, 0.07, 0.08, 0.2)

			M.stroke(lg, v23, -9 * (fx.face or 1), -v24 * 0.5, 9 * (fx.face or 1), v24 * 0.6, 0.18 * (fx.face or 1), v25, v26, 2, fn8(v22, M.RAKE))
		end
	end

	lg.pop()
end

function M.drawPhantom(fx)
	local lg = love.graphics
	local pixel = fx.pixel or 2

	M.begin(lg)
	M.drawAura(lg, fx, M.aura(fx), M.SOUL, 3)

	local v1 = M.since(fx)
	local sweepPose = fx.sweepPose or fx.pose
	local v2 = sweepPose and shadow_step.mask(sweepPose)

	if v1 and v2 and v1 < 0.9 then
		local v3 = M.rings(v2)
		local v4 = (v2.left + v2.right + 1) * 0.5
		local v5 = v2.bottom + 1
		local v6 = floor(max(0, 1 - v1 / 0.1) * 8 + 0.5) * (sweepPose.dy or 2)
		local v7 = v1 > 0.38 and min(1, (v1 - 0.38) / 0.45) or 0

		for i, item in ipairs(v3[1]) do
			local v8 = fn5(item.c * 3.7 + item.r * 1.3)

			if v7 <= v8 then
				fn3((item.top or v8 > 0.8) and s2.pale or s2.green)
				fn13(lg, sweepPose, item.c, item.r, 0, v6, 2, v4, v5)
			elseif v8 >= v7 - 0.15 then
				local dx = sweepPose.dx or 2
				local dy = sweepPose.dy or 2
				local v9 = sweepPose.x0 + (v4 + (item.c - v4) * 2) * dx + (dx < 0 and dx * 2 or 0)
				local v10 = sweepPose.y0 + (v5 + (item.r - v5) * 2) * dy + v6 - floor((v7 - v8) * 60) * pixel

				fn3(v8 > v7 - 0.07 and s2.pale or s2.green)
				lg.rectangle("fill", v9 + abs(dx) * 0.5, v10 + dy * 0.5, pixel, pixel)
			end
		end

		for j, cell in ipairs(v2.cells) do
			if fn5(cell.c * 5.1 + cell.r * 2.9 + floor(v1 * 8)) > 0.9 and v7 <= fn5(cell.c + cell.r * 7) then
				fn3(s2.moss)
				fn13(lg, sweepPose, cell.c, cell.r, 0, v6, 2, v4, v5)
			end
		end

		local v11 = fn12(fx)
		local v12 = (fx.radius or 70) / pixel
		local face = fx.face or 1
		local v13, v14 = fn9(v1, 0.1, 0.12, 0.1, 0.28)

		M.stroke(lg, v11, -v12 * 0.55 * face, -v12 * 0.95, v12 * face, v12 * 0.38, -0.38 * face, v13, v14, 3.2, fn8(v1 - 0.1, M.RAKE))
		M.stroke(lg, v11, -v12 * 0.45 * face, -v12 * 0.8, v12 * 0.9 * face, v12 * 0.3, -0.36 * face, v13 * 0.9, v14 * 0.9, 1.4, fn8(v1 - 0.12, M.RAKE))
	end

	for k, item2 in ipairs(fx.hits or {}) do
		local v15 = v1 and v1 - 0.16 - (k - 1) * 0.03

		if v15 and v15 > 0 and v15 < 0.45 then
			local v16 = moon_bolt.grid(item2.x, item2.y, pixel)
			local v17 = max(6, floor((item2.half or 16) / pixel + 0.5))
			local v18, v19 = fn9(v15, 0, 0.07, 0.08, 0.2)

			M.stroke(lg, v16, -7 * (fx.face or 1), -v17 * 0.9, 6 * (fx.face or 1), v17 * 0.8, -0.2 * (fx.face or 1), v18, v19, 1.8, fn8(v15, M.RAKE))

			if v15 < 0.25 then
				for i2 = 0, 5 do
					local v20 = i2 / 6 * s1 + k

					fn3(i2 % 2 == 0 and s2.pale or s2.green)
					fn4(lg, v16, floor(cos(v20) * (3 + v15 * 24) + 0.5), floor(sin(v20) * (3 + v15 * 16) + 0.5))
				end
			end
		end
	end

	lg.pop()
end

function M.drawAfterimages(fx)
	local lg = love.graphics
	local pixel = fx.pixel or 2

	M.begin(lg)
	M.drawAura(lg, fx, M.aura(fx), M.SOUL, 3)

	local v1 = M.since(fx)
	local sweepPose = fx.sweepPose or fx.pose
	local v2 = sweepPose and shadow_step.mask(sweepPose)
	local sweepCx = fx.sweepCx or fx.cx or fx.x
	local sweepCy = fx.sweepCy or fx.cy or fx.y

	if v1 and v2 then
		for i, item in ipairs(fx.hits or {}) do
			local v3 = v1 - (i - 1) * 0.03

			local function fn18(a1)
				local v18 = 1 - (1 - max(0, min(1, a1 / 0.12)))^2

				return (item.x - sweepCx) * v18, (item.y - sweepCy) * v18
			end

			if v3 > 0 and v3 < 0.55 then
				local v4 = M.rings(v2)
				local v5 = v3 > 0.3 and (v3 - 0.3) / 0.25 or 0

				for j = 2, 0, -1 do
					local v6 = v3 - j * 0.035

					if v6 > 0 then
						local v7, v8 = fn18(v6)
						local v9, v10 = floor(v7 + 0.5), floor(v8 + 0.5)

						for k, item2 in ipairs(v4[1]) do
							local v11 = fn5(item2.c * 4.3 + item2.r * 2.1 + j)

							if v5 <= v11 and (j == 0 or v11 > 0.3 + j * 0.2) then
								fn3(j == 0 and ((item2.top or v3 < 0.1) and s2.pale or s2.green) or j == 1 and s2.moss or s2.dusk)
								fn13(lg, sweepPose, item2.c, item2.r, v9, v10)
							end
						end

						if j == 0 then
							for i2, cell in ipairs(v2.cells) do
								if v5 <= fn5(cell.c * 6.7 + cell.r * 3.1) then
									fn3(cell.edge and s2.green or cell.ink and s2.ink or s2.dusk)
									fn13(lg, sweepPose, cell.c, cell.r, v9, v10)
								end
							end
						end
					end
				end
			end

			local v12 = v1 - 0.12 - (i - 1) * 0.03

			if v12 > 0 and v12 < 0.45 then
				local v13 = moon_bolt.grid(item.x, item.y, pixel)
				local v14 = max(6, floor((item.half or 16) / pixel + 0.5))

				for i3 = 0, 1 do
					local v15 = i3 == 0 and 1 or -1
					local v16, v17 = fn9(v12, i3 * 0.04, 0.06, 0.07, 0.2)

					M.stroke(lg, v13, -7 * v15, -v14 * 0.85, 7 * v15, v14 * 0.85, 0.16 * v15, v16, v17, 1.6, fn8(v12 - i3 * 0.04, M.RAKE))
				end
			end
		end
	end

	lg.pop()
end

local s3 = {
	ink = s2.ink,
	soot = fn1(70, 66, 65),
	dusk = s2.dusk,
	navy = s2.navy,
	slate = fn1(117, 143, 165),
	steel = fn1(149, 185, 205),
	ice = s2.ice,
	cyan = fn1(169, 239, 246),
	pale = fn1(219, 253, 253),
	white = s2.white,
	green = s2.green,
	moss = s2.moss
}

M.P2 = s3
M.SOUL2 = {
	s3.cyan,
	s3.steel,
	s3.white,
	s3.pale
}
M.CLAW2 = {
	{
		s3.cyan,
		s3.white
	},
	{
		s3.steel,
		s3.pale
	},
	{
		s3.navy,
		s3.cyan
	}
}
M.SEVER = {
	{
		s3.cyan,
		s3.pale,
		s3.white
	},
	{
		s3.steel,
		s3.cyan,
		s3.pale
	},
	{
		s3.dusk,
		s3.navy,
		s3.steel
	}
}

local function fn14(fx, a1)
	local pose = fx.pose
	local bodyBounds = pose and pose.asset and pose.asset.bodyBounds
	local pixel = fx.pixel or 2
	local v1 = bodyBounds and bodyBounds.w * 0.5 * abs(pose.dx or 2) / pixel + 1 or 8
	local v2 = bodyBounds and bodyBounds.h * 0.5 * abs(pose.dy or 2) / pixel + 1 or 11

	return cos(a1) * v1 * (fx.face or 1), sin(a1) * v2
end

local function fn15(lg, fx, pose, a1, a2, a3)
	local v1 = M.rings(a1)
	local bodyBounds = pose.asset and pose.asset.bodyBounds
	local v2 = bodyBounds and bodyBounds.x + bodyBounds.w * 0.5 or (a1.left + a1.right + 1) * 0.5
	local v3 = bodyBounds and bodyBounds.y + bodyBounds.h * 0.5 or (a1.top + a1.bottom + 1) * 0.5

	fn3(a3)

	for i, item in ipairs(v1[1]) do
		fn13(lg, pose, item.c, item.r, 0, 0, a2, v2, v3)
	end
end

local function fn16(lg, fx)
	local v1 = M.aura(fx)

	M.drawAura(lg, fx, v1, M.SOUL2, 2)

	local v2 = M.since(fx)
	local pose = fx.pose
	local v3 = pose and shadow_step.mask(pose)

	if v3 and (not v2 and (fx.t or 0) > 0.3 or v2 and v2 < 0.22) then
		local v4 = M.rings(v3)

		fn3(v2 and v2 < 0.08 and s3.cyan or s3.slate)

		for i, item in ipairs(v4[2]) do
			shadow_step.rect(lg, pose, item.c, item.r)
		end
	end
end

function M.drawSoulTempest(fx)
	local lg = love.graphics
	local pixel = fx.pixel or 2

	M.begin(lg)
	fn16(lg, fx)

	local v1 = M.since(fx)
	local pose = fx.pose
	local v2 = pose and shadow_step.mask(pose)

	if v1 and v2 then
		for i = 0, 1 do
			local v3 = (v1 - i * 0.07) / 0.3

			if v3 > 0 and v3 < 1 then
				fn15(lg, fx, pose, v2, 1.15 + v3 * (i == 0 and 0.55 or 0.85), v3 < 0.25 and s3.pale or v3 < 0.55 and s3.cyan or v3 < 0.8 and s3.steel or s3.navy)
			end
		end
	end

	if v1 then
		local v4 = fn12(fx)
		local v5 = {}

		for j = 0, 7 do
			local v6 = j % 2
			local v7 = j / 8 * s1 + 0.3
			local v8, v9 = fn14(fx, v7)
			local v10, v11 = fn10(fx, v7, 0.97)
			local v12 = v10 - v8
			local v13 = v11 - v9
			local dist = sqrt(v12 * v12 + v13 * v13)
			local v14 = -v13 / dist
			local v15 = v12 / dist

			for k = 0, 3 do
				local v16 = k - 1.5
				local v17 = v6 * 0.08 + j * 0.01 + abs(v16) * 0.012
				local v18, v19 = fn9(v1, v17, 0.1, 0.09, 0.28)
				local v20 = 1 - abs(v16) * 0.12

				M.stroke(lg, v4, v8 + v14 * v16 * 3, v9 + v15 * v16 * 3, v8 + v12 * v20 + v14 * v16 * 4, v9 + v13 * v20 + v15 * v16 * 4, 0.15, v18, v19, abs(v16) < 1 and 1.6 or 1.1, fn8(v1 - v17, M.CLAW2), v5)
			end
		end

		M.flush(lg, v4, v5)

		if v1 < 0.14 then
			fn2().star(lg, v4, 0, 0, floor((1 - v1 / 0.14) * 7 + 0.5), s3.cyan, s3.white)
		end
	end

	for i2, item in ipairs(fx.hits or {}) do
		local v21 = v1 and v1 - 0.07 - (i2 - 1) * 0.035

		if v21 and v21 > 0 and v21 < 0.6 then
			local v22 = moon_bolt.grid(item.x, item.y, pixel)
			local v23 = item.x >= (fx.cx or fx.x) and 1 or -1
			local v24 = max(6, floor((item.half or 16) / pixel + 0.5))
			local v25 = {}

			for i3 = 0, 3 do
				local v26 = (i3 - 1.5) * 3.2
				local v27, v28 = fn9(v21, i3 * 0.015, 0.07, 0.07, 0.2)

				M.stroke(lg, v22, (-5 + v26) * v23, -v24 * 0.85, (4 + v26) * v23, v24 * 0.85, 0.18 * v23, v27, v28, 1.2, fn8(v21 - i3 * 0.015, M.CLAW2), v25)
			end

			local v29, v30 = fn9(v21, 0.1, 0.06, 0.06, 0.18)

			M.stroke(lg, v22, 0, -v24 - 4, 0, v24 + 4, 0, v29, v30, 2.2, fn8(v21 - 0.1, M.SEVER), v25)
			M.flush(lg, v22, v25)

			if v21 > 0.1 and v21 < 0.45 then
				local v31 = (v21 - 0.1) / 0.35

				for i4 = 0, 7 do
					local v32 = i4 / 8 * s1 + i2 * 0.5
					local v33 = 3 + v31 * 14

					fn3(v31 < 0.4 and s3.pale or v31 < 0.7 and s3.cyan or s3.steel)
					fn4(lg, v22, floor(cos(v32) * v33 + 0.5), floor(sin(v32) * v33 * 0.75 + 0.5))

					if v31 < 0.5 then
						fn4(lg, v22, floor(cos(v32) * (v33 - 1) + 0.5), floor(sin(v32) * (v33 - 1) * 0.75 + 0.5))
					end
				end
			end
		end
	end

	lg.pop()
end

function M.drawSoulSplit(fx)
	local lg = love.graphics
	local pixel = fx.pixel or 2

	M.begin(lg)
	fn16(lg, fx)

	local v1 = M.since(fx)
	local sweepPose = fx.sweepPose or fx.pose
	local v2 = sweepPose and shadow_step.mask(sweepPose)

	if v1 and v2 and v1 < 1.1 then
		local v3 = M.rings(v2)

		if sweepPose.asset then
			local bodyBounds = sweepPose.asset.bodyBounds
		end

		local v4 = (v2.left + v2.right + 1) * 0.5
		local v5 = v2.bottom + 1
		local v6 = -floor(min(1, v1 / 0.14) * 6 + 0.5) * (sweepPose.dy or 2)
		local v7 = v1 > 0.5 and min(1, (v1 - 0.5) / 0.5) or 0

		for i, cell in ipairs(v2.cells) do
			if cell.edge and v7 <= fn5(cell.c * 3.1 + cell.r * 5.3) then
				fn3(s3.steel)
				fn13(lg, sweepPose, cell.c, cell.r, 0, v6, 2, v4, v5)
			end
		end

		for j, item in ipairs(v3[1]) do
			local v8 = fn5(item.c * 3.7 + item.r * 1.3)

			if v7 <= v8 then
				fn3(item.top and s3.pale or s3.cyan)
				fn13(lg, sweepPose, item.c, item.r, 0, v6, 2, v4, v5)
			elseif v8 >= v7 - 0.2 then
				local dx = sweepPose.dx or 2
				local dy = sweepPose.dy or 2
				local v9 = sweepPose.x0 + (v4 + (item.c - v4) * 2) * dx + (dx < 0 and dx * 2 or 0)
				local v10 = sweepPose.y0 + (v5 + (item.r - v5) * 2) * dy + v6 - floor((v7 - v8) * 50) * pixel

				fn3(v8 > v7 - 0.1 and s3.pale or s3.cyan)
				lg.rectangle("fill", v9 + abs(dx) * 0.5, v10, pixel, pixel)
			end
		end

		local v11 = fn12(fx)
		local v12 = (fx.radius or 80) / pixel
		local face = fx.face or 1
		local v13 = {}
		local v14, v15 = fn9(v1, 0.12, 0.12, 0.1, 0.3)

		M.stroke(lg, v11, -v12 * 0.8 * face, -v12 * 0.95, v12 * face, v12 * 0.4, -0.3 * face, v14, v15, 3.4, fn8(v1 - 0.12, M.SEVER), v13)

		local v16, v17 = fn9(v1, 0.2, 0.12, 0.1, 0.3)

		M.stroke(lg, v11, v12 * 0.8 * face, -v12 * 0.95, -v12 * face, v12 * 0.4, 0.3 * face, v16, v17, 3.4, fn8(v1 - 0.2, M.SEVER), v13)
		M.flush(lg, v11, v13)
	end

	for k, item2 in ipairs(fx.hits or {}) do
		local v18 = v1 and v1 - 0.22 - (k - 1) * 0.03

		if v18 and v18 > 0 and v18 < 0.6 then
			local v19 = moon_bolt.grid(item2.x, item2.y, pixel)
			local v20 = max(6, floor((item2.half or 16) / pixel + 0.5))
			local v21 = {}
			local v22, v23 = fn9(v18, 0, 0.06, 0.1, 0.25)

			M.stroke(lg, v19, -12, -1, 12, 1, 0.02, v22, v23, 1.4, fn8(v18, M.SEVER), v21)
			M.flush(lg, v19, v21)

			if v18 > 0.05 and v18 < 0.2 then
				fn3(s3.white)

				for i2 = -2, 2 do
					fn4(lg, v19, -5, i2)
					fn4(lg, v19, 5, i2)
				end
			end

			if v18 > 0.1 then
				local v24 = (v18 - 0.1) / 0.5

				for i3 = 0, 2 do
					local v25 = (i3 - 1) * 4
					local v26 = -floor(v24 * (v20 + 8) + 0.5) - i3

					fn3(v24 < 0.5 and s3.pale or s3.cyan)
					fn4(lg, v19, v25, v26)
					fn3(s3.steel)
					fn4(lg, v19, v25, v26 + 1)
				end
			end
		end
	end

	lg.pop()
end

M.DOMAIN = {
	hold = 0.6,
	back = 0.45,
	spread = 0.16
}

local function fn17(fx)
	local v1 = M.since(fx)

	if not v1 then
		return min(0.18, (fx.t or 0) / 0.48 * 0.18)
	end

	local DOMAIN = M.DOMAIN

	if v1 < DOMAIN.spread then
		return 0.18 + 0.82 * (1 - (1 - v1 / DOMAIN.spread)^3)
	end

	if v1 < DOMAIN.hold then
		return 1
	end

	return max(0, 1 - ((v1 - DOMAIN.hold) / DOMAIN.back)^2)
end

function M.drawSoulGround(fx)
	local v1 = fn17(fx)

	if v1 <= 0.02 then
		return
	end

	local lg = love.graphics
	local pixel = fx.pixel or 2

	M.begin(lg)

	local v2 = moon_bolt.grid(fx.x, fx.footY - pixel, pixel)
	local v3 = (fx.radius or 80) / pixel * v1
	local v4 = v3 * 0.5

	for i = -floor(v4), floor(v4) do
		local v5 = floor(v3 * sqrt(max(0, 1 - (i / (v4 + 0.5))^2)) + 0.5)

		for j = -v5, v5 do
			local v6 = sqrt((j / max(1, v3))^2 + (i / max(1, v4))^2)

			fn3(v6 > 0.94 and s3.cyan or v6 > 0.86 and s3.navy or v6 > 0.8 and s3.slate or (j + i) % 2 == 0 and s3.dusk or s3.dusk)
			fn4(lg, v2, j, i)
		end
	end

	lg.pop()
end

function M.drawGround(bf)
	for i, fx in ipairs(bf and bf.vfx or {}) do
		if fx.kind == "reapers_dance" and not fx.finished and fx.style == "soul_domain" then
			M.drawSoulGround(fx)
		end
	end
end

function M.drawSoulDomain(fx)
	local lg = love.graphics
	local pixel = fx.pixel or 2

	M.begin(lg)
	fn16(lg, fx)

	local v1 = M.since(fx)

	if v1 then
		local v2 = moon_bolt.grid(fx.x, fx.footY - pixel, pixel)
		local v3 = (fx.radius or 80) / pixel
		local v4 = {}

		for i = 0, 9 do
			local v5 = i / 10 * s1 + 0.15
			local cosA = cos(v5) * v3 * 0.82 * (fx.face or 1)
			local sinA = sin(v5) * v3 * 0.41
			local v6 = 0.08 + i % 5 * 0.025
			local v7, v8 = fn9(v1, v6, 0.1, 0.1, 0.26)

			M.stroke(lg, v2, cosA, sinA, cosA * 0.55, sinA * 0.55 - 12, i % 2 == 0 and 0.35 or -0.35, v7, v8, 1.6, fn8(v1 - v6, M.CLAW2), v4)
		end

		M.flush(lg, v2, v4)
	end

	for j, item in ipairs(fx.hits or {}) do
		local v9 = v1 and v1 - 0.1 - (j - 1) * 0.04

		if v9 and v9 > 0 and v9 < 0.55 then
			local v10 = moon_bolt.grid(item.x, item.y, pixel)
			local v11 = max(6, floor((item.half or 16) / pixel + 0.5))
			local v12 = {}
			local v13, v14 = fn9(v9, 0, 0.08, 0.08, 0.22)

			M.stroke(lg, v10, -3, v11 + 3, 4, -v11 - 6, 0.3, v13, v14, 2.4, fn8(v9, M.SEVER), v12)
			M.flush(lg, v10, v12)

			if v9 < 0.3 then
				for k = 0, 5 do
					local v15 = -math.pi * (k + 0.5) / 6
					local v16 = 2 + v9 * 22

					fn3(v9 < 0.12 and s3.pale or s3.cyan)
					fn4(lg, v10, floor(cos(v15) * v16 + 0.5), v11 + floor(sin(v15) * v16 * 0.6 + 0.5))
				end
			end
		end
	end

	lg.pop()
end

function M.draw(fx)
	if fx.finished then
		return
	end

	if fx.style == "soul_tempest" then
		return M.drawSoulTempest(fx)
	end

	if fx.style == "soul_split" then
		return M.drawSoulSplit(fx)
	end

	if fx.style == "soul_domain" then
		return M.drawSoulDomain(fx)
	end

	if fx.style == "whirl" then
		return M.drawWhirl(fx)
	end

	if fx.style == "phantom" then
		return M.drawPhantom(fx)
	end

	if fx.style == "afterimage" then
		return M.drawAfterimages(fx)
	end

	if fx.style == "rend" then
		return M.drawRend(fx)
	end

	if fx.style == "gale" then
		return M.drawGale(fx)
	end

	if fx.style == "talons" then
		return M.drawTalons(fx)
	end

	if fx.style == "circle" then
		return M.drawCircle(fx)
	end

	if fx.style == "twin" then
		return M.drawTwin(fx)
	end

	if fx.style == "spectral" then
		return M.drawSpectral(fx)
	end

	if fx.style == "waltz" then
		return M.drawWaltz(fx)
	end

	return M.drawRake(fx)
end

return M
