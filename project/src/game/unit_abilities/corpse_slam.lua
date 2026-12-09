-- Submodule: src.game.unit_abilities.corpse_slam

local M = {
	CD = 6,
	STYLE = "grave_wave",
	LIFE = 1,
	WAVE = 0.4,
	FIST = 9,
	GAP = 12,
	CLOSE = 0.6,
	HOP = 7,
	HIT = 4,
	SPLASH_MAX = 2,
	SPLASH = 35,
	SPLASH_MUL = 0.6,
	MUL = 1.5,
	STEPS = {
		0.14,
		0.14,
		0.12,
		0.1,
		0.08,
		0.08,
		0.08,
		0.08
	}
}

M.FRAMES = #M.STEPS
M.AIR, M.TOTAL = 0, 0

for i, item in ipairs(M.STEPS) do
	if i < M.HIT then
		M.AIR = M.AIR + item
	end

	M.TOTAL = M.TOTAL + item
end

local s1 = {
	["언데드 흉물"] = true,
	["언데드 흉물 (Undead Abomination)"] = true,
	["Undead Abomination"] = true
}

function M.matches(unit)
	if not unit then
		return false
	end

	for j, item2 in ipairs({
		"sym",
		"skin",
		"subclass",
		"subclassName",
		"subclassKey"
	}) do
		if s1[unit[item2]] then
			return true
		end
	end

	return false
end

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and (unit.hp or 0) > 0 and not unit._venomMawSwallowed
end

local function canCastSkill(unit)
	return isUnitAlive(unit) and (unit.stunT or 0) <= 0 and (unit.fearT or 0) <= 0
end

local function fn1(bf)
	return math.max(1, require("src.game.projectiles").spellblade_vortex.drawSize(bf) / 32)
end

local function clamp01(val)
	return math.max(0, math.min(1, val))
end

local function fn2(a1)
	a1 = clamp01(a1)

	return a1 * a1 * (3 - 2 * a1)
end

function M.frameAt(a1)
	local total = 0

	for j, item2 in ipairs(M.STEPS) do
		if a1 < total + item2 or j == M.FRAMES then
			return j, math.max(0, a1 - total)
		end

		total = total + item2
	end
end

function M.ripples(a1, a2)
	local v1 = clamp01(a1 / M.WAVE)
	local v2 = 2 + (a2 - 2) * (1 - (1 - v1)^2)
	local v3 = math.max(1, math.floor(4 - 2 * v1 + 0.5))
	local v4 = fn2(a1 / 0.08) * (1 - fn2((v1 - 0.45) / 0.55))

	return v2, v3, 4.5 - 2 * v1, v4
end

function M.crest(a1, a2, a3)
	return math.floor((1 - (a1 / (a2 + 1))^2) * a3 + 0.5)
end

function M.touches(bf, enemy, a1, a2, a3, a4)
	local Projectiles = require("src.game.projectiles")
	local v1 = Projectiles.spellblade_vortex.targetCover(bf, enemy)

	if v1 then
		return Projectiles.hollow_arrow.coverOverlaps(v1, a1, a2, a3, a4)
	end

	local v2 = enemy.x or 0
	local v3 = enemy.y or 0

	return a3 > v2 - 12 and a1 < v2 + 12 and a4 > v3 - 16 and a2 < v3 + 30
end

