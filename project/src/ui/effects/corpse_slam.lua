-- Submodule: src.ui.effects.corpse_slam

local moon_bolt = require("src.ui.effects.moon_bolt")

local M = {
	LIFE = 0.75,
	SQUASH = 0.45
}
local floor = math.floor
local max = math.max
local min = math.min
local sin = math.sin
local cos = math.cos
local pi = math.pi
local abs = math.abs

local function fn1(a1)
	return {
		tonumber(a1:sub(1, 2), 16) / 255,
		tonumber(a1:sub(3, 4), 16) / 255,
		tonumber(a1:sub(5, 6), 16) / 255
	}
end

local s1 = {
	ink = fn1("2B2928"),
	blood = fn1("901000"),
	red = fn1("D01000"),
	skin = fn1("A7A7BF"),
	shade = fn1("777797"),
	pale = fn1("D8F8F8"),
	cloth = fn1("705030"),
	dust = fn1("EBE3D4"),
	dusk = fn1("C2B8A6"),
	clod = fn1("8A6A48")
}

M.P = s1
M.STYLES = {
	"dust_slam",
	"gore_slam",
	"grave_wave",
	"crack_slam"
}
M.STYLE = "grave_wave"

local s2 = 0.08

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

local function fn6(a1, a2, a3, a4)
	a1.rectangle("fill", a2.ox + (a3 - 0.5) * a2.px, a2.oy + (a4 - 0.5) * a2.px, a2.px, a2.px)
end

