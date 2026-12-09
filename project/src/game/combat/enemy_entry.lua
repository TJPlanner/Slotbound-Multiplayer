-- Submodule: src.game.combat.enemy_entry

return {
	canBeTargeted = function(bf, unit)
		if not unit or unit.side == "ally" or unit.awakeningPoint then
			return true
		end

		if unit._enteredBattlefield then
			return true
		end

		if unit.side ~= "enemy" and not unit.kind and unit._entryAttackBlocked == nil then
			return true
		end

		local area = bf and bf.area

		if not area or not area.w or not (area.w > 0) then
			return not unit._entryAttackBlocked
		end

		local ui = bf.ui or {}
		local v1 = (area.x or 0) + area.w - math.floor(12 * (ui.scale or 1))
		local enemyEntrySize = bf._enemyEntrySize or ui.battle and ui.battle.allySize32 or 32
		local v2 = math.max(32, math.floor(math.max(32, enemyEntrySize) / 32) * 32)
		local v3 = (unit.x or 0) + v2 * 0.5

		if bf.entitySpriteBoundsWorld then
			local v4, v5, v6 = bf:entitySpriteBoundsWorld(unit, v2)

			if v4 and v6 and v6 > 0 then
				v3 = v4 + v6
			end
		end

		if v3 <= v1 then
			unit._enteredBattlefield, unit._entryAttackBlocked = true, false

			return true
		end

		unit._entryAttackBlocked = true

		return false
	end,
	clearSpawn = function(a1, unit, a2, a3)
		if not a1 or not unit or not tonumber(a3) or not a1.entitySpriteBoundsWorld then
			return 0
		end

		local anim = unit.anim
		local name = anim and anim.name
		local frame = anim and anim.frame
		local v1 = -math.huge

		for i, item in ipairs({
			"walk",
			"idle"
		}) do
			for j = 1, 16 do
				if anim then
					anim.name, anim.frame = item, j
				end

				local v2, v3, v4 = a1:entitySpriteBoundsWorld(unit, a2)

				if v2 and v4 and v4 > 0 then
					v1 = math.max(v1, a3 - v2)
				end

				if not anim then
					break
				end
			end
		end

		if anim then
			anim.name, anim.frame = name, frame
		end

		if v1 <= -1 then
			return 0
		end

		local v5 = v1 + 1

		unit.x = (tonumber(unit.x) or 0) + v5

		for k, item2 in ipairs({
			"baseX",
			"_stage6RiftSafeX",
			"_stage6RiftPlacementSafeX"
		}) do
			if tonumber(unit[item2]) then
				unit[item2] = unit[item2] + v5
			end
		end

		return v5
	end,
	walk = function(a1, unit, a2, a3, a4, a5)
		unit.target = nil
		unit.shotPending = false
		unit.pendingTarget = nil
		unit._meleeLoop = false
		unit._pendingGoblinHit = nil
		unit._pendingOrcHit = nil
		unit._pendingHowlHit = nil
		unit._eyeWarlockOrbPending = nil
		unit._eyeWarlockOrbTarget = nil

		local v1 = (unit.speed or 30) * (a3 or 1)

		if _G.__slotStage4MarshMoveSpeed then
			v1 = __slotStage4MarshMoveSpeed(unit, v1)
		end

		local v2 = v1 * require("src.game.awakening").speed(a1, unit) * require("src.game.combat").slow_effects.movementMultiplier(unit)

		if a5 or (unit.stunT or 0) > 0 then
			unit.stunT = nil
			unit._stunIdleApplied = nil
			unit._suppressAttack = nil
		end

		local gateNetT = not (a4 or unit._kb or (unit._ankleTrapT or 0) > 0 or (unit._gateNetT or 0) > 0) and math.max(0, v2 * (a2 or 0)) or 0

		unit.x = (unit.x or 0) - gateNetT
		unit.facing = -1

		if unit.anim and not unit.dying then
			local v3 = gateNetT > 0 and "walk" or "idle"

			if unit.anim.name ~= v3 then
				unit.anim.name = v3
				unit.anim.frame = 1
				unit.anim.t = 0
				unit.anim.reverse = nil
			end
		end
	end,
	animate = function(unit, a1, a2)
		if not unit.anim or not a1 or not a1.animations or unit.dying or (unit._frostSpikeFreezeT or 0) > 0 then
			return
		end

		local v1 = unit.anim.name == "walk" and "walk" or "idle"

		if not a1.animations[v1] then
			v1 = a1.animations.walk and "walk" or "idle"
		end

		local animations = a1.animations[v1]

		if not animations then
			return
		end

		if unit.anim.name ~= v1 then
			unit.anim.name = v1
			unit.anim.frame = 1
			unit.anim.t = 0
			unit.anim.reverse = nil
		end

		local speed = math.max(0.001, animations.speed or 0.12)

		if not unit.anim._desynced then
			unit.anim.frame = love.math.random(1, math.max(1, animations.frames or 1))
			unit.anim.t = love.math.random() * speed * 0.9
			unit.anim._desynced = true
		end

		unit.anim.t = (unit.anim.t or 0) + math.max(0, a2 or 0)

		local v2 = math.floor(unit.anim.t / speed)

		unit.anim.t = unit.anim.t - v2 * speed
		unit.anim.frame = ((unit.anim.frame or 1) - 1 + v2) % math.max(1, animations.frames or 1) + 1
	end
}
