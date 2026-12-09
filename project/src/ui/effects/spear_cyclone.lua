-- Submodule: src.ui.effects.spear_cyclone

local M = {
	anchor = require("src.game.projectiles").spear_cyclone_area.anchor,
	drawDeflected = function(unit, bf, a1)
		local lg = love.graphics
		local asset = bf.projectiles and bf.projectiles[unit.asset or "HumanArrow"]

		if not asset and unit.asset ~= "ObserverLaser" then
			asset = bf.projectiles.HumanArrow
		end

		local v1 = ((unit.frame or 1) - 1) % (unit.animFrames or asset and asset.frames or 1) + 1
		local quads = asset and asset.quads and asset.quads[v1]
		local scale = unit.scale or a1 / 32

		lg.push("all")
		lg.setShader()
		lg.setColor(1, 1, 1, unit.alpha or 1)

		if unit.kind == "stinger_needle" then
			local cosA = math.cos(unit.rot or 0)
			local sinA = math.sin(unit.rot or 0)
			local v2 = math.max(7, math.floor(scale * 7 + 0.5))
			local v3 = math.max(1, math.floor(scale * 1.2 + 0.5))
			local v4 = unit.x - cosA * v2 * 0.45
			local v5 = unit.y - sinA * v2 * 0.45

			lg.setColor(0.22, 0.42, 0.16, unit.alpha or 1)
			lg.polygon("fill", unit.x + cosA * v2 * 0.55, unit.y + sinA * v2 * 0.55, v4 - sinA * v3, v5 + cosA * v3, v4 + sinA * v3, v5 - cosA * v3)
			lg.setLineWidth(v3)
			lg.setColor(0.86, 0.88, 0.83, unit.alpha or 1)
			lg.line(v4, v5, unit.x + cosA * (v2 * 0.55 - 2), unit.y + sinA * (v2 * 0.55 - 2))
		elseif asset and asset.image and quads then
			local bounds = asset.bounds and asset.bounds[v1]
			local v6 = bounds and bounds.x + bounds.w * 0.5 or (asset.frameW or 16) * 0.5
			local v7 = bounds and bounds.y + bounds.h * 0.5 or (asset.frameH or 16) * 0.5

			lg.draw(asset.image, quads, unit.x, unit.y, unit.rot or 0, unit.flipX and -scale or scale, unit.flipY and -scale or scale, v6, v7)
		elseif unit.asset == "ObserverLaser" then
			local laserColor = unit.laserColor or {
				0.82,
				0.06,
				0
			}

			lg.setColor(laserColor[1], laserColor[2], laserColor[3], unit.alpha or 1)
			lg.setLineWidth(math.max(1, 2 * scale))

			local cosA2 = math.cos(unit.rot or 0) * 9 * scale
			local sinA2 = math.sin(unit.rot or 0) * 9 * scale

			lg.line(unit.x - cosA2, unit.y - sinA2, unit.x + cosA2, unit.y + sinA2)
		end

		lg.pop()
	end
}
local s1 = math.pi * 2
local s2 = 36
local s3 = 21
local s4 = 1.25
local s5 = 30

M.RING_RX, M.RING_RY, M.TURNS, M.SWING_R = s2, s3, s4, s5

local function fn1(a1, a2, a3)
	return {
		(a1 + 0.25) / 255,
		(a2 + 0.25) / 255,
		(a3 + 0.25) / 255
	}
end

local s6 = fn1(255, 255, 255)
local s7 = fn1(161, 223, 252)
local s8 = fn1(91, 144, 238)

local function fn2(a1)
	return math.floor(a1 / 2 + 0.5) * 2
end

local function fn3(a1, a2, a3, a4, a5)
	a5 = a5 or 2

	love.graphics.setColor(a3[1], a3[2], a3[3], a4)
	love.graphics.rectangle("fill", fn2(a1 - a5 / 2), fn2(a2 - a5 / 2), a5, a5)
end

local function fn4(a1, a2, a3, a4, a5, a6, a7)
	local list = {}

	for i = 0, a7 do
		local v1 = i / a7
		local v2 = a5 + (a6 - a5) * v1

		list[#list + 1] = {
			x = a1 + math.cos(v2) * a3,
			y = a2 + math.sin(v2) * a4,
			a = v2,
			u = v1
		}
	end

	return list
end

local function fn5(a1, a2, a3)
	if not a3 then
		return a2 == "front"
	end

	return a2 == "back" == (math.sin(a1.a) < 0)
end

