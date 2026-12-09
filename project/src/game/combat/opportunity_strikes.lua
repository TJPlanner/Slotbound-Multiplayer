-- Submodule: src.game.combat.opportunity_strikes

local combat_experience = require("src.game.combat.combat_experience")

local M = {
	hasDebuff = function(a1, a2)
		return require("src.game.unit_abilities").debuffs.has(a2)
	end
}

function M.basicDamage(a1, target, damage, target2, opts)
	if not target or target.side ~= "enemy" or not opts or opts.basicAttack ~= true or opts.battleSkillDamage or opts.skillDamage or opts.skillAttack or opts.skillBig or opts.dot or opts.poison or opts.burn or opts.bleed or opts.damageOverTime or opts.indirect or opts.imprintDamage or opts.reflected or opts.reflection or opts.combatExperienceReplay then
		return damage
	end

	target2 = combat_experience.directSource(a1, target2, opts)

	if not target2 or target2._itemOwner or target2.isFlameSpirit or target2.isHusk or not require("src.data.randomoption").canBasicAttack(target2) then
		return damage
	end

	for i, opt in ipairs(target2.randomOptions or target2.randomOption and {
		target2.randomOption
	} or {}) do
		if tostring(opt.id) == "27" then
			local value = tonumber(tostring(opt.variant and opt.variant.value or ""):match("([%d%.]+)"))

			if value and M.hasDebuff(a1, target) then
				return damage * (1 + value / 100)
			end

			break
		end
	end

	return damage
end

return M
