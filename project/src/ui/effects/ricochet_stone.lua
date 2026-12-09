-- Submodule: src.ui.effects.ricochet_stone

local M = {
	B = 2
}

local function fn1(a1, a2, a3)
	return {
		a1 / 255,
		a2 / 255,
		a3 / 255
	}
end

local s1 = fn1(46, 28, 44)
local s2 = fn1(103, 84, 102)
local s3 = fn1(149, 173, 180)
local s4 = fn1(191, 221, 209)
local s5 = fn1(200, 188, 168)

local function fn2(a1)
	a1 = math.max(0, math.min(1, a1))

	return a1 * a1 * (3 - 2 * a1)
end

local function fn3(a1)
	local sinA = math.sin(a1 * 12.9898) * 43758.5453

	return sinA - math.floor(sinA)
end

local function fn4(a1, a2, a3, a4, a5, a6)
	love.graphics.setColor(a3[1], a3[2], a3[3], a4 or 1)
	love.graphics.rectangle("fill", math.floor(a1 / M.B) * M.B, math.floor(a2 / M.B) * M.B, (a5 or 1) * M.B, (a6 or 1) * M.B)
end

local s6 = {
	{
		".ooo.",
		"olsso",
		"ossdo",
		".ooo."
	},
	{
		".ooo.",
		"osslo",
		"odsso",
		".ooo."
	},
	{
		".ooo.",
		"ossdo",
		"olsso",
		".ooo."
	},
	{
		".ooo.",
		"odsso",
		"osslo",
		".ooo."
	}
}
local s7 = {
	o = s1,
	s = s3,
	l = s4,
	d = s2
}

local function fn5(tx, a1, a2, a3)
	local v1 = s6[a2 % 4 + 1]

	for i = 1, 4 do
		local v2 = v1[i]

		for j = 1, 5 do
			local v3 = v2:sub(j, j)

			if s7[v3] then
				fn4(tx + (j - 3) * M.B, a1 + (i - 2.5) * M.B, s7[v3], a3)
			end
		end
	end
end

local function fn6(a1, a2, a3)
	fn4(a1, a2, s4, a3)
	fn4(a1 + M.B, a2, s3, a3)
	fn4(a1, a2 + M.B, s3, a3)
	fn4(a1 + M.B, a2 + M.B, s2, a3)
end

function M.drawStone(fx, now)
	local dur = math.min(1, (fx.t or 0) / math.max(0.01, fx.dur or 0.2))
	local tx = fx.tx or fx.sx
	local ty = fx.ty or fx.sy
	local v1 = math.min(16, 4 + math.sqrt((tx - fx.sx)^2 + (ty - fx.sy)^2) * 0.18)

	love.graphics.push("all")

	if not fx.landedT then
		for i = 1, 4 do
			local v2 = dur - i * 0.14

			if v2 > 0 then
				local v3 = fx.sx + (tx - fx.sx) * v2
				local v4 = fx.sy + (ty - fx.sy) * v2 - v1 * 4 * v2 * (1 - v2)

				fn4(v3, v4, s5, 0.45 * (1 - i / 5), 1, 1)
			end
		end

		fn5(fx.x, fx.y - v1 * 4 * dur * (1 - dur), math.floor(now / 0.06), 1)
	else
		local v5 = 1 - fn2(fx.landedT / 0.45)

		if fx.hit then
			for j = 1, 4 do
				local v6 = fn3(fx.seed + j) * math.pi * 2
				local v7 = 3 + fx.landedT * 40

				fn6(tx + math.cos(v6) * v7, ty + math.sin(v6) * v7 * 0.6 - fx.landedT * 18 + fx.landedT^2 * 70, v5)
			end

			fn4(tx - 6, ty + 6, s5, v5 * 0.5, 6, 1)
		else
			fn5(tx, ty + math.min(12, fx.landedT * 40), 0, v5)
		end
	end

	love.graphics.pop()
end

function M.draw(self)
	local ricochetStones = self and self._ricochetStones

	if not ricochetStones or not ricochetStones[1] then
		return
	end

	local now = love.timer and love.timer.getTime and love.timer.getTime() or 0

	for i, fx in ipairs(ricochetStones) do
		M.drawStone(fx, now)
	end
end

return M
