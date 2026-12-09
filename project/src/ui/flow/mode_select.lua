-- Submodule: src.ui.flow.mode_select

local M = {}
local s1 = {
	phase = "closed",
	active = false,
	look = "A",
	entries = {}
}

M.state = s1
M.LOOKS = {
	"A",
	"I",
	"J",
	"K",
	"L"
}
M.ORDER = {
	"campaign",
	"endless"
}
M.PICK_HOLD = 0.14

local s2 = 0.56
local s3 = 0.3
local s4 = 28
local s5 = 0.45
local s6 = 0.4
local s7 = "src/sprites/mainmenu/modeselect/"
local s8 = "src/sprites/mainmenu/"
local s9 = {}
local s10 = {}

local function fn1(a1, a2, a3)
	if a1 < a2 then
		return a2
	elseif a3 < a1 then
		return a3
	end

	return a1
end

local function fn2(a1, a2, a3)
	return a1 + (a2 - a1) * fn1(a3, 0, 1)
end

local function fn3(a1)
	a1 = fn1(a1, 0, 1)

	return a1 * a1 * (3 - 2 * a1)
end

local function fn4(a1)
	a1 = fn1(a1, 0, 1)

	if a1 < 0.5 then
		return 4 * a1 * a1 * a1
	end

	local v1 = -2 * a1 + 2

	return 1 - v1 * v1 * v1 / 2
end

local function fn5(a1)
	a1 = fn1(a1, 0, 1)

	local v1 = 1.4
	local v2 = a1 - 1

	return 1 + (v1 + 1) * v2 * v2 * v2 + v1 * v2 * v2
end

local function pointInRect(rect, my, rect2)
	return rect and my >= rect.x and my < rect.x + rect.w and rect2 >= rect.y and rect2 < rect.y + rect.h
end

local function fn6(a1, a2)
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

local function fn7(a1, a2)
	local v1 = s9[a1]

	if v1 == nil then
		local v2, v3 = fn6(a1, a2)

		v1 = v2 and {
			img = v2,
			data = v3
		} or false
		s9[a1] = v1
	end

	if not v1 then
		return nil
	end

	return v1.img, v1.data
end

local function fn8(a1)
	return require("src.data.language").getText(a1, _G.currentGameLang or "ko")
end

local function fn9(a1)
	return fn8("menu_mode_" .. a1)
end

function M.isLocked(a1)
	return a1 == "endless" and not require("src.game.endless").isUnlocked()
end

function M.look()
	return s1.look
end

function M.isActive()
	return s1.active == true
end

function M.isParked()
	return s1.active == true and s1.phase == "parked"
end

function M.isOpen()
	return s1.active == true and s1.phase ~= "parked"
end

function M.hidesMenu()
	return s1.active == true and not s10.inPlace(s1.look)
end

function M.inPlace(a1)
	return s10.inPlace(a1 or s1.look)
end

local function fn10()
	return s1.host or {}
end

local function fn11()
	local menuAlpha = fn10().menuAlpha

	return menuAlpha and menuAlpha() or 0
end

local function fn12()
	s1.entries = {}

	for i, item in ipairs(M.ORDER) do
		s1.entries[i] = {
			press = 0,
			dropV = 0,
			drop = -260,
			hover = 0,
			shake = 0,
			pop = 0,
			lift = 0,
			id = item
		}
	end
end

function M.reset()
	s1.active = false
	s1.phase = "closed"
	s1.t = 0
	s1.onClosed, s1.pressed, s1.hoverIdx = nil
	s1.swap = 0
	s1.plateE, s1.plateFrom, s1.plateTo, s1.plateT = 0, 0, 0, 0

	fn12()
end

function M.setLook(a1)
	for i, item in ipairs(M.LOOKS) do
		if item == a1 then
			s1.look = a1
		end
	end
end

function M.open(a1)
	s1.active = true
	s1.phase = "enter"
	s1.t = 0
	s1.host = a1 or s1.host or {}

	fn12()

	s1.hoverIdx, s1.pressed, s1.onClosed = nil
	s1.back = {
		scale = 0.9,
		alpha = 0,
		pressed = false
	}
	s1.hint = 0
	s1.swap = 0
	s1.plateE, s1.plateFrom, s1.plateTo, s1.plateT = 0, 0, 0, 0
	s1.wy, s1.wv = -360, 0
	s1.dropSfx = s1.look == "B" and 0.2 or nil
	s1.slide = 0
	s1.dimL, s1.dimR = 0, 0
	s1.title = 0
end

function M.park()
	if s1.active then
		s1.phase = "parked"
		s1.hoverIdx = nil
		s1.pressed = nil
	end
end

function M.resume()
	if not s1.active then
		return
	end

	s1.t = 0
	s1.hoverIdx, s1.pressed = nil

	if s10.inPlace(s1.look) then
		s1.phase = "idle"
	elseif s1.look == "B" then
		s1.phase = "return"
		s1.slide = -1
		s1.wy, s1.wv = 0, 0
		s1.back.alpha = 1
	else
		s1.phase = "enter"

		for i, entry in ipairs(s1.entries) do
			entry.pop = 0
			entry.drop = -260
			entry.dropV = 0
		end

		s1.title = 0
	end
end

function M.close(a1)
	if not s1.active or s1.phase == "leave" or s1.phase == "parked" then
		return false
	end

	s1.phase = "leave"
	s1.t = 0
	s1.onClosed = a1
	s1.pressed = nil
	s1.hoverIdx = nil

	if s1.look == "B" and fn10().up then
		fn10().up()
	end

	return true
end

function M.setPanel(a1)
	s1.panel = a1
end

local function fn13(a1)
	local panel = s1.panel

	if not panel then
		return nil
	end

	return math.floor(panel.startY + (a1 - 0.5) * panel.gap + panel.layoutBH / 2 + (panel.offY or 0))
end

local s11 = {
	campaign = 62,
	endless = 56
}
local s12 = 52

local function fn14(ui, wy)
	local stageCards = ui and ui.stageSelectOverlay and ui.stageSelectOverlay.stageCards or {}
	local scale = ui and ui.scale or 1
	local v1 = 640
	local v2 = 360
	local v3 = 91
	local v4 = 220
	local v5 = math.floor(math.min(64 * scale, v1 * 0.12) + 0.5)
	local v6 = math.floor(math.min(220 * scale, v2 * 0.4) + 0.5)
	local v7 = math.floor(math.min(70 * scale, v2 * 0.14) + 0.5)
	local v8 = v1 - v5 * 2
	local v9 = v2 - v6 - v7
	local v10 = 2 * v3 + s12
	local v11 = math.floor(v5 + (v8 - v10) * 0.5 + (stageCards.offsetX or 0) * scale + 0.5)
	local v12 = math.floor((wy or 0) + v6 + (v9 - v4) * 0.5 + (stageCards.offsetY or 0) * scale + 0.5)
	local v13 = math.min(268.8, v3 * 1.65 + s12 + 36 * scale)

	return {
		x0 = v11,
		y0 = v12,
		cardW = v3,
		cardH = v4,
		travel = v13
	}
end

local weight = 140
local s13 = 96
local s14 = 106
local s15 = 60
local s16 = {
	214,
	426
}
local s17 = {
	170,
	534
}
local s18 = 104

