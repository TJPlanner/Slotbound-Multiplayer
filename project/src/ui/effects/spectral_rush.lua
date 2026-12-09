-- Submodule: src.ui.effects.spectral_rush

local M = setmetatable({}, {
	__index = function(a1, a2)
		return require("src.game.projectiles").spectral_rush[a2]
	end
})
local floor = math.floor
local max = math.max
local min = math.min

local function fn1(a1, a2, a3)
	return {
		min(1, (a1 + 0.25) / 255),
		min(1, (a2 + 0.25) / 255),
		min(1, (a3 + 0.25) / 255)
	}
end

local s1 = {
	ink = fn1(43, 41, 40),
	slate = fn1(70, 76, 93),
	pale = fn1(216, 248, 248),
	blue = fn1(152, 192, 208),
	teal = fn1(79, 145, 135),
	dteal = fn1(44, 96, 99),
	mint = fn1(138, 215, 186),
	eye = fn1(128, 227, 208),
	white = fn1(255, 255, 255),
	dark = fn1(52, 53, 59),
	cyan = fn1(99, 186, 196),
	tan = fn1(153, 131, 107),
	bone = fn1(213, 202, 170),
	brown = fn1(89, 79, 68)
}

M.P = s1
M.HUSK = {
	{
		{
			128,
			227,
			208
		},
		{
			74,
			85,
			92
		}
	},
	{
		{
			79,
			145,
			135
		},
		{
			90,
			102,
			105
		}
	},
	{
		{
			44,
			96,
			99
		},
		{
			58,
			68,
			72
		}
	},
	{
		{
			216,
			248,
			248
		},
		{
			182,
			196,
			198
		}
	},
	{
		{
			152,
			192,
			208
		},
		{
			130,
			148,
			156
		}
	},
	{
		{
			99,
			186,
			196
		},
		{
			111,
			138,
			142
		}
	},
	{
		{
			213,
			202,
			170
		},
		{
			174,
			168,
			152
		}
	},
	{
		{
			153,
			131,
			107
		},
		{
			128,
			118,
			106
		}
	}
}
M.FLICKER = {
	0.05,
	0.09,
	0.12
}

local s2 = {}
local s3
local s4
local s5

M.ECHO_TURN, M.RIP, M.RIP_FLASH, M.RIP_WEAR, M.SLASH = 0.12, 0.42, 0.07, 0.14, 0.16
M.RIM_WHITE, M.RIM = 0.08, 0.16
M.STREAKS = {
	x = 2,
	spear = 17,
	rows = {
		12,
		17,
		20
	}
}

function M.useSheet(a1, a2)
	local img = love.graphics.newImage(a1)

	img:setFilter("nearest", "nearest")

	s2[a2 or M.SHEET] = {
		image = img
	}
end

function M.sheet(a1)
	a1 = a1 or M.SHEET

	local v1 = s2[a1]

	if not v1 then
		local img = love.graphics.newImage(a1)

		img:setFilter("nearest", "nearest")

		v1 = {
			image = img
		}
		s2[a1] = v1
	end

	if not v1.quads then
		local imgW, imgH = v1.image:getDimensions()

		v1.quads = {}

		for i = 1, floor(imgW / 32) do
			v1.quads[i] = love.graphics.newQuad((i - 1) * 32, 0, 32, 32, imgW, imgH)
		end
	end

	return v1.image, v1.quads
end

function M.density()
	local v1 = tonumber(rawget(_G, "__slotGameplayCanvasDensity"))

	if v1 and v1 > 0 then
		return v1
	end

	local prevCanvas = love.graphics.getCanvas()

	return prevCanvas and prevCanvas.getDPIScale and prevCanvas:getDPIScale() or 1
end

local function fn2()
	if s3 == nil then
		local ok, res = pcall(love.graphics.newShader, "      vec4 effect(vec4 color, Image tex, vec2 uv, vec2 sc) {\n        return vec4(color.rgb, color.a * step(0.5, Texel(tex, uv).a));\n      }")

		s3 = ok and res or false
	end

	return s3 or nil
end

function M.drawWraith(self, a1, a2, a3, a4, a5)
	local lg = love.graphics
	local v1, v2 = M.sheet(self.sheet)
	local v3 = M.density()

	a1, a2 = a1 or self.x, a2 or self.y
	a1, a2 = floor(a1 * v3 + 0.5) / v3, floor(a2 * v3 + 0.5) / v3
	a5 = a5 or self.face or 1

	local pixel = self.pixel or 2
	local v4 = a4 and fn2()

	if v4 then
		lg.setShader(v4)
	end

	if a4 then
		lg.setColor(a4[1], a4[2], a4[3], a4[4] or 1)
	else
		lg.setColor(1, 1, 1, 1)
	end

	lg.draw(v1, v2[a3 or M.frame(self.t)] or v2[1], a1, a2, 0, pixel * a5, pixel, self.anchorX or M.ANCHOR_X, self.anchorY or M.ANCHOR_Y)

	if v4 then
		lg.setShader()
	end
