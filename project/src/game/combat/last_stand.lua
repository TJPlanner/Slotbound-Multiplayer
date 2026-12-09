-- Submodule: src.game.combat.last_stand

local rockfall = require("src.game.combat.rockfall")

local M = {}

M.CAP = 3
M.FALL_CAP = 6

local function fn1(unit)
	return unit and not unit.isHusk and not unit.isSoulSplit and (unit.alive or unit._shadowConsumed or unit._shadowConsumedPending) and true or false
end

local function fn2(a1)
	return type(a1) == "table" and #a1 > 0
end

function M.inFlight(bf)
	for i, proj in ipairs(bf.projectiles or {}) do
		if proj.alive and proj.side ~= "enemy" and not proj.ferretCourier and not proj.cosmeticBladeWave then
			return true
		end
	end

	for j, meteor in ipairs(bf.meteors or {}) do
		if meteor.side ~= "enemy" then
			return true
		end
	end

	if fn2(bf._skywardAir) or fn2(bf._chainQueue) or fn2(bf._ricochetStones) or fn2(bf._boomerangs) then
		return true
	end

	for k, item in ipairs({
		bf.vfx or {},
		bf.vfxList or {}
	}) do
		for i2, item2 in ipairs(item) do
			if item2._damagePending and not item2._damageDealt and not item2.finished and (type(item2.owner) ~= "table" or item2.owner.side ~= "enemy") then
				return true
			end
		end
	end

	return (tonumber(bf.timeStopT) or 0) > 0
end

local function fn3(opts, a1)
	local total = 0

	local function fn4(a2, a3, a4)
		a3 = tonumber(a3) or 0

		if a3 <= 0 then
			return 0
		end

		return math.max(0, math.floor(((tonumber(a2) or 0) + math.min(a3, a1)) / a4 + 1e-09))
	end

	local poison = opts.poison

	if type(poison) == "table" then
		local maxhp = tonumber(opts.maxhp) or tonumber(opts.hp) or 100

		total = total + fn4(poison.timer, poison.dur, 0.5) * math.max(3, math.floor(maxhp * (tonumber(poison.maxHPFrac) or 0.012) + 0.5))
	end

	local firebreatherBurn = opts.firebreatherBurn

	if type(firebreatherBurn) == "table" then
		local tickDamage = tonumber(firebreatherBurn.tickDamage) or (tonumber(firebreatherBurn.sourceAtk) or tonumber(type(firebreatherBurn.source) == "table" and firebreatherBurn.source.dmg) or 0) * 0.4

		total = total + fn4(firebreatherBurn.tickT, firebreatherBurn.t, 1) * math.max(0, math.floor(tickDamage + 0.5))
	end

	local flameEruptionBurn = opts._flameEruptionBurn

	if type(flameEruptionBurn) == "table" then
		total = total + fn4(flameEruptionBurn.tickT, flameEruptionBurn.t, 1) * math.max(0, tonumber(flameEruptionBurn.damage) or 0)
	end

	return total
end

function M.hold(bf, a1, a2)
	if type(bf) ~= "table" or type(a1) ~= "table" then
		return false
	end

	if (tonumber(bf.baseHP) or 0) <= 0 or bf._waveEnemyBreached then
		return false
	end

	if bf._enemySpawnQueue and not bf._enemySpawned or rockfall.hasPending(bf) then
		return false
	end

	a1.held = (a1.held or 0) + math.max(0, tonumber(a2) or 0)

	local count = 0
	local v1 = true
	local v2 = M.CAP - a1.held

	for i, enemy in ipairs(bf.enemies or {}) do
		if fn1(enemy) then
			local effectiveHp = (tonumber(enemy.hp) or 0) - math.max(0, tonumber(enemy._storedDamage) or 0)

			if not enemy.dying and not (effectiveHp <= 0) then
				count = count + 1

				if v2 <= 0 or effectiveHp > fn3(enemy, v2) then
					v1 = false
				end
			end
		end
	end

	if count == 0 then
		return a1.held < M.FALL_CAP
	end

	if a1.announced or a1.held >= M.CAP then
		return false
	end

	for j, ally in ipairs(bf.allies or {}) do
		if ally.alive and ally._miracleDown then
			return true
		end
	end

	if M.inFlight(bf) then
		return true
	end

	return v1
end

function M.onlyHarmlessLeft(bf)
	if not bf or require("src.game.combat").rockfall.hasPending(bf) then
		return false
	end

	if not bf._enemySpawned and bf._enemySpawnQueue then
		return false
	end

	local v1 = false

	for i, unit in ipairs(bf.enemies or {}) do
		if fn1(unit) then
			if not unit.noBaseDamage then
				return false
			end

			v1 = true
		end
	end

	return v1
end

return M
