-- Submodule: src.ui.effects.victory_signal

local M = {}
local s1

local function fn1()
	if s1 then
		return s1
	end

	if not love.graphics or not love.image or not love.graphics.newImage then
		return nil
	end

	local ok, res = pcall(function()
		local v1 = 128
		local imgData = love.image.newImageData(v1, v1)

		for i = 0, v1 - 1 do
			local v2 = (i + 0.5) / v1 * 2 - 1

			for j = 0, v1 - 1 do
				local v3 = (j + 0.5) / v1 * 2 - 1
				local dist = math.sqrt(v3 * v3 + v2 * v2)
				local v4 = dist < 1 and math.exp(-(dist / 0.45)^2) or 0

				imgData:setPixel(j, i, 1, 1, 1, v4)
			end
		end

		local img = love.graphics.newImage(imgData)

		if imgData.release then
			pcall(imgData.release, imgData)
		end

		if img and img.setFilter then
			img:setFilter("linear", "linear")
		end

		return img
	end)

	if ok and res then
		s1 = res

		return s1
	end

	return nil
end

local s2

local function fn2()
	if s2 then
		return s2
	end

	if not love.graphics or not love.image or not love.graphics.newImage then
		return nil
	end

	local ok, res = pcall(function()
		local v1 = 128
		local imgData = love.image.newImageData(v1, v1)

		for i = 0, v1 - 1 do
			local v2 = (i + 0.5) / v1 * 2 - 1

			for j = 0, v1 - 1 do
				local v3 = (j + 0.5) / v1 * 2 - 1
				local dist = math.sqrt(v3 * v3 + v2 * v2)
				local v4 = math.abs(dist - 0.7)
				local v5 = v4 < 0.28 and math.exp(-(v4 / 0.08)^2) or 0

				imgData:setPixel(j, i, 1, 1, 1, v5)
			end
		end

		local img = love.graphics.newImage(imgData)

		if imgData.release then
			pcall(imgData.release, imgData)
		end

		if img and img.setFilter then
			img:setFilter("linear", "linear")
		end

		return img
	end)

	if ok and res then
		s2 = res

		return s2
	end

	return nil
end

local function fn3(lg, ...)
	if lg.line then
		lg.line(...)
	end
end

local function fn4(lg, a1, px, a2, a3, a4, a5, a6, a7)
	if lg.draw and a1 then
		lg.draw(a1, px, a2, a3, a4, a5, a6, a7)
	end
end

local function fn5(lg, a1, ...)
	if lg.polygon then
		lg.polygon(a1, ...)
	end
end

local s3 = {
	{
		size = 3.6,
		delay = 0.03,
		sway = 3.8,
		dy = -26,
		dx = -14,
		rotSpd = 3.8,
		swaySpd = 11,
		life = 0.72
	},
	{
		size = 4,
		delay = 0.07,
		sway = 4.2,
		dy = -28,
		dx = 16,
		rotSpd = -3.5,
		swaySpd = 13,
		life = 0.68
	},
	{
		size = 3.2,
		delay = 0.11,
		sway = 3.2,
		dy = -34,
		dx = -9,
		rotSpd = 4.5,
		swaySpd = 10,
		life = 0.64
	},
	{
		size = 3.5,
		delay = 0.14,
		sway = 3.4,
		dy = -32,
		dx = 11,
		rotSpd = -4,
		swaySpd = 12,
		life = 0.62
	},
	{
		size = 4.2,
		delay = 0.18,
		sway = 4.6,
		dy = -18,
		dx = -22,
		rotSpd = 3.2,
		swaySpd = 11,
		life = 0.58
	},
	{
		size = 3.8,
		delay = 0.22,
		sway = 4.4,
		dy = -20,
		dx = 24,
		rotSpd = -4.8,
		swaySpd = 14,
		life = 0.56
	},
	{
		size = 3,
		delay = 0.26,
		sway = 3,
		dy = -42,
		dx = -5,
		rotSpd = 5.5,
		swaySpd = 15,
		life = 0.52
	},
	{
		size = 3.4,
		delay = 0.3,
		sway = 3.2,
		dy = -38,
		dx = 7,
		rotSpd = -3.8,
		swaySpd = 13,
		life = 0.48
	}
}
local s4 = {
	{
		size = 1.6,
		delay = 0.02,
		vx = -7,
		vy = -38,
		life = 0.55
	},
	{
		size = 1.8,
		delay = 0.05,
		vx = 8,
		vy = -44,
		life = 0.6
	},
	{
		size = 1.4,
		delay = 0.09,
		vx = -16,
		vy = -32,
		life = 0.52
	},
	{
		size = 1.5,
		delay = 0.13,
		vx = 18,
		vy = -36,
		life = 0.58
	},
	{
		size = 2,
		delay = 0.17,
		vx = -3,
		vy = -50,
		life = 0.48
	},
	{
		size = 1.6,
		delay = 0.21,
		vx = 4,
		vy = -48,
		life = 0.5
	},
	{
		size = 1.3,
		delay = 0.25,
		vx = -11,
		vy = -28,
		life = 0.45
	},
	{
		size = 1.4,
		delay = 0.29,
		vx = 13,
		vy = -30,
		life = 0.46
	}
}

