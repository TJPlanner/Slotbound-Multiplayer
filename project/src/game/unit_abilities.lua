-- Aggregator module for src.game.unit_abilities (61 independent submodules)
if jit then
	jit.off(true, true)
end

local m_razorscale_elder = require("src.game.unit_abilities.razorscale_elder")
local m_ferret_courier = require("src.game.unit_abilities.ferret_courier")
local m_trickster_charm = require("src.game.unit_abilities.trickster_charm")
local m_shrink_imprint = require("src.game.unit_abilities.shrink_imprint")
local m_duelist_skill_targeting = require("src.game.unit_abilities.duelist_skill_targeting")
local m_holy_barrier = require("src.game.unit_abilities.holy_barrier")
local m_shadow_harvest = require("src.game.unit_abilities.shadow_harvest")
local m_flame_eruption = require("src.game.unit_abilities.flame_eruption")
local m_guardian_oath = require("src.game.unit_abilities.guardian_oath")
local m_combustion_blast = require("src.game.unit_abilities.combustion_blast")
local m_suppressive_round = require("src.game.unit_abilities.suppressive_round")
local m_debuffs = require("src.game.unit_abilities.debuffs")
local m_timed_keg = require("src.game.unit_abilities.timed_keg")
local m_burst_thrust = require("src.game.unit_abilities.burst_thrust")
local m_crushing_counter = require("src.game.unit_abilities.crushing_counter")
local m_collision_drive = require("src.game.unit_abilities.collision_drive")
local m_spear_cyclone = require("src.game.unit_abilities.spear_cyclone")
local m_cleansing_wave = require("src.game.unit_abilities.cleansing_wave")
local m_flame_call = require("src.game.unit_abilities.flame_call")
local m_call_of_the_dead = require("src.game.unit_abilities.call_of_the_dead")
local m_summon_attack = require("src.game.unit_abilities.summon_attack")
local m_corpse_slam = require("src.game.unit_abilities.corpse_slam")
local m_warrior_attack = require("src.game.unit_abilities.warrior_attack")
local m_duelist_attack = require("src.game.unit_abilities.duelist_attack")
local m_cavalry_attack = require("src.game.unit_abilities.cavalry_attack")
local m_victory_signal = require("src.game.unit_abilities.victory_signal")
local m_spellblade_vortex = require("src.game.unit_abilities.spellblade_vortex")
local m_arcane_collapse = require("src.game.unit_abilities.arcane_collapse")
local m_ruin_tremor = require("src.game.unit_abilities.ruin_tremor")
local m_arrow_rain = require("src.game.unit_abilities.arrow_rain")
local m_hollow_arrow = require("src.game.unit_abilities.hollow_arrow")
local m_chain_spear = require("src.game.unit_abilities.chain_spear")
local m_chain_snipe = require("src.game.unit_abilities.chain_snipe")
local m_rift_arsenal = require("src.game.unit_abilities.rift_arsenal")
local m_spectral_rush = require("src.game.unit_abilities.spectral_rush")
local m_abyssal_ray = require("src.game.unit_abilities.abyssal_ray")
local m_life_siphon = require("src.game.unit_abilities.life_siphon")
local m_moonlit_memory = require("src.game.unit_abilities.moonlit_memory")
local m_spell_echo = require("src.game.unit_abilities.spell_echo")
local m_nightmare_flurry = require("src.game.unit_abilities.nightmare_flurry")
local m_condemning_strike = require("src.game.unit_abilities.condemning_strike")
local m_frost_spike = require("src.game.unit_abilities.frost_spike")
local m_calculated_luck = require("src.game.unit_abilities.calculated_luck")
local m_magnus_basic = require("src.game.unit_abilities.magnus_basic")
local m_bone_spearman_basic = require("src.game.unit_abilities.bone_spearman_basic")
local m_bone_mage_reserve = require("src.game.unit_abilities.bone_mage_reserve")
local m_shadow_step = require("src.game.unit_abilities.shadow_step")
local m_shrink_ray = require("src.game.unit_abilities.shrink_ray")
local m_reapers_dance = require("src.game.unit_abilities.reapers_dance")
local m_bramble_prison = require("src.game.unit_abilities.bramble_prison")
local m_dimensional_duel = require("src.game.unit_abilities.dimensional_duel")
local m_flash_slash = require("src.game.unit_abilities.flash_slash")
local m_guardian_swordfall = require("src.game.unit_abilities.guardian_swordfall")
local m_salvation_arrow = require("src.game.unit_abilities.salvation_arrow")
local m_lance_extension = require("src.game.unit_abilities.lance_extension")
local m_sprite_basic_mask = require("src.game.unit_abilities.sprite_basic_mask")
local m_prism_spear_basic = require("src.game.unit_abilities.prism_spear_basic")
local m_angel_basic = require("src.game.unit_abilities.angel_basic")
local m_fallen_wings = require("src.game.unit_abilities.fallen_wings")
local m_heavens_judgment = require("src.game.unit_abilities.heavens_judgment")
local m_rupturing_descent = require("src.game.unit_abilities.rupturing_descent")

