-- Submodule: src.ui.effects.star_judge

local star_judge_scales = require("src.ui.effects.star_judge_scales")

local M = {}
local floor = math.floor
local max = math.max
local min = math.min
local sin = math.sin
local cos = math.cos
local pi = math.pi
local abs = math.abs
local sqrt = math.sqrt
local atan2 = math.atan2

local function fn1(a1)
	return {
		(tonumber(a1:sub(1, 2), 16) + 0.25) / 255,
		(tonumber(a1:sub(3, 4), 16) + 0.25) / 255,
		(tonumber(a1:sub(5, 6), 16) + 0.25) / 255
	}
end

local s1 = {
	gold = fn1("E9BA65"),
	umber = fn1("9C5E2F"),
	navy = fn1("48508F"),
	robe = fn1("E8E8E8"),
	purple = fn1("8034CD"),
	dpurple = fn1("491B8C"),
	cream = fn1("FFF4A8"),
	lilac = fn1("C68DF7"),
	white = {
		1,
		1,
		1
	},
	ink = fn1("2B2928"),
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
	"crescent_verdict",
	"constellation_scales",
	"star_seal",
	"judgment_balance",
	"plain"
}
M.STYLE = "plain"

function M.hides(a1)
	return (a1 or M.STYLE) ~= "plain"
end

local function fn2(unit)
	return unit and unit._judgeLook or M.STYLE
end

M.lookOf = fn2

function M.isJudge(unit)
	if not unit then
		return false
	end

	return unit.starJudgeProjectile == true or unit.kind == "Star Judge" or unit.skin == "별의 심판관 (Star Judge)"
end

function star_judge_scales.replaced(unit)
	return M.hides(fn2(unit))
end

local s2 = 0.6
local s3 = 0.22
local s4 = {
	[-1] = s2 + s3,
	s2 + 3 * s3
}
local s5 = s2 + 4 * s3 + 0.08
local s6 = s2 + 5 * s3
local s7 = s2 + 7 * s3
local s8 = 0.06

local function fn3(a1)
	a1 = max(0, min(1, a1))

	return a1 * a1 * (3 - 2 * a1)
end

local function fn4(a1)
	local sinA = sin(a1 * 12.9898 + 3.719) * 43758.5453

	return sinA - floor(sinA)
end

local function fn5(a1, a2)
	return floor((tonumber(a1) or 0) / a2 + 0.5) * a2
end

local function lerp(a, b, t)
	return a + (b - a) * t
end

local s9 = {
	[-1] = {
		23.5,
		33.5
	},
	{
		31.5,
		33.5
	},
	staff = {
		13.5,
		9.5
	},
	head = {
		20,
		13
	},
	body = {
		19,
		23
	}
}

local function fn6(unit, a1, a2, a3, a4, a5, a6, a7)
	if not unit or not a1 then
		return nil
	end

	a4, a5, a6, a7 = a4 or 1, a5 or 1, a6 or 0, a7 or 0

	local v1 = {
		p = max(1, floor(abs(a5) + 0.5)),
		foot = a3 + (38 - a7) * a5
	}

	for k, v in pairs(s9) do
		v1[k] = {
			x = a2 + (v[1] - a6) * a4,
			y = a3 + (v[2] - a7) * a5
		}
	end

	unit._judgeAt = v1

	return v1
end

M.place = fn6

local function fn7(bf, unit)
	local allySize32 = bf.ui and bf.ui.battle and bf.ui.battle.allySize32 or 64
	local v1
	local v2
	local v3
	local v4

	if bf.entitySpriteBoundsWorld then
		v1, v2, v3, v4 = bf:entitySpriteBoundsWorld(unit, allySize32, true)
	end

	local v5

	v5, v4 = v3 or allySize32 * 0.6, v4 or allySize32 * 0.8

	local v6

	v6, v2 = v1 or (unit.x or 0) - v5 * 0.5, v2 or (unit.y or 0) - v4 * 0.5

	local gSlotBattleSpriteAirLift = rawget(_G, "__slotBattleSpriteAirLift")

	if type(gSlotBattleSpriteAirLift) == "function" then
		v2 = v2 - gSlotBattleSpriteAirLift(unit, allySize32)
	end

	return v6 + v5 * 0.5, v2, v5, v4
end

local function isUnitAlive(unit)
	return unit and unit.alive ~= false and not unit.dying
end

local function fn8(lg, a1, a2, a3, a4, a5, a6, a7)
	if a7 <= 0.01 then
		return
	end

	a3, a4 = max(a5, fn5(a3, a5)), max(a5, fn5(a4, a5))

	lg.setColor(a6[1], a6[2], a6[3], min(1, a7))
	lg.rectangle("fill", fn5(a1 - a3 * 0.5, a5), fn5(a2 - a4 * 0.5, a5), a3, a4)
end

