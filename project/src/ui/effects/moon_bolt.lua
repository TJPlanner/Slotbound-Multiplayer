-- Submodule: src.ui.effects.moon_bolt

local abyssal_ray = require("src.ui.effects.abyssal_ray")

local M = setmetatable({}, {
	__index = function(a1, a2)
		return require("src.game.projectiles").moon_bolt[a2]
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
	white = fn1(255, 255, 255),
	mark = fn1(247, 247, 247),
	pale = fn1(216, 248, 248),
	ice = fn1(181, 214, 222),
	sky = fn1(152, 192, 208),
	steel = fn1(140, 173, 198),
	blue = fn1(120, 142, 184),
	slate = fn1(94, 111, 144),
	lavender = fn1(119, 119, 151),
	violet = fn1(79, 79, 119),
	navy = fn1(55, 55, 87),
	ink = fn1(43, 41, 40),
	gold = fn1(240, 213, 10)
}

M.P = s1
M.PQ = {
	white = s1.white,
	mark = s1.mark,
	gold = fn1(248, 221, 163),
	bronze = fn1(179, 140, 92),
	silver = fn1(183, 185, 195),
	grey = fn1(118, 119, 137),
	pale = s1.pale,
	sky = s1.sky,
	blue = s1.blue,
	slate = s1.slate,
	lavender = s1.lavender,
	iris = fn1(106, 107, 149),
	violet = s1.violet,
	navy = s1.navy,
	ink = s1.ink,
	eye = s1.gold
}
M.GROW = 0.06

function M.density()
	local v1 = tonumber(rawget(_G, "__slotGameplayCanvasDensity"))

	if v1 and v1 > 0 then
		return v1
	end

	local prevCanvas = love.graphics.getCanvas()

	return prevCanvas and prevCanvas.getDPIScale and prevCanvas:getDPIScale() or 1
end

function M.grid(grid, a1, pixel)
	local v1 = M.density()

	return {
		ox = floor(grid * v1 + 0.5) / v1,
		oy = floor(a1 * v1 + 0.5) / v1,
		px = pixel or 2
	}
end

function M.begin(lg)
	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")
end

function M.grow(self)
	return max(0, min(1, (self.t or 0) / M.GROW))
end

function M.since(self)
	return (self.t or 0) - (self.endT or 0)
end

function M.drawPlain(self)
	if self.finished or not self.x then
		return
	end

	local lg = love.graphics
	local v1 = abyssal_ray
	local pixel = self.pixel or 2

	M.begin(lg)

	if self.state == "fly" then
		local v2 = M.grid(self.x, self.y, pixel)
		local v3 = floor(M.grow(self) * 2 + 0.5)

		v1.disc(lg, v2, 0, 0, v3, s1.ice)
		v1.disc(lg, v2, 0, 0, v3 - 1, s1.pale)
		v1.color(s1.white)
		v1.cell(lg, v2, 0, 0)
	elseif self.state == "burst" then
		local v4 = M.since(self) / M.BURST
		local v5 = M.grid(self.hitX, self.hitY, pixel)

		v1.ring(lg, v5, 0, 0, 2 + floor(v4 * 4), 1, v4 < 0.4 and s1.pale or s1.sky)

		if v4 < 0.3 then
			v1.disc(lg, v5, 0, 0, 1, s1.white)
		end
	elseif self.state == "fade" then
		local v6 = M.grid(self.hitX, self.hitY, pixel)
		local v7 = 2 - floor(M.since(self) / M.FADE * 3)

		if v7 >= 0 then
			v1.disc(lg, v6, 0, 0, v7, s1.ice)
			v1.color(s1.pale)
			v1.cell(lg, v6, 0, 0)
		end
	end

	lg.pop()
end

local s2 = math.pi * 2

local function fn2(a1, a2)
	local sinA = math.sin((a1 or 0) * 0.0131 + a2 * 12.9898) * 43758.5453

	return sinA - floor(sinA)
end

local function fn3(a1)
	a1 = max(0, min(1, a1))

	return 1 - (1 - a1)^3
end

local function fn4(lg, a1, a2, a3, a4, a5, a6)
	local v1 = abyssal_ray

	for i = 1, a4 do
		v1.color(a5[min(i, #a5)])

		if not a6 then
			v1.cell(lg, a1, a2 + i, a3)
			v1.cell(lg, a1, a2 - i, a3)
			v1.cell(lg, a1, a2, a3 + i)
			v1.cell(lg, a1, a2, a3 - i)
		else
			v1.cell(lg, a1, a2 + i, a3 + i)
			v1.cell(lg, a1, a2 - i, a3 + i)
			v1.cell(lg, a1, a2 + i, a3 - i)
			v1.cell(lg, a1, a2 - i, a3 - i)
		end
	end
end

local s3 = {
	s1.pale,
	s1.ice,
	s1.sky,
	s1.sky
}

local function fn5(lg, a1, a2, face)
	local v1 = abyssal_ray

	for i = 3, a2 + 1 do
		v1.color(s3[min(i - 2, #s3)])
		v1.cell(lg, a1, 0, i)
		v1.cell(lg, a1, 0, -i)

		if i <= a2 then
			v1.cell(lg, a1, i * face, 0)
		end
	end

	if a2 >= 4 then
		v1.color(s1.ice)
		v1.cell(lg, a1, 2, 2)
		v1.cell(lg, a1, -2, 2)
		v1.cell(lg, a1, 2, -2)
		v1.cell(lg, a1, -2, -2)
	end

	v1.disc(lg, a1, 0, 0, 2, s1.pale)
	v1.disc(lg, a1, 0, 0, 1, s1.white)
end

local function fn6(a1)
	if a1 <= 4 then
		return s1.white, s1.pale, s1.ice
	end

	if a1 <= 8 then
		return s1.pale, s1.ice
	end

	if a1 <= 11 then
		return s1.ice, s1.sky
	end

	if a1 <= 15 then
		return s1.sky
	end

	return s1.blue
end

local function fn7(a1)
	if math.abs(a1.dirY or 0) > math.abs(a1.dirX or 1) then
		return 1, 0
	end

	return 0, 1
end

local function fn8(lg, a1, a2, a3, a4, pixel, a5, a6)
	local v1 = abyssal_ray
	local v2, v3 = fn7(a1)

	for i = a5 or 20, 2, -1 do
		local v4, v5 = M.behind(a1, i * pixel / M.SPEED)
		local v6 = floor((v4 - a3) / pixel + 0.5)
		local v7 = floor((v5 - a4) / pixel + 0.5)

		if v6 ~= 0 or v7 ~= 0 then
			local v8 = {
				(a6 or fn6)(i)
			}

			for j = #v8, 1, -1 do
				v1.color(v8[j])
				v1.cell(lg, a2, v6 + v2 * (j - 1), v7 + v3 * (j - 1))
				v1.cell(lg, a2, v6 - v2 * (j - 1), v7 - v3 * (j - 1))
			end
		end
	end

	return v2, v3
end

function M.drawStarfall(self)
	if self.finished or not self.x then
		return
	end

	local lg = love.graphics
	local v1 = abyssal_ray
	local pixel = self.pixel or 2
	local face = self.face or 1

	M.begin(lg)

	if self.state == "fly" then
		local v2 = M.grid(self.x, self.y, pixel)

		if M.grow(self) < 1 then
			v1.star(lg, v2, 0, 0, floor(M.grow(self) * 3), s1.pale, s1.white)
			lg.pop()

			return
		end

		local elapsed = self.t or 0
		local v3, v4 = fn8(lg, self, v2, self.x, self.y, pixel)

		for i = 0, 3 do
			local v5 = floor(elapsed / 0.05) - i
			local v6 = elapsed - v5 * 0.05

			if v5 >= 2 and v6 < 0.14 then
				local grid, v7 = M.behind(self, v6 + 0.04)
				local v8 = M.grid(grid, v7, pixel)
				local v9 = (fn2(v5, 9) < 0.5 and -1 or 1) * (3 + floor(fn2(v5, 3) * 2))

				if v6 < 0.07 then
					v1.star(lg, v8, v3 * v9, v4 * v9, 1, s1.pale, s1.white)
				else
					v1.color(s1.ice)
					v1.cell(lg, v8, v3 * v9, v4 * v9)
				end
			end
		end

		fn5(lg, v2, floor(elapsed / 0.06) % 2 == 0 and 3 or 4, face)
	elseif self.state == "burst" then
		local v10 = M.since(self)
		local v11 = v10 / (self.burst or M.BURST)
		local v12 = M.grid(self.hitX, self.hitY, pixel)

		fn8(lg, self, v12, self.hitX, self.hitY, pixel)

		if v10 < 0.26 then
			local v13 = v10 / 0.26

			fn4(lg, v12, 0, 0, 7 - floor(v13 * 5), {
				s1.white,
				s1.white,
				s1.pale,
				s1.pale,
				s1.ice,
				s1.ice,
				s1.sky
			})
			fn4(lg, v12, 0, 0, 4 - floor(v13 * 4), {
				s1.pale,
				s1.ice,
				s1.sky
			}, true)
		end

		if v10 < 0.06 then
			v1.disc(lg, v12, 0, 0, 2, s1.white)
		elseif v10 < 0.16 then
			v1.disc(lg, v12, 0, 0, 2, s1.pale)
			v1.disc(lg, v12, 0, 0, 1, s1.white)
		elseif v10 < 0.26 then
			v1.disc(lg, v12, 0, 0, 1, s1.pale)
			v1.color(s1.white)
			v1.cell(lg, v12, 0, 0)
		elseif v10 < 0.36 then
			v1.color(s1.ice)
			v1.cell(lg, v12, 0, 0)
		end

		if v10 > 0.05 then
			local v14 = 3 + floor(fn3(v11) * 8)

			for j = 0, 5 do
				local v15 = j / 6 * s2 + 0.5

				v1.color(v11 < 0.45 and s1.pale or v11 < 0.75 and s1.sky or s1.blue)
				v1.cell(lg, v12, floor(math.cos(v15) * v14 + 0.5), floor(math.sin(v15) * v14 + 0.5))
			end
		end
	elseif self.state == "fade" then
		local v16 = M.grid(self.hitX, self.hitY, pixel)

		fn8(lg, self, v16, self.hitX, self.hitY, pixel)

		local v17 = 2 - floor(M.since(self) / M.FADE * 3)

		if v17 >= 0 then
			v1.disc(lg, v16, 0, 0, v17, s1.ice)
		end
	end

	lg.pop()
end

local PQ = M.PQ
local s4 = {
	"ti.....",
	".io....",
	"..ibo..",
	"...ibo.",
	"....ibo",
	"....ibo",
	"....ibo",
	"...ibo.",
	"..ibo..",
	".io....",
	"ti....."
}
local s5 = {
	o = PQ.white,
	b = PQ.gold,
	i = PQ.bronze,
	t = PQ.bronze
}
local s6 = 2

local function fn9(lg, a1, face, a2)
	local v1 = abyssal_ray
	local count = #s4
	local v2 = #s4[1]

	for i = 1, count do
		for j = 1, v2 do
			local v3 = s4[i]:sub(j, j)

			if v3 ~= "." then
				v1.color(a2 or s5[v3])
				v1.cell(lg, a1, (j - 1 - floor(v2 / 2) + s6) * face, i - 1 - floor(count / 2))
			end
		end
	end
end

local function fn10(a1)
	if a1 <= 4 then
		return PQ.white, PQ.pale
	end

	if a1 <= 9 then
		return PQ.pale, PQ.sky
	end

	if a1 <= 14 then
		return PQ.sky
	end

	return PQ.blue
end

local function fn11(lg, a1, a2, a3, face, a4)
	local v1 = abyssal_ray

	v1.color(a4)

	local v2 = a2 * a2 + a2

	for i = -a2, a2 do
		for j = -a2, a2 do
			local v3 = j * face

			if v2 >= j * j + i * i and v2 < (v3 + a3) * (v3 + a3) + i * i then
				v1.cell(lg, a1, j + face, i)
			end
		end
	end
end

local function fn12(lg, a1, a2, a3, a4, pixel, face)
	local v1 = abyssal_ray
	local v2, v3 = fn7(a1)

	for i = 12, 1, -1 do
		local v4, v5 = M.behind(a1, i * pixel / M.SPEED)
		local v6 = floor((v4 - a3) / pixel + 0.5)
		local v7 = floor((v5 - a4) / pixel + 0.5)

		if v6 ~= 0 or v7 ~= 0 then
			v1.color(i <= 4 and PQ.gold or i <= 8 and PQ.bronze or PQ.grey)

			for j, item in ipairs({
				-1,
				1
			}) do
				local v8 = item * (i <= 5 and 5 or 4)

				v1.cell(lg, a2, v6 + (s6 - 3) * face + v2 * v8, v7 + v3 * v8)
			end
		end
	end
end

local s7 = {
	{
		1,
		-1
	},
	{
		1,
		1
	},
	{
		1,
		0
	},
	{
		-1,
		-1
	},
	{
		-1,
		1
	},
	{
		0,
		-1
	}
}

function M.drawCrescentComet(self)
	if self.finished or not self.x then
		return
	end

	local lg = love.graphics
	local v1 = abyssal_ray
	local pixel = self.pixel or 2
	local face = self.face or 1

	M.begin(lg)

	if self.state == "fly" then
		if M.grow(self) < 1 then
			v1.star(lg, M.grid(self.x, self.y, pixel), 0, 0, floor(M.grow(self) * 3), PQ.pale, PQ.white)
			lg.pop()

			return
		end

		local elapsed = self.t or 0
		local v2 = M.grid(self.x, self.y, pixel)

		fn12(lg, self, v2, self.x, self.y, pixel, face)
		fn8(lg, self, v2, self.x, self.y, pixel, 18, fn10)

		for i = 0, 5 do
			local v3 = floor(elapsed / 0.04) - i
			local v4 = elapsed - v3 * 0.04

			if v3 >= 1 and v4 < 0.24 then
				local grid, v5 = M.behind(self, v4)
				local v6 = M.grid(grid, v5, pixel)
				local v7 = v3 % 2 == 0 and -1 or 1
				local v8 = (s6 - 3) * face
				local v9 = v7 * (6 + floor(v4 / 0.24 * 3))

				if not (v4 < 0.08) then
					v1.color(v4 < 0.16 and PQ.gold or PQ.bronze)
					v1.cell(lg, v6, v8, v9)
				else
					v1.star(lg, v6, v8, v9, 1, PQ.gold, PQ.white)
				end
			end
		end

		fn9(lg, v2, face)
		fn4(lg, v2, 0, 0, floor(elapsed / 0.06) % 2 == 0 and 2 or 3, {
			PQ.pale,
			PQ.pale,
			PQ.sky
		})
		v1.disc(lg, v2, 0, 0, 1, PQ.white)
	elseif self.state == "burst" then
		local v10 = M.since(self)
		local burst = self.burst or M.BURST
		local v11 = M.grid(self.hitX, self.hitY, pixel)

		fn12(lg, self, v11, self.hitX, self.hitY, pixel, face)
		fn8(lg, self, v11, self.hitX, self.hitY, pixel, 18, fn10)

		if v10 < 0.05 then
			fn9(lg, v11, face, PQ.white)
		elseif v10 < 0.42 then
			local v12 = (v10 - 0.05) / 0.37

			fn11(lg, v11, 7 + floor(fn3(v12) * 5), v12 < 0.3 and 3 or v12 < 0.6 and 2 or 1, face, v12 < 0.15 and PQ.white or v12 < 0.55 and PQ.gold or PQ.bronze)
		end

		if v10 < 0.26 then
			local v13 = v10 / 0.26

			fn4(lg, v11, 0, 0, 7 - floor(v13 * 5), {
				PQ.white,
				PQ.white,
				PQ.pale,
				PQ.pale,
				PQ.gold,
				PQ.gold,
				PQ.bronze
			})
		end

		local v14 = v10 / burst

		if v10 < 0.06 then
			v1.disc(lg, v11, 0, 0, 3, PQ.white)
		elseif v14 < 0.3 then
			v1.disc(lg, v11, 0, 0, 3, PQ.pale)
			v1.disc(lg, v11, 0, 0, 1, PQ.white)
		elseif v14 < 0.5 then
			v1.disc(lg, v11, 0, 0, 2, PQ.pale)
			v1.disc(lg, v11, 0, 0, 1, PQ.white)
		elseif v14 < 0.68 then
			v1.disc(lg, v11, 0, 0, 1, PQ.pale)
			v1.color(PQ.white)
			v1.cell(lg, v11, 0, 0)
		elseif v14 < 0.8 then
			v1.color(PQ.pale)
			v1.cell(lg, v11, 0, 0)
		end

		if v10 > 0.04 then
			local v15 = 3 + floor(fn3(v14) * 9)

			for j, item in ipairs(s7) do
				local v16 = item[1] * face
				local v17 = item[2]
				local v18 = item[1] ~= 0 and item[2] ~= 0 and floor(v15 * 0.7 + 0.5) or v15

				v1.color(v14 < 0.5 and PQ.gold or PQ.bronze)
				v1.cell(lg, v11, v16 * v18, v17 * v18)
				v1.color(v14 < 0.5 and PQ.white or PQ.gold)
				v1.cell(lg, v11, v16 * (v18 - 1), v17 * (v18 - 1))
			end
		end
	elseif self.state == "fade" then
		local v19 = M.grid(self.hitX, self.hitY, pixel)

		fn8(lg, self, v19, self.hitX, self.hitY, pixel, 18, fn10)

		if M.since(self) < M.FADE * 0.6 then
			fn9(lg, v19, face, PQ.bronze)
		end
	end

	lg.pop()
end

function M.draw(self)
	if self.style == "queen" then
		return M.drawCrescentComet(self)
	end

	return M.drawStarfall(self)
end

return M
