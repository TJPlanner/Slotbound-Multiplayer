-- Submodule: src.game.enemy_skills.space_guardian

local M = {}
local Stage6Rift = require("src.game.combat").stage6_rift
local s1 = 3
local s2 = 6
local s3 = 2.5
local s4 = 0
local s5 = 0.14
local s6 = "attack2"
local s7 = 12
local s8 = 7

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and not unit._venomMawSwallowed and not unit.isUndyingSoul and (tonumber(unit.hp) == nil or (tonumber(unit.hp) or 0) > 0)
end

local function fn1(unit)
	unit.pendingTarget = nil
	unit.shotPending = false
	unit._meleeLoop = nil
	unit._pendingGoblinHit = nil
	unit._pendingOrcHit = nil
	unit._pendingHowlHit = nil
	unit._pendingJesterPrankHit = nil
end

local function fn2(unit, a1, a2)
	if not unit or not unit.anim then
		return
	end

	unit.anim.name = a1
	unit.anim.frame = math.max(1, math.floor(tonumber(a2) or 1))
	unit.anim.t = 0
	unit.anim.reverse = nil
	unit.anim._desynced = true
end

local function fn3(unit, a1)
	local valType = type(a1) == "table" and a1 or nil

	if valType and (valType.singleProjectile == true or valType.projectileAttack == true or valType.rangedAttack == true) then
		return true
	end

	if not unit then
		return false
	end

	if unit.ranged == true or unit.isRanged == true or unit.attackType == "ranged" then
		return true
	end

	local role = tostring(unit.role or "")

	if role == "archer" or role == "mage" then
		return true
	end

	return (tonumber(unit.distance) or 0) >= 70
end

function M.matches(unit)
	if not unit then
		return false
	end

	local kind = tostring(unit.kind or "")
	local skin = tostring(unit.skin or "")

	return kind == "Space Guardian" or kind == "우주 수호자" or kind == "우주 수호자 (Space Guardian)" or skin == "Space Guardian" or skin == "우주 수호자" or skin == "우주 수호자 (Space Guardian)"
end

local function fn4(unit, spaceGuardianShieldCd)
	unit._spaceGuardianGuardCast = {
		t = 0,
		shieldActivated = false
	}
	unit._spaceGuardianGuardNext = unit._spaceGuardianGuardClock + spaceGuardianShieldCd
	unit._bossSkillBusy = true
	unit._bossSkillManualAnim = true

	fn1(unit)
	fn2(unit, s6, 1)
end

local function fn5(unit)
	local spaceGuardianShieldDur = math.max(0.1, tonumber(unit.spaceGuardianShieldDur) or s3)

	unit._spaceGuardianShieldT = spaceGuardianShieldDur
	unit._spaceGuardianShieldMaxDur = spaceGuardianShieldDur
	unit._spaceGuardianShieldActive = true
	unit._spaceGuardianShieldSpawnBurst = {
		t = 0,
		dur = 0.35
	}

	local list = {}

	for i = 1, 12 do
		local v1 = i / 12 * math.pi * 2 + i * 0.35
		local v2 = 40 + i * 7 % 5 * 10

		table.insert(list, {
			y = 0,
			x = 0,
			vx = math.cos(v1) * v2,
			vy = math.sin(v1) * v2 * 0.7,
			life = 0.3 + i * 3 % 4 * 0.03,
			maxLife = 0.3 + i * 3 % 4 * 0.03,
			isLarge = i % 3 == 0
		})
	end

	unit._spaceGuardianSparks = list
end

local function fn6(unit)
	unit._spaceGuardianGuardCast = nil
	unit._bossSkillBusy = nil
	unit._bossSkillManualAnim = nil

	if isUnitAlive(unit) then
		fn2(unit, "idle", 1)
	end
end

