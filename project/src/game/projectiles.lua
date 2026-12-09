-- Aggregator module for src.game.projectiles (39 independent submodules)
if jit then
	jit.off(true, true)
end

local m_ember_imp = require("src.game.projectiles.ember_imp")
local m_rascal_imp = require("src.game.projectiles.rascal_imp")
local m_space_assassin_shuriken = require("src.game.projectiles.space_assassin_shuriken")
local m_space_hunter_projectile = require("src.game.projectiles.space_hunter_projectile")
local m_space_wizard_projectile = require("src.game.projectiles.space_wizard_projectile")
local m_space_hunter_gravity_arrow = require("src.game.projectiles.space_hunter_gravity_arrow")
local m_starlight_paladin_projectile = require("src.game.projectiles.starlight_paladin_projectile")
local m_star_priestess_hammer = require("src.game.projectiles.star_priestess_hammer")
local m_ferret_tamer_projectile = require("src.game.projectiles.ferret_tamer_projectile")
local m_imp_explosion = require("src.game.projectiles.imp_explosion")
local m_star_judge_projectile = require("src.game.projectiles.star_judge_projectile")
local m_cosmic_sovereign_projectile = require("src.game.projectiles.cosmic_sovereign_projectile")
local m_combustion_blast_projectile = require("src.game.projectiles.combustion_blast_projectile")
local m_gunslinger_bullet = require("src.game.projectiles.gunslinger_bullet")
local m_grenadier_bomb = require("src.game.projectiles.grenadier_bomb")
local m_timed_keg = require("src.game.projectiles.timed_keg")
local m_cannoneer_projectile = require("src.game.projectiles.cannoneer_projectile")
local m_spear_cyclone_area = require("src.game.projectiles.spear_cyclone_area")
local m_cleansing_wave = require("src.game.projectiles.cleansing_wave")
local m_call_of_the_plains = require("src.game.projectiles.call_of_the_plains")
local m_flame_descent = require("src.game.projectiles.flame_descent")
local m_ground_sprite_mask = require("src.game.projectiles.ground_sprite_mask")
local m_hunters_lens = require("src.game.projectiles.hunters_lens")
local m_eye_of_confusion = require("src.game.projectiles.eye_of_confusion")
local m_spellblade_vortex = require("src.game.projectiles.spellblade_vortex")
local m_arcane_collapse = require("src.game.projectiles.arcane_collapse")
local m_arrow_rain = require("src.game.projectiles.arrow_rain")
local m_hollow_arrow = require("src.game.projectiles.hollow_arrow")
local m_chain_snipe = require("src.game.projectiles.chain_snipe")
local m_rift_spear = require("src.game.projectiles.rift_spear")
local m_chain_spear = require("src.game.projectiles.chain_spear")
local m_spectral_rush = require("src.game.projectiles.spectral_rush")
local m_abyssal_ray = require("src.game.projectiles.abyssal_ray")
local m_life_siphon = require("src.game.projectiles.life_siphon")
local m_moon_bolt = require("src.game.projectiles.moon_bolt")
local m_shrink_ray = require("src.game.projectiles.shrink_ray")
local m_white_wave = require("src.game.projectiles.white_wave")
local m_guardian_sword = require("src.game.projectiles.guardian_sword")
local m_bolt_fusion = require("src.game.projectiles.bolt_fusion")

return {
	bolt_fusion = m_bolt_fusion,
	guardian_sword = m_guardian_sword,
	white_wave = m_white_wave,
	shrink_ray = m_shrink_ray,
	moon_bolt = m_moon_bolt,
	spellblade_vortex = m_spellblade_vortex,
	arcane_collapse = m_arcane_collapse,
	arrow_rain = m_arrow_rain,
	hollow_arrow = m_hollow_arrow,
	chain_snipe = m_chain_snipe,
	rift_spear = m_rift_spear,
	chain_spear = m_chain_spear,
	spectral_rush = m_spectral_rush,
	abyssal_ray = m_abyssal_ray,
	life_siphon = m_life_siphon,
	eye_of_confusion = m_eye_of_confusion,
	hunters_lens = m_hunters_lens,
	ground_sprite_mask = m_ground_sprite_mask,
	flame_descent = m_flame_descent,
	call_of_the_plains = m_call_of_the_plains,
	cleansing_wave = m_cleansing_wave,
	spear_cyclone_area = m_spear_cyclone_area,
	cannoneer_projectile = m_cannoneer_projectile,
	timed_keg = m_timed_keg,
	grenadier_bomb = m_grenadier_bomb,
	gunslinger_bullet = m_gunslinger_bullet,
	combustion_blast_projectile = m_combustion_blast_projectile,
	cosmic_sovereign_projectile = m_cosmic_sovereign_projectile,
	star_judge_projectile = m_star_judge_projectile,
	ember_imp = m_ember_imp,
	rascal_imp = m_rascal_imp,
	space_assassin_shuriken = m_space_assassin_shuriken,
	space_hunter_projectile = m_space_hunter_projectile,
	space_wizard_projectile = m_space_wizard_projectile,
	space_hunter_gravity_arrow = m_space_hunter_gravity_arrow,
	starlight_paladin_projectile = m_starlight_paladin_projectile,
	star_priestess_hammer = m_star_priestess_hammer,
	ferret_tamer_projectile = m_ferret_tamer_projectile,
	imp_explosion = m_imp_explosion
}
