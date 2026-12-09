-- Submodule: src.ui.effects.crystal_guard_barrier

local M = {}
local s1 = {
	glowAura = {
		0.14,
		0.72,
		0.92
	},
	crystalDeep = {
		0.1,
		0.42,
		0.68
	},
	crystalMid = {
		0.2,
		0.62,
		0.84
	},
	crystalLight = {
		0.42,
		0.84,
		0.96
	},
	crystalGleam = {
		0.76,
		0.96,
		1
	},
	pureWhite = {
		1,
		1,
		1
	},
	prismViolet = {
		0.7,
		0.48,
		0.96
	},
	prismPink = {
		0.94,
		0.52,
		0.84
	},
	gemHeart = {
		0.6,
		0.98,
		1
	},
	sparkGold = {
		1,
		0.92,
		0.52
	}
}

local function fn1(a1)
	return math.max(0, math.min(1, tonumber(a1) or 0))
end

local function fn2(a1, a2)
	return math.floor((tonumber(a1) or 0) / a2 + 0.5) * a2
end

local function fn3(a1, a2, a3)
	if not a2 or a3 <= 0.001 then
		return a1
	end

	local v1 = math.min(1, a3)

	return {
		a1[1] + (a2[1] - a1[1]) * v1,
		a1[2] + (a2[2] - a1[2]) * v1,
		a1[3] + (a2[3] - a1[3]) * v1,
		a1[4] or 1
	}
end

local function fn4(a1, a2, a3, a4, a5, a6, a7)
	if (a7 or 1) <= 0.01 or a3 <= 0 or a4 <= 0 then
		return
	end

	love.graphics.setColor(a6[1], a6[2], a6[3], fn1((a6[4] or 1) * (a7 or 1)))
	love.graphics.rectangle("fill", fn2(a1, a5), fn2(a2, a5), fn2(a3, a5), fn2(a4, a5))
end

local function fn5(a1, a2, a3, a4, a5)
	if (a5 or 1) <= 0.01 then
		return
	end

	love.graphics.setColor(a4[1], a4[2], a4[3], fn1((a4[4] or 1) * (a5 or 1)))
	love.graphics.rectangle("fill", fn2(a1, a3), fn2(a2, a3), a3, a3)
end

local function fn6(fn)
	if not fn then
		return fn4, fn5
	end

	return function(a1, a2, a3, a4, a5, a6, a7)
		if (a7 or 1) > 0.01 and a3 > 0 and a4 > 0 then
			fn(fn2(a1, a5), fn2(a2, a5), fn2(a3, a5), fn2(a4, a5))
		end
	end, function(a1, a2, a3, a4, a5)
		if (a5 or 1) > 0.01 then
			fn(fn2(a1, a3), fn2(a2, a3), a3, a3)
		end
	end
end

local function fn7(a1, a2, a3, a4, crystalGuardWallT, a5, a6, a7, fn)
	local v1, v2 = fn6(fn)
	local sinA = math.sin(crystalGuardWallT * 3.5 + a5) * (a3 * 1.5)
	local v3 = fn2(a2 + sinA, a3)
	local v4 = fn2(a1, a3)
	local v5 = fn3(s1.crystalMid, a6, a7)
	local v6 = fn3(s1.crystalLight, a6, a7)
	local v7 = fn3(s1.crystalGleam, a6, a7)
	local v8 = fn3(s1.pureWhite, a6, a7)
	local v9 = fn3(s1.prismViolet, a6, a7)

	v2(v4, v3 - a3 * 2, a3, v8, a4)
	v2(v4 - a3, v3 - a3, a3, v9, a4 * 0.7)
	v2(v4, v3 - a3, a3, v6, a4)
	v2(v4 + a3, v3 - a3, a3, v7, a4)
	v2(v4 - a3, v3, a3, v5, a4 * 0.8)
	v2(v4, v3, a3, v8, a4 * 1.1)
	v2(v4 + a3, v3, a3, v6, a4)
	v2(v4 - a3, v3 + a3, a3, v5, a4 * 0.7)
	v2(v4, v3 + a3, a3, v6, a4)
	v2(v4 + a3, v3 + a3, a3, v7, a4)
	v2(v4, v3 + a3 * 2, a3, v8, a4 * 0.9)
