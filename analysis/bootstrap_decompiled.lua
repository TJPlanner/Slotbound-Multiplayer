local var_0_0, var_0_1, var_0_2 = ...

local function var_0_3(arg_1_0)
	error("SlotBound could not start its protected game package. " .. "Please reinstall an official copy. (" .. arg_1_0 .. ")", 0)
end

local var_0_4 = jit and jit.os == "Windows" and jit.arch == "x64"
local var_0_5 = jit and jit.os == "OSX" and (jit.arch == "arm64" or jit.arch == "x64")

if not var_0_4 and not var_0_5 then
	var_0_3("Windows x64 or macOS is required")
end

if type(package) ~= "table" or type(package.loaded) ~= "table" or type(package.preload) ~= "table" then
	var_0_3("Lua module loading is unavailable")
end

local function var_0_6(arg_2_0)
	return type(arg_2_0) == "string" and (arg_2_0 == "src" or arg_2_0 == "main" or arg_2_0 == "conf" or arg_2_0:match("^src[./\\]") or arg_2_0:match("^main[./\\]") or arg_2_0:match("^conf[./\\]"))
end

for iter_0_0, iter_0_1 in ipairs({
	package.loaded,
	package.preload
}) do
	for iter_0_2 in pairs(iter_0_1) do
		if var_0_6(iter_0_2) then
			var_0_3("project module loaded before authentication")
		end
	end
end

if type(var_0_0) ~= "table" then
	var_0_3("invalid native protected store")
end

for iter_0_3, iter_0_4 in ipairs({
	"read",
	"load",
	"info",
	"list",
	"verify"
}) do
	if type(var_0_0[iter_0_4]) ~= "function" then
		var_0_3("missing native store operation: " .. iter_0_4)
	end
end

local var_0_7 = var_0_0.read
local var_0_8 = var_0_0.load
local var_0_9 = var_0_0.info
local var_0_10 = var_0_0.list
local var_0_11 = var_0_0.verify
local var_0_12

if type(var_0_1) ~= "string" or type(var_0_2) ~= "string" then
	var_0_3("invalid native executable path")
end

for iter_0_5, iter_0_6 in ipairs({
	var_0_1,
	var_0_2
}) do
	if type(iter_0_6) ~= "string" or iter_0_6 == "" or iter_0_6:find("\x00", 1, true) or var_0_4 and not iter_0_6:match("^%a:[/\\]") and not iter_0_6:match("^[/\\][/\\]") or var_0_5 and (not iter_0_6:match("^/[^/]") or not not iter_0_6:find("\\", 1, true)) then
		var_0_3("invalid native executable path")
	end
end

package.path, package.cpath = "", ""

local var_0_13 = require("ffi")

var_0_13.cdef(" unsigned int SbLuckAbi(unsigned int pitySize); ")

if not pcall(function()
	assert(var_0_13.C.SbLuckAbi(32) == 1)
end) then
	var_0_3("native slot rule ABI is unavailable")
end

local var_0_14 = require("love")

var_0_14._exe = true
arg = {
	[-1] = "embedded boot.lua",
	[-2] = var_0_1
}

local var_0_15 = require("love.boot")

if type(var_0_15) ~= "function" then
	var_0_3("official engine bootstrap is unavailable")
end

local var_0_16 = {}

for iter_0_7, iter_0_8 in pairs(package.preload) do
	var_0_16[iter_0_7] = iter_0_8
end

local var_0_17 = "slotbound-native-protected.zip"
local var_0_18 = false

