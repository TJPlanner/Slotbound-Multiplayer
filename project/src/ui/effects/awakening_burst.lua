-- Submodule: src.ui.effects.awakening_burst

local M = {}

M.duration = 2.6
M.holdNext = 1.5

local s1 = 0.68

M.crest = s1

local s2 = 0.7
local s3 = 0.36
local s4 = 1.6
local s5 = "_uiAwakenBurst"
local proxy = setmetatable({}, {
	__mode = "k"
})
local s6 = {
	0.1,
	0.42,
	0.48
}
local s7 = {
	0.2,
	0.69,
	0.68
}
local s8 = {
	0.4,
	0.92,
	0.84
}
local s9 = {
	0.86,
	1,
	0.96
}
local s10 = math.pi * 2
local s11 = {}

local function clamp01(val)
	return math.max(0, math.min(1, val))
end

local function fn1(a1, a2)
	local sinA = math.sin(a1 * 0.0131 + a2 * 12.9898) * 43758.5453

	return sinA - math.floor(sinA)
end

local function fn2(lg, starCX, starCY, px, a1, a2)
	if a2 <= 0 then
		return
	end

	lg.setColor(a1[1], a1[2], a1[3], a2)
	lg.rectangle("fill", starCX, starCY, px, px)
end

local function fn3(getUnitAssetForAlly)
	if not getUnitAssetForAlly then
		return nil
	end

	if getUnitAssetForAlly._awakenBurstTop ~= nil then
		return getUnitAssetForAlly._awakenBurstTop or nil
	end

	local idle = getUnitAssetForAlly.quads and getUnitAssetForAlly.quads.idle and getUnitAssetForAlly.quads.idle[1]
	local v1 = false

	if idle and getUnitAssetForAlly.imageData then
		local qx, qy, qw, qh = idle:getViewport()

		for i = 0, qh - 1 do
			for j = 0, qw - 1 do
				local pxR, pxG, pxB, pxA = getUnitAssetForAlly.imageData:getPixel(qx + j, qy + i)

				if pxA > 0 then
					v1 = i

					break
				end
			end

			if v1 then
				break
			end
		end
	end

	getUnitAssetForAlly._awakenBurstTop = v1

	return v1 or nil
end

local function fn4(a1, a2)
	local v1 = a1 * 64 + a2
	local v2 = s11[v1]

	if v2 then
		return v2
	end

	local v3 = {
		rowMax = 0,
		colMax = 0,
		rowMin = a2,
		colMin = a1
	}
	local v4 = (a1 - 1) * 0.5
	local v5 = (a2 - 1) * 0.62
	local v6 = math.max(1, (a1 - 2) * 0.5)
	local v7 = math.max(1, (a2 - 2) * 0.5)

	for i = 0, a2 - 2 do
		for j = 0, a1 - 1 do
			if ((j - v4) / v6)^2 + ((i - v5) / v7)^2 <= 1 then
				v3.rowMin, v3.rowMax = math.min(v3.rowMin, i), math.max(v3.rowMax, i)
				v3.colMin, v3.colMax = math.min(v3.colMin, j), math.max(v3.colMax, j)
			end
		end
	end

	s11[v1] = v3

	return v3
end

local function fn5(lg, a1, a2, px, a3, a4)
	lg.setColor(a3[1], a3[2], a3[3], a4)

	for i, item in ipairs(require("src.ui.widgets").awakening_star.mask) do
		for j, item2 in ipairs(item) do
			if item2 == 1 then
				lg.rectangle("fill", a1 + (j - 1) * px, a2 + (i - 1) * px, px, px)
			end
		end
	end
end

local function fn6(lg, starCX, starCY, px, a1, a2)
	fn2(lg, starCX, starCY, px, a1 > 0 and s9 or s8, a2)

	for i = 1, a1 do
		local v1 = i >= 2 and i == a1 and s7 or s8

		fn2(lg, starCX + i * px, starCY, px, v1, a2)
		fn2(lg, starCX - i * px, starCY, px, v1, a2)
		fn2(lg, starCX, starCY + i * px, px, v1, a2)
		fn2(lg, starCX, starCY - i * px, px, v1, a2)
	end
