local M = {
	failureCount = 0,
	reopenCount = 0,
	eventCount = 0,
	pending = false,
	supported = false,
	initialized = false,
	routingDisabled = false,
	throttled = false
}
local s1 = {
	poll = 1,
	budgetWindow = 60,
	budgetCount = 6,
	cooldown = 2,
	settle = 0.6
}
local s2 = 1
local s3 = 2
local s4 = "slotbound.audio_route.cmd"
local s5 = "slotbound.audio_route.evt"

local function fn1(a1, a2, a3, a4, a5, a6, a7)
	require("love.timer")
	require("love.thread")

	local ffi = require("ffi")
	local v1 = love.thread.getChannel("slotbound.audio_route.cmd")
	local v2 = love.thread.getChannel("slotbound.audio_route.evt")

	local function fn7(a8, a9)
		v2:push({
			kind = a8,
			detail = a9
		})
	end

	local v3 = false
	local v4
	local v5
	local v6
	local v7
	local v8
	local v9
	local v10

	local function fn8(a8)
		fn7("unsupported", a8)

		if v5 ~= nil then
			v5.vtbl.Release(v5)
		end

		if v3 then
			v4.CoUninitialize()
		end
	end

	local ok, res = pcall(function()
		ffi.cdef("      typedef struct {\n        uint32_t d1; uint16_t d2; uint16_t d3; uint8_t d4[8];\n      } SbAudioGuid;\n      typedef struct SbAudioDevice SbAudioDevice;\n      typedef struct SbAudioDeviceVtbl {\n        void *QueryInterface; void *AddRef;\n        uint32_t (__stdcall *Release)(SbAudioDevice *self);\n        void *Activate; void *OpenPropertyStore;\n        int32_t (__stdcall *GetId)(SbAudioDevice *self, uint16_t **id);\n        void *GetState;\n      } SbAudioDeviceVtbl;\n      struct SbAudioDevice { const SbAudioDeviceVtbl *vtbl; };\n      typedef struct SbAudioEnumerator SbAudioEnumerator;\n      typedef struct SbAudioEnumeratorVtbl {\n        void *QueryInterface; void *AddRef;\n        uint32_t (__stdcall *Release)(SbAudioEnumerator *self);\n        void *EnumAudioEndpoints;\n        int32_t (__stdcall *GetDefaultAudioEndpoint)(\n          SbAudioEnumerator *self, int32_t flow, int32_t role,\n          SbAudioDevice **device);\n        void *GetDevice; void *RegisterEndpointNotificationCallback;\n        void *UnregisterEndpointNotificationCallback;\n      } SbAudioEnumeratorVtbl;\n      struct SbAudioEnumerator { const SbAudioEnumeratorVtbl *vtbl; };\n      int32_t __stdcall CoInitializeEx(void *reserved, uint32_t flags);\n      void __stdcall CoUninitialize(void);\n      int32_t __stdcall CoCreateInstance(const SbAudioGuid *clsid,\n        void *outer, uint32_t context, const SbAudioGuid *iid, void **object);\n      void __stdcall CoTaskMemFree(void *memory);\n      char alcIsExtensionPresent(void *device, const char *name);\n      void *alcGetProcAddress(void *device, const char *name);\n      void alcGetIntegerv(void *device, int32_t param, int32_t size,\n        int32_t *values);\n      typedef char (*SbAlcReopenProc)(void *device, const char *name,\n        const int32_t *attributes);\n    ")

		v4 = ffi.load("ole32")
		v6 = ffi.load("OpenAL32")
		v8 = ffi.cast("void *", ffi.cast("uintptr_t", a1))

		if v6.alcIsExtensionPresent(v8, "ALC_SOFT_reopen_device") == 0 then
			error("reopen_extension_unavailable")
		end

		local v25 = v6.alcGetProcAddress(v8, "alcReopenDeviceSOFT")

		if v25 == nil then
			error("reopen_function_unavailable")
		end

		v7 = ffi.cast("SbAlcReopenProc", v25)

		if a7 then
			return
		end

		if v4.CoInitializeEx(nil, 0) < 0 then
			error("com_init_failed")
		end

		v3 = true

		local audioGuid = ffi.new("SbAudioGuid", {
			3168666517,
			58671,
			18044,
			{
				142,
				61,
				196,
				87,
				146,
				145,
				105,
				46
			}
		})
		local audioGuid2 = ffi.new("SbAudioGuid", {
			2841011410,
			38420,
			20277,
			{
				167,
				70,
				222,
				141,
				182,
				54,
				23,
				230
			}
		})
		local void = ffi.new("void *[1]")

		if v4.CoCreateInstance(audioGuid, nil, 23, audioGuid2, void) < 0 or void[0] == nil then
			error("com_enumerator_failed")
		end

		v5 = ffi.cast("SbAudioEnumerator *", void[0])
		v9 = ffi.new("SbAudioDevice *[1]")
		v10 = ffi.new("uint16_t *[1]")
	end)

	if not ok then
		return fn8((tostring(res):gsub("^.-:%d+:%s*", "")))
	end

	local function fn9()
		if a7 then
			local v25 = io.open(a7, "rb")

			if not v25 then
				return ""
			end

			local v26 = v25:read("*a")

			v25:close()

			return v26
		end

		v9[0] = nil

		if v5.vtbl.GetDefaultAudioEndpoint(v5, 0, 1, v9) < 0 or v9[0] == nil then
			return ""
		end

		local state = v9[0]
		local v27 = ""

		v10[0] = nil

		if state.vtbl.GetId(state, v10) >= 0 and v10[0] ~= nil then
			local count2 = 0

			while count2 < 256 and v10[0][count2] ~= 0 do
				count2 = count2 + 1
			end

			v27 = ffi.string(v10[0], count2 * 2)

			v4.CoTaskMemFree(v10[0])
		end

		state.vtbl.Release(state)

		return v27
	end

	local int32T = ffi.new("int32_t[1]")

	local function fn10()
		int32T[0] = 1

		v6.alcGetIntegerv(v8, 787, 1, int32T)

		return int32T[0] == 0
	end

	local v11 = fn9()

	fn7("ready")

	local v12, v13 = love.timer.getTime(), v11
	local v14 = true
	local list = {}
	local v15 = 0
	local v16 = 0
	local count = 0
	local v17
	local v18 = false
	local v19 = true

	while v19 do
		local v20 = v1:demand(a2)

		while v20 ~= nil do
			if v20 == "stop" then
				v19 = false
			elseif v20 == "gate:1" then
				v14 = true
			elseif v20 == "gate:0" then
				v14 = false
			elseif v20 == "force" then
				v11 = ""
			end

			v20 = v1:pop()
		end

		if not v19 then
			break
		end

		local v21, v22, v23 = pcall(function()
			return fn9(), fn10()
		end)

		if v21 then
			local now = love.timer.getTime()
			local v24 = v22 .. (v23 and "|lost" or "")

			if v24 ~= v13 then
				v13, v12 = v24, now
				v17, count = nil, 0

				if v22 ~= v11 or v23 then
					fn7("changed")
				end
			end

			if v22 ~= "" and (v22 ~= v11 or v23) and v14 and v17 ~= v13 and a3 <= now - v12 and v15 <= now and v16 <= now then
				local list2 = {}

				for i, item in ipairs(list) do
					if a6 > now - item then
						list2[#list2 + 1] = item
					end
				end

				list = list2

				if a5 <= #list then
					if not v18 then
						v18 = true

						fn7("throttled")
					end

					v15 = list[1] + a6
				else
					v18 = false

					local now2 = love.timer.getTime()
					local ok2, res2 = pcall(v7, v8, nil, nil)
					local now3 = love.timer.getTime()

					list[#list + 1] = now3
					v15 = now3 + a4

					if not ok2 or res2 == 0 then
						count = count + 1

						if not (count >= 3) then
							v16 = now3 + 2^(count - 1)

							fn7("failed", "reopen_failed")
						else
							v17, count = v13, 0

							fn7("failed", "reopen_gave_up")
						end
					else
						v11, count, v17 = v22, 0
						v13, v12 = v22, now3

						fn7("reopened", now3 - now2)
					end
				end
			end
		end
	end

	if v5 ~= nil then
		v5.vtbl.Release(v5)
	end

	if v3 then
		v4.CoUninitialize()
	end

	fn7("stopped")
end

local s6
local s7
local s8
local s9
local s10 = true
local total = 0
local s11 = false

local function fn2()
	return love and love.system and love.system.getOS and love.system.getOS() == "Windows"
end

local function fn3(a1)
	M.initialized = true
	M.supported = false
	M.lastError = a1

	return false
end

local function fn4(a1)
	if RuntimeDiagnostics and RuntimeDiagnostics.note then
		pcall(RuntimeDiagnostics.note, a1)
	end
end

local function fn5(unit)
	local kind = unit.kind

	if kind == "changed" then
		M.eventCount = M.eventCount + 1
		M.pending = true
	elseif kind == "reopened" then
		M.reopenCount = M.reopenCount + 1
		M.lastReopenSeconds = tonumber(unit.detail)
		M.pending = false
		M.throttled = false
		M.lastError = nil

		fn4(("audio output followed the Windows default (reopen %d, %.0f ms)"):format(M.reopenCount, (M.lastReopenSeconds or 0) * 1000))
	elseif kind == "failed" then
		M.failureCount = M.failureCount + 1
		M.lastError = unit.detail

		fn4("audio output reopen failed: " .. tostring(unit.detail))

		if unit.detail == "reopen_gave_up" then
			M.pending = false
		end
	elseif kind == "throttled" then
		M.throttled = true
		M.lastError = "reopen_throttled"

		fn4("audio output reopen throttled")
	elseif kind == "unsupported" then
		M.supported = false
		M.pending = false
		M.lastError = unit.detail
	end
end

local function fn6()
	if not s9 then
		return
	end

	local unit = s9:pop()

	while unit ~= nil do
		if type(unit) == "table" then
			fn5(unit)
		end

		unit = s9:pop()
	end

	if s7 and not s7:isRunning() then
		local v1 = s7:getError()

		if v1 and M.supported then
			M.lastError = "worker_error: " .. tostring(v1)
		end

		M.supported = false
	end
end

function M.initialize()
	if M.initialized then
		return M.supported
	end

	if not fn2() then
		M.initialized = true
		M.lastError = "not_windows"

		return false
	end

	if os.getenv("SLOTBOUND_AUDIO_FOLLOW") == "0" then
		M.routingDisabled = true

		return fn3("disabled_by_environment")
	end

	if not love.thread or not love.filesystem or not love.audio then
		return fn3("love_modules_unavailable")
	end

	local v1
	local okFfi, ffi = pcall(require, "ffi")

	s6 = ffi

	if not okFfi or not s6 then
		return fn3("ffi_unavailable")
	end

	if not pcall(s6.cdef, "    void *alcGetCurrentContext(void);\n    void *alcGetContextsDevice(void *context);\n    char alcIsExtensionPresent(void *device, const char *name);\n  ") then
		return fn3("ffi_cdef_failed")
	end

	local ok, res = pcall(s6.load, "OpenAL32")

	if not ok or not res then
		return fn3("openal_load_failed")
	end

	local v2 = res.alcGetCurrentContext()

	if v2 == nil then
		return fn3("no_audio_context")
	end

	local v3 = res.alcGetContextsDevice(v2)

	if v3 == nil then
		return fn3("no_audio_device")
	end

	if res.alcIsExtensionPresent(v3, "ALC_SOFT_reopen_device") == 0 then
		return fn3("reopen_extension_unavailable")
	end

	local ok2, res2 = pcall(function()
		local v4 = love.filesystem.newFileData(string.dump(fn1), "audio_route_worker.lua")

		return love.thread.newThread(v4)
	end)

	if not ok2 or not res2 then
		return fn3("worker_create_failed")
	end

	s8 = love.thread.getChannel(s4)
	s9 = love.thread.getChannel(s5)

	s8:clear()
	s9:clear()

	if not pcall(res2.start, res2, tonumber(s6.cast("uintptr_t", v3)), s1.poll, s1.settle, s1.cooldown, s1.budgetCount, s1.budgetWindow, s1.idFile) then
		return fn3("worker_start_failed")
	end

	s7 = res2
	M.initialized = true
	M.supported = true
	M.lastError = nil

	return true
end

function M.update(a1, dt)
	if s11 or not M.initialized or not s7 then
		return false
	end

	local v1 = dt ~= false

	if v1 ~= s10 then
		s10 = v1

		s8:push(v1 and "gate:1" or "gate:0")
	end

	total = total + (tonumber(a1) or 0)

	if total < s2 then
		return false
	end

	total = 0

	fn6()

	return false
end

function M.onFocusGained()
	return false
end

function M.shutdown()
	if s11 then
		return true
	end

	s11 = true

	if s7 then
		s8:push("stop")

		local now = love.timer.getTime() + s3

		while s7:isRunning() and now > love.timer.getTime() do
			love.timer.sleep(0.01)
		end

		if s7:isRunning() then
			M.lastError = "worker_stop_timeout"
		else
			fn6()
		end
	end

	M.supported = false

	return true
end

function M.signalForRegression()
	if not M.supported or not s8 then
		return false
	end

	s8:push("force")

	return true
end

function M.getStatus()
	if not s11 then
		fn6()
	end

	return {
		initialized = M.initialized,
		supported = M.supported,
		pending = M.pending,
		eventCount = M.eventCount,
		reopenCount = M.reopenCount,
		failureCount = M.failureCount,
		lastReopenSeconds = M.lastReopenSeconds,
		throttled = M.throttled,
		routingDisabled = M.routingDisabled,
		lastError = M.lastError
	}
end

M._worker = fn1

function M._configureForTest(a1)
	for k, v in pairs(a1) do
		s1[k] = v
	end
end

return M
