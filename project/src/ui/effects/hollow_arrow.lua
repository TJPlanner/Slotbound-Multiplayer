-- Submodule: src.ui.effects.hollow_arrow

local M = setmetatable({}, {
	__index = function(a1, a2)
		return require("src.game.projectiles").hollow_arrow[a2]
	end
})
local floor = math.floor
local max = math.max
local min = math.min
local abs = math.abs
local atan2 = math.atan2
local cos = math.cos
local sin = math.sin

function M.chargeOffset(unit, a1)
	local skill = unit and unit.skill
	local anim = unit and unit.anim

	if not unit or not unit.alive or unit.dying or not skill or skill.kind ~= "HollowArrow" or skill.state ~= "active" or not skill.hollowCast or skill.hollowCast.fired or not anim or anim.name ~= (skill.activeAnim or "attack2") then
		return 0
	end

	local chargeFRAMESFrame = require("src.game.unit_abilities").hollow_arrow.CHARGE_FRAMES[anim.frame]

	if not chargeFRAMESFrame then
		return 0
	end

	local v1 = max(0, min(1, (anim.t or 0) / chargeFRAMESFrame))
	local sinA = sin(math.pi * v1)^2

	return sin(4 * math.pi * v1) * sinA * (0.65 + 0.2 * (anim.frame - 5)) * abs(a1 or 1)
end

function M.castPose(a1, a2, a3, a4)
	local hollowArrowCHARGEFRAMES = require("src.game.unit_abilities").hollow_arrow.CHARGE_FRAMES
	local total = 0
	local total2 = 0
	local v1
	local v2

	for i = 1, a3 do
		local v3 = hollowArrowCHARGEFRAMES[i] or a2

		if i < a4 then
			total2 = total2 + v3
		end

		if total <= a1 and a1 < total + v3 then
			v1, v2 = i, a1 - total
		end

		total = total + v3
	end

	return v1, v2, total2
end

local s1 = {}
local grid = {}
local s2

function M.useSheet(a1, a2)
	a2 = a2 or M.SHEET
	s1[a2] = love.graphics.newImage(a1)

	s1[a2]:setFilter("nearest", "nearest")

	grid[a2] = nil
end

function M.sheet(a1)
	a1 = a1 or M.SHEET

	if not s1[a1] then
		s1[a1] = love.graphics.newImage(a1)

		s1[a1]:setFilter("nearest", "nearest")
	end

	if not grid[a1] then
		local imgW, imgH = s1[a1]:getDimensions()

		grid[a1] = {}

		for i = 0, 3 do
			grid[a1][i + 1] = love.graphics.newQuad(i * 16, 0, 16, 16, imgW, imgH)
		end
	end

	return s1[a1], grid[a1]
end

function M.density()
	local v1 = tonumber(rawget(_G, "__slotGameplayCanvasDensity"))

	if v1 and v1 > 0 then
		return v1
	end

	local prevCanvas = love.graphics.getCanvas()

	return prevCanvas and prevCanvas.getDPIScale and prevCanvas:getDPIScale() or 1
end

function M.texel(a1, elapsed)
	return require("src.game.projectiles").hollow_arrow.texel(a1, elapsed, M.density())
end

local s3

local function fn1()
	if s2 == nil then
		local ok, res = pcall(love.graphics.newShader, "      vec4 effect(vec4 color, Image tex, vec2 uv, vec2 sc) {\n        return vec4(color.rgb, color.a * step(0.5, Texel(tex, uv).a));\n      }")

		s2 = ok and res or false
	end

	return s2 or nil
end

local function fn2()
	if s3 == nil then
		local ok, res = pcall(love.graphics.newShader, "      extern vec2 texelStep;\n      vec4 effect(vec4 color, Image tex, vec2 uv, vec2 sc) {\n        if (Texel(tex, uv).a < 0.5) return vec4(0.0);\n        float n = min(min(Texel(tex, uv + vec2(texelStep.x, 0.0)).a, Texel(tex, uv - vec2(texelStep.x, 0.0)).a),\n                      min(Texel(tex, uv + vec2(0.0, texelStep.y)).a, Texel(tex, uv - vec2(0.0, texelStep.y)).a));\n        return n < 0.5 ? color : vec4(0.0);\n      }")

		s3 = ok and res or false
	end

	return s3 or nil
