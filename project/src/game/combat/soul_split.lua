-- Submodule: src.game.combat.soul_split

local area_first_hit = require("src.game.combat.area_first_hit")

local M = {}
local s1 = {
	panther_fury = "soul_split",
	rewind = "skyward_strike"
}

function M.migrate(self)
	local id = self and s1[self.id]

	if not id then
		return self
	end

	local imprintDefinitions = require("src.data.constants").imprint.definitions[id]

	self.id = imprintDefinitions.id
	self.level = math.max(1, math.min(5, math.floor(tonumber(self.level) or 1)))

	for i, item in ipairs({
		"name",
		"tag",
		"condition",
		"shortDesc",
		"icon"
	}) do
		self[item] = imprintDefinitions[item]
	end

	self.shortIcon = imprintDefinitions.shortIcon
	self.maxLevel = 5
	self.stats = imprintDefinitions.levels[self.level].stats
	self.desc = imprintDefinitions.levels[self.level].desc

	return self
end

function M.migrateUnit(unit)
	for k, v in pairs(unit and unit.imprints or {}) do
		M.migrate(v)
	end
end

function M.struck(enemies)
	local soulBody = enemies._soulBody
	local v1 = soulBody and rawget(soulBody, "hitFlash")
	local v2 = soulBody and rawget(soulBody, "hitShake")

	rawset(enemies, "_soulFlash", {
		t = 0,
		dur = v1 and v1.dur or 0.16,
		color = v1 and v1.color
	})
	rawset(enemies, "_soulShake", {
		t = 0,
		dur = v2 and v2.dur or 0.18,
		amp = v2 and v2.amp or 4
	})
	rawset(enemies, "_soulHitAt", enemies._soulAge)
	rawset(enemies, "_soulHits", (rawget(enemies, "_soulHits") or 0) + 1)
end

function M.living(enemies)
	local soulBody = enemies and enemies._soulBody

	return soulBody and enemies._soulActive and (enemies._soulRemaining or 0) > 0 and soulBody.alive and not soulBody.dying and (soulBody.hp or 0) > 0
end

local s2 = {
	isBoss = true,
	maxhp = true,
	damageReduction = true,
	shieldBlockDR = true,
	invuln = true,
	deadlyBulletVulnerability = true,
	_invulnT = true,
	preciseMark = true,
	focusFireMult = true,
	armor = true,
	defense = true,
	shieldBlockCharges = true,
	curseOfRot = true
}
local effectiveHp = {
	__index = function(enemies, a1)
		if a1 == "hp" then
			return enemies._soulBody.hp
		end

		if a1 == "alive" then
			return M.living(enemies) == true
		end

		if a1 == "dying" then
			return not M.living(enemies)
		end

		if a1 == "x" then
			return enemies._soulX
		end

		if a1 == "y" then
			return enemies._soulY
		end

		if a1 == "side" then
			return "enemy"
		end

		if a1 == "_storedDamage" then
			return enemies._soulBody._soulSplitStoredDamage or 0
		end

		if s2[a1] then
			return enemies._soulBody[a1]
		end
	end,
	__newindex = function(enemies, a1, a2)
		if a1 == "hp" then
			local soulBody = enemies._soulBody

			if M.living(enemies) and not soulBody.invuln and (soulBody._invulnT or 0) <= 0 then
				if (tonumber(a2) or soulBody.hp) < soulBody.hp then
					M.struck(enemies)
				end

				soulBody.hp = math.min(soulBody.hp, tonumber(a2) or soulBody.hp)

				local soulWorld = enemies._soulWorld

				if soulBody.hp <= 0 and soulWorld and soulWorld._awakeningDeath then
					soulWorld._awakeningDeath(soulBody)
				end
			end
		elseif a1 == "_storedDamage" then
			enemies._soulBody._soulSplitStoredDamage = math.max(0, tonumber(a2) or 0)
			enemies._soulBody._soulSplitStoredSource = enemies._soulBody._soulSplitStoredSource or enemies._soulWorld and enemies._soulWorld.timeStopSource
		elseif a1 == "alive" then
			if a2 == false then
				rawset(enemies, "_soulActive", false)
			end
		elseif a1 == "x" or a1 == "y" or a1 == "side" or a1 == "dying" or a1 == "maxhp" then
			-- block empty
		elseif s2[a1] then
			enemies._soulBody[a1] = a2
		else
			rawset(enemies, a1, a2)
		end
	end
}

