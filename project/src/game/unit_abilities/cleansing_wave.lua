-- Submodule: src.game.unit_abilities.cleansing_wave

local shrink_imprint = require("src.game.unit_abilities.shrink_imprint")
local suppressive_round = require("src.game.unit_abilities.suppressive_round")
local debuffs = require("src.game.unit_abilities.debuffs")

local M = {
	updateHorseKnockbackCooldown = function(a1, a2)
		if not a1._plainsHorseKnockbackT then
			return
		end

		local v1 = a1._plainsHorseKnockbackT - math.max(0, a2)

		a1._plainsHorseKnockbackT = v1 > 1e-09 and v1 or nil
	end,
	updateHop = function(a1, a2)
		local kb = a1._kb

		if not kb or not kb.waveHop then
			return
		end

		local dur = math.min(1, (kb.t or 0) / kb.dur)

		kb.t = math.min(kb.dur, (kb.t or 0) + math.max(0, a2))

		local v1 = kb.t / kb.dur
		local v2 = kb.dist * (2 * v1 - v1 * v1 - (2 * dur - dur * dur))

		a1.x = (a1.x or 0) + kb.dirX * v2
		a1.y = (a1.y or 0) + (kb.dirY or 0) * v2

		if kb.t >= kb.dur then
			a1._kb = nil
		end
	end,
	hopLift = function(a1, a2)
		local kb = a1 and a1._kb

		if not kb or not kb.waveHop then
			return 0
		end

		local dur = math.max(0, math.min(1, (kb.t or 0) / kb.dur))

		return 4 * dur * (1 - dur) * kb.height * (a2 or 1)
	end
}
local s1 = {
	"stingerPoison",
	"poison",
	"shrinkDebuff",
	"_flameEruptionBurn",
	"firebreatherBurn",
	"dragonkinBurn",
	"doomDragonBurn",
	"_suppressiveRound",
	"_shatterCannon",
	"_spaceHunterGravityRange",
	"_bleed"
}

function M.debuffKey(opts)
	for i, item in ipairs(s1) do
		if debuffs.isActive(opts, item) then
			return item
		end
	end
end

function M.cleanseOne(opts, a1)
	a1 = a1 or M.debuffKey(opts)

	if not a1 then
		return false
	end

	local v1 = opts[a1]

	if a1 == "gazerAtkDown" then
		local mul = tonumber(v1.mul) or 0.8

		if mul > 0 then
			opts.dmg = math.max(0, (tonumber(opts.dmg) or 0) / mul)
		end
	elseif a1 == "_suppressiveRound" or a1 == "_shatterCannon" then
		v1.t = 0

		suppressive_round.updateDebuff(opts, 0)

		if opts._spaceHunterGravityRange then
			opts.distance = math.min(opts.distance, opts._spaceHunterGravityRange.range or 55)
		end
	elseif a1 == "_spaceHunterGravityRange" then
		opts.distance = v1.originalDistance or opts.distance

		if opts._suppressiveRound then
			opts.distance = math.min(opts.distance, opts._suppressiveRound.baseDistance * 0.65)
		end

		if opts._shatterCannon then
			opts.distance = math.min(opts.distance, 60)
		end
	elseif a1 == "shrinkDebuff" then
		v1.dur = 0

		shrink_imprint.update(opts, 0)
	end

	if a1 == "stingerPoison" then
		if opts.poison == v1 or opts.poison and opts.poison.source == "stinger_bat" then
			opts.poison = nil
		end
	elseif a1 == "poison" and opts.stingerPoison == v1 then
		opts.stingerPoison = nil
	end

	opts[a1] = nil

	return true, a1
end

return M
