-- Submodule: src.game.combat.faction

local Faction = require("src.data.faction")
local M = {}

local function fn1(a1)
	if not Faction.isEnabled() then
		return nil
	end

	if type(a1) ~= "table" then
		return nil
	end

	local v1 = Faction.normalizeId(a1.faction) or Faction.getForUnit(a1)

	if v1 and Faction.isFactionUnlocked and not Faction.isFactionUnlocked(v1) then
		return nil
	end

	return v1
end

local function fn2(a1, a2)
	if not Faction.isEnabled() then
		return nil
	end

	local factionSynergy = a1 and a1.factionSynergy
	local v1 = factionSynergy and factionSynergy[a2]

	return v1 and v1.value or nil
end

local s1 = {
	"isSummon",
	"isShadowMinion",
	"isGuardianGolem",
	"isDecoyDummy",
	"isClone",
	"isFireSpirit",
	"isUndyingSoul",
	"isHusk"
}

local function fn3(unit)
	if not unit or unit.side ~= "ally" then
		return false
	end

	for i, item in ipairs(s1) do
		if unit[item] then
			return false
		end
	end

	return true
end

local function fn4(unit)
	for k, v in pairs(unit and unit.imprints or {}) do
		if v and v.id == "self_destruct" then
			return true
		end
	end

	return false
end

local function fn5(ally, a1)
	if type(ally) ~= "table" then
		return
	end

	local factionAspdBonus = math.max(0, tonumber(ally._factionAspdBonus) or 0)

	if a1 ~= false and factionAspdBonus > 0 and (tonumber(ally.coolTicks) or 0) > 0 and ally.coolTicks < 999999 then
		ally.coolTicks = math.max(1, math.ceil(ally.coolTicks * (1 + factionAspdBonus)))
	end

	ally._factionForestRecoveryUsed = nil
	ally._factionForestLastHP = nil
	ally._factionForestRecoveryT = nil
	ally._factionShieldHP = nil
	ally._factionShieldMax = nil
	ally._factionShieldHitT = nil
	ally._factionShieldLastHP = nil
	ally._factionAspdBonus = nil
	ally._factionOutlawProcT = nil
	ally._factionTribeMomentumLost = nil
	ally._miracleDown, ally._miracleHidden, ally._miracleRise = nil
end

function M.disable(bf, a1)
	if not bf then
		return false
	end

	bf.factionSynergy = nil

	require("src.game.item").setGearBonus(0, 0)

	for i, ally in ipairs(bf.allies or {}) do
		fn5(ally, a1)
	end

	return true
end

local function fn6(hp, a1)
	local v1 = math.floor(math.max(0, tonumber(hp) or 0) * math.max(0, tonumber(a1) or 0) * 0.01 + 0.5)

	return math.max(1, v1)
end

