if jit then
	jit.off(true, true)
end

local Language = require("src.data.language")
local M = {}

local function fn1()
	return M._game or require("src.game.achievements")
end

M.CATEGORIES = {
	{
		key = "campaign",
		label = "menu_mode_campaign",
		ids = {
			"ACH_FIRST_WIN",
			"ACH_FIRST_CLEAR",
			"ACH_HARD_S1",
			"ACH_HARD_S2",
			"ACH_HARD_S3",
			"ACH_HARD_S4",
			"ACH_HARD_S5",
			"ACH_HARD_S6",
			"ACH_ALL_CLEARS"
		}
	},
	{
		key = "endless",
		label = "menu_mode_endless",
		ids = {
			"ACH_ENDLESS_10",
			"ACH_ENDLESS_50",
			"ACH_ENDLESS_70",
			"ACH_ENDLESS_90",
			"ACH_ENDLESS_110",
			"ACH_ENDLESS_130",
			"ACH_ENDLESS_ALL_ABYSS"
		}
	},
	{
		key = "ranking",
		label = "ach_cat_ranking",
		ids = {
			"ACH_RANKED",
			"ACH_SPEEDRUN"
		}
	},
	{
		key = "slot",
		label = "ach_cat_slot",
		ids = {
			"ACH_JACKPOT",
			"ACH_FIRST_JUDGEMENT_LOSS",
			"ACH_FOUR_LINES",
			"ACH_STONE",
			"ACH_BLAST_6",
			"ACH_QUEST_30"
		}
	},
	{
		key = "army",
		label = "ach_cat_army",
		ids = {
			"ACH_ABSORB",
			"ACH_RANK3",
			"ACH_LEGENDARY",
			"ACH_PRISM",
			"ACH_IMPRINT",
			"ACH_SYNERGY_MAX",
			"ACH_SYNERGY_ALL",
			"ACH_FIVE_RANK3",
			"ACH_ABSORB_SIX",
			"ACH_ABSORB_LV100",
			"ACH_JOKERS_2"
		}
	},
	{
		key = "challenge",
		label = "ach_cat_challenge",
		ids = {
			"ACH_NO_BASE_DAMAGE",
			"ACH_NO_DEATHS",
			"ACH_NORMAL_ONLY_BOSS",
			"ACH_SOLO_WIN",
			"ACH_CLOSE_CALL",
			"ACH_NO_SHOP",
			"ACH_JUDGE_CLEAN",
			"ACH_GOLD_10000",
			"ACH_LAST_HEART",
			"ACH_DAVID",
			"ACH_THREE_UNITS",
			"ACH_BABYLON",
			"ACH_NO_RANK2",
			"ACH_LOYAL",
			"ACH_NO_ASSIST",
			"ACH_NUDGE_3LINES",
			"ACH_BLAST_4LINES",
			"ACH_PURE_FACTION",
			"ACH_EIGHT_SUMMONS"
		}
	},
	{
		key = "collection",
		label = "ach_cat_collection",
		ids = {
			"ACH_CODEX_UNITS",
			"ACH_CODEX_ENEMIES",
			"ACH_CODEX_CORES",
			"ACH_CODEX_ITEMS",
			"ACH_UPGRADE_30",
			"ACH_UPGRADE_ALL"
		}
	},
	{
		key = "records",
		label = "ach_cat_records",
		ids = {
			"ACH_PLAY_50H",
			"ACH_RUNS_100",
			"ACH_BOSS_100",
			"ACH_ALL"
		}
	}
}
M.ICONS = {
	ACH_FIRST_WIN = {
		glyph = "swords"
	},
	ACH_FIRST_CLEAR = {
		glyph = "check"
	},
	ACH_HARD_S1 = {
		glyph = "stage1"
	},
	ACH_HARD_S2 = {
		glyph = "stage2"
	},
	ACH_HARD_S3 = {
		glyph = "stage3"
	},
	ACH_HARD_S4 = {
		glyph = "stage4"
	},
	ACH_HARD_S5 = {
		glyph = "stage5"
	},
	ACH_HARD_S6 = {
		glyph = "stage6"
	},
	ACH_ALL_CLEARS = {
		glyph = "crown"
	},
	ACH_ENDLESS_10 = {
		glyph = "endless"
	},
	ACH_ENDLESS_50 = {
		glyph = "endless"
	},
	ACH_ENDLESS_70 = {
		glyph = "endless"
	},
	ACH_ENDLESS_90 = {
		glyph = "endless"
	},
	ACH_ENDLESS_110 = {
		glyph = "endless"
	},
	ACH_ENDLESS_130 = {
		glyph = "enemies"
	},
	ACH_ENDLESS_ALL_ABYSS = {
		glyph = "crown"
	}
}

