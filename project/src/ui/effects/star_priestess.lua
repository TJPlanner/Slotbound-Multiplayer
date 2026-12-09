-- Submodule: src.ui.effects.star_priestess

local M = {}
local floor = math.floor
local max = math.max
local min = math.min
local sin = math.sin
local cos = math.cos
local pi = math.pi
local abs = math.abs
local sqrt = math.sqrt

local function fn1(a1)
	return {
		(tonumber(a1:sub(1, 2), 16) + 0.25) / 255,
		(tonumber(a1:sub(3, 4), 16) + 0.25) / 255,
		(tonumber(a1:sub(5, 6), 16) + 0.25) / 255
	}
end

local s1 = {
	gold = fn1("F7F757"),
	yellow = fn1("F0D50A"),
	amber = fn1("DFC76F"),
	orange = fn1("E09128"),
	white = {
		1,
		1,
		1
	},
	lilac = fn1("C68DF7"),
	purple = fn1("9343D9"),
	blue = fn1("7FAEF0"),
	deep = fn1("4275BD"),
	pale = fn1("B5D6DE"),
	cyan = fn1("27FFF8"),
	neon = {
		0.05,
		0.88,
		1
	},
	ndeep = {
		0.04,
		0.48,
		0.85
	},
	npurple = {
		0.65,
		0.22,
		0.98
	}
}

M.P = s1
M.STYLES = {
	"crescent_hammer",
	"meteor_hammer",
	"holy_brand",
	"judgment_beam",
	"plain"
}
M.STYLE = "meteor_hammer"

function M.hides(a1)
	return (a1 or M.STYLE) ~= "plain"
end

local function fn2(unit)
	return unit and unit._priestessLook or M.STYLE
end

M.lookOf = fn2

function M.isPriestess(unit)
	if not unit then
		return false
	end

	for i, item in ipairs({
		unit.skin,
		unit.kind
	}) do
		if item == "Star Priestess" or item == "별의 여사제" or item == "별의 여사제 (Star Priestess)" then
			return true
		end
	end

	return false
end

local s2 = 0.4
local s3 = 0.65
local s4 = 0.28

local function fn3(a1)
	a1 = max(0, min(1, a1))

	return a1 * a1 * (3 - 2 * a1)
end

local function fn4(a1)
	local sinA = sin(a1 * 12.9898 + 3.719) * 43758.5453

	return sinA - floor(sinA)
end

local function fn5(footY, a1)
	return floor((tonumber(footY) or 0) / a1 + 0.5) * a1
end

local function fn6(lg, a1, footY, footY2, footY3, a2, a3, a4)
	if a4 <= 0.01 then
		return
	end

	footY2, footY3 = max(a2, fn5(footY2, a2)), max(a2, fn5(footY3, a2))

	lg.setColor(a3[1], a3[2], a3[3], min(1, a4))
	lg.rectangle("fill", fn5(a1 - footY2 * 0.5, a2), fn5(footY - footY3 * 0.5, a2), footY2, footY3)
end

local function fn7(lg, footY, footY2, a1, a2, a3, a4)
	if a4 <= 0.01 or a1 < 1 then
		return
	end

	local v1 = (a1 * 2 + 1) * a2

	lg.setColor(a3[1], a3[2], a3[3], min(1, a4))
	lg.rectangle("fill", fn5(footY, a2) - a1 * a2, fn5(footY2, a2), v1, a2)
	lg.rectangle("fill", fn5(footY, a2), fn5(footY2, a2) - a1 * a2, a2, v1)
end

local function fn8(lg, footY, footY2, a1, a2, a3, a4)
	if a4 <= 0.01 then
		return
	end

	lg.setColor(a3[1], a3[2], a3[3], min(1, a4))

	for i = -a1, a1 do
		local v1 = a1 - abs(i)

		lg.rectangle("fill", fn5(footY, a2) - v1 * a2, fn5(footY2, a2) + i * a2, (v1 * 2 + 1) * a2, a2)
	end
end

