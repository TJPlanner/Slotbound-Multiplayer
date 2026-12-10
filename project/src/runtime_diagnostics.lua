local M = {}
local s1 = {
	lastSlowPresentLog = -100,
	lastSlowDrawLog = -100,
	lastSlowUpdateLog = -100,
	lastLowFpsLog = -100,
	lastStallLog = -100,
	slowSeconds = 0,
	lastPresentSeconds = 0,
	lastDrawSeconds = 0,
	lastUpdateSeconds = 0,
	sessionWritten = false,
	earlyHandlerInstalled = false,
	installed = false,
	lastHitchRateLog = -100,
	hitchWorstUpdate = 0,
	hitchWorstPresent = 0,
	hitchWorstDraw = 0,
	hitchWorstSeconds = 0,
	hitchCount = 0,
	lastRegressionRatio = 0,
	lastRegressionLog = -100
}
local s2 = 20
local s3 = 10
local s4 = 2
local s5 = 0.014285714285714285
local s6 = 5
local s7 = 60
local s8 = 2.5
local s9 = 0.016666666666666666
local s10 = 60
local s11 = 6
local s12 = 300

local function fn1()
	if love and love.timer and love.timer.getTime then
		local ok, res = pcall(love.timer.getTime)

		if ok and tonumber(res) then
			return tonumber(res)
		end
	end

	return os.clock()
end

local function fn2()
	local ok, res = pcall(os.date, "%Y-%m-%d %H:%M:%S")

	return ok and res or "unknown-time"
end

local function fn3(a1, a2)
	a1 = tostring(a1 or "")

	if a1 == "" then
		return a2
	end

	local v1 = a1:sub(-1)

	if v1 == "/" or v1 == "\\" then
		return a1 .. a2
	end

	local v2 = a1:find("\\", 1, true) and "\\" or "/"

	return a1 .. v2 .. a2
end

local function fn4(a1)
	if type(a1) ~= "string" or a1 == "" then
		return false
	end

	if not io or not io.open then
		return false
	end

	local v1 = io.open(fn3(a1, "main.lua"), "r")

	if not v1 then
		return false
	end

	v1:close()

	return true
end

local function fn5()
	local v1 = love and love.filesystem
	local v2 = false

	if v1 and v1.isFused then
		local ok, res = pcall(v1.isFused)

		v2 = ok and res == true
	end

	if v2 and jit and jit.os == "OSX" and v1 and v1.getSaveDirectory then
		local ok2, res2 = pcall(v1.getSaveDirectory)

		if ok2 and type(res2) == "string" and res2:sub(1, 1) == "/" then
			if v1.createDirectory then
				pcall(v1.createDirectory, "")
			end

			return fn3(res2, "errorlog.txt")
		end
	end

	if v1 and not v2 and v1.getSource then
		local ok3, res3 = pcall(v1.getSource)

		if ok3 and fn4(res3) then
			return fn3(res3, "errorlog.txt")
		end
	end

	if v1 and v1.getSourceBaseDirectory then
		local ok4, res4 = pcall(v1.getSourceBaseDirectory)

		if ok4 and type(res4) == "string" and res4 ~= "" then
			return fn3(res4, "errorlog.txt")
		end
	end

	if type(arg) == "table" then
		for i, item in ipairs({
			-2,
			-1,
			0
		}) do
			local v3 = arg[item]

			if type(v3) == "string" and v3 ~= "" then
				local v4 = v3:match("^(.*)[/\\][^/\\]+$")

				if v4 and v4 ~= "" then
					return fn3(v4, "errorlog.txt")
				end
			end
		end
	end

	return fn3(".", "errorlog.txt")
end

local function fn6(a1)
	local logFile = s1.logFile

	s1.logFile = nil

	if not logFile then
		return
	end

	if a1 then
		pcall(logFile.flush, logFile)
	end

	pcall(logFile.close, logFile)
end

local function fn7(a1, a2)
	a1 = tostring(a1 or "")

	if a1 == "" then
		return true
	end

	if not s1.logPath then
		s1.logPath = fn5()
	end

	local logFile = s1.logFile

	if not logFile and io and io.open then
		logFile = io.open(s1.logPath, "ab")

		if logFile then
			pcall(logFile.setvbuf, logFile, "full", 65536)

			s1.logFile = logFile
		end
	end

	if logFile then
		if pcall(function()
			assert(logFile:write(a1))

			if a2 then
				assert(logFile:flush())
			end
		end) then
			return true
		end

		fn6(false)
	end

	return false
end

local function fn8(a1)
	return type(a1) == "table" and #a1 or 0
end

local function fn9(a1, ...)
	if type(a1) ~= "function" then
		return nil
	end

	local v1, v2, v3, v4, v5 = pcall(a1, ...)

	if v1 then
		return v2, v3, v4, v5
	end

	return nil
end

