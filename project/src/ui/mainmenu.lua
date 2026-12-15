if jit then
	jit.off(true, true)
end

local Constants = require("src.data.constants")
local Config = require("src.ui.config")
local Language = require("src.data.language")
local FontResolver = require("src.data.font_resolver")
local webMenu = require("src.web_menu_build")
local M = {}
local ui
local s1
local s2
local s3
local s4 = "src/data/font/Chinese/arkpixel10.ttf"
local s5 = 10
local s6 = "normal"

function M.setUI(a1)
	ui = a1
end

function M.setAssets(a1)
	s1 = a1
end

M.collection = require("src.ui.collection")

function M.reloadFonts()
	if not love or not love.graphics or not love.graphics.newFont then
		return
	end

	local function fn69(a1)
		if type(a1) ~= "string" or a1 == "" or not love.filesystem.getInfo(a1) then
			return false, "missing font"
		end

		local v9 = tostring(a1):lower()

		if v9:match("%.ttf$") or v9:match("%.otf$") then
			return pcall(love.graphics.newFont, a1, s5, s6)
		end

		local ok, res = pcall(love.graphics.newFont, a1)

		if ok and res then
			FontResolver.attachFallbacks(res, a1)
		end

		return ok, res
	end

	local function fn70(a1)
		if type(a1) ~= "string" or a1 == "" or not love.filesystem.getInfo(a1) then
			return nil
		end

		local v9, v10 = fn69(a1)

		if v9 and v10 then
			v10:setFilter("nearest", "nearest")

			return v10
		end

		return nil
	end

	local v1 = FontResolver.isChinese() and s4 or FontResolver.resolve("src/data/font/Galmuri9WS.fnt")
	local v2, v3 = fn69(v1)

	if v2 and v3 then
		v3:setFilter("nearest", "nearest")

		if FontResolver.isChinese() and _G.registerChineseShadowFont then
			_G.registerChineseShadowFont(v3)
		end

		if FontResolver.isChinese() and _G.registerChineseLatinFallbackFont then
			local v4 = _G.resolveChineseLatinFallbackPath and _G.resolveChineseLatinFallbackPath("src/data/font/Galmuri9WS.fnt") or "src/data/font/Galmuri9WS.fnt"

			_G.registerChineseLatinFallbackFont(v3, fn70(v4))
		end

		s2 = v3
	end

	local v5 = FontResolver.isChinese() and s4 or FontResolver.resolve("src/data/font/Galmuri9WSLine.fnt")
	local v6, v7 = fn69(v5)

	if v6 and v7 then
		v7:setFilter("nearest", "nearest")

		if FontResolver.isChinese() and _G.registerChineseShadowFont then
			_G.registerChineseShadowFont(v7)
		end

		if _G.maybeRegisterSLineTtfTextEffect then
			_G.maybeRegisterSLineTtfTextEffect(v7, "src/data/font/Galmuri9WSLine.fnt", v5, _G.currentGameLang or "ko")
		end

		if FontResolver.isChinese() and _G.registerChineseLatinFallbackFont then
			local v8 = _G.resolveChineseLatinFallbackPath and _G.resolveChineseLatinFallbackPath("src/data/font/Galmuri9WSLine.fnt") or "src/data/font/Galmuri9WSLine.fnt"

			_G.registerChineseLatinFallbackFont(v7, fn70(v8))
		end

		s3 = v7
	end
end

local list = {}
local s7
local img
local s8
local img2
local s9
local img3
local s10
local img4
local s11
local s12 = 0
local total = 0
local s13
local s14
local s15
local s16
local s17
local sound
local sound2
local s18

local function fn1()
	local woodDrop = s1 and s1.audio and s1.audio.woodDrop

	if not woodDrop then
		return
	end

	local sfxVolume = ui and ui.menuSettings and ui.menuSettings.sfxVolume or 1
	local woodDrop2 = s1 and s1.audioBaseGain and s1.audioBaseGain.woodDrop or 1

	if woodDrop.setVolume then
		woodDrop:setVolume(sfxVolume * woodDrop2)
	end

	if woodDrop.isPlaying and woodDrop:isPlaying() then
		woodDrop:stop()
	end

	woodDrop:play()
end

local function fn2()
	local woodDropUp = s1 and s1.audio and s1.audio.woodDropUp

	if not woodDropUp then
		return
	end

	local sfxVolume = ui and ui.menuSettings and ui.menuSettings.sfxVolume or 1
	local woodDropUp2 = s1 and s1.audioBaseGain and s1.audioBaseGain.woodDropUp or 1

	if woodDropUp.setVolume then
		woodDropUp:setVolume(sfxVolume * woodDropUp2)
	end

	if woodDropUp.isPlaying and woodDropUp:isPlaying() then
		woodDropUp:stop()
	end

	woodDropUp:play()
end

local s19
local s20
local s21
local s22 = {}
local s23
local s24
local s25
local s26
local s27
local s28
local s29
local s30 = {}
local s31 = {}
local s32
local s33
local s34
local s35
local s36
local s37
local s38
local s39
local s40
local s41
local s42
local s43
local s44 = "    extern number time;\n\n    vec4 effect(vec4 color, Image texture, vec2 texture_coords, vec2 screen_coords) {\n        vec4 texColor = Texel(texture, texture_coords);\n        vec2 uv = screen_coords / love_ScreenSize.xy;\n\n        // Continuous low-frequency waves replace the old lattice/hash FBM.\n        // Some low-precision fragment GPUs evaluated the hash in blocks, making\n        // the cloud shade expose square cell boundaries. These inputs remain in\n        // a small numeric range and contain no floor-based grid at all.\n        const float TAU = 6.28318530718;\n        float phase = time * (TAU / 100.0);\n        float cloudField = 0.50;\n        cloudField += 0.22 * sin(TAU * dot(uv, vec2(0.72, 0.31)) + phase);\n        cloudField += 0.14 * sin(TAU * dot(uv, vec2(-0.38, 0.83)) - phase * 2.0 + 1.70);\n        cloudField += 0.08 * sin(TAU * dot(uv, vec2(1.16, -0.54)) + phase * 3.0 + 0.60);\n        float shadow = smoothstep(0.12, 0.88, cloudField);\n\n        vec3 shadowTint = vec3(0.9, 0.9, 1.0);\n        vec3 sunTint = vec3(1.05, 1.02, 0.98);\n\n        vec3 finalRGB = texColor.rgb;\n        // Apply the cloud over the full image. A separate screen-region cutoff,\n        // however soft, can become a visible contour after driver quantization.\n        float shadowAmt = shadow * 0.72;\n        finalRGB = mix(finalRGB * sunTint, finalRGB * shadowTint * 0.7, shadowAmt);\n\n        // Sub-pixel interleaved noise breaks up 8/10-bit gradient bands without\n        // reading as grain at the virtual resolution or after integer scaling.\n        float dither = fract(52.9829189\n            * fract(dot(screen_coords, vec2(0.06711056, 0.00583715)))) - 0.5;\n        finalRGB += vec3(dither * (1.0 / 255.0));\n\n        return vec4(clamp(finalRGB, vec3(0.0), vec3(1.0)), texColor.a) * color;\n    }\n"
local s45
local s46 = "    extern number mixFactor;\n    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n        vec4 texcolor = Texel(tex, tc);\n        vec3 finalRGB = mix(texcolor.rgb, vec3(1.0, 1.0, 1.0), mixFactor);\n        return vec4(finalRGB, texcolor.a) * color;\n    }\n"
local s47
local s48 = "    extern number time;\n    extern vec4 tintColor;\n\n    float colorDist(vec3 c1, vec3 c2) {\n        return length(c1 - c2);\n    }\n\n    vec4 effect(vec4 color, Image texture, vec2 texture_coords, vec2 screen_coords) {\n        // 1. Get original pixel to enforce strict alpha mask boundary\n        vec4 originalColor = Texel(texture, texture_coords);\n        if (originalColor.a < 0.01) {\n            return vec4(0.0);\n        }\n\n        // 2. Sample texture at native resolution for perfectly sharp, crisp pixel art\n        vec4 texColor = Texel(texture, texture_coords);\n        vec3 rgb = texColor.rgb;\n        vec3 finalRGB = rgb;\n\n        // 3. Pixel-perfect original color groups from stage2.png & stage3.png\n        // Group 1: Sky & Pale Highlights (Stage 3 and Stage 2 cave background wall)\n        vec3 sky1 = vec3(178.0/255.0, 165.0/255.0, 146.0/255.0); // B2A592\n        vec3 sky2 = vec3(207.0/255.0, 192.0/255.0, 171.0/255.0); // CFC0AB\n        vec3 sky3 = vec3(228.0/255.0, 204.0/255.0, 183.0/255.0); // E4CCB7\n        vec3 sky4 = vec3(194.0/255.0, 174.0/255.0, 152.0/255.0); // C2AE98\n        vec3 sky5 = vec3(55.0/255.0, 46.0/255.0, 63.0/255.0);    // 372E3F (Stage 2 dominant back wall)\n        vec3 sky6 = vec3(30.0/255.0, 28.0/255.0, 46.0/255.0);    // 1E1C2E (Stage 2 dark back wall)\n\n        // Group 2: Midtone Clay & Ground\n        vec3 mid1 = vec3(203.0/255.0, 158.0/255.0, 114.0/255.0); // CB9E72\n        vec3 mid2 = vec3(175.0/255.0, 133.0/255.0, 102.0/255.0); // AF8566\n        vec3 mid3 = vec3(179.0/255.0, 116.0/255.0, 92.0/255.0);  // B3745C\n        vec3 mid4 = vec3(161.0/255.0, 134.0/255.0, 116.0/255.0); // A18674\n\n        // Group 3: Dark Shadows & Deep Rocks\n        vec3 dark1 = vec3(108.0/255.0, 72.0/255.0, 69.0/255.0);  // 6C4845\n        vec3 dark2 = vec3(134.0/255.0, 122.0/255.0, 112.0/255.0); // 867A70\n        vec3 dark3 = vec3(137.0/255.0, 101.0/255.0, 86.0/255.0);  // 896556\n\n        // 4. Mapped Target Colors (Ultra-Flat Achromatic Silhouette Swap)\n        // Snaps all ground, rocks, shadows, and extra colors to a single flat charcoal black (#141414).\n        // Only the sky is a slightly lighter stone gray (#212121), creating a beautiful flat silhouette relief.\n        // This completely obliterates all internal visual shapes, making the stage totally unrecognizable!\n        vec3 targetSky = vec3(0.13, 0.13, 0.13);   // #212121 (Slightly lighter dark-gray sky)\n        vec3 targetMid = vec3(0.08, 0.08, 0.08);   // #141414 (Flat dark charcoal ground)\n        vec3 targetDark = vec3(0.08, 0.08, 0.08);  // #141414 (Flat dark charcoal shadows)\n\n        float thres = 0.09; // Matching threshold\n\n        // Apply dynamic color swapping\n        if (colorDist(rgb, sky1) < thres || colorDist(rgb, sky2) < thres || colorDist(rgb, sky3) < thres || colorDist(rgb, sky4) < thres || colorDist(rgb, sky5) < thres || colorDist(rgb, sky6) < thres) {\n            finalRGB = targetSky;\n        } else if (colorDist(rgb, mid1) < thres || colorDist(rgb, mid2) < thres || colorDist(rgb, mid3) < thres || colorDist(rgb, mid4) < thres) {\n            finalRGB = targetMid;\n        } else if (colorDist(rgb, dark1) < thres || colorDist(rgb, dark2) < thres || colorDist(rgb, dark3) < thres) {\n            finalRGB = targetDark;\n        } else {\n            // Fallback blend for extra colors - snapped flat to the dark ground color to eliminate all detail\n            finalRGB = targetMid;\n        }\n\n        // 5. Force 100% pure achromatic gray (eliminate any possible color leak/tint)\n        float gray = (finalRGB.r + finalRGB.g + finalRGB.b) / 3.0;\n        finalRGB = vec3(gray);\n\n        // Prevent compiler optimization of uniforms and guarantee strict boundaries using pure achromatic additions\n        float dummy = (tintColor.r + tintColor.g + tintColor.b) * 0.000001 + time * 0.0000001;\n        finalRGB += vec3(dummy);\n\n        return vec4(finalRGB, originalColor.a * color.a);\n    }\n"
local list2 = {}
local s49 = 30
local s50 = 2

function M.getOriginiteAmount()
	return s12
end

function M.setOriginiteAmount(a1)
	s12 = a1 or 0
	total = s12
end

function M.addOriginite(a1)
	s12 = math.max(0, s12 + (a1 or 0))
end

function M.setRunSaves(a1)
	M.stageSelect.runSaves = type(a1) == "table" and a1 or {}
	M.stageSelect.saveSlotRect = nil
	M.stageSelect.saveSlotHovered = false
	M.stageSelect.saveSlotPressed = false
	M.stageSelect.saveSlotPressedProg = 0
	M.stageSelect.saveSlotClickFeedback = 0
end

function M.isEndlessWindow()
	local stageSelect = M.stageSelect

	return stageSelect ~= nil and stageSelect.active == true and stageSelect.endless == true
end

function M._diffCard(diffPressedIdx)
	if M.isEndlessWindow() then
		local endlessCard = M._endlessCard or {}

		if diffPressedIdx == 2 then
			return endlessCard.img, endlessCard.data
		end

		return nil, nil
	end

	if diffPressedIdx == 1 then
		return s32, s35
	end

	if diffPressedIdx == 2 then
		return s33, s36
	end

	return s34, s37
end

function M.endlessRecordText(self, language)
	local ok, res = pcall(string.format, Language.getText("wave_label_fmt", language), tonumber(self.wave) or 0)

	return ok and res or tostring(self.wave or 0)
end

local s51 = {
	"bronze",
	"silver",
	"gold",
	"abyss"
}
local s52 = {
	0.1803921568627451,
	0.13333333333333333,
	0.1843137254901961
}
local s53 = {
	labelGap = 5,
	step = 30,
	medal = 2,
	gap = 7,
	placeGap = 7
}

local function fn3(a1, a2, a3, a4, a5, a6)
	love.graphics.setFont(a1)
	love.graphics.setColor(s52[1], s52[2], s52[3], a6)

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
		love.graphics.print(a2, a3 + item[1], a4 + item[2])
	end

	love.graphics.setColor(a5[1], a5[2], a5[3], a6)
	love.graphics.print(a2, a3, a4)
end

local function fn4(a1, a2)
	M._inkBoxes = M._inkBoxes or setmetatable({}, {
		__mode = "k"
	})

	local inkBoxes = M._inkBoxes[a1]

	if not inkBoxes then
		inkBoxes = {}
		M._inkBoxes[a1] = inkBoxes
	end

	if inkBoxes[a2] then
		return inkBoxes[a2]
	end

	local v1 = math.max(1, a1:getWidth(a2) + 8)
	local v2 = math.max(1, a1:getHeight() + 8)
	local v3 = {
		0,
		0,
		a1:getWidth(a2) - 1,
		a1:getHeight() - 1
	}
	local ok, res = pcall(love.graphics.newCanvas, v1, v2)

	if ok and res then
		love.graphics.push("all")
		love.graphics.setCanvas(res)
		love.graphics.origin()
		love.graphics.setScissor()
		love.graphics.setShader()
		love.graphics.clear(0, 0, 0, 0)
		love.graphics.setFont(a1)
		love.graphics.setColor(1, 1, 1, 1)
		love.graphics.print(a2, 4, 4)
		love.graphics.pop()

		local v4 = res:newImageData()
		local v5 = v1
		local v6 = v2
		local v7 = -1
		local v8 = -1

		for i = 0, v2 - 1 do
			for j = 0, v1 - 1 do
				local pxR, pxG, pxB, pxA = v4:getPixel(j, i)

				if pxA > 0.05 then
					if j < v5 then
						v5 = j
					end

					if v7 < j then
						v7 = j
					end

					if i < v6 then
						v6 = i
					end

					if v8 < i then
						v8 = i
					end
				end
			end
		end

		if v5 <= v7 then
			v3 = {
				v5 - 4,
				v6 - 4,
				v7 - 4,
				v8 - 4
			}
		end

		v4:release()
		res:release()
	end

	inkBoxes[a2] = v3

	return v3
end

function M._updateEndlessMedalHints(a1, a2, a3)
	local stageSelect = M.stageSelect
	local v1 = stageSelect and stageSelect.active and stageSelect.diffActive and stageSelect.phase ~= "leave" and not stageSelect.machineActive and M.isEndlessWindow() and (not M.exitConfirm or not M.exitConfirm.active) and not M.collection.isOpen()

	for k, v in pairs(M._endlessMedalHints or {}) do
		local v2 = v1 and v.seen and v.stage == stageSelect.selectedStage and v.alpha > 0.95
		local v3 = v2 and a2 and a3 and a2 >= v.x and a2 < v.x + v.w and a3 >= v.y and a3 < v.y + v.h

		v.hovered = v3 == true
		v.progress = v.progress + ((v3 and 1 or 0) - v.progress) * (1 - math.exp(-a1 * 14))

		if not v2 then
			v.progress = 0
		end

		v.seen = false
	end
end

function M._markEndlessMedal(a1, selectedStage, a2, a3, a4, a5, a6, a7)
	M._endlessMedalHints = M._endlessMedalHints or {}

	local endlessMedalHints = M._endlessMedalHints
	local v1 = endlessMedalHints[a1] or {
		progress = 0
	}

	endlessMedalHints[a1] = v1
	v1.x, v1.y, v1.w, v1.h = a3, a4, a5, a6
	v1.stage, v1.wave, v1.alpha, v1.seen = selectedStage, a2, a7, true

	if a7 > 0.95 and Controller and Controller.mark then
		Controller.mark("stage", "endless_medal_" .. a1, a3, a4, a5, a6)
	end

	return v1.hovered
end

