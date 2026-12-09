-- Submodule: src.game.enemy_skills.dark_lord

local M = {}
local PlacementArea = require("src.game.combat").placement_area
local s1 = 4
local s2 = 6
local s3 = 0.8
local s4 = 1.8
local s5 = 0.08
local s6 = 2.2
local s7 = 48
local s8 = "attack2"
local s9 = 15
local s10 = 20
local s11 = {
	void = {
		0.14,
		0.035,
		0.26
	},
	shadow = {
		0.43,
		0.24,
		0.92
	},
	violet = {
		0.66,
		0.19,
		1
	},
	mist = {
		0.89,
		0.38,
		1
	},
	core = {
		0.94,
		0.76,
		1
	}
}

local function fn1(a1)
	return math.max(0, math.min(1, tonumber(a1) or 0))
end

local function fn2(huge, a1)
	local v1 = math.max(1, tonumber(a1) or 1)

	return math.floor((tonumber(huge) or 0) / v1 + 0.5) * v1
end

local function fn3(a1, mist, a2)
	a1.setColor(mist[1], mist[2], mist[3], fn1(a2))
end

local function fn4(a1, a2)
	local v1 = a1.maxY - a1.minY

	return math.max(a2 * 18, v1 * 0.18)
end

local function fn5(region, a1, a2, a3, a4, a5)
	local v1 = fn4(region, a5)
	local maxY = math.min(a2 - region.minY, region.maxY - a4)
	local v2 = fn1(maxY / v1)

	return v2 * v2 * (3 - 2 * v2)
end

local function fn6(lg, a1, a2, mist, a3, a4)
	if a3 <= 0.003 then
		return
	end

	local huge = a1[2]
	local huge2 = a1[2]

	for i = 4, #a1, 2 do
		huge = math.min(huge, a1[i])
		huge2 = math.max(huge2, a1[i])
	end

	for j = fn2(huge, a2), fn2(huge2, a2) - a2, a2 do
		local v1 = j + a2 * 0.5
		local huge3 = math.huge
		local huge4 = -math.huge
		local v2 = #a1 - 1

		for k = 1, #a1, 2 do
			local v3 = a1[v2]
			local v4 = a1[v2 + 1]
			local v5 = a1[k]
			local v6 = a1[k + 1]

			if v4 <= v1 and v1 < v6 or v6 <= v1 and v1 < v4 then
				local v7 = v3 + (v5 - v3) * (v1 - v4) / (v6 - v4)

				huge3, huge4 = math.min(huge3, v7), math.max(huge4, v7)
			end

			v2 = k
		end

		if huge3 < huge4 then
			local v8, v9 = fn2(huge3, a2), fn2(huge4, a2)

			if v8 < v9 then
				fn3(lg, mist, a3)
				lg.rectangle("fill", v8, j, v9 - v8, a2)

				if a4 and a4 > 0 and v9 - v8 >= a2 * 3 and math.floor(j / a2) % 3 ~= 0 then
					local v10 = math.max(a2, fn2((v9 - v8) * 0.28, a2))
					local v11 = fn2((v8 + v9 - v10) * 0.5, a2)

					fn3(lg, s11.core, a3 * a4)
					lg.rectangle("fill", v11, j, v10, a2)
				end
			end
		end
	end
end

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and (tonumber(unit.hp) or 0) > 0
end

local function fn7(unit)
	if not unit then
		return
	end

	unit._pendingGoblinHit = nil
	unit._pendingOrcHit = nil
	unit._pendingHowlHit = nil
	unit._pendingJesterPrankHit = nil
	unit._pendingEnemyBasicHit = nil
	unit.shotPending = false
	unit.pendingTarget = nil
	unit.target = nil
	unit._meleeLoop = false
end

local function fn8(unit, a1)
	if not unit or not unit.anim then
		return
	end

	unit.anim.name = s8
	unit.anim.frame = math.max(1, math.min(s10, math.floor(tonumber(a1) or 1)))
	unit.anim.t = 0
	unit.anim.reverse = nil
	unit.anim._desynced = true
end

