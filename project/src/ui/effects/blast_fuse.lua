-- Submodule: src.ui.effects.blast_fuse

local M = {
	FLAME = {
		y = 7,
		x = 91
	},
	GLOW = {
		rx = 84,
		alpha = 0.46,
		ry = 66,
		color = {
			0.93,
			0.58,
			0.33
		}
	},
	HALO = {
		r = 18,
		alpha = 0.22,
		color = {
			1,
			0.72,
			0.38
		}
	}
}
local s1 = {
	1,
	0.83,
	0.42
}
local s2 = {
	1,
	0.91,
	0.63
}
local s3 = {
	0.96,
	0.64,
	0.29
}
local s4 = {
	0.91,
	0.45,
	0.23
}
local s5 = {
	0.85,
	0.39,
	0.23
}

M.FLARE = {
	rise = 0.08,
	halo = 0.45,
	fall = 0.6,
	haloAlpha = 1.1,
	glow = 0.3,
	calm = 0.6
}

local s6 = {
	gain = 1
}

function M.flare(a1, a2)
	a1 = a1 or love.timer.getTime()
	s6.gain = a2 or s6.at and a1 - s6.at < M.FLARE.calm and 0.5 or 1
	s6.at = a1
end

function M.flareAt(a1)
	if not s6.at then
		return 0
	end

	local now = (a1 or love.timer.getTime()) - s6.at
	local FLARE = M.FLARE

	if now < 0 or now > FLARE.rise + FLARE.fall then
		return 0
	end

	local v1

	if not (now < FLARE.rise) then
		local v2 = 1 - (now - FLARE.rise) / FLARE.fall

		v1 = v2 * v2
	else
		local v3 = now / FLARE.rise

		v1 = v3 * v3 * (3 - 2 * v3)
	end

	return v1 * s6.gain
end

local s7

local function fn1()
	if s7 ~= nil then
		return s7 or nil
	end

	local ok, res = pcall(function()
		local v1 = 128
		local imgData = love.image.newImageData(v1, v1)
		local v2 = (v1 - 1) / 2

		for i = 0, v1 - 1 do
			for j = 0, v1 - 1 do
				local v3 = (j - v2) / v2
				local v4 = (i - v2) / v2
				local distSq = v3 * v3 + v4 * v4
				local v5 = 1 - distSq
				local v6 = v5 > 0 and v5 * v5 * (0.32 + 0.68 * math.exp(-7 * distSq)) or 0

				imgData:setPixel(j, i, 1, 1, 1, v6)
			end
		end

		local img = love.graphics.newImage(imgData)

		img:setFilter("linear", "linear")

		return img
	end)

	s7 = ok and res or false

	return s7 or nil
end

local function fn2(a1)
	if a1 then
		return true
	end

	local okMachines, Machines = pcall(require, "src.game.machines")

	return okMachines and Machines.isBlast() or false
end

local function fn3(a1)
	return 1 + 0.08 * (0.6 * math.sin(a1 * math.pi * 2 * 0.7) + 0.4 * math.sin(a1 * math.pi * 2 * 1.6 + 1))
end

local function fn4(img, a1, a2, a3, a4, a5, a6)
	local lg = love.graphics
	local imgW, imgH = img:getDimensions()

	lg.setColor(a5[1], a5[2], a5[3], a6)
	lg.draw(img, a1 - a3, a2 - a4, 0, a3 * 2 / imgW, a4 * 2 / imgH)
end

function M.drawGlow(a1, a2, a3, a4)
	if not fn2(a4) then
		return
	end

	local img = fn1()

	if not img then
		return
	end

	a3 = a3 or love.timer.getTime()

	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	local GLOW = M.GLOW
	local v1 = M.flareAt(a3)

	fn4(img, a1 + M.FLAME.x, a2 + M.FLAME.y, GLOW.rx, GLOW.ry, GLOW.color, GLOW.alpha * fn3(a3) * (1 + M.FLARE.glow * v1))
	lg.pop()
end

