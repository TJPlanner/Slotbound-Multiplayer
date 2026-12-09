-- Submodule: src.ui.flow.machine_select

local abyss_doors = require("src.ui.flow.abyss_doors")

local M = {}
local s1 = {
	active = false,
	entries = {}
}

M.state = s1
M.PICK_HOLD = 0.62

local s2 = {}
local s3 = "src/sprites/mainmenu/machineselect/"

local function fn1()
	return require("src.game.machines")
end

local function fn2(a1, a2, a3)
	if a1 < a2 then
		return a2
	elseif a3 < a1 then
		return a3
	end

	return a1
end

local function fn3(a1, a2, a3)
	return a1 + (a2 - a1) * fn2(a3, 0, 1)
end

local function fn4(a1)
	a1 = fn2(a1, 0, 1)

	return a1 * a1 * (3 - 2 * a1)
end

local function fn5(a1, a2)
	if not love.graphics or not love.graphics.newImage then
		return nil
	end

	local ok, res = pcall(love.graphics.newImage, a1)

	if not ok or not res then
		return nil
	end

	res:setFilter("nearest", "nearest")

	local v1

	if a2 and love.image then
		local ok2, res2 = pcall(love.image.newImageData, a1)

		if ok2 then
			v1 = res2
		end
	end

	return res, v1
end

local function fn6(a1, a2)
	s2._art = s2._art or {}

	if s2._art[a1] == nil then
		s2._art[a1] = fn5(a2) or false
	end

	return s2._art[a1] or nil
end

function M.adopt(a1, a2)
	s2[fn1().normalize(a1)] = a2
end

function M.images(a1)
	a1 = fn1().normalize(a1)

	if s2[a1] then
		return s2[a1]
	end

	local v1 = fn1().skinPaths(a1)
	local v2 = {
		slot = fn5(v1.slot),
		left = fn5(v1.left),
		body = fn5(v1.body)
	}

	v2.head, v2.headData = fn5(v1.head, true)
	v2.laugh, v2.laughData = fn5(v1.laugh, true)
	v2.shadow = fn5(v1.shadow)

	if v1.button then
		v2.button, v2.buttonData = fn5(v1.button, true)

		if v2.button then
			local imgW, imgH = v2.button:getDimensions()

			v2.buttonQuads = {
				love.graphics.newQuad(0, 0, 39, 28, imgW, imgH),
				love.graphics.newQuad(39, 0, 39, 28, imgW, imgH)
			}
		end
	end

	s2[a1] = v2

	return v2
end

function M.isActive()
	return s1.active == true
end

function M.isBusy()
	return s1.active == true and s1.phase ~= "idle"
end

function M.reset()
	s1.active = false
	s1.phase = "closed"
	s1.entries = {}
	s1.onClosed, s1.result, s1.picked, s1.pressed = nil
	s1.hoverCard = nil
	s1.stones, s1.hoverStone, s1.pressedStone = {}
	s1.offer, s1.reserved = {}
	s1.stand, s1.carried, s1.endless = "open", nil, false
	s1.favs, s1.hoverFav, s1.pressedFav, s1.pick, s1.cands = {}
end

function M.open(a1, a2, a3)
	s1.active = true
	s1.phase = "enter"
	s1.t = 0
	s1.stage, s1.difficulty = a1, a2
	s1.host = a3 or s1.host or {}
	s1.picked, s1.pickT, s1.result = nil, 0
	s1.pressed = nil
	s1.hoverCard = nil
	s1.entries = {}

	local loaded = package.loaded["src.ui.upgrade"]
	local valType = type(loaded) ~= "table" or not loaded.isBlastMachineUnlocked or loaded.isBlastMachineUnlocked()
	local v1 = not valType and loaded.isBlastMachineOffered ~= nil and loaded.isBlastMachineOffered()

	for i, item in ipairs(fn1().ORDER) do
		if item ~= "blast" or valType or v1 then
			s1.entries[#s1.entries + 1] = {
				hover = 0,
				press = 0,
				pop = 0,
				id = item,
				locked = item == "blast" and not valType or nil
			}
		end
	end

	s1.stones, s1.hoverStone, s1.pressedStone = {}
	s1.reserved = nil

	local okStone, Stone = pcall(require, "src.game.stone")

	if okStone then
		Stone.setPurchase(nil)
	end

	s1.offer = okStone and M.showsStones() and M.rollOffer() or {}
	s1.endless = s1.host.endless == true
	s1.stand, s1.carried = "open"

	if okStone and M.showsStones() then
		s1.stand, s1.carried = Stone.standState()

		for j, item2 in ipairs(M.STONE_GRADES) do
			if s1.carried and item2 == s1.carried.grade and s1.offer[j] ~= nil then
				s1.offer[j] = s1.carried
			end
		end
	end

	for k = 1, #s1.offer do
		s1.stones[k] = {
			hover = 0,
			press = 0,
			pop = 0,
			shake = 0
		}
	end

	s1.tipLines = nil
	s1.favs, s1.hoverFav, s1.pressedFav, s1.pick, s1.cands, s1.favTip = {}
	s1.names = {
		stone = 0,
		fav = 0
	}

	if M.showsFavs() then
		for i2 = 1, package.loaded["src.ui.upgrade"].getCoreFavoriteSlots() do
			s1.favs[i2] = {
				hover = 0,
				press = 0,
				pop = 0
			}
		end
	end
end

function M.close(a1)
	if not s1.active then
		return
	end

	s1.phase = "leave"
	s1.t = 0
	s1.onClosed = a1
	s1.pressed = nil
	s1.pressedStone = nil

	for i, entry in ipairs(s1.entries) do
		entry.pop = math.min(entry.pop or 0, 0.8)
	end

	for j, stone in ipairs(s1.stones or {}) do
		stone.pop = math.min(stone.pop or 0, 0.8)
	end

	for k, item in ipairs(s1.favs or {}) do
		item.pop = math.min(item.pop or 0, 0.8)
	end

	s1.pick, s1.pressedFav = nil
end

local s4 = 98
local s5 = 82
local s6 = 2

M.STONE_GRADES = {
	"C",
	"B",
	"A"
}

local s7 = {
	1,
	0.812,
	0.227,
	1
}
local weight = 52
local s8 = 75
local s9 = 6
local s10 = 22
local s11 = 26
local s12 = 27
local s13 = 0.15
local s14 = 0.6
local s15 = 0.3
local s16 = 3
local s17 = 0.4
local s18 = 0.4
local s19 = 0.28
local s20 = 2.5
local s21 = 58
local s22 = "src/sprites/icons/stoneicon/000lock.png"
local s23 = {
	blast = {
		24,
		37
	}
}

function M.showsStones()
	if rawget(_G, "GameEditionMode") == "demo" then
		return false
	end

	local loaded = package.loaded["src.ui.upgrade"]

	return type(loaded) == "table" and loaded.isOwned ~= nil and loaded.isOwned("stoneshop") == true
end

function M.stonesOpen()
	return M.showsStones()
end

function M.rollOffer()
	local loaded = package.loaded["src.ui.upgrade"]
	local valType = type(loaded) == "table" and loaded.getStoneStandSlots and loaded.getStoneStandSlots() or 3
	local valType2 = type(loaded) == "table" and loaded.getStandRoll and loaded.getStandRoll() or 0

	return require("src.game.stone").standOffer(math.max(1, math.min(4, valType)), valType2)
end

function M.offer()
	return s1.offer or {}
end

function M.reserved()
	return s1.reserved
end

local function fn7(pressedStone)
	return s1.offer and s1.offer[pressedStone] or nil
end

local function fn8(a1)
	return a1 and require("src.game.stone").standPrice(a1, s1.difficulty, s1.endless) or 0
end

function M.standState()
	return s1.stand or "open"
end

local function fn9(pressedStone)
	return s1.carried ~= nil and fn7(pressedStone) == s1.carried
end

local function fn10(pressedStone)
	return (s1.stand or "open") ~= "open" and not fn9(pressedStone)
end

local function fn11()
	return fn8(s1.reserved and fn7(s1.reserved) or nil)
end

local s24 = 30
local s25 = 8

local function fn12()
	local loaded = package.loaded["src.ui.upgrade"]

	return type(loaded) == "table" and loaded or nil
end

function M.showsFavs()
	if rawget(_G, "GameEditionMode") == "demo" then
		return false
	end

	local v1 = fn12()

	return v1 ~= nil and v1.getCoreFavoriteSlots ~= nil and v1.getCoreFavoriteSlots() > 0
end

function M.opens()
	local v1 = fn12()

	if not v1 or not v1.isBlastMachineUnlocked or v1.isBlastMachineUnlocked() then
		return true
	end

	if v1.isBlastMachineOffered and v1.isBlastMachineOffered() then
		return true
	end

	return M.showsStones() or M.showsFavs()
