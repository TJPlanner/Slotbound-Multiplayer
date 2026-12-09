-- Submodule: src.ui.effects.depth_parts

local ruin_tremor = require("src.ui.effects.ruin_tremor")
local arrow_rain = require("src.ui.effects.arrow_rain")
local twilight_barrage = require("src.ui.effects.twilight_barrage")
local chain_spear = require("src.ui.effects.chain_spear")
local spectral_rush = require("src.ui.effects.spectral_rush")

return {
	append = function(a1, a2, a3, a4, a5)
		a3 = ruin_tremor.appendDepthEntries(a1, a2, a3, a4, a5)
		a3 = arrow_rain.appendDepthEntries(a1, a2, a3, a4, a5)
		a3 = chain_spear.appendDepthEntries(a1, a2, a3, a4, a5)
		a3 = spectral_rush.appendDepthEntries(a1, a2, a3, a4, a5)
		a3 = require("src.ui.effects").guardian_sword.appendDepthEntries(a1, a2, a3, a4, a5)
		a3 = require("src.ui.effects").salvation_arrow.appendDepthEntries(a1, a2, a3, a4, a5)
		a3 = require("src.ui.effects").meteor.appendDepthEntries(a1, a2, a3, a4)
		a3 = require("src.ui.effects").guardian_totem.appendDepthEntries(a1, a2, a3, a4)
		a3 = require("src.ui.effects").wasteland_camel.appendDepthEntries(a1, a2, a3, a4)

		return twilight_barrage.appendDepthEntries(a1, a2, a3, a4, a5)
	end
}