local function fn9(lg, a1, footY, a2, a3, a4, a5, a6, a7)
	if a6 <= 0.01 then
		return
	end

	lg.setColor(a5[1], a5[2], a5[3], min(1, a6))

	local v1 = max(12, floor((a2 + a3) * 0.9))
	local seen = {}

	for i = 0, v1 - 1 do
		local v2 = i / v1 * 2 * pi
		local v3 = fn5(a1 + cos(v2) * a2, a4)
		local v4 = fn5(footY + sin(v2) * a3, a4)
		local v5 = v3 .. ":" .. v4

		if not seen[v5] then
			seen[v5] = true

			lg.rectangle("fill", v3, v4, a4, a4)
		end
	end

	if a7 and a7 > 0 then
		for j = -floor(a3 / a4), floor(a3 / a4) do
			local v6 = a2 * sqrt(max(0, 1 - (j * a4 / a3)^2)) * a7

			if a4 <= v6 then
				lg.rectangle("fill", fn5(a1 - v6, a4), fn5(footY, a4) + j * a4, fn5(2 * v6, a4), a4)
			end
		end
	end
end

local function fn10(lg, a1, a2, footY, a3, a4, a5, a6, a7, a8)
	if a8 <= 0.01 or a7 >= 1 then
		return
	end

	local v1 = a8 * (1 - a7 * a7)
	local v2 = a5 + a6 * min(1, a7 * 1.7)
	local v3 = a6 * min(0.68, 0.2 + a7 * 0.65)

	for i = 0, 12 do
		local v4 = i / 12
		local v5 = v2 - v4 * v3
		local v6 = a2 + cos(v5) * a3
		local footY2 = footY + sin(v5) * a4
		local v7 = 1 - v4

		if i ~= 0 or not (a7 < 0.55) then
			local v8 = v7 > 0.45 and 2 or 1
			local v9 = v7 > 0.65 and s1.neon or v7 > 0.3 and s1.ndeep or s1.npurple
			local v10 = v1 * (0.35 + v7 * 0.65)

			fn6(lg, v6, footY2, a1 * (v8 + 1), a1 * v8, a1, v9, v10)

			if v7 > 0.4 then
				fn6(lg, v6, footY2 - a1, a1 * v8, a1, a1, s1.white, v10 * 0.9)
			end
		else
			fn7(lg, v6, footY2, 2, a1, s1.white, v1)
			fn8(lg, v6, footY2, 1, a1, s1.gold, v1 * 0.95)
		end
	end
end

local s5 = {}

local function fn11(a1, a2, a3, distFn)
	if s5[a1] == nil then
		local ok, res = pcall(function()
			local imgData = love.image.newImageData(a2, a3)

			imgData:mapPixel(function(a4, a5)
				local v1 = (a4 + 0.5) / (a2 / 2) - 1
				local v2 = (a5 + 0.5) / (a3 / 2) - 1

				return 1, 1, 1, max(0, min(1, distFn(v1, v2)))
			end)

			local img = love.graphics.newImage(imgData)

			img:setFilter("linear", "linear")

			return img
		end)

		s5[a1] = ok and res or false
	end

	return s5[a1] or nil
end

local function fn12()
	return fn11("glow", 64, 64, function(a1, a2)
		return math.exp(-(a1 * a1 + a2 * a2) * 3.2) - 0.04
	end)
end

local function fn13()
	return fn11("beam", 32, 64, function(a1, a2)
		local v1 = (a2 + 1) / 2

		return math.exp(-a1 * a1 * 4.5) * v1 * v1 * (3 - 2 * v1)
	end)
end

local function fn14()
	return fn11("column", 32, 64, function(a1, a2)
		return math.exp(-a1 * a1 * 4)
	end)
end

local function fn15()
	return fn11("pillar", 32, 64, function(a1, a2)
		local v1 = (a2 + 1) / 2

		return math.exp(-a1 * a1 * 3.5) * fn3(v1 / 0.25)
	end)
end

local function fn16()
	return fn11("ring", 64, 64, function(a1, a2)
		return math.exp(-((math.sqrt(a1 * a1 + a2 * a2) - 0.8) / 0.1)^2)
	end)
end

local function fn17(lg, a1, footY, a2, a3, a4, a5, a6)
	local v1 = fn12()

	if not v1 or a5 <= 0.003 or a2 <= 0 or a3 <= 0 then
		return
	end

	lg.setBlendMode(a6 and "add" or "alpha", "alphamultiply")
	lg.setColor(a4[1], a4[2], a4[3], min(1, a5))
	lg.draw(v1, a1, footY, 0, a2 / 32, a3 / 32, 32, 32)
	lg.setBlendMode("alpha", "alphamultiply")
