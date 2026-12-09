-- Submodule: src.ui.widgets.panel_hover_motion

return {
	step = function(a1, a2, a3, a4)
		a4 = a4 or {}

		local v1 = a1 < a2 and (a4.hoverLerpIn or 28) or a4.hoverLerpOut or 20

		return a1 + (a2 - a1) * math.min(math.max(0, a3 or 0) * v1, 1)
	end,
	shift = function(a1, a2)
		return math.floor((a2 and a2.hoverShiftLeftPx or 4) * a1 + 0.5)
	end,
	appear = function(a1, a2, a3)
		local gFrameCount = rawget(_G, "frameCount")
		local v1

		if type(gFrameCount) ~= "number" then
			v1 = not a1.lastDraw or a3 - a1.lastDraw > 0.5
		else
			v1 = not a1.lastFrame or gFrameCount - a1.lastFrame > 1
		end

		if a1.key ~= a2 or v1 then
			a1.key, a1.t0 = a2, a3
		end

		a1.lastDraw, a1.lastFrame = a3, gFrameCount

		local v2 = 1 - (1 - math.max(0, math.min(1, (a3 - (a1.t0 or a3)) / 0.14)))^3

		return v2, math.floor(6 * (1 - v2) + 0.5)
	end
}
