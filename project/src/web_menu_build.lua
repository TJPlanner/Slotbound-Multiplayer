local filesystem = love and love.filesystem
local menuOnly = filesystem and filesystem.getInfo("web-menu.flag", "file") ~= nil
local solo = filesystem and filesystem.getInfo("web-solo.flag", "file") ~= nil
local M = { enabled = menuOnly or solo, menuOnly = menuOnly, solo = solo }

local announced = false

function M.pauseRect(ui, battlefield, phase, tutorial, menu)
	if not solo or not ui or not ui.virtual or not ui.pauseOverlayState or not battlefield
		or (phase ~= "spin" and phase ~= "prep" and phase ~= "battle")
		or ui.pauseOverlayState.active or battlefield.gameOver
		or battlefield.classSelect or battlefield.awakeningModal
		or (battlefield.imprintModal and battlefield.imprintModal.active)
		or (ui._restartConfirm and ui._restartConfirm.active)
		or (ui._coreSelect and ui._coreSelect.active)
		or (ui._stoneActivated and ui._stoneActivated.active)
		or (ui._preSpinSeq and ui._preSpinSeq.active)
		or ui._shopMode or ui._stoneMode
		or (ui.slot and ui.slot.crookedFangSwap and ui.slot.crookedFangSwap.active)
		or (ui.slot and ui.slot.tricksterCubeTurn and ui.slot.tricksterCubeTurn.active)
		or (tutorial and ((tutorial.isOverlayVisible and tutorial.isOverlayVisible()) or (tutorial.isPending and tutorial.isPending())))
		or (menu and menu.collection and menu.collection.isOpen())
		or (_G.menuPlayTransition and _G.menuPlayTransition.active)
		or (package.loaded["src.ui.ranking"] and package.loaded["src.ui.ranking"].isOpen())
		or (package.loaded["src.ui.achievements"] and package.loaded["src.ui.achievements"].isOpen()) then
		return nil
	end
	return { x = ui.virtual.W - 100, y = 8, w = 92, h = 30 }
end

function M.drawPause(rect, ui, language)
	if not rect then return end
	love.graphics.push("all")
	love.graphics.setShader()
	love.graphics.setColor(0.18, 0.13, 0.18, 0.94)
	love.graphics.rectangle("fill", rect.x, rect.y, rect.w, rect.h, 4)
	love.graphics.setColor(0.9, 0.78, 0.58, 1)
	love.graphics.rectangle("line", rect.x, rect.y, rect.w, rect.h, 4)
	love.graphics.setFont(ui.font or love.graphics.getFont())
	love.graphics.printf(language.getText("menu_pause", _G.currentGameLang or "ko"),
		rect.x, rect.y + (rect.h - love.graphics.getFont():getHeight()) / 2, rect.w, "center")
	love.graphics.pop()
end

function M.returnWarning(language, lang)
	local key = "pause_mainmenu_confirm_web"
	local text = language.getText(key, lang or "en")
	return text == key and language.getText(key, "en") or text
end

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
