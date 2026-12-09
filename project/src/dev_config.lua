-- 本地开发与二次开发集中配置（零黑魔法拦截，按需切换开关即可）
local M = {}

-- 开发模式跳过发行期字节码 SHA-256 防篡改锁定，允许直接编辑任意 .lua 源码与资源
M.DISABLE_RELEASE_INTEGRITY = true

-- 隔离开发存档目录（%APPDATA%\LOVE\slotbound_recovered），不触碰正式版 / Documents / OneDrive 存档
M.ISOLATED_DEV_SAVE = true
M.DEV_SAVE_IDENTITY = "slotbound_recovered"

-- 本地离线开发模式：禁用 Steam / STOVE 平台初始化，保留完整模块源码与 API
M.OFFLINE_DEV_MODE = true

-- 可选二次开发调试 HUD（F1 开关状态栏 / F2 +1000金币 / F3 免费转动 / F4 召唤6职业测试单位 / F5 打印状态）
-- 默认 false 保持原版体验；改为 true 或启动时传入 `--dev` 参数即可启用
M.ENABLE_DEV_OVERLAY = false
for _, v in ipairs(arg or {}) do
	if v == "--dev" then
		M.ENABLE_DEV_OVERLAY = true
		break
	end
end

-- 兼容中文/非 ASCII 路径与融合 .exe 打包模式：
-- Windows 下 LuaJIT 的 io.open 与 ffi.load 使用窄字符 ANSI API，
-- 通过 Win32 SetCurrentDirectoryW 将工作目录切到工程根（或 fused exe 所在目录）并映射相对路径。
local _unicodePathsInitialized = false

function M.initWindowsUnicodePaths()
	if _unicodePathsInitialized then
		return true
	end

	if not love or not love.filesystem or not jit or jit.os ~= "Windows" then
		return false
	end

	local ok, ffi = pcall(require, "ffi")

	if not ok or not ffi then
		return false
	end

	pcall(ffi.cdef, [[
		int MultiByteToWideChar(unsigned int cp, unsigned long flags, const char *input,
			int inputLength, unsigned short *output, int outputLength);
		int SetCurrentDirectoryW(const unsigned short *path);
	]])

	local okKernel, kernel = pcall(ffi.load, "kernel32")

	if not okKernel or not kernel then
		return false
	end

	local function normalize(path)
		path = path:gsub("\\", "/")

		repeat
			local nextPath = path:gsub("/%./", "/")

			if nextPath == path then
				break
			end

			path = nextPath
		until false

		return path:gsub("/+$", "")
	end

	local isFused = love.filesystem.isFused and love.filesystem.isFused()
	local rawRoot = isFused and love.filesystem.getSourceBaseDirectory and love.filesystem.getSourceBaseDirectory() or love.filesystem.getSource()
	local root = normalize(rawRoot or ".")
	local needed = kernel.MultiByteToWideChar(65001, 0, root, #root, nil, 0)

	if needed <= 0 then
		return false
	end

	local wide = ffi.new("unsigned short[?]", needed + 1)

	if kernel.MultiByteToWideChar(65001, 0, root, #root, wide, needed) <= 0 then
		return false
	end

	wide[needed] = 0

	if kernel.SetCurrentDirectoryW(wide) == 0 then
		return false
	end

	local rootPrefix = (root .. "/"):lower()

	local function toLocalPath(path)
		if type(path) ~= "string" then
			return path
		end

		local normalized = normalize(path)

		if normalized:sub(1, #rootPrefix):lower() == rootPrefix then
			return normalized:sub(#rootPrefix + 1)
		end

		return path
	end

	local origOpen, origRemove, origRename = io.open, os.remove, os.rename

	io.open = function(path, ...)
		return origOpen(toLocalPath(path), ...)
	end

	os.remove = function(path, ...)
		return origRemove(toLocalPath(path), ...)
	end

	os.rename = function(from, to, ...)
		return origRename(toLocalPath(from), toLocalPath(to), ...)
	end

	_unicodePathsInitialized = true

	return true
end

return M
