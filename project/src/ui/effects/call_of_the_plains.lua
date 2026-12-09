-- Submodule: src.ui.effects.call_of_the_plains

local M = {}
local s1 = {
	[2] = {
		{
			163,
			103,
			70
		},
		{
			111,
			62,
			43
		},
		{
			68,
			39,
			30
		}
	},
	[3] = {
		{
			114,
			88,
			67
		},
		{
			74,
			49,
			34
		},
		{
			45,
			29,
			21
		}
	},
	[4] = {
		{
			196,
			198,
			190
		},
		{
			133,
			137,
			132
		},
		{
			73,
			77,
			70
		}
	}
}

function M.horseImage(self, a1)
	a1 = a1 == true and 2 or tonumber(a1) or 1

	local v1 = s1[a1]

	if not v1 or not self.imageData then
		return self.image
	end

	self._horseCoatImages = self._horseCoatImages or {}

	if self._horseCoatImages[a1] then
		return self._horseCoatImages[a1]
	end

	local v2 = {
		[14070669] = v1[1],
		[10450013] = v1[2],
		[6176810] = v1[3]
	}
	local v3 = self.imageData:clone()

	v3:mapPixel(function(a2, a3, a4, a5, a6, a7)
		local v4 = math.floor(a4 * 255 + 0.5) * 65536 + math.floor(a5 * 255 + 0.5) * 256 + math.floor(a6 * 255 + 0.5)
		local v5 = v2[v4]

		if v5 and a7 > 0 then
			return v5[1] / 255, v5[2] / 255, v5[3] / 255, a7
		end

		return a4, a5, a6, a7
	end)

	local img = love.graphics.newImage(v3)

	img:setFilter("nearest", "nearest")
	v3:release()

	self._horseCoatImages[a1] = img

	return img
end

function M.marker(self, a1)
	if not self or not self.imageData then
		return
	end

	local v1 = a1 and "_stampedeCallMarker" or "_plainsCallMarker"

	if self[v1] ~= nil then
		return self[v1] or nil
	end

	local skill = self.quads and self.quads.skill and self.quads.skill[2]

	if not skill then
		return
	end

	local qx, qy, qw, qh = skill:getViewport()
	local v2 = 0
	local v3 = 0
	local v4 = 0

	for i = 0, qh - 1 do
		for j = 0, qw - 1 do
			local pxR, pxG, pxB, pxA = self.imageData:getPixel(qx + j, qy + i)

			if pxA > 0 and math.floor(pxR * 255 + 0.5) == (a1 and 249 or 252) and math.floor(pxG * 255 + 0.5) == (a1 and 248 or 251) and math.floor(pxB * 255 + 0.5) == (a1 and 248 or 251) then
				v2, v3, v4 = v2 + j + 0.5, v3 + i + 0.5, v4 + 1
			end
		end
	end

	self[v1] = v4 > 0 and {
		x = v2 / v4,
		y = v3 / v4
	} or false

	return self[v1] or nil
end

function M.effectPoint(unit, a1, a2, a3, a4, a5, a6, a7, a8)
	local v1 = unit.skill and unit.skill._skillDataId == "wild_stampede"
	local v2 = M.marker(a1, v1)

	if not v2 then
		if v1 then
			return nil
		end

		return a2, a3 - 8 * math.abs(a5 or 1)
	end

	local v3 = (v2.x - (a7 or 0)) * (a5 or 1)
	local v4 = (v2.y - (a8 or 0)) * (a6 or 1)
	local cosA = math.cos(a4 or 0)
	local sinA = math.sin(a4 or 0)

	return a2 + v3 * cosA - v4 * sinA, a3 + v3 * sinA + v4 * cosA
end

local s2

local function fn1()
	if s2 then
		return s2
	end

	if not love.graphics or not love.image or not love.graphics.newImage then
		return nil
	end

	local ok, res = pcall(function()
		local v1 = 64
		local imgData = love.image.newImageData(v1, v1)

		for i = 0, v1 - 1 do
			local v2 = (i + 0.5) / v1 * 2 - 1

			for j = 0, v1 - 1 do
				local v3 = (j + 0.5) / v1 * 2 - 1
				local dist = math.sqrt(v3 * v3 + v2 * v2)
				local v4 = dist < 1 and math.exp(-(dist / 0.42)^2) or 0

				imgData:setPixel(j, i, 1, 1, 1, v4)
			end
		end

		return love.graphics.newImage(imgData)
	end)

	if ok and res then
		s2 = res

		return s2
	end

	return nil
