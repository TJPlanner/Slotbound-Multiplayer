-- Submodule: src.game.unit_abilities.spell_echo

local spellblade_vortex = require("src.game.unit_abilities.spellblade_vortex")
local chain_spear = require("src.game.unit_abilities.chain_spear")

local M = {
	FLY = 0.3,
	ORB_Y = 15,
	FIRST = 2,
	FADE = 0.5,
	BREAK = 0.55,
	ECHO_MAX = 6,
	ECHO_IDLE = 0.7,
	ECHO_MIN = 0.5,
	ARM_WAIT = 3,
	ARM_DELAY = 0.25,
	RATIO = 0.5,
	WINDOW = 5,
	CORE = {
		[14258687] = true,
		[13195722] = true,
		[15451135] = true
	},
	canAct = chain_spear.canAct
}

local function fn1()
	return require("src.game.projectiles").spellblade_vortex
end

function M.runtime(unit)
	return require("src.game.awakening").runtime(unit)
end

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and (unit.hp or 0) > 0 and not unit._venomMawSwallowed
end

local function fn2(unit)
	return unit.isSummon or unit.isClone or unit.isShadowMinion or unit.isFireSpirit or unit.isFlameSpirit or unit.isHusk or unit.isUndyingSoul or unit._itemOwner or unit.isDecoyDummy or unit.isGuardianGolem
end

function M.orbOf(unit)
	local spellEchoOrb = unit and unit._spellEchoOrb

	if spellEchoOrb and not spellEchoOrb.finished then
		return spellEchoOrb
	end

	return nil
end

function M.echoable(unit, runtime)
	local primarySkillDef = unit and unit.primarySkillDef

	if not primarySkillDef or primarySkillDef.activationType ~= "active" or not primarySkillDef.runtime or not unit.skill then
		return false
	end

	if (tonumber(primarySkillDef.runtime.cooldown or primarySkillDef.cooldown) or 0) <= 0 then
		return false
	end

	if require("src.data.skill").isTimedAttackSkill(primarySkillDef) then
		return true
	end

	return not runtime and (primarySkillDef.category or ""):find("heal", 1, true) ~= nil
end

function M.pick(bf, unit)
	local v1
	local v2
	local runtime = M.runtime(unit).attackOnly

	for i, unit2 in ipairs(bf and bf.allies or {}) do
		if unit2 ~= unit and isUnitAlive(unit2) and not fn2(unit2) and not M.orbOf(unit2) and M.echoable(unit2, runtime) and not require("src.game.unit_abilities").dimensional_duel.separated(bf, unit, unit2) then
			local v3 = ((unit2.x or 0) - (unit.x or 0))^2 + ((unit2.y or 0) - (unit.y or 0))^2

			if not v2 or v3 < v2 then
				v1, v2 = unit2, v3
			end
		end
	end

	return v1
end

local function fn3(bf, unit, a1)
	for i, enemy in ipairs(bf and bf.enemies or {}) do
		if spellblade_vortex.targetable(bf, unit, enemy, a1) then
			return true
		end
	end

	return false
end

local function fn4(unit, skill, dt)
	unit._casting, unit._suppressAttack = true, true
	unit._forceAnim, unit._forceAnimT = skill.activeAnim or "attack2", math.max(0.2, (dt or 0) + 0.1)
end

local function fn5(echoCast)
	echoCast.orbs = echoCast.orbs or {
		echoCast.orb
	}

	return echoCast.orbs
end

function M.finishCast(unit)
	local skill = unit.skill
	local echoCast = skill and skill.echoCast

	for i, item in ipairs(echoCast and fn5(echoCast) or {}) do
		if item.state == "cast" then
			item.finished = true

			if item.ally and item.ally._spellEchoOrb == item then
				item.ally._spellEchoOrb = nil
			end
		end
	end

	if skill then
		skill.state, skill.active, skill.echoCast, skill.cdT = nil, false, nil, require("src.game.combat").chain_casting.reset(skill)
	end

	unit._casting, unit._suppressAttack = false, false
	unit._forceAnim, unit._forceAnimT = nil, 0
end

function M.prime(unit)
	local skill = unit and unit.skill

	if not skill then
		return
	end

	local firstReady = tonumber(M.runtime(unit).firstReady) or M.FIRST

	skill.cdT = math.max(tonumber(skill.cdT) or 0, (skill.cd or 8) - firstReady)
end

