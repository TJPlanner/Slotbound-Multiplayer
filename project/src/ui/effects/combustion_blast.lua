-- Submodule: src.ui.effects.combustion_blast

local M = {}

local function fn1(a1, a2, a3, px, a4, a5, a6, a7)
	if a3 <= 0 or a7 <= 0 then
		return
	end

	love.graphics.setColor(a4, a5, a6, a7)

	local v1 = a3 * a3

	for i = -a3, a3 do
		local v2 = math.floor(math.sqrt(math.max(0, v1 - i * i)))
		local v3 = (v2 * 2 + 1) * px

		love.graphics.rectangle("fill", a1 - v2 * px, a2 + i * px, v3, px)
	end
end

local function fn2(a1, a2, maxR, px, a3, a4, a5, a6, a7)
	if maxR <= 0 or a6 <= 0 then
		return
	end

	love.graphics.setColor(a3, a4, a5, a6)

	local v1 = maxR * maxR

	for i = -maxR, maxR do
		local v2 = math.floor(math.sqrt(math.max(0, v1 - i * i)))
		local v3 = math.floor((a2 + i * px) / px)

		for j = -v2, v2 do
			local v4 = math.floor((a1 + j * px) / px)
			local v5 = true

			if a7 == 1 then
				v5 = (v4 + v3) % 2 == 0
			elseif a7 == 2 then
				v5 = v4 % 2 == 0 and v3 % 2 == 0
			end

			if v5 then
				love.graphics.rectangle("fill", a1 + j * px, a2 + i * px, px, px)
			end
		end
	end
end

function M.launchFlash(bf, a1)
	bf.vfx = bf.vfx or {}
	bf.vfx[#bf.vfx + 1] = {
		kind = "combustion_launch",
		dur = 0.14,
		t = 0,
		x = a1.startX,
		y = a1.startY,
		angle = a1.rot or 0,
		scale = a1.scale or 1
	}
end

function M.drawLaunch(fx)
	local v1 = math.max(0, math.min(1, (fx.t or 0) / (fx.dur or 0.14)))

	if v1 >= 1 then
		return
	end

	local v2 = 1 - (1 - v1)^3
	local v3 = (1 - v1)^1.4
	local v4 = 5 + 12 * v2
	local v5 = 2 + 3 * math.sin(v1 * math.pi)

	love.graphics.push("all")
	love.graphics.translate(fx.x or 0, fx.y or 0)
	love.graphics.rotate(fx.angle or 0)
	love.graphics.scale(fx.scale or 1)
	love.graphics.setBlendMode("alpha", "alphamultiply")
	love.graphics.setColor(1, 0.24, 0.025, v3 * 0.85)
	love.graphics.polygon("fill", 0, 0, 4, -v5, v4 * 0.72, -v5 * 0.9, v4 * 0.48, -1, v4, 0, v4 * 0.55, 1, v4 * 0.75, v5, 4, v5)
	love.graphics.setColor(1, 0.7, 0.08, v3)
	love.graphics.polygon("fill", 0, 0, 4, -v5 * 0.55, v4 * 0.8, 0, 4, v5 * 0.55)
	love.graphics.setBlendMode("add")
	love.graphics.setColor(1, 0.94, 0.6, v3)
	love.graphics.polygon("fill", -1, 0, 2, -1.5, 6 + v2 * 3, 0, 2, 1.5)
	love.graphics.pop()
end

