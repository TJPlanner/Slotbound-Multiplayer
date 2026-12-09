-- Submodule: src.ui.effects.life_siphon

local M = setmetatable({}, {
	__index = function(a1, a2)
		return require("src.game.projectiles").life_siphon[a2]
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
	green = fn1(72, 208, 96),
	mid = fn1(32, 152, 48),
	deep = fn1(24, 104, 32),
	marker = fn1(70, 204, 94),
	pale = fn1(216, 248, 248),
	ice = fn1(181, 214, 222),
	blue = fn1(152, 192, 208),
	steel = fn1(140, 173, 198),
	white = fn1(255, 255, 255),
	navy = fn1(55, 55, 87),
	slate = fn1(79, 79, 119),
	gold = fn1(240, 232, 48),
	red = fn1(144, 16, 0)
}

M.P = s1

local s2 = {}

function M.useSheet(a1, a2)
	local img = love.graphics.newImage(a1)

	img:setFilter("nearest", "nearest")

	s2[a2 or M.SHEET] = {
		image = img
	}
end

function M.sheet(a1)
	a1 = a1 or M.SHEET

	local v1 = s2[a1]

	if not v1 then
		local img = love.graphics.newImage(a1)

		img:setFilter("nearest", "nearest")

		v1 = {
			image = img
		}
		s2[a1] = v1
	end

	if not v1.quads then
		local imgW, imgH = v1.image:getDimensions()

		v1.quads, v1.gone = {}, {}

		for i = 1, floor(imgW / 16) do
			v1.quads[i] = love.graphics.newQuad((i - 1) * 16, 0, 16, 16, imgW, imgH)

			if imgH >= 32 then
				v1.gone[i] = love.graphics.newQuad((i - 1) * 16, 16, 16, 16, imgW, imgH)
			end
		end
	end

	return v1.image, v1.quads, v1.gone
end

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

local s3

local function fn2()
	if s3 == nil then
		local ok, res = pcall(love.graphics.newShader, "      vec4 effect(vec4 color, Image tex, vec2 uv, vec2 sc) {\n        return vec4(color.rgb, color.a * step(0.5, Texel(tex, uv).a));\n      }")

		s3 = ok and res or false
	end

	return s3 or nil
end

function M.drawSkull(a1, a2, a3, a4, pixel, a5, a6, a7)
	local lg = love.graphics
	local v1, v2, v3 = M.sheet(a6 and a6.sheet)
	local v4 = a7 and v3 or v2
	local v5 = M.density()

	a1, a2 = floor(a1 * v5 + 0.5) / v5, floor(a2 * v5 + 0.5) / v5
	pixel = pixel or 2

	local v6 = a5 and fn2()

	if v6 then
		lg.setShader(v6)
	end

	if not a5 then
		lg.setColor(1, 1, 1, 1)
	else
		lg.setColor(a5[1], a5[2], a5[3], a5[4] or 1)
	end

	lg.draw(v1, v4[a3 or 1] or v4[1] or v2[1], a1, a2, 0, pixel * (a4 or 1), pixel, a6 and a6.anchorX or M.ANCHOR_X, a6 and a6.anchorY or M.ANCHOR_Y)

	if v6 then
		lg.setShader()
	end
end

function M.boltFrame(self)
	if self.state == "gone" then
		return min(self.gone or 2, 1 + floor(((self.t or 0) - (self.goneT or 0)) / M.FRAME)), true
	end

	return M.frame((self.t or 0) - (self.releaseT or 0), self.frames), false
end

function M.begin(lg)
	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")
end

function M.drawPlain(self)
	if self.finished or self.state == "charge" or not self.x then
		return
	end

	local lg = love.graphics
	local AbyssalRay = require("src.ui.effects").abyssal_ray

	M.begin(lg)

	if self.state == "fly" then
		M.drawSkull(self.x, self.y, M.frame((self.t or 0) - (self.releaseT or 0)), self.face, self.pixel)
	elseif self.state == "burst" then
		local v1 = (self.t or 0) - (self.hitT or 0)

		if v1 < 0.2 then
			local v2 = M.grid(self.hitX, self.hitY, self.pixel)
			local v3 = 3 - floor(v1 / 0.2 * 3)

			AbyssalRay.disc(lg, v2, 0, 0, v3, s1.green)
			AbyssalRay.disc(lg, v2, 0, 0, v3 - 2, s1.white)
		end
	end

	lg.pop()
end

function M.bob(ui)
	return floor(math.sin((ui.t or 0) * 4 + ((ui.slot or 1) - 1) * math.pi) * 1.5 + 0.5) * (ui.pixel or 2) / 2
end

function M.drawPlainOrb(ui)
	if ui.finished then
		return
	end

	local lg = love.graphics
	local AbyssalRay = require("src.ui.effects").abyssal_ray
	local v1 = (ui.t or 0) - (ui.stateT or 0)
	local v2 = M.grid(ui.x, ui.y + M.bob(ui), ui.pixel)

	M.begin(lg)

	local v3 = 3

	if ui.state == "form" then
		v3 = min(3, floor(v1 / M.FORM * 4))
	end

	if ui.state == "expire" then
		v3 = 3 - floor(v1 / M.FADE * 4)
	end

	if ui.state == "burst" then
		local v4 = v1 / M.BURST

		AbyssalRay.ring(lg, v2, 0, 0, 3 + floor(8 * v4), 2, v4 < 0.3 and s1.white or s1.green)
		lg.pop()

		return
	end

	if ui.joinT and (ui.t or 0) - ui.joinT < 0.2 then
		v3 = v3 + 1
	end

	if v3 >= 0 then
		AbyssalRay.disc(lg, v2, 0, 0, v3, s1.mid)
		AbyssalRay.disc(lg, v2, 0, 0, v3 - 1, s1.green)
		AbyssalRay.disc(lg, v2, 0, 0, v3 - 2, s1.pale)

		if v3 >= 2 then
			AbyssalRay.color(s1.white)
			AbyssalRay.cell(lg, v2, -1, -1)
		end
	end

	lg.pop()
end

local s4 = math.pi * 2

local function fn3(lg, a1, a2, a3, a4, a5)
	local AbyssalRay = require("src.ui.effects").abyssal_ray

	AbyssalRay.ring(lg, a1, 0, 0, a2, 1, a4)
	AbyssalRay.color(a5 or s1.white)

	for i = 0, 3 do
		local v1 = a3 + i * s4 / 4

		AbyssalRay.cell(lg, a1, floor(math.cos(v1) * a2 + 0.5), floor(math.sin(v1) * a2 + 0.5))
	end
end

local function fn4(a1, a2)
	local v1 = min(a2 * M.SPEED, math.sqrt((a1.x - (a1.sx or a1.x))^2 + (a1.y - (a1.sy or a1.y))^2))

	return a1.x - (a1.dirX or a1.face or 1) * v1, a1.y - (a1.dirY or 0) * v1
end

function M.drawLifeBolt(self)
	if self.finished or not self.x then
		return
	end

	local lg = love.graphics
	local AbyssalRay = require("src.ui.effects").abyssal_ray
	local pixel = self.pixel or 2

	M.begin(lg)

	if self.state == "charge" then
		local v1 = max(0, min(1, (self.t or 0) / 0.48))

		fn3(lg, M.grid(self.x, self.y, pixel), max(3, floor(10 - v1 * 7)), (self.t or 0) * 4, s1.green, s1.pale)
	elseif self.state == "fly" then
		local v2 = (self.t or 0) - (self.releaseT or 0)

		for i = 0, 7 do
			local v3 = i * 0.018
			local v4, v5 = fn4(self, v3)
			local v6 = M.grid(v4 - (self.face or 1) * 3 * pixel, v5, pixel)

			for j = 0, 1 do
				AbyssalRay.color(i < 2 and s1.pale or i < 5 and s1.green or s1.mid)
				AbyssalRay.cell(lg, v6, 0, floor(math.sin((v2 - v3) * 26 + j * math.pi) * 5 + 0.5))
			end
		end

		M.drawSkull(self.x, self.y, M.frame(v2), self.face, pixel)
	elseif self.state == "burst" then
		local v7 = (self.t or 0) - (self.hitT or 0)
		local v8 = M.grid(self.hitX, self.hitY, pixel)

		if v7 < 0.25 then
			fn3(lg, v8, 4 + floor(v7 / 0.25 * 5), v7 * 6, v7 < 0.1 and s1.white or s1.green, s1.pale)
		end

		if v7 < 0.12 then
			AbyssalRay.disc(lg, v8, 0, 0, 2, s1.pale)
		end
	end

	lg.pop()
end

function M.drawLifeOrb(ui)
	if ui.finished then
		return
	end

	local lg = love.graphics
	local AbyssalRay = require("src.ui.effects").abyssal_ray
	local pixel = ui.pixel or 2
	local v1 = (ui.t or 0) - (ui.stateT or 0)
	local elapsed = ui.t or 0

	M.begin(lg)

	local v2 = M.grid(ui.x, ui.y + M.bob(ui), pixel)

	local function fn5(a1)
		if a1 < 0 then
			return
		end

		AbyssalRay.disc(lg, v2, 0, 0, a1, s1.mid)
		AbyssalRay.disc(lg, v2, 0, 0, a1 - 1, s1.pale)

		if a1 >= 2 then
			AbyssalRay.color(s1.white)
			AbyssalRay.cell(lg, v2, -1, -1)
		end
	end

	local function fn6(a1)
		for k = 0, 13 do
			local v11 = k / 14 * s4 + a1
			local v12 = floor(math.cos(v11) * 7 + 0.5)
			local v13 = floor(math.sin(v11) * 2 + 0.5)

			if math.sin(v11) > 0 or math.abs(v12) > 3 then
				AbyssalRay.color(k % 3 == 0 and s1.pale or s1.green)
				AbyssalRay.cell(lg, v2, v12, v13)
			end
		end
	end

	if ui.state == "form" then
		if not ui.host then
			local v3 = max(0, min(1, v1 / M.FORM))

			for i = 1, 6 do
				local v4 = i / 6 * s4 + v3 * 3
				local v5 = 12 * (1 - min(1, v3 * 1.2 - i % 2 * 0.1))

				if v5 > 1 then
					AbyssalRay.color(i % 2 == 0 and s1.pale or s1.green)
					AbyssalRay.cell(lg, v2, floor(math.cos(v4) * v5 + 0.5), floor(math.sin(v4) * v5 * 0.8 + 0.5))
				end
			end
		end

		fn5(min(4, floor(v1 / M.FORM * 5)))
	elseif ui.state == "burst" then
		local v6 = v1 / 0.15

		if v6 < 1 then
			fn5(3 - floor(v6 * 4))

			if v6 < 0.4 then
				AbyssalRay.disc(lg, v2, 0, 0, 1, s1.white)
			end
		end
	elseif ui.state == "expire" then
		fn5(4 - floor(v1 / M.FADE * 5))
	else
		if ui.state == "seek" or ui.state == "heal" or ui.state == "join" then
			local v7 = ui.x - (ui.fromX or ui.x)
			local v8 = ui.y - (ui.fromY or ui.y)
			local dist = math.sqrt(v7 * v7 + v8 * v8)

			if dist > 1e-06 then
				for j = 1, 3 do
					local v9 = min(dist, j * 3 * pixel) / dist
					local v10 = M.grid(ui.x - v7 * v9, ui.y - v8 * v9 + M.bob(ui), pixel)

					AbyssalRay.disc(lg, v10, 0, 0, j == 1 and 1 or 0, j < 3 and s1.green or s1.mid)
				end
			end
		end

		fn5(4)
		fn6(elapsed * 3)

		if ui.joinT and elapsed - ui.joinT < 0.25 then
			fn3(lg, v2, 6, elapsed * 5, s1.white, s1.pale)
		end
	end

	lg.pop()
end

local s5 = {
	green = fn1(72, 208, 96),
	mid = fn1(32, 152, 48),
	light = fn1(165, 250, 147),
	pale = fn1(227, 255, 245),
	skull = fn1(181, 214, 222),
	steel = fn1(140, 173, 198),
	white = fn1(255, 255, 255),
	cream = fn1(238, 225, 168)
}

M.PW = s5

function M.drawFeastBolt(self)
	if self.finished or not self.x then
		return
	end

	local lg = love.graphics
	local AbyssalRay = require("src.ui.effects").abyssal_ray
	local pixel = self.pixel or 2
	local elapsed = self.t or 0

	M.begin(lg)

	if self.state == "charge" then
		local v1 = max(0, min(1, elapsed / 0.32))
		local v2 = M.grid(self.x, self.y, pixel)

		fn3(lg, v2, max(4, floor(13 - v1 * 9)), elapsed * 4, s5.green, s5.white)
		fn3(lg, v2, max(2, floor(8 - v1 * 6)), -elapsed * 6, s5.light, s5.pale)

		for i = 1, 6 do
			local v3 = i / 6 * s4 + v1 * 4
			local v4 = 11 * (1 - v1)

			if v4 > 1 then
				AbyssalRay.color(i % 2 == 0 and s5.pale or s5.light)
				AbyssalRay.cell(lg, v2, floor(math.cos(v3) * v4 + 0.5), floor(math.sin(v3) * v4 + 0.5))
			end
		end

		if v1 > 0.75 then
			local v5 = floor((v1 - 0.75) / 0.25 * 3)

			AbyssalRay.disc(lg, v2, 0, 0, 1 + v5, s5.light)
			AbyssalRay.disc(lg, v2, 0, 0, v5, s5.white)
		end
	else
		local v6, v7 = M.boltFrame(self)

		if self.state == "fly" or self.state == "pass" then
			local v8 = elapsed - (self.releaseT or 0)
			local dirX = self.dirX or self.face or 1
			local dirY = self.dirY or 0
			local v9 = -dirY
			local v10 = dirX

			for j = 0, 9 do
				local v11 = j * 0.016
				local v12, v13 = fn4(self, v11)
				local v14 = M.grid(v12 - dirX * 4 * pixel, v13 - dirY * 4 * pixel, pixel)

				for k = 0, 2 do
					local sinA = math.sin((v8 - v11) * 24 + k * s4 / 3) * 6

					AbyssalRay.color(j < 2 and s5.pale or j < 5 and s5.light or j < 8 and s5.green or s5.mid)
					AbyssalRay.cell(lg, v14, floor(v9 * sinA + 0.5), floor(v10 * sinA + 0.5))
				end
			end

			local v15, v16 = fn4(self, 0.06)

			M.drawSkull(v15, v16, v6, self.face, pixel, s5.mid, self)
		end

		M.drawSkull(self.x, self.y, v6, self.face, pixel, nil, self, v7)

		local v17 = self.hitT and elapsed - self.hitT

		if v17 and v17 < 0.3 then
			local v18 = M.grid(self.hitX, self.hitY, pixel)
			local v19 = v17 / 0.3

			fn3(lg, v18, 5 + floor(8 * v19), v17 * 6, v19 < 0.3 and s5.white or s5.light, s5.pale)

			if v17 < 0.14 then
				AbyssalRay.star(lg, v18, 0, 0, 6 - floor(v17 / 0.14 * 4), s5.pale, s5.white, false)
			end

			for i2 = 1, 8 do
				local v20 = i2 / 8 * s4 + 0.4
				local v21 = 3 + 10 * (1 - (1 - v19)^3)

				AbyssalRay.color(v19 < 0.5 and s5.white or s5.light)
				AbyssalRay.cell(lg, v18, floor(math.cos(v20) * v21 + 0.5), floor(math.sin(v20) * v21 + 0.5))
			end
		end
	end

	lg.pop()
end

function M.drawFeastOrb(ui)
	if ui.finished then
		return
	end

	local lg = love.graphics
	local AbyssalRay = require("src.ui.effects").abyssal_ray
	local pixel = ui.pixel or 2
	local v1 = (ui.t or 0) - (ui.stateT or 0)
	local elapsed = ui.t or 0

	M.begin(lg)

	local v2 = M.grid(ui.x, ui.y + M.bob(ui), pixel)

	local function fn5(a1, a2)
		for k = 0, 17 do
			local v11 = k / 18 * s4 + a1
			local sinA = math.sin(v11)

			if sinA > 0 == a2 then
				local v12 = floor(math.cos(v11) * 8 + 0.5)
				local v13 = floor(sinA * 2 + 0.5)

				if a2 or math.abs(v12) > 4 then
					AbyssalRay.color(k % 3 == 0 and s5.pale or s5.green)
					AbyssalRay.cell(lg, v2, v12, v13)
				end

				local v14 = k / 18 * s4 - a1 * 1.3
				local sinA2 = math.sin(v14)
				local v15, v16 = floor(sinA2 * 2 + 0.5), floor(math.cos(v14) * 8 + 0.5)

				if a2 or math.abs(v16) > 4 then
					AbyssalRay.color(k % 3 == 0 and s5.pale or s5.light)
					AbyssalRay.cell(lg, v2, v15, v16)
				end
			end
		end
	end

	local function fn6(a1)
		if a1 < 0 then
			return
		end

		AbyssalRay.disc(lg, v2, 0, 0, a1, s5.mid)
		AbyssalRay.disc(lg, v2, 0, 0, a1 - 1, s5.light)
		AbyssalRay.disc(lg, v2, 0, 0, a1 - 2, s5.pale)

		if a1 >= 2 then
			AbyssalRay.color(s5.white)
			AbyssalRay.cell(lg, v2, -1, -1)

			if a1 >= 4 then
				AbyssalRay.cell(lg, v2, -2, -1)
			end
		end
	end

	if ui.state == "form" then
		if not ui.host then
			local v3 = max(0, min(1, v1 / M.FORM))

			for i = 1, 10 do
				local v4 = i / 10 * s4 + v3 * 3.5
				local v5 = 16 * (1 - min(1, v3 * 1.2 - i % 2 * 0.1))

				if v5 > 1 then
					AbyssalRay.color(i % 2 == 0 and s5.pale or s5.light)
					AbyssalRay.cell(lg, v2, floor(math.cos(v4) * v5 + 0.5), floor(math.sin(v4) * v5 * 0.8 + 0.5))
				end
			end
		end

		fn6(min(5, floor(v1 / M.FORM * 6)))
	elseif ui.state == "burst" then
		local v6 = v1 / 0.15

		if v6 < 1 then
			fn6(4 - floor(v6 * 5))

			if v6 < 0.4 then
				AbyssalRay.disc(lg, v2, 0, 0, 1, s5.white)
			end
		end
	elseif ui.state == "expire" then
		fn6(5 - floor(v1 / M.FADE * 6))
	else
		if ui.state == "seek" or ui.state == "heal" or ui.state == "join" then
			local v7 = ui.x - (ui.fromX or ui.x)
			local v8 = ui.y - (ui.fromY or ui.y)
			local dist = math.sqrt(v7 * v7 + v8 * v8)

			if dist > 1e-06 then
				for j = 1, 4 do
					local v9 = min(dist, j * 3 * pixel) / dist
					local v10 = M.grid(ui.x - v7 * v9, ui.y - v8 * v9 + M.bob(ui), pixel)

					AbyssalRay.disc(lg, v10, 0, 0, j < 3 and 1 or 0, j < 2 and s5.light or j < 4 and s5.green or s5.mid)
				end
			end
		end

		fn5(elapsed * 3, false)
		fn6(5)
		fn5(elapsed * 3, true)

		if ui.joinT and elapsed - ui.joinT < 0.25 then
			fn3(lg, v2, 8, elapsed * 5, s5.white, s5.pale)
		end
	end

	lg.pop()
end

function M.draw(self)
	if self.style == "feast" then
		return M.drawFeastBolt(self)
	end

	return M.drawLifeBolt(self)
end

function M.drawOrb(ui)
	if ui.style == "feast" then
		return M.drawFeastOrb(ui)
	end

	return M.drawLifeOrb(ui)
end

return M
