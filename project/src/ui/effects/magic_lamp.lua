-- Submodule: src.ui.effects.magic_lamp

local M = {}
local s1 = {
	{
		{
			1,
			1
		},
		{
			1,
			2
		},
		{
			1,
			3
		}
	},
	{
		{
			2,
			1
		},
		{
			2,
			2
		},
		{
			2,
			3
		}
	},
	{
		{
			3,
			1
		},
		{
			3,
			2
		},
		{
			3,
			3
		}
	},
	{
		{
			1,
			1
		},
		{
			2,
			2
		},
		{
			3,
			3
		}
	},
	{
		{
			1,
			3
		},
		{
			2,
			2
		},
		{
			3,
			1
		}
	},
	{
		{
			1,
			1
		},
		{
			2,
			1
		},
		{
			3,
			1
		}
	},
	{
		{
			1,
			2
		},
		{
			2,
			2
		},
		{
			3,
			2
		}
	},
	{
		{
			1,
			3
		},
		{
			2,
			3
		},
		{
			3,
			3
		}
	}
}
local s2 = {
	1,
	0.592,
	0
}
local s3 = {
	1,
	0.765,
	0
}
local s4 = {
	1,
	0.945,
	0.784
}
local s5 = -12
local s6 = -9
local s7

local function fn1(a1)
	if a1 < 0 then
		return 0
	elseif a1 > 1 then
		return 1
	end

	return a1
end

local function fn2(a1)
	a1 = fn1(a1)

	return a1 * a1 * (3 - 2 * a1)
end

local function fn3(a1)
	a1 = fn1(a1)

	return 1 - (1 - a1)^3
end

local function fn4(a1, a2, a3, a4, a5)
	if a1 < a2 or a3 < a1 then
		return 0
	end

	return math.min(fn1((a1 - a2) / a4), fn1((a3 - a1) / a5))
end

local function fn5()
	if s7 then
		return s7
	end

	local imgData = love.image.newImageData(64, 64)

	imgData:mapPixel(function(a1, a2)
		local v1 = (a1 + 0.5 - 32) / 32
		local v2 = (a2 + 0.5 - 32) / 32
		local distSq = v1 * v1 + v2 * v2

		return 1, 1, 1, distSq < 1 and math.exp(-distSq * 3.2) * (1 - distSq) or 0
	end)

	s7 = love.graphics.newImage(imgData)

	s7:setFilter("linear", "linear")

	return s7
end

local function fn6(a1, a2, a3, a4, a5, a6, a7)
	if a6 <= 0 then
		return
	end

	local lg = love.graphics

	lg.setBlendMode(a7 and "alpha" or "add", "alphamultiply")
	lg.setColor(a5[1], a5[2], a5[3], math.min(a6, 0.55))
	lg.draw(fn5(), a1, a2, 0, a3 / 32, a4 / 32, 32, 32)
end

local function fn7(a1, a2)
	local v1 = 1 - a2

	return v1 * v1 * v1 * a1[1] + 3 * v1 * v1 * a2 * a1[3] + 3 * v1 * a2 * a2 * a1[5] + a2 * a2 * a2 * a1[7], v1 * v1 * v1 * a1[2] + 3 * v1 * v1 * a2 * a1[4] + 3 * v1 * a2 * a2 * a1[6] + a2 * a2 * a2 * a1[8]
end

function M.timing()
	return require("src.game.cores").magic_lamp.TIMING
end

function M.marks(self)
	self = self or M.timing()

	local v1 = self.lead + self.slide

	return {
		smoke0 = 0.12,
		glow0 = 0.02,
		arrive = self.lead - self.antic,
		snap = v1,
		done = v1 + 0.6
	}
end

function M.slideOffset(fx, a1, a2)
	local elapsed = fx.t or 0
	local dur = math.max(0.001, fx.dur or 0.1)
	local v1 = -a2 * a1 * (fx.anticRows or 0)
	local antic = fx.antic or 0

	if elapsed < 0 then
		if antic > 0 and elapsed > -antic then
			return v1 * fn3((elapsed + antic) / antic)
		end

		return 0
	end

	local v2 = fn1(elapsed / dur)

	return v1 + (a2 * a1 - v1) * v2 * v2
end

function M.begin(self, col, a1, a2)
	local v1 = {
		snapped = false,
		t = 0,
		col = col,
		direction = a1,
		inst = self,
		marks = M.marks()
	}

	if self then
		self._uiPulseT0 = a2 or love.timer.getTime()
		self._uiPulseDur = v1.marks.snap + 0.3
	end

	return v1
end

