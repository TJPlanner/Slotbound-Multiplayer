-- Submodule: src.ui.effects.skyward_strike

local M = {
	STYLE = "cloud",
	STYLES = {
		gust = true,
		ripple = true,
		cloud = true,
		crater = true,
		natural = true,
		pillar = true,
		dust = true,
		feather = true,
		soft = true
	},
	ORDER = {
		"cloud",
		"dust",
		"ripple",
		"soft",
		"natural",
		"gust",
		"pillar",
		"crater",
		"feather"
	}
}
local floor = math.floor
local sin = math.sin
local cos = math.cos
local pi = math.pi
local max = math.max
local min = math.min

local function fn1(a1)
	return a1 < 0 and 0 or a1 > 1 and 1 or a1
end

local function fn2(a1)
	a1 = fn1(a1)

	return a1 * a1 * (3 - 2 * a1)
end

local function fn3(a1)
	return floor(a1 / 2 + 0.5) * 2
end

local function fn4(a1)
	local sinA = sin(a1 * 12.9898) * 43758.5453

	return sinA - floor(sinA)
end

local function fn5(a1, a2)
	love.graphics.setColor(a1[1], a1[2], a1[3], fn1(a2))
end

local function fn6(a1, a2, a3, a4, a5)
	if a5 > 0.003 then
		fn5(a4, a5)
		love.graphics.rectangle("fill", fn3(a1), fn3(a2), a3, a3)
	end
end

local s1 = {
	0.52,
	0.7,
	0.9
}
local s2 = {
	0.9,
	0.97,
	1
}
local s3 = {
	0.34,
	0.48,
	0.7
}
local s4 = {
	0.74,
	0.66,
	0.55
}
local s5 = {
	0.52,
	0.45,
	0.4
}
local s6 = {
	0.55,
	0.8,
	1
}
local s7 = {
	1,
	0.82,
	0.4
}
local s8 = {
	1,
	0.97,
	0.82
}
local s9 = {
	0.58,
	0.44,
	0.32
}
local s10 = {
	0.4,
	0.3,
	0.23
}
local s11 = {
	0.24,
	0.18,
	0.15
}
local s12 = {
	0.95,
	0.52,
	0.25
}
local s13 = {
	0.96,
	0.93,
	0.84
}
local s14 = {
	0.58,
	0.7,
	0.86
}
local s15

local function fn7(a1, a2, a3, a4, a5, a6)
	if a6 <= 0.003 then
		return
	end

	if not s15 then
		local imgData = love.image.newImageData(32, 32)

		imgData:mapPixel(function(a7, a8)
			local v1 = (a7 + 0.5 - 16) / 16
			local v2 = (a8 + 0.5 - 16) / 16
			local distSq = v1 * v1 + v2 * v2

			return 1, 1, 1, distSq < 1 and (1 - distSq) * (1 - distSq) or 0
		end)

		s15 = love.graphics.newImage(imgData)

		s15:setFilter("linear", "linear")
	end

	fn5(a5, a6)
	love.graphics.draw(s15, a1 - a3, a2 - a4, 0, a3 / 16, a4 / 16)
end

local function fn8(fx)
	local st = fx.st

	if not st.landed and not st.cancelled then
		fx.air = tonumber(st.t) or 0
		fx.dur = max(tonumber(fx.dur) or 0, (tonumber(fx.t) or 0) + 1.05)
	end

	if st.landed and not fx.landT then
		fx.landT = fx.t
	end

	if st.cancelled and not fx.cutT then
		fx.cutT = fx.t
	end

	local drawScale = tonumber(st.drawScale) or 1
	local v1 = max(0.05, tonumber(st.dur) or 0.8)
	local skywardStrikeArc = require("src.game.combat").skyward_strike.HEIGHT * drawScale * require("src.game.combat").skyward_strike.arc((fx.air or 0) / v1)

	if st.landed or st.cancelled then
		skywardStrikeArc = 0
	end

	return {
		x = fx.x,
		y = fx.y,
		gy = fx.y + 13 * drawScale,
		body = fx.y - skywardStrikeArc,
		scale = drawScale,
		dur = v1,
		air = fx.air or 0,
		land = fx.landT and fx.t - fx.landT or nil,
		fade = fx.cutT and 1 - fn2((fx.t - fx.cutT) / 0.25) or 1
	}
end

local function fn9(a1, a2, skywardStrikeRADIUS, a3, a4, a5)
	a5 = a5 or 18

	for i = 0, a5 - 1 do
		local v1 = i / a5 * pi * 2

		fn6(a1 + cos(v1) * skywardStrikeRADIUS, a2 + sin(v1) * skywardStrikeRADIUS * 0.42, 2, a3, a4)
	end
