if jit then
	jit.off(true, true)
end

local Language = require("src.data.language")
local M = {}

local function fn1(a1, a2, a3)
	return {
		a1 / 255,
		a2 / 255,
		a3 / 255
	}
end

local s1 = fn1(18, 17, 14)
local s2 = fn1(46, 34, 47)
local s3 = fn1(138, 122, 95)
local s4 = fn1(187, 173, 133)
local s5 = fn1(207, 201, 164)
local s6 = fn1(232, 214, 140)
local s7 = fn1(150, 62, 40)

M.LAYOUT = {
	nameX = 231,
	rankR = 223,
	x1 = 427,
	x0 = 210,
	pitch = 15,
	rows = 132,
	headerRule = 128,
	header = 119,
	firstLine = 100,
	titleY = 23,
	bottomRule = 262,
	topRule = 93,
	artBottom = 285,
	artTop = 131,
	paperR = 463,
	paperX = 179,
	paperTop = 72,
	selector = 34,
	scrollX = 437
}

local LAYOUT = M.LAYOUT

M.VIEWS = {
	"global",
	"around",
	"friends",
	"country"
}
M.VIEWS_WITH_PREVIOUS = {
	"global",
	"around",
	"friends",
	"country",
	"previous"
}
M.VIEW_KEYS = {
	country = "ranking_view_country",
	friends = "ranking_view_friends",
	around = "ranking_view_around",
	global = "ranking_view_global",
	previous = "ranking_view_previous"
}
M.COUNTRY_MAX = 100
M.SEASON_INK = fn1(118, 94, 104)

local s8 = {
	view = 1,
	closing = false,
	backScale = 0.9,
	stage = 1,
	y = -360,
	v = 0,
	t = 0,
	paperT = 0,
	open = false,
	scroll = 0
}

M.state = s8

local s9 = {}

local function fn2()
	return require("src.leaderboard")
end

function M.available()
	local v1 = fn2()

	return v1.enabled and v1.enabled() == true
end

function M.isOpen()
	return s8.open == true
end

function M.isCampaign()
	return s8.open == true and s8.difficulty ~= nil
end

local function fn3(a1, ...)
	local v1 = rawget(_G, a1)

	if type(v1) == "function" then
		return v1(...)
	end
end

function M.openResult(snapshot)
	local finishedCampaign = require("src.game.run_report").finishedCampaign(snapshot)

	if finishedCampaign then
		return M.open(finishedCampaign.stage, finishedCampaign.difficulty)
	end

	return M.open(type(snapshot) == "table" and (snapshot.stage or snapshot.currentStage) or 1)
end

function M.open(a1, a2)
	if not s8.open then
		s8.y, s8.v = M.motion().hiddenY, 0
	end

	s8.open, s8.closing, s8.t, s8.paperT = true, false, 0, 0
	s8.stage = math.max(1, math.floor(tonumber(a1) or 1))
	s8.difficulty = tonumber(a2) and math.max(1, math.min(3, math.floor(tonumber(a2)))) or nil
	s8.key = s8.difficulty and fn2().campaignKey(s8.stage, s8.difficulty) or s8.stage
	s8.view, s8.scroll, s8.hover, s8.pressed, s8.drag, s8.bar = 1, 0
	s8.backScale = 0.9
	s9 = {}

	fn3("playWoodDropSoundDelayed", 0.2)
end

function M.close()
	if not s8.open or s8.closing then
		return
	end

	s8.closing = true
	s8.pressed, s8.drag = nil

	fn3("playWoodUpSound")
end

local s10 = {}

local function fn4(a1)
	if M._images and M._images[a1] ~= nil then
		return M._images[a1] or nil
	end

	if s10[a1] == nil then
		local ok, res = pcall(love.graphics.newImage, a1)

		if ok and res then
			res:setFilter("nearest", "nearest")
		end

		s10[a1] = ok and res or false
	end

	return s10[a1] or nil
end

M.CROWN = "src/sprites/mainmenu/crownbutton.png"

local s11 = {
	"src/sprites/icons/menu/trophy.png",
	"src/sprites/icons/menu/trophy_silver.png",
	"src/sprites/icons/menu/trophy_bronze.png",
	"src/sprites/icons/menu/trophy_plain.png"
}

function M.crownImage()
	return fn4(M.CROWN)
end

function M.drawCrownGlyph(a1, a2, a3, a4, a5, a6, a7, a8)
	if not a1 or not tonumber(a7) or not (tonumber(a7) <= 3) then
		return
	end

	local now = love.timer and love.timer.getTime and love.timer.getTime() or 0

	require("src.ui.effects").stone_ready.drawMedal(a1, a2, a3, a4, a5, a6, a7, now, a8)
end

local s12 = "src/data/font/Galmuri9W.fnt"
local s13 = {
	"src/data/font/Latin/Galmuri9W_La.fnt",
	s12,
	"src/data/font/Other/Galmuri9W_L.fnt",
	"src/data/font/Japanese/Galmuri9W_J.fnt",
	"src/data/font/Russian/Galmuri9W_Ru.fnt"
}
local s14 = "src/data/font/Chinese/arkpixel10.ttf"
local s15 = 10
local s16 = {}

local function fn5(a1, a2)
	local v1 = a1 .. ":" .. tostring(a2)

	if s16[v1] == nil then
		local ok, res = pcall(love.graphics.newFont, a1, a2, a2 and "normal" or nil)

		if ok and res then
			res:setFilter("nearest", "nearest")
		end

		s16[v1] = ok and res or false
	end

	return s16[v1] or nil
end

local s17 = {}

