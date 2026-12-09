-- Submodule: src.ui.widgets.core_rim

return {
	draw = function(a1, a2, a3, a4, a5, a6, a7, a8, a9)
		local Cores = require("src.game.cores")
		local v1, v2 = Cores.getOutlineIcon(a1)

		if not v1 then
			v1, v2 = Cores.getIcon(a1), 0
		end

		local okRender, Render = pcall(require, "src.ui.render")
		local v3 = okRender and Render.getImageOutlineShader and Render.getImageOutlineShader()

		if not v1 or not v3 then
			return false
		end

		a4 = a4 or 1
		a5 = a5 or a4

		local imgW, imgH = v1:getDimensions()
		local lg = love.graphics
		local prevShader = lg.getShader()

		lg.setShader(v3)
		v3:send("texelStep", {
			1 / (imgW * math.abs(a4)),
			1 / (imgH * math.abs(a5))
		})
		v3:send("outlineColor", a8 or {
			1,
			1,
			1,
			1
		})
		v3:send("threshold", 0.01)
		v3:send("radiusPx", a9 or 1)
		lg.draw(v1, a2, a3, 0, a4, a5, (a6 or 0) + v2, (a7 or 0) + v2)
		lg.setShader(prevShader)

		return true
	end
}
