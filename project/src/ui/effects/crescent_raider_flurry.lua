-- Submodule: src.ui.effects.crescent_raider_flurry

local M = {}
local s1 = {
	white = {
		1,
		1,
		1
	},
	cyanLight = {
		0.65,
		0.95,
		1
	},
	cyanNeon = {
		0.05,
		0.88,
		1
	},
	cyanDeep = {
		0.04,
		0.48,
		0.85
	},
	goldSpark = {
		1,
		0.88,
		0.3
	},
	goldHot = {
		1,
		0.55,
		0.08
	},
	purpleCore = {
		0.65,
		0.22,
		0.98
	}
}
local s2 = {
	{
		ry = 0.22,
		tilt = 0.28,
		dur = 0.18,
		rx = 0.52,
		cyOff = 0.02,
		cxOff = -0.06,
		tOffset = 0,
		angStart = -math.pi * 0.75,
		angSpan = math.pi * 0.72
	},
	{
		ry = 0.2,
		tilt = -0.38,
		dur = 0.18,
		rx = 0.48,
		cyOff = -0.06,
		cxOff = 0.06,
		tOffset = 0.09,
		angStart = math.pi * 0.2,
		angSpan = math.pi * 0.75
	},
	{
		ry = 0.24,
		tilt = 0.18,
		dur = 0.18,
		rx = 0.5,
		cyOff = 0.05,
		cxOff = -0.04,
		tOffset = 0.18,
		angStart = math.pi * 0.85,
		angSpan = -math.pi * 0.7
	},
	{
		ry = 0.16,
		tilt = 0,
		dur = 0.2,
		rx = 0.46,
		cyOff = 0,
		cxOff = 0,
		tOffset = 0.27,
		angStart = -math.pi * 0.5,
		angSpan = math.pi * 1.85
	}
}

local function fn1(a1)
	return math.max(0, math.min(1, tonumber(a1) or 0))
end

local function fn2(a1)
	local v1 = fn1(a1)

	return v1 * v1 * (3 - 2 * v1)
end

local function fn3(a1)
	local crescentRaiderFlurryState = a1 and a1._crescentRaiderFlurryState

	if not crescentRaiderFlurryState then
		return nil, 0, nil, 0
	end

	local crescentRaiderFlurryFrameDur = math.max(0.02, tonumber(a1.crescentRaiderFlurryFrameDur) or 0.08)
	local crescentRaiderFlurryDur = math.max(0.1, tonumber(a1.crescentRaiderFlurryDur) or 2)
	local phase = crescentRaiderFlurryState.phase
	local v1 = math.max(0, tonumber(crescentRaiderFlurryState.t) or 0)

	if phase == "startup" then
		local v2 = fn1(v1 / crescentRaiderFlurryFrameDur)

		return v1, fn2(v2), "startup", v2
	elseif phase == "spin" then
		return crescentRaiderFlurryFrameDur + v1, 1, "spin", fn1(v1 / crescentRaiderFlurryDur)
	elseif phase == "recovery" then
		local v3 = crescentRaiderFlurryFrameDur * 5
		local v4 = fn1(v1 / v3)

		return crescentRaiderFlurryFrameDur + crescentRaiderFlurryDur + v1, 1 - fn2(v4), "recovery", v4
	end

	return nil, 0, nil, 0
end

local function fn4(a1, a2)
	return math.floor((tonumber(a1) or 0) / a2 + 0.5) * a2
end

local function fn5(a1, a2, a3, a4, a5, a6, a7)
	if a7 <= 0.01 then
		return
	end

	local v1 = math.max(a5, fn4(a3, a5))
	local v2 = math.max(a5, fn4(a4, a5))

	love.graphics.setColor(a6[1], a6[2], a6[3], fn1(a7))
	love.graphics.rectangle("fill", fn4(a1 - v1 * 0.5, a5), fn4(a2 - v2 * 0.5, a5), v1, v2)
end

local function fn6(a1, a2, a3, a4, a5, a6)
	if a6 <= 0.01 then
		return
	end

	local v1 = math.max(1, math.floor(a3 or 1))
	local v2 = (v1 * 2 + 1) * a4

	love.graphics.setColor(a5[1], a5[2], a5[3], fn1(a6))
	love.graphics.rectangle("fill", fn4(a1 - v1 * a4, a4), fn4(a2, a4), v2, a4)
	love.graphics.rectangle("fill", fn4(a1, a4), fn4(a2 - v1 * a4, a4), a4, v2)
end

local function fn7(a1, a2, a3, a4, a5, a6)
	if a6 <= 0.01 then
		return
	end

	local v1 = math.max(1, math.floor(a3 or 1))

	love.graphics.setColor(a5[1], a5[2], a5[3], fn1(a6))

	for i = -v1, v1 do
		local v2 = v1 - math.abs(i)

		if v2 >= 0 then
			love.graphics.rectangle("fill", fn4(a1 - v2 * a4, a4), fn4(a2 + i * a4, a4), (v2 * 2 + 1) * a4, a4)
		end
	end
end

local function fn8(a1, sinA)
	if a1 then
		return sinA >= 0
	end

	return sinA < 0
end

