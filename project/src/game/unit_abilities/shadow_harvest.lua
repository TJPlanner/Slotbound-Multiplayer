-- Submodule: src.game.unit_abilities.shadow_harvest

local M = {}

local function fn1(a1, unit, a2)
	local v1

	if not a2 then
		v1 = a1.getUnitAssetForAlly and a1:getUnitAssetForAlly(unit)
	else
		v1 = a1.getUnitAssetForEnemy and a1:getUnitAssetForEnemy(unit) or a1.assets and a1.assets.units and a1.assets.units[unit.skin or unit.kind]
	end

	local idle = v1 and v1.imageData and v1.quads and v1.quads.idle and v1.quads.idle[1]

	if idle and v1._shadowHarvestFoot == nil then
		local qx, qy, qw, qh = idle:getViewport()

		v1._shadowHarvestFoot = false

		for i = qh - 1, 0, -1 do
			local v2
			local v3

			for j = 0, qw - 1 do
				local pxR, pxG, pxB, pxA = v1.imageData:getPixel(qx + j, qy + i)

				if pxA > 0 then
					v2 = v2 or j
					v3 = j
				end
			end

			if v2 then
				v1._shadowHarvestFoot = {
					x = (v2 + v3 + 1) * 0.5,
					y = i + 1
				}

				break
			end
		end
	end

	local shadowHarvestFoot = idle and v1._shadowHarvestFoot

	if not shadowHarvestFoot then
		return unit.x or 0, (unit.y or 0) + 16
	end

	return require("src.game.projectiles").spellblade_vortex.spritePoint(a1, unit, v1, shadowHarvestFoot.x, shadowHarvestFoot.y, a2)
end

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and (unit.hp or 0) > 0
end

function M.matches(unit)
	return unit ~= nil and unit.skill ~= nil and unit.skill.kind == "ShadowHarvest"
end

M.footPoint = fn1

function M.track(a1, a2)
	local owner = a2.owner

	if not isUnitAlive(owner) then
		a2.finished = true

		return
	end

	a2.to.x, a2.to.footY = fn1(a1, owner, false)
end

function M.amount(unit)
	local primarySkillDef = unit and unit.primarySkillDef
	local shieldMaxHpRatio = tonumber(primarySkillDef and primarySkillDef.effects and primarySkillDef.effects.shieldMaxHpRatio) or 0.15

	return math.floor((tonumber(unit and unit.maxhp) or 0) * shieldMaxHpRatio + 0.5)
end

function M.beginBattle(bf)
	for i, unit in ipairs(bf and bf.allies or {}) do
		if M.matches(unit) then
			unit.skill.harvestCooldown = 0
		end
	end
end

function M.update(unit, dt)
	local skill = M.matches(unit) and unit.skill

	if skill and (skill.harvestCooldown or 0) > 0 then
		skill.harvestCooldown = math.max(0, skill.harvestCooldown - math.max(0, tonumber(dt) or 0))
	end
end

function M.onKill(self, unit, a1)
	if not self or self.mode ~= "battle" or not M.matches(unit) or not isUnitAlive(unit) then
		return
	end

	local skill = unit.skill

	if (unit.rank or 1) < (tonumber(skill.minRank) or 2) or (skill.harvestCooldown or 0) > 0 then
		return
	end

	local hp = M.amount(unit)

	if hp <= 0 then
		return
	end

	local runtime = unit.primarySkillDef and unit.primarySkillDef.runtime or {}

	skill.harvestCooldown = tonumber(runtime.internalCooldown) or 3

	local dur = tonumber(skill.dur) or 2
	local holyBarrierShield = unit._holyBarrierShield
	local v1 = not holyBarrierShield or holyBarrierShield.origin == "ShadowHarvest" or hp >= (holyBarrierShield.hp or 0)

	if holyBarrierShield then
		holyBarrierShield.hp = math.max(holyBarrierShield.hp or 0, hp)
		holyBarrierShield.max = math.max(holyBarrierShield.max or 0, holyBarrierShield.hp)
		holyBarrierShield.t = math.max(holyBarrierShield.t or 0, dur)
		holyBarrierShield.lastHP = unit.hp

		if v1 then
			holyBarrierShield.origin, holyBarrierShield.by = "ShadowHarvest", unit
		end
	else
		holyBarrierShield = {
			fresh = true,
			hp = hp,
			max = hp,
			t = dur,
			lastHP = unit.hp,
			by = unit
		}
		unit._holyBarrierShield = holyBarrierShield

		require("src.game.combat").shield_break.register(self, holyBarrierShield, "ShadowHarvest")
	end

	unit.hpbarShowT = math.max(unit.hpbarShowT or 0, dur)
	unit._factionShieldHitT = 0.35

	local ShadowHarvest = require("src.ui.effects").shadow_harvest

	if v1 then
		require("src.ui.effects").holy_barrier.receive(unit)

		unit._holyWardFx.ramp, unit._holyWardFx.t, unit._holyWardFx.hit = "shadow", -ShadowHarvest.arrive, 0
	end

	local v2, v3 = fn1(self, a1 or unit, a1 ~= nil)
	local v4, v5 = fn1(self, unit, false)
	local spellbladeVortexDrawSize = require("src.game.projectiles").spellblade_vortex.drawSize(self)

	self.vfxList = self.vfxList or {}
	self.vfxList[#self.vfxList + 1] = {
		t = 0,
		kind = "shadow_harvest",
		dur = ShadowHarvest.duration,
		owner = unit,
		pixel = math.max(1, math.floor(spellbladeVortexDrawSize / 32 + 0.5)),
		from = {
			x = v2,
			footY = v3
		},
		to = {
			x = v4,
			footY = v5
		}
	}

	return holyBarrierShield
end

return M
