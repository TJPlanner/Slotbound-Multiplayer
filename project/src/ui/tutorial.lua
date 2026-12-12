if jit then
	jit.off(true, true)
end

local M = {}
local Language = require("src.data.language")
local inspectMouseIcon = require("src.web_menu_build").enabled and "mouseLeft" or "mouseRight"

local function fn1()
	local gController = rawget(_G, "Controller")

	return gController and gController.isPad and gController.isPad() and gController or nil
end

local function fn2(a1)
	local currentGameLang = _G.currentGameLang or "ko"

	if fn1() then
		local v1 = "tutorial_pad_" .. tostring(a1)
		local text = Language.getText(v1, currentGameLang)

		if text ~= v1 then
			return text
		end
	end

	return Language.getText("tutorial_" .. tostring(a1), currentGameLang)
end

local s1 = {
	t = 0,
	step = 0,
	skipped = false,
	running = false,
	active = false,
	pending = false
}
local s2
local s3
local s4
local s5
local s6
local s7
local s8
local s9
local s10 = {}
local s11
local s12

STEP_SLOT = 1
STEP_GOLD = 2
STEP_ARCHER_WIN = 3
STEP_SECOND_SPIN = 4
STEP_SECOND_SPINNING = 5
STEP_WARRIOR_WIN = 6
STEP_UNIT_HOVER = 7
STEP_POSITION = 8
STEP_BATTLE_READY = 9
STEP_BATTLE_FREE = 10
STEP_WAVE_REWARD = 11
STEP_REWARD_SPIN = 12
STEP_REWARD_SPINNING = 13
STEP_MORE_SPIN = 14
STEP_MORE_SPINNING = 15
STEP_NUDGE_MISS = 16
STEP_NUDGE_ACTION = 17
STEP_NUDGE_WIN = 18
STEP_ABSORB_BUTTON = 19
STEP_ABSORB_DRAG = 20
STEP_ABSORB_MODAL = 21
STEP_IMPRINT_INSPECT = 22
STEP_TRAIT_INSPECT = 23
STEP_FINAL_READY = 24
STEP_CORE_COUNTER = 25
STEP_CORE_SPIN = 26
STEP_CORE_SPINNING = 27
STEP_CORE_SELECT = 28
STEP_POST_CORE_SLOT = 29
STEP_POST_CORE_SPINNING = 30
STEP_POST_CORE_ARCHER_WIN = 31
STEP_POST_CORE_SECOND_SPIN = 32
STEP_POST_CORE_SECOND_SPINNING = 33
STEP_SLOT_BROKEN = 34
STEP_MAX_UNIT_NOTICE = 35
STEP_FREE_ABSORB_BUTTON = 36
STEP_FREE_ABSORB = 37
STEP_CLASS_PROMOTION = 38
STEP_CLASS_SKILL_HOVER = 39
STEP_CLASS_CHOOSE = 40
STEP_PROMOTED_ARCHER = 41
STEP_SHOP_INTRO = 42
STEP_SHOP_CURRENCY = 43
STEP_SHOP_BUY = 44
STEP_SHOP_ITEM_BOUGHT = 45
STEP_SHOP_RETURN = 46
STEP_WAVE_TYPES = 47
STEP_TUTORIAL_COMPLETE = 48

local s13 = 1.2
local s14 = 5
local s15 = 3
local s16 = 2.5
local s17 = 1.6
local s18

local function fn3()
	local gSetCoreChoiceState = rawget(_G, "setCoreChoiceState")
	local v1 = tonumber(rawget(_G, "coreSelectionsMade")) or 0

	if type(gSetCoreChoiceState) == "function" and v1 <= 0 then
		gSetCoreChoiceState()
	end
end

local function fn4()
	return (s1.skipLockElapsed or 0) >= s14
end

local function fn5(a1)
	if not love or not love.graphics or not love.graphics.newFont then
		return nil
	end

	local FontResolver = require("src.data.font_resolver")

	a1 = FontResolver.resolve(a1)

	local ok, res = pcall(love.graphics.newFont, a1)

	if ok and res then
		res:setFilter("nearest", "nearest")

		return FontResolver.attachFallbacks(res, a1)
	end

	return nil
end

local s19 = false

local function fn6()
	if s2 or s19 then
		return
	end

	s19 = true
	s2 = fn5("src/data/font/Galmuri9W.fnt")
end

local function fn7()
	if s3 ~= nil then
		return s3 or nil
	end

	if not love or not love.graphics or not love.graphics.newImage then
		return nil
	end

	local ok, res = pcall(love.graphics.newImage, "src/sprites/background/mainbackground/tutorialwindow.png")

	if ok and res then
		res:setFilter("nearest", "nearest")

		s3 = res

		return s3
	end

	s3 = false

	return nil
end

local function fn8()
	if s4 ~= nil then
		return s4 or nil
	end

	if not love or not love.graphics or not love.graphics.newImage then
		return nil
	end

	local ok, res = pcall(love.graphics.newImage, "src/sprites/mainmenu/tutorial.png")

	if ok and res then
		res:setFilter("nearest", "nearest")

		s4 = res

		return s4
	end

	s4 = false

	return nil
end

local seen = {}

local function fn9()
	if s9 then
		return s9
	end

	if seen.gold then
		return nil
	end

	if not love or not love.graphics or not love.graphics.newImage then
		return nil
	end

	seen.gold = true

	local v1 = {
		"src/sprites/icons/tooltip/gold.png",
		"src/sprites/icons/menu/gold.png"
	}

	for i, item in ipairs(v1) do
		local ok, res = pcall(love.graphics.newImage, item)

		if ok and res then
			res:setFilter("nearest", "nearest")

			s9 = res

			return s9
		end
	end

	return nil
end

local function fn10(a1)
	a1 = a1 == "mouseLeft" and "mouseLeft" or "mouseRight"

	local v1 = fn1()

	if v1 and v1.actionGlyphImage then
		local v2 = v1.actionGlyphImage(a1 == "mouseLeft" and "confirm" or "inspect")

		if v2 then
			return v2
		end
	end

	if s10[a1] then
		return s10[a1]
	end

	if seen[a1] then
		return nil
	end

	if not love or not love.graphics or not love.graphics.newImage then
		return nil
	end

	seen[a1] = true

	local v3 = a1 == "mouseLeft" and "mouserleftsmall.png" or "mouserightsmall.png"
	local ok, res = pcall(love.graphics.newImage, "src/sprites/icons/tooltip/" .. v3)

	if ok and res then
		res:setFilter("nearest", "nearest")

		s10[a1] = res
	end

	return s10[a1]
end

local function fn11(a1)
	if a1 == "judgement" and s11 then
		return s11
	end

	if a1 == "boss" and s12 then
		return s12
	end

	local v1 = a1 == "judgement" and "waveJudgement" or "waveBoss"

	if seen[v1] then
		return nil
	end

	if not love or not love.graphics or not love.graphics.newImage then
		return nil
	end

	seen[v1] = true

	local v2 = a1 == "judgement" and "src/sprites/icons/battlefieldicons/battle_small.png" or "src/sprites/icons/battlefieldicons/boss.png"
	local ok, res = pcall(love.graphics.newImage, v2)

	if ok and res then
		res:setFilter("nearest", "nearest")

		if a1 == "judgement" then
			s11 = res
		else
			s12 = res
		end

		return res
	end

	return nil
end

local function fn12()
	if not s5 and not seen.coreButton and love and love.graphics then
		seen.coreButton = true

		local v1 = "src/sprites/background/button/corescrollbutton.png"
		local ok, res = pcall(love.graphics.newImage, v1)

		if ok and res then
			res:setFilter("nearest", "nearest")

			s5 = res
		end

		if love.image and love.image.newImageData then
			local ok2, res2 = pcall(love.image.newImageData, v1)

			if ok2 then
				s6 = res2
			end
		end
	end

	return s5
end

local function fn13()
	if s7 or not love or not love.graphics or not love.graphics.newShader then
		return s7
	end

	local v1 = "    extern vec2 texelStep;\n    extern vec4 outlineColor;\n    extern float threshold;\n    extern float radiusPx;\n    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n      float a0 = Texel(tex, tc).a;\n      if (a0 <= threshold) {\n        vec2 s = texelStep;\n        float a1 = Texel(tex, tc + vec2( s.x, 0.0)).a;\n        float a2 = Texel(tex, tc + vec2(-s.x, 0.0)).a;\n        float a3 = Texel(tex, tc + vec2(0.0,  s.y)).a;\n        float a4 = Texel(tex, tc + vec2(0.0, -s.y)).a;\n        float a5 = Texel(tex, tc + vec2( s.x,  s.y)).a;\n        float a6 = Texel(tex, tc + vec2(-s.x, -s.y)).a;\n        float a7 = Texel(tex, tc + vec2( s.x, -s.y)).a;\n        float a8 = Texel(tex, tc + vec2(-s.x,  s.y)).a;\n        float neighbor = max(max(max(a1,a2),max(a3,a4)), max(max(a5,a6),max(a7,a8)));\n        if (radiusPx > 1.5) {\n          vec2 t = s * 2.0;\n          float b1 = Texel(tex, tc + vec2( t.x, 0.0)).a;\n          float b2 = Texel(tex, tc + vec2(-t.x, 0.0)).a;\n          float b3 = Texel(tex, tc + vec2(0.0,  t.y)).a;\n          float b4 = Texel(tex, tc + vec2(0.0, -t.y)).a;\n          float b5 = Texel(tex, tc + vec2( t.x,  t.y)).a;\n          float b6 = Texel(tex, tc + vec2(-t.x, -t.y)).a;\n          float b7 = Texel(tex, tc + vec2( t.x, -t.y)).a;\n          float b8 = Texel(tex, tc + vec2(-t.x,  t.y)).a;\n          float neighbor2 = max(max(max(b1,b2),max(b3,b4)), max(max(b5,b6),max(b7,b8)));\n          neighbor = max(neighbor, neighbor2);\n          // The cells between those rays (1-2 and 2-1 away): without them the\n          // ring had a hole every other cell along a slanted edge.\n          float k1 = Texel(tex, tc + vec2( s.x,  t.y)).a;\n          float k2 = Texel(tex, tc + vec2(-s.x,  t.y)).a;\n          float k3 = Texel(tex, tc + vec2( s.x, -t.y)).a;\n          float k4 = Texel(tex, tc + vec2(-s.x, -t.y)).a;\n          float k5 = Texel(tex, tc + vec2( t.x,  s.y)).a;\n          float k6 = Texel(tex, tc + vec2(-t.x,  s.y)).a;\n          float k7 = Texel(tex, tc + vec2( t.x, -s.y)).a;\n          float k8 = Texel(tex, tc + vec2(-t.x, -s.y)).a;\n          neighbor = max(neighbor, max(max(max(k1,k2),max(k3,k4)), max(max(k5,k6),max(k7,k8))));\n        }\n        if (neighbor > threshold) return outlineColor;\n      }\n      return vec4(0.0);\n    }\n  "
	local ok, res = pcall(love.graphics.newShader, v1)

	if ok then
		s7 = res
	end

	return s7
end

local function fn14()
	if s8 or not love or not love.graphics or not love.graphics.newShader then
		return s8
	end

	local v1 = "    extern float threshold;\n    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n      vec4 px = Texel(tex, tc) * color;\n      if (px.a <= threshold) discard;\n      return px;\n    }\n  "
	local ok, res = pcall(love.graphics.newShader, v1)

	if ok then
		s8 = res

		s8:send("threshold", 0.01)
	end

	return s8
end

local function pointInRect(mx, my, rect)
	return rect and mx >= rect.x and mx <= rect.x + rect.w and my >= rect.y and my <= rect.y + rect.h
end

local function fn15(ui)
	if ui and ui.battle and tonumber(ui.battle.allySize32) and ui.battle.allySize32 > 0 then
		return math.max(1, math.floor(ui.battle.allySize32 / 32 + 0.5))
	end

	return math.max(1, math.floor(tonumber(ui and ui.battle and ui.battle.unitScale) or 2))
end

local s20 = 168

local function fn16(ui)
	fn6()

	return ui and ui.classCard and ui.classCard.font or ui and ui.fontClassCard or s2 or love and love.graphics and love.graphics.getFont()
end

local function fn17(a1, a2)
	a2 = a2 or {}

	local currentGameLang = _G.currentGameLang or "ko"

	if a1 == 1 then
		return {
			{
				text = "SlotBound",
				color = a2.brand
			},
			{
				text = fn2("welcome_suffix")
			}
		}
	end

	local v1

	if a1 == 2 then
		v1 = currentGameLang == "ja" and "、" or ","
	else
		v1 = currentGameLang == "ja" and "。" or "."
	end

	return {
		{
			text = fn2("welcome_body_" .. a1 - 1 .. "_prefix")
		},
		{
			text = fn2("welcome_body_" .. a1 - 1 .. "_keyword"),
			color = a2.keyword
		},
		{
			text = v1
		}
	}
end