end

function M.out(self)
	return self and not self.finished and self.state ~= "home"
end

function M.drawPlain(self)
	if not M.out(self) then
		return
	end

	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	if self.state ~= "fade" then
		M.drawWraith(self)
	elseif self.t - self.stateT < M.FADE * 0.5 then
		M.drawWraith(self, nil, nil, nil, s1.dteal)
	end

	lg.pop()
end

function M.speed(self)
	if self.state == "rush" then
		if self.v then
			return self.v
		end

		return min(M.SPEED, M.SPEED * (self.t - (self.stateT or 0)) / M.LAUNCH)
	end

	if self.state == "return" and self.retDur then
		local v1 = max(0, min(1, (self.t - self.stateT) / self.retDur))
		local v2 = math.sqrt((self.homeX - self.fromX)^2 + (self.homeY - self.fromY)^2)

		return 6 * v1 * (1 - v1) * v2 / self.retDur
	end

	return 0
end

function M.heading(self)
	if self.state == "return" then
		local v1 = self.homeX - self.x
		local v2 = self.homeY - self.y
		local dist = math.sqrt(v1 * v1 + v2 * v2)

		if dist > 1e-06 then
			return v1 / dist, v2 / dist
		end

		return self.face or 1, 0
	end

	return self.dirX or 1, self.dirY or 0
end

local proxy = setmetatable({}, {
	__mode = "k"
})

