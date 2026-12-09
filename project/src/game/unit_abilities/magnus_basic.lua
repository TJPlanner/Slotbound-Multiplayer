-- Submodule: src.game.unit_abilities.magnus_basic

local M = {}
local proxy = setmetatable({}, {
	__mode = "k"
})

function M.matches(unit)
	return unit and (unit.subclass == "마그누스" or unit.subclassName == "마그누스" or unit.subclassKey == "마그누스")
end

local function fn1(getUnitAssetForAlly, a1)
	local v1 = proxy[getUnitAssetForAlly]

	if not v1 then
		v1 = {}
		proxy[getUnitAssetForAlly] = v1
	end

	if v1[a1] then
		return v1[a1]
	end

	local attack = getUnitAssetForAlly.quads and getUnitAssetForAlly.quads.attack and getUnitAssetForAlly.quads.attack[a1]
	local attack2 = getUnitAssetForAlly.bounds and getUnitAssetForAlly.bounds.attack and getUnitAssetForAlly.bounds.attack[a1]

	if not attack or not attack2 or not getUnitAssetForAlly.imageData then
		return nil
	end

	local qx, qy = attack:getViewport()
	local list = {}

	for i = attack2.y, attack2.y + attack2.h - 1 do
		for j = attack2.x, attack2.x + attack2.w - 1 do
			local pxR, pxG, pxB, pxA = getUnitAssetForAlly.imageData:getPixel(qx + j, qy + i)

			if pxA and pxA > 0.05 then
				list[#list + 1] = {
					j,
					i
				}
			end
		end
	end

	v1[a1] = list

	return list
end

local function fn2(bf, unit, getUnitAssetForAlly, a1)
	local v1 = a1 / (getUnitAssetForAlly.frameH or 32)
	local idle = getUnitAssetForAlly.bounds and getUnitAssetForAlly.bounds.idle and getUnitAssetForAlly.bounds.idle[1]

	if not idle then
		return nil
	end

	local v2 = math.floor((unit.x or 0) - a1 / 2)
	local v3 = math.floor((unit.y or 0) - a1 / 2)
	local v4 = (getUnitAssetForAlly.frameW or 32) * v1
	local v5 = math.floor((a1 - v4) / 2 + 0.5)
	local v6 = (idle.x + idle.w * 0.5 - (getUnitAssetForAlly.frameW or 32) * 0.5) * v1
	local v7 = (idle.y + idle.h) * v1
	local magnusSpriteOffset = bf.ui and bf.ui.battle and bf.ui.battle.magnusSpriteOffset
	local v8 = v2 + v5 - v6 + math.floor((magnusSpriteOffset and magnusSpriteOffset.x or -3) * v1 + 0.5) + require("src.ui.widgets").sprite_anchor.turnShift(unit, getUnitAssetForAlly, v1)
	local v9 = math.floor(v3 + a1 - v7 + 0.5) + math.floor((magnusSpriteOffset and magnusSpriteOffset.y or -1) * v1 + 0.5)

	return v8 + require("src.game.projectiles").imp_explosion.getVisualOffsetX(unit), v9, v1
end

local function fn3(bf, unit, target, getUnitAssetForAlly, a1, a2, a3)
	local getUnitAssetForEnemy = bf.getUnitAssetForEnemy and bf:getUnitAssetForEnemy(target)

	if not getUnitAssetForEnemy or not getUnitAssetForEnemy.imageData or not target.colX or not target.colY or not target.colW or not target.colH or not (target.colW > 0) or not (target.colH > 0) then
		return false
	end

	local name = target.anim and target.anim.name or "idle"

	if not getUnitAssetForEnemy.quads or not getUnitAssetForEnemy.quads[name] then
		name = "idle"
	end

	local frames = getUnitAssetForEnemy.animations and getUnitAssetForEnemy.animations[name] and getUnitAssetForEnemy.animations[name].frames or 1
	local frame = math.max(1, math.min(target.anim and target.anim.frame or 1, frames))
	local quads = getUnitAssetForEnemy.quads and getUnitAssetForEnemy.quads[name] and getUnitAssetForEnemy.quads[name][frame]
	local bounds = getUnitAssetForEnemy.bounds and getUnitAssetForEnemy.bounds[name] and getUnitAssetForEnemy.bounds[name][frame]
	local attack = getUnitAssetForAlly.bounds and getUnitAssetForAlly.bounds.attack and getUnitAssetForAlly.bounds.attack[a2]
	local v1 = fn1(getUnitAssetForAlly, a2)
	local v2, v3, v4 = fn2(bf, unit, getUnitAssetForAlly, a1)

	if not quads or not bounds or not attack or not v1 or not v2 or not (bounds.w > 0) or not (bounds.h > 0) then
		return false
	end

	local v5 = (unit.facing or 1) < 0 and -1 or 1
	local v6, v7, v8 = require("src.game.awakening").basicVisual(unit, v2, v3, v4, v4)
	local v9 = v8
	local v10 = v7
	local v11 = v6 + (a3 or 0) * v5
	local v12 = v11 + (v5 < 0 and getUnitAssetForAlly.frameW - attack.x - attack.w or attack.x) * v9
	local v13 = v10 + attack.y * v9
	local v14 = target.colX + require("src.game.projectiles").imp_explosion.getVisualOffsetX(target)
	local colY = target.colY

	if v14 >= v12 + attack.w * v9 or v12 >= v14 + target.colW or colY >= v13 + attack.h * v9 or v13 >= colY + target.colH then
		return false
	end

	local qx, qy = quads:getViewport()
	local v15 = target.colW / bounds.w
	local v16 = target.colH / bounds.h

	for i, item in ipairs(v1) do
		local v17 = v11 + (v5 < 0 and getUnitAssetForAlly.frameW - item[1] - 1 or item[1]) * v9
		local v18 = v10 + item[2] * v9
		local v19 = math.max(v17, v14)
		local colW = math.min(v17 + v9, v14 + target.colW)
		local v20 = math.max(v18, colY)
		local colH = math.min(v18 + v9, colY + target.colH)

		if v19 < colW and v20 < colH then
			local v21 = math.max(0, math.floor((v19 - v14) / v15))
			local v22 = math.min(bounds.w - 1, math.ceil((colW - v14) / v15) - 1)
			local v23 = math.max(0, math.floor((v20 - colY) / v16))
			local v24 = math.min(bounds.h - 1, math.ceil((colH - colY) / v16) - 1)

			for j = v23, v24 do
				for k = v21, v22 do
					local v25 = (target.facing or 1) < 0 and bounds.w - 1 - k or k
					local pxR, pxG, pxB, pxA = getUnitAssetForEnemy.imageData:getPixel(qx + bounds.x + v25, qy + bounds.y + j)

					if pxA and pxA > 0.05 then
						return true
					end
				end
			end
		end
	end

	return false