local function fn6(lg, a1, a2, a3, a4, a5, a6, a7)
	local cosA = math.cos(a3)
	local sinA = math.sin(a3)
	local v1 = a1 + cosA * a4
	local v2 = a2 + sinA * a4
	local v3 = a4 * 0.35
	local v4 = -sinA * a5
	local v5 = cosA * a5
	local v6 = a1 + cosA * v3 + v4
	local v7 = a2 + sinA * v3 + v5
	local v8 = a1 + cosA * v3 - v4
	local v9 = a2 + sinA * v3 - v5

	if a7 then
		lg.setColor(1, 0.86, 0.38, a6 * 0.7)
	else
		lg.setColor(1, 0.98, 0.94, a6 * 0.75)
	end

	fn5(lg, "fill", a1, a2, v6, v7, v1, v2, v8, v9)
	lg.setColor(1, 1, 1, a6 * 0.95)
	lg.setLineWidth(math.max(0.75, a5 * 0.25))
	fn3(lg, a1, a2, v1, v2)
end

local function fn7(lg, px, py, a1, dur, a2)
	local sinA = math.sin(math.min(1, dur / 0.26) * (math.pi * 0.5))
	local sinA2 = math.sin(math.min(1, dur / 0.45) * (math.pi * 0.5)) * 6 * a1
	local v1 = math.min(1, dur / 0.16) * math.max(0, math.min(1, (1 - dur) / 0.64))^1.3

	if v1 <= 0 then
		return
	end

	local v2 = py - sinA2
	local v3 = fn1()

	for i, item in ipairs({
		-1,
		1
	}) do
		local v4 = px + item * 2.5 * a1
		local v5 = v2 + 1 * a1
		local v6 = a2 and 8 or 6

		for j = 1, v6 do
			local v7 = (j - 1) / (v6 - 1)
			local v8 = -math.pi * 0.5 + item * (0.35 + v7 * 0.72) * sinA
			local v9 = (11 + v7 * 13.5) * a1 * (0.75 + 0.25 * sinA)
			local v10 = (1.8 + v7 * 0.9) * a1
			local v11 = v1 * (0.75 + (1 - v7) * 0.25)

			fn6(lg, v4, v5, v8, v9, v10, v11, j % 2 == 1)
		end

		local v12 = a2 and 4 or 3

		for k = 1, v12 do
			local v13 = (k - 1) / (v12 - 1)
			local v14 = -math.pi * 0.5 + item * (0.22 + v13 * 0.45) * sinA
			local v15 = (7.5 + v13 * 6.5) * a1 * sinA
			local v16 = (1.4 + v13 * 0.6) * a1

			fn6(lg, v4, v5, v14, v15, v16, v1 * 0.85, true)
		end
	end

	local v17 = (7 + (1 - (1 - dur)^2) * 5) * a1 / 28.8

	lg.setColor(1, 0.96, 0.82, v1 * 0.35)
	fn4(lg, v3, px, v2, 0, v17, v17, 64, 64)