end

local function fn18(lg, a1, footY, a2, a3, a4, a5)
	local v1 = fn16()

	if not v1 or a5 <= 0.003 or a2 <= 0 then
		return
	end

	lg.setColor(a4[1], a4[2], a4[3], min(1, a5))
	lg.draw(v1, a1, footY, 0, a2 / 25.6, a3 / 25.6, 32, 32)
end

local function fn19(lg, a1, a2, a3, a4, a5, a6, a7)
	local v1 = fn13()

	if not v1 or a7 <= 0.003 or a4 <= 1 then
		return
	end

	lg.setColor(a6[1], a6[2], a6[3], min(1, a7))
	lg.draw(v1, a1, a2, a3 + pi / 2, a5 / 32, a4 / 64, 16, 64)
end

local function fn20(lg, a1, a2, a3, a4, a5, a6)
	local v1 = fn14()

	if not v1 or a6 <= 0.003 or a3 <= a2 then
		return
	end

	lg.setColor(a5[1], a5[2], a5[3], min(1, a6))
	lg.draw(v1, a1, a2, 0, a4 / 32, (a3 - a2) / 64, 16, 0)
end

local function fn21(lg, a1, footY, a2, a3, a4)
	fn17(lg, a1, footY, a2, a2 * 0.24, a3, a4)
	fn17(lg, a1, footY, a2 * 0.24, a2, a3, a4)
	fn17(lg, a1, footY, a2 * 0.35, a2 * 0.35, s1.white, a4 * 0.45, true)
end

local function fn22(proj)
	local phase = proj.phase or "appear"
	local v1 = tonumber(proj.x) or 0
	local startY = tonumber(proj.startY) or 0
	local groundY = tonumber(proj.groundY) or 0
	local v2 = {
		phase = phase,
		x = v1,
		y = tonumber(proj.y) or startY,
		skyY = startY,
		landY = groundY,
		footY = groundY + 8
	}

	if phase == "appear" then
		v2.t = tonumber(proj.phaseT) or 0
		v2.u = min(1, v2.t / s2)
		v2.fall = 0
	elseif phase == "fall" then
		v2.fall = max(0, min(1, (v2.y - startY) / max(1, groundY - startY)))
		v2.u = 1
	else
		v2.fall = 1
		v2.v = min(1, (tonumber(proj.vanishT) or 0) / s4)
	end

	v2.warn = phase == "appear" and 0.25 * v2.u or phase == "fall" and 0.25 + 0.75 * v2.fall or 1

	return v2
end

local function fn23(lg, proj, bf)
	local StarPriestessHammer = bf and bf.projectiles and bf.projectiles.StarPriestessHammer

	if not StarPriestessHammer or not StarPriestessHammer.image then
		return
	end

	local animFrames = proj.animFrames or StarPriestessHammer.frames or 7
	local v1 = ((proj.frame or 1) - 1) % animFrames + 1
	local quads = StarPriestessHammer.quads and StarPriestessHammer.quads[v1]

	if not quads then
		return
	end

	local bounds = StarPriestessHammer.bounds and StarPriestessHammer.bounds[v1]
	local v2 = bounds and bounds.x + bounds.w / 2 or (StarPriestessHammer.frameW or 32) / 2
	local v3 = bounds and bounds.y + bounds.h / 2 or (StarPriestessHammer.frameH or 32) / 2
	local scale = tonumber(proj.scale) or 2

	lg.setColor(1, 1, 1, 1)
	lg.draw(StarPriestessHammer.image, quads, floor((proj.x or 0) + 0.5), floor((proj.y or 0) + 0.5), proj.rot or 0, scale, scale, v2, v3)
end

