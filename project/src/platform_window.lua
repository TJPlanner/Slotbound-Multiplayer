local M = {}

local function fn1()
	return jit and jit.os == "OSX" or love and love.system and love.system.getOS and love.system.getOS() == "OS X" or false
end

function M.isFullscreenMode(a1)
	return a1 == "fullscreen" or a1 == "borderless" and fn1()
end

function M.isBorderlessWindowMode(a1)
	return a1 == "borderless" and not fn1()
end

function M.fullscreenTypeForMode(a1)
	return "desktop"
end

function M.isWindowsPlatform()
	return jit and jit.os == "Windows" or love and love.system and love.system.getOS and love.system.getOS() == "Windows"
end

function M.vsyncForMode(a1, a2)
	if a2 == false then
		return 0
	end

	return 1
end

function M.getPrimaryDesktopArea()
	local okFfi, ffi = pcall(require, "ffi")

	if not okFfi or not ffi then
		return nil
	end

	if not pcall(ffi.cdef, "    int GetSystemMetrics(int nIndex);\n  ") then
		return nil
	end

	local ok, res = pcall(ffi.load, "user32")

	if not ok or not res then
		return nil
	end

	local v1 = tonumber(res.GetSystemMetrics(0))
	local v2 = tonumber(res.GetSystemMetrics(1))

	if v1 and v2 and v1 > 0 and v2 > 0 then
		return 0, 0, v1, v2
	end

	return nil
end

function M.getBorderlessWindowBounds(a1, a2, a3, a4)
	a1 = tonumber(a1) or 0
	a2 = tonumber(a2) or 0
	a3 = tonumber(a3)
	a4 = tonumber(a4)

	if not a3 or not a4 or a3 <= 0 or a4 <= 0 then
		return a1, a2, a3, a4
	end

	return a1, a2, a3, a4
end

M.WINDOW_BASE_W, M.WINDOW_BASE_H = 640, 360
M.WINDOW_SCALE_DEFAULT = 2
M.WINDOW_SCALE_MAX = 12

function M.windowSizeForScale(a1)
	a1 = math.floor(tonumber(a1) or M.WINDOW_SCALE_DEFAULT)

	return M.WINDOW_BASE_W * a1, M.WINDOW_BASE_H * a1
end

local s1

local function fn2()
	if s1 == false then
		return nil
	end

	if not s1 then
		s1 = false

		local okFfi, ffi = pcall(require, "ffi")

		if not okFfi or not ffi then
			return nil
		end

		if not pcall(ffi.typeof, "SbWindowRect") and not pcall(ffi.cdef, "typedef struct SbWindowRect { int32_t left, top, right, bottom; } SbWindowRect;") then
			return nil
		end

		if not pcall(ffi.cdef, "      int32_t SystemParametersInfoW(uint32_t action, uint32_t param, void *value, uint32_t flags);\n      int32_t AdjustWindowRectEx(SbWindowRect *rect, uint32_t style, int32_t menu, uint32_t exStyle);\n      int32_t AdjustWindowRectExForDpi(SbWindowRect *rect, uint32_t style, int32_t menu,\n        uint32_t exStyle, uint32_t dpi);\n      uint32_t GetDpiForSystem(void);\n    ") then
			return nil
		end

		local ok, res = pcall(ffi.load, "user32")

		if not ok or not res then
			return nil
		end

		s1 = {
			ffi = ffi,
			user32 = res
		}
	end

	local ffi2 = s1.ffi
	local user32 = s1.user32
	local v1 = 48
	local v2 = 13238272
	local windowRect = ffi2.new("SbWindowRect")

	if user32.SystemParametersInfoW(v1, 0, windowRect, 0) == 0 then
		return nil
	end

	local windowRect2 = ffi2.new("SbWindowRect")
	local ok2, res2 = pcall(function()
		return user32.AdjustWindowRectExForDpi(windowRect2, v2, 0, 0, user32.GetDpiForSystem())
	end)

	if not ok2 or res2 == 0 then
		windowRect2.left, windowRect2.top, windowRect2.right, windowRect2.bottom = 0, 0, 0, 0

		if user32.AdjustWindowRectEx(windowRect2, v2, 0, 0) == 0 then
			return nil
		end
	end

	local v3 = windowRect.right - windowRect.left
	local v4 = windowRect.bottom - windowRect.top - (windowRect2.bottom - windowRect2.top)

	if v3 > 0 and v4 > 0 then
		return v3, v4
	end

	return nil
