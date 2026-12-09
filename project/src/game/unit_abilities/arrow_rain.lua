-- Submodule: src.game.unit_abilities.arrow_rain

local cleansing_wave = require("src.game.unit_abilities.cleansing_wave")
local spellblade_vortex = require("src.game.unit_abilities.spellblade_vortex")

local M = {}

-- 箭雨命中击退参数：击退距离 32px、持续 0.3s、弹跳高度 3px
M.KNOCKBACK, M.KNOCK_DUR, M.KNOCK_HOP = 32, 0.3, 3

local vortex = spellblade_vortex

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and (unit.hp or 1) > 0 and not unit._venomMawSwallowed
end

local function canCastSkill(unit)
	return isUnitAlive(unit) and (unit.stunT or 0) <= 0 and (unit.fearT or 0) <= 0 and not unit._caveBasiliskPetrified and not unit._oathHelmStone and not unit._cosmicPressure and not unit._succubusCharm and not unit._wastelandPiperCharm and not unit._lizardWarlordSkillBlocked
end

local function distSq(unit, enemy, distFn)
	return distFn and distFn(unit, enemy) or ((unit.x or 0) - (enemy.x or 0))^2 + ((unit.y or 0) - (enemy.y or 0))^2
end

M.targetable = vortex.targetable

function M.inRange(bf, unit, enemy, filterFn, distFn)
	if not vortex.targetable(bf, unit, enemy, filterFn) then
		return false
	end

	local range = (tonumber(unit.distance or unit.stats and unit.stats.distance) or 50) + require("src.game.combat").anchored_stance.bonus(unit) + 1

	return require("src.game.awakening").skillMetric(unit, enemy, distSq(unit, enemy, distFn)) <= range * range
end

function M.candidates(bf, unit, filterFn, distFn)
	local candidates = {}

	for i, enemy in ipairs(bf.enemies or {}) do
		if M.inRange(bf, unit, enemy, filterFn, distFn) then
			candidates[#candidates + 1] = {
				target = enemy,
				d = distSq(unit, enemy, distFn),
				index = i
			}
		end
	end

	table.sort(candidates, function(a, b)
		if a.d == b.d then
			return a.index < b.index
		end

		return a.d < b.d
	end)

	return candidates
end

-- 结束箭雨施法状态，触发连锁施法冷却返还并恢复普攻与动画
function M.finish(unit)
	local skill = unit.skill

	skill.state, skill.active, skill.rainCast, skill.targetRef, skill.cdT = nil, false, nil, nil, require("src.game.combat").chain_casting.reset(skill)
	unit._casting, unit._suppressAttack = false, false
	unit._forceAnim, unit._forceAnimT = nil, 0
end

-- 每帧更新箭雨技能冷却与施法状态机：冷却就绪且射程内有敌即启动施法
function M.updateCast(bf, unit, dt, filterFn, distFn)
	local skill = unit.skill

	if not canCastSkill(unit) then
		if skill.state == "active" then
			M.finish(unit)
		end

		return
	end

	if skill.state == "active" then
		if not skill.rainCast or not unit.anim or unit.anim.name ~= (skill.activeAnim or "attack3") then
			M.finish(unit)

			return
		end

		unit._casting, unit._suppressAttack = true, true
		unit._forceAnim, unit._forceAnimT = skill.activeAnim or "attack3", math.max(0.2, dt + 0.1)

		return
	end

	skill.cdT = math.min(skill.cd or 7, (skill.cdT or 0) + dt)

	if skill.cdT < (skill.cd or 7) then
		return
	end

	skill.ready = true

	if not unit.anim then
		return
	end

	local candidate = M.candidates(bf, unit, filterFn, distFn)[1]

	if not candidate then
		return
	end

	local target = candidate.target

	require("src.game.combat").chain_casting.begin(unit)

	skill.state, skill.active, skill.ready, skill.cdT = "active", true, false, require("src.game.combat").chain_casting.reset(skill)
	skill.rainCast = {
		fired = false
	}
	skill.targetRef = target
	unit._pendingWarriorHit, unit.shotPending, unit.pendingTarget = nil, false
	unit._casting, unit._suppressAttack = true, true
	unit._forceAnim, unit._forceAnimT = skill.activeAnim or "attack3", math.max(0.2, dt + 0.1)
	unit.anim.name, unit.anim.frame, unit.anim.t, unit.anim.reverse = unit._forceAnim, 1, 0
	unit.anim._desynced = true
	unit.facing = (target.x or 0) >= (unit.x or 0) and 1 or -1
	unit._attackFacing = unit.facing
end