function M.update(a1, unit, a2, a3, a4, a5)
	if not a1 or not M.matches(unit) or not isUnitAlive(unit) then
		return false
	end

	local v1 = math.max(0, tonumber(a2) or 0)
	local spaceGuardianShieldCd = math.max(0.1, tonumber(unit.spaceGuardianShieldCd) or s2)

	unit._spaceGuardianGuardClock = tonumber(unit._spaceGuardianGuardClock) or 0
	unit._spaceGuardianGuardNext = tonumber(unit._spaceGuardianGuardNext) or math.max(0.1, tonumber(unit.spaceGuardianShieldFirstDelay) or s1)

	if a5 then
		unit._spaceGuardianGuardClock = unit._spaceGuardianGuardClock + v1
	end

	unit._spaceGuardianShieldHitT = math.max(0, (tonumber(unit._spaceGuardianShieldHitT) or 0) - v1)

	local spaceGuardianShieldT = math.max(0, tonumber(unit._spaceGuardianShieldT) or 0)

	if not (spaceGuardianShieldT > 0) then
		unit._spaceGuardianShieldT = nil
		unit._spaceGuardianShieldActive = nil
	else
		if a5 then
			spaceGuardianShieldT = math.max(0, spaceGuardianShieldT - v1)
		end

		unit._spaceGuardianShieldT = spaceGuardianShieldT
		unit._spaceGuardianShieldActive = spaceGuardianShieldT > 0 or nil
	end

	local v2 = unit._spaceGuardianShieldSpawnBurst

	if v2 then
		v2.t = v2.t + v1

		if v2.t >= v2.dur then
			unit._spaceGuardianShieldSpawnBurst = nil
		end
	end

	local spaceGuardianSparks = unit._spaceGuardianSparks

	if spaceGuardianSparks then
		local count = 0

		for i, spaceGuardianSpark in ipairs(spaceGuardianSparks) do
			spaceGuardianSpark.life = spaceGuardianSpark.life - v1

			if spaceGuardianSpark.life > 0 then
				count = count + 1
				spaceGuardianSpark.x = spaceGuardianSpark.x + spaceGuardianSpark.vx * v1
				spaceGuardianSpark.y = spaceGuardianSpark.y + spaceGuardianSpark.vy * v1
				spaceGuardianSpark.vx = spaceGuardianSpark.vx * math.max(0, 1 - v1 * 4.5)
				spaceGuardianSpark.vy = spaceGuardianSpark.vy * math.max(0, 1 - v1 * 4.5)
			end
		end

		if count == 0 and not v2 then
			unit._spaceGuardianSparks = nil
		end
	end

	local spaceGuardianGuardCast = unit._spaceGuardianGuardCast

	if spaceGuardianGuardCast then
		unit._bossSkillBusy = true
		unit._bossSkillManualAnim = true

		fn1(unit)

		if not a5 then
			return true
		end

		spaceGuardianGuardCast.t = (tonumber(spaceGuardianGuardCast.t) or 0) + v1

		local spaceGuardianShieldFrameDur = math.max(0.01, tonumber(unit.spaceGuardianShieldFrameDur) or s5)
		local v3 = math.min(s7, 1 + math.floor(spaceGuardianGuardCast.t / spaceGuardianShieldFrameDur + 1e-06))

		if not spaceGuardianGuardCast.shieldActivated and v3 >= s8 then
			v3 = s8
		end

		fn2(unit, s6, v3)

		if v3 == s8 and not spaceGuardianGuardCast.shieldActivated then
			spaceGuardianGuardCast.shieldActivated = true

			fn5(unit)
		end

		if spaceGuardianGuardCast.t >= spaceGuardianShieldFrameDur * s7 then
			fn6(unit)
		end

		return true
	end

	unit._bossSkillBusy = nil
	unit._bossSkillManualAnim = nil

	if unit._spaceGuardianShieldActive then
		return false
	end

	if a5 and unit._spaceGuardianGuardClock >= unit._spaceGuardianGuardNext then
		fn4(unit, spaceGuardianShieldCd)

		return true
	end

	return false
end

