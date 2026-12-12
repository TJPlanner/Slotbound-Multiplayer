local writeSmoke = love.filesystem.getInfo("web-pas-write-smoke.flag", "file") ~= nil
	or love.filesystem.getInfo("web-pas-writable-smoke.flag", "file") ~= nil
if love.filesystem.getInfo("web-pas-runtime.flag", "file") and not writeSmoke then
	local update = love.update
	local keypressed = love.keypressed
	local reported = false
	local settingsReported = false
	function love.keypressed(key, ...)
		if key == "f5" and love.filesystem.getInfo("web-pas-writable.flag", "file")
			and love.filesystem.getInfo("slotbound-test-observer", "file") then
			assert(not require("src.save").save({ originite = 123 }, true), "unexpected synchronous save acknowledgement")
			print("SLOTBOUND_PAS_NATIVE_WRITE")
			return
		end
		return keypressed(key, ...)
	end
	function love.update(dt)
		update(dt)
		if not reported and love.filesystem.getInfo("slotbound-test-observer", "file") then
			local menu = require("src.ui.mainmenu")
			local slot = RunSaveSlots[2]
			print(("SLOTBOUND_PAS_STARTUP_LOADED unlock=%s slot=%s wave=%s"):format(
				tostring((menu.stageSelect.unlockedStages or {})[2] == true),
				tostring(slot ~= nil), tostring(slot and slot.wave or 0)))
			reported = true
			print("SLOTBOUND_PAS_VSYNC " .. tostring(ui.menuSettings.vsyncEnabled ~= false))
		end
		if not settingsReported and love.filesystem.getInfo("slotbound-test-observer", "file") then
			local view = __slotPadSettingsView()
			if view and view.settled then
				for i, item in ipairs(view.items) do
					if item.key == "resetSaveData" then
						print("SLOTBOUND_PAS_RESET_DISABLED " .. tostring(item.disabled))
					end
					if item.key == "vsyncEnabled" then
						local x, y = __slotSettingsRowAnchor(item, view.cx, view.cw,
							view.cy + (i - 1) * view.rowH - view.scrollY, view.hasScrollbar, view.items)
						if y >= view.cy and y <= view.cy + view.ch then
							print(("SLOTBOUND_PAS_VSYNC_CONTROL %.2f %.2f"):format(
								x * (screenScaleX or screenScale) + screenOffsetX,
								y * (screenScaleY or screenScale) + screenOffsetY))
							settingsReported = true
						end
					end
				end
			end
		end
	end
	return
end
if love.filesystem.getInfo("web-pas-startup-smoke.flag", "file") then
	local read = love.filesystem.read
	function love.filesystem.read(path, ...)
		local marker = "slotbound-pas-startup/fail-read"
		if path == "slotbound-pas-startup/data" and love.filesystem.getInfo(marker, "file") then
			love.filesystem.remove(marker)
			return nil, "injected test read failure"
		end
		return read(path, ...)
	end
