-- Submodule: src.game.projectiles.moon_bolt

local space_hunter_projectile = require("src.game.projectiles.space_hunter_projectile")
local spellblade_vortex = require("src.game.projectiles.spellblade_vortex")

local M = {
	BURST = 0.45,
	SPEED = 240,
	FADE = 0.2,
	FRAME = 5,
	TRAIL = 0.3,
	MARKER = {
		247,
		247,
		247
	},
	BURSTS = {
		queen = 0.6
	}
}
local s1 = {
	["초승달 여왕 (Crescent Queen)"] = "queen",
	["Crescent Queen"] = "queen",
	["초승달 여왕"] = "queen",
	["월광사제 (Moon Priestess)"] = "priestess",
	["Moon Priestess"] = "priestess",
	월광사제 = "priestess"
}

function M.unitOf(unit)
	if not unit or unit.sym ~= "H" then
		return nil
	end

	return s1[unit.subclass] or s1[unit.subclassName] or s1[unit.subclassKey]
end

function M.matches(unit)
	return M.unitOf(unit) ~= nil
end

function M.marker(a1)
	return space_hunter_projectile.findAttackMarker(a1, {
		exactPixel = true,
		cacheKey = "_moonBoltMarker",
		animation = "attack",
		frame = M.FRAME,
		r = M.MARKER[1],
		g = M.MARKER[2],
		b = M.MARKER[3]
	})
end

function M.origin(bf, unit, a1)
	a1 = a1 or bf.getUnitAssetForAlly and bf:getUnitAssetForAlly(unit)

	local v1
	local v2

	if a1 then
		v1, v2 = M.marker(a1)
	end

	if not v1 then
		return nil
	end

	return spellblade_vortex.spritePoint(bf, unit, a1, v1, v2, false)
end

local function fn1(a1, a2, unit, fn)
	return unit ~= nil and unit.alive and not unit.dying and (unit.hp or 0) > 0 and (not fn or fn(unit, a2, a1))
end

function M.launch(bf, unit, target, a1, a2, a3)
	if not a2 then
		a2, a3 = M.origin(bf, unit)
	end

	if not a2 then
		a2, a3 = (unit.x or 0) + (unit.facing or 1) * 10, (unit.y or 0) + 5
	end

	local v1 = (unit.facing or 1) < 0 and -1 or 1
	local style = M.unitOf(unit) == "queen" and "queen" or nil
	local v2 = {
		hold = true,
		kind = "moon_bolt",
		t = 0,
		dirY = 0,
		state = "fly",
		dur = math.huge,
		owner = unit,
		target = target,
		hit = a1,
		style = style,
		burst = style and M.BURSTS[style] or M.BURST,
		x = a2,
		y = a3,
		sx = a2,
		sy = a3,
		face = v1,
		dirX = v1,
		pixel = math.max(1, math.floor(spellblade_vortex.drawSize(bf) / 32 + 0.5)),
		trail = {
			{
				t = 0,
				x = a2,
				y = a3
			}
		}
	}

	v2.tx, v2.ty = spellblade_vortex.targetPoint(bf, target)
	bf.vfx = bf.vfx or {}
	bf.vfx[#bf.vfx + 1] = v2

	return v2
end

local function fn2(a1, a2)
	a1.state, a1.endT, a1.hitX, a1.hitY = a2, a1.t or 0, a1.x, a1.y

	local hit = a1.hit

	a1.hit = nil

	if a2 == "burst" and hit then
		hit(a1.target)
	end
end

function M.update(a1, a2, fn)
	if a2.finished then
		return
	end

	if a2.hold then
		a2.hold, a2.t, a2.lastT = nil, 0, 0

		return
	end

	local elapsed = a2.t or 0

	if a2.state ~= "fly" then
		if elapsed - (a2.endT or 0) >= (a2.state == "burst" and (a2.burst or M.BURST) or M.FADE) then
			a2.finished = true
		end

		return
	end

	local v1 = M.SPEED * math.max(0, elapsed - (a2.lastT or 0))

	a2.lastT = elapsed

	if not a2.lost then
		if not fn1(a1, a2.owner, a2.target, fn) then
			a2.lost = true
		else
			a2.tx, a2.ty = spellblade_vortex.targetPoint(a1, a2.target)
		end
	end

	local v2 = a2.tx - a2.x
	local v3 = a2.ty - a2.y
	local dist = math.sqrt(v2 * v2 + v3 * v3)

	if not (dist <= v1 + 1e-06) then
		a2.dirX, a2.dirY = v2 / dist, v3 / dist

		if math.abs(a2.dirX) > 0.001 then
			a2.face = a2.dirX < 0 and -1 or 1
		end

		a2.x, a2.y = a2.x + a2.dirX * v1, a2.y + a2.dirY * v1
	else
		a2.x, a2.y = a2.tx, a2.ty

		fn2(a2, a2.lost and "fade" or "burst")
	end

	local trail = a2.trail

	trail[#trail + 1] = {
		x = a2.x,
		y = a2.y,
		t = elapsed
	}

	while #trail > 2 and trail[2].t < elapsed - M.TRAIL do
		table.remove(trail, 1)
	end
end

function M.behind(self, a1)
	local trail = self.trail

	if not trail or not trail[1] then
		return self.x, self.y
	end

	local v1 = (self.t or 0) - a1

	for i = #trail, 2, -1 do
		local v2 = trail[i - 1]
		local v3 = trail[i]

		if v1 >= v2.t then
			local v4 = math.min(1, (v1 - v2.t) / math.max(1e-09, v3.t - v2.t))

			return v2.x + (v3.x - v2.x) * v4, v2.y + (v3.y - v2.y) * v4
		end
	end

	return trail[1].x, trail[1].y
end

function M.endBattle(bf)
	for i, item in ipairs(bf and bf.vfx or {}) do
		if item.kind == "moon_bolt" then
			item.finished, item.hit = true
		end
	end
end

return M