end

local function fn8(a1, a2, a3, a4, a5, a6, crystalGuardWallT, a7, a8, a9, a10, fn)
	local v1, v2 = fn6(fn)
	local v3 = a1 + (a7 or 0)
	local v4 = a2 + (a8 or 0)
	local v5 = fn3(s1.crystalDeep, a9, a10)
	local v6 = fn3(s1.crystalMid, a9, a10)
	local v7 = fn3(s1.crystalLight, a9, a10)
	local v8 = fn3(s1.crystalGleam, a9, a10)
	local v9 = fn3(s1.pureWhite, a9, a10)
	local v10 = fn3(s1.prismViolet, a9, a10)
	local v11 = fn3(s1.gemHeart, a9, a10)
	local v12 = a3
	local v13 = a4
	local v14 = v4 - v13

	v2(v3 - a5 * 5, v14, a5, v9, a6)
	v2(v3 - a5 * 5, v14 + a5, a5, v8, a6)
	v2(v3 - a5 * 6, v14 + a5, a5, v10, a6 * 0.6)
	v2(v3, v14 - a5, a5, v9, a6 * 1.2)
	v2(v3, v14, a5, v8, a6)
	v2(v3 - a5, v14, a5, v6, a6 * 0.8)
	v2(v3 + a5, v14, a5, v7, a6)
	v2(v3 + a5 * 5, v14, a5, v9, a6)
	v2(v3 + a5 * 5, v14 + a5, a5, v8, a6)
	v2(v3 + a5 * 6, v14 + a5, a5, v7, a6)
	v1(v3 - a5 * 4, v14 + a5, a5 * 3, a5, a5, v6, a6 * 0.75)
	v1(v3 + a5 * 2, v14 + a5, a5 * 3, a5, a5, v7, a6 * 0.85)

	local v15 = math.max(3, math.floor((v13 * 2 - a5 * 4) / a5))
	local v16 = v14 + a5 * 2

	for i = 0, v15 do
		local v17 = i / v15
		local v18

		if v17 < 0.35 then
			v18 = 0.75 + v17 / 0.35 * 0.25
		else
			v18 = (1 - (v17 - 0.35) / 0.65)^0.65
		end

		local v19 = math.max(a5, math.floor(v12 * v18 / a5 + 0.5) * a5)
		local v20 = v16 + i * a5

		v1(v3 - v19, v20, v19, a5, a5, v6, a6 * 0.75)
		v2(v3 - v19, v20, a5, v10, a6 * 0.6)
		v1(v3, v20, v19, a5, a5, v7, a6 * 0.88)
		v2(v3 + v19 - a5, v20, a5, v8, a6 * 0.95)
		v2(v3, v20, a5, v9, a6 * 0.9)
	end

	local v21 = v16 + v15 * a5 + a5

	v2(v3, v21, a5, v9, a6 * 1.1)

	local v22 = a6 * (0.85 + 0.15 * math.sin(crystalGuardWallT * 3))

	v2(v3, v4 - a5 * 2, a5, v9, v22 * 1.2)
	v1(v3 - a5, v4 - a5, a5 * 3, a5 * 3, a5, v11, v22)
	v2(v3, v4, a5, v9, v22 * 1.3)
	v2(v3 - a5 * 2, v4, a5, v10, v22 * 0.8)
	v2(v3 + a5 * 2, v4, a5, v8, v22)
	v2(v3, v4 + a5 * 2, a5, v5, v22 * 0.9)

	local v23 = crystalGuardWallT * 1.4 % 1
	local v24 = v14 + math.floor(v13 * 2 * v23 / a5) * a5

	v2(v3, v24, a5, v9, a6 * 1.2)
	v2(v3 + a5, v24, a5, v8, a6 * 0.95)
end

