-- Submodule: src.game.combat.area_first_hit

return {
	blocks = function(a1, a2, target, a3, a4)
		if not a3.area_damage and not a3.areaDamage and not a3.aoe and not a3.explosion then
			return false
		end

		if type(a2) ~= "table" or target == nil then
			return true
		end

		local battleClock = tonumber(a1 and a1._battleClock) or 0
		local areaFirstHit = a2._areaFirstHit

		if not areaFirstHit then
			areaFirstHit = {}
			a2._areaFirstHit = areaFirstHit
		end

		local v1 = areaFirstHit[a4]

		if v1 and v1.at == battleClock then
			return v1.target ~= target
		end

		if v1 then
			v1.at, v1.target = battleClock, target
		else
			areaFirstHit[a4] = {
				at = battleClock,
				target = target
			}
		end

		return false
	end
}
