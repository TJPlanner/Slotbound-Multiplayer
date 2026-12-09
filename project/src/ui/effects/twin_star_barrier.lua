-- Submodule: src.ui.effects.twin_star_barrier

local M = {}
local s1 = 0.48

function M.emit(unit)
	if not unit or not unit._twinStarBarrierActive then
		return
	end

	local twinStarBarrierSparks = unit._twinStarBarrierSparks or {}

	unit._twinStarBarrierSparks = twinStarBarrierSparks
	unit._twinStarBarrierSparkSerial = (unit._twinStarBarrierSparkSerial or 0) + 1

	if #twinStarBarrierSparks >= 4 then
		table.remove(twinStarBarrierSparks, 1)
	end

	twinStarBarrierSparks[#twinStarBarrierSparks + 1] = {
		fresh = true,
		t = 0,
		seed = unit._twinStarBarrierSparkSerial,
		facing = (tonumber(unit.facing) or -1) < 0 and -1 or 1
	}
end

function M.update(unit, dt)
	local twinStarBarrierSparks = unit and unit._twinStarBarrierSparks

	if not twinStarBarrierSparks then
		return
	end

	if unit.dying or unit.alive == false then
		unit._twinStarBarrierSparks = nil

		return
	end

	for i = #twinStarBarrierSparks, 1, -1 do
		local twinStarBarrierSpark = twinStarBarrierSparks[i]

		if twinStarBarrierSpark.fresh then
			twinStarBarrierSpark.fresh = nil
		else
			twinStarBarrierSpark.t = twinStarBarrierSpark.t + math.max(0, tonumber(dt) or 0)
		end

		if twinStarBarrierSpark.t >= s1 then
			table.remove(twinStarBarrierSparks, i)
		end
	end

	if #twinStarBarrierSparks == 0 then
		unit._twinStarBarrierSparks = nil
	end
end

local function fn1(lg, a1, a2, a3, a4)
	a1, a2 = math.floor(a1 / a4 + 0.5) * a4, math.floor(a2 / a4 + 0.5) * a4

	lg.rectangle("fill", a1 - a3, a2, a3 * 2 + a4, a4)
	lg.rectangle("fill", a1, a2 - a3, a4, a3 * 2 + a4)
end

function M.drawAbove(bf)
	if not bf or not love or not love.graphics then
		return
	end

	local lg = love.graphics
	local allySize32 = tonumber(bf.ui and bf.ui.battle and bf.ui.battle.allySize32) or 32

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("add", "alphamultiply")

	for i, enemy in ipairs(bf.enemies or {}) do
		if enemy._twinStarBarrierSparks and enemy.alive and not enemy.dying and (not M.replaced or not M.replaced(enemy)) then
			local v1
			local v2
			local v3
			local v4

			if bf.entitySpriteBoundsWorld then
				v1, v2, v3, v4 = bf:entitySpriteBoundsWorld(enemy, allySize32, true)
			end

			local v5, v6

			v5, v6 = tonumber(v3) or allySize32, tonumber(v4) or allySize32

			local v7, v8

			v7, v8 = tonumber(v1) or (enemy.x or 0) - v5 * 0.5, tonumber(v2) or (enemy.y or 0) - v6 * 0.5

			local v9 = math.max(1, math.floor(allySize32 / 32 + 0.5))
			local v10 = enemy.skin == "Twin Star Lords 2"

			for j, twinStarBarrierSpark in ipairs(enemy._twinStarBarrierSparks) do
				local v11 = math.min(1, twinStarBarrierSpark.t / s1)
				local v12 = (1 - v11)^1.4
				local v13 = v7 + v5 * (0.5 + twinStarBarrierSpark.facing * 0.32)
				local v14 = v8 + v6 * 0.58

				for k = 1, 9 do
					local v15 = k / 9 * math.pi * 2 + twinStarBarrierSpark.seed * 0.73
					local v16 = v6 * (0.27 + v11 * (0.3 + k % 3 * 0.07))
					local cosA = math.cos(v15) * v16
					local sinA = math.sin(v15) * v16 * 0.85 - v6 * v11 * 0.16

					if v10 and k % 3 == 0 then
						lg.setColor(1, 0.79, 0.34, v12 * 0.7)
					elseif k % 2 == 0 then
						lg.setColor(0.68, 0.4, 1, v12 * 0.72)
					else
						lg.setColor(0.34, 0.87, 1, v12 * 0.78)
					end

					lg.setLineWidth(v9)

					if k % 2 == 0 then
						lg.line(v13 + cosA * 0.6, v14 + sinA * 0.6, v13 + cosA, v14 + sinA)
					end

					fn1(lg, v13 + cosA, v14 + sinA, v9 * (k % 3 == 0 and 2 or 1), v9)
					lg.setColor(0.88, 0.98, 1, v12 * 0.85)
					lg.rectangle("fill", math.floor((v13 + cosA) / v9 + 0.5) * v9, math.floor((v14 + sinA) / v9 + 0.5) * v9, v9, v9)
				end

				if v11 < 0.32 then
					lg.setColor(0.76, 0.94, 1, (1 - v11 / 0.32) * 0.65)
					fn1(lg, v13, v14, v9 * 2, v9)
				end
			end
		end
	end

	lg.pop()
end

return M