function M.drawProjectile(proj, bf, a1)
	if not proj or not proj.starPriestessHammer then
		return false
	end

	local v1 = fn2(proj.owner)

	if not M.hides(v1) then
		return false
	end

	local v2 = fn22(proj)
	local lg = love.graphics
	local v3 = 2

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	local v4 = v2.x
	local footY = v2.y

	if v1 == "crescent_hammer" then
		if v2.phase == "appear" then
			local v5 = v2.u

			for i = 0, 3 do
				local v6 = i * pi / 2 + 0.5
				local v7 = 16 * (1 - v5) + 4

				fn6(lg, v4 + cos(v6) * v7, footY + sin(v6) * v7, 4, 2, v3, i % 2 == 0 and s1.neon or s1.gold, 1)
			end

			fn7(lg, v4, footY, max(1, floor(1 + 3 * v5 + 0.5)), v3, s1.white, 1)
			fn8(lg, v4, footY, max(1, floor(1 + v5 + 0.5)), v3, s1.gold, 1)
		elseif v2.phase == "fall" then
			for j = 1, 6 do
				local v8 = j <= 2 and s1.neon or j <= 4 and s1.ndeep or s1.npurple

				fn6(lg, v4 + sin(j * 1.9) * 3, footY - 8 - j * 7, 4, 4, v3, v8, 1 - j * 0.12)
			end

			fn6(lg, v4, footY - 20, 2, 30, v3, s1.white, 0.6)
			fn7(lg, v4, footY - 10, 1, v3, s1.gold, 0.9)
		end
	elseif v1 == "meteor_hammer" then
		if v2.phase == "appear" then
			fn17(lg, v4, footY, 14 + 12 * v2.u, 14 + 12 * v2.u, s1.amber, 0.6 * fn3(v2.t / 0.1))
			fn21(lg, v4, footY, 8 + 10 * v2.u, s1.gold, 0.95)
			fn18(lg, v4, footY, 6 + 14 * v2.u, 6 + 14 * v2.u, s1.gold, 0.6 * (1 - v2.u))
		elseif v2.phase == "fall" then
			fn19(lg, v4, footY - 6, -pi / 2, 50 + 30 * v2.fall, 18, s1.lilac, 0.4)
			fn19(lg, v4, footY - 6, -pi / 2, 40 + 20 * v2.fall, 9, s1.gold, 0.65)
			fn17(lg, v4, footY, 14, 14, s1.amber, 0.5)
		end
	elseif v1 == "holy_brand" then
		if v2.phase == "appear" then
			local v9 = 2 + min(3, floor(v2.t / 0.07)) * 2

			lg.setColor(s1.gold[1], s1.gold[2], s1.gold[3], 1)

			for k = 0, 7 do
				local v10 = k * pi / 4
				local v11 = k % 2 == 0 and v9 or floor(v9 * 0.6)

				for i2 = 2, v11 do
					lg.rectangle("fill", fn5(v4 + cos(v10) * i2 * v3, v3), fn5(footY + sin(v10) * i2 * v3, v3), v3, v3)
				end
			end
		elseif v2.phase == "fall" then
			lg.setColor(s1.gold[1], s1.gold[2], s1.gold[3], 1)

			for i3 = -1, 1 do
				local v12 = i3 == 0 and 6 or 4

				lg.rectangle("fill", fn5(v4 + i3 * 6, v3), fn5(footY - 14 - v12 * v3, v3), v3, v12 * v3)
			end
		end
	elseif v1 == "judgment_beam" and (v2.phase == "appear" or v2.phase == "fall") then
		local v13 = v2.phase == "appear" and fn3(v2.t / 0.12) or 1

		fn18(lg, v4, v2.skyY, 16, 6, s1.gold, 0.8 * v13)

		for i4 = 0, 3 do
			local v14 = v2.skyY * 0.01 + i4 * pi / 2

			fn7(lg, v4 + cos(v14) * 16, v2.skyY + sin(v14) * 6, 1, v3, s1.white, 0.9 * v13)
		end

		fn17(lg, v4, footY, 12, 12, s1.amber, 0.45 * v13)
	end

	fn23(lg, proj, bf)

	if v2.phase == "vanish" then
		local v15 = v2.v

		if v1 == "crescent_hammer" then
			fn7(lg, v4, v2.footY - 6, floor(4 + 4 * v15 + 0.5), v3, s1.white, 1 - v15)
			fn8(lg, v4, v2.footY - 6, 2, v3, s1.gold, 1 - v15)
		elseif v1 == "meteor_hammer" then
			fn17(lg, v4, v2.footY - 6, 18 + 10 * v15, 14 + 6 * v15, s1.amber, 0.55 * (1 - v15))
		elseif v1 == "judgment_beam" then
			fn21(lg, v4, v2.footY - 10, 16 * (1 - v15 * 0.4), s1.gold, 1 - v15)
		end
	end

	lg.pop()

	return true