local function fn9(lg, a1, a2, a3, a4, a5, a6)
	if a6 <= 0.01 or a3 < 1 then
		return
	end

	local v1 = (a3 * 2 + 1) * a4

	lg.setColor(a5[1], a5[2], a5[3], min(1, a6))
	lg.rectangle("fill", fn5(a1, a4) - a3 * a4, fn5(a2, a4), v1, a4)
	lg.rectangle("fill", fn5(a1, a4), fn5(a2, a4) - a3 * a4, a4, v1)
end

local function fn10(lg, a1, a2, a3, a4, a5, a6)
	if a6 <= 0.01 then
		return
	end

	lg.setColor(a5[1], a5[2], a5[3], min(1, a6))

	for i = -a3, a3 do
		local v1 = a3 - abs(i)

		lg.rectangle("fill", fn5(a1, a4) - v1 * a4, fn5(a2, a4) + i * a4, (v1 * 2 + 1) * a4, a4)
	end
end

local s10 = {
	"....#....",
	"...###...",
	"#########",
	".#######.",
	"..#####..",
	".###.###.",
	"##.....##"
}

local function fn11(lg, a1, a2, a3, a4, a5, a6, a7)
	if a6 <= 0.01 then
		return
	end

	local count = #s10
	local v1 = #s10[1]
	local v2 = fn5(a1, a3) - floor(v1 / 2) * a3
	local v3 = fn5(a2, a3) - floor(count / 2) * a3

	local function fn34(a8, a9)
		local v5 = s10[a9 + 1]

		return v5 and v5:sub(a8 + 1, a8 + 1) == "#"
	end

	for i = 0, count - 1 do
		for j = 0, v1 - 1 do
			if fn34(j, i) and (not a7 or j ~= 4 - floor(i / 2) + 1 and (i ~= 6 or j ~= 1)) then
				local v4 = fn34(j - 1, i) and fn34(j + 1, i) and fn34(j, i - 1) and fn34(j, i + 1) and a4 or a5

				lg.setColor(v4[1], v4[2], v4[3], min(1, a6))
				lg.rectangle("fill", v2 + j * a3, v3 + i * a3, a3, a3)
			end
		end
	end
end

local function fn12(lg, a1, a2, a3, a4, a5, a6)
	if a6 <= 0.01 then
		return
	end

	local v1 = fn5(a1, a4)
	local v2 = fn5(a2, a4)

	for i = 1, 2 do
		local v3 = i == 1 and s1.ndeep or a5
		local v4 = i == 1 and a4 or 0

		lg.setColor(v3[1], v3[2], v3[3], min(1, a6))

		for j, item in ipairs({
			{
				-1,
				-1
			},
			{
				1,
				-1
			},
			{
				-1,
				1
			},
			{
				1,
				1
			}
		}) do
			local v5 = v1 + item[1] * a3 * a4 + v4 * item[1]
			local v6 = v2 + item[2] * a3 * a4 + v4 * item[2]

			for k = 0, 2 do
				lg.rectangle("fill", v5 - item[1] * k * a4, v6, a4, a4)
				lg.rectangle("fill", v5, v6 - item[2] * k * a4, a4, a4)
			end
		end
	end
end

local function fn13(lg, a1, a2, a3, a4, a5)
	if a5 <= 0.01 then
		return
	end

	fn9(lg, a1, a2, a3 + 1, a4, s1.ink, a5)
	fn8(lg, a1, a2, 3 * a4, 3 * a4, a4, s1.ink, a5)
	fn9(lg, a1, a2, a3, a4, s1.gold, a5)
	fn9(lg, a1, a2, 1, a4, s1.purple, a5)
	fn8(lg, a1, a2, a4, a4, a4, s1.cream, a5)
end

local function fn14(lg, a1, a2, a3, a4, a5, a6, pi2, a7, a8)
	if a8 <= 0.01 or a7 >= 1 then
		return
	end

	local v1 = a8 * (1 - a7 * a7)
	local v2 = a6 + pi2 * min(1, a7 * 1.5)
	local v3 = pi2 * min(0.6, 0.2 + a7 * 0.55)

	for i = 0, 12 do
		local v4 = i / 12
		local v5 = v2 - v4 * v3
		local v6 = a2 + cos(v5) * a4
		local v7 = a3 + sin(v5) * a5
		local v8 = 1 - v4

		if i == 0 and a7 < 0.55 then
			fn9(lg, v6, v7, 2, a1, s1.white, v1 * 0.55)
			fn10(lg, v6, v7, 1, a1, s1.gold, v1 * 0.95)
		else
			local v9 = v8 > 0.45 and 2 or 1
			local v10 = v8 > 0.65 and s1.neon or v8 > 0.3 and s1.ndeep or s1.npurple
			local v11 = v1 * (0.35 + v8 * 0.65)

			fn8(lg, v6, v7, a1 * v9, a1 * v9, a1, v10, v11)

			if v8 > 0.4 then
				fn8(lg, v6, v7 - a1, a1, a1, a1, s1.white, v11 * 0.8)
			end
		end
	end
