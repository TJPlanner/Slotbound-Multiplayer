local filesystem = love and love.filesystem
local menuOnly = filesystem and filesystem.getInfo("web-menu.flag", "file") ~= nil
local solo = filesystem and filesystem.getInfo("web-solo.flag", "file") ~= nil
local M = { enabled = menuOnly or solo, menuOnly = menuOnly }

local announced = false

function M.reportReady(menu, scaleX, scaleY, offsetX, offsetY)
	if announced then
		return
	end

	for _, button in ipairs(menu.buttons) do
		if button.id == "settings" and button.rect then
			local rect = button.rect
			print(string.format("SLOTBOUND_WEB_MENU_READY %d %d",
				math.floor(offsetX + (rect.x + rect.w / 2) * scaleX),
				math.floor(offsetY + (rect.y + rect.h / 2) * scaleY)))
			announced = true
			return
		end
	end
end

return M
