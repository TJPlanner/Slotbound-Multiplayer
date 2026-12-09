-- Submodule: src.ui.effects.codex_tab_motion

return {
	step = function(a1, a2, a3)
		a1 = a1 or 0

		local v1 = a1 + (a2 - a1) * (1 - math.exp(-17.260924 * math.max(0, a3 or 0)))

		if math.abs(v1 - a2) < 0.0001 then
			return a2
		end

		return v1
	end,
	position = function(a1, a2)
		local lg = love.graphics
		local prevCanvas = lg.getCanvas()

		while type(prevCanvas) == "table" do
			prevCanvas = prevCanvas[1] or prevCanvas.canvas
		end

		local getDPIScale = prevCanvas and prevCanvas.getDPIScale and prevCanvas:getDPIScale() or lg.getDPIScale()
		local px, py = lg.transformPoint(a1, a2)

		return lg.inverseTransformPoint(math.floor(px * getDPIScale + 0.5) / getDPIScale, math.floor(py * getDPIScale + 0.5) / getDPIScale)
	end
}
