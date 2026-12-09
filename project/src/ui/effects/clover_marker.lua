-- Submodule: src.ui.effects.clover_marker

local witch_torch = require("src.ui.effects.witch_torch")
local joker_grin = require("src.ui.effects.joker_grin")

local M = {
	STYLE = "watermark",
	STYLES = {
		"frame",
		"glow",
		"watermark",
		"corners"
	},
	GREEN = {
		0.3,
		0.66,
		0.45
	},
	LIGHT = {
		0.44,
		0.86,
		0.56
	},
	KEG = {
		scale = 2,
		light = {
			0.98,
			0.6,
			0.26
		},
		icon = {
			1,
			0.9,
			0.78
		}
	}
}

local function fn1()
	for i, item in ipairs(M.STYLES) do
		if item == M.STYLE then
			return item
		end
	end

	return M.STYLES[1]
end

local function fn2(ui, rect, cell)
	local v1 = witch_torch.geometry(ui, rect)
	local col = v1.rects[cell.row] and v1.rects[cell.row][cell.col]
	local col2 = v1.cells[cell.row] and v1.cells[cell.row][cell.col]

	if not col or not col2 then
		return nil
	end

	return col, col2[1], col2[2]
end

function M.rect(ui, rect, cell, a1)
	if not rect or not cell or not a1 then
		return nil
	end

	if fn1() == "watermark" then
		local v1, v2, v3 = fn2(ui, rect, cell)

		if not v2 then
			return nil
		end

		local width = a1:getWidth()
		local height = a1:getHeight()

		return math.floor(v2 - width / 2 + 0.5), math.floor(v3 - height / 2 + 0.5), width, height, 1
	end

	local slot = ui and ui.slot or {}
	local v4 = rect.w / (slot.cols or 3)
	local v5 = rect.h / (slot.rows or 3)
	local v6 = math.max(0.5, math.floor(math.min(v4, v5) / a1:getWidth()) * 0.5)
	local width2 = a1:getWidth() * v6
	local height2 = a1:getHeight() * v6
	local v7 = rect.x + cell.col * v4 - width2 - 2
	local v8 = rect.y + (cell.row - 1) * v5 + 2

	if cell.col == (slot.cols or 3) then
		v7 = v7 + (slot.rightmostColOffsetPx or 0)
	end

	local gridFX = slot.gridFX

	if gridFX and gridFX.active then
		v7 = (gridFX.ax or 0) + (v7 - (gridFX.ax or 0)) * (gridFX.sx or 1) + (gridFX.jx or 0)
		v8 = (gridFX.ay or 0) + (v8 - (gridFX.ay or 0)) * (gridFX.sy or 1) + (gridFX.jy or 0)
	end

	return math.floor(v7 + 0.5), math.floor(v8 + 0.5), width2, height2, v6
end

local s1

local function fn3(a1, a2, a3, a4, light, a5)
	if a5 <= 0.003 then
		return
	end

	local lg = love.graphics

	if not s1 then
		local imgData = love.image.newImageData(64, 64)

		imgData:mapPixel(function(a6, a7)
			local v1 = (a6 + 0.5 - 32) / 32
			local v2 = (a7 + 0.5 - 32) / 32
			local distSq = v1 * v1 + v2 * v2

			return 1, 1, 1, distSq < 1 and math.exp(-distSq * 2.4) * (1 - distSq) or 0
		end)

		s1 = lg.newImage(imgData)

		s1:setFilter("linear", "linear")
	end

	lg.setColor(light[1], light[2], light[3], a5)
	lg.draw(s1, a1, a2, 0, a3 / 32, a4 / 32, 32, 32)
end

