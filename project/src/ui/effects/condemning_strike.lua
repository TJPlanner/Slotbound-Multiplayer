-- Submodule: src.ui.effects.condemning_strike

local M = {}
local s1 = 0.56
local s2 = 0.9764705882352941
local s3 = 0.9725490196078431
local s4 = 0.9725490196078431
local s5 = {
	{
		-2.8,
		10,
		0.8
	},
	{
		-1.9,
		7,
		1.1
	},
	{
		-0.65,
		12,
		0.75
	},
	{
		0.3,
		11,
		0.95
	},
	{
		1.2,
		13,
		1.05
	},
	{
		2.3,
		9,
		0.85
	}
}

local function fn1(a1, cosA, a2, a3, a4, a5, a6)
	for i = 1, 9 do
		local v1 = 1 - (i - 1) / 10
		local list = {}

		for j = 0, 15 do
			local v2 = j * math.pi / 8
			local v3 = 1 + 0.08 * math.sin(v2 * 3 + a6) + 0.05 * math.cos(v2 * 5 - a6)

			list[#list + 1] = cosA + math.cos(v2) * a3 * v1 * v3
			list[#list + 1] = a2 + math.sin(v2) * a4 * v1 * v3
		end

		a1.setColor(s2, s3, s4, a5 * (0.045 + 0.1 * (i / 9)^2))
		a1.polygon("fill", unpack(list))
	end
end

local s6 = {
	{
		{
			0,
			0
		},
		{
			11,
			2
		},
		{
			19,
			6
		}
	},
	{
		{
			0,
			0
		},
		{
			-11,
			-2
		},
		{
			-19,
			-6
		}
	},
	{
		{
			0,
			0
		},
		{
			-7,
			2
		},
		{
			-15,
			6
		}
	}
}

function M.crackState(impactT)
	if impactT < 0 or impactT >= 2.2 then
		return 0, 0
	end

	if impactT < 0.16 then
		return 0.06 + 0.94 * (1 - (1 - impactT / 0.16)^2), 0.65 + 0.35 * impactT / 0.16
	end

	if impactT < 0.7 then
		return 1, 1
	end

	local v1 = (impactT - 0.7) / 1.5
	local v2 = v1 * v1 * (3 - 2 * v1)

	return 1 - v2, 1 - v2
end

local s7

local function fn2()
	local list = {}
	local v1 = {}

	local function fn4(a1, a2)
		local v17 = a1 .. ":" .. a2

		if v1[v17] then
			return
		end

		local v18 = {
			x = a1,
			y = a2
		}

		v1[v17] = v18
		list[#list + 1] = v18
	end

	for i, item in ipairs(s6) do
		local v2
		local v3

		for j = 1, #item - 1 do
			local v4 = item[j][1] * 1.2
			local v5 = item[j][2] * 1.2 * 0.48
			local v6 = (item[j + 1][1] - item[j][1]) * 1.2
			local v7 = (item[j + 1][2] - item[j][2]) * 1.2 * 0.48
			local v8 = math.max(1, math.ceil(math.max(math.abs(v6), math.abs(v7))))

			for k = 0, v8 do
				local v9 = math.floor(v4 + v6 * k / v8 + 0.5)
				local v10 = math.floor(v5 + v7 * k / v8 + 0.5)

				if v2 and v9 ~= v2 and v10 ~= v3 then
					fn4(v9, v3)
				end

				fn4(v9, v10)

				v2, v3 = v9, v10
			end
		end
	end

	local v11 = v1["0:0"]

	v11.distance = 0

	local v12 = {
		v11
	}
	local v13 = 1
	local v14 = 0

	while v13 <= #v12 do
		local v15 = v12[v13]

		v13 = v13 + 1

		for i2, item2 in ipairs({
			{
				1,
				0
			},
			{
				-1,
				0
			},
			{
				0,
				1
			},
			{
				0,
				-1
			}
		}) do
			local v16 = v1[v15.x + item2[1] .. ":" .. v15.y + item2[2]]

			if v16 and not v16.distance then
				v16.distance = v15.distance + 1
				v14 = math.max(v14, v16.distance)
				v12[#v12 + 1] = v16
			end
		end
	end

	return {
		cells = v12,
		maxDistance = v14
	}
end

function M.crackPixels(impactT)
	local v1 = M.crackState(impactT)

	if v1 <= 0 then
		return {}
	end

	s7 = s7 or fn2()

	local v2 = v1 * (s7.maxDistance + 1)
	local list = {}

	for i, cell in ipairs(s7.cells) do
		local distance = math.max(0, math.min(1, v2 - cell.distance))

		if distance > 0 then
			list[#list + 1] = {
				x = cell.x,
				y = cell.y,
				alpha = distance
			}
		end
	end

	return list
end

local function fn3(a1, impactT, prevA)
	local v1 = {}
	local list = {}

	for i, crackPixel in ipairs(M.crackPixels(impactT)) do
		if not v1[crackPixel.y] then
			v1[crackPixel.y] = {}
			list[#list + 1] = crackPixel.y
		end

		v1[crackPixel.y][#v1[crackPixel.y] + 1] = crackPixel
	end

	table.sort(list)

	for j, item in ipairs(list) do
		if a1.beginPart then
			a1.beginPart(item, true)
		end

		a1.setBlendMode("alpha", "alphamultiply")

		for k, item2 in ipairs(v1[item]) do
			local v2 = item2.x

			a1.setColor(0.18823529411764706, 0.11764705882352941, 0.054901960784313725, prevA * item2.alpha)
			a1.polygon("fill", v2 - 0.5, item - 0.5, v2 + 0.5, item - 0.5, v2 + 0.5, item + 0.5, v2 - 0.5, item + 0.5)
		end
	end

	a1.setBlendMode("add", "alphamultiply")
end

function M.marker(subclassKey, a1)
	if not subclassKey or not subclassKey.imageData then
		return nil
	end

	if subclassKey._condemningStrikeMarker ~= nil then
		return subclassKey._condemningStrikeMarker or nil
	end

	local attack3 = subclassKey.quads and subclassKey.quads.attack3 and subclassKey.quads.attack3[5]

	if not attack3 then
		return nil
	end

	local qx, qy, qw, qh = attack3:getViewport()
	local v1 = 0
	local v2 = 0
	local v3 = 0

	for i = 0, qh - 1 do
		for j = 0, qw - 1 do
			local pxR, pxG, pxB, pxA = subclassKey.imageData:getPixel(qx + j, qy + i)

			if pxA > 0 and math.floor(pxR * 255 + 0.5) == 249 and math.floor(pxG * 255 + 0.5) == 248 and math.floor(pxB * 255 + 0.5) == 248 then
				v1, v2, v3 = v1 + 1, v2 + j + 0.5, v3 + i + 0.5
			end
		end
	end

	subclassKey._condemningStrikeMarker = v1 > 0 and {
		x = v2 / v1,
		y = v3 / v1
	} or false

	return subclassKey._condemningStrikeMarker or nil
end

function M.anchor(subclassKey, a1, a2, a3, a4, scale, a5, a6, a7)
	local v1 = M.marker(subclassKey, a7)

	if not v1 then
		return nil
	end

	local v2 = (v1.x - (a5 or 0)) * (a4 or 1)
	local v3 = (v1.y - (a6 or 0)) * (scale or 1)
	local cosA = math.cos(a3 or 0)
	local sinA = math.sin(a3 or 0)

	return a1 + v2 * cosA - v3 * sinA, a2 + v2 * sinA + v3 * cosA
end

function M.draw(unit, subclassKey, a1, a2, a3, a4, scale, a5, a6, a7)
	local judgmentAfterglow = unit and unit.skill and (unit.skill.condemningCast or unit._judgmentAfterglow)

	if not unit or not unit.alive or unit.dying or not judgmentAfterglow or not judgmentAfterglow.impactT then
		return
	end

	local impactT = judgmentAfterglow.impactT

	if impactT < 0 or impactT >= (unit.skill.kind == "JudgmentsRadiance" and 2.2 or s1) then
		return
	end

	local v1, v2 = M.anchor(subclassKey, a1, a2, a3, a4, scale, a5, a6, unit.skill.kind)

	if not v1 then
		return
	end

	local v3 = a7 or love.graphics
	local prevR, prevG, prevB, prevA = v3.getColor()
	local v4 = math.max(0.1, math.abs(a4 or 1))
	local v5 = impactT / s1
	local v6 = unit.skill.kind == "JudgmentsRadiance"

	v3.push("all")
	v3.setShader()
	v3.setBlendMode("add", "alphamultiply")
	v3.translate(v1, v2)
	v3.scale(v4, v4)

	if v6 then
		fn3(v3, impactT, prevA)
	end

	if impactT >= s1 then
		v3.pop()

		return
	end

	if v3.beginPart then
		v3.beginPart(0)
	end

	local v7 = math.max(0, 1 - impactT / 0.19)

	if v7 > 0 then
		fn1(v3, 0, -0.8, 8 * (0.7 + 0.3 * v7), 5.2, prevA * v7, 1)
		fn1(v3, 0, -0.5, 3.5, 2.7, prevA * v7 * (v6 and 1.35 or 1), 0)
	end

	for i = 1, v6 and 2 or 1 do
		local v8 = impactT - (i - 1) * 0.075

		if v8 >= 0 and v8 < 0.46 then
			local v9 = v8 / 0.46
			local v10
			local v11 = v6 and 0.06 or 0.1

			if not (v9 < v11) then
				local v12 = (v9 - v11) / (1 - v11)

				v10 = 1 - (1 - v12)^3 * (1 + 3 * v12)
			else
				v10 = -0.025 * math.sin(v9 / v11 * math.pi)
			end

			local v13 = (4.5 + 18 * v10) * (i == 1 and 1 or 0.74)
			local v14 = 2.6 * (1 + 0.28 * math.sin(v9 * math.pi)) * (1 - 0.4 * v9) * (i == 1 and 1 or 0.55)
			local v15 = 0.28
			local v16 = math.max(0, (v9 - v15) / (1 - v15))
			local v17 = 1 - v16 * v16 * (3 - 2 * v16)

			for j = 0, 31 do
				local v18 = j * math.pi / 16
				local v19 = (j + 1) * math.pi / 16
				local v20 = (v18 + v19) * 0.5
				local v21 = (math.sin(v20) + 1) * 0.5

				if v3.beginPart then
					v3.beginPart(math.sin(v20) * v13 * 0.48)
				end

				for k = 1, 8 do
					local v22 = 1.6 - (k - 1) * 0.4
					local v23 = v13 + v14 * v22
					local v24 = math.max(0, v13 + v14 * (v22 - 0.4))
					local v25 = math.exp(-(v22 - 0.2)^2 * 2)

					v3.setColor(s2, s3, s4, prevA * (i == 1 and 0.72 or 0.52) * v17 * v25 * (0.55 + 0.45 * v21))
					v3.polygon("fill", math.cos(v18) * v23, math.sin(v18) * v23 * 0.48, math.cos(v19) * v23, math.sin(v19) * v23 * 0.48, math.cos(v19) * v24, math.sin(v19) * v24 * 0.48, math.cos(v18) * v24, math.sin(v18) * v24 * 0.48)
				end
			end
		end
	end

	local v26 = 1 - (1 - v5)^(v6 and 5 or 3)

	for i2, item in ipairs(s5) do
		local v27 = item[1]
		local v28 = item[2] * 1.25
		local v29 = item[3]
		local cosA = math.cos(v27) * v28 * v26
		local sinA = math.sin(v27) * v28 * v26 * 0.48
		local v30 = (1.5 + i2 % 3) * math.sin(v5 * math.pi)
		local v31 = (2.75 + 2.25 * math.sin(v5 * math.pi)) * v29
		local v32 = prevA * (0.65 + 0.35 * math.min(1, v5 / 0.12)) * (1 - v5)^1.6

		if v3.beginPart then
			v3.beginPart(sinA)
		end

		fn1(v3, cosA, sinA - v30, v31, v31 * 0.72, v32, i2 * 0.8)
	end

	for i3 = 1, 14 do
		local v33 = i3 * 2.39996
		local v34 = (6 + i3 * 7 % 9) * v26 * 1.25
		local cosA2 = math.cos(v33) * v34
		local sinA2 = math.sin(v33) * v34 * 0.48
		local v35 = sinA2 - (3 + i3 % 4) * math.sin(math.pi * v5)
		local v36 = (0.56 + i3 % 3 * 0.21) * (1 - 0.55 * v5)
		local v37 = prevA * math.min(1, 0.4 + v5 * 8) * (1 - v5)^1.5

		if v3.beginPart then
			v3.beginPart(sinA2)
		end

		fn1(v3, cosA2, v35, v36 * 2.2, v36 * 2, v37 * 0.65, v33)
		v3.setColor(s2, s3, s4, v37 * 0.8)
		v3.polygon("fill", cosA2 - v36, v35 - v36 * 0.25, cosA2 - v36 * 0.25, v35 - v36, cosA2 + v36 * 0.8, v35 - v36 * 0.4, cosA2 + v36 * 0.65, v35 + v36 * 0.65, cosA2 - v36 * 0.5, v35 + v36 * 0.8)
	end

	if v6 then
		for i4 = 1, 22 do
			local v38 = impactT

			if v38 >= 0 then
				local v39 = math.min(1, 0.06 + 0.94 * v38 / 0.48)
				local v40 = i4 * 2.39996 + 0.3
				local v41 = (9 + i4 % 8) * (1 - (1 - v39)^3)
				local cosA3 = math.cos(v40) * v41
				local sinA3 = math.sin(v40) * v41 * 0.48
				local v42

				if not (v39 < 0.72) then
					local v43 = (v39 - 0.72) / 0.28

					v42 = 7.2 * v43 * (1 - v43)
				else
					local v44 = v39 / 0.72

					v42 = (6 + i4 % 6) * 4 * v44 * (1 - v44)
				end

				local v45 = sinA3 - v42
				local v46 = (0.65 + i4 % 3 * 0.22) * (1 - 0.35 * v39)
				local v47 = i4 * 0.8 + v39 * (i4 % 2 == 0 and 7 or -7)
				local cosA4 = math.cos(v47)
				local sinA4 = math.sin(v47)
				local v48 = math.max(0, math.sin(v38 * 36 + i4 * 1.3))^6
				local v49 = prevA * (1 - v39)^0.7

				if v3.beginPart then
					v3.beginPart(sinA3)
				end

				fn1(v3, cosA3, v45, v46 * (2.1 + v48), v46 * (1.8 + v48), v49 * (0.65 + 0.35 * v48), v40)
				v3.setColor(s2, s3, s4, v49 * (0.8 + 0.2 * v48))
				v3.polygon("fill", cosA3 + cosA4 * v46, v45 + sinA4 * v46, cosA3 - sinA4 * v46 * 0.7, v45 + cosA4 * v46 * 0.7, cosA3 - cosA4 * v46, v45 - sinA4 * v46, cosA3 + sinA4 * v46 * 0.7, v45 - cosA4 * v46 * 0.7)
			end
		end
	end

	v3.pop()
end

function M.appendDepthEntries(bf, a1, a2, a3, a4, fn)
	for i, unit in ipairs(bf.allies or {}) do
		local judgmentAfterglow = unit.skill and (unit.skill.kind == "CondemningStrike" or unit.skill.kind == "JudgmentsRadiance") and (unit.skill.condemningCast or unit._judgmentAfterglow)

		if unit.alive and not unit.dying and not unit._venomMawSwallowed and judgmentAfterglow and judgmentAfterglow.impactT and judgmentAfterglow.impactT >= 0 and judgmentAfterglow.impactT < (unit.skill.kind == "JudgmentsRadiance" and 2.2 or s1) then
			local units = a3 and a3.units or {}
			local subclassKey = units[unit.subclassKey] or units[unit.subclassName] or units[unit.subclass] or bf.getUnitAssetForAlly and bf:getUnitAssetForAlly(unit)

			if M.marker(subclassKey, unit.skill.kind) then
				if not judgmentAfterglow.glowOrigin then
					local scale = a4 / (subclassKey.frameH or 32)
					local v1 = math.floor(unit.x - a4 / 2)
					local v2 = math.floor(unit.y - a4 / 2)

					if unit.hitShake and unit.hitShake.t and unit.hitShake.dur then
						local dur = math.max(0, math.min(1, unit.hitShake.t / unit.hitShake.dur))

						v1 = v1 + math.floor((unit.hitShake.amp or 2) * (1 - dur) + 0.5) * (math.floor(unit.hitShake.t * 60) % 2 == 0 and -1 or 1)
					end

					local v3 = 0
					local v4 = 0
					local v5 = scale

					if unit.facing == -1 then
						v3, v4 = (subclassKey.frameW or 32) / 2, (subclassKey.frameH or 32) / 2
						v1, v2 = v1 + v3 * scale, v2 + v4 * scale
						v5 = -scale
					end

					local v6, v7 = M.anchor(subclassKey, v1, v2 - (unit._jumpYOffset or 0), 0, v5, scale, v3, v4, unit.skill.kind)

					judgmentAfterglow.glowOrigin = {
						x = v6,
						y = v7,
						scale = scale,
						depth = v7 - a4 / 2
					}
				end

				local glowOrigin = judgmentAfterglow.glowOrigin
				local glowParts = judgmentAfterglow.glowParts or {}

				judgmentAfterglow.glowParts = glowParts

				local count = 0
				local v8
				local v9
				local v10 = s2
				local v11 = s3
				local v12 = s4
				local v13 = "add"
				local v14 = {
					getColor = function()
						return 1, 1, 1, 1
					end,
					push = function()
						return
					end,
					pop = function()
						return
					end,
					setShader = function()
						return
					end,
					setBlendMode = function()
						return
					end,
					translate = function()
						return
					end,
					scale = function()
						return
					end,
					setBlendMode = function(a5)
						v13 = a5
					end,
					beginPart = function(a5, a6)
						count = count + 1
						v8 = glowParts[count] or {
							commands = {}
						}
						glowParts[count] = v8
						v8.x, v8.y, v8.scale = glowOrigin.x, glowOrigin.y, glowOrigin.scale
						v8.depthY = glowOrigin.depth + a5 * glowOrigin.scale
						v8.groundY = glowOrigin.y + a5 * glowOrigin.scale

						local effectTarget = judgmentAfterglow.effectTarget or judgmentAfterglow.target

						v8.occlusionTarget = effectTarget and (effectTarget.isBoss or effectTarget.isFinalBoss or effectTarget.finalBoss) and a5 >= 0 and not a6 and effectTarget or nil
						v8.frontDepthOffset = math.max(0, a5 * glowOrigin.scale)
						v8.used = 0
						a2 = a2 + 1

						fn(bf, a1, a2, v8.depthY, "condemning_glow", v8)
					end,
					setColor = function(a5, a6, a7, a8)
						v10, v11, v12, v9 = a5, a6, a7, a8
					end,
					polygon = function(a5, ...)
						v8.used = v8.used + 1

						local used = v8.commands[v8.used] or {}

						v8.commands[v8.used] = used
						used.alpha = v9
						used.r, used.g, used.b, used.blend = v10, v11, v12, v13

						local vertices = used.vertices or {}

						used.vertices = vertices

						local v15 = select("#", ...)

						for j = 1, v15 do
							vertices[j] = select(j, ...)
						end

						for k = #vertices, v15 + 1, -1 do
							vertices[k] = nil
						end
					end
				}

				M.draw(unit, subclassKey, 0, 0, 0, 1, 1, 0, 0, v14)
			end
		end
	end

	return a2
end

function M.drawDepthPart(self)
	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("add", "alphamultiply")
	lg.translate(self.x, self.y)
	lg.scale(self.scale, self.scale)

	for i = 1, self.used do
		local commands = self.commands[i]

		lg.setBlendMode(commands.blend or "add", "alphamultiply")
		lg.setColor(commands.r or s2, commands.g or s3, commands.b or s4, commands.alpha)
		lg.polygon("fill", unpack(commands.vertices))
	end

	lg.pop()
end

return M
