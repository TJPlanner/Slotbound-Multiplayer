-- Submodule: src.ui.effects.shadow_step

local abyssal_ray = require("src.ui.effects.abyssal_ray")
local moon_bolt = require("src.ui.effects.moon_bolt")

local M = {
	COAT = 0.6,
	OUT = 0.4,
	FADE = 0.6,
	GATHER = 0.25,
	LIFT = 0.3,
	DRAIN = 0.35,
	LINGER = 0.3,
	FORESHADOW = 0.55,
	CLOSE = 0.35,
	OPEN = 0.12,
	MOTES = 0.5,
	RIM = 0.4,
	IN = 0.5,
	DITHER = {
		0.2,
		0.4
	},
	RISE = {
		0.05,
		0.6,
		0.8
	},
	RIM_STEPS = {
		0.13,
		0.26
	},
	SMOKE = {
		0.8,
		0.65
	}
}
local floor = math.floor
local max = math.max
local min = math.min
local abs = math.abs
local sin = math.sin
local cos = math.cos
local sqrt = math.sqrt

local function fn1(a1, a2, a3)
	return {
		min(1, (a1 + 0.25) / 255),
		min(1, (a2 + 0.25) / 255),
		min(1, (a3 + 0.25) / 255)
	}
end

local s1 = {
	ink = fn1(43, 41, 40),
	deep = fn1(115, 16, 173),
	purple = fn1(147, 67, 217),
	light = fn1(174, 98, 240),
	pale = fn1(223, 189, 252)
}

M.P = s1

local function fn2(a1)
	love.graphics.setColor(a1[1], a1[2], a1[3], 1)
end

local function fn3(a1)
	local sinA = sin(a1 * 12.9898 + 78.233) * 43758.5453

	return sinA - floor(sinA)
end

local function fn4(a1)
	a1 = max(0, min(1, a1))

	return a1 * a1 * (3 - 2 * a1)
end

local proxy = setmetatable({}, {
	__mode = "k"
})

function M.mask(shadowStepPose)
	if shadowStepPose and shadowStepPose.mask then
		return shadowStepPose.mask
	end

	local asset = shadowStepPose and shadowStepPose.asset
	local quad = shadowStepPose and shadowStepPose.quad

	if not asset or not asset.imageData or not quad or not shadowStepPose.x0 then
		return nil
	end

	local v1 = proxy[quad]

	if v1 then
		return v1
	end

	local qx, qy, qw, qh = quad:getViewport()
	local v2 = {
		bottom = -1,
		right = -1,
		cells = {},
		at = {},
		w = qw,
		h = qh,
		top = math.huge,
		left = math.huge
	}

	for i = 0, qh - 1 do
		for j = 0, qw - 1 do
			local pxR, pxG, pxB, pxA = asset.imageData:getPixel(qx + j, qy + i)

			if pxA > 0 then
				v2.cells[#v2.cells + 1] = {
					c = j,
					r = i,
					ink = pxR < 0.25 and pxG < 0.25 and pxB < 0.25,
					edge = not v2.at[(i - 1) * qw + j]
				}
				v2.at[i * qw + j] = true
				v2.top, v2.bottom, v2.left, v2.right = min(v2.top, i), max(v2.bottom, i), min(v2.left, j), max(v2.right, j)
			end
		end
	end

	proxy[quad] = v2

	return v2
end

function M.opaque(self, a1, a2)
	return a1 >= 0 and a2 >= 0 and a1 < self.w and a2 < self.h and self.at[a2 * self.w + a1] == true
end

function M.times(fx)
	return fx.outT or M.OUT, fx.inT or M.IN
end

function M.depth(fx)
	local elapsed = fx.t or 0
	local v1, v2 = M.times(fx)
	local shadowStepPose
	local v3

	if elapsed < v1 then
		shadowStepPose, v3 = fx.from, fn4(elapsed / v1)
	elseif elapsed < v1 + v2 and fx.to then
		shadowStepPose, v3 = fx.to, 1 - fn4((elapsed - v1) / v2)
	else
		return 0
	end

	local v4 = M.mask(shadowStepPose)

	if not v4 then
		return 0
	end

	local v5 = abs(shadowStepPose.dy or 2)

	return floor((v4.bottom - v4.top + 3) * v5 * v3 + 0.5), shadowStepPose.y0 + (v4.bottom + 1) * (shadowStepPose.dy or 2), shadowStepPose
end

