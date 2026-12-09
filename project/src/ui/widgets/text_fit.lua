-- Submodule: src.ui.widgets.text_fit

local scrolling_text = require("src.ui.widgets.scrolling_text")
local text_wrap = require("src.ui.widgets.text_wrap")

local M = {}
local s1 = {}
local proxy = setmetatable({}, {
	__mode = "k"
})

function M.smallFont(lang, a1)
	lang = lang or _G.currentGameLang or "ko"

	local FontResolver = require("src.data.font_resolver")
	local v1 = a1 and FontResolver.styleOf(a1) == "shadow"
	local v2 = lang .. (v1 and ":ws" or ":w")
	local v3 = s1[v2]

	if v3 == nil then
		v3 = false

		if not FontResolver.isChinese(lang) then
			local v4 = FontResolver.resolve(v1 and "src/data/font/Galmuri7WS.fnt" or "src/data/font/Galmuri7W.fnt", lang)
			local ok, res = pcall(love.graphics.newFont, v4)

			if ok and res then
				res:setFilter("nearest", "nearest")
				FontResolver.attachFallbacks(res, v4)

				v3 = {
					font = res,
					scale = res:getHeight() >= 12 and 0.5 or 1
				}
			end
		end

		s1[v2] = v3
	end

	if not v3 then
		return nil
	end

	return v3.font, v3.scale
end

local s2 = "­"

local function fn1(a1)
	return (a1:gsub(s2, ""))
end

local function fn2(lang)
	return lang == "ja" or require("src.data.font_resolver").isChinese(lang)
end

