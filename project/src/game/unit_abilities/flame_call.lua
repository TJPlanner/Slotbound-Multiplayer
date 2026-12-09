-- Submodule: src.game.unit_abilities.flame_call

local duelist_skill_targeting = require("src.game.unit_abilities.duelist_skill_targeting")

local M = {}

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and (unit.hp or 0) > 0
end

function M.immune(self, opts)
	return self and self.isFireSpirit and opts and opts.burn == true
end

function M.applyBurn(unit, source, a1)
	if not isUnitAlive(unit) or unit.isFireSpirit then
		return
	end

	if require("src.game.combat").status_effects.blindMiss(source) then
		return
	end

	local firebreatherBurn = unit.firebreatherBurn

	if firebreatherBurn and firebreatherBurn.fireSpirit and (firebreatherBurn.t or 0) > 0 then
		firebreatherBurn.t = 3

		return
	end

	unit.firebreatherBurn = {
		visualT = 0,
		tickT = 0,
		t = 3,
		fireSpirit = true,
		source = source,
		sourceAtk = a1 or source.dmg or 12,
		tickDamage = math.floor((a1 or source.dmg or 12) * 0.3 + 0.5)
	}
end

function M.finish(unit)
	local skill = unit.skill

	if skill.flameCast and skill.flameCast.emerging and skill.flameCast.emerging._fireSpiritEmerging then
		skill.flameCast.emerging.alive = false
	end

	local partner = skill.flameCast and skill.flameCast.partner

	if partner then
		partner._flameDescentPartner = nil
		partner._casting, partner._suppressAttack = false, false

		if isUnitAlive(partner) and partner.anim and partner.anim.name == "attack2" then
			partner.anim = {
				frame = 1,
				name = "idle",
				t = 0
			}
		end
	end

	skill.state, skill.active, skill.flameCast, skill.cdT = nil, false, nil, require("src.game.combat").chain_casting.reset(skill)
	unit._casting, unit._suppressAttack = false, false
	unit._forceAnim, unit._forceAnimT = nil, 0
end

function M.updateCast(bf, unit, dt, fn, distFn)
	local skill = unit.skill

	if not isUnitAlive(unit) or (unit.stunT or 0) > 0 or (unit.fearT or 0) > 0 or unit._caveBasiliskPetrified or unit._oathHelmStone or unit._venomMawSwallowed or unit._succubusCharm or unit._wastelandPiperCharm then
		if skill.state then
			M.finish(unit)
		end

		return
	end

	if skill.state == "active" then
		if not unit.anim or unit.anim.name ~= "attack2" then
			M.finish(unit)

			return
		end

		unit._casting, unit._suppressAttack = true, true
		unit._forceAnim, unit._forceAnimT = "attack2", math.max(0.2, dt + 0.1)

		return
	end

	skill.cdT = (skill.cdT or 0) + dt

	if skill.cdT < (skill.cd or 8) or not unit.anim then
		return
	end

	local target

	if skill.kind == "FlameDescent" and M.findSpirit(bf, unit) then
		target = M.chooseTarget(bf, unit, fn, distFn)
		target = require("src.game.awakening").skillAim(bf, unit, target, (unit.distance or 140) + 1, 45, 3, fn, distFn)

		if not target then
			skill.cdT = math.min(skill.cdT, skill.cd or 8)

			return
		end

		unit.facing = target.x >= unit.x and 1 or -1
	end

	require("src.game.combat").chain_casting.begin(unit)

	skill.state, skill.active, skill.cdT = "active", true, require("src.game.combat").chain_casting.reset(skill)
	skill.flameCast = {
		fired = false,
		target = target
	}

	require("src.game.awakening").trackSkill(bf, unit, skill.flameCast)

	unit._casting, unit._suppressAttack = true, true
	unit.shotPending, unit.pendingTarget, unit._volleyFollowup = false
	unit._forceAnim, unit._forceAnimT = "attack2", math.max(0.2, dt + 0.1)
	unit.anim.name, unit.anim.frame, unit.anim.t, unit.anim.reverse = "attack2", 1, 0
	unit._attackFacing = unit.facing or 1
end

function M.chooseTarget(bf, unit, fn, distFn)
	local v1
	local v2 = ((unit.distance or 140) + 1)^2

	for i, unit2 in ipairs(bf.enemies or {}) do
		if isUnitAlive(unit2) and (not fn or fn(unit2, unit, bf)) then
			local v3 = distFn and distFn(unit, unit2) or (unit2.x - unit.x)^2 + (unit2.y - unit.y)^2

			if v3 <= v2 then
				v1, v2 = unit2, v3
			end
		end
	end

	return v1
