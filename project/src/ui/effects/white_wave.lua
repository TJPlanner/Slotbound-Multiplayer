-- Submodule: src.ui.effects.white_wave

local M = setmetatable({}, {
	__index = function(a1, a2)
		return require("src.game.projectiles").white_wave[a2]
	end
})
local floor = math.floor
local max = math.max
local min = math.min
local sin = math.sin
local cos = math.cos
local s1 = math.pi * 2

local function fn1(a1, a2, a3)
	return {
		min(1, (a1 + 0.25) / 255),
		min(1, (a2 + 0.25) / 255),
		min(1, (a3 + 0.25) / 255)
	}
end

local s2 = {
	white = fn1(255, 255, 255),
	cyan = fn1(161, 223, 252),
	blue = fn1(91, 144, 238),
	navy = fn1(46, 73, 159),
	gold = fn1(253, 226, 103),
	cream = fn1(255, 243, 186),
	royal = fn1(38, 78, 197),
	azure = fn1(59, 89, 196),
	bronze = fn1(189, 135, 71)
}
local s3 = {
	fn1(255, 107, 139),
	fn1(255, 179, 92),
	fn1(255, 230, 107),
	fn1(125, 240, 154),
	fn1(107, 200, 255),
	fn1(181, 140, 255)
}

M.P, M.HUES = s2, s3

local function fn2()
	return require("src.game.projectiles").white_wave
end

local s4 = {
	white = {
		burst = 0.36,
		shards = 7,
		sparkles = 6,
		arm = 3,
		glow = s2.cyan
	},
	grail = {
		burst = 0.42,
		shards = 10,
		arm = 4,
		sparkles = 8,
		glints = 2,
		glow = s2.azure,
		heart = s2.gold,
		gold = s2.gold
	}
}

M.STYLES = s4

local s5 = {}

function M.useSheet(img, a1)
	local img2 = love.graphics.newImage(img)

	img2:setFilter("nearest", "nearest")

	local v1 = img:clone()

	v1:mapPixel(function(a2, a3, a4, a5, a6, a7)
		return 1, 1, 1, a7
	end)

	local img3 = love.graphics.newImage(v1)

	img3:setFilter("nearest", "nearest")

	local v2 = {}
	local imgW, imgH = img:getDimensions()

	for i = 1, floor(imgW / fn2().FW) do
		v2[i] = love.graphics.newQuad((i - 1) * fn2().FW, 0, fn2().FW, fn2().FH, imgW, imgH)
	end

	s5[a1 or fn2().SHEET] = {
		image = img2,
		white = img3,
		quads = v2
	}
end

function M.sheet(a1)
	a1 = a1 or fn2().SHEET

	if s5[a1] == nil and not pcall(function()
		M.useSheet(love.image.newImageData(a1), a1)
	end) then
		s5[a1] = false
	end

	return s5[a1] or nil
end

local s6 = {}

local function fn3(a1, fn)
	if s6[a1] == nil then
		local ok, res = pcall(function()
			local imgData = love.image.newImageData(64, 64)

			imgData:mapPixel(function(a2, a3)
				local v1 = (a2 + 0.5) / 32 - 1
				local v2 = (a3 + 0.5) / 32 - 1

				return 1, 1, 1, max(0, min(1, fn(math.sqrt(v1 * v1 + v2 * v2))))
			end)

			local img = love.graphics.newImage(imgData)

			img:setFilter("linear", "linear")

			return img
		end)

		s6[a1] = ok and res or false
	end

	return s6[a1] or nil
end

local function fn4()
	return fn3("glow", function(a1)
		return math.exp(-a1 * a1 * 3.2) - 0.04
	end)
end

local function fn5()
	return fn3("ring", function(a1)
		return math.exp(-((a1 - 0.8) / 0.08)^2)
	end)
end

local s7

local function fn6()
	if s7 == nil then
		local ok, res = pcall(function()
			local imgData = love.image.newImageData(64, 64)

			imgData:mapPixel(function(a1, a2)
				local v1 = (a1 + 0.5) / 32 - 1
				local v2 = (a2 + 0.5) / 32 - 1
				local dist = math.sqrt(v1 * v1 + v2 * v2)
				local v3 = 0.8 * (1 - max(0, min(1, (dist - 0.6) / 0.32)))
				local v4 = floor(v3 * 6)
				local v5 = v3 * 6 - floor(v3 * 6)
				local v6 = ({
					{
						1,
						v5,
						0
					},
					{
						1 - v5,
						1,
						0
					},
					{
						0,
						1,
						v5
					},
					{
						0,
						1 - v5,
						1
					},
					{
						v5,
						0,
						1
					},
					{
						1,
						0,
						1 - v5
					}
				})[v4 % 6 + 1]
				local v7 = max(0, min(1, (dist - 0.52) / 0.1)) * max(0, min(1, (0.98 - dist) / 0.08))

				return v6[1] * 0.75 + 0.25, v6[2] * 0.75 + 0.25, v6[3] * 0.75 + 0.25, v7
			end)

			local img = love.graphics.newImage(imgData)

			img:setFilter("linear", "linear")

			return img
		end)

		s7 = ok and res or false
	end

	return s7 or nil