function M.onHit(bf, unit, target, a1, opts, a2, a3)
	opts = opts or {}

	if not unit or unit.side ~= "ally" or unit.isUndyingSoul or not unit.alive or unit.dying or not target or target.side ~= "enemy" or target.isSoulSplit or not target.alive or target.dying or (target.hp or 0) <= 0 or (tonumber(a1) or 0) <= 0 or opts.basicAttack ~= true or opts.noProcs or opts.soulSplitDamage or a2 or a3 or opts.skillDamage or opts.battleSkillDamage or opts.skillAttack or opts.imprintDamage or opts.indirect or area_first_hit.blocks(bf, unit, target, opts, "soul_split") or opts.dot or opts.damageOverTime or opts.reflected or opts.reflection or opts.itemDamage or opts.fromItem or opts.combatExperienceReplay or unit._inChainProcess or unit._inTransferProcess or unit._inAnnihilationProcess then
		return
	end

	if opts.projectile and opts.projectile.pierce and opts.projectile.pierce._primaryHitDone then
		return
	end

	if target._splitSoul and M.living(target._splitSoul) then
		return
	end

	M.migrateUnit(unit)

	local v1

	for k, v in pairs(unit.imprints or {}) do
		if v.id == "soul_split" then
			local level = math.max(1, math.min(5, math.floor(tonumber(v.level) or 1)))

			v1 = require("src.data.constants").imprint.definitions.soul_split.levels[level].stats

			break
		end
	end

	if not v1 then
		return
	end

	local waveTimeAcc = tonumber(bf._waveTimeAcc) or 0
	local soulSplitWave = bf._soulSplitWave or bf

	if unit._soulSplitWave == soulSplitWave and waveTimeAcc + 1e-09 < (unit._soulSplitReadyAt or 0) then
		return
	end

	local bodyColW = target._bodyColW or target.colW or 20
	local v2 = (tonumber(target.facing) or (unit.x or 0) < (target.x or 0) and -1 or 1) < 0 and -1 or 1
	local v3 = (target.x or 0) - v2 * (bodyColW + 8)
	local v4 = target.y or 0
	local area = bf.area

	if area then
		v3 = math.max((area.x or 0) + bodyColW / 2 + 4, math.min((area.x or 0) + (area.w or 640) - bodyColW / 2 - 4, v3))
	end

	local v5 = "__soul_split_" .. tostring(target.skin or target.kind or "")

	if bf.assets and bf.assets.units then
		bf.assets.units[v5] = bf.assets.units[target.skin]
	end

	local proxy = setmetatable({
		kind = "Soul Split",
		_enteredBattlefield = true,
		_entryAttackBlocked = false,
		speed = 0,
		_soulActive = true,
		spawnT = 1,
		_soulAge = 0,
		spawnRamp = 0.2,
		dmg = 0,
		isSoulSplit = true,
		coolTicks = 999999,
		isSummon = true,
		_soulBody = target,
		_soulWorld = bf,
		_soulRemaining = v1.duration,
		_soulDuration = v1.duration,
		_soulX = v3,
		_soulY = v4,
		skin = v5,
		facing = v2,
		anim = {
			frame = 1,
			name = "idle",
			t = 0
		},
		imprints = {},
		scale = target.scale,
		size = target.size
	}, effectiveHp)

	for i, item in ipairs({
		"col",
		"_bodyCol"
	}) do
		proxy[item .. "X"] = (target[item .. "X"] or (target.x or 0) - bodyColW / 2) + v3 - (target.x or 0)
		proxy[item .. "Y"] = target[item .. "Y"] or v4 - 16
		proxy[item .. "W"] = target[item .. "W"] or bodyColW
		proxy[item .. "H"] = target[item .. "H"] or 24
	end

	target._splitSoul = proxy
	bf.enemies[#bf.enemies + 1] = proxy
	unit._soulSplitWave, unit._soulSplitReadyAt = soulSplitWave, waveTimeAcc + v1.icd

	return proxy
end

function M.update(bf, dt)
	for i = #(bf.enemies or {}), 1, -1 do
		local enemies = bf.enemies[i]

		if enemies.isSoulSplit then
			enemies._soulAge = enemies._soulAge + dt
			enemies._soulRemaining = enemies._soulRemaining - dt

			for j, item in ipairs({
				"_soulFlash",
				"_soulShake"
			}) do
				local v1 = rawget(enemies, item)

				if v1 then
					v1.t = v1.t + dt

					if v1.t >= v1.dur then
						rawset(enemies, item, nil)
					end
				end
			end

			if not M.living(enemies) then
				enemies._soulActive = false

				if enemies._soulBody._splitSoul == enemies then
					enemies._soulBody._splitSoul = nil
				end

				table.remove(bf.enemies, i)
			end
		end
	end
end

function M.wrapDamage(a1, fn)
	return function(enemies, a2, a3, a4, a5)
		if not enemies or not enemies.isSoulSplit then
			return fn(enemies, a2, a3, a4, a5)
		end

		if not M.living(enemies) then
			return 0
		end

		local v1 = {}

		for k, v in pairs(a5 or {}) do
			v1[k] = v
		end

		v1.noProcs, v1.soulSplitDamage = true, true

		local v2 = fn(enemies._soulBody, a2, a3, nil, v1)

		if (tonumber(v2) or 0) > 0 then
			M.struck(enemies)
		end

		return v2
	end
end

return M