end

local s4

local function fn3()
	if s4 == nil then
		local ok, res = pcall(love.graphics.newShader, "      extern float fill;\n      extern float sheetW;\n      extern vec3 dimLight;\n      extern vec3 dimWhite;\n      extern vec3 front;\n      extern float fromTip;\n      extern float originalMix;\n      vec4 effect(vec4 color, Image tex, vec2 uv, vec2 sc) {\n        vec4 p = Texel(tex, uv);\n        if (p.a < 0.5) return vec4(0.0);\n        if (max(p.r, max(p.g, p.b)) < 0.3) return vec4(p.rgb, 1.0);\n        float lx = mod(floor(uv.x * sheetW), 16.0);\n        if (fromTip > 0.5) lx = 15.0 - lx;\n        if (lx < fill - 1.0) return vec4(p.rgb, 1.0);\n        if (lx < fill) return vec4(front, 1.0);\n        if (p.r > 0.95 && p.g > 0.95 && p.b > 0.95) return vec4(mix(dimWhite, p.rgb, originalMix), 1.0);\n        return vec4(mix(dimLight, p.rgb, originalMix), 1.0);\n      }")

		s4 = ok and res or false
	end

	return s4 or nil
end

function M.drawFilled(self, a1, a2, a3, a4, a5, a6, a7, a8)
	local lg = love.graphics
	local v1 = fn3()

	if not v1 then
		return M.drawArrow(self, a1, a2, a3, a4)
	end

	local v2, v3 = M.sheet(self.sheet)
	local v4, v5 = M.pose(self)

	if v4 == 0 then
		local v6 = M.density()

		a1, a2 = floor(a1 * v6 + 0.5) / v6, floor(a2 * v6 + 0.5) / v6
	end

	v1:send("fill", a5)
	v1:send("sheetW", v2:getWidth())
	v1:send("dimLight", a6[1])
	v1:send("dimWhite", a6[2])
	v1:send("front", a6[3])
	v1:send("fromTip", a7 and 1 or 0)
	v1:send("originalMix", max(0, min(1, a8 or 0)))
	lg.setShader(v1)
	lg.setColor(1, 1, 1, 1)
	lg.draw(v2, v3[a4 or 1], a1, a2, v4, a3 * v5, a3, 8, 8)
	lg.setShader()
end

function M.drawArrow(self, a1, a2, a3, a4, a5, a6)
	local lg = love.graphics
	local v1, v2 = M.sheet(self.sheet)
	local v3, v4 = M.pose(self)

	if v3 == 0 then
		local v5 = M.density()

		a1, a2 = floor(a1 * v5 + 0.5) / v5, floor(a2 * v5 + 0.5) / v5
	end

	local v6 = a5 and (a6 and fn2() or fn1())

	if v6 and a6 then
		v6:send("texelStep", {
			1 / v1:getWidth(),
			1 / v1:getHeight()
		})
	end

	if v6 then
		lg.setShader(v6)
	end

	if a5 then
		lg.setColor(a5[1], a5[2], a5[3], 1)
	else
		lg.setColor(1, 1, 1, 1)
	end

	lg.draw(v1, v2[a4 or 1], a1, a2, v3, a3 * v4, a3, 8, 8)

	if v6 then
		lg.setShader()
	end
end