end

local function fn7(a1, a2)
	local sinA = sin(a1 * 0.0131 + a2 * 12.9898) * 43758.5453

	return sinA - floor(sinA)
end

local function fn8(a1)
	a1 = max(0, min(1, a1))

	return 1 - (1 - a1)^3
end

local function fn9(a1)
	local v1, v2 = fn2().snap(a1.x or 0, a1.y or 0)
	local v3 = a1.state == "fly" and 1 or a1.frame
	local v4 = a1.state == "fade" and (a1.t or 0) - (a1.endT or 0) or 0

	return v3, v1, v2, min(1, v4 / (3 * fn2().FADE_FRAME)), (a1.t or 0) - (a1.hitT or a1.endT or 0)
end

local function fn10(lg, a1, a2, a3, a4, a5, a6, a7, a8)
	if not a4 or a8 <= 0 then
		return
	end

	local pixel = a3.pixel or 2

	lg.setColor(a7[1], a7[2], a7[3], a8)
	lg.draw(a2, a1.quads[a4], a5, a6, 0, pixel * (a3.face or 1), pixel, fn2().FW / 2, fn2().FH / 2)
end

local function fn11(a1, a2)
	local pixel = a1.pixel or 2

	return floor(-(a1.dirX or 1) * a2 + 0.5) * pixel, floor(-(a1.dirY or 0) * a2 + 0.5) * pixel
end

local function fn12(lg, a1, a2, pixel, a3, a4)
	lg.setColor(a3[1], a3[2], a3[3], a4 or 1)
	lg.rectangle("fill", a1, a2, pixel, pixel)
end

local s8 = {}

