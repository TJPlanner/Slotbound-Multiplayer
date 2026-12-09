-- Submodule: src.ui.effects.item_activation

return {
	draw = function(fx, a1, a2, a3, a4, rng)
		if not fx or not fx.impact or not a1 then
			return
		end

		local v1 = (fx.t or 0) - (fx.delay or 0)
		local dur = math.max(0.001, fx.dur or 0.95)

		if v1 < 0 or dur <= v1 then
			return
		end

		local v2 = rng and rng()

		if not v2 then
			return
		end

		local v3 = math.max(0, 1 - v1 / 0.18)
		local v4 = v3 * v3
		local v5 = 1 - v1 / dur
		local v6 = v5 * v5

		love.graphics.push("all")
		love.graphics.setShader(v2)
		love.graphics.setColor(1, 1, 1, 1)
		love.graphics.setBlendMode("add", "alphamultiply")
		v2:send("tintColor", {
			0.78,
			0.65,
			1,
			0.075 * v4 + 0.018 * v6
		})

		local v7 = math.max(1, a4)

		love.graphics.draw(a1, a2 - v7, a3, 0, a4, a4)
		love.graphics.draw(a1, a2 + v7, a3, 0, a4, a4)
		love.graphics.draw(a1, a2, a3 - v7, 0, a4, a4)
		love.graphics.draw(a1, a2, a3 + v7, 0, a4, a4)
		v2:send("tintColor", {
			0.96,
			0.9,
			1,
			0.32 * v4 + 0.035 * v6
		})
		love.graphics.draw(a1, a2, a3, 0, a4, a4)
		love.graphics.pop()
	end
}