end

function M.update(bf, unit, opts, a1, fn, fn4)
	if not unit or not unit.anim or unit.anim.name ~= "attack" then
		return true
	end

	local getUnitAssetForAlly = bf.getUnitAssetForAlly and bf:getUnitAssetForAlly(unit)

	if not getUnitAssetForAlly or not getUnitAssetForAlly.imageData or not getUnitAssetForAlly.quads or not getUnitAssetForAlly.bounds then
		return true
	end

	local frames = getUnitAssetForAlly and getUnitAssetForAlly.animations and getUnitAssetForAlly.animations.attack and getUnitAssetForAlly.animations.attack.frames or 10
	local frame = math.min(unit.anim.frame or 1, frames)

	if frame < 3 then
		return false
	end

	if require("src.game.awakening").isV8Family(unit, bf) and not opts.awakeningTargets then
		local list = {}

		local function fn5(unit3)
			if not unit3.alive or unit3.dying or fn4 and not fn4(unit3, unit, bf) then
				return false
			end

			for i4 = 3, frames do
				if fn3(bf, unit, unit3, getUnitAssetForAlly, a1, i4) then
					return true
				end
			end

			return false
		end

		for i, unit2 in ipairs(bf.enemies or {}) do
			if fn5(unit2) then
				list[#list + 1] = unit2
			end
		end

		table.sort(list, function(a, b)
			if a == opts.target then
				return b ~= opts.target
			end

			if b == opts.target then
				return false
			end

			return (a.x - unit.x)^2 + (a.y - unit.y)^2 < (b.x - unit.x)^2 + (b.y - unit.y)^2
		end)

		local v1 = {}

		for j = 1, math.min(3, #list) do
			v1[j] = list[j]
		end

		opts.awakeningTargets = true

		require("src.game.awakening").basicTargets(bf, unit, v1, 3, fn5)
	end

	opts.targets = opts.targets or {}
	opts.count = opts.count or 0

	for k = math.max(3, math.min(frame, (opts.lastFrame or 2) + 1)), frame do
		local list2 = {}

		for i2, target in ipairs(bf.enemies or {}) do
			if not opts.targets[target] and (not fn4 or fn4(target, unit, bf)) and (not _G.__slotStage6RiftTargetAllowed or _G.__slotStage6RiftTargetAllowed(bf, unit, target)) and (fn3(bf, unit, target, getUnitAssetForAlly, a1, k) or not require("src.game.awakening").isModern(unit) and target == opts.target and require("src.game.awakening").value(unit, "W15") > 0 and fn3(bf, unit, target, getUnitAssetForAlly, a1, k, require("src.game.awakening").value(unit, "W15"))) then
				local v2 = (target.x or 0) - (unit.x or 0)
				local v3 = (target.y or 0) - (unit.y or 0)

				list2[#list2 + 1] = {
					enemy = target,
					distance = v2 * v2 + v3 * v3,
					index = i2
				}
			end
		end

		table.sort(list2, function(a, b)
			if a.enemy == opts.target or b.enemy == opts.target then
				return a.enemy == opts.target
			end

			if a.distance == b.distance then
				return a.index < b.index
			end

			return a.distance < b.distance
		end)

		for i3, item in ipairs(list2) do
			if opts.count >= 3 then
				break
			end

			local enemy = item.enemy
			local v4 = opts.count == 0 and opts.dmg or math.floor((opts.dmg or 0) * 0.6 + 0.5)

			opts.targets[enemy] = true
			opts.count = opts.count + 1

			fn(enemy, v4, unit, nil, {
				areaDamage = true,
				battleSkillDamage = opts.skillDamage == true,
				imprintDamage = opts.imprintDamage == true,
				crossfireAttack = opts.crossfireAttack,
				basicAttack = opts.basicAttack == true
			})
		end

		if opts.count >= 3 then
			break
		end
	end

	opts.lastFrame = frame

	return opts.count >= 3 or frames <= frame
end

return M
