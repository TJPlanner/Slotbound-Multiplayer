-- Submodule: src.game.combat.shadow_army

local M = {}

local function fn1(unit)
	if not unit or not unit.alive or unit.isShadowMinion or unit.isUndyingSoul or not not unit.undyingSoulRising then
		return false
	end

	if unit.dying and not unit.reviving and not unit._salvation then
		return false
	end

	for k, v in pairs(unit.imprints or {}) do
		if v and v.id == "overlord" then
			return true
		end
	end

	return false
end

function M.hasOverlord(bf)
	for i, unit in ipairs(bf and bf.allies or {}) do
		if fn1(unit) then
			return true
		end
	end

	return false
end

function M.update(bf, fn)
	if not bf or bf.mode ~= "battle" or not fn then
		return
	end

	local v1

	for i, ally in ipairs(bf.allies or {}) do
		if ally.isShadowMinion and ally.alive and not ally.dying then
			v1 = v1 or {}
			v1[#v1 + 1] = ally
		end
	end

	if not v1 or M.hasOverlord(bf) then
		return
	end

	for j, item in ipairs(v1) do
		fn(item)
	end
end

return M
