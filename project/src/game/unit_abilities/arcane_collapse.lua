-- Submodule: src.game.unit_abilities.arcane_collapse

local spellblade_vortex = require("src.game.unit_abilities.spellblade_vortex")

local M = {}
local s1 = spellblade_vortex

M.targetable, M.farthest, M.finish, M.updateCast = s1.targetable, s1.farthest, s1.finish, s1.updateCast

function M.onAnimation(a1, a2, a3, a4, a5, a6)
	return s1.onAnimation(a1, a2, a3, a4, a5, a6, require("src.game.projectiles").arcane_collapse.launch)
end

local function distSq(target, enemy, distFn)
	return distFn and distFn(target, enemy) or ((target.x or 0) - (enemy.x or 0))^2 + ((target.y or 0) - (enemy.y or 0))^2
end

local function fn1(target)
	return target.isBoss or target.isFinalBoss or target.finalBoss
end

function M.gather(bf, skill, a1)
	if skill.gathered then
		return
	end

	skill.gathered = true

	local target = skill.target

	skill.victims, skill.pulls = {}, {}

	if not M.targetable(bf, skill.owner, target, a1) then
		return
	end

	local radius = skill.radius or 90
	local candidates = {}
	local v1 = {
		[target] = true
	}

	for i, enemy in ipairs(bf.enemies or {}) do
		if not v1[enemy] and M.targetable(bf, skill.owner, enemy, a1) then
			v1[enemy] = true

			local v2 = distSq(target, enemy, skill.metric)

			if v2 <= radius * radius then
				candidates[#candidates + 1] = {
					target = enemy,
					d = v2,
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

	local maxTargets = skill.maxTargets or 3
	local v3 = {
		target
	}

	for j = 1, math.min(#candidates, require("src.game.combat").branching_bloom.limit(bf, skill.owner, maxTargets) - 1) do
		v3[#v3 + 1] = candidates[j].target
	end

	skill.victims = v3

	for k = 2, math.min(#v3, maxTargets) do
		local target2 = v3[k]
		local v4 = (target.x or 0) - (target2.x or 0)
		local v5 = (target.y or 0) - (target2.y or 0)
		local dist = math.sqrt(v4 * v4 + v5 * v5)
		local pullDistance = math.min(skill.pullDistance or 50, dist)

		if not fn1(target2) and pullDistance > 1e-06 then
			skill.pulls[#skill.pulls + 1] = {
				progress = 0,
				target = target2,
				dx = v4 / dist * pullDistance,
				dy = v5 / dist * pullDistance
			}
		end
	end

	require("src.game.awakening").skillTargets(bf, skill.owner, v3, maxTargets, function(a2)
		return M.targetable(bf, skill.owner, a2, a1)
	end)
end

function M.advancePull(a1, a2, a3, a4)
	for i = #(a2.pulls or {}), 1, -1 do
		local pulls = a2.pulls[i]
		local target = pulls.target

		if M.targetable(a1, a2.owner, target, a4) and not fn1(target) then
			local progress = math.max(pulls.progress, math.min(1, a3))
			local v1 = pulls.progress * pulls.progress * (3 - 2 * pulls.progress)
			local v2 = progress * progress * (3 - 2 * progress)

			target.x, target.y = (target.x or 0) + pulls.dx * (v2 - v1), (target.y or 0) + pulls.dy * (v2 - v1)
			pulls.progress = progress
		else
			table.remove(a2.pulls, i)
		end
	end
end

M.BURST_RADIUS = 36

function M.explode(bf, opts, a1, fn)
	if opts.exploded then
		return
	end

	opts.exploded = true

	local target = opts.target
	local v1 = (opts.burstRadius or M.BURST_RADIUS)^2
	local list = {}
	local seen = {}

	for i, victim in ipairs(opts.victims or {}) do
		if not seen[victim] then
			seen[victim] = true
			list[#list + 1] = victim
		end
	end

	local candidates = {}

	for j, enemy in ipairs(bf.enemies or {}) do
		if not seen[enemy] then
			candidates[#candidates + 1] = {
				target = enemy,
				d = distSq(target, enemy, opts.metric),
				index = j
			}
		end
	end

	table.sort(candidates, function(a, b)
		if a.d == b.d then
			return a.index < b.index
		end

		return a.d < b.d
	end)

	for k, item in ipairs(candidates) do
		list[#list + 1] = item.target
	end

	local BranchingBloom = require("src.game.combat").branching_bloom
	local maxTargets = opts.maxTargets or 3
	local v2 = BranchingBloom.limit(bf, opts.owner, maxTargets)
	local count = 0

	opts.struck = {}

	for i2, enemy2 in ipairs(list) do
		if v2 <= count then
			break
		end

		if M.targetable(bf, opts.owner, enemy2, a1) and (enemy2 == target or v1 >= distSq(target, enemy2, opts.metric)) then
			count = count + 1
			opts.struck[count] = enemy2

			local v3 = (opts.atk or 0) * (opts.dmgMul or 0.9)

			if not BranchingBloom.extra(bf, opts.owner, count, maxTargets, enemy2, v3, fn) then
				fn(enemy2, v3, opts.owner, nil, {
					battleSkillDamage = true,
					basicAttack = false,
					chainCast = opts.chainCast or false,
					awakeningCast = opts.awakeningCast
				})

				if enemy2 == target then
					require("src.game.awakening").extra(bf, opts.owner, enemy2, (opts.atk or 0) * require("src.game.awakening").param(opts.owner, "W24", "extra_primary_atk_pct") / 100)
				end
			end
		end
	end
end

return M
