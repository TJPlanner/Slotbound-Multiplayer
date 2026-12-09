-- Submodule: src.ui.effects.chain_spear

local M = setmetatable({}, {
	__index = function(a1, a2)
		return require("src.game.projectiles").chain_spear[a2]
	end
})
local floor = math.floor
local max = math.max
local min = math.min
local abs = math.abs
local sqrt = math.sqrt
local atan2 = math.atan2
local cos = math.cos
local sin = math.sin
local s1 = {
	{
		0.169,
		0.161,
		0.157
	},
	{
		0.216,
		0.216,
		0.341
	},
	{
		0.31,
		0.31,
		0.467
	},
	{
		0.467,
		0.467,
		0.592
	}
}

M.STEEL = s1

local s2 = {}
local s3

function M.geo(self)
	return self and self.geo or M.GEO
end

function M.useSheet(a1, a2)
	local img = love.graphics.newImage(a1)

	img:setFilter("nearest", "nearest")

	s2[a2 or M.SHEET] = {
		image = img,
		quads = {}
	}
end

function M.sheet(self)
	self = self or M.GEO

	local sheet = s2[self.sheet]

	if not sheet then
		local img = love.graphics.newImage(self.sheet)

		img:setFilter("nearest", "nearest")

		sheet = {
			image = img,
			quads = {}
		}
		s2[self.sheet] = sheet
	end

	local cut = sheet.quads[self.cut]

	if not cut then
		local imgW, imgH = sheet.image:getDimensions()

		cut = {
			love.graphics.newQuad(0, 0, 32, 32, imgW, imgH),
			love.graphics.newQuad(0, 0, self.cut, 32, imgW, imgH)
		}
		sheet.quads[self.cut] = cut
	end

	return sheet.image, cut[1], cut[2]
end

function M.density()
	local v1 = tonumber(rawget(_G, "__slotGameplayCanvasDensity"))

	if v1 and v1 > 0 then
		return v1
	end

	local prevCanvas = love.graphics.getCanvas()

	return prevCanvas and prevCanvas.getDPIScale and prevCanvas:getDPIScale() or 1
end

function M.stuck(self)
	return self.state == "bite" or self.state == "drag"
end

function M.pose(self)
	local v1 = (self.dirX or 1) < 0 and -1 or 1
	local angle = atan2((self.dirY or 0) * v1, (self.dirX or 1) * v1)

	if abs(angle) < math.rad(8) then
		angle = 0
	end

	local cosA = cos(angle)
	local sinA = sin(angle)

	return angle, v1, cosA * v1, sinA * v1, -sinA, cosA
end

function M.at(self, a1, a2, a3, a4)
	local v1, v2, v3, v4, v5, v6 = M.pose(self)
	local pixel = self.pixel or 2

	return (a3 or self.x) + (v3 * a1 + v5 * a2) * pixel, (a4 or self.y) + (v4 * a1 + v6 * a2) * pixel
end

function M.chainEnd(a1)
	local v1 = M.geo(a1)

	return M.at(a1, v1.chainX - v1.cut, 0)
end

function M.tip(a1)
	local v1 = M.geo(a1)

	return M.at(a1, (M.stuck(a1) and v1.cut or v1.tip) - v1.cut, 0)
end

function M.feet(self)
	local v1 = self.x - (self.stuckX or 0)
	local v2 = self.y - (self.stuckY or 0)
	local v3 = self.target and require("src.game.unit_abilities").chain_spear.dragLift(self.target, self.pixel or 2) or 0

	return v1, v2 + (self.footDY or 14) + v3
end

local function fn1()
	if s3 == nil then
		local ok, res = pcall(love.graphics.newShader, "      vec4 effect(vec4 color, Image tex, vec2 uv, vec2 sc) {\n        return vec4(color.rgb, color.a * step(0.5, Texel(tex, uv).a));\n      }")

		s3 = ok and res or false
	end

	return s3 or nil
end

