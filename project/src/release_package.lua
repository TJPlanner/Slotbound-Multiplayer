local M = {}
local s1 = "SBPKG001"
local s2 = 36
local s3 = 536870912 + s2

local function fn1(a1)
	error("SlotBound could not open its protected game package. " .. "Please reinstall an official copy. (" .. a1 .. ")", 0)
end

local function fn2()
	return jit and jit.os == "Windows" and jit.arch == "x64"
end

local function fn3(a1, a2)
	local uint16T = a1.new("uint16_t[?]", #a2 + 1)

	for i = 1, #a2 do
		uint16T[i - 1] = a2:byte(i)
	end

	return uint16T
end

local function fn4()
	if not fn2() then
		fn1("Windows x64 is required")
	end

	local okFfi, ffi = pcall(require, "ffi")

	if not okFfi then
		fn1("Windows cryptography is unavailable")
	end

	if not pcall(ffi.typeof, "SBP_AUTH_INFO") then
		ffi.cdef("      typedef struct {\n        uint32_t cbSize;\n        uint32_t dwInfoVersion;\n        unsigned char *pbNonce;\n        uint32_t cbNonce;\n        unsigned char *pbAuthData;\n        uint32_t cbAuthData;\n        unsigned char *pbTag;\n        uint32_t cbTag;\n        unsigned char *pbMacContext;\n        uint32_t cbMacContext;\n        uint32_t cbAAD;\n        uint64_t cbData;\n        uint32_t dwFlags;\n      } SBP_AUTH_INFO;\n      int32_t BCryptOpenAlgorithmProvider(void **algorithm,\n        const uint16_t *identifier, const uint16_t *implementation,\n        uint32_t flags);\n      int32_t BCryptSetProperty(void *object, const uint16_t *property,\n        unsigned char *input, uint32_t inputSize, uint32_t flags);\n      int32_t BCryptGetProperty(void *object, const uint16_t *property,\n        unsigned char *output, uint32_t outputSize, uint32_t *resultSize,\n        uint32_t flags);\n      int32_t BCryptGenerateSymmetricKey(void *algorithm, void **key,\n        unsigned char *keyObject, uint32_t keyObjectSize,\n        unsigned char *secret, uint32_t secretSize, uint32_t flags);\n      int32_t BCryptDecrypt(void *key, unsigned char *input,\n        uint32_t inputSize, void *paddingInfo, unsigned char *iv,\n        uint32_t ivSize, unsigned char *output, uint32_t outputSize,\n        uint32_t *resultSize, uint32_t flags);\n      int32_t BCryptDestroyKey(void *key);\n      int32_t BCryptCloseAlgorithmProvider(void *algorithm, uint32_t flags);\n      uint32_t __stdcall GetSystemDirectoryW(uint16_t *buffer, uint32_t size);\n      void * __stdcall LoadLibraryExW(const uint16_t *name,\n        void *reserved, uint32_t flags);\n      void * __stdcall GetProcAddress(void *library, const char *name);\n      int __stdcall FreeLibrary(void *library);\n    ")
	end

	if ffi.sizeof("SBP_AUTH_INFO") ~= 88 then
		fn1("unsupported cryptography ABI")
	end

	local ok, res = pcall(ffi.load, "kernel32")

	if not ok then
		fn1("Windows library loading is unavailable")
	end

	local uint16T = ffi.new("uint16_t[32768]")
	local v1 = tonumber(res.GetSystemDirectoryW(uint16T, 32768))
	local v2 = "\\bcrypt.dll"

	if v1 < 1 or v1 + #v2 >= 32768 then
		fn1("Windows system directory is unavailable")
	end

	for i = 1, #v2 do
		uint16T[v1 + i - 1] = v2:byte(i)
	end

	uint16T[v1 + #v2] = 0

	local v3 = res.LoadLibraryExW(uint16T, nil, 2048)

	if v3 == nil then
		fn1("system cryptography is unavailable")
	end

	local v4 = {
		_library = ffi.gc(v3, res.FreeLibrary)
	}
	local v5 = {
		BCryptDecrypt = "int32_t (*)(void *, unsigned char *, uint32_t, void *, unsigned char *, uint32_t, unsigned char *, uint32_t, uint32_t *, uint32_t)",
		BCryptOpenAlgorithmProvider = "int32_t (*)(void **, const uint16_t *, const uint16_t *, uint32_t)",
		BCryptDestroyKey = "int32_t (*)(void *)",
		BCryptGenerateSymmetricKey = "int32_t (*)(void *, void **, unsigned char *, uint32_t, unsigned char *, uint32_t, uint32_t)",
		BCryptCloseAlgorithmProvider = "int32_t (*)(void *, uint32_t)",
		BCryptGetProperty = "int32_t (*)(void *, const uint16_t *, unsigned char *, uint32_t, uint32_t *, uint32_t)",
		BCryptSetProperty = "int32_t (*)(void *, const uint16_t *, unsigned char *, uint32_t, uint32_t)"
	}

	for k, v in pairs(v5) do
		local v6 = res.GetProcAddress(v3, k)

		if v6 == nil then
			fn1("required system cryptography is unavailable")
		end

		v4[k] = ffi.cast(v, v6)
	end

	return ffi, v4
end

local function fn5(a1, key)
	if type(key) ~= "string" or #key ~= 32 then
		fn1("invalid package key")
	end

	if type(a1) ~= "string" or #a1 <= s2 then
		fn1("truncated package")
	end

	if #a1 > s3 then
		fn1("package exceeds size limit")
	end

	if a1:sub(1, #s1) ~= s1 then
		fn1("unsupported package format")
	end
end

function M.decrypt(a1, key)
	fn5(a1, key)

	local v1, v2 = fn4()
	local void = v1.new("void *[1]")
	local void2 = v1.new("void *[1]")
	local unsignedChar = v1.new("unsigned char[32]")
	local v3
	local v4
	local v5 = #a1 - s2

	v1.copy(unsignedChar, key, 32)

	key = nil

	local function fn10(a2, a3)
		if a2 ~= 0 then
			fn1(a3)
		end
	end

	local function fn11()
		if void2[0] ~= nil then
			v2.BCryptDestroyKey(void2[0])

			void2[0] = nil
		end

		if v4 then
			v1.fill(v4, v1.sizeof(v4), 0)
		end

		v1.fill(unsignedChar, v1.sizeof(unsignedChar), 0)

		if v3 then
			v1.fill(v3, v5, 0)
		end

		if void[0] ~= nil then
			v2.BCryptCloseAlgorithmProvider(void[0], 0)

			void[0] = nil
		end
	end

	local ok, res = pcall(function()
		fn10(v2.BCryptOpenAlgorithmProvider(void, fn3(v1, "AES"), nil, 0), "AES provider is unavailable")

		local v6 = fn3(v1, "ChainingModeGCM")

		fn10(v2.BCryptSetProperty(void[0], fn3(v1, "ChainingMode"), v1.cast("unsigned char *", v6), v1.sizeof(v6), 0), "AES-GCM is unavailable")

		local uint32T = v1.new("uint32_t[1]")
		local uint32T2 = v1.new("uint32_t[1]")

		fn10(v2.BCryptGetProperty(void[0], fn3(v1, "ObjectLength"), v1.cast("unsigned char *", uint32T), v1.sizeof(uint32T), uint32T2, 0), "invalid AES provider")

		if uint32T2[0] ~= v1.sizeof(uint32T) or uint32T[0] < 1 or uint32T[0] > 1048576 then
			fn1("invalid AES key allocation")
		end

		v4 = v1.new("unsigned char[?]", uint32T[0])

		fn10(v2.BCryptGenerateSymmetricKey(void[0], void2, v4, uint32T[0], unsignedChar, 32, 0), "AES key setup failed")
		v1.fill(unsignedChar, v1.sizeof(unsignedChar), 0)

		local unsignedChar2 = v1.new("unsigned char[12]")
		local unsignedChar3 = v1.new("unsigned char[16]")
		local unsignedChar4 = v1.new("unsigned char[8]")
		local v7 = v1.cast("const unsigned char *", a1)

		v1.copy(unsignedChar2, v7 + 8, 12)
		v1.copy(unsignedChar3, v7 + 20, 16)
		v1.copy(unsignedChar4, v7, 8)

		local sbpAUTHINFO = v1.new("SBP_AUTH_INFO[1]")

		sbpAUTHINFO[0].cbSize = v1.sizeof("SBP_AUTH_INFO")
		sbpAUTHINFO[0].dwInfoVersion = 1
		sbpAUTHINFO[0].pbNonce, sbpAUTHINFO[0].cbNonce = unsignedChar2, 12
		sbpAUTHINFO[0].pbAuthData, sbpAUTHINFO[0].cbAuthData = unsignedChar4, 8
		sbpAUTHINFO[0].pbTag, sbpAUTHINFO[0].cbTag = unsignedChar3, 16
		v3 = v1.new("unsigned char[?]", v5)

		fn10(v2.BCryptDecrypt(void2[0], v1.cast("unsigned char *", v7 + s2), v5, sbpAUTHINFO, nil, 0, v3, v5, uint32T2, 0), "package authentication failed")

		if uint32T2[0] ~= v5 then
			fn1("invalid decrypted length")
		end

		return v1.string(v3, v5)
	end)

	fn11()

	if not ok then
		error(res, 0)
	end

	return res
end

local function fn6(a1)
	return type(a1) == "string" and a1:match("^[%w_-][%w_.-]*$") and not a1:find("..", 1, true)
end

local function fn7(realDirectory, archiveName)
	if type(realDirectory) ~= "string" or type(archiveName) ~= "string" then
		return false
	end

	local function fn10(realDirectory2)
		return realDirectory2:gsub("\\", "/"):gsub("/+$", ""):lower()
	end

	return fn10(realDirectory) == fn10(archiveName)
end

local function fn8(a1, payload, archiveName)
	local realDirectory = a1.getRealDirectory(payload)

	if not fn7(realDirectory, archiveName) then
		fn1("untrusted or missing package file: " .. payload)
	end
end

local function fn9(a1, archiveName)
	local loaders = package.loaders or package.searchers

	if type(loaders) ~= "table" then
		fn1("Lua module loading is unavailable")
	end

	local getInfo = a1.getInfo
	local getRealDirectory = a1.getRealDirectory
	local v1 = a1.load

	local function fn10(a2)
		if type(a2) ~= "string" then
			return nil
		end

		local v2 = a2 == "src" or a2:match("^src[./\\]")

		if a2 ~= "main" and not v2 then
			return nil
		end

		if a2:find("[^%w_%.]") or a2:find("..", 1, true) or a2:sub(-1) == "." then
			fn1("invalid project module name")
		end

		local v3 = a2:gsub("%.", "/")

		for i, item in ipairs({
			v3 .. ".lua",
			v3 .. "/init.lua"
		}) do
			if getInfo(item, "file") then
				if not fn7(getRealDirectory(item), archiveName) then
					fn1("untrusted project module: " .. a2)
				end

				local v4 = v1(item)

				if type(v4) ~= "function" then
					fn1("invalid project module: " .. a2)
				end

				return v4
			end
		end

		fn1("missing protected module: " .. a2)
	end

	table.insert(loaders, 1, fn10)

	return function()
		for i = #loaders, 1, -1 do
			if loaders[i] == fn10 then
				table.remove(loaders, i)
			end
		end
	end
end

function M.boot(self)
	if type(self) ~= "table" then
		fn1("missing package configuration")
	end

	if not fn2() then
		fn1("Windows x64 is required")
	end

	local v1 = love and love.filesystem

	if not v1 then
		require("love.filesystem")

		v1 = love and love.filesystem
	end

	if not v1 or not v1.isFused or not v1.getSource or not v1.getRealDirectory or not v1.getInfo or not v1.read or not v1.newFileData or not v1.mount or not v1.setIdentity or not v1.load then
		fn1("required filesystem support is unavailable")
	end

	if not v1.isFused() and self.allowUnfused ~= true then
		fn1("run the official Slotbound executable")
	end

	local payload = self.payload or "content.sbpack"
	local archiveName = self.archiveName or "slotbound-protected.zip"

	if not fn6(payload) or not fn6(archiveName) or payload == archiveName then
		fn1("invalid package filename")
	end

	v1.setIdentity("slotbound", true)
	fn8(v1, payload, v1.getSource())

	local info = v1.getInfo(payload, "file")

	if not info or type(info.size) ~= "number" or info.size <= s2 or info.size > s3 then
		fn1("invalid package size")
	end

	local v2 = v1.read(payload)

	if type(v2) ~= "string" or #v2 ~= info.size then
		fn1("could not read the complete package")
	end

	local key = self.key

	self.key = nil

	local v3 = M.decrypt(v2, key)
	local v4
	local v5 = v1.newFileData(v3, archiveName)
	local v6

	if not v1.mount(v5, "", false) then
		fn1("invalid protected archive")
	end

	local v7
	local ok, res = pcall(function()
		fn8(v1, "conf.lua", archiveName)
		fn8(v1, "main.lua", archiveName)
		fn8(v1, "release.flag", archiveName)

		v7 = fn9(v1, archiveName)

		local v8 = v1.load("conf.lua")

		if type(v8) ~= "function" then
			fn1("invalid protected configuration")
		end

		v8()

		return true
	end)

	if not ok then
		if v7 then
			v7()
		end

		if v1.unmount then
			pcall(v1.unmount, v5)
		end

		error(res, 0)
	end

	return res
end

return M
