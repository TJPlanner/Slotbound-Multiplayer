-- Submodule: src.game.unit_abilities.guardian_swordfall

local chain_spear = require("src.game.unit_abilities.chain_spear")
local moonlit_memory = require("src.game.unit_abilities.moonlit_memory")
local shadow_step = require("src.game.unit_abilities.shadow_step")
local dimensional_duel = require("src.game.unit_abilities.dimensional_duel")
local flash_slash = require("src.game.unit_abilities.flash_slash")

local M = {
	APPEAR = 0.14,
	INSET = 4,
	NEAR = 14,
	OFF = 26,
	FAR = 76,
	LINGER = 0.6,
	STAGGER = 0.1,
	FALL = 0.34,
	BREAK = 0.7,
	SKY_MARGIN = 12,
	FALL_H = 150,
	FADE = 0.45,
	canAct = chain_spear.canAct
}

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and (unit.hp or 0) > 0
end

local function fn1()
	return require("src.game.projectiles").guardian_sword
end

function M.runtime(unit)
	return require("src.game.awakening").runtime(unit)
end

function M.anim(unit)
	return unit.skill and unit.skill.activeAnim or M.runtime(unit).activeAnim or "attack2"
end

function M.landAt()
	return M.APPEAR + M.FALL
end

function M.guard(bf, ally)
	for i, guardianSword in ipairs(bf and bf._guardianSwords or {}) do
		if guardianSword.ally == ally and guardianSword.state == "guard" and not guardianSword.finished then
			return guardianSword
		end
	end
end

