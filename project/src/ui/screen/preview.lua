-- Submodule: src.ui.screen.preview

local M = {}
local s1 = false
local s2
local s3 = 3000
local s4 = 2000

function M.toggle()
	s1 = not s1

	return s1
end

function M.layout(screenW, screenH, a1, a2)
	if not s1 or screenW <= 0 or screenH <= 0 then
		return nil
	end

	local v1 = math.min(screenW / s3, screenH / s4)
	local weight = s3 * v1
	local v2 = s4 * v1
	local v3 = (screenW - weight) * 0.5
	local v4 = (screenH - v2) * 0.5
	local v5 = math.min(s3 / a1, s4 / a2)

	return {
		x = v3,
		y = v4,
		w = weight,
		h = v2,
		scale = v5 * v1,
		gameX = v3 + math.floor((s3 - a1 * v5) * 0.5 + 0.5) * v1,
		gameY = v4 + math.floor((s4 - a2 * v5) * 0.5 + 0.5) * v1
	}
end

function M.draw()
	if not s1 then
		return
	end

	local lg = love.graphics
	local screenW = lg.getWidth()
	local screenH = lg.getHeight()
	local v1 = M.layout(screenW, screenH, 640, 360)

	if not v1 then
		return
	end

	if not s2 then
		s2 = lg.newFont(14)
	end

	lg.push("all")
	lg.origin()
	lg.setShader()
	lg.setScissor()
	lg.setStencilTest()
	lg.setBlendMode("alpha", "alphamultiply")
	lg.setColor(0.12, 0.14, 0.18, 1)
	lg.rectangle("fill", 0, 0, v1.x, screenH)
	lg.rectangle("fill", v1.x + v1.w, 0, screenW - v1.x - v1.w, screenH)
	lg.rectangle("fill", v1.x, 0, v1.w, v1.y)
	lg.rectangle("fill", v1.x, v1.y + v1.h, v1.w, screenH - v1.y - v1.h)
	lg.setColor(0.5, 0.7, 0.9, 1)
	lg.setLineWidth(1)
	lg.setLineStyle("rough")
	lg.rectangle("line", v1.x + 0.5, v1.y + 0.5, v1.w - 1, v1.h - 1)
	lg.setFont(require("src.data.font_resolver").developerFont(_G.ui and _G.ui.font or s2))
	lg.printf(require("src.data.language").getText("display_preview_hint", "ko"), v1.x + 8, v1.y + 8, v1.w - 16, "center")
	lg.pop()
end

return M
