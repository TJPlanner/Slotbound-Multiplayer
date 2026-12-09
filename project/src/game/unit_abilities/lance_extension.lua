-- Submodule: src.game.unit_abilities.lance_extension

local chain_spear = require("src.game.unit_abilities.chain_spear")

local M = {
	SPARE = 0.3,
	STEP = 0.08,
	HAND = 22,
	THRUST = 0.6,
	HOLD = 1000000000,
	WAIT = 0.5,
	DEPTH = 10,
	SLACK = 4
}

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and (unit.hp or 1) > 0 and not unit._venomMawSwallowed
end

M.canAct = chain_spear.canAct

function M.runtime(unit)
	return require("src.game.awakening").runtime(unit)
end

function M.extended(unit)
	local skill = unit and unit.skill

	return skill and skill.kind == "LanceExtension" and skill.lancePhase == "extended" or false
end

local s1 = {}

function M.useSheet(a1, a2)
	s1[a1] = a2
end

function M.sheet(a1)
	if not a1 then
		return nil
	end

	if s1[a1] == nil then
		local ok, res = pcall(function()
			return love.image.newImageData(a1)
		end)

		s1[a1] = ok and res or false
	end

	return s1[a1] or nil
end

local function fn1(a1, a2, a3, a4)
	local v1
	local v2

	for i = 0, a4 - 1 do
		local pxR, pxG, pxB, pxA = a1:getPixel(a2, a3 + i)

		if pxA > 0 then
			if v2 and v2 < i - 1 then
				return nil
			end

			v1, v2 = v1 or i, i
		end
	end

	return v1, v2
end

