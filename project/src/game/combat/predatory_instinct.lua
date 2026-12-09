-- Submodule: src.game.combat.predatory_instinct

local M = {
	has = function(unit)
		if not require("src.data.randomoption").canBasicAttack(unit) or unit.side ~= "ally" then
			return false
		end

		for i, opt in ipairs(unit.randomOptions or unit.randomOption and {
			unit.randomOption
		} or {}) do
			if tostring(opt.id) == "25" then
				return true
			end
		end

		return false
	end,
	choose = function(a1, a2, a3, distFn)
		local function fn1(a4, a5)
			local v1
			local v2
			local v3

			for i, item in ipairs(a2) do
				if (a5 or not a3 or item ~= a3.last) and (a4 or not a3 or not a3.visited[item]) then
					local hp = tonumber(item.hp) or math.huge
					local v4 = distFn and distFn(a1, item) or ((item.x or 0) - (a1.x or 0))^2 + ((item.y or 0) - (a1.y or 0))^2

					if not v1 or hp < v2 or hp == v2 and v4 < v3 then
						v1, v2, v3 = item, hp, v4
					end
				end
			end

			return v1
		end

		return fn1(false, false) or fn1(true, false) or fn1(true, true)
	end
}

function M.select(bf, a1, fn, a2, a3)
	if not M.has(a1) then
		return nil
	end

	if a2 then
		return fn(a2) and a2 or nil
	end

	local list = {}

	for i, enemy in ipairs(bf.enemies or {}) do
		if fn(enemy) then
			list[#list + 1] = enemy
		end
	end

	return M.choose(a1, list, a1.role == "archer" and a1._scatterScope or nil, a3)
end

return M