local function fn9(bf, unit)
	local allySize32 = tonumber(bf and bf.ui and bf.ui.battle and bf.ui.battle.allySize32) or 32

	if bf and type(bf.entityGroundPoint) == "function" then
		local v1, v2 = bf:entityGroundPoint(unit, allySize32)

		if v1 and v2 then
			return v1, v2
		end
	end

	return tonumber(unit and unit.x) or 0, tonumber(unit and unit.y) or 0
end

local function fn10(bf)
	local allySize32 = tonumber(bf and bf.ui and bf.ui.battle and bf.ui.battle.allySize32) or 32

	return math.max(1, math.floor(allySize32 / 32 + 0.5))
end

function M.getGroundRegions(bf)
	local list = {}

	for i, region in ipairs(PlacementArea.regions(bf, 0, s7)) do
		list[#list + 1] = {
			minX = tonumber(region.minX) or 0,
			maxX = tonumber(region.maxX) or 0,
			minY = tonumber(region.minY) or 0,
			maxY = tonumber(region.maxY) or 0
		}
	end

	return list
end

function M.getGroundFadeInset(bf, a1)
	return fn4(a1, fn10(bf))
end

local function fn11(lg, region, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10)
	local v1 = 72
	local v2 = math.max(a7, a3 - a5)
	local v3 = math.max(a7, a4 - a6)
	local mist = (a8 == 1 or a8 == 5) and s11.mist or (a8 == 2 or a8 == 4) and s11.violet or s11.shadow

	lg.setBlendMode("add", "alphamultiply")

	for i = 0, v1 - 1 do
		if (i + a8 * 3) % 12 ~= 0 then
			local v4 = i / v1 * math.pi * 2
			local v5 = (i + 0.92) / v1 * math.pi * 2
			local v6 = ((i * 3 + a8 * 3) % 5 - 2) * a7
			local v7 = (((i + 1) * 3 + a8 * 3) % 5 - 2) * a7
			local v8 = fn2(a1 + math.cos(v4) * (a3 + v6), a7)
			local v9 = fn2(a2 + math.sin(v4) * (a4 + v6 * 0.28), a7)
			local v10 = fn2(a1 + math.cos(v5) * (a3 + v7), a7)
			local v11 = fn2(a2 + math.sin(v5) * (a4 + v7 * 0.28), a7)
			local v12 = fn2(a1 + math.cos(v5) * v2, a7)
			local v13 = fn2(a2 + math.sin(v5) * v3, a7)
			local v14 = fn2(a1 + math.cos(v4) * v2, a7)
			local v15 = fn2(a2 + math.sin(v4) * v3, a7)

			if a7 <= math.abs(v10 - v8) + math.abs(v11 - v9) then
				local v16 = fn5(region, math.min(v8, v10, v14, v12), math.min(v9, v11, v15, v13), math.max(v8, v10, v14, v12), math.max(v9, v11, v15, v13), a7)

				if v16 > 0.001 then
					local v17 = 0.78 + 0.22 * (math.sin(v4) + 1) * 0.5
					local v18 = 0.86 + 0.14 * math.sin(a10 * 4 + i * 0.7)
					local v19 = (i + a8) % 4 == 0 and 0.6 or nil

					fn6(lg, {
						v8,
						v9,
						v10,
						v11,
						v12,
						v13,
						v14,
						v15
					}, a7, mist, a9 * v16 * v17 * v18, v19)
				end
			end
		end
	end
end