function M.composite(getUnitAssetForAlly, skill)
	if not getUnitAssetForAlly or not getUnitAssetForAlly.imageData or not getUnitAssetForAlly.quads or not skill or not skill.riseSheet or not skill.skillSheet then
		return nil
	end

	local v1 = M.sheet(skill.riseSheet)
	local v2 = M.sheet(skill.skillSheet)

	if not v1 or not v2 then
		return nil
	end

	local lanceComposite = getUnitAssetForAlly._lanceComposite

	if lanceComposite and lanceComposite.riseData == v1 and lanceComposite.skillData == v2 then
		return lanceComposite
	end

	local activeAnim = getUnitAssetForAlly.quads[skill.activeAnim or "attack2"]
	local swingAnim = getUnitAssetForAlly.quads[skill.swingAnim or "attack3"]

	if not activeAnim or not swingAnim or not activeAnim[1] or not swingAnim[1] then
		return nil
	end

	local frameH = getUnitAssetForAlly.frameH or 32
	local frameW = getUnitAssetForAlly.frameW or 32
	local joinW = tonumber(skill.joinW) or v1:getHeight()
	local joinX = tonumber(skill.joinX) or 30
	local v3 = math.max(0, joinX + joinW - frameW)
	local weight = 2 * v3 + frameW
	local riseFrom = tonumber(skill.riseFrom) or 5
	local v4 = {
		riseData = v1,
		skillData = v2,
		w = weight,
		h = frameH,
		pad = v3,
		join = joinX,
		steps = riseFrom - 1 + math.floor(v1:getWidth() / joinW),
		rise = {},
		skill = {},
		swing = {},
		hit = {},
		lift = {}
	}
	local list = {}

	for i = riseFrom, v4.steps do
		list[#list + 1] = {
			activeAnim[math.min(i, #activeAnim)],
			v1,
			i - riseFrom + 1
		}
		v4.rise[i] = #list
	end

	for j, item in ipairs(skill.swingSkill or {}) do
		list[#list + 1] = {
			swingAnim[item],
			v2,
			j
		}
		v4.skill[j] = #list

		local swing = v4.swing[item] or {
			j,
			j
		}

		swing[1], swing[2] = math.min(swing[1], j), math.max(swing[2], j)
		v4.swing[item] = swing
	end

	local imgData = love.image.newImageData(weight * #list, frameH)

	for k, item2 in ipairs(list) do
		local v5 = item2[1]
		local v6 = item2[2]
		local v7 = item2[3]
		local v8 = (k - 1) * weight
		local v9
		local v10
		local v11
		local v12

		if v5 then
			v9, v10, v11, v12 = v5:getViewport()

			for i2 = 0, math.min(v12, frameH) - 1 do
				for i3 = 0, v11 - 1 do
					local pxR, pxG, pxB, pxA = getUnitAssetForAlly.imageData:getPixel(v9 + i3, v10 + i2)

					if pxA > 0 then
						imgData:setPixel(v8 + v3 + i3, i2, pxR, pxG, pxB, pxA)
					end
				end
			end
		end

		local v13 = (v7 - 1) * joinW
		local v14 = math.min(v6:getHeight(), frameH)
		local v15 = 0

		if skill.alignSeam and v5 and joinX < v11 then
			local v16

			for i4 = 0, joinW - 1 do
				if fn1(v6, v13 + i4, 0, v14) then
					v16 = i4

					break
				end
			end

			local v17, v18 = fn1(getUnitAssetForAlly.imageData, v9 + joinX, v10, math.min(v12, frameH))
			local v19
			local v20

			if v16 then
				v19, v20 = fn1(v6, v13 + v16, 0, v14)
			end

			if v17 and v19 and v18 - v17 == v20 - v19 then
				v15 = v17 - v19
			end
		end

		v4.lift[k] = v15

		for i5 = 0, v14 - 1 do
			for i6 = 0, math.min(joinW, weight - v3 - joinX) - 1 do
				local pxR2, pxG2, pxB2, pxA2 = v6:getPixel(v13 + i6, i5)

				if pxA2 > 0 and i5 + v15 >= 0 and frameH > i5 + v15 then
					imgData:setPixel(v8 + v3 + joinX + i6, i5 + v15, pxR2, pxG2, pxB2, pxA2)
				end
			end
		end
	end

	local v21 = {}

	for i7, item3 in ipairs(skill.swingSkill or {}) do
		if item3 == (tonumber(skill.hitFrame) or 4) then
			local v22 = (v4.skill[i7] - 1) * weight

			for i8 = 0, frameH - 1 do
				for i9 = 0, weight - 1 do
					local pxR3, pxG3, pxB3, pxA3 = imgData:getPixel(v22 + i9, i8)

					if pxA3 > 0 and not v21[i8 * weight + i9] then
						v21[i8 * weight + i9] = true
						v4.hit[#v4.hit + 1] = {
							i9 - v3,
							i8
						}
					end
				end
			end
		end
	end

	v4.line = {}

	local handX = tonumber(skill.handX) or M.HAND

	for i10 = 1, #list do
		local v23 = (i10 - 1) * weight
		local v24 = -1
		local v25 = 0
		local v26 = 0

		for i11 = weight - 1, 0, -1 do
			for i12 = 0, frameH - 1 do
				local pxR4, pxG4, pxB4, pxA4 = imgData:getPixel(v23 + i11, i12)

				if pxA4 > 0 then
					v25, v26 = v25 + i12, v26 + 1
				end
			end

			if v26 > 0 then
				v24 = i11

				break
			end
		end

		local v27
		local v28 = handX + v3

		for i13 = frameH - 1, 0, -1 do
			local pxR5, pxG5, pxB5, pxA5 = imgData:getPixel(v23 + v28, i13)

			if pxA5 > 0 then
				local v29 = i13

				while v29 > 0 and select(4, imgData:getPixel(v23 + v28, v29 - 1)) > 0 do
					v29 = v29 - 1
				end

				v27 = (v29 + i13) * 0.5

				break
			end
		end

		v4.line[i10] = {
			x0 = handX,
			y0 = v27 or v26 > 0 and v25 / v26 or frameH * 0.8,
			x1 = v24 - v3,
			y1 = v26 > 0 and v25 / v26 or frameH * 0.8
		}
	end

	v4.data = imgData
	getUnitAssetForAlly._lanceComposite = v4

	return v4
end

function M.reaches(self, unit, target, fn, a1)
	if not isUnitAlive(target) or target.side == unit.side then
		return false
	end

	if fn and not fn(target, unit, self) then
		return false
	end

	if self._meleeLaneAligned and not self._meleeLaneAligned(unit, target) then
		return false
	end

	local spellbladeVortexDrawSize = require("src.game.projectiles").spellblade_vortex.drawSize(self) / 32

	return require("src.game.unit_abilities").prism_spear_basic.touches(self, unit, target, "lance", (a1 or 0) * spellbladeVortexDrawSize)
end

local function fn2(skill, runtime)
	return tonumber(skill.animationSpeed or runtime.animationSpeed) or M.STEP
end

local function fn3(unit, dt)
	unit._casting, unit._suppressAttack = true, true
	unit._forceAnim, unit._forceAnimT = "attack2", math.max(0.2, (dt or 0) + 0.1)
end

local function fn4(unit)
	unit._casting, unit._suppressAttack = false, false

	if unit._forceAnim == "attack2" then
		unit._forceAnim, unit._forceAnimT = nil, 0
	end
end

local function fn5(unit, a1, a2, a3)
	local anim = unit.anim

	anim.name, anim.frame, anim.reverse, anim._desynced = a1, a2, nil, true

	if not a3 then
		anim.t = 0
	end
end

local function fn6(unit, getUnitAssetForAlly, skill, a1, a2)
	local activeAnim = getUnitAssetForAlly.quads[skill.activeAnim or "attack2"]

	unit.skill.lanceStep = a1

	fn5(unit, skill.activeAnim or "attack2", math.max(1, math.min(a1, #activeAnim)), a2)
end

function M.drop(unit, a1)
	local skill = unit.skill
	local lancePhase = skill.lancePhase

	skill.lancePhase, skill.lanceStep, skill.lanceSwing = nil

	if skill.state == "active" then
		skill.state = nil
	end

	if lancePhase == "extend" or lancePhase == "retract" then
		fn4(unit)
	end

	local anim = unit.anim

	if anim and not a1 and (anim.name == "attack2" or anim.name == "attack3") then
		fn5(unit, "idle", 1)
	end
end

function M.cast(unit, skill, runtime)
	require("src.game.combat").chain_casting.begin(unit)

	skill.cdT, skill.ready = require("src.game.combat").chain_casting.reset(skill), false
	skill.lanceLeft = tonumber(runtime.duration or skill.dur) or 3

	if not skill.lancePhase then
		skill.state, skill.lanceFresh = "active", true
	end
end

function M.retract(unit, getUnitAssetForAlly, runtime, a1)
	local skill = unit.skill

	skill.lancePhase, skill.lanceSwing = "retract"

	fn3(unit)
	fn6(unit, getUnitAssetForAlly, runtime, a1.steps)
end

local function fn7(a1, unit, dt, fn)
	local skill = unit.skill
	local runtime = M.runtime(unit)

	skill.cdT = math.min(skill.cd or 7, (skill.cdT or 0) + dt)

	if skill.cdT >= (skill.cd or 7) then
		skill.ready = true
	end

	if (skill.lanceLeft or 0) > 0 and not skill.lanceFresh then
		skill.lanceLeft = math.max(0, skill.lanceLeft - dt)
	end

	local getUnitAssetForAlly = a1.getUnitAssetForAlly and a1:getUnitAssetForAlly(unit)
	local v1 = getUnitAssetForAlly and M.composite(getUnitAssetForAlly, runtime)
	local anim = unit.anim

	if not isUnitAlive(unit) or not anim or not v1 then
		if skill.lancePhase then
			M.drop(unit)
		end

		skill.lanceLeft, skill.lanceFresh, skill.active = nil

		return
	end

	local lancePhase = skill.lancePhase

	if lancePhase == "extended" and anim.name == "walk" then
		M.drop(unit, true)

		lancePhase = nil
	end

	if not M.canAct(unit) then
		if lancePhase == "extend" or lancePhase == "retract" then
			M.drop(unit)
		end

		skill.lanceFresh = nil
		skill.active = skill.lancePhase ~= nil or (skill.lanceLeft or 0) > 0 or nil

		return
	end

	local v2 = fn2(skill, runtime)

	if lancePhase == "extend" or lancePhase == "retract" then
		if anim.name ~= (runtime.activeAnim or "attack2") then
			M.drop(unit, true)

			skill.active = (skill.lanceLeft or 0) > 0 or nil

			return
		end

		fn3(unit, dt)

		local v3 = math.floor((anim.t or 0) / v2 + 1e-09)

		if v3 < v1.steps then
			fn6(unit, getUnitAssetForAlly, runtime, lancePhase == "extend" and v3 + 1 or v1.steps - v3, true)
		else
			fn4(unit)

			skill.lanceStep = nil

			if lancePhase == "extend" then
				skill.lancePhase, skill.lanceFresh, skill.lanceWait = "extended", nil, 0
				skill.lanceFullAt = require("src.game.combat").battle_speed.x1Now(a1)

				if skill.state == "active" then
					skill.state = nil
				end

				fn5(unit, runtime.swingAnim or "attack3", 1)
			else
				skill.lancePhase = nil

				fn5(unit, "idle", 1)
			end
		end

		skill.active = true

		return
	end

	if lancePhase == "extended" then
		if skill.lanceSwing and anim.name ~= (runtime.swingAnim or "attack3") then
			skill.lanceSwing = nil
		end

		local v4 = M.reaches(a1, unit, unit.target, fn, 0)
		local v5 = v4 or M.reaches(a1, unit, unit.target, fn, M.SLACK)

		skill.lanceWait = (v4 or skill.lanceSwing) and 0 or (skill.lanceWait or 0) + dt

		if skill.ready and v5 then
			M.cast(unit, skill, runtime)
		end

		if not skill.lanceSwing then
			fn5(unit, runtime.swingAnim or "attack3", 1)

			if (skill.lanceLeft or 0) <= 0 or not v5 or skill.lanceWait > M.WAIT then
				M.retract(unit, getUnitAssetForAlly, runtime, v1)
			end
		end

		skill.active = true

		return
	end

	local v6 = (skill.lanceLeft or 0) > v1.steps * v2 + M.SPARE

	if (skill.ready or v6) and anim.name ~= "attack" and anim.name ~= "attack2" and anim.name ~= "attack3" and not unit._pendingSpearHit and M.reaches(a1, unit, unit.target, fn, -M.SLACK - M.DEPTH) then
		if skill.ready then
			M.cast(unit, skill, runtime)
		end

		skill.lancePhase, skill.lanceSwing = "extend"

		fn3(unit, dt)
		fn6(unit, getUnitAssetForAlly, runtime, 1)
	end

	skill.active = skill.lancePhase ~= nil or (skill.lanceLeft or 0) > 0 or nil
end

function M.updateCast(a1, unit, dt, fn)
	fn7(a1, unit, dt, fn)

	local skill = unit.skill

	if skill.lancePhase == skill.lanceSeen then
		skill.lanceT = (skill.lanceT or 0) + dt
	else
		skill.lanceSeen, skill.lanceT = skill.lancePhase, 0
	end

	skill.lanceAge = (skill.lanceAge or 0) + dt
end

function M.thrust(bf, unit, a1)
	local runtime = M.runtime(unit)
	local getUnitAssetForAlly = bf.getUnitAssetForAlly and bf:getUnitAssetForAlly(unit)
	local v1 = getUnitAssetForAlly and M.composite(getUnitAssetForAlly, runtime)

	if not v1 then
		return
	end

	local v2

	for i, item in ipairs(runtime.swingSkill or {}) do
		if item == (tonumber(runtime.hitFrame) or 4) then
			v2 = v1.skill[i]

			break
		end
	end

	local line = v2 and v1.line[v2]

	if not line then
		return
	end

	local SpellbladeVortex = require("src.game.projectiles").spellblade_vortex
	local px, py = SpellbladeVortex.spritePoint(bf, unit, getUnitAssetForAlly, 0, 0, false)
	local v3 = SpellbladeVortex.spritePoint(bf, unit, getUnitAssetForAlly, 1, 0, false)
	local px2, py2 = SpellbladeVortex.spritePoint(bf, unit, getUnitAssetForAlly, line.x1 + 0.5, line.y1 + 0.5, false)
	local px3, py3 = SpellbladeVortex.spritePoint(bf, unit, getUnitAssetForAlly, line.x0 + 0.5, line.y0 + 0.5, false)
	local v4 = {
		kind = "lance_thrust",
		t = 0,
		dur = M.THRUST,
		style = runtime.style,
		owner = unit,
		asset = getUnitAssetForAlly,
		index = v2,
		x = px2,
		y = py2,
		hx = px3,
		hy = py3,
		bx = px,
		by = py,
		dir = px <= v3 and 1 or -1,
		texel = math.max(1, math.abs(v3 - px)),
		hits = {}
	}
	local skill = unit.skill
	local battleSpeedX1Now = require("src.game.combat").battle_speed.x1Now(bf)

	v4.gap = battleSpeedX1Now - (skill and math.max(skill.lanceThrustAt or -9, skill.lanceFullAt or -9) or -9)

	if skill then
		skill.lanceThrustAt = battleSpeedX1Now
	end

	for j, item2 in ipairs(a1 or {}) do
		local px4, py4 = SpellbladeVortex.targetPoint(bf, item2)

		v4.hits[j] = {
			x = px4,
			y = py4,
			first = j == 1
		}
	end

	bf.vfx = bf.vfx or {}
	bf.vfx[#bf.vfx + 1] = v4

	return v4
end

function M.basicAnimation(unit, a1)
	local skill = unit.skill
	local pendingSpearHit = unit._pendingSpearHit

	if not M.extended(unit) or not pendingSpearHit or not pendingSpearHit.basicAttack or not not pendingSpearHit.skillDamage then
		return a1
	end

	local runtime = M.runtime(unit)

	pendingSpearHit.lance, pendingSpearHit.frameGate = true, tonumber(runtime.hitFrame) or 4
	skill.lanceSwing = true

	return runtime.swingAnim or "attack3"
end

function M.frameDuration(unit, a1, a2)
	local skill = unit.skill
	local lancePhase = skill and skill.lancePhase

	if lancePhase == "extend" or lancePhase == "retract" or lancePhase == "extended" and not skill.lanceSwing then
		return M.HOLD, 1
	end

	return a1, a2
end

function M.onAnimation(a1, unit, a2)
	local skill = unit.skill
	local anim = unit.anim
	local runtime = M.runtime(unit).swingAnim or "attack3"

	if not M.extended(unit) or not anim or anim.name ~= runtime then
		return
	end

	local animations = a2 and a2.animations and a2.animations[runtime]

	if (anim.frame or 1) > (animations and animations.frames or 5) then
		anim.frame, anim.t = 1, 0
		skill.lanceSwing = nil
	end
end

function M.guideRange(unit, a1)
	return M.extended(unit) and tonumber(M.runtime(unit).range) or a1
end

function M.share(unit, a1)
	local runtime = M.runtime(unit)

	if a1 <= 1 then
		return tonumber(runtime.dmgMul) or 1.3
	end

	return tonumber(runtime.pierceDmgMul) or 0.6
end

function M.mute(self, a1)
	if a1 <= 1 then
		return nil
	end

	local v1 = {
		self.imprints
	}

	self.imprints = {}

	return v1
end

function M.unmute(self, a1)
	if a1 then
		self.imprints = a1[1]
	end
end

return M
