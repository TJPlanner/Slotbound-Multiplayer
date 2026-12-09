if jit then
	jit.off(true, true)
end

local Constants = require("src.data.constants")
local FontResolver = require("src.data.font_resolver")
local M = {}
local s1 = "src/data/font/Chinese/arkpixel10.ttf"
local s2 = "normal"

;(function()
	if _G.__slotboundChineseFontShadowInstalled then
		return
	end

	_G.__slotboundChineseFontShadowInstalled = true

	local proxy = setmetatable({}, {
		__mode = "k"
	})
	local proxy2 = setmetatable({}, {
		__mode = "k"
	})
	local proxy3 = setmetatable({}, {
		__mode = "k"
	})
	local proxy4 = setmetatable({}, {
		__mode = "k"
	})

	_G.__slotboundChineseShadowFonts = proxy
	_G.__slotboundChineseLatinFallbackFonts = proxy2

	local v1 = {
		largeAlpha = 0.7,
		largeAtScale = 1.3,
		alpha = 0.62,
		langs = {
			["zh-Hant"] = true,
			zh = true
		},
		offsets = {
			{
				0,
				1
			}
		},
		largeOffsets = {
			{
				0,
				1
			}
		}
	}
	local v2 = {
		shadowAlpha = 1,
		uniformAlpha = true,
		strokeAlpha = 1,
		shadowIncludesStroke = true,
		langs = {
			["zh-Hant"] = true,
			zh = true
		},
		shadowOffsets = {
			{
				0,
				1
			}
		},
		strokeOffsets = {
			{
				-1,
				-1
			},
			{
				0,
				-1
			},
			{
				1,
				-1
			},
			{
				-1,
				0
			},
			{
				1,
				0
			},
			{
				-1,
				1
			},
			{
				0,
				1
			},
			{
				1,
				1
			}
		}
	}

	function _G.registerChineseShadowFont(a1, a2)
		if a1 then
			proxy[a1] = a2 or v1
		end

		return a1
	end

	function _G.registerTextEffectFont(a1, a2)
		if a1 and a2 then
			proxy[a1] = a2
		end

		return a1
	end

	function _G.registerChineseLatinFallbackFont(a1, a2)
		if a1 and a2 then
			proxy2[a1] = a2
		end

		return a1
	end

	function _G.resolveChineseLatinFallbackPath(a1)
		return a1
	end

	function _G.registerSLineTtfTextEffect(a1)
		if a1 and FontResolver.isChinese() then
			proxy[a1] = v2
		end

		return a1
	end

	function _G.maybeRegisterSLineTtfTextEffect(a1, a2, a3, a4)
		if not a1 then
			return a1
		end

		a4 = a4 or _G.currentGameLang or "ko"

		if not FontResolver.isChinese(a4) then
			return a1
		end

		if not tostring(a2 or ""):lower():find("sline", 1, true) then
			return a1
		end

		proxy[a1] = v2

		return a1
	end

	function _G.clearChineseShadowFonts()
		proxy = setmetatable({}, {
			__mode = "k"
		})
		proxy2 = setmetatable({}, {
			__mode = "k"
		})
		proxy3 = setmetatable({}, {
			__mode = "k"
		})
		proxy4 = setmetatable({}, {
			__mode = "k"
		})
		_G.__slotboundChineseShadowFonts = proxy
		_G.__slotboundChineseLatinFallbackFonts = proxy2
	end

	local v3 = love.graphics.print
	local printf = love.graphics.printf
	local v4 = false
	local v5

	local function fn1(a1)
		local valType = type(a1)

		if valType == "string" or valType == "number" or valType == "table" or valType == "userdata" then
			return a1
		end

		if a1 == nil or valType == "function" or valType == "thread" then
			return ""
		end

		return tostring(a1)
	end

	local function fn2(a1)
		return type(a1) == "string" and #a1 == 1 and a1:byte() <= 127
	end

	local function fn3(a1)
		if not fn2(a1) then
			return "nonAscii"
		end

		if a1:match("%s") then
			return "space"
		end

		if a1:match("%a") then
			return "letter"
		end

		if a1:match("%d") or a1 == "+" or a1 == "-" or a1 == "%" then
			return "number"
		end

		return "punct"
	end

	local function fn4(a1)
		return a1 ~= nil and a1 ~= "nonAscii"
	end

	local function fn5(a1)
		return tostring(a1 or ""):gmatch("[%z\x01-\x7F\xC2-\xF4][\x80-\xBF]*")
	end

	local function fn6(proxy5, a1, a2)
		local v6 = proxy5[a1]

		if not v6 then
			v6 = setmetatable({}, {
				__mode = "k"
			})
			proxy5[a1] = v6
		end

		local v7 = v6[a2]

		if not v7 then
			v7 = {
				count = 0,
				values = {}
			}
			v6[a2] = v7
		end

		return v7
	end

	local function fn7(a1, line, a2, a3)
		if a3 <= a1.count then
			a1.count = 0
			a1.values = {}
		end

		if a1.values[line] == nil then
			a1.count = a1.count + 1
		end

		a1.values[line] = a2

		return a2
	end

	local function fn8(a1)
		for i in fn5(a1) do
			if not fn2(i) then
				return true
			end
		end

		return false
	end

	local function fn9()
		if not FontResolver.isChinese() then
			return nil
		end

		local v6 = love.graphics.getFont and love.graphics.getFont() or nil

		return v6 and proxy2[v6] or nil
	end

	local function fn10(line, a1, a2)
		local v6 = {
			width = 0,
			runs = {}
		}
		local v7
		local v8
		local list = {}

		local function fn31()
			if #list == 0 then
				return
			end

			local joined = table.concat(list)
			local v10 = fn4(v7) and a2 or a1
			local v11 = false

			if v8 ~= nil and v8 ~= v7 and fn4(v8) ~= fn4(v7) then
				v11 = true
				v6.width = v6.width + 2
			end

			local v12 = v10 and v10:getWidth(joined) or 0

			v6.runs[#v6.runs + 1] = {
				text = joined,
				font = v10,
				ascii = fn4(v7),
				transition = v11,
				width = v12
			}
			v6.width = v6.width + v12
			v8 = v7
			list = {}
		end

		for i in fn5(line) do
			local v9 = fn3(i)

			if v7 == nil then
				v7 = v9
			elseif v9 ~= v7 then
				fn31()

				v7 = v9
			end

			list[#list + 1] = i
		end

		fn31()

		return v6
	end

	local function fn11(line, a1, a2)
		line = tostring(line or "")

		local v6 = fn6(proxy3, a1, a2)
		local values = v6.values[line]

		if values then
			return values
		end

		return fn7(v6, line, fn10(line, a1, a2), 1024)
	end

	local function fn12(line, a1, a2)
		return fn11(line, a1, a2).width
	end

	local function fn13(a1, a2, a3)
		return fn10(a1, a2, a3).width
	end

	function _G.measureChineseMixedTextWidth(line, a1)
		if not FontResolver.isChinese() then
			return nil
		end

		a1 = a1 or love.graphics.getFont and love.graphics.getFont() or nil

		local v6 = a1 and proxy2[a1] or nil

		if not a1 or not v6 then
			return nil
		end

		return fn12(line, a1, v6)
	end

	function _G.getChineseLatinFallbackFont(a1)
		if not FontResolver.isChinese() then
			return nil
		end

		a1 = a1 or love.graphics.getFont and love.graphics.getFont() or nil

		return a1 and proxy2[a1] or nil
	end

	local function fn14(line, a1, a2, a3, ...)
		local v6 = love.graphics.getFont and love.graphics.getFont() or nil
		local v7 = fn9()

		if not v6 or not v7 then
			return v3(line, a1, a2, ...)
		end

		local v8 = {
			...
		}
		local v9 = math.abs(tonumber(v8[2]) or 1)
		local v10 = 2 * v9

		line = tostring(line or "")

		local v11 = a1 or 0
		local v12 = fn11(line, v6, v7)

		for i, item in ipairs(v12.runs) do
			if item.transition then
				v11 = v11 + v10
			end

			if a3 ~= "nonAsciiOnly" or not item.ascii then
				love.graphics.setFont(item.font)
				v3(item.text, v11, a2, unpack(v8))
			end

			v11 = v11 + item.width * v9
		end

		love.graphics.setFont(v6)
	end

	local function fn15(line, a1, a2, ...)
		return fn14(line, a1, a2, "all", ...)
	end

	local function fn16(line, a1, a2, ...)
		return fn14(line, a1, a2, "nonAsciiOnly", ...)
	end

	local function fn17(a1, a2, a3, a4, a5, ...)
		local v6 = love.graphics.getFont and love.graphics.getFont() or nil
		local v7 = fn9()

		if not v6 or not v7 then
			return printf(a1, a2, a3, a4, ...)
		end

		local v8, v9, v10, v11, v12, v13, v14, v15 = ...
		local v16 = "left"

		if type(v8) ~= "string" then
			v9, v10, v11, v12, v13, v14, v15 = ...
		else
			v16 = v8
			v9, v10, v11, v12, v13, v14, v15 = select(2, ...)
		end

		v9 = v9 or 0
		v10 = v10 or 1
		v11 = v11 or v10
		v12 = v12 or 0
		v13 = v13 or 0
		v14 = v14 or 0
		v15 = v15 or 0
		a1 = tostring(a1 or "")

		local v17 = tonumber(a4) or 0
		local v18 = fn6(proxy4, v6, v7)
		local v19 = tostring(v17) .. "\x00" .. a1
		local values = v18.values[v19]

		if not values then
			local lines = {}

			local function fn31(a6)
				lines[#lines + 1] = a6
			end

			local function fn32(a6, a7)
				a6 = tostring(a6 or "")
				a7 = tonumber(a7) or 0

				if a7 <= 0 or a7 >= fn13(a6, v6, v7) then
					fn31(a6)

					return
				end

				local v22 = ""

				for idx in fn5(a6) do
					local v23 = v22 .. idx

					if v22 ~= "" and not (a7 >= fn13(v23, v6, v7)) then
						fn31(v22)

						v22 = idx
					else
						v22 = v23
					end
				end

				if v22 ~= "" then
					fn31(v22)
				end
			end

			for i in (a1 .. "\n"):gmatch("(.-)\n") do
				fn32(i, v17)
			end

			if #lines == 0 then
				lines[1] = a1
			end

			values = fn7(v18, v19, {
				lines = lines,
				hasNonAscii = fn8(a1)
			}, 512)
		end

		local hasNonAscii = values.hasNonAscii and v6:getHeight() or v7:getHeight()

		for j, line in ipairs(values.lines) do
			local v20 = fn12(line, v6, v7)
			local v21 = a2 or 0

			if v16 == "center" then
				v21 = v21 + math.floor(((a4 or 0) - v20) * v10 * 0.5 + 0.5)
			elseif v16 == "right" then
				v21 = v21 + math.floor(((a4 or 0) - v20) * v10 + 0.5)
			end

			fn14(line, v21, (a3 or 0) + (j - 1) * hasNonAscii * v11, a5, v9, v10, v11, v12, v13, v14, v15)
		end

		love.graphics.setFont(v6)
	end

	local function fn18(a1, a2, a3, a4, ...)
		return fn17(a1, a2, a3, a4, "all", ...)
	end

	local function fn19(a1, a2, a3, a4, ...)
		return fn17(a1, a2, a3, a4, "nonAsciiOnly", ...)
	end

	local function fn20()
		if v4 then
			return nil
		end

		local v6 = love.graphics.getFont and love.graphics.getFont() or nil
		local v7 = v6 and proxy[v6] or nil

		if v7 == true then
			v7 = v1
		end

		if not v7 then
			return nil
		end

		local currentGameLang = _G.currentGameLang or "ko"

		if v7.lang and v7.lang ~= currentGameLang then
			return nil
		end

		if v7.langs and not v7.langs[currentGameLang] then
			return nil
		end

		return v7
	end

	local function fn21(a1)
		local prevR, prevG, prevB, prevA = love.graphics.getColor()

		return 0, 0, 0, (prevA or 1) * (a1 or 1)
	end

	local function fn22(a1, a2)
		if not a1 then
			return nil, nil
		end

		if a1.shadowOffsets or a1.strokeOffsets then
			return a1.shadowOffsets or a1.offsets, a1.shadowAlpha or a1.alpha or 1, a1.strokeOffsets, a1.strokeAlpha or 1
		end

		if (tonumber(a2 or 1) or 1) >= (a1.largeAtScale or math.huge) then
			return a1.largeOffsets or a1.offsets or v1.offsets, a1.largeAlpha or a1.alpha or v1.alpha
		end

		return a1.offsets or v1.offsets, a1.alpha or v1.alpha
	end

	local function fn23(...)
		local v6, v7, v8 = ...
		local v9

		v9 = tonumber(v7) or 1

		local v10

		v10 = tonumber(v8) or v9

		return math.max(math.abs(v9), math.abs(v10))
	end

	local function fn24(...)
		local v6, v7, v8, v9 = ...
		local v10 = 1
		local v11 = 1

		if type(v6) == "string" then
			v10 = tonumber(v8) or 1
			v11 = tonumber(v9) or v10
		else
			v10 = tonumber(v7) or 1
			v11 = tonumber(v8) or v10
		end

		return math.max(math.abs(v10), math.abs(v11))
	end

	local function fn25()
		local v6
		local v7

		if love.graphics.getCanvas then
			local prevCanvas = love.graphics.getCanvas()

			if type(prevCanvas) == "table" then
				prevCanvas = prevCanvas[1] or prevCanvas.canvas
			end

			if prevCanvas and prevCanvas.getDimensions then
				v6, v7 = prevCanvas:getDimensions()
			end
		end

		if not v6 or not v7 then
			v6, v7 = love.graphics.getDimensions()
		end

		return math.max(1, math.ceil(tonumber(v6) or 1)), math.max(1, math.ceil(tonumber(v7) or 1))
	end

	local function fn26()
		if not love.graphics.newCanvas or not love.graphics.getDimensions then
			return nil
		end

		local v6, v7 = fn25()

		if not v5 or v6 > v5:getWidth() or v7 > v5:getHeight() then
			local ok, res = pcall(love.graphics.newCanvas, v6, v7)

			if not ok or not res then
				return nil
			end

			res:setFilter("nearest", "nearest")

			if v5 then
				v5:release()
			end

			v5 = res
		end

		return v5, v6, v7
	end

	local function fn27(a1, line, a2, a3, a4, a5, a6, ...)
		love.graphics.setColor(fn21(a4))

		for i, item in ipairs(a5 or v1.offsets) do
			fn16(line, (a2 or 0) + (item[1] or 0), (a3 or 0) + (item[2] or 0), ...)

			if a1 and a1.shadowIncludesStroke then
				for j, item2 in ipairs(a6 or {}) do
					fn16(line, (a2 or 0) + (item[1] or 0) + (item2[1] or 0), (a3 or 0) + (item[2] or 0) + (item2[2] or 0), ...)
				end
			end
		end
	end

	local function fn28(a1, a2, a3, a4, a5, a6, a7, a8, ...)
		love.graphics.setColor(fn21(a6))

		for i, item in ipairs(a7 or v1.offsets) do
			fn19(a2, (a3 or 0) + (item[1] or 0), (a4 or 0) + (item[2] or 0), a5, ...)

			if a1 and a1.shadowIncludesStroke then
				for j, item2 in ipairs(a8 or {}) do
					fn19(a2, (a3 or 0) + (item[1] or 0) + (item2[1] or 0), (a4 or 0) + (item[2] or 0) + (item2[2] or 0), a5, ...)
				end
			end
		end
	end

	local function fn29(a1, line, a2, a3, prevA, a4, a5, a6, a7, ...)
		if not a1 or not a1.uniformAlpha or (prevA or 1) >= 0.999 then
			return false
		end

		local v6, v7, v8 = fn26()

		if not v6 then
			return false
		end

		local v9, v10, v11 = love.graphics.getColor()

		love.graphics.push("all")
		love.graphics.setCanvas(v6)
		love.graphics.clear(0, 0, 0, 0)

		v4 = true

		fn27(a1, line, a2, a3, a5, a4, a6, ...)

		for i, item in ipairs(a6 or {}) do
			love.graphics.setColor(0, 0, 0, a7 or 1)
			fn16(line, (a2 or 0) + (item[1] or 0), (a3 or 0) + (item[2] or 0), ...)
		end

		love.graphics.setColor(v9, v10, v11, 1)
		fn15(line, a2, a3, ...)

		v4 = false

		love.graphics.pop()
		love.graphics.push("all")
		love.graphics.origin()
		love.graphics.setColor(1, 1, 1, prevA or 1)
		love.graphics.draw(v6, 0, 0, 0, 1, 1, 0, 0, 0, 0)
		love.graphics.pop()

		return true
	end

	local function fn30(a1, a2, a3, a4, a5, prevA, a6, a7, a8, a9, ...)
		if not a1 or not a1.uniformAlpha or (prevA or 1) >= 0.999 then
			return false
		end

		local v6, v7, v8 = fn26()

		if not v6 then
			return false
		end

		local v9, v10, v11 = love.graphics.getColor()

		love.graphics.push("all")
		love.graphics.setCanvas(v6)
		love.graphics.clear(0, 0, 0, 0)

		v4 = true

		fn28(a1, a2, a3, a4, a5, a7, a6, a8, ...)

		for i, item in ipairs(a8 or {}) do
			love.graphics.setColor(0, 0, 0, a9 or 1)
			fn19(a2, (a3 or 0) + (item[1] or 0), (a4 or 0) + (item[2] or 0), a5, ...)
		end

		love.graphics.setColor(v9, v10, v11, 1)
		fn18(a2, a3, a4, a5, ...)

		v4 = false

		love.graphics.pop()
		love.graphics.push("all")
		love.graphics.origin()
		love.graphics.setColor(1, 1, 1, prevA or 1)
		love.graphics.draw(v6, 0, 0, 0, 1, 1, 0, 0, 0, 0)
		love.graphics.pop()

		return true
	end

	function love.graphics.print(line, a1, a2, ...)
		line = fn1(line)

		local v6 = fn20()

		if v6 then
			local prevR, prevG, prevB, prevA = love.graphics.getColor()
			local v7, v8, v9, v10 = fn22(v6, fn23(...))

			if fn29(v6, line, a1, a2, prevA, v7, v8, v9, v10, ...) then
				return
			end

			v4 = true

			fn27(v6, line, a1, a2, v8, v7, v9, ...)

			for i, item in ipairs(v9 or {}) do
				love.graphics.setColor(fn21(v10))
				fn16(line, (a1 or 0) + (item[1] or 0), (a2 or 0) + (item[2] or 0), ...)
			end

			love.graphics.setColor(prevR, prevG, prevB, prevA)

			v4 = false
		end

		return fn15(line, a1, a2, ...)
	end

	function love.graphics.printf(a1, a2, a3, a4, ...)
		a1 = fn1(a1)

		local v6 = fn20()

		if v6 then
			local prevR, prevG, prevB, prevA = love.graphics.getColor()
			local v7, v8, v9, v10 = fn22(v6, fn24(...))

			if fn30(v6, a1, a2, a3, a4, prevA, v7, v8, v9, v10, ...) then
				return
			end

			v4 = true

			fn28(v6, a1, a2, a3, a4, v8, v7, v9, ...)

			for i, item in ipairs(v9 or {}) do
				love.graphics.setColor(fn21(v10))
				fn19(a1, (a2 or 0) + (item[1] or 0), (a3 or 0) + (item[2] or 0), a4, ...)
			end

			love.graphics.setColor(prevR, prevG, prevB, prevA)

			v4 = false
		end

		return fn18(a1, a2, a3, a4, ...)
	end
end)()

function M.init()
	local v1 = {}

	v1.scale = 0.8
	v1.language = "ko"
	v1.windowIntegerScale = true
	v1.nudgeButtons = {
		reelAnimDurSec = 0.18,
		gapAboveSpin = 3,
		offsetY = 12,
		offsetX = 0,
		disabledDimMul = 0.72,
		pressAnimDurSec = 0.15,
		enabledPulse = {
			alphaMax = 0.2,
			alphaMin = 0.06,
			freqHz = 1.15,
			enabled = true,
			color = {
				1,
				1,
				1
			}
		}
	}
	v1.tutorial = {
		contentOffsetY = -9,
		contentOffsetX = 2,
		numberColor = {
			0.96,
			0.78,
			0.32
		},
		unitNameColor = {
			1,
			0.82,
			0.36
		},
		absorbColor = {
			0.78,
			0.63,
			0.9
		},
		traitColor = {
			0.62,
			0.86,
			0.66
		},
		unitFocus = {
			padY = 6,
			padX = 8
		},
		readyFocus = {
			padY = 6,
			padX = 6
		},
		firemanFocus = {
			offsetY = 5,
			pad = 6
		},
		titleImage = {
			scale = 1,
			offsetY = -10,
			offsetX = 0
		},
		bodyLines = {
			{
				offsetY = 37,
				offsetX = 0
			},
			{
				offsetY = 61,
				offsetX = 0
			},
			{
				offsetY = 77,
				offsetX = 0
			}
		},
		startPrompt = {
			offsetY = 102,
			offsetX = 0
		},
		welcomeSkip = {
			counterGapY = 2,
			counterScale = 1,
			lockedAlpha = 0.35,
			counterAlpha = 1
		},
		slotFocus = {
			extraH = 54,
			extraW = 64,
			offsetY = -24,
			offsetX = -20
		},
		slotTip = {
			iconScale = 1,
			textOffsetY = -1,
			textOffsetX = 0,
			gapX = -24,
			minH = 0,
			minW = 0,
			autoSize = true,
			padY = 8,
			padX = 8,
			offsetY = 24,
			iconOffsetY = 2,
			lineGap = 14
		},
		goldFocus = {
			y = 4,
			x = 242,
			w = 52,
			h = 22
		},
		goldTip = {
			gapY = 4,
			offsetY = 0,
			offsetX = 0
		},
		coreCounterFocus = {
			h = 44,
			w = 48,
			x = 164,
			y = -18,
			pad = 3
		},
		coreCounterTip = {
			gapY = 8,
			offsetY = 0,
			offsetX = 68
		},
		coreSelectTip = {
			y = 8,
			offsetY = 0,
			offsetX = 0
		},
		winTip = {
			textOffsetY = -1,
			unitOffsetY = 0,
			unitOffsetX = 0,
			unitGap = 8,
			padY = 8,
			padX = 8,
			offsetY = 48,
			offsetX = 42,
			lineGap = 14
		},
		continuePrompt = {
			offsetX = 0,
			offsetY = 0,
			gapY = 7
		},
		readyTip = {
			padY = 8,
			padX = 8,
			offsetY = 0,
			gapY = 8,
			offsetX = 0,
			textOffsetY = -1,
			lineGap = 14
		},
		positionTip = {
			topY = 12,
			padX = 8,
			offsetY = 0,
			offsetX = 0,
			padY = 8,
			textOffsetY = -1,
			lineGap = 14
		}
	}
	v1.imprintPanel = {
		slotGap = -1,
		slotH = 320,
		slotY = 96,
		slotX = 15,
		slotW = 180,
		slotBg = {
			offsetY = 11,
			offsetX = 4
		},
		emptyText = {
			offsetY = 7,
			offsetX = 70
		},
		lockedText = {
			offsetY = 7,
			offsetX = 70
		},
		iconOffset = {
			y = 14,
			x = 11
		},
		imprintName = {
			offsetY = 26,
			offsetX = 24
		},
		imprintDesc = {
			gapY = 8,
			offsetX = 18
		},
		text = {
			name = {
				y = 26,
				x = 24
			},
			absorbLv = {
				y = 65,
				x = 26,
				dyFromName = 2
			},
			faction = {
				scale = 1,
				hoverBrightAlpha = 0.22,
				hoverPad = 2,
				outline = true,
				dy = 3,
				dx = 0,
				gap = 8
			},
			infoIcon = {
				scale = 1,
				dy = 3,
				dx = 68,
				hoverBrightAlpha = 0.4
			},
			absorbLockIcon = {
				scale = 1,
				hoverBrightAlpha = 0.25,
				dy = 0,
				dx = 0,
				gap = 4
			}
		},
		randomOption = {
			y = 393,
			x = 34,
			tooltipOffsetY = 14,
			maxSlots = 5,
			size = 32,
			gap = 0,
			outlineColor = {
				0.08235294117647059,
				0.08235294117647059,
				0.10980392156862745,
				1
			}
		},
		skillFrame = {
			topOffsetPx = 24,
			scale = 1,
			rightInsetPx = 432,
			enabled = true,
			iconOffsetX = -2,
			tooltipOffsetY = 2,
			offsetY = 0,
			offsetX = 0,
			iconOffsetY = -1,
			iconInsetPx = 4
		},
		promotionBar = {
			height = 14,
			textScale = 0.8,
			textOffsetY = 12,
			textOffsetX = 2,
			starOffsetY = 0.5,
			starOffsetX = 0,
			offsetY = 12,
			offsetX = 10,
			previewWhiteMixMax = 1,
			previewPulseHz = 1.6,
			previewAlphaMax = 0.95,
			previewAlphaMin = 0,
			fillColor = {
				0.2,
				0.88,
				0.35,
				1
			},
			previewColor = {
				0.35,
				1,
				0.45,
				1
			},
			gridColor = {
				0.02,
				0.12,
				0.05,
				0.55
			},
			bgColor = {
				0.03,
				0.16,
				0.08,
				0.85
			},
			borderColor = {
				0.6,
				0.6,
				0.6,
				0.8
			},
			accentColor = {
				1,
				1,
				1,
				0.15
			},
			stoneQuestCards = {
				descColor = {
					0.325,
					0.275,
					0.216,
					1
				},
				descNumberColor = {
					0.66,
					0.33,
					0.04,
					1
				},
				descTermColor = {
					0.58,
					0.18,
					0.14,
					1
				},
				failedColor = {
					0.55,
					0.22,
					0.18,
					1
				},
				completeColor = {
					0.15,
					0.55,
					0.25,
					1
				},
				incompleteColor = {
					0.58,
					0.4,
					0.12,
					1
				},
				barBgColor = {
					0.62,
					0.58,
					0.45,
					0.65
				},
				grade = {
					y = 12,
					x = -10,
					scale = 2
				},
				infoIcon = {
					y = 12,
					x = 10,
					scale = 2
				},
				slotText = {
					y = 11,
					scale = 1,
					x = 0,
					letterSpacing = 4,
					color = {
						1,
						1,
						1,
						1
					}
				},
				hover = {
					liftPx = 6
				},
				{
					icon = {
						y = 27,
						x = 2
					},
					name = {
						y = -14,
						x = 2
					},
					desc = {
						y = 7,
						x = 0
					},
					bar = {
						y = 3,
						x = 3
					},
					progText = {
						y = 18,
						x = 3
					},
					grade = {
						y = -5,
						x = 4
					},
					infoIcon = {
						y = 60,
						x = 100
					},
					status = {
						y = 85,
						x = 3
					},
					slotText = {
						y = 11,
						x = 0
					}
				},
				{
					icon = {
						y = 27,
						x = 2
					},
					name = {
						y = -14,
						x = 2
					},
					desc = {
						y = 7,
						x = 0
					},
					bar = {
						y = 3,
						x = 3
					},
					progText = {
						y = 18,
						x = 3
					},
					grade = {
						y = -5,
						x = 4
					},
					infoIcon = {
						y = 12,
						x = 10
					},
					status = {
						y = 85,
						x = 3
					},
					slotText = {
						y = 11,
						x = 0
					}
				},
				{
					icon = {
						y = 27,
						x = 2
					},
					name = {
						y = -14,
						x = 2
					},
					desc = {
						y = 7,
						x = 0
					},
					bar = {
						y = 3,
						x = 3
					},
					progText = {
						y = 18,
						x = 3
					},
					grade = {
						y = -5,
						x = 4
					},
					infoIcon = {
						y = 12,
						x = 10
					},
					status = {
						y = 85,
						x = 3
					},
					slotText = {
						y = 11,
						x = 0
					}
				},
				lineSpacing = 7,
				progTextScale = 1,
				descW = 105,
				barH = 3,
				barW = 100,
				gapMul = 0.2,
				cardH = 320,
				cardW = 180
			},
			bloom = {
				softness = 2.8,
				layers = 18,
				expand = 10,
				enabled = true,
				pulseAmp = 0,
				pulseHz = 0,
				alpha = 0.06,
				color = {
					0.35,
					1,
					0.45,
					1
				}
			},
			textColor = {
				1,
				1,
				1,
				1
			}
		},
		preview = {
			offsetY = -5,
			offsetX = -125,
			gainBg = {
				offsetY = -10,
				offsetX = 0
			},
			gainLabel = {
				offsetY = 8,
				offsetX = -42
			},
			cancelBtn = {
				offsetY = 16,
				offsetX = 10
			},
			cancelBtnWhenConvert = {
				extraDown = 27
			},
			convertBtn = {
				offsetY = 36,
				offsetX = 0
			},
			convertLabel = {
				offsetY = -5,
				offsetX = 0
			},
			cancelLabel = {
				offsetY = 5.5,
				offsetX = 0
			}
		}
	}
	v1.cursor = {
		hotspotX = 4,
		hotspotY = 0
	}

	local function fn1()
		local v29 = FontResolver.resolve("src/data/font/Galmuri9W.fnt")

		if love.filesystem.getInfo(v29) then
			local v30 = tostring(v29):match("(%.%a+)$")
			local v31 = v30 and v30:lower() == ".fnt" and "bmfont" or "vector"

			return {
				priority = 0,
				path = v29,
				kind = v31
			}
		end

		local v32 = {
			"src/data/font",
			"data/font",
			"src/font",
			"font"
		}
		local v33 = {
			[".fnt"] = {
				kind = "bmfont",
				priority = 1
			},
			[".FNT"] = {
				kind = "bmfont",
				priority = 1
			},
			[".ttf"] = {
				kind = "vector",
				priority = 2
			},
			[".TTF"] = {
				kind = "vector",
				priority = 2
			},
			[".otf"] = {
				kind = "vector",
				priority = 3
			},
			[".OTF"] = {
				kind = "vector",
				priority = 3
			}
		}
		local seen = {}
		local v34

		local function fn7(a1, unit)
			if not unit then
				return
			end

			if not v34 or unit.priority < v34.priority or unit.priority == v34.priority and a1 < v34.path then
				v34 = {
					path = a1,
					kind = unit.kind,
					priority = unit.priority
				}
			end
		end

		local function fn8(a1)
			if seen[a1] then
				return
			end

			seen[a1] = true

			if not love.filesystem.getInfo(a1, "directory") then
				return
			end

			local dirItems = love.filesystem.getDirectoryItems(a1)

			table.sort(dirItems)

			for i2, dirItem in ipairs(dirItems) do
				local v35 = a1 .. "/" .. dirItem
				local fileInfo2 = love.filesystem.getInfo(v35)

				if fileInfo2 then
					if fileInfo2.type == "file" then
						local v36 = dirItem:match("(%.%a+)$")

						fn7(v35, v33[v36])
					elseif fileInfo2.type == "directory" then
						fn8(v35)
					end
				end
			end
		end

		for k, item3 in ipairs(v32) do
			fn8(item3)

			if v34 and v34.priority == 1 then
				break
			end
		end

		return v34
	end

	local function fn2(a1)
		if type(a1) ~= "string" or a1 == "" then
			return nil, "missing font path"
		end

		if a1:lower():match("%.ttf$") or a1:lower():match("%.otf$") then
			local font = love.graphics.newFont(a1, 10, s2)

			font:setFilter("nearest", "nearest")

			return font
		end

		local v29, v30 = love.filesystem.read(a1)

		if not v29 then
			return nil, v30
		end

		local list = {}

		for idx in v29:gmatch("([^\r\n]+)") do
			if not idx:match("^%s*#") then
				table.insert(list, idx)
			end
		end

		local joined = table.concat(list, "\n")

		if joined == "" then
			return nil, "empty font data"
		end

		if not joined:match("\n$") then
			joined = joined .. "\n"
		end

		local v31 = love.filesystem.newFileData(joined, a1)
		local font2 = love.graphics.newFont(v31)

		font2:setFilter("nearest", "nearest")

		return FontResolver.attachFallbacks(font2, a1)
	end

	local function fn3(a1, a2)
		if not love.filesystem.getInfo(s1) then
			return nil, "missing Chinese font"
		end

		local ok16, res16 = pcall(love.graphics.newFont, s1, a1 or 10, s2)

		if not ok16 or not res16 then
			return nil, tostring(res16 or "Chinese font load failed")
		end

		res16:setFilter("nearest", "nearest")

		if a2 and _G.registerChineseShadowFont then
			_G.registerChineseShadowFont(res16)
		end

		return res16
	end

	local v2 = fn1()

	v1.fontInfo = v2
	v1.fontPath = v2 and v2.path or nil
	v1.fontKind = v2 and v2.kind or "builtin"
	v1.fontScale = 1
	v1.fontTitleScale = 1

	local scale = math.max(1, math.floor(18 * v1.scale))
	local scale2 = math.max(1, math.floor(28 * v1.scale))

	v1.gameOver = {
		playTimeLabelY = 185,
		bestUnitLabelY = 150,
		waveY = 148,
		rightColRatio = 0.58,
		leftColRatio = 0.425,
		titleY = 105,
		windowOffsetY = -20,
		buttonGap = 14,
		buttonYOffset = -95,
		rewardYOffset = 30,
		rewardY = 320,
		rewardBlockOffsetX = -2,
		rewardIconOffsetY = -3,
		rewardIconOffsetX = 0,
		spriteOffsetY = -10,
		spriteOffsetX = 0,
		unitNameY = 237,
		sharedInfoY = 241,
		endlessCaptionY = 25,
		endlessTitleLift = 5,
		playTimeValueY = 205
	}

	if v2 and v2.kind == "bmfont" then
		local v3, v4, v5 = pcall(fn2, v2.path)

		if not v3 then
			v4 = nil
			v5 = tostring(v4 or "bitmap font load failure")
		end

		if not v4 or type(v4) == "function" or not v4.getHeight then
			v1.fontKind = "vector"
			v1.fontError = v5 or "unknown bitmap font load failure"
		else
			v1.font = v4
			v1.fontTitle = v4

			local v6 = math.max(1, v4:getHeight())

			local function fn4(scale5)
				if scale5 <= 0 then
					return 1
				end

				local v29 = scale5 / v6

				return (math.max(1, math.floor(v29 + 0.5)))
			end

			v1.fontScale = fn4(scale)
			v1.fontTitleScale = fn4(scale2)
			v1.fontBaseLineHeight = v6
		end
	end

	if not v1.font or not v1.fontTitle then
		local function fn5(scale5)
			local v29

			if v2 and v2.path then
				local path = tostring(v2.path):lower():find("arkpixel10%.ttf", 1) ~= nil
				local ok16, res16 = pcall(love.graphics.newFont, v2.path, scale5, path and s2 or "normal")

				if ok16 and res16 and type(res16) ~= "function" and res16.setFilter then
					v29 = res16
				end
			end

			v29 = v29 or love.graphics.newFont(scale5)

			if v2 and v2.path and tostring(v2.path):lower():find("arkpixel10%.ttf", 1) then
				v29:setFilter("nearest", "nearest")
			else
				v29:setFilter("linear", "linear")
			end

			return v29
		end

		v1.fontTitle = fn5(scale2)
		v1.font = fn5(scale)
	end

	v1.fontBattlefieldTitle = nil

	local v7 = FontResolver.resolve("src/data/font/Galmuri9W.fnt")

	if love.filesystem.getInfo(v7) then
		local ok, res = pcall(fn2, v7)

		if ok and res then
			v1.fontBattlefieldTitle = res
		end
	end

	v1.fontPauseTitle = v1.fontBattlefieldTitle or v1.fontTitle
	v1.fontStageSelectTitle = nil

	local v8 = FontResolver.resolve("src/data/font/Galmuri9W.fnt")

	if love.filesystem.getInfo(v8) then
		local ok2, res2 = pcall(fn2, v8)

		if ok2 and res2 then
			v1.fontStageSelectTitle = res2
		end
	end

	v1.fontStageSelectTitle = v1.fontStageSelectTitle or v1.fontTitle
	v1.fontClassCard = nil

	local v9 = FontResolver.resolve("src/data/font/Galmuri9W.fnt")

	if love.filesystem.getInfo(v9) then
		local ok3, res3 = pcall(fn2, v9)

		if ok3 and res3 then
			v1.fontClassCard = res3
		end
	end

	v1.fontClassCard = v1.fontClassCard or v1.font
	v1.fontGameOver = nil

	local v10 = FontResolver.resolve("src/data/font/Galmuri9WS.fnt")

	if love.filesystem.getInfo(v10) then
		local ok4, res4 = pcall(love.graphics.newFont, v10)

		if ok4 and res4 then
			res4:setFilter("nearest", "nearest")
			FontResolver.attachFallbacks(res4, v10)

			v1.fontGameOver = res4
		else
			local ok5, res5 = pcall(fn2, v10)

			if ok5 and res5 then
				v1.fontGameOver = res5
			end
		end
	end

	v1.fontGameOver = v1.fontGameOver or v1.font
	v1.fontAwakeningCard = v1.fontGameOver
	v1.mainMenuLogo = v1.mainMenuLogo or {
		targetY = 16,
		scale = 2.3,
		offsetY = -10,
		offsetX = 0
	}
	v1.mainMenuUpgradeButton = v1.mainMenuUpgradeButton or {
		iconScale = 1.5,
		paddingRight = 40,
		labelGapPx = 3,
		labelScale = 1.1,
		paddingBottom = 40,
		offsetX = -318,
		offsetY = 2,
		labelOffsetX = 0
	}
	v1.mainMenuDiscordButton = v1.mainMenuDiscordButton or {
		iconScale = 1.5,
		paddingBottom = 40,
		labelGapPx = 3,
		labelScale = 1.1,
		offsetX = 0,
		paddingLeft = 26,
		offsetY = 2,
		labelOffsetX = 0
	}
	v1.mainMenuCollectionButton = v1.mainMenuCollectionButton or {
		iconScale = 1.5,
		gapFromUpgradePx = 28,
		labelGapPx = 3,
		labelScale = 1.1,
		offsetY = 0,
		lockedHintTextOffsetY = -1,
		lockedHintPadPx = 6,
		lockedHintScale = 0.95,
		lockedHintGapPx = 8,
		offsetX = 142,
		labelOffsetX = 0
	}
	v1.mainMenuAchievementButton = v1.mainMenuAchievementButton or {
		iconScale = 1.5,
		offsetY = 0,
		labelGapPx = 3,
		labelScale = 1.1,
		gapFromCollectionPx = 28,
		lockedHintTextOffsetY = -2,
		lockedHintPadPx = 6,
		lockedHintScale = 0.95,
		lockedHintGapPx = 8,
		offsetX = -14,
		labelOffsetX = 0
	}
	v1.mainMenuBackground = v1.mainMenuBackground or {
		mainlayers2ScrollSpeed = 10,
		mainlayers1ScrollSpeed = 5,
		goblinsFrameDur = 0.15,
		unitsFrameDur = 0.26
	}
	v1.stageSelectOverlay = v1.stageSelectOverlay or {
		title = {
			enabled = true,
			offsetY = -37,
			offsetX = 0,
			yFrac = 0.18,
			spriteScale = 1.15
		}
	}
	v1.stageSelectOverlay.stageCards = v1.stageSelectOverlay.stageCards or {
		enabled = true,
		offsetY = -63,
		gapPx = 12,
		offsetX = 0
	}
	v1.stageSelectOverlay.stage1Title = v1.stageSelectOverlay.stage1Title or {
		scale = 1.15,
		offsetY = -4,
		offsetX = 0,
		enabled = true,
		text = "menu_stage_1_title",
		yPx = 194
	}
	v1.stageSelectOverlay.stage2Title = v1.stageSelectOverlay.stage2Title or {
		scale = 1.15,
		offsetY = -4,
		offsetX = 0,
		enabled = true,
		text = "menu_stage_name_2",
		yPx = 194
	}
	v1.stageSelectOverlay.stage3Title = v1.stageSelectOverlay.stage3Title or {
		scale = 1.15,
		offsetY = -4,
		offsetX = 0,
		enabled = true,
		text = "menu_stage_name_3",
		yPx = 194
	}
	v1.stageSelectOverlay.stage4Title = v1.stageSelectOverlay.stage4Title or {
		scale = 1.15,
		offsetY = -4,
		offsetX = 0,
		enabled = true,
		text = "menu_stage_name_4",
		yPx = 194
	}
	v1.stageSelectOverlay.stageNames = {
		"STAGE 1",
		"Deep Cave",
		"Wasteland",
		"Lost Ruins",
		"Crimson Hell",
		"Split Space"
	}
	v1.stageSelectOverlay.difficultyTitle = v1.stageSelectOverlay.difficultyTitle or {
		startY = -80,
		overshoot = 5,
		targetY = 25,
		outDur = 0.48,
		totalDur = 0.72
	}
	v1.stageSelectOverlay.difficultySelect = v1.stageSelectOverlay.difficultySelect or {
		offsetY = -60,
		scale = 1,
		gapPx = 35,
		offsetX = 0,
		enabled = true
	}
	v1.stageSelectOverlay.runSaveSlot = v1.stageSelectOverlay.runSaveSlot or {
		appearSpeed = 1.6,
		appearAfterHardProgress = 0.18,
		waveTextOffsetX = -2,
		stageTextOffsetX = -11,
		infoTextOffsetY = -10,
		infoTextScale = 1.15,
		titleSpriteOffsetY = -12,
		titleSpriteOffsetX = 30,
		titleSpriteScale = 1.5,
		bottomMargin = 42,
		scale = 2.3,
		offsetX = 0,
		titleCenterYFrac = 0.31,
		subtitleCenterYFrac = 0.67,
		offsetY = 0,
		textRightFrac = 0.945,
		textLeftFrac = 0.245,
		difficultyTextColors = {
			easy = {
				0.5607843137254902,
				0.8117647058823529,
				0.5294117647058824,
				1
			},
			normal = {
				0.9098039215686274,
				0.7843137254901961,
				0.4588235294117647,
				1
			},
			hard = {
				0.9098039215686274,
				0.47058823529411764,
				0.47058823529411764,
				1
			}
		}
	}
	v1.fontCoin = nil
	v1.fontCoinScale = 1

	local v11 = FontResolver.resolve("src/data/font/Galmuri7W.fnt")

	if love.filesystem.getInfo(v11) then
		local ok6, res6 = pcall(fn2, v11)

		if ok6 and res6 then
			v1.fontCoin = res6

			local v12 = math.max(1, res6:getHeight())
			local v13 = 8

			v1.fontCoinScale = v13 / v12
		end
	end

	v1.fontJackpot = nil
	v1.fontJackpotScale = 1

	local v14 = FontResolver.resolve("src/data/font/Galmuri7W.fnt")

	if love.filesystem.getInfo(v14) then
		local ok7, res7 = pcall(fn2, v14)

		if ok7 and res7 then
			v1.fontJackpot = res7

			local v15 = math.max(1, res7:getHeight())
			local scale3 = math.max(8, math.floor(14 * v1.scale)) / v15
			local v16 = math.max(1, math.floor(scale3 + 0.5))

			v1.fontJackpotScale = v16
		end
	end

	v1.fontShopTitle = nil
	v1.fontShopTitleScale = 1

	local v17 = {
		FontResolver.resolve("src/data/font/Galmuri7WS.fnt"),
		FontResolver.resolve("src/data/font/Galmuri7W.fnt")
	}
	local v18

	for i, item in ipairs(v17) do
		if love.filesystem.getInfo(item) then
			local ok8, res8 = pcall(fn2, item)

			if ok8 and res8 then
				v1.fontShopTitle = res8

				local v19 = math.max(1, res8:getHeight())
				local scale4 = math.max(8, math.floor(12 * v1.scale)) / v19
				local v20 = math.max(1, math.floor(scale4 + 0.5))

				v1.fontShopTitleScale = v20
				v18 = true

				break
			end
		end
	end

	if not v18 then
		v1.fontShopTitle = v1.fontTitle or v1.font
		v1.fontShopTitleScale = 1
	end

	v1.jackpotBanner = {
		fadeOutSec = 0.5,
		fadeInSec = 0.2,
		holdSec = 4,
		offsetY = -25,
		offsetX = -20,
		shadow = {
			dy = 1,
			dx = 1,
			color = {
				0,
				0,
				0,
				0.55
			}
		},
		outline = {
			radiusPx = 2,
			color = {
				0.20392156862745098,
				0.15294117647058825,
				0.18823529411764706,
				1
			}
		},
		color = {
			1,
			1,
			1,
			1
		},
		wave = {
			freqHz = 4,
			phaseShift = 0.45,
			restDurSec = 0,
			bounceDurSec = 0.26,
			perCharDelaySec = 0.08,
			ampPx = 8
		},
		shake = {
			quantize = true,
			freqHz = 2.2,
			enabled = false,
			ampPx = 1.5,
			pixelStep = 1
		},
		scalePulse = {
			duty = 1.58,
			step = 3,
			minMul = 1.5,
			freqHz = 1,
			amp = 0.8,
			smooth = true,
			phase = 0,
			enabled = true
		},
		machineShake = {
			quantize = true,
			freqHz = 2.8,
			enabled = true,
			ampPx = 3,
			pixelStep = 1
		},
		foil = {
			specular = 0.1,
			scale = 1.6,
			angleDeg = 12,
			cycleSec = 4,
			alpha = 0.6,
			mixBP = 0.85,
			saturation = 2,
			colorGain = 1,
			fresnelPow = 2,
			grain = {
				amp = 0.12,
				scale = 85
			},
			film = {
				amp = 0.1,
				freq = 0.8
			}
		}
	}
	v1.margin = math.floor(16 * v1.scale)
	v1.slot = {
		rows = 3,
		scale = 0.58,
		cellSize = 0,
		bgAnimX = 0,
		gutter = 0,
		winOutlinePixelMul = 2,
		cols = 3,
		bgAnimY = 0,
		ropeOffsetY = -32,
		stickyOffsetY = 14,
		bgOffsetY = -14,
		bgOffsetX = -21,
		rightmostColOffsetPx = -1,
		lockSpin = true,
		title = "slots",
		panelPad = math.floor(10 * v1.scale),
		spinShake = {
			freqA = 1,
			phaseB = 0.8,
			mixA = 0.7,
			freqB = 1.6,
			ampPx = 4
		},
		spinImpact = {
			ampPx = 3.6,
			dur = 0.18
		},
		winPulse = {
			amp = 0.12
		},
		winSymbolWobble = {
			quantize = true,
			freq = 5,
			ampPx = 3,
			decay = true
		},
		lineHitSquash = {
			dur = 0.4,
			anchorOffsetX = 0,
			startIndex = 1,
			amp = 0.04,
			anchorOffsetY = 0,
			ampByLine = {
				0.55,
				0.75,
				1,
				1.5,
				2
			},
			shake = {
				freq = 5,
				dur = 0.4,
				ampPx = 2,
				axis = "xy",
				byLine = {
					0.55,
					0.75,
					1,
					1.4,
					1.8
				}
			},
			screenShake = {
				freq = 22,
				dur = 0.3,
				ampPx = 0.7,
				axis = "xy",
				byLine = {
					0.5,
					0.7,
					1,
					1.25,
					1.5
				}
			}
		},
		spinPressFX = {
			emulateLineIndex = 3,
			squash = {
				ampMul = 0.6,
				durMul = 1
			},
			jitter = {
				ampMul = 0.8,
				freqMul = 1,
				durMul = 0.8
			},
			screenShake = {
				ampMul = 1.3,
				freqMul = 1,
				durMul = 1
			}
		}
	}
	v1.slot.cellSize = math.floor(96 * v1.scale * v1.slot.scale)
	v1.slot.gutter = math.floor(6 * v1.scale * v1.slot.scale)
	v1.colors = Constants.colors
	v1.virtual = Constants.virtual
	v1.virtualBase = {
		W = v1.virtual.W,
		H = v1.virtual.H
	}
	v1.coreBackground = {
		riseDur = 1,
		startU = 0.5,
		startPhase = "drop"
	}
	v1.coreBackgroundNumber = {
		startDelay = 0.9,
		fromX = -32,
		startAfter = "rise",
		slideDur = 0.7
	}
	v1.coreCountDisplay = {
		y = 330,
		scale = 1,
		align = "left",
		x = 179,
		max = 8,
		color = {
			1,
			1,
			1,
			1
		}
	}
	v1.monster = {
		headLaugh = {
			freq = 2,
			dur = 1.2,
			ampPx = 3
		},
		headIdle = {
			ampPx = 1,
			freq = 0.5
		},
		oddsAttention = {
			pulseHz = 2.4,
			alphaThreshold = 0.01,
			bounceDecay = 2.2,
			bounceHz = 3.6,
			bouncePx = 3,
			glowAlpha = 0.18,
			outlineRadiusPx = 3,
			fadeOut = 0.45,
			fadeIn = 0.12,
			duration = 2.8,
			outlineColor = {
				1,
				0.78,
				0.28,
				1
			},
			glowColor = {
				1,
				0.68,
				0.18
			}
		},
		eyesShine = {
			scaleTo = 1.6,
			scaleFrom = 0.1,
			enabled = true,
			dur = 0.45,
			fadeIn = 0.25,
			left = {
				y = 24,
				x = 101
			},
			right = {
				y = 24,
				x = 78
			},
			pulse = {
				amp = 0.32,
				freq = 1.8,
				minScale = 1.1,
				maxScale = 1.6
			}
		}
	}
	v1.judgementSky = {
		strengthMul = 0.85,
		enabled = true,
		previewAlways = false,
		blueCut = 0.45,
		mixKeep = 0.15,
		dark = {
			0.32,
			0.1,
			0.12
		},
		mid = {
			0.6,
			0.22,
			0.24
		},
		light = {
			0.85,
			0.45,
			0.45
		}
	}
	v1.battle = {
		glowRadiusOutSec = 0.5,
		glowRadiusInSec = 0.5,
		glowFadeOutSec = 0.5,
		glowPulseHz = 1.2,
		glowFadeInSec = 0.5,
		hpbarGap = 5,
		gradeGlazeAlpha = 0,
		hitFlashMaxAlpha = 0.85,
		hitFlashDur = 0.16,
		rangeEllipseYScale = 0.4,
		allySize32 = 64,
		enemyScale = 2,
		unitScale = 2,
		rosterScale = 1.8,
		enemyDetectXFrac = 0.8,
		suddenDeathWipeoutDelay = 2.5,
		judgementEnemySpawnDelay = 0,
		enemySpawnDelay = 1,
		stage6PlanetIdle = {
			phase = -0.25,
			cycleSec = 8,
			amplitudePx = 1
		},
		hitShake = {
			ampPx = 4,
			dur = 0.18
		},
		hitSquash = {
			amt = 0.08,
			dur = 0.18
		},
		animDesync = {
			attackOffsetMax = 0.12
		},
		shadow = {
			heightRatio = 0.3,
			maxWidthPx = 30,
			minWidthPx = 11,
			widthMul = 0.78,
			cavalryOffsetXPx = -2,
			dyingStrength = 0.35,
			strength = 0.9,
			yOffsetPx = 4,
			maxHeightPx = 10,
			minHeightPx = 6
		},
		aura = {
			xScaleMul = 2.2,
			alpha = 0.45,
			enabled = false,
			yScaleMul = 1.3,
			color = {
				0.55,
				0.8,
				1
			}
		},
		darkHarvestColor = {
			0.7,
			0.4,
			1
		},
		primeStrengthBeam = {
			preciseAlphaThresh = 0.15,
			widthEdgePadPx = 10,
			debugWidth = false,
			preciseWidth = true,
			sparkDirection = "up",
			sparkCount = 4,
			enableSparks = true,
			additiveBlend = true,
			minOpaqueRunY = 6,
			opaqueAlphaThresh = 0.2,
			useOpaqueWidth = true,
			widthPaddingPx = 0,
			widthScale = 1,
			lengthFactor = 0.65,
			alphaTop = 0,
			alphaBottom = 0.65,
			color = {
				1,
				0.45,
				0.2
			},
			sparkColor = {
				1,
				0.55,
				0.25
			}
		},
		jackpotRainbow = {
			angleDeg = 30,
			scale = 2,
			speed = 1.45,
			alpha = 0.18
		},
		jackpotFoil = {
			specular = 0.15,
			scale = 3,
			angleDeg = 20,
			cycleSec = 1.6,
			alpha = 0.22,
			mixBP = 0.72,
			saturation = 2.8,
			colorGain = 1.1,
			fresnelPow = 2,
			grain = {
				amp = 0.08,
				scale = 2.2
			},
			film = {
				amp = 0.06,
				freq = 2
			}
		},
		legendaryFoil = {
			specular = 0.35,
			scale = 2.5,
			angleDeg = 20,
			cycleSec = 2,
			alpha = 0.15,
			mixBP = 0.55,
			saturation = 0.9,
			colorGain = 1,
			fresnelPow = 2.5,
			grain = {
				amp = 0.2,
				scale = 3
			},
			film = {
				amp = 0.25,
				freq = 2
			},
			pulse = {
				hz = 0.3,
				amp = 0.05,
				minMul = 0.6,
				sharpness = 0.3
			}
		},
		moonRise = {
			extraStartPx = -10,
			finalLiftPx = 10,
			sunDropPx = 120,
			strengthEase = "linear",
			riseSpanPx = 80
		},
		readyIcon = {
			padY = 30,
			padX = 8,
			cooldown = 0.6,
			anchor = "bottom-right",
			dpsWindowGap = 0
		},
		heartIcon = {
			padY = 30,
			padX = 30,
			hpScaleSub = 1,
			anchor = "top-left"
		},
		absorbJitter = {
			flashTriThreshold = 0.9,
			flashAmpPx = 0,
			peakThreshold = 0.94,
			ampPx = 1,
			axis = "x",
			flashWindow = {
				0.4,
				0.6
			}
		},
		absorb = {
			glowAlpha = 0.9,
			glowPulseHz = 0.6,
			outlineAlphaThreshold = 0.01,
			innerTintAlpha = 0.25,
			glowFalloff = 1,
			glowMaxRadiusPx = 15,
			borderColor = {
				0.525,
				0.294,
				0.757,
				1
			}
		},
		enemyOffscreenSpawn = {
			enabled = true,
			variancePx = 24,
			offsetPx = 30
		}
	}
	v1.battle.warlordEffectOffset = {
		y = 15,
		x = 0
	}
	v1.tooltip = v1.tooltip or {}
	v1.tooltip.iconFoil = {
		specular = 0.04,
		scale = 0.5,
		angleDeg = 20,
		cycleSec = 3.2,
		alpha = 0.7,
		mixBP = 0.72,
		saturation = 1.35,
		colorGain = 1.35,
		fresnelPow = 2,
		grain = {
			amp = 0.04,
			scale = 2
		},
		film = {
			amp = 0.1,
			freq = 2
		}
	}
	v1.tooltipCfg = {
		iconFoil = v1.tooltip.iconFoil
	}
	v1.tooltip.cornerRadiusPx = v1.tooltip.cornerRadiusPx or 6
	v1.suddenDeathAlert = v1.suddenDeathAlert or {}
	v1.suddenDeathAlert.enabled = v1.suddenDeathAlert.enabled ~= false
	v1.suddenDeathAlert.spring = v1.suddenDeathAlert.spring or v1.infoOverlay and v1.infoOverlay.spring or {
		k = 90,
		maxVel = 2000,
		damping = 14
	}
	v1.suddenDeathAlert.visibleY = v1.suddenDeathAlert.visibleY ~= nil and v1.suddenDeathAlert.visibleY or v1.infoOverlay and v1.infoOverlay.visibleY or 0
	v1.suddenDeathAlert.hiddenY = v1.suddenDeathAlert.hiddenY ~= nil and v1.suddenDeathAlert.hiddenY or v1.infoOverlay and v1.infoOverlay.hiddenY or -(v1.virtual and v1.virtual.H or 128)
	v1.suddenDeathAlert.holdSec = v1.suddenDeathAlert.holdSec or 4
	v1.suddenDeathAlert.ropeEnabled = v1.suddenDeathAlert.ropeEnabled ~= false
	v1.suddenDeathAlert.ropeYOffsetPx = v1.suddenDeathAlert.ropeYOffsetPx ~= nil and v1.suddenDeathAlert.ropeYOffsetPx or (v1.infoOverlay and v1.infoOverlay.ropeYOffsetPx or 0) - 10
	v1.suddenDeathAlert.text = v1.suddenDeathAlert.text or {}
	v1.suddenDeathAlert.text.scale = v1.suddenDeathAlert.text.scale or 1
	v1.suddenDeathAlert.text.integerScale = v1.suddenDeathAlert.text.integerScale ~= false
	v1.suddenDeathAlert.text.titleX = v1.suddenDeathAlert.text.titleX or 474
	v1.suddenDeathAlert.text.titleY = v1.suddenDeathAlert.text.titleY or 68
	v1.suddenDeathAlert.text.colors = v1.suddenDeathAlert.text.colors or {
		base = {
			0.95,
			0.95,
			0.97,
			1
		},
		judge = {
			0.98,
			0.84,
			0.55,
			1
		},
		boss = {
			0.96,
			0.58,
			0.64,
			1
		},
		numberBlink = {
			0.95,
			0.22,
			0.26,
			1
		},
		powerGap = {
			0.62,
			0.88,
			0.8,
			1
		}
	}
	v1.suddenDeathAlert.text.titleNumberBlink = v1.suddenDeathAlert.text.titleNumberBlink or {
		enabled = true,
		square = true,
		freqHz = 3
	}
	v1.suddenDeathAlert.text.dangerX = v1.suddenDeathAlert.text.dangerX or 474
	v1.suddenDeathAlert.text.dangerY = v1.suddenDeathAlert.text.dangerY or 92
	v1.suddenDeathAlert.text.dangerLabelYOffsetPx = v1.suddenDeathAlert.text.dangerLabelYOffsetPx or -2
	v1.suddenDeathAlert.text.titleXOffsetEn = v1.suddenDeathAlert.text.titleXOffsetEn or -2
	v1.suddenDeathAlert.text.dangerXOffsetEn = v1.suddenDeathAlert.text.dangerXOffsetEn or -4
	v1.suddenDeathAlert.text.iconStartGapPx = v1.suddenDeathAlert.text.iconStartGapPx or 4
	v1.suddenDeathAlert.text.iconScale = v1.suddenDeathAlert.text.iconScale or 1
	v1.suddenDeathAlert.text.iconGapPx = v1.suddenDeathAlert.text.iconGapPx or 2
	v1.judgementCountdownText = v1.judgementCountdownText or v1.judgementWavesLeftHud or {}
	v1.judgementCountdownText.enabled = v1.judgementCountdownText.enabled ~= false
	v1.judgementCountdownText.x = v1.judgementCountdownText.x ~= nil and v1.judgementCountdownText.x or 472
	v1.judgementCountdownText.y = v1.judgementCountdownText.y ~= nil and v1.judgementCountdownText.y or 10
	v1.judgementCountdownText.maxW = v1.judgementCountdownText.maxW or 76
	v1.judgementCountdownText.scale = v1.judgementCountdownText.scale or 1
	v1.judgementCountdownText.integerScale = v1.judgementCountdownText.integerScale ~= false
	v1.judgementCountdownText.iconScale = v1.judgementCountdownText.iconScale or 1
	v1.judgementCountdownText.iconGapPx = v1.judgementCountdownText.iconGapPx ~= nil and v1.judgementCountdownText.iconGapPx or 2
	v1.judgementCountdownText.inWaveIconGapPx = v1.judgementCountdownText.inWaveIconGapPx ~= nil and v1.judgementCountdownText.inWaveIconGapPx or 6
	v1.judgementCountdownText.colors = v1.judgementCountdownText.colors or {
		base = {
			0.95,
			0.95,
			0.97,
			1
		},
		judge = {
			0.98,
			0.84,
			0.55,
			1
		},
		numberBlink = {
			0.95,
			0.22,
			0.26,
			1
		}
	}
	v1.judgementCountdownText.blink = v1.judgementCountdownText.blink or {
		freqHz = 3,
		max = 2,
		min = 1,
		enabled = true,
		square = true
	}
	v1.tooltip.padPx = v1.tooltip.padPx or math.floor(6 * v1.scale)
	v1.unitSpawnBanner = v1.unitSpawnBanner or {
		offsetY = 60,
		scale = 1,
		textOffsetX = 0,
		anchor = "battlefield_top",
		durationSec = 4.4,
		singleLine = false,
		text2Scale = 0.9,
		text1Scale = 1,
		y = 16,
		x = 16,
		gapPx = 6,
		offsetX = 0,
		fadeInSec = 0.2,
		textOffsetY = 1,
		fadeOutSec = 0.9
	}
	v1.victorySprite = v1.victorySprite or {
		dur = 3,
		scale = 2,
		offsetY = 100,
		offsetX = 0
	}
	v1.defeatSprite = v1.defeatSprite or {
		dur = 3,
		scale = 2,
		offsetY = 100,
		offsetX = 0
	}
	v1.upgrade = v1.upgrade or {}
	v1.upgrade.tooltip = {
		nameOffsetY = 0,
		costTextOffsetY = -1,
		costOffsetY = 0,
		statOffsetY = 0.7,
		descOffsetY = 0
	}
	v1.classCard = {
		nameOffsetY = -11.5,
		titleOffsetY = 6,
		middleCardNudgeX = 2,
		randomOptionIconOffsetX = -55,
		randomOptionIconOffsetY = 158,
		randomOptionTooltipOffsetY = 2.5,
		randomOptionTooltipWidth = 120,
		iconOffsetY = -40,
		classSkillTooltipOffsetY = 8,
		classSkillTooltipWidth = 160,
		statOffsetX = 3,
		gapMul = 0.2,
		titleOffsetX = 8,
		descTextOffsetX = 5,
		descSidePadPx = -2,
		descLineSpacing = 1.45,
		randomOptionIconSizePx = 32,
		leftCardNudgeX = 2,
		rightCardNudgeX = 3,
		statOffsetY = 13,
		descOffsetY = 14,
		font = v1.fontClassCard,
		appear = {
			dur = 0.4,
			delay = 0.4,
			offsetPx = 24
		},
		overlayMask = {
			holeFracW = 0.053,
			padPx = 0,
			holeFracH = 0.075
		},
		hover = {
			leaveExpandPx = 2,
			insetEnterPx = 6,
			liftPx = 6
		},
		press = {
			dur = 0.12,
			scale = 0.94
		},
		resolve = {
			targetOffsetY = 0,
			targetOffsetX = 0,
			settleScale = 0.95,
			slamMaxScale = 1.3,
			slamMinScale = 0.75,
			preScaleAdd = 0.28,
			moveDur = 0.35,
			outTotalMul = 0.45,
			outDurMul = 0.45
		},
		tooltip = {
			followOffsetY = -4,
			followOffsetX = 9,
			gap = 6
		},
		statLabelColor = {
			0.33,
			0.28,
			0.22,
			1
		},
		statValueColor = {
			0.1,
			0.1,
			0.1,
			1
		},
		statDeltaColor = {
			0.08,
			0.55,
			0.22,
			1
		},
		skillFrame = {
			topOffsetPx = 20,
			hoverLerpIn = 28,
			hoverShiftLeftPx = 4,
			rightInsetPx = -40,
			enabled = true,
			scale = 1,
			hoverLerpOut = 20,
			iconOffsetX = -2,
			offsetY = 0,
			offsetX = 0,
			iconOffsetY = -1,
			iconInsetPx = 4
		}
	}
	v1.classTitleText = {
		offsetY = -6.5,
		align = "center",
		text = "클래스 전직",
		baselineShiftPx = 0,
		offsetX = 0,
		maxWidthPadPx = 8,
		insetPx = 0,
		color = {
			1,
			1,
			1,
			1
		},
		outline = {
			thicknessPx = 1,
			passes = 4,
			diagonal = false,
			color = {
				0,
				0,
				0,
				1
			}
		}
	}
	v1.heartNumber = {
		align = "center",
		useFont = true,
		targetH = 8,
		offsetY = -69,
		offsetX = -258,
		integerScale = true,
		x = math.floor(v1.virtual.W * 0.9),
		y = math.floor(v1.virtual.H * 0.22),
		color = {
			1,
			0.5215686275,
			0.5215686275,
			1
		}
	}
	v1.heartShake = {
		freq = 20,
		dur = 0.22,
		ampPx = 2
	}
	v1.heartIdle = {
		ampPx = 2,
		freq = 0.6
	}
	v1.heartOverlay = {
		xOffsetPx = 0,
		yOffsetPx = -14
	}
	v1.moneyDisplay = {
		enabled = false,
		align = "right",
		offsetY = -24,
		offsetX = -50
	}
	v1.goldDisplay = {
		y = 10,
		x = 288,
		align = "right",
		scale = 1,
		enabled = true,
		integerScale = true,
		color = {
			0.8431372549,
			0.7058823529,
			0.4156862745,
			1
		}
	}
	v1.itemInventory = {
		panel = {
			offsetY = -55,
			scale = 1,
			anchor = "battlefield-bottom-left",
			hoverOutRate = 10,
			hoverInRate = 12,
			hoverUpOnCooldownPx = 4,
			hoverDownPx = 3,
			gapX = 0,
			dropDur = 0.7,
			dropEndOffsetPx = 0,
			dropStartOffsetPx = -50,
			cooltimeOffsetY = 13,
			shadowOffsetY = 4,
			shadowOffsetX = 0,
			offsetX = 5,
			clickPop = {
				downDurSec = 0.16,
				upDurSec = 0.16,
				upPx = 10
			},
			cooldown = {
				progressAlpha = 0.35,
				durSec = 3,
				alpha = 0.45,
				color = {
					0,
					0,
					0,
					1
				},
				progressColor = {
					0,
					0,
					0,
					1
				}
			},
			shadow = {
				greyoutBrightness = 0.7
			}
		},
		icon = {
			center = true,
			scale = 1,
			offsetY = 13,
			offsetX = 0
		}
	}
	v1.spinCountDisplay = {
		align = "right",
		targetH = 8,
		offsetY = -24,
		offsetX = 28
	}
	v1.spinPriceDisplay = {
		align = "center",
		targetH = 8,
		offsetY = -191,
		offsetX = -21
	}
	v1.slotBookIcon = {
		tooltipOffsetX = 0,
		scale = 1,
		enabled = true,
		tooltipOffsetY = -5,
		outlineRadiusPx = 3,
		offsetY = -2,
		offsetX = -61,
		tooltipPadTopPx = math.floor(3 * v1.scale),
		tooltipPadBottomPx = math.floor(3 * v1.scale),
		tooltipPadLeftPx = math.floor(3 * v1.scale),
		tooltipPadRightPx = math.floor(3 * v1.scale),
		tooltipGapPx = math.floor(6 * v1.scale),
		tooltipRowGapPx = math.floor(6 * v1.scale),
		tooltipIconGapPx = math.floor(8 * v1.scale)
	}
	v1.spinstick = {
		hitOffsetY = -15,
		hitOffsetX = -3,
		offsetY = 6,
		offsetX = -40,
		hitExpandPx = 2,
		hitExpandY = -26,
		animSpeedSecPerFrame = 0.08
	}
	v1.sandboxNextLines = {
		offsetY = 160,
		offsetX = 0,
		labelDY = math.floor(6 * v1.scale)
	}
	v1.sandboxJungsu = {
		offsetY = -70,
		offsetX = 10
	}
	v1.sandboxCoreEquip = {
		offsetY = 8,
		offsetX = 0,
		btnW = math.floor(14 * v1.scale),
		btnH = math.floor(10 * v1.scale),
		gap = math.floor(4 * v1.scale),
		equipW = math.floor(40 * v1.scale),
		equipH = math.floor(12 * v1.scale),
		labelDY = math.floor(6 * v1.scale)
	}
	v1.fireman = {
		offsetX = 16,
		offsetY = -200,
		scaleStep = 2,
		anchor = "battlefield-bottom-left"
	}
	v1.dpsButton = {
		scaleStep = 1,
		shadowOffsetX = 0,
		outlineThreshold = 0.5,
		followFiremanY = true,
		alignRight = true,
		panelLeftX = 493,
		attachToWindow = true,
		pressDur = 0.12,
		shadowOffsetY = 0,
		offsetY = 0,
		offsetX = 6.5,
		outlineRadiusPx = 2,
		hover = true,
		outlineColor = {
			0.9294117647058824,
			0.9019607843137255,
			0.9529411764705882,
			1
		}
	}
	v1.synergyButton = {
		scaleStep = 1,
		gapY = 4,
		outlineThreshold = 0.5,
		followFiremanY = true,
		alignRight = true,
		panelLeftX = 493,
		attachToWindow = true,
		pressDur = 0.12,
		outlineRadiusPx = 2,
		offsetY = -6,
		offsetX = 6.5,
		hover = true,
		outlineColor = {
			0.9294117647058824,
			0.9019607843137255,
			0.9529411764705882,
			1
		}
	}
	v1.fastForwardButton = {
		pressDur = 0.1,
		offsetY = 18,
		offsetX = -8
	}
	v1.dpsWindow = {
		slideDur = 0.52,
		alpha = 1,
		offsetY = 0,
		offsetX = 0,
		ease = "outCubic",
		title = {
			scale = 1.5,
			barH = 24,
			y = 19,
			x = 510,
			highRes = true,
			barY = 16,
			textKey = "dps_window_title",
			text = "지난 전투 피해량",
			color = {
				1,
				0.9,
				0.5,
				1
			}
		},
		emptyText = {
			y = 126,
			x = 573,
			highRes = true,
			textKey = "dps_window_empty",
			text = "전투 기록 없음"
		},
		tabs = {
			w = 28,
			x = 512,
			gap = 2
		},
		slotList = {
			damageBarOffsetY = 15,
			damageBarH = 6,
			damageBarW = 88,
			damageBarX = 32,
			wheelW = 131,
			scrollSpeed = 18,
			viewH = 172,
			scale = 2,
			portraitY = 6,
			portraitScale = 2,
			gap = -2,
			orderFollowSpeed = 8,
			barFollowSpeed = 9,
			countUpDur = 0.65,
			scrollbarH = 172,
			scrollbarW = 2,
			scrollbarY = 48,
			scrollbarX = 634,
			y = 48,
			x = 507,
			portraitX = 6,
			damageTextOffsetY = 12,
			damageTextOffsetX = 0,
			damageBarShadowLeftPx = 2.3,
			damageBarShadowBottomPx = 2.3,
			gradePalette = {
				enabled = true,
				threshold = 0.05,
				source = {
					{
						0.3843137254901961,
						0.3333333333333333,
						0.396078431372549
					},
					{
						0.1803921568627451,
						0.13333333333333333,
						0.1843137254901961
					},
					{
						0.24313725490196078,
						0.20784313725490197,
						0.27450980392156865
					}
				},
				special = {
					swaps = {
						{
							to = {
								0.6509803921568628,
								0.37254901960784315,
								0.6039215686274509
							}
						},
						{
							to = {
								0.25882352941176473,
								0.13333333333333333,
								0.23529411764705882
							}
						},
						{
							to = {
								0.44313725490196076,
								0.20392156862745098,
								0.3843137254901961
							}
						}
					}
				},
				advanced = {
					swaps = {
						{
							to = {
								0.41568627450980394,
								0.5490196078431373,
								0.4470588235294118
							}
						},
						{
							to = {
								0.17647058823529413,
								0.23921568627450981,
								0.19215686274509805
							}
						},
						{
							to = {
								0.25882352941176473,
								0.3607843137254902,
								0.28627450980392155
							}
						}
					}
				},
				rare = {
					swaps = {
						{
							to = {
								0.3607843137254902,
								0.4549019607843137,
								0.5725490196078431
							}
						},
						{
							to = {
								0.13725490196078433,
								0.17647058823529413,
								0.23921568627450981
							}
						},
						{
							to = {
								0.20784313725490197,
								0.29411764705882354,
								0.4196078431372549
							}
						}
					}
				},
				legendary = {
					swaps = {
						{
							to = {
								0.6274509803921569,
								0.5294117647058824,
								0.35294117647058826
							}
						},
						{
							to = {
								0.21568627450980393,
								0.16470588235294117,
								0.11764705882352941
							}
						},
						{
							to = {
								0.43137254901960786,
								0.3333333333333333,
								0.19607843137254902
							}
						}
					}
				},
				prism = {
					foil = true
				},
				normal = {
					enabled = false
				}
			},
			skillDamageColor = {
				0.2901960784313726,
				0.5607843137254902,
				0.9058823529411765,
				1
			},
			scrollbarTrackColor = {
				0.1843137254901961,
				0.1607843137254902,
				0.2196078431372549,
				0.9
			},
			scrollbarColor = {
				0.45098039215686275,
				0.40784313725490196,
				0.4980392156862745,
				0.95
			}
		}
	}
	v1.synergyWindow = {
		offsetY = 0,
		slideDur = 0.52,
		alpha = 1,
		offsetX = 0,
		ease = "outCubic",
		title = {
			scale = 1.5,
			barH = 24,
			y = 19,
			x = 510,
			highRes = true,
			barY = 16,
			textKey = "synergy_window_title",
			text = "진영 시너지",
			color = {
				1,
				0.9,
				0.5,
				1
			}
		},
		emptyText = {
			y = 110,
			text = "진영 시너지 없음",
			textKey = "synergy_window_empty",
			highRes = true
		},
		tooltip = {
			descriptionLineGap = 3,
			headerSeparatorGap = 5,
			risePx = 2,
			fadeTime = 0.15,
			hoverDelay = 0.12,
			effectDescriptionGap = 6,
			factionTextColors = {
				empire = {
					0.55,
					0.78,
					1,
					1
				},
				outlaw = {
					1,
					0.52,
					0.42,
					1
				},
				forest = {
					0.48,
					0.88,
					0.54,
					1
				},
				tribe = {
					1,
					0.68,
					0.32,
					1
				},
				abyss = {
					0.74,
					0.54,
					1,
					1
				},
				celestial = {
					1,
					0.88,
					0.42,
					1
				},
				arcane = {
					0.52,
					0.82,
					1,
					1
				},
				undead = {
					0.52,
					0.92,
					0.82,
					1
				},
				holy = {
					1,
					0.94,
					0.7,
					1
				},
				engineer = {
					0.9,
					0.78,
					0.6,
					1
				}
			}
		},
		factionList = {
			barOffsetY = 2,
			barW = 72,
			scrollSpeed = 18,
			viewH = 143,
			iconHoverBrightAlpha = 0.22,
			countX = 538,
			iconHoverPad = 2,
			iconOutlineRadiusPx = 1.15,
			iconOutlineThreshold = 0.05,
			scale = 1,
			rowGap = 22,
			highRes = true,
			iconOffsetY = 1,
			iconScale = 1,
			barH = 4,
			barX = 560,
			scrollbarH = 139,
			scrollbarW = 2,
			scrollbarY = 48,
			scrollbarX = 634,
			y = 56,
			x = -3,
			iconOutline = true,
			iconX = 513,
			wheelX = 498,
			bottomAir = 6,
			rowH = 16,
			viewTop = 46,
			iconOutlineColor = {
				0.08235294117647059,
				0.08235294117647059,
				0.10980392156862745,
				1
			},
			countColor = {
				1,
				1,
				1,
				1
			},
			fillColor = {
				0.89,
				0.776,
				0.353,
				1
			},
			previewColor = {
				0.89,
				0.776,
				0.353,
				1
			},
			bgColor = {
				0.16,
				0.12,
				0.03,
				0.85
			},
			gridColor = {
				0.08,
				0.045,
				0.01,
				0.95
			},
			bloom = {
				color = {
					0.89,
					0.776,
					0.353,
					1
				}
			}
		}
	}

	local v21 = love and love.filesystem

	if not (v21 and v21.getInfo and (v21.getInfo("release.flag", "file") or v21.getInfo("build_release.flag", "file"))) and v21 and v21.getInfo and v21.load and v21.getInfo("dps_scroll_tuning.lua") then
		local ok9, res9 = pcall(v21.load, "dps_scroll_tuning.lua")

		if ok9 and res9 then
			local ok10, res10 = pcall(res9)

			if ok10 and type(res10) == "table" and type(res10.slotList) == "table" then
				local slotList = v1.dpsWindow.slotList
				local slotList2 = res10.slotList
				local v22 = {
					"x",
					"y",
					"viewH",
					"wheelW",
					"scrollbarX",
					"scrollbarY",
					"scrollbarH"
				}

				for j, item2 in ipairs(v22) do
					if type(slotList2[item2]) == "number" then
						slotList[item2] = slotList2[item2]
					end
				end
			end
		end
	end

	local function fn6(a1)
		if not a1 then
			return
		end

		local v29 = (function()
			local v30 = love and love.filesystem

			if v30 and v30.getInfo and (v30.getInfo("release.flag", "file") or v30.getInfo("build_release.flag", "file")) then
				return nil
			end

			if v30 and v30.getInfo and v30.load and v30.getInfo("credits_scroll_tuning.lua") then
				local ok17, res17 = pcall(v30.load, "credits_scroll_tuning.lua")

				if ok17 and res17 then
					return res17
				end
			end

			local list = {}
			local v31 = os and os.getenv and os.getenv("APPDATA") or nil

			if v31 and v31 ~= "" then
				list[#list + 1] = v31 .. "\\LOVE\\slotbound\\credits_scroll_tuning.lua"
				list[#list + 1] = v31 .. "\\LOVE\\SlotBound\\credits_scroll_tuning.lua"
			end

			local v32 = os and os.getenv and os.getenv("USERPROFILE") or nil

			if v32 and v32 ~= "" then
				list[#list + 1] = v32 .. "\\Documents\\SlotBound\\credits_scroll_tuning.lua"
				list[#list + 1] = v32 .. "\\문서\\SlotBound\\credits_scroll_tuning.lua"
			end

			for i2, item4 in ipairs(list) do
				local v33 = io and io.open and io.open(item4, "rb") or nil

				if v33 then
					local v34 = v33:read("*all")

					v33:close()

					if v34 and v34 ~= "" then
						local v35 = loadstring(v34)

						if v35 then
							return v35
						end
					end
				end
			end

			return nil
		end)()

		if not v29 then
			return
		end

		local ok16, res16 = pcall(v29)

		if not ok16 or type(res16) ~= "table" then
			return
		end

		local creditsText = res16.creditsText or res16

		if type(creditsText) ~= "table" then
			return
		end

		if type(creditsText.scrollArea) == "table" then
			a1.scrollArea = a1.scrollArea or {}

			for k, item3 in ipairs({
				"x",
				"y",
				"w",
				"h"
			}) do
				if type(creditsText.scrollArea[item3]) == "number" then
					a1.scrollArea[item3] = creditsText.scrollArea[item3]
				end
			end
		end
	end

	v1.pauseOverlay = {
		visibleY = 0,
		topbarYOffsetPx = 0,
		forfeitNoteShiftX = -27,
		snapEps = 0.5,
		settingsDelaySec = 0.35,
		ropeYOffsetPx = -8,
		hiddenY = -v1.virtual.H,
		spring = {
			k = 90,
			maxVel = 2000,
			damping = 14
		},
		pauseTitle = {
			scale = 1,
			offsetY = 15,
			offsetX = 106,
			enabled = true,
			text = "menu_pause",
			yFrac = 0.22,
			align = "center",
			color = {
				0.1803921568627451,
				0.13333333333333333,
				0.1843137254901961,
				1
			}
		},
		pauseBackground = {
			enabled = true,
			scale = 1,
			offsetY = 0,
			offsetX = -20
		},
		playtimeBackground = {
			enabled = true,
			scale = 1,
			offsetY = 0,
			offsetX = 0
		},
		optionPaperBackground = {
			scale = 1,
			offsetY = 0,
			offsetX = 0,
			enabled = true,
			content = {
				padY = 48,
				extraTop = 16,
				offsetY = 90,
				offsetX = 135,
				padX = 72,
				widthPx = -260,
				widthAlign = "left"
			}
		},
		creditsBackground = {
			enabled = true,
			scale = 1,
			offsetY = 0,
			offsetX = 0
		},
		creditsText = {
			resetGapPx = 40,
			speedPxPerSec = 13,
			bodyTopGapPx = 12,
			textScaleWithBackground = true,
			scaleWithBackground = true,
			syncWithBackground = true,
			bodyScale = 1,
			align = "center",
			titleOffsetY = 44,
			titlePl = "TWÓRCY",
			enabled = true,
			titleOffsetX = 0,
			titleTr = "YAPIMCILAR",
			titlePt = "CRÉDITOS",
			titleRu = "АВТОРЫ",
			titleEs = "CRÉDITOS",
			titleDe = "MITWIRKENDE",
			titleIt = "RICONOSCIMENTI",
			titleFr = "CRÉDITS",
			titleZhHant = "製作團隊",
			titleZh = "制作人员",
			titleJa = "クレジット",
			titleEn = "CREDITS",
			titleKo = "크레딧",
			blankLineGapPx = 10,
			lineGapPx = 3,
			titleScale = 1,
			scrollArea = {
				y = 178,
				x = 319,
				w = 124,
				h = 83
			},
			title = {
				y = 116,
				x = 318,
				w = 126
			},
			titleColor = {
				0.38,
				0.25,
				0.14,
				1
			},
			bodyColor = {
				0.29,
				0.24,
				0.17,
				1
			},
			palette = {
				heading = {
					0.38,
					0.25,
					0.14,
					1
				},
				name = {
					0.27,
					0.3,
					0.37,
					1
				},
				footer = {
					0.39,
					0.34,
					0.24,
					1
				},
				brand = {
					0.38,
					0.25,
					0.14,
					1
				},
				label = {
					0.38,
					0.25,
					0.14,
					1
				},
				credit = {
					0.27,
					0.3,
					0.37,
					1
				},
				music = {
					0.38,
					0.25,
					0.14,
					1
				},
				thanks = {
					0.39,
					0.34,
					0.24,
					1
				},
				copyright = {
					0.39,
					0.34,
					0.24,
					1
				}
			},
			bodyPt = {
				"Slotbound",
				"",
				"Criação",
				"Min Kim / Optima Arch",
				"",
				"Música das áreas",
				"Tsiya",
				"",
				"Agradecimentos especiais",
				"Hyeongjun Lyu",
				"Axin",
				"cchhuumm",
				"XMehrooz",
				"Son Hye Seong",
				"Capybara kid",
				"",
				"Obrigado por jogar!",
				"",
				"© 2026 Optima Arch"
			},
			bodyPl = {
				"Slotbound",
				"",
				"Twórca",
				"Min Kim / Optima Arch",
				"",
				"Muzyka obszarów",
				"Tsiya",
				"",
				"Specjalne podziękowania",
				"Hyeongjun Lyu",
				"Axin",
				"cchhuumm",
				"XMehrooz",
				"Son Hye Seong",
				"Capybara kid",
				"",
				"Dziękujemy za grę!",
				"",
				"© 2026 Optima Arch"
			},
			bodyRu = {
				"Slotbound",
				"",
				"Разработка",
				"Min Kim / Optima Arch",
				"",
				"Музыка зон",
				"Tsiya",
				"",
				"Особая благодарность",
				"Hyeongjun Lyu",
				"Axin",
				"cchhuumm",
				"XMehrooz",
				"Son Hye Seong",
				"Capybara kid",
				"",
				"Спасибо за игру!",
				"",
				"© 2026 Optima Arch"
			},
			bodyTr = {
				"Slotbound",
				"",
				"Yapımcı",
				"Min Kim / Optima Arch",
				"",
				"Bölüm Müzikleri",
				"Tsiya",
				"",
				"Özel Teşekkürler",
				"Hyeongjun Lyu",
				"Axin",
				"cchhuumm",
				"XMehrooz",
				"Son Hye Seong",
				"Capybara kid",
				"",
				"Oynadığın için teşekkürler!",
				"",
				"© 2026 Optima Arch"
			},
			bodyEs = {
				"Slotbound",
				"",
				"Creado por",
				"Min Kim / Optima Arch",
				"",
				"Música de las zonas",
				"Tsiya",
				"",
				"Agradecimientos especiales",
				"Hyeongjun Lyu",
				"Axin",
				"cchhuumm",
				"XMehrooz",
				"Son Hye Seong",
				"Capybara kid",
				"",
				"¡Gracias por jugar!",
				"",
				"© 2026 Optima Arch"
			},
			bodyDe = {
				"Slotbound",
				"",
				"Entwickelt von",
				"Min Kim / Optima Arch",
				"",
				"Gebietsmusik",
				"Tsiya",
				"",
				"Besonderer Dank",
				"Hyeongjun Lyu",
				"Axin",
				"cchhuumm",
				"XMehrooz",
				"Son Hye Seong",
				"Capybara kid",
				"",
				"Danke fürs Spielen!",
				"",
				"© 2026 Optima Arch"
			},
			bodyIt = {
				"Slotbound",
				"",
				"Creato da",
				"Min Kim / Optima Arch",
				"",
				"Musica delle aree",
				"Tsiya",
				"",
				"Ringraziamenti speciali",
				"Hyeongjun Lyu",
				"Axin",
				"cchhuumm",
				"XMehrooz",
				"Son Hye Seong",
				"Capybara kid",
				"",
				"Grazie per aver giocato!",
				"",
				"© 2026 Optima Arch"
			},
			bodyFr = {
				"Slotbound",
				"",
				"Création",
				"Min Kim / Optima Arch",
				"",
				"Musique des zones",
				"Tsiya",
				"",
				"Remerciements",
				"Hyeongjun Lyu",
				"Axin",
				"cchhuumm",
				"XMehrooz",
				"Son Hye Seong",
				"Capybara kid",
				"",
				"Merci d'avoir joué !",
				"",
				"© 2026 Optima Arch"
			},
			bodyKo = {
				"Slotbound",
				"",
				"제작",
				"김민 / Optima Arch",
				"",
				"스테이지 음악",
				"Tsiya",
				"",
				"Special Thanks",
				"류형준",
				"Axin",
				"cchhuumm",
				"XMehrooz",
				"손혜성",
				"Capybara kid",
				"",
				"플레이해주셔서",
				"감사합니다.",
				"",
				"© 2026 Optima Arch"
			},
			bodyEn = {
				"Slotbound",
				"",
				"Created by",
				"Min Kim / Optima Arch",
				"",
				"Stage Music",
				"Tsiya",
				"",
				"Special Thanks",
				"Hyeongjun Lyu",
				"Axin",
				"cchhuumm",
				"XMehrooz",
				"Son Hye Seong",
				"Capybara kid",
				"",
				"Thank you for playing.",
				"",
				"© 2026 Optima Arch"
			},
			bodyJa = {
				"Slotbound",
				"",
				"制作",
				"ミン・キム / Optima Arch",
				"",
				"ステージ音楽",
				"Tsiya",
				"",
				"Special Thanks",
				"リュ・ヒョンジュン",
				"Axin",
				"cchhuumm",
				"XMehrooz",
				"ソン・ヘソン",
				"Capybara kid",
				"",
				"遊んでいただき",
				"ありがとうございます。",
				"",
				"© 2026 Optima Arch"
			},
			bodyZhHant = {
				"Slotbound",
				"",
				"製作",
				"Min Kim / Optima Arch",
				"",
				"關卡音樂",
				"Tsiya",
				"",
				"特別感謝",
				"Hyeongjun Lyu",
				"Axin",
				"cchhuumm",
				"XMehrooz",
				"Son Hye Seong",
				"Capybara kid",
				"",
				"感謝遊玩。",
				"",
				"© 2026 Optima Arch"
			},
			bodyZh = {
				"Slotbound",
				"",
				"制作",
				"Min Kim / Optima Arch",
				"",
				"关卡音乐",
				"Tsiya",
				"",
				"特别鸣谢",
				"Hyeongjun Lyu",
				"Axin",
				"cchhuumm",
				"XMehrooz",
				"Son Hye Seong",
				"Capybara kid",
				"",
				"感谢游玩。",
				"",
				"© 2026 Optima Arch"
			}
		},
		playtimeText = {
			yFracTime = 0.35,
			yFracTitle = 0.18,
			titleMaxW = 71,
			timeScale = 1,
			enabled = true,
			align = "center",
			time = "00:00:00",
			offsetX = -81,
			titleOffsetY = 92,
			timeOffsetY = 50,
			title = "플레이 시간",
			titleScale = 1,
			titleColor = {
				0.1803921568627451,
				0.13333333333333333,
				0.1843137254901961,
				1
			},
			timeColor = {
				0.1803921568627451,
				0.13333333333333333,
				0.1843137254901961,
				1
			}
		},
		buttonRopes = {
			scale = 1,
			offsetY = -3,
			offsetX = 8,
			enabled = true,
			motion = {
				basePhase = 0,
				phaseStep = 0.8,
				periodSec = 4,
				enabled = true,
				amplitudePx = 2
			},
			positions = {
				{
					y = 50,
					x = 133
				},
				{
					y = 45,
					x = 181
				},
				{
					y = 48,
					x = 229
				},
				{
					y = 53,
					x = 277
				},
				{
					y = 47,
					x = 422
				}
			}
		},
		playButtonDark = {
			scale = 1,
			offsetY = 20,
			offsetX = 22,
			enabled = true,
			hoverDropPx = 6,
			alignCenterX = true
		},
		replayButtonDark = {
			scale = 1,
			offsetY = 20,
			offsetX = 22,
			enabled = true,
			hoverDropPx = 6,
			alignCenterX = true
		},
		forfeitButtonDark = {
			scale = 1,
			offsetY = 20,
			offsetX = 22,
			enabled = true,
			hoverDropPx = 6,
			alignCenterX = true
		},
		optionButtonDark = {
			scale = 1,
			offsetY = 20,
			offsetX = 22,
			enabled = true,
			hoverDropPx = 6,
			alignCenterX = true
		},
		toMainMenuButtonDark = {
			scale = 1,
			offsetY = 20,
			offsetX = 22,
			enabled = true,
			hoverDropPx = 6,
			alignCenterX = true
		},
		buttons = {
			startY = 210,
			scale = 1,
			gapPx = 12,
			centerX = true,
			order = {
				"option",
				"play",
				"replay",
				"tomainmenu"
			},
			positions = {},
			hover = {
				outlineRadiusPx = 0,
				alphaThreshold = 0.01,
				liftPx = 4,
				outlineColor = {
					0.22745098039215686,
					0.1607843137254902,
					0.2235294117647059,
					1
				}
			},
			labels = {
				offsetY = -1,
				offsetX = 10,
				perButton = {
					optionButton = {
						dx = 0,
						dy = 0
					},
					playButton = {
						dx = 0,
						dy = 0
					},
					replayButton = {
						dx = 0,
						dy = 0
					},
					toMainMenuButton = {
						dx = 0,
						dy = 0
					}
				}
			}
		}
	}
	v1.restartConfirm = {
		sidePadMinPx = 10,
		boardOffsetY = 120,
		boardOffsetX = 0,
		centerFracY = 0.5,
		centerFracX = 0.5,
		bottomPadMinPx = 10,
		shadow = {
			enabled = false,
			offsetY = 4,
			offsetX = 4,
			color = {
				0,
				0,
				0,
				0.8
			}
		},
		prompt = {
			align = "center",
			offsetY = 0,
			offsetX = 0,
			yFrac = 0.24,
			topPadMinPx = 16,
			color = {
				0.898,
				0.886,
				0.941,
				1
			}
		},
		yes = {
			offsetX = 70,
			offsetY = -10,
			yFracFromBottom = 0.1,
			xFrac = 0.06,
			color = {
				0.949,
				0.902,
				0.788,
				1
			}
		},
		no = {
			offsetX = -70,
			offsetY = -10,
			yFracFromBottom = 0.1,
			xFrac = 0.06,
			color = {
				0.949,
				0.902,
				0.788,
				1
			}
		},
		hitPad = {
			y = 6,
			x = 12
		},
		spring = {
			k = 90,
			maxVel = 2000,
			damping = 12
		},
		hoverUnderline = {
			padX = 0,
			gapPx = 8,
			retractDurSec = 0.1,
			enabled = true,
			thicknessSourcePx = 1,
			drawDurSec = 0.2,
			color = {
				0.9490196078431372,
				0.6509803921568628,
				0.3686274509803922,
				1
			}
		}
	}
	v1.infoOverlay = {
		snapEps = 0.5,
		visibleY = 0,
		ropeYOffsetPx = -10,
		hiddenY = -v1.virtual.H,
		spring = {
			k = 90,
			maxVel = 2000,
			damping = 14
		},
		bob = {
			quantize = true,
			freqHz = 0.18,
			enabled = true,
			ampPx = 4,
			pixelStep = 1
		},
		text = {
			xOffsetPx = 300,
			titleOffsetY = -11,
			descOffsetY = 18,
			lineSpacingMul = 1.45,
			lineGapPx = 1,
			bodyScale = 1,
			titleScale = 1,
			x = math.floor(v1.virtual.W * 0.28),
			y = math.floor(v1.virtual.H * 0.22),
			w = math.floor(v1.virtual.W * 0.54),
			descWrapWidthPx = math.floor(v1.virtual.W * 0.15),
			titleColor = {
				0.949,
				0.902,
				0.788,
				1
			},
			bodyColor = {
				0.898,
				0.886,
				0.941,
				1
			},
			numberColor = {
				1,
				0.839,
				0.353,
				1
			}
		},
		targetLabel = {
			y = 68,
			scale = 1,
			align = "center",
			x = 527,
			tier3YOffsetPx = -158,
			bottomPadPx = 22,
			color = {
				0.949,
				0.902,
				0.788,
				1
			},
			outline = {
				enabled = false,
				basePx = 1,
				scaleWith = true,
				color = {
					0.22745098039215686,
					0.1607843137254902,
					0.2235294117647059,
					1
				}
			}
		}
	}
	v1.itemInfoOverlay = {
		snapEps = 0.5,
		visibleY = 0,
		ropeYOffsetPx = -10,
		hiddenY = -v1.virtual.H,
		spring = {
			k = 90,
			maxVel = 2000,
			damping = 14
		},
		text = {
			y = 93,
			lineSpacingMul = 1.45,
			x = 478,
			lineGapPx = 1,
			bodyScale = 1,
			titleScale = 1,
			w = math.floor(v1.virtual.W * 0.54),
			titleColor = {
				0.949,
				0.902,
				0.788,
				1
			},
			bodyColor = {
				0.898,
				0.886,
				0.941,
				1
			},
			numberColor = {
				1,
				0.839,
				0.353,
				1
			},
			descWrapWidthPx = math.floor(v1.virtual.W * 0.54)
		}
	}

	local v23 = FontResolver.resolve("src/data/font/Galmuri9WS.fnt")

	if love.filesystem.getInfo(v23) and v1.infoOverlay and v1.infoOverlay.text then
		local ok11, res11 = pcall(fn2, v23)

		if ok11 and res11 then
			v1.infoOverlay.text.titleFont = res11
			v1.infoOverlay.text.bodyFont = res11
		end
	end

	v1.coreMessage = {
		xOffsetPx = 73,
		scale = 1,
		align = "left",
		appearDur = 0.25,
		typeCharsPerSec = 14,
		appearOffsetPx = -10,
		showSprite = false,
		showText = false,
		leaveDur = 0.2,
		hold = 10000,
		yOffsetPx = -115,
		everyWave = 3,
		color = {
			0.898,
			0.886,
			0.941,
			1
		},
		float = {
			enabled = false,
			speedHz = 0.8,
			ampPx = 0.8,
			phasePerChar = 0
		},
		jitter = {
			quantize = true,
			freqJitter = 0.1,
			ampJitter = 0.15,
			minAmpPx = 0.53,
			enabled = true,
			speedHz = 4,
			ampPx = 0.53,
			pixelStep = 1,
			axis = "xy"
		},
		scrollJitter = {
			quantize = true,
			pixelStep = 1,
			enabled = true,
			speedHz = 6.5,
			ampPx = 2,
			axis = "xy"
		}
	}

	fn6(v1.pauseOverlay.creditsText)

	v1.shopOverlay = {
		visibleY = 0,
		offsetX = -4,
		snapEps = 0.5,
		hiddenY = -v1.virtual.H,
		spring = {
			k = 64,
			maxVel = 1500,
			damping = 12
		},
		bob = {
			quantize = false,
			freqHz = 0.45,
			enabled = true,
			ampPx = 3,
			pixelStep = 1
		},
		text = {
			x = 385,
			value = "SHOP",
			y = 82,
			color = {
				1,
				1,
				1,
				1
			},
			piano = {
				quantize = true,
				enabled = true,
				restDurSec = 0,
				bounceDurSec = 0.26,
				perCharDelaySec = 0.35,
				ampPx = 3,
				pixelStep = 1
			}
		}
	}
	v1.shopKeeper = v1.shopKeeper or {
		frameW = 63,
		y = 54,
		holdFrame = 1,
		pauseDur = 1.4,
		frameDur = 0.5,
		drawScale = 2,
		frameCount = 4,
		frameH = 68,
		x = 247,
		offsetY = 0,
		offsetX = 0
	}
	v1.itemShop = {
		typeCharsPerSec = 70,
		slots = {
			baseY = 185,
			scale = 1,
			baseX = 254,
			countReroll = 1,
			countDelete = 1,
			countSell = 3,
			rerollGapPx = 6,
			deleteGapPx = 30,
			spacingPx = 6,
			hover = {
				outlineRadiusPx = 2,
				outlineThreshold = 0.5,
				liftPx = 4,
				useUnitPixelThickness = true,
				outlineColor = {
					0.9294117647058824,
					0.9019607843137255,
					0.9529411764705882,
					1
				}
			}
		},
		itemLayout = (function()
			local v29 = {}

			v29.centerIcon = true
			v29.iconOffsetX = 0
			v29.iconOffsetY = 7
			v29.iconScale = 1
			v29.priceOffsetX = 10
			v29.priceOffsetY = 54
			v29.priceScale = 1
			v29.priceColor = {
				0.615686274509804,
				0.792156862745098,
				0.9411764705882353,
				1
			}

			local v30 = FontResolver.resolve("src/data/font/Galmuri9WS.fnt")

			if love.filesystem.getInfo(v30) then
				local ok16, res16 = pcall(function()
					return v29._loader and v29._loader(v30)
				end)

				if not res16 then
					local v31 = fn2(v30)

					if v31 then
						FontResolver.attachFallbacks(v31, v30)

						v29.priceFont = v31
						v29.nameFont = v29.nameFont or v31
						v29.effectFont = v29.effectFont or v31
					end
				elseif res16 then
					v29.priceFont = res16
					v29.nameFont = v29.nameFont or res16
					v29.effectFont = v29.effectFont or res16
				end
			end

			v29.nameOffsetX = 217
			v29.nameOffsetY = -134
			v29.nameScale = 1
			v29.nameColor = {
				1,
				1,
				1,
				1
			}
			v29.nameRarityColors = {
				U = {
					0.5568627450980392,
					0.8509803921568627,
					0.6274509803921569,
					1
				},
				R = {
					0.5529411764705883,
					0.7333333333333333,
					1,
					1
				},
				L = {
					0.9647058823529412,
					0.7411764705882353,
					0.40784313725490196,
					1
				}
			}
			v29.stripEnglishParen = true
			v29.effectOffsetX = 216
			v29.effectOffsetY = -109
			v29.effectScale = 1
			v29.effectColor = {
				0.82,
				0.84,
				0.86,
				1
			}
			v29.descMaxWidth = 95
			v29.descLineGapPx = 5
			v29.descViewportHeightPx = 80
			v29.cooldown = {
				scale = 1,
				offsetY = -130,
				offsetX = 216,
				gapPx = 25,
				fixedLines = 3,
				absolute = false,
				color = {
					1,
					0.839,
					0.353,
					1
				}
			}

			return v29
		end)()
	}
	v1.waveCounter = {
		offsetX = -8,
		centerNeighborGapPx = 0,
		visibleSlots = 5,
		easing = "easeOutCubic",
		scaleOther = 1,
		scaleCurrent = 2,
		slideDuration = 0.3,
		waveGapPx = 5,
		spacing = 1,
		offsetY = -5,
		colorCurrent = {
			0.9,
			0.92,
			0.95,
			1
		},
		colorOther = {
			0.6,
			0.62,
			0.66,
			0.85
		},
		outline = {
			enabled = true,
			basePx = 1,
			scaleWith = true,
			color = {
				0.22745098039215686,
				0.1607843137254902,
				0.2235294117647059,
				1
			}
		},
		outlineOther = {
			enabled = true,
			basePx = 1,
			scaleWith = true,
			color = {
				0.1568627450980392,
				0.1411764705882353,
				0.1803921568627451,
				0.85
			}
		}
	}
	v1.waveLabel = {
		scale = 1,
		textOffsetY = -1,
		textOffsetX = 0,
		bgOffsetX = 0,
		bgOffsetY = 0,
		offsetY = 0,
		offsetX = 0,
		integerScale = true,
		hideAfterSec = 2.5
	}
	v1.waveBanner = {
		style = "omen"
	}
	v1.maxUnit = {
		scale = 1,
		align = "right",
		max = 10,
		enabled = true,
		iconOffsetX = 88,
		y = 10,
		x = 369,
		iconOffsetY = 0,
		color = {
			1,
			1,
			1,
			1
		},
		overColor = {
			1,
			0.4196078431,
			0.368627451,
			1
		},
		iconFilter = {
			blend = "alpha",
			alpha = 0.75
		},
		waveText = {
			y = 10,
			scale = 1,
			align = "center",
			enabled = true,
			x = 445,
			color = {
				1,
				1,
				1,
				1
			},
			difficultyMaxWaves = {
				10,
				20,
				30
			}
		}
	}
	v1.jungsuDisplay = {
		y = 10,
		x = 400,
		align = "center",
		scale = 1,
		enabled = true,
		integerScale = true,
		color = {
			0.615686274509804,
			0.792156862745098,
			0.9411764705882353,
			1
		}
	}
	v1.slotBlink = {
		waveShape = "abs-sin",
		maxAlpha = 0.15,
		minAlpha = 0.01,
		speedHz = 0.4,
		enabled = true,
		color = {
			1,
			0.4196078431,
			0.368627451,
			1
		},
		shake = {
			enabled = true,
			freq = 6,
			ampPx = 1,
			axis = "xy"
		}
	}

	local v24 = FontResolver.resolve("src/data/font/Galmuri9WS.fnt")

	if love.filesystem.getInfo(v24) then
		local ok12, res12 = pcall(fn2, v24)

		if ok12 and res12 then
			v1.coreMessage.font = res12

			if v1.waveLabel then
				v1.waveLabel.font = res12
			end

			if v1.coreCountDisplay then
				v1.coreCountDisplay.font = res12
			end

			if v1.jungsuDisplay and not v1.jungsuDisplay.font then
				v1.jungsuDisplay.font = res12
			end
		end
	end

	if not v1.coreMessage.font and v1.infoOverlay and v1.infoOverlay.text then
		v1.coreMessage.font = v1.infoOverlay.text.titleFont or v1.fontTitle
	end

	if v1.coreCountDisplay and not v1.coreCountDisplay.font then
		v1.coreCountDisplay.font = v1.coreMessage.font or v1.infoOverlay and v1.infoOverlay.text and v1.infoOverlay.text.titleFont or v1.fontTitle or v1.font
	end

	v1.coreSelect = {
		yOffsetPx = -30,
		animationFrameSec = 0.07,
		hover = {
			outlineRadiusPx = 2,
			leaveExpandPx = 2,
			insetEnterPx = 6,
			liftPx = 10
		},
		content = (function()
			local v29 = (v1.coreSelect or {}).scale or 2

			return {
				padPx = 8 * v29,
				icon = {
					y = 50,
					x = 0,
					sizePx = 16 * v29
				},
				name = {
					y = 25,
					x = v29,
					color = {
						0.4235294118,
						0.2980392157,
						0.168627451,
						1
					}
				},
				rarity = {
					y = 110,
					x = 0,
					gapPx = 2 * v29,
					color = {
						0.1803921569,
						0.1647058824,
						0.1411764706,
						1
					}
				},
				desc = {
					y = 120,
					x = 28,
					maxLines = 5,
					wrapW = 110,
					lineGapPx = 2 * v29,
					color = {
						0.1803921569,
						0.1647058824,
						0.1411764706,
						1
					},
					numberColor = {
						0.4392156863,
						0.2980392157,
						0.7058823529,
						1
					},
					symbolColor = {
						0.027450980392156862,
						0.37254901960784315,
						0.47843137254901963,
						1
					}
				},
				duration = {
					x = 2,
					y = 220,
					bottomPadPx = 6 * v29,
					labelColor = {
						0.5411764706,
						0.4784313725,
						0.3725490196,
						1
					},
					valueColor = {
						0.3098039216,
						0.2705882353,
						0.2156862745,
						1
					}
				}
			}
		end)(),
		buttons = {
			scale = 2,
			gapPx = 20,
			yOffsetPx = 20,
			labelYOffsetPx = -2,
			hover = {
				liftPx = 4
			}
		}
	}
	v1.postfx = {
		enabled = true,
		toneMap = {
			enabled = true,
			gamma = 2,
			exposure = 1.1
		},
		bloom = {
			radius = 1.25,
			knee = 0.2,
			enabled = true,
			strength = 0.8,
			threshold = 0.85,
			temporal = {
				enabled = true,
				hold = 0.85
			}
		},
		vignette = {
			strength = 0.12,
			roundness = 0.55,
			enabled = true
		},
		grainSharpen = {
			enabled = true,
			sharpen = 0.1,
			grain = 0.018
		}
	}
	v1.bossBar = {
		yOffsetPx = -60,
		nameGapPx = 10,
		color = {
			0.6980392156862745,
			0.2,
			0.23921568627450981,
			1
		}
	}
	v1.battlefieldSections = {
		enabled = true,
		alpha = 1,
		battlefield = {
			y = 230,
			x = 376,
			scale = 1,
			anchor = "battlefield-top-left"
		},
		shop = {
			y = 194,
			x = 382,
			scale = 1,
			anchor = "battlefield-top-left"
		},
		stone = {
			y = 158,
			x = 382,
			scale = 1,
			anchor = "battlefield-top-left"
		},
		codex = {
			y = 122,
			x = 382,
			scale = 1,
			anchor = "battlefield-top-left"
		},
		hover = {
			radiusPx = 2,
			liftPx = 4,
			shiftLeftPx = 4,
			alphaThreshold = 0.05,
			outlineColor = {
				0.9294117647058824,
				0.9019607843137255,
				0.9529411764705882,
				1
			}
		}
	}
	v1.sandboxPostFX = {
		offsetY = 190,
		offsetX = 0,
		gapX = math.floor(6 * v1.scale),
		btnW = math.floor(26 * v1.scale),
		btnH = math.floor(10 * v1.scale)
	}
	v1.coreEquipped = {
		rowGapPx = 4,
		align = "left",
		anchor = "below",
		sizePx = 16,
		y = 290,
		x = 21,
		gapPx = 4,
		wrapCols = 4,
		coinSackAmount = {
			scale = 1,
			offsetY = 0,
			offsetX = 0,
			color = {
				1,
				0.78,
				0.2,
				1
			},
			shadowColor = {
				0.18,
				0.1,
				0.02,
				0.72
			}
		},
		mercContractUses = {
			scale = 1,
			offsetY = -6,
			offsetX = -1,
			color = {
				0.88,
				0.82,
				0.73,
				0.95
			}
		},
		banStamp = {
			hoverAlpha = 0.52,
			markSizeMul = 0.72,
			dropPx = 10,
			impactDurSec = 0.24,
			selectedAlpha = 1,
			shake = {
				screenDurSec = 0.14,
				screenAmpPx = 0.55,
				stampFreqHz = 28,
				stampAmpPx = 2,
				landingRatio = 0.52,
				screenFreqHz = 28
			}
		},
		crookedFang = {
			swapDurSec = 0.3
		},
		tricksterCube = {
			turnDurSec = 0.5
		},
		greedyTailSparkPositions = {
			{
				y = 1,
				x = 0.18
			},
			{
				y = 1,
				x = 0.82
			}
		},
		manualTarget = {
			alphaMax = 0.95,
			alphaMin = 0.52,
			pulseHz = 1.2,
			hoverAlpha = 1,
			armSpritePx = 7,
			padSpritePx = 2,
			color = {
				1,
				0.82,
				0.3
			},
			hoverColor = {
				1,
				0.95,
				0.72
			}
		},
		manualReady = {
			alphaMax = 0.68,
			alphaMin = 0.12,
			pressScaleDepth = 0.14,
			pulseHz = 1.25,
			pressDurSec = 0.24,
			radiusPx = 3,
			pressDropPx = 3,
			color = {
				1,
				0.72,
				0.18,
				1
			}
		},
		fx = {
			scale = {
				amp = 0.08,
				speedHz = 2,
				enabled = true
			},
			spawn = {
				mul = 1,
				dur = {
					0.6,
					0.5,
					0.4
				}
			}
		},
		preSpin = {
			enabled = true,
			returnSec = 0.25,
			holdSec = 0.3,
			moveSec = 0.25,
			exclude = {
				"Triggerchest",
				"EchoMirror",
				"Resonoscope",
				"StellarBlessing",
				"JokerSeed",
				"Wildcard"
			},
			dest = {
				offsetX = 20,
				offsetY = -42,
				anchor = "slot-bottom-center"
			},
			shake = {
				quantize = true,
				pixelStep = 1,
				ampPx = 2,
				freqHz = 9
			}
		}
	}
	v1.cloudScroll = {
		tileW = 190,
		speedPx = 6,
		scale = 2,
		tileH = 130
	}
	v1.scrollIntroAnim = {
		y = -16,
		x = 167,
		scale = 2,
		slideDur = 0.4,
		slideFromY = -30,
		label = {
			scale = 1,
			offsetY = 2,
			outlineStep = 1,
			letterSpacing = 1,
			completeOffsetX = -1,
			pulseCount = 3,
			pulseFreq = 1.6,
			urgentThreshold = 2,
			offsetX = 0,
			maxCount = 5,
			pulseAmp = 0.22,
			color = {
				0.4235294118,
				0.2980392157,
				0.168627451,
				1
			},
			outlineColor = {
				0.22745098039215686,
				0.1607843137254902,
				0.2235294117647059,
				1
			},
			urgentColor = {
				0.8,
				0.52,
				0.18,
				1
			},
			completeColor = {
				0.8,
				0.52,
				0.18,
				1
			}
		},
		returnPrompt = {
			scaleAmp = 0.08,
			outlineRadiusPx = 2,
			pulseHz = 0.6,
			minAlpha = 0.9,
			outlineColor = {
				1,
				0.68,
				0.22,
				1
			}
		}
	}

	if not v1.coreSelect or not v1.coreSelect.font then
		if v1.coreMessage and v1.coreMessage.font then
			v1.coreSelect.font = v1.coreMessage.font
		else
			local v25 = FontResolver.resolve("src/data/font/Galmuri9WS.fnt")

			if love.filesystem.getInfo(v25) then
				local ok13, res13 = pcall(fn2, v25)

				if ok13 and res13 then
					v1.coreSelect.font = res13
				end
			end

			if not v1.coreSelect.font and v1.infoOverlay and v1.infoOverlay.text then
				v1.coreSelect.font = v1.infoOverlay.text.titleFont or v1.fontTitle
			end
		end
	end

	if v1.heartNumber then
		local v26 = FontResolver.resolve("src/data/font/Galmuri9WS.fnt")
		local fileInfo = love.filesystem.getInfo(v26)
		local v27 = false

		if fileInfo then
			local ok14, res14 = pcall(fn2, v26)

			if ok14 and res14 then
				v1.heartNumber.font = res14
				v27 = true
			end
		end

		if not v27 then
			local v28 = FontResolver.resolve("src/data/font/Galmuri9W.fnt")

			if love.filesystem.getInfo(v28) then
				local ok15, res15 = pcall(fn2, v28)

				if ok15 and res15 then
					v1.heartNumber.font = res15
				end
			end
		end
	end

	function M.reloadLanguageFonts(self)
		local loaded = package.loaded and package.loaded["src.ui.imprint"]

		if loaded and loaded.reloadLanguageFonts then
			loaded.reloadLanguageFonts()
		end

		self = self or v1

		if not self then
			return
		end

		local function fn7(a1, a2)
			local v53 = FontResolver.resolve(a1)

			if type(v53) == "string" and v53 ~= "" and love.filesystem.getInfo(v53) then
				local v54 = tostring(v53):lower()
				local v55 = v54:match("%.ttf$") ~= nil or v54:match("%.otf$") ~= nil
				local v56
				local v57

				if not v55 then
					v56, v57 = pcall(fn2, v53)
				else
					v56, v57 = pcall(love.graphics.newFont, v53, a2 or 10, s2)

					if v56 and v57 and v57.setFilter then
						v57:setFilter("nearest", "nearest")
					end
				end

				if v56 and v57 then
					if _G.maybeRegisterSLineTtfTextEffect then
						_G.maybeRegisterSLineTtfTextEffect(v57, a1, v53, _G.currentGameLang or "ko")
					end

					return v57, v53
				end
			end

			return nil, v53
		end

		local function fn8(a1)
			if type(a1) ~= "string" or a1 == "" then
				return nil
			end

			if love.filesystem.getInfo(a1) then
				local ok16, res16 = pcall(fn2, a1)

				if ok16 and res16 then
					return res16
				end
			end

			return nil
		end

		local function fn9(a1, a2)
			if type(a1) ~= "string" or a1 == "" or not love.filesystem.getInfo(a1) then
				return nil
			end

			local v53 = tostring(a1):lower()
			local v54
			local v55

			if not v53:match("%.ttf$") and not v53:match("%.otf$") then
				v54, v55 = pcall(fn2, a1)
			else
				v54, v55 = pcall(love.graphics.newFont, a1, a2 or 10, s2)
			end

			if v54 and v55 then
				v55:setFilter("nearest", "nearest")

				return v55
			end

			return nil
		end

		local function fn10(a1, a2, a3)
			if a1 and _G.registerChineseLatinFallbackFont then
				local v53 = _G.resolveChineseLatinFallbackPath and _G.resolveChineseLatinFallbackPath(a2) or a2

				_G.registerChineseLatinFallbackFont(a1, fn9(v53, a3))
			end

			return a1
		end

		local function fn11(a1, a2)
			if a1 and a2 and a1.setFallbacks then
				pcall(a1.setFallbacks, a1, a2)
			end

			return a1
		end

		if FontResolver.isChinese() then
			if _G.clearChineseShadowFonts then
				_G.clearChineseShadowFonts()
			end

			local v29 = fn10(fn3(10, false), "src/data/font/Galmuri9W.fnt", 10)
			local v30 = fn10(fn3(10, false), "src/data/font/Galmuri9W.fnt", 10)
			local v31 = fn10(fn3(10, true), "src/data/font/Galmuri9WS.fnt", 10)
			local v32 = fn10(fn3(10, false), "src/data/font/Galmuri7W.fnt", 10)
			local v33 = fn10(fn3(10, true), "src/data/font/Galmuri9WS.fnt", 10)
			local v34 = fn9("src/data/font/Galmuri7WS.fnt", 10)
			local v35 = fn9("src/data/font/Galmuri9W.fnt", 10)
			local v36 = fn9("src/data/font/Galmuri9WS.fnt", 10)
			local v37 = fn9("src/data/font/Galmuri7W.fnt", 10)
			local v38 = v36 or v35
			local v39 = v35 or v36

			if v29 then
				self.fontInfo = {
					priority = 0,
					kind = "vector",
					path = s1
				}
				self.fontPath = s1
				self.fontKind = "vector"
				self.fontScale = 1
				self.fontTitleScale = 1
				self.font = v29
				self.fontTitle = v30 or v29
				self.fontBattlefieldTitle = v30 or v29
				self.fontPauseTitle = v30 or v29
				self.fontStageSelectTitle = v30 or v29
				self.fontClassCard = v29
				self.fontGameOver = v31 or v29
				self.fontCoin = v37 or v32 or v29
				self.fontCoinScale = 1
				self.fontJackpot = v37 or v32 or v29
				self.fontJackpotScale = 1
				self.fontShopTitle = v34 or v33 or v29
				self.fontShopTitleScale = 1

				if v39 then
					self.combatNumberFont = v39
				end

				if self.classCard then
					self.classCard.font = v29
				end

				if self.infoOverlay and self.infoOverlay.text then
					self.infoOverlay.text.titleFont = v31 or v30 or v29
					self.infoOverlay.text.bodyFont = v31 or v29
				end

				if self.itemShop and self.itemShop.itemLayout then
					self.itemShop.itemLayout.priceFont = v33 or v29
					self.itemShop.itemLayout.nameFont = v31 or v29
					self.itemShop.itemLayout.effectFont = v31 or v29
				end

				if self.coreMessage then
					self.coreMessage.font = v31 or v29
				end

				if self.waveLabel then
					self.waveLabel.font = v31 or v29
				end

				if self.coreCountDisplay then
					self.coreCountDisplay.font = v31 or v29
				end

				if v38 and self.goldDisplay then
					self.goldDisplay.font = v38
				end

				if v38 and self.jungsuDisplay then
					self.jungsuDisplay.font = v38
				end

				if self.maxUnit then
					self.maxUnit.font = v31 or v29

					if self.maxUnit.waveText then
						self.maxUnit.waveText.font = v31 or v29
					end
				end

				if self.coreSelect then
					self.coreSelect.font = v31 or v29
				end

				if v38 and self.heartNumber then
					self.heartNumber.font = v38
					self.heartNumber.popupFont = v38
				end
			end

			return
		end

		if _G.clearChineseShadowFonts then
			_G.clearChineseShadowFonts()
		end

		local v40 = (_G.currentGameLang or "ko") == "ja"
		local v41 = v40 and fn8("src/data/font/Galmuri9W.fnt") or nil
		local v42 = v40 and fn8("src/data/font/Galmuri9WS.fnt") or nil
		local v43 = v40 and fn8("src/data/font/Galmuri7W.fnt") or nil
		local v44 = v40 and fn8("src/data/font/Galmuri7WS.fnt") or nil
		local v45, v46 = fn7("src/data/font/Galmuri9W.fnt")

		if v45 then
			fn11(v45, v41)

			local v47 = tostring(v46):lower()
			local v48 = (v47:match("%.ttf$") or v47:match("%.otf$")) and "vector" or "bmfont"

			self.fontInfo = {
				priority = 0,
				path = v46,
				kind = v48
			}
			self.fontPath = v46
			self.fontKind = v48
			self.font = v45
			self.fontTitle = v45
			self.fontBattlefieldTitle = v45
			self.fontPauseTitle = v45
			self.fontStageSelectTitle = v45
			self.fontClassCard = v45

			if self.classCard then
				self.classCard.font = v45
			end
		end

		local v49 = fn7("src/data/font/Galmuri9WS.fnt")

		if v49 then
			fn11(v49, v42 or v41)

			self.fontGameOver = v49

			if self.infoOverlay and self.infoOverlay.text then
				self.infoOverlay.text.titleFont = v49
				self.infoOverlay.text.bodyFont = v49
			end

			if self.itemShop and self.itemShop.itemLayout then
				self.itemShop.itemLayout.priceFont = v49
				self.itemShop.itemLayout.nameFont = v49
				self.itemShop.itemLayout.effectFont = v49
			end

			if self.coreMessage then
				self.coreMessage.font = v49
			end

			if self.waveLabel then
				self.waveLabel.font = v49
			end

			if self.coreCountDisplay then
				self.coreCountDisplay.font = v49
			end

			if self.jungsuDisplay then
				self.jungsuDisplay.font = v49
			end

			if self.coreSelect then
				self.coreSelect.font = v49
			end

			if self.heartNumber then
				self.heartNumber.font = v49
			end
		end

		local v50 = v49 or v45

		if self.maxUnit and v50 then
			self.maxUnit.font = v50

			if self.maxUnit.waveText then
				self.maxUnit.waveText.font = v50
			end
		end

		local v51 = fn7("src/data/font/Galmuri7W.fnt")

		if v51 then
			fn11(v51, v43 or v41)

			self.fontCoin = v51
			self.fontCoinScale = 8 / math.max(1, v51:getHeight())
			self.fontJackpot = v51
		end

		local v52 = fn7("src/data/font/Galmuri7WS.fnt") or v51

		if v52 then
			fn11(v52, v44 or v43 or v41)

			self.fontShopTitle = v52
		end
	end

	return v1
end

return M
