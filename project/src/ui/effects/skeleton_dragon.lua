-- Submodule: src.ui.effects.skeleton_dragon

local soul_backflow_flame = require("src.ui.effects.soul_backflow_flame")
local soul_backflow_impact = require("src.ui.effects.soul_backflow_impact")
local arch_shaman = require("src.ui.effects.arch_shaman")

local M = {
	IMPACT = 0.24,
	STEP = 0.06
}
local floor = math.floor
local max = math.max
local min = math.min
local sin = math.sin
local cos = math.cos
local pi = math.pi
local abs = math.abs
local sqrt = math.sqrt
local atan2 = math.atan2
local kit = arch_shaman.kit
local disc = kit.disc
local band = kit.band
local grid = kit.grid
local cell = kit.cell
local cloud = kit.cloud
local stepOf = kit.stepOf
local hash = kit.hash

local function fn1(a1)
	return {
		(tonumber(a1:sub(1, 2), 16) + 0.25) / 255,
		(tonumber(a1:sub(3, 4), 16) + 0.25) / 255,
		(tonumber(a1:sub(5, 6), 16) + 0.25) / 255
	}
end

local s1 = {
	ink = fn1("2B2928"),
	bone = fn1("D8F8F8"),
	ice = fn1("B5D6DE"),
	blue = fn1("8CADC6"),
	slate = fn1("5A7B94"),
	deep = fn1("42596C"),
	s1 = fn1("A5F8DA"),
	s2 = fn1("39EFAD"),
	s3 = fn1("10BD94"),
	s4 = fn1("00948C")
}

M.P = s1
M.STYLES = {
	"soul_breath",
	"wraith_skull",
	"soul_river",
	"bone_storm",
	"plain"
}
M.STYLE = "plain"

local STEP = M.STEP

local function fn2(a1)
	love.graphics.setColor(a1[1], a1[2], a1[3], 1)
end

function M.hides(a1)
	return (a1 or M.STYLE) ~= "plain"
end

local function fn3(enemy)
	return enemy and enemy._soulLook or M.STYLE
end

local function fn4(target)
	if target.colX and target.colY and target.colW and target.colH then
		return target.colX + target.colW * 0.5, target.colY + target.colH * 0.5
	end

	return target.x or 0, target.y or 0
end

local function fn5(bf, a1)
	if bf and type(bf.entityGroundPoint) == "function" then
		local v1, v2 = bf:entityGroundPoint(a1, 64)

		if v1 and v2 then
			return v1, v2
		end
	end

	return a1.x or 0, (a1.y or 0) + 30
end

local s2 = {
	{
		"...",
		"...",
		".d.",
		"dbd",
		"cac"
	},
	{
		".e.",
		".d.",
		"dcd",
		"cbc",
		"cac"
	},
	{
		"e..",
		".d.",
		"dc.",
		"cbd",
		"cac"
	},
	{
		"...",
		".e.",
		".d.",
		"dcd",
		".c."
	},
	{
		"...",
		"...",
		"...",
		".e.",
		".d."
	}
}
local s3 = {
	a = s1.s1,
	b = s1.s1,
	c = s1.s2,
	d = s1.s3,
	e = s1.s4
}

local function fn6(lg, a1, a2, a3, a4, a5)
	local v1 = s2[a4]

	if not v1 then
		return
	end

	for i = 1, 5 do
		for j = 1, 3 do
			local v2 = v1[i]:sub(a5 and 4 - j or j, a5 and 4 - j or j)

			if v2 ~= "." then
				fn2(s3[v2])
				cell(lg, a1, a2 + j - 2, a3 - (5 - i))
			end
		end
	end
end