end

function M.start(self, a1)
	if not self then
		return
	end

	local roll = love and love.math and love.math.random or math.random

	self[s5] = {
		t = 0,
		stage = math.max(1, math.min(5, tonumber(a1) or 1)),
		seed = roll(1, 1000000)
	}
	proxy[self] = true
	self.absorbFlash = nil
	self.absorbSweep = {
		alpha = 1.15,
		band = 0.36,
		t = 0,
		dur = s2,
		color = {
			0.28,
			0.95,
			0.82
		}
	}
end

function M.update(dt)
	dt = math.max(0, math.min(0.1, tonumber(dt) or 0))

	for i in pairs(proxy) do
		local v1 = i[s5]

		if v1 then
			v1.t = v1.t + dt
		end

		if not v1 or v1.t >= M.duration then
			i[s5] = nil
			proxy[i] = nil
		end
	end
end

function M.playing(a1)
	return a1 ~= nil and a1[s5] ~= nil
end

function M.busy()
	for i in pairs(proxy) do
		local v1 = i[s5]

		if v1 and v1.t < M.holdNext then
			return true
		end
	end

	return false
end

local function fn7(a1, a2, a3)
	local allySize32 = tonumber(a1 and a1.ui and a1.ui.battle and a1.ui.battle.allySize32) or 0
	local v1 = allySize32 > 0 and math.max(32, math.floor(allySize32 / 32) * 32) or 64
	local v2 = math.max(1, math.floor(v1 / 32 + 0.5))

	if a3.height == nil then
		local getUnitAssetForAlly = a1 and a1.getUnitAssetForAlly and a1:getUnitAssetForAlly(a2)
		local v3 = fn3(getUnitAssetForAlly)

		a3.height = v3 and (getUnitAssetForAlly.frameH or 32) - v3 or false
	end

	local v4 = (a2.lift and a2.lift.offset and math.floor(a2.lift.offset + 0.5) or 0) + (a2._watchtowerSeatLift or 0)
	local v5 = math.floor((a2.x or 0) - v1 / 2)
	local v6 = math.floor((a2.y or 0) - v1 / 2) - v4
	local v7 = a3.height and v6 + v1 - a3.height * v2 or v6 + 8 * v2
	local v8 = math.floor(v5 + v1 * 0.5 + 0.5)
	local v9 = v8 - math.floor(3.5 * v2 + 0.5)
	local v10 = math.floor(v7 - 9 * v2 + 0.5)

	return {
		px = v2,
		sx = v5,
		sy = v6,
		cx = v8,
		starX = v9,
		starY = v10,
		starCX = v9 + 3 * v2,
		starCY = v10 + 3 * v2
	}
end

local function fn8(lg, a1, a2, a3)
	local v1 = a1.t
	local v2 = clamp01((v1 - 0.04) / (s1 - 0.04))^1.25
	local v3 = math.max(clamp01(v2 - 0.45), clamp01((v1 - s1) / 0.18))
	local ground = a1.ground

	if v2 <= v3 or not ground then
		return
	end

	local px = a2.px
	local sx = a2.sx
	local sy = a2.sy
	local v4 = ground.r
	local v5 = px

	for i = 0, 1 do
		local v6 = i * math.pi + fn1(a1.seed, 3) * s10
		local v7
		local v8

		for j = 0, 96 do
			local v9 = v3 + (v2 - v3) * j / 96
			local v10 = v6 + v9 * s4 * s10 + v1 * 2
			local v11 = v4 + (v5 - v4) * v9^2.5
			local sinA = math.sin(v10)
			local cx = math.floor((a2.cx + math.cos(v10) * v11 - sx) / px + 0.5)
			local v12 = math.floor((ground.y + (a2.starCY - ground.y) * v9 + sinA * v11 * 0.35 - sy) / px + 0.5)

			if (cx ~= v7 or v12 ~= v8) and sinA > 0 == a3 then
				local v13 = (v2 - v9) / (v2 - v3)
				local v14

				if a3 then
					v14 = v13 < 0.06 and s9 or v13 < 0.4 and s8 or s7
				else
					v14 = v13 < 0.4 and s7 or s6
				end

				lg.setColor(v14[1], v14[2], v14[3], 1)
				lg.rectangle("fill", sx + cx * px, sy + v12 * px, px, a3 and px * 2 or px)
			end

			v7, v8 = cx, v12
		end
	end