local function fn3(a1, a2, fn, lang)
	if fn2(lang) then
		local v1 = text_wrap.wrap(fn1(a1), a2, fn)

		return #v1 <= 2 and v1 or nil
	end

	local list = {}

	for i in a1:gmatch("%S+") do
		list[#list + 1] = i
	end

	local function fn8(a3, a4)
		local v14 = fn(a3)
		local v15 = fn(a4)

		if v14 <= a2 and v15 <= a2 then
			return math.max(v14, v15)
		end
	end

	local v2
	local v3
	local v4

	for j = 1, #list - 1 do
		local v5 = fn1(table.concat(list, " ", 1, j))
		local v6 = fn1(table.concat(list, " ", j + 1))
		local v7 = fn8(v5, v6)

		if v7 then
			if list[j]:sub(-1) == "/" then
				v4 = v4 or {
					v5,
					v6
				}
			end

			if not v3 or v7 < v3 then
				v2, v3 = {
					v5,
					v6
				}, v7
			end
		end
	end

	if v4 or v2 then
		return v4 or v2
	end

	for k, item in ipairs(list) do
		local v8 = 1

		while true do
			local v9, v10 = item:find(s2, v8, true)

			if not v9 then
				break
			end

			local joined = table.concat(list, " ", 1, k - 1)
			local joined2 = table.concat(list, " ", k + 1)
			local v11 = fn1((joined ~= "" and joined .. " " or "") .. item:sub(1, v9 - 1)) .. "-"
			local v12 = fn1(item:sub(v10 + 1) .. (joined2 ~= "" and " " .. joined2 or ""))
			local v13 = fn8(v11, v12)

			if v13 and (not v3 or v13 < v3) then
				v2, v3 = {
					v11,
					v12
				}, v13
			end

			v8 = v10 + 1
		end
	end

	return v2
end

local function fn4(a1, a2, a3, scale, maxLines, lang)
	local function fn(a4)
		return math.ceil(a3:getWidth(a4) * scale)
	end

	local v1 = fn1(a1)

	if a2 >= fn(v1) then
		return {
			v1
		}
	end

	if maxLines >= 2 then
		return fn3(a1, a2, fn, lang)
	end

	return nil
end

function M.fit(a1, a2, a3, a4)
	a4 = a4 or {}
	a1 = tostring(a1 or "")
	a2 = math.max(1, math.floor(tonumber(a2) or 1))

	local maxLines2 = a4.maxLines or 1
	local lang = a4.lang or _G.currentGameLang or "ko"
	local scale2 = tonumber(a4.scale) or 1
	local steps = a4.steps
	local maxH = tonumber(a4.maxH)
	local v1 = a4.allowSmall ~= false
	local v2 = proxy[a3]

	if not v2 then
		v2 = {}
		proxy[a3] = v2
	end

	local v3 = a1 .. "\x00" .. a2 .. "\x00" .. maxLines2 .. "\x00" .. lang .. "\x00" .. scale2 .. "\x00" .. (steps and table.concat(steps, ",") or "") .. "\x00" .. tostring(maxH) .. (v1 and "" or "\x00nosmall")
	local v4 = v2[v3]

	if v4 then
		return v4
	end

	local v5 = {
		scale2
	}

	for i, step in ipairs(steps or {}) do
		v5[#v5 + 1] = step
	end

	local function fn8(a5, scale4, maxLines3)
		if not maxH then
			return true
		end

		return math.ceil(a5:getHeight() * scale4) * maxLines3 + (maxLines3 - 1) * 2 <= maxH
	end

	for maxLines = 1, math.min(2, maxLines2) do
		for j, scale in ipairs(v5) do
			if fn8(a3, scale, maxLines) then
				local lines = fn4(a1, a2, a3, scale, maxLines, lang)

				if lines and fn8(a3, scale, #lines) then
					v4 = {
						font = a3,
						scale = scale,
						lines = lines
					}

					break
				end
			end
		end

		if v4 then
			break
		end
	end

	if not v4 and v1 then
		local v6, scale3 = M.smallFont(lang, a3)
		local lines2 = v6 and v6 ~= a3 and fn4(a1, a2, v6, scale3, maxLines2, lang)

		if lines2 then
			v4 = {
				small = true,
				font = v6,
				scale = scale3,
				lines = lines2
			}
		end
	end

	v4 = v4 or {
		scale = 1,
		scroll = true,
		font = a3,
		lines = {
			fn1(a1)
		}
	}

	local v7 = 0

	for k, line in ipairs(v4.lines) do
		v7 = math.max(v7, math.ceil(v4.font:getWidth(line) * v4.scale))
	end

	v4.width = math.min(v7, a2)
	v4.maxW = a2
	v2[v3] = v4

	return v4
end

function M.titleLines(self, a1, fn, a2)
	a2 = a2 or {}

	local tailW = tonumber(a2.tailW) or 0
	local lang = a2.lang or _G.currentGameLang or "ko"

	self = tostring(self or "")

	local v1 = fn1(self)

	local function fn8(a3)
		local v16 = 0

		for i2, item2 in ipairs(a3) do
			v16 = math.max(v16, fn(item2) + (i2 == #a3 and tailW or 0))
		end

		return a3, math.ceil(v16)
	end

	if a1 >= fn(v1) + tailW then
		return fn8({
			v1
		})
	end

	local v2 = fn2(lang)
	local list = {}

	for i in self:gmatch("%S+") do
		list[#list + 1] = i
	end

	if not v2 then
		local v3
		local v4

		for j = 1, #list - 1 do
			local v5 = fn1(table.concat(list, " ", 1, j))
			local v6 = fn1(table.concat(list, " ", j + 1))
			local v7 = fn(v5)
			local v8 = fn(v6) + tailW

			if v7 <= a1 and v8 <= a1 then
				if list[j]:sub(-1) == "/" then
					return fn8({
						v5,
						v6
					})
				end

				local v9 = fn1(list[j]):match("^[%z\x01-\x7F\xC2-\xF4][\x80-\xBF]*$") ~= nil
				local v10 = math.max(v7, v8) + (v9 and 100000 or 0)

				if not v4 or v10 < v4 then
					v3, v4 = {
						v5,
						v6
					}, v10
				end
			end
		end

		if v3 then
			return fn8(v3)
		end
	end

	local v11 = a1

	if not v2 then
		for k, item in ipairs(list) do
			v11 = math.max(v11, fn(fn1(item)))
		end
	end

	local v12 = text_wrap.wrap(v1, v11, fn)
	local v13 = v12[#v12]

	if tailW > 0 and v13 and v11 < fn(v13) + tailW then
		local v14, v15 = v13:match("^(.*%S)%s+(%S+)$")

		if v14 then
			v12[#v12] = v14
			v12[#v12 + 1] = v15
		end
	end

	return fn8(v12)
end

function M.draw(slotMachine, a1, a2, a3, a4, a5)
	a5 = a5 or {}

	local lg = love.graphics
	local prevFont = lg.getFont()
	local font = slotMachine.font
	local scale = slotMachine.scale or 1

	lg.setFont(font)

	local v1 = math.ceil(font:getHeight() * scale)
	local v2 = v1 + (a5.lineGap or 2)
	local v3 = v1 + (#slotMachine.lines - 1) * v2
	local v4 = a2 + math.floor((a4 - v3) * 0.5 + 0.5) + (a5.dy or 0)

	if slotMachine.small then
		v4 = v4 + 1
	end

	if slotMachine.scroll then
		local scrollInset = a5.scrollInset or 0

		slotMachine.scrollState = scrolling_text.drawHorizontal(slotMachine.scrollState, a5.key or slotMachine.lines[1], slotMachine.lines[1], a1 + scrollInset, v4, a3 - scrollInset * 2, v1 * 2, {
			font = font,
			inkTop = math.ceil(v1 * 0.75)
		})
	else
		for i, line in ipairs(slotMachine.lines) do
			local v5 = math.ceil(font:getWidth(line) * scale)
			local v6 = a1

			if a5.align == "center" then
				v6 = a1 + math.floor((a3 - v5) * 0.5 + 0.5)
			elseif a5.align == "right" then
				v6 = a1 + a3 - v5
			end

			lg.print(line, v6, v4 + (i - 1) * v2, 0, scale, scale)
		end
	end

	if prevFont then
		lg.setFont(prevFont)
	end
end

function M.fitBlock(a1, a2, a3, a4, a5)
	a5 = a5 or {}
	a1 = fn1(tostring(a1 or ""))
	a2, a3 = math.max(1, math.floor(a2)), math.max(1, math.floor(a3))

	local lang = a5.lang or _G.currentGameLang or "ko"
	local height = a4:getHeight()
	local lineH = a5.lineH or height + 2
	local inkBottomPx = math.max(0, tonumber(a5.inkBottomPx) or 0)
	local v1 = proxy[a4]

	if not v1 then
		v1 = {}
		proxy[a4] = v1
	end

	local v2 = "block\x00" .. a1 .. "\x00" .. a2 .. "\x00" .. a3 .. "\x00" .. lineH .. "\x00" .. lang .. "\x00" .. tostring(a5.wrap) .. "\x00" .. tostring(a5.allowSmall ~= false) .. "\x00" .. tostring(a5.inkBottomPx)
	local v3 = v1[v2]

	if v3 then
		return v3
	end

	local function fn8(a6, scale2)
		if a5.wrap then
			return a5.wrap(a1, a2, {
				font = a6,
				scale = scale2
			})
		end

		return text_wrap.wrap(a1, a2, function(a7)
			return math.ceil(a6:getWidth(a7) * scale2)
		end)
	end

	local lines = fn8(a4, 1)

	if a3 >= (#lines - 1) * lineH + height + inkBottomPx then
		v3 = {
			scale = 1,
			font = a4,
			lines = lines,
			lineH = lineH
		}
	elseif a5.allowSmall ~= false then
		local v4, scale = M.smallFont(lang, a4)

		if v4 and v4 ~= a4 then
			local v5 = math.ceil(v4:getHeight() * scale)
			local v6 = v5 + math.max(1, lineH - height)
			local lines2 = fn8(v4, scale)

			if a3 >= (#lines2 - 1) * v6 + v5 + inkBottomPx * scale + 1 then
				v3 = {
					small = true,
					font = v4,
					scale = scale,
					lines = lines2,
					lineH = v6
				}
			end
		end
	end

	v3 = v3 or {
		scroll = true,
		scale = 1,
		font = a4,
		lines = lines,
		lineH = lineH,
		text = a1
	}
	v3.wrap = a5.wrap

	if a5.inkBottomPx ~= nil then
		v3.inkBottomPx = inkBottomPx
	end

	v1[v2] = v3

	return v3
end

function M.drawBlock(slotMachine, a1, a2, a3, a4, a5)
	a5 = a5 or {}

	local lg = love.graphics
	local prevFont = lg.getFont()
	local v1

	lg.setFont(slotMachine.font)

	if slotMachine.scroll then
		local font = slotMachine.font
		local height = font:getHeight()
		local prevR, prevG, prevB, prevA = lg.getColor()
		local scrollState = slotMachine.scrollState

		if a5.manual then
			scrollState = a5.scrollState
		end

		v1 = scrolling_text.draw(scrollState, a5.key or slotMachine.text, slotMachine.text, a1, a2, a3, a4, {
			font = font,
			lineGapPx = slotMachine.lineH - height,
			width = a3,
			manual = a5.manual,
			wholeLines = a5.wholeLines,
			offset = a5.offset,
			speedPxPerSec = a5.speedPxPerSec,
			topHoldSec = a5.topHoldSec,
			bottomHoldSec = a5.bottomHoldSec,
			bodyColor = {
				prevR,
				prevG,
				prevB,
				prevA
			},
			inkBottomPx = a5.inkBottomPx or slotMachine.inkBottomPx or 1,
			wrap = slotMachine.wrap or function(a6, a7)
				return text_wrap.wrap(a6, a7, function(a8)
					return font:getWidth(a8)
				end)
			end,
			draw = a5.draw or function(a6, a7, a8, a9)
				local bodyColor = a9.bodyColor

				lg.setColor(bodyColor[1], bodyColor[2], bodyColor[3], bodyColor[4])
				lg.print(a6, a7, a8)
			end
		})

		if not a5.manual then
			slotMachine.scrollState = v1
		end

		lg.setColor(prevR, prevG, prevB, prevA)
	else
		local v2 = a2 + (slotMachine.small and 1 or 0)

		for i, line in ipairs(slotMachine.lines) do
			if not a5.draw then
				lg.print(line, a1, v2 + (i - 1) * slotMachine.lineH, 0, slotMachine.scale, slotMachine.scale)
			else
				local prevR2, prevG2, prevB2, prevA2 = lg.getColor()

				a5.draw(line, a1, v2 + (i - 1) * slotMachine.lineH, {
					font = slotMachine.font,
					scale = slotMachine.scale,
					width = a3,
					bodyColor = {
						prevR2,
						prevG2,
						prevB2,
						prevA2
					}
				})
				lg.setColor(prevR2, prevG2, prevB2, prevA2)
			end
		end
	end

	if prevFont then
		lg.setFont(prevFont)
	end

	return v1
end

local function fn5(a1)
	if a1 >= 97 and a1 <= 122 then
		return a1 - 32
	end

	if a1 >= 224 and a1 <= 254 and a1 ~= 247 then
		return a1 - 32
	end

	if a1 == 255 then
		return 376
	end

	if a1 == 305 then
		return 73
	end

	if a1 == 383 then
		return 83
	end

	if a1 >= 256 and a1 <= 382 then
		local v1 = a1 >= 313 and a1 <= 328 or a1 >= 377

		if a1 == 312 or a1 == 329 then
			return a1
		end

		if v1 then
			return a1 % 2 == 0 and a1 - 1 or a1
		end

		return a1 % 2 == 1 and a1 - 1 or a1
	end

	if a1 >= 1072 and a1 <= 1103 then
		return a1 - 32
	end

	if a1 >= 1104 and a1 <= 1119 then
		return a1 - 80
	end

	return a1
end

local function fn6(a1)
	if a1 < 128 then
		return string.char(a1)
	end

	if a1 < 2048 then
		return string.char(192 + math.floor(a1 / 64), 128 + a1 % 64)
	end

	return string.char(224 + math.floor(a1 / 4096), 128 + math.floor(a1 / 64) % 64, 128 + a1 % 64)
end

local function fn7(a1)
	local v1, v2, v3 = a1:byte(1, 3)
	local v4

	if v1 < 128 then
		v4 = v1
	elseif v1 < 224 and v2 then
		v4 = (v1 - 192) * 64 + (v2 - 128)
	elseif v1 < 240 and v3 then
		v4 = ((v1 - 224) * 64 + (v2 - 128)) * 64 + (v3 - 128)
	else
		return a1
	end

	if v4 == 223 then
		return "SS"
	end

	local v5 = fn5(v4)

	return v5 == v4 and a1 or fn6(v5)
end

local s3 = {}
local s4 = {}

function M.upper(self, a1)
	self = tostring(self or "")

	local v1 = (a1 or rawget(_G, "currentGameLang")) == "tr"
	local v2 = v1 and s4 or s3
	local v3 = v2[self]

	if v3 then
		return v3
	end

	local v4 = (v1 and self:gsub("i", "İ") or self):gsub("[%z\x01-\x7F\xC2-\xF4][\x80-\xBF]*", fn7)

	v2[self] = v4

	return v4
end

return M