function M.wards(bf, unit, a1, distFn)
	local runtime = M.runtime(unit)
	local threat = tonumber(runtime.threat) or 90
	local list = {}

	for i, unit2 in ipairs(bf.allies or {}) do
		if isUnitAlive(unit2) and not unit2.isDecoyDummy and not unit2._venomMawSwallowed and not dimensional_duel.separated(bf, unit, unit2) then
			local v1
			local v2

			for j, enemy in ipairs(bf.enemies or {}) do
				if flash_slash.targetable(bf, unit2, enemy, a1) then
					local v3 = distFn and distFn(unit2, enemy) or ((enemy.x or 0) - (unit2.x or 0))^2 + ((enemy.y or 0) - (unit2.y or 0))^2

					if v3 <= threat * threat and (not v2 or v3 < v2) then
						v1, v2 = enemy, v3
					end
				end
			end

			if v1 then
				list[#list + 1] = {
					ally = unit2,
					enemy = v1,
					d = v2,
					index = i,
					guarded = M.guard(bf, unit2) ~= nil
				}
			end
		end
	end

	table.sort(list, function(a, b)
		if a.guarded ~= b.guarded then
			return not a.guarded
		end

		if a.d ~= b.d then
			return a.d < b.d
		end

		return a.index < b.index
	end)

	local v4 = {}

	for k = 1, math.min(math.max(1, math.floor(tonumber(runtime.maxTargets) or 2)), #list) do
		v4[k] = list[k]
	end

	return v4
end

function M.spot(bf, unit, a1, a2)
	local v1
	local v2

	if bf.entityGroundPoint then
		v1, v2 = bf:entityGroundPoint(unit)
	end

	local v3

	v3, v2 = v1 or unit.x or 0, v2 or (unit.y or 0) + 32

	local v4 = (unit.facing or 1) < 0 and -1 or 1

	if not a1 then
		return v3 + v4 * M.OFF, v2, v4
	end

	if v3 < (a1.x or 0) then
		v4 = 1
	elseif v3 > (a1.x or 0) then
		v4 = -1
	end

	local v5 = (fn1().nearEdge(bf, a1, v4) - v3) * v4 + M.INSET * (a2 or 2)

	if v5 > M.FAR then
		v5 = M.OFF
	elseif v5 < M.NEAR then
		v5 = M.NEAR
	end

	return v3 + v4 * v5, v2, v4
end

function M.place(bf, unit, fx)
	local v1 = shadow_step.pose(bf, unit)

	fx.pose, fx.x, fx.footY, fx.face = v1, v1.footX, v1.footY, (unit.facing or 1) < 0 and -1 or 1
end

local function fn2(bf)
	return math.max(1, math.floor(require("src.game.projectiles").spellblade_vortex.drawSize(bf) / 32 + 0.5))
end

function M.charge(bf, owner)
	local fx = {
		t = 0,
		state = "charge",
		kind = "guardian_swordfall",
		dur = math.huge,
		owner = owner,
		style = M.runtime(owner).style,
		pixel = fn2(bf),
		swords = {}
	}

	M.place(bf, owner, fx)

	bf.vfx = bf.vfx or {}
	bf.vfx[#bf.vfx + 1] = fx

	return fx
end

function M.finish(unit)
	local skill = unit.skill
	local swordCast = skill and skill.swordCast

	if swordCast and swordCast.fx and swordCast.fx.state == "charge" then
		swordCast.fx.finished = true
	end

	if skill then
		skill.state, skill.active, skill.swordCast, skill.cdT = nil, false, nil, require("src.game.combat").chain_casting.reset(skill)
	end

	unit._casting, unit._suppressAttack = false, false
	unit._forceAnim, unit._forceAnimT = nil, 0
end

function M.updateCast(bf, unit, dt, a1, distFn)
	local skill = unit.skill

	if not M.canAct(unit) then
		if skill.swordCast then
			M.finish(unit)
		end

		return
	end

	local v1 = M.anim(unit)

	if skill.swordCast then
		if not unit.anim or unit.anim.name ~= v1 then
			M.finish(unit)

			return
		end

		unit._casting, unit._suppressAttack = true, true
		unit._forceAnim, unit._forceAnimT = v1, math.max(0.2, dt + 0.1)

		return
	end

	skill.cdT = math.min(skill.cd or 7, (skill.cdT or 0) + dt)

	if skill.cdT < (skill.cd or 7) then
		return
	end

	skill.ready = true

	if not unit.anim or not M.wards(bf, unit, a1, distFn)[1] then
		return
	end

	require("src.game.combat").chain_casting.begin(unit)

	skill.state, skill.active, skill.ready, skill.cdT = "active", true, false, require("src.game.combat").chain_casting.reset(skill)
	skill.swordCast = {
		released = false
	}
	unit._pendingWarriorHit, unit.shotPending, unit.pendingTarget = nil, false
	unit._casting, unit._suppressAttack = true, true
	unit._forceAnim, unit._forceAnimT = v1, math.max(0.2, dt + 0.1)
	unit.anim.name, unit.anim.frame, unit.anim.t, unit.anim.reverse = v1, 1, 0
	unit.anim._desynced = true
	skill.swordCast.fx = M.charge(bf, unit)
end

function M.frameDuration(unit, a1, a2)
	local skill = unit.skill

	if not skill or not skill.swordCast or not unit.anim or unit.anim.name ~= M.anim(unit) then
		return a1, a2
	end

	return tonumber(skill.animationSpeed) or tonumber(M.runtime(unit).animationSpeed) or 0.08, 1
end

function M.release(bf, owner, a1, a2, distFn, swordCast)
	local runtime = M.runtime(owner)
	local fx = swordCast.fx

	if not fx or not not fx.finished then
		fx = M.charge(bf, owner)
		swordCast.fx = fx
	end

	M.place(bf, owner, fx)

	fx.state, fx.releaseT = "release", fx.t or 0
	fx.skyY = bf.area and bf.area.y and bf.area.y + 2 or nil

	local v1 = M.wards(bf, owner, a2, distFn)

	if not v1[1] then
		v1[1] = {
			ally = owner
		}
	end

	local v2 = {
		fall = {},
		broke = {}
	}

	for i, item in ipairs(v1) do
		local v3, v4, v5 = M.spot(bf, item.ally, item.enemy, fx.pixel)
		local v6 = {
			state = "fall",
			kind = "guardian_sword",
			t = -(i - 1) * (tonumber(runtime.stagger) or M.STAGGER),
			dur = math.huge,
			k = i,
			owner = owner,
			ally = item.ally,
			group = v2,
			style = fx.style,
			pixel = fx.pixel,
			sheet = runtime.sheet,
			x = v3,
			footY = v4,
			side = v5,
			hits = {},
			breakHits = {},
			atk = a1 or 0,
			dmgMul = tonumber(runtime.dmgMul) or 0.6,
			breakDmgMul = tonumber(runtime.breakDmgMul) or 0.4,
			maxHits = math.max(1, math.floor(tonumber(runtime.maxHits) or 2)),
			span = tonumber(runtime.duration) or 5,
			skyY = fx.skyY
		}
		local v7, v8 = fn1().frame(v6, v3, v4, 0)

		v6.sky = fx.skyY and math.max(24, math.min(M.FALL_H, v8 - fx.skyY - M.SKY_MARGIN)) or M.FALL_H
		bf.vfx[#bf.vfx + 1] = v6
		fx.swords[i] = v6
	end
end

function M.onAnimation(bf, unit, a1, a2, a3, distFn)
	local skill = unit.skill
	local swordCast = skill and skill.swordCast

	if not swordCast then
		return
	end

	local v1 = M.anim(unit)

	if not M.canAct(unit) or not unit.anim or unit.anim.name ~= v1 then
		M.finish(unit)

		return
	end

	local releaseFrame = tonumber(skill.releaseFrame) or tonumber(M.runtime(unit).releaseFrame) or 6

	if not swordCast.released and releaseFrame <= (unit.anim.frame or 1) then
		unit.anim.frame, unit.anim.t = releaseFrame, 0
		swordCast.released = true

		M.release(bf, unit, a2, a3, distFn, swordCast)

		return
	end

	local animations = a1 and a1.animations and a1.animations[v1]

	if (unit.anim.frame or 1) > (animations and animations.frames or 7) then
		M.finish(unit)
	end
end

local function fn3(bf, a1)
	local guardianSwords = bf and bf._guardianSwords

	for i = #(guardianSwords or {}), 1, -1 do
		if guardianSwords[i] == a1 then
			table.remove(guardianSwords, i)
		end
	end
end

function M.fade(a1, guardianSword)
	if guardianSword.state ~= "fall" and guardianSword.state ~= "guard" then
		return
	end

	guardianSword.state, guardianSword.endT = "fade", guardianSword.t or 0

	fn3(a1, guardianSword)
end

local function fn4(bf, unit, a1, fn, a2, a3, a4)
	for i, item in ipairs(fn1().touching(bf, unit, a1, a2, unit.maxHits)) do
		a2[item.target] = true
		a4[#a4 + 1] = item

		if fn then
			fn(item.target, unit.atk * a3, unit.owner, nil, {
				guardianSwordfall = true,
				battleSkillDamage = true,
				basicAttack = false
			})
		end
	end
end

function M.land(self, skill, a1, fn)
	skill.state, skill.landT = "guard", M.landAt()

	for i, guardianSword in ipairs(self._guardianSwords or {}) do
		if guardianSword.ally == skill.ally then
			M.fade(self, guardianSword)
		end
	end

	self._guardianSwords = self._guardianSwords or {}

	table.insert(self._guardianSwords, skill)
	fn4(self, skill, a1, fn, skill.group.fall, skill.dmgMul, skill.hits)
end

function M.tryBlock(bf, ally, a1, a2, a3, fn)
	local guardianSwords = bf and bf._guardianSwords

	if not guardianSwords or not guardianSwords[1] or (tonumber(a1) or 0) <= 0 or not moonlit_memory.direct(ally, a2, a3) then
		return false
	end

	local unit = M.guard(bf, ally)

	if not unit then
		return false
	end

	local awakeningParam = require("src.game.awakening").param(unit.owner, "W29", "second_block_pct")

	if awakeningParam > 0 then
		unit.awakeningBlocks = (unit.awakeningBlocks or 0) + 1

		if unit.awakeningBlocks == 1 then
			ally.blockT = math.max(ally.blockT or 0, 0.4)

			return true
		end

		a3.awakeningSwordReduction = awakeningParam / 100
	end

	unit.state, unit.endT = "break", unit.t or 0

	fn3(bf, unit)
	fn4(bf, unit, nil, fn, unit.group.broke, unit.breakDmgMul, unit.breakHits)

	ally.blockT = math.max(ally.blockT or 0, 0.4)
	ally.hpbarShowT = math.max(ally.hpbarShowT or 0, 0.6)
	ally.hitFlash = {
		t = 0,
		dur = 0.12,
		color = {
			0.85,
			0.95,
			1
		}
	}

	return awakeningParam <= 0
end

function M.track(a1, skill, a2, fn)
	if skill.finished then
		return
	end

	local elapsed = skill.t or 0

	if skill.state == "fall" then
		if elapsed >= M.landAt() - 1e-09 then
			M.land(a1, skill, a2, fn)
		end

		return
	end

	if skill.state == "guard" then
		if not isUnitAlive(skill.ally) or elapsed - (skill.landT or 0) >= skill.span - 1e-09 then
			M.fade(a1, skill)
		end

		return
	end

	if elapsed - (skill.endT or 0) >= (skill.state == "break" and M.BREAK or M.FADE) then
		skill.finished = true
	end
end

function M.trackCast(bf, fx)
	if isUnitAlive(fx.owner) then
		M.place(bf, fx.owner, fx)
	end

	if fx.state == "release" and (fx.t or 0) - (fx.releaseT or 0) >= M.LINGER then
		fx.finished = true
	end
end

function M.endBattle(bf)
	for i, unit in ipairs(bf and bf.allies or {}) do
		if unit.skill and unit.skill.kind == "GuardianSwordfall" and unit.skill.swordCast then
			M.finish(unit)
		end
	end

	for j, item in ipairs(bf and bf.vfx or {}) do
		if item.kind == "guardian_swordfall" or item.kind == "guardian_sword" then
			item.finished = true
		end
	end

	if bf then
		bf._guardianSwords = nil
	end
end

return M
