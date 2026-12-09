-- Submodule: src.ui.effects.earthquake

local M = {
	STYLE = "fault",
	STYLES = {
		dust = true,
		fault = true,
		swell = true,
		plain = true,
		veins = true
	},
	ORDER = {
		"fault",
		"swell",
		"dust",
		"veins",
		"plain"
	}
}

M.W, M.H, M.K = 190, 130, 2.6
M.DUR = 2
M.STEP = 0.03333333333333333
M.FOOT = 29

local s1 = M.W
local s2 = M.H
local s3 = M.K
local floor = math.floor
local sqrt = math.sqrt
local max = math.max
local min = math.min

local function fn1(a1)
	return a1 < 0 and 0 or a1 > 1 and 1 or a1
end

local function fn2(a1)
	a1 = fn1(a1)

	return a1 * a1 * (3 - 2 * a1)
end

local function fn3(a1)
	return {
		(tonumber(a1:sub(1, 2), 16) + 0.25) / 255,
		(tonumber(a1:sub(3, 4), 16) + 0.25) / 255,
		(tonumber(a1:sub(5, 6), 16) + 0.25) / 255
	}
end

local function fn4(color, a1, a2)
	return {
		color[1] + (a1[1] - color[1]) * a2,
		color[2] + (a1[2] - color[2]) * a2,
		color[3] + (a1[3] - color[3]) * a2
	}
end

local s4 = fn3("2e222f")
local s5 = fn3("fff4de")
local s6 = {
	fn3("724113"),
	fn3("ab5c1c"),
	fn3("efac28"),
	fn3("efd8a1")
}
local s7 = {
	"0",
	"3",
	"4",
	"5"
}

function M.readImage(a1)
	if love.filesystem and love.filesystem.getInfo and not love.filesystem.getInfo(a1) then
		return nil
	end

	local ok, res = pcall(love.image.newImageData, a1)

	return ok and res or nil
end

local s8 = {}

