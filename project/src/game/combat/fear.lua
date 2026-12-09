-- Submodule: src.game.combat.fear

local stage6_rift = require("src.game.combat.stage6_rift")
local area_first_hit = require("src.game.combat.area_first_hit")

local M = {
	params = function(a1)
		if not a1 or a1.isUndyingSoul then
			return
		end

		for k, v in pairs(a1.imprints or {}) do
			if v and v.id == "fear" then
				local stats = v.stats

				if v.level then
					local fearLevels = require("src.data.constants").imprint.definitions.fear.levels

					stats = fearLevels[math.max(1, math.min(#fearLevels, math.floor(tonumber(v.level) or 1)))].stats
				end

				stats = stats or {}

				return tonumber(stats.chance) or 0.15, tonumber(stats.duration) or 0.8, tonumber(stats.icd) or 3
			end
		end
	end
}

function M.onHit(self, a1, unit, a2, opts, a3, a4)
	opts = opts or {}

	if not self or not a1 or not unit or not unit.alive or unit.dying or not ((tonumber(unit.hp) or 0) > 0) or not ((tonumber(a2) or 0) > 0) or opts.basicAttack ~= true or a3 or a4 or opts.battleSkillDamage or opts.skillDamage or opts.skillAttack or opts.imprintDamage or area_first_hit.blocks(self, a1, unit, opts, "fear") or opts.indirect or opts.dot or opts.damageOverTime or opts.burn or opts.poison or opts.bleed or opts.itemDamage or opts.fromItem or opts.reflected or opts.reflection or opts.combatExperienceReplay or a1._inChainProcess or a1._inTransferProcess or a1._inAnnihilationProcess then
		return false
	end

	local projectile = opts.projectile

	if projectile and projectile.pierce and projectile.pierce._primaryHitDone then
		return false
	end

	if M.held(unit) then
		return false
	end

	local v1, v2, v3 = M.params(a1)

	if not v1 then
		return false
	end

	local waveTimeAcc = tonumber(self._waveTimeAcc) or 0
	local fearWave = self._fearWave or self

	if a1._fearWave == fearWave and waveTimeAcc + 1e-09 < (a1._fearReadyAt or 0) then
		return false
	end

	if v1 <= love.math.random() then
		return false
	end

	unit.fearT = math.max(tonumber(unit.fearT) or 0, v2 * (unit.isBoss and 0.5 or 1))
	a1._fearWave, a1._fearReadyAt = fearWave, waveTimeAcc + v3

	return true
end

local s1 = {
	"_posLerp",
	"_collisionWindup",
	"_collisionDrive",
	"_collisionDrivePassenger",
	"_chainSpearDrag",
	"_spaceKnightBashCast",
	"_hellEnforcerExecution",
	"_hellEnforcerExecutionLock",
	"_escapeCloakRetreat",
	"_tunnelBusy",
	"_dimensionalPocket",
	"_venomMawSwallowed",
	"_starJudgeScaleAirborne"
}

function M.held(unit)
	if not unit then
		return false
	end

	if stage6_rift.isFlying(unit) then
		return true
	end

	for i, item in ipairs(s1) do
		if unit[item] then
			return true
		end
	end

	return unit.side ~= "ally" and require("src.game.bossSkill").isCasting(unit)
end

function M.release(unit)
	if (tonumber(unit and unit.fearT) or 0) > 0 and M.held(unit) then
		unit.fearT = nil

		return true
	end

	return false
end

function M.fleeStep(a1, a2)
	return math.max(0, math.min(tonumber(a1) or 0, tonumber(a2) or math.huge))
end

local s2 = {
	"walk",
	"idle"
}

function M.rightRoom(self, unit, a1, a2)
	if not self or not unit or not unit._enteredBattlefield or not tonumber(a2) or not self.entitySpriteBoundsWorld then
		return math.huge
	end

	local v1 = (tonumber(unit.x) or 0) + (tonumber(a1) or 32) * 0.5
	local anim = unit.anim
	local v2 = false
	local name = anim and anim.name
	local frame = anim and anim.frame

	for i, item in ipairs(s2) do
		for j = 1, 16 do
			if anim then
				anim.name, anim.frame = item, j
			end

			local v3, v4, v5 = self:entitySpriteBoundsWorld(unit, a1)

			if v3 and v5 and v5 > 0 then
				v1 = v2 and math.max(v1, v3 + v5) or v3 + v5
				v2 = true
			end

			if not anim then
				break
			end
		end
	end

	if anim then
		anim.name, anim.frame = name, frame
	end

	return a2 - v1
end

return M