end

local function fn8(lg, px, a1, a2, a3)
	local v1 = fn2()

	if not v1 then
		return
	end

	local sinA = math.sin(a3 * math.pi) * (1 - a3)^0.5 * 0.45

	if sinA <= 0.01 then
		return
	end

	local v2 = (6 + 22 * a3^0.6) * a2 / 44.8

	lg.setColor(1, 0.9, 0.32, sinA)
	fn4(lg, v1, px, a1, 0, v2, v2, 64, 64)
end

local function fn9(lg, a1, a2, sinA)
	if not lg or not lg.rectangle then
		return
	end

	local v1 = math.floor(a1 + 0.5)
	local v2 = math.floor(a2 + 0.5)

	lg.setColor(1, 0.98, 0.68, sinA * 0.95)
	lg.rectangle("fill", v1, v2, 1, 1)

	if sinA > 0.28 then
		lg.setColor(1, 0.86, 0.22, sinA * 0.5)
		lg.rectangle("fill", v1 - 1, v2, 1, 1)
		lg.rectangle("fill", v1 + 1, v2, 1, 1)
		lg.rectangle("fill", v1, v2 - 1, 1, 1)
		lg.rectangle("fill", v1, v2 + 1, 1, 1)
	end
end

local s5 = {
	{
		ox = -3.8,
		vy = 22,
		vx = -0.8,
		spd = 1.25,
		phase = 0.1
	},
	{
		ox = 3.2,
		vy = 24,
		vx = 1,
		spd = 1.45,
		phase = 0.45
	},
	{
		ox = -0.5,
		vy = 19,
		vx = -0.3,
		spd = 1.15,
		phase = 0.8
	}
}

local function fn10(lg, px, py, a1, a2, a3, a4)
	if not lg or not lg.rectangle then
		return
	end

	for i, item in ipairs(s5) do
		local v1 = (a3 * item.spd + item.phase) % 1
		local sinA = math.sin(v1 * math.pi) * a2 * 0.9

		if sinA > 0.02 then
			local sinA2 = math.sin(v1 * math.pi * 2 + item.phase * 3) * (1.2 * a1)
			local v2 = px + item.ox * a1 - a4 * item.vx * v1 * a1 + sinA2
			local v3 = py - (2 + v1 * item.vy) * a1

			fn9(lg, v2, v3, sinA)
		end
	end
end

local s6 = {
	{
		ox = -3.2,
		len = 9,
		spd = 2,
		phase = 0.05,
		tilt = -0.6
	},
	{
		ox = 3.6,
		len = 11,
		spd = 2.4,
		phase = 0.38,
		tilt = 0.5
	},
	{
		ox = 0.2,
		len = 8.5,
		spd = 2.1,
		phase = 0.72,
		tilt = -0.3
	}
}

local function fn11(lg, px, py, a1, a2, a3, a4)
	if not lg or not lg.line then
		return
	end

	local v1 = lg.getLineWidth and lg.getLineWidth() or 1

	if lg.setLineWidth then
		lg.setLineWidth(1)
	end

	for i, item in ipairs(s6) do
		local v2 = (a3 * item.spd + item.phase) % 1
		local sinA = math.sin(v2 * math.pi) * a2 * 0.72

		if sinA > 0.02 then
			local v3 = px + item.ox * a1 - a4 * item.tilt * a1 * (1 - v2 * 0.5)
			local v4 = py - (2 + v2 * 20) * a1
			local v5 = item.len * a1

			lg.setColor(1, 0.86, 0.22, sinA * 0.75)
			fn3(lg, v3, v4, v3, v4 - v5)

			if lg.rectangle then
				lg.setColor(1, 0.98, 0.65, sinA * 0.9)
				lg.rectangle("fill", math.floor(v3 + 0.5), math.floor(v4 - v5 + 0.5), 1, 1)
			end
		end
	end

	if lg.setLineWidth then
		lg.setLineWidth(v1)
	end