end

local s11 = {}

local function fn15(a1, a2, a3, distFn)
	if s11[a1] == nil then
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

		s11[a1] = ok and res or false
	end

	return s11[a1] or nil
end

local function fn16()
	return fn15("glow", 64, 64, function(a1, a2)
		return math.exp(-(a1 * a1 + a2 * a2) * 3.2) - 0.04
	end)
end

local function fn17()
	return fn15("beam", 32, 64, function(a1, a2)
		local v1 = (a2 + 1) / 2

		return math.exp(-a1 * a1 * 4.5) * v1 * v1 * (3 - 2 * v1)
	end)
end

local function fn18()
	return fn15("line", 32, 8, function(a1, a2)
		return math.exp(-a2 * a2 * 4.5)
	end)
end

local function fn19()
	return fn15("pillar", 32, 64, function(a1, a2)
		local v1 = (a2 + 1) / 2

		return math.exp(-a1 * a1 * 3.5) * fn3(v1 / 0.3)
	end)
end

local function fn20()
	return fn15("ring", 64, 64, function(a1, a2)
		return math.exp(-((math.sqrt(a1 * a1 + a2 * a2) - 0.8) / 0.1)^2)
	end)
end

local function fn21(lg, a1, a2, a3, a4, a5, a6, a7)
	local v1 = fn16()

	if not v1 or a6 <= 0.003 or a3 <= 0 or a4 <= 0 then
		return
	end

	lg.setBlendMode(a7 and "add" or "alpha", "alphamultiply")
	lg.setColor(a5[1], a5[2], a5[3], min(1, a6))
	lg.draw(v1, a1, a2, 0, a3 / 32, a4 / 32, 32, 32)
	lg.setBlendMode("alpha", "alphamultiply")
end

local function fn22(lg, a1, a2, a3, a4, a5, a6)
	local v1 = fn20()

	if not v1 or a6 <= 0.003 or a3 <= 0 then
		return
	end

	lg.setColor(a5[1], a5[2], a5[3], min(1, a6))
	lg.draw(v1, a1, a2, 0, a3 / 25.6, a4 / 25.6, 32, 32)
end

local function fn23(lg, a1, a2, a3, a4, a5, a6, a7)
	local v1 = fn18()
	local v2 = sqrt((a3 - a1)^2 + (a4 - a2)^2)

	if not v1 or a7 <= 0.003 or v2 < 1 then
		return
	end

	lg.setColor(a6[1], a6[2], a6[3], min(1, a7))
	lg.draw(v1, a1, a2, atan2(a4 - a2, a3 - a1), v2 / 32, a5 / 8, 0, 4)
end

local function fn24(lg, a1, a2, a3, a4, a5, a6)
	local v1 = fn19()

	if not v1 or a6 <= 0.003 or a3 <= a2 then
		return
	end

	lg.setColor(a5[1], a5[2], a5[3], min(1, a6))
	lg.draw(v1, a1, a2, 0, a4 / 32, (a3 - a2) / 64, 16, 0)
end

local function fn25(lg, a1, a2, a3, a4, a5)
	fn21(lg, a1, a2, a3 * 0.9, a3 * 0.9, s1.purple, 0.38 * a5)
	fn21(lg, a1, a2, a3, a3 * 0.26, a4, a5)
	fn21(lg, a1, a2, a3 * 0.26, a3, a4, a5)
	fn21(lg, a1, a2, a3 * 0.45, a3 * 0.45, a4, a5)
	fn21(lg, a1, a2, a3 * 0.3, a3 * 0.3, s1.white, min(0.55, a5 * 0.5), true)
end

local function fn26(bf, enemy, starJudgeScaleState)
	local list = {}
	local weighed = starJudgeScaleState.weighed or {
		[starJudgeScaleState.lane or -1] = starJudgeScaleState.targets or {}
	}
	local seen = {}

	for i, target in ipairs(starJudgeScaleState.targets or {}) do
		seen[target] = true
	end

	for j, item in ipairs({
		-1,
		1
	}) do
		for k, unit in ipairs(weighed[item] or {}) do
			if isUnitAlive(unit) then
				local v1, v2, v3, v4 = fn7(bf, unit)

				list[#list + 1] = {
					u = unit,
					lane = item,
					at = s4[item] + (k - 1) * s8,
					i = k,
					x = v1,
					y = v2 - 10,
					top = v2,
					h = v4,
					fate = not starJudgeScaleState.lane and "equal" or seen[unit] and "judged" or item == starJudgeScaleState.lane and "passed" or "light"
				}
			end
		end
	end

	return list
end