local function fn12(lg, region, a1, a2, a3, a4)
	local v1 = 1 - fn1(a4 / 1.45)

	if v1 <= 0.001 then
		return
	end

	local v2 = 0.55 + 0.45 * fn1(a4 / 0.24)
	local v3 = a3 * 18
	local maxY = math.max(a3 * 2, math.min(a3 * 6, a2 - region.minY - a3 * 2, region.maxY - a2 - a3 * 2))
	local list = {}
	local v4 = 14

	for i = 0, v4 - 1 do
		local v5 = i / v4 * math.pi * 2
		local v6 = 0.78 + i * 7 % 5 * 0.055
		local v7 = v3 * v2 * v6
		local v8 = maxY * v2 * v6

		list[#list + 1] = fn2(a1 + math.cos(v5) * v7, a3)
		list[#list + 1] = fn2(a2 + math.sin(v5) * v8, a3)
	end

	local v9 = fn5(region, a1 - v3, a2 - maxY, a1 + v3, a2 + maxY, a3)

	lg.setBlendMode("alpha", "alphamultiply")
	fn6(lg, list, a3, s11.void, 0.3 * v1 * v9)

	for j = 1, #list, 2 do
		list[j] = fn2(a1 + (list[j] - a1) * 0.52, a3)
		list[j + 1] = fn2(a2 + (list[j + 1] - a2) * 0.62, a3)
	end

	lg.setBlendMode("add", "alphamultiply")
	fn6(lg, list, a3, s11.violet, 0.48 * v1 * v9, 0.35)
end

local function fn13(lg, region, a1, a2, a3, a4)
	if a4 >= 1.9 then
		return
	end

	lg.setBlendMode("add", "alphamultiply")

	for i = 1, 24 do
		local v1 = a4 - i % 4 * 0.12
		local v2 = fn1(v1 / 0.92)
		local v3 = 1 - (1 - v2) * (1 - v2)
		local v4 = fn1(v1 / 0.12) * (1 - fn1((v1 - 0.62) / 0.88))
		local v5 = i * 2.399963 + i % 4 * 0.11
		local v6 = (12 + i % 7 * 10) * a3 * v3
		local v7 = fn2(a1 + math.cos(v5) * v6, a3)
		local v8 = fn2(a2 + math.sin(v5) * v6 * 0.24, a3)
		local v9 = fn1((math.sin(v5) + 1) * 0.5)
		local v10 = a3 * (2 + math.floor(v9 * 2))
		local v11 = a3 * (1 + math.floor(v9 * 1.5))
		local v12 = fn5(region, v7 - v10, v8 - v11, v7 + v10, v8 + v11, a3)
		local v13 = 0.82 + 0.18 * math.sin(v1 * 5 + i * 1.3)
		local v14 = v4 * v12 * v13 * (i % 4 == 0 and 0.8 or 0.58)

		if v14 > 0.001 then
			fn6(lg, {
				v7,
				v8 - v11,
				v7 + v10,
				v8,
				v7,
				v8 + v11,
				v7 - v10,
				v8
			}, a3, i % 4 == 0 and s11.mist or s11.shadow, v14, 0.85)
		end
	end
end

local function fn14(lg, region, a1, a2, a3, a4)
	local maxX = math.max(math.abs(a1 - region.minX), math.abs(a1 - region.maxX))
	local maxY = math.max(math.abs(a2 - region.minY), math.abs(a2 - region.maxY))
	local v1 = math.max(a3 * 8, math.sqrt(maxX * maxX + (maxY / 0.22)^2) * 1.05)
	local v2 = math.max(a3 * 4, v1 * 0.22)
	local v3 = {
		0,
		0.15,
		0.3,
		0.45,
		0.6
	}

	fn12(lg, region, a1, a2, a3, a4)

	for i = 1, #v3 do
		local v4 = a4 - v3[i]

		if v4 >= 0 and v4 < 1.55 then
			local v5 = fn1(v4 / 1.12)
			local v6 = v5 * v5 * (3 - 2 * v5)
			local v7 = v4 <= 0.64 and 1 or 1 - fn1((v4 - 0.64) / 0.91)
			local v8 = fn1(v4 / 0.1)
			local v9 = a3 * 7 + (v1 - a3 * 7) * v6
			local v10 = a3 * 3 + (v2 - a3 * 3) * v6

			fn11(lg, region, a1, a2, v9, v10, a3 * (10 - i * 0.65), a3 * (2.8 - i * 0.18), a3, i, v8 * v7 * (0.72 - i * 0.045), a4)
		end
	end

	fn13(lg, region, a1, a2, a3, a4)
end

local function fn15(bf, unit)
	if not bf then
		return
	end

	local groundRegions = M.getGroundRegions(bf)

	if #groundRegions <= 0 then
		return
	end

	local v1 = fn10(bf)
	local v2, v3 = fn9(bf, unit)
	local v4 = (tonumber(unit and unit.facing) or -1) >= 0 and 1 or -1

	bf._darkLordFearStrikeWaves = bf._darkLordFearStrikeWaves or {}
	bf._darkLordFearStrikeWaves[#bf._darkLordFearStrikeWaves + 1] = {
		fresh = true,
		t = 0,
		dur = s6,
		x = fn2(v2 + v4 * 14 * v1, v1),
		y = fn2(v3 + 2 * v1, v1),
		regions = groundRegions
	}
end

local function fn16(unit)
	if unit.colX and unit.colY and unit.colW and unit.colH then
		return unit.colX + unit.colW * 0.5, unit.colY + unit.colH * 0.5
	end

	return tonumber(unit.x) or 0, tonumber(unit.y) or 0
end

local function fn17(bf, unit)
	local darkLordStrikeFx = unit._darkLordStrikeFx

	if darkLordStrikeFx then
		darkLordStrikeFx.finished = true
	end

	local v1 = {
		kind = "dark_strike",
		t = 0,
		owner = unit,
		hits = {},
		dur = s10 * s5 + 1.6,
		face = (tonumber(unit.facing) or -1) >= 0 and 1 or -1
	}

	unit._darkLordStrikeFx = v1
	bf.vfx = bf.vfx or {}
	bf.vfx[#bf.vfx + 1] = v1
end

local function fn18(bf, unit, a1)
	local darkLordStrikeFx = unit._darkLordStrikeFx
	local darkLordFearStrikeWaves = bf._darkLordFearStrikeWaves
	local v1 = darkLordFearStrikeWaves and darkLordFearStrikeWaves[#darkLordFearStrikeWaves]

	if not darkLordStrikeFx or not v1 or darkLordStrikeFx.finished then
		return
	end

	local v2 = fn10(bf)

	darkLordStrikeFx.hitT, darkLordStrikeFx.sx, darkLordStrikeFx.sy, darkLordStrikeFx.reach = darkLordStrikeFx.t or 0, v1.x, v1.y, v2 * 8

	for i, region in ipairs(v1.regions or {}) do
		local maxX = math.max(math.abs(v1.x - region.minX), math.abs(v1.x - region.maxX))
		local maxY = math.max(math.abs(v1.y - region.minY), math.abs(v1.y - region.maxY))

		darkLordStrikeFx.reach = math.max(darkLordStrikeFx.reach, math.sqrt(maxX * maxX + (maxY / 0.22)^2) * 1.05)
		darkLordStrikeFx.band = darkLordStrikeFx.band or {
			region.minY,
			region.maxY
		}
		darkLordStrikeFx.band[1], darkLordStrikeFx.band[2] = math.min(darkLordStrikeFx.band[1], region.minY), math.max(darkLordStrikeFx.band[2], region.maxY)
	end

	for j, unit2 in ipairs(a1) do
		local v3, v4 = fn16(unit2)
		local v5, v6 = fn9(bf, unit2)

		darkLordStrikeFx.hits[#darkLordStrikeFx.hits + 1] = {
			x = v3,
			y = v4,
			footY = v6
		}
	end
end

M.openStrike, M.stampStrike = fn17, fn18

local function fn19(bf, unit, fn)
	if not bf or not isUnitAlive(unit) then
		return false
	end

	local darkLordFearStrikeDmgMul = math.max(0, tonumber(unit.darkLordFearStrikeDmgMul) or s3)
	local dmg = math.max(0, (tonumber(unit.dmg) or 0) * darkLordFearStrikeDmgMul)
	local darkLordFearStrikeFearDur = math.max(0, tonumber(unit.darkLordFearStrikeFearDur) or s4)
	local list = {}

	if dmg > 0 and type(fn) == "function" then
		local DimensionalDuel = require("src.game.unit_abilities").dimensional_duel

		for i, unit2 in ipairs(bf.allies or {}) do
			if isUnitAlive(unit2) and not DimensionalDuel.separated(bf, unit, unit2) then
				local hp = tonumber(unit2.hp) or 0

				fn(unit2, dmg, unit, {
					skillBig = true,
					area_damage = true,
					hitFlashColor = {
						0.76,
						0.43,
						0.91,
						1
					}
				})

				list[#list + 1] = unit2

				local hp2 = tonumber(unit2.hp) or 0
				local hp3 = math.max(1, tonumber(unit2.maxhp) or tonumber(unit2.hp) or 1)

				if darkLordFearStrikeFearDur > 0 and isUnitAlive(unit2) and hp2 < hp and hp2 / hp3 <= 0.5 then
					unit2.fearT = math.max(tonumber(unit2.fearT) or 0, darkLordFearStrikeFearDur)

					require("src.game.combat").spitecap.onDebuff(unit2, nil, "fearT")
					require("src.game.combat").piper_mask.guard(unit2)
				end
			end
		end
	end

	fn15(bf, unit)
	fn18(bf, unit, list)

	bf.hitStopT = math.max(tonumber(bf.hitStopT) or 0, 0.06)
	bf.cameraShake = {
		t = 0,
		dur = 0.12,
		ampY = 2
	}

	return true
end

local function fn20(unit, darkLordFearStrikeCd)
	unit._darkLordFearStrikeCast = {
		t = 0,
		impactApplied = false
	}
	unit._darkLordFearStrikeNext = unit._darkLordFearStrikeClock + darkLordFearStrikeCd
	unit._bossSkillBusy = true
	unit._bossSkillManualAnim = true

	fn7(unit)
	fn8(unit, 1)
end

local function fn21(unit)
	unit._darkLordFearStrikeCast = nil
	unit._bossSkillBusy = nil
	unit._bossSkillManualAnim = nil

	if isUnitAlive(unit) and unit.anim then
		unit.anim.name = "idle"
		unit.anim.frame = 1
		unit.anim.t = 0
		unit.anim.reverse = nil
		unit.anim._desynced = true
	end
end

function M.matches(unit)
	if not unit then
		return false
	end

	local kind = tostring(unit.kind or "")
	local skin = tostring(unit.skin or "")

	return kind == "Dark Lord" or kind == "암흑 군주" or kind == "암흑 군주 (Dark Lord)" or skin == "Dark Lord" or skin == "암흑 군주" or skin == "암흑 군주 (Dark Lord)"
end

function M.update(bf, unit, a1, fn, a2, a3)
	if not bf or not M.matches(unit) or not isUnitAlive(unit) then
		return false
	end

	local v1 = math.max(0, tonumber(a1) or 0)
	local darkLordFearStrikeCd = math.max(0.1, tonumber(unit.darkLordFearStrikeCd) or s2)

	unit._darkLordFearStrikeClock = tonumber(unit._darkLordFearStrikeClock) or 0
	unit._darkLordFearStrikeNext = tonumber(unit._darkLordFearStrikeNext) or math.max(0.1, tonumber(unit.darkLordFearStrikeFirstDelay) or s1)

	if a3 then
		unit._darkLordFearStrikeClock = unit._darkLordFearStrikeClock + v1
	end

	local darkLordFearStrikeCast = unit._darkLordFearStrikeCast

	if not darkLordFearStrikeCast then
		unit._bossSkillBusy = nil
		unit._bossSkillManualAnim = nil

		if a3 and unit._darkLordFearStrikeClock >= unit._darkLordFearStrikeNext then
			fn20(unit, darkLordFearStrikeCd)
			fn17(bf, unit)

			return true
		end

		return false
	end

	unit._bossSkillBusy = true
	unit._bossSkillManualAnim = true

	fn7(unit)

	if not a3 then
		return true
	end

	darkLordFearStrikeCast.t = (tonumber(darkLordFearStrikeCast.t) or 0) + v1

	local darkLordFearStrikeFrameDur = math.max(0.01, tonumber(unit.darkLordFearStrikeFrameDur) or s5)
	local v2 = math.min(s10, 1 + math.floor(darkLordFearStrikeCast.t / darkLordFearStrikeFrameDur + 1e-06))

	if v2 >= s9 and not darkLordFearStrikeCast.impactApplied then
		v2 = s9
	end

	fn8(unit, v2)

	if v2 >= s9 and not darkLordFearStrikeCast.impactApplied then
		darkLordFearStrikeCast.impactApplied = true

		fn19(bf, unit, fn)
	end

	if darkLordFearStrikeCast.t >= darkLordFearStrikeFrameDur * s10 then
		fn21(unit)
	end

	return true
end

function M.updateWorld(self, a1)
	if not self then
		return
	end

	local v1 = math.max(0, tonumber(a1) or 0)
	local list = {}

	for i, darkLordFearStrikeWave in ipairs(self._darkLordFearStrikeWaves or {}) do
		local dur = math.max(0.01, tonumber(darkLordFearStrikeWave.dur) or s6)

		if not darkLordFearStrikeWave.fresh then
			darkLordFearStrikeWave.t = (tonumber(darkLordFearStrikeWave.t) or 0) + v1
		else
			darkLordFearStrikeWave.fresh = nil
		end

		if dur > (tonumber(darkLordFearStrikeWave.t) or 0) then
			list[#list + 1] = darkLordFearStrikeWave
		end
	end

	self._darkLordFearStrikeWaves = list
end

function M.drawBehind(bf)
	if not bf or not love or not love.graphics then
		return
	end

	local lg = love.graphics
	local darkLordFearStrikeWaves = bf._darkLordFearStrikeWaves or {}

	if #darkLordFearStrikeWaves <= 0 then
		return
	end

	local v1 = fn10(bf)

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	for i, darkLordFearStrikeWave in ipairs(darkLordFearStrikeWaves) do
		local dur = math.max(0.01, tonumber(darkLordFearStrikeWave.dur) or s6)
		local v2 = math.min(dur, math.max(0, tonumber(darkLordFearStrikeWave.t) or 0))
		local v3 = tonumber(darkLordFearStrikeWave.x) or 0
		local v4 = tonumber(darkLordFearStrikeWave.y) or 0

		for j, region in ipairs(darkLordFearStrikeWave.regions or {}) do
			local minX = math.floor((tonumber(region.minX) or 0) + 0.5)
			local minY = math.floor((tonumber(region.minY) or 0) + 0.5)
			local maxX = math.max(0, math.ceil((tonumber(region.maxX) or minX) - minX))
			local maxY = math.max(0, math.ceil((tonumber(region.maxY) or minY) - minY))

			if maxX > 0 and maxY > 0 then
				local px, py = lg.transformPoint(minX, minY)
				local px2, py2 = lg.transformPoint(minX, minY + maxY)
				local prevCanvas = lg.getCanvas()
				local v5 = prevCanvas and prevCanvas:getWidth() or lg.getWidth()

				lg.push("all")
				lg.intersectScissor(0, py, v5, math.max(0, py2 - py))
				fn14(lg, region, v3, v4, v1, v2)
				lg.pop()
			end
		end
	end

	lg.pop()
end

function M.afterBasicAttackHit(bf, unit, unit2)
	if not bf or not unit or not unit2 then
		return false
	end

	local v1, v2 = fn16(unit2)
	local v3, v4 = fn9(bf, unit2)

	bf.vfx = bf.vfx or {}
	bf.vfx[#bf.vfx + 1] = {
		t = 0,
		dur = 0.7,
		kind = "dark_slash",
		owner = unit,
		x = v1,
		y = v2,
		footY = v4,
		bx = tonumber(unit.x) or 0,
		by = tonumber(unit.y) or 0,
		side = (tonumber(unit2.x) or 0) >= (tonumber(unit.x) or 0) and 1 or -1,
		face = (tonumber(unit.facing) or -1) >= 0 and 1 or -1
	}

	return false
end

function M.releaseOnDeath(self)
	if not self then
		return
	end

	local darkLordStrikeFx = self._darkLordStrikeFx

	if darkLordStrikeFx and not darkLordStrikeFx.hitT then
		darkLordStrikeFx.finished = true
	end

	self._darkLordFearStrikeCast = nil
	self._bossSkillBusy = nil
	self._bossSkillManualAnim = nil
end

M.constants = {
	FIRST_DELAY = s1,
	COOLDOWN = s2,
	DAMAGE_MULTIPLIER = s3,
	FEAR_DURATION = s4,
	FRAME_DURATION = s5,
	CAST_ANIMATION = s8,
	CAST_TRIGGER_FRAME = s9,
	CAST_FINAL_FRAME = s10,
	IMPACT_VFX_DURATION = s6,
	GROUND_TOP_INSET = s7
}

return M
