-- Submodule: src.ui.flow.abyss_doors

local M = {}
local s1 = 2
local s2 = {
	0.20392156862745098,
	0.15294117647058825,
	0.18823529411764706
}
local s3 = {
	0.4549019607843137,
	0.3607843137254902,
	0.34509803921568627
}
local s4 = {
	0.5882352941176471,
	0.24313725490196078,
	0.1568627450980392
}
local s5 = {
	0.7333333333333333,
	0.6784313725490196,
	0.5215686274509804
}

local function fn1(a1)
	return _G.currentGameLang or a1 and a1.menuSettings and a1.menuSettings.language or "ko"
end

local function fn2(a1, a2)
	return require("src.data.language").getText(a2, fn1(a1))
end

local function fn3(a1)
	return tonumber(a1:sub(1, 2), 16) / 255, tonumber(a1:sub(3, 4), 16) / 255, tonumber(a1:sub(5, 6), 16) / 255
end

local function fn4(a1)
	a1 = math.max(0, math.min(1, a1))

	return 1 - (1 - a1)^3
end

local function fn5(hoverProg)
	hoverProg = math.max(0, math.min(1, hoverProg))

	return hoverProg * hoverProg * (3 - 2 * hoverProg)
end

function M.open(a1, a2)
	local endlessDoorOffer = require("src.game.endless").doorOffer(a2, a1)

	if not endlessDoorOffer or not endlessDoorOffer.doors or not (#endlessDoorOffer.doors > 0) then
		return false
	end

	a2.awakeningModal = {
		t = 0,
		doors = true,
		hoveredIndex = 0,
		depth = endlessDoorOffer.depth,
		options = endlessDoorOffer.doors,
		hoverProg = {}
	}
	a2.absorbMode = false

	if _G.__slotSaveAwakeningChoices then
		__slotSaveAwakeningChoices()
	end

	return true
end

local s6
local s7

local function fn6()
	if s6 == nil then
		local ok, res = pcall(love.graphics.newImage, "src/sprites/background/menu/abyssscroll.png")

		s6 = ok and res or false

		if s6 then
			s6:setFilter("nearest", "nearest")

			local imgW, imgH = s6:getDimensions()
			local v1 = {
				{
					0,
					17
				},
				{
					17,
					94
				},
				{
					111,
					17
				}
			}
			local v2 = {
				{
					0,
					10
				},
				{
					10,
					22
				},
				{
					32,
					11
				}
			}

			s7 = {}

			for i = 1, 3 do
				for j = 1, 3 do
					s7[i * 3 + j] = love.graphics.newQuad(v1[j][1], v2[i][1], v1[j][2], v2[i][2], imgW, imgH)
				end
			end
		end
	end

	return s6 or nil
end

M.MIN_W, M.MIN_H = 34, 21

local function fn7(cx, a1, MIN_W, a2)
	local v1 = fn6()

	if not v1 then
		return
	end

	local lg = love.graphics
	local v2 = {
		17,
		math.max(0, MIN_W - 34),
		17
	}
	local v3 = {
		10,
		math.max(0, a2 - 21),
		11
	}
	local v4 = a1

	for i = 1, 3 do
		local v5 = cx

		for j = 1, 3 do
			if v2[j] > 0 and v3[i] > 0 then
				local qx, qy, qw, qh = s7[i * 3 + j]:getViewport()

				lg.draw(v1, s7[i * 3 + j], v5, v4, 0, s1 * v2[j] / qw, s1 * v3[i] / qh)
			end

			v5 = v5 + v2[j] * s1
		end

		v4 = v4 + v3[i] * s1
	end
end

local function fn8(cx, a1, MIN_W, a2)
	return cx + 13 * s1, a1 + 8 * s1, (MIN_W - 26) * s1, (a2 - 17) * s1
end

local s8

local function fn9()
	if s8 == nil then
		local ok, res = pcall(love.graphics.newShader, "      vec4 effect(vec4 c, Image t, vec2 tc, vec2 sc) { return vec4(c.rgb, c.a * step(0.5, Texel(t, tc).a)); }\n    ")

		s8 = ok and res or false
	end

	return s8 or nil
end

M.drawScroll = fn7

local function fn10(cx, a1, MIN_W, a2, a3)
	local v1 = fn9()

	if not v1 or not (a3 > 0) then
		return
	end

	local lg = love.graphics

	lg.setShader(v1)
	lg.setColor(0.9294117647058824, 0.9019607843137255, 0.9529411764705882, a3)

	for i, item in ipairs({
		{
			-1,
			0
		},
		{
			1,
			0
		},
		{
			0,
			-1
		},
		{
			0,
			1
		}
	}) do
		fn7(cx + item[1] * s1, a1 + item[2] * s1, MIN_W, a2)
	end

	lg.setShader()
end

local function fn11(a1, a2, a3, a4)
	local lg = love.graphics
	local px, py = lg.transformPoint(a1, a2)
	local px2, py2 = lg.transformPoint(a1 + a3, a2 + a4)

	lg.setScissor(math.floor(px + 0.5), math.floor(py + 0.5), math.max(0, math.floor(px2 - px + 0.5)), math.max(0, math.floor(py2 - py + 0.5)))
end

local function fn12(a1, bf)
	local weight = a1.virtual and a1.virtual.W or love.graphics.getWidth()
	local v1 = a1.virtual and a1.virtual.H or love.graphics.getHeight()
	local area = bf.area or {
		y = 0,
		x = 0,
		w = weight,
		h = v1
	}
	local scale = a1.scale or 1
	local v2 = math.floor(12 * scale)
	local v3 = area.y + v2 + math.floor(28 * scale)
	local v4 = area.h - v2 * 2 - math.floor(28 * scale)
	local v5 = math.max(v3, v3 + math.floor(v4 * 0.45 + 0.5) - 20)
	local v6 = v3 + math.floor(v4 * 0.97 + 0.5)

	return area, v5, v6
end

local function fn13(line, fontClassCard, scale)
	local v1 = rawget(_G, "__slotRichTextWidthWithStatIcons")

	return v1 and v1(line, {
		font = fontClassCard,
		scale = scale
	}) or fontClassCard:getWidth(line) * (scale or 1)
end

local function fn14(line, a1, scale, a2, a3, a4, a5)
	local v1 = rawget(_G, "__slotDrawRichTextWithStatIcons")

	love.graphics.setFont(a1)

	if not v1 then
		love.graphics.setColor(a4)
		love.graphics.print(line, a2, a3, 0, scale or 1, scale or 1)
	else
		v1(line, a2, a3, {
			font = a1,
			scale = scale or 1,
			bodyColor = a4,
			numberColor = a5 or a4
		})
	end
end

local function fn15(line, fontClassCard, a1, a2)
	if a1 >= fn13(line, fontClassCard, 1) then
		return fontClassCard, 1
	end

	local v1, v2 = require("src.ui.widgets").text_fit.smallFont(a2, fontClassCard)

	if v1 then
		return v1, v2
	end

	return fontClassCard, 1
end

function M.tribeName(a1, option)
	if option.body == option.gear then
		return fn2(a1, "endless_tribe_" .. option.body .. "_name")
	end

	return (fn2(a1, "endless_alliance_fmt"):gsub("{a}", fn2(a1, "endless_tribe_" .. option.body .. "_short")):gsub("{b}", fn2(a1, "endless_tribe_" .. option.gear .. "_short")))
end

function M.traits(a1, a2)
	local v1 = {
		fn2(a1, "endless_tribe_" .. a2.body .. "_trait")
	}

	if a2.gear ~= a2.body then
		v1[2] = fn2(a1, "endless_tribe_" .. a2.gear .. "_trait")
	end

	return v1
end

function M.rewardText(a1, option)
	local Endless = require("src.game.endless")
	local depth = option.depth or 1

	if option.reward == "gold" then
		return "{gold.png} " .. Endless.doorGold(depth)
	end

	if option.reward == "essence" then
		return "{essence.png} " .. Endless.doorEssence(depth)
	end

	if option.reward == "fate" then
		if type(option.cards) == "table" and #option.cards >= 2 then
			return fn2(a1, "endless_door_fate_both")
		end

		return (fn2(a1, "endless_door_fate_line"):gsub("{card}", option.card == 3 and "A" or "B"))
	end

	if Endless.doorPicks(depth) >= 2 then
		return fn2(a1, "endless_door_core_twice")
	end

	return fn2(a1, "endless_door_core_line")
end

local s9 = {
	deep = {
		0.20392156862745098,
		0.17254901960784313,
		0.4627450980392157
	},
	blood = {
		0.5882352941176471,
		0.10980392156862745,
		0.1568627450980392
	},
	frost = {
		0.1411764705882353,
		0.3607843137254902,
		0.5882352941176471
	},
	ash = {
		0.611764705882353,
		0.2823529411764706,
		0.10196078431372549
	},
	venom = {
		0.1803921568627451,
		0.4235294117647059,
		0.14901960784313725
	},
	royal = {
		0.6274509803921569,
		0.4,
		0.03137254901960784
	},
	shadow = {
		0.3607843137254902,
		0.25098039215686274,
		0.47058823529411764
	},
	sand = {
		0.5333333333333333,
		0.3764705882352941,
		0.1411764705882353
	}
}

local function fn16(a1, a2)
	local AURA = require("src.ui.endless_look").AURA
	local v1, v2, v3 = fn3((AURA[a1.body] or {
		"",
		"58457a"
	})[2])

	return {
		v1 * 0.72,
		v2 * 0.72,
		v3 * 0.72,
		a2
	}
end

local s10 = 8
local s11 = 7
local s12 = 3
local s13 = 4

local function fn17(a1, bf)
	local v1, v2 = fn12(a1, bf)
	local v3 = math.floor((v1.w - s13 * 2 - s12 * 2) / 3)

	return v1, v2, v3
end

local function fn18(a1, weight, a2)
	return math.floor(a1.x + s13 + weight / 2 + (a2 - 1) * (weight + s12) + 0.5)
end

local s14 = {
	{
		-1,
		0
	},
	{
		1,
		0
	},
	{
		0,
		-1
	},
	{
		0,
		1
	}
}

local function fn19(line, fontClassCard, scale, a1, a2, a3, a4)
	local lg = love.graphics
	local v1 = fn13(line, fontClassCard, scale)
	local v2 = math.floor(a1 - v1 / 2 + 0.5)

	lg.setFont(fontClassCard)

	local v3 = 1
	local line2 = ""

	while v3 <= #line do
		local v4, v5 = line:find("{[%w_%-]+%.png}", v3)
		local v6 = line:sub(v3, (v4 or #line + 1) - 1)

		if line2:find("%.png}$") then
			v6 = v6:gsub("^[ \t]+", "")
		end

		if v6 ~= "" then
			local v7 = v2 + fn13(line2, fontClassCard, scale)

			lg.setColor(0.13, 0.1, 0.13, 0.8 * (a3[4] or 1))

			for i, item in ipairs(s14) do
				lg.print(v6, v7 + item[1], a2 + item[2], 0, scale, scale)
			end
		end

		if not v4 then
			break
		end

		line2 = line:sub(1, v5)
		v3 = v5 + 1
	end

	fn14(line, fontClassCard, scale, v2, a2, a3, a4)
end

local function fn20(slotMachine, a1, a2, a3, a4)
	local scale = slotMachine.scale or 1
	local v1 = math.ceil(slotMachine.font:getHeight() * scale) + 2

	for i, line in ipairs(slotMachine.lines) do
		fn19(line, slotMachine.font, scale, a1, a2 + (i - 1) * v1, a3, a4)
	end
end

local function fn21(slotMachine)
	local v1 = math.ceil(slotMachine.font:getHeight() * (slotMachine.scale or 1))

	return v1 + (#slotMachine.lines - 1) * (v1 + 2)
end

local function fn22(a1, fontClassCard, a2, a3, a4)
	local Widgets = require("src.ui.widgets")

	if not a4 then
		local v1 = Widgets.text_fit.fit(a1, a2, fontClassCard, {
			maxLines = 2,
			allowSmall = false,
			lang = a3
		})

		if not v1.scroll then
			local v2 = math.ceil(v1.font:getHeight() * (v1.scale or 1))

			return {
				font = v1.font,
				scale = v1.scale or 1,
				lines = v1.lines,
				lineH = v2 + 2,
				width = v1.width or a2
			}
		end
	end

	local v3, scale = Widgets.text_fit.smallFont(a3, fontClassCard)
	local v4

	v4, scale = v3 or fontClassCard, scale or 1

	local function fn37(a5)
		return math.ceil(v4:getWidth(a5) * scale)
	end

	local list = {}

	for i in a1:gmatch("%S+") do
		if a2 < fn37(i) and i:find("-", 1, true) then
			local v5 = true

			for j in i:gmatch("[^%-]+%-?") do
				list[#list + 1] = {
					j,
					glue = not v5
				}
				v5 = false
			end
		else
			list[#list + 1] = {
				i
			}
		end
	end

	local lines = {}
	local v6 = ""

	for k, item in ipairs(list) do
		local v7 = v6 == "" and item[1] or v6 .. (item.glue and "" or " ") .. item[1]

		if v6 == "" or a2 >= fn37(v7) then
			v6 = v7
		else
			lines[#lines + 1] = v6
			v6 = item[1]
		end
	end

	if v6 ~= "" then
		lines[#lines + 1] = v6
	end

	local v8 = 0

	for i2, item2 in ipairs(lines) do
		v8 = math.max(v8, fn37(item2))
	end

	return {
		small = true,
		font = v4,
		scale = scale,
		lines = lines,
		lineH = math.ceil(v4:getHeight() * scale) + 2,
		width = math.min(a2, v8)
	}
end

local function fn23(slotMachine)
	return math.ceil(slotMachine.font:getHeight() * slotMachine.scale) + (#slotMachine.lines - 1) * slotMachine.lineH
end

local proxy = setmetatable({}, {
	__mode = "k"
})

local function fn24(fontClassCard, scale, line)
	local v1 = proxy[fontClassCard]

	if not v1 then
		v1 = {}
		proxy[fontClassCard] = v1
	end

	local v2 = tostring(scale) .. "\x00" .. line
	local v3 = v1[v2]

	if v3 then
		return v3
	end

	local lg = love.graphics
	local v4 = 4
	local v5 = math.max(1, math.ceil(fn13(line, fontClassCard, scale)) + v4 * 2 + 16)
	local v6 = math.max(1, math.ceil(fontClassCard:getHeight() * scale) + v4 * 2 + 8)
	local v7 = {
		0,
		0,
		math.ceil(fn13(line, fontClassCard, scale)) - 1,
		math.ceil(fontClassCard:getHeight() * scale) - 1
	}
	local ok, res = pcall(lg.newCanvas, v5, v6)

	if ok and res then
		lg.push("all")
		lg.setCanvas(res)
		lg.origin()
		lg.setScissor()
		lg.setShader()
		lg.clear(0, 0, 0, 0)

		if not line:find("{", 1, true) then
			lg.setFont(fontClassCard)
			lg.setColor(1, 1, 1, 1)
			lg.print(line, v4, v4, 0, scale, scale)
		else
			fn14(line, fontClassCard, scale, v4, v4, {
				1,
				1,
				1,
				1
			})
		end

		lg.pop()

		local v8 = res:newImageData()
		local v9 = v5
		local v10 = v6
		local v11 = -1
		local v12 = -1

		for i = 0, v6 - 1 do
			for j = 0, v5 - 1 do
				local pxR, pxG, pxB, pxA = v8:getPixel(j, i)

				if pxA > 0.05 then
					if j < v9 then
						v9 = j
					end

					if v11 < j then
						v11 = j
					end

					if i < v10 then
						v10 = i
					end

					if v12 < i then
						v12 = i
					end
				end
			end
		end

		if v9 <= v11 then
			v7 = {
				v9 - v4,
				v10 - v4,
				v11 - v4,
				v12 - v4
			}
		end

		v8:release()
		res:release()
	end

	v1[v2] = v7

	return v7
end

local function fn25(a1, scale, a2, a3)
	local v1 = {}
	local huge = math.huge
	local v2 = -math.huge

	for i, item in ipairs(a2) do
		local v3 = fn24(a1, scale, item)

		v1[i] = v3
		huge = math.min(huge, (i - 1) * a3 + v3[2])
		v2 = math.max(v2, (i - 1) * a3 + v3[4])
	end

	if huge == math.huge then
		huge, v2 = 0, 0
	end

	return v1, huge, v2 - huge + 1
end

local function fn26(a1, scale, a2, a3, a4, a5, a6, a7, a8, a9, a10)
	local v1, v2, v3 = fn25(a1, scale, a2, a3)
	local v4 = a5 + math.floor((a7 - v3) / 2) - v2

	for i, line in ipairs(a2) do
		local v5 = v1[i]
		local v6 = a4 + math.floor((a6 - (v5[3] - v5[1] + 1)) / 2) - v5[1]
		local v7 = v4 + (i - 1) * a3

		if a9 or line:find("{", 1, true) then
			fn14(line, a1, scale, v6, v7, a8, a9 or a8)
		else
			love.graphics.setFont(a1)

			if a10 then
				love.graphics.setColor(a10)

				for j, item in ipairs({
					{
						-1,
						0
					},
					{
						1,
						0
					},
					{
						0,
						-1
					},
					{
						0,
						1
					}
				}) do
					love.graphics.print(line, v6 + item[1], v7 + item[2], 0, scale, scale)
				end
			end

			love.graphics.setColor(a8)
			love.graphics.print(line, v6, v7, 0, scale, scale)
		end
	end
end

M.blockInk, M.drawCentred, M.inner = fn25, fn26, fn8

local function fn27(a1, bf, a2, fontClassCard, a3)
	a2._banner = a2._banner or {}

	local banner = a2._banner[a3]

	if banner then
		return banner
	end

	local v1, v2, v3 = fn17(a1, bf)
	local v4 = math.floor(v3 / s1)
	local v5 = (v4 - 26) * s1 - s10 * 2
	local v6 = {}
	local v7 = 0
	local v8 = 0
	local v9 = false

	for i, option in ipairs(a2.options) do
		v6[i] = fn22(M.tribeName(a1, option), fontClassCard, v5, a3)
		v9 = v9 or v6[i].small == true
	end

	for j, option2 in ipairs(a2.options) do
		if v9 and not v6[j].small then
			v6[j] = fn22(M.tribeName(a1, option2), fontClassCard, v5, a3, true)
		end

		local v10 = v6[j]
		local v11, v12, v13 = fn25(v10.font, v10.scale, v10.lines, v10.lineH)

		v7 = math.max(v7, v10.width)
		v8 = math.max(v8, v13)
	end

	local weight = math.max(54, math.min(v4, math.ceil((v7 + s10 * 2) / s1) + 26))
	local v14 = 17 + (v8 + s11 * 2) / s1
	local v15 = {
		w = weight,
		h = v14,
		fits = v6
	}

	a2._banner[a3] = v15

	return v15
end

function M.layout(a1, bf, a2, a3)
	local v1, v2, weight = fn17(a1, bf)
	local v3 = fn18(v1, weight, a2)
	local v4 = math.floor(v3 - a3.w * s1 / 2 + 0.5)
	local v5 = v1.y + 66
	local v6 = v5 + a3.h * s1 + 6
	local v7 = math.max(v2 + 38, v6 + 60)

	return {
		x = v4,
		y = v5,
		w = a3.w,
		h = a3.h,
		cx = v3,
		feetY = v7,
		rewardY = v6,
		colW = weight,
		rect = {
			x = v3 - math.floor(weight / 2),
			y = v5 - 2,
			w = weight,
			h = v6 + 18 - (v5 - 2)
		}
	}
end

local function fn28(a1, a2)
	local v1 = fn4(((a1.t or 0) - (a2 - 1) * 0.12) / 0.38)
	local resolving = a1.resolving

	if resolving then
		local v2 = resolving.chosenIndex == a2 and 0.25 or 0

		v1 = v1 * (1 - fn5((resolving.t - v2) / 0.3))
	end

	return v1
end

local function fn29(a1, a2)
	local v1 = fn4(((a1.t or 0) - 0.22 - (a2 - 1) * 0.12) / 0.45)
	local resolving = a1.resolving
	local v2 = 0

	if resolving then
		local v3 = resolving.chosenIndex == a2 and 0.25 or 0

		v2 = fn5((resolving.t - v3) / 0.3)
	end

	return v1, v2, resolving and resolving.chosenIndex ~= a2
end

local function pointInRect(rect, my, rect2)
	return rect and my >= rect.x and my <= rect.x + rect.w and rect2 >= rect.y and rect2 <= rect.y + rect.h
end

function M.update(ui, a1, a2, a3)
	local resolving = a2.resolving

	if resolving then
		resolving.t = resolving.t + a3
		a2.hoveredIndex = 0

		if resolving.t >= resolving.dur then
			local door = require("src.game.endless").chooseDoor(a1, resolving.chosenIndex)

			a1.awakeningModal = nil

			if door and _G.__slotEndlessDoorReward then
				__slotEndlessDoorReward(door)
			end

			if _G.__slotSaveAwakeningChoices then
				__slotSaveAwakeningChoices()
			end
		end

		return
	end

	local mouseX = ui.tooltip and ui.tooltip.mouseX or -1000
	local mouseY = ui.tooltip and ui.tooltip.mouseY or -1000
	local v1 = 0

	for i = 1, #a2.options do
		if fn28(a2, i) > 0.9 and pointInRect(a2.rects and a2.rects[i], mouseX, mouseY) then
			v1 = i

			break
		end
	end

	a2.hoveredIndex = v1

	for j = 1, #a2.options do
		local hoverProg = a2.hoverProg[j] or 0

		a2.hoverProg[j] = v1 == j and math.min(1, hoverProg + 6 * a3) or math.max(0, hoverProg - 8 * a3)
	end
end

function M.click(a1, a2, a3, my, rect, a4)
	if a3.resolving or a4 ~= 1 then
		return true
	end

	for i = 1, #a3.options do
		if fn28(a3, i) > 0.9 and pointInRect(a3.rects and a3.rects[i], my, rect) then
			a3.resolving = {
				dur = 0.6,
				t = 0,
				chosenIndex = i
			}

			local buttonClick = a2.assets and a2.assets.audio and a2.assets.audio.buttonClick

			if buttonClick and buttonClick.play then
				if buttonClick.stop then
					buttonClick:stop()
				end

				local sfxVolume = a2.ui and a2.ui.menuSettings and a2.ui.menuSettings.sfxVolume or 1
				local buttonClick2 = a2.assets.audioBaseGain and a2.assets.audioBaseGain.buttonClick or 1

				if buttonClick.setVolume then
					buttonClick:setVolume(sfxVolume * buttonClick2 * 0.5)
				end

				buttonClick:play()
			end

			return true
		end
	end

	return true
end

local s15 = {
	Orc = "MiniOrc"
}

local function fn30(snapshot)
	local Endless = require("src.game.endless")
	local currentStage = math.max(1, math.min(Endless.STAGES, math.floor(tonumber(snapshot.stage or snapshot.currentStage) or 1)))
	local endlessLookSAMPLE = require("src.ui.endless_look").SAMPLE[currentStage]
	local units = snapshot.assets and snapshot.assets.units

	if not endlessLookSAMPLE or not units then
		return nil
	end

	local v1 = (require("src.data.language").getEnemyName(endlessLookSAMPLE, nil, "ko") or endlessLookSAMPLE):gsub("%s*%b()%s*$", "")

	for i, item in ipairs({
		s15[endlessLookSAMPLE] or endlessLookSAMPLE,
		endlessLookSAMPLE,
		v1 .. " (" .. endlessLookSAMPLE .. ")",
		endlessLookSAMPLE:gsub(" ", "_"),
		v1
	}) do
		if units[item] then
			return units[item], item
		end
	end

	return nil
end

local function fn31(snapshot, option, a1, a2, a3)
	local v1, v2 = fn30(snapshot)
	local idle = v1 and v1.quads and (a3 and v1.quads.walk or v1.quads.idle)

	if not idle or not idle[1] then
		return nil
	end

	local endlessLookImage = require("src.ui.endless_look").image(v2, a1, nil, {
		option.body,
		option.gear
	}) or v1.image
	local walk = v1.animations and v1.animations[a3 and v1.quads.walk and "walk" or "idle"]
	local speed = tonumber(walk and walk.speed) or 0.15
	local now = love.timer and love.timer.getTime and love.timer.getTime() or 0

	return endlessLookImage, idle[1 + math.floor((now + a2) / math.max(0.03, speed)) % #idle] or idle[1], v1
end

local function fn32(bf, a1, a2, a3, a4, a5, a6)
	local v1 = rawget(_G, "__slotDrawFerretCourierUnitShadow")

	if not v1 or not (a5 > 0) then
		return
	end

	local qx, qy, qw, qh = a1:getViewport()
	local v2

	v2, qh = a2.frameW or qw, a2.frameH or qh

	local v3 = a3
	local v4 = a4
	local shadowFootAnchor = a2.shadowFootAnchor

	if shadowFootAnchor then
		v3 = v3 + ((tonumber(shadowFootAnchor.x) or v2 * 0.5) - v2 * 0.5) * s1 * (a6 and 1 or -1)
		v4 = math.floor(v4 + ((tonumber(shadowFootAnchor.y) or qh) - qh) * s1 + 0.5)
	end

	local battle = bf.ui and bf.ui.battle or {}

	v1(a2, s1, v3, v4, a5, battle.shadow or {})
end

local function fn33(a1, a2, a3, a4, a5, a6, a7, a8)
	local lg = love.graphics
	local qx, qy, qw, qh = a2:getViewport()
	local v1 = a8 and s1 or -s1
	local v2 = math.floor((a8 and a4 - qw * s1 / 2 or a4 + qw * s1 / 2) + 0.5)
	local v3 = math.floor(a5 - qh * s1 + 0.5)
	local v4 = a7 > 0 and fn9()

	if v4 then
		lg.setShader(v4)
		lg.setColor(0.9294117647058824, 0.9019607843137255, 0.9529411764705882, a6 * a7)

		for i, item in ipairs({
			{
				-1,
				0
			},
			{
				1,
				0
			},
			{
				0,
				-1
			},
			{
				0,
				1
			}
		}) do
			lg.draw(a1, a2, v2 + item[1] * s1, v3 + item[2] * s1, 0, v1, s1)
		end

		lg.setShader()
	end

	lg.setColor(1, 1, 1, a6)
	lg.draw(a1, a2, v2, v3, 0, v1, s1)
end

local function fn34(a1, bf, a2, a3, a4, fontClassCard, a5)
	local v1 = fn12(a1, bf)
	local TextFit = require("src.ui.widgets").text_fit
	local v2 = rawget(_G, "__slotWrapRichTextWithStatIcons")
	local MIN_W = math.min(math.floor((v1.w - 16) / s1), 100)
	local v3 = (MIN_W - 26) * s1 - s10 * 2
	local v4

	if a2.depth then
		local v5, v6 = require("src.game.endless").depthWaves(a2.depth)

		v4 = fn2(a1, "endless_door_waves"):gsub("{from}", tostring(v5)):gsub("{to}", tostring(v6))
	end

	local joined = table.concat(M.traits(a1, a2), "\n")
	local v7 = TextFit.fitBlock(joined, v3, 400, fontClassCard, {
		lineH = fontClassCard:getHeight() + 5,
		lang = a5,
		wrap = v2 and function(a6, a7, a8)
			return v2(a6, a7, {
				font = a8.font,
				scale = a8.scale
			})
		end or nil
	})
	local scale = v7.scale or 1
	local v8, v9, v10 = fn25(v7.font, scale, v7.lines, v7.lineH)
	local v11
	local v12 = 0
	local v13 = 0

	if v4 then
		local v14, v15, v16 = fn25(v7.font, scale, {
			v4
		}, v7.lineH)

		v11, v12, v13 = v14[1], v15, v16
	end

	local v17 = v10 + (v4 and s12 + 2 + v13 or 0)
	local v18 = 17 + (v17 + s11 * 2) / s1
	local v19 = MIN_W * s1
	local cx = math.max(v1.x + 6, math.min(v1.x + v1.w - 6 - v19, math.floor(a3.cx - v19 / 2 + 0.5)))
	local v20 = math.min(a3.feetY + 6, v1.y + v1.h - 4 - v18 * s1)
	local MIN_W2 = math.floor(M.MIN_W + (MIN_W - M.MIN_W) * a4 + 0.5)
	local cx2 = math.floor(cx + (MIN_W - MIN_W2) * s1 / 2 + 0.5)

	love.graphics.setColor(1, 1, 1, math.min(1, a4 * 4))
	fn7(cx2, v20, MIN_W2, v18)

	local v21 = math.max(0, math.min(1, (a4 - 0.75) / 0.25))

	if v21 <= 0 then
		return
	end

	local v22, v23, v24, v25 = fn8(cx, v20, MIN_W, v18)
	local v26, v27, v28, v29 = fn8(cx2, v20, MIN_W2, v18)

	fn11(v26, v27, v28, v29)

	local v30 = v23 + math.floor((v25 - v17) / 2)

	fn26(v7.font, scale, v7.lines, v7.lineH, v22, v30, v24, v10, {
		s2[1],
		s2[2],
		s2[3],
		v21
	}, {
		s4[1],
		s4[2],
		s4[3],
		v21
	})

	if v4 and v11 then
		love.graphics.setFont(v7.font)
		love.graphics.setColor(s3[1], s3[2], s3[3], v21)
		love.graphics.print(v4, v22 + math.floor((v24 - (v11[3] - v11[1] + 1)) / 2) - v11[1], v30 + v10 + s12 + 2 - v12, 0, scale, scale)
	end

	love.graphics.setScissor()
end

local s16

local function fn35(a1, rect, a2, a3)
	if a2 <= 0 then
		return
	end

	local lg = love.graphics
	local overlayMask = a1.classCard and a1.classCard.overlayMask or {}
	local v1 = math.max(0, math.min(rect.w, math.floor(rect.w * (overlayMask.holeFracW or 0.14) + 0.5) + (overlayMask.padPx or 0)))
	local v2 = math.max(0, math.min(rect.h, math.floor(rect.h * (overlayMask.holeFracH or 0.18) + 0.5) + (overlayMask.padPx or 0)))
	local v3

	if a3 and a3.k > 0 then
		if s16 == nil then
			local ok, res = pcall(lg.newShader, "        extern vec2 c;\n        extern vec2 r;\n        extern float k;\n        vec4 effect(vec4 col, Image t, vec2 tc, vec2 sc) {\n          float e = length((sc - c) / r);\n          float hole = 1.0 - smoothstep(0.45, 1.0, e);\n          return vec4(col.rgb, col.a * (1.0 - hole * k));\n        }\n      ")

			s16 = ok and res or false
		end

		v3 = s16 or nil

		if v3 then
			local px, py = lg.transformPoint(a3.x, a3.y)
			local px2, py2 = lg.transformPoint(a3.x + a3.rx, a3.y + a3.ry)

			v3:send("c", {
				px,
				py
			})
			v3:send("r", {
				math.max(1, px2 - px),
				math.max(1, py2 - py)
			})
			v3:send("k", a3.k)
			lg.setShader(v3)
		end
	end

	lg.setColor(0, 0, 0, 0.65 * a2)
	lg.rectangle("fill", rect.x + v1, rect.y, rect.w - v1, v2)
	lg.rectangle("fill", rect.x, rect.y + v2, rect.w, rect.h - v2)

	if v3 then
		lg.setShader()
	end
end

local function fn36(a1, bf, a2, a3)
	if a3 <= 0 then
		return
	end

	local lg = love.graphics
	local v1 = a1.virtual and a1.virtual.W or lg.getWidth()
	local v2 = a1.virtual and a1.virtual.H or lg.getHeight()
	local ui = bf.assets and bf.assets.ui
	local classTitle = ui and ui.classTitle
	local classTitleBounds = ui and ui.classTitleBounds
	local classTitleQuad = ui and ui.classTitleQuad

	if not classTitle or not classTitleBounds or not classTitleQuad then
		return
	end

	local v3 = fn1(a1)
	local TitlePlaque = require("src.ui.widgets").title_plaque
	local fontTitle = a1.fontTitle or lg.getFont()
	local v4, v5, v6 = TitlePlaque.fit(a2, fontTitle, v3)

	lg.setColor(1, 1, 1, a3)
	TitlePlaque.draw(classTitle, classTitleQuad, classTitleBounds, v1 / classTitleBounds.iw, v2 / classTitleBounds.ih, v4)

	local classTitleText = a1.classTitleText or {}
	local insetPx = classTitleText.insetPx or 0
	local v7 = classTitleBounds.x * v1 / classTitleBounds.iw + insetPx
	local v8 = classTitleBounds.y * v2 / classTitleBounds.ih + insetPx
	local v9 = classTitleBounds.w * v1 / classTitleBounds.iw - insetPx * 2
	local v10 = classTitleBounds.h * v2 / classTitleBounds.ih - insetPx * 2
	local v11 = 1

	if v5 and v5 ~= fontTitle then
		fontTitle, v11 = v5, v6 or 1
	end

	lg.setFont(fontTitle)

	local v12 = math.floor(v7 + (v9 - fontTitle:getWidth(a2) * v11) / 2 + (classTitleText.offsetX or 0) + 0.5)
	local v13 = math.floor(v8 + (v10 - fontTitle:getHeight() * v11) / 2 + (classTitleText.offsetY or 0) + (classTitleText.baselineShiftPx or 0) + 0.5)
	local color = classTitleText.outline and classTitleText.outline.color or {
		0,
		0,
		0,
		1
	}
	local thicknessPx = math.max(1, classTitleText.outline and classTitleText.outline.thicknessPx or 1)

	lg.setColor(color[1], color[2], color[3], (color[4] or 1) * a3)

	for i, item in ipairs({
		{
			-thicknessPx,
			0
		},
		{
			thicknessPx,
			0
		},
		{
			0,
			-thicknessPx
		},
		{
			0,
			thicknessPx
		}
	}) do
		lg.print(a2, v12 + item[1], v13 + item[2], 0, v11, v11)
	end

	local color2 = classTitleText.color or {
		1,
		1,
		1,
		1
	}

	lg.setColor(color2[1], color2[2], color2[3], (color2[4] or 1) * a3)
	lg.print(a2, v12, v13, 0, v11, v11)
end

function M.draw(self, bf, a1)
	local lg = love.graphics
	local v1 = fn1(self)
	local fontClassCard = self.fontClassCard or self.font or lg.getFont()

	if not self.fontGameOver and not self.font then
		local prevFont = lg.getFont()
	end

	local resolving = a1.resolving
	local rect = fn12(self, bf)
	local TextFit = require("src.ui.widgets").text_fit
	local v2 = fn27(self, bf, a1, fontClassCard, v1)
	local dur = resolving and math.max(0, 1 - resolving.t / resolving.dur) or 1
	local v3 = math.min(1, (a1.t or 0) / 0.3) * dur
	local v4

	for i = 1, #a1.options do
		local v5 = resolving and resolving.chosenIndex == i and 1 - fn5((resolving.t - 0.25) / 0.3) or not resolving and fn5(a1.hoverProg[i] or 0) or 0

		if v5 > 0 then
			local v6 = M.layout(self, bf, i, v2)

			v4 = {
				ry = 42,
				rx = 70,
				x = v6.cx,
				y = v6.feetY - 14,
				k = 0.85 * v5
			}
		end
	end

	fn35(self, rect, v3, v4)

	a1.rects = {}

	for j, option in ipairs(a1.options) do
		local v7 = M.layout(self, bf, j, v2)

		a1.rects[j] = v7.rect

		local v8 = fn28(a1, j)
		local v9 = resolving and resolving.chosenIndex == j
		local hoverProg = math.max(a1.hoverProg[j] or 0, v9 and 1 or 0)
		local v10, v11, v12 = fn29(a1, j)
		local v13 = fn5(a1.hoverProg[j] or 0)

		if v9 then
			v13 = 1
		end

		local v14 = v13 * (1 - v11)

		if v14 > 0 and not v12 then
			local v15 = v13 < 1
			local v16 = math.floor((1 - v13) * 30 + 0.5)
			local list = {}

			for k, item in ipairs({
				{
					-28,
					-6,
					0.9
				},
				{
					28,
					-4,
					0.2
				},
				{
					0,
					0,
					0.55
				}
			}) do
				local v17, v18, v19 = fn31(bf, option, a1.depth, j * 0.37 + item[3], v15)

				if v17 then
					list[#list + 1] = {
						v17,
						v18,
						v19,
						v7.cx + item[1] + v16,
						v7.feetY + item[2]
					}
				end
			end

			for i2, item2 in ipairs(list) do
				fn32(bf, item2[2], item2[3], item2[4], item2[5], v14, false)
			end

			for i3, item3 in ipairs(list) do
				fn33(item3[1], item3[2], item3[3], item3[4], item3[5], v14, 0.85, false)
			end
		end

		local v20 = math.max(0, math.min(1, ((a1.t or 0) - 0.45 - (j - 1) * 0.12) / 0.25)) * (1 - v11)

		if v20 > 0 then
			local line = M.rewardText(self, option)
			local v21 = {
				1,
				0.95,
				0.84,
				v20
			}
			local v22 = {
				1,
				0.86,
				0.45,
				v20
			}

			if not line:find("{", 1, true) then
				fn20(TextFit.fit(line, v7.colW - 8, fontClassCard, {
					maxLines = 2,
					lang = v1
				}), v7.cx, v7.rewardY, v21, v22)
			else
				local v23, scale = fn15(line, fontClassCard, v7.colW - 8, v1)

				fn19(line, v23, scale, v7.cx, v7.rewardY, v21, v22)
			end
		end

		if v8 > 0 then
			local v24 = math.min(1, v8 * 4)
			local MIN_W = math.floor(M.MIN_W + (v7.w - M.MIN_W) * v8 + 0.5)
			local cx = math.floor(v7.x + (v7.w - MIN_W) * s1 / 2 + 0.5)
			local v25 = v7.y - math.floor(2 * (a1.hoverProg[j] or 0) + 0.5)

			fn10(cx, v25, MIN_W, v7.h, v24 * hoverProg)
			lg.setColor(1, 1, 1, v24)
			fn7(cx, v25, MIN_W, v7.h)

			local v26 = math.max(0, math.min(1, (v8 - 0.75) / 0.25))

			if v26 > 0 then
				local v27, v28, v29, v30 = fn8(v7.x, v25, v7.w, v7.h)
				local v31, v32, v33, v34 = fn8(cx, v25, MIN_W, v7.h)

				fn11(v31, v32, v33, v34)

				local fits = v2.fits[j]
				local body = s9[option.body] or s2

				fn26(fits.font, fits.scale, fits.lines, fits.lineH, v27, v28, v29, v30, {
					body[1],
					body[2],
					body[3],
					v26
				})
				lg.setScissor()
			end
		end
	end

	for i4 = 1, #a1.options do
		local hoverProg2 = a1.hoverProg[i4] or 0

		if hoverProg2 > 0 and not resolving then
			local v35 = M.layout(self, bf, i4, v2)

			fn34(self, bf, a1.options[i4], v35, fn5(hoverProg2), fontClassCard, v1)
		end
	end

	fn36(self, bf, fn2(self, "endless_door_title"), v3)
end

return M