end

function M.drawGround(bf)
	if not bf or not bf.projectiles then
		return
	end

	local lg = love.graphics
	local v1 = 2

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	for i, proj in ipairs(bf.projectiles) do
		if proj.starPriestessHammer and proj.alive ~= false then
			local v2 = fn2(proj.owner)

			if M.hides(v2) then
				local v3 = fn22(proj)
				local v4 = v3.x
				local footY = v3.footY
				local warn = v3.warn

				if v2 == "crescent_hammer" then
					if v3.phase ~= "vanish" then
						local v5 = 28 - 12 * warn

						for j = 0, 3 do
							local v6 = j % 2 == 0 and -1 or 1
							local v7 = j < 2 and -1 or 1
							local v8 = v4 + v6 * v5
							local v9 = footY + v7 * v5 * 0.4
							local v10 = warn > 0.8 and s1.white or s1.neon

							fn6(lg, v8 - v6 * 3, v9, 8, 2, v1, v10, 0.95)
							fn6(lg, v8, v9 - v7 * 3, 2, 8, v1, v10, 0.95)
							fn6(lg, v8 - v6 * 3, v9 + v7 * 2, 6, 2, v1, s1.ndeep, 0.7)
						end

						if warn > 0.5 then
							fn7(lg, v4, footY, 1, v1, s1.gold, (warn - 0.5) * 2)
						end
					else
						local v11 = v3.v

						fn10(lg, v1, v4, footY, 14 + 18 * v11, 5 + 4 * v11, pi * 0.9, -pi * 0.8, v11, 1)
						fn10(lg, v1, v4, footY, 14 + 18 * v11, 5 + 4 * v11, pi * 0.1, pi * 0.8, v11, 1)

						for k = 0, 5 do
							local v12 = k * pi / 3

							fn6(lg, v4 + cos(v12) * (8 + 26 * v11), footY + sin(v12) * (3 + 8 * v11), 4, 2, v1, k % 2 == 0 and s1.neon or s1.gold, 1 - v11)
						end
					end
				elseif v2 == "meteor_hammer" then
					if v3.phase ~= "vanish" then
						fn17(lg, v4, footY, 12 + 16 * warn, 5 + 6 * warn, s1.amber, 0.3 + 0.5 * warn)
						fn17(lg, v4, footY, 6 + 6 * warn, 2.5 + 2.5 * warn, s1.gold, 0.3 + 0.4 * warn)
						fn18(lg, v4, footY, 12 + 14 * (1 - warn), 4.5 + 5 * (1 - warn), s1.gold, 0.7 * warn)
					else
						local v13 = fn3(v3.v)

						fn17(lg, v4, footY, 22 + 12 * v13, 8 + 4 * v13, s1.amber, 0.55 * (1 - v13))
						fn18(lg, v4, footY, 12 + 28 * v13, 4.5 + 10 * v13, s1.gold, 0.8 * (1 - v13))

						for i2 = 1, 5 do
							fn17(lg, v4 + (fn4(i2) - 0.5) * 30, footY - 4 - 22 * v13 * (0.5 + fn4(i2 * 2)), 2.6, 2.6, i2 % 2 == 0 and s1.gold or s1.pale, 0.8 * (1 - v13))
						end
					end
				elseif v2 == "holy_brand" then
					if v3.phase ~= "vanish" then
						local v14 = v3.phase == "fall" and min(3, floor(v3.fall * 4)) / 3 or 0

						fn9(lg, v4, footY, 16, 6, v1, s1.gold, 0.95, v14 * 0.9)
						fn9(lg, v4, footY, 10, 4, v1, s1.white, 0.6 * v14)
					else
						local v15 = min(3, floor((tonumber(proj.vanishT) or 0) / 0.07))

						lg.setColor(s1.gold[1], s1.gold[2], s1.gold[3], 1)

						for i3 = 0, 7 do
							local v16 = i3 * pi / 4
							local v17 = 4 + v15 * 3
							local v18 = 7 + v15 * 5

							for i4 = v17, v18, 2 do
								lg.rectangle("fill", fn5(v4 + cos(v16) * i4 * 1.4, v1), fn5(footY + sin(v16) * i4 * 0.5, v1), v1, v1)
							end
						end

						lg.setColor(1, 1, 1, 1)

						for i5 = 0, 3 do
							local v19 = i5 * pi / 2 + 0.8
							local v20 = 8 + v15 * 6

							lg.rectangle("fill", fn5(v4 + cos(v19) * v20 * 1.3, v1), fn5(footY - 4 + sin(v19) * v20 * 0.5, v1), v1 * 2, v1 * 2)
						end
					end
				elseif v2 == "judgment_beam" then
					local v21 = v3.phase == "appear" and fn3(v3.u / 0.3) or v3.phase == "fall" and 1 or 1 - fn3(v3.v)

					fn18(lg, v4, footY, 18, 6.5, s1.gold, 0.8 * v21)
					fn18(lg, v4, footY, 12, 4.4, s1.lilac, 0.55 * v21)

					for i6 = 0, 5 do
						local v22 = (tonumber(proj.startY) or 0) * 0.03 + i6 * pi / 3 + warn * 1.2

						fn17(lg, v4 + cos(v22) * 15, footY + sin(v22) * 5.4, 2.2, 2.2, s1.white, 0.8 * v21)
					end

					if v3.phase == "vanish" then
						local v23 = v3.v

						fn18(lg, v4, footY, 14 + 28 * fn3(v23), 5 + 10 * fn3(v23), s1.amber, 0.8 * (1 - v23))
					end
				end
			end
		end
	end

	lg.pop()
