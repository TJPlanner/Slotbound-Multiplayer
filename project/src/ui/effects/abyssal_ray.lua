-- Submodule: src.ui.effects.abyssal_ray

local M = setmetatable({}, {
	__index = function(a1, a2)
		return require("src.game.projectiles").abyssal_ray[a2]
	end
})
local floor = math.floor
local max = math.max
local min = math.min
local abs = math.abs
local sqrt = math.sqrt

local function fn1(a1, a2, a3)
	return {
		min(1, (a1 + 0.25) / 255),
		min(1, (a2 + 0.25) / 255),
		min(1, (a3 + 0.25) / 255)
	}
end

local s1 = {
	deep = fn1(57, 0, 115),
	purple = fn1(115, 16, 173),
	violet = fn1(147, 67, 217),
	orchid = fn1(174, 98, 240),
	lilac = fn1(198, 141, 247),
	pale = fn1(223, 189, 252),
	mark = fn1(214, 182, 241),
	white = fn1(255, 255, 255),
	gold = fn1(247, 247, 87),
	amber = fn1(223, 199, 111),
	ice = fn1(181, 214, 222),
	steel = fn1(140, 173, 198),
	ink = fn1(43, 41, 40)
}

M.P = s1

local s2 = {
	gold = fn1(253, 250, 122),
	amber = fn1(224, 193, 104),
	violet = fn1(164, 84, 239),
	purple = fn1(117, 12, 181),
	indigo = fn1(92, 47, 169),
	blue = fn1(87, 82, 196),
	navy = fn1(47, 43, 128),
	pink = fn1(243, 180, 255),
	blush = fn1(236, 199, 253),
	lilac = fn1(223, 189, 252),
	white = fn1(255, 255, 255),
	ice = fn1(216, 248, 248),
	steel = fn1(152, 192, 208)
}

M.PA = s2
M.PULSE, M.WIDTH = 0.12, {
	3,
	5,
	7
}

function M.density()
	local v1 = tonumber(rawget(_G, "__slotGameplayCanvasDensity"))

	if v1 and v1 > 0 then
		return v1
	end

	local prevCanvas = love.graphics.getCanvas()

	return prevCanvas and prevCanvas.getDPIScale and prevCanvas:getDPIScale() or 1
end

function M.color(a1, a2)
	love.graphics.setColor(a1[1], a1[2], a1[3], a2 or 1)
end

function M.stage(self, a1)
	local v1 = max(1, min(3, 1 + floor((a1 or 0) / (2 * (self.interval or M.INTERVAL)) + 1e-09)))

	return self.awakeningReverse and 4 - v1 or v1
end

function M.fadeOf(self)
	if self.state ~= "fade" then
		return 0
	end

	return max(0, min(1, ((self.t or 0) - (self.endT or 0)) / M.FADE))
end

function M.pulses(self)
	local list = {}
	local v1 = M.beamTime(self)

	if not v1 or self.state ~= "beam" then
		return list
	end

	for i = 1, #(self.steps or M.STEPS) do
		local v2 = 1 - (i * (self.interval or M.INTERVAL) - v1) / M.PULSE

		if v2 >= 0 and v2 < 1 then
			list[#list + 1] = {
				k = i,
				u = v2
			}
		end
	end

	return list
end

function M.line(self, a1, a2, a3, a4, a5)
	local pixel = self.pixel or 2
	local v1 = M.density()

	a1, a2 = a1 or self.ox or 0, a2 or self.oy or 0
	a1, a2 = floor(a1 * v1 + 0.5) / v1, floor(a2 * v1 + 0.5) / v1
	a3, a4 = a3 or self.ex or a1, a4 or self.ey or a2

	local v2 = (a3 - a1) / pixel
	local v3 = (a4 - a2) / pixel
	local v4 = {
		px = pixel,
		ox = a1,
		oy = a2,
		bend = a5 or 0
	}

	if abs(v2) >= abs(v3) then
		v4.major, v4.n, v4.sgn = "x", floor(abs(v2) + 0.5), v2 < 0 and -1 or 1
		v4.slope = abs(v2) > 1e-06 and v3 / abs(v2) or 0
	else
		v4.major, v4.n, v4.sgn = "y", floor(abs(v3) + 0.5), v3 < 0 and -1 or 1
		v4.slope = abs(v3) > 1e-06 and v2 / abs(v3) or 0
	end

	v4.len = sqrt(v2 * v2 + v3 * v3)
	v4.ux, v4.uy = v4.len > 1e-06 and v2 / v4.len or self.face or 1, v4.len > 1e-06 and v3 / v4.len or 0

	return v4