end

local function fn10(a1, fx, a2)
	local skywardStrikeRADIUS = require("src.game.combat").skyward_strike.RADIUS

	if a2 and not fx.land then
		local v1 = fn1(fx.air / (fx.dur * 0.35))
		local v2 = (1 - fn2((fx.air - fx.dur * 0.25) / (fx.dur * 0.35))) * fx.fade

		for i = 0, 2 do
			for j = 0, 9 do
				local v3 = j / 9

				if v3 <= v1 then
					local v4 = fx.gy + (fx.body - fx.gy) * v3
					local v5 = v3 * pi * 2.2 + i * pi * 2 / 3 + fx.air * 6
					local v6 = fx.x + cos(v5) * (12 - 4 * v3) * fx.scale

					fn6(v6, v4 + 2, v3 < 0.5 and 4 or 2, s3, v2 * 0.8)
					fn6(v6, v4, v3 < 0.5 and 4 or 2, v3 > 0.6 and s2 or s1, v2)
				end
			end
		end

		local v7 = fn2((fx.air - fx.dur * 0.2) / 0.12) * (1 - fn2((fx.air - fx.dur * 0.82) / (fx.dur * 0.18))) * fx.fade

		for k = 0, 11 do
			local v8 = k / 12 * pi * 2 + fx.air * 3
			local sinA = sin(v8) > 0

			fn6(fx.x + cos(v8) * 11 * fx.scale, fx.body + 12 * fx.scale + sin(v8) * 4, sinA and 4 or 2, sinA and s1 or s3, (sinA and 0.9 or 0.6) * v7)
		end
	end

	if fx.land and not a2 then
		local land = fx.land

		for i2 = 0, 7 do
			local v9 = i2 / 8 * pi * 2 + 0.3
			local v10 = skywardStrikeRADIUS * fn2(land / 0.35) * (0.55 + 0.35 * fn4(i2 + a1.seed))
			local v11 = 1 - fn2((land - 0.15) / 0.45)
			local v12 = i2 % 3 == 0 and 8 or 6

			fn6(fx.x + cos(v9) * v10, fx.gy + sin(v9) * v10 * 0.42 - 6 * fn2(land / 0.3), v12, i2 % 2 == 0 and s4 or s5, v11)
		end

		fn9(fx.x, fx.gy, skywardStrikeRADIUS * (0.3 + 0.7 * fn2(land / 0.3)), s5, 0.8 * (1 - fn2((land - 0.1) / 0.35)), 24)
	end
end

local function fn11(a1, fx, a2)
	local skywardStrikeRADIUS = require("src.game.combat").skyward_strike.RADIUS

	if not fx.land then
		if not not a2 then
			local v1 = fn2(fx.air / 0.08) * (1 - fn2((fx.air - 0.1) / 0.3)) * fx.fade
			local v2 = fx.body - 6 * fx.scale
			local gy = fx.gy

			for i = 0, 7 do
				local v3 = gy + (v2 - gy) * (i / 7)

				fn7(fx.x, v3, 10 * fx.scale, 8 * fx.scale, s6, 0.5 * v1)
				fn7(fx.x, v3, 4 * fx.scale, 6 * fx.scale, s8, 0.35 * v1)
			end

			fn7(fx.x, fx.body, 14 * fx.scale, 14 * fx.scale, s6, 0.42 * fn2(fx.air / 0.1) * (1 - fn2((fx.air - fx.dur * 0.8) / (fx.dur * 0.2))) * fx.fade)
		else
			local v4 = fn2(fx.air / 0.1) * (1 - fn2((fx.air - fx.dur * 0.85) / (fx.dur * 0.15))) * fx.fade

			fn7(fx.x, fx.gy, 16 * fx.scale, 6 * fx.scale, s7, 0.35 * v4)
		end
	elseif not a2 then
		local land = fx.land
		local v5 = fn2(land / 0.08) * (1 - fn2((land - 0.08) / 0.35))

		fn7(fx.x, fx.gy, 14 * fx.scale, 6 * fx.scale, s8, 0.45 * v5)

		local v6 = skywardStrikeRADIUS * fn2(land / 0.35)
		local v7 = 0.55 * (1 - fn2((land - 0.12) / 0.4))

		for j = 0, 23 do
			local v8 = j / 24 * pi * 2

			fn7(fx.x + cos(v8) * v6, fx.gy + sin(v8) * v6 * 0.42, 7, 4, s7, v7 * 1.3)
		end
	end
