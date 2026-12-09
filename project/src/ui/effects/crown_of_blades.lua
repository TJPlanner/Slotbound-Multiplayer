-- Submodule: src.ui.effects.crown_of_blades

local frontline_armor = require("src.ui.effects.frontline_armor")

local M = {}
local s1
local s2
local s3 = {}
local s4 = {
	o = {
		0.12,
		0.13,
		0.2,
		1
	},
	s = {
		0.37,
		0.39,
		0.53,
		1
	},
	c = {
		0.61,
		0.73,
		0.78,
		1
	},
	w = {
		0.92,
		0.94,
		0.87,
		1
	}
}

local function fn1(a1)
	if not a1 or not a1.imageData or not a1.quads or not a1.quads.idle or not a1.quads.idle[1] then
		return 16
	end

	if a1._crownBodyHeight then
		return a1._crownBodyHeight
	end

	local qx, qy, qw, qh = a1.quads.idle[1]:getViewport()
	local v1 = qh
	local v2 = 0

	for i = 0, qh - 1 do
		for j = 0, qw - 1 do
			local pxR, pxG, pxB, pxA = a1.imageData:getPixel(qx + j, qy + i)

			if pxA > 0 then
				v1, v2 = math.min(v1, i), math.max(v2, i + 1)

				break
			end
		end
	end

	a1._crownBodyHeight = math.max(8, v2 - v1)

	return a1._crownBodyHeight
end

local function fn2(a1)
	a1 = math.max(0, math.min(1, a1))

	return a1 * a1 * (3 - 2 * a1)
end

function M.bladeFrame(a1)
	local v1 = math.floor((a1 or 0) / (math.pi / 4) + 0.5) % 8

	if not s3[v1] then
		local imgData = love.image.newImageData(29, 29)
		local v2 = v1 * math.pi / 4
		local cosA = math.cos(v2)
		local sinA = math.sin(v2)
		local v3 = {}

		local function fn3(a2, a3)
			return math.floor(cosA * a2 - sinA * a3 + 14 + 0.5), math.floor(sinA * a2 + cosA * a3 + 14 + 0.5)
		end

		local function fn4(a2, a3, a4, a5, a6)
			local v8, v9 = fn3(a2, a3)
			local v10, v11 = fn3(a4, a5)
			local v12 = math.abs(v10 - v8)
			local v13 = -math.abs(v11 - v9)
			local v14 = v8 < v10 and 1 or -1
			local v15 = v9 < v11 and 1 or -1
			local v16 = v12 + v13

			while true do
				v3[v9 * 29 + v8] = a6

				if v8 == v10 and v9 == v11 then
					break
				end

				local v17 = 2 * v16

				if v13 <= v17 then
					v16 = v16 + v13
					v8 = v8 + v14
				end

				if v17 <= v12 then
					v16 = v16 + v12
					v9 = v9 + v15
				end
			end
		end

		fn4(-1, -9, -1, 0, s4.c)
		fn4(1, -9, 1, 0, s4.s)
		fn4(0, -12, 0, 0, s4.w)
		fn4(-3, 1, 3, 1, s4.c)
		fn4(0, 1, 0, 1, s4.w)
		fn4(0, 2, 0, 5, s4.s)
		fn4(0, 6, 0, 6, s4.w)

		for i in pairs(v3) do
			local v4 = i % 29
			local v5 = math.floor(i / 29)

			for j, item in ipairs({
				{
					-1,
					0
				},
				{
					1,
					0
				},
				{
					0,
					-1
				},
				{
					0,
					1
				}
			}) do
				local v6 = v4 + item[1]
				local v7 = v5 + item[2]

				if v6 >= 0 and v6 < 29 and v7 >= 0 and v7 < 29 then
					imgData:setPixel(v6, v7, unpack(s4.o))
				end
			end
		end

		for k, v in pairs(v3) do
			imgData:setPixel(k % 29, math.floor(k / 29), unpack(v))
		end

		local img = love.graphics.newImage(imgData)

		img:setFilter("nearest", "nearest")

		s3[v1] = {
			image = img,
			data = imgData
		}
	end

	return s3[v1].image, s3[v1].data
end

function M.attackPose(a1, px, py, px2, py2, a2, a3)
	local attackTiming = require("src.game.combat").crown_of_blades.attackTiming
	local v1 = -a3 * 1.15
	local v2 = a3 * 2.05
	local v3 = fn2((a1 - attackTiming.cutStart) / (attackTiming.cutEnd - attackTiming.cutStart))
	local v4 = v1 + (v2 - v1) * v3
	local v5 = px2 - math.sin(v4) * 3 * a2
	local v6 = py2 + math.cos(v4) * 3 * a2

	if a1 < attackTiming.cutStart then
		local v7 = fn2(a1 / 0.12)

		v5, v6 = px + (v5 - px) * v7, py + (v6 - py) * v7
		v4 = v1 * v7
	elseif a1 > attackTiming.returnStart then
		local v8 = fn2((a1 - attackTiming.returnStart) / (attackTiming.duration - attackTiming.returnStart))

		v5, v6 = v5 + (px - v5) * v8, v6 + (py - v6) * v8
		v4 = v2 * (1 - v8)
	end

	return v5, v6, v4, v3
end

function M.attackAnchor(self, attack, a1)
	if attack.drawOffsetY == nil then
		local target = attack.target

		if target and self.entitySpriteBoundsWorld then
			local v1, v2, v3, v4 = self:entitySpriteBoundsWorld(target, a1, true)

			if v1 and v2 and v3 and v4 then
				attack.drawOffsetX = v1 + v3 * 0.5 - (target.x or 0)
				attack.drawOffsetY = v2 + v4 * 0.5 - (target.y or 0)
			end
		end

		attack.drawOffsetX, attack.drawOffsetY = attack.drawOffsetX or 0, attack.drawOffsetY or 0
	end

	return (attack.x or 0) + attack.drawOffsetX, (attack.y or 0) + attack.drawOffsetY
