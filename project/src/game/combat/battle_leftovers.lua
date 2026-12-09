-- Submodule: src.game.combat.battle_leftovers

return {
	endBattle = function(bf)
		if not bf then
			return
		end

		local vfx = bf.vfx or {}

		bf.vfx = vfx

		for i, item in ipairs(bf.vfxList or {}) do
			vfx[#vfx + 1] = item
		end

		bf.vfxList = {}

		for j, item2 in ipairs(vfx) do
			if not ((tonumber(item2.dur) or 0) < math.huge) then
				item2.finished = true
			end

			item2._lastBattle = true
		end

		bf._venomMawPools, bf._venomMawGlobs, bf._venomMawImpacts = nil
		bf._darkLordFearStrikeWaves = nil
	end,
	beginBattle = function(bf)
		if not bf then
			return
		end

		local list = {}

		for i, item in ipairs(bf.vfx or {}) do
			if not item._lastBattle and not item.finished then
				list[#list + 1] = item
			end
		end

		bf.vfx = list
	end,
	coolBoilingMarsh = function(a1)
		if not a1 then
			return
		end

		for i, item in ipairs({
			a1._stage4PuddleLayout or {},
			a1._stage4TemporaryPuddles or {}
		}) do
			for j, item2 in ipairs(item) do
				if type(item2) == "table" then
					item2._dragonkinBoilingT, item2._dragonkinBoilingDur, item2._dragonkinBoilingAge = nil
					item2._dragonkinBoilingSerial, item2._dragonkinBoilingOwner = nil
				end
			end
		end

		a1._dragonkinBoilingActive = nil
	end
}