local s1 = {
	army = "swords",
	ranking = "crown",
	records = "endless",
	challenge = "enemies",
	slot = "check",
	collection = "check"
}

for i, item in ipairs(M.CATEGORIES) do
	for j, id in ipairs(item.ids) do
		if not M.ICONS[id] then
			M.ICONS[id] = {
				glyph = s1[item.key] or "check"
			}
		end
	end
end

M.ICONS.ACH_ALL = {
	glyph = "crown"
}

local function fn2(a1, a2, a3)
	return {
		a1 / 255,
		a2 / 255,
		a3 / 255
	}
end

local s2 = fn2(62, 53, 70)
local s3 = fn2(216, 211, 175)
local s4 = fn2(18, 17, 14)
local s5 = fn2(46, 34, 47)
local s6 = fn2(138, 122, 95)
local s7 = fn2(187, 173, 133)
local s8 = fn2(207, 201, 164)
local s9 = fn2(232, 214, 140)
local s10 = fn2(150, 62, 40)
local s11 = 0.32

M.LAYOUT = {
	x0 = 210,
	paperTop = 72,
	bottomRule = 262,
	descH = 32,
	descY = 227,
	descRule = 223,
	scrollX = 437,
	pitch = 26,
	rows = 116,
	headerRule = 112,
	firstLine = 98,
	x1 = 427
}

local LAYOUT = M.LAYOUT

M.ROWS_SHOWN = 4
M.INK_ROWS = {
	text = {
		1,
		9
	},
	arrow = {
		3,
		7
	},
	small = {
		1,
		7
	},
	medal = {
		0,
		13
	},
	node = {
		0,
		17
	},
	coin = {
		0,
		23
	},
	check = {
		0,
		8
	}
}

local function fn3(a1, a2)
	return math.floor(a1 - (a2[1] + a2[2]) / 2 + 0.5)
end

local s12 = {
	backScale = 0.9,
	t = 0,
	paperT = 0,
	v = 0,
	y = -360,
	scroll = 0,
	sel = 1,
	cat = 1,
	closing = false,
	open = false
}

M.state = s12

local s13 = {}
local s14

local function fn4(a1, ...)
	local v1 = rawget(_G, a1)

	if type(v1) == "function" then
		return v1(...)
	end
end

function M.isOpen()
	return s12.open == true
end

local s15 = {}

local function fn5(a1)
	if s15[a1] == nil then
		local ok, res = pcall(love.graphics.newImage, a1)

		if ok and res then
			res:setFilter("nearest", "nearest")
		end

		s15[a1] = ok and res or false
	end

	return s15[a1] or nil
end

local s16 = "src/sprites/background/menu/"
local s17 = "src/sprites/icons/achievements/"

local function fn6()
	return _G.currentGameLang or "ko"
end

local function fn7(a1)
	return Language.getText(a1, fn6())
end

local function fn8()
	local gUi = rawget(_G, "ui")

	return gUi and gUi.font or love.graphics.getFont()
end

local function fn9()
	return require("src.ui.widgets").text_fit
end

local function fn10()
	local v1, v2 = fn9().smallFont(fn6(), fn8())

	return v1 or fn8(), v2 or 1
