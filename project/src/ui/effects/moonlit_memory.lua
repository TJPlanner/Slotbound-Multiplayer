-- Submodule: src.ui.effects.moonlit_memory

local abyssal_ray = require("src.ui.effects.abyssal_ray")
local moon_bolt = require("src.ui.effects.moon_bolt")

local M = setmetatable({}, {
	__index = function(a1, a2)
		return require("src.game.unit_abilities").moonlit_memory[a2]
	end
})
local floor = math.floor
local max = math.max
local min = math.min

M.P = moon_bolt.P
M.HOVER, M.MOTE = 24, 0.4

local function fn1(a1)
	a1 = max(0, min(1, a1))

	return a1 * a1 * (3 - 2 * a1)
end

M.smooth = fn1

function M.vessel(bf)
	local pixel = bf.pixel or 2
	local v1 = floor(math.sin((bf.t or 0) * 3) * 0.8 + 0.5) * pixel / 2

	return bf.x or 0, (bf.y or 0) - (bf.hover or M.HOVER) * pixel + v1
end

function M.fill(bf)
	return (bf.cap or 0) > 0 and max(0, min(1, (bf.stored or 0) / bf.cap)) or 0
end

function M.moteAt(bf, mote)
	local v1 = ((bf.t or 0) - (mote.t or 0)) / M.MOTE

	if v1 < 0 or v1 > 1 then
		return nil
	end

	local v2, v3 = M.vessel(bf)
	local pixel = bf.pixel or 2
	local v4 = mote.x or v2
	local v5 = (mote.y or v3) - 6 * pixel
	local v6 = fn1(v1)
	local sinA = math.sin(v1 * math.pi) * 10 * pixel

	return v1, v4 + (v2 - v4) * v6, v5 + (v3 - v5) * v6 - sinA
end

function M.carrierAt(bf, heal)
	if bf.state ~= "release" or not heal.ally then
		return nil
	end

	local v1 = ((bf.t or 0) - (bf.endT or 0)) / M.RELEASE

	if v1 < 0 or v1 > 1 then
		return nil
	end

	local v2, v3 = M.vessel(bf)
	local v4 = heal.ally.x or v2
	local v5 = (heal.ally.y or v3) - 2 * (bf.pixel or 2)
	local v6 = fn1(v1)

	return v1, v2 + (v4 - v2) * v6, v3 + (v5 - v3) * v6 - math.sin(v1 * math.pi) * 8 * (bf.pixel or 2)
end

function M.since(bf)
	return (bf.t or 0) - (bf.endT or 0)
end

function M.drawPlain(bf)
	if bf.finished then
		return
	end

	local lg = love.graphics
	local v1 = abyssal_ray
	local v2 = M.P
	local pixel = bf.pixel or 2

	moon_bolt.begin(lg)

	local v3, v4 = M.vessel(bf)
	local v5 = moon_bolt.grid(v3, v4, pixel)

	if bf.state == "memory" or bf.state == "release" and M.since(bf) < M.RELEASE then
		local v6 = floor(M.fill(bf) * 7 + 0.5)

		v1.disc(lg, v5, 0, 0, 3, v2.slate)
		v1.color(v2.pale)

		for j = 3, 4 - v6, -1 do
			local v7 = floor(math.sqrt(max(0, 12 - j * j)))

			for k = -v7, v7 do
				v1.cell(lg, v5, k, j)
			end
		end

		v1.ring(lg, v5, 0, 0, 3, 1, v2.ice)

		if (bf.t or 0) < 0.3 then
			v1.ring(lg, v5, 0, 0, 4 + floor((bf.t or 0) / 0.3 * 6), 1, v2.pale)
		end
	elseif bf.state == "fade" then
		local v8 = 3 - floor(M.since(bf) / M.FADE * 4)

		if v8 >= 0 then
			v1.disc(lg, v5, 0, 0, v8, v2.slate)
		end
	end

	for i2, mote in ipairs(bf.motes or {}) do
		local v9, v10, v11 = M.moteAt(bf, mote)

		if v9 then
			local v12 = moon_bolt.grid(v10, v11, pixel)

			v1.color(v2.pale)
			v1.cell(lg, v12, 0, 0)
		end
	end

	for i3, heal in ipairs(bf.heals or {}) do
		local v13, v14, v15 = M.carrierAt(bf, heal)

		if v13 then
			v1.disc(lg, moon_bolt.grid(v14, v15, pixel), 0, 0, 1, v2.pale)
		end
	end

	lg.pop()
end

local s1 = math.pi * 2

M.CHARGE, M.RISE, M.RETURNS = 0.3, 0.22, 8

local function fn2(a1, a2)
	local sinA = math.sin((a1 or 0) * 0.0131 + a2 * 12.9898) * 43758.5453

	return sinA - floor(sinA)
end

local function fn3(a1)
	a1 = max(0, min(1, a1))

	return 1 - (1 - a1)^3
