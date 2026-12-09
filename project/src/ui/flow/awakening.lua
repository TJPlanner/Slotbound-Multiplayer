-- Submodule: src.ui.flow.awakening

local abyss_doors = require("src.ui.flow.abyss_doors")

local M = {
	language = function(a1)
		return _G.currentGameLang or a1 and a1.menuSettings and a1.menuSettings.language or "ko"
	end
}

function M.text(ui, a1, ...)
	local text = require("src.data.language").getText(a1, M.language(ui))

	return select("#", ...) > 0 and string.format(text, ...) or text
end

function M.content(ui, a1, candidates, a2)
	local Language = require("src.data.language")
	local v1 = M.language(ui)

	return Language.getAwakeningText(a1, candidates, "name", nil, v1), Language.getAwakeningText(a1, candidates, "text", a2, v1), Language.getAwakeningText(a1, candidates, "limit", a2, v1)
end

M.titleColors = {
	["일반 패시브 / 아군 보호"] = {
		0.6313725490196078,
		0.8392156862745098,
		0.7450980392156863,
		1
	},
	["일반 패시브 / 상황 반응"] = {
		0.9372549019607843,
		0.6980392156862745,
		0.592156862745098,
		1
	},
	["일반 패시브 / 상시·배치"] = {
		0.615686274509804,
		0.792156862745098,
		0.9411764705882353,
		1
	},
	["고유 능력 연계 / 고유 능력 연계"] = {
		0.7764705882352941,
		0.6901960784313725,
		0.9372549019607843,
		1
	},
	["소환수 패시브 / 소환수 상태"] = {
		0.6313725490196078,
		0.8392156862745098,
		0.6666666666666666,
		1
	}
}
M.titlePalette = {
	{
		0.6313725490196078,
		0.8392156862745098,
		0.7450980392156863,
		1
	},
	{
		0.9372549019607843,
		0.6980392156862745,
		0.592156862745098,
		1
	},
	{
		0.615686274509804,
		0.792156862745098,
		0.9411764705882353,
		1
	},
	{
		0.7764705882352941,
		0.6901960784313725,
		0.9372549019607843,
		1
	},
	{
		0.9215686274509803,
		0.803921568627451,
		0.5333333333333333,
		1
	},
	{
		0.9058823529411765,
		0.6509803921568628,
		0.796078431372549,
		1
	},
	{
		0.6823529411764706,
		0.8470588235294118,
		0.5607843137254902,
		1
	},
	{
		0.5607843137254902,
		0.8549019607843137,
		0.8588235294117647,
		1
	}
}