function M.drawSpear(self, a1, a2, a3, a4)
	local lg = love.graphics
	local v1 = M.geo(self)
	local v2, v3, v4 = M.sheet(v1)
	local v5, v6 = M.pose(self)

	a2, a3 = a2 or self.x, a3 or self.y

	if v5 == 0 then
		local v7 = M.density()

		a2, a3 = floor(a2 * v7 + 0.5) / v7, floor(a3 * v7 + 0.5) / v7
	end

	local v8 = a1 and fn1()

	if v8 then
		lg.setShader(v8)
	end

	if a1 then
		lg.setColor(a1[1], a1[2], a1[3], 1)
	else
		lg.setColor(1, 1, 1, 1)
	end

	local pixel = self.pixel or 2

	lg.draw(v2, M.stuck(self) and not a4 and v4 or v3, a2, a3, v5, pixel * v6, pixel, v1.cut, v1.row)

	if v8 then
		lg.setShader()
	end
end

function M.sag(self)
	local hx = self.hx or self.x
	local hy = self.hy or self.y
	local v1, v2 = M.chainEnd(self)
	local v3 = sqrt((v1 - hx)^2 + (v2 - hy)^2)
	local v4 = min(14, v3 * 0.11)
	local v5 = (self.t or 0) - (self.stateT or 0)

	if self.state == "flight" then
		return v4
	end

	if self.state == "bite" then
		if v5 < 0.06 then
			return v4 * (1 - v5 / 0.06)
		end

		return 3 * sin((v5 - 0.06) * 70) * math.exp(-(v5 - 0.06) * 14)
	end

	if self.state == "drag" then
		return 0
	end

	return v4 * min(1, v5 / 0.1)
end

function M.chainCells(self)
	local pixel = self.pixel or 2
	local v1, v2 = M.chainEnd(self)
	local hx = self.hx or v1
	local hy = self.hy or v2
	local v3 = sqrt((hx - v1)^2 + (hy - v2)^2)
	local v4 = max(1, math.ceil(v3 / pixel * 2))
	local v5 = M.sag(self)
	local list = {}
	local v6
	local v7

	for i = 0, v4 do
		local v8 = i / v4
		local v9 = v1 + (hx - v1) * v8
		local v10 = v2 + (hy - v2) * v8 + v5 * 4 * v8 * (1 - v8)
		local v11 = floor(v9 / pixel + 0.5)
		local v12 = floor(v10 / pixel + 0.5)

		if v11 ~= v6 or v12 ~= v7 then
			local v13 = 0
			local v14 = 1

			if abs(hy - v2) > abs(hx - v1) then
				v13, v14 = 1, 0
			end

			list[#list + 1] = {
				v11,
				v12,
				#list,
				v13,
				v14
			}
			v6, v7 = v11, v12
		end
	end

	return list
end

M.LINK = 6

function M.drawChain(self, a1, fn)
	local lg = love.graphics
	local pixel = self.pixel or 2

	a1 = a1 or {
		s1[4],
		s1[2],
		s1[3]
	}

	for i, chainCell in ipairs(M.chainCells(self)) do
		local v1 = chainCell[1]
		local v2 = chainCell[2]
		local v3 = chainCell[3]
		local v4 = fn and fn(v3)

		if v3 % M.LINK ~= M.LINK - 1 then
			v4 = v4 or a1[3]
		else
			local v5 = a1[1]

			lg.setColor(v5[1], v5[2], v5[3], 1)
			lg.rectangle("fill", (v1 + chainCell[4]) * pixel, (v2 + chainCell[5]) * pixel, pixel, pixel)
			lg.rectangle("fill", (v1 - chainCell[4]) * pixel, (v2 - chainCell[5]) * pixel, pixel, pixel)

			v4 = v4 or a1[2]
		end

		lg.setColor(v4[1], v4[2], v4[3], 1)
		lg.rectangle("fill", v1 * pixel, v2 * pixel, pixel, pixel)
	end
end

function M.drawPlain(self)
	if self.finished then
		return
	end

	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")
	M.drawChain(self)
	M.drawSpear(self)
	lg.pop()
end

local s4 = {
	v3 = {
		0.576,
		0.263,
		0.851
	},
	v4 = {
		0.682,
		0.384,
		0.941
	},
	v5 = {
		0.776,
		0.553,
		0.969
	},
	v6 = {
		0.875,
		0.741,
		0.988
	},
	white = {
		1,
		1,
		1
	}
}

M.ABYSS = s4

local s5 = math.pi * 2

local function fn2(a1, pixel)
	return floor(a1 / pixel + 0.5)
end

local function fn3(lg, a1, a2, pixel, a3)
	if a3 then
		lg.setColor(a3[1], a3[2], a3[3], 1)
	end

	lg.rectangle("fill", a1 * pixel, a2 * pixel, pixel, pixel)
