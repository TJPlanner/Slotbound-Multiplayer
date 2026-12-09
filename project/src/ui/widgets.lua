-- Aggregator module for src.ui.widgets (27 independent submodules)
if jit then
	jit.off(true, true)
end

local m_shadow = require("src.ui.widgets.shadow")
local m_progress_bar = require("src.ui.widgets.progress_bar")
local m_count_impact = require("src.ui.widgets.count_impact")
local m_popup_text = require("src.ui.widgets.popup_text")
local m_core_inventory_hit = require("src.ui.widgets.core_inventory_hit")
local m_fps_counter = require("src.ui.widgets.fps_counter")
local m_sprite_anchor = require("src.ui.widgets.sprite_anchor")
local m_sprite_mask = require("src.ui.widgets.sprite_mask")
local m_core_rim = require("src.ui.widgets.core_rim")
local m_faction_badge = require("src.ui.widgets.faction_badge")
local m_smooth_scroll = require("src.ui.widgets.smooth_scroll")
local m_scrolling_text = require("src.ui.widgets.scrolling_text")
local m_item_target_badge = require("src.ui.widgets.item_target_badge")
local m_vertical_gradient = require("src.ui.widgets.vertical_gradient")
local m_text_wrap = require("src.ui.widgets.text_wrap")
local m_text_color = require("src.ui.widgets.text_color")
local m_item_panel_style = require("src.ui.widgets.item_panel_style")
local m_unit_name_sweep = require("src.ui.widgets.unit_name_sweep")
local m_awakening_star = require("src.ui.widgets.awakening_star")
local m_panel_hover_motion = require("src.ui.widgets.panel_hover_motion")
local m_shop_funds = require("src.ui.widgets.shop_funds")
local m_text_fit = require("src.ui.widgets.text_fit")
local m_core_button = require("src.ui.widgets.core_button")
local m_title_plaque = require("src.ui.widgets.title_plaque")
local m_rope_button = require("src.ui.widgets.rope_button")
local m_shader_warmup = require("src.ui.widgets.shader_warmup")
local m_ink = require("src.ui.widgets.ink")

return {
	ink = m_ink,
	rope_button = m_rope_button,
	text_fit = m_text_fit,
	core_button = m_core_button,
	title_plaque = m_title_plaque,
	shop_funds = m_shop_funds,
	panel_hover_motion = m_panel_hover_motion,
	awakening_star = m_awakening_star,
	unit_name_sweep = m_unit_name_sweep,
	item_panel_style = m_item_panel_style,
	text_wrap = m_text_wrap,
	text_color = m_text_color,
	vertical_gradient = m_vertical_gradient,
	item_target_badge = m_item_target_badge,
	scrolling_text = m_scrolling_text,
	smooth_scroll = m_smooth_scroll,
	faction_badge = m_faction_badge,
	sprite_anchor = m_sprite_anchor,
	sprite_mask = m_sprite_mask,
	core_rim = m_core_rim,
	shadow = m_shadow,
	progress_bar = m_progress_bar,
	count_impact = m_count_impact,
	popup_text = m_popup_text,
	core_inventory_hit = m_core_inventory_hit,
	fps_counter = m_fps_counter,
	shader_warmup = m_shader_warmup
}
