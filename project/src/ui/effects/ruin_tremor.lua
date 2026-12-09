-- Submodule: src.ui.effects.ruin_tremor

local s1 = 1.6
local M = {
	SHAKE_DUR = 0.4,
	SHAKE_AMP = 3,
	PACE = s1,
	duration = 0.9 * s1
}
local floor = math.floor
local max = math.max
local min = math.min
local sin = math.sin
local cos = math.cos
local abs = math.abs
local s2 = math.pi * 2
local s3 = {
	ink = {
		0.1,
		0.06,
		0.16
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
	mid2 = {
		0.58,
		0.26,
		0.85
	},
	light = {
		0.78,
		0.55,
		0.97
	},
	core = {
		0.87,
		0.74,
		0.99
	},
	white = {
		0.97,
		0.94,
		1
	},
	slate = {
		0.22,
		0.22,
		0.34
	},
	slateMid = {
		0.31,
		0.31,
		0.47
	},
	slateLight = {
		0.47,
		0.47,
		0.59
	}
}
local s4 = 0.24

local function fn1(a1)
	return max(0, min(1, a1))
end

local function fn2(a1, a2)
	local sinA = sin(a1 * 0.0131 + a2 * 12.9898) * 43758.5453

	return sinA - floor(sinA)
end

local function fn3(lg, a1)
	lg.setColor(a1[1], a1[2], a1[3], 1)
end

local function fn4(lg, a1, a2, pixel)
	lg.rectangle("fill", a1 * pixel, a2 * pixel, pixel, pixel)
end

local function fn5(footY, pixel)
	return floor(footY / pixel + 0.5)
end

local function fn6(fx, a1, a2, pixel)
	local v1 = (a1 + 0.5) * pixel
	local v2 = (a2 + 0.5) * pixel

	if fx.occluder then
		return fx.occluder(v1, v2)
	end

	local cover = fx.cover

	if not cover or not cover.data or cover.ux == 0 or cover.uy == 0 then
		return false
	end

	local v3 = floor((v1 - cover.ox) / cover.ux)
	local v4 = floor((v2 - cover.oy) / cover.uy)

	if v3 < 0 or v4 < 0 or v3 >= cover.qw or v4 >= cover.qh then
		return false
	end

	local pxR, pxG, pxB, pxA = cover.data:getPixel(cover.qx + v3, cover.qy + v4)

	return pxA > 0
end

local function fn7(fx)
	return max(0.1, min(1, fx.groundScale or 0.5))
end

local function fn8(fx, a1)
	local v1 = (fx.radius or 64) * fn7(fx)

	return fn1((a1 - ((fx.footY or 0) - v1)) / (2 * v1))
end

local function fn9(fx, a1)
	return (a1 / max(1, fx.radius or 64))^1.6 * s4
end

local function fn10(a1, a2, a3)
	local v1 = a1 - a2

	if v1 < 0 then
		return 0
	end

	if v1 < 0.03 then
		return max(1, floor(a3 * 0.5 + 0.5))
	end

	if v1 < 0.2 then
		return a3
	end

	return max(0, a3 - floor((v1 - 0.2) / 0.06) * 2)
end

local function fn11(lg, fx, pixel, footY, footY2, a1, a2, a3, a4, a5)
	local v1 = fn5(footY, pixel)
	local v2 = fn5(footY2, pixel)

	fn3(lg, s3.ink)

	for i = -a2 - 1, a2 + 1 do
		if not a5 or not fn6(fx, v1 + i, v2 + 1, pixel) then
			fn4(lg, v1 + i, v2 + 1, pixel)
		end
	end

	for j = 0, a1 - 1 do
		local v3 = floor(a2 * (1 - j / a1) + 0.5)
		local v4 = a1 > 1 and floor(a3 * j / (a1 - 1) + 0.5) or 0

		for k = -v3, v3 do
			local v5

			if j == a1 - 1 then
				v5 = a4 and s3.core or s3.white
			elseif j == 0 then
				v5 = s3.deep
			elseif k < 0 then
				v5 = a4 and s3.mid2 or s3.light
			elseif k == 0 then
				v5 = a4 and s3.light or s3.core
			else
				v5 = a4 and s3.mid or s3.mid2
			end

			local v6 = v1 + k + v4
			local v7 = v2 - j

			if not a5 or not fn6(fx, v6, v7, pixel) then
				fn3(lg, v5)
				fn4(lg, v6, v7, pixel)
			end
		end
	end
end

local function fn12(lg, fx, pixel, a1, a2, a3)
	local v1 = fn5(fx.x or 0, pixel)
	local v2 = fn5(fx.footY or 0, pixel)
	local v3 = a1 / pixel
	local v4 = max(0.5, a1 * fn7(fx) / pixel)

	if v3 < 1 then
		return
	end

	for i = -math.ceil(v4), math.ceil(v4) do
		for j = -math.ceil(v3), math.ceil(v3) do
			local v5 = i >= 0
			local v6 = v5 and 2 or 1
			local v7 = max(0.01, v3 - v6)
			local v8 = max(0.01, v4 - v6)

			if (j / v3)^2 + (i / v4)^2 <= 1 and (j / v7)^2 + (i / v8)^2 > 1 and (v5 or not fn6(fx, v1 + j, v2 + i, pixel)) then
				fn3(lg, v5 and a2 or a3)
				fn4(lg, v1 + j, v2 + i, pixel)
			end
		end
	end
end

local s5 = {
	{
		tall = 7,
		count = 5,
		share = 0.32
	},
	{
		tall = 6,
		count = 7,
		share = 0.6
	},
	{
		tall = 4,
		count = 9,
		share = 0.9
	}
}

local function fn13(fx)
	if fx.finished or (fx.t or 0) < 0 or (fx.t or 0) > M.duration then
		return nil
	end

	return (fx.t or 0) / s1
end

function M.spikes(fx)
	if fx._spikes then
		return fx._spikes
	end

	local radius = fx.radius or 64
	local v1 = fn7(fx)
	local v2 = fx.x or 0
	local footY = fx.footY or 0
	local list = {}

	for i, item in ipairs(s5) do
		for j = 0, item.count - 1 do
			local v3 = j * s2 / item.count + i * 0.37
			local v4 = radius * item.share * (0.92 + 0.16 * fn2(j * 3 + i, 1))

			list[#list + 1] = {
				x = v2 + cos(v3) * v4,
				y = footY + sin(v3) * v4 * v1,
				at = fn9(fx, v4),
				tall = item.tall,
				lean = cos(v3) * v4 / radius * 3
			}
		end
	end

	for k, item2 in ipairs(fx.hits or {}) do
		local v5 = (item2.x or v2) - v2

		list[#list + 1] = {
			tall = 9,
			hit = true,
			x = item2.x or v2,
			y = item2.footY or footY,
			at = fn9(fx, abs(v5)),
			lean = v5 / radius * 2,
			target = item2.target
		}
	end

	table.sort(list, function(a, b)
		return a.y < b.y
	end)

	for i2, item3 in ipairs(list) do
		item3.d = fn8(fx, item3.y)
		item3.tall = max(2, floor(item3.tall * (0.55 + 0.65 * item3.d) + 0.5))
		item3.w = item3.hit and 2 or item3.d > 0.6 and 2 or 1
	end

	fx._spikes = list

	return list
end

function M.drawGround(fx)
	local v1 = fn13(fx)

	if not v1 then
		return
	end

	local lg = love.graphics
	local pixel = fx.pixel or 2
	local radius = fx.radius or 64
	local v2 = fn7(fx)
	local v3 = fx.x or 0
	local footY = fx.footY or 0

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	if v1 < 0.55 then
		for i = 0, 5 do
			local v4 = i * s2 / 6 + 0.4
			local v5 = radius * 0.26 * min(1, v1 / 0.06)
			local v6 = 4
			local footY2 = v3
			local footY3 = footY

			for j = 1, v6 do
				local v7 = v5 * j / v6
				local v8 = (fn2(i * 5 + j, 3) - 0.5) * 0.5
				local footY4 = v3 + cos(v4 + v8) * v7
				local footY5 = footY + sin(v4 + v8) * v7 * v2
				local v9 = max(abs(fn5(footY4, pixel) - fn5(footY2, pixel)), abs(fn5(footY5, pixel) - fn5(footY3, pixel)))

				for k = 0, v9 do
					local v10 = v9 == 0 and 0 or k / v9
					local v11 = fn5(footY2 + (footY4 - footY2) * v10, pixel)
					local v12 = fn5(footY3 + (footY5 - footY3) * v10, pixel)

					if v12 >= fn5(footY, pixel) or not fn6(fx, v11, v12, pixel) then
						fn3(lg, v1 < 0.3 and j == v6 and s3.light or s3.ink)
						fn4(lg, v11, v12, pixel)
					end
				end

				footY2, footY3 = footY4, footY5
			end
		end
	end

	if v1 < s4 + 0.04 then
		local v13 = fn1(v1 / s4)

		fn12(lg, fx, pixel, 6 + (radius - 6) * v13^0.625, v13 < 0.6 and s3.core or s3.light, s3.mid)
	end

	lg.pop()
end

function M.drawSpike(fx, spike)
	local v1 = fn13(fx)

	if not v1 then
		return
	end

	local lg = love.graphics
	local pixel = fx.pixel or 2
	local v2 = v1 - spike.at
	local v3 = fn10(v1, spike.at, spike.tall)

	if v3 <= 0 and (not (v2 >= 0) or not (v2 < 0.3)) then
		return
	end

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	if v3 > 0 then
		fn11(lg, fx, pixel, spike.x, spike.y, v3, spike.w, spike.lean, spike.d < 0.4, spike.y < (fx.footY or 0))
	end

	if v2 >= 0 and v2 < 0.3 then
		local v4 = (v2 < 0.1 and 2 or v2 < 0.2 and 1 or 0) + (spike.d > 0.6 and 1 or 0)
		local v5 = fn5(spike.x, pixel)
		local v6 = fn5(spike.y, pixel)

		fn3(lg, s3.slateLight)

		for i = 1, v4 do
			local v7 = i > 1 and 1 or 0

			fn4(lg, v5 - spike.w - 1 - i, v6 - v7, pixel)
			fn4(lg, v5 + spike.w + 1 + i, v6 - v7, pixel)
		end
	end

	if spike.hit and v2 >= 0 and v2 < 0.12 then
		local v8 = fn5(spike.y, pixel) - spike.tall - 2
		local v9 = fn5(spike.x, pixel) + floor(spike.lean + 0.5)

		fn3(lg, s3.white)
		fn4(lg, v9, v8, pixel)
		fn3(lg, s3.core)
		fn4(lg, v9 - 1, v8, pixel)
		fn4(lg, v9 + 1, v8, pixel)
		fn4(lg, v9, v8 - 1, pixel)
		fn4(lg, v9, v8 + 1, pixel)
		fn3(lg, s3.light)
		fn4(lg, v9 - 2, v8, pixel)
		fn4(lg, v9 + 2, v8, pixel)
		fn4(lg, v9, v8 - 2, pixel)
	end

	lg.pop()
end

function M.draw(fx)
	if not fn13(fx) then
		return
	end

	M.drawGround(fx)

	for i, spike in ipairs(M.spikes(fx)) do
		M.drawSpike(fx, spike)
	end
end

function M.appendDepthEntries(bf, a1, a2, fn, a3)
	for i, fx in ipairs(bf and bf.vfx or {}) do
		if fx.kind == "ruin_tremor" and fn13(fx) then
			local depthParts = fx._depthParts

			if not depthParts then
				depthParts = {
					{
						opaqueDepthY = -1000000000,
						ground = true,
						ruinTremorPart = true,
						depthY = -1000000000,
						fx = fx,
						drawDepthPart = M.drawPart
					}
				}

				for j, spike in ipairs(M.spikes(fx)) do
					depthParts[#depthParts + 1] = {
						ruinTremorPart = true,
						fx = fx,
						spike = spike,
						x = spike.x,
						drawDepthPart = M.drawPart,
						depthY = spike.y - (a3 or 64) / 2,
						opaqueDepthY = spike.y,
						depthTarget = spike.target
					}
				end

				fx._depthParts = depthParts
			end

			for k, depthPart in ipairs(depthParts) do
				a2 = a2 + 1

				fn(bf, a1, a2, depthPart.depthY, "vfx", depthPart)
			end
		end
	end

	return a2
end

function M.drawPart(self)
	if not self.ground then
		M.drawSpike(self.fx, self.spike)
	else
		M.drawGround(self.fx)
	end
end

return M