end

local function fn4(lg, a1, a2, a3, pixel, a4, a5, a6)
	local v1 = fn2(a1, pixel)
	local v2 = fn2(a2, pixel)
	local v3 = floor(a3 / 3)

	for i = 1, a3 do
		local v4 = i == a3 and a6 or a5

		lg.setColor(v4[1], v4[2], v4[3], 1)
		fn3(lg, v1 + i, v2, pixel)
		fn3(lg, v1 - i, v2, pixel)
		fn3(lg, v1, v2 + i, pixel)
		fn3(lg, v1, v2 - i, pixel)

		if i <= v3 then
			for j = -1, 1, 2 do
				fn3(lg, v1 + i, v2 + j, pixel)
				fn3(lg, v1 - i, v2 + j, pixel)
				fn3(lg, v1 + j, v2 + i, pixel)
				fn3(lg, v1 + j, v2 - i, pixel)
			end
		end
	end

	fn3(lg, v1, v2, pixel, a4)

	if v3 > 0 then
		for k = -1, 1, 2 do
			fn3(lg, v1 + k, v2, pixel)
			fn3(lg, v1, v2 + k, pixel)
		end
	end
end

local function fn5(a1, a2, a3)
	return function(a4)
		if abs(a4 - a1) <= a2 then
			return a3
		end
	end
end

function M.drawAbyss(self)
	if self.finished then
		return
	end

	local lg = love.graphics
	local pixel = self.pixel or 2
	local v1 = (self.t or 0) - (self.stateT or 0)

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	local v2 = #M.chainCells(self)
	local fn

	if self.state == "flight" then
		fn = fn5(v2 * (1 - (self.t or 0) * 3 % 1), 1, s4.v6)

		for i = -3, 3, 6 do
			for j = 2, 6 do
				local v3, v4 = M.at(self, -j * 2, i)

				fn3(lg, fn2(v3, pixel), fn2(v4, pixel), pixel, j < 4 and s4.v5 or s4.v3)
			end
		end
	elseif self.state == "bite" and v1 < 0.05 then
		function fn()
			return s4.v6
		end
	elseif self.state == "drag" then
		fn = fn5(v1 % 0.12 / 0.12 * v2, 1, s4.v5)
	end

	M.drawChain(self, {
		s4.v4,
		s1[2],
		s1[3]
	}, fn)
	M.drawSpear(self)

	if self.state == "bite" or self.state == "drag" and v1 < 0.1 then
		local v5 = self.state == "bite" and v1 or v1 + M.BITE
		local v6 = ({
			3,
			6,
			8,
			6,
			4,
			2
		})[floor(v5 / 0.04) + 1]

		if v6 then
			fn4(lg, self.x, self.y, v6, pixel, s4.white, s4.v6, s4.v4)
		end

		if v5 < 0.3 then
			for k = 1, 6 do
				local v7 = (k - 3.5) * 0.45 + ((self.dirX or 1) < 0 and math.pi or 0)
				local v8 = 6 + v5 * 140

				fn3(lg, fn2(self.x + cos(v7) * v8, pixel), fn2(self.y + sin(v7) * v8 * 0.8 + 60 * v5 * v5, pixel), pixel, k % 2 == 0 and s4.v6 or s4.v4)
			end
		end
	end

	if self.state == "drag" then
		local v9, v10 = M.feet(self)

		for i2 = 0, 2 do
			local v11 = (v1 + i2 * 0.06) % 0.18
			local v12 = v9 - (self.dirX or 1) * (4 + v11 * 60) * (i2 % 2 == 0 and 1 or 1.4)

			fn3(lg, fn2(v12, pixel), fn2(v10 - 2 - v11 * 30 - i2 * 2, pixel), pixel, v11 < 0.09 and s4.v5 or s4.v3)
		end
	elseif self.state == "retract" and self.hitT and v1 < 0.2 then
		for i3 = 1, 3 do
			local v13, v14 = M.at(self, 2 + i3 * 2, (i3 - 2) * 3)

			fn3(lg, fn2(v13, pixel), fn2(v14 + v1 * 60, pixel), pixel, i3 == 2 and s4.white or s4.v5)
		end
	end

	lg.pop()
end