function M.drawBack(ui, rect, cell, img, a1, a2)
	if not rect or not cell then
		return
	end

	a1 = a1 or 1

	local v1, v2, v3 = fn2(ui, rect, cell)

	if not v1 then
		return
	end

	local lg = love.graphics
	local v4 = fn1()

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	if v4 == "frame" then
		lg.setColor(M.LIGHT[1], M.LIGHT[2], M.LIGHT[3], 0.2 * a1)
		lg.rectangle("fill", v1.x + 3, v1.y + 3, v1.w - 6, v1.h - 6)
	elseif v4 == "glow" then
		local now = 0.07 * math.sin((love.timer and love.timer.getTime() or 0) * math.pi * 2 / 2.4)

		fn3(v2, v3, v1.w * 0.7, v1.h * 0.7, M.LIGHT, (0.72 + now) * a1)
	elseif v4 == "watermark" then
		local px, py = lg.transformPoint(v1.x, v1.y)
		local px2, py2 = lg.transformPoint(v1.x + v1.w, v1.y + v1.h)

		lg.intersectScissor(math.floor(math.min(px, px2) + 0.5), math.floor(math.min(py, py2) + 0.5), math.max(0, math.floor(math.abs(px2 - px) + 0.5)), math.max(0, math.floor(math.abs(py2 - py) + 0.5)))

		local light = a2 and a2.light or M.LIGHT
		local icon = a2 and a2.icon or {
			0.82,
			1,
			0.86
		}
		local scale = a2 and a2.scale or 1

		fn3(v2, v3, v1.w * 0.7, v1.h * 0.7, light, 0.55 * a1)

		if img then
			local imgW, imgH = img:getDimensions()
			local v5 = joker_grin.spriteGlow(img)

			if v5 then
				lg.setColor(light[1], light[2], light[3], 0.6 * a1)
				lg.draw(v5.glow, v2, v3, 0, 1.2 * scale, 1.2 * scale, v5.pad + imgW / 2, v5.pad + imgH / 2)
			end

			lg.setColor(icon[1], icon[2], icon[3], 0.62 * a1)
			lg.draw(img, math.floor(v2 - imgW * scale / 2 + 0.5), math.floor(v3 - imgH * scale / 2 + 0.5), 0, scale, scale)
		end
	elseif v4 == "corners" then
		fn3(v2, v3, v1.w * 0.58, v1.h * 0.58, M.LIGHT, 0.32 * a1)
	end

	lg.pop()
end

function M.draw(ui, rect, cell, a1, a2, a3)
	if not rect or not cell or not a1 then
		return
	end

	a2 = a2 or 1

	local v1 = fn1()
	local lg = love.graphics

	lg.push("all")
	lg.setShader()

	local v2 = fn2(ui, rect, cell)

	if v2 and v1 == "frame" then
		local v3 = v2.x + 1
		local v4 = v2.y + 1
		local v5 = v2.w - 2
		local v6 = v2.h - 2
		local v7 = 2

		lg.setColor(M.GREEN[1], M.GREEN[2], M.GREEN[3], a2)
		lg.rectangle("fill", v3 + v7, v4, v5 - 2 * v7, v7)
		lg.rectangle("fill", v3 + v7, v4 + v6 - v7, v5 - 2 * v7, v7)
		lg.rectangle("fill", v3, v4 + v7, v7, v6 - 2 * v7)
		lg.rectangle("fill", v3 + v5 - v7, v4 + v7, v7, v6 - 2 * v7)
	elseif v2 and v1 == "corners" then
		local v8 = v2.x + 1
		local v9 = v2.y + 1
		local v10 = v2.w - 2
		local v11 = v2.h - 2
		local v12 = 2
		local v13 = 11

		lg.setColor(M.GREEN[1], M.GREEN[2], M.GREEN[3], a2)
		lg.rectangle("fill", v8, v9, v13, v12)
		lg.rectangle("fill", v8, v9 + v12, v12, v13 - v12)
		lg.rectangle("fill", v8, v9 + v11 - v12, v13, v12)
		lg.rectangle("fill", v8, v9 + v11 - v13, v12, v13 - v12)
		lg.rectangle("fill", v8 + v10 - v13, v9 + v11 - v12, v13, v12)
		lg.rectangle("fill", v8 + v10 - v12, v9 + v11 - v13, v12, v13 - v12)
	end

	local v14
	local v15
	local v16
	local v17
	local v18

	if v1 ~= "watermark" then
		local v19

		v14, v15, v16, v17, v19 = M.rect(ui, rect, cell, a1)

		if v14 and not a3 then
			lg.setColor(1, 1, 1, a2)
			lg.draw(a1, v14, v15, 0, v19, v19)
		end
	end

	lg.pop()

	return v14, v15, v16, v17
end

return M
