-- Submodule: src.ui.widgets.fps_counter

local M = {}
local s1

local function fn1()
	if s1 then
		return s1
	end

	if love and love.graphics and love.graphics.newFont then
		local ok, res = pcall(love.graphics.newFont, 16)

		if ok then
			s1 = res
		end
	end

	return s1 or love.graphics and love.graphics.getFont and love.graphics.getFont()
end

function M.draw()
	if not love or not love.graphics or not love.timer or not love.timer.getFPS then
		return
	end

	local v1 = fn1()

	if not v1 then
		return
	end

	local v2 = math.max(0, math.floor((tonumber(love.timer.getFPS()) or 0) + 0.5))
	local formatted = ("FPS: %d"):format(v2)
	local v3 = 8
	local v4 = 8
	local v5 = 7
	local v6 = 4
	local width = v1:getWidth(formatted) + v5 * 2
	local height = v1:getHeight() + v6 * 2

	love.graphics.push("all")
	love.graphics.setCanvas()
	love.graphics.origin()
	love.graphics.setShader()
	love.graphics.setScissor()
	love.graphics.setStencilTest()
	love.graphics.setBlendMode("alpha", "alphamultiply")
	love.graphics.setFont(v1)
	love.graphics.setColor(0.025, 0.03, 0.07, 0.86)
	love.graphics.rectangle("fill", v3, v4, width, height)
	love.graphics.setColor(0.44, 0.48, 0.7, 0.95)
	love.graphics.rectangle("line", v3 + 0.5, v4 + 0.5, width - 1, height - 1)
	love.graphics.setColor(0, 0, 0, 0.8)
	love.graphics.print(formatted, v3 + v5 + 1, v4 + v6 + 1)
	love.graphics.setColor(0.92, 0.94, 1, 1)
	love.graphics.print(formatted, v3 + v5, v4 + v6)
	love.graphics.pop()
end

return M