-- 释放箭雨弹幕：筛选目标、兼容觉醒 A20 优先高血量与分枝绽放额外箭矢
function M.release(bf, unit, atk, filterFn, distFn)
	local skill = unit.skill
	local runtime = require("src.game.awakening").runtime(unit)
	local maxTargets = tonumber(skill.maxTargets) or 3
	local candidates = M.candidates(bf, unit, filterFn, distFn)

	if require("src.game.awakening").param(unit, "A20", "arrow_count") > 0 then
		table.sort(candidates, function(a, b)
			if a.target.hp == b.target.hp then
				return a.d < b.d
			end

			return a.target.hp > b.target.hp
		end)
	end

	local selectedTargets = {}

	for i = 1, math.min(#candidates, maxTargets) do
		selectedTargets[i] = candidates[i].target
	end

	if #selectedTargets == 0 then
		return nil
	end

	require("src.game.awakening").skillTargets(bf, unit, selectedTargets, maxTargets, function(enemy)
		return M.inRange(bf, unit, enemy, filterFn, distFn)
	end, true)

	local arrowEntries = {}

	for j = 1, tonumber(runtime.arrows) or 3 do
		arrowEntries[j] = {
			target = selectedTargets[(j - 1) % #selectedTargets + 1]
		}
	end

	if maxTargets < require("src.game.combat").branching_bloom.limit(bf, unit, maxTargets) and candidates[maxTargets + 1] then
		arrowEntries[#arrowEntries + 1] = {
			bloom = true,
			target = candidates[maxTargets + 1].target
		}
	end

	return require("src.game.projectiles").arrow_rain.launch(bf, unit, arrowEntries, atk, distFn, maxTargets, {
		gap = tonumber(runtime.gap),
		style = runtime.style,
		height = tonumber(runtime.height),
		fall = tonumber(runtime.fall)
	})
end

function M.onAnimation(bf, unit, unitAsset, atk, filterFn, distFn)
	local skill = unit.skill
	local rainCast = skill and skill.rainCast

	if not rainCast then
		return
	end

	if not canCastSkill(unit) or not unit.anim or unit.anim.name ~= (skill.activeAnim or "attack3") then
		M.finish(unit)

		return
	end

	if not rainCast.fired and (unit.anim.frame or 1) >= (skill.releaseFrame or 12) then
		unit.anim.frame, unit.anim.t = skill.releaseFrame or 12, 0
		rainCast.fired = true

		M.release(bf, unit, atk, filterFn, distFn)
	end

	local activeAnim = unitAsset and unitAsset.animations and unitAsset.animations[skill.activeAnim or "attack3"]

	if unit.anim.frame > (activeAnim and activeAnim.frames or 14) then
		M.finish(unit)
	end
end

function M.pushable(target)
	return not target.isBoss and not target.isFinalBoss and not target.finalBoss and not target.knockbackImmune and not target.ccImmune and not target.controlImmune
end

M.CATCH_RADIUS = 22

function M.catch(bf, volley, arrow, filterFn)
	local impactX = arrow.x - (arrow.offX or 0)
	local impactY = arrow.footY - (arrow.offY or 0)
	local invEllipseY = 1 / math.max(0.1, math.min(1, tonumber(bf.ui and bf.ui.battle and bf.ui.battle.rangeEllipseYScale) or 0.5))

	local function ellipseDistSq(cand)
		return ((cand.x or 0) - impactX)^2 + (((cand.y or 0) - impactY) * invEllipseY)^2
	end

	local catchRadiusSq = M.CATCH_RADIUS^2
	local target = arrow.target

	if vortex.targetable(bf, volley.owner, target, filterFn) and catchRadiusSq >= ellipseDistSq(target) then
		return target
	end

	if arrow.bloom then
		return nil
	end

	local bestEnemy
	local bestDistSq

	for i, enemy in ipairs(bf.enemies or {}) do
		if vortex.targetable(bf, volley.owner, enemy, filterFn) then
			local dSq = ellipseDistSq(enemy)

			if dSq <= catchRadiusSq and (not bestDistSq or dSq < bestDistSq) then
				bestEnemy, bestDistSq = enemy, dSq
			end
		end
	end

	return bestEnemy
end

function M.retarget(bf, volley, arrow, filterFn)
	local bestEnemy
	local bestDistSq

	for i, enemy in ipairs(bf.enemies or {}) do
		if M.inRange(bf, volley.owner, enemy, filterFn, volley.metric) then
			local dSq = ((enemy.x or 0) - (arrow.target.x or 0))^2 + ((enemy.y or 0) - (arrow.target.y or 0))^2

			if not bestDistSq or require("src.game.awakening").param(volley.owner, "A20", "arrow_count") > 0 and (enemy.hp or 0) > (bestEnemy.hp or 0) or require("src.game.awakening").param(volley.owner, "A20", "arrow_count") == 0 and dSq < bestDistSq then
				bestEnemy, bestDistSq = enemy, dSq
			end
		end
	end

	return bestEnemy
end

-- 单支箭雨落地结算：施加击退弹跳并调用统一伤害回调（携带 chainCast 与觉醒上下文）
function M.hit(bf, volley, arrow, filterFn, applyDamageFn)
	local target = arrow.target

	if not vortex.targetable(bf, volley.owner, target, filterFn) then
		return false
	end

	local damage = (volley.atk or 0) * (volley.dmgMul or 0.7)

	if arrow.bloom then
		require("src.game.combat").branching_bloom.extra(bf, volley.owner, (volley.base or 3) + 1, volley.base or 3, target, damage, applyDamageFn)

		return true
	end

	if not volley.knocked[target] then
		volley.knocked[target] = true

		if M.pushable(target) then
			target._kb = {
				t = 0,
				dirY = 0,
				waveHop = true,
				dur = M.KNOCK_DUR,
				dist = M.KNOCKBACK,
				dirX = (target.x or 0) >= (volley.owner.x or 0) and 1 or -1,
				height = M.KNOCK_HOP
			}
			volley.pushed[#volley.pushed + 1] = target
		end
	end

	applyDamageFn(target, damage, volley.owner, nil, {
		battleSkillDamage = true,
		basicAttack = false,
		arrowRain = true,
		chainCast = volley.chainCast or false,
		awakeningCast = volley.awakeningCast
	})

	return true
end

function M.carryFallen(volley, dt)
	for i, enemy in ipairs(volley.pushed or {}) do
		local kb = enemy._kb

		if kb and kb.waveHop and (enemy.dying or not enemy.alive or (enemy.hp or 1) <= 0) then
			cleansing_wave.updateHop(enemy, dt)
		end
	end
end

return M