local function fn13(a1)
	a1 = a1 or fn2().SHEET

	if s8[a1] then
		return s8[a1]
	end

	local v1 = fn2().cells(a1)

	if not v1 then
		return {}
	end

	local v2 = {}

	for i, item in ipairs(v1[1]) do
		if not v2[item[2]] or item[1] > v2[item[2]][1] then
			v2[item[2]] = item
		end
	end

	local list = {}

	for j = 0, fn2().FH - 1 do
		if v2[j] then
			list[#list + 1] = v2[j]
		end
	end

	s8[a1] = list

	return list
end

local function fn14(lg, a1, a2, a3, a4, a5, a6, a7)
	local v1 = fn4()

	if not v1 or a5 <= 0 then
		return
	end

	local pixel = a1.pixel or 2

	lg.setBlendMode("add", "alphamultiply")
	lg.setColor(a4[1], a4[2], a4[3], a5)
	lg.draw(v1, a2 + (a1.face or 1) * 2 * pixel, a3, 0, (a6 or 26) * pixel / 64, (a7 or 30) * pixel / 64, 32, 32)
	lg.setBlendMode("alpha", "alphamultiply")
end

local s9 = {
	{
		1,
		0
	},
	{
		-1,
		0
	},
	{
		0,
		1
	},
	{
		0,
		-1
	}
}
local s10 = {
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
}

local function fn15(lg, a1, a2, pixel, a3, a4, a5)
	local v1 = max(8, floor(a3 * 3))

	for i = 1, v1 do
		local v2 = (i - 1) / v1 * s1

		fn12(lg, a1 + floor(cos(v2) * a3 + 0.5) * pixel, a2 + floor(sin(v2) * a3 * 0.8 + 0.5) * pixel, pixel, a4, a5)
	end
end

local function fn16(a1, a2)
	if a1.finished or not a1.x then
		return
	end

	local v1 = M.sheet(a1.sheet)

	if not v1 then
		return
	end

	local lg = love.graphics
	local v2, v3, v4, v5, v6 = fn9(a1)
	local pixel = a1.pixel or 2
	local elapsed = a1.t or 0

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	if v2 then
		local v7 = 1 - v5

		fn14(lg, a1, v3, v4, a2.glow, 0.3 * v7)

		if a2.heart then
			fn14(lg, a1, v3, v4, a2.heart, 0.16 * v7, 16, 20)
		end

		local v8 = floor(elapsed / 0.06)

		if a2.gold then
			local v9, v10 = fn11(a1, 2)

			fn10(lg, v1, v1.white, a1, v2, v3 + v9, v4 + v10, a2.gold, 0.8 * v7)
		end

		local v11, v12 = fn11(a1, 1)

		fn10(lg, v1, v1.white, a1, v2, v3 + v11, v4 + v12, s3[v8 % 6 + 1], 0.85 * v7)
		fn10(lg, v1, v1.image, a1, v2, v3, v4, s2.white, 1)

		if v2 == 1 then
			local v13 = fn13(a1.sheet)
			local count = #v13

			for i = 1, count > 0 and (a2.glints or 1) or 0 do
				local v14 = floor(elapsed / 0.025) % count
				local v15 = v13[(i == 1 and v14 or count - 1 - v14) + 1]
				local v16, v17 = fn2().cellRect(a1, v3, v4, v15)

				fn12(lg, v16, v17, pixel, s2.white)

				for j, item in ipairs(s9) do
					fn12(lg, v16 + item[1] * pixel, v17 + item[2] * pixel, pixel, a2.gold and s2.gold or s2.cream, 0.75)
				end
			end
		end
	end

	if a1.victim and a1.hitX and v6 < a2.burst then
		local v18 = v6 / a2.burst
		local v19, v20 = fn2().snap(a1.hitX, a1.hitY)
		local v21, v22 = v19 - pixel * 0.5, v20 - pixel * 0.5

		if a2.gold then
			fn15(lg, v21, v22, pixel, 3 + 5 * fn8(v18), a2.gold, 1 - v18)
		end

		local v23 = a2.arm - floor(v6 / 0.08)

		if v23 >= 1 then
			fn12(lg, v21, v22, pixel, s2.white)

			for k, item2 in ipairs(s9) do
				for i2 = 1, v23 do
					fn12(lg, v21 + item2[1] * i2 * pixel, v22 + item2[2] * i2 * pixel, pixel, i2 == 1 and s2.white or a2.gold and s2.azure or s2.cyan)
				end
			end

			if a2.gold then
				for i3, item3 in ipairs(s10) do
					for i4 = 1, v23 - 2 do
						fn12(lg, v21 + item3[1] * i4 * pixel, v22 + item3[2] * i4 * pixel, pixel, a2.gold)
					end
				end
			end
		end

		local sparkles = a2.sparkles

		for i5 = 1, sparkles do
			local v24 = (i5 - 1) / sparkles * s1 + fn7(7, i5) * 0.6 - 0.3
			local v25 = (3 + (a2.gold and 8 or 6) * fn8(v18)) * pixel
			local v26 = v21 + floor(cos(v24) * v25 / pixel + 0.5) * pixel
			local v27 = v22 + floor(sin(v24) * v25 / pixel * 0.8 + 0.5) * pixel
			local v28 = 1 - v18 * v18
			local v29 = s3[(i5 - 1) % 6 + 1]

			fn12(lg, v26, v27, pixel, v29, v28)

			if v18 < 0.45 then
				for i6, item4 in ipairs(s9) do
					fn12(lg, v26 + item4[1] * pixel, v27 + item4[2] * pixel, pixel, v29, v28 * 0.6)
				end

				fn12(lg, v26, v27, pixel, s2.white, v28)
			end
		end
	end

	lg.pop()
end

function M.drawPrismEdge(a1)
	return fn16(a1, s4.white)
end

function M.drawGrailEdge(a1)
	return fn16(a1, s4.grail)
end

local function fn17(a1, a2)
	if a1.finished or not a1.x then
		return
	end

	local v1 = M.sheet(a1.sheet)

	if not v1 then
		return
	end

	local lg = love.graphics
	local v2, v3, v4, v5, v6 = fn9(a1)
	local pixel = a1.pixel or 2
	local elapsed = a1.t or 0

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	if v2 then
		local v7 = 1 - v5
		local v8 = elapsed * 2.2
		local v9 = s3[floor(v8) % 6 + 1]
		local v10 = s3[(floor(v8) + 1) % 6 + 1]
		local v11 = v8 - floor(v8)
		local v12 = {
			v9[1] + (v10[1] - v9[1]) * v11,
			v9[2] + (v10[2] - v9[2]) * v11,
			v9[3] + (v10[3] - v9[3]) * v11
		}

		fn14(lg, a1, v3, v4, v12, 0.45 * v7, 28, 32)
		fn14(lg, a1, v3, v4, a2.heart or s2.white, 0.3 * v7, 16, 22)
		fn10(lg, v1, v1.image, a1, v2, v3, v4, s2.white, 1)
		lg.setBlendMode("add", "alphamultiply")
		fn10(lg, v1, v1.white, a1, v2, v3, v4, v12, 0.15 * v7)
		lg.setBlendMode("alpha", "alphamultiply")
	end

	if a1.victim and a1.hitX and v6 < a2.burst + 0.04 then
		local v13 = v6 / (a2.burst + 0.04)
		local v14, v15 = fn2().snap(a1.hitX, a1.hitY)
		local v16 = fn6()
		local v17 = fn4()
		local v18 = fn5()

		if v17 and v13 < 0.4 then
			lg.setBlendMode("add", "alphamultiply")
			lg.setColor(1, 1, 1, 0.6 * (1 - v13 / 0.4))
			lg.draw(v17, v14, v15, 0, 12 * pixel / 64, 12 * pixel / 64, 32, 32)
			lg.setBlendMode("alpha", "alphamultiply")
		end

		local v19 = ((a2.gold and 5 or 4) + (a2.gold and 5 or 4) * fn8(v13)) * pixel

		if v16 then
			lg.setColor(1, 1, 1, 0.85 * (1 - v13 * v13))
			lg.draw(v16, v14, v15, 0, v19 * 2 / 64, v19 * 2 * 0.8 / 64, 32, 32)
		end

		if v18 and a2.gold then
			local v20 = v19 * 1.3

			lg.setColor(a2.gold[1], a2.gold[2], a2.gold[3], 0.75 * (1 - v13))
			lg.draw(v18, v14, v15, 0, v20 * 2 / 64, v20 * 2 * 0.8 / 64, 32, 32)
		end
	end

	lg.pop()
end

function M.drawPrismHalo(a1)
	return fn17(a1, s4.white)
end

function M.drawGrailHalo(a1)
	return fn17(a1, s4.grail)
end

local function fn18(a1, a2)
	if a1.finished or not a1.x then
		return
	end

	local v1 = M.sheet(a1.sheet)

	if not v1 then
		return
	end

	local lg = love.graphics
	local v2, v3, v4, v5, v6 = fn9(a1)
	local pixel = a1.pixel or 2
	local elapsed = a1.t or 0

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	if v2 then
		local v7 = 1 - v5

		fn14(lg, a1, v3, v4, a2.glow, 0.2 * v7)

		if a2.gold then
			for i, item in ipairs(s10) do
				fn10(lg, v1, v1.white, a1, v2, v3 + item[1] * pixel, v4 + item[2] * pixel, a2.gold, 0.85 * v7)
			end
		end

		local v8 = s3[floor(elapsed / 0.07) % 6 + 1]

		for j, item2 in ipairs(s9) do
			fn10(lg, v1, v1.white, a1, v2, v3 + item2[1] * pixel, v4 + item2[2] * pixel, v8, 0.9 * v7)
		end

		fn10(lg, v1, v1.image, a1, v2, v3, v4, s2.white, 1)
	end

	if a1.victim and a1.hitX and v6 < 0.5 then
		local v9, v10 = fn2().snap(a1.hitX, a1.hitY)

		if v6 < 0.06 then
			fn12(lg, v9 - pixel * 0.5, v10 - pixel * 0.5, pixel, s2.white)

			for k, item3 in ipairs(s9) do
				fn12(lg, v9 - pixel * 0.5 + item3[1] * pixel, v10 - pixel * 0.5 + item3[2] * pixel, pixel, s2.white)
			end
		end

		local face = a1.face or 1

		for i2 = 1, a2.shards do
			local v11 = -math.pi * (0.15 + 0.7 * fn7(11, i2))
			local v12 = 40 + 50 * fn7(13, i2)
			local cosA = cos(v11) * v12 * (fn7(17, i2) < 0.7 and face or -face)
			local sinA = sin(v11) * v12
			local v13 = v9 + cosA * v6
			local v14 = v10 + sinA * v6 + 170 * v6 * v6
			local v15, v16 = floor(v13 / pixel + 0.5) * pixel, floor(v14 / pixel + 0.5) * pixel
			local v17 = 0.32 + 0.16 * fn7(19, i2)

			if v6 < v17 then
				local v18 = a2.gold and i2 % 3 == 0 and a2.gold or s3[(i2 - 1) % 6 + 1]

				fn12(lg, v15, v16, pixel, v18)

				if v6 < v17 * 0.55 then
					fn12(lg, v15, v16 - pixel, pixel, s2.white)
					fn12(lg, v15, v16 + pixel, pixel, v18)
					fn12(lg, v15 + pixel, v16, pixel, v18, 0.7)
				end
			end
		end
	end

	lg.pop()
end

function M.drawCrystalShatter(a1)
	return fn18(a1, s4.white)
end

function M.drawGrailShatter(a1)
	return fn18(a1, s4.grail)
end

function M.draw(self)
	if self.style == "grail" then
		return M.drawGrailEdge(self)
	end

	return M.drawPrismEdge(self)
end

return M
