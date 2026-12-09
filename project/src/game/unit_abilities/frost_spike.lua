-- Submodule: src.game.unit_abilities.frost_spike

local condemning_strike = require("src.game.unit_abilities.condemning_strike")

local M = {}

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and (unit.hp or 1) > 0
end

function M.freeze(unit, a1)
	if not isUnitAlive(unit) or unit.isBoss or unit.isFinalBoss or unit.finalBoss then
		return
	end

	if unit.anim and not unit._frostSpikePose then
		unit._frostSpikePose = {
			name = unit.anim.name,
			frame = unit.anim.frame,
			t = unit.anim.t,
			facing = unit.facing
		}
	end

	unit._frostSpikeFreezeT = math.max(unit._frostSpikeFreezeT or 0, a1 or 1)
	unit.stunT = math.max(unit.stunT or 0, a1 or 1)

	condemning_strike.seal(unit, a1 or 1)
end

function M.updateFreeze(unit, a1)
	if not unit._frostSpikeFreezeT then
		return
	end

	local v1 = unit._frostSpikeFreezeT - math.max(0, a1)

	unit._frostSpikeFreezeT = isUnitAlive(unit) and v1 > 1e-09 and v1 or nil

	if not unit._frostSpikeFreezeT then
		unit._frostSpikePose = nil
	end
end

function M.holdPose(unit)
	local frostSpikePose = unit._frostSpikePose

	if frostSpikePose and unit.anim and isUnitAlive(unit) and (unit._frostSpikeFreezeT or 0) > 0 then
		unit.anim.name, unit.anim.frame, unit.anim.t = frostSpikePose.name, frostSpikePose.frame, frostSpikePose.t
		unit.facing = frostSpikePose.facing
	end
end