function M.ground(stage)
	stage = max(1, min(6, floor(tonumber(stage) or 1)))

	if s8[stage] then
		return s8[stage]
	end

	local v1 = "src/sprites/background/battlefield" .. stage .. "/"
	local v2 = {}

	local function fn21(img)
		if not img then
			return
		end

		local imgW, imgH = img:getDimensions()

		for i7 = 0, min(s2, imgH) - 1 do
			for i8 = 0, min(s1, imgW) - 1 do
				local pxR, pxG, pxB, pxA = img:getPixel(i8, i7)

				if pxA > 0.5 then
					v2[i7 * s1 + i8 + 1] = floor(pxR * 255 + 0.5) * 65536 + floor(pxG * 255 + 0.5) * 256 + floor(pxB * 255 + 0.5)
				end
			end
		end
	end

	for i, item in ipairs(s7) do
		fn21(M.readImage(v1 .. item .. ".png"))
	end

	if stage == 6 then
		fn21(M.readImage(v1 .. "split3.png"))
	end

	local v3 = {}
	local v4
	local v5 = 0

	for j = 88, 118 do
		for k = 0, s1 - 1 do
			local v6 = v2[j * s1 + k + 1]

			if v6 then
				local v7 = (v3[v6] or 0) + 1

				v3[v6] = v7

				if v5 < v7 then
					v4, v5 = v6, v7
				end
			end
		end
	end

	local seen = {}
	local count = 0

	if v4 then
		for i2 = 80 * s1 + 1, s1 * s2 do
			if v2[i2] == v4 then
				seen[i2] = true
				count = count + 1
			end
		end
	end

	if stage == 6 then
		for i3 = 101 * s1 + 1, 108 * s1 do
			if seen[i3] then
				seen[i3] = nil
				count = count - 1
			end
		end
	end

	if count == 0 then
		v4 = nil

		for i4 = 85 * s1 + 1, 123 * s1 do
			seen[i4] = true
		end
	end

	local list = {}
	local v8

	for i5 = 80, s2 - 1 do
		local count2 = 0

		for i6 = 0, s1 - 1 do
			if seen[i5 * s1 + i6 + 1] then
				count2 = count2 + 1
			end
		end

		if count2 >= s1 * 0.5 then
			if not v8 or v8.b ~= i5 - 1 then
				v8 = {
					t = i5,
					b = i5
				}
				list[#list + 1] = v8
			else
				v8.b = i5
			end
		end
	end

	if #list == 0 then
		list[1] = {
			b = 122,
			t = 85
		}
	end

	local color = v4 and {
		(floor(v4 / 65536) + 0.25) / 255,
		(floor(v4 / 256) % 256 + 0.25) / 255,
		(v4 % 256 + 0.25) / 255
	} or fn3("9cb579")
	local v9 = {
		stage = stage,
		mask = seen,
		lanes = list,
		color = color,
		shade = fn4(color, s4, 0.36),
		deep = fn4(color, s4, 0.7),
		light = fn4(color, s5, 0.3),
		bright = fn4(color, s5, 0.52),
		dust = fn4(color, s5, 0.64),
		dustUnder = fn4(color, s5, 0.4),
		dustShade = fn4(color, s4, 0.12)
	}

	s8[stage] = v9

	return v9
end

local function fn5(snapshot, a1, a2)
	return a1 >= 0 and a1 < s1 and a2 >= 0 and a2 < s2 and snapshot.mask[a2 * s1 + a1 + 1] == true
end

local function fn6(snapshot, a1, a2, a3, a4, a5)
	if fn5(snapshot, a2, a3) then
		a1:setPixel(a2, a3, a4[1], a4[2], a4[3], a5 or 1)
	end
end

local function fn7(a1, a2)
	local lanes = a1.lanes[1]
	local huge = math.huge

	for i, lane in ipairs(a1.lanes) do
		local v1 = a2 < lane.t and lane.t - a2 or a2 > lane.b and a2 - lane.b or 0

		if v1 < huge then
			lanes, huge = lane, v1
		end
	end

	return lanes
end

local function fn8(snapshot, state)
	local v1 = state.u or s1 * 0.55
	local v2 = state.v or 104
	local v3 = max(0, min(s1 - 1, floor(v1)))
	local v4 = floor(v2)
	local huge = math.huge

	for i = 80, s2 - 1 do
		for j = max(0, floor(v1) - 14), min(s1 - 1, floor(v1) + 14) do
			if snapshot.mask[i * s1 + j + 1] then
				local v5 = j - v1
				local v6 = (i - v2) * s3
				local distSq = v5 * v5 + v6 * v6

				if distSq < huge then
					v3, v4, huge = j, i, distSq
				end
			end
		end
	end

	return v3, v4
end

local function fn9(a1, a2, a3, a4)
	local v1 = a1 - a3
	local v2 = (a2 - a4) * s3

	return sqrt(v1 * v1 + v2 * v2)
end

local s9 = 260

local function fn10(a1, a2, a3, a4)
	local list = {}

	local function fn21(a5, a6, a7, a8, a9, a10, a11, a12)
		local list3 = {}
		local v13 = a6
		local v14 = a4:random(3, 7)

		for i7 = 0, a9 - 1 do
			local v15 = a5 + i7 * a7

			if v15 < 0 or v15 >= s1 then
				break
			end

			v14 = v14 - 1

			if v14 <= 0 then
				v14 = a4:random(4, 9)

				local roll2 = a4:random() < 0.5 and -1 or 1

				if v13 - a6 >= 2 then
					roll2 = -1
				elseif a6 - v13 >= 2 then
					roll2 = 1
				end

				if a11 <= v13 + roll2 and a12 >= v13 + roll2 then
					v13 = v13 + roll2
				end
			end

			local v16 = i7 / max(1, a9)
			local v17 = 1

			if a10 >= 3 then
				v17 = i7 < 6 and 3 or v16 < 0.65 and 2 or 1
			elseif a10 == 2 then
				v17 = v16 < 0.45 and 2 or 1
			end

			list3[#list3 + 1] = {
				v15,
				v13,
				v17,
				a8 + i7 / s9
			}
		end

		list[#list + 1] = list3

		return list3
	end

	local function fn22(a5, a6, a7, a8)
		local v13 = a4:random(12, 20)
		local roll2 = a4:random() < 0.5 and -1 or 1

		while v13 < #a5 - 6 do
			local v14 = a5[v13]
			local list3 = {}
			local v15 = v14[1]
			local v16 = v14[2] + (roll2 > 0 and floor((v14[3] + 1) / 2) or -floor(v14[3] / 2))
			local v17 = a4:random(2, 3)

			for i7 = 1, a4:random(3, 6) do
				v15 = v15 + a6

				if i7 % v17 == 0 and v16 + roll2 >= a7 - 1 and v16 + roll2 <= a8 + 1 then
					v16 = v16 + roll2
				end

				list3[#list3 + 1] = {
					v15,
					v16,
					1,
					v14[4] + i7 * 1.6 / s9
				}
			end

			list[#list + 1] = list3
			roll2 = -roll2
			v13 = v13 + a4:random(24, 40)
		end
	end

	local v1 = fn7(a1, a3)
	local v2 = v1.t + 2
	local v3 = v1.b - 2

	for i, item in ipairs({
		1,
		-1
	}) do
		local v4 = item > 0 and s1 - 1 - a2 or a2

		fn22(fn21(a2, a3, item, 0, floor(v4 * (0.78 + a4:random() * 0.2)), 3, v2, v3), item, v2, v3)
	end

	local list2 = {}

	for j, lane in ipairs(a1.lanes) do
		if lane ~= v1 and lane.b - lane.t >= 6 then
			list2[#list2 + 1] = {
				floor((lane.t + lane.b) * 0.5),
				lane
			}
		end
	end

	if #list2 == 0 then
		local v5 = a3 - v2
		local v6 = v3 - a3

		if max(v5, v6) >= 10 then
			local roll = v6 < v5 and a3 - a4:random(10, min(13, v5)) or a3 + a4:random(10, min(13, v6))

			list2[1] = {
				roll,
				v1
			}
		end
	end

	for k, item2 in ipairs(list2) do
		local v7 = item2[1]
		local v8 = item2[2]
		local v9 = max(4, min(s1 - 5, a2 + a4:random(-16, 16)))
		local v10 = fn9(v9, v7, a2, a3) / s9

		for i2, item3 in ipairs({
			1,
			-1
		}) do
			local v11 = item3 > 0 and s1 - 1 - v9 or v9

			fn22(fn21(v9, v7, item3, v10, floor(v11 * (0.55 + a4:random() * 0.3)), 2, v8.t + 2, v8.b - 2), item3, v8.t + 2, v8.b - 2)
		end
	end

	local v12 = 0

	for i3, item4 in ipairs(list) do
		for i4, item5 in ipairs(item4) do
			v12 = max(v12, item5[4])
		end
	end

	for i5, item6 in ipairs(list) do
		for i6, item7 in ipairs(item6) do
			item7[5] = 1.25 + (v12 - item7[4]) * 0.4
		end
	end

	return list
end

local function fn11(snapshot, geo, a1, a2)
	local function fn21(a3)
		local v5 = a1 - a3[4]

		if v5 < 0 then
			return nil
		end

		local v6 = a1 - a3[5]

		if v6 > 0 then
			local v7 = floor(a3[3] * (1 - v6 / 0.22) + 0.5)

			if v7 < 1 then
				return v6 < 0.42 and 0 or nil
			end

			return v7
		end

		return max(1, floor(a3[3] * fn2(v5 / 0.1) + 0.5))
	end

	for i = 1, 2 do
		for j, item in ipairs(geo) do
			for k, item2 in ipairs(item) do
				local v1 = fn21(item2)

				if v1 then
					local v2 = item2[1]
					local v3 = item2[2]

					if v1 ~= 0 then
						local v4 = v3 - floor((v1 - 1) / 2)

						if i ~= 1 then
							for i2 = 0, v1 - 1 do
								fn6(snapshot, a2, v2, v4 + i2, snapshot.deep)
							end
						else
							if v1 >= 2 then
								fn6(snapshot, a2, v2, v4 - 1, snapshot.shade)
							end

							fn6(snapshot, a2, v2, v4 + v1, snapshot.light)
						end
					elseif i == 2 then
						fn6(snapshot, a2, v2, v3, snapshot.shade)
					end
				end
			end
		end
	end
end

local s10 = 150

local function fn12(a1, a2, a3)
	local v1 = (a1 - a2) / a3

	if v1 <= -1 or v1 >= 1 then
		return 0
	end

	local v2 = 1 - v1 * v1

	return v2 * v2
end

local function fn13(snapshot, eu, ev, a1, glowData)
	local mask = snapshot.mask
	local bright = snapshot.bright
	local deep = snapshot.deep
	local v1 = fn2(a1 / 0.05) * (1 - fn2((a1 - 0.1) / 0.35))

	for i = 80, s2 - 1 do
		local v2 = (i - ev) * s3

		for j = 0, s1 - 1 do
			if mask[i * s1 + j + 1] then
				local v3 = j - eu
				local dist = sqrt(v3 * v3 + v2 * v2)
				local v4 = -0.8 * v1 * (1 - fn2(dist / 11))

				for k = 1, 2 do
					local v5 = (k - 1) * 0.45
					local v6 = s10 * (a1 - v5) - dist

					if v6 > -4 and v6 < 32 then
						v4 = v4 + (k == 1 and 1 or 0.55) * (1 - fn2(dist / 230)) * fn2((a1 - v5) / 0.06) * (1 - fn2((a1 - v5 - 0.5) / 0.6)) * (fn12(v6, 5, 8) - 0.85 * fn12(v6, 19, 10))
					end
				end

				if v4 > 0.02 then
					local v7 = min(0.58, v4 * 0.6)

					glowData:setPixel(j, i, bright[1] * v7, bright[2] * v7, bright[3] * v7, v7)
				elseif v4 < -0.02 then
					local v8 = min(0.5, -v4 * 0.52)

					glowData:setPixel(j, i, deep[1] * v8, deep[2] * v8, deep[3] * v8, v8)
				end
			end
		end
	end
end

local s11 = 0.07
local s12 = 200
local s13 = {
	{
		"fill",
		{
			{
				3,
				-1,
				1.3
			}
		}
	},
	{
		"fill",
		{
			{
				4.5,
				-1.5,
				1.8
			},
			{
				2,
				-1,
				1.1
			},
			{
				6,
				-1,
				1.1
			}
		}
	},
	{
		"fill",
		{
			{
				6,
				-2,
				2.2
			},
			{
				3.5,
				-1.2,
				1.4
			},
			{
				8.5,
				-1.3,
				1.5
			},
			{
				5,
				-3.5,
				1.2
			}
		}
	},
	{
		"fill",
		{
			{
				8,
				-2.4,
				2.4
			},
			{
				5,
				-1.4,
				1.6
			},
			{
				11,
				-1.6,
				1.8
			},
			{
				7,
				-4.2,
				1.5
			},
			{
				9.8,
				-3.8,
				1.2
			}
		}
	},
	{
		"fill",
		{
			{
				10,
				-2.8,
				2.5
			},
			{
				6.5,
				-1.6,
				1.6
			},
			{
				13,
				-1.8,
				1.9
			},
			{
				9,
				-4.8,
				1.6
			},
			{
				11.8,
				-4.4,
				1.3
			}
		}
	},
	{
		"fill",
		{
			{
				11.5,
				-3.2,
				2.4
			},
			{
				8,
				-1.8,
				1.5
			},
			{
				14.5,
				-2,
				1.8
			},
			{
				10.5,
				-5.2,
				1.5
			},
			{
				13.2,
				-4.9,
				1.2
			}
		}
	},
	{
		"outline",
		{
			{
				12.5,
				-3.6,
				2.3
			},
			{
				9,
				-2,
				1.4
			},
			{
				15.5,
				-2.2,
				1.7
			},
			{
				11.5,
				-5.6,
				1.4
			},
			{
				14,
				-5.2,
				1.1
			}
		}
	},
	{
		"outline",
		{
			{
				13,
				-4,
				1.8
			},
			{
				9.5,
				-2.2,
				1
			},
			{
				16,
				-2.4,
				1.3
			},
			{
				12,
				-6,
				1
			}
		}
	}
}
local s14 = {}

local function fn14(a1, a2)
	local v1 = a1 * 1000 + floor(a2 * 100 + 0.5)

	if s14[v1] then
		return s14[v1]
	end

	local seen = {}
	local list = {}

	for i = 1, -1, -2 do
		for j, item in ipairs(s13[a1][2]) do
			local v2 = item[1] * a2 * i
			local v3 = item[2] * a2
			local v4 = item[3] * a2

			for k = floor(v3 - v4), floor(v3 + v4 + 1) do
				for i2 = floor(v2 - v4), floor(v2 + v4 + 1) do
					local v5 = i2 - v2
					local v6 = k - v3
					local v7 = (i2 + 64) * 256 + k + 64

					if k <= 1 and v5 * v5 + v6 * v6 <= v4 * v4 + 0.3 and not seen[v7] then
						seen[v7] = true
						list[#list + 1] = {
							i2,
							k
						}
					end
				end
			end
		end
	end

	local function fn21(a3, a4)
		return seen[(a3 + 64) * 256 + a4 + 64]
	end

	local list2 = {}
	local v8 = s13[a1][1] == "fill"

	for i3, item2 in ipairs(list) do
		local v9 = item2[1]
		local v10 = item2[2]
		local v11 = not fn21(v9 - 1, v10) or not fn21(v9 + 1, v10) or not fn21(v9, v10 - 1) or not fn21(v9, v10 + 1)

		if v8 or v11 then
			local v12 = "dust"

			if not v8 then
				v12 = "dustUnder"
			elseif not fn21(v9, v10 + 1) then
				v12 = v10 >= 1 and "dustShade" or "dustUnder"
			end

			list2[#list2 + 1] = {
				v9,
				v10,
				v12
			}
		end
	end

	s14[v1] = list2

	return list2
end

local function fn15(a1, a2, a3, a4)
	local v1 = {
		{
			a2,
			a3,
			0,
			1.25
		}
	}

	for i = 1, 90 do
		local v2 = a4:random(6, s1 - 7)
		local lanes = a1.lanes[a4:random(1, #a1.lanes)]
		local roll = 0.68 + a4:random() * 0.42
		local v3 = lanes.t + floor(6 * roll + 1.5)

		if v3 <= lanes.b - 1 then
			local v4 = a4:random(v3, lanes.b - 1)
			local v5 = fn5(a1, v2, v4) and fn9(v2, v4, a2, a3) > 26

			for j, item in ipairs(v1) do
				if v5 and fn9(v2, v4, item[1], item[2]) < 36 * max(roll, item[4]) then
					v5 = false
				end
			end

			if v5 then
				local v6 = fn9(v2, v4, a2, a3)

				v1[#v1 + 1] = {
					v2,
					v4,
					v6 / s12 + a4:random() * 0.06,
					roll
				}
			end
		end
	end

	return v1
end

local function fn16(snapshot, geo, a1, a2)
	for i, item in ipairs(geo) do
		local v1 = floor((a1 - item[3]) / s11) + 1

		if a1 >= item[3] and s13[v1] then
			for j, item2 in ipairs(fn14(v1, item[4])) do
				fn6(snapshot, a2, item[1] + item2[1], item[2] + item2[2], snapshot[item2[3]])
			end
		end
	end
end

local s15 = 220

local function fn17(a1, a2, a3, a4)
	local list = {}

	for i = 1, 150 do
		local roll = a4:random() * (s1 + 24) - 12
		local roll2 = 80 + a4:random() * 50

		if a4:random() < 0.16 + 0.84 * math.exp(-fn9(roll, roll2, a2, a3) / 42) then
			list[#list + 1] = {
				roll,
				roll2 * s3
			}
		end
	end

	local mask = a1.mask
	local v1 = {}

	for j = 80, s2 - 1 do
		local v2 = j * s3

		for k = 0, s1 - 1 do
			local v3 = j * s1 + k + 1

			if mask[v3] then
				local v4 = 1
				local huge = math.huge

				for i2 = 1, #list do
					local v5 = list[i2][1] - k
					local v6 = list[i2][2] - v2
					local distSq = v5 * v5 + v6 * v6

					if distSq < huge then
						v4, huge = i2, distSq
					end
				end

				v1[v3] = v4
			end
		end
	end

	local lines = {}
	local seen = {}
	local v7 = {}

	local function fn21(a5, a6, a7, a8)
		local v19 = a6 * s1 + a5 + 1

		if seen[v19] or not mask[v19] then
			return
		end

		seen[v19] = true
		lines[#lines + 1] = {
			a5,
			a6,
			a7 / s15 + a4:random() * 0.02,
			0,
			a7 < 50,
			a8
		}
	end

	for i3 = 80, s2 - 1 do
		for i4 = 0, s1 - 1 do
			local v8 = i3 * s1 + i4 + 1
			local v9 = v1[v8]
			local v10 = v9 and (i4 < s1 - 1 and v1[v8 + 1] ~= v9 and v1[v8 + 1] or v1[v8 + s1] ~= v9 and v1[v8 + s1])

			if v10 then
				local v11 = min(v9, v10)
				local v12 = max(v9, v10)
				local v13 = v11 * 4096 + v12

				if not v7[v13] then
					v7[v13] = a4:random()
				end

				local v14 = fn9(i4, i3, a2, a3)

				if v7[v13] < 1.15 - v14 / 150 then
					fn21(i4, i3, v14, v13)

					if v14 < 26 then
						fn21(i4, i3 - 1, v14, v13)
					end
				end
			end
		end
	end

	local v15 = {}

	for i5, item in ipairs(lines) do
		v15[item[6]] = (v15[item[6]] or 0) + 1
	end

	local list2 = {}

	for i6, item2 in ipairs(lines) do
		if v15[item2[6]] >= 5 then
			list2[#list2 + 1] = item2
		else
			seen[item2[2] * s1 + item2[1] + 1] = nil
		end
	end

	lines = list2

	for i7 = -2, 2 do
		fn21(a2 + i7, a3, math.abs(i7), -1)
	end

	local v16 = 0

	for i8, item3 in ipairs(lines) do
		v16 = max(v16, item3[3])
	end

	for i9, item4 in ipairs(lines) do
		item4[4] = 1.3 + (v16 - item4[3]) * 0.35
	end

	local v17 = {}
	local list3 = {}

	for i10 = 80, s2 - 1 do
		for i11 = 0, s1 - 1 do
			local count = 0

			for i12 = -3, 3 do
				if seen[i10 * s1 + i11 + i12 + 1] and i11 + i12 >= 0 and i11 + i12 < s1 then
					count = count + 1
				end
			end

			v17[i10 * s1 + i11 + 1] = count
		end
	end

	for i13 = 80, s2 - 1 do
		for i14 = 0, s1 - 1 do
			local v18 = i13 * s1 + i14 + 1

			if mask[v18] then
				local total = 0

				for i15 = -2, 2 do
					total = total + (v17[v18 + i15 * s1] or 0)
				end

				if total > 0 then
					list3[#list3 + 1] = {
						i14,
						i13,
						min(1, total / 9),
						fn9(i14, i13, a2, a3) / s15
					}
				end
			end
		end
	end

	return {
		lines = lines,
		glow = list3
	}
end

local function fn18(snapshot, slotMachine, a1, a2, glowData)
	if glowData then
		local v1 = s6[3]
		local v2 = 1 - fn2((a1 - 1.1) / 0.3)

		for i, item in ipairs(slotMachine.glow) do
			local v3 = a1 - item[4]

			if v3 > 0 then
				local v4 = item[3] * 0.42 * v2 * fn2(v3 / 0.08) * (1 - fn2((v3 - 0.08) / 0.45))

				if v4 > 0.01 then
					glowData:setPixel(item[1], item[2], v1[1] * v4, v1[2] * v4, v1[3] * v4, v4)
				end
			end
		end
	end

	for j, line in ipairs(slotMachine.lines) do
		local v5 = a1 - line[3]
		local v6 = a1 - line[4]

		if v5 >= 0 and v6 <= 0.25 then
			local v7

			if v6 > 0 then
				v7 = snapshot.shade
			elseif v5 < 0.07 and line[5] then
				v7 = s6[4]
			elseif v5 < 0.25 then
				v7 = s6[3]
			elseif v5 < 0.55 then
				v7 = s6[2]
			elseif v5 < 1 then
				v7 = s6[1]
			else
				v7 = snapshot.deep
			end

			fn6(snapshot, a2, line[1], line[2], v7)
		end
	end
end

local s16

local function fn19(rect, a1, a2)
	local loaded = package.loaded["src.data.assets"]
	local earthquake = loaded and loaded.backgrounds and loaded.backgrounds.earthquake

	if not earthquake or not earthquake[1] then
		if not s16 then
			s16 = {}

			for i = 1, 7 do
				local ok, res = pcall(love.graphics.newImage, string.format("src/sprites/background/battlefield1/earthquake%d.png", i))

				if ok then
					res:setFilter("nearest", "nearest")

					s16[i] = res
				end
			end
		end

		earthquake = s16
	end

	local v1 = a1 / a2
	local v2 = 0.35 / a2
	local v3 = 7

	if v1 < v2 then
		v3 = floor(v1 / v2 * 6) + 1
	elseif v1 > 1 - v2 then
		v3 = floor((1 - v1) / v2 * 6) + 1
	end

	local v4 = earthquake[min(7, max(1, v3))]

	if v4 then
		love.graphics.setColor(1, 1, 1, 1)
		love.graphics.draw(v4, rect.x, rect.y, 0, rect.w / v4:getWidth(), rect.h / v4:getHeight())
	end
end

local s17 = {
	fault = fn10,
	dust = fn15,
	veins = fn17
}

function M.render(snapshot, state, a1, a2, a3, glowData)
	if state.euStage ~= snapshot.stage then
		state.eu, state.ev = fn8(snapshot, state)
		state.euStage, state.geo = snapshot.stage, {}
	end

	local eu = state.eu
	local ev = state.ev

	state.geo = state.geo or {}

	local geo = state.geo[a2]

	if not geo and s17[a2] then
		geo = s17[a2](snapshot, eu, ev, love.math.newRandomGenerator(state.seed or 1))
		state.geo[a2] = geo
	end

	if a2 == "fault" then
		fn11(snapshot, geo, a1, a3)
	elseif a2 == "swell" then
		fn13(snapshot, eu, ev, a1, glowData)
	elseif a2 == "dust" then
		fn16(snapshot, geo, a1, a3)
	elseif a2 == "veins" then
		fn18(snapshot, geo, a1, a3, glowData)
	end
end

local s18

local function fn20()
	if s18 then
		return s18
	end

	s18 = {
		data = love.image.newImageData(s1, s2),
		blank = love.image.newImageData(s1, s2),
		glowData = love.image.newImageData(s1, s2)
	}
	s18.image = love.graphics.newImage(s18.data)

	s18.image:setFilter("nearest", "nearest")

	s18.glowImage = love.graphics.newImage(s18.glowData)

	s18.glowImage:setFilter("linear", "linear")

	return s18
end

local s19 = {
	swell = true,
	veins = true
}

M.count = 0

function M.start(self, rect)
	M.count = M.count + 1

	local v1 = {
		seed = 9173 + M.count * 31
	}

	if self and rect and (tonumber(rect.w) or 0) > 0 and (tonumber(rect.h) or 0) > 0 then
		v1.u = ((tonumber(self.x) or 0) - rect.x) * s1 / rect.w
		v1.v = ((tonumber(self.y) or 0) + M.FOOT - rect.y) * s2 / rect.h
	end

	M.state = v1

	return v1
end

function M.drawAt(rect, a1, selectedStage, state, a2, a3)
	a3 = a3 or M.DUR

	if not rect or not a1 or not (a1 >= 0) or not (a1 <= a3) then
		return
	end

	a2 = M.STYLES[a2] and a2 or "fault"

	love.graphics.push("all")
	love.graphics.setBlendMode("alpha")

	if a2 == "plain" then
		fn19(rect, a1, a3)
		love.graphics.pop()

		return
	end

	local v1 = fn20()
	local snapshot = M.ground(selectedStage)
	local v2 = floor(a1 / M.STEP)

	if v1.st ~= state or v1.style ~= a2 or v1.stage ~= snapshot.stage or v1.step ~= v2 then
		v1.st, v1.style, v1.stage, v1.step = state, a2, snapshot.stage, v2

		v1.data:paste(v1.blank, 0, 0, 0, 0, s1, s2)

		local glowData = s19[a2] and v1.glowData or nil

		if glowData then
			glowData:paste(v1.blank, 0, 0, 0, 0, s1, s2)
		end

		M.render(snapshot, state, v2 * M.STEP, a2, v1.data, glowData)
		v1.image:replacePixels(v1.data)

		if glowData then
			v1.glowImage:replacePixels(glowData)
		end
	end

	love.graphics.setColor(1, 1, 1, 1)

	local v3 = rect.w / s1
	local v4 = rect.h / s2

	if s19[a2] then
		love.graphics.setBlendMode("alpha", "premultiplied")
		love.graphics.draw(v1.glowImage, rect.x, rect.y, 0, v3, v4)
		love.graphics.setBlendMode("alpha")
	end

	love.graphics.draw(v1.image, rect.x, rect.y, 0, v3, v4)
	love.graphics.pop()
end

function M.draw(rect, a1, snapshot, a2)
	local state = M.state or M.start(nil, nil)
	local selectedStage = snapshot and (snapshot.stage or snapshot.currentStage or snapshot.selectedStage) or 1

	M.drawAt(rect, a1, selectedStage, state, M.STYLE, a2)
end

function M.warm(snapshot)
	fn20()
	M.ground(snapshot and (snapshot.stage or snapshot.currentStage or snapshot.selectedStage) or 1)
end

return M