end

local s3

local function fn2()
	if s3 then
		return s3
	end

	if not love.graphics or not love.image or not love.graphics.newImage then
		return nil
	end

	local ok, res = pcall(function()
		local v1 = 64
		local imgData = love.image.newImageData(v1, v1)

		for i = 0, v1 - 1 do
			local v2 = (i + 0.5) / v1 * 2 - 1

			for j = 0, v1 - 1 do
				local v3 = (j + 0.5) / v1 * 2 - 1
				local dist = math.sqrt(v3 * v3 + v2 * v2)
				local v4 = math.abs(dist - 0.7)
				local v5 = v4 < 0.26 and math.exp(-(v4 / 0.09)^2) or 0

				imgData:setPixel(j, i, 1, 1, 1, v5)
			end
		end

		return love.graphics.newImage(imgData)
	end)

	if ok and res then
		s3 = res

		return s3
	end

	return nil
end

local function fn3(lg, ...)
	if lg.line then
		lg.line(...)
	end
end

local function fn4(lg, a1, px, py, a2, a3, a4, a5, a6)
	if lg.draw and a1 then
		lg.draw(a1, px, py, a2, a3, a4, a5, a6)
	end
end

local function fn5(lg, a1, ...)
	if lg.polygon then
		lg.polygon(a1, ...)
	end
end

local s4 = {
	{
		size = 2.5,
		delay = 0.02,
		swaySpeed = 13,
		maxDist = 15,
		swayAmp = 2.2,
		angle = 0.3,
		kind = 1,
		life = 0.52
	},
	{
		size = 2.1,
		delay = 0.05,
		swaySpeed = 16,
		maxDist = 16.5,
		swayAmp = 1.8,
		angle = 1.1,
		kind = 2,
		life = 0.48
	},
	{
		size = 2.3,
		delay = 0.09,
		swaySpeed = 12,
		maxDist = 13.5,
		swayAmp = 2,
		angle = 1.9,
		kind = 3,
		life = 0.5
	},
	{
		size = 2.6,
		delay = 0.03,
		swaySpeed = 15,
		maxDist = 15.5,
		swayAmp = 2.4,
		angle = 2.7,
		kind = 1,
		life = 0.54
	},
	{
		size = 2,
		delay = 0.07,
		swaySpeed = 17,
		maxDist = 14,
		swayAmp = 1.9,
		angle = 3.5,
		kind = 2,
		life = 0.47
	},
	{
		size = 2.4,
		delay = 0.04,
		swaySpeed = 14,
		maxDist = 16,
		swayAmp = 2.1,
		angle = 4.3,
		kind = 3,
		life = 0.51
	},
	{
		size = 2.2,
		delay = 0.1,
		swaySpeed = 15,
		maxDist = 14.5,
		swayAmp = 2,
		angle = 5.1,
		kind = 1,
		life = 0.49
	},
	{
		size = 2.5,
		delay = 0.06,
		swaySpeed = 16,
		maxDist = 17,
		swayAmp = 2.3,
		angle = 5.9,
		kind = 2,
		life = 0.52
	}
}
local s5 = {
	{
		size = 2.5,
		delay = 0.02,
		swaySpeed = 13,
		maxDist = 15,
		swayAmp = 2.2,
		angle = 0.3,
		kind = 1,
		life = 0.52
	},
	{
		size = 2,
		delay = 0.08,
		swaySpeed = 15,
		maxDist = 14,
		swayAmp = 1.9,
		angle = 0.7,
		kind = 2,
		life = 0.46
	},
	{
		size = 2.1,
		delay = 0.05,
		swaySpeed = 16,
		maxDist = 16.5,
		swayAmp = 1.8,
		angle = 1.1,
		kind = 2,
		life = 0.48
	},
	{
		size = 2.3,
		delay = 0.09,
		swaySpeed = 12,
		maxDist = 13.5,
		swayAmp = 2,
		angle = 1.9,
		kind = 3,
		life = 0.5
	},
	{
		size = 2.6,
		delay = 0.03,
		swaySpeed = 15,
		maxDist = 15.5,
		swayAmp = 2.4,
		angle = 2.7,
		kind = 1,
		life = 0.54
	},
	{
		size = 2,
		delay = 0.07,
		swaySpeed = 17,
		maxDist = 14,
		swayAmp = 1.9,
		angle = 3.5,
		kind = 2,
		life = 0.47
	},
	{
		size = 2.2,
		delay = 0.04,
		swaySpeed = 13,
		maxDist = 15,
		swayAmp = 2,
		angle = 3.9,
		kind = 1,
		life = 0.5
	},
	{
		size = 2.4,
		delay = 0.04,
		swaySpeed = 14,
		maxDist = 16,
		swayAmp = 2.1,
		angle = 4.3,
		kind = 3,
		life = 0.51
	},
	{
		size = 2.2,
		delay = 0.1,
		swaySpeed = 15,
		maxDist = 14.5,
		swayAmp = 2,
		angle = 5.1,
		kind = 1,
		life = 0.49
	},
	{
		size = 2.5,
		delay = 0.06,
		swaySpeed = 16,
		maxDist = 17,
		swayAmp = 2.3,
		angle = 5.9,
		kind = 2,
		life = 0.52
	}
}

