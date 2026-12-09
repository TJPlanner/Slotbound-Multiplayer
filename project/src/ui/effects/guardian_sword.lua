-- Submodule: src.ui.effects.guardian_sword

local abyssal_ray = require("src.ui.effects.abyssal_ray")
local moon_bolt = require("src.ui.effects.moon_bolt")
local shadow_step = require("src.ui.effects.shadow_step")
local white_wave = require("src.ui.effects.white_wave")

local M = {}
local floor = math.floor
local max = math.max
local min = math.min
local sin = math.sin
local cos = math.cos
local abs = math.abs
local sqrt = math.sqrt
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
	cream = fn1(255, 251, 180),
	gold = fn1(253, 226, 103),
	pale = fn1(255, 243, 186),
	cyan = fn1(161, 223, 252),
	ice = fn1(210, 255, 253),
	blue = fn1(91, 144, 238),
	navy = fn1(46, 73, 159),
	bronze = fn1(189, 135, 71),
	ink = fn1(43, 41, 40)
}

M.P = s2

local function fn2()
	return white_wave.HUES
end

local function fn3()
	return require("src.game.unit_abilities").guardian_swordfall
end

local function fn4()
	return require("src.game.projectiles").guardian_sword
end

local function fn5()
	return abyssal_ray
end

local function fn6(a1)
	a1 = max(0, min(1, a1))

	return a1 * a1 * (3 - 2 * a1)
end

local function fn7(a1)
	a1 = max(0, min(1, a1))

	return 1 - (1 - a1)^3
end

local function fn8(a1)
	local sinA = sin(a1 * 12.9898 + 78.233) * 43758.5453

	return sinA - floor(sinA)
end

