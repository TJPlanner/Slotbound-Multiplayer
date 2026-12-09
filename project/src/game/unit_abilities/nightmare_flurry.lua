-- Submodule: src.game.unit_abilities.nightmare_flurry

local spellblade_vortex = require("src.game.unit_abilities.spellblade_vortex")
local chain_spear = require("src.game.unit_abilities.chain_spear")

local M = {}
local s1 = spellblade_vortex

local function fn1()
	return require("src.game.projectiles").spellblade_vortex
end

M.canAct = chain_spear.canAct
M.targetable = s1.targetable

function M.script(jabs)
	local v1 = {
		{
			f = 1,
			d = 0.1
		},
		{
			f = 2,
			d = 0.1
		},
		{
			f = 3,
			d = 0.16
		}
	}

	for i = 1, jabs do
		v1[#v1 + 1] = {
			f = 4,
			d = i == jabs and 0.22 or 0.14,
			stab = i
		}

		if i < jabs then
			v1[#v1 + 1] = {
				f = 3,
				d = i == jabs - 1 and 0.12 or 0.08
			}
		end
	end

	for j = 5, 9 do
		v1[#v1 + 1] = {
			d = 0.1,
			f = j
		}
	end

	return v1
end

M.SCRIPT = M.script(3)

function M.after(a1)
	for i = #a1, 1, -1 do
		if a1[i].stab then
			return i + 1
		end
	end

	return 1
end

M.AFTER = M.after(M.SCRIPT)

local s2 = {}

function M.scriptOf(unit)
	local jabs = math.max(1, math.floor(tonumber(M.runtime(unit).jabs) or 3))

	s2[jabs] = s2[jabs] or M.script(jabs)

	return s2[jabs]
end

function M.anim(unit)
	return unit and unit.skill and unit.skill.activeAnim or M.runtime(unit).activeAnim or "attack3"
end

M.LINGER, M.REACH = 0.6, 40
M.STEPS = {
	0.4,
	0.4,
	1.2
}

function M.random()
	return (love and love.math and love.math.random or math.random)()
end

function M.runtime(unit)
	return require("src.game.awakening").runtime(unit)
end

function M.matches(unit)
	return unit ~= nil and unit.skill ~= nil and unit.skill.kind == "NightmareFlurry"
end

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and (unit.hp or 0) > 0
end

function M.stabTime(a1, a2)
	local total = 0

	for i, item in ipairs(a2 or M.SCRIPT) do
		if item.stab == a1 then
			return total
		end

		total = total + item.d
	end
end

function M.duration(a1)
	local total = 0

	for i, item in ipairs(a1 or M.SCRIPT) do
		total = total + item.d
	end

	return total
end

function M.barFill(unit)
	local skill = unit.skill
	local internalCooldown = tonumber(M.runtime(unit).internalCooldown) or 2

	return 1 - math.max(0, math.min(1, (skill.flurryCooldown or 0) / math.max(0.001, internalCooldown)))
end

function M.roll(bf, unit, opts)
	local skill = unit and unit.skill

	if not M.matches(unit) or not opts or opts.basicAttack ~= true or not isUnitAlive(unit) then
		return false
	end

	local runtime = M.runtime(unit)

	if skill.state == "active" or (unit.rank or 1) < (tonumber(runtime.minRank) or 2) then
		return false
	end

	if opts.crossfireAttack or opts.overdriveChop or unit._isBraceAttack or not M.canAct(unit) then
		return false
	end

	if _G.__slotIsAllySkillBlockedByLizardWarlord and _G.__slotIsAllySkillBlockedByLizardWarlord(bf, unit) then
		return false
	end

	local awakeningParam = require("src.game.awakening").param(unit, "H21", "per_battle") > 0 and not unit._awakeningOpeningFlurry

	if not skill.flurryForced then
		if (skill.flurryCooldown or 0) > 0 then
			return false
		end

		if not awakeningParam and M.random() >= (tonumber(runtime.chance) or 0.2) then
			return false
		end
	end

	skill.flurryForced = nil

	M.begin(bf, unit, opts.target)

	if awakeningParam then
		unit._awakeningOpeningFlurry = true
		skill.flurryCast.awakeningOpening = true
	end

	return true
end