end

function M.at(self, a1, a2)
	local v1 = self.n > 0 and a1 / self.n or 0
	local v2 = floor(a1 * self.slope + (self.bend or 0) * 4 * v1 * (1 - v1) + 0.5) + (a2 or 0)

	if self.major == "x" then
		return a1 * self.sgn, v2
	end

	return v2, a1 * self.sgn
end

function M.cellOf(self, a1, a2)
	return floor((a1 - self.ox) / self.px + 0.5), floor((a2 - self.oy) / self.px + 0.5)
end

function M.cell(lg, a1, a2, a3)
	lg.rectangle("fill", a1.ox + (a2 - 0.5) * a1.px, a1.oy + (a3 - 0.5) * a1.px, a1.px, a1.px)
end

function M.span(lg, a1, a2, a3, a4)
	local v1, v2 = M.at(a1, a2)
	local px = a1.px

	if a1.major == "x" then
		lg.rectangle("fill", a1.ox + (v1 - 0.5) * px, a1.oy + (v2 + a3 - 0.5) * px, px, (a4 - a3 + 1) * px)
	else
		lg.rectangle("fill", a1.ox + (v1 + a3 - 0.5) * px, a1.oy + (v2 - 0.5) * px, (a4 - a3 + 1) * px, px)
	end
end

function M.band(lg, a1, a2, a3, fn, a4)
	if a4 then
		M.color(a4)
	end

	for i = max(0, a2), min(a1.n, a3) do
		local valType = type(fn) == "function" and fn(i) or fn

		if valType and valType >= 1 then
			local v1 = -floor((valType - 1) / 2)

			M.span(lg, a1, i, v1, v1 + valType - 1)
		end
	end
end

function M.disc(lg, a1, a2, a3, a4, a5)
	if a4 < 0 then
		return
	end

	if a5 then
		M.color(a5)
	end

	local px = a1.px

	for i = -a4, a4 do
		local v1 = floor(sqrt(max(0, a4 * a4 + a4 - i * i)))

		lg.rectangle("fill", a1.ox + (a2 - v1 - 0.5) * px, a1.oy + (a3 + i - 0.5) * px, (2 * v1 + 1) * px, px)
	end
end

function M.ring(lg, a1, a2, a3, a4, a5, a6, a7)
	if a4 < 0 then
		return
	end

	if a6 then
		M.color(a6)
	end

	a7 = a7 or 1

	local v1 = a4 - a5

	for i = -a4, a4 do
		local v2 = floor(i * a7 + 0.5)

		for j = -a4, a4 do
			local distSq = j * j + i * i

			if distSq <= a4 * a4 + a4 and (v1 < 0 or distSq > v1 * v1 + v1) then
				M.cell(lg, a1, a2 + j, a3 + v2)
			end
		end
	end
end

function M.star(lg, a1, a2, a3, a4, a5, a6, a7)
	M.color(a5)

	for i = 1, a4 do
		if not a7 then
			M.cell(lg, a1, a2 + i, a3)
			M.cell(lg, a1, a2 - i, a3)
			M.cell(lg, a1, a2, a3 + i)
			M.cell(lg, a1, a2, a3 - i)
		else
			M.cell(lg, a1, a2 + i, a3 + i)
			M.cell(lg, a1, a2 - i, a3 + i)
			M.cell(lg, a1, a2 + i, a3 - i)
			M.cell(lg, a1, a2 - i, a3 - i)
		end
	end

	M.color(a6 or a5)
	M.cell(lg, a1, a2, a3)
end

function M.begin(lg)
	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")
end

