-- Submodule: src.ui.effects.ferret_courier

local M = {}

local function fn1(unit, a1)
	return a1 and a1.units and (a1.units[unit and unit.skin] or a1.units.Ferret or a1.units.페럿)
end

function M.opaqueBottomY(unit, a1)
	if not unit then
		return 0
	end

	local v1 = fn1(unit, a1)

	if not v1 then
		return tonumber(unit.y) or 0
	end

	local ferretAnim = unit.ferretAnim or "idle"
	local animations = v1.animations and v1.animations[ferretAnim]
	local frames = math.max(1, tonumber(animations and animations.frames) or 1)
	local v2 = ((tonumber(unit.frame) or 1) - 1) % frames + 1
	local bounds = v1.bounds and v1.bounds[ferretAnim] and v1.bounds[ferretAnim][v2]

	bounds = bounds or v1.bounds and v1.bounds.idle and v1.bounds.idle[1]

	local frameH = math.max(1, tonumber(v1.frameH) or 32)
	local scale = math.abs(tonumber(unit.scale) or 1)

	if not bounds then
		return (tonumber(unit.y) or 0) + frameH * scale * 0.5
	end

	return (tonumber(unit.y) or 0) + ((bounds.y or 0) + (bounds.h or frameH) - frameH * 0.5) * scale
end

function M.drawShadow(unit, a1, a2, a3)
	local v1 = fn1(unit, a1)

	if not unit or not v1 then
		return false
	end

	local frameW = math.max(1, tonumber(v1.frameW) or 32)
	local frameH = math.max(1, tonumber(v1.frameH) or 32)
	local scale = math.abs(tonumber(unit.scale) or (tonumber(a2) or 32) / frameW)
	local v2 = math.floor((tonumber(unit.x) or 0) + 0.5)
	local v3 = math.floor((tonumber(unit.y) or 0) + 0.5)
	local ferretReveal = math.max(0, math.min(1, tonumber(unit.alpha) or 1)) * math.max(0, math.min(1, tonumber(unit.ferretReveal) or 1))

	if ferretReveal <= 0 then
		return false
	end

	if _G.__slotDrawFerretCourierUnitShadow then
		_G.__slotDrawFerretCourierUnitShadow(v1, scale, v2, v3 + frameH * scale * 0.5, ferretReveal, a3)
	else
		love.graphics.setColor(0.05, 0.035, 0.04, 0.3 * ferretReveal)
		love.graphics.ellipse("fill", v2, v3 + frameH * scale * 0.3, frameW * scale * 0.24, math.max(1, frameH * scale * 0.055))
	end

	return true
end

function M.draw(unit, a1, a2, a3)
	local v1 = fn1(unit, a1)

	if not unit or not v1 or not v1.image then
		return false
	end

	local ferretAnim = unit.ferretAnim or "walk2"
	local animations = v1.animations and v1.animations[ferretAnim]
	local quads = v1.quads and v1.quads[ferretAnim]

	if not animations or not quads or not (#quads > 0) then
		return false
	end

	local frames = math.max(1, tonumber(animations.frames) or #quads)
	local v2

	if animations.loop ~= false then
		v2 = ((tonumber(unit.frame) or 1) - 1) % frames + 1
	else
		v2 = math.max(1, math.min(frames, tonumber(unit.frame) or 1))
	end

	local quad = quads[v2]

	if not quad then
		return false
	end

	local frameW = math.max(1, tonumber(v1.frameW) or 32)
	local frameH = math.max(1, tonumber(v1.frameH) or 32)
	local scale = tonumber(unit.scale) or (tonumber(a2) or 32) / frameW
	local v3 = (tonumber(unit.ferretFacing) or 1) < 0 and -1 or 1
	local v4 = math.floor((tonumber(unit.x) or 0) + 0.5)
	local v5 = math.floor((tonumber(unit.y) or 0) + 0.5)
	local alpha = math.max(0, math.min(1, tonumber(unit.alpha) or 1))
	local ferretReveal = math.max(0, math.min(1, tonumber(unit.ferretReveal) or 1))
	local v6 = v5
	local v7 = frameW * math.abs(scale)
	local v8 = frameH * math.abs(scale)
	local prevBlend, prevAlphaMode = love.graphics.getBlendMode()

	love.graphics.setBlendMode("alpha")

	if alpha > 0 and ferretReveal > 0 then
		local scissorX, scissorY, scissorW, scissorH = love.graphics.getScissor()

		if ferretReveal < 0.999 then
			local v9 = math.max(1, math.ceil(v8 * ferretReveal))

			love.graphics.intersectScissor(math.floor(v4 - v7 * 0.5), math.floor(v6 + v8 * 0.5 - v9), math.max(1, math.ceil(v7)), v9)
		end

		love.graphics.setColor(1, 1, 1, alpha)
		love.graphics.draw(v1.image, quad, v4, v6, 0, scale * v3, scale, frameW * 0.5, frameH * 0.5)

		if not scissorX then
			love.graphics.setScissor()
		else
			love.graphics.setScissor(scissorX, scissorY, scissorW, scissorH)
		end
	end

	if unit._shrinkScalePoof and _G.Render2 and _G.Render2.drawUnitScalePoof then
		_G.Render2.drawUnitScalePoof(unit, v1.image, quad, v4, v6, 0, scale * v3, scale, frameW * 0.5, frameH * 0.5)
	end

	love.graphics.setBlendMode(prevBlend, prevAlphaMode)
	love.graphics.setColor(1, 1, 1, 1)

	return true
end

return M