local function fn9(a1, a2)
	return a2[max(1, min(#a2, floor(max(0, a1) * #a2) + 1))]
end

local function fn10(fx)
	return fx.style or "prism"
end

local function fn11(elapsed, a1)
	local v1 = fn2()

	return v1[floor((elapsed or 0) / (a1 or 0.07)) % #v1 + 1]
end

local s3 = {}

function M.useSheet(self, a1)
	a1 = a1 or fn4().SHEET

	local img = love.graphics.newImage(self)

	img:setFilter("nearest", "nearest")

	local v1 = self:clone()

	v1:mapPixel(function(a2, a3, a4, a5, a6, a7)
		return 1, 1, 1, a7
	end)

	local img2 = love.graphics.newImage(v1)

	img2:setFilter("nearest", "nearest")
	fn4().useSheet(a1, self)

	s3[a1] = {
		image = img,
		white = img2,
		quads = {},
		w = self:getWidth(),
		h = self:getHeight()
	}
end

function M.sheet(a1)
	a1 = a1 or fn4().SHEET

	if s3[a1] == nil and not pcall(function()
		M.useSheet(love.image.newImageData(a1), a1)
	end) then
		s3[a1] = false
	end

	return s3[a1] or nil
end

local s4

local function fn12()
	if s4 == nil then
		local ok, res = pcall(function()
			local imgData = love.image.newImageData(64, 64)

			imgData:mapPixel(function(a1, a2)
				local v1 = (a1 + 0.5) / 32 - 1
				local v2 = (a2 + 0.5) / 32 - 1
				local dist = sqrt(v1 * v1 + v2 * v2)

				return 1, 1, 1, max(0, min(1, math.exp(-dist * dist * 3.2) - 0.04))
			end)

			local img = love.graphics.newImage(imgData)

			img:setFilter("linear", "linear")

			return img
		end)

		s4 = ok and res or false
	end

	return s4 or nil
end

local function fn13(lg, a1, footY, a2, a3, a4, a5)
	local v1 = fn12()

	if not v1 or a5 <= 0 then
		return
	end

	lg.setBlendMode("add", "alphamultiply")
	lg.setColor(a4[1], a4[2], a4[3], a5)
	lg.draw(v1, a1, footY, 0, a2 / 64, a3 / 64, 32, 32)
	lg.setBlendMode("alpha", "alphamultiply")
end

local s5 = {}

local function fn14(a1)
	a1 = a1 or fn4().SHEET

	if s5[a1] then
		return s5[a1]
	end

	local v1 = fn4().cells(a1)

	if not v1 then
		return {}
	end

	local v2 = {}
	local seen = {}
	local list3 = {}

	for k, item in ipairs(v1) do
		v2[item[2] * 64 + item[1]] = true
	end

	for i2, item2 in ipairs(v1) do
		for i3, item3 in ipairs({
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
		}) do
			local v3 = (item2[2] + item3[2]) * 64 + item2[1] + item3[1]

			if not v2[v3] and not seen[v3] then
				seen[v3] = true
				list3[#list3 + 1] = {
					item2[1] + item3[1],
					item2[2] + item3[2]
				}
			end
		end
	end

	s5[a1] = list3

	return list3
end

local function fn15(lg, fx, a1, a2, a3, a4)
	local v1, v2, v3 = fn4().frame(fx, fx.x, fx.footY, a2)

	lg.setColor(a3[1], a3[2], a3[3], a4 or 1)

	for k, item in ipairs(a1) do
		local v4 = v2 + item[2] * v3

		if v4 + v3 <= fx.footY + 1e-06 then
			lg.rectangle("fill", v1 + item[1] * v3, v4, v3, v3)
		end
	end
end

function M.drawSword(lg, fx, a1, a2, a3, a4)
	local v1 = M.sheet(fx.sheet)

	if not v1 or a2 <= 0 and (not a4 or not (a4 > 0)) then
		return
	end

	local v2, v3, v4 = fn4().frame(fx, fx.x, fx.footY, a1)
	local v5 = min(fn4().FH, floor((fx.footY - v3) / v4 + 1e-06))

	if v5 <= 0 then
		return
	end

	v1.quads[v5] = v1.quads[v5] or love.graphics.newQuad(0, 0, fn4().FW, v5, v1.w, v1.h)

	lg.setColor(1, 1, 1, a2)
	lg.draw(v1.image, v1.quads[v5], v2, v3, 0, v4, v4)

	if a3 and a3 > 0 then
		lg.setColor(1, 1, 1, a2 * min(1, a3))
		lg.draw(v1.white, v1.quads[v5], v2, v3, 0, v4, v4)
	end

	if a4 and a4 > 0 then
		lg.setBlendMode("add", "alphamultiply")
		lg.setColor(1, 1, 1, min(1, a4))
		lg.draw(v1.white, v1.quads[v5], v2, v3, 0, v4, v4)
		lg.setBlendMode("alpha", "alphamultiply")
	end
end

local function fn16(elapsed, APPEAR)
	if elapsed < APPEAR * 0.15 then
		return 0, 0
	end

	return fn6((elapsed - APPEAR * 0.3) / (APPEAR * 0.7)), 1 - fn6((elapsed - APPEAR * 0.55) / (APPEAR * 0.45)) * 0.7
end

function M.lift(self)
	local elapsed = self.t or 0
	local APPEAR = fn3().APPEAR
	local FALL = fn3().FALL
	local sky = self.sky or fn3().FALL_H

	if elapsed < APPEAR then
		return sky + (1 - elapsed / APPEAR) * 6
	end

	if elapsed < APPEAR + FALL then
		local v1 = (elapsed - APPEAR) / FALL

		return sky * (1 - v1 * v1)
	end

	return 0
end

local function fn17(fx)
	return (fx.t or 0) - fn3().landAt()
end

local function fn18(fx)
	return (fx.t or 0) - (fx.endT or 0)
end

local function fn19(fx, a1, a2, a3)
	local v1, v2, v3 = fn4().frame(fx, fx.x, fx.footY, a3 or 0)

	return v1 + (a1 + 0.5) * v3, v2 + (a2 + 0.5) * v3
end

local function fn20(fx)
	return fn19(fx, 15, 18)
end

local function fn21(fx, a1)
	return fn19(fx, 15, 10, a1)
end

local function fn22(lg, a1, footY, pixel, a2, a3, a4, a5, a6)
	if a2 < 1 then
		return
	end

	local v1 = moon_bolt.grid(a1, footY, pixel)

	fn5().color(a4, a5)
	fn5().ring(lg, v1, 0, 0, floor(a2 + 0.5), a3, nil, a6 or 0.4)
end

local function fn23(lg, a1, footY, pixel, a2, a3, a4, a5)
	a2, a3 = floor(a2 + 0.5), max(1, floor(a3 + 0.5))

	if a2 < 1 then
		return
	end

	local v1 = moon_bolt.grid(a1, footY, pixel)

	lg.setBlendMode("add", "alphamultiply")
	fn5().color(a4, a5)

	for k = -a3, a3 do
		local v2 = floor(a2 * sqrt(max(0, 1 - (k / (a3 + 0.5))^2)) + 0.5)

		lg.rectangle("fill", v1.ox + (-v2 - 0.5) * pixel, v1.oy + (k - 0.5) * pixel, (2 * v2 + 1) * pixel, pixel)
	end

	lg.setBlendMode("alpha", "alphamultiply")
end

local function fn24(lg, a1, a2, pixel, a3, a4, a5, a6, a7)
	local v1 = moon_bolt.grid(a1, a2, pixel)

	fn5().color(a5, a7)

	for k = 1, a3 do
		fn5().cell(lg, v1, k, 0)
		fn5().cell(lg, v1, -k, 0)
		fn5().cell(lg, v1, 0, k)
		fn5().cell(lg, v1, 0, -k)
	end

	for i2 = 1, a4 or 0 do
		fn5().cell(lg, v1, i2, i2)
		fn5().cell(lg, v1, -i2, i2)
		fn5().cell(lg, v1, i2, -i2)
		fn5().cell(lg, v1, -i2, -i2)
	end

	fn5().color(a6, a7)
	fn5().cell(lg, v1, 0, 0)

	if a3 >= 3 then
		fn5().cell(lg, v1, 1, 0)
		fn5().cell(lg, v1, -1, 0)
		fn5().cell(lg, v1, 0, 1)
		fn5().cell(lg, v1, 0, -1)
	end
end

local function fn25(lg, a1, a2, pixel, a3, a4, a5, a6, a7, a8, a9)
	if a3 < 0 or a4 <= a3 then
		return
	end

	local v1 = a3 / a4

	for k = 1, a5 do
		local v2 = -math.pi / 2 + (fn8(a6 + k) - 0.5) * 2.6

		if a9 then
			v2 = v2 + a9 * 0.35
		end

		local v3 = (a8 or 90) * (0.55 + 0.6 * fn8(a6 + k * 7))
		local cosA = cos(v2) * v3 * a3
		local sinA = sin(v2) * v3 * a3 + 160 * a3 * a3
		local v4 = k % 3 == 0 and 1 or 2
		local v5 = a7[(k - 1) % #a7 + 1]
		local v6 = 1 - v1 * v1
		local v7 = moon_bolt.grid(a1 + cosA, a2 + sinA, pixel)

		fn5().color(v5, v6)

		for i2 = 0, v4 - 1 do
			for i3 = 0, k % 2 == 0 and 0 or 1 do
				fn5().cell(lg, v7, i2, i3)
			end
		end
	end
end

local function fn26(lg, a1, a2, pixel, a3)
	if a2 < 0 or a3 <= a2 then
		return
	end

	local v1 = a2 / a3

	for k, item in ipairs(a1 or {}) do
		local v2 = max(1, floor(4 * (1 - v1) + 0.5))

		fn24(lg, item.x, item.y, pixel, v2, v2 > 2 and 1 or 0, a2 < 0.08 and s2.white or s2.cream, s2.white, 1 - v1 * v1)
	end
end

local function fn27(lg, a1, footY, skyY, pixel, a2, a3, a4, a5, a6)
	if a2 < 1 or footY <= skyY then
		return
	end

	local v1 = moon_bolt.grid(a1, footY, pixel)
	local v2 = -floor((a2 - 1) / 2)

	lg.setBlendMode("add", "alphamultiply")

	for k = v2, v2 + a2 - 1 do
		local v3 = k == 0 and a3 or abs(k) == 1 and a2 > 3 and a4 or a5

		fn5().color(v3, a6)
		lg.rectangle("fill", v1.ox + (k - 0.5) * pixel, skyY, pixel, footY - skyY)
	end

	lg.setBlendMode("alpha", "alphamultiply")
end

local s6 = {
	grail_heaven = true,
	grail_meteor = true
}
local s7 = {
	royal = fn1(38, 78, 197),
	sky = fn1(154, 210, 255)
}
local s8 = {}

local function fn28(unit)
	local pose = unit.pose
	local v1 = pose and shadow_step.mask(pose)

	if not v1 or v1.bottom < 0 then
		return nil
	end

	local v2 = 0
	local v3 = 0
	local v4 = 0
	local v5 = 0
	local v6 = 0

	for k, cell in ipairs(v1.cells) do
		if cell.r == v1.top then
			v2, v3 = v2 + cell.c, v3 + 1
		end

		if cell.r <= v1.top + 8 then
			v4, v5, v6 = v4 + cell.c, v5 + cell.r, v6 + 1
		end
	end

	local dx = pose.dx or 2
	local dy = pose.dy or 2

	return pose.x0 + (v2 / v3 + 0.5) * dx, pose.y0 + v1.top * dy, pose.x0 + (v4 / v6 + 0.5) * dx, pose.y0 + (v5 / v6 + 0.5) * dy, abs(dy)
end

local s9 = {
	holy = s2.cream,
	sigil = s2.gold,
	crystal = s2.ice
}

function M.drawCast(unit)
	if unit.finished then
		return
	end

	local lg = love.graphics
	local v1, v2, v3, v4, pixel = fn28(unit)

	if not v1 then
		return
	end

	local v5 = fn10(unit)

	lg.push("all")
	lg.setShader()

	if s6[v5] then
		s8.cast(lg, unit, v1, v2, v3, v4, pixel)
		lg.pop()

		return
	end

	if unit.state ~= "charge" then
		local v6 = (unit.t or 0) - (unit.releaseT or 0)
		local v7 = 0.24

		if v6 < v7 then
			local v8 = v6 / v7
			local skyY = v2 - (v2 - (unit.skyY or v2 - 240)) * fn7(v6 / 0.08)
			local v9 = v8 < 0.5 and 3 or 1
			local v10 = v5 == "prism" and fn11(unit.t) or s9[v5] or s2.cream

			fn27(lg, v1, v2 + pixel, skyY, pixel, v9, s2.white, s2.white, v10, 1 - v8 * v8)
			fn13(lg, v1, (v2 + skyY) * 0.5, 26, max(8, v2 - skyY), v5 == "prism" and v10 or s2.cyan, 0.35 * (1 - v8))

			if v6 < 0.16 then
				fn24(lg, v1, v2, pixel, v6 < 0.06 and 4 or 3, 1, v10, s2.white, 1)
			end
		end
	else
		local v11 = fn6(((unit.t or 0) - 0.14) / 0.26)

		fn13(lg, v3, v4, 44 * v11 + 8, 44 * v11 + 8, v5 == "prism" and fn11(unit.t, 0.09) or s2.cyan, 0.45 * v11)
		fn13(lg, v3, v4, 18 * v11 + 4, 18 * v11 + 4, s2.white, 0.5 * v11)
	end

	lg.pop()
end

local function fn29(lg, fx)
	local elapsed = fx.t or 0
	local pixel = fx.pixel or 2
	local v1 = fn10(fx)

	if elapsed < 0 then
		return
	end

	if s6[v1] then
		return s8.ground(lg, fx)
	end

	local v2 = fx.x
	local footY = fx.footY
	local v3 = fn17(fx)

	if v1 == "sigil" then
		local v4 = 10 * fn7(elapsed / 0.22)
		local v5 = 1
		local v6 = 0

		if v3 >= 0 and v3 < 0.14 then
			v6 = 1 - v3 / 0.14
		end

		if fx.state == "guard" then
			v5 = 0.62 + 0.12 * sin((v3 or 0) * 3)
		end

		if fx.state == "break" then
			local v7 = fn18(fx) / fn3().BREAK

			v4, v5, v6 = 10 + 6 * fn7(v7), 1 - v7, max(0, 1 - v7 * 4)
		end

		if fx.state == "fade" then
			local v8 = fn18(fx) / fn3().FADE

			v4, v5 = 10 * (1 - v8), 1 - v8
		end

		if v4 >= 1 and v5 > 0 then
			local v9 = v6 > 0.5 and s2.white or s2.gold

			fn22(lg, v2, footY, pixel, v4, 1, v9, v5, 0.38)
			fn22(lg, v2, footY, pixel, v4 * 0.7, 1, v6 > 0.5 and s2.white or s2.cream, v5 * 0.85, 0.38)

			local v10 = moon_bolt.grid(v2, footY, pixel)

			fn5().color(v6 > 0.5 and s2.white or s2.gold, v5)

			for k = 0, 5 do
				local v11 = elapsed * 0.6 + k * s1 / 6
				local v12 = v4 * 0.85
				local v13 = floor(cos(v11) * v12 + 0.5)
				local v14 = floor(sin(v11) * v12 * 0.38 + 0.5)

				fn5().cell(lg, v10, v13, v14)
				fn5().cell(lg, v10, v13 + 1, v14)
			end

			fn5().color(s2.cream, v5)
			fn5().cell(lg, v10, 0, 0)
		end

		if v3 >= 0 and v3 < 0.45 then
			local v15 = v3 / 0.45

			fn22(lg, v2, footY, pixel, 10 + 7 * fn7(v15), 1, fn9(v15, {
				s2.white,
				s2.gold,
				s2.cream
			}), 1 - v15, 0.38)
		end

		return
	end

	if fx.state == "fall" then
		local v16 = fn6(elapsed / fn3().landAt())

		if v1 == "prism" then
			fn22(lg, v2, footY, pixel, 2 + 5 * v16, 1, fn11(elapsed, 0.1), 0.8 * v16, 0.4)
		else
			fn22(lg, v2, footY, pixel, 2 + 5 * v16, 1, v1 == "crystal" and s2.ice or s2.cream, 0.85 * v16, 0.4)
		end
	end

	if v3 >= 0 and v3 < 0.45 then
		local v17 = v3 / 0.45
		local v18 = v1 == "prism" and fn9(v17, {
			s2.white,
			s2.cyan,
			s2.ice
		}) or v1 == "crystal" and fn9(v17, {
			s2.white,
			s2.ice,
			s2.cyan
		}) or fn9(v17, {
			s2.white,
			s2.gold,
			s2.cream,
			s2.cyan
		})

		fn22(lg, v2, footY, pixel, 5 + 11 * fn7(v17), v17 < 0.4 and 2 or 1, v18, 1 - v17 * v17, 0.4)
	end

	if v1 == "holy" and (fx.state == "guard" or fx.state == "fade") then
		local v19 = fx.state == "fade" and 1 - fn18(fx) / fn3().FADE or 1
		local v20 = 0.5 + 0.5 * sin(v3 * 3.2)

		fn23(lg, v2, footY, pixel, 7, 2.5, s2.cream, (0.26 + 0.08 * v20) * v19)
		fn23(lg, v2, footY, pixel, 4, 1.5, s2.white, (0.22 + 0.06 * v20) * v19)
	end

	if fx.state == "break" then
		local v21 = fn18(fx) / 0.4

		if v21 < 1 then
			fn22(lg, v2, footY, pixel, 4 + 9 * fn7(v21), 1, v1 == "prism" and fn11(fx.t) or s2.white, 1 - v21, 0.4)
		end
	end
end

function M.drawGround(bf)
	local vfx = bf and bf.vfx

	if not vfx or not vfx[1] then
		return
	end

	local lg

	for k, fx in ipairs(vfx) do
		if fx.kind == "guardian_sword" and not fx.finished then
			if not lg then
				lg = love.graphics

				lg.push("all")
				lg.setShader()
				lg.setBlendMode("alpha", "alphamultiply")
			end

			fn29(lg, fx)
		end
	end

	if lg then
		lg.pop()
	end
end

local s10 = {
	{
		-5,
		6,
		0
	},
	{
		5,
		7,
		0.03
	},
	{
		-8,
		4,
		0.06
	},
	{
		8,
		5,
		0.09
	}
}

local function fn30(lg, fx, a1, a2, a3)
	local pixel = fx.pixel or 2
	local v1 = fx.x + a1[1] * pixel
	local v2 = moon_bolt.grid(v1, fx.footY - pixel * 0.5, pixel)

	if a2 < 1 then
		return
	end

	for k = 0, a2 + 1 do
		local v3 = k < a2 - 1 and 1 or 0
		local v4 = -k

		fn5().color(s2.ink, 1)
		fn5().cell(lg, v2, -v3 - 1, v4)
		fn5().cell(lg, v2, v3 + 1, v4)
	end

	fn5().color(s2.ink, 1)
	fn5().cell(lg, v2, 0, -a2 - 2)

	for i2 = 0, a2 do
		local v5 = -i2

		if i2 < a2 - 1 then
			fn5().color(s2.ice, 1)
			fn5().cell(lg, v2, -1, v5)
			fn5().color(s2.cyan, 1)
			fn5().cell(lg, v2, 0, v5)
			fn5().color(s2.blue, 1)
			fn5().cell(lg, v2, 1, v5)
		else
			fn5().color(s2.white, 1)
			fn5().cell(lg, v2, 0, v5)
		end
	end

	if a3 then
		fn5().color(s2.white, 1)
		fn5().cell(lg, v2, -1, -a3)
		fn5().cell(lg, v2, 0, -a3)
	end
end

function M.drawStanding(fx)
	if fx.finished or (fx.t or 0) < 0 then
		return
	end

	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	local elapsed = fx.t or 0
	local pixel = fx.pixel or 2
	local v1 = fn10(fx)

	if s6[v1] then
		s8.standing(lg, fx)
		lg.pop()

		return
	end

	local v2 = fn17(fx)
	local v3 = M.lift(fx)
	local APPEAR = fn3().APPEAR
	local v4 = fx.x
	local v5, v6 = fn21(fx, v3)

	if v1 == "holy" and v2 < 0.25 then
		local v7 = fn6(elapsed / 0.1)
		local v8 = v2 >= 0 and 1 - v2 / 0.25 or 1
		local v9 = v2 >= 0 and max(1, floor(5 * v8 + 0.5)) or 5
		local skyY = fx.skyY or fx.footY - 260
		local footY = fx.footY - (fx.footY - skyY) * (1 - v7)

		if v2 < 0 then
			footY = fx.footY
		end

		fn27(lg, v4, footY, skyY, pixel, v9, s2.white, s2.cream, s2.cyan, (v2 >= 0 and v8 or 1) * 0.5)
		fn13(lg, v4, (skyY + footY) * 0.5, 40, footY - skyY, s2.cyan, 0.22 * (v2 >= 0 and v8 or 1))
	end

	if v1 == "prism" and fx.state ~= "break" and v2 < 0.14 then
		local v10 = v2 >= 0 and 1 - v2 / 0.14 or fn6((elapsed - APPEAR * 0.5) / (APPEAR * 0.5))
		local v11 = 34
		local v12 = moon_bolt.grid(v4, v6 - 6 * pixel, pixel)
		local v13 = fn11(elapsed, 0.1)

		fn13(lg, v4, v6 - 6 * pixel - v11 * pixel * 0.5, 40, v11 * pixel, v13, 0.3 * v10)
		lg.setBlendMode("add", "alphamultiply")

		for k = 0, v11 do
			local v14 = max(1, floor(7 * (1 - k / v11) + 0.5))
			local v15 = (1 - (k / v11)^1.5) * v10
			local v16 = -floor((v14 - 1) / 2)

			for i2 = v16, v16 + v14 - 1 do
				local v17 = i2 == 0 and s2.white or abs(i2) == 1 and v14 >= 4 and s2.ice or v13

				fn5().color(v17, v15)
				fn5().cell(lg, v12, i2, -k)
			end
		end

		lg.setBlendMode("alpha", "alphamultiply")
	end

	if v1 == "crystal" and v2 < 0.18 and elapsed >= APPEAR * 0.5 then
		local v18 = v2 >= 0 and 1 - v2 / 0.18 or 1
		local v19 = moon_bolt.grid(v4, v6 - 6 * pixel, pixel)

		fn13(lg, v4, v6 - 6 * pixel - 14 * pixel, 20, 28 * pixel, s2.ice, 0.35 * v18)
		lg.setBlendMode("add", "alphamultiply")

		for i3 = 0, 28 do
			fn5().color(s2.white, (1 - i3 / 28) * v18)
			fn5().cell(lg, v19, 0, -i3)

			if i3 < 12 then
				fn5().color(s2.ice, (1 - i3 / 12) * v18 * 0.7)
				fn5().cell(lg, v19, -1, -i3)
				fn5().cell(lg, v19, 1, -i3)
			end
		end

		lg.setBlendMode("alpha", "alphamultiply")
	end

	if v1 == "sigil" then
		local sky = fx.sky or fn3().FALL_H
		local v20, v21 = fn4().frame(fx, fx.x, fx.footY, sky)
		local v22 = fn7(elapsed / 0.14) * (1 - fn6((elapsed - APPEAR - 0.05) / 0.2))

		if v22 > 0 then
			local footY2 = v21 + 2 * pixel

			fn13(lg, v4, footY2, 70 * v22, 26 * v22, s2.gold, 0.35)
			fn22(lg, v4, footY2, pixel, 10 * v22, 1, s2.gold, 1, 0.35)
			fn22(lg, v4, footY2, pixel, 7 * v22, 1, s2.cream, 0.9, 0.35)

			local v23 = moon_bolt.grid(v4, footY2, pixel)

			fn5().color(s2.gold, v22)

			for i4 = 0, 3 do
				local v24 = -elapsed * 0.9 + i4 * s1 / 4
				local v25 = floor(cos(v24) * 8.5 * v22 + 0.5)
				local v26 = floor(sin(v24) * 8.5 * v22 * 0.35 + 0.5)

				fn5().cell(lg, v23, v25, v26)
				fn5().cell(lg, v23, v25 + 1, v26)
			end
		end
	end

	if v1 == "crystal" and v2 >= 0 then
		for i5, item in ipairs(s10) do
			local v27 = fn6((v2 - item[3]) / 0.1)
			local v28 = item[2] * v27

			if fx.state == "fade" then
				v28 = v28 * (1 - fn6(fn18(fx) / fn3().FADE))
			end

			if fx.state == "break" then
				v28 = fn18(fx) < 0.06 and v28 or 0
			end

			local v29

			if fx.state == "guard" then
				local v30 = (v2 + i5 * 0.37) % 1.5

				if v30 < 0.3 then
					v29 = floor(v30 / 0.3 * item[2])
				end
			end

			if v28 >= 1 then
				fn30(lg, fx, item, floor(v28 + 0.5), v29)
			end
		end
	end

	local v31 = 1
	local v32 = 0
	local v33 = 0
	local v34 = 0

	if elapsed < APPEAR then
		v31, v34 = fn16(elapsed, APPEAR)
		v32 = 0.3
	elseif v2 < 0 then
		v32 = 0.3
	elseif v2 < 0.15 then
		v32 = 1 - v2 / 0.15
	end

	if fx.state == "break" then
		local v35 = fn18(fx)

		if v35 < 0.12 then
			v32 = 1
			v31 = 1 - v35 / 0.12
		else
			v31 = 0
		end
	elseif fx.state == "fade" then
		local v36 = fn18(fx) / fn3().FADE

		v31, v32, v33 = 1 - fn6(v36), v36, floor(4 * v36 + 0.5) * pixel
	end

	if v31 > 0 or v34 > 0 then
		local v37 = v1 == "prism" and fn11(elapsed, 0.45) or v1 == "sigil" and s2.gold or s2.cyan
		local v38, v39 = fn20(fx)
		local v40 = fx.state == "fall" and 0.4 or fx.state == "guard" and 0.22 + 0.06 * sin(v2 * 3.2) or 0.3

		fn13(lg, v38, v39 - v3 - v33, 34, 70, v37, v40 * v31)

		if v1 == "prism" and fx.state ~= "fall" then
			fn15(lg, fx, fn14(fx.sheet), v3 + v33, fn11(elapsed, 0.45), v31 * 0.85)
		end

		if v1 == "prism" and fx.state == "fall" then
			fn15(lg, fx, fn14(fx.sheet), v3, fn11(elapsed, 0.1), v31 * 0.7)
		end

		M.drawSword(lg, fx, v3 + v33, v31, v32, v34)
	end

	lg.pop()
end

local function fn31(a1)
	M.drawStanding(a1.fx)
end

function M.appendDepthEntries(bf, a1, a2, fn, a3)
	for k, item in ipairs(bf and bf.vfx or {}) do
		if item.kind == "guardian_sword" and not item.finished and (item.t or 0) >= 0 then
			local depthPart = item._depthPart or {
				fx = item,
				drawDepthPart = fn31
			}

			item._depthPart = depthPart
			depthPart.x, depthPart.depthY, depthPart.opaqueDepthY = item.x, item.footY - (a3 or 64) / 2 + 0.5, item.footY + 0.5
			a2 = a2 + 1

			fn(bf, a1, a2, depthPart.depthY, "vfx", depthPart)
		end
	end

	return a2
end

function M.draw(unit)
	if unit.kind == "guardian_swordfall" then
		return M.drawCast(unit)
	end

	if unit.finished or (unit.t or 0) < 0 then
		return
	end

	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	local elapsed = unit.t or 0
	local pixel = unit.pixel or 2
	local v1 = fn10(unit)

	if s6[v1] then
		s8.over(lg, unit)
		lg.pop()

		return
	end

	local v2 = fn17(unit)
	local v3 = unit.x
	local footY = unit.footY
	local v4 = (unit.k or 1) * 31 + floor(v3)

	if elapsed < fn3().APPEAR then
		local v5, v6 = fn21(unit, M.lift(unit))
		local v7 = elapsed / fn3().APPEAR

		if v1 == "prism" then
			fn24(lg, v5, v6 - 12 * pixel, pixel, v7 < 0.5 and 4 or 3, 1, fn11(elapsed), s2.white, 1 - v7 * 0.5)
		elseif v1 ~= "sigil" then
			fn24(lg, v5, v6 - 12 * pixel, pixel, v7 < 0.5 and 3 or 2, 0, v1 == "crystal" and s2.ice or s2.cream, s2.white, 1 - v7 * 0.5)
		end
	end

	if v2 >= 0 and v2 < 0.6 then
		local v8 = v2 / 0.3

		if v8 < 1 then
			if v1 == "prism" then
				local v9 = moon_bolt.grid(v3, footY - 3 * pixel, pixel)
				local v10 = floor(9 * (1 - v8 * 0.6) + 0.5)

				for k = 1, 8 do
					local v11 = (k - 1) * s1 / 8
					local v12 = floor(cos(v11) + 0.5)
					local v13 = floor(sin(v11) + 0.5)
					local v14 = fn2()[(k - 1) % #fn2() + 1]

					for i2 = 2, v10 - (k % 2 == 0 and 3 or 0) do
						fn5().color(i2 <= v10 * 0.5 and s2.white or v14, 1 - v8 * v8)
						fn5().cell(lg, v9, v12 * i2, v13 * i2)
					end
				end

				fn5().color(s2.white, 1 - v8)
				fn5().disc(lg, v9, 0, 0, v8 < 0.4 and 3 or 2)
			elseif v1 == "sigil" then
				local v15 = max(1, floor(7 * (1 - v8) + 0.5))
				local v16 = 44 * pixel * fn7(v8 * 2.5)

				fn27(lg, v3, footY, footY - v16, pixel, v15, s2.white, s2.cream, s2.gold, (1 - v8) * 0.9)
				fn13(lg, v3, footY - v16 * 0.5, 50, v16, s2.gold, 0.35 * (1 - v8))
				fn24(lg, v3, footY - 3 * pixel, pixel, v8 < 0.5 and 6 or 4, 2, s2.gold, s2.white, 1 - v8 * v8)
			else
				local v17 = floor((v1 == "crystal" and 6 or 8) * (1 - v8 * 0.5) + 0.5)

				fn24(lg, v3, footY - 3 * pixel, pixel, v17, floor(v17 / 2), v8 < 0.3 and s2.white or v1 == "crystal" and s2.ice or s2.gold, s2.white, 1 - v8 * v8)
				fn13(lg, v3, footY - 6 * pixel, 70 * (1 - v8 * 0.5), 36 * (1 - v8 * 0.5), v1 == "crystal" and s2.ice or s2.cream, 0.5 * (1 - v8))
			end
		end

		local v18 = v1 == "prism" and fn2() or v1 == "crystal" and {
			s2.white,
			s2.ice,
			s2.cyan,
			s2.blue
		} or v1 == "sigil" and {
			s2.white,
			s2.gold,
			s2.cream
		} or {
			s2.white,
			s2.gold,
			s2.cyan,
			s2.cream
		}

		fn25(lg, v3, footY - 2 * pixel, pixel, v2, 0.55, v1 == "crystal" and 8 or 6, v4, v18, 95, nil)
		fn26(lg, unit.hits, v2, pixel, 0.28)
	end

	if unit.state == "guard" and (v1 == "holy" or v1 == "sigil") then
		local v19 = {
			{
				11,
				10
			},
			{
				19,
				10
			},
			{
				15,
				3
			}
		}
		local v20 = v2 % 1.8
		local v21 = floor(v2 / 1.8) % 3 + 1

		if v20 < 0.3 then
			local v22, v23 = fn19(unit, v19[v21][1], v19[v21][2])

			fn24(lg, v22, v23, pixel, v20 < 0.1 and 2 or v20 < 0.2 and 3 or 1, 0, v1 == "sigil" and s2.gold or s2.cream, s2.white, 1)
		end
	end

	if unit.state == "break" then
		local v24 = fn18(unit)
		local v25, v26 = fn20(unit)

		if v24 < 0.28 then
			local v27 = v24 / 0.28
			local v28 = floor(7 * (1 - v27 * 0.5) + 0.5)

			fn24(lg, v25, v26, pixel, v28, floor(v28 / 2), v27 < 0.3 and s2.white or v1 == "prism" and fn11(unit.t) or v1 == "sigil" and s2.gold or s2.cyan, s2.white, 1 - v27 * v27)
			fn13(lg, v25, v26, 70, 90, v1 == "sigil" and s2.gold or s2.cyan, 0.45 * (1 - v27))
		end

		local v29 = v1 == "prism" and fn2() or v1 == "crystal" and {
			s2.white,
			s2.ice,
			s2.cyan,
			s2.blue,
			s2.navy
		} or v1 == "sigil" and {
			s2.white,
			s2.gold,
			s2.cream,
			s2.cyan
		} or {
			s2.white,
			s2.cyan,
			s2.ice,
			s2.gold
		}

		for i3 = 0, 3 do
			local v30, v31 = fn19(unit, 15, 6 + i3 * 6)

			fn25(lg, v30, v31, pixel, v24, 0.65, v1 == "crystal" and 5 or 3, v4 + i3 * 13, v29, 110, unit.side and -unit.side or nil)
		end

		if v1 == "crystal" then
			for i4, item in ipairs(s10) do
				fn25(lg, v3 + item[1] * pixel, footY - 3 * pixel, pixel, v24, 0.6, 3, v4 + 90 + i4 * 7, v29, 90, nil)
			end
		end

		fn26(lg, unit.breakHits, v24, pixel, 0.28)
	end

	lg.pop()
end

local function fn32(lg, a1, footY, pixel, a2, a3, a4, a5, a6, a7)
	if a2 < 1 or a3 <= 0 then
		return
	end

	a7 = a7 or 0.38

	local v1 = a4 > 0.5 and s2.white or s2.gold

	fn22(lg, a1, footY, pixel, a2, 1, v1, a3, a7)
	fn22(lg, a1, footY, pixel, a2 * 0.72, 1, a4 > 0.5 and s2.white or s7.sky, a3 * 0.85, a7)

	local v2 = moon_bolt.grid(a1, footY, pixel)

	fn5().color(v1, a3)

	for k = 0, a6 - 1 do
		local v3 = a5 + k * s1 / a6
		local v4 = floor(cos(v3) * a2 * 0.86 + 0.5)
		local v5 = floor(sin(v3) * a2 * 0.86 * a7 + 0.5)

		fn5().cell(lg, v2, v4, v5)
		fn5().cell(lg, v2, v4 + 1, v5)
	end

	fn5().color(a4 > 0.5 and s2.white or s2.cream, a3)
	fn5().cell(lg, v2, 0, 0)
	fn5().cell(lg, v2, -1, 0)
	fn5().cell(lg, v2, 1, 0)
end

local function fn33(lg, a1, a2, pixel, a3, a4, elapsed, a5)
	if a5 <= 0 then
		return
	end

	local v1 = moon_bolt.grid(a1, a2, pixel)
	local v2 = fn11(elapsed, 0.1)

	fn13(lg, a1, a2 - a3 * pixel * 0.5, (a4 + 8) * pixel * 2, a3 * pixel, v2, 0.32 * a5)
	lg.setBlendMode("add", "alphamultiply")

	for k = 0, a3 do
		local v3 = max(1, floor(a4 * (1 - k / a3) + 0.5))
		local v4 = (1 - (k / a3)^1.5) * a5
		local v5 = -floor((v3 - 1) / 2)

		for i2 = v5, v5 + v3 - 1 do
			local v6 = abs(i2)
			local v7 = v6 == 0 and s2.white or v6 == 1 and v3 >= 4 and s2.ice or v6 == 2 and v3 >= 7 and s2.gold or v2

			fn5().color(v7, v4)
			fn5().cell(lg, v1, i2, -k)
		end
	end

	lg.setBlendMode("alpha", "alphamultiply")
end

local function fn34(lg, a1, a2, pixel, a3, a4, a5, a6, a7)
	local v1 = moon_bolt.grid(a1, a2, pixel)

	for k, item in ipairs(a3) do
		local v2 = a6[(k - 1) % #a6 + 1]

		for i2 = a5, a4 do
			fn5().color(i2 <= a4 * 0.5 and s2.white or v2, a7)
			fn5().cell(lg, v1, floor(item[1] * i2 + 0.5), floor(item[2] * i2 + 0.5))
		end
	end
end

local list = {}

for i = 0, 7 do
	list[#list + 1] = {
		cos(i * s1 / 8),
		sin(i * s1 / 8)
	}
end

local list2 = {}

for j = 0, 3 do
	list2[#list2 + 1] = {
		cos(j * s1 / 4 + s1 / 16),
		sin(j * s1 / 4 + s1 / 16)
	}
end

local function fn35()
	local v1 = fn2()

	return {
		v1[1],
		s2.gold,
		v1[3],
		s2.white,
		v1[5],
		s2.gold,
		v1[2],
		s7.sky,
		v1[4],
		v1[6]
	}
end

function s8.cast(lg, unit, a1, a2, a3, a4, pixel)
	local elapsed = unit.t or 0

	if unit.state == "charge" then
		local v1 = fn6((elapsed - 0.04) / 0.36)

		fn13(lg, a3, a4, 64 * v1 + 10, 64 * v1 + 10, fn11(elapsed, 0.09), 0.5 * v1)
		fn13(lg, a3, a4, 26 * v1 + 6, 26 * v1 + 6, s2.white, 0.65 * v1)

		local v2 = 30 * (1 - v1) + 7

		for k = 0, 5 do
			local v3 = elapsed * 5 + k * s1 / 6

			fn24(lg, a3 + cos(v3) * v2, a4 + sin(v3) * v2 * 0.6, pixel, v1 > 0.6 and 2 or 1, 0, s2.gold, s2.white, (unit.t or 0) < 0.04 and 0 or 1)
		end

		return
	end

	local v4 = elapsed - (unit.releaseT or 0)
	local v5 = 0.32

	if v5 <= v4 then
		return
	end

	local v6 = v4 / v5
	local skyY = a2 - (a2 - (unit.skyY or a2 - 240)) * fn7(v4 / 0.08)
	local v7 = v6 < 0.45 and 5 or v6 < 0.75 and 3 or 1

	fn27(lg, a1, a2 + pixel, skyY, pixel, v7, s2.white, s2.gold, fn11(elapsed, 0.08), 1 - v6 * v6)
	fn13(lg, a1, (a2 + skyY) * 0.5, 44, max(8, a2 - skyY), fn11(elapsed, 0.08), 0.4 * (1 - v6))

	if v4 < 0.22 then
		local v8 = v4 / 0.22

		fn32(lg, a1, a2 - 2 * pixel, pixel, 5 + 9 * fn7(v8), 1 - v8 * v8, v8 < 0.2 and 1 or 0, elapsed * 2, 6, 0.35)
		fn24(lg, a1, a2, pixel, v4 < 0.08 and 6 or 4, 2, s2.gold, s2.white, 1)
	end
end

function s8.ground(lg, fx)
	local elapsed = fx.t or 0
	local pixel = fx.pixel or 2
	local v1 = fn10(fx)
	local v2 = fx.x
	local footY = fx.footY
	local v3 = fn17(fx)

	if v1 == "grail_meteor" then
		local v4 = 12 * fn7(elapsed / 0.25)
		local v5 = 1
		local v6 = 0

		if v3 >= 0 and v3 < 0.16 then
			v6 = 1 - v3 / 0.16
		end

		if fx.state == "guard" then
			v5 = 0.6 + 0.12 * sin(v3 * 3)
		end

		if fx.state == "break" then
			local v7 = fn18(fx) / fn3().BREAK

			v4, v5, v6 = 12 + 8 * fn7(v7), 1 - v7, max(0, 1 - v7 * 4)
		end

		if fx.state == "fade" then
			local v8 = fn18(fx) / fn3().FADE

			v4, v5 = 12 * (1 - v8), 1 - v8
		end

		if v6 > 0 then
			fn23(lg, v2, footY, pixel, 10, 3, s2.gold, 0.35 * v6)
		end

		fn32(lg, v2, footY, pixel, v4, v5, v6, elapsed * 0.6, 8)
	elseif fx.state == "fall" then
		local v9 = fn6(elapsed / fn3().landAt())

		fn22(lg, v2, footY, pixel, 2 + 6 * v9, 1, fn11(elapsed, 0.1), 0.85 * v9, 0.4)
	end

	if v3 >= 0 and v3 < 0.5 then
		local v10 = v3 / 0.5

		fn22(lg, v2, footY, pixel, 6 + 16 * fn7(v10), v10 < 0.4 and 2 or 1, fn9(v10, {
			s2.white,
			s2.gold,
			s7.sky,
			s2.cream
		}), 1 - v10 * v10, 0.4)
	end

	if fx.state == "break" then
		local v11 = fn18(fx) / 0.5

		if v11 < 1 then
			fn22(lg, v2, footY, pixel, 5 + 14 * fn7(v11), v11 < 0.3 and 2 or 1, v11 < 0.3 and s2.white or fn11(fx.t, 0.1), 1 - v11, 0.4)
		end
	end
end

function s8.standing(lg, fx)
	local elapsed = fx.t or 0
	local pixel = fx.pixel or 2
	local v1 = fn10(fx)
	local v2 = fn17(fx)
	local v3 = M.lift(fx)
	local APPEAR = fn3().APPEAR
	local v4 = fx.x
	local v5, v6 = fn21(fx, v3)

	if v1 == "grail_heaven" then
		local v7, v8 = fn4().frame(fx, fx.x, fx.footY, fx.sky or fn3().FALL_H)
		local v9 = fn7(elapsed / 0.16) * (1 - fn6((v2 + 0.04) / 0.24))

		if v9 > 0 then
			local footY = v8 + 2 * pixel

			fn13(lg, v4, footY, 96 * v9, 30 * v9, s2.gold, 0.4)
			fn32(lg, v4, footY, pixel, 13 * v9, 1, elapsed < 0.06 and 1 or 0, -elapsed * 1.2, 6, 0.34)
			fn22(lg, v4, footY, pixel, 15 * v9, 1, fn11(elapsed, 0.1), 0.85 * v9, 0.34)
		end
	end

	if fx.state ~= "break" and v2 < 0.16 then
		local v10 = v2 >= 0 and 1 - v2 / 0.16 or fn6((elapsed - APPEAR * 0.5) / (APPEAR * 0.5))

		fn33(lg, v4, v6 - 6 * pixel, pixel, v1 == "grail_meteor" and 44 or 36, v1 == "grail_meteor" and 9 or 7, elapsed, v10)
	end

	local v11 = 1
	local v12 = 0
	local v13 = 0
	local v14 = 0

	if elapsed < APPEAR then
		v11, v14 = fn16(elapsed, APPEAR)
		v12 = 0.25
	elseif v2 < 0 then
		v12 = 0.25
	elseif v2 < 0.18 then
		v12 = 1 - v2 / 0.18
	end

	if fx.state == "break" then
		local v15 = fn18(fx)

		if v15 < 0.14 then
			v12 = 1
			v11 = 1 - v15 / 0.14
		else
			v11 = 0
		end
	elseif fx.state == "fade" then
		local v16 = fn18(fx) / fn3().FADE

		v11, v12, v13 = 1 - fn6(v16), v16, floor(4 * v16 + 0.5) * pixel
	end

	if v11 > 0 or v14 > 0 then
		local v17, v18 = fn20(fx)

		fn13(lg, v17, v18 - v3 - v13, 42, 80, fn11(elapsed, 0.45), (fx.state == "fall" and 0.45 or 0.26 + 0.06 * sin(v2 * 3.2)) * v11)
		fn15(lg, fx, fn14(fx.sheet), v3 + v13, fn11(elapsed, fx.state == "fall" and 0.1 or 0.45), v11 * (fx.state == "fall" and 0.75 or 0.9))
		M.drawSword(lg, fx, v3 + v13, v11, v12, v14)
	end

	if v1 == "grail_heaven" and v2 >= 0 and (fx.state == "guard" or fx.state == "fade") then
		local v19 = fn7(v2 / 0.25)
		local v20 = fx.state == "fade" and 1 - fn18(fx) / fn3().FADE or 1
		local v21, v22 = fn19(fx, 15, -3)
		local footY2 = v22 - v13 - floor(sin(v2 * 2.4) + 0.5) * pixel

		fn13(lg, v21, footY2, 40 * v19, 14 * v19, s2.gold, 0.3 * v20)
		fn22(lg, v21, footY2, pixel, 6 * v19, 1, s2.gold, v20, 0.35)

		local v23 = moon_bolt.grid(v21, footY2, pixel)

		fn5().color(s2.white, v20)

		for k = 0, 3 do
			local v24 = v2 * 1.6 + k * s1 / 4

			fn5().cell(lg, v23, floor(cos(v24) * 6 * v19 + 0.5), floor(sin(v24) * 6 * v19 * 0.35 + 0.5))
		end
	end
end

function s8.over(lg, unit)
	local elapsed = unit.t or 0
	local pixel = unit.pixel or 2
	local v1 = fn10(unit)
	local v2 = fn17(unit)
	local v3 = unit.x
	local footY = unit.footY
	local v4 = (unit.k or 1) * 31 + floor(v3)

	if elapsed < fn3().APPEAR then
		local v5, v6 = fn21(unit, M.lift(unit))
		local v7 = elapsed / fn3().APPEAR

		fn24(lg, v5, v6 - 14 * pixel, pixel, v7 < 0.5 and 5 or 4, 2, fn11(elapsed), s2.white, 1 - v7 * 0.4)
	end

	if v2 >= 0 and v2 < 0.7 then
		local v8 = v2 / 0.32

		if v8 < 1 then
			if v1 == "grail_meteor" then
				local v9 = floor(13 * (1 - v8 * 0.6) + 0.5)

				fn34(lg, v3, footY - 3 * pixel, pixel, list, v9, 2, fn2(), 1 - v8 * v8)
				fn34(lg, v3, footY - 3 * pixel, pixel, list2, floor(v9 * 0.75 + 0.5), 3, {
					s2.gold
				}, 1 - v8 * v8)
				fn5().color(s2.white, 1 - v8)
				fn5().disc(lg, moon_bolt.grid(v3, footY - 3 * pixel, pixel), 0, 0, v8 < 0.4 and 4 or 3)
				fn13(lg, v3, footY - 6 * pixel, 110 * (1 - v8 * 0.5), 50 * (1 - v8 * 0.5), s2.white, 0.55 * (1 - v8))
			else
				local v10 = {
					{
						-9,
						22
					},
					{
						-5,
						30
					},
					{
						0,
						40
					},
					{
						5,
						30
					},
					{
						9,
						22
					}
				}

				for k, item in ipairs(v10) do
					local v11 = item[2] * pixel * fn7(v8 * 2.2)

					fn27(lg, v3 + item[1] * pixel, footY, footY - v11, pixel, max(1, floor(3 * (1 - v8) + 0.5)), s2.white, s2.gold, k % 2 == 0 and fn11(unit.t, 0.1) or s2.gold, (1 - v8) * 0.9)
				end

				fn13(lg, v3, footY - 20 * pixel, 100, 90, s2.gold, 0.35 * (1 - v8))
				fn24(lg, v3, footY - 3 * pixel, pixel, v8 < 0.5 and 7 or 5, 3, s2.gold, s2.white, 1 - v8 * v8)
			end
		end

		fn25(lg, v3, footY - 2 * pixel, pixel, v2, 0.65, 12, v4, fn35(), 115, nil)
		fn26(lg, unit.hits, v2, pixel, 0.3)
	end

	if unit.state == "guard" and v1 == "grail_meteor" then
		local v12 = {
			{
				10,
				6
			},
			{
				20,
				6
			},
			{
				15,
				1
			}
		}
		local v13 = v2 % 1.5
		local v14 = floor(v2 / 1.5) % 3 + 1

		if v13 < 0.3 then
			local v15, v16 = fn19(unit, v12[v14][1], v12[v14][2])

			fn24(lg, v15, v16, pixel, v13 < 0.1 and 2 or v13 < 0.2 and 3 or 1, 1, s2.gold, s2.white, 1)
		end
	end

	if unit.state == "break" then
		local v17 = fn18(unit)
		local v18, v19 = fn20(unit)

		if v17 < 0.36 then
			local v20 = v17 / 0.36

			fn13(lg, v18, v19, 150 * (1 - v20 * 0.4), 170 * (1 - v20 * 0.4), s2.white, 0.7 * (1 - v20))

			local v21 = floor(11 * (1 - v20 * 0.5) + 0.5)

			fn24(lg, v18, v19, pixel, v21, floor(v21 / 2), v20 < 0.3 and s2.white or fn11(unit.t), s2.white, 1 - v20 * v20)
			fn34(lg, v18, v19, pixel, list, floor(14 * (1 - v20 * 0.5) + 0.5), 4, fn2(), 1 - v20)
		end

		for i2 = 0, 4 do
			local v22, v23 = fn19(unit, 15, 4 + i2 * 5)

			fn25(lg, v22, v23, pixel, v17, 0.75, 4, v4 + i2 * 13, fn35(), 130, unit.side and -unit.side or nil)
		end

		fn26(lg, unit.breakHits, v17, pixel, 0.3)
	end
end

return M
