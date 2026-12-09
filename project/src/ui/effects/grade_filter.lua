-- Submodule: src.ui.effects.grade_filter

return {
	drawPortrait = function(a1, a2, a3, a4, a5, a6, a7, a8, a9)
		if not a3 or not a4 then
			return
		end

		local gRender2 = rawget(_G, "Render2") or require("src.ui.render2")

		love.graphics.push("all")
		gRender2.drawClassCardUnitEffects(a1, a2, a3, a4, a5, a6, a7, a8, a9)
		love.graphics.pop()
	end,
	isPrism = function(a1)
		if not a1 then
			return false
		end

		local grade = tostring(a1.grade or ""):lower()

		return a1.jackpot5th == true or grade == "prism" or grade == "p"
	end,
	drawIconFoil = function(ui, a1, a2, a3, a4, a5, shader, a6)
		if not a1 or not shader then
			return
		end

		local iconFoil = ui and ui.tooltipCfg and ui.tooltipCfg.iconFoil or ui and ui.tooltip and ui.tooltip.iconFoil or ui and ui.battle and (ui.battle.jackpotFoil or ui.battle.jackpotRainbow) or {}
		local v1 = (iconFoil.angleDeg or 20) * math.pi / 180
		local grain = iconFoil.grain or {}
		local film = iconFoil.film or {}
		local now = {
			u_time = (a6 or love.timer.getTime()) % 10000,
			u_alpha = (iconFoil.alpha ~= nil and iconFoil.alpha or 0.32) * (a5 or 1),
			u_dir = {
				math.cos(v1),
				math.sin(v1)
			},
			u_cycle = iconFoil.cycleSec or 4,
			u_scale = iconFoil.scale or 2.5,
			u_grainScale = grain.scale or 3,
			u_grainAmp = grain.amp or 0.2,
			u_filmFreq = film.freq or 2,
			u_filmAmp = film.amp or 0.25,
			u_specular = iconFoil.specular or 0.35,
			u_fresnelPow = iconFoil.fresnelPow or 2.5,
			u_frameUV = {
				0,
				0,
				1,
				1
			},
			u_colorGain = iconFoil.colorGain or 1.85,
			u_saturation = iconFoil.saturation or 1.5,
			u_mixBP = iconFoil.mixBP or 0.32
		}
		local lg = love.graphics

		lg.push("all")
		lg.setShader(shader)

		for k, v in pairs(now) do
			shader:send(k, v)
		end

		lg.setColor(1, 1, 1, 1)
		lg.setBlendMode("alpha", "alphamultiply")
		lg.draw(a1, a2, a3, 0, a4, a4)
		lg.pop()
	end,
	draw = function(a1, a2, a3, a4, a5, a6, a7, fn, a8, a9, a10)
		if not a2 or not a3 then
			return
		end

		a2 = a1 and a1.customImage or a2
		a4, a5, a6, a7, a9, a10 = fn(a1, a3, a4, a5, a6, a7, a9, a10)

		love.graphics.draw(a2, a3, a4, a5, a8 or 0, a6, a7, a9 or 0, a10 or 0)
	end
}