function M.begin(bf, unit, target)
	local skill = unit.skill
	local runtime = M.runtime(unit)

	skill.flurryCooldown = tonumber(runtime.internalCooldown) or 2
	skill.state, skill.active, skill.targetRef = "active", true, target
	unit._pendingCavalryHit = nil
	unit._casting, unit._suppressAttack = true, true

	local v1 = M.anim(unit)
	local v2 = M.scriptOf(unit)

	unit._forceAnim, unit._forceAnimT = v1, 0.2
	unit.anim = unit.anim or {}
	unit.anim.name, unit.anim.frame, unit.anim.t, unit.anim.reverse = v1, 1, 0
	unit.anim._desynced = true

	local fx = {
		t = 0,
		kind = "nightmare_flurry",
		owner = unit,
		target = target,
		dur = math.huge,
		stabs = {},
		pixel = math.max(1, math.floor(fn1().drawSize(bf) / 32 + 0.5)),
		style = runtime.style,
		firstAt = M.stabTime(1, v2),
		jabs = #(runtime.steps or M.STEPS),
		asset = bf.getUnitAssetForAlly and bf:getUnitAssetForAlly(unit)
	}

	unit._nightmareFlurryFx = fx
	skill.flurryCast = {
		hits = 0,
		shown = 1,
		step = 1,
		target = target,
		fx = fx,
		anim = v1,
		script = v2
	}
	bf.vfx = bf.vfx or {}
	bf.vfx[#bf.vfx + 1] = fx

	M.track(bf, fx)

	return skill.flurryCast
end

function M.finish(unit)
	local skill = unit.skill
	local flurryCast = skill and skill.flurryCast

	if flurryCast and flurryCast.fx and not flurryCast.fx.endT then
		flurryCast.fx.endT = flurryCast.fx.t or 0
	end

	if skill then
		skill.state, skill.active, skill.flurryCast, skill.targetRef = nil, false
	end

	unit._casting, unit._suppressAttack = false, false
	unit._forceAnim, unit._forceAnimT = nil, 0
end

function M.updateCast(a1, unit, a2, a3, a4, a5)
	local skill = unit.skill

	if a5 then
		skill.flurryForced = true
	end

	if (skill.flurryCooldown or 0) > 0 then
		skill.flurryCooldown = math.max(0, skill.flurryCooldown - math.max(0, a2 or 0))
	end

	if skill.state ~= "active" then
		return
	end

	local flurryCast = skill.flurryCast

	if not M.canAct(unit) or not flurryCast or not unit.anim or unit.anim.name ~= flurryCast.anim then
		M.finish(unit)

		return
	end

	unit._casting, unit._suppressAttack = true, true
	unit._forceAnim, unit._forceAnimT = flurryCast.anim, math.max(0.2, (a2 or 0) + 0.1)
end

function M.frameDuration(unit, a1, a2)
	local skill = unit.skill
	local flurryCast = skill and skill.flurryCast

	if not flurryCast or not unit.anim or unit.anim.name ~= flurryCast.anim then
		return a1, a2
	end

	local step = flurryCast.script[flurryCast.step]

	return step and step.d or a1, 1
end

function M.reachable(bf, unit, a1, distFn)
	local v1 = (unit.facing or 1) < 0 and -1 or 1
	local v2 = (unit.distance or 55) + 1
	local v3
	local v4

	for i, enemy in ipairs(bf.enemies or {}) do
		if M.targetable(bf, unit, enemy, a1) and ((enemy.x or 0) - (unit.x or 0)) * v1 >= 0 then
			local v5 = distFn and distFn(unit, enemy) or ((enemy.x or 0) - (unit.x or 0))^2 + ((enemy.y or 0) - (unit.y or 0))^2

			if v5 <= v2 * v2 and (not v4 or v5 < v4) then
				v3, v4 = enemy, v5
			end
		end
	end

	return v3
end

function M.stab(bf, unit, flurryCast, a1, a2, a3, distFn, fn)
	local target = flurryCast.target

	if a1 > 1 and not M.targetable(bf, unit, target, a3) and flurryCast.awakeningKilled and not flurryCast.awakeningTransferred and require("src.game.awakening").has(unit, "H20") and require("src.game.awakening").isV10(unit) then
		local v1 = M.reachable(bf, unit, a3, distFn)

		if v1 then
			flurryCast.target = v1
			target = v1
			flurryCast.awakeningTransferred = true
			flurryCast.over = false

			if flurryCast.fx then
				flurryCast.fx.target = target
			end
		end
	end

	if a1 == 1 and not M.targetable(bf, unit, target, a3) then
		target = M.reachable(bf, unit, a3, distFn)
		flurryCast.target = target

		if flurryCast.fx then
			flurryCast.fx.target = target
		end
	end

	local fx = flurryCast.fx

	if fx then
		M.track(bf, fx)
	end

	local runtime = M.runtime(unit).steps or M.STEPS

	if not M.targetable(bf, unit, target, a3) then
		flurryCast.over = true

		if fx then
			fx.stabs[#fx.stabs + 1] = {
				miss = true,
				k = a1,
				at = fx.t,
				big = a1 == #runtime
			}
		end

		return
	end

	fn(target, (a2 or 0) * (runtime[a1] or 0) * (flurryCast.awakeningTransferred and require("src.game.awakening").param(unit, "H20", "remaining_combo_transfer_pct") / 100 or 1), unit, nil, {
		battleSkillDamage = true,
		basicAttack = false,
		nightmareFlurry = a1,
		awakeningOpeningFlurry = flurryCast.awakeningOpening
	})

	flurryCast.hits = flurryCast.hits + 1

	if fx then
		fx.stabs[#fx.stabs + 1] = {
			k = a1,
			at = fx.t,
			big = a1 == #runtime
		}
	end

	if not isUnitAlive(target) then
		flurryCast.awakeningKilled = true
		flurryCast.over = not require("src.game.awakening").isV10(unit) or not require("src.game.awakening").has(unit, "H20") or not not flurryCast.awakeningTransferred
	end
end

function M.onAnimation(bf, unit, a1, a2, a3, distFn, fn)
	local skill = unit.skill
	local flurryCast = skill and skill.flurryCast

	if not flurryCast then
		return
	end

	if not M.canAct(unit) or not unit.anim or unit.anim.name ~= flurryCast.anim then
		M.finish(unit)

		return
	end

	local v1 = (unit.anim.frame or 1) - (flurryCast.shown or 1)
	local v2 = M.after(flurryCast.script)

	for i = 1, v1 do
		if flurryCast.hits > 0 and not M.targetable(bf, unit, flurryCast.target, a3) and (not flurryCast.awakeningKilled or not require("src.game.awakening").isV10(unit) or not require("src.game.awakening").has(unit, "H20") or not not flurryCast.awakeningTransferred) then
			flurryCast.over = true
		end

		flurryCast.step = flurryCast.step + 1

		if flurryCast.over and v2 > flurryCast.step then
			flurryCast.step = v2
		end

		local step = flurryCast.script[flurryCast.step]

		if not step then
			M.finish(unit)

			return
		end

		if step.stab then
			M.stab(bf, unit, flurryCast, step.stab, a2, a3, distFn, fn)
		end
	end

	if v1 > 0 then
		unit.anim.frame = flurryCast.script[flurryCast.step].f
		flurryCast.shown = unit.anim.frame
	end
end

function M.track(bf, fx)
	local owner = fx.owner
	local target = fx.target
	local runtime = M.runtime(owner)
	local getUnitAssetForAlly = bf.getUnitAssetForAlly and bf:getUnitAssetForAlly(owner)

	if getUnitAssetForAlly and owner then
		local tip = runtime.tip or {
			y = 19.5,
			x = 30.5
		}
		local charge = runtime.charge or {
			y = 20.5,
			x = 21.5
		}

		fx.ox, fx.oy = fn1().spritePoint(bf, owner, getUnitAssetForAlly, tip.x, tip.y, false)
		fx.cx, fx.cy = fn1().spritePoint(bf, owner, getUnitAssetForAlly, charge.x, charge.y, false)
		fx.face = (owner.facing or 1) < 0 and -1 or 1
	end

	fx.face = fx.face or 1

	if target and isUnitAlive(target) and #fx.stabs == 0 then
		local v1
		local v2

		fx.hx, v2 = fn1().targetPoint(bf, target, "idle", 1)

		local v3 = fn1().targetCover(bf, target, nil, "idle", 1)
		local half = math.max(0, (v3 and v3.half or 0) - 3 * (fx.pixel or 2))

		fx.hy = math.max(v2 - half, math.min(v2 + half, fx.oy or v2))
	end

	if fx.ox and not fx.hx and #fx.stabs == 0 then
		fx.hx, fx.hy = fx.ox + fx.face * M.REACH, fx.oy
	end

	fx.hy = fx.hy or fx.oy

	if fx.endT and (fx.t or 0) >= fx.endT + M.LINGER then
		fx.finished = true
	end

	if fx.finished and owner and owner._nightmareFlurryFx == fx then
		owner._nightmareFlurryFx = nil
	end
end

function M.endBattle(bf)
	for i, unit in ipairs(bf and bf.allies or {}) do
		if M.matches(unit) then
			if unit.skill.flurryCast then
				M.finish(unit)
			end

			unit.skill.flurryCooldown, unit.skill.flurryForced = 0
			unit._nightmareFlurryFx = nil
		end
	end

	for j, item in ipairs(bf and bf.vfx or {}) do
		if item.kind == "nightmare_flurry" then
			item.finished = true
		end
	end
end

return M