local function fn6(lg, px, py, a1, callAge, a2, a3, a4)
	if callAge >= 0 and callAge < 0.45 then
		local v1 = callAge / 0.45
		local sinA = math.sin(v1 * math.pi) * (1 - v1)^0.45
		local v2 = (2 + (1 - (1 - v1)^2) * 11.5) * a1 / 22.4

		lg.setColor(1, 0.94, 0.72, sinA * 0.58)
		fn4(lg, a4, px, py, 0, v2, v2, 32, 32)
	end

	if callAge >= 0.06 and callAge < 0.54 then
		local v3 = (callAge - 0.06) / 0.48
		local sinA2 = math.sin(v3 * math.pi) * (1 - v3)^0.5
		local v4 = (3 + (1 - (1 - v3)^2) * 15) * a1 / 22.4

		lg.setColor(0.37254901960784315, 0.9411764705882353, 0.6666666666666666, sinA2 * 0.52)
		fn4(lg, a4, px, py, 0, v4, v4, 32, 32)
	end

	if callAge >= 0.1 and callAge < 0.58 then
		local v5 = (callAge - 0.1) / 0.48
		local sinA3 = math.sin(v5 * math.pi) * (1 - v5)^0.45
		local v6 = (3.5 + (1 - (1 - v5)^2) * 16.5) * a1 / 22.4

		lg.setColor(0.6274509803921569, 1, 0.803921568627451, sinA3 * 0.38)
		fn4(lg, a4, px, py, 0, v6, v6, 32, 32)
	end

	for i = 0, 1 do
		local v7 = callAge - i * 0.11
		local v8 = 0.48

		if v7 >= 0 and v7 < v8 then
			local v9 = v7 / v8
			local sinA4 = math.sin(v9 * math.pi) * (1 - v9 * 0.25)
			local v10 = v9 * 2.8 + i * 1.05
			local v11 = (2.5 + (1 - (1 - v9)^1.8) * 14) * a1

			for j = 1, 4 do
				local v12 = v10 + (j - 1) * (math.pi * 0.5)
				local v13 = 0.96
				local v14 = 6
				local list = {}

				for k = 0, v14 do
					local v15 = k / v14
					local v16 = v12 + (v15 - 0.5) * v13
					local v17 = v11 + (v15 - 0.5) * 3.5 * a1

					list[#list + 1] = px + math.cos(v16) * v17
					list[#list + 1] = py + math.sin(v16) * v17
				end

				lg.setLineWidth((1.5 - v9 * 0.45) * a1)

				if j == 1 then
					lg.setColor(1, 0.96, 0.82, sinA4 * 0.85)
				elseif j == 2 then
					lg.setColor(0.47058823529411764, 0.9607843137254902, 0.7254901960784313, sinA4 * 0.78)
				elseif j == 3 then
					lg.setColor(1, 0.88, 0.55, sinA4 * 0.72)
				else
					lg.setColor(0.6274509803921569, 1, 0.8431372549019608, sinA4 * 0.75)
				end

				if #list >= 4 then
					fn3(lg, unpack(list))
				end
			end
		end
	end

	for i2, item in ipairs(s5) do
		local v18 = callAge - item.delay

		if v18 >= 0 and v18 < item.life then
			local v19 = v18 / item.life
			local sinA5 = math.sin(v19 * math.pi) * (1 - v19 * 0.25)
			local v20 = (1 - (1 - v19)^1.7) * item.maxDist * a1
			local sinA6 = math.sin(v19 * item.swaySpeed + item.angle) * item.swayAmp * a1
			local v21 = item.angle + math.pi * 0.5
			local px2 = px + math.cos(item.angle) * v20 + math.cos(v21) * sinA6
			local py2 = py + math.sin(item.angle) * v20 + math.sin(v21) * sinA6
			local v22 = item.angle + v19 * 2.2 + math.sin(v19 * 7) * 0.5
			local cosA = math.cos(v22)
			local sinA7 = math.sin(v22)
			local v23 = item.size * (1 - v19 * 0.2) * a1
			local v24 = v23 * 0.5
			local v25 = px2 + cosA * v23
			local v26 = py2 + sinA7 * v23
			local v27 = px2 - sinA7 * v24
			local v28 = py2 + cosA * v24
			local v29 = px2 - cosA * (v23 * 0.6)
			local v30 = py2 - sinA7 * (v23 * 0.6)
			local v31 = px2 + sinA7 * v24
			local v32 = py2 - cosA * v24

			if item.kind == 1 then
				lg.setColor(0.35294117647058826, 0.9215686274509803, 0.6274509803921569, sinA5 * 0.88)
			elseif item.kind == 2 then
				lg.setColor(1, 0.9, 0.5, sinA5 * 0.9)
			else
				lg.setColor(0.6470588235294118, 0.9607843137254902, 0.47058823529411764, sinA5 * 0.82)
			end

			fn5(lg, "fill", v25, v26, v27, v28, v29, v30, v31, v32)

			local v33 = item.size * 1.8 * a1 / 22.4

			lg.setColor(1, 1, 0.9, sinA5 * 0.5)
			fn4(lg, a3, px2, py2, 0, v33, v33, 32, 32)
		end
	end

	if callAge < 0.32 then
		local v34 = callAge / 0.32
		local sinA8 = math.sin((1 - v34) * math.pi * 0.5)
		local v35 = 3.2 * (1 - v34 * 0.35) * a1 / 12.8

		lg.setColor(1, 1, 0.96, sinA8 * 0.95)
		fn4(lg, a3, px, py, 0, v35, v35, 32, 32)

		local v36 = 5.8 * (1 - v34 * 0.45) * a1
		local v37 = 1.2 * (1 - v34 * 0.35) * a1

		lg.setLineWidth(v37)
		lg.setColor(1, 0.98, 0.9, sinA8 * 0.85)
		fn3(lg, px - v36, py, px + v36, py)
		fn3(lg, px, py - v36, px, py + v36)
	end
end

function M.draw(unit, a1, a2, a3, a4, a5, a6, a7, a8)
	local kegCast = unit.skill and unit.skill.kegCast
	local callAge = kegCast and kegCast.callAge
	local v1 = unit.skill and unit.skill._skillDataId == "wild_stampede"

	if not unit.alive or unit.dying or not callAge or not (callAge < (v1 and 1 or 0.88)) then
		return
	end

	local v2 = math.abs(a5 or 1)
	local px, py = M.effectPoint(unit, a1, a2, a3, a4, a5, a6, a7, a8)

	if not px then
		return
	end

	local lg = love.graphics
	local v3 = fn1()
	local v4 = fn2()

	lg.push("all")
	lg.setShader()
	lg.setLineStyle("smooth")
	lg.setBlendMode("add", "alphamultiply")

	if v1 then
		fn6(lg, px, py, v2, callAge, (a5 or 1) < 0 and -1 or 1, v3, v4)
		lg.pop()

		return
	end

	if callAge >= 0 and callAge < 0.45 then
		local v5 = callAge / 0.45
		local sinA = math.sin(v5 * math.pi) * (1 - v5)^0.45
		local v6 = (2 + (1 - (1 - v5)^2) * 11.5) * v2 / 22.4

		lg.setColor(1, 0.94, 0.72, sinA * 0.55)
		fn4(lg, v4, px, py, 0, v6, v6, 32, 32)
	end

	if callAge >= 0.06 and callAge < 0.54 then
		local v7 = (callAge - 0.06) / 0.48
		local sinA2 = math.sin(v7 * math.pi) * (1 - v7)^0.5
		local v8 = (3 + (1 - (1 - v7)^2) * 15) * v2 / 22.4

		lg.setColor(0.37254901960784315, 0.9411764705882353, 0.6666666666666666, sinA2 * 0.48)
		fn4(lg, v4, px, py, 0, v8, v8, 32, 32)
	end

	for i = 0, 1 do
		local v9 = callAge - i * 0.11
		local v10 = 0.44

		if v9 >= 0 and v9 < v10 then
			local v11 = v9 / v10
			local sinA3 = math.sin(v11 * math.pi) * (1 - v11 * 0.3)
			local v12 = v11 * 2.8 + i * 1.05
			local v13 = (2.5 + (1 - (1 - v11)^1.8) * 13.5) * v2

			for j = 1, 3 do
				local v14 = v12 + (j - 1) * (math.pi * 2 / 3)
				local v15 = 0.92
				local v16 = 6
				local list = {}

				for k = 0, v16 do
					local v17 = k / v16
					local v18 = v14 + (v17 - 0.5) * v15
					local v19 = v13 + (v17 - 0.5) * 3.5 * v2

					list[#list + 1] = px + math.cos(v18) * v19
					list[#list + 1] = py + math.sin(v18) * v19
				end

				lg.setLineWidth((1.4 - v11 * 0.5) * v2)

				if j == 1 then
					lg.setColor(1, 0.96, 0.82, sinA3 * 0.75)
				elseif j == 2 then
					lg.setColor(0.47058823529411764, 0.9607843137254902, 0.7254901960784313, sinA3 * 0.65)
				else
					lg.setColor(1, 0.88, 0.55, sinA3 * 0.6)
				end

				if #list >= 4 then
					fn3(lg, unpack(list))
				end
			end
		end
	end

	for i2, item in ipairs(s4) do
		local v20 = callAge - item.delay

		if v20 >= 0 and v20 < item.life then
			local v21 = v20 / item.life
			local sinA4 = math.sin(v21 * math.pi) * (1 - v21 * 0.25)
			local v22 = (1 - (1 - v21)^1.7) * item.maxDist * v2
			local sinA5 = math.sin(v21 * item.swaySpeed + item.angle) * item.swayAmp * v2
			local v23 = item.angle + math.pi * 0.5
			local px2 = px + math.cos(item.angle) * v22 + math.cos(v23) * sinA5
			local py2 = py + math.sin(item.angle) * v22 + math.sin(v23) * sinA5
			local v24 = item.angle + v21 * 2.2 + math.sin(v21 * 7) * 0.5
			local cosA = math.cos(v24)
			local sinA6 = math.sin(v24)
			local v25 = item.size * (1 - v21 * 0.2) * v2
			local v26 = v25 * 0.5
			local v27 = px2 + cosA * v25
			local v28 = py2 + sinA6 * v25
			local v29 = px2 - sinA6 * v26
			local v30 = py2 + cosA * v26
			local v31 = px2 - cosA * (v25 * 0.6)
			local v32 = py2 - sinA6 * (v25 * 0.6)
			local v33 = px2 + sinA6 * v26
			local v34 = py2 - cosA * v26

			if item.kind == 1 then
				lg.setColor(0.35294117647058826, 0.9215686274509803, 0.6274509803921569, sinA4 * 0.85)
			elseif item.kind == 2 then
				lg.setColor(1, 0.9, 0.5, sinA4 * 0.88)
			else
				lg.setColor(0.6470588235294118, 0.9607843137254902, 0.47058823529411764, sinA4 * 0.8)
			end

			fn5(lg, "fill", v27, v28, v29, v30, v31, v32, v33, v34)

			local v35 = item.size * 1.8 * v2 / 22.4

			lg.setColor(1, 1, 0.9, sinA4 * 0.45)
			fn4(lg, v3, px2, py2, 0, v35, v35, 32, 32)
		end
	end

	if callAge < 0.28 then
		local v36 = callAge / 0.28
		local sinA7 = math.sin((1 - v36) * math.pi * 0.5)
		local v37 = 3 * (1 - v36 * 0.4) * v2 / 12.8

		lg.setColor(1, 1, 0.96, sinA7 * 0.9)
		fn4(lg, v3, px, py, 0, v37, v37, 32, 32)

		local v38 = 5 * (1 - v36 * 0.5) * v2
		local v39 = 1 * (1 - v36 * 0.4) * v2

		lg.setLineWidth(v39)
		lg.setColor(1, 0.98, 0.9, sinA7 * 0.8)
		fn3(lg, px - v38, py, px + v38, py)
		fn3(lg, px, py - v38, px, py + v38)
	end

	lg.pop()
end

return M