function M.geometry(unit, a1)
	local v1 = math.max(24, tonumber(a1) or 32)
	local v2 = math.max(1, math.floor(v1 / 32 + 0.5))
	local crystalGuardWallRiseDur = math.max(0.01, tonumber(unit._crystalGuardWallRiseDur) or 0.48)
	local v3 = 1 - (1 - fn1((tonumber(unit._crystalGuardWallRiseT) or 0) / crystalGuardWallRiseDur))^3
	local v4 = fn2(unit.x, v2)
	local v5 = fn2((tonumber(unit.y) or 0) + v1 * 0.4, v2)
	local v6 = v2 * 24
	local v7 = math.max(v2 * 3, fn2(v6 * v3, v2))
	local v8 = fn2(v5 - v7 * 0.52, v2)

	if _G.__slotApplyEnemyHitShake then
		v4, v8 = _G.__slotApplyEnemyHitShake(unit, v4, v8)
	elseif unit.hitShake and unit.hitShake.t and unit.hitShake.dur then
		local v9 = math.max(0, math.min(1, (unit.hitShake.t or 0) / (unit.hitShake.dur or 0.11)))
		local amp = math.floor((unit.hitShake.amp or 2) * (1 - v9) + 0.5)

		if amp > 0 then
			v4 = v4 + (math.floor((unit.hitShake.t or 0) * 60) % 2 == 0 and -1 or 1) * amp
		end
	end

	return v4, v8, v2, v7
end

function M.solidRects(unit, a1)
	local v1, v2, v3, v4 = M.geometry(unit, a1)
	local candidates = {}

	local function fn(a2, a3, weight, a4)
		candidates[#candidates + 1] = {
			x = a2,
			y = a3,
			w = weight,
			h = a4
		}
	end

	local crystalGuardWallT = tonumber(unit._crystalGuardWallT) or 0

	fn7(v1 - v3 * 7, v2 - math.floor(v4 * 0.25), v3, 1, crystalGuardWallT, 0, nil, 0, fn)
	fn7(v1 + v3 * 7, v2 - math.floor(v4 * 0.25), v3, 1, crystalGuardWallT, 2.2, nil, 0, fn)
	fn8(v1, v2, v3 * 6, math.floor(v4 * 0.48), v3, 1, crystalGuardWallT, 0, 0, nil, 0, fn)

	return candidates
end

function M.drawWall(unit, a1, a2)
	if not love or not love.graphics or not unit then
		return
	end

	if M.replaced and M.replaced(unit, a1, a2) then
		return
	end

	local v1, v2, v3, v4 = M.geometry(unit, a1)
	local dying = unit.dying and fn1((tonumber(unit.deathT) or 0) / 0.28) or 0
	local v5 = fn1(a2 == nil and 1 or a2) * (1 - dying)

	if v5 <= 0.001 then
		return
	end

	local v6
	local v7 = 0

	if unit.hitFlash and unit.hitFlash.t and unit.hitFlash.dur then
		v7 = (1 - math.max(0, math.min(1, unit.hitFlash.t / math.max(0.01, unit.hitFlash.dur)))) * 0.85
		v6 = unit.hitFlash.color or {
			1,
			1,
			1
		}
	end

	local crystalGuardWallT = tonumber(unit._crystalGuardWallT) or 0

	love.graphics.push("all")
	love.graphics.setShader()
	love.graphics.setBlendMode("alpha", "alphamultiply")

	local v8 = math.floor(dying * v3 * 8)
	local v9 = -v8
	local v10 = -math.floor(v8 * 0.6)
	local v11 = v8
	local v12 = -math.floor(v8 * 0.5)
	local v13 = 0
	local v14 = -v8

	fn7(v1 - v3 * 7 + v9, v2 - math.floor(v4 * 0.25) + v10, v3, v5, crystalGuardWallT, 0, v6, v7)
	fn7(v1 + v3 * 7 + v11, v2 - math.floor(v4 * 0.25) + v12, v3, v5, crystalGuardWallT, 2.2, v6, v7)
	fn8(v1, v2, v3 * 6, math.floor(v4 * 0.48), v3, v5, crystalGuardWallT, v13, v14, v6, v7)

	local v15 = 3

	for i = 1, v15 do
		local v16 = (crystalGuardWallT * 0.6 + i * 0.33) % 1
		local v17 = v1 + math.sin(i * 1.8 + crystalGuardWallT * 1.2) * (v3 * 8)
		local v18 = v2 + v4 * 0.4 * (0.6 - v16 * 1.2)
		local v19 = v5 * math.sin(v16 * math.pi) * 0.6

		fn5(v17, v18, v3, s1.crystalGleam, v19)
	end

	if dying > 0 then
		local v20 = math.floor(dying * v3 * 9)

		fn4(v1 - v3 * 5 - v20, v2 - v20, v3 * 2, v3 * 2, v3, s1.crystalLight, v5)
		fn4(v1 + v3 * 5 + v20, v2 - v20 * 0.8, v3 * 2, v3 * 2, v3, s1.crystalGleam, v5)
		fn5(v1, v2 - v20 * 1.2, v3, s1.pureWhite, v5)
		fn5(v1 - v3 * 3, v2 + v20 * 0.8, v3, s1.prismViolet, v5)
		fn5(v1 + v3 * 3, v2 + v20 * 0.8, v3, s1.gemHeart, v5)
	end

	love.graphics.pop()