local function fn7(lg, a1, a2, a3, a4)
	if not a2 then
		return
	end

	if a2 == 0 then
		disc(lg, a1, 0, 0, max(1, a3 * 0.5), s1.s1)
	elseif a2 == 1 then
		disc(lg, a1, 0, 0, max(1.5, a3 * 0.8), s1.s2, s1.s3)
	elseif a2 <= 6 then
		local v1 = a2 <= 4 and "fill" or a2 == 5 and "outline" or "specks"
		local v2 = {}

		for i = 1, 5 do
			local v3 = (i + hash(a4 + i) * 0.6) / 5 * 2 * pi
			local v4 = a3 * 0.7 + (a2 - 2) * 0.45

			v2[i] = {
				cos(v3) * v4,
				sin(v3) * v4 * 0.8 - (a2 - 2) * 0.7,
				max(1, a3 * 0.34)
			}
		end

		cloud(lg, a1, v2, s1.s3, s1.s4, v1)
	end
end

local s4 = {
	".......dddd..",
	"..dddddaaaad.",
	"ddbbaaaaaaad.",
	"bbbaabaaaadd.",
	"abbabdaabdd..",
	"acbabbaadd...",
	"cbbbaaaadd...",
	"dddbbbbabdd..",
	"...dddbbaadd.",
	"......dbbaad.",
	".......dddd.."
}
local s5 = {
	a = s1.s1,
	b = s1.s2,
	c = s1.s3,
	d = s1.s4
}

local function fn8(lg, a1, a2, a3, a4)
	for i = 1, #s4 do
		for j = 1, #s4[i] do
			local v1 = s4[i]:sub(j, j)

			if v1 ~= "." then
				local v2 = (j - 10) * a2
				local v3 = i - 6

				if not a3 then
					fn2(s5[v1])
					cell(lg, a1, v2, v3)
				elseif a3 == 0 then
					fn2(v1 == "d" and s1.s3 or s1.s1)
					cell(lg, a1, v2, v3)
				else
					local v4 = hash(a4 + i * 13.1 + j * 3.7)

					if v4 > (a3 == 1 and 0.3 or a3 == 2 and 0.6 or 0.85) then
						local v5 = a3 * (1 + v4)
						local dist = sqrt(v2 * v2 + v3 * v3) + 0.01

						fn2(a3 == 1 and s5[v1] or a3 == 2 and s1.s3 or s1.s4)
						cell(lg, a1, floor(v2 + v2 / dist * v5 + 0.5), floor(v3 + v3 / dist * v5 + 0.5))
					end
				end
			end
		end
	end
end

local function fn9(lg, a1, a2, a3, a4, a5, a6)
	local v1 = min(1, a5 / 0.4)

	if not (v1 < 1) then
		local v2 = stepOf(a5 - 0.4)
		local v3 = grid(a3, a4)

		if v2 == 0 then
			disc(lg, v3, 0, 0, 1.5, s1.s1)
		elseif v2 == 1 then
			disc(lg, v3, 0, 0, 2.2, s1.s2, s1.s3)
		elseif v2 == 2 then
			for i = 1, 5 do
				local v4 = hash(i * 5.3) * 2 * pi

				fn2(s1.s3)
				cell(lg, v3, floor(cos(v4) * 3 + 0.5), floor(sin(v4) * 3 + 0.5))
			end
		end
	else
		local v5 = floor(v1 / STEP * 0.4 + 1e-06) * STEP / 0.4
		local v6 = v5 * v5
		local v7 = a1 + (a3 - a1) * v6
		local v8 = a2 + (a4 - a2) * v6 - sin(v5 * pi) * 16
		local v9 = grid(v7, v8)
		local v10 = a3 - a1
		local v11 = a4 - a2
		local dist = sqrt(v10 * v10 + v11 * v11) + 0.01
		local v12 = -v10 / dist
		local v13 = -v11 / dist

		fn2(s1.s3)
		cell(lg, v9, floor(v12 * 2 + 0.5), floor(v13 * 2 + 0.5))
		fn2(s1.s2)
		cell(lg, v9, floor(v12 + 0.5), floor(v13 + 0.5))
		fn2(a6 and s1.bone or s1.s1)
		cell(lg, v9, 0, 0)
		cell(lg, v9, 1, 0)

		if a6 then
			fn2(s1.ink)
			cell(lg, v9, 0, 1)
			cell(lg, v9, 1, 1)
		else
			fn2(s1.s2)
			cell(lg, v9, 0, 1)
			cell(lg, v9, 1, 1)
		end
	end