local function fn6(a1)
	if s17[a1] == nil then
		local ok, res = pcall(love.graphics.newFont, a1)

		if ok and res then
			res:setFilter("nearest", "nearest")

			local list = {}

			for i, item in ipairs(s13) do
				if item ~= a1 then
					list[#list + 1] = fn5(item)
				end
			end

			if #list > 0 then
				pcall(res.setFallbacks, res, unpack(list))
			end

			require("src.data.font_resolver").rememberPath(res, a1)
		end

		s17[a1] = ok and res or false
	end

	return s17[a1] or nil
end

function M.koreanFace()
	return fn6(require("src.data.font_resolver").resolve(s12, "ko"))
end

local s18 = {}
local proxy = setmetatable({}, {
	__mode = "k"
})

local function fn7(a1)
	proxy[a1] = proxy[a1] or {
		{
			font = a1
		}
	}

	return proxy[a1]
end

local function fn8()
	if M._plain then
		return fn7(M._plain)
	end

	local currentGameLang = _G.currentGameLang or "ko"

	if s18[currentGameLang] == nil then
		local FontResolver = require("src.data.font_resolver")
		local v1

		if not FontResolver.isChinese(currentGameLang) then
			v1 = {
				{
					font = fn6(FontResolver.resolve(s12, currentGameLang))
				},
				{
					font = fn5(s14, s15)
				}
			}
		else
			local v2 = fn6(s12)

			v1 = {
				{
					ascii = true,
					font = v2
				},
				{
					font = fn5(s14, s15)
				},
				{
					font = v2
				}
			}
		end

		local list = {}

		for i, item in ipairs(v1) do
			if item.font then
				list[#list + 1] = item
			end
		end

		if #list == 0 then
			list[1] = {
				font = love.graphics.getFont()
			}
		end

		s18[currentGameLang] = list
	end

	return s18[currentGameLang]
end

local function fn9()
	return fn8()[1].font
end

local function fn10()
	if M._small then
		return fn7(M._small), M._smallScale or 1, 7
	end

	local v1, v2 = require("src.ui.widgets").text_fit.smallFont(_G.currentGameLang or "ko", fn9())

	if v1 then
		return fn7(v1), v2, 7
	end

	return fn8(), 1, 9
end

local s19 = "[%z\x01-\x7F\xC2-\xF4][\x80-\xBF]*"

local function fn11(a1, a2)
	for i, item in ipairs(a2) do
		if not item.ascii or not (#a1 > 1) then
			local ok, res = pcall(item.font.hasGlyphs, item.font, a1)

			if ok and res then
				return item
			end
		end
	end
end

local proxy2 = setmetatable({}, {
	__mode = "k"
})

local function fn12(joined, a1, a2)
	local v1 = proxy2[a1]

	if not v1 then
		v1 = {}
		proxy2[a1] = v1
	end

	if v1[joined] then
		return v1[joined]
	end

	local list = {}
	local total = 0
	local v2

	for i in joined:gmatch(s19) do
		local v3 = fn11(i, a1)

		if not v3 then
			v3, i = a1[1], "?"
		end

		if not v2 or v2.face ~= v3 then
			v2 = {
				face = v3,
				text = i
			}
			list[#list + 1] = v2
		else
			v2.text = v2.text .. i
		end
	end

	for j, item in ipairs(list) do
		item.w = item.face.font:getWidth(item.text)
		item.gap = j > 1 and list[j - 1].face.ascii == true ~= (item.face.ascii == true) and 2 or 0
		total = total + item.gap + item.w
	end

	local v4 = {
		runs = list,
		width = total
	}

	if a2 ~= false then
		v1[joined] = v4
	end

	return v4
end

local function fn13(text, a1, a2)
	a2 = a2 or 1

	return math.floor(fn12(text, a1 or fn8()).width * a2 + 0.5)
end

local function fn14(a1)
	local currentGameLang = _G.currentGameLang or "ko"

	return Language.getText(a1, currentGameLang)
end

local function fn15(a1, a2)
	love.graphics.setColor(a1[1], a1[2], a1[3], a2 or 1)
end

local function fn16(a1, a2, a3, pitch, a4, a5)
	fn15(a4, a5)
	love.graphics.rectangle("fill", a1, a2, a3, pitch)
end

local function fn17(text, x0, a1, a2, a3, a4, a5)
	a4, a5 = a4 or fn8(), a5 or 1

	local v1 = fn12(text, a4)
	local width = math.floor(v1.width * a5 + 0.5)

	if a3 == "right" then
		x0 = x0 - (width - 1) + 1
	elseif a3 == "center" then
		x0 = math.floor(x0 - (width - 1) / 2 + 0.5)
	end

	fn15(a2)

	local v2 = math.floor(x0)
	local v3 = math.floor(a1 - a5)

	for i, item in ipairs(v1.runs) do
		v2 = v2 + item.gap * a5

		love.graphics.setFont(item.face.font)
		love.graphics.print(item.text, v2, v3, 0, a5, a5)

		v2 = v2 + item.w * a5
	end
end

local function fn18(text, x1, a1, a2, a3)
	local v1, v2 = fn10()

	fn17(text, x1, a1, a2, a3, v1, v2)
end

local s20 = {
	{
		0,
		31
	},
	{
		127,
		159
	},
	{
		173,
		173
	},
	{
		847,
		847
	},
	{
		1564,
		1564
	},
	{
		4447,
		4448
	},
	{
		6068,
		6069
	},
	{
		6158,
		6158
	},
	{
		8203,
		8207
	},
	{
		8234,
		8238
	},
	{
		8288,
		8303
	},
	{
		12644,
		12644
	},
	{
		65024,
		65039
	},
	{
		65279,
		65279
	},
	{
		65440,
		65440
	},
	{
		119155,
		119162
	},
	{
		917504,
		921599
	}
}

local function fn19(a1)
	local v1, v2, v3, v4 = a1:byte(1, 4)

	if #a1 == 1 then
		return v1
	end

	if #a1 == 2 then
		return v1 % 32 * 64 + v2 % 64
	end

	if #a1 == 3 then
		return v1 % 16 * 4096 + v2 % 64 * 64 + v3 % 64
	end

	return v1 % 8 * 262144 + v2 % 64 * 4096 + v3 % 64 * 64 + (v4 or 0) % 64
end

local function fn20(a1)
	for i, item in ipairs(s20) do
		if a1 >= item[1] and a1 <= item[2] then
			return true
		end
	end

	return false
end

local proxy3 = setmetatable({}, {
	__mode = "k"
})

function M.fitName(name, a1, a2)
	if type(a1) ~= "table" then
		a1 = fn7(a1)
	end

	name = tostring(name or "")

	local v1 = proxy3[a1]

	if not v1 then
		v1 = {}
		proxy3[a1] = v1
	end

	local v2 = name .. "\x00" .. a2

	if v1[v2] ~= nil then
		return v1[v2] or nil
	end

	local list = {}

	for i in name:gmatch(s19) do
		if not fn20(fn19(i)) then
			list[#list + 1] = fn11(i, a1) and i or "?"
		end
	end

	if not table.concat(list):find("%S") then
		v1[v2] = false

		return nil
	end

	local joined = table.concat(list)

	if a2 < fn12(joined, a1, false).width then
		while #list > 0 do
			list[#list] = nil

			local joined2 = table.concat(list):gsub("%s+$", "") .. "..."

			if a2 >= fn12(joined2, a1, false).width then
				joined = joined2

				break
			end
		end

		if #list == 0 then
			joined = "..."
		end
	end

	v1[v2] = joined

	return joined
end

function M.topPercent(a1, a2)
	a1, a2 = tonumber(a1), tonumber(a2)

	if not a1 or not a2 or not (a2 > 0) or not (a1 >= 1) then
		return nil
	end

	return math.max(1, math.min(100, math.ceil(a1 / a2 * 100)))
end

function M.waveOf(waveId)
	return math.floor((tonumber(waveId) or 0) / 100)
end

function M.formatClear(waveId)
	local v1 = math.floor((tonumber(waveId) or 0) / 10 + 0.5)
	local v2 = math.floor(v1 / 360000)
	local v3 = math.floor(v1 % 360000 / 6000)
	local v4 = v1 % 6000 / 100

	if v2 > 0 then
		return ("%d:%02d:%05.2f"):format(v2, v3, v4)
	end

	return ("%d:%05.2f"):format(v3, v4)
end

local function fn21(waveId)
	return s8.difficulty and M.formatClear(waveId) or tostring(M.waveOf(waveId))
end

local function fn22()
	local mouseX, mouseY = love.mouse.getPosition()
	local gScreenScale = rawget(_G, "screenScale") or 1

	return (mouseX - (rawget(_G, "screenOffsetX") or 0)) / gScreenScale, (mouseY - (rawget(_G, "screenOffsetY") or 0)) / gScreenScale
end

function M.motion()
	local gUi = rawget(_G, "ui")
	local valType = type(gUi) == "table" and gUi.pauseOverlay or {}
	local spring = valType.spring or {}

	return {
		hiddenY = valType.hiddenY or -360,
		visibleY = valType.visibleY or 0,
		snapEps = valType.snapEps or 0.5,
		k = spring.k or 90,
		damping = spring.damping or 14,
		maxVel = spring.maxVel or 2000
	}
end

M.PAPER_DELAY, M.PAPER_DROP, M.PAPER_RISE = 0.08, 0.45, 40

local function fn23(dt)
	local v1 = M.motion()
	local hiddenY = s8.closing and v1.hiddenY or v1.visibleY
	local v2 = s8.y or v1.hiddenY
	local v3 = s8.v or 0
	local v4 = v3 + ((hiddenY - v2) * v1.k - v1.damping * v3) * dt

	if v1.maxVel and v1.maxVel > 0 then
		v4 = math.max(-v1.maxVel, math.min(v1.maxVel, v4))
	end

	local v5 = v2 + v4 * dt

	if math.abs(v4) < 0.02 and math.abs(hiddenY - v5) < v1.snapEps then
		v5, v4 = hiddenY, 0
	end

	s8.y, s8.v = v5, v4

	if s8.closing and v5 <= v1.hiddenY + v1.snapEps then
		s8.open, s8.closing, s8.t, s8.y, s8.v = false, false, 0, v1.hiddenY, 0
	end
end

local function fn24()
	local v1 = (s8.paperT or 0) - M.PAPER_DELAY

	if v1 < 0 then
		return nil
	end

	local PAPER_DROP = math.min(1, v1 / M.PAPER_DROP)
	local v2 = 1 - (1 - PAPER_DROP) * (1 - PAPER_DROP) * (1 - PAPER_DROP)

	return -M.PAPER_RISE * (1 - v2)
end

local function pointInRect(rect, my, rect2)
	return rect and my >= rect.x and my < rect.x + rect.w and rect2 >= rect.y and rect2 < rect.y + rect.h
end

local s21 = {}

local function fn25()
	local v1 = fn2()
	local v2 = v1.season and v1.season()
	local VIEWS_WITH_PREVIOUS = v2 and v2.previousId and M.VIEWS_WITH_PREVIOUS or M.VIEWS

	if v1.noFriends and v1.noFriends() then
		if not s21[VIEWS_WITH_PREVIOUS] then
			local list = {}

			for i, item in ipairs(VIEWS_WITH_PREVIOUS) do
				if item ~= "friends" then
					list[#list + 1] = item
				end
			end

			s21[VIEWS_WITH_PREVIOUS] = list
		end

		return s21[VIEWS_WITH_PREVIOUS]
	end

	return VIEWS_WITH_PREVIOUS
end

local function fn26()
	return fn25()[s8.view] or "global"
end

local function fn27(a1)
	return a1 == "global" or a1 == "previous" or a1 == "country"
end

local function fn28(a1)
	if a1 ~= "country" then
		local text = fn14(M.VIEW_KEYS[a1])

		return text, fn13(text) - 1
	end

	local v1 = fn2()
	local v2 = v1.countryCode and v1.countryCode(s8.key or s8.stage)
	local v3 = v2 and "country_" .. v2
	local text2 = v3 and fn14(v3)

	if not text2 or text2 == v3 then
		text2 = fn14(M.VIEW_KEYS.country)
	end

	local v4 = fn13(text2) - 1

	if v4 <= M.COUNTRY_MAX then
		return text2, v4
	end

	local v5, v6, v7 = fn10()
	local v8 = fn13(text2, v5, v6) - 1

	if v8 <= M.COUNTRY_MAX then
		return text2, v8, v5, v6, v7
	end

	return text2, M.COUNTRY_MAX, nil, nil, nil, true
end

local s22 = {}

local function fn29(text, x0, a1, a2, a3)
	local v1 = math.max(0, fn13(text) - 1 - a3)
	local now = love.timer and love.timer.getTime and love.timer.getTime() or 0

	if not s22[text] then
		s22[text] = now
	end

	local textScrollMotionOffset = require("src.ui.effects").text_scroll_motion.offset(now - s22[text], v1) or 0
	local lg = love.graphics
	local v2 = math.floor(x0 - (a3 - 1) / 2 + 0.5)

	lg.push("all")

	local px, py = lg.transformPoint(v2 - 1, a1 - 6)
	local px2, py2 = lg.transformPoint(v2 + a3 + 1, a1 + 16)
	local v3, v4, v5, v6 = math.ceil(px), math.ceil(py), math.floor(px2), math.floor(py2)

	lg.intersectScissor(v3, v4, math.max(0, v5 - v3), math.max(0, v6 - v4))
	fn17(text, v2 - math.floor(textScrollMotionOffset + 0.5), a1, a2)
	lg.pop()
end

M._viewLabel = fn28

function M._measureLabel(text)
	local v1, v2 = fn10()
	local count = 0

	for i in text:gmatch(s19) do
		if not fn11(i, fn8()) then
			count = count + 1
		end
	end

	return fn13(text) - 1, fn13(text, v1, v2) - 1, count
end

local function fn30()
	return fn27(fn26()) and 7 or 8
end

local function fn31(a1)
	return a1 and a1.rows or {}
end

function M.update(dt)
	if not s8.open then
		return
	end

	dt = tonumber(dt) or 0

	if not s8.closing then
		s8.t = s8.t + dt
		s8.paperT = (s8.paperT or 0) + dt
	end

	fn23(dt)

	if not s8.open then
		return
	end

	local my, rect2 = fn22()

	if s8.drag then
		if not love.mouse.isDown(1) then
			s8.drag = nil
		else
			M.dragBarTo(rect2)
		end
	end

	local v1

	for k, rect in pairs(s9) do
		if pointInRect(rect, my, rect2) then
			v1 = k
		end
	end

	if v1 ~= s8.hover and v1 and (not rawget(_G, "Controller") or not Controller.muteHover or not Controller.muteHover()) then
		fn3("playMenuHoverSound")
	end

	s8.hover = v1

	local v2 = s8.pressed == "back" and 0.85 or v1 == "back" and 1 or 0.9

	s8.backScale = s8.backScale + (v2 - s8.backScale) * math.min(1, dt * 12)
end

function M.switchView(a1)
	s8.view = (s8.view - 1 + a1) % #fn25() + 1
	s8.scroll, s8.drag = 0

	fn3("playButtonClickSound")

	return true
end

M.DIFFICULTY_KEYS = {
	"difficulty_easy",
	"difficulty_normal",
	"difficulty_hard"
}

function M.switchDifficulty(a1)
	if not s8.difficulty then
		return false
	end

	s8.difficulty = (s8.difficulty - 1 + a1) % 3 + 1
	s8.key = fn2().campaignKey(s8.stage, s8.difficulty)
	s8.scroll, s8.drag = 0

	fn3("playButtonClickSound")

	return true
end

function M.scrollBy(a1)
	local v1 = fn2().view(s8.key or s8.stage, fn26())
	local v2 = math.max(0, #fn31(v1) - fn30())
	local scroll = math.max(0, math.min(v2, s8.scroll + a1))

	if scroll == s8.scroll then
		return false
	end

	s8.scroll = scroll

	return true
end

M.BAR_PAD = 5

local function fn32(bar)
	return M.kit.scrollThumb(bar.y, bar.h, s8.scroll, bar.count, bar.shown)
end

function M.dragBarTo(rect)
	local bar = s8.bar
	local drag = s8.drag

	if not bar or not drag then
		return
	end

	local v1, v2, v3 = fn32(bar)
	local v4 = bar.count - bar.shown
	local v5 = v3 > 0 and (rect - drag.grabY - bar.y) / v3 or 0

	s8.scroll = math.max(0, math.min(v4, math.floor(v5 * v4 + 0.5)))
end

function M.beginBarDrag(my, rect)
	local bar = s8.bar

	if not bar or bar.count <= bar.shown then
		return false
	end

	if my < bar.x - M.BAR_PAD or my > bar.x + bar.w + M.BAR_PAD or rect < bar.y or rect > bar.y + bar.h then
		return false
	end

	local v1, v2 = fn32(bar)
	local v3 = v1 <= rect and rect <= v1 + v2

	s8.drag = {
		grabY = v3 and rect - v1 or v2 * 0.5
	}

	if not v3 then
		M.dragBarTo(rect)
	end

	return true
end

function M.mousepressed(my, rect, a1)
	if not s8.open then
		return false
	end

	if s8.closing or (s8.paperT or 0) < M.PAPER_DELAY + 0.15 then
		return true
	end

	s8.pressed = nil

	if (a1 == nil or a1 == 1) and M.beginBarDrag(my, rect) then
		return true
	end

	for k, rect2 in pairs(s9) do
		if pointInRect(rect2, my, rect) then
			s8.pressed = k
		end
	end

	return true
end

function M.mousereleased(my, rect, a1)
	if not s8.open then
		return false
	end

	if s8.drag then
		s8.drag, s8.pressed = nil

		return true
	end

	local pressed = s8.pressed

	s8.pressed = nil

	if pressed and pointInRect(s9[pressed], my, rect) then
		if pressed == "back" then
			fn3("playButtonClickSound")
			M.close()
		elseif pressed == "prev" then
			M.switchView(-1)
		elseif pressed == "next" then
			M.switchView(1)
		elseif pressed == "dprev" then
			M.switchDifficulty(-1)
		elseif pressed == "dnext" then
			M.switchDifficulty(1)
		end
	end

	return true
end

function M.wheelmoved(a1, a2)
	if not s8.open then
		return false
	end

	a2 = tonumber(a2) or 0

	if a2 ~= 0 then
		M.scrollBy(a2 > 0 and -1 or 1)
	end

	return true
end

function M.keypressed(self)
	if not s8.open then
		return false
	end

	if type(self) == "string" and self:match("^f%d+$") then
		return false
	end

	if self == "escape" then
		M.close()
	elseif self == "left" or self == "a" then
		M.switchView(-1)
	elseif self == "right" or self == "d" then
		M.switchView(1)
	elseif self == "up" or self == "w" then
		M.scrollBy(-1)
	elseif self == "down" or self == "s" then
		M.scrollBy(1)
	end

	return true
end

local s23 = {}

local function fn33(img, a1, a2)
	a2 = a2 or 0

	local imgW, imgH = img:getDimensions()
	local v1 = LAYOUT.paperR - LAYOUT.paperX + 1

	local function fn44(a3, a4, a5)
		local v5 = a3 .. ":" .. a4

		s23[v5] = s23[v5] or love.graphics.newQuad(LAYOUT.paperX, a3, v1, a4 - a3 + 1, imgW, imgH)

		love.graphics.draw(img, s23[v5], LAYOUT.paperX, a5)
	end

	fn44(LAYOUT.artTop, 160, a1)

	local v2 = a1 + 30
	local v3 = 231 + a2

	while v2 < v3 do
		local v4 = math.min(70, v3 - v2)

		fn44(161, 161 + v4 - 1, v2)

		v2 = v2 + v4
	end

	fn44(231, LAYOUT.artBottom, v3)
end

local function fn34(a1, a2, a3, a4, a5)
	local v1 = math.max(16, math.floor(a2 * math.min(1, a5 / math.max(1, a4)) + 0.5))
	local v2 = math.min(a2, v1)
	local v3 = a2 - v2
	local v4 = math.max(1, a4 - a5)
	local v5 = math.floor(a1 + v3 * math.min(1, a3 / v4) + 0.5)

	if a4 <= a5 then
		v5 = a1
	end

	return v5, v2, v3
end

local function fn35(a1, a2, a3, a4, a5, a6)
	love.graphics.setColor(0.19607843137254902, 0.16862745098039217, 0.2196078431372549, 0.4)
	love.graphics.rectangle("fill", a1, a2, 5, a3)

	local v1, v2 = fn34(a2, a3, a4, a5, a6)
	local v3 = a1 - 1
	local v4 = 7

	love.graphics.setColor(0.7215686274509804, 0.6784313725490196, 0.5137254901960784, 0.95)
	love.graphics.rectangle("fill", v3 + 1, v1, v4 - 2, v2)
	love.graphics.rectangle("fill", v3, v1 + 1, v4, v2 - 2)
	love.graphics.setColor(0.22745098039215686, 0.19215686274509805, 0.25882352941176473, 0.98)
	love.graphics.rectangle("fill", v3 + 1, v1, v4 - 2, 1)
	love.graphics.rectangle("fill", v3 + 1, v1 + v2 - 1, v4 - 2, 1)
	love.graphics.rectangle("fill", v3, v1 + 1, 1, v2 - 2)
	love.graphics.rectangle("fill", v3 + v4 - 1, v1 + 1, 1, v2 - 2)

	local v5 = math.floor(v1 + v2 * 0.5 - 2 + 0.5)

	love.graphics.setColor(0.3568627450980392, 0.2901960784313726, 0.37254901960784315, 0.95)
	love.graphics.rectangle("fill", v3 + 2, v5, 3, 1)
	love.graphics.rectangle("fill", v3 + 2, v5 + 4, 3, 1)
end

local function fn36(rank, a1, a2)
	local v1 = fn4(s11[rank])

	if not v1 then
		return
	end

	love.graphics.setColor(1, 1, 1, 1)
	love.graphics.draw(v1, a1 - 1, a2 - 2)
end

local function fn37(a1, a2, a3, a4)
	local x0 = LAYOUT.x0
	local x1 = LAYOUT.x1
	local pitch = LAYOUT.pitch

	if a3 then
		fn16(x0 - 5, a2, x1 - x0 + 11, pitch, s6)
	elseif a4 then
		fn16(x0 - 5, a2, x1 - x0 + 11, pitch, s5)
	end

	local v1 = a2 + math.floor((pitch - 1) / 2) - 4
	local v2 = a3 and s7 or s1
	local rank = tonumber(a1.rank) or 0

	if rank >= 1 and rank <= 3 then
		fn36(rank, LAYOUT.rankR - 13, a2 + math.floor((pitch - 12) / 2))
	else
		fn17(tostring(rank), LAYOUT.rankR, v1, v2, "right")
	end

	local text = fn21(a1.score)

	fn17(text, x1, v1, v2, "right")

	local v3 = x1 - (fn13(text) - 1) + 1 - 10 - LAYOUT.nameX
	local name = a1.name or fn2().nameOf(a1)
	local text2 = name and M.fitName(name, fn8(), v3)

	if text2 then
		fn17(text2, LAYOUT.nameX, v1, v2)
	else
		fn17(name and "-" or "...", LAYOUT.nameX, v1, s3)
	end
end

local function fn38(a1, a2, a3)
	local text = fn14(a1)

	fn17(text, LAYOUT.paperX + math.floor((LAYOUT.paperR - LAYOUT.paperX) / 2), a2 + math.floor((a3 - 9) / 2), s3, "center")
end

local function fn39(a1, x0, a2, a3, a4)
	local v1, v2, v3 = fn10()
	local v4 = {}
	local total = 0

	for i, text in ipairs(a1) do
		v4[i] = fn13(text, v1, v2) - 1
		total = total + v4[i]
	end

	local v5 = total + (#a1 - 1) * 9

	if not x0 then
		return v5
	end

	if a3 == "right" then
		x0 = x0 - v5 + 1
	end

	for j, text2 in ipairs(a1) do
		fn17(text2, x0, a2, a4, nil, v1, v2)

		x0 = x0 + v4[j]

		if j < #a1 then
			fn16(x0 + 4, a2 + math.floor((v3 - 1) / 2), 1, 1, a4)

			x0 = x0 + 9
		end
	end

	return v5
end

local function fn40(a1)
	local v1 = fn2()
	local v2 = v1.season and v1.season()

	if not v2 then
		return nil
	end

	local currentGameLang = _G.currentGameLang or "ko"

	if a1 == "previous" then
		return v2.previousId and {
			string.format(fn14("ranking_season_final_fmt"), v2.previousId)
		} or nil
	end

	local v3 = {
		string.format(fn14("ranking_season_fmt"), v2.id)
	}
	local secondsLeft = v2.secondsLeft

	if secondsLeft then
		if secondsLeft <= 0 then
			v3[2] = fn14("ranking_season_soon")
		elseif secondsLeft < 86400 then
			v3[2] = Language.getPlural("ranking_hours_left", math.max(1, math.ceil(secondsLeft / 3600)), currentGameLang)
		else
			v3[2] = Language.getPlural("ranking_days_left", math.floor(secondsLeft / 86400), currentGameLang)
		end
	end

	return v3
end

local function fn41(a1)
	local x0 = LAYOUT.x0
	local x1 = LAYOUT.x1
	local v1 = fn2()
	local v2 = fn26()
	local v3 = v1.view(s8.key or s8.stage, v2)
	local v4 = fn31(v3)
	local v5 = v1.myId()
	local v6 = LAYOUT.firstLine + a1
	local currentGameLang = _G.currentGameLang or "ko"
	local v7 = "menu_stage_name_" .. tostring(s8.stage)
	local text = Language.getText(v7, currentGameLang)

	if text == v7 then
		text = "STAGE " .. tostring(s8.stage)
	end

	local selector = LAYOUT.selector

	for i, item in ipairs(s8.difficulty and {
		v2
	} or fn25()) do
		local v8, v9 = fn28(item)

		selector = math.max(selector, math.ceil(v9 / 2) + 9)
	end

	local x2 = x1 - selector
	local x3 = x2 - selector
	local x4 = x1
	local v10 = x3 - 2 - 12

	if not s8.difficulty then
		if fn13(text) - 1 <= v10 - x0 then
			fn17(text, x0, v6, s2)
		else
			local v11, v12, v13 = fn10()

			fn17(text, x0, v6 + math.floor((9 - v13) / 2), s2, nil, v11, v12)
		end

		s9.dprev, s9.dnext = nil
	else
		local v14 = 0

		for j, item2 in ipairs(M.DIFFICULTY_KEYS) do
			v14 = math.max(v14, fn13(fn14(item2)) - 1)
		end

		local v15 = math.ceil(v14 / 2) + 6
		local v16 = v10 - x0 - 11 - 2 * v15
		local v17 = fn13(text) - 1

		if v17 <= v16 then
			fn17(text, x0, v6, s2)
		else
			local v18, v19, v20 = fn10()
			local v21 = fn13(text, v18, v19) - 1

			if not (v21 <= v16) then
				v17 = math.max(1, v16)

				fn29(text, x0 + (v17 - 1) / 2, v6, s2, v17)
			else
				fn17(text, x0, v6 + math.floor((9 - v20) / 2), s2, nil, v18, v19)

				v17 = v21
			end
		end

		fn16(x0 + v17 + 4, v6 + 4, 1, 1, s2)

		local x5 = x0 + v17 + 9 + 2
		local x6 = x5 + v15
		local x7 = x5 + 2 * v15

		fn17("<", x5, v6, s8.hover == "dprev" and s7 or s1, "center")
		fn17(fn14(M.DIFFICULTY_KEYS[s8.difficulty]), x6, v6, s1, "center")
		fn17(">", x7, v6, s8.hover == "dnext" and s7 or s1, "right")

		s9.dprev = {
			h = 17,
			w = 16,
			x = x5 - 8,
			y = v6 - 4
		}
		s9.dnext = {
			h = 17,
			w = 16,
			x = x7 - 11,
			y = v6 - 4
		}
	end

	fn17("<", x3, v6, s8.hover == "prev" and s7 or s1, "center")
	fn17(">", x4, v6, s8.hover == "next" and s7 or s1, "right")

	local text2, v22, v23, v24, v25, v26 = fn28(v2)

	if not v26 then
		fn17(text2, x2, v6 + (v23 and math.floor((9 - v25) / 2) or 0), s1, "center", v23, v24)
	else
		fn29(text2, x2, v6, s1, M.COUNTRY_MAX)
	end

	s9.prev = {
		h = 17,
		w = 16,
		x = x3 - 8,
		y = v6 - 4
	}
	s9.next = {
		h = 17,
		w = 16,
		x = x4 - 11,
		y = v6 - 4
	}

	local v27, v28, v29 = fn10()
	local v30 = LAYOUT.header + a1 - (v29 - 7)

	fn18("#", LAYOUT.rankR, v30, s3, "right")
	fn18(fn14("ranking_col_player"), LAYOUT.nameX, v30, s3)
	fn18(fn14(s8.difficulty and "ranking_col_time" or "endless_best_label"), x1, v30, s3, "right")
	fn16(x0 - 5, LAYOUT.headerRule + a1, x1 - x0 + 11, 1, s4)

	local v31 = fn30()
	local v32 = LAYOUT.rows + a1
	local v33 = v31 * LAYOUT.pitch

	if #v4 ~= 0 then
		s8.scroll = math.max(0, math.min(s8.scroll, math.max(0, #v4 - v31)))

		for k = 1, v31 do
			local scroll = v4[s8.scroll + k]

			if not scroll then
				break
			end

			fn37(scroll, v32 + (k - 1) * LAYOUT.pitch, v5 ~= nil and scroll.id == v5, (s8.scroll + k) % 2 == 0)
		end
	else
		local v34 = v3.status == "loading" and "ranking_loading" or (v3.status == "error" or v3.status == "unavailable") and "ranking_error" or v2 == "friends" and "ranking_friends_empty" or "ranking_empty"

		fn38(v34, v32, v33)
	end

	fn35(LAYOUT.scrollX, v32, v33, s8.scroll, #v4, v31)

	s8.bar = {
		w = 5,
		x = LAYOUT.scrollX,
		y = v32,
		h = v33,
		count = #v4,
		shown = v31
	}

	local v35 = v1.view(s8.key or s8.stage, v2 == "previous" and "previousMe" or "me")
	local rows = v35 and v35.rows and v35.rows[1]

	if rows and v5 and rows.id ~= v5 then
		rows = nil
	end

	if v2 == "country" then
		rows = rows and (v3.myRank and {
			id = rows.id,
			user = rows.user,
			name = rows.name,
			rank = v3.myRank,
			score = rows.score
		} or nil)
	end

	if fn27(v2) then
		local v36 = LAYOUT.bottomRule + a1 - 3 - LAYOUT.pitch

		fn16(x0 - 5, v36 - 4, x1 - x0 + 11, 1, s4)

		if rows then
			fn37(rows, v36, true, false)
		else
			fn16(x0 - 5, v36, x1 - x0 + 11, LAYOUT.pitch, s6)
			fn17(fn14(v35.status == "loading" and "ranking_loading" or "ranking_no_entry"), LAYOUT.paperX + math.floor((LAYOUT.paperR - LAYOUT.paperX) / 2), v36 + math.floor((LAYOUT.pitch - 1) / 2) - 4, s7, "center")
		end
	end

	local v37 = LAYOUT.bottomRule + a1 + 7
	local v38 = fn40(v2)
	local v39
	local total = tonumber(v3.total) or tonumber(v35 and v35.total)

	if total and total > 0 then
		v39 = {
			(Language.getPlural("ranking_players", total, _G.currentGameLang or "ko"))
		}

		local v40 = rows and M.topPercent(rows.rank, total)

		if v40 then
			v39[2] = string.format(fn14("ranking_top_fmt"), v40)
		end
	end

	local v41 = x1 - x0 + 1 - 12

	if v38 and v39 and #v39 > 1 and v41 < fn39(v38) + fn39(v39) then
		v39[2] = nil
	end

	if v38 then
		fn39(v38, x0, v37, "left", M.SEASON_INK)
	end

	if v39 then
		fn39(v39, x1, v37, "right", s3)
	end
end

function M.draw()
	if not s8.open then
		return
	end

	local lg = love.graphics

	lg.push("all")

	local closing = s8.closing and 0 or 1

	if not s8.closing then
		lg.setColor(0, 0, 0, 0.65)
		lg.rectangle("fill", 0, 0, 640, 360)
	end

	local v1 = math.floor((s8.y or -360) + 0.5)
	local v2 = fn24()

	lg.push()
	lg.translate(0, v1)
	lg.setColor(1, 1, 1, 1)

	local v3 = fn4("src/sprites/background/menu/optionwindowrope.png")
	local v4 = fn4("src/sprites/background/menu/optionwindow.png")
	local img = fn4("src/sprites/background/menu/optionpaperbackground.png")
	local v5 = fn4("src/sprites/background/menu/optionwindow_topbar.png")

	if v3 then
		lg.draw(v3, 0, 0)
	end

	if v4 then
		lg.draw(v4, 0, 0)
	end

	if img and v2 then
		local v6 = math.floor(v2 + 0.5)

		fn33(img, LAYOUT.paperTop + v6, v6)
	end

	lg.setColor(1, 1, 1, 1)

	if v5 then
		lg.draw(v5, 0, 0)
	end

	local v7 = fn4("src/sprites/mainmenu/rankingtitle.png")

	if v7 then
		lg.setColor(1, 1, 1, 1)
		lg.draw(v7, 320 - math.floor(v7:getWidth() / 2), LAYOUT.titleY)
	end

	lg.pop()

	if not v2 then
		s9.prev, s9.next, s9.dprev, s9.dnext, s8.bar = nil
	else
		fn41(v1 + math.floor(v2 + 0.5))
	end

	local v8 = fn4("src/sprites/mainmenu/backbutton.png")

	if v8 and not s8.closing then
		local imgW, imgH = v8:getDimensions()
		local backScale = s8.backScale or 0.9

		lg.setColor(1, 1, 1, math.min(1, closing))
		lg.draw(v8, 60, 60, 0, backScale, backScale, imgW / 2, imgH / 2)

		s9.back = {
			x = 60 - imgW * 0.45,
			y = 60 - imgH * 0.45,
			w = imgW * 0.9,
			h = imgH * 0.9
		}
	end

	local gController = rawget(_G, "Controller")

	if gController and gController.mark and not s8.closing then
		for i, item in ipairs({
			"back",
			"dprev",
			"dnext",
			"prev",
			"next"
		}) do
			local v9 = s9[item]

			if v9 then
				gController.mark("ranking", item, v9.x, v9.y, v9.w, v9.h)
			end
		end
	end

	lg.pop()
end

M.kit = {
	drawPaper = fn33,
	drawScrollbar = fn35,
	scrollThumb = fn34
}

local s24 = {
	scale = 0.9,
	pressed = false,
	alpha = 0,
	hovered = false
}

M.menuCrown = s24

function M.menuCrownUpdate(a1, my, rect, a2, a3)
	local v1 = a2 and M.available() and (tonumber(a3) or 1) or 0

	s24.alpha = s24.alpha + (v1 - s24.alpha) * math.min(1, (tonumber(a1) or 0) * 10)

	if s24.alpha < 0.02 then
		s24.rect, s24.hovered = nil, false

		return
	end

	local v2 = M.crownImage()

	if not v2 then
		return
	end

	local imgW, imgH = v2:getDimensions()
	local weight = imgW * s24.scale
	local v3 = imgH * s24.scale

	s24.rect = {
		x = 580 - weight / 2,
		y = 60 - v3 / 2,
		w = weight,
		h = v3
	}

	local open = not s8.open and pointInRect(s24.rect, my, rect)

	if open and not s24.hovered and (not rawget(_G, "Controller") or not Controller.muteHover or not Controller.muteHover()) then
		fn3("playMenuHoverSound")
	end

	s24.hovered = open

	local pressed = s24.pressed and 0.85 or open and 1 or 0.9
	local pressed2 = s24.pressed and 20 or open and 12 or 10

	s24.scale = s24.scale + (pressed - s24.scale) * math.min(1, (tonumber(a1) or 0) * pressed2)
end

local function fn42(a1)
	local v1
	local v2

	for i = 3, 1, -1 do
		local v3 = M.myPlace(a1, i)

		if v3 and (not v1 or v3 < v1) then
			v1, v2 = v3, i
		end
	end

	if v2 then
		return v2, v1
	end

	local loaded = package.loaded["src.ui.mainmenu"]

	for j = 3, 1, -1 do
		if loaded and loaded.isDifficultyCleared and loaded.isDifficultyCleared(a1, j) then
			return j, nil
		end
	end

	return 1, nil
end

function M.drawMenuCrown(a1, a2)
	if s24.alpha < 0.02 then
		return
	end

	local v1 = M.crownImage()

	if not v1 then
		return
	end

	local imgW, imgH = v1:getDimensions()
	local v2 = 0.82 + 0.18 * math.min(1, s24.alpha)

	love.graphics.setColor(1, 1, 1, s24.alpha)
	love.graphics.draw(v1, 580, 60, 0, s24.scale * v2, s24.scale * v2, imgW / 2, imgH / 2)

	s24.difficulty = nil

	if a1 then
		local v3

		if a2 then
			s24.difficulty, v3 = fn42(a1)
		else
			v3 = M.myPlace(a1)
		end

		M.drawCrownGlyph(v1, 580, 60, s24.scale * v2, imgW / 2, imgH / 2, v3, s24.alpha)
	end

	local gController = rawget(_G, "Controller")

	if gController and gController.mark and s24.rect and s24.alpha > 0.5 then
		gController.mark("stage", "ranking", s24.rect.x, s24.rect.y, s24.rect.w, s24.rect.h)
	end
end

function M.menuCrownPress(my, rect)
	if s24.alpha > 0.5 and pointInRect(s24.rect, my, rect) then
		s24.pressed = true

		return true
	end

	return false
end

function M.menuCrownRelease(my, rect, a1)
	if not s24.pressed then
		return false
	end

	s24.pressed = false

	if pointInRect(s24.rect, my, rect) then
		fn3("playButtonClickSound")
		M.open(a1, s24.difficulty)
	end

	return true
end

local s25 = {
	drawn = {},
	rects = {}
}

M.menuPlace = s25

function M.myPlace(a1, a2)
	if not M.available() then
		return nil
	end

	local v1 = fn2()
	local v2 = v1.myId()
	local v3 = v1.view(a2 and v1.campaignKey(a1, a2) or a1, "me")
	local rows = v3 and v3.rows and v3.rows[1]

	if rows and v2 ~= nil and rows.id == v2 then
		return tonumber(rows.rank)
	end

	return nil
end

function M.trophyImage(a1)
	local v1 = math.floor(tonumber(a1) or 1)

	return fn4(s11[math.max(1, math.min(4, v1))])
end

local s26 = {
	{
		0,
		0
	},
	{
		1,
		1
	},
	{
		2,
		2
	},
	{
		1,
		3
	},
	{
		0,
		4
	}
}

function M.drawChevron(a1, a2, a3, a4, a5)
	local function fn44(a6, a7)
		for j, item2 in ipairs(s26) do
			love.graphics.rectangle("fill", a1 + item2[1] + a6, a2 + item2[2] + a7, 1, 1)
		end
	end

	if a5 then
		love.graphics.setColor(0.1803921568627451, 0.13333333333333333, 0.1843137254901961, a4)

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
			fn44(item[1], item[2])
		end
	end

	love.graphics.setColor(a3[1], a3[2], a3[3], a4)
	fn44(0, 0)
end

function M.setMenuPlace(stage, a1, a2, weight, a3, a4, difficulty)
	if not stage or (tonumber(a4) or 0) < 0.5 then
		return
	end

	local v1 = difficulty or "e"

	s25.drawn[v1] = {
		x = a1,
		y = a2,
		w = weight,
		h = a3,
		stage = stage,
		difficulty = difficulty
	}

	local gController = rawget(_G, "Controller")

	if gController and gController.mark then
		gController.mark("stage", "rankplace" .. (difficulty or ""), a1, a2, weight, a3)
	end
end

function M.menuPlaceHovered(a1)
	return s25.hovered ~= nil and s25.hovered == (a1 or "e")
end

local function fn43()
	return next(s25.drawn) and s25.drawn or s25.rects
end

function M.menuPlaceUpdate(my, rect, a1)
	s25.rects, s25.drawn = s25.drawn, {}

	if not a1 then
		s25.rects, s25.hovered, s25.pressed = {}

		return
	end

	local v1

	if not s8.open then
		for k, rect2 in pairs(s25.rects) do
			if pointInRect(rect2, my, rect) then
				v1 = k
			end
		end
	end

	if v1 and v1 ~= s25.hovered and (not rawget(_G, "Controller") or not Controller.muteHover or not Controller.muteHover()) then
		fn3("playMenuHoverSound")
	end

	s25.hovered = v1
end

function M.menuPlacePress(my, rect)
	if s8.open then
		return false
	end

	for k, rect2 in pairs(fn43()) do
		if pointInRect(rect2, my, rect) then
			s25.pressed = k

			return true
		end
	end

	return false
end

function M.menuPlaceRelease(my, rect)
	if not s25.pressed then
		return false
	end

	local pressed = fn43()[s25.pressed]

	s25.pressed = nil

	if pressed and pointInRect(pressed, my, rect) then
		fn3("playButtonClickSound")
		M.open(pressed.stage, pressed.difficulty)
	end

	return true
end

function M._reset()
	s8.open, s8.closing, s8.t, s8.view, s8.scroll, s8.hover, s8.pressed = false, false, 0, 1, 0
	s8.y, s8.v, s8.paperT = -360, 0, 0
	s24.scale, s24.alpha, s24.rect, s24.pressed, s24.hovered = 0.9, 0, nil, false, false
	s25.drawn, s25.rects, s25.hovered, s25.pressed = {}, {}
	s8.difficulty, s8.key, s8.drag, s8.bar = nil
	s9 = {}
end

return M
