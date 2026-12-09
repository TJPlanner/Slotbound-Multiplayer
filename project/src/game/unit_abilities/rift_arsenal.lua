-- Submodule: src.game.unit_abilities.rift_arsenal

local spellblade_vortex = require("src.game.unit_abilities.spellblade_vortex")
local chain_spear = require("src.game.unit_abilities.chain_spear")

local M = {
	GAP = 0.12,
	SINK = 0.2,
	RIFT_CLOSE = 0.2,
	RANGE = 170,
	HOLD = 0.06,
	TURN = 0.18,
	CLOSE_FRAME = 0.05,
	EMERGE = 0.28,
	SPEAR_FRAME = 0.07,
	RIFT_OPEN = 0.24,
	RIFT_FRAME = 0.06,
	SPEAR_BOTTOM = 28,
	RIFT_Y = -30
}
local s1 = spellblade_vortex

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and (unit.hp or 1) > 0 and not unit._venomMawSwallowed
end

local function fn1()
	return require("src.game.projectiles").spellblade_vortex
end

M.canCast = chain_spear.canAct
M.targetable = s1.targetable
M.open = setmetatable({}, {
	__mode = "k"
})

function M.runtime(unit)
	return require("src.game.awakening").runtime(unit)
end

local function distSq(owner, enemy, distFn)
	return distFn and distFn(owner, enemy) or ((enemy.x or 0) - (owner.x or 0))^2 + ((enemy.y or 0) - (owner.y or 0))^2
end

function M.range(unit)
	return tonumber(unit.skill and unit.skill.range) or M.RANGE
end

function M.inRange(bf, owner, enemy, a1, distFn)
	if not s1.targetable(bf, owner, enemy, a1) then
		return false
	end

	local v1 = M.range(owner)

	return require("src.game.awakening").skillMetric(owner, enemy, distSq(owner, enemy, distFn)) <= v1 * v1
end

function M.nearest(bf, owner, a1, distFn)
	local v1
	local v2

	for i, enemy in ipairs(bf.enemies or {}) do
		if M.inRange(bf, owner, enemy, a1, distFn) then
			local v3 = distSq(owner, enemy, distFn)

			if not v2 or v3 < v2 then
				v1, v2 = enemy, v3
			end
		end
	end

	return v1
end

function M.isOpen(bf, a1)
	if not a1 or a1.finished then
		return false
	end

	for i, item in ipairs(bf.vfx or {}) do
		if item == a1 then
			return true
		end
	end

	return false
end

local function fn2(unit, skill, dt)
	unit._casting, unit._suppressAttack = true, true
	unit._forceAnim, unit._forceAnimT = skill.activeAnim or "attack2", math.max(0.2, (dt or 0) + 0.1)
end

M.CHARGE_AFTER = 0.7