local function fn7(a1, a2, a3, a4, a5, a6, a7, a8, a9)
	for i = 1, a4 do
		local v1 = fn4(a5 + i * 1.3) < 0.5 and -1 or 1
		local v2 = (0.4 + fn4(a5 + i * 2.9) * 0.6) * a6 * a7
		local v3 = (4 + fn4(a5 + i * 4.1) * 5) * sin(a7 * pi)
		local v4 = (fn4(a5 + i * 6.7) - 0.5) * 6 * a7
		local v5 = floor(v1 * v2 + 0.5)
		local v6 = floor(v4 * M.SQUASH - v3 + 0.5)

		fn5(a3[(i - 1) % #a3 + 1], a8 * (1 - fn3((a7 - 0.7) / 0.3)))
		fn6(a1, a2, v5, v6)

		if (a9 or 1) > 1 and i % 2 == 0 then
			fn6(a1, a2, v5 + v1, v6)
		end
	end
end

local function fn8(a1, a2, a3, a4, a5)
	local v1 = fn2(a4 / 0.3)
	local v2 = 3 + (a5 - 3) * (1 - (1 - v1)^2)
	local v3 = fn3(a4 / s2) * (1 - fn3((a4 - 0.12) / 0.25))

	if v3 > 0 then
		local seen = {}

		for i = 0, 1 do
			local v4 = v2 - i
			local v5 = floor(v4 * 7) + 8

			for j = 0, v5 - 1 do
				local v6 = j / v5 * 2 * pi
				local v7 = floor(cos(v6) * v4 + 0.5)
				local v8 = floor(sin(v6) * v4 * M.SQUASH + 0.5)
				local v9 = v7 * 4096 + v8

				if not seen[v9] then
					seen[v9] = true

					fn5(i == 0 and s1.dust or s1.dusk, v3 * (i == 0 and 0.85 or 0.7))
					fn6(a1, a2, v7, v8)
				end
			end
		end
	end

	for k = 1, 4 do
		local v10 = k % 2 == 0 and -1 or 1
		local v11 = fn2((a4 - k * 0.02) / 0.5)

		if v11 > 0 and v11 < 1 then
			local v12 = v10 * (3 + (a5 * 0.55 + k) * (1 - (1 - v11)^2))
			local v13 = -1 - v11 * (2 + k % 3)
			local v14 = v11 < 0.5 and 2 or 1

			fn5(s1.dust, 0.85 * (1 - fn3((v11 - 0.4) / 0.6)))

			for i2 = 0, 1 do
				for i3 = -v14, v14 do
					if i2 ~= 1 or abs(i3) ~= v14 then
						fn6(a1, a2, floor(v12 + i3 + 0.5), floor(v13 - i2 + 0.5))
					end
				end
			end
		end
	end

	fn7(a1, a2, {
		s1.clod,
		s1.cloth,
		s1.ink
	}, 7, 3, a5 * 0.8, fn2(a4 / 0.55), 1, 2)
end

local function fn9(a1, a2, a3, a4, a5)
	for i = 1, 9 do
		local v1 = fn4(i * 3.3) * 2 * pi
		local v2 = (0.15 + fn4(i * 5.1) * 0.55) * a5
		local v3 = fn3((a4 - i * 0.008) / 0.08)
		local v4 = v3 * (1 - fn3((a4 - 0.35) / 0.35))

		if v4 > 0 then
			local cosA = cos(v1) * v2 * v3
			local sinA = sin(v1) * v2 * v3 * M.SQUASH
			local v5 = 1 + floor(fn4(i * 7.9) * 2 + 0.5)

			fn5(s1.blood, v4)

			for j = -v5, v5 do
				for k = -v5 - 1, v5 + 1 do
					if (k / (v5 + 1))^2 + (j / max(1, v5 * 0.7))^2 <= 1 then
						fn6(a1, a2, floor(cosA + k + 0.5), floor(sinA + j * 0.6 + 0.5))
					end
				end
			end

			if i % 3 == 0 then
				fn5(s1.red, v4 * 0.9)
				fn6(a1, a2, floor(cosA + 0.5), floor(sinA + 0.5))
			end
		end
	end

	fn5(s1.blood, fn3(a4 / s2) * (1 - fn3((a4 - 0.35) / 0.35)))

	for i2 = -3, 3 do
		fn6(a1, a2, i2, 0)
	end

	for i3 = -2, 2 do
		fn6(a1, a2, i3, -1)
		fn6(a1, a2, i3, 1)
	end

	fn7(a1, a2, {
		s1.blood,
		s1.blood,
		s1.red
	}, 7, 11, a5 * 0.9, fn2(a4 / 0.5), 1)
end

local function fn10(a1, a2, a3, a4, a5)
	local CorpseSlam = require("src.game.unit_abilities").corpse_slam
	local v1, v2, v3, v4 = CorpseSlam.ripples(a4, a5)

	for i = -1, 1, 2 do
		local v5 = floor(i * v1 + 0.5)

		for j = -v2, v2 do
			local v6 = CorpseSlam.crest(j, v2, v3)

			for k = 0, v6 do
				fn5(k == v6 and s1.skin or k == 0 and s1.ink or s1.shade, v4 * (k == 0 and 0.7 or 1))
				fn6(a1, a2, v5 + j, -k)
			end

			fn5(s1.ink, v4 * 0.8)
			fn6(a1, a2, v5 + j, -v6 - 1)
		end
	end

	for i2 = 1, 6 do
		local v7 = fn2((a4 - i2 * 0.03) / 0.6)

		if v7 > 0 and v7 < 1 then
			fn5(s1.pale, (1 - v7) * 0.8)
			fn6(a1, a2, floor((fn4(i2 * 2.3) - 0.5) * a5 * 1.2 + 0.5), floor(-v7 * (6 + fn4(i2 * 8.1) * 6) + 0.5))
		end
	end
end

local function fn11(a1, a2, a3, a4, a5)
	local v1 = fn3(a4 / 0.1)
	local v2 = 1 - fn3((a4 - 0.4) / 0.3)

	if v2 > 0 then
		for i = 1, 4 do
			local v3 = i % 2 == 0 and -1 or 1
			local v4 = (fn4(i * 4.7) - 0.5) * 2
			local v5 = floor((0.5 + fn4(i * 9.2) * 0.45) * a5 * v1 + 0.5)
			local count = 0

			for j = 1, v5 do
				local v6 = fn4(i * 13 + j * 1.7)

				if v6 < 0.22 then
					count = count - 1
				elseif v6 > 0.78 then
					count = count + 1
				end

				local v7 = v3 * j
				local v8 = floor(count + v4 * j * M.SQUASH + 0.5)
				local v9 = v2 * (1 - (j / (v5 + 3))^2)

				fn5(s1.dusk, v9 * 0.7)
				fn6(a1, a2, v7, v8 - 1)
				fn5(s1.ink, v9)
				fn6(a1, a2, v7, v8)

				if j <= 3 then
					fn6(a1, a2, v7, v8 + 1)
				end
			end
		end
	end

	fn7(a1, a2, {
		s1.skin,
		s1.shade,
		s1.ink
	}, 5, 21, a5 * 0.7, fn2(a4 / 0.5), 1, 2)
end

local s3 = {
	dust_slam = fn8,
	gore_slam = fn9,
	grave_wave = fn10,
	crack_slam = fn11
}

function M.draw(self)
	if not self or not self.impactAt or not self.ix then
		return
	end

	local v1 = (self.t or 0) - self.impactAt

	if v1 < 0 or v1 > M.LIFE then
		return
	end

	local lg = love.graphics
	local pixel = self.pixel or 2

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha")

	local v2 = moon_bolt.grid(self.ix, self.iy, pixel)
	local v3 = (require("src.game.unit_abilities").corpse_slam.SPLASH or 35) / pixel

	;(s3[self.style] or s3[M.STYLE])(lg, v2, self, v1, v3)
	lg.pop()
end

function M.drawGround(bf)
	for i, item in ipairs(bf and bf.vfx or {}) do
		if item.kind == "corpse_slam" and item.impactAt and not item.finished then
			M.draw(item)
		end
	end
end

return M
