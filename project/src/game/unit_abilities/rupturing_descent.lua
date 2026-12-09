-- Submodule: src.game.unit_abilities.rupturing_descent

local duelist_skill_targeting = require("src.game.unit_abilities.duelist_skill_targeting")
local corpse_slam = require("src.game.unit_abilities.corpse_slam")
local chain_spear = require("src.game.unit_abilities.chain_spear")

local M = {
	ECHO_R = 30,
	LINGER = 1.9,
	GAP = 4,
	ECHO_DELAY = 0.14,
	ECHO_T = 0.42,
	REACH = 30,
	BAND = 9,
	SWEEP = 0.22,
	FLAT = 0.42,
	HEIGHT = 58,
	STEPS = {
		0.13,
		0.52,
		0.26,
		0.18,
		0.18,
		0.18,
		0.18,
		0.09,
		0.09,
		0.39,
		0.16,
		0.16
	},
	T = {}
}
local total = 0

for i, item in ipairs(M.STEPS) do
	if i == 3 then
		M.T.rise = total
	end

	if i == 4 then
		M.T.air = total
	end

	if i == 8 then
		M.T.fall = total
	end

	if i == 10 then
		M.T.slam = total
	end

	total = total + item
end

M.T.total = total
M.canAct = chain_spear.canAct

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and (unit.hp or 0) > 0 and not unit._venomMawSwallowed
end

local function fn1(a1)
	a1 = math.max(0, math.min(1, a1))

	return a1 * a1 * (3 - 2 * a1)
end

local function fn2(bf)
	return math.max(1, require("src.game.projectiles").spellblade_vortex.drawSize(bf) / 32)
end

function M.runtime(unit)
	return require("src.game.awakening").runtime(unit)
end

function M.anim(unit)
	return unit.skill and unit.skill.activeAnim or M.runtime(unit).activeAnim or "attack2"
end

function M.matches(unit)
	return unit ~= nil and unit.skill ~= nil and unit.skill.kind == "RupturingDescent"
end

function M.frameAt(a1)
	local total2 = 0

	for j, item2 in ipairs(M.STEPS) do
		if a1 < total2 + item2 or j == #M.STEPS then
			return j, math.max(0, a1 - total2)
		end

		total2 = total2 + item2
	end
end

local function fn3(bf, a1)
	if bf.entityGroundPoint then
		return bf:entityGroundPoint(a1)
	end

	return a1.x or 0, (a1.y or 0) + 16
end

function M.landing(bf, unit, enemy)
	if not unit._bodyColX or not unit._bodyColW or not enemy._bodyColX or not enemy._bodyColW then
		return unit.x or 0, unit.y or 0, (enemy.x or 0) >= (unit.x or 0) and 1 or -1
	end

	local separationBodyDeltaX = require("src.game.combat").separation.bodyDeltaX(unit, enemy) >= 0 and 1 or -1
	local v1 = enemy._bodyColX + enemy._bodyColW * 0.5 - separationBodyDeltaX * ((enemy._bodyColW + unit._bodyColW) * 0.5 + M.GAP)
	local v2 = (unit.x or 0) + v1 - (unit._bodyColX + unit._bodyColW * 0.5)
	local v3 = enemy.y or unit.y or 0

	if (v2 - (unit.x or 0)) * separationBodyDeltaX < 0 then
		v2 = unit.x or 0
	end

	for j, unit2 in ipairs(bf.enemies or {}) do
		if unit2 ~= enemy and unit2.isCrystalGuardWall and isUnitAlive(unit2) and ((unit2.x or 0) - (unit.x or 0)) * ((unit2.x or 0) - v2) <= 0 then
			return nil
		end
	end

	local v4, v5 = require("src.game.combat").stage6_rift.clampDestinationToLane(bf, unit, v2, v3)

	if math.abs((v5 or v3) - v3) > 0.5 then
		return nil
	end

	return v2, v3, separationBodyDeltaX
end

