-- Submodule: src.ui.effects.star_judge_impact

local M = {}
local s1 = 0.48
local s2 = 0.28

function M.emit(self, a1, a2, radius, a3)
	local starJudgeImpacts = self._starJudgeImpacts or {}

	self._starJudgeImpacts = starJudgeImpacts

	if #starJudgeImpacts >= 12 then
		table.remove(starJudgeImpacts, 1)
	end

	starJudgeImpacts[#starJudgeImpacts + 1] = {
		fresh = true,
		t = 0,
		x = a1,
		y = a2,
		radius = radius,
		knockback = a3 == true
	}
end

function M.emitHit(self, target, a1, a2, a3, a4, a5)
	if not self or not target then
		return
	end

	local starJudgeHitSparks = self._starJudgeHitSparks or {}

	self._starJudgeHitSparks = starJudgeHitSparks

	if #starJudgeHitSparks >= 12 then
		table.remove(starJudgeHitSparks, 1)
	end

	a3, a4 = tonumber(a3) or -1, tonumber(a4) or 0

	if a3 * a3 + a4 * a4 < 0.001 then
		a3, a4 = -1, 0
	end

	starJudgeHitSparks[#starJudgeHitSparks + 1] = {
		fresh = true,
		t = 0,
		target = target,
		x = a1,
		y = a2,
		offsetX = a1 - (target.x or a1),
		offsetY = a2 - (target.y or a2),
		angle = math.atan2(a4, a3),
		knockback = a5 == true
	}
end

local function fn1(a1, a2, a3, dt)
	local v1 = a1[a2]

	if not v1 then
		return
	end

	for i = #v1, 1, -1 do
		local v2 = v1[i]

		if v2.fresh then
			v2.fresh = nil
		else
			v2.t = v2.t + dt
		end

		if a3 <= v2.t then
			table.remove(v1, i)
		end
	end

	if #v1 == 0 then
		a1[a2] = nil
	end
end

function M.update(a1, dt)
	if not a1 then
		return
	end

	dt = math.max(0, tonumber(dt) or 0)

	fn1(a1, "_starJudgeImpacts", s1, dt)
	fn1(a1, "_starJudgeHitSparks", s2, dt)
end

local function fn2(lg, a1, a2, a3, a4, a5)
	lg.rectangle("fill", math.floor(a1 / a5 + 0.5) * a5, math.floor(a2 / a5 + 0.5) * a5, a3 * a5, a4 * a5)
end

local function fn3(lg, a1, a2, a3, a4)
	fn2(lg, a1 - a4 * a3, a2, a4 * 2 + 1, 1, a3)
	fn2(lg, a1, a2 - a4 * a3, 1, a4 * 2 + 1, a3)

	if a4 > 1 then
		fn2(lg, a1 - a3, a2 - a3, 3, 3, a3)
	end
end

function M.draw(self)
	local starJudgeImpacts = self and self._starJudgeImpacts
	local starJudgeHitSparks = self and self._starJudgeHitSparks

	if not starJudgeImpacts and not starJudgeHitSparks or not love or not love.graphics then
		return
	end

	local lg = love.graphics
	local allySize32 = self.ui and self.ui.battle and self.ui.battle.allySize32 or 32
	local v1 = math.max(2, math.floor(allySize32 / 32 + 0.5))

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	for i, starJudgeImpact in ipairs(starJudgeImpacts or {}) do
		local v2 = math.min(5, math.floor(starJudgeImpact.t / 0.08))
		local v3 = v2 / 5
		local v4 = v2 < 3 and 1 or (6 - v2) / 4
		local radius = starJudgeImpact.knockback and starJudgeImpact.radius or starJudgeImpact.radius * 0.48
		local v5 = math.floor(starJudgeImpact.x / v1 + 0.5) * v1
		local v6 = math.floor(starJudgeImpact.y / v1 + 0.5) * v1

		if v2 < 3 then
			local v7 = (starJudgeImpact.knockback and 5 or 3) - v2

			lg.setColor(1, 0.91, 0.5, 0.9 - v2 * 0.14)
			fn3(lg, v5, v6, v1, v7)
			lg.setColor(1, 1, 0.92, 1)
			fn2(lg, v5, v6, 1, 1, v1)
		end

		local knockback = starJudgeImpact.knockback and 18 or 10

		for j = 1, knockback do
			local v8 = j * 2.399963 + j % 3 * 0.17
			local v9 = radius * (0.23 + v3 * 0.72) * (0.6 + j % 4 * 0.12)
			local v10 = v5 + math.cos(v8) * v9
			local v11 = v6 + math.sin(v8) * v9 - (1 - v3) * v3 * radius * 0.3

			if j % 3 ~= 0 then
				lg.setColor(1, 0.79, 0.28, v4)
			else
				lg.setColor(0.85, 0.52, 1, v4)
			end

			fn2(lg, v10, v11, v2 < 3 and 2 or 1, v2 < 2 and 2 or 1, v1)

			if j % 4 == 0 and v2 < 4 then
				lg.setColor(1, 0.97, 0.7, v4)
				fn3(lg, v10, v11, v1, 1)
			end
		end
	end

	local gSlotBattleSpriteAirLift = rawget(_G, "__slotBattleSpriteAirLift")

	for k, starJudgeHitSpark in ipairs(starJudgeHitSparks or {}) do
		local target = starJudgeHitSpark.target
		local v12 = target and target.x and target.x + starJudgeHitSpark.offsetX or starJudgeHitSpark.x
		local v13 = target and target.y and target.y + starJudgeHitSpark.offsetY or starJudgeHitSpark.y

		if target and type(gSlotBattleSpriteAirLift) == "function" then
			v13 = v13 - gSlotBattleSpriteAirLift(target, allySize32)
		end

		local v14 = math.min(5, math.floor(starJudgeHitSpark.t / 0.045))
		local v15 = (1 - math.min(1, starJudgeHitSpark.t / s2))^0.8

		if v14 < 3 then
			lg.setColor(1, 0.96, 0.76, v15)
			fn3(lg, v12, v13, v1, 4 - v14)
			lg.setColor(1, 1, 1, v15)
			fn3(lg, v12, v13, v1, v14 == 0 and 1 or 0)
		end

		local v16 = 1 - (1 - v14 / 5)^3

		for i2 = 1, 12 do
			local v17 = starJudgeHitSpark.angle + (i2 <= 8 and (i2 - 4.5) * 0.34 or i2 * 2.399963)
			local cosA = math.cos(v17)
			local sinA = math.sin(v17)
			local v18 = v1 * (3 + v16 * (6 + i2 % 4 * 1.5)) * (starJudgeHitSpark.knockback and 1.2 or 1)

			for i3 = v14 < 4 and (i2 % 3 == 0 and 2 or 1) or 0, 0, -1 do
				local v19 = v15 * (i3 == 0 and 1 or 0.3 / i3)

				if i2 % 3 == 0 then
					lg.setColor(0.85, 0.64, 1, v19)
				else
					lg.setColor(1, 0.83, 0.4, v19)
				end

				local v20 = math.max(v1, v18 - i3 * v1 * 2)

				fn2(lg, v12 + cosA * v20, v13 + sinA * v20 - v16 * v1 * (i2 % 3), i3 == 0 and v14 < 2 and 2 or 1, 1, v1)
			end
		end
	end

	lg.pop()
end

return M
