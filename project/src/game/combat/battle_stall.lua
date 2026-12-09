-- Submodule: src.game.combat.battle_stall

local anchored_stance = require("src.game.combat.anchored_stance")
local rockfall = require("src.game.combat.rockfall")

local M = {
	MAX_REPORTS = 3,
	MOVE_PX = 3,
	FIELD_S = 15,
	STALL_S = 6
}

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and (tonumber(unit.hp) or 0) > 0
end

local function fn1(unit)
	return isUnitAlive(unit) and unit.rosterIndex ~= nil and not unit.isSummon and not unit.isClone and not unit.isShadowMinion and not unit.isFireSpirit and not unit.isUndyingSoul and not unit.isTower and not unit.isDecoyDummy and not unit.isGuardianGolem and not unit.isWoodenWatchtower and not unit.isItemEffect
end

local function canCastSkill(unit)
	return (tonumber(unit.stunT) or 0) > 0 or (tonumber(unit.fearT) or 0) > 0 or unit._caveBasiliskPetrified or unit._oathHelmStone or unit._venomMawSwallowed or unit._succubusCharm or unit._wastelandPiperCharm or unit._cosmicPressure or (tonumber(unit._frostSpikeFreezeT) or 0) > 0
end

local function fn2(a1)
	return type(a1) == "number" and ("%.1f"):format(a1) or tostring(a1)
end