function M.titleColor(candidates)
	if M.titleColors[candidates.category] then
		return M.titleColors[candidates.category]
	end

	local v1, v2 = (candidates.id or ""):match("^(%a)(%d+)$")
	local v3 = ({
		H = 1,
		M = 6,
		S = 4,
		W = 0,
		D = 3,
		A = 2,
		J = 5
	})[v1] or 0

	return M.titlePalette[((tonumber(v2) or 1) - 1 + v3) % #M.titlePalette + 1]
end

local Awakening = require("src.game.awakening")
local Tooltip = require("src.ui.tooltip")
local s1 = {
	"I",
	"II",
	"III",
	"IV",
	"V"
}

local function pointInRect(rect, my, rect2)
	return rect and my >= rect.x and my <= rect.x + rect.w and rect2 >= rect.y and rect2 <= rect.y + rect.h
end

function M.open(bf, unit)
	if not bf or bf.gameOver or bf.mode == "battle" or bf.classSelect or bf.awakeningModal or bf.imprintModal and bf.imprintModal.active or not Awakening.available(bf, unit) then
		return false
	end

	local v1 = Awakening.offer(unit)

	if not v1 or #v1 == 0 then
		return false
	end

	bf.awakeningModal = {
		t = 0,
		hoveredIndex = 0,
		unit = unit,
		options = v1,
		stage = Awakening.stage(unit) + 1,
		hoverProg = {},
		resumeAbsorb = bf.absorbMode == true
	}
	bf.absorbMode = false

	if _G.__slotSaveAwakeningChoices then
		__slotSaveAwakeningChoices()
	end

	if bf.ui then
		bf.ui._awakeningInfo = nil

		local tooltip = bf.ui.tooltip

		if tooltip and tooltip.update then
			tooltip:update(0, tooltip.mouseX or -9999, tooltip.mouseY or -9999, bf)
		end
	end

	return true
end

local function fn1(ui, bf)
	local weight = ui.virtual and ui.virtual.W or love.graphics.getWidth()
	local v1 = ui.virtual and ui.virtual.H or love.graphics.getHeight()
	local area = bf.area or {
		y = 0,
		x = 0,
		w = weight,
		h = v1
	}
	local scale = ui.scale or 1
	local v2 = math.floor(12 * scale)
	local v3 = area.x + v2
	local v4 = area.y + v2 + math.floor(28 * scale)
	local v5 = area.w - v2 * 2
	local v6 = area.h - v2 * 2 - math.floor(28 * scale)
	local v7 = math.floor(math.min(180, v5 * 0.28))
	local v8 = math.floor(math.min(320, v6 * 0.8))
	local v9 = math.floor(v7 * (ui.classCard and ui.classCard.gapMul or 0.2))
	local v10 = math.max(1, math.min(3, #(bf.awakeningModal.options or {})))

	return area, v3 + math.floor((v5 - (v7 * v10 + v9 * (v10 - 1))) / 2), v4 + math.floor((v6 - v8) / 2), v7, v8, v9, v3, v4, v5, v6
end

local function fn2(bf, a1, a2)
	local audio = bf.assets and bf.assets.audio and bf.assets.audio[a1]

	if not audio then
		return
	end

	local sfxVolume = bf.ui and bf.ui.menuSettings and bf.ui.menuSettings.sfxVolume or 1
	local audioBaseGain = bf.assets.audioBaseGain and bf.assets.audioBaseGain[a1] or 1

	if audio.isPlaying and audio:isPlaying() then
		audio:stop()
	end

	if audio.setLooping then
		audio:setLooping(false)
	end

	if audio.setVolume then
		audio:setVolume(sfxVolume * audioBaseGain * (a2 or 1))
	end

	if audio.setPitch then
		audio:setPitch(1)
	end

	if audio.play then
		audio:play()
	end
end

local function fn3(ui)
	local Render2 = require("src.ui.render2")

	if Render2.closeBattleSideWindows then
		Render2.closeBattleSideWindows(ui, false)
	end
end

function M.update(ui, bf, a1)
	if not bf then
		return
	end

	Awakening.bindRun(bf)

	local AwakeningBurst = require("src.ui.effects").awakening_burst

	AwakeningBurst.update(a1)

	local awakeningModal = bf.awakeningModal

	if not awakeningModal then
		if bf.mode == "battle" or bf.gameOver or bf.classSelect or bf.imprintModal and bf.imprintModal.active or ui and (ui._shopMode or ui._stoneMode or ui.pauseOverlayState and ui.pauseOverlayState.active) or AwakeningBurst.busy() then
			return
		end

		if (not ui or not ui._coreSelect or not ui._coreSelect.active) and abyss_doors.open(ui, bf) then
			fn3(ui)

			return
		end

		for j, unit in ipairs(bf.rosterUnits or {}) do
			if Awakening.available(bf, unit) then
				M.open(bf, unit)
				fn3(ui)

				break
			end
		end

		return
	end

	a1 = math.max(0, math.min(0.1, tonumber(a1) or 0))
	awakeningModal.t = (awakeningModal.t or 0) + a1

	if awakeningModal.doors then
		return abyss_doors.update(ui, bf, awakeningModal, a1)
	end

	if awakeningModal.press then
		awakeningModal.press.t = awakeningModal.press.t + a1

		if awakeningModal.press.t >= awakeningModal.press.dur then
			awakeningModal.press = nil
		end
	end

	local resolving = awakeningModal.resolving

	if resolving then
		resolving.t = resolving.t + a1
		awakeningModal.hoveredIndex = 0

		for k = 1, #awakeningModal.options do
			awakeningModal.hoverProg[k] = math.max(0, (awakeningModal.hoverProg[k] or 0) - 10 * a1)
		end

		if resolving.t >= resolving.dur then
			if Awakening.choose(awakeningModal.unit, awakeningModal.options[resolving.chosenIndex]) then
				AwakeningBurst.start(awakeningModal.unit, Awakening.stage(awakeningModal.unit))
				fn2(bf, "awakenStar")

				if _G.__slotSaveAwakeningChoices then
					__slotSaveAwakeningChoices()
				end
			end

			bf.awakeningModal = nil

			if awakeningModal.resumeAbsorb and bf.mode ~= "battle" and not bf.gameOver and not bf.classSelect and (not bf.imprintModal or not bf.imprintModal.active) then
				bf.absorbMode = true
			end
		end

		return
	end

	local v1, v2, v3, v4, v5, v6 = fn1(ui, bf)
	local mouseX = ui.tooltip and ui.tooltip.mouseX or -1000
	local mouseY = ui.tooltip and ui.tooltip.mouseY or -1000
	local appear = ui.classCard and ui.classCard.appear or {
		delay = 0.4,
		dur = 0.4,
		offsetPx = 24
	}
	local hover = ui.classCard and ui.classCard.hover or {}
	local hoveredIndex2 = awakeningModal.hoveredIndex or 0
	local v7 = 0

	local function fn11(hoveredIndex3)
		local v14 = 1 - (1 - math.max(0, math.min(1, (awakeningModal.t - (hoveredIndex3 - 1) * (appear.delay or 0)) / math.max(0.001, appear.dur or 0.4))))^3
		local v15 = v2 + (hoveredIndex3 - 1) * (v4 + v6)
		local v16 = v3 + math.floor((appear.offsetPx or 24) * (1 - v14) + 0.5) - math.floor((hover.liftPx or 6) * (awakeningModal.hoverProg[hoveredIndex3] or 0) + 0.5)

		return v15, v16, v14
	end

	if hoveredIndex2 >= 1 and hoveredIndex2 <= #awakeningModal.options then
		local v8, v9, v10 = fn11(hoveredIndex2)
		local leaveExpandPx = hover.leaveExpandPx or 2

		if v10 > 0.05 and mouseX >= v8 - leaveExpandPx and mouseX <= v8 + v4 + leaveExpandPx and mouseY >= v9 - leaveExpandPx and mouseY <= v9 + v5 + leaveExpandPx then
			v7 = hoveredIndex2
		end
	end

	if v7 == 0 then
		for hoveredIndex = 1, #awakeningModal.options do
			local v11, v12, v13 = fn11(hoveredIndex)
			local insetEnterPx = hover.insetEnterPx or 6

			if v13 > 0.05 and mouseX >= v11 + insetEnterPx and mouseX <= v11 + v4 - insetEnterPx and mouseY >= v12 + insetEnterPx and mouseY <= v12 + v5 - insetEnterPx then
				v7 = hoveredIndex

				break
			end
		end
	end

	awakeningModal.hoveredIndex = v7

	for i2 = 1, #awakeningModal.options do
		local hoverProg = awakeningModal.hoverProg[i2] or 0

		awakeningModal.hoverProg[i2] = v7 == i2 and math.min(1, hoverProg + 12 * a1) or math.max(0, hoverProg - 10 * a1)
	end
end

local function fn4(a1, a2, a3)
	local v1 = {}

	for j = 1, a2 do
		local v2 = {}

		for k = 1, a1 do
			v2[k] = (j == 1 or j == a2) and "XXX" or ".X."
		end

		v1[j] = table.concat(v2, ("."):rep(a3))
	end

	return v1
end

local s2 = {
	stone = {},
	tip = {}
}

for i = 1, 5 do
	s2.stone[i] = fn4(i, 5, 3)
	s2.tip[i] = fn4(i, 8, 2)
end

M.numerals = s2

local function fn5(numeral, a1, a2, a3, a4)
	local lg = love.graphics

	if a4 then
		lg.setColor(a4)

		for j, item in ipairs(numeral) do
			for k = 1, #item do
				if item:byte(k) == 88 then
					lg.rectangle("fill", a1 + k - 2, a2 + j - 1, 3, 1)
					lg.rectangle("fill", a1 + k - 1, a2 + j - 2, 1, 3)
				end
			end
		end
	end

	lg.setColor(a3)

	for i2, item2 in ipairs(numeral) do
		for i3 = 1, #item2 do
			if item2:byte(i3) == 88 then
				lg.rectangle("fill", a1 + i3 - 1, a2 + i2 - 1, 1, 1)
			end
		end
	end
end

function M.drawRunes(self, unit, a1, a2, a3, a4, a5, a6, a7)
	if self then
		self._awakeningInfo = nil
		self._awakeningPanelRect = nil
	end

	local Upgrade = require("src.ui.upgrade")

	if (not a7 or not a7.sandboxMode) and Upgrade.getAwakeningUnlocked and not Upgrade.getAwakeningUnlocked() then
		return
	end

	if not self or not a1 or not Awakening.identity(unit) then
		return
	end

	local lg = love.graphics
	local v1 = Awakening.capacity(unit)
	local v2 = Awakening.stage(unit)
	local v3 = Awakening.available(a7, unit)

	if v1 < 1 then
		return
	end

	local v4 = math.floor(a1.x + a1.w)
	local v5 = a2 + 35
	local v6 = math.min(17, math.floor(54 / v1))
	local v7 = v6 - 3
	local awakeningRunes = self._awakeningRunes

	if not awakeningRunes or awakeningRunes.unit ~= unit then
		awakeningRunes = {
			unit = unit,
			off = {},
			motion = {}
		}
		self._awakeningRunes = awakeningRunes
	end

	local now = 0.5 + 0.5 * math.sin((love.timer and love.timer.getTime() or 0) * 3.2)
	local v8 = {
		w = 0,
		x = v4,
		y = a3 + 44,
		stones = {}
	}
	local AwakeningStone = require("src.ui.effects").awakening_stone
	local skillFrame = self.imprintPanel and self.imprintPanel.skillFrame

	lg.push("all")
	lg.setShader()

	for j = 1, v1 do
		local v9 = a3 + 44 + (j - 1) * v6
		local v10 = j <= v2 and "awake" or j == v2 + 1 and v3 and "ready" or "locked"
		local v11 = v10 == "awake" and 0 or -AwakeningStone.inset
		local motion = awakeningRunes.motion[j] or {
			vel = 0,
			off = v11
		}

		awakeningRunes.motion[j] = motion

		local bounds = AwakeningStone.bounds(v4 - 10, v9, v5 - v4 + 8, v7, v11, v4)

		bounds.unit, bounds.index = unit, j

		local v12 = AwakeningStone.hit(bounds, a4, a5)

		if v12 then
			v11 = v11 - (skillFrame and skillFrame.hoverShiftLeftPx or AwakeningStone.hoverDepth)
		end

		local v13 = AwakeningStone.advance(motion, v11, a6, skillFrame)

		awakeningRunes.off[j] = v13

		local v14 = AwakeningStone.displayOffset(v13, skillFrame)
		local bounds2 = AwakeningStone.bounds(v4 - 10, v9, v5 - v4 + 8, v7, v14, v4)
		local stone = s2.stone[j] or s2.stone[#s2.stone]

		AwakeningStone.draw(j, v4 - 10, v9, v5 - v4 + 8, v7, v14, v10, v12, now, stone, fn5, bounds2)
		lg.setColor(0, 0, 0, 0.4745098039215686)
		lg.rectangle("fill", a2 + 1, v9, 5, v7)

		if v12 then
			self._awakeningInfo = {
				unit = unit,
				index = j,
				state = v10,
				x = v5 + 5,
				y = v9 - 3
			}
		end

		if v10 == "ready" then
			self._awakeningPanelRect = bounds
		end

		v8.stones[j] = bounds
		v8.w = math.max(v8.w, bounds.x + bounds.w - v4)
		v8.h = v9 + v7 - v8.y
	end

	lg.pop()

	v8.drawnAt = love.timer and love.timer.getTime and love.timer.getTime() or 0

	return v8
end

function M.hitRunes(self, a1, a2)
	local AwakeningStone = require("src.ui.effects").awakening_stone

	for j, stone in ipairs(self and self.stones or {}) do
		if AwakeningStone.hit(stone, a1, a2) then
			return true
		end
	end

	return false
end

function M.draw(ui, bf)
	if not ui or not bf then
		return
	end

	love.graphics.push("all")
	love.graphics.setShader()
	love.graphics.setScissor()

	if ui.font then
		love.graphics.setFont(ui.font)
	end

	local v1 = ui.virtual and ui.virtual.W or love.graphics.getWidth()
	local v2 = ui.virtual and ui.virtual.H or love.graphics.getHeight()
	local awakeningModal = bf.awakeningModal

	if awakeningModal and awakeningModal.doors then
		love.graphics.pop()

		return
	end

	if awakeningModal then
		M.card = M.card or love.graphics.newImage("src/sprites/background/button/awakeningcard.png")

		M.card:setFilter("nearest", "nearest")

		local v3, v4, v5, weight, v6, v7 = fn1(ui, bf)
		local classCard = ui.classCard or {}
		local appear = classCard.appear or {
			delay = 0.4,
			dur = 0.4,
			offsetPx = 24
		}
		local resolving = awakeningModal.resolving
		local overlayMask = classCard.overlayMask or {}
		local v8 = math.max(0, math.min(v3.w, math.floor(v3.w * (overlayMask.holeFracW or 0.14) + 0.5) + (overlayMask.padPx or 0)))
		local v9 = math.max(0, math.min(v3.h, math.floor(v3.h * (overlayMask.holeFracH or 0.18) + 0.5) + (overlayMask.padPx or 0)))

		love.graphics.setColor(0, 0, 0, 0.65)
		love.graphics.rectangle("fill", v3.x + v8, v3.y, v3.w - v8, v9)
		love.graphics.rectangle("fill", v3.x, v3.y + v9, v3.w, v3.h - v9)

		awakeningModal.rects = {}

		local fontAwakeningCard = ui.fontAwakeningCard or ui.fontGameOver or ui.font or love.graphics.getFont()
		local v10 = (ui.itemShop or {}).itemLayout or {}
		local nameFont = v10.nameFont or fontAwakeningCard
		local effectFont = v10.effectFont or fontAwakeningCard

		love.graphics.setFont(fontAwakeningCard)

		for j, option in ipairs(awakeningModal.options) do
			local v11 = Awakening.catalog(awakeningModal.unit)
			local candidates = v11.candidates[option]
			local v12, v13, v14 = M.content(ui, v11, candidates, awakeningModal.stage)
			local v15 = v4 + (j - 1) * (weight + v7)
			local v16 = v5

			awakeningModal.rects[j] = {
				x = v15,
				y = v16,
				w = weight,
				h = v6,
				id = option
			}

			local v17 = 1 - (1 - math.max(0, math.min(1, ((awakeningModal.t or 0) - (j - 1) * (appear.delay or 0)) / math.max(0.001, appear.dur or 0.4))))^3
			local v18 = v16 + math.floor((appear.offsetPx or 24) * (1 - v17) + 0.5)
			local v19 = v17

			if resolving then
				v19 = j == resolving.chosenIndex and 1 or math.max(0, 1 - resolving.t / resolving.dur)
			end

			local v20 = v18 - math.floor((classCard.hover and classCard.hover.liftPx or 6) * (awakeningModal.hoverProg[j] or 0) + 0.5)
			local press = awakeningModal.press
			local v21 = math.floor(v15 + 0.5)
			local v22 = math.floor(v20 + 0.5)
			local v23 = 1.8
			local v24 = M.card:getWidth() * v23
			local v25 = M.card:getHeight() * v23
			local v26 = v21 + math.floor((weight - v24) / 2 + 0.5)
			local v27 = v22 + math.floor((v6 - v25) / 2 + 0.5)

			love.graphics.push()

			if awakeningModal.hoveredIndex == j and not resolving or resolving and resolving.chosenIndex == j then
				local imageOutlineShader = require("src.ui.render").getImageOutlineShader()

				if imageOutlineShader then
					imageOutlineShader:send("texelStep", {
						1 / v24,
						1 / v25
					})
					imageOutlineShader:send("outlineColor", {
						0.93,
						0.9,
						0.95,
						v19
					})
					imageOutlineShader:send("threshold", 0.01)
					imageOutlineShader:send("radiusPx", 2)
					love.graphics.setShader(imageOutlineShader)
					love.graphics.setColor(1, 1, 1, v19)
					love.graphics.draw(M.card, v26, v27, 0, v23, v23)
					love.graphics.setShader()
				end
			end

			local v28 = press and press.index == j and press.t < press.dur

			love.graphics.setColor(v28 and 0.84 or 1, v28 and 0.84 or 1, v28 and 0.84 or 1, v19)
			love.graphics.draw(M.card, v26, v27, 0, v23, v23)

			local v29 = M.titleColor(candidates)
			local effectColor = v10.effectColor or {
				0.82,
				0.84,
				0.86,
				1
			}
			local v30 = ((ui.infoOverlay or {}).text or {}).numberColor or {
				1,
				0.839,
				0.353,
				1
			}
			local v31 = v26 + 14
			local v32 = v24 - 28

			love.graphics.setFont(nameFont)
			love.graphics.setColor(v29[1], v29[2], v29[3], v19 * (v29[4] or 1))

			awakeningModal.titleScroll = awakeningModal.titleScroll or {}
			awakeningModal.titleScroll[j] = require("src.ui.widgets").scrolling_text.drawHorizontal(awakeningModal.titleScroll[j], option .. ":" .. awakeningModal.stage .. ":" .. M.language(ui), v12, v31, v27 + 44, v32, 13, {
				font = nameFont,
				now = math.max(0, (awakeningModal.t or 0) - (j - 1) * (appear.delay or 0) - (appear.dur or 0.4))
			})

			love.graphics.setFont(effectFont)

			if v14 ~= "" then
				v13 = v13 .. "\n" .. v14
			end

			if not _G.__slotWrapRichTextWithStatIcons then
				require("src.ui.render")
			end

			awakeningModal.descriptionScroll = awakeningModal.descriptionScroll or {}

			local v33 = math.floor(85 * v23) - 4 - 66

			awakeningModal.descriptionScroll[j] = require("src.ui.widgets").scrolling_text.draw(awakeningModal.descriptionScroll[j], option .. ":" .. awakeningModal.stage .. ":" .. M.language(ui), v13, v31, v27 + 66, v32, v33, {
				scale = 1,
				font = effectFont,
				lineGapPx = v10.descLineGapPx or 5,
				bodyColor = {
					effectColor[1],
					effectColor[2],
					effectColor[3],
					v19 * (effectColor[4] or 1)
				},
				numberColor = {
					v30[1],
					v30[2],
					v30[3],
					v19 * (v30[4] or 1)
				},
				assets = bf.assets,
				wrap = __slotWrapRichTextWithStatIcons,
				draw = __slotDrawRichTextWithStatIcons,
				now = awakeningModal.t or 0
			})

			love.graphics.pop()
		end

		local classTitle = bf.assets and bf.assets.ui and bf.assets.ui.classTitle

		if classTitle then
			local classTitleBounds = bf.assets.ui.classTitleBounds

			love.graphics.setColor(1, 1, 1, 1)

			if not classTitleBounds or not bf.assets.ui.classTitleQuad then
				love.graphics.draw(classTitle, 0, 0, 0, v1 / classTitle:getWidth(), v2 / classTitle:getHeight())
			else
				local TitlePlaque = require("src.ui.widgets").title_plaque
				local v34 = TitlePlaque.fit(M.text(ui, "awakening_select_title_fmt", s1[awakeningModal.stage]), ui.fontTitle or love.graphics.getFont(), M.language(ui))

				TitlePlaque.draw(classTitle, bf.assets.ui.classTitleQuad, classTitleBounds, v1 / classTitleBounds.iw, v2 / classTitleBounds.ih, v34)
			end
		end

		local fontTitle = ui.fontTitle or love.graphics.getFont()

		love.graphics.setFont(fontTitle)

		local v35 = M.text(ui, "awakening_select_title_fmt", s1[awakeningModal.stage])
		local classTitleBounds2 = bf.assets and bf.assets.ui and bf.assets.ui.classTitleBounds
		local v36
		local v37
		local v38
		local v39
		local v40

		if not classTitleBounds2 then
			v36 = v4
			v37 = math.max(0, v5 - 33)
			v38 = weight * #awakeningModal.options + v7 * (#awakeningModal.options - 1)
			v40 = 24
		else
			v36 = classTitleBounds2.x * v1 / classTitleBounds2.iw
			v37 = classTitleBounds2.y * v2 / classTitleBounds2.ih
			v38 = classTitleBounds2.w * v1 / classTitleBounds2.iw
			v40 = classTitleBounds2.h * v2 / classTitleBounds2.ih
		end

		local classTitleText = ui.classTitleText or {}
		local insetPx = classTitleText.insetPx or 0
		local v41 = v36 + insetPx
		local v42 = v37 + insetPx
		local v43 = v38 - insetPx * 2
		local v44 = v40 - insetPx * 2
		local maxWidthPadPx = math.max(0, classTitleText.maxWidthPadPx or 0)
		local v45 = 1

		if classTitleText.scaleOverride and classTitleText.scaleOverride > 0 then
			v45 = classTitleText.scaleOverride
		else
			local v46, v47, v48 = require("src.ui.widgets").title_plaque.fit(v35, fontTitle, M.language(ui))

			if v47 ~= fontTitle then
				fontTitle, v45 = v47, v48

				love.graphics.setFont(fontTitle)
			end
		end

		local v49 = v41 + (v43 - fontTitle:getWidth(v35) * v45) / 2

		if classTitleText.align == "left" then
			v49 = v41 + maxWidthPadPx / 2
		elseif classTitleText.align == "right" then
			v49 = v41 + v43 - maxWidthPadPx / 2 - fontTitle:getWidth(v35) * v45
		end

		local v50 = math.floor(v49 + (classTitleText.offsetX or 0) + 0.5)
		local v51 = math.floor(v42 + (v44 - fontTitle:getHeight() * v45) / 2 + (classTitleText.offsetY or 0) + (classTitleText.baselineShiftPx or 0) + 0.5)
		local outline = classTitleText.outline or {}
		local color = outline.color or {
			0,
			0,
			0,
			1
		}
		local thicknessPx = math.max(1, outline.thicknessPx or 1)

		love.graphics.setColor(unpack(color))
		love.graphics.print(v35, v50 - thicknessPx, v51, 0, v45, v45)
		love.graphics.print(v35, v50 + thicknessPx, v51, 0, v45, v45)
		love.graphics.print(v35, v50, v51 - thicknessPx, 0, v45, v45)
		love.graphics.print(v35, v50, v51 + thicknessPx, 0, v45, v45)

		if outline.diagonal then
			love.graphics.print(v35, v50 - thicknessPx, v51 - thicknessPx, 0, v45, v45)
			love.graphics.print(v35, v50 + thicknessPx, v51 + thicknessPx, 0, v45, v45)
			love.graphics.print(v35, v50 - thicknessPx, v51 + thicknessPx, 0, v45, v45)
			love.graphics.print(v35, v50 + thicknessPx, v51 - thicknessPx, 0, v45, v45)
		end

		love.graphics.setColor(unpack(classTitleText.color or {
			1,
			1,
			1,
			1
		}))
		love.graphics.print(v35, v50, v51, 0, v45, v45)
	end

	if bf.sandboxMode and bf.mode ~= "battle" and not awakeningModal and not bf.classSelect then
		local prevFont = love.graphics.getFont()

		love.graphics.setFont(require("src.data.font_resolver").developerFont(prevFont))

		local v52 = {
			require("src.data.language").getText("awakening_sandbox_units", "ko"),
			"Lv.30",
			"Lv.60",
			"Lv.100"
		}

		M.sandboxRects = {}

		local v53 = math.max(12, v1 - 12 - (#v52 * 84 - 4))

		for k, item in ipairs(v52) do
			local v54 = {
				w = 80,
				h = 22,
				x = v53 + (k - 1) * 84,
				y = v2 - 30
			}

			M.sandboxRects[k] = v54

			love.graphics.setColor(0.24, 0.18, 0.26, 0.96)
			love.graphics.rectangle("fill", v54.x, v54.y, v54.w, v54.h)
			love.graphics.setColor(1, 0.86, 0.56, 1)
			love.graphics.printf(item, v54.x, v54.y + 3, v54.w, "center")
		end

		love.graphics.setFont(prevFont)
	end

	love.graphics.pop()
end

local function fn6(bf)
	return bf and bf.sandboxMode and bf._awakeningPicker and bf.mode ~= "battle" and not bf.awakeningModal and not bf.classSelect and not bf.imprintModal
end

function M.drawPicker(self, a1)
	if not self or not fn6(a1) then
		return
	end

	love.graphics.push("all")
	love.graphics.setShader()
	love.graphics.setScissor()

	local v1 = self.virtual and self.virtual.W or love.graphics.getWidth()
	local v2 = self.virtual and self.virtual.H or love.graphics.getHeight()

	love.graphics.setFont(require("src.data.font_resolver").developerFont(self.font or love.graphics.getFont()))

	a1._awakeningPickerRects = {}

	local list = {}

	for j in pairs(Awakening.data.units) do
		list[#list + 1] = j
	end

	table.sort(list)

	local weight = math.min(v1 - 24, 720)
	local v3 = #list > 42 and 8 or 6
	local v4 = weight / v3
	local v5 = math.max(1, math.ceil(#list / v3))
	local v6 = math.min(27, math.floor((v2 - 30 - 4 - 40) / v5))
	local v7 = v5 * v6 + 4
	local v8 = v2 - 30 - 4 - v7

	a1._awakeningPickerPanel = {
		x = 12,
		y = v8,
		w = weight,
		h = v7
	}

	love.graphics.setColor(0.125, 0.09, 0.153, 0.98)
	love.graphics.rectangle("fill", 12, v8, weight, v7)

	for k, item in ipairs(list) do
		local v9 = {
			x = 12 + (k - 1) % v3 * v4,
			y = v8 + 2 + math.floor((k - 1) / v3) * v6,
			w = v4 - 2,
			h = v6 - 2,
			id = item
		}

		a1._awakeningPickerRects[k] = v9

		love.graphics.setColor(0.82, 0.73, 0.9, 1)
		love.graphics.printf(require("src.data.language").translateUnitName(Awakening.data.units[item].name, "ko"), v9.x, v9.y + 4, v9.w, "center")
	end

	love.graphics.pop()
end

function M.pickerClick(ui, bf, my, rect, a1)
	if a1 ~= 1 or not fn6(bf) then
		return false
	end

	local sandboxRects = M.sandboxRects and M.sandboxRects[1]

	if sandboxRects and pointInRect(sandboxRects, my, rect) then
		bf._awakeningPicker = false

		return true
	end

	for j, rect2 in ipairs(bf._awakeningPickerRects or {}) do
		if pointInRect(rect2, my, rect) then
			Awakening.sandboxSpawn(bf, rect2.id)

			return true
		end
	end

	return bf._awakeningPickerPanel ~= nil and pointInRect(bf._awakeningPickerPanel, my, rect)
end

local s3 = {
	fill = {
		0,
		0,
		0,
		1
	},
	title = {
		1,
		0.9,
		0.5,
		1
	},
	text = {
		0.9,
		0.9,
		0.9,
		1
	},
	label = {
		0.55,
		0.55,
		0.55,
		1
	},
	number = {
		0.6,
		1,
		0.6,
		1
	},
	divider = {
		0.35,
		0.35,
		0.35,
		0.8
	},
	next = {
		0.35,
		0.85,
		1,
		1
	},
	dim = {
		0.72,
		0.72,
		0.72,
		1
	}
}

local function fn7(a1, a2, a3, a4)
	local lg = love.graphics

	lg.setColor(s3.fill)
	lg.rectangle("fill", a1 + 2, a2, a3 - 4, 1)
	lg.rectangle("fill", a1 + 1, a2 + 1, a3 - 2, 1)
	lg.rectangle("fill", a1, a2 + 2, a3, a4 - 4)
	lg.rectangle("fill", a1 + 1, a2 + a4 - 2, a3 - 2, 1)
	lg.rectangle("fill", a1 + 2, a2 + a4 - 1, a3 - 4, 1)
end

local function fn8(font, a1)
	local total = 0

	for j, item in ipairs(a1) do
		total = total + (item.numeral and #s2.tip[item.numeral][1] + 2 or font:getWidth(item[1]))
	end

	return total
end

local function fn9(font, a1, a2, a3, a4)
	local height = font:getHeight()

	for j, item in ipairs(a1) do
		local v1 = item[2]
		local v2 = {
			v1[1],
			v1[2],
			v1[3],
			(v1[4] or 1) * (a4 or 1)
		}

		if item.numeral then
			local numeral = s2.tip[item.numeral]

			fn5(numeral, a2 + 1, a3 + height - 6, v2)

			a2 = a2 + #numeral[1] + 2
		else
			love.graphics.setColor(v2)
			love.graphics.print(item[1], a2, a3)

			a2 = a2 + font:getWidth(item[1])
		end
	end
end

local function fn10(a1, a2, a3, a4, ui)
	if a4 == "awake" then
		local selected = a2.awakening and a2.awakening.selected and a2.awakening.selected[a3]
		local candidates = selected and Awakening.catalog(a2).candidates[selected]
		local v1 = Awakening.level(a2, selected)

		if not (candidates and candidates.stages[v1]) then
			return
		end

		local v2, v3, v4 = M.content(ui, Awakening.catalog(a2), candidates, v1)
		local v5 = M.titleColor(candidates)

		return {
			{
				v2 .. " ",
				v5
			},
			{
				numeral = v1,
				[2] = v5
			}
		}, v3, v4
	elseif a4 == "ready" then
		local gController = rawget(_G, "Controller")
		local v6 = gController and gController.isPad and gController.isPad() and "awakening_choose_hint_pad_fmt" or "awakening_choose_hint_fmt"
		local v7 = a1.mode == "battle" and M.text(ui, "awakening_after_battle") or M.text(ui, v6, a3)
		local v8

		if Awakening.isV10(a2) then
			v8 = {
				text = M.text(ui, "awakening_growth_prefix") .. s1[a3] .. M.text(ui, "awakening_growth_suffix")
			}
		else
			v8 = {
				{
					M.text(ui, "awakening_upgrade_prefix"),
					s3.label
				},
				{
					numeral = a3,
					[2] = s3.next
				},
				{
					M.text(ui, "awakening_upgrade_suffix"),
					s3.label
				}
			}
		end

		return {
			{
				M.text(ui, "awakening_ready_title"),
				s3.title
			}
		}, v7, "", v8
	end

	local milestones = Awakening.data.milestones[a3]
	local star = tonumber(a2.rank or a2.star) or 1
	local v9 = milestones and (star < milestones.rank and M.text(ui, "awakening_unlock_rank_fmt", milestones.level, milestones.rank) or M.text(ui, "awakening_unlock_level_fmt", milestones.level)) or ""

	return {
		{
			M.text(ui, "awakening_locked_title_fmt", a3),
			s3.dim
		}
	}, v9, ""
end

function M.drawInfo(ui, a1, a2)
	local awakeningInfo = ui and ui._awakeningInfo

	if not a1 or not awakeningInfo or not awakeningInfo.unit or not awakeningInfo.index then
		return
	end

	if ui.pauseOverlayState and (ui.pauseOverlayState.active or ui.pauseOverlayState.settingsMode) then
		return
	end

	local v1, v2, v3, v4 = fn10(a1, awakeningInfo.unit, awakeningInfo.index, awakeningInfo.state, ui)

	if not v1 then
		return
	end

	ui._awakeningTipAnim = ui._awakeningTipAnim or {}

	local v5 = tostring(awakeningInfo.unit) .. "|" .. awakeningInfo.index .. "|" .. awakeningInfo.state .. "|" .. Awakening.stage(awakeningInfo.unit)
	local now = love.timer and love.timer.getTime and love.timer.getTime() or os.clock()
	local v6, v7 = require("src.ui.effects").awakening_stone.tooltipAppearance(ui._awakeningTipAnim, v5, now)

	local function fn11(a3)
		return {
			a3[1],
			a3[2],
			a3[3],
			(a3[4] or 1) * v6
		}
	end

	local v8 = ui.virtual and ui.virtual.W or love.graphics.getWidth()
	local v9 = ui.virtual and ui.virtual.H or love.graphics.getHeight()
	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	lg.setScissor()

	local font = ui.font or lg.getFont()

	lg.setFont(font)

	local height = font:getHeight()
	local v10 = 5
	local v11 = 5
	local v12 = v10 + 1 + 2
	local numeral = v1[2] and v1[2].numeral
	local v13 = numeral and font:getWidth(" ") + #s2.tip[numeral][1] + 2 or 0
	local v14, v15 = require("src.ui.widgets").text_fit.titleLines(tostring(v1[1][1]):gsub("%s+$", ""), 160 - v10 * 2, function(a3)
		return font:getWidth(a3)
	end, {
		tailW = v13,
		lang = M.language(ui)
	})
	local text = math.max(v15, v4 and (v4.text and font:getWidth(v4.text) or fn8(font, v4)) or 0)

	for j in (v2 .. "\n"):gmatch("(.-)\n") do
		text = math.max(text, font:getWidth(j))
	end

	local v16 = math.max(60, math.min(160, text + v10 * 2 + 2), v15 + v10 * 2)
	local v17 = v16 - v10 * 2
	local v18
	local v19

	if v4 and v4.text then
		v18 = require("src.ui.widgets").text_fit.fitBlock(v4.text, v17, height * 4 + v11 * 3, font, {
			allowSmall = false,
			lineH = height + v11,
			lang = M.language(ui)
		})
		v19 = (#v18.lines - 1) * v18.lineH + height
	end

	local v20 = {
		lineGapPx = v11,
		numberColor = fn11(awakeningInfo.state == "ready" and s3.text or s3.number)
	}
	local v21 = {
		lineGapPx = v11,
		numberColor = fn11(s3.label)
	}

	local function fn12(a3, a4, a5)
		local v26 = a4 + v10

		for k, item in ipairs(v14) do
			if a5 then
				local v27 = {
					{
						item,
						v1[1][2]
					}
				}

				if k == #v14 and numeral then
					v27[1][1] = item .. " "
					v27[2] = v1[2]
				end

				fn9(font, v27, a3 + v10, v26, v6)
			end

			v26 = v26 + height + v11
		end

		local v28 = v26 + 1

		if a5 then
			lg.setColor(fn11(s3.divider))
			lg.rectangle("fill", a3 + v10, v28, v17, 1)
		end

		local v29 = v28 + v11
		local v30 = v29 + Tooltip.drawInlineText(a1.assets, v2, a3 + v10, v29, v17, 1, fn11(s3.text), not a5, v20)

		if v3 ~= "" then
			v30 = v30 + Tooltip.drawInlineText(a1.assets, v3, a3 + v10, v30, v17, 1, fn11(s3.label), not a5, v21)
		end

		if v4 then
			v30 = v30 + 1

			if a5 then
				lg.setColor(fn11(s3.divider))
				lg.rectangle("fill", a3 + v10, v30, v17, 1)
			end

			v30 = v30 + v11

			if not v18 then
				if a5 then
					fn9(font, v4, a3 + v10, v30, v6)
				end

				v30 = v30 + height + v11
			else
				if a5 then
					lg.setColor(fn11(s3.label))
					require("src.ui.widgets").text_fit.drawBlock(v18, a3 + v10, v30, v17, v19)
				end

				v30 = v30 + v19 + v11
			end
		end

		return v30 - v11 - a4 + v12
	end

	local v22 = fn12(0, 0, false)
	local v23 = math.floor(math.max(4, math.min(v8 - v16 - 4, awakeningInfo.x - 4)))
	local v24 = math.floor(math.max(4, math.min(v9 - v22 - 4, awakeningInfo.y))) + v7
	local v25 = a2 or ui.tooltip

	if v25 and v25.drawSkillStyleBox then
		v25:drawSkillStyleBox(v23, v24, v16, v22)
	else
		fn7(v23, v24, v16, v22)
	end

	fn12(v23, v24, true)
	lg.pop()
end

function M.click(ui, bf, my, rect, a1)
	if not bf then
		return false
	end

	if ui and ui.pauseOverlayState and ui.pauseOverlayState.active then
		return false
	end

	local awakeningModal = bf.awakeningModal

	if awakeningModal and awakeningModal.doors then
		return abyss_doors.click(ui, bf, awakeningModal, my, rect, a1)
	end

	if awakeningModal then
		if awakeningModal.resolving then
			return true
		end

		if a1 == 1 then
			local v1, v2, v3, weight, v4, v5 = fn1(ui, bf)
			local classCard = ui.classCard or {}
			local appear = classCard.appear or {
				dur = 0.4,
				delay = 0.4
			}
			local v6 = (awakeningModal.t or 0) >= require("src.ui.effects").class_card_exit.opensAt(appear, #awakeningModal.options)

			for j = 1, #awakeningModal.options do
				local rect3 = {
					x = v2 + (j - 1) * (weight + v5),
					y = v3,
					w = weight,
					h = v4
				}

				if v6 and pointInRect(rect3, my, rect) then
					local press = classCard.press or {}

					awakeningModal.press = {
						t = 0,
						index = j,
						dur = press.dur or 0.12,
						scale = press.scale or 0.94
					}
					awakeningModal.resolving = {
						dur = 0.18,
						t = 0,
						chosenIndex = j
					}

					fn2(bf, "buttonClick", 0.5)

					return true
				end
			end
		end

		return true
	end

	if bf.mode == "battle" or bf.classSelect or bf.imprintModal then
		return false
	end

	if a1 == 1 and require("src.ui.effects").awakening_stone.hit(ui._awakeningPanelRect, my, rect) then
		return M.open(bf, ui._awakeningPanelRect.unit)
	end

	if M.pickerClick(ui, bf, my, rect, a1) then
		return true
	end

	if bf.sandboxMode and a1 == 1 then
		for k, rect2 in ipairs(M.sandboxRects or {}) do
			if pointInRect(rect2, my, rect) then
				if k ~= 1 then
					Awakening.sandboxLevel(bf, ({
						30,
						60,
						100
					})[k - 1])
				else
					bf._awakeningPicker = not bf._awakeningPicker
				end

				return true
			end
		end
	end

	return false
end

return M