end

function M.drawShards(self, a1)
	if not love or not love.graphics or not self then
		return
	end

	local crystalGuardShards = self._crystalGuardShards

	if not crystalGuardShards or #crystalGuardShards == 0 then
		return
	end

	if M.replacedShards and M.replacedShards(self, a1) then
		return
	end

	local v1 = math.max(24, tonumber(a1) or 32)
	local v2 = math.max(1, math.floor(v1 / 32 + 0.5))

	love.graphics.push("all")
	love.graphics.setShader()
	love.graphics.setBlendMode("alpha", "alphamultiply")

	for i, crystalGuardShard in ipairs(crystalGuardShards) do
		local dur = math.max(0.05, tonumber(crystalGuardShard.dur) or 0.3)
		local v3 = fn1((tonumber(crystalGuardShard.t) or 0) / dur)
		local v4 = fn2(crystalGuardShard.x, v2)
		local v5 = fn2(crystalGuardShard.y, v2)
		local v6 = (tonumber(crystalGuardShard.endX) or v4) - (tonumber(crystalGuardShard.startX) or v4)
		local v7 = (tonumber(crystalGuardShard.endY) or v5) - (tonumber(crystalGuardShard.startY) or v5)
		local dist = math.sqrt(v6 * v6 + v7 * v7)
		local v8 = dist > 0.001 and v6 / dist or -1
		local v9 = dist > 0.001 and v7 / dist or 0
		local v10 = 1 - v3 * 0.15

		fn5(v4 - v8 * v2 * 3, v5 - v9 * v2 * 3, v2, s1.crystalLight, v10 * 0.75)
		fn5(v4 - v8 * v2 * 6, v5 - v9 * v2 * 6, v2, s1.prismViolet, v10 * 0.5)
		fn5(v4 - v8 * v2 * 9, v5 - v9 * v2 * 9, v2, s1.glowAura, v10 * 0.3)
		fn5(v4 + v8 * v2 * 2, v5 + v9 * v2 * 2, v2, s1.pureWhite, v10 * 1.2)
		fn4(v4 - v2, v5 - v2, v2 * 3, v2 * 3, v2, s1.crystalLight, v10 * 0.9)
		fn5(v4, v5, v2, s1.pureWhite, v10 * 1.2)
		fn5(v4 - v2 * 2, v5, v2, s1.prismViolet, v10 * 0.65)
		fn5(v4 + v2 * 2, v5, v2, s1.crystalGleam, v10 * 0.85)
		fn5(v4, v5 - v2 * 2, v2, s1.crystalGleam, v10 * 0.75)
		fn5(v4, v5 + v2 * 2, v2, s1.prismPink, v10 * 0.65)
		fn5(v4 - v8 * v2 * 2, v5 - v9 * v2 * 2, v2, s1.crystalMid, v10 * 0.7)
	end

	love.graphics.pop()
end

return M