function M.release(bf, unit, a1, fn, distFn)
	local skill = unit.skill
	local v1 = skill.kind == "GlacialShatter"
	local attackFacing = unit._attackFacing or unit.facing or 1
	local candidates = {}
	local seen = {}

	for i, unit2 in ipairs(bf.enemies or {}) do
		local v2 = (unit2.x or 0) - (unit.x or 0)
		local v3 = (unit2.y or 0) - (unit.y or 0)
		local v4 = distFn and distFn(unit, unit2) or v2 * v2 + v3 * v3

		if isUnitAlive(unit2) and not seen[unit2] and (not fn or fn(unit2, unit, bf)) and (not _G.__slotStage6RiftTargetAllowed or _G.__slotStage6RiftTargetAllowed(bf, unit, unit2)) and v2 * attackFacing >= 0 and require("src.game.awakening").skillMetric(unit, unit2, v4, true) <= (skill.range or 130)^2 then
			candidates[#candidates + 1] = {
				target = unit2,
				d = v4,
				index = i
			}
			seen[unit2] = true
		end
	end

	table.sort(candidates, function(a, b)
		if a.d == b.d then
			return a.index < b.index
		end

		return a.d < b.d
	end)

	local allySize32 = bf.ui and bf.ui.battle and bf.ui.battle.allySize32 or 32
	local scale = math.max(1, math.floor(allySize32 / 32 + 0.5))

	bf.vfx = bf.vfx or {}

	for j = 1, math.min(#candidates, 1) do
		local target = candidates[j].target
		local v5 = target.x
		local v6 = target.y

		if bf.entityGroundPoint then
			v5, v6 = bf:entityGroundPoint(target, allySize32)
		end

		bf.vfx[#bf.vfx + 1] = {
			sortAgainstUnitY = true,
			opaqueBottomAnchor = true,
			kind = "frost_spike_ground",
			sprite = v1 and "GlacialShatter" or "FrostSpike",
			x = v5,
			y = v6,
			depthY = target.y,
			scale = scale,
			facing = attackFacing,
			anim = {
				speed = 0.14,
				frames = 12,
				t = 0,
				loop = false,
				frame = 1
			},
			_damageSource = unit,
			awakeningCast = unit._awakening and unit._awakening.cast,
			awakeningForward = require("src.game.awakening").value(unit, "D14"),
			chainCast = require("src.game.combat").chain_casting.capture(unit),
			_damageTarget = target,
			_hitDmg = a1 * (skill.dmgMul or 1.1),
			_shatterDmg = v1 and a1 * 0.7 or nil,
			_maxTargets = v1 and 3 or 2,
			freezeDuration = skill.dur or 1
		}
	end
end

function M.updateEffect(opts, fn, fn2, bf, fn3)
	if not opts.anim then
		return
	end

	local v1 = opts.sprite == "GlacialShatter"
	local v2 = v1 and 4 or 3

	if not opts._damageDealt and v2 <= opts.anim.frame then
		opts._damageDealt = true

		if v2 < opts.anim.frame then
			opts.anim.frame, opts.anim.t = v2, 0
		end

		if v1 then
			opts.anim.speed = (opts.freezeDuration or 1.5) / 6
		end

		local list = {}
		local sprite = bf and bf.assets and bf.assets.projectiles and bf.assets.projectiles[opts.sprite]
		local candidates = {}
		local seen = {}

		for i, unit in ipairs(bf and bf.enemies or {}) do
			if isUnitAlive(unit) and not seen[unit] and (not fn or fn(unit, opts._damageSource, bf)) and (not _G.__slotStage6RiftTargetAllowed or _G.__slotStage6RiftTargetAllowed(bf, opts._damageSource, unit)) then
				seen[unit] = true

				local v3 = fn3 and fn3(unit) or bf.assets and bf.assets.units and bf.assets.units[unit.skin or unit.kind]

				if require("src.game.awakening").extendedGroundContact(opts, unit, function(a1, a2)
					return require("src.game.projectiles").ground_sprite_mask.hitsTarget(a1, sprite, v2, a2, v3)
				end) then
					local v4 = (unit.x or 0) - (opts.x or 0)
					local v5 = (unit.y or 0) - (opts.y or 0)

					candidates[#candidates + 1] = {
						target = unit,
						d = v4 * v4 + v5 * v5,
						index = i
					}
				end
			end
		end

		table.sort(candidates, function(a, b)
			if a.d == b.d then
				return a.index < b.index
			end

			return a.d < b.d
		end)

		for j = 1, math.min(#candidates, require("src.game.combat").branching_bloom.limit(bf, opts._damageSource, opts._maxTargets or v1 and 3 or 2)) do
			list[#list + 1] = candidates[j].target
		end

		opts._hitTargets = list
		opts._initialHit = #list > 0

		for k, unit2 in ipairs(list) do
			if not require("src.game.combat").branching_bloom.extra(bf, opts._damageSource, k, opts._maxTargets, unit2, opts._hitDmg, fn2) then
				fn2(unit2, opts._hitDmg, opts._damageSource, nil, {
					battleSkillDamage = true,
					basicAttack = false,
					awakeningCast = opts.awakeningCast,
					chainCast = opts.chainCast or false,
					hitFlashColor = {
						0.65,
						0.9,
						1
					}
				})
				M.freeze(unit2, opts.freezeDuration)
				require("src.game.awakening").sealApplied(bf, unit2, opts._damageSource)
			end
		end
	end

	if v1 and opts._damageDealt and not opts._shatterDealt and (opts.anim.frame >= 10 or require("src.game.awakening").param(opts._damageSource, "D19", "second_hit_bonus_pct", -1) >= 0) then
		opts._shatterDealt = true
		opts.anim.frame, opts.anim.t, opts.anim.speed = 10, 0, 0.14

		for i2, unit3 in ipairs(opts._hitTargets or {}) do
			if isUnitAlive(unit3) and (not fn or fn(unit3, opts._damageSource, bf)) and not require("src.game.combat").branching_bloom.extra(bf, opts._damageSource, i2, opts._maxTargets, unit3, opts._shatterDmg, fn2) then
				fn2(unit3, opts._shatterDmg, opts._damageSource, nil, {
					awakeningGlacialSecond = true,
					battleSkillDamage = true,
					basicAttack = false,
					awakeningCast = opts.awakeningCast,
					chainCast = opts.chainCast or false,
					hitFlashColor = {
						0.8,
						0.95,
						1
					}
				})
			end
		end
	end
end

return M