local function fn3(getUnitAssetForAlly, a1, a2)
	local quads = getUnitAssetForAlly.quads and getUnitAssetForAlly.quads[a1]
	local v1 = quads and quads[math.max(1, math.min(#quads, a2 or 1))]

	if not v1 or not getUnitAssetForAlly.imageData then
		return nil
	end

	local qx, qy, qw, qh = v1:getViewport()
	local v2 = qx .. ":" .. qy

	getUnitAssetForAlly._riftTips = getUnitAssetForAlly._riftTips or {}

	if getUnitAssetForAlly._riftTips[v2] == nil then
		getUnitAssetForAlly._riftTips[v2] = false

		for i = 0, qh - 1 do
			local v3
			local v4

			for j = 0, qw - 1 do
				local pxR, pxG, pxB, pxA = getUnitAssetForAlly.imageData:getPixel(qx + j, qy + i)

				if pxA > 0 then
					v3 = v3 or j
					v4 = j
				end
			end

			if v3 then
				getUnitAssetForAlly._riftTips[v2] = {
					(v3 + v4 + 1) * 0.5,
					i + 0.5
				}

				break
			end
		end
	end

	return getUnitAssetForAlly._riftTips[v2] or nil
end

function M.chargeTip(bf, unit, a1)
	if not a1 or not unit.anim then
		return
	end

	local getUnitAssetForAlly = bf.getUnitAssetForAlly and bf:getUnitAssetForAlly(unit)
	local v1 = getUnitAssetForAlly and fn3(getUnitAssetForAlly, unit.anim.name, unit.anim.frame)

	if not v1 then
		return
	end

	a1.tipX, a1.tipY = fn1().spritePoint(bf, unit, getUnitAssetForAlly, v1[1], v1[2], false, true)
	a1.texel = math.max(1, math.abs(fn1().spritePoint(bf, unit, getUnitAssetForAlly, v1[1] + 1, v1[2], false, true) - a1.tipX))
	a1.frame = unit.anim.frame
end

function M.finish(unit)
	local skill = unit.skill
	local fx = skill.riftCast and skill.riftCast.fx

	if fx and not fx.openAt then
		fx.finished = true
	end

	skill.state, skill.active, skill.riftCast, skill.targetRef, skill.cdT = nil, false, nil, nil, require("src.game.combat").chain_casting.reset(skill)
	unit._casting, unit._suppressAttack = false, false
	unit._forceAnim, unit._forceAnimT = nil, 0
end

function M.updateCast(bf, unit, dt, a1, distFn)
	local skill = unit.skill

	if not M.canCast(unit) then
		if skill.state == "active" then
			M.finish(unit)
		end

		return
	end

	local activeAnim = skill.activeAnim or "attack2"

	if skill.state == "active" then
		if not skill.riftCast or not unit.anim or unit.anim.name ~= activeAnim then
			M.finish(unit)

			return
		end

		fn2(unit, skill, dt)

		if not skill.riftCast.opened then
			M.chargeTip(bf, unit, skill.riftCast.fx)
		end

		return
	end

	skill.cdT = math.min(skill.cd or 7, (skill.cdT or 0) + dt)

	if skill.cdT < (skill.cd or 7) then
		return
	end

	skill.ready = true

	if M.isOpen(bf, skill.rift) then
		return
	end

	skill.rift = nil

	if not unit.anim then
		return
	end

	local target = M.nearest(bf, unit, a1, distFn)

	if not target then
		return
	end

	require("src.game.combat").chain_casting.begin(unit)

	skill.state, skill.active, skill.ready, skill.cdT = "active", true, false, require("src.game.combat").chain_casting.reset(skill)

	local runtime = M.runtime(unit)
	local v1 = {
		t = 0,
		kind = "rift_arsenal_charge",
		dur = math.huge,
		owner = unit,
		style = runtime.style,
		sheet = runtime.sheet,
		riftSheet = runtime.riftSheet
	}

	bf.vfx = bf.vfx or {}
	bf.vfx[#bf.vfx + 1] = v1
	skill.riftCast = {
		target = target,
		fx = v1
	}
	skill.targetRef = target
	unit._pendingSpearHit, unit._pendingWarriorHit, unit.shotPending, unit.pendingTarget = nil, nil, false

	fn2(unit, skill, dt)

	unit.anim.name, unit.anim.frame, unit.anim.t, unit.anim.reverse = activeAnim, 1, 0
	unit.anim._desynced = true
	unit.facing = (target.x or 0) >= (unit.x or 0) and 1 or -1
	unit._attackFacing = unit.facing

	M.chargeTip(bf, unit, v1)
end

function M.place(bf, unit)
	local owner = unit.owner

	if not isUnitAlive(owner) then
		return
	end

	local getUnitAssetForAlly = bf.getUnitAssetForAlly and bf:getUnitAssetForAlly(owner) or unit.asset

	if not getUnitAssetForAlly then
		return
	end

	unit.asset = getUnitAssetForAlly

	local idle = getUnitAssetForAlly.bounds and getUnitAssetForAlly.bounds.idle and getUnitAssetForAlly.bounds.idle[1]
	local v1 = idle and idle.x + idle.w * 0.5 or (getUnitAssetForAlly.frameW or 32) * 0.5
	local v2 = (idle and idle.y or 0) + M.RIFT_Y + 16 - (M.spearBottom(unit.sheet) - M.SPEAR_BOTTOM)
	local v3, v4 = fn1().spritePoint(bf, owner, getUnitAssetForAlly, v1, v2, false, true)
	local v5 = fn1().spritePoint(bf, owner, getUnitAssetForAlly, v1 + 1, v2, false, true)

	unit.x, unit.y, unit.texel = v3, v4, math.max(1, math.abs(v5 - v3))
end

function M.spearBottom(a1)
	local riftSpearGeometry = require("src.game.projectiles").rift_spear.geometry(a1)

	return riftSpearGeometry and riftSpearGeometry.boxes[riftSpearGeometry.frames].y1 or M.SPEAR_BOTTOM
end

function M.timing(self)
	if self.openT then
		return self
	end

	local RiftSpear = require("src.game.projectiles").rift_spear
	local v1 = RiftSpear.geometry(self.riftSheet)
	local v2 = RiftSpear.geometry(self.sheet)

	self.riftFrames, self.spearFrames = v1 and v1.frames or 4, v2 and v2.frames or 4
	self.openT, self.emergeT = self.riftFrames * M.RIFT_FRAME, self.spearFrames * M.SPEAR_FRAME
	self.closeT = self.riftFrames * M.CLOSE_FRAME

	return self
end

function M.pivot(unit)
	local texel = unit.texel or 2
	local riftSpearGeometry = require("src.game.projectiles").rift_spear.geometry(unit.sheet)

	return (unit.x or 0) + ((riftSpearGeometry and riftSpearGeometry.pivotX or 16.5) - 16) * texel, (unit.y or 0) + ((riftSpearGeometry and riftSpearGeometry.pivotY or 16.5) - 16) * texel
end

function M.openRift(bf, unit, a1, atk, metric)
	local runtime = M.runtime(unit)
	local v1 = {
		kind = "rift_arsenal",
		t = 0,
		extra = 0,
		state = "open",
		nextAt = 0,
		drawn = 0,
		dur = math.huge,
		owner = unit,
		bf = bf,
		window = tonumber(runtime.duration) or 4,
		queue = {
			tonumber(runtime.dmgMul) or 1.8
		},
		maxExtra = tonumber(runtime.maxExtra) or 2,
		extraMul = tonumber(runtime.extraDmgMul) or 1,
		throws = {},
		pulses = {},
		atk = atk,
		metric = metric,
		asset = a1,
		style = runtime.style,
		impact = tonumber(runtime.impactTime),
		sheet = runtime.sheet or require("src.game.projectiles").rift_spear.SHEET,
		riftSheet = runtime.riftSheet,
		pixel = math.max(1, math.floor(fn1().drawSize(bf) / 32 + 0.5)),
		chainCast = require("src.game.combat").chain_casting.capture(unit),
		awakeningCast = unit._awakening and unit._awakening.cast
	}

	M.timing(v1)
	M.place(bf, v1)

	bf.vfx = bf.vfx or {}
	bf.vfx[#bf.vfx + 1] = v1
	M.open[v1] = true

	return v1
end

function M.onAnimation(bf, unit, a1, atk, a2, metric)
	local skill = unit.skill
	local riftCast = skill and skill.riftCast

	if not riftCast then
		return
	end

	local activeAnim = skill.activeAnim or "attack2"

	if not M.canCast(unit) or not unit.anim or unit.anim.name ~= activeAnim then
		M.finish(unit)

		return
	end

	if not riftCast.opened and (unit.anim.frame or 1) >= (skill.releaseFrame or 6) then
		riftCast.opened = true

		M.chargeTip(bf, unit, riftCast.fx)

		skill.rift = M.openRift(bf, unit, a1, atk, metric)

		local fx = riftCast.fx

		if fx then
			fx.openAt, fx.dur = fx.t or 0, (fx.t or 0) + M.CHARGE_AFTER
			fx.riftX, fx.riftY, fx.texel = skill.rift.x, skill.rift.y, skill.rift.texel
		end
	end

	local animations = a1 and a1.animations and a1.animations[activeAnim]

	if unit.anim.frame > (animations and animations.frames or 8) then
		M.finish(unit)
	end
end

local function fn4(unit)
	return unit.isSummon or unit.isClone or unit.isShadowMinion or unit.isFireSpirit or unit.isFlameSpirit or unit.isHusk or unit.isUndyingSoul or unit._itemOwner
end

function M.allyCast(unit)
	if not unit or unit.side ~= "ally" or fn4(unit) or unit._spellEchoActive then
		return
	end

	local skill = unit.skill

	if not skill or skill.state == "active" or skill.state == "casting" or skill.state == "precast" then
		return
	end

	local primarySkillDef = unit.primarySkillDef

	if not primarySkillDef or primarySkillDef.activationType ~= "active" then
		return
	end

	for i in pairs(M.open) do
		if i.finished or i.state ~= "open" then
			M.open[i] = nil
		elseif i.owner ~= unit and (i.t or 0) < i.window and i.extra < i.maxExtra then
			local v1 = false

			for j, ally in ipairs(i.bf and i.bf.allies or {}) do
				if ally == unit then
					v1 = true

					break
				end
			end

			if v1 then
				i.extra = i.extra + 1
				i.queue[#i.queue + 1] = i.extraMul
				i.awakeningCasters = i.awakeningCasters or {}
				i.awakeningCasters[#i.queue] = unit
				i.pulses[#i.pulses + 1] = i.t or 0
			end
		end
	end
end

local function fn5(a1)
	return (a1 + math.pi) % (2 * math.pi) - math.pi
end

local function fn6(a1)
	a1 = math.max(0, math.min(1, a1))

	return a1 * a1 * (3 - 2 * a1)
end

local function fn7(bf, unit, target)
	local v1, v2 = M.pivot(unit)
	local v3, v4 = fn1().targetPoint(bf, target)

	return math.atan2(v4 - v2, v3 - v1)
end

local function fn8(bf, unit, spear, target, elapsed)
	spear.target, spear.phase, spear.from, spear.turnAt = target, "turn", spear.angle, elapsed
end

local function fn9(bf, unit, spear, elapsed, a1)
	local owner = unit.owner
	local target = spear.target

	if not M.targetable(bf, owner, target, a1) then
		target = M.nearest(bf, owner, a1, unit.metric)

		if not target then
			spear.phase, spear.target = "wait"

			return
		end

		fn8(bf, unit, spear, target, elapsed)

		return
	end

	spear.angle = fn7(bf, unit, target)

	local v1, v2 = M.pivot(unit)
	local cosA = math.cos(spear.angle)
	local sinA = math.sin(spear.angle)

	require("src.game.projectiles").rift_spear.spawn(bf, owner, target, unit.atk, v1, v2, cosA, sinA, spear.mul, spear.shot, unit)

	local v3, v4 = fn1().targetPoint(bf, target)

	unit.throws[#unit.throws + 1] = {
		at = elapsed,
		x = v1,
		y = v2,
		dx = cosA,
		dy = sinA,
		tx = v3,
		ty = v4,
		shot = spear.shot
	}
	unit.spear, unit.nextAt = nil, elapsed + M.GAP
end

local function fn10(bf, unit, spear, elapsed, a1)
	local owner = unit.owner

	if spear.phase == "emerge" then
		if elapsed - spear.at < (unit.emergeT or M.EMERGE) then
			return
		end

		spear.phase = "wait"
	end

	if spear.phase == "wait" then
		local target = M.nearest(bf, owner, a1, unit.metric)

		if spear.caster and require("src.game.awakening").param(owner, "S25", "extra_spear_damage_bonus_pct") > 0 then
			local targetRef = spear.caster.skill and spear.caster.skill.targetRef or spear.caster.target or spear.caster._target

			if require("src.data.skill").isTimedAttackSkill(spear.caster.primarySkillDef) and targetRef and targetRef.side and targetRef.side ~= owner.side and M.targetable(bf, owner, targetRef, a1) and M.inRange(bf, owner, targetRef, a1, unit.metric) then
				target = targetRef
			end
		end

		if target then
			fn8(bf, unit, spear, target, elapsed)
		end

		return
	end

	if spear.phase == "turn" or spear.phase == "hold" then
		local target2 = spear.target

		if not M.targetable(bf, owner, target2, a1) then
			target2 = M.nearest(bf, owner, a1, unit.metric)

			if not target2 then
				spear.phase, spear.target = "wait"

				return
			end

			fn8(bf, unit, spear, target2, elapsed)
		end

		local v1 = fn7(bf, unit, target2)

		if spear.phase ~= "turn" then
			spear.angle = v1

			if elapsed - spear.holdAt >= M.HOLD then
				fn9(bf, unit, spear, elapsed, a1)
			end
		else
			local v2 = (elapsed - spear.turnAt) / M.TURN

			spear.angle = spear.from + fn5(v1 - spear.from) * fn6(v2)

			if v2 >= 1 then
				spear.angle, spear.phase, spear.holdAt = v1, "hold", elapsed
			end
		end
	end
end

function M.close(unit, elapsed)
	if unit.state == "closing" then
		return
	end

	elapsed = elapsed or unit.t or 0

	local spear = unit.spear

	unit.state, unit.closeAt = "closing", elapsed
	unit.closeFrom = spear and spear.phase == "sink" and spear.at + M.SINK or elapsed
	unit.queue = {}
	M.open[unit] = nil
end

function M.updateRift(bf, unit, a1, a2)
	if unit.finished then
		return
	end

	unit.bf = bf

	local elapsed = unit.t or 0
	local owner = unit.owner

	M.place(bf, unit)

	if unit.state == "open" then
		if not isUnitAlive(owner) then
			if unit.spear then
				unit.spear.phase, unit.spear.at = "sink", elapsed
			end

			M.close(unit, elapsed)
		else
			local spear = unit.spear

			if not spear and #unit.queue > 0 and elapsed >= (unit.openT or M.RIFT_OPEN) and elapsed >= unit.nextAt then
				unit.drawn = unit.drawn + 1
				spear = {
					phase = "emerge",
					at = elapsed,
					mul = table.remove(unit.queue, 1),
					shot = unit.drawn,
					angle = math.pi / 2
				}

				if unit.awakeningCasters then
					spear.caster = unit.awakeningCasters[1]

					local v1 = {}

					for k, v in pairs(unit.awakeningCasters) do
						if k > 1 then
							v1[k - 1] = v
						end
					end

					unit.awakeningCasters = v1
				end

				unit.spear = spear
			end

			if spear then
				fn10(bf, unit, spear, elapsed, a1)
			end

			if elapsed >= unit.window then
				local spear2 = unit.spear

				if spear2 and spear2.phase == "wait" then
					spear2.phase, spear2.at = "sink", elapsed

					M.close(unit, elapsed)
				elseif not spear2 and #unit.queue == 0 then
					M.close(unit, elapsed)
				end
			end
		end
	end

	local spear3 = unit.spear

	if spear3 and spear3.phase == "sink" and elapsed - spear3.at >= M.SINK then
		unit.spear = nil
	end

	if unit.state == "closing" and not unit.spear and elapsed >= (unit.closeFrom or elapsed) + (unit.closeT or M.RIFT_CLOSE) then
		unit.finished = true
	end
end

function M.strike(a1, opts, a2, fn)
	local target = opts.target

	if not s1.targetable(a1, opts.owner, target, a2) then
		return false
	end

	fn(target, (opts.atk or 0) * (opts.mul or 1.8), opts.owner, nil, {
		battleSkillDamage = true,
		riftArsenal = true,
		basicAttack = false,
		awakeningFirstSpear = (opts.shot or 1) == 1,
		awakeningExtraSpear = (opts.shot or 1) > 1,
		chainCast = opts.chainCast or false,
		awakeningCast = opts.awakeningCast
	})

	opts.killed = not isUnitAlive(target)

	return true
end

return M
