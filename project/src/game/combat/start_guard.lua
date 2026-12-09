-- Submodule: src.game.combat.start_guard

local M = {
	canPrepare = function(bf)
		if not bf or bf.gameOver or bf.mode == "battle" or bf.wave and bf.wave.active then
			return false
		end

		if bf.classSelect or bf.imprintModal or bf._imprintModalResolve then
			return false
		end

		for k, v in pairs(bf.rosterUnits or {}) do
			if v and v.needsClassSelect == true then
				return false
			end
		end

		for k2, v2 in pairs(bf.rosterSpawnMeta or {}) do
			if v2 and v2.needsClassSelect == true then
				return false
			end
		end

		return true
	end,
	awakeningWaits = function(bf)
		local Awakening = require("src.game.awakening")

		for k, v in pairs(bf.rosterUnits or {}) do
			if v and Awakening.available(bf, v) then
				return true
			end
		end

		return false
	end
}

function M.canStart(self)
	return M.canPrepare(self) and not require("src.ui.flow").core_select.hasPending(self.ui) and not M.awakeningWaits(self)
end

function M.claim(a1)
	return M.canStart(a1)
end

return M