local function fn15(a1, ui)
	local look = s1.look

	if s10.rect and s10.rect[look] then
		return s10.rect[look](a1)
	end

	if look == "A" then
		local v1 = fn13(a1)

		if not v1 or not s1.panel then
			return nil
		end

		local v2 = s11[M.ORDER[a1]] * 2
		local v3 = 24

		return {
			x = s1.panel.cx - v2 / 2 - 8,
			y = v1 - v3 / 2 - 5,
			w = v2 + 16,
			h = v3 + 10,
			fx = s1.panel.cx,
			fy = v1
		}
	elseif look == "B" then
		local v4 = fn14(ui, 0)
		local v5 = v4.x0 + (a1 - 1) * (v4.cardW + s12)

		return {
			x = v5 + 2,
			y = v4.y0 + 2,
			w = v4.cardW - 4,
			h = v4.cardH - 4,
			fx = v5 + v4.cardW / 2,
			fy = v4.y0 + 90
		}
	elseif look == "C" then
		local v6 = s16[a1] - weight / 2

		return {
			x = v6,
			y = s14,
			w = weight,
			h = s13 + 4 + s15,
			fx = s16[a1],
			fy = s14 + s13 / 2
		}
	else
		local weight3 = 87
		local v7 = 43

		return {
			x = s17[a1] - weight3 / 2,
			y = s18,
			w = weight3,
			h = v7,
			fx = s17[a1],
			fy = s18 + v7 / 2
		}
	end
end

local function fn16(my, rect)
	if rect < 92 then
		return nil
	end

	if my < 284 then
		return 1
	end

	if my > 356 then
		return 2
	end

	return nil
end

local function fn17(my, rect, ui)
	for i = 1, #M.ORDER do
		if pointInRect(fn15(i, ui), my, rect) then
			return i
		end
	end

	if s1.look == "D" then
		return fn16(my, rect)
	end

	return nil
end

local s19 = 60
local s20 = 60

local function fn18()
	local scale = s1.back and s1.back.scale or 0.9
	local weight3 = 44 * scale
	local v1 = 48 * scale

	return {
		x = s19 - weight3 / 2,
		y = s20 - v1 / 2,
		w = weight3,
		h = v1
	}
end

local function fn19()
	if not s1.active then
		return false
	end

	if s1.phase == "idle" then
		return true
	end

	if s1.phase == "enter" then
		return s1.t > 0.15
	end

	return false
end

local function fn20(a1, a2, a3, a4, a5, a6)
	a2 = (a2 + (a3 - a1) * a4 * a6) * math.exp(-a5 * a6)
	a2 = fn1(a2, -2600, 2600)
	a1 = a1 + a2 * a6

	if math.abs(a3 - a1) < 0.5 and math.abs(a2) < 10 then
		a1, a2 = a3, 0
	end

	return a1, a2
end

function M.update(a1, my, rect, a2)
	if not s1.active then
		return nil
	end

	s1.ui = a2
	s1.t = (s1.t or 0) + a1

	local look = s1.look
	local phase = s1.phase

	my, rect = my or -9999, rect or -9999

	if s10.inPlace(look) then
		if phase == "leave" then
			s1.swap = math.max(0, (s1.swap or 0) - a1 / 0.3)
		else
			s1.swap = math.min(1, (s1.swap or 0) + a1 / 0.36)
		end

		local v1 = phase == "leave" and 0 or 1

		if v1 ~= s1.plateTo then
			s1.plateFrom, s1.plateTo, s1.plateT = s1.plateE or 0, v1, 0
		end

		s1.plateT = (s1.plateT or 0) + a1

		local v2 = 6 * math.min(1, s1.plateT / (v1 > 0 and s5 or s6))
		local v3 = (1 - (1 + v2) * math.exp(-v2)) / (1 - 7 * math.exp(-6))

		s1.plateE = s1.plateFrom + (v1 - s1.plateFrom) * v3
	end

	if look == "B" and phase ~= "parked" then
		local v4 = phase == "leave"
		local v5 = 90
		local v6 = 14

		if v4 then
			v5 = v5 * 1.35
		end

		s1.wy, s1.wv = fn20(s1.wy or 0, s1.wv or 0, v4 and -360 or 0, v5, v6, a1)

		if s1.dropSfx then
			s1.dropSfx = s1.dropSfx - a1

			if s1.dropSfx <= 0 then
				s1.dropSfx = nil

				if fn10().drop then
					fn10().drop()
				end
			end
		end
	end

	for i, entry in ipairs(s1.entries) do
		local v7 = phase == "leave" or phase == "out" or phase == "parked"

		if v7 then
			entry.pop = math.max(0, (entry.pop or 0) - a1 * 3.5)
		elseif s1.t >= (i - 1) * 0.22 then
			entry.pop = math.min(1.5, (entry.pop or 0) + a1 * 1.6)
		end

		local v8 = v7 and -260 or 0

		if v7 or s1.t >= (i - 1) * 0.12 then
			entry.drop, entry.dropV = fn20(entry.drop or -260, entry.dropV or 0, v8, v7 and 120 or 80, v7 and 15 or 11, a1)
		end

		entry.shake = math.max(0, (entry.shake or 0) - a1)
	end

	local v9 = (phase == "leave" or phase == "out" or phase == "parked") and 0 or 1

	s1.title = fn2(s1.title or 0, v9, a1 * (v9 > 0 and 6 or 10))

	local v10 = fn19() and fn17(my, rect, a2) or nil

	if v10 and v10 ~= s1.hoverIdx and fn10().hover then
		fn10().hover()
	end

	s1.hoverIdx = v10

	for j, entry2 in ipairs(s1.entries) do
		entry2.hover = fn2(entry2.hover or 0, s1.hoverIdx == j and 1 or 0, a1 * 14)

		local v11 = s1.pressed == j or phase == "picked" and s1.picked == j

		entry2.press = fn2(entry2.press or 0, v11 and 1 or 0, a1 * 25)
		entry2.lift = fn2(entry2.lift or 0, s1.hoverIdx == j and 1 or 0, a1 * 10)
	end

	local v12 = s1.hoverIdx and M.isLocked(M.ORDER[s1.hoverIdx])

	s1.hint = fn2(s1.hint or 0, v12 and 1 or 0, a1 * 14)

	if look == "D" or look == "I" then
		local v13 = look == "I" and 0.12 or 0.28
		local v14 = v13
		local v15 = v13

		if phase == "out" then
			v14, v15 = 0.65, 0.65
		elseif look == "I" and (phase == "leave" or phase == "parked") then
			v14, v15 = 0, 0
		elseif s1.hoverIdx == 1 then
			v14, v15 = 0, 0.58
		elseif s1.hoverIdx == 2 then
			v14, v15 = 0.58, 0
		end

		s1.dimL = fn2(s1.dimL or 0, v14, a1 * 6)
		s1.dimR = fn2(s1.dimR or 0, v15, a1 * 6)
	end

	local back = s1.back
	local v16 = phase ~= "leave" and phase ~= "parked" and phase ~= "out" and 1 or 0

	if look == "B" and phase == "out" then
		v16 = 1
	end

	back.alpha = fn2(back.alpha or 0, v16, a1 * 10)

	local rect2 = fn18()
	local v17 = fn19() and pointInRect(rect2, my, rect)

	if v17 and not back.hovered and back.alpha > 0.05 and fn10().hover then
		fn10().hover()
	end

	back.hovered = v17

	local v18 = 0.9
	local v19 = 10

	if back.pressed then
		v18, v19 = 0.85, 20
	elseif v17 then
		v18, v19 = 1, 12
	end

	back.scale = back.scale + (v18 - back.scale) * math.min(1, a1 * v19)
	back.drawScale = back.scale * fn2(0.82, 1, back.alpha)

	if phase == "enter" and s1.t > 0.9 then
		s1.phase = "idle"
	end

	if phase == "return" and s1.t >= s2 then
		s1.phase = "idle"
	end

	if phase == "picked" and s1.t >= M.PICK_HOLD then
		s1.t = 0

		if s10.inPlace(look) then
			s1.phase = "parked"

			return M.ORDER[s1.picked] or "campaign"
		elseif look == "B" then
			s1.phase = "out"

			return M.ORDER[s1.picked] or "campaign"
		end

		s1.phase = "out"
	elseif phase == "out" then
		if look == "B" then
			if s1.t >= s2 then
				s1.phase = "parked"
			end
		elseif s1.t >= s3 then
			s1.phase = "parked"

			return M.ORDER[s1.picked] or "campaign"
		end
	elseif phase == "leave" then
		local v20

		if s10.inPlace(look) then
			v20 = (s1.swap or 0) <= 0 and (s1.plateE or 0) <= 0
		elseif look == "B" then
			v20 = (s1.wy or 0) <= -340
		elseif look == "C" then
			v20 = s1.t >= 0.28
		else
			v20 = s1.t >= 0.36
		end

		if v20 then
			s1.active = false
			s1.phase = "closed"

			local onClosed = s1.onClosed

			s1.onClosed = nil

			if onClosed then
				onClosed()
			end

			return "closed"
		end
	end

	return nil
