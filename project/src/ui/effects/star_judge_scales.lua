-- Submodule: src.ui.effects.star_judge_scales

local M = {}
local s1 = 0.95
local s2 = 0.44
local s3 = 0.18
local s4 = 0.64
local s5 = 1.7000000000000002

local function fn1(a1)
	a1 = math.max(0, math.min(1, a1))

	return a1 * a1 * (3 - 2 * a1)
end

local function fn2(a1)
	if a1 <= 0 or a1 >= 1 then
		return 0
	end

	return math.sin(a1 * math.pi)^2
end

function M.lightEnvelope(a1)
	if a1 < 0 or a1 >= 0.56 then
		return 0
	end

	return fn1(a1 / 0.08) * (1 - fn1((a1 - 0.2) / 0.36))
end

function M.lightSpread(a1)
	return 1 - (1 - math.max(0, math.min(1, (a1 - 0.035) / 0.4)))^2
end

function M.flightStretch(self)
	local starJudgeScaleState = self and self._starJudgeScaleState

	if not starJudgeScaleState then
		return 1, 1
	end

	local elapsed = starJudgeScaleState.t or 0
	local v1 = 0.085 * fn2(elapsed / 0.18) - 0.095 * fn2((elapsed - 0.15) / 0.45)
	local v2 = elapsed - 0.6

	if v2 > 0 then
		v1 = v1 + 0.018 * math.sin(v2 * 24) * math.exp(-v2 * 8) * fn1(v2 / 0.06) * (1 - fn1((v2 - 0.25) / 0.1))
	end

	local v3 = v1 + 0.045 * fn2((elapsed - 2.39) / 0.25)

	return 1 + v3, 1 / (1 + v3)
end

function M.casterTransform(a1, a2, a3, a4, a5, a6, a7, a8)
	local v1, v2 = M.flightStretch(a1)
	local idle = a2 and a2.bounds and a2.bounds.idle and a2.bounds.idle[1]
	local v3 = a2 and require("src.ui.widgets").sprite_anchor.idleFootX(a2) or idle and idle.x + idle.w * 0.5 or a7
	local v4 = idle and idle.y + idle.h or a2 and a2.frameH or a8

	return a3 + (v3 - a7) * a5 * (1 - v1), a4 + (v4 - a8) * a6 * (1 - v2), a5 * v1, a6 * v2
end