end

function M.drawAbove(bf)
	if not bf or not bf.projectiles then
		return
	end

	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	for i, proj in ipairs(bf.projectiles) do
		if proj.starPriestessHammer and proj.alive ~= false and fn2(proj.owner) == "judgment_beam" then
			local v1 = fn22(proj)

			if v1.phase == "vanish" then
				local v2 = v1.v
				local v3 = fn15()

				if v3 then
					lg.setColor(s1.amber[1], s1.amber[2], s1.amber[3], 0.5 * (1 - v2))
					lg.draw(v3, v1.x, v1.footY, 0, (20 + 16 * v2) / 32, (70 + 30 * v2) / 64, 16, 64)
					lg.setColor(1, 1, 1, 0.3 * (1 - v2))
					lg.draw(v3, v1.x, v1.footY, 0, 0.25, (60 + 20 * v2) / 64, 16, 64)
				end
			else
				local v4 = v1.phase == "appear" and fn3(v1.u) or 1

				fn20(lg, v1.x, v1.skyY, v1.footY, 8 + 6 * v1.warn, s1.amber, (0.18 + 0.2 * v1.warn) * v4)
				fn20(lg, v1.x, v1.skyY, v1.footY, 3, s1.white, (0.12 + 0.15 * v1.warn) * v4)
			end
		end
	end

	lg.pop()
end

local function fn24(a1, a2, a3, a4, a5, a6, a7)
	local qx, qy, qw, qh = a1:getViewport()

	return a2 + (qw * 0.5 - (a6 or 0)) * (a4 or 1), a3 + (qh * 0.5 - (a7 or 0)) * (a5 or 1)
end

function M.drawBehind(unit, a1, a2, a3, a4, a5, a6, a7, a8)
	if not M.isPriestess(unit) or unit.dying or not a2 then
		return
	end

	local v1 = fn2(unit)

	if not M.hides(v1) then
		return
	end

	local hammerRainCast = unit._hammerRainCast

	if not hammerRainCast then
		return
	end

	local v2 = tonumber(hammerRainCast.t) or 0
	local v3, footY = fn24(a2, a3, a4, a5, a6, a7, a8)
	local lg = love.graphics

	lg.push("all")
	lg.setShader()

	if v1 == "meteor_hammer" or v1 == "judgment_beam" then
		local v4 = fn3(v2 / 0.3) * (1 - fn3((v2 - 2.8) / 0.4))

		fn17(lg, v3, footY, 24, 28, v1 == "meteor_hammer" and s1.amber or s1.lilac, 0.25 * v4)
	end

	lg.pop()