function M.reaches(bf, a1, a2, a3, a4, pixel)
	local v1, v2 = fn3(bf, a1)
	local v3 = a4 * M.FLAT
	local v4 = v2 - a3

	if v3 <= 0 or v3 < math.abs(v4) then
		return false
	end

	local v5 = a4 * math.sqrt(1 - (v4 / v3)^2)
	local v6 = a2 - v5
	local v7 = v2 - M.BAND * pixel
	local v8 = a2 + v5
	local v9 = v2 + pixel

	if corpse_slam.touches(bf, a1, v6, v7, v8, v9) then
		return true
	end

	local bodyColX = a1._bodyColX
	local bodyColY = a1._bodyColY
	local bodyColW = a1._bodyColW
	local bodyColH = a1._bodyColH

	if not bodyColX or not bodyColY or not bodyColW or not bodyColH or a1.isCrystalGuardWall or bodyColW <= require("src.game.combat").skill_reach.BODY_HALF * 2 then
		return false
	end

	return bodyColX < v8 and v6 < bodyColX + bodyColW and bodyColY < v9 and v7 < bodyColY + bodyColH
end

function M.landedBeside(unit, enemy)
	local owner = unit.owner
	local descent = owner and owner.skill and owner.skill.descent

	return descent ~= nil and descent.fx == unit and duelist_skill_targeting.inContact(owner, enemy)
end

function M.pick(bf, unit, fn, distFn)
	distFn = distFn or bf._awakeningMetric

	local range = tonumber(M.runtime(unit).range) or 110
	local v1 = fn2(bf)
	local v2, v3 = fn3(bf, unit)
	local v4 = v2 - (unit.x or 0)
	local v5 = v3 - (unit.y or 0)
	local v6 = (tonumber(M.runtime(unit).reach) or M.REACH) * v1

	local function distSq(enemy3)
		return distFn and distFn(unit, enemy3) or ((enemy3.x or 0) - (unit.x or 0))^2 + ((enemy3.y or 0) - (unit.y or 0))^2
	end

	local function fn7(enemy3)
		return isUnitAlive(enemy3) and (not fn or fn(enemy3, unit, bf)) and (not _G.__slotStage6RiftTargetAllowed or _G.__slotStage6RiftTargetAllowed(bf, unit, enemy3))
	end

	local v7

	for j, enemy in ipairs(bf.enemies or {}) do
		if fn7(enemy) then
			local v8 = distSq(enemy)

			if v8 <= range * range then
				local v9, v10, v11 = M.landing(bf, unit, enemy)

				if not v9 then
					v9, v10, v11 = unit.x or 0, unit.y or 0, (enemy.x or 0) >= (unit.x or 0) and 1 or -1
				end

				local v12 = v9 + v4
				local v13 = v10 + v5
				local count = 0

				for k, enemy2 in ipairs(bf.enemies or {}) do
					if fn7(enemy2) then
						local v14, v15 = fn3(bf, enemy2)

						if ((v14 - v12) / (v6 + 10))^2 + ((v15 - v13) / (v6 * M.FLAT + 4))^2 <= 1 then
							count = count + 1
						end
					end
				end

				if not v7 or count > v7.n or count == v7.n and v8 < v7.d then
					v7 = {
						e = enemy,
						d = v8,
						n = count,
						x = v9,
						y = v10,
						side = v11
					}
				end
			end
		end
	end

	if v7 then
		return v7.e, v7.x, v7.y, v7.side
	end
end

function M.bodyX(bf, unit)
	local getUnitAssetForAlly = bf.getUnitAssetForAlly and bf:getUnitAssetForAlly(unit)
	local bodyBounds = getUnitAssetForAlly and getUnitAssetForAlly.bodyBounds

	if not bodyBounds then
		return nil
	end

	local battle = bf.ui and bf.ui.battle
	local allySize32 = tonumber(battle and battle.allySize32) or 64

	if allySize32 <= 0 then
		allySize32 = 64
	end

	local v1, v2, v3 = require("src.ui.widgets").sprite_anchor.allyTransform(unit, getUnitAssetForAlly, allySize32, battle)
	local v4 = bodyBounds.x + bodyBounds.w * 0.5

	if (tonumber(unit.facing) or 1) < 0 then
		v4 = (getUnitAssetForAlly.frameW or 32) - v4
	end

	return v1 + v4 * v3
