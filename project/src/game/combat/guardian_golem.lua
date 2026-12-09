-- Submodule: src.game.combat.guardian_golem

local separation = require("src.game.combat.separation")

local M = {}

M.name = "수호 골렘"

function M.owned(bf)
	for i, item in ipairs(bf.ui and bf.ui._itemPurchased or {}) do
		if item.key == "GuardianGolem" then
			return true
		end
	end

	return false
end

function M.stats(a1, a2)
	local list = {}
	local list2 = {}

	for i, item in ipairs(a1 or {}) do
		if (a2 or item.alive and not item.dying and item.side == "ally") and not item.isSummon and not item.isClone and not item.isUndyingSoul and not item.isShadowMinion and not item.isGuardianGolem then
			local stats = a2 and item.stats or nil

			list[#list + 1] = stats and stats.hp or item.maxhp or item.hp or 0
			list2[#list2 + 1] = stats and stats.atk or item.dmg or 0
		end
	end

	if #list == 0 then
		return 1, 1
	end

	table.sort(list, function(a, b)
		return b < a
	end)
	table.sort(list2, function(a, b)
		return b < a
	end)

	local v1 = math.min(3, #list)
	local total = 0
	local total2 = 0

	for j = 1, v1 do
		total = total + list[j]
		total2 = total2 + list2[j]
	end

	return math.max(1, math.floor(total / v1 * 0.9 + 0.5)), math.max(1, math.floor(total2 / v1 * 0.4 + 0.5))
end

function M.preparation(bf, a1, a2)
	if not M.owned(bf) then
		bf._guardianGolemPreview = nil

		separation.setPlacementSummon(bf, "GuardianGolem", nil)

		return
	end

	if bf.mode == "battle" then
		return
	end

	a2 = a2 or bf.area

	if not a2 or not bf.getRosterClamp then
		return
	end

	local v1, v2, v3, v4 = bf:getRosterClamp(a2)
	local guardianGolemPreview = bf._guardianGolemPreview

	if not guardianGolemPreview then
		guardianGolemPreview = {
			atkTicks = 72,
			alive = true,
			side = "ally",
			facing = 1,
			rank = 1,
			atkPeriod = 1.2,
			kind = "GuardianGolem",
			speed = 25,
			role = "warrior",
			_spawnTime = 0,
			star = 1,
			skin = "GuardianGolem",
			distance = 50,
			isGuardianGolem = true,
			isSummon = true,
			sym = M.name,
			name = M.name,
			nameKo = M.name,
			anim = {
				frame = 1,
				name = "idle",
				t = 0
			},
			_groundFraction = (love and love.math and love.math.random or math.random)()
		}
		bf._guardianGolemPreview = guardianGolemPreview
	end

	separation.setPlacementSummon(bf, "GuardianGolem", guardianGolemPreview)

	guardianGolemPreview.x = math.max(v1, math.min(v2, guardianGolemPreview.x or v2))
	guardianGolemPreview.y = math.max(v3, math.min(v4, guardianGolemPreview.y or v3 + (v4 - v3) * guardianGolemPreview._groundFraction))

	local v5, v6 = M.stats(bf.rosterUnits, true)

	guardianGolemPreview.hp, guardianGolemPreview.maxhp, guardianGolemPreview.dmg = v5 or 1, v5 or 1, v6 or 1
	guardianGolemPreview.stats = {
		hp = guardianGolemPreview.maxhp,
		atk = guardianGolemPreview.dmg,
		aspd = 1 / guardianGolemPreview.atkPeriod,
		distance = guardianGolemPreview.distance
	}
	a1 = math.max(0, a1 or 0)

	if guardianGolemPreview.lift then
		local lift = guardianGolemPreview.lift

		lift.t = (lift.t or 0) + a1

		if guardianGolemPreview._held then
			if lift.state ~= "rising" then
				lift.offset = 5 + 1.5 * math.sin(lift.t * math.pi * 4)
			else
				local v7 = math.min(1, lift.t / 0.2)

				lift.offset = 5 * (1 - (1 - v7)^2)

				if v7 >= 1 then
					lift.state = "held"
					lift.t = 0
				end
			end
		else
			if lift.state ~= "dropping" then
				lift.state = "dropping"
				lift.t = 0
				lift.startOffset = lift.offset
			end

			local v8 = math.min(1, lift.t / 0.08)

			lift.offset = (lift.startOffset or 5) * (1 - v8)

			if v8 >= 1 then
				guardianGolemPreview.lift = nil
			end
		end

		local offset = math.max(0, math.min(1, (lift.offset or 0) / 5))

		lift.shadowScaleMul = 1 - 0.1 * offset
		lift.shadowAlphaMul = 1 - 0.2 * offset
	end

	guardianGolemPreview.anim.t = guardianGolemPreview.anim.t + a1

	while guardianGolemPreview.anim.t >= 0.15 do
		guardianGolemPreview.anim.t = guardianGolemPreview.anim.t - 0.15
		guardianGolemPreview.anim.frame = guardianGolemPreview.anim.frame % 4 + 1
	end

	guardianGolemPreview._spawnTime = math.min(0.8, guardianGolemPreview._spawnTime + a1)

	if not (guardianGolemPreview._spawnTime < 0.8) then
		guardianGolemPreview.spawnVFX = nil
	else
		local spawnVFX = guardianGolemPreview.spawnVFX or {
			dur = {
				0.2,
				0.35,
				0.25
			},
			tint = {
				0.55,
				0.75,
				0.45
			}
		}

		if guardianGolemPreview._spawnTime < 0.2 then
			spawnVFX.phase, spawnVFX.t = 1, guardianGolemPreview._spawnTime
		elseif guardianGolemPreview._spawnTime < 0.55 then
			spawnVFX.phase, spawnVFX.t = 2, guardianGolemPreview._spawnTime - 0.2
		else
			spawnVFX.phase, spawnVFX.t = 3, guardianGolemPreview._spawnTime - 0.55
		end

		guardianGolemPreview.spawnVFX = spawnVFX
	end

	return guardianGolemPreview
end

function M.clear(bf)
	for i = #(bf.allies or {}), 1, -1 do
		if bf.allies[i].isGuardianGolem then
			table.remove(bf.allies, i)
		end
	end

	bf._guardianGolem = nil
end

function M.beginBattle(bf)
	M.clear(bf)

	if not M.owned(bf) then
		return
	end

	local hp, damage = M.stats(bf.allies, false)
	local area = bf.area or {
		h = 520,
		y = 0,
		x = 0,
		w = 760
	}
	local v1, v2, v3, v4 = bf:getRosterClamp(area)
	local roll = v3 + (love and love.math and love.math.random or math.random)() * (v4 - v3)
	local guardianGolemPreview = bf._guardianGolemPreview

	if guardianGolemPreview then
		v2 = math.max(v1, math.min(v2, guardianGolemPreview.x))
		roll = math.max(v3, math.min(v4, guardianGolemPreview.y))
		guardianGolemPreview._held = false
		guardianGolemPreview.lift = nil
	end

	local v5 = {
		atkTicks = 72,
		alive = true,
		dying = false,
		role = "warrior",
		atkPeriod = 1.2,
		kind = "GuardianGolem",
		speed = 25,
		skin = "GuardianGolem",
		coolTicks = 0,
		spawnT = 0,
		hpbarShowT = 0,
		star = 1,
		distance = 50,
		rank = 1,
		side = "ally",
		facing = 1,
		spawnRamp = 0.15,
		spawnGrace = 0.25,
		isGuardianGolem = true,
		isSummon = true,
		sym = M.name,
		name = M.name,
		nameKo = M.name,
		x = v2,
		y = roll,
		baseX = v2,
		baseY = roll,
		hp = hp,
		maxhp = hp,
		dmg = damage,
		anim = {
			frame = 1,
			name = "idle",
			_desynced = true,
			t = 0
		},
		imprints = {},
		spawnVFX = {
			phase = 1,
			t = 0,
			dur = {
				0.2,
				0.35,
				0.25
			},
			tint = {
				0.55,
				0.75,
				0.45
			}
		}
	}

	if guardianGolemPreview then
		v5.spawnVFX = nil
		v5.anim.frame, v5.anim.t = guardianGolemPreview.anim.frame, guardianGolemPreview.anim.t
	end

	bf._guardianGolem = v5
	bf.allies[#bf.allies + 1] = v5
end

function M.share(self, unit, hp)
	local guardianGolem = self and self._guardianGolem

	if not self or self.mode ~= "battle" or not guardianGolem or not guardianGolem.alive or guardianGolem.dying or not (guardianGolem.hp > 0) or not unit or unit.side ~= "ally" or unit == guardianGolem or not not unit.isDecoyDummy then
		return
	end

	if require("src.game.unit_abilities").dimensional_duel.separated(self, unit, guardianGolem) then
		return
	end

	local v1 = 0.3

	for i, item in ipairs(self.ui and self.ui._itemPurchased or {}) do
		if item.key == "GuardianGolem" then
			v1 = require("src.game.item").levelValue(item, "healShare", item.healShare or 0.3)

			break
		end
	end

	local hp2 = math.min(guardianGolem.maxhp - guardianGolem.hp, math.max(0, hp or 0) * v1)

	if hp2 <= 0 then
		return
	end

	guardianGolem.hp = guardianGolem.hp + hp2

	require("src.ui.effects").healing_feedback.apply(guardianGolem, hp2)
	require("src.ui.effects").healing_feedback.healerPlus(self, guardianGolem)
end

function M.heal(a1, unit, a2, a3, a4, a5, a6, a7)
	if not unit or unit.isGuardianGolem then
		return 0
	end

	if a3 and require("src.game.unit_abilities").dimensional_duel.separated(a1, a3, unit) then
		return 0
	end

	local hp = unit.hp or 0

	if unit.side == "enemy" then
		a2 = require("src.game.combat").spiked_buckler.enemyHeal(unit, a2)
	end

	a2 = math.max(0, a2 or 0) * require("src.game.combat").faction.healMultiplier(a1, unit)

	if unit.side == "ally" then
		a2 = a2 * require("src.game.endless").healMultiplier(unit)
	end

	a2 = a2 * require("src.game.combat").overtime.healMul(a1)
	unit.hp = math.min(unit.maxhp or hp, hp + a2)

	local hp2 = math.max(0, unit.hp - hp)

	if a5 or a6 then
		require("src.game.combat").battle_meter.healed(a5 or unit, hp2, a6, a7, unit)
	end

	M.share(a1, unit, hp2)

	if a2 - hp2 > 0 then
		local v1, v2 = require("src.game.combat").overflowing_chalice.onOverflow(a1, unit, a2 - hp2)

		if a4 then
			a4.overflowUsed = (a4.overflowUsed or 0) + (v2 or 0)
		end
	end

	return hp2
end

function M.beginDeath(a1, unit)
	if not unit or not unit.isGuardianGolem then
		return false
	end

	if not unit.dying then
		unit.hp = 0
		unit.dying = true
		unit.deathT = 0
		unit.coolTicks = 999999
		unit.target = nil
		unit.pendingTarget = nil
		unit.shotPending = false
		unit._guardianHit = nil
		unit._forceAnim = nil
		unit._meleeLoop = false
		unit.reviving = nil
		unit._kb = nil
		unit.anim = {
			name = "death",
			frame = 1,
			_desynced = true,
			t = 0
		}
	end

	return true
end

function M.onAnimation(a1, unit, fn, fn2)
	local guardianHit = unit._guardianHit

	if not guardianHit then
		return
	end

	if unit.dying or not unit.alive or not unit.anim or unit.anim.name ~= "attack" then
		unit._guardianHit = nil

		return
	end

	if unit.anim.frame >= 3 then
		unit._guardianHit = nil

		if fn(guardianHit.target, unit, a1) then
			fn2(guardianHit.target, guardianHit.dmg, unit, nil, {
				basicAttack = true
			})
		end
	end
end

return M
