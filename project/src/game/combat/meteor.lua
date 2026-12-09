-- Submodule: src.game.combat.meteor

local heavyweight = require("src.game.combat.heavyweight")
local area_first_hit = require("src.game.combat.area_first_hit")

local M = {
	LANDING_Y_OFFSET = 12,
	FALL_DURATION = 1.3,
	BASE_RADIUS = 75,
	params = function(a1)
		if not a1 or a1.isUndyingSoul then
			return
		end

		for k, v in pairs(a1.imprints or {}) do
			if v and v.id == "meteor" then
				local meteorLevels = require("src.data.constants").imprint.definitions.meteor.levels
				local level = math.max(1, math.min(#meteorLevels, math.floor(tonumber(v.level) or 1)))

				return meteorLevels[level].stats.damageMult, 0.1, meteorLevels[level].stats.icd
			end
		end
	end
}

function M.size(maxhp)
	maxhp = math.max(0, tonumber(maxhp) or 0)

	if maxhp < 500 then
		return 50, 2, "small"
	end

	if maxhp < 1000 then
		return M.BASE_RADIUS, 3, "medium"
	end

	return 100, 4, "large"
end

function M.beginAttack(self, a1)
	if M.params(a1) then
		a1._meteorAttack = {
			wave = self._meteorWave or self
		}
	end
end

function M.onHit(self, unit, target, a1, opts, a2, a3, a4)
	opts = opts or {}

	if not self or not unit or unit.side ~= "ally" or not unit.alive or unit.dying or not heavyweight.isRosterUnit(unit) or unit.isUndyingSoul or unit.isFlameSpirit or unit.isHusk or unit.isWildBeast or unit.isMirror or unit.isWoodenWatchtower or unit.isSoulSplit or unit.summonOwner or unit.cloneOwner or unit._itemOwner or not target or not target.alive or target.dying or not ((tonumber(a1) or 0) > 0) or opts.basicAttack ~= true or opts.noProcs or a2 or a3 or opts.battleSkillDamage or opts.skillDamage or opts.skillAttack or opts.imprintDamage or area_first_hit.blocks(self, unit, target, opts, "meteor") or opts.indirect or opts.dot or opts.damageOverTime or opts.burn or opts.poison or opts.bleed or opts.itemDamage or opts.fromItem or opts.reflected or opts.reflection or opts.combatExperienceReplay or opts.extraHit or opts.additionalHit or unit._inChainProcess or unit._inTransferProcess or unit._inAnnihilationProcess then
		return
	end

	local projectile = opts.projectile

	if projectile and (projectile._branchingBloomHit or projectile.pierce and projectile.pierce._primaryHitDone) then
		return
	end

	local v1, v2, v3 = M.params(unit)

	if not v1 then
		return
	end

	local meteorWave = self._meteorWave or self
	local meteorAttack = opts.meteorAttack or projectile and projectile.meteorAttack or unit._meteorAttack

	meteorAttack = meteorAttack or projectile or opts

	if meteorAttack.wave and meteorAttack.wave ~= meteorWave or meteorAttack._meteorRolled then
		return
	end

	meteorAttack._meteorRolled = true

	local waveTimeAcc = tonumber(self._waveTimeAcc) or 0

	if unit._meteorWave == meteorWave and waveTimeAcc + 1e-09 < (unit._meteorReadyAt or 0) then
		return
	end

	if v2 <= love.math.random() then
		return
	end

	unit._meteorWave, unit._meteorReadyAt = meteorWave, waveTimeAcc + v3

	local maxhp = math.max(0, tonumber(unit.maxhp) or 0)
	local radius, v4, v5 = M.size(maxhp)
	local dmg = math.max(0, tonumber(a4) or tonumber(unit.dmg) or 0)
	local v6 = {
		t = 0,
		x = target.x,
		y = target.y + M.LANDING_Y_OFFSET,
		fallDur = M.FALL_DURATION,
		dmg = math.floor(dmg * v1 + 0.5),
		atk = dmg,
		maxhp = maxhp,
		radius = radius,
		maxTargets = v4,
		size = v5,
		source = unit,
		side = unit.side,
		crossfireAttack = opts.crossfireAttack == true
	}

	self.meteors = self.meteors or {}
	self.meteors[#self.meteors + 1] = v6

	local gRender2 = rawget(_G, "Render2") or package.loaded["src.ui.render2"]

	if gRender2 and gRender2.addMeteorEffect then
		gRender2.addMeteorEffect(v6.x, v6.y, radius)
	end

	return v6
end

function M.impact(bf, unit, fn, fn2)
	local list = {}
	local radius = tonumber(unit.radius) or M.BASE_RADIUS
	local v1 = unit.side == "ally" and bf.enemies or bf.allies

	for i, item in ipairs(v1 or {}) do
		if item.alive and not item.dying and require("src.game.combat").enemy_entry.canBeTargeted(bf, item) and not require("src.game.unit_abilities").dimensional_duel.separated(bf, unit.source, item) then
			local v2 = (item.x or 0) - unit.x
			local v3 = (item.y or 0) - unit.y
			local distSq = v2 * v2 + v3 * v3

			if distSq <= radius * radius then
				list[#list + 1] = {
					unit = item,
					distance = distSq,
					index = i
				}
			end
		end
	end

	table.sort(list, function(a, b)
		if a.distance == b.distance then
			return a.index < b.index
		end

		return a.distance < b.distance
	end)

	for j = 1, math.min(#list, unit.maxTargets or 3) do
		local v4 = {
			noHitShake = true,
			indirect = true,
			skillDamage = false,
			imprintDamage = true,
			explosion = true,
			areaDamage = true,
			battleSkillDamage = false,
			basicAttack = false,
			meteorDamage = true,
			noProcs = true,
			crossfireAttack = unit.crossfireAttack
		}

		if unit.side == "ally" then
			fn(list[j].unit, unit.dmg, unit.source, nil, v4)
		else
			fn2(list[j].unit, unit.dmg, unit.source, v4)
		end
	end
end

function M.update(bf, a1, fn, fn2, a2, fn3)
	local list = {}

	for i, unit in ipairs(bf.meteors or {}) do
		local source = a2 and (not unit.source or not fn3(unit.source))

		unit.t = (unit.t or 0) + (source and 0 or a1)

		if unit.t + 1e-09 >= (unit.fallDur or M.FALL_DURATION) then
			M.impact(bf, unit, fn, fn2)
		else
			list[#list + 1] = unit
		end
	end

	bf.meteors = list
end

return M
