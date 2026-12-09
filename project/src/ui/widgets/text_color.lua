-- Submodule: src.ui.widgets.text_color

local M = {
	drawTerms = function(a1, a2, a3, distFn)
		if not a2 then
			distFn(a1, a3)

			return
		end

		local v1 = 1

		while v1 <= #a1 do
			local v2
			local v3
			local v4

			for k, v in pairs(a2) do
				local v5, v6 = a1:find(k, v1, true)

				if v5 and (not v2 or v5 < v2 or v5 == v2 and v3 < v6) then
					v2, v3, v4 = v5, v6, v
				end
			end

			if not v2 then
				distFn(a1:sub(v1), a3)

				break
			end

			if v1 < v2 then
				distFn(a1:sub(v1, v2 - 1), a3)
			end

			distFn(a1:sub(v2, v3), {
				v4[1],
				v4[2],
				v4[3],
				(v4[4] or 1) * (a3[4] or 1)
			})

			v1 = v3 + 1
		end
	end,
	TERM_COLOR = {
		1,
		0.86,
		0.45,
		1
	},
	GRADES = {
		"normal",
		"advanced",
		"special",
		"rare",
		"legendary",
		"prism"
	}
}

local function fn1(a1)
	if a1 >= 192 and a1 <= 222 and a1 ~= 215 then
		return a1 + 32
	end

	if a1 >= 256 and a1 <= 311 or a1 >= 330 and a1 <= 375 then
		return a1 % 2 == 0 and a1 + 1 or a1
	end

	if a1 >= 313 and a1 <= 328 or a1 >= 377 and a1 <= 382 then
		return a1 % 2 == 1 and a1 + 1 or a1
	end

	if a1 >= 1040 and a1 <= 1071 then
		return a1 + 32
	end

	if a1 >= 1024 and a1 <= 1039 then
		return a1 + 80
	end

	return a1
end

function M.lower(self)
	self = tostring(self or ""):gsub("[\xC0-\xDF][\x80-\xBF]", function(a1)
		local v1, v2 = a1:byte(1, 2)
		local v3 = (v1 - 192) * 64 + (v2 - 128)
		local v4 = fn1(v3)

		if v4 == v3 or v4 > 2047 then
			return a1
		end

		return string.char(192 + math.floor(v4 / 64), 128 + v4 % 64)
	end)

	return (self:gsub("%u", string.lower))
end

local function fn2(a1, a2)
	local v1 = a1:byte(a2)

	if not v1 then
		return false
	end

	if v1 >= 48 and v1 <= 57 or v1 >= 65 and v1 <= 90 or v1 >= 97 and v1 <= 122 then
		return true
	end

	local v2 = a2

	while v2 > 1 and v1 >= 128 and v1 <= 191 do
		v2 = v2 - 1
		v1 = a1:byte(v2)
	end

	return v1 >= 195 and v1 <= 212
end

