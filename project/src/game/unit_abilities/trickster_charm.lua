-- Submodule: src.game.unit_abilities.trickster_charm

local M = {}

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and (tonumber(unit.hp) or 0) > 0
end

local function fn1(unit)
	return unit and (unit.isBoss == true or unit.isFinalBoss == true or unit.finalBoss == true)
end

local function fn2(unit, unit2)
	local v1 = (tonumber(unit2 and unit2.x) or 0) - (tonumber(unit and unit.x) or 0)
	local v2 = (tonumber(unit2 and unit2.y) or 0) - (tonumber(unit and unit.y) or 0)

	return v1 * v1 + v2 * v2
end

local function fn3(unit, a1)
	if not unit or not unit.anim then
		return
	end

	if unit.anim.name ~= a1 then
		unit.anim.name = a1
		unit.anim.frame = 1
		unit.anim.t = 0
	end
end

local function fn4(unit)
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
	unit._pendingLizardHunterThrow = nil
	unit._stingerNeedlePending = nil
	unit._stingerNeedleFired = false
	unit._eyeWarlockOrbPending = nil
	unit._eyeWarlockOrbTarget = nil
	unit._eyeWarlockOrbCdT = 0
	unit._archRunePending = false
	unit._archRuneFired = false
	unit._archRuneTarget = nil
	unit._archRuneCdT = 0
	unit._archRageCasting = false
	unit._bloodMoonSlashCasting = false
	unit._bloodMoonSlashFired = false
	unit._bloodMoonSlashTarget = nil
	unit._bloodtailStingCasting = false
	unit._bloodtailStingApplied = false
	unit._bloodtailStingTarget = nil
	unit._beholderGazePending = false
	unit._beholderGazeFired = false
	unit._beholderGazeTarget = nil
	unit._beholderGazePreDelayT = 0
	unit._gazerGazeCasting = nil
	unit._gazerGazeShot = false
	unit._curseDollCasting = false
	unit._curseDollFired = false
	unit._curseDollTarget = nil
	unit._huntingCommandCasting = false
	unit._huntingCommandApplied = false
	unit._lizardShamanSeedCasting = false
	unit._lizardShamanSeedFired = false
	unit._lizardShamanSeedTarget = nil
	unit._dragonkinBoilingCasting = false
	unit._dragonkinBoilingApplied = false
	unit._lizardWarlordRoarCasting = false
	unit._lizardWarlordRoarApplied = false
	unit._batSummonCasting = false
	unit._batSummonFired = false
	unit._summonPending = false
	unit._summonFired = false
	unit._howlPending = false
	unit._howlApplied = false
	unit._berserkPending = false
	unit._berserkApplied = false
	unit._berserkAuraPending = false
	unit._berserkAuraApplied = false
	unit._berserkAuraWindupT = nil
end

function M.isValidTarget(unit, a1)
	return isUnitAlive(unit) and not unit._tricksterCharm and not unit._venomMawSwallowed and not fn1(unit) and require("src.game.combat").enemy_entry.canBeTargeted(a1, unit)
end

function M.findNearest(unit, a1, a2)
	local v1
	local v2

	for i, unit2 in ipairs(a1 or {}) do
		if unit2 ~= unit and M.isValidTarget(unit2, a2) and not require("src.game.unit_abilities").dimensional_duel.separated(a2, unit, unit2) then
			local v3 = fn2(unit, unit2)

			if not v2 or v3 < v2 then
				v1, v2 = unit2, v3
			end
		end
	end

	return v1, v2 and math.sqrt(v2) or math.huge
end

