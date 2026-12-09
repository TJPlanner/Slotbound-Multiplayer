-- Submodule: src.game.unit_abilities.moonlit_memory

local arrow_rain = require("src.game.unit_abilities.arrow_rain")
local chain_spear = require("src.game.unit_abilities.chain_spear")

local M = {
	FADE = 0.45,
	LINGER = 0.5,
	RELEASE = 0.45,
	canAct = chain_spear.canAct,
	runtime = function(a1)
		return require("src.game.awakening").runtime(a1)
	end
}

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and (unit.hp or 0) > 0
end

function M.finishCast(unit)
	local skill = unit.skill
	local memoryCast = skill.memoryCast

	if memoryCast and memoryCast.memory and memoryCast.memory.state == "charge" then
		memoryCast.memory.finished = true
	end

	skill.state, skill.active, skill.memoryCast, skill.cdT = nil, false, nil, require("src.game.combat").chain_casting.reset(skill)
	unit._casting, unit._suppressAttack = false, false
	unit._forceAnim, unit._forceAnimT = nil, 0
end

function M.updateCast(bf, unit, dt, a1, a2)
	local skill = unit.skill

	if not M.canAct(unit) then
		if skill.memoryCast then
			M.finishCast(unit)
		end

		return
	end

	local activeAnim = skill.activeAnim or "attack3"

	if skill.memoryCast then
		if not unit.anim or unit.anim.name ~= activeAnim then
			M.finishCast(unit)

			return
		end

		unit._casting, unit._suppressAttack = true, true
		unit._forceAnim, unit._forceAnimT = activeAnim, math.max(0.2, dt + 0.1)

		return
	end

	skill.cdT = math.min(skill.cd or 8, (skill.cdT or 0) + dt)

	if skill.cdT < (skill.cd or 8) then
		return
	end

	skill.ready = true

	if not unit.anim or not arrow_rain.candidates(bf, unit, a1, a2)[1] then
		return
	end

	require("src.game.combat").chain_casting.begin(unit)

	skill.state, skill.active, skill.ready, skill.cdT = "active", true, false, require("src.game.combat").chain_casting.reset(skill)
	skill.memoryCast = {
		released = false
	}
	unit._pendingCavalryHit, unit._pendingWarriorHit, unit.shotPending, unit.pendingTarget = nil, nil, false
	unit._casting, unit._suppressAttack = true, true
	unit._forceAnim, unit._forceAnimT = activeAnim, math.max(0.2, dt + 0.1)
	unit.anim.name, unit.anim.frame, unit.anim.t, unit.anim.reverse = activeAnim, 1, 0
	unit.anim._desynced = true
	skill.memoryCast.memory = M.charge(bf, unit)
end

function M.marker(getUnitAssetForAlly, unit)
	local skill = unit and unit.skill or {}
	local runtime = M.runtime(unit).marker or {
		247,
		247,
		247
	}

	return require("src.game.projectiles").space_hunter_projectile.findAttackMarker(getUnitAssetForAlly, {
		cacheKey = "_moonlitMemoryMarker",
		exactPixel = true,
		animation = skill.activeAnim or "attack3",
		frame = skill.releaseFrame or 4,
		r = runtime[1],
		g = runtime[2],
		b = runtime[3]
	})
end

function M.source(bf, owner)
	local getUnitAssetForAlly = bf and bf.getUnitAssetForAlly and bf:getUnitAssetForAlly(owner)
	local v1
	local v2

	if getUnitAssetForAlly then
		v1, v2 = M.marker(getUnitAssetForAlly, owner)
	end

	if not v1 then
		return nil
	end

	return require("src.game.projectiles").spellblade_vortex.spritePoint(bf, owner, getUnitAssetForAlly, v1, v2, false)
end