function var_0_14.boot()
	if var_0_18 then
		var_0_3("protected bootstrap was already started")
	end

	var_0_18 = true

	require("love.filesystem")

	local var_4_0 = var_0_14.filesystem

	if not var_4_0 or not var_4_0.init or not var_4_0.setFused or not var_4_0.isFused or not var_4_0.setSymlinksEnabled or not var_4_0.setIdentity or not var_4_0.newFileData or not var_4_0.getInfo or not var_4_0.read or not var_4_0.load then
		var_0_3("required filesystem support is unavailable")
	end

	var_4_0.init(var_0_1)
	var_4_0.setFused(true)
	var_4_0.setSymlinksEnabled(false)

	if not var_4_0.isFused() then
		var_0_3("native release mode is unavailable")
	end

	var_4_0.setIdentity("slotbound", true)
	var_0_14.setDeprecationOutput(false)

	var_0_14.arg.options.game.set, var_0_14.arg.options.console.set = true, false

	var_0_14.arg.parseOptions()

	local var_4_1 = {}

	for iter_4_0, iter_4_1 in ipairs({
		"read",
		"getInfo",
		"getDirectoryItems",
		"getRealDirectory",
		"newFileData",
		"newFile",
		"lines"
	}) do
		var_4_1[iter_4_1] = var_4_0[iter_4_1]
	end

	local function var_4_2(arg_5_0, arg_5_1)
		if type(arg_5_0) ~= "string" or arg_5_0:find("[\\:%z]") or arg_5_0:find("[%c]") or arg_5_0:sub(1, 1) == "/" or arg_5_0:sub(-1) == "/" or arg_5_0:find("//", 1, true) or arg_5_0:sub(1, 1) == "@" then
			return false
		end

		if arg_5_0 == "" then
			return arg_5_1 == true
		end

		for iter_5_0 in arg_5_0:gmatch("[^/]+") do
			if iter_5_0 == "." or iter_5_0 == ".." then
				return false
			end
		end

		return true
	end

	local function var_4_3(arg_6_0)
		return type(arg_6_0) == "string" and (arg_6_0 == "src" or arg_6_0:match("^src[/\\]") or arg_6_0 == "main.lua" or arg_6_0 == "conf.lua" or arg_6_0 == "release.flag" or arg_6_0 == "build_release.flag" or arg_6_0 == "icon.png" or arg_6_0:sub(1, 1) == "@")
	end

	local function var_4_4(arg_7_0)
		if var_4_2(arg_7_0) then
			return var_0_9(arg_7_0)
		end
	end

	local function var_4_5(arg_8_0)
		return var_4_2(arg_8_0, true) and (var_0_10(arg_8_0) or {}) or {}
	end

	local function var_4_6(arg_9_0)
		if not var_4_2(arg_9_0) then
			var_0_3("invalid protected resource path")
		end

		local var_9_0 = var_0_7(arg_9_0)

		if type(var_9_0) ~= "string" then
			var_0_3("untrusted or missing package file: " .. arg_9_0)
		end

		return var_9_0
	end

	local function var_4_7(arg_10_0)
		return var_4_1.newFileData(var_4_6(arg_10_0), arg_10_0)
	end

	local function var_4_8(arg_11_0)
		if type(arg_11_0) ~= "string" then
			return arg_11_0
		end

		if var_4_4(arg_11_0) ~= nil then
			return var_4_7(arg_11_0)
		end

		if var_4_3(arg_11_0) then
			var_0_3("untrusted or missing package resource: " .. arg_11_0)
		end

		return arg_11_0
	end

	local function var_4_9(arg_12_0)
		if type(arg_12_0) ~= "table" then
			return var_4_8(arg_12_0)
		end

		local var_12_0 = {}

		for iter_12_0, iter_12_1 in pairs(arg_12_0) do
			var_12_0[iter_12_0] = type(iter_12_1) == "table" and var_4_9(iter_12_1) or var_4_8(iter_12_1)
		end

		return var_12_0
	end

	function var_4_0.read(arg_13_0, arg_13_1, arg_13_2)
		local var_13_0 = "string"
		local var_13_1 = arg_13_0
		local var_13_2 = arg_13_1

		if type(arg_13_1) == "string" then
			var_13_0, var_13_1, var_13_2 = arg_13_0, arg_13_1, arg_13_2
		end

		if var_4_4(var_13_1) == nil then
			if var_4_3(var_13_1) then
				return nil, "Protected file does not exist."
			end

			return var_4_1.read(arg_13_0, arg_13_1, arg_13_2)
		end

		if var_13_0 ~= "string" and var_13_0 ~= "data" then
			var_0_3("invalid read container")
		end

		local var_13_3 = var_4_6(var_13_1)

		if var_13_2 ~= nil then
			if type(var_13_2) ~= "number" or var_13_2 ~= math.floor(var_13_2) or var_13_2 < -1 then
				var_0_3("invalid protected read length")
			end

			if var_13_2 >= 0 then
				var_13_3 = var_13_3:sub(1, var_13_2)
			end
		end

		if var_13_0 == "data" then
			return var_4_1.newFileData(var_13_3, var_13_1), #var_13_3
		end

		return var_13_3, #var_13_3
	end

	function var_4_0.getInfo(arg_14_0, arg_14_1, arg_14_2)
		local var_14_0 = arg_14_1
		local var_14_1 = arg_14_2

		if type(arg_14_1) == "table" then
			arg_14_2, arg_14_1 = arg_14_1
		end

		local var_14_2 = var_4_4(arg_14_0)
		local var_14_3 = "file"

		if var_14_2 == nil and #var_4_5(arg_14_0) > 0 then
			var_14_3, var_14_2 = "directory", 0
		end

		if var_14_2 == nil then
			if var_4_3(arg_14_0) then
				return nil
			end

			return var_4_1.getInfo(arg_14_0, var_14_0, var_14_1)
		end

		if arg_14_1 ~= nil and arg_14_1 ~= var_14_3 then
			return nil
		end

		local var_14_4 = arg_14_2 or {}

		var_14_4.type, var_14_4.size, var_14_4.modtime = var_14_3, var_14_2, 0

		return var_14_4
	end

	function var_4_0.getDirectoryItems(arg_15_0)
		local var_15_0 = var_4_5(arg_15_0)

		if var_4_3(arg_15_0) then
			return var_15_0
		end

		local var_15_1 = {}
		local var_15_2 = {}

		for iter_15_0, iter_15_1 in ipairs(var_15_0) do
			var_15_1[#var_15_1 + 1], var_15_2[iter_15_1] = iter_15_1, true
		end

		for iter_15_2, iter_15_3 in ipairs(var_4_1.getDirectoryItems(arg_15_0)) do
			if not var_15_2[iter_15_3] then
				var_15_1[#var_15_1 + 1], var_15_2[iter_15_3] = iter_15_3, true
			end
		end

		return var_15_1
	end

	function var_4_0.getRealDirectory(arg_16_0)
		if var_4_4(arg_16_0) ~= nil or #var_4_5(arg_16_0) > 0 then
			return var_0_17
		end

		if var_4_3(arg_16_0) then
			return nil
		end

		return var_4_1.getRealDirectory(arg_16_0)
	end

	function var_4_0.newFileData(arg_17_0, ...)
		if select("#", ...) == 0 and type(arg_17_0) == "string" then
			if var_4_4(arg_17_0) ~= nil then
				return var_4_7(arg_17_0)
			end

			if var_4_3(arg_17_0) then
				var_0_3("untrusted or missing package resource: " .. arg_17_0)
			end
		end

		return var_4_1.newFileData(arg_17_0, ...)
	end

	function var_4_0.newFile(arg_18_0, ...)
		if var_4_4(arg_18_0) ~= nil or var_4_3(arg_18_0) then
			var_0_3("protected resources require FileData, not a disk File")
		end

		return var_4_1.newFile(arg_18_0, ...)
	end

	function var_4_0.lines(arg_19_0)
		if var_4_4(arg_19_0) == nil then
			if var_4_3(arg_19_0) then
				var_0_3("untrusted or missing package file: " .. arg_19_0)
			end

			return var_4_1.lines(arg_19_0)
		end

		local var_19_0 = var_4_6(arg_19_0)
		local var_19_1 = 1

		return function()
			if not var_19_0 or var_19_1 > #var_19_0 then
				var_19_0 = nil

				return nil
			end

			local var_20_0 = var_19_0:find("\n", var_19_1, true)
			local var_20_1 = var_19_0:sub(var_19_1, var_20_0 and var_20_0 - 1 or #var_19_0)

			var_19_1 = var_20_0 and var_20_0 + 1 or #var_19_0 + 1

			return (var_20_1:gsub("\r$", ""))
		end
	end

	function var_4_0._verifyProtected(arg_21_0, arg_21_1, arg_21_2)
		return var_4_2(arg_21_0) and var_0_11(arg_21_0, arg_21_1, arg_21_2) == true
	end

	local function var_4_10(arg_22_0)
		if not var_4_2(arg_22_0) then
			var_0_3("invalid protected code path")
		end

		if var_4_4(arg_22_0) == nil then
			var_0_3("untrusted or missing code file: " .. arg_22_0)
		end

		local var_22_0 = var_0_8(arg_22_0)

		if type(var_22_0) ~= "function" then
			var_0_3("invalid protected code file: " .. arg_22_0)
		end

		return var_22_0
	end

	local var_4_11 = {}

	local function var_4_12(arg_23_0)
		local var_23_0 = arg_23_0:getFilename():match("^(.*[/])") or ""
		local var_23_1 = {}
		local var_23_2 = 0

		for iter_23_0 in arg_23_0:getString():gmatch("[^\r\n]+") do
			if iter_23_0:match("^%s*page%s") then
				local var_23_3 = tonumber(iter_23_0:match("%f[%w]id=(%d+)"))
				local var_23_4 = iter_23_0:match("%f[%w]file=\"([^\"]+)\"")

				if not var_23_3 or not var_23_4 or var_23_1[var_23_3 + 1] or not var_4_2(var_23_0 .. var_23_4) then
					var_0_3("invalid protected bitmap font page")
				end

				var_23_1[var_23_3 + 1] = require("love.image").newImageData(var_4_7(var_23_0 .. var_23_4))
				var_23_2 = var_23_2 + 1
			end
		end

		if var_23_2 == 0 then
			var_0_3("missing protected bitmap font pages")
		end

		for iter_23_1 = 1, var_23_2 do
			if not var_23_1[iter_23_1] then
				var_0_3("unordered bitmap font pages")
			end
		end

		return var_23_1
	end

	local function var_4_13(arg_24_0)
		return type(arg_24_0) == "userdata" and arg_24_0.typeOf and arg_24_0:typeOf("FileData") and arg_24_0:getFilename():lower():match("%.fnt$") ~= nil
	end

	local function var_4_14(arg_25_0)
		return function(...)
			local var_26_0 = select("#", ...)
			local var_26_1, var_26_2, var_26_3 = ...
			local var_26_4 = var_4_8(var_26_1)

			if var_4_13(var_26_4) then
				return arg_25_0(var_26_4, var_26_2 == nil and var_4_12(var_26_4) or var_4_9(var_26_2), var_26_3)
			end

			if var_26_0 == 0 then
				return arg_25_0()
			end

			return arg_25_0(var_26_4, select(2, ...))
		end
	end

	local function var_4_15(arg_27_0, arg_27_1, arg_27_2)
		local var_27_0 = arg_27_0[arg_27_1]

		if type(var_27_0) ~= "function" then
			return
		end

		arg_27_0[arg_27_1] = function(...)
			if select("#", ...) == 0 then
				return var_27_0()
			end

			local var_28_0 = ...

			return var_27_0(arg_27_2 and var_4_9(var_28_0) or var_4_8(var_28_0), select(2, ...))
		end
	end

	local function var_4_16(arg_29_0, arg_29_1)
		if type(arg_29_1) ~= "table" or var_4_11[arg_29_0] then
			return
		end

		var_4_11[arg_29_0] = true

		if arg_29_0 == "love.image" then
			var_4_15(arg_29_1, "newImageData")
			var_4_15(arg_29_1, "newCompressedData")
		elseif arg_29_0 == "love.graphics" then
			for iter_29_0, iter_29_1 in ipairs({
				"newImage",
				"newArrayImage",
				"newVolumeImage",
				"newCubeImage"
			}) do
				var_4_15(arg_29_1, iter_29_1, true)
			end

			for iter_29_2, iter_29_3 in ipairs({
				"newFont",
				"setNewFont"
			}) do
				if type(arg_29_1[iter_29_3]) == "function" then
					arg_29_1[iter_29_3] = var_4_14(arg_29_1[iter_29_3])
				end
			end

			var_4_15(arg_29_1, "newImageFont")

			local var_29_0 = arg_29_1.newShader

			if var_29_0 then
				function arg_29_1.newShader(arg_30_0, arg_30_1)
					if type(arg_30_0) == "string" and (var_4_4(arg_30_0) ~= nil or var_4_3(arg_30_0)) then
						arg_30_0 = var_4_6(arg_30_0)
					end

					if type(arg_30_1) == "string" and (var_4_4(arg_30_1) ~= nil or var_4_3(arg_30_1)) then
						arg_30_1 = var_4_6(arg_30_1)
					end

					return var_29_0(arg_30_0, arg_30_1)
				end
			end
		elseif arg_29_0 == "love.font" then
			if arg_29_1.newRasterizer then
				arg_29_1.newRasterizer = var_4_14(arg_29_1.newRasterizer)
			end

			if arg_29_1.newBMFontRasterizer then
				arg_29_1.newBMFontRasterizer = var_4_14(arg_29_1.newBMFontRasterizer)
			end

			var_4_15(arg_29_1, "newTrueTypeRasterizer")
			var_4_15(arg_29_1, "newImageRasterizer")
		elseif arg_29_0 == "love.sound" then
			var_4_15(arg_29_1, "newDecoder")
			var_4_15(arg_29_1, "newSoundData")
		elseif arg_29_0 == "love.audio" then
			var_4_15(arg_29_1, "newSource")
		elseif arg_29_0 == "love.mouse" and arg_29_1.newCursor then
			local var_29_1 = arg_29_1.newCursor

			function arg_29_1.newCursor(arg_31_0, ...)
				local var_31_0 = var_4_8(arg_31_0)

				if var_31_0 ~= arg_31_0 then
					var_31_0 = require("love.image").newImageData(var_31_0)
				end

				return var_29_1(var_31_0, ...)
			end
		elseif arg_29_0 == "love.thread" then
			var_4_15(arg_29_1, "newThread")
		elseif arg_29_0 == "love.video" and arg_29_1.newVideoStream then
			local var_29_2 = arg_29_1.newVideoStream

			function arg_29_1.newVideoStream(arg_32_0, ...)
				if type(arg_32_0) == "string" and (var_4_4(arg_32_0) ~= nil or var_4_3(arg_32_0)) then
					var_0_3("protected video needs a native stream implementation")
				end

				return var_29_2(arg_32_0, ...)
			end
		end
	end

	local var_4_17 = package.loaders or package.searchers

	if type(var_4_17) ~= "table" then
		var_0_3("Lua module searchers are unavailable")
	end

	local function var_4_18(arg_33_0)
		if type(arg_33_0) ~= "string" or arg_33_0:find("[^%w_%.]") or arg_33_0:find("..", 1, true) or arg_33_0:sub(1, 1) == "." or arg_33_0:sub(-1) == "." then
			var_0_3("invalid project module name")
		end

		if not var_0_6(arg_33_0) and var_0_16[arg_33_0] then
			local var_33_0 = var_0_16[arg_33_0]

			return function(...)
				local var_34_0 = var_33_0(...)

				var_4_16(arg_33_0, type(var_34_0) == "table" and var_34_0 or package.loaded[arg_33_0])

				return var_34_0
			end
		end

		local var_33_1 = arg_33_0:gsub("%.", "/")

		for iter_33_0, iter_33_1 in ipairs({
			var_33_1 .. ".lua",
			var_33_1 .. "/init.lua"
		}) do
			if var_4_4(iter_33_1) ~= nil then
				return var_4_10(iter_33_1)
			end
		end

		var_0_3("missing protected module: " .. arg_33_0)
	end

	for iter_4_2 = #var_4_17, 1, -1 do
		var_4_17[iter_4_2] = nil
	end

	var_4_17[1] = var_4_18

	for iter_4_3 in pairs(var_0_16) do
		var_4_16(iter_4_3, package.loaded[iter_4_3])
	end

	var_4_0.load, loadfile = var_4_10, var_4_10

	function dofile(arg_35_0)
		return var_4_10(arg_35_0)()
	end

	function var_4_0.getSource()
		return var_0_1
	end

	function var_4_0.getSourceBaseDirectory()
		return var_0_2
	end

	for iter_4_4, iter_4_5 in ipairs({
		"conf.lua",
		"main.lua",
		"release.flag"
	}) do
		if var_4_4(iter_4_5) == nil then
			var_0_3("untrusted or missing package file: " .. iter_4_5)
		end
	end

	local var_4_19 = var_4_6("release.flag")

	if var_4_19 ~= "demo\n" and var_4_19 ~= "semi_demo\n" and var_4_19 ~= "full\n" then
		var_0_3("invalid release edition lock")
	end
end

return var_0_15