end

local function fn4(unit, sx, sy)
	local v1 = sx - (unit.x or 0)
	local v2 = sy - (unit.y or 0)

	if v1 == 0 and v2 == 0 then
		return
	end

	unit.x, unit.y = sx, sy

	for j, item2 in ipairs({
		"colX",
		"_bodyColX"
	}) do
		if unit[item2] then
			unit[item2] = unit[item2] + v1
		end
	end

	for k, item3 in ipairs({
		"colY",
		"_bodyColY"
	}) do
		if unit[item3] then
			unit[item3] = unit[item3] + v2
		end
	end
end

function M.liftOff(bf, unit)
	if rawget(unit, "_skyborne") then
		return
	end

	unit._skyborne = {
		skyborne = true
	}

	for j, enemy in ipairs(bf.enemies or {}) do
		if enemy.target == unit or enemy.pendingTarget == unit then
			for k, item2 in ipairs({
				"shotPending",
				"pendingTarget",
				"_pendingGoblinHit",
				"_pendingOrcHit",
				"_meleeLoop",
				"_pendingHowlHit",
				"_pendingFirebreatherHit",
				"_pendingLizardHunterThrow",
				"_pendingJesterPrankHit"
			}) do
				if item2 ~= "shotPending" and item2 == "_meleeLoop" then
					-- block empty
				end

				enemy[item2] = nil
			end

			enemy.target = nil
		end
	end

	for i2, proj in ipairs(bf.projectiles or {}) do
		if proj.target == unit and proj.owner and proj.owner.side == "enemy" then
			proj.alive = false
		end
	end
end

function M.land(unit)
	unit._skyborne = nil
end

function M.awaited(bf)
	for j, unit in ipairs(bf and bf.allies or {}) do
		if rawget(unit, "_skyborne") and isUnitAlive(unit) then
			return true
		end
	end

	return false
end

function M.finish(unit)
	unit._skyborne = nil

	local skill = unit.skill

	if skill then
		skill.state, skill.active, skill.descent, skill.cdT = nil, false, nil, require("src.game.combat").chain_casting.reset(skill)
	end

	unit._casting, unit._suppressAttack = false, false
	unit._forceAnim, unit._forceAnimT = nil, 0
	unit._jumpYOffset, unit._shakeX = nil

	if unit.anim and unit.anim.name == M.anim(unit) then
		unit.anim.name, unit.anim.frame, unit.anim.t = "idle", 1, 0
	end
end

function M.place(bf, fx)
	local owner = fx.owner

	if not isUnitAlive(owner) then
		if fx.a then
			fx.a.gone = true
		end

		return
	end

	local spriteAnchorIdleMark = require("src.ui.widgets").sprite_anchor.idleMark
	local v1, v2 = spriteAnchorIdleMark(bf, owner, 1)
	local v3, v4 = spriteAnchorIdleMark(bf, owner, 0)
	local v5, v6 = spriteAnchorIdleMark(bf, owner, 0.5)

	if not v1 then
		v1, v2 = fn3(bf, owner)
		v4, v6 = v2 - 34, v2 - 17
	end

	v1 = M.bodyX(bf, owner) or v1

	local descent = owner.skill and owner.skill.descent

	fx.a = {
		mx = v1,
		feet = v2,
		top = v4,
		mid = v6,
		lift = owner._jumpYOffset or 0,
		face = owner.facing or 1,
		frame = descent and descent.fx == fx and owner.anim and owner.anim.frame or nil,
		ft = descent and descent.fx == fx and descent.ft or nil,
		shake = owner._shakeX
	}

	local dimensionalDuelPose = require("src.game.unit_abilities").dimensional_duel.pose(bf, owner)

	if dimensionalDuelPose.quad then
		fx.a.pose = dimensionalDuelPose
	end

	if descent and descent.fx == fx then
		fx.cast = descent.t
	end
end