function M.coverCells(cover)
	local v1 = proxy[cover]

	if v1 then
		return v1
	end

	local v2 = {
		top = 31,
		depth = 1,
		bottom = 0,
		cells = {}
	}
	local v3 = {}

	for i = 0, cover.qh - 1 do
		for j = 0, cover.qw - 1 do
			local pxR, pxG, pxB, pxA = cover.data:getPixel(cover.qx + j, cover.qy + i)

			if pxA > 0 then
				local v4 = {
					j,
					i,
					0
				}

				v2.cells[#v2.cells + 1] = v4
				v3[i * 256 + j] = v4
				v2.top, v2.bottom = min(v2.top, i), max(v2.bottom, i)
			end
		end
	end

	local list = {}

	for k, cell in ipairs(v2.cells) do
		local v5 = cell[1]
		local v6 = cell[2]

		if not v3[v6 * 256 + v5 - 1] or not v3[v6 * 256 + v5 + 1] or not v3[(v6 - 1) * 256 + v5] or not v3[(v6 + 1) * 256 + v5] then
			cell[3] = 1
			list[#list + 1] = cell
		end
	end

	local v7 = 1

	while #list > 0 do
		local list2 = {}

		for i2, item in ipairs(list) do
			for i3, item2 in ipairs({
				{
					-1,
					0
				},
				{
					1,
					0
				},
				{
					0,
					-1
				},
				{
					0,
					1
				}
			}) do
				local v8 = v3[(item[2] + item2[2]) * 256 + item[1] + item2[1]]

				if v8 and v8[3] == 0 then
					v8[3] = v7 + 1
					list2[#list2 + 1] = v8
				end
			end
		end

		if #list2 > 0 then
			v7 = v7 + 1
		end

		list = list2
	end

	v2.depth = v7
	proxy[cover] = v2

	return v2
end

local function fn3(lg, backHit, a1, a2)
	local cover = backHit.cover
	local v1 = M.coverCells(cover)
	local v2 = a2 * (3 + 14 * (1 - (1 - a1 / M.RIP)^2))
	local v3 = a1 < M.RIP_FLASH
	local v4 = 0

	if not v3 and a1 > M.RIP_WEAR then
		v4 = floor((a1 - M.RIP_WEAR) / (M.RIP - M.RIP_WEAR) * (v1.depth + 1))
	end

	local pale = v3 and s1.pale or s1.dteal
	local white = v3 and s1.white or s1.eye

	for i, cell in ipairs(v1.cells) do
		if v4 < cell[3] then
			local v5 = cover.ox + cell[1] * cover.ux
			local v6 = cover.ox + (cell[1] + 1) * cover.ux
			local v7 = cell[3] == v4 + 1 and white or pale

			lg.setColor(v7[1], v7[2], v7[3], 1)
			lg.rectangle("fill", min(v5, v6) + v2, cover.oy + cell[2] * cover.uy, math.abs(cover.ux), math.abs(cover.uy))
		end
	end
end

function M.allHits(self)
	if not self.backHits or not self.backHits[1] then
		return self.hits or {}
	end

	local list = {}

	for i, item in ipairs(self.hits or {}) do
		list[#list + 1] = item
	end

	for j, backHit in ipairs(self.backHits) do
		list[#list + 1] = backHit
	end

	return list
end

function M.drawEcho(self)
	if self.finished then
		return
	end

	local lg = love.graphics
	local pixel = self.pixel or 2
	local face = self.face or 1

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	local v1 = M.out(self) and self.state ~= "fade"
	local v2 = M.speed(self)

	if v1 and v2 > M.SPEED * 0.4 then
		local v3, v4 = M.heading(self)
		local v5 = min(16, 14 * v2 / M.SPEED)

		M.drawWraith(self, self.x - v3 * v5, self.y - v4 * v5, (M.frame(self.t) + 2) % 4 + 1, s1.dteal)
	end

	if v1 and self.flipT and self.t - self.flipT < M.ECHO_TURN then
		M.drawWraith(self, self.flipX, self.flipY, nil, s1.dteal, -face)
	end

	if v1 and self.state == "rush" and v2 > M.SPEED * 0.66 and (self.travel or 0) > 36 then
		local v6 = floor(self.t / 0.05)
		local v7 = M.density()
		local v8 = floor(self.x * v7 + 0.5) / v7
		local v9 = floor(self.y * v7 + 0.5) / v7
		local streaks = self.streaks or M.STREAKS

		for i, row in ipairs(streaks.rows) do
			local sinA = math.sin(v6 * 0.0131 + i * 12.9898) * 43758.5453
			local v10 = 4 + floor((sinA - floor(sinA)) * 6)
			local v11, v12 = M.cellRect(self, v8, v9, streaks.x, row)
			local v13 = row == streaks.spear and s1.mint or s1.teal

			lg.setColor(v13[1], v13[2], v13[3], 1)

			for j = 1, v10 do
				lg.rectangle("fill", v11 - face * pixel * (j + 1), v12, pixel, pixel)
			end
		end
	end

	local v14 = (self.dirX or 1) < 0 and -1 or 1

	for k, backHit in ipairs(self.hits or {}) do
		local v15 = self.t - backHit.t

		if v15 < M.RIP and backHit.cover then
			fn3(lg, backHit, v15, v14)
		end
	end

	if self.state == "fade" then
		if self.t - self.stateT < M.FADE * 0.5 then
			M.drawWraith(self, nil, nil, nil, s1.dteal)
		end
	elseif v1 then
		M.drawWraith(self, nil, nil, nil, self.t < 0.04 and s1.white or self.t < 0.09 and s1.pale or nil)
	end

	for i2, allHit in ipairs(M.allHits(self)) do
		local v16 = self.t - allHit.t

		if v16 < M.SLASH then
			local v17 = allHit.e and (allHit.e.x or allHit.ex) - allHit.ex or 0
			local v18 = floor((allHit.x + v17) / pixel + 0.5)
			local v19 = floor((allHit.wy - 4) / pixel + 0.5)
			local v20 = floor(10 * (1 - v16 / M.SLASH))

			for i3 = -v20, v20 do
				local white = math.abs(i3) <= 2 and s1.white or s1.pale

				lg.setColor(white[1], white[2], white[3], 1)
				lg.rectangle("fill", (v18 + i3) * pixel, v19 * pixel, pixel, pixel)
			end

			if v16 < 0.05 then
				lg.setColor(1, 1, 1, 1)
				lg.rectangle("fill", v18 * pixel, (v19 - 1) * pixel, pixel, pixel)
				lg.rectangle("fill", v18 * pixel, (v19 + 1) * pixel, pixel, pixel)
			end
		end
	end

	lg.pop()
end

M.REV = {
	release = 0.36,
	feet = 7.5,
	finale = 0.12,
	reap = 0.34,
	pierce = 0.34,
	body = {
		13,
		17
	},
	gather = {
		-5.5,
		-6.5
	},
	chest = {
		-9,
		-7
	},
	charge = {
		turns = 1.3,
		r = 21
	}
}

local function fn4(lg, a1, a2, pixel, white)
	lg.setColor(white[1], white[2], white[3], 1)
	lg.rectangle("fill", a1 * pixel, a2 * pixel, pixel, pixel)
end

local function fn5(a1, pixel)
	return floor(a1 / pixel + 0.5)
end

local function fn6(a1, a2)
	local sinA = math.sin((a1 or 0) * 0.0131 + a2 * 12.9898) * 43758.5453

	return sinA - floor(sinA)
end

local s6 = math.pi * 2

local function fn7(lg, a1, a2, a3, a4, pixel, a5, a6, a7)
	local v1 = fn5(a1, pixel)
	local v2 = fn5(a2, pixel)

	for i = -a4, a4 do
		for j = -a3, a3 do
			if (j / (a3 + 0.5))^2 + (i / (a4 + 0.5))^2 <= 1 and (j / max(0.01, a3 - a5 + 0.5))^2 + (i / max(0.01, a4 - a5 + 0.5))^2 > 1 then
				local v3 = (j / max(0.01, a3 - 0.5))^2 + (i / max(0.01, a4 - 0.5))^2

				fn4(lg, v1 + j, v2 + i, pixel, (v3 > 1 or not a7) and a6 or a7)
			end
		end
	end
end

local function fn8(lg, a1, a2, a3, pixel, a4)
	local v1 = fn5(a1, pixel)
	local v2 = fn5(a2, pixel)

	for i = -a3, a3 do
		for j = -a3, a3 do
			local dist = math.sqrt(j * j + i * i)

			if dist <= a3 + 0.3 then
				fn4(lg, v1 + j, v2 + i, pixel, dist > a3 - 0.7 and (a4 or s1.mint) or dist > a3 * 0.45 and s1.pale or s1.white)
			end
		end
	end
end

local function fn9(lg, a1, a2, a3, pixel)
	local v1 = fn5(a1, pixel)
	local v2 = fn5(a2, pixel)

	for i = -a3, a3 do
		for j = -a3, a3 do
			local v3 = math.abs(j) + math.abs(i)

			if v3 <= a3 then
				fn4(lg, v1 + j, v2 + i, pixel, a3 <= v3 and s1.pale or s1.white)
			end
		end
	end
end

local function fn10(lg, a1, a2, a3, a4, pixel, a5)
	local v1 = fn5(a1, pixel)
	local v2 = floor(a4 / 2)
	local v3 = fn5(a2, pixel)
	local v4 = fn5(a3, pixel) - 1

	for i = v3, v4 do
		local v5 = min(v2, floor((i - v3) / 2))

		for j = -v5, v5 do
			local v6 = math.abs(j)

			fn4(lg, v1 + j, i, pixel, (v6 == 0 or v2 >= 3 and v6 == 1) and s1.white or v6 == v5 and a5 or v6 <= v5 - 2 and s1.pale or s1.mint)
		end
	end

	for k = -v2 - 1, v2 + 1 do
		fn4(lg, v1 + k, v4, pixel, math.abs(k) <= v2 - 1 and s1.white or s1.pale)
	end
end

local function fn11(lg, a1, a2, a3, a4, pixel, a5, a6, a7, a8)
	for i = 0, a3 - 1 do
		local v1 = a8 and a8 + (i / max(1, a3 - 1) - 0.5) * a7 or i * s6 / a3 + (fn6(a6, i) - 0.5) * 0.6
		local cosA = math.cos(v1)
		local sinA = math.sin(v1) * 0.8

		for j = 0, 2 do
			fn4(lg, fn5(a1 + cosA * (a4 - j * pixel), pixel), fn5(a2 + sinA * (a4 - j * pixel), pixel), pixel, j == 0 and s1.white or a5)
		end
	end
end

local function fn12(lg, a1, a2, a3, pixel)
	local v1 = fn5(a1, pixel)
	local v2 = fn5(a2, pixel)
	local v3 = floor(a3 / 3)

	for i = 1, a3 do
		local white = i == a3 and s1.mint or i <= 2 and s1.white or s1.pale

		fn4(lg, v1 + i, v2, pixel, white)
		fn4(lg, v1 - i, v2, pixel, white)
		fn4(lg, v1, v2 + i, pixel, white)
		fn4(lg, v1, v2 - i, pixel, white)

		if i <= v3 then
			for j = -1, 1, 2 do
				fn4(lg, v1 + i, v2 + j, pixel, s1.pale)
				fn4(lg, v1 - i, v2 + j, pixel, s1.pale)
				fn4(lg, v1 + j, v2 + i, pixel, s1.pale)
				fn4(lg, v1 + j, v2 - i, pixel, s1.pale)
			end
		end
	end

	local v4 = max(1, floor(a3 * 0.6))

	for k = 1, v4 do
		local white2 = k == v4 and s1.mint or s1.pale

		fn4(lg, v1 + k, v2 + k, pixel, white2)
		fn4(lg, v1 - k, v2 + k, pixel, white2)
		fn4(lg, v1 + k, v2 - k, pixel, white2)
		fn4(lg, v1 - k, v2 - k, pixel, white2)
	end

	for i2 = -1, 1 do
		for i3 = -1, 1 do
			fn4(lg, v1 + i2, v2 + i3, pixel, s1.white)
		end
	end
end

local function fn13(lg, a1, a2, a3, pixel, a4, a5)
	if a5 <= a3 then
		return
	end

	local v1 = fn5(a1, pixel)
	local v2 = fn5(a2, pixel)
	local v3 = floor(a4 * (1 - (a3 / a5)^2) + 0.5)

	for i = -v3, v3 do
		local white = math.abs(i) <= 2 and s1.white or v3 > math.abs(i) and s1.pale or s1.mint

		fn4(lg, v1 + i, v2 + i, pixel, white)
		fn4(lg, v1 + i + 1, v2 + i, pixel, white)
		fn4(lg, v1 + i, v2 - i, pixel, white)
		fn4(lg, v1 + i + 1, v2 - i, pixel, white)
	end
end

local function fn14(a1)
	local v1 = M.density()
	local v2 = floor(a1.x * v1 + 0.5) / v1
	local v3 = floor(a1.y * v1 + 0.5) / v1
	local v4, v5 = M.cellRect(a1, v2, v3, M.REV.body[1], M.REV.body[2])
	local pixel = a1.pixel or 2

	return v4 + pixel * 0.5, v5 + pixel * 0.5
end

local function fn15(a1)
	return (a1.dirX or 1) < 0 and -1 or 1
end

local function fn16(backHit, pixel)
	local v1 = backHit.e

	if not v1 then
		return 0, 0
	end

	local cleansingWaveHopLift = require("src.game.unit_abilities").cleansing_wave.hopLift(v1, pixel)

	return (v1.x or backHit.ex) - backHit.ex, (v1.y or backHit.ey) - backHit.ey - floor(cleansingWaveHopLift + 0.5)
end

local function fn17(backHit)
	if not backHit.cover then
		return backHit.y - 16
	end

	return backHit.cover.oy + M.coverCells(backHit.cover).top * backHit.cover.uy
end

local function fn18(backHit)
	if not backHit.cover then
		return backHit.y + 16
	end

	return backHit.cover.oy + (M.coverCells(backHit.cover).bottom + 1) * backHit.cover.uy
end

local function fn19(lg, a1, pixel, a2, a3)
	if not M.out(a1) or a1.state == "fade" or a1.state == "turn" then
		return
	end

	if M.speed(a1) < M.SPEED * 0.3 then
		return
	end

	local v1, v2 = M.heading(a1)

	if a1.state == "rush" then
		a2 = min(a2, a1.travel or 0)
	end

	if a2 < pixel * 2 then
		return
	end

	local v3, v4 = fn14(a1)
	local v5 = -v2
	local v6 = v1
	local seen = {}

	for i = 0, 1 do
		for j = 0, a2, pixel * 0.5 do
			local v7 = a3 * (1 - j / a2)^0.7 * min(1, j / 12 + 0.3)
			local sinA = math.sin(j * 0.14 - a1.t * 16 + i * math.pi) * v7
			local white = j < 6 and s1.white or j < 14 and s1.pale or i == 0 and s1.mint or s1.cyan

			for k = 0, j < a2 * 0.6 and 1 or 0 do
				local v8 = fn5(v3 - v1 * j + v5 * (sinA + k * pixel), pixel)
				local v9 = fn5(v4 - v2 * j + v6 * (sinA + k * pixel), pixel)
				local v10 = v8 * 4096 + v9

				if not seen[v10] then
					seen[v10] = true

					fn4(lg, v8, v9, pixel, white)
				end
			end
		end
	end
end

local function fn20(a1)
	local v1 = M.speed(a1)

	if v1 <= M.SPEED * 0.4 then
		return
	end

	local v2, v3 = M.heading(a1)
	local v4 = min(16, 14 * v1 / M.SPEED)
	local v5 = a1.state == "rush" and (a1.travel or 0) or 1000000000
	local v6 = {
		s1.dteal,
		s1.dark
	}

	for i = 2, 1, -1 do
		if v5 >= v4 * i then
			M.drawWraith(a1, a1.x - v2 * v4 * i, a1.y - v3 * v4 * i, (M.frame(a1.t) + 4 - i) % 4 + 1, v6[i])
		end
	end
end

local function fn21(lg, a1, pixel)
	if a1.state ~= "rush" or M.speed(a1) <= M.SPEED * 0.66 or (a1.travel or 0) <= 36 then
		return
	end

	local v1 = floor(a1.t / 0.05)
	local v2 = M.density()
	local v3 = floor(a1.x * v2 + 0.5) / v2
	local v4 = floor(a1.y * v2 + 0.5) / v2
	local streaks = a1.streaks or M.STREAKS
	local face = a1.face or 1

	for i, row in ipairs(streaks.rows) do
		local v5 = 4 + floor(fn6(v1, i) * 6)
		local v6, v7 = M.cellRect(a1, v3, v4, streaks.x, row)
		local v8 = row == streaks.spear and s1.mint or s1.teal

		lg.setColor(v8[1], v8[2], v8[3], 1)

		for j = 1, v5 do
			lg.rectangle("fill", v6 - face * pixel * (j + 1), v7, pixel, pixel)
		end

		lg.setColor(s1.pale[1], s1.pale[2], s1.pale[3], 1)
		lg.rectangle("fill", v6 - face * pixel * (v5 + 3), v7, pixel, pixel)
	end
end

function M.drawCharge(a1, a2, a3, a4, pixel)
	local lg = love.graphics
	local v1 = max(0, min(1, a3 / a4))
	local charge = M.REV.charge

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	for i = 0, 2 do
		local v2

		for j = 0, 40 do
			local v3 = max(0, min(1, v1 - j * 0.006))
			local v4 = charge.r * pixel * (1 - v3)
			local v5 = i * s6 / 3 + v3 * charge.turns * s6

			if v4 > 2 * pixel then
				local white = j < 2 and s1.white or j < 10 and s1.pale or i == 1 and s1.cyan or s1.mint
				local v6 = fn5(a1 + math.cos(v5) * v4 * 1.25, pixel)
				local v7 = fn5(a2 + math.sin(v5) * v4 * 0.7, pixel)
				local v8 = v6 * 4096 + v7

				if v8 ~= v2 then
					fn4(lg, v6, v7, pixel, white)
					fn4(lg, v6, v7 + 1, pixel, white)

					v2 = v8
				end
			end
		end
	end

	for k = 0, 5 do
		local v9 = k * s6 / 6 + 0.4 + v1
		local v10 = (charge.r + 2) * pixel * (1 - v1)

		if v10 > 2.5 * pixel then
			fn4(lg, fn5(a1 + math.cos(v9) * v10, pixel), fn5(a2 + math.sin(v9) * v10 * 0.6, pixel), pixel, s1.pale)
		end
	end

	if v1 > 0.3 then
		local v11 = floor(a3 / 0.05) % 2

		fn8(lg, a1, a2, min(3, 1 + floor((v1 - 0.3) / 0.7 * 3)) + (v1 > 0.8 and v11 or 0), pixel, s1.mint)
	end

	lg.pop()
end

function M.drawRevenant(self)
	if self.finished then
		return
	end

	local lg = love.graphics
	local pixel = self.pixel or 2
	local v1 = fn15(self)
	local REV = M.REV

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	local v2 = M.out(self) and self.state ~= "fade"

	if self.t < REV.release then
		local v3 = self.t / REV.release
		local v4 = self.sx + REV.gather[1] * pixel * v1
		local v5 = self.sy + REV.gather[2] * pixel

		if self.t < 0.07 then
			fn8(lg, v4, v5, 4, pixel, s1.mint)
		end

		local v6 = 4 + floor(v3 * 12)

		fn7(lg, v4, v5, v6, max(2, floor(v6 * 0.55 + 0.5)), pixel, v3 < 0.5 and 2 or 1, v3 < 0.25 and s1.white or v3 < 0.6 and s1.cyan or s1.teal, s1.pale)
	end

	if v2 then
		fn19(lg, self, pixel, 60, 9)
		fn20(self)

		if self.flipT and self.t - self.flipT < M.ECHO_TURN then
			M.drawWraith(self, self.flipX, self.flipY, nil, s1.dteal, -(self.face or 1))
		end

		fn21(lg, self, pixel)
	end

	for i, backHit in ipairs(self.hits or {}) do
		local v7 = self.t - backHit.t

		if v7 < M.RIP and backHit.cover then
			fn3(lg, backHit, v7, v1)
		end
	end

	for j, backHit2 in ipairs(self.backHits or {}) do
		local v8 = self.t - backHit2.t

		if v8 < M.RIP and backHit2.cover then
			fn3(lg, backHit2, v8, -v1)
		end
	end

	if self.state == "fade" then
		if self.t - self.stateT < M.FADE * 0.5 then
			M.drawWraith(self, nil, nil, nil, s1.dteal)
		end
	elseif v2 then
		M.drawWraith(self, nil, nil, nil, self.t < 0.04 and s1.white or self.t < 0.09 and s1.pale or nil)
	end

	for k, backHit3 in ipairs(self.hits or {}) do
		local v9 = self.t - backHit3.t
		local v10, v11 = fn16(backHit3, pixel)
		local v12 = backHit3.x + v10
		local v13 = (fn17(backHit3) + fn18(backHit3)) * 0.5 + v11

		if v9 < 0.1 then
			fn9(lg, v12, backHit3.wy - 4 * pixel + v11, 4 - floor(v9 / 0.1 * 3), pixel)
		end

		if v9 < REV.pierce then
			local v14 = 4 + floor(v9 / REV.pierce * 10)

			fn7(lg, v12, v13, v14, max(2, floor(v14 / 2)), pixel, v9 < 0.2 and 2 or 1, v9 < 0.12 and s1.white or v9 < 0.24 and s1.mint or s1.cyan, v9 < 0.12 and s1.pale or s1.mint)
			fn11(lg, v12, v13, 8, 8 + v9 * 100, pixel, v9 < 0.14 and s1.pale or v9 < 0.26 and s1.mint or s1.teal, k)
		end

		fn13(lg, v12, backHit3.wy - 4 * pixel + v11, v9, pixel, 10, 0.24)
	end

	for i2, backHit4 in ipairs(self.backHits or {}) do
		local v15 = self.t - backHit4.t
		local v16, v17 = fn16(backHit4, pixel)
		local v18 = backHit4.x + v16
		local v19 = (fn17(backHit4) + fn18(backHit4)) * 0.5 + v17

		if v15 < REV.reap then
			local v20 = v15 < 0.08 and 7 or v15 < 0.16 and 5 or v15 < 0.26 and 3 or 1

			fn10(lg, v18, fn17(backHit4) + v17 - 20 * pixel, fn18(backHit4) + v17, v20, pixel, s1.cyan)
		end

		if v15 < 0.22 then
			fn12(lg, v18, v19, max(1, v15 < 0.06 and 4 + floor(v15 / 0.06 * 5) or 9 - floor((v15 - 0.06) / 0.16 * 8)), pixel)
		end

		if v15 < 0.3 then
			fn11(lg, v18, v19, 7, 8 + v15 * 90, pixel, v15 < 0.14 and s1.pale or s1.mint, 10 + i2, 2.4, -math.pi / 2)
		end
	end

	local v21 = self.state == "home" and self.mergeT and self.t - self.mergeT

	if v21 and v21 < REV.finale then
		local v22 = self.homeX + REV.chest[1] * pixel * v1
		local v23 = self.homeY + REV.chest[2] * pixel

		fn12(lg, v22, v23, 4 + floor(v21 / REV.finale * 5), pixel)
	end

	lg.pop()
end

function M.drawRevenantGround(self)
	if self.finished then
		return
	end

	local lg = love.graphics
	local pixel = self.pixel or 2

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	for i, backHit in ipairs(self.backHits or {}) do
		local v1 = self.t - backHit.t

		if v1 < 0.36 then
			local v2, v3 = fn16(backHit, pixel)
			local v4 = 4 + floor(v1 / 0.36 * 11)

			fn7(lg, backHit.x + v2, fn18(backHit) + v3 - pixel, v4, max(1, floor(v4 / 4 + 0.5)), pixel, v1 < 0.18 and 2 or 1, v1 < 0.1 and s1.white or v1 < 0.22 and s1.cyan or s1.teal, v1 < 0.1 and s1.pale or s1.mint)
		end
	end

	lg.pop()
end

local function fn22(a1)
	M.drawRevenantGround(a1.fx)
end

function M.appendDepthEntries(bf, a1, a2, fn)
	for i, item in ipairs(bf and bf.vfx or {}) do
		if item.kind == "spectral_rush" and item.style == "revenant" and not item.finished and item.backHits and item.backHits[1] and (item.t or 0) - item.backHits[#item.backHits].t < 0.36 then
			item._groundPart = item._groundPart or {
				opaqueDepthY = -1000000000,
				depthY = -1000000000,
				fx = item,
				drawDepthPart = fn22
			}
			a2 = a2 + 1

			fn(bf, a1, a2, -1000000000, "vfx", item._groundPart)
		end
	end

	return a2
end

function M.draw(self)
	if self.style == "revenant" then
		return M.drawRevenant(self)
	end

	return M.drawEcho(self)
end

function M.huskOn(a1)
	local FLICKER = M.FLICKER

	if a1 < FLICKER[1] then
		return false
	end

	if a1 < FLICKER[2] then
		return true
	end

	if a1 < FLICKER[3] then
		return false
	end

	return true
end

local function fn23()
	if s4 == nil then
		local ok, res = pcall(love.graphics.newShader, "      uniform vec3 fromC[8];\n      uniform vec3 toC[8];\n      vec4 effect(vec4 color, Image tex, vec2 uv, vec2 sc) {\n        vec4 c = Texel(tex, uv);\n        vec3 rgb = c.rgb;\n        for (int i = 0; i < 8; i++) {\n          if (distance(c.rgb, fromC[i]) < 0.02) rgb = toC[i];\n        }\n        return vec4(rgb, c.a) * color;\n      }")

		s4 = ok and res or false

		if s4 then
			local v1 = {}
			local v2 = {}

			for i, item in ipairs(M.HUSK) do
				v1[i] = {
					item[1][1] / 255,
					item[1][2] / 255,
					item[1][3] / 255
				}
				v2[i] = {
					item[2][1] / 255,
					item[2][2] / 255,
					item[2][3] / 255
				}
			end

			s4:send("fromC", unpack(v1))
			s4:send("toC", unpack(v2))
		end
	end

	return s4 or nil
end

local function fn24()
	if s5 == nil then
		local ok, res = pcall(love.graphics.newShader, "      uniform vec2 texel;\n      uniform vec4 frame;\n      float alphaAt(Image tex, vec2 q) {\n        if (q.x < frame.x || q.y < frame.y || q.x > frame.z || q.y > frame.w) return 0.0;\n        return Texel(tex, q).a;\n      }\n      vec4 effect(vec4 color, Image tex, vec2 uv, vec2 sc) {\n        if (alphaAt(tex, uv) > 0.5) discard;\n        float n = 0.0;\n        for (int dx = -1; dx <= 1; dx++) {\n          for (int dy = -1; dy <= 1; dy++) {\n            n = max(n, alphaAt(tex, uv + vec2(float(dx), float(dy)) * texel));\n          }\n        }\n        if (n < 0.5) discard;\n        return color;\n      }")

		s5 = ok and res or false
	end

	return s5 or nil
end

local proxy2 = setmetatable({}, {
	__mode = "k"
})

function M.drawRimSprite(img, a1, a2, a3, a4, a5, a6, a7, a8)
	local v1 = fn24()

	if not v1 or not img or not a1 then
		return
	end

	local qx, qy, qw, qh = a1:getViewport()
	local imgW, imgH = img:getDimensions()
	local v2 = proxy2[img]

	if not v2 then
		v2 = {}
		proxy2[img] = v2
	end

	local v3 = qx .. "," .. qy .. "," .. qw .. "," .. qh
	local v4 = v2[v3]

	if not v4 then
		v4 = love.graphics.newQuad(qx - 1, qy - 1, qw + 2, qh + 2, imgW, imgH)
		v2[v3] = v4
	end

	local lg = love.graphics

	lg.push("all")
	lg.setShader(v1)
	v1:send("texel", {
		1 / imgW,
		1 / imgH
	})
	v1:send("frame", {
		qx / imgW,
		qy / imgH,
		(qx + qw) / imgW,
		(qy + qh) / imgH
	})
	lg.setBlendMode("alpha", "alphamultiply")
	lg.setColor(a8[1], a8[2], a8[3], 1)
	lg.draw(img, v4, a2, a3, 0, a4, a5, (a6 or 0) + 1, (a7 or 0) + 1)
	lg.pop()
end

function M.rimColor(a1)
	if not a1 or a1 < 0 then
		return nil
	end

	if a1 < M.RIM_WHITE then
		return s1.white
	end

	if a1 < M.RIM then
		return s1.eye
	end

	return nil
end

function M.drawHuskSprite(img, a1, a2, a3, a4, a5, a6, a7)
	local v1 = fn23()

	if not v1 then
		return
	end

	local lg = love.graphics

	lg.push("all")
	lg.setShader(v1)
	lg.setBlendMode("alpha", "alphamultiply")
	lg.setColor(1, 1, 1, 1)
	lg.draw(img, a1, a2, a3, 0, a4, a5, a6 or 0, a7 or 0)
	lg.pop()
end

function M.drawHusk(unit, img, a1, a2, a3, a4, a5, a6, a7)
	if not img or not a1 then
		return
	end

	local skill = unit and unit.skill
	local v1 = skill and skill.state == "active" and skill.wraithCast

	if v1 and v1.phase == "emerge" and v1.chargeT and v1.mx and v1.style == "revenant" then
		local pixel = math.abs(a4 or 2)
		local v2 = (a4 or 1) < 0 and -1 or 1
		local v3 = a2 + (v1.mx - (a6 or 0)) * a4
		local v4 = a3 + (v1.my - (a7 or 0)) * a5

		M.drawCharge(v3 + M.REV.gather[1] * pixel * v2, v4 + M.REV.gather[2] * pixel, v1.chargeT, ((skill.releaseFrame or 4) - 1) * (skill.animationSpeed or 0.1), pixel)

		return
	end

	local spectralRushWraith = require("src.game.unit_abilities").spectral_rush.wraith(unit)

	if spectralRushWraith then
		if M.huskOn(spectralRushWraith.t or 0) then
			M.drawHuskSprite(img, a1, a2, a3, a4, a5, a6, a7)
		end

		return
	end

	local spectralRushRim = unit and unit._spectralRushRim
	local v5 = spectralRushRim and not spectralRushRim.finished and spectralRushRim.mergeT and M.rimColor((spectralRushRim.t or 0) - spectralRushRim.mergeT)

	if v5 then
		M.drawRimSprite(img, a1, a2, a3, a4, a5, a6, a7, v5)
	end
end

return M