end

local function fn12(a1, fx, a2)
	local skywardStrikeRADIUS = require("src.game.combat").skyward_strike.RADIUS
	local land = fx.land

	if not not a2 then
		for i = 1, 8 do
			local v1 = -pi * (0.15 + 0.7 * fn4(i * 1.7 + a1.seed))
			local v2 = 60 + 50 * fn4(i * 2.3 + a1.seed)
			local v3 = fx.x + cos(v1) * v2 * land
			local v4 = fx.gy + sin(v1) * v2 * land + 260 * land * land

			fn6(v3, v4, i % 3 == 0 and 6 or 4, i % 2 == 0 and s9 or s10, 1 - fn2((land - 0.35) / 0.3))
		end
	else
		local v5 = 1 - fn2((land - 0.35) / 0.45)

		for j = 0, 6 do
			local v6 = j / 7 * pi * 2 + fn4(j + a1.seed) * 0.5
			local v7 = (16 + 16 * fn4(j * 3 + a1.seed)) * fn2(land / 0.12)

			for k = 0, v7, 2 do
				local v8 = floor(k / 6) % 2 == 0 and 1 or -1

				fn6(fx.x + cos(v6) * k + v8, fx.gy + sin(v6) * k * 0.45, 2, s11, 0.9 * v5)
			end
		end

		fn9(fx.x, fx.gy, skywardStrikeRADIUS * fn2(land / 0.3), s9, 0.5 * (1 - fn2((land - 0.1) / 0.3)), 24)
	end
end

local function fn13(a1, fx, a2)
	local skywardStrikeRADIUS = require("src.game.combat").skyward_strike.RADIUS

	if not a2 and not fx.land then
		local air = fx.air

		for i = 0, 5 do
			local v1 = pi + i / 5 * pi
			local v2 = 10 + 12 * fn2(air / 0.3)

			fn6(fx.x + cos(v1) * v2, fx.gy + sin(v1) * v2 * 0.35 - 3 * fn2(air / 0.3), 4, s4, 1 - fn2((air - 0.1) / 0.3))
		end

		local v3 = fn2((fx.air - 0.1) / 0.2) * (1 - fn2((fx.air - fx.dur) / 0.1)) * fx.fade

		fn9(fx.x, fx.gy, skywardStrikeRADIUS, s12, 0.55 * v3, 26)
		fn9(fx.x, fx.gy, skywardStrikeRADIUS * 0.45, s12, 0.35 * v3, 16)
	elseif fx.land then
		fn12(a1, fx, a2)
	end
end

local function fn14(a1, fx, a2)
	if fx.land then
		fn12(a1, fx, a2)
	end
end