function M.rays(self)
	local rays = self.rays

	if not rays or #rays <= 1 then
		return {
			{
				rank = 1,
				f = 0,
				r = rays and rays[1] or self,
				L = M.line(self)
			}
		}
	end

	local v1 = {}

	for i, item in ipairs(rays) do
		v1[i] = item
	end

	table.sort(v1, function(a, b)
		local ey = a.ey or 0
		local ey2 = b.ey or 0

		if abs(ey - ey2) > 0.5 then
			return ey < ey2
		end

		return a.index < b.index
	end)

	local v2 = {}

	for j, item2 in ipairs(v1) do
		local v3 = #v1 == 1 and 0 or (j - 1) / (#v1 - 1) * 2 - 1

		if #v1 == 2 then
			v3 = v3 * 0.6
		end

		local v4 = M.line(self, nil, nil, item2.ex, item2.ey)
		local v5 = min(10, max(3, v4.n * 0.14)) * v3

		if v4.major == "y" then
			v5 = v5 * (v4.sgn < 0 and 1 or -1)
		end

		v2[item2.index or j] = {
			r = item2,
			L = M.line(self, nil, nil, item2.ex, item2.ey, v5),
			rank = j,
			f = v3
		}
	end

	local list = {}

	for k = 1, #rays do
		list[#list + 1] = v2[k]
	end

	return list
end

function M.drawPlain(self)
	local v1 = M.beamTime(self)

	if self.finished or not v1 then
		return
	end

	local lg = love.graphics

	M.begin(lg)

	local v2 = self.style == "arcane" and {
		edge = s2.violet,
		body = s2.pink,
		glow = s2.lilac
	} or {
		edge = s1.violet,
		body = s1.pale,
		glow = s1.lilac
	}
	local v3 = M.stage(self, min(v1, self.beam or M.BEAM))
	local fn = floor(M.WIDTH[v3] * (1 - M.fadeOf(self)) + 0.5)

	if fn >= 1 then
		local v4 = M.rays(self)

		for i, item in ipairs(v4) do
			local v5 = item.L

			M.band(lg, v5, 0, v5.n, fn, v2.edge)
			M.band(lg, v5, 0, v5.n, fn - 2, v2.body)
			M.band(lg, v5, 0, v5.n, 1, s1.white)

			local v6, v7 = M.at(v5, v5.n)

			M.disc(lg, v5, v6, v7, floor((fn + 1) / 2), v2.glow)
			M.disc(lg, v5, v6, v7, floor((fn - 1) / 2), s1.white)
		end

		local v8 = v4[1].L

		M.disc(lg, v8, 0, 0, floor((fn - 1) / 2), v2.body)
		M.color(s1.white)
		M.cell(lg, v8, 0, 0)
	end

	lg.pop()
end

local function fn2(a1, a2)
	local sinA = math.sin((a1 or 0) * 0.0131 + a2 * 12.9898) * 43758.5453

	return sinA - floor(sinA)
end

local function fn3(a1)
	return max(0, min(1, a1))
end

local function fn4(a1)
	a1 = fn3(a1)

	return 1 - (1 - a1)^3
end

M.EXTEND, M.MUZZLE, M.FLICK = 0.09, 0.16, 0.05
M.BOLT = {
	{
		{
			3,
			s1.lilac
		},
		{
			1,
			s1.white
		}
	},
	{
		{
			5,
			s1.violet
		},
		{
			3,
			s1.pale
		},
		{
			1,
			s1.white
		}
	},
	{
		{
			7,
			s1.purple
		},
		{
			5,
			s1.orchid
		},
		{
			3,
			s1.pale
		},
		{
			1,
			s1.white
		}
	}
}
M.FORKS = {
	1,
	2,
	4
}

local function fn5(lg, a1, a2, a3, a4, a5, a6, a7, a8)
	for i = 1, a5 do
		local v1 = (fn2(a6, i) - 0.5) * 1.6

		a2, a3 = a2 + math.cos(a4 + v1), a3 + math.sin(a4 + v1)

		M.color(i == a5 and a7 or a8)
		M.cell(lg, a1, floor(a2 + 0.5), floor(a3 + 0.5))
	end
end

local function fn6(a1, a2)
	local v1

	for i, item in ipairs(a1.hits or {}) do
		local v2 = (a1.t or 0) - item.t

		if v2 >= 0 and v2 < a2 and (not v1 or item.t > v1.t) then
			v1 = item
		end
	end

	return v1, v1 and (a1.t or 0) - v1.t
end

function M.drawBolt(self)
	if self.finished then
		return
	end

	local lg = love.graphics
	local v1 = M.line(self)
	local elapsed = self.t or 0
	local v2 = M.beamTime(self)
	local v3 = M.fadeOf(self)
	local v4 = floor(elapsed / M.FLICK)
	local v5 = math.pi * 2

	M.begin(lg)

	if not v2 then
		local v6 = fn3(elapsed / (self.windup or require("src.game.unit_abilities").abyssal_ray.WINDUP))

		for i = 1, 1 + floor(v6 * 4) do
			local v7 = fn2(v4, i) * v5
			local v8 = 4 + 6 * (1 - v6)

			fn5(lg, v1, math.cos(v7) * v8, math.sin(v7) * v8, v7 + math.pi, floor(v8) - 1, v4 * 7 + i, s1.white, s1.lilac)
		end

		if v6 > 0.78 then
			local v9 = floor((v6 - 0.78) / 0.22 * 3)

			M.disc(lg, v1, 0, 0, 1 + v9, s1.pale)
			M.disc(lg, v1, 0, 0, v9, s1.white)
		end

		lg.pop()

		return
	end

	local v10 = M.stage(self, min(v2, self.beam or M.BEAM))
	local v11 = floor(v1.n * min(1, v2 / M.EXTEND) + 0.5)
	local v12, v13 = M.at(v1, v11)
	local v14 = v11 >= v1.n
	local v15 = v10 > 1 and min(v2, self.beam or M.BEAM) - (v10 - 1) * 2 * (self.interval or M.INTERVAL) or nil
	local angle = math.atan2(v1.uy, v1.ux)
	local total = 0
	local v16 = {}

	for j = 0, v1.n do
		if j % 3 == 0 then
			total = total + floor(fn2(v4, j) * 3) - 1
		end

		local v17 = min(j, v1.n - j)

		v16[j] = max(-v17, min(v17, max(-2 - v10, min(2 + v10, total))))
	end

	local v18 = floor(v3 * 4 + 0.5) * 2
	local v19 = v15 and v15 < 0.1 and 2 or 0
	local v20, v21 = fn6(self, 0.34)
	local v22 = v20 and v21 < 0.06 or v15 and v15 < 0.08
	local BOLT = M.BOLT[v10]

	for k, item in ipairs(BOLT) do
		M.color(v22 and k >= #BOLT - 1 and s1.white or item[2])

		for i2 = 0, v11 do
			local v23 = min(item[1] - v18 + v19, 1 + 2 * i2)

			if v23 >= 1 then
				local v24 = v16[i2] - floor((v23 - 1) / 2)

				M.span(lg, v1, i2, v24, v24 + v23 - 1)
			end
		end
	end

	if v3 < 0.75 then
		M.color(s1.white)

		for i3, pulse in ipairs(M.pulses(self)) do
			local v25 = floor(pulse.u * v1.n + 0.5)

			for i4 = v25 - 3, v25 do
				if v16[i4] then
					M.span(lg, v1, i4, v16[i4] - 1, v16[i4] + 1)
				end
			end
		end

		if self.state == "beam" and v14 then
			for i5 = 1, M.FORKS[v10] do
				local v26 = 6 + floor(fn2(v4 + 5, i5) * max(1, v1.n - 12))
				local v27 = fn2(v4 + 9, i5) < 0.5 and -1 or 1
				local v28, v29 = M.at(v1, v26, v16[v26] or 0)

				fn5(lg, v1, v28, v29, angle + v27 * (1 + fn2(v4, i5 + 20) * 0.5), 3 + floor(fn2(v4, i5 + 40) * (2 + v10 * 2)), v4 * 13 + i5, s1.pale, s1.lilac)
			end
		end
	end

	if not v14 then
		M.disc(lg, v1, v12, v13, 2, s1.pale)
		M.disc(lg, v1, v12, v13, 1, s1.white)
	end

	if v3 < 0.5 then
		M.disc(lg, v1, 0, 0, 2, s1.pale)
		M.color(s1.white)
		M.cell(lg, v1, 0, 0)

		for i6 = 1, 2 do
			local v30 = fn2(v4, i6 + 60) * v5

			fn5(lg, v1, math.cos(v30) * 2, math.sin(v30) * 2, v30, 3 + v10, v4 * 3 + i6, s1.white, s1.lilac)
		end

		if v14 then
			local v31 = 1 + v10

			M.ring(lg, v1, v12, v13, v31 + 1, 2, s1.purple)
			M.disc(lg, v1, v12, v13, v31 - 1, v4 % 2 == 0 and s1.white or s1.pale)

			if self.state == "beam" then
				for i7 = 1, 1 + v10 do
					local v32 = fn2(v4, i7 + 80) * v5

					fn5(lg, v1, v12 + math.cos(v32) * v31, v13 + math.sin(v32) * v31, v32, 2 + v10, v4 * 5 + i7, s1.white, s1.lilac)
				end
			end
		end
	end

	if v2 < M.MUZZLE then
		local v33 = v2 / M.MUZZLE

		M.ring(lg, v1, 0, 0, 3 + floor(6 * fn4(v33)), 2, v33 < 0.4 and s1.white or s1.violet)
		M.star(lg, v1, 0, 0, 6 - floor(4 * v33), s1.pale, s1.white, false)
	end

	if v20 then
		local v34, v35 = M.cellOf(v1, v20.x, v20.y)
		local v36 = v20.index >= #(self.steps or M.STEPS)

		if v21 < 0.14 then
			local v37 = v36 and 8 or 4

			for i8 = 1, v37 do
				local v38 = i8 / v37 * v5 + fn2(v20.index, i8)

				fn5(lg, v1, v34 + math.cos(v38) * 3, v35 + math.sin(v38) * 3, v38, v36 and 9 or 5, v20.index * 11 + i8, s1.white, s1.pale)
			end

			M.disc(lg, v1, v34, v35, 1 + v10 - floor(v21 / 0.14 * 3), s1.white)
		end

		if v36 then
			local v39 = v21 / 0.34

			M.ring(lg, v1, v34, v35, 5 + floor(10 * fn4(v39)), 2, v39 < 0.3 and s1.white or v39 < 0.6 and s1.pale or s1.violet)
		end
	end

	if self.swingT and elapsed - self.swingT < 0.2 then
		for i9 = 1, 4 do
			fn5(lg, v1, v12, v13, angle + i9 * v5 / 4, 5, v4 + i9, s1.white, s1.pale)
		end
	end

	lg.pop()
end

M.STORM = {
	{
		{
			3,
			s2.violet
		},
		{
			1,
			s2.white
		}
	},
	{
		{
			5,
			s2.purple
		},
		{
			3,
			s2.pink
		},
		{
			1,
			s2.white
		}
	},
	{
		{
			7,
			s2.blue
		},
		{
			5,
			s2.violet
		},
		{
			3,
			s2.pink
		},
		{
			1,
			s2.white
		}
	}
}

local function fn7(a1, a2, a3, a4)
	local total = 0
	local v1 = {}

	for i = 0, a1.n do
		if i % 3 == 0 then
			total = total + floor(fn2(a2 + a3, i) * 3) - 1
		end

		local v2 = min(i, a1.n - i)

		v1[i] = max(-v2, min(v2, max(-2 - a4, min(2 + a4, total))))
	end

	return v1
end

local function fn8(a1, a2)
	local list = {}
	local v1

	for i, item in ipairs(a1.hits or {}) do
		local v2 = (a1.t or 0) - item.t

		if v2 >= 0 and v2 < a2 and (not v1 or v1 < item.t) then
			v1 = item.t
		end
	end

	if not v1 then
		return list, nil
	end

	for j, item2 in ipairs(a1.hits) do
		if item2.t == v1 then
			list[#list + 1] = item2
		end
	end

	return list, (a1.t or 0) - v1
end

function M.drawStorm(self)
	if self.finished then
		return
	end

	local lg = love.graphics
	local v1 = math.pi * 2
	local elapsed = self.t or 0
	local v2 = M.beamTime(self)
	local v3 = M.fadeOf(self)
	local v4 = floor(elapsed / M.FLICK)
	local v5 = M.rays(self)
	local v6 = v5[1].L

	M.begin(lg)

	if not v2 then
		local v7 = fn3(elapsed / (self.windup or require("src.game.unit_abilities").abyssal_ray.WINDUP))

		for i = 1, 2 + floor(v7 * 6) do
			local v8 = fn2(v4, i) * v1
			local v9 = 5 + 8 * (1 - v7)

			fn5(lg, v6, math.cos(v8) * v9, math.sin(v8) * v9, v8 + math.pi, floor(v9) - 2, v4 * 7 + i, s2.white, i % 2 == 0 and s2.gold or s2.pink)
		end

		M.disc(lg, v6, 0, 0, floor(v7 * 3), s2.blush)

		if v7 > 0.75 then
			local v10 = floor((v7 - 0.75) / 0.25 * 4)

			M.disc(lg, v6, 0, 0, 1 + v10, s2.blush)
			M.disc(lg, v6, 0, 0, v10, s2.white)
		end

		lg.pop()

		return
	end

	local v11 = M.stage(self, min(v2, self.beam or M.BEAM))
	local v12 = min(1, v2 / M.EXTEND)

	for j, item in ipairs(v5) do
		item.n = floor(item.L.n * v12 + 0.5)
		item.hx, item.hy = M.at(item.L, item.n)
		item.reached = item.n >= item.L.n
		item.walk = fn7(item.L, v4, item.rank * 101, v11)
	end

	local v13 = v11 > 1 and min(v2, self.beam or M.BEAM) - (v11 - 1) * 2 * (self.interval or M.INTERVAL) or nil
	local v14, v15 = fn8(self, 0.4)
	local v16 = #v14 > 0 and v15 < 0.06 or v13 and v13 < 0.08
	local v17 = floor(v3 * 4 + 0.5) * 2
	local v18 = v13 and v13 < 0.1 and 2 or 0
	local STORM = M.STORM[v11]

	for k, item2 in ipairs(v5) do
		for i2, item3 in ipairs(STORM) do
			M.color(v16 and i2 >= #STORM - 1 and s2.white or item3[2])

			for i3 = 0, item2.n do
				local v19 = min(item3[1] - v17 + v18, 1 + 2 * i3)

				if v19 >= 1 then
					local v20 = item2.walk[i3] - floor((v19 - 1) / 2)

					M.span(lg, item2.L, i3, v20, v20 + v19 - 1)
				end
			end
		end
	end

	if v3 < 0.75 then
		M.color(s2.white)

		for i4, item4 in ipairs(v5) do
			for i5, pulse in ipairs(M.pulses(self)) do
				local v21 = floor(pulse.u * item4.L.n + 0.5)

				for i6 = v21 - 3, v21 do
					if item4.walk[i6] then
						M.span(lg, item4.L, i6, item4.walk[i6] - 1, item4.walk[i6] + 1)
					end
				end
			end
		end

		if self.state == "beam" then
			for i7, item5 in ipairs(v5) do
				if item5.reached then
					local angle = math.atan2(item5.L.uy, item5.L.ux)

					for i8 = 1, M.FORKS[v11] do
						local v22 = 6 + floor(fn2(v4 + 5 + item5.rank, i8) * max(1, item5.L.n - 12))
						local v23 = fn2(v4 + 9 + item5.rank, i8) < 0.5 and -1 or 1
						local v24, v25 = M.at(item5.L, v22, item5.walk[v22] or 0)

						fn5(lg, item5.L, v24, v25, angle + v23 * (1 + fn2(v4, i8 + 20) * 0.5), 3 + floor(fn2(v4 + item5.rank, i8 + 40) * (2 + v11 * 2)), v4 * 13 + i8 + item5.rank * 3, s2.gold, s2.amber)
					end
				end
			end

			if v11 >= 2 and #v5 > 1 then
				for i9 = 1, v11 == 2 and 1 or 3 do
					local v26 = v5[1 + floor(fn2(v4 + 3, i9) * (#v5 - 1))]
					local v27

					for i10, item6 in ipairs(v5) do
						if item6.rank == v26.rank + 1 then
							v27 = item6
						end
					end

					if v27 and v26.reached and v27.reached then
						local v28 = 0.25 + fn2(v4 + 7, i9) * 0.5
						local v29 = floor(v28 * v26.L.n + 0.5)
						local v30 = floor(v28 * v27.L.n + 0.5)
						local v31, v32 = M.at(v26.L, v29, v26.walk[v29] or 0)
						local v33, v34 = M.at(v27.L, v30, v27.walk[v30] or 0)
						local v35 = floor(math.sqrt((v33 - v31)^2 + (v34 - v32)^2) + 0.5)

						if v35 >= 2 then
							fn5(lg, v6, v31, v32, math.atan2(v34 - v32, v33 - v31), v35, v4 * 11 + i9, s2.white, s2.pink)
						end
					end
				end
			end
		end
	end

	for i11, item7 in ipairs(v5) do
		if not item7.reached then
			M.disc(lg, item7.L, item7.hx, item7.hy, 2, s2.pink)
			M.disc(lg, item7.L, item7.hx, item7.hy, 1, s2.white)
		end
	end

	if v3 < 0.5 then
		M.disc(lg, v6, 0, 0, 3, s2.blush)
		M.disc(lg, v6, 0, 0, 1, s2.white)

		for i12 = 1, 3 do
			local v36 = fn2(v4, i12 + 60) * v1

			fn5(lg, v6, math.cos(v36) * 3, math.sin(v36) * 3, v36, 3 + v11, v4 * 3 + i12, s2.white, s2.gold)
		end

		M.color(s2.white)

		for i13 = 0, 3 do
			local v37 = elapsed * 4 + i13 * v1 / 4

			M.cell(lg, v6, floor(math.cos(v37) * 7 + 0.5), floor(math.sin(v37) * 7 + 0.5))
		end

		local v38 = {}
		local seen = {}

		for i14, item8 in ipairs(v5) do
			if item8.reached then
				local v39 = item8.hx .. "," .. item8.hy

				v38[v39] = (v38[v39] or 0) + 1
			end
		end

		for i15, item9 in ipairs(v5) do
			local v40 = item9.hx .. "," .. item9.hy

			if item9.reached and not seen[v40] then
				seen[v40] = true

				local v41 = 1 + v11 + (v38[v40] - 1)

				M.ring(lg, item9.L, item9.hx, item9.hy, v41 + 1, 2, s2.violet)
				M.disc(lg, item9.L, item9.hx, item9.hy, v41 - 1, v4 % 2 == 0 and s2.white or s2.blush)

				if self.state == "beam" then
					for i16 = 1, 1 + v11 + v38[v40] do
						local v42 = fn2(v4 + item9.rank, i16 + 80) * v1

						fn5(lg, item9.L, item9.hx + math.cos(v42) * v41, item9.hy + math.sin(v42) * v41, v42, 2 + v11, v4 * 5 + i16, s2.white, s2.pink)
					end
				end
			end
		end
	end

	if v13 and v13 < 0.25 then
		local v43 = v13 / 0.25

		M.ring(lg, v6, 0, 0, 4 + floor(8 * v43), 2, v43 < 0.4 and s2.white or s2.gold)
	end

	if v2 < M.MUZZLE then
		local v44 = v2 / M.MUZZLE

		M.ring(lg, v6, 0, 0, 4 + floor(8 * fn4(v44)), 2, v44 < 0.4 and s2.white or s2.gold)
		M.star(lg, v6, 0, 0, 8 - floor(5 * v44), s2.blush, s2.white, false)
		M.star(lg, v6, 0, 0, 5 - floor(3 * v44), s2.blush, s2.white, true)
	end

	for i17, item10 in ipairs(v14) do
		local v45, v46 = M.cellOf(v6, item10.x, item10.y)
		local v47 = (item10.count or 1) - 1
		local v48 = item10.index >= #(self.steps or M.STEPS)

		if v15 < 0.14 then
			local v49 = v48 and 12 or 5 + 2 * v47

			for i18 = 1, v49 do
				local v50 = i18 / v49 * v1 + fn2(item10.index + v45, i18)

				fn5(lg, v6, v45 + math.cos(v50) * 3, v46 + math.sin(v50) * 3, v50, v48 and 10 or 5 + v47, item10.index * 11 + i18, s2.white, s2.gold)
			end

			M.disc(lg, v6, v45, v46, 1 + v11 + v47 - floor(v15 / 0.14 * 3), s2.white)
		end

		if v48 then
			if v15 < 0.16 then
				local v51 = v45

				for i19 = v46 - 40, v46 do
					if (i19 - v46 + 40) % 3 == 0 then
						v51 = v45 + floor(fn2(v4 + v45, i19) * 3) - 1
					end

					M.color(s2.violet)
					M.cell(lg, v6, v51 - 2, i19)
					M.cell(lg, v6, v51 + 2, i19)
					M.color(s2.pink)
					M.cell(lg, v6, v51 - 1, i19)
					M.cell(lg, v6, v51 + 1, i19)
					M.color(s2.white)
					M.cell(lg, v6, v51, i19)
				end
			end

			local v52 = v15 / 0.4

			M.ring(lg, v6, v45, v46, 5 + v47 + floor((11 + 2 * v47) * fn4(v52)), 2, v52 < 0.25 and s2.white or v52 < 0.6 and s2.gold or s2.violet)

			if v52 > 0.15 then
				M.ring(lg, v6, v45, v46, 3 + floor(7 * fn4((v52 - 0.15) / 0.85)), 2, s2.pink)
			end
		end
	end

	for i20, item11 in ipairs(v5) do
		if item11.r.swingT and elapsed - item11.r.swingT < 0.2 then
			local angle2 = math.atan2(item11.L.uy, item11.L.ux)

			for i21 = 1, 4 do
				fn5(lg, item11.L, item11.hx, item11.hy, angle2 + i21 * v1 / 4, 5, v4 + i21, s2.white, s2.gold)
			end
		end
	end

	lg.pop()
end

function M.drawAwakened(self)
	if self.finished then
		return
	end

	local lg = love.graphics

	M.begin(lg)

	local v1 = M.beamTime(self)
	local elapsed = self.t or 0

	local function fn9(a1)
		a1 = max(0, min(1, a1))

		return a1 * a1 * (3 - 2 * a1)
	end

	local v2 = 1 - fn9(M.fadeOf(self))
	local v3 = fn9(elapsed / 0.12)
	local v4 = M.rays(self)
	local v5 = M.stage(self, min(v1 or 0, self.beam or M.BEAM))
	local v6 = min(1, 3 / max(1, #v4)) * v2 * v3

	local function fn10(a1, a2)
		lg.setColor(a1[1], a1[2], a1[3], min(a2 or 1, a1 == s2.white and 0.45 or 1) * v6)
	end

	local function fn11(a1, a2, a3, a4, a5, a6)
		fn10(a5, a6)

		for i3 = -a4, a4 do
			for i4 = -a4, a4 do
				if a4 >= abs(i4) + abs(i3) then
					M.cell(lg, a1, a2 + i4, a3 + i3)
				end
			end
		end
	end

	if not v1 then
		local v7 = v4[1].L
		local v8 = fn9(elapsed / (self.windup or 0.4))

		fn11(v7, 0, 0, 1 + floor(3 * v8), s2.violet, 0.7)
		fn11(v7, 0, 0, 1 + floor(v8), s2.pink, 0.5)
		lg.pop()

		return
	end

	local v9 = fn9(v1 / 0.12)

	for i, item in ipairs(v4) do
		local v10 = floor(item.L.n * v9 + 0.5)

		for j, item2 in ipairs({
			{
				3 + 2 * v5,
				s2.violet,
				0.65
			},
			{
				1 + 2 * v5,
				s2.pink,
				0.48
			},
			{
				1,
				s2.white,
				0.35
			}
		}) do
			fn10(item2[2], item2[3])

			for k = 0, v10 do
				local v11 = min(item2[1], 1 + 2 * k)
				local v12 = floor(math.sin(k * 0.18 + v1 * 1.6 + item.rank) * 0.55 + 0.5)

				M.span(lg, item.L, k, v12 - floor(v11 / 2), v12 + floor(v11 / 2))
			end
		end
	end

	fn11(v4[1].L, 0, 0, 2, s2.gold, 0.5)

	local seen = {}

	for i2, item3 in ipairs(self.hits or {}) do
		local v13 = elapsed - (item3.t or 0)

		if v13 >= 0 and v13 <= 0.4 then
			local v14 = tostring(item3.x) .. ":" .. tostring(item3.y)

			if not seen[v14] then
				seen[v14] = true

				local v15 = fn9(v13 / 0.08) * (1 - fn9((v13 - 0.08) / 0.32))
				local v16 = {
					ox = item3.x,
					oy = item3.y,
					px = self.pixel or 2
				}

				fn11(v16, 0, 0, 3, s2.lilac, 0.5 * v15)
				fn11(v16, 0, 0, 1, s2.white, 0.4 * v15)
			end
		end
	end

	lg.pop()
end

function M.draw(self)
	if self.awakeningVariant then
		return M.drawAwakened(self)
	end

	if self.style == "arcane" then
		return M.drawStorm(self)
	end

	return M.drawBolt(self)
end

return M
