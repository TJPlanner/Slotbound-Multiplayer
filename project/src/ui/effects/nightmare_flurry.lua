-- Submodule: src.ui.effects.nightmare_flurry

local abyssal_ray = require("src.ui.effects.abyssal_ray")

local M = setmetatable({}, {
	__index = function(a1, a2)
		return require("src.game.unit_abilities").nightmare_flurry[a2]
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
	bright = fn1(72, 208, 96),
	green = fn1(32, 152, 48),
	deep = fn1(24, 104, 32),
	white = fn1(255, 255, 255),
	pale = fn1(216, 248, 248),
	ice = fn1(181, 214, 222),
	steel = fn1(152, 192, 208),
	slate = fn1(140, 173, 198),
	teal = fn1(96, 136, 152),
	indigo = fn1(79, 79, 119),
	night = fn1(55, 55, 87),
	dusk = fn1(119, 119, 151),
	mist = fn1(167, 167, 191),
	ink = fn1(43, 41, 40)
}

M.P = s1

function M.begin(lg)
	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")
end

function M.grid(self)
	local ox = self.ox or 0
	local oy = self.oy or 0
	local v1 = (self.face or 1) < 0 and -1 or 1
	local pixel = self.pixel or 2
	local v2 = max(2, floor(((self.hx or ox) - ox) * v1 / pixel + 0.5))
	local v3 = abyssal_ray.line(self, ox, oy, ox + v1 * v2 * pixel, self.hy or oy)

	if v3.major ~= "x" or v3.sgn ~= v1 then
		v3.major, v3.sgn, v3.slope = "x", v1, 0
	end

	v3.hit, v3.n = v2, 999

	return v3
end

function M.spot(self, a1, a2)
	local v1 = abyssal_ray.density()

	return {
		major = "x",
		bend = 0,
		n = 999,
		slope = 0,
		px = self.pixel or 2,
		ox = floor(a1 * v1 + 0.5) / v1,
		oy = floor(a2 * v1 + 0.5) / v1,
		sgn = (self.face or 1) < 0 and -1 or 1
	}
end

function M.reach(a1, a2)
	return a2.hit
end

function M.age(nightmareFlurryFx, stab)
	return (nightmareFlurryFx.t or 0) - (stab.at or 0)
end

function M.charge(nightmareFlurryFx)
	if #(nightmareFlurryFx.stabs or {}) > 0 or nightmareFlurryFx.endT then
		return nil
	end

	return min(1, (nightmareFlurryFx.t or 0) / max(0.01, nightmareFlurryFx.firstAt or 0.26))
end

function M.drawPlain(nightmareFlurryFx)
	if nightmareFlurryFx.finished or not nightmareFlurryFx.ox then
		return
	end

	local lg = love.graphics
	local v1 = abyssal_ray

	M.begin(lg)

	local v2 = M.grid(nightmareFlurryFx)
	local v3 = M.reach(nightmareFlurryFx, v2)

	for i, stab in ipairs(nightmareFlurryFx.stabs or {}) do
		local v4 = M.age(nightmareFlurryFx, stab)
		local big = stab.big and 0.1 or 0.06
		local big2 = stab.big and 0.22 or 0.14

		if v4 >= 0 and v4 < big2 then
			local v5 = floor((v3 + (stab.big and 10 or 5)) * min(1, v4 / 0.04) + 0.5)
			local v6 = floor(v5 * max(0, (v4 - big) / (big2 - big)) + 0.5)
			local big3 = stab.big and 5 or 3

			v1.band(lg, v2, v6, v5, big3, s1.green)
			v1.band(lg, v2, v6, v5, big3 - 2, s1.bright)
			v1.band(lg, v2, v6, v5, 1, s1.white)

			if not stab.miss and v4 < 0.12 then
				local v7, v8 = v1.at(v2, v3)

				v1.star(lg, v2, v7, v8, stab.big and 5 or 3, s1.bright, s1.white)
			end
		end
	end

	lg.pop()
end

local proxy = setmetatable({}, {
	__mode = "k"
})

function M.mask(self, a1)
	local qx, qy, qw, qh = a1:getViewport()
	local v1 = proxy[self]

	if not v1 then
		v1 = {}
		proxy[self] = v1
	end

	local v2 = qx .. ":" .. qy

	if v1[v2] then
		return v1[v2]
	end

	local v3 = {
		bottom = -1,
		w = qw,
		h = qh,
		solid = {},
		list = {},
		outline = {},
		ring = {},
		topY = qh
	}

	for i = 0, qh - 1 do
		for j = 0, qw - 1 do
			local pxR, pxG, pxB, pxA = self:getPixel(qx + j, qy + i)

			if pxA > 0 then
				v3.solid[i * 1000 + j] = true
				v3.list[#v3.list + 1] = {
					x = j,
					y = i
				}
				v3.bottom, v3.topY = max(v3.bottom, i), min(v3.topY, i)
			end
		end
	end

	local function fn6(a2, a3)
		return v3.solid[a3 * 1000 + a2] == true
	end

	local v4 = {}

	for k = -2, qh + 1 do
		for i2 = -2, qw + 1 do
			if not fn6(i2, k) and (fn6(i2 - 1, k) or fn6(i2 + 1, k) or fn6(i2, k - 1) or fn6(i2, k + 1)) then
				v3.outline[#v3.outline + 1] = {
					x = i2,
					y = k
				}
				v4[k * 1000 + i2] = true
			end
		end
	end

	for i3 = -3, qh + 2 do
		for i4 = -3, qw + 2 do
			if not fn6(i4, i3) and not v4[i3 * 1000 + i4] and (v4[i3 * 1000 + i4 - 1] or v4[i3 * 1000 + i4 + 1] or v4[(i3 - 1) * 1000 + i4] or v4[(i3 + 1) * 1000 + i4]) then
				v3.ring[#v3.ring + 1] = {
					x = i4,
					y = i3
				}
			end
		end
	end

	v1[v2] = v3

	return v3
end

function M.layer(self, a1)
	self.layers = self.layers or {
		self.outline,
		self.ring
	}

	local layerSeen = self.layerSeen

	if not layerSeen then
		layerSeen = {}

		for i in pairs(self.solid) do
			layerSeen[i] = true
		end

		for j, layer in ipairs(self.layers) do
			for k, item in ipairs(layer) do
				layerSeen[item.y * 1000 + item.x] = true
			end
		end

		self.layerSeen = layerSeen
	end

	while a1 > #self.layers do
		local list = {}

		for i2, layer2 in ipairs(self.layers[#self.layers]) do
			for i3, item2 in ipairs({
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
				local v1 = layer2.x + item2[1]
				local v2 = layer2.y + item2[2]

				if not layerSeen[v2 * 1000 + v1] then
					layerSeen[v2 * 1000 + v1] = true
					list[#list + 1] = {
						x = v1,
						y = v2
					}
				end
			end
		end

		self.layers[#self.layers + 1] = list
	end

	return self.layers[a1]
end

M.PA = {
	bright = s1.bright,
	green = s1.green,
	deep = s1.deep,
	white = s1.white,
	light = fn1(156, 238, 145),
	mint = fn1(222, 255, 218)
}

function M.view(a1, a2, a3, a4, a5, a6, a7, a8)
	if not a1 or not a2 then
		return nil
	end

	return {
		data = a1,
		quad = a2,
		x = a3 or 0,
		y = a4 or 0,
		sx = a5 or 2,
		sy = a6 or 2,
		ox = a7 or 0,
		oy = a8 or 0
	}
end

function M.cellAt(lg, a1, a2, a3)
	local sx = math.abs(a1.sx)
	local sy = math.abs(a1.sy)
	local v1 = a1.x + (a2 - a1.ox) * a1.sx

	if a1.sx < 0 then
		v1 = v1 - sx
	end

	lg.rectangle("fill", v1, a1.y + (a3 - a1.oy) * a1.sy, sx, sy)
end

local function fn2(lg, a1, a2, a3, fn)
	abyssal_ray.color(a3)

	for i, item in ipairs(a2) do
		if not fn or fn(item) then
			M.cellAt(lg, a1, item.x, item.y)
		end
	end
end

function M.phase(nightmareFlurryFx)
	local v1 = M.charge(nightmareFlurryFx)

	if v1 then
		return "charge", v1
	end

	if not nightmareFlurryFx.endT then
		return "on", 0
	end

	return "end", (nightmareFlurryFx.t or 0) - nightmareFlurryFx.endT
end

local function fn3(nightmareFlurryFx)
	local stabs = nightmareFlurryFx.stabs or {}

	return stabs[#stabs]
end

function M.drawAura(nightmareFlurryFx, a1)
	if not nightmareFlurryFx or not a1 or nightmareFlurryFx.finished then
		return
	end

	local lg = love.graphics

	M.begin(lg)

	local v1 = M.mask(a1.data, a1.quad)
	local v2, v3 = M.phase(nightmareFlurryFx)
	local v4 = v1.bottom - v1.topY + 6

	if v2 == "charge" then
		local v5 = v1.bottom + 3 - floor(v4 * v3)

		fn2(lg, a1, v1.outline, s1.bright, function(a2)
			return a2.y >= v5
		end)

		if v3 > 0.55 then
			local v6 = v1.bottom + 3 - floor(v4 * (v3 - 0.55) / 0.45)

			fn2(lg, a1, v1.ring, s1.green, function(a2)
				return a2.y >= v6
			end)
		end
	elseif v2 == "on" or v3 < 0.3 then
		local v7 = fn3(nightmareFlurryFx)
		local v8 = v7 and (nightmareFlurryFx.t or 0) - v7.at < 0.07

		if v2 ~= "end" or not (v3 >= 0.12) then
			fn2(lg, a1, v1.ring, v8 and s1.bright or s1.green)
		end

		fn2(lg, a1, v1.outline, v8 and s1.white or s1.bright)
	end

	lg.pop()
end

function M.drawSparks(nightmareFlurryFx, a1)
	if not nightmareFlurryFx or not a1 or nightmareFlurryFx.finished then
		return
	end

	local lg = love.graphics

	M.begin(lg)

	local v1 = M.mask(a1.data, a1.quad)

	for i, stab in ipairs(nightmareFlurryFx.stabs or {}) do
		local v2 = M.age(nightmareFlurryFx, stab)

		if v2 >= 0 and v2 < 0.4 and #v1.outline > 0 then
			abyssal_ray.color(v2 < 0.12 and s1.white or v2 < 0.26 and s1.bright or s1.green)

			for j = 1, stab.big and 9 or 5 do
				local outline = v1.outline[(stab.k * 37 + j * 53) % #v1.outline + 1]

				M.cellAt(lg, a1, outline.x + floor(math.sin(j * 2.1) * v2 * 12 + 0.5), outline.y - floor(v2 * (22 + j % 3 * 8) + 0.5))
			end
		end
	end

	lg.pop()
end

function M.crescent(lg, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10)
	local v1 = max(6, floor(a7 * a5 * 1.6))

	for i = 0, v1 do
		local v2 = i / v1

		if a9 <= v2 and v2 <= a10 then
			local v3 = a6 - a7 / 2 + a7 * v2
			local v4 = max(1, floor(a8 * math.sin(math.pi * v2) + 0.5))

			for j = 0, v4 - 1 do
				local v5 = a5 - j

				abyssal_ray.color((j == 0 or v4 >= 3 and j == v4 - 1) and s1.bright or s1.white)
				abyssal_ray.cell(lg, a1, a2 + floor(math.cos(v3) * v5 * a4 + 0.5), a3 + floor(math.sin(v3) * v5 + 0.5))
			end
		end
	end
end

function M.sweep(a1, a2, a3)
	return max(0, (a1 - a2 * 0.8) / (a3 - a2 * 0.8)), min(1, a1 / a2)
end

function M.drawCuts(nightmareFlurryFx)
	if nightmareFlurryFx.finished or not nightmareFlurryFx.hx and not nightmareFlurryFx.ox then
		return
	end

	local lg = love.graphics
	local v1 = abyssal_ray

	M.begin(lg)

	local v2 = M.spot(nightmareFlurryFx, nightmareFlurryFx.hx or nightmareFlurryFx.ox, nightmareFlurryFx.hy or nightmareFlurryFx.oy)
	local v3 = (nightmareFlurryFx.face or 1) < 0 and -1 or 1

	for i, stab in ipairs(nightmareFlurryFx.stabs or {}) do
		local v4 = M.age(nightmareFlurryFx, stab)

		if not stab.miss and v4 >= 0 then
			if v4 < (stab.big and 0.1 or 0.06) then
				local big = stab.big and (v4 < 0.05 and 3 or 2) or v4 < 0.03 and 2 or 1

				v1.disc(lg, v2, 0, 0, big, s1.bright)
				v1.disc(lg, v2, 0, 0, big - 1, s1.white)
			end

			if stab.big then
				if v4 < 0.3 then
					local v5, v6 = M.sweep(v4, 0.06, 0.3)

					M.crescent(lg, v2, -3, 0, v3, 12, 0, 2.6, 3, v5, v6)
					M.crescent(lg, v2, -1, 0, v3, 8, 0, 2.2, 2, v5, v6)
				end
			elseif v4 < 0.18 then
				local v7, v8 = M.sweep(v4, 0.04, 0.18)

				M.crescent(lg, v2, -4, stab.k == 1 and 3 or -3, v3, 8, stab.k == 1 and -0.7 or 0.7, 2.3, 2, v7, v8)
			end
		end
	end

	lg.pop()
end

local PA = M.PA

function M.topEdge(self)
	if self.topEdge then
		return self.topEdge
	end

	local list = {}

	for i in pairs(self.solid) do
		local v1 = floor(i / 1000)
		local v2 = i - v1 * 1000

		if not self.solid[(v1 - 1) * 1000 + v2] then
			list[#list + 1] = {
				x = v2,
				y = v1
			}
		end
	end

	table.sort(list, function(a, b)
		if a.x == b.x then
			return a.y < b.y
		end

		return a.x < b.x
	end)

	self.topEdge = list

	return list
end

local function fn4(nightmareFlurryFx)
	local stabs = nightmareFlurryFx.stabs or {}
	local v1 = stabs[#stabs]

	return #stabs, v1 and (nightmareFlurryFx.t or 0) - v1.at or nil, v1
end

function M.arc(lg, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12)
	local v1 = max(6, floor(a7 * a5 * 1.6))

	for i = 0, v1 do
		local v2 = i / v1

		if a9 <= v2 and v2 <= a10 then
			local v3 = a6 - a7 / 2 + a7 * v2
			local v4 = max(1, floor(a8 * math.sin(math.pi * v2) + 0.5))

			for j = 0, v4 - 1 do
				abyssal_ray.color((j == 0 or v4 >= 3 and j == v4 - 1) and a11 or a12)
				abyssal_ray.cell(lg, a1, a2 + floor(math.cos(v3) * (a5 - j) * a4 + 0.5), a3 + floor(math.sin(v3) * (a5 - j) + 0.5))
			end
		end
	end
end

local function fn5(nightmareFlurryFx)
	local v1, v2 = M.phase(nightmareFlurryFx)
	local v3, v4, v5 = fn4(nightmareFlurryFx)

	if v1 == "charge" then
		return 1.5 + v2 * 1.5, false
	end

	local v6 = v5 and v5.big and v4 < 0.3
	local v7 = 3 + v3 * 1.2 + (v6 and 5 * (1 - v4 / 0.3) or 0)

	if v1 == "end" then
		v7 = v7 * max(0, 1 - v2 / 0.35)
	end

	return v7, v6
end

function M.drawShroud(nightmareFlurryFx, a1)
	if not nightmareFlurryFx or not a1 or nightmareFlurryFx.finished then
		return
	end

	local lg = love.graphics

	M.begin(lg)

	local v1 = M.mask(a1.data, a1.quad)
	local v2, v3 = M.phase(nightmareFlurryFx)
	local v4 = v1.bottom - v1.topY + 6
	local v5, v6 = fn4(nightmareFlurryFx)
	local v7 = v6 and v6 < 0.07

	if v2 == "charge" then
		local v8 = v1.bottom + 3 - floor(v4 * v3)

		fn2(lg, a1, M.layer(v1, 2), PA.green, function(a2)
			return a2.y >= v8
		end)
		fn2(lg, a1, v1.outline, PA.bright, function(a2)
			return a2.y >= v8
		end)
	elseif v2 == "on" or v3 < 0.35 then
		if v2 ~= "end" or not (v3 >= 0.15) then
			fn2(lg, a1, M.layer(v1, 2), v7 and PA.bright or PA.green)
		end

		fn2(lg, a1, v1.outline, v7 and PA.white or PA.bright)
	end

	local v9, v10 = fn5(nightmareFlurryFx)
	local elapsed = nightmareFlurryFx.t or 0

	for i, item in ipairs(M.topEdge(v1)) do
		if item.x % 4 == 1 and item.x <= 20 and v9 >= 1 then
			local v11 = floor(v9 * (0.55 + 0.45 * math.sin(elapsed * 7 + item.x * 1.3)) + 0.5)

			for j = 1, v11 do
				local v12 = j >= 3 and floor(math.sin(elapsed * 9 + item.x + j * 0.7) * 0.8 + 0.5) or 0

				abyssal_ray.color(j == v11 and (v10 and PA.mint or PA.light) or j <= v11 * 0.4 and PA.green or PA.bright)
				M.cellAt(lg, a1, item.x + v12, item.y - j)

				if j <= v11 * 0.55 then
					M.cellAt(lg, a1, item.x + v12 + 1, item.y - j)
				end
			end
		end
	end

	lg.pop()
end

function M.drawShroudFront(nightmareFlurryFx, a1)
	if not nightmareFlurryFx or not a1 or nightmareFlurryFx.finished then
		return
	end

	local lg = love.graphics

	M.begin(lg)

	local v1 = M.mask(a1.data, a1.quad)
	local v2 = M.topEdge(v1)
	local v3, v4, v5 = fn4(nightmareFlurryFx)
	local elapsed = nightmareFlurryFx.t or 0

	if M.phase(nightmareFlurryFx) ~= "end" and #v2 > 0 then
		for i = 1, 2 + v3 do
			local v6 = v2[i * 29 % #v2 + 1]
			local v7 = (elapsed * 0.9 + i * 0.13) % 0.7

			if v6.x <= 20 then
				abyssal_ray.color(v7 < 0.35 and PA.mint or PA.light)
				M.cellAt(lg, a1, v6.x + floor(math.sin(elapsed * 3 + i) * 2 + 0.5), v6.y - 3 - floor(v7 * 28))
			end
		end
	end

	for j, stab in ipairs(nightmareFlurryFx.stabs or {}) do
		local v8 = M.age(nightmareFlurryFx, stab)

		if v8 >= 0 and v8 < 0.4 and #v1.outline > 0 then
			abyssal_ray.color(v8 < 0.12 and PA.white or v8 < 0.26 and PA.mint or PA.light)

			for k = 1, stab.big and 9 or 5 do
				local outline = v1.outline[(stab.k * 37 + k * 53) % #v1.outline + 1]

				M.cellAt(lg, a1, outline.x + floor(math.sin(k * 2.1) * v8 * 12 + 0.5), outline.y - floor(v8 * (22 + k % 3 * 8) + 0.5))
			end
		end
	end

	if v5 and v5.big and v4 < 0.5 and #v2 > 0 then
		abyssal_ray.color(v4 < 0.2 and PA.mint or v4 < 0.35 and PA.light or PA.bright)

		for i2 = 1, 12 do
			local v9 = v2[i2 * 17 % #v2 + 1]
			local v10 = -math.pi / 2 + (i2 - 6.5) * 0.22

			M.cellAt(lg, a1, v9.x + floor(math.cos(v10) * v4 * 40 + 0.5), v9.y - 4 + floor(math.sin(v10) * v4 * 40 + 0.5))
		end
	end

	lg.pop()
end

local s2 = {
	{
		3,
		-0.7
	},
	{
		-3,
		0.7
	},
	{
		-1,
		-1.5
	},
	{
		1,
		1.5
	}
}

function M.drawShroudCuts(nightmareFlurryFx)
	if nightmareFlurryFx.finished or not nightmareFlurryFx.hx and not nightmareFlurryFx.ox then
		return
	end

	local lg = love.graphics
	local v1 = abyssal_ray

	M.begin(lg)

	local v2 = M.spot(nightmareFlurryFx, nightmareFlurryFx.hx or nightmareFlurryFx.ox, nightmareFlurryFx.hy or nightmareFlurryFx.oy)
	local v3 = (nightmareFlurryFx.face or 1) < 0 and -1 or 1
	local v4, v5, v6 = fn4(nightmareFlurryFx)
	local big = v6 and v6.big and v6
	local v7 = big and (nightmareFlurryFx.t or 0) - big.at

	for i, stab in ipairs(nightmareFlurryFx.stabs or {}) do
		local v8 = M.age(nightmareFlurryFx, stab)

		if not stab.miss and v8 >= 0 then
			if v8 < (stab.big and 0.12 or 0.07) then
				v1.star(lg, v2, 0, 0, stab.big and (v8 < 0.06 and 4 or 3) or 2, PA.light, stab.big and PA.white or PA.light)
			end

			if not stab.big then
				local v9 = s2[(stab.k - 1) % 4 + 1]

				if v8 < 0.18 then
					local v10, v11 = M.sweep(v8, 0.04, 0.18)

					M.arc(lg, v2, -4, v9[1], v3, 8, v9[2], 2.2, 2, v10, v11, PA.bright, PA.light)
				elseif (not v7 or v7 < 0.08) and (not nightmareFlurryFx.endT or not not big) then
					M.arc(lg, v2, -4, v9[1], v3, 8, v9[2], 2, 1, 0, 1, v7 and PA.mint or PA.green, PA.green)
				end

				if v7 and v7 >= 0.06 and v7 < 0.4 then
					local v12 = (v7 - 0.06) / 0.34

					v1.color(v12 < 0.4 and PA.mint or v12 < 0.7 and PA.light or PA.bright)

					for j = 1, 5 do
						local v13 = v9[2] - 0.9 + j * 0.36
						local v14 = 8 + v12 * 12

						v1.cell(lg, v2, -4 + floor(math.cos(v13) * v14 * v3 + 0.5), v9[1] + floor(math.sin(v13) * v14 + 0.5))
					end
				end
			elseif v8 < 0.34 then
				local v15, v16 = M.sweep(v8, 0.06, 0.34)

				M.arc(lg, v2, -3, 0, v3, 13, 0, 2.6, 3, v15, v16, PA.bright, PA.light)
				M.arc(lg, v2, -1, 0, v3, 9, 0, 2.2, 2, v15, v16, PA.light, PA.mint)
			end
		end
	end

	lg.pop()
end

function M.drawBody(self, a1, a2, a3, a4, a5, a6, a7, a8)
	if self and self._callOfTheDeadFx then
		require("src.ui.effects").call_of_the_dead.drawBody(self, a1, a2, a3, a4, a5, a6, a7, a8)
	end

	local nightmareFlurryFx = self and self._nightmareFlurryFx

	if not nightmareFlurryFx or nightmareFlurryFx.finished then
		return
	end

	local v1 = M.view(nightmareFlurryFx.asset and nightmareFlurryFx.asset.imageData, a2, a3, a4, a5, a6, a7, a8)

	if not v1 then
		return
	end

	if nightmareFlurryFx.style == "cataclysm" then
		if not a1 then
			M.drawShroud(nightmareFlurryFx, v1)
		else
			M.drawShroudFront(nightmareFlurryFx, v1)
		end
	elseif a1 then
		M.drawSparks(nightmareFlurryFx, v1)
	else
		M.drawAura(nightmareFlurryFx, v1)
	end
end

function M.draw(self)
	if self.style == "cataclysm" then
		return M.drawShroudCuts(self)
	end

	return M.drawCuts(self)
end

return M
