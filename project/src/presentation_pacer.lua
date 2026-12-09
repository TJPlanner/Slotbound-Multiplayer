local M = {}
local s1 = 60
local s2 = 30
local s3 = 1000
local s4 = 0.001
local s5 = {
	60,
	120,
	144,
	240
}
local s6 = 2
local s7 = {
	hidden = false,
	focused = true,
	presentSuppressed = false,
	lastSleepSeconds = 0,
	refreshKnown = false,
	installed = false,
	lastPresentSeconds = 0,
	lastDrawSeconds = 0,
	lastUpdateSeconds = 0,
	lastEventSeconds = 0,
	vsync = true,
	refreshHz = s1,
	lastTargetHz = s1
}

local function fn1(a1, ...)
	if type(a1) ~= "function" then
		return nil
	end

	local v1, v2, v3, v4 = pcall(a1, ...)

	if v1 then
		return v2, v3, v4
	end

	return nil
end

local function fn2(a1)
	if jit and jit.os == "Windows" then
		return true
	end

	local system = a1 and a1.system

	return system and system.getOS and fn1(system.getOS) == "Windows"
end

local function fn3(a1)
	local timer = a1 and a1.timer

	return timer and timer.getTime and fn1(timer.getTime) or os.clock()
end

function M.refresh()
	local loveApi = s7.loveApi or love
	local window = loveApi and loveApi.window

	if not window or not window.getMode then
		return
	end

	local v1, v2, v3 = fn1(window.getMode)
	local valType = type(v3) == "table" and tonumber(v3.refreshrate) or nil

	if valType and valType >= s2 and valType <= s3 then
		s7.refreshHz = valType
		s7.refreshKnown = true
	end

	local valType2 = type(v3) == "table" and v3.vsync or nil

	if valType2 == nil and window.getVSync then
		valType2 = fn1(window.getVSync)
	end

	if valType2 ~= nil then
		if type(valType2) == "boolean" then
			s7.vsync = valType2
		else
			s7.vsync = (tonumber(valType2) or 0) ~= 0
		end
	end
end

function M.monitorHz()
	return s7.refreshKnown and s7.refreshHz or nil
end

