-- Submodule: src.ui.widgets.progress_bar

local M = {}

local function fn1(bloomProgress)
	bloomProgress = tonumber(bloomProgress) or 0

	if bloomProgress < 0 then
		return 0
	end

	if bloomProgress > 1 then
		return 1
	end

	return bloomProgress
end

function M.drawTrack(rect)
	rect = rect or {}

	local bgColor = rect.bgColor or {
		0.05,
		0.05,
		0.05,
		0.85
	}
	local alphaMul = tonumber(rect.alphaMul) or 1

	love.graphics.setColor(bgColor[1] or 0, bgColor[2] or 0, bgColor[3] or 0, (bgColor[4] or 1) * alphaMul)
	love.graphics.rectangle("fill", rect.x or 0, rect.y or 0, math.max(0, tonumber(rect.w) or 0), math.max(0, tonumber(rect.h) or 0))
end

function M.drawFill(rect)
	rect = rect or {}

	local v1 = tonumber(rect.x) or 0
	local v2 = tonumber(rect.y) or 0
	local v3 = math.max(0, tonumber(rect.w) or 0)
	local v4 = math.max(0, tonumber(rect.h) or 0)
	local v5 = fn1(rect.progress)
	local v6 = v3 * v5

	if v6 <= 0 or v4 <= 0 then
		return 0
	end

	local fillColor = rect.fillColor or {
		0.2,
		0.8,
		0.4,
		0.95
	}
	local alphaMul = tonumber(rect.alphaMul) or 1

	love.graphics.setColor(fillColor[1] or 1, fillColor[2] or 1, fillColor[3] or 1, (fillColor[4] or 1) * alphaMul)
	love.graphics.rectangle("fill", v1, v2, v6, v4)

	local bloom = rect.bloom

	if bloom == false then
		return v6
	end

	if bloom == nil or bloom.enabled ~= false then
		local bloomProgress = rect.bloomProgress

		if bloomProgress == nil then
			bloomProgress = v5
		end

		local v7 = v3 * fn1(bloomProgress)

		if v7 <= 0 then
			return v6
		end

		bloom = bloom or {}

		local color = bloom.color or rect.previewColor or fillColor
		local alpha = tonumber(bloom.alpha) or 0.16
		local pulseAmp = tonumber(bloom.pulseAmp) or 0
		local pulseHz = tonumber(bloom.pulseHz) or 0
		local expand = tonumber(bloom.expand) or 6
		local layers = math.max(1, math.floor(tonumber(bloom.layers) or 12))
		local softness = tonumber(bloom.softness) or 2.4
		local v8 = 1

		if pulseAmp > 0 and pulseHz > 0 then
			v8 = 0.5 + 0.5 * math.sin(love.timer.getTime() * (math.pi * 2) * pulseHz)
		end

		local v9 = (alpha + pulseAmp * v8) * alphaMul
		local v10 = color[1] or 1
		local v11 = color[2] or 1
		local v12 = color[3] or 1
		local v13 = color[4] or 1
		local prevBlend, prevAlphaMode = love.graphics.getBlendMode()

		love.graphics.setBlendMode("add", "alphamultiply")

		local v14 = expand * (tonumber(rect.scale) or 1)

		for i = 1, layers do
			local v15 = (i - 0.5) / layers
			local v16 = v14 * v15^1.05
			local v17 = v9 * math.exp(-v15 * softness) * 0.7

			love.graphics.setColor(v10, v11, v12, v13 * v17)

			local v18 = math.max(2, v4 * 0.6 + v16)

			love.graphics.rectangle("fill", v1 - v16, v2 - v16, v7 + v16 * 2, v4 + v16 * 2, v18, v18)
		end

		love.graphics.setBlendMode(prevBlend or "alpha", prevAlphaMode or "alphamultiply")
	end

	return v6
end

function M.drawGrid(rect)
	rect = rect or {}

	local steps = math.max(1, math.floor(tonumber(rect.steps) or 1))

	if steps <= 1 then
		return
	end

	local v1 = tonumber(rect.x) or 0
	local v2 = tonumber(rect.y) or 0
	local v3 = math.max(0, tonumber(rect.w) or 0)
	local v4 = math.max(0, tonumber(rect.h) or 0)
	local gridColor = rect.gridColor or {
		0,
		0,
		0,
		0.15
	}
	local cellTintColor = rect.cellTintColor
	local alphaMul = tonumber(rect.alphaMul) or 1

	if cellTintColor then
		love.graphics.setColor(cellTintColor[1] or 0, cellTintColor[2] or 0, cellTintColor[3] or 0, (cellTintColor[4] or 1) * alphaMul)

		for i = 2, steps, 2 do
			local v5 = math.floor(v1 + v3 / steps * (i - 1))
			local v6 = math.floor(v1 + v3 / steps * i)

			love.graphics.rectangle("fill", v5, v2, math.max(0, v6 - v5), v4)
		end
	end

	love.graphics.setColor(gridColor[1] or 0, gridColor[2] or 0, gridColor[3] or 0, (gridColor[4] or 1) * alphaMul)

	for j = 1, steps - 1 do
		local v7 = math.floor(v1 + v3 / steps * j)

		love.graphics.rectangle("fill", v7, v2, 1, v4)
	end
end

function M.draw(rect)
	M.drawTrack(rect)

	local v1 = M.drawFill(rect)

	M.drawGrid(rect)

	return v1
end

return M