end

function M.drawFront(unit, a1, a2, a3, a4, a5, a6, a7, a8)
	if not M.isPriestess(unit) or unit.dying or not a2 then
		return
	end

	local v1 = fn2(unit)

	if not M.hides(v1) then
		return
	end

	local hammerRainCast = unit._hammerRainCast

	if not hammerRainCast then
		return
	end

	local v2 = tonumber(hammerRainCast.t) or 0
	local v3, v4 = fn24(a2, a3, a4, a5, a6, a7, a8)
	local v5 = abs(a6 or 2)
	local v6 = (a5 or 1) < 0 and -1 or 1
	local v7 = max(1, floor(v5 + 0.5))
	local footY = v3 + v6 * -5 * v5
	local footY2 = v4 + -1 * v5
	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	local v8 = min(1, v2 / 0.4)
	local v9 = 1 - fn3((v2 - 2.8) / 0.4)

	if v1 == "crescent_hammer" then
		if v2 < 0.4 then
			for i = 0, 3 do
				local v10 = i * pi / 2 + 0.6
				local v11 = 20 * (1 - v8) + 2

				fn7(lg, footY + cos(v10) * v11, footY2 + sin(v10) * v11, 1, v7, s1.gold, fn3(v2 / 0.1))
			end
		elseif v2 < 0.64 then
			fn10(lg, v7, footY, footY2 - 10, 10, 18, pi * 0.5, -pi * 0.9 * v6, (v2 - 0.4) / 0.24, 1)
		end

		fn8(lg, footY, footY2, max(1, floor(1 + 2 * v8 + 0.5)), v7, s1.gold, 0.9 * v9)
	elseif v1 == "meteor_hammer" then
		fn20(lg, footY, footY2 - 40 * v8, footY2 + 2, 10, s1.amber, 0.45 * v8 * v9)
		fn21(lg, footY, footY2, 5 + 6 * v8, s1.gold, 0.8 * v9)

		for j = 1, 4 do
			local v12 = (v2 * 0.9 + j / 4) % 1

			fn17(lg, footY + sin(j * 2 + v2 * 3) * 6, footY2 - v12 * 40, 2.4, 2.4, s1.gold, 0.7 * v9 * sin(pi * v12))
		end
	elseif v1 == "holy_brand" then
		local v13 = min(3, floor(v2 / 0.1))

		lg.setColor(s1.gold[1], s1.gold[2], s1.gold[3], v9)

		for k = 1, 3 + v13 * 2 do
			lg.rectangle("fill", fn5(footY, v7), fn5(footY2, v7) - k * 3 * v7, v7, v7 * 2)
		end

		lg.setColor(1, 1, 1, v9)
		lg.rectangle("fill", fn5(footY, v7), fn5(footY2, v7) - (3 + (3 + v13 * 2) * 3) * v7, v7, v7)

		if v2 >= 0.3 and v2 < 0.6 then
			for i2 = 0, 7 do
				local v14 = i2 * pi / 4

				for i3 = 2, i2 % 2 == 0 and 7 or 4 do
					lg.rectangle("fill", fn5(footY + cos(v14) * i3 * v7, v7), fn5(footY2 - 10 + sin(v14) * i3 * v7, v7), v7, v7)
				end
			end
		end
	elseif v1 == "judgment_beam" then
		local v15 = max(1, tonumber(unit.hammerRainCount) or 8)
		local nextHammer = tonumber(hammerRainCast.nextHammer) or 1
		local v16 = fn3(v2 / 0.25)

		for i4 = 1, v15 do
			local v17 = i4 * (tonumber(unit.hammerRainInterval) or 0.375)
			local v18 = v2 * 1.6 + i4 * 2 * pi / v15
			local v19 = v3 + cos(v18) * 22
			local footY3 = v4 - 6 + sin(v18) * 7

			if not (nextHammer <= i4) then
				local v20 = v2 - v17

				if v20 < 0.3 then
					fn21(lg, v19, footY3 - 60 * fn3(v20 / 0.3), 5, s1.white, 0.9 * (1 - v20 / 0.3))
				end
			else
				fn21(lg, v19, footY3, 5, s1.gold, 0.9 * v16)
			end
		end
	end

	lg.pop()
end

return M
