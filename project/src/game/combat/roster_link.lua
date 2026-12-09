-- Submodule: src.game.combat.roster_link

return {
	of = function(bf, a1)
		local rosterUnits = bf and bf.rosterUnits

		if not a1 or not rosterUnits then
			return nil
		end

		local rosterIndex = tonumber(a1.rosterIndex)
		local v1 = rosterIndex and rosterUnits[rosterIndex] or nil

		if v1 and (v1 == a1 or v1.allyRef == a1) then
			return v1
		end

		for i, rosterUnit in ipairs(rosterUnits) do
			if rosterUnit == a1 or rosterUnit.allyRef == a1 then
				return rosterUnit
			end
		end

		return v1
	end
}
