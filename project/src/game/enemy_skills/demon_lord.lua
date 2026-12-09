-- Submodule: src.game.enemy_skills.demon_lord

local M = {}
local s1 = 5
local s2 = 0.08
local s3 = 0.07
local s4 = 0.05
local s5 = 35
local s6 = 2
local s7 = {
	["Rascal Imp"] = true,
	["불씨 임프 (Ember Imp)"] = true,
	["불씨 임프"] = true,
	["Ember Imp"] = true,
	Succubus = true,
	임프 = true,
	Imp = true,
	["임프 (Imp)"] = true,
	["지옥 마녀"] = true,
	["지옥 마녀 (Hell Witch)"] = true,
	["Demon Lord"] = true,
	마왕 = true,
	["마왕 (Demon Lord)"] = true,
	["발톱 악마 (Clawed Demon)"] = true,
	["발톱 악마"] = true,
	["Clawed Demon"] = true,
	["지옥 집행관 (Hell Enforcer)"] = true,
	["지옥 집행관"] = true,
	["Hell Enforcer"] = true,
	["서큐버스 (Succubus)"] = true,
	서큐버스 = true,
	["Hell Witch"] = true,
	["지옥 파수꾼 (Hell Warden)"] = true,
	["지옥 파수꾼"] = true,
	["Hell Warden"] = true,
	["상급 악마 (High Demon)"] = true,
	["상급 악마"] = true,
	["High Demon"] = true,
	["악동 임프 (Rascal Imp)"] = true,
	["악동 임프"] = true
}

local function fn1(unit, a1, a2)
	local v1 = unit and tonumber(unit[a1]) or nil

	if not v1 or v1 ~= v1 or v1 == math.huge or v1 == -math.huge then
		return a2
	end

	return v1
end

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and (tonumber(unit.hp) or 0) > 0
end

local function fn2(unit)
	if not unit then
		return false
	end

	return s7[unit.kind] == true or s7[unit.skin] == true
end

local function fn3(unit)
	if not unit then
		return
	end

	unit.target = nil
	unit.pendingTarget = nil
	unit.shotPending = false
	unit._meleeLoop = false
	unit._pendingGoblinHit = nil
	unit._pendingOrcHit = nil
	unit._pendingHowlHit = nil
	unit._pendingJesterPrankHit = nil
end

local function fn4(unit, a1)
	if not unit or not unit.anim then
		return
	end

	unit.anim.name = a1
	unit.anim.frame = 1
	unit.anim.t = 0
	unit.anim.reverse = nil
	unit.anim._desynced = true
end

local function fn5(unit)
	return math.max(1, math.floor(fn1(unit, "demonLordDominionMaxStacks", s1)))
end

local function fn6(unit)
	local demonLordDominionStacks = math.max(0, math.floor(tonumber(unit._demonLordDominionStacks) or 0))

	if demonLordDominionStacks >= fn5(unit) then
		return false
	end

	if not unit._demonLordDominionBaseDmg then
		unit._demonLordDominionBaseDmg = math.max(0, tonumber(unit._baseDmg or unit.dmg) or 0)
	end

	if not unit._demonLordDominionBaseMaxHP then
		unit._demonLordDominionBaseMaxHP = math.max(1, tonumber(unit._baseMaxHP or unit.maxhp or unit.hp) or 1)
	end

	local v1 = demonLordDominionStacks + 1
	local dmg = math.max(0, tonumber(unit._baseDmg or unit.dmg) or 0)
	local v2 = dmg > 0 and math.max(0, (tonumber(unit.dmg) or 0) / dmg) or 1
	local demonLordDominionBaseDmg = math.max(0, math.floor(unit._demonLordDominionBaseDmg * (1 + fn1(unit, "demonLordDominionAtkPerStack", s3) * v1) + 0.5))

	unit._baseDmg = demonLordDominionBaseDmg
	unit.dmg = math.max(0, math.floor(demonLordDominionBaseDmg * v2 + 0.5))

	local hp = math.max(1, tonumber(unit._baseMaxHP or unit.maxhp or unit.hp) or 1)
	local hp2 = math.max(1, tonumber(unit.maxhp or unit.hp) or 1)
	local v3 = hp2 / hp
	local demonLordDominionBaseMaxHP = math.max(1, math.floor(unit._demonLordDominionBaseMaxHP * (1 + fn1(unit, "demonLordDominionHpPerStack", s4) * v1) + 0.5))
	local v4 = math.max(1, math.floor(demonLordDominionBaseMaxHP * v3 + 0.5))

	unit._baseMaxHP = demonLordDominionBaseMaxHP
	unit.maxhp = v4
	unit.hp = math.min(v4, math.max(0, tonumber(unit.hp) or 0) + math.max(0, v4 - hp2))
	unit._demonLordDominionStacks = v1
	unit.demonLordDominionScale = 1 + fn1(unit, "demonLordDominionSizePerStack", s2) * v1
	unit._shrinkScalePoof = {
		t = 0,
		dur = 0.4,
		kind = "grow"
	}
	unit._demonLordDominionCastSerial = (tonumber(unit._demonLordDominionCastSerial) or 0) + 1

	return true
