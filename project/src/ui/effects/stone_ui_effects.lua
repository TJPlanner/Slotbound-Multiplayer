-- Submodule: src.ui.effects.stone_ui_effects

return {
	stone_tooltip = {
		appear = function(a1, a2, a3)
			a1._stoneTipAnim = a1._stoneTipAnim or {}

			return require("src.ui.widgets").panel_hover_motion.appear(a1._stoneTipAnim, a2, a3)
		end,
		clear = function(a1)
			if a1 then
				a1._stoneTipAnim = nil
			end
		end,
		placeY = function(a1, a2, a3, a4)
			return math.max(2, math.min(a3 - a2 - 2, a1 + a4))
		end
	}
}