function M.frameCaps(a1)
	a1 = tonumber(a1)

	local list = {}

	for i, item in ipairs(s5) do
		if not a1 or a1 > item + s6 then
			list[#list + 1] = item
		end
	end

	return list
end

function M.frameCapValue(a1)
	a1 = tonumber(a1)

	for i, item in ipairs(s5) do
		if a1 == item then
			return item
		end
	end

	return nil
end

function M.setFrameCap(a1)
	s7.frameCap = M.frameCapValue(a1)
	s7.capDueAt = nil

	return s7.frameCap
end

function M.getFrameCap()
	return s7.frameCap
end

local function fn4()
	local frameCap = s7.frameCap

	if not frameCap then
		return nil
	end

	if s7.refreshKnown and frameCap + s6 >= s7.refreshHz then
		return nil
	end

	return frameCap
end

local function fn5(a1, a2)
	local v1 = os and os.getenv and os.getenv(a1)
	local v2 = tonumber(v1 or "")

	if v2 and v2 > 0 then
		return v2
	end

	if v1 == "0" then
		return nil
	end

	return a2
end

local s8 = os and os.getenv and os.getenv("SLOTBOUND_PACER_LEGACY_SLEEP") == "1" or false
local s9 = fn5("SLOTBOUND_PACER_BG_HZ", nil)
local s10 = fn5("SLOTBOUND_PACER_HIDDEN_HZ", 20)

local function fn6(a1)
	local window = a1 and a1.window

	if not window then
		return true, false, false
	end

	local v1 = true

	if window.hasFocus then
		local ok, res = pcall(window.hasFocus)

		if ok then
			v1 = res == true
		end
	end

	local v2 = false

	if window.isMinimized then
		local ok2, res2 = pcall(window.isMinimized)

		if ok2 and res2 == true then
			v2 = true
		end
	end

	if not v2 and window.isVisible then
		local ok3, res3 = pcall(window.isVisible)

		if ok3 and res3 == false then
			v2 = true
		end
	end

	return v1, v2, s7.vsync ~= false
end

local function fn7(a1)
	local v1, v2, v3 = fn6(a1)

	s7.focused = v1
	s7.hidden = v2
	s7.vsync = v3

	local refreshHz = math.max(s2, tonumber(s7.refreshHz) or s1)
	local v4 = not v2 and fn4() or nil

	if v4 and (v1 or not s9 or v4 < s9) then
		return v4, true, true
	end

	if v1 then
		return refreshHz, not v3
	end

	local v5 = v2 and s10 or s9

	if not v5 then
		return refreshHz, not v3
	end

	return v5, true
end

local function fn8(a1, a2, a3, a4)
	local timer = a1 and a1.timer

	if not timer or not timer.sleep then
		s7.lastSleepSeconds = 0

		return
	end

	local v1 = 1 / math.max(1, tonumber(a3) or s1) - math.max(0, fn3(a1) - a2)

	if v1 <= 0 and not s8 then
		if a4 then
			s7.lastSleepSeconds = 0

			return
		end

		s7.lastSleepSeconds = s4

		timer.sleep(s4)

		return
	end

	local v2 = v1 > s4 and v1 or s4

	s7.lastSleepSeconds = v2

	timer.sleep(v2)
end

local function fn9(a1, a2, a3, a4)
	local timer = a1 and a1.timer

	if not timer or not timer.sleep then
		s7.lastSleepSeconds = 0

		return
	end

	local v1 = 1 / a3
	local v2 = fn3(a1)
	local v3 = (s7.capDueAt or a2) + v1

	if v1 < v2 - v3 then
		v3 = v2
	elseif v3 - v2 > 2 * v1 then
		v3 = v2 + v1
	end

	s7.capDueAt = v3

	local v4 = v3 - v2

	if v4 > 0 then
		s7.lastSleepSeconds = v4

		timer.sleep(v4)
	elseif a4 then
		s7.lastSleepSeconds = 0
	else
		s7.lastSleepSeconds = s4

		timer.sleep(s4)
	end
end

local function fn10(a1)
	function a1.run()
		if a1.load then
			a1.load(a1.arg.parseGameArguments(arg), arg)
		end

		if a1.timer then
			a1.timer.step()
		end

		local v1 = 0

		return function()
			local v2 = fn3(a1)
			local v3, v4, v5 = fn7(a1)
			local hidden = s7.hidden

			if a1.event then
				a1.event.pump()

				for i, j, idx, idx2, idx3, idx4, idx5 in a1.event.poll() do
					if i == "quit" and (not a1.quit or not a1.quit()) then
						return j or 0
					end

					a1.handlers[i](j, idx, idx2, idx3, idx4, idx5)
				end
			end

			local v6 = fn3(a1)

			if a1.timer then
				v1 = a1.timer.step()
			end

			if a1.update then
				a1.update(v1)
			end

			local v7 = fn3(a1)

			s7.presentSuppressed = false

			local v8 = v7
			local v9 = false

			if hidden then
				s7.presentSuppressed = true
			elseif a1.graphics and a1.graphics.isActive() then
				a1.graphics.origin()
				a1.graphics.clear(a1.graphics.getBackgroundColor())

				if a1.draw then
					a1.draw()
				end

				v8 = fn3(a1)

				a1.graphics.present()

				v9 = true
			else
				s7.presentSuppressed = true
			end

			local v10 = fn3(a1)

			s7.lastEventSeconds = v6 - v2
			s7.lastUpdateSeconds = v7 - v6
			s7.lastDrawSeconds = v8 - v7
			s7.lastPresentSeconds = v10 - v8
			s7.lastTargetHz = v3

			if not v5 then
				s7.capDueAt = nil

				if v4 or not v9 then
					fn8(a1, v2, v3, v9)
				else
					s7.lastSleepSeconds = 0
				end
			else
				fn9(a1, v2, v3, v9)
			end
		end
	end
end

local function fn11(a1)
	function a1.run()
		if a1.load then
			a1.load(a1.arg.parseGameArguments(arg), arg)
		end

		if a1.timer then
			a1.timer.step()
		end

		local v1 = 0

		return function()
			local v2 = fn3(a1)

			if a1.event then
				a1.event.pump()

				for i, j, idx, idx2, idx3, idx4, idx5 in a1.event.poll() do
					if i == "quit" and (not a1.quit or not a1.quit()) then
						return j or 0
					end

					a1.handlers[i](j, idx, idx2, idx3, idx4, idx5)
				end
			end

			if a1.timer then
				v1 = a1.timer.step()
			end

			if a1.update then
				a1.update(v1)
			end

			local v3 = false

			if a1.graphics and a1.graphics.isActive() then
				a1.graphics.origin()
				a1.graphics.clear(a1.graphics.getBackgroundColor())

				if a1.draw then
					a1.draw()
				end

				a1.graphics.present()

				v3 = true
			end

			local v4 = fn4()

			if not v4 then
				s7.capDueAt = nil

				if a1.timer then
					a1.timer.sleep(s4)
				end
			else
				fn9(a1, v2, v4, v3)
			end
		end
	end
end

function M.getStatus()
	return {
		knownBlockedRenderer = false,
		fallbackActivated = false,
		installed = s7.installed,
		active = s7.installed and fn2(s7.loveApi or love),
		refreshHz = s7.refreshHz,
		frameCap = s7.frameCap,
		frameCapActive = fn4() ~= nil,
		lastSleepSeconds = s7.lastSleepSeconds,
		presentSuppressed = s7.presentSuppressed,
		foregroundRefreshHz = s7.refreshHz,
		focused = s7.focused,
		hidden = s7.hidden,
		vsync = s7.vsync,
		targetHz = s7.lastTargetHz,
		eventSeconds = s7.lastEventSeconds,
		updateSeconds = s7.lastUpdateSeconds,
		drawSeconds = s7.lastDrawSeconds,
		presentSeconds = s7.lastPresentSeconds
	}
end

function M.getBackgroundRefreshHz()
	return s9
end

function M.getHiddenRefreshHz()
	return s10
end

function M.adjustVSyncForMode(a1, a2)
	return a2
end

function M.install(a1)
	if s7.installed then
		return true
	end

	s7.loveApi = a1 or love

	if not s7.loveApi then
		return false
	end

	s7.installed = true

	M.refresh()

	if fn2(s7.loveApi) then
		fn10(s7.loveApi)
	else
		fn11(s7.loveApi)
	end

	return true
end

return M
