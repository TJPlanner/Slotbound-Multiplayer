-- Submodule: src.game.combat.dreambound_flesh

local M = {}
local s1 = {
	["Beast Cavalry"] = true,
	환수기병 = true,
	["환수기병 (Beast Cavalry)"] = true
}

function M.matches(unit)
	if not unit or unit.side ~= "ally" or unit.sym ~= "H" or tonumber(unit.rank or unit.star or 1) ~= 1 or unit.isSummon or unit.isShadowMinion or unit.isUndyingSoul then
		return false
	end

	for i, item in ipairs({
		"subclass",
		"subclassName",
		"subclassKey"
	}) do
		if s1[unit[item]] then
			return true
		end
	end

	return false
end

function M.direct(unit, a1, opts)
	opts = opts or {}

	if a1 == unit or a1 and (a1.isPoison or a1.isFirebreatherBurn or a1.isDragonkinBurn or a1.isDamageOverTime or a1.isReflection or a1.reflected) then
		return false
	end

	return not opts.dot and not opts.poison and not opts.burn and not opts.bleed and not opts.damageOverTime and not opts.selfDamage and not opts.hpCost and not opts.hpLoss and not opts.healthCost and not opts.indirect and opts.directDamage ~= false and not opts.reflected and not opts.reflection and not opts.resolvedDamage and not opts.combatExperienceReplay and not opts.factionAbyssShared and not opts.sharedDamage and not opts.damageShared
end

function M.split(self, unit, a1, a2, opts)
	if not self or self.mode ~= "battle" or not M.matches(unit) or not unit.alive or unit.dying or not ((unit.hp or 0) > 0) or not ((a1 or 0) > 0) or not M.direct(unit, a2, opts) then
		return a1
	end

	local amount = a1 * 0.5

	self._dreamboundFlesh = self._dreamboundFlesh or {}

	table.insert(self._dreamboundFlesh, {
		unit = unit,
		amount = amount,
		due = (self._dreamboundFleshTime or 0) + 2
	})

	return amount
end

function M.clear(self)
	if self then
		self._dreamboundFlesh, self._dreamboundFleshTime = nil
	end
end

function M.update(self, a1, fn)
	if not self then
		return
	end

	if self.mode ~= "battle" then
		M.clear(self)

		return
	end

	local v1 = (self._dreamboundFleshTime or 0) + math.max(0, tonumber(a1) or 0)

	self._dreamboundFleshTime = v1

	local dreamboundFlesh = self._dreamboundFlesh

	if not dreamboundFlesh then
		return
	end

	local v2 = 1

	while v2 <= #dreamboundFlesh do
		local v3 = dreamboundFlesh[v2]
		local unit = v3.unit

		if not unit or not unit.alive or unit.dying or (unit.hp or 0) <= 0 then
			table.remove(dreamboundFlesh, v2)
		elseif v1 + 1e-09 >= v3.due then
			table.remove(dreamboundFlesh, v2)
			require("src.game.combat").battle_meter.hit(unit, unit.hp, v3.amount)

			unit.hp = (unit.hp or 0) - v3.amount
			unit._factionShieldLastHP, unit._factionForestLastHP = unit.hp, unit.hp

			if unit._escapeCloakLastHP ~= nil then
				unit._escapeCloakLastHP = unit.hp
			end

			if unit._holyGuardLastHP ~= nil then
				unit._holyGuardLastHP = unit.hp
			end

			if unit._holyBarrierShield then
				unit._holyBarrierShield.lastHP = unit.hp
			end

			require("src.game.unit_abilities").guardian_oath.recordHP(unit)

			if unit.hp <= 0 and fn then
				fn(unit)
			end
		else
			v2 = v2 + 1
		end
	end

	if #dreamboundFlesh == 0 then
		self._dreamboundFlesh = nil
	end
end

return M