function M.drawSwallowed(self, elapsed, a1, a2)
	local lg = love.graphics
	local v1 = M.density()

	for i, swallow in ipairs(self.swallows or {}) do
		local v2 = (elapsed - swallow.t) / M.SUCK
		local sheet = swallow.sheet

		if v2 >= 0 and v2 < 1 and sheet and sheet.image and sheet.quads and #sheet.quads > 0 then
			local quads = sheet.quads[((swallow.frame or 1) - 1) % #sheet.quads + 1]
			local v3 = v2 * v2
			local v4 = max(1, floor((swallow.scale or 2) * v1 * (1 - v2) + 0.5))

			lg.setColor(1, 1, 1, 1)
			lg.draw(sheet.image, quads, swallow.x + (a1 - swallow.x) * v3, swallow.y + (a2 - swallow.y) * v3, swallow.rot or 0, v4 / v1, v4 / v1, (sheet.frameW or 32) / 2, (sheet.frameH or 32) / 2)
		end
	end
end

M.ECHOES, M.SPACING = 1, 11

local s5 = {
	lav1 = {
		0.471,
		0.408,
		0.722
	},
	lav2 = {
		0.518,
		0.471,
		0.824
	},
	lilac = {
		0.702,
		0.627,
		0.996
	},
	sky = {
		0.412,
		0.71,
		1
	},
	pale = {
		0.847,
		0.973,
		0.973
	},
	white = {
		1,
		1,
		1
	}
}

M.P = s5

local s6 = {
	s5.sky,
	s5.lilac,
	s5.lav2,
	s5.lav1
}

local function fn4(lg, a1)
	lg.setColor(a1[1], a1[2], a1[3], 1)
end

local function fn5(a1, pixel)
	return floor(a1 / pixel + 0.5)
end

local function fn6(lg, a1, a2, pixel, a3)
	if a3 then
		fn4(lg, a3)
	end

	lg.rectangle("fill", a1 * pixel, a2 * pixel, pixel, pixel)
end

local function fn7(lg, a1, a2, a3, a4, pixel, a5)
	local v1 = fn5(a1, pixel)
	local v2 = fn5(a2, pixel)

	fn4(lg, a5)

	for i = -a4, a4 do
		for j = -a3, a3 do
			local v3 = (j / (a3 + 0.5))^2 + (i / (a4 + 0.5))^2
			local v4 = (j / max(0.01, a3 - 0.5))^2 + (i / max(0.01, a4 - 0.5))^2

			if v3 <= 1 and v4 > 1 then
				fn6(lg, v1 + j, v2 + i, pixel)
			end
		end
	end
end

local function fn8(lg, a1, a2, a3, pixel, a4, a5, a6, a7)
	local v1 = fn5(a1, pixel)
	local v2 = fn5(a2, pixel)
	local v3 = a7 and floor(a3 / 3) or 0

	for i = 1, a3 do
		fn4(lg, i == a3 and a6 or a5)
		fn6(lg, v1 + i, v2, pixel)
		fn6(lg, v1 - i, v2, pixel)
		fn6(lg, v1, v2 + i, pixel)
		fn6(lg, v1, v2 - i, pixel)

		if i <= v3 then
			for j = -1, 1, 2 do
				fn6(lg, v1 + i, v2 + j, pixel)
				fn6(lg, v1 - i, v2 + j, pixel)
				fn6(lg, v1 + j, v2 + i, pixel)
				fn6(lg, v1 + j, v2 - i, pixel)
			end
		end
	end

	fn6(lg, v1, v2, pixel, a4)

	if v3 > 0 then
		for k = -1, 1, 2 do
			fn6(lg, v1 + k, v2, pixel)
			fn6(lg, v1, v2 + k, pixel)
		end
	end
end

function M.centreAt(self, a1)
	local HollowArrow = require("src.game.projectiles").hollow_arrow
	local v1 = max(0, min(HollowArrow.SPEED * max(0, a1), self.travel or 0))
	local v2 = HollowArrow.TAIL * M.texel(self, 0)

	return self.sx + self.dirX * (v2 + v1), self.sy + self.dirY * (v2 + v1)
end

function M.echo(a1, a2, a3)
	local v1 = M.density()
	local v2 = floor(a2 * v1 + 0.0001)
	local total = 0

	for i = 1, a3 do
		total = total + M.SPACING * max(1, v2 - i + 1) / v1
	end

	return max(1, v2 - a3) / v1, total
end

local function fn9(a1, a2, a3, a4, a5, a6)
	M.drawArrow(a1, a2 + a4, a3, a4, a5, a6)
	M.drawArrow(a1, a2 - a4, a3, a4, a5, a6)
	M.drawArrow(a1, a2, a3 + a4, a4, a5, a6)
	M.drawArrow(a1, a2, a3 - a4, a4, a5, a6)
end

function M.drawPlain(self)
	if self.finished then
		return
	end

	local lg = love.graphics
	local elapsed = self.t or 0

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	local v1 = M.texel(self, elapsed)

	M.drawSwallowed(self, elapsed, M.mouth(self, v1))

	if self.state == "flight" or self.state == "fade" and floor((elapsed - (self.endT or elapsed)) / 0.05) % 2 == 0 then
		M.drawArrow(self, self.x, self.y, v1, M.frame(elapsed))
	end

	lg.pop()
end

function M.draw(self)
	if self.style == "devouring" then
		return M.drawDevouring(self)
	end

	if self.finished then
		return
	end

	local lg = love.graphics
	local elapsed = self.t or 0
	local pixel = self.pixel or 2
	local v1 = M.texel(self, elapsed)
	local v2 = M.frame(elapsed)
	local ECHOES = M.ECHOES

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	if elapsed < 0.3 then
		local v3 = floor(elapsed / 0.1)

		for i = 1, 2 do
			local v4, v5 = M.at(self, self.sx, self.sy, 3 + 6 * i + v3 * 2, 0, pixel)

			fn7(lg, v4, v5, 1, 3 + i + v3, pixel, v3 == 0 and s5.white or v3 == 1 and s5.lilac or s5.lav2)
		end
	end

	local v6 = self.state ~= "flight" and elapsed - (self.endT or elapsed) or nil

	if self.state == "flight" then
		for j = ECHOES, 1, -1 do
			local v7, v8 = M.echo(self, v1, j)

			if v8 <= (self.travel or 0) + v1 * 4 then
				M.drawArrow(self, self.x - self.dirX * v8, self.y - self.dirY * v8, v7, 1, s6[min(j, #s6)], true)
			end
		end

		fn9(self, self.x, self.y, v1, v2, s5.lilac)
		M.drawSwallowed(self, elapsed, M.mouth(self, v1))
		M.drawArrow(self, self.x, self.y, v1, v2)
	elseif self.state == "impact" then
		for k = ECHOES, 1, -1 do
			local v9 = 0.04 * k

			if v6 < v9 + 0.04 then
				local v10, v11 = M.echo(self, v1, k)
				local v12 = v11 * max(0, 1 - v6 / v9)

				M.drawArrow(self, self.x - self.dirX * v12, self.y - self.dirY * v12, v9 <= v6 and v1 or v10, 1, v9 <= v6 and s5.white or s6[min(k, #s6)], true)
			end
		end

		if v6 < 0.06 then
			M.drawArrow(self, self.x, self.y, v1, v2, s5.white, true)
		end

		local v13 = ({
			3,
			6,
			9,
			7,
			4,
			2,
			1
		})[floor(v6 / 0.05) + 1]

		if v13 then
			fn8(lg, self.hitX, self.hitY, v13, pixel, s5.white, s5.pale, s5.lilac, true)
		end

		if v6 >= 0.04 and v6 < 0.4 then
			local v14 = v6 - 0.04

			for i2 = 1, 6 do
				local v15 = (i2 - 3.5) * 0.32
				local v16 = -self.dirX * cos(v15) + self.dirY * sin(v15)
				local v17 = -self.dirY * cos(v15) - self.dirX * sin(v15) - 0.5
				local v18 = 70 + i2 % 3 * 22
				local v19 = fn5(self.hitX + v16 * v18 * v14, pixel)
				local v20 = fn5(self.hitY + v17 * v18 * v14 + 160 * v14 * v14, pixel)
				local v21 = i2 % 3 == 0 and s5.white or i2 % 3 == 1 and s5.lilac or s5.sky

				fn6(lg, v19, v20, pixel, v21)

				if v14 < 0.2 then
					fn6(lg, v19 - (v16 > 0 and 1 or -1), v20, pixel, v21)
				end
			end
		end
	elseif self.state == "fade" then
		local v22 = v6 < 0.1 and s5.lilac or v6 < 0.2 and s5.lav2 or s5.lav1

		for i3 = ECHOES, 1, -1 do
			local v23, v24 = M.echo(self, v1, i3)

			M.drawArrow(self, self.x - self.dirX * v24, self.y - self.dirY * v24, v23, 1, v22, true)
		end

		M.drawArrow(self, self.x, self.y, v1, v2, v6 < 0.1 and s5.white or v22)
	end

	for i4, swallow in ipairs(self.swallows or {}) do
		local v25 = elapsed - swallow.t - M.SUCK

		if v25 >= 0 and v25 < 0.12 and self.state == "flight" then
			local v26, v27 = M.mouth(self, v1)

			fn8(lg, v26, v27, v25 < 0.06 and 3 or 2, pixel, s5.white, s5.pale, s5.sky)
		end

		if v25 >= 0 and v25 < 0.24 then
			local v28 = floor(v25 / 0.08)
			local v29, v30 = M.centreAt(self, swallow.t + M.SUCK)
			local v31, v32 = M.mouth(self, v1, v29, v30)

			fn7(lg, v31, v32, 2 + v28, 7 + 2 * v28, pixel, v28 == 0 and s5.white or v28 == 1 and s5.sky or s5.lilac)
		end
	end

	lg.pop()
end

local s7 = {
	t1 = {
		0.302,
		0.529,
		0.533
	},
	t2 = {
		0.361,
		0.525,
		0.596
	},
	t3 = {
		0.447,
		0.643,
		0.667
	},
	c1 = {
		0.522,
		0.82,
		0.773
	},
	c2 = {
		0.624,
		0.878,
		0.906
	},
	p3 = {
		0.835,
		1,
		0.984
	},
	l1 = {
		0.329,
		0.302,
		0.498
	},
	l2 = {
		0.447,
		0.408,
		0.604
	},
	l3 = {
		0.576,
		0.533,
		0.745
	},
	g = {
		0.635,
		0.812,
		0.831
	},
	white = {
		1,
		1,
		1
	}
}

M.DEVOURING, M.RISE = s7, 0.22

local s8 = {
	s7.t3,
	s7.g,
	s7.white
}
local s9 = math.pi * 2

function M.fullness(self, elapsed)
	local count = 0

	for i, swallow in ipairs(self.swallows or {}) do
		local v1 = elapsed - swallow.t - M.SUCK

		if v1 >= 0 then
			local v2 = min(1, v1 / M.RISE)

			count = count + 1 - (1 - v2)^3
		end
	end

	return min(1, count / (self.maxSwallow or 3))
end

local function fn10(a1)
	local v1 = M.density()
	local v2 = floor(a1 * v1 + 0.0001)

	return max(1, v2 - 2) / v1, M.SPACING * v2 / v1
end

local function fn11(a1, a2, a3, a4, a5)
	M.drawArrow(a1, a2, a3, a4, 1, s7.l1)
	M.drawArrow(a1, a2, a3, a4, 1, a5 or s7.l3, true)
end

function M.drawDevouring(self, a1)
	if self.finished then
		return
	end

	if a1 == nil then
		a1 = 0.9
	end

	local lg = love.graphics
	local elapsed = self.t or 0
	local pixel = self.pixel or 2
	local v1 = M.texel(self, elapsed)
	local v2 = M.frame(elapsed)
	local v3 = M.fullness(self, elapsed)

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	if elapsed < 0.3 then
		local v4 = floor(elapsed / 0.1)

		for i = 1, 2 do
			local v5, v6 = M.at(self, self.sx, self.sy, 3 + 7 * i + v4 * 2, 0, pixel)

			fn7(lg, v5, v6, 1, 4 + i + v4, pixel, v4 == 0 and s7.white or v4 == 1 and s7.c2 or s7.t3)
		end
	end

	local v7 = ({
		3,
		5,
		3,
		1
	})[floor(elapsed / 0.06) + 1]

	if v7 then
		fn8(lg, self.sx, self.sy, v7, pixel, s7.white, s7.p3, s7.c2)
	end

	local v8 = self.state ~= "flight" and elapsed - (self.endT or elapsed) or nil
	local v9, v10 = fn10(v1)

	if self.state == "flight" then
		if v10 <= (self.travel or 0) + v1 * 4 then
			fn11(self, self.x - self.dirX * v10, self.y - self.dirY * v10, v9)
		end

		fn9(self, self.x, self.y, v1, v2, v3 >= 1 and floor(elapsed / 0.08) % 2 == 0 and s7.white or s7.c2)
		M.drawSwallowed(self, elapsed, M.mouth(self, v1))
		M.drawFilled(self, self.x, self.y, v1, v2, 1 + 15 * v3, s8, nil, a1)

		if v3 >= 1 then
			local v11 = floor(elapsed / 0.1) % 2 == 0 and 1 or -1
			local v12, v13 = M.at(self, self.x, self.y, 3, v11 * 6, v1)

			fn8(lg, v12, v13, 1, pixel, s7.white, s7.p3, s7.p3)
		end
	elseif self.state == "impact" then
		local v14 = self.x - self.dirX * v10
		local v15 = self.y - self.dirY * v10

		if v8 < 0.2 then
			fn11(self, v14, v15, v9, v8 < 0.1 and s7.l3 or s7.l2)
		elseif v8 < 0.5 then
			local v16 = v8 - 0.2

			for j = 1, 8 do
				local v17 = j * s9 / 8 + 0.3
				local v18 = fn5(v14 + cos(v17) * (4 + v16 * 110), pixel)
				local v19 = fn5(v15 + sin(v17) * (3 + v16 * 80) + 120 * v16 * v16, pixel)
				local v20 = j % 3 == 0 and s7.l3 or j % 3 == 1 and s7.l2 or s7.c2

				fn6(lg, v18, v19, pixel, v20)

				if v16 < 0.15 then
					fn6(lg, v18 + (cos(v17) > 0 and -1 or 1), v19, pixel, v20)
				end
			end
		end

		if v8 < 0.06 then
			M.drawArrow(self, self.x, self.y, v1, v2, s7.white)
		end

		local v21 = ({
			4,
			8,
			12,
			10,
			6,
			3,
			1
		})[floor(v8 / 0.045) + 1]

		if v21 then
			fn8(lg, self.hitX, self.hitY, v21, pixel, s7.white, s7.p3, s7.c2, true)
		end

		if v8 < 0.24 then
			local v22 = floor(v8 / 0.06)

			fn7(lg, self.hitX, self.hitY, 2 + v22, 6 + 2 * v22, pixel, ({
				s7.white,
				s7.c2,
				s7.t3,
				s7.t2
			})[v22 + 1])
		end

		if v8 >= 0.03 and v8 < 0.36 then
			local v23 = v8 - 0.03

			for k = 1, 8 do
				local v24 = k * s9 / 8
				local v25 = 10 + v23 * 150

				for i2 = 0, 1 do
					local v26 = fn5(self.hitX + cos(v24) * (v25 - i2 * pixel * 1.5), pixel)
					local v27 = fn5(self.hitY + sin(v24) * (v25 - i2 * pixel * 1.5) * 0.8, pixel)

					fn6(lg, v26, v27, pixel, i2 == 0 and (v23 < 0.1 and s7.white or s7.c2) or s7.c1)
				end
			end
		end
	elseif self.state == "fade" then
		local v28 = v8 < 0.1 and s7.c2 or v8 < 0.2 and s7.t3 or s7.t2

		fn11(self, self.x - self.dirX * v10, self.y - self.dirY * v10, v9, v28)
		M.drawArrow(self, self.x, self.y, v1, v2, v28)
	end

	for i3, swallow in ipairs(self.swallows or {}) do
		local v29 = elapsed - swallow.t - M.SUCK

		if v29 >= 0 and v29 < 0.12 and self.state == "flight" then
			local v30, v31 = M.mouth(self, v1)

			fn8(lg, v30, v31, v29 < 0.06 and 4 or 2, pixel, s7.white, s7.p3, s7.c2)
		end

		if v29 >= 0 and v29 < 0.24 then
			local v32 = floor(v29 / 0.08)
			local v33, v34 = M.centreAt(self, swallow.t + M.SUCK)
			local v35, v36 = M.mouth(self, v1, v33, v34)

			fn7(lg, v35, v36, 2 + v32, 8 + 2 * v32, pixel, v32 == 0 and s7.white or v32 == 1 and s7.c2 or s7.t3)
		end
	end

	lg.pop()
end

return M
