-- Submodule: src.ui.effects.awakening_stone

local M = {
	hoverDepth = 4,
	inset = 8
}
local s1 = {
	stone = {
		0.4549019607843137,
		0.43137254901960786,
		0.48627450980392156
	},
	hi = {
		0.5882352941176471,
		0.5647058823529412,
		0.611764705882353
	},
	lo = {
		0.3137254901960784,
		0.2901960784313726,
		0.35294117647058826
	},
	speck = {
		0.39215686274509803,
		0.3686274509803922,
		0.43137254901960786
	},
	carve = {
		0.20392156862745098,
		0.18823529411764706,
		0.23529411764705882
	},
	glow = {
		0.40784313725490196,
		0.8784313725490196,
		0.7843137254901961
	},
	lit = {
		0.7450980392156863,
		1,
		0.9333333333333333
	},
	litEdge = {
		0.047058823529411764,
		0.22745098039215686,
		0.24313725490196078
	},
	shade = {
		0,
		0,
		0,
		0.3
	}
}
local s2 = {
	{
		3,
		2
	},
	{
		9,
		6
	},
	{
		15,
		3
	},
	{
		21,
		8
	},
	{
		12,
		10
	},
	{
		25,
		4
	},
	{
		6,
		9
	},
	{
		18,
		11
	}
}

function M.advance(self, a1, a2, a3)
	self.off = -require("src.ui.widgets").panel_hover_motion.step(-self.off, -a1, a2, a3)

	if math.abs(self.off - a1) < 0.001 then
		self.off = a1
	end

	return self.off
end

function M.displayOffset(a1, a2)
	local hoverShiftLeftPx = a2 and a2.hoverShiftLeftPx or M.hoverDepth

	if hoverShiftLeftPx == 0 then
		return -math.floor(-a1 + 0.5)
	end

	return -require("src.ui.widgets").panel_hover_motion.shift(-a1 / hoverShiftLeftPx, a2)
end

function M.bounds(a1, a2, weight, a3, a4, a5)
	local lg = love.graphics
	local prevCanvas = lg.getCanvas()

	while type(prevCanvas) == "table" do
		prevCanvas = prevCanvas[1] or prevCanvas.canvas
	end

	local getDPIScale = prevCanvas and prevCanvas.getDPIScale and prevCanvas:getDPIScale() or lg.getDPIScale()
	local px, py = lg.transformPoint(a1 + a4, a2)
	local v1, v2 = math.floor(px * getDPIScale + 0.5) / getDPIScale, math.floor(py * getDPIScale + 0.5) / getDPIScale
	local px2, py2 = lg.inverseTransformPoint(v1, v2)

	return {
		x = px2,
		y = py2,
		w = weight,
		h = a3,
		clipX = a5
	}
end

function M.hit(rect, a1, a2)
	if not rect or not a1 or not a2 or a2 < rect.y or a2 >= rect.y + rect.h then
		return false
	end

	local v1 = math.floor(a2 - rect.y)
	local v2 = v1 == 0 and 2 or (v1 == 1 or v1 == rect.h - 1) and 1 or 0

	return a1 >= math.max(rect.x, rect.clipX or rect.x) and a1 < rect.x + rect.w - v2
end

function M.tooltipAppearance(a1, a2, a3)
	return require("src.ui.widgets").panel_hover_motion.appear(a1, a2, a3)
end

function M.draw(a1, a2, a3, weight, a4, a5, a6, a7, a8, a9, fn, a10)
	local lg = love.graphics
	local v1 = a10 or M.bounds(a2, a3, weight, a4, a5)

	lg.push("all")
	lg.setShader()
	lg.translate(v1.x, v1.y)
	lg.setColor(s1.shade)
	lg.rectangle("fill", 1, a4, weight - 2, 1)

	for i = 0, a4 - 1 do
		local v2 = weight - (i == 0 and 2 or (i == 1 or i == a4 - 1) and 1 or 0)

		lg.setColor(i == 0 and s1.hi or i == a4 - 1 and s1.lo or s1.stone)
		lg.rectangle("fill", 0, i, v2, 1)

		if i > 0 and i < a4 - 1 then
			lg.setColor(s1.lo)
			lg.rectangle("fill", v2 - 1, i, 1, 1)
		end
	end

	lg.setColor(s1.speck)

	for j, item in ipairs(s2) do
		if (j + a1) % 2 == 0 and item[1] + a1 < weight - 2 and item[2] < a4 - 1 then
			lg.rectangle("fill", item[1] + a1, item[2], 1, 1)
		end
	end

	local v3 = math.floor((weight + 9 - #a9[1]) * 0.5 + 0.5)
	local v4 = math.floor((a4 - 5) / 2)

	if a6 ~= "awake" then
		fn(a9, v3, v4 + 1, a7 and {
			0.6666666666666666,
			0.6431372549019608,
			0.6901960784313725
		} or s1.hi)

		if a6 == "ready" then
			local v5 = 0.1 + 0.6 * a8

			fn(a9, v3, v4, {
				s1.carve[1] + (s1.glow[1] - s1.carve[1]) * v5,
				s1.carve[2] + (s1.glow[2] - s1.carve[2]) * v5,
				s1.carve[3] + (s1.glow[3] - s1.carve[3]) * v5
			})
		else
			fn(a9, v3, v4, s1.carve)
		end
	else
		local v6 = {
			s1.glow[1],
			s1.glow[2],
			s1.glow[3],
			a7 and 0.45 or 0.28
		}

		for k, item2 in ipairs({
			{
				-2,
				0
			},
			{
				2,
				0
			},
			{
				0,
				-2
			},
			{
				0,
				2
			},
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
			fn(a9, v3 + item2[1], v4 + item2[2], v6)
		end

		fn(a9, v3, v4, s1.lit, s1.litEdge)
	end

	lg.pop()
end

return M