end

function M.footPoint(self, a1, a2, a3, a4, a5, a6, a7, a8)
	if not self or not self.imageData or not a1 then
		return
	end

	local qx, qy, qw, qh = a1:getViewport()
	local imgW, imgH = self.imageData:getDimensions()

	if qx < 0 or qy < 0 or imgW < qx + qw or imgH < qy + qh then
		return
	end

	self._victoryFootPoints = self._victoryFootPoints or {}

	local v1 = qx .. ":" .. qy
	local victoryFootPoints = self._victoryFootPoints[v1]

	if victoryFootPoints == nil then
		for i = qh - 1, 0, -1 do
			local v2 = qw
			local v3 = -1

			for j = 0, qw - 1 do
				local pxR, pxG, pxB, pxA = self.imageData:getPixel(qx + j, qy + i)

				if pxA > 0 then
					v2 = math.min(v2, j)
					v3 = math.max(v3, j)
				end
			end

			if v2 <= v3 then
				victoryFootPoints = {
					x = (v2 + v3 + 1) * 0.5,
					y = i + 1
				}

				break
			end
		end

		self._victoryFootPoints[v1] = victoryFootPoints or false
	end

	if not victoryFootPoints then
		return
	end

	local v4 = (victoryFootPoints.x - (a7 or 0)) * (a5 or 1)
	local v5 = (victoryFootPoints.y - (a8 or 0)) * (a6 or 1)
	local cosA = math.cos(a4 or 0)
	local sinA = math.sin(a4 or 0)

	return a2 + v4 * cosA - v5 * sinA, a3 + v4 * sinA + v5 * cosA
end

function M.effectFootPoint(unit, a1, a2, a3, a4, a5, a6, a7, a8, a9)
	if unit.skill and unit.skill.kind == "VictorySignal" then
		a2 = a1 and a1.quads and a1.quads.idle and a1.quads.idle[1]
		a3 = a3 - require("src.game.unit_abilities").victory_signal.offset(unit, math.abs(a6 or 1))
	end

	return M.footPoint(a1, a2, a3, a4, a5, a6, a7, a8, a9)
end

local s7
local s8
local s9
local s10 = {
	-1,
	-0.4,
	0,
	0.4,
	1
}
local s11 = {
	{
		ox = -4.5,
		rear = false,
		width = 0.85,
		length = 1,
		phase = 0
	},
	{
		ox = 4,
		rear = false,
		width = 0.75,
		length = 0.9,
		phase = 0.5
	},
	{
		ox = -0.5,
		rear = true,
		width = 0.8,
		length = 0.95,
		phase = 0.25
	}
}

