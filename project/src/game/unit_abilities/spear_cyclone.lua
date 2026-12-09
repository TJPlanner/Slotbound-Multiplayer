-- Submodule: src.game.unit_abilities.spear_cyclone

local M = {}

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying
end

local function fn1(unit)
	return isUnitAlive(unit) and (unit.stunT or 0) <= 0 and not unit._venomMawSwallowed and not unit._cosmicPressure and not unit._caveBasiliskPetrified and not unit._oathHelmStone and not unit._wastelandPiperCharm and not unit._succubusCharm
end

local function fn2(unit)
	local skill = unit.skill

	skill.state, skill.active, skill.cycloneCast, skill.cdT, skill.activeT = nil, false, nil, require("src.game.combat").chain_casting.reset(skill), 0
	unit._casting, unit._suppressAttack = false, false
	unit._forceAnim, unit._forceAnimT = nil, 0
end

function M.active(unit)
	local skill = unit and unit.skill

	return fn1(unit) and skill and skill.kind == "SpearCyclone" and skill.state == "active" and skill.cycloneCast and skill.cycloneCast.t < (skill.dur or 1) and unit.anim and unit.anim.name == "attack2"
end

function M.isBasicProjectile(opts)
	return opts and opts.alive and opts.side == "enemy" and opts.basicAttack == true and not opts.battleSkillDamage and not opts.skillDamage and not opts.skillBig and not opts.caveBasiliskPetrify and not opts.gazerGaze and not opts.bloodMoonSlash and not opts.starlightTheftProjectile and not opts.starPriestessHammer and not opts.dragonkinFlameMud and not opts.visualOnly and not opts.didDamage
end

function M.contact(a1, a2, a3, a4, a5, a6, range)
	local v1 = a1 - a5
	local v2 = a2 - a6
	local v3 = v1 * v1 + v2 * v2 - range * range

	if v3 <= 0 then
		return 0
	end

	local distSq = a3 * a3 + a4 * a4

	if distSq <= 1e-06 then
		return nil
	end

	local v4 = v1 * a3 + v2 * a4
	local v5 = v4 * v4 - distSq * v3

	if v5 < 0 then
		return nil
	end

	local v6 = (-v4 - math.sqrt(v5)) / distSq

	if v6 >= 0 and v6 <= 1 then
		return v6
	end
end