function M._drawEndlessMedalHints(ui2)
	local stageSelect = M.stageSelect

	if not stageSelect or not stageSelect.active or not stageSelect.diffActive or not M.isEndlessWindow() then
		return
	end

	local language = ui2.menuSettings and ui2.menuSettings.language or "ko"
	local TextFit = require("src.ui.widgets").text_fit

	for i, item in ipairs(s51) do
		local endlessMedalHints = M._endlessMedalHints and M._endlessMedalHints[item]

		if endlessMedalHints and endlessMedalHints.seen and endlessMedalHints.stage == stageSelect.selectedStage and endlessMedalHints.progress > 0.02 then
			local text = Language.getText("endless_medal_wave_hint", language):gsub("{wave}", tostring(endlessMedalHints.wave))
			local font = ui2.font or s2 or love.graphics.getFont()
			local v1 = 6
			local v2 = 4
			local v3 = math.min(ui2.virtual.W - 32, font:getWidth(text) + v1 * 2)
			local v4 = TextFit.fit(text, v3 - v1 * 2, font, {
				maxLines = 2,
				lang = language
			})
			local lines = math.ceil(v4.font:getHeight() * (v4.scale or 1) * #v4.lines + 2 * (#v4.lines - 1) + v2 * 2)
			local v5 = math.floor(math.max(8, math.min(ui2.virtual.W - v3 - 8, endlessMedalHints.x + endlessMedalHints.w / 2 - v3 / 2)))
			local v6 = math.floor(math.max(8, endlessMedalHints.y - lines - 4 + 4 * (1 - endlessMedalHints.progress)))
			local v7 = endlessMedalHints.progress * endlessMedalHints.alpha

			love.graphics.push("all")

			local v8 = {
				0,
				0,
				0,
				0.98 * v7
			}

			if ui2.tooltip and ui2.tooltip.drawPixelRoundedRect then
				ui2.tooltip:drawPixelRoundedRect(v5, v6, v3, lines, v8, nil)
			else
				love.graphics.setColor(v8)
				love.graphics.rectangle("fill", v5, v6, v3, lines)
			end

			love.graphics.setColor(1, 0.9, 0.5, v7)
			TextFit.draw(v4, v5 + v1, v6 + v2, v3 - v1 * 2, lines - v2 * 2, {
				align = "center",
				dy = -1,
				key = "endless_medal_" .. item
			})
			love.graphics.pop()
		end
	end
end

function M._drawEndlessBestLook(selectedStage, a1, a2, a3, scale, scale2, a4, cardH, a5, language)
	local Endless = require("src.game.endless")
	local wave = tonumber(a1 and a1.wave) or 0
	local v1 = math.floor(a3 - cardH * math.abs(scale2) * 0.5 + 0.5)
	local v2 = math.floor(a3 + cardH * math.abs(scale2) * 0.5 + 0.5)
	local v3 = {}

	for i, item in ipairs(Endless.MEDALS) do
		if wave >= item.wave then
			v3[item.id] = true
		end
	end

	local v4 = (#s51 - 1) * s53.step + 12 * s53.medal
	local v5 = math.floor(a2 - 0.5 - v4 / 2 + 0.5)
	local v6 = v1 - s53.gap - 1

	for j, item2 in ipairs(s51) do
		local v7 = M._endlessMedalImage(item2)

		if v7 then
			local v8 = M._markEndlessMedal(item2, selectedStage, Endless.MEDALS[j].wave, v5 + (j - 1) * s53.step, v6 + 1 - 14 * s53.medal, 12 * s53.medal, 14 * s53.medal, a5)

			if v3[item2] then
				love.graphics.setColor(1, 1, 1, a5)
			elseif v8 then
				love.graphics.setColor(0.45, 0.38, 0.5, a5)
			else
				love.graphics.setColor(0.2, 0.16, 0.24, 0.85 * a5)
			end

			love.graphics.draw(v7, v5 + (j - 1) * s53.step - 2 * s53.medal, v6 + 1 - 15 * s53.medal, 0, s53.medal, s53.medal)
		end
	end

	if not a1 then
		M._drawEndlessPlace(selectedStage, a2, v2 + s53.gap, a5, language)

		return
	end

	local text = Language.getText("endless_best_label", language)
	local wave2 = tostring(a1.wave or 0)
	local v9 = fn4(s2, text)
	local v10 = fn4(s2, wave2)
	local v11 = v9[3] - v9[1] + 1
	local v12 = v10[3] - v10[1] + 1
	local v13 = math.floor(a2 - 0.5 - (v11 + s53.labelGap + v12) / 2 + 0.5)
	local v14 = v2 + s53.gap + 1 - math.min(v9[2], v10[2])

	fn3(s2, text, v13 - v9[1], v14, {
		0.84,
		0.76,
		0.66
	}, a5)
	fn3(s2, wave2, v13 + v11 + s53.labelGap - v10[1], v14, {
		1,
		0.86,
		0.45
	}, a5)
	M._drawEndlessPlace(selectedStage, a2, v14 + math.max(v9[4], v10[4]) + s53.placeGap, a5, language)
end

function M._drawEndlessPlace(selectedStage, a1, a2, a3, language, a4)
	local Ranking = require("src.ui.ranking")
	local v1 = Ranking.myPlace(selectedStage, a4)
	local v2 = v1 and Ranking.trophyImage(v1)

	if not v1 or not v2 then
		return
	end

	local v3 = Ranking.menuPlaceHovered(a4)
	local v4, v5 = Language.getText("endless_rank_global_fmt", language):match("^(.-)%%d(.*)$")
	local v6

	v6, v5 = v4 or "", v5 or ""

	local v7 = tostring(v1)
	local v8 = v6 .. v7 .. v5

	local function fn69(a5)
		return _G.measureChineseMixedTextWidth and _G.measureChineseMixedTextWidth(a5, s2) or s2:getWidth(a5)
	end

	local v9 = fn4(s2, v8)
	local v10 = v9[3] - v9[1] + 1
	local v11 = 14 + s53.labelGap + v10 + 4 + 3
	local v12 = math.floor(a1 - 0.5 - v11 / 2 + 0.5)

	love.graphics.setColor(1, 1, 1, a3)
	love.graphics.draw(v2, v12 - 1, a2 - 2 - (v3 and 1 or 0))

	local v13 = v12 + 14 + s53.labelGap - v9[1]
	local v14 = a2 + 2 - v9[2]
	local v15 = v3 and {
		0.96,
		0.9,
		0.82
	} or {
		0.84,
		0.76,
		0.66
	}
	local v16 = v3 and {
		1,
		0.93,
		0.62
	} or {
		1,
		0.86,
		0.45
	}

	fn3(s2, v6, v13, v14, v15, a3)
	fn3(s2, v7, v13 + fn69(v6 .. v7) - fn69(v7), v14, v16, a3)
	fn3(s2, v5, v13 + fn69(v8) - fn69(v5), v14, v15, a3)

	local v17 = a2 + 2 + math.floor((v9[4] - v9[2]) / 2)

	Ranking.drawChevron(v12 + 14 + s53.labelGap + v10 + 4 + (v3 and 1 or 0), v17 - 2, v3 and v16 or v15, a3, true)
	Ranking.setMenuPlace(selectedStage, v12 - 3, a2 - 2, v11 + 6, 16, a3, a4)
end

function M._drawCampaignRecord(selectedStage, diffPressedIdx, a1, a2, scale, cardH, a3)
	if not s2 or not (a3 > 0.02) then
		return
	end

	local language = ui and ui.menuSettings and ui.menuSettings.language or "ko"
	local v1 = math.floor(a2 + cardH * math.abs(scale) * 0.5 + 0.5)
	local runReportCampaignBest = require("src.game.run_report").campaignBest(selectedStage, diffPressedIdx)
	local prevFont = love.graphics.getFont()

	if not not runReportCampaignBest then
		local text = Language.getText("campaign_best_label", language)
		local rankingFormatClear = require("src.ui.ranking").formatClear(runReportCampaignBest)
		local v2 = fn4(s2, text)
		local v3 = fn4(s2, rankingFormatClear)
		local v4 = v2[3] - v2[1] + 1
		local v5 = v3[3] - v3[1] + 1
		local v6 = math.floor(a1 - 0.5 - (v4 + s53.labelGap + v5) / 2 + 0.5)
		local v7 = v1 + s53.gap + 1 - math.min(v2[2], v3[2])

		fn3(s2, text, v6 - v2[1], v7, {
			0.84,
			0.76,
			0.66
		}, a3)
		fn3(s2, rankingFormatClear, v6 + v4 + s53.labelGap - v3[1], v7, {
			1,
			0.86,
			0.45
		}, a3)
		M._drawEndlessPlace(selectedStage, a1, v7 + math.max(v2[4], v3[4]) + s53.placeGap, a3, language, diffPressedIdx)
	else
		M._drawEndlessPlace(selectedStage, a1, v1 + s53.gap, a3, language, diffPressedIdx)
	end

	if prevFont then
		love.graphics.setFont(prevFont)
	end
end

function M._drawEndlessCardRecord(selectedStage, a1, a2, scale, scale2, a3, cardH, a4, a5)
	local Endless = require("src.game.endless")
	local v1 = Endless.best(selectedStage)

	if not s2 or not (a4 > 0.02) then
		return
	end

	local language = ui and ui.menuSettings and ui.menuSettings.language or "ko"
	local prevFont = love.graphics.getFont()

	love.graphics.setFont(s2)
	M._drawEndlessBestLook(selectedStage, v1, a1, a2, scale, scale2, a3, cardH, a4, language)
	love.graphics.setFont(s2)

	local v2 = Endless.recent(selectedStage)

	if a5 and #v2 > 0 then
		local text = Language.getText("endless_recent_label", language)
		local v3 = {}

		for i = 1, math.min(5, #v2) do
			v3[i] = M.endlessRecordText(v2[i], language)
		end

		local v4 = 8
		local v5 = 6
		local height = s2:getHeight() + 4
		local width = s2:getWidth(text)

		for j, item in ipairs(v3) do
			width = math.max(width, s2:getWidth(item))
		end

		local v6 = math.ceil(width + v4 * 2)
		local v7 = math.ceil(v5 * 2 + height * (#v3 + 1) + 2)
		local v8 = ui and ui.virtual and ui.virtual.W or 640
		local v9 = math.floor(a1 + a3 * math.abs(scale) * 0.5 + 8 + 0.5)

		if v9 + v6 > v8 - 8 then
			v9 = math.floor(a1 - a3 * math.abs(scale) * 0.5 - 8 - v6 + 0.5)
		end

		local v10 = math.floor(a2 - v7 * 0.5 + 0.5)
		local v11 = {
			0.06,
			0.05,
			0.08,
			0.92 * a4
		}
		local tooltip = ui and ui.tooltip

		if not tooltip or not tooltip.drawPixelRoundedRect then
			love.graphics.setColor(v11)
			love.graphics.rectangle("fill", v9, v10, v6, v7)
		else
			tooltip:drawPixelRoundedRect(v9, v10, v6, v7, v11, v11)
		end

		love.graphics.setColor(0.84, 0.76, 0.66, a4)
		love.graphics.print(text, v9 + v4, v10 + v5)

		for k, item2 in ipairs(v3) do
			local v12 = v2[k]

			if v1 ~= nil and (v12 == v1 or v12.wave == v1.wave and v12.pct == v1.pct and v12.time == v1.time) then
				love.graphics.setColor(1, 0.86, 0.45, a4)
			else
				love.graphics.setColor(0.95, 0.9, 0.78, a4)
			end

			love.graphics.print(item2, v9 + v4, v10 + v5 + height * k + 2)
		end
	end

	love.graphics.setFont(prevFont)
	love.graphics.setColor(1, 1, 1, 1)
end

function M._endlessMedalImage(a1)
	M._endlessMedals = M._endlessMedals or {}

	local endlessMedals = M._endlessMedals

	if endlessMedals[a1] ~= nil then
		return endlessMedals[a1] or nil
	end

	local v1 = ({
		silver = "silvermedal",
		bronze = "bronzemedal",
		abyss = "diamondmedal",
		gold = "goldmedal"
	})[a1]
	local v2 = false

	if v1 then
		local ok, res = pcall(love.image.newImageData, "src/sprites/icons/menu/" .. v1 .. ".png")

		if ok and res then
			local ok2, res2 = pcall(love.graphics.newImage, res)

			if ok2 and res2 then
				res2:setFilter("nearest", "nearest")

				v2 = res2
			end
		end
	end

	endlessMedals[a1] = v2

	return v2 or nil
end

function M._drawEndlessStageBest(selectedStage, a1, a2, a3, a4, a5, width, height, a6)
	if a6 <= 0.02 then
		return
	end

	local Endless = require("src.game.endless")
	local v1 = Endless.best(selectedStage)
	local wave = tonumber(v1 and v1.wave) or 0

	love.graphics.push()
	love.graphics.translate(a1, a2)
	love.graphics.rotate(a3 or 0)
	love.graphics.scale(a4, a5)
	love.graphics.setColor(1, 1, 1, a6)

	local count = 0

	for i, item in ipairs(Endless.MEDALS) do
		local v2 = wave >= item.wave and M._endlessMedalImage(item.id)

		if v2 then
			local imgW, imgH = v2:getDimensions()

			love.graphics.draw(v2, -width * 0.5 + 21 + count * 16, -height * 0.5 + 24, 0, 1.8, 1.8, imgW * 0.5, imgH * 0.5)

			count = count + 1
		end
	end

	love.graphics.pop()
	love.graphics.setColor(1, 1, 1, 1)
end

function M.getRunSave(selectedStage)
	local v1 = math.max(1, math.floor(tonumber(selectedStage or 1) or 1))

	if M.isEndlessWindow() then
		return require("src.game.endless").slot(v1)
	end

	local runSaves = M.stageSelect and M.stageSelect.runSaves

	return type(runSaves) == "table" and runSaves[v1] or nil
end

local s54
local s55
local s56
local s57
local s58 = false
local s59
local s60 = 0
local s61 = "https://discord.com/invite/XthPFC9thw"

local function fn5(a1, a2, a3)
	if not a1.rect then
		return false
	end

	local v1 = s60
	local v2 = a1.rect.x - v1
	local v3 = a1.rect.y - v1
	local v4 = a1.rect.w + v1 * 2
	local v5 = a1.rect.h + v1 * 2

	return v2 <= a2 and a2 <= v2 + v4 and v3 <= a3 and a3 <= v3 + v5
end

local function fn6(a1, a2, a3)
	local v1
	local huge = math.huge

	for i, item in ipairs(a1) do
		if fn5(item, a2, a3) then
			local rect = item.rect
			local v2 = rect.x + rect.w * 0.5
			local v3 = rect.y + rect.h * 0.5
			local v4 = a2 - v2
			local v5 = a3 - v3
			local distSq = v4 * v4 + v5 * v5

			if distSq < huge then
				huge = distSq
				v1 = i
			end
		end
	end

	return v1
end

local function fn7(a1, img5, text, a2, a3, iconScreenCy)
	local iconScale = tonumber(a1.iconScale) or tonumber(a1.drawMul) or 1.5
	local labelGapPx = tonumber(a1.labelGapPx) or 6
	local labelScale = tonumber(a1.labelScale) or 1.1
	local imgW, imgH = img5:getDimensions()
	local width = a2:getWidth(text)
	local v1 = width * labelScale
	local height = a2:getHeight() * labelScale
	local v2 = imgW * iconScale
	local v3 = imgH * iconScale

	return {
		iconScreenCx = a3,
		iconScreenCy = iconScreenCy,
		hitBlockW = math.max(v2, v1),
		hitBlockH = v3 + labelGapPx + height,
		idleIconW = v2,
		idleIconH = v3,
		iconBaseScale = iconScale,
		labelGap = labelGapPx,
		labelScale = labelScale,
		labelOffsetX = tonumber(a1.labelOffsetX) or 0,
		localLabelY = v3 / 2 + labelGapPx,
		rawTextW = width,
		texHalfW = imgW / 2,
		texHalfH = imgH / 2
	}
end

local function fn8(a1, a2, gapFromCollectionPx, img5, mainMenuAchievementButton)
	local iconScale = tonumber(mainMenuAchievementButton.iconScale) or tonumber(mainMenuAchievementButton.drawMul) or 1.5
	local dimensions = img5:getDimensions() * iconScale
	local v1 = tonumber(gapFromCollectionPx) or 24

	return math.floor(a1.iconScreenCx + a2 / 2 + v1 + dimensions / 2 + (tonumber(mainMenuAchievementButton.offsetX) or 0)), dimensions
end

local function fn9(a1, img5, text, a2, a3, a4, a5, a6)
	local v1 = a5 or 0
	local v2 = a6 and a3 * 0.55 or a3

	love.graphics.push()
	love.graphics.translate(a1.iconScreenCx + v1, a1.iconScreenCy)
	love.graphics.scale(a4, a4)
	love.graphics.setColor(1, 1, 1, v2)

	local imgW, imgH = img5:getDimensions()

	love.graphics.draw(img5, 0, 0, 0, a1.iconBaseScale, a1.iconBaseScale, math.floor(imgW / 2), math.floor(imgH / 2))
	love.graphics.print(text, a1.labelOffsetX, a1.localLabelY, 0, a1.labelScale, a1.labelScale, a1.rawTextW * 0.5, 0)
	love.graphics.pop()

	local weight = a1.hitBlockW * a4
	local v3 = a1.hitBlockH * a4

	return {
		x = a1.iconScreenCx - weight / 2,
		y = math.floor(a1.iconScreenCy - a1.idleIconH / 2 * a4),
		w = weight,
		h = v3
	}
end

local function fn10(a1, rect, a2, a3, a4, a5, rng)
	a1 = a1 or {
		scale = 1
	}

	if not rect then
		return a1
	end

	local v1 = a5 == 0 and a3 >= rect.x and a3 <= rect.x + rect.w and a4 >= rect.y and a4 <= rect.y + rect.h

	if v1 and rng then
		rng()
	end

	local v2 = 1

	if a1.pressed and a5 == 0 then
		v2 = 0.9130434782608696
		a1.scale = a1.scale + (v2 - a1.scale) * math.min(1, a2 * 20)
	elseif v1 then
		v2 = 1.1304347826086958
		a1.scale = a1.scale + (v2 - a1.scale) * math.min(1, a2 * 12)
	else
		a1.scale = a1.scale + (v2 - a1.scale) * math.min(1, a2 * 10)
	end

	if a5 > 0 then
		a1.pressed = false
	end

	return a1
end

M.stageSelect = {
	diffTargetY = 0,
	diffY = 0,
	saveSlotHovered = false,
	pageTo = 1,
	pageFrom = 1,
	pageSlideDir = 0,
	pageSlideDur = 0.56,
	pageSlideT = 0,
	stagePage = 1,
	maxStages = 6,
	hoverGraceT = 0,
	phase = "idle",
	diffActive = false,
	saveSlotPressed = false,
	active = false,
	saveSlotPressedProg = 0,
	saveSlotClickFeedback = 0,
	y = 0,
	snapEps = 0.5,
	v = 0,
	targetY = 0,
	saveSlotHoverProg = 0,
	saveSlotAppearTimer = 0,
	saveSlotAppearProg = 0,
	diffV = 0,
	pageArrow = {
		scale = 1,
		hovered = false
	},
	back = {
		alphaVel = 0,
		pressed = false,
		alpha = 0,
		scale = 0.9
	},
	runSaves = {}
}
M._menuFadeAlpha = 1
M._menuLogoOffsetY = 0
M._menuButtonsOffsetY = 0
M._stageSelectFlow = {
	t = 0,
	hideDur = 0.3,
	active = false,
	showDur = 0.22,
	phase = "idle",
	floatButtonsPx = 18,
	floatLogoPx = 18,
	gapDur = 0.02
}

local function fn11(stagePage, a1, a2)
	if stagePage < a1 then
		return a1
	end

	if a2 < stagePage then
		return a2
	end

	return stagePage
end

local function fn12()
	local v1 = 32
	local v2 = ui

	if v2 and v2.battle and v2.battle.allySize32 and v2.battle.allySize32 > 0 then
		local allySize32 = math.max(v1, math.floor(v2.battle.allySize32 / v1) * v1)

		return math.max(1, math.floor(allySize32 / v1))
	end

	return 2
end

local function fn13(a1, a2, stagePage)
	return a1 + (a2 - a1) * fn11(stagePage, 0, 1)
end

local function fn14(stagePage)
	stagePage = fn11(stagePage, 0, 1)

	return 1 - (1 - stagePage)^3
end

local function fn15(stagePage)
	stagePage = fn11(stagePage, 0, 1)

	if not (stagePage < 0.5) then
		return 1 - (-2 * stagePage + 2)^3 / 2
	else
		return 4 * stagePage * stagePage * stagePage
	end
end

local s62 = {
	outDur = 0.48,
	totalDur = 0.72,
	state = "done",
	y = -80,
	targetY = 25,
	t = 0,
	startY = -80,
	direction = "in",
	overshoot = 5
}

local function fn16(a1, a2)
	if not a1 or a1.state ~= "anim" then
		return a1 and (a1.y or a1.targetY or 0) or 0, 1
	end

	a1.t = (a1.t or 0) + (a2 or 0)

	local totalDur = math.min(1, a1.t / math.max(0.001, a1.totalDur or 0.9))
	local v1 = (a1.targetY or 0) - (a1.startY or 0) + (a1.overshoot or 0)

	if not (totalDur < 0.7) then
		local v2 = (totalDur - 0.7) / 0.3
		local v3 = v2 * v2 * (3 - 2 * v2)

		a1.y = (a1.startY or 0) + v1 - (a1.overshoot or 0) * v3
	else
		local v4 = totalDur / 0.7
		local v5 = 1 - math.pow(1 - v4, 2)

		a1.y = (a1.startY or 0) + v1 * v5
	end

	if totalDur >= 1 then
		a1.state = "idle"
		a1.y = a1.targetY or 0
	end

	local v6 = fn11(totalDur * 1.35, 0, 1)

	return a1.y, v6
end

local function fn17(difficultyTitle)
	difficultyTitle = difficultyTitle or {}
	s62.startY = tonumber(difficultyTitle.startY) or -80
	s62.targetY = tonumber(difficultyTitle.targetY) or 25
	s62.totalDur = tonumber(difficultyTitle.totalDur) or 0.72
	s62.outDur = tonumber(difficultyTitle.outDur) or 0.48
	s62.overshoot = tonumber(difficultyTitle.overshoot) or 5
end

local function fn18(a1)
	if not a1 then
		return 0.72
	end

	if a1.direction == "out" then
		return math.max(0.001, a1.outDur or a1.totalDur or 0.48)
	end

	return math.max(0.001, a1.totalDur or 0.72)
end

local function fn19(a1, a2)
	local startY = a1.startY or 0
	local targetY = a1.targetY or 0
	local overshoot = a1.overshoot or 0
	local v1 = targetY - startY + overshoot

	if a2 < 0.7 then
		local v2 = a2 / 0.7

		return startY + v1 * (1 - math.pow(1 - v2, 2))
	end

	local v3 = (a2 - 0.7) / 0.3
	local v4 = v3 * v3 * (3 - 2 * v3)

	return startY + v1 - overshoot * v4
end

local function fn20(a1, a2)
	a2 = math.min(1, math.max(0, a2 or 0))

	if a1.direction == "out" then
		local targetY = a1.targetY or 0
		local startY = a1.startY or 0
		local v1 = a2 * a2 * (3 - 2 * a2)

		return targetY + (startY - targetY) * v1, 1 - v1
	end

	return fn19(a1, a2), fn11(a2 * 1.35, 0, 1)
end

local function fn21(difficultyTitle)
	fn17(difficultyTitle)

	s62.direction = "in"
	s62.t = 0
	s62.state = "anim"
	s62.y = s62.startY
end

local function fn22(difficultyTitle)
	fn17(difficultyTitle)

	s62.direction = "out"
	s62.t = 0
	s62.state = "anim"
	s62.y = s62.targetY
end

local function fn23(a1, a2)
	if not a1 then
		return 0, 0
	end

	if a1.state == "done" then
		return a1.y or a1.startY or 0, 0
	end

	if a1.state == "idle" then
		return a1.y or a1.targetY or 0, 1
	end

	if a1.state ~= "anim" then
		return a1.y or 0, 0
	end

	a1.t = (a1.t or 0) + (a2 or 0)

	local v1 = math.min(1, a1.t / fn18(a1))
	local v2, v3 = fn20(a1, v1)

	a1.y = v2

	if v1 >= 1 then
		if a1.direction ~= "out" then
			a1.state = "idle"
			a1.y = a1.targetY or 0
			v3 = 1
		else
			a1.state = "done"
			a1.y = a1.startY or 0
			v3 = 0
		end
	end

	return a1.y, v3
end

local function fn24(a1)
	if not a1 then
		return 0
	end

	if a1.state == "idle" then
		return 1
	end

	if a1.state == "done" then
		return 0
	end

	if a1.state ~= "anim" then
		return 0
	end

	local v1 = math.min(1, (a1.t or 0) / fn18(a1))
	local v2, v3 = fn20(a1, v1)

	return v3
end

local function fn25(stageSelect)
	if not stageSelect or not stageSelect.active then
		return false
	end

	local selectedStage = math.floor(tonumber(stageSelect.selectedStage or 0) or 0)

	if not s22[selectedStage] then
		return false
	end

	return stageSelect.diffActive or s62.state == "anim"
end

local function fn26(a1, a2, a3, a4, y0, a5, a6, a7)
	if not a1 then
		return false
	end

	a5 = tonumber(a5 or 1) or 1

	if a5 <= 0 then
		return false
	end

	a6 = math.max(0, math.floor(tonumber(a6 or 0) or 0))
	a7 = tonumber(a7 or 0.05) or 0.05

	local v1 = (a2 - a4) / a5
	local v2 = (a3 - y0) / a5
	local v3 = math.floor(v1)
	local v4 = math.floor(v2)
	local width = a1:getWidth()
	local height = a1:getHeight()

	for i = -a6, a6 do
		local v5 = v4 + i

		if v5 >= 0 and v5 < height then
			for j = -a6, a6 do
				local v6 = v3 + j

				if v6 >= 0 and v6 < width then
					local pxR, pxG, pxB, pxA = a1:getPixel(v6, v5)

					if a7 < (pxA or 0) then
						return true
					end
				end
			end
		end
	end

	return false
end

local s63

local function fn27()
	if s63 then
		return s63
	end

	local v1 = "                extern vec2 texelStep;      // texture coord offset equal to 1 screen pixel\n                extern vec4 outlineColor;   // RGBA\n                extern float threshold;     // alpha threshold\n                extern float radiusPx;      // outline radius in px (1=1px)\n                vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc){\n                    float a0 = Texel(tex, tc).a;\n                    if (a0 <= threshold){\n                        vec2 s = texelStep;\n                        float a1 = Texel(tex, tc + vec2( s.x, 0.0)).a;\n                        float a2 = Texel(tex, tc + vec2(-s.x, 0.0)).a;\n                        float a3 = Texel(tex, tc + vec2(0.0,  s.y)).a;\n                        float a4 = Texel(tex, tc + vec2(0.0, -s.y)).a;\n                        float a5 = Texel(tex, tc + vec2( s.x,  s.y)).a;\n                        float a6 = Texel(tex, tc + vec2(-s.x, -s.y)).a;\n                        float a7 = Texel(tex, tc + vec2( s.x, -s.y)).a;\n                        float a8 = Texel(tex, tc + vec2(-s.x,  s.y)).a;\n                        float neighbor = max(max(max(a1,a2),max(a3,a4)), max(max(a5,a6),max(a7,a8)));\n                        if (radiusPx > 1.5){\n                            vec2 t = s * 2.0;\n                            float b1 = Texel(tex, tc + vec2( t.x, 0.0)).a;\n                            float b2 = Texel(tex, tc + vec2(-t.x, 0.0)).a;\n                            float b3 = Texel(tex, tc + vec2(0.0,  t.y)).a;\n                            float b4 = Texel(tex, tc + vec2(0.0, -t.y)).a;\n                            float b5 = Texel(tex, tc + vec2( t.x,  t.y)).a;\n                            float b6 = Texel(tex, tc + vec2(-t.x, -t.y)).a;\n                            float b7 = Texel(tex, tc + vec2( t.x, -t.y)).a;\n                            float b8 = Texel(tex, tc + vec2(-t.x,  t.y)).a;\n                            float neighbor2 = max(max(max(b1,b2),max(b3,b4)), max(max(b5,b6),max(b7,b8)));\n                            neighbor = max(neighbor, neighbor2);\n                            // The cells between those rays (1-2 and 2-1 away): without them the\n                            // ring had a hole every other cell along a slanted edge.\n                            float k1 = Texel(tex, tc + vec2( s.x,  t.y)).a;\n                            float k2 = Texel(tex, tc + vec2(-s.x,  t.y)).a;\n                            float k3 = Texel(tex, tc + vec2( s.x, -t.y)).a;\n                            float k4 = Texel(tex, tc + vec2(-s.x, -t.y)).a;\n                            float k5 = Texel(tex, tc + vec2( t.x,  s.y)).a;\n                            float k6 = Texel(tex, tc + vec2(-t.x,  s.y)).a;\n                            float k7 = Texel(tex, tc + vec2( t.x, -s.y)).a;\n                            float k8 = Texel(tex, tc + vec2(-t.x, -s.y)).a;\n                            neighbor = max(neighbor, max(max(max(k1,k2),max(k3,k4)), max(max(k5,k6),max(k7,k8))));\n                        }\n                        if (neighbor > threshold){ return outlineColor; }\n                    }\n                    return vec4(0.0);\n                }\n        "

	s63 = love.graphics.newShader(v1)

	return s63
end

local function fn28(ui2, stageSelect, a1)
	if not ui2 or not ui2.virtual or not stageSelect or not s19 or not s26 then
		return nil
	end

	local stageCards = ui2 and ui2.stageSelectOverlay and ui2.stageSelectOverlay.stageCards or nil

	if stageCards and stageCards.enabled == false then
		return nil
	end

	local width = s19:getWidth()
	local height = s19:getHeight()
	local v1 = ui2 and ui2.virtual and ui2.virtual.H or 720
	local alpha = fn11(((stageSelect.y or 0) + v1) / math.max(1, v1), 0, 1)

	if alpha <= 0.001 then
		return nil
	end

	local scale = ui2 and ui2.scale or 1
	local gapPx = math.floor((stageCards and stageCards.gapPx or 18) * scale + 0.5)
	local offsetX = math.floor((stageCards and stageCards.offsetX or 0) * scale + 0.5)
	local offsetY = math.floor((stageCards and stageCards.offsetY or 0) * scale + 0.5)
	local width2 = s26:getWidth()
	local height2 = s26:getHeight()
	local v2 = 3
	local v3 = math.floor(math.min(64 * scale, width * 0.12) + 0.5)
	local v4 = math.floor(math.min(220 * scale, height * 0.4) + 0.5)
	local v5 = math.floor(math.min(70 * scale, height * 0.14) + 0.5)
	local v6 = v3
	local v7 = a1 + v4
	local v8 = math.max(1, width - v3 * 2)
	local v9 = math.max(1, height - v4 - v5)
	local scale2 = 1
	local v10 = v2 * width2 * scale2 + (v2 - 1) * gapPx
	local v11 = math.floor(v6 + (v8 - v10) * 0.5 + offsetX + 0.5)
	local v12 = math.floor(v7 + (v9 - height2 * scale2) * 0.5 + offsetY + 0.5)

	return {
		alpha = alpha,
		x0 = v11,
		y0 = v12,
		cardW = width2,
		cardH = height2,
		cols = v2,
		gap = gapPx,
		scale = scale2
	}
end

local s64

local function fn29(stageSelect)
	local stagePage = math.floor(tonumber(stageSelect and stageSelect.stagePage or 1) or 1)

	return fn11(stagePage, 1, 2)
end

local function fn30(stageSelect, a1)
	return (fn29(stageSelect) - 1) * 3 + (a1 or 1)
end

local function fn31(selectedStage)
	selectedStage = math.floor(tonumber(selectedStage or 0) or 0)

	return s30[selectedStage], s31[selectedStage]
end

local function fn32(ui2, selectedStage)
	if not ui2 or not ui2.stageSelectOverlay then
		return nil
	end

	if selectedStage == 1 then
		return ui2.stageSelectOverlay.stage1Title
	elseif selectedStage == 2 then
		return ui2.stageSelectOverlay.stage2Title
	elseif selectedStage == 3 then
		return ui2.stageSelectOverlay.stage3Title
	elseif selectedStage == 4 then
		return ui2.stageSelectOverlay.stage4Title
	end

	return {
		offsetY = -4,
		yPx = 194,
		offsetX = 0,
		scale = 1.15,
		enabled = true
	}
end

local function fn33(ui2, selectedStage)
	if not s64(selectedStage) then
		return "???"
	end

	local language = ui2 and ui2.menuSettings and ui2.menuSettings.language or "ko"
	local v1 = fn32(ui2, selectedStage)

	if v1 and v1.text then
		return Language.getText(v1.text, language)
	end

	if selectedStage == 1 then
		return Language.getText("menu_stage_1_title", language)
	end

	local v2 = "menu_stage_name_" .. tostring(selectedStage)
	local text = Language.getText(v2, language)

	if text == v2 then
		text = "Stage " .. tostring(selectedStage)
	end

	return text
end

local function fn34(ui2, stageSelect, a1)
	if not ui2 or not stageSelect or not a1 or not s24 or not s23 then
		return nil
	end

	local v1 = fn29(stageSelect) == 1 and 1 or -1
	local title = ui2.stageSelectOverlay and ui2.stageSelectOverlay.title or {}
	local scale = tonumber(title.spriteScale or title.scale or 1) or 1
	local v2 = math.max(1, s23:getHeight() * scale * 1.15)
	local imgW, imgH = s24:getDimensions()
	local scale2 = v2 / math.max(1, imgH)
	local weight = imgW * scale2
	local v3 = imgH * scale2
	local v4 = math.floor(0 * (ui2 and ui2.scale or 1) + 0.5)
	local x0 = a1.x0
	local v5 = a1.x0 + (a1.cols or 3) * a1.cardW * a1.scale + ((a1.cols or 3) - 1) * a1.gap
	local stagePage = v1 == 1 and v5 + v4 + weight * 0.5 or x0 - v4 - weight * 0.5

	if s19 then
		local width = s19:getWidth()

		stagePage = fn11(stagePage, weight * 0.5 + 8, width - weight * 0.5 - 8)
	end

	local v6 = a1.y0 + a1.cardH * a1.scale * 0.5

	return {
		x = stagePage - weight * 0.5,
		y = v6 - v3 * 0.5,
		w = weight,
		h = v3,
		cx = stagePage,
		cy = v6,
		scale = scale2,
		dir = v1
	}
end

local function fn35(stageSelect)
	local pageSlideDur = math.max(0.001, tonumber(stageSelect.pageSlideDur or 0.28) or 0.28)

	return 1 - fn11((stageSelect.pageSlideT or 0) / pageSlideDur, 0, 1)
end

local function fn36(ui2, stageSelect, a1)
	if not ui2 or not stageSelect or not a1 then
		return {}
	end

	local v1 = ui2.virtual and ui2.virtual.W or 1280
	local gap = math.min(v1 * 0.42, a1.cardW * a1.scale * 1.65 + a1.gap + 36 * (ui2 and ui2.scale or 1))
	local pageSlideDir = tonumber(stageSelect.pageSlideDir or 0) or 0

	if (stageSelect.pageSlideT or 0) <= 0 or pageSlideDir == 0 then
		return {
			{
				alpha = 1,
				x = 0,
				scale = 1,
				page = fn29(stageSelect)
			}
		}
	end

	local v2 = fn15(fn35(stageSelect))
	local alpha = math.max(0, 1 - v2 * 1.8)
	local alpha2 = fn11((v2 - 0.08) / 0.72, 0, 1)
	local v3 = -pageSlideDir * gap * v2
	local v4 = pageSlideDir * gap * (1 - v2)
	local v5 = {
		{
			y = 0,
			page = stageSelect.pageFrom or fn29(stageSelect),
			x = v3,
			alpha = alpha,
			scale = 1 - 0.035 * v2
		},
		{
			y = 0,
			page = stageSelect.pageTo or fn29(stageSelect),
			x = v4,
			alpha = alpha2,
			scale = 0.965 + 0.035 * v2
		}
	}

	if (v5[1].page or 1) < 1 then
		table.remove(v5, 1)
	end

	if (v5[#v5].page or 1) < 1 then
		table.remove(v5, #v5)
	end

	return v5
end

local function fn37(stageSelect)
	if not stageSelect then
		return 1
	end

	if (stageSelect.pageSlideT or 0) <= 0 or (stageSelect.pageSlideDir or 0) == 0 then
		return fn29(stageSelect)
	end

	local v1 = fn15(fn35(stageSelect))
	local pageFrom = tonumber(stageSelect.pageFrom or fn29(stageSelect)) or 1

	return pageFrom + ((tonumber(stageSelect.pageTo or fn29(stageSelect)) or pageFrom) - pageFrom) * v1
end

local function fn38(stageSelect, a1)
	if not stageSelect then
		return
	end

	local v1 = fn29(stageSelect)

	a1 = fn11(math.floor(tonumber(a1 or v1) or v1), 1, 2)

	if a1 == v1 then
		return
	end

	stageSelect.pageFrom = v1
	stageSelect.pageTo = a1
	stageSelect.stagePage = a1
	stageSelect.pageSlideDir = v1 < a1 and 1 or -1
	stageSelect.pageSlideT = stageSelect.pageSlideDur or 0.28
	stageSelect.hoveredIndex = nil
	stageSelect.pressedIndex = nil
	stageSelect.stageRects = nil
	stageSelect.hoverGraceT = 0
end

function M.padStagePage(a1)
	local stageSelect = M.stageSelect

	if not stageSelect or not stageSelect.active or stageSelect.diffActive or stageSelect.phase == "leave" then
		return false
	end

	if (stageSelect.pageSlideT or 0) > 0 or not stageSelect.pageArrow or not stageSelect.pageArrow.rect then
		return false
	end

	local v1 = fn29(stageSelect)
	local v2 = fn11(v1 + (a1 or 0), 1, 2)

	if v2 == v1 then
		return false
	end

	if sound2 then
		if sound2:isPlaying() then
			sound2:stop()
		end

		sound2:play()
	end

	fn38(stageSelect, v2)

	return true
end

local function fn39(ui2, a1)
	if not ui2 or not ui2.virtual or not s19 or not s32 then
		return nil
	end

	local scale = ui2 and ui2.scale or 1
	local width = s19:getWidth()
	local height = s19:getHeight()

	if not ui2 or not ui2.virtual or not ui2.virtual.H then
		local v1 = 720
	end

	local width2 = s32:getWidth()
	local height2 = s32:getHeight()
	local v2 = 3
	local difficultySelect = ui2 and ui2.stageSelectOverlay and ui2.stageSelectOverlay.difficultySelect or {}
	local gapPx = math.floor((difficultySelect.gapPx or 18) * scale + 0.5)
	local offsetX = math.floor((difficultySelect.offsetX or 0) * scale + 0.5)
	local offsetY = math.floor((difficultySelect.offsetY or 0) * scale + 0.5)
	local v3 = math.floor(math.min(64 * scale, width * 0.12) + 0.5)
	local v4 = math.floor(math.min(220 * scale, height * 0.4) + 0.5)
	local v5 = math.floor(math.min(70 * scale, height * 0.14) + 0.5)
	local v6 = v3
	local v7 = a1 + v4
	local v8 = math.max(1, width - v3 * 2)
	local v9 = math.max(1, height - v4 - v5)
	local scale2 = tonumber(difficultySelect.scale or 1)
	local v10 = v2 * width2 * scale2 + (v2 - 1) * gapPx
	local v11 = math.floor(v6 + (v8 - v10) * 0.5 + offsetX + 0.5)
	local v12 = math.floor(v7 + (v9 - height2 * scale2) * 0.5 + offsetY + 0.5)

	return {
		x0 = v11,
		y0 = v12,
		cardW = width2,
		cardH = height2,
		cols = v2,
		gap = gapPx,
		scale = scale2
	}
end

local function fn40(ui2)
	if not ui2 or not ui2.virtual or not s41 then
		return nil
	end

	local runSaveSlot = ui2.stageSelectOverlay and ui2.stageSelectOverlay.runSaveSlot or {}
	local scale = math.max(0.5, tonumber(runSaveSlot.scale or 1.5) or 1.5)
	local imgW, imgH = s41:getDimensions()
	local v1 = ui2.virtual.W or 1280
	local v2 = ui2.virtual.H or 720
	local v3 = math.floor((v1 - imgW * scale) * 0.5 + (tonumber(runSaveSlot.offsetX or 0) or 0) + 0.5)
	local v4 = math.floor(v2 - imgH * scale - (tonumber(runSaveSlot.bottomMargin or 42) or 42) + (tonumber(runSaveSlot.offsetY or 0) or 0) + 0.5)

	return {
		x = v3,
		y = v4,
		w = imgW * scale,
		h = imgH * scale,
		scale = scale
	}
end

local function fn41(ui2, stageSelect, a1, a2, a3)
	if not ui2 or not stageSelect or not stageSelect.active then
		return nil
	end

	local v1 = math.floor((stageSelect.y or 0) + 0.5)
	local v2 = fn28(ui2, stageSelect, v1)

	if not v2 then
		return nil
	end

	for i = 1, v2.cols or 3 do
		local v3 = v2.x0 + (i - 1) * (v2.cardW * v2.scale + v2.gap)
		local y0 = v2.y0
		local v4 = fn30(stageSelect, i)
		local v5, v6 = fn31(v4)
		local v7
		local y1

		if v5 then
			local width = v5:getWidth()
			local height = v5:getHeight()

			v7 = math.floor(v3 + (v2.cardW * v2.scale - width * v2.scale) * 0.5 + 0.5)
			y1 = math.floor(y0 + (v2.cardH * v2.scale - height * v2.scale) * 0.5 + 0.5)
		end

		local v8 = i == 1 and s28 or s29

		if v8 then
			if fn26(v8, a1, a2, v3, y0, v2.scale, 3, 0.05) then
				return i
			end

			if v6 and v7 and y1 and fn26(v6, a1, a2, v7, y1, v2.scale, 3, 0.05) then
				return i
			end
		else
			local v9 = v2.cardW * v2.scale
			local v10 = v2.cardH * v2.scale

			if v3 <= a1 and a1 <= v3 + v9 and y0 <= a2 and a2 <= y0 + v10 then
				return i
			end
		end
	end

	return nil
end

local function fn42(a1, a2)
	if not a1 or not a1.virtual then
		return
	end

	local stageSelect = M.stageSelect

	stageSelect.active = true
	stageSelect.phase = "enter"
	stageSelect.selectedStage = nil
	stageSelect.stageRects = nil
	stageSelect.pressedIndex = nil
	stageSelect.hoveredIndex = nil
	stageSelect.hoverProg = nil
	stageSelect.pressedProg = nil
	stageSelect.clickFeedbacks = nil
	stageSelect.shakeFeedbacks = nil
	stageSelect.hoverGraceT = 0
	stageSelect.stagePage = 1
	stageSelect.pagePressed = nil
	stageSelect.pageSlideT = 0
	stageSelect.pageSlideDir = 0
	stageSelect.pageFrom = 1
	stageSelect.pageTo = 1
	stageSelect.pageArrow = stageSelect.pageArrow or {
		scale = 1,
		hovered = false
	}
	stageSelect.pageArrow.rect = nil
	stageSelect.pageArrow.hovered = false
	stageSelect.pageArrow.scale = 1
	stageSelect.diffActive = false
	stageSelect.machineActive = false
	stageSelect.machineClosing = false
	stageSelect.endless = a2 and a2.endless == true or stageSelect.pendingEndless == true
	stageSelect.pendingEndless = nil

	require("src.ui.flow").machine_select.reset()

	stageSelect.diffY = a1.virtual.H
	stageSelect.diffTargetY = a1.virtual.H
	stageSelect.diffV = 0
	stageSelect.diffAppearT = 0
	stageSelect.diffAppearProg = {
		0,
		0,
		0
	}
	stageSelect.saveSlotAppearTimer = 0
	stageSelect.saveSlotAppearProg = 0
	stageSelect.saveSlotRect = nil
	stageSelect.saveSlotHovered = false
	stageSelect.saveSlotPressed = false
	stageSelect.saveSlotHoverProg = 0
	stageSelect.saveSlotPressedProg = 0
	stageSelect.saveSlotClickFeedback = 0

	if stageSelect.back then
		stageSelect.back.pressed = false
		stageSelect.back.scale = 0.9
		stageSelect.back.rect = nil
	end

	stageSelect.y = -a1.virtual.H
	stageSelect.targetY = 0
	stageSelect.v = 0
	stageSelect._dropSfxT = 0.2
	stageSelect._dropSfxPlayed = false
	stageSelect.titleAlpha = nil

	if a2 and a2.fromMode then
		stageSelect.y = 0
		stageSelect._dropSfxT = nil
		stageSelect.pageFrom = 0
		stageSelect.pageTo = 1
		stageSelect.pageSlideDir = 1
		stageSelect.pageSlideT = stageSelect.pageSlideDur or 0.28
		stageSelect.titleAlpha = 0

		if stageSelect.back then
			stageSelect.back.alpha = 1
			stageSelect.back.scale = 0.9
		end
	end
end

local function fn43(a1)
	if not a1 or not a1.virtual then
		return
	end

	local stageSelect = M.stageSelect

	if not stageSelect or not stageSelect.active then
		return
	end

	if stageSelect.machineActive then
		if require("src.ui.flow").machine_select.closePicker() then
			return
		end

		if M._closeMachineSelect() and sound2 then
			if sound2:isPlaying() then
				sound2:stop()
			end

			sound2:play()
		end

		return
	end

	if stageSelect.diffActive then
		if s22[math.floor(tonumber(stageSelect.selectedStage or 0) or 0)] then
			fn22(a1.stageSelectOverlay and a1.stageSelectOverlay.difficultyTitle or nil)
		end

		stageSelect.diffActive = false
		stageSelect.diffTargetY = a1.virtual.H
		stageSelect.diffClosing = true

		if sound2 then
			if sound2:isPlaying() then
				sound2:stop()
			end

			sound2:play()
		end

		return
	end

	if stageSelect.phase == "tomode" then
		return
	end

	if require("src.ui.flow").mode_select.isParked() and require("src.ui.flow").mode_select.look() == "B" then
		stageSelect.phase = "tomode"
		stageSelect.pageFrom = fn29(stageSelect)
		stageSelect.pageTo = 0
		stageSelect.pageSlideDir = -1
		stageSelect.pageSlideT = stageSelect.pageSlideDur or 0.28
		stageSelect.titleAlpha = stageSelect.titleAlpha or 1
		stageSelect.pressedIndex = nil
		stageSelect.stageRects = nil
		stageSelect.hoveredIndex = nil
		stageSelect.hoverGraceT = 0

		if stageSelect.back then
			stageSelect.back.pressed = false
		end

		require("src.ui.flow").mode_select.resume()

		return
	end

	local v1 = a1.virtual.H

	stageSelect.phase = "leave"
	stageSelect.targetY = -v1

	fn2()

	stageSelect.pressedIndex = nil
	stageSelect.stageRects = nil
	stageSelect.hoveredIndex = nil
	stageSelect.hoverProg = nil
	stageSelect.hoverGraceT = 0

	if stageSelect.back then
		stageSelect.back.pressed = false
	end
end

local function fn44(a1)
	local stageSelectFlow = M._stageSelectFlow

	if not stageSelectFlow then
		return
	end

	if M.stageSelect and M.stageSelect.active then
		return
	end

	stageSelectFlow.active = true
	stageSelectFlow.phase = "hide"
	stageSelectFlow.t = 0
	M.inputCooldown = math.max(M.inputCooldown or 0, 0.25)
	M._menuFadeAlpha = 1
	M._menuLogoOffsetY = 0
	M._menuButtonsOffsetY = 0
end

local function fn45()
	local stageSelectFlow = M._stageSelectFlow

	if not stageSelectFlow or stageSelectFlow.active or M.collection.isOpen() then
		return
	end

	stageSelectFlow.active = true
	stageSelectFlow.phase = "hide"
	stageSelectFlow.t = 0
	stageSelectFlow.target = "collection"
	M.inputCooldown = math.max(M.inputCooldown or 0, 0.25)
	M._menuFadeAlpha = 1
	M._menuLogoOffsetY = 0
	M._menuButtonsOffsetY = 0
end

local function fn46()
	local function fn69(sound3)
		if not sound3 then
			return
		end

		if sound3:isPlaying() then
			sound3:stop()
		end

		sound3:play()
	end

	return {
		click = function()
			fn69(sound2)
		end,
		hover = function()
			if not Controller or not Controller.muteHover or not Controller.muteHover() then
				fn69(sound)
			end
		end,
		changed = function()
			if _G.__slotSaveCodexVisibility then
				_G.__slotSaveCodexVisibility()
			end
		end
	}
end

function M.refreshCollectionLock()
	local gIsDemoMode = rawget(_G, "isDemoMode")
	local valType = type(gIsDemoMode) ~= "function" or not not gIsDemoMode()
	local loaded = package.loaded["src.ui.upgrade"]

	M.collectionNeedsUpgrade = not valType and type(loaded) == "table" and loaded.isCodexUnlocked ~= nil and not loaded.isCodexUnlocked()
	M.collectionLocked = valType or M.collectionNeedsUpgrade

	return M.collectionLocked
end

function M.refreshAchievementLock()
	local gIsDemoMode = rawget(_G, "isDemoMode")

	M.achievementLocked = type(gIsDemoMode) ~= "function" or not not gIsDemoMode()

	return M.achievementLocked
end

function M.isCollectionOpen()
	return M.collection.isOpen()
end

function M.closeCollection()
	M.collection.close()
end

function M.collectionKeypressed(a1)
	if not M.collection.isOpen() then
		return false
	end

	return M.collection.keypressed(a1)
end

function M.collectionWheel(a1, a2)
	if not M.collection.isOpen() then
		return false
	end

	return M.collection.wheelmoved(a1, a2)
end

function M.isCollectionAvailable()
	return not M.refreshCollectionLock()
end

function M.openCollectionInGame()
	if M.collection.isOpen() or M.refreshCollectionLock() then
		return false
	end

	M.collection.open(ui, s1, fn46())

	return true
end

function M.closeStageSelect(a1)
	fn43(a1 or ui)
end

function M._machineHost()
	local function fn69(sound3)
		if not sound3 then
			return
		end

		if sound3:isPlaying() then
			sound3:stop()
		end

		sound3:play()
	end

	return {
		click = function()
			fn69(sound2)
		end,
		hover = function()
			if not Controller or not Controller.muteHover or not Controller.muteHover() then
				fn69(sound)
			end
		end,
		locked = function()
			if not Controller or not Controller.muteHover or not Controller.muteHover() then
				fn69(sound)
			end
		end,
		originite = function()
			return M.getOriginiteAmount()
		end,
		endless = M.isEndlessWindow and M.isEndlessWindow() == true or false
	}
end

function M.isTutorialRun(stage, difficulty)
	return tonumber(stage) == 1 and tonumber(difficulty) == 1 and (not ui or not ui.menuSettings or ui.menuSettings.tutorialEnabled ~= false)
end

function M._openMachineSelect(stageSelect, stage, difficulty)
	if M.isTutorialRun(stage, difficulty) then
		return false
	end

	if not require("src.ui.flow").machine_select.opens() then
		return false
	end

	stageSelect.machineActive = true
	stageSelect.machineClosing = false
	stageSelect.machineStage, stageSelect.machineDifficulty = stage, difficulty
	stageSelect.diffActive = false
	stageSelect.diffPressedIdx = nil

	if s22[math.floor(tonumber(stageSelect.selectedStage or 0) or 0)] then
		fn22(ui and ui.stageSelectOverlay and ui.stageSelectOverlay.difficultyTitle or nil)
	end

	return true
end

function M.openRunPrep(a1, difficulty, a2)
	local v1 = ui

	if not v1 or not v1.virtual then
		return false
	end

	M.resetMenuState(v1)
	fn42(v1, {
		endless = a2 == true
	})

	local stageSelect = M.stageSelect
	local stageSelectFlow = M._stageSelectFlow
	local scale = v1.scale or 1

	M._menuFadeAlpha = 0
	M._menuLogoOffsetY = -(stageSelectFlow.floatLogoPx or 18) * scale
	M._menuButtonsOffsetY = (stageSelectFlow.floatButtonsPx or 18) * scale

	local stage = math.max(1, math.floor(tonumber(a1) or 1))
	local v2 = fn11(math.floor((stage - 1) / 3) + 1, 1, 2)

	stageSelect.stagePage, stageSelect.pageFrom, stageSelect.pageTo, stageSelect.pageSlideT, stageSelect.pageSlideDir = v2, v2, v2, 0, 0
	stageSelect.selectedStage = stage
	stageSelect.y, stageSelect.targetY, stageSelect._dropSfxT = -v1.virtual.H, -v1.virtual.H
	stageSelect.diffY, stageSelect.diffTargetY, stageSelect.diffClosing = 0, 0, false
	stageSelect.diffTimers, stageSelect.diffAppearProg = {
		0,
		0,
		0
	}, {
		0,
		0,
		0
	}

	if not M._openMachineSelect(stageSelect, stage, difficulty) then
		M.resetMenuState(v1)

		return false
	end

	s62.state = "done"

	return true
end

function M._closeMachineSelect()
	local stageSelect = M.stageSelect

	if not stageSelect or not stageSelect.machineActive then
		return false
	end

	if stageSelect.machineClosing then
		return true
	end

	local MachineSelect = require("src.ui.flow").machine_select

	local function fn69()
		stageSelect.machineActive = false
		stageSelect.machineClosing = false
		stageSelect.diffActive = true

		if s22[math.floor(tonumber(stageSelect.selectedStage or 0) or 0)] then
			fn21(ui and ui.stageSelectOverlay and ui.stageSelectOverlay.difficultyTitle or nil)
		end
	end

	if not MachineSelect.isActive() then
		fn69()
	else
		stageSelect.machineClosing = true

		MachineSelect.close(fn69)
	end

	return true
end

function M._updateMachineSelect(a1, a2, a3)
	local stageSelect = M.stageSelect

	if not stageSelect or not stageSelect.active then
		return nil
	end

	local MachineSelect = require("src.ui.flow").machine_select

	if not stageSelect.machineActive then
		if MachineSelect.isActive() then
			MachineSelect.update(a1, -10000, -10000, ui)
		end

		return nil
	end

	if not MachineSelect.isActive() then
		if stageSelect.machineClosing then
			return nil
		end

		if (stageSelect.diffAppearProg and stageSelect.diffAppearProg[1] or 0) <= 0.01 and (tonumber(stageSelect.saveSlotAppearProg or 0) or 0) <= 0.01 then
			MachineSelect.open(stageSelect.machineStage, stageSelect.machineDifficulty, M._machineHost())
		end

		return nil
	end

	local v1 = MachineSelect.update(a1, a2, a3, ui)

	if v1 and stageSelect.newStages then
		stageSelect.newStages[v1.stage] = nil
	end

	if v1 then
		v1.endless = M.isEndlessWindow() or nil
	end

	return v1
end

function M.isMachineSelectOpen()
	return (M.stageSelect and M.stageSelect.active and M.stageSelect.machineActive) == true
end

function M._ms()
	return require("src.ui.flow").mode_select
end

function M._modeHost()
	local function fn69(sound3)
		if not sound3 then
			return
		end

		if sound3:isPlaying() then
			sound3:stop()
		end

		sound3:play()
	end

	return {
		click = function()
			fn69(sound2)
		end,
		hover = function()
			if not Controller or not Controller.muteHover or not Controller.muteHover() then
				fn69(sound)
			end
		end,
		drop = fn1,
		up = fn2,
		font = function()
			return s2
		end,
		lockedShader = function()
			return s47
		end,
		menuAlpha = function()
			return M._menuFadeAlpha or 0
		end,
		stageActive = function()
			return (M.stageSelect and M.stageSelect.active) == true
		end
	}
end

function M._beginModeSelect()
	local v1 = M._ms()

	if v1.isActive() or M.stageSelect and M.stageSelect.active then
		return
	end

	if v1.inPlace() then
		v1.open(M._modeHost())

		M.inputCooldown = math.max(M.inputCooldown or 0, 0.2)

		return
	end

	local stageSelectFlow = M._stageSelectFlow

	if not stageSelectFlow or stageSelectFlow.active then
		return
	end

	stageSelectFlow.active = true
	stageSelectFlow.phase = "hide"
	stageSelectFlow.t = 0
	stageSelectFlow.target = "mode"
	M.inputCooldown = math.max(M.inputCooldown or 0, 0.25)
	M._menuFadeAlpha = 1
	M._menuLogoOffsetY = 0
	M._menuButtonsOffsetY = 0
end

function M._updateModeSelect(a1, a2, a3)
	local v1 = M._ms()

	if not v1.isActive() then
		return
	end

	if M.stageSelect and M.stageSelect.active then
		a2, a3 = -10000, -10000
	end

	local v2 = v1.update(a1, a2, a3, ui)

	if v2 == "campaign" or v2 == "endless" then
		local v3 = v2 == "endless"

		M.stageSelect.pendingEndless = v3

		if v1.inPlace() then
			fn44(ui)
		elseif v1.look() == "B" then
			fn42(ui, {
				fromMode = true,
				endless = v3
			})
		else
			fn42(ui, {
				endless = v3
			})
		end
	end
end

function M.closeModeSelect()
	local v1 = M._ms()

	if not v1.isOpen() then
		return false
	end

	local v2 = v1.inPlace()
	local v3 = v1.close(function()
		if not v2 then
			local stageSelectFlow = M._stageSelectFlow

			if stageSelectFlow then
				stageSelectFlow.active = true
				stageSelectFlow.phase = "show"
				stageSelectFlow.t = 0
			end
		end
	end)

	if v3 and sound2 then
		if sound2:isPlaying() then
			sound2:stop()
		end

		sound2:play()
	end

	return v3
end

function M._resumeModeAfterStage()
	local v1 = M._ms()

	if not v1.isParked() then
		return false
	end

	v1.resume()

	return not v1.inPlace()
end

function M.setModeLook(a1)
	local v1 = M._ms()

	if v1.look() == a1 then
		return
	end

	v1.reset()
	v1.setLook(a1)

	if v1.inPlace(a1) then
		local stageSelectFlow = M._stageSelectFlow

		if stageSelectFlow then
			stageSelectFlow.active = false
			stageSelectFlow.phase = "idle"
			stageSelectFlow.t = 0
		end
	end

	v1.open(M._modeHost())
end

function M.modeKeypressed(a1)
	local v1 = M._ms()

	if not v1.isOpen() or M.stageSelect and M.stageSelect.active then
		return false
	end

	local v2 = tonumber(a1)

	if v2 and v1.LOOKS[v2] then
		M.setModeLook(v1.LOOKS[v2])

		return true
	end

	if a1 == "escape" then
		M.closeModeSelect()

		return true
	end

	return false
end

function M.machineKeypressed(a1)
	if not M.isMachineSelectOpen() then
		return false
	end

	return require("src.ui.flow").machine_select.keypressed(a1)
end

function M.isModeSelectOpen()
	return M._ms().isOpen() and (not M.stageSelect or not M.stageSelect.active)
end

function M.modePadTargets(a1)
	if M.isModeSelectOpen() then
		M._ms().padTargets(a1)
	end
end

function M.isStageSelectOpen()
	return (M.stageSelect and M.stageSelect.active) == true
end

function M.resetMenuState(self)
	self = self or ui
	pendingAction = nil
	pendingTimer = 0

	M.collection.reset()
	M._ms().reset()

	if M.stageSelect then
		local stageSelect = M.stageSelect

		stageSelect.active = false
		stageSelect.phase = "idle"
		stageSelect.v = 0
		stageSelect.pressedIndex = nil
		stageSelect.stageRects = nil
		stageSelect.saveSlotRect = nil
		stageSelect.saveSlotHovered = false
		stageSelect.saveSlotPressed = false
		stageSelect.saveSlotHoverProg = 0
		stageSelect.saveSlotPressedProg = 0
		stageSelect.saveSlotClickFeedback = 0
		stageSelect.saveSlotAppearTimer = 0
		stageSelect.saveSlotAppearProg = 0
		stageSelect.machineActive = false
		stageSelect.machineClosing = false

		require("src.ui.flow").machine_select.reset()

		if self and self.virtual and self.virtual.H then
			stageSelect.y = -self.virtual.H
			stageSelect.targetY = -self.virtual.H
		else
			stageSelect.y = 0
			stageSelect.targetY = 0
		end

		if stageSelect.back then
			stageSelect.back.pressed = false
			stageSelect.back.scale = 0.9
			stageSelect.back.rect = nil
			stageSelect.back.alpha = 0
			stageSelect.back._drawScale = nil
		end
	end

	if M._stageSelectFlow then
		M._stageSelectFlow.active = false
		M._stageSelectFlow.phase = "idle"
		M._stageSelectFlow.t = 0
	end

	M._menuFadeAlpha = 1
	M._menuLogoOffsetY = 0
	M._menuButtonsOffsetY = 0
	M.inputCooldown = 0
end

local s65 = {
	t = 0,
	totalDur = 0.9,
	targetY = 0,
	y = -100,
	startY = -100,
	state = "anim",
	overshoot = 8
}

function M.resetLogoAnim()
	s65.t = 0
	s65.state = "anim"
	s65.y = s65.startY
end

M.exitConfirm = {
	active = false,
	y = 720,
	v = 0,
	targetY = 0,
	action = "exit",
	leaving = false,
	ulNoProg = 0,
	ulYesProg = 0
}

function M.openConfirm(self, a1, text)
	local restartConfirm = self and self.restartConfirm or {}
	local v1 = self and self.virtual and self.virtual.H or 720
	local v2 = 160
	local centerY = restartConfirm.centerY or math.floor(v1 * (restartConfirm.centerFracY or 0.5) + 0.5)
	local boardOffsetY = restartConfirm.boardOffsetY or 0
	local v3 = math.floor(centerY - v2 * 0.5 + boardOffsetY + 0.5)

	M.exitConfirm.active = true
	M.exitConfirm.leaving = false
	M.exitConfirm.y = v1 + 10
	M.exitConfirm.v = 0
	M.exitConfirm.targetY = v3
	M.exitConfirm.rectYes = nil
	M.exitConfirm.rectNo = nil
	M.exitConfirm.ulYesProg = 0
	M.exitConfirm.ulNoProg = 0
	M.exitConfirm.action = a1 or "exit"
	M.exitConfirm.prompt = text
end

function M._beginNewRun(stageSelect, stage, difficulty, a1)
	if M._openMachineSelect(stageSelect, stage, difficulty) then
		return nil
	end

	if stageSelect.newStages then
		stageSelect.newStages[stage] = nil
	end

	return {
		type = "play",
		stage = stage,
		difficulty = difficulty,
		endless = a1 or nil
	}
end

function M._askNewRunOverSave(stage, difficulty, a1, runSave)
	local language = ui and ui.menuSettings and ui.menuSettings.language or _G.currentGameLang or "ko"
	local text = Language.getText("menu_new_run_over_save_confirm", language)

	M.openConfirm(ui, "newrun", text)

	M.exitConfirm.newRun = {
		stage = stage,
		difficulty = difficulty,
		endless = a1 == true
	}
end

function M._confirmPress(a1, a2)
	local exitConfirm = M.exitConfirm

	if exitConfirm.leaving then
		return nil
	end

	local function fn69(rect)
		return rect and a1 >= rect.x and a1 <= rect.x + rect.w and a2 >= rect.y and a2 <= rect.y + rect.h
	end

	local v1 = fn69(exitConfirm.rectYes)
	local v2 = fn69(exitConfirm.rectNo)

	if (v1 or v2) and sound2 then
		if sound2:isPlaying() then
			sound2:stop()
		end

		sound2:play()
	end

	if v1 then
		exitConfirm.active, exitConfirm.leaving = false, false

		if exitConfirm.action ~= "newrun" then
			return exitConfirm.action or "exit"
		end

		local stageSelect = M.stageSelect
		local newRun = exitConfirm.newRun

		exitConfirm.newRun = nil

		if not newRun or not stageSelect or not stageSelect.active or not stageSelect.diffActive then
			return nil
		end

		return M._beginNewRun(stageSelect, newRun.stage, newRun.difficulty, newRun.endless)
	elseif v2 then
		exitConfirm.leaving = true
	end

	return nil
end

function M.cancelConfirm()
	local exitConfirm = M.exitConfirm

	if not exitConfirm.active or not M.stageSelect or not M.stageSelect.active then
		return false
	end

	exitConfirm.leaving = true

	return true
end

M.buttons = {
	{
		id = "play",
		textKey = "menu_play"
	},
	{
		id = "settings",
		textKey = "menu_settings"
	},
	{
		id = "exit",
		textKey = "menu_exit"
	}
}

local function fn47()
	if s58 then
		return
	end

	local ok, res = pcall(love.graphics.newImage, "src/sprites/mainmenu/logo.png")

	if ok then
		res:setFilter("nearest", "nearest")

		s7 = res
	end

	local v1 = {
		"src/sprites/icons/menu/upgrade.png",
		"sprites/icons/menu/upgrade.png"
	}
	local v2 = false
	local v3

	for i, item in ipairs(v1) do
		v2, v3 = pcall(love.graphics.newImage, item)

		if v2 and v3 then
			break
		end
	end

	if v2 and v3 then
		v3:setFilter("nearest", "nearest")

		img4 = v3
	end

	if not webMenu.randseedRelease then
		local v4 = {
			"src/sprites/icons/menu/discord.png",
			"sprites/icons/menu/discord.png"
		}
		local v5 = false
		local v6

		for j, item2 in ipairs(v4) do
			v5, v6 = pcall(love.graphics.newImage, item2)

			if v5 and v6 then
				break
			end
		end

		if v5 and v6 then
			v6:setFilter("nearest", "nearest")

			img3 = v6
		end
	end

	local v7 = {
		"src/sprites/icons/menu/collection.png",
		"sprites/icons/menu/collection.png"
	}
	local v8 = false
	local v9

	for k, item3 in ipairs(v7) do
		v8, v9 = pcall(love.graphics.newImage, item3)

		if v8 and v9 then
			break
		end
	end

	if v8 and v9 then
		v9:setFilter("nearest", "nearest")

		img = v9
	end

	local v10 = {
		"src/sprites/icons/menu/collectionopen.png",
		"sprites/icons/menu/collectionopen.png"
	}
	local v11 = false
	local v12

	for i2, item4 in ipairs(v10) do
		if love.filesystem.getInfo(item4, "file") then
			v11, v12 = pcall(love.graphics.newImage, item4)

			if v11 and v12 then
				break
			end
		end
	end

	if v11 and v12 then
		v12:setFilter("nearest", "nearest")

		s8 = v12
	end

	local v13 = {
		"src/sprites/icons/menu/achievement.png",
		"sprites/icons/menu/achievement.png"
	}
	local v14 = false
	local v15

	for i3, item5 in ipairs(v13) do
		v14, v15 = pcall(love.graphics.newImage, item5)

		if v14 and v15 then
			break
		end
	end

	if v14 and v15 then
		v15:setFilter("nearest", "nearest")

		img2 = v15
	end

	local v16 = {
		"src/sprites/icons/menu/achievementopen.png",
		"sprites/icons/menu/achievementopen.png"
	}
	local v17 = false
	local v18

	for i4, item6 in ipairs(v16) do
		if love.filesystem.getInfo(item6, "file") then
			v17, v18 = pcall(love.graphics.newImage, item6)

			if v17 and v18 then
				break
			end
		end
	end

	if v17 and v18 then
		v18:setFilter("nearest", "nearest")

		s9 = v18
	end

	local ok2, res2 = pcall(love.graphics.newImage, "src/sprites/icons/menu/originite.png")

	if ok2 then
		res2:setFilter("nearest", "nearest")

		s11 = res2
	end

	local ok3, res3 = pcall(love.graphics.newImage, "src/sprites/mainmenu/menubutton.png")

	if ok3 then
		res3:setFilter("nearest", "nearest")

		s13 = res3
	end

	local ok4, res4 = pcall(love.image.newImageData, "src/sprites/mainmenu/menubutton.png")

	if ok4 then
		s54 = res4
	end

	local v19 = {
		"src/sprites/mainmenu/playbutton.png",
		"sprites/mainmenu/playbutton.png"
	}
	local v20 = false
	local v21

	for i5, item7 in ipairs(v19) do
		v20, v21 = pcall(love.graphics.newImage, item7)

		if v20 and v21 then
			break
		end
	end

	if v20 and v21 then
		v21:setFilter("nearest", "nearest")

		s14 = v21
	end

	local v22 = false
	local v23

	for i6, item8 in ipairs(v19) do
		v22, v23 = pcall(love.image.newImageData, item8)

		if v22 and v23 then
			break
		end
	end

	if v22 and v23 then
		s55 = v23
	end

	local v24 = {
		"src/sprites/mainmenu/optionbutton.png",
		"sprites/mainmenu/optionbutton.png"
	}
	local v25 = false
	local v26

	for i7, item9 in ipairs(v24) do
		v25, v26 = pcall(love.graphics.newImage, item9)

		if v25 and v26 then
			break
		end
	end

	if v25 and v26 then
		v26:setFilter("nearest", "nearest")

		s15 = v26
	end

	local v27 = false
	local v28

	for i8, item10 in ipairs(v24) do
		v27, v28 = pcall(love.image.newImageData, item10)

		if v27 and v28 then
			break
		end
	end

	if v27 and v28 then
		s56 = v28
	end

	local v29 = {
		"src/sprites/mainmenu/quitbutton.png",
		"sprites/mainmenu/quitbutton.png"
	}
	local v30 = false
	local v31

	for i9, item11 in ipairs(v29) do
		v30, v31 = pcall(love.graphics.newImage, item11)

		if v30 and v31 then
			break
		end
	end

	if v30 and v31 then
		v31:setFilter("nearest", "nearest")

		s16 = v31
	end

	local v32 = false
	local v33

	for i10, item12 in ipairs(v29) do
		v32, v33 = pcall(love.image.newImageData, item12)

		if v32 and v33 then
			break
		end
	end

	if v32 and v33 then
		s57 = v33
	end

	local v34 = {
		"src/sprites/mainmenu/menubuttonbackground.png",
		"sprites/mainmenu/menubuttonbackground.png"
	}
	local v35 = false
	local v36

	for i11, item13 in ipairs(v34) do
		v35, v36 = pcall(love.graphics.newImage, item13)

		if v35 then
			break
		end
	end

	if v35 and v36 then
		v36:setFilter("nearest", "nearest")

		s17 = v36
	end

	if not sound then
		local buttonHover = s1 and s1.audio and s1.audio.buttonHover

		if not buttonHover then
			local v37 = "src/audio/ui/buttonhover1.wav"
			local ok5, res5 = pcall(love.audio.newSource, v37, "static")

			if not ok5 then
				local v38 = "audio/ui/buttonhover1.wav"

				ok5, res5 = pcall(love.audio.newSource, v38, "static")
			end

			if ok5 and res5 then
				buttonHover = res5
			end
		end

		if buttonHover then
			local sfxVolume = ui and ui.menuSettings and ui.menuSettings.sfxVolume or 1

			if buttonHover.setVolume then
				buttonHover:setVolume(sfxVolume * 1.6)
			end

			sound = buttonHover
		end
	end

	if not sound2 then
		local buttonClick = s1 and s1.audio and s1.audio.buttonClick

		if not buttonClick then
			local v39 = "src/audio/ui/buttonclick1.wav"
			local ok6, res6 = pcall(love.audio.newSource, v39, "static")

			if not ok6 then
				local v40 = "audio/ui/buttonclick1.wav"

				ok6, res6 = pcall(love.audio.newSource, v40, "static")
			end

			if ok6 and res6 then
				buttonClick = res6
			end
		end

		if buttonClick then
			local sfxVolume2 = ui and ui.menuSettings and ui.menuSettings.sfxVolume or 1

			if buttonClick.setVolume then
				buttonClick:setVolume(sfxVolume2 * 1.6)
			end

			sound2 = buttonClick
		end
	end

	if not s18 then
		local v41 = "src/audio/ui/risingheavyhit.wav"
		local ok7, res7 = pcall(love.audio.newSource, v41, "static")

		if not ok7 then
			local v42 = "audio/ui/risingheavyhit.wav"

			ok7, res7 = pcall(love.audio.newSource, v42, "static")
		end

		if ok7 and res7 then
			local sfxVolume3 = ui and ui.menuSettings and ui.menuSettings.sfxVolume or 1

			if res7.setVolume then
				res7:setVolume(sfxVolume3 * 1.8)
			end

			s18 = res7
		end
	end

	local ok8, res8 = pcall(love.graphics.newImage, "src/sprites/mainmenu/stagewindow.png")

	if ok8 then
		res8:setFilter("nearest", "nearest")

		s19 = res8
	end

	local ok9, res9 = pcall(love.graphics.newImage, "src/sprites/mainmenu/stagewindowrope.png")

	if ok9 then
		res9:setFilter("nearest", "nearest")

		s20 = res9
	end

	local ok10, res10 = pcall(love.graphics.newImage, "src/sprites/mainmenu/titlebackground.png")

	if ok10 then
		res10:setFilter("nearest", "nearest")

		s21 = res10
	end

	for i12 = 1, 6 do
		local ok11, res11 = pcall(love.graphics.newImage, string.format("src/sprites/mainmenu/stage%dtitle.png", i12))

		if ok11 and res11 then
			res11:setFilter("nearest", "nearest")

			s22[i12] = res11
		end
	end

	if not s22[4] then
		local ok12, res12 = pcall(love.graphics.newImage, "src/sprites/mainmenu/stage4title.png")

		if ok12 and res12 then
			res12:setFilter("nearest", "nearest")

			s22[4] = res12
		end
	end

	local v43 = {
		"src/sprites/mainmenu/stagetitle.png",
		"sprites/mainmenu/stagetitle.png"
	}

	for i13, item14 in ipairs(v43) do
		local ok13, res13 = pcall(love.graphics.newImage, item14)

		if ok13 and res13 then
			res13:setFilter("nearest", "nearest")

			s23 = res13

			break
		end
	end

	local ok14, res14 = pcall(love.graphics.newImage, "src/sprites/mainmenu/arrow.png")

	if ok14 and res14 then
		res14:setFilter("nearest", "nearest")

		s24 = res14
	end

	local ok15, res15 = pcall(love.graphics.newImage, "src/sprites/mainmenu/backbutton.png")

	if ok15 then
		res15:setFilter("nearest", "nearest")

		s25 = res15
	end

	local function fn69(a1)
		local ok45, res45 = pcall(love.graphics.newImage, a1)

		if ok45 and res45 then
			res45:setFilter("nearest", "nearest")

			return res45
		end

		return nil
	end

	s38 = fn69("src/sprites/icons/menu/bronzemedal.png")
	s39 = fn69("src/sprites/icons/menu/silvermedal.png")
	s40 = fn69("src/sprites/icons/menu/goldmedal.png")

	local ok16, res16 = pcall(love.graphics.newImage, "src/sprites/mainmenu/stagecard.png")

	if ok16 then
		res16:setFilter("nearest", "nearest")

		s26 = res16
		s27 = res16
	end

	local ok17, res17 = pcall(love.graphics.newImage, "src/sprites/mainmenu/stage1.png")

	if ok17 then
		res17:setFilter("nearest", "nearest")

		s30[1] = res17
	end

	local ok18, res18 = pcall(love.graphics.newImage, "src/sprites/mainmenu/stage2.png")

	if ok18 then
		res18:setFilter("nearest", "nearest")

		s30[2] = res18
	end

	local ok19, res19 = pcall(love.graphics.newImage, "src/sprites/mainmenu/stage3.png")

	if ok19 then
		res19:setFilter("nearest", "nearest")

		s30[3] = res19
	end

	local ok20, res20 = pcall(love.graphics.newImage, "src/sprites/mainmenu/stage4.png")

	if ok20 then
		res20:setFilter("nearest", "nearest")

		s30[4] = res20
	end

	local ok21, res21 = pcall(love.graphics.newImage, "src/sprites/mainmenu/stage5.png")

	if ok21 then
		res21:setFilter("nearest", "nearest")

		s30[5] = res21
	end

	local ok22, res22 = pcall(love.graphics.newImage, "src/sprites/mainmenu/stage6.png")

	if ok22 then
		res22:setFilter("nearest", "nearest")

		s30[6] = res22
	end

	local ok23, res23 = pcall(love.image.newImageData, "src/sprites/mainmenu/stagecard.png")

	if ok23 then
		s28 = res23
		s29 = res23
	end

	local ok24, res24 = pcall(love.image.newImageData, "src/sprites/mainmenu/stage1.png")

	if ok24 then
		s31[1] = res24
	end

	local ok25, res25 = pcall(love.image.newImageData, "src/sprites/mainmenu/stage2.png")

	if ok25 then
		s31[2] = res25
	end

	local ok26, res26 = pcall(love.image.newImageData, "src/sprites/mainmenu/stage3.png")

	if ok26 then
		s31[3] = res26
	end

	local ok27, res27 = pcall(love.image.newImageData, "src/sprites/mainmenu/stage4.png")

	if ok27 then
		s31[4] = res27
	end

	local ok28, res28 = pcall(love.image.newImageData, "src/sprites/mainmenu/stage5.png")

	if ok28 then
		s31[5] = res28
	end

	local ok29, res29 = pcall(love.image.newImageData, "src/sprites/mainmenu/stage6.png")

	if ok29 then
		s31[6] = res29
	end

	local ok30, res30 = pcall(love.graphics.newImage, "src/sprites/mainmenu/stagecard_easy.png")

	if ok30 then
		res30:setFilter("nearest", "nearest")

		s32 = res30
	end

	local ok31, res31 = pcall(love.graphics.newImage, "src/sprites/mainmenu/stagecard_normal.png")

	if ok31 then
		res31:setFilter("nearest", "nearest")

		s33 = res31
	end

	local ok32, res32 = pcall(love.graphics.newImage, "src/sprites/mainmenu/stagecard_hard.png")

	if ok32 then
		res32:setFilter("nearest", "nearest")

		s34 = res32
	end

	local ok33, res33 = pcall(love.graphics.newImage, "src/sprites/icons/stoneicon/000lock.png")

	if ok33 then
		res33:setFilter("nearest", "nearest")

		difficultyLockImg = res33
	end

	local ok34, res34 = pcall(love.graphics.newImage, "src/sprites/icons/stoneicon/000lockanimation.png")

	if ok34 then
		res34:setFilter("nearest", "nearest")

		difficultyLockAnimImg = res34
		difficultyLockAnimQuads = {}

		local imgW, imgH = res34:getDimensions()

		for i14 = 1, 4 do
			difficultyLockAnimQuads[i14] = love.graphics.newQuad((i14 - 1) * 16, 0, 16, 16, imgW, imgH)
		end
	end

	local ok35, res35 = pcall(love.image.newImageData, "src/sprites/mainmenu/stagecard_easy.png")

	if ok35 then
		s35 = res35
	end

	local ok36, res36 = pcall(love.image.newImageData, "src/sprites/mainmenu/stagecard_normal.png")

	if ok36 then
		s36 = res36
	end

	local ok37, res37 = pcall(love.image.newImageData, "src/sprites/mainmenu/stagecard_hard.png")

	if ok37 then
		s37 = res37
	end

	local ok38, res38 = pcall(love.graphics.newImage, "src/sprites/mainmenu/stagecard_endless.png")

	if ok38 then
		res38:setFilter("nearest", "nearest")
	end

	local ok39, res39 = pcall(love.image.newImageData, "src/sprites/mainmenu/stagecard_endless.png")

	M._endlessCard = {
		img = ok38 and res38 or nil,
		data = ok39 and res39 or nil
	}

	local ok40, res40 = pcall(love.graphics.newImage, "src/sprites/background/button/saveslot.png")

	if ok40 and res40 then
		res40:setFilter("nearest", "nearest")

		s41 = res40
	end

	local ok41, res41 = pcall(love.graphics.newImage, "src/sprites/background/button/savedatatitle.png")

	if ok41 and res41 then
		res41:setFilter("nearest", "nearest")

		s42 = res41
	end

	M.reloadFonts()

	local mainMenuBackground = ui and ui.mainMenuBackground or {}
	local mainlayers1ScrollSpeed = tonumber(mainMenuBackground.mainlayers1ScrollSpeed)

	if mainlayers1ScrollSpeed == nil then
		mainlayers1ScrollSpeed = 18
	end

	local mainlayers2ScrollSpeed = tonumber(mainMenuBackground.mainlayers2ScrollSpeed)

	if mainlayers2ScrollSpeed == nil then
		mainlayers2ScrollSpeed = mainlayers1ScrollSpeed
	end

	local v44 = 1
	local v45 = {
		"src/sprites/mainmenu/mainbackground/mainlayers1.png",
		"sprites/mainmenu/mainbackground/mainlayers1.png"
	}
	local v46 = false
	local v47

	for i15, item15 in ipairs(v45) do
		v46, v47 = pcall(love.graphics.newImage, item15)

		if v46 and v47 then
			break
		end
	end

	if v46 and v47 then
		v47:setFilter("nearest", "nearest")
		table.insert(list, v44, {
			compositeH = 286,
			x = 0,
			compositeW = 519,
			scrollMatchComposite = true,
			img = v47,
			speed = mainlayers1ScrollSpeed
		})

		v44 = v44 + 1
	end

	local v48 = {
		"src/sprites/mainmenu/mainbackground/mainlayers2.png",
		"sprites/mainmenu/mainbackground/mainlayers2.png"
	}
	local v49 = false
	local v50

	for i16, item16 in ipairs(v48) do
		v49, v50 = pcall(love.graphics.newImage, item16)

		if v49 and v50 then
			break
		end
	end

	if v49 and v50 then
		v50:setFilter("nearest", "nearest")
		table.insert(list, v44, {
			compositeH = 286,
			x = 0,
			compositeW = 519,
			scrollMatchComposite = true,
			img = v50,
			speed = mainlayers2ScrollSpeed
		})
	end

	local v51 = 353
	local v52 = 166
	local v53 = v51 + v52
	local v54 = 286
	local v55 = 9
	local mainMenuBackground2 = ui and ui.mainMenuBackground or {}
	local unitsFrameDur = tonumber(mainMenuBackground2.unitsFrameDur) or 0.26
	local goblinsFrameDur = tonumber(mainMenuBackground2.goblinsFrameDur) or 0.15

	local function fn70(a1)
		local v63 = false
		local v64

		for i20, item18 in ipairs(a1) do
			v63, v64 = pcall(love.graphics.newImage, item18)

			if v63 and v64 then
				break
			end
		end

		return v63 and v64 or nil
	end

	local function fn71(img7, a1)
		img7:setFilter("nearest", "nearest")

		local imgW3, imgH3 = img7:getDimensions()
		local frameW = a1.frameW
		local frameH = a1.frameH
		local v63 = {}

		for i20 = 1, v55 do
			v63[i20] = love.graphics.newQuad((i20 - 1) * frameW, 0, frameW, frameH, imgW3, imgH3)
		end

		table.insert(list, {
			speed = 0,
			sheetAnim = true,
			frameIndex = 1,
			x = 0,
			splitComposite = true,
			fullscreenCover = false,
			animT = 0,
			img = img7,
			compositeW = v53,
			compositeH = v54,
			offsetXInComposite = a1.offsetXInComposite,
			quads = v63,
			frameW = frameW,
			frameH = frameH,
			frameCount = v55,
			frameDur = a1.frameDur
		})
	end

	local img5 = fn70({
		"src/sprites/mainmenu/mainbackground/units-sheet.png",
		"sprites/mainmenu/mainbackground/units-sheet.png"
	})
	local img6 = fn70({
		"src/sprites/mainmenu/mainbackground/goblins-sheet.png",
		"sprites/mainmenu/mainbackground/goblins-sheet.png"
	})

	if not img5 or not img6 then
		local v56 = 519
		local v57 = 286
		local v58 = 0.17
		local v59 = {
			"src/sprites/mainmenu/mainbackground/main-sheet.png",
			"sprites/mainmenu/mainbackground/main-sheet.png"
		}
		local v60 = false
		local v61

		for i17, item17 in ipairs(v59) do
			v60, v61 = pcall(love.graphics.newImage, item17)

			if v60 then
				break
			end
		end

		if not v60 or not v61 then
			print("Failed to load main menu background (units+goblins or main-sheet fallback)")
		else
			v61:setFilter("nearest", "nearest")

			local imgW2, imgH2 = v61:getDimensions()
			local v62 = {}

			for i18 = 1, v55 do
				v62[i18] = love.graphics.newQuad((i18 - 1) * v56, 0, v56, v57, imgW2, imgH2)
			end

			table.insert(list, {
				sheetAnim = true,
				speed = 0,
				animT = 0,
				x = 0,
				frameIndex = 1,
				fullscreenCover = true,
				img = v61,
				quads = v62,
				frameW = v56,
				frameH = v57,
				frameCount = v55,
				frameDur = v58
			})
		end
	else
		fn71(img5, {
			offsetXInComposite = 0,
			frameW = v51,
			frameH = v54,
			frameDur = unitsFrameDur
		})
		fn71(img6, {
			frameW = v52,
			frameH = v54,
			offsetXInComposite = v51,
			frameDur = goblinsFrameDur
		})
	end

	for i19 = 1, s49 do
		local roll = love.math.random() < 0.42

		table.insert(list2, {
			x = love.math.random(0, 1280),
			y = love.math.random(0, 720),
			glow = roll,
			phase = love.math.random() * math.pi * 2,
			speedX = (roll and love.math.random(-35, 35) or love.math.random(-50, 50)) / 10,
			speedY = (roll and love.math.random(-15, 15) or love.math.random(-20, 20)) / 10,
			alpha = love.math.random() * 0.45 + (roll and 0.35 or 0.22),
			t = love.math.random() * 100
		})
	end

	local ok42, res42 = pcall(love.graphics.newShader, s44)

	if ok42 then
		s43 = res42
	end

	local ok43, res43 = pcall(love.graphics.newShader, s48)

	if ok43 then
		s47 = res43
	end

	local ok44, res44 = pcall(love.graphics.newShader, s46)

	if ok44 then
		s45 = res44
	end

	s58 = true
end

local s66
local s67 = 0
local s68 = 0.15
local list3 = {}

function M.spendOriginite(a1)
	if a1 <= 0 then
		return false
	end

	if a1 > s12 then
		return false
	end

	s12 = s12 - a1

	table.insert(list3, {
		xOffset = 0,
		alpha = 0,
		dur = 1.12,
		yOffset = 0,
		t = 0,
		exitDur = 0.35,
		holdDur = 0.65,
		enterDur = 0.12,
		text = "-" .. tostring(a1),
		color = {
			1,
			0.2,
			0.2,
			1
		}
	})

	return true
end

local s69 = 0.3

M.inputCooldown = 0

if M.collectionLocked == nil then
	M.collectionLocked = true
end

if M.achievementLocked == nil then
	M.achievementLocked = true
end

function M.getDebugCounts()
	return {
		particles = #list2,
		floatingTexts = #list3,
		layers = #list
	}
end

function M.updateCurrency(a1)
	if total ~= s12 then
		local v1 = s12 - total

		if not (math.abs(v1) < 0.5) then
			total = total + v1 * math.min(1, a1 * 5)
		else
			total = s12
		end
	end

	for i = #list3, 1, -1 do
		local v2 = list3[i]

		v2.t = v2.t + a1

		local enterDur = math.max(0.001, v2.enterDur or 0.12)
		local holdDur = math.max(0, v2.holdDur or 0.65)
		local exitDur = math.max(0.001, v2.exitDur or 0.35)
		local v3 = enterDur + holdDur + exitDur

		v2.dur = v3

		local v4 = 0
		local v5 = 0
		local v6 = 18
		local v7 = 10
		local v8 = 20

		if enterDur > v2.t then
			local stagePage = fn14(v2.t / enterDur)

			v2.alpha = stagePage
			v2.xOffset = 0
			v2.yOffset = fn13(v6, v7, stagePage)
		elseif v2.t < enterDur + holdDur then
			v2.alpha = 1
			v2.xOffset = 0
			v2.yOffset = v7
		else
			local stagePage2 = fn11((v2.t - enterDur - holdDur) / exitDur, 0, 1)
			local stagePage3 = fn14(stagePage2)

			v2.alpha = 1 - stagePage2
			v2.xOffset = 0
			v2.yOffset = fn13(v7, v8, stagePage3)
		end

		if v3 <= v2.t then
			table.remove(list3, i)
		end
	end
end

function M.update(a1, a2, a3)
	local loaded = package.loaded["src.ui.ranking"]

	if loaded and loaded.isOpen() then
		a2, a3 = -9999, -9999
	end

	local loaded2 = package.loaded["src.ui.achievements"]

	if loaded2 and loaded2.isOpen() then
		a2, a3 = -9999, -9999
	end

	local exitConfirm = M.exitConfirm

	exitConfirm.px, exitConfirm.py = nil

	if exitConfirm.active and M.stageSelect and M.stageSelect.active then
		exitConfirm.px, exitConfirm.py = a2, a3
		a2, a3 = -9999, -9999
	end

	M.updateCurrency(a1)

	local sfxVolume = ui and ui.menuSettings and ui.menuSettings.sfxVolume or 1

	if sound and sound.setVolume then
		sound:setVolume(sfxVolume * 1.6)
	end

	if sound2 and sound2.setVolume then
		sound2:setVolume(sfxVolume * 1.6)
	end

	if s18 and s18.setVolume then
		s18:setVolume(sfxVolume * 1.8)
	end

	M.refreshCollectionLock()
	M.refreshAchievementLock()

	if M.collectionLocked and M.collection.isOpen() then
		M.collection.close()
	end

	if M.collection.isOpen() then
		if M.collection.update(a1, a2, a3) == "closed" then
			local stageSelectFlow = M._stageSelectFlow

			if stageSelectFlow then
				stageSelectFlow.active = true
				stageSelectFlow.phase = "show"
				stageSelectFlow.t = 0
			end
		end

		a2, a3 = -10000, -10000
	end

	local stageSelect = M.stageSelect
	local stageSelectFlow2 = M._stageSelectFlow
	local scale = ui and ui.scale or 1
	local v1 = (stageSelectFlow2 and stageSelectFlow2.floatLogoPx or 18) * scale
	local v2 = (stageSelectFlow2 and stageSelectFlow2.floatButtonsPx or 18) * scale

	if stageSelectFlow2 and stageSelectFlow2.active and stageSelectFlow2.phase == "hide" then
		stageSelectFlow2.t = (stageSelectFlow2.t or 0) + a1

		local v3 = fn14((stageSelectFlow2.t or 0) / math.max(0.001, stageSelectFlow2.hideDur or 0.3))

		M._menuFadeAlpha = 1 - v3
		M._menuLogoOffsetY = -v1 * v3
		M._menuButtonsOffsetY = v2 * v3

		if (stageSelectFlow2.t or 0) >= (stageSelectFlow2.hideDur or 0.3) then
			M._menuFadeAlpha = 0
			M._menuLogoOffsetY = -v1
			M._menuButtonsOffsetY = v2
			stageSelectFlow2.phase = "gap"
			stageSelectFlow2.t = 0
		end
	elseif stageSelectFlow2 and stageSelectFlow2.active and stageSelectFlow2.phase == "gap" then
		stageSelectFlow2.t = (stageSelectFlow2.t or 0) + a1
		M._menuFadeAlpha = 0
		M._menuLogoOffsetY = -v1
		M._menuButtonsOffsetY = v2

		if (stageSelectFlow2.t or 0) >= (stageSelectFlow2.gapDur or 0.1) then
			if stageSelectFlow2.target == "collection" then
				M.collection.open(ui, s1, fn46())
			elseif stageSelectFlow2.target == "mode" then
				M._ms().open(M._modeHost())
			else
				fn42(ui)
			end

			stageSelectFlow2.target = nil
			stageSelectFlow2.phase = "idle"
			stageSelectFlow2.active = false
			stageSelectFlow2.t = 0
		end
	elseif stageSelectFlow2 and stageSelectFlow2.active and stageSelectFlow2.phase == "show" then
		stageSelectFlow2.t = (stageSelectFlow2.t or 0) + a1

		local v4 = fn15((stageSelectFlow2.t or 0) / math.max(0.001, stageSelectFlow2.showDur or 0.22))

		M._menuFadeAlpha = v4
		M._menuLogoOffsetY = -v1 * (1 - v4)
		M._menuButtonsOffsetY = v2 * (1 - v4)

		if (stageSelectFlow2.t or 0) >= (stageSelectFlow2.showDur or 0.22) then
			M._menuFadeAlpha = 1
			M._menuLogoOffsetY = 0
			M._menuButtonsOffsetY = 0
			stageSelectFlow2.phase = "idle"
			stageSelectFlow2.active = false
			stageSelectFlow2.t = 0
		end
	elseif stageSelect and stageSelect.active or M.collection.isOpen() or M._ms().hidesMenu() then
		M._menuFadeAlpha = 0
		M._menuLogoOffsetY = -v1
		M._menuButtonsOffsetY = v2
	elseif not stageSelectFlow2 or not stageSelectFlow2.active then
		M._menuFadeAlpha = 1
		M._menuLogoOffsetY = 0
		M._menuButtonsOffsetY = 0
	end

	if stageSelect and stageSelect.active then
		local spring = ui and ui.pauseOverlay and ui.pauseOverlay.spring or {
			maxVel = 2000,
			damping = 14,
			k = 90
		}
		local v5 = tonumber(spring.k or 90) or 90
		local damping = tonumber(spring.damping or 14) or 14
		local maxVel = tonumber(spring.maxVel or 2000) or 2000

		if stageSelect.phase == "leave" then
			v5 = v5 * 1.35
			damping = damping * 1
			maxVel = maxVel * 1.5
		end

		local v6 = (stageSelect.targetY or 0) - (stageSelect.y or 0)

		stageSelect.v = (stageSelect.v or 0) + v6 * v5 * a1

		local v7 = math.exp(-damping * a1)

		stageSelect.v = stageSelect.v * v7
		stageSelect.v = fn11(stageSelect.v, -maxVel, maxVel)
		stageSelect.y = (stageSelect.y or 0) + stageSelect.v * a1

		local snapEps = stageSelect.snapEps or 0.5
		local v8 = 10

		if stageSelect.phase == "leave" then
			snapEps = math.max(snapEps, 2)
			v8 = 35
		end

		if snapEps >= math.abs(v6) and v8 >= math.abs(stageSelect.v) then
			stageSelect.y = stageSelect.targetY or 0
			stageSelect.v = 0

			if stageSelect.phase == "leave" then
				stageSelect.active = false
				stageSelect.phase = "idle"
				stageSelect.stageRects = nil

				if not M._resumeModeAfterStage() then
					local stageSelectFlow3 = M._stageSelectFlow

					if stageSelectFlow3 then
						stageSelectFlow3.active = true
						stageSelectFlow3.phase = "show"
						stageSelectFlow3.t = 0
					end
				end
			elseif stageSelect.phase ~= "tomode" then
				stageSelect.phase = "idle"
			end
		end

		if stageSelect.diffActive or stageSelect.diffY and stageSelect.diffY < (ui.virtual.H or 720) then
			local v9 = ui and ui.virtual and ui.virtual.H or 720
			local machineActive = (stageSelect.diffActive or stageSelect.diffClosing or stageSelect.machineActive) and 0 or v9
			local v10 = 110
			local v11 = 16
			local v12 = machineActive - (stageSelect.diffY or v9)

			stageSelect.diffV = (stageSelect.diffV or 0) + v12 * v10 * a1
			stageSelect.diffV = stageSelect.diffV * math.exp(-v11 * a1)
			stageSelect.diffY = (stageSelect.diffY or v9) + stageSelect.diffV * a1

			if math.abs(v12) < 0.5 and math.abs(stageSelect.diffV) < 10 then
				stageSelect.diffY = machineActive
				stageSelect.diffV = 0
			end
		end

		stageSelect.diffAppearProg = stageSelect.diffAppearProg or {
			0,
			0,
			0
		}
		stageSelect.diffTimers = stageSelect.diffTimers or {
			0,
			0,
			0
		}

		local v13 = ui and ui.virtual and ui.virtual.H or 720
		local v14 = (stageSelect.y or 0) <= -v13 * 0.8
		local runSave = M.getRunSave(stageSelect.selectedStage) ~= nil
		local runSaveSlot = ui and ui.stageSelectOverlay and ui.stageSelectOverlay.runSaveSlot or {}
		local appearAfterHardProgress = tonumber(runSaveSlot.appearAfterHardProgress or 0.18) or 0.18
		local appearSpeed = tonumber(runSaveSlot.appearSpeed or 1.6) or 1.6

		stageSelect.saveSlotAppearTimer = tonumber(stageSelect.saveSlotAppearTimer or 0) or 0
		stageSelect.saveSlotAppearProg = tonumber(stageSelect.saveSlotAppearProg or 0) or 0

		for i = 1, 3 do
			local v15 = (i - 1) * 0.22

			if stageSelect.diffActive and v14 then
				stageSelect.diffTimers[i] = math.min(1.5, stageSelect.diffTimers[i] + a1 * 1.6)
			elseif not stageSelect.diffActive then
				local v16 = false

				if i == 3 then
					v16 = not runSave or stageSelect.saveSlotAppearProg <= 0.8
				elseif i == 2 then
					if stageSelect.diffAppearProg and stageSelect.diffAppearProg[3] <= 0.8 then
						v16 = true
					end
				elseif i == 1 and stageSelect.diffAppearProg and stageSelect.diffAppearProg[2] <= 0.8 then
					v16 = true
				end

				if v16 then
					stageSelect.diffTimers[i] = math.max(0, stageSelect.diffTimers[i] - a1 * 3.5)
				end
			end

			local v17 = fn11((stageSelect.diffTimers[i] - v15) / 0.8, 0, 1.5)

			stageSelect.diffAppearProg[i] = v17
		end

		if stageSelect.diffActive and v14 and runSave and appearAfterHardProgress <= (stageSelect.diffAppearProg[3] or 0) then
			stageSelect.saveSlotAppearTimer = math.min(1.2, stageSelect.saveSlotAppearTimer + a1 * appearSpeed)
		elseif not stageSelect.diffActive or not runSave then
			stageSelect.saveSlotAppearTimer = math.max(0, stageSelect.saveSlotAppearTimer - a1 * 3.5)
		end

		stageSelect.saveSlotAppearProg = fn11(stageSelect.saveSlotAppearTimer / 0.8, 0, 1.5)

		if stageSelect.diffClosing and stageSelect.diffAppearProg and stageSelect.diffAppearProg[1] <= 0.01 then
			stageSelect.targetY = 0
			stageSelect.diffClosing = false
		end

		if stageSelect._dropSfxT ~= nil and not stageSelect._dropSfxPlayed then
			stageSelect._dropSfxT = stageSelect._dropSfxT - a1

			if stageSelect._dropSfxT <= 0 then
				fn1()

				stageSelect._dropSfxPlayed = true
			end
		end

		local v18 = ui and ui.virtual and ui.virtual.H or 720
		local v19 = fn11(((stageSelect.y or 0) + v18) / math.max(1, v18), 0, 1)
		local v20 = fn11((v18 - (stageSelect.diffY or v18)) / math.max(1, v18), 0, 1)
		local v21 = math.max(v19, v20)
		local v22 = stageSelect.phase == "leave" and 0 or v21

		if stageSelect.back then
			stageSelect.back.alpha = fn13(stageSelect.back.alpha or 0, v22, a1 * 10)
		end

		if s25 and stageSelect.back then
			local v23 = a2 or -9999
			local v24 = a3 or -9999
			local imgW, imgH = s25:getDimensions()
			local v25 = 60
			local v26 = 60
			local v27 = 0.9
			local stagePage = fn11(stageSelect.back.alpha or 0, 0, 1)
			local scale2 = stageSelect.back.scale or v27
			local weight = imgW * scale2
			local v28 = imgH * scale2

			stageSelect.back.rect = {
				x = v25 - weight / 2,
				y = v26 - v28 / 2,
				w = weight,
				h = v28
			}

			local rect = stageSelect.back.rect
			local v29 = v23 >= rect.x and v23 <= rect.x + rect.w and v24 >= rect.y and v24 <= rect.y + rect.h

			if stagePage > 0.05 and v29 and not stageSelect.back._hovered and sound then
				if sound:isPlaying() then
					sound:stop()
				end

				if not Controller or not Controller.muteHover or not Controller.muteHover() then
					sound:play()
				end
			end

			stageSelect.back._hovered = v29

			local v30 = v27

			if stageSelect.back.pressed then
				v30 = 0.85
				stageSelect.back.scale = stageSelect.back.scale + (v30 - stageSelect.back.scale) * math.min(1, a1 * 20)
			elseif v29 then
				v30 = 1
				stageSelect.back.scale = stageSelect.back.scale + (v30 - stageSelect.back.scale) * math.min(1, a1 * 12)
			else
				stageSelect.back.scale = stageSelect.back.scale + (v30 - stageSelect.back.scale) * math.min(1, a1 * 10)
			end

			local v31 = fn13(0.82, 1, stagePage)

			stageSelect.back._drawScale = (stageSelect.back.scale or v27) * v31
		end

		require("src.ui.ranking").menuCrownUpdate(a1, a2 or -9999, a3 or -9999, stageSelect.diffActive == true and not stageSelect.machineActive and not stageSelect.diffClosing, stageSelect.back and stageSelect.back.alpha or 0)
		require("src.ui.ranking").menuPlaceUpdate(a2 or -9999, a3 or -9999, stageSelect.diffActive == true and not stageSelect.machineActive and not stageSelect.diffClosing)

		if (stageSelect.pageSlideT or 0) > 0 then
			stageSelect.pageSlideT = math.max(0, (stageSelect.pageSlideT or 0) - a1)

			if stageSelect.pageSlideT <= 0 then
				stageSelect.pageSlideDir = 0
				stageSelect.pageFrom = fn29(stageSelect)
				stageSelect.pageTo = fn29(stageSelect)

				if stageSelect.phase == "tomode" then
					stageSelect.active = false
					stageSelect.phase = "idle"
					stageSelect.stageRects = nil
					stageSelect.titleAlpha = nil

					M._resumeModeAfterStage()
				end
			end
		end

		if stageSelect.titleAlpha ~= nil then
			if stageSelect.phase == "tomode" then
				stageSelect.titleAlpha = math.max(0, stageSelect.titleAlpha - a1 / 0.25)
			elseif stageSelect.titleAlpha < 1 then
				stageSelect.titleAlpha = math.min(1, stageSelect.titleAlpha + a1 / 0.35)
			end
		end

		stageSelect.pageArrow = stageSelect.pageArrow or {
			scale = 1,
			hovered = false
		}

		local v32 = fn28(ui, stageSelect, math.floor((stageSelect.y or 0) + 0.5))
		local diffActive = not stageSelect.diffActive and fn34(ui, stageSelect, v32) or nil

		stageSelect.pageArrow.rect = diffActive

		local v33 = a2 or -9999
		local v34 = a3 or -9999
		local v35 = false

		if diffActive and (stageSelect.pageSlideT or 0) <= 0 then
			v35 = v33 >= diffActive.x and v33 <= diffActive.x + diffActive.w and v34 >= diffActive.y and v34 <= diffActive.y + diffActive.h
		end

		if v35 and not stageSelect.pageArrow.hovered and sound then
			if sound:isPlaying() then
				sound:stop()
			end

			if not Controller or not Controller.muteHover or not Controller.muteHover() then
				sound:play()
			end
		end

		stageSelect.pageArrow.hovered = v35

		local pagePressed = stageSelect.pagePressed and 0.9 or v35 and 1.1 or 1

		stageSelect.pageArrow.scale = fn13(stageSelect.pageArrow.scale or 1, pagePressed, a1 * (stageSelect.pagePressed and 20 or 12))

		local v36 = a2 or -9999
		local v37 = a3 or -9999
		local v38 = math.floor((stageSelect.y or 0) + 0.5)
		local v39 = fn28(ui, stageSelect, v38)
		local hoveredIndex = stageSelect.hoveredIndex
		local v40

		if v39 then
			stageSelect.stageRects = {}

			for j = 1, v39.cols or 3 do
				local v41 = fn30(stageSelect, j)
				local v42 = v39.x0 + (j - 1) * (v39.cardW * v39.scale + v39.gap)
				local y0 = v39.y0
				local weight2 = v39.cardW * v39.scale
				local v43 = v39.cardH * v39.scale
				local v44 = {
					x = v42,
					yBase = y0,
					y = y0,
					w = weight2,
					h = v43,
					s = v39.scale,
					stageKey = v41
				}
				local v45, v46 = fn31(v41)

				if v45 then
					local width = v45:getWidth()
					local height = v45:getHeight()
					local v47

					v44.stageArtX, v47 = math.floor(v42 + (v39.cardW * v39.scale - width * v39.scale) * 0.5 + 0.5), math.floor(y0 + (v39.cardH * v39.scale - height * v39.scale) * 0.5 + 0.5)
					v44.stageArtYBase = v47
					v44.stageArtY = v47
					v44.stageArtData = v46
				end

				stageSelect.stageRects[j] = v44

				local v48 = j == 1 and s28 or s29

				if not v48 or not ((stageSelect.pageSlideT or 0) <= 0) then
					if (stageSelect.pageSlideT or 0) <= 0 and v42 <= v36 and v36 <= v42 + weight2 and y0 <= v37 and v37 <= y0 + v43 then
						v40 = j
					end
				else
					local v49 = hoveredIndex == j and 2 or 1

					if fn26(v48, v36, v37, v42, y0, v39.scale, v49, 0.05) then
						v40 = j
					elseif v44.stageArtData and v44.stageArtX and v44.stageArtYBase and fn26(v44.stageArtData, v36, v37, v44.stageArtX, v44.stageArtYBase, v39.scale, v49, 0.05) then
						v40 = j
					end
				end
			end
		else
			stageSelect.stageRects = nil
		end

		local v50 = 0.1

		if v40 == nil and hoveredIndex ~= nil then
			stageSelect.hoverGraceT = (stageSelect.hoverGraceT or 0) + a1

			if v50 >= (stageSelect.hoverGraceT or 0) then
				v40 = hoveredIndex
			end
		else
			stageSelect.hoverGraceT = 0
		end

		stageSelect.hoveredIndex = v40

		if v40 and v40 ~= hoveredIndex and sound then
			if sound:isPlaying() then
				sound:stop()
			end

			if not Controller or not Controller.muteHover or not Controller.muteHover() then
				sound:play()
			end
		end

		stageSelect.hoverProg = stageSelect.hoverProg or {}
		stageSelect.pressedProg = stageSelect.pressedProg or {}
		stageSelect.clickFeedbacks = stageSelect.clickFeedbacks or {}

		local cols = v39 and v39.cols or 3

		for k = 1, cols do
			local v51 = stageSelect.hoveredIndex == k and 1 or 0

			stageSelect.hoverProg[k] = fn13(stageSelect.hoverProg[k] or 0, v51, a1 * 14)

			if stageSelect.clickFeedbacks[k] and stageSelect.clickFeedbacks[k] > 0 then
				stageSelect.clickFeedbacks[k] = stageSelect.clickFeedbacks[k] - a1

				if stageSelect.clickFeedbacks[k] < 0 then
					stageSelect.clickFeedbacks[k] = 0
				end
			end

			stageSelect.shakeFeedbacks = stageSelect.shakeFeedbacks or {}

			if stageSelect.shakeFeedbacks[k] and stageSelect.shakeFeedbacks[k] > 0 then
				stageSelect.shakeFeedbacks[k] = stageSelect.shakeFeedbacks[k] - a1

				if stageSelect.shakeFeedbacks[k] < 0 then
					stageSelect.shakeFeedbacks[k] = 0
				end
			end

			local v52 = stageSelect.clickFeedbacks[k] and stageSelect.clickFeedbacks[k] > 0
			local pressedIndex = (stageSelect.pressedIndex == k or v52) and 1 or 0

			stageSelect.pressedProg[k] = fn13(stageSelect.pressedProg[k] or 0, pressedIndex, a1 * 25)
		end

		stageSelect.unlockedStages = stageSelect.unlockedStages or {
			true,
			false,
			false,
			false,
			false,
			false
		}

		if not stageSelect.prevUnlockedStages then
			stageSelect.prevUnlockedStages = {}

			for k2, v in pairs(stageSelect.unlockedStages) do
				stageSelect.prevUnlockedStages[k2] = v
			end
		end

		stageSelect.unlockAnims = stageSelect.unlockAnims or {}
		stageSelect.pendingStageUnlockAnims = stageSelect.pendingStageUnlockAnims or {}
		stageSelect.newStages = stageSelect.newStages or {}

		for i2 = 1, stageSelect.maxStages or 6 do
			local v53 = _G.isDemoContentLocked and _G.isDemoContentLocked(i2, 1)
			local v54 = stageSelect.unlockedStages[i2] == true and not v53
			local v55 = stageSelect.prevUnlockedStages[i2] == true

			if v53 then
				stageSelect.unlockedStages[i2] = false
			end

			if v54 and not v55 then
				stageSelect.pendingStageUnlockAnims[i2] = true
				stageSelect.newStages[i2] = true
			elseif v53 or not v54 and v55 then
				stageSelect.unlockAnims[i2] = nil
				stageSelect.pendingStageUnlockAnims[i2] = nil
				stageSelect.newStages[i2] = nil
			end

			stageSelect.prevUnlockedStages[i2] = v54
		end

		if v39 and (stageSelect.pageSlideT or 0) <= 0 and not stageSelect.diffActive then
			for i3 = 1, v39.cols or 3 do
				local v56 = fn30(stageSelect, i3)

				if stageSelect.pendingStageUnlockAnims[v56] and stageSelect.unlockedStages[v56] == true then
					stageSelect.unlockAnims[v56] = {
						t = 0,
						active = true,
						duration = 1.6
					}
					stageSelect.pendingStageUnlockAnims[v56] = nil
				end
			end
		end

		for i4 = 1, stageSelect.maxStages or 6 do
			local unlockAnims = stageSelect.unlockAnims[i4]

			if unlockAnims and unlockAnims.active then
				unlockAnims.t = unlockAnims.t + a1

				if unlockAnims.t >= unlockAnims.duration then
					unlockAnims.active = false
					unlockAnims.t = unlockAnims.duration
				end
			end
		end

		if stageSelect.diffY and stageSelect.diffY < (ui.virtual.H or 720) then
			local v57 = a2 or -9999
			local v58 = a3 or -9999
			local v59 = 0
			local v60 = fn39(ui, v59)
			local v61

			if v60 then
				stageSelect.diffRects = {}

				for diffPressedIdx = 1, 3 do
					local v62 = v60.x0 + (diffPressedIdx - 1) * (v60.cardW * v60.scale + v60.gap)
					local y1 = v60.y0
					local v63, v64 = M._diffCard(diffPressedIdx)
					local v65 = v63 and v63:getWidth() or v60.cardW
					local v66 = v62 - math.floor((v65 - v60.cardW) * 0.5 * v60.scale + 0.5)

					stageSelect.diffRects[diffPressedIdx] = {
						x = v66,
						y = y1,
						w = v65 * v60.scale,
						h = v60.cardH * v60.scale,
						s = v60.scale,
						hidden = v63 == nil or nil
					}

					if v64 and fn26(v64, v57, v58, v66, y1, v60.scale, 1, 0.05) then
						v61 = diffPressedIdx
					end
				end
			else
				stageSelect.diffRects = nil
			end

			stageSelect.diffHoverIdx = v61
			stageSelect.diffHoverProg = stageSelect.diffHoverProg or {
				0,
				0,
				0
			}
			stageSelect.diffPressedProg = stageSelect.diffPressedProg or {
				0,
				0,
				0
			}
			stageSelect.diffClickFeedbacks = stageSelect.diffClickFeedbacks or {
				0,
				0,
				0
			}

			for i5 = 1, 3 do
				local v67 = stageSelect.diffHoverIdx == i5 and 1 or 0

				stageSelect.diffHoverProg[i5] = fn13(stageSelect.diffHoverProg[i5] or 0, v67, a1 * 14)

				if stageSelect.diffClickFeedbacks[i5] and stageSelect.diffClickFeedbacks[i5] > 0 then
					stageSelect.diffClickFeedbacks[i5] = stageSelect.diffClickFeedbacks[i5] - a1
				end

				stageSelect.diffShakeFeedbacks = stageSelect.diffShakeFeedbacks or {}

				if stageSelect.diffShakeFeedbacks[i5] and stageSelect.diffShakeFeedbacks[i5] > 0 then
					stageSelect.diffShakeFeedbacks[i5] = stageSelect.diffShakeFeedbacks[i5] - a1

					if stageSelect.diffShakeFeedbacks[i5] < 0 then
						stageSelect.diffShakeFeedbacks[i5] = 0
					end
				end

				local diffClickFeedbacks = (stageSelect.diffPressedIdx == i5 or stageSelect.diffClickFeedbacks[i5] and stageSelect.diffClickFeedbacks[i5] > 0) and 1 or 0

				stageSelect.diffPressedProg[i5] = fn13(stageSelect.diffPressedProg[i5] or 0, diffClickFeedbacks, a1 * 25)
			end

			local runSave2 = M.getRunSave(stageSelect.selectedStage) and stageSelect.diffActive and (stageSelect.saveSlotAppearProg or 0) >= 0.35 and fn40(ui) or nil

			stageSelect.saveSlotRect = runSave2
			stageSelect.saveSlotHovered = runSave2 ~= nil and v57 >= runSave2.x and v57 <= runSave2.x + runSave2.w and v58 >= runSave2.y and v58 <= runSave2.y + runSave2.h
			stageSelect.saveSlotHoverProg = fn13(stageSelect.saveSlotHoverProg or 0, stageSelect.saveSlotHovered and 1 or 0, a1 * 14)
			stageSelect.saveSlotClickFeedback = math.max(0, (tonumber(stageSelect.saveSlotClickFeedback or 0) or 0) - a1)

			local saveSlotPressed = stageSelect.saveSlotPressed or (stageSelect.saveSlotClickFeedback or 0) > 0

			stageSelect.saveSlotPressedProg = fn13(stageSelect.saveSlotPressedProg or 0, saveSlotPressed and 1 or 0, a1 * 25)

			if not runSave2 then
				stageSelect.saveSlotPressed = false
				stageSelect.saveSlotClickFeedback = 0
				stageSelect.saveSlotHoverProg = fn13(stageSelect.saveSlotHoverProg or 0, 0, a1 * 14)
				stageSelect.saveSlotPressedProg = fn13(stageSelect.saveSlotPressedProg or 0, 0, a1 * 25)
			end
		end
	end

	local v68 = M._updateMachineSelect(a1, a2, a3)

	if v68 then
		return v68
	end

	M._updateModeSelect(a1, a2, a3)

	if M.inputCooldown and M.inputCooldown > 0 then
		M.inputCooldown = M.inputCooldown - a1

		if M.inputCooldown < 0 then
			M.inputCooldown = 0
		end
	end

	if M.collectionShake then
		M.collectionShake.t = (M.collectionShake.t or 0) + a1

		local dur = M.collectionShake.dur or 0

		if dur > 0 and dur <= (M.collectionShake.t or 0) then
			M.collectionShake = nil
		end
	end

	if M.achievementShake then
		M.achievementShake.t = (M.achievementShake.t or 0) + a1

		local dur2 = M.achievementShake.dur or 0

		if dur2 > 0 and dur2 <= (M.achievementShake.t or 0) then
			M.achievementShake = nil
		end
	end

	if s66 then
		s67 = s67 - a1

		if s67 <= 0 then
			local v69 = s66

			s66 = nil

			if v69 ~= "open_exit_modal" then
				if v69 == "play" then
					if not M.exitConfirm or not M.exitConfirm.active then
						M._beginModeSelect()
					end

					return nil
				end

				if v69 == "collection" then
					if (not M.exitConfirm or not M.exitConfirm.active) and not M.collectionLocked then
						fn45()
					end

					return nil
				end

				return v69
			else
				M.openConfirm(ui, "exit", Language.getText("menu_exit_confirm", ui and ui.menuSettings and ui.menuSettings.language or "ko"))

				return nil
			end
		end
	end

	if not s58 then
		fn47()
	end

	for i6, item in ipairs(list) do
		if item.sheetAnim then
			item.animT = (item.animT or 0) + a1

			local frameDur = item.frameDur or 0.17

			while frameDur <= item.animT do
				item.animT = item.animT - frameDur

				local frameCount = item.frameCount or 1

				item.frameIndex = (item.frameIndex or 1) % frameCount + 1
			end
		end

		item.x = (item.x - item.speed * a1) % item.img:getWidth()
	end

	for i7, item2 in ipairs(list2) do
		item2.x = item2.x + item2.speedX * a1
		item2.y = item2.y + item2.speedY * a1
		item2.t = item2.t + a1

		if item2.x < 0 then
			item2.x = 1280
		end

		if item2.x > 1280 then
			item2.x = 0
		end

		if item2.y < 0 then
			item2.y = 720
		end

		if item2.y > 720 then
			item2.y = 0
		end
	end

	fn16(s65, a1)

	local stageSelect2 = M.stageSelect

	if fn25(stageSelect2) then
		local difficultyTitle = ui and ui.stageSelectOverlay and ui.stageSelectOverlay.difficultyTitle or {}

		fn17(difficultyTitle)
		fn23(s62, a1)
	end

	local exitConfirm2 = M.exitConfirm

	if exitConfirm2.active then
		local restartConfirm = ui and ui.restartConfirm or {}
		local spring2 = restartConfirm.spring or {}
		local v70 = spring2.k or 90
		local damping2 = spring2.damping or 12
		local maxVel2 = spring2.maxVel or 2000
		local targetY = exitConfirm2.targetY

		if exitConfirm2.leaving then
			targetY = ui and ui.virtual and ui.virtual.H or 720
		end

		local v71 = (targetY - exitConfirm2.y) * v70 - damping2 * exitConfirm2.v

		exitConfirm2.v = exitConfirm2.v + v71 * a1

		if maxVel2 < exitConfirm2.v then
			exitConfirm2.v = maxVel2
		elseif exitConfirm2.v < -maxVel2 then
			exitConfirm2.v = -maxVel2
		end

		exitConfirm2.y = exitConfirm2.y + exitConfirm2.v * a1

		if exitConfirm2.leaving then
			local v72 = ui and ui.virtual and ui.virtual.H or 720

			if exitConfirm2.y >= v72 - 1 then
				exitConfirm2.active = false
				exitConfirm2.leaving = false
			end
		elseif math.abs(exitConfirm2.v) < 0.02 and math.abs(targetY - exitConfirm2.y) < 0.5 then
			exitConfirm2.y = targetY
			exitConfirm2.v = 0
		end

		local hoverUnderline = restartConfirm.hoverUnderline

		if hoverUnderline and hoverUnderline.enabled ~= false and not exitConfirm2.leaving then
			exitConfirm2.ulYesProg = exitConfirm2.ulYesProg or 0
			exitConfirm2.ulNoProg = exitConfirm2.ulNoProg or 0

			local px = exitConfirm2.px or a2 or 0
			local py = exitConfirm2.py or a3 or 0

			local function fn69(rect2)
				return rect2 and px >= rect2.x and px <= rect2.x + rect2.w and py >= rect2.y and py <= rect2.y + rect2.h
			end

			local v73 = fn69(exitConfirm2.rectYes)
			local v74 = fn69(exitConfirm2.rectNo)
			local drawDurSec = math.max(hoverUnderline.drawDurSec or 0.15, 0.001)
			local retractDurSec = math.max(hoverUnderline.retractDurSec or 0.1, 0.001)
			local v75 = a1 / drawDurSec
			local v76 = a1 / retractDurSec

			if v73 then
				exitConfirm2.ulYesProg = exitConfirm2.ulYesProg + v75
			else
				exitConfirm2.ulYesProg = exitConfirm2.ulYesProg - v76
			end

			if v74 then
				exitConfirm2.ulNoProg = exitConfirm2.ulNoProg + v75
			else
				exitConfirm2.ulNoProg = exitConfirm2.ulNoProg - v76
			end

			if exitConfirm2.ulYesProg < 0 then
				exitConfirm2.ulYesProg = 0
			elseif exitConfirm2.ulYesProg > 1 then
				exitConfirm2.ulYesProg = 1
			end

			if exitConfirm2.ulNoProg < 0 then
				exitConfirm2.ulNoProg = 0
			elseif exitConfirm2.ulNoProg > 1 then
				exitConfirm2.ulNoProg = 1
			end
		end
	end

	local v77 = (tonumber(M._menuFadeAlpha or 1) or 1) > 0.05 and (not M.stageSelect or not M.stageSelect.active) and (not M.exitConfirm or not M.exitConfirm.active) and not M._ms().isActive()

	if not v77 or not M.buttons or not s13 and not s14 and not s15 and not s16 then
		M._lastMenuHoverId = nil
	else
		local v78 = a2 or -9999
		local v79 = a3 or -9999
		local v80 = M.inputCooldown == 0 and fn6(M.buttons, v78, v79) or nil
		local v81

		for i8, button in ipairs(M.buttons) do
			button.scale = button.scale or 1

			local v82 = v80 == i8
			local v83 = 1

			if button.pressed and M.inputCooldown == 0 then
				local v84 = 0.9130434782608696

				button.scale = button.scale + (v84 - button.scale) * math.min(1, a1 * 20)
			elseif v82 then
				local v85 = 1.1304347826086958

				button.scale = button.scale + (v85 - button.scale) * math.min(1, a1 * 12)
			else
				local v86 = 1

				button.scale = button.scale + (v86 - button.scale) * math.min(1, a1 * 10)
			end

			if M.inputCooldown > 0 then
				button.pressed = false
			end

			if v82 then
				v81 = button.id or i8
			end
		end

		if v81 ~= M._lastMenuHoverId then
			if v81 and sound then
				if sound:isPlaying() then
					sound:stop()
				end

				if not Controller or not Controller.muteHover or not Controller.muteHover() then
					sound:play()
				end
			end

			M._lastMenuHoverId = v81
		end
	end

	local function fn70()
		if sound then
			if sound:isPlaying() then
				sound:stop()
			end

			if not Controller or not Controller.muteHover or not Controller.muteHover() then
				sound:play()
			end
		end
	end

	M.upgradeState = M.upgradeState or {
		scale = 1
	}
	M.collectionState = M.collectionState or {
		scale = 1
	}
	M.achievementState = M.achievementState or {
		scale = 1
	}
	M.discordState = M.discordState or {
		scale = 1
	}

	if v77 then
		local v87 = a2 or -9999
		local v88 = a3 or -9999
		local v89 = M.upgradeRect and v87 >= M.upgradeRect.x and v87 <= M.upgradeRect.x + M.upgradeRect.w and v88 >= M.upgradeRect.y and v88 <= M.upgradeRect.y + M.upgradeRect.h
		local v90 = M.collectionRect and v87 >= M.collectionRect.x and v87 <= M.collectionRect.x + M.collectionRect.w and v88 >= M.collectionRect.y and v88 <= M.collectionRect.y + M.collectionRect.h
		local v91 = M.achievementRect and v87 >= M.achievementRect.x and v87 <= M.achievementRect.x + M.achievementRect.w and v88 >= M.achievementRect.y and v88 <= M.achievementRect.y + M.achievementRect.h
		local v92 = M.discordRect and v87 >= M.discordRect.x and v87 <= M.discordRect.x + M.discordRect.w and v88 >= M.discordRect.y and v88 <= M.discordRect.y + M.discordRect.h

		if v89 and not M._upgradeHovering then
			fn70()
		end

		if v90 and not M._collectionHovering then
			fn70()
		end

		if v91 and not M._achievementHovering then
			fn70()
		end

		if v92 and not M._discordHovering then
			fn70()
		end

		M._upgradeHovering = v89
		M._collectionHovering = v90
		M._achievementHovering = v91
		M._discordHovering = v92
		M.upgradeState = fn10(M.upgradeState, M.upgradeRect, a1, v87, v88, M.inputCooldown)
		M.collectionState = fn10(M.collectionState, M.collectionRect, a1, v87, v88, M.inputCooldown)
		M.achievementState = fn10(M.achievementState, M.achievementRect, a1, v87, v88, M.inputCooldown)
		M.discordState = fn10(M.discordState, M.discordRect, a1, v87, v88, M.inputCooldown)
	else
		M._upgradeHovering = nil
		M._collectionHovering = nil
		M._achievementHovering = nil
		M._discordHovering = nil
	end

	M._collectionHintAlpha = M._collectionHintAlpha or 0

	local collectionHovering = v77 and M.collectionLocked and M._collectionHovering and 1 or 0

	M._collectionHintAlpha = M._collectionHintAlpha + (collectionHovering - M._collectionHintAlpha) * math.min(1, a1 * 14)
	M._achievementHintAlpha = M._achievementHintAlpha or 0

	local achievementHovering = v77 and M.achievementLocked and M._achievementHovering and 1 or 0

	M._achievementHintAlpha = M._achievementHintAlpha + (achievementHovering - M._achievementHintAlpha) * math.min(1, a1 * 14)

	M._updateEndlessMedalHints(a1, a2, a3)
end

local function fn48(ui2, a1, a2, a3, language, a4, a5, a6, a7)
	local v1 = (a6 or 0) * a3

	if v1 < 0.02 or not a4 then
		return
	end

	local v2 = a5 or {}
	local text = Language.getText(a7, language)

	if not text or text == a7 then
		text = Language.getText("menu_full_version_locked_hint", language)
	end

	local v3 = s3 or s2 or love.graphics.getFont()

	love.graphics.setFont(v3)

	local lockedHintScale = tonumber(v2.lockedHintScale) or 0.95
	local lockedHintPadPx = tonumber(v2.lockedHintPadPx) or 6
	local lockedHintTextOffsetY = tonumber(v2.lockedHintTextOffsetY) or -2
	local width = v3:getWidth(text) * lockedHintScale
	local height = v3:getHeight() * lockedHintScale
	local v4 = math.ceil(width + lockedHintPadPx * 2)
	local v5 = math.ceil(height + lockedHintPadPx * 2)
	local lockedHintGapPx = tonumber(v2.lockedHintGapPx) or 8
	local v6 = a4
	local v7 = math.floor(v6.x + v6.w / 2 - v4 / 2)
	local v8 = math.floor(v6.y - lockedHintGapPx - v5)

	if v7 < 6 then
		v7 = 6
	end

	if v7 + v4 > a1 - 6 then
		v7 = a1 - 6 - v4
	end

	if v8 < 6 then
		v8 = 6
	end

	local v9 = 0.92 * v1
	local v10 = {
		0.95,
		0.9,
		0.78,
		v1
	}
	local v11 = {
		0.06,
		0.05,
		0.08,
		v9
	}
	local tooltip = ui2 and ui2.tooltip

	if tooltip and tooltip.drawPixelRoundedRect then
		tooltip:drawPixelRoundedRect(v7, v8, v4, v5, v11, v11)
	else
		love.graphics.setColor(v11)
		love.graphics.rectangle("fill", v7, v8, v4, v5)
	end

	love.graphics.setColor(v10)

	local v12 = math.floor(v7 + (v4 - width) * 0.5 + 0.5)
	local v13 = math.floor(v8 + lockedHintPadPx + lockedHintTextOffsetY + 0.5)

	love.graphics.print(text, v12, v13, 0, lockedHintScale, lockedHintScale)
	love.graphics.setColor(1, 1, 1, 1)
end

local function fn49(language)
	return Language.getText("menu_full_version_locked_hint", language)
end

function M._drawLockedCardHint(ui2, rect, fullVersion, a1, a2)
	if not rect or not fullVersion then
		return
	end

	local v1 = ui2 and ui2.virtual and ui2.virtual.W or 1280
	local v2 = ui2 and ui2.virtual and ui2.virtual.H or 720
	local v3 = s2 or love.graphics.getFont()
	local prevFont = love.graphics.getFont()

	love.graphics.setFont(v3)

	local v4 = 0.9
	local v5 = 8
	local v6 = 5
	local width = v3:getWidth(fullVersion) * v4
	local height = v3:getHeight() * v4
	local v7 = math.ceil(width + v5 * 2)
	local v8 = math.ceil(height + v6 * 2)
	local v9 = math.floor(rect.x + rect.w * 0.5 - v7 * 0.5 + 0.5)
	local v10 = math.floor(rect.y - v8 - 8 + 0.5)

	if a2 then
		v10 = math.floor(rect.y + rect.h + 8 + 0.5)
	end

	if v9 < 8 then
		v9 = 8
	end

	if v9 + v7 > v1 - 8 then
		v9 = v1 - 8 - v7
	end

	if a2 and v10 + v8 > v2 - 8 then
		v10 = math.floor(rect.y - v8 - 8 + 0.5)
	end

	if v10 < 8 then
		v10 = math.floor(rect.y + rect.h + 8 + 0.5)
	end

	local v11 = math.min(1, a1 or 1)
	local tooltip = ui2 and ui2.tooltip
	local v12 = {
		0.06,
		0.05,
		0.08,
		0.92 * v11
	}

	if tooltip and tooltip.drawPixelRoundedRect then
		tooltip:drawPixelRoundedRect(v9, v10, v7, v8, v12, v12)
	else
		love.graphics.setColor(v12)
		love.graphics.rectangle("fill", v9, v10, v7, v8)
	end

	love.graphics.setColor(0.95, 0.9, 0.78, v11)
	love.graphics.print(fullVersion, math.floor(v9 + v5 + 0.5), math.floor(v10 + v6 - 1 + 0.5), 0, v4, v4)
	love.graphics.setFont(prevFont)
	love.graphics.setColor(1, 1, 1, 1)
end

local function fn50(ui2, rect, a1, stageKey)
	if not ui2 or not rect or not a1 or not (a1 > 0.02) then
		return
	end

	local language = ui2.menuSettings and ui2.menuSettings.language or "ko"
	local v1
	local v2 = _G.isDemoContentLocked and _G.isDemoContentLocked(stageKey, 1) and "menu_full_version_locked_hint" or stageKey == 3 and "menu_stage_3_locked_hint" or stageKey == 2 and "menu_stage_2_locked_hint" or "menu_stage_locked_hint"
	local text = Language.getText(v2, language)
	local prevFont = love.graphics.getFont()
	local v3 = s2 or prevFont

	love.graphics.setFont(v3)

	local v4 = ui2.virtual and ui2.virtual.W or 1280
	local v5 = 0.9
	local v6 = 7
	local width = v3:getWidth(text) * v5
	local height = v3:getHeight() * v5
	local v7 = math.ceil(width + v6 * 2)
	local v8 = math.ceil(height + v6 * 2)
	local v9 = math.floor(rect.x + rect.w * 0.5 - v7 * 0.5 + 0.5)
	local v10 = math.floor(rect.y + rect.h + 10 + 0.5)

	if v9 < 8 then
		v9 = 8
	end

	if v9 + v7 > v4 - 8 then
		v9 = v4 - 8 - v7
	end

	local v11 = ui2.virtual and ui2.virtual.H or 720

	if v10 + v8 > v11 - 8 then
		v10 = math.floor(rect.y - v8 - 10 + 0.5)
	end

	if v10 < 8 then
		v10 = 8
	end

	local v12 = math.min(1, a1)
	local v13 = {
		0.06,
		0.05,
		0.08,
		0.92 * v12
	}
	local v14 = {
		0.95,
		0.9,
		0.78,
		v12
	}
	local tooltip = ui2.tooltip

	if not tooltip or not tooltip.drawPixelRoundedRect then
		love.graphics.setColor(v13)
		love.graphics.rectangle("fill", v9, v10, v7, v8)
	else
		tooltip:drawPixelRoundedRect(v9, v10, v7, v8, v13, v13)
	end

	love.graphics.setColor(v14)
	love.graphics.print(text, math.floor(v9 + v6 + 0.5), math.floor(v10 + v6 - 1 + 0.5), 0, v5, v5)
	love.graphics.setFont(prevFont)
	love.graphics.setColor(1, 1, 1, 1)
end

local function fn51()
	local stageSelect = M.stageSelect

	if not stageSelect then
		return
	end

	if stageSelect.unlockedStages == nil then
		stageSelect.unlockedStages = {
			true,
			false,
			false,
			false,
			false,
			false
		}
	end

	local clearedDifficulties = stageSelect.clearedDifficulties or {}

	stageSelect.unlockedStages[1] = true
	stageSelect.unlockedStages[2] = clearedDifficulties[1] and clearedDifficulties[1][2] == true
	stageSelect.unlockedStages[3] = clearedDifficulties[2] and clearedDifficulties[2][2] == true
	stageSelect.unlockedStages[4] = clearedDifficulties[3] and clearedDifficulties[3][2] == true or false
	stageSelect.unlockedStages[5] = clearedDifficulties[4] and clearedDifficulties[4][2] == true
	stageSelect.unlockedStages[6] = clearedDifficulties[5] and clearedDifficulties[5][2] == true

	for i = 1, stageSelect.maxStages or 6 do
		if _G.isDemoContentLocked and _G.isDemoContentLocked(i, 1) then
			stageSelect.unlockedStages[i] = false

			if stageSelect.unlockAnims then
				stageSelect.unlockAnims[i] = nil
			end

			if stageSelect.pendingStageUnlockAnims then
				stageSelect.pendingStageUnlockAnims[i] = nil
			end

			if stageSelect.newStages then
				stageSelect.newStages[i] = nil
			end
		end
	end
end

function s64(a1)
	local stageSelect = M.stageSelect

	if not stageSelect then
		return true
	end

	if _G.isDemoContentLocked and _G.isDemoContentLocked(a1, 1) then
		return false
	end

	fn51()

	if a1 == 1 then
		return true
	end

	return stageSelect.unlockedStages[a1] == true
end

local function fn52(selectedStage, diffPressedIdx)
	local stageSelect = M.stageSelect

	if not stageSelect then
		return true
	end

	if _G.isDemoContentLocked and _G.isDemoContentLocked(selectedStage, diffPressedIdx) then
		return false
	end

	if diffPressedIdx == 1 then
		return true
	end

	if stageSelect.unlockedDifficulties == nil then
		stageSelect.unlockedDifficulties = {
			{
				true,
				false,
				false
			},
			{
				true,
				false,
				false
			},
			{
				true,
				false,
				false
			}
		}
	end

	local v1 = selectedStage or 1

	if not stageSelect.unlockedDifficulties[v1] then
		stageSelect.unlockedDifficulties[v1] = {
			true,
			false,
			false
		}
	end

	local clearedDifficulties = stageSelect.clearedDifficulties
	local v2 = clearedDifficulties and clearedDifficulties[v1] or {}

	stageSelect.unlockedDifficulties[v1][1] = true
	stageSelect.unlockedDifficulties[v1][2] = v2[1] == true
	stageSelect.unlockedDifficulties[v1][3] = v2[1] == true and v2[2] == true

	return stageSelect.unlockedDifficulties[v1][diffPressedIdx] == true
end

local function fn53(a1)
	local stageSelect = M.stageSelect

	if not stageSelect then
		return
	end

	local v1 = math.max(1, math.floor(tonumber(a1 or 1) or 1))

	stageSelect.unlockedDifficulties = stageSelect.unlockedDifficulties or {
		{
			true,
			false,
			false
		},
		{
			true,
			false,
			false
		},
		{
			true,
			false,
			false
		}
	}

	local clearedDifficulties = stageSelect.clearedDifficulties and stageSelect.clearedDifficulties[v1] or {}

	stageSelect.unlockedDifficulties[v1] = stageSelect.unlockedDifficulties[v1] or {}
	stageSelect.unlockedDifficulties[v1][1] = true
	stageSelect.unlockedDifficulties[v1][2] = clearedDifficulties[1] == true
	stageSelect.unlockedDifficulties[v1][3] = clearedDifficulties[1] == true and clearedDifficulties[2] == true
end

local function fn54(a1, a2)
	local stageSelect = M.stageSelect

	if not stageSelect then
		return
	end

	local v1 = math.max(1, math.floor(tonumber(a1 or 1) or 1))
	local v2 = math.max(1, math.floor(tonumber(a2 or 1) or 1))

	if v2 >= 3 then
		return
	end

	stageSelect.unlockedDifficulties = stageSelect.unlockedDifficulties or {
		{
			true,
			false,
			false
		},
		{
			true,
			false,
			false
		},
		{
			true,
			false,
			false
		}
	}
	stageSelect.unlockedDifficulties[v1] = stageSelect.unlockedDifficulties[v1] or {
		true,
		false,
		false
	}
	stageSelect.unlockedDifficulties[v1][v2 + 1] = true
end

local function fn55()
	local stageSelect = M.stageSelect

	if not stageSelect then
		return nil
	end

	stageSelect.clearedDifficulties = stageSelect.clearedDifficulties or {}

	for i = 1, 3 do
		stageSelect.clearedDifficulties[i] = stageSelect.clearedDifficulties[i] or {}
	end

	return stageSelect.clearedDifficulties
end

function M.markDifficultyCleared(a1, a2)
	local v1 = fn55()

	if not v1 then
		return false
	end

	local v2 = math.max(1, math.floor(tonumber(a1 or 1) or 1))
	local v3 = math.max(1, math.floor(tonumber(a2 or 1) or 1))

	v1[v2] = v1[v2] or {}

	fn54(v2, v3)

	if v1[v2][v3] == true then
		return false
	end

	v1[v2][v3] = true

	local stageSelect = M.stageSelect

	if stageSelect then
		stageSelect.pendingClearMedalReveals = stageSelect.pendingClearMedalReveals or {}
		stageSelect.pendingClearMedalReveals[v2] = stageSelect.pendingClearMedalReveals[v2] or {}
		stageSelect.pendingClearMedalReveals[v2][v3] = true

		if v3 < 3 and (not _G.isDemoContentLocked or not _G.isDemoContentLocked(v2, v3 + 1)) then
			stageSelect.pendingDifficultyUnlockAnims = stageSelect.pendingDifficultyUnlockAnims or {}
			stageSelect.pendingDifficultyUnlockAnims[v2] = stageSelect.pendingDifficultyUnlockAnims[v2] or {}
			stageSelect.pendingDifficultyUnlockAnims[v2][v3 + 1] = true
		end

		fn51()
	end

	return true
end

function M.toggleDifficultyCleared(a1, a2)
	local v1 = fn55()

	if not v1 then
		return false
	end

	local v2 = math.max(1, math.floor(tonumber(a1 or 1) or 1))
	local v3 = math.max(1, math.floor(tonumber(a2 or 1) or 1))

	v1[v2] = v1[v2] or {}
	v1[v2][v3] = v1[v2][v3] ~= true

	fn53(v2)

	if v1[v2][v3] == true and M.stageSelect then
		M.stageSelect.pendingClearMedalReveals = M.stageSelect.pendingClearMedalReveals or {}
		M.stageSelect.pendingClearMedalReveals[v2] = M.stageSelect.pendingClearMedalReveals[v2] or {}
		M.stageSelect.pendingClearMedalReveals[v2][v3] = true

		if v3 < 3 and (not _G.isDemoContentLocked or not _G.isDemoContentLocked(v2, v3 + 1)) then
			M.stageSelect.pendingDifficultyUnlockAnims = M.stageSelect.pendingDifficultyUnlockAnims or {}
			M.stageSelect.pendingDifficultyUnlockAnims[v2] = M.stageSelect.pendingDifficultyUnlockAnims[v2] or {}
			M.stageSelect.pendingDifficultyUnlockAnims[v2][v3 + 1] = true
		end
	end

	fn51()

	return v1[v2][v3] == true
end

function M.isDifficultyCleared(selectedStage, diffPressedIdx)
	local v1 = fn55()
	local v2 = math.max(1, math.floor(tonumber(selectedStage or 1) or 1))
	local v3 = math.max(1, math.floor(tonumber(diffPressedIdx or 1) or 1))

	return v1 and v1[v2] and v1[v2][v3] == true
end

function M.isStageCleared(selectedStage)
	local v1 = fn55()
	local v2 = math.max(1, math.floor(tonumber(selectedStage or 1) or 1))

	if not v1 or not v1[v2] then
		return false
	end

	for i = 1, 3 do
		if v1[v2][i] == true then
			return true
		end
	end

	return false
end

local function fn56(selectedStage, a1)
	return M.isDifficultyCleared and M.isDifficultyCleared(selectedStage, a1)
end

local function fn57(a1)
	if a1 == 2 then
		return s39 or s38
	end

	if a1 == 3 then
		return s40 or s38
	end

	return s38
end

local function fn58(selectedStage, a1)
	local stageSelect = M.stageSelect

	if not stageSelect then
		return nil
	end

	stageSelect.clearMedalRevealAnims = stageSelect.clearMedalRevealAnims or {}
	stageSelect.pendingClearMedalReveals = stageSelect.pendingClearMedalReveals or {}
	stageSelect.clearMedalRevealAnims[selectedStage] = stageSelect.clearMedalRevealAnims[selectedStage] or {}

	if stageSelect.pendingClearMedalReveals[selectedStage] and stageSelect.pendingClearMedalReveals[selectedStage][a1] then
		stageSelect.pendingClearMedalReveals[selectedStage][a1] = nil
		stageSelect.clearMedalRevealAnims[selectedStage][a1] = {
			dur = 1.22,
			t0 = (love.timer and love.timer.getTime and love.timer.getTime() or 0) + 0.28
		}
	end

	local clearMedalRevealAnims = stageSelect.clearMedalRevealAnims[selectedStage] and stageSelect.clearMedalRevealAnims[selectedStage][a1]

	if not clearMedalRevealAnims then
		return nil
	end

	local now = love.timer and love.timer.getTime and love.timer.getTime() or 0
	local v1 = now - (clearMedalRevealAnims.t0 or now)
	local dur = clearMedalRevealAnims.dur or 0.82

	if v1 < 0 then
		clearMedalRevealAnims.t = 0
		clearMedalRevealAnims.p = 0

		return clearMedalRevealAnims
	end

	if dur <= v1 then
		stageSelect.clearMedalRevealAnims[selectedStage][a1] = nil

		return nil
	end

	clearMedalRevealAnims.t = v1
	clearMedalRevealAnims.p = math.max(0, math.min(1, v1 / math.max(0.001, dur)))

	return clearMedalRevealAnims
end

local function fn59(selectedStage, a1)
	local stageSelect = M.stageSelect

	return stageSelect and stageSelect.pendingClearMedalReveals and stageSelect.pendingClearMedalReveals[selectedStage] and stageSelect.pendingClearMedalReveals[selectedStage][a1] == true
end

local function fn60(selectedStage, diffPressedIdx)
	local stageSelect = M.stageSelect

	return stageSelect and stageSelect.pendingDifficultyUnlockAnims and stageSelect.pendingDifficultyUnlockAnims[selectedStage] and stageSelect.pendingDifficultyUnlockAnims[selectedStage][diffPressedIdx] == true
end

local function fn61(selectedStage, diffPressedIdx)
	local stageSelect = M.stageSelect

	if not stageSelect then
		return nil
	end

	stageSelect.difficultyUnlockAnims = stageSelect.difficultyUnlockAnims or {}
	stageSelect.pendingDifficultyUnlockAnims = stageSelect.pendingDifficultyUnlockAnims or {}
	stageSelect.difficultyUnlockAnims[selectedStage] = stageSelect.difficultyUnlockAnims[selectedStage] or {}

	if stageSelect.pendingDifficultyUnlockAnims[selectedStage] and stageSelect.pendingDifficultyUnlockAnims[selectedStage][diffPressedIdx] then
		stageSelect.pendingDifficultyUnlockAnims[selectedStage][diffPressedIdx] = nil
		stageSelect.difficultyUnlockAnims[selectedStage][diffPressedIdx] = {
			dur = 0.92,
			t0 = (love.timer and love.timer.getTime and love.timer.getTime() or 0) + 0.1
		}
	end

	local difficultyUnlockAnims = stageSelect.difficultyUnlockAnims[selectedStage] and stageSelect.difficultyUnlockAnims[selectedStage][diffPressedIdx]

	if not difficultyUnlockAnims then
		return nil
	end

	local now = love.timer and love.timer.getTime and love.timer.getTime() or 0
	local v1 = now - (difficultyUnlockAnims.t0 or now)
	local dur = difficultyUnlockAnims.dur or 0.68

	if v1 < 0 then
		difficultyUnlockAnims.t = 0
		difficultyUnlockAnims.p = 0

		return difficultyUnlockAnims
	end

	if dur <= v1 then
		stageSelect.difficultyUnlockAnims[selectedStage][diffPressedIdx] = nil

		return nil
	end

	difficultyUnlockAnims.t = v1
	difficultyUnlockAnims.p = math.max(0, math.min(1, v1 / math.max(0.001, dur)))

	return difficultyUnlockAnims
end

local s70

local function fn62()
	if not s70 then
		local v1 = {
			{
				-2,
				6,
				0,
				0,
				1,
				1,
				1,
				0
			},
			{
				2,
				6,
				0,
				0,
				1,
				1,
				1,
				0
			},
			{
				-4.1,
				14,
				0,
				0,
				1,
				1,
				1,
				0.7
			},
			{
				4.1,
				14,
				0,
				0,
				1,
				1,
				1,
				0.7
			},
			{
				-7.1,
				25,
				0,
				0,
				1,
				1,
				1,
				0.2
			},
			{
				7.1,
				25,
				0,
				0,
				1,
				1,
				1,
				0.2
			},
			{
				-10,
				36,
				0,
				0,
				1,
				1,
				1,
				0
			},
			{
				10,
				36,
				0,
				0,
				1,
				1,
				1,
				0
			}
		}

		s70 = love.graphics.newMesh(v1, "strip", "static")
	end

	return s70
end

local function fn63(a1, a2, a3, a4, a5, a6)
	if not difficultyLockAnimImg or not difficultyLockAnimQuads or not a6 then
		return
	end

	local v1 = a6.p or 0
	local v2 = math.max(1, math.min(4, math.floor(v1 * 4) + 1))
	local difficultyLockAnimQuad = difficultyLockAnimQuads[v2]

	if not difficultyLockAnimQuad then
		return
	end

	local v3 = 1 - (1 - v1) * (1 - v1)
	local v4 = a2 - math.floor(12 * v3 + 0.5)
	local v5 = v1 > 0.64 and math.max(0, 1 - (v1 - 0.64) / 0.36) or 1
	local v6 = v1 < 0.15 and 1 or math.max(0, 1 - (v1 - 0.15) / 0.5)
	local v7 = (a5 or 1) * v5
	local v8 = math.min(1, v1 / 0.95)
	local v9 = (a5 or 1) * math.max(0, 1 - v8 * v8) * 1.25

	if v9 > 0.01 then
		local v10 = (math.abs(a3) + math.abs(a4)) * 0.5
		local v11 = fn62()

		if v11 then
			local prevBlend, prevAlphaMode = love.graphics.getBlendMode()

			love.graphics.setBlendMode("add", "alphamultiply")
			love.graphics.setColor(1, 1, 1, v9 * 0.75)

			local v12 = 7
			local v13 = v8 * 1.2

			for i = 1, v12 do
				local v14 = v13 + (i - 1) * (2 * math.pi / v12)

				love.graphics.draw(v11, a1, v4, v14, v10, v10)
			end

			love.graphics.setBlendMode(prevBlend, prevAlphaMode)
		end
	end

	love.graphics.setColor(1, 1, 1, v7)

	local sinA = math.sin(math.min(1, v1 / 0.26) * math.pi)
	local sinA2 = math.sin(v1 * math.pi * 10) * math.max(0, 1 - v1 * 1.8)
	local v15 = 2.2 * (1 + 0.18 * sinA + 0.035 * sinA2)
	local v16 = math.floor(2 * sinA + 0.5)

	love.graphics.draw(difficultyLockAnimImg, difficultyLockAnimQuad, a1, v4 + v16, 0, a3 * v15, a4 * v15, 8, 8)

	if s45 and v6 > 0.01 then
		s45:send("mixFactor", 1)
		love.graphics.setShader(s45)
		love.graphics.setBlendMode("add", "alphamultiply")
		love.graphics.setColor(1, 1, 1, (a5 or 1) * v6)
		love.graphics.draw(difficultyLockAnimImg, difficultyLockAnimQuad, a1, v4 + v16, 0, a3 * v15, a4 * v15, 8, 8)
		love.graphics.setBlendMode("alpha")
		love.graphics.setShader()
	end
end

local function fn64(a1, a2, a3, a4, a5)
	local v1 = fn57(a1)

	if not v1 then
		return
	end

	local imgW, imgH = v1:getDimensions()

	a5 = a5 or {}

	local v2 = 1.8 * (a5.scaleMul or 1)
	local v3 = (a4 or 1) * (a5.alphaMul or 1)

	if a5.whiteMix and a5.whiteMix > 0 and s45 then
		s45:send("mixFactor", math.max(0, math.min(1, a5.whiteMix)))
		love.graphics.setShader(s45)
	end

	love.graphics.setColor(1, 1, 1, v3)
	love.graphics.draw(v1, a2, a3, 0, v2, v2, imgW * 0.5, imgH * 0.5)

	if a5.whiteMix and a5.whiteMix > 0 and s45 then
		love.graphics.setShader()
	end

	if a5.flashAlpha and a5.flashAlpha > 0 and s45 then
		local prevBlend, prevAlphaMode = love.graphics.getBlendMode()

		love.graphics.setBlendMode("add", "alphamultiply")
		s45:send("mixFactor", 1)
		love.graphics.setShader(s45)
		love.graphics.setColor(1, 1, 1, a5.flashAlpha * (a4 or 1))
		love.graphics.draw(v1, a2, a3, 0, v2, v2, imgW * 0.5, imgH * 0.5)
		love.graphics.setShader()
		love.graphics.setBlendMode(prevBlend, prevAlphaMode)
	end
end

local function fn65(diffPressedIdx, a1, a2, a3, a4, a5, a6, a7, a8, a9)
	if not fn57(diffPressedIdx) then
		return
	end

	a9 = a9 or {}

	love.graphics.push()
	love.graphics.translate(a1, a2)
	love.graphics.rotate(a3 or 0)
	love.graphics.scale(a4 or 1, a5 or a4 or 1)
	fn64(diffPressedIdx, a6 + (a9.offsetX or 0), a7 + (a9.offsetY or 0), a8, a9)
	love.graphics.pop()
end

function M.toggleDebugUnlockPanel()
	if M.stageSelect and M.stageSelect.active then
		M.stageSelect.showDebugUnlockPanel = not M.stageSelect.showDebugUnlockPanel
	end
end

function M.applyDevUpgradePreset(a1, a2)
	local stageSelect = M.stageSelect

	if not stageSelect then
		return nil
	end

	a1 = math.max(1, math.min(6, math.floor(tonumber(a1) or 1)))

	local v1 = a2 == "full"

	stageSelect.clearedDifficulties = {}
	stageSelect.unlockedStages = stageSelect.unlockedStages or {}
	stageSelect.unlockedDifficulties = stageSelect.unlockedDifficulties or {}

	for i = 1, 6 do
		stageSelect.unlockedStages[i] = i <= a1

		if i < a1 then
			stageSelect.clearedDifficulties[i] = {
				[1] = true,
				[2] = true,
				[3] = v1 or nil
			}
			stageSelect.unlockedDifficulties[i] = {
				true,
				true,
				true
			}
		elseif i == a1 then
			stageSelect.unlockedDifficulties[i] = {
				true,
				true,
				false
			}
		else
			stageSelect.unlockedDifficulties[i] = {
				true,
				false,
				false
			}
		end
	end

	local upgradeDevPreset = require("src.ui.upgrade").devPreset(a1, a2)

	if not v1 then
		M.setOriginiteAmount(upgradeDevPreset.left)
	end

	stageSelect.debugPresetNote = string.format("S%d %s: %d nodes, %d / %s", a1, v1 and "full" or "tight", upgradeDevPreset.bought, upgradeDevPreset.spent, v1 and "-" or tostring(upgradeDevPreset.budget))

	local gSaveCurrentProgressNow = rawget(_G, "saveCurrentProgressNow")

	if gSaveCurrentProgressNow then
		pcall(gSaveCurrentProgressNow, {
			captureRun = false
		})
	end

	return upgradeDevPreset
end

local function fn66(ui2)
	local stageSelect = M.stageSelect

	if not stageSelect or not stageSelect.active then
		return
	end

	if not ui2 or not ui2.virtual then
		return
	end

	love.graphics.setStencilTest()
	love.graphics.setShader()

	local v1 = ui2.virtual.W
	local v2 = ui2.virtual.H
	local selectedStage2 = stageSelect.selectedStage
	local v3 = fn11(1 - (M._menuFadeAlpha or 0), 0, 1)

	if v3 > 0 then
		love.graphics.setColor(0, 0, 0, 0.65 * v3)
		love.graphics.rectangle("fill", 0, 0, v1, v2)
	end

	local v4 = math.floor((stageSelect.y or 0) + 0.5)

	if s25 and stageSelect.back then
		local v5 = fn11(stageSelect.back.alpha or 0, 0, 1)

		if v5 > 0.001 then
			local drawScale = stageSelect.back._drawScale or stageSelect.back.scale or 0.9
			local imgW, imgH = s25:getDimensions()
			local v6 = 60
			local v7 = 60
			local weight = imgW * drawScale
			local v8 = imgH * drawScale

			stageSelect.back.rect = {
				x = v6 - weight / 2,
				y = v7 - v8 / 2,
				w = weight,
				h = v8
			}

			love.graphics.setColor(1, 1, 1, v5)
			love.graphics.draw(s25, v6, v7, 0, drawScale, drawScale, imgW / 2, imgH / 2)
		end
	end

	require("src.ui.ranking").drawMenuCrown(stageSelect.selectedStage, not M.isEndlessWindow())

	if s19 then
		love.graphics.setColor(1, 1, 1, 1)
		love.graphics.draw(s19, 0, v4)
	end

	if s26 and s27 and s19 then
		local stageCards = ui2 and ui2.stageSelectOverlay and ui2.stageSelectOverlay.stageCards or nil

		if stageCards == nil or stageCards.enabled ~= false then
			local width = s19:getWidth()
			local height = s19:getHeight()
			local v9 = ui2 and ui2.virtual and ui2.virtual.H or 720
			local v10 = fn11(((stageSelect.y or 0) + v9) / math.max(1, v9), 0, 1)

			if v10 > 0.001 then
				local scale = ui2 and ui2.scale or 1
				local gapPx = math.floor((stageCards and stageCards.gapPx or 18) * scale + 0.5)
				local offsetX = math.floor((stageCards and stageCards.offsetX or 0) * scale + 0.5)
				local offsetY = math.floor((stageCards and stageCards.offsetY or 0) * scale + 0.5)
				local width2 = s26:getWidth()
				local height2 = s26:getHeight()
				local v11 = 3
				local v12 = math.floor(math.min(64 * scale, width * 0.12) + 0.5)
				local v13 = math.floor(math.min(220 * scale, height * 0.4) + 0.5)
				local v14 = math.floor(math.min(70 * scale, height * 0.14) + 0.5)
				local v15 = v12
				local v16 = v4 + v13
				local v17 = math.max(1, width - v12 * 2)
				local v18 = math.max(1, height - v13 - v14)
				local scale2 = 1
				local v19 = v11 * width2 * scale2 + (v11 - 1) * gapPx
				local v20 = math.floor(v15 + (v17 - v19) * 0.5 + offsetX + 0.5)
				local v21 = math.floor(v16 + (v18 - height2 * scale2) * 0.5 + offsetY + 0.5)
				local v22 = v10
				local v23 = fn36(ui2, stageSelect, {
					cardW = width2,
					cardH = height2,
					cols = v11,
					gap = gapPx,
					scale = scale2
				})

				love.graphics.stencil(function()
					love.graphics.rectangle("fill", 0, v4, width, height)
				end, "replace", 1)
				love.graphics.setStencilTest("greater", 0)

				for i, item in ipairs(v23) do
					local page = item.page or fn29(stageSelect)
					local scale3 = item.scale or 1
					local v24 = v22 * (item.alpha or 1)

					love.graphics.setColor(1, 1, 1, v24)

					for j = 0, v11 - 1 do
						local v25 = j + 1
						local selectedStage3 = (page - 1) * 3 + v25
						local v26 = v20 + j * (width2 * scale2 + gapPx) + (item.x or 0)
						local v27 = j == 0 and s26 or s27
						local hoverProg = stageSelect and stageSelect.hoverProg and stageSelect.hoverProg[v25] or 0
						local pressedProg = stageSelect and stageSelect.pressedProg and stageSelect.pressedProg[v25] or 0
						local v28 = (1 + 0.08 * hoverProg) * (1 - 0.1 * pressedProg)
						local v29 = scale2 * v28
						local v30 = 0

						if stageSelect and stageSelect.shakeFeedbacks and stageSelect.shakeFeedbacks[v25] and stageSelect.shakeFeedbacks[v25] > 0 then
							local v31 = 0.28 - stageSelect.shakeFeedbacks[v25]
							local v32 = 0.28
							local v33 = 2.5
							local v34 = 58
							local v35 = math.min(1, v31 / v32)

							v30 = math.sin(v31 * v34) * v33 * (1 - v35)
						end

						local unlockAnims = (not _G.isDemoContentLocked or not _G.isDemoContentLocked(selectedStage3, 1)) and stageSelect and stageSelect.unlockAnims and stageSelect.unlockAnims[selectedStage3]
						local v36 = 1
						local v37 = 1
						local v38 = 0
						local v39 = 0
						local v40 = 0
						local v41 = 0
						local v42 = 0
						local v43 = 0.45

						if unlockAnims and unlockAnims.active then
							local v44 = unlockAnims.t
							local v45 = 0.35
							local v46 = 0.1
							local v47 = 0.22

							if v44 < v45 then
								local v48 = v44 / v45
								local v49 = v47 * math.sin(v48 * math.pi * 0.5)

								v36 = 1 + v49
								v37 = 1 + v49
							elseif v44 < v43 then
								local v50 = (v44 - v45) / v46
								local v51 = v47 * (1 - v50 * v50)

								v36 = 1 + v51
								v37 = 1 + v51
							else
								local v52 = v44 - v43

								if v52 / 0.38 < 1 then
									local v53 = 0.16 * math.exp(-6.5 * v52) * math.sin(v52 * math.pi * 2.2)

									v36 = 1 + v53
									v37 = 1 - v53
									v41 = height2 * v29 * (1 - v37) * 0.5
									v42 = -12 * math.exp(-6 * v52) * math.sin(v52 * math.pi * 2.2)

									if v42 > 0 then
										v42 = 0
									end
								end

								local v54 = 0.35

								if v52 < v54 then
									local v55 = (1 - v52 / v54)^2
									local v56 = 65

									v38 = math.sin(v52 * v56) * 0.08 * v55
									v39 = math.cos(v52 * v56 * 1.2) * 14 * v55
									v40 = math.abs(math.sin(v52 * v56 * 0.8)) * 8 * v55
								end
							end
						end

						local v57 = v29 * v36 * scale3
						local v58 = v29 * v37 * scale3
						local v59 = v38
						local v60 = v26 + width2 * scale2 * 0.5 + v30 + v39
						local v61 = v21 + (item.y or 0) + height2 * scale2 * 0.5 + v40 + v41 + v42
						local v62 = false
						local v63 = 0

						if unlockAnims and unlockAnims.active then
							local v64 = unlockAnims.t
							local v65 = 0.35
							local v66 = v65 + 0.1
							local v67 = 0.48

							if v64 < v66 then
								v62 = true
								v63 = math.min(1, v64 / 0.25)
							elseif v64 < v66 + v67 then
								v62 = true
								v63 = 1 - (v64 - v66) / v67
							end
						end

						local v68 = fn31(selectedStage3)

						if v68 then
							local width3 = v68:getWidth()
							local height3 = v68:getHeight()
							local v69 = false

							if v62 and s45 then
								s45:send("mixFactor", v63)
								love.graphics.setShader(s45)

								v69 = true
							elseif not s64(selectedStage3) and (not unlockAnims or not unlockAnims.active) and s47 then
								love.graphics.setShader(s47)
								s47:send("time", love.timer.getTime() % 10000)
								s47:send("tintColor", {
									0.38,
									0.22,
									0.55,
									1
								})

								v69 = true
							end

							love.graphics.setColor(1, 1, 1, v24)
							love.graphics.draw(v68, v60, v61, v59, v57, v58, width3 * 0.5, height3 * 0.5)

							if v69 then
								love.graphics.setShader()
							end
						end

						love.graphics.setColor(1, 1, 1, v24)
						love.graphics.draw(v27, v60, v61, v59, v57, v58, width2 * 0.5, height2 * 0.5)

						if M.isEndlessWindow() then
							M._drawEndlessStageBest(selectedStage3, v60, v61, v59, v57, v58, width2, height2, v24)
						elseif M.isStageCleared and M.isStageCleared(selectedStage3) then
							local v70 = -width2 * 0.5 + 21
							local v71 = -height2 * 0.5 + 24
							local v72 = 25

							for k = 1, 3 do
								if fn56(selectedStage3, k) then
									local v73 = v24 >= 0.98 and stageSelect.phase ~= "leave" and stageSelect.diffActive ~= true
									local v74 = fn59(selectedStage3, k)
									local v75

									if not v74 or v73 then
										v75 = fn58(selectedStage3, k)
									end

									if v74 and not v73 then
										-- block empty
									else
										local v76

										if v75 then
											local v77 = v75.p or 0
											local v78 = 1 - (1 - math.min(1, v77 / 0.62))^3
											local v79 = math.max(0, math.min(1, (v77 - 0.55) / 0.22))
											local v80 = math.max(0, math.min(1, (v77 - 0.66) / 0.34))
											local v81 = -7 * math.exp(-6 * v80) * math.sin(v80 * math.pi * 3.2)
											local v82 = 0.13 * math.exp(-5 * v79) * math.sin(v79 * math.pi)
											local v83 = math.max(0, 1 - math.abs(v77 - 0.58) / 0.18)
											local v84 = math.max(0, 1 - v77 / 0.38)

											v76 = {
												offsetY = -12 * (1 - v78) + v81,
												scaleMul = 1 + 0.26 * math.sin(math.min(1, v77 / 0.62) * math.pi) - v82,
												alphaMul = math.min(1, v77 * 5),
												whiteMix = math.max(v83 * 0.96, v84 * 0.5),
												flashAlpha = v83 * 0.78
											}
										end

										fn65(k, v60, v61, v59, v57, v58, v70 + (k - 1) * v72, v71, v24, v76)
									end
								end
							end
						end

						if s2 then
							local prevFont = love.graphics.getFont()

							love.graphics.setFont(s2)

							local v85 = fn32(ui2, selectedStage3)

							if not v85 or v85.enabled ~= false then
								local v86 = fn33(ui2, selectedStage3)
								local scale4 = tonumber(v85 and v85.scale or 1.15) or 1.15
								local v87 = scale4 * v28 * v36
								local v88 = scale4 * v28 * v37
								local scale5 = ui2 and ui2.scale or 1
								local v89 = (tonumber(v85 and v85.offsetX or 0) or 0) * scale5
								local v90 = (tonumber(v85 and v85.offsetY or 0) or 0) * scale5
								local yPx = tonumber(v85 and v85.yPx or 194) or 194
								local width4 = s2:getWidth(v86)
								local v91 = yPx * scale2 + v90 - height2 * scale2 * 0.5
								local v92 = v89 * v28 * v36
								local v93 = v91 * v28 * v37
								local v94 = v92 * math.cos(v59) - v93 * math.sin(v59)
								local v95 = v92 * math.sin(v59) + v93 * math.cos(v59)
								local v96 = v60 + v94
								local v97 = v61 + v95

								love.graphics.setColor(1, 1, 1, v24)

								local TextFit = require("src.ui.widgets").text_fit
								local v98 = (s26 and s26:getWidth() or 91) - 12
								local v99 = math.max(16, v98 * scale2 - 10)
								local v100 = TextFit.fit(v86, v99, s2, {
									maxH = 20,
									maxLines = 2,
									scale = scale4,
									steps = {
										1
									}
								})
								local height4 = s2:getHeight() * scale4 * 0.5

								love.graphics.push()
								love.graphics.translate(math.floor(v96 + 0.5), math.floor(v97 + 0.5))
								love.graphics.rotate(v59)
								love.graphics.scale(v28 * v36, v28 * v37)
								TextFit.draw(v100, -math.floor(v99 * 0.5 + 0.5), math.floor(height4 - 11 + 0.5), v99, 22, {
									align = "center",
									lineGap = 2,
									key = "stage_title:" .. v86
								})
								love.graphics.pop()
							end

							love.graphics.setFont(prevFont)
							love.graphics.setColor(1, 1, 1, v24)
						end
					end
				end

				love.graphics.setStencilTest()
				love.graphics.setColor(1, 1, 1, 1)

				if stageSelect and stageSelect.hoveredIndex and stageSelect.stageRects and stageSelect.stageRects[stageSelect.hoveredIndex] then
					local stageKey = stageSelect.stageRects[stageSelect.hoveredIndex].stageKey or fn30(stageSelect, stageSelect.hoveredIndex)

					if not s64(stageKey) and stageSelect.stageRects and stageSelect.stageRects[stageSelect.hoveredIndex] then
						local v101 = (stageSelect.hoverProg and stageSelect.hoverProg[stageSelect.hoveredIndex] or 1) * v10

						fn50(ui2, stageSelect.stageRects[stageSelect.hoveredIndex], v101, stageKey)
					end
				end
			end
		end
	end

	if s24 and s23 and not stageSelect.diffActive then
		local v102 = fn28(ui2, stageSelect, v4)
		local v103 = fn34(ui2, stageSelect, v102)

		if v103 and (stageSelect.pageSlideT or 0) <= 0 then
			stageSelect.pageArrow = stageSelect.pageArrow or {
				scale = 1
			}
			stageSelect.pageArrow.rect = v103

			local v104 = ui2 and ui2.virtual and ui2.virtual.H or 720
			local v105 = fn11(((stageSelect.y or 0) + v104) / math.max(1, v104), 0, 1)
			local scale6 = stageSelect.pageArrow.scale or 1
			local imgW2, imgH2 = s24:getDimensions()

			love.graphics.setColor(1, 1, 1, v105)
			love.graphics.draw(s24, v103.cx, v103.cy, 0, v103.scale * scale6 * v103.dir, v103.scale * scale6, imgW2 * 0.5, imgH2 * 0.5)
			love.graphics.setColor(1, 1, 1, 1)
		end
	end

	local v106 = fn28(ui2, stageSelect, v4)

	if v106 and not stageSelect.diffActive then
		local v107 = ui2 and ui2.virtual and ui2.virtual.H or 720
		local v108 = fn11(((stageSelect.y or 0) + v107) / math.max(1, v107), 0, 1) * (stageSelect.titleAlpha or 1)

		if v108 > 0.001 then
			local scale7 = ui2 and ui2.scale or 1
			local v109 = (v106.cols or 3) * v106.cardW * v106.scale + ((v106.cols or 3) - 1) * v106.gap
			local v110 = v106.x0 + v109 * 0.5
			local v111 = math.max(1, fn12())
			local v112 = v106.y0 + v106.cardH * v106.scale + math.floor(12 * scale7 + 0.5)
			local v113 = fn37(stageSelect)
			local v114 = v111 * 18
			local v115 = v111
			local v116 = math.floor(v110 - v114 * 0.5 + 0.5)
			local v117 = math.floor(v112 - v115 * 0.5 + 0.5)

			love.graphics.setColor(0.34, 0.34, 0.34, v108 * 0.9)
			love.graphics.rectangle("fill", v116, v117, v114, v115)

			local v118 = v111 * 6
			local v119 = v115
			local v120 = fn11((v113 - 1) / 1, 0, 1)
			local v121 = v114 - v118
			local v122 = math.floor(v116 + v121 * v120 + 0.5)
			local v123 = math.floor(v112 - v119 * 0.5 + 0.5)

			love.graphics.setColor(0.78, 0.78, 0.78, v108)
			love.graphics.rectangle("fill", v122, v123, v118, v119)
			love.graphics.setColor(1, 1, 1, 1)
		end
	end

	local title = ui2 and ui2.stageSelectOverlay and ui2.stageSelectOverlay.title or nil

	if s23 and title and title.enabled ~= false then
		local v124 = ui2 and ui2.virtual and ui2.virtual.H or 720
		local v125 = fn11(((stageSelect.y or 0) + v124) / math.max(1, v124), 0, 1) * (stageSelect.titleAlpha or 1)
		local scale8 = tonumber(title.spriteScale or title.scale or 1) or 1
		local getHeight = s19 and s19.getHeight and s19:getHeight() or v2
		local yFrac = math.floor((title.yFrac or 0.18) * getHeight + 0.5)
		local v126 = math.floor(v1 * 0.5 + (title.offsetX or 0) + 0.5)
		local v127 = math.floor(v4 + yFrac + (title.offsetY or 0) + 0.5)
		local imgW3, imgH3 = s23:getDimensions()

		love.graphics.setColor(1, 1, 1, v125)
		love.graphics.draw(s23, v126, v127, 0, scale8, scale8, imgW3 * 0.5, 0)
		love.graphics.setColor(1, 1, 1, 1)
	end

	if s20 then
		local v128 = 0

		if ui2 and ui2.pauseOverlay and ui2.pauseOverlay.ropeYOffsetPx ~= nil then
			v128 = ui2.pauseOverlay.ropeYOffsetPx
		elseif ui and ui.pauseOverlay and ui.pauseOverlay.ropeYOffsetPx ~= nil then
			v128 = ui.pauseOverlay.ropeYOffsetPx
		end

		love.graphics.setColor(1, 1, 1, 1)
		love.graphics.draw(s20, 0, v4 + math.floor(v128 + 0.5))
	end

	love.graphics.setColor(1, 1, 1, 1)

	if v2 > stageSelect.diffY then
		local v129 = fn11((v2 - stageSelect.diffY) / v2, 0, 1)
		local language = ui2 and ui2.menuSettings and ui2.menuSettings.language or "ko"
		local v130 = s21
		local v131 = false
		local v132 = math.floor(tonumber(selectedStage2 or 0) or 0)

		if s22[v132] then
			v130 = s22[v132]
			v131 = true
		end

		if v130 then
			local imgW4, imgH4 = v130:getDimensions()
			local v133 = 1
			local v134 = ui2.virtual and ui2.virtual.H and ui2.virtual.W or s19 and s19:getWidth() + 100 or 1280

			if ui2 and ui2.virtual and ui2.virtual.W then
				v134 = ui2.virtual.W
			end

			local v135 = math.floor((v134 - imgW4 * v133) / 2)
			local difficultyTitle = ui2 and ui2.stageSelectOverlay and ui2.stageSelectOverlay.difficultyTitle or {}
			local targetY = tonumber(difficultyTitle.targetY) or 25
			local state = v131 and (stageSelect.diffActive or s62.state == "anim" or s62.state == "idle")
			local v136 = targetY
			local v137 = v129

			if state then
				v136 = math.floor((s62.y or targetY) + 0.5)
				v137 = fn24(s62) * v129
			end

			if state or not v131 then
				love.graphics.setColor(1, 1, 1, v137)
				love.graphics.draw(v130, v135, v136, 0, v133, v133)
			end

			if not v131 then
				local v138 = (ui2 and ui2.stageSelectOverlay or {}).stageNames or {}
				local v139 = selectedStage2 or 1
				local text = Language.getText("menu_stage_name_" .. tostring(v139), language)

				if text == "menu_stage_name_" .. tostring(v139) then
					text = v138[v139] or "STAGE " .. tostring(v139)
				end

				local v140 = s2 or love.graphics.getFont()
				local prevFont2 = love.graphics.getFont()

				love.graphics.setFont(v140)

				local v141 = 1.15
				local width5 = v140:getWidth(text) * v141
				local height5 = v140:getHeight()
				local v142 = v135 + (imgW4 * v133 - width5) / 2
				local v143 = v136 + (imgH4 * v133 - height5 * v141) / 2

				love.graphics.print(text, math.floor(v142), math.floor(v143), 0, v141, v141)
				love.graphics.setFont(prevFont2)
			end
		end

		local v144 = 0
		local v145 = fn39(ui2, v144)

		if v145 then
			local cardW = v145.cardW
			local cardH = v145.cardH
			local scale9 = v145.scale
			local gap = v145.gap
			local rect

			for diffPressedIdx = 1, 3 do
				local v146 = v145.x0 + (diffPressedIdx - 1) * (cardW * scale9 + gap)
				local y0 = v145.y0
				local v147 = M._diffCard(diffPressedIdx)

				if v147 then
					local diffAppearProg = stageSelect.diffAppearProg and stageSelect.diffAppearProg[diffPressedIdx] or 0
					local diffHoverProg = stageSelect.diffHoverProg and stageSelect.diffHoverProg[diffPressedIdx] or 0
					local diffPressedProg = stageSelect.diffPressedProg and stageSelect.diffPressedProg[diffPressedIdx] or 0
					local v148 = 0

					if diffAppearProg > 0 then
						v148 = 1 - math.exp(-6.5 * diffAppearProg) * math.cos(2.5 * math.pi * diffAppearProg)
					end

					local v149 = math.exp(-4 * diffAppearProg) * 0.4
					local v150 = 15
					local v151 = 1 + v149 * math.sin(diffAppearProg * v150)
					local v152 = (1 + 0.08 * diffHoverProg) * (1 - 0.1 * diffPressedProg)
					local v153 = scale9 * v148 * v152 * (2 - v151)
					local v154 = scale9 * v148 * v152 * v151
					local v155 = 0

					if stageSelect and stageSelect.diffShakeFeedbacks and stageSelect.diffShakeFeedbacks[diffPressedIdx] and stageSelect.diffShakeFeedbacks[diffPressedIdx] > 0 then
						local v156 = 0.28 - stageSelect.diffShakeFeedbacks[diffPressedIdx]
						local v157 = 0.28
						local v158 = 2.5
						local v159 = 58
						local v160 = math.min(1, v156 / v157)

						v155 = math.sin(v156 * v159) * v158 * (1 - v160)
					end

					local v161 = v146 + cardW * scale9 * 0.5 + v155
					local v162 = y0 + cardH * scale9 * 0.5
					local v163 = fn11(diffAppearProg * 8, 0, 1)

					if not stageSelect.diffActive then
						v163 = fn11(diffAppearProg * 100, 0, 1)
					end

					local selectedStage4 = stageSelect.selectedStage or 1
					local v164 = M.isEndlessWindow()
					local v165 = not v164 and _G.isDemoContentLocked and _G.isDemoContentLocked(selectedStage4, diffPressedIdx)
					local v166 = not v164 and (v165 or not fn52(selectedStage4, diffPressedIdx))
					local v167 = not v166 and not v164 and fn60(selectedStage4, diffPressedIdx)
					local v168 = stageSelect.diffActive == true and (stageSelect.diffAppearProg and stageSelect.diffAppearProg[1] or 0) >= 1 and (stageSelect.diffAppearProg and stageSelect.diffAppearProg[2] or 0) >= 1 and (stageSelect.diffAppearProg and stageSelect.diffAppearProg[3] or 0) >= 1
					local v169 = not v166 and not v164 and v168 and fn61(selectedStage4, diffPressedIdx) or nil
					local v170 = v169 and (v169.p or 0) or 0
					local v171 = v166 or v167 or v169 ~= nil

					if v166 and stageSelect.diffHoverIdx == diffPressedIdx and v129 * v163 > 0.05 then
						rect = {
							x = v161 - cardW * math.abs(v153) * 0.5,
							y = v162 - cardH * math.abs(v154) * 0.5,
							w = cardW * math.abs(v153),
							h = cardH * math.abs(v154),
							alpha = v129 * v163,
							fullVersion = v165 == true
						}
					end

					if not v171 then
						love.graphics.setColor(1, 1, 1, v129 * v163)
					else
						local v172 = 0.4 + 0.6 * (v169 and math.max(0, math.min(1, v170)) or 0)

						love.graphics.setColor(v172, v172, v172, v129 * v163)
					end

					love.graphics.draw(v147, v161, v162, 0, v153, v154, v147:getWidth() * 0.5, cardH * 0.5)

					if v164 then
						M._drawEndlessCardRecord(selectedStage4, v146 + cardW * scale9 * 0.5, v162, scale9, scale9, v147:getWidth(), cardH, v129 * v163, stageSelect.diffHoverIdx == diffPressedIdx)
					elseif not v166 and M.isDifficultyCleared and M.isDifficultyCleared(stageSelect.selectedStage or 1, diffPressedIdx) then
						fn65(diffPressedIdx, v161, v162, 0, v153, v154, cardW * 0.5 - 15, -cardH * 0.5 + 24, v129 * v163)
						M._drawCampaignRecord(selectedStage4, diffPressedIdx, v146 + cardW * scale9 * 0.5, v162, scale9, cardH, v129 * v163)
					end

					if (v166 or v167 and not v169) and difficultyLockImg then
						local imgW5, imgH5 = difficultyLockImg:getDimensions()

						love.graphics.setColor(1, 1, 1, v129 * v163)
						love.graphics.draw(difficultyLockImg, v161, v162 + 3 * v154, 0, v153 * 2.2, v154 * 2.2, imgW5 * 0.5, imgH5 * 0.5)
					elseif v169 then
						fn63(v161, v162 + 3 * v154, v153, v154, v129 * v163, v169)
					end
				end
			end

			if rect then
				local language2 = ui2 and ui2.menuSettings and ui2.menuSettings.language or "ko"
				local fullVersion = rect.fullVersion and fn49(language2) or Language.getText("menu_difficulty_locked_hint", language2)

				M._drawLockedCardHint(ui2, rect, fullVersion, rect.alpha)
			end
		end

		local runSave = M.getRunSave(stageSelect.selectedStage)
		local saveSlotAppearProg = tonumber(stageSelect.saveSlotAppearProg or 0) or 0
		local diffActive = runSave and (stageSelect.diffActive or saveSlotAppearProg > 0.001) and fn40(ui2) or nil

		if diffActive and s41 then
			stageSelect.saveSlotRect = stageSelect.diffActive and saveSlotAppearProg >= 0.35 and diffActive or nil

			local v173 = 0

			if saveSlotAppearProg > 0 then
				v173 = 1 - math.exp(-6.5 * saveSlotAppearProg) * math.cos(2.5 * math.pi * saveSlotAppearProg)
			end

			local v174 = fn11(saveSlotAppearProg * 8, 0, 1)

			if not stageSelect.diffActive then
				v174 = fn11(saveSlotAppearProg * 100, 0, 1)
			end

			local v175 = v129 * v174
			local saveSlotHoverProg = stageSelect.saveSlotHoverProg or 0
			local saveSlotPressedProg = stageSelect.saveSlotPressedProg or 0
			local v176 = v173 * (1 + saveSlotHoverProg * 0.08) * (1 - saveSlotPressedProg * 0.1)
			local scale10 = diffActive.scale
			local v177 = scale10 * v176
			local imgW6, imgH6 = s41:getDimensions()
			local v178 = diffActive.x + diffActive.w * 0.5
			local v179 = diffActive.y + diffActive.h * 0.5
			local v180 = v178 - imgW6 * scale10 * 0.5
			local v181 = v179 - imgH6 * scale10 * 0.5
			local language3 = ui2 and ui2.menuSettings and ui2.menuSettings.language or "ko"
			local selectedStage5 = math.max(1, math.floor(tonumber(runSave.stage or stageSelect.selectedStage or 1) or 1))
			local difficulty = math.max(1, math.min(3, math.floor(tonumber(runSave.difficulty or 1) or 1)))
			local v182 = "menu_stage_name_" .. tostring(selectedStage5)
			local text2 = Language.getText(v182, language3)

			if text2 == v182 then
				text2 = "STAGE " .. tostring(selectedStage5)
			end

			local v183 = {
				"difficulty_easy",
				"difficulty_normal",
				"difficulty_hard"
			}
			local text3 = Language.getText(v183[difficulty], language3)

			if M.isEndlessWindow() then
				text3 = Language.getText("difficulty_endless", language3)
			end

			local text4 = Language.getText("run_save_title", language3)
			local text5 = Language.getText("run_save_wave", language3):gsub("{wave}", tostring(math.max(1, math.floor(tonumber(runSave.wave or 1) or 1))))
			local v184 = text2 .. " - "
			local v185 = v184 .. text3
			local prevFont3 = love.graphics.getFont()
			local v186 = s2 or prevFont3

			love.graphics.setFont(v186)

			local runSaveSlot = ui2.stageSelectOverlay and ui2.stageSelectOverlay.runSaveSlot or {}
			local v187 = fn32(ui2, selectedStage5) or {}
			local scale11 = tonumber(runSaveSlot.infoTextScale or v187.scale or 1.15) or 1.15
			local v188 = scale11
			local v189 = scale11
			local v190 = v180 + imgW6 * (tonumber(runSaveSlot.textLeftFrac or 0.226) or 0.226) * scale10
			local v191 = v180 + imgW6 * (tonumber(runSaveSlot.textRightFrac or 0.963) or 0.963) * scale10
			local v192 = v181 + imgH6 * (tonumber(runSaveSlot.titleCenterYFrac or 0.283) or 0.283) * scale10
			local v193 = v181 + imgH6 * (tonumber(runSaveSlot.subtitleCenterYFrac or 0.696) or 0.696) * scale10
			local v194 = v192 - v186:getHeight() * v188 * 0.5
			local v195 = v193 - v186:getHeight() * v189 * 0.5 + (tonumber(runSaveSlot.infoTextOffsetY or 0) or 0)
			local v196
			local v197 = 0
			local height6 = v186:getHeight() * v188
			local v198 = v190

			if s42 then
				local imgW7, imgH7 = s42:getDimensions()

				v196 = tonumber(runSaveSlot.titleSpriteScale or 1.5) or 1.5
				v197 = imgW7 * v196
				height6 = imgH7 * v196
				v198 = v190 + (tonumber(runSaveSlot.titleSpriteOffsetX or 0) or 0)
				v194 = v192 - height6 * 0.5 + (tonumber(runSaveSlot.titleSpriteOffsetY or 0) or 0)
			end

			local width6 = v186:getWidth(text5) * v188
			local v199 = v190 + (tonumber(runSaveSlot.stageTextOffsetX or 0) or 0)
			local v200 = v191 - width6 + (tonumber(runSaveSlot.waveTextOffsetX or 0) or 0)

			if v199 + v186:getWidth(v185) * v189 > v200 - 6 then
				v184 = ""
				v185 = text3
			end

			local function fn69(a1)
				return v178 + (a1 - v178) * v176
			end

			local function fn70(a1)
				return v179 + (a1 - v179) * v176
			end

			stageSelect._runSaveTextDebug = {
				spriteX = fn69(v180),
				spriteY = fn70(v181),
				spriteW = imgW6 * v177,
				spriteH = imgH6 * v177,
				panelLeft = fn69(v190),
				panelRight = fn69(v191),
				topY = fn70(v194),
				topH = height6 * v176,
				bottomY = fn70(v195),
				bottomH = v186:getHeight() * v189 * v176,
				stageTextX = fn69(v199),
				subtitleRight = fn69(v199 + v186:getWidth(v185) * v189),
				waveLeft = fn69(v200),
				waveY = fn70(v195),
				motionScale = v176,
				titleTextScale = v188 * v176,
				subtitleTextScale = v189 * v176,
				titleSpriteUsed = s42 ~= nil,
				titleSpriteX = fn69(v198),
				titleRight = fn69(v198 + v197)
			}

			local function fn71(text6, a1, a2, a3)
				love.graphics.push()
				love.graphics.translate(math.floor(a1 + 0.5), math.floor(a2 + 0.5))
				love.graphics.scale(a3, a3)
				love.graphics.print(text6, 0, 0)
				love.graphics.pop()
			end

			local v201 = {
				"easy",
				"normal",
				"hard"
			}
			local difficultyTextColors = runSaveSlot.difficultyTextColors or {}
			local v202 = {
				{
					0.5607843137254902,
					0.8117647058823529,
					0.5294117647058824,
					1
				},
				{
					0.9098039215686274,
					0.7843137254901961,
					0.4588235294117647,
					1
				},
				{
					0.9098039215686274,
					0.47058823529411764,
					0.47058823529411764,
					1
				}
			}
			local v203 = difficultyTextColors[v201[difficulty]] or v202[difficulty]

			if M.isEndlessWindow() then
				v203 = require("src.game.endless").COLOR
			end

			local function fn72(a1, a2, a3)
				love.graphics.push()
				love.graphics.translate(math.floor(a1 + 0.5), math.floor(a2 + 0.5))
				love.graphics.scale(a3, a3)
				love.graphics.setColor(0.84, 0.76, 0.66, v175)
				love.graphics.print(v184, 0, 0)
				love.graphics.setColor(v203[1] or 1, v203[2] or 1, v203[3] or 1, (v203[4] or 1) * v175)
				love.graphics.print(text3, v186:getWidth(v184), 0)
				love.graphics.pop()
			end

			love.graphics.push()
			love.graphics.translate(v178, v179)
			love.graphics.scale(v176, v176)
			love.graphics.translate(-v178, -v179)
			love.graphics.setColor(1, 1, 1, v175)
			love.graphics.draw(s41, math.floor(v180 + 0.5), math.floor(v181 + 0.5), 0, scale10, scale10)
			love.graphics.setColor(0.96, 0.9, 0.78, v175)

			if s42 and v196 then
				love.graphics.setColor(1, 1, 1, v175)
				love.graphics.draw(s42, math.floor(v198 + 0.5), math.floor(v194 + 0.5), 0, v196, v196)
				love.graphics.setColor(0.96, 0.9, 0.78, v175)
			else
				fn71(text4, v190, v194, v188)
			end

			love.graphics.setColor(0.84, 0.76, 0.66, v175)
			fn72(v199, v195, v189)
			love.graphics.setColor(0.84, 0.76, 0.66, v175)
			fn71(text5, v200, v195, v188)
			love.graphics.pop()
			love.graphics.setFont(prevFont3)
			love.graphics.setColor(1, 1, 1, 1)
		end
	end

	if stageSelect.machineActive or require("src.ui.flow").machine_select.isActive() then
		require("src.ui.flow").machine_select.draw(ui2, s1, {
			font = s2,
			lockedHint = M._drawLockedCardHint
		})
	end

	if stageSelect.showDebugUnlockPanel then
		local diffActive2 = stageSelect.diffActive and 660 or 760
		local diffActive3 = stageSelect.diffActive and 150 or 138
		local v204 = (v1 - diffActive2) * 0.5
		local v205 = 20

		love.graphics.setColor(0, 0, 0, 0.75)
		love.graphics.rectangle("fill", v204, v205, diffActive2, diffActive3, 6, 6)
		love.graphics.setLineWidth(1.5)
		love.graphics.setColor(0.4, 0.4, 0.4, 0.8)
		love.graphics.rectangle("line", v204, v205, diffActive2, diffActive3, 6, 6)

		local weight2 = 200
		local v206 = 34
		local v207 = 40
		local v208 = v205 + ((stageSelect.diffActive and 92 or diffActive3) - v206) * 0.5
		local v209 = v204 + (diffActive2 - (weight2 * 2 + v207)) * 0.5
		local v210 = v209 + weight2 + v207
		local mouseX, mouseY = love.mouse.getPosition()
		local v211 = mouseX
		local v212 = mouseY

		if _G.toVirtual then
			v211, v212 = _G.toVirtual(mouseX, mouseY)
		end

		if not stageSelect.diffActive then
			stageSelect.debugMedalButtons = nil

			local v213 = s64(2)

			if v209 <= v211 and v211 <= v209 + weight2 and v208 <= v212 and v212 <= v208 + v206 then
				love.graphics.setColor(0.3, 0.35, 0.4, 0.9)
			else
				love.graphics.setColor(0.15, 0.15, 0.15, 0.8)
			end

			love.graphics.rectangle("fill", v209, v208, weight2, v206, 4, 4)
			love.graphics.setColor(v213 and {
				0.2,
				0.8,
				0.2,
				0.9
			} or {
				0.8,
				0.2,
				0.2,
				0.9
			})
			love.graphics.rectangle("line", v209, v208, weight2, v206, 4, 4)

			local prevFont4 = love.graphics.getFont()

			love.graphics.setFont(FontResolver.developerFont(s2 or prevFont4))
			love.graphics.setColor(1, 1, 1, 1)

			local v214 = "스테이지 2: " .. (v213 and "해금" or "잠김")
			local prevFont5 = love.graphics.getFont():getWidth(v214)
			local prevFont6 = love.graphics.getFont():getHeight()

			love.graphics.print(v214, math.floor(v209 + (weight2 - prevFont5) * 0.5 + 0.5), math.floor(v208 + (v206 - prevFont6) * 0.5 + 0.5))

			local v215 = s64(3)

			if v210 <= v211 and v211 <= v210 + weight2 and v208 <= v212 and v212 <= v208 + v206 then
				love.graphics.setColor(0.3, 0.35, 0.4, 0.9)
			else
				love.graphics.setColor(0.15, 0.15, 0.15, 0.8)
			end

			love.graphics.rectangle("fill", v210, v208, weight2, v206, 4, 4)
			love.graphics.setColor(v215 and {
				0.2,
				0.8,
				0.2,
				0.9
			} or {
				0.8,
				0.2,
				0.2,
				0.9
			})
			love.graphics.rectangle("line", v210, v208, weight2, v206, 4, 4)
			love.graphics.setColor(1, 1, 1, 1)

			local v216 = "스테이지 3: " .. (v215 and "해금" or "잠김")
			local prevFont7 = love.graphics.getFont():getWidth(v216)
			local prevFont8 = love.graphics.getFont():getHeight()

			love.graphics.print(v216, math.floor(v210 + (weight2 - prevFont7) * 0.5 + 0.5), math.floor(v208 + (v206 - prevFont8) * 0.5 + 0.5))

			stageSelect.debugMedalButtons = {}

			local weight3 = 72
			local v217 = 24
			local v218 = 8
			local v219 = 6
			local v220 = 64
			local v221 = {
				"쉬움",
				"일반",
				"어려움"
			}
			local v222 = v205 + 56
			local v223 = math.floor(v204 + (diffActive2 - (v220 + weight3 * 3 + v218 * 2)) * 0.5 + 0.5)

			for selectedStage = 1, 3 do
				local v224 = v222 + (selectedStage - 1) * (v217 + v219)
				local v225 = "스테이지 " .. tostring(selectedStage)

				love.graphics.setColor(1, 1, 1, 1)
				love.graphics.print(v225, v223, math.floor(v224 + 3 + 0.5))

				for i2 = 1, 3 do
					local v226 = v223 + v220 + (i2 - 1) * (weight3 + v218)
					local v227 = M.isDifficultyCleared and M.isDifficultyCleared(selectedStage, i2)
					local v228 = v226 <= v211 and v211 <= v226 + weight3 and v224 <= v212 and v212 <= v224 + v217

					love.graphics.setColor(v228 and {
						0.3,
						0.35,
						0.4,
						0.92
					} or {
						0.15,
						0.15,
						0.15,
						0.84
					})
					love.graphics.rectangle("fill", v226, v224, weight3, v217, 4, 4)
					love.graphics.setColor(v227 and {
						0.75,
						0.62,
						0.28,
						0.95
					} or {
						0.45,
						0.38,
						0.48,
						0.95
					})
					love.graphics.rectangle("line", v226, v224, weight3, v217, 4, 4)
					love.graphics.setColor(1, 1, 1, 1)

					local v229 = v221[i2] .. ":" .. (v227 and "획득" or "미획득")
					local prevFont9 = love.graphics.getFont():getWidth(v229)
					local prevFont10 = love.graphics.getFont():getHeight()

					love.graphics.print(v229, math.floor(v226 + (weight3 - prevFont9) * 0.5 + 0.5), math.floor(v224 + (v217 - prevFont10) * 0.5 + 0.5))

					stageSelect.debugMedalButtons[#stageSelect.debugMedalButtons + 1] = {
						x = v226,
						y = v224,
						w = weight3,
						h = v217,
						stageKey = selectedStage,
						diffKey = i2,
						hovered = v228
					}
				end
			end

			if prevFont4 then
				love.graphics.setFont(prevFont4)
			end
		else
			local selectedStage6 = stageSelect.selectedStage or 1
			local v230 = fn52(selectedStage6, 2)

			if v209 <= v211 and v211 <= v209 + weight2 and v208 <= v212 and v212 <= v208 + v206 then
				love.graphics.setColor(0.3, 0.35, 0.4, 0.9)
			else
				love.graphics.setColor(0.15, 0.15, 0.15, 0.8)
			end

			love.graphics.rectangle("fill", v209, v208, weight2, v206, 4, 4)
			love.graphics.setColor(v230 and {
				0.2,
				0.8,
				0.2,
				0.9
			} or {
				0.8,
				0.2,
				0.2,
				0.9
			})
			love.graphics.rectangle("line", v209, v208, weight2, v206, 4, 4)

			local prevFont11 = love.graphics.getFont()

			love.graphics.setFont(FontResolver.developerFont(s2 or prevFont11))
			love.graphics.setColor(1, 1, 1, 1)

			local v231 = "일반: " .. (v230 and "해금" or "잠김")
			local prevFont12 = love.graphics.getFont():getWidth(v231)
			local prevFont13 = love.graphics.getFont():getHeight()

			love.graphics.print(v231, math.floor(v209 + (weight2 - prevFont12) * 0.5 + 0.5), math.floor(v208 + (v206 - prevFont13) * 0.5 + 0.5))

			local v232 = fn52(selectedStage6, 3)

			if not (v210 <= v211 and v211 <= v210 + weight2 and v208 <= v212 and v212 <= v208 + v206) then
				love.graphics.setColor(0.15, 0.15, 0.15, 0.8)
			else
				love.graphics.setColor(0.3, 0.35, 0.4, 0.9)
			end

			love.graphics.rectangle("fill", v210, v208, weight2, v206, 4, 4)
			love.graphics.setColor(v232 and {
				0.2,
				0.8,
				0.2,
				0.9
			} or {
				0.8,
				0.2,
				0.2,
				0.9
			})
			love.graphics.rectangle("line", v210, v208, weight2, v206, 4, 4)
			love.graphics.setColor(1, 1, 1, 1)

			local v233 = "어려움: " .. (v232 and "해금" or "잠김")
			local prevFont14 = love.graphics.getFont():getWidth(v233)
			local prevFont15 = love.graphics.getFont():getHeight()

			love.graphics.print(v233, math.floor(v210 + (weight2 - prevFont14) * 0.5 + 0.5), math.floor(v208 + (v206 - prevFont15) * 0.5 + 0.5))

			stageSelect.debugMedalButtons = {}

			local weight4 = 180
			local v234 = 28
			local v235 = 18
			local v236 = v205 + 56
			local v237 = weight4 * 3 + v235 * 2
			local v238 = math.floor(v204 + (diffActive2 - v237) * 0.5 + 0.5)
			local v239 = {
				"쉬움 메달",
				"일반 메달",
				"어려움 메달"
			}

			for i3 = 1, 3 do
				local v240 = v238 + (i3 - 1) * (weight4 + v235)
				local v241 = M.isDifficultyCleared and M.isDifficultyCleared(selectedStage6, i3)
				local v242 = v240 <= v211 and v211 <= v240 + weight4 and v236 <= v212 and v212 <= v236 + v234

				love.graphics.setColor(v242 and {
					0.3,
					0.35,
					0.4,
					0.92
				} or {
					0.15,
					0.15,
					0.15,
					0.84
				})
				love.graphics.rectangle("fill", v240, v236, weight4, v234, 4, 4)
				love.graphics.setColor(v241 and {
					0.75,
					0.62,
					0.28,
					0.95
				} or {
					0.45,
					0.38,
					0.48,
					0.95
				})
				love.graphics.rectangle("line", v240, v236, weight4, v234, 4, 4)
				love.graphics.setColor(1, 1, 1, 1)

				local v243 = v239[i3] .. ": " .. (v241 and "획득" or "미획득")
				local prevFont16 = love.graphics.getFont():getWidth(v243)
				local prevFont17 = love.graphics.getFont():getHeight()

				love.graphics.print(v243, math.floor(v240 + (weight4 - prevFont16) * 0.5 + 0.5), math.floor(v236 + (v234 - prevFont17) * 0.5 + 0.5))

				stageSelect.debugMedalButtons[i3] = {
					x = v240,
					y = v236,
					w = weight4,
					h = v234,
					diffKey = i3,
					hovered = v242
				}
			end

			stageSelect.debugPresetButtons = {}

			local weight5 = 200
			local v244 = 26
			local v245 = 40
			local v246 = v205 + 94
			local v247 = math.floor(v204 + (diffActive2 - (weight5 * 2 + v245)) * 0.5 + 0.5)
			local v248 = {
				"S" .. selectedStage6 .. " 진입: 빠듯하게",
				"S" .. selectedStage6 .. " 진입: 전부 구매"
			}

			for i4, item2 in ipairs({
				"tight",
				"full"
			}) do
				local v249 = v247 + (i4 - 1) * (weight5 + v245)
				local v250 = v249 <= v211 and v211 <= v249 + weight5 and v246 <= v212 and v212 <= v246 + v244

				love.graphics.setColor(v250 and {
					0.3,
					0.35,
					0.4,
					0.92
				} or {
					0.15,
					0.15,
					0.15,
					0.84
				})
				love.graphics.rectangle("fill", v249, v246, weight5, v244, 4, 4)
				love.graphics.setColor(0.45, 0.62, 0.85, 0.95)
				love.graphics.rectangle("line", v249, v246, weight5, v244, 4, 4)
				love.graphics.setColor(1, 1, 1, 1)

				local prevFont18 = love.graphics.getFont():getWidth(v248[i4])
				local prevFont19 = love.graphics.getFont():getHeight()

				love.graphics.print(v248[i4], math.floor(v249 + (weight5 - prevFont18) * 0.5 + 0.5), math.floor(v246 + (v244 - prevFont19) * 0.5 + 0.5))

				stageSelect.debugPresetButtons[i4] = {
					x = v249,
					y = v246,
					w = weight5,
					h = v244,
					mode = item2
				}
			end

			if stageSelect.debugPresetNote then
				love.graphics.setColor(0.85, 0.85, 0.85, 1)

				local prevFont20 = love.graphics.getFont():getWidth(stageSelect.debugPresetNote)

				love.graphics.print(stageSelect.debugPresetNote, math.floor(v204 + (diffActive2 - prevFont20) * 0.5 + 0.5), v246 + v244 + 4)
			end

			if prevFont11 then
				love.graphics.setFont(prevFont11)
			end
		end

		stageSelect.debugButtons = stageSelect.debugButtons or {}
		stageSelect.debugButtons[1] = {
			stageKey = 2,
			x = v209,
			y = v208,
			w = weight2,
			h = v206,
			hovered = hover1
		}
		stageSelect.debugButtons[2] = {
			stageKey = 3,
			x = v210,
			y = v208,
			w = weight2,
			h = v206,
			hovered = hover2
		}
	end
end

local function fn67(a1, a2)
	local v1 = a2 / 720
	local v2 = 1280 * v1
	local v3 = fn12() * s50
	local v4 = math.max(1, math.floor(v3 * v1 + 0.5))
	local prevBlend, prevAlphaMode = love.graphics.getBlendMode()

	for i, item in ipairs(list2) do
		local v5 = math.floor(item.x)
		local v6 = math.floor(item.y)
		local v7 = math.floor(v6 * v1 + 0.5)
		local v8 = v5 * v1 % v2 - v2

		while v8 < a1 do
			local v9 = math.floor(v8 + 0.5)

			if not item.glow then
				local stagePage = item.alpha + math.sin(item.t * 2) * 0.1

				love.graphics.setColor(1, 0.95, 0.8, fn11(stagePage, 0.06, 1))
				love.graphics.rectangle("fill", v9, v7, v4, v4)
			else
				local v10 = 0.52 + 0.48 * math.sin(item.t * 2.6 + (item.phase or 0))
				local v11 = fn11((item.alpha or 0.5) * v10, 0.08, 1)

				love.graphics.setBlendMode("add", "alphamultiply")

				for j = -1, 1 do
					for k = -1, 1 do
						local v12 = math.abs(k) + math.abs(j)
						local v13 = v9 + k * v4
						local v14 = v7 + j * v4

						if v12 == 0 then
							love.graphics.setColor(1, 0.95, 0.82, v11 * 0.5)
						elseif v12 == 1 then
							love.graphics.setColor(1, 0.78, 0.42, v11 * 0.27)
						else
							love.graphics.setColor(1, 0.72, 0.38, v11 * 0.13)
						end

						love.graphics.rectangle("fill", v13, v14, v4, v4)
					end
				end

				love.graphics.setBlendMode(prevBlend, prevAlphaMode)
			end

			v8 = v8 + v2
		end
	end

	love.graphics.setBlendMode(prevBlend, prevAlphaMode)
end

function M.drawBackground(a1, a2)
	if not s58 then
		fn47()
	end

	local bg = Constants.colors.bg

	love.graphics.setColor(bg[1], bg[2], bg[3], 1)
	love.graphics.rectangle("fill", 0, 0, a1, a2)
	love.graphics.setColor(1, 1, 1, 1)

	if s43 then
		s43:send("time", love.timer.getTime() % 100)
		love.graphics.setShader(s43)
	end

	for i, item in ipairs(list) do
		local img5 = item.img
		local imgW, imgH = img5:getDimensions()

		if imgW > 0 and imgH > 0 then
			if item.sheetAnim and item.quads then
				local frameW = item.frameW or math.floor(imgW / (item.frameCount or 1))
				local frameH = item.frameH or imgH
				local frameCount = item.frameCount or 1
				local v1 = fn11(item.frameIndex or 1, 1, frameCount)
				local quads = item.quads[v1]

				if quads then
					if item.splitComposite and item.compositeW and item.compositeH then
						local compositeW = item.compositeW
						local compositeH = item.compositeH
						local v2 = math.max(a1 / compositeW, a2 / compositeH)
						local v3 = compositeW * v2
						local v4 = compositeH * v2
						local v5 = math.floor((a1 - v3) * 0.5 + 0.5)
						local v6 = math.floor((a2 - v4) * 0.5 + 0.5)
						local offsetXInComposite = math.floor((item.offsetXInComposite or 0) * v2 + 0.5)

						love.graphics.draw(img5, quads, v5 + offsetXInComposite, v6, 0, v2, v2)
					else
						local v7 = math.max(a1 / frameW, a2 / frameH)
						local v8 = frameW * v7
						local v9 = frameH * v7
						local v10 = math.floor((a1 - v8) * 0.5 + 0.5)
						local v11 = math.floor((a2 - v9) * 0.5 + 0.5)

						love.graphics.draw(img5, quads, v10, v11, 0, v7, v7)
					end
				end
			elseif item.scrollMatchComposite then
				local compositeW2 = item.compositeW or 519
				local compositeH2 = item.compositeH or 286
				local v12 = math.max(a1 / compositeW2, a2 / compositeH2)
				local v13 = compositeH2 * v12
				local v14 = math.floor((a2 - v13) * 0.5 + 0.5)
				local v15 = imgW
				local v16 = math.max(1, math.floor(v15 * v12 + 0.5))
				local v17 = ((item.x or 0) % v15 + v15) % v15 * v12
				local v18 = math.floor(v17 + 0.5) % v16
				local v19 = 1
				local v20 = math.max(1, v16 - v19)
				local v21 = math.floor(-v16 + v18)
				local v22 = math.ceil(a1 + v16 + v20)

				while v21 < v22 do
					love.graphics.draw(img5, v21, v14, 0, v12, v12)

					v21 = v21 + v20
				end
			elseif item.fullscreenCover then
				local v23 = math.max(a1 / imgW, a2 / imgH)
				local v24 = imgW * v23
				local v25 = imgH * v23
				local v26 = math.floor((a1 - v24) * 0.5 + 0.5)
				local v27 = math.floor((a2 - v25) * 0.5 + 0.5)

				love.graphics.draw(img5, v26, v27, 0, v23, v23)
			else
				local v28 = a2 / imgH
				local v29 = imgW * v28
				local v30 = item.x * v28 % v29
				local v31 = -v29 + v30

				while v31 < a1 do
					love.graphics.draw(img5, v31, 0, 0, v28, v28)

					v31 = v31 + v29
				end
			end
		end
	end

	love.graphics.setShader()
	fn67(a1, a2)
end

function M.drawCurrency(self)
	local v1 = self.virtual.W
	local v2 = self.virtual.H
	local fontTitle = self.fontTitle or love.graphics.getFont()

	if s11 then
		local imgW, imgH = s11:getDimensions()
		local v3 = 1.5
		local v4 = 20
		local v5 = 10
		local v6 = tostring(math.floor(total))
		local v7 = s3 or s2 or fontTitle

		love.graphics.setFont(v7)

		local v8 = 1.1
		local width = v7:getWidth(v6) * v8
		local height = v7:getHeight() * v8
		local v9 = imgW * v3 + v5 + width
		local v10 = v1 - v4 - v9
		local v11 = v4

		love.graphics.setColor(1, 1, 1, 1)
		love.graphics.draw(s11, math.floor(v10), math.floor(v11), 0, v3, v3)

		local v12 = v11 + (imgH * v3 - height) / 2

		love.graphics.print(v6, math.floor(v10 + imgW * v3 + v5), math.floor(v12), 0, v8, v8)

		for i, item in ipairs(list3) do
			local v13 = fn11(tonumber(item.alpha or 1 - item.t / (item.dur or 1)) or 1, 0, 1)

			love.graphics.setColor(item.color[1], item.color[2], item.color[3], v13)

			local width2 = v7:getWidth(item.text) * v8
			local v14 = v10 + imgW * v3 + v5 + width - width2 + (item.xOffset or 0)
			local v15 = v12 + height + item.yOffset

			love.graphics.print(item.text, math.floor(v14), math.floor(v15), 0, v8, v8)
		end
	end
end

local function fn68(ui2, a1, a2, a3)
	local gGameEditionMode = rawget(_G, "GameEditionMode")
	local v1 = "v" .. require("src.data.constants").VERSION
	local HOTFIX = tonumber(require("src.data.constants").HOTFIX) or 0

	if HOTFIX > 0 then
		v1 = v1 .. " (" .. HOTFIX .. ")"
	end

	local v2 = (gGameEditionMode == "demo" or gGameEditionMode == "semi_demo") and "Demo " .. v1 or v1

	if require("src.save").isReviewBuild() then
		v2 = v1 .. " for review"
	end

	local v3 = s3 or s2 or ui2 and ui2.font or love.graphics.getFont()

	if not v3 then
		return
	end

	love.graphics.setFont(v3)
	love.graphics.setColor(0.6862745098039216, 0.6588235294117647, 0.6039215686274509, a3 or 1)

	local v4 = 1
	local v5 = 8
	local v6 = a2 - v3:getHeight() * v4 - 8

	love.graphics.print(v2, math.floor(v5 + 0.5), math.floor(v6 + 0.5), 0, v4, v4)
end

function M.drawUI(ui2)
	local v1 = ui2.virtual.W
	local v2 = ui2.virtual.H
	local fontTitle = ui2.fontTitle or love.graphics.getFont()
	local v3 = fn11(tonumber(M._menuFadeAlpha or 1) or 1, 0, 1)
	local menuLogoOffsetY = math.floor((M._menuLogoOffsetY or 0) + 0.5)
	local menuButtonsOffsetY = math.floor((M._menuButtonsOffsetY or 0) + 0.5)
	local mainMenuLogo = ui2 and ui2.mainMenuLogo or {}

	s65.targetY = tonumber(mainMenuLogo.targetY) or 0

	if not s7 then
		local v4 = "Slot Tactics"

		love.graphics.setFont(fontTitle)

		local v5 = 2
		local width = fontTitle:getWidth(v4) * v5
		local height = fontTitle:getHeight() * v5

		love.graphics.setColor(1, 0.8, 0.2, v3)
		love.graphics.print(v4, (v1 - width) / 2, v2 * 0.15, 0, v5, v5)
	else
		love.graphics.setColor(1, 1, 1, v3)

		local imgW, imgH = s7:getDimensions()
		local scale = tonumber(mainMenuLogo.scale) or 1.7
		local offsetX = math.floor((mainMenuLogo.offsetX or 0) + 0.5)
		local offsetY = math.floor((mainMenuLogo.offsetY or 0) + 0.5)
		local v6 = math.floor((v1 - imgW * scale) / 2 + offsetX)
		local v7 = math.floor(s65.y + menuLogoOffsetY + offsetY)

		love.graphics.draw(s7, v6, v7, 0, scale, scale)
	end

	local v8 = math.floor(v2 * 0.012 + 10 + 0.5)
	local v9 = v2 * 0.35 + v8
	local gap = 37
	local v10 = math.floor(v2 * 0.028 - 10)
	local v11 = s2 or fontTitle

	love.graphics.setFont(v11)

	local language = ui2 and ui2.menuSettings and ui2.menuSettings.language or "ko"
	local v12
	local v13

	if not s13 then
		local text = Language.getText(M.buttons[1].textKey, language)
		local width2 = v11:getWidth(text) + 40

		v13 = v11:getHeight() + 20
	else
		local width3 = s13:getWidth()

		v13 = s13:getHeight()
	end

	if s17 then
		love.graphics.setColor(1, 1, 1, v3)

		local imgW2, imgH2 = s17:getDimensions()

		if imgW2 > 0 and imgH2 > 0 then
			local v14 = math.floor(v9 + 0 * gap + v13 / 2 + menuButtonsOffsetY)
			local v15 = math.floor(v9 + 2 * gap + v13 / 2 + menuButtonsOffsetY)
			local v16 = math.floor((v14 + v15) / 2 + v10 + 0.5)

			M._ms().drawPlate(s17, math.floor(v1 / 2), v16)
		end
	end

	love.graphics.setColor(1, 1, 1, v3)
	M._ms().setPanel({
		cx = math.floor(v1 / 2),
		startY = v9,
		gap = gap,
		layoutBH = v13,
		offY = menuButtonsOffsetY,
		plateOffY = v10
	})

	for i, button in ipairs(M.buttons) do
		local text2 = Language.getText(button.textKey, language)
		local width4 = v11:getWidth(text2)
		local height2 = v11:getHeight()
		local scale2 = button.scale or 1
		local v17 = button.id == "play" and s14
		local v18 = button.id == "settings" and s15
		local v19 = button.id == "exit" and s16
		local v20 = (v17 or v18 or v19) and 2 or 1
		local v21
		local v22

		if v17 then
			v21 = s14:getWidth()
			v22 = s14:getHeight()
		elseif v18 then
			v21 = s15:getWidth()
			v22 = s15:getHeight()
		elseif v19 then
			v21 = s16:getWidth()
			v22 = s16:getHeight()
		elseif s13 then
			v21 = s13:getWidth()
			v22 = s13:getHeight()
		else
			v21 = width4 + 40
			v22 = height2 + 20
		end

		local v23 = math.floor(v1 / 2)
		local v24 = math.floor(v9 + (i - 1) * gap + v13 / 2 + menuButtonsOffsetY)
		local weight = v21 * scale2 * v20
		local v25 = v22 * scale2 * v20

		button.rect = {
			x = v23 - weight / 2,
			y = v24 - v25 / 2,
			w = weight,
			h = v25
		}

		local v26 = M._ms().oldRowScale(i)

		if v26 < 0.02 then
			button.rect = nil
		end

		love.graphics.push()
		love.graphics.translate(v23, v24)
		love.graphics.scale(1, math.max(0, v26))
		love.graphics.translate(-v23, -v24)
		love.graphics.setColor(1, 1, 1, v26 < 0.02 and 0 or v3)

		if v17 then
			love.graphics.draw(s14, v23, v24, 0, scale2 * v20, scale2 * v20, math.floor(v21 / 2), math.floor(v22 / 2))
		elseif v18 then
			love.graphics.draw(s15, v23, v24, 0, scale2 * v20, scale2 * v20, math.floor(v21 / 2), math.floor(v22 / 2))
		elseif v19 then
			love.graphics.draw(s16, v23, v24, 0, scale2 * v20, scale2 * v20, math.floor(v21 / 2), math.floor(v22 / 2))
		elseif s13 then
			love.graphics.draw(s13, v23, v24, 0, scale2, scale2, math.floor(v21 / 2), math.floor(v22 / 2))

			local v27 = scale2 * 1.1

			love.graphics.print(text2, v23, math.floor(v24 - 2), 0, v27, v27, math.floor(width4 / 2), math.floor(height2 / 2))
		else
			local v28 = scale2 * 1.1

			love.graphics.print(text2, v23, math.floor(v24 - 2), 0, v28, v28, math.floor(width4 / 2), math.floor(height2 / 2))
		end

		love.graphics.pop()
	end

	M._ms().drawPanel(v3)
	love.graphics.setColor(1, 1, 1, v3)

	local v29 = v3 * (1 - M._ms().panelSwap())
	local v30 = s3 or s2 or v11

	love.graphics.setFont(v30)

	M.upgradeRect = nil
	M.collectionRect = nil
	M.achievementRect = nil
	M.discordRect = nil

	local v31
	local v32
	local textFitUpper = require("src.ui.widgets").text_fit.upper
	local text3 = textFitUpper(Language.getText("upgrade_title", language) or "")
	local text4 = textFitUpper(Language.getText("menu_collection", language) or "")
	local text5 = textFitUpper(Language.getText("menu_achievement", language) or "")
	local v33 = 0
	local v34 = 0

	if img4 and img then
		local mainMenuUpgradeButton = ui2 and ui2.mainMenuUpgradeButton or {}
		local mainMenuCollectionButton = ui2 and ui2.mainMenuCollectionButton or {}
		local mainMenuAchievementButton = ui2 and ui2.mainMenuAchievementButton or {}
		local v35 = 1.1304347826086958
		local width5 = v30:getWidth(text3) * (tonumber(mainMenuUpgradeButton.labelScale) or 1.1)
		local width6 = v30:getWidth(text4) * (tonumber(mainMenuCollectionButton.labelScale) or 1.1)
		local width7 = img4:getWidth() * (tonumber(mainMenuUpgradeButton.iconScale) or tonumber(mainMenuUpgradeButton.drawMul) or 1.5)
		local width8 = img:getWidth() * (tonumber(mainMenuCollectionButton.iconScale) or tonumber(mainMenuCollectionButton.drawMul) or 1.5)
		local v36 = (tonumber(mainMenuCollectionButton.offsetX) or 0) - (tonumber(mainMenuCollectionButton.gapFromUpgradePx) or 24) - (width7 + width8) / 2
		local v37 = math.max(width5 * v35 + width6, width5 + width6 * v35) / 2 + 10

		v33 = math.max(0, math.ceil(v37 - v36))

		if img2 then
			local width9 = v30:getWidth(text5) * (tonumber(mainMenuAchievementButton.labelScale) or 1.1)
			local width10 = img2:getWidth() * (tonumber(mainMenuAchievementButton.iconScale) or tonumber(mainMenuAchievementButton.drawMul) or 1.5)
			local v38 = width8 / 2 + (tonumber(mainMenuAchievementButton.gapFromCollectionPx) or 24) + width10 / 2 + (tonumber(mainMenuAchievementButton.offsetX) or 0)
			local v39 = math.max(width6 * v35 + width9, width6 + width9 * v35) / 2 + 10

			v34 = math.max(0, math.ceil(v39 - v38))
		end

		local v40 = math.max(v33, img2 and v34 or 0)

		v33, v34 = v40, v40
	end

	if img4 then
		local mainMenuUpgradeButton2 = ui2 and ui2.mainMenuUpgradeButton or {}
		local paddingRight = tonumber(mainMenuUpgradeButton2.paddingRight)

		if paddingRight == nil then
			paddingRight = 40
		end

		local paddingBottom = tonumber(mainMenuUpgradeButton2.paddingBottom)

		if paddingBottom == nil then
			paddingBottom = paddingRight
		end

		local offsetX2 = math.floor((tonumber(mainMenuUpgradeButton2.offsetX) or 0) + 0.5)
		local offsetY2 = math.floor((tonumber(mainMenuUpgradeButton2.offsetY) or 0) + 0.5)
		local iconScale = tonumber(mainMenuUpgradeButton2.iconScale) or tonumber(mainMenuUpgradeButton2.drawMul) or 1.5
		local imgW3, imgH3 = img4:getDimensions()
		local v41 = imgW3 * iconScale
		local v42 = math.floor(v1 - paddingRight - v41 / 2 + offsetX2) - v33
		local iconScreenCy = math.floor(v2 - paddingBottom - imgH3 * iconScale / 2 + menuButtonsOffsetY + offsetY2)

		v31 = fn7(mainMenuUpgradeButton2, img4, text3, v30, v42, iconScreenCy)
		M.upgradeState = M.upgradeState or {
			scale = 1
		}
		M.upgradeRect = fn9(v31, img4, text3, v30, v29, M.upgradeState.scale or 1, 0, false)
	end

	if img3 then
		local mainMenuDiscordButton = ui2 and ui2.mainMenuDiscordButton or {}
		local paddingLeft = tonumber(mainMenuDiscordButton.paddingLeft) or 26
		local paddingBottom2 = tonumber(mainMenuDiscordButton.paddingBottom) or 40
		local iconScale2 = tonumber(mainMenuDiscordButton.iconScale) or tonumber(mainMenuDiscordButton.drawMul) or 1.5
		local imgW4, imgH4 = img3:getDimensions()
		local text6 = Language.getText("menu_discord", language) or "Discord"
		local v43 = math.max(imgW4 * iconScale2, v30:getWidth(text6) * (tonumber(mainMenuDiscordButton.labelScale) or 1.1))
		local v44 = math.floor(paddingLeft + v43 / 2 + (tonumber(mainMenuDiscordButton.offsetX) or 0))
		local iconScreenCy2 = math.floor(v2 - paddingBottom2 - imgH4 * iconScale2 / 2 + menuButtonsOffsetY + (tonumber(mainMenuDiscordButton.offsetY) or 0))
		local v45 = fn7(mainMenuDiscordButton, img3, text6, v30, v44, iconScreenCy2)

		M.discordState = M.discordState or {
			scale = 1
		}
		M.discordRect = fn9(v45, img3, text6, v30, v29, M.discordState.scale or 1, 0, false)
	end

	if img then
		local mainMenuCollectionButton2 = ui2 and ui2.mainMenuCollectionButton or {}
		local v46
		local iconScreenCy3

		if not v31 then
			local paddingRight2 = tonumber(mainMenuCollectionButton2.paddingRight) or 40
			local paddingBottom3 = tonumber(mainMenuCollectionButton2.paddingBottom) or paddingRight2
			local iconScale3 = tonumber(mainMenuCollectionButton2.iconScale) or 1.5
			local imgW5, imgH5 = img:getDimensions()

			v46 = math.floor(v1 - paddingRight2 - imgW5 * iconScale3 / 2 + (tonumber(mainMenuCollectionButton2.offsetX) or 0))
			iconScreenCy3 = math.floor(v2 - paddingBottom3 - imgH5 * iconScale3 / 2 + menuButtonsOffsetY + (tonumber(mainMenuCollectionButton2.offsetY) or 0))
		else
			local gapFromUpgradePx = tonumber(mainMenuCollectionButton2.gapFromUpgradePx) or 24
			local iconScale4 = tonumber(mainMenuCollectionButton2.iconScale) or tonumber(mainMenuCollectionButton2.drawMul) or 1.5
			local dimensions = img:getDimensions() * iconScale4

			v46 = math.floor(v31.iconScreenCx - v31.idleIconW / 2 - gapFromUpgradePx - dimensions / 2 + (tonumber(mainMenuCollectionButton2.offsetX) or 0)) + v33
			iconScreenCy3 = math.floor(v31.iconScreenCy + (tonumber(mainMenuCollectionButton2.offsetY) or 0))
		end

		v32 = fn7(mainMenuCollectionButton2, img, text4, v30, v46, iconScreenCy3)
		M.collectionState = M.collectionState or {
			scale = 1
		}

		local v47 = 0

		if M.collectionShake then
			local dur = math.max(0.001, M.collectionShake.dur or 0.28)
			local v48 = M.collectionShake.t or 0
			local amp = M.collectionShake.amp or 2.5
			local freq = M.collectionShake.freq or 58
			local v49 = math.min(1, v48 / dur)

			v47 = math.sin(v48 * freq) * amp * (1 - v49)
		end

		local img5 = img

		if s8 and (M._collectionHovering or M.collectionState and M.collectionState.pressed) then
			img5 = s8
		end

		M.collectionRect = fn9(v32, img5, text4, v30, v29, M.collectionState.scale or 1, v47, M.collectionLocked == true)
	end

	if img2 and v32 then
		local mainMenuAchievementButton2 = ui2 and ui2.mainMenuAchievementButton or {}
		local gapFromCollectionPx = tonumber(mainMenuAchievementButton2.gapFromCollectionPx) or 24
		local v50 = fn8(v32, v32.idleIconW, gapFromCollectionPx, img2, mainMenuAchievementButton2) + v34
		local iconScreenCy4 = math.floor(v32.iconScreenCy + (tonumber(mainMenuAchievementButton2.offsetY) or 0))
		local v51 = fn7(mainMenuAchievementButton2, img2, text5, v30, v50, iconScreenCy4)

		M.achievementState = M.achievementState or {
			scale = 1
		}

		local v52 = 0

		if M.achievementShake then
			local dur2 = math.max(0.001, M.achievementShake.dur or 0.28)
			local v53 = M.achievementShake.t or 0
			local amp2 = M.achievementShake.amp or 2.5
			local freq2 = M.achievementShake.freq or 58
			local v54 = math.min(1, v53 / dur2)

			v52 = math.sin(v53 * freq2) * amp2 * (1 - v54)
		end

		local img6 = img2

		if s9 and (M._achievementHovering or M.achievementState and M.achievementState.pressed) then
			img6 = s9
		end

		M.achievementRect = fn9(v51, img6, text5, v30, v29, M.achievementState.scale or 1, v52, M.achievementLocked == true)
	end

	if M.collectionLocked then
		fn48(ui2, v1, v2, v29, language, M.collectionRect, ui2 and ui2.mainMenuCollectionButton, M._collectionHintAlpha, M.collectionNeedsUpgrade and "menu_collection_upgrade_hint" or "menu_collection_locked_hint")
	end

	if M.achievementLocked then
		fn48(ui2, v1, v2, v29, language, M.achievementRect, ui2 and ui2.mainMenuAchievementButton, M._achievementHintAlpha, "menu_achievement_locked_hint")
	end

	fn68(ui2, v1, v2, v3)
	fn66(ui2)
	M._drawEndlessMedalHints(ui2)
	M._ms().draw(ui2)

	if M.collection.isOpen() then
		M.collection.draw(ui2, 1 - (M._menuFadeAlpha or 0))
	end

	local loaded = package.loaded["src.ui.ranking"]

	if loaded and loaded.isOpen() then
		loaded.draw()
	end

	local loaded2 = package.loaded["src.ui.achievements"]

	if loaded2 and loaded2.isOpen() then
		loaded2.draw()
	end
end

function M.drawMessageWindow(messageWindow, a1, a2, ui2, a3)
	if not messageWindow then
		return
	end

	local v1 = a3 or 1

	a1 = math.floor(a1 + 0.5)
	a2 = math.floor(a2 + 0.5)

	local v2 = (ui2 and ui2.restartConfirm or {}).shadow or {}

	if v2.enabled ~= false then
		local offsetX = math.floor((v2.offsetX or 5) + 0.5)
		local offsetY = math.floor((v2.offsetY or 5) + 0.5)
		local color = v2.color or {
			0,
			0,
			0,
			0.55
		}

		love.graphics.setColor(color[1] or 0, color[2] or 0, color[3] or 0, (color[4] or 0.55) * v1)
		love.graphics.draw(messageWindow, a1 + offsetX, a2 + offsetY)
	end

	love.graphics.setColor(1, 1, 1, v1)
	love.graphics.draw(messageWindow, a1, a2)
end

function M.drawExitConfirm(ui2, a1)
	if not M.exitConfirm.active then
		return
	end

	local messageWindow = a1 and a1.ui and a1.ui.messageWindow

	if not messageWindow then
		return
	end

	local exitConfirm = M.exitConfirm
	local restartConfirm = ui2 and ui2.restartConfirm or {}
	local v1 = ui2.virtual.W
	local v2 = ui2.virtual.H
	local width = messageWindow:getWidth()
	local height = messageWindow:getHeight()
	local centerY = restartConfirm.centerY or math.floor(v2 * (restartConfirm.centerFracY or 0.5) + 0.5)
	local boardOffsetY = restartConfirm.boardOffsetY or 0

	exitConfirm.targetY = math.floor(centerY - height * 0.5 + boardOffsetY + 0.5)

	local centerX = restartConfirm.centerX or math.floor(v1 * (restartConfirm.centerFracX or 0.5) + 0.5)
	local boardOffsetX = restartConfirm.boardOffsetX or 0
	local v3 = math.floor(centerX - width * 0.5 + boardOffsetX + 0.5)
	local v4 = math.floor(exitConfirm.y + 0.5)

	M.drawMessageWindow(messageWindow, v3, v4, ui2, 1)

	local font = restartConfirm.font or ui2.coreMessage and ui2.coreMessage.font or ui2.font or love.graphics.getFont()

	love.graphics.setFont(font)

	local language = ui2 and ui2.menuSettings and ui2.menuSettings.language or "ko"
	local prompt = exitConfirm.prompt or Language.getText("menu_exit_confirm", language)
	local width2 = font:getWidth(prompt)
	local height2 = font:getHeight()
	local prompt2 = restartConfirm.prompt or {}
	local v5 = math.floor((v1 - width2) * 0.5 + (prompt2.offsetX or 0) + 0.5)
	local v6 = v4 + math.max(prompt2.topPadMinPx or 16, math.floor(height * (prompt2.yFrac or 0.24))) + (prompt2.offsetY or 0)
	local color = prompt2.color or {
		0.898,
		0.886,
		0.941,
		1
	}

	love.graphics.setColor(color)

	local v7 = width - 32
	local Ink = require("src.ui.widgets").ink
	local v8 = Ink.text(font, prompt)

	if width2 <= v7 and not prompt:find("\n", 1, true) then
		if v8 then
			v5 = Ink.centreX(v8, v3, width) + (prompt2.offsetX or 0)
		end

		love.graphics.print(prompt, v5, v6)
	else
		local TextFit = require("src.ui.widgets").text_fit
		local v9 = math.floor((v1 - v7) * 0.5 + (prompt2.offsetX or 0) + 0.5)
		local list4 = {}

		for i in (prompt .. "\n"):gmatch("([^\n]*)\n") do
			list4[#list4 + 1] = i
		end

		if #list4 == 1 then
			local v10 = TextFit.fit(prompt, v7, font, {
				maxLines = 2,
				lang = language
			})

			TextFit.draw(v10, v9, math.floor(v6 + height2 * 0.5 - 20 + 0.5), v7, 40, {
				key = "menu_confirm",
				align = "center"
			})
		else
			local v11
			local v12

			for j, item in ipairs(list4) do
				local v13 = Ink.text(font, item)

				if v13 then
					v11 = math.min(v11 or v13.t, v13.t)
					v12 = math.max(v12 or v13.b, v13.b)
				end
			end

			local v14

			v14, v12 = v11 or 0, v12 or height2 - 1

			local v15 = v12 - v14 + 1
			local v16 = v15 + 4
			local v17 = v16 * (#list4 - 1) + v15
			local v18 = math.floor(v6 + (v14 + v12) * 0.5 - (v17 - 1) * 0.5 + 0.5) - v14

			for k, item2 in ipairs(list4) do
				local v19 = Ink.text(font, item2)
				local v20 = v18 + (k - 1) * v16

				if v19 and v7 >= font:getWidth(item2) then
					love.graphics.setFont(font)
					love.graphics.print(item2, Ink.centreX(v19, v3, width) + (prompt2.offsetX or 0), v20)
				else
					local v21 = TextFit.fit(item2, v7, font, {
						lang = language
					})

					TextFit.draw(v21, v9, v20, v7, height2, {
						align = "center",
						key = "menu_confirm" .. k
					})
				end
			end
		end

		love.graphics.setFont(font)
	end

	local text = Language.getText("menu_yes", language)
	local text2 = Language.getText("menu_no", language)
	local width3 = font:getWidth(text)
	local width4 = font:getWidth(text2)
	local v22 = height2
	local v23 = restartConfirm.hitPad and restartConfirm.hitPad.x or 12
	local v24 = restartConfirm.hitPad and restartConfirm.hitPad.y or 6
	local yes = restartConfirm.yes or {}
	local no = restartConfirm.no or {}
	local v25 = v4 + height - v22 - math.max(restartConfirm.bottomPadMinPx or 10, math.floor(height * (yes.yFracFromBottom or 0.1)))
	local sidePadMinPx = math.max(restartConfirm.sidePadMinPx or 10, math.floor(width * (yes.xFrac or 0.06)))
	local sidePadMinPx2 = math.max(restartConfirm.sidePadMinPx or 10, math.floor(width * (no.xFrac or 0.06)))
	local v26 = v3 + sidePadMinPx + (yes.offsetX or 0)
	local v27 = v3 + width - sidePadMinPx2 - width4 + (no.offsetX or 0)
	local v28 = Ink.text(font, text)
	local v29 = Ink.text(font, text2)

	if v28 then
		v26 = v3 + sidePadMinPx + (yes.offsetX or 0) - v28.l
	end

	if v29 then
		v27 = v3 + width - sidePadMinPx2 + (no.offsetX or 0) - 1 - v29.r
	end

	local v30 = v25 + (yes.offsetY or 0)
	local v31 = v25 + (no.offsetY or 0)
	local color2 = yes.color or {
		0.949,
		0.902,
		0.788,
		1
	}
	local color3 = no.color or {
		0.949,
		0.902,
		0.788,
		1
	}

	love.graphics.setColor(color2)
	love.graphics.print(text, v26, v30)
	love.graphics.setColor(color3)
	love.graphics.print(text2, v27, v31)

	exitConfirm.rectYes = {
		x = v26 - v23,
		y = v30 - v24,
		w = width3 + v23 * 2,
		h = v22 + v24 * 2
	}
	exitConfirm.rectNo = {
		x = v27 - v23,
		y = v31 - v24,
		w = width4 + v23 * 2,
		h = v22 + v24 * 2
	}

	local hoverUnderline = restartConfirm.hoverUnderline

	if hoverUnderline and hoverUnderline.enabled ~= false and not exitConfirm.leaving then
		local unitScale = ui2 and ui2.battle and ui2.battle.unitScale or 1
		local thicknessSourcePx = math.max(1, math.floor((hoverUnderline.thicknessSourcePx or 1) * unitScale + 0.5))
		local gapPx = hoverUnderline.gapPx or 2
		local padX = hoverUnderline.padX or 0

		love.graphics.setColor(hoverUnderline.color or {
			0.9490196078431372,
			0.6509803921568628,
			0.3686274509803922,
			1
		})

		if exitConfirm.ulYesProg and exitConfirm.ulYesProg > 0 then
			local v32 = v26 - v23 - padX
			local v33 = width3 + v23 * 2 + padX * 2
			local ulYesProg = math.max(1, math.floor(v33 * exitConfirm.ulYesProg + 0.5))
			local v34 = v30 + v22 + gapPx

			love.graphics.rectangle("fill", math.floor(v32 + 0.5), math.floor(v34 + 0.5), ulYesProg, thicknessSourcePx)
		end

		if exitConfirm.ulNoProg and exitConfirm.ulNoProg > 0 then
			local v35 = v27 - v23 - padX
			local v36 = width4 + v23 * 2 + padX * 2
			local ulNoProg = math.max(1, math.floor(v36 * exitConfirm.ulNoProg + 0.5))
			local v37 = v30 + v22 + gapPx

			love.graphics.rectangle("fill", math.floor(v35 + 0.5), math.floor(v37 + 0.5), ulNoProg, thicknessSourcePx)
		end
	end

	love.graphics.setColor(1, 1, 1, 1)
end

function M.mousepressed(a1, a2, a3)
	local loaded = package.loaded["src.ui.ranking"]

	if loaded and loaded.isOpen() then
		loaded.mousepressed(a1, a2, a3)

		return nil
	end

	local loaded2 = package.loaded["src.ui.achievements"]

	if loaded2 and loaded2.isOpen() then
		loaded2.mousepressed(a1, a2, a3)

		return nil
	end

	if M.collection.isOpen() then
		M.collection.mousepressed(a1, a2, a3)

		return nil
	end

	if M.isModeSelectOpen() then
		M._ms().mousepressed(a1, a2, a3)

		return nil
	end

	if a3 == 2 and M.stageSelect and M.stageSelect.active and M.stageSelect.machineActive and require("src.ui.flow").machine_select.mousepressed(a1, a2, a3) then
		return nil
	end

	if a3 == 1 then
		if M.stageSelect and M.stageSelect.active then
			local stageSelect = M.stageSelect

			if M.exitConfirm.active then
				return M._confirmPress(a1, a2)
			end

			if stageSelect.showDebugUnlockPanel then
				local v1 = 500
				local v2 = 50
				local v3 = (ui.virtual.W - v1) * 0.5
				local v4 = 20
				local v5 = 200
				local v6 = 34
				local v7 = 40
				local v8 = v4 + (v2 - v6) * 0.5
				local v9 = v3 + (v1 - (v5 * 2 + v7)) * 0.5
				local v10 = v9 + v5 + v7

				if stageSelect.diffActive and stageSelect.debugPresetButtons then
					for i, debugPresetButton in ipairs(stageSelect.debugPresetButtons) do
						if a1 >= debugPresetButton.x and a1 <= debugPresetButton.x + debugPresetButton.w and a2 >= debugPresetButton.y and a2 <= debugPresetButton.y + debugPresetButton.h then
							M.applyDevUpgradePreset(stageSelect.selectedStage or 1, debugPresetButton.mode)

							if sound2 then
								if sound2:isPlaying() then
									sound2:stop()
								end

								sound2:play()
							end

							return nil
						end
					end
				end

				if stageSelect.debugMedalButtons then
					for j, debugMedalButton in ipairs(stageSelect.debugMedalButtons) do
						if a1 >= debugMedalButton.x and a1 <= debugMedalButton.x + debugMedalButton.w and a2 >= debugMedalButton.y and a2 <= debugMedalButton.y + debugMedalButton.h then
							if M.toggleDifficultyCleared then
								M.toggleDifficultyCleared(debugMedalButton.stageKey or stageSelect.selectedStage or 1, debugMedalButton.diffKey or 1)
							end

							if sound2 then
								if sound2:isPlaying() then
									sound2:stop()
								end

								sound2:play()
							end

							return nil
						end
					end
				end

				if not stageSelect.diffActive then
					if v9 <= a1 and a1 <= v9 + v5 and v8 <= a2 and a2 <= v8 + v6 then
						stageSelect.unlockedStages = stageSelect.unlockedStages or {
							true,
							false,
							false
						}
						stageSelect.unlockedStages[2] = not stageSelect.unlockedStages[2]

						if sound2 then
							if sound2:isPlaying() then
								sound2:stop()
							end

							sound2:play()
						end

						return nil
					end

					if v10 <= a1 and a1 <= v10 + v5 and v8 <= a2 and a2 <= v8 + v6 then
						stageSelect.unlockedStages = stageSelect.unlockedStages or {
							true,
							false,
							false
						}
						stageSelect.unlockedStages[3] = not stageSelect.unlockedStages[3]

						if sound2 then
							if sound2:isPlaying() then
								sound2:stop()
							end

							sound2:play()
						end

						return nil
					end
				else
					if v9 <= a1 and a1 <= v9 + v5 and v8 <= a2 and a2 <= v8 + v6 then
						stageSelect.unlockedDifficulties = stageSelect.unlockedDifficulties or {
							{
								true,
								false,
								false
							},
							{
								true,
								false,
								false
							},
							{
								true,
								false,
								false
							}
						}

						local selectedStage = stageSelect.selectedStage or 1

						stageSelect.unlockedDifficulties[selectedStage] = stageSelect.unlockedDifficulties[selectedStage] or {
							true,
							false,
							false
						}
						stageSelect.unlockedDifficulties[selectedStage][2] = not stageSelect.unlockedDifficulties[selectedStage][2]

						if sound2 then
							if sound2:isPlaying() then
								sound2:stop()
							end

							sound2:play()
						end

						return nil
					end

					if v10 <= a1 and a1 <= v10 + v5 and v8 <= a2 and a2 <= v8 + v6 then
						stageSelect.unlockedDifficulties = stageSelect.unlockedDifficulties or {
							{
								true,
								false,
								false
							},
							{
								true,
								false,
								false
							},
							{
								true,
								false,
								false
							}
						}

						local selectedStage2 = stageSelect.selectedStage or 1

						stageSelect.unlockedDifficulties[selectedStage2] = stageSelect.unlockedDifficulties[selectedStage2] or {
							true,
							false,
							false
						}
						stageSelect.unlockedDifficulties[selectedStage2][3] = not stageSelect.unlockedDifficulties[selectedStage2][3]

						if sound2 then
							if sound2:isPlaying() then
								sound2:stop()
							end

							sound2:play()
						end

						return nil
					end
				end
			end

			if stageSelect.machineActive and require("src.ui.flow").machine_select.mousepressed(a1, a2, a3) then
				return nil
			end

			if stageSelect.diffActive then
				local saveSlotRect = stageSelect.saveSlotRect

				if M.getRunSave(stageSelect.selectedStage) and saveSlotRect and a1 >= saveSlotRect.x and a1 <= saveSlotRect.x + saveSlotRect.w and a2 >= saveSlotRect.y and a2 <= saveSlotRect.y + saveSlotRect.h then
					stageSelect.saveSlotPressed = true

					return nil
				end

				if stageSelect.diffRects then
					for diffPressedIdx, diffRect in ipairs(stageSelect.diffRects) do
						local v11, v12 = M._diffCard(diffPressedIdx)

						if diffRect.hidden then
							-- block empty
						elseif v12 then
							if fn26(v12, a1, a2, diffRect.x, diffRect.y, diffRect.s or 1, 3, 0.05) then
								stageSelect.diffPressedIdx = diffPressedIdx

								return nil
							end
						elseif a1 >= diffRect.x and a1 <= diffRect.x + diffRect.w and a2 >= diffRect.y and a2 <= diffRect.y + diffRect.h then
							stageSelect.diffPressedIdx = diffPressedIdx

							return nil
						end
					end
				end
			end

			stageSelect.pressedIndex = nil

			if require("src.ui.ranking").menuCrownPress(a1, a2) then
				return nil
			end

			if require("src.ui.ranking").menuPlacePress(a1, a2) then
				return nil
			end

			if stageSelect.back and stageSelect.back.rect then
				local rect = stageSelect.back.rect

				if a1 >= rect.x and a1 <= rect.x + rect.w and a2 >= rect.y and a2 <= rect.y + rect.h then
					stageSelect.back.pressed = true

					return nil
				end
			end

			if not stageSelect.diffActive and stageSelect.pageArrow and stageSelect.pageArrow.rect and (stageSelect.pageSlideT or 0) <= 0 then
				local rect2 = stageSelect.pageArrow.rect

				if a1 >= rect2.x and a1 <= rect2.x + rect2.w and a2 >= rect2.y and a2 <= rect2.y + rect2.h then
					stageSelect.pagePressed = fn29(stageSelect)

					return nil
				end
			end

			if stageSelect.stageRects and (stageSelect.pageSlideT or 0) <= 0 then
				for k, stageRect in ipairs(stageSelect.stageRects) do
					local v13 = k == 1 and s28 or s29

					if not v13 then
						if a1 >= stageRect.x and a1 <= stageRect.x + stageRect.w and a2 >= stageRect.y and a2 <= stageRect.y + stageRect.h then
							stageSelect.pressedIndex = k

							return nil
						end
					else
						local v14 = fn26(v13, a1, a2, stageRect.x, stageRect.y, stageRect.s or 1, 3, 0.05)

						if not v14 and stageRect.stageArtData and stageRect.stageArtX and stageRect.stageArtY then
							v14 = fn26(stageRect.stageArtData, a1, a2, stageRect.stageArtX, stageRect.stageArtY, stageRect.s or 1, 3, 0.05)
						end

						if v14 then
							stageSelect.pressedIndex = k

							return nil
						end
					end
				end
			end

			return nil
		end

		if M.exitConfirm.active then
			local exitConfirm = M.exitConfirm

			if exitConfirm.rectYes and a1 >= exitConfirm.rectYes.x and a1 <= exitConfirm.rectYes.x + exitConfirm.rectYes.w and a2 >= exitConfirm.rectYes.y and a2 <= exitConfirm.rectYes.y + exitConfirm.rectYes.h then
				local action = exitConfirm.action or "exit"

				exitConfirm.active = false
				exitConfirm.leaving = false

				return action
			elseif exitConfirm.rectNo and a1 >= exitConfirm.rectNo.x and a1 <= exitConfirm.rectNo.x + exitConfirm.rectNo.w and a2 >= exitConfirm.rectNo.y and a2 <= exitConfirm.rectNo.y + exitConfirm.rectNo.h then
				exitConfirm.leaving = true

				return nil
			end

			return nil
		end

		if M.inputCooldown and M.inputCooldown > 0 then
			return nil
		end

		if M.discordRect then
			local discordRect = M.discordRect

			if a1 >= discordRect.x and a1 <= discordRect.x + discordRect.w and a2 >= discordRect.y and a2 <= discordRect.y + discordRect.h then
				M.discordState = M.discordState or {}
				M.discordState.pressed = true

				if sound2 then
					if sound2:isPlaying() then
						sound2:stop()
					end

					sound2:play()
				end

				if love.system and love.system.openURL then
					pcall(love.system.openURL, s61)
				end

				M.inputCooldown = s69

				return nil
			end
		end

		if M.collectionRect then
			local collectionRect = M.collectionRect

			if a1 >= collectionRect.x and a1 <= collectionRect.x + collectionRect.w and a2 >= collectionRect.y and a2 <= collectionRect.y + collectionRect.h then
				M.collectionState = M.collectionState or {}
				M.collectionState.pressed = true

				return nil
			end
		end

		if M.achievementRect then
			local achievementRect = M.achievementRect

			if a1 >= achievementRect.x and a1 <= achievementRect.x + achievementRect.w and a2 >= achievementRect.y and a2 <= achievementRect.y + achievementRect.h then
				M.achievementState = M.achievementState or {}
				M.achievementState.pressed = true

				return nil
			end
		end

		if M.upgradeRect then
			local upgradeRect = M.upgradeRect

			if a1 >= upgradeRect.x and a1 <= upgradeRect.x + upgradeRect.w and a2 >= upgradeRect.y and a2 <= upgradeRect.y + upgradeRect.h then
				M.upgradeState = M.upgradeState or {}
				M.upgradeState.pressed = true

				return nil
			end
		end

		local v15 = fn6(M.buttons, a1, a2)

		if v15 then
			local buttons = M.buttons[v15]

			if buttons.rect then
				buttons.pressed = true

				return nil
			end
		end
	end

	return nil
end

function M.mousereleased(a1, a2, a3)
	local loaded = package.loaded["src.ui.ranking"]

	if loaded and loaded.isOpen() then
		loaded.mousereleased(a1, a2, a3)

		return nil
	end

	local loaded2 = package.loaded["src.ui.achievements"]

	if loaded2 and loaded2.isOpen() then
		loaded2.mousereleased(a1, a2, a3)

		return nil
	end

	if M.collection.isOpen() then
		M.collection.mousereleased(a1, a2, a3)

		return nil
	end

	if M.isModeSelectOpen() then
		if M._ms().mousereleased(a1, a2, a3) == "back" then
			M.closeModeSelect()
		end

		return nil
	end

	if a3 == 1 then
		if M.stageSelect and M.stageSelect.active then
			local stageSelect = M.stageSelect
			local v1 = ui and ui.virtual and ui.virtual.H or 720

			if M.exitConfirm.active then
				return nil
			end

			if stageSelect.diffActive and stageSelect.saveSlotPressed then
				stageSelect.saveSlotPressed = false

				local runSave = M.getRunSave(stageSelect.selectedStage)
				local saveSlotRect = stageSelect.saveSlotRect

				if runSave and saveSlotRect and a1 >= saveSlotRect.x and a1 <= saveSlotRect.x + saveSlotRect.w and a2 >= saveSlotRect.y and a2 <= saveSlotRect.y + saveSlotRect.h then
					stageSelect.saveSlotClickFeedback = 0.12

					if sound2 then
						if sound2:isPlaying() then
							sound2:stop()
						end

						sound2:play()
					end

					local selectedStage = stageSelect.selectedStage or runSave.stage or 1

					if stageSelect.newStages then
						stageSelect.newStages[selectedStage] = nil
					end

					return {
						type = "continue",
						stage = selectedStage,
						difficulty = runSave.difficulty or 1,
						endless = M.isEndlessWindow() or nil
					}
				end
			end

			if stageSelect.machineActive and require("src.ui.flow").machine_select.mousereleased(a1, a2, a3) then
				return nil
			end

			if stageSelect.diffActive and stageSelect.diffPressedIdx then
				local diffPressedIdx = stageSelect.diffPressedIdx
				local diffRects = stageSelect.diffRects and stageSelect.diffRects[diffPressedIdx]

				stageSelect.diffPressedIdx = nil

				local v2 = false

				if diffRects and not diffRects.hidden then
					local v3, v4 = M._diffCard(diffPressedIdx)

					if v4 then
						v2 = fn26(v4, a1, a2, diffRects.x, diffRects.y, diffRects.s or 1, 3, 0.05)
					else
						v2 = a1 >= diffRects.x and a1 <= diffRects.x + diffRects.w and a2 >= diffRects.y and a2 <= diffRects.y + diffRects.h
					end
				end

				if v2 then
					local v5 = M.isEndlessWindow()

					if v5 or fn52(stageSelect.selectedStage, diffPressedIdx) then
						if sound2 then
							if sound2:isPlaying() then
								sound2:stop()
							end

							sound2:play()
						end

						local selectedStage2 = stageSelect.selectedStage or 1
						local difficulty = 1

						if diffPressedIdx == 1 then
							difficulty = 1
						elseif diffPressedIdx == 2 then
							difficulty = 2
						elseif diffPressedIdx == 3 then
							difficulty = 3
						end

						if v5 then
							difficulty = require("src.game.endless").DIFFICULTY
						end

						local runSave2 = M.getRunSave(selectedStage2)

						if runSave2 then
							M._askNewRunOverSave(selectedStage2, difficulty, v5, runSave2)

							return nil
						end

						return M._beginNewRun(stageSelect, selectedStage2, difficulty, v5)
					else
						stageSelect.diffShakeFeedbacks = stageSelect.diffShakeFeedbacks or {}
						stageSelect.diffShakeFeedbacks[diffPressedIdx] = 0.28

						if sound then
							if sound:isPlaying() then
								sound:stop()
							end

							if not Controller or not Controller.muteHover or not Controller.muteHover() then
								sound:play()
							end
						end
					end
				end
			end

			if require("src.ui.ranking").menuCrownRelease(a1, a2, stageSelect.selectedStage) then
				return nil
			end

			if require("src.ui.ranking").menuPlaceRelease(a1, a2) then
				return nil
			end

			if stageSelect.back and stageSelect.back.pressed then
				stageSelect.back.pressed = false

				if stageSelect.back.rect then
					local rect = stageSelect.back.rect

					if a1 >= rect.x and a1 <= rect.x + rect.w and a2 >= rect.y and a2 <= rect.y + rect.h then
						if sound2 then
							if sound2:isPlaying() then
								sound2:stop()
							end

							sound2:play()
						end

						if stageSelect.machineActive then
							M._closeMachineSelect()
						elseif stageSelect.diffActive then
							if s22[math.floor(tonumber(stageSelect.selectedStage or 0) or 0)] then
								fn22(ui and ui.stageSelectOverlay and ui.stageSelectOverlay.difficultyTitle or nil)
							end

							stageSelect.diffActive = false
							stageSelect.diffTargetY = v1
							stageSelect.diffClosing = true
						else
							fn43(ui)
						end

						return nil
					end
				end
			end

			if stageSelect.pagePressed then
				local pagePressed = stageSelect.pagePressed

				stageSelect.pagePressed = nil

				local rect2 = stageSelect.pageArrow and stageSelect.pageArrow.rect

				if not stageSelect.diffActive and rect2 and a1 >= rect2.x and a1 <= rect2.x + rect2.w and a2 >= rect2.y and a2 <= rect2.y + rect2.h then
					if sound2 then
						if sound2:isPlaying() then
							sound2:stop()
						end

						sound2:play()
					end

					fn38(stageSelect, pagePressed == 1 and 2 or 1)

					return nil
				end
			end

			if stageSelect.pressedIndex and stageSelect.stageRects and stageSelect.stageRects[stageSelect.pressedIndex] and (stageSelect.pageSlideT or 0) <= 0 then
				local pressedIndex = stageSelect.pressedIndex
				local stageRects = stageSelect.stageRects[pressedIndex]
				local stageKey = stageRects.stageKey or fn30(stageSelect, pressedIndex)

				stageSelect.pressedIndex = nil

				local v6 = pressedIndex == 1 and s28 or s29
				local v7 = false

				if not v6 then
					v7 = a1 >= stageRects.x and a1 <= stageRects.x + stageRects.w and a2 >= stageRects.y and a2 <= stageRects.y + stageRects.h
				else
					v7 = fn26(v6, a1, a2, stageRects.x, stageRects.y, stageRects.s or 1, 3, 0.05)

					if not v7 and stageRects.stageArtData and stageRects.stageArtX and stageRects.stageArtY then
						v7 = fn26(stageRects.stageArtData, a1, a2, stageRects.stageArtX, stageRects.stageArtY, stageRects.s or 1, 3, 0.05)
					end
				end

				if v7 then
					if s64(stageKey) then
						stageSelect.clickFeedbacks = stageSelect.clickFeedbacks or {}
						stageSelect.clickFeedbacks[pressedIndex] = 0.15

						if sound2 then
							if sound2:isPlaying() then
								sound2:stop()
							end

							sound2:play()
						end

						stageSelect.selectedStage = stageKey
						stageSelect.targetY = -v1
						stageSelect.diffActive = true
						stageSelect.diffTargetY = 0
						stageSelect.diffClosing = false
						stageSelect.diffTimers = {
							0,
							0,
							0
						}
						stageSelect.diffAppearProg = {
							0,
							0,
							0
						}
						stageSelect.saveSlotAppearTimer = 0
						stageSelect.saveSlotAppearProg = 0

						fn21(ui and ui.stageSelectOverlay and ui.stageSelectOverlay.difficultyTitle or nil)
					else
						stageSelect.shakeFeedbacks = stageSelect.shakeFeedbacks or {}
						stageSelect.shakeFeedbacks[pressedIndex] = 0.28

						if sound then
							if sound:isPlaying() then
								sound:stop()
							end

							if not Controller or not Controller.muteHover or not Controller.muteHover() then
								sound:play()
							end
						end
					end
				end
			end

			if not stageSelect.diffActive and stageSelect.stageRects and stageSelect.hoveredIndex and stageSelect.stageRects[stageSelect.hoveredIndex] and (stageSelect.pageSlideT or 0) <= 0 then
				local hoveredIndex = stageSelect.hoveredIndex
				local stageRects2 = stageSelect.stageRects[hoveredIndex]
				local stageKey2 = stageRects2.stageKey or fn30(stageSelect, hoveredIndex)
				local v8 = false
				local v9 = hoveredIndex == 1 and s28 or s29

				if v9 then
					v8 = fn26(v9, a1, a2, stageRects2.x, stageRects2.y, stageRects2.s or 1, 3, 0.05)
				end

				if not v8 and stageRects2.stageArtData and stageRects2.stageArtX and stageRects2.stageArtY then
					v8 = fn26(stageRects2.stageArtData, a1, a2, stageRects2.stageArtX, stageRects2.stageArtY, stageRects2.s or 1, 3, 0.05)
				end

				if v8 then
					if not s64(stageKey2) then
						stageSelect.shakeFeedbacks = stageSelect.shakeFeedbacks or {}
						stageSelect.shakeFeedbacks[hoveredIndex] = 0.28

						if sound then
							if sound:isPlaying() then
								sound:stop()
							end

							if not Controller or not Controller.muteHover or not Controller.muteHover() then
								sound:play()
							end
						end
					else
						if sound2 then
							if sound2:isPlaying() then
								sound2:stop()
							end

							sound2:play()
						end

						stageSelect.selectedStage = stageKey2
						stageSelect.targetY = -v1
						stageSelect.diffActive = true
						stageSelect.diffTargetY = 0
						stageSelect.diffClosing = false
						stageSelect.diffTimers = {
							0,
							0,
							0
						}
						stageSelect.diffAppearProg = {
							0,
							0,
							0
						}
						stageSelect.saveSlotAppearTimer = 0
						stageSelect.saveSlotAppearProg = 0

						fn21(ui and ui.stageSelectOverlay and ui.stageSelectOverlay.difficultyTitle or nil)
					end
				end
			end

			stageSelect.pressedIndex = nil

			return nil
		end

		if not M.exitConfirm.active and M.inputCooldown and M.inputCooldown > 0 then
			if M.upgradeState then
				M.upgradeState.pressed = false
			end

			if M.collectionState then
				M.collectionState.pressed = false
			end

			if M.achievementState then
				M.achievementState.pressed = false
			end

			if M.discordState then
				M.discordState.pressed = false
			end

			for i, button in ipairs(M.buttons) do
				button.pressed = false
			end

			return nil
		end

		if M.collectionState and M.collectionState.pressed then
			M.collectionState.pressed = false

			if M.collectionRect then
				local collectionRect = M.collectionRect

				if a1 >= collectionRect.x and a1 <= collectionRect.x + collectionRect.w and a2 >= collectionRect.y and a2 <= collectionRect.y + collectionRect.h then
					if sound2 then
						if sound2:isPlaying() then
							sound2:stop()
						end

						sound2:play()
					end

					if M.collectionLocked then
						M.collectionShake = {
							t = 0,
							dur = 0.28,
							amp = 2.5,
							freq = 58
						}
					else
						s66 = "collection"
						s67 = s68
						M.inputCooldown = s69
					end

					return nil
				end
			end
		end

		if M.achievementState and M.achievementState.pressed then
			M.achievementState.pressed = false

			if M.achievementRect then
				local achievementRect = M.achievementRect

				if a1 >= achievementRect.x and a1 <= achievementRect.x + achievementRect.w and a2 >= achievementRect.y and a2 <= achievementRect.y + achievementRect.h then
					if sound2 then
						if sound2:isPlaying() then
							sound2:stop()
						end

						sound2:play()
					end

					if not M.achievementLocked then
						s66 = "achievement"
						s67 = s68
						M.inputCooldown = s69
					else
						M.achievementShake = {
							t = 0,
							dur = 0.28,
							amp = 2.5,
							freq = 58
						}
					end

					return nil
				end
			end
		end

		if M.upgradeState and M.upgradeState.pressed then
			M.upgradeState.pressed = false

			if M.upgradeRect then
				local upgradeRect = M.upgradeRect

				if a1 >= upgradeRect.x and a1 <= upgradeRect.x + upgradeRect.w and a2 >= upgradeRect.y and a2 <= upgradeRect.y + upgradeRect.h then
					if sound2 then
						if sound2:isPlaying() then
							sound2:stop()
						end

						sound2:play()
					end

					s66 = "upgrade"
					s67 = s68
					M.inputCooldown = s69

					return nil
				end
			end
		end

		for j, button2 in ipairs(M.buttons) do
			if button2.pressed then
				button2.pressed = false

				if button2.rect and fn6(M.buttons, a1, a2) == j then
					if sound2 then
						if sound2:isPlaying() then
							sound2:stop()
						end

						sound2:play()
					end

					if button2.id ~= "exit" then
						s66 = button2.id
					else
						s66 = "open_exit_modal"
					end

					s67 = s68
					M.inputCooldown = s69

					return nil
				end
			end
		end
	end

	return nil
end

return M