function M.charge(bf, unit)
	local v1 = {
		stored = 0,
		state = "charge",
		t = 0,
		cap = 0,
		kind = "moonlit_memory",
		dur = math.huge,
		owner = unit,
		style = M.runtime(unit).style,
		hover = tonumber(M.runtime(unit).hover),
		x = unit.x,
		y = unit.y,
		motes = {},
		heals = {},
		pixel = math.max(1, math.floor(require("src.game.projectiles").spellblade_vortex.drawSize(bf) / 32 + 0.5))
	}

	v1.sx, v1.sy = M.source(bf, unit)

	if not v1.sx then
		v1.sx, v1.sy = (unit.x or 0) - 9 * v1.pixel / 2, (unit.y or 0) - 11 * v1.pixel / 2
	end

	bf.vfx = bf.vfx or {}
	bf.vfx[#bf.vfx + 1] = v1

	return v1
end

function M.frameDuration(unit, a1, a2)
	local skill = unit.skill

	if not skill or not skill.memoryCast or not unit.anim or unit.anim.name ~= (skill.activeAnim or "attack3") then
		return a1, a2
	end

	return skill.animationSpeed or 0.1, 1
end

function M.onAnimation(bf, unit, a1, a2, a3, a4)
	local skill = unit.skill
	local memoryCast = skill and skill.memoryCast

	if not memoryCast then
		return
	end

	if not M.canAct(unit) or not unit.anim or unit.anim.name ~= (skill.activeAnim or "attack3") then
		M.finishCast(unit)

		return
	end

	local releaseFrame = skill.releaseFrame or 4

	if not memoryCast.released and releaseFrame <= (unit.anim.frame or 1) then
		unit.anim.frame, unit.anim.t = releaseFrame, 0
		memoryCast.released = true
		memoryCast.memory = M.begin(bf, unit, a2, memoryCast.memory)

		return
	end

	local activeAnim = a1 and a1.animations and a1.animations[skill.activeAnim or "attack3"]

	if unit.anim.frame > (activeAnim and activeAnim.frames or 7) then
		M.finishCast(unit)
	end
end

function M.begin(bf, unit, a1, bf2)
	local runtime = M.runtime(unit)
	local v1 = (tonumber(runtime.capMul) or 3) * math.min(math.max(0, tonumber(a1) or 0), tonumber(runtime.atkCap) or math.huge)
	local list = {}

	for i, unit2 in ipairs(bf.allies or {}) do
		if isUnitAlive(unit2) and not unit2.isDecoyDummy then
			list[#list + 1] = unit2
		end
	end

	if not bf2 or not not bf2.finished then
		bf2 = M.charge(bf, unit)
	end

	bf2.chargeT = bf2.t
	bf2.t, bf2.state, bf2.span, bf2.ratio, bf2.cap, bf2.stored = 0, "memory", tonumber(runtime.duration) or 4, tonumber(runtime.ratio) or 0.3, v1, 0
	bf2.maxTargets, bf2.allies, bf2.motes, bf2.heals, bf2.x, bf2.y = tonumber(runtime.maxTargets) or 2, list, {}, {}, unit.x, unit.y
	bf2.split, bf2.strikeRatio, bf2.strikeRange, bf2.strikeDelay = runtime.split == true, tonumber(runtime.strikeRatio), tonumber(runtime.strikeRange), tonumber(runtime.strikeDelay)

	local v2, v3 = M.source(bf, unit)

	if v2 then
		bf2.sx, bf2.sy = v2, v3
	end

	bf._moonlitMemories = bf._moonlitMemories or {}

	table.insert(bf._moonlitMemories, bf2)

	return bf2
end

local function fn1(bf, skill)
	local moonlitMemories = bf and bf._moonlitMemories

	for i = #(moonlitMemories or {}), 1, -1 do
		if moonlitMemories[i] == skill then
			table.remove(moonlitMemories, i)
		end
	end
end

function M.direct(unit, target, opts)
	if not unit or unit.side ~= "ally" or not target or target.side ~= "enemy" or target == unit then
		return false
	end

	if target._tricksterCharm or target.isFirebreatherBurn or target.isPoison or target.isDamageOverTime then
		return false
	end

	opts = opts or {}

	return not opts.dot and not opts.burn and not opts.poison and not opts.bleed and not opts.damageOverTime and not opts.hpCost and not opts.hpLoss and not opts.selfDamage and not opts.indirect and not opts.reflected and opts.directDamage ~= false
end

function M.record(self, unit, target, a1, a2, opts)
	local moonlitMemories = self and self._moonlitMemories

	if not moonlitMemories or not moonlitMemories[1] or (tonumber(a1) or 0) <= 0 or not M.direct(unit, target, opts) then
		return
	end

	local v1 = math.min(a1, math.max(0, tonumber(a2) or 0))

	if v1 <= 0 then
		return
	end

	for i, moonlitMemory in ipairs(moonlitMemories) do
		if moonlitMemory.state == "memory" and not moonlitMemory.finished and not require("src.game.unit_abilities").dimensional_duel.separated(self, moonlitMemory.owner, unit) then
			local stored = math.min(v1 * moonlitMemory.ratio, math.max(0, moonlitMemory.cap - moonlitMemory.stored))

			if stored > 0 then
				moonlitMemory.stored = moonlitMemory.stored + stored
				moonlitMemory.motes[#moonlitMemory.motes + 1] = {
					t = moonlitMemory.t or 0,
					ally = unit,
					x = unit.x,
					y = unit.y,
					amount = stored
				}
			end
		end
	end
end

function M.plan(bf, a1, a2, a3, a4)
	if require("src.game.awakening").param(a4, "H23", "single_target_total_heal_pct") > 0 then
		a1 = a1 * require("src.game.awakening").param(a4, "H23", "single_target_total_heal_pct") / 100
		a2 = 1
	end

	local list = {}

	for i, unit in ipairs(bf and bf.allies or {}) do
		local maxhp = tonumber(unit.maxhp) or 0

		if isUnitAlive(unit) and maxhp > 0 and not unit.isDecoyDummy and not unit.isGuardianGolem and maxhp > (unit.hp or 0) and (not a4 or not require("src.game.unit_abilities").dimensional_duel.separated(bf, a4, unit)) then
			list[#list + 1] = {
				ally = unit,
				share = (unit.hp or 0) / maxhp,
				index = i
			}
		end
	end

	table.sort(list, function(a, b)
		if a.share ~= b.share then
			return a.share < b.share
		end

		return a.index < b.index
	end)

	local list2 = {}

	if (a1 or 0) <= 0 then
		return list2
	end

	for j = 1, math.min(a2 or 2, #list) do
		local ally = list[j].ally

		list2[#list2 + 1] = {
			ally = ally,
			need = (ally.maxhp or 0) - (ally.hp or 0),
			amount = math.min(a1, (ally.maxhp or 0) - (ally.hp or 0))
		}
	end

	if a3 then
		local v1 = a1
		local list3 = {}

		for k, item in ipairs(list2) do
			item.amount = 0
			list3[#list3 + 1] = item
		end

		while v1 > 1e-09 and list3[1] do
			local v2 = v1 / #list3
			local list4 = {}

			for i2, item2 in ipairs(list3) do
				local amount = math.min(v2, item2.need - item2.amount)

				item2.amount, v1 = item2.amount + amount, v1 - amount

				if item2.need - item2.amount > 1e-09 then
					list4[#list4 + 1] = item2
				end
			end

			if #list4 == #list3 then
				break
			end

			list3 = list4
		end
	end

	return list2
end

function M.strongest(bf, a1, fn, a2)
	local v1
	local v2

	for i, unit in ipairs(bf and bf.enemies or {}) do
		if isUnitAlive(unit) and (not fn or fn(unit, a1, bf)) then
			local v3 = ((unit.x or 0) - (a1.x or 0))^2 + ((unit.y or 0) - (a1.y or 0))^2

			if (not a2 or v3 <= a2 * a2) and (not v1 or (unit.hp or 0) > (v1.hp or 0) or (unit.hp or 0) == (v1.hp or 0) and v3 < v2) then
				v1, v2 = unit, v3
			end
		end
	end

	return v1
end

function M.heal(bf, skill)
	skill.healed = true

	for i, heal in ipairs(skill.heals) do
		local ally = heal.ally
		local amount = skill.split and (heal.amount or 0) or skill.stored or 0

		if isUnitAlive(ally) and amount > 0 then
			heal.healed = require("src.game.awakening").nativeHeal(bf, skill.owner, ally, amount, {})

			require("src.game.awakening").shield(bf, ally, "H22", (skill.stored or 0) * require("src.game.awakening").param(skill.owner, "H22", "stored_amount_shield_pct") / 100 / math.max(1, #skill.heals), nil, skill.owner)

			if heal.healed > 0 then
				require("src.ui.effects").healing_feedback.apply(ally, heal.healed)
				require("src.ui.effects").healing_feedback.healerPlus(bf, ally)
			end
		end
	end
end

function M.strikeNow(bf, skill, fn, fn2)
	local strike = skill.strike

	strike.done = true

	if not strike.target or not isUnitAlive(strike.target) or fn and not fn(strike.target, skill.owner, bf) then
		strike.target = M.strongest(bf, skill.owner, fn, skill.strikeRange)
	end

	if not strike.target or not fn2 then
		return
	end

	strike.x, strike.y = strike.target.x, strike.target.y

	local hp = math.max(0, tonumber(strike.target.hp) or 0)

	fn2(strike.target, strike.amount, skill.owner, nil, {
		moonlitMemory = true,
		battleSkillDamage = true,
		basicAttack = false
	})

	strike.dealt = hp - math.max(0, tonumber(strike.target.hp) or 0)
end

function M.track(bf, skill, fn, fn2)
	if skill.finished then
		return
	end

	local elapsed = skill.t or 0

	if isUnitAlive(skill.owner) then
		skill.x, skill.y = skill.owner.x, skill.owner.y
	end

	if skill.state == "charge" then
		if not isUnitAlive(skill.owner) then
			skill.finished = true
		end

		return
	end

	if skill.state == "memory" then
		if not isUnitAlive(skill.owner) then
			skill.state, skill.endT = "fade", elapsed

			fn1(bf, skill)

			return
		end

		if elapsed < skill.span then
			return
		end

		fn1(bf, skill)

		skill.endT = skill.span
		skill.heals = M.plan(bf, skill.stored, skill.maxTargets, skill.split, skill.owner)

		if (skill.strikeRatio or 0) > 0 and (skill.stored or 0) > 0 then
			local target = M.strongest(bf, skill.owner, fn, skill.strikeRange)

			if target then
				skill.strike = {
					target = target,
					amount = skill.stored * skill.strikeRatio,
					x = target.x,
					y = target.y
				}
			end
		end

		skill.state = (skill.heals[1] or skill.strike) and "release" or "fade"
	elseif skill.state == "release" then
		if not skill.healed and elapsed >= skill.endT + M.RELEASE then
			M.heal(bf, skill)
		end

		local strike = skill.strike

		if strike and not strike.done then
			if strike.target and isUnitAlive(strike.target) then
				strike.x, strike.y = strike.target.x, strike.target.y
			end

			if elapsed >= skill.endT + (skill.strikeDelay or M.RELEASE) then
				M.strikeNow(bf, skill, fn, fn2)
			end
		end

		if elapsed >= skill.endT + math.max(M.RELEASE, strike and skill.strikeDelay or 0) + M.LINGER then
			skill.finished = true
		end
	elseif elapsed >= (skill.endT or 0) + M.FADE then
		skill.finished = true
	end
end

function M.endBattle(bf)
	for i, unit in ipairs(bf and bf.allies or {}) do
		if unit.skill and unit.skill.kind == "MoonlitMemory" and unit.skill.memoryCast then
			M.finishCast(unit)
		end
	end

	for j, item in ipairs(bf and bf.vfx or {}) do
		if item.kind == "moonlit_memory" then
			item.finished = true
		end
	end

	if bf then
		bf._moonlitMemories = nil
	end
end

return M
