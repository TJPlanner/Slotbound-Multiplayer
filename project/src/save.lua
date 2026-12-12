local SafeLuaTable = require("src.data.safe_lua_table")
local webMenu = require("src.web_menu_build")
local M = {}
local s1 = "save.dat"
local s2 = "save.bak"
local s3 = "save.tmp"
local s4 = "save_fallback.dat"
local s5 = "save_fallback.bak"
local s6 = "save_fallback.tmp"
local s7 = 50331648
local s8 = "legacy_appdata_migrated_v1"
local s9
local s10

function M.isFullEdition()
	if s10 == nil then
		local v1 = love and love.filesystem
		local v2 = false

		if v1 and v1.getInfo and v1.read and v1.getInfo("release.flag", "file") then
			local ok, res = pcall(v1.read, "release.flag")

			v2 = ok and type(res) == "string" and res:lower():match("^%s*(.-)%s*$") == "full"
		end

		s10 = v2
	end

	return s10
end

function M.isReviewBuild()
	return M.isFullEdition() and rawget(_G, "SlotboundReviewBuild") == true
end

function M.identity()
	local devConfig = require("src.dev_config")

	if devConfig.ISOLATED_DEV_SAVE then
		return devConfig.DEV_SAVE_IDENTITY
	end

	if M.isReviewBuild() then
		return "slotbound_review"
	end

	return M.isFullEdition() and "slotbound_full" or "slotbound"
end

local function fn1()
	if M.isReviewBuild() then
		return "SlotBound Review"
	end

	return M.isFullEdition() and "SlotBound Full" or "SlotBound"
end

M.REVIEW_STAGES, M.REVIEW_DIFFICULTIES, M.REVIEW_ORIGINITE = 6, 3, 99999

function M.reviewPrepare(self)
	if not M.isReviewBuild() then
		return self
	end

	self = type(self) == "table" and self or {}
	self.unlockedStages = type(self.unlockedStages) == "table" and self.unlockedStages or {}
	self.clearedDifficulties = type(self.clearedDifficulties) == "table" and self.clearedDifficulties or {}
	self.unlockedDifficulties = type(self.unlockedDifficulties) == "table" and self.unlockedDifficulties or {}

	for i = 1, M.REVIEW_STAGES do
		self.unlockedStages[i] = true

		local valType = type(self.clearedDifficulties[i]) == "table" and self.clearedDifficulties[i] or {}
		local valType2 = type(self.unlockedDifficulties[i]) == "table" and self.unlockedDifficulties[i] or {}

		for j = 1, M.REVIEW_DIFFICULTIES do
			valType[j] = true
			valType2[j] = true
		end

		self.clearedDifficulties[i], self.unlockedDifficulties[i] = valType, valType2
	end

	self.newStages = {}
	self.originite = math.max(tonumber(self.originite) or 0, M.REVIEW_ORIGINITE)

	return self
end

local function fn2()
	if love and love.timer and love.timer.getTime then
		local ok, res = pcall(love.timer.getTime)

		if ok and tonumber(res) then
			return tonumber(res)
		end
	end

	return os.clock()
end

local function fn3(a1, a2, a3)
	local gRuntimeDiagnostics = rawget(_G, "RuntimeDiagnostics")

	if not gRuntimeDiagnostics or not gRuntimeDiagnostics.recordOperation then
		return
	end

	pcall(gRuntimeDiagnostics.recordOperation, a1, fn2() - a2, a3)
end

local function fn4()
	return jit and jit.os == "Windows" or love.system and love.system.getOS and love.system.getOS() == "Windows"
end

local function fn5()
	return jit and jit.os == "OSX" or love.system and love.system.getOS and love.system.getOS() == "OS X"
end

local function fn6(saveDir, a1)
	if not saveDir or saveDir == "" then
		return a1
	end

	if not a1 or a1 == "" then
		return saveDir
	end

	if saveDir:sub(-1) == "\\" then
		return saveDir .. a1
	end

	return saveDir .. "\\" .. a1