function M.findNearestMany(unit, a1, a2, a3)
	local list = {}

	for i, unit2 in ipairs(a1 or {}) do
		if unit2 ~= unit and M.isValidTarget(unit2, a3) and not require("src.game.unit_abilities").dimensional_duel.separated(a3, unit, unit2) then
			list[#list + 1] = {
				entity = unit2,
				distance = fn2(unit, unit2),
				index = i
			}
		end
	end

	table.sort(list, function(a, b)
		if a.distance == b.distance then
			return a.index < b.index
		end

		return a.distance < b.distance
	end)

	local v1 = {}
	local v2 = math.max(0, math.floor(tonumber(a2) or 1))

	for j = 1, math.min(v2, #list) do
		v1[j] = list[j].entity
	end

	return v1
end

local function fn5(unit, a1)
	local v1
	local v2

	for i, unit2 in ipairs(a1 or {}) do
		if unit2 ~= unit and isUnitAlive(unit2) and not unit2._tricksterCharm and not unit2._venomMawSwallowed and require("src.game.combat").enemy_entry.canBeTargeted(nil, unit2) then
			local v3 = fn2(unit, unit2)

			if not v2 or v3 < v2 then
				v1, v2 = unit2, v3
			end
		end
	end

	return v1, v2 and math.sqrt(v2) or math.huge
end

function M.apply(owner, unit, a1)
	if not M.isValidTarget(unit) then
		return false
	end

	if require("src.game.unit_abilities").dimensional_duel.separated(nil, owner, unit) then
		return false
	end

	fn4(unit)

	unit._tricksterCharm = {
		cooldown = 0,
		t = 0,
		hit = false,
		owner = owner,
		chainCast = require("src.game.combat").chain_casting.capture(owner),
		duration = math.max(0.01, tonumber(a1) or 3)
	}

	require("src.game.awakening").charm(owner._awakeningBattle, owner, unit, true)

	unit._tricksterCharmControlled = true
	unit._bossSkillBusy = false
	unit._venomMawBusy = false
	unit._forceRetarget = true
	unit.hitFlash = {
		t = 0,
		dur = 0.28,
		color = {
			0.95,
			0.24,
			0.64
		}
	}

	fn3(unit, "idle")

	return true
end

function M.release(unit, a1)
	if not unit or not unit._tricksterCharm then
		return false
	end

	fn4(unit)

	local owner = unit._tricksterCharm.owner

	unit._tricksterCharm = nil

	require("src.game.awakening").charm(unit._awakeningBattle, owner, unit, false, a1)

	unit._tricksterCharmControlled = nil
	unit._forceRetarget = true

	fn3(unit, "idle")

	return true
end

function M.update(unit, a1, a2, a3, fn, a4, a5, a6)
	local tricksterCharm = unit and unit._tricksterCharm

	if not tricksterCharm then
		return false
	end

	if not isUnitAlive(unit) then
		M.release(unit)

		return false
	end

	local v1 = math.max(0, tonumber(a2) or 0)
	local v2 = math.max(0, tonumber(a3) or v1)

	tricksterCharm.t = (tonumber(tricksterCharm.t) or 0) + v1

	if tricksterCharm.t >= (tonumber(tricksterCharm.duration) or 3) then
		M.release(unit, true)

		return false
	end

	fn4(unit)

	unit._tricksterCharmControlled = true
	unit._bossSkillBusy = false
	unit._venomMawBusy = false
	tricksterCharm.cooldown = math.max(0, (tonumber(tricksterCharm.cooldown) or 0) - v1)

	local unit2, v3 = fn5(unit, a1)

	tricksterCharm.target = unit2
	unit.target = unit2

	if not unit2 then
		tricksterCharm.attackT = nil
		tricksterCharm.hit = false

		fn3(unit, "idle")

		return true
	end

	unit.facing = (tonumber(unit2.x) or 0) >= (tonumber(unit.x) or 0) and 1 or -1

	if a5 == false then
		tricksterCharm.attackT = nil
		tricksterCharm.hit = false

		fn3(unit, "idle")

		return true
	end

	local attack = a4 and a4.animations and a4.animations.attack
	local frames = math.max(1, tonumber(attack and attack.frames) or 4)
	local speed = math.max(0.04, tonumber(attack and attack.speed) or 0.1)
	local v4 = math.max(0.3, frames * speed)
	local v5 = math.min(v4 - speed * 0.5, math.max(speed, v4 * 0.55))

	if tricksterCharm.attackT then
		tricksterCharm.attackT = tricksterCharm.attackT + v1

		fn3(unit, "attack")

		if not tricksterCharm.hit and v5 <= tricksterCharm.attackT then
			tricksterCharm.hit = true

			require("src.game.awakening").basicStart(unit._awakeningBattle, unit, unit2)

			if isUnitAlive(unit2) and not unit2._tricksterCharm and type(fn) == "function" then
				fn(unit2, math.max(0, tonumber(unit.dmg) or 0), unit, nil, {
					basicAttack = true,
					tricksterCharm = true
				})
			end
		end

		if v4 <= tricksterCharm.attackT then
			tricksterCharm.attackT = nil
			tricksterCharm.hit = false

			fn3(unit, "idle")
		end

		return true
	end

	local distance = math.max(12, tonumber(unit.distance) or 50)

	if v3 <= distance and tricksterCharm.cooldown <= 0 then
		tricksterCharm.attackT = 0
		tricksterCharm.hit = false
		tricksterCharm.cooldown = math.max(0.1, (tonumber(unit.atkTicks) or 60) / 60)

		fn3(unit, "attack")

		return true
	end

	if distance < v3 then
		local v6 = (tonumber(unit2.x) or 0) - (tonumber(unit.x) or 0)
		local v7 = (tonumber(unit2.y) or 0) - (tonumber(unit.y) or 0)
		local dist = math.sqrt(v6 * v6 + v7 * v7)

		if dist > 0.001 then
			local speed2 = math.min(math.max(0, v3 - distance * 0.82), math.max(0, tonumber(a6) or tonumber(unit.speed) or 30) * v2)

			unit.x = (tonumber(unit.x) or 0) + v6 / dist * speed2
			unit.y = (tonumber(unit.y) or 0) + v7 / dist * speed2
		end

		fn3(unit, "walk")
	else
		fn3(unit, "idle")
	end

	return true
end

return M