end

local function fn7(unit)
	local demonLordDominionQueue = math.max(0, math.floor(tonumber(unit._demonLordDominionQueue) or 0))

	if demonLordDominionQueue <= 0 or not fn6(unit) then
		unit._demonLordDominionQueue = 0

		return false
	end

	unit._demonLordDominionQueue = demonLordDominionQueue - 1
	unit._demonLordDominionAnimating = true
	unit._bossSkillBusy = true

	fn3(unit)
	fn4(unit, "attack3")

	return true
end

function M.matches(unit)
	if not unit then
		return false
	end

	local kind = tostring(unit.kind or "")
	local skin = tostring(unit.skin or "")

	return kind == "Demon Lord" or kind == "마왕" or kind == "마왕 (Demon Lord)" or skin == "Demon Lord" or skin == "마왕" or skin == "마왕 (Demon Lord)"
end

function M.onEnemyDeath(bf, unit)
	if not bf or not unit or unit.side ~= "enemy" or unit._tricksterCharm or not fn2(unit) then
		return false
	end

	local v1 = false

	for i, unit2 in ipairs(bf.enemies or {}) do
		if unit2 ~= unit and unit2.side == "enemy" and M.matches(unit2) and isUnitAlive(unit2) and not unit2._tricksterCharm then
			local demonLordDominionStacks = math.max(0, math.floor(tonumber(unit2._demonLordDominionStacks) or 0))
			local demonLordDominionQueue = math.max(0, math.floor(tonumber(unit2._demonLordDominionQueue) or 0))

			if demonLordDominionStacks + demonLordDominionQueue < fn5(unit2) then
				unit2._demonLordDominionQueue = demonLordDominionQueue + 1
				v1 = true
			end
		end
	end

	return v1
end

function M.update(a1, unit, a2, a3, a4, a5)
	if not a1 or not M.matches(unit) or not isUnitAlive(unit) then
		return false
	end

	if unit._demonLordDominionAnimating then
		if unit.anim and unit.anim.name == "attack3" then
			unit._bossSkillBusy = true

			return true
		end

		unit._demonLordDominionAnimating = nil
		unit._bossSkillBusy = nil
	end

	if a5 and (tonumber(unit._demonLordDominionQueue) or 0) > 0 then
		return fn7(unit)
	end

	return false
end

function M.afterBasicAttackHit(bf, unit, a1, fn)
	local demonLordDominionStacks = math.max(0, math.floor(tonumber(unit and unit._demonLordDominionStacks) or 0))

	if demonLordDominionStacks < 3 or not bf or not a1 or type(fn) ~= "function" then
		return false
	end

	local v1 = demonLordDominionStacks >= 5 and 0.6 or demonLordDominionStacks >= 4 and 0.5 or 0.4
	local v2 = math.max(1, fn1(unit, "demonLordDominionSplashRadius", s5))
	local v3 = v2 * v2
	local v4 = tonumber(a1.x) or 0
	local v5 = tonumber(a1.y) or 0
	local candidates = {}
	local DimensionalDuel = require("src.game.unit_abilities").dimensional_duel

	for i, ally in ipairs(bf.allies or {}) do
		if ally ~= a1 and ally.side == "ally" and ally.alive and not ally.dying and (tonumber(ally.hp) or 0) > 0 and not ally.isUndyingSoul and not ally._venomMawSwallowed and not DimensionalDuel.separated(bf, unit, ally) then
			local v6 = (tonumber(ally.x) or 0) - v4
			local v7 = (tonumber(ally.y) or 0) - v5
			local distSq = v6 * v6 + v7 * v7

			if distSq <= v3 then
				candidates[#candidates + 1] = {
					target = ally,
					distanceSq = distSq,
					index = i
				}
			end
		end
	end

	table.sort(candidates, function(a, b)
		if a.distanceSq == b.distanceSq then
			return a.index < b.index
		end

		return a.distanceSq < b.distanceSq
	end)

	local dmg = math.max(0, math.floor((tonumber(unit.dmg) or 0) * v1 + 0.5))
	local v8 = math.max(0, math.floor(fn1(unit, "demonLordDominionSplashMaxTargets", s6)))
	local v9 = math.min(v8, #candidates)

	for j = 1, v9 do
		fn(candidates[j].target, dmg, unit, {
			basicAttack = true,
			area_damage = true
		})
	end

	return v9 > 0
end

function M.releaseOnDeath(self)
	if not self then
		return
	end

	self._demonLordDominionQueue = 0
	self._demonLordDominionAnimating = nil
	self._bossSkillBusy = nil
end

M.constants = {
	MAX_STACKS = s1,
	SIZE_PER_STACK = s2,
	ATK_PER_STACK = s3,
	HP_PER_STACK = s4,
	SPLASH_RADIUS = s5,
	SPLASH_MAX_TARGETS = s6
}

return M