end

function M.sword(a1, a2, a3, a4, a5)
	local v1 = M.bladeFrame(a3)
	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")
	lg.setColor(1, 1, 1, a5 or 1)
	lg.draw(v1, a1, a2, 0, a4, a4, 14, 14)
	lg.pop()
end

function M.getIcon()
	if not s1 then
		local lg = love.graphics
		local canvas = lg.newCanvas(32, 32)

		lg.push("all")
		lg.setCanvas(canvas)
		lg.clear(0, 0, 0, 0)
		lg.setShader()
		lg.origin()
		lg.setBlendMode("alpha", "alphamultiply")
		M.sword(10, 16, -0.36, 1, 1)
		M.sword(22, 16, 0.36, 1, 1)
		lg.setColor(0.047058823529411764, 0.06274509803921569, 0.14901960784313725, 1)
		lg.polygon("fill", 5, 22, 11, 25, 16, 20, 21, 25, 27, 22, 25, 30, 7, 30)
		lg.setColor(0.9607843137254902, 0.6352941176470588, 0.13725490196078433, 1)
		lg.polygon("fill", 7, 24, 12, 27, 16, 22, 20, 27, 25, 24, 23, 29, 9, 29)
		lg.setColor(1, 0.8941176470588236, 0.43137254901960786, 1)
		lg.rectangle("fill", 9, 28, 14, 1)
		lg.setColor(0.2823529411764706, 0.9019607843137255, 0.9725490196078431, 1)
		lg.rectangle("fill", 15, 24, 2, 2)
		lg.setColor(1, 1, 1, 1)
		lg.rectangle("fill", 15, 24, 1, 1)
		lg.pop()

		s2 = canvas:newImageData()
		s1 = lg.newImage(s2)

		s1:setFilter("nearest", "nearest")
		canvas:release()
	end

	return s1, s2
end

function M.restAnchor(self, unit, a1)
	local getUnitAssetForAlly = self.getUnitAssetForAlly and self:getUnitAssetForAlly(unit)
	local v1, v2, v3, v4, v5 = frontline_armor.geometry(unit, a1 or 32, getUnitAssetForAlly)

	if not v1 then
		v1, v2, v5 = unit.x, (unit.y or 0) + (a1 or 32) * 0.5, (a1 or 32) / 32
	end

	return v1, v2, v5, getUnitAssetForAlly
end

function M.draw(self, unit, a1, a2)
	local crownOfBlades = self and self._crownOfBlades

	if not crownOfBlades or crownOfBlades.owner ~= unit or self.mode ~= "battle" or self.gameOver or not unit.alive or unit.dying or (unit.hp or 0) <= 0 or unit._venomMawSwallowed or unit._venomMawTransition then
		return
	end

	local v1, v2, v3, v4 = M.restAnchor(self, unit, a1)
	local v5 = v1
	local v6 = math.floor(v2 + 0.5)

	local function fn3(px3)
		return v5 + math.floor((px3 - v5) / v3 + 0.5) * v3
	end

	local function fn4(py3)
		return v6 + math.floor((py3 - v6) / v3 + 0.5) * v3
	end

	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	for i, blade in ipairs(crownOfBlades.blades) do
		if blade.attack ~= nil == a2 then
			local v7 = i == 1 and -1 or 1
			local px = v1 + v7 * 9 * v3
			local py = v2 - (fn1(v4) * 0.55 + 2 + math.sin(crownOfBlades.time * 1.8 + i * 2) * 0.8) * v3
			local v8 = 0
			local attack = blade.attack

			if attack then
				local v9 = attack.t
				local px2, py2 = M.attackAnchor(self, attack, a1)
				local v10
				local v11

				px, py, v8, v11 = M.attackPose(v9, px, py, px2, py2, v3, v7)

				local attackTiming = require("src.game.combat").crown_of_blades.attackTiming
				local v12 = (1 - fn2((v9 - attackTiming.cutEnd) / 0.1)) * math.min(1, v11 * 4)

				if v12 > 0 and v9 >= attackTiming.cutStart then
					local v13 = -v7 * 1.15 + v7 * 3.2 * v11
					local v14 = math.min(1.45, 3.2 * v11)
					local v15 = fn3(px2)
					local v16 = fn4(py2)

					for j = -10, 10 do
						for k = -10, 10 do
							local dist = math.sqrt(k * k + j * j)

							if dist >= 5 and dist <= 9.8 then
								local v17 = (v13 - math.atan2(k, -j)) * v7 % (math.pi * 2)

								if v17 <= v14 and v14 > 0 then
									local v18 = v12 * (1 - v17 / v14)

									if not (dist > 8) then
										lg.setColor(0.43, 0.62, 0.72, v18 * 0.32)
									else
										lg.setColor(0.92, 0.94, 0.87, v18 * 0.9)
									end

									lg.rectangle("fill", v15 + k * v3, v16 + j * v3, v3, v3)
								end
							end
						end
					end
				end
			end

			local v19 = (crownOfBlades.spawnTime or crownOfBlades.time or 0) - (i - 1) * 0.08

			if attack or not (v19 < 0.8) then
				M.sword(fn3(px), fn4(py), v8, v3, 0.96)

				blade._spawnSprite = nil
			else
				local v20 = M.bladeFrame(0)

				require("src.ui.render").drawEffectSpawnSprite(v20, fn3(px) - 14 * v3, fn4(py) - 14 * v3, v3, v19, blade)
			end
		end
	end

	lg.pop()
end

return M
