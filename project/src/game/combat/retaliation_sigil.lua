-- Submodule: src.game.combat.retaliation_sigil

local M = {}
local s1 = {
	"_bossSkillBusy",
	"_venomMawBusy",
	"_hellEnforcerExecution",
	"_caveDevourCasting",
	"_crescentRaiderFlurryState",
	"_doomDragonCast",
	"_cosmicPressureState",
	"_greatswordRiderMarshLeap",
	"_archRageCasting",
	"_eyeWarlockOrbPending",
	"_archRunePending",
	"_gazerGazeCasting",
	"_beholderGazePending",
	"_curseDollCasting",
	"_huntingCommandCasting",
	"_bloodMoonSlashCasting",
	"_bloodtailStingCasting",
	"_spineCarapaceCasting",
	"_lizardShamanSeedCasting",
	"_dragonkinBoilingCasting",
	"_lizardWarlordRoarCasting",
	"_batSummonCasting",
	"_summonPending",
	"_howlPending",
	"_berserkPending",
	"_berserkAuraPending",
	"_hellWitchSoulCasting"
}
local s2 = {
	"_twinBoltReady",
	"_tripleShotReady",
	"_precisionShotReady",
	"_headshotReady"
}

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and (unit.hp or 0) > 0
end

local function fn1(unit)
	if not isUnitAlive(unit) or unit.side ~= "ally" or not unit.skill then
		return false
	end

	local skillGet = require("src.data.skill").get(unit.skill._skillDataId) or unit.primarySkillDef

	return skillGet and skillGet.activationType == "active" and skillGet.runtime and (tonumber(unit.skill.cd) or 0) > 0 and (unit.rank or 1) >= (tonumber(unit.skill.minRank) or 3)
end

local function fn2(extra)
	return extra and (extra.active or extra.state == "active" or extra.state == "casting" or extra.state == "precast" or extra.state == "pre")
end

local function fn3(unit)
	for i, item in ipairs(s2) do
		if unit[item] then
			return true
		end
	end

	return false
end

local function fn4(unit)
	local name = unit.anim and unit.anim.name

	return unit._casting or unit._forceAnim or unit.shotPending or unit._volleyFollowup or unit._suppressAttack or fn2(unit.skill) or name and name ~= "idle" and name ~= "walk"
end

local function canCastSkill(unit)
	return (unit.stunT or 0) > 0 or (unit.fearT or 0) > 0 or unit._venomMawSwallowed or unit._caveBasiliskPetrified or unit._oathHelmStone or unit._cosmicPressure or unit._wastelandPiperCharm or unit._succubusCharm or unit._marshDriveAir or unit._spaceWizardExchangeMotion or unit._escapeCloakRetreat or unit._hellEnforcerExecutionLock or unit._lizardWarlordSkillBlocked
end

function M.clear(bf)
	local retaliationSigil = bf._retaliationSigil

	for k, v in pairs(retaliationSigil and retaliationSigil.members or {}) do
		if v.cast and k.skill == v.cast.extra then
			k.skill = v.cast.original
		end
	end

	bf._retaliationSigil = nil
end

function M.bind(bf)
	local retaliationSigil = bf._retaliationSigil

	if not retaliationSigil then
		return
	end

	for i, unit in ipairs(bf.allies or {}) do
		if isUnitAlive(unit) and not retaliationSigil.members[unit] then
			retaliationSigil.members[unit] = {
				pending = 0,
				atk = tonumber(unit.dmg) or 0
			}
		end
	end
end

function M.beginBattle(bf)
	M.clear(bf)

	for i, item in ipairs(bf.ui and bf.ui._itemPurchased or {}) do
		if item.key == "RetaliationSigil" then
			bf._retaliationSigil = {
				readyAt = 0,
				members = {},
				enemies = setmetatable({}, {
					__mode = "k"
				}),
				item = item
			}

			M.bind(bf)

			return
		end
	end
end

function M.onEnemySkill(bf, unit)
	require("src.game.awakening").enemySkillBegin(bf, unit)

	local retaliationSigil = bf._retaliationSigil

	if not retaliationSigil or bf.mode ~= "battle" or not isUnitAlive(unit) or unit.side ~= "enemy" or unit._tricksterCharm or unit.isCrystalGuardWall then
		return false
	end

	local waveTimeAcc = bf._waveTimeAcc or 0

	if waveTimeAcc + 1e-09 < retaliationSigil.readyAt then
		return false
	end

	M.bind(bf)

	local v1
	local v2

	for i, unit2 in ipairs(bf.allies or {}) do
		local members = retaliationSigil.members[unit2]

		if fn1(unit2) and members and (not v2 or members.atk > v2.atk) then
			v1, v2 = unit2, members
		end
	end

	if not v1 then
		return false
	end

	v2.pending = v2.pending + 1
	retaliationSigil.readyAt = waveTimeAcc + require("src.game.item").levelValue(retaliationSigil.item, "triggerCooldown", require("src.game.item").getById("60").triggerCooldown)

	if _G.__slotTriggerItemPanelEffect then
		__slotTriggerItemPanelEffect(bf, "RetaliationSigil", true)
	end

	return true