end

local function fn21()
	if s1.phase == "out" and s1.look == "B" then
		local v1 = fn4(s1.t / s2)

		return -v1, math.max(0, 1 - v1 * 1.8), 1 - 0.035 * v1
	elseif s1.phase == "return" then
		local v2 = fn4(s1.t / s2)

		return -(1 - v2), fn1((v2 - 0.08) / 0.72, 0, 1), 0.965 + 0.035 * v2
	end

	return 0, 1, 1
end

M.slideState = fn21

function M.mousepressed(my, rect, a1)
	if not M.isOpen() then
		return false
	end

	if a1 ~= 1 or not fn19() then
		return true
	end

	if s1.back and s1.back.alpha > 0.3 and pointInRect(fn18(), my, rect) then
		s1.back.pressed = true

		return true
	end

	local v1 = fn17(my, rect, s1.ui)

	if v1 then
		s1.pressed = v1
	end

	return true
end

function M.mousereleased(my, rect, a1)
	if not M.isOpen() then
		return nil
	end

	if a1 ~= 1 then
		return nil
	end

	local back = s1.back

	if back and back.pressed then
		back.pressed = false

		if fn19() and pointInRect(fn18(), my, rect) then
			return "back"
		end

		return nil
	end

	local pressed = s1.pressed

	s1.pressed = nil

	if not pressed or not fn19() then
		return nil
	end

	if fn17(my, rect, s1.ui) ~= pressed then
		return nil
	end

	if fn10().click then
		fn10().click()
	end

	if M.isLocked(M.ORDER[pressed]) then
		s1.entries[pressed].shake = 0.28

		return nil
	end

	s1.phase = "picked"
	s1.picked = pressed
	s1.t = 0

	return nil
end

function M.padTargets(rng)
	if not fn19() then
		return
	end

	for i = 1, #M.ORDER do
		local v1 = fn15(i, s1.ui)

		if v1 then
			rng({
				id = "mode" .. i,
				order = i,
				x = v1.x,
				y = v1.y,
				w = v1.w,
				h = v1.h,
				fx = v1.fx,
				fy = v1.fy
			})
		end
	end

	local v2 = fn18()

	if v2 and s1.back and s1.back.alpha > 0.5 then
		rng({
			id = "back",
			order = 9,
			x = v2.x,
			y = v2.y,
			w = v2.w,
			h = v2.h
		})
	end
end

function M.backRect()
	return fn18()
end

local function fn22(ui, rect, a1, a2)
	if not s1.hoverIdx or not M.isLocked(M.ORDER[s1.hoverIdx]) then
		return
	end

	if not rect or not a1 or not (a1 > 0.02) then
		return
	end

	local endlessIsEditionLocked = require("src.game.endless").isEditionLocked() and fn8("menu_full_version_locked_hint") or fn8("menu_mode_endless_locked_hint")

	a2 = a2 or love.graphics.getFont()

	local prevFont = love.graphics.getFont()

	love.graphics.setFont(a2)

	local v1 = 7
	local width = a2:getWidth(endlessIsEditionLocked)
	local height = a2:getHeight()
	local v2 = math.ceil(width + v1 * 2)
	local v3 = math.ceil(height + v1 * 2)
	local v4 = math.floor(rect.x + rect.w * 0.5 - v2 * 0.5 + 0.5)
	local v5 = math.floor(rect.y + rect.h + 8 + 0.5)

	if v4 < 8 then
		v4 = 8
	end

	if v4 + v2 > 632 then
		v4 = 632 - v2
	end

	if v5 + v3 > 352 then
		v5 = math.floor(rect.y - v3 - 8 + 0.5)
	end

	local v6 = math.min(1, a1)
	local v7 = {
		0.06,
		0.05,
		0.08,
		0.92 * v6
	}
	local tooltip = ui and ui.tooltip

	if tooltip and tooltip.drawPixelRoundedRect then
		tooltip:drawPixelRoundedRect(v4, v5, v2, v3, v7, v7)
	else
		love.graphics.setColor(v7)
		love.graphics.rectangle("fill", v4, v5, v2, v3)
	end

	love.graphics.setColor(0.95, 0.9, 0.78, v6)
	love.graphics.print(endlessIsEditionLocked, v4 + v1, v5 + v1 - 1)
	love.graphics.setFont(prevFont)
end

local function fn23()
	local back = s1.back
	local v1 = fn7(s8 .. "backbutton.png")

	if not back or not v1 or (back.alpha or 0) < 0.002 then
		return
	end

	local drawScale = back.drawScale or back.scale or 0.9

	love.graphics.setColor(1, 1, 1, fn1(back.alpha, 0, 1))
	love.graphics.draw(v1, s19, s20, 0, drawScale, drawScale, v1:getWidth() / 2, v1:getHeight() / 2)
end

local function fn24(a1, a2)
	local v1 = fn7(s7 .. "modetitle.png")

	if not v1 or a2 <= 0.002 then
		return
	end

	love.graphics.setColor(1, 1, 1, a2)
	love.graphics.draw(v1, math.floor(320 - v1:getWidth() / 2 + 0.5), math.floor(a1 + 0.5))
end

local function fn25(entry)
	local shake = entry and entry.shake or 0

	if shake <= 0 then
		return 0
	end

	local v1 = 0.28 - shake

	return math.sin(v1 * 58) * 2.5 * (1 - math.min(1, v1 / 0.28))
end

local function fn26(a1, a2, a3, a4, rng)
	love.graphics.push()
	love.graphics.translate(a1, a2)
	love.graphics.scale(a3, a4)
	love.graphics.translate(-a1, -a2)
	rng()
	love.graphics.pop()
end

local s21 = {
	0.7254901960784313,
	0.7529411764705882,
	0.803921568627451
}

local function fn27(a1, a2, a3, a4, a5, a6, a7)
	local TextFit = require("src.ui.widgets").text_fit
	local scale = math.max(1, math.floor((a1.scale or 1) + 0.5))

	love.graphics.setColor(0.12941176470588237, 0.10196078431372549, 0.1411764705882353, a7)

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
		},
		{
			1,
			1
		}
	}) do
		TextFit.draw(a1, a2 + item[1] * scale, a3 + item[2] * scale, a4, a5, {
			align = "center"
		})
	end

	love.graphics.setColor(a6[1], a6[2], a6[3], a7)
	TextFit.draw(a1, a2, a3, a4, a5, {
		align = "center"
	})
end

local function fn28(a1, a2, a3)
	local v1 = fn7("src/sprites/icons/stoneicon/000lock.png")

	if not v1 then
		return
	end

	love.graphics.setColor(1, 1, 1, a3 or 1)
	love.graphics.draw(v1, math.floor(a1 + 0.5), math.floor(a2 + 0.5), 0, 2, 2)
end

function M.oldRowScale(a1)
	if not s1.active or not s10.inPlace(s1.look) then
		return 1
	end

	local v1 = fn1(((s1.swap or 0) * 0.36 - (a1 - 1) * 0.04) / 0.12, 0, 1)

	return 1 - v1 * v1
end

local function fn29(a1)
	local v1 = fn1(((s1.swap or 0) * 0.36 - 0.12 - (a1 - 1) * 0.05) / 0.14, 0, 1)

	if v1 <= 0 then
		return 0
	end

	return fn5(v1)