local function fn10(a1)
	local gBattlefield = rawget(_G, "battlefield")
	local gUi = rawget(_G, "ui")
	local gPhase = rawget(_G, "phase")
	local wave = gBattlefield and gBattlefield.wave or nil
	local v1 = gUi and gUi.pauseOverlayState and gUi.pauseOverlayState.active == true
	local v2 = gUi and gUi._coreSelect and gUi._coreSelect.active == true
	local v3 = gBattlefield and gBattlefield.classSelect ~= nil
	local v4 = {
		"phase=" .. tostring(gPhase or "unknown"),
		"battleMode=" .. tostring(gBattlefield and gBattlefield.mode or "none"),
		"wave=" .. tostring(wave and wave.id or 0),
		"waveActive=" .. tostring(wave and wave.active == true or false),
		"fastForward=" .. tostring(gBattlefield and gBattlefield.battleFastForward == true or false),
		"paused=" .. tostring(v1),
		"coreModal=" .. tostring(v2),
		"classModal=" .. tostring(v3),
		"roster=" .. tostring(fn8(gBattlefield and gBattlefield.rosterUnits)),
		"allies=" .. tostring(fn8(gBattlefield and gBattlefield.allies)),
		"enemies=" .. tostring(fn8(gBattlefield and gBattlefield.enemies)),
		"projectiles=" .. tostring(fn8(gBattlefield and gBattlefield.projectiles)),
		"meteors=" .. tostring(fn8(gBattlefield and gBattlefield.meteors)),
		"vfx=" .. tostring(fn8(gBattlefield and gBattlefield.vfx)),
		"vfxQueued=" .. tostring(fn8(gBattlefield and gBattlefield.vfxList)),
		"effects=" .. tostring(fn8(gBattlefield and gBattlefield.effects)),
		string.format("luaMemoryMB=%.1f", (collectgarbage("count") or 0) / 1024)
	}

	if s1.lastNote and s1.lastNote ~= "" then
		v4[#v4 + 1] = "lastNote=" .. s1.lastNote
	end

	if love and love.audio and love.audio.getActiveSourceCount then
		local v5 = fn9(love.audio.getActiveSourceCount)

		if v5 then
			v4[#v4 + 1] = "activeAudioSources=" .. tostring(v5)
		end
	end

	if a1 and love and love.graphics then
		local v6, v7 = fn9(love.graphics.getDimensions)

		if v6 and v7 then
			v4[#v4 + 1] = ("window=%sx%s"):format(v6, v7)
		end

		local v8 = fn9(love.graphics.getStats)

		if type(v8) == "table" then
			v4[#v4 + 1] = "drawCalls=" .. tostring(v8.drawcalls or 0)
			v4[#v4 + 1] = "canvases=" .. tostring(v8.canvases or 0)
			v4[#v4 + 1] = string.format("textureMemoryMB=%.1f", (tonumber(v8.texturememory) or 0) / 1048576)
		end

		if love.window then
			local hasFocus = love.window.hasFocus and fn9(love.window.hasFocus)
			local isVisible = love.window.isVisible and fn9(love.window.isVisible)
			local isMinimized = love.window.isMinimized and fn9(love.window.isMinimized)
			local v9
			local v10

			if love.window.getFullscreen then
				v9, v10 = fn9(love.window.getFullscreen)
			end

			local v11

			if love.window.getMode then
				local v12, v13, v14 = fn9(love.window.getMode)

				v11 = v14
			end

			local getVSync = love.window.getVSync and fn9(love.window.getVSync)

			if hasFocus ~= nil then
				v4[#v4 + 1] = "focused=" .. tostring(hasFocus == true)
			end

			if isVisible ~= nil then
				v4[#v4 + 1] = "visible=" .. tostring(isVisible == true)
			end

			if isMinimized ~= nil then
				v4[#v4 + 1] = "minimized=" .. tostring(isMinimized == true)
			end

			if v9 ~= nil then
				v4[#v4 + 1] = "fullscreen=" .. tostring(v9 == true)

				if v10 then
					v4[#v4 + 1] = "fullscreenType=" .. tostring(v10)
				end
			end

			if type(v11) == "table" then
				v4[#v4 + 1] = "borderless=" .. tostring(v11.borderless == true)
			end

			if getVSync ~= nil then
				v4[#v4 + 1] = "vsync=" .. tostring(getVSync)
			end
		end

		local gPresentationPacer = rawget(_G, "PresentationPacer")

		if gPresentationPacer and gPresentationPacer.getStatus then
			local v15 = fn9(gPresentationPacer.getStatus)

			if type(v15) == "table" then
				v4[#v4 + 1] = "presentationPacing=" .. tostring(v15.active == true)

				if tonumber(v15.refreshHz) then
					v4[#v4 + 1] = string.format("presentationHz=%.3f", tonumber(v15.refreshHz))
				end

				if v15.presentSuppressed ~= nil then
					v4[#v4 + 1] = "presentationSuppressed=" .. tostring(v15.presentSuppressed == true)
				end

				if v15.fallbackActivated then
					v4[#v4 + 1] = "presentationFallback=" .. tostring(v15.fallbackReason or true)
				end
			end
		end
	end

	return table.concat(v4, ", ")
end

local s13 = 5
local s14 = 15
local s15 = 6000
local s16 = {
	stopped = false,
	samples = 0,
	later = {}
}

local function fn11(uint16T, a1)
	local list = {}
	local count = 0

	while count < a1 do
		local v1 = tonumber(uint16T[count])
		local v2 = v1

		if v1 >= 55296 and v1 <= 56319 and a1 > count + 1 then
			local v3 = tonumber(uint16T[count + 1])

			if v3 >= 56320 and v3 <= 57343 then
				v2 = 65536 + (v1 - 55296) * 1024 + (v3 - 56320)
				count = count + 1
			end
		end

		if v2 < 128 then
			list[#list + 1] = string.char(v2)
		elseif v2 < 2048 then
			list[#list + 1] = string.char(192 + math.floor(v2 / 64), 128 + v2 % 64)
		elseif v2 < 65536 then
			list[#list + 1] = string.char(224 + math.floor(v2 / 4096), 128 + math.floor(v2 / 64) % 64, 128 + v2 % 64)
		else
			list[#list + 1] = string.char(240 + math.floor(v2 / 262144), 128 + math.floor(v2 / 4096) % 64, 128 + math.floor(v2 / 64) % 64, 128 + v2 % 64)
		end

		count = count + 1
	end

	return table.concat(list)
end

local function fn12()
	if s16.api ~= nil then
		return s16.api or nil
	end

	s16.api = false

	if not jit or jit.os ~= "Windows" then
		return nil
	end

	local okFfi, ffi = pcall(require, "ffi")

	if not okFfi or not ffi then
		return nil
	end

	for i, item in ipairs({
		"void* SbDiagCurrentProcess(void) __asm__(\"GetCurrentProcess\");",
		"int SbDiagEnumModules(void* process, void** modules, uint32_t bytes, uint32_t* needed) __asm__(\"K32EnumProcessModules\");",
		"uint32_t SbDiagModuleFileName(void* module, uint16_t* name, uint32_t size) __asm__(\"GetModuleFileNameW\");",
		"uint32_t SbDiagWindowsDirectory(uint16_t* buffer, uint32_t size) __asm__(\"GetWindowsDirectoryW\");",
		"typedef struct { uint32_t length, load; uint64_t totalPhysical, availablePhysical, totalPage, availablePage, " .. "totalVirtual, availableVirtual, availableExtended; } SbDiagMemoryStatus;",
		"int SbDiagGlobalMemoryStatus(SbDiagMemoryStatus* status) __asm__(\"GlobalMemoryStatusEx\");",
		"int SbDiagRegGetValue(void* key, const char* subkey, const char* value, uint32_t flags, uint32_t* kind, " .. "void* data, uint32_t* size) __asm__(\"RegGetValueA\");",
		"int32_t SbDiagQuerySystemInformation(int32_t class, void* data, uint32_t size, uint32_t* needed) " .. "__asm__(\"NtQuerySystemInformation\");"
	}) do
		pcall(ffi.cdef, item)
	end

	local ok, res = pcall(ffi.load, "advapi32")
	local ok2, res2 = pcall(ffi.load, "ntdll")

	s16.api = {
		ffi = ffi,
		C = ffi.C,
		advapi32 = ok and res or nil,
		ntdll = ok2 and res2 or nil
	}

	return s16.api
end

local function fn13(a1, a2, a3, a4, a5)
	if not a1.advapi32 then
		return nil
	end

	local ffi = a1.ffi
	local uint8T = ffi.new("uint8_t[?]", a5)
	local uint32T = ffi.new("uint32_t[1]", a5)
	local ok, res = pcall(function()
		return a1.advapi32.SbDiagRegGetValue(ffi.cast("void*", ffi.cast("intptr_t", -2147483646)), a2, a3, a4, nil, uint8T, uint32T)
	end)

	if not ok or res ~= 0 then
		return nil
	end

	return uint8T, tonumber(uint32T[0]) or 0
end

local function fn14(a1, a2, a3)
	local v1, v2 = fn13(a1, a2, a3, 2, 512)

	if not v1 or v2 <= 1 then
		return nil
	end

	local ffi = a1.ffi.string(v1, v2 - 1):gsub("%z.*$", ""):gsub("%s+", " "):gsub("^ ", ""):gsub(" $", "")

	return ffi ~= "" and ffi or nil
end

local function fn15(a1)
	local list = {}
	local list2 = {}
	local v1 = "HARDWARE\\DESCRIPTION\\System\\CentralProcessor\\0"

	if a1 then
		list2[#list2 + 1] = fn14(a1, v1, "ProcessorNameString")
	end

	local v2 = os.getenv and os.getenv("PROCESSOR_IDENTIFIER")

	if v2 and v2 ~= "" then
		list2[#list2 + 1] = v2
	end

	if a1 then
		local v3, v4 = fn13(a1, v1, "Update Revision", 8, 8)

		if v3 and (v4 == 4 or v4 == 8) then
			local v5 = v3[0] + v3[1] * 256 + v3[2] * 65536 + v3[3] * 16777216
			local v6 = v4 == 8 and v3[4] + v3[5] * 256 + v3[6] * 65536 + v3[7] * 16777216 or 0

			list2[#list2 + 1] = ("microcode 0x%X"):format(v6 ~= 0 and v6 or v5)
		end
	end

	local getProcessorCount = love and love.system and love.system.getProcessorCount and fn9(love.system.getProcessorCount)

	if tonumber(getProcessorCount) then
		list2[#list2 + 1] = ("%d logical processors"):format(getProcessorCount)
	end

	if #list2 > 0 then
		list[#list + 1] = "cpu=" .. table.concat(list2, " | ")
	end

	if a1 then
		local v7 = "SOFTWARE\\Microsoft\\Windows NT\\CurrentVersion"
		local v8 = fn14(a1, v7, "CurrentBuildNumber")

		if v8 then
			local v9 = fn13(a1, v7, "UBR", 16, 4)
			local v10 = v9 and v9[0] + v9[1] * 256 + v9[2] * 65536 + v9[3] * 16777216
			local v11 = fn14(a1, v7, "DisplayVersion")

			list[#list + 1] = ("windows=build %s%s%s"):format(v8, v10 and "." .. v10 or "", v11 and " " .. v11 or "")
		end
	end

	return list
end

local function fn16(a1)
	local ffi = a1.ffi
	local diagMemoryStatus = ffi.new("SbDiagMemoryStatus")

	diagMemoryStatus.length = ffi.sizeof("SbDiagMemoryStatus")

	if a1.C.SbDiagGlobalMemoryStatus(diagMemoryStatus) == 0 then
		return nil
	end

	return ("memory=%d MB total, %d MB available"):format(tonumber(diagMemoryStatus.totalPhysical) / 1048576, tonumber(diagMemoryStatus.availablePhysical) / 1048576)
end

local function fn17(a1)
	local ffi = a1.ffi
	local v1 = a1.C
	local v2 = 2048
	local void = ffi.new("void*[?]", v2)
	local uint32T = ffi.new("uint32_t[1]")

	if v1.SbDiagEnumModules(v1.SbDiagCurrentProcess(), void, v2 * ffi.sizeof("void*"), uint32T) == 0 then
		return nil
	end

	local v3 = math.min(v2, math.floor(tonumber(uint32T[0]) / ffi.sizeof("void*")))
	local uint16T = ffi.new("uint16_t[?]", 1024)
	local list = {}

	for i = 0, v3 - 1 do
		local v4 = tonumber(v1.SbDiagModuleFileName(void[i], uint16T, 1024)) or 0

		if v4 > 0 then
			list[#list + 1] = fn11(uint16T, math.min(v4, 1023))
		end
	end

	if #list == 0 then
		return nil
	end

	local function fn38(a2)
		return a2:gsub("/", "\\"):lower()
	end

	local function fn39(a2, a3)
		return a3 ~= nil and a3 ~= "" and fn38(a2):sub(1, #a3 + 1) == fn38(a3) .. "\\"
	end

	local v5 = list[1]:match("^(.*)[/\\][^/\\]+$")
	local v6
	local v7 = tonumber(v1.SbDiagWindowsDirectory(uint16T, 1024)) or 0

	if v7 > 0 then
		v6 = fn11(uint16T, math.min(v7, 1023))
	end

	local v8 = os.getenv and os.getenv("USERPROFILE")
	local list2 = {}

	for j, item in ipairs(list) do
		local v9
		local v10

		if fn39(item, v5) then
			v9, v10 = "game", item:sub(#v5 + 2)
		elseif fn39(item, v6) then
			v9, v10 = "windows", item:sub(#v6 + 2)
			v10 = v10:match("^[Ss][Yy][Ss][Tt][Ee][Mm]32[/\\]([^/\\]+)$") or v10
		else
			v9, v10 = "other", item

			if fn39(item, v8) then
				v10 = "%USERPROFILE%" .. item:sub(#v8 + 1)
			end
		end

		list2[#list2 + 1] = {
			group = v9,
			name = v10,
			key = v9 .. ":" .. fn38(v10)
		}
	end

	return list2
end

local s17 = 296

local function fn18(a1)
	if not a1.ntdll then
		return nil, "no ntdll"
	end

	local ffi = a1.ffi
	local v1 = 1048576

	s16.driverBuffer = s16.driverBuffer or ffi.new("uint8_t[?]", v1)

	local driverBuffer = s16.driverBuffer
	local uint32T = ffi.new("uint32_t[1]")
	local v2 = a1.ntdll.SbDiagQuerySystemInformation(11, driverBuffer, v1, uint32T)

	if v2 ~= 0 then
		return nil, ("status 0x%08X"):format(v2 % 4294967296)
	end

	local v3 = tonumber(ffi.cast("uint32_t*", driverBuffer)[0]) or 0
	local v4 = math.min(v3, math.floor((v1 - 8) / s17))
	local v5 = os.getenv and os.getenv("USERPROFILE")
	local list = {}

	for i = 0, v4 - 1 do
		local v6 = driverBuffer + 8 + i * s17
		local v7 = tonumber(ffi.cast("uint16_t*", v6 + 38)[0]) or 0
		local v8 = ffi.string(v6 + 40, 256):gsub("%z.*$", "")
		local v9 = v8

		if v8:sub(1, 12):lower() ~= "\\systemroot\\" then
			v9 = v8:gsub("^\\%?%?\\", "")

			if v5 and v5 ~= "" and v9:sub(1, #v5):lower() == v5:lower() then
				v9 = "%USERPROFILE%" .. v9:sub(#v5 + 1)
			end
		else
			v9 = v8:sub(math.min(#v8, v7) + 1)
		end

		if v9 ~= "" then
			list[#list + 1] = {
				group = "driver",
				name = v9,
				key = "driver:" .. v8:lower()
			}
		end
	end

	return list
end

local function fn19(a1, a2)
	local list = {}

	for i, item in ipairs(a1) do
		if item.group == a2 then
			list[#list + 1] = item.name
		end
	end

	local joined = table.concat(list, "; ")

	if #joined > s15 then
		joined = joined:sub(1, s15) .. " ... (cut)"
	end

	return #list, joined
end

local function fn20(a1)
	local v1 = fn12()

	if not s16.machine then
		s16.machine = fn15(v1)
	end

	local list = {}

	for i, item in ipairs(s16.machine) do
		list[#list + 1] = item
	end

	if not v1 then
		s16.stopped = true
		s16.text = #list > 0 and table.concat(list, "\n") or nil

		return
	end

	list[#list + 1] = fn16(v1)

	local v2 = s16.known == nil

	s16.known = s16.known or {}

	local list2 = {}

	local function fn38(a2)
		for j, item2 in ipairs(a2) do
			if not s16.known[item2.key] then
				s16.known[item2.key] = true

				if not v2 then
					list2[#list2 + 1] = item2
					s16.later[#s16.later + 1] = ("+%ds %s:%s"):format(math.max(0, math.floor(a1 - (s16.startedAt or a1))), item2.group, item2.name)
				end
			end
		end
	end

	local v3 = fn17(v1)

	if v3 then
		fn38(v3)

		local v4, v5 = fn19(v3, "game")
		local v6, v7 = fn19(v3, "windows")
		local v8, v9 = fn19(v3, "other")

		list[#list + 1] = ("modules=%d loaded: game %d, windows %d, other %d"):format(#v3, v4, v6, v8)
		list[#list + 1] = "modules.other=" .. (v8 > 0 and v9 or "none")
		list[#list + 1] = "modules.game=" .. v5
		list[#list + 1] = "modules.windows=" .. v7
	end

	local v10, v11, v12 = pcall(fn18, v1)

	if not v10 or not v11 then
		list[#list + 1] = "drivers=unavailable (" .. tostring(v10 and v12 or v11):sub(1, 80) .. ")"
	else
		fn38(v11)

		local v13, v14 = fn19(v11, "driver")

		list[#list + 1] = ("drivers=%d loaded"):format(v13)
		list[#list + 1] = "drivers.list=" .. v14
	end

	if #s16.later > 0 then
		list[#list + 1] = "later=" .. table.concat(s16.later, "; ")
	end

	s16.text = table.concat(list, "\n")

	return list2
end

local s18
local s19 = {
	started = false,
	contextAt = -100
}
local s20

local function fn21(a1)
	if s16.stopped then
		return
	end

	if s16.nextAt and a1 < s16.nextAt then
		return
	end

	s16.startedAt = s16.startedAt or a1
	s16.nextAt = a1 + (s16.samples == 0 and s13 or s14)
	s16.samples = s16.samples + 1

	local ok, res = pcall(fn20, a1)

	if not ok then
		s16.stopped = true
		s16.text = s16.text or "environment=unavailable: " .. tostring(res):sub(1, 160)

		return
	end

	if s1.sessionWritten and type(res) == "table" and #res > 0 then
		local list = {}

		for i, item in ipairs(res) do
			list[#list + 1] = item.group .. ":" .. item.name
		end

		pcall(s18, "MODULES", "loaded after the session header: " .. table.concat(list, "; "), false, true)
	end

	if s20 then
		pcall(s20)
	end
end

local function fn22()
	local v1 = {
		"time=" .. fn2(),
		"logPath=" .. tostring(s1.logPath or fn5())
	}

	if love and love.getVersion then
		local v2, v3, v4, v5 = fn9(love.getVersion)

		if v2 then
			v1[#v1 + 1] = ("love=%s.%s.%s %s"):format(tostring(v2), tostring(v3), tostring(v4), tostring(v5 or ""))
		end
	end

	if love and love.system and love.system.getOS then
		v1[#v1 + 1] = "os=" .. tostring(fn9(love.system.getOS) or "unknown")
	end

	if love and love.graphics and love.graphics.getRendererInfo then
		local v6, v7, v8, v9 = fn9(love.graphics.getRendererInfo)

		if v6 then
			v1[#v1 + 1] = ("renderer=%s | %s | %s | %s"):format(tostring(v6), tostring(v7), tostring(v8), tostring(v9))
		end
	end

	v1[#v1 + 1] = s16.text or "environment=not sampled yet"

	return table.concat(v1, "\n")
end

local function fn23()
	if s1.sessionWritten then
		return
	end

	if s19.pulse and s19.pulse.headerWritten ~= 0 then
		s1.sessionWritten = true

		return
	end

	if not s1.logPath then
		s1.logPath = fn5()
	end

	s1.sessionWritten = fn7(("\n===== SlotBound diagnostic session =====\n%s\n%s\n"):format(fn22(), fn10(true)))

	if s1.sessionWritten and s19.pulse then
		s19.pulse.headerWritten = 1
	end
end

function s18(a1, a2, a3, a4)
	fn23()
	fn7(("[%s] [%s] %s\n%s\n"):format(fn2(), tostring(a1 or "INFO"), tostring(a2 or ""), fn10(a3 == true)), a4 == true)
end

function M.getLogPath()
	if not s1.logPath then
		s1.logPath = fn5()
	end

	return s1.logPath
end

local s21 = 5
local s22 = 0.25
local stage = {
	off = 0,
	events = 4,
	present = 3,
	draw = 2,
	update = 1
}
local s23 = "slotbound.diagnostics.header"
local s24 = "  typedef struct {\n    uint32_t beat, stage, frame, quit, headerWritten, inCall, callSeq, markSeq, contextSeq;\n    double stageAt, callAt, markAt;\n    char call[200];\n    char mark[200];\n    char context[800];\n  } SbDiagPulse;\n"

local function fn24(a1, a2, a3)
	local pulse = s19.pulse
	local ffi = s19.ffi

	if not pulse then
		return
	end

	a3 = tostring(a3 or "")

	local v1 = ffi.sizeof(pulse[a1]) - 1

	if v1 < #a3 then
		a3 = a3:sub(1, v1)
	end

	pulse[a2] = (pulse[a2] + 1) % 4294967296

	ffi.copy(pulse[a1], a3, #a3)

	pulse[a1][#a3] = 0
	pulse[a2] = (pulse[a2] + 1) % 4294967296
end

local function fn25(a1, a2)
	local pulse = s19.pulse

	if not pulse then
		return
	end

	if a1 == stage.update then
		pulse.inCall = 0
	end

	pulse.stage = a1
	pulse.stageAt = a2
	pulse.beat = (pulse.beat + 1) % 4294967296
end

local function fn26(a1, a2, a3, a4, a5, a6, a7)
	require("love.timer")
	require("love.thread")

	local ffi = require("ffi")

	ffi.cdef(a1)

	local v1 = ffi.cast("SbDiagPulse *", ffi.cast("uintptr_t", a2))
	local v2 = love.thread.getChannel(a7)
	local now = love.timer.getTime
	local sleep = love.timer.sleep
	local v3 = {
		[0] = "off",
		"update",
		"draw",
		"present",
		"the events between frames"
	}

	local function fn38()
		return false
	end

	if ffi.os == "Windows" and (tonumber(a6) or 0) > 0 then
		local v4 = pcall(ffi.cdef, "      typedef struct { uint32_t size, flags; void *active, *focus, *capture, *menuOwner, *moveSize, *caret; int32_t rect[4]; } SbDiagGuiThread;\n      int SbDiagGuiThreadInfo(uint32_t thread, SbDiagGuiThread *info) __asm__(\"GetGUIThreadInfo\");\n    ")
		local ok, res = pcall(ffi.load, "user32")

		if v4 and ok and res then
			local diagGuiThread = ffi.new("SbDiagGuiThread")

			function fn38()
				diagGuiThread.size = ffi.sizeof(diagGuiThread)

				local ok2, res2 = pcall(function()
					return res.SbDiagGuiThreadInfo(a6, diagGuiThread)
				end)

				return ok2 and res2 ~= 0 and math.floor(diagGuiThread.flags / 2) % 16 > 0
			end
		end
	end

	local function fn39(a8, a9)
		for i = 1, 4 do
			local v12 = v1[a9]
			local v13 = ffi.string(v1[a8])

			if v12 % 2 == 0 and v1[a9] == v12 then
				return v13
			end
		end

		return ffi.string(v1[a8])
	end

	local function fn40(a8)
		local v12 = io.open(a3, "ab")

		if not v12 then
			return false
		end

		if v1.headerWritten == 0 then
			local v13 = v2:peek()

			if type(v13) == "string" then
				v1.headerWritten = 2

				v12:write(v13)
			end
		end

		v12:write(a8)
		v12:close()

		return true
	end

	local function fn41(a8)
		local formatted = {
			("in %s for %.1f s (frame %d)"):format(v3[tonumber(v1.stage)] or tostring(v1.stage), a8 - v1.stageAt, v1.frame)
		}
		local v12 = fn39("call", "callSeq")

		if v12 ~= "" then
			formatted[#formatted + 1] = v1.inCall ~= 0 and ("inside %s for %.1f s"):format(v12, a8 - v1.callAt) or ("last resource call %s, done %.1f s ago"):format(v12, a8 - v1.callAt)
		end

		local v13 = fn39("mark", "markSeq")

		if v13 ~= "" then
			formatted[#formatted + 1] = ("last note \"%s\", %.1f s ago"):format(v13, a8 - v1.markAt)
		end

		return table.concat(formatted, "; ") .. "\n" .. fn39("context", "contextSeq")
	end

	local v5 = {
		a4,
		15,
		60
	}
	local beat = v1.beat
	local v6 = now()
	local v7 = now()
	local v8
	local v9 = 1

	while v1.quit == 0 do
		sleep(a5)

		local v10 = now()

		if v10 - v7 > a5 + 2 then
			v6 = v10
		end

		v7 = v10

		if v1.beat ~= beat or v1.stage == 0 then
			if v8 then
				fn40(("[%s] [HANG] the game answered again after %.1f s\n"):format(os.date("%Y-%m-%d %H:%M:%S"), v10 - v8))
			end

			beat, v6, v8, v9 = v1.beat, v10, nil, 1
		else
			local v11 = v5[v9]

			if v11 and v11 <= v10 - v6 then
				if fn38() then
					v6 = v10
				else
					v8 = v8 or v6
					v9 = v9 + 1

					fn40(("[%s] [HANG] the game has not answered for %.1f s: %s\n"):format(os.date("%Y-%m-%d %H:%M:%S"), v10 - v6, fn41(v10)))
				end
			end
		end
	end
end

function s20()
	if not s19.channel then
		return
	end

	local ok, res = pcall(function()
		return ("\n===== SlotBound diagnostic session =====\n%s\n"):format(fn22())
	end)

	if not ok then
		return
	end

	s19.channel:clear()
	s19.channel:push(res)
end

local function fn27(a1)
	if s19.started and not a1 then
		return s19.worker ~= nil
	end

	s19.started = true

	if not a1 and os.getenv("SLOTBOUND_HANG_WATCH") == "0" then
		return false
	end

	if not love or not love.thread or not love.filesystem or not love.timer then
		return false
	end

	local okFfi, ffi = pcall(require, "ffi")

	if not okFfi or not ffi then
		return false
	end

	pcall(ffi.cdef, s24)
	pcall(ffi.cdef, "void *SbDiagAlloc(size_t count, size_t size) __asm__(\"calloc\");")

	local ok, res = pcall(function()
		return ffi.C.SbDiagAlloc(1, ffi.sizeof("SbDiagPulse"))
	end)

	if not ok or res == nil then
		return false
	end

	local v1 = 0

	if jit and jit.os == "Windows" then
		pcall(ffi.cdef, "uint32_t SbDiagCurrentThreadId(void) __asm__(\"GetCurrentThreadId\");")

		local ok2, res2 = pcall(function()
			return ffi.C.SbDiagCurrentThreadId()
		end)

		if ok2 then
			v1 = tonumber(res2) or 0
		end
	end

	local ok3, res3 = pcall(function()
		return love.thread.newThread(love.filesystem.newFileData(string.dump(fn26), "hang_watch_worker.lua"))
	end)

	if not ok3 or not res3 then
		return false
	end

	a1 = a1 or {}

	if s19.pulse then
		s19.pulse.quit = 1
	end

	s19.pulse, s19.ffi = ffi.cast("SbDiagPulse *", res), ffi
	s19.channel = love.thread.getChannel(s23)
	s19.contextAt = -100

	s20()

	if not pcall(res3.start, res3, s24, tonumber(ffi.cast("uintptr_t", res)), a1.logPath or M.getLogPath(), a1.seconds or s21, a1.poll or s22, v1, s23) then
		s19.pulse, s19.worker = nil

		return false
	end

	s19.worker = res3

	return true
end

local function fn28(a1)
	local valType = type(a1)

	if valType == "string" then
		return "\"" .. a1:sub(1, 120):gsub("%s+", " ") .. "\""
	end

	if valType == "number" or valType == "boolean" or valType == "nil" then
		return tostring(a1)
	end

	if valType == "userdata" and a1.typeOf then
		local ok, res = pcall(function()
			return a1.getFilename and a1:getFilename() or nil
		end)
		local ok2, res2 = pcall(function()
			return a1:type()
		end)

		return (ok2 and tostring(res2) or "object") .. (ok and res and " \"" .. tostring(res):sub(1, 100) .. "\"" or "")
	end

	return valType
end

local function fn29(a1, a2, a3)
	local v1 = a1 and a1[a2]

	if type(v1) ~= "function" then
		return false
	end

	local function fn38(...)
		local pulse = s19.pulse

		if pulse then
			pulse.inCall = 0
			pulse.callAt = fn1()
		end

		return ...
	end

	a1[a2] = function(...)
		if s19.pulse then
			local v2 = ...
			local ok, res = pcall(fn28, v2)

			fn24("call", "callSeq", a3 .. " " .. (ok and res or "?"))

			s19.pulse.callAt = fn1()
			s19.pulse.inCall = 1
		end

		return fn38(v1(...))
	end

	return true
end

M.hangWatch = {
	seconds = s21,
	stage = stage,
	start = function(a1)
		return fn27(a1 or {})
	end,
	stop = function()
		if s19.pulse then
			s19.pulse.quit = 1
		end
	end,
	beat = function(a1)
		fn25(a1 or stage.update, fn1())
	end,
	call = fn29,
	pulse = function()
		return s19.pulse
	end,
	worker = function()
		return s19.worker
	end,
	running = function()
		return s19.worker ~= nil and s19.worker:isRunning()
	end
}

function M.note(a1)
	s1.lastNote = tostring(a1 or "")

	if s19.pulse then
		fn24("mark", "markSeq", s1.lastNote)

		s19.pulse.markAt = fn1()
	end
end

function M.recordOperation(a1, a2, a3)
	a2 = tonumber(a2) or 0

	if a2 < 0.25 then
		return
	end

	s18("SLOW_OPERATION", ("%s took %.1f ms%s"):format(tostring(a1 or "operation"), a2 * 1000, a3 and "; " .. tostring(a3) or ""), a2 >= 0.25)
end

function M.recordEvent(a1, a2)
	s18(tostring(a1 or "EVENT"), a2, false, true)
end

function M.recordFatal(a1, a2, a3)
	if s19.pulse then
		s19.pulse.stage = stage.off
	end

	local v1 = tostring(a1 or "unknown error")

	if a3 and a3 ~= "" then
		v1 = v1 .. "\nContext: " .. tostring(a3)
	end

	if a2 and a2 ~= "" then
		v1 = v1 .. "\nTraceback:\n" .. tostring(a2)
	end

	s18("FATAL_ERROR", v1, true, true)
end

function M.installEarlyErrorHandler()
	if s1.earlyHandlerInstalled or not love then
		return
	end

	s1.earlyHandlerInstalled = true

	local errorhandler = love.errorhandler

	function love.errorhandler(a1)
		local v1 = debug and debug.traceback and debug.traceback("", 2) or ""

		if require("src.web_menu_build").enabled then
			print("SLOTBOUND_WEB_ERROR " .. tostring(a1) .. "\n" .. v1)
		end

		pcall(M.recordFatal, a1, v1, "startup=true")

		if errorhandler then
			return errorhandler(a1)
		end

		return function()
			return 1
		end
	end
end

local function fn30()
	local v1 = {
		images = 0,
		canvases = 0,
		textureMiB = 0,
		fonts = 0,
		luaKiB = collectgarbage("count") or 0
	}

	if love and love.graphics and love.graphics.getStats then
		local v2 = fn9(love.graphics.getStats)

		if type(v2) == "table" then
			v1.images = tonumber(v2.images) or 0
			v1.canvases = tonumber(v2.canvases) or 0
			v1.fonts = tonumber(v2.fonts) or 0
			v1.textureMiB = (tonumber(v2.texturememory) or 0) / 1048576
		end
	end

	if love and love.audio and love.audio.getActiveSourceCount then
		v1.audioSources = tonumber(fn9(love.audio.getActiveSourceCount)) or 0
	end

	return v1
end

local function fn31(a1, a2)
	if type(a1) ~= "table" or type(a2) ~= "table" then
		return "unavailable"
	end

	return ("luaMB %.1f->%.1f, images %d->%d, canvases %d->%d, fonts %d->%d, " .. "textureMiB %.1f->%.1f, audioSources %s->%s"):format((a1.luaKiB or 0) / 1024, (a2.luaKiB or 0) / 1024, a1.images or 0, a2.images or 0, a1.canvases or 0, a2.canvases or 0, a1.fonts or 0, a2.fonts or 0, a1.textureMiB or 0, a2.textureMiB or 0, tostring(a1.audioSources or "?"), tostring(a2.audioSources or "?"))
end

local function fn32(a1)
	local emaFrameSeconds = s1.emaFrameSeconds

	if not emaFrameSeconds then
		return
	end

	s1.sessionStartedAt = s1.sessionStartedAt or a1

	local v1 = a1 - s1.sessionStartedAt

	if not s1.baselineFrameSeconds then
		if v1 >= s2 + s3 then
			s1.baselineFrameSeconds = emaFrameSeconds
			s1.baselineSnapshot = fn30()
		end

		return
	end

	local v2 = emaFrameSeconds / math.max(1e-06, s1.baselineFrameSeconds)

	if not (v2 >= s4 and emaFrameSeconds >= s5) then
		s1.regressionSince = nil

		return
	end

	s1.regressionSince = s1.regressionSince or a1

	if a1 - s1.regressionSince < s6 then
		return
	end

	local v3 = v2 >= s1.lastRegressionRatio * 1.5

	if a1 - s1.lastRegressionLog < s7 and not v3 then
		return
	end

	s1.lastRegressionLog = a1
	s1.lastRegressionRatio = v2

	local v4 = fn30()

	s18("FRAME_TIME_REGRESSION", ("frame time %.1f ms (%.1f FPS) is %.1fx the session baseline %.1f ms " .. "(%.1f FPS) after %.1f min; growth: %s"):format(emaFrameSeconds * 1000, 1 / math.max(1e-06, emaFrameSeconds), v2, s1.baselineFrameSeconds * 1000, 1 / math.max(1e-06, s1.baselineFrameSeconds), v1 / 60, fn31(s1.baselineSnapshot, v4)), true, true)
end

local function fn33(a1, a2)
	local baselineFrameSeconds = s1.baselineFrameSeconds

	if not baselineFrameSeconds then
		return
	end

	s1.hitchWindowStartedAt = s1.hitchWindowStartedAt or a1

	if a2 >= math.max(baselineFrameSeconds * s8, s9) then
		s1.hitchCount = s1.hitchCount + 1

		if a2 > s1.hitchWorstSeconds then
			s1.hitchWorstSeconds = a2
			s1.hitchWorstUpdate = s1.lastUpdateSeconds
			s1.hitchWorstDraw = s1.lastDrawSeconds
			s1.hitchWorstPresent = s1.lastPresentSeconds
		end
	end

	local v1 = a1 - s1.hitchWindowStartedAt

	if v1 < s10 then
		return
	end

	local hitchCount = s1.hitchCount
	local hitchWorstSeconds = s1.hitchWorstSeconds
	local hitchWorstUpdate = s1.hitchWorstUpdate
	local hitchWorstDraw = s1.hitchWorstDraw
	local hitchWorstPresent = s1.hitchWorstPresent

	s1.hitchWindowStartedAt = a1
	s1.hitchCount = 0
	s1.hitchWorstSeconds = 0
	s1.hitchWorstUpdate, s1.hitchWorstDraw, s1.hitchWorstPresent = 0, 0, 0

	if hitchCount < s11 then
		return
	end

	if a1 - s1.lastHitchRateLog < s12 then
		return
	end

	s1.lastHitchRateLog = a1

	s18("HITCH_RATE", ("%d long frames in %.0f s (baseline %.1f ms); worst %.1f ms " .. "= update %.1f + draw %.1f + present %.1f; session %.1f min; growth: %s"):format(hitchCount, v1, (baselineFrameSeconds or 0) * 1000, hitchWorstSeconds * 1000, hitchWorstUpdate * 1000, hitchWorstDraw * 1000, hitchWorstPresent * 1000, (a1 - (s1.sessionStartedAt or a1)) / 60, fn31(s1.baselineSnapshot, fn30())), true, true)
end

local function fn34(a1)
	local v1 = fn1()

	a1 = tonumber(a1) or 0

	if a1 ~= a1 or a1 < 0 or a1 == math.huge then
		a1 = 0
	end

	fn21(v1)

	if s19.pulse then
		s19.pulse.frame = (s19.pulse.frame + 1) % 4294967296

		fn25(stage.update, v1)

		if v1 - s19.contextAt >= 1 then
			s19.contextAt = v1

			local ok, res = pcall(fn10, false)

			if ok then
				fn24("context", "contextSeq", res)
			end
		end
	end

	local v2 = true
	local v3 = true

	if love and love.window then
		if love.window.hasFocus then
			v2 = fn9(love.window.hasFocus) ~= false
		end

		if love.window.isVisible then
			v3 = fn9(love.window.isVisible) ~= false
		end
	end

	if not v2 or not v3 then
		s1.emaFrameSeconds = nil
		s1.slowSeconds = 0

		return
	end

	local v4 = math.min(a1, 0.5)

	s1.emaFrameSeconds = s1.emaFrameSeconds and s1.emaFrameSeconds * 0.9 + v4 * 0.1 or v4

	fn32(v1)
	fn33(v1, v4)

	if a1 >= 0.25 and v1 - s1.lastStallLog >= 2 then
		s1.lastStallLog = v1

		s18("FRAME_STALL", ("frame interval %.1f ms; previous update %.1f ms; previous draw %.1f ms; previous present %.1f ms"):format(a1 * 1000, s1.lastUpdateSeconds * 1000, s1.lastDrawSeconds * 1000, s1.lastPresentSeconds * 1000), true)
	end

	if (s1.emaFrameSeconds or 0) >= 0.06666666666666667 then
		s1.slowSeconds = s1.slowSeconds + math.min(a1, 0.25)

		if s1.slowSeconds >= 1 and v1 - s1.lastLowFpsLog >= 15 then
			s1.lastLowFpsLog = v1

			s18("LOW_FPS", ("estimated FPS %.1f; update %.1f ms; draw %.1f ms; present %.1f ms"):format(1 / math.max(0.001, s1.emaFrameSeconds), s1.lastUpdateSeconds * 1000, s1.lastDrawSeconds * 1000, s1.lastPresentSeconds * 1000), true)
		end
	else
		s1.slowSeconds = math.max(0, s1.slowSeconds - a1 * 2)
	end
end

local function fn35(a1)
	local v1 = math.max(0, fn1() - a1)

	s1.lastUpdateSeconds = v1

	local v2 = fn1()

	if v1 >= 0.25 and v2 - s1.lastSlowUpdateLog >= 2 then
		s1.lastSlowUpdateLog = v2

		s18("SLOW_UPDATE", ("game update took %.1f ms"):format(v1 * 1000), true)
	end
end

local function fn36(a1)
	local v1 = math.max(0, fn1() - a1)

	s1.lastDrawSeconds = v1

	local v2 = fn1()

	if v1 >= 0.25 and v2 - s1.lastSlowDrawLog >= 2 then
		s1.lastSlowDrawLog = v2

		s18("SLOW_DRAW", ("render submission took %.1f ms"):format(v1 * 1000), true)
	end
end

local function fn37(a1)
	local v1 = math.max(0, fn1() - a1)

	s1.lastPresentSeconds = v1

	local v2 = fn1()

	if v1 >= 0.25 and v2 - s1.lastSlowPresentLog >= 2 then
		s1.lastSlowPresentLog = v2

		s18("SLOW_PRESENT", ("buffer presentation took %.1f ms"):format(v1 * 1000), true)
	end
end

function M.shutdown()
	if s19.pulse then
		s19.pulse.quit = 1
	end

	fn6(true)
end

function M.environmentReport()
	return s16.text
end

function M.environmentSamples()
	return s16.samples
end

function M.sampleEnvironment()
	s16.nextAt = nil

	fn21(fn1())

	return s16.text
end

function M.install()
	if s1.installed or not love then
		return
	end

	s1.installed = true

	fn21(fn1())

	local update = love.update

	if update then
		function love.update(a1)
			local v1 = fn1()

			fn34(a1)

			local v2 = update(a1)

			fn35(v1)

			return v2
		end
	end

	local draw = love.draw

	if draw then
		function love.draw()
			local v1 = fn1()

			fn25(stage.draw, v1)

			local v2 = draw()

			fn36(v1)

			return v2
		end
	end

	local present = love.graphics and love.graphics.present

	if present then
		function love.graphics.present(...)
			local v1 = fn1()

			fn25(stage.present, v1)

			local v2 = present(...)

			fn37(v1)
			fn25(stage.events, fn1())

			return v2
		end
	end

	pcall(function()
		if not fn27() then
			return
		end

		for i, item in ipairs({
			{
				love.graphics,
				"newImage"
			},
			{
				love.graphics,
				"newFont"
			},
			{
				love.graphics,
				"newImageFont"
			},
			{
				love.graphics,
				"newShader"
			},
			{
				love.graphics,
				"newCanvas"
			},
			{
				love.graphics,
				"newVideo"
			},
			{
				love.audio,
				"newSource"
			},
			{
				love.sound,
				"newSoundData"
			},
			{
				love.image,
				"newImageData"
			},
			{
				love.window,
				"setMode"
			},
			{
				love.window,
				"updateMode"
			},
			{
				love.window,
				"setFullscreen"
			}
		}) do
			fn29(item[1], item[2], item[2])
		end
	end)

	local quit = love.quit

	function love.quit(...)
		local v1 = quit and quit(...) or nil

		if v1 == true then
			return true
		end

		M.shutdown()

		return v1
	end
end

return M
