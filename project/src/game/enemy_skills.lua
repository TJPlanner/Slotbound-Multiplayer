-- Aggregator module for src.game.enemy_skills (30 independent submodules)
if jit then
	jit.off(true, true)
end

local m_succubus = require("src.game.enemy_skills.succubus")
local m_clawed_demon = require("src.game.enemy_skills.clawed_demon")
local m_high_demon = require("src.game.enemy_skills.high_demon")
local m_hell_warden = require("src.game.enemy_skills.hell_warden")
local m_hell_enforcer = require("src.game.enemy_skills.hell_enforcer")
local m_demon_lord = require("src.game.enemy_skills.demon_lord")
local m_skeleton_dragon = require("src.game.enemy_skills.skeleton_dragon")
local m_space_assassin = require("src.game.enemy_skills.space_assassin")
local m_space_guardian = require("src.game.enemy_skills.space_guardian")
local m_space_hunter = require("src.game.enemy_skills.space_hunter")
local m_space_knight = require("src.game.enemy_skills.space_knight")
local m_space_cavalry = require("src.game.enemy_skills.space_cavalry")
local m_space_wizard = require("src.game.enemy_skills.space_wizard")
local m_crescent_raider = require("src.game.enemy_skills.crescent_raider")
local m_crystal_guard = require("src.game.enemy_skills.crystal_guard")
local m_starlight_paladin = require("src.game.enemy_skills.starlight_paladin")
local m_star_priestess = require("src.game.enemy_skills.star_priestess")
local m_dark_lord = require("src.game.enemy_skills.dark_lord")
local m_doom_dragon = require("src.game.enemy_skills.doom_dragon")
local m_basic_attack_frames = require("src.game.enemy_skills.basic_attack_frames")
local m_twin_star_lords = require("src.game.enemy_skills.twin_star_lords")
local m_star_judge = require("src.game.enemy_skills.star_judge")
local m_cosmic_sovereign = require("src.game.enemy_skills.cosmic_sovereign")
local m_orc_arch_shaman = require("src.game.enemy_skills.orc_arch_shaman")
local m_howl_roar = require("src.game.enemy_skills.howl_roar")
local m_cave_basilisk = require("src.game.enemy_skills.cave_basilisk")
local m_spine_tyrant = require("src.game.enemy_skills.spine_tyrant")
local m_razorscale = require("src.game.enemy_skills.razorscale")
local m_lizard_brute_setup = require("src.game.enemy_skills.lizard_brute_setup")
local m_lizard_guard_marsh = require("src.game.enemy_skills.lizard_guard_marsh")

return {
	orc_arch_shaman = m_orc_arch_shaman,
	cosmic_sovereign = m_cosmic_sovereign,
	star_judge = m_star_judge,
	twin_star_lords = m_twin_star_lords,
	succubus = m_succubus,
	clawed_demon = m_clawed_demon,
	high_demon = m_high_demon,
	hell_warden = m_hell_warden,
	hell_enforcer = m_hell_enforcer,
	demon_lord = m_demon_lord,
	skeleton_dragon = m_skeleton_dragon,
	doom_dragon = m_doom_dragon,
	dark_lord = m_dark_lord,
	space_assassin = m_space_assassin,
	space_guardian = m_space_guardian,
	space_hunter = m_space_hunter,
	space_knight = m_space_knight,
	space_cavalry = m_space_cavalry,
	space_wizard = m_space_wizard,
	crescent_raider = m_crescent_raider,
	crystal_guard = m_crystal_guard,
	starlight_paladin = m_starlight_paladin,
	star_priestess = m_star_priestess,
	basic_attack_frames = m_basic_attack_frames,
	howl_roar = m_howl_roar,
	cave_basilisk = m_cave_basilisk,
	spine_tyrant = m_spine_tyrant,
	razorscale = m_razorscale,
	lizard_brute_setup = m_lizard_brute_setup,
	lizard_guard_marsh = m_lizard_guard_marsh
}
