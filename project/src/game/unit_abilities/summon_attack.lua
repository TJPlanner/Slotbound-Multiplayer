-- Submodule: src.game.unit_abilities.summon_attack

local M = {}
local s1 = {
	부패자 = 2,
	["언데드 거한 (Undead Brute)"] = 4,
	망자 = 2,
	Rotter = 2,
	["Undead Brute"] = 4,
	Undead = 2,
	["망자 도살자 (Undead Butcher)"] = 4,
	["망자 검병 (Undead Swordman)"] = 3,
	["언데드 흉물 (Undead Abomination)"] = 4,
	["Undead Swordman"] = 3,
	["망자 검병"] = 3,
	["Undead Butcher"] = 4,
	["망자 도살자"] = 4,
	["Undead Abomination"] = 4,
	["언데드 흉물"] = 4,
	["부패자 (Rotter)"] = 2,
	["언데드 거한"] = 4,
	["망자 (Undead)"] = 2
}

function M.hitFrame(unit)
	if not unit then
		return
	end

	for i, item in ipairs({
		"sym",
		"skin",
		"subclass",
		"subclassName",
		"subclassKey"
	}) do
		local v1 = s1[unit[item]]

		if v1 then
			return v1
		end
	end
end

function M.holdAttackFrame(unit)
	local v1 = M.hitFrame(unit)

	if v1 and unit._pendingSummonHit and unit.anim and unit.anim.name == "attack" and v1 < unit.anim.frame then
		unit.anim.frame, unit.anim.t = v1, 0
	end
end

function M.onAnimation(a1, unit, fn, fn2)
	local pendingSummonHit = unit and unit._pendingSummonHit

	if not pendingSummonHit then
		return
	end

	if not unit.alive or unit.dying or not unit.anim or unit.anim.name ~= "attack" then
		unit._pendingSummonHit = nil

		return
	end

	local v1 = M.hitFrame(unit)

	if not v1 or v1 > (unit.anim.frame or 1) then
		return
	end

	unit._pendingSummonHit = nil

	local target = pendingSummonHit.target

	if target and fn(target, unit, a1) and require("src.game.awakening").basicContact(a1, unit, target) then
		fn2(target, pendingSummonHit.dmg or unit.dmg or 5, unit, nil, {
			battleSkillDamage = pendingSummonHit.skillDamage == true,
			awakeningAction = pendingSummonHit.awakeningAction,
			crossfireAttack = pendingSummonHit.crossfireAttack,
			basicAttack = pendingSummonHit.basicAttack == true
		})
	end
end

return M
