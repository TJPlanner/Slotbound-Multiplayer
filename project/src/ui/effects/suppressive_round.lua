-- Submodule: src.ui.effects.suppressive_round

local M = {}

local function clamp(val, minVal, maxVal)
	return math.max(minVal, math.min(maxVal, val))
end

local function fn1(a1, a2)
	local v1 = math.max(1, math.floor(a1 * 0.18 + 0.5))
	local v2 = math.max(1, math.floor(a1 + 0.5))

	for i = -v1, v2 - 1 do
		local v3 = i < 0 and (i + v1 + 0.5) / v1 or 1 - (i + 0.5) / v2
		local v4 = math.floor(a2 * v3 + 0.5)

		if v4 > 0 then
			love.graphics.rectangle("fill", i, -v4, 1, v4 * 2)
		end
	end
end

local function fn2(a1, a2)
	local v1 = math.max(1, math.floor(a1 + 0.5))

	for i = 0, v1 - 1 do
		local v2 = math.max(1, math.floor(a2 * (1 - i / v1) + 0.5))

		love.graphics.rectangle("fill", -i - 1, -math.floor(v2 * 0.5), 1, v2)
	end
end

function M.launch(bf, a1)
	bf.vfx = bf.vfx or {}
	bf.vfx[#bf.vfx + 1] = {
		kind = "suppressive_launch",
		dur = 0.24,
		t = 0,
		x = a1.startX,
		y = a1.startY,
		angle = a1.rot or 0,
		scale = a1.scale or 1
	}
end

function M.impact(bf, a1, a2)
	bf.vfx = bf.vfx or {}
	bf.vfx[#bf.vfx + 1] = {
		kind = "suppressive_impact",
		dur = 0.46,
		t = 0,
		x = a1.x or a2.x,
		y = a1.y or a2.y,
		angle = a1.rot or 0,
		scale = clamp(a1.scale or 1, 0.8, 2.5)
	}
end

function M.drawTrail(self)
	local suppressiveAge = self.suppressiveAge or 0
	local v1 = clamp(self.scale or 1, 0.8, 2.5)
	local v2 = math.sqrt(((self.x or 0) - (self.startX or self.x or 0))^2 + ((self.y or 0) - (self.startY or self.y or 0))^2)
	local v3 = math.min(26 * v1, v2) / v1

	if v3 <= 0 then
		return
	end

	love.graphics.push("all")
	love.graphics.translate(self.x, self.y)
	love.graphics.rotate(self.rot or 0)
	love.graphics.scale(v1)
	love.graphics.setBlendMode("add")

	local v4 = 0.78 + 0.22 * math.sin(suppressiveAge * math.pi * 16)

	love.graphics.setColor(1, 0.035, 0.08, 0.24 * v4)
	love.graphics.polygon("fill", 2, -3, -v3, 0, 2, 3)
	love.graphics.setColor(1, 0.22, 0.14, 0.72 * v4)
	fn2(v3 * 0.84, 3)
	love.graphics.setColor(1, 0.86, 0.65, 0.85)
	fn2(v3 * 0.46, 1)
	love.graphics.pop()
end

function M.draw(unit)
	local v1 = clamp((unit.t or 0) / (unit.dur or 0.24), 0, 1)

	if v1 >= 1 then
		return
	end

	local v2 = unit.kind == "suppressive_impact"
	local v3 = 1 - (1 - v1)^3
	local v4 = (1 - v1)^2

	love.graphics.push("all")
	love.graphics.translate(math.floor(unit.x + 0.5), math.floor(unit.y + 0.5))
	love.graphics.rotate(unit.angle or 0)
	love.graphics.scale(clamp(unit.scale or 1, 0.8, 2.5))
	love.graphics.setBlendMode("add")
	love.graphics.setColor(1, 0.025, 0.065, v4 * 0.75)
	fn1((v2 and 24 or 22) * (0.65 + v3 * 0.35), (v2 and 9 or 5) * v4 + 1)
	love.graphics.setColor(1, 0.36, 0.18, v4)
	fn1((v2 and 17 or 18) * (0.6 + v3 * 0.4), (v2 and 5 or 3) * v4)
	love.graphics.setColor(1, 0.94, 0.78, clamp(1 - v1 * 3, 0, 1))
	fn1(v2 and 12 or 14, v2 and 3 or 2)

	if v2 then
		love.graphics.push()
		love.graphics.rotate(math.pi * 0.5)
		love.graphics.setColor(1, 0.48, 0.35, v4 * 0.6)
		fn1(8 * v3, v4 + 0.5)
		love.graphics.rotate(math.pi)
		fn1(8 * v3, v4 + 0.5)
		love.graphics.pop()
	end

	local v5 = v2 and 4 or 0

	for i = 1, v5 do
		local v6 = i * math.pi * 2 / v5 + 0.2
		local v7 = 3 + v3 * 9

		love.graphics.push()
		love.graphics.rotate(v6)
		love.graphics.translate(math.floor(v7 + 0.5), 0)

		local v8 = v4 * 0.65
		local v9 = math.ceil(3 * v4)

		love.graphics.setColor(1, 0.16 + 0.5 * (1 - v1), 0.1, v8)
		love.graphics.rectangle("fill", -v9, -1, v9 + 1, 1)
		love.graphics.setColor(1, 0.9, 0.65, v8)
		love.graphics.rectangle("fill", 0, -1, 1, 1)
		love.graphics.pop()
	end

	if v2 then
		love.graphics.setBlendMode("alpha")

		for j = 1, 2 do
			local v10 = math.floor((j - 1.5) * (3 + v3 * 2))
			local v11 = math.floor(-v3 * (3 + j))

			love.graphics.setColor(0.3, 0.12, 0.16, math.sin(v1 * math.pi) * v4 * 0.25)
			love.graphics.rectangle("fill", v10 - 1, v11 - 1, 3, 2)
		end
	end

	love.graphics.pop()
end

return M
