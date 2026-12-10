local originalUpdate = love.update
local step = "menu"
local frames = 0
local spins = 0
local waveOutcome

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
	originalUpdate(1 / 20)
	frames = frames + 1
	if step == "menu" and frames == 30 then
		startRun()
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
end
