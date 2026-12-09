-- Submodule: src.ui.effects.incoming_preview

local M = {
	PULSE_HZ = 0.55,
	FADE_IN = 0.2,
	FADE_OUT = 0.25,
	visibility = function(a1)
		return a1 * a1 * (3 - 2 * a1)
	end
}

function M.draw(ui, rect, a1, cell, a2, a3, distFn, shader)
	if a3 and a3.cycle then
		return nil
	end

	if not ui or not ui.slot or not rect or not a1 then
		return
	end

	local now = love.timer.getTime()
	local cols = math.max(1, tonumber(ui.slot.cols or 3) or 3)
	local col = cell and math.floor(tonumber(cell.col or 0) or 0) or 0
	local symbol = cell and cell.symbol or nil
	local v1 = col >= 1 and col <= cols and (symbol == "W" or symbol == "A" or symbol == "S" or symbol == "M" or symbol == "H" or symbol == "D" or symbol == "Joker") and distFn(a1, symbol) ~= nil

	if v1 then
		if not a2 or a2.col ~= col or a2.symbol ~= symbol then
			a2 = {
				alpha = 0,
				col = col,
				symbol = symbol,
				lastT = now
			}
		end

		a2.direction = a3 and a3.direction == -1 and -1 or 1
	elseif not a2 then
		return
	end

	local v2 = math.max(0, math.min(0.1, now - (a2.lastT or now)))

	a2.lastT = now

	if v1 then
		a2.alpha = math.min(1, (a2.alpha or 0) + v2 / M.FADE_IN)
	else
		a2.alpha = math.max(0, (a2.alpha or 0) - v2 / M.FADE_OUT)

		if a2.alpha <= 0 then
			return
		end
	end

	local v3 = M.visibility(a2.alpha)
	local col2 = a2.col
	local symbol2 = a2.symbol
	local v4 = distFn(a1, symbol2)

	if not v4 then
		return
	end

	local v5 = rect.w / cols
	local rows = math.max(1, tonumber(ui.slot.rows or 3) or 3)
	local v6 = rect.h / rows
	local v7 = math.floor(math.min(v5, v6) * 0.72)
	local v8 = rect.x + (col2 - 1) * v5

	if col2 == cols then
		v8 = v8 + (tonumber(ui.slot.rightmostColOffsetPx or 0) or 0)
	end

	local v9 = math.floor(v8 + v5 * 0.5 + 0.5)
	local v10 = math.floor(rect.y + (a2.direction == -1 and rect.h + v6 * 0.5 or -v6 * 0.5) + 0.5)
	local v11 = math.floor(v9 - v7 * 0.5 + 0.5)
	local v12 = math.floor(v10 - v7 * 0.5 + 0.5)
	local width = v4:getWidth()
	local height = v4:getHeight()
	local v13 = math.floor(v7 * 0.1)
	local v14 = math.max(1, v7 - v13 * 2)
	local v15 = math.max(1, v7 - v13 * 2)
	local v16 = math.max(1, math.min(math.floor(v14 / width), math.floor(v15 / height)))

	if not shader then
		return a2
	end

	local prevShader = love.graphics.getShader()
	local prevBlend, prevAlphaMode = love.graphics.getBlendMode()
	local v17 = 0.5 + 0.5 * math.sin(now * math.pi * 2 * M.PULSE_HZ)
	local scale = math.max(1, math.floor((ui.scale or 1) + 0.5))
	local v18 = {
		0.54,
		0.8,
		0.82
	}
	local v19 = {
		0.72,
		0.64,
		0.88
	}
	local v20 = {
		v18[1] + (v19[1] - v18[1]) * v17,
		v18[2] + (v19[2] - v18[2]) * v17,
		v18[3] + (v19[3] - v18[3]) * v17
	}

	love.graphics.setShader(shader)
	love.graphics.setBlendMode("add", "alphamultiply")
	shader:send("u_tint", v20)
	shader:send("u_alpha", (0.07 + v17 * 0.04) * v3)
	love.graphics.setColor(1, 1, 1, 1)
	love.graphics.draw(v4, v11 - scale, v12, 0, v16, v16)
	love.graphics.draw(v4, v11 + scale, v12, 0, v16, v16)
	love.graphics.draw(v4, v11, v12 - scale, 0, v16, v16)
	love.graphics.draw(v4, v11, v12 + scale, 0, v16, v16)
	love.graphics.setBlendMode("alpha", "alphamultiply")
	shader:send("u_alpha", (0.62 + v17 * 0.12) * v3)
	love.graphics.setColor(1, 1, 1, 1)
	love.graphics.draw(v4, v11, v12, 0, v16, v16)
	love.graphics.setShader()
	love.graphics.setBlendMode("add", "alphamultiply")

	for i = 1, 2 do
		local v21 = (now * 0.22 + (i - 1) * 0.5) % 1
		local v22 = i == 1 and -1 or 1
		local v23 = math.floor(v9 + v22 * v7 * 0.42 + math.sin(now * 1.4 + i * 2.1) * scale + 0.5)
		local v24 = math.floor(v12 + v7 * (0.78 - v21 * 0.72) + 0.5)
		local sinA = math.sin(v21 * math.pi) * 0.55 * v3

		love.graphics.setColor(v20[1], v20[2], v20[3], sinA)
		love.graphics.rectangle("fill", v23, v24, scale, scale)
	end

	love.graphics.setBlendMode(prevBlend, prevAlphaMode)
	love.graphics.setShader(prevShader)
	love.graphics.setColor(1, 1, 1, 1)

	return a2
end

return M
