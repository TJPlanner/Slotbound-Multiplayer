-- Submodule: src.game.projectiles.white_wave

local spellblade_vortex = require("src.game.projectiles.spellblade_vortex")
local hollow_arrow = require("src.game.projectiles.hollow_arrow")

local M = {
	DRIFT = 7,
	RANGE = 140,
	SHEET = "src/sprites/units/SwordMan/05Prism/02PrismSwordMan_02Projectile.png",
	SPEED = 240,
	FRAME = 3,
	FW = 16,
	FH = 20,
	LIFE = 0.5,
	FADE_FRAME = 0.11,
	PASS = 22,
	MARKER = {
		161,
		223,
		252
	}
}

M.UNITS = {
	white = {
		sheet = M.SHEET,
		marker = M.MARKER
	},
	grail = {
		sheet = "src/sprites/units/SwordMan/05Prism/03PrismSwordMan_02_01Projectile.png",
		marker = {
			38,
			78,
			197
		}
	}
}

local s1 = {
	["성배기사 (Grail Knight)"] = "grail",
	["Grail Knight"] = "grail",
	성배기사 = "grail",
	["백기사 (White Knight)"] = "white",
	["White Knight"] = "white",
	백기사 = "white"
}

function M.unitOf(unit)
	if not unit or unit.sym ~= "W" then
		return nil
	end

	return s1[unit.subclass] or s1[unit.subclassName] or s1[unit.subclassKey]
end

function M.matches(unit)
	return M.unitOf(unit) ~= nil
end

local s2 = {}

function M.cellsOf(self)
	local v1 = {}

	for i = 1, math.floor(self:getWidth() / M.FW) do
		local list = {}

		for j = 0, M.FH - 1 do
			for k = 0, M.FW - 1 do
				local pxR, pxG, pxB, pxA = self:getPixel((i - 1) * M.FW + k, j)

				if pxA > 0 then
					list[#list + 1] = {
						k,
						j
					}
				end
			end
		end

		v1[i] = list
	end

	return v1
end

function M.useSheet(a1, a2)
	s2[a1 or M.SHEET] = M.cellsOf(a2)
end

function M.cells(a1)
	a1 = a1 or M.SHEET

	if s2[a1] == nil then
		local ok, res = pcall(function()
			return love.image.newImageData(a1)
		end)

		s2[a1] = ok and res and M.cellsOf(res) or false
	end

	return s2[a1] or nil
end

function M.release(self, a1, a2)
	if not self or not self.imageData or not self.animations or not self.animations.attack then
		return nil
	end

	local whiteWaveRelease = self._whiteWaveRelease

	if whiteWaveRelease ~= nil then
		if whiteWaveRelease then
			return whiteWaveRelease.x, whiteWaveRelease.y
		end

		return nil
	end

	local v1 = (a1 or M.cells() or {})[1]

	a2 = a2 or M.MARKER

	local frameW = self.frameW or 32
	local frameH = self.frameH or 32
	local attack = self.animations.attack
	local v2 = (M.FRAME - 1) * frameW
	local v3 = tonumber(attack.y) or (math.max(1, tonumber(attack.row) or 1) - 1) * frameH
	local v4
	local v5
	local v6
	local imgW, imgH = self.imageData:getDimensions()

	if imgW >= v2 + frameW and imgH >= v3 + frameH then
		for i = 0, frameH - 1 do
			for j = 0, frameW - 1 do
				local pxR, pxG, pxB, pxA = self.imageData:getPixel(v2 + j, v3 + i)

				if pxA > 0 and math.floor(pxR * 255 + 0.5) == a2[1] and math.floor(pxG * 255 + 0.5) == a2[2] and math.floor(pxB * 255 + 0.5) == a2[3] then
					v4, v5, v6 = v4 or i, i, math.max(v6 or j, j)
				end
			end
		end
	end

	if not v1 or not v1[1] or not v4 then
		self._whiteWaveRelease = false

		return nil
	end

	local huge = math.huge
	local v7 = -1
	local v8 = -1

	for k, item in ipairs(v1) do
		huge, v7, v8 = math.min(huge, item[2]), math.max(v7, item[2]), math.max(v8, item[1])
	end

	local v9 = v6 - v8
	local v10 = math.floor((v4 + v5 + 1) * 0.5 - (huge + v7 + 1) * 0.5 + 0.5)

	self._whiteWaveRelease = {
		x = v9 + M.FW / 2,
		y = v10 + M.FH / 2
	}

	return v9 + M.FW / 2, v10 + M.FH / 2
