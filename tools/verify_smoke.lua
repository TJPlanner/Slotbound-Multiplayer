-- 深度集成与性能验证脚本（通过 --verify-script 注入，不污染正式源码逻辑）
local reportPath = "analysis/verify_smoke_report.lua"
local shotDir = "analysis"
for _, v in ipairs(arg or {}) do
	local p = type(v) == "string" and v:match("^%-%-verify%-report=(.+)$")
	if p then reportPath = p end
	local d = type(v) == "string" and v:match("^%-%-verify%-shots=(.+)$")
	if d then shotDir = d end
end

local report = {
	frames = 0,
	stage = "loading",
	passed = false,
	spinCount = 0,
	wavesStarted = 0,
	wavesCleared = 0,
	maxAllies = 0,
	maxEnemies = 0,
	maxProjectiles = 0,
	threads = 0,
	saveRoundtripOk = false,
	luckNativeOk = false,
	luaMemPeakMB = 0,
	luaMemEndMB = 0,
	updateTotalMs = 0,
	updateMaxMs = 0,
	updateSlow50MsCount = 0,
	error = "",
}

local threads = {}
local origNewThread = love.thread.newThread
love.thread.newThread = function(...)
	local t = origNewThread(...)
	threads[#threads + 1] = t
	report.threads = #threads
	return t
end

local origThreadErr = love.threaderror
love.threaderror = function(t, msg)
	report.error = "worker thread error: " .. tostring(msg)
	if origThreadErr then origThreadErr(t, msg) end
end

local function writeReport()
	local avgMs = report.frames > 0 and (report.updateTotalMs / report.frames) or 0
	local f = assert(io.open(reportPath, "w"))
	f:write("return {\n")
	f:write("  frames = ", report.frames, ",\n")
	f:write("  stage = ", string.format("%q", report.stage), ",\n")
	f:write("  passed = ", tostring(report.passed), ",\n")
	f:write("  battlefieldMode = ", string.format("%q", tostring(battlefield and battlefield.mode)), ",\n")
	f:write("  wave = ", string.format("%q", tostring(battlefield and battlefield.wave and battlefield.wave.id)), ",\n")
	f:write("  spinCount = ", report.spinCount, ",\n")
	f:write("  wavesStarted = ", report.wavesStarted, ",\n")
	f:write("  wavesCleared = ", report.wavesCleared, ",\n")
	f:write("  maxAllies = ", report.maxAllies, ",\n")
	f:write("  maxEnemies = ", report.maxEnemies, ",\n")
	f:write("  maxProjectiles = ", report.maxProjectiles, ",\n")
	f:write("  threads = ", report.threads, ",\n")
	f:write("  luckNativeOk = ", tostring(report.luckNativeOk), ",\n")
	f:write("  saveRoundtripOk = ", tostring(report.saveRoundtripOk), ",\n")
	f:write("  luaMemPeakMB = ", string.format("%.2f", report.luaMemPeakMB), ",\n")
	f:write("  luaMemEndMB = ", string.format("%.2f", report.luaMemEndMB), ",\n")
	f:write("  updateAvgMs = ", string.format("%.3f", avgMs), ",\n")
	f:write("  updateMaxMs = ", string.format("%.3f", report.updateMaxMs), ",\n")
	f:write("  updateSlow50MsCount = ", report.updateSlow50MsCount, ",\n")
	f:write("  error = ", string.format("%q", tostring(report.error or "")), ",\n")
	f:write("}\n")
	f:close()
end

local function capture(name)
	if not shotDir or shotDir == "" then return end
	love.graphics.captureScreenshot(function(data)
		local f = io.open(shotDir .. "/verify_" .. name .. ".png", "wb")
		if f then
			f:write(data:encode("png"):getString())
			f:close()
		end
	end)
end

local origErr = love.errorhandler
love.errorhandler = function(msg)
	report.error = debug.traceback(tostring(msg), 2)
	writeReport()
	print("[VERIFY_ERROR] " .. report.error)
	return function() return 1 end
end

local origUpdate, origDraw = love.update, love.draw
local prevMode = nil
local wave2Triggered = false

function love.update(dt)
	report.frames = report.frames + 1
	assert(not report.error or report.error == "", report.error)
	for _, t in ipairs(threads) do
		local terr = t:getError()
		assert(not terr, "thread error: " .. tostring(terr))
	end

	local t0 = love.timer.getTime()
	if origUpdate then origUpdate(1 / 60) end
	local elapsedMs = (love.timer.getTime() - t0) * 1000
	report.updateTotalMs = report.updateTotalMs + elapsedMs
	if elapsedMs > report.updateMaxMs then report.updateMaxMs = elapsedMs end
	if elapsedMs > 50 then report.updateSlow50MsCount = report.updateSlow50MsCount + 1 end

	local memMB = collectgarbage("count") / 1024
	if memMB > report.luaMemPeakMB then report.luaMemPeakMB = memMB end
	report.luaMemEndMB = memMB

	-- Stage 1: Verify native luck + save roundtrip once loaded
	if report.frames == 60 then
		local luck = require("src.game.luck")
		assert(luck and luck.hidden and luck.pity, "luck module missing")
		luck.hidden.reset()
		local chance, tag = luck.hidden.getWaveRuleChance({ eligible = true, waveId = 2, prospectiveLossStreak = 3 })
		luck.pity.reset()
		luck.pity.noteSpinResult(4, false)
		luck.pity.finishWave(4)
		luck.pity.noteSpinResult(5, false)
		luck.pity.finishWave(5)
		luck.pity.noteSpinResult(6, false)
		local pending = luck.pity.finishWave(6)
		local pstate = luck.pity.getState()
		luck.pity.reset()
		report.luckNativeOk = (type(chance) == "number" and chance == 0.25 and tag == "wave2" and pending == true and pstate.missedWaves == 3 and pstate.guaranteePending == true)
		assert(report.luckNativeOk, "native luck verification failed")

		local save = require("src.save")
		assert(save.identity() == "slotbound_recovered", "unexpected dev save identity: " .. tostring(save.identity()))
		local current = save.load() or {}
		current._verifyMarker = 123456
		local okSave = save.save(current)
		local reloaded = save.load()
		report.saveRoundtripOk = (okSave == true and type(reloaded) == "table" and reloaded._verifyMarker == 123456)
		if reloaded then
			reloaded._verifyMarker = nil
			save.save(reloaded)
		end
		assert(report.saveRoundtripOk, "save roundtrip failed")
		report.stage = "menu"
		writeReport()
	end

	-- Stage 2: Start new run from menu
	if report.frames == 120 then
		assert(type(beginRunFromMenuSelection) == "function", "beginRunFromMenuSelection missing")
		beginRunFromMenuSelection(1, 1, false, "nudge", false)
		report.stage = "run"
		writeReport()
	end

	-- Stage 3: Spin #1
	if report.frames == 220 then
		assert(slot and slot.startSpin, "slot missing")
		slot:startSpin()
		assert(slot.spin and slot.spin.active, "spin #1 did not start")
		report.spinCount = report.spinCount + 1
		report.stage = "spin1"
		writeReport()
	end

	-- Stage 4: Spin #2 (once spin #1 finishes)
	if report.frames == 500 and slot and slot.spin and not slot.spin.active then
		if pcall(function() slot:startSpin() end) and slot.spin.active then
			report.spinCount = report.spinCount + 1
			report.stage = "spin2"
			writeReport()
		end
	end

	-- Stage 5: Spawn all 6 classes (W, A, S, M, H, D) and start Wave 1 battle
	if report.frames == 760 then
		assert(battlefield and battlefield.spawn and battlefield.area, "battlefield not ready")
		for _, sym in ipairs({ "W", "A", "S", "M", "H", "D" }) do
			battlefield:spawn(sym, 1)
		end
		assert(#battlefield.rosterSymbols >= 6, "roster spawn count < 6")
		local started = battlefield:beginBattle(battlefield.area)
		assert(started == true and battlefield.mode == "battle", "wave 1 battle did not start")
		report.wavesStarted = report.wavesStarted + 1
		report.stage = "battle1"
		writeReport()
	end

	-- Track combat metrics & wave transitions
	if battlefield then
		report.maxAllies = math.max(report.maxAllies, #(battlefield.allies or {}))
		report.maxEnemies = math.max(report.maxEnemies, #(battlefield.enemies or {}))
		report.maxProjectiles = math.max(report.maxProjectiles, #(battlefield.projectiles or {}))
		if prevMode == "battle" and battlefield.mode == "spin" then
			report.wavesCleared = report.wavesCleared + 1
			report.stage = "after_wave_" .. report.wavesCleared
			writeReport()
		end
		prevMode = battlefield.mode

		-- Stage 6: If wave 1 cleared, trigger wave 2 spin & battle to exercise multi-wave progression + native wave-2 luck
		if not wave2Triggered and report.wavesCleared >= 1 and report.frames >= 1300 and battlefield.mode == "spin" then
			wave2Triggered = true
			if slot and slot.spin and not slot.spin.active then
				if pcall(function() slot:startSpin() end) and slot.spin.active then
					report.spinCount = report.spinCount + 1
				end
			end
			battlefield:spawn("W", 1)
			battlefield:spawn("A", 1)
			if battlefield:beginBattle(battlefield.area) == true then
				report.wavesStarted = report.wavesStarted + 1
				report.stage = "battle2"
				writeReport()
			end
		end
	end

	if report.frames == 2000 then
		assert(type(battlefield) == "table", "battlefield missing")
		assert(type(ui) == "table", "ui missing")
		assert(report.maxAllies >= 6 and report.maxEnemies >= 1, "combat entities missing")
		assert(report.wavesStarted >= 1 and report.spinCount >= 1, "gameplay cycle incomplete")
		assert(report.luckNativeOk and report.saveRoundtripOk, "native luck or save failed")
		report.stage = "complete"
		report.passed = true
		writeReport()
		love.event.quit(0)
	end
end

function love.draw()
	if origDraw then origDraw() end
	if report.frames == 90 then capture("menu") end
	if report.frames == 260 then capture("run") end
	if report.frames == 900 then capture("battle1") end
	if report.frames == 1700 then capture("battle2") end
end