end

function M.updateSummon(unit, fn)
	if not unit.isFireSpirit then
		return
	end

	unit.firebreatherBurn, unit.dragonkinBurn, unit.doomDragonBurn, unit._flameEruptionBurn = nil

	if isUnitAlive(unit) and not isUnitAlive(unit.master) then
		unit._fireSpiritEmerging = nil

		fn(unit)
	end
end

function M.findSpirit(bf, unit)
	for i, unit2 in ipairs(bf.allies or {}) do
		if unit2.isFireSpirit and unit2.master == unit and isUnitAlive(unit2) then
			return unit2
		end
	end
end

function M.spawn(bf, unit, fn)
	local v1 = (unit.x or 0) + (unit._attackFacing or unit.facing or 1) * 24
	local v2 = unit.y or 0
	local v3

	bf._allySpawnIndex, v3 = bf._allySpawnIndex, fn("M", v1, v2)
	v3.isSummon, v3.isFireSpirit, v3.master = true, true, unit

	local v4 = unit.skill.kind == "FlameDescent"

	v3.isFlameSpirit = v4
	v3.sym, v3.grade, v3.rank = "M", "rare", v4 and 3 or 2
	v3.skin, v3.subclass, v3.subclassName, v3.subclassKey = "Fire Spirit", "불 정령", "불 정령", "불 정령"

	if v4 then
		v3.skin, v3.subclass, v3.subclassName, v3.subclassKey = "Flame Spirit", "화염 정령", "화염 정령", "화염 정령"
	end

	v3.displayName = v3.subclassName
	v3.hp, v3.maxhp, v3.dmg, v3.distance, v3.speed = 100, 100, 12, 50, 60

	if v4 then
		v3.maxhp = 170 + (unit.maxhp or 0) * require("src.game.awakening").param(unit, "M27", "owner_maxhp_add_pct") / 100
		v3.hp, v3.dmg, v3.distance, v3.speed = v3.maxhp, 18, 55, 55
	end

	v3.atkPeriod = v4 and 1.25 or 1.4285714285714286
	v3.atkTicks = math.max(1, math.floor(v3.atkPeriod * 60 + 0.5))
	v3.coolTicks = 0
	v3.role, v3.life = "warrior", math.huge
	v3.randomOptions, v3.randomOption, v3.imprints, v3.skill, v3.spawnVFX = nil, nil, {}
	v3._baseMaxHP, v3._baseDmg = v3.maxhp, v3.dmg
	v3.power, v3._powerRaw, v3._powerMeta = require("src.game.power").power(v3.maxhp, v3.dmg, 1 / v3.atkPeriod)
	v3._fireSpiritEmerging, v3._casting, v3._suppressAttack = true, true, true
	v3.anim = {
		frame = 6,
		name = "death",
		t = 0,
		reverse = true
	}

	require("src.game.awakening").summon(bf, unit, v3)

	bf.allies[#bf.allies + 1] = v3

	return v3
end

function M.burst(bf, unit, spirit, a1, fn, fn2)
	local list = {}
	local v1 = (unit.skill.burstRange or 50) * require("src.game.awakening").skillScale(unit)

	for i, unit2 in ipairs(bf.enemies or {}) do
		local skillReachSquared = require("src.game.combat").skill_reach.squared(spirit, unit2, ((unit2.x or 0) - spirit.x)^2 + ((unit2.y or 0) - spirit.y)^2)

		if isUnitAlive(unit2) and fn(unit2, unit, bf) and (skillReachSquared <= v1 * v1 or duelist_skill_targeting.inContact(spirit, unit2)) then
			list[#list + 1] = {
				e = unit2,
				d = skillReachSquared
			}
		end
	end

	table.sort(list, function(a, b)
		return a.d < b.d
	end)

	for j = 1, math.min(2, #list) do
		local unit3 = list[j].e

		fn2(unit3, a1 * 0.7, unit, nil, {
			battleSkillDamage = true
		})
		M.applyBurn(unit3, spirit)
	end

	require("src.ui.effects").fire_spirit_burst.spawn(bf, spirit, v1)
end

function M.onBasicAnimation(a1, unit, fn, fn2, distFn)
	local pendingFireSpiritHit = unit._pendingFireSpiritHit

	if not pendingFireSpiritHit then
		return
	end

	if not isUnitAlive(unit) or unit._fireSpiritEmerging or (unit.stunT or 0) > 0 or (unit.fearT or 0) > 0 or not unit.anim or unit.anim.name ~= "attack" then
		unit._pendingFireSpiritHit = nil

		return
	end

	local isFlameSpirit = unit.isFlameSpirit and 5 or 4

	if isFlameSpirit > unit.anim.frame then
		return
	end

	unit.anim.frame, unit.anim.t = isFlameSpirit, 0
	unit._pendingFireSpiritHit = nil

	local target = pendingFireSpiritHit.target

	if not isUnitAlive(target) or not fn(target, unit, a1) then
		return
	end

	if not duelist_skill_targeting.inContact(unit, target) then
		local v1 = distFn and distFn(unit, target) or (target.x - unit.x)^2 + (target.y - unit.y)^2

		if require("src.game.combat").skill_reach.squared(unit, target, v1) > ((unit.distance or 50) + 1)^2 then
			return
		end
	end

	fn2(target, pendingFireSpiritHit.dmg, unit, nil, {
		basicAttack = true,
		battleSkillDamage = false
	})
end

function M.onAnimation(bf, unit, a1, fn, a2, fn2, fn3)
	local skill = unit.skill
	local flameCast = skill and skill.flameCast

	if not isUnitAlive(unit) or not flameCast or not unit.anim or unit.anim.name ~= "attack2" then
		return
	end

	if unit.anim.frame >= 3 and not flameCast.fired then
		unit.anim.frame, unit.anim.t = 3, 0
		flameCast.fired = true

		local spirit = M.findSpirit(bf, unit)

		if spirit and skill.kind == "FlameDescent" then
			flameCast.partner = spirit
			spirit._flameDescentPartner = true
			spirit._casting, spirit._suppressAttack = true, true
			spirit._pendingFireSpiritHit = nil
			spirit.anim = {
				frame = 3,
				name = "attack2",
				t = 0
			}
			spirit.facing = unit._attackFacing or unit.facing or 1
		elseif spirit then
			M.burst(bf, unit, spirit, a2, fn2, fn3)
		else
			flameCast.emerging = M.spawn(bf, unit, fn)

			if skill.kind == "FlameDescent" and require("src.game.awakening").param(unit, "M28", "summon_fireball_pct") > 0 then
				local target = M.chooseTarget(bf, unit, fn2)

				if target then
					require("src.game.projectiles").flame_descent.launch(bf, unit, flameCast.emerging, target, a2 * require("src.game.awakening").param(unit, "M28", "summon_fireball_pct") / 100)
				end
			end
		end
	end

	if flameCast.partner and isUnitAlive(flameCast.partner) then
		local partner = flameCast.partner

		partner.anim.name, partner.anim.frame = "attack2", math.min(9, unit.anim.frame)

		if unit.anim.frame >= 5 and not flameCast.projectileFired then
			unit.anim.frame, unit.anim.t = 5, 0
			partner.anim.frame = 5
			flameCast.projectileFired = true

			require("src.game.awakening").trackSkill(bf, unit, flameCast)

			local target2 = flameCast.target

			if (not target2 or not target2.awakeningPoint) and (not isUnitAlive(target2) or not fn2(target2, unit, bf)) then
				target2 = M.chooseTarget(bf, unit, fn2)
			end

			if target2 and (partner.stunT or 0) <= 0 and (partner.fearT or 0) <= 0 then
				require("src.game.projectiles").flame_descent.launch(bf, unit, partner, target2, a2)
			end
		end
	end

	local emerging = flameCast.emerging

	if emerging and isUnitAlive(emerging) and emerging._fireSpiritEmerging then
		local frames = a1 and a1.animations and a1.animations.attack2 and a1.animations.attack2.frames or 10

		if frames < 8 and frames < unit.anim.frame and not flameCast.finalEmergenceHeld then
			flameCast.finalEmergenceHeld = true
			unit.anim.frame, unit.anim.t = frames, 0
			emerging.anim.name, emerging.anim.frame, emerging.anim.t, emerging.anim.reverse = "death", 1, 0, true

			return
		end

		if not (unit.anim.frame <= 8) or not not flameCast.finalEmergenceHeld then
			emerging._fireSpiritEmerging, emerging._casting, emerging._suppressAttack = nil, false, false
			emerging.anim = {
				frame = 1,
				name = "idle",
				t = 0
			}
		else
			emerging.anim.name, emerging.anim.frame, emerging.anim.t, emerging.anim.reverse = "death", 9 - unit.anim.frame, 0, true
		end
	end

	if unit.anim.frame > (a1 and a1.animations and a1.animations.attack2 and a1.animations.attack2.frames or 10) then
		M.finish(unit)
	end
end

return M