function M.entry(bf, owner)
	local corpseSlamFx = owner._corpseSlamFx

	if corpseSlamFx and not corpseSlamFx.finished then
		return corpseSlamFx
	end

	local v1 = {
		readyAt = 0,
		t = 0,
		kind = "corpse_slam",
		owner = owner,
		dur = math.huge,
		style = M.STYLE,
		pixel = fn1(bf),
		hits = {}
	}

	bf.vfx = bf.vfx or {}
	bf.vfx[#bf.vfx + 1] = v1
	owner._corpseSlamFx = v1

	return v1
end

function M.ready(bf, unit)
	if not M.matches(unit) then
		return false
	end

	local corpseSlamFx = unit._corpseSlamFx

	return not corpseSlamFx or not not corpseSlamFx.finished or not corpseSlamFx.state and not ((corpseSlamFx.t or 0) < (corpseSlamFx.readyAt or 0))
end

function M.roll(bf, unit, opts)
	if not opts or not opts.basicAttack or opts.skillDamage or not M.ready(bf, unit) or not canCastSkill(unit) then
		return false
	end

	local target = opts.target

	if not isUnitAlive(target) then
		return false
	end

	local v1 = M.entry(bf, unit)

	unit._pendingSummonHit = nil
	v1.state, v1.startAt, v1.readyAt, v1.impactAt, v1.waveDone = "hop", v1.t, v1.t + M.CD
	v1.target, v1.dmg, v1.hits, v1.struck, v1.splashCount = target, tonumber(opts.dmg) or unit.dmg or 5, {}, {}, 0
	v1.pixel = fn1(bf)

	local v2 = (target.x or 0) - (unit.x or 0)
	local v3 = (target.y or 0) - (unit.y or 0)

	v1.face = v2 >= 0 and 1 or -1
	v1.sx, v1.sy = unit.x or 0, unit.y or 0
	v1.lx, v1.ly = v1.sx + v2 * M.CLOSE, v1.sy + v3 * M.CLOSE

	if math.abs((target.x or 0) - v1.lx) < M.GAP then
		v1.lx = (target.x or 0) - v1.face * M.GAP
	end

	unit.facing = v1.face
	unit._casting, unit._suppressAttack = true, true
	unit._forceAnim, unit._forceAnimT = "attack2", 0.2
	unit.anim = unit.anim or {}
	unit.anim.name, unit.anim.frame, unit.anim.t, unit.anim.reverse = "attack2", 1, 0
	unit.anim._desynced = true
	unit.shotPending, unit.pendingTarget, unit._meleeLoop = false, nil, false

	return true
end

function M.stop(unit, a1)
	a1.state = nil
	unit._jumpYOffset = nil
	unit._casting, unit._suppressAttack = false, false
	unit._forceAnim, unit._forceAnimT = nil, 0

	if unit.anim and unit.anim.name == "attack2" then
		unit.anim.name, unit.anim.frame, unit.anim.t = "idle", 1, 0
	end
end

function M.impact(bf, a1, fn)
	local owner = a1.owner

	a1.impactAt = a1.t
	owner._jumpYOffset = nil
	owner.x, owner.y = a1.lx, a1.ly

	local v1 = owner.x
	local v2 = (owner.y or 0) + 15 * a1.pixel

	if bf.entityGroundPoint then
		v1, v2 = bf:entityGroundPoint(owner)
	end

	a1.ix, a1.iy = v1 + a1.face * M.FIST * a1.pixel, v2

	if not isUnitAlive(a1.target) or fn and not fn(a1.target, owner, bf) then
		local v3
		local v4

		for j, unit in ipairs(bf.enemies or {}) do
			if isUnitAlive(unit) and (not fn or fn(unit, owner, bf)) then
				local v5 = ((unit.x or 0) - a1.ix)^2 + ((unit.y or 0) - a1.iy)^2

				if not v4 or v5 < v4 then
					v3, v4 = unit, v5
				end
			end
		end

		a1.target = v3
	end
end

function M.wave(bf, a1, fn, fn3)
	local owner = a1.owner
	local v1 = (a1.t or 0) - a1.impactAt

	if v1 > M.WAVE or not isUnitAlive(owner) then
		a1.waveDone = true

		return
	end

	local pixel = a1.pixel or 2
	local v2, v3, v4 = M.ripples(v1, M.SPLASH / pixel)
	local v5 = M.crest(0, v3, v4) + 1
	local seen = {}

	for j = -1, 1, 2 do
		local v6 = math.floor(j * v2 + 0.5)
		local v7 = a1.ix + (v6 - v3 - 0.5) * pixel
		local v8 = a1.ix + (v6 + v3 + 0.5) * pixel
		local v9 = a1.iy + (-v5 - 0.5) * pixel
		local v10 = a1.iy + 0.5 * pixel

		for k, unit in ipairs(bf.enemies or {}) do
			if not a1.struck[unit] and not seen[unit] and isUnitAlive(unit) and (not fn or fn(unit, owner, bf)) and M.touches(bf, unit, v7, v9, v8, v10) then
				seen[unit] = true
				seen[#seen + 1] = {
					e = unit,
					d2 = ((unit.x or 0) - a1.ix)^2 + ((unit.y or 0) - a1.iy)^2
				}
			end
		end
	end

	table.sort(seen, function(a, b)
		return a.d2 < b.d2
	end)

	for i2, item2 in ipairs(seen) do
		local target = item2.e
		local v11 = target == a1.target

		if v11 or a1.splashCount < M.SPLASH_MAX then
			a1.struck[target] = true

			if not v11 then
				a1.splashCount = a1.splashCount + 1
			end

			a1.hits[#a1.hits + 1] = {
				target = target,
				at = a1.t,
				main = v11
			}

			fn3(target, a1.dmg * (v11 and M.MUL or M.SPLASH_MUL), owner, nil, {
				basicAttack = false,
				corpseSlam = true
			})
		end
	end
end

function M.track(bf, a1, fn, fn3)
	local owner = a1.owner

	if a1.finished then
		return
	end

	if a1.impactAt and not a1.waveDone then
		M.wave(bf, a1, fn, fn3)
	end

	if not isUnitAlive(owner) then
		if a1.state then
			M.stop(owner, a1)
		end

		if not a1.impactAt or (a1.t or 0) - a1.impactAt > M.LIFE then
			a1.finished = true
		end

		return
	end

	if a1.state ~= "hop" then
		return
	end

	if not canCastSkill(owner) then
		M.stop(owner, a1)

		return
	end

	local v1 = (a1.t or 0) - (a1.startAt or 0)
	local v2, v3 = M.frameAt(v1)

	owner.anim = owner.anim or {}
	owner.anim.name, owner.anim.frame, owner.anim.t = "attack2", v2, v3
	owner._casting, owner._suppressAttack = true, true
	owner._forceAnim, owner._forceAnimT = "attack2", 0.2
	owner.facing = a1.face
	owner._kb = nil

	if not (v1 < M.AIR) then
		if not a1.impactAt then
			M.impact(bf, a1, fn)
			M.wave(bf, a1, fn, fn3)
		end

		owner.x, owner.y = a1.lx, a1.ly

		if v1 >= M.TOTAL then
			M.stop(owner, a1)
		end
	else
		local v4 = v1 / M.AIR
		local v5 = v4 * v4 * (3 - 2 * v4)

		owner.x, owner.y = a1.sx + (a1.lx - a1.sx) * v5, a1.sy + (a1.ly - a1.sy) * v5
		owner._jumpYOffset = M.HOP * a1.pixel * math.sin(v4^0.8 * math.pi)
	end
end

return M
