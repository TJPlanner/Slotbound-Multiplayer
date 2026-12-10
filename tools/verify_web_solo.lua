local originalUpdate = love.update
local step = "menu"
local frames = 0
local spins = 0
local waveOutcome
local tutorial = require("src.ui.tutorial")
local imprint = require("src.ui.imprint")
local archer
local archerPinned
local menu = require("src.ui.mainmenu")
local mode = require("src.ui.flow").mode_select
local guided = "play"
local guidedFrames = 0
local promptDrawn = false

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
		print("SLOTBOUND_WEB_GUIDED_PROMPT 1 1 nudge start skip")
		promptDrawn = true
		guided = "observed"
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

local function signalArcherPosition()
	local xHit, yHit, distance
	local _, centerX, centerY = battlefield:rosterSpriteHit(archer, "A", archer.x, archer.y)
	for y = archer.y - 32, archer.y + 32, 2 do
		for x = archer.x - 32, archer.x + 32, 2 do
			local candidate = tooltip:probeUnit(battlefield, x, y)
			if candidate and candidate.ref == archer then
				local d = (x - centerX)^2 + (y - centerY)^2
				if not distance or d < distance then
					xHit, yHit, distance = x, y, d
				end
			end
		end
	end
	assert(xHit, "no hittable Archer sprite")
	signalPosition("SLOTBOUND_WEB_TRAIT_ARCHER", xHit, yHit)
end

local function startTraitInspection()
	love.math.setRandomSeed(2226700)
	math.randomseed(2226700)
	ui.menuSettings.tutorialEnabled = false
	beginRunFromMenuSelection(1, 1, false, "nudge", false)
	battlefield:spawn("A", 1, { grade = "normal" })
	step, frames = "intro", 0
end

local function finishAbsorb()
	archer = assert(battlefield.rosterUnits[1], "missing tutorial Archer")
	local _, state = debug.getupvalue(tutorial.getStep, 1)
	state.running, state.step, state.archerRosterIndex = true, STEP_ABSORB_MODAL, 1
	assert(tutorial.onAbsorbCompleted(nil, { absorber = archer }), "trait inspection did not start")
	step, frames = "inspect", 0
end

local function startRun()
	local luck = require("src.game.luck")
	local chance, tag = luck.hidden.getWaveRuleChance({ eligible = true, waveId = 2, prospectiveLossStreak = 3 })
	assert(chance == 0.25 and tag == "wave2", "browser luck backend not active")
	love.math.setRandomSeed(2226700)
	math.randomseed(2226700)
	ui.menuSettings.tutorialEnabled = false
	beginRunFromMenuSelection(1, 1, false, "nudge", false)
	assert(phase == "spin" and battlefield.mode == "spin" and battlefield.stage == 1, "solo run did not start")
	step, frames = "spin", 0
end

local function startBattle()
	local originalEnd = battlefield.onWaveEnd
	battlefield.onWaveEnd = function(result)
		originalEnd(result)
		waveOutcome = result
	end
	love.keypressed("return")
	step, frames = "battle", 0
end

function love.update(dt)
	originalUpdate(step == "menu" and dt or step == "intro" and 1 / 10 or 1 / 20)
	frames = frames + 1
	if step == "menu" then
		observeGuided()
		if promptDrawn then
			step, frames = "prompt", 0
		end
	elseif step == "prompt" and frames == 120 then
		tutorial.stop()
		startTraitInspection()
	elseif step == "intro" and battlefield.rosterUnits[1] and __slotCanStartBattleNow() then
		finishAbsorb()
	elseif step == "inspect" then
		if frames == 30 then
			signalArcherPosition()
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
			spins = spins + 1
			step, frames = "resolve", 0
		end
	elseif step == "resolve" and frames >= 45 and __slotCanStartBattleNow() then
		if #battlefield.rosterSymbols > 0 then
			startBattle()
		else
			assert(spins < 4, "four spins did not produce a roster")
			step, frames = "spin", 0
		end
	elseif step == "battle" and waveOutcome then
		assert(waveOutcome.waveId == 1 and type(waveOutcome.victory) == "boolean", "invalid wave result")
		assert(waveOutcome.duration > 0 and battlefield.mode ~= "battle", "wave did not settle")
		print("SLOTBOUND_WEB_SOLO_SETTLED " .. (waveOutcome.victory and "victory" or "defeat"))
		step = "done"
	elseif step ~= "done" and frames > 1800 then
		error("solo smoke stalled during " .. step)
	end
	assert((step ~= "inspect" and step ~= "trait") or frames < 900, "trait smoke stalled during " .. step)
end
