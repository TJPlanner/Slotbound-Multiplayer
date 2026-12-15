local filesystem = love and love.filesystem
local menuOnly = filesystem and filesystem.getInfo("web-menu.flag", "file") ~= nil
local solo = filesystem and filesystem.getInfo("web-solo.flag", "file") ~= nil
local randseedRelease = solo and filesystem.getInfo("web-randseed.flag", "file") ~= nil
local startupSmoke = filesystem and filesystem.getInfo("web-pas-startup-smoke.flag", "file") ~= nil
local startupRuntime = filesystem and filesystem.getInfo("web-pas-runtime.flag", "file") ~= nil
local writeSmoke = filesystem and filesystem.getInfo("web-pas-write-smoke.flag", "file") ~= nil
local writable = filesystem and filesystem.getInfo("web-pas-writable.flag", "file") ~= nil
local M = { enabled = menuOnly or solo, menuOnly = menuOnly, solo = solo, startupSmoke = startupSmoke, startupRuntime = startupRuntime, writeSmoke = writeSmoke, writable = writable }
M.randseedRelease = randseedRelease

local announced = false
local stageMusicRun = false
local stageMusicStage

function M.selectStageMusic(stage)
	if not solo or stage < 1 or stage > 6 then return end
	local bgm = _G["Stage" .. stage .. "Bgm"]
	if bgm and not bgm.src then
		bgm.loadDisabled, bgm.nextAttempt, bgm.loadAttempts, bgm.webFailureAttempt = false, 0, 0, 0
	end
	stageMusicRun = true
	stageMusicStage = stage
	print(("SLOTBOUND_STAGE_MUSIC_SELECT %d %s"):format(stage, filesystem.getSaveDirectory()))
end

function M.updateStageMusic(phase, transitioning)
	if not solo or not stageMusicRun then return end
	if phase == "menu" and not transitioning then
		stageMusicRun = false
		stageMusicStage = nil
		print("SLOTBOUND_STAGE_MUSIC_CANCEL")
	end
end

function M.prepareStageBgm(stage, bgm)
	if not solo then return true end
	if not bgm.src and stage ~= stageMusicStage then return false end
	local path = ("slotbound-stage%d.mp3"):format(stage)
	if not filesystem.getInfo(path, "file") then return false end
	bgm.path = path
	return true
end

function M.reportStageBgm(stage, bgm)
	if not solo then return end
	if bgm.src and not bgm.webReported then
		bgm.webReported = true
		print(("SLOTBOUND_STAGE_MUSIC_SOURCE %d"):format(stage))
	elseif not bgm.src and (bgm.loadAttempts or 0) > (bgm.webFailureAttempt or 0) then
		bgm.webFailureAttempt = bgm.loadAttempts
		print(("SLOTBOUND_STAGE_MUSIC_SOURCE_FAILED %d"):format(stage))
	end
end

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
	if writable then
		return "Return to the latest saved wave? This wave and recent progress will be replayed."
	end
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