end

function M.observeEnemy(unit, enemy)
	local retaliationSigil = unit._retaliationSigil

	if not retaliationSigil and not unit._awakening then
		return
	end

	local enemies = retaliationSigil and retaliationSigil.enemies[enemy] or enemy._awakeningCastStates or {}

	if retaliationSigil then
		retaliationSigil.enemies[enemy] = enemies
	else
		enemy._awakeningCastStates = enemies
	end

	local v1 = false

	for i, item in ipairs(s1) do
		local v2 = not not enemy[item]

		if v2 and not enemies[item] then
			v1 = true
		end

		enemies[item] = v2
	end

	local v3 = (enemy._wastelandBiteWindupT or 0) > 0

	if v3 and not enemies.biting then
		v1 = true
	end

	enemies.biting = v3

	if v1 then
		M.onEnemySkill(unit, enemy)
	end
end

function M.enemyCasting(self)
	for i, item in ipairs(s1) do
		if self[item] then
			return true
		end
	end

	return (self._wastelandBiteWindupT or 0) > 0
end

function M.hasPending(self, a1)
	local retaliationSigil = self._retaliationSigil
	local members = retaliationSigil and retaliationSigil.members[a1]

	return members and members.pending > 0 or false
end

function M.originalSkill(self, a1)
	local retaliationSigil = self and self._retaliationSigil
	local members = retaliationSigil and retaliationSigil.members[a1]

	return members and members.cast and members.cast.original
end

function M.barFill(a1, a2, a3)
	local v1 = M.originalSkill(a1, a2)

	if not v1 then
		return a3
	end

	return v1.ready and 1 or math.max(0, math.min(1, (v1.cdT or 0) / math.max(0.001, v1.cd or 4)))
end

function M.blocksBasic(self, unit)
	local retaliationSigil = self._retaliationSigil
	local members = retaliationSigil and retaliationSigil.members[unit]

	return members and (members.pending > 0 or members.cast and members.cast.started) and not fn2(unit.skill) and (not unit.skill or not unit.skill.ready) and not fn3(unit)
end

function M.beforeSkill(self, unit, dt)
	local retaliationSigil = self._retaliationSigil
	local members = retaliationSigil and retaliationSigil.members[unit]

	if not members or dt <= 0 then
		return unit.skill
	end

	if not members.cast and members.pending > 0 and fn1(unit) and not fn4(unit) and not canCastSkill(unit) and not fn3(unit) then
		local skill = unit.skill
		local v1 = {}

		for k, v in pairs(skill) do
			v1[k] = v
		end

		v1.state = nil
		v1.active = false
		v1.ready = false
		v1.activeT = 0
		v1.castT = 0
		v1.preT = 0
		v1.summoned = nil
		v1._forceFireOnce = nil
		v1._initDelayApplied = true
		v1.cdT = v1.cd
		members.cast = {
			original = skill,
			extra = v1
		}
		members.pending = members.pending - 1
		unit.skill = v1
		unit.coolTicks = 0
	end

	local cast = members.cast

	if cast and unit.skill == cast.extra then
		local original = cast.original

		original.cdT = math.min(original.cd, (original.cdT or 0) + dt)

		if cast.started and not cast.extra.ready then
			cast.extra.cdT = -1000000
		end
	end

	return unit.skill
end

function M.finishFrame(bf)
	local retaliationSigil = bf._retaliationSigil

	if not retaliationSigil or bf.mode ~= "battle" then
		return
	end

	for i, enemy in ipairs(bf.enemies or {}) do
		M.observeEnemy(bf, enemy)
	end

	for unit, v in pairs(retaliationSigil.members) do
		local cast = v.cast

		if cast then
			local extra = cast.extra

			if unit.skill == extra then
				cast.started = cast.started or (extra.cdT or 0) < extra.cd or fn2(extra) or extra.ready or fn3(unit)

				if not isUnitAlive(unit) or cast.started and not fn4(unit) and not extra.ready and not fn3(unit) then
					unit.skill = cast.original
					v.cast = nil
				end
			else
				v.cast = nil
			end
		end

		if not isUnitAlive(unit) then
			v.pending = 0
		end
	end
end

return M