function M.flameCells(a1)
	local sinA = math.sin(a1 * math.pi * 2 * 1)
	local v1 = sinA > 0.45 and 2 or sinA < -0.45 and -2 or 0
	local sinA2 = math.sin(a1 * math.pi * 2 * 0.7 + 1) > -0.3
	local v2 = {
		{
			89,
			10,
			s1
		},
		{
			91,
			10,
			s3
		},
		{
			87,
			8,
			s4
		},
		{
			89,
			8,
			s2
		},
		{
			91,
			8,
			s1
		},
		{
			93,
			8,
			s4
		},
		{
			89,
			6,
			s1
		},
		{
			91,
			6,
			s3
		},
		{
			89 + v1,
			4,
			s3
		},
		{
			91 + v1,
			4,
			s4
		}
	}

	if v1 < 0 then
		v2[#v2 + 1] = {
			87,
			6,
			s4
		}
	elseif v1 > 0 then
		v2[#v2 + 1] = {
			93,
			6,
			s4
		}
	end

	if sinA2 then
		v2[#v2 + 1] = {
			v1 < 0 and 89 or 91 + v1,
			2,
			s5
		}
	end

	return v2
end

local s8 = {
	{
		-1,
		14,
		3,
		0.55
	},
	{
		1,
		16,
		2,
		0.5
	},
	{
		-1,
		9,
		8,
		0.62
	},
	{
		1,
		10,
		9,
		0.58
	},
	{
		1,
		20,
		5,
		0.46
	}
}

local function fn5(a1)
	local list = {}

	if a1 > 0.25 then
		list[#list + 1] = {
			87,
			6,
			s1
		}
		list[#list + 1] = {
			93,
			6,
			s1
		}
		list[#list + 1] = {
			85,
			8,
			s4
		}
		list[#list + 1] = {
			95,
			8,
			s4
		}
		list[#list + 1] = {
			87,
			10,
			s4
		}
		list[#list + 1] = {
			93,
			10,
			s4
		}
	end

	if a1 > 0.55 then
		list[#list + 1] = {
			89,
			8,
			s2
		}
		list[#list + 1] = {
			91,
			8,
			s2
		}
		list[#list + 1] = {
			89,
			6,
			s2
		}
		list[#list + 1] = {
			91,
			6,
			s1
		}
		list[#list + 1] = {
			89,
			10,
			s2
		}
		list[#list + 1] = {
			91,
			10,
			s1
		}
		list[#list + 1] = {
			85,
			6,
			s5
		}
		list[#list + 1] = {
			95,
			6,
			s5
		}
	end

	return list
end

function M.drawFlame(a1, a2, a3, a4)
	if not fn2(a4) then
		return
	end

	a3 = a3 or love.timer.getTime()

	local v1 = M.flareAt(a3)
	local lg = love.graphics

	lg.push("all")
	lg.setShader()

	local img = fn1()

	if img then
		lg.setBlendMode("add", "alphamultiply")

		local HALO = M.HALO
		local v2 = HALO.r * (1 + M.FLARE.halo * v1)

		fn4(img, a1 + M.FLAME.x, a2 + M.FLAME.y - 2 * v1, v2, v2, HALO.color, HALO.alpha * fn3(a3) * (1 + M.FLARE.haloAlpha * v1))
	end

	lg.setBlendMode("alpha", "alphamultiply")

	for i, flameCell in ipairs(M.flameCells(a3)) do
		local v3 = flameCell[3]

		lg.setColor(v3[1], v3[2], v3[3], 1)
		lg.rectangle("fill", a1 + flameCell[1], a2 + flameCell[2], 2, 2)
	end

	if v1 > 0 then
		for j, item in ipairs(fn5(v1)) do
			local v4 = item[3]

			lg.setColor(v4[1], v4[2], v4[3], 1)
			lg.rectangle("fill", a1 + item[1], a2 + item[2], 2, 2)
		end

		local v5 = a3 - (s6.at or a3)

		for k, item2 in ipairs(s8) do
			local v6 = v5 / item2[4]

			if v6 > 0 and v6 < 1 then
				local v7 = 1 - (1 - v6) * (1 - v6)
				local v8 = 90 + item2[1] * (3 + item2[2] * v7)
				local v9 = 7 + item2[3] * v6 * v6 - 2 * v7
				local v10 = v6 < 0.4 and s1 or s3

				lg.setColor(v10[1], v10[2], v10[3], (1 - v6) * (1 - v6) * s6.gain)
				lg.rectangle("fill", a1 + math.floor(v8 / 2 + 0.5) * 2, a2 + math.floor(v9 / 2 + 0.5) * 2, 2, 2)
			end
		end
	end

	lg.pop()
end

M.radialImage = fn1

return M