function M.markers(self, a1, a2)
	local imageData = self and self.imageData

	if not imageData then
		return {}
	end

	local starJudgeScaleMarkerCache = self._starJudgeScaleMarkerCache

	if not starJudgeScaleMarkerCache or starJudgeScaleMarkerCache.data ~= imageData then
		starJudgeScaleMarkerCache = {
			data = imageData
		}
		self._starJudgeScaleMarkerCache = starJudgeScaleMarkerCache
	end

	local v1 = a1 .. ":" .. a2

	if starJudgeScaleMarkerCache[v1] then
		return starJudgeScaleMarkerCache[v1]
	end

	local list = {}

	starJudgeScaleMarkerCache[v1] = list

	local quads = self.quads and self.quads[a1] and self.quads[a1][a2]

	if not quads then
		return list
	end

	local qx, qy, qw, qh = quads:getViewport()
	local v2 = {}
	local seen = {}

	for i = 0, qh - 1 do
		for j = 0, qw - 1 do
			local pxR, pxG, pxB, pxA = imageData:getPixel(qx + j, qy + i)
			local v3, v4, v5 = math.floor(pxR * 255 + 0.5), math.floor(pxG * 255 + 0.5), math.floor(pxB * 255 + 0.5)

			if pxA > 0 and v3 == v4 and v3 == v5 and (v3 == 252 or v3 == 244) then
				v2[i * qw + j] = {
					x = j,
					y = i,
					tone = v3
				}
			end
		end
	end

	for k = 0, qh - 1 do
		for i2 = 0, qw - 1 do
			local v6 = k * qw + i2

			if v2[v6] and not seen[v6] then
				local v7 = {
					v2[v6]
				}
				local v8 = 1
				local v9 = 0
				local v10 = 0

				seen[v6] = true

				while v7[v8] do
					local v11 = v7[v8]

					v8 = v8 + 1
					v9, v10 = v9 + v11.x, v10 + v11.y

					for i3, item in ipairs({
						{
							-1,
							0
						},
						{
							1,
							0
						},
						{
							0,
							-1
						},
						{
							0,
							1
						}
					}) do
						local v12 = v11.x + item[1]
						local v13 = v11.y + item[2]
						local v14 = v13 * qw + v12
						local v15 = v2[v14]

						if v12 >= 0 and v12 < qw and v13 >= 0 and v13 < qh and v15 and not seen[v14] and v15.tone == v11.tone then
							seen[v14] = true
							v7[#v7 + 1] = v15
						end
					end
				end

				local v16, v17 = v9 / #v7, v10 / #v7
				local v18 = v7[1]
				local huge = math.huge

				for i4, item2 in ipairs(v7) do
					local v19 = (item2.x - v16)^2 + (item2.y - v17)^2

					if v19 < huge then
						v18, huge = item2, v19
					end
				end

				list[#list + 1] = {
					x = v18.x + 0.5,
					y = v18.y + 0.5,
					tone = v18.tone
				}
			end
		end
	end

	return list
end

local function fn3(lg, a1, a2, a3, tip, a4)
	lg.rectangle("fill", math.floor(a1 + 0.5), math.floor(a2 + 0.5), a3 * a4, tip * a4)
end

local function fn4(lg, a1, a2, a3, a4)
	fn3(lg, a1 - a3 * a4, a2, a3 * 2 + 1, 1, a4)
	fn3(lg, a1, a2 - a3 * a4, 1, a3 * 2 + 1, a4)
end

local function fn5(bf, a1)
	local allySize32 = bf.ui and bf.ui.battle and bf.ui.battle.allySize32 or 32
	local v1
	local v2
	local v3
	local v4

	if bf.entitySpriteBoundsWorld then
		v1, v2, v3, v4 = bf:entitySpriteBoundsWorld(a1, allySize32, true)
	end

	local v5

	v5, v4 = v3 or allySize32 * 0.6, v4 or allySize32 * 0.8

	local v6

	v6, v2 = v1 or (a1.x or 0) - v5 * 0.5, v2 or (a1.y or 0) - v4 * 0.5

	local gSlotBattleSpriteAirLift = rawget(_G, "__slotBattleSpriteAirLift")

	if type(gSlotBattleSpriteAirLift) == "function" then
		v2 = v2 - gSlotBattleSpriteAirLift(a1, allySize32)
	end

	return v6 + v5 * 0.5, v2, v5, v4, math.max(1, math.floor(allySize32 / 32 + 0.5))
end

function M.beamPose(bf, top, a1, a2, a3)
	local v1 = math.min((bf.area and bf.area.y or top - 72 * a2) - 8 * a2, top - 40 * a2)
	local v2 = top + a1 * 0.5
	local v3 = math.max(0, math.min(1, (a3 + s2) / s2))
	local v4 = v1 + (v2 - v1) * v3 * v3
	local v5 = v1
	local alpha = fn1(v3 / 0.2)

	if a3 >= 0 then
		local v6 = fn1((a3 - s3) / s4)

		v5 = v1 + (v2 - v1) * v6
		alpha = 1 - v6
	end

	return {
		sky = v1,
		tip = v4,
		tail = v5,
		alpha = alpha,
		impactY = v2
	}
end

local function fn6(lg, bf, a1, top, a2, a3, a4, a5)
	if a4 < -s2 or a4 >= s3 + s4 then
		return
	end

	local v1 = M.beamPose(bf, top, a2, a3, a4)
	local v2 = v1.tip - v1.tail

	if v2 < 0.1 or v1.alpha <= 0 then
		return
	end

	local v3 = a4 < 0 and fn1((a4 + 0.1) / 0.1) or 1 - fn1(a4 / 0.24)
	local v4 = a4 >= 0 and 1 - fn1(a4 / 0.12) or 0

	if a5 then
		v4 = v4 * 0.35
	end

	for i = v1.tail, v1.tip, a3 * 2 do
		local v5 = (i - v1.tail) / math.max(a3, v2)
		local v6 = v1.alpha * fn1(v5 / 0.22) * (1 - fn1((v5 - 0.82) / 0.18) * 0.35)
		local v7 = math.floor(5 + 7 * math.sin(v5 * math.pi * 0.5) + v3 * 8 + v4 * 6 + 0.5)
		local tip = math.min(a3 * 2, v1.tip - i) / a3

		lg.setColor(0.67, 0.43, 1, v6 * (0.16 + v3 * 0.13))
		fn3(lg, a1 - v7 * a3 * 0.5, i, v7, tip, a3)

		local v8 = 5 + math.floor(v3 * 4 + v4 * 4 + 0.5)

		if a5 then
			lg.setColor(0.72, 0.55, 1, v6 * 0.72)
		else
			lg.setColor(1, 0.81, 0.36, v6 * 0.72)
		end

		fn3(lg, a1 - v8 * a3 * 0.5, i, v8, tip, a3)

		local v9 = 2 + math.floor(v3 * 2 + v4 * 3 + 0.5)

		lg.setColor(1, 0.98, 1, v6 * 0.95)
		fn3(lg, a1 - v9 * a3 * 0.5, i, v9, tip, a3)
	end

	local v10 = v1.alpha * (a4 < 0 and 1 or 1 - fn1(a4 / 0.26))

	lg.setColor(1, 0.96, 0.73, v10)
	fn4(lg, a1, v1.tip, 3 + math.floor(v3 * 3), a3)

	if v3 > 0 then
		for j = 1, 12 do
			local v11 = v3 * (1 - j / 13)^2

			if not a5 then
				lg.setColor(1, 0.88, 0.52, v11 * 0.8)
			else
				lg.setColor(0.79, 0.62, 1, v11 * 0.8)
			end

			fn3(lg, a1 - j * a3, v1.tip, 1, 1, a3)
			fn3(lg, a1 + j * a3, v1.tip, 1, 1, a3)
		end
	end

	for k = 1, 7 do
		local v12 = (a4 * 1.9 + k * 0.618) % 1
		local v13 = v1.alpha * math.sin(v12 * math.pi)^2

		lg.setColor(1, 0.89, 0.55, v13 * 0.65)
		fn3(lg, a1 + math.sin(k * 2.399) * 3 * a3, v1.tail + v2 * v12, 1, 1, a3)
	end
end

function M.emitVerdict(bf, target, a1, owner)
	local starJudgeVerdicts = bf._starJudgeVerdicts or {}

	bf._starJudgeVerdicts = starJudgeVerdicts

	if #starJudgeVerdicts >= 24 then
		table.remove(starJudgeVerdicts, 1)
	end

	local v1, v2, weight, v3, v4 = fn5(bf, target)

	starJudgeVerdicts[#starJudgeVerdicts + 1] = {
		fresh = true,
		t = 0,
		target = target,
		weakness = a1 == true,
		x = v1,
		top = v2,
		w = weight,
		h = v3,
		p = v4,
		owner = owner
	}
end

function M.update(self, dt)
	local starJudgeVerdicts = self and self._starJudgeVerdicts

	if not starJudgeVerdicts then
		return
	end

	for i = #starJudgeVerdicts, 1, -1 do
		local starJudgeVerdict = starJudgeVerdicts[i]

		if not starJudgeVerdict.fresh then
			starJudgeVerdict.t = starJudgeVerdict.t + math.max(0, dt or 0)
		else
			starJudgeVerdict.fresh = nil
		end

		if starJudgeVerdict.t >= s1 then
			table.remove(starJudgeVerdicts, i)
		end
	end

	if #starJudgeVerdicts == 0 then
		self._starJudgeVerdicts = nil
	end
end

function M.drawCaster(self, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10)
	local starJudgeScaleState = self and self._starJudgeScaleState

	if not starJudgeScaleState then
		return
	end

	if M.replaced and M.replaced(self) then
		return
	end

	local lg = love.graphics
	local v1 = math.max(1, math.abs(a7))

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("add", "alphamultiply")

	for i, item in ipairs({
		2,
		4,
		6
	}) do
		local v2 = starJudgeScaleState.t - (0.6 + (item - 1) * 0.22)

		if v2 >= 0 and v2 < 0.56 then
			for j, marker in ipairs(M.markers(a1, "attack2", item)) do
				local v3 = a4 + (marker.x - a8) * a6
				local v4 = a5 + (marker.y - a9) * a7
				local v5 = marker.tone == 244
				local v6 = 0.9 + 0.1 * math.sin(starJudgeScaleState.t * 8)
				local v7 = (a10 or 1) * v6 * M.lightEnvelope(v2)
				local v8 = v5 and 1 or M.lightSpread(v2)
				local v9 = v7

				for k = math.max(1, math.ceil(7 * v8)), 1, -1 do
					lg.setColor(0.69, 0.46, 1, v7 * 0.025)

					for i2 = -k, k do
						local v10 = k - math.abs(i2)

						fn3(lg, v3 - v10 * v1, v4 + i2 * v1, v10 * 2 + 1, 1, v1)
					end
				end

				if not v5 then
					local v11 = 2 + math.floor(17 * v8)

					for i3 = v11, 0, -1 do
						local v12 = 1 - fn1(i3 / (v11 + 1))
						local v13 = math.floor(2 * v12)

						lg.setColor(1, 0.82, 0.36, v7 * v12 * 0.9)
						fn3(lg, v3 + i3 * v1, v4 - v13 * v1, 1, v13 * 2 + 1, v1)
						fn3(lg, v3 - i3 * v1, v4 - v13 * v1, 1, v13 * 2 + 1, v1)
						fn3(lg, v3 - v13 * v1, v4 + i3 * v1, v13 * 2 + 1, 1, v1)
						fn3(lg, v3 - v13 * v1, v4 - i3 * v1, v13 * 2 + 1, 1, v1)
						lg.setColor(1, 0.98, 0.86, v7 * v12)
						fn3(lg, v3 + i3 * v1, v4, 1, 1, v1)
						fn3(lg, v3 - i3 * v1, v4, 1, 1, v1)
						fn3(lg, v3, v4 + i3 * v1, 1, 1, v1)
						fn3(lg, v3, v4 - i3 * v1, 1, 1, v1)
					end
				else
					lg.setColor(1, 0.78, 0.26, v9 * 0.85)
					fn4(lg, v3, v4, 12, v1)

					for i4 = 1, 22 do
						local v14 = i4 * 2.399963
						local v15 = (starJudgeScaleState.t * 2 + i4 * 0.618) % 1
						local v16 = (4 + v15 * 21) * v1
						local v17 = v3 + math.cos(v14) * v16
						local v18 = v4 + math.sin(v14) * v16 * 0.75

						lg.setColor(0.71, 0.48, 1, v7 * 0.65 * math.sin(v15 * math.pi)^2)
						fn3(lg, v17, v18, i4 % 4 == 0 and 2 or 1, 1, v1)

						if i4 % 4 == 0 then
							fn4(lg, v17, v18, 1, v1)
						end
					end
				end

				lg.setColor(1, 0.98, 0.79, v9)
				fn4(lg, v3, v4, v5 and 6 or 1 + math.floor(4 * v8), v1)
				lg.setColor(1, 1, 1, v9)
				lg.rectangle("fill", v3 - math.abs(a6) * 0.5, v4 - math.abs(a7) * 0.5, math.abs(a6), math.abs(a7))
			end
		end
	end

	if starJudgeScaleState.t < 0.78 or starJudgeScaleState.t >= 2.14 then
		local v19 = starJudgeScaleState.t < 0.78 and 1 - fn1((starJudgeScaleState.t - 0.6) / 0.18) or fn1((starJudgeScaleState.t - 2.14) / 0.1)
		local starJudgeScaleLift = math.min(1, (self._starJudgeScaleLift or 0) / 14) * (a10 or 1) * v19

		for i5 = 1, 10 do
			local v20 = (starJudgeScaleState.t * 1.1 + i5 * 0.618) % 1

			lg.setColor(0.82, 0.66, 1, starJudgeScaleLift * math.sin(v20 * math.pi)^2 * 0.6)
			fn3(lg, a4 + math.sin(i5 * 2.399) * 9 * v1, a5 + (14 - v20 * 22) * v1, 1, 1, v1)
		end
	end

	lg.pop()
end

function M.draw(bf)
	if not bf or not love or not love.graphics then
		return
	end

	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("add", "alphamultiply")

	for i, enemy in ipairs(bf.enemies or {}) do
		local starJudgeScaleState = enemy._starJudgeScaleState
		local v1 = M.replaced and M.replaced(enemy)

		if starJudgeScaleState and not starJudgeScaleState.released and enemy.alive and not enemy.dying and not v1 then
			if not starJudgeScaleState.lane and #starJudgeScaleState.targets == 0 then
				local v2, top, v3, v4, v5 = fn5(bf, enemy)

				fn6(lg, bf, v2, top, v4, v5, starJudgeScaleState.t - s5, true)
			end

			for j, target in ipairs(starJudgeScaleState.targets) do
				if target.alive and not target.dying then
					local v6, top2, v7, v8, v9 = fn5(bf, target)
					local v10 = math.min(1, starJudgeScaleState.t / 1.7)
					local v11 = fn1(starJudgeScaleState.t / 0.22) * (1 - fn1((starJudgeScaleState.t - 1.54) / 0.16))
					local v12 = top2 - (9 + 2 * math.sin(starJudgeScaleState.t * 4)) * v9

					lg.setColor(0.74, 0.53, 1, (0.35 + v10 * 0.4) * v11)
					fn4(lg, v6, v12, 2, v9)
					lg.setColor(1, 0.9, 0.48, (0.55 + v10 * 0.4) * v11)
					fn4(lg, v6, v12, 1, v9)

					for k = 1, 7 do
						local v13 = (starJudgeScaleState.t * 0.8 + k / 7) % 1

						lg.setColor(0.92, 0.76, 1, math.sin(v13 * math.pi)^2 * v10 * 0.55 * v11)
						fn3(lg, v6 + math.sin(k * 2.399) * v7 * 0.65, top2 + v8 * (1 - v13), 1, 1, v9)
					end

					fn6(lg, bf, v6, top2, v8, v9, starJudgeScaleState.t - s5)
				end
			end
		end

		local starJudgeVulnerable = enemy._starJudgeVulnerable

		if starJudgeVulnerable and enemy.alive and not enemy.dying and not v1 then
			local v14, v15, v16, v17, v18 = fn5(bf, enemy)
			local v19 = math.min(1, (starJudgeVulnerable.dur - starJudgeVulnerable.t) * 3)

			lg.setColor(0.94, 0.54, 1, v19 * 0.85)
			fn4(lg, v14 - 4 * v18, v15 - 7 * v18, 1, v18)
			fn4(lg, v14 + 4 * v18, v15 - 4 * v18, 1, v18)

			for i2 = 1, 5 do
				local v20 = (starJudgeVulnerable.t * 0.7 + i2 / 5) % 1

				fn3(lg, v14 + math.sin(i2 * 2.399) * v16 * 0.6, v15 + v20 * v17, 1, 1, v18)
			end
		end
	end

	local list = {}

	for i3, starJudgeVerdict in ipairs(bf._starJudgeVerdicts or {}) do
		if not starJudgeVerdict.owner or not M.replaced or not M.replaced(starJudgeVerdict.owner) then
			list[#list + 1] = starJudgeVerdict
		end
	end

	for i4, item in ipairs(list) do
		local v21 = item.x
		local top3 = item.top
		local v22 = item.w
		local v23 = item.h
		local v24 = item.p

		if not v21 then
			v21, top3, v22, v23, v24 = fn5(bf, item.target)
		end

		local v25 = math.min(1, item.t / s1)
		local v26 = (1 - v25)^1.25
		local v27 = top3 + v23 * 0.5

		fn6(lg, bf, v21, top3, v23, v24, item.t, item.weakness)

		if not item.weakness and item.t < 0.2 then
			local v28 = 1 - fn1(item.t / 0.2)
			local v29 = 10 + math.floor(16 * fn1(item.t / 0.1))

			for i5 = v29, 0, -1 do
				local v30 = 1 - fn1(i5 / (v29 + 1))
				local v31 = math.floor(3 * v30)

				lg.setColor(1, 0.83, 0.39, v28 * v30 * 0.9)
				fn3(lg, v21 + i5 * v24, v27 - v31 * v24, 1, v31 * 2 + 1, v24)
				fn3(lg, v21 - i5 * v24, v27 - v31 * v24, 1, v31 * 2 + 1, v24)
				lg.setColor(1, 1, 0.92, v28 * v30)
				fn3(lg, v21 + i5 * v24, v27 - v24, 1, 3, v24)
				fn3(lg, v21 - i5 * v24, v27 - v24, 1, 3, v24)
			end
		end

		if item.t < 0.48 then
			local v32 = 1 - fn1((item.t - 0.08) / 0.4)

			if not item.weakness then
				lg.setColor(1, 0.91, 0.61, v26 * v32)
			else
				lg.setColor(0.82, 0.63, 1, v26 * v32)
			end

			fn4(lg, v21, v27, math.max(1, 6 - math.floor(item.t / 0.07)), v24)
			lg.setColor(1, 1, 0.93, v26 * v32)
			fn4(lg, v21, v27, 2, v24)
		end

		for i6 = 1, 30 do
			local v33 = i6 * 2.399963
			local v34 = (1 - (1 - v25)^3) * math.max(v22 * 1.1, 20 * v24) * (0.65 + i6 % 5 * 0.13)
			local v35 = v21 + math.cos(v33) * v34
			local v36 = v27 + math.sin(v33) * v34 * 0.7 - v25 * (1 - v25) * v23

			if not item.weakness and i6 % 3 ~= 0 then
				lg.setColor(1, 0.85, 0.4, v26)
			else
				lg.setColor(0.83, 0.56, 1, v26)
			end

			fn3(lg, v35, v36, i6 % 4 == 0 and 2 or 1, 1, v24)

			if i6 % 5 == 0 then
				lg.setColor(1, 0.91, 0.66, v26 * (1 - fn1((item.t - 0.25) / 0.4)))
				fn4(lg, v35, v36, 1, v24)
			end
		end
	end

	lg.pop()
end

return M