function M.beginUnit(self)
	local shadowStep = self and self._shadowStep
	local fx = shadowStep and shadowStep.fx
	local v1
	local v2

	if fx and not fx.finished then
		v1, v2 = M.depth(fx)

		if v1 and v1 < 0 then
			v1 = 0
		end
	elseif self and self._tunnel and self._tunnel.phase ~= "done" then
		local shadowStepPose = require("src.game.unit_abilities").shadow_step.pose(self._tunnel.bf, self)
		local v3 = M.mask(shadowStepPose)

		if v3 then
			v1 = require("src.ui.effects").tunnel.depthOf(self, (v3.bottom - v3.top + 3) * abs(shadowStepPose.dy or 2))
			v2 = shadowStepPose.y0 + (v3.bottom + 1) * (shadowStepPose.dy or 2)
		end
	elseif self and self._shadowWing and self._shadowWing.bf and require("src.game.combat").shadow_wing.sinkK(self) > 0 then
		local shadowStepPose2 = require("src.game.unit_abilities").shadow_step.pose(self._shadowWing.bf, self)
		local v4 = M.mask(shadowStepPose2)

		if v4 then
			v1 = floor((v4.bottom - v4.top + 3) * abs(shadowStepPose2.dy or 2) * require("src.game.combat").shadow_wing.sinkK(self) + 0.5)
			v2 = shadowStepPose2.y0 + (v4.bottom + 1) * (shadowStepPose2.dy or 2)
		end
	end

	if not v1 or v1 == 0 then
		return
	end

	local lg = love.graphics
	local px, py = lg.transformPoint(0, v2)
	local scissorX, scissorY, scissorW, scissorH = lg.getScissor()

	lg.push()
	lg.translate(0, v1)
	lg.intersectScissor(-100000, -100000, 200000, max(0, floor(py + 0.5) + 100000))

	self._shadowStepDraw = {
		x = scissorX,
		y = scissorY,
		w = scissorW,
		h = scissorH
	}
end

function M.endUnit(self)
	local shadowStepDraw = self and self._shadowStepDraw

	if not shadowStepDraw then
		return
	end

	self._shadowStepDraw = nil

	love.graphics.pop()

	if not shadowStepDraw.x then
		love.graphics.setScissor()
	else
		love.graphics.setScissor(shadowStepDraw.x, shadowStepDraw.y, shadowStepDraw.w, shadowStepDraw.h)
	end
end

function M.rect(lg, shadowStepPose, a1, a2, a3, a4)
	local dx = shadowStepPose.dx or 2
	local dy = shadowStepPose.dy or 2
	local v1 = shadowStepPose.y0 + a2 * dy + (a3 or 0)

	if a4 and a4 <= v1 then
		return
	end

	lg.rectangle("fill", shadowStepPose.x0 + a1 * dx + (dx < 0 and dx or 0), v1, abs(dx), dy)
end

function M.px(fx)
	return abs(fx.from and fx.from.dx or 2)
end

function M.centre(self, a1)
	local dx = self.dx or 2
	local dy = self.dy or 2

	return self.x0 + (a1.left + a1.right + 1) * 0.5 * dx, self.y0 + (a1.top + a1.bottom + 1) * 0.5 * dy
end

function M.pool(lg, a1, a2, a3, a4, a5, a6)
	a4, a5 = floor(a4 * a6 + 0.5), floor(a5 * a6 + 0.5)

	if a4 < 1 then
		return
	end

	local v1 = moon_bolt.grid(a1, a2, a3)

	for i = -a5, a5 do
		local v2 = floor(a4 * sqrt(max(0, 1 - (i / (a5 + 0.5))^2)) + 0.5)

		for j = -v2, v2 do
			fn2((abs(j) == v2 or abs(i) == a5) and s1.deep or s1.ink)
			abyssal_ray.cell(lg, v1, j, i)
		end
	end
end

function M.poolSize(self, a1)
	return max(5, min(10, floor((self.w or 24) / a1 * 0.7 + 0.5))), 2
end

function M.openOut(fx)
	local elapsed = fx.t or 0
	local v1 = M.times(fx)

	if elapsed < M.OPEN then
		return 1 - (1 - elapsed / M.OPEN)^3
	end

	if elapsed < v1 then
		return 1
	end

	return 1 - min(1, (elapsed - v1) / M.CLOSE)^2
end

function M.openIn(fx)
	local elapsed = fx.t or 0
	local v1, v2 = M.times(fx)
	local v3 = v1 * M.FORESHADOW

	if elapsed < v3 then
		return 0
	end

	if elapsed < v1 then
		return 1 - (1 - (elapsed - v3) / (v1 - v3))^3
	end

	if elapsed < v1 + v2 then
		return 1
	end

	return 1 - min(1, (elapsed - v1 - v2) / M.LINGER)^2
end

