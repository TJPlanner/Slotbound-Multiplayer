-- Aggregator module for src.ui.flow (11 independent submodules)
if jit then
	jit.off(true, true)
end

local m_core_select = require("src.ui.flow.core_select")
local m_edition_notice = require("src.ui.flow.edition_notice")
local m_startup_splash = require("src.ui.flow.startup_splash")
local m_abyss_doors = require("src.ui.flow.abyss_doors")
local m_awakening = require("src.ui.flow.awakening")
local m_sandbox_slot = require("src.ui.flow.sandbox_slot")
local m_machine_select = require("src.ui.flow.machine_select")
local m_mode_select = require("src.ui.flow.mode_select")
local m_blast_assist = require("src.ui.flow.blast_assist")
local m_echo_shell = require("src.ui.flow.echo_shell")
local m_stove_notice = require("src.ui.flow.stove_notice")

return {
	stove_notice = m_stove_notice,
	sandbox_slot = m_sandbox_slot,
	machine_select = m_machine_select,
	mode_select = m_mode_select,
	blast_assist = m_blast_assist,
	awakening = m_awakening,
	abyss_doors = m_abyss_doors,
	core_select = m_core_select,
	echo_shell = m_echo_shell,
	edition_notice = m_edition_notice,
	startup_splash = m_startup_splash
}