local function fn15(a1, a2, a3)
	if not a3 or not a2.land then
		return
	end

	local BossSkill = require("src.game.bossSkill")

	if a1.dust == nil then
		a1.dust = false

		local gBattlefield = rawget(_G, "battlefield")
		local unit = a1.unit or {
			side = "enemy",
			x = a2.x,
			y = a1.y
		}
		local v1 = 32 * a2.scale
		local v2 = {
			ui = {
				battle = {
					allySize32 = v1,
					enemySize32 = v1
				}
			},
			vfx = {},
			getUnitAssetForEnemy = function(a4, a5)
				return gBattlefield and gBattlefield.getUnitAssetForEnemy and gBattlefield:getUnitAssetForEnemy(a5) or nil
			end,
			entityGroundPoint = function()
				return a2.x, a2.gy
			end
		}

		if pcall(BossSkill.spawnLandingDust, v2, unit, a2.x) then
			a1.dust = v2.vfx[#v2.vfx] or false
		end
	end

	local dust = a1.dust

	if not dust or a2.land >= (tonumber(dust.dur) or 0.65) then
		return
	end

	dust.t = a2.land

	love.graphics.push("all")
	pcall(BossSkill.drawDepthVfx, dust, 32 * a2.scale)
	love.graphics.pop()
end

local s16 = 0.07
local s17 = {
	{
		"fill",
		{
			{
				3,
				-1,
				1.3
			}
		}
	},
	{
		"fill",
		{
			{
				4.5,
				-1.5,
				1.8
			},
			{
				2,
				-1,
				1.1
			},
			{
				6,
				-1,
				1.1
			}
		}
	},
	{
		"fill",
		{
			{
				6,
				-2,
				2.2
			},
			{
				3.5,
				-1.2,
				1.4
			},
			{
				8.5,
				-1.3,
				1.5
			},
			{
				5,
				-3.5,
				1.2
			}
		}
	},
	{
		"fill",
		{
			{
				8,
				-2.4,
				2.4
			},
			{
				5,
				-1.4,
				1.6
			},
			{
				11,
				-1.6,
				1.8
			},
			{
				7,
				-4.2,
				1.5
			},
			{
				9.8,
				-3.8,
				1.2
			}
		}
	},
	{
		"fill",
		{
			{
				10,
				-2.8,
				2.5
			},
			{
				6.5,
				-1.6,
				1.6
			},
			{
				13,
				-1.8,
				1.9
			},
			{
				9,
				-4.8,
				1.6
			},
			{
				11.8,
				-4.4,
				1.3
			}
		}
	},
	{
		"fill",
		{
			{
				11.5,
				-3.2,
				2.4
			},
			{
				8,
				-1.8,
				1.5
			},
			{
				14.5,
				-2,
				1.8
			},
			{
				10.5,
				-5.2,
				1.5
			},
			{
				13.2,
				-4.9,
				1.2
			}
		}
	},
	{
		"outline",
		{
			{
				12.5,
				-3.6,
				2.3
			},
			{
				9,
				-2,
				1.4
			},
			{
				15.5,
				-2.2,
				1.7
			},
			{
				11.5,
				-5.6,
				1.4
			},
			{
				14,
				-5.2,
				1.1
			}
		}
	},
	{
		"outline",
		{
			{
				13,
				-4,
				1.8
			},
			{
				9.5,
				-2.2,
				1
			},
			{
				16,
				-2.4,
				1.3
			},
			{
				12,
				-6,
				1
			}
		}
	}
}
local s18 = {
	0.92,
	0.89,
	0.83
}
local s19 = {
	0.76,
	0.72,
	0.65
}
local s20 = {
	0.62,
	0.53,
	0.5
}

local function fn16(a1, a2, a3)
	if not a3 or not a2.land then
		return
	end

	local v1 = s17[floor(a2.land / s16) + 1]

	if not v1 then
		return
	end

	local v2 = max(1, floor(a2.scale + 0.5))
	local v3 = floor(a2.x + 0.5)
	local v4 = floor(a2.gy + 0.5)
	local seen = {}
	local list = {}

	for i = 1, -1, -2 do
		for j, item in ipairs(v1[2]) do
			local v5 = item[1] * i
			local v6 = item[2]
			local v7 = item[3]

			for k = floor(v6 - v7), floor(v6 + v7 + 1) do
				for i2 = floor(v5 - v7), floor(v5 + v7 + 1) do
					local v8 = i2 - v5
					local v9 = k - v6
					local v10 = (i2 + 512) * 2048 + k + 512

					if k <= 1 and v8 * v8 + v9 * v9 <= v7 * v7 + 0.3 and not seen[v10] then
						seen[v10] = true
						list[#list + 1] = {
							i2,
							k
						}
					end
				end
			end
		end
	end

	local function fn21(a4, a5)
		return seen[(a4 + 512) * 2048 + a5 + 512]
	end

	for i3, item2 in ipairs(list) do
		local v11 = item2[1]
		local v12 = item2[2]
		local v13 = not fn21(v11 - 1, v12) or not fn21(v11 + 1, v12) or not fn21(v11, v12 - 1) or not fn21(v11, v12 + 1)

		if v1[1] == "fill" or v13 then
			local v14 = v1[1] == "fill" and s18 or s19

			if v1[1] == "fill" and not fn21(v11, v12 + 1) then
				v14 = v12 >= 1 and s20 or s19
			end

			fn5(v14, 1)
			love.graphics.rectangle("fill", v3 + v11 * v2, v4 + v12 * v2, v2, v2)
		end
	end
end

local s21 = {
	0.33,
	0.26,
	0.19
}
local s22 = {
	0.26,
	0.2,
	0.15
}

local function fn17(a1, a2, a3)
	if a3 or not a2.land then
		return
	end

	local v1 = max(1, floor(a2.scale + 0.5))
	local v2 = floor(a2.x + 0.5)
	local v3 = floor(a2.gy + 0.5)

	for i = 1, 2 do
		local v4 = (a2.land - (i - 1) * 0.12) / 0.55

		if v4 > 0 and v4 < 1 then
			local v5 = 4 + fn2(v4) * (i == 1 and 26 or 17)
			local v6 = v5 * 0.3
			local v7 = (1 - fn2(v4)) * fn2(v4 / 0.16) * (i == 1 and 0.6 or 0.42)
			local seen = {}
			local v8 = floor(v5 * 7)

			for j = 0, v8 - 1 do
				local v9 = j / v8 * 2 * pi
				local v10 = floor(cos(v9) * v5 + 0.5)
				local v11 = floor(sin(v9) * v6 + 0.5)
				local v12 = v10 * 4096 + v11

				if not seen[v12] then
					seen[v12] = true

					fn5(v11 >= 0 and s21 or s22, v7 * (v11 >= 0 and 1 or 0.75))
					love.graphics.rectangle("fill", v2 + v10 * v1, v3 + v11 * v1, v1, v1)
				end
			end
		end
	end
end

local s23 = {
	0.9,
	0.87,
	0.8
}
local s24 = {
	0.66,
	0.6,
	0.54
}
local s25 = {
	0.2,
	0.16,
	0.12
}

local function fn18(a1, a2, a3)
	if not a2.land then
		return
	end

	local land = a2.land
	local scale = a2.scale

	if not a3 then
		fn7(a2.x, a2.gy, 15 * scale, 5 * scale, s25, 0.32 * fn2(land / 0.05) * (1 - fn2((land - 0.05) / 0.4)))

		return
	end

	local v1 = fn2(land / 0.06) * (1 - fn2((land - 0.18) / 0.5))

	for i = 0, 1 do
		local v2 = 1 - (1 - fn1(land / (0.4 + i * 0.1)))^2

		for j = -1, 1, 2 do
			local v3 = (4 + 3 * v2) * scale * (i == 0 and 1 or 0.8)
			local v4 = a2.x + j * (3 + i * 5 + (4 + i * 4) * v2) * scale
			local v5 = a2.gy - v3 * 0.3 - i * 1.5 * scale * v2

			fn7(v4, v5 + 0.3 * v3, v3 * 1.2, v3 * 0.55, s24, 0.32 * v1)
			fn7(v4, v5, v3 * 1.1, v3 * 0.8, s23, 0.7 * v1)
		end
	end
end

local function fn19(a1, a2, a3, a4)
	local cosA = cos(a3)
	local sinA = sin(a3)

	for i = -3, 3 do
		fn6(a1 + cosA * i * 3, a2 + sinA * i * 3, i > 1 and 2 or 4, i > 1 and s14 or s13, a4)
	end

	fn6(a1 - sinA * 3, a2 + cosA * 3, 2, s14, a4 * 0.8)
end

local function fn20(a1, fx, a2)
	local skywardStrikeRADIUS = require("src.game.combat").skyward_strike.RADIUS

	if a2 and not fx.land then
		local v1 = fn2(fx.air / (fx.dur * 0.3))
		local v2 = fn2(fx.air / 0.08) * fx.fade

		for i = 0, 5 do
			local v3 = i / 6 * pi * 2 + fx.air * 4.2
			local v4 = (14 - 4 * v1) * fx.scale
			local v5 = fx.gy + (fx.body - fx.gy) * v1 + sin(v3 * 2) * 3

			fn19(fx.x + cos(v3) * v4, v5 + sin(v3) * v4 * 0.35, v3 + pi / 2, v2 * (sin(v3) > -0.2 and 1 or 0.55))
		end
	elseif fx.land then
		local land = fx.land

		if not a2 then
			fn9(fx.x, fx.gy, skywardStrikeRADIUS * fn2(land / 0.3), s14, 0.55 * (1 - fn2((land - 0.1) / 0.35)), 22)
		else
			for j = 0, 5 do
				local v6 = j / 6 * pi * 2 + 0.4
				local v7 = skywardStrikeRADIUS * 0.7 * fn2(land / 0.4)

				fn19(fx.x + cos(v6) * v7, fx.body + sin(v6) * v7 * 0.4 + 18 * land * land, v6 + land * 3, 1 - fn2((land - 0.3) / 0.4))
			end
		end
	end
end

local s26 = {
	dust = fn15,
	cloud = fn16,
	ripple = fn17,
	soft = fn18,
	natural = fn14,
	gust = fn10,
	pillar = fn11,
	crater = fn13,
	feather = fn20
}

function M.draw(fx, a1)
	if not fx or not fx.st then
		return
	end

	local v1 = fn8(fx)

	love.graphics.push("all")
	love.graphics.setBlendMode("alpha")
	s26[M.STYLES[M.STYLE] and M.STYLE or "cloud"](fx, v1, a1)
	love.graphics.pop()
end

return M
