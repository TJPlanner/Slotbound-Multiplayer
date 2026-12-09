-- Submodule: src.game.combat.skyward_strike

local area_first_hit = require("src.game.combat.area_first_hit")

local M = {
	RADIUS = 60,
	EXTRA = 3,
	REST = 3,
	HEIGHT = 26,
	params = function(a1)
		if not a1 or a1.isUndyingSoul then
			return
		end

		for k, v in pairs(a1.imprints or {}) do
			if type(v) == "table" and v.id == "skyward_strike" then
				local skywardStrikeLevels = require("src.data.constants").imprint.definitions.skyward_strike.levels
				local stats = skywardStrikeLevels[math.max(1, math.min(#skywardStrikeLevels, math.floor(tonumber(v.level) or 1)))].stats

				return stats.chance, stats.airDur, stats.damageMult, stats.icd
			end
		end
	end,
	liftable = function(a1)
		return a1 ~= nil and not a1.isBoss and not a1.isFinalBoss and not a1.finalBoss and not a1.isCrystalGuardWall and not a1.isStructure and not a1.ccImmune and not a1.controlImmune
	end
}

function M.onHit(bf, unit, target, a1, opts, a2, a3, a4)
	opts = opts or {}

	if not bf or not unit or not unit.alive or unit.dying or not target or target.side ~= "enemy" or not target.alive or target.dying or not ((tonumber(target.hp) or 0) > 0) or not ((tonumber(a1) or 0) > 0) or opts.basicAttack ~= true or opts.noProcs or a2 or a3 or opts.battleSkillDamage or opts.skillDamage or opts.skillAttack or opts.imprintDamage or area_first_hit.blocks(bf, unit, target, opts, "skyward_strike") or opts.indirect or opts.dot or opts.damageOverTime or opts.burn or opts.poison or opts.bleed or opts.itemDamage or opts.fromItem or opts.reflected or opts.reflection or opts.combatExperienceReplay or unit._inChainProcess or unit._inTransferProcess or unit._inAnnihilationProcess then
		return false
	end

	local projectile = opts.projectile

	if projectile and projectile.pierce and projectile.pierce._primaryHitDone then
		return false
	end

	if (tonumber(bf.timeStopT) or 0) > 0 or not M.liftable(target) then
		return false
	end

	local v1, v2, v3, v4 = M.params(unit)

	if not v1 or rawget(target, "_skyward") then
		return false
	end

	local waveTimeAcc = tonumber(bf._waveTimeAcc) or 0
	local skywardWave = bf._skywardWave or bf

	if target._skywardRestWave == skywardWave and waveTimeAcc + 1e-09 < (target._skywardRestUntil or 0) then
		return false
	end

	local skywardHeld = unit._skywardHeld

	if skywardHeld and rawget(skywardHeld, "_skyward") and skywardHeld.alive and not skywardHeld.dying then
		return false
	end

	if unit._skywardWave == skywardWave and waveTimeAcc + 1e-09 < (unit._skywardReadyAt or 0) then
		return false
	end

	if v1 <= love.math.random() then
		return false
	end

	unit._skywardWave, unit._skywardReadyAt, unit._skywardHeld = skywardWave, waveTimeAcc + v4, target

	local dmg = math.max(0, tonumber(a4) or tonumber(unit.dmg) or 0)
	local v5 = {
		t = 0,
		dur = v2,
		x = target.x,
		y = target.y,
		source = unit,
		wave = skywardWave,
		dmg = math.floor(dmg * v3 + 0.5)
	}

	rawset(target, "_skyward", v5)

	target.stunT = math.max(tonumber(target.stunT) or 0, v2)
	target.fearT, target._kb, target._posLerp = nil
	bf._skywardAir = bf._skywardAir or {}

	table.insert(bf._skywardAir, target)

	local gRender2 = rawget(_G, "Render2") or package.loaded["src.ui.render2"]

	if gRender2 and gRender2.addSkywardEffect then
		gRender2.addSkywardEffect(target, v5)
	end

	return true
end

M.PEAK = 0.54

function M.arc(a1)
	a1 = math.max(0, math.min(1, a1))

	if a1 < M.PEAK then
		local v1 = 1 - a1 / M.PEAK

		return 1 - v1 * v1
	end

	local v2 = (a1 - M.PEAK) / (1 - M.PEAK)

	return 1 - v2 * v2
end

function M.lift(a1, a2)
	local v1 = a1 and rawget(a1, "_skyward")

	if not v1 then
		return 0
	end

	v1.drawScale = a2 or 1

	return M.HEIGHT * (a2 or 1) * M.arc((tonumber(v1.t) or 0) / math.max(0.05, tonumber(v1.dur) or 0.8))
end

function M.land(bf, a1, a2, fn)
	rawset(a1, "_skyward", nil)

	a2.landed = true
	a1._skywardRestWave, a1._skywardRestUntil = a2.wave, (tonumber(bf._waveTimeAcc) or 0) + M.REST

	if a2.source and a2.source._skywardHeld == a1 then
		a2.source._skywardHeld = nil
	end

	local list = {}

	for i, enemy in ipairs(bf.enemies or {}) do
		if enemy ~= a1 and enemy.alive and not enemy.dying and (tonumber(enemy.hp) or 0) > 0 and require("src.game.combat").enemy_entry.canBeTargeted(bf, enemy) and not require("src.game.unit_abilities").dimensional_duel.separated(bf, a2.source, enemy) then
			local v1 = (enemy.x or 0) - a2.x
			local v2 = (enemy.y or 0) - a2.y
			local distSq = v1 * v1 + v2 * v2

			if distSq <= M.RADIUS * M.RADIUS then
				list[#list + 1] = {
					unit = enemy,
					d = distSq,
					index = i
				}
			end
		end
	end

	table.sort(list, function(a, b)
		if a.d == b.d then
			return a.index < b.index
		end

		return a.d < b.d
	end)

	local v3 = {
		a1
	}

	for j = 1, math.min(#list, M.EXTRA) do
		v3[#v3 + 1] = list[j].unit
	end

	a2.hits = #v3

	for k, item in ipairs(v3) do
		fn(item, a2.dmg, a2.source, nil, {
			skillDamage = false,
			skywardDamage = true,
			indirect = true,
			battleSkillDamage = false,
			basicAttack = false,
			imprintDamage = true,
			noProcs = true,
			areaDamage = true
		})
	end
end

function M.update(bf, a1, fn, a2)
	local skywardAir = bf and bf._skywardAir

	if not skywardAir or #skywardAir == 0 then
		return
	end

	local list = {}

	for i, item in ipairs(skywardAir) do
		local v1 = rawget(item, "_skyward")

		if v1 then
			if item.alive and not item.dying and not ((tonumber(item.hp) or 0) <= 0) then
				item.x, item.y = v1.x, v1.y
				item._kb, item._posLerp, item._chainSpearDrag = nil

				if not a2 then
					v1.t = v1.t + (a1 or 0)
				end

				if v1.t + 1e-09 >= v1.dur then
					M.land(bf, item, v1, fn)
				else
					list[#list + 1] = item
				end
			else
				v1.cancelled = true

				rawset(item, "_skyward", nil)

				if v1.source and v1.source._skywardHeld == item then
					v1.source._skywardHeld = nil
				end
			end
		end
	end

	bf._skywardAir = list
end

return M