function M.burst(bf, unit)
	bf.vfx = bf.vfx or {}

	local v1 = unit.colX and unit.colX + (unit.colW or 0) * 0.5 or unit.x or 0
	local v2 = unit.colY and unit.colY + (unit.colH or 0) * 0.5 or unit.y or 0
	local v3 = 2
	local v4 = math.floor(v1 / v3 + 0.5) * v3
	local v5 = math.floor(v2 / v3 + 0.5) * v3
	local colH = math.max(10, math.min(20, math.max(unit.colW or 24, unit.colH or 24) * 0.45))
	local v6 = {}
	local v7 = 16

	for i = 1, v7 do
		local roll = (i - 1) * (math.pi * 2 / v7) + (math.random() - 0.5) * 0.4
		local roll2 = math.random(35, 95)

		v6[i] = {
			vx = math.cos(roll) * roll2,
			vy = math.sin(roll) * roll2 - math.random(10, 24),
			gravity = math.random(45, 80),
			life = math.random(40, 70) * 0.01,
			size = i % 3 == 0 and 2 or 1
		}
	end

	local v8 = {
		{
			ox = -4,
			vy = -12,
			vx = -8,
			maxR = 4,
			oy = -2
		},
		{
			ox = 4,
			vy = -14,
			vx = 8,
			maxR = 4,
			oy = -3
		},
		{
			ox = -2,
			vy = -16,
			vx = -4,
			maxR = 5,
			oy = -5
		},
		{
			ox = 2,
			vy = -15,
			vx = 5,
			maxR = 5,
			oy = -5
		},
		{
			ox = 0,
			vy = -10,
			vx = 0,
			maxR = 5,
			oy = -1
		}
	}

	bf.vfx[#bf.vfx + 1] = {
		kind = "combustion_burst",
		dur = 0.75,
		t = 0,
		x = v4,
		y = v5,
		size = colH,
		px = v3,
		sparks = v6,
		smokePuffs = v8
	}

	if unit and not unit.dying and unit.alive ~= false then
		local hitShake = unit.hitShake

		if not hitShake or not ((hitShake.amp or 0) > 4) then
			unit.hitShake = {
				amp = 4,
				dur = 0.2,
				t = 0
			}
		end
	end
end

