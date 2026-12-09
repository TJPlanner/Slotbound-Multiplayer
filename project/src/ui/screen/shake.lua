-- Submodule: src.ui.screen.shake

return {
	enabled = function()
		local gUi = rawget(_G, "ui")
		local valType = type(gUi) == "table" and gUi.menuSettings

		return type(valType) ~= "table" or valType.screenShake ~= false
	end
}
