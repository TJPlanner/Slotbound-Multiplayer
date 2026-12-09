-- Submodule: src.game.combat.decoy_dummy

local M = {}
local s1 = {
	__index = function(a1, a2)
		if a2 == "hp" then
			return a1._decoyHP
		end

		if a2 == "maxhp" then
			return a1._decoyMaxHP
		end

		if a2 == "alive" then
			return a1._decoyHP > 0
		end
	end,
	__newindex = function(a1, a2, a3)
		if a2 == "hp" then
			rawset(a1, "_decoyHP", math.max(0, math.min(a1._decoyHP, tonumber(a3) or 0)))
		elseif a2 == "alive" then
			if a3 == false then
				rawset(a1, "_decoyHP", 0)
			end
		elseif a2 ~= "maxhp" then
			rawset(a1, a2, a3)
		end
	end
}

function M.clear(bf)
	local decoyDummy = bf._decoyDummy

	if decoyDummy then
		decoyDummy.hp = 0

		M.destroy(bf, decoyDummy)
	end

	for i = #(bf.allies or {}), 1, -1 do
		if bf.allies[i].isDecoyDummy then
			table.remove(bf.allies, i)
		end
	end

	bf._decoyDummy = nil
end

function M.beginBattle(bf)
	M.clear(bf)

	local v1

	for i, item in ipairs(bf.ui and bf.ui._itemPurchased or {}) do
		if item.key == "DecoyDummy" then
			v1 = item

			break
		end
	end

	if not v1 then
		return
	end

	local v2 = 0

	for j, ally in ipairs(bf.allies or {}) do
		if ally.alive and not ally.dying and not ally.isSummon and not ally.isClone and not ally.isUndyingSoul then
			v2 = math.max(v2, ally.maxhp or ally.hp or 0)
		end
	end

	if v2 <= 0 then
		return
	end

	local itemLevelValue = require("src.game.item").levelValue(v1, "hpRatio", require("src.game.item").getById("51").hpRatio)
	local v3 = math.max(1, math.floor(v2 * itemLevelValue + 0.5))
	local allySize32 = bf.ui and bf.ui.battle and bf.ui.battle.allySize32 or 64
	local area = bf.area or {
		h = 520,
		y = 0,
		x = 0,
		w = 760
	}
	local v4 = area.x + math.floor(area.w * 0.46 + 0.5)
	local v5 = area.y + allySize32 * 0.5
	local v6 = area.y + area.h - allySize32 * 0.5

	if bf.getRosterClamp then
		local v7, v8, v9, v10 = bf:getRosterClamp(area)

		v4 = v8 or v4
		v5, v6 = v9 or v5, v10 or v6
	end

	local v11 = math.min(v4 + allySize32 * 1.375, area.x + area.w - allySize32 * 0.5)
	local roll = v5 + (love and love.math and love.math.random or math.random)() * math.max(0, v6 - v5)
	local proxy = setmetatable({
		atkTicks = 999999,
		sym = "DECOY",
		rank = 1,
		skin = "DecoyDummy",
		kind = "DecoyDummy",
		side = "ally",
		star = 1,
		speed = 0,
		hpbarShowT = 999999,
		isDecoyDummy = true,
		facing = 1,
		dmg = 0,
		_decoySpawnT = 0,
		distance = 0,
		coolTicks = 999999,
		_suppressAttack = true,
		isSummon = true,
		_decoyHP = v3,
		_decoyMaxHP = v3,
		x = v11,
		y = roll,
		_decoyX = v11,
		_decoyY = roll,
		anim = {
			frame = 1,
			name = "idle",
			t = 0
		},
		spawnVFX = {
			phase = 1,
			t = 0,
			dur = {
				0.2,
				0.35,
				0.25
			},
			tint = {
				0.75,
				0.55,
				0.32
			}
		}
	}, s1)

	bf._decoyDummy = proxy
	bf.allies[#bf.allies + 1] = proxy

	if _G.__slotTriggerItemPanelEffect then
		__slotTriggerItemPanelEffect(bf, "DecoyDummy", false)
	end
end

function M.canTarget(unit)
	return not unit or unit.side ~= "enemy" or not unit._decoyEntryBlocked
end

function M.target(self, unit)
	local decoyDummy = self and self._decoyDummy

	if not decoyDummy or not decoyDummy.alive or decoyDummy.dying or not unit or unit.side ~= "enemy" or unit._tricksterCharm then
		return
	end

	if not M.canTarget(unit) then
		return
	end

	if _G.__slotStage6RiftTargetAllowed and not __slotStage6RiftTargetAllowed(self, unit, decoyDummy) then
		return
	end

	return decoyDummy
end

function M.destroy(bf, unit)
	if not unit or not unit.isDecoyDummy then
		return false
	end

	if not unit._decoyDestroyed then
		unit._decoyDestroyed = true
		unit._decoyVanishT = 0
		unit.spawnVFX = {
			phase = 3,
			t = 0.25,
			dur = {
				0.2,
				0.35,
				0.25
			},
			tint = {
				0.75,
				0.55,
				0.32
			}
		}
	end

	unit.hp = 0
	unit.dying = false

	for i, enemy in ipairs(bf.enemies or {}) do
		if enemy.target == unit then
			enemy.target = nil
		end

		if enemy.pendingTarget == unit then
			enemy.pendingTarget = nil
			enemy.shotPending = false
		end
	end

	return true
end

function M.damage(bf, target, damage, rng, target2)
	if not target or not target.isDecoyDummy then
		return false
	end

	if not target.alive then
		return true
	end

	local hp = math.min(target.hp, math.max(0, tonumber(damage) or 0))

	target.hp = target.hp - hp

	if hp > 0 then
		bf.allyDetectUnlocked = true

		if target2 and target2.side == "enemy" and target2.alive and not target2.dying and not target2._wastelandPiperCharm and not target2._tricksterCharm then
			require("src.game.combat").shared_aggro.attacked(bf, target2)
		end

		local battle = bf.ui and bf.ui.battle or {}
		local hitShake = battle.hitShake or {}

		target.hitFlash = {
			t = 0,
			dur = battle.hitFlashDur or 0.16
		}
		target.hitShake = {
			t = 0,
			dur = hitShake.dur or 0.18,
			amp = hitShake.ampPx or 4
		}

		if rng then
			rng()
		end

		target.damagePopups = target.damagePopups or {}
		target.damagePopups[#target.damagePopups + 1] = {
			t = 0,
			stackIdx = 0,
			dur = 0.7,
			amt = hp
		}

		if #target.damagePopups > 2 then
			table.remove(target.damagePopups, 1)
		end
	end

	if target.hp <= 0 then
		M.destroy(bf, target)
	end

	return true
end

function M.update(bf, dt)
	local decoyDummy = bf._decoyDummy

	if not decoyDummy then
		return
	end

	if bf.mode ~= "battle" then
		M.clear(bf)

		return
	end

	dt = math.max(0, dt or 0)

	for i, item in ipairs({
		"hitFlash",
		"hitShake"
	}) do
		local v1 = decoyDummy[item]

		if v1 then
			v1.t = v1.t + dt

			if v1.t >= v1.dur then
				decoyDummy[item] = nil
			end
		end
	end

	if not decoyDummy.alive then
		M.destroy(bf, decoyDummy)
	end

	local v2

	if decoyDummy._decoyVanishT then
		decoyDummy._decoyVanishT = decoyDummy._decoyVanishT + dt
		v2 = 0.8 - decoyDummy._decoyVanishT

		if v2 <= 0 then
			decoyDummy._decoyVanishT = nil
			decoyDummy.spawnVFX = nil

			return
		end
	elseif decoyDummy._decoyDestroyed then
		return
	else
		decoyDummy._decoySpawnT = math.min(0.8, (decoyDummy._decoySpawnT or 0) + dt)
		v2 = decoyDummy._decoySpawnT
	end

	if v2 < 0.8 then
		local spawnVFX = decoyDummy.spawnVFX or {
			dur = {
				0.2,
				0.35,
				0.25
			},
			tint = {
				0.75,
				0.55,
				0.32
			}
		}

		if v2 < 0.2 then
			spawnVFX.phase, spawnVFX.t = 1, v2
		elseif v2 < 0.55 then
			spawnVFX.phase, spawnVFX.t = 2, v2 - 0.2
		else
			spawnVFX.phase, spawnVFX.t = 3, v2 - 0.55
		end

		decoyDummy.spawnVFX = spawnVFX
	elseif decoyDummy.alive then
		decoyDummy.spawnVFX = nil
	end

	decoyDummy.x, decoyDummy.y = decoyDummy._decoyX, decoyDummy._decoyY
	decoyDummy.target, decoyDummy.pendingTarget, decoyDummy.shotPending, decoyDummy._kb = nil, nil, false
	decoyDummy._suppressAttack = true
	decoyDummy.anim.name = "idle"
	decoyDummy.anim.t = (decoyDummy.anim.t or 0) + math.max(0, dt or 0)

	while decoyDummy.anim.t >= 0.15 do
		decoyDummy.anim.t = decoyDummy.anim.t - 0.15
		decoyDummy.anim.frame = decoyDummy.anim.frame % 4 + 1
	end
end

return M