function M.drawAbyssGround(self)
	if self.finished or self.state ~= "retract" or not self.dragged or not self.restX then
		return
	end

	local v1 = (self.t or 0) - (self.stateT or 0)

	if v1 >= 0.24 then
		return
	end

	local lg = love.graphics
	local pixel = self.pixel or 2

	lg.push("all")
	lg.setShader()

	local v2 = floor(v1 / 0.06)
	local v3 = 5 + v2 * 3
	local v4 = fn2(self.restX, pixel)
	local v5 = fn2(self.restY, pixel)
	local v6 = v2 < 2 and s4.v5 or s4.v3

	lg.setColor(v6[1], v6[2], v6[3], 1)

	for i = -v3, v3 do
		local v7 = floor(sqrt(max(0, 1 - (i / v3)^2)) * v3 * 0.4 + 0.5)

		fn3(lg, v4 + i, v5 + v7, pixel)
		fn3(lg, v4 + i, v5 - v7, pixel)
	end

	lg.pop()
end

local s6 = 24
local s7 = 3
local s8 = {}

local function fn6(a1, a2)
	local v1 = a1 .. ":" .. a2
	local v2 = s8[v1]

	if v2 then
		return v2
	end

	local list = {}
	local seen = {}
	local v3 = max(24, math.ceil(s5 * a1 * 3))

	for i = 0, v3 - 1 do
		local v4 = i / v3 * s5
		local v5 = floor(cos(v4) * a1 + 0.5)
		local v6 = floor(sin(v4) * a1 * a2 + 0.5)
		local v7 = v5 * 1000 + v6

		if not seen[v7] then
			seen[v7] = true
			list[#list + 1] = {
				v5,
				v6
			}
		end
	end

	s8[v1] = list

	return list
end

local function fn7(lg, a1, a2, a3, pixel, a4, a5)
	local v1 = fn2(a1, pixel)
	local v2 = fn2(a2, pixel)

	lg.setColor(a4[1], a4[2], a4[3], 1)

	for i, item in ipairs(fn6(a3, a5 or 0.4)) do
		lg.rectangle("fill", (v1 + item[1]) * pixel, (v2 + item[2]) * pixel, pixel, pixel)
	end
end

local function fn8(a1, a2, a3, a4)
	return function(a5)
		if abs(a5 - a3) <= a2 or a4 and abs(a5 - a4) <= a2 then
			return a1
		end
	end
end

local function fn9(a1, a2, a3)
	local v1 = M.chainCells(a1)
	local list = {}
	local count = #v1

	for i, item in ipairs(v1) do
		local v2 = a2 * min(1, (i - 1) / 4, (count - i) / 4)

		for j = 0, 1 do
			local v3 = s5 * (i / s6) + a3 + j * math.pi
			local v4 = floor(sin(v3) * v2 + 0.5)

			list[#list + 1] = {
				item[1] + item[4] * v4,
				item[2] + item[5] * v4,
				cos(v3) > 0,
				i
			}
		end
	end

	return list
end

M.coil = fn9