local function fn3(bf, unit, target, fn, fn4)
	local SpearCycloneArea = require("src.game.projectiles").spear_cyclone_area
	local px, py = SpearCycloneArea.worldAnchor(bf, unit)

	if not px then
		return
	end

	local v1 = SpearCycloneArea.shapes(px, py, target.radius, target.pulses * 0.2)
	local v2 = {}

	for i, unit2 in ipairs(bf.enemies or {}) do
		if isUnitAlive(unit2) and fn(unit2, unit, bf) then
			local skillReachDx = require("src.game.combat").skill_reach.dx(unit, unit2)
			local v3 = (unit2.y or 0) - (unit.y or 0)

			if skillReachDx * skillReachDx + v3 * v3 <= target.radius * target.radius then
				v2[unit2] = SpearCycloneArea.hitsTarget(v1, unit2, bf.getUnitAssetForEnemy and bf:getUnitAssetForEnemy(unit2))
			end
		end
	end

	if #target.targets < require("src.game.combat").branching_bloom.limit(bf, unit, 3) then
		local list = {}

		for j, unit3 in ipairs(bf.enemies or {}) do
			if isUnitAlive(unit3) and not target.seen[unit3] and fn(unit3, unit, bf) then
				local v4 = (unit3.x or 0) - (unit.x or 0)
				local v5 = (unit3.y or 0) - (unit.y or 0)

				if v2[unit3] then
					list[#list + 1] = {
						unit = unit3,
						d2 = v4 * v4 + v5 * v5,
						index = j
					}
				end
			end
		end

		table.sort(list, function(a, b)
			if a.d2 == b.d2 then
				return a.index < b.index
			end

			return a.d2 < b.d2
		end)

		for k, item in ipairs(list) do
			if #target.targets >= require("src.game.combat").branching_bloom.limit(bf, unit, 3) then
				break
			end

			if not target.seen[item.unit] then
				target.seen[item.unit] = true
				target.targets[#target.targets + 1] = item.unit
			end
		end
	end

	for i2, unit4 in ipairs(target.targets) do
		if not fn1(unit) then
			return
		end

		if isUnitAlive(unit4) and fn(unit4, unit, bf) and v2[unit4] and not require("src.game.combat").branching_bloom.extra(bf, unit, i2, 3, unit4, target.atk * (unit.skill.dmgMul or 0.25), fn4) then
			fn4(unit4, target.atk * (unit.skill.dmgMul or 0.25), unit, nil, {
				battleSkillDamage = true,
				cycloneFinal = target.pulses == 5,
				cyclonePulse = target.pulses
			})
		end
	end
end

function M.updateCast(bf, unit, dt, fn, fn4, atk, a1)
	local skill = unit.skill

	if skill.state == "active" then
		if not M.active(unit) then
			fn2(unit)

			return
		end

		local cycloneCast = skill.cycloneCast

		cycloneCast.size = a1 or cycloneCast.size
		cycloneCast.t = math.min(skill.dur or 1, cycloneCast.t + math.max(0, dt))
		skill.activeT = cycloneCast.t

		while cycloneCast.pulses < 5 and cycloneCast.t + 1e-09 >= (cycloneCast.pulses + 1) * 0.2 do
			cycloneCast.pulses = cycloneCast.pulses + 1

			fn3(bf, unit, cycloneCast, fn, fn4)

			if not fn1(unit) then
				fn2(unit)

				return
			end
		end

		if cycloneCast.t >= (skill.dur or 1) then
			fn2(unit)

			return
		end

		unit._casting, unit._suppressAttack = true, true
		unit._forceAnim, unit._forceAnimT = "attack2", math.max(0.2, dt + 0.1)
		unit._attackFacing, unit.facing = cycloneCast.facing, cycloneCast.facing

		return
	end

	skill.cdT = (skill.cdT or 0) + dt

	if skill.cdT < (skill.cd or 6) then
		return
	end

	skill.ready = true

	if not fn1(unit) or not unit.anim then
		return
	end

	local range = skill.range or 40
	local list = {}
	local seen = {}

	for i, unit2 in ipairs(bf.enemies or {}) do
		if isUnitAlive(unit2) and not seen[unit2] and fn(unit2, unit, bf) then
			seen[unit2] = true

			local skillReachDx = require("src.game.combat").skill_reach.dx(unit, unit2)
			local v1 = (unit2.y or 0) - (unit.y or 0)

			if skillReachDx * skillReachDx + v1 * v1 <= range * range then
				list[#list + 1] = {
					unit = unit2,
					d2 = skillReachDx * skillReachDx + v1 * v1,
					index = i
				}
			end
		end
	end

	table.sort(list, function(a, b)
		if a.d2 == b.d2 then
			return a.index < b.index
		end

		return a.d2 < b.d2
	end)

	local v2 = false

	if #list == 0 then
		for j, opts in ipairs(bf.projectiles or {}) do
			if M.isBasicProjectile(opts) and M.contact(opts.x or 0, opts.y or 0, (opts.vx or 0) * (opts.holdSpawnPosition and 0 or dt), (opts.vy or 0) * (opts.holdSpawnPosition and 0 or dt), unit.x or 0, unit.y or 0, range) then
				v2 = true

				break
			end
		end
	end

	if #list == 0 and not v2 then
		return
	end

	local v3 = list[1] and ((list[1].unit.x or 0) >= (unit.x or 0) and 1 or -1) or unit.facing or 1

	require("src.game.combat").chain_casting.begin(unit)

	skill.state, skill.active, skill.ready, skill.cdT, skill.activeT = "active", true, false, require("src.game.combat").chain_casting.reset(skill), 0
	skill.cycloneCast = {
		removed = 0,
		t = 0,
		pulses = 0,
		radius = range,
		facing = v3,
		parries = {},
		atk = atk,
		size = a1,
		targets = {},
		seen = {}
	}
	unit._pendingSpearHit, unit.shotPending, unit.pendingTarget = nil, false
	unit._casting, unit._suppressAttack = true, true
	unit._forceAnim, unit._forceAnimT = "attack2", math.max(0.2, dt + 0.1)
	unit._attackFacing, unit.facing = v3, v3
	unit.anim.name, unit.anim.frame, unit.anim.t, unit.anim.reverse = "attack2", 1, 0
	unit.anim._desynced = true
end

function M.onAnimation(unit)
	if M.active(unit) and unit.anim.frame > 7 then
		unit.anim.frame, unit.anim.t = 7, 0
	end
end

function M.intercept(bf, opts, a1, a2)
	if a1 <= 0 or not M.isBasicProjectile(opts) then
		return false
	end

	local holdSpawnPosition = opts.holdSpawnPosition and 0 or a1
	local v1 = (opts.vx or 0) * holdSpawnPosition
	local v2 = (opts.vy or 0) * holdSpawnPosition
	local v3
	local v4

	for i, unit in ipairs(bf.allies or {}) do
		if M.active(unit) and unit.skill.cycloneCast.removed < require("src.game.awakening").param(unit, "S18", "projectile_limit", 2) + (not require("src.game.awakening").isV8Family(unit, bf) and require("src.game.awakening").has(unit, "S15") and 1 or 0) then
			local v5, v6 = require("src.game.projectiles").spear_cyclone_area.worldAnchor(bf, unit)
			local cycloneCast = unit.skill.cycloneCast
			local range = cycloneCast.radius * 1.05 * (1 + 0.06 * math.sin(cycloneCast.t * 26))
			local v7 = v5 and M.contact(opts.x or 0, (opts.y or 0) / 0.58, v1, v2 / 0.58, v5, v6 / 0.58, range)

			if v7 and (not v4 or v7 < v4) then
				v3, v4 = unit, v7
			end
		end
	end

	if not v3 then
		return false
	end

	local cycloneCast2 = v3.skill.cycloneCast

	cycloneCast2.removed = cycloneCast2.removed + 1
	cycloneCast2.parries[#cycloneCast2.parries + 1] = {
		x = (opts.x or 0) + v1 * v4,
		y = (opts.y or 0) + v2 * v4,
		t = cycloneCast2.t
	}
	opts.x, opts.y = (opts.x or 0) + v1 * v4, (opts.y or 0) + v2 * v4

	local v8, v9 = require("src.game.projectiles").spear_cyclone_area.worldAnchor(bf, v3)
	local v10 = opts.x - v8
	local v11 = (opts.y - v9) / 0.3364
	local dist = math.sqrt(v10 * v10 + v11 * v11)

	if dist < 0.001 then
		v10, v11 = -(opts.vx or 1), -(opts.vy or 0)
		dist = math.max(0.001, math.sqrt(v10 * v10 + v11 * v11))
	end

	local nx, ny = v10 / dist, v11 / dist
	local v12 = math.max(130, math.min(260, math.sqrt((opts.vx or 0)^2 + (opts.vy or 0)^2) * 0.8))

	opts.vx, opts.vy = nx * v12, ny * v12 - 110
	opts._spearCycloneDeflect = {
		dur = 0.55,
		t = 0,
		spin = (nx >= 0 and 1 or -1) * 13,
		alpha = opts.alpha or 1,
		remaining = math.max(0, a1 - holdSpawnPosition * v4)
	}
	opts.visualOnly, opts.basicAttack, opts.didDamage = true, false, true
	opts.holdSpawnPosition, opts.anchoredLaser, opts.opaqueBottomAnchor = nil
	opts.renderAboveOwner = true
	opts._spearCycloneRemoved = true

	return true
end

function M.updateDeflected(unit, a1)
	local spearCycloneDeflect = unit._spearCycloneDeflect

	if not spearCycloneDeflect or a1 <= 0 then
		return
	end

	if spearCycloneDeflect.remaining then
		a1 = spearCycloneDeflect.remaining
		spearCycloneDeflect.remaining = nil
	end

	a1 = math.max(0, math.min(a1, spearCycloneDeflect.dur - spearCycloneDeflect.t))
	spearCycloneDeflect.t = spearCycloneDeflect.t + a1
	unit.x = unit.x + unit.vx * a1
	unit.y = unit.y + unit.vy * a1 + 320 * a1 * a1
	unit.vy = unit.vy + 640 * a1
	unit.rot = (unit.rot or 0) + spearCycloneDeflect.spin * a1
	unit.alpha = spearCycloneDeflect.alpha * math.min(1, math.max(0, (spearCycloneDeflect.dur - spearCycloneDeflect.t) / 0.18))

	if spearCycloneDeflect.t >= spearCycloneDeflect.dur then
		unit.alive = false
	end
end

return M