return {
	sprite_basic_mask = m_sprite_basic_mask,
	angel_basic = m_angel_basic,
	rupturing_descent = m_rupturing_descent,
	fallen_wings = m_fallen_wings,
	heavens_judgment = m_heavens_judgment,
	prism_spear_basic = m_prism_spear_basic,
	lance_extension = m_lance_extension,
	guardian_swordfall = m_guardian_swordfall,
	salvation_arrow = m_salvation_arrow,
	flash_slash = m_flash_slash,
	reapers_dance = m_reapers_dance,
	bramble_prison = m_bramble_prison,
	dimensional_duel = m_dimensional_duel,
	shrink_ray = m_shrink_ray,
	shadow_step = m_shadow_step,
	bone_mage_reserve = m_bone_mage_reserve,
	bone_spearman_basic = m_bone_spearman_basic,
	spellblade_vortex = m_spellblade_vortex,
	arcane_collapse = m_arcane_collapse,
	ruin_tremor = m_ruin_tremor,
	arrow_rain = m_arrow_rain,
	hollow_arrow = m_hollow_arrow,
	chain_spear = m_chain_spear,
	chain_snipe = m_chain_snipe,
	rift_arsenal = m_rift_arsenal,
	spectral_rush = m_spectral_rush,
	abyssal_ray = m_abyssal_ray,
	life_siphon = m_life_siphon,
	moonlit_memory = m_moonlit_memory,
	spell_echo = m_spell_echo,
	nightmare_flurry = m_nightmare_flurry,
	passive_bar = function(unit)
		local kind = unit and unit.skill and unit.skill.kind

		if kind == "VictorySignal" then
			return m_victory_signal.barState(unit)
		end

		if kind == "NightmareFlurry" then
			return true, true, m_nightmare_flurry.barFill(unit)
		end

		if kind == "FlashSlash" then
			return true, true, m_flash_slash.barFill(unit)
		end

		if kind == "ShrinkRay" then
			return false, true, m_shrink_ray.barFill(unit)
		end

		if kind == "SalvationArrow" then
			return true, true, m_salvation_arrow.barFill(unit)
		end

		if kind == "HolyWardAura" or kind == "ShadowHarvest" or kind == "RuinTremor" then
			return true, true, m_ruin_tremor.barFill(unit)
		end
	end,
	magnus_basic = m_magnus_basic,
	debuffs = m_debuffs,
	calculated_luck = m_calculated_luck,
	frost_spike = m_frost_spike,
	condemning_strike = m_condemning_strike,
	cavalry_attack = m_cavalry_attack,
	warrior_attack = m_warrior_attack,
	summon_attack = m_summon_attack,
	corpse_slam = m_corpse_slam,
	call_of_the_dead = m_call_of_the_dead,
	duelist_attack = m_duelist_attack,
	victory_signal = m_victory_signal,
	flame_call = m_flame_call,
	cleansing_wave = m_cleansing_wave,
	spear_cyclone = m_spear_cyclone,
	crushing_counter = m_crushing_counter,
	collision_drive = m_collision_drive,
	burst_thrust = m_burst_thrust,
	timed_keg = m_timed_keg,
	suppressive_round = m_suppressive_round,
	combustion_blast = m_combustion_blast,
	guardian_oath = m_guardian_oath,
	flame_eruption = m_flame_eruption,
	holy_barrier = m_holy_barrier,
	shadow_harvest = m_shadow_harvest,
	razorscale_elder = m_razorscale_elder,
	ferret_courier = m_ferret_courier,
	trickster_charm = m_trickster_charm,
	shrink_imprint = m_shrink_imprint,
	duelist_skill_targeting = m_duelist_skill_targeting
}
