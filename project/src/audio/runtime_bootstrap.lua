local M = {}
local s1 = "--slotbound-audio-runtime"
local s2 = 65001
local s3 = 1

local function fn1()
	for k, v in pairs(_G and _G.arg or {}) do
		if v == s1 then
			return true
		end
	end

	return false
end

local function fn2(a1)
	local v1 = io.open(a1, "rb")

	if not v1 then
		return false
	end

	v1:close()

	return true
end

function M.relaunchBundledWindowsRuntimeBeforeWindow()
	if (love and love.system and love.system.getOS and love.system.getOS() or jit and jit.os or nil) ~= "Windows" or fn1() then
		return false
	end

	if not love or not love.filesystem or not love.filesystem.getSource then
		return false
	end

	local v1 = love.filesystem.getSource()

	if not v1 or v1 == "" then
		return false
	end

	local v2 = v1 .. "/love/love.exe"

	if not fn2(v2) then
		return false
	end

	local okFfi, ffi = pcall(require, "ffi")

	if not okFfi or not ffi then
		return false
	end

	if not pcall(ffi.cdef, "    int32_t __stdcall MultiByteToWideChar(uint32_t codePage,\n      uint32_t flags, const char *input, int32_t inputLength,\n      uint16_t *output, int32_t outputLength);\n    void * __stdcall ShellExecuteW(void *window, const uint16_t *operation,\n      const uint16_t *file, const uint16_t *parameters,\n      const uint16_t *directory, int32_t showCommand);\n  ") then
		return false
	end

	local ok, res = pcall(ffi.load, "kernel32")
	local ok2, res2 = pcall(ffi.load, "shell32")

	if not ok or not res or not ok2 or not res2 then
		return false
	end

	local function fn3(a1)
		a1 = tostring(a1 or "")

		local v8 = res.MultiByteToWideChar(s2, 0, a1, #a1, nil, 0)

		if v8 <= 0 then
			return nil
		end

		local uint16T = ffi.new("uint16_t[?]", v8 + 1)

		if res.MultiByteToWideChar(s2, 0, a1, #a1, uint16T, v8) <= 0 then
			return nil
		end

		uint16T[v8] = 0

		return uint16T
	end

	local v3 = fn3("open")
	local v4 = fn3(v2)
	local v5 = fn3("\"" .. v1 .. "\" " .. s1)
	local v6 = fn3(v1)

	if not v3 or not v4 or not v5 or not v6 then
		return false
	end

	local v7 = res2.ShellExecuteW(nil, v3, v4, v5, v6, s3)

	return (tonumber(ffi.cast("intptr_t", v7)) or 0) > 32
end

return M
