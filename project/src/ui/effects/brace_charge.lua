-- Submodule: src.ui.effects.brace_charge

return {
	anchor = function(a1, a2, a3, a4, a5, a6, a7)
		local idle = a1 and a1.quads and a1.quads.idle and a1.quads.idle[1]
		local spriteAnchorIdleFootX = require("src.ui.widgets").sprite_anchor.idleFootX(a1)

		if not spriteAnchorIdleFootX then
			return
		end

		local v1 = a2 + (spriteAnchorIdleFootX - (a6 or 0)) * (a4 or 1)
		local idle2 = a1.bounds and a1.bounds.idle and a1.bounds.idle[1]
		local v2 = idle2 and idle2.y + idle2.h * 0.5 or (a1.frameH or select(4, idle:getViewport())) * 0.5

		return v1, a3 + (v2 - (a7 or 0)) * (a5 or 1)
	end,
	drawLines = function(a1, a2, a3, a4)
		if not a1 then
			return
		end

		local lg = love.graphics
		local prevBlend, prevAlphaMode = lg.getBlendMode()
		local prevLineWidth = lg.getLineWidth()
		local prevR, prevG, prevB, prevA = lg.getColor()

		lg.setBlendMode("add")
		lg.setLineWidth(2)

		a3 = math.abs(a3 or 1)

		for i = 1, 4 do
			local v1 = i * math.pi * 0.5 + a4 * 0.8
			local v2 = (a4 * 1.4 + i * 0.25) % 1
			local v3 = 9 * a3 * (1 - v2)
			local v4 = a1 + math.cos(v1) * v3
			local v5 = a2 + math.sin(v1) * v3
			local v6 = math.min(1, v2 / 0.11199999999999999)
			local v7 = v6 * v6 * (3 - 2 * v6)

			lg.setColor(0.9, 0.95, 1, 0.55 * (1 - v2) * v7)

			local v8 = 4 * a3 * (1 - v2)

			lg.line(v4, v5, v4 + math.cos(v1) * v8, v5 + math.sin(v1) * v8)
		end

		lg.setLineWidth(prevLineWidth)
		lg.setBlendMode(prevBlend, prevAlphaMode)
		lg.setColor(prevR, prevG, prevB, prevA)
	end
}