function M.draw(fx)
	local dur = fx.dur or 0.75
	local elapsed = fx.t or 0

	if math.max(0, math.min(1, elapsed / dur)) >= 1 then
		return
	end

	local px = fx.px or 2
	local v1 = math.floor((fx.x or 0) / px) * px
	local v2 = math.floor((fx.y or 0) / px) * px
	local size = math.max(6, math.min(9, math.floor((fx.size or 14) / px * 0.85 + 0.5)))

	love.graphics.push("all")
	love.graphics.setBlendMode("alpha", "alphamultiply")

	if elapsed < 0.1 then
		local v3 = elapsed / 0.1
		local v4 = 1 - v3
		local v5 = math.floor((size * 1.2 + 3) * (1 - v3 * 0.35))
		local v6 = px

		love.graphics.setColor(1, 0.98, 0.85, v4 * 0.95)
		love.graphics.rectangle("fill", v1 - v5 * px, v2 - math.floor(v6 * 0.5), (v5 * 2 + 1) * px, v6)
		love.graphics.rectangle("fill", v1 - math.floor(v6 * 0.5), v2 - v5 * px, v6, (v5 * 2 + 1) * px)

		local v7 = math.floor(v5 * 0.5)

		love.graphics.setColor(1, 0.85, 0.2, v4 * 0.9)
		love.graphics.rectangle("fill", v1 + v7 * px, v2 + v7 * px, px, px)
		love.graphics.rectangle("fill", v1 - v7 * px, v2 + v7 * px, px, px)
		love.graphics.rectangle("fill", v1 + v7 * px, v2 - v7 * px, px, px)
		love.graphics.rectangle("fill", v1 - v7 * px, v2 - v7 * px, px, px)

		local v8 = math.floor(size * 0.35 + v3 * size * 1.1 + 0.5)

		if v8 >= 2 then
			love.graphics.setColor(1, 0.92, 0.35, v4 * 0.8)
			love.graphics.rectangle("fill", v1 - v8 * px, v2, px, px)
			love.graphics.rectangle("fill", v1 + v8 * px, v2, px, px)
			love.graphics.rectangle("fill", v1, v2 - v8 * px, px, px)
			love.graphics.rectangle("fill", v1, v2 + v8 * px, px, px)

			local v9 = math.floor(v8 * 0.707 + 0.5)

			love.graphics.rectangle("fill", v1 - v9 * px, v2 - v9 * px, px, px)
			love.graphics.rectangle("fill", v1 + v9 * px, v2 - v9 * px, px, px)
			love.graphics.rectangle("fill", v1 - v9 * px, v2 + v9 * px, px, px)
			love.graphics.rectangle("fill", v1 + v9 * px, v2 + v9 * px, px, px)
		end
	end

	if elapsed >= 0.02 and elapsed <= 0.48 then
		local v10 = 0.46
		local v11 = math.max(0, math.min(1, (elapsed - 0.02) / v10))
		local v12 = math.floor(v11 * 8)
		local v13 = v12 / 8
		local v14

		if v12 <= 2 then
			v14 = size * (0.5 + v13 * 1.2)
		elseif v12 <= 5 then
			v14 = size * 1.05
		else
			v14 = size * (1.05 - (v13 - 0.62) * 0.5)
		end

		local v15 = v12 >= 5 and 1 - (v11 - 0.625) / 0.375 or 1
		local v16 = {
			{
				ox = 0,
				scale = 1,
				oy = 0
			},
			{
				ox = -2.5,
				scale = 0.75,
				oy = -2
			},
			{
				ox = 2.5,
				scale = 0.78,
				oy = -1.5
			},
			{
				ox = -2,
				scale = 0.7,
				oy = 2
			},
			{
				ox = 2.5,
				scale = 0.72,
				oy = 2
			},
			{
				ox = 0,
				scale = 0.8,
				oy = -3.5
			}
		}

		for i, item in ipairs(v16) do
			local v17 = v1 + math.floor(item.ox + 0.5) * px
			local v18 = v2 + math.floor(item.oy + 0.5) * px
			local scale = math.max(2, math.floor(v14 * item.scale + 0.5))

			fn1(v17, v18, scale, px, 0.88, 0.16, 0.06, v15 * 0.9)

			if scale >= 3 then
				fn1(v17, v18, scale - 1, px, 1, 0.52, 0.05, v15)
			end

			if scale >= 4 and v12 <= 5 then
				fn1(v17, v18, scale - 2, px, 1, 0.85, 0.15, v15)
			end

			if scale >= 5 and v12 <= 3 then
				fn1(v17, v18, scale - 3, px, 1, 0.98, 0.82, v15)
			end
		end

		if v12 >= 4 and v14 >= 5 then
			local v19 = math.floor(v14 * 0.38)

			if v19 >= 2 then
				fn1(v1, v2, v19, px, 0.32, 0.1, 0.12, v15 * 0.85)
			end
		end
	end

	if elapsed >= 0.24 and fx.smokePuffs then
		local v20 = math.max(0, math.min(1, (elapsed - 0.24) / (dur - 0.24)))
		local v21 = 1 - v20
		local v22 = 0

		if v20 > 0.55 then
			v22 = 2
		elseif v20 > 0.3 then
			v22 = 1
		end

		for j, smokePuff in ipairs(fx.smokePuffs) do
			local v23 = smokePuff.ox + smokePuff.vx * v20 * 0.35
			local v24 = smokePuff.oy + smokePuff.vy * v20 * 0.45
			local v25 = v1 + math.floor(v23 + 0.5) * px
			local v26 = v2 + math.floor(v24 + 0.5) * px
			local maxR = math.floor(smokePuff.maxR * (0.35 + v20 * 0.65) + 0.5)

			if v22 > 0 then
				fn2(v25, v26, maxR, px, 0.28, 0.22, 0.26, v21 * 0.7, v22)
			else
				fn1(v25, v26, maxR, px, 0.28, 0.22, 0.26, v21 * 0.7)

				if maxR >= 3 then
					fn1(v25, v26, maxR - 1, px, 0.42, 0.35, 0.4, v21 * 0.6)
				end
			end
		end
	end

	if fx.sparks then
		for k, spark in ipairs(fx.sparks) do
			if elapsed <= spark.life then
				local v27 = elapsed / spark.life
				local v28 = v1 + math.floor(spark.vx * elapsed / px) * px
				local v29 = v2 + math.floor((spark.vy * elapsed + 0.5 * spark.gravity * elapsed * elapsed) / px) * px
				local v30 = spark.size * px
				local v31 = 1 - v27 * 0.35

				if v27 < 0.25 then
					love.graphics.setColor(1, 0.98, 0.85, v31)
				elseif v27 < 0.55 then
					love.graphics.setColor(1, 0.75, 0.12, v31)
				elseif v27 < 0.8 then
					love.graphics.setColor(0.95, 0.32, 0.06, v31)
				else
					love.graphics.setColor(0.65, 0.18, 0.12, 1 - (v27 - 0.8) / 0.2)

					v30 = px
				end

				love.graphics.rectangle("fill", v28, v29, v30, v30)

				if v27 < 0.6 and spark.size > 1 then
					local v32 = v1 + math.floor(spark.vx * math.max(0, elapsed - 0.025) / px) * px
					local v33 = v2 + math.floor(spark.vy * math.max(0, elapsed - 0.025) / px) * px

					love.graphics.setColor(1, 0.55, 0.08, v31 * 0.4)
					love.graphics.rectangle("fill", v32, v33, px, px)
				end
			end
		end
	end

	love.graphics.pop()
end

return M