local function fn6(a1, a2, a3, a4, a5, a6)
	for i, item in ipairs(a1) do
		if fn5(item, a2, a3) then
			local v1 = item.u < 0.25 and 3 or item.u < 0.6 and 2 or 1
			local v2 = item.u < 0.12 and s6 or item.u < 0.45 and s7 or s8
			local v3 = item.x - a5
			local v4 = item.y - a6
			local dist = math.sqrt(v3 * v3 + v4 * v4)

			if dist < 1e-06 then
				v3, v4 = 0, -1
			else
				v3, v4 = v3 / dist, v4 / dist
			end

			for j = 0, v1 - 1 do
				local v5 = (j - (v1 - 1) / 2) * 2

				fn3(item.x + v3 * v5, item.y + v4 * v5, v2, a4 * (1 - 0.65 * item.u))
			end
		end
	end

	local v6 = a1[1]

	if v6 and fn5(v6, a2, a3) then
		fn3(v6.x, v6.y, s6, a4, 4)
	end
end

function M.drawWhirl(a1, a2, a3, a4, a5, a6)
	if a5 <= 0 then
		return
	end

	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	local v1 = (a6 or 1) < 0
	local v2 = math.pi - s1 * s4 * a4

	if v1 then
		v2 = math.pi - v2
	end

	local v3 = v1 and -2.2 or 2.2

	for i = 0, 1 do
		local v4 = v2 + i * math.pi

		fn6(fn4(a2, a3, s2, s3, v4, v4 + v3, 40), a1, true, a5, a2, a3)
	end

	for j, item in ipairs(fn4(a2, a3, s2, s3, 0, s1, 96)) do
		if fn5(item, a1, true) then
			fn3(item.x, item.y, s8, 0.26 * a5)
		end
	end

	lg.pop()
end

function M.drawSwing(a1, a2, a3, a4, a5)
	local v1 = math.min(1, a3 / 0.4) * (1 - a4)

	if v1 <= 0 then
		return
	end

	local v2 = math.pi + math.pi * a3
	local v3 = math.max(math.pi, v2 - 2.4)
	local v4 = v3 + (v2 - v3) * a4

	if (a5 or 1) < 0 then
		v2, v4 = math.pi - v2, math.pi - v4
	end

	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")
	fn6(fn4(a1, a2, s5, s5, v2, v4, 26), "front", false, v1, a1, a2)
	lg.pop()
end

local s9 = {
	["투기 창병"] = true,
	글래디에이터 = true
}

local function fn7(unit)
	return unit and (s9[unit.subclass] or s9[unit.subclassName] or s9[unit.subclassKey])
end

local function fn8(unit)
	if not require("src.game.unit_abilities").spear_cyclone.active(unit) then
		return nil
	end

	local cycloneCast = unit.skill.cycloneCast
	local dur = unit.skill.dur or 1
	local elapsed = cycloneCast.t or 0

	return elapsed, math.min(1, elapsed / 0.08) * math.min(1, math.max(0, dur - elapsed) / 0.25)
end

local function fn9(unit)
	return (unit._attackFacing or unit.facing or 1) < 0 and -1 or 1
end

function M.drawBack(a1, a2, a3)
	for i, item in ipairs(a2 or {}) do
		local unit = item.kind == "ally" and item.ref

		if unit then
			local v1, v2 = fn8(unit)

			if v1 then
				local v3, v4 = require("src.game.projectiles").spear_cyclone_area.worldAnchor(a1, unit)

				if v3 then
					M.drawWhirl("back", v3, v4, v1, v2, fn9(unit))
				end
			end
		end
	end
end

function M.drawFront(self, unit, a1)
	if not unit or not unit.anim then
		return
	end

	local v1, v2 = fn8(unit)

	if v1 then
		local v3, v4 = require("src.game.projectiles").spear_cyclone_area.worldAnchor(self, unit)

		if v3 then
			M.drawWhirl("front", v3, v4, v1, v2, fn9(unit))
		end

		return
	end

	if unit.anim.name ~= "attack" or not fn7(unit) then
		return
	end

	local frame = unit.anim.frame or 1

	if frame < 3 or frame > 6 then
		return
	end

	local getUnitAssetForAlly = self.getUnitAssetForAlly and self:getUnitAssetForAlly(unit)
	local speed = getUnitAssetForAlly and getUnitAssetForAlly.animations and getUnitAssetForAlly.animations.attack and getUnitAssetForAlly.animations.attack.speed or 0.12
	local v5 = math.max(0, math.min(1, (unit.anim.t or 0) / speed))
	local v6 = math.min(1, (frame - 3 + v5) / 2)
	local v7 = 0

	if frame >= 5 then
		v6, v7 = 1, math.min(1, (frame - 5 + v5) / 2)
	end

	local v8 = (a1 or 64) / 32

	M.drawSwing(unit.x, unit.y - (a1 or 64) / 2 + 26 * v8, v6, v7, fn9(unit))
end

return M