function M.drawPoolGround(fx)
	local v1 = M.px(fx)
	local v2, v3 = M.times(fx)
	local elapsed = fx.t or 0
	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	if fx.from and fx.from.footX and elapsed < v2 + M.CLOSE then
		local v4, v5 = M.poolSize(fx.from, v1)

		M.pool(lg, fx.from.footX, fx.from.footY - v1, v1, v4, v5, M.openOut(fx))
	end

	if fx.landX and elapsed < v2 + v3 + M.LINGER then
		local v6, v7 = M.poolSize(fx.to or fx.from, v1)

		M.pool(lg, fx.landX, fx.landY - v1, v1, v6, v7, M.openIn(fx))
	end

	lg.pop()
end

local function fn5(lg, a1, a2, a3, a4, a5)
	if a5 < 0 or a5 >= M.MOTES then
		return
	end

	local v1 = a5 / M.MOTES
	local v2 = moon_bolt.grid(a1, a2, a3)

	fn2(v1 < 0.35 and s1.pale or v1 < 0.7 and s1.light or s1.purple)

	for i = -1, 1, 2 do
		abyssal_ray.cell(lg, v2, i * (a4 - 1), -1 - floor(v1 * 8))
	end
end

function M.drawPool(fx)
	local elapsed = fx.t or 0
	local v1 = M.px(fx)
	local v2, v3 = M.times(fx)
	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	local v4, v5, shadowStepPose = M.depth(fx)
	local v6 = shadowStepPose and M.mask(shadowStepPose)

	if v6 and elapsed < v2 then
		local v7 = v6.bottom - floor(min(1, elapsed / (v2 * M.COAT)) * (v6.bottom - v6.top + 2))

		for i, cell in ipairs(v6.cells) do
			if v7 <= cell.r then
				fn2(cell.r == v7 and s1.light or cell.ink and s1.ink or cell.edge and s1.purple or s1.deep)
				M.rect(lg, shadowStepPose, cell.c, cell.r, v4, v5)
			end
		end
	elseif v6 and elapsed < v2 + v3 then
		local v8 = v6.top + floor(fn4(((elapsed - v2) / v3 - M.DRAIN) / (1 - M.DRAIN)) * (v6.bottom - v6.top + 2))

		for j, cell2 in ipairs(v6.cells) do
			if v8 <= cell2.r then
				fn2(cell2.r == v8 and s1.light or cell2.ink and s1.ink or s1.deep)
				M.rect(lg, shadowStepPose, cell2.c, cell2.r, v4, v5)
			end
		end
	end

	if fx.from and fx.from.footX then
		fn5(lg, fx.from.footX, fx.from.footY - v1, v1, M.poolSize(fx.from, v1), elapsed - 0.1)
	end

	if fx.landX then
		fn5(lg, fx.landX, fx.landY - v1, v1, M.poolSize(fx.to or fx.from, v1), elapsed - v2)
	end

	lg.pop()
end

function M.drawAfterimage(fx)
	local elapsed = fx.t or 0
	local v1 = M.px(fx)
	local v2 = M.times(fx)
	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	local v3 = M.mask(fx.from)

	if v3 and elapsed < M.FADE then
		local v4 = elapsed < M.LIFT and 0 or 1

		for i, cell in ipairs(v3.cells) do
			if elapsed < M.DITHER[1] or elapsed < M.DITHER[2] and (cell.c + cell.r) % 2 == 0 or cell.c % 2 == 0 and cell.r % 2 == 0 then
				fn2(cell.ink and s1.deep or cell.edge and s1.light or s1.purple)
				M.rect(lg, fx.from, cell.c, cell.r, -v4 * abs(fx.from.dy or 2))
			end
		end
	end

	if v3 and elapsed < M.RISE[3] then
		local v5, v6 = M.centre(fx.from, v3)
		local v7 = moon_bolt.grid(v5, v6, v1)

		for j = 1, 5 do
			local v8 = (elapsed - (j - 1) * M.RISE[1]) / M.RISE[2]

			if v8 >= 0 and v8 < 1 then
				fn2(v8 < 0.3 and s1.pale or v8 < 0.65 and s1.light or s1.purple)
				abyssal_ray.cell(lg, v7, floor((fn3(j) - 0.5) * 10 + 0.5), floor((fn3(j + 7) - 0.3) * 8 + 0.5) - floor(v8 * 6))
			end
		end
	end

	local v9 = elapsed - v2
	local v10 = fx.to and M.mask(fx.to)

	if v10 and v9 >= 0 and v9 < M.GATHER then
		local v11, v12 = M.centre(fx.to, v10)
		local v13 = moon_bolt.grid(v11, v12, v1)
		local v14 = 9 * (1 - v9 / M.GATHER)

		fn2(s1.pale)

		for k = 0, 5 do
			local v15 = k / 6 * math.pi * 2 + 0.3

			abyssal_ray.cell(lg, v13, floor(cos(v15) * v14 + 0.5), floor(sin(v15) * v14 * 0.8 + 0.5))
		end
	end

	if v10 and v9 >= 0 and v9 < M.RIM then
		local v16, v17 = M.depth(fx)

		fn2(v9 < M.RIM_STEPS[1] and s1.light or v9 < M.RIM_STEPS[2] and s1.purple or s1.deep)

		for i2 = v10.top - 1, v10.bottom + 1 do
			for i3 = v10.left - 1, v10.right + 1 do
				if not M.opaque(v10, i3, i2) and (M.opaque(v10, i3 - 1, i2) or M.opaque(v10, i3 + 1, i2) or M.opaque(v10, i3, i2 - 1) or M.opaque(v10, i3, i2 + 1)) then
					M.rect(lg, fx.to, i3, i2, v16, v17)
				end
			end
		end
	end

	lg.pop()
