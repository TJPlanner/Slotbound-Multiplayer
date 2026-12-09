-- Aggregator module for src.ui.screen (5 independent submodules)
if jit then
	jit.off(true, true)
end

local m_layout = require("src.ui.screen.layout")
local m_canvas = require("src.ui.screen.canvas")
local m_preview = require("src.ui.screen.preview")
local m_shake = require("src.ui.screen.shake")
local m_reverse_nudge = require("src.ui.screen.reverse_nudge")

return {
	layout = m_layout,
	canvas = m_canvas,
	preview = m_preview,
	shake = m_shake,
	reverse_nudge = m_reverse_nudge
}