end

local function fn13(ui)
	ui = ui or s1.ui

	local difficultySelect = ui and ui.stageSelectOverlay and ui.stageSelectOverlay.difficultySelect or {}
	local scale = ui and ui.scale or 1
	local gapPx = math.floor((difficultySelect.gapPx or 18) * scale + 0.5)
	local offsetX = math.floor((difficultySelect.offsetX or 0) * scale + 0.5)
	local offsetY = math.floor((difficultySelect.offsetY or 0) * scale + 0.5)
	local v1 = math.floor(math.min(64 * scale, 76.8) + 0.5)
	local v2 = math.floor(math.min(220 * scale, 144) + 0.5)
	local v3 = math.floor(math.min(70 * scale, 50.400000000000006) + 0.5)
	local v4 = 640 - v1 * 2
	local v5 = 360 - v2 - v3
	local entries = #s1.entries
	local v6 = entries * s4 + (entries - 1) * gapPx
	local v7 = math.floor(v1 + (v4 - v6) * 0.5 + offsetX + 0.5)
	local v8 = math.floor(v2 + (v5 - s5) * 0.5 + offsetY + 0.5)
	local v9 = {
		cards = {}
	}

	for i = 1, entries do
		local id = s1.entries[i].id
		local v10 = fn6("card_" .. id, s3 .. "card_" .. id .. ".png")
		local v11 = s4 / s6
		local v12 = s5 / s6

		if v10 then
			v11, v12 = v10:getDimensions()
		end

		local weight2 = v11 * s6
		local v13 = v12 * s6

		v9.cards[i] = {
			x = v7 + (i - 1) * (s4 + gapPx) + math.floor((s4 - weight2) * 0.5 + 0.5),
			y = v8 + s5 - v13 + 2,
			w = weight2,
			h = v13
		}
	end

	local v14 = 360 - s10 - s8
	local v15 = #(s1.offer or {})
	local v16 = #(s1.favs or {})
	local weight3 = v16 > 0 and v16 * weight + (v16 - 1) * s9 or 0
	local weight4 = v15 > 0 and v15 * weight + (v15 - 1) * s9 or 0
	local v17 = v16 > 0 and v15 > 0 and s24 or 0
	local v18 = math.floor(320 - (weight3 + v17 + weight4) / 2 + offsetX + 0.5)
	local v19 = v18 + weight3 + v17

	v9.between = v17
	v9.favs = {}

	for j = 1, v16 do
		v9.favs[j] = {
			x = v18 + (j - 1) * (weight + s9),
			y = v14,
			w = weight,
			h = s8
		}
	end

	v9.favGroup = v16 > 0 and {
		x = v18,
		y = v14,
		w = weight3,
		h = s8
	} or nil
	v9.stones = {
		x = v19,
		y = v14,
		w = weight4,
		h = s8
	}
	v9.slots = {}

	for k = 1, v15 do
		v9.slots[k] = {
			x = v19 + (k - 1) * (weight + s9),
			y = v14,
			w = weight,
			h = s8
		}
	end

	return v9
end

local function pointInRect(rect, my, rect2)
	return rect and my >= rect.x and my < rect.x + rect.w and rect2 >= rect.y and rect2 < rect.y + rect.h
end

local function fn14(a1, my, rect)
	for i, rect2 in ipairs(a1.cards) do
		if pointInRect(rect2, my, rect) then
			return i
		end
	end

	return nil
end

local function fn15(a1)
	local stones = s1.stones and s1.stones[a1]

	return stones ~= nil and (stones.pop or 0) >= s13
end

local function fn16(a1, my, rect)
	if not M.showsStones() then
		return nil
	end

	for i, slot in ipairs(a1.slots or {}) do
		if fn15(i) and my >= slot.x and my < slot.x + slot.w and rect >= slot.y and rect < slot.y + slot.h then
			return i
		end
	end

	return nil
end

local function fn17()
	local v1 = fn12()

	return v1 and v1.getCoreFavorites and v1.getCoreFavorites() or {}
end

local function fn18(hoverFav)
	local v1 = fn17()[hoverFav]

	return v1 and require("src.game.cores").getById(v1) or nil
end

local function fn19(hoverFav)
	local v1 = fn12()

	return not v1 or not v1.isCoreFavoriteOn or v1.isCoreFavoriteOn(hoverFav)
end

local function fn20(a1)
	for i, item in ipairs(fn17()) do
		if item and item == a1 then
			return i
		end
	end

	return nil
end

local function fn21()
	if not s1.cands then
		s1.cands = require("src.game.cores").favoriteCandidates()
	end

	return s1.cands
end

local function fn22(a1)
	local favs = s1.favs and s1.favs[a1]

	return favs ~= nil and (favs.pop or 0) >= s13
end

local function fn23(a1, my, rect)
	for i, rect2 in ipairs(a1.favs or {}) do
		if fn22(i) and pointInRect(rect2, my, rect) then
			return i
		end
	end

	return nil
end

local function fn24()
	return s1.host and s1.host.originite and s1.host.originite() or 0
end

local s26 = {
	gap = 4,
	air = 8,
	per = 12,
	wSrc = 296,
	cell = 40
}
local s27 = 20

local function fn25()
	return require("src.ui.collection")
end

local function fn26(originiteFont, text)
	local v1, v2, v3 = abyss_doors.blockInk(originiteFont, 1, {
		text
	}, originiteFont:getHeight())

	return v2, v3
end