local function fn18(font, a1, a2)
	local list = {}
	local list2 = {}
	local total = 0

	local function fn67()
		if #list2 > 0 then
			list2[#list2].text = list2[#list2].text:gsub("%s+$", "")
			list[#list + 1] = list2
		end

		list2, total = {}, 0
	end

	for i, item in ipairs(a1) do
		for j in tostring(item.text or ""):gmatch("%s*%S+%s*") do
			local v1 = j

			if #list2 == 0 then
				v1 = v1:gsub("^%s+", "")
			end

			if #list2 > 0 and a2 < total + font:getWidth((v1:gsub("%s+$", ""))) then
				fn67()

				v1 = j:gsub("^%s+", "")
			end

			list2[#list2 + 1] = {
				text = v1,
				color = item.color
			}
			total = total + font:getWidth(v1)
		end
	end

	fn67()

	return list
end

local s21 = {}

local function fn19(img, a1, a2, a3, a4)
	if (a4 or 0) <= 0 then
		love.graphics.draw(img, a1, a2, 0, a3, a3)

		return
	end

	local imgW, imgH = img:getDimensions()

	local function fn67(a5, a6)
		local v4 = a5 * 1000 + a6

		if not s21[v4] then
			s21[v4] = love.graphics.newQuad(0, a5, imgW, a6, imgW, imgH)
		end

		return s21[v4]
	end

	love.graphics.draw(img, fn67(0, 37), a1, a2, 0, a3, a3)

	local v1 = a2 + 37 * a3
	local v2 = a4

	while v2 > 0 do
		local v3 = math.min(3, v2)

		love.graphics.draw(img, fn67(34, v3), a1, v1, 0, a3, a3)

		v1, v2 = v1 + v3 * a3, v2 - v3
	end

	love.graphics.draw(img, fn67(37, imgH - 37), a1, v1, 0, a3, a3)
end

local function fn20(ui)
	local v1 = ui and ui.virtual and ui.virtual.W or 640
	local v2 = ui and ui.virtual and ui.virtual.H or 360
	local scale = fn15(ui)
	local v3 = fn7()
	local v4 = fn12()
	local weight = (v3 and v3:getWidth() or 107) * scale
	local v5 = (v3 and v3:getHeight() or 109) * scale
	local scale2 = ui and ui.coreSelect and ui.coreSelect.buttons and ui.coreSelect.buttons.scale or 2
	local font = fn16(ui)
	local bodyLines = ui and ui.tutorial and ui.tutorial.bodyLines or {}
	local v6 = tonumber((bodyLines[2] or {}).offsetY) or 61
	local v7 = (tonumber((bodyLines[3] or {}).offsetY) or 77) - v6
	local v8 = 2
	local v9 = 0

	if font then
		v8 = #fn18(font, fn17(2), s20) + #fn18(font, fn17(3), s20)

		local labelScale = ui and ui.coreSelect and ui.coreSelect.buttons and ui.coreSelect.buttons.labelScale or 1
		local v10 = math.max(font:getWidth(fn2("start")), font:getWidth(fn2("skip"))) * labelScale

		v9 = require("src.ui.widgets").core_button.extraFor(v10, scale2)
	end

	local v11 = math.ceil(math.max(0, v8 - 2) * v7 / scale)
	local v12 = v5 + v11 * scale
	local weight2 = ((v4 and v4:getWidth() or 64) + v9) * scale2
	local v13 = (v4 and v4:getHeight() or 16) * scale2
	local gapPx = ui and ui.coreSelect and ui.coreSelect.buttons and ui.coreSelect.buttons.gapPx or 20
	local v14 = 8
	local v15 = v12 + v14 + v13
	local v16 = math.floor((v1 - weight) * 0.5 / scale + 0.5) * scale
	local v17 = math.floor((v2 - v15) * 0.5 / scale + 0.5) * scale
	local v18 = math.floor((v1 - (weight2 * 2 + gapPx)) * 0.5 + 0.5)
	local v19 = v17 + v12 + v14

	return {
		W = v1,
		H = v2,
		panel = {
			x = v16,
			y = v17,
			w = weight,
			h = v12,
			scale = scale
		},
		buttonScale = scale2,
		buttonExtraSrc = v9,
		windowExtraRows = v11,
		start = {
			x = v18,
			y = v19,
			w = weight2,
			h = v13
		},
		skip = {
			x = v18 + weight2 + gapPx,
			y = v19,
			w = weight2,
			h = v13
		}
	}
end

local function fn21(buttons, a1, ui)
	local v1 = buttons and buttons[a1]

	if not v1 then
		return nil
	end

	local buttons2 = ui and ui.coreSelect and ui.coreSelect.buttons or {}
	local liftPx = buttons2.hover and buttons2.hover.liftPx or 4
	local v2 = a1 == "start" and (s1.hoverStart or 0) or s1.hoverSkip or 0

	return {
		x = v1.x,
		y = v1.y - math.floor(liftPx * v2 + 0.5),
		w = v1.w,
		h = v1.h
	}
end

local function fn22(mx, my, rect, a1, a2)
	if not pointInRect(mx, my, rect) then
		return false
	end

	if not s6 then
		return true
	end

	local v1 = math.floor(require("src.ui.widgets").core_button.sourceX((mx - rect.x) / a1, a2))
	local v2 = math.floor((my - rect.y) / a1)
	local imgW, imgH = s6:getDimensions()

	if v1 < 0 or v2 < 0 or imgW <= v1 or imgH <= v2 then
		return false
	end

	local pxR, pxG, pxB, pxA = s6:getPixel(v1, v2)

	return (pxA or 0) > 0.05
end

function M.beginForRun(a1, a2, a3)
	if not (not a3 or not a3.menuSettings or a3.menuSettings.tutorialEnabled ~= false) or tonumber(a1) ~= 1 or tonumber(a2) ~= 1 then
		s1.active = false
		s1.pending = false
		s1.running = false

		return false
	end

	s1.active = false
	s1.pending = true
	s1.running = false
	s1.skipped = false
	s1.step = 0
	s1.t = 0
	s1.skipLockElapsed = 0
	s1.stepElapsed = 0
	s1.hovered = nil
	s1.hoverStart = 0
	s1.hoverSkip = 0
	s1.buttons = nil
	s1.winRosterIndex = nil
	s1.archerRosterIndex = nil
	s1.archerRef = nil
	s1.warriorRosterIndex = nil
	s1.mageRosterIndex = nil
	s1.spearRosterIndex = nil
	s1.extraWarriorRosterIndex = nil
	s1.postCoreArcherRosterIndex = nil
	s1.postCoreArcherRef = nil
	s1.promotedUnitRef = nil
	s1.postCoreSpearCount = 0
	s1.classSkillHovered = nil
	s1.classSkillCompleteT = nil
	s1.promotedName = nil
	s1.unitHoverT = 0
	s1.unitHoverCount = 0
	s1.unitHoverWasOver = false
	s1.movedArcher = false
	s1.movedWarrior = false
	s1.dragStartRef, s1.dragStartX, s1.dragStartY = nil
	s1.boardGrey = false

	fn3()

	return true
end

function M.isPending()
	return s1.pending == true
end

function M.activatePending()
	if not s1.pending then
		return false
	end

	s1.pending = false
	s1.active = true
	s1.t = 0
	s1.skipLockElapsed = 0
	s1.hovered = nil
	s1.hoverStart = 0
	s1.hoverSkip = 0
	s1.buttons = nil

	return true
end

function M.isActive()
	return s1.active == true
end

function M.isRunning()
	return s1.running == true
end

function M.isOverlayVisible()
	return s1.active == true or s1.running == true and s1.step ~= STEP_BATTLE_FREE and s1.step >= STEP_SLOT and s1.step <= STEP_TUTORIAL_COMPLETE
end

function M.stop(self)
	s1.active = false
	s1.pending = false
	s1.running = false
	s1.skipped = false
	s1.step = 0
	s1.t = 0
	s1.skipLockElapsed = 0
	s1.stepT = 0
	s1.stepElapsed = 0
	s1.spinStarted = false
	s1.hovered = nil
	s1.buttons = nil
	s1.winLayout = nil
	s1.winRosterIndex = nil
	s1.archerRosterIndex = nil
	s1.archerRef = nil
	s1.warriorRosterIndex = nil
	s1.mageRosterIndex = nil
	s1.spearRosterIndex = nil
	s1.extraWarriorRosterIndex = nil
	s1.postCoreArcherRosterIndex = nil
	s1.postCoreArcherRef = nil
	s1.promotedUnitRef = nil
	s1.postCoreSpearCount = 0
	s1.classSkillHovered = nil
	s1.classSkillCompleteT = nil
	s1.promotedName = nil
	s1.unitHoverT = 0
	s1.unitHoverCount = 0
	s1.unitHoverWasOver = false
	s1.movedArcher = false
	s1.movedWarrior = false
	s1.dragStartRef, s1.dragStartX, s1.dragStartY = nil

	local gSlot = rawget(_G, "slot")

	if gSlot then
		gSlot._tutorialSpin = false
		gSlot.stopTimes = nil

		if gSlot._coreSpinMods then
			gSlot._coreSpinMods.forceCells = nil
		end
	end

	if self then
		self._tutorialBlockNonSlot = false
		self._tutorialAllowReadyIcon = false
		self._tutorialAllowUnitInteraction = false
		self._tutorialCursorX = nil
		self._tutorialCursorY = nil
		self._tutorialRunning = nil
		self._tutorialShopIntroFocus = nil
		self._tutorialBattleReturnFocus = nil
	end

	return true
end

function M.getStep()
	return s1.step or 0
end

function M.isSlotStep()
	return s1.running == true and s1.step ~= STEP_BATTLE_FREE and s1.step >= STEP_SLOT and s1.step <= STEP_TUTORIAL_COMPLETE
end

function M.isBattleReadyStep()
	return s1.running == true and (s1.step == STEP_BATTLE_READY or s1.step == STEP_FINAL_READY)
end

function M.isUnitHoverStep()
	return s1.running == true and s1.step == STEP_UNIT_HOVER
end

function M.isPromotedUnitStep()
	return s1.running == true and s1.step == STEP_PROMOTED_ARCHER
end

function M.isPositionStep()
	return s1.running == true and s1.step == STEP_POSITION
end

function M.isNudgeActionStep()
	return s1.running == true and s1.step == STEP_NUDGE_ACTION
end

function M.isAbsorbButtonStep()
	return s1.running == true and (s1.step == STEP_ABSORB_BUTTON or s1.step == STEP_FREE_ABSORB_BUTTON)
end

function M.isAbsorbDragStep()
	return s1.running == true and s1.step == STEP_ABSORB_DRAG
end

function M.isFreeAbsorbStep()
	return s1.running == true and s1.step == STEP_FREE_ABSORB
end

function M.isAbsorbModalStep()
	return s1.running == true and s1.step == STEP_ABSORB_MODAL
end

function M.isPanelOverGreyStep()
	return s1.running == true and s1.step == STEP_IMPRINT_INSPECT
end

function M.isImprintInspectStep()
	return s1.running == true and (s1.step == STEP_IMPRINT_INSPECT or s1.step == STEP_TRAIT_INSPECT)
end

function M.isTraitInspectStep()
	return s1.running == true and s1.step == STEP_TRAIT_INSPECT
end

function M.getTraitIconPulse()
	if not M.isTraitInspectStep() then
		return nil
	end

	local loaded = package.loaded["src.ui.imprint"]
	local hoveredRandomOption = loaded and loaded._hoveredRandomOption

	if hoveredRandomOption and hoveredRandomOption.anchor and hoveredRandomOption.anchor.source == "imprint" then
		return nil
	end

	local now = love and love.timer and love.timer.getTime and love.timer.getTime() or s1.stepElapsed or 0
	local v1 = 0.5 + 0.5 * math.sin(now * math.pi * 2 * 1.35)

	return {
		alpha = 0.45 + 0.5 * v1,
		radius = 1.8 + 0.8 * v1
	}
end

function M.isFinalReadyStep()
	return s1.running == true and s1.step == STEP_FINAL_READY
end

function M.isCoreSelectStep()
	return s1.running == true and s1.step == STEP_CORE_SELECT
end

function M.isClassPromotionStep()
	return s1.running == true and (s1.step == STEP_CLASS_PROMOTION or s1.step == STEP_CLASS_SKILL_HOVER or s1.step == STEP_CLASS_CHOOSE)
end

function M.isClassSkillHoverStep()
	return s1.running == true and s1.step == STEP_CLASS_SKILL_HOVER
end

function M.isClassChooseStep()
	return s1.running == true and s1.step == STEP_CLASS_CHOOSE
end

function M.isShopIntroStep()
	return s1.running == true and s1.step == STEP_SHOP_INTRO
end

function M.isShopBuyStep()
	return s1.running == true and s1.step == STEP_SHOP_BUY
end

function M.isShopReturnStep()
	return s1.running == true and s1.step == STEP_SHOP_RETURN
end

function M.onShopIntroOpened()
	if not M.isShopIntroStep() then
		return false
	end

	s1.step = STEP_SHOP_CURRENCY
	s1.stepT = 0
	s1.stepElapsed = 0

	return true
end

function M.prepareShopOffers(self)
	if not s1.running or not (s1.step >= STEP_SHOP_CURRENCY) or not (s1.step <= STEP_SHOP_RETURN) or not self then
		return false
	end

	local okItem, Item = pcall(require, "src.game.item")

	if not okItem or not Item or not Item.getById then
		return false
	end

	local byId = Item.getById("SturdyFist")
	local byId2 = Item.getById("SturdyShield")
	local byId3 = Item.getById("FirstAid")

	if not byId or not byId2 or not byId3 then
		return false
	end

	self._itemOffers = {
		byId,
		byId2,
		byId3
	}
	self._itemShopPurchased = {}
	s1.shopTargetIndex = 1

	return true
end

function M.hitTestShopBuy(self, a1, a2)
	if not M.isShopBuyStep() then
		return false
	end

	local tutorialShopOfferRects = self and self._tutorialShopOfferRects
	local shopTargetIndex = tutorialShopOfferRects and tutorialShopOfferRects[s1.shopTargetIndex or 1]

	return shopTargetIndex and a1 >= shopTargetIndex.x and a1 <= shopTargetIndex.x + shopTargetIndex.w and a2 >= shopTargetIndex.y and a2 <= shopTargetIndex.y + shopTargetIndex.h or false
end

function M.onShopItemPurchased(self, a1)
	if not M.isShopBuyStep() then
		return false
	end

	if not self or self.key ~= "SturdyFist" or tonumber(a1) ~= (s1.shopTargetIndex or 1) then
		return false
	end

	s1.step = STEP_SHOP_ITEM_BOUGHT
	s1.stepT = 0
	s1.stepElapsed = 0

	return true
end

function M.onBattlefieldReturned()
	if not M.isShopReturnStep() then
		return false
	end

	s1.step = STEP_WAVE_TYPES
	s1.stepT = 0
	s1.stepElapsed = 0

	return true
end

function M.isFreeRosterControlStep()
	return s1.running == true and s1.step == STEP_FINAL_READY
end

function M.shouldDimMainBackground()
	if not s1.running then
		return false
	end

	return s1.step == STEP_POSITION or s1.step == STEP_ABSORB_DRAG or s1.step == STEP_FREE_ABSORB or s1.step == STEP_IMPRINT_INSPECT or s1.step == STEP_TRAIT_INSPECT or s1.step == STEP_FINAL_READY or s1.step == STEP_WAVE_TYPES or s1.step == STEP_TUTORIAL_COMPLETE
end

function M.getMainBackgroundDimAlpha()
	if not M.shouldDimMainBackground() then
		return 1
	end

	if s1.boardGrey then
		return 1
	end

	if s1.step == STEP_ABSORB_DRAG or s1.step == STEP_FREE_ABSORB then
		return 0.62
	end

	return 0.35
end

function M.isUnderway()
	return s1.pending == true or s1.active == true or s1.running == true
end

function M.requiresAbsorbConfirmOnly()
	return M.isAbsorbModalStep()
end

function M.allowsUnitHover()
	return s1.running == true and (s1.step == STEP_UNIT_HOVER or s1.step == STEP_POSITION or s1.step == STEP_ABSORB_DRAG or s1.step == STEP_FREE_ABSORB or s1.step == STEP_IMPRINT_INSPECT or s1.step == STEP_TRAIT_INSPECT or s1.step == STEP_FINAL_READY or s1.step == STEP_PROMOTED_ARCHER or s1.step == STEP_SHOP_INTRO)
end

function M.getGuidedSpinKind()
	if not s1.running then
		return nil
	end

	if s1.step == STEP_SLOT then
		return "archer"
	end

	if s1.step == STEP_SECOND_SPIN then
		return "warrior"
	end

	if s1.step == STEP_REWARD_SPIN then
		return "mage_spear"
	end

	if s1.step == STEP_MORE_SPIN then
		return "nudge_setup"
	end

	if s1.step == STEP_CORE_SPIN then
		return "core_no_win"
	end

	if s1.step == STEP_POST_CORE_SLOT then
		return "post_core_archer"
	end

	if s1.step == STEP_POST_CORE_SECOND_SPIN then
		return "post_core_spears"
	end

	return nil
end

function M.canContinueFromWin()
	local v1 = s1.step == STEP_ARCHER_WIN or s1.step == STEP_WARRIOR_WIN or s1.step == STEP_WAVE_REWARD or s1.step == STEP_NUDGE_MISS or s1.step == STEP_NUDGE_WIN or s1.step == STEP_CORE_COUNTER or s1.step == STEP_POST_CORE_ARCHER_WIN or s1.step == STEP_SLOT_BROKEN or s1.step == STEP_MAX_UNIT_NOTICE or s1.step == STEP_CLASS_PROMOTION or s1.step == STEP_PROMOTED_ARCHER or s1.step == STEP_SHOP_CURRENCY or s1.step == STEP_SHOP_ITEM_BOUGHT or s1.step == STEP_WAVE_TYPES or s1.step == STEP_TUTORIAL_COMPLETE

	return s1.running == true and v1 and (s1.stepElapsed or 0) >= s13 + 0.35
end

function M.continueFromWin()
	if not M.canContinueFromWin() then
		return false
	end

	if s1.step == STEP_ARCHER_WIN then
		s1.step = STEP_SECOND_SPIN
		s1.stepT = 0
	elseif s1.step == STEP_WARRIOR_WIN then
		s1.step = STEP_UNIT_HOVER
		s1.unitHoverT = 0
		s1.unitHoverCount = 0
		s1.unitHoverWasOver = false
		s1.stepT = 1
	elseif s1.step == STEP_WAVE_REWARD then
		s1.step = STEP_REWARD_SPIN
		s1.stepT = 0
	elseif s1.step == STEP_NUDGE_MISS then
		s1.step = STEP_NUDGE_ACTION
		s1.stepT = 0
	elseif s1.step == STEP_NUDGE_WIN then
		s1.nudgePressed = false
		s1.step = STEP_ABSORB_BUTTON
		s1.stepT = 0
	elseif s1.step == STEP_CORE_COUNTER then
		s1.step = STEP_CORE_SPIN
		s1.stepT = 0
	elseif s1.step == STEP_POST_CORE_ARCHER_WIN then
		s1.step = STEP_POST_CORE_SECOND_SPIN
		s1.stepT = 0
	elseif s1.step == STEP_SLOT_BROKEN then
		s1.step = STEP_MAX_UNIT_NOTICE
		s1.stepT = 0
	elseif s1.step == STEP_MAX_UNIT_NOTICE then
		s1.step = STEP_FREE_ABSORB_BUTTON
		s1.stepT = 0
	elseif s1.step == STEP_CLASS_PROMOTION then
		s1.step = STEP_CLASS_CHOOSE
		s1.stepT = 0
	elseif s1.step == STEP_PROMOTED_ARCHER then
		s1.step = STEP_SHOP_INTRO
		s1.stepT = 0
	elseif s1.step == STEP_SHOP_CURRENCY then
		s1.step = STEP_SHOP_BUY
		s1.stepT = 0
	elseif s1.step == STEP_SHOP_ITEM_BOUGHT then
		s1.step = STEP_SHOP_RETURN
		s1.stepT = 0
	elseif s1.step == STEP_WAVE_TYPES then
		s1.step = STEP_TUTORIAL_COMPLETE
		s1.stepT = 0
	elseif s1.step == STEP_TUTORIAL_COMPLETE then
		M.stop(rawget(_G, "ui"))

		return "complete"
	end

	s1.stepElapsed = 0

	return true
end

function M.canSpin()
	return s1.running == true and (s1.step == STEP_SLOT or s1.step == STEP_SECOND_SPIN or s1.step == STEP_REWARD_SPIN or s1.step == STEP_MORE_SPIN or s1.step == STEP_CORE_SPIN or s1.step == STEP_POST_CORE_SLOT or s1.step == STEP_POST_CORE_SECOND_SPIN) and s1.spinStarted ~= true
end

function M.getSpinStickOutlinePulse()
	if not M.canSpin() then
		return nil
	end

	local v1 = 0

	if love and love.timer and love.timer.getTime then
		v1 = love.timer.getTime()
	else
		v1 = s1.stepElapsed or s1.stepT or 0
	end

	local v2 = 0.5 + 0.5 * math.sin(v1 * math.pi * 2 * 1.35)

	return {
		alpha = 0.45 + 0.5 * v2,
		radius = 1.8 + 0.8 * v2
	}
end

function M.onSpinStarted()
	if not M.canSpin() then
		return false
	end

	local v1 = s1.step == STEP_SECOND_SPIN
	local v2 = s1.step == STEP_REWARD_SPIN
	local v3 = s1.step == STEP_MORE_SPIN
	local v4 = s1.step == STEP_CORE_SPIN
	local v5 = s1.step == STEP_POST_CORE_SLOT
	local v6 = s1.step == STEP_POST_CORE_SECOND_SPIN

	s1.spinStarted = true

	if v3 then
		s1.nudgePressed = false
	end

	if v1 then
		s1.step = STEP_SECOND_SPINNING
	elseif v2 then
		s1.step = STEP_REWARD_SPINNING
	elseif v3 then
		s1.step = STEP_MORE_SPINNING
	elseif v4 then
		s1.step = STEP_CORE_SPINNING
	elseif v5 then
		s1.step = STEP_POST_CORE_SPINNING
	elseif v6 then
		s1.step = STEP_POST_CORE_SECOND_SPINNING
	else
		s1.step = STEP_GOLD
	end

	s1.stepT = (v1 or v2 or v3 or v4 or v5 or v6) and 1 or 0
	s1.stepElapsed = 0

	return true
end

local s22

function M.onTutorialWinSpawned(a1, a2, a3, a4)
	if not s1.running then
		return false
	end

	if a4 == "mage_spear" then
		local gBattlefield = rawget(_G, "battlefield")

		if (gBattlefield and gBattlefield.rosterSymbols and a3 and gBattlefield.rosterSymbols[a3]) == "S" then
			s1.spearRosterIndex = a3
		end

		if s1.spearRosterIndex then
			s1.step = STEP_MORE_SPIN
			s1.stepT = 0
			s1.stepElapsed = 0
			s1.spinStarted = false
			s1.nudgePressed = false
			s1.winLayout = a2

			return true
		end

		return false
	elseif a4 == "post_core_archer" then
		s1.step = STEP_POST_CORE_ARCHER_WIN
		s1.postCoreArcherRosterIndex = a3
		s1.postCoreArcherRef = s22(a3)
		s1.winRosterIndex = a3
	elseif a4 == "post_core_spears" then
		local gBattlefield2 = rawget(_G, "battlefield")

		if (gBattlefield2 and gBattlefield2.rosterSymbols and a3 and gBattlefield2.rosterSymbols[a3]) == "S" then
			s1.postCoreSpearCount = (s1.postCoreSpearCount or 0) + 1
		end

		s1.winLayout = a2
		s1.spinStarted = false

		if (s1.postCoreSpearCount or 0) >= 2 then
			s1.step = STEP_SLOT_BROKEN
			s1.stepT = 0
			s1.stepElapsed = 0

			return true
		end

		return false
	elseif a4 == "nudge_setup" then
		if s1.step == STEP_NUDGE_WIN and s1.nudgePressed then
			s1.extraWarriorRosterIndex = a3
			s1.winLayout = a2
			s1.winRosterIndex = a3
			s1.spinStarted = false

			return true
		end

		s1.step = STEP_NUDGE_WIN
		s1.extraWarriorRosterIndex = a3
	elseif a4 == "warrior" then
		s1.step = STEP_WARRIOR_WIN
		s1.warriorRosterIndex = a3
	else
		s1.step = STEP_ARCHER_WIN
		s1.archerRosterIndex = a3
		s1.archerRef = s22(a3)
	end

	s1.stepT = 0
	s1.stepElapsed = 0
	s1.winLayout = a2
	s1.winRosterIndex = a3
	s1.spinStarted = false

	return true
end

function M.onWaveEnded(self, opts, a1)
	local waveId = tonumber(opts and opts.waveId) or 0

	if not s1.running or s1.step ~= STEP_BATTLE_FREE or not opts or not opts.victory then
		return false
	end

	if waveId == 1 then
		s1.step = STEP_WAVE_REWARD
	elseif waveId == 2 then
		s1.step = STEP_CORE_COUNTER

		local gScrollIntroAnim = rawget(_G, "scrollIntroAnim")

		if gScrollIntroAnim then
			gScrollIntroAnim.spinCountdown = 1
			gScrollIntroAnim.countdownModalPending = false
			gScrollIntroAnim.countdownModalTriggered = false
			gScrollIntroAnim.squashT = love and love.timer and love.timer.getTime and love.timer.getTime() or gScrollIntroAnim.squashT
		end
	else
		return false
	end

	s1.stepT = 0
	s1.stepElapsed = 0
	s1.waveReward = tonumber(a1) or 0

	if self then
		self._shopMode = false
		self._stoneMode = false
	end

	return true
end

function M.onCoreSelected(a1)
	if not M.isCoreSelectStep() then
		return false
	end

	s1.step = STEP_POST_CORE_SLOT
	s1.stepT = 0
	s1.stepElapsed = 0
	s1.spinStarted = false

	return true
end

function M.onNudgePressed(a1)
	if not s1.running or s1.step ~= STEP_NUDGE_ACTION or a1 ~= 2 then
		return false
	end

	s1.step = STEP_NUDGE_WIN
	s1.stepT = 0
	s1.stepElapsed = 0
	s1.nudgePressed = true

	return true
end

function M.onAbsorbButtonPressed()
	if not M.isAbsorbButtonStep() then
		return false
	end

	if s1.step == STEP_FREE_ABSORB_BUTTON then
		s1.step = STEP_FREE_ABSORB
	else
		s1.step = STEP_ABSORB_DRAG
	end

	s1.stepT = 0
	s1.stepElapsed = 0

	return true
end

function M.onAbsorbModalOpened()
	if not M.isAbsorbDragStep() then
		return false
	end

	s1.step = STEP_ABSORB_MODAL
	s1.stepT = 1

	return true
end

local function fn23(a1)
	if not a1 or type(a1.imprints) ~= "table" then
		return false
	end

	for k, v in pairs(a1.imprints) do
		if v ~= nil then
			return true
		end
	end

	return false
end

local function fn24(a1)
	return a1 ~= nil and (a1.sym == "A" or a1 == s22(s1.archerRosterIndex) or a1 == s1.archerRef or a1 == s22(s1.postCoreArcherRosterIndex) or a1 == s1.postCoreArcherRef or a1 == s1.promotedUnitRef)
end

local function fn25()
	local v1 = {
		s22(s1.archerRosterIndex),
		s1.archerRef,
		s22(s1.postCoreArcherRosterIndex),
		s1.postCoreArcherRef,
		s1.promotedUnitRef
	}
	local gBattlefield = rawget(_G, "battlefield")

	if gBattlefield and gBattlefield.rosterUnits then
		for i, rosterUnit in ipairs(gBattlefield.rosterUnits) do
			if rosterUnit and rosterUnit.sym == "A" then
				table.insert(v1, rosterUnit)
			end
		end
	end

	for j, item in ipairs(v1) do
		if fn24(item) and fn23(item) then
			return item
		end
	end

	return nil
end

function M.isAllowedAbsorbVictim(a1)
	if a1 == nil then
		return false
	end

	if s1.running and s1.step == STEP_FREE_ABSORB then
		if fn24(a1) and fn23(a1) then
			return false
		end

		return true
	end

	return a1 == s22(s1.spearRosterIndex)
end

function M.isAllowedAbsorbPair(a1, a2)
	if not a1 or not a2 then
		return false
	end

	if s1.running and s1.step == STEP_FREE_ABSORB then
		return M.isAllowedAbsorbVictim(a1) and a2 == fn25()
	end

	return M.isAllowedAbsorbVictim(a1) and a2 == s22(s1.archerRosterIndex)
end

function M.onAbsorbCompleted(a1, a2)
	if s1.running and s1.step == STEP_FREE_ABSORB then
		return true
	end

	if not s1.running or s1.step ~= STEP_ABSORB_MODAL and s1.step ~= STEP_ABSORB_DRAG then
		return false
	end

	if not a2 or a2.absorber ~= s22(s1.archerRosterIndex) then
		return false
	end

	s1.step = STEP_IMPRINT_INSPECT
	s1.stepT = 0
	s1.stepElapsed = 0
	s1.imprintInspectT = 0

	local gBattlefield = rawget(_G, "battlefield")

	if gBattlefield then
		gBattlefield.absorbMode = false
	end

	return true
end

function s22(a1)
	local gBattlefield = rawget(_G, "battlefield")

	return gBattlefield and gBattlefield.rosterUnits and a1 and gBattlefield.rosterUnits[a1] or nil
end

function M.isTutorialRosterUnit(a1)
	return a1 ~= nil and (a1 == s22(s1.archerRosterIndex) or a1 == s22(s1.warriorRosterIndex))
end

function M.isArcherUnit(a1)
	return a1 ~= nil and (a1 == s22(s1.archerRosterIndex) or a1 == s1.archerRef or a1 == s22(s1.postCoreArcherRosterIndex) or a1 == s1.postCoreArcherRef or a1 == s1.promotedUnitRef)
end

function M.onClassSkillHovered(a1)
	if not s1.running or s1.step ~= STEP_CLASS_SKILL_HOVER then
		return false
	end

	a1 = tonumber(a1) or 0

	if a1 <= 0 then
		return false
	end

	s1.classSkillHovered = s1.classSkillHovered or {}
	s1.classSkillHovered[a1] = true

	if s1.classSkillHovered[1] and s1.classSkillHovered[2] and s1.classSkillCompleteT == nil then
		s1.classSkillCompleteT = 0
	end

	return true
end

function M.onRosterDragStarted(self)
	if not s1.running or s1.step ~= STEP_POSITION or not M.isTutorialRosterUnit(self) then
		return false
	end

	s1.dragStartRef = self
	s1.dragStartX = self.x
	s1.dragStartY = self.y

	return true
end

function M.onRosterDropped(self)
	if not s1.running or s1.step ~= STEP_POSITION or not self then
		return false
	end

	local v1 = s22(s1.archerRosterIndex)
	local v2 = s22(s1.warriorRosterIndex)
	local v3 = s1.dragStartRef == self and (math.abs((self.x or 0) - (s1.dragStartX or self.x or 0)) >= 2 or math.abs((self.y or 0) - (s1.dragStartY or self.y or 0)) >= 2)

	s1.dragStartRef, s1.dragStartX, s1.dragStartY = nil

	if v3 and self == v1 then
		s1.movedArcher = true
	end

	if v3 and self == v2 then
		s1.movedWarrior = true
	end

	if s1.movedArcher and s1.movedWarrior and v1 and v2 and (v2.x or 0) > (v1.x or 0) + 4 then
		s1.step = STEP_BATTLE_READY
		s1.stepT = 0
		s1.stepElapsed = 0

		return true
	end

	return false
end

function M.update(a1, a2, a3, ui)
	if ui then
		ui._tutorialShopIntroFocus = s1.running == true and s1.step == STEP_SHOP_INTRO or nil
		ui._tutorialBattleReturnFocus = s1.running == true and s1.step == STEP_SHOP_RETURN or nil
		ui._tutorialRunning = s1.running == true or nil
	end

	if s1.running then
		s1.stepT = math.min(1, (s1.stepT or 0) + (a1 or 0) * 3)
		s1.stepElapsed = (s1.stepElapsed or 0) + (a1 or 0)
		s1.boardGrey = s18(ui) and true or false

		if s1.step == STEP_UNIT_HOVER then
			local allySize32 = tonumber(ui and ui.battle and ui.battle.allySize32) or 64
			local v1 = false

			for i, item in ipairs({
				s1.archerRosterIndex,
				s1.warriorRosterIndex
			}) do
				local v2 = s22(item)

				if v2 and v2.x and v2.y and math.abs((a2 or -9999) - v2.x) <= allySize32 * 0.5 and math.abs((a3 or -9999) - v2.y) <= allySize32 * 0.5 then
					v1 = true

					break
				end
			end

			if v1 and not s1.unitHoverWasOver then
				s1.unitHoverCount = math.min(s15, (s1.unitHoverCount or 0) + 1)
			end

			s1.unitHoverWasOver = v1

			if v1 then
				s1.unitHoverT = math.min(s16, (s1.unitHoverT or 0) + (a1 or 0))
			else
				s1.unitHoverT = 0
			end

			if (s1.unitHoverCount or 0) >= s15 or (s1.unitHoverT or 0) >= s16 then
				s1.step = STEP_POSITION
				s1.stepT = 0
				s1.stepElapsed = 0
			end
		elseif s1.step == STEP_MORE_SPINNING then
			local gSlot = rawget(_G, "slot")

			if not s1.nudgePressed and gSlot and gSlot.spin and not gSlot.spin.active and gSlot.result and gSlot.result.checked and not gSlot.result.won and (not gSlot.result.winSeq or not gSlot.result.winSeq.active) then
				s1.step = STEP_NUDGE_ACTION
				s1.stepT = 0
				s1.stepElapsed = 0
				s1.spinStarted = false
			end
		elseif s1.step == STEP_CORE_SPINNING then
			if ui and ui._coreSelect and ui._coreSelect.active then
				s1.step = STEP_CORE_SELECT
				s1.stepT = 0
				s1.stepElapsed = 0
				s1.spinStarted = false
				s1.coreSelectTipReady = false
			end
		elseif s1.step == STEP_POST_CORE_SPINNING then
			local gSlot2 = rawget(_G, "slot")

			if gSlot2 and gSlot2.spin and not gSlot2.spin.active and gSlot2.result and gSlot2.result.checked and (not gSlot2.result.winSeq or not gSlot2.result.winSeq.active) then
				s1.step = STEP_POST_CORE_ARCHER_WIN
				s1.stepT = 0
				s1.stepElapsed = 0
				s1.spinStarted = false
			end
		elseif s1.step == STEP_POST_CORE_SECOND_SPINNING then
			local gSlot3 = rawget(_G, "slot")

			if gSlot3 and gSlot3.spin and not gSlot3.spin.active and gSlot3.result and gSlot3.result.checked and (not gSlot3.result.winSeq or not gSlot3.result.winSeq.active) then
				s1.step = STEP_SLOT_BROKEN
				s1.stepT = 0
				s1.stepElapsed = 0
				s1.spinStarted = false
			end
		elseif s1.step == STEP_FREE_ABSORB then
			local gBattlefield = rawget(_G, "battlefield")
			local ru = gBattlefield and gBattlefield.classSelect and gBattlefield.classSelect.ru

			if ru and ru.sym == "A" then
				s1.promotedUnitRef = ru
				s1.step = STEP_CLASS_PROMOTION
				s1.stepT = 0
				s1.stepElapsed = 0
				s1.classSkillHovered = {}
			end
		elseif s1.step == STEP_CLASS_SKILL_HOVER then
			local gBattlefield2 = rawget(_G, "battlefield")
			local hoveredSkill = gBattlefield2 and gBattlefield2.classSelect and gBattlefield2.classSelect._hoveredSkill

			if hoveredSkill and hoveredSkill.cardIndex then
				M.onClassSkillHovered(hoveredSkill.cardIndex)
			end

			if s1.classSkillCompleteT ~= nil then
				s1.classSkillCompleteT = s1.classSkillCompleteT + math.max(0, a1 or 0)

				if s1.classSkillCompleteT >= 0.7 then
					s1.step = STEP_CLASS_CHOOSE
					s1.stepT = 0
					s1.stepElapsed = 0
					s1.classSkillCompleteT = nil
				end
			end
		elseif s1.step == STEP_CLASS_CHOOSE then
			local gBattlefield3 = rawget(_G, "battlefield")

			if not gBattlefield3 or not gBattlefield3.classSelect then
				local promotedUnitRef = s1.promotedUnitRef or s1.postCoreArcherRef or s22(s1.postCoreArcherRosterIndex)
				local name = promotedUnitRef and (promotedUnitRef.subclassName or promotedUnitRef.subclass or promotedUnitRef.subclassKey or promotedUnitRef.name) or fn2("unit_archer")

				s1.promotedName = Language.translateUnitName(tostring(name), _G.currentGameLang or "ko")

				if gBattlefield3 then
					gBattlefield3.absorbMode = false
				end

				local gFiremanSetAnim = rawget(_G, "firemanSetAnim")

				if gFiremanSetAnim then
					pcall(gFiremanSetAnim, "off")
				end

				s1.step = STEP_PROMOTED_ARCHER
				s1.stepT = 0
				s1.stepElapsed = 0
			end
		elseif s1.step == STEP_ABSORB_DRAG then
			local gBattlefield4 = rawget(_G, "battlefield")

			if gBattlefield4 and gBattlefield4.imprintModal and gBattlefield4.imprintModal.active then
				M.onAbsorbModalOpened()
			end
		elseif s1.step == STEP_IMPRINT_INSPECT then
			local tooltip = ui and ui.tooltip
			local v3 = s22(s1.archerRosterIndex)

			if tooltip and tooltip.locked and tooltip.target and tooltip.target.ref == v3 then
				s1.imprintInspectT = (s1.imprintInspectT or 0) + (a1 or 0)
			else
				s1.imprintInspectT = 0
			end

			if (s1.imprintInspectT or 0) >= 3 then
				s1.step = STEP_TRAIT_INSPECT
				s1.stepT = 0
				s1.stepElapsed = 0
				s1.traitHoverT = 0
			end
		elseif s1.step == STEP_TRAIT_INSPECT then
			local loaded = package.loaded["src.ui.imprint"]
			local hoveredRandomOption = loaded and loaded._hoveredRandomOption

			if hoveredRandomOption and hoveredRandomOption.anchor and hoveredRandomOption.anchor.source == "imprint" then
				s1.traitHoverT = (s1.traitHoverT or 0) + (a1 or 0)
			else
				s1.traitHoverT = math.max(0, (s1.traitHoverT or 0) - (a1 or 0) * 0.5)
			end

			if (s1.traitHoverT or 0) >= s17 then
				s1.step = STEP_FINAL_READY
				s1.stepT = 0
				s1.stepElapsed = 0
			end
		end

		return
	end

	if not s1.active then
		return
	end

	s1.t = math.min(1, (s1.t or 0) + (a1 or 0) * 3.2)
	s1.skipLockElapsed = math.min(s14, (s1.skipLockElapsed or 0) + math.max(0, a1 or 0))

	local v4 = fn20(ui)

	s1.buttons = v4

	if fn22(a2 or -9999, a3 or -9999, v4.start, v4.buttonScale, v4.buttonExtraSrc) then
		s1.hovered = "start"
	elseif fn4() and fn22(a2 or -9999, a3 or -9999, v4.skip, v4.buttonScale, v4.buttonExtraSrc) then
		s1.hovered = "skip"
	else
		s1.hovered = nil
	end

	s1.hoverStart = (s1.hoverStart or 0) + ((s1.hovered == "start" and 1 or 0) - (s1.hoverStart or 0)) * 0.25
	s1.hoverSkip = (s1.hoverSkip or 0) + ((s1.hovered == "skip" and 1 or 0) - (s1.hoverSkip or 0)) * 0.25
end

local function fn26(a1)
	if not s1.active then
		return nil
	end

	s1.pending = false

	if a1 == "start" then
		s1.active = false
		s1.running = true
		s1.skipped = false
		s1.step = STEP_SLOT
		s1.spinStarted = false
		s1.stepT = 0
		s1.stepElapsed = 0
		s1.winLayout = nil
		s1.winRosterIndex = nil
		s1.archerRosterIndex = nil
		s1.archerRef = nil
		s1.warriorRosterIndex = nil
		s1.mageRosterIndex = nil
		s1.spearRosterIndex = nil
		s1.extraWarriorRosterIndex = nil
		s1.postCoreArcherRosterIndex = nil
		s1.postCoreArcherRef = nil
		s1.promotedUnitRef = nil
		s1.postCoreSpearCount = 0
		s1.classSkillHovered = nil
		s1.classSkillCompleteT = nil
		s1.promotedName = nil
		s1.unitHoverT = 0
		s1.unitHoverCount = 0
		s1.unitHoverWasOver = false
		s1.movedArcher = false
		s1.movedWarrior = false
		s1.dragStartRef, s1.dragStartX, s1.dragStartY = nil

		return "start"
	elseif a1 == "skip" then
		s1.active = false
		s1.running = false
		s1.skipped = true
		s1.step = 0

		fn3()

		return "skip"
	end

	return nil
end

function M.mousepressed(mx, my, a1, ui)
	if not s1.active then
		return nil
	end

	if a1 ~= 1 then
		return "blocked"
	end

	if (s1.t or 0) < 0.82 then
		return "blocked"
	end

	local buttons = s1.buttons or fn20(ui)
	local rect = fn21(buttons, "start", ui)
	local rect2 = fn21(buttons, "skip", ui)

	if fn22(mx, my, rect, buttons.buttonScale, buttons.buttonExtraSrc) then
		return fn26("start")
	end

	if fn4() and fn22(mx, my, rect2, buttons.buttonScale, buttons.buttonExtraSrc) then
		return fn26("skip")
	end

	return "blocked"
end

function M.padTargets(ui)
	local list = {}

	if not s1.active then
		return list
	end

	local buttons = s1.buttons or fn20(ui)
	local v1 = fn21(buttons, "start", ui)

	if v1 then
		list[#list + 1] = {
			default = true,
			order = 1,
			id = "start",
			group = "tutorial",
			x = v1.x,
			y = v1.y,
			w = v1.w,
			h = v1.h
		}
	end

	if fn4() then
		local v2 = fn21(buttons, "skip", ui)

		if v2 then
			list[#list + 1] = {
				order = 2,
				id = "skip",
				group = "tutorial",
				x = v2.x,
				y = v2.y,
				w = v2.w,
				h = v2.h
			}
		end
	end

	return list
end

function M.keypressed(a1)
	if not s1.active then
		return nil
	end

	if (s1.t or 0) < 0.82 then
		return "blocked"
	end

	if a1 == "return" or a1 == "kpenter" or a1 == "space" then
		return fn26("start")
	end

	return "blocked"
end

local function fn27(font, a1, a2, a3, a4)
	if font then
		love.graphics.setFont(font)
	end

	local prevFont = love.graphics.getFont()

	love.graphics.setColor(a4)
	love.graphics.print(a1, math.floor(a2 - prevFont:getWidth(a1) * 0.5 + 0.5), math.floor(a3 + 0.5))
end

local function fn28(a1)
	if a1 < 0 then
		return 0
	end

	if a1 > 1 then
		return 1
	end

	return a1
end

local function fn29(a1)
	a1 = fn28(a1)

	return 1 - (1 - a1) * (1 - a1) * (1 - a1)
end

local function fn30(a1)
	a1 = fn28(a1)

	return a1 * a1 * (3 - 2 * a1)
end

local function fn31(font, a1, a2, a3, body)
	if font then
		love.graphics.setFont(font)
	end

	local prevFont = love.graphics.getFont()
	local total = 0

	for i, item in ipairs(a1 or {}) do
		total = total + prevFont:getWidth(item.text or "")
	end

	local v1 = math.floor(a2 - total * 0.5 + 0.5)
	local v2 = math.floor(a3 + 0.5)

	for j, item2 in ipairs(a1 or {}) do
		local text = item2.text or ""

		love.graphics.setColor(item2.color or body)
		love.graphics.print(text, v1, v2)

		v1 = v1 + prevFont:getWidth(text)
	end
end

local function fn32(ui, a1, a2, minW, minH, a3, a4)
	local v1 = math.max(1, math.floor(fn15(ui) + 0.5))
	local v2 = 2
	local v3 = a4 or {
		0.4627450980392157,
		0.3215686274509804,
		0.3568627450980392,
		0.98
	}

	love.graphics.setColor(v3[1] or 1, v3[2] or 1, v3[3] or 1, (v3[4] or 1) * a3)

	for i = 0, v2 - 1 do
		local v4 = (v2 - i) * v1

		love.graphics.rectangle("fill", a1 + v4, a2 + i * v1, minW - v4 * 2, v1)
		love.graphics.rectangle("fill", a1 + v4, a2 + minH - (i + 1) * v1, minW - v4 * 2, v1)
	end

	love.graphics.rectangle("fill", a1, a2 + v2 * v1, minW, minH - v2 * v1 * 2)
end

local function fn33(a1)
	if type(a1) == "table" and a1.parts then
		return a1.parts
	end

	if type(a1) == "table" and a1[1] then
		return a1
	end

	return {
		{
			text = tostring(a1 or "")
		}
	}
end

local function fn34(font, a1, iconScale)
	local v1 = fn33(a1)
	local total = 0

	for i, item in ipairs(v1) do
		if item.icon ~= "gold" and item.icon ~= "mouseRight" and item.icon ~= "mouseLeft" and item.icon ~= "judgement" and item.icon ~= "boss" then
			total = total + (font and font:getWidth(item.text or "") or 0)
		else
			local v2 = item.icon == "gold" and fn9() or (item.icon == "mouseRight" or item.icon == "mouseLeft") and fn10(item.icon) or fn11(item.icon)
			local text = v1[i + 1] and v1[i + 1].text or ""
			local v3 = tostring(text):match("^%s") and 0 or font and font:getWidth(" ") or 4

			total = total + (v2 and v2:getWidth() or 8) * iconScale + v3
		end
	end

	return total
end

local function fn35(font, a1, a2, a3, a4, a5, iconScale, iconOffsetY, numberColor)
	if font then
		love.graphics.setFont(font)
	end

	local v1 = fn33(a1)
	local v2 = a2

	for i, item in ipairs(v1) do
		if item.icon ~= "gold" and item.icon ~= "mouseRight" and item.icon ~= "mouseLeft" and item.icon ~= "judgement" and item.icon ~= "boss" then
			local text = item.text or ""
			local color = item.color or a4
			local v3 = 1

			while v3 <= #text do
				local v4, v5 = string.find(text, "%d+", v3)
				local v6 = v4 and v4 - 1 or #text

				if v3 <= v6 then
					local v7 = string.sub(text, v3, v6)

					love.graphics.setColor(color[1] or 1, color[2] or 1, color[3] or 1, a5)
					love.graphics.print(v7, math.floor(v2 + 0.5), math.floor(a3 + 0.5))

					v2 = v2 + (font and font:getWidth(v7) or 0)
				end

				if not v4 then
					break
				end

				local v8 = string.sub(text, v4, v5)
				local v9 = numberColor or {
					0.96,
					0.78,
					0.32
				}

				love.graphics.setColor(v9[1] or 1, v9[2] or 1, v9[3] or 1, a5)
				love.graphics.print(v8, math.floor(v2 + 0.5), math.floor(a3 + 0.5))

				v2 = v2 + (font and font:getWidth(v8) or 0)
				v3 = v5 + 1
			end
		else
			local v10 = item.icon == "gold" and fn9() or (item.icon == "mouseRight" or item.icon == "mouseLeft") and fn10(item.icon) or fn11(item.icon)

			if v10 then
				local getHeight = font and font.getHeight and font:getHeight() or v10:getHeight()
				local v11 = math.floor(a3 + (getHeight - v10:getHeight() * iconScale) * 0.5 + (iconOffsetY or 0) + 0.5)

				love.graphics.setColor(1, 1, 1, a5)
				love.graphics.draw(v10, math.floor(v2 + 0.5), v11, 0, iconScale, iconScale)

				local text2 = v1[i + 1] and v1[i + 1].text or ""
				local v12 = tostring(text2):match("^%s") and 0 or font and font:getWidth(" ") or 4

				v2 = v2 + v10:getWidth() * iconScale + v12
			end
		end
	end
end

local function fn36(a1, a2, a3, a4, a5)
	if a1 then
		love.graphics.setFont(a1)
	end

	love.graphics.setColor(a5)
	love.graphics.print(a2, math.floor(a3 + 0.5), math.floor(a4 + 0.5))
end

local function fn37(ui, a1)
	local v1 = ui and ui.virtual and ui.virtual.W or 640
	local v2 = ui and ui.virtual and ui.virtual.H or 360
	local slotPanel = a1 and a1.slotPanel

	if not slotPanel then
		return {
			x = 0,
			y = 0,
			w = math.floor(v1 * 0.48),
			h = v2
		}
	end

	local slotFocus = ui and ui.tutorial and ui.tutorial.slotFocus or {}
	local bgAnimY = ui and ui.slot and ui.slot.bgAnimY or 0
	local v3 = slotPanel.x + (tonumber(slotFocus.offsetX) or -20)
	local v4 = slotPanel.y + bgAnimY + (tonumber(slotFocus.offsetY) or -24)
	local v5 = slotPanel.w + (tonumber(slotFocus.extraW) or 64)
	local v6 = slotPanel.h + (tonumber(slotFocus.extraH) or 54)

	if v3 < 0 then
		v5 = v5 + v3
		v3 = 0
	end

	if v4 < 0 then
		v6 = v6 + v4
		v4 = 0
	end

	if v1 < v3 + v5 then
		v5 = v1 - v3
	end

	if v2 < v4 + v6 then
		v6 = v2 - v4
	end

	return {
		x = math.floor(v3 + 0.5),
		y = math.floor(v4 + 0.5),
		w = math.floor(v5 + 0.5),
		h = math.floor(v6 + 0.5)
	}
end

local function fn38(a1, a2, a3, a4, a5)
	if not a1 then
		return
	end

	local width = a1:getWidth()
	local height = a1:getHeight()

	if width <= 0 or height <= 0 then
		return
	end

	if width == a4 and height == a5 then
		love.graphics.draw(a1, a2 or 0, a3 or 0)
	else
		love.graphics.draw(a1, a2 or 0, a3 or 0, 0, a4 / width, a5 / height)
	end
end

local function fn39(ui, a1)
	local v1 = fn14()

	if v1 then
		love.graphics.setShader(v1)
	end

	love.graphics.setColor(1, 1, 1, 1)

	local v2 = ui and ui.virtual and ui.virtual.W or 640
	local v3 = ui and ui.virtual and ui.virtual.H or 360
	local slotPanel = a1 and a1.slotPanel
	local v4 = spinShake and spinShake.x or 0
	local v5 = spinShake and spinShake.y or 0
	local v6 = slotBgAnim and slotBgAnim.y or 0
	local stickyOffsetY = ui and ui.slot and ui.slot.stickyOffsetY or 0
	local v7 = spinPressShake and spinPressShake.y or 0
	local v8 = slotBgJitter and slotBgJitter.x or 0
	local v9 = slotBgJitter and slotBgJitter.y or 0
	local ropeOffsetY = ui and ui.slot and ui.slot.ropeOffsetY or 0
	local sx = slotBgSquash and slotBgSquash.sx or 1
	local sy = slotBgSquash and slotBgSquash.sy or 1
	local v10 = math.floor(v4 + 0.5) + v8
	local v11 = math.floor(v6 + v5 + v7 + stickyOffsetY + 0.5) + v9
	local v12 = v2 * 0.5
	local v13 = v3 * 0.5

	if slotPanel then
		local lineHitSquash = ui and ui.slot and ui.slot.lineHitSquash or {}

		v12 = slotPanel.x + slotPanel.w * 0.5 + (lineHitSquash.anchorOffsetX or 0)
		v13 = slotPanel.y + slotPanel.h * 0.5 + (lineHitSquash.anchorOffsetY or 0)
	end

	if backgroundSlotImage then
		local width = backgroundSlotImage:getWidth()
		local height = backgroundSlotImage:getHeight()

		if width > 0 and height > 0 then
			love.graphics.draw(backgroundSlotImage, v10 + (1 - sx) * v12, v11 + (1 - sy) * v13, 0, v2 / width * sx, v3 / height * sy)
		end
	end

	fn38(backgroundSlotRopeImage, math.floor(v4 + 0.5) + v8, math.floor(v6 + v5 + stickyOffsetY + ropeOffsetY + 0.5) + v9, v2, v3)
	fn38(backgroundMonsterBodyImage, math.floor(v4 + 0.5) + v8, math.floor(v6 + v5 + stickyOffsetY + 0.5) + v9, v2, v3)

	local v14 = backgroundMonsterHeadImage

	if monsterHeadAnim and monsterHeadAnim.mode == "laugh" and backgroundMonsterHeadLaughImage then
		v14 = backgroundMonsterHeadLaughImage
	end

	local v15 = 0
	local headIdle = ui and ui.monster and ui.monster.headIdle or {
		freq = 0.5,
		ampPx = 1
	}
	local ampPx = math.max(0, headIdle.ampPx or 1)
	local freq = headIdle.freq or 0.5

	if ampPx > 0 and freq > 0 then
		if monsterHeadAnim and monsterHeadAnim.mode == "laugh" then
			v15 = math.floor(math.sin(2 * math.pi * (monsterHeadAnim.freq or 12) * (monsterHeadAnim.t or 0)) * (monsterHeadAnim.ampPx or 2) + 0.5)
		else
			v15 = math.floor(math.sin(2 * math.pi * freq * (monsterHeadIdleT or 0)) * ampPx + 0.5)
		end
	end

	fn38(backgroundMonsterHeadShadowImage, math.floor(v4 + 0.5) + v8, math.floor(v6 + v5 + stickyOffsetY + v15 + 0.5) + v9, v2, v3)
	fn38(v14, math.floor(v4 + 0.5) + v8, math.floor(v6 + v5 + stickyOffsetY + v15 + 0.5) + v9, v2, v3)
	fn38(backgroundSlotLeftImage, math.floor(v4 + 0.5) + v8, math.floor(v6 + v5 + stickyOffsetY + 0.5) + v9, v2, v3)

	local sx2 = slotBgSquash and slotBgSquash.sx or 1
	local sy2 = slotBgSquash and slotBgSquash.sy or 1
	local v16 = math.floor(v4 + 0.5) + v8
	local v17 = math.floor(v6 + v5 + stickyOffsetY + 0.5) + v9
	local v18 = v2 * 0.5
	local v19 = v3 * 0.5

	if slotPanel then
		local lineHitSquash2 = ui and ui.slot and ui.slot.lineHitSquash or {}

		v18 = slotPanel.x + slotPanel.w * 0.5 + (lineHitSquash2.anchorOffsetX or 0)
		v19 = slotPanel.y + slotPanel.h * 0.5 + (lineHitSquash2.anchorOffsetY or 0)
	end

	if backgroundSlotShadowImage then
		local width2 = backgroundSlotShadowImage:getWidth()
		local height2 = backgroundSlotShadowImage:getHeight()

		if width2 > 0 and height2 > 0 then
			love.graphics.draw(backgroundSlotShadowImage, v16 + (1 - sx2) * v18, v17 + (1 - sy2) * v19, 0, v2 / width2 * sx2, v3 / height2 * sy2)
		end
	end

	local spinstick = loadedAssets and loadedAssets.ui and loadedAssets.ui.spinstick

	if spinstick and spinstick.image and spinstick.quads and spinstick.quads[1] and slotPanel then
		local spinstick2 = ui and ui.spinstick or {}
		local v20 = slotPanel.x + slotPanel.w + (spinstick2.offsetX or 4)
		local v21 = slotPanel.y + (spinstick2.offsetY or 0)
		local v22 = math.floor(v20 + v4 + v8 + 0.5)
		local v23 = math.floor(v21 + v6 + v5 + stickyOffsetY + v9 + 0.5)
		local frames = spinstick.frames or #spinstick.quads
		local v24 = 1

		if spinStickAnim and spinStickAnim.playing and frames > 1 then
			v24 = math.max(1, math.min(frames, spinStickAnim.frame or 1))
		end

		love.graphics.draw(spinstick.image, spinstick.quads[v24] or spinstick.quads[1], v22, v23)
	end

	if a1 and a1.nudgeBtns then
		local nudgeButton = loadedAssets and loadedAssets.ui and loadedAssets.ui.nudgeButton
		local nudgeButtonQuads = loadedAssets and loadedAssets.ui and loadedAssets.ui.nudgeButtonQuads

		if nudgeButton and nudgeButtonQuads and nudgeButtonQuads[1] then
			local scale = math.max(1, math.floor((ui and ui.scale or 1) + 0.5))
			local v25 = math.floor(v4 + v8 + 0.5)
			local v26 = math.floor(v6 + v5 + stickyOffsetY + v7 + v9 + 0.5)

			for i, nudgeBtn in ipairs(a1.nudgeBtns) do
				love.graphics.draw(nudgeButton, nudgeButtonQuads[1], math.floor(nudgeBtn.x + v25 + 0.5), math.floor(nudgeBtn.y + v26 + 0.5), 0, scale, scale)
			end
		end
	end

	love.graphics.setShader()
end

local function fn40(ui)
	local goldFocus = ui and ui.tutorial and ui.tutorial.goldFocus or {}
	local goldDisplay = ui and ui.goldDisplay or {}
	local v1 = tonumber(goldFocus.w) or 70
	local v2 = tonumber(goldFocus.h) or 22
	local v3 = tonumber(goldFocus.x)
	local v4 = tonumber(goldFocus.y)

	if not v3 then
		local v5 = tonumber(goldDisplay.x) or 288

		v3 = (goldDisplay.align or "right") == "right" and v5 - v1 or v5
	end

	v4 = v4 or (tonumber(goldDisplay.y) or 10) - 6

	love.graphics.rectangle("fill", math.floor(v3 + 0.5), math.floor(v4 + 0.5), math.floor(v1 + 0.5), math.floor(v2 + 0.5))
end

local function fn41(ui)
	local gBattlefield = rawget(_G, "battlefield")
	local v1

	if s1.step == STEP_PROMOTED_ARCHER then
		v1 = s1.promotedUnitRef
	elseif s1.step == STEP_POST_CORE_ARCHER_WIN then
		v1 = s1.postCoreArcherRef or gBattlefield and gBattlefield.rosterUnits and s1.postCoreArcherRosterIndex and gBattlefield.rosterUnits[s1.postCoreArcherRosterIndex]
	end

	v1 = v1 or gBattlefield and gBattlefield.rosterUnits and s1.winRosterIndex and gBattlefield.rosterUnits[s1.winRosterIndex]

	return gBattlefield, v1
end

local function fn42(ui)
	local v1, v2 = fn41(ui)

	if not v2 or not v2.x or not v2.y then
		return
	end

	local allySize32 = tonumber(ui and ui.battle and ui.battle.allySize32) or 64
	local unitFocus = ui and ui.tutorial and ui.tutorial.unitFocus or {}
	local padX = tonumber(unitFocus.padX) or 8
	local padY = tonumber(unitFocus.padY) or 6
	local v3 = math.floor(v2.x - allySize32 * 0.5 - padX + 0.5)
	local v4 = math.floor(v2.y - allySize32 * 0.5 - padY + 0.5)
	local v5 = math.floor(allySize32 + padX * 2 + 0.5)
	local v6 = math.floor(allySize32 + padY * 2 + 0.5)

	love.graphics.setColor(1, 1, 1, 1)
	love.graphics.rectangle("fill", v3, v4, v5, v6)
end

local function fn43(ui)
	local okImprint, Imprint = pcall(require, "src.ui.imprint")
	local panelRect = okImprint and Imprint and Imprint._panelRect

	if panelRect and panelRect.w and panelRect.h then
		love.graphics.setColor(1, 1, 1, 1)
		love.graphics.rectangle("fill", math.floor(panelRect.x + 0.5), math.floor(panelRect.y + 0.5), math.floor(panelRect.w + 0.5), math.floor(panelRect.h + 0.5))

		return
	else
		return
	end

	local v1 = ui and ui.virtual and ui.virtual.W or 640
	local v2 = ui and ui.virtual and ui.virtual.H or 360
	local imprintPanel = ui and ui.imprintPanel or {}
	local scale = tonumber(ui and ui.scale) or 1
	local slotBg = imprintPanel.slotBg or {}
	local tutorialFocusPad = tonumber(imprintPanel.tutorialFocusPad) or 6 * scale
	local v3 = (tonumber(imprintPanel.slotX) or 15) * scale
	local v4 = (tonumber(imprintPanel.slotY) or 96) * scale
	local offsetX = tonumber(slotBg.offsetX) or 0
	local offsetY = tonumber(slotBg.offsetY) or 0
	local v5 = (tonumber(imprintPanel.slotW) or 180) * scale
	local tutorialFocusSlotH = tonumber(imprintPanel.tutorialFocusSlotH) or 40
	local tutorialFocusRows = tonumber(imprintPanel.tutorialFocusRows) or 5
	local slotGap = tonumber(imprintPanel.slotGap) or -1
	local v6 = tutorialFocusSlotH * tutorialFocusRows + slotGap * math.max(0, tutorialFocusRows - 1)
	local tutorialFocusX = tonumber(imprintPanel.tutorialFocusX) or v3 + offsetX - tutorialFocusPad
	local tutorialFocusY = tonumber(imprintPanel.tutorialFocusY) or v4 + offsetY - tutorialFocusPad
	local tutorialFocusW = tonumber(imprintPanel.tutorialFocusW) or v5 + tutorialFocusPad * 2
	local tutorialFocusH = tonumber(imprintPanel.tutorialFocusH) or v6 + tutorialFocusPad * 2
	local v7 = math.max(0, math.min(v1, tutorialFocusX))
	local v8 = math.max(0, math.min(v2, tutorialFocusY))
	local v9 = math.max(0, math.min(v1 - v7, tutorialFocusW))
	local v10 = math.max(0, math.min(v2 - v8, tutorialFocusH))

	love.graphics.setColor(1, 1, 1, 1)
	love.graphics.rectangle("fill", math.floor(v7 + 0.5), math.floor(v8 + 0.5), math.floor(v9 + 0.5), math.floor(v10 + 0.5))
end

local function fn44(ui, a1)
	local gBattlefield = rawget(_G, "battlefield")
	local gLoadedAssets = rawget(_G, "loadedAssets")
	local right = a1 and a1.right
	local waveTimer = gBattlefield and gBattlefield.waveTimer

	if not gBattlefield or not gLoadedAssets or not gLoadedAssets.ui or not right or not waveTimer then
		return nil
	end

	local battleReadyClosed = ((waveTimer.t or 0) >= (waveTimer.dur or 0) or waveTimer.state == "fading") and (gLoadedAssets.ui.battleReadyOpen or gLoadedAssets.ui.battleReadyClosed) or gLoadedAssets.ui.battleReadyClosed or gLoadedAssets.ui.battleReadyOpen

	if not battleReadyClosed then
		return nil
	end

	local v1 = 32
	local allySize32 = tonumber(ui and ui.battle and ui.battle.allySize32) or 64
	local MiniSpearMan = gLoadedAssets.units and (gLoadedAssets.units.MiniSwordMan or gLoadedAssets.units.MiniArcherMan or gLoadedAssets.units.MiniSpearMan)
	local scale = allySize32 / math.max(1, MiniSpearMan and MiniSpearMan.frameW or v1)
	local readyIcon = ui and ui.battle and ui.battle.readyIcon or {}
	local scale2 = ui and ui.scale or 1
	local padX = math.floor((readyIcon.padX ~= nil and readyIcon.padX or 8) * scale2)
	local padY = math.floor((readyIcon.padY ~= nil and readyIcon.padY or 12) * scale2)
	local weight = math.floor(battleReadyClosed:getWidth() * scale + 0.5)
	local v2 = math.floor(battleReadyClosed:getHeight() * scale + 0.5)
	local v3 = math.floor(right.x + right.w - weight - padX + 0.5)
	local gRender2 = rawget(_G, "Render2")

	if gRender2 and gRender2.battleReadyShiftX then
		v3 = v3 + gRender2.battleReadyShiftX(ui, gLoadedAssets, v3 + weight)
	end

	local v4

	if (readyIcon.anchor or "bottom-right") ~= "bottom-right" then
		v4 = math.floor(right.y + math.max(0, math.floor(right.h * 0.12)) + 0.5)
	else
		v4 = math.floor(right.y + right.h - v2 - padY + 0.5)
	end

	return {
		icon = battleReadyClosed,
		x = v3,
		y = v4,
		w = weight,
		h = v2,
		scale = scale
	}
end

function M.hitTestBattleReady(ui, a1, a2, a3)
	if not M.isBattleReadyStep() then
		return false
	end

	local v1 = fn44(ui, a1)

	if not v1 then
		return false
	end

	local v2 = 5

	return a2 >= v1.x - v2 and a2 <= v1.x + v1.w + v2 and a3 >= v1.y - v2 and a3 <= v1.y + v1.h + v2
end

function M.onBattleStarted(self)
	if not M.isBattleReadyStep() then
		return false
	end

	s1.step = STEP_BATTLE_FREE
	s1.stepT = 0
	s1.stepElapsed = 0

	local gSlot = rawget(_G, "slot")

	if gSlot then
		gSlot._tutorialSpin = false
		gSlot.stopTimes = nil

		if gSlot._coreSpinMods then
			gSlot._coreSpinMods.forceCells = nil
		end
	end

	if self then
		self._tutorialBlockNonSlot = false
		self._tutorialAllowReadyIcon = false
		self._tutorialAllowUnitInteraction = false
		self._tutorialCursorX = nil
		self._tutorialCursorY = nil
	end

	return true
end

local function fn45(ui, a1)
	local v1 = fn44(ui, a1)

	if not v1 then
		return
	end

	local readyFocus = ui and ui.tutorial and ui.tutorial.readyFocus or {}
	local padX = tonumber(readyFocus.padX) or 6
	local padY = tonumber(readyFocus.padY) or 6

	love.graphics.setColor(1, 1, 1, 1)
	love.graphics.rectangle("fill", math.floor(v1.x - padX + 0.5), math.floor(v1.y - padY + 0.5), math.floor(v1.w + padX * 2 + 0.5), math.floor(v1.h + padY * 2 + 0.5))
end

local function fn46(ui, a1)
	local nudgeBtns = a1 and a1.nudgeBtns and a1.nudgeBtns[2]

	if not nudgeBtns then
		return
	end

	local v1 = 5

	love.graphics.setColor(1, 1, 1, 1)
	love.graphics.rectangle("fill", nudgeBtns.x - v1, nudgeBtns.y - v1, nudgeBtns.w + v1 * 2, nudgeBtns.h + v1 * 2)
end

local function fn47(ui)
	local tutorialFiremanRect = ui and ui._tutorialFiremanRect

	if not tutorialFiremanRect then
		return
	end

	local firemanFocus = ui and ui.tutorial and ui.tutorial.firemanFocus or {}
	local pad = tonumber(firemanFocus.pad) or 6
	local offsetY = tonumber(firemanFocus.offsetY) or 0

	love.graphics.setColor(1, 1, 1, 1)
	love.graphics.rectangle("fill", tutorialFiremanRect.x - pad, tutorialFiremanRect.y - pad + offsetY, tutorialFiremanRect.w + pad * 2, tutorialFiremanRect.h + pad * 2)
end

local function fn48(ui)
	local maxUnit = ui and ui.maxUnit or {}
	local v1 = tonumber(maxUnit.x) or 369
	local v2 = tonumber(maxUnit.y) or 9
	local tutorialFocusW = tonumber(maxUnit.tutorialFocusW) or tonumber(maxUnit.focusW) or 44
	local tutorialFocusH = tonumber(maxUnit.tutorialFocusH) or tonumber(maxUnit.focusH) or 22
	local tutorialFocusX = tonumber(maxUnit.tutorialFocusX)

	if not tutorialFocusX then
		local align = maxUnit.align or "right"

		if align == "right" then
			tutorialFocusX = v1 - tutorialFocusW - 4
		elseif align == "center" then
			tutorialFocusX = v1 - tutorialFocusW * 0.5
		else
			tutorialFocusX = v1 - 4
		end
	end

	local tutorialFocusOffsetX = tonumber(maxUnit.tutorialFocusOffsetX) or 8
	local tutorialFocusOffsetY = tonumber(maxUnit.tutorialFocusOffsetY) or -5

	return {
		x = math.floor(tutorialFocusX + tutorialFocusOffsetX + 0.5),
		y = math.floor(v2 + tutorialFocusOffsetY + 0.5),
		w = math.floor(tutorialFocusW + 0.5),
		h = math.floor(tutorialFocusH + 0.5)
	}
end

local function fn49(ui)
	local v1 = fn48(ui)

	love.graphics.setColor(1, 1, 1, 1)
	love.graphics.rectangle("fill", v1.x, v1.y, v1.w, v1.h)
end

local function fn50(ui, a1)
	local right = a1 and a1.right
	local shop = ui and ui.battlefieldSections and ui.battlefieldSections.shop

	if not right or not shop then
		return nil
	end

	local scale = tonumber(shop.scale) or 1
	local shopMode = ui and ui._shopMode and 376 or tonumber(shop.x) or 382
	local v1 = right.x + shopMode

	if shop.anchor == "right" then
		v1 = right.x + right.w + (tonumber(shop.x) or 0)
	end

	local v2 = right.y + (tonumber(shop.y) or 0)
	local focusW = tonumber(shop.focusW) or 40 * scale
	local focusH = tonumber(shop.focusH) or 32 * scale

	return {
		x = v1,
		y = v2,
		w = focusW,
		h = focusH
	}
end

local function fn51(ui, a1)
	local v1 = fn50(ui, a1)

	s1.shopFocusRect = v1

	if not v1 then
		return
	end

	love.graphics.setColor(1, 1, 1, 1)
	love.graphics.rectangle("fill", math.floor(v1.x - 6 + 0.5), math.floor(v1.y - 6 + 0.5), math.floor(v1.w + 12 + 0.5), math.floor(v1.h + 12 + 0.5))
end

local function fn52(ui)
	local jungsuDisplay = ui and ui.jungsuDisplay or {}
	local v1 = tonumber(jungsuDisplay.x) or 400
	local v2 = tonumber(jungsuDisplay.y) or 10

	return {
		w = 44,
		h = 23,
		x = v1 - 22,
		y = v2 - 6
	}
end

local function fn53(ui)
	local tutorialShopOfferRects = ui and ui._tutorialShopOfferRects

	return tutorialShopOfferRects and tutorialShopOfferRects[s1.shopTargetIndex or 1] or nil
end

local function fn54(ui)
	return ui and ui._tutorialPurchasedItemRect or nil
end

local function fn55(ui, a1)
	local right = a1 and a1.right
	local battlefield = ui and ui.battlefieldSections and ui.battlefieldSections.battlefield

	if not right or not battlefield then
		return nil
	end

	local scale = tonumber(battlefield.scale) or 1

	return {
		x = right.x + (ui and ui._shopMode and 382 or tonumber(battlefield.x) or 376),
		y = right.y + (tonumber(battlefield.y) or 230),
		w = (tonumber(battlefield.focusW) or 40) * scale,
		h = (tonumber(battlefield.focusH) or 32) * scale
	}
end

local function fn56(rect, a1)
	if not rect then
		return
	end

	a1 = tonumber(a1) or 6

	love.graphics.setColor(1, 1, 1, 1)
	love.graphics.rectangle("fill", math.floor(rect.x - a1 + 0.5), math.floor(rect.y - a1 + 0.5), math.floor(rect.w + a1 * 2 + 0.5), math.floor(rect.h + a1 * 2 + 0.5))
end

function M.hitTestBattlefieldReturn(ui, a1, a2, a3)
	if not M.isShopReturnStep() then
		return false
	end

	local v1 = fn55(ui, a1)
	local v2 = 7

	return v1 and a2 >= v1.x - v2 and a2 <= v1.x + v1.w + v2 and a3 >= v1.y - v2 and a3 <= v1.y + v1.h + v2 or false
end

function M.hitTestShopIntro(a1, a2, a3, a4)
	if not M.isShopIntroStep() then
		return false
	end

	local v1 = fn50(a1, a2)

	if not v1 then
		return false
	end

	local v2 = 8

	return a3 >= v1.x - v2 and a3 <= v1.x + v1.w + v2 and a4 >= v1.y - v2 and a4 <= v1.y + v1.h + v2
end

local function fn57(a1, a2, a3)
	local gBattlefield = rawget(_G, "battlefield")
	local classSelect = gBattlefield and gBattlefield.classSelect
	local right = a2 and a2.right
	local tutorialCardRects = classSelect and classSelect._tutorialCardRects

	if not tutorialCardRects and right then
		local v1 = 2
		local weight = math.floor(math.min(180, right.w * 0.28))
		local v2 = math.floor(math.min(320, right.h * 0.8))
		local v3 = math.floor(weight * (a1 and a1.classCard and a1.classCard.gapMul or 0.2))
		local v4 = weight * v1 + v3
		local v5 = right.x + math.floor((right.w - v4) / 2)
		local v6 = right.y + math.floor((right.h - v2) / 2)

		tutorialCardRects = {
			{
				x = v5,
				y = v6,
				w = weight,
				h = v2
			},
			{
				x = v5 + weight + v3,
				y = v6,
				w = weight,
				h = v2
			}
		}
	end

	if not tutorialCardRects then
		return
	end

	love.graphics.setColor(1, 1, 1, 1)

	for i = 1, 2 do
		local v7 = a3 == "skill" and classSelect and classSelect._tutorialSkillRects and classSelect._tutorialSkillRects[i] or tutorialCardRects[i]

		if v7 then
			local v8 = a3 == "skill" and 5 or 8

			love.graphics.rectangle("fill", math.floor(v7.x - v8 + 0.5), math.floor(v7.y - v8 + 0.5), math.floor(v7.w + v8 * 2 + 0.5), math.floor(v7.h + v8 * 2 + 0.5))
		end
	end
end

local function fn58(ui)
	local coreCounterFocus = ui and ui.tutorial and ui.tutorial.coreCounterFocus or {}
	local scrollIntroAnim = ui and ui.scrollIntroAnim or {}
	local gScrollIntroAnim = rawget(_G, "scrollIntroAnim")
	local scale = tonumber(scrollIntroAnim.scale) or 2
	local v1 = 21 * scale
	local v2 = 20 * scale
	local v3 = tonumber(coreCounterFocus.x)
	local v4 = tonumber(coreCounterFocus.y)

	v3 = v3 or tonumber(scrollIntroAnim.x) or 167
	v4 = v4 or (tonumber(scrollIntroAnim.y) or -16) + (gScrollIntroAnim and tonumber(gScrollIntroAnim.slideY) or 0)

	local v5 = tonumber(coreCounterFocus.w) or v1
	local v6 = tonumber(coreCounterFocus.h) or v2

	return {
		x = math.floor(v3 + 0.5),
		y = math.floor(v4 + 0.5),
		w = math.floor(v5 + 0.5),
		h = math.floor(v6 + 0.5)
	}
end

local function fn59(ui)
	local v1 = fn58(ui)
	local coreCounterFocus = ui and ui.tutorial and ui.tutorial.coreCounterFocus or {}
	local pad = tonumber(coreCounterFocus.pad) or 3

	love.graphics.setColor(1, 1, 1, 1)
	love.graphics.rectangle("fill", v1.x - pad, v1.y - pad, v1.w + pad * 2, v1.h + pad * 2)
end

local function fn60(ui, font, a1, a2, a3, a4, a5)
	local lineGap = tonumber(a4.lineGap) or 16
	local padX = tonumber(a4.padX) or 12
	local padY = tonumber(a4.padY) or 12
	local iconScale = tonumber(a4.iconScale) or 1
	local iconOffsetY = tonumber(a4.iconOffsetY) or 0
	local numberColor = a4.numberColor or ui and ui.tutorial and ui.tutorial.numberColor
	local getHeight = font and font.getHeight and font:getHeight() or 12
	local v1 = 0

	for i, item in ipairs(a1) do
		v1 = math.max(v1, fn34(font, item, iconScale))
	end

	local v2 = getHeight + lineGap * (#a1 - 1)
	local minW = math.max(tonumber(a4.minW) or 0, math.floor(v1 + padX * 2 + 0.5))
	local minH = math.max(tonumber(a4.minH) or 0, math.floor(v2 + padY * 2 + 0.5))

	if tonumber(a4.w) and a4.autoSize == false then
		minW = tonumber(a4.w)
	end

	if tonumber(a4.h) and a4.autoSize == false then
		minH = tonumber(a4.h)
	end

	fn32(ui, a2, a3, minW, minH, a5)

	local v3 = a2 + padX + (tonumber(a4.textOffsetX) or 0)
	local v4 = a3 + math.floor((minH - v2) * 0.5 + 0.5) + (tonumber(a4.textOffsetY) or 0)
	local v5 = {
		0.9254901960784314,
		0.8980392156862745,
		0.8549019607843137,
		a5
	}

	for j, item2 in ipairs(a1) do
		fn35(font, item2, v3, v4 + lineGap * (j - 1), v5, a5, iconScale, iconOffsetY, numberColor)
	end

	return minW, minH
end

local function fn61(font, a1, a2)
	local lineGap = tonumber(a2.lineGap) or 16
	local padX = tonumber(a2.padX) or 12
	local padY = tonumber(a2.padY) or 12
	local iconScale = tonumber(a2.iconScale) or 1
	local getHeight = font and font.getHeight and font:getHeight() or 12
	local v1 = 0

	for i, item in ipairs(a1) do
		v1 = math.max(v1, fn34(font, item, iconScale))
	end

	local v2 = getHeight + lineGap * (#a1 - 1)
	local minW = math.max(tonumber(a2.minW) or 0, math.floor(v1 + padX * 2 + 0.5))
	local minH = math.max(tonumber(a2.minH) or 0, math.floor(v2 + padY * 2 + 0.5))

	if tonumber(a2.w) and a2.autoSize == false then
		minW = tonumber(a2.w)
	end

	if tonumber(a2.h) and a2.autoSize == false then
		minH = tonumber(a2.h)
	end

	return minW, minH
end

function s18(a1)
	local gBattlefield = rawget(_G, "battlefield")

	return gBattlefield and (gBattlefield.imprintModal and gBattlefield.imprintModal.active or gBattlefield.classSelect or gBattlefield.awakeningModal) or a1 and a1._coreSelect and a1._coreSelect.active or false
end

local function fn62(ui, a1)
	local step = s1.step

	if step == STEP_ARCHER_WIN or step == STEP_WARRIOR_WIN or step == STEP_UNIT_HOVER or step == STEP_POST_CORE_ARCHER_WIN or step == STEP_PROMOTED_ARCHER then
		return function()
			fn42(ui)
		end
	elseif step == STEP_BATTLE_READY then
		return function()
			fn45(ui, a1)
		end
	elseif step == STEP_POSITION or step == STEP_ABSORB_DRAG or step == STEP_FREE_ABSORB or step == STEP_IMPRINT_INSPECT or step == STEP_TRAIT_INSPECT or step == STEP_FINAL_READY or step == STEP_WAVE_TYPES or step == STEP_TUTORIAL_COMPLETE then
		return function()
			local right = a1 and a1.right

			if right then
				love.graphics.rectangle("fill", right.x, right.y, right.w, right.h)
			end

			if step == STEP_FREE_ABSORB then
				fn43(ui)
			end

			if step == STEP_FINAL_READY then
				fn45(ui, a1)
			end
		end
	elseif step == STEP_NUDGE_ACTION then
		return function()
			fn46(ui, a1)
		end
	elseif step == STEP_ABSORB_BUTTON or step == STEP_FREE_ABSORB_BUTTON then
		return function()
			fn47(ui)
		end
	elseif step == STEP_CORE_COUNTER then
		return function()
			fn59(ui)
		end
	elseif step == STEP_MAX_UNIT_NOTICE then
		return function()
			fn49(ui)
		end
	elseif step == STEP_SHOP_INTRO then
		return function()
			fn51(ui, a1)
		end
	elseif step == STEP_SHOP_CURRENCY then
		return function()
			fn56(fn52(ui), 5)
		end
	elseif step == STEP_SHOP_BUY then
		return function()
			fn56(fn53(ui), 6)
		end
	elseif step == STEP_SHOP_ITEM_BOUGHT then
		return function()
			fn56(fn54(ui), 6)
		end
	elseif step == STEP_SHOP_RETURN then
		return function()
			fn56(fn55(ui, a1), 6)
		end
	end

	return function()
		if step == STEP_SLOT or step == STEP_GOLD or step == STEP_SECOND_SPIN or step == STEP_SECOND_SPINNING or step == STEP_REWARD_SPIN or step == STEP_REWARD_SPINNING or step == STEP_MORE_SPIN or step == STEP_MORE_SPINNING or step == STEP_NUDGE_MISS or step == STEP_NUDGE_WIN or step == STEP_CORE_SPIN or step == STEP_CORE_SPINNING or step == STEP_POST_CORE_SLOT or step == STEP_POST_CORE_SPINNING or step == STEP_POST_CORE_SECOND_SPIN or step == STEP_POST_CORE_SECOND_SPINNING or step == STEP_SLOT_BROKEN then
			fn39(ui, a1)
		end

		if step == STEP_GOLD or step == STEP_WAVE_REWARD then
			fn40(ui)
		end
	end
end

local function fn63()
	local loaded = package.loaded["src.ui.imprint"]
	local panelRect = loaded and loaded._panelRect
	local now = love.timer and love.timer.getTime and love.timer.getTime() or 0

	if panelRect and panelRect.drawnAt and now - panelRect.drawnAt <= 0.25 and (panelRect.x or -1) >= 0 then
		return panelRect, loaded
	end

	return nil
end

local function fn64(a1, a2, a3, a4)
	local lg = love.graphics
	local right = a1 and a1.right
	local v1, v2 = fn63()

	lg.stencil(function()
		if right then
			lg.rectangle("fill", right.x, right.y, right.w, right.h)
		end

		if v1 then
			lg.rectangle("fill", v1.x, v1.y, v1.w, v1.h)
		end
	end, "replace", v1 and 2 or 1)

	if v1 then
		local padOptionRects = v2._padOptionRects

		lg.stencil(function()
			if padOptionRects and padOptionRects[1] then
				for i, padOptionRect in ipairs(padOptionRects) do
					lg.rectangle("fill", padOptionRect.x - 3, padOptionRect.y - 3, padOptionRect.w + 6, padOptionRect.h + 6)
				end
			else
				lg.rectangle("fill", v1.x, v1.y, v1.w, v1.h)
			end
		end, "replace", 1, true)
	end

	lg.setStencilTest("equal", 0)
	lg.setColor(0, 0, 0, 0.65)
	lg.rectangle("fill", 0, 0, a2, a3)

	if v1 then
		lg.setStencilTest("equal", 2)
		lg.setColor(0, 0, 0, 0.65 * a4)
		lg.rectangle("fill", 0, 0, a2, a3)
	end

	lg.setStencilTest()
end

local function fn65(ui, a1, a2, a3, a4)
	local step = s1.step

	if step == STEP_CORE_SELECT or step == STEP_CLASS_PROMOTION or step == STEP_CLASS_SKILL_HOVER or step == STEP_CLASS_CHOOSE or step == STEP_ABSORB_MODAL then
		return
	end

	if s1.boardGrey then
		return
	end

	if step == STEP_TRAIT_INSPECT then
		return fn64(a1, a2, a3, a4)
	end

	local lg = love.graphics
	local v1 = fn62(ui, a1)

	lg.stencil(v1, "replace", 1)
	lg.setStencilTest("equal", 0)

	if step ~= STEP_POSITION and step ~= STEP_ABSORB_DRAG and step ~= STEP_FREE_ABSORB and step ~= STEP_IMPRINT_INSPECT and step ~= STEP_FINAL_READY then
		lg.setColor(0, 0, 0, 0.65 * a4)
		lg.rectangle("fill", 0, 0, a2, a3)
	else
		lg.setColor(0, 0, 0, 0.65)
		lg.rectangle("fill", 0, 0, a2, a3)
		lg.setStencilTest("equal", 1)
		lg.setColor(0, 0, 0, 0.65 * (1 - a4))
		lg.rectangle("fill", 0, 0, a2, a3)
	end

	lg.setStencilTest()
end

local function fn66(ui, a1)
	fn6()

	local font = ui and ui.restartConfirm and ui.restartConfirm.font or ui and ui.coreMessage and ui.coreMessage.font or ui and ui.font or s2 or love.graphics.getFont()

	if font and font.setFilter then
		font:setFilter("nearest", "nearest")
	end

	local v1 = ui and ui.virtual and ui.virtual.W or 640
	local v5 = ui and ui.virtual and ui.virtual.H or 360
	local v6 = fn29(s1.stepT or 0)
	local v7 = v6
	local v8 = fn37(ui, a1)

	fn65(ui, a1, v1, v5, v6)

	if s1.step == STEP_ABSORB_MODAL then
		return
	end

	local slotTip = ui and ui.tutorial and ui.tutorial.slotTip or {}
	local unitNameColor = ui and ui.tutorial and ui.tutorial.unitNameColor or {
		1,
		0.82,
		0.36
	}
	local absorbColor = ui and ui.tutorial and ui.tutorial.absorbColor or {
		0.78,
		0.63,
		0.9
	}

	if s1.step == STEP_CORE_SELECT then
		local coreSelect = ui and ui._coreSelect

		if not (coreSelect and coreSelect.left and coreSelect.left.done and coreSelect.mid and coreSelect.mid.done and coreSelect.right and coreSelect.right.done) then
			return
		end

		if s1.coreSelectTipReady ~= true then
			s1.coreSelectTipReady = true
			s1.stepT = 0
			s1.stepElapsed = 0
		end
	end

	local v9

	if s1.step == STEP_GOLD then
		v9 = {
			{
				{
					text = fn2("slot_cost_prefix")
				},
				{
					icon = "gold"
				},
				{
					text = fn2("slot_cost_suffix")
				}
			}
		}
	elseif s1.step == STEP_ARCHER_WIN then
		v9 = {
			{
				{
					text = fn2("good_prefix")
				},
				{
					text = fn2("unit_archer"),
					color = unitNameColor
				},
				{
					text = fn2("archer_summoned_suffix")
				}
			}
		}
	elseif s1.step == STEP_SECOND_SPIN or s1.step == STEP_SECOND_SPINNING then
		v9 = {
			fn2("second_spin")
		}
	elseif s1.step == STEP_WARRIOR_WIN then
		v9 = {
			{
				{
					text = fn2("this_time_prefix")
				},
				{
					text = fn2("unit_warrior"),
					color = unitNameColor
				},
				{
					text = fn2("warrior_summoned_suffix")
				}
			}
		}
	elseif s1.step == STEP_UNIT_HOVER then
		v9 = {
			fn2("unit_hover_1"),
			fn2("unit_hover_2")
		}
	elseif s1.step == STEP_POSITION then
		v9 = {
			fn2("position_1"),
			{
				{
					text = fn2("mouse_prefix")
				},
				{
					icon = "mouseLeft"
				},
				{
					text = fn2("position_drag_suffix")
				}
			},
			{
				{
					text = fn2("unit_warrior"),
					color = unitNameColor
				},
				{
					text = fn2("warrior_front_suffix")
				},
				{
					text = " "
				},
				{
					text = fn2("unit_archer"),
					color = unitNameColor
				},
				{
					text = fn2("archer_back_suffix")
				}
			}
		}
	elseif s1.step == STEP_WAVE_REWARD then
		v9 = {
			{
				{
					text = fn2("wave_reward_prefix")
				},
				{
					icon = "gold"
				},
				{
					text = fn2("wave_reward_suffix")
				}
			}
		}
	elseif s1.step == STEP_REWARD_SPIN or s1.step == STEP_REWARD_SPINNING then
		v9 = {
			{
				{
					text = fn2("reward_spin_prefix")
				},
				{
					icon = "gold"
				},
				{
					text = fn2("reward_spin_suffix")
				}
			}
		}
	elseif s1.step == STEP_MORE_SPIN or s1.step == STEP_MORE_SPINNING then
		if s1.step == STEP_MORE_SPINNING and s1.nudgePressed then
			v9 = {
				fn2("nudge_win_1"),
				fn2("nudge_win_2")
			}
		else
			v9 = {
				fn2("more_spin_1"),
				fn2("more_spin_2")
			}
		end
	elseif s1.step == STEP_NUDGE_MISS then
		v9 = {
			fn2("nudge_miss_1"),
			fn2("nudge_miss_2")
		}
	elseif s1.step == STEP_NUDGE_ACTION then
		if s1.nudgePressed then
			v9 = {
				fn2("nudge_win_1"),
				fn2("nudge_win_2")
			}
		else
			v9 = {
				fn2("nudge_action")
			}
		end
	elseif s1.step == STEP_NUDGE_WIN then
		v9 = {
			fn2("nudge_win_1"),
			fn2("nudge_win_2")
		}
	elseif s1.step == STEP_ABSORB_BUTTON then
		v9 = {
			{
				{
					text = fn2("absorb_intro_prefix")
				},
				{
					text = fn2("absorb_word"),
					color = absorbColor
				},
				{
					text = fn2("absorb_intro_suffix")
				}
			},
			{
				{
					text = fn2("absorb_word"),
					color = absorbColor
				},
				{
					text = fn2("absorb_button_suffix")
				}
			}
		}
	elseif s1.step == STEP_ABSORB_DRAG then
		v9 = {
			{
				{
					text = fn2("unit_spearman"),
					color = unitNameColor
				},
				{
					text = fn2("object_particle")
				},
				{
					text = fn2("unit_archer"),
					color = unitNameColor
				},
				{
					text = fn2("absorb_drag_middle")
				},
				{
					text = fn2("absorb_word"),
					color = absorbColor
				},
				{
					text = fn2("try_suffix")
				}
			}
		}
	elseif s1.step == STEP_IMPRINT_INSPECT then
		v9 = {
			{
				{
					text = fn2("unit_archer"),
					color = unitNameColor
				},
				{
					text = fn2("subject_particle_space")
				},
				{
					text = fn2("absorb_word"),
					color = absorbColor
				},
				{
					text = fn2("imprint_inspect_1_suffix")
				}
			},
			{
				{
					text = fn2("mouse_prefix")
				},
				{
					icon = inspectMouseIcon
				},
				{
					text = fn2("with_particle")
				},
				{
					text = fn2("unit_archer"),
					color = unitNameColor
				},
				{
					text = fn2("imprint_inspect_2_suffix")
				}
			}
		}
	elseif s1.step == STEP_TRAIT_INSPECT then
		local traitColor = ui and ui.tutorial and ui.tutorial.traitColor or {
			0.62,
			0.86,
			0.66
		}
		local v10 = fn63() ~= nil

		v9 = {
			{
				{
					text = fn2("trait_1_prefix")
				},
				{
					text = fn2("trait_word"),
					color = traitColor
				},
				{
					text = fn2("trait_1_suffix")
				}
			}
		}

		if v10 then
			v9[2] = fn2("trait_2")
		else
			v9[2] = {
				{
					text = fn2("mouse_prefix")
				},
				{
					icon = inspectMouseIcon
				},
				{
					text = fn2("with_particle")
				},
				{
					text = fn2("unit_archer"),
					color = unitNameColor
				},
				{
					text = fn2("trait_reopen_suffix")
				}
			}
		end
	elseif s1.step == STEP_FINAL_READY then
		v9 = {
			fn2("final_ready")
		}
	elseif s1.step == STEP_CORE_COUNTER then
		v9 = {
			fn2("core_counter_1"),
			fn2("core_counter_2")
		}
	elseif s1.step == STEP_CORE_SPIN or s1.step == STEP_CORE_SPINNING then
		v9 = {
			fn2("core_spin")
		}
	elseif s1.step == STEP_CORE_SELECT then
		v9 = {
			fn2("core_select_1"),
			fn2("core_select_2")
		}
	elseif s1.step == STEP_POST_CORE_SLOT or s1.step == STEP_POST_CORE_SPINNING then
		v9 = {
			fn2("post_core_spin")
		}
	elseif s1.step == STEP_POST_CORE_ARCHER_WIN then
		v9 = {
			{
				{
					text = fn2("unit_archer"),
					color = unitNameColor
				},
				{
					text = fn2("archer_summoned_suffix")
				}
			}
		}
	elseif s1.step == STEP_POST_CORE_SECOND_SPIN or s1.step == STEP_POST_CORE_SECOND_SPINNING then
		v9 = {
			fn2("one_more_spin")
		}
	elseif s1.step == STEP_SLOT_BROKEN then
		v9 = {
			fn2("slot_broken")
		}
	elseif s1.step == STEP_MAX_UNIT_NOTICE then
		v9 = {
			fn2("max_unit_notice")
		}
	elseif s1.step == STEP_FREE_ABSORB_BUTTON then
		v9 = {
			{
				{
					text = fn2("absorb_word"),
					color = absorbColor
				},
				{
					text = fn2("free_absorb_button_suffix")
				}
			}
		}
	elseif s1.step == STEP_FREE_ABSORB then
		v9 = {
			{
				{
					text = fn2("freely_prefix")
				},
				{
					text = fn2("absorb_word"),
					color = absorbColor
				},
				{
					text = fn2("through_particle")
				},
				{
					text = fn2("unit_archer"),
					color = unitNameColor
				},
				{
					text = fn2("free_absorb_suffix")
				}
			}
		}
	elseif s1.step == STEP_CLASS_PROMOTION then
		v9 = {
			{
				{
					text = fn2("class_promotion_prefix")
				},
				{
					text = fn2("unit_archer"),
					color = unitNameColor
				},
				{
					text = fn2("class_promotion_middle")
				}
			},
			fn2("class_promotion_2")
		}
	elseif s1.step == STEP_CLASS_SKILL_HOVER then
		v9 = {
			fn2("class_skill_1"),
			fn2("class_skill_2")
		}
	elseif s1.step == STEP_CLASS_CHOOSE then
		v9 = {
			fn2("class_choose")
		}
	elseif s1.step == STEP_PROMOTED_ARCHER then
		v9 = {
			{
				{
					text = fn2("unit_archer"),
					color = unitNameColor
				},
				{
					text = fn2("promoted_archer_suffix")
				}
			},
			{
				{
					text = fn2("new_class_prefix")
				},
				{
					text = tostring(s1.promotedName or fn2("new_unit_fallback")),
					color = unitNameColor
				},
				{
					text = fn2("new_class_suffix")
				}
			}
		}
	elseif s1.step == STEP_SHOP_INTRO then
		v9 = {
			fn2("shop_intro")
		}
	elseif s1.step == STEP_SHOP_CURRENCY then
		v9 = {
			fn2("shop_currency_1"),
			fn2("shop_currency_2")
		}
	elseif s1.step == STEP_SHOP_BUY then
		v9 = {
			{
				{
					text = fn2("shop_buy_prefix")
				},
				{
					text = fn2("item_sturdy_fist"),
					color = unitNameColor
				},
				{
					text = fn2("shop_buy_suffix")
				}
			}
		}
	elseif s1.step == STEP_SHOP_ITEM_BOUGHT then
		v9 = {
			fn2("shop_item_bought")
		}
	elseif s1.step == STEP_SHOP_RETURN then
		v9 = {
			fn2("shop_return")
		}
	elseif s1.step == STEP_WAVE_TYPES then
		v9 = {
			{
				{
					text = fn2("wave_types_prefix")
				},
				{
					icon = "judgement"
				},
				{
					text = fn2("judgement_wave_suffix")
				}
			},
			{
				{
					icon = "boss"
				},
				{
					text = fn2("boss_wave_suffix")
				}
			},
			fn2("wave_types_3"),
			fn2("wave_types_4")
		}
	elseif s1.step == STEP_TUTORIAL_COMPLETE then
		v9 = {
			fn2("complete_1"),
			fn2("complete_2")
		}
	elseif s1.step == STEP_BATTLE_READY then
		v9 = {
			fn2("battle_ready_1"),
			fn2("battle_ready_2")
		}
	else
		v9 = {
			fn2("slot_intro_1"),
			fn2("slot_intro_2"),
			fn2("slot_intro_3")
		}
	end

	local slotPanel = a1 and a1.slotPanel
	local slotFocus = ui and ui.tutorial and ui.tutorial.slotFocus or {}
	local v11 = slotPanel and slotPanel.x + (tonumber(slotFocus.offsetX) or -20) or v8.x
	local v12 = slotPanel and slotPanel.y + (tonumber(slotFocus.offsetY) or -24) or v8.y
	local v13 = v11 + (slotPanel and slotPanel.w + (tonumber(slotFocus.extraW) or 64) or v8.w) + (tonumber(slotTip.gapX) or 14)
	local v14 = v12 + (tonumber(slotTip.offsetY) or 24)

	if s1.step == STEP_ARCHER_WIN or s1.step == STEP_WARRIOR_WIN or s1.step == STEP_UNIT_HOVER or s1.step == STEP_POST_CORE_ARCHER_WIN or s1.step == STEP_PROMOTED_ARCHER then
		local winTip = ui and ui.tutorial and ui.tutorial.winTip or {}
		local right = a1 and a1.right or s1.winLayout and s1.winLayout.right

		if right then
			v13 = right.x + (tonumber(winTip.offsetX) or 56)
			v14 = right.y + (tonumber(winTip.offsetY) or 58)
		end
	elseif s1.step == STEP_POSITION then
		local positionTip = ui and ui.tutorial and ui.tutorial.positionTip or {}
		local right2 = a1 and a1.right

		if right2 then
			v13 = right2.x + right2.w * 0.5
			v14 = right2.y + (tonumber(positionTip.topY) or 12)
		end
	elseif s1.step == STEP_NUDGE_ACTION then
		local nudgeBtns = a1 and a1.nudgeBtns and a1.nudgeBtns[2]

		if nudgeBtns then
			v13 = nudgeBtns.x + nudgeBtns.w + 8
			v14 = nudgeBtns.y
		end
	elseif s1.step == STEP_ABSORB_BUTTON or s1.step == STEP_FREE_ABSORB_BUTTON then
		local tutorialFiremanRect = ui and ui._tutorialFiremanRect

		if tutorialFiremanRect then
			v13 = tutorialFiremanRect.x + tutorialFiremanRect.w + 8
			v14 = tutorialFiremanRect.y
		end
	elseif s1.step == STEP_BATTLE_READY then
		local readyTip = ui and ui.tutorial and ui.tutorial.readyTip or {}
		local v15 = fn44(ui, a1)

		if v15 then
			v13 = v15.x + v15.w * 0.5
			v14 = v15.y - (tonumber(readyTip.gapY) or 8)
		end
	end

	local v16 = math.floor((1 - v6) * 8 + 0.5)
	local v17 = v14 + v16
	local v18 = {}

	for k, v in pairs(slotTip) do
		v18[k] = v
	end

	if s1.step == STEP_ARCHER_WIN or s1.step == STEP_WARRIOR_WIN or s1.step == STEP_UNIT_HOVER or s1.step == STEP_POST_CORE_ARCHER_WIN or s1.step == STEP_PROMOTED_ARCHER then
		local winTip2 = ui and ui.tutorial and ui.tutorial.winTip or {}

		for k2, v2 in pairs(winTip2) do
			v18[k2] = v2
		end
	elseif s1.step == STEP_POSITION or s1.step == STEP_ABSORB_DRAG or s1.step == STEP_FREE_ABSORB or s1.step == STEP_IMPRINT_INSPECT or s1.step == STEP_TRAIT_INSPECT or s1.step == STEP_FINAL_READY then
		local positionTip2 = ui and ui.tutorial and ui.tutorial.positionTip or {}

		for k3, v3 in pairs(positionTip2) do
			v18[k3] = v3
		end
	elseif s1.step == STEP_BATTLE_READY then
		local readyTip2 = ui and ui.tutorial and ui.tutorial.readyTip or {}

		for k4, v4 in pairs(readyTip2) do
			v18[k4] = v4
		end
	end

	local v19, v20 = fn61(font, v9, v18)

	if s1.step == STEP_GOLD or s1.step == STEP_WAVE_REWARD then
		local goldFocus = ui and ui.tutorial and ui.tutorial.goldFocus or {}
		local goldTip = ui and ui.tutorial and ui.tutorial.goldTip or {}
		local goldDisplay = ui and ui.goldDisplay or {}
		local v21 = tonumber(goldFocus.w) or 70
		local v22 = tonumber(goldFocus.h) or 22
		local v23 = tonumber(goldFocus.x)
		local v24 = tonumber(goldFocus.y)

		if not v23 then
			local v25 = tonumber(goldDisplay.x) or 288

			v23 = (goldDisplay.align or "right") == "right" and v25 - v21 or v25
		end

		v24 = v24 or (tonumber(goldDisplay.y) or 10) - 6
		v13 = v23 + v21 * 0.5 - v19 * 0.5 + (tonumber(goldTip.offsetX) or 0)
		v17 = v24 + v22 + (tonumber(goldTip.gapY) or 4) + (tonumber(goldTip.offsetY) or 0) + v16
	elseif s1.step == STEP_CORE_COUNTER then
		local v26 = fn58(ui)
		local coreCounterTip = ui and ui.tutorial and ui.tutorial.coreCounterTip or {}

		v13 = v26.x + v26.w * 0.5 - v19 * 0.5 + (tonumber(coreCounterTip.offsetX) or 0)
		v17 = v26.y + v26.h + (tonumber(coreCounterTip.gapY) or 8) + (tonumber(coreCounterTip.offsetY) or 0) + v16
	elseif s1.step == STEP_CORE_SELECT then
		local coreSelectTip = ui and ui.tutorial and ui.tutorial.coreSelectTip or {}

		v13 = v1 * 0.5 - v19 * 0.5 + (tonumber(coreSelectTip.offsetX) or 0)
		v17 = (tonumber(coreSelectTip.y) or 26) + (tonumber(coreSelectTip.offsetY) or 0) + v16
	elseif s1.step == STEP_MAX_UNIT_NOTICE then
		local v27 = fn48(ui)

		v13 = v27.x + v27.w * 0.5 - v19 * 0.5
		v17 = v27.y + v27.h + 8 + v16
	elseif s1.step == STEP_CLASS_PROMOTION or s1.step == STEP_CLASS_SKILL_HOVER or s1.step == STEP_CLASS_CHOOSE then
		local right3 = a1 and a1.right

		if right3 then
			v13 = right3.x + right3.w * 0.5 - v19 * 0.5
			v17 = right3.y + right3.h - v20 - 16 + v16
		end
	elseif s1.step == STEP_SHOP_INTRO then
		local shopFocusRect = s1.shopFocusRect

		if shopFocusRect then
			local shopTip = ui and ui.tutorial and ui.tutorial.shopTip or {}
			local side = shopTip.side or "below"

			if side == "below" then
				v13 = shopFocusRect.x + shopFocusRect.w * 0.5 - v19 * 0.5
				v17 = shopFocusRect.y + shopFocusRect.h + (tonumber(shopTip.gapY) or 8) + (tonumber(shopTip.offsetY) or 0) + v16
			elseif side == "right" then
				v13 = shopFocusRect.x + shopFocusRect.w + (tonumber(shopTip.gapX) or 8)
				v17 = shopFocusRect.y + shopFocusRect.h * 0.5 - v20 * 0.5 + (tonumber(shopTip.offsetY) or 0) + v16
			else
				v13 = shopFocusRect.x - v19 - (tonumber(shopTip.gapX) or 8)
				v17 = shopFocusRect.y + shopFocusRect.h * 0.5 - v20 * 0.5 + (tonumber(shopTip.offsetY) or 0) + v16
			end
		end
	elseif s1.step == STEP_SHOP_CURRENCY then
		local v28 = fn52(ui)

		v13 = v28.x + v28.w * 0.5 - v19 * 0.5
		v17 = v28.y + v28.h + 8 + v16
	elseif s1.step == STEP_SHOP_BUY then
		local v29 = fn53(ui)

		if v29 then
			v13 = v29.x + v29.w * 0.5 - v19 * 0.5
			v17 = v29.y - v20 - 9 + v16
		end
	elseif s1.step == STEP_SHOP_ITEM_BOUGHT then
		local v30 = fn54(ui)

		if v30 then
			v13 = v30.x + v30.w * 0.5 - v19 * 0.5
			v17 = v30.y - v20 - 9 + v16
		end
	elseif s1.step == STEP_SHOP_RETURN then
		local v31 = fn55(ui, a1)

		if v31 then
			v13 = v31.x - v19 - 9
			v17 = v31.y + v31.h * 0.5 - v20 * 0.5 + v16
		end
	elseif s1.step == STEP_WAVE_TYPES then
		local right4 = a1 and a1.right

		if right4 then
			v13 = right4.x + right4.w * 0.5 - v19 * 0.5
			v17 = right4.y + 5 + v16
		end
	elseif s1.step == STEP_TUTORIAL_COMPLETE then
		local right5 = a1 and a1.right

		if right5 then
			v13 = right5.x + right5.w * 0.5 - v19 * 0.5
			v17 = right5.y + 16 + v16
		end
	elseif s1.step == STEP_ARCHER_WIN or s1.step == STEP_WARRIOR_WIN or s1.step == STEP_UNIT_HOVER or s1.step == STEP_POST_CORE_ARCHER_WIN or s1.step == STEP_PROMOTED_ARCHER then
		local v32, v33 = fn41(ui)

		if v33 and v33.x and v33.y then
			local winTip3 = ui and ui.tutorial and ui.tutorial.winTip or {}
			local allySize32 = tonumber(ui and ui.battle and ui.battle.allySize32) or 64
			local unitGap = tonumber(winTip3.unitGap) or 8

			v13 = v33.x - v19 * 0.5 + (tonumber(winTip3.unitOffsetX) or 0)
			v17 = v33.y - allySize32 * 0.5 - v20 - unitGap + (tonumber(winTip3.unitOffsetY) or 0) + v16
		end
	elseif s1.step == STEP_POSITION or s1.step == STEP_ABSORB_DRAG or s1.step == STEP_FREE_ABSORB or s1.step == STEP_IMPRINT_INSPECT or s1.step == STEP_TRAIT_INSPECT or s1.step == STEP_FINAL_READY then
		local right6 = a1 and a1.right
		local positionTip3 = ui and ui.tutorial and ui.tutorial.positionTip or {}

		if right6 then
			v13 = right6.x + right6.w * 0.5 - v19 * 0.5 + (tonumber(positionTip3.offsetX) or 0)
			v17 = right6.y + (tonumber(positionTip3.topY) or 12) + (tonumber(positionTip3.offsetY) or 0) + v16
		end
	elseif s1.step == STEP_NUDGE_ACTION then
		local nudgeBtns2 = a1 and a1.nudgeBtns and a1.nudgeBtns[2]

		if nudgeBtns2 then
			v13 = nudgeBtns2.x + nudgeBtns2.w + 8
			v17 = nudgeBtns2.y + nudgeBtns2.h * 0.5 - v20 * 0.5 + v16
		end
	elseif s1.step == STEP_ABSORB_BUTTON or s1.step == STEP_FREE_ABSORB_BUTTON then
		local tutorialFiremanRect2 = ui and ui._tutorialFiremanRect

		if tutorialFiremanRect2 then
			v13 = tutorialFiremanRect2.x + tutorialFiremanRect2.w + 8
			v17 = tutorialFiremanRect2.y + tutorialFiremanRect2.h * 0.5 - v20 * 0.5 + v16
		end
	elseif s1.step == STEP_BATTLE_READY then
		local v34 = fn44(ui, a1)
		local readyTip3 = ui and ui.tutorial and ui.tutorial.readyTip or {}

		if v34 then
			v13 = v34.x + v34.w * 0.5 - v19 * 0.5 + (tonumber(readyTip3.offsetX) or 0)
			v17 = v34.y - v20 - (tonumber(readyTip3.gapY) or 8) + (tonumber(readyTip3.offsetY) or 0) + v16
		end
	end

	if v13 + v19 > v1 - 8 then
		v13 = v1 - v19 - 8
	end

	if v13 < 8 then
		v13 = 8
	end

	if v17 + v20 > v5 - 8 then
		v17 = v5 - v20 - 8
	end

	if v17 < 8 then
		v17 = 8
	end

	fn60(ui, font, v9, v13, v17, v18, v7)

	if s1.step == STEP_ARCHER_WIN or s1.step == STEP_WARRIOR_WIN or s1.step == STEP_WAVE_REWARD or s1.step == STEP_NUDGE_MISS or s1.step == STEP_NUDGE_WIN or s1.step == STEP_CORE_COUNTER or s1.step == STEP_POST_CORE_ARCHER_WIN or s1.step == STEP_SLOT_BROKEN or s1.step == STEP_MAX_UNIT_NOTICE or s1.step == STEP_CLASS_PROMOTION or s1.step == STEP_PROMOTED_ARCHER or s1.step == STEP_SHOP_CURRENCY or s1.step == STEP_SHOP_ITEM_BOUGHT or s1.step == STEP_WAVE_TYPES or s1.step == STEP_TUTORIAL_COMPLETE then
		local stepElapsed = s1.stepElapsed or 0
		local v35 = math.max(0, math.min(1, (stepElapsed - s13) / 0.35))

		if v35 > 0 then
			local continuePrompt = ui and ui.tutorial and ui.tutorial.continuePrompt or {}
			local v36 = s1.step == STEP_TUTORIAL_COMPLETE and fn2("finish_prompt") or fn2("continue_prompt")
			local v37 = fn1()
			local v38 = v37 and v37.actionGlyphImage and v37.actionGlyphImage("confirm") or nil
			local v39 = v38 and v38:getWidth() + 3 or 0

			love.graphics.setFont(font)
			love.graphics.setColor(0.8627450980392157, 0.8274509803921568, 0.7607843137254902, v35 * v7)

			local v40 = v13 + v19 * 0.5 - (font:getWidth(v36) + v39) * 0.5 + (tonumber(continuePrompt.offsetX) or 0)
			local v41

			if s1.step == STEP_WAVE_REWARD or s1.step == STEP_CORE_COUNTER or s1.step == STEP_MAX_UNIT_NOTICE or s1.step == STEP_CLASS_PROMOTION or s1.step == STEP_SHOP_CURRENCY or s1.step == STEP_SHOP_ITEM_BOUGHT or s1.step == STEP_WAVE_TYPES or s1.step == STEP_TUTORIAL_COMPLETE then
				v41 = v17 + v20 + (tonumber(continuePrompt.gapY) or 7) + (tonumber(continuePrompt.offsetY) or 0)
			else
				v41 = v17 - font:getHeight() - (tonumber(continuePrompt.gapY) or 7) + (tonumber(continuePrompt.offsetY) or 0)
			end

			if s1.step == STEP_WAVE_TYPES or s1.step == STEP_TUTORIAL_COMPLETE then
				local v42 = 7
				local v43 = 4
				local width = font:getWidth(v36) + v39
				local height = font:getHeight()
				local v44 = math.floor(v40 - v42 + 0.5)
				local v45 = math.floor(v41 - v43 + 0.5)
				local minW = math.floor(width + v42 * 2 + 0.5)
				local minH = math.floor(height + v43 * 2 + 0.5)

				fn32(ui, v44, v45, minW, minH, v35 * v7, {
					0.10980392156862745,
					0.10588235294117647,
					0.12156862745098039,
					0.78
				})
				love.graphics.setColor(0.8627450980392157, 0.8274509803921568, 0.7607843137254902, v35 * v7)
			end

			local v46 = (s1.step == STEP_WAVE_TYPES or s1.step == STEP_TUTORIAL_COMPLETE) and -1 or 0

			if v38 then
				local prevR, prevG, prevB, prevA = love.graphics.getColor()

				love.graphics.setColor(1, 1, 1, v35 * v7)
				love.graphics.draw(v38, math.floor(v40 + 0.5), math.floor(v41 + v46 + (font:getHeight() - v38:getHeight()) * 0.5 + 0.5))
				love.graphics.setColor(prevR, prevG, prevB, prevA)
			end

			love.graphics.print(v36, math.floor(v40 + v39 + 0.5), math.floor(v41 + v46 + 0.5))
		end
	end
end

function M.draw(ui, a1)
	if ui then
		ui._tutorialShopIntroFocus = s1.running == true and s1.step == STEP_SHOP_INTRO or nil
		ui._tutorialBattleReturnFocus = s1.running == true and s1.step == STEP_SHOP_RETURN or nil
	end

	if s1.running and s1.step ~= STEP_BATTLE_FREE and s1.step >= STEP_SLOT and s1.step <= STEP_TUTORIAL_COMPLETE then
		fn66(ui, a1)

		return
	end

	if not s1.active then
		return
	end

	fn6()

	local font = ui and ui.classCard and ui.classCard.font or ui and ui.fontClassCard or s2 or love.graphics.getFont()

	if font and font.setFilter then
		font:setFilter("nearest", "nearest")
	end

	local v1 = fn20(ui)

	s1.buttons = v1

	local panel = v1.panel
	local v2 = fn28(s1.t or 0)
	local v3 = fn29(v2)
	local v4 = v3
	local v5 = fn30((v2 - 0.18) / 0.82)
	local v6 = math.floor((1 - v3) * 10 + 0.5)
	local sinA = math.sin(math.min(1, v2) * math.pi) * 0.012
	local v7 = 0.96 + 0.04 * v3 + sinA
	local v8 = panel.x + panel.w * 0.5
	local v9 = panel.y + panel.h * 0.5
	local tutorial = ui and ui.tutorial or {}
	local v10 = v8 + (tonumber(tutorial.contentOffsetX) or 0)
	local contentOffsetY = tonumber(tutorial.contentOffsetY) or 25
	local v11 = {
		body = {
			0.22745098039215686,
			0.19607843137254902,
			0.25098039215686274,
			v5
		},
		brand = {
			0.4549019607843137,
			0.2627450980392157,
			0.4627450980392157,
			v5
		},
		keyword = {
			0.4,
			0.3254901960784314,
			0.5725490196078431,
			v5
		},
		prompt = {
			0.21568627450980393,
			0.4627450980392157,
			0.27450980392156865,
			v5
		},
		buttonText = {
			0.18823529411764706,
			0.1607843137254902,
			0.21176470588235294,
			v5
		},
		buttonOutline = {
			0.43529411764705883,
			0.26666666666666666,
			0.2980392156862745,
			v5
		},
		startButtonOutline = {
			0.28627450980392155,
			0.49411764705882355,
			0.3058823529411765,
			v5
		}
	}

	love.graphics.setColor(0, 0, 0, 0.65 * v4)
	love.graphics.rectangle("fill", 0, 0, v1.W, v1.H)
	love.graphics.push()
	love.graphics.translate(v8, v9 + v6)
	love.graphics.scale(v7, v7)
	love.graphics.translate(-v8, -v9)

	local img = fn7()

	if img then
		love.graphics.setColor(1, 1, 1, v4)
		fn19(img, panel.x, panel.y, panel.scale, v1.windowExtraRows)
	end

	local v12 = fn8()

	if v12 then
		local titleImage = tutorial.titleImage or {}
		local scale = tonumber(titleImage.scale) or 1
		local v13 = math.floor(v10 + (tonumber(titleImage.offsetX) or 0) - v12:getWidth() * scale * 0.5 + 0.5)
		local v14 = math.floor(panel.y + (tonumber(titleImage.offsetY) or 10) + 0.5)

		love.graphics.setColor(1, 1, 1, v5)
		love.graphics.draw(v12, v13, v14, 0, scale, scale)
	end

	local body = v11.body
	local bodyLines = tutorial.bodyLines or {}

	local function fn67(a2, a3)
		local v35 = bodyLines[a2] or {}

		return tonumber(v35.offsetX) or 0, tonumber(v35.offsetY) or a3
	end

	local v15, v16 = fn67(1, 37)

	fn31(font, fn17(1, v11), v10 + v15, panel.y + contentOffsetY + v16, body)

	local v17, v18 = fn67(2, 61)
	local v19, v20 = fn67(3, 77)
	local count = 0

	for i = 2, 3 do
		local v21 = fn67(i, 0)

		for j, item in ipairs(fn18(font, fn17(i, v11), s20)) do
			fn31(font, item, v10 + v21, panel.y + contentOffsetY + v18 + (v20 - v18) * count, body)

			count = count + 1
		end
	end

	local startPrompt = tutorial.startPrompt or {}

	fn27(font, fn2("welcome_question"), v10 + (tonumber(startPrompt.offsetX) or 0), panel.y + contentOffsetY + (tonumber(startPrompt.offsetY) or 121) + (v1.windowExtraRows or 0) * panel.scale, v11.prompt)

	local v22 = font

	love.graphics.setFont(v22)

	local v23 = fn2("start")
	local v24 = fn2("skip")
	local v25 = fn12()

	if v25 then
		local buttons = ui and ui.coreSelect and ui.coreSelect.buttons or {}
		local welcomeSkip = tutorial.welcomeSkip or {}
		local v26 = fn4()
		local lockedAlpha = tonumber(welcomeSkip.lockedAlpha) or 0.35
		local v27 = v26 and 1 or tonumber(welcomeSkip.lockedLabelAlpha) or 0.85
		local v28 = v26 and 1 or lockedAlpha
		local liftPx = buttons.hover and buttons.hover.liftPx or 4
		local v29 = v1.start.y - math.floor(liftPx * (s1.hoverStart or 0) + 0.5)
		local v30 = v1.skip.y - math.floor(liftPx * (s1.hoverSkip or 0) + 0.5)
		local CoreButton = require("src.ui.widgets").core_button

		love.graphics.setColor(1, 1, 1, v5)
		CoreButton.draw(v25, v1.start.x, v29, v1.buttonScale, v1.buttonExtraSrc)
		love.graphics.setColor(1, 1, 1, v5 * v28)
		CoreButton.draw(v25, v1.skip.x, v30, v1.buttonScale, v1.buttonExtraSrc)

		local v31 = fn13()

		if v31 then
			v31:send("texelStep", {
				1 / (v25:getWidth() * v1.buttonScale),
				1 / (v25:getHeight() * v1.buttonScale)
			})
			v31:send("outlineColor", v11.buttonOutline)
			v31:send("threshold", 0.01)
			v31:send("radiusPx", buttons.hover and buttons.hover.outlineRadiusPx or 2)

			if (s1.hoverStart or 0) > 0.01 then
				v31:send("outlineColor", v11.startButtonOutline)
				love.graphics.setShader(v31)
				CoreButton.draw(v25, v1.start.x, v29, v1.buttonScale, v1.buttonExtraSrc)
				love.graphics.setShader()
			end

			if v26 and (s1.hoverSkip or 0) > 0.01 then
				v31:send("outlineColor", v11.buttonOutline)
				love.graphics.setShader(v31)
				CoreButton.draw(v25, v1.skip.x, v30, v1.buttonScale, v1.buttonExtraSrc)
				love.graphics.setShader()
			end
		end

		local labelScale = buttons.labelScale or 1
		local labelYOffsetPx = buttons.labelYOffsetPx or -2

		local function fn68(a2, a3, a4, a5)
			local width2 = v22:getWidth(a2) * labelScale
			local height = v22:getHeight() * labelScale
			local v35 = math.floor(a3.x + (a3.w - width2) * 0.5 + 0.5)
			local v36 = math.floor(a4 + (a3.h - height) * 0.5 + labelYOffsetPx + 0.5)

			love.graphics.setColor(v11.buttonText[1], v11.buttonText[2], v11.buttonText[3], (v11.buttonText[4] or 1) * (a5 or 1))
			love.graphics.print(a2, v35, v36, 0, labelScale, labelScale)
		end

		fn68(v23, v1.start, v29)
		fn68(v24, v1.skip, v30, v27)

		if not v26 then
			local v32 = math.max(1, math.ceil(s14 - (s1.skipLockElapsed or 0)))
			local formatted = string.format(fn2("skip_countdown_fmt"), v32)
			local font2 = ui and ui.restartConfirm and ui.restartConfirm.font or ui and ui.coreMessage and ui.coreMessage.font or ui and ui.font or s2 or v22

			if font2 and font2.setFilter then
				font2:setFilter("nearest", "nearest")
			end

			love.graphics.setFont(font2)

			local counterScale = tonumber(welcomeSkip.counterScale) or 1
			local counterGapY = tonumber(welcomeSkip.counterGapY) or 2
			local width = font2:getWidth(formatted) * counterScale
			local v33 = math.floor(v1.skip.x + (v1.skip.w - width) * 0.5 + 0.5)
			local v34 = math.floor(v30 + v1.skip.h + counterGapY + 0.5)
			local counterColor = welcomeSkip.counterColor or {
				0.9254901960784314,
				0.8980392156862745,
				0.8549019607843137,
				1
			}

			love.graphics.setColor(counterColor[1] or 1, counterColor[2] or 1, counterColor[3] or 1, v5 * (tonumber(welcomeSkip.counterAlpha) or 1))
			love.graphics.print(formatted, v33, v34, 0, counterScale, counterScale)
			love.graphics.setFont(v22)
		end
	end

	love.graphics.pop()
	love.graphics.setColor(1, 1, 1, 1)
end

return M