function M.enemyPose(bf, unit)
	local targetCover = require("src.game.projectiles").spellblade_vortex.targetCover(bf, unit)
	local getUnitAssetForEnemy = bf.getUnitAssetForEnemy and bf:getUnitAssetForEnemy(unit) or bf.assets and bf.assets.units and bf.assets.units[unit.skin or unit.kind]

	if not targetCover or not getUnitAssetForEnemy or not getUnitAssetForEnemy.quads or not getUnitAssetForEnemy.animations then
		return nil
	end

	local name = unit.anim and unit.anim.name or "idle"

	if not getUnitAssetForEnemy.animations[name] then
		name = getUnitAssetForEnemy.animations.walk and "walk" or "idle"
	end

	local quads = getUnitAssetForEnemy.quads[name]
	local frame = quads and quads[math.max(1, math.min(#quads, unit.anim and unit.anim.frame or 1))]

	if not frame then
		return nil
	end

	return {
		asset = getUnitAssetForEnemy,
		quad = frame,
		x0 = targetCover.ox,
		y0 = targetCover.oy,
		dx = targetCover.ux,
		dy = targetCover.uy
	}
end

local function fn5(bf, owner, unit)
	local fx = {
		t = 0,
		_spellEchoSeen = false,
		kind = "rupturing_descent",
		dur = math.huge,
		owner = owner,
		target = unit.target,
		style = M.runtime(owner).style,
		pixel = fn2(bf),
		hits = {},
		echoes = {},
		echoHits = {},
		got = {},
		struck = {},
		seed = math.floor((owner.x or 0) * 3 + (owner.y or 0) * 7) % 89
	}
	local pixel = fx.pixel
	local v1, v2 = fn3(bf, owner)

	fx.lx, fx.ly = v1 + (unit.lx - (owner.x or 0)), v2 + (unit.ly - (owner.y or 0))

	local runtime = M.runtime(owner)

	fx.reach, fx.echoR = tonumber(runtime.reach) or M.REACH, tonumber(runtime.echoReach) or M.ECHO_R
	fx.heightCells, fx.swordCell = tonumber(runtime.height) or M.HEIGHT, runtime.swordCell
	fx.height = fx.heightCells * pixel
	bf.vfx = bf.vfx or {}
	bf.vfx[#bf.vfx + 1] = fx
	unit.fx = fx

	M.place(bf, fx)

	return fx
end

function M.updateCast(bf, unit, dt, fn, distFn)
	local skill = unit.skill

	if not M.canAct(unit) then
		if skill.descent then
			M.finish(unit)
		end

		return
	end

	if skill.descent then
		return M.advance(bf, unit, skill.descent, dt)
	end

	skill.cdT = math.min(skill.cd or 8, (skill.cdT or 0) + dt)

	if skill.cdT < (skill.cd or 8) then
		return
	end

	skill.ready = true

	if not unit.anim then
		return
	end

	local target, v1, v2, v3 = M.pick(bf, unit, fn, distFn)

	if not target then
		return
	end

	require("src.game.combat").chain_casting.begin(unit)

	skill.state, skill.active, skill.ready, skill.cdT = "active", true, false, require("src.game.combat").chain_casting.reset(skill)

	local unit2 = {
		t = 0,
		ft = 0,
		target = target,
		sx = unit.x or 0,
		sy = unit.y or 0,
		lx = v1,
		ly = v2,
		face = v3
	}

	skill.descent = unit2
	unit._pendingDuelistHit, unit.shotPending, unit.pendingTarget = nil, false

	fn5(bf, unit, unit2)
	M.advance(bf, unit, unit2, 0)
end

function M.advance(bf, unit, unit2, dt)
	unit2.t = unit2.t + dt

	local v1 = M.anim(unit)
	local v2, v3 = M.frameAt(unit2.t)

	unit2.ft = v3
	unit.anim.name, unit.anim.frame, unit.anim.t, unit.anim.reverse = v1, v2, 0
	unit.anim._desynced = true
	unit._casting, unit._suppressAttack = true, true
	unit._forceAnim, unit._forceAnimT = v1, math.max(0.2, dt + 0.1)
	unit.facing, unit._attackFacing = unit2.face, unit2.face
	unit._kb, unit._pendingDuelistHit, unit.shotPending, unit.pendingTarget = nil, nil, false

	local v4 = fn2(bf)
	local v5 = M.T
	local sx = unit2.sx
	local sy = unit2.sy
	local v6 = 0
	local v7
	local height = tonumber(M.runtime(unit).height) or M.HEIGHT

	if unit2.t < v5.rise then
		if v2 == 2 then
			v7 = (math.floor(v3 * 22) % 2 == 0 and 1 or -1) * 0.5 * v4 * fn1(v3 / 0.12)
		end
	elseif unit2.t < v5.air then
		local v8 = (unit2.t - v5.rise) / (v5.air - v5.rise)
		local v9 = fn1(v8)

		sx, sy = unit2.sx + (unit2.lx - unit2.sx) * v9, unit2.sy + (unit2.ly - unit2.sy) * v9
		v6 = height * v4 * (1 - (1 - v8) * (1 - v8))
	elseif unit2.t < v5.fall then
		sx, sy = unit2.lx, unit2.ly
		v6 = height * v4 + math.sin((unit2.t - v5.air) / (v5.fall - v5.air) * math.pi) * v4
	elseif unit2.t < v5.slam then
		local v10 = (unit2.t - v5.fall) / (v5.slam - v5.fall)

		sx, sy = unit2.lx, unit2.ly
		v6 = height * v4 * (1 - v10 * v10)
	else
		sx, sy = unit2.lx, unit2.ly

		if not unit2.slammed then
			M.slam(bf, unit, unit2)
		end
	end

	fn4(unit, sx, sy)

	if not (unit2.t >= v5.rise) or not (unit2.t < v5.slam) then
		M.land(unit)
	else
		M.liftOff(bf, unit)
	end

	unit._jumpYOffset = v6 > 0 and v6 or nil
	unit._shakeX = v7

	if unit2.fx then
		M.place(bf, unit2.fx)
	end

	if unit2.t >= v5.total then
		M.finish(unit)
	end
end

function M.slam(bf, unit, unit2)
	unit2.slammed = true

	M.land(unit)

	local fx = unit2.fx

	if not fx then
		return
	end

	unit._jumpYOffset = nil

	M.place(bf, fx)

	fx.impactAt, fx.ix, fx.iy = fx.t or 0, fx.a.mx, fx.a.feet
	fx.atk = unit2.atk or unit.dmg or 5
end

function M.frameDuration(unit, a1, a2)
	local skill = unit.skill

	if skill and skill.descent and unit.anim and unit.anim.name == M.anim(unit) then
		return 99, 1
	end

	return a1, a2
end

function M.onAnimation(a1, unit, a2, a3)
	local descent = unit.skill and unit.skill.descent

	if descent then
		descent.atk = a3
	end
end

local function fn6(bf, unit, target, a1, fn, a2)
	if fn then
		fn(target, (unit.atk or 5) * a1, unit.owner, nil, a2)
	end
end

function M.sweep(bf, unit, fn, fn7)
	local v1 = (unit.t or 0) - unit.impactAt
	local runtime = M.runtime(unit.owner)
	local maxTargets = tonumber(runtime.maxTargets) or 3

	if v1 > M.SWEEP or maxTargets <= #unit.hits then
		return
	end

	local pixel = unit.pixel or 2
	local v2 = (unit.reach or M.REACH) * pixel * (1 - (1 - math.min(1, v1 / M.SWEEP))^2)
	local list = {}

	for j, unit2 in ipairs(bf.enemies or {}) do
		if not unit.struck[unit2] and isUnitAlive(unit2) and (not fn or fn(unit2, unit.owner, bf)) and (M.reaches(bf, unit2, unit.ix, unit.iy, v2, pixel) or M.landedBeside(unit, unit2)) then
			local v3, v4 = fn3(bf, unit2)

			list[#list + 1] = {
				e = unit2,
				d = (v3 - unit.ix)^2 + ((v4 - unit.iy) / M.FLAT)^2
			}
		end
	end

	table.sort(list, function(a, b)
		return a.d < b.d
	end)

	for k, item2 in ipairs(list) do
		if maxTargets <= #unit.hits then
			break
		end

		local unit3 = item2.e
		local v5, v6 = fn3(bf, unit3)
		local spriteAnchorIdleMark = require("src.ui.widgets").sprite_anchor.idleMark
		local v7, v8 = spriteAnchorIdleMark(bf, unit3, 1)
		local v9, v10 = spriteAnchorIdleMark(bf, unit3, 0.5)

		unit.struck[unit3] = true

		local v11 = {
			target = unit3,
			at = unit.t,
			x = v7 or v5,
			y = v8 or v6,
			cy = v10 or v6 - 16,
			pose = M.enemyPose(bf, unit3)
		}

		unit.hits[#unit.hits + 1] = v11
		unit.echoes[#unit.echoes + 1] = {
			src = unit3,
			at = unit.t + M.ECHO_DELAY,
			x = v11.x,
			y = v11.y,
			cy = v11.cy,
			got = {}
		}

		fn6(bf, unit, unit3, tonumber(runtime.dmgMul) or 1.8, fn7, {
			rupturingDescent = true,
			battleSkillDamage = true,
			basicAttack = false,
			awakeningDescentSlam = true
		})
	end
end

function M.echo(bf, unit, fn, fn7)
	local runtime = M.runtime(unit.owner)
	local echoMax = tonumber(runtime.echoMax) or 2
	local pixel = unit.pixel or 2

	for j, echoe in ipairs(unit.echoes) do
		local v1 = (unit.t or 0) - echoe.at

		if v1 >= 0 and v1 <= M.ECHO_T then
			local v2 = (unit.echoR or M.ECHO_R) * pixel * (1 - (1 - v1 / M.ECHO_T)^2)

			for k, item2 in ipairs(unit.hits) do
				local target = item2.target

				if target ~= echoe.src and not echoe.got[target] and echoMax > (unit.got[target] or 0) and isUnitAlive(target) and (not fn or fn(target, unit.owner, bf)) and M.reaches(bf, target, echoe.x, echoe.y, v2, pixel) then
					echoe.got[target] = true
					unit.got[target] = (unit.got[target] or 0) + 1
					unit.echoHits[#unit.echoHits + 1] = {
						target = target,
						at = unit.t,
						from = echoe.src
					}

					fn6(bf, unit, target, tonumber(runtime.echoMul) or 0.6, fn7, {
						rupturingEcho = true,
						battleSkillDamage = true,
						basicAttack = false
					})
				end
			end
		end
	end
end

function M.track(bf, unit, fn, fn7)
	local elapsed = unit.t or 0
	local skill = unit.owner and unit.owner.skill
	local v1 = skill and skill.descent and skill.descent.fx == unit

	if not unit.impactAt and not v1 then
		unit.cutAt = unit.cutAt or elapsed

		if unit.a then
			unit.a.lift = 0
		end

		if elapsed - unit.cutAt > 0.6 then
			unit.finished = true
		end

		return
	end

	if not v1 and (not unit.impactAt or elapsed - unit.impactAt < 0.6) then
		M.place(bf, unit)
	end

	if unit.impactAt then
		if elapsed - unit.impactAt < 1.4 then
			for j, item2 in ipairs(unit.hits) do
				if isUnitAlive(item2.target) then
					item2.pose = M.enemyPose(bf, item2.target) or item2.pose
				end
			end
		end

		M.sweep(bf, unit, fn, fn7)
		M.echo(bf, unit, fn, fn7)

		if elapsed - unit.impactAt > M.LINGER then
			unit.finished = true
		end
	end
end

function M.endBattle(bf)
	for j, unit in ipairs(bf and bf.allies or {}) do
		if M.matches(unit) and unit.skill.descent then
			M.finish(unit)
		end
	end

	for k, item2 in ipairs(bf and bf.vfx or {}) do
		if item2.kind == "rupturing_descent" then
			item2.finished = true
		end
	end
end

return M