function M.drawWraith(self)
	if self.finished then
		return
	end

	local lg = love.graphics
	local pixel = self.pixel or 2
	local v1 = (self.t or 0) - (self.stateT or 0)

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	local v2 = #M.chainCells(self)
	local v3 = s7
	local v4 = (self.t or 0) * 10
	local v5

	if self.state == "bite" then
		v3 = v1 < 0.05 and s7 * (1 - v1 / 0.05) or s7 * min(1, (v1 - 0.05) / 0.06) * (1 + 0.5 * sin((v1 - 0.05) * 60))
	elseif self.state == "drag" then
		v4 = (self.t or 0) * 26

		local v6 = v1 % 0.12 / 0.12

		v5 = fn8(s4.white, 1, v6 * v2, (v6 + 0.5) % 1 * v2)
	end

	local fn

	if self.state == "flight" then
		fn = fn8(s4.v6, 1, v2 * (1 - (self.t or 0) * 3 % 1))

		for i = -4, 4, 8 do
			for j = 4, 14 do
				local v7, v8 = M.at(self, -j, i)

				fn3(lg, fn2(v7, pixel), fn2(v8, pixel), pixel, j < 7 and s4.v6 or s4.v4)
			end
		end
	elseif self.state == "bite" and v1 < 0.06 then
		local v9 = v1 < 0.03 and s4.white or s4.v6

		function fn()
			return v9
		end
	end

	M.drawChain(self, {
		s4.v5,
		s1[2],
		s1[3]
	}, fn)

	if self.state ~= "retract" then
		for k, item in ipairs(fn9(self, v3, v4)) do
			if item[3] then
				fn3(lg, item[1], item[2], pixel, v5 and v5(item[4]) or k % 2 == 1 and s4.v6 or s4.v5)
			end
		end
	elseif self.hitT and v1 < 0.26 then
		for i2, item2 in ipairs(fn9(self, s7 + v1 * 20, (self.t or 0) * 10)) do
			if item2[3] and i2 % 3 == 0 then
				local v10 = i2 % 2 == 0 and 1 or -1

				fn3(lg, item2[1], item2[2] + floor(v10 * v1 * 12 + v1 * v1 * 70 + 0.5), pixel, s4.v6)
			end
		end
	end

	if self.state == "flight" then
		local v11 = ({
			3,
			5,
			4,
			2
		})[floor((self.t or 0) / 0.03) + 1]

		if v11 then
			fn4(lg, self.hx, self.hy, v11, pixel, s4.white, s4.v6, s4.v5)
		end
	end

	M.drawSpear(self)

	local v12 = self.state == "bite" and v1 or self.state == "drag" and v1 + M.BITE or nil

	if v12 and v12 < 0.2 then
		local v13 = floor(v12 / 0.04)

		if v13 < 4 then
			fn7(lg, self.x, self.y, 3 + v13 * 3, pixel, v13 < 1 and s4.white or v13 < 3 and s4.v6 or s4.v4, 1)
		end

		if v12 < 0.08 then
			fn4(lg, self.x, self.y, v12 < 0.04 and 6 or 3, pixel, s4.white, s4.v6, s4.v5)
		end
	end

	if self.state == "drag" then
		local v14, v15 = M.feet(self)

		for i3 = 0, 2 do
			local v16 = (v1 + i3 * 0.06) % 0.18
			local v17 = v14 - (self.dirX or 1) * (4 + v16 * 60) * (i3 % 2 == 0 and 1 or 1.4)

			fn3(lg, fn2(v17, pixel), fn2(v15 - 2 - v16 * 30 - i3 * 2, pixel), pixel, v16 < 0.09 and s4.v5 or s4.v3)
		end
	elseif self.state == "retract" and self.hitT and v1 < 0.2 then
		for i4 = 1, 3 do
			local v18, v19 = M.at(self, 2 + i4 * 2, (i4 - 2) * 3)

			fn3(lg, fn2(v18, pixel), fn2(v19 + v1 * 60, pixel), pixel, i4 == 2 and s4.white or s4.v5)
		end
	end

	lg.pop()
end

function M.drawWraithGround(self)
	if self.finished or self.state ~= "retract" or not self.dragged or not self.restX then
		return
	end

	local v1 = (self.t or 0) - (self.stateT or 0)
	local v2 = floor(v1 / 0.05)

	if v2 >= 5 then
		return
	end

	local lg = love.graphics
	local pixel = self.pixel or 2

	lg.push("all")
	lg.setShader()
	fn7(lg, self.restX, self.restY, 6 + v2 * 3, pixel, v2 < 2 and s4.v6 or v2 < 4 and s4.v5 or s4.v3)

	if v2 >= 1 and v2 < 4 then
		fn7(lg, self.restX, self.restY, 3 + v2 * 2, pixel, s4.v4)
	end

	lg.pop()
end

function M.draw(self)
	if self.style == "execution" then
		return M.drawWraith(self)
	end

	return M.drawAbyss(self)
end

function M.drawGround(self)
	if self.style == "execution" then
		return M.drawWraithGround(self)
	end

	return M.drawAbyssGround(self)
end

local function fn10(a1)
	M.drawGround(a1.fx)
end

function M.appendDepthEntries(bf, a1, a2, fn)
	for i, item in ipairs(bf and bf.vfx or {}) do
		if item.kind == "chain_spear" and not item.finished and item.state == "retract" and item.dragged then
			item._groundPart = item._groundPart or {
				opaqueDepthY = -1000000000,
				depthY = -1000000000,
				fx = item,
				drawDepthPart = fn10
			}
			a2 = a2 + 1

			fn(bf, a1, a2, -1000000000, "vfx", item._groundPart)
		end
	end

	return a2
end

return M