end

local function fn10(lg, unit, elapsed, a1, a2)
	local v1 = grid(unit.x, unit.y)
	local v2 = (a1 - unit.x) / 2
	local v3 = (a2 - unit.y) / 2
	local dist = sqrt(v2 * v2 + v3 * v3) + 0.01
	local v4 = v2 / dist
	local v5 = v3 / dist
	local v6 = floor(max(dist + 12, 34))
	local v7 = stepOf(elapsed)
	local v8 = min(1, (v7 + 1) * STEP / M.IMPACT)
	local v9 = elapsed > 0.6 and min(1, (elapsed - 0.6) / 0.3) or 0

	if v9 >= 1 then
		return
	end

	for i = floor(v6 * v9), floor(v6 * v8) do
		local v10 = i / v6
		local v11 = floor(v4 * i + 0.5)
		local v12 = floor(v5 * i + 0.5) + floor(sin(i * 0.9 - v7 * 1.3) * 0.8 + 0.5)
		local v13 = max(1, floor(min(1, v10 * 3) * 3.5 * min(1, (1 - v10) * 4) + 0.5))

		if not (v9 > 0) or not (hash(i * 1.7 + v7) < 0.4) then
			for j = -v13 - 1, v13 + 1 do
				local v14 = abs(j)
				local v15

				if v14 == 0 then
					v15 = s1.s1
				elseif v14 < v13 then
					v15 = s1.s2
				elseif v14 == v13 then
					v15 = s1.s3
				elseif hash(i * 3.1 + v7 * 7.3 + j) < 0.5 then
					v15 = s1.s4
				end

				if v15 then
					fn2(v15)
					cell(lg, v1, v11, v12 + j)
				end
			end
		end
	end
end

local function fn11(lg, unit, elapsed, a1, a2, a3)
	if elapsed >= M.IMPACT then
		return
	end

	local v1 = stepOf(elapsed)
	local v2 = min(1, (v1 + 1) * STEP / M.IMPACT)

	fn8(lg, grid(unit.x + (a1 - unit.x) * v2, unit.y + (a2 - unit.y) * v2), a3)
end

local function fn12(lg, unit, elapsed, a1, a2)
	local v1 = stepOf(elapsed)
	local v2 = min(1, (v1 + 1) * STEP / M.IMPACT)
	local v3 = elapsed > 0.45 and min(1, (elapsed - 0.45) / 0.25) or 0

	if v3 >= 1 then
		return
	end

	local v4 = grid(unit.x, unit.y)
	local v5 = (a1 - unit.x) / 2
	local v6 = (a2 - unit.y) / 2
	local v7 = max(8, floor(abs(v5) + abs(v6)))

	for i = floor(v7 * v3), floor(v7 * v2) do
		local v8 = i / v7
		local v9 = floor(v5 * v8 + 0.5)
		local v10 = floor(v6 * v8 - sin(v8 * pi) * 12 + 0.5)

		if (not (v3 > 0) or not (hash(i * 2.3 + v1) < 0.4)) and hash(i * 1.1 + v1 * 3.7) < 0.8 then
			fn2(i % 3 == 0 and s1.s1 or s1.s2)
			cell(lg, v4, v9, v10)
			fn2(s1.s3)
			cell(lg, v4, v9, v10 + 1)
		end
	end
end