function M.updateCast(bf, unit, dt, a1)
	local skill = unit.skill

	if not M.canAct(unit) then
		if skill.echoCast then
			M.finishCast(unit)
		end

		return
	end

	local activeAnim = skill.activeAnim or "attack2"

	if skill.echoCast then
		if not unit.anim or unit.anim.name ~= activeAnim then
			M.finishCast(unit)

			return
		end

		fn4(unit, skill, dt)

		return
	end

	skill.cdT = math.min(skill.cd or 8, (skill.cdT or 0) + dt)

	if skill.cdT < (skill.cd or 8) then
		return
	end

	skill.ready = true

	if not unit.anim or not fn3(bf, unit, a1) then
		return
	end

	if M.remainingSlots(bf, unit) <= 0 then
		return
	end

	local v1 = M.pick(bf, unit)

	if not v1 then
		return
	end

	require("src.game.combat").chain_casting.begin(unit)

	skill.state, skill.active, skill.ready, skill.cdT = "active", true, false, require("src.game.combat").chain_casting.reset(skill)
	skill.echoCast = {
		released = false,
		ally = v1,
		orbs = {}
	}
	unit._pendingSpearHit, unit._pendingWarriorHit, unit.shotPending, unit.pendingTarget = nil, nil, false

	fn4(unit, skill, dt)

	unit.anim.name, unit.anim.frame, unit.anim.t, unit.anim.reverse = activeAnim, 1, 0
	unit.anim._desynced = true

	if math.abs((v1.x or 0) - (unit.x or 0)) > 1 then
		unit.facing = (v1.x or 0) >= (unit.x or 0) and 1 or -1
	end

	M.chargeAll(bf, unit, skill.echoCast)
end

