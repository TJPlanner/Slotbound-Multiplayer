-- Submodule: src.game.projectiles.ground_sprite_mask

local imp_explosion = require("src.game.projectiles.imp_explosion")

return {
	hitsTarget = function(unit, a1, a2, target, a3)
		if not unit or not a1 or not a1.imageData or not target or not a3 or not a3.imageData or not target.colX or not target.colY or not target.colW or not target.colH then
			return false
		end

		local quads = a1.quads and a1.quads[a2]

		if not quads then
			return false
		end

		local qx, qy, qw, qh = quads:getViewport()
		local bounds = a1.bounds and a1.bounds[a2]
		local originX = unit.originX or qw / 2
		local originY = unit.originY or unit.opaqueBottomAnchor and bounds and bounds.y + bounds.h or qh
		local scale = unit.scale or 2

		if scale <= 0 then
			return false
		end

		local v1 = (unit.flipX or (unit.facing or 1) < 0) and -1 or 1
		local v2 = math.floor((unit.x or 0) + 0.5)
		local v3 = math.floor((unit.y or 0) + 0.5)
		local name = target.anim and target.anim.name or "idle"

		if not a3.quads or not a3.quads[name] then
			name = "idle"
		end

		local frames = a3.animations and a3.animations[name] and a3.animations[name].frames or 1
		local frame = math.max(1, math.min(target.anim and target.anim.frame or 1, frames))
		local quads2 = a3.quads and a3.quads[name] and a3.quads[name][frame]
		local bounds2 = a3.bounds and a3.bounds[name] and a3.bounds[name][frame]

		if not quads2 or not bounds2 or not (bounds2.w > 0) or not (bounds2.h > 0) or not (target.colW > 0) or not (target.colH > 0) then
			return false
		end

		local qx2, qy2 = quads2:getViewport()
		local v4 = target.colW / bounds2.w
		local v5 = target.colH / bounds2.h
		local v6 = target.colX + imp_explosion.getVisualOffsetX(target)
		local colY = target.colY

		for i = 0, qh - 1 do
			for j = 0, qw - 1 do
				local pxR, pxG, pxB, pxA = a1.imageData:getPixel(qx + j, qy + i)

				if pxA > 0 then
					local v7 = v2 + (v1 > 0 and j - originX or originX - j - 1) * scale
					local v8 = v3 + (i - originY) * scale
					local v9 = math.max(v7, v6)
					local colW = math.min(v7 + scale, v6 + target.colW)
					local v10 = math.max(v8, colY)
					local colH = math.min(v8 + scale, colY + target.colH)

					if v9 < colW and v10 < colH then
						local v11 = math.max(0, math.floor((v9 - v6) / v4))
						local v12 = math.min(bounds2.w - 1, math.ceil((colW - v6) / v4) - 1)
						local v13 = math.max(0, math.floor((v10 - colY) / v5))
						local v14 = math.min(bounds2.h - 1, math.ceil((colH - colY) / v5) - 1)

						for k = v13, v14 do
							for i2 = v11, v12 do
								local v15 = (target.facing or 1) < 0 and bounds2.w - 1 - i2 or i2
								local pxR2, pxG2, pxB2, pxA2 = a3.imageData:getPixel(qx2 + bounds2.x + v15, qy2 + bounds2.y + k)

								if pxA2 > 0 then
									return true
								end
							end
						end
					end
				end
			end
		end

		return false
	end
}