end

local function fn4(lg, a1, a2, a3, a4, a5, a6)
	local v1 = abyssal_ray

	for j = 1, a4 do
		v1.color(a5[min(j, #a5)])

		if not a6 then
			v1.cell(lg, a1, a2 + j, a3)
			v1.cell(lg, a1, a2 - j, a3)
			v1.cell(lg, a1, a2, a3 + j)
			v1.cell(lg, a1, a2, a3 - j)
		else
			v1.cell(lg, a1, a2 + j, a3 + j)
			v1.cell(lg, a1, a2 - j, a3 + j)
			v1.cell(lg, a1, a2 + j, a3 - j)
			v1.cell(lg, a1, a2 - j, a3 - j)
		end
	end
end

local s2 = 6

local function fn5(lg, a1, a2, a3, a4, a5)
	local v1 = abyssal_ray
	local v2 = 1 - 2 * max(0, min(1, a2))
	local v3 = s2 - 1
	local v4 = v3 * v3 + v3

	for j = -v3, v3 do
		local v5 = math.sqrt(max(0, v4 - j * j))

		for k = -floor(v5), floor(v5) do
			v1.color(a2 > 0 and k > v2 * v5 - 0.5 and a4 or a3)
			v1.cell(lg, a1, k, j)
		end
	end

	v1.ring(lg, a1, 0, 0, s2, 1, a5)
end

local function fn6(lg, a1, a2, a3)
	local v1 = abyssal_ray

	v1.color(a2)
	v1.cell(lg, a1, 1, -1)
	v1.cell(lg, a1, 0, 0)
	v1.cell(lg, a1, 1, 0)
	v1.cell(lg, a1, 1, 1)

	if a3 then
		v1.color(a3)
		v1.cell(lg, a1, 0, -2)
		v1.cell(lg, a1, 0, 2)
	end
end

local s3 = {
	{
		"ww.ww",
		"wpbpw",
		".pbp.",
		".p.p."
	},
	{
		"..w..",
		".wbw.",
		"..b..",
		"....."
	}
}

local function fn7(lg, a1, a2)
	local v1 = abyssal_ray
	local v2 = M.P
	local v3 = s3[a2 and 1 or 2]
	local v4 = {
		w = v2.white,
		p = v2.pale,
		b = v2.sky
	}

	for j = 1, #v3 do
		for k = 1, #v3[j] do
			local v5 = v3[j]:sub(k, k)

			if v5 ~= "." then
				v1.color(v4[v5])
				v1.cell(lg, a1, k - 3, j - 2)
			end
		end
	end
end

function M.drawMoonlight(bf)
	if bf.finished then
		return
	end

	local lg = love.graphics
	local v1 = abyssal_ray
	local v2 = M.P
	local pixel = bf.pixel or 2
	local grid = moon_bolt.grid

	moon_bolt.begin(lg)

	local elapsed = bf.t or 0
	local sx = bf.sx or bf.x or 0
	local sy = bf.sy or bf.y or 0
	local v3 = grid(sx, sy, pixel)

	if bf.state == "charge" then
		local v4 = min(1, elapsed / M.CHARGE)

		for j = 0, 7 do
			local v5 = j / 8 * s1 + v4 * 4
			local v6 = (1 - v4) * 14 + 1

			v1.color(v2.sky)
			v1.cell(lg, v3, floor(math.cos(v5 - 0.3) * (v6 + 1.5) + 0.5), floor(math.sin(v5 - 0.3) * (v6 + 1.5) * 0.8 + 0.5))
			v1.color(j % 2 == 0 and v2.pale or v2.ice)
			v1.cell(lg, v3, floor(math.cos(v5) * v6 + 0.5), floor(math.sin(v5) * v6 * 0.8 + 0.5))
		end

		if v4 > 0.5 then
			v1.disc(lg, v3, 0, 0, floor((v4 - 0.5) / 0.5 * 2 + 0.5), v2.pale)
			v1.color(v2.white)
			v1.cell(lg, v3, 0, 0)
		end

		lg.pop()

		return
	end

	local v7, v8 = M.vessel(bf)
	local v9 = grid(v7, v8, pixel)

	if bf.state == "memory" and elapsed < 0.5 then
		for k, item2 in ipairs({
			0,
			0.08
		}) do
			local v10 = (elapsed - item2) / 0.42

			if v10 >= 0 and v10 < 1 then
				v1.ring(lg, v3, 0, 0, 3 + floor(fn3(v10) * 15), 1, v10 < 0.15 and v2.white or v10 < 0.45 and v2.pale or v10 < 0.75 and v2.ice or v2.sky)
			end
		end

		if elapsed < 0.3 then
			local v11 = elapsed / 0.3

			fn4(lg, v3, 0, 0, 10 - floor(v11 * 8), {
				v2.white,
				v2.white,
				v2.pale,
				v2.pale,
				v2.ice,
				v2.ice,
				v2.sky,
				v2.sky,
				v2.blue,
				v2.blue
			})
			fn4(lg, v3, 0, 0, 6 - floor(v11 * 6), {
				v2.pale,
				v2.ice,
				v2.sky
			}, true)
			v1.disc(lg, v3, 0, 0, v11 < 0.3 and 2 or 1, v2.white)
		end

		for i2 = 1, 10 do
			local v12 = elapsed - 0.03

			if v12 > 0 then
				local v13 = v12 * (20 + fn2(i2, 5) * 16)

				v1.color(v12 < 0.15 and v2.white or v12 < 0.3 and v2.pale or v2.ice)
				v1.cell(lg, v3, floor((fn2(i2, 3) - 0.5) * 18 + 0.5), floor((fn2(i2, 7) - 0.5) * 10 + v13 + 0.5))
			end
		end

		if elapsed < M.RISE then
			local v14 = M.smooth(elapsed / M.RISE)

			for i3 = 3, 1, -1 do
				local v15 = M.smooth(max(0, elapsed - i3 * 0.025) / M.RISE)

				v1.color(i3 == 1 and v2.pale or i3 == 2 and v2.ice or v2.sky)
				v1.cell(lg, grid(sx + (v7 - sx) * v15, sy + (v8 - sy) * v15, pixel), 0, 0)
			end

			local v16 = grid(sx + (v7 - sx) * v14, sy + (v8 - sy) * v14, pixel)

			v1.disc(lg, v16, 0, 0, 1, v2.pale)
			v1.color(v2.white)
			v1.cell(lg, v16, 0, 0)
		end

		for i4, ally in ipairs(bf.allies or {}) do
			if ally.alive ~= false then
				local v17 = ally.x or sx
				local v18 = (ally.y or sy) - 12 * pixel
				local v19 = elapsed / 0.3

				if not (v19 < 1) then
					fn6(lg, grid(v17, v18, pixel), elapsed < 0.42 and v2.white or v2.ice, elapsed < 0.42 and v2.pale or nil)
				else
					local v20 = M.smooth(v19)

					fn6(lg, grid(sx + (v17 - sx) * v20, sy + (v18 - sy) * v20 - math.sin(v19 * math.pi) * 10 * pixel, pixel), v2.pale, v2.white)
				end
			end
		end
	end

	if bf.state == "memory" then
		if elapsed >= M.RISE then
			local v21 = elapsed - M.RISE

			if v21 < 0.25 then
				v1.ring(lg, v9, 0, 0, s2 + 1 + floor(v21 / 0.25 * 4), 1, v21 < 0.1 and v2.white or v2.pale)
			end

			local v22 = M.fill(bf)
			local v23 = v22 >= 1 and floor(elapsed / 0.15) % 2 == 0 and v2.white or v2.pale

			fn5(lg, v9, v22, v2.navy, v23, v2.lavender)

			if v22 > 0 then
				for i5 = 0, 1 do
					local v24 = elapsed * 1.6 + i5 * math.pi
					local v25 = (elapsed * 2.5 + i5 * 0.5) % 1

					v1.star(lg, v9, floor(math.cos(v24) * 10 + 0.5), floor(math.sin(v24) * 8 + 0.5), v25 < 0.5 and 1 or 0, v2.pale, v2.white)
				end
			end
		end
	elseif bf.state == "release" then
		local v26 = M.since(bf)
		local v27 = max(0, 1 - v26 / (M.RELEASE + M.LINGER))

		if v26 < 0.08 then
			fn5(lg, v9, 1, v2.white, v2.white, v2.white)
		elseif v27 > 0 then
			fn5(lg, v9, M.fill(bf) * v27, v2.navy, v2.pale, v27 > 0.5 and v2.lavender or v2.slate)
		end

		local heals = bf.heals or {}
		local v28 = #heals > 0 and max(#heals, min(M.RETURNS, #(bf.motes or {}))) or 0

		for i6 = 1, v28 do
			local v29 = heals[(i6 - 1) % #heals + 1]

			if v29 and v29.ally and v26 < M.RELEASE then
				local v30 = (i6 - 1) / max(1, v28 - 1) * M.RELEASE * 0.3
				local v31 = (v26 - v30) / (M.RELEASE - v30)

				if v31 >= 0 then
					local v32 = i6 * 2.4
					local v33 = v7 + math.cos(v32) * s2 * pixel
					local v34 = v8 + math.sin(v32) * s2 * 0.8 * pixel
					local v35 = v29.ally.x or v33
					local v36 = (v29.ally.y or v34) - 2 * pixel
					local v37 = M.smooth(v31)
					local v38 = v33 + (v35 - v33) * v37 + math.sin(v31 * 10 + i6) * 3 * pixel * (1 - v31)
					local v39 = v34 + (v36 - v34) * v37 - math.sin(v31 * math.pi) * 10 * pixel

					fn7(lg, grid(v38, v39, pixel), floor(v26 / 0.06 + i6) % 2 == 0)
				end
			end
		end

		local v40 = v26 - M.RELEASE

		if v40 >= 0 and v40 < 0.45 then
			local v41 = v40 / 0.45

			for i7, heal in ipairs(heals) do
				if heal.ally then
					local v42 = grid(heal.ally.x or 0, (heal.ally.y or 0) - 2 * pixel, pixel)

					for i8 = 0, 5 do
						local v43 = i8 / 6 * s1 + 0.4
						local v44 = 2 + floor(fn3(v41) * 6)
						local v45 = floor(math.cos(v43) * v44 + 0.5)
						local v46 = floor(math.sin(v43) * v44 * 0.8 + 0.5) - floor(v41 * 3)

						if not (v41 < 0.45) then
							v1.color(v41 < 0.75 and v2.ice or v2.blue)
							v1.cell(lg, v42, v45, v46)
						else
							v1.star(lg, v42, v45, v46, 1, v2.pale, v2.white)
						end
					end
				end
			end
		end
	elseif bf.state == "fade" then
		local v47 = M.since(bf) / M.FADE

		if v47 < 1 then
			fn5(lg, v9, M.fill(bf) * (1 - v47), v2.navy, v2.pale, v47 < 0.5 and v2.lavender or v2.slate)
		end
	end

	for i9, mote in ipairs(bf.motes or {}) do
		local v48, v49, v50 = M.moteAt(bf, mote)

		if v48 then
			if v48 < 0.88 then
				fn7(lg, grid(v49 + math.sin(v48 * 12 + i9) * 2 * pixel, v50, pixel), floor((elapsed - mote.t) / 0.06) % 2 == 0)
			else
				v1.star(lg, grid(v49, v50, pixel), 0, 0, 1, v2.pale, v2.white)
			end
		end
	end

	lg.pop()
end

function M.strikeAt(bf)
	local strike = bf.strike

	if bf.state ~= "release" or not strike then
		return nil
	end

	local v1 = ((bf.t or 0) - (bf.endT or 0)) / (bf.strikeDelay or M.RELEASE)

	if v1 < 0 or v1 > 1 then
		return nil
	end

	local pixel = bf.pixel or 2
	local v2, v3 = M.vessel(bf)
	local v4 = strike.x or v2
	local v5 = (strike.y or v3) - 2 * pixel
	local v6 = v1 * v1

	return v1, v2 + (v4 - v2) * v6, v3 + (v5 - v3) * v6 - math.sin(v1 * math.pi) * 14 * pixel
end

function M.drawStrikePlain(bf)
	local strike = bf.strike

	if not strike or bf.finished then
		return
	end

	local lg = love.graphics
	local v1 = abyssal_ray
	local v2 = M.P
	local pixel = bf.pixel or 2

	moon_bolt.begin(lg)

	local v3, v4, v5 = M.strikeAt(bf)

	if v3 then
		local v6 = moon_bolt.grid(v4, v5, pixel)

		v1.disc(lg, v6, 0, 0, 2, v2.pale)
		v1.disc(lg, v6, 0, 0, 1, v2.white)
	end

	local v7 = M.since(bf) - (bf.strikeDelay or M.RELEASE)

	if v7 >= 0 and v7 < 0.3 then
		local v8 = moon_bolt.grid(strike.x or 0, (strike.y or 0) - 2 * pixel, pixel)

		fn4(lg, v8, 0, 0, 7 - floor(v7 / 0.3 * 6), {
			v2.white,
			v2.white,
			v2.pale,
			v2.pale,
			v2.ice,
			v2.ice,
			v2.sky
		})
		v1.disc(lg, v8, 0, 0, v7 < 0.1 and 2 or 1, v2.white)
	end

	lg.pop()
end

local PQ = moon_bolt.PQ
local s4 = 10
local s5 = {}

for i, item in ipairs({
	{
		-4,
		-3
	},
	{
		-3,
		-2
	},
	{
		-5,
		3
	},
	{
		3,
		2
	},
	{
		4,
		3
	},
	{
		2,
		-5
	},
	{
		-1,
		6
	},
	{
		5,
		-2
	},
	{
		0,
		1
	},
	{
		-6,
		-1
	}
}) do
	s5[item[1] .. "," .. item[2]] = true
end

local function fn8(a1, a2, a3, a4)
	local v1 = a1 - a3

	return v1 * v1 + a2 * a2 <= a4 * a4 + a4
end

local function fn9(lg, a1, a2, a3, a4)
	local v1 = abyssal_ray
	local v2 = 1 - 2 * max(0, min(1, a2))
	local v3 = s4 - 1
	local v4 = v3 * v3 + v3

	for j = -v3, v3 do
		local v5 = math.sqrt(max(0, v4 - j * j))

		for k = -floor(v5), floor(v5) do
			local v6 = a2 > 0 and k > v2 * v5 - 0.5
			local v7 = s5[k .. "," .. j]

			if a4 then
				v1.color(PQ.white)
			elseif v6 then
				v1.color(v7 and (a3 and PQ.pale or PQ.sky) or a3 and PQ.white or PQ.pale)
			else
				v1.color(v7 and PQ.slate or PQ.navy)
			end

			v1.cell(lg, a1, k, j)
		end
	end

	v1.ring(lg, a1, 0, 0, s4, 1, a4 and PQ.white or PQ.iris)
end

local function fn10(lg, a1, a2, a3, a4, a5, a6)
	local v1 = abyssal_ray
	local v2 = a2 + a3

	for j = -v2, v2 do
		for k = -v2, v2 do
			local v3 = -k * a5

			if not fn8(v3, j, 0, a2) and fn8(v3, j, 0, v2) and not fn8(v3, j, a4, v2) then
				local v4 = fn8(v3, j, 0, a2 + 1) and 1 or fn8(v3, j, 0, a2 + 2) and 2 or 3

				v1.color(a6 or v4 == 1 and PQ.bronze or v4 == 3 and v3 < -a2 and PQ.white or PQ.gold)
				v1.cell(lg, a1, k, j)
			end
		end
	end
end

local function fn11(lg, a1, elapsed, a2)
	local v1 = abyssal_ray

	fn10(lg, a1, s4 + 1, 3, 5, -1, a2)

	if not a2 then
		local v2 = floor(elapsed / 0.25) % 2 == 0 and 2 or 1

		v1.star(lg, a1, -1, -(s4 + 5), v2, PQ.gold, PQ.white)
		v1.star(lg, a1, -1, s4 + 5, 3 - v2, PQ.gold, PQ.white)
	end
end

local function fn12(lg, a1, elapsed, a2, a3)
	local v1 = abyssal_ray

	for j = 1, 8 do
		local v2 = (j - 1) / 8 * s1 + elapsed * 0.4
		local v3 = floor(math.cos(v2) * (s4 + 8) + 0.5)
		local v4 = floor(math.sin(v2) * (s4 + 7) + 0.5)

		if a3 and a3 < j then
			-- block empty
		elseif j <= a2 then
			v1.star(lg, a1, v3, v4, floor(elapsed / 0.2 + j) % 2 == 0 and 2 or 1, PQ.gold, PQ.white)
		else
			v1.color(PQ.iris)
			v1.cell(lg, a1, v3, v4)
		end
	end
end

local function fn13(lg, a1, elapsed)
	local v1 = abyssal_ray
	local v2 = floor(elapsed / 0.12) % 2

	for j = 0, 11 do
		local v3 = j / 12 * s1 + 0.13
		local cosA = math.cos(v3)
		local sinA = math.sin(v3)

		for k = s4 + 2, s4 + 4 + v2 do
			v1.color(k <= s4 + 3 and PQ.gold or PQ.bronze)
			v1.cell(lg, a1, floor(cosA * k + 0.5), floor(sinA * k + 0.5))
		end
	end
end

local s6 = {
	{
		"ww...ww",
		"wgw.wgw",
		"wggbggw",
		".wgbgw.",
		"..w.w.."
	},
	{
		".......",
		"..w.w..",
		".wgbgw.",
		"..gbg..",
		"...b..."
	}
}

local function fn14(lg, a1, a2)
	local v1 = abyssal_ray
	local v2 = s6[a2 and 1 or 2]
	local v3 = {
		w = PQ.white,
		g = PQ.gold,
		b = PQ.bronze
	}

	for j = 1, #v2 do
		for k = 1, #v2[j] do
			local v4 = v2[j]:sub(k, k)

			if v4 ~= "." then
				v1.color(v3[v4])
				v1.cell(lg, a1, k - 4, j - 3)
			end
		end
	end
end

local function fn15(bf, a1)
	local strike = bf.strike
	local pixel = bf.pixel or 2
	local v1 = a1 / (bf.strikeDelay or M.RELEASE)

	if v1 < 0 or v1 > 1 then
		return nil
	end

	local v2, v3 = M.vessel(bf)
	local v4 = v2 - (s4 + 2) * pixel
	local v5 = v3
	local v6 = strike.x or v4
	local v7 = (strike.y or v5) - 2 * pixel
	local v8 = v1^1.6

	return v1, v4 + (v6 - v4) * v8, v5 + (v7 - v5) * v8 - math.sin(v1 * math.pi) * 22 * pixel
end

function M.drawQueen(bf)
	if bf.finished then
		return
	end

	local lg = love.graphics
	local v1 = abyssal_ray
	local pixel = bf.pixel or 2
	local grid = moon_bolt.grid

	moon_bolt.begin(lg)

	local elapsed = bf.t or 0
	local sx = bf.sx or bf.x or 0
	local sy = bf.sy or bf.y or 0
	local v2 = grid(sx, sy, pixel)

	if bf.state == "charge" then
		local v3 = min(1, elapsed / M.CHARGE)

		for j = 0, 11 do
			local v4 = j % 2 == 0 and 1 or -1
			local v5 = j / 12 * s1 + v3 * 4.5 * v4
			local v6 = (1 - v3) * 17 + 1

			v1.color(PQ.sky)
			v1.cell(lg, v2, floor(math.cos(v5 - 0.3 * v4) * (v6 + 1.5) + 0.5), floor(math.sin(v5 - 0.3 * v4) * (v6 + 1.5) * 0.8 + 0.5))
			v1.color(v4 > 0 and PQ.gold or PQ.pale)
			v1.cell(lg, v2, floor(math.cos(v5) * v6 + 0.5), floor(math.sin(v5) * v6 * 0.8 + 0.5))
		end

		local v7 = floor((1 - v3) * 12) + 3

		for k, item2 in ipairs({
			{
				1,
				1
			},
			{
				-1,
				1
			},
			{
				1,
				-1
			},
			{
				-1,
				-1
			}
		}) do
			v1.color(PQ.gold)
			v1.cell(lg, v2, item2[1] * v7, item2[2] * v7)
			v1.color(PQ.bronze)
			v1.cell(lg, v2, item2[1] * (v7 + 1), item2[2] * (v7 + 1))
		end

		if v3 > 0.4 then
			v1.disc(lg, v2, 0, 0, floor((v3 - 0.4) / 0.6 * 3 + 0.5), PQ.pale)
			v1.disc(lg, v2, 0, 0, v3 > 0.8 and 1 or 0, PQ.white)
		end

		lg.pop()

		return
	end

	local v8, v9 = M.vessel(bf)
	local v10 = grid(v8, v9, pixel)
	local v11 = M.fill(bf)
	local v12 = min(8, floor(v11 * 8 + 0.999))

	if bf.state == "memory" then
		if elapsed < 0.6 then
			for i2, item3 in ipairs({
				0,
				0.07,
				0.14
			}) do
				local v13 = (elapsed - item3) / 0.45

				if v13 >= 0 and v13 < 1 then
					v1.ring(lg, v2, 0, 0, 3 + floor(fn3(v13) * 20), 1, v13 < 0.6 and ({
						PQ.white,
						PQ.gold,
						PQ.pale
					})[i2] or v13 < 0.85 and PQ.sky or PQ.blue)
				end
			end

			if elapsed < 0.25 then
				fn10(lg, v2, 4 + floor(elapsed / 0.25 * 4), 2, 3, -1, elapsed < 0.1 and PQ.white or nil)
			end

			if elapsed < 0.36 then
				local v14 = elapsed / 0.36

				fn4(lg, v2, 0, 0, 14 - floor(v14 * 12), {
					PQ.white,
					PQ.white,
					PQ.pale,
					PQ.pale,
					PQ.gold,
					PQ.gold,
					PQ.gold,
					PQ.pale,
					PQ.pale,
					PQ.sky,
					PQ.sky,
					PQ.blue,
					PQ.blue,
					PQ.blue
				})
				fn4(lg, v2, 0, 0, 8 - floor(v14 * 8), {
					PQ.gold,
					PQ.gold,
					PQ.gold,
					PQ.bronze,
					PQ.bronze
				}, true)
				v1.disc(lg, v2, 0, 0, v14 < 0.3 and 3 or v14 < 0.6 and 2 or 1, PQ.white)
			end

			for i3 = 1, 16 do
				local v15 = elapsed - 0.03

				if v15 > 0 then
					v1.color(v15 < 0.15 and PQ.white or v15 < 0.3 and (i3 % 2 == 0 and PQ.gold or PQ.pale) or PQ.bronze)
					v1.cell(lg, v2, floor((fn2(i3, 3) - 0.5) * 26 + 0.5), floor((fn2(i3, 7) - 0.5) * 12 + v15 * (22 + fn2(i3, 5) * 18) + 0.5))
				end
			end

			if elapsed < M.RISE then
				for i4 = 3, 1, -1 do
					local v16 = M.smooth(max(0, elapsed - i4 * 0.025) / M.RISE)

					v1.color(i4 == 1 and PQ.gold or i4 == 2 and PQ.pale or PQ.sky)
					v1.cell(lg, grid(sx + (v8 - sx) * v16, sy + (v9 - sy) * v16, pixel), 0, 0)
				end

				local v17 = M.smooth(elapsed / M.RISE)
				local v18 = grid(sx + (v8 - sx) * v17, sy + (v9 - sy) * v17, pixel)

				v1.disc(lg, v18, 0, 0, 3, PQ.gold)
				v1.disc(lg, v18, 0, 0, 2, PQ.pale)
				v1.disc(lg, v18, 0, 0, 1, PQ.white)
			end
		end

		if elapsed >= M.RISE then
			local v19 = elapsed - M.RISE

			if v19 < 0.4 then
				v1.ring(lg, v10, 0, 0, s4 + 1 + floor(fn3(v19 / 0.4) * 12), 1, v19 < 0.1 and PQ.white or v19 < 0.25 and PQ.gold or PQ.bronze)

				if v19 > 0.1 then
					v1.ring(lg, v10, 0, 0, s4 + floor(fn3((v19 - 0.1) / 0.3) * 8), 1, PQ.pale)
				end
			end

			if v11 >= 1 then
				fn13(lg, v10, elapsed)
			end

			fn12(lg, v10, elapsed, v12, v19 < 0.35 and floor(v19 / 0.04) or nil)
			fn11(lg, v10, elapsed, v19 < 0.12 and PQ.white or nil)
			fn9(lg, v10, v11, v11 >= 1 and floor(elapsed / 0.15) % 2 == 0)
		end
	elseif bf.state == "release" then
		local v20 = M.since(bf)
		local v21 = max(0, 1 - v20 / (M.RELEASE + M.LINGER + 0.2))
		local v22 = v20 < 0.1

		fn12(lg, v10, elapsed, v22 and v12 or max(0, v12 - floor(v20 / 0.06)))

		if not bf.strike or v22 then
			fn11(lg, v10, elapsed, v22 and PQ.white or v20 > 0.4 and PQ.bronze or nil)
		end

		if v22 or v21 > 0 then
			fn9(lg, v10, v11 * v21, false, v22)
		end
	elseif bf.state == "fade" then
		local v23 = M.since(bf) / M.FADE

		if v23 < 1 then
			fn12(lg, v10, elapsed, 0)

			if v23 < 0.6 then
				local v24 = fn11
				local v25 = lg
				local v26 = v10
				local v27 = elapsed

				if v23 < 0.3 then
					-- block empty
				end

				v24(v25, v26, v27, PQ.bronze)
			end

			fn9(lg, v10, v11 * (1 - v23), false)
		end
	end

	for i5, mote in ipairs(bf.motes or {}) do
		local v28, v29, v30 = M.moteAt(bf, mote)

		if v28 then
			if v28 < 0.8 then
				for i6 = 2, 1, -1 do
					local v31, v32, v33 = M.moteAt(setmetatable({
						t = elapsed - i6 * 0.04
					}, {
						__index = bf
					}), mote)

					if v31 then
						v1.color(i6 == 1 and PQ.gold or PQ.bronze)
						v1.cell(lg, grid(v32, v33 + 3 * pixel, pixel), 0, 0)
					end
				end

				fn14(lg, grid(v29 + math.sin(v28 * 12 + i5) * 2 * pixel, v30, pixel), floor((elapsed - mote.t) / 0.06) % 2 == 0)
			else
				v1.star(lg, grid(v29, v30, pixel), 0, 0, 2, PQ.gold, PQ.white)
			end
		end
	end

	if bf.state == "release" then
		local v34 = M.since(bf)
		local heals = bf.heals or {}
		local v35 = #heals > 0 and max(#heals, min(M.RETURNS, #(bf.motes or {}))) or 0

		for i7 = 1, v35 do
			local v36 = heals[(i7 - 1) % #heals + 1]

			if v36 and v36.ally and v34 < M.RELEASE then
				local v37 = (i7 - 1) / max(1, v35 - 1) * M.RELEASE * 0.3
				local v38 = (v34 - v37) / (M.RELEASE - v37)

				if v38 >= 0 then
					local v39 = i7 * 2.4
					local v40 = v8 + math.cos(v39) * s4 * pixel
					local v41 = v9 + math.sin(v39) * s4 * 0.8 * pixel
					local v42 = v36.ally.x or v40
					local v43 = (v36.ally.y or v41) - 2 * pixel
					local v44 = M.smooth(v38)

					fn14(lg, grid(v40 + (v42 - v40) * v44 + math.sin(v38 * 10 + i7) * 3 * pixel * (1 - v38), v41 + (v43 - v41) * v44 - math.sin(v38 * math.pi) * 10 * pixel, pixel), floor(v34 / 0.06 + i7) % 2 == 0)
				end
			end
		end

		local v45 = v34 - M.RELEASE

		if v45 >= 0 and v45 < 0.5 then
			local v46 = v45 / 0.5

			for i8, heal in ipairs(heals) do
				if heal.ally then
					local v47 = grid(heal.ally.x or 0, (heal.ally.y or 0) - 2 * pixel, pixel)

					for i9 = 0, 7 do
						local v48 = i9 / 8 * s1 + 0.4
						local v49 = 2 + floor(fn3(v46) * 8)
						local v50 = floor(math.cos(v48) * v49 + 0.5)
						local v51 = floor(math.sin(v48) * v49 * 0.8 + 0.5) - floor(v46 * 3)

						if v46 < 0.45 then
							v1.star(lg, v47, v50, v51, 1, i9 % 2 == 0 and PQ.gold or PQ.pale, PQ.white)
						else
							v1.color(v46 < 0.75 and PQ.gold or PQ.bronze)
							v1.cell(lg, v47, v50, v51)
						end
					end
				end
			end
		end

		local strike = bf.strike

		if strike then
			local v52 = v34 - 0.1
			local v53, v54, v55 = fn15(bf, v52)
			local v56 = v8 <= (strike.x or 0) and 1 or -1

			if v53 then
				for i10 = 1, 12 do
					local v57, v58, v59 = fn15(bf, v52 - i10 * 0.02)

					if v57 then
						local v60 = floor((fn2(i10 + floor(v52 * 50), 4) - 0.5) * 6 + 0.5)
						local v61 = floor((fn2(i10 + floor(v52 * 50), 8) - 0.5) * 14 + 0.5)
						local v62 = grid(v58, v59, pixel)

						if not (i10 <= 3) then
							v1.color(i10 <= 7 and PQ.gold or PQ.bronze)
							v1.cell(lg, v62, v60, v61)
						else
							v1.star(lg, v62, v60, v61, 1, PQ.gold, PQ.white)
						end
					end
				end

				fn10(lg, grid(v54, v55, pixel), 6, 3, 4, v56)
			end

			local v63 = v34 - (bf.strikeDelay or M.RELEASE)

			if v63 >= 0 and v63 < 0.6 then
				local v64 = v63 / 0.6
				local v65 = grid(strike.x or 0, (strike.y or 0) - 2 * pixel, pixel)

				if v63 < 0.06 then
					fn10(lg, v65, 6, 3, 4, v56, PQ.white)
				end

				v1.ring(lg, v65, 0, 0, 4 + floor(fn3(v64) * 12), 1, v64 < 0.25 and PQ.white or v64 < 0.6 and PQ.pale or PQ.sky)

				if v64 > 0.12 then
					v1.ring(lg, v65, 0, 0, 3 + floor(fn3((v64 - 0.12) / 0.88) * 9), 1, v64 < 0.5 and PQ.gold or PQ.bronze)
				end

				local v66 = 10 + floor(fn3(v64) * 6)
				local v67 = v64 < 0.3 and 3 or v64 < 0.6 and 2 or 1

				v1.color(v64 < 0.15 and PQ.white or v64 < 0.55 and PQ.gold or PQ.bronze)

				for i11 = -v66, v66 do
					for i12 = -v66, v66 do
						local v68 = i12 * v56

						if i12 * i12 + i11 * i11 <= v66 * v66 + v66 and (v68 + v67) * (v68 + v67) + i11 * i11 > v66 * v66 + v66 then
							v1.cell(lg, v65, i12 + v56, i11)
						end
					end
				end

				if v63 < 0.3 then
					fn4(lg, v65, 0, 0, 12 - floor(v63 / 0.3 * 10), {
						PQ.white,
						PQ.white,
						PQ.pale,
						PQ.gold,
						PQ.gold,
						PQ.gold,
						PQ.pale,
						PQ.bronze
					})
					fn4(lg, v65, 0, 0, 6 - floor(v63 / 0.3 * 6), {
						PQ.gold,
						PQ.gold,
						PQ.bronze
					}, true)
					v1.disc(lg, v65, 0, 0, v63 < 0.1 and 3 or 1, PQ.white)
				end

				local v69 = 3 + floor(fn3(v64) * 12)

				for i13, item4 in ipairs({
					{
						1,
						-1
					},
					{
						1,
						1
					},
					{
						1,
						0
					},
					{
						-1,
						-1
					},
					{
						-1,
						1
					},
					{
						0,
						-1
					},
					{
						0,
						1
					},
					{
						-1,
						0
					}
				}) do
					local v70 = item4[1] ~= 0 and item4[2] ~= 0 and floor(v69 * 0.7 + 0.5) or v69

					v1.color(v64 < 0.5 and PQ.gold or PQ.bronze)
					v1.cell(lg, v65, item4[1] * v70 * v56, item4[2] * v70)
					v1.color(v64 < 0.5 and PQ.white or PQ.gold)
					v1.cell(lg, v65, item4[1] * (v70 - 1) * v56, item4[2] * (v70 - 1))
				end

				for i14 = 1, 10 do
					v1.color(v64 < 0.5 and PQ.pale or PQ.gold)
					v1.cell(lg, v65, floor((fn2(i14, 11) - 0.5) * 20 + 0.5), floor((fn2(i14, 13) - 0.5) * 8 + v64 * (12 + fn2(i14, 2) * 8) + 0.5))
				end
			end
		end
	end

	lg.pop()
end

function M.draw(bf)
	if bf.style == "queen" then
		return M.drawQueen(bf)
	end

	M.drawMoonlight(bf)

	if bf.strike then
		M.drawStrikePlain(bf)
	end
end

return M
