-- Submodule: src.game.enemy_skills.basic_attack_frames

local M = {}
local s1 = {
	["Space Assassin"] = 5,
	["수정 근위병 (Crystal Guard)"] = 4,
	["파멸 드래곤"] = 5,
	["Doom Dragon"] = 5,
	["Dark Lord"] = 6,
	["Twin Star Lords 2"] = 3,
	["쌍성 군주 (Twin Star Lords)"] = 3,
	["쌍성 군주"] = 3,
	["Twin Star Lords"] = 3,
	["Crystal Guard"] = 4,
	["우주 기병 (Space Cavalry)"] = 5,
	["우주 기병"] = 5,
	["Space Cavalry"] = 5,
	["수정 근위병"] = 4,
	["파멸 드래곤 (Doom Dragon)"] = 5,
	["우주 수호자 (Space Guardian)"] = 5,
	["우주 수호자"] = 5,
	["Space Guardian"] = 5,
	["우주 기사 (Space Knight)"] = 5,
	["우주 기사"] = 5,
	["Space Knight"] = 5,
	["별빛 성기사 (Starlight Paladin)"] = 5,
	["별빛 성기사"] = 5,
	["Starlight Paladin"] = 5,
	["마왕 (Demon Lord)"] = 4,
	마왕 = 4,
	["Demon Lord"] = 4,
	["해골 드래곤 (Skeleton Dragon)"] = 4,
	["해골 드래곤"] = 4,
	["Skeleton Dragon"] = 4,
	["암흑 군주 (Dark Lord)"] = 6,
	["암흑 군주"] = 6,
	["우주 암살자 (Space Assassin)"] = 5,
	["우주 암살자"] = 5
}
local s2 = {
	["Crescent Raider"] = {
		attack = 3,
		attack2 = 4
	},
	["초승달 약탈자"] = {
		attack = 3,
		attack2 = 4
	},
	["초승달 약탈자 (Crescent Raider)"] = {
		attack = 3,
		attack2 = 4
	}
}

local function fn1(unit)
	if not unit then
		return nil
	end

	return s2[unit.kind] or s2[unit.skin]
end

function M.get(unit)
	if not unit then
		return nil
	end

	return s1[unit.kind] or s1[unit.skin]
end

function M.hasAlternating(unit)
	return fn1(unit) ~= nil
end

function M.takeAlternating(unit)
	local v1 = fn1(unit)

	if not v1 then
		return nil
	end

	local v2 = unit._enemyBasicLastAttackAnim == "attack" and "attack2" or "attack"

	unit._enemyBasicLastAttackAnim = v2

	return v1[v2], v2
end

return M