local function fn3(a1, a2)
	if a2 then
		return fn2(a1, 1)
	end

	return fn2(a1, #a1)
end

local s1 = {}

local function fn4(a1)
	local v1 = s1[a1]

	if v1 then
		return v1
	end

	local Language = require("src.data.language")

	local function fn5(a2)
		local text = Language.getText(a2, a1)

		if type(text) ~= "string" or text == a2 then
			return ""
		end

		return text
	end

	local candidates = {}
	local seen = {}

	local function fn6(a2, a3, a4)
		a2 = tostring(a2 or ""):gsub("^%s+", ""):gsub("%s+$", "")

		if a2 == "" then
			return
		end

		local v5 = M.lower(a2)

		if seen[v5] then
			return
		end

		seen[v5] = true
		candidates[#candidates + 1] = {
			low = v5,
			len = #v5,
			kind = a3,
			grade = a4,
			leftCased = fn3(a2, true),
			rightCased = fn3(a2, false)
		}
	end

	for i in fn5("upgrade.grade_terms"):gmatch("[^;]+") do
		local v2, v3 = i:match("^%s*([%a]+)%s*:(.*)$")

		if v2 then
			for j in v3:gmatch("[^,]+") do
				fn6(j, "grade", v2)
			end
		end
	end

	for k, item in ipairs(M.GRADES) do
		fn6(Language.getGradeLabel(item, nil, a1), "grade", item)
	end

	fn6(fn5("rarity_title"), "plain")

	for idx in fn5("upgrade.highlight_terms"):gmatch("[^|]+") do
		fn6(idx, "term")
	end

	table.sort(candidates, function(a, b)
		if a.len ~= b.len then
			return a.len > b.len
		end

		return a.low < b.low
	end)

	local v4 = {
		entries = candidates
	}

	s1[a1] = v4

	return v4
end

function M.resetLexicons()
	s1 = {}
end

local s2 = {}
local count = 0

function M.segments(self, a1, a2, a3)
	self = tostring(self or "")
	a1 = a1 or _G.currentGameLang or "ko"

	local v1 = a1 .. (a2 and "\x01" or "\x02") .. self
	local entries = fn4(a1).entries

	if a3 and #a3 > 0 then
		v1 = v1 .. "\x03" .. table.concat(a3, "\x03")

		local candidates = {}

		for i, item in ipairs(a3) do
			item = tostring(item)

			if item ~= "" then
				candidates[#candidates + 1] = {
					kind = "term",
					low = M.lower(item),
					len = #item,
					leftCased = fn3(item, true),
					rightCased = fn3(item, false)
				}
			end
		end

		for j, entry in ipairs(entries) do
			candidates[#candidates + 1] = entry
		end

		entries = candidates
	end

	local v2 = s2[v1]

	if v2 then
		return v2
	end

	local v3 = M.lower(self)
	local list = {}
	local v4 = 1
	local v5 = 1
	local count2 = #self

	while v4 <= count2 do
		local v6

		for k, entry2 in ipairs(entries) do
			if (a2 or entry2.kind ~= "term") and v3:sub(v4, v4 + entry2.len - 1) == entry2.low and (not entry2.leftCased or not fn2(self, v4 - 1)) and (not entry2.rightCased or not fn2(self, v4 + entry2.len)) then
				v6 = entry2

				break
			end
		end

		if v6 and v6.kind == "plain" then
			v4 = v4 + v6.len
		elseif v6 then
			if v5 < v4 then
				list[#list + 1] = {
					kind = "plain",
					text = self:sub(v5, v4 - 1)
				}
			end

			list[#list + 1] = {
				kind = v6.kind,
				grade = v6.grade,
				text = self:sub(v4, v4 + v6.len - 1)
			}
			v4 = v4 + v6.len
			v5 = v4
		else
			local v7 = self:byte(v4)

			v4 = v4 + (v7 >= 240 and 4 or v7 >= 224 and 3 or v7 >= 192 and 2 or 1)
		end
	end

	if v5 <= count2 then
		list[#list + 1] = {
			kind = "plain",
			text = self:sub(v5)
		}
	end

	if count > 2000 then
		s2, count = {}, 0
	end

	s2[v1] = list
	count = count + 1

	return list
end

function M.drawRich(a1, a2, a3, a4)
	a4 = a4 or {}

	local lg = love.graphics
	local font = a4.font or lg.getFont()
	local scale = a4.scale or 1
	local measure = a4.measure or function(a5)
		return font:getWidth(a5) * scale
	end
	local color = a4.color or {
		1,
		1,
		1,
		1
	}
	local v1 = color[4] or 1
	local v2 = (require("src.data.constants").unitGrades or {}).colors or {}
	local RarityText = require("src.ui.effects").rarity_text
	local v3 = a2
	local prevFont = lg.getFont()

	lg.setFont(font)

	local function fn5(a5, color2)
		lg.setColor(color2[1], color2[2], color2[3], (color2[4] or 1) * (color2 == color and 1 or v1))
		lg.print(a5, math.floor(v3), math.floor(a3), 0, scale, scale)

		v3 = v3 + measure(a5)
	end

	for i, segment in ipairs(M.segments(a1, a4.lang, a4.terms, a4.extra)) do
		if segment.kind == "grade" then
			local grade = v2[segment.grade] or color

			lg.setColor(grade[1], grade[2], grade[3], v1)

			if not RarityText.draw(segment.text, math.floor(v3), math.floor(a3), segment.grade, v1, scale, scale, {
				font = font
			}) then
				lg.print(segment.text, math.floor(v3), math.floor(a3), 0, scale, scale)
			end

			v3 = v3 + measure(segment.text)
		elseif segment.kind == "term" then
			fn5(segment.text, a4.termColor or M.TERM_COLOR)
		elseif a4.numberColor then
			local text = segment.text
			local v4 = 1

			while v4 <= #text do
				local v5, v6 = text:find("%d+", v4)

				if not v5 then
					fn5(text:sub(v4), color)

					break
				end

				if v4 < v5 then
					fn5(text:sub(v4, v5 - 1), color)
				end

				fn5(text:sub(v5, v6), a4.numberColor)

				v4 = v6 + 1
			end
		else
			fn5(segment.text, color)
		end
	end

	lg.setFont(prevFont)

	return v3 - a2
end

return M
