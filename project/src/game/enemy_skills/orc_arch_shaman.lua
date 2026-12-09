-- Submodule: src.game.enemy_skills.orc_arch_shaman

local M = {
	ringHitsUnit = function(a1, unit, a2, a3, a4)
		if not a1 or not unit or not a2 or not a2.imageData or not a2.quads or not a2.bounds or not unit.colX or not unit.colY or not unit.colW or not unit.colH then
			return false
		end

		local name = unit.anim and unit.anim.name or "idle"

		if not a2.quads[name] or not a2.bounds[name] then
			name = "idle"
		end

		local frames = a2.animations and a2.animations[name] and a2.animations[name].frames or 1
		local frame = math.max(1, math.min(unit.anim and unit.anim.frame or 1, frames))
		local quads = a2.quads[name] and a2.quads[name][frame]
		local bounds = a2.bounds[name] and a2.bounds[name][frame]

		if not quads or not bounds or not bounds.w or not bounds.h or not (bounds.w > 0) or not (bounds.h > 0) then
			return false
		end

		local v1 = unit.colW / bounds.w
		local v2 = unit.colH / bounds.h

		if v1 <= 0 or v2 <= 0 then
			return false
		end

		local qx, qy = quads:getViewport()
		local v3 = a1.x or 0
		local v4 = a1.y or 0
		local v5 = a3 * a3
		local v6 = a4 * a4
		local colX = math.max(math.floor(unit.colX), math.floor(v3 - a4))
		local colY = math.max(math.floor(unit.colY), math.floor(v4 - a4))
		local colW = math.min(math.ceil(unit.colX + unit.colW) - 1, math.ceil(v3 + a4) - 1)
		local colH = math.min(math.ceil(unit.colY + unit.colH) - 1, math.ceil(v4 + a4) - 1)

		for i = colY, colH do
			local v7 = i + 0.5

			for j = colX, colW do
				local v8 = j + 0.5
				local v9 = v8 - v3
				local v10 = v7 - v4
				local distSq = v9 * v9 + v10 * v10

				if v5 <= distSq and distSq <= v6 then
					local v11 = (v8 - unit.colX) / v1
					local v12 = (v7 - unit.colY) / v2

					if v11 >= 0 and v11 < bounds.w and v12 >= 0 and v12 < bounds.h then
						if (unit.facing or 1) < 0 then
							v11 = bounds.w - 1 - v11
						end

						local pxR, pxG, pxB, pxA = a2.imageData:getPixel(math.floor(qx + bounds.x + v11), math.floor(qy + bounds.y + v12))

						if pxA and pxA > 0 then
							return true
						end
					end
				end
			end
		end

		return false
	end
}

function M.updateSplash(a1, skill, a2, fn, fn2, fn3, a3, a4)
	local hitCount = skill._hitCount or 0
	local maxTargets = skill.maxTargets or 2

	if maxTargets <= hitCount then
		return
	end

	local v1 = math.max(0, math.min(a3, a4) - 1.5)
	local v2 = math.max(a3, a4) + 1.5
	local list = {}

	for i, item in ipairs(a2 or {}) do
		if item ~= skill.directTarget and (not skill.hitTargets or not skill.hitTargets[item]) and fn2(item, skill.owner, a1) and M.ringHitsUnit(skill, item, fn(item), v1, v2) then
			local v3 = (item.colX or item.x or 0) + (item.colW or 0) * 0.5 - (skill.x or 0)
			local v4 = (item.colY or item.y or 0) + (item.colH or 0) * 0.5 - (skill.y or 0)

			list[#list + 1] = {
				ally = item,
				d2 = v3 * v3 + v4 * v4
			}
		end
	end

	table.sort(list, function(a, b)
		return a.d2 < b.d2
	end)

	skill.hitTargets = skill.hitTargets or {}

	for j, item2 in ipairs(list) do
		if maxTargets <= hitCount then
			break
		end

		local ally = item2.ally

		if not skill.hitTargets[ally] and fn2(ally, skill.owner, a1) then
			fn3(ally, skill.dmg or 1, skill.owner, {
				basicAttack = true,
				area_damage = true
			})

			skill.hitTargets[ally] = true
			hitCount = hitCount + 1
		end
	end

	skill._hitCount = hitCount
end

M.LIFE = 3

local function fn1(bf, a1)
	bf.vfx = bf.vfx or {}
	bf.vfx[#bf.vfx + 1] = a1

	return a1
end

function M.shot(bf, owner, fx)
	if not bf or not fx or fx.asset ~= "OrcArchShamanAttack" or not fx.x then
		return nil
	end

	local v1 = math.sqrt((fx.vx or 0)^2 + (fx.vy or 0)^2)

	return fn1(bf, {
		t = 0,
		kind = "arch_shot",
		owner = owner,
		p = fx,
		dur = M.LIFE,
		x0 = fx.x,
		y0 = fx.y,
		dirX = v1 > 0 and fx.vx / v1 or -1,
		dirY = v1 > 0 and fx.vy / v1 or 0,
		path = {
			{
				t = 0,
				x = fx.x,
				y = fx.y
			}
		}
	})
end

function M.rune(bf, unit, a1)
	if not bf or not a1 or not a1.x then
		return nil
	end

	local v1 = (unit and unit.facing or -1) < 0 and -2 or 2

	return fn1(bf, {
		t = 0,
		kind = "arch_rune",
		owner = unit,
		p = a1,
		dur = M.LIFE,
		tx = a1.x,
		spawnY = a1.y,
		groundY = a1.groundY or a1.y,
		staffX = unit and unit.x and unit.x + -6.5 * v1,
		staffY = unit and unit.y and unit.y - 20,
		path = {}
	})
end

function M.trackShot(a1, fx)
	local v1 = fx.p

	if v1 and v1.alive ~= false and not fx.deadT then
		local path = fx.path

		path[#path + 1] = {
			x = v1.x,
			y = v1.y,
			t = fx.t
		}

		if #path > 90 then
			table.remove(path, 1)
		end
	elseif not fx.deadT then
		fx.deadT = fx.t
	end

	if fx.deadT and fx.t - fx.deadT > 0.6 or fx.t >= (fx.dur or M.LIFE) then
		fx.finished = true
	end
end

function M.trackRune(a1, a2)
	local v1 = a2.p

	if v1 and v1.alive ~= false and not a2.deadT then
		if v1.phase == "fall" then
			a2.fallT = a2.fallT or a2.t
			a2.path[#a2.path + 1] = {
				x = v1.x,
				y = v1.y,
				t = a2.t
			}

			if #a2.path > 90 then
				table.remove(a2.path, 1)
			end
		elseif v1.phase == "impact" and not a2.impactT then
			a2.impactT, a2.ix, a2.iy = a2.t, v1.x, v1.groundY or v1.y
		end
	elseif not a2.deadT then
		a2.deadT = a2.t
	end

	if a2.impactT and a2.t - a2.impactT > 1 or a2.deadT and a2.t - a2.deadT > 1 or a2.t >= 4 then
		a2.finished = true
	end
end

return M
