-- Submodule: src.ui.effects.native_projectile

return {
	draw = function(unit, a1, a2, a3, a4, fn, a5)
		if not unit or not a1 or not a1.quads or unit.alive == false then
			return
		end

		if unit.asset == "LichProjectile" or unit.asset == "LichProjectileGone" or unit.asset == "LichLordProjectile" or unit.asset == "LichLordProjectileGone" then
			return require("src.ui.effects").lich_bolt.draw(unit, a1, a2, a3, a4, fn, a5)
		end

		local quads = math.max(1, math.min(unit.frame or 1, a1.frames or #a1.quads))
		local quads2 = a1.quads[quads]

		if not quads2 then
			return
		end

		local bounds = a1.bounds and a1.bounds[quads]
		local v1 = bounds and bounds.x + bounds.w / 2 or (a1.frameW or 16) / 2
		local v2 = bounds and bounds.y + bounds.h / 2 or (a1.frameH or 16) / 2

		a3 = a3 or (unit.scale or 1) * (unit.flipX and -1 or 1)
		a4 = a4 or (unit.scale or 1) * (unit.flipY and -1 or 1)

		local bolt_fusion = unit.boltFusion and require("src.ui.effects").bolt_fusion

		if bolt_fusion then
			bolt_fusion.back(unit)
		end

		if not fn then
			love.graphics.setColor(1, 1, 1, unit.alpha or 1)
			love.graphics.draw(a2 or a1.image, quads2, unit.x, unit.y, unit.rot or 0, a3, a4, v1, v2)
		else
			fn(a2 or a1.image, quads2, unit.x, unit.y, a3, a4, unit.rot or 0, nil, a5, v1, v2)
		end
	end
}