end

local function fn11(a1, a2)
	love.graphics.setColor(a1[1], a1[2], a1[3], a2 or 1)
end

local function fn12(right, a1, a2, pitch, a3, a4)
	fn11(a3, a4)
	love.graphics.rectangle("fill", right, a1, a2, pitch)
end

local function fn13(a1, a2, a3, a4, a5, a6)
	local v1 = fn8()
	local height = v1:getHeight()
	local v2 = fn9().fit(a1, a4, v1, {
		maxLines = 1,
		lang = fn6(),
		maxH = height
	})

	fn11(a5)
	fn9().draw(v2, a2, a3, a4, height, {
		align = a6 or "left",
		key = "ach:" .. a1
	})

	return v2
end

local function fn14(a1, x0, a2, a3, a4, a5)
	local v1 = fn8()
	local v2 = fn9().fitBlock(a1, a3, a4, v1, {
		lang = fn6(),
		lineH = v1:getHeight() + 3
	})

	fn11(a5)
	fn9().drawBlock(v2, x0, a2, a3, a4, {
		key = "ach:block:" .. a1
	})

	return v2
end

local function fn15(a1, a2, a3, a4, a5)
	local v1 = fn5("src/sprites/icons/achievements/glyph_" .. tostring(a1) .. ".png")

	if not v1 then
		return
	end

	local imgW, imgH = v1:getDimensions()
	local v2 = math.floor(a2 - imgW * a4 / 2 + 0.5)
	local v3 = math.floor(a3 - imgH * a4 / 2 + 0.5)

	fn11(s2, a5 and 1 or s11)
	love.graphics.draw(v1, v2, v3, 0, a4, a4)
end

local function fn16(a1, a2)
	return fn5(s17 .. "ach_" .. a1:gsub("^ACH_", ""):lower() .. (a2 and "" or "_locked") .. ".png")
end

local function fn17(id2)
	return "ach_" .. id2:gsub("^ACH_", ""):lower()
end

local function fn18(id2)
	local v1 = fn1()
	local v2, v3 = v1.progress(id2)
	local ICONS = M.ICONS[id2] or {}
	local v4 = v1.isHidden and v1.isHidden(id2) or false

	return {
		id = id2,
		done = v1.isUnlocked(id2),
		have = v2,
		need = v3,
		at = v1.unlockedAt(id2),
		glyph = ICONS.glyph,
		hidden = v4,
		name = fn7(v4 and "achievements_hidden_name" or fn17(id2) .. "_name"),
		desc = fn7(v4 and "achievements_hidden_desc" or fn17(id2) .. "_desc")
	}
end

M.info = fn18

local function fn19(a1)
	if a1.done then
		return fn7("achievements_done"), true
	end

	return fn7("achievements_locked"), false
end

M.status = fn19

local function fn20(a1)
	if not a1.done and a1.have and a1.need then
		return string.format("%d/%d", a1.have, a1.need)
	end

	return nil
end

M.progressText = fn20

local function fn21()
	return M.CATEGORIES[s12.cat] or M.CATEGORIES[1]
end

local function fn22()
	local v1 = {}

	for k, id2 in ipairs(fn21().ids) do
		v1[k] = fn18(id2)
	end

	return v1
end

local function fn23(a1)
	local count = 0
	local count2 = 0

	for k, item2 in ipairs(a1 and {
		a1
	} or M.CATEGORIES) do
		for i2, id2 in ipairs(item2.ids) do
			count2 = count2 + 1

			if fn1().isUnlocked(id2) then
				count = count + 1
			end
		end
	end

	return count, count2
end

M.counts = fn23

local function fn24()
	return require("src.ui.ranking").motion()
end

function M.open()
	if not s12.open then
		s12.y, s12.v = fn24().hiddenY, 0
	end

	s12.open, s12.closing, s12.t, s12.paperT = true, false, 0, 0
	s12.sel, s12.scroll, s12.hover, s12.pressed, s12.drag = 1, 0
	s12.backScale = 0.9
	s13, s14 = {}

	fn4("playWoodDropSoundDelayed", 0.2)
