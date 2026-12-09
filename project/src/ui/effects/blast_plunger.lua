-- Submodule: src.ui.effects.blast_plunger

local M = {
	PRESS = 0.12,
	DUST = 0.4,
	RISE = 0.16,
	SINK = 0.08,
	SETTLE = 0.1,
	SLAM = 0.035,
	OVER = 2,
	DOWN = 6
}
local s1 = 18
local s2 = 20
local s3 = 39
local s4 = 28
local s5 = {
	0.7843137254901961,
	0.7450980392156863,
	0.7137254901960784
}
local s6 = {
	0.5803921568627451,
	0.5450980392156862,
	0.5294117647058824
}
local s7 = {
	{
		-1,
		5,
		16,
		8,
		3,
		s5
	},
	{
		-1,
		4,
		18,
		12,
		0,
		s6
	},
	{
		-1,
		6,
		14,
		5,
		5,
		s6
	},
	{
		-1,
		5,
		18,
		10,
		-2,
		s5
	},
	{
		1,
		32,
		16,
		8,
		3,
		s5
	},
	{
		1,
		33,
		18,
		12,
		0,
		s6
	},
	{
		1,
		31,
		14,
		5,
		5,
		s6
	},
	{
		1,
		32,
		18,
		10,
		-2,
		s5
	}
}

local function fn1(DOWN)
	return math.floor(DOWN / 2 + 0.5) * 2
end

function M.update(self, a1, a2, a3)
	local blastPlunger = self and self._blastPlunger

	if not blastPlunger then
		blastPlunger = {
			cap = 0,
			down = a1,
			d = a1 and M.DOWN or 0
		}

		if self then
			self._blastPlunger = blastPlunger
		end
	end

	if a1 ~= blastPlunger.down then
		blastPlunger.down, blastPlunger.t0, blastPlunger.from = a1, a3, blastPlunger.d or 0
		blastPlunger.kind = a1 and "sink" or "rise"

		if a1 and a2 and a3 - a2 < M.PRESS and a2 ~= blastPlunger.dustPressT then
			blastPlunger.kind, blastPlunger.dustAt, blastPlunger.dustPressT = "slam", a3 + M.SLAM, a2
		end
	end

	local v1 = blastPlunger.t0 and a3 - blastPlunger.t0 or 0
	local DOWN = a1 and M.DOWN or 0
	local DOWN2 = 0

	if blastPlunger.kind == "slam" then
		local v2 = M.DOWN + M.OVER

		if v1 < M.SLAM then
			local v3 = v1 / M.SLAM

			DOWN = v2 * v3 * v3
		elseif v1 < M.SLAM + M.SETTLE then
			local v4 = (v1 - M.SLAM) / M.SETTLE

			DOWN = M.DOWN + M.OVER * (1 - v4 * v4 * (3 - 2 * v4))
		else
			blastPlunger.kind = nil
		end

		DOWN2 = math.max(0, DOWN - M.DOWN)
	elseif blastPlunger.kind == "sink" then
		if not (v1 < M.SINK) then
			blastPlunger.kind = nil
		else
			local v5 = v1 / M.SINK

			DOWN = (blastPlunger.from or 0) + (M.DOWN - (blastPlunger.from or 0)) * v5 * v5 * (3 - 2 * v5)
		end
	elseif blastPlunger.kind == "rise" then
		if v1 < M.RISE * 0.6 then
			local v6 = v1 / (M.RISE * 0.6)

			DOWN = M.DOWN - (M.DOWN + M.OVER) * (1 - (1 - v6) * (1 - v6))
		elseif v1 < M.RISE then
			local v7 = (v1 - M.RISE * 0.6) / (M.RISE * 0.4)

			DOWN = -M.OVER * (1 - v7 * v7 * (3 - 2 * v7))
		else
			blastPlunger.kind = nil
		end
	end

	blastPlunger.d, blastPlunger.cap, blastPlunger.moving = fn1(DOWN), fn1(DOWN2), blastPlunger.kind ~= nil

	return blastPlunger
end

local proxy = setmetatable({}, {
	__mode = "k"
})

local function fn2(img, a1, a2, a3, a4)
	local v1 = proxy[img]

	if not v1 then
		v1 = {}
		proxy[img] = v1
	end

	local v2 = ((a1 * 64 + a2) * 64 + a3) * 64 + a4
	local v3 = v1[v2]

	if not v3 then
		local imgW, imgH = img:getDimensions()

		v3 = love.graphics.newQuad(a1, a2, a3, a4, imgW, imgH)
		v1[v2] = v3
	end

	return v3
end

function M.drawSprite(img, a1, a2, a3, a4, a5)
	local lg = love.graphics
	local v1 = math.min(s1, s1 + a5 - a4)

	if v1 > 0 then
		lg.draw(img, fn2(img, 0, 0, s3, v1), a1, a2 + a4 * a3, 0, a3, a3)
	end

	if a4 < 0 then
		lg.draw(img, fn2(img, 17, 12, 6, -a4), a1 + 17 * a3, a2 + (s1 + a4) * a3, 0, a3, a3)
	end

	lg.draw(img, fn2(img, 0, s2, s3, s4 - s2), a1, a2 + s2 * a3, 0, a3, a3)
	lg.draw(img, fn2(img, 0, s1, s3, s2 - s1), a1, a2 + (s1 + a5) * a3, 0, a3, a3)
end

function M.drawDust(self, a1, a2, a3, a4, a5)
	if not self or not self.dustAt then
		return
	end

	local v1 = (a4 - self.dustAt) / M.DUST

	if v1 < 0 or v1 >= 1 then
		return
	end

	local lg = love.graphics
	local v2 = 1 - (1 - v1) * (1 - v1) * (1 - v1)
	local v3 = (1 - v1) * (1 - v1) * (a5 or 1)

	for i, item in ipairs(s7) do
		local v4 = item[2] + item[1] * item[4] * v2
		local v5 = item[3] - item[5] * v2 + 2 * v1 * v1
		local v6 = item[6]

		lg.setColor(v6[1], v6[2], v6[3], v3)
		lg.rectangle("fill", a1 + math.floor(v4 + 0.5) * a3, a2 + math.floor(v5 + 0.5) * a3, 2 * a3, 2 * a3)
	end
end

return M