end

function M.puff(lg, a1, a2, a3, a4)
	if a4 < 0 then
		return
	end

	local v1 = abyssal_ray

	v1.disc(lg, a1, a2, a3, a4, s1.deep)
	fn2(s1.ink)

	for i = -max(0, a4 - 1), max(0, a4 - 1) do
		v1.cell(lg, a1, a2 + i, a3 + a4)
	end

	if a4 == 0 then
		fn2(s1.purple)
		v1.cell(lg, a1, a2, a3)

		return
	end

	fn2(s1.purple)

	for j = -max(0, a4 - 1), 0 do
		v1.cell(lg, a1, a2 + j, a3 - a4)
	end

	fn2(s1.light)
	v1.cell(lg, a1, a2 - (a4 > 1 and 1 or 0), a3 - a4 + (a4 > 1 and 1 or 0))
end

function M.drawSmoke(fx)
	local elapsed = fx.t or 0
	local v1 = M.px(fx)
	local v2 = M.times(fx)
	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	if fx.from and fx.from.footX and elapsed < M.SMOKE[1] then
		local v3 = elapsed / M.SMOKE[1]
		local v4 = M.mask(fx.from)
		local footX = fx.from.footX
		local v5 = fx.from.footY - 12 * v1
		local v6 = 5
		local v7 = 6

		if v4 then
			footX, v5 = M.centre(fx.from, v4)
			v6, v7 = max(3, floor((v4.right - v4.left + 1) * 0.4 + 0.5)), max(3, floor((v4.bottom - v4.top + 1) * 0.35 + 0.5))
		end

		local v8 = moon_bolt.grid(footX, v5, v1)
		local v9 = 1 - (1 - v3)^2

		for i = 1, 7 do
			local v10 = (fn3(i) * 2 - 1) * v6
			local v11 = (fn3(i + 11) * 2 - 1) * v7
			local dist = sqrt(v10 * v10 + v11 * v11)
			local v12 = dist > 0 and v10 / dist or 0
			local v13 = dist > 0 and v11 / dist or -1
			local v14 = (i % 3 == 1 and 2 or 1) - floor(v3 * (i % 3 == 1 and 3.2 or 2.2))

			M.puff(lg, v8, floor(v10 + v12 * 3 * v9 + 0.5), floor(v11 + v13 * 2 * v9 - 4 * v3 + 0.5), v14)
		end
	end

	local v15 = elapsed - v2

	if fx.landX and v15 >= 0 and v15 < M.SMOKE[2] then
		local v16 = v15 / M.SMOKE[2]
		local v17 = moon_bolt.grid(fx.landX, fx.landY - 2 * v1, v1)

		for j = 1, 5 do
			local v18 = j <= 2 and -1 or j <= 4 and 1 or 0
			local v19 = (j == 5 and 0 or j % 2 == 1 and 3 or 6) * (1 - (1 - v16)^2) + (j == 5 and 0 or 2)

			M.puff(lg, v17, v18 * floor(v19 + 0.5), -floor(v16 * 2 + 0.5) - (j == 5 and 1 or 0), v16 < 0.5 and 1 or 0)
		end
	end

	lg.pop()
end

function M.drawGround(bf)
	for i, item in ipairs(bf and bf.vfx or {}) do
		if item.kind == "shadow_step" and not item.finished and (item.style == nil or item.style == "pool") then
			M.drawPoolGround(item)
		end
	end
end

function M.draw(fx)
	if fx.finished then
		return
	end

	if fx.style == "afterimage" then
		return M.drawAfterimage(fx)
	end

	if fx.style == "smoke" then
		return M.drawSmoke(fx)
	end

	return M.drawPool(fx)
end

return M