end

function M.close()
	if not s12.open or s12.closing then
		return
	end

	s12.closing = true
	s12.pressed, s12.drag = nil

	fn4("playWoodUpSound")
end

function M.switchCategory(a1)
	s12.cat = (s12.cat - 1 + a1) % #M.CATEGORIES + 1
	s12.sel, s12.scroll, s12.drag = 1, 0

	fn4("playButtonClickSound")

	return true
end

function M.setCategory(a1)
	if a1 == s12.cat or not M.CATEGORIES[a1] then
		return false
	end

	s12.cat, s12.sel, s12.scroll, s12.drag = a1, 1, 0

	fn4("playButtonClickSound")

	return true
end

function M.scrollBy(a1)
	local ROWS_SHOWN = math.max(0, #fn21().ids - M.ROWS_SHOWN)
	local scroll = math.max(0, math.min(ROWS_SHOWN, s12.scroll + a1))

	if scroll == s12.scroll then
		return false
	end

	s12.scroll = scroll

	return true
end

function M.step(dt)
	s12.sel = math.max(1, math.min(#fn21().ids, s12.sel + dt))

	if s12.sel <= s12.scroll then
		s12.scroll = s12.sel - 1
	end

	if s12.sel > s12.scroll + M.ROWS_SHOWN then
		s12.scroll = s12.sel - M.ROWS_SHOWN
	end

	return true
end

local s18 = 5

local function fn25(a1)
	return require("src.ui.ranking").kit.scrollThumb(a1.y, a1.h, s12.scroll, a1.count, a1.shown)
end

local function fn26(rect)
	local v1 = s14
	local drag = s12.drag

	if not v1 or not drag then
		return
	end

	local v2, v3, v4 = fn25(v1)
	local v5 = v1.count - v1.shown
	local v6 = v4 > 0 and (rect - drag.grabY - v1.y) / v4 or 0

	s12.scroll = math.max(0, math.min(v5, math.floor(v6 * v5 + 0.5)))
end

local function fn27(my, rect)
	local v1 = s14

	if not v1 or v1.count <= v1.shown then
		return false
	end

	if my < v1.x - s18 or my > v1.x + v1.w + s18 or rect < v1.y or rect > v1.y + v1.h then
		return false
	end

	local v2, v3 = fn25(v1)
	local v4 = v2 <= rect and rect <= v2 + v3

	s12.drag = {
		grabY = v4 and rect - v2 or v3 * 0.5
	}

	if not v4 then
		fn26(rect)
	end

	return true
end

local function fn28()
	local mouseX, mouseY = love.mouse.getPosition()
	local gScreenScale = rawget(_G, "screenScale") or 1

	return (mouseX - (rawget(_G, "screenOffsetX") or 0)) / gScreenScale, (mouseY - (rawget(_G, "screenOffsetY") or 0)) / gScreenScale
end

local function pointInRect(rect, my, rect2)
	return rect and my >= rect.x and my < rect.x + rect.w and rect2 >= rect.y and rect2 < rect.y + rect.h
end

M.PAPER_DELAY, M.PAPER_DROP, M.PAPER_RISE = 0.08, 0.45, 40

local function fn29()
	local v1 = (s12.paperT or 0) - M.PAPER_DELAY

	if v1 < 0 then
		return nil
	end

	local PAPER_DROP = math.min(1, v1 / M.PAPER_DROP)
	local v2 = 1 - (1 - PAPER_DROP) * (1 - PAPER_DROP) * (1 - PAPER_DROP)

	return -M.PAPER_RISE * (1 - v2)
end

local function fn30(dt)
	local v1 = fn24()
	local hiddenY = s12.closing and v1.hiddenY or v1.visibleY
	local v2 = s12.y or v1.hiddenY
	local v3 = s12.v or 0
	local v4 = v3 + ((hiddenY - v2) * v1.k - v1.damping * v3) * dt

	if v1.maxVel and v1.maxVel > 0 then
		v4 = math.max(-v1.maxVel, math.min(v1.maxVel, v4))
	end

	local v5 = v2 + v4 * dt

	if math.abs(v4) < 0.02 and math.abs(hiddenY - v5) < v1.snapEps then
		v5, v4 = hiddenY, 0
	end

	s12.y, s12.v = v5, v4

	if s12.closing and v5 <= v1.hiddenY + v1.snapEps then
		s12.open, s12.closing, s12.t, s12.y, s12.v = false, false, 0, v1.hiddenY, 0
	end
end

function M.update(dt)
	if not s12.open then
		return
	end

	dt = tonumber(dt) or 0

	if not s12.closing then
		s12.t = s12.t + dt
		s12.paperT = (s12.paperT or 0) + dt
	end

	fn30(dt)

	if not s12.open then
		return
	end

	local my, rect2 = fn28()

	if s12.drag then
		if not love.mouse.isDown(1) then
			s12.drag = nil
		else
			fn26(rect2)
		end
	end

	local v1

	for k, rect in pairs(s13) do
		if pointInRect(rect, my, rect2) then
			v1 = k
		end
	end

	if v1 ~= s12.hover and v1 and (not rawget(_G, "Controller") or not Controller.muteHover or not Controller.muteHover()) then
		fn4("playMenuHoverSound")
	end

	s12.hover = v1

	local v2 = v1 and tonumber(v1:match("^item(%d+)$"))

	if v2 then
		s12.sel = v2
	end

	local v3 = s12.pressed == "back" and 0.85 or v1 == "back" and 1 or 0.9

	s12.backScale = s12.backScale + (v3 - s12.backScale) * math.min(1, dt * 12)
end

function M.mousepressed(my, rect, a1)
	if not s12.open then
		return false
	end

	if s12.closing or (s12.paperT or 0) < M.PAPER_DELAY + 0.15 then
		return true
	end

	s12.pressed = nil

	if a1 == 1 and fn27(my, rect) then
		return true
	end

	for k, rect2 in pairs(s13) do
		if pointInRect(rect2, my, rect) then
			s12.pressed = k
		end
	end

	return true
end

function M.mousereleased(my, rect, a1)
	if not s12.open then
		return false
	end

	if s12.drag then
		s12.drag = nil

		return true
	end

	local pressed = s12.pressed

	s12.pressed = nil

	if pressed and pointInRect(s13[pressed], my, rect) then
		if pressed == "back" then
			fn4("playButtonClickSound")
			M.close()
		elseif pressed == "prev" then
			M.switchCategory(-1)
		elseif pressed == "next" then
			M.switchCategory(1)
		elseif pressed:match("^item%d+$") then
			s12.sel = tonumber(pressed:match("%d+"))

			fn4("playButtonClickSound")
		end
	end

	return true
end

function M.wheelmoved(a1, a2)
	if not s12.open then
		return false
	end

	a2 = tonumber(a2) or 0

	if a2 ~= 0 then
		M.scrollBy(a2 > 0 and -1 or 1)
	end

	return true
end

function M.keypressed(self)
	if not s12.open then
		return false
	end

	if type(self) == "string" and self:match("^f%d+$") then
		return false
	end

	if self == "escape" then
		M.close()
	elseif self == "left" or self == "a" then
		M.switchCategory(-1)
	elseif self == "right" or self == "d" then
		M.switchCategory(1)
	elseif self == "up" or self == "w" then
		M.step(-1)
	elseif self == "down" or self == "s" then
		M.step(1)
	end

	return true
end

local function fn31(a1, a2, a3, a4)
	local lg = love.graphics
	local x0 = LAYOUT.x0
	local x1 = LAYOUT.x1
	local pitch = LAYOUT.pitch
	local INK_ROWS = M.INK_ROWS
	local v1 = a2 == s12.sel

	if v1 then
		fn12(x0 - 5, a3, x1 - x0 + 11, pitch, s9)
	elseif a4 then
		fn12(x0 - 5, a3, x1 - x0 + 11, pitch, s8)
	end

	local v2 = a3 + (pitch - 1) / 2
	local v3 = fn16(a1.id, a1.done)

	if not v3 then
		local v4 = fn5(s16 .. "collection_node.png")
		local v5 = fn3(v2, INK_ROWS.node)

		if v4 then
			lg.setColor(1, 1, 1, a1.done and 1 or 0.55)
			lg.draw(v4, x0, v5)
		end

		if a1.done then
			fn12(x0 + 1, v5 + 1, 16, 16, s3)
		end

		fn15(a1.glyph, x0 + 9, v5 + 9, 0.5, a1.done)
	else
		lg.setColor(1, 1, 1, 1)
		lg.draw(v3, x0 - 3, fn3(v2, INK_ROWS.coin))
	end

	local v6 = x1
	local v7 = fn20(a1)
	local done = a1.done and fn5(s17 .. "done_check.png")

	if done then
		local width = done:getWidth()

		lg.setColor(1, 1, 1, 1)
		lg.draw(done, x1 - width + 1, fn3(v2, INK_ROWS.check))

		v6 = x1 - width - 8
	elseif v7 then
		local v8 = math.ceil(fn8():getWidth(v7))

		fn13(v7, x1 - v8, fn3(v2, INK_ROWS.text), v8, v1 and s10 or s6, "right")

		v6 = x1 - v8 - 8
	end

	local v9 = x0 + 25
	local v10 = a3 + 4

	fn13(a1.name, v9, v10 - INK_ROWS.text[1], v6 - v9, v1 and s10 or a1.done and s4 or s6)

	local v11, v12 = fn19(a1)
	local v13, v14 = fn10()

	lg.setFont(v13)
	fn11(v1 and s10 or v12 and s5 or s6)
	lg.print(v11, v9, v10 + (INK_ROWS.text[2] - INK_ROWS.text[1] + 1) + 3 - INK_ROWS.small[1], 0, v14, v14)

	s13["item" .. a2] = {
		x = x0 - 5,
		y = a3,
		w = x1 - x0 + 11,
		h = pitch
	}
end

function M.factionRows()
	local v1 = fn1()
	local v2 = {}

	for k, id2 in ipairs(require("src.data.faction").ids) do
		v2[k] = {
			id = id2,
			name = fn7("faction." .. id2),
			done = v1.factionDone and v1.factionDone(id2) == true,
			icon = "src/sprites/icons/sloticons/" .. id2 .. ".png"
		}
	end

	return v2
end

local s19 = {
	textX = 26,
	right = 636,
	row = 20,
	pad = 8,
	x = 492,
	y = 92,
	gap = 6,
	rim = {
		0.24313725490196078,
		0.20784313725490197,
		0.27450980392156865,
		1
	}
}

M.FACTION_TIP = s19

function M.factionTipSize(font)
	local v1 = fn5(s17 .. "done_check.png")
	local v2 = M.factionRows()
	local v3 = 0

	for k, item2 in ipairs(v2) do
		v3 = math.max(v3, font:getWidth(item2.name))
	end

	return s19.textX + v3 + s19.gap + (v1 and v1:getWidth() or 0) + s19.pad * 2, #v2 * s19.row + s19.pad * 2 - 2
end

local function fn32(a1)
	local lg = love.graphics
	local gUi = rawget(_G, "ui")
	local tooltip = gUi and gUi.tooltip
	local font = tooltip and tooltip.font or fn8()
	local v1 = fn5(s17 .. "done_check.png")
	local v2, pitch = M.factionTipSize(font)
	local right = math.min(s19.x, s19.right - v2)
	local v3 = s19.y + a1

	if not tooltip or not tooltip.drawPixelRoundedRect then
		fn12(right, v3, v2, pitch, {
			0,
			0,
			0
		}, 0.95)
	else
		tooltip:drawPixelRoundedRect(right, v3, v2, pitch, {
			0,
			0,
			0,
			0.95
		}, nil)
	end

	lg.setFont(font)

	for k, factionRow in ipairs(M.factionRows()) do
		local v4 = v3 + s19.pad + (k - 1) * s19.row
		local v5 = fn5(factionRow.icon)

		require("src.ui.widgets").faction_badge.drawIcon(v5, right + s19.pad, v4, 1, 1, s19.rim, not factionRow.done and 0.55 or nil)

		local done = factionRow.done and 1 or 0.55

		lg.setColor(done, done, done, 1)
		lg.print(factionRow.name, right + s19.pad + s19.textX, v4 + 4)

		if factionRow.done and v1 then
			lg.setColor(1, 1, 1, 1)
			lg.draw(v1, right + v2 - s19.pad - v1:getWidth(), v4 + math.floor((18 - v1:getHeight()) / 2))
		end
	end
end

local function fn33(a1)
	local lg = love.graphics
	local x0 = LAYOUT.x0
	local x1 = LAYOUT.x1
	local v1 = fn8()
	local INK_ROWS = M.INK_ROWS
	local v2 = LAYOUT.firstLine + a1 - INK_ROWS.text[1]
	local v3 = v2 + (INK_ROWS.text[1] + INK_ROWS.text[2]) / 2
	local v4 = fn5(s17 .. "header_medal.png")

	if v4 then
		lg.setColor(1, 1, 1, 1)
		lg.draw(v4, x0 + 3, fn3(v3, INK_ROWS.medal))
	end

	local v5, v6 = fn23(fn21())

	lg.setFont(v1)
	fn11(s5)
	lg.print(string.format("%d/%d", v5, v6), x0 + 18, v2)

	local v7 = 0

	for k, item2 in ipairs(M.CATEGORIES) do
		v7 = math.max(v7, v1:getWidth(fn7(item2.label)))
	end

	local v8 = math.ceil(v7 / 2) + 12
	local v9 = x1 - v8
	local v10 = fn3(v3, INK_ROWS.arrow)
	local width = v1:getWidth(">")

	fn11(s12.hover == "prev" and s10 or s4)
	lg.print("<", v9 - v8 - 2, v10)
	fn11(s12.hover == "next" and s10 or s4)
	lg.print(">", x1 - width + 1, v10)

	local v11 = fn7(fn21().label)

	fn11(s4)
	lg.print(v11, math.floor(v9 - v1:getWidth(v11) / 2 + 0.5), v2)

	s13.prev = {
		w = 16,
		h = 17,
		x = v9 - v8 - 8,
		y = v2 - 4
	}
	s13.next = {
		w = 16,
		h = 17,
		x = x1 - 11,
		y = v2 - 4
	}

	fn12(x0 - 5, LAYOUT.headerRule + a1, x1 - x0 + 11, 1, s7)

	local v12 = fn22()
	local v13 = LAYOUT.rows + a1
	local ROWS_SHOWN = M.ROWS_SHOWN

	s12.scroll = math.max(0, math.min(s12.scroll, math.max(0, #v12 - ROWS_SHOWN)))

	for idx in pairs(s13) do
		if idx:match("^item") then
			s13[idx] = nil
		end
	end

	for i2 = 1, ROWS_SHOWN do
		local v14 = s12.scroll + i2
		local v15 = v12[v14]

		if not v15 then
			break
		end

		fn31(v15, v14, v13 + (i2 - 1) * LAYOUT.pitch, v14 % 2 == 0)
	end

	local Kit = require("src.ui.ranking").kit

	if Kit then
		Kit.drawScrollbar(LAYOUT.scrollX, v13, ROWS_SHOWN * LAYOUT.pitch, s12.scroll, #v12, ROWS_SHOWN)
	end

	s14 = {
		w = 7,
		x = LAYOUT.scrollX - 1,
		y = v13,
		h = ROWS_SHOWN * LAYOUT.pitch,
		count = #v12,
		shown = ROWS_SHOWN
	}

	fn12(x0 - 5, LAYOUT.descRule + a1, x1 - x0 + 11, 1, s7)

	local sel = v12[s12.sel]

	if sel then
		fn14(sel.desc, x0, LAYOUT.descY + a1, x1 - x0 + 1, LAYOUT.descH, s5)
	end

	local v16, v17 = fn23()
	local v18, v19 = fn10()
	local v20 = fn7("achievements_total") .. " " .. string.format("%d/%d", v16, v17)

	lg.setFont(v18)
	fn11(s6)
	lg.print(v20, x1 - math.ceil(v18:getWidth(v20) * v19) + 1, LAYOUT.bottomRule + a1 + 6, 0, v19, v19)

	if sel and sel.id == "ACH_SYNERGY_ALL" then
		fn32(a1)
	end
end

function M.draw()
	if not s12.open then
		return
	end

	local lg = love.graphics

	lg.push("all")

	s13.prev, s13.next = nil

	if not s12.closing then
		lg.setColor(0, 0, 0, 0.65)
		lg.rectangle("fill", 0, 0, 640, 360)
	end

	local v1 = math.floor((s12.y or -360) + 0.5)
	local v2 = fn29()

	lg.push()
	lg.translate(0, v1)
	lg.setColor(1, 1, 1, 1)

	local v3 = fn5(s16 .. "optionwindowrope.png")
	local v4 = fn5(s16 .. "optionwindow.png")
	local v5 = fn5(s16 .. "optionpaperbackground.png")
	local v6 = fn5(s16 .. "optionwindow_topbar.png")
	local Kit = require("src.ui.ranking").kit

	if v3 then
		lg.draw(v3, 0, 0)
	end

	if v4 then
		lg.draw(v4, 0, 0)
	end

	if v5 and v2 and Kit then
		local v7 = math.floor(v2 + 0.5)

		Kit.drawPaper(v5, LAYOUT.paperTop + v7, v7)
	end

	lg.setColor(1, 1, 1, 1)

	if v6 then
		lg.draw(v6, 0, 0)
	end

	local v8 = fn5("src/sprites/mainmenu/achievementtitle.png")

	if v8 then
		lg.draw(v8, 320 - math.floor(v8:getWidth() / 2), 23)
	end

	lg.pop()

	if v2 then
		local ok, res = pcall(fn33, v1 + math.floor(v2 + 0.5))

		if not ok then
			print("[achievements] draw failed: " .. tostring(res))
		end
	end

	local v9 = fn5("src/sprites/mainmenu/backbutton.png")

	if v9 and not s12.closing then
		local imgW, imgH = v9:getDimensions()
		local backScale = s12.backScale or 0.9

		lg.setColor(1, 1, 1, 1)
		lg.draw(v9, 60, 60, 0, backScale, backScale, imgW / 2, imgH / 2)

		s13.back = {
			x = 60 - imgW * 0.45,
			y = 60 - imgH * 0.45,
			w = imgW * 0.9,
			h = imgH * 0.9
		}
	end

	local gController = rawget(_G, "Controller")

	if gController and gController.mark and not s12.closing then
		local v10 = {
			"back",
			"prev",
			"next"
		}

		for k = 1, #fn21().ids do
			v10[#v10 + 1] = "item" .. k
		end

		for i2, item2 in ipairs(v10) do
			local v11 = s13[item2]

			if v11 then
				gController.mark("achievements", item2, v11.x, v11.y, v11.w, v11.h)
			end
		end
	end

	lg.pop()
end

function M._hits()
	return s13
end

function M._bar()
	return s14
end

function M._reset()
	s12.open, s12.closing, s12.cat, s12.sel, s12.scroll, s12.drag = false, false, 1, 1, 0
	s13, s14 = {}
end

return M
