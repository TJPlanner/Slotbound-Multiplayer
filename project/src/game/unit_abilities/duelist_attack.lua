-- Submodule: src.game.unit_abilities.duelist_attack

local M = {}
local s1 = {
	["소울리퍼 (Soul Reaper)"] = 4,
	["Soul Reaper"] = 4,
	소울리퍼 = 4,
	["리퍼 (Reaper)"] = 4,
	Reaper = 4,
	리퍼 = 4,
	["레버넌트 (Revenant)"] = 5,
	Revenant = 5,
	레버넌트 = 5,
	["타이탄 (Titan)"] = 5,
	Titan = 5,
	타이탄 = 5,
	CrownRevenant = 5,
	["스펙터 (Specter)"] = 5,
	Specter = 5,
	스펙터 = 5,
	LegendarySpecter = 5,
	["셰이드 (Shade)"] = 4,
	Shade = 4,
	셰이드 = 4,
	["파멸의 천사 (Angel of Ruin)"] = 3,
	["Angel of Ruin"] = 3,
	["파멸의 천사"] = 3,
	["타락천사 (Fallen Angel)"] = 3,
	["Fallen Angel"] = 3,
	타락천사 = 3,
	["도미니온 (Dominion)"] = 3,
	Dominion = 3,
	도미니온 = 3,
	["대천사 (Archangel)"] = 3,
	Archangel = 3,
	대천사 = 3,
	["천사 (Angel)"] = 3,
	Angel = 3,
	천사 = 3
}
local s2 = {
	Reaper = true,
	리퍼 = true,
	["소울리퍼 (Soul Reaper)"] = true,
	["Soul Reaper"] = true,
	소울리퍼 = true,
	["리퍼 (Reaper)"] = true
}

function M.isAlternating(unit)
	return unit ~= nil and unit.sym == "D" and (s2[unit.subclass] or s2[unit.subclassName] or s2[unit.subclassKey]) == true
end

function M.isBasicAttackAnimation(unit)
	local pendingDuelistHit = unit and unit._pendingDuelistHit

	return pendingDuelistHit ~= nil and pendingDuelistHit.basicAttack == true and not pendingDuelistHit.skillDamage and unit.anim ~= nil and (unit.anim.name == "attack" or M.isAlternating(unit) and unit.anim.name == "attack2")
end

function M.chooseBasicAnimation(unit, a1)
	local pendingDuelistHit = unit and unit._pendingDuelistHit

	if not M.isAlternating(unit) or not pendingDuelistHit or pendingDuelistHit.basicAttack ~= true or pendingDuelistHit.skillDamage then
		return a1
	end

	local v1 = unit._lastReaperBasicAnimation == "attack" and "attack2" or "attack"

	unit._lastReaperBasicAnimation = v1
	pendingDuelistHit.anim = v1

	return v1
end

function M.hitFrame(unit)
	if unit and unit.sym == "D" then
		return s1[unit.subclass] or s1[unit.subclassName] or s1[unit.subclassKey]
	end
end

function M.holdAttackFrame(unit)
	local v1 = M.hitFrame(unit)

	if v1 and M.isBasicAttackAnimation(unit) and v1 < unit.anim.frame then
		unit.anim.frame, unit.anim.t = v1, 0
	end
end

return M