function M.blocksDamageToEnemy(a1, unit, unit2, a2)
	if not a1 or not M.matches(unit) or not isUnitAlive(unit) or not unit._spaceGuardianShieldActive or not ((tonumber(unit._spaceGuardianShieldT) or 0) > 0) or not fn3(unit2, a2) then
		return false
	end

	local v1 = Stage6Rift.entityLane(a1, unit)
	local v2 = Stage6Rift.entityLane(a1, unit2)

	if v1 == nil or v2 == nil or v1 == v2 then
		return false
	end

	unit._spaceGuardianShieldHitT = 0.18
	unit._spaceGuardianShieldHitX = tonumber(unit2 and unit2.x)
	unit._spaceGuardianShieldHitY = tonumber(unit2 and unit2.y)

	return true
end

function M.retainsAllyTarget(a1, unit, a2)
	return M.matches(unit) and isUnitAlive(unit) and (unit._spaceGuardianGuardCast ~= nil or unit._spaceGuardianShieldActive and (tonumber(unit._spaceGuardianShieldT) or 0) > 0) and Stage6Rift.targetAllowed(a1, a2, unit)
end

function M.modifyDamageToEnemy(unit, a1, damage)
	local v1 = math.max(0, tonumber(a1) or 0)

	if not M.matches(unit) or not isUnitAlive(unit) or not unit._spaceGuardianShieldActive or not ((tonumber(unit._spaceGuardianShieldT) or 0) > 0) then
		return v1
	end

	return v1 * (1 - math.max(0, math.min(1, tonumber(unit.spaceGuardianShieldDamageReduction) or s4)))
end