local function fn27()
	local grid = {}
	local v1

	for i, item in ipairs(fn21()) do
		if not v1 or #v1 >= s26.per then
			v1 = {}
			grid[#grid + 1] = v1
		end

		v1[#v1 + 1] = item
	end

	if #grid == 0 then
		grid[1] = {}
	end

	return grid
end

local function fn28(ui)
	return ui and (ui.fontTitle or ui.font) or love.graphics.getFont()
end

local function fn29(ui)
	return ui and ui.tooltip and ui.tooltip.font or ui and ui.font or love.graphics.getFont()
end

local function fn30(ui)
	local pick = s1.pick

	if not pick then
		return nil
	end

	local v1 = s26
	local v2 = fn27()

	pick.page = math.max(1, math.min(#v2, pick.page or 1))

	local v3 = {
		cells = {},
		page = pick.page,
		pages = #v2
	}
	local text = require("src.data.language").getText("corefav_title", _G.currentGameLang or "ko")
	local v4, v5 = fn26(fn28(ui), text)
	local air = v1.air
	local v6 = 17 + (air + v5 + air + v1.cell + air + (#v2 > 1 and s27 + air or 0)) / 2
	local weight2 = v1.wSrc * 2
	local v7 = v6 * 2
	local v8 = math.floor(320 - weight2 / 2 + 0.5)
	local v9 = math.floor(180 - v7 / 2 + 0.5)
	local v10, v11, weight3 = abyss_doors.inner(v8, v9, v1.wSrc, v6)

	v3.panel = {
		x = v8,
		y = v9,
		w = weight2,
		h = v7,
		hSrc = v6
	}
	v3.title = {
		x = v10,
		y = v11 + air,
		w = weight3,
		h = v5
	}

	local v12 = v1.cell + v1.gap
	local v13 = math.floor(320 - (v1.per * v12 - v1.gap) / 2 + 0.5)
	local v14 = v11 + air + v5 + air

	for i, item in ipairs(v2[pick.page]) do
		v3.cells[i] = {
			x = v13 + (i - 1) * v12,
			y = v14,
			w = v1.cell,
			h = v1.cell,
			def = item
		}
	end

	if #v2 > 1 then
		v3.paperPager = {
			x = v10,
			y = v14 + v1.cell + air,
			w = weight3,
			h = s27 + 4
		}
		v3.prev, v3.next = fn25().pagerBoxes(v3.paperPager, pick.page, #v2, ui)
	end

	return v3
end

local function fn31(a1, my, rect)
	for i, rect2 in ipairs(a1 and a1.cells or {}) do
		if pointInRect(rect2, my, rect) then
			return i
		end
	end

	return nil
end

function M.pickerOpen()
	return s1.pick ~= nil
end

function M.layout()
	return fn13(s1.ui)
end

function M.pickLayout()
	return fn30(s1.ui)
end

function M.closePicker()
	if not s1.pick then
		return false
	end

	s1.pick = nil

	if s1.host and s1.host.click then
		s1.host.click()
	end

	return true
end

local function fn32(pressedFav)
	s1.pick = {
		page = 1,
		t = 0,
		slot = pressedFav
	}

	local v1 = fn17()[pressedFav]

	if v1 then
		for i, item in ipairs(fn27()) do
			for j, item2 in ipairs(item) do
				if item2.key == v1 then
					s1.pick.page = i
				end
			end
		end
	end
end

local function fn33()
	local gSaveCurrentProgressNow = rawget(_G, "saveCurrentProgressNow")

	if gSaveCurrentProgressNow then
		pcall(gSaveCurrentProgressNow, {
			captureRun = false
		})
	end
end

local function fn34(slot, a1)
	local v1 = fn12()

	if not v1 or not v1.setCoreFavorite or not v1.setCoreFavorite(slot, a1) then
		return false
	end

	fn33()

	return true
end

local function fn35(pressedFav)
	local v1 = fn12()

	if not v1 or not v1.setCoreFavoriteOn or not fn18(pressedFav) then
		return false
	end

	v1.setCoreFavoriteOn(pressedFav, not fn19(pressedFav))
	fn33()

	return true
end

function M.keypressed(a1)
	if not s1.active then
		return false
	end

	if a1 == "escape" and s1.pick then
		return M.closePicker()
	end

	return false
end

function M.update(a1, a2, a3, ui)
	if not s1.active then
		return nil
	end

	s1.t = (s1.t or 0) + a1
	s1.ui = ui or s1.ui

	local v1 = s1.phase == "leave"
	local v2 = v1

	for i, entry in ipairs(s1.entries) do
		if v1 then
			entry.pop = math.max(0, (entry.pop or 0) - a1 * 3.5)

			if entry.pop > 0 then
				v2 = false
			end
		elseif s1.t >= (i - 1) * 0.22 then
			entry.pop = math.min(1.5, (entry.pop or 0) + a1 * 1.6)
		end

		if entry.deny then
			entry.deny = entry.deny + a1

			if entry.deny >= s19 then
				entry.deny = nil
			end
		end
	end

	local v3 = #(s1.favs or {})

	for j, item in ipairs(s1.favs or {}) do
		if v1 then
			item.pop = math.max(0, (item.pop or 0) - a1 * 3.5)

			if item.pop > 0 then
				v2 = false
			end
		elseif s1.t >= 0.34 + (j - 1) * 0.1 then
			item.pop = math.min(1.5, (item.pop or 0) + a1 * 1.6)
		end
	end

	s1.names = s1.names or {
		stone = 0,
		fav = 0
	}

	for k, v in pairs({
		fav = s1.favs,
		stone = s1.stones
	}) do
		local v4 = v ~= nil and v[1] ~= nil

		for i2, item2 in ipairs(v or {}) do
			if (item2.pop or 0) < s14 then
				v4 = false
			end
		end

		if v1 then
			s1.names[k] = math.max(0, (s1.names[k] or 0) - a1 / 0.15)
		elseif v4 then
			s1.names[k] = math.min(1, (s1.names[k] or 0) + a1 / s15)
		end
	end

	for i3, stone in ipairs(s1.stones or {}) do
		if v1 then
			stone.pop = math.max(0, (stone.pop or 0) - a1 * 3.5)

			if stone.pop > 0 then
				v2 = false
			end
		elseif s1.t >= 0.34 + (v3 + i3 - 1) * 0.1 then
			stone.pop = math.min(1.5, (stone.pop or 0) + a1 * 1.6)
		end

		if stone.deny then
			stone.deny = stone.deny + a1

			if stone.deny >= s17 then
				stone.deny = nil
			end
		end
	end

	if s1.phase == "enter" and s1.t > 0.9 then
		s1.phase = "idle"
	end

	if v1 then
		if s1.onClosed and (s1.t >= 0.2 or v2) then
			local onClosed = s1.onClosed

			s1.onClosed = nil

			onClosed()
		end

		if v2 and s1.t >= 0.25 then
			s1.active = false
			s1.phase = "closed"

			return nil
		end
	end

	local v5 = fn13(ui)

	if s1.pick then
		local pick = s1.pick

		pick.t = (pick.t or 0) + a1

		local v6 = fn30(ui)
		local v7 = fn31(v6, a2 or -9999, a3 or -9999)
		local v8

		for i4, rect in ipairs({
			v6 and v6.prev,
			v6 and v6.next
		}) do
			if rect and pointInRect(rect, a2 or -9999, a3 or -9999) then
				v8 = rect.dir
			end
		end

		if (v7 and v7 ~= pick.hover or v8 and v8 ~= pick.hoverArrow) and s1.host and s1.host.hover then
			s1.host.hover()
		end

		pick.hover, pick.hoverArrow = v7, v8
		a2, a3 = -9999, -9999
	end

	local v9

	if s1.phase == "idle" or s1.phase == "enter" then
		v9 = fn14(v5, a2 or -9999, a3 or -9999)
	end

	if v9 and v9 ~= s1.hoverCard and s1.host and s1.host.hover then
		s1.host.hover()
	end

	s1.hoverCard = v9

	for i5, entry2 in ipairs(s1.entries) do
		entry2.hover = fn3(entry2.hover, s1.hoverCard == i5 and 1 or 0, a1 * 14)

		local v10 = s1.pressed == i5 or s1.phase == "picked" and s1.picked == i5 and s1.pickT < 0.16

		entry2.press = fn3(entry2.press, v10 and 1 or 0, a1 * 25)
	end

	local v11

	if not v9 and (s1.phase == "idle" or s1.phase == "enter") then
		v11 = fn23(v5, a2 or -9999, a3 or -9999)
	end

	if v11 and v11 ~= s1.hoverFav and s1.host and s1.host.hover then
		s1.host.hover()
	end

	s1.hoverFav = v11

	for i6, item3 in ipairs(s1.favs or {}) do
		item3.hover = fn3(item3.hover or 0, s1.hoverFav == i6 and 1 or 0, 1 - math.pow(0.75, a1 * 60))
	end

	local v12

	if not v9 and not v11 and (s1.phase == "idle" or s1.phase == "enter") then
		v12 = fn16(v5, a2 or -9999, a3 or -9999)
	end

	if v12 and v12 ~= s1.hoverStone and s1.host and s1.host.hover then
		s1.host.hover()
	end

	s1.hoverStone = v12

	for i7, stone2 in ipairs(s1.stones or {}) do
		stone2.hover = fn3(stone2.hover or 0, s1.hoverStone == i7 and 1 or 0, 1 - math.pow(0.75, a1 * 60))
		stone2.press = fn3(stone2.press or 0, s1.pressedStone == i7 and 1 or 0, a1 * 25)
	end

	if s1.reserved and fn24() < fn11() then
		s1.reserved = nil
	end

	if s1.phase == "picked" then
		s1.pickT = s1.pickT + a1

		if s1.pickT >= M.PICK_HOLD and not s1.result then
			local picked = s1.entries[s1.picked]
			local reserved = s1.reserved and fn7(s1.reserved) or nil
			local okStone, Stone = pcall(require, "src.game.stone")

			if okStone then
				Stone.setPurchase(reserved and reserved.key or nil, s1.difficulty, s1.endless)
			end

			local list = {}

			for hoverFav = 1, #(s1.favs or {}) do
				if fn18(hoverFav) and fn19(hoverFav) then
					list[#list + 1] = fn17()[hoverFav]
				end
			end

			require("src.game.cores").setPickups(list)

			s1.result = {
				type = "play",
				stage = s1.stage,
				difficulty = s1.difficulty,
				machine = picked and picked.id,
				stone = reserved and reserved.key or nil
			}

			return s1.result
		end
	end

	return nil
end

function M.mousepressed(my, rect, a1)
	if not s1.active then
		return false
	end

	if s1.pick then
		if a1 == 2 then
			M.closePicker()

			return true
		end

		if a1 ~= 1 then
			return true
		end

		local v1 = fn30(s1.ui)

		s1.pick.pressed = fn31(v1, my, rect) or v1.prev and pointInRect(v1.prev, my, rect) and "prev" or v1.next and pointInRect(v1.next, my, rect) and "next" or pointInRect(v1.panel, my, rect) and "panel" or "outside"

		return true
	end

	if a1 == 2 and (s1.phase == "idle" or s1.phase == "enter") then
		local pressedFav = fn23(fn13(), my, rect)

		if pressedFav then
			fn32(pressedFav)

			if s1.host and s1.host.click then
				s1.host.click()
			end

			return true
		end
	end

	if a1 ~= 1 then
		return s1.active
	end

	if s1.phase ~= "idle" and s1.phase ~= "enter" then
		return true
	end

	local v2 = fn13()
	local v3 = fn23(v2, my, rect)

	if v3 then
		s1.pressedFav = v3

		return true
	end

	local v4 = fn14(v2, my, rect)

	if v4 then
		s1.pressed = v4

		return true
	end

	local v5 = fn16(v2, my, rect)

	if v5 then
		s1.pressedStone = v5

		return true
	end

	return false
end

function M.mousereleased(my, rect, a1)
	if not s1.active or a1 ~= 1 then
		return false
	end

	if s1.pick then
		local pick = s1.pick
		local pressed = pick.pressed

		pick.pressed = nil

		local v1 = fn30(s1.ui)
		local v2 = fn31(v1, my, rect)

		if type(pressed) == "number" and v2 == pressed then
			local def = v1.cells[v2].def
			local slot = pick.slot

			fn34(slot, fn17()[slot] ~= def.key and def.key or nil)

			s1.pick = nil

			if s1.favs[slot] then
				s1.favs[slot].pop = 0.75
			end

			if s1.host and s1.host.click then
				s1.host.click()
			end
		elseif pressed == "prev" or pressed == "next" then
			local rect2 = pressed == "prev" and v1.prev or v1.next

			if rect2 and pointInRect(rect2, my, rect) then
				local dir = math.max(1, math.min(v1.pages, pick.page + rect2.dir))

				if dir ~= pick.page then
					pick.page, pick.hover = dir

					if s1.host and s1.host.click then
						s1.host.click()
					end
				end
			end
		elseif pressed == "outside" and not pointInRect(v1.panel, my, rect) then
			M.closePicker()
		end

		return true
	end

	local pressedFav = s1.pressedFav

	s1.pressedFav = nil

	if pressedFav then
		if (s1.phase == "idle" or s1.phase == "enter") and fn23(fn13(), my, rect) == pressedFav then
			if not fn35(pressedFav) then
				fn32(pressedFav)
			end

			if s1.host and s1.host.click then
				s1.host.click()
			end
		end

		return true
	end

	local pressedStone = s1.pressedStone

	s1.pressedStone = nil

	if pressedStone then
		if (s1.phase == "idle" or s1.phase == "enter") and fn16(fn13(), my, rect) == pressedStone then
			local v3 = fn7(pressedStone)
			local v4 = s1.host and s1.host.originite and s1.host.originite() or 0

			if fn9(pressedStone) then
				-- block empty
			elseif fn10(pressedStone) then
				s1.stones[pressedStone].deny = 0

				if s1.host and s1.host.locked then
					s1.host.locked()
				end
			elseif s1.reserved == pressedStone then
				s1.reserved = nil

				if s1.host and s1.host.click then
					s1.host.click()
				end
			elseif v3 and v4 >= fn8(v3) then
				s1.reserved = pressedStone

				if s1.host and s1.host.click then
					s1.host.click()
				end
			else
				s1.stones[pressedStone].deny = 0

				if s1.host and s1.host.locked then
					s1.host.locked()
				end
			end
		end

		return true
	end

	local pressed2 = s1.pressed

	s1.pressed = nil

	if not pressed2 or s1.phase ~= "idle" and s1.phase ~= "enter" then
		return pressed2 ~= nil
	end

	local v5 = fn14(fn13(), my, rect)

	if v5 ~= pressed2 then
		return true
	end

	if s1.entries[v5] and s1.entries[v5].locked then
		s1.entries[v5].deny = 0

		if s1.host and s1.host.locked then
			s1.host.locked()
		end

		return true
	end

	s1.phase = "picked"
	s1.picked = v5
	s1.pickT = 0

	if s1.host and s1.host.click then
		s1.host.click()
	end

	return true
end

function M.padTargets(rng)
	if not s1.active or s1.phase == "leave" or s1.phase == "picked" then
		return
	end

	if s1.pick then
		local v1 = fn30(s1.ui)

		for i, cell in ipairs(v1.cells) do
			rng({
				id = "favcell" .. i,
				order = i,
				x = cell.x,
				y = cell.y,
				w = cell.w,
				h = cell.h,
				fx = cell.x + cell.w * 0.5,
				fy = cell.y + cell.h * 0.5
			})
		end

		for j, item in ipairs({
			v1.prev,
			v1.next
		}) do
			if item then
				rng({
					id = "favpage" .. j,
					order = #v1.cells + j,
					x = item.x,
					y = item.y,
					w = item.w,
					h = item.h,
					fx = item.x + item.w * 0.5,
					fy = item.y + item.h * 0.5
				})
			end
		end

		return
	end

	local v2 = fn13()

	for k, item2 in ipairs(v2.favs or {}) do
		if fn22(k) then
			rng({
				id = "fav" .. k,
				order = #v2.cards + k,
				x = item2.x,
				y = item2.y,
				w = item2.w,
				h = item2.h,
				fx = item2.x + s11,
				fy = item2.y + s12
			})
		end
	end

	for i2, card in ipairs(v2.cards) do
		rng({
			id = "machine" .. i2,
			order = i2,
			x = card.x,
			y = card.y,
			w = card.w,
			h = card.h,
			fx = card.x + card.w * 0.5,
			fy = card.y + card.h * 0.5
		})
	end

	if M.showsStones() then
		for i3, slot in ipairs(v2.slots) do
			if fn15(i3) then
				rng({
					id = "stone" .. i3,
					order = #v2.cards + #(v2.favs or {}) + i3,
					x = slot.x,
					y = slot.y,
					w = slot.w,
					h = slot.h,
					fx = slot.x + s11,
					fy = slot.y + s12
				})
			end
		end
	end
end

local function fn36(a1)
	s2.drawnCentre = s2.drawnCentre or {}

	local drawnCentre = s2.drawnCentre[a1]

	if drawnCentre ~= nil then
		return drawnCentre or nil
	end

	local v1 = false

	if love.image and love.image.newImageData then
		local ok, res = pcall(love.image.newImageData, a1)

		if ok and res then
			local width = res:getWidth()
			local height = res:getHeight()
			local v2 = -1
			local v3 = -1

			for i = 0, res:getHeight() - 1 do
				for j = 0, res:getWidth() - 1 do
					local pxR, pxG, pxB, pxA = res:getPixel(j, i)

					if pxA > 0 then
						if j < width then
							width = j
						end

						if v2 < j then
							v2 = j
						end

						if i < height then
							height = i
						end

						if v3 < i then
							v3 = i
						end
					end
				end
			end

			if width <= v2 then
				v1 = {
					x = (width + v2 + 1) / 2,
					y = (height + v3 + 1) / 2,
					top = height,
					bottom = v3
				}
			end
		end
	end

	s2.drawnCentre[a1] = v1

	return v1 or nil
end

local function fn37(stones)
	local deny = stones and stones.deny

	if not deny then
		return 0
	end

	return math.floor(math.sin(deny * 13 * math.pi * 2) * 2 * (1 - deny / s17) + 0.5)
end

local function fn38(ui)
	local hover = ui and ui.itemShop and ui.itemShop.slots and ui.itemShop.slots.hover or {}
	local outlineRadiusPx = hover.outlineRadiusPx or 2

	if hover.useUnitPixelThickness then
		local battle = ui and ui.battle

		if battle and battle.allySize32 and battle.allySize32 > 0 then
			outlineRadiusPx = math.max(1, math.floor(battle.allySize32 / 32 + 0.5))
		elseif battle and battle.unitScale then
			outlineRadiusPx = math.max(1, math.floor(battle.unitScale + 0.5))
		end
	end

	return hover.liftPx or 4, outlineRadiusPx, hover.outlineColor or {
		0.9294117647058824,
		0.9019607843137255,
		0.9529411764705882,
		1
	}, hover.outlineThreshold or 0.5
end

local function fn39(ui, a1, a2, a3, a4)
	local itemLayout = ui and ui.itemShop and ui.itemShop.itemLayout or {}
	local Upgrade = require("src.ui.upgrade")
	local priceFont = itemLayout.priceFont or Upgrade.getTooltipFont and Upgrade.getTooltipFont() or love.graphics.getFont()
	local v1 = tostring(a3)

	love.graphics.setFont(priceFont)
	love.graphics.setColor(a4[1], a4[2], a4[3], a4[4] or 1)

	local v2 = a1 + math.floor((weight - priceFont:getWidth(v1)) * 0.5 + (itemLayout.priceOffsetX or 10) + 0.5)

	love.graphics.print(v1, v2, a2 + math.floor((itemLayout.priceOffsetY or 54) + 0.5))
end

local function fn40(ui, a1, a2, a3, a4)
	local itemLayout = ui and ui.itemShop and ui.itemShop.itemLayout or {}
	local Upgrade = require("src.ui.upgrade")
	local priceFont = itemLayout.priceFont or Upgrade.getTooltipFont and Upgrade.getTooltipFont() or love.graphics.getFont()
	local TextFit = require("src.ui.widgets").text_fit
	local v1 = TextFit.fit(a3, 32, priceFont, {
		lang = _G.currentGameLang or "ko"
	})

	love.graphics.setColor(a4[1], a4[2], a4[3], a4[4] or 1)
	TextFit.draw(v1, a1 + 10, a2 + math.floor((itemLayout.priceOffsetY or 54) + 0.5), 32, math.ceil(priceFont:getHeight()), {
		align = "center"
	})
end

local function fn41(ui)
	return (ui and ui.itemShop and ui.itemShop.itemLayout or {}).priceColor or {
		0.615686274509804,
		0.792156862745098,
		0.9411764705882353,
		1
	}
end

local function fn42(ui)
	local color = ui and ui.heartNumber and ui.heartNumber.color

	return {
		color and color[1] or 1,
		color and color[2] or 0.5215686275,
		color and color[3] or 0.5215686275,
		1
	}
end

local function fn43(ui, pressedStone, a1, a2, a3, a4, a5)
	local v1 = fn7(pressedStone)
	local v2 = fn6("stoneslot", s3 .. "stoneslot.png")

	if not v2 then
		return
	end

	local v3 = fn10(pressedStone)
	local v4 = v3 and 0.6 or 1

	love.graphics.setColor(v4, v4, v4, 1)
	love.graphics.draw(v2, a1, a2)

	if (a3 > 0.01 or a5) and not v3 then
		local okRender, Render = pcall(require, "src.ui.render")
		local v5 = okRender and Render.getImageOutlineShader and Render.getImageOutlineShader()

		if v5 then
			local v6, v7, v8, v9 = fn38(ui)

			if a5 then
				v8 = s7
			end

			love.graphics.setShader(v5)
			v5:send("texelStep", {
				1 / v2:getWidth(),
				1 / v2:getHeight()
			})
			v5:send("outlineColor", v8)
			v5:send("threshold", v9)
			v5:send("radiusPx", v7)
			love.graphics.draw(v2, a1, a2)
			love.graphics.setShader()
		end
	end

	if not v1 then
		return
	end

	local v10 = fn6(v1.icon, v1.icon)

	if v10 then
		local imgW, imgH = v10:getDimensions()
		local v11 = fn36(v1.icon) or {
			x = imgW / 2,
			y = imgH / 2
		}
		local v12 = v3 and 0.55 or 1

		love.graphics.setColor(v12, v12, v12, 1)
		love.graphics.draw(v10, a1 + math.floor(s11 - v11.x * 2 + 0.5), a2 + math.floor(s12 - v11.y * 2 + 0.5), 0, 2, 2)
	end

	local v13 = fn9(pressedStone) and 0 or fn8(v1)
	local v14 = fn41(ui)

	if a5 then
		v14 = s7
	elseif v3 then
		v14 = {
			v14[1] * 0.6,
			v14[2] * 0.6,
			v14[3] * 0.6,
			1
		}
	elseif v13 > (a4 or 0) then
		v14 = fn42(ui)
	end

	fn39(ui, a1, a2, v13, v14)
end

local function fn44(a1, a2)
	local v1 = fn6("originite", "src/sprites/icons/menu/originite.png")
	local Upgrade = require("src.ui.upgrade")
	local v2 = Upgrade.getOriginiteFont and Upgrade.getOriginiteFont()

	if not v1 or not v2 or a2 <= 0.01 then
		return
	end

	local imgW, imgH = v1:getDimensions()
	local v3 = tostring(math.floor(a1 or 0))
	local width = v2:getWidth(v3) * 1.1
	local height = v2:getHeight() * 1.1
	local v4 = 620 - (imgW * 1.5 + 10 + width)

	love.graphics.setColor(1, 1, 1, a2)
	love.graphics.draw(v1, math.floor(v4), 20, 0, 1.5, 1.5)
	love.graphics.setFont(v2)
	love.graphics.print(v3, math.floor(v4 + imgW * 1.5 + 10), math.floor(20 + (imgH * 1.5 - height) / 2), 0, 1.1, 1.1)
end

local function fn45(a1)
	local v1 = a1 * 100

	if math.abs(v1 - math.floor(v1 + 0.5)) < 1e-06 then
		return string.format("%d%%", math.floor(v1 + 0.5))
	end

	return string.format("%.1f%%", v1)
end

local function fn46(hoverStone, a1)
	local v1 = fn7(hoverStone)

	if not v1 then
		return nil
	end

	local currentGameLang = _G.currentGameLang or "ko"
	local v2 = s1.reserved == hoverStone and "taken" or (a1 or 0) < fn8(v1) and "short" or "take"

	if fn9(hoverStone) then
		v2 = "held"
	elseif s1.stand == "carry" then
		v2 = "carryWait"
	elseif s1.stand == "sold" then
		v2 = "sold"
	end

	local v3 = hoverStone .. ":" .. v1.key .. ":" .. currentGameLang .. ":" .. v2

	if s1.tipLines and s1.tipLines.key == v3 then
		return s1.tipLines
	end

	local Language = require("src.data.language")
	local constantsUnitGrades = require("src.data.constants").unitGrades or {}
	local v4 = {
		key = v3,
		{
			text = Language.getStoneName(v1.key, v1.name, currentGameLang),
			color = {
				1,
				1,
				1
			}
		}
	}
	local stoneDesc = Language.getStoneDesc(v1.key, v1.desc, currentGameLang)

	if stoneDesc and stoneDesc ~= "" then
		for i in tostring(stoneDesc):gmatch("[^\n]+") do
			v4[#v4 + 1] = {
				rich = true,
				text = i,
				color = {
					1,
					0.86,
					0.45
				}
			}
		end
	end

	local v5 = true
	local Stone = require("src.game.stone")
	local v6 = Stone.effectiveProbs(v1.probs) or {}
	local v7 = Stone.isPrismLocked(v1.probs)

	for j, item in ipairs(constantsUnitGrades.order or {}) do
		local v8 = {
			item
		}

		if item == "advanced" and (tonumber(v1.special) or 0) > 0 then
			v8[2] = "special"
		end

		for k, item2 in ipairs(v8) do
			local v9 = item2 == "special" and (tonumber(v1.special) or 0) or tonumber(v6[item2]) or 0
			local v10 = item2 == "prism" and v7

			if v9 > 0 or v10 then
				local v11 = (constantsUnitGrades.colors or {})[item2] or {
					1,
					1,
					1,
					1
				}
				local gradeLabel = Language.getGradeLabel(item2, (constantsUnitGrades.labels or {})[item2] or item2, currentGameLang)
				local v12 = v10 and Language.getText("stone_prism_locked_hint", currentGameLang) or fn45(v9)

				v4[#v4 + 1] = {
					text = gradeLabel .. " " .. v12,
					grade = item2,
					label = gradeLabel,
					pct = v12,
					color = {
						v11[1],
						v11[2],
						v11[3]
					},
					gapBefore = v5,
					locked = v10 or nil
				}
				v5 = false
			end
		end
	end

	local v13 = ({
		held = "stone_stand_carried",
		take = "stone_stand_take",
		short = "stone_stand_short",
		taken = "stone_stand_taken",
		sold = "stone_stand_sold",
		carryWait = "stone_stand_carry_wait"
	})[v2]
	local color = ({
		take = {
			0.75,
			0.75,
			0.75
		},
		taken = s7,
		short = {
			1,
			0.52,
			0.52
		},
		sold = {
			0.75,
			0.75,
			0.75
		},
		held = s7,
		carryWait = {
			0.75,
			0.75,
			0.75
		}
	})[v2]

	v4[#v4 + 1] = {
		gapBefore = true,
		text = Language.getText(v13, currentGameLang),
		color = color
	}
	s1.tipLines = v4

	return v4
end

local function fn47(ui, a1, hoverStone, a2, a3, a4)
	local font = ui and ui.tooltip and ui.tooltip.font or ui and ui.font or love.graphics.getFont()
	local v1 = fn46(hoverStone, a4)

	if not v1 then
		return
	end

	local v2 = rawget(_G, "__slotRichTextWidthWithStatIcons")
	local v3 = rawget(_G, "__slotDrawRichTextWithStatIcons")
	local v4 = (ui and ui.tooltip and ui.tooltip.padPx or 4) + 2
	local tooltipRowGapPx = ui and ui.slotBookIcon and ui.slotBookIcon.tooltipRowGapPx or 4
	local height = font:getHeight()
	local v5 = (require("src.data.assets").ui or {}).slotLock
	local v6 = v5 and v5:getWidth() or 0
	local v7 = v5 and v5:getHeight() or 0
	local v8 = 0
	local v9 = v4 * 2

	for i, item in ipairs(v1) do
		local v10 = item.rich and v2 and v2(item.text, {
			font = font
		}) or font:getWidth(item.text)

		if item.locked and v5 then
			v10 = v10 + v6 + 3
		end

		v8 = math.max(v8, v10)
		v9 = v9 + height + (i > 1 and tooltipRowGapPx or 0) + (item.gapBefore and tooltipRowGapPx or 0)
	end

	local v11 = v8 + v4 * 2
	local v12 = math.floor(a1.x + a1.w / 2 - v11 / 2 + 0.5)
	local v13 = math.max(2, math.min(638 - v11, v12))
	local v14 = a1.y - 4 - (a1.lift or 0) - v9
	local stoneTooltipPlaceY = require("src.ui.effects").stone_tooltip.placeY(v14, v9, 360, a3 or 0)
	local tooltip = ui and ui.tooltip

	if tooltip and tooltip.drawPixelRoundedRect then
		tooltip:drawPixelRoundedRect(v13, stoneTooltipPlaceY, v11, v9, {
			0,
			0,
			0,
			0.95 * a2
		}, nil)
	else
		love.graphics.setColor(0, 0, 0, 0.95 * a2)
		love.graphics.rectangle("fill", v13, stoneTooltipPlaceY, v11, v9)
	end

	love.graphics.setFont(font)

	local v15 = stoneTooltipPlaceY + v4

	for j, item2 in ipairs(v1) do
		if j > 1 then
			v15 = v15 + tooltipRowGapPx
		end

		if item2.gapBefore then
			v15 = v15 + tooltipRowGapPx
		end

		love.graphics.setColor(item2.color[1], item2.color[2], item2.color[3], a2)

		if item2.rich and v3 then
			v3(item2.text, v13 + v4, v15 - 1, {
				font = font,
				bodyColor = {
					item2.color[1],
					item2.color[2],
					item2.color[3],
					a2
				},
				numberColor = {
					0.6,
					1,
					0.6,
					a2
				}
			})
		elseif item2.locked then
			if not require("src.ui.effects").rarity_text.draw(item2.label, v13 + v4, v15 - 1, item2.grade, a2) then
				love.graphics.print(item2.label, v13 + v4, v15 - 1)
			end

			local v16 = v13 + v4 + font:getWidth(item2.label .. " ")

			if v5 then
				love.graphics.setColor(1, 1, 1, a2)
				love.graphics.draw(v5, v16, v15 - 1 + math.floor((height - v7) * 0.5 + 0.5))

				v16 = v16 + v6 + 3
			end

			love.graphics.setColor(0.75, 0.75, 0.75, a2)
			love.graphics.print(item2.pct, v16, v15 - 1)
		elseif item2.grade and require("src.ui.effects").rarity_text.draw(item2.label, v13 + v4, v15 - 1, item2.grade, a2) then
			love.graphics.setColor(item2.color[1], item2.color[2], item2.color[3], a2)
			love.graphics.print(" " .. item2.pct, v13 + v4 + font:getWidth(item2.label), v15 - 1)
		else
			love.graphics.print(item2.text, v13 + v4, v15 - 1)
		end

		v15 = v15 + height
	end
end

local function fn48(a1, a2, a3)
	local v1 = fn6("slottitle", "src/sprites/mainmenu/slottitle.png")

	if not v1 then
		return
	end

	love.graphics.setColor(1, 1, 1, a3)
	love.graphics.draw(v1, math.floor(a1 - v1:getWidth() / 2 + 0.5), math.floor(a2 + 0.5))
end

local function fn49(pop)
	if pop <= 0 then
		return 0
	end

	return 1 - math.exp(-6.5 * pop) * math.cos(2.5 * math.pi * pop)
end

local function fn50()
	local okRender, Render = pcall(require, "src.ui.render")

	return okRender and Render.getImageOutlineShader and Render.getImageOutlineShader() or nil
end

local function fn51(a1, a2, a3, a4, a5)
	local Cores = require("src.game.cores")
	local v1 = a1 and Cores.getIcon(a1)

	if not v1 then
		return
	end

	local imgW, imgH = v1:getDimensions()
	local v2 = fn36(a1.icon) or {
		x = imgW / 2,
		y = imgH / 2
	}
	local v3 = math.floor(a2 - v2.x + 0.5)
	local v4 = math.floor(a3 - v2.y + 0.5)
	local v5, v6 = Cores.getRarity(a1)

	a4, a5 = a4 or 1, a5 or 1

	require("src.ui.widgets").core_rim.draw(a1, v3, v4, 1, 1, 0, 0, {
		v6[1] * a5,
		v6[2] * a5,
		v6[3] * a5,
		a4
	}, 1)
	love.graphics.setColor(a5, a5, a5, a4)
	love.graphics.draw(v1, v3, v4)

	return v3, v4, imgW, imgH
end

local function fn52(a1, a2, a3, a4)
	local v1 = fn6("pickupmark", s3 .. "pickupmark.png")

	if not v1 then
		return
	end

	love.graphics.setColor(1, 1, 1, a4 or 1)
	love.graphics.draw(v1, a1 + a3 + 2 - v1:getWidth(), a2 - 2)
end

local function fn53(coreDesc, a1, a2)
	local v1 = rawget(_G, "__slotRichTextWidthWithStatIcons")

	local function fn63(a3)
		return v1 and v1(a3, {
			font = a2
		}) or a2:getWidth(a3)
	end

	local ok, res = pcall(function()
		return require("src.ui.widgets").text_wrap.wrap
	end)

	if ok and res then
		local ok2, res2 = pcall(res, coreDesc, a1, fn63, true)

		if ok2 and type(res2) == "table" then
			return res2
		end
	end

	return {
		coreDesc
	}
end

local s28 = 200

local function fn54()
	local gController = rawget(_G, "Controller")

	return gController ~= nil and gController.isPad ~= nil and gController.isPad() and gController.glyphRowSize ~= nil
end

local function fn55(ui, a1, a2)
	local currentGameLang = _G.currentGameLang or "ko"
	local v1 = fn54()
	local v2 = a1.key .. ":" .. currentGameLang .. ":" .. tostring(a2) .. ":" .. tostring(v1)

	s1.favTip = s1.favTip or {}

	if s1.favTip.key == v2 then
		return s1.favTip.lines
	end

	local Language = require("src.data.language")
	local Cores = require("src.game.cores")
	local v3 = fn29(ui)
	local v4, v5 = Cores.getRarity(a1)
	local lines = {
		{
			text = Language.getCoreName(a1.key, a1.nameKo or a1.name, currentGameLang) or a1.key,
			color = {
				v5[1],
				v5[2],
				v5[3]
			}
		}
	}
	local coreDesc = Language.getCoreDesc(a1.key, a1.desc, currentGameLang) or ""

	for i, item in ipairs(fn53(coreDesc, s28, v3)) do
		lines[#lines + 1] = {
			rich = true,
			text = item,
			color = {
				1,
				1,
				1
			}
		}
	end

	local machinesCoreMachine = require("src.game.machines").coreMachine(a1)

	if machinesCoreMachine then
		lines[#lines + 1] = {
			gapBefore = true,
			text = Language.getText("collection_core_" .. machinesCoreMachine .. "_only", currentGameLang),
			color = {
				0.75,
				0.75,
				0.75
			}
		}
	end

	if a2 ~= "on" and a2 ~= "off" then
		local v6 = ({
			move = "corefav_move",
			here = "corefav_here",
			pick = "corefav_pick"
		})[a2]

		lines[#lines + 1] = {
			gapBefore = true,
			text = Language.getText(v6, currentGameLang),
			color = a2 == "here" and s7 or {
				0.75,
				0.75,
				0.75
			}
		}
	else
		local v7 = a2 == "on"

		lines[#lines + 1] = {
			text = Language.getText(v7 and "corefav_effect" or "corefav_off", currentGameLang),
			color = v7 and s7 or {
				0.75,
				0.75,
				0.75
			},
			gapBefore = machinesCoreMachine == nil
		}

		local v8 = v7 and "corefav_switch_off" or "corefav_switch_on"

		lines[#lines + 1] = {
			gapBefore = true,
			rich = true,
			text = Language.getText(v1 and v8 .. "_pad" or v8, currentGameLang),
			color = {
				0.75,
				0.75,
				0.75
			},
			glyph = v1 and "@confirm" or nil
		}
		lines[#lines + 1] = {
			rich = true,
			text = Language.getText(v1 and "corefav_change_pad" or "corefav_change", currentGameLang),
			color = {
				0.75,
				0.75,
				0.75
			},
			glyph = v1 and "@inspect" or nil
		}
	end

	s1.favTip = {
		key = v2,
		lines = lines
	}

	return lines
end

local function fn56()
	local currentGameLang = _G.currentGameLang or "ko"
	local Language = require("src.data.language")

	return {
		{
			text = Language.getText("corefav_empty", currentGameLang),
			color = {
				1,
				1,
				1
			}
		},
		{
			gapBefore = true,
			text = Language.getText("corefav_slot_hint", currentGameLang),
			color = {
				0.75,
				0.75,
				0.75
			}
		}
	}
end

local function fn57(ui, rect, a1, a2, a3, a4)
	local v1 = fn29(ui)
	local v2 = rawget(_G, "__slotRichTextWidthWithStatIcons")
	local v3 = rawget(_G, "__slotDrawRichTextWithStatIcons")
	local v4 = (ui and ui.tooltip and ui.tooltip.padPx or 4) + 2
	local tooltipRowGapPx = ui and ui.slotBookIcon and ui.slotBookIcon.tooltipRowGapPx or 4
	local height = v1:getHeight()
	local gController = rawget(_G, "Controller")

	local function fn63(a5)
		if not a5.glyph or not gController or not gController.glyphRowSize then
			return 0
		end

		return gController.glyphRowSize({
			a5.glyph
		}) + 3
	end

	local v5 = 0
	local v6 = v4 * 2

	for i, item in ipairs(a1) do
		v5 = math.max(v5, fn63(item) + (item.rich and v2 and v2(item.text, {
			font = v1
		}) or v1:getWidth(item.text)))
		v6 = v6 + height + (i > 1 and tooltipRowGapPx or 0) + (item.gapBefore and tooltipRowGapPx or 0)
	end

	local v7 = v5 + v4 * 2
	local v8 = math.max(2, math.min(638 - v7, math.floor(rect.x + rect.w / 2 - v7 / 2 + 0.5)))
	local v9

	if a4 then
		v9 = math.min(358 - v6, rect.y + rect.h + 4)
	else
		v9 = require("src.ui.effects").stone_tooltip.placeY(rect.y - 4 - (rect.lift or 0) - v6, v6, 360, a3 or 0)
	end

	local tooltip = ui and ui.tooltip

	if tooltip and tooltip.drawPixelRoundedRect then
		tooltip:drawPixelRoundedRect(v8, v9, v7, v6, {
			0,
			0,
			0,
			0.95 * a2
		}, nil)
	else
		love.graphics.setColor(0, 0, 0, 0.95 * a2)
		love.graphics.rectangle("fill", v8, v9, v7, v6)
	end

	love.graphics.setFont(v1)

	local v10 = v9 + v4

	for j, item2 in ipairs(a1) do
		if j > 1 then
			v10 = v10 + tooltipRowGapPx
		end

		if item2.gapBefore then
			v10 = v10 + tooltipRowGapPx
		end

		local v11 = v8 + v4
		local v12 = fn63(item2)

		if v12 > 0 then
			local v13, v14 = gController.glyphRowSize({
				item2.glyph
			})

			gController.drawGlyphRow({
				item2.glyph
			}, v11, v10 + math.floor((height - v14) / 2 + 0.5), a2)

			v11 = v11 + v12
		end

		love.graphics.setColor(item2.color[1], item2.color[2], item2.color[3], a2)

		if item2.rich and v3 then
			v3(item2.text, v11, v10 - 1, {
				font = v1,
				bodyColor = {
					item2.color[1],
					item2.color[2],
					item2.color[3],
					a2
				},
				numberColor = {
					0.6,
					1,
					0.6,
					a2
				}
			})
		else
			love.graphics.print(item2.text, v11, v10 - 1)
		end

		v10 = v10 + height
	end
end

local s29 = "src/sprites/background/menu/collection_"
local proxy = setmetatable({}, {
	__mode = "k"
})

local function fn58(img, a1, a2, a3, a4, a5, a6)
	if not img then
		return
	end

	a6 = a6 or 2

	local imgW, imgH = img:getDimensions()
	local v1 = proxy[img]

	if not v1 then
		v1 = {}
		proxy[img] = v1
	end

	local v2 = v1[a5]

	if not v2 then
		v2 = {}

		local v3 = {
			0,
			a5,
			imgW - a5,
			imgW
		}
		local v4 = {
			0,
			a5,
			imgH - a5,
			imgH
		}

		for i = 1, 3 do
			for j = 1, 3 do
				v2[(i - 1) * 3 + j] = love.graphics.newQuad(v3[j], v4[i], v3[j + 1] - v3[j], v4[i + 1] - v4[i], imgW, imgH)
			end
		end

		v1[a5] = v2
	end

	local v5 = a5 * a6
	local v6 = {
		v5,
		a3 - 2 * v5,
		v5
	}
	local v7 = {
		v5,
		a4 - 2 * v5,
		v5
	}
	local v8 = {
		a5,
		imgW - 2 * a5,
		a5
	}
	local v9 = {
		a5,
		imgH - 2 * a5,
		a5
	}
	local v10 = a2

	for k = 1, 3 do
		local v11 = a1

		for i2 = 1, 3 do
			if v6[i2] > 0 and v7[k] > 0 then
				love.graphics.draw(img, v2[(k - 1) * 3 + i2], v11, v10, 0, v6[i2] / v8[i2], v7[k] / v9[k])
			end

			v11 = v11 + v6[i2]
		end

		v10 = v10 + v7[k]
	end
end

local s30 = (function(a1, a2, a3)
	return {
		a1 / 255,
		a2 / 255,
		a3 / 255
	}
end)(52, 39, 48)
local s31 = {
	0.68,
	0.6,
	0.58
}
local s32 = {
	0.82,
	0.76,
	0.72
}

local function fn59(a1, a2, a3, a4)
	local v1 = a1 == "slot_selected" and s31 or a1 == "slot_hover" and s32 or {
		1,
		1,
		1
	}

	love.graphics.setColor(v1[1], v1[2], v1[3], 1)

	local img = fn6("c" .. a1, s29 .. a1 .. ".png")

	if img then
		fn58(img, a2, a3, a4, a4, 6)
	end
end

local function fn60(ui, hoverFav, a1, a2, a3)
	local v1 = fn18(hoverFav)
	local v2 = fn6("favslot", s3 .. "favslot.png")

	if not v2 then
		return
	end

	local v3 = v1 ~= nil and fn19(hoverFav)
	local v4 = v1 ~= nil and not v3
	local v5 = v4 and 0.6 or 1

	love.graphics.setColor(v5, v5, v5, 1)
	love.graphics.draw(v2, a1, a2)

	local v6 = s1.pick and s1.pick.slot == hoverFav

	if a3 > 0.01 or v6 or v3 then
		local v7 = fn50()

		if v7 then
			local v8, v9, v10, v11 = fn38(ui)

			if v6 or v3 then
				v10 = s7
			end

			love.graphics.setShader(v7)
			v7:send("texelStep", {
				1 / v2:getWidth(),
				1 / v2:getHeight()
			})
			v7:send("outlineColor", v10)
			v7:send("threshold", v11)
			v7:send("radiusPx", v9)
			love.graphics.draw(v2, a1, a2)
			love.graphics.setShader()
		end
	end

	if not v1 then
		return
	end

	local v12 = fn51(v1, a1 + s11, a2 + s12, 1, v4 and 0.55 or 1)
	local v13 = fn41(ui)

	fn40(ui, a1, a2, require("src.data.language").getText(v3 and "corefav_state_on" or "corefav_state_off", _G.currentGameLang or "ko"), v3 and s7 or {
		v13[1] * 0.6,
		v13[2] * 0.6,
		v13[3] * 0.6,
		1
	})

	if v3 and v12 then
		fn52(a1 + s11 - 16, a2 + s12 - 16, 32)
	end
end

local function fn61(a1)
	local v1 = fn20(a1.key)

	if v1 == (s1.pick and s1.pick.slot) then
		return "here"
	end

	if v1 then
		return "move"
	end

	return "pick"
end

local function fn62(ui, a1, a2)
	local pick = s1.pick
	local lg = love.graphics
	local text = require("src.data.language").getText("corefav_title", _G.currentGameLang or "ko")
	local v1 = abyss_doors
	local v2 = fn28(ui)

	lg.setColor(0, 0, 0, 0.55 * a2)
	lg.rectangle("fill", 0, 0, 640, 360)

	local panel = a1.panel
	local title = a1.title

	lg.setColor(1, 1, 1, 1)
	v1.drawScroll(panel.x, panel.y, s26.wSrc, panel.hSrc)
	v1.drawCentred(v2, 1, {
		text
	}, v2:getHeight(), title.x, title.y, title.w, title.h, {
		s30[1],
		s30[2],
		s30[3],
		1
	})

	for i, cell in ipairs(a1.cells) do
		local v3 = fn61(cell.def)

		fn59(v3 == "here" and "slot_selected" or pick.hover == i and "slot_hover" or "slot", cell.x, cell.y, cell.w)
		fn51(cell.def, cell.x + cell.w / 2, cell.y + cell.h / 2)
	end

	if a1.paperPager then
		fn25().paperPager(a1.paperPager, a1.page, a1.pages, ui, pick.hoverArrow)
	end

	local hover = pick.hover and a1.cells[pick.hover]

	if hover then
		local v4, v5 = require("src.ui.effects").stone_tooltip.appear(s1.pick, "fav" .. hover.def.key, love.timer.getTime())

		fn57(ui, hover, fn55(ui, hover.def, fn61(hover.def)), v4 or 1, v5, true)
	end
end

function M.drawFavoriteMark(self, a1, a2, a3)
	if not self or not self.key or not require("src.game.cores").isPickup(self.key) then
		return
	end

	if rawget(_G, "GameEditionMode") == "demo" then
		return
	end

	fn52(a1, a2, a3)
end

function M.draw(ui, a1, a2)
	if not s1.active then
		return
	end

	s1.ui = ui or s1.ui

	local v1

	v1 = a2 and a2.font

	local v2 = fn13(ui)

	love.graphics.push("all")

	local v3 = fn4((s1.t or 0) / 0.3)

	if s1.phase == "leave" then
		v3 = 1 - fn4((s1.t or 0) / 0.25)
	end

	fn48(320, 25 - (1 - v3) * 40, v3)

	local TextFit = require("src.ui.widgets").text_fit
	local currentGameLang = _G.currentGameLang or "ko"

	for i, card in ipairs(v2.cards) do
		local entries = s1.entries[i]
		local pop = entries.pop or 0
		local v4 = fn49(pop)

		if v4 > 0.01 then
			local v5 = 1 + math.exp(-4 * pop) * 0.4 * math.sin(pop * 15)
			local v6 = (1 + 0.08 * (entries.hover or 0)) * (1 - 0.1 * (entries.press or 0))
			local v7 = v4 * v6 * (2 - v5)
			local v8 = v4 * v6 * v5
			local v9 = card.x + card.w * 0.5
			local v10 = card.y + card.h * 0.5
			local v11 = 0

			if entries.deny then
				v11 = math.sin(entries.deny * s21) * s20 * (1 - math.min(1, entries.deny / s19))
			end

			love.graphics.push()
			love.graphics.translate(v9 + v11, v10)
			love.graphics.scale(v7, v8)
			love.graphics.translate(-v9, -v10)

			local v12 = fn6("card_" .. entries.id, s3 .. "card_" .. entries.id .. ".png")

			if entries.locked then
				love.graphics.setColor(s18, s18, s18, 1)
			else
				love.graphics.setColor(1, 1, 1, 1)
			end

			if v12 then
				love.graphics.draw(v12, card.x, card.y, 0, s6, s6)
			end

			local locked = entries.locked and fn6("lock", s22)

			if locked then
				local imgW, imgH = locked:getDimensions()
				local id = s23[entries.id] or {
					math.floor(card.w / s6 / 2),
					math.floor(card.h / s6 / 2)
				}

				love.graphics.setColor(1, 1, 1, 1)
				love.graphics.draw(locked, card.x + (id[1] - imgW / 2) * s6, card.y + (id[2] - imgH / 2) * s6, 0, s6, s6)
			end

			love.graphics.pop()

			local locked2 = entries.locked and fn36(s3 .. "card_" .. entries.id .. ".png")
			local v13 = s6 * math.abs(v8)
			local v14 = (locked2 and locked2.top or 0) * v13
			local v15 = locked2 and locked2.bottom and (locked2.bottom + 1) * v13 or card.h * math.abs(v8)

			card.drawn = {
				x = v9 + v11 - card.w * math.abs(v7) * 0.5,
				y = v10 - card.h * math.abs(v8) * 0.5 + v14,
				w = card.w * math.abs(v7),
				h = v15 - v14
			}
		end
	end

	if M.showsStones() then
		fn44(fn24() - fn11(), v3)
	end

	local originiteFont = require("src.ui.upgrade").getOriginiteFont and require("src.ui.upgrade").getOriginiteFont()

	if originiteFont and v2.favGroup and M.showsStones() and #v2.slots > 0 then
		local Language = require("src.data.language")
		local currentGameLang2 = _G.currentGameLang or "ko"

		for j, item in ipairs({
			{
				key = "fav",
				rect = v2.favGroup,
				text = Language.getText("upgrade_corefav_name", currentGameLang2)
			},
			{
				key = "stone",
				rect = v2.stones,
				text = Language.getText("upgrade_stoneshop_name", currentGameLang2)
			}
		}) do
			local v16 = fn4(s1.names and s1.names[item.key] or 0)

			if v16 > 0.001 then
				local v17, v18 = fn26(originiteFont, item.text)
				local rect = item.rect
				local v19 = math.max(rect.w, originiteFont:getWidth(item.text))

				abyss_doors.drawCentred(originiteFont, 1, {
					item.text
				}, originiteFont:getHeight(), rect.x + math.floor((rect.w - v19) / 2 + 0.5), rect.y - s25 - v18 + math.floor((1 - v16) * s16 + 0.5), v19, v18, {
					1,
					1,
					1,
					v3 * v16
				})
			end
		end
	end

	if M.showsStones() then
		local v20 = fn24()
		local v21 = fn38(ui)
		local now = love.timer.getTime()

		for pressedStone, slot in ipairs(v2.slots) do
			local stones = s1.stones[pressedStone]
			local pop2 = stones and stones.pop or 0
			local v22 = fn49(pop2)
			local v23 = s1.reserved == pressedStone or fn9(pressedStone)
			local v24 = fn10(pressedStone) and 0 or stones.hover or 0

			if v22 > 0.01 then
				local v25 = math.floor(v21 * math.max(v24, v23 and 1 or 0) + 0.5)
				local v26 = slot.x + fn37(stones)
				local v27 = slot.y - v25

				slot.lift = v25

				if not (pop2 < 1.2) then
					fn43(ui, pressedStone, v26, v27, v24, v20, v23)
				else
					local v28 = 1 + math.exp(-4 * pop2) * 0.4 * math.sin(pop2 * 15)
					local v29 = slot.x + slot.w * 0.5
					local v30 = slot.y + slot.h * 0.5

					love.graphics.push()
					love.graphics.translate(v29, v30)
					love.graphics.scale(v22 * (2 - v28), v22 * v28)
					love.graphics.translate(-v29, -v30)
					fn43(ui, pressedStone, v26, v27, v24, v20, v23)
					love.graphics.pop()
				end
			end
		end
	end

	local v31 = fn38(ui)

	for hoverFav, item2 in ipairs(v2.favs or {}) do
		local favs = s1.favs[hoverFav]
		local pop3 = favs and favs.pop or 0
		local v32 = fn49(pop3)

		if v32 > 0.01 then
			local v33 = s1.pick and s1.pick.slot == hoverFav
			local hover = math.floor(v31 * math.max(favs.hover or 0, v33 and 1 or 0) + 0.5)

			item2.lift = hover

			local v34 = item2.x
			local v35 = item2.y - hover

			if not (pop3 < 1.2) then
				fn60(ui, hoverFav, v34, v35, favs.hover or 0)
			else
				local v36 = 1 + math.exp(-4 * pop3) * 0.4 * math.sin(pop3 * 15)
				local v37 = item2.x + item2.w * 0.5
				local v38 = item2.y + item2.h * 0.5

				love.graphics.push()
				love.graphics.translate(v37, v38)
				love.graphics.scale(v32 * (2 - v36), v32 * v36)
				love.graphics.translate(-v37, -v38)
				fn60(ui, hoverFav, v34, v35, favs.hover or 0)
				love.graphics.pop()
			end
		end
	end

	local now2 = love.timer.getTime()
	local hoverStone = s1.hoverStone
	local hoverFav2 = s1.hoverFav

	if s1.pick then
		require("src.ui.effects").stone_tooltip.clear(s1)
	elseif hoverFav2 and (s1.phase == "idle" or s1.phase == "enter") then
		local v39, v40 = require("src.ui.effects").stone_tooltip.appear(s1, "fav" .. hoverFav2, now2)
		local v41 = fn18(hoverFav2)
		local v42 = fn19(hoverFav2) and "on" or "off"

		fn57(ui, v2.favs[hoverFav2], v41 and fn55(ui, v41, v42) or fn56(), v39 or 1, v40)
	elseif hoverStone and fn7(hoverStone) and (s1.phase == "idle" or s1.phase == "enter") then
		local v43 = s1.host and s1.host.originite and s1.host.originite() or 0
		local v44, v45 = require("src.ui.effects").stone_tooltip.appear(s1, "shop" .. hoverStone, now2)

		fn47(ui, v2.slots[hoverStone], hoverStone, v44 or 1, v45, v43)
	else
		require("src.ui.effects").stone_tooltip.clear(s1)
	end

	if s1.pick then
		local v46 = fn30(ui)

		if v46 then
			fn62(ui, v46, 1)
		end
	end

	local hoverCard = s1.hoverCard and v2.cards[s1.hoverCard]
	local hoverCard2 = s1.hoverCard and s1.entries[s1.hoverCard]

	if hoverCard and hoverCard2 and hoverCard2.locked and hoverCard.drawn and a2 and a2.lockedHint and not s1.pick and (s1.phase == "idle" or s1.phase == "enter") then
		a2.lockedHint(ui, hoverCard.drawn, require("src.data.language").getText("machine_locked_upgrade_hint", currentGameLang), v3, true)
	end

	love.graphics.pop()
end

return M
