-- Submodule: src.game.combat.cursed_mushroom

local M = {
	clear = function(a1)
		a1._cursedMushroomClock = 0
		a1._cursedMushroomActive = {}
	end,
	ratio = function(a1)
		for i, item in ipairs(a1.ui and a1.ui._itemPurchased or {}) do
			if item.key == "CursedMushroom" or tostring(item.id or "") == "08" then
				local byId = require("src.game.item").getById("08")

				return require("src.game.item").levelValue(item, "transferRatio", byId.transferRatio or {
					0.6,
					0.8,
					1
				}), byId.transferRadius or 70
			end
		end
	end
}

local function fn1(bf, fx, a1)
	if type(fx) ~= "table" then
		return
	end

	local cursedMushroomClock = bf._cursedMushroomClock or 0
	local v1
	local v2
	local v3
	local damage

	if a1 == "poison" then
		v1 = tonumber(fx.dur) or 0
		v3 = 0.5
		v2 = v3 - (tonumber(fx.timer) or 0)
		damage = math.max(3, math.floor((tonumber(bf._cursedMushroomDeadMaxHP) or 0) * (tonumber(fx.maxHPFrac) or 0.012) * require("src.game.endless").poisonScale(bf) + 0.5))

		if bf._cursedMushroomDeadBoss and _G.__slotModifyBossDamageToEnemy then
			damage = math.floor(__slotModifyBossDamageToEnemy(bf._cursedMushroomDeadBoss, nil, damage, nil, bf) + 0.5)
		end
	elseif a1 == "bleed" then
		v1 = (tonumber(fx.dur) or 0) - (tonumber(fx.t) or 0)
		v3 = math.max(0.01, tonumber(fx.tickInterval) or 0.5)
		v2 = tonumber(fx.nextTick) or v3
		damage = tonumber(fx.dmg) or 0
	else
		v1 = tonumber(fx.t) or 0
		v3 = 1
		v2 = v3 - (tonumber(fx.tickT) or 0)
		damage = tonumber(fx.damage or fx.tickDamage) or 0
	end

	if v1 <= 0 or damage <= 0 then
		return
	end

	local v4 = math.max(0, v2)
	local list = {}

	for i = 1, 1000 do
		local v5 = cursedMushroomClock + v4 + (i - 1) * v3

		if v5 > cursedMushroomClock + v1 + 1e-07 then
			break
		end

		list[#list + 1] = {
			at = v5,
			damage = damage
		}
	end

	if #list == 0 then
		return
	end

	return {
		next = 1,
		origin = fx,
		kind = a1,
		ticks = list,
		expiresAt = cursedMushroomClock + v1
	}
end

local function fn2(unit, a1, cursedMushroomClock)
	local list = {}
	local total = 0
	local v1 = 0

	for i = unit.next, #unit.ticks do
		local ticks = unit.ticks[i]

		if ticks.at >= cursedMushroomClock - 1e-07 and ticks.at <= unit.expiresAt + 1e-07 then
			total = total + ticks.damage

			local v2 = math.floor(total * a1 + 0.5)

			list[#list + 1] = {
				at = ticks.at,
				damage = v2 - v1
			}
			v1 = v2
		end
	end

	if v1 <= 0 then
		return
	end

	return {
		next = 1,
		origin = unit.origin,
		kind = unit.kind,
		ticks = list,
		expiresAt = unit.expiresAt
	}
end

