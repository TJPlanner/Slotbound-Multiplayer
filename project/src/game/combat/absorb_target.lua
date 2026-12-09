-- Submodule: src.game.combat.absorb_target

local M = {
	STICKY_PX = 8,
	candidates = function(bf, a1, a2)
		local list = {}

		if not bf or not a1 or not a2 or not bf.areRosterSpritesTouching then
			return list
		end

		local gTutorial = rawget(_G, "Tutorial")
		local v1 = gTutorial and gTutorial.isAllowedAbsorbPair and (gTutorial.isAbsorbDragStep and gTutorial.isAbsorbDragStep() or gTutorial.isFreeAbsorbStep and gTutorial.isFreeAbsorbStep())
		local rosterSymbols = bf.rosterSymbols or {}

		for i, rosterUnit in ipairs(bf.rosterUnits or {}) do
			local rosterSymbol = rosterSymbols[i]

			if rosterUnit and rosterUnit ~= a1 and not rosterUnit.isShadowMinion and rosterSymbol and (not v1 or gTutorial.isAllowedAbsorbPair(a1, rosterUnit)) and bf:areRosterSpritesTouching(a1, a2, rosterUnit, rosterSymbol) then
				list[#list + 1] = {
					ref = rosterUnit,
					sym = rosterSymbol,
					idx = i
				}
			end
		end

		return list
	end
}

function M.pick(bf, a1, a2, a3, a4, a5)
	local candidates = M.candidates(bf, a1, a2)

	if #candidates == 0 then
		return nil
	end

	a3, a4 = a3 or a1.x or 0, a4 or a1.y or 0

	local list = {}
	local v1
	local v2

	for i, candidate in ipairs(candidates) do
		local v3 = false
		local v4
		local v5

		if bf.rosterSpriteHit then
			v3, v4, v5 = bf:rosterSpriteHit(candidate.ref, candidate.sym, a3, a4)
		end

		local v6

		v6, v5 = v4 or candidate.ref.x or 0, v5 or candidate.ref.y or 0
		candidate.d = math.sqrt((a3 - v6)^2 + (a4 - v5)^2)

		if v3 then
			list[#list + 1] = candidate
		end

		if candidate.ref == a5 then
			v1 = candidate
		end

		if not v2 or candidate.d < v2.d then
			v2 = candidate
		end
	end

	if #list > 0 then
		for j, item in ipairs(list) do
			if item == v1 then
				return item
			end
		end

		table.sort(list, function(a, b)
			local v7 = a.ref.y or 0
			local v8 = b.ref.y or 0

			if v7 ~= v8 then
				return v8 < v7
			end

			return a.idx > b.idx
		end)

		return list[1]
	end

	if v1 and v1.d - v2.d < M.STICKY_PX then
		return v1
	end

	return v2
end

function M.aim(bf, a1, a2, a3, a4)
	local absorbAim = bf._absorbAim
	local v1 = absorbAim and absorbAim.held == a1 and absorbAim.ref or nil
	local v2 = M.pick(bf, a1, a2, a3, a4, v1)

	if not absorbAim then
		absorbAim = {}
		bf._absorbAim = absorbAim
	end

	absorbAim.held, absorbAim.px, absorbAim.py = a1, a3, a4
	absorbAim.ref, absorbAim.sym, absorbAim.idx = v2 and v2.ref, v2 and v2.sym, v2 and v2.idx

	return v2
end

function M.resolve(bf, a1, a2)
	local absorbAim = bf._absorbAim

	bf._absorbAim = nil

	local v1 = a1.x
	local v2 = a1.y

	if absorbAim and absorbAim.held == a1 then
		if not absorbAim.ref then
			return nil
		end

		for i, rosterUnit in ipairs(bf.rosterUnits or {}) do
			if rosterUnit == absorbAim.ref then
				return rosterUnit, i
			end
		end

		v1, v2 = absorbAim.px, absorbAim.py
	end

	local v3 = M.pick(bf, a1, a2, v1, v2)

	if v3 then
		return v3.ref, v3.idx
	end

	return nil
end

return M