local function fn13(lg, unit, elapsed, a1, a2)
	local v1 = stepOf(elapsed)

	if v1 > 12 then
		return
	end

	local v2 = grid(unit.x, unit.y)
	local v3 = (a1 - unit.x) / 2
	local v4 = (a2 - unit.y) / 2
	local dist = sqrt(v3 * v3 + v4 * v4) + 0.01
	local angle = atan2(v4, v3)
	local v5 = (v1 + 1) * STEP

	for i = 1, 18 do
		local v6 = angle + (hash(i * 3.3) - 0.5) * 0.7
		local v7 = max(dist + 6, 30) * (0.6 + hash(i * 5.1) * 0.6)
		local v8 = v7 / M.IMPACT
		local v9 = min(v7, v8 * v5)
		local v10 = v5 > M.IMPACT and v5 - M.IMPACT or 0
		local cosA = cos(v6) * (v9 + v10 * 20)
		local sinA = sin(v6) * (v9 + v10 * 20) + v10 * v10 * 120

		if v10 < 0.3 then
			local v11 = floor(cosA + 0.5)
			local v12 = floor(sinA + 0.5)
			local v13 = floor(cos(v6) + 0.5)
			local v14 = floor(sin(v6) + 0.5)

			if i % 3 ~= 0 then
				fn2(s1.ink)
				cell(lg, v2, v11 - 2 * v13, v12 - 2 * v14)
				cell(lg, v2, v11, v12 + 1)
				fn2(i % 2 == 0 and s1.slate or s1.blue)
				cell(lg, v2, v11 - v13, v12 - v14)
				fn2(i % 2 == 0 and s1.bone or s1.ice)
				cell(lg, v2, v11, v12)
			else
				fn2(s1.s2)
				cell(lg, v2, v11 - v13, v12 - v14)
				fn2(s1.s1)
				cell(lg, v2, v11, v12)
			end
		end
	end
end

local function fn14(lg, bf, soulImpactTarget, a1, a2, a3, a4, a5)
	local v1, v2 = fn4(soulImpactTarget)

	if a2 == "soul_breath" then
		fn7(lg, grid(v1, v2), a1, a3 and 5 or 3.5, a4)
	elseif a2 == "wraith_skull" then
		if a3 then
			fn8(lg, grid(v1, v2), a5, a1, a4)
		elseif a1 and a1 <= 4 then
			local v3 = grid(v1, v2)

			for i = 1, 6 do
				local v4 = hash(a4 + i * 2.9) * 2 * pi

				fn2(a1 <= 1 and s1.s1 or s1.s3)
				cell(lg, v3, floor(cos(v4) * (2 + a1 * 1.3) + 0.5), floor(sin(v4) * (2 + a1 * 1.3) + 0.5))
			end
		end
	elseif a2 == "bone_storm" and a1 and a1 <= 8 then
		local v5 = grid(v1, v2)

		for j = 1, a3 and 10 or 6 do
			local v6 = (hash(a4 + j * 2.7) - 0.5) * 3.4
			local v7 = -(1.2 + hash(a4 + j * 5.1) * 2.2)
			local v8 = floor(v6 * a1 + 0.5)
			local v9 = floor(v7 * a1 + 0.45 * a1 * a1 + 0.5)

			if v9 < 13 then
				fn2(j % 3 == 0 and s1.s2 or j % 2 == 0 and s1.bone or s1.ice)
				cell(lg, v5, v8, v9)

				if a1 <= 3 and j % 3 ~= 0 then
					fn2(s1.ink)
					cell(lg, v5, v8 + 1, v9)
				end
			end
		end

		if a3 then
			fn7(lg, v5, a1 >= 1 and a1 - 1 or nil, 2.5, a4)
		end
	end
end