end

local function fn7(saveDir, a1)
	if not saveDir or saveDir == "" then
		return a1
	end

	if not a1 or a1 == "" then
		return saveDir
	end

	if saveDir:sub(-1) == "/" then
		return saveDir .. a1
	end

	return saveDir .. "/" .. a1
end

local function fn8(ffi, a1)
	a1 = tostring(a1 or "")

	local list = {}
	local v1 = 1
	local count = #a1

	while v1 <= count do
		local v2 = a1:byte(v1)
		local v3

		if v2 < 128 then
			v3 = v2
			v1 = v1 + 1
		elseif v2 < 224 then
			local v4 = a1:byte(v1 + 1)

			if not v4 then
				break
			end

			v3 = v2 % 32 * 64 + v4 % 64
			v1 = v1 + 2
		elseif v2 < 240 then
			local v5 = a1:byte(v1 + 1)
			local v6 = a1:byte(v1 + 2)

			if not v5 or not v6 then
				break
			end

			v3 = v2 % 16 * 4096 + v5 % 64 * 64 + v6 % 64
			v1 = v1 + 3
		else
			local v7 = a1:byte(v1 + 1)
			local v8 = a1:byte(v1 + 2)
			local v9 = a1:byte(v1 + 3)

			if not v7 or not v8 or not v9 then
				break
			end

			v3 = v2 % 8 * 262144 + v7 % 64 * 4096 + v8 % 64 * 64 + v9 % 64
			v1 = v1 + 4
		end

		if not (v3 <= 65535) then
			v3 = v3 - 65536

			local v10 = 55296 + math.floor(v3 / 1024)
			local v11 = 56320 + v3 % 1024

			list[#list + 1] = v10
			list[#list + 1] = v11
		else
			list[#list + 1] = v3
		end
	end

	local wchar = ffi.new("WCHAR[?]", #list + 1)

	for i = 1, #list do
		wchar[i - 1] = list[i]
	end

	wchar[#list] = 0

	return wchar
end

local function fn9()
	if require("src.dev_config").ISOLATED_DEV_SAVE then
		M._documentsDir = false

		return false
	end

	if M._documentsDir ~= nil then
		return M._documentsDir
	end

	local v1

	if fn4() then
		local okFfi, ffi = pcall(require, "ffi")

		if okFfi and ffi then
			pcall(function()
				ffi.cdef("                    typedef unsigned long DWORD;\n                    typedef unsigned short WCHAR;\n                    typedef const WCHAR* LPCWSTR;\n                    typedef void* HANDLE;\n                    typedef void* HWND;\n                    typedef struct _GUID {\n                        unsigned long  Data1;\n                        unsigned short Data2;\n                        unsigned short Data3;\n                        unsigned char  Data4[8];\n                    } GUID;\n                    long SHGetKnownFolderPath(const GUID* rfid, DWORD dwFlags, HANDLE hToken, WCHAR** ppszPath);\n                    void CoTaskMemFree(void* pv);\n                    int SHCreateDirectoryExW(HWND hwnd, LPCWSTR pszPath, void* psa);\n\n                    typedef struct _iobuf FILE;\n                    FILE* _wfopen(LPCWSTR filename, LPCWSTR mode);\n                    size_t fwrite(const void* ptr, size_t size, size_t nmemb, FILE* stream);\n                    size_t fread(void* ptr, size_t size, size_t nmemb, FILE* stream);\n                    int fseek(FILE* stream, long offset, int origin);\n                    long ftell(FILE* stream);\n                    int fclose(FILE* stream);\n                ")
			end)

			local v2 = ffi.load("shell32")
			local v3 = ffi.load("ole32")
			local v4 = ffi.load("msvcrt")
			local guid = ffi.new("GUID", {
				Data3 = 18095,
				Data2 = 9103,
				Data1 = 4258503376,
				Data4 = {
					173,
					180,
					108,
					133,
					72,
					3,
					105,
					199
				}
			})

			local function fn28(a1)
				if a1 <= 127 then
					return string.char(a1)
				elseif a1 <= 2047 then
					return string.char(192 + math.floor(a1 / 64), 128 + a1 % 64)
				elseif a1 <= 65535 then
					return string.char(224 + math.floor(a1 / 4096), 128 + math.floor(a1 / 64) % 64, 128 + a1 % 64)
				else
					return string.char(240 + math.floor(a1 / 262144), 128 + math.floor(a1 / 4096) % 64, 128 + math.floor(a1 / 64) % 64, 128 + a1 % 64)
				end
			end

			local function fn29(a1)
				if a1 == nil then
					return nil
				end

				local list = {}
				local count = 0

				while a1[count] ~= 0 do
					local v5 = tonumber(a1[count])
					local v6 = v5

					if v5 >= 55296 and v5 <= 56319 then
						local v7 = tonumber(a1[count + 1])

						if v7 and v7 >= 56320 and v7 <= 57343 then
							local v8 = v5 - 55296
							local v9 = v7 - 56320

							v6 = 65536 + v8 * 1024 + v9
							count = count + 1
						end
					end

					list[#list + 1] = fn28(v6)
					count = count + 1
				end

				return table.concat(list)
			end

			local function fn30(a1)
				if not a1 or a1 == "" then
					return false
				end

				local v5 = fn8(ffi, a1)
				local v6 = v2.SHCreateDirectoryExW(nil, v5, nil)

				return v6 == 0 or v6 == 183
			end

			local function fn31(a1)
				local v5 = fn8(ffi, a1)
				local v6 = fn8(ffi, "rb")
				local v7 = v4._wfopen(v5, v6)

				if v7 == nil then
					return nil
				end

				v4.fseek(v7, 0, 2)

				local v8 = tonumber(v4.ftell(v7)) or 0

				v4.fseek(v7, 0, 0)

				if v8 < 0 or v8 > s7 then
					v4.fclose(v7)

					return nil
				end

				if v8 == 0 then
					v4.fclose(v7)

					return ""
				end

				local uint8T = ffi.new("uint8_t[?]", v8)
				local v9 = tonumber(v4.fread(uint8T, 1, v8, v7)) or 0

				v4.fclose(v7)

				if v9 <= 0 then
					return nil
				end

				return ffi.string(uint8T, v9)
			end

			local function fn32(a1, a2)
				local v5 = fn8(ffi, a1)
				local v6 = fn8(ffi, "wb")
				local v7 = v4._wfopen(v5, v6)

				if v7 == nil then
					return false
				end

				a2 = tostring(a2 or "")

				local count = #a2

				if count > 0 then
					local v8 = tonumber(v4.fwrite(a2, 1, count, v7)) or 0
					local v9 = v4.fclose(v7)

					return v8 == count and v9 == 0
				end

				return v4.fclose(v7) == 0
			end

			local wchar = ffi.new("WCHAR*[1]")

			if v2.SHGetKnownFolderPath(guid, 0, nil, wchar) == 0 and wchar[0] ~= nil then
				v1 = fn29(wchar[0])

				v3.CoTaskMemFree(wchar[0])

				if v1 and v1 ~= "" then
					function M._ensureDir(saveDir)
						return fn30(saveDir)
					end

					function M._readFile(a1)
						return fn31(a1)
					end

					function M._writeFile(a1, a2)
						return fn32(a1, a2)
					end
				end
			end
		end
	end

	M._documentsDir = v1

	return v1
end

local function fn10(a1, a2, a3)
	if not a2 or a2 == "" then
		return
	end

	if a3[a2] then
		return
	end

	a3[a2] = true

	table.insert(a1, a2)
end

local function fn11(a1)
	if not a1 or a1 == "" then
		return false
	end

	local v1 = a1:gsub("'", "'\\''")
	local v2 = os.execute("mkdir -p '" .. v1 .. "'")

	return v2 == 0 or v2 == true
end

local function fn12()
	local v1 = {}
	local v2 = {}

	if not fn4() then
		if fn5() and M.isFullEdition() then
			return v1
		end

		local saveDir = os.getenv("HOME") or ""

		if saveDir ~= "" then
			local v3 = fn7(saveDir, "Documents")

			fn10(v1, v3, v2)
		end

		if not M._ensureDir then
			M._ensureDir = fn11
		end

		return v1
	end

	local v4 = fn9()

	if v4 and v4 ~= "" then
		fn10(v1, v4, v2)
	end

	local v5 = {}
	local v6 = {}

	fn10(v5, os.getenv("OneDrive"), v6)
	fn10(v5, os.getenv("OneDriveConsumer"), v6)
	fn10(v5, os.getenv("OneDriveCommercial"), v6)
	fn10(v5, os.getenv("USERPROFILE"), v6)

	for i, item in ipairs(v5) do
		fn10(v1, item .. "\\Documents", v2)
		fn10(v1, item .. "\\문서", v2)
	end

	return v1
end

local function fn13(a1)
	if M._readFile then
		return M._readFile(a1)
	end

	local v1 = io.open(a1, "rb")

	if not v1 then
		return nil
	end

	local v2 = v1:read(s7 + 1)

	v1:close()

	if v2 and #v2 > s7 then
		return nil
	end

	return v2
end

local function fn14(a1, a2)
	if M._writeFile then
		return M._writeFile(a1, a2)
	end

	local v1 = io.open(a1, "wb")

	if not v1 then
		return false
	end

	local v2 = pcall(function()
		assert(v1:write(a2))
		assert(v1:flush())
	end)
	local v3 = pcall(function()
		assert(v1:close())
	end)

	return v2 and v3
end

local function fn15(saveDir, a1)
	if fn4() then
		return fn6(saveDir, a1)
	else
		return fn7(saveDir, a1)
	end
end

local function fn16(a1)
	if type(a1) ~= "table" then
		return false
	end

	for i, item in ipairs({
		"upgrades",
		"unlockedStages",
		"unlockedDifficulties",
		"clearedDifficulties",
		"newStages",
		"originiteFirstReachedGates",
		"runSaves",
		"settings"
	}) do
		if a1[item] ~= nil and type(a1[item]) ~= "table" then
			return false
		end
	end

	if a1.originite ~= nil and (type(a1.originite) ~= "number" or a1.originite < 0) then
		return false
	end

	local settings = a1.settings

	if settings then
		for j, item2 in ipairs({
			"masterVolume",
			"sfxVolume",
			"battleSfxVolume",
			"bgmVolume"
		}) do
			local setting = settings[item2]

			if setting ~= nil and (type(setting) ~= "number" or setting < 0 or setting > 1) then
				return false
			end
		end

		for k, item3 in ipairs({
			"displayMode",
			"language"
		}) do
			if settings[item3] ~= nil and type(settings[item3]) ~= "string" then
				return false
			end
		end

		for i2, item4 in ipairs({
			"tutorialEnabled",
			"vsyncEnabled",
			"screenShake"
		}) do
			if settings[item4] ~= nil and type(settings[item4]) ~= "boolean" then
				return false
			end
		end

		if settings.windowScale ~= nil and type(settings.windowScale) ~= "number" then
			settings.windowScale = nil
		end

		if settings.fpsCap ~= nil and type(settings.fpsCap) ~= "number" then
			settings.fpsCap = nil
		end

		if settings.cpuStability ~= nil and type(settings.cpuStability) ~= "boolean" then
			settings.cpuStability = nil
		end

		if settings.controls ~= nil and type(settings.controls) ~= "table" then
			settings.controls = nil
		end
	end

	for i3, item5 in ipairs({
		"unlockedDifficulties",
		"clearedDifficulties"
	}) do
		for k2, v in pairs(a1[item5] or {}) do
			if type(v) ~= "table" then
				return false
			end
		end
	end

	return true
end

local function fn17(a1)
	if type(a1) ~= "string" or a1 == "" then
		return nil
	end

	local v1 = SafeLuaTable.decode(a1)

	if not fn16(v1) then
		return nil
	end

	return v1
end

local function fn18(a1)
	if type(a1) ~= "table" then
		return 0
	end

	local count = 0

	for k, v in pairs(a1) do
		if v == true then
			count = count + 1
		elseif type(v) == "table" then
			count = count + fn18(v)
		end
	end

	return count
end

local function fn19(a1)
	if type(a1) ~= "table" then
		return -1
	end

	return math.max(0, tonumber(a1.originite or 0) or 0) + fn18(a1.upgrades) * 10000 + fn18(a1.clearedDifficulties) * 5000 + fn18(a1.unlockedStages) * 1000 + fn18(a1.unlockedDifficulties) * 500
end

local function fn20()
	if require("src.dev_config").ISOLATED_DEV_SAVE then
		return nil
	end

	if not fn4() or M.isFullEdition() then
		return nil
	end

	local saveDir = os.getenv("APPDATA")

	if not saveDir or saveDir == "" then
		return nil
	end

	local saveDir2 = fn6(saveDir, "slotbound")
	local v1
	local v2 = -1

	for i, item in ipairs({
		s4,
		s5
	}) do
		local v3 = fn17(fn13(fn6(saveDir2, item)))
		local v4 = fn19(v3)

		if v2 < v4 then
			v1, v2 = v3, v4
		end
	end

	return v1
end

local function fn21(a1, a2)
	if not fn14(a1, a2) then
		return false
	end

	return fn13(a1) == a2
end

local s11

local function fn22(a1, a2, a3)
	if M._replaceFile then
		return M._replaceFile(a1, a2, a3)
	end

	if not fn4() then
		return os.rename(a1, a2) ~= nil
	end

	if s11 == nil then
		local ok, res = pcall(function()
			local ffi = require("ffi")

			pcall(ffi.cdef, "typedef unsigned short WCHAR;")
			pcall(ffi.cdef, "int MoveFileExW(const unsigned short* from, const unsigned short* to, unsigned long flags);")
			pcall(ffi.cdef, "int ReplaceFileW(const unsigned short* current, const unsigned short* replacement,\n                const unsigned short* backup, unsigned long flags, void* exclude, void* reserved);")

			local v1 = ffi.load("kernel32")

			return function(a4, a5, a6)
				if a6 then
					return v1.ReplaceFileW(fn8(ffi, a5), fn8(ffi, a4), fn8(ffi, a6), 0, nil, nil) ~= 0
				end

				return v1.MoveFileExW(fn8(ffi, a4), fn8(ffi, a5), 1) ~= 0
			end
		end)

		s11 = ok and res or false
	end

	return s11 and s11(a1, a2, a3) or false
end

local function fn23()
	if not love or not love.filesystem or not love.filesystem.read or not love.filesystem.write then
		return false
	end

	if love.filesystem.setIdentity then
		pcall(love.filesystem.setIdentity, M.identity(), true)
	end

	return true
end

local function fn24(a1)
	if not fn23() then
		return nil
	end

	local ok, res = pcall(love.filesystem.read, a1, s7 + 1)

	if ok and type(res) == "string" and #res <= s7 then
		return res
	end

	return nil
end

local function fn25(a1)
	if not fn23() then
		return false
	end

	local fs = love.filesystem

	if not fs.getSaveDirectory then
		return false
	end

	local saveDir = fs.getSaveDirectory()

	if type(saveDir) ~= "string" or saveDir == "" then
		return false
	end

	local function fn28(a2, a3, a4)
		local ok2, res2 = pcall(fs.write, a3, a4)

		if not ok2 or not res2 or fn24(a3) ~= a4 then
			return false
		end

		return fn22(fn15(saveDir, a3), fn15(saveDir, a2))
	end

	local ok, res = pcall(fs.write, s6, a1)

	if not ok or not res or fn24(s6) ~= a1 then
		return false
	end

	local v1 = fn24(s4)
	local v2 = v1 and (v1 == s9 or fn17(v1))
	local v3 = fn4() and v2 and fn15(saveDir, s5) or nil

	if v2 and not v3 and not fn28(s5, s5 .. ".tmp", v1) then
		return false
	end

	if not fn22(fn15(saveDir, s6), fn15(saveDir, s4), v3) then
		if v3 and fs.getInfo and not fs.getInfo(s4, "file") and fn24(s5) == v1 then
			fn22(v3, fn15(saveDir, s4))
		end

		return false
	end

	if fn24(s4) ~= a1 then
		return false
	end

	M._lastSavePath = s4
	M._usingFallback = true

	return true
end

local function fn26(a1)
	for i, saveDir in ipairs(fn12()) do
		local saveDir2 = fn15(saveDir, fn1())

		if M._ensureDir then
			M._ensureDir(saveDir2)
		end

		local v1 = fn15(saveDir2, s1)
		local v2 = fn15(saveDir2, s3)
		local v3 = fn15(saveDir2, s2)

		if fn21(v2, a1) then
			local v4 = fn13(v1)
			local v5 = true

			if v4 and fn17(v4) then
				v5 = fn21(v3 .. ".tmp", v4) and fn22(v3 .. ".tmp", v3)
			end

			if v5 and fn22(v2, v1) then
				M._lastSavePath = v1
				M._usingFallback = false

				return true
			end
		end
	end

	return false
end

local function emitWebCheckpoint(bytes)
	print(("SLOTBOUND_PAS_SAVE_BEGIN %d"):format(#bytes))
	for offset = 1, #bytes, 6144 do
		local encoded = love.data.encode("string", "base64", bytes:sub(offset, offset + 6143))
		print("SLOTBOUND_PAS_SAVE_CHUNK " .. encoded)
	end
	print("SLOTBOUND_PAS_SAVE_END")
end

function M.save(a1, writeTracer)
	if webMenu.enabled and not ((webMenu.writeSmoke or webMenu.writable) and writeTracer == true) then
		print("Persistent saves are unavailable in the browser menu preview.")
		return false
	end

	local v1 = fn2()

	if not fn16(a1) or not SafeLuaTable.validate(a1) then
		if webMenu.writable and writeTracer then print("SLOTBOUND_PAS_SAVE_ERROR") end
		return false
	end

	local v2 = "return " .. M.serialize(a1)

	if #v2 > s7 then
		if webMenu.writable and writeTracer then print("SLOTBOUND_PAS_SAVE_ERROR") end
		return false
	end
	if webMenu.writeSmoke or webMenu.writable then
		emitWebCheckpoint(v2)
		-- A synchronous Lua return cannot acknowledge an asynchronous host write.
		return false
	end

	if fn4() and v2 == s9 and love and love.filesystem and love.filesystem.getInfo and love.filesystem.getInfo(s4, "file") then
		return true
	end

	local v3 = fn25(v2)
	local v4 = false

	if not fn4() or not v3 then
		v4 = fn26(v2)
	end

	if v3 or v4 then
		if fn4() and v3 then
			s9 = v2
		end

		fn3("save", v1, ("bytes=%d, storage=%s"):format(#v2, v3 and "appdata" or "documents"))

		return true
	end

	M._lastSavePath = nil

	fn3("save-failed", v1, ("bytes=%d"):format(#v2))

	return false
end

local startupConsumed = false
local function rejectWebStartup(message, reason)
	if webMenu.startupRuntime then
		print("SLOTBOUND_PAS_STARTUP_REASON " .. reason)
		return nil, false
	end
	error(message, 0)
end

local function loadWebStartup()
	if startupConsumed then return rejectWebStartup("Browser startup save was already consumed.", "already-consumed") end
	startupConsumed = true
	local fs = love.filesystem
	local directory = "slotbound-pas-startup"
	if fs.getInfo(directory) or not fs.createDirectory(directory) then
		return rejectWebStartup("Browser startup save handoff is missing or invalid.", "directory")
	end
	print("SLOTBOUND_PAS_STARTUP_REQUEST " .. fs.getSaveDirectory() .. "/" .. directory)
	local statusPath, dataPath = directory .. "/status", directory .. "/data"
	local failed = false
	local function consume(path, limit)
		local info = fs.getInfo(path)
		if not info then return nil end
		local ok, value = false, nil
		if info.type == "file" then ok, value = pcall(fs.read, path, limit) end
		if not ok or type(value) ~= "string" then failed = true end
		if not fs.remove(path) then failed = true end
		return ok and value or nil
	end
	local status = consume(statusPath, 32)
	local bytes = consume(dataPath, s7 + 1)
	if not fs.remove(directory) then failed = true end
	if failed then return rejectWebStartup("Browser startup save handoff is missing or invalid.", "file-io") end
	if status == "empty" and bytes == nil then
		print("SLOTBOUND_PAS_STARTUP_ACCEPTED empty")
		return nil
	end
	if status ~= "present" or type(bytes) ~= "string" or #bytes > s7 then
		return rejectWebStartup("Browser startup save handoff is missing or invalid.", "file-missing-or-invalid")
	end
	local save = fn17(bytes)
	if not save then return rejectWebStartup("Browser startup save is invalid.", "native-parser") end
	print("SLOTBOUND_PAS_STARTUP_ACCEPTED present")
	return save
end

function M.load()
	if webMenu.startupSmoke or webMenu.startupRuntime then
		return loadWebStartup()
	end
	if webMenu.enabled then
		return nil
	end

	local v1 = fn2()
	local v2 = fn17(fn24(s4)) or fn17(fn24(s5))
	local v3 = v2 and s4 or nil
	local v4 = v2 ~= nil

	if not v2 then
		for i, saveDir in ipairs(fn12()) do
			local saveDir2 = fn15(saveDir, fn1())
			local v5 = fn15(saveDir2, s1)
			local v6 = fn17(fn13(v5))

			if not v6 then
				local v7 = fn15(saveDir2, s2)

				v6 = fn17(fn13(v7))

				if v6 and not v2 then
					v2, v3, v4 = v6, v7, false
				end
			elseif not v2 then
				v2, v3, v4 = v6, v5, false
			end

			if v2 then
				break
			end
		end
	end

	if not (fn24(s8) == "1") then
		local v8 = fn20()

		if v8 and fn19(v8) > fn19(v2) then
			if M.save(v8) then
				pcall(love.filesystem.write, s8, "1")
			end

			fn3("load-and-migrate-save", v1, "legacy save selected")

			return v8
		end

		pcall(love.filesystem.write, s8, "1")
	end

	if v2 and fn4() and not v4 and M.save(v2) then
		v3 = s4
		v4 = true
	end

	M._lastSavePath = v3
	M._usingFallback = v4

	fn3("load-save", v1, v3 and "path=" .. tostring(v3) or "no save found")

	return v2
end

local function fn27(a1, a2)
	local valType = type(a2)

	if valType == "number" or valType == "boolean" then
		a1[#a1 + 1] = tostring(a2)
	elseif valType == "string" then
		a1[#a1 + 1] = string.format("%q", a2)
	elseif valType == "table" then
		a1[#a1 + 1] = "{"

		for k, v in pairs(a2) do
			a1[#a1 + 1] = "["

			fn27(a1, k)

			a1[#a1 + 1] = "]="

			fn27(a1, v)

			a1[#a1 + 1] = ","
		end

		a1[#a1 + 1] = "}"
	else
		a1[#a1 + 1] = "nil"
	end
end

function M.serialize(a1)
	local v1 = {}

	fn27(v1, a1)

	return table.concat(v1)
end

return M