local function fn7(target, amount)
	target.damagePopups = target.damagePopups or {}

	local damagePopups = math.min(1, #target.damagePopups)

	table.insert(target.damagePopups, {
		kind = "heal",
		dur = 0.8,
		t = 0,
		amt = amount,
		stackIdx = damagePopups
	})

	if #target.damagePopups > 2 then
		table.remove(target.damagePopups, 1)
	end
end

local function fn8(a1, target, amount)
	target.hpbarShowT = math.max(target.hpbarShowT or 0, 1.2)
	target.healPlus = {
		spriteTint = true,
		dur = 0.72,
		spriteAlpha = 0.9,
		t = 0,
		amount = amount,
		spriteColor = {
			0.32,
			0.95,
			0.42
		}
	}

	fn7(target, amount)

	if a1 then
		a1.vfxList = a1.vfxList or {}

		table.insert(a1.vfxList, {
			t = 0,
			drift = 18,
			dur = 0.8,
			scale = 3.2,
			kind = "healing_aura_pop",
			target = target,
			color = {
				0.2,
				0.9,
				0.4
			}
		})
		table.insert(a1.vfxList, {
			drift = 12,
			t = -0.15,
			dur = 0.7,
			offsetX = 8,
			kind = "healing_aura_pop",
			offsetY = 4,
			scale = 2.4,
			target = target,
			color = {
				0.3,
				0.95,
				0.5
			}
		})
	end
end

function M.gearOf(bf)
	local v1 = Faction.countUniqueTypes(bf and bf.rosterUnits or {})
	local v2, v3, v4 = Faction.getSynergyValue("engineer", v1.engineer or 0)
	local synergyDef = Faction.getSynergyDef("engineer")
	local v5 = v2 and v4 >= (synergyDef.trainingFromTier or 2) and v2 or 0

	return v2 or 0, v5, v2
end

function M.prepareGear(bf)
	local v1, v2, v3 = M.gearOf(bf)

	require("src.game.item").setGearBonus(v1, v2)

	return v3
end

function M.beginBattle(bf)
	if not bf then
		return nil
	end

	M.disable(bf, false)

	if not Faction.isEnabled() then
		return nil
	end

	local v1 = Faction.countUniqueTypes(bf.rosterUnits or {})
	local v2 = {
		tribeActive = false,
		miracleUsed = false,
		deaths = 0,
		counts = v1
	}

	for i, id in ipairs(Faction.ids) do
		local v3, v4, v5 = Faction.getSynergyValue(id, v1[id] or 0)

		v2[id] = {
			count = v1[id] or 0,
			value = v3,
			required = v4,
			tierIndex = v5
		}
	end

	v2.tribeActive = v2.tribe.value ~= nil
	bf.factionSynergy = v2

	require("src.game.achievements").onSynergy(bf, v2)
	M.prepareGear(bf)

	for j, ally in ipairs(bf.allies or {}) do
		ally._factionForestRecoveryUsed = nil
		ally._factionForestLastHP = tonumber(ally.hp)
		ally._factionShieldHP = nil
		ally._factionShieldMax = nil
		ally._factionShieldHitT = nil
		ally._factionShieldLastHP = tonumber(ally.hp)
		ally._factionAspdBonus = nil
		ally._miracleDown, ally._miracleHidden, ally._miracleRise = nil

		local v6 = fn1(ally)

		if v6 == "empire" and v2.empire.value then
			local v7 = fn6(ally.maxhp or ally.hp or 1, v2.empire.value)

			ally._factionShieldHP = v7
			ally._factionShieldMax = v7
			ally._factionShieldHitT = 0.45
			ally.hpbarShowT = math.max(ally.hpbarShowT or 0, 1)
		elseif v6 == "tribe" and v2.tribeActive then
			ally._factionAspdBonus = v2.tribe.value * 0.01
		end
	end

	return v2
end

function M.modifyOutlawDamage(a1, target, damage, target2)
	damage = math.max(0, tonumber(damage) or 0)

	if not target or not target2 or target2.side ~= "ally" then
		return damage
	end

	local v1 = fn1(target2)

	if v1 == "outlaw" then
		local v2 = fn2(a1, "outlaw")

		if not v2 then
			return damage
		end

		local hp = math.max(1, tonumber(target.maxhp or target.hp or 1) or 1)

		if math.max(0, tonumber(target.hp) or 0) / hp > 0.4 then
			return damage
		end

		target2._factionOutlawProcT = 0.18

		return damage * (1 + v2 * 0.01)
	elseif v1 == "undead" then
		return damage * M.auraOfDeathMul(a1, target2)
	elseif v1 == "abyss" then
		return damage * M.abyssGrudgeMul(a1, target2, target)
	end

	return damage
end

function M.auraOfDeathMul(self, target)
	if fn1(target) ~= "undead" then
		return 1
	end

	local v1 = fn2(self, "undead")
	local deaths = self and self.factionSynergy and self.factionSynergy.deaths or 0

	if not v1 or deaths <= 0 then
		return 1
	end

	return 1 + v1 * deaths * 0.01
end

function M.applyStatPreview(unit, target, a1)
	if not unit or not target or not a1 or a1.mode ~= "battle" or target.side == "enemy" then
		return
	end

	local v1 = M.auraOfDeathMul(a1, target)

	if v1 > 1 then
		unit.atk = (unit.atk or 0) * v1
		unit.atkBuffActive = true
		unit.auraOfDeathActive = true
	end
end

function M.scaleSkillDamage(a1, a2, damage, a3)
	if not a3 or fn1(a2) ~= "arcane" then
		return damage
	end

	local v1 = fn2(a1, "arcane")

	if not v1 then
		return damage
	end

	return damage * (1 + v1 * 0.01)
end

function M.healMultiplier(a1, unit)
	local v1 = fn2(a1, "holy")

	if not v1 or not unit or unit.side == "enemy" or unit.isGuardianGolem then
		return 1
	end

	return 1 + v1 * 0.01
end

local function fn9(bf)
	local factionSynergy = bf and bf.factionSynergy

	if not factionSynergy or not factionSynergy.undead or not factionSynergy.undead.value then
		return
	end

	local synergyDef = Faction.getSynergyDef("undead").maxStacks or 10

	factionSynergy.deaths = math.min(synergyDef, (factionSynergy.deaths or 0) + 1)
end

function M.onEnemyDeath(bf, a1)
	if not Faction.isEnabled() or not a1 then
		return false
	end

	fn9(bf)

	return true
end

local function fn10(unit, a1)
	if not unit or unit.side ~= "enemy" then
		return false
	end

	if unit.isFirebreatherBurn or unit.isPoison or unit.isDamageOverTime then
		return false
	end

	local v1 = a1 or {}

	return not v1.factionAbyssShared and not v1.dot and not v1.poison and not v1.burn and not v1.indirect and not v1.damageOverTime and v1.directDamage ~= false
end

local function fn11(a1)
	local factionSynergy = a1 and a1.factionSynergy

	return tonumber(factionSynergy and factionSynergy.clock) or 0
end

function M.tick(self, dt)
	local factionSynergy = self and self.factionSynergy

	if factionSynergy then
		factionSynergy.clock = (tonumber(factionSynergy.clock) or 0) + math.max(0, tonumber(dt) or 0)
	end
end

function M.markAbyssGrudge(a1, unit, unit2, a2)
	if not fn2(a1, "abyss") or fn1(unit) ~= "abyss" or not fn3(unit) or not fn10(unit2, a2) then
		return false
	end

	local markDuration = tonumber(Faction.getSynergyDef("abyss").markDuration) or 5

	unit2._abyssGrudgeUntil = fn11(a1) + markDuration

	return true
end

function M.abyssGrudgeLeft(a1, target)
	local abyssGrudgeUntil = tonumber(target and target._abyssGrudgeUntil)

	if not abyssGrudgeUntil or not fn2(a1, "abyss") then
		return 0
	end

	local v1 = abyssGrudgeUntil - fn11(a1)
	local markDuration = tonumber(Faction.getSynergyDef("abyss").markDuration) or 5

	if v1 <= 0 or v1 > markDuration + 0.001 then
		return 0
	end

	return v1
end

function M.abyssGrudgeMul(a1, target, target2)
	local v1 = fn2(a1, "abyss")

	if not v1 or fn1(target) ~= "abyss" or M.abyssGrudgeLeft(a1, target2) <= 0 then
		return 1
	end

	return 1 + v1 * 0.01
end

function M.abyssGrudged(a1, target)
	return M.abyssGrudgeLeft(a1, target) > 0
end

function M.absorbEmpireShield(unit, a1, a2, a3)
	local v1 = math.max(0, math.floor(tonumber(a1) or 0))

	if not Faction.isEnabled() then
		return v1, 0
	end

	local factionShieldHP = math.max(0, math.floor(tonumber(unit and unit._factionShieldHP) or 0))

	if v1 <= 0 or factionShieldHP <= 0 then
		return v1, 0
	end

	local v2 = math.min(v1, factionShieldHP)

	if a3 then
		require("src.game.combat").battle_meter.shieldFrom(unit, v2, "synergy:empire")
	end

	unit._factionShieldHP = factionShieldHP - v2
	unit._factionShieldHitT = 0.35
	unit.hpbarShowT = math.max(unit.hpbarShowT or 0, 1)

	return v1 - v2, v2
end

function M.pollEmpireShield(a1, unit)
	if not Faction.isEnabled() then
		return 0
	end

	if not unit then
		return 0
	end

	local hp = tonumber(unit.hp) or 0
	local factionShieldLastHP = tonumber(unit._factionShieldLastHP) or hp
	local v1 = math.max(0, factionShieldLastHP - hp)
	local factionShieldHP = math.max(0, tonumber(unit._factionShieldHP) or 0)

	if v1 <= 0 or factionShieldHP <= 0 then
		unit._factionShieldLastHP = hp

		return 0
	end

	local v2, v3 = M.absorbEmpireShield(unit, v1, a1)
	local maxhp = math.max(1, tonumber(unit.maxhp or factionShieldLastHP or 1) or 1)

	unit.hp = math.min(maxhp, hp + v3)
	unit._factionShieldLastHP = unit.hp

	return v3
end

function M.tryForestRecovery(a1, unit, a2)
	if not Faction.isEnabled() then
		return 0
	end

	local v1 = fn2(a1, "forest")

	if not v1 or not unit or fn1(unit) ~= "forest" or unit._factionForestRecoveryUsed then
		return 0
	end

	local hp = math.max(1, tonumber(unit.maxhp or unit.hp or 1) or 1)
	local v2 = tonumber(a2) or tonumber(unit._factionForestLastHP) or hp
	local hp2 = tonumber(unit.hp) or 0

	if v2 <= hp * 0.5 or hp2 > hp * 0.5 then
		unit._factionForestLastHP = hp2

		return 0
	end

	unit._factionForestRecoveryUsed = true

	local v3 = fn6(hp, v1 * M.healMultiplier(a1, unit))
	local v4 = math.max(0, hp2)

	unit.hp = math.min(hp, v4 + v3)

	local hp3 = math.max(0, unit.hp - v4)

	unit._factionForestLastHP = unit.hp

	if hp3 > 0 then
		require("src.game.combat").battle_meter.healed(unit, hp3, nil, "synergy:forest")
		require("src.game.combat").guardian_golem.share(a1, unit, hp3)
		fn8(a1, unit, hp3)

		unit._factionForestRecoveryT = 0.72
	end

	return hp3
end

function M.pollForestRecovery(a1, unit)
	if not unit then
		return 0
	end

	return M.tryForestRecovery(a1, unit, unit._factionForestLastHP)
end

local function fn12(bf)
	local factionSynergy = bf and bf.factionSynergy

	return factionSynergy and factionSynergy.celestial and factionSynergy.celestial.value and not factionSynergy.miracleUsed and bf.mode == "battle" and factionSynergy or nil
end

function M.onAllyDeath(bf, unit)
	if not Faction.isEnabled() then
		return false
	end

	local factionSynergy = bf and bf.factionSynergy

	if not factionSynergy then
		return false
	end

	fn9(bf)

	unit._miracleDown = fn12(bf) and fn3(unit) and not fn4(unit) or nil

	if not factionSynergy.tribeActive or fn1(unit) ~= "tribe" or not fn3(unit) then
		return false
	end

	factionSynergy.tribeActive = false

	local fallenShare = math.max(0, math.min(1, tonumber(Faction.getSynergyDef("tribe").fallenShare) or 0))

	for i, ally in ipairs(bf.allies or {}) do
		local factionAspdBonus = math.max(0, tonumber(ally._factionAspdBonus) or 0)

		if factionAspdBonus > 0 then
			local v1 = factionAspdBonus * fallenShare

			if (tonumber(ally.coolTicks) or 0) > 0 and ally.coolTicks < 999999 then
				ally.coolTicks = math.max(1, math.ceil(ally.coolTicks * (1 + factionAspdBonus) / (1 + v1)))
			end

			ally._factionAspdBonus = v1 > 0 and v1 or nil
			ally._factionTribeMomentumLost = true
		end
	end

	return true
end

function M.updateMiracle(bf)
	local v1 = fn12(bf)

	if not v1 then
		return false
	end

	local count = 0
	local list = {}

	for i, unit in ipairs(bf.allies or {}) do
		if unit.alive and fn3(unit) then
			if not unit.dying then
				count = count + 1
			elseif unit._miracleDown and not unit.reviving and not unit.undyingSoulRising and not unit.selfDestructing and not unit._salvation then
				list[#list + 1] = unit
			end
		end
	end

	if #list == 0 or count > 1 then
		return false
	end

	v1.miracleUsed = true

	for j, ally in ipairs(bf.allies or {}) do
		ally._miracleDown = nil
	end

	for k, item in ipairs(list) do
		if item._miracleHidden then
			item._miracleHidden, item._miracleRise = nil, true
		end

		item.reviving = true
		item.reviveT = 0
		item.deathT = nil
		item.invuln = true
		item._reviveHpFrac = v1.celestial.value * 0.01
		item._reviveAtkBoost = 0
		item._reviveBuffDur = 0
		item._factionShieldLastHP, item._factionForestLastHP = nil

		if item.anim and item.anim.name ~= "death" then
			item.anim.name, item.anim.t, item.anim.frame, item.anim.reverse = "death", 0, 1
		end
	end

	return true
end

function M.hideDowned(unit, a1)
	unit._miracleHidden = true
	unit.hitShake, unit.hitFlash = nil

	local frames = a1 and a1.animations and a1.animations.death and a1.animations.death.frames

	if unit.anim then
		unit.anim.name, unit.anim.reverse, unit.anim.t = "death", nil, 0
		unit.anim.frame = frames or unit.anim.frame or 1
	end
end

function M.endBattle(bf)
	require("src.game.item").setGearBonus(0, 0)

	for i, ally in ipairs(bf and bf.allies or {}) do
		ally._miracleHidden, ally._miracleRise = nil

		if ally._miracleDown then
			ally._miracleDown = nil

			if ally.alive and ally.dying and not ally.reviving then
				ally.alive = false
			end
		end
	end
end

function M.getFaction(a1)
	return fn1(a1)
end

return M
