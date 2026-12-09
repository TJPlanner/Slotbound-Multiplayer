-- Submodule: src.ui.effects.cell_moves

local healing_spring = require("src.ui.effects.healing_spring")
local ricochet_stone = require("src.ui.effects.ricochet_stone")
local item_effects = require("src.ui.effects.item_effects")

local s1 = {
	PATH = "src/sprites/units/Summons/GuardianTotem.png",
	B = 2
}

local function fn1(a1, a2, a3)
	return {
		a1 / 255,
		a2 / 255,
		a3 / 255
	}
end

local s2 = fn1(143, 227, 192)
local s3 = fn1(216, 255, 236)

local function clamp01(val)
	return math.max(0, math.min(1, val))
end

local function fn2(a1)
	a1 = clamp01(a1)

	return a1 * a1 * (3 - 2 * a1)
end

local function fn3(a1)
	local sinA = math.sin(a1 * 12.9898) * 43758.5453

	return sinA - math.floor(sinA)
end

local function fn4()
	return love.timer and love.timer.getTime and love.timer.getTime() or 0
end

local function fn5(a1)
	local elapsed = a1.t or 0

	if elapsed < 0.08 then
		return fn2(elapsed / 0.08)
	end

	return 1 - fn2((elapsed - 0.08) / 0.4)
end

s1.envelope = fn5

local s4

function s1.image()
	if s4 == nil then
		local ok, res = pcall(love.graphics.newImage, s1.PATH)

		if ok and res then
			res:setFilter("nearest", "nearest")
		end

		s4 = ok and res or false
	end

	return s4 or nil
end

local function fn6(a1)
	local allySize32 = tonumber(a1 and a1.ui and a1.ui.battle and a1.ui.battle.allySize32) or 64

	return math.max(1, math.floor(math.max(32, math.floor(allySize32 / 32) * 32) / 32))
end

function s1.drawTotem(fx, a1)
	local v1 = s1.image()

	if not fx or not v1 then
		return
	end

	a1 = a1 or 2

	love.graphics.push("all")
	love.graphics.setShader()
	love.graphics.setColor(1, 1, 1, 1)
	love.graphics.draw(v1, math.floor(fx.x - 16 * a1 + 0.5), math.floor(fx.footY - 32 * a1 + 0.5), 0, a1, a1)
	love.graphics.pop()
end

local function fn7(fx, a1)
	local rift = fx.riftShown and fx.rift

	return rift and a1 >= rift.y and a1 < rift.y + rift.h
end

function s1.drawLine(fx, a1, a2, a3)
	local lg = love.graphics
	local v1 = fx.footY - 17 * (a3 or 2) * 0.5
	local v2 = fx.x + 1

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("add", "alphamultiply")

	for i4 = math.floor(fx.top), fx.bottom - 1, 2 do
		if not fn7(fx, i4) then
			local bottom = math.min(1, (i4 - fx.top + 1) / 8, (fx.bottom - i4) / 8) * (0.8 + 0.2 * math.sin((math.abs(i4 - v1) - a1 * 20) / 60 * math.pi * 2))

			lg.setColor(s2[1], s2[2], s2[3], 0.1 * bottom)
			lg.rectangle("fill", v2 - 6, i4, 12, 2)
			lg.setColor(s2[1], s2[2], s2[3], 0.16 * bottom)
			lg.rectangle("fill", v2 - 4, i4, 8, 2)
			lg.setColor(s2[1], s2[2], s2[3], 0.26 * bottom)
			lg.rectangle("fill", v2 - 2, i4, 4, 2)
			lg.setColor(s3[1], s3[2], s3[3], 0.42 * bottom)
			lg.rectangle("fill", v2 - 1, i4, 2, 2)
		end
	end

	for i5, item in ipairs(a2 or {}) do
		local v3 = fn5(item)
		local v4 = math.max(fx.top, item.y - 16)
		local v5 = math.min(fx.bottom, item.y + 4)

		if v3 > 0 and v4 < v5 then
			lg.setColor(s3[1], s3[2], s3[3], 0.32 * v3)
			lg.rectangle("fill", v2 - 2, v4, 4, v5 - v4)
		end
	end

	lg.pop()
end

function s1.drawGround(self, a1)
	local guardianTotemSpot = require("src.game.combat").guardian_totem.spot(self, a1)

	if not guardianTotemSpot then
		return
	end

	local v1 = fn6(self)
	local v2 = fn4()

	guardianTotemSpot.riftShown = guardianTotemSpot.rift and self._stage6SplitStartedAt and v2 - self._stage6SplitStartedAt >= 1 or false

	s1.drawLine(guardianTotemSpot, v2, self._guardianTotemHits or {}, v1)
	require("src.ui.widgets").shadow.draw(guardianTotemSpot.x, guardianTotemSpot.footY + 4, 11, 7, v1, 0.9, nil, 2)
end

function s1.drawSparks(self, guardianTotemHits)
	if not self or not guardianTotemHits or not guardianTotemHits[1] then
		return
	end

	love.graphics.push("all")
	love.graphics.setShader()

	for i4, item in ipairs(guardianTotemHits) do
		local v1 = clamp01(item.t / 0.5)
		local v2 = fn5(item)

		if v2 > 0 then
			for i5 = 1, 3 do
				local v3 = (2 + i5 * 3 + fn3(item.seed + i5) * 3) * fn2(v1)
				local v4 = -(4 + i5 * 4) * fn2(v1) + 10 * v1 * v1

				love.graphics.setColor(s3[1], s3[2], s3[3], 0.9 * v2)
				love.graphics.rectangle("fill", math.floor((self.x + v3) / s1.B) * s1.B, math.floor((item.y - 6 - i5 * 3 + v4) / s1.B) * s1.B, s1.B, s1.B)
			end
		end
	end

	love.graphics.pop()
end

function s1.drawFront(self)
	local guardianTotemHits = self and self._guardianTotemHits

	if not guardianTotemHits or not guardianTotemHits[1] then
		return
	end

	s1.drawSparks(require("src.game.combat").guardian_totem.spot(self), guardianTotemHits)
end

local function fn8(a1)
	s1.drawTotem(a1.spot, a1.scale)
end

function s1.appendDepthEntries(self, a1, a2, fn)
	local guardianTotemSpot = require("src.game.combat").guardian_totem.spot(self)

	if not guardianTotemSpot then
		return a2
	end

	local v1 = fn6(self)
	local guardianTotemPart = self._guardianTotemPart

	if not guardianTotemPart then
		guardianTotemPart = {
			drawDepthPart = fn8
		}
		self._guardianTotemPart = guardianTotemPart
	end

	guardianTotemPart.spot, guardianTotemPart.scale, guardianTotemPart.x = guardianTotemSpot, v1, guardianTotemSpot.x
	guardianTotemPart.depthY, guardianTotemPart.opaqueDepthY = guardianTotemSpot.footY - 16 * v1, guardianTotemSpot.footY
	a2 = a2 + 1

	fn(self, a1, a2, guardianTotemPart.depthY, "vfx", guardianTotemPart)

	return a2
end

function s1.rosterStep(self, a1, a2)
	local fx = self and not self._guardianTotemRosterDrawn and require("src.game.combat").guardian_totem.spot(self, a2)

	if not fx then
		return
	end

	local v1 = fn6(self)

	if a1 == nil or a1.ru and a1.ru._held or (tonumber(a1.y) or 0) > fx.footY - 16 * v1 then
		self._guardianTotemRosterDrawn = true

		s1.drawTotem(fx, v1)
	end
end

function s1.rosterEnd(self, a1, a2)
	if not a2 then
		s1.rosterStep(self, nil, a1)
	end

	if self then
		self._guardianTotemRosterDrawn = nil
	end
end

item_effects.guardian_totem = s1

local s5 = {
	OUT = 0.4,
	B = 2,
	STRIKE = 0.24,
	LEAP = 14,
	HOP = 8,
	SPRING = 0.16,
	IN = 0.5,
	UNDER = 2
}

local function fn9(a1, a2, a3)
	return {
		a1 / 255,
		a2 / 255,
		a3 / 255
	}
end

local s6 = fn9(145, 100, 61)
local s7 = fn9(98, 64, 35)
local s8 = fn9(74, 38, 18)

s5.P = {
	light = s6,
	mid = s7,
	dark = s8
}

local function clamp1(val)
	return math.max(0, math.min(1, val))
end

local function fn10(a1)
	a1 = clamp1(a1)

	return a1 * a1 * (3 - 2 * a1)
end

local function fn11(a1)
	local sinA = math.sin(a1 * 12.9898 + 4.1414) * 43758.5453

	return sinA - math.floor(sinA)
end

local function fn12(a1, footY, a2, a3, a4, a5)
	love.graphics.setColor(a2[1], a2[2], a2[3], a3 or 1)
	love.graphics.rectangle("fill", math.floor(a1 / s5.B) * s5.B, math.floor(footY / s5.B) * s5.B, (a4 or 1) * s5.B, (a5 or 1) * s5.B)
end

function s5.sink(tunnel)
	local elapsed = tunnel.t or 0

	if tunnel.phase == "under" then
		return 1, 0
	end

	if tunnel.phase == "dig" then
		if elapsed < s5.SPRING then
			local v1 = elapsed / s5.SPRING

			return 0, s5.HOP * (1 - (1 - v1)^2)
		end

		local v2 = clamp1((elapsed - s5.SPRING) / (s5.OUT - s5.SPRING))

		return v2 * v2, s5.HOP * (1 - v2)^2
	end

	if tunnel.phase == "rise" then
		local v3 = elapsed - (tunnel.riseAt or elapsed)

		return 1 - fn10(v3 / 0.16), s5.LEAP * math.sin(math.pi * clamp1(v3 / s5.IN))
	end

	return 0, 0
end

function s5.under(tunnel)
	local from = tunnel.from
	local dest = tunnel.dest

	if not dest then
		return from.x, from.footY
	end

	if tunnel.phase == "rise" or tunnel.phase == "done" then
		return dest.x, dest.footY
	end

	local v1 = fn10(((tunnel.t or 0) - s5.OUT) / (s5.UNDER - s5.OUT))

	return from.x + (dest.x - from.x) * v1, from.footY + (dest.footY - from.footY) * v1
end

local function fn13(a1, footY, a2, a3, a4)
	local v1 = s5.B
	local v2 = math.floor(a2 / 2)

	for i4 = 0, a3 - 1 do
		local v3 = math.max(0, v2 - i4)

		for i5 = -v3, v3 do
			local v4 = (i4 == a3 - 1 or i5 == -v3) and s6 or i5 == v3 and s8 or s7

			fn12(a1 + i5 * v1, footY - (i4 + 1) * v1, v4, a4)
		end
	end

	for i6 = -v2, v2 do
		fn12(a1 + i6 * v1, footY, s8, a4 * 0.6)
	end
end