local function fn15(a1, a2, a3, a4, a5)
	local v1 = a4 and ({
		{
			"fill",
			1.2
		},
		{
			"fill",
			1.8
		},
		{
			"fill",
			2.2
		},
		{
			"fill",
			2.3
		},
		{
			"outline",
			2.4
		},
		{
			"specks",
			2.4
		}
	})[a4 + 1]

	if not v1 then
		return
	end

	local list = {}

	for i, item in ipairs({
		-1,
		1
	}) do
		list[#list + 1] = {
			item * (1.5 + a4 * a5 * 0.35),
			0,
			v1[2] * a5 / 3
		}
		list[#list + 1] = {
			item * (3.5 + a4 * a5 * 0.55),
			0.5,
			v1[2] * a5 / 4.5
		}
	end

	cloud(a1, grid(a2, a3), list, s1.s2, s1.s3, v1[1])
end

local function fn16(lg, bf, unit, a1)
	local elapsed = unit.t or 0
	local v1 = (unit.facing or 1) < 0 and -1 or 1
	local target = unit.target

	if not target then
		return
	end

	local v2, v3 = fn4(target)

	if a1 == "soul_breath" then
		fn10(lg, unit, elapsed, v2, v3)
	elseif a1 == "wraith_skull" then
		fn11(lg, unit, elapsed, v2, v3, v1)
	elseif a1 == "soul_river" then
		local v4, v5 = fn5(bf, target)

		fn12(lg, unit, elapsed, v4, v5)
	elseif a1 == "bone_storm" then
		fn13(lg, unit, elapsed, v2, v3)
	end

	if unit._soulImpactAt and a1 ~= "soul_river" then
		local v6 = stepOf(elapsed - unit._soulImpactAt)

		for i, soulImpactTarget in ipairs(unit._soulImpactTargets or {}) do
			fn14(lg, bf, soulImpactTarget, v6, a1, i == 1, i * 7.7, v1)
		end
	end
end

local function fn17(lg, a1, a2, a3, a4, a5)
	local v1 = grid(a1, a2)
	local v2 = floor(a4 * 4)

	if a5 == "soul_breath" or a5 == "wraith_skull" then
		for i = 1, 5 do
			local v3 = i / 5 * 2 * pi + a4 * 2
			local v4 = 6 * (1 - a4) + 1

			fn2(i % 2 == 0 and s1.s1 or s1.s2)
			cell(lg, v1, floor(cos(v3) * v4 + 0.5), floor(sin(v3) * v4 * 0.8 + 0.5))
		end
	elseif a5 == "soul_river" then
		for j = 1, 2 do
			fn2(s1.s2)
			cell(lg, v1, j - 1, 1 + (v2 + j) % 3)
		end
	elseif a5 == "bone_storm" then
		for k = 1, 3 do
			fn2(k == 2 and s1.s2 or s1.bone)
			cell(lg, v1, (k - 2) * 2 + (v2 + k) % 2, (v2 + k) % 2)
		end
	end
end

