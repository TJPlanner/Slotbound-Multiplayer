-- Submodule: src.ui.effects.call_of_the_dead

local nightmare_flurry = require("src.ui.effects.nightmare_flurry")
local moon_bolt = require("src.ui.effects.moon_bolt")
local lich_bolt = require("src.ui.effects.lich_bolt")

local M = {
	SQUASH = 0.45,
	STYLE = "soul_aura",
	LORD_STYLE = "legion_aura",
	STYLES = {
		"soul_aura",
		"feet_sigil",
		"soul_spiral",
		"death_crown"
	},
	LORD_STYLES = {
		"legion_aura",
		"legion_seal",
		"legion_spiral",
		"legion_crown"
	}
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

local s1 = lich_bolt.C
local s2 = fn1("9CE8A8")
local s3 = 0.08
local s4 = 0.55
local s5 = nightmare_flurry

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

M.SKULL = {
	".ooo.",
	"oBBBo",
	"oGBGo",
	".BoB.",
	".oBo."
}

local s6 = {
	o = s1.ink,
	B = s1.bone,
	G = s1.green
}

local function fn7(a1)
	local elapsed = a1.t or 0
	local releaseAt = a1.releaseAt and 1 or fn2(elapsed / (a1.charge or 0.48))
	local v1 = a1.releaseAt and elapsed - a1.releaseAt or nil
	local endAt = a1.endAt and fn3((elapsed - a1.endAt) / 0.35) or 0

	return releaseAt, v1, fn3(elapsed / s3) * (1 - endAt)
end

local function fn8(a1)
	return a1 and fn3(a1 / s3) * (1 - fn3((a1 - 0.08) / 0.4)) or 0
end

local function fn9(a1, a2, a3, a4)
	local v1 = s5.mask(a3.data, a3.quad)
	local v2, v3, v4 = fn7(a2)

	if v4 <= 0 then
		return
	end

	local v5 = fn8(v3)
	local elapsed = a2.t or 0

	if not a4 then
		local v6 = v1.bottom - v1.topY + 6
		local v7 = v1.bottom + 3 - floor(v6 * v2)

		fn5(v5 > 0.2 and s2 or s1.green, v4)

		for i, item in ipairs(v1.outline) do
			if v7 <= item.y then
				s5.cellAt(a1, a3, item.x, item.y)
			end
		end

		if v2 > 0.45 then
			local v8 = v1.bottom + 3 - floor(v6 * (v2 - 0.45) / 0.55)

			fn5(s1.deep, v4 * 0.9)

			for j, item2 in ipairs(v1.ring) do
				if v8 <= item2.y then
					s5.cellAt(a1, a3, item2.x, item2.y)
				end
			end
		end

		if v5 > 0 then
			fn5(s1.deep, v5 * 0.6)

			for k, item3 in ipairs(s5.layer(v1, 3)) do
				s5.cellAt(a1, a3, item3.x, item3.y)
			end
		end
	else
		if v2 > 0.3 then
			local v9 = fn3((v2 - 0.3) / 0.7)

			for i2, item4 in ipairs(s5.topEdge(v1)) do
				if item4.x % 2 == 0 then
					local v10 = floor(v9 * (1.5 + 1.2 * sin(elapsed * 4 + item4.x * 0.9)) + v5 * 4 + 0.5)

					for i3 = 1, v10 do
						fn5(i3 == v10 and s2 or i3 == 1 and s1.deep or s1.green, v4 * (1 - (i3 - 1) / (v10 + 2)))
						s5.cellAt(a1, a3, item4.x, item4.y - i3)
					end
				end
			end
		end

		if v3 then
			for i4 = 1, 8 do
				local v11 = fn2((v3 - i4 * 0.03) / 0.7)

				if v11 > 0 and v11 < 1 then
					local v12 = 6 + floor(fn4(i4 * 3.7) * 20)

					fn5(i4 % 3 == 0 and s1.bone or s1.green, (1 - v11) * v4 * (i4 % 3 == 0 and s4 or 1))
					s5.cellAt(a1, a3, v12 + floor(sin(v11 * 5 + i4) + 0.5), v1.topY - 1 - floor(v11 * 16 + 0.5))
				end
			end
		end
	end
end

local function fn10(a1, a2, a3, a4)
	local v1 = s5.mask(a3.data, a3.quad)
	local v2, v3, v4 = fn7(a2)

	if v4 <= 0 then
		return
	end

	local elapsed = a2.t or 0
	local v5 = 16
	local v6 = v1.bottom - v1.topY + 8
	local v7 = v3 and v3 * 46 or 0
	local v8 = v3 and 1 - fn3((v3 - 0.15) / 0.45) or 1

	for i = 0, 1 do
		local v9 = i == 0 and {
			s1.green,
			s2
		} or {
			s1.deep,
			s1.steel
		}
		local seen = {}

		for j = 0, v6 * 3 do
			local v10 = j / 3

			if v10 <= v6 * v2 then
				local v11 = v10 * 0.42 - elapsed * 4 + i * pi
				local sinA = sin(v11)

				if sinA >= 0 == a4 then
					local v12 = 9 * (1 - v10 / v6 * 0.35)
					local v13 = floor(v5 + cos(v11) * v12 + 0.5)
					local v14 = floor(v1.bottom - v10 - v7 + 0.5)
					local v15 = v13 * 4096 + v14

					if not seen[v15] and v14 > v1.topY - 30 then
						seen[v15] = true

						fn5(sinA > 0.7 and v9[2] or v9[1], v4 * v8 * (a4 and 1 or 0.85))
						s5.cellAt(a1, a3, v13, v14)
					end
				end
			end
		end
	end

	if v3 and a4 then
		for k = 1, 10 do
			local v16 = fn2((v3 - k * 0.025) / 0.6)

			if v16 > 0 and v16 < 1 then
				local v17 = fn4(k * 2.9) * 2 * pi
				local v18 = (3 + fn4(k * 7.1) * 7) * fn3(v16)

				fn5(k % 3 == 0 and s1.bone or k % 2 == 0 and s1.green or s1.steel, (1 - v16) * v4 * (k % 3 == 0 and s4 or 1))
				s5.cellAt(a1, a3, floor(v5 + cos(v17) * v18 + 0.5), floor(v1.topY - 4 - v16 * 14 + sin(v17) * v18 * 0.5 + 0.5))
			end
		end
	end
end

local function fn11(a1, a2, a3, a4)
	local v1 = s5.mask(a3.data, a3.quad)
	local v2, v3, v4 = fn7(a2)

	if v4 <= 0 then
		return
	end

	local elapsed = a2.t or 0
	local v5 = v1.topY - 5

	for i = 0, 4 do
		local v6 = fn3((v2 - i * 0.14) / 0.2)

		if v6 > 0 then
			local v7 = i / 5 * 2 * pi + elapsed * 2 * pi / 2.8
			local sinA = sin(v7)

			if sinA >= 0 == a4 then
				local v8 = v3 and v3 * (28 + i * 4) or 0
				local v9 = v4 * v6 * (v3 and 1 - fn3((v3 - 0.1) / 0.45) or 1) * (a4 and 1 or 0.8)

				if v9 > 0 then
					local v10 = floor(16 + cos(v7) * 12 + 0.5)
					local v11 = floor(v5 + sinA * 3 - v8 + 0.5)

					for j = 1, #M.SKULL do
						local SKULL = M.SKULL[j]

						for k = 1, #SKULL do
							local v12 = s6[SKULL:sub(k, k)]

							if v12 then
								fn5(v12, v9)
								s5.cellAt(a1, a3, v10 + k - 3, v11 + j - 3)
							end
						end
					end
				end
			end
		end
	end

	if v3 and a4 then
		for i2 = 1, 10 do
			local v13 = fn2((v3 - 0.25 - i2 * 0.02) / 0.5)

			if v13 > 0 and v13 < 1 then
				local v14 = floor(16 + (fn4(i2 * 5.3) - 0.5) * 26 + 0.5)

				fn5(i2 % 2 == 0 and s1.green or s1.bone, (1 - v13) * v4 * (i2 % 2 == 0 and 1 or s4))
				s5.cellAt(a1, a3, v14, floor(v5 - 6 - v13 * 12 + 0.5))
			end
		end
	end
end

local function fn12(a1, a2, a3, a4)
	if not a4 then
		return
	end

	local v1 = s5.mask(a3.data, a3.quad)
	local v2, v3, v4 = fn7(a2)

	if not v3 or v4 <= 0 then
		return
	end

	local v5 = v4 * fn3(v3 / s3) * (1 - fn3((v3 - 0.25) / 0.45))

	if v5 <= 0 then
		return
	end

	local elapsed = a2.t or 0
	local v6 = v1.topY - 14

	for i = v1.bottom + 1, v6, -1 do
		local v7 = v5 * (1 - ((v1.bottom - i) / (v1.bottom - v6 + 1))^2)
		local v8 = 0.85 + 0.15 * sin(i * 0.5 + elapsed * 7)

		for j = -3, 3 do
			local v9 = abs(j) == 3 and s1.deep or s1.green
			local v10 = abs(j) == 3 and 0.45 or 0.5

			fn5(v9, v7 * v10 * v8)
			s5.cellAt(a1, a3, 16 + j, i)
		end

		fn5(s1.bone, v7 * s4 * 0.8 * v8)
		s5.cellAt(a1, a3, 16, i)
	end
end

local function fn13(a1, a2)
	local v1, v2, v3 = fn7(a2)

	if v3 <= 0 or not a2.gx then
		return
	end

	local v4 = moon_bolt.grid(a2.gx, a2.gy, a2.pixel or 2)
	local elapsed = a2.t or 0
	local v5 = fn3(v1 / 0.8)
	local v6 = 11
	local v7 = 4
	local v8 = 72
	local seen = {}

	for i = 0, v8 - 1 do
		if v5 >= i / v8 then
			local v9 = i / v8 * 2 * pi - pi / 2

			for j = 0, 1 do
				local v10 = floor(cos(v9) * (v6 - j) + 0.5)
				local v11 = floor(sin(v9) * (v7 - j * 0.5) + 0.5)
				local v12 = v10 * 4096 + v11

				if not seen[v12] then
					seen[v12] = true

					fn5(j == 0 and s1.gold or s1.ochre, v3)
					fn6(a1, v4, v10, v11)
				end
			end
		end
	end

	for k = 0, 7 do
		local v13 = k / 8 * 2 * pi + elapsed * 2 * pi / 4
		local v14 = floor(cos(v13) * 7 + 0.5)
		local v15 = floor(sin(v13) * 2.5 + 0.5)

		fn5(k % 2 == 0 and s1.green or s1.deep, v3 * v5)
		fn6(a1, v4, v14, v15)
		fn6(a1, v4, v14 + 1, v15)
	end

	local v16 = fn8(v2)

	if v16 > 0 then
		for i2 = 0, 3 do
			local v17 = i2 / 4 * 2 * pi + pi / 4
			local v18 = floor(cos(v17) * 11 + 0.5)
			local v19 = floor(sin(v17) * 4 + 0.5)

			fn5(s1.gold, v16)
			fn6(a1, v4, v18, v19 - 1)
			fn5(s1.bone, v16 * s4)
			fn6(a1, v4, v18, v19 - 2)
		end
	end
end

local LC = lich_bolt.LC

local function fn14(a1)
	if not a1.mid then
		local v1 = 0
		local v2 = 0

		for i, item in ipairs(a1.list) do
			v1, v2 = v1 + item.x, v2 + 1
		end

		a1.mid = v2 > 0 and floor(v1 / v2 + 0.5) or floor(a1.w / 2)
	end

	return a1.mid
end

local function fn15(a1, a2, a3, a4, a5, a6)
	for i = 1, #M.SKULL do
		local SKULL = M.SKULL[i]

		for j = 1, #SKULL do
			local v1 = SKULL:sub(j, j)
			local v2 = v1 == "G" and (a6 or s1.green) or s6[v1]

			if v2 then
				fn5(v2, a5)
				s5.cellAt(a1, a2, a3 + j - 3, a4 + i - 3)
			end
		end
	end
end

local function fn16(a1, a2, a3, a4, a5, a6, a7, a8, a9)
	if not a4 then
		return
	end

	local v1 = fn14(a3)

	for i = 1, a6 do
		local v2 = fn2((a4 - i * 0.02) / a7)

		if v2 > 0 and v2 < 1 then
			local v3 = v1 + floor((fn4(i * 4.3) - 0.5) * a8 + sin(v2 * 4 + i) + 0.5)
			local v4 = a9[i % #a9 + 1]

			fn5(v4, (1 - v2) * a5 * (v4 == s1.bone and s4 or 1))
			s5.cellAt(a1, a2, v3, floor(a3.topY + 4 - v2 * (14 + fn4(i * 1.7) * 14) + 0.5))
		end
	end
end

local function fn17(a1, a2, a3, a4, a5, a6, a7)
	local v1 = a3.bottom - a3.topY + 6

	local function fn26(a8)
		return a3.bottom + 3 - floor(v1 * fn2(a8))
	end

	local v2 = {
		a3.outline,
		a3.ring,
		a7 >= 3 and s5.layer(a3, 3) or nil
	}
	local v3 = {
		a5 > 0.2 and s2 or s1.green,
		s1.deep,
		LC.shade
	}
	local v4 = {
		1,
		0.95,
		0.8
	}

	for i = 1, a7 do
		local v5 = (a4 - (i - 1) * 0.2) / (1 - (i - 1) * 0.2) / 0.75

		if v5 > 0 then
			local v6 = fn26(v5)

			fn5(v3[i], a6 * v4[i])

			for j, item in ipairs(v2[i]) do
				if v6 <= item.y and (i < 3 or (item.x + item.y) % 2 == 0) then
					s5.cellAt(a1, a2, item.x, item.y)
				end
			end
		end
	end
end

local function fn18(a1, a2, a3, elapsed, a4, a5, a6)
	if a4 <= 0 and a5 <= 0 then
		return
	end

	for i, item in ipairs(s5.topEdge(a3)) do
		if item.x % 2 == 0 then
			local v1 = floor(a4 * (2 + 1.5 * sin(elapsed * 4 + item.x * 0.9)) + a5 * (5 + item.x % 4) + 0.5)

			for j = 1, v1 do
				if a3.solid[(item.y - j) * 1000 + item.x] then
					break
				end

				local v2 = j == v1 and (item.x % 4 == 0 and s1.gold or s2) or j == 1 and s1.deep or s1.green

				fn5(v2, a6 * (1 - (j - 1) / (v1 + 2)))
				s5.cellAt(a1, a2, item.x, item.y - j)
			end
		end
	end
end

local function fn19(a1, a2, a3, elapsed, a4)
	if a4 <= 0 or #a3.ring == 0 then
		return
	end

	for i = 1, 7 do
		local v1 = (elapsed / 1.4 + fn4(i * 3.9)) % 1
		local ring = a3.ring[1 + floor(fn4(i * 7.7 + floor(elapsed / 1.4 + fn4(i * 3.9))) * #a3.ring) % #a3.ring]
		local sinA = sin(v1 * pi)

		fn5(s1.gold, a4 * sinA)
		s5.cellAt(a1, a2, ring.x, ring.y)

		if sinA > 0.6 then
			fn5(s1.bone, a4 * (sinA - 0.6) / 0.4 * s4)
			s5.cellAt(a1, a2, ring.x, ring.y - 1)
		end
	end
end

local function fn20(a1, a2, a3, elapsed, a4, a5, a6)
	if a4 <= 0 then
		return
	end

	local v1 = fn14(a3)
	local v2 = a3.bottom - a3.topY + 14

	for i = 1, a5 do
		local v3 = (elapsed * 0.8 + fn4(i * 2.3)) % 1
		local v4 = v1 + floor((fn4(i * 5.1) - 0.5) * a6 + sin(v3 * 5 + i) * 0.8 + 0.5)

		fn5(i % 3 == 0 and s1.gold or i % 3 == 1 and s2 or s1.green, a4 * sin(v3 * pi))
		s5.cellAt(a1, a2, v4, floor(a3.bottom - v3 * v2 + 0.5))
	end
end

local function fn21(a1, a2, a3, a4)
	local v1 = s5.mask(a3.data, a3.quad)
	local v2, v3, v4 = fn7(a2)

	if v4 <= 0 then
		return
	end

	local v5 = fn8(v3)
	local elapsed = a2.t or 0

	if not a4 then
		fn17(a1, a3, v1, v2, v5, v4, 3)
	else
		fn18(a1, a3, v1, elapsed, fn3((v2 - 0.25) / 0.75), v5, v4)

		if v3 then
			local v6 = v1.bottom - v1.topY + 4
			local v7 = floor(v1.bottom + 2 - fn2(v3 / 0.35) * v6 + 0.5)
			local v8 = v4 * (1 - fn3((v3 - 0.25) / 0.3))

			if v8 > 0 then
				for i, item in ipairs(v1.outline) do
					if item.y == v7 or item.y == v7 + 1 then
						fn5(s1.gold, v8)
						s5.cellAt(a1, a3, item.x, item.y)
					elseif item.y == v7 + 2 then
						fn5(s1.ochre, v8 * 0.8)
						s5.cellAt(a1, a3, item.x, item.y)
					end
				end
			end
		end

		fn19(a1, a3, v1, elapsed, v4 * fn3((v2 - 0.3) / 0.7))
		fn20(a1, a3, v1, elapsed, v4 * fn3(v2) * (v3 and 1 - fn3((v3 - 0.3) / 0.4) or 1), 8, 30)
		fn16(a1, a3, v1, v3, v4, 20, 0.9, 34, {
			s1.green,
			s1.gold,
			s2,
			s1.bone
		})
	end
end

local function fn22(a1, a2, a3, a4)
	local v1 = s5.mask(a3.data, a3.quad)
	local v2, v3, v4 = fn7(a2)

	if v4 <= 0 then
		return
	end

	local elapsed = a2.t or 0
	local v5 = fn8(v3)

	if not a4 then
		fn17(a1, a3, v1, v2, v5, v4, 2)

		return
	end

	local v6 = fn14(v1)

	if v3 then
		local v7 = v4 * fn3(v3 / s3) * (1 - fn3((v3 - 0.3) / 0.45))

		if v7 > 0 then
			local v8 = v1.topY - 20

			for i = v1.bottom + 2, v8, -1 do
				local v9 = v7 * (1 - ((v1.bottom - i) / (v1.bottom - v8 + 1))^2)
				local v10 = 0.85 + 0.15 * sin(i * 0.5 + elapsed * 7)

				for j = -5, 5 do
					local v11 = abs(j)
					local v12 = v11 == 5 and LC.shade or v11 >= 3 and s1.deep or v11 <= 1 and s2 or s1.green

					fn5(v12, v9 * (v11 >= 3 and 0.5 or 0.6) * v10)
					s5.cellAt(a1, a3, v6 + j, i)
				end

				fn5(s1.bone, v9 * s4 * 0.4 * v10)
				s5.cellAt(a1, a3, v6, i)
			end

			for k = 1, 12 do
				local v13 = fn2((v3 - k * 0.03) / 0.6)

				if v13 > 0 and v13 < 1 then
					local v14 = v13 * 9 + k * 2.1
					local v15 = k % 3 == 0 and s1.gold or s2

					fn5(v15, (1 - v13) * v4)
					s5.cellAt(a1, a3, floor(v6 + cos(v14) * 6 + 0.5), floor(v1.bottom - v13 * (v1.bottom - v8) + 0.5))
				end
			end
		end
	end

	fn20(a1, a3, v1, elapsed, v4 * fn3(v2) * (v3 and 1 - fn3((v3 - 0.3) / 0.4) or 1), 6, 28)
end

local function fn23(a1, a2)
	local v1, v2, v3 = fn7(a2)

	if v3 <= 0 or not a2.gx then
		return
	end

	local v4 = moon_bolt.grid(a2.gx, a2.gy, a2.pixel or 2)
	local elapsed = a2.t or 0
	local v5 = fn3(v1 / 0.8)
	local v6 = fn8(v2)
	local seen = {}

	local function fn26(a3, a4, a5, a6, a7)
		for i2 = 0, a6 - 1 do
			if i2 / a6 <= v5 then
				local v17 = a7 * i2 / a6 * 2 * pi - pi / 2
				local v18 = floor(cos(v17) * a3 + 0.5)
				local v19 = floor(sin(v17) * a4 + 0.5)
				local v20 = v18 * 4096 + v19

				if not seen[v20] then
					seen[v20] = true

					fn5(a5, v3)
					fn6(a1, v4, v18, v19)
				end
			end
		end
	end

	fn26(16, 5.5, s1.gold, 112, 1)
	fn26(15, 5, s1.ochre, 104, 1)
	fn26(8, 2.7, s1.gold, 56, -1)
	fn26(7, 2.2, s1.ochre, 50, -1)

	for i = 0, 11 do
		local v7 = i / 12 * 2 * pi + elapsed * 2 * pi / 5
		local v8 = floor(cos(v7) * 11.5 + 0.5)
		local v9 = floor(sin(v7) * 3.9 + 0.5)

		fn5(i % 2 == 0 and s1.green or s1.deep, v3 * v5)
		fn6(a1, v4, v8, v9)

		if i % 2 == 0 then
			fn6(a1, v4, v8 + 1, v9)
		end
	end

	for j = 0, 5 do
		local v10 = j / 6 * 2 * pi + pi / 6
		local v11 = floor(cos(v10) * 15.5 + 0.5)
		local v12 = floor(sin(v10) * 5.3 + 0.5)
		local v13 = fn3((v1 - 0.3 - j * 0.08) / 0.15)
		local v14 = floor(v13 * (2 + sin(elapsed * 4 + j * 1.3) * 0.8) + v6 * 6 + 0.5)

		for k = 1, v14 do
			fn5(k == v14 and s2 or k == 1 and s1.deep or s1.green, v3 * (1 - (k - 1) / (v14 + 2)))
			fn6(a1, v4, v11, v12 - k)
		end

		if v6 > 0 then
			local v15 = floor(cos(v10 + pi / 6) * 16 + 0.5)
			local v16 = floor(sin(v10 + pi / 6) * 5.5 + 0.5)

			fn5(s1.gold, v6 * v3)
			fn6(a1, v4, v15, v16 - 1)
			fn5(s1.bone, v6 * v3 * s4)
			fn6(a1, v4, v15, v16 - 2)
		end
	end
end

local function fn24(a1, a2, a3, a4)
	local v1 = s5.mask(a3.data, a3.quad)
	local v2, v3, v4 = fn7(a2)

	if v4 <= 0 then
		return
	end

	local elapsed = a2.t or 0
	local v5 = fn8(v3)
	local v6 = fn14(v1)

	if not a4 then
		fn17(a1, a3, v1, v2, v5, v4 * 0.9, 1)
	end

	local v7 = v1.bottom - v1.topY + 12
	local v8 = v3 and v3 * 52 or 0
	local v9 = v3 and 1 - fn3((v3 - 0.15) / 0.45) or 1
	local v10 = {
		{
			s1.green,
			s2
		},
		{
			s1.deep,
			LC.shade
		},
		{
			s1.ochre,
			s1.gold
		}
	}

	for i = 0, 2 do
		local seen = {}
		local v11 = v7 * v2

		for j = 0, floor(v11 * 3) do
			local v12 = j / 3
			local v13 = v12 * 0.38 - elapsed * 3.4 + i * 2 * pi / 3
			local sinA = sin(v13)

			if sinA >= 0 == a4 then
				local v14 = 12 * (1 - v12 / v7 * 0.35)
				local v15 = floor(v6 + cos(v13) * v14 + 0.5)
				local v16 = floor(v1.bottom + 2 - v12 - v8 + 0.5)
				local v17 = v15 * 4096 + v16

				if not seen[v17] then
					seen[v17] = true

					local v18 = v11 - v12 < 2

					fn5(v18 and (i == 2 and s1.gold or s2) or sinA > 0.75 and v10[i + 1][2] or v10[i + 1][1], v4 * v9 * (a4 and 1 or 0.8))
					s5.cellAt(a1, a3, v15, v16)
				end
			end
		end
	end

	if a4 then
		fn20(a1, a3, v1, elapsed, v4 * fn3(v2) * (v3 and 1 - fn3((v3 - 0.3) / 0.4) or 1), 6, 30)

		if v3 then
			for k = 1, 16 do
				local v19 = fn2((v3 - 0.1 - k * 0.02) / 0.8)

				if v19 > 0 and v19 < 1 then
					local v20 = floor(v6 + (fn4(k * 3.3) - 0.5) * 36 + 0.5)

					fn5(k % 3 == 0 and s1.bone or k % 3 == 1 and s1.gold or s2, (1 - v19) * v4 * (k % 3 == 0 and s4 or 1))
					s5.cellAt(a1, a3, v20 + floor(sin(v19 * 6 + k) + 0.5), floor(v1.topY - 16 + v19 * 24 + fn4(k) * 6 + 0.5))
				end
			end

			fn16(a1, a3, v1, v3, v4, 12, 0.7, 26, {
				s1.green,
				s2,
				s1.gold
			})
		end
	end
end

local function fn25(a1, a2, a3, a4)
	local v1 = s5.mask(a3.data, a3.quad)
	local v2, v3, v4 = fn7(a2)

	if v4 <= 0 then
		return
	end

	local elapsed = a2.t or 0
	local v5 = fn8(v3)
	local v6 = fn14(v1)
	local v7 = v1.topY + 3
	local v8 = v3 and 1 - fn3((v3 - 0.05) / 0.3) or fn3(v2 / 0.5)

	if v8 > 0 then
		local seen = {}

		for i = 0, 63 do
			local v9 = i / 64 * 2 * pi
			local sinA = sin(v9)

			if sinA >= 0 == a4 then
				local v10 = floor(v6 + cos(v9) * 14 + 0.5)
				local v11 = floor(v7 + sinA * 3 + 0.5)
				local v12 = v10 * 4096 + v11

				if not seen[v12] then
					seen[v12] = true

					fn5(a4 and s1.gold or s1.ochre, v4 * v8 * (a4 and 0.9 or 0.6))
					s5.cellAt(a1, a3, v10, v11)
				end
			end
		end
	end

	if a4 then
		fn18(a1, a3, v1, elapsed, fn3((v2 - 0.4) / 0.6) * 0.7, v5 * 0.6, v4)
	end

	for j = 0, 5 do
		local v13 = fn3((v2 - j * 0.1) / 0.2)

		if v13 > 0 then
			local v14 = v3 and fn3(v3 / 0.6) or 0
			local v15 = j / 6 * 2 * pi + elapsed * 2 * pi / 2.6 + v14 * 2.2
			local sinA2 = sin(v15)

			if sinA2 >= 0 == a4 then
				local v16 = 14 + v14 * 12
				local v17 = v14 * (22 + j * 3)
				local v18 = v4 * v13 * (v3 and 1 - fn3((v3 - 0.25) / 0.45) or 1) * (a4 and 1 or 0.8)

				if v18 > 0 then
					local v19 = floor(v6 + cos(v15) * v16 + 0.5)
					local v20 = floor(v7 - 1 + sinA2 * 3 - v17 + 0.5)

					if v3 then
						for k = 1, 3 do
							fn5(k == 1 and s2 or s1.green, v18 * (1 - k / 4))
							s5.cellAt(a1, a3, v19, v20 + 2 + k)
						end
					end

					fn15(a1, a3, v19, v20, v18, v5 > 0.15 and s2 or nil)
				end
			end
		end
	end

	if a4 then
		fn20(a1, a3, v1, elapsed, v4 * fn3(v2) * (v3 and 1 - fn3((v3 - 0.3) / 0.4) or 1), 6, 32)

		if v3 then
			for i2 = 1, 14 do
				local v21 = fn2((v3 - 0.3 - i2 * 0.02) / 0.55)

				if v21 > 0 and v21 < 1 then
					local v22 = floor(v6 + (fn4(i2 * 5.3) - 0.5) * 40 + 0.5)

					fn5(i2 % 2 == 0 and s1.green or i2 % 3 == 0 and s1.bone or s1.gold, (1 - v21) * v4 * (i2 % 3 == 0 and s4 or 1))
					s5.cellAt(a1, a3, v22, floor(v7 - 14 - v21 * 14 + 0.5))
				end
			end
		end
	end
end

local s7 = {
	soul_aura = fn9,
	feet_sigil = fn12,
	soul_spiral = fn10,
	death_crown = fn11,
	legion_aura = fn21,
	legion_seal = fn22,
	legion_spiral = fn24,
	legion_crown = fn25
}
local s8 = {
	feet_sigil = fn13,
	legion_seal = fn23
}

function M.drawBody(self, a1, a2, a3, a4, a5, a6, a7, a8)
	local callOfTheDeadFx = self and self._callOfTheDeadFx

	if not callOfTheDeadFx or callOfTheDeadFx.finished or not a2 then
		return
	end

	local v1 = s5.view(callOfTheDeadFx.asset and callOfTheDeadFx.asset.imageData, a2, a3, a4, a5, a6, a7, a8)

	if not v1 then
		return
	end

	local style = s7[callOfTheDeadFx.style or ""] or s7[M.STYLE]
	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha")
	style(lg, callOfTheDeadFx, v1, a1)
	lg.pop()
end

function M.drawGround(bf)
	for i, item in ipairs(bf and bf.vfx or {}) do
		if item.kind == "call_of_the_dead" and not item.finished then
			local style = s8[item.style or ""] or s7[item.style or ""] == nil and s8[M.STYLE]

			if style then
				local lg = love.graphics

				lg.push("all")
				lg.setShader()
				lg.setBlendMode("alpha")
				style(lg, item)
				lg.pop()
			end
		end
	end
end

function M.draw(a1)
	return
end

return M