local function fn14(a1, footY, a2, a3, a4, a5, a6, a7)
	if a2 < 0 or a3 <= a2 then
		return
	end

	local v1 = {
		s6,
		s7,
		s8
	}
	local v2 = a2 / a3
	local v3 = 1 - fn10((v2 - 0.6) / 0.4)

	for i4 = 1, a4 do
		local v4 = (i4 % 2 == 0 and 1 or -1) * a6 * (0.4 + 0.6 * fn11(a7 + i4))
		local v5 = a5 * (0.6 + 0.4 * fn11(a7 + i4 * 3))
		local v6 = a1 + v4 * v2
		local v7 = footY - v5 * 4 * v2 * (1 - v2) + 2
		local v8 = v1[i4 % #v1 + 1]

		fn12(v6, v7 - 2, v8, v3)

		if i4 % 3 == 0 then
			fn12(v6 + s5.B, v7 - 2, v8, v3)
		end
	end
end

function s5.drawGroundState(tunnel)
	local elapsed = tunnel.t or 0
	local v1 = tunnel.from.x
	local footY = tunnel.from.footY
	local v2 = tunnel.riseAt and elapsed - tunnel.riseAt or nil

	love.graphics.push("all")
	love.graphics.setShader()

	local v3 = elapsed - s5.STRIKE

	if v3 >= 0 then
		local v4 = 1 - fn10((v3 - 0.8) / 0.5)

		if v4 > 0 then
			fn13(v1, footY, 7, math.min(3, 1 + math.floor(v3 / 0.06)), v4)
		end
	end

	if tunnel.phase == "under" then
		local v5, footY2 = s5.under(tunnel)

		fn13(v5, footY2, 5, 2, 1)
	end

	if v2 then
		local v6 = 1 - fn10((v2 - 1) / 0.6)

		if v6 > 0 then
			fn13(tunnel.dest.x, tunnel.dest.footY, 7, 3, v6)
		end
	end

	love.graphics.pop()
end

function s5.drawFrontState(tunnel)
	local elapsed = tunnel.t or 0
	local v1 = tunnel.from.x
	local footY = tunnel.from.footY
	local v2 = tunnel.riseAt and elapsed - tunnel.riseAt or nil

	love.graphics.push("all")
	love.graphics.setShader()
	fn14(v1, footY, elapsed - s5.STRIKE, 0.6, 8, 20, 20, 3)

	if tunnel.phase == "under" then
		local v3, footY2 = s5.under(tunnel)
		local OUT = math.floor((elapsed - s5.OUT) / 0.2)

		fn14(v3 - 4, footY2, elapsed - s5.OUT - OUT * 0.2, 0.3, 2, 6, 6, 40 + OUT)
	end

	if v2 then
		fn14(tunnel.dest.x, tunnel.dest.footY, v2, 0.7, 10, 30, 24, 9)
		fn14(tunnel.dest.x, tunnel.dest.footY, v2 - s5.IN + 0.04, 0.4, 4, 8, 12, 17)
	end

	love.graphics.pop()
end

function s5.drawGround(self)
	local tunnel = self and self._tunnel

	if tunnel and tunnel.from then
		s5.drawGroundState(tunnel)
	end
end

function s5.drawFront(self)
	local tunnel = self and self._tunnel

	if tunnel and tunnel.from then
		s5.drawFrontState(tunnel)
	end
end

function s5.depthOf(self, a1)
	local tunnel = self and self._tunnel

	if not tunnel or tunnel.phase == "done" then
		return 0
	end

	local v1, v2 = s5.sink(tunnel)

	return math.floor(v1 * a1 - v2 + 0.5)
end

item_effects.tunnel = s5

local s9 = {
	draw = function(a1)
		ricochet_stone.draw(a1)
		item_effects.guardian_totem.drawFront(a1)
		item_effects.tunnel.drawFront(a1)
		item_effects.ancient_boomerang.draw(a1)
		item_effects.drowned_scepter.draw(a1)
		item_effects.brimstone_gust.draw(a1)
		item_effects.gale_sword.draw(a1)
	end
}

item_effects.front = s9

local s10 = {
	B = 2
}

local function fn15(a1, a2, a3)
	return {
		a1 / 255,
		a2 / 255,
		a3 / 255
	}
end

local s11 = fn15(160, 94, 173)
local s12 = fn15(181, 133, 247)
local s13 = fn15(254, 175, 240)
local s14 = fn15(220, 188, 255)
local halfAt = healing_spring.halfAt
local rimRuns = healing_spring.rimRuns

local function fn16(a1)
	a1 = math.max(0, math.min(1, a1))

	return a1 * a1 * (3 - 2 * a1)
end

local function fn17(a1, a2)
	love.graphics.setColor(a1[1], a1[2], a1[3], a2)
end

local function fn18(a1, a2, a3, a4, a5)
	love.graphics.rectangle("fill", a1 + a3 * s10.B, a2 + a4 * s10.B, (a5 or 1) * s10.B, s10.B)
end

local function fn19(a1, a2, a3, a4, a5, a6, a7, a8)
	local v1, v2 = rimRuns(a3, a4)

	if a7 then
		fn17(a7, a8)

		for i4, item in ipairs(v2) do
			fn18(a1, a2, item[2], item[1], item[3])
		end
	end

	fn17(a5, a6)

	for i5, item2 in ipairs(v1) do
		fn18(a1, a2, item2[2], item2[1], item2[3])
	end
end

local function fn20(a1, a2, a3, a4, now, a5)
	fn17(s11, 0.22 + 0.1 * a5)

	for i4 = -a4, a4 do
		local v1 = halfAt(a3, a4, i4)

		if v1 >= 0 then
			fn18(a1, a2, -v1, i4, v1 * 2 + 1)
		end
	end

	local v2 = math.floor(a3 * 0.58 + 0.5)
	local v3 = math.max(1, math.floor(a4 * 0.58 + 0.5))

	fn19(a1, a2, v2, v3, s12, 0.65 + 0.2 * a5)
	fn19(a1, a2, a3, a4, s14, 0.9 + 0.1 * a5, s12, 0.5 + 0.15 * a5)

	for i5 = 0, 7 do
		local v4 = i5 / 8 * math.pi * 2 + now * math.pi * 2 / 16
		local v5 = math.floor(math.cos(v4) * a3 * 0.79 + 0.5)
		local v6 = math.floor(math.sin(v4) * a4 * 0.79 + 0.5)

		fn17(s13, 0.85 + 0.15 * a5)
		fn18(a1, a2, v5, v6, 1)
		fn17(s12, 0.7 + 0.2 * a5)
		fn18(a1, a2, v5 + (i5 % 2 == 0 and 1 or -1), v6, 1)
	end

	fn17(s13, 0.85 + 0.15 * a5)
	fn18(a1, a2, 0, 0, 1)
	fn17(s12, 0.7)
	fn18(a1, a2, -1, 0, 1)
	fn18(a1, a2, 1, 0, 1)
	fn18(a1, a2, 0, -1, 1)
	fn18(a1, a2, 0, 1, 1)
end

function s10.drawAt(magicCircleSpot, now, a1, a2)
	if not magicCircleSpot then
		return
	end

	local v1 = a1 and fn16((now - a1) / 0.7) or 1

	if v1 <= 0 then
		return
	end

	local v2 = math.max(2, math.floor(magicCircleSpot.rx / s10.B * v1 + 0.5))
	local v3 = math.max(1, math.floor(magicCircleSpot.ry / s10.B * v1 + 0.5))
	local v4 = math.floor((magicCircleSpot.x - s10.B * 0.5) / s10.B + 0.5) * s10.B
	local v5 = math.floor((magicCircleSpot.y - s10.B * 0.5) / s10.B + 0.5) * s10.B

	love.graphics.push("all")
	love.graphics.setShader()
	fn20(v4, v5, v2, v3, now, a2 or 0)
	love.graphics.pop()
end

function s10.draw(self, a1)
	local magicCircleSpot = require("src.game.combat").magic_circle.spot(self)

	if not magicCircleSpot then
		return
	end

	local now = love.timer and love.timer.getTime and love.timer.getTime() or 0
	local magicCircleGlowAt = self._magicCircleGlowAt or now
	local magicCircleOn = self._magicCircleOn and 1 or 0
	local magicCircleGlow = self._magicCircleGlow or 0
	local v1 = magicCircleGlow + (magicCircleOn - magicCircleGlow) * math.min(1, math.max(0, now - magicCircleGlowAt) * 6)

	self._magicCircleGlow, self._magicCircleGlowAt = v1, now

	s10.drawAt(magicCircleSpot, now, self._magicCircleBornAt, v1)
end

item_effects.magic_circle = s10

local s15 = {
	draw = function(a1, a2)
		healing_spring.draw(a1, a2)
		item_effects.magic_circle.draw(a1, a2)
		item_effects.guardian_totem.drawGround(a1, a2)
		item_effects.shadow_wing.draw(a1)
	end
}

item_effects.ground = s15

local s16 = {
	PERIOD = 2.2,
	POP_GAP = 0.4,
	SLIDE = 0.28
}

local function fn21(a1, a2, a3)
	return {
		a1 / 255,
		a2 / 255,
		a3 / 255
	}
end

local s17 = fn21(46, 28, 44)
local s18 = fn21(255, 195, 0)

local function fn22()
	return love.timer and love.timer.getTime and love.timer.getTime() or 0
end

local function fn23(a1)
	a1 = math.max(0, math.min(1, a1))

	return a1 * a1 * (3 - 2 * a1)
end

local function fn24(a1, a2)
	love.graphics.setColor(a1[1], a1[2], a1[3], a2 or 1)
end

function s16.borrowed(self)
	local list2 = {}

	for i4, item in ipairs(self and type(self._itemPurchased) == "table" and self._itemPurchased or {}) do
		if type(item) == "table" and item._peddler then
			list2[#list2 + 1] = item
		end
	end

	return list2
end

local proxy = setmetatable({}, {
	__mode = "k"
})

function s16.dashes(img, a1, a2, a3, a4)
	if not img then
		return
	end

	local v1 = proxy[img]

	if not v1 then
		v1 = {}

		local imgW, imgH = img:getDimensions()

		local function fn85(a5, a6)
			if a5 < 0 or a6 < 0 or a5 >= imgW or a6 >= imgH then
				return false
			end

			local pxR, pxG, pxB, pxA = img:getPixel(a5, a6)

			return pxA > 0.05
		end

		for i4 = 0, imgH - 1 do
			for i5 = 0, imgW - 1 do
				if fn85(i5, i4) and (not fn85(i5 - 1, i4) or not fn85(i5 + 1, i4) or not fn85(i5, i4 - 1) or not fn85(i5, i4 + 1)) and math.floor((i5 + i4) / 2) % 2 == 0 then
					v1[#v1 + 1] = {
						i5,
						i4
					}
				end
			end
		end

		proxy[img] = v1
	end

	a3 = a3 or 1

	love.graphics.push("all")
	love.graphics.setShader()
	fn24(s18, 0.9 * (a4 or 1))

	for i6, item in ipairs(v1) do
		love.graphics.rectangle("fill", a1 + item[1] * a3, a2 + item[2] * a3, a3, a3)
	end

	love.graphics.pop()
end

local function fn25(a1, a2)
	local itemPanelShapeRipple = a1 and a1._itemPanelShapeRipple
	local peddlersPackPanel = a1 and a1._peddlersPackPanel

	for i4, item in ipairs(s16.borrowed(a1)) do
		local v1 = itemPanelShapeRipple and itemPanelShapeRipple[item]

		if v1 and v1 ~= item._seenRipple then
			item._seenRipple, item._firedAt = v1, a2

			if peddlersPackPanel and peddlersPackPanel.key ~= nil and a2 - (a1._peddlerPopAt or -1) >= s16.POP_GAP then
				a1._peddlerPopAt = a2
				a1._itemPanelClickPop = a1._itemPanelClickPop or {}
				a1._itemPanelClickPop[peddlersPackPanel.key] = {
					offsetY = 0,
					settleDurSec = 0.28,
					reboundDurSec = 0.11,
					reboundPx = 10,
					phase = "press",
					pressPx = 9,
					pressDurSec = 0.075,
					t = 0
				}
				itemPanelShapeRipple[peddlersPackPanel.key] = {
					dur = 0.95,
					delay = 0.065,
					impact = true,
					t = 0
				}
			end
		end
	end
end

local function fn26(a1, a2, a3, a4, a5)
	if a4 <= 0 then
		return
	end

	local v1 = a4 * 2 + (a4 - 1) * 2
	local v2 = math.floor(a1 + (a3 - v1) / 2 + 0.5)

	for i4 = 1, a4 do
		if i4 ~= a5 then
			fn24(s17, 0.7)
		else
			fn24(s18)
		end

		love.graphics.rectangle("fill", v2 + (i4 - 1) * 4, a2 + a3 + 2, 2, 2)
	end
end

function s16.flipWant(a1, a2)
	if #a1 == 0 then
		return "bag"
	end

	local peddlerBorn = a1[1]._peddlerBorn or a2
	local PERIOD = math.floor(math.max(0, a2 - peddlerBorn) / s16.PERIOD) % #a1 + 1
	local v1
	local v2 = -math.huge

	for i4, item in ipairs(a1) do
		if item._firedAt and a2 >= item._firedAt and v2 < item._firedAt then
			v1, v2 = i4, item._firedAt
		end
	end

	if v1 and a2 - v2 < s16.PERIOD then
		PERIOD = v1
	end

	return a1[PERIOD]
end

function s16.packIcon(self, a1, a2, a3, a4, img, a5)
	a5 = a5 or fn22()

	local v1 = s16.borrowed(self)
	local peddlerFlip = self and self._peddlerFlip

	if #v1 == 0 and peddlerFlip and peddlerFlip.cur ~= nil and peddlerFlip.cur ~= "bag" then
		peddlerFlip.prev, peddlerFlip.cur, peddlerFlip.at = peddlerFlip.cur, "bag", a5
	end

	local v2 = peddlerFlip and peddlerFlip.at and a5 - peddlerFlip.at < s16.SLIDE

	if #v1 == 0 and not v2 then
		return false
	end

	if not peddlerFlip then
		peddlerFlip = {}
		self._peddlerFlip = peddlerFlip
	end

	local v3 = s16.flipWant(v1, a5)

	if peddlerFlip.cur ~= v3 then
		peddlerFlip.prev, peddlerFlip.cur, peddlerFlip.at = peddlerFlip.cur or "bag", v3, a5
	end

	a4 = a4 or 1

	local v4 = a1 and a1:getWidth() * a4 or 32
	local peddlersPackPanel = self._peddlersPackPanel
	local lg = love.graphics

	lg.push("all")

	if peddlersPackPanel and #v1 > 0 then
		s16.dashes(img, peddlersPackPanel.x, peddlersPackPanel.y, peddlersPackPanel.scale or 1)
	end

	local v5 = fn23((a5 - (peddlerFlip.at or -1)) / s16.SLIDE)
	local v6 = peddlerFlip.cur ~= "bag"

	local function fn85(a6, a7)
		local v9 = a6 == "bag" and a1 or require("src.game.item").getIcon(a6)

		if not v9 then
			return
		end

		lg.setColor(1, 1, 1, 1)
		lg.draw(v9, a2, a3 + a7, 0, a4, a4)
	end

	local px, py = lg.transformPoint(a2, a3)
	local px2, py2 = lg.transformPoint(a2 + v4, a3 + v4)

	lg.intersectScissor(px, py, px2 - px, py2 - py)

	if not (v5 < 1) then
		fn85(peddlerFlip.cur, 0)
	else
		local v7 = math.floor(v4 * v5 + 0.5)

		fn85(peddlerFlip.prev, v6 and -v7 or v7)
		fn85(peddlerFlip.cur, v6 and v4 - v7 or v7 - v4)
	end

	lg.setScissor()

	local v8

	for i4, item in ipairs(v1) do
		if item == peddlerFlip.cur then
			v8 = i4
		end
	end

	fn26(a2, a3, v4, #v1, v8)
	lg.pop()

	return true
end

function s16.barHover(self, a1, a2)
	fn25(self, a2 or fn22())

	local peddlerFlip = self and self._peddlerFlip

	if type(a1) == "table" and a1.key == "PeddlersPack" and peddlerFlip and type(peddlerFlip.cur) == "table" and peddlerFlip.cur._peddler then
		return peddlerFlip.cur
	end

	return a1
end

item_effects.peddlers_pack = s16

local s19 = {
	GROW = 0.35
}
local s20 = {
	1,
	1,
	1
}
local s21 = {
	1,
	0.8352941176470589,
	0.6352941176470588
}

local function clamp2(val)
	return math.max(0, math.min(1, val))
end

local function fn27(a1)
	a1 = clamp2(a1)

	return a1 * a1 * (3 - 2 * a1)
end

local function fn28(a1, a2, a3)
	local sinA = math.sin(a1 * 12.9898 + a2 * 78.233 + (a3 or 0) * 37.719) * 43758.5453

	return sinA - math.floor(sinA)
end

local function fn29(fx, fn)
	local cx = tonumber(fx.cx) or 0
	local cy = tonumber(fx.cy) or 0
	local radiusX = math.max(1, tonumber(fx.radiusX) or 1) + 0.5
	local radiusY = math.max(1, tonumber(fx.radiusY) or 1) + 0.5
	local shapePower = math.max(1.2, tonumber(fx.shapePower) or 2)

	for i4, row in ipairs(fx.rows or {}) do
		local v1 = cx + (row.shift or 0)

		for i5 = v1 - row.half, v1 + row.half do
			local v2 = ((math.abs(i5 - cx) / radiusX)^shapePower + (math.abs(row.y - cy) / radiusY)^shapePower)^(1 / shapePower)

			fn(i5, row.y, math.min(1, v2))
		end
	end
end

local function fn30(fx, distFn)
	for i4, borderSpan in ipairs(fx.borderSpans or {}) do
		for i5, span in ipairs(borderSpan.spans or {}) do
			for i6 = span.x, span.x + span.width - 1 do
				distFn(i6, borderSpan.y)
			end
		end
	end
end

local function fn31(fx, fx2)
	local v1 = (fx2.dur or 0) - (fx2.left or 0)
	local v2 = clamp2((fx2.left or 0) / math.max(0.01, fx2.dur or 1))
	local v3 = (fx2.left or 0) > 0 and 1 or clamp2(1 + (fx2.left or 0) / 0.4)

	if fx.life and fx.dur and fx.dur > 0 then
		v3 = v3 * clamp2(fx.life / fx.dur)
	end

	return v1, v2, v3
end

local function fn32(fx, hard, a1, a2, a3, a4, a5, a6)
	if a3 >= s19.GROW then
		return true
	end

	local v1 = hard.x and a4 and (hard.x - a4.x) / a5 or fx.cx
	local v2 = hard.y and a4 and (hard.y - a4.y) / a6 or fx.cy
	local v3 = a3 / s19.GROW * 2 * math.max(fx.radiusX or 10, fx.radiusY or 6)

	return (a1 - v1)^2 + ((a2 - v2) * 1.6)^2 <= v3 * v3
end

local function fn33(a1, a2, a3, a4, a5, a6, a7)
	love.graphics.setColor(a6[1], a6[2], a6[3], a7)
	love.graphics.rectangle("fill", a1.x + a4 * a2, a1.y + a5 * a3, a2, a3)
end

function s19.surface(fx, hard, a1, a2, a3, a4)
	local v1, v2, v3 = fn31(fx, hard)

	if v3 <= 0 then
		return
	end

	local v4 = (fx.cx or 0) * 3 + (fx.cy or 0) * 11
	local v5 = 0.45 + 0.55 * fn27(v2 / 0.3)
	local v6 = (a4 or 0) % 2.6 / 2.6
	local v7 = 1 + math.floor((1 - v2) * 5)
	local cx = fx.cx or 0
	local cy = fx.cy or 0

	fn29(fx, function(a5, a6, a7)
		if not fn32(fx, hard, a5, a6, v1, a1, a2, a3) then
			return
		end

		local v8 = (0.42 + 0.18 * (1 - a7)) * v5
		local v9 = math.abs(((a5 - cx) * 0.04 + (a6 - cy) * 0.08 + 1) % 1 - v6)

		if v9 < 0.08 then
			v8 = v8 + 0.12 * (1 - v9 / 0.08) * v5
		end

		fn33(a1, a2, a3, a5, a6, s21, v8 * v3)

		for i4 = 1, v7 do
			local v10 = fn28(i4, v4) * math.pi * 2
			local cosA = math.cos(v10)
			local sinA = math.sin(v10) * 0.55
			local v11 = (a5 - cx) * cosA + (a6 - cy) * sinA
			local v12 = math.abs((a5 - cx) * sinA - (a6 - cy) * cosA)

			if v11 > 0 and v12 < 0.6 then
				fn33(a1, a2, a3, a5, a6, s20, 0.75 * v5 * v3)
			end
		end
	end)
	fn30(fx, function(a5, a6)
		fn33(a1, a2, a3, a5, a6, s21, 0.7 * v5 * v3)
	end)
end

function s19.draw(self, a1, a2, a3, a4, a5)
	local hardeningPowder = self and self._hardeningPowder

	if not hardeningPowder or not a1 then
		return
	end

	love.graphics.push("all")
	love.graphics.setShader()

	for i4, fx in ipairs(a2 or {}) do
		local hard = hardeningPowder.hard[fx]

		if hard then
			s19.surface(fx, hard, a1, a3, a4, a5)
		end
	end

	love.graphics.pop()
end

item_effects.hardening_powder = s19

local s22 = {
	CATCH = 0.25,
	B = 2,
	STYLE = "wood",
	SPIN = 15,
	ARM = 5.2,
	THICK = 0.9,
	ANGLES = 16,
	STYLES = {
		"wood",
		"glow",
		"whirl",
		"crescent"
	}
}

local function fn34(a1, a2, a3)
	return {
		a1 / 255,
		a2 / 255,
		a3 / 255
	}
end

local s23 = fn34(46, 28, 44)
local s24 = fn34(181, 149, 122)
local s25 = fn34(165, 108, 108)
local s26 = fn34(255, 195, 0)
local s27 = fn34(255, 151, 0)
local s28 = fn34(255, 107, 8)
local s29 = fn34(229, 220, 211)

local function clamp3(val)
	return math.max(0, math.min(1, val))
end

local function fn35(a1)
	a1 = clamp3(a1)

	return a1 * a1 * (3 - 2 * a1)
end

local function fn36(unit, a1)
	local outDur = math.max(0.01, unit.outDur or 0.2)

	local function fn85(a2)
		local sinA = math.sin(clamp3(a2 / outDur) * math.pi * 0.5)

		return unit.sx + (unit.tx - unit.sx) * sinA, unit.sy + (unit.ty - unit.sy) * sinA
	end

	local function fn86(backDur3)
		local v1 = 1 - math.cos(clamp3(backDur3 / math.max(0.01, unit.backDur or outDur)) * math.pi * 0.5)
		local homeX = unit.homeX or unit.sx
		local homeY = unit.homeY or unit.sy

		return unit.tx + (homeX - unit.tx) * v1, unit.ty + (homeY - unit.ty) * v1
	end

	local backDur = (unit.t or 0) - a1

	if unit.phase == "out" then
		return fn85(math.max(0, backDur))
	end

	if unit.phase == "back" then
		if backDur >= 0 then
			return fn86(backDur)
		end

		return fn85(outDur + backDur)
	end

	local backDur2 = unit.backDur or outDur

	if backDur >= 0 then
		return fn86(backDur2)
	end

	if backDur2 + backDur >= 0 then
		return fn86(backDur2 + backDur)
	end

	return fn85(outDur + backDur2 + backDur)
end

s22.pointAt = fn36

local function fn37(unit)
	local v1, v2 = fn36(unit, 0)
	local v3, v4 = fn36(unit, 0.03)

	return clamp3(math.sqrt((v1 - v3)^2 + (v2 - v4)^2) / 0.03 / 361)
end

local function fn38(unit, a1)
	return ((unit.age or 0) - (a1 or 0)) * s22.SPIN * ((unit.facing or 1) < 0 and -1 or 1)
end

local function fn39(a1)
	local cosA = math.cos(a1) * s22.ARM * 0.25
	local sinA = math.sin(a1) * s22.ARM * 0.25
	local v1 = a1 + math.pi * 2 / 3
	local v2 = a1 - math.pi * 2 / 3

	return cosA, sinA, cosA + math.cos(v1) * s22.ARM, sinA + math.sin(v1) * s22.ARM, cosA + math.cos(v2) * s22.ARM, sinA + math.sin(v2) * s22.ARM
end

s22.arms = fn39

local function fn40(a1, a2, a3, a4, a5, a6)
	local v1 = a5 - a3
	local v2 = a6 - a4
	local v3 = clamp3(((a1 - a3) * v1 + (a2 - a4) * v2) / (v1 * v1 + v2 * v2))
	local v4 = a3 + v1 * v3
	local v5 = a4 + v2 * v3

	return math.sqrt((a1 - v4)^2 + (a2 - v5)^2), v3
end

local s30 = {}

for i = 0, s22.ANGLES - 1 do
	local s31 = i / s22.ANGLES * math.pi * 2 - math.pi / 2
	local s32, s33, s34, s35, s36, s37 = fn39(s31)
	local s38 = {}
	local s39 = 7

	for j = -s39, s39 do
		for k = -s39, s39 do
			local s40, s41 = fn40(k, j, s32, s33, s34, s35)
			local s42, s43 = fn40(k, j, s32, s33, s36, s37)
			local s44 = s40
			local s45 = s41

			if s42 < s40 then
				s44, s45 = s42, s43
			end

			if s44 <= s22.THICK then
				local s46 = s24

				if s45 < 0.2 then
					s46 = s29
				elseif s45 > 0.86 then
					s46 = s27
				elseif s45 > 0.74 then
					s46 = s26
				elseif (k - s32) * math.cos(s31) + (j - s33) * math.sin(s31) < -1.2 then
					s46 = s25
				end

				s38[j * 100 + k] = s46
			end
		end
	end

	local list = {}

	for i2 = -s39 - 1, s39 + 1 do
		for i3 = -s39 - 1, s39 + 1 do
			local s47 = s38[i2 * 100 + i3]

			if not s47 and (s38[i2 * 100 + i3 - 1] or s38[i2 * 100 + i3 + 1] or s38[(i2 - 1) * 100 + i3] or s38[(i2 + 1) * 100 + i3]) then
				s47 = s23
			end

			if s47 then
				list[#list + 1] = {
					i3,
					i2,
					s47
				}
			end
		end
	end

	s30[i + 1] = list
end

s22.FRAMES = s30

local function fn41(a1)
	local ANGLES = math.floor(a1 / (math.pi * 2) * s22.ANGLES + 0.5) % s22.ANGLES

	return s30[ANGLES + 1]
end

local function fn42(a1, a2, a3, a4, a5, a6)
	local lg = love.graphics
	local v1 = s22.B
	local v2 = math.floor(a2 / v1 + 0.5) * v1
	local v3 = math.floor(a3 / v1 + 0.5) * v1

	for i4, item in ipairs(a1) do
		if not a6 or item[3] ~= s23 then
			local v4 = a5 or item[3]

			lg.setColor(v4[1], v4[2], v4[3], a4)
			lg.rectangle("fill", v2 + item[1] * v1 - v1 * 0.5, v3 + item[2] * v1 - v1 * 0.5, v1, v1)
		end
	end
end

local function fn43(unit)
	if unit.phase == "caught" then
		return 1 - fn35((unit.t or 0) / s22.CATCH)
	end

	return 1
end

local s48 = {
	wood = function(unit)
		local v1 = fn43(unit)

		if v1 <= 0 then
			return
		end

		if unit.phase ~= "caught" then
			for i4, item in ipairs({
				0.07,
				0.035
			}) do
				local v2, v3 = fn36(unit, item)

				fn42(fn41(fn38(unit, item)), v2, v3, v1 * (i4 == 1 and 0.18 or 0.34), s24, true)
			end
		end

		fn42(fn41(fn38(unit)), unit.x, unit.y, v1)
	end,
	glow = function(unit)
		local v1 = fn43(unit)

		if v1 <= 0 then
			return
		end

		local lg = love.graphics

		lg.push("all")
		lg.setBlendMode("add", "alphamultiply")
		lg.setLineStyle("smooth")

		if unit.phase ~= "caught" then
			local v2 = 10
			local v3, v4 = fn36(unit, 0)

			for i4 = 1, v2 do
				local v5, v6 = fn36(unit, i4 * 0.022)
				local v7 = 1 - i4 / (v2 + 1)

				lg.setLineWidth(1 + 4 * v7)
				lg.setColor(s27[1], s27[2], s27[3], 0.3 * v7 * v1)
				lg.line(v3, v4, v5, v6)
				lg.setLineWidth(1 + 1.5 * v7)
				lg.setColor(s26[1], s26[2], s26[3], 0.28 * v7 * v1)
				lg.line(v3, v4, v5, v6)

				v3, v4 = v5, v6
			end
		end

		for i5, item in ipairs({
			{
				14,
				0.07
			},
			{
				10,
				0.1
			},
			{
				6,
				0.14
			}
		}) do
			lg.setColor(s27[1], s27[2], s27[3], item[2] * v1)
			lg.circle("fill", unit.x, unit.y, item[1])
		end

		lg.pop()
		fn42(fn41(fn38(unit)), unit.x, unit.y, v1)
	end,
	whirl = function(unit)
		local v1 = fn43(unit)

		if v1 <= 0 then
			return
		end

		local lg = love.graphics
		local v2 = unit.phase == "caught" and 0 or fn37(unit)
		local v3 = fn35((v2 - 0.2) / 0.45)
		local v4 = math.floor(unit.x / 2 + 0.5) * 2
		local v5 = math.floor(unit.y / 2 + 0.5) * 2

		if v3 > 0 then
			lg.push("all")

			local v6, v7 = fn36(unit, 0.05)
			local v8 = v4 - v6
			local v9 = v5 - v7
			local dist = math.sqrt(v8 * v8 + v9 * v9)

			if dist > 0.5 then
				local nx, ny = v8 / dist, v9 / dist

				lg.setLineWidth(2)

				for i4 = -1, 1 do
					local v10 = v4 - nx * 13 + ny * i4 * 6
					local v11 = v5 - ny * 13 - nx * i4 * 6
					local v12 = 12 - math.abs(i4) * 5

					lg.setColor(s29[1], s29[2], s29[3], 0.6 * v3 * v1)
					lg.line(v10, v11, v10 - nx * v12, v11 - ny * v12)
				end
			end

			lg.setColor(s24[1], s24[2], s24[3], 0.38 * v3 * v1)
			lg.circle("fill", v4, v5, 11)
			lg.setColor(s25[1], s25[2], s25[3], 0.3 * v3 * v1)
			lg.circle("fill", v4, v5, 6)

			local v13 = fn38(unit)

			lg.setLineWidth(2)

			for i5 = 0, 1 do
				local v14 = v13 + i5 * math.pi

				lg.setColor(s29[1], s29[2], s29[3], 0.85 * v3 * v1)
				lg.arc("line", "open", v4, v5, 11, v14, v14 + 1.9, 8)
				lg.setColor(s27[1], s27[2], s27[3], 0.8 * v3 * v1)
				lg.arc("line", "open", v4, v5, 11, v14 + 1.9, v14 + 2.3, 3)
			end

			lg.pop()
		end

		fn42(fn41(fn38(unit)), v4, v5, v1 * (1 - 0.55 * v3))
	end
}

local function fn44(a1, a2, a3, a4)
	love.graphics.setColor(a3[1], a3[2], a3[3], a4)
	love.graphics.rectangle("fill", math.floor(a1 / 2 + 0.5) * 2 - 1, math.floor(a2 / 2 + 0.5) * 2 - 1, 2, 2)
end

function s48.crescent(unit)
	local v1 = fn43(unit)

	if v1 <= 0 then
		return
	end

	local age = unit.age or 0

	if unit.phase ~= "caught" then
		for i4 = 1, math.floor(age / 0.1) do
			local v2 = age - i4 * 0.1

			if v2 > 0.35 then
				break
			end

			local v3 = v2 < 0.08 and v2 / 0.08 or 1 - fn35((v2 - 0.08) / 0.27)
			local v4, v5 = fn36(unit, v2)
			local v6 = v5 + (i4 % 2 == 0 and 4 or -4)

			fn44(v4, v6, s29, 0.5 * v3 * v1)

			for i5, item in ipairs({
				{
					2,
					0
				},
				{
					-2,
					0
				},
				{
					0,
					2
				},
				{
					0,
					-2
				},
				{
					4,
					0
				},
				{
					-4,
					0
				},
				{
					0,
					4
				},
				{
					0,
					-4
				}
			}) do
				fn44(v4 + item[1], v6 + item[2], s26, (math.abs(item[1]) + math.abs(item[2]) > 2 and 0.45 or 0.85) * v3 * v1)
			end
		end

		local v7 = fn38(unit)
		local v8 = (unit.facing or 1) < 0 and -1 or 1
		local v9 = s22.B

		for i6 = 1, 2 do
			for i7 = 0, 7 do
				local v10 = v7 - v8 * i7 * 0.22
				local v11, v12, v13, v14, v15, v16 = fn39(v10)
				local v17 = (i6 == 1 and v13 or v15) * v9
				local v18 = (i6 == 1 and v14 or v16) * v9
				local v19 = i7 == 0 and {
					1,
					1,
					1
				} or i7 < 3 and s26 or i7 < 5 and s27 or s28
				local v20 = i7 == 0 and 0.5 or 1 - i7 / 9

				fn44(unit.x + v17, unit.y + v18, v19, v20 * v1)
			end
		end
	end

	fn42(fn41(fn38(unit)), unit.x, unit.y, v1)
end

s22.looks = s48

function s22.drawOne(boomerang, a1)
	local STYLE = s48[a1 or s22.STYLE] or s48.wood

	love.graphics.push("all")
	STYLE(boomerang)
	love.graphics.pop()
end

function s22.draw(self)
	local boomerangs = self and self._boomerangs

	if not boomerangs or not boomerangs[1] then
		return
	end

	for i4, boomerang in ipairs(boomerangs) do
		s22.drawOne(boomerang)
	end
end

item_effects.ancient_boomerang = s22

local s49 = {
	BOB = 0.12,
	RISE = 0.3,
	SINK = 4,
	SETTLE = 0.15,
	IN = 0.2,
	CAP = 0.45
}

local function fn45(a1, a2, a3)
	return {
		a1 / 255,
		a2 / 255,
		a3 / 255
	}
end

local s50 = fn45(49, 56, 41)
local s51 = fn45(110, 117, 86)
local s52 = fn45(140, 146, 112)
local s53 = fn45(166, 170, 134)

local function clamp4(val)
	return math.max(0, math.min(1, val))
end

local function fn46(a1)
	a1 = clamp4(a1)

	return a1 * a1 * (3 - 2 * a1)
end

local function fn47(a1)
	local sinA = math.sin(a1 * 12.9898) * 43758.5453

	return sinA - math.floor(sinA)
end

function s49.depth(enemy)
	local drownedHold = enemy and enemy._drownedHold

	if not drownedHold then
		return 0
	end

	local elapsed = drownedHold.t or 0
	local dur = drownedHold.dur or 1

	if dur <= elapsed then
		return 1 - fn46((elapsed - dur) / s49.RISE)
	end

	if elapsed < s49.IN then
		return 1.15 * fn46(elapsed / s49.IN)
	end

	if elapsed < s49.IN + s49.SETTLE then
		return 1.15 - 0.15 * fn46((elapsed - s49.IN) / s49.SETTLE)
	end

	return 1 + s49.BOB * math.sin((elapsed - s49.IN - s49.SETTLE) * math.pi * 4)
end

function s49.active(enemy)
	return s49.depth(enemy) > 0
end

function s49.extra(self, a1, a2)
	local SINK = s49.SINK
	local stage4PuddleOpaqueTop = tonumber(self and self._stage4PuddleOpaqueTop)
	local stage4PuddleOpaqueBottom = tonumber(self and self._stage4PuddleOpaqueBottom)

	if stage4PuddleOpaqueTop and stage4PuddleOpaqueBottom and stage4PuddleOpaqueTop < stage4PuddleOpaqueBottom then
		SINK = math.min(SINK, math.max(0, s49.CAP * (stage4PuddleOpaqueBottom - stage4PuddleOpaqueTop) / math.max(1, a2 or 1) - 3))
	end

	return SINK * (tonumber(a1) or 0)
end

local function fn48(a1, a2, a3, a4)
	love.graphics.setColor(a3[1], a3[2], a3[3], a4)
	love.graphics.rectangle("fill", math.floor(a1 / 2 + 0.5) * 2 - 1, math.floor(a2 / 2 + 0.5) * 2 - 1, 2, 2)
end

local function fn49(a1, a2, a3, a4)
	fn48(a1, a2, s51, a3)

	if not a4 then
		fn48(a1, a2 + 2, s50, a3 * 0.8)
	else
		fn48(a1, a2 - 2, s52, a3 * 0.9)
	end
end

local function fn50(a1, a2, a3, a4, a5, a6, a7)
	if a3 < 0 or a3 > 0.45 then
		return
	end

	local v1 = 1 - fn46((a3 - 0.25) / 0.2)

	for i4 = 1, a4 do
		local v2 = (i4 - (a4 + 1) / 2) / ((a4 - 1) / 2 + 0.001)
		local v3 = v2 * (a7 or 10) + (fn47(a5 + i4) - 0.5) * 4
		local v4 = (a6 or 9) * (1 - math.abs(v2) * 0.4)
		local v5 = a3 / 0.4

		fn49(a1 + v3 * v5, a2 - v4 * 4 * v5 * (1 - v5), v1, v5 < 0.5)
	end
end

function s49.drawCast(cast)
	love.graphics.push("all")

	for i4, target in ipairs(cast.targets or {}) do
		local v1 = cast.t
		local dx = target.x - cast.x
		local dy = target.y - cast.y

		for i5 = 1, 3 do
			local v2 = v1 - (i5 - 1) * 0.05 - (i4 - 1) * 0.04

			if v2 >= 0 and v2 < 0.36 then
				local v3 = v2 / 0.36
				local v4 = v3 * 2 % 1

				fn49(cast.x + dx * v3 + (i5 - 2) * 2, cast.y + dy * v3 - 28 * v4 * (1 - v4) * (v3 < 0.5 and 1 or 0.7), 1, v4 < 0.5)
			end
		end

		fn50(target.x, target.y, v1 - 0.36 - (i4 - 1) * 0.04, 6, cast.seed + i4 * 13, 9, 10)
	end

	love.graphics.pop()
end

function s49.drawHeld(enemy)
	local drownedHold = enemy and enemy._drownedHold
	local stage4PuddleOpaqueBottom = enemy and tonumber(enemy._stage4PuddleOpaqueBottom)

	if not drownedHold or not stage4PuddleOpaqueBottom then
		return
	end

	local v1 = math.min(1, s49.depth(enemy))

	if v1 <= 0.05 then
		return
	end

	local v2 = enemy._bodyColX and enemy._bodyColW and enemy._bodyColX + enemy._bodyColW * 0.5 or tonumber(enemy.x) or 0
	local bodyColW = math.max(6, math.floor((tonumber(enemy._bodyColW) or 20) * 0.45 / 2 + 0.5) * 2)
	local v3 = math.floor((tonumber(enemy.x) or 0) * 7 + (tonumber(enemy.y) or 0) * 3)

	love.graphics.push("all")

	for i4 = v2 - bodyColW, v2 + bodyColW, 2 do
		local v4 = math.floor(i4 / 2)

		fn48(i4, stage4PuddleOpaqueBottom - 1, s50, v1)
		fn48(i4, stage4PuddleOpaqueBottom - 3, fn47(v4 + v3) < 0.5 and s51 or s52, v1)

		if fn47(v4 * 3 + v3) < 0.35 then
			fn48(i4, stage4PuddleOpaqueBottom - 5, s51, v1 * 0.9)
		end
	end

	local elapsed = drownedHold.t or 0
	local dur = drownedHold.dur or 1

	for i5 = 0, math.floor(math.min(elapsed, dur) / 0.16) do
		local v5 = elapsed - i5 * 0.16

		if v5 >= 0 and v5 < 0.4 then
			local v6 = v2 + (fn47(i5 + v3) - 0.5) * bodyColW * 1.6
			local v7 = stage4PuddleOpaqueBottom - 4 - 6 * fn46(v5 / 0.4)
			local v8 = v1 * (1 - fn46((v5 - 0.28) / 0.12))

			fn48(v6, v7, s52, v8)
			fn48(v6, v7 - 2, s53, v8 * 0.7)
		end
	end

	love.graphics.pop()
end

function s49.draw(bf)
	local drownedScepter = bf and bf._drownedScepter

	if not drownedScepter then
		return
	end

	for i4, cast in ipairs(drownedScepter.casts or {}) do
		s49.drawCast(cast)
	end

	for i5, enemy in ipairs(bf.enemies or {}) do
		if enemy._drownedHold then
			s49.drawHeld(enemy)
		end
	end
end

item_effects.drowned_scepter = s49

local s54 = {
	DUR = 0.3,
	FADE = 0.6
}

local function fn51(a1, a2, a3)
	return {
		a1 / 255,
		a2 / 255,
		a3 / 255
	}
end

local s55 = fn51(255, 151, 0)
local s56 = fn51(182, 67, 54)
local s57 = fn51(250, 255, 126)

local function clamp5(val)
	return math.max(0, math.min(1, val))
end

local function fn52(a1)
	a1 = clamp5(a1)

	return a1 * a1 * (3 - 2 * a1)
end

local function fn53(a1, a2, a3, a4)
	love.graphics.setColor(a3[1], a3[2], a3[3], a4)
	love.graphics.rectangle("fill", math.floor(a1 / 2 + 0.5) * 2 - 1, math.floor(a2 / 2 + 0.5) * 2 - 1, 2, 2)
end

local function fn54(gust)
	local v1 = gust.e

	if v1 and v1._bodyColX and v1._bodyColW and v1._bodyColY and v1._bodyColH then
		return v1._bodyColX + v1._bodyColW * 0.5, v1._bodyColY + v1._bodyColH * 0.5, v1._bodyColW, v1._bodyColH
	end

	if v1 and v1.x then
		return v1.x, v1.y or gust.y, 20, 28
	end

	return gust.x, gust.y, 20, 28
end

function s54.drawGust(gust)
	local v1 = gust.t
	local v2, v3, v4, v5 = fn54(gust)
	local v6 = 1 - fn52((v1 - 0.35) / 0.25)

	love.graphics.push("all")

	for i4 = 1, 2 do
		local v7 = v1 - (i4 - 1) * 0.06

		if v7 >= 0 and v7 < 0.6 then
			local v8 = fn52(v7 / 0.35)
			local v9 = v2 - v4 * 0.5 - 8 + v8 * (v4 + 20)
			local v10 = v3 + (i4 == 1 and -4 or 6)

			for i5 = -4, 4 do
				local v11 = i5 * 0.22
				local v12 = v9 + math.cos(v11) * 10
				local v13 = v10 + math.sin(v11) * 12

				fn53(v12, v13, s57, 0.8 * v6)
				fn53(v12 - 2, v13, s55, v6)
				fn53(v12 - 4, v13, s56, 0.8 * v6)
			end
		end
	end

	for i6 = 1, 2 do
		local v14 = v1 - i6 * 0.1

		if v14 >= 0 and v14 < 0.33 then
			local v15 = v14 < 0.08 and v14 / 0.08 or 1 - fn52((v14 - 0.08) / 0.25)
			local v16 = v2 - v4 * 0.3 + i6 * 8
			local v17 = v3 + (i6 == 1 and -v5 * 0.3 or v5 * 0.2)

			fn53(v16, v17, s57, 0.5 * v15)

			for i7, item in ipairs({
				{
					2,
					0
				},
				{
					-2,
					0
				},
				{
					0,
					2
				},
				{
					0,
					-2
				}
			}) do
				fn53(v16 + item[1], v17 + item[2], s55, 0.85 * v15)
			end
		end
	end

	love.graphics.pop()
end

function s54.draw(self)
	local brimstoneGust = self and self._brimstoneGust

	if not brimstoneGust or not brimstoneGust.gusts or not brimstoneGust.gusts[1] then
		return
	end

	for i4, gust in ipairs(brimstoneGust.gusts) do
		s54.drawGust(gust)
	end
end

item_effects.brimstone_gust = s54

local s58 = {
	ANGLES = 16,
	B = 2,
	STYLE = "pixel",
	FADE = 0.25,
	GUST = 0.18,
	STYLES = {
		"pixel",
		"glow",
		"rift",
		"sheet"
	}
}

local function fn55(a1, a2, a3)
	return {
		a1 / 255,
		a2 / 255,
		a3 / 255
	}
end

local s59 = fn55(46, 28, 44)
local s60 = fn55(191, 221, 209)
local s61 = fn55(149, 173, 180)
local s62 = {
	s60[1] + (1 - s60[1]) * 0.55,
	s60[2] + (1 - s60[2]) * 0.55,
	s60[3] + (1 - s60[3]) * 0.55
}
local s63 = fn55(95, 200, 184)
local s64 = fn55(42, 127, 134)
local s65 = fn55(107, 63, 140)
local s66 = fn55(201, 184, 240)
local s67 = fn55(111, 184, 176)
local s68 = fn55(78, 127, 140)

local function clamp6(val)
	return math.max(0, math.min(1, val))
end

local function fn56(a1)
	a1 = clamp6(a1)

	return a1 * a1 * (3 - 2 * a1)
end

local function fn57(a1)
	local sinA = math.sin(a1 * 12.9898) * 43758.5453

	return sinA - math.floor(sinA)
end

local function fn58(a1, a2, a3, a4)
	if a4 <= 0 then
		return
	end

	love.graphics.setColor(a3[1], a3[2], a3[3], a4)
	love.graphics.rectangle("fill", math.floor(a1 / 2 + 0.5) * 2 - 1, math.floor(a2 / 2 + 0.5) * 2 - 1, 2, 2)
end

local function fn59(a1, a2, a3)
	local cosA = math.cos(a1)
	local sinA = math.sin(a1)
	local v1 = {}
	local v2 = math.ceil(a2) + 1

	for i4 = -v2, v2 do
		for i5 = -v2, v2 do
			local v3 = i5 * cosA + i4 * sinA
			local v4 = -i5 * sinA + i4 * cosA

			if v3 * v3 + v4 * v4 <= a2 * a2 + 0.5 and (v3 + a3)^2 + v4 * v4 > a2 * a2 then
				v1[i4 * 100 + i5] = true
			end
		end
	end

	return v1, v2
end

local function fn60(a1, a2, a3, a4, a5)
	local v1, v2 = fn59(a1, a2, a3)
	local v3 = math.floor(math.cos(a1) + 0.5)
	local v4 = math.floor(math.sin(a1) + 0.5)
	local list2 = {}

	for i4 = -v2 - 1, v2 + 1 do
		for i5 = -v2 - 1, v2 + 1 do
			if v1[i4 * 100 + i5] then
				local v5 = a4[2]

				if not v1[(i4 + v4) * 100 + i5 + v3] then
					v5 = a4[1]
				elseif not v1[(i4 - v4) * 100 + i5 - v3] then
					v5 = a4[3]
				end

				list2[#list2 + 1] = {
					i5,
					i4,
					v5
				}
			elseif a5 and (v1[i4 * 100 + i5 - 1] or v1[i4 * 100 + i5 + 1] or v1[(i4 - 1) * 100 + i5] or v1[(i4 + 1) * 100 + i5]) then
				list2[#list2 + 1] = {
					i5,
					i4,
					s59
				}
			end
		end
	end

	return list2
end

local s69 = {}

local function fn61(a1, angle, a2, a3, a4, a5)
	local ANGLES = math.floor(angle / (math.pi * 2) * s58.ANGLES + 0.5) % s58.ANGLES
	local v1 = a1 .. ANGLES

	if not s69[v1] then
		s69[v1] = fn60(ANGLES / s58.ANGLES * math.pi * 2, a2, a3, a4, a5)
	end

	return s69[v1]
end

local function fn62(a1, a2, a3, a4)
	local v1 = s58.B
	local v2 = math.floor(a2 / v1 + 0.5) * v1
	local v3 = math.floor(a3 / v1 + 0.5) * v1

	for i4, item in ipairs(a1) do
		love.graphics.setColor(item[3][1], item[3][2], item[3][3], a4)
		love.graphics.rectangle("fill", v2 + item[1] * v1 - v1 * 0.5, v3 + item[2] * v1 - v1 * 0.5, v1, v1)
	end
end

local function fn63(a1)
	if not a1.hitT then
		return 0, 1
	end

	local v1 = clamp6(a1.hitT / s58.FADE)

	return v1, 1 - fn56(v1)
end

local function fn64(a1, a2, a3)
	local elapsed = a1.t or 0

	if elapsed >= s58.GUST then
		return
	end

	local v1 = elapsed / s58.GUST
	local v2 = (v1 < 0.3 and v1 / 0.3 or 1 - fn56((v1 - 0.3) / 0.7)) * 0.9
	local dirX = a1.dirX or 1
	local dirY = a1.dirY or 0
	local v3 = -dirY
	local v4 = dirX

	for i4 = -1, 1 do
		local v5 = 8 + v1 * 6

		fn58(a1.sx + dirX * (v5 - math.abs(i4) * 2) + v3 * i4 * 4, a1.sy + dirY * (v5 - math.abs(i4) * 2) + v4 * i4 * 4, i4 == 0 and a2 or a3, v2)
	end
end

local s70 = {
	pixel = function(a1)
		local v1, v2 = fn63(a1)
		local dirX = a1.dirX or 1
		local dirY = a1.dirY or 0
		local v3 = a1.x + dirX * 6 * v1
		local v4 = a1.y + dirY * 6 * v1
		local v5 = -dirY
		local v6 = dirX

		if not a1.hitT then
			for i4, item in ipairs({
				{
					12,
					3,
					0.7
				},
				{
					19,
					-3,
					0.45
				}
			}) do
				for i5 = 0, 2 do
					fn58(v3 - dirX * (item[1] + i5 * 2) + v5 * item[2], v4 - dirY * (item[1] + i5 * 2) + v6 * item[2], s61, item[3] * (1 - i5 * 0.3))
				end
			end
		end

		fn62(fn61("A", math.atan2(dirY, dirX), 5, 2.2, {
			s62,
			s60,
			s61
		}, true), v3, v4, v2)

		if a1.hitT then
			for i6 = 1, 3 do
				local angle = math.atan2(dirY, dirX) + (i6 - 2) * 0.9 + (fn57(a1.seed + i6) - 0.5) * 0.4
				local v7 = 6 + fn56(v1) * 10

				fn58(v3 + math.cos(angle) * v7, v4 + math.sin(angle) * v7, i6 == 2 and s62 or s60, 0.9 * (1 - v1))
			end
		end

		fn64(a1, s62, s60)
	end
}

local function fn65(a1, a2, dirX, dirY, a3, a4, a5, a6)
	local lg = love.graphics
	local v1 = a1 - dirX * (a3 - 1)
	local v2 = a2 - dirY * (a3 - 1)
	local angle = math.atan2(dirY, dirX)
	local v3 = 10
	local v4 = math.rad(70)
	local v5 = {}
	local v6 = {}

	for i4 = 0, v3 do
		local v7 = -v4 + 2 * v4 * i4 / v3
		local v8 = a4 * math.cos(v7 / v4 * math.pi * 0.5)
		local cosA = math.cos(angle + v7)
		local sinA = math.sin(angle + v7)

		v5[i4] = {
			v1 + cosA * a3,
			v2 + sinA * a3
		}
		v6[i4] = {
			v1 + cosA * (a3 - v8),
			v2 + sinA * (a3 - v8)
		}
	end

	lg.setColor(a5[1], a5[2], a5[3], a6)

	for i5 = 0, v3 - 1 do
		lg.polygon("fill", v5[i5][1], v5[i5][2], v5[i5 + 1][1], v5[i5 + 1][2], v6[i5 + 1][1], v6[i5 + 1][2], v6[i5][1], v6[i5][2])
	end
end

function s70.glow(self)
	local lg = love.graphics
	local v1, v2 = fn63(self)
	local dirX = self.dirX or 1
	local dirY = self.dirY or 0
	local v3 = self.x + dirX * 5 * v1
	local v4 = self.y + dirY * 5 * v1
	local v5 = -dirY
	local v6 = dirX
	local v7 = math.sqrt((v3 - self.sx)^2 + (v4 - self.sy)^2)
	local v8 = math.min(v7, 34) * (1 - v1)

	if v8 > 1 then
		for i4 = 0, 5 do
			local v9 = i4 / 6
			local v10 = (i4 + 1) / 6
			local v11 = 5 * (1 - v9) + 1
			local v12 = 5 * (1 - v10) + 1
			local v13 = v3 - dirX * (2 + v8 * v9)
			local v14 = v4 - dirY * (2 + v8 * v9)
			local v15 = v3 - dirX * (2 + v8 * v10)
			local v16 = v4 - dirY * (2 + v8 * v10)

			lg.setColor(s63[1], s63[2], s63[3], 0.4 * (1 - v9) * v2)
			lg.polygon("fill", v13 + v5 * v11, v14 + v6 * v11, v15 + v5 * v12, v16 + v6 * v12, v15 - v5 * v12, v16 - v6 * v12, v13 - v5 * v11, v14 - v6 * v11)
		end
	end

	local v17 = 1 + 0.4 * v1

	fn65(v3, v4, dirX, dirY, 13 * v17, 7, s63, 0.18 * v2)
	fn65(v3, v4, dirX, dirY, 10 * v17, 4.5, s63, 0.85 * v2)
	fn65(v3, v4, dirX, dirY, 10 * v17, 2, s62, 0.5 * v2)
	fn65(v3 - dirX * 3, v4 - dirY * 3, dirX, dirY, 8 * v17, 1.5, s64, 0.55 * v2)

	if (self.t or 0) < s58.GUST then
		local v18 = self.t / s58.GUST

		fn65(self.sx + dirX * (8 + 6 * v18), self.sy + dirY * (8 + 6 * v18), dirX, dirY, 7, 2.5, s63, 0.6 * (1 - fn56(v18)))
	end
end

function s70.rift(self)
	local v1, v2 = fn63(self)
	local dirX = self.dirX or 1
	local dirY = self.dirY or 0
	local v3 = -dirY
	local v4 = dirX
	local v5 = self.x
	local v6 = self.y
	local v7 = 9 * (1 - fn56(v1))

	if not self.hitT then
		for i4 = 1, 3 do
			local v8 = 5 + i4 * 5

			fn58(v5 - dirX * v8, v6 - dirY * v8, s59, 0.4 * (1 - i4 / 4))
			fn58(v5 - dirX * v8 + v3 * 2, v6 - dirY * v8 + v4 * 2, s65, 0.3 * (1 - i4 / 4))
		end
	end

	if v7 > 0.5 then
		for i5 = -v7, v7, 2 do
			local v9 = 3 * (1 - (i5 / 9)^2)
			local v10 = math.floor(i5 / 2 + 0.5) % 2 == 0 and 0.8 or -0.8
			local v11 = v5 + v3 * i5 + dirX * (v9 + v10)
			local v12 = v6 + v4 * i5 + dirY * (v9 + v10)

			fn58(v11 - dirX * 2, v12 - dirY * 2, s65, 0.55 * v2)
			fn58(v11 + dirX * 2, v12 + dirY * 2, s65, 0.35 * v2)
			fn58(v11, v12, s59, 0.95 * v2)
		end
	end

	for i6 = 1, 4 do
		local v13 = ((self.t or 0) * 2.2 + fn57(self.seed + i6 * 3)) % 1
		local sinA = math.sin(v13 * math.pi) * (self.hitT and 1 - v1 or 1)
		local v14 = (fn57(self.seed + i6 * 7) - 0.5) * 20
		local v15 = 3 + v13 * 10 + (self.hitT and v1 * 6 or 0)

		fn58(v5 + v3 * v14 - dirX * v15, v6 + v4 * v14 - dirY * v15, i6 % 2 == 0 and s66 or s60, 0.8 * sinA)
	end

	if (self.t or 0) < s58.GUST then
		local v16 = self.t / s58.GUST
		local v17 = (v16 < 0.3 and v16 / 0.3 or 1 - fn56((v16 - 0.3) / 0.7)) * 0.85

		for i7 = -2, 2 do
			fn58(self.sx + dirX * 10 + v3 * i7 * 2, self.sy + dirY * 10 + v4 * i7 * 2, s59, v17)
		end
	end
end

local s71 = {
	{
		5,
		2.2
	},
	{
		5,
		2.8
	},
	{
		4.5,
		1.8
	}
}

function s70.sheet(self)
	local v1, v2 = fn63(self)
	local dirX = self.dirX or 1
	local dirY = self.dirY or 0
	local v3 = -dirY
	local v4 = dirX
	local angle = math.atan2(dirY, dirX)
	local v5 = math.floor((self.t or 0) * 12) % 3 + 1
	local v6 = self.x
	local v7 = self.y

	if not self.hitT then
		local v8 = s71[v5]

		fn62(fn61("Db" .. v5, angle, v8[1] - 1.5, v8[2], {
			s67,
			s68,
			s68
		}, false), v6 - dirX * 10, v7 - dirY * 10, 0.75)
		fn62(fn61("Df" .. v5, angle, v8[1], v8[2], {
			s62,
			s67,
			s68
		}, false), v6, v7, 1)

		local v9 = {
			{
				-8,
				7
			},
			{
				-12,
				9
			},
			{
				-16,
				8
			}
		}

		for i4, item in ipairs(v9) do
			if i4 <= v5 + 1 then
				fn58(v6 + dirX * item[1] + v3 * item[2], v7 + dirY * item[1] + v4 * item[2], s62, 0.7)
				fn58(v6 + dirX * (item[1] - 2) - v3 * item[2], v7 + dirY * (item[1] - 2) - v4 * item[2], s67, 0.7)
			end
		end
	else
		local v10 = math.min(3, math.floor(v1 * 3) + 1)

		for i5 = 1, 5 do
			local v11 = angle + (i5 - 3) * 0.7
			local v12 = 4 + v10 * 5
			local v13 = i5 % 2 == 0 and s62 or s67

			fn58(v6 + math.cos(v11) * v12, v7 + math.sin(v11) * v12, v13, v2)

			if v10 < 3 then
				fn58(v6 + math.cos(v11) * (v12 - 3), v7 + math.sin(v11) * (v12 - 3), s68, v2 * 0.8)
			end
		end
	end

	if (self.t or 0) < s58.GUST then
		local GUST = math.min(2, math.floor(self.t / s58.GUST * 3))

		for i6 = -1, 1 do
			fn58(self.sx + dirX * (8 + GUST * 4) + v3 * i6 * 4, self.sy + dirY * (8 + GUST * 4) + v4 * i6 * 4, i6 == 0 and s62 or s67, 0.85)
		end
	end
end

s58.looks = s70

function s58.drawOne(slashe, a1)
	local STYLE = s70[a1 or s58.STYLE] or s70.pixel

	love.graphics.push("all")
	STYLE(slashe)
	love.graphics.pop()
end

function s58.draw(self)
	local galeSword = self and self._galeSword

	if not galeSword or not galeSword.slashes or not galeSword.slashes[1] then
		return
	end

	for i4, slashe in ipairs(galeSword.slashes) do
		s58.drawOne(slashe)
	end
end

item_effects.gale_sword = s58

local s72 = {
	WARN = 1,
	LAND = 0.4
}

local function clamp7(val)
	return math.max(0, math.min(1, val))
end

local function fn66(a1)
	a1 = clamp7(a1)

	return a1 * a1 * (3 - 2 * a1)
end

local function fn67(bf, ally)
	if bf and bf.getUnitAssetForAlly then
		local shadowStepPose = require("src.game.unit_abilities").shadow_step.pose(bf, ally)

		if shadowStepPose and shadowStepPose.footX then
			return shadowStepPose.footX, shadowStepPose.footY, shadowStepPose
		end
	end

	local allySize32 = tonumber(bf and bf.ui and bf.ui.battle and bf.ui.battle.allySize32) or 64
	local v1 = tonumber(ally.x) or 0
	local v2 = (tonumber(ally.y) or 0) + allySize32 * 0.5

	if bf and bf.entityMarshFootPoint then
		v1, v2 = bf:entityMarshFootPoint(ally)
	end

	return v1, v2, {
		w = ally._bodyColW or 24
	}
end

local function fn68(a1, a2, a3, a4)
	if a4 <= 0.02 then
		return
	end

	local ShadowStep = require("src.ui.effects").shadow_step
	local v1, v2 = ShadowStep.poolSize(a3, 2)

	love.graphics.push("all")
	ShadowStep.pool(love.graphics, a1, a2 - 2, 2, v1, v2, a4)
	love.graphics.pop()
end

local function fn69(ally, shadowWing, fx)
	local marshDriveAir = ally._marshDriveAir

	if marshDriveAir and marshDriveAir.shadowWing then
		return clamp7((tonumber(marshDriveAir.t) or 0) / math.max(0.01, tonumber(marshDriveAir.dur) or 1))
	end

	local looksSink = require("src.game.combat").shadow_wing.LOOKS.sink
	local total = 0

	for i4 = 1, (shadowWing.seg or 1) - 1 do
		total = total + looksSink[i4].dur
	end

	return clamp7(((shadowWing.t or 0) - total) / fx.dur)
end

function s72.drawOne(bf, ally)
	local shadowWing = ally and ally._shadowWing

	if not shadowWing then
		return
	end

	local v1, v2, v3 = fn67(bf, ally)

	if shadowWing.phase == "warn" then
		return fn68(v1, v2, v3, fn66(shadowWing.t / 0.6))
	end

	if shadowWing.phase == "land" then
		return fn68(v1, v2, v3, 1 - fn66(shadowWing.t / 0.35))
	end

	local v4 = v1 - ((ally.x or 0) - (shadowWing.fromX or ally.x or 0))
	local v5 = v2 - ((ally.y or 0) - (shadowWing.fromY or ally.y or 0))
	local v6 = v1 + ((shadowWing.toX or ally.x or 0) - (ally.x or 0))
	local v7 = v2 + ((shadowWing.toY or ally.y or 0) - (ally.y or 0))
	local looksSink = require("src.game.combat").shadow_wing.LOOKS.sink
	local seg = looksSink[shadowWing.seg or 1] or looksSink[1]

	if seg.sink == "down" then
		fn68(v4, v5, v3, 1)
	elseif seg.sink == "up" then
		fn68(v6, v7, v3, 1)
	else
		local v8 = fn69(ally, shadowWing, seg)

		fn68(v4, v5, v3, 1 - fn66(v8 / 0.4))
		fn68(v6, v7, v3, fn66((v8 - 0.6) / 0.4))
	end
end

function s72.draw(bf)
	if not bf or not bf._shadowWing then
		return
	end

	for i4, ally in ipairs(bf.allies or {}) do
		if ally._shadowWing and ally.alive then
			s72.drawOne(bf, ally)
		end
	end
end

item_effects.shadow_wing = s72

local s73 = {
	LINGER = 1.2,
	LOOK = "leg",
	FAR = 6,
	FADE = 0.5,
	LOOKS = {
		leg = {
			side = "back",
			far = true,
			front = "columns"
		},
		leg_front = {
			side = "front",
			far = true,
			front = "hump"
		},
		saddle = {
			front = "columns",
			cut = 1
		},
		legs = {
			front = "columns"
		},
		legs_hump = {
			front = "hump"
		},
		thighs = {
			front = "columns",
			cut = 3
		}
	}
}

local function fn70()
	return s73.LOOKS[s73.LOOK] or s73.LOOKS.leg
end

s73.look = fn70

local s74
local s75
local s76
local abs = math.abs
local floor = math.floor
local max = math.max
local min = math.min

local function fn71()
	return require("src.game.combat").wasteland_camel
end

local function fn72()
	if not s74 then
		local v1 = fn71()

		s74 = love.graphics.newImage(v1.sheetData() or v1.SHEET)

		s74:setFilter("nearest", "nearest")

		s75 = {}

		for k2, v in pairs(v1.ANIMS) do
			s75[k2] = {}

			for i4 = 1, v.frames do
				s75[k2][i4] = love.graphics.newQuad((i4 - 1) * v1.FRAME, (v.row - 1) * v1.FRAME, v1.FRAME, v1.FRAME, s74:getDimensions())
			end
		end

		s76 = {
			image = s74,
			quads = s75,
			frameW = v1.FRAME,
			frameH = v1.FRAME
		}
	end

	return s74, s75
end

s73.sheet = fn72

local function fn73(a1, gy, scale, a2, a3)
	if a2 < 0 then
		return floor(a1 + a3.seatX * scale), floor(gy - a3.ground * scale), -scale
	end

	return floor(a1 - a3.seatX * scale), floor(gy - a3.ground * scale), scale
end

s73.corner = fn73

local function fn74(a1, a2, a3, a4, gy, scale, a5, a6, bf)
	local v1, v2 = fn72()
	local v3 = v2[a2] and v2[a2][a3] or v2.idle[1]
	local v4 = fn71().frameGeometry("idle", 1)
	local v5, v6, v7 = fn73(a4, gy, scale, a5, v4)
	local lg = love.graphics
	local prevR, prevG, prevB, prevA = lg.getColor()

	lg.setColor(1, 1, 1, a6 or 1)
	lg.draw(v1, v3, v5, v6, 0, v7, scale)

	if a1 and (a1.hitT or 0) > 0 and _G.__slotDrawHitFlashSprite then
		local v8 = min(1, a1.hitT / 0.18) * (bf and bf.ui and bf.ui.battle and bf.ui.battle.hitFlashMaxAlpha or 0.6)

		_G.__slotDrawHitFlashSprite(a1, v1, v3, v8, v5, v6, 0, v7, scale)
	end

	lg.setColor(prevR, prevG, prevB, prevA)

	return v5, v6, v7
end

s73.drawFrame = fn74

local s77 = {
	0.93,
	0.9,
	0.95,
	1
}

local function fn75(bf, a1, a2, a3, gy, scale, a4)
	if not bf or bf.mode == "battle" or bf.gameOver or not bf.ui or not bf.ui.tooltip or not bf.ui.tooltip.drawOutlineSprite then
		return
	end

	local camelHover = bf._camelHover and s77 or nil

	for i4, rosterUnit in ipairs(bf.rosterUnits or {}) do
		if rosterUnit._held and not rosterUnit._camelCarry and fn71().over(bf, rosterUnit) then
			camelHover = {
				1,
				1,
				1,
				1
			}

			break
		end
	end

	if not camelHover then
		return
	end

	fn72()

	local v1, v2, v3 = fn73(a3, gy, scale, a4, fn71().frameGeometry("idle", 1))

	bf.ui.tooltip:drawOutlineSprite(s76, a1, a2, v1, v2, v3, scale, camelHover)
end

local s78
local s79

local function fn76(bf, a1, a2, a3, a4, a5)
	local v1 = rawget(_G, "__slotDrawFerretCourierUnitShadow")

	if not v1 then
		return
	end

	local v2 = fn72()
	local v3 = fn71()
	local v4 = v3.frameGeometry("idle", 1)

	if not s78 then
		s78 = {
			image = v2,
			frameW = v3.FRAME,
			frameH = v3.FRAME,
			bounds = {
				idle = {
					{
						x = v4.left,
						y = v4.top,
						w = v4.right - v4.left + 1,
						h = v4.ground - v4.top
					}
				}
			}
		}
		s79 = v4.seatX

		local v5 = v3.sheetData()

		if v5 then
			local v6
			local v7

			for i4 = v4.ground - 5, v4.ground - 1 do
				for i5 = 0, v3.FRAME - 1 do
					local pxR, pxG, pxB, pxA = v5:getPixel(i5, i4)

					if pxA > 0.05 then
						v6, v7 = math.min(v6 or i5, i5), math.max(v7 or i5, i5)
					end
				end
			end

			if v6 then
				s79 = (v6 + v7 + 1) * 0.5
			end
		end
	end

	local v8 = (s79 - v4.seatX) * a3 * a4

	v1(s78, a3, floor(a1) + v8, floor(a2) + a3, a5 or 1, bf and bf.ui and bf.ui.battle and bf.ui.battle.shadow)
end

local function fn77(unit)
	if not unit then
		return nil
	end

	local v1 = fn71()

	if unit._camel then
		if not v1.riding(unit) then
			return nil
		end

		local camel = unit._camel

		return camel.bf, camel, v1.frameOf(camel)
	end

	local bf = v1.bf

	if not unit._camelSeated or not bf or bf.mode == "battle" or not v1.item(bf) then
		return nil
	end

	if unit._held and not unit._camelCarry then
		return nil
	end

	return bf, nil, v1.frameOf({
		anim = "idle",
		t = bf._camelPrepT or 0
	})
end

s73.mount = fn77

function s73.begin(unit, a1, a2)
	local v1, v2, v3, v4 = fn77(unit)

	if not v1 then
		return false
	end

	local v5 = fn71()

	a1 = a1 or v5.drawSize(v1)

	local v6 = v5.pose(v1, unit, v3, v4, a1)
	local scale = v6.scale
	local lg = love.graphics
	local lift = unit._held and unit.lift and floor((unit.lift.offset or 0) + 0.5) or 0
	local v7 = 0

	if v1.mode == "battle" and rawget(_G, "__slotBattleSpriteAirLift") then
		local watchtowerSeatLift = unit._watchtowerSeatLift

		unit._watchtowerSeatLift = nil
		v7 = _G.__slotBattleSpriteAirLift(unit, a1) or 0
		unit._watchtowerSeatLift = watchtowerSeatLift
	end

	local v8 = 0
	local v9 = max(0, min(1, tonumber(a2) or 0))

	if v9 > 0.0001 then
		v8 = max(1, floor(scale * 3 * v9 * v9 * (3 - 2 * v9) + 0.5))
	end

	local v10 = v6.y - lift
	local scissorX, scissorY, scissorW, scissorH = lg.getScissor()
	local px, py = lg.transformPoint(0, v10 - v7)

	lg.push()
	lg.translate(0, v8 - v7)

	if v8 > 0 then
		lg.intersectScissor(-100000, -100000, 200000, max(0, floor(py + 0.5) + 100000))
	end

	local v11 = 0
	local fx = unit._shadowStep and unit._shadowStep.fx

	if fx and not fx.finished then
		local shadowStepDepth = require("src.ui.effects").shadow_step.depth(fx)

		v11 = max(0, tonumber(shadowStepDepth) or 0)
	end

	local unit2 = {
		ox = scissorX,
		oy = scissorY,
		ow = scissorW,
		oh = scissorH,
		p = v6,
		gy = v10,
		step = v11,
		st = v2,
		bf = v1,
		anim = v3,
		frame = v4,
		groundScreen = v8 > 0 and py or nil
	}

	if v1.mode == "battle" and unit.anim and unit.anim.name == "walk" then
		local getUnitAssetForAlly = v1.getUnitAssetForAlly and v1:getUnitAssetForAlly(unit)
		local idle = getUnitAssetForAlly and getUnitAssetForAlly.animations and getUnitAssetForAlly.animations.idle
		local frames = idle and idle.frames or 1

		unit2.riderAnim = unit.anim
		unit.anim = {
			name = "idle",
			t = 0,
			frame = floor((v2 and v2.t or 0) / (idle and idle.speed or 0.15)) % frames + 1
		}
	end

	local v12 = fn71().bobLift(v1, unit, v6.riderScale)

	if v12 ~= 0 then
		unit2.bob, unit2.seat = true, unit._watchtowerSeatLift
		unit._watchtowerSeatLift = (unit._watchtowerSeatLift or 0) + v12
	end

	s73.layout(unit2, unit)
	s73.camel(unit2, "whole")

	local v13 = fn70()

	if v13.cut then
		local v14 = v10 - (v6.geo.ground - v6.geo.seatRow - v13.cut) * scale
		local px2, py2 = lg.transformPoint(0, v14)

		lg.intersectScissor(-100000, -100000, 200000, max(0, floor(py2 + 0.5) + 100000))
	end

	unit._camelDraw = unit2

	return true
end

function s73.layout(unit, unit2)
	local v1 = unit.p
	local scale = unit.p.scale
	local v2 = fn70()
	local v3 = fn73(v1.x, unit.gy, scale, v1.facing, v1.rest)
	local v4 = unit.gy - (v1.geo.ground - v1.geo.seatRow) * scale
	local frontL = v1.rest.frontL
	local v5 = fn71().FRAME - 1
	local v6 = v3 + (v1.facing < 0 and -(v5 + 1) or frontL) * scale
	local v7 = v3 + (v1.facing < 0 and -frontL or v5 + 1) * scale

	unit.seatY = v4
	unit.front = {
		y1 = -100000,
		x1 = min(v6, v7),
		x2 = max(v6, v7),
		y2 = v2.front == "hump" and v4 or 100000
	}

	local v8 = v3 + (v1.facing < 0 and -(frontL + 1) or frontL) * scale

	unit.edge = v2.front == "hump" and {
		x1 = min(v8, v8 + scale),
		x2 = max(v8, v8 + scale),
		y1 = v4,
		y2 = v4 + 2 * scale
	} or nil
	unit.back, unit.fore, unit.near = nil

	if not v2.far then
		return
	end

	local v9 = unit.gy + scale
	local v10 = max(v4, unit.gy - v1.lift - v1.leg * v1.riderScale)
	local v11 = v1.x
	local bf = unit.bf
	local getUnitAssetForAlly = bf.getUnitAssetForAlly and bf:getUnitAssetForAlly(unit2)
	local v12 = 0
	local v13 = 0
	local v14 = 0

	if getUnitAssetForAlly then
		local v15

		v12, v15, v14 = fn71().riderFrame(bf, unit2, getUnitAssetForAlly)
	end

	local v16 = getUnitAssetForAlly and require("src.ui.widgets").sprite_anchor.idleFootX(getUnitAssetForAlly)
	local v17 = v11
	local v18 = v11
	local v19 = v14 ~= 0 and fn71().riderLegs(getUnitAssetForAlly, v16)

	if v19 and v14 ~= 0 then
		local v20 = (v11 - v12) / v14

		if v2.side ~= "front" then
			local v21

			for i4 = math.ceil(v20) - 1, max(0, floor(v20 - s73.FAR)), -1 do
				if v19.cols[i4] then
					v21 = i4
				end
			end

			if v21 then
				v18 = v12 + v21 * v14
			end
		else
			local v22

			for i5 = math.ceil(v20), floor(v20 + s73.FAR) do
				if v19.cols[i5] then
					v22 = i5
				end
			end

			if v22 then
				v18 = v12 + (v22 + 1) * v14
			end
		end
	end

	local v23 = min(v17, v18)
	local v24 = max(v17, v18)

	unit.hipY = v10
	unit.near = {
		x1 = v23,
		x2 = v24,
		y1 = v10,
		y2 = v9
	}
	unit.back = {
		x1 = -100000,
		x2 = v23,
		y1 = v10,
		y2 = v9
	}
	unit.fore = {
		x2 = 100000,
		x1 = v24,
		y1 = v10,
		y2 = v9
	}
end

function s73.camel(unit, a1)
	local lg = love.graphics
	local v1 = unit.p
	local scale = unit.p.scale
	local v2 = v1.x
	local gy = unit.gy
	local v3 = a1 ~= "whole" and unit[a1]

	if a1 ~= "whole" and not v3 then
		return
	end

	local scissorX, scissorY, scissorW, scissorH = lg.getScissor()

	lg.push()

	if unit.step > 0 then
		local px, py = lg.transformPoint(0, gy)

		lg.translate(0, unit.step)
		lg.intersectScissor(-100000, -100000, 200000, max(0, floor(py + 0.5) + 100000))
	end

	if v3 then
		local px2, py2 = lg.transformPoint(v3.x1, v3.y1)
		local px3, py3 = lg.transformPoint(v3.x2, v3.y2)
		local v4, v5, v6, v7 = floor(min(px2, px3) + 0.5), floor(min(py2, py3) + 0.5), floor(max(px2, px3) + 0.5), floor(max(py2, py3) + 0.5)

		lg.intersectScissor(v4, v5, max(0, v6 - v4), max(0, v7 - v5))
	end

	fn74(unit.st, unit.anim, unit.frame, v2, gy, scale, v1.facing, 1, unit.bf)

	if a1 == "whole" then
		fn75(unit.bf, unit.anim, unit.frame, v2, gy, scale, v1.facing)
	end

	lg.pop()

	if scissorX then
		lg.setScissor(scissorX, scissorY, scissorW, scissorH)
	else
		lg.setScissor()
	end
end

function s73.finish(unit)
	local camelDraw = unit and unit._camelDraw

	if not camelDraw then
		return false
	end

	unit._camelDraw = nil

	if camelDraw.riderAnim then
		unit.anim = camelDraw.riderAnim
	end

	if camelDraw.bob then
		unit._watchtowerSeatLift = camelDraw.seat
	end

	local lg = love.graphics

	if camelDraw.ox then
		lg.setScissor(camelDraw.ox, camelDraw.oy, camelDraw.ow, camelDraw.oh)
	else
		lg.setScissor()
	end

	if camelDraw.groundScreen then
		lg.intersectScissor(-100000, -100000, 200000, max(0, floor(camelDraw.groundScreen + 0.5) + 100000))
	end

	s73.camel(camelDraw, "back")
	s73.camel(camelDraw, "fore")
	s73.camel(camelDraw, "front")
	s73.camel(camelDraw, "edge")
	lg.pop()

	if not camelDraw.ox then
		lg.setScissor()
	else
		lg.setScissor(camelDraw.ox, camelDraw.oy, camelDraw.ow, camelDraw.oh)
	end

	return true
end

function s73.shadow(a1, unit)
	local bf, v1, v2, v3 = fn77(unit)

	if not bf then
		return false
	end

	local v4 = fn71().pose(bf, unit, v2, v3)
	local lift = unit._held and unit.lift and floor((unit.lift.offset or 0) + 0.5) or 0

	fn76(bf, v4.x, v4.y, v4.scale, v4.facing, lift > 0 and 0.7 or 1)

	return true
end

function s73.standing(bf, a1)
	local v1 = fn71()

	if not bf or not v1.item(bf) then
		return nil
	end

	local v2 = max(1, floor(v1.drawSize(bf) / 32 + 0.5))

	if bf.mode == "battle" then
		local wastelandCamel = bf._wastelandCamel

		if not wastelandCamel or not wastelandCamel.empty and not wastelandCamel.down or not wastelandCamel.x then
			return nil
		end

		local alpha = 1

		if wastelandCamel.down then
			local v3 = (wastelandCamel.downT or 0) - v1.ANIMS.death.frames * v1.ANIMS.death.speed - s73.LINGER

			if v3 >= s73.FADE then
				return nil
			end

			if v3 > 0 then
				alpha = 1 - v3 / s73.FADE
			end
		end

		local v4, v5 = v1.frameOf(wastelandCamel)

		return {
			gx = wastelandCamel.x,
			gy = wastelandCamel.y,
			cs = v2,
			facing = wastelandCamel.facing or 1,
			anim = v4,
			frame = v5,
			alpha = alpha,
			st = wastelandCamel
		}
	end

	local v6 = v1.rider(bf)

	if v6 and (not v6._held or not not v6._camelCarry) then
		return nil
	end

	local v7 = v1.proxy(bf, a1)

	if not v7 then
		return nil
	end

	local v8, v9 = v1.groundOfProxy(bf, v7)
	local v10, v11 = v1.frameOf({
		anim = "idle",
		t = bf._camelPrepT or 0
	})

	return {
		alpha = 1,
		facing = 1,
		gx = v8,
		gy = v9,
		cs = v2,
		anim = v10,
		frame = v11,
		held = v7._held
	}
end

local function fn78(bf, unit)
	fn76(bf, unit.gx, unit.gy, unit.cs, unit.facing, unit.alpha)
	fn74(unit.st, unit.anim, unit.frame, unit.gx, unit.gy, unit.cs, unit.facing, unit.alpha, bf)
	fn75(bf, unit.anim, unit.frame, unit.gx, unit.gy, unit.cs, unit.facing)
end

function s73.rosterStep(bf, a1, a2)
	if not bf or bf._camelRosterDrawn then
		return
	end

	local unit = s73.standing(bf, a2)

	if not unit or unit.held and a1 ~= nil then
		return
	end

	local v1 = fn71().proxy(bf, a2)

	if a1 == nil or a1.ru and a1.ru._held or (tonumber(a1.y) or 0) > (v1 and v1.y or 0) then
		bf._camelRosterDrawn = true

		fn78(bf, unit)
	end
end

function s73.rosterEnd(bf, a1, a2)
	if not a2 then
		s73.rosterStep(bf, nil, a1)
	end

	if bf then
		bf._camelRosterDrawn = nil
	end
end

local function fn79(a1)
	fn78(a1.bf, a1.s)
end

function s73.appendDepthEntries(self, a1, a2, fn)
	local v1 = self and self.mode == "battle" and s73.standing(self)

	if not v1 then
		return a2
	end

	local camelPart = self._camelPart

	if not camelPart then
		camelPart = {
			drawDepthPart = fn79
		}
		self._camelPart = camelPart
	end

	camelPart.bf, camelPart.s, camelPart.x = self, v1, v1.gx
	camelPart.depthY, camelPart.opaqueDepthY = v1.gy - 16 * v1.cs, v1.gy
	a2 = a2 + 1

	fn(self, a1, a2, camelPart.depthY, "vfx", camelPart)

	return a2
end

function s73.onSheet(a1, gy, scale, a2, a3, a4, a5, a6)
	local v1 = fn71()
	local v2 = v1.sheetData()

	if not v2 then
		return false
	end

	local v3, v4 = fn73(a1, gy, scale, a2, v1.frameGeometry("idle", 1))
	local v5 = a2 < 0 and floor((v3 - a5) / scale) or floor((a5 - v3) / scale)
	local v6 = floor((a6 - v4) / scale)

	if v5 < 0 or v6 < 0 or v5 >= v1.FRAME or v6 >= v1.FRAME then
		return false
	end

	local ANIMS = v1.ANIMS[a3]
	local pxR, pxG, pxB, pxA = v2:getPixel((a4 - 1) * v1.FRAME + v5, (ANIMS.row - 1) * v1.FRAME + v6)

	return pxA > 0.05
end

function s73.pick(bf, a1, a2, a3)
	local v1 = fn71()

	if not bf or bf.mode == "battle" or not v1.item(bf) then
		return nil
	end

	local unit = v1.rider(bf)
	local v2
	local v3
	local v4
	local scale
	local v5
	local v6

	if not unit or not not unit._held then
		local v7 = v1.proxy(bf, a3)

		if not v7 or v7._held then
			return nil
		end

		v2, v3 = v1.groundOfProxy(bf, v7)
		v4, scale = 1, max(1, floor(v1.drawSize(bf) / 32 + 0.5))
		v5, v6 = v1.frameOf({
			anim = "idle",
			t = bf._camelPrepT or 0
		})
		unit = nil
	else
		v5, v6 = v1.frameOf({
			anim = "idle",
			t = bf._camelPrepT or 0
		})

		local v8 = v1.pose(bf, unit, v5, v6)

		v2, v3, v4, scale = v8.x, v8.y, v8.facing, v8.scale
	end

	if not s73.onSheet(v2, v3, scale, v4, v5, v6, a1, a2) then
		return nil
	end

	if unit then
		local v9 = v1.frameGeometry(v5, v6)
		local v10 = fn70()
		local v11 = v10.cut and v3 - (v9.ground - v9.seatRow - v10.cut) * scale or math.huge
		local unit2 = {
			p = v1.pose(bf, unit, v5, v6),
			gy = v3,
			bf = bf
		}

		s73.layout(unit2, unit)

		local function fn85(a4)
			return a4 and a1 >= a4.x1 and a1 < a4.x2 and a2 >= a4.y1 and a2 < a4.y2
		end

		if fn85(unit2.front) or fn85(unit2.edge) or fn85(unit2.back) or fn85(unit2.fore) then
			return unit
		end

		local getUnitAssetForAlly = bf.getUnitAssetForAlly and bf:getUnitAssetForAlly(unit)

		if a2 < v11 and getUnitAssetForAlly and getUnitAssetForAlly.imageData and getUnitAssetForAlly.quads and getUnitAssetForAlly.quads.idle then
			local v12, v13, v14, v15 = v1.riderFrame(bf, unit, getUnitAssetForAlly)
			local v16 = v13 - (unit._watchtowerSeatLift or 0)

			if v14 ~= 0 and v15 ~= 0 then
				local qx, qy, qw, qh = getUnitAssetForAlly.quads.idle[1]:getViewport()
				local v17 = floor((a1 - v12) / v14)
				local v18 = floor((a2 - v16) / v15)

				if v17 >= 0 and v18 >= 0 and v17 < qw and v18 < qh then
					local pxR, pxG, pxB, pxA = getUnitAssetForAlly.imageData:getPixel(qx + v17, qy + v18)

					if pxA > 0.05 then
						return nil
					end
				end
			end
		end

		return unit
	end

	return "proxy"
end

function s73.hit(bf, a1, a2, a3)
	local v1 = fn71()
	local v2

	if bf.mode == "battle" then
		local wastelandCamel = bf._wastelandCamel
		local owner = wastelandCamel and wastelandCamel.owner

		if not owner or owner._camel ~= wastelandCamel or not v1.riding(owner) then
			return nil
		end

		local v3, v4 = v1.frameOf(wastelandCamel)
		local v5 = v1.pose(bf, owner, v3, v4)

		if not s73.onSheet(v5.x, v5.y, v5.scale, v5.facing, v3, v4, a1, a2) then
			return nil
		end

		v2 = owner
	else
		v2 = s73.pick(bf, a1, a2, a3)

		if not v2 then
			return nil
		end
	end

	local candidate = bf.ui and bf.ui.tooltip and bf.ui.tooltip.candidate
	local ref = candidate and candidate.ref

	if ref and ref ~= v2 and not ref._camelSeated then
		local v6 = v2 == "proxy" and v1.proxy(bf, a3).y or v2.y

		if (tonumber(ref.y) or 0) > (tonumber(v6) or 0) then
			return nil
		end
	end

	return v2
end

function s73.hover(self, bf)
	local v1 = fn71()
	local camelHover = bf and bf._camelHover
	local v2 = false
	local v3 = false
	local v4
	local ui = self.ui

	if bf and v1.item(bf) and self.mouseX and not bf.gameOver and not bf.classSelect and (not bf.imprintModal or not bf.imprintModal.active) and (not bf.victoryPending or not bf.victoryPending.active) and (not ui or not ui._shopMode and not ui._stoneMode and (not ui.pauseOverlayState or not ui.pauseOverlayState.active)) then
		if bf.mode ~= "battle" then
			local v5 = v1.rider(bf)

			v3 = bf._camelProxy and bf._camelProxy._held or v5 and v5._camelCarry or false
		end

		if not v3 and not self._heldRef then
			v4 = s73.hit(bf, self.mouseX, self.mouseY, bf.area)
		end
	end

	local v6 = v3 or v4 ~= nil and bf.mode ~= "battle"

	if v4 == "proxy" then
		self.candidate = nil
	elseif v4 then
		local sym = v4.sym

		for i4, rosterUnit in ipairs(bf.mode ~= "battle" and bf.rosterUnits or {}) do
			sym = rosterUnit == v4 and bf.rosterSymbols and bf.rosterSymbols[i4] or sym
		end

		self.candidate = {
			ref = v4,
			kind = bf.mode == "battle" and "ally" or "roster",
			sym = sym,
			x = v4.x,
			y = require("src.game.combat").wooden_watchtower.visualY(v4)
		}
	end

	if bf then
		bf._camelHover = v6 or nil
	end

	if v4 == "proxy" and not camelHover then
		local gController = rawget(_G, "Controller")
		local unitHover = bf.assets and bf.assets.audio and bf.assets.audio.unitHover

		if unitHover and (not gController or not gController.muteHover or not gController.muteHover()) then
			local sfxVolume = ui and ui.menuSettings and ui.menuSettings.sfxVolume or 1
			local unitHover2 = bf.assets.audioBaseGain and bf.assets.audioBaseGain.unitHover or 1

			if unitHover.setVolume then
				unitHover:setVolume(sfxVolume * unitHover2)
			end

			if unitHover.isPlaying and unitHover:isPlaying() then
				unitHover:stop()
			end

			unitHover:play()
		end
	end
end

function s73.grab(bf, a1, a2, a3, a4)
	local v1 = s73.hit(bf, a2, a3, a4)

	if not v1 then
		return false
	end

	local v2 = v1 == "proxy" and fn71().proxy(bf, a4) or v1

	if not v2 then
		return false
	end

	if v1 ~= "proxy" then
		v2._camelCarry = true
	end

	a1.active, a1.ref, a1.camel = true, v2, true
	a1.fromX, a1.fromY = v2.x, v2.y
	a1.ox, a1.oy = a2 - (v2.x or a2), a3 - (v2.y or a3)

	if bf.beginRosterLift then
		bf:beginRosterLift(v2)
	end

	if bf.setRosterHeld then
		bf:setRosterHeld(v2, true)
	end

	return true
end

function s73.drop(a1, a2)
	if a2 and a2.ref then
		a2.ref._camelCarry = nil
	end

	if a2 then
		a2.camel = nil
	end
end

function s73.padTarget(self, a1, rng)
	local v1 = fn71()

	if not self or self.mode == "battle" or not v1.item(self) then
		return
	end

	local v2 = v1.rider(self)
	local v3
	local v4
	local v5

	if not v2 then
		local v6 = v1.proxy(self, a1)

		if not v6 or v6._held then
			return
		end

		v3, v4 = v1.groundOfProxy(self, v6)
		v5 = max(1, floor(v1.drawSize(self) / 32 + 0.5))
	else
		local v7 = v1.pose(self, v2, "idle", 1)

		v3, v4, v5 = v7.x, v7.y, v7.scale
	end

	local v8 = v1.frameGeometry("idle", 1)
	local v9 = v3 - v8.seatX * v5

	rng({
		group = "unit",
		id = "camel",
		x = v9 + v8.left * v5,
		y = v4 - (v8.ground - v8.seatRow) * v5,
		w = (v8.right - v8.left + 1) * v5,
		h = (v8.ground - v8.seatRow) * v5,
		fx = v3 + 4 * v5,
		fy = v4 - 4 * v5
	})
end

item_effects.wasteland_camel = s73

local M = {
	CUBE_ROUND = 0.22,
	CUBE_SWELL = 0.08,
	FRAME = "arrows",
	DASH_SPEED = 6,
	DASH_OFF = 2,
	DASH_ON = 4,
	CUBE_TRAVEL = 0.72,
	CUBE_OVER = 0.06,
	FRAMES = {
		"cut",
		"arrows",
		"dashes",
		"cells"
	}
}
local s80 = math.sqrt(2)

local function fn80(ui, a1, a2, a3, a4)
	local slot = ui and ui.slot
	local spritePixelSize = math.max(1, slot and (slot.symbolSourcePx or slot.spritePixelSize) or 32)
	local v1 = math.max(1, math.floor(a3 / spritePixelSize * (slot and slot.winOutlinePixelMul or 1) + 0.5))
	local v2 = (tonumber(a4 or 2) or 2) * v1

	return math.floor(a1 - a3 / 2 - v2 + 0.5), math.floor(a2 - a3 / 2 - v2 + 0.5), math.floor(a3 + v2 * 2 + 0.5), v1
end

local function fn81(a1, a2, a3, a4, a5)
	local lg = love.graphics

	lg.rectangle("fill", a1 + a5, a2, math.max(0, a3 - 2 * a5), a5)
	lg.rectangle("fill", a1 + a5, a2 + a4 - a5, math.max(0, a3 - 2 * a5), a5)
	lg.rectangle("fill", a1, a2 + a5, a5, math.max(0, a4 - 2 * a5))
	lg.rectangle("fill", a1 + a3 - a5, a2 + a5, a5, math.max(0, a4 - 2 * a5))
end

local function fn82(a1, a2, a3, a4, a5, a6)
	local lg = love.graphics
	local v1 = M.DASH_ON + M.DASH_OFF
	local DASH_SPEED = math.floor((a6 or 0) * M.DASH_SPEED) % v1
	local v2 = math.floor(a3 / a5)
	local v3 = math.floor(a4 / a5)
	local v4 = {
		{
			a1,
			a2,
			a5,
			0,
			v2 - 1
		},
		{
			a1 + a3 - a5,
			a2,
			0,
			a5,
			v3 - 1
		},
		{
			a1 + a3 - a5,
			a2 + a4 - a5,
			-a5,
			0,
			v2 - 1
		},
		{
			a1,
			a2 + a4 - a5,
			0,
			-a5,
			v3 - 1
		}
	}
	local count = 0

	for i4, item in ipairs(v4) do
		local v5
		local v6
		local v7

		local function fn85()
			if v7 and v7 > 0 then
				local v10 = v5 + item[3] * (v7 - 1)
				local v11 = v6 + item[4] * (v7 - 1)

				lg.rectangle("fill", math.min(v5, v10), math.min(v6, v11), math.abs(v10 - v5) + a5, math.abs(v11 - v6) + a5)
			end

			v7 = nil
		end

		for i5 = 0, item[5] - 1 do
			if i5 > 0 and (count - DASH_SPEED) % v1 < M.DASH_ON then
				local v8 = item[1] + item[3] * i5
				local v9 = item[2] + item[4] * i5

				if not v7 then
					v5, v6, v7 = v8, v9, 1
				else
					v7 = v7 + 1
				end
			else
				fn85()
			end

			count = count + 1
		end

		fn85()
	end
end

local function fn83(a1, a2, a3, a4, a5)
	local lg = love.graphics

	for i4 = 0, 3 do
		for i5 = -i4, i4 do
			lg.rectangle("fill", a1 + (-a3 * i4 + a4 * i5) * a5, a2 + (-a4 * i4 + a3 * i5) * a5, a5, a5)
		end
	end
end

local function fn84(a1, a2, a3, a4, a5, a6)
	local lg = love.graphics

	lg.rectangle("fill", a1, a2, a6, a5)
	lg.rectangle("fill", a1, a2 + a5, a5, a6 - a5)
	lg.rectangle("fill", a1 + a3 - a6, a2, a6, a5)
	lg.rectangle("fill", a1 + a3 - a5, a2 + a5, a5, a6 - a5)
	lg.rectangle("fill", a1, a2 + a4 - a5, a6, a5)
	lg.rectangle("fill", a1, a2 + a4 - a6, a5, a6 - a5)
	lg.rectangle("fill", a1 + a3 - a6, a2 + a4 - a5, a6, a5)
	lg.rectangle("fill", a1 + a3 - a5, a2 + a4 - a6, a5, a6 - a5)
end

function M.drawFrame(ui, a1, distFn, a2, a3, a4, a5)
	a5 = a5 or M.FRAME

	local manualTarget = ui and ui.coreEquipped and ui.coreEquipped.manualTarget or {}
	local hoverColor = manualTarget.hoverColor or {
		1,
		0.95,
		0.72
	}
	local lg = love.graphics

	lg.setColor(hoverColor[1] or 1, hoverColor[2] or 1, hoverColor[3] or 1, tonumber(manualTarget.hoverAlpha or 1) or 1)

	if a5 ~= "cells" then
		local v1, v2 = distFn(a2, a3)
		local v3, v4 = distFn(a2 + 1, a3 + 1)
		local v5, v6, v7, v8 = fn80(ui, v1, v2, a1, manualTarget.padSpritePx)
		local v9, v10, v11 = fn80(ui, v3, v4, a1, manualTarget.padSpritePx)
		local v12 = v9 + v11 - v5
		local v13 = v10 + v11 - v6

		if a5 == "dashes" then
			fn82(v5, v6, v12, v13, v8, a4 or love.timer and love.timer.getTime() or 0)
		elseif a5 == "corners" then
			fn84(v5, v6, v12, v13, v8, math.max(v8 * 2, math.floor((tonumber(manualTarget.armSpritePx or 6) or 6) * v8 + 0.5)))
		else
			fn81(v5, v6, v12, v13, v8)
		end

		if a5 == "arrows" then
			local v14 = v5 + math.floor(v12 / (2 * v8)) * v8
			local v15 = v6 + math.floor(v13 / (2 * v8)) * v8

			fn83(v14 + 2 * v8, v6, 1, 0, v8)
			fn83(v5 + v12 - v8, v15 + 2 * v8, 0, 1, v8)
			fn83(v14 - 2 * v8, v6 + v13 - v8, -1, 0, v8)
			fn83(v5, v15 - 2 * v8, 0, -1, v8)
		end
	else
		for i4 = 0, 1 do
			for i5 = 0, 1 do
				local v16, v17 = distFn(a2 + i4, a3 + i5)
				local v18, v19, v20, v21 = fn80(ui, v16, v17, a1, manualTarget.padSpritePx)

				fn81(v18, v19, v20, v20, v21)
			end
		end
	end

	lg.setColor(1, 1, 1, 1)
end

local function clamp8(val)
	return math.max(0, math.min(1, val))
end

function M.cubeTurn(ui)
	local tricksterCubeTurn = ui and ui.slot and ui.slot.tricksterCubeTurn

	return tricksterCubeTurn and tricksterCubeTurn.active and tricksterCubeTurn or nil
end

function M.hides(ui, cell, a1, a2)
	if cell and (a1 == 2 and a2 == 2 or a1 == cell.row and a2 == cell.col) then
		return true
	end

	local v1 = M.cubeTurn(ui)

	return v1 ~= nil and a1 >= v1.row and a1 <= v1.row + 1 and a2 >= v1.col and a2 <= v1.col + 1
end

function M.cubeAngle(a1)
	a1 = clamp8(a1)

	if a1 < M.CUBE_TRAVEL then
		local v1 = a1 / M.CUBE_TRAVEL

		return (1 + M.CUBE_OVER) * v1 * v1 * (3 - 2 * v1)
	end

	local v2 = (a1 - M.CUBE_TRAVEL) / (1 - M.CUBE_TRAVEL)

	return 1 + M.CUBE_OVER * (1 - v2 * v2 * (3 - 2 * v2))
end

function M.cubeOffset(a1, a2, a3)
	local angle = math.atan2(a1 * 2 - 1, a2 * 2 - 1) + M.cubeAngle(a3) * math.pi / 2
	local cosA = math.cos(2 * angle)
	local v1 = s80 * (1 - M.CUBE_ROUND * cosA * cosA)

	return math.cos(angle) * v1, math.sin(angle) * v1
end

function M.draw(ui, fx, cell, a1, distFn, fn)
	local function fn85(a2, a3)
		return cell ~= nil and cell.revealed == true and tonumber(cell.row) == a2 and tonumber(cell.col) == a3
	end

	if fx then
		local dur = math.max(0.01, tonumber(fx.dur or 0.3) or 0.3)
		local v1 = clamp8((fx.t or 0) / dur)
		local v2 = v1 * v1 * (3 - 2 * v1)
		local v3 = -math.sin(math.pi * v2) * math.min(7, a1 * 0.18)
		local v4 = 1 + math.sin(math.pi * v2) * 0.1
		local v5, v6 = distFn(2, 2)
		local v7, v8 = distFn(fx.row, fx.col)

		fn(fx.centerSymbol, v5 + (v7 - v5) * v2, v6 + (v8 - v6) * v2 + v3, v4, fn85(2, 2))
		fn(fx.targetSymbol, v7 + (v5 - v7) * v2, v8 + (v6 - v8) * v2 - v3, v4, fn85(tonumber(fx.row), tonumber(fx.col)))
	end

	local v9 = M.cubeTurn(ui)

	if v9 then
		local v10 = clamp8((v9.t or 0) / math.max(0.01, tonumber(v9.dur or 0.5) or 0.5))
		local v11, v12 = distFn(v9.row, v9.col)
		local v13, v14 = distFn(v9.row + 1, v9.col + 1)
		local v15 = (v11 + v13) / 2
		local v16 = (v12 + v14) / 2
		local v17 = (v13 - v11) / 2
		local v18 = (v14 - v12) / 2
		local v19 = 1 + M.CUBE_SWELL * math.sin(math.pi * math.min(1, v10 / M.CUBE_TRAVEL))

		for i4 = 0, 1 do
			for i5 = 0, 1 do
				local symbols = v9.symbols and v9.symbols[i4 + 1] and v9.symbols[i4 + 1][i5 + 1]

				if symbols then
					local v20, v21 = M.cubeOffset(i4, i5, v10)

					fn(symbols, v15 + v20 * v17, v16 + v21 * v18, v19, fn85(v9.row + i4, v9.col + i5))
				end
			end
		end
	end
end

return M