function M.update(self, a1, a2)
	local nudge = a2 and a2.nudge
	local marks = self.marks

	if nudge and nudge.active and nudge.kind == "magic_lamp" and not self.snapped then
		self.t = marks.snap - (nudge.dur or 0) + (nudge.t or 0)

		return true, false
	end

	if not self.snapped then
		self.snapped = true
		self.t = math.max(self.t, marks.snap)

		return self.t < marks.done, true
	end

	self.t = self.t + a1

	return self.t < marks.done, false
end

local function fn8(a1, a2, a3, a4)
	local v1, v2 = fn7(a1, a2)
	local v3, v4 = fn7(a1, math.min(1, a2 + 0.01))
	local v5 = v3 - v1
	local v6 = v4 - v2
	local v7 = math.max(0.001, math.sqrt(v5 * v5 + v6 * v6))
	local sinA = math.sin(a2 * 13 - a3 * 6 + a4 * 2.1) * (1.5 + 5 * a2) * math.sin(math.pi * math.min(1, a2 * 1.25))

	return v1 - v6 / v7 * sinA, v2 + v5 / v7 * sinA
end

function M.draw(self, ui, slotMachine, a1, a2)
	if not self or not slotMachine or not slotMachine.grid then
		return
	end

	local lg = love.graphics
	local marks = self.marks
	local v1 = self.t
	local cols = ui and ui.slot and ui.slot.cols or 3
	local rows = ui and ui.slot and ui.slot.rows or 3
	local v2 = slotMachine.grid.w / cols
	local v3 = slotMachine.grid.h / rows
	local v4 = slotMachine.grid.x + (self.col - 0.5) * v2

	if self.col == cols then
		v4 = v4 + (ui and ui.slot and ui.slot.rightmostColOffsetPx or 0)
	end

	local v5 = slotMachine.grid.y + (a2 or 0)
	local v6 = v5 + slotMachine.grid.h
	local v7

	for i, equippedCoreRect in ipairs(ui and ui._equippedCoreRects or {}) do
		if equippedCoreRect.inst == self.inst then
			v7 = equippedCoreRect

			break
		end
	end

	lg.push("all")

	local v8 = fn4(v1, marks.glow0, marks.snap + 0.55, 0.25, 0.4)

	if v7 then
		fn6(v7.cx, v7.cy + 1, 30, 26, s2, 0.32 * v8)
		fn6(v7.cx, v7.cy, 14, 12, s3, 0.22 * v8)

		local v9 = v7.cx + s5 * (v7.sx or 1)
		local v10 = v7.cy + s6 * (v7.sy or 1)
		local v11 = {
			v9,
			v10,
			v9 - 21,
			v10 - 35,
			v4 - 6,
			v6 + 63,
			v4,
			v6 - 3
		}
		local v12 = fn2((v1 - marks.smoke0) / (marks.arrive - marks.smoke0))
		local v13 = math.max(0, v12 - 0.62)

		if v1 > marks.arrive then
			v13 = math.min(1, 0.38 + fn1((v1 - marks.arrive) / 0.28)^2 * 0.62)
		end

		if v1 >= marks.smoke0 and v13 < v12 then
			local v14 = fn2((v1 - marks.smoke0) / 0.12)

			for j = 1, 3 do
				for k = 0, 54 do
					local v15 = k / 54
					local v16 = v13 + (v12 - v13) * v15
					local v17, v18 = fn8(v11, v16, v1, j)
					local sinA = math.sin(math.pi * v15)^0.8
					local v19 = (3 + 6 * v16) * (0.55 + 0.45 * sinA) * (j == 1 and 1 or 0.7)
					local v20 = (j == 1 and 0.09 or 0.06) * sinA * v14

					fn6(v17, v18, v19, v19, s4, v20, true)
					fn6(v17, v18, v19 * 0.5, v19 * 0.5, s3, v20 * 0.45)
				end
			end
		end
	end

	local v21 = fn4(v1, marks.arrive - 0.12, marks.snap + 0.06, 0.16, 0.14)
	local v22 = (v5 + v6) * 0.5 + 8

	fn6(v4, v22, 30, 74, s2, 0.2 * v21, true)
	fn6(v4, v22, 22, 60, s3, 0.1 * v21)

	local v23 = fn4(v1, marks.snap - 0.02, marks.snap + 0.5, 0.08, 0.42)

	if v23 > 0 and a1 and a1.result and a1.result.winningLines then
		local v24 = {}

		for i2, winningLine in ipairs(a1.result.winningLines) do
			for i3, item in ipairs(s1[winningLine] or {}) do
				if item[2] == self.col then
					v24[item[1]] = true
				end
			end
		end

		for i4 = 1, rows do
			if v24[i4] then
				local v25 = v5 + (i4 - 0.5) * v3

				fn6(v4, v25, 28, 26, s2, 0.22 * v23, true)
				fn6(v4, v25, 18, 16, s3, 0.14 * v23)
			end
		end
	end

	lg.pop()
end

return M