end

function M.panelSwap()
	if not s1.active or not s10.inPlace(s1.look) then
		return 0
	end

	return fn3(s1.swap or 0)
end

local function fn30()
	local plateBands = s9.plateBands

	if plateBands ~= nil then
		return plateBands or nil
	end

	local v1 = false

	if love.image and love.image.newImageData then
		local ok, res = pcall(love.image.newImageData, s8 .. "menubuttonbackground.png")

		if ok and res then
			local width = res:getWidth()
			local height = res:getHeight()

			local function fn44(a1, a2)
				for i2 = 0, width - 1 do
					local pxR, pxG, pxB, pxA = res:getPixel(i2, a1)
					local pxR2, pxG2, pxB2, pxA2 = res:getPixel(i2, a2)

					if pxR ~= pxR2 or pxG ~= pxG2 or pxB ~= pxB2 or pxA ~= pxA2 then
						return false
					end
				end

				return true
			end

			v1 = {
				cap = 0,
				h = height,
				runs = {}
			}

			local v2 = 0

			while v2 < height do
				local v3 = v2

				while height > v3 + 1 and fn44(v2, v3 + 1) do
					v3 = v3 + 1
				end

				local v4 = math.floor((v3 - v2 - 1) / 2) * 2

				if v4 > 0 then
					v1.runs[#v1.runs + 1] = {
						a = v2,
						b = v3,
						cap = v4
					}
					v1.cap = v1.cap + v4
				end

				v2 = v3 + 1
			end

			v1.order = {}

			local v5 = {}

			for i = 1, #v1.runs do
				v5[i] = 0
			end

			for j = 1, math.floor(v1.cap / 2) do
				local v6
				local v7

				for k, item in ipairs(v1.runs) do
					if v5[k] * 2 < item.cap then
						local v8 = item.cap / (v5[k] + 1)

						if not v7 or v7 < v8 then
							v6, v7 = k, v8
						end
					end
				end

				v5[v6] = v5[v6] + 1
				v1.order[#v1.order + 1] = v6
			end
		end
	end

	s9.plateBands = v1

	return v1 or nil
end

function M.drawPlate(self, a1, a2)
	if not self then
		return
	end

	if s1.active and s10.drawIn and s10.drawIn[s1.look] then
		s10.fadePlate(self, a1, a2)

		return
	end

	local width = self:getWidth()
	local height = self:getHeight()
	local v1 = a1 - math.floor(width / 2)
	local v2 = a2 - math.floor(height / 2)
	local v3 = s1.active and s1.look == "A" and fn30() or nil
	local v4 = v3 and fn1(s1.plateE or 0, 0, 1) or 0

	if not v3 or v3.h ~= height or v3.cap <= 0 or v4 <= 0 then
		love.graphics.draw(self, v1, v2)

		return
	end

	local cap = math.min(v3.cap, s4)

	for i, item in ipairs(v3.runs) do
		item.f = 0
	end

	for j = 1, math.min(#v3.order, math.floor(cap / 2)) do
		local order = v3.runs[v3.order[j]]

		order.f = order.f + 2
	end

	s9.plateQuad = s9.plateQuad or love.graphics.newQuad(0, 0, width, height, width, height)

	local plateQuad = s9.plateQuad
	local v5 = cap / 2
	local total = 0
	local v6 = 0
	local v7

	for k = 1, #v3.runs + 1 do
		local runs = v3.runs[k]
		local v8 = runs and runs.a - 1 or height - 1
		local v9 = math.floor(v2 + v6 + (v5 - total) * v4 + 0.5)

		if v7 and v7 < v9 then
			plateQuad:setViewport(0, v3.runs[k - 1].a, width, 1, width, height)
			love.graphics.draw(self, plateQuad, v1, v7, 0, 1, v9 - v7)
		end

		if v6 <= v8 then
			plateQuad:setViewport(0, v6, width, v8 - v6 + 1, width, height)
			love.graphics.draw(self, plateQuad, v1, v9)
		end

		v7 = v9 + (v8 - v6 + 1)

		if runs then
			total = total + runs.f
			v6 = runs.b + 1
		end
	end
end

function M.drawPanel(a1)
	if s1.active and s10.drawIn and s10.drawIn[s1.look] then
		s10.drawIn[s1.look](a1)

		return
	end

	if not s1.active or s1.look ~= "A" or not s1.panel then
		return
	end

	local panel = s1.panel

	for i, entry in ipairs(s1.entries) do
		local v1 = fn29(i)
		local v2 = fn7(s7 .. "word_" .. entry.id .. ".png")
		local v3 = fn13(i)

		if v1 > 0.01 and v2 and v3 then
			local v4 = M.isLocked(entry.id)
			local v5 = 2 * ((1 + 0.1304347826086958 * (entry.hover or 0)) * (1 - 0.08695652173913038 * (entry.press or 0)))
			local width = v2:getWidth()
			local height = v2:getHeight()
			local v6 = panel.cx + fn25(entry)

			love.graphics.setColor(1, 1, 1, v4 and a1 * 0.55 or a1)
			love.graphics.draw(v2, math.floor(v6 + 0.5), v3, 0, v5, v5 * v1, math.floor(width / 2), math.floor(height / 2))
		end
	end

	fn23()

	if s1.hoverIdx and fn19() then
		fn22(s1.ui, fn15(s1.hoverIdx, s1.ui), s1.hint * a1, fn10().font and fn10().font())
	end
end

local function fn31(a1, now)
	local v1 = fn7(s7 .. "card_" .. a1 .. ".png")

	if not v1 then
		return nil
	end

	s9.quads = s9.quads or {}

	local quads = s9.quads[a1]

	if not quads then
		quads = {}

		local v2 = math.max(1, math.floor(v1:getWidth() / 91))

		for i = 1, v2 do
			quads[i] = love.graphics.newQuad((i - 1) * 91, 0, 91, 220, v1:getWidth(), v1:getHeight())
		end

		s9.quads[a1] = quads
	end

	local v3 = math.floor(now / 0.17) % #quads + 1

	return v1, quads[v3]
end

local function fn32(ui, wy)
	local v1 = fn14(ui, wy)
	local v2 = fn7(s8 .. "stagecard.png")
	local v3, v4, v5 = fn21()
	local v6 = fn10().font and fn10().font()
	local TextFit = require("src.ui.widgets").text_fit
	local stage1Title = ui and ui.stageSelectOverlay and ui.stageSelectOverlay.stage1Title or {}
	local now = love.timer.getTime()

	for i, entry in ipairs(s1.entries) do
		local v7 = M.isLocked(entry.id)
		local v8 = (1 + 0.08 * (entry.hover or 0)) * (1 - 0.1 * (entry.press or 0)) * v5
		local v9 = v1.x0 + (i - 1) * (v1.cardW + s12) + v1.cardW / 2 + v3 * v1.travel + fn25(entry)
		local v10 = v1.y0 + v1.cardH / 2
		local v11, v12 = fn31(entry.id, now)

		if v11 then
			local v13 = v7 and fn10().lockedShader and fn10().lockedShader()

			if v13 then
				love.graphics.setShader(v13)
				pcall(v13.send, v13, "time", now % 10000)
				pcall(v13.send, v13, "tintColor", {
					0.38,
					0.22,
					0.55,
					1
				})
			end

			love.graphics.setColor(1, 1, 1, v4)
			love.graphics.draw(v11, v12, v9, v10, 0, v8, v8, 45.5, 110)

			if v13 then
				love.graphics.setShader()
			end
		end

		if v2 then
			love.graphics.setColor(1, 1, 1, v4)
			love.graphics.draw(v2, v9, v10, 0, v8, v8, v2:getWidth() / 2, v2:getHeight() / 2)
		end

		if v6 then
			local scale = tonumber(stage1Title.scale or 1.15) or 1.15
			local yPx = tonumber(stage1Title.yPx or 194) or 194
			local v14 = 69
			local v15 = TextFit.fit(fn9(entry.id), v14, v6, {
				maxLines = 2,
				maxH = 20,
				scale = scale,
				steps = {
					1
				}
			})
			local height = v6:getHeight() * scale * 0.5
			local v16 = v10 + (yPx - v1.cardH * 0.5) * v8

			love.graphics.push()
			love.graphics.translate(math.floor(v9 + 0.5), math.floor(v16 + 0.5))
			love.graphics.scale(v8, v8)

			if not v7 then
				love.graphics.setColor(1, 1, 1, v4)
			else
				love.graphics.setColor(0.72, 0.7, 0.76, v4)
			end

			TextFit.draw(v15, -math.floor(v14 * 0.5 + 0.5), math.floor(height - 11 + 0.5), v14, 22, {
				align = "center",
				lineGap = 2,
				key = "mode_card:" .. entry.id
			})
			love.graphics.pop()
		end
	end
end

local function fn33(ui)
	local v1 = fn10().stageActive and fn10().stageActive()
	local wy = math.floor((s1.wy or 0) + 0.5)
	local v2 = fn7(s8 .. "stagewindow.png")
	local v3 = fn7(s8 .. "stagewindowrope.png")

	if not v1 then
		love.graphics.setColor(0, 0, 0, 0.65 * (1 - fn11()))
		love.graphics.rectangle("fill", 0, 0, 640, 360)
		fn23()

		if v2 then
			love.graphics.setColor(1, 1, 1, 1)
			love.graphics.draw(v2, 0, wy)
		end
	end

	fn32(ui, wy)

	local title = ui and ui.stageSelectOverlay and ui.stageSelectOverlay.title or {}
	local v4 = fn7(s7 .. "modetitle.png")

	if v4 then
		local v5 = 1

		if s1.phase == "out" then
			v5 = 1 - fn3(s1.t / 0.25)
		elseif s1.phase == "return" then
			v5 = fn3(s1.t / 0.35)
		end

		local scale = tonumber(title.spriteScale or title.scale or 1) or 1
		local yFrac = math.floor(wy + math.floor((title.yFrac or 0.18) * 360 + 0.5) + (title.offsetY or 0) + 0.5)

		love.graphics.setColor(1, 1, 1, v5)
		love.graphics.draw(v4, math.floor(320 + (title.offsetX or 0) + 0.5), yFrac, 0, scale, scale, v4:getWidth() * 0.5, 0)
	end

	if not v1 and v3 then
		local ropeYOffsetPx = ui and ui.pauseOverlay and ui.pauseOverlay.ropeYOffsetPx or 0

		love.graphics.setColor(1, 1, 1, 1)
		love.graphics.draw(v3, 0, wy + math.floor(ropeYOffsetPx + 0.5))
	end

	if s1.hoverIdx and fn19() then
		fn22(ui, fn15(s1.hoverIdx, ui), s1.hint, fn10().font and fn10().font())
	end
end

local s22 = {
	campaign = {
		{
			dy = 0,
			path = "src/sprites/units/ArcherMan/01Normal/01NormalArcherMan.png",
			dx = -38
		},
		{
			dy = 0,
			path = "src/sprites/units/Mage/01Normal/01NormalMage.png",
			dx = 38
		},
		{
			dy = 3,
			path = "src/sprites/units/SwordMan/01Normal/01NormalSwordMan.png",
			dx = 0
		}
	},
	endless = {
		{
			dy = -9,
			path = "src/sprites/enemy/Orcs/MiniOrc.png",
			dx = -26,
			back = true
		},
		{
			dy = -10,
			path = "src/sprites/enemy/Orcs/MiniGoblinThief.png",
			dx = 14,
			back = true
		},
		{
			dy = -8,
			path = "src/sprites/enemy/Orcs/MiniGoblin.png",
			dx = 44,
			back = true
		},
		{
			dy = 2,
			path = "src/sprites/enemy/Orcs/MiniGoblin.png",
			dx = -42
		},
		{
			dy = 3,
			path = "src/sprites/enemy/Orcs/MiniGoblinThief.png",
			dx = -6
		},
		{
			dy = 2,
			path = "src/sprites/enemy/Orcs/MiniGoblin.png",
			dx = 30
		}
	}
}

local function fn34(a1)
	s9.units = s9.units or {}

	local units = s9.units[a1]

	if units == nil then
		local v1, v2 = fn7(a1, true)

		if not v1 then
			units = false
		else
			units = {
				foot = 28,
				cx = 16,
				img = v1,
				quads = {}
			}

			for i = 1, 4 do
				units.quads[i] = love.graphics.newQuad((i - 1) * 32, 0, 32, 32, v1:getWidth(), v1:getHeight())
			end

			if v2 then
				local v3
				local v4 = 32
				local v5 = -1

				for j = 31, 0, -1 do
					for k = 0, 31 do
						if select(4, v2:getPixel(k, j)) > 0.05 then
							v3 = v3 or j

							if j >= v3 - 2 then
								v4 = math.min(v4, k)
								v5 = math.max(v5, k)
							end
						end
					end
				end

				if v3 then
					units.foot = v3 + 1
				end

				if v4 <= v5 then
					units.cx = (v4 + v5 + 1) / 2
				end
			end
		end

		s9.units[a1] = units
	end

	return units or nil
end

local function fn35()
	local Render = require("src.ui.render")

	return Render.getImageOutlineShader and Render.getImageOutlineShader()
end

local function fn36(a1, a2, a3, a4, a5, now, a6, a7)
	local v1 = math.floor(now / 0.15 + (a6 or 0)) % 4 + 1
	local v2 = a4 and -2 or 2
	local cx = a1.cx

	love.graphics.setColor(0, 0, 0, 0.28 * (a5[4] or 1))

	local v3 = math.floor(a2 + 0.5)
	local v4 = math.floor(a3 + 0.5)

	love.graphics.rectangle("fill", v3 - 8, v4 - 2, 16, 2)
	love.graphics.rectangle("fill", v3 - 12, v4, 24, 2)
	love.graphics.rectangle("fill", v3 - 8, v4 + 2, 16, 2)
	love.graphics.setColor(a5[1], a5[2], a5[3], a5[4] or 1)
	love.graphics.draw(a1.img, a1.quads[v1], v3, v4 + 2, 0, v2, 2, cx, a1.foot)

	if a7 then
		local v5 = fn35()

		if v5 then
			local prevShader = love.graphics.getShader()

			love.graphics.setShader(v5)
			v5:send("texelStep", {
				1 / a1.img:getWidth(),
				1 / a1.img:getHeight()
			})
			v5:send("outlineColor", {
				0.9294117647058824,
				0.9019607843137255,
				0.9529411764705882,
				a5[4] or 1
			})
			v5:send("threshold", 0.01)
			v5:send("radiusPx", 1)
			love.graphics.setColor(1, 1, 1, a5[4] or 1)
			love.graphics.draw(a1.img, a1.quads[v1], v3, v4 + 2, 0, v2, 2, cx, a1.foot)
			love.graphics.setShader(prevShader)
		end
	end
end

local function fn37(a1, a2, a3, weight3, a4, a5)
	love.graphics.setColor(0.3843137254901961, 0.3333333333333333, 0.396078431372549, 1)
	love.graphics.rectangle("fill", a2 + 4, a3, weight3 - 8, a4)
	love.graphics.rectangle("fill", a2, a3 + 4, weight3, a4 - 8)
	love.graphics.rectangle("fill", a2 + 2, a3 + 2, weight3 - 4, a4 - 4)
	love.graphics.setColor(0.12941176470588237, 0.09803921568627451, 0.13333333333333333, 1)
	love.graphics.rectangle("fill", a2 + 4, a3 + 4, weight3 - 8, a4 - 8)

	local v1 = fn7(s7 .. "scene_" .. a1 .. ".png")

	if v1 then
		love.graphics.setColor(a5, a5, a5, 1)
		love.graphics.draw(v1, a2 + 6, a3 + 6, 0, 2, 2)
	end
end

local function fn38(a1)
	if a1 <= 0 then
		return 0
	end

	return 1 - math.exp(-6.5 * a1) * math.cos(2.5 * math.pi * a1)
end

local function fn39(ui)
	love.graphics.setColor(0, 0, 0, 0.65 * (1 - fn11()))
	love.graphics.rectangle("fill", 0, 0, 640, 360)
	fn23()
	fn24(25 - (1 - (s1.title or 0)) * 40, s1.title or 0)

	local v1 = fn10().font and fn10().font()
	local TextFit = require("src.ui.widgets").text_fit
	local currentGameLang = _G.currentGameLang or "ko"
	local now = love.timer.getTime()

	for i, entry in ipairs(s1.entries) do
		local v2 = fn38(fn1((entry.pop or 0) / 0.8, 0, 1.5))

		if v2 > 0.01 then
			local v3 = M.isLocked(entry.id)
			local v4 = s16[i] + fn25(entry)
			local v5 = v4 - weight / 2
			local v6 = s14
			local v7 = v2 * (1 + 0.05 * (entry.hover or 0)) * (1 - 0.06 * (entry.press or 0))

			fn26(v4, v6 + s13 / 2, v7, v7, function()
				fn37(entry.id, v5, v6, weight, s13, v3 and 0.55 or 1)

				local v8 = v6 + 6 + 74
				local id = s22[entry.id] or {}
				local v9 = entry.id == "endless"

				for j = 1, 2 do
					for k, item in ipairs(id) do
						if j == 1 == (item.back == true) then
							local v10 = fn34(item.path)

							if v10 then
								local back = item.back and 0.55 or 1

								if v3 then
									back = back * 0.5
								end

								fn36(v10, v4 + item.dx, v8 + item.dy, v9, {
									back,
									back,
									back,
									1
								}, now, k * 0.37, s1.hoverIdx == i and not v3 and s1.phase ~= "picked")
							end
						end
					end
				end

				if v3 then
					fn28(v5 + weight - 26, v6 + s13 - 28, 1)
				end

				if v1 then
					local v11 = TextFit.fit(fn9(entry.id), 164, v1, {
						scale = 2,
						allowSmall = false,
						maxLines = 2,
						maxH = s15,
						lang = currentGameLang
					})

					if v11.scroll then
						v11 = TextFit.fit(fn9(entry.id), 164, v1, {
							scale = 2,
							maxLines = 2,
							steps = {
								1
							},
							maxH = s15,
							lang = currentGameLang
						})
					end

					local v12 = v3 and {
						s21[1] * 0.7,
						s21[2] * 0.7,
						s21[3] * 0.7
					} or s21
					local v13 = #v11.lines > 1 and s15 or 26

					entry.capH = v13

					fn27(v11, v4 - 82, v6 + s13 + 4, 164, v13, v12, 1)
				end
			end)
		end
	end

	if s1.hoverIdx and fn19() then
		local rect = fn15(s1.hoverIdx, ui)
		local hoverIdx = s1.entries[s1.hoverIdx]

		if rect and hoverIdx then
			rect.h = s13 + 4 + (hoverIdx.capH or 26)
		end

		fn22(ui, rect, s1.hint, v1)
	end
end

local function fn40(a1, a2, a3, a4)
	local v1 = fn7(s8 .. "stagewindowrope.png")

	if not v1 then
		return
	end

	s9.ropeQuad = s9.ropeQuad or love.graphics.newQuad(172, 0, 4, 56, v1:getWidth(), v1:getHeight())

	love.graphics.setColor(1, 1, 1, a4)

	local v2 = a3

	while a2 < v2 do
		local v3 = math.min(56, v2 - a2)
		local ropeQuad = s9.ropeQuad

		if v3 < 56 then
			ropeQuad = love.graphics.newQuad(172, 56 - v3, 4, v3, v1:getWidth(), v1:getHeight())
		end

		love.graphics.draw(v1, ropeQuad, math.floor(a1 + 0.5), math.floor(v2 - v3 + 0.5))

		v2 = v2 - 56
	end
end

local function fn41(a1)
	local v1 = (s1.dimL or 0) * a1
	local v2 = (s1.dimR or 0) * a1

	if v1 < 0.003 and v2 < 0.003 then
		return
	end

	s9.dimMesh = s9.dimMesh or love.graphics.newMesh(4, "fan", "stream")

	local dimMesh = s9.dimMesh

	dimMesh:setVertices({
		{
			250,
			0,
			0,
			0,
			0,
			0,
			0,
			v1
		},
		{
			390,
			0,
			0,
			0,
			0,
			0,
			0,
			v2
		},
		{
			390,
			360,
			0,
			0,
			0,
			0,
			0,
			v2
		},
		{
			250,
			360,
			0,
			0,
			0,
			0,
			0,
			v1
		}
	})
	love.graphics.setColor(0, 0, 0, v1)
	love.graphics.rectangle("fill", 0, 0, 250, 360)
	love.graphics.setColor(0, 0, 0, v2)
	love.graphics.rectangle("fill", 390, 0, 250, 360)
	love.graphics.setColor(1, 1, 1, 1)
	love.graphics.draw(dimMesh)
end

local function fn42(ui)
	local v1 = 1 - fn11()

	fn41(v1)
	fn23()
	fn24(25 - (1 - (s1.title or 0)) * 40, s1.title or 0)

	local v2 = fn7(s7 .. "sign.png")
	local v3 = fn10().font and fn10().font()
	local TextFit = require("src.ui.widgets").text_fit
	local currentGameLang = _G.currentGameLang or "ko"

	for i, entry in ipairs(s1.entries) do
		local v4 = M.isLocked(entry.id)
		local v5 = v2 and v2:getWidth() or 87
		local v6 = v2 and v2:getHeight() or 43
		local v7 = s17[i] + fn25(entry)
		local v8 = math.floor(s18 + (entry.drop or 0) - 2 * (entry.lift or 0) + 0.5)

		if v8 + v6 > -4 then
			local v9 = (1 + 0.06 * (entry.hover or 0)) * (1 - 0.06 * (entry.press or 0))

			fn40(v7 - v5 / 2 + 9, -8, v8 + 4, 1)
			fn40(v7 + v5 / 2 - 13, -8, v8 + 4, 1)
			fn26(v7, v8 + v6 / 2, v9, v9, function()
				if v2 then
					love.graphics.setColor(1, 1, 1, 1)
					love.graphics.draw(v2, math.floor(v7 - v5 / 2 + 0.5), v8)
				end

				if v3 then
					local v10 = TextFit.fit(fn9(entry.id), v5 - 16, v3, {
						scale = 1.15,
						maxH = 24,
						maxLines = 2,
						steps = {
							1
						},
						lang = currentGameLang
					})

					if not v4 then
						love.graphics.setColor(1, 1, 1, 1)
					else
						love.graphics.setColor(0.72, 0.7, 0.76, 1)
					end

					TextFit.draw(v10, math.floor(v7 - v5 / 2 + 8 + 0.5), v8 + 6, v5 - 16, 26, {
						align = "center",
						lineGap = 2,
						key = "mode_sign:" .. entry.id
					})
				end

				if v4 then
					fn28(v7 + v5 / 2 - 20, v8 + v6 - 18, 1)
				end
			end)
		end
	end

	if s1.hoverIdx and fn19() then
		fn22(ui, fn15(s1.hoverIdx, ui), s1.hint, v3)
	end
end

local s23 = {
	0.7254901960784313,
	0.7529411764705882,
	0.803921568627451
}
local s24 = {
	0.39215686274509803,
	0.3333333333333333,
	0.5215686274509804
}
local s25 = {
	0.12941176470588237,
	0.10196078431372549,
	0.1411764705882353
}
local s26 = {
	campaign = s7 .. "word_campaign.png",
	endless = s7 .. "word_endless.png"
}
local s27 = {
	160,
	480
}
local s28 = 318
local s29 = {
	244,
	396
}
local s30 = 96
local s31 = {
	210,
	430
}
local s32 = 165
local weight2 = 176
local s33 = 40

function s10.inPlace(symbol)
	return symbol == "A" or symbol == "I" or symbol == "K" or symbol == "L"
end

function s10.fadePlate(self, a1, a2)
	local prevR, prevG, prevB, prevA = love.graphics.getColor()
	local v1 = 1 - fn3(s1.swap or 0)

	if v1 <= 0.002 then
		return
	end

	love.graphics.setColor(prevR, prevG, prevB, prevA * v1)
	love.graphics.draw(self, a1 - math.floor(self:getWidth() / 2), a2 - math.floor(self:getHeight() / 2))
	love.graphics.setColor(prevR, prevG, prevB, prevA)
end

function s10.plateMid()
	local panel = s1.panel

	if not panel then
		return nil
	end

	local layoutBH = math.floor(panel.startY + panel.layoutBH / 2 + (panel.offY or 0))
	local layoutBH2 = math.floor(panel.startY + 2 * panel.gap + panel.layoutBH / 2 + (panel.offY or 0))

	return panel.cx, math.floor((layoutBH + layoutBH2) / 2 + (panel.plateOffY or 0) + 0.5)
end

function s10.word(a1, a2, a3, entry, a4, a5)
	local v1 = fn7(s26[a1])

	if not v1 then
		return 0
	end

	local v2 = 2 * ((1 + 0.1304347826086958 * (entry.hover or 0)) * (1 - 0.08695652173913038 * (entry.press or 0)))
	local width = v1:getWidth()
	local height = v1:getHeight()

	love.graphics.setColor(1, 1, 1, a4)
	love.graphics.draw(v1, math.floor(a2 + 0.5), math.floor(a3 + 0.5), 0, v2, v2 * (a5 or 1), math.floor(width / 2), math.floor(height / 2))

	return width * v2 / 2
end

function s10.markers(a1, a2, a3, a4, a5)
	if a4 <= 0.02 then
		return
	end

	local v1 = fn7(s8 .. "playbutton.png")

	if not v1 then
		return
	end

	s9.arrowQ = s9.arrowQ or love.graphics.newQuad(0, 0, 9, 12, v1:getWidth(), v1:getHeight())

	local v2 = 8 + math.floor((1 - a4) * 8 + 0.5)
	local v3 = math.floor(a2 - 12 + 0.5)

	love.graphics.setColor(1, 1, 1, a5 * a4)
	love.graphics.draw(v1, s9.arrowQ, math.floor(a1 - a3 - v2 - 18 + 0.5), v3, 0, 2, 2)
	love.graphics.draw(v1, s9.arrowQ, math.floor(a1 + a3 + v2 + 18 + 0.5), v3, 0, -2, 2)
end

local function fn43(a1, a2)
	return M.isLocked(a1) and a2 * 0.55 or a2
end

function s10.rectI(a1)
	return {
		w = 220,
		h = 190,
		y = 150,
		x = s27[a1] - 110,
		fx = s27[a1],
		fy = s28
	}
end

function s10.sideDim(a1)
	local v1 = (s1.dimL or 0) * a1
	local v2 = (s1.dimR or 0) * a1

	if v1 < 0.003 and v2 < 0.003 then
		return
	end

	local v3 = {
		0,
		250,
		390,
		640
	}
	local v4 = {
		96,
		150,
		360
	}
	local v5 = {
		0,
		1,
		1
	}

	local function fn44(a2, a3)
		local v10 = a2 <= 2 and v1 or v2

		return {
			v3[a2],
			v4[a3],
			0,
			0,
			0,
			0,
			0,
			v10 * v5[a3]
		}
	end

	local list = {}

	for i = 1, 3 do
		for j = 1, 2 do
			local v6 = fn44(i, j)
			local v7 = fn44(i + 1, j)
			local v8 = fn44(i + 1, j + 1)
			local v9 = fn44(i, j + 1)

			list[#list + 1] = v6
			list[#list + 1] = v7
			list[#list + 1] = v8
			list[#list + 1] = v6
			list[#list + 1] = v8
			list[#list + 1] = v9
		end
	end

	s9.sideMesh = s9.sideMesh or love.graphics.newMesh(36, "triangles", "stream")

	s9.sideMesh:setVertices(list)
	love.graphics.setColor(1, 1, 1, 1)
	love.graphics.draw(s9.sideMesh)
end

function s10.drawI(a1)
	s10.sideDim(a1)

	for i, entry in ipairs(s1.entries) do
		local v1 = fn29(i)

		if v1 > 0.01 then
			local v2 = s27[i] + fn25(entry)
			local v3 = fn43(entry.id, a1)
			local v4 = s10.word(entry.id, v2, s28, entry, v3, v1)

			if not M.isLocked(entry.id) then
				s10.markers(v2, s28, v4, entry.hover or 0, a1 * v1)
			end
		end
	end

	fn23()

	if s1.hoverIdx and fn19() then
		local hoverIdx = s27[s1.hoverIdx]

		fn22(s1.ui, {
			w = 140,
			h = 28,
			x = hoverIdx - 70,
			y = s28 - 14
		}, s1.hint * a1, fn10().font and fn10().font())
	end
end

function s10.rectJ(a1)
	return {
		w = 91,
		h = 220,
		x = s29[a1] - 45,
		y = s30,
		fx = s29[a1],
		fy = s30 + 90
	}
end

function s10.drawJ(ui)
	love.graphics.setColor(0, 0, 0, 0.6 * (1 - fn11()))
	love.graphics.rectangle("fill", 0, 0, 640, 360)
	fn23()
	fn24(34 - (1 - (s1.title or 0)) * 40, s1.title or 0)

	local v1 = fn7(s8 .. "stagecard.png")
	local v2 = fn10().font and fn10().font()
	local TextFit = require("src.ui.widgets").text_fit
	local stage1Title = ui and ui.stageSelectOverlay and ui.stageSelectOverlay.stage1Title or {}
	local now = love.timer.getTime()

	for i, entry in ipairs(s1.entries) do
		local v3 = M.isLocked(entry.id)
		local v4 = s29[i] - 45 + fn25(entry)
		local v5 = math.floor(s30 + (entry.drop or 0) - 4 * (entry.lift or 0) + 2 * (entry.press or 0) + 0.5)

		if v5 + 220 > -4 then
			local v6, v7 = fn31(entry.id, now)

			if (entry.hover or 0) > 0.02 and not v3 and v1 then
				local v8 = fn35()

				if v8 then
					love.graphics.setShader(v8)
					v8:send("texelStep", {
						1 / v1:getWidth(),
						1 / v1:getHeight()
					})
					v8:send("outlineColor", {
						0.9294117647058824,
						0.9019607843137255,
						0.9529411764705882,
						entry.hover
					})
					v8:send("threshold", 0.01)
					v8:send("radiusPx", 1)
					love.graphics.setColor(1, 1, 1, entry.hover)
					love.graphics.draw(v1, v4, v5)
					love.graphics.setShader()
				end
			end

			if v6 then
				local v9 = v3 and fn10().lockedShader and fn10().lockedShader()

				if v9 then
					love.graphics.setShader(v9)
					pcall(v9.send, v9, "time", now % 10000)
					pcall(v9.send, v9, "tintColor", {
						0.38,
						0.22,
						0.55,
						1
					})
				end

				love.graphics.setColor(1, 1, 1, 1)
				love.graphics.draw(v6, v7, v4, v5)

				if v9 then
					love.graphics.setShader()
				end
			end

			if v1 then
				love.graphics.setColor(1, 1, 1, 1)
				love.graphics.draw(v1, v4, v5)
			end

			if v3 then
				fn28(v4 + 45 - 16, v5 + 80, 1)
			end

			if v2 then
				local scale = tonumber(stage1Title.scale or 1.15) or 1.15
				local yPx = tonumber(stage1Title.yPx or 194) or 194
				local v10 = 69
				local v11 = TextFit.fit(fn9(entry.id), v10, v2, {
					maxLines = 2,
					maxH = 20,
					scale = scale,
					steps = {
						1
					}
				})
				local height = v2:getHeight() * scale * 0.5

				if not v3 then
					love.graphics.setColor(1, 1, 1, 1)
				else
					love.graphics.setColor(0.72, 0.7, 0.76, 1)
				end

				TextFit.draw(v11, math.floor(v4 + 45.5 - v10 * 0.5 + 0.5), math.floor(v5 + yPx + height - 11 + 0.5), v10, 22, {
					align = "center",
					lineGap = 2,
					key = "mode_j:" .. entry.id
				})
			end
		end
	end

	if s1.hoverIdx and fn19() then
		fn22(ui, s10.rectJ(s1.hoverIdx), s1.hint, v2)
	end
end

function s10.rectK(a1)
	return {
		w = 148,
		h = 36,
		x = s31[a1] - 74,
		y = s32 - 18,
		fx = s31[a1],
		fy = s32
	}
end

function s10.band(a1, a2, a3)
	if a3 <= 0.002 then
		return
	end

	local v1 = {
		70,
		190,
		450,
		570
	}
	local v2 = {
		0,
		1,
		1,
		0
	}
	local v3 = {
		a1 - a2 / 2,
		a1 - a2 / 2 + 10,
		a1 + a2 / 2 - 10,
		a1 + a2 / 2
	}
	local v4 = {
		0,
		1,
		1,
		0
	}
	local v5 = 0.5 * a3

	local function fn44(a4, a5)
		return {
			v1[a4],
			v3[a5],
			0,
			0,
			0,
			0,
			0,
			v5 * v2[a4] * v4[a5]
		}
	end

	local list = {}

	for i = 1, 3 do
		for j = 1, 3 do
			local v6 = fn44(i, j)
			local v7 = fn44(i + 1, j)
			local v8 = fn44(i + 1, j + 1)
			local v9 = fn44(i, j + 1)

			list[#list + 1] = v6
			list[#list + 1] = v7
			list[#list + 1] = v8
			list[#list + 1] = v6
			list[#list + 1] = v8
			list[#list + 1] = v9
		end
	end

	s9.bandMesh = s9.bandMesh or love.graphics.newMesh(54, "triangles", "stream")

	s9.bandMesh:setVertices(list)
	love.graphics.setColor(1, 1, 1, 1)
	love.graphics.draw(s9.bandMesh)
end

function s10.diamond(a1, a2, a3)
	local function fn44(a4, a5)
		love.graphics.setColor(a4[1], a4[2], a4[3], a3)

		for i, item in ipairs(a5) do
			love.graphics.rectangle("fill", a1 + item[1], a2 + item[2], item[3], item[4])
		end
	end

	fn44(s25, {
		{
			-2,
			-6,
			4,
			2
		},
		{
			-4,
			-4,
			8,
			2
		},
		{
			-6,
			-2,
			12,
			4
		},
		{
			-4,
			2,
			8,
			2
		},
		{
			-2,
			4,
			4,
			2
		}
	})
	fn44(s23, {
		{
			-2,
			-4,
			4,
			2
		},
		{
			-4,
			-2,
			8,
			2
		},
		{
			-2,
			2,
			4,
			2
		}
	})
	fn44(s24, {
		{
			0,
			0,
			4,
			2
		},
		{
			-4,
			0,
			4,
			2
		}
	})
end

function s10.drawK(a1)
	local v1 = math.min(fn29(1), fn29(2))

	s10.band(s32, 52, a1 * v1)

	for i, entry in ipairs(s1.entries) do
		local v2 = fn29(i)

		if v2 > 0.01 then
			local v3 = s31[i] + fn25(entry)
			local v4 = s10.word(entry.id, v3, s32, entry, fn43(entry.id, a1), v2)

			if not M.isLocked(entry.id) then
				s10.markers(v3, s32, v4, entry.hover or 0, a1 * v2)
			end
		end
	end

	if v1 > 0.01 then
		s10.diamond(320, s32, a1 * v1)
	end

	fn23()

	if s1.hoverIdx and fn19() then
		fn22(s1.ui, s10.rectK(s1.hoverIdx), s1.hint * a1, fn10().font and fn10().font())
	end
end

function s10.rectL(a1)
	local v1, v2 = s10.plateMid()

	if not v1 then
		return nil
	end

	local v3 = v2 - 24 + (a1 - 1) * 48

	return {
		x = v1 - weight2 / 2,
		y = v3 - s33 / 2,
		w = weight2,
		h = s33,
		fx = v1,
		fy = v3
	}
end

function s10.button(a1, a2, weight3, a3, a4)
	local v1 = fn7(s8 .. "menubutton.png")

	if not v1 then
		return
	end

	local width = v1:getWidth()
	local height = v1:getHeight()

	s9.btnQ = s9.btnQ or {
		l = love.graphics.newQuad(0, 0, 10, height, width, height),
		m = love.graphics.newQuad(44, 0, 1, height, width, height),
		r = love.graphics.newQuad(width - 10, 0, 10, height, width, height)
	}

	local btnQ = s9.btnQ

	local function fn44()
		love.graphics.draw(v1, btnQ.l, a1, a2)
		love.graphics.draw(v1, btnQ.m, a1 + 10, a2, 0, weight3 - 20, 1)
		love.graphics.draw(v1, btnQ.r, a1 + weight3 - 10, a2)
	end

	love.graphics.setColor(1, 1, 1, a3)
	fn44()

	if a4 > 0.01 then
		love.graphics.setBlendMode("add")
		love.graphics.setColor(0.1 * a4, 0.09 * a4, 0.11 * a4, a3)
		fn44()
		love.graphics.setBlendMode("alpha")
	end
end

function s10.drawL(a1)
	for i, entry in ipairs(s1.entries) do
		local v1 = s10.rectL(i)
		local v2 = fn29(i)

		if v1 and v2 > 0.01 then
			local v3 = M.isLocked(entry.id)
			local v4 = math.floor(2 * (entry.lift or 0) + 0.5) - math.floor(2 * (entry.press or 0) + 0.5)
			local v5 = v1.fx + fn25(entry)
			local fy = v1.fy

			love.graphics.push()
			love.graphics.translate(0, fy)
			love.graphics.scale(1, v2)
			love.graphics.translate(0, -fy)

			local v6 = v3 and a1 * 0.75 or a1

			s10.button(math.floor(v5 - weight2 / 2 + 0.5), v1.y - v4, weight2, v6, v3 and 0 or entry.hover or 0)

			local v7 = {
				hover = 0,
				press = 0
			}

			s10.word(entry.id, v5, fy - 2 - v4, v3 and v7 or entry, fn43(entry.id, a1))
			love.graphics.pop()
		end
	end

	fn23()

	if s1.hoverIdx and fn19() then
		fn22(s1.ui, s10.rectL(s1.hoverIdx), s1.hint * a1, fn10().font and fn10().font())
	end
end

s10.rect = {
	I = s10.rectI,
	J = s10.rectJ,
	K = s10.rectK,
	L = s10.rectL
}
s10.drawIn = {
	I = s10.drawI,
	K = s10.drawK,
	L = s10.drawL
}

function M.draw(ui)
	s1.ui = ui

	if not s1.active or s1.phase == "parked" then
		return
	end

	love.graphics.push("all")

	if s1.look == "B" then
		fn33(ui)
	elseif s1.look == "C" then
		fn39(ui)
	elseif s1.look == "D" then
		fn42(ui)
	elseif s1.look == "J" then
		s10.drawJ(ui)
	end

	love.graphics.pop()
end

return M