function M.chargeAll(bf, unit, echoCast)
	local v1 = M.remainingSlots(bf, unit) + (require("src.game.awakening").isV10(unit, bf) and #fn5(echoCast) or 0)
	local v2 = fn5(echoCast)
	local ally = echoCast.ally

	for i = #v2 + 1, v1 do
		ally = ally or M.pick(bf, unit)

		if not ally then
			break
		end

		v2[i] = M.charge(bf, unit, ally, i)
		ally = nil
	end

	for j, item in ipairs(v2) do
		item.count = #v2
	end

	echoCast.orb = v2[1]

	return echoCast.orb
end

function M.frameDuration(unit, a1, a2)
	local skill = unit.skill

	if not skill or not skill.echoCast or not unit.anim or unit.anim.name ~= (skill.activeAnim or "attack2") then
		return a1, a2
	end

	return skill.animationSpeed or 0.075, 1
end

local s1 = {}

function M.coreOf(unit)
	local runtime = M.runtime(unit).core

	if type(runtime) ~= "table" then
		return M.CORE
	end

	local v1 = s1[runtime]

	if not v1 then
		v1 = {}

		for i, item in ipairs(runtime) do
			v1[item] = true
		end

		s1[runtime] = v1
	end

	return v1
end

function M.orbPixel(self, a1, a2, a3)
	a3 = a3 or M.CORE

	local quads = self and self.quads and self.quads[a1]
	local v1 = quads and quads[math.max(1, math.min(#quads, a2 or 1))]

	if not v1 or not self.imageData then
		return nil
	end

	local qx, qy, qw, qh = v1:getViewport()
	local v2 = qx .. ":" .. qy .. (a3 == M.CORE and "" or ":c")

	self._spellEchoOrbs = self._spellEchoOrbs or {}

	local spellEchoOrbs = self._spellEchoOrbs[v2]

	if spellEchoOrbs == nil then
		local v3 = 0
		local v4 = 0
		local v5 = 0

		for i = 0, math.min(qh, 16) - 1 do
			for j = 0, qw - 1 do
				local pxR, pxG, pxB, pxA = self.imageData:getPixel(qx + j, qy + i)

				if pxA > 0 and a3[math.floor(pxR * 255 + 0.5) * 65536 + math.floor(pxG * 255 + 0.5) * 256 + math.floor(pxB * 255 + 0.5)] then
					v3, v4, v5 = v3 + j + 0.5, v4 + i + 0.5, v5 + 1
				end
			end
		end

		spellEchoOrbs = v5 > 0 and {
			v3 / v5,
			v4 / v5
		} or false
		self._spellEchoOrbs[v2] = spellEchoOrbs
	end

	return spellEchoOrbs and spellEchoOrbs[1], spellEchoOrbs and spellEchoOrbs[2]
end

function M.source(bf, unit, a1)
	a1 = a1 or bf.getUnitAssetForAlly and bf:getUnitAssetForAlly(unit)

	if not a1 or not unit.anim then
		return nil
	end

	local v1, v2 = M.orbPixel(a1, unit.anim.name, unit.anim.frame, M.coreOf(unit))

	if not v1 then
		return nil
	end

	return fn1().spritePoint(bf, unit, a1, v1, v2, false, true)
end

function M.atkOf(unit)
	return (tonumber(unit and unit.dmg) or 5) * (tonumber(unit and unit._forestDmgMul) or 1)
end

function M.charge(bf, unit, ally, a1)
	local runtime = M.runtime(unit)
	local unit2 = {
		t = 0,
		count = 1,
		state = "cast",
		kind = "spell_echo",
		dur = math.huge,
		owner = unit,
		ally = ally,
		bf = bf,
		style = runtime.style,
		window = tonumber(runtime.duration) or M.WINDOW,
		ratio = tonumber(runtime.ratio) or M.RATIO,
		hits = {},
		ownAtk = runtime.ownAtk and true or nil,
		ownerAtk = M.atkOf(unit),
		attackOnly = runtime.attackOnly and true or nil,
		index = a1 or 1,
		orbY = tonumber(runtime.orbY),
		fly = tonumber(runtime.flyTime) or M.FLY,
		pixel = math.max(1, math.floor(fn1().drawSize(bf) / 32 + 0.5)),
		casterAsset = bf.getUnitAssetForAlly and bf:getUnitAssetForAlly(unit)
	}

	unit2.sx, unit2.sy = M.source(bf, unit, unit2.casterAsset)

	if not unit2.sx then
		unit2.sx, unit2.sy = unit.x or 0, (unit.y or 0) - 12 * unit2.pixel
	end

	ally._spellEchoOrb = unit2

	M.place(bf, unit2)

	bf.vfx = bf.vfx or {}
	bf.vfx[#bf.vfx + 1] = unit2

	return unit2
end

function M.place(bf, unit)
	local ally = unit.ally

	if not isUnitAlive(ally) then
		return
	end

	local getUnitAssetForAlly = bf.getUnitAssetForAlly and bf:getUnitAssetForAlly(ally) or unit.asset

	if not getUnitAssetForAlly then
		return
	end

	unit.asset = getUnitAssetForAlly

	local idle = getUnitAssetForAlly.bounds and getUnitAssetForAlly.bounds.idle and getUnitAssetForAlly.bounds.idle[1]
	local spriteAnchorIdleFootX = require("src.ui.widgets").sprite_anchor.idleFootX(getUnitAssetForAlly) or idle and idle.x + idle.w * 0.5 or (getUnitAssetForAlly.frameW or 32) * 0.5
	local v1 = (idle and idle.y or 0) - (unit.orbY or M.ORB_Y)
	local v2, v3 = fn1().spritePoint(bf, ally, getUnitAssetForAlly, spriteAnchorIdleFootX, v1, false, true)
	local v4 = fn1().spritePoint(bf, ally, getUnitAssetForAlly, spriteAnchorIdleFootX + 1, v1, false, true)

	unit.x, unit.y, unit.texel = v2, v3, math.max(1, math.abs(v4 - v2))
end

function M.onAnimation(bf, unit, a1)
	local skill = unit.skill
	local echoCast = skill and skill.echoCast

	if not echoCast then
		return
	end

	local activeAnim = skill.activeAnim or "attack2"

	if not M.canAct(unit) or not unit.anim or unit.anim.name ~= activeAnim then
		M.finishCast(unit)

		return
	end

	local v1 = fn5(echoCast)
	local v2, v3 = M.source(bf, unit, a1)

	for i, item in ipairs(v1) do
		if v2 and item.state == "cast" then
			item.sx, item.sy = v2, v3
		end
	end

	if not echoCast.released and (unit.anim.frame or 1) >= (skill.releaseFrame or 5) then
		echoCast.released = true

		for j, item2 in ipairs(v1) do
			if item2.state == "cast" then
				if not isUnitAlive(item2.ally) then
					item2.finished = true

					if item2.ally and item2.ally._spellEchoOrb == item2 then
						item2.ally._spellEchoOrb = nil
					end

					local ally = M.pick(bf, unit)

					if ally then
						local v4 = M.charge(bf, unit, ally, j)

						v4.count, v4.sx, v4.sy = item2.count, item2.sx, item2.sy
						v1[j], item2 = v4, v4
					end
				end

				if not item2.finished then
					M.release(bf, item2)
				end
			end
		end

		echoCast.orb = v1[1]
		echoCast.ally = echoCast.orb and echoCast.orb.ally
	end

	local animations = a1 and a1.animations and a1.animations[activeAnim]

	if unit.anim.frame > (animations and animations.frames or 8) then
		M.finishCast(unit)
	end
end

function M.release(bf, a1)
	a1.state, a1.flyAt = a1.state == "cast" and "fly" or a1.state, a1.t or 0
	a1.fromX, a1.fromY = a1.sx, a1.sy
end

local function fn6(ally, skill)
	return isUnitAlive(ally) and skill and (skill.state == "active" or skill.state == "casting" or skill.state == "precast")
end

function M.allyCast(unit)
	local v1 = M.orbOf(unit)

	if not v1 or v1.ally ~= unit then
		return
	end

	local skill = unit.skill

	if not skill or fn6(unit, skill) or not M.echoable(unit, v1.attackOnly) then
		return
	end

	local elapsed = v1.t or 0

	if v1.state == "watch" then
		v1.state, v1.captureAt, v1.lastAt, v1.skill = "capture", elapsed, elapsed, skill
		v1.events = {}
		v1.captureCast = nil
	elseif v1.state == "arm" then
		v1.state, v1.echoAt, v1.lastAt = "echo", elapsed, elapsed
		unit._spellEchoActive = v1
	end
end

local function fn7(a1)
	local spellEchoActive = a1 and a1._spellEchoActive

	if spellEchoActive and not spellEchoActive.finished and spellEchoActive.state == "echo" and spellEchoActive.ally == a1 then
		return spellEchoActive
	end

	return nil
end

function M.factor(self)
	local ratio = self.ratio or M.RATIO

	if self.ownAtk then
		local v1 = isUnitAlive(self.owner) and M.atkOf(self.owner) or self.ownerAtk
		local v2 = M.atkOf(self.ally)

		if v1 and v2 > 0 then
			ratio = ratio * v1 / v2
		end
	end

	return ratio
end

function M.scale(a1, unit, a2, a3, opts, a4)
	local v1 = fn7(a3)

	if not v1 or not a4 or not unit or unit.side ~= "enemy" or (tonumber(a2) or 0) <= 0 then
		return a2
	end

	opts = opts or {}

	if opts.basicAttack or opts.itemDamage or opts.fromItem or opts.imprintDamage or opts.reflected or opts.reflection then
		return a2
	end

	v1.lastAt = v1.t or 0
	v1.hits[#v1.hits + 1] = {
		at = v1.t or 0,
		target = unit,
		x = unit.x,
		y = unit.y
	}

	return a2 * M.factor(v1)
end

function M.scaleHeal(a1, a2, target, a3, a4)
	local v1 = fn7(a2)

	if not v1 or (tonumber(a3) or 0) <= 0 or not target then
		return a3
	end

	v1.lastAt = v1.t or 0
	v1.hits[#v1.hits + 1] = {
		heal = true,
		at = v1.t or 0,
		target = target,
		x = target.x,
		y = target.y
	}

	return a3 * M.factor(v1)
end

function M.fade(unit, elapsed)
	unit.state, unit.endAt = "fade", elapsed or unit.t or 0
end

local function fn8(a1, a2)
	return a1.owner == a2 or a1.caster == a2 or a1.source == a2
end

local function fn9(bf, unit, a1, unit2)
	for i, item in ipairs({
		bf.vfx or {},
		bf.projectiles or {}
	}) do
		for j, item2 in ipairs(item) do
			if item2 ~= unit and fn8(item2, unit.ally) and item2._spellEchoSeen == nil and (a1 ~= "_spellEcho" or not item2.basicAttack) then
				item2._spellEchoSeen = true
				item2[a1] = unit2
			end
		end
	end
end

function M.arm(bf, unit, elapsed)
	if require("src.game.awakening").isV10(unit.owner, bf) and unit.attackOnly then
		unit.state, unit.echoAt = "echo", elapsed or unit.t or 0
		unit.awakeningCast = require("src.game.awakening").mirrorCast(bf, unit.owner)

		return
	end

	local skill = unit.skill

	unit.state, unit.armAt = "arm", elapsed or unit.t or 0

	fn9(bf, unit, "_spellEchoBefore", true)

	if skill then
		unit.cdBefore = skill.cdT
		skill.cdT = math.max(tonumber(skill.cdT) or 0, tonumber(skill.cd) or 0)
		skill.ready = true
	end
end

function M.endEcho(unit, elapsed)
	local ally = unit.ally

	if ally and ally._spellEchoActive == unit then
		ally._spellEchoActive = nil
	end

	local skill = unit.skill

	if skill and skill.cd and unit.echoAt and unit.captureAt then
		skill.cdT = math.min(skill.cd, (tonumber(skill.cdT) or 0) + (unit.echoAt - unit.captureAt))
	end

	unit.state, unit.endAt = "break", elapsed
end

function M.track(bf, unit, fn, a1)
	if unit.finished then
		return
	end

	unit.bf = bf

	local elapsed = unit.t or 0
	local ally = unit.ally

	M.place(bf, unit)

	if unit.state == "cast" then
		if not isUnitAlive(unit.owner) or not isUnitAlive(ally) then
			unit.finished = true

			if ally and ally._spellEchoOrb == unit then
				ally._spellEchoOrb = nil
			end
		end

		return
	end

	if unit.state == "fly" then
		if not isUnitAlive(ally) then
			M.fade(unit, elapsed)

			return
		end

		if elapsed - unit.flyAt >= (unit.fly or M.FLY) then
			unit.state, unit.watchAt = "watch", elapsed
		end

		return
	end

	if unit.state == "watch" then
		if not isUnitAlive(ally) or elapsed - unit.watchAt >= unit.window then
			M.fade(unit, elapsed)
		end

		return
	end

	if unit.state == "capture" then
		if not isUnitAlive(ally) then
			M.fade(unit, elapsed)

			return
		end

		if fn6(ally, unit.skill) or M.pendingCapture(bf, unit) then
			unit.lastAt = elapsed
		elseif elapsed - unit.lastAt >= M.ARM_DELAY then
			M.arm(bf, unit, elapsed)
		end

		return
	end

	if unit.state == "arm" then
		fn9(bf, unit, "_spellEchoBefore", true)

		if isUnitAlive(ally) and fn6(ally, unit.skill) then
			unit.state, unit.echoAt, unit.lastAt = "echo", elapsed, elapsed
			ally._spellEchoActive = unit

			return
		end

		if not isUnitAlive(ally) or elapsed - unit.armAt >= M.ARM_WAIT then
			local skill = unit.skill

			if skill and unit.cdBefore and not fn6(ally, skill) then
				skill.cdT, skill.ready = unit.cdBefore, (unit.cdBefore or 0) >= (skill.cd or 0)
			end

			M.fade(unit, elapsed)
		end

		return
	end

	if unit.state == "echo" then
		if require("src.game.awakening").isV10(unit.owner, bf) and unit.attackOnly then
			M.replay(bf, unit, elapsed, fn)

			return
		end

		fn9(bf, unit, "_spellEcho", unit)

		if fn6(ally, unit.skill) then
			unit.lastAt = elapsed
		end

		local v1 = elapsed - unit.echoAt

		if v1 >= M.ECHO_MAX or not isUnitAlive(ally) or v1 >= M.ECHO_MIN and elapsed - (unit.lastAt or elapsed) >= M.ECHO_IDLE then
			M.endEcho(unit, elapsed)
		end

		return
	end

	if elapsed - (unit.endAt or elapsed) >= (unit.state == "break" and M.BREAK or M.FADE) then
		unit.finished = true

		if ally and ally._spellEchoOrb == unit then
			ally._spellEchoOrb = nil
		end
	end
end

function M.endBattle(bf)
	for i, unit in ipairs(bf and bf.allies or {}) do
		if unit.skill and unit.skill.kind == "SpellEcho" and unit.skill.echoCast then
			M.finishCast(unit)
		end

		unit._spellEchoOrb, unit._spellEchoActive = nil
	end

	for j, item in ipairs(bf and bf.vfx or {}) do
		if item.kind == "spell_echo" then
			item.finished = true
		end
	end
end

function M.record(a1, unit, target, a2, opts)
	local v1 = M.orbOf(unit)

	if not v1 or v1.state ~= "capture" or not require("src.game.awakening").isV10(v1.owner, a1) or not v1.attackOnly then
		return
	end

	opts = opts or {}

	if not opts.battleSkillDamage and not opts.skillDamage and not opts.skillAttack and not opts.skillBig or opts.basicAttack or opts.awakeningDamage or opts.indirect or opts.itemDamage or opts.imprintDamage or opts.reflected or opts.dot or opts.burn or opts.bleed or opts.poison then
		return
	end

	local v2 = M.atkOf(unit)

	if v2 <= 0 then
		return
	end

	local awakeningCast = opts.awakeningCast or unit._awakening and unit._awakening.cast

	if v1.captureCast and awakeningCast and v1.captureCast ~= awakeningCast then
		return
	end

	v1.captureCast = v1.captureCast or awakeningCast
	v1.events = v1.events or {}
	v1.events[#v1.events + 1] = {
		target = target,
		coefficient = a2 / v2,
		at = (v1.t or 0) - (v1.captureAt or 0)
	}
	v1.lastAt = v1.t or 0
end

function M.pendingCapture(bf, unit)
	if not unit.attackOnly or not require("src.game.awakening").isV10(unit.owner, bf) then
		return false
	end

	local captureCast = unit.captureCast or unit.ally and unit.ally._awakening and unit.ally._awakening.cast

	unit.captureCast = captureCast

	for i, item in ipairs({
		bf.projectiles or {},
		bf.vfx or {}
	}) do
		for j, item2 in ipairs(item) do
			if item2 == unit or item2.owner ~= unit.ally and item2._damageSource ~= unit.ally or item2.basicAttack or item2.finished or item2.alive == false or not item2.awakeningCast or item2.awakeningCast ~= captureCast or item2.kind == "arrow_rain" and item2.finished then
				-- block empty
			elseif item2.kind == "frost_spike_ground" and item2._shatterDealt then
				-- block empty
			elseif item2.t and item2.dur and item2.t >= item2.dur then
				-- block empty
			else
				return true
			end
		end
	end

	return false
end

function M.remainingSlots(bf, unit)
	local maxTargets = math.max(1, math.floor(tonumber(M.runtime(unit).maxTargets) or 1))

	if not require("src.game.awakening").isV10(unit, bf) then
		return maxTargets
	end

	local count = 0

	for i, item in ipairs(bf.vfx or {}) do
		if item.kind == "spell_echo" and item.owner == unit and not item.finished and item.state ~= "fade" and item.state ~= "break" then
			count = count + 1
		end
	end

	return math.max(0, maxTargets - count)
end

function M.replay(bf, unit, elapsed, fn)
	if not isUnitAlive(unit.owner) then
		M.fade(unit, elapsed)

		return
	end

	local Awakening = require("src.game.awakening")

	unit.replayIndex = unit.replayIndex or 1

	local events = unit.events or {}
	local at = events[1] and events[1].at or 0

	while events[unit.replayIndex] and elapsed - unit.echoAt + 1e-09 >= events[unit.replayIndex].at - at do
		local replayIndex = events[unit.replayIndex]

		unit.replayIndex = unit.replayIndex + 1

		local target = replayIndex.target

		if not isUnitAlive(target) then
			local v1

			for i, unit2 in ipairs(bf.enemies or {}) do
				if isUnitAlive(unit2) and (not fn or fn(unit2, unit.owner, bf)) and not require("src.game.unit_abilities").dimensional_duel.separated(bf, unit.owner, unit2) then
					local v2 = ((unit2.x or 0) - (replayIndex.target.x or 0))^2 + ((unit2.y or 0) - (replayIndex.target.y or 0))^2

					if not v1 or v2 < v1 then
						target, v1 = unit2, v2
					end
				end
			end
		end

		if isUnitAlive(target) and (not fn or fn(target, unit.owner, bf)) and not require("src.game.unit_abilities").dimensional_duel.separated(bf, unit.owner, target) then
			local v3 = replayIndex.coefficient * M.atkOf(unit.owner) * (unit.ratio or 0.8)
			local v4 = Awakening.beforeDamage(bf, unit.owner, target, v3, {
				battleSkillDamage = true,
				awakeningCast = unit.awakeningCast
			})

			Awakening.extra(bf, unit.owner, target, v4)

			unit.hits[#unit.hits + 1] = {
				at = elapsed,
				target = target,
				x = target.x,
				y = target.y
			}
		end
	end

	if not events[unit.replayIndex] then
		unit.state, unit.endAt = "break", elapsed
	end
end

return M