function M.drawAbove(bf)
	if not bf or not love or not love.graphics then
		return
	end

	local SpaceGuardian = require("src.ui.effects").space_guardian

	if SpaceGuardian.hides() then
		return SpaceGuardian.drawAbove(bf, M.matches)
	end

	local now = love.timer and love.timer.getTime and love.timer.getTime() or 0
	local allySize32 = tonumber(bf.ui and bf.ui.battle and bf.ui.battle.allySize32) or 32

	love.graphics.push("all")

	for i, unit in ipairs(bf.enemies or {}) do
		if M.matches(unit) and isUnitAlive(unit) and (unit._spaceGuardianShieldActive or unit._spaceGuardianShieldSpawnBurst) then
			local v1
			local v2
			local v3
			local v4

			if type(bf.entitySpriteBoundsWorld) == "function" then
				v1, v2, v3, v4 = bf:entitySpriteBoundsWorld(unit, allySize32, true)
			end

			local v5, v6

			v5, v6 = tonumber(v3) or allySize32, tonumber(v4) or allySize32

			local v7 = math.floor((tonumber(v1) and v1 + v5 * 0.5 or tonumber(unit.x) or 0) + 0.5)
			local v8 = math.floor((tonumber(v2) and v2 + v6 * 0.5 or (tonumber(unit.y) or 0) - allySize32 * 0.28) + 0.5)
			local spaceGuardianShieldT = math.max(0, tonumber(unit._spaceGuardianShieldT) or 0)
			local v9 = math.max(0, math.min(1, spaceGuardianShieldT / 0.22))
			local v10 = unit._spaceGuardianShieldSpawnBurst
			local dur = v10 and math.min(1, (tonumber(v10.t) or 0) / math.max(0.01, tonumber(v10.dur) or 0.35)) or 1
			local spaceGuardianShieldHitT = math.max(0, math.min(1, (tonumber(unit._spaceGuardianShieldHitT) or 0) / 0.18))

			love.graphics.setBlendMode("add", "alphamultiply")

			if v10 and dur < 1 then
				local v11 = (1 - dur) * (unit._spaceGuardianShieldActive and v9 or 1)
				local v12 = math.floor(4 + dur * 16)
				local v13 = v8 + math.floor(v6 * 0.44)

				love.graphics.setColor(1, 0.92, 0.55, 0.95 * v11)
				love.graphics.rectangle("fill", v7 - v12, v13, v12 * 2 + 1, 1)
				love.graphics.setColor(1, 1, 1, 1 * v11)
				love.graphics.rectangle("fill", v7 - 1, v8 - 1, 3, 3)

				if unit._spaceGuardianSparks then
					for j, spaceGuardianSpark in ipairs(unit._spaceGuardianSparks) do
						if spaceGuardianSpark.life > 0 then
							local v14 = spaceGuardianSpark.life / spaceGuardianSpark.maxLife * v11
							local v15 = math.floor(v7 + spaceGuardianSpark.x + 0.5)
							local v16 = math.floor(v8 + spaceGuardianSpark.y + 0.5)

							if not spaceGuardianSpark.isLarge then
								love.graphics.setColor(0.35, 0.9, 1, 0.95 * v14)
								love.graphics.rectangle("fill", v15, v16, 1, 1)
							else
								love.graphics.setColor(1, 0.92, 0.5, 1 * v14)
								love.graphics.rectangle("fill", v15 - 1, v16 - 1, 2, 2)
							end
						end
					end
				end
			end

			if unit._spaceGuardianShieldActive and v9 > 0.001 then
				local v17 = math.floor(v5 * 0.46 + 4)
				local v18 = math.floor(v6 * 0.44 + 4)
				local v19 = 4

				for k = 1, v19 do
					local v20 = now * 1.6 + k * (math.pi * 2 / v19)
					local v21 = math.floor(v7 + math.cos(v20) * v17 + 0.5)
					local v22 = math.floor(v8 + math.sin(v20) * v18 + 0.5)
					local v23 = (0.55 + 0.45 * ((math.sin(v20) + 1) * 0.5)) * v9
					local v24 = v20 - 0.16
					local v25 = math.floor(v7 + math.cos(v24) * v17 + 0.5)
					local v26 = math.floor(v8 + math.sin(v24) * v18 + 0.5)

					love.graphics.setColor(0.3, 0.85, 1, 0.55 * v23)
					love.graphics.rectangle("fill", v25, v26, 1, 1)
					love.graphics.setColor(0.4, 0.92, 1, 0.95 * v23)
					love.graphics.rectangle("fill", v21 - 1, v22, 3, 1)
					love.graphics.rectangle("fill", v21, v22 - 1, 1, 3)
					love.graphics.setColor(1, 1, 1, 1 * v23)
					love.graphics.rectangle("fill", v21, v22, 1, 1)
				end

				if spaceGuardianShieldHitT > 0 then
					local facing = (unit.facing == 1 or unit.facing == -1) and unit.facing or -1

					love.graphics.setColor(1, 1, 1, spaceGuardianShieldHitT * 1 * v9)

					for i2 = 1, 4 do
						local v27 = math.floor(v7 + facing * (v5 * 0.4 + i2 * 3) + 0.5)
						local v28 = math.floor(v8 + (i2 - 2.5) * 5 + 0.5)

						love.graphics.rectangle("fill", v27, v28, 1, 1)
					end
				end
			end
		end
	end

	love.graphics.pop()
end

function M.releaseOnDeath(self)
	if not self then
		return
	end

	self._spaceGuardianGuardCast = nil
	self._spaceGuardianShieldT = nil
	self._spaceGuardianShieldActive = nil
	self._spaceGuardianShieldHitT = nil
	self._spaceGuardianShieldSpawnBurst = nil
	self._spaceGuardianSparks = nil
	self._bossSkillBusy = nil
	self._bossSkillManualAnim = nil
end

M.constants = {
	FIRST_DELAY = s1,
	COOLDOWN = s2,
	SHIELD_DURATION = s3,
	DAMAGE_REDUCTION = s4,
	FRAME_DURATION = s5,
	CAST_ANIMATION = s6,
	CAST_FINAL_FRAME = s7,
	SHIELD_TRIGGER_FRAME = s8
}

return M