end

function M.origin(bf, unit, a1)
	a1 = a1 or bf.getUnitAssetForAlly and bf:getUnitAssetForAlly(unit)

	local v1 = M.UNITS[M.unitOf(unit) or "white"]
	local v2, v3 = M.release(a1, M.cells(v1.sheet), v1.marker)

	if not v2 then
		return nil
	end

	return spellblade_vortex.spritePoint(bf, unit, a1, v2, v3, false)
end

function M.snap(a1, a2)
	local v1 = tonumber(rawget(_G, "__slotGameplayCanvasDensity"))

	v1 = v1 and v1 > 0 and v1 or 1

	return math.floor(a1 * v1 + 0.5) / v1, math.floor(a2 * v1 + 0.5) / v1
end

function M.cellRect(self, a1, a2, a3)
	local pixel = self.pixel or 2

	return (self.face or 1) < 0 and a1 + (M.FW / 2 - 1 - a3[1]) * pixel or a1 + (a3[1] - M.FW / 2) * pixel, a2 + (a3[2] - M.FH / 2) * pixel, pixel
end

function M.launch(bf, unit, target, a1, a2, a3)
	if not a2 then
		a2, a3 = M.origin(bf, unit)
	end

	local v1 = (unit.facing or 1) < 0 and -1 or 1

	if not a2 then
		a2, a3 = (unit.x or 0) + v1 * 14, unit.y or 0
	end

	local v2 = v1
	local v3 = 0

	if target then
		local v4 = spellblade_vortex.targetPoint(bf, target) - a2

		if v4 * v1 > 4 then
			local wastelandCamelSeatLift = require("src.game.combat").wasteland_camel.seatLift(unit)
			local v5 = math.max(-0.5, math.min(0.5, ((target.y or 0) - (unit.y or 0)) / math.abs(v4))) * math.abs(v4) + wastelandCamelSeatLift
			local dist = math.sqrt(v4 * v4 + v5 * v5)

			v2, v3 = v4 / dist, v5 / dist
		end
	end

	local style = M.unitOf(unit) or "white"
	local v6 = {
		kind = "white_wave",
		travel = 0,
		hold = true,
		frame = 1,
		t = 0,
		lastT = 0,
		state = "fly",
		dur = math.huge,
		owner = unit,
		target = target,
		hit = a1,
		style = style,
		sheet = M.UNITS[style].sheet,
		x = a2,
		y = a3,
		sx = a2,
		sy = a3,
		dirX = v2,
		dirY = v3,
		face = v1,
		pixel = math.max(1, math.floor(spellblade_vortex.drawSize(bf) / 32 + 0.5))
	}

	bf.vfx = bf.vfx or {}
	bf.vfx[#bf.vfx + 1] = v6

	return v6
end

function M.touch(a1, a2, a3, a4, a5, a6)
	local v1 = 0
	local v2 = 0
	local v3 = 0

	for i, item in ipairs(a6) do
		local v4, v5, v6 = M.cellRect(a1, a2, a3, item)
		local v7

		if a5 then
			v7 = hollow_arrow.coverOverlaps(a5, v4, v5, v4 + v6, v5 + v6)
		else
			v7 = hollow_arrow.touches(a4, v4 + v6 * 0.5, v5 + v6 * 0.5)
		end

		if v7 then
			v1, v2, v3 = v1 + v4 + v6 * 0.5, v2 + v5 + v6 * 0.5, v3 + 1
		end
	end

	if v3 > 0 then
		return v1 / v3, v2 / v3
	end
end

local function fn1(bf, a1, unit, fn)
	return unit ~= nil and unit.alive and not unit.dying and (unit.hp or 0) > 0 and (not fn or fn(unit, a1, bf))
end

function M.firstHit(bf, a1, a2, a3, a4, a5, fn)
	local v1 = M.cells(a1.sheet)

	v1 = v1 and v1[1]

	if not v1 then
		return nil
	end

	local pixel = a1.pixel or 2
	local v2 = (M.FW / 2 + 1) * pixel
	local v3 = (M.FH / 2 + 1) * pixel
	local v4 = math.min(a2, a4) - v2
	local v5 = math.max(a2, a4) + v2
	local v6 = math.min(a3, a5) - v3
	local v7 = math.max(a3, a5) + v3
	local list = {}

	for i, unit in ipairs(bf.enemies or {}) do
		if fn1(bf, a1.owner, unit, fn) then
			local v8 = spellblade_vortex.targetCover(bf, unit)
			local v9
			local v10
			local v11
			local v12

			if v8 then
				v9, v10 = math.min(v8.ox, v8.ox + v8.qw * v8.ux), math.max(v8.ox, v8.ox + v8.qw * v8.ux)
				v11, v12 = math.min(v8.oy, v8.oy + v8.qh * v8.uy), math.max(v8.oy, v8.oy + v8.qh * v8.uy)
			else
				local BODY_R = hollow_arrow.BODY_R

				v9, v10, v11, v12 = (unit.x or 0) - BODY_R, (unit.x or 0) + BODY_R, (unit.y or 0) - BODY_R, (unit.y or 0) + BODY_R
			end

			if v4 <= v10 and v9 <= v5 and v6 <= v12 and v11 <= v7 then
				list[#list + 1] = unit
				list[unit] = v8 or false
			end
		end
	end

	if #list == 0 then
		return nil
	end

	local v13 = math.max(1, math.ceil(math.sqrt((a4 - a2)^2 + (a5 - a3)^2)))

	for j = 0, v13 do
		local v14 = j / v13
		local v15, v16 = M.snap(a2 + (a4 - a2) * v14, a3 + (a5 - a3) * v14)

		for k, item in ipairs(list) do
			local v17, v18 = M.touch(a1, v15, v16, item, list[item] or nil, v1)

			if v17 then
				return item, v14, v17, v18
			end
		end
	end
end

local function fn2(a1, elapsed)
	a1.state, a1.endT, a1.frame, a1.fadeX, a1.fadeY = "fade", elapsed, 2, a1.x, a1.y
end

local function fn3(a1, passLeft)
	a1.x, a1.y, a1.travel = a1.x + a1.dirX * passLeft, a1.y + a1.dirY * passLeft, a1.travel + passLeft
end

function M.update(bf, a1, fn)
	if a1.finished then
		return
	end

	if a1.hold then
		a1.hold, a1.t, a1.lastT = nil, 0, 0

		return
	end

	local elapsed = a1.t or 0
	local v1 = math.max(0, elapsed - (a1.lastT or 0))

	a1.lastT = elapsed

	if a1.state == "fly" then
		local travel = math.min(M.SPEED * v1, M.RANGE - a1.travel)
		local v2 = a1.x
		local v3 = a1.y
		local v4 = v2 + a1.dirX * travel
		local v5 = v3 + a1.dirY * travel
		local v6, v7, v8, v9 = M.firstHit(bf, a1, v2, v3, v4, v5, fn)

		if v6 then
			a1.x, a1.y, a1.travel = v2 + (v4 - v2) * v7, v3 + (v5 - v3) * v7, a1.travel + travel * v7
			a1.victim, a1.hitX, a1.hitY, a1.hitT, a1.contactX, a1.contactY = v6, v8, v9, elapsed, a1.x, a1.y
			a1.state, a1.passLeft = "pass", M.PASS * (a1.pixel or 2)

			local hit = a1.hit

			a1.hit = nil

			if hit then
				hit(v6)
			end
		else
			a1.x, a1.y, a1.travel = v4, v5, a1.travel + travel

			if a1.travel >= M.RANGE - 1e-09 then
				a1.hit = nil

				fn2(a1, elapsed)
			end
		end

		return
	end

	if a1.state == "pass" then
		local passLeft = math.min(M.SPEED * v1, a1.passLeft)

		fn3(a1, passLeft)

		a1.passLeft = a1.passLeft - passLeft

		if a1.passLeft <= 1e-09 then
			fn2(a1, elapsed)
		end

		return
	end

	local v10 = elapsed - (a1.endT or 0)

	if v10 >= 3 * M.FADE_FRAME and elapsed - (a1.hitT or a1.endT or 0) >= M.LIFE then
		a1.finished = true

		return
	end

	local v11 = math.min(1, v10 / (3 * M.FADE_FRAME))

	a1.frame = v10 < 3 * M.FADE_FRAME and 2 + math.min(2, math.floor(v10 / M.FADE_FRAME)) or nil

	local v12 = M.DRIFT * (a1.pixel or 2) * (1 - (1 - v11)^2)

	a1.x, a1.y = a1.fadeX + a1.dirX * v12, a1.fadeY + a1.dirY * v12
end

function M.endBattle(bf)
	for i, item in ipairs(bf and bf.vfx or {}) do
		if item.kind == "white_wave" then
			item.finished, item.hit = true
		end
	end
end

return M