end

function M.drawGround(a1, a2, a3, a4, a5, a6, a7)
	require("src.ui.effects").overlord_aura.drawGround(a1, a2, a3, a4, a5, a6, a7)

	local v1 = a2 and a2[s5]

	if not v1 then
		return
	end

	a4 = a4 - (tonumber(a2._watchtowerSeatLift) or 0)

	local v2 = math.max(0.5, tonumber(a5) or 2)
	local v3 = math.max(3, math.floor(tonumber(a6) or 13))
	local v4 = math.max(3, math.floor(tonumber(a7) or 7))
	local v5 = fn4(v3, v4)

	v1.ground = {
		y = math.floor(a4 + 0.5) - v4 * v2 + ((v5.rowMin + v5.rowMax) * 0.5 + 0.5) * v2,
		r = ((v5.colMax - v5.colMin) * 0.5 + 3) * v2
	}

	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")
	fn8(lg, v1, fn7(a1, a2, v1), false)
	lg.pop()
end

local s12 = {
	{
		-6,
		-2
	},
	{
		6,
		1
	},
	{
		1,
		-7
	},
	{
		-5,
		4
	},
	{
		5,
		-5
	}
}

function M.drawRoster(a1, a2)
	local v1 = a2 and a2[s5]

	if not v1 then
		return
	end

	local v2 = v1.t
	local v3 = fn7(a1, a2, v1)
	local px = v3.px
	local starCX = v3.starCX
	local starCY = v3.starCY
	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")
	fn8(lg, v1, v3, true)

	local v4 = v2 - s1

	if v4 >= 0 then
		local v5 = v2 > M.duration - s3
		local v6 = v5 and math.floor(v2 / 0.05) % 2 == 1

		if v4 < 0.22 then
			fn6(lg, starCX, starCY, px, math.floor(5 * math.sin(v4 / 0.22 * math.pi) + 0.5), 1)
		end

		local total = 0

		if v4 >= 0.12 then
			total = math.min(2, math.floor((v4 - 0.12) / 0.14))

			if v4 >= 0.4 then
				total = total + math.floor((v4 - 0.4) / 0.45) % 2
			end

			total = total * px
		end

		if not v6 then
			if v4 < 0.06 then
				local px2 = px * 2

				fn5(lg, v3.cx - math.floor(3.5 * px2 + 0.5), starCY - 3 * px2, px2, s9, 1)
			elseif v4 < 0.12 then
				fn5(lg, v3.starX, v3.starY, px, s9, 1)
			else
				require("src.ui.widgets").awakening_star.draw(v3.starX, v3.starY - total, px, true, true, 1, v2)
			end
		end

		if not v5 then
			for i = 1, 2 + math.ceil(v1.stage / 2) do
				local v7 = v4 - 0.14 - (i - 1) * 0.21

				if v7 >= 0 then
					local v8 = math.floor(v7 % 0.95 / 0.06)

					if v8 <= 4 then
						local v9 = s12[i]

						fn6(lg, starCX + v9[1] * px, starCY + v9[2] * px - total, px, v8 == 2 and 2 or v8 % 4 == 0 and 0 or 1, 1)
					end
				end
			end
		end
	end

	lg.pop()
end

return M