local function fn18(lg, unit, skeletonDragonSoulBackflow, a1, a2, a3)
	local visualT = tonumber(skeletonDragonSoulBackflow.visualT) or 0
	local v1 = tonumber(skeletonDragonSoulBackflow.t) or 0
	local v2 = grid(a1, a2)

	if a3 == "soul_breath" then
		local v3 = {
			2,
			3,
			2,
			1,
			2,
			3
		}

		for i, item in ipairs({
			-3,
			0,
			3
		}) do
			local v4
			local v5 = visualT < 0.12 and 1 or v1 < 0.12 and 5 or v1 < 0.24 and 4 or v3[(floor(visualT / 0.1) + i * 2) % #v3 + 1]

			fn6(lg, v2, item, i == 2 and -10 or -9, v5, item < 0)
		end
	elseif a3 == "wraith_skull" then
		local v6 = visualT < 0.2 and floor((0.2 - visualT) / 0.05) or 0
		local v7 = floor(visualT / 0.3) % 2 == 0 and 0 or 1
		local v8 = v1 < 0.24 and (v1 < 0.12 and 0.7 or 0.4) or nil

		for j, item2 in ipairs({
			-1,
			1
		}) do
			local v9 = (item2 < 0 and -15 or 16) + item2 * v6 - item2 * v7

			for k = -7, 7 do
				if not v8 or not (v8 > hash(k * 3.1 + item2)) then
					fn2(s1.s4)
					cell(lg, v2, k, v9)
				end
			end

			for i2 = -2, 2 do
				local v10 = i2 * 3

				if not v8 or not (v8 > hash(i2 * 5.3 + item2)) then
					fn2(s1.s2)
					cell(lg, v2, v10, v9 - item2)
					fn2(s1.s1)
					cell(lg, v2, v10, v9 - item2 * 2)
				end
			end
		end
	elseif a3 == "bone_storm" then
		local v11 = min(1, visualT / 0.25)
		local v12 = v1 < 0.24 and 1 - v1 / 0.24 or 0

		for i3, item3 in ipairs({
			-1,
			1
		}) do
			for i4, item4 in ipairs({
				{
					11,
					26
				},
				{
					9,
					28
				}
			}) do
				local v13 = 44
				local seen = {}

				for i5 = 0, floor(v13 * v11) do
					local v14 = i5 / v13 * 1.3
					local v15 = floor(item3 * item4[1] * cos(v14) + 0.5)
					local v16 = floor(15 - item4[2] * sin(v14) * 0.95 + 0.5)
					local v17 = v15 * 512 + v16

					if not seen[v17] and v12 <= hash(floor(i5 / 3) * 2.3 + i4 * 7 + item3) then
						seen[v17] = true

						local v18 = v12 > 0 and floor(v12 * 6 * hash(floor(i5 / 3) + i4 * 3.3 + item3 * 1.7) + 0.5) or 0

						fn2(s1.ink)
						cell(lg, v2, v15 + item3, v16 + v18)
						fn2(i4 == 1 and s1.blue or s1.bone)
						cell(lg, v2, v15, v16 + v18)
					end
				end
			end
		end
	end
end

function M.drawAbove(bf, fn)
	if not bf then
		return
	end

	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	for i, enemy in ipairs(bf.enemies or {}) do
		local v1 = fn3(enemy)
		local v2 = enemy._skeletonDragonSoulBackflowCast

		if v2 and not v2.fired and enemy.alive and not enemy.dying and fn then
			local v3, v4, v5, v6 = fn(enemy)

			fn17(lg, v3, v4, v6, min(1, (tonumber(v2.t) or 0) / 0.16), v1)
		end

		if enemy._soulBackflowFlows and fn and v1 ~= "soul_river" then
			local v7, v8 = fn(enemy)

			for j, soulBackflowFlow in ipairs(enemy._soulBackflowFlows) do
				local from = soulBackflowFlow.from

				if from then
					local v9 = soulBackflowFlow.x or from.x or 0
					local v10 = soulBackflowFlow.y or from.y or 0

					fn9(lg, v9, v10 - 6, v7, v8, soulBackflowFlow.age or 0, v1 == "bone_storm")
				end
			end
		end
	end

	for k, unit in ipairs(bf.vfx or {}) do
		if unit.kind == "skeleton_dragon_soul_backflow" then
			fn16(lg, bf, unit, unit.look or fn3(unit.owner))
		end
	end

	lg.pop()
end

function M.drawGround(bf)
	if not bf then
		return
	end

	local v1

	for i, item in ipairs(bf.vfx or {}) do
		if item.kind == "skeleton_dragon_soul_backflow" and (item.look or fn3(item.owner)) == "soul_river" and item._soulImpactAt then
			v1 = v1 or love.graphics

			v1.push("all")
			v1.setShader()
			v1.setBlendMode("alpha", "alphamultiply")

			local v2 = stepOf((item.t or 0) - item._soulImpactAt)

			for j, soulImpactTarget in ipairs(item._soulImpactTargets or {}) do
				local v3, v4 = fn5(bf, soulImpactTarget)

				fn15(v1, v3, v4, v2, j == 1 and 3 or 2)
			end

			v1.pop()
		end
	end

	for k, ally in ipairs(bf.allies or {}) do
		local skeletonDragonSoulBackflow = ally._skeletonDragonSoulBackflow
		local owner = skeletonDragonSoulBackflow and skeletonDragonSoulBackflow.owner

		if owner and fn3(owner) == "soul_river" and ally.alive and not ally.dying then
			v1 = v1 or love.graphics

			v1.push("all")
			v1.setShader()
			v1.setBlendMode("alpha", "alphamultiply")

			local v5, v6 = fn5(bf, ally)
			local v7, v8 = fn5(bf, owner)
			local v9 = grid(v5, v6)
			local v10 = (v7 - v5) / 2
			local v11 = (v8 - v6) / 2
			local v12 = max(1, floor(abs(v10) + 0.5))
			local visualT = tonumber(skeletonDragonSoulBackflow.visualT) or 0
			local v13 = tonumber(skeletonDragonSoulBackflow.t) or 0
			local v14 = v13 < 0.3 and floor(v12 * (1 - v13 / 0.3)) or 0
			local v15 = floor(v12 * min(1, visualT / 0.3))
			local v16 = floor(visualT / STEP)

			for i2 = v14, v15 do
				local v17 = i2 * (v10 > 0 and 1 or -1)
				local v18 = floor(v11 * i2 / v12 + 0.5)
				local v19 = (i2 - v16) % 6 == 0

				fn2(s1.s4)
				cell(v1, v9, v17, v18 - 1)
				cell(v1, v9, v17, v18 + 1)
				fn2(v19 and s1.s1 or (i2 - v16) % 6 == 1 and s1.s2 or s1.s3)
				cell(v1, v9, v17, v18)
			end

			v1.pop()
		end
	end

	for i3, enemy in ipairs(bf.enemies or {}) do
		if enemy._soulBackflowFlows and fn3(enemy) == "soul_river" then
			v1 = v1 or love.graphics

			v1.push("all")
			v1.setShader()
			v1.setBlendMode("alpha", "alphamultiply")

			local v20, v21 = fn5(bf, enemy)

			for i4, soulBackflowFlow in ipairs(enemy._soulBackflowFlows) do
				local from = soulBackflowFlow.from
				local age = soulBackflowFlow.age or 0

				if from then
					local v22, v23 = fn5(bf, from)
					local v24 = min(1, floor(age / STEP) * STEP / 0.35)

					if not (age < 0.35) then
						fn15(v1, v20, v21, stepOf(age - 0.35), 2)
					else
						local v25 = grid(v22 + (v20 - v22) * v24, v23 + (v21 - v23) * v24)

						fn2(s1.s2)
						cell(v1, v25, -1, 0)
						cell(v1, v25, 1, 0)
						cell(v1, v25, 0, -1)
						cell(v1, v25, 0, 1)
						fn2(s1.s1)
						cell(v1, v25, 0, 0)
					end
				end
			end

			v1.pop()
		end
	end
end

function M.drawMark(unit, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10)
	local skeletonDragonSoulBackflow = unit and unit._skeletonDragonSoulBackflow
	local v1 = fn3(skeletonDragonSoulBackflow and skeletonDragonSoulBackflow.owner)

	if not M.hides(v1) then
		return false
	end

	if not skeletonDragonSoulBackflow or not unit.alive or unit.dying or not ((tonumber(skeletonDragonSoulBackflow.t) or 0) > 0) then
		return true
	end

	local lg = love.graphics
	local qx, qy, qw, qh = a2:getViewport()
	local v2 = a3 + (qw * 0.5 - (a8 or 0)) * (a6 or 1)
	local v3 = a4 + (qh * 0.5 - (a9 or 0)) * (a7 or 1)

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")
	fn18(lg, unit, skeletonDragonSoulBackflow, v2, v3, v1)
	lg.pop()

	return true
end

soul_backflow_flame.replaced = M.drawMark

function soul_backflow_impact.replaced()
	return M.hides()
end

return M