function M.onDeath(bf, opts)
	if not bf or not opts or opts.side ~= "enemy" then
		return
	end

	local v1, v2 = M.ratio(bf)

	if not v1 then
		return
	end

	local cursedMushroomClock = bf._cursedMushroomClock or 0
	local v3
	local v4

	for i, enemy in ipairs(bf.enemies or {}) do
		if enemy ~= opts and enemy.alive and not enemy.dying and (enemy.hp or 0) > 0 and not enemy.isHusk then
			local v5 = (enemy.x or 0) - (opts.x or 0)
			local v6 = (enemy.y or 0) - (opts.y or 0)
			local distSq = v5 * v5 + v6 * v6

			if distSq <= v2 * v2 and (not v4 or distSq < v4) then
				v3, v4 = enemy, distSq
			end
		end
	end

	local cursedMushroomActive = bf._cursedMushroomActive or {}

	bf._cursedMushroomActive = cursedMushroomActive

	local list = {}

	bf._cursedMushroomDeadMaxHP = opts.maxhp
	bf._cursedMushroomDeadBoss = opts.isBoss and opts or nil

	for j, item in ipairs({
		{
			opts.poison,
			"poison"
		},
		{
			opts._bleed,
			"bleed"
		},
		{
			opts._rustyBleed,
			"bleed"
		},
		{
			opts._flameEruptionBurn,
			"burn"
		},
		{
			opts.firebreatherBurn,
			"burn"
		}
	}) do
		local v7 = fn1(bf, item[1], item[2])

		if v7 then
			list[#list + 1] = v7
		end
	end

	bf._cursedMushroomDeadMaxHP, bf._cursedMushroomDeadBoss = nil

	for k, cursedMushroomDot in ipairs(opts._cursedMushroomDots or {}) do
		if cursedMushroomActive[cursedMushroomDot.origin] == opts then
			cursedMushroomActive[cursedMushroomDot.origin] = nil
			list[#list + 1] = cursedMushroomDot
		end
	end

	opts._cursedMushroomDots = nil

	if not v3 then
		return
	end

	local v8 = false

	for i2, unit in ipairs(list) do
		if not cursedMushroomActive[unit.origin] then
			local v9 = fn2(unit, unit.passedOn and math.min(v1, 1) or v1, cursedMushroomClock)

			if v9 then
				v9.passedOn = true
				v3._cursedMushroomDots = v3._cursedMushroomDots or {}
				v3._cursedMushroomDots[#v3._cursedMushroomDots + 1] = v9
				cursedMushroomActive[v9.origin] = v3
				v8 = true
			end
		end
	end

	if v8 and _G.__slotTriggerItemPanelEffect then
		__slotTriggerItemPanelEffect(bf, "CursedMushroom", false)
	end
end

function M.update(bf, a1, fn)
	local v1 = (bf._cursedMushroomClock or 0) + math.max(0, tonumber(a1) or 0)

	bf._cursedMushroomClock = v1

	local cursedMushroomActive = bf._cursedMushroomActive or {}

	for i, enemy in ipairs(bf.enemies or {}) do
		local cursedMushroomDots = enemy._cursedMushroomDots

		if cursedMushroomDots then
			for j = #cursedMushroomDots, 1, -1 do
				local cursedMushroomDot = cursedMushroomDots[j]

				while enemy.alive and not enemy.dying and cursedMushroomActive[cursedMushroomDot.origin] == enemy and cursedMushroomDot.next <= #cursedMushroomDot.ticks and cursedMushroomDot.ticks[cursedMushroomDot.next].at <= v1 + 1e-07 do
					local v2 = cursedMushroomDot.ticks[cursedMushroomDot.next]

					cursedMushroomDot.next = cursedMushroomDot.next + 1

					if v2.damage > 0 then
						fn(enemy, v2.damage, nil, nil, {
							battleSkillDamage = true,
							dot = true,
							[cursedMushroomDot.kind] = true
						})

						if cursedMushroomDot.kind == "poison" then
							enemy.poisonHitFlash = {
								dur = 0.32,
								t = 0
							}
						elseif cursedMushroomDot.kind == "bleed" then
							enemy.bleedHitFlash = {
								dur = 0.32,
								t = 0
							}
						end
					end
				end

				if cursedMushroomActive[cursedMushroomDot.origin] == enemy and (cursedMushroomDot.next > #cursedMushroomDot.ticks or v1 >= cursedMushroomDot.expiresAt - 1e-07) then
					cursedMushroomActive[cursedMushroomDot.origin] = nil

					table.remove(cursedMushroomDots, j)
				end
			end

			if #cursedMushroomDots == 0 then
				enemy._cursedMushroomDots = nil
			end
		end
	end
end

return M