local function fn9(a1, a2, a3, a4, a5, a6, a7)
	local v1 = a1 and 1 or 0.7
	local v2 = 0.36

	for i, item in ipairs(s2) do
		local v3 = (a6 - item.tOffset) % v2

		if v3 < item.dur then
			local v4 = v3 / item.dur
			local v5 = a7 * (1 - v4 * v4) * v1

			if v5 > 0.02 then
				local v6 = a2 + item.cxOff * a4
				local v7 = a3 + item.cyOff * a4
				local v8 = a4 * item.rx
				local v9 = a4 * item.ry
				local v10 = a4 * item.tilt
				local v11 = math.min(1, v4 * 1.7)
				local v12 = item.angStart + item.angSpan * v11
				local v13 = item.angSpan * math.min(0.68, 0.2 + v4 * 0.65)
				local v14 = 13

				for j = 0, v14 do
					local v15 = j / v14
					local v16 = v12 - v15 * v13
					local sinA = math.sin(v16)

					if fn8(a1, sinA) then
						local v17 = v6 + math.cos(v16) * v8
						local v18 = v7 + math.sin(v16) * v9 + math.cos(v16) * v10
						local v19 = 1 - v15

						if j == 0 and v4 < 0.55 then
							fn6(v17, v18, 2, a5, s1.white, v5 * 1.1)
							fn7(v17, v18, 1, a5, s1.goldSpark, v5 * 0.95)
							fn5(v17, v18, a5, a5, a5, s1.cyanLight, v5 * 1.2)
						else
							local v20 = v19 > 0.45 and 2 or 1
							local v21 = v19 > 0.65 and s1.cyanNeon or v19 > 0.3 and s1.cyanDeep or s1.purpleCore
							local v22 = v5 * (0.35 + v19 * 0.65)

							fn5(v17, v18, a5 * (v20 + 1), a5 * v20, a5, v21, v22)

							if v19 > 0.4 then
								fn5(v17, v18 - a5, a5 * v20, a5, a5, s1.white, v22 * 0.9)
							end

							local v23 = v16 + (item.angSpan > 0 and -0.14 or 0.14)
							local v24 = v6 + math.cos(v23) * (v8 * 0.96)
							local v25 = v7 + math.sin(v23) * v9 + math.cos(v23) * v10

							fn5(v24, v25, a5 * 2, a5, a5, s1.purpleCore, v22 * 0.4)
						end
					end
				end

				if v4 > 0.25 then
					local v26 = 5

					for k = 1, v26 do
						local v27 = (v4 - 0.25) / 0.75
						local v28 = v12 - k / v26 * v13 + k * 0.18
						local sinA2 = math.sin(v28)

						if fn8(a1, sinA2) then
							local v29 = 1 + v27 * 0.3
							local v30 = v6 + math.cos(v28) * v8 * v29
							local v31 = v7 + math.sin(v28) * v9 * v29 + math.cos(v28) * v10 - v27 * a4 * 0.06
							local v32 = v5 * (1 - v27) * (a1 and 0.9 or 0.5)
							local v33 = k % 2 == 0 and s1.cyanNeon or s1.goldSpark

							fn5(v30, v31, a5 * 2, a5, a5, v33, v32)
						end
					end
				end
			end
		end
	end
end

local function fn10(a1, a2, a3, a4, a5, a6, a7, a8)
	if a6 == "startup" then
		local v1 = a8 * (1 - a7 * 0.2)

		fn6(a2, a3, math.max(1, math.floor(3 * a7 + 0.5)), a5, s1.white, v1 * 1.1)
		fn7(a2, a3, math.max(1, math.floor(2 * a7 + 0.5)), a5, s1.goldSpark, v1 * 0.9)
	elseif a6 == "recovery" then
		local v2 = 6
		local v3 = 1 - (1 - a7) * (1 - a7)

		for i = 1, v2 do
			local v4 = i * (math.pi * 2 / v2)
			local sinA = math.sin(v4)

			if fn8(a1, sinA) then
				local v5 = a4 * (0.3 + v3 * 0.35)
				local v6 = a2 + math.cos(v4) * v5
				local v7 = a3 + math.sin(v4) * (v5 * 0.4) - v3 * (a4 * 0.1)
				local v8 = a8 * (1 - a7) * (a1 and 0.8 or 0.45)

				fn5(v6, v7, a5 * 2, a5, a5, s1.cyanNeon, v8)
				fn6(v6, v7, 1, a5, s1.white, v8 * 0.7)
			end
		end
	end
end

local function fn11(a1, a2, a3, a4, a5, a6)
	if not love or not love.graphics or not a1 then
		return
	end

	local v1, v2, v3, v4 = fn3(a1)

	if not v1 or v2 <= 0.001 then
		return
	end

	local v5 = math.max(16, tonumber(a4) or 32)
	local v6 = math.max(1, math.floor(v5 / 32 + 0.5))
	local v7 = fn4(a2, v6)
	local v8 = fn4((tonumber(a3) or 0) + v5 * 0.02, v6)
	local v9 = fn1(a5 == nil and 1 or a5) * v2 * 1.1

	love.graphics.push("all")
	love.graphics.setShader()
	love.graphics.setBlendMode("alpha", "alphamultiply")
	fn9(a6, v7, v8, v5, v6, v1, v9)

	if v3 == "startup" or v3 == "recovery" then
		fn10(a6, v7, v8, v5, v6, v3, v4, v9)
	end

	love.graphics.pop()
end

function M.drawBehind(a1, a2, a3, a4, a5)
	fn11(a1, a2, a3, a4, a5, false)
end

function M.drawAbove(a1, a2, a3, a4, a5)
	fn11(a1, a2, a3, a4, a5, true)
end

return M
