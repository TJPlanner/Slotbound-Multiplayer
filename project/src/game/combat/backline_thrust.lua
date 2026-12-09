-- Submodule: src.game.combat.backline_thrust

local stage6_rift = require("src.game.combat.stage6_rift")

local M = {
	matches = function(a1)
		if not a1 or a1.sym ~= "S" or tonumber(a1.rank) ~= 1 then
			return false
		end

		for i, item in ipairs({
			"subclass",
			"subclassName",
			"subclassKey"
		}) do
			local v1 = a1[item]

			if v1 == "랜서" or v1 == "Lancer" or v1 == "랜서 (Lancer)" then
				return true
			end
		end

		return false
	end
}

local function fn1(snapshot, a1, enemy, fn, distFn)
	if not enemy or not fn(enemy, a1, snapshot) or not distFn(a1, enemy) or not stage6_rift.targetAllowed(snapshot, a1, enemy) then
		return false
	end

	if tonumber(snapshot and (snapshot.stage or snapshot.currentStage)) == 6 then
		local v1 = stage6_rift.entityLane(snapshot, a1)
		local v2 = stage6_rift.entityLane(snapshot, enemy)

		if v1 == nil or v1 ~= v2 then
			return false
		end
	end

	return true
end

local function fn2(bf, a1, a2, fn, distFn, distFn2)
	local v1 = (a2.x or 0) - (a1.x or 0) >= 0 and 1 or -1
	local v2
	local v3
	local v4

	for i, enemy in ipairs(bf.enemies or {}) do
		if enemy ~= a2 and fn1(bf, a1, enemy, fn, distFn2) then
			local v5 = ((enemy.x or 0) - (a2.x or 0)) * v1
			local v6 = distFn(a1, enemy)

			if v5 >= 2 and v6 <= 25600 and (not v2 or v5 < v3 or v5 == v3 and v6 < v4) then
				v2, v3, v4 = enemy, v5, v6
			end
		end
	end

	return v2
end

function M.select(bf, a1, fn, distFn, distFn2, distFn3)
	if not M.matches(a1) or not bf or not bf.enemies then
		if a1 then
			a1._backlineThrustFront, a1._backlineThrustTarget = nil
		end

		return nil, nil
	end

	local backlineThrustTarget = a1._backlineThrustTarget

	if backlineThrustTarget and fn1(bf, a1, backlineThrustTarget, fn, distFn3) and distFn(a1, backlineThrustTarget) <= 25600 then
		return a1._backlineThrustFront, backlineThrustTarget
	end

	a1._backlineThrustFront, a1._backlineThrustTarget = nil

	local v1
	local v2

	for i, enemy in ipairs(bf.enemies) do
		if fn1(bf, a1, enemy, fn, distFn3) and distFn2(a1, enemy) then
			local v3 = distFn(a1, enemy)

			if v3 <= 3600 and (not v1 or v3 < v2) then
				v1, v2 = enemy, v3
			end
		end
	end

	if not v1 then
		return nil, nil
	end

	local v4 = fn2(bf, a1, v1, fn, distFn, distFn3)

	if v4 then
		a1._backlineThrustFront, a1._backlineThrustTarget = v1, v4
	end

	return v1, v4
end

return M