local function fn3(unit)
	local list = {}

	for k, v in pairs(unit) do
		if type(k) == "string" and (k:sub(1, 1) == "_" or k:match("T$") or k == "shotPending" or k == "pendingTarget" or k == "target") and v ~= nil and v ~= false then
			local valType = type(v)

			if valType == "number" then
				if v ~= 0 then
					list[#list + 1] = k .. "=" .. fn2(v)
				end
			elseif valType == "boolean" or valType == "string" then
				list[#list + 1] = k .. "=" .. tostring(v)
			elseif valType == "table" and not k:match("Memo$") and not k:match("Fx$") then
				list[#list + 1] = k .. "={" .. (v.kind and tostring(v.kind) or v.phase and tostring(v.phase) or "") .. "}"
			end
		end
	end

	table.sort(list)

	return table.concat(list, " ")
end

local function fn4(a1, a2)
	local list = {}

	for k, v in pairs(a1 or {}) do
		if type(v) == "table" then
			list[#list + 1] = tostring(v[a2] or v.id or v.key or "?")
		else
			list[#list + 1] = tostring(v)
		end
	end

	table.sort(list)

	return table.concat(list, ",")
end

local function fn5(unit)
	return ("%s x=%s y=%s hp=%s/%s anim=%s/%s entered=%s %s"):format(tostring(unit.kind or unit.skin), fn2(unit.x), fn2(unit.y), fn2(unit.hp), fn2(unit.maxhp), tostring(unit.anim and unit.anim.name), tostring(unit.anim and unit.anim.frame), tostring(unit._enteredBattlefield), fn3(unit))
end

local function fn6(bf, unit)
	local v1 = anchored_stance.range(unit)
	local target = unit.target
	local formatted = {
		("%s sym=%s rank=%s grade=%s role=%s x=%s y=%s anim=%s/%s facing=%s"):format(tostring(unit.subclassName or unit.subclass or unit.name or unit.sym), tostring(unit.sym), tostring(unit.rank), tostring(unit.grade), tostring(unit.role), fn2(unit.x), fn2(unit.y), tostring(unit.anim and unit.anim.name), tostring(unit.anim and unit.anim.frame), tostring(unit.facing)),
		("  range=%s distance=%s speed=%s atk=%s coolTicks=%s dealt=%s skill=%s:%s:%s"):format(fn2(v1), fn2(unit.distance), fn2(unit.speed), fn2(unit.dmg), fn2(unit.coolTicks), fn2(unit._battleDamageDealt), tostring(unit.skill and unit.skill.kind), tostring(unit.skill and unit.skill.state), tostring(unit.skill and unit.skill.ready)),
		"  imprints=" .. fn4(unit.imprints, "id") .. " options=" .. fn4(unit.randomOptions, "id") .. " awakening=" .. fn4(unit.awakening and unit.awakening.selected or nil),
		"  flags: " .. fn3(unit)
	}

	if not target then
		formatted[#formatted + 1] = "  target: none"
	else
		local v2 = (target.x or 0) - (unit.x or 0)
		local v3 = (target.y or 0) - (unit.y or 0)

		formatted[#formatted + 1] = ("  target (center distance %s): %s"):format(fn2(math.sqrt(v2 * v2 + v3 * v3)), fn5(target))
	end

	local globalAggroTarget = bf.globalAggroTarget

	formatted[#formatted + 1] = ("  globalAggro=%s focusFire=%s detectUnlocked=%s"):format(globalAggroTarget and tostring(globalAggroTarget.kind) or "nil", bf.focusFireTarget and tostring(bf.focusFireTarget.kind) or "nil", tostring(bf.allyDetectUnlocked))

	return table.concat(formatted, "\n")
end

local function fn7(bf, a1, ally, a2)
	local battleStall = bf._battleStall

	if battleStall.reports >= M.MAX_REPORTS then
		return
	end

	battleStall.reports = battleStall.reports + 1

	local okRuntimeDiagnostics, RuntimeDiagnostics = pcall(require, "src.runtime_diagnostics")

	if not okRuntimeDiagnostics or not RuntimeDiagnostics or not RuntimeDiagnostics.recordEvent then
		return
	end

	local list = {}

	for i, item in ipairs(bf.ui and bf.ui._itemPurchased or {}) do
		list[#list + 1] = tostring(item.id or item.key)
	end

	local formatted = {
		("%s | version %s stage %s difficulty %s endless %s wave %s battle %.1fs"):format(a1, tostring(require("src.data.constants").VERSION), tostring(bf.stage or bf.currentStage), tostring(bf.difficulty), tostring(type(bf.endless) == "table"), tostring(bf.wave and bf.wave.id), battleStall.time),
		"items " .. table.concat(list, ",")
	}

	if ally then
		formatted[#formatted + 1] = "STALLED " .. fn6(bf, ally)
	end

	for j, item2 in ipairs(a2 or {}) do
		formatted[#formatted + 1] = item2
	end

	for k, unit in ipairs(bf.allies or {}) do
		if unit ~= ally and isUnitAlive(unit) then
			formatted[#formatted + 1] = ("ally %s x=%s y=%s anim=%s target=%s dealt=%s"):format(tostring(unit.subclassName or unit.subclass or unit.name or unit.sym), fn2(unit.x), fn2(unit.y), tostring(unit.anim and unit.anim.name), unit.target and tostring(unit.target.kind) or "nil", fn2(unit._battleDamageDealt))
		end
	end

	for i2, unit2 in ipairs(bf.enemies or {}) do
		if unit2.alive then
			formatted[#formatted + 1] = "enemy " .. fn5(unit2)
		end
	end

	pcall(RuntimeDiagnostics.recordEvent, "BATTLE_STALL", table.concat(formatted, "\n"))
end

function M.beginBattle(self)
	if self then
		self._battleStall = nil
	end
end

M.NOFOE_S, M.NOENTRY_S = 8, 30

local function fn8(bf)
	local list = {}
	local v1 = false

	for i, unit in ipairs(bf.enemies or {}) do
		if not unit.isHusk and not unit.isSoulSplit and (unit.alive or unit._shadowConsumed or unit._shadowConsumedPending) then
			list[#list + 1] = ("held by enemy alive=%s dying=%s %s"):format(tostring(unit.alive), tostring(unit.dying), fn5(unit))
			v1 = true
		end
	end

	for j, item in ipairs(bf.vfx or {}) do
		if item.kind == "darkharvest" and (item.t or 0) < (item.dur or 0.75) then
			list[#list + 1] = ("held by dark harvest t=%s dur=%s"):format(fn2(item.t), fn2(item.dur))
			v1 = true
		end
	end

	list[#list + 1] = ("rockfall=%s spawned=%s queue=%s victoryPending=%s"):format(tostring(rockfall.hasPending(bf)), tostring(bf._enemySpawned), tostring(bf._enemySpawnQueue ~= nil), tostring(bf.victoryPending and bf.victoryPending.active))

	return list, v1
end

M.holding = fn8

local function fn9(bf, battleStall, dt)
	local v1 = rockfall.hasPending(bf) or not bf._enemySpawned and bf._enemySpawnQueue
	local count = 0
	local v2 = false

	for i, unit in ipairs(bf.enemies or {}) do
		if isUnitAlive(unit) then
			count = count + 1

			if unit._enteredBattlefield then
				v2 = true
			end
		end
	end

	if v1 or count > 0 then
		battleStall.noFoeT = 0
	else
		battleStall.noFoeT = (battleStall.noFoeT or 0) + dt

		if battleStall.noFoeT >= M.NOFOE_S and not battleStall.noFoeReported then
			local v3, v4 = fn8(bf)

			if v4 then
				battleStall.noFoeReported = true

				fn7(bf, "wave unfinished with no enemy left", nil, v3)
			end
		end
	end

	if not (count > 0) or v2 or not not v1 then
		battleStall.noEntryT = 0
	else
		battleStall.noEntryT = (battleStall.noEntryT or 0) + dt

		if battleStall.noEntryT >= M.NOENTRY_S and not battleStall.noEntryReported then
			battleStall.noEntryReported = true

			fn7(bf, "no enemy has entered the field", nil, fn8(bf))
		end
	end
end

function M.update(bf, dt)
	dt = tonumber(dt) or 0

	if not bf or bf.mode ~= "battle" or bf.sandboxMode or bf.gameOver or dt <= 0 or (tonumber(bf.timeStopT) or 0) > 0 or bf._judgementIntroLockActive then
		return
	end

	local battleStall = bf._battleStall

	if not battleStall then
		battleStall = {
			reports = 0,
			time = 0,
			fieldT = 0,
			units = setmetatable({}, {
				__mode = "k"
			})
		}
		bf._battleStall = battleStall
	end

	battleStall.time = battleStall.time + dt

	fn9(bf, battleStall, dt)

	local total = 0
	local count = 0

	for i, unit in ipairs(bf.enemies or {}) do
		if isUnitAlive(unit) and not unit._tricksterCharm then
			count = count + 1
			total = total + (tonumber(unit.hp) or 0)

			if unit._enteredBattlefield then
				battleStall.engaged = true
			end
		end
	end

	if count == 0 or not battleStall.engaged then
		battleStall.fieldT, battleStall.enemyHP = 0

		return
	end

	local total2 = 0

	for j, unit2 in ipairs(bf.allies or {}) do
		if isUnitAlive(unit2) then
			total2 = total2 + (tonumber(unit2.hp) or 0)
		end

		if fn1(unit2) then
			local units = battleStall.units[unit2]
			local v1 = (tonumber(unit2._battleDamageDealt) or 0) + (tonumber(unit2._battleHealed) or 0)

			if units and not canCastSkill(unit2) and not (v1 > units.dealt) and not (math.abs((unit2.x or 0) - units.x) + math.abs((unit2.y or 0) - units.y) >= M.MOVE_PX) then
				units.t = units.t + dt

				if units.t >= M.STALL_S and not units.reported then
					units.reported = true

					fn7(bf, "ally stalled", unit2)
				end
			else
				units = units or {}
				units.x, units.y, units.dealt, units.t = unit2.x or 0, unit2.y or 0, v1, 0
				battleStall.units[unit2] = units
			end
		end
	end

	if battleStall.enemyHP == total and battleStall.allyHP == total2 then
		battleStall.fieldT = battleStall.fieldT + dt

		if battleStall.fieldT >= M.FIELD_S and not battleStall.fieldReported then
			battleStall.fieldReported = true

			fn7(bf, "battle stalled (no damage on either side)")
		end
	else
		battleStall.fieldT = 0
	end

	battleStall.enemyHP, battleStall.allyHP = total, total2
end

return M
