-- Submodule: src.game.combat.crystal_barrier

local M = {
	rects = function(a1, a2, a3)
		a3 = a3 or a1.ui and a1.ui.battle and a1.ui.battle.allySize32 or 32

		local joined = table.concat({
			a2.x or 0,
			a2.y or 0,
			a3,
			a2._crystalGuardWallRiseT or 0,
			a2._crystalGuardWallRiseDur or 0.48,
			a2._crystalGuardWallT or 0,
			a2.hitShake and a2.hitShake.t or -1,
			a2.hitShake and a2.hitShake.amp or 0
		}, ":")

		if a2._crystalSolidKey ~= joined then
			a2._crystalSolidRects = require("src.ui.effects").crystal_guard_barrier.solidRects(a2, a3)
			a2._crystalSolidKey = joined
		end

		return a2._crystalSolidRects
	end
}

function M.updateCollider(a1, a2, a3)
	local huge = math.huge
	local huge2 = math.huge
	local v1 = -math.huge
	local v2 = -math.huge

	for i, rect in ipairs(M.rects(a1, a2, a3)) do
		huge, huge2 = math.min(huge, rect.x), math.min(huge2, rect.y)
		v1, v2 = math.max(v1, rect.x + rect.w), math.max(v2, rect.y + rect.h)
	end

	a2.colX, a2.colY, a2.colW, a2.colH = huge, huge2, v1 - huge, v2 - huge2
	a2._bodyColX, a2._bodyColY, a2._bodyColW, a2._bodyColH = huge, huge2, v1 - huge, v2 - huge2
	a2._visCenterXOff, a2._visCenterYOff = (huge + v1) / 2 - a2.x, (huge2 + v2) / 2 - a2.y
	a2._visWidth = v1 - huge
end

function M.overlaps(self, unit, target, a1)
	if not unit.alive or unit.dying or not ((unit.hp or 0) > 0) or not target or not target.colX or not target.colY or not target.colW or not target.colH then
		return false
	end

	local v1 = a1
	local v2
	local v3

	if v1 then
		v2 = v1.quads and v1.quads[target.frame or 1]
		v3 = v1.bounds and v1.bounds[target.frame or 1]
	else
		local v4 = target.side == "ally" and self.getUnitAssetForAlly or self.getUnitAssetForEnemy

		v1 = v4 and v4(self, target)

		if v1 then
			local name = target.anim and target.anim.name or "idle"

			if not v1.animations or not v1.animations[name] then
				name = "idle"
			end

			local frames = v1.animations and v1.animations[name] and v1.animations[name].frames or 1
			local frame = math.max(1, math.min(frames, target.anim and target.anim.frame or 1))

			v2 = v1.quads and v1.quads[name] and v1.quads[name][frame]
			v3 = v1.bounds and v1.bounds[name] and v1.bounds[name][frame]
		end
	end

	local imageData = v1 and v1.imageData and v2 and v3
	local v5 = 0
	local v6 = 0

	if imageData then
		v5, v6 = v2:getViewport()
	end

	for i, rect in ipairs(M.rects(self, unit)) do
		local colX = math.max(rect.x, target.colX)
		local colY = math.max(rect.y, target.colY)
		local colW = math.min(rect.x + rect.w, target.colX + target.colW)
		local colH = math.min(rect.y + rect.h, target.colY + target.colH)

		if colX < colW and colY < colH then
			if not imageData then
				return not a1
			end

			for j = math.floor(colY), math.ceil(colH) - 1 do
				for k = math.floor(colX), math.ceil(colW) - 1 do
					local v7 = k + 0.5
					local v8 = j + 0.5

					if colX <= v7 and v7 < colW and colY <= v8 and v8 < colH then
						local v9
						local v10

						if a1 then
							local rot = target.rot or 0
							local v11 = v7 - math.floor((target.x or 0) + 0.5)
							local v12 = v8 - math.floor((target.y or 0) + 0.5)
							local scale = math.max(1e-09, target.scale or 1)
							local v13 = v3.x + v3.w / 2
							local v14 = v3.y + v3.h / 2

							v9 = v13 + (math.cos(rot) * v11 + math.sin(rot) * v12) / scale
							v10 = v14 + (-math.sin(rot) * v11 + math.cos(rot) * v12) / scale

							if target.flipX then
								v9 = 2 * v13 - v9
							end

							if target.flipY then
								v10 = 2 * v14 - v10
							end
						else
							v9 = (v7 - target.colX) / target.colW * v3.w

							if (target.facing or 1) < 0 then
								v9 = v3.w - v9
							end

							v9 = v9 + v3.x
							v10 = v3.y + (v8 - target.colY) / target.colH * v3.h
						end

						if v9 >= v3.x and v10 >= v3.y and v9 < v3.x + v3.w and v10 < v3.y + v3.h then
							local pxR, pxG, pxB, pxA = v1.imageData:getPixel(v5 + math.floor(v9), v6 + math.floor(v10))

							if pxA > 0 then
								return true, v7, v8
							end
						end
					end
				end
			end
		end
	end

	return false
end

return M
