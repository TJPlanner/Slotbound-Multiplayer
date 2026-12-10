local devConfig = require("src.dev_config")
local webMenu = require("src.web_menu_build")

devConfig.initWindowsUnicodePaths()

local okFfi, ffi = pcall(require, "ffi")

if okFfi and ffi then
	if pcall(function()
		ffi.cdef(" int SetProcessDpiAwarenessContext(void* value); ")
	end) then
		local ok, res = pcall(ffi.load, "user32")

		if ok and res then
			pcall(function()
				return res.SetProcessDpiAwarenessContext(ffi.cast("void*", -4))
			end)
		end
	end

	if pcall(function()
		ffi.cdef(" int SetProcessDPIAware(void); ")
	end) then
		local ok2, res2 = pcall(ffi.load, "user32")

		if ok2 and res2 then
			pcall(function()
				return res2.SetProcessDPIAware()
			end)
		end
	end
end

-- Windows 强制启用 OpenGL ES / ANGLE D3D11 渲染后端并关闭 DWM VSync
if jit and jit.os == "Windows" then
	local okFfi2, ffi2 = pcall(require, "ffi")

	if not okFfi2 or not ffi2 then
		error("SlotBound requires LuaJIT FFI to select its Windows D3D11 renderer")
	end

	pcall(ffi2.cdef, "      int SDL_setenv(const char *name, const char *value, int overwrite);\n    ")

	local ok3, res3 = pcall(ffi2.load, "SDL2")

	if not ok3 or not res3 then
		error("SlotBound could not load SDL2 for its Windows renderer setup")
	end

	local function setSdlEnv(name, value)
		local ok4, res4 = pcall(res3.SDL_setenv, name, value, 1)

		if not ok4 or res4 ~= 0 then
			error(("SlotBound could not set Windows renderer value %s"):format(name))
		end
	end

	setSdlEnv("LOVE_GRAPHICS_USE_OPENGLES", "1")
	setSdlEnv("SDL_OPENGL_ES_DRIVER", "1")
	setSdlEnv("LOVE_GRAPHICS_VSYNC_DWM", "0")
end

local IS_REVIEW_BUILD = false

SlotboundReviewBuild = IS_REVIEW_BUILD

-- 决定存档目录名：开发隔离模式使用 slotbound_recovered，避免污染玩家正式存档
local function resolveSaveIdentity()
	if devConfig.ISOLATED_DEV_SAVE then
		return devConfig.DEV_SAVE_IDENTITY
	end

	local fs = love and love.filesystem
	local ok4, res4 = pcall(function()
		return fs.getInfo("release.flag", "file") ~= nil and fs.read("release.flag"):lower():match("^%s*(.-)%s*$") == "full"
	end)

	if ok4 and res4 and IS_REVIEW_BUILD then
		return "slotbound_review"
	end

	return ok4 and res4 and "slotbound_full" or "slotbound"
end

local loveFs = love and love.filesystem

if not webMenu.enabled and loveFs and loveFs.setIdentity then
	pcall(loveFs.setIdentity, "slotbound", true)

	local saveIdentity = resolveSaveIdentity()

	if saveIdentity ~= "slotbound" then
		pcall(loveFs.setIdentity, saveIdentity, true)
	end
end

RuntimeDiagnostics = RuntimeDiagnostics or require("src.runtime_diagnostics")

RuntimeDiagnostics.installEarlyErrorHandler()

if require("src.audio.runtime_bootstrap").relaunchBundledWindowsRuntimeBeforeWindow() then
	os.exit(0)
end

local PlatformWindow = require("src.platform_window")

-- LÖVE 启动配置：读取用户显示模式、无边框桌面尺寸、窗口缩放与存档标识
function love.conf(t)
	t.gammacorrect = false

	if webMenu.enabled then
		t.identity = "slotbound_web_menu"
		t.window.title = "Slotbound"
		t.window.width = 1280
		t.window.height = 720
		t.modules.thread = false
		return
	end

	local _reserved
	local vsyncEnabled
	local windowScale
	local okSave, Save = pcall(require, "src.save")
	local savedData = okSave and Save and Save.load and Save.load() or nil
	local displayMode = savedData and savedData.settings and savedData.settings.displayMode or nil

	if savedData and savedData.settings then
		vsyncEnabled = savedData.settings.vsyncEnabled
		windowScale = savedData.settings.windowScale
	end

	if displayMode ~= "windowed" and displayMode ~= "fullscreen" and displayMode ~= "borderless" then
		displayMode = "borderless"
	end

	local isBorderless = PlatformWindow.isBorderlessWindowMode(displayMode)
	local deskX
	local deskY
	local deskW
	local deskH

	if isBorderless and PlatformWindow.getPrimaryDesktopArea then
		deskX, deskY, deskW, deskH = PlatformWindow.getPrimaryDesktopArea()

		if deskW and deskH and PlatformWindow.getBorderlessWindowBounds then
			deskX, deskY, deskW, deskH = PlatformWindow.getBorderlessWindowBounds(deskX, deskY, deskW, deskH)
		end
	end

	t.window.title = "Slotbound"
	t.window.icon = "icon.png"

	local winW, winH = PlatformWindow.windowSizeForScale(PlatformWindow.clampWindowScale(windowScale, PlatformWindow.windowUsableArea()))

	t.window.width = isBorderless and (deskW or 0) or winW
	t.window.height = isBorderless and (deskH or 0) or winH
	t.window.highdpi = true
	t.window.usedpiscale = false
	t.window.msaa = 0
	t.window.stencil = false
	t.window.vsync = PlatformWindow.vsyncForMode(displayMode, vsyncEnabled)
	t.window.resizable = false
	t.window.fullscreen = PlatformWindow.isFullscreenMode(displayMode)
	t.window.fullscreentype = PlatformWindow.fullscreenTypeForMode(displayMode)
	t.window.borderless = isBorderless
	t.window.centered = not isBorderless

	if isBorderless then
		t.window.x = deskX or 0
		t.window.y = deskY or 0
	end

	t.window.visible = true
	t.identity = resolveSaveIdentity()
	t.appendidentity = true
end