end
local originalUpdate = love.update
local step = "menu"
local frames = 0
local spins = 0
local waveOutcome
local checkpointMode = false
local checkpointSave
local checkpointSource, decodedSave
local sentCheckpoints = {}
local beforeCoins, beforeSpins, beforeRoster
local startCheckpointRequested = false
local sizeMatrixMode = false
local waveCheckpointMode = false
local autoPasMode, autoMidwaveSaved, autoForfeitMode, autoEndlessMode, autoReturnMode = false, false, false, false, false
local autoDefeatMode, autoVictoryMode, terminalBalance = false, false, nil
local autoCallbackFailure, callbackFailureReached = false, false
local waveOtherCampaign, waveOtherEndless, waveRestoreCoins, waveRestoreJungsu
local wave2Settlement, wave2SettlementCount = nil, 0
local captureWaveCallback, waveCallbackSource, waveCallbackState
local tutorial = require("src.ui.tutorial")
local imprint = require("src.ui.imprint")
local archer
local victim
local archerPinned
local menu = require("src.ui.mainmenu")
local mode = require("src.ui.flow").mode_select
local guided = "play"
local originalKeypressed = love.keypressed
function love.keypressed(key, ...)
	if (key == "f10" or key == "f11" or key == "f12") and writeSmoke then
		local index = key == "f10" and 1 or key == "f11" and 2 or 3
		local bytes = assert(love.filesystem.read("slotbound-host-checkpoint"))
		assert(bytes == sentCheckpoints[index], "host checkpoint bytes differ from native save")
		print(("SLOTBOUND_WRITE_HOST_BYTES_OK %d"):format(index))
		return
	end
	if (key == "f8" or key == "f9") and step == "menu" and guided == "mode" then
		checkpointMode, startCheckpointRequested = true, true
		sizeMatrixMode = key == "f9"
		return
	end
	if key == "f7" and step == "menu" and guided == "mode" then
		waveCheckpointMode, startCheckpointRequested = true, true
		return
	end
	if (key == "f6" or key == "f4" or key == "f3" or key == "f2" or key == "f1" or key == "f5"
		or key == "v" or key == "x" or key == "z")
		and writeSmoke and step == "menu" and guided == "mode" then
		autoPasMode, __slotAutoPasWaveTracer, startCheckpointRequested = true, true, true
		autoForfeitMode = key == "f4"
		autoDefeatMode = key == "f1" or key == "f5" or key == "x"
		autoVictoryMode = key == "v" or key == "z"
		autoCallbackFailure = key == "x" or key == "z"
		autoEndlessMode = key == "f3" or key == "f5"
		autoReturnMode = key == "f2"
		local save = require("src.save")
		local original = save.save
		save.save = function(data, tracer)
			if tracer then
				local bytes = "return " .. save.serialize(data)
				local decoded = assert(require("src.data.safe_lua_table").decode(bytes))
				local index = #sentCheckpoints + 1
				local snap = autoEndlessMode and decoded.endless.runSaves[1] or decoded.runSaves[1]
				if index == 2 and (autoDefeatMode or autoVictoryMode) then
					assert(snap == nil and battlefield.gameOver, "terminal checkpoint did not clear the run")
					assert(decoded.originite == menu.getOriginiteAmount() and decoded.originite >= 23,
						"terminal checkpoint missed settled reward")
					assert(decoded.runSaves[2] and decoded.endless.runSaves[2], "terminal checkpoint lost other slots")
					if autoEndlessMode then
						assert(decoded.endless.best[1] and #decoded.endless.recent == 1, "endless result not saved")
					end
					if autoVictoryMode then
						assert(decoded.clearedDifficulties[1][1] == true, "campaign clear not saved")
					end
					terminalBalance = decoded.originite
				elseif index == 3 and autoForfeitMode then
					assert(snap == nil and battlefield.gameOver, "terminal checkpoint did not clear the run")
				else
					assert(index <= 2 and snap and snap.stage == 1 and snap.wave == index, "wrong automatic checkpoint")
				end
				sentCheckpoints[index] = bytes
				print(("SLOTBOUND_AUTO_CAPTURE %d wave=%d"):format(index, snap and snap.wave or 0))
			end
			return original(data, tracer)
		end
		return
	end
	return originalKeypressed(key, ...)
end
local guidedFrames = 0
local promptDrawn = false
local modalSignaled = false
local webMenu = require("src.web_menu_build")
local startupReported = false
local pauseStage
local pausedClock
local observeEarlyDraw
local observeGuidedBattleDraw
local observeGuidedBattle
local mouseMoves, moveBaseline = 0, 0
local originalMouseMoved = love.mousemoved
function love.mousemoved(...)
	mouseMoves = mouseMoves + 1
	return originalMouseMoved(...)
end

local function signalPosition(signal, x, y)
	print(("%s %.2f %.2f"):format(signal, x * (screenScaleX or screenScale) + screenOffsetX, y * (screenScaleY or screenScale) + screenOffsetY))
end

local function signalRect(name, rect)
	signalPosition(name, rect.x + rect.w / 2, rect.y + rect.h / 2)
end

local originalTutorialDraw = tutorial.draw
function tutorial.draw(...)
	originalTutorialDraw(...)
	local _, state = debug.getupvalue(tutorial.getStep, 1)
	if guided == "prompt" and tutorial.isActive() and state.t >= 0.99 and state.buttons
		and state.buttons.start and state.buttons.skip then
		assert(phase == "spin" and battlefield.stage == 1 and battlefield.difficulty == 1, "wrong guided run")
		assert(require("src.game.machines").get() == "nudge", "wrong guided machine")
		local start
		for _, rect in ipairs(tutorial.padTargets(ui)) do
			if rect.id == "start" then start = rect end
		end
		assert(start, "tutorial Start target missing")
		signalRect("SLOTBOUND_WEB_GUIDED_PROMPT", start)
		promptDrawn = true
		guided = "start"
	end
	if observeEarlyDraw then observeEarlyDraw(state) end
	if observeGuidedBattle then observeGuidedBattle(state, true) end
	if observeGuidedBattleDraw then observeGuidedBattleDraw(state) end
	if step == "drag" and tutorial.isAbsorbModalStep() and not modalSignaled
		and battlefield.imprintModal and battlefield.imprintModal.active then
		assert(battlefield.imprintModal.absorber == archer and battlefield.imprintModal.victim == victim,
			"wrong absorb pair")
		for _, rect in ipairs((imprint._modalHit or {}).buttons or {}) do
			if rect.kind == "insert" then
				signalRect("SLOTBOUND_WEB_ABSORB_CONFIRM", rect)
				modalSignaled = true
				break
			end
		end
	end
end

local function observeGuided()
	guidedFrames = guidedFrames + 1
	local select = menu.stageSelect
	if guided == "play" and guidedFrames > 60 and phase == "menu"
		and not (StartupSplash and StartupSplash.isActive()) and menu.buttons[1].rect
		and menu.inputCooldown == 0 then
		signalRect("SLOTBOUND_WEB_GUIDED_PLAY", menu.buttons[1].rect)
		guided = "mode"
	elseif guided == "mode" and mode.isOpen() and mode.state.phase == "idle" then
		mode.padTargets(function(rect)
			if rect.id == "mode1" then
				signalRect("SLOTBOUND_WEB_GUIDED_CAMPAIGN", rect)
				guided = "stage"
			end
		end)
	elseif guided == "stage" and select.active and select.phase == "idle"
		and select.stageRects and select.stageRects[1] then
		signalRect("SLOTBOUND_WEB_GUIDED_STAGE", select.stageRects[1])
		guided = "difficulty"
	elseif guided == "difficulty" and select.diffActive and select.selectedStage == 1
		and select.diffRects and select.diffRects[1] and not select.diffRects[1].hidden
		and select.diffAppearProg and (select.diffAppearProg[1] or 0) >= 0.99 then
		signalRect("SLOTBOUND_WEB_GUIDED_DIFFICULTY", select.diffRects[1])
		guided = "prompt"
	end
	assert(guidedFrames < 3600 or promptDrawn, "guided entry stalled at " .. guided)
end

local function hitPosition(unit)
	local xHit, yHit, distance
	local _, centerX, centerY = battlefield:rosterSpriteHit(unit, unit.sym, unit.x, unit.y)
	for y = unit.y - 32, unit.y + 32, 2 do
		for x = unit.x - 32, unit.x + 32, 2 do
			local candidate = tooltip:probeUnit(battlefield, x, y)
			if candidate and candidate.ref == unit then
				local d = (x - centerX)^2 + (y - centerY)^2
				if not distance or d < distance then
					xHit, yHit, distance = x, y, d
				end
			end
		end
	end
	assert(xHit, "no hittable " .. unit.sym .. " sprite")
	return xHit, yHit
end

local function signalMove(name, unit, targetX, targetY)
	local x, y = hitPosition(unit)
	local sx, sy = screenScaleX or screenScale, screenScaleY or screenScale
	print(("%s %.2f %.2f %.2f %.2f"):format(name,
		x * sx + screenOffsetX, y * sy + screenOffsetY,
		(x + targetX - unit.x) * sx + screenOffsetX, (y + targetY - unit.y) * sy + screenOffsetY))
end

local earlyArcher, earlyWarrior, archerX, archerY, warriorX, warriorY
local earlyObserveFrames = 0

local function observeEarlyDrag(state)
	local name, stage = guided:match("^(archer)_(%a+)$")
	if not name then name, stage = guided:match("^(warrior)_(%a+)$") end
	if not name then return end
	local unit = name == "archer" and earlyArcher or earlyWarrior
	local candidate = tooltip.candidate and tooltip.candidate.ref
	local mx, my = love.mouse.getPosition()
	local vx, vy = toVirtual(mx, my)
	local hit = tooltip:probeUnit(battlefield, vx, vy)
	earlyObserveFrames = earlyObserveFrames + 1
	if earlyObserveFrames % 60 == 0 then
		print(("SLOTBOUND_WEB_DIAG %s %s mouse=%.1f,%.1f unit=%.1f,%.1f hit=%s candidate=%s drag=%s ref=%s step=%s moves=%d baseline=%d"):format(
			name, stage, vx, vy, unit.x, unit.y, tostring(hit and hit.ref == unit),
			tostring(candidate == unit), tostring(drag.active), tostring(drag.ref == unit), tostring(state.step),
			mouseMoves, moveBaseline))
	end
	if stage == "hover" and mouseMoves > moveBaseline and candidate == unit and hit and hit.ref == unit then
		print("SLOTBOUND_WEB_DRAG_HOVER " .. name)
		guided = name .. "_press"
	elseif stage == "press" and drag.active then
		assert(drag.ref == unit and state.dragStartRef == unit, "wrong guided drag press: " .. name)
		print("SLOTBOUND_WEB_DRAG_PRESS " .. name)
		guided = name .. "_move"
	elseif stage == "move" and drag.active and drag.ref == unit
		and (math.abs(unit.x - state.dragStartX) >= 2 or math.abs(unit.y - state.dragStartY) >= 2) then
		print("SLOTBOUND_WEB_DRAG_MOVE " .. name)
		guided = name .. "_release"
	elseif stage == "release" and not drag.active then
		assert(name == "archer" and state.movedArcher or name == "warrior" and state.movedWarrior,
			"guided drop not acknowledged: " .. name)
		print("SLOTBOUND_WEB_DRAG_RELEASE " .. name)
		guided = name == "archer" and "move2" or "ready"
	end
end

local function readyDrawn()
	for i = 1, 10 do
		local name, readyRect = debug.getupvalue(tutorial.hitTestBattleReady, i)
		if not name then break end
		if name == "fn44" then
			local rect = assert(readyRect(ui, lastLayout), "drawn Ready icon missing")
			assert(rect.icon and rect.w > 0 and rect.h > 0, "invalid drawn Ready icon")
			assert(tutorial.hitTestBattleReady(ui, lastLayout, rect.x + rect.w / 2, rect.y + rect.h / 2))
			return rect
		end
	end
	error("Ready geometry unavailable")
end

observeEarlyDraw = function(state)
	if step ~= "prompt" or not tutorial.isRunning() or (state.stepT or 0) < 0.99 then return end
	if guided == "start" and state.step == STEP_SLOT and slotBgAnim.state == "done" then
		print("SLOTBOUND_WEB_EARLY_SPIN1")
		guided = "win1"
	elseif guided == "win1" and state.step == STEP_ARCHER_WIN and tutorial.canContinueFromWin() then
		earlyArcher = assert(battlefield.rosterUnits[state.archerRosterIndex], "missing guided Archer")
		assert(earlyArcher.sym == "A", "first guided spin did not produce Archer")
		print("SLOTBOUND_WEB_EARLY_WIN1 Archer")
		guided = "spin2"
	elseif guided == "spin2" and state.step == STEP_SECOND_SPIN then
		print("SLOTBOUND_WEB_EARLY_SPIN2")
		guided = "win2"
	elseif guided == "win2" and state.step == STEP_WARRIOR_WIN and tutorial.canContinueFromWin() then
		earlyWarrior = assert(battlefield.rosterUnits[state.warriorRosterIndex], "missing guided Warrior")
		assert(earlyWarrior.sym == "W" and earlyWarrior ~= earlyArcher, "second guided spin did not produce Warrior")
		print("SLOTBOUND_WEB_EARLY_WIN2 Warrior")
		guided = "hover"
	elseif guided == "hover" and state.step == STEP_UNIT_HOVER then
		signalPosition("SLOTBOUND_WEB_EARLY_HOVER", hitPosition(earlyArcher))
		guided = "move1"
	elseif guided == "move1" and state.step == STEP_POSITION and lastLayout and lastLayout.right then
		archerX, archerY = earlyArcher.x, earlyArcher.y
		warriorX, warriorY = earlyWarrior.x, earlyWarrior.y
		local minX, maxX, minY, maxY = battlefield:getRosterClamp(lastLayout.right)
		assert(maxX - minX > 80, "roster area too narrow")
		signalMove("SLOTBOUND_WEB_EARLY_MOVE_ARCHER", earlyArcher, minX + 16, (minY + maxY) / 2)
		moveBaseline = mouseMoves
		guided = "archer_hover"
	elseif guided == "move2" and state.step == STEP_POSITION and state.movedArcher then
		local minX, maxX, minY, maxY = battlefield:getRosterClamp(lastLayout.right)
		signalMove("SLOTBOUND_WEB_EARLY_MOVE_WARRIOR", earlyWarrior, maxX - 16, (minY + maxY) / 2)
		moveBaseline = mouseMoves
		guided = "warrior_hover"
	elseif guided == "ready" and state.step == STEP_BATTLE_READY then
		local rect = readyDrawn()
		assert(state.movedArcher and state.movedWarrior and earlyWarrior.x > earlyArcher.x + 4, "incorrect formation")
		assert(earlyArcher.x ~= archerX or earlyArcher.y ~= archerY, "Archer did not move")
		assert(earlyWarrior.x ~= warriorX or earlyWarrior.y ~= warriorY, "Warrior did not move")
		signalRect("SLOTBOUND_WEB_EARLY_READY", rect)
		guided = "battle"
	end
end

local earlySpear
local sawGuidedBattle = false
local function inputUpvalue(name)
	for i = 1, 200 do
		local key, value = debug.getupvalue(love.mousepressed, i)
		if not key then break end
		if key == name then return value end
	end
	error("input gate unavailable: " .. name)
end

local function signalHit(name, rect, hit)
	local bestX, bestY, bestDistance
	local cx, cy = rect.x + rect.w / 2, rect.y + rect.h / 2
	for y = math.floor(rect.y), math.ceil(rect.y + rect.h) do
		for x = math.floor(rect.x), math.ceil(rect.x + rect.w) do
			if hit(x + 0.5, y + 0.5) then
				local distance = (x + 0.5 - cx)^2 + (y + 0.5 - cy)^2
				if not bestDistance or distance < bestDistance then
					bestX, bestY, bestDistance = x + 0.5, y + 0.5, distance
				end
			end
		end
	end
	if bestX then
		signalPosition(name, bestX, bestY)
		return true
	end
	return false
end

observeGuidedBattle = function(state, drawn)
	if guided == "battle" and battlefield.mode == "battle" then
		assert(battlefield.wave and battlefield.wave.id == 1, "wrong guided battle wave")
		if (battlefield._waveTimeAcc or 0) > 0 then sawGuidedBattle = true end
	elseif not drawn then return
	elseif guided == "battle" and state.step == STEP_WAVE_REWARD and tutorial.canContinueFromWin() then
		assert(sawGuidedBattle and battlefield.mode ~= "battle" and (battlefield._waveTimeAcc or 0) > 0,
			"guided wave did not run and settle")
		print("SLOTBOUND_WEB_GUIDED_VICTORY wave1")
		guided = "reward_spin"
	elseif guided == "reward_spin" and state.step == STEP_REWARD_SPIN and tutorial.canSpin()
		and (state.stepT or 0) >= 0.99 and __slotCanStartBattleNow() then
		print("SLOTBOUND_WEB_GUIDED_REWARD_SPIN")
		guided = "more_spin"
	elseif guided == "more_spin" and state.step == STEP_MORE_SPIN and tutorial.canSpin()
		and (state.stepT or 0) >= 0.99 and __slotCanStartBattleNow() then
		earlySpear = assert(battlefield.rosterUnits[state.spearRosterIndex], "guided Spearman missing")
		assert(earlySpear.sym == "S" and earlySpear ~= earlyArcher and earlySpear ~= earlyWarrior,
			"reward spin did not produce Spearman")
		print("SLOTBOUND_WEB_GUIDED_MORE_SPIN Spearman")
		guided = "nudge"
	end
end

observeGuidedBattleDraw = function(state)
	if step ~= "prompt" or not tutorial.isRunning() or (state.stepT or 0) < 0.99 then return end
	if guided == "nudge" and state.step == STEP_NUDGE_ACTION and lastLayout and lastLayout.nudgeBtns then
		local rect = lastLayout.nudgeBtns[2]
		local hit = inputUpvalue("fn56")
		if rect and signalHit("SLOTBOUND_WEB_GUIDED_NUDGE", rect, function(x, y) return hit(x, y, 2) end) then
			guided = "nudge_win"
		end
	elseif guided == "nudge_win" and state.step == STEP_NUDGE_WIN and state.nudgePressed
		and tutorial.canContinueFromWin() and not slot.spin.active
		and slot.result and slot.result.checked and (not slot.result.winSeq or not slot.result.winSeq.active)
		and state.extraWarriorRosterIndex then
		assert(battlefield.rosterUnits[state.extraWarriorRosterIndex]
			and battlefield.rosterUnits[state.extraWarriorRosterIndex].sym == "W", "nudge result missing Warrior")
		print("SLOTBOUND_WEB_GUIDED_NUDGE_WIN Warrior")
		guided = "absorb_button"
	elseif guided == "absorb_button" and state.step == STEP_ABSORB_BUTTON and ui._tutorialFiremanRect
		and (battlefield._absorbToggleCooldown or 0) <= 0 then
		local spriteHit, backgroundHit = inputUpvalue("s34"), inputUpvalue("s35")
		if signalHit("SLOTBOUND_WEB_GUIDED_ABSORB", ui._tutorialFiremanRect, function(x, y)
			return spriteHit(x, y) or backgroundHit(x, y)
		end) then
			moveBaseline = mouseMoves
			guided = "absorb_hover"
		end
	elseif guided == "absorb_hover" and state.step == STEP_ABSORB_BUTTON and mouseMoves > moveBaseline then
		local x, y = toVirtual(love.mouse.getPosition())
		if inputUpvalue("s34")(x, y) or inputUpvalue("s35")(x, y) then
			print("SLOTBOUND_WEB_GUIDED_ABSORB_HOVER")
			guided = "absorb_drag"
		end
	elseif guided == "absorb_drag" and state.step == STEP_ABSORB_DRAG and battlefield.absorbMode then
		assert(battlefield.rosterUnits[state.archerRosterIndex] == earlyArcher
			and battlefield.rosterUnits[state.warriorRosterIndex] == earlyWarrior
			and battlefield.rosterUnits[state.spearRosterIndex] == earlySpear
			and tutorial.isAllowedAbsorbPair(earlySpear, earlyArcher), "guided roster or absorb pair changed")
		print("SLOTBOUND_WEB_GUIDED_ABSORB_DRAG Archer Warrior Spearman")
		guided, frames = "observed", 0
	end
end

local function startTraitInspection()
	love.math.setRandomSeed(2226700)
	math.randomseed(2226700)
	ui.menuSettings.tutorialEnabled = false
	beginRunFromMenuSelection(1, 1, false, "nudge", false)
	battlefield:spawn("A", 1, { grade = "normal" })
	battlefield:spawn("S", 1, { grade = "normal" })
	step, frames = "intro", 0
end

local function startAbsorbFixture()
	archer = assert(battlefield.rosterUnits[1], "missing tutorial Archer")
	victim = assert(battlefield.rosterUnits[2], "missing tutorial Spearman")
	local _, state = debug.getupvalue(tutorial.getStep, 1)
	state.running, state.step = true, STEP_ABSORB_DRAG
	state.archerRosterIndex, state.spearRosterIndex = 1, 2
	state.archerRef, state.stepT, state.stepElapsed = archer, 1, 0
	battlefield.absorbMode = true
	assert(tutorial.isAllowedAbsorbPair(victim, archer), "invalid guided pair")
	local vx, vy = hitPosition(victim)
	local ax, ay = hitPosition(archer)
	local sx, sy = screenScaleX or screenScale, screenScaleY or screenScale
	print(("SLOTBOUND_WEB_ABSORB_DRAG %.2f %.2f %.2f %.2f"):format(
		vx * sx + screenOffsetX, vy * sy + screenOffsetY,
		ax * sx + screenOffsetX, ay * sy + screenOffsetY))
	step, frames = "drag", 0
end

local function startRun()
	local luck = require("src.game.luck")
	local chance, tag = luck.hidden.getWaveRuleChance({ eligible = true, waveId = 2, prospectiveLossStreak = 3 })
	assert(chance == 0.25 and tag == "wave2", "browser luck backend not active")
	love.math.setRandomSeed(2226700)
	math.randomseed(2226700)
	ui.menuSettings.tutorialEnabled = false
	beginRunFromMenuSelection(1, 1, false, "nudge", autoEndlessMode)
	assert(phase == "spin" and battlefield.mode == "spin" and battlefield.stage == 1, "solo run did not start")
	step, frames = "spin", 0
end

local function startBattle()
	beforeCoins, beforeSpins = coins, spinsLeft
	beforeRoster = RunSave.copySerializable(battlefield.rosterSymbols)
	local originalEnd = battlefield.onWaveEnd
	waveOutcome = nil
	battlefield.onWaveEnd = function(result)
		if autoCallbackFailure then
			callbackFailureReached = true
			error("injected wave callback failure")
		end
		originalEnd(result)
		waveOutcome = result
		if waveCheckpointMode and result.waveId == 1 then
			waveCallbackSource, waveCallbackState = captureWaveCallback()
			print(("SLOTBOUND_WAVE_CALLBACK mode=%s snapshot=%d ready=%s"):format(
				tostring(battlefield.mode), RunSaveSlots[1].wave, tostring(__slotCanStartBattleNow())))
		end
		if waveCheckpointMode and result.waveId == 2 then
			wave2SettlementCount = wave2SettlementCount + 1
			wave2Settlement = { coins = coins, jungsu = jungsu }
		end
	end
	love.keypressed("return")
	step, frames = "battle", 0
end

local function sameValue(a, b)
	if type(a) ~= type(b) then return false end
	if type(a) ~= "table" then return a == b end
	for key, value in pairs(a) do
		if not sameValue(value, b[key]) then return false end
	end
	for key in pairs(b) do
		if a[key] == nil then return false end
	end
	return true
end

local function firstDifference(a, b, path, precision)
	if type(a) ~= type(b) then
		return path .. ": type " .. type(a) .. " -> " .. type(b)
	end
	if type(a) ~= "table" then
		if a ~= b then
			if type(a) == "number" and a ~= math.floor(a) and tonumber(tostring(a)) == b then
				precision.count = precision.count + 1
				precision.first = precision.first or path
				return nil
			end
			return path .. (type(a) == "number" and " numeric difference" or " discrete difference")
		end
		return nil
	end
	for key, value in pairs(a) do
		local difference = firstDifference(value, b[key], path .. "[" .. tostring(key) .. "]", precision)
		if difference then return difference end
	end
	for key in pairs(b) do
		if a[key] == nil then return path .. "[" .. tostring(key) .. "]: unexpected key" end
	end
end

local function saveRunFunction()
	for i = 1, 200 do
		local name, value = debug.getupvalue(beginRunFromMenuSelection, i)
		if not name then break end
		if name == "s11" then return value end
	end
	error("native save function missing")
end

local function pendingPaidSettlement()
	for i = 1, 200 do
		local name, value = debug.getupvalue(handleNudgeComplete, i)
		if not name then break end
		if name == "s17" then return value end
	end
	error("pending paid context unavailable")
end

captureWaveCallback = function()
	local save = require("src.save")
	local original, source = save.save
	save.save = function(data)
		source = "return " .. save.serialize(data)
		return true
	end
	assert(saveRunFunction()(), "transition save failed")
	save.save = original
	return source, RunSave.copySerializable(collectRunState())
end

local function verifyWaveState(before, after)
	for _, field in ipairs({
		"economy", "hiddenLuck", "winPity", "gradeFloor", "cores", "coreChoice",
		"inventory", "nudge", "blast", "machine", "endless", "quests", "slot"
	}) do
		local difference = firstDifference(before[field], after[field], field, { count = 0 })
		assert(not difference, "wave boundary restore mismatch: " .. tostring(difference))
	end
	assert(not firstDifference(before.campaign.ach, after.campaign.ach, "campaign achievements", { count = 0 }),
		"campaign achievement state changed")
	assert(after.campaign.report.resumes == before.campaign.report.resumes + 1,
		"campaign resume counter mismatch")
	for _, field in ipairs({
		"baseHP", "originiteEarnedThisRun", "originitePending", "originiteGateWins",
		"originiteDefeatShare", "earlyBaseShieldUsed", "comebackGuaranteedSpinUsed",
		"comebackGuaranteedSpinPending", "rosterSpawnMeta", "bonusEnemies"
	}) do
		local difference = firstDifference(before.battlefield[field], after.battlefield[field],
			"battlefield." .. field, { count = 0 })
		assert(not difference, "wave boundary battlefield mismatch: " .. tostring(difference))
	end
	assert(sameValue(before.battlefield.rosterSymbols, battlefield.rosterSymbols), "wave boundary roster mismatch")
end

local function verifyWaveBoundary(expectedWave, callbackSource, callbackState)
	local save = require("src.save")
	local endless = require("src.game.endless")
	local originalSave = save.save
	local source = callbackSource or captureWaveCallback()
	local decoded = assert(require("src.data.safe_lua_table").decode(source))
	local snap = assert(decoded.runSaves[1])
	assert(snap.stage == 1 and snap.wave == expectedWave, "wrong boundary stage/wave")
	assert(not firstDifference(waveOtherCampaign, decoded.runSaves[2], "campaign", { count = 0 }),
		"other campaign slot changed")
	assert(not firstDifference(waveOtherEndless, decoded.endless.runSaves[2], "endless", { count = 0 }),
		"other endless slot changed")
	for _, field in ipairs({ "unlockedStages", "unlockedDifficulties", "newStages", "clearedDifficulties" }) do
		local difference = firstDifference(menu.stageSelect[field], decoded[field], field, { count = 0 })
		assert(not difference, "wave boundary progression encoding mismatch: " .. tostring(difference))
	end
	local legal = __slotCanStartBattleNow()
	local nudgeAvailable, nudgeReason = inputUpvalue("fn50")(1)
	assert(not pendingPaidSettlement(), "pending paid settlement at wave boundary")
	local before = callbackState or RunSave.copySerializable(collectRunState())
	RunSaveSlots = decoded.runSaves
	endless.load(decoded.endless)
	assert(beginRunFromMenuSelection(1, 1, true, "nudge", false), "normal continuation failed")
	save.save = originalSave
	verifyWaveState(before, collectRunState())
	assert(not firstDifference(waveOtherCampaign, RunSaveSlots[2], "campaign", { count = 0 }),
		"other campaign slot changed after restore")
	assert(not firstDifference(waveOtherEndless, endless.slot(2), "endless", { count = 0 }),
		"other endless slot changed after restore")
	assert(__slotCanStartBattleNow() == legal, "wave boundary legal action mismatch")
	local restoredNudge, restoredReason = inputUpvalue("fn50")(1)
	assert(restoredNudge == nudgeAvailable and restoredReason == nudgeReason,
		"wave boundary nudge availability mismatch")
	assert(not pendingPaidSettlement(), "pending paid settlement after restore")
	assert(battlefield.stage == 1 and battlefield.waveId == expectedWave, "restored wave identity mismatch")
	print("SLOTBOUND_WAVE_BOUNDARY_OK " .. expectedWave)
end

local function writeCheckpoint()
	local save = require("src.save")
	local original = save.save
	local captured
	save.save = function(data, tracer)
		assert(tracer, "write tracer not enabled")
		captured = "return " .. save.serialize(data)
		return original(data, tracer)
	end
	assert(saveRunFunction()({ webCheckpointTracer = true }) == false, "synchronous write acknowledged")
	save.save = original
	assert(RunSaveSlots[1] == __slotRunCheckpoint, "write did not capture pre-action checkpoint")
	local decoded = assert(require("src.data.safe_lua_table").decode(captured))
	local snap = assert(decoded.runSaves[1])
	assert(snap.stage == 1 and snap.wave == 1, "wrong host checkpoint identity")
	sentCheckpoints[#sentCheckpoints + 1] = captured
	print(("SLOTBOUND_WRITE_CAPTURE %d roster=%d coins=%s spins=%s"):format(
		#sentCheckpoints, #snap.state.battlefield.rosterSymbols,
		snap.state.economy.coins, snap.state.economy.spinsLeft))
end

local function captureCheckpoint()
	assert(__slotRunCheckpoint, "battle checkpoint missing")
	local save = require("src.save")
	local originalSave = save.save
	save.save = function(data) checkpointSave = data return true end
	local saveRun = saveRunFunction()
	assert(saveRun and saveRun(), "native save capture failed")
	save.save = originalSave
	assert(checkpointSave.runSaves[1] == __slotRunCheckpoint, "in-transit capture missed pre-battle checkpoint")
	local snap = checkpointSave.runSaves[1]
	assert(snap.stage == 1 and snap.wave == 1 and snap.difficulty == 1, "wrong checkpoint stage or wave")
	assert(#snap.state.battlefield.rosterSymbols > 0, "checkpoint roster empty")
	assert(sameValue(snap.state.battlefield.rosterSymbols, beforeRoster), "checkpoint roster differs from pre-battle state")
	assert(snap.state.economy.coins == beforeCoins and snap.state.economy.spinsLeft == beforeSpins,
		"checkpoint economy differs from pre-battle state")
	checkpointSource = "return " .. save.serialize(checkpointSave)
	decodedSave = assert(require("src.data.safe_lua_table").decode(checkpointSource))
	local precision = { count = 0 }
	local difference = firstDifference(checkpointSave, decodedSave, "save", precision)
	assert(not difference, "native save encoding mismatch: " .. tostring(difference))
	print(("SLOTBOUND_WEB_CHECKPOINT_PRECISION count=%d first=%s type=numeric-tostring"):format(
		precision.count, precision.first or "none"))
	if writeSmoke then writeCheckpoint() end
end

-- Synthetic continuations use the real captured state and native save shapes;
-- they are not claims about a played late-game run.
local function developedSlot(stage, wave)
	local state = RunSave.copySerializable(checkpointSave.runSaves[1].state)
	local field = state.battlefield
	local unit = assert(field.rosterUnits[1])
	field.rosterSymbols, field.rosterUnits, field.rosterSpawnMeta = {}, {}, {}
	for i = 1, 8 do
		field.rosterSymbols[i] = unit.sym
		field.rosterUnits[i] = RunSave.copySerializable(unit)
		field.rosterSpawnMeta[i] = { rankOverride = unit.rank or 1, grade = unit.grade }
	end
	state.economy.coins, state.economy.jungsu = 240, 30
	state.economy.spinCount, state.economy.sessionPlayTimeSec = 80, 3600
	local inventory = state.inventory
	inventory.purchased, inventory.purchasedKeys = {}, {}
	local Item = require("src.game.item")
	for i, id in ipairs({ "01", "02", "03" }) do
		local item = RunSave.copySerializable(assert(Item.getById(id)))
		item.level = 2
		inventory.purchased[i], inventory.purchasedKeys[i] = item, "p" .. i
	end
	inventory.panelNextId = 3
	inventory.itemShop = { offers = { "01", "02", "03" }, cycleId = 4, rerollCost = 2 }
	local snap = assert(RunSave.make(stage, 3, wave, state))
	snap.savedAt = 1700000000
	return snap
end

local function endlessFixture(slot)
	local Endless = require("src.game.endless")
	local bf = { stage = 6, difficulty = 3 }
	local run = Endless.beginRun(bf, 123456)
	run.tribes = { "deep|blood", "frost|ash", "venom|royal" }
	local report = run.report
	report.runId, report.started, report.played, report.next = string.rep("a", 32), 1700000000, 3600, 61
	for wave = 1, 60 do
		report.waves[wave] = { wave = wave, won = true, battle = 20, units = 8, items = 3 }
		report.inputs[wave] = wave .. "|0|spin"
	end
	slot.state.endless = Endless.exportRun(bf)
	local best = { stage = 6, wave = 60, pct = 75, machine = "nudge", time = 1700000000,
		units = { { sym = slot.state.battlefield.rosterSymbols[1], rank = 1, grade = "normal" } }, cores = {} }
	return { version = 1, runSaves = { [6] = slot }, best = { [6] = best },
		recent = { best }, seen = { tribes = { deep = true, blood = true }, elites = {}, gatekeepers = { [6] = 60 } } }
end

local function emitSizeFixture(name, slots, withEndless)
	local save = RunSave.copySerializable(checkpointSave)
	-- The game's base limit is five; these upgrades permit eight units.
	save.upgrades.slotodds, save.upgrades.maxunit = true, true
	save.upgrades.maxunit2, save.upgrades.maxunit3 = true, true
	save.unlockedStages, save.unlockedDifficulties, save.clearedDifficulties = {}, {}, {}
	for stage = 1, 6 do
		save.unlockedStages[stage] = true
		save.unlockedDifficulties[stage] = { true, true, true }
		save.clearedDifficulties[stage] = { true, true, false }
	end
	save.runSaves = {}
	for _, stage in ipairs(slots) do save.runSaves[stage] = developedSlot(stage, 25) end
	if withEndless then save.endless = endlessFixture(developedSlot(6, 61)) end
	local source = "return " .. require("src.save").serialize(save)
	local parsed = assert(require("src.data.safe_lua_table").decode(source))
	assert(parsed.upgrades.maxunit and parsed.upgrades.maxunit2 and parsed.upgrades.maxunit3,
		"fixture roster capacity upgrades lost")
	assert(parsed.unlockedStages[6] and parsed.unlockedDifficulties[6][3]
		and parsed.clearedDifficulties[6][1] and parsed.clearedDifficulties[5][2],
		"fixture stage or Endless unlock progression lost")
	local precision = { count = 0 }
	assert(not firstDifference(save, parsed, "save", precision), "fixture native parse mismatch")
	local normalized = RunSave.normalizeSlots(parsed.runSaves)
	local count = 0
	for stage, snap in pairs(normalized) do
		count = count + 1
		assert(snap.stage == stage and snap.wave == 25 and snap.difficulty == 3
			and #snap.state.battlefield.rosterUnits == 8 and #snap.state.battlefield.rosterSymbols == 8
			and #snap.state.inventory.purchased == 3 and #snap.state.inventory.itemShop.offers == 3
			and snap.state.economy.spinCount == 80, "fixture slot lost data")
	end
	assert(count == #slots, "fixture campaign slot count changed")
	for _, stage in ipairs(slots) do assert(normalized[stage], "fixture campaign slot missing") end
	if withEndless then
		local Endless = require("src.game.endless")
		Endless.load(parsed.endless)
		local loaded = Endless.serialize()
		local snap = assert(loaded.runSaves[6])
		local endlessCount = 0
		for _ in pairs(loaded.runSaves) do endlessCount = endlessCount + 1 end
		assert(snap.stage == 6 and snap.wave == 61 and #snap.state.battlefield.rosterUnits == 8
			and #snap.state.inventory.purchased == 3 and endlessCount == 1, "Endless slot lost data")
		local bf = {}
		Endless.importRun(bf, snap.state.endless)
		assert(#bf.endless.tribes == 3 and #bf.endless.report.waves == 60
			and bf.endless.report.waves[60].wave == 60 and #bf.endless.report.inputs == 61
			and loaded.best[6].wave == 60 and #loaded.recent == 1 and loaded.recent[1].wave == 60
			and loaded.seen.tribes.deep and loaded.seen.gatekeepers[6] == 60, "Endless data lost")
	end
	local hex = source:gsub("[%z\1-\255]", function(c) return ("%02x"):format(c:byte()) end)
	print("SLOTBOUND_WEB_SIZE_DATA " .. name .. " " .. hex)
end

local function emitSizeMatrix()
	emitSizeFixture("stage6", { 6 }, false)
	emitSizeFixture("campaign", { 1, 2, 3, 4, 5, 6 }, false)
	emitSizeFixture("endless", { 1, 2, 3, 4, 5, 6 }, true)
	print("SLOTBOUND_WEB_SIZE_DONE")
end

local function restoreCheckpoint()
	local snap = assert(decodedSave.runSaves[1])
	local expected = checkpointSave.runSaves[1]
	assert(snap.stage == expected.stage and snap.wave == expected.wave, "decoded checkpoint identity changed")
	assert(snap.state.economy.coins == expected.state.economy.coins
		and snap.state.economy.spinsLeft == expected.state.economy.spinsLeft, "decoded economy changed")
	assert(#snap.state.battlefield.rosterSymbols == #expected.state.battlefield.rosterSymbols, "decoded roster changed")
	coins, spinsLeft = snap.state.economy.coins + 987, snap.state.economy.spinsLeft + 987
	battlefield.stage, battlefield.waveId = 99, 99
	battlefield.rosterSymbols, battlefield.rosterUnits = {}, {}
	assert(applyRunSnapshot(snap), "native restore rejected checkpoint")
	assert(battlefield.stage == snap.stage and battlefield.waveId == snap.wave and battlefield.mode == "spin",
		"restored stage or wave differs")
	assert(coins == snap.state.economy.coins and spinsLeft == snap.state.economy.spinsLeft, "restored economy differs")
	for i, symbol in ipairs(snap.state.battlefield.rosterSymbols) do
		assert(battlefield.rosterSymbols[i] == symbol and battlefield.rosterUnits[i].sym == snap.state.battlefield.rosterUnits[i].sym,
			"restored roster differs")
	end
	local hex = checkpointSource:gsub("[%z\1-\255]", function(c) return ("%02x"):format(c:byte()) end)
	print("SLOTBOUND_WEB_CHECKPOINT_DATA " .. hex)
	print(("SLOTBOUND_WEB_CHECKPOINT_OK stage=%d wave=%d roster=%d coins=%s spins=%s"):format(
		snap.stage, snap.wave, #snap.state.battlefield.rosterSymbols, coins, spinsLeft))
	if sizeMatrixMode then emitSizeMatrix() end
end

local function signalPause()
	local rect = webMenu.pauseRect(ui, battlefield, phase, tutorial, menu)
	if rect then
		signalRect("SLOTBOUND_WEB_PAUSE_BUTTON", rect)
		return true
	end
end

local function signalRope(name, index, config, image)
	local ropes = ui.pauseOverlay.buttonRopes
	local positions = {}
	for _, p in ipairs(ropes.positions) do positions[#positions + 1] = p end
	table.sort(positions, function(a, b) return a.x < b.x end)
	local p = positions[index]
	local scale = config.scale or 1
	local x = math.floor((p.x or 0) + (ropes.offsetX or 0) + (config.offsetX or 0) + 0.5)
	local y = math.floor((p.y or 0) + (ropes.offsetY or 0) + (ui.pauseOverlayState.y or 0) + (config.offsetY or 0) + 0.5)
	if config.alignCenterX then x = math.floor(x - image:getWidth() * scale * 0.5 + 0.5) end
	local hit = require("src.ui.widgets").rope_button.hit
	for py = math.floor(image:getHeight() / 4), math.floor(image:getHeight() * 3 / 4) do
		for px = math.floor(image:getWidth() / 4), math.floor(image:getWidth() * 3 / 4) do
			local hx, hy = x + (px + 0.5) * scale, y + (py + 0.5) * scale
			if hit(image, image, hx, hy, x, y, scale, config.hoverDropPx, ropes.motion) then
				signalPosition(name, hx, hy)
				return
			end
		end
	end
	error("no hittable pause rope " .. name)
end

local function observeBattlePause()
	local state = ui.pauseOverlayState
	local confirm = ui._restartConfirm
	local overlay = ui.pauseOverlay
	local images = loadedAssets.ui
	if pauseStage == "battle" and battlefield.mode == "battle" and signalPause() then
		pauseStage = "open1"
	elseif pauseStage == "open1" and state.active then
		pausedClock = battlefield._waveTimeAcc
		pauseStage, frames = "paused1", 0
	elseif pauseStage == "paused1" then
		assert(state.active and battlefield._waveTimeAcc == pausedClock, "battle advanced or left pause during clock check")
		if frames >= 40 then
			print("SLOTBOUND_WEB_PAUSED_CLOCK " .. tostring(pausedClock) .. " updates=" .. frames)
			pauseStage = "continue1"
		end
	elseif pauseStage == "continue1" then
		assert(state.active and battlefield._waveTimeAcc == pausedClock, "battle advanced before Continue")
		if math.abs((state.y or 0) - (overlay.visibleY or 0)) < 2 then
			signalRope("SLOTBOUND_WEB_CONTINUE", 1, overlay.playButtonDark, images.playButtonDarkData)
			pauseStage = "resume1"
		end
	elseif pauseStage == "resume1" and not state.active then
		print("SLOTBOUND_WEB_RESUMED")
		pauseStage = "advance"
	elseif pauseStage == "advance" and battlefield._waveTimeAcc > pausedClock then
		print("SLOTBOUND_WEB_CLOCK_ADVANCED")
		pauseStage = "reopen"
	elseif pauseStage == "reopen" and signalPause() then
		pauseStage = "open2"
	elseif pauseStage == "open2" and state.active and math.abs((state.y or 0) - (overlay.visibleY or 0)) < 2 then
		signalRope("SLOTBOUND_WEB_TO_MENU", 4, overlay.toMainMenuButtonDark, images.toMainMenuButtonDarkData)
		pauseStage = "locked"
	elseif pauseStage == "locked" and confirm and confirm.active and confirm.action == "mainmenu_locked"
		and confirm.rectNo and math.abs(confirm.y - confirm.targetY) < 2 then
		assert(battlefield.mode == "battle" and not confirm.rectYes, "battle lock missing")
		signalRect("SLOTBOUND_WEB_LOCKED_OK", confirm.rectNo)
		pauseStage = "dismiss"
	elseif pauseStage == "dismiss" and confirm and not confirm.active then
		assert(state.active and battlefield.mode == "battle", "locked return changed run")
		print("SLOTBOUND_WEB_LOCK_DISMISSED")
		pauseStage = "escape"
	elseif pauseStage == "escape" and not state.active then
		print("SLOTBOUND_WEB_ESCAPE_RESUMED")
		pauseStage = "settle"
	end
end

local function observeBetweenPause()
	local state = ui.pauseOverlayState
	local confirm = ui._restartConfirm
	local overlay = ui.pauseOverlay
	local images = loadedAssets.ui
	if pauseStage == "between" and signalPause() then
		pauseStage = "between_open"
	elseif pauseStage == "between_open" and state.active and math.abs((state.y or 0) - (overlay.visibleY or 0)) < 2 then
		signalRope("SLOTBOUND_WEB_TO_MENU", 4, overlay.toMainMenuButtonDark, images.toMainMenuButtonDarkData)
		pauseStage = "confirm_cancel"
	elseif (pauseStage == "confirm_cancel" or pauseStage == "confirm_yes") and confirm and confirm.active
		and confirm.action == "mainmenu" and confirm.rectNo and confirm.rectYes
		and math.abs(confirm.y - confirm.targetY) < 2 then
		local expected = webMenu.writable
			and "Return to the latest saved wave? This wave and recent progress will be replayed."
			or "Return to main menu? Progress will not be saved."
		assert(confirm.prompt == expected, "return warning missing")
		signalRect(pauseStage == "confirm_cancel" and "SLOTBOUND_WEB_CANCEL" or "SLOTBOUND_WEB_CONFIRM", pauseStage == "confirm_cancel" and confirm.rectNo or confirm.rectYes)
		pauseStage = pauseStage == "confirm_cancel" and "cancelled" or "returned"
	elseif pauseStage == "cancelled" and confirm and not confirm.active then
		assert(state.active and phase ~= "menu", "cancel left paused run")
		signalRope("SLOTBOUND_WEB_TO_MENU", 4, overlay.toMainMenuButtonDark, images.toMainMenuButtonDarkData)
		pauseStage = "confirm_yes"
	elseif pauseStage == "returned" and phase == "menu" and menu.buttons[1].rect and menu.inputCooldown == 0 then
		signalRect("SLOTBOUND_WEB_RETURNED_PLAY", menu.buttons[1].rect)
		pauseStage = "menu_play"
	elseif pauseStage == "menu_play" and mode.isOpen() then
		print("SLOTBOUND_WEB_RETURNED_INTERACTIVE")
		pauseStage, step, frames = "done", "retry_mode", 0
	end
end

local function observeRetry()
	local select = menu.stageSelect
	if step == "retry_mode" and mode.isOpen() and mode.state.phase == "idle" then
		mode.padTargets(function(rect)
			if rect.id == "mode1" then
				signalRect("SLOTBOUND_WEB_RETRY_CAMPAIGN", rect)
				step = "retry_stage"
			end
		end)
	elseif step == "retry_stage" and select.active and select.phase == "idle"
		and select.stageRects and select.stageRects[1] then
		signalRect("SLOTBOUND_WEB_RETRY_STAGE", select.stageRects[1])
		step = "retry_difficulty"
	elseif step == "retry_difficulty" and select.diffActive and select.selectedStage == 1
		and select.diffRects and select.diffRects[1] and not select.diffRects[1].hidden
		and select.diffAppearProg and (select.diffAppearProg[1] or 0) >= 0.99 then
		signalRect("SLOTBOUND_WEB_RETRY_DIFFICULTY", select.diffRects[1])
		step = "retry_follow"
	elseif step == "retry_follow" or step == "retry_after_confirm" then
		local confirm = menu.exitConfirm
		local machine = require("src.ui.flow").machine_select
		if confirm and confirm.active and confirm.action == "newrun" and confirm.rectYes
			and math.abs(confirm.y - confirm.targetY) < 2 and step == "retry_follow" then
			signalRect("SLOTBOUND_WEB_RETRY_CONFIRM", confirm.rectYes)
			step = "retry_after_confirm"
		elseif select.machineActive and machine.state.active and machine.state.phase == "idle" then
			machine.padTargets(function(rect)
				if rect.id == "machine1" then
					signalRect("SLOTBOUND_WEB_RETRY_MACHINE", rect)
					step = "done"
				end
			end)
		elseif menuPlayTransition.active then
			step = "done"
		end
	end
end

function love.update(dt)
	originalUpdate((step == "menu" or step == "prompt") and dt or step == "intro" and 1 / 10
		or (step == "battle" and pauseStage ~= "settle" and not ui.pauseOverlayState.active and 1 / 200 or 1 / 20))
	if webMenu.startupSmoke and not startupReported then
		local unlocked = (menu.stageSelect.unlockedStages or {})[2] == true
		local slot = RunSaveSlots[2]
		print(("SLOTBOUND_PAS_STARTUP_LOADED unlock=%s slot=%s wave=%s"):format(
			tostring(unlocked), tostring(slot ~= nil), tostring(slot and slot.wave or 0)))
		startupReported = true
	end
	if love.filesystem.getInfo("web-pas-writable-smoke.flag", "file") and step == "menu" and not startupReported then
		local saved = RunSaveSlots[1]
		print(("SLOTBOUND_PAS_RETURN_LOADED %d"):format(saved and saved.wave or 0))
		local endless = require("src.game.endless")
		print(("SLOTBOUND_PAS_TERMINAL_LOADED balance=%d campaign=%s endless=%s other=%s best=%s recent=%d cleared=%s"):format(
			menu.getOriginiteAmount(), tostring(saved ~= nil), tostring(endless.slot(1) ~= nil),
			tostring(RunSaveSlots[2] ~= nil and endless.slot(2) ~= nil),
			tostring(endless.best(1) ~= nil), #endless.serialize().recent,
			tostring(((menu.stageSelect.clearedDifficulties or {})[1] or {})[1] == true)))
		startupReported = true
	end
	if love.filesystem.getInfo("web-pas-writable-smoke.flag", "file") and step == "menu" and frames == 120 then
		local endless = require("src.game.endless")
		print(("SLOTBOUND_PAS_TERMINAL_RELOAD_STABLE balance=%d recent=%d"):format(
			menu.getOriginiteAmount(), #endless.serialize().recent))
	end
	frames = frames + 1
	if checkpointMode and step == "battle" and battlefield.mode == "battle" and not checkpointSave then
		captureCheckpoint()
	end
	if autoPasMode and step == "battle" and battlefield.mode == "battle" and not autoMidwaveSaved then
		autoMidwaveSaved = true
		assert(not saveRunFunction()(), "mid-wave save unexpectedly acknowledged")
		assert(#sentCheckpoints == 1, "mid-wave save emitted a checkpoint")
		if autoDefeatMode then
			battlefield.baseHP = 1
			battlefield.allies = {}
			battlefield.originitePending = 23
			print("SLOTBOUND_AUTO_WEAK_DEFENSE")
		elseif autoVictoryMode then
			battlefield.wave.id = getVictoryClearWaveForDifficulty(battlefield.difficulty)
			battlefield.originitePending = 23
			print("SLOTBOUND_AUTO_FINAL_WAVE_SEEDED")
		end
		print("SLOTBOUND_AUTO_MIDWAVE_SAVE")
	end
	if step == "menu" then
		observeGuided()
		if startCheckpointRequested then
			startCheckpointRequested = false
			if waveCheckpointMode then
				local save = require("src.save")
				save.save = function() return true end
			end
			startRun()
			if autoDefeatMode or autoVictoryMode then
				RunSaveSlots[2] = assert(RunSave.make(2, 1, 1, collectRunState()))
				require("src.game.endless").setSlot(2, assert(RunSave.make(2, 2, 1, collectRunState())))
			end
			if waveCheckpointMode then
				waveOtherCampaign = assert(RunSave.make(2, 1, 1, collectRunState()))
				waveOtherEndless = assert(RunSave.make(2, 2, 1, collectRunState()))
				RunSaveSlots[2] = waveOtherCampaign
				require("src.game.endless").setSlot(2, waveOtherEndless)
				verifyWaveBoundary(1)
			end
		end
		if promptDrawn then
			step, frames = "prompt", 0
		end
	elseif step == "prompt" and guided ~= "observed" then
		local _, state = debug.getupvalue(tutorial.getStep, 1)
		observeEarlyDrag(state)
		observeGuidedBattle(state)
	elseif step == "prompt" and guided == "observed" and frames >= 120 then
		tutorial.stop()
		startTraitInspection()
	elseif step == "intro" and battlefield.rosterUnits[2] and __slotCanStartBattleNow() then
		startAbsorbFixture()
	elseif step == "drag" and tutorial.isImprintInspectStep() then
		assert(modalSignaled, "inspect reached without drawn Absorb button")
		assert(battlefield.rosterUnits[1] == archer and #battlefield.rosterUnits == 1
			and battlefield.rosterSymbols[1] == "A", "guided victim was not consumed")
		assert(archer.imprints and next(archer.imprints), "Archer did not receive an imprint")
		print("SLOTBOUND_WEB_ABSORB_INSPECT")
		step, frames = "inspect", 0
	elseif step == "inspect" then
		if frames == 30 then
			local x, y = hitPosition(archer)
			signalPosition("SLOTBOUND_WEB_TRAIT_ARCHER", x, y)
		elseif not archerPinned and tooltip.locked and tooltip.target and tooltip.target.ref == archer then
			archerPinned = true
			print("SLOTBOUND_WEB_TRAIT_ARCHER_PINNED")
		elseif tutorial.isTraitInspectStep() and imprint._padOptionRects and imprint._padOptionRects[1] then
			local rect = imprint._padOptionRects[1]
			signalPosition("SLOTBOUND_WEB_TRAIT_ICON", rect.x + rect.w / 2, rect.y + rect.h / 2)
			step, frames = "trait", 0
		end
	elseif step == "trait" then
		assert(tooltip.locked and tooltip.target and tooltip.target.ref == archer, "Archer panel lost its pin")
		if tutorial.isFinalReadyStep() then
			print("SLOTBOUND_WEB_TRAIT_COMPLETE")
			tutorial.stop()
			startRun()
		end
	elseif step == "spin" and frames % 30 == 0 then
		love.keypressed("space")
		if slot.spin and slot.spin.active then
			if writeSmoke and #sentCheckpoints == 0 then writeCheckpoint() end
			spins = spins + 1
			step, frames = "resolve", 0
		end
	elseif step == "resolve" and frames >= 45 and __slotCanStartBattleNow() then
		if #battlefield.rosterSymbols > 0 then
			startBattle()
			pauseStage = (checkpointMode or waveCheckpointMode or autoPasMode) and "settle" or "battle"
		else
			assert(spins < 4, "four spins did not produce a roster")
			step, frames = "spin", 0
		end
	elseif step == "battle" and autoCallbackFailure and callbackFailureReached then
		print("SLOTBOUND_AUTO_CALLBACK_FAILURE")
		step, frames = "auto_callback_failure", 0
	elseif step == "auto_callback_failure" and frames >= 60 then
		print("SLOTBOUND_AUTO_CALLBACK_FAILURE_STABLE")
		step, frames = "done", 0
	elseif step == "battle" and (autoDefeatMode or autoVictoryMode) and waveOutcome then
		assert(waveOutcome.victory == autoVictoryMode and battlefield.gameOver
			and battlefield.gameClear == autoVictoryMode, "battle terminal outcome mismatch")
		assert(#sentCheckpoints == 2 and terminalBalance == menu.getOriginiteAmount(),
			"terminal settlement did not match checkpoint")
		print(("SLOTBOUND_AUTO_TERMINAL balance=%d endless=%s victory=%s"):format(
			terminalBalance, tostring(autoEndlessMode), tostring(autoVictoryMode)))
		step, frames = "auto_terminal_settle", 0
	elseif step == "auto_terminal_settle" and frames >= 60 then
		assert(menu.getOriginiteAmount() == terminalBalance and #sentCheckpoints == 2,
			"terminal reward or checkpoint repeated")
		print("SLOTBOUND_AUTO_TERMINAL_STABLE")
		step, frames = "done", 0
	elseif step == "battle" and waveCheckpointMode and waveOutcome and waveOutcome.waveId == 2 then
		assert(wave2SettlementCount == 1 and wave2Settlement, "wave 2 settlement was not recorded once")
		step, frames = "wave2_settle", 0
	elseif step == "battle" and waveOutcome and (not waveCheckpointMode or __slotCanStartBattleNow()) then
		assert(waveOutcome.waveId == 1 and type(waveOutcome.victory) == "boolean", "invalid wave result")
		assert(waveOutcome.duration > 0 and battlefield.mode ~= "battle", "wave did not settle")
		print("SLOTBOUND_WEB_SOLO_SETTLED " .. (waveOutcome.victory and "victory" or "defeat"))
		assert(waveOutcome.victory, "seeded wave did not allow between-battles return")
		if autoPasMode then
			assert(#sentCheckpoints == 2, "wave checkpoint was not captured synchronously")
			step, frames = "auto_wave2", 0
		elseif waveCheckpointMode then
			verifyWaveBoundary(2, waveCallbackSource, waveCallbackState)
			waveRestoreCoins, waveRestoreJungsu = coins, jungsu
			step, frames = "wave2_wait", 0
		elseif checkpointMode and writeSmoke then
			step, frames = "done", 0
		elseif checkpointMode then
			restoreCheckpoint()
			step, frames = "done", 0
		else
			step, pauseStage, frames = "between", "between", 0
		end
	elseif step == "auto_wave2" and __slotCanStartBattleNow() then
		love.keypressed("space")
		if slot.spin and slot.spin.active then
			assert(not saveRunFunction()(), "wave-2 save unexpectedly acknowledged")
			assert(#sentCheckpoints == 2, "wave-2 save emitted a checkpoint")
			print("SLOTBOUND_AUTO_ADVANCED")
			step, frames = autoForfeitMode and "auto_forfeit_wait" or autoReturnMode and "auto_return_wait" or "done", 0
		end
	elseif step == "auto_return_wait" and __slotCanStartBattleNow() then
		step, pauseStage, frames = "between", "between", 0
	elseif step == "auto_forfeit_wait" and __slotForfeitAvailable() then
		assert(__slotForfeitRun(), "forfeit failed")
		assert(#sentCheckpoints == 3, "terminal checkpoint not emitted")
		print("SLOTBOUND_AUTO_FORFEIT")
		step, frames = "done", 0
	elseif step == "wave2_wait" and frames >= 45 then
		assert(coins == waveRestoreCoins and jungsu == waveRestoreJungsu, "previous wave rewards repeated")
		love.keypressed("space")
		if slot.spin and slot.spin.active then
			step, frames = "wave2_spin", 0
		end
	elseif step == "wave2_spin" and frames >= 45 and __slotCanStartBattleNow() then
		assert(spinsInWave >= 1 and battlefield.waveId == 2, "resumed wave did not advance")
		startBattle()
		pauseStage = "settle"
	elseif step == "wave2_settle" and frames >= 60 then
		assert(wave2SettlementCount == 1, "wave 2 settlement callback repeated")
		assert(coins == wave2Settlement.coins and jungsu == wave2Settlement.jungsu,
			"wave 2 balances changed after settlement")
		print("SLOTBOUND_WAVE_TRANSITION_OK")
		step, frames = "done", 0
	elseif step ~= "done" and frames > 1800 then
		error("solo smoke stalled during " .. step)
	end
	if step == "battle" then observeBattlePause() end
	if step == "between" then observeBetweenPause() end
	if step:match("^retry_") then observeRetry() end
	assert((step ~= "inspect" and step ~= "trait") or frames < 900, "trait smoke stalled during " .. step)
end
