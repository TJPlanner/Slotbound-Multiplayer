-- Submodule: src.ui.widgets.vertical_gradient

local M = {}
local s1

function M.get()
	if not s1 then
		local imgData = love.image.newImageData(1, 256)

		for i = 0, 255 do
			imgData:setPixel(0, i, 1, 1, 1, i / 255)
		end

		s1 = love.graphics.newImage(imgData)

		s1:setFilter("linear", "linear")
		s1:setWrap("clamp", "clamp")
		imgData:release()
	end

	return s1
end

return M
