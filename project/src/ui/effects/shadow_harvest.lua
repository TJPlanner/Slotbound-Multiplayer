-- Submodule: src.ui.effects.shadow_harvest

local M = {
	arrive = 0.55,
	duration = 0.8
}
local floor = math.floor
local max = math.max
local min = math.min
local sin = math.sin
local s1 = {
	ink = {
		0.07,
		0.04,
		0.12
	},
	deep = {
		0.22,
		0,
		0.45
	},
	mid = {
		0.45,
		0.06,
		0.68
	},
	light = {
		0.68,
		0.38,
		0.94
	},
	core = {
		0.87,
		0.74,
		0.99
	}
}
local s2 = {
	0,
	8,
	2,
	10,
	12,
	4,
	14,
	6,
	3,
	11,
	1,
	9,
	15,
	7,
	13,
	5
}

local function fn1(a1)
	return max(0, min(1, a1))
end

local function fn2(a1)
	a1 = fn1(a1)

	return a1 * a1 * (3 - 2 * a1)
end

local function fn3(a1)
	a1 = fn1(a1)

	return 1 - (1 - a1)^3
end

local function fn4(a1, a2, a3)
	if a3 >= 1 then
		return true
	end

	if a3 <= 0 then
		return false
	end

	return a3 > (s2[a2 % 4 * 4 + a1 % 4 + 1] + 0.5) / 16
end

local function fn5(lg, a1, a2)
	lg.setColor(a1[1], a1[2], a1[3], a2 or 1)
end

local function fn6(lg, a1, a2, pixel)
	lg.rectangle("fill", a1 * pixel, a2 * pixel, pixel, pixel)
end

local function fn7(a1, pixel)
	return floor(a1 / pixel + 0.5)
end

function M.draw(self)
	local elapsed = self.t or 0

	if self.finished or elapsed > 0.78 or not self.from or not self.to then
		return
	end

	local lg = love.graphics
	local pixel = self.pixel or 2

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	local v1 = self.to.x
	local v2 = self.to.footY - pixel * 1.5
	local v3 = self.from.x
	local v4 = self.from.footY - pixel * 1.5
	local v5 = fn3(elapsed / 0.16)
	local v6 = fn2((elapsed - 0.26) / 0.29)
	local v7 = fn1((elapsed - 0.12) / 0.1)
	local v8 = 1 - fn1((elapsed - 0.6) / 0.16)
	local v9 = v1 + (v3 - v1) * v5
	local v10 = v2 + (v4 - v2) * v5

	if elapsed >= 0.26 then
		v9, v10 = v3 + (v1 - v3) * v6, v4 + (v2 - v4) * v6
	end

	if v7 > 0 and v6 < 1 then
		local v11 = (1 + 2 * v7) * (1 - 0.4 * v6)
		local v12 = (0.6 + 0.9 * v7) * (1 - 0.4 * v6)
		local v13 = fn7(v9, pixel)
		local v14 = fn7(v10, pixel)

		for i = -2, 2 do
			for j = -4, 4 do
				local v15 = (j / v11)^2 + (i / v12)^2

				if v15 <= 1 then
					fn5(lg, i < 0 and v15 > 0.45 and s1.mid or s1.ink, 0.92)
					fn6(lg, v13 + j, v14 + i, pixel)
				end
			end
		end
	end

	for k = 0, 1 do
		local v16 = k == 0 and -1 or 1
		local v17

		for i2 = 0, 48 do
			local v18 = i2 / 48
			local sinA = sin(v18 * 8 + elapsed * 20 + k * 2.3) * (0.6 + 1.2 * sin(v18 * math.pi))
			local v19 = v1 + (v9 - v1) * v18
			local v20 = v2 + (v10 - v2) * v18 + (v16 * 0.8 + sinA) * pixel
			local v21 = fn7(v19, pixel)
			local v22 = fn7(v20, pixel)
			local v23 = v22 * 8192 + v21

			if v23 ~= v17 and fn4(v21, v22, v8) then
				v17 = v23

				fn5(lg, v18 > 0.9 and s1.light or v18 > 0.7 and s1.mid or v18 < 0.15 and s1.deep or s1.ink)
				fn6(lg, v21, v22, pixel)

				if v18 <= 0.9 then
					fn5(lg, v18 > 0.7 and s1.light or s1.mid)
					fn6(lg, v21, v22 - 1, pixel)
				end
			end
		end
	end

	local v24 = fn1((elapsed - 0.5) / 0.08) * (1 - fn1((elapsed - 0.6) / 0.16))

	if v24 > 0 then
		local v25 = fn7(v1, pixel)
		local v26 = fn7(v2, pixel)

		for i3 = -2, 2 do
			for i4 = -8, 8 do
				local v27 = (i4 / 7.5)^2 + (i3 / 2.2)^2

				if v27 <= 1 and v27 > 0.55 and fn4(v25 + i4, v26 + i3, v24) then
					fn5(lg, i3 < 0 and s1.light or s1.mid)
					fn6(lg, v25 + i4, v26 + i3, pixel)
				end
			end
		end

		for i5 = 0, 2 do
			local v28 = fn1((elapsed - 0.52 - i5 * 0.04) / 0.18)

			if v28 > 0 and v28 < 1 then
				fn5(lg, v28 < 0.5 and s1.light or s1.core)
				fn6(lg, fn7(v1 + (i5 - 1) * 5 * pixel, pixel), fn7(v2 - v28 * 14 * pixel * 0.6, pixel), pixel)
			end
		end
	end

	lg.pop()
end

return M