end

local s2 = {}

function M.windowUsableArea()
	local now = love and love.timer and love.timer.getTime and love.timer.getTime() or nil

	if now and s2.at and now - s2.at < 2 then
		return s2.w, s2.h
	end

	local v1
	local v2

	if M.isWindowsPlatform() then
		local v3, v4, v5 = pcall(fn2)

		if v3 then
			v1, v2 = v4, v5
		end
	elseif love and love.window and love.window.getDesktopDimensions then
		local v6, v7, v8 = pcall(love.window.getDesktopDimensions, 1)

		if v6 and v7 and v8 and v7 > 0 and v8 > 0 then
			v1, v2 = v7, v8 - math.max(96, math.floor(v8 * 0.08))
		end
	end

	if now then
		s2.at, s2.w, s2.h = now, v1, v2
	end

	return v1, v2
end

local function fn3(a1, a2, a3)
	return a2 >= M.WINDOW_BASE_W * a1 and a3 >= M.WINDOW_BASE_H * a1
end

function M.clampWindowScale(a1, a2, a3)
	a1 = tonumber(a1)

	if not a1 or a1 ~= a1 then
		a1 = M.WINDOW_SCALE_DEFAULT
	end

	a1 = math.max(M.WINDOW_SCALE_DEFAULT, math.min(M.WINDOW_SCALE_MAX, math.floor(a1)))
	a2, a3 = tonumber(a2), tonumber(a3)

	if a2 and a3 then
		while a1 > M.WINDOW_SCALE_DEFAULT and not fn3(a1, a2, a3) do
			a1 = a1 - 1
		end
	end

	return a1
end

function M.windowScales(a1, a2)
	local v1 = {
		M.WINDOW_SCALE_DEFAULT
	}

	a1, a2 = tonumber(a1), tonumber(a2)

	if a1 and a2 then
		for i = M.WINDOW_SCALE_DEFAULT + 1, M.WINDOW_SCALE_MAX do
			if not fn3(i, a1, a2) then
				break
			end

			v1[#v1 + 1] = i
		end
	end

	return v1
end

local s3
local s4 = false

local function fn4()
	if s4 then
		return s3
	end

	s4 = true

	local okFfi, ffi = pcall(require, "ffi")

	if not okFfi or not ffi then
		return nil
	end

	if not pcall(ffi.cdef, "    void * __stdcall OpenInputDesktop(uint32_t flags, int32_t inherit,\n      uint32_t desiredAccess);\n    int32_t __stdcall GetUserObjectInformationW(void *object, int32_t index,\n      void *info, uint32_t infoLength, uint32_t *needed);\n    int32_t __stdcall CloseDesktop(void *desktop);\n  ") then
		return nil
	end

	local ok, res = pcall(ffi.load, "user32")

	if not ok or not res then
		return nil
	end

	s3 = {
		ffi = ffi,
		user32 = res
	}

	return s3
end

function M.isInteractiveDesktopAvailable(a1)
	if a1 ~= "Windows" then
		return nil
	end

	local v1 = fn4()

	if not v1 then
		return nil
	end

	local ffi = v1.ffi
	local user32 = v1.user32
	local v2 = 1
	local v3 = 2
	local v4 = user32.OpenInputDesktop(0, 0, v2)

	if v4 == nil or v4 == ffi.NULL then
		return false
	end

	local uint32T = ffi.new("uint32_t[1]")

	user32.GetUserObjectInformationW(v4, v3, nil, 0, uint32T)

	local v5 = tonumber(uint32T[0]) or 0
	local v6

	if v5 >= 2 and v5 <= 1024 then
		local uint16T = ffi.new("uint16_t[?]", math.floor(v5 / 2) + 1)

		if user32.GetUserObjectInformationW(v4, v3, uint16T, v5, uint32T) ~= 0 then
			local list = {}

			for i = 0, math.floor(v5 / 2) do
				local v7 = tonumber(uint16T[i]) or 0

				if v7 == 0 then
					break
				end

				if v7 < 128 then
					list[#list + 1] = string.char(v7)
				end
			end

			v6 = table.concat(list)
		end
	end

	user32.CloseDesktop(v4)

	if not v6 or v6 == "" then
		return nil
	end

	return v6:lower() == "default"
end

return M
