-- Submodule: src.game.projectiles.rift_spear

local spellblade_vortex = require("src.game.projectiles.spellblade_vortex")
local hollow_arrow = require("src.game.projectiles.hollow_arrow")

local M = {
	TIP = 12.5,
	IMPACT = 0.5,
	TAIL = 12.5,
	SPEED = 520,
	FRAME = 4,
	SINK = 4,
	PIVOT_Y = 16.5,
	PIVOT_X = 16.5,
	FW = 32,
	SHEET = "src/sprites/units/SpearMan/05Prism/02PrismSpearMan_01Skill.png",
	FADE = 0.2,
	RANGE = 420
}
local s1 = hollow_arrow
local s2 = {}

function M.cellsOf(self)
	local v1 = {}

	for i = 1, math.floor(self:getWidth() / M.FW) do
		local list = {}

		for j = 0, M.FW - 1 do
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

local s3 = {}

function M.useSheet(a1, a2)
	s2[a1 or M.SHEET] = M.cellsOf(a2)
	s3[a1 or M.SHEET] = nil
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

function M.geometry(a1)
	a1 = a1 or M.SHEET

	if s3[a1] then
		return s3[a1]
	end

	local v1 = M.cells(a1)

	if not v1 or not v1[1] then
		return nil
	end

	local list = {}

	for i, item in ipairs(v1) do
		local v2 = 99
		local v3 = -1
		local v4 = 99
		local v5 = -1

		for j, item2 in ipairs(item) do
			v2, v3, v4, v5 = math.min(v2, item2[1]), math.max(v3, item2[1]), math.min(v4, item2[2]), math.max(v5, item2[2])
		end

		if v3 < 0 then
			v2, v3, v4, v5 = 16, 15, 16, 15
		end

		list[i] = {
			x0 = v2,
			x1 = v3,
			y0 = v4,
			y1 = v5
		}
	end

	local v6 = list[#list]
	local v7 = {
		frames = #list,
		boxes = list,
		pivotX = (v6.x0 + v6.x1 + 1) * 0.5,
		pivotY = (v6.y0 + v6.y1 + 1) * 0.5
	}

	v7.tip, v7.tail = v6.y1 + 1 - v7.pivotY, v7.pivotY - v6.y0
	s3[a1] = v7

	return v7
end

function M.extent(a1)
	local v1 = M.geometry(a1)

	if not v1 then
		return M.TIP, M.TAIL
	end

	return v1.tip, v1.tail
end

function M.texel(fx, a1)
	return s1.texel({
		pixel = fx.pixel
	}, 0, a1)
end

function M.at(a1, a2, a3, a4, a5, a6, a7)
	return a1 + (a5 * a4 + a6 * a3) * a7, a2 + (a6 * a4 - a5 * a3) * a7
end

function M.rotation(a1, a2)
	return math.atan2(a2, a1) - math.pi / 2
end

function M.spawn(bf, owner, target, atk, a1, a2, a3, a4, a5, a6, a7)
	local dist = math.sqrt(a3 * a3 + a4 * a4)

	if dist < 1e-06 then
		a3, a4, dist = 0, 1, 1
	end

	local v1 = a7 or {}
	local v2 = {
		lastUpdateT = 0,
		travel = 0,
		state = "flight",
		holdSpawnPosition = true,
		t = 0,
		kind = "rift_spear",
		x = a1,
		y = a2,
		sx = a1,
		sy = a2,
		dirX = a3 / dist,
		dirY = a4 / dist,
		speed = M.SPEED,
		range = M.RANGE,
		dur = M.RANGE / M.SPEED + M.FADE,
		owner = owner,
		target = target,
		atk = atk,
		mul = a5 or 1.8,
		shot = a6 or 1,
		pixel = v1.pixel or math.max(1, math.floor(spellblade_vortex.drawSize(bf) / 32 + 0.5)),
		sheet = v1.sheet or M.SHEET,
		style = v1.style,
		chainCast = v1.chainCast or false,
		awakeningCast = v1.awakeningCast,
		impact = v1.impact or M.IMPACT
	}
	local v3 = M.geometry(v2.sheet)

	v2.frame = v3 and v3.frames or M.FRAME
	v2.pivotX, v2.pivotY = v3 and v3.pivotX or M.PIVOT_X, v3 and v3.pivotY or M.PIVOT_Y
	v2.tip, v2.tail = M.extent(v2.sheet)
	bf.vfx = bf.vfx or {}
	bf.vfx[#bf.vfx + 1] = v2

	return v2
end

local s4 = {
	{
		0.5,
		0.5
	},
	{
		0.08,
		0.08
	},
	{
		0.92,
		0.08
	},
	{
		0.08,
		0.92
	},
	{
		0.92,
		0.92
	}
}

function M.overlaps(fx, a1, a2, a3, a4, a5, target, a6)
	local v1 = M.cells(fx.sheet)
	local frame = v1 and v1[fx.frame or #v1]
	local pivotX = fx.pivotX or M.PIVOT_X
	local pivotY = fx.pivotY or M.PIVOT_Y

	if not frame or not frame[1] then
		local v2, v3 = M.at(a1, a2, a3, a4, 0, fx.tip or M.TIP, a5)

		return s1.touches(target, v2, v3, a6)
	end

	for i, item in ipairs(frame) do
		for j, item2 in ipairs(s4) do
			local v4 = item[1] + item2[1] - pivotX
			local v5 = item[2] + item2[2] - pivotY
			local v6, v7 = M.at(a1, a2, a3, a4, v4, v5, a5)

			if s1.touches(target, v6, v7, a6) then
				return true
			end
		end
	end

	return false
end

function M.contact(a1, fx, a2, a3, a4, a5, a6)
	local target = fx.target
	local RiftArsenal = require("src.game.unit_abilities").rift_arsenal

	if not target or not RiftArsenal.targetable(a1, fx.owner, target, a6) then
		return nil
	end

	local v1 = M.texel(fx)
	local v2 = spellblade_vortex.targetCover(a1, target)
	local v3 = 17 * v1
	local v4
	local v5
	local v6
	local v7

	if not v2 then
		v4, v5, v6, v7 = (target.x or 0) - s1.BODY_R, (target.x or 0) + s1.BODY_R, (target.y or 0) - s1.BODY_R, (target.y or 0) + s1.BODY_R
	else
		v4, v5 = math.min(v2.ox, v2.ox + v2.qw * v2.ux), math.max(v2.ox, v2.ox + v2.qw * v2.ux)
		v6, v7 = math.min(v2.oy, v2.oy + v2.qh * v2.uy), math.max(v2.oy, v2.oy + v2.qh * v2.uy)
	end

	if v5 < math.min(a2, a4) - v3 or v4 > math.max(a2, a4) + v3 or v7 < math.min(a3, a5) - v3 or v6 > math.max(a3, a5) + v3 then
		return nil
	end

	local v8 = math.max(1, math.ceil(math.sqrt((a4 - a2)^2 + (a5 - a3)^2)))

	for i = 0, v8 do
		local v9 = i / v8

		if M.overlaps(fx, a2 + (a4 - a2) * v9, a3 + (a5 - a3) * v9, fx.dirX, fx.dirY, v1, target, v2) then
			return v9
		end
	end
end

local function fn1(a1, fx, a2, a3, a4)
	a2 = math.min(a2, fx.sinkLeft)
	fx.x, fx.y, fx.travel = fx.x + fx.dirX * a2, fx.y + fx.dirY * a2, fx.travel + a2
	fx.sinkLeft = fx.sinkLeft - a2

	if fx.sinkLeft > 1e-09 then
		return
	end

	fx.hitX, fx.hitY = M.at(fx.x, fx.y, fx.dirX, fx.dirY, 0, fx.tip or M.TIP, M.texel(fx))
	fx.state, fx.endT, fx.dur = "impact", fx.t, fx.t + (fx.impact or M.IMPACT)

	if fx.target and a1.entityGroundPoint then
		local v1, v2, v3 = pcall(a1.entityGroundPoint, a1, fx.target)

		if v1 and v2 then
			fx.groundX, fx.groundY = v2, v3
		end
	end

	fx.struck = require("src.game.unit_abilities").rift_arsenal.strike(a1, fx, a3, a4)
end

function M.update(a1, fx, a2, a3)
	if fx.finished then
		return
	end

	if fx.holdSpawnPosition then
		fx.holdSpawnPosition = nil
		fx.t = 0
		fx.lastUpdateT = 0

		return
	end

	local v1 = math.max(0, (fx.t or 0) - (fx.lastUpdateT or 0))

	fx.lastUpdateT = fx.t or 0

	if fx.state == "flight" and v1 > 0 and fx.contactT then
		fn1(a1, fx, fx.speed * v1, a2, a3)
	elseif fx.state == "flight" and v1 > 0 then
		local RiftArsenal = require("src.game.unit_abilities").rift_arsenal

		if fx.target and RiftArsenal.targetable(a1, fx.owner, fx.target, a2) then
			local px, py = spellblade_vortex.targetPoint(a1, fx.target)
			local v2 = px - fx.x
			local v3 = py - fx.y
			local dist = math.sqrt(v2 * v2 + v3 * v3)

			if dist > 1 then
				fx.dirX, fx.dirY = v2 / dist, v3 / dist
			end
		else
			fx.target = nil
		end

		local travel = math.min(fx.speed * v1, fx.range - fx.travel)
		local v4 = fx.x
		local v5 = fx.y
		local v6 = v4 + fx.dirX * travel
		local v7 = v5 + fx.dirY * travel
		local v8 = M.contact(a1, fx, v4, v5, v6, v7, a2)

		if v8 then
			fx.x, fx.y, fx.travel = v4 + (v6 - v4) * v8, v5 + (v7 - v5) * v8, fx.travel + travel * v8
			fx.contactX, fx.contactY, fx.contactT = fx.x, fx.y, fx.t
			fx.sinkLeft = M.SINK * M.texel(fx)
			fx.dur = math.max(fx.dur, fx.t + fx.sinkLeft / fx.speed + (fx.impact or M.IMPACT))

			fn1(a1, fx, fx.speed * v1 * (1 - v8), a2, a3)
		else
			fx.x, fx.y, fx.travel = v6, v7, fx.travel + travel

			if fx.travel >= fx.range - 1e-09 then
				fx.state, fx.endT, fx.dur = "fade", fx.t, fx.t + M.FADE
			end
		end
	end

	if fx.state ~= "flight" and (fx.t or 0) >= fx.dur - 1e-09 then
		fx.finished = true
	end
end

return M
