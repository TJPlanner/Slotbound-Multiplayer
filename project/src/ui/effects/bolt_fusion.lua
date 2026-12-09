-- Submodule: src.ui.effects.bolt_fusion

local abyssal_ray = require("src.ui.effects.abyssal_ray")
local moon_bolt = require("src.ui.effects.moon_bolt")

local M = {}
local floor = math.floor
local max = math.max
local min = math.min
local sqrt = math.sqrt
local abs = math.abs

local function fn1(a1)
	return {
		tonumber(a1:sub(1, 2), 16) / 255,
		tonumber(a1:sub(3, 4), 16) / 255,
		tonumber(a1:sub(5, 6), 16) / 255
	}
end

M.C = {
	pale = fn1("FEE6FF"),
	magenta = fn1("E568ED"),
	purple = fn1("903EAF"),
	violet = fn1("7C5A9A")
}

local s1 = M.C

local function fn2(a1)
	if a1.state == "dying" then
		return 0
	end

	if a1.state == "post_hit_travel" then
		local v1 = 8 * (a1.boltFusionBase or a1.scale or 1)

		return max(0, min(1, (a1._cannoneerRemaining or 0) / max(1e-06, v1)))
	end

	return 1
end

local function fn3(lg, a1, a2, a3, a4, a5, fn5)
	local v1 = abyssal_ray
	local dirX = a2.dirX or 1
	local dirY = a2.dirY or 0

	for i = a4, a3, -1 do
		v1.color(fn5(i - a3 + 1))
		v1.cell(lg, a1, floor(-dirX * i - dirY * a5 + 0.5), floor(-dirY * i + dirX * a5 + 0.5))
	end
end

local function fn(a1)
	return a1 <= 3 and s1.pale or a1 <= 6 and s1.magenta or s1.purple
end

local function fn4(a1)
	return a1 <= 3 and s1.magenta or s1.violet
end

function M.back(self)
	local boltFusion = self.boltFusion

	if boltFusion ~= "fast" and boltFusion ~= "giant" or self.asset ~= "ForbiddenMageProjectile" then
		return
	end

	local lg = love.graphics
	local v1 = abs(self.boltFusionBase or self.scale or 1)
	local v2 = abs(self.scale or 1) / v1
	local v3 = moon_bolt.grid(self.x, self.y, v1)
	local v4 = floor(4 * v2 + 0.5)
	local boltFusionX = self.boltFusionX or self.startX or self.x
	local boltFusionY = self.boltFusionY or self.startY or self.y
	local v5 = sqrt(((self.x or 0) - (boltFusionX or 0))^2 + ((self.y or 0) - (boltFusionY or 0))^2) / v1
	local v6 = boltFusion == "fast" and 10 or 8
	local v7 = v4 - 1 + floor(min(v6, max(0, v5 + (boltFusion == "giant" and 4 or 0) - v4)) * fn2(self))

	if v7 < v4 then
		return
	end

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha")

	local v8 = floor(2 * v2 + 0.5)
	local v9 = min(v7, v4 + v6 - 3)

	fn3(lg, v3, self, v4 + 1, v9, v8, fn4)
	fn3(lg, v3, self, v4 + 1, v9, -v8, fn4)
	fn3(lg, v3, self, v4, v7, 0, fn)
	lg.pop()
end

return M