local function fn12(lg, unit, a1, px, py, a2, victorySignalT, a3, a4)
	if not s8 then
		s8, s9 = {}, {}

		for i = 1, #s11 do
			local grid = {}

			s8[i] = grid

			for j = 1, 19 do
				grid[j] = {}

				for k = 1, #s10 do
					grid[j][k] = {
						0,
						0,
						0,
						0,
						1,
						1,
						1,
						0
					}
				end
			end

			for i2 = 1, 18 do
				for i3 = 1, #s10 - 1 do
					local v1 = grid[i2][i3]
					local v2 = grid[i2][i3 + 1]
					local v3 = grid[i2 + 1][i3]
					local v4 = grid[i2 + 1][i3 + 1]

					s9[#s9 + 1] = v1
					s9[#s9 + 1] = v2
					s9[#s9 + 1] = v3
					s9[#s9 + 1] = v2
					s9[#s9 + 1] = v4
					s9[#s9 + 1] = v3
				end
			end
		end

		s7 = lg.newMesh(s9, "triangles", "stream")
	end

	local idle = a1.bounds and a1.bounds.idle and a1.bounds.idle[1]
	local v5 = math.max(12, math.min(30, idle and idle.h or 24))
	local v6 = -victorySignalT * 2.25 + (tonumber(unit.id) or 0) * 0.173
	local v7 = a4 or 1
	local v8 = unit.anim and unit.anim.name and unit.anim.name:sub(1, 6) == "attack" and (unit.stunT or 0) <= 0

	for i4, item in ipairs(s11) do
		local v9 = (v6 + item.phase) % 1
		local sinA = math.sin(v9 * math.pi)
		local v10 = v5 * 0.45 * item.length * (v8 and 1.15 or 1)
		local v11 = -v5 * (0.05 + v9 * 0.95)
		local v12 = a3 == item.rear and 1 or 0
		local sinA2 = math.sin(v9 * math.pi * 2 + item.phase * 4) * 0.8
		local v13 = v7 * (item.ox + sinA2)

		for i5 = 1, 19 do
			local v14 = (i5 - 1) / 18
			local v15 = v11 - (1 - v14) * v10
			local sinA3 = math.sin(v14 * math.pi)^0.75 * item.width * 0.95
			local v16 = sinA * v12 * (v8 and 1 or 0.88)

			for i6, item2 in ipairs(s10) do
				local v17 = 1 - math.abs(item2)
				local v18 = v17^4
				local v19 = s8[i4][i5][i6]

				v19[1] = v13 + item2 * sinA3
				v19[2] = v15
				v19[5] = 1
				v19[6] = 0.86 + 0.14 * v18
				v19[7] = 0.18 + 0.82 * v18
				v19[8] = v17 * v16
			end
		end
	end

	s7:setVertices(s9)
	lg.setShader()
	lg.setBlendMode("add", "alphamultiply")
	lg.setColor(1, 1, 1, math.min(1, victorySignalT / 0.25) * 0.9)
	lg.draw(s7, px, py, 0, a2, a2)
end

function M.hastePoseState(unit, a1, a2, a3)
	local victorySignalT = unit._victorySignalT or 0

	if victorySignalT <= 0 or not unit.alive or unit.dying then
		unit._victorySignalTrace = nil

		return nil
	end

	local v1 = -victorySignalT
	local v2 = (unit.anim and unit.anim.name or ""):sub(1, 6) == "attack" and (unit.stunT or 0) <= 0
	local victorySignalTrace = unit._victorySignalTrace

	if not victorySignalTrace or victorySignalTrace.image ~= a1 or victorySignalTrace.facing ~= a3 or v1 < victorySignalTrace.time or v1 - victorySignalTrace.time > 0.25 then
		victorySignalTrace = {
			image = a1,
			facing = a3,
			quad = a2,
			time = v1,
			attacking = v2,
			poses = {
				{},
				{}
			}
		}
		unit._victorySignalTrace = victorySignalTrace
	end

	if v2 and victorySignalTrace.attacking and a2 ~= victorySignalTrace.quad and v1 > victorySignalTrace.time then
		victorySignalTrace.poses[1], victorySignalTrace.poses[2] = victorySignalTrace.poses[2], victorySignalTrace.poses[1]
		victorySignalTrace.poses[1].quad, victorySignalTrace.poses[1].time = victorySignalTrace.quad, v1
	end

	for i, pose in ipairs(victorySignalTrace.poses) do
		if not v2 or pose.time and v1 - pose.time >= 0.13 then
			pose.quad = nil
		end
	end

	victorySignalTrace.quad, victorySignalTrace.time, victorySignalTrace.attacking = a2, v1, v2

	return victorySignalTrace
end

local function fn13(unit, a1, a2, a3, a4, a5, a6, a7, a8, a9)
	if not unit.alive or unit.dying then
		return
	end

	local victorySignalT = unit._victorySignalT

	if not victorySignalT or victorySignalT <= 0 then
		return
	end

	if not a1 or not a1.image or not a2 then
		return
	end

	local v1 = math.min(1, victorySignalT / 0.35)
	local v2 = -victorySignalT
	local lg = love.graphics

	lg.push("all")
	lg.setBlendMode("add", "alphamultiply")

	local v3 = 0.5 + 0.5 * math.sin(v2 * 4.5 + (tonumber(unit.id) or 0) * 0.7)

	lg.setColor(1, 0.95, 0.65, v1 * (0.035 + 0.02 * v3))
	lg.draw(a1.image, a2, a3, a4, a5 or 0, a6 or 1, a7 or 1, a8 or 0, a9 or 0)

	local px, py = M.effectFootPoint(unit, a1, a2, a3, a4, a5, a6, a7, a8, a9)

	if px then
		local v4 = math.abs(a6 or 1)
		local v5 = (a6 or 1) < 0 and -1 or 1

		fn12(lg, unit, a1, px, py, v4, victorySignalT, false, v5)
		fn11(lg, px, py, v4, v1, v2, v5)
		fn10(lg, px, py, v4, v1, v2, v5)
	end

	lg.pop()
end

function M.drawBehind(unit, a1, a2, a3, a4, a5, a6, a7, a8, a9)
	if not unit.alive or unit.dying then
		return
	end

	local px, py = M.effectFootPoint(unit, a1, a2, a3, a4, a5, a6, a7, a8, a9)

	if not px then
		return
	end

	local lg = love.graphics
	local v1 = math.abs(a6 or 1)

	lg.push("all")
	lg.setShader()

	local victorySignalFX = unit._victorySignalFX

	if victorySignalFX and victorySignalFX.large then
		lg.setBlendMode("add", "alphamultiply")

		local v2 = victorySignalFX.t / victorySignalFX.dur
		local v3 = py - 12 * v1

		fn8(lg, px, v3, v1, v2)

		if victorySignalFX.winged and v2 > 0.18 then
			fn8(lg, px, v3, v1 * 0.82, (v2 - 0.18) / 0.82)
		end
	end

	local victorySignalT = unit._victorySignalT or 0

	if victorySignalT > 0 and a1.image then
		local v4 = (a6 or 1) < 0 and -1 or 1

		M.hastePoseState(unit, a1.image, a2, v4)
		fn12(lg, unit, a1, px, py, v1, victorySignalT, true, v4)
	end

	lg.pop()
end

function M.drawAwakening(unit, a1, a2, a3, a4, a5, a6, a7, a8, a9)
	local victorySignalFX = unit._victorySignalFX

	if not victorySignalFX or not unit.alive or unit.dying then
		return
	end

	local px, py = M.effectFootPoint(unit, a1, a2, a3, a4, a5, a6, a7, a8, a9)

	if not px then
		return
	end

	local dur = math.max(0, math.min(1, victorySignalFX.t / victorySignalFX.dur))
	local v1 = math.abs(a6 or 1)
	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	lg.setLineStyle("smooth")
	lg.setBlendMode("add", "alphamultiply")

	if victorySignalFX.large then
		fn7(lg, px, py, v1 * (victorySignalFX.winged and 1.08 or 1), dur, victorySignalFX.winged)

		local v2 = dur * 0.8

		for i, item in ipairs(s3) do
			local v3 = v2 - item.delay

			if v3 >= 0 and v3 < item.life then
				local v4 = v3 / item.life
				local sinA = math.sin(v4 * math.pi) * (1 - v4 * 0.25)
				local sinA2 = math.sin(v4 * item.swaySpd) * item.sway
				local v5 = px + (item.dx + sinA2) * v1
				local v6 = py + (item.dy - v4 * 26) * v1
				local v7 = v4 * item.rotSpd

				fn6(lg, v5, v6, v7, item.size * v1, item.size * 0.28 * v1, sinA * 0.75, true)
			end
		end

		for j, item2 in ipairs(s4) do
			local v8 = v2 - item2.delay

			if v8 >= 0 and v8 < item2.life then
				local v9 = v8 / item2.life
				local sinA3 = math.sin(v9 * math.pi)
				local v10 = px + item2.vx * v9 * v1
				local v11 = py - (10 - item2.vy * v9) * v1

				lg.setColor(1, 0.94, 0.65, sinA3 * 0.75)
				lg.circle("fill", v10, v11, math.max(0.7, item2.size * (1 - v9 * 0.4) * v1))
			end
		end
	end

	lg.pop()
end

function M.flagRuns(self, a1, a2)
	if not self or not self.imageData or not a1 then
		return {}
	end

	local qx, qy, qw, qh = a1:getViewport()
	local imgW, imgH = self.imageData:getDimensions()

	if qx < 0 or qy < 0 or imgW < qx + qw or imgH < qy + qh then
		return {}
	end

	self._victoryFlagRuns = self._victoryFlagRuns or {}

	local v1 = qx .. ":" .. qy .. (a2 and ":wings" or ":flag")
	local victoryFlagRuns = self._victoryFlagRuns[v1]

	if victoryFlagRuns then
		return victoryFlagRuns
	end

	local list = {}

	for i = qh - 1, 0, -1 do
		local candidates = {}

		for j = 0, qw - 1 do
			local pxR, pxG, pxB, pxA = self.imageData:getPixel(qx + j, qy + i)

			if pxA > 0 and math.floor(pxR * 255 + 0.5) == (a2 and 241 or 136) and math.floor(pxG * 255 + 0.5) == (a2 and 227 or 42) and math.floor(pxB * 255 + 0.5) == (a2 and 216 or 28) then
				local v2 = candidates[#candidates]

				if not v2 or v2.x + v2.w ~= j then
					candidates[#candidates + 1] = {
						w = 1,
						x = j,
						y = i
					}
				else
					v2.w = v2.w + 1
				end
			end
		end

		if #candidates > 0 then
			list[#list + 1] = candidates
		end
	end

	local list2 = {}

	for k, item in ipairs(list) do
		for i2, item2 in ipairs(item) do
			item2.slot = math.floor((k - 1) * 4 / #list) + 1
			list2[#list2 + 1] = item2
		end
	end

	self._victoryFlagRuns[v1] = list2

	return list2
end

function M.draw(unit, a1, a2, a3, a4, a5, a6, a7, a8, a9)
	M.drawAwakening(unit, a1, a2, a3, a4, a5, a6, a7, a8, a9)
	fn13(unit, a1, a2, a3, a4, a5, a6, a7, a8, a9)

	if not unit.alive or unit.dying or not unit.skill or unit.skill.kind ~= "VictorySignal" then
		return
	end

	local victorySignalFlash = unit._victorySignalFlash or 0
	local v1 = victorySignalFlash > 0 and 4 or unit.skill.victoryCharge or 0

	if v1 <= 0 then
		return
	end

	local lg = love.graphics
	local prevR, prevG, prevB, prevA = lg.getColor()

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")
	lg.translate(a3, a4)
	lg.rotate(a5 or 0)
	lg.scale(a6 or 1, a7 or 1)
	lg.translate(-(a8 or 0), -(a9 or 0))

	if victorySignalFlash > 0 then
		lg.setColor(0.4117647058823529, 0.5607843137254902, 0.7019607843137254, prevA)
	else
		lg.setColor(0.20392156862745098, 0.30980392156862746, 0.4196078431372549, prevA)
	end

	for i, flagRun in ipairs(M.flagRuns(a1, a2, unit.skill._skillDataId == "wings_of_victory")) do
		if v1 >= flagRun.slot then
			lg.rectangle("fill", flagRun.x, flagRun.y, flagRun.w, 1)
		end
	end

	lg.pop()
end

return M