local function fn27(bf, enemy)
	local list = {}

	for i, starJudgeVerdict in ipairs(bf._starJudgeVerdicts or {}) do
		if starJudgeVerdict.owner == enemy then
			list[#list + 1] = starJudgeVerdict
		end
	end

	return list
end

local s12 = 42
local s13 = 24

local function fn28(judgeAt)
	return judgeAt.head.x, judgeAt.head.y - 44
end

local function fn29(enemy, a1, a2, a3)
	local judgeAt = enemy._judgeAt

	if not judgeAt then
		return enemy.x or 0, enemy.y or 0
	end

	if a2 == "judgment_balance" then
		local v1, v2 = fn28(judgeAt)
		local v3 = M.tiltOf(enemy, a3)
		local v4 = a1 == -1 and -1 or 1
		local v5 = v1 + cos(v3) * s12 * v4
		local v6 = v2 + sin(v3) * s12 * v4

		return v5, v6 + s13
	end

	return judgeAt[a1].x, judgeAt[a1].y
end

function M.tiltOf(enemy, a1)
	local starJudgeScaleState = enemy._starJudgeScaleState
	local lane = starJudgeScaleState and starJudgeScaleState.lane

	if not starJudgeScaleState then
		lane = enemy._judgeLastLane
	end

	local v1 = fn3((a1 - s5) / 0.26)

	if lane then
		return 0.24 * lane * v1
	end

	return 0.05 * sin(a1 * 9) * v1 * (1 - fn3((a1 - s6) / 0.5))
end

function M.drawBehind(unit, a1, a2, a3, a4, a5, a6, a7, a8)
	if not M.isJudge(unit) or not a2 then
		return
	end

	local v1 = fn6(unit, a2, a3, a4, a5, a6, a7, a8)
	local v2 = fn2(unit)

	if not M.hides(v2) or unit.dying or unit.alive == false then
		return
	end

	local starJudgeScaleState = unit._starJudgeScaleState

	if starJudgeScaleState then
		unit._judgeLastLane = starJudgeScaleState.lane
		unit._judgeLastT = starJudgeScaleState.t
	end

	local v3 = starJudgeScaleState and starJudgeScaleState.t
	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	if v3 and (v2 == "constellation_scales" or v2 == "judgment_balance") then
		local v4 = fn3(v3 / 0.3) * (1 - fn3((v3 - s7) / 0.5))

		fn21(lg, v1.head.x, v1.head.y, 30, 30, s1.gold, 0.32 * v4)
		fn21(lg, v1.body.x, v1.body.y, 34, 44, s1.purple, 0.3 * v4)
	end

	lg.pop()
end

function M.drawFront(unit, a1, a2, a3, a4, a5, a6, a7, a8)
	if not M.isJudge(unit) or not a2 then
		return
	end

	local v1 = fn2(unit)

	if not M.hides(v1) or unit.dying or unit.alive == false then
		return
	end

	local judgeAt = unit._judgeAt or fn6(unit, a2, a3, a4, a5, a6, a7, a8)
	local starJudgeScaleState = unit._starJudgeScaleState
	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	local v2 = judgeAt.p

	if starJudgeScaleState then
		local v3 = starJudgeScaleState.t

		if v3 < s2 + 0.1 then
			local v4 = fn3(v3 / s2)
			local v5 = fn3(v3 / 0.15) * (1 - fn3((v3 - s2) / 0.1))

			for i = 0, 3 do
				local v6 = i * pi / 2 + 0.6
				local v7 = 26 * (1 - v4) + 3
				local v8 = judgeAt.staff.x + cos(v6) * v7
				local v9 = judgeAt.staff.y + sin(v6) * v7

				if v1 == "crescent_verdict" then
					fn9(lg, v8, v9, 1, v2, s1.gold, v5)
					fn8(lg, v8, v9, v2, v2, v2, s1.white, 0.5 * v5)
				elseif v1 == "star_seal" then
					fn10(lg, fn5(v8, 3 * v2), fn5(v9, 3 * v2), 1, v2, s1.gold, v5)
				else
					fn25(lg, v8, v9, 6, s1.cream, v5)
				end
			end
		end

		for j, item in ipairs({
			-1,
			1
		}) do
			local v10 = v3 - s4[item]

			if v10 >= 0 and v10 < 0.5 then
				local v11 = fn3(v10 / 0.08) * (1 - fn3((v10 - 0.2) / 0.3))
				local v12 = judgeAt[item]

				if v1 == "crescent_verdict" then
					fn10(lg, v12.x, v12.y, 2, v2, s1.neon, 0.9 * v11)
					fn9(lg, v12.x, v12.y, 1, v2, s1.white, 0.55 * v11)
				elseif v1 == "star_seal" then
					local v13 = min(2, floor(v10 / 0.11))

					fn10(lg, v12.x, v12.y, 3 - v13, v2, s1.gold, v11)
					fn8(lg, v12.x, v12.y, v2, v2, v2, s1.cream, v11)
				else
					fn25(lg, v12.x, v12.y, 10, s1.cream, v11)
				end
			end
		end

		local v14 = v3 - s6

		if v14 >= -0.08 and v14 < 0.5 then
			local v15 = fn3((v14 + 0.08) / 0.08) * (1 - fn3((v14 - 0.1) / 0.4))
			local staff = judgeAt.staff

			if v1 == "crescent_verdict" then
				fn9(lg, staff.x, staff.y, 3, v2, s1.white, 0.55 * v15)
				fn10(lg, staff.x, staff.y, 2, v2, s1.gold, v15)
				fn14(lg, v2, staff.x, staff.y, 14, 14, -pi * 0.5, pi, min(0.99, v14 / 0.45), v15)
				fn14(lg, v2, staff.x, staff.y, 14, 14, pi * 0.5, pi, min(0.99, v14 / 0.45), v15)
			elseif v1 == "star_seal" then
				fn13(lg, staff.x, staff.y, 3 + min(2, floor(max(0, v14) / 0.11)), v2, v15)
			else
				fn25(lg, staff.x, staff.y, 18, s1.gold, v15)
				fn22(lg, staff.x, staff.y, 10 + 30 * fn3(v14 / 0.4), 10 + 30 * fn3(v14 / 0.4), s1.cream, 0.5 * v15)
			end
		end
	end

	local starJudgeVulnerable = unit._starJudgeVulnerable

	if starJudgeVulnerable and (starJudgeVulnerable.t or 0) < (starJudgeVulnerable.dur or 3) then
		local elapsed = starJudgeVulnerable.t or 0
		local v16 = fn3(elapsed / 0.2) * min(1, ((starJudgeVulnerable.dur or 3) - elapsed) * 3)
		local v17 = judgeAt.head.x
		local v18 = judgeAt.head.y - 30 + 2 * sin(elapsed * 3)

		if v1 == "crescent_verdict" then
			fn11(lg, v17, v18, v2, s1.npurple, s1.neon, 0.9 * v16, true)

			local v19 = elapsed % 0.6 / 0.6

			fn8(lg, v17 + 4, v18 + 8 + 16 * v19, v2, v2, v2, s1.neon, v16 * (1 - v19))
		elseif v1 == "star_seal" then
			fn11(lg, v17, v18, v2, s1.purple, s1.ink, v16, true)

			local v20 = floor(elapsed % 0.55 / 0.11)

			fn8(lg, v17 - 3, v18 + 8 + v20 * 3 * v2, v2, v2, v2, s1.purple, v16 * (1 - v20 / 5))
		elseif v1 == "constellation_scales" then
			fn21(lg, v17, v18, 20, 10, s1.purple, 0.3 * v16)

			for k = 0, 1 do
				local v21 = elapsed * 1.6 + k * pi

				fn25(lg, v17 + cos(v21) * 16, v18 + sin(v21) * 5, 10, s1.lilac, 0.9 * v16)
			end
		else
			local v22 = 0.25 * sin(elapsed * 2.2)

			fn21(lg, v17, v18 + 4, 24, 12, s1.purple, 0.3 * v16)

			for i2 = -1, 1, 2 do
				local v23 = v17 + cos(v22) * 16 * i2
				local v24 = v18 + sin(v22) * 16 * i2

				fn8(lg, v23, v24 + 10, 5 * v2, v2, v2, s1.lilac, 0.95 * v16)
				fn23(lg, v23, v24, v23, v24 + 10, 3, s1.lilac, 0.7 * v16)
			end

			fn23(lg, v17 - cos(v22) * 16, v18 - sin(v22) * 16, v17 + cos(v22) * 16, v18 + sin(v22) * 16, 5, s1.lilac, 0.8 * v16)
			fn11(lg, v17, v18 - 4, v2, s1.purple, s1.lilac, v16, true)
		end
	end

	lg.pop()
end

function M.drawGround(bf)
	if not bf or not love or not love.graphics then
		return
	end

	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	for i, unit in ipairs(bf.enemies or {}) do
		local v1 = fn2(unit)

		if M.isJudge(unit) and M.hides(v1) then
			for j, item in ipairs(fn27(bf, unit)) do
				local v2 = item.x
				local v3 = item.top + item.h
				local v4 = item.p or 2
				local v5 = min(1, item.t / 0.8)

				if v1 == "constellation_scales" then
					fn22(lg, v2, v3 - 2, 12 + 26 * fn3(v5 * 1.4), 4 + 8 * fn3(v5 * 1.4), s1.gold, 0.65 * (1 - v5))
				elseif v1 == "judgment_balance" then
					fn22(lg, v2, v3 - 2, 30, 9, s1.lilac, 0.7 * (1 - fn3((item.t - 0.3) / 0.5)))

					for k = 0, 4 do
						local v6 = k * 2 * pi / 5 + item.t * 0.8

						fn9(lg, v2 + cos(v6) * 28, v3 - 2 + sin(v6) * 8, 1, v4, s1.gold, 0.85 * (1 - fn3((item.t - 0.3) / 0.5)))
					end
				elseif v1 == "star_seal" then
					local v7 = min(3, floor(item.t / 0.11))

					if item.t < 0.55 then
						local v8 = 10 + 8 * v7
						local v9 = 3 + 2 * v7
						local v10 = max(12, floor((v8 + v9) * 0.9))

						lg.setColor(s1.gold[1], s1.gold[2], s1.gold[3], 0.9 * (1 - fn3((item.t - 0.3) / 0.25)))

						for i2 = 0, v10 - 1 do
							local v11 = i2 / v10 * 2 * pi

							lg.rectangle("fill", fn5(v2 + cos(v11) * v8, v4), fn5(v3 - 2 + sin(v11) * v9, v4), v4, v4)
						end
					end
				end
			end
		end
	end

	lg.pop()
end

local function fn30(lg, a1, a2, a3, enemy, a4)
	local v1 = a3 - a2.at

	if v1 < 0 then
		return
	end

	local judgeAt = enemy._judgeAt
	local v2 = a2.x
	local v3 = a2.y + 2 * sin(a3 * 3 + a2.i)
	local v4 = fn3(v1 / 0.1)
	local v5 = fn3((a3 - s5) / 0.26)
	local v6 = a3 >= s6 and 1 or 0

	if a2.fate == "judged" then
		v3 = v3 + 5 * v5
		v4 = v4 * (1 - v6)
	elseif a2.fate == "passed" then
		v4 = v4 * (1 - v5)
	elseif a2.fate == "light" then
		v3 = v3 - 16 * v5
		v4 = v4 * (1 - v5)
	elseif judgeAt then
		local t = fn3((a3 - s5) / (s6 - s5))

		v2, v3 = lerp(v2, judgeAt.body.x, t), lerp(v3, judgeAt.body.y, t)
		v4 = v4 * (1 - fn3((a3 - s6 + 0.05) / 0.1))
	end

	if v4 <= 0.01 then
		return
	end

	local v7 = a2.fate == "judged" and v5 or 0

	if a1 == "crescent_verdict" then
		local v8 = 9 - floor(min(1, v1 / 0.12) * 2 + 0.5) - floor(v7 * 2 + 0.5)

		fn12(lg, v2, v3 + 10, v8, a4, v7 > 0.5 and s1.gold or a2.fate == "equal" and v5 > 0.3 and s1.npurple or s1.neon, v4)

		if v7 > 0.3 then
			fn10(lg, v2, v3 + 10, 1, a4, s1.white, 0.55 * v4 * v7)
			fn9(lg, v2, v3 + 10, 2, a4, s1.gold, v4 * v7)
		end

		if a2.fate == "light" and v5 > 0.05 then
			for i = 1, 4 do
				fn8(lg, v2 + (i - 2.5) * 8, v3 + 10 + 30 * v5 * v5 + i * 2, a4 * 2, a4, a4, s1.npurple, v4)
			end
		end
	elseif a1 == "star_seal" then
		local v9 = fn5(v3, 3 * a4)

		if a2.fate == "judged" and v5 > 0 then
			v9 = fn5(a2.y + 3 * a4 * min(3, floor((a3 - s5) / 0.07)), a4)
		end

		fn11(lg, v2, v9, a4, v7 > 0.5 and s1.cream or s1.gold, v7 > 0.5 and s1.gold or s1.purple, v4)
	elseif a1 == "constellation_scales" then
		fn25(lg, v2, v3, 11 + 5 * v7, v7 > 0.5 and s1.cream or s1.gold, v4)
	else
		fn25(lg, v2, v3, 9 + 4 * v7, s1.cream, v4)
		fn9(lg, v2, v3, 1, a4, v7 > 0.5 and s1.gold or s1.lilac, v4)
	end
end

local function fn31(lg, a1, a2, a3, enemy, a4)
	local v1 = a3 - a2.at

	if v1 < -0.14 or v1 > 0.55 then
		return
	end

	local v2, v3 = fn29(enemy, a2.lane, a1, a3)
	local t = fn3((v1 + 0.14) / 0.14)
	local v4 = lerp(v2, a2.x, t)
	local v5 = lerp(v3, a2.y, t)
	local v6 = 1 - fn3((v1 - 0.15) / 0.4)

	if a1 == "crescent_verdict" then
		local v7 = sqrt((v4 - v2)^2 + (v5 - v3)^2)
		local v8 = floor(v7 / (3 * a4))

		for i = 0, v8 do
			local t2 = i / max(1, v8)

			fn8(lg, lerp(v2, v4, t2), lerp(v3, v5, t2), a4, a4, a4, t2 > 0.8 and s1.white or s1.neon, v6 * (0.4 + 0.6 * t2))
		end
	elseif a1 == "star_seal" then
		if v1 < 0 then
			local v9 = v1 < -0.07 and 0 or 1
			local v10 = lerp(v2, a2.x, (v9 + 1) / 3)
			local v11 = lerp(v3, a2.y, (v9 + 1) / 3) - 14

			fn11(lg, v10, v11, a4, s1.gold, s1.purple, 0.85)
		end
	elseif a1 == "constellation_scales" then
		fn23(lg, v2, v3, v4, v5, 6, s1.purple, 0.3 * v6)
		fn23(lg, v2, v3, v4, v5, 3, s1.cream, 0.75 * v6)
		fn25(lg, v4, v5, 5, s1.gold, v6 * (v1 < 0 and 1 or 0))
	else
		fn23(lg, v2, v3, v4, v5, 6, s1.purple, 0.3 * v6)
		fn23(lg, v2, v3, v4, v5, 3, s1.lilac, 0.8 * v6)

		local v12 = sqrt((v4 - v2)^2 + (v5 - v3)^2)

		for j = 1, floor(v12 / 10) do
			local t3 = j * 10 / v12

			fn8(lg, lerp(v2, v4, t3), lerp(v3, v5, t3), a4, a4, a4, s1.cream, 0.9 * v6)
		end
	end
end

local function fn32(lg, a1, a2, a3, a4, a5, a6)
	local v1 = a3 + a4 * 0.5
	local v2 = a3 + a4

	if a6 < 0 then
		local v3 = fn3((a6 + 0.2) / 0.2)

		if v3 <= 0 then
			return
		end

		local v4 = a3 - 110
		local v5 = lerp(v4, v1, v3 * v3)

		if a1 == "crescent_verdict" then
			for i = v5 - 40, v5, 3 * a5 do
				local v6 = (i - (v5 - 40)) / 40

				fn8(lg, a2, i, a5 * (v6 > 0.7 and 2 or 1), 2 * a5, a5, v6 > 0.85 and s1.white or s1.neon, 0.9 * v6)
			end
		elseif a1 == "star_seal" then
			local v7 = floor(v3 * 3)

			fn13(lg, a2, lerp(v4 + 40, a3 - 6, v7 / 3), 4, a5, 1)
		elseif a1 == "constellation_scales" then
			fn24(lg, a2, v4, v5, 24, s1.purple, 0.35 * v3)
			fn24(lg, a2, v4, v5, 12, s1.cream, 0.55 * v3)
		else
			fn24(lg, a2, v4, v5, 30, s1.purple, 0.4 * v3)
			fn24(lg, a2, v4, v5, 14, s1.cream, 0.5 * v3)
			fn25(lg, a2, v5, 10, s1.gold, v3)
		end

		return
	end

	local v8 = min(1, a6 / 0.9)
	local v9 = 1 - fn3(a6 / 0.7)

	if a1 == "crescent_verdict" then
		fn9(lg, a2, v1, floor(2 + 4 * fn3(a6 / 0.2) + 0.5), a5, s1.white, 0.55 * v9)
		fn10(lg, a2, v1, 2, a5, s1.gold, v9)
		fn14(lg, a5, a2, v2 - 4, 26, 6, pi * 0.5, pi * 0.95, min(0.99, a6 / 0.5), 1)
		fn14(lg, a5, a2, v2 - 4, 26, 6, pi * 0.5, -pi * 0.95, min(0.99, a6 / 0.5), 1)

		for j = 1, 6 do
			local v10 = -pi * 0.5 + (j - 3.5) * 0.45
			local v11 = 6 + 26 * fn3(a6 / 0.45)
			local v12 = a6 < 0.15 and s1.neon or a6 < 0.3 and s1.ndeep or s1.npurple

			fn8(lg, a2 + cos(v10) * v11, v1 + sin(v10) * v11 + 30 * a6 * a6, a5 * (a6 < 0.2 and 2 or 1), a5, a5, v12, 1 - fn3(a6 / 0.5))
		end
	elseif a1 == "star_seal" then
		if a6 < 0.45 then
			local v13 = min(3, floor(a6 / 0.11))

			fn11(lg, a2, v1 - v13 * a5, a5, s1.white, s1.gold, (1 - v13 / 4) * 0.9)
		end

		for k = 1, 4 do
			local v14 = min(1, a6 / 0.4)

			fn8(lg, a2 + (k - 2.5) * (6 + 16 * v14), v2 - 4 - 26 * v14 * (1 - v14) * 2, a5, a5, a5, k % 2 == 0 and s1.white or s1.cream, 1 - v14)
		end

		if a6 < 0.22 then
			fn13(lg, a2, a3 - 6, 4, a5, 1 - fn3(a6 / 0.22))
		end
	elseif a1 == "constellation_scales" then
		local v15 = 1 - fn3((a6 - 0.12) / 0.4)

		fn24(lg, a2, a3 - 110, v2, 24 * (1 - 0.5 * v8), s1.purple, 0.3 * v15)
		fn24(lg, a2, a3 - 110, v2, 12 * (1 - 0.5 * v8), s1.cream, 0.5 * v15)
		fn21(lg, a2, v1, 22, 22, s1.cream, 0.5 * v9, true)
		fn25(lg, a2, v1, 16 * (1 - 0.4 * v8), s1.gold, v9)

		for i2 = 1, 6 do
			local v16 = (a6 * 0.9 + i2 / 6) % 1

			fn25(lg, a2 + (fn4(i2) - 0.5) * 30, v2 - 6 - 40 * v16, 3.5, s1.gold, v9 * sin(v16 * pi))
		end
	else
		local v17 = 1 - fn3((a6 - 0.15) / 0.45)

		fn24(lg, a2, a3 - 110, v2, 30 * (1 - 0.4 * v8), s1.purple, 0.4 * v17)
		fn24(lg, a2, a3 - 110, v2, 14 * (1 - 0.4 * v8), s1.cream, 0.5 * v17)
		fn11(lg, a2, v1 - 6 * v8, a5, s1.gold, s1.white, v9)
		fn21(lg, a2, v1, 24, 24, s1.lilac, 0.45 * v9)
		fn22(lg, a2, v1, 10 + 24 * fn3(a6 / 0.4), 10 + 24 * fn3(a6 / 0.4), s1.cream, 0.55 * v9)
	end
end

local function fn33(lg, enemy, a1, a2, a3)
	local judgeAt = enemy._judgeAt

	if not judgeAt or a2 <= 0.01 then
		return
	end

	local v1, v2 = fn28(judgeAt)
	local v3 = M.tiltOf(enemy, a1)
	local cosA = cos(v3) * s12
	local sinA = sin(v3) * s12

	fn23(lg, v1, v2 - 20, v1, v2, 5, s1.lilac, 0.7 * a2)
	fn23(lg, v1 - cosA, v2 - sinA, v1 + cosA, v2 + sinA, 10, s1.purple, 0.35 * a2)
	fn23(lg, v1 - cosA, v2 - sinA, v1 + cosA, v2 + sinA, 5, s1.cream, 0.9 * a2)

	for i = -1, 1, 2 do
		local v4 = v1 + cosA * i
		local v5 = v2 + sinA * i

		fn23(lg, v4, v5, v4 - 11, v5 + s13 - 1, 3, s1.lilac, 0.8 * a2)
		fn23(lg, v4, v5, v4 + 11, v5 + s13 - 1, 3, s1.lilac, 0.8 * a2)
		fn21(lg, v4, v5 + s13 + 1, 16, 7, s1.purple, 0.3 * a2)

		for j = -7, 7 do
			fn8(lg, v4 + j * a3, v5 + s13 + (abs(j) > 5 and -a3 or 0), a3, a3, a3, s1.gold, 0.95 * a2)

			if abs(j) < 6 then
				fn8(lg, v4 + j * a3, v5 + s13 + a3, a3, a3, a3, s1.umber, 0.9 * a2)
			end
		end

		fn25(lg, v4, v5, 9, s1.gold, a2)
	end

	fn25(lg, v1, v2 - 22, 12, s1.cream, a2)
	fn9(lg, v1, v2, 1, a3, s1.gold, a2)

	for k = 1, 6 do
		local t = k / 7

		fn8(lg, lerp(v1 - cosA, v1 + cosA, t), lerp(v2 - sinA, v2 + sinA, t), a3, a3, a3, s1.white, 0.5 * a2)
	end
end

function M.drawAbove(bf)
	if not bf or not love or not love.graphics then
		return
	end

	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	for i, unit in ipairs(bf.enemies or {}) do
		local v1 = fn2(unit)

		if M.isJudge(unit) and M.hides(v1) and isUnitAlive(unit) then
			local judgeAt = unit._judgeAt
			local v2 = judgeAt and judgeAt.p or 2
			local starJudgeScaleState = unit._starJudgeScaleState
			local v3 = starJudgeScaleState and starJudgeScaleState.t

			if v1 == "judgment_balance" and judgeAt and v3 then
				fn33(lg, unit, v3, fn3(v3 / 0.45) * (1 - fn3((v3 - s6 - 0.3) / 0.5)), v2)
			end

			if starJudgeScaleState and not starJudgeScaleState.released then
				for j, item in ipairs(fn26(bf, unit, starJudgeScaleState)) do
					fn31(lg, v1, item, v3, unit, v2)
					fn30(lg, v1, item, v3, unit, v2)
				end

				if v3 >= s6 - 0.2 then
					if not starJudgeScaleState.lane then
						local v4, v5, v6, v7 = fn7(bf, unit)

						fn32(lg, v1, v4, v5, v7, v2, v3 - s6)
					else
						for k, unit2 in ipairs(starJudgeScaleState.targets or {}) do
							if isUnitAlive(unit2) then
								local v8, v9, v10, v11 = fn7(bf, unit2)

								fn32(lg, v1, v8, v9, v11, v2, v3 - s6)
							end
						end
					end
				end
			end

			for i2, item2 in ipairs(fn27(bf, unit)) do
				fn32(lg, v1, item2.x, item2.top, item2.h, item2.p or v2, item2.t)
			end
		end
	end

	lg.pop()
end

return M
