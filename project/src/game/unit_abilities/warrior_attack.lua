-- Submodule: src.game.unit_abilities.warrior_attack

local M = {}
local s1 = {
	슬레이어 = 4,
	["성배기사 (Grail Knight)"] = 3,
	["Grail Knight"] = 3,
	성배기사 = 3,
	["팬텀 (Phantom)"] = 4,
	Phantom = 4,
	팬텀 = 4,
	["백기사 (White Knight)"] = 3,
	["White Knight"] = 3,
	백기사 = 3,
	["듀라한 (Dullahan)"] = 4,
	Dullahan = 4,
	듀라한 = 4,
	["슬레이어 (Slayer)"] = 4,
	Slayer = 4
}

function M.hitFrame(unit)
	if unit and unit.sym == "W" then
		return s1[unit.subclass] or s1[unit.subclassName] or s1[unit.subclassKey]
	end
end

function M.holdAttackFrame(unit)
	local pendingWarriorHit = unit and unit._pendingWarriorHit
	local v1 = M.hitFrame(unit)

	if v1 and pendingWarriorHit and pendingWarriorHit.basicAttack == true and not pendingWarriorHit.skillDamage and unit.anim and unit.anim.name == "attack" and v1 < unit.anim.frame then
		unit.anim.frame, unit.anim.t = v1, 0
	end
end

return M
