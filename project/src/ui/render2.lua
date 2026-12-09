if jit then
	jit.off(true, true)
end

local M = {}
local Assets = require("src.data.assets")
local Constants = require("src.data.constants")
local Language = require("src.data.language")
local Faction = require("src.data.faction")
local FontResolver = require("src.data.font_resolver")
local ProgressBar = require("src.ui.widgets").progress_bar
local ShrinkImprint = require("src.game.unit_abilities").shrink_imprint

local function fn1(countdown, a1, dur)
	if countdown < a1 then
		return a1
	end

	if dur < countdown then
		return dur
	end

	return countdown
end

local function fn2(countdown)
	countdown = fn1(countdown, 0, 1)

	return countdown * countdown * (3 - 2 * countdown)
end

local function fn3(shader, a1, a2)
	if shader and shader:hasUniform(a1) then
		shader:send(a1, a2)

		return true
	end

	return false
end

local list = {}
local list2 = {}
local s1
local s2
local s3
local s4 = false
local s5
local s6 = false
local s7
local s8
local s9 = {}
local s10
local s11
local s12
local s13
local s14 = {}
local s15 = {}
local s16
local s17 = {}

local function fn4(unit)
	return unit and ((unit.bloodScentDmgMul or 0) > 0 or tostring(unit.kind or ""):find("Blood Assassin", 1, true) or tostring(unit.skin or ""):find("Blood Assassin", 1, true))
end

local function fn5(enemy, a1)
	local v1
	local v2
	local v3
	local v4

	for i, item in ipairs(a1 or {}) do
		if item and item.alive and not item.dying and not item.isUndyingSoul then
			local hp = math.max(1, tonumber(item.maxhp or item.hp or 1) or 1)
			local hp2 = math.max(0, tonumber(item.hp or 0) or 0)
			local v5 = hp2 / hp
			local v6 = (item.x or 0) - (enemy.x or 0)
			local v7 = (item.y or 0) - (enemy.y or 0)
			local distSq = v6 * v6 + v7 * v7

			if not v1 or hp2 < v2 or hp2 == v2 and v5 < (v3 or math.huge) or hp2 == v2 and v5 == v3 and distSq < (v4 or math.huge) then
				v1, v2, v3, v4 = item, hp2, v5, distSq
			end
		end
	end

	return v1
end

local function fn6(ui)
	return _G.currentGameLang or ui and ui.menuSettings and ui.menuSettings.language or "ko"
end

local function fn7(a1, a2, a3, a4, a5)
	if type(a1) ~= "string" or a1 == "" then
		return nil
	end

	local ok, res = pcall(love.filesystem.getInfo, a1)

	if not ok or not res then
		return nil
	end

	local v1
	local v2
	local v3 = a1:lower()

	if v3:match("%.ttf$") or v3:match("%.otf$") then
		v1, v2 = pcall(love.graphics.newFont, a1, a2 or 10, "normal")
	else
		v1, v2 = pcall(love.graphics.newFont, a1)
	end

	if v1 and v2 then
		v2:setFilter("nearest", "nearest")
		FontResolver.attachFallbacks(v2, a1)

		if FontResolver.isChinese() and _G.registerChineseShadowFont then
			_G.registerChineseShadowFont(v2, a3)
		end

		if _G.maybeRegisterSLineTtfTextEffect then
			_G.maybeRegisterSLineTtfTextEffect(v2, a4, a1, a5)
		end

		if FontResolver.isChinese() and _G.registerChineseLatinFallbackFont and a4 then
			local v4
			local v5
			local v6 = _G.resolveChineseLatinFallbackPath and _G.resolveChineseLatinFallbackPath(a4) or a4

			if love.filesystem.getInfo(v6) then
				local v7 = tostring(v6):lower()

				if not v7:match("%.ttf$") and not v7:match("%.otf$") then
					v4, v5 = pcall(love.graphics.newFont, v6)
				else
					v4, v5 = pcall(love.graphics.newFont, v6, a2 or 10, "normal")
				end
			end

			if v4 and v5 then
				v5:setFilter("nearest", "nearest")
				_G.registerChineseLatinFallbackFont(v2, v5)
			end
		end

		return v2
	end

	return nil
end

local function fn8(a1, ui)
	local v1 = fn6(ui)
	local v2 = FontResolver.resolve(a1, v1)

	if type(v2) ~= "string" or v2 == "" then
		v2 = a1
	end

	return v2, v1
end

local function fn9(ui)
	local v1, v2 = fn8("src/data/font/Galmuri9WSLine.fnt", ui)
	local v3 = tostring(v2) .. "|" .. tostring(v1)

	if s11 == v3 then
		if s10 then
			return s10
		end

		return ui and ui.font or love.graphics.getFont()
	end

	s10 = fn7(v1, 10, nil, "src/data/font/Galmuri9WSLine.fnt", v2) or false
	s11 = v3

	if s10 then
		return s10
	end

	return ui and ui.font or love.graphics.getFont()
end

local function fn10(ui)
	if FontResolver.isChinese() then
		local okImprint, Imprint = pcall(require, "src.ui.imprint")

		if okImprint and Imprint and Imprint.getNameFont then
			local nameFont = Imprint.getNameFont()

			if nameFont then
				return nameFont
			end
		end
	end

	local v1, v2 = fn8("src/data/font/Galmuri9WS.fnt", ui)
	local v3 = tostring(v2) .. "|" .. tostring(v1)

	if s13 == v3 then
		if s12 then
			return s12
		end

		return ui and ui.font or love.graphics.getFont()
	end

	s12 = fn7(v1, 10, nil, "src/data/font/Galmuri9WS.fnt", v2) or false
	s13 = v3

	if s12 then
		return s12
	end

	return ui and ui.font or love.graphics.getFont()
end

function M.reloadLanguageFonts()
	s10 = nil
	s11 = nil
	s12 = nil
	s13 = nil
end

local function fn11(ui)
	local text = ui and ui.itemInfoOverlay and ui.itemInfoOverlay.text
	local text2 = ui and ui.infoOverlay and ui.infoOverlay.text
	local itemLayout = ui and ui.itemShop and ui.itemShop.itemLayout
	local effectFont = itemLayout and itemLayout.effectFont or text and (text.bodyFont or text.font) or text2 and (text2.bodyFont or text2.font) or ui and ui.font or love.graphics.getFont()
	local effectScale = itemLayout and itemLayout.effectScale or text and text.bodyScale or text2 and text2.bodyScale or 1
	local effectColor = itemLayout and itemLayout.effectColor or text and text.bodyColor or text2 and text2.bodyColor or {
		0.82,
		0.84,
		0.86,
		1
	}

	return effectFont, tonumber(effectScale or 1) or 1, effectColor
end

local function fn12(a1, a2)
	if not a1 or not a1.units or not a2 then
		return nil
	end

	local v1

	for k, v in pairs(a1.units) do
		if v == a2 then
			local unitsMeta = a1.unitsMeta and a1.unitsMeta[k]

			if unitsMeta and type(unitsMeta.used) == "string" and unitsMeta.used ~= "" then
				return k
			end

			v1 = v1 or k
		end
	end

	return v1
end

local function fn13(a1, a2, opts)
	if not a1 or not a2 or not opts then
		return nil
	end

	local v1 = a2.mode == "battle" and not a2.gameOver and opts.battleUnit or opts.unit or opts.battleUnit

	if not v1 then
		return nil
	end

	local starlightTheft = v1._starlightTheft

	if type(starlightTheft) == "table" then
		local v2 = {}

		for k, v in pairs(v1) do
			v2[k] = v
		end

		v2.rank, v2.star = starlightTheft.originalRank, starlightTheft.originalStar
		v2.subclass, v2.subclassName, v2.subclassKey = starlightTheft.originalSubclass, starlightTheft.originalSubclassName, starlightTheft.originalSubclassKey
		v2._starlightTheft = nil
		v1 = v2
	end

	local v3

	if a2.getUnitAssetForAlly then
		v3 = a2:getUnitAssetForAlly(v1)
	end

	local v4 = fn12(a1, v3)

	if not v4 then
		return nil
	end

	if s14[v4] ~= nil then
		return s14[v4] or nil
	end

	local unitsMeta = a1.unitsMeta and a1.unitsMeta[v4]
	local used = unitsMeta and unitsMeta.used

	if type(used) ~= "string" or used == "" then
		return nil
	end

	local v5 = used:gsub("%.png$", "_port.png")

	if v5 == used then
		return nil
	end

	local ok, res = pcall(love.filesystem.getInfo, v5)

	if not ok or not res then
		return nil
	end

	local ok2, res2 = pcall(function()
		if v5:gsub("\\", "/"):find("/05Prism/", 1, true) then
			local imgData = love.image.newImageData(v5)

			require("src.ui.effects").prism_portrait.recolor(imgData)

			local img = love.graphics.newImage(imgData)

			imgData:release()

			return img
		end

		return love.graphics.newImage(v5)
	end)

	if ok2 and res2 then
		res2:setFilter("nearest", "nearest")

		s14[v4] = res2

		return res2
	end

	return nil
end

local function fn14()
	if s2 then
		return s2
	end

	local v1 = "        extern vec2 texelStep;\n        extern vec4 outlineColor;\n        extern float threshold;\n        extern float radiusPx;\n\n        vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n            float a0 = Texel(tex, tc).a;\n            if (a0 > threshold) {\n                return vec4(0.0);\n            }\n            float found = 0.0;\n            for (int radiusIndex = 1; radiusIndex <= 6; radiusIndex++) {\n                float r = float(radiusIndex);\n                if (r > radiusPx) { break; }\n                vec2 s = texelStep * r;\n                float a1 = Texel(tex, tc + vec2( s.x, 0.0)).a;\n                float a2 = Texel(tex, tc + vec2(-s.x, 0.0)).a;\n                float a3 = Texel(tex, tc + vec2(0.0,  s.y)).a;\n                float a4 = Texel(tex, tc + vec2(0.0, -s.y)).a;\n                float a5 = Texel(tex, tc + vec2( s.x,  s.y)).a;\n                float a6 = Texel(tex, tc + vec2(-s.x, -s.y)).a;\n                float a7 = Texel(tex, tc + vec2( s.x, -s.y)).a;\n                float a8 = Texel(tex, tc + vec2(-s.x,  s.y)).a;\n                float neighbor = max(max(max(a1, a2), max(a3, a4)), max(max(a5, a6), max(a7, a8)));\n                if (neighbor > threshold) {\n                    found = 1.0;\n                    break;\n                }\n            }\n            if (found <= 0.0) {\n                return vec4(0.0);\n            }\n            return outlineColor;\n        }\n    "

	s2 = love.graphics.newShader(v1)

	return s2
end

local function fn15(hoverOutlineRadiusPx)
	local v1 = math.max(1, math.min(6, math.floor((tonumber(hoverOutlineRadiusPx) or 1) + 0.5)))

	if s9[v1] then
		return s9[v1]
	end

	local ok, res = pcall(love.image.newImageData, "src/sprites/background/mainbackground/dpsslot.png")

	if not ok or not res then
		return nil
	end

	local imgW, imgH = res:getDimensions()
	local v2 = {}
	local seen = {}
	local v3 = {}
	local v4 = {}
	local v5 = 1
	local count = 0

	local function fn109(a1, a2)
		return a2 * imgW + a1 + 1
	end

	local function fn110(a1, a2)
		if a1 < 0 or a2 < 0 or a1 >= imgW or a2 >= imgH then
			return false
		end

		return v2[fn109(a1, a2)] == true
	end

	for i = 0, imgH - 1 do
		for j = 0, imgW - 1 do
			local pxR, pxG, pxB, pxA = res:getPixel(j, i)

			v2[fn109(j, i)] = (pxA or 0) > 0.01
		end
	end

	local function fn111(a1, a2)
		if a1 < 0 or a2 < 0 or a1 >= imgW or a2 >= imgH then
			return
		end

		local v9 = fn109(a1, a2)

		if seen[v9] or v2[v9] then
			return
		end

		seen[v9] = true
		count = count + 1
		v3[count], v4[count] = a1, a2
	end

	for k = 0, imgW - 1 do
		fn111(k, 0)
		fn111(k, imgH - 1)
	end

	for i2 = 0, imgH - 1 do
		fn111(0, i2)
		fn111(imgW - 1, i2)
	end

	while v5 <= count do
		local v6 = v3[v5]
		local v7 = v4[v5]

		v5 = v5 + 1

		fn111(v6 + 1, v7)
		fn111(v6 - 1, v7)
		fn111(v6, v7 + 1)
		fn111(v6, v7 - 1)
	end

	local imgData = love.image.newImageData(imgW, imgH)

	for i3 = 0, imgH - 1 do
		for i4 = 0, imgW - 1 do
			local v8 = false

			if seen[fn109(i4, i3)] then
				for i5 = -v1, v1 do
					for i6 = -v1, v1 do
						if i6 * i6 + i5 * i5 <= v1 * v1 and fn110(i4 + i6, i3 + i5) then
							v8 = true

							break
						end
					end

					if v8 then
						break
					end
				end
			end

			imgData:setPixel(i4, i3, 1, 1, 1, v8 and 1 or 0)
		end
	end

	local img = love.graphics.newImage(imgData)

	img:setFilter("nearest", "nearest")

	s9[v1] = img

	return img
end

local function fn16()
	if s3 then
		return s3
	end

	if s4 then
		return nil
	end

	local v1 = "        extern vec3 sourceA;\n        extern vec3 targetA;\n        extern vec3 sourceB;\n        extern vec3 targetB;\n        extern vec3 sourceC;\n        extern vec3 targetC;\n        extern float threshold;\n\n        vec4 effect(vec4 color, Image tex, vec2 texture_coords, vec2 screen_coords) {\n            vec4 texel = Texel(tex, texture_coords);\n            if (texel.a > 0.001) {\n                if (distance(texel.rgb, sourceA) <= threshold) {\n                    texel.rgb = targetA;\n                } else if (distance(texel.rgb, sourceB) <= threshold) {\n                    texel.rgb = targetB;\n                } else if (distance(texel.rgb, sourceC) <= threshold) {\n                    texel.rgb = targetC;\n                }\n            }\n            return texel * color;\n        }\n    "
	local ok, res = pcall(love.graphics.newShader, v1)

	if ok and res then
		s3 = res

		return s3
	end

	s4 = true

	return nil
end

local function fn17()
	if s5 then
		return s5
	end

	if s6 then
		return nil
	end

	local v1 = "      extern number u_time;\n      extern vec3   u_uiBase;\n      extern vec2   u_dir;\n      extern number u_cycle;\n      extern number u_scale;\n      extern number u_grainScale;\n      extern number u_grainAmp;\n      extern number u_filmFreq;\n      extern number u_filmAmp;\n      extern number u_specular;\n      extern number u_fresnelPow;\n      extern number u_colorGain;\n      extern number u_saturation;\n      extern number u_mixBP;\n\n      vec3 palette(float x, vec3 a, vec3 b, vec3 c, vec3 d){\n        return a + b * cos(6.28318 * (c * x + d));\n      }\n      float hash(vec2 p){\n        return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);\n      }\n      vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc){\n        vec4 base = Texel(tex, tc);\n        if (base.a <= 0.001) return vec4(0.0);\n\n        vec2 dir = u_dir;\n        if (length(dir) < 0.001) dir = vec2(0.94, 0.34);\n        else dir = normalize(dir);\n        vec2 ortho = vec2(-dir.y, dir.x);\n\n        float u = dot(tc, dir) * u_scale + (u_time / max(u_cycle, 0.001));\n        float v = dot(tc, ortho) * u_scale;\n\n        float grainLine = abs(sin(dot(tc, ortho) * u_grainScale));\n        float grainNoise = hash(tc * 97.0);\n        float grain = mix(grainLine, grainNoise, 0.25);\n\n        float film = u_filmAmp * (0.5 + 0.5 * sin(6.28318 * (u * u_filmFreq + grainNoise * 0.15)));\n        float x = u + film;\n\n        vec3 colBP = palette(x, vec3(0.75, 0.70, 0.78), vec3(0.25, 0.20, 0.28), vec3(1.00, 1.00, 1.00), vec3(0.10, 0.43, 0.78));\n        vec3 colWide = palette(u, vec3(0.72), vec3(0.12), vec3(1.0), vec3(0.00, 0.33, 0.66));\n        vec3 foil = mix(colWide, colBP, clamp(u_mixBP, 0.0, 1.0));\n\n        float band = 0.5 + 0.5 * sin(6.28318 * (u * 0.05 + v * 0.03));\n        float fres = pow(0.5 + 0.5 * sin(6.28318 * v * 0.10), max(1.0, u_fresnelPow));\n        float spec = u_specular * band * (0.2 + 0.8 * fres) * 0.15;\n\n        float grainMul = 1.0 + u_grainAmp * (grain * 0.15 - 0.03);\n        vec3 outRGB = foil * grainMul + spec;\n\n        outRGB = mix(u_uiBase, outRGB, 0.82);\n\n        float Y = dot(outRGB, vec3(0.2126, 0.7152, 0.0722));\n        outRGB = mix(vec3(Y), outRGB, max(0.0, u_saturation));\n\n        float luma = dot(base.rgb, vec3(0.299, 0.587, 0.114));\n        outRGB *= (luma * u_colorGain * 1.5);\n\n        return vec4(outRGB, base.a) * color;\n      }\n    "
	local ok, res = pcall(love.graphics.newShader, v1)

	if ok and res then
		s5 = res

		return s5
	end

	s6 = true

	return nil
end

local function fn18(borderColor, a1)
	if type(borderColor) ~= "table" then
		return a1
	end

	return {
		tonumber(borderColor[1] or a1[1]) or a1[1],
		tonumber(borderColor[2] or a1[2]) or a1[2],
		tonumber(borderColor[3] or a1[3]) or a1[3]
	}
end

local function fn19(a1)
	local v1 = tostring(a1 or ""):lower()

	if v1 == "" then
		return "normal"
	end

	if v1 == "common" then
		return "normal"
	end

	if v1 == "legend" or v1 == "l" then
		return "legendary"
	end

	if v1 == "r" then
		return "rare"
	end

	if v1 == "p" then
		return "prism"
	end

	local unitGrades = Constants and Constants.unitGrades or {}

	if (unitGrades.colors or {})[v1] then
		return v1
	end

	local labels = unitGrades.labels or {}

	for k, v in pairs(labels) do
		if v1 == tostring(v or ""):lower() then
			return fn19(k)
		end
	end

	return "normal"
end

local function fn20(opts)
	if not opts then
		return "normal"
	end

	if opts.specialJackpot5th == true or opts.unit and (opts.unit.jackpot5th == true or opts.unit.specialJackpot5th == true) or opts.battleUnit and (opts.battleUnit.jackpot5th == true or opts.battleUnit.specialJackpot5th == true) then
		return "prism"
	end

	return fn19(opts.grade or opts.rarity or opts.unit and (opts.unit.grade or opts.unit.rarity) or opts.battleUnit and (opts.battleUnit.grade or opts.battleUnit.rarity))
end

local function fn21(a1, a2, valType)
	local borderColor = valType and (valType.color or valType.borderColor) or a2 and a2.colors and a2.colors[a1]
	local v1

	if a1 == "advanced" then
		v1 = {
			0.6,
			0.85,
			0.65
		}
	elseif a1 == "rare" then
		v1 = {
			0.6,
			0.75,
			1
		}
	elseif a1 == "legendary" then
		v1 = {
			0.9215686274509803,
			0.5725490196078431,
			0.16862745098039217
		}
	elseif a1 == "prism" then
		v1 = {
			0.8,
			0.4,
			1
		}
	else
		local colors = Constants and Constants.unitGrades and Constants.unitGrades.colors or {}

		v1 = fn18(colors[a1], {
			1,
			1,
			1
		})
	end

	return fn18(borderColor, v1)
end

local function fn22(a1, valType)
	local v1 = fn17()

	if not v1 then
		return nil
	end

	local valType2 = type(valType and valType.foil) == "table" and valType.foil or type(a1 and a1.prismFoil) == "table" and a1.prismFoil or {}

	local function fn109(a2, a3)
		if v1.hasUniform and not v1:hasUniform(a2) then
			return
		end

		pcall(function()
			v1:send(a2, a3)
		end)
	end

	local now = love.timer and love.timer.getTime and love.timer.getTime() or 0

	fn109("u_time", now % 10000)
	fn109("u_uiBase", fn18(valType2.uiBase, {
		0.24313725490196078,
		0.20784313725490197,
		0.27450980392156865
	}))
	fn109("u_dir", valType2.dir or {
		1,
		0.4
	})
	fn109("u_cycle", tonumber(valType2.cycle or valType2.cycleSec or 4) or 4)
	fn109("u_scale", tonumber(valType2.scale or 2) or 2)
	fn109("u_grainScale", tonumber(valType2.grainScale or 3) or 3)
	fn109("u_grainAmp", tonumber(valType2.grainAmp or 0.2) or 0.2)
	fn109("u_filmFreq", tonumber(valType2.filmFreq or 2) or 2)
	fn109("u_filmAmp", tonumber(valType2.filmAmp or 0.25) or 0.25)
	fn109("u_specular", tonumber(valType2.specular or 0.5) or 0.5)
	fn109("u_fresnelPow", tonumber(valType2.fresnelPow or 2.5) or 2.5)
	fn109("u_colorGain", tonumber(valType2.colorGain or 1.8) or 1.8)
	fn109("u_saturation", tonumber(valType2.saturation or 1.5) or 1.5)
	fn109("u_mixBP", tonumber(valType2.mixBP or 0.32) or 0.32)
	love.graphics.setShader(v1)

	return v1
end

local function fn23(ui, a1)
	a1 = fn19(a1)

	local v1 = (ui and ui.dpsWindow and ui.dpsWindow.slotList or {}).gradePalette

	if v1 == false then
		return nil
	end

	if type(v1) ~= "table" then
		v1 = {}
	end

	if v1 == false or v1.enabled == false then
		return nil
	end

	local valType = type(v1[a1]) == "table" and v1[a1] or {}

	if valType.enabled == false then
		return nil
	end

	if a1 == "normal" and valType.enabled ~= true then
		return nil
	end

	if a1 == "prism" and valType.foil ~= false and v1.prismFoil ~= false then
		return fn22(v1, valType)
	end

	local v2 = fn16()

	if not v2 then
		return nil
	end

	local swaps = valType.swaps or {}
	local v3 = swaps[1] or {}
	local v4 = swaps[2] or {}
	local v5 = swaps[3] or {}
	local source = valType.source or v1.source or {}
	local v6 = fn18(v3.from or source[1], {
		0.3843137254901961,
		0.3333333333333333,
		0.396078431372549
	})
	local v7 = fn18(v4.from or source[2], {
		0.1803921568627451,
		0.13333333333333333,
		0.1843137254901961
	})
	local v8 = fn18(v5.from or source[3], {
		0.24313725490196078,
		0.20784313725490197,
		0.27450980392156865
	})
	local v9 = fn21(a1, v1, valType)
	local v10 = fn18(v3.to, v9)
	local darkMul = tonumber(valType.shadowMul or v1.shadowMul or v1.darkMul or 0.48) or 0.48
	local v11 = fn18(v4.to or valType.shadowColor, {
		fn1((v9[1] or 1) * darkMul, 0, 1),
		fn1((v9[2] or 1) * darkMul, 0, 1),
		fn1((v9[3] or 1) * darkMul, 0, 1)
	})
	local midMul = tonumber(valType.midMul or v1.midMul or 0.64) or 0.64
	local v12 = fn18(v5.to or valType.midColor, {
		fn1((v9[1] or 1) * midMul, 0, 1),
		fn1((v9[2] or 1) * midMul, 0, 1),
		fn1((v9[3] or 1) * midMul, 0, 1)
	})

	v2:send("sourceA", v6)
	v2:send("targetA", v10)
	v2:send("sourceB", v7)
	v2:send("targetB", v11)
	v2:send("sourceC", v8)
	v2:send("targetC", v12)
	v2:send("threshold", tonumber(valType.threshold or v1.threshold or 0.012) or 0.012)
	love.graphics.setShader(v2)

	return v2
end

local s18 = 0
local s19 = 0
local s20 = 0
local s21 = 0
local s22 = 0
local total = 0
local s23
local s24 = {}

local function fn24(unit, a1)
	if not unit then
		return false
	end

	local imprints = unit.imprints or unit.imps or unit.unit and (unit.unit.imprints or unit.unit.imps)

	if not imprints then
		return false
	end

	for k, v in pairs(imprints) do
		if v and v.id == a1 then
			return true
		end
	end

	return false
end

local s25

local function fn25()
	if s25 then
		return s25
	end

	local v1 = "        extern vec3 u_tint;\n        vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n            vec4 texel = Texel(tex, tc);\n            // We want to multiply the background by the tint where the sprite is.\n            // Areas with alpha 0 should return white (1,1,1) so the multiplication is neutral.\n            vec3 res = mix(vec3(1.0, 1.0, 1.0), u_tint, texel.a);\n            return vec4(res, 1.0);\n        }\n    "

	s25 = love.graphics.newShader(v1)

	return s25
end

local function fn26(a1)
	local v1 = a1

	if v1 == "advanced" then
		return {
			hi = {
				0.32,
				0.68,
				0.42
			},
			lo = {
				0.14,
				0.31,
				0.19
			},
			glow = {
				0.43,
				0.92,
				0.57
			}
		}
	elseif v1 == "special" then
		return {
			hi = {
				0.9411764705882353,
				0.30980392156862746,
				0.8470588235294118
			},
			lo = {
				0.42,
				0.1,
				0.36
			},
			glow = {
				1,
				0.48,
				0.91
			}
		}
	elseif v1 == "rare" or v1 == "r" then
		return {
			hi = {
				0.24,
				0.48,
				0.76
			},
			lo = {
				0.11,
				0.22,
				0.34
			},
			glow = {
				0.31,
				0.62,
				0.99
			}
		}
	elseif v1 == "legendary" or v1 == "legend" or v1 == "l" then
		return {
			hi = {
				0.79,
				0.6,
				0.12
			},
			lo = {
				0.36,
				0.27,
				0.05
			},
			glow = {
				0.99,
				0.75,
				0.15
			}
		}
	elseif v1 == "normal" or not v1 or v1 == "" then
		return {
			hi = {
				0.5450980392156862,
				0.5450980392156862,
				0.5450980392156862
			},
			lo = {
				0.49019607843137253,
				0.49019607843137253,
				0.49019607843137253
			},
			glow = {
				0.7215686274509804,
				0.7215686274509804,
				0.7215686274509804
			}
		}
	elseif v1 == "prism" then
		return {
			hi = {
				0.8156862745098039,
				0.6588235294117647,
				1
			},
			lo = {
				0.4470588235294118,
				0.2196078431372549,
				0.7686274509803922
			},
			glow = {
				1,
				0.96,
				1
			}
		}
	end

	return {
		hi = {
			0.6666666666666666,
			0.3803921568627451,
			0.7764705882352941
		},
		lo = {
			0.592156862745098,
			0.23137254901960785,
			0.7294117647058823
		},
		glow = {
			0.9098039215686274,
			0.8156862745098039,
			0.9882352941176471
		}
	}
end

local s26
local s27 = false

local function fn27()
	if s26 then
		return s26
	end

	if s27 then
		return nil
	end

	local v1 = "        extern float u_time;\n        extern float baseAlpha;\n        extern float pulse;\n        vec3 rainbow(float x){\n            return 0.62 + 0.38 * cos(6.28318 * (x + vec3(0.00, 0.33, 0.67)));\n        }\n        vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc){\n            float fade = Texel(tex, tc).a;\n            float edgeBand = min(min(tc.x, 1.0 - tc.x), min(tc.y, 1.0 - tc.y));\n            float phase = tc.x * 0.90 + tc.y * 0.65 - edgeBand * 4.0 + u_time * 0.16;\n            vec3 rgb = mix(rainbow(phase), vec3(1.0), 0.08);\n            return vec4(rgb, fade * baseAlpha * pulse) * color;\n        }\n    "
	local ok, res = pcall(love.graphics.newShader, v1)

	if ok and res then
		s26 = res
	else
		s27 = true
	end

	return s26
end

local function fn28()
	if s16 then
		return s16
	end

	local v1 = "        extern vec2 texelStep;\n        extern vec4 outlineColor;\n        extern float threshold;\n        extern float radiusPx;\n\n        vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n            float a0 = Texel(tex, tc).a;\n            if (a0 <= threshold) {\n                vec2 s = texelStep;\n                float aL = Texel(tex, tc + vec2(-s.x, 0.0)).a;\n                float aR = Texel(tex, tc + vec2( s.x, 0.0)).a;\n                float aU = Texel(tex, tc + vec2(0.0, -s.y)).a;\n                float aD = Texel(tex, tc + vec2(0.0,  s.y)).a;\n\n                if (max(max(aL, aR), max(aU, aD)) > threshold) {\n                    return outlineColor;\n                }\n\n                if (radiusPx > 1.0) {\n                    float extra = radiusPx - 1.0;\n                    vec2 pos = tc / texelStep;\n                    vec2 f = fract(pos);\n                    float aLL = Texel(tex, tc + vec2(-s.x * 2.0, 0.0)).a;\n                    if (aLL > threshold && f.x < extra) return outlineColor;\n                    float aRR = Texel(tex, tc + vec2( s.x * 2.0, 0.0)).a;\n                    if (aRR > threshold && f.x > (1.0 - extra)) return outlineColor;\n                    float aUU = Texel(tex, tc + vec2(0.0, -s.y * 2.0)).a;\n                    if (aUU > threshold && f.y < extra) return outlineColor;\n                    float aDD = Texel(tex, tc + vec2(0.0,  s.y * 2.0)).a;\n                    if (aDD > threshold && f.y > (1.0 - extra)) return outlineColor;\n                }\n            }\n            return vec4(0.0);\n        }\n    "

	s16 = love.graphics.newShader(v1)

	return s16
end

function M.getDpsDamageFont(ui)
	return fn9(ui)
end

local s28
local s29 = 0
local s30 = 0
local s31 = 0
local s32
local s33
local s34 = 0
local s35 = 0
local s36 = 0
local s37 = 0
local s38
local s39 = 2

local function fn29(a1, a2)
	if not a1 or not a2 or a1 <= 0 or a2 <= 0 then
		a1, a2 = love.graphics.getDimensions()
	end

	a1 = math.floor(a1 + 0.5)
	a2 = math.floor(a2 + 0.5)

	local joined = table.concat({
		a1,
		a2,
		s39
	}, ":")

	if s28 and s29 == a1 and s30 == a2 and s31 == s39 then
		return s28
	end

	if s32 == joined then
		return nil
	end

	local ok, res = pcall(function()
		local imgData = love.image.newImageData(a1, a2)
		local v1 = math.min(a1, a2) < 3 and 0 or 1
		local v2 = v1
		local v3 = a1 - 1 - v1
		local v4 = v1
		local v5 = a2 - 1 - v1

		if v2 <= v3 and v4 <= v5 then
			for i = v2, v3 do
				imgData:setPixel(i, v4, 1, 1, 1, 1)

				if v5 ~= v4 then
					imgData:setPixel(i, v5, 1, 1, 1, 1)
				end
			end

			for j = v4 + 1, v5 - 1 do
				imgData:setPixel(v2, j, 1, 1, 1, 1)

				if v3 ~= v2 then
					imgData:setPixel(v3, j, 1, 1, 1, 1)
				end
			end
		end

		local img = love.graphics.newImage(imgData)

		img:setFilter("nearest", "nearest")

		if imgData.release then
			pcall(imgData.release, imgData)
		end

		return img
	end)

	if not ok or not res then
		s32 = joined

		return nil
	end

	if s28 then
		pcall(s28.release, s28)
	end

	s28 = res
	s29, s30 = a1, a2
	s31 = s39
	s32 = nil

	return s28
end

local function fn30(a1, a2, glowFalloff)
	local v1 = math.max(0, math.floor(tonumber(a1) or 0))
	local v2 = math.max(0.5, tonumber(a2) or 0.5)

	if v1 == 1 then
		return 0
	end

	local v3 = math.abs(v1 - 1)

	if v3 < 1 or v2 < v3 then
		return 0
	end

	local countdown = (v3 - 1) / v2
	local v4 = 1 - fn1(countdown, 0, 1)

	return math.pow(v4, math.max(0.001, tonumber(glowFalloff) or 1))
end

local function fn31(a1, a2, a3, glowFalloff)
	a1 = math.max(1, math.floor((tonumber(a1) or 1) + 0.5))
	a2 = math.max(1, math.floor((tonumber(a2) or 1) + 0.5))
	a3 = math.max(0.5, tonumber(a3) or 0.5)
	glowFalloff = math.max(0.001, tonumber(glowFalloff) or 1)

	local joined = table.concat({
		a1,
		a2,
		a3,
		glowFalloff
	}, ":")

	if s33 and s34 == a1 and s35 == a2 and s36 == a3 and s37 == glowFalloff then
		return s33
	end

	if s38 == joined then
		return nil
	end

	local ok, res = pcall(function()
		local imgData = love.image.newImageData(a1, a2)
		local v1 = math.min(math.floor((math.min(a1, a2) - 1) * 0.5), math.floor(a3) + 1)

		for i = 0, v1 do
			local v2 = fn30(i, a3, glowFalloff)

			if v2 > 0 then
				local v3 = i
				local v4 = a1 - 1 - i
				local v5 = i
				local v6 = a2 - 1 - i

				if v3 <= v4 and v5 <= v6 then
					for j = v3, v4 do
						imgData:setPixel(j, v5, 1, 1, 1, v2)

						if v6 ~= v5 then
							imgData:setPixel(j, v6, 1, 1, 1, v2)
						end
					end

					for k = v5 + 1, v6 - 1 do
						imgData:setPixel(v3, k, 1, 1, 1, v2)

						if v4 ~= v3 then
							imgData:setPixel(v4, k, 1, 1, 1, v2)
						end
					end
				end
			end
		end

		local img = love.graphics.newImage(imgData)

		img:setFilter("nearest", "nearest")

		if imgData.release then
			pcall(imgData.release, imgData)
		end

		return img
	end)

	if not ok or not res then
		s38 = joined

		return nil
	end

	if s33 then
		pcall(s33.release, s33)
	end

	s33 = res
	s34, s35 = a1, a2
	s36, s37 = a3, glowFalloff
	s38 = nil

	return s33
end

function M.prepareWaveStartResources(ui)
	local v1 = ui and ui.virtual and ui.virtual.W
	local v2 = ui and ui.virtual and ui.virtual.H

	if not v1 or not v2 then
		v1, v2 = love.graphics.getDimensions()
	end

	local v3 = math.max(1, math.floor((tonumber(v1) or 1) + 0.5))
	local v4 = math.max(1, math.floor((tonumber(v2) or 1) + 0.5))
	local absorb = ui and ui.battle and ui.battle.absorb or ui and ui.absorb or {}
	local v5 = (absorb.glowMaxRadiusPx or 15) + 16
	local glowFalloff = math.max(1.5, (absorb.glowFalloff or 1) * 1.55)
	local v6 = fn29(v3, v4)
	local v7 = fn31(v3, v4, v5, glowFalloff)

	fn27()

	if love.graphics.flushBatch then
		love.graphics.flushBatch()
	end

	return v6 ~= nil and v7 ~= nil
end

local s40

local function fn32()
	if s40 then
		return s40
	end

	local v1 = "        extern float u_strength;\n        extern bool u_ts_active;\n        extern vec2 u_ts_center;\n        extern float u_ts_radius;\n        extern float u_ts_softness;\n        vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n            vec4 texel = Texel(tex, tc);\n            // standard luminance weights\n            float gray = dot(texel.rgb, vec3(0.299, 0.587, 0.114));\n            float mask = 1.0;\n            if (u_ts_active) {\n                float dist = distance(sc, u_ts_center);\n                float edge = smoothstep(u_ts_radius, u_ts_radius + u_ts_softness, dist);\n                mask = 1.0 - edge;\n            }\n            vec3 res = mix(texel.rgb, vec3(gray), u_strength * mask);\n            return vec4(res * color.rgb, texel.a * color.a);\n        }\n    "

	s40 = love.graphics.newShader(v1)

	return s40
end

local s41

local function fn33()
	if s41 then
		return s41
	end

	local v1 = "        extern number u_time;\n        extern number u_slowStrength;\n        extern vec3 u_slowColor;\n        extern vec3 u_slowEdgeColor;\n        vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n            vec4 texel = Texel(tex, tc);\n            if (texel.a < 0.01) return vec4(0.0);\n\n            vec3 slowColor = u_slowColor;\n\n            // Pulse the background intensity for breathing effect\n            float pulse = 0.5 + 0.5 * sin(u_time * 2.5);\n\n            // A slow-moving horizontal heavy gravity wave scrolling down the unit (friction)\n            float wave = sin(tc.y * 12.0 + u_time * 2.2);\n            wave = smoothstep(-0.4, 0.4, wave); // high-contrast sluggish bands\n\n            // Mix rich bronze fatigue tint into the unit's color (45% mix for good visibility)\n            vec3 tinted = mix(texel.rgb, slowColor, 0.45 * u_slowStrength * (0.65 + 0.35 * pulse));\n\n            // Heavy dark sluggish bands (darkening/shadowing effect)\n            tinted = mix(tinted, tinted * 0.30, u_slowStrength * 0.60 * wave);\n\n            // Add a subtle glowing friction highlight along the scrolling edge (perfect middle ground!)\n            float edge = sin(tc.y * 12.0 + u_time * 2.2 - 0.22);\n            edge = smoothstep(0.85, 1.0, edge); // thin elegant glow line\n            tinted += u_slowEdgeColor * edge * 0.35 * u_slowStrength;\n\n            return vec4(tinted, texel.a) * color;\n        }\n    "

	s41 = love.graphics.newShader(v1)

	return s41
end

function M.drawSlowDebuffOverlay(img, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10)
	if not img or not a1 then
		return
	end

	local prevShader = love.graphics.getShader()
	local prevBlend, prevAlphaMode = love.graphics.getBlendMode()
	local prevR, prevG, prevB, prevA = love.graphics.getColor()
	local v1 = fn33()

	love.graphics.setBlendMode("alpha", "alphamultiply")
	love.graphics.setShader(v1)
	v1:send("u_time", love.timer.getTime())
	v1:send("u_slowStrength", fn1(tonumber(a9) or 1, 0, 1))

	if a10 ~= "gazer" then
		v1:send("u_slowColor", {
			0.78,
			0.4,
			0.1
		})
		v1:send("u_slowEdgeColor", {
			0.95,
			0.5,
			0.1
		})
	else
		v1:send("u_slowColor", {
			0.95,
			0.62,
			0.05
		})
		v1:send("u_slowEdgeColor", {
			1,
			0.92,
			0.32
		})
	end

	love.graphics.setColor(1, 1, 1, 1)
	love.graphics.draw(img, a1, a2, a3, a4 or 0, a5, a6, a7, a8)
	love.graphics.setShader(prevShader)
	love.graphics.setBlendMode(prevBlend, prevAlphaMode)
	love.graphics.setColor(prevR, prevG, prevB, prevA)
end

local s42

local function fn34()
	if s42 then
		return s42
	end

	local v1 = "        extern number u_time;\n        vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n            vec4 texel = Texel(tex, tc);\n            if (texel.a < 0.01) return vec4(0.0);\n\n            vec3 bindCore = vec3(0.78, 0.34, 1.00);\n            vec3 bindViolet = vec3(0.48, 0.16, 0.92);\n            vec3 bindLight = vec3(0.96, 0.70, 1.00);\n            float pulse = 0.72 + 0.28 * sin(u_time * 6.0);\n\n            float band1 = 1.0 - smoothstep(0.028, 0.070, abs(sin((tc.y + tc.x * 0.22) * 18.0 - u_time * 3.0)));\n            float band2 = 1.0 - smoothstep(0.030, 0.074, abs(sin((tc.y - tc.x * 0.24) * 15.0 + u_time * 2.4)));\n            float cross = max(band1, band2 * 0.75);\n\n            float lock = smoothstep(0.50, 0.92, cross);\n            vec3 tint = mix(texel.rgb, bindViolet, 0.30 * pulse);\n            tint = mix(tint, bindCore, lock * 0.82);\n\n            float edgeLine = smoothstep(0.70, 1.0, cross);\n            tint += bindCore * edgeLine * 0.62 * pulse;\n            tint += bindLight * edgeLine * 0.30;\n\n            return vec4(tint, texel.a) * color;\n        }\n    "

	s42 = love.graphics.newShader(v1)

	return s42
end

local s43

local function fn35()
	if s43 then
		return s43
	end

	local v1 = "        extern number u_time;\n        vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n            vec4 texel = Texel(tex, tc);\n            if (texel.a < 0.05) {\n                discard;\n            }\n\n            float blink = step(0.46, fract(u_time * 14.0));\n            float pulse = 0.26 + blink * 0.54;\n            return vec4(1.0, 1.0, 1.0, texel.a * pulse) * color;\n        }\n    "

	s43 = love.graphics.newShader(v1)

	return s43
end

local s44

local function fn36()
	if s44 ~= nil then
		return s44 or nil
	end

	local v1 = "        extern number u_time;\n        extern number u_strength;\n        extern number u_flash;\n        extern vec4 u_quadRect;\n        extern vec2 u_frameSize;\n\n        float hash(vec2 p) {\n            vec3 p3  = fract(vec3(p.xyx) * 0.1031);\n            p3 += dot(p3, p3.yzx + 33.33);\n            return fract((p3.x + p3.y) * p3.z);\n        }\n\n        vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n            vec4 texel = Texel(tex, tc);\n            if (texel.a < 0.01) {\n                discard;\n            }\n\n            vec2 safeQuadSize = max(u_quadRect.zw, vec2(0.000001));\n            vec2 safeFrameSize = max(u_frameSize, vec2(1.0));\n            vec2 localUV = clamp((tc - u_quadRect.xy) / safeQuadSize, vec2(0.0), vec2(0.999999));\n            vec2 pixel = floor(localUV * safeFrameSize);\n            vec2 onePixel = safeQuadSize / safeFrameSize;\n            vec2 sampleMin = u_quadRect.xy + onePixel * 0.5;\n            vec2 sampleMax = u_quadRect.xy + safeQuadSize - onePixel * 0.5;\n\n            // Detect exact 1-pixel inner silhouette edge\n            float neighborAlpha = 1.0;\n            neighborAlpha = min(neighborAlpha, Texel(tex, clamp(tc + vec2(onePixel.x, 0.0), sampleMin, sampleMax)).a);\n            neighborAlpha = min(neighborAlpha, Texel(tex, clamp(tc - vec2(onePixel.x, 0.0), sampleMin, sampleMax)).a);\n            neighborAlpha = min(neighborAlpha, Texel(tex, clamp(tc + vec2(0.0, onePixel.y), sampleMin, sampleMax)).a);\n            neighborAlpha = min(neighborAlpha, Texel(tex, clamp(tc - vec2(0.0, onePixel.y), sampleMin, sampleMax)).a);\n            float isEdge = step(0.15, texel.a - neighborAlpha);\n\n            vec3 orig = texel.rgb * color.rgb;\n            float luma = dot(orig, vec3(0.299, 0.587, 0.114));\n\n            // Authentic Pixel Color Palette (Golden Yellow & Warm Amber)\n            vec3 darkBronze   = vec3(0.16, 0.09, 0.02);\n            vec3 richAmber    = vec3(0.55, 0.30, 0.05);\n            vec3 goldYellow   = vec3(0.96, 0.70, 0.12);\n            vec3 brightSolar  = vec3(1.00, 0.94, 0.40);\n            vec3 pixelWhite   = vec3(1.00, 1.00, 0.90);\n\n            // 1. 2x2 Bayer Dithering Matrix\n            vec2 ditherPos = mod(pixel, vec2(2.0));\n            float ditherThreshold = 0.50;\n            if (ditherPos.x < 1.0 && ditherPos.y < 1.0) ditherThreshold = 0.25;\n            else if (ditherPos.x >= 1.0 && ditherPos.y < 1.0) ditherThreshold = 0.75;\n            else if (ditherPos.x < 1.0 && ditherPos.y >= 1.0) ditherThreshold = 1.00;\n            else ditherThreshold = 0.50;\n\n            // 2. Discrete 2-Row Pixel Wave Scrolling Downward\n            float stepY = floor(localUV.y * safeFrameSize.y);\n            float waveStep = mod(stepY - floor(u_time * 8.0), 10.0);\n            float isWaveRow = step(waveStep, 1.5);\n\n            // Tone mapping with pixel dithering\n            vec3 ditherColor = (ditherThreshold < (0.60 * u_strength)) ? goldYellow : richAmber;\n            vec3 res = mix(orig, ditherColor, u_strength * 0.45);\n\n            // Wave highlight row\n            res = mix(res, brightSolar, isWaveRow * u_strength * 0.45);\n\n            // 3. Crisp 1px Silhouette Golden Rim\n            float rimBlink = step(0.35, fract(u_time * 3.5 + pixel.y * 0.15));\n            vec3 rimCol = mix(goldYellow, brightSolar, rimBlink);\n            res = mix(res, rimCol, isEdge * u_strength * 0.95);\n\n            // 4. Chunky 1-Pixel Micro Sparkles\n            float starRnd = hash(pixel + vec2(43.17, 89.61));\n            if (starRnd > 0.94) {\n                float starBlink = step(0.40, fract(u_time * 6.0 + starRnd * 10.0));\n                res = mix(res, pixelWhite, starBlink * u_strength * 0.80);\n            }\n\n            // 5. Singularity Impact Flash (u_flash)\n            if (u_flash > 0.001) {\n                vec3 flashCol = mix(brightSolar, pixelWhite, 0.70);\n                res = mix(res, flashCol, u_flash * 0.95);\n            }\n\n            return vec4(clamp(res, 0.0, 1.0), texel.a * color.a);\n        }\n    "
	local ok, res = pcall(love.graphics.newShader, v1)

	s44 = ok and res or false

	return s44 or nil
end

local s45

local function fn37()
	if s45 ~= nil then
		return s45 or nil
	end

	local v1 = "        extern number u_time;\n        extern number u_heat;\n        extern number u_flash;\n        extern number u_dir;\n        extern vec4 u_quadRect;\n        extern vec2 u_frameSize;\n\n        vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n            vec4 texel = Texel(tex, tc);\n            if (texel.a < 0.01) {\n                discard;\n            }\n\n            vec2 safeQuadSize = max(u_quadRect.zw, vec2(0.000001));\n            vec2 safeFrameSize = max(u_frameSize, vec2(1.0));\n            vec2 localUV = clamp((tc - u_quadRect.xy) / safeQuadSize,\n                vec2(0.0), vec2(0.999999));\n            vec2 onePixel = safeQuadSize / safeFrameSize;\n            vec2 sampleMin = u_quadRect.xy + onePixel * 0.5;\n            vec2 sampleMax = u_quadRect.xy + safeQuadSize - onePixel * 0.5;\n\n            // Exact 1-pixel inner silhouette edge\n            float neighborAlpha = 1.0;\n            neighborAlpha = min(neighborAlpha, Texel(tex, clamp(tc + vec2(onePixel.x, 0.0), sampleMin, sampleMax)).a);\n            neighborAlpha = min(neighborAlpha, Texel(tex, clamp(tc - vec2(onePixel.x, 0.0), sampleMin, sampleMax)).a);\n            neighborAlpha = min(neighborAlpha, Texel(tex, clamp(tc + vec2(0.0, onePixel.y), sampleMin, sampleMax)).a);\n            neighborAlpha = min(neighborAlpha, Texel(tex, clamp(tc - vec2(0.0, onePixel.y), sampleMin, sampleMax)).a);\n            float isEdge = step(0.15, texel.a - neighborAlpha);\n\n            vec3 orig = texel.rgb * color.rgb;\n\n            // Shield face edge takes glowing cyan / golden kinetic rim\n            // In texture UVs, localUV.x < 0.3 is the shield area\n            float shieldFactor = smoothstep(0.40, 0.05, localUV.x);\n            vec3 shieldEnergyCol = mix(vec3(0.22, 0.74, 0.97), vec3(1.00, 0.95, 0.60), shieldFactor);\n\n            vec3 res = orig;\n            if (isEdge > 0.5) {\n                res = mix(res, shieldEnergyCol, u_heat * 0.95);\n            }\n\n            // Contact impact whiteout flash\n            if (u_flash > 0.001) {\n                vec3 flashCol = vec3(1.00, 0.98, 0.90);\n                res = mix(res, flashCol, u_flash * 0.95);\n            }\n\n            return vec4(clamp(res, 0.0, 1.0), texel.a * color.a);\n        }\n    "
	local ok, res = pcall(love.graphics.newShader, v1)

	s45 = ok and res or false

	return s45 or nil
end

local s46

local function fn38()
	if s46 then
		return s46
	end

	local v1 = "        extern vec4 u_color;\n        extern float u_grayscale;\n        extern bool u_ts_active;\n        extern vec2 u_ts_center;\n        extern float u_ts_radius;\n        extern float u_ts_softness;\n        vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n            vec4 texel = Texel(tex, tc);\n            vec3 res = u_color.rgb;\n            float mask = 1.0;\n            if (u_ts_active) {\n                float dist = distance(sc, u_ts_center);\n                float edge = smoothstep(u_ts_radius, u_ts_radius + u_ts_softness, dist);\n                mask = 1.0 - edge;\n            }\n            float grayAmt = u_grayscale * mask;\n            if (grayAmt > 0.001) {\n                float gray = dot(res, vec3(0.299, 0.587, 0.114));\n                res = mix(res, vec3(gray), grayAmt);\n            }\n            return vec4(res, texel.a * u_color.a);\n        }\n    "

	s46 = love.graphics.newShader(v1)

	return s46
end

local s47

local function fn39()
	if s47 then
		return s47
	end

	local v1 = "        extern number u_progress;\n        extern number u_facing;\n        extern vec4 u_quadRect;\n        extern vec2 u_frameSize;\n        extern vec3 u_brightStone;\n        extern vec3 u_darkStone;\n        extern vec2 u_verticalBounds;\n\n        float stoneHash(vec2 p) {\n            return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);\n        }\n        float spriteAlpha(Image tex, vec2 uv) {\n            if (uv.x < u_quadRect.x || uv.y < u_quadRect.y ||\n                uv.x >= u_quadRect.x + u_quadRect.z || uv.y >= u_quadRect.y + u_quadRect.w) return 0.0;\n            return Texel(tex, uv).a;\n        }\n        vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n            vec4 texel = Texel(tex, tc);\n            if (texel.a <= 0.0) {\n                discard;\n            }\n\n            vec2 safeQuadSize = max(u_quadRect.zw, vec2(0.000001));\n            vec2 localUV = clamp((tc - u_quadRect.xy) / safeQuadSize, vec2(0.0), vec2(0.999999));\n            vec2 pixel = floor(localUV * max(u_frameSize, vec2(1.0)));\n\n            // Stone spreads upward in small irregular patches, attached to\n            // sprite pixels. The finished mineral surface never crawls/flickers.\n            float progress = clamp(u_progress, 0.0, 1.0);\n            float jitter = (stoneHash(vec2(floor(pixel.x / 3.0), 5.0)) - 0.5) * 2.5;\n            float front = mix(u_verticalBounds.y, u_verticalBounds.x, progress)\n                + jitter * 4.0 * progress * (1.0 - progress);\n            float stoneMask = smoothstep(front - 0.6, front + 0.6, pixel.y + 0.5);\n            if (progress <= 0.0) stoneMask = 0.0;\n            if (progress >= 0.999) stoneMask = 1.0;\n            vec4 original = texel * color;\n            if (stoneMask <= 0.001) return original;\n\n            // Keep faces, clothing folds and equipment readable as carved\n            // relief, instead of replacing the whole figure with two flat tones.\n            float luma = dot(texel.rgb, vec3(0.299, 0.587, 0.114));\n            vec2 texelStep = safeQuadSize / max(u_frameSize, vec2(1.0));\n            float litEdge = 1.0 - spriteAlpha(tex, tc - vec2(texelStep.x * u_facing, 0.0));\n            float topEdge = 1.0 - spriteAlpha(tex, tc - vec2(0.0, texelStep.y));\n            float darkEdge = 1.0 - spriteAlpha(tex, tc + vec2(texelStep.x * u_facing, 0.0));\n            float facet = (stoneHash(floor(pixel / 4.0)) - 0.5) * 0.065;\n            float grain = (stoneHash(pixel) - 0.5) * 0.025;\n            float tone = clamp(0.10 + luma * 0.86 + facet + grain\n                + litEdge * 0.12 + topEdge * 0.10 - darkEdge * 0.08, 0.0, 1.0);\n            vec3 stone = mix(u_darkStone, u_brightStone, tone);\n\n            // Sparse hairline fractures with a faint raised lip. Avoid masking\n            // the darkest authored details (eyes, outlines, armor seams).\n            float vein = mod(pixel.x + floor(pixel.y * 0.5) + floor(pixel.y / 7.0), 17.0);\n            float fractureArea = step(0.46, stoneHash(vec2(floor(pixel.y / 5.0), 9.0)))\n                * smoothstep(0.12, 0.35, luma);\n            stone *= 1.0 - (1.0 - step(1.0, vein)) * fractureArea * 0.23;\n            stone += vec3(0.045, 0.044, 0.037) * (step(1.0, vein) - step(2.0, vein)) * fractureArea;\n            // A muted chalk edge briefly marks the advancing crust, then settles.\n            float settling = (1.0 - smoothstep(0.0, 2.0, abs(pixel.y + 0.5 - front)))\n                * step(0.001, progress) * (1.0 - step(0.999, progress));\n            stone += vec3(0.075, 0.071, 0.055) * settling;\n            // Preserve the source sprite alpha exactly; only RGB is replaced.\n            return vec4(mix(original.rgb, stone, stoneMask), texel.a * color.a);\n        }\n    "

	s47 = love.graphics.newShader(v1)

	return s47
end

function M.drawCaveBasiliskPetrifiedUnit(unit, img, a1, a2, a3, a4, a5, a6, a7, a8, a9)
	local caveBasiliskPetrified = unit and (unit._oathHelmStone or unit._caveBasiliskPetrified)

	if not caveBasiliskPetrified or not img or not a1 then
		return false
	end

	if type(caveBasiliskPetrified) ~= "table" then
		return false
	end

	local v1 = fn39()

	if not v1 then
		return false
	end

	local qx, qy, qw, qh = a1:getViewport()
	local imgW, imgH = img:getDimensions()
	local v2

	if a9 then
		if unit.side == "enemy" and a9.getUnitAssetForEnemy then
			v2 = a9:getUnitAssetForEnemy(unit)
		elseif a9.getUnitAssetForAlly then
			v2 = a9:getUnitAssetForAlly(unit)
		end
	end

	local v3 = 0
	local v4 = qh

	if v2 and v2.image == img and v2.imageData then
		v2._petrifyFrameBounds = v2._petrifyFrameBounds or {}

		local petrifyFrameBounds = v2._petrifyFrameBounds[a1]

		if not petrifyFrameBounds then
			local v5 = qh
			local v6 = -1

			for i = 0, qh - 1 do
				for j = 0, qw - 1 do
					local pxR, pxG, pxB, pxA = v2.imageData:getPixel(qx + j, qy + i)

					if pxA > 0 then
						v5 = math.min(v5, i)
						v6 = math.max(v6, i)

						break
					end
				end
			end

			petrifyFrameBounds = v5 <= v6 and {
				v5,
				v6 + 1
			} or {
				0,
				qh
			}
			v2._petrifyFrameBounds[a1] = petrifyFrameBounds
		end

		v3, v4 = petrifyFrameBounds[1], petrifyFrameBounds[2]
	end

	local riseDuration = math.max(0.01, tonumber(caveBasiliskPetrified.riseDuration) or 1)
	local v7 = math.max(0, math.min(1, (tonumber(caveBasiliskPetrified.t) or 0) / riseDuration))

	love.graphics.push("all")
	love.graphics.setShader(v1)
	v1:send("u_progress", v7)
	v1:send("u_facing", (unit.facing or 1) < 0 and -1 or 1)
	v1:send("u_quadRect", {
		qx / math.max(1, imgW),
		qy / math.max(1, imgH),
		qw / math.max(1, imgW),
		qh / math.max(1, imgH)
	})
	v1:send("u_frameSize", {
		qw,
		qh
	})
	v1:send("u_verticalBounds", {
		v3,
		v4
	})
	v1:send("u_brightStone", {
		0.74,
		0.75,
		0.7
	})
	v1:send("u_darkStone", {
		0.24,
		0.25,
		0.25
	})
	love.graphics.draw(img, a1, a2, a3, a4 or 0, a5, a6, a7 or 0, a8 or 0)
	love.graphics.pop()

	return true
end

local s48

local function fn40()
	if s48 ~= nil then
		return s48 or nil
	end

	local v1 = "        extern number u_time;\n        extern vec4 u_quadRect;\n        extern vec2 u_frameSize;\n\n        vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n            vec4 texel = Texel(tex, tc);\n            if (texel.a <= 0.0) {\n                discard;\n            }\n\n            vec2 safeQuadSize = max(u_quadRect.zw, vec2(0.000001));\n            vec2 safeFrameSize = max(u_frameSize, vec2(1.0));\n            vec2 localUV = clamp(\n                (tc - u_quadRect.xy) / safeQuadSize,\n                vec2(0.0), vec2(0.999999));\n            vec2 pixel = floor(localUV * safeFrameSize);\n            vec2 onePixel = safeQuadSize / safeFrameSize;\n            vec2 sampleMin = u_quadRect.xy + onePixel * 0.5;\n            vec2 sampleMax = u_quadRect.xy + safeQuadSize - onePixel * 0.5;\n\n            float neighborAlpha = 1.0;\n            neighborAlpha = min(neighborAlpha,\n                Texel(tex, clamp(tc + vec2(onePixel.x, 0.0), sampleMin, sampleMax)).a);\n            neighborAlpha = min(neighborAlpha,\n                Texel(tex, clamp(tc - vec2(onePixel.x, 0.0), sampleMin, sampleMax)).a);\n            neighborAlpha = min(neighborAlpha,\n                Texel(tex, clamp(tc + vec2(0.0, onePixel.y), sampleMin, sampleMax)).a);\n            neighborAlpha = min(neighborAlpha,\n                Texel(tex, clamp(tc - vec2(0.0, onePixel.y), sampleMin, sampleMax)).a);\n\n            vec3 original = texel.rgb * color.rgb;\n            float luminance = dot(original, vec3(0.299, 0.587, 0.114));\n            vec3 deepCurse = vec3(0.10, 0.015, 0.16);\n            vec3 curseMid = vec3(0.64, 0.07, 0.48);\n            vec3 curseHighlight = vec3(1.00, 0.62, 0.16);\n            vec3 cursed = mix(deepCurse, curseMid,\n                smoothstep(0.03, 0.52, luminance));\n            cursed = mix(cursed, curseHighlight,\n                smoothstep(0.52, 0.95, luminance));\n\n            // Preserve the source shading underneath a strong hostile palette,\n            // then place a crisp gold rim inside the original opaque pixels.\n            cursed = mix(cursed, original, 0.10);\n            float innerEdge = smoothstep(0.04, 0.72,\n                max(0.0, texel.a - neighborAlpha));\n            cursed = mix(cursed, curseHighlight, innerEdge * 0.78);\n\n            // A restrained moving curse band changes RGB only. Alpha remains\n            // exactly the source sprite alpha, so silhouettes never blur/fade.\n            float band = 0.5 + 0.5 * sin(\n                u_time * 5.0 + pixel.x * 0.42 - pixel.y * 0.31);\n            cursed += vec3(0.10, 0.015, 0.09) * band;\n            return vec4(clamp(cursed, 0.0, 1.0), texel.a * color.a);\n        }\n    "
	local ok, res = pcall(love.graphics.newShader, v1)

	s48 = ok and res or false

	return s48 or nil
end

function M.prepareWastelandPiperResources()
	return fn40() ~= nil
end

function M.drawWastelandPiperCharmedUnit(self, img, a1, a2, a3, a4, a5, a6, a7, a8)
	local tricksterCharm = self and (self._wastelandPiperCharm or self._tricksterCharm)

	if type(tricksterCharm) ~= "table" or not img or not a1 then
		return false
	end

	local v1 = fn40()

	if not v1 then
		return false
	end

	local qx, qy, qw, qh = a1:getViewport()
	local imgW, imgH = img:getDimensions()
	local prevShader = love.graphics.getShader()

	love.graphics.setShader(v1)
	v1:send("u_time", tonumber(tricksterCharm.t) or 0)
	v1:send("u_quadRect", {
		qx / math.max(1, imgW),
		qy / math.max(1, imgH),
		qw / math.max(1, imgW),
		qh / math.max(1, imgH)
	})
	v1:send("u_frameSize", {
		qw,
		qh
	})
	love.graphics.draw(img, a1, a2, a3, a4 or 0, a5, a6, a7 or 0, a8 or 0)
	love.graphics.setShader(prevShader)

	return true
end

local s49

local function fn41()
	if s49 ~= nil then
		return s49 or nil
	end

	local v1 = "        extern number u_time;\n        extern vec4 u_quadRect;\n        extern vec2 u_frameSize;\n\n        vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n            vec4 texel = Texel(tex, tc);\n            if (texel.a <= 0.0) {\n                discard;\n            }\n\n            vec2 safeQuadSize = max(u_quadRect.zw, vec2(0.000001));\n            vec2 safeFrameSize = max(u_frameSize, vec2(1.0));\n            vec2 localUV = clamp(\n                (tc - u_quadRect.xy) / safeQuadSize,\n                vec2(0.0), vec2(0.999999));\n            vec2 pixel = floor(localUV * safeFrameSize);\n            vec2 onePixel = safeQuadSize / safeFrameSize;\n            vec2 sampleMin = u_quadRect.xy + onePixel * 0.5;\n            vec2 sampleMax = u_quadRect.xy + safeQuadSize - onePixel * 0.5;\n\n            float neighborAlpha = 1.0;\n            neighborAlpha = min(neighborAlpha,\n                Texel(tex, clamp(tc + vec2(onePixel.x, 0.0), sampleMin, sampleMax)).a);\n            neighborAlpha = min(neighborAlpha,\n                Texel(tex, clamp(tc - vec2(onePixel.x, 0.0), sampleMin, sampleMax)).a);\n            neighborAlpha = min(neighborAlpha,\n                Texel(tex, clamp(tc + vec2(0.0, onePixel.y), sampleMin, sampleMax)).a);\n            neighborAlpha = min(neighborAlpha,\n                Texel(tex, clamp(tc - vec2(0.0, onePixel.y), sampleMin, sampleMax)).a);\n\n            vec3 original = texel.rgb * color.rgb;\n            vec3 heartPink = vec3(1.00, 0.10, 0.42);\n            vec3 blush = vec3(1.00, 0.82, 0.89);\n\n            // Keep the source palette. Two quick blush pulses cover only the\n            // source sprite's opaque pixels; there is no frame-positioned mask\n            // that could flicker on an isolated head/weapon pixel.\n            float cycle = mod(u_time, 0.72) / 0.72;\n            float firstBeat = 1.0 - smoothstep(0.0, 0.075,\n                abs(cycle - 0.14));\n            float secondBeat = 1.0 - smoothstep(0.0, 0.065,\n                abs(cycle - 0.30));\n            float heartbeat = max(firstBeat, secondBeat * 0.72);\n            vec3 tempted = mix(original, heartPink,\n                0.07 + heartbeat * 0.28);\n            tempted = mix(tempted, blush, heartbeat * 0.14);\n\n            float innerEdge = smoothstep(0.04, 0.72,\n                max(0.0, texel.a - neighborAlpha));\n            tempted = mix(tempted, blush,\n                innerEdge * (0.48 + heartbeat * 0.34));\n            return vec4(clamp(tempted, 0.0, 1.0), texel.a * color.a);\n        }\n    "
	local ok, res = pcall(love.graphics.newShader, v1)

	s49 = ok and res or false

	return s49 or nil
end

function M.prepareSuccubusTemptResources()
	return fn41() ~= nil
end

function M.drawSuccubusTemptedUnit(self, img, a1, a2, a3, a4, a5, a6, a7, a8)
	local succubusCharm = self and self._succubusCharm

	if type(succubusCharm) ~= "table" or not img or not a1 then
		return false
	end

	local v1 = fn41()

	if not v1 then
		return false
	end

	local qx, qy, qw, qh = a1:getViewport()
	local imgW, imgH = img:getDimensions()
	local prevShader = love.graphics.getShader()

	love.graphics.setShader(v1)
	v1:send("u_time", tonumber(succubusCharm.t) or 0)
	v1:send("u_quadRect", {
		qx / math.max(1, imgW),
		qy / math.max(1, imgH),
		qw / math.max(1, imgW),
		qh / math.max(1, imgH)
	})
	v1:send("u_frameSize", {
		qw,
		qh
	})
	love.graphics.draw(img, a1, a2, a3, a4 or 0, a5, a6, a7 or 0, a8 or 0)
	love.graphics.setShader(prevShader)

	return true
end

local s50

local function fn42()
	if s50 then
		return s50
	end

	local v1 = "        extern float u_grayscale;\n        extern bool u_ts_active;\n        extern vec2 u_ts_center;\n        extern float u_ts_radius;\n        extern float u_ts_softness;\n        vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n            vec4 texel = Texel(tex, tc);\n            // Shift red-heavy palette to a natural blue-cyan fire palette\n            float luma = (texel.r + texel.g + texel.b) / 3.0;\n            vec3 blueFire = vec3(texel.g * 0.4, texel.g * 0.8 + texel.r * 0.2, texel.r * 1.0 + texel.b);\n            vec3 res = blueFire * color.rgb;\n            float mask = 1.0;\n            if (u_ts_active) {\n                float dist = distance(sc, u_ts_center);\n                float edge = smoothstep(u_ts_radius, u_ts_radius + u_ts_softness, dist);\n                mask = 1.0 - edge;\n            }\n            float grayAmt = u_grayscale * mask;\n            if (grayAmt > 0.001) {\n                float gray = dot(res, vec3(0.299, 0.587, 0.114));\n                res = mix(res, vec3(gray), grayAmt);\n            }\n            return vec4(res, texel.a * color.a);\n        }\n    "

	s50 = love.graphics.newShader(v1)

	return s50
end

local s51

local function fn43()
	if s51 then
		return s51
	end

	local v1 = "        extern vec3 u_srcClothesH;\n        extern vec3 u_srcClothes;\n        extern vec3 u_srcShadow;\n        extern vec3 u_dstClothesH;\n        extern vec3 u_dstClothes;\n        extern vec3 u_dstShadow;\n        extern bool u_swapClothesH;\n\n        extern vec3 u_srcCloakH;\n        extern vec3 u_srcCloakC;\n        extern vec3 u_dstCloakH;\n        extern vec3 u_dstCloakC;\n        extern bool u_swapCloak;\n\n        extern vec3 u_srcSkinH;\n        extern vec3 u_srcSkinC;\n        extern vec3 u_dstSkinH;\n        extern vec3 u_dstSkinC;\n        extern bool u_swapSkin;\n\n        extern vec3 u_srcIronH;\n        extern vec3 u_srcIronC;\n        extern vec3 u_srcIronS;\n        extern vec3 u_dstIronH;\n        extern vec3 u_dstIronC;\n        extern vec3 u_dstIronS;\n        extern bool u_swapIron;\n\n        extern float u_tolerance;\n\n        // Judgement Tint Uniforms\n        extern bool u_judgementActive;\n        extern float u_strength;\n        extern float u_weight;\n        extern float u_targetHue;\n        extern float u_hueBlend;\n        extern float u_satGain;\n        extern float u_highlightPreserve;\n        extern float u_greenGuard;\n        extern float u_redBias;\n        extern vec3 u_fogColor;\n        extern float u_fogAmt;\n        extern float u_desat;\n\n        // Poison Tint\n        extern float u_poisonStrength;\n\n        // Chill Tint\n        extern float u_chillStrength;\n\n        // Time Stop Grayscale\n        extern float u_grayscale;\n        extern bool u_ts_active;\n        extern vec2 u_ts_center;\n        extern float u_ts_radius;\n        extern float u_ts_softness;\n\n        vec3 rgb2hsv(vec3 c){\n            float maxc = max(c.r, max(c.g, c.b));\n            float minc = min(c.r, min(c.g, c.b));\n            float delta = maxc - minc;\n            float h = 0.0;\n            if (delta > 1e-5){\n                if (maxc == c.r){ h = mod((c.g - c.b) / delta, 6.0); }\n                else if (maxc == c.g){ h = ((c.b - c.r) / delta) + 2.0; }\n                else { h = ((c.r - c.g) / delta) + 4.0; }\n                h /= 6.0;\n                if (h < 0.0) h += 1.0;\n            }\n            float s = (maxc <= 0.0) ? 0.0 : (delta / maxc);\n            float v = maxc;\n            return vec3(h,s,v);\n        }\n        vec3 hsv2rgb(vec3 h){\n            float H = h.x * 6.0;\n            float C = h.z * h.y;\n            float X = C * (1.0 - abs(mod(H,2.0)-1.0));\n            vec3 rgb = vec3(0.0);\n            if (0.0 <= H && H < 1.0) rgb = vec3(C,X,0.0);\n            else if (1.0 <= H && H < 2.0) rgb = vec3(X,C,0.0);\n            else if (2.0 <= H && H < 3.0) rgb = vec3(0.0,C,X);\n            else if (3.0 <= H && H < 4.0) rgb = vec3(0.0,X,C);\n            else if (4.0 <= H && H < 5.0) rgb = vec3(X,0.0,C);\n            else if (5.0 <= H && H < 6.0) rgb = vec3(C,0.0,X);\n            float m = h.z - C;\n            return rgb + m;\n        }\n\n        vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n            vec4 texel = Texel(tex, tc);\n            if (texel.a < 0.01) return vec4(0.0);\n\n            vec3 rgb = texel.rgb;\n            vec3 finalRGB = rgb;\n\n            // 1. Apply Color Swap\n            if (u_swapClothesH && distance(rgb, u_srcClothesH) < u_tolerance) {\n                finalRGB = u_dstClothesH;\n            } else if (distance(rgb, u_srcClothes) < u_tolerance) {\n                finalRGB = u_dstClothes;\n            } else if (distance(rgb, u_srcShadow) < u_tolerance) {\n                finalRGB = u_dstShadow;\n            } else if (u_swapCloak && distance(rgb, u_srcCloakH) < u_tolerance) {\n                finalRGB = u_dstCloakH;\n            } else if (u_swapCloak && distance(rgb, u_srcCloakC) < u_tolerance) {\n                finalRGB = u_dstCloakC;\n            } else if (u_swapSkin && distance(rgb, u_srcSkinH) < u_tolerance) {\n                finalRGB = u_dstSkinH;\n            } else if (u_swapSkin && distance(rgb, u_srcSkinC) < u_tolerance) {\n                finalRGB = u_dstSkinC;\n            } else if (u_swapIron && distance(rgb, u_srcIronH) < u_tolerance) {\n                finalRGB = u_dstIronH;\n            } else if (u_swapIron && distance(rgb, u_srcIronC) < u_tolerance) {\n                finalRGB = u_dstIronC;\n            } else if (u_swapIron && distance(rgb, u_srcIronS) < u_tolerance) {\n                finalRGB = u_dstIronS;\n            }\n\n            // 2. Apply Judgement Tint if active\n            if (u_judgementActive) {\n                float strength = u_strength * u_weight;\n                if (strength > 0.0001) {\n                    vec3 hsv = rgb2hsv(finalRGB);\n                    float greenness = clamp(finalRGB.g - max(finalRGB.r, finalRGB.b), 0.0, 1.0);\n                    float guard = mix(1.0, 1.0 - u_greenGuard, greenness);\n                    float hueDiff = u_targetHue - hsv.x;\n                    if (hueDiff > 0.5) hueDiff -= 1.0; else if (hueDiff < -0.5) hueDiff += 1.0;\n                    hsv.x += hueDiff * u_hueBlend * strength * guard;\n                    if (hsv.x < 0.0) hsv.x += 1.0; else if (hsv.x > 1.0) hsv.x -= 1.0;\n                    float diff = u_targetHue - hsv.x;\n                    if (diff > 0.5) diff -= 1.0; else if (diff < -0.5) diff += 1.0;\n                    float ad = abs(diff);\n                    float k = smoothstep(0.12, 0.38, ad);\n                    float desatAmt = u_desat * strength * k;\n                    hsv.y = clamp(hsv.y + u_satGain * strength - desatAmt, 0.0, 1.0);\n                    float preserve = smoothstep(0.0, 1.0, hsv.z);\n                    float lift = 0.03 * strength * (1.0 - preserve * u_highlightPreserve);\n                    hsv.z = clamp(mix(hsv.z, 0.6, lift), 0.0, 1.0);\n                    finalRGB = hsv2rgb(hsv);\n                    float lumaOut = dot(finalRGB, vec3(0.299, 0.587, 0.114));\n                    float redLift = u_redBias * strength * smoothstep(0.15, 0.85, 1.0 - lumaOut);\n                    finalRGB.r = clamp(finalRGB.r + redLift, 0.0, 1.0);\n                    finalRGB = mix(finalRGB, u_fogColor, u_fogAmt * strength);\n                    finalRGB = mix(finalRGB, finalRGB, 0.06 * strength); // detailMix\n                }\n            }\n\n            // 3. Apply Poison Tint (Sickly Muddy Green)\n            if (u_poisonStrength > 0.001) {\n                vec3 sicklyGreen = vec3(0.22, 0.42, 0.08);\n                vec3 multiplied = finalRGB * sicklyGreen * 1.5;\n                finalRGB = mix(finalRGB, multiplied, u_poisonStrength * 0.85);\n                finalRGB.g += u_poisonStrength * 0.06 * (1.0 - u_poisonStrength * 0.5);\n            }\n\n            // 4. Apply Chill Tint (Blue Filter)\n            if (u_chillStrength > 0.001) {\n                vec3 chillColor = vec3(0.1, 0.35, 1.0);\n                vec3 tinted = finalRGB * chillColor * 2.1;\n                finalRGB = mix(finalRGB, tinted, u_chillStrength * 0.7);\n            }\n\n            // 5. Apply Time Stop Grayscale\n            float tsMask = 1.0;\n            if (u_ts_active) {\n                float dist = distance(sc, u_ts_center);\n                float edge = smoothstep(u_ts_radius, u_ts_radius + u_ts_softness, dist);\n                tsMask = 1.0 - edge;\n            }\n            float grayAmt = u_grayscale * tsMask;\n            if (grayAmt > 0.001) {\n                float gray = dot(finalRGB, vec3(0.299, 0.587, 0.114));\n                finalRGB = mix(finalRGB, vec3(gray), grayAmt);\n            }\n\n            return vec4(finalRGB, texel.a) * color;\n        }\n    "

	s51 = love.graphics.newShader(v1)

	return s51
end

local s52 = {
	normal = {
		clothesH = {
			0.718,
			0.604,
			0.51
		},
		clothes = {
			0.545,
			0.416,
			0.31
		},
		shadow = {
			0.373,
			0.275,
			0.2
		}
	},
	advanced = {
		clothesH = {
			0.588,
			0.89,
			0.639
		},
		clothes = {
			0.373,
			0.682,
			0.424
		},
		shadow = {
			0.247,
			0.49,
			0.298
		}
	},
	rare = {
		clothesH = {
			0.596,
			0.847,
			0.973
		},
		clothes = {
			0.376,
			0.596,
			0.91
		},
		shadow = {
			0.251,
			0.345,
			0.753
		}
	},
	legendary = {
		clothesH = {
			0.49,
			0.459,
			0.427
		},
		clothes = {
			0.227,
			0.227,
			0.251
		},
		shadow = {
			0.137,
			0.137,
			0.165
		},
		cloakH = {
			0.416,
			0.31,
			0.451
		},
		cloak = {
			0.275,
			0.192,
			0.302
		},
		ironHighlight = {
			1,
			0.945,
			0.702
		},
		ironColor = {
			0.886,
			0.784,
			0.435
		},
		ironShadow = {
			0.624,
			0.494,
			0.184
		}
	},
	prism = {
		clothesH = {
			1,
			1,
			1
		},
		clothes = {
			0.918,
			0.902,
			0.855
		},
		shadow = {
			0.812,
			0.784,
			0.722
		},
		cloakH = {
			0.902,
			0.878,
			0.949
		},
		cloak = {
			0.722,
			0.69,
			0.839
		},
		ironHighlight = {
			1,
			0.945,
			0.702
		},
		ironColor = {
			0.886,
			0.784,
			0.435
		},
		ironShadow = {
			0.624,
			0.494,
			0.184
		}
	}
}
local s53

local function fn44()
	if s53 ~= nil then
		return s53 or nil
	end

	local v1 = "    extern number u_time;\n    extern number u_alpha;\n    extern vec2   u_dir;\n    extern number u_cycle;\n    extern number u_scale;\n    extern number u_grainScale;\n    extern number u_grainAmp;\n    extern number u_filmFreq;\n    extern number u_filmAmp;\n    extern number u_specular;\n    extern number u_fresnelPow;\n    extern vec4   u_frameUV;\n    extern number u_colorGain;\n    extern number u_saturation;\n    extern number u_mixBP;\n\n    vec3 palette(float x, vec3 a, vec3 b, vec3 c, vec3 d){\n      return a + b * cos(6.28318 * (c * x + d));\n    }\n\n    float hash(vec2 p){\n      return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);\n    }\n\n    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc){\n      vec4 base = Texel(tex, tc) * color;\n      if (base.a <= 0.001) return vec4(0.0);\n      float alpha = clamp(u_alpha, 0.0, 1.0) * base.a;\n      if (alpha <= 0.0) return vec4(0.0);\n\n      vec2 dir = u_dir;\n      if (length(dir) < 0.001) dir = vec2(0.94, 0.34);\n      else dir = normalize(dir);\n      vec2 ortho = vec2(-dir.y, dir.x);\n\n      vec2 tcL = tc;\n      if (u_frameUV.z > 0.0 && u_frameUV.w > 0.0){\n        tcL = (tc - u_frameUV.xy) / u_frameUV.zw;\n        tcL = clamp(tcL, 0.0, 1.0);\n      }\n      float u = dot(tcL, dir) * u_scale + (u_time / max(u_cycle, 0.001));\n      float v = dot(tcL, ortho) * u_scale;\n\n      float grainLine = abs(sin(dot(tcL, ortho) * u_grainScale));\n      float grainNoise = hash(tcL * 97.0 + vec2(13.3,7.7));\n      float grain = mix(grainLine, grainNoise, 0.25);\n\n      float film = u_filmAmp * (0.5 + 0.5 * sin(6.28318 * (u * u_filmFreq + grainNoise * 0.15)));\n\n      float x = u + film;\n      vec3 colBP = palette(x,\n        vec3(0.55, 0.50, 0.58),\n        vec3(0.25, 0.20, 0.28),\n        vec3(1.00, 1.00, 1.00),\n        vec3(0.10, 0.43, 0.78)\n      );\n      vec3 colWide = palette(u,\n        vec3(0.52), vec3(0.12), vec3(1.0), vec3(0.00, 0.33, 0.66)\n      );\n      vec3 foil = mix(colWide, colBP, clamp(u_mixBP, 0.0, 1.0));\n\n      float band = 0.5 + 0.5 * sin(6.28318 * (u * 0.05 + v * 0.03));\n      float fres = pow(0.5 + 0.5 * sin(6.28318 * v * 0.10), max(1.0, u_fresnelPow));\n      float spec = u_specular * band * (0.2 + 0.8 * fres) * 0.15;\n\n      float grainMul = 1.0 + u_grainAmp * (grain * 0.15 - 0.03);\n      vec3 outRGB = foil * grainMul + spec;\n\n      float diag = tcL.x + tcL.y;\n      float sweepPos = fract(u_time / max(u_cycle, 0.001)) * 2.0;\n      float d = abs(diag - sweepPos);\n      d = min(d, abs(diag - (sweepPos + 2.0)));\n      d = min(d, abs(diag - (sweepPos - 2.0)));\n      float width = 0.22;\n      float sweep = 1.0 - smoothstep(0.0, width, d);\n      sweep = sweep * sweep;\n      float hue = diag * 0.35 + (u_time / max(u_cycle, 0.001)) * 0.9;\n      vec3 sweepCol = 0.5 + 0.5 * vec3(\n        cos(6.28318 * (hue + 0.00)),\n        cos(6.28318 * (hue + 0.33)),\n        cos(6.28318 * (hue + 0.66))\n      );\n      sweepCol = mix(sweepCol, vec3(1.0), 0.78);\n      sweepCol = clamp(sweepCol * 1.45, 0.0, 1.0);\n      float sweepGain = 1.35;\n      float w = clamp((0.45 - alpha) / 0.30, 0.0, 1.0);\n      float sweepAlphaBoost = mix(1.0, 1.0 / max(alpha, 0.030), w);\n      outRGB += sweepCol * sweep * sweepGain * sweepAlphaBoost * 1.60;\n      float Y = dot(outRGB, vec3(0.2126, 0.7152, 0.0722));\n      outRGB = mix(vec3(Y), outRGB, max(0.0, u_saturation));\n      outRGB *= max(0.0, u_colorGain);\n      return vec4(outRGB, alpha);\n    }\n  "
	local ok, res = pcall(love.graphics.newShader, v1)

	if ok and res then
		s53 = res

		return s53
	end

	local v2 = "    extern number u_time;\n    extern number u_alpha;\n    extern vec2   u_dir;\n    extern number u_cycle;\n    extern number u_scale;\n    extern number u_grainScale;\n    extern number u_grainAmp;\n    extern number u_filmFreq;\n    extern number u_filmAmp;\n    extern number u_specular;\n    extern number u_fresnelPow;\n    extern vec4   u_frameUV;\n    extern number u_colorGain;\n    extern number u_saturation;\n    extern number u_mixBP;\n\n    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n      float keepAlive = u_time + u_alpha + u_dir.x + u_dir.y\n        + u_cycle + u_scale + u_grainScale + u_grainAmp\n        + u_filmFreq + u_filmAmp + u_specular + u_fresnelPow\n        + dot(u_frameUV, vec4(1.0)) + u_colorGain + u_saturation\n        + u_mixBP;\n      if (keepAlive < -1.0e20) return color * Texel(tex, tc);\n      return vec4(0.0);\n    }\n  "
	local ok2, res2 = pcall(love.graphics.newShader, v2)

	s53 = ok2 and res2 or false

	return s53 or nil
end

local s54

local function fn45()
	if s54 then
		return s54
	end

	local v1 = "    extern number u_time;\n    extern number u_alpha;\n    extern number u_cycle;\n    extern vec4   u_frameUV; // {minU,minV,sizeU,sizeV}\n    extern vec3   u_tint;    // legendary highlight color\n    extern number u_width;   // band thickness (in frame-local UV)\n    extern number u_gain;    // overall strength\n\n    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc){\n      vec4 base = Texel(tex, tc) * color;\n      if (base.a <= 0.001) return vec4(0.0);\n      float a = clamp(u_alpha, 0.0, 1.0) * base.a;\n      if (a <= 0.0) return vec4(0.0);\n\n      // Local sprite-space UV (0..1 inside the current frame)\n      vec2 tcL = tc;\n      if (u_frameUV.z > 0.0 && u_frameUV.w > 0.0){\n        tcL = (tc - u_frameUV.xy) / u_frameUV.zw;\n        tcL = clamp(tcL, 0.0, 1.0);\n      }\n\n      float diag = tcL.x + tcL.y; // 0..2\n      float sweepPos = fract(u_time / max(u_cycle, 0.001)) * 2.0;\n      float d = abs(diag - sweepPos);\n      d = min(d, abs(diag - (sweepPos + 2.0)));\n      d = min(d, abs(diag - (sweepPos - 2.0)));\n      float width = max(0.001, u_width);\n      float sweep = 1.0 - smoothstep(0.0, width, d);\n      sweep = sweep * sweep;\n\n      // Match prism sweep behavior under ('add','alphamultiply'):\n      // - RGB carries the highlight; alpha stays as the overlay alpha.\n      // - Let alphamultiply handle premultiplication.\n      float gain = max(0.0, u_gain);\n      vec3 outRGB = u_tint * (sweep * gain);\n      return vec4(outRGB, a);\n    }\n  "

	s54 = love.graphics.newShader(v1)

	return s54
end

local s55

local function fn46()
	if s55 ~= nil then
		return s55 or nil
	end

	local v1 = "    extern number u_time;\n    extern number u_alpha;\n    extern vec2   u_dir;\n    extern number u_cycle;\n    extern number u_scale;\n    extern number u_grainScale;\n    extern number u_grainAmp;\n    extern number u_filmFreq;\n    extern number u_filmAmp;\n    extern number u_specular;\n    extern number u_fresnelPow;\n    extern vec4   u_frameUV;\n    extern number u_colorGain;\n    extern number u_saturation;\n    extern number u_mixBP;\n    extern number u_pulseAmp;\n    extern number u_pulseHz;\n    extern number u_pulseSharpness;\n    extern number u_pulseMin;\n\n    vec3 palette(float x, vec3 a, vec3 b, vec3 c, vec3 d){\n      return a + b * cos(6.28318 * (c * x + d));\n    }\n\n    float hash(vec2 p){\n      return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);\n    }\n\n    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc){\n      vec4 base = Texel(tex, tc) * color;\n      if (base.a <= 0.001) return vec4(0.0);\n      float alpha = clamp(u_alpha, 0.0, 1.0) * base.a;\n      if (alpha <= 0.0) return vec4(0.0);\n\n      // Pulse multiplier for the base foil only.\n      // IMPORTANT: do NOT pulse the output alpha under ('add','alphamultiply'),\n      // because that would also scale the diagonal sweep (user requested sweep stays stable).\n      float pulseMul = 1.0;\n      float hz = max(0.0, u_pulseHz);\n      float amp = clamp(u_pulseAmp, 0.0, 1.0);\n      if (hz > 0.0 && amp > 0.0) {\n        float s = 0.5 + 0.5 * sin(6.28318 * (u_time * hz));\n        float sharp = max(0.5, u_pulseSharpness);\n        float shaped = pow(s, sharp);\n        float minMul = clamp(u_pulseMin, 0.0, 1.0);\n        pulseMul = mix(minMul, 1.0 + amp, shaped);\n      }\n\n      vec2 dir = u_dir;\n      if (length(dir) < 0.001) dir = vec2(0.94, 0.34);\n      else dir = normalize(dir);\n      vec2 ortho = vec2(-dir.y, dir.x);\n\n      vec2 tcL = tc;\n      if (u_frameUV.z > 0.0 && u_frameUV.w > 0.0){\n        tcL = (tc - u_frameUV.xy) / u_frameUV.zw;\n        tcL = clamp(tcL, 0.0, 1.0);\n      }\n\n      float u = dot(tcL, dir) * u_scale + (u_time / max(u_cycle, 0.001));\n      float v = dot(tcL, ortho) * u_scale;\n\n      float grainLine = abs(sin(dot(tcL, ortho) * u_grainScale));\n      float grainNoise = hash(tcL * 97.0 + vec2(13.3,7.7));\n      float grain = mix(grainLine, grainNoise, 0.25);\n\n      float film = u_filmAmp * (0.5 + 0.5 * sin(6.28318 * (u * u_filmFreq + grainNoise * 0.15)));\n      float x = u + film;\n\n      // Warm metallic foil palettes (gold -> amber). u_mixBP biases towards the brighter/yellower set.\n      float tWarm = 0.5 + 0.5 * sin(6.28318 * ((u_time / max(u_cycle, 0.001)) * 0.55 + v * 0.22));\n      float warmBias = clamp(u_mixBP + (tWarm - 0.5) * 0.48, 0.0, 1.0);\n      float xWarm = x + (tWarm - 0.5) * 0.35;\n      float uWarm = u + (tWarm - 0.5) * 0.22;\n      vec3 colAmber = palette(xWarm,\n        vec3(0.72, 0.46, 0.16),\n        vec3(0.20, 0.16, 0.10),\n        vec3(1.00, 1.00, 1.00),\n        vec3(0.05, 0.08, 0.12)\n      );\n      vec3 colGold = palette(uWarm,\n        vec3(0.80, 0.62, 0.22),\n        vec3(0.18, 0.12, 0.06),\n        vec3(1.00, 1.00, 1.00),\n        vec3(0.00, 0.04, 0.08)\n      );\n      vec3 foil = mix(colAmber, colGold, warmBias);\n\n      float band = 0.5 + 0.5 * sin(6.28318 * (u * 0.05 + v * 0.03));\n      float fres = pow(0.5 + 0.5 * sin(6.28318 * v * 0.10), max(1.0, u_fresnelPow));\n      float spec = u_specular * band * (0.2 + 0.8 * fres) * 0.10;\n\n      float grainMul = 1.0 + u_grainAmp * (grain * 0.15 - 0.03);\n      vec3 baseRGB = (foil * grainMul + spec) * pulseMul;\n\n      // Diagonal highlight sweep, warm-only.\n      float diag = tcL.x + tcL.y;\n      float sweepPos = fract(u_time / max(u_cycle, 0.001)) * 2.0;\n      float d = abs(diag - sweepPos);\n      d = min(d, abs(diag - (sweepPos + 2.0)));\n      d = min(d, abs(diag - (sweepPos - 2.0)));\n      float width = 0.22;\n      float sweep = 1.0 - smoothstep(0.0, width, d);\n      sweep = sweep * sweep;\n      float hue = diag * 0.35 + (u_time / max(u_cycle, 0.001)) * 0.9;\n      float k = 0.5 + 0.5 * cos(6.28318 * hue);\n      float k2 = clamp(k * 0.75 + tWarm * 0.25, 0.0, 1.0);\n      vec3 sweepCol = mix(vec3(1.0, 0.82, 0.34), vec3(1.0, 0.98, 0.68), k2);\n      // Brighter sweep coloration (keep warm tone but significantly more readable)\n      float whiteLift = 0.78 + 0.18 * tWarm;\n      sweepCol = mix(sweepCol, vec3(1.0), clamp(whiteLift, 0.0, 0.98));\n      sweepCol = clamp(sweepCol * 1.45, 0.0, 1.0);\n      float sweepGain = 1.35;\n      // Under ('add','alphamultiply') the source RGB is multiplied by alpha.\n      // Compensate so the sweep stays visible even when overlay alpha is low.\n      // Make the sweep less transparent: compensate more aggressively only when alpha is low.\n      float w = clamp((0.45 - alpha) / 0.30, 0.0, 1.0);\n      float sweepAlphaBoost = mix(1.0, 1.0 / max(alpha, 0.030), w);\n      vec3 sweepRGB = sweepCol * sweep * sweepGain * sweepAlphaBoost * 1.60;\n\n      // Apply color controls/dimming to the base foil, but keep the sweep independent\n      // so it doesn't get washed out by finalMul/pulse tuning.\n      float Y = dot(baseRGB, vec3(0.2126, 0.7152, 0.0722));\n      baseRGB = mix(vec3(Y), baseRGB, max(0.0, u_saturation));\n      baseRGB *= max(0.0, u_colorGain);\n      baseRGB *= 0.82;\n\n      // Desaturate sweep as well if u_saturation is 0 (Time Stop case)\n      float sY = dot(sweepRGB, vec3(0.2126, 0.7152, 0.0722));\n      sweepRGB = mix(vec3(sY), sweepRGB, max(0.0, u_saturation));\n\n      vec3 outRGB = baseRGB + sweepRGB;\n      return vec4(outRGB, alpha);\n    }\n  "
	local ok, res = pcall(love.graphics.newShader, v1)

	s55 = ok and res or false

	return s55 or nil
end

local s56

local function fn47()
	if s56 ~= nil then
		return s56 or nil
	end

	local v1 = "    extern number u_time;\n    extern number u_alpha;\n    extern vec2   u_dir;\n    extern number u_cycle;\n    extern number u_scale;\n    extern number u_grainScale;\n    extern number u_grainAmp;\n    extern number u_filmFreq;\n    extern number u_filmAmp;\n    extern number u_specular;\n    extern number u_fresnelPow;\n    extern vec4   u_frameUV;\n    extern number u_colorGain;\n    extern number u_saturation;\n    extern number u_pulseAmp;\n    extern number u_pulseHz;\n    extern number u_pulseSharpness;\n    extern number u_pulseMin;\n    extern number u_sweepEnable;\n    extern vec3   u_tintLo;\n    extern vec3   u_tintHi;\n    extern vec3   u_sweepLo;\n    extern vec3   u_sweepHi;\n\n    float hash(vec2 p){\n      return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);\n    }\n\n    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc){\n      vec4 base = Texel(tex, tc) * color;\n      if (base.a <= 0.001) return vec4(0.0);\n      float alpha = clamp(u_alpha, 0.0, 1.0) * base.a;\n      if (alpha <= 0.0) return vec4(0.0);\n\n      // Pulse multiplier for the base foil only (sweep must stay stable).\n      float pulseMul = 1.0;\n      float hz = max(0.0, u_pulseHz);\n      float amp = clamp(u_pulseAmp, 0.0, 1.0);\n      if (hz > 0.0 && amp > 0.0) {\n        float s = 0.5 + 0.5 * sin(6.28318 * (u_time * hz));\n        float sharp = max(0.5, u_pulseSharpness);\n        float shaped = pow(s, sharp);\n        float minMul = clamp(u_pulseMin, 0.0, 1.0);\n        pulseMul = mix(minMul, 1.0 + amp, shaped);\n      }\n\n      vec2 dir = u_dir;\n      if (length(dir) < 0.001) dir = vec2(0.94, 0.34);\n      else dir = normalize(dir);\n      vec2 ortho = vec2(-dir.y, dir.x);\n\n      // Frame-local UV (stable in spritesheets)\n      vec2 tcL = tc;\n      if (u_frameUV.z > 0.0 && u_frameUV.w > 0.0){\n        tcL = (tc - u_frameUV.xy) / u_frameUV.zw;\n        tcL = clamp(tcL, 0.0, 1.0);\n      }\n\n      float u = dot(tcL, dir) * u_scale + (u_time / max(u_cycle, 0.001));\n      float v = dot(tcL, ortho) * u_scale;\n\n      float grainLine = abs(sin(dot(tcL, ortho) * u_grainScale));\n      float grainNoise = hash(tcL * 97.0 + vec2(13.3,7.7));\n      float grain = mix(grainLine, grainNoise, 0.25);\n\n      float film = u_filmAmp * (0.5 + 0.5 * sin(6.28318 * (u * u_filmFreq + grainNoise * 0.15)));\n      float x = u + film;\n\n      // Subtle per-grade hue drift between two tints.\n      float t = 0.5 + 0.5 * sin(6.28318 * (x * 0.08 + v * 0.03));\n      vec3 foil = mix(u_tintLo, u_tintHi, t);\n\n      float band = 0.5 + 0.5 * sin(6.28318 * (u * 0.05 + v * 0.03));\n      float fres = pow(0.5 + 0.5 * sin(6.28318 * v * 0.10), max(1.0, u_fresnelPow));\n      float spec = u_specular * band * (0.2 + 0.8 * fres) * 0.10;\n\n      float grainMul = 1.0 + u_grainAmp * (grain * 0.15 - 0.03);\n      vec3 baseRGB = (foil * grainMul + spec) * pulseMul;\n\n      // Diagonal highlight sweep (match legendary visibility)\n      float tSweep = 0.5 + 0.5 * sin(6.28318 * ((u_time / max(u_cycle, 0.001)) * 0.55 + v * 0.22));\n      float diag = tcL.x + tcL.y;\n      float sweepPos = fract(u_time / max(u_cycle, 0.001)) * 2.0;\n      float d = abs(diag - sweepPos);\n      d = min(d, abs(diag - (sweepPos + 2.0)));\n      d = min(d, abs(diag - (sweepPos - 2.0)));\n      float width = 0.22;\n      float sweep = 1.0 - smoothstep(0.0, width, d);\n      sweep = sweep * sweep;\n\n      float hue = diag * 0.35 + (u_time / max(u_cycle, 0.001)) * 0.9;\n      float k = 0.5 + 0.5 * cos(6.28318 * hue);\n      float k2 = clamp(k * 0.75 + tSweep * 0.25, 0.0, 1.0);\n      vec3 sweepCol = mix(u_sweepLo, u_sweepHi, k2);\n      float whiteLift = 0.78 + 0.18 * tSweep;\n      sweepCol = mix(sweepCol, vec3(1.0), clamp(whiteLift, 0.0, 0.98));\n      sweepCol = clamp(sweepCol * 1.45, 0.0, 1.0);\n\n      float sweepGain = 1.35;\n      float w = clamp((0.45 - alpha) / 0.30, 0.0, 1.0);\n      float sweepAlphaBoost = mix(1.0, 1.0 / max(alpha, 0.030), w);\n      vec3 sweepRGB = sweepCol * sweep * sweepGain * sweepAlphaBoost * 1.60;\n      sweepRGB *= clamp(u_sweepEnable, 0.0, 1.0);\n\n      // Apply color controls to base only; keep sweep independent.\n      float Y = dot(baseRGB, vec3(0.2126, 0.7152, 0.0722));\n      baseRGB = mix(vec3(Y), baseRGB, max(0.0, u_saturation));\n      baseRGB *= max(0.0, u_colorGain);\n      baseRGB *= 0.82;\n\n      // Desaturate sweep as well if u_saturation is 0 (Time Stop case)\n      float sY = dot(sweepRGB, vec3(0.2126, 0.7152, 0.0722));\n      sweepRGB = mix(vec3(sY), sweepRGB, max(0.0, u_saturation));\n\n      vec3 outRGB = baseRGB + sweepRGB;\n      return vec4(outRGB, alpha);\n    }\n  "
	local ok, res = pcall(love.graphics.newShader, v1)

	s56 = ok and res or false

	return s56 or nil
end

local s57

local function fn48()
	if s57 ~= nil then
		return s57 or nil
	end

	local v1 = "    extern vec2  texelStep;    // 1 screen pixel in texture coords\n    extern float threshold;    // alpha threshold for silhouette\n    extern float radiusPx;     // blur radius\n    extern vec4  u_frameUV;    // minU, minV, sizeU, sizeV\n    extern float u_time;       // seconds\n    extern float u_alpha;      // overall glow strength\n    extern vec2  u_dir;        // drift direction\n    extern float u_cycle;      // seconds per cycle\n    extern float u_scale;      // spatial scale\n    extern float u_colorGain;  // overall color gain\n    extern float u_saturation; // saturation multiplier\n    extern float u_mixBP;      // bias towards blue-purple palette\n\n    vec3 palette(float x, vec3 a, vec3 b, vec3 c, vec3 d){\n      return a + b * cos(6.28318 * (c * x + d));\n    }\n\n    float sampleA(Image tex, vec2 tc) {\n      vec2 uvMin = u_frameUV.xy;\n      vec2 uvMax = u_frameUV.xy + u_frameUV.zw;\n      vec2 pad = texelStep * 0.5;\n      vec2 c = clamp(tc, uvMin + pad, uvMax - pad);\n      return Texel(tex, c).a;\n    }\n\n    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n      float a0 = sampleA(tex, tc);\n      if (a0 > threshold) return vec4(0.0); // draw only outside silhouette\n\n      float total = 0.0;\n      float totalWeight = 0.0;\n\n      // Keep both loop bounds compile-time constants. Some older Intel/AMD\n      // GLSL drivers miscompile the former float loops with a computed step,\n      // which can corrupt the promotion frame or reset the graphics context.\n      // Two staggered 8-sample rings are plenty at this sprite size and cut\n      // the fragment cost by more than half.\n      for (int ring = 1; ring <= 2; ring++) {\n        float dist = float(ring) * 0.5;\n        float w = 1.0 - (dist * 0.5);\n        float angleOffset = float(ring) * 0.3926991;\n\n        for (int sampleIndex = 0; sampleIndex < 8; sampleIndex++) {\n          float angle = float(sampleIndex) * 0.7853982 + angleOffset;\n          vec2 dir = vec2(cos(angle), sin(angle));\n          total += sampleA(tex, tc + dir * texelStep * radiusPx * dist) * w;\n          totalWeight += w;\n        }\n      }\n\n      float alpha = total / totalWeight;\n      // Increase contrast by steepening the smoothstep curve\n      // smoothstep(0.1, 0.8, ...) cuts off low values and saturates high values earlier\n      alpha = smoothstep(0.1, 0.8, alpha * 3.0);\n\n      // Local UV (0..1 in the current frame) for stable prismatic color.\n      vec2 tcL = tc;\n      if (u_frameUV.z > 0.0 && u_frameUV.w > 0.0){\n        tcL = (tc - u_frameUV.xy) / u_frameUV.zw;\n        tcL = clamp(tcL, 0.0, 1.0);\n      }\n\n      vec2 dir = u_dir;\n      if (length(dir) < 0.001) dir = vec2(0.94, 0.34);\n      else dir = normalize(dir);\n      vec2 ortho = vec2(-dir.y, dir.x);\n\n      float u = dot(tcL, dir) * u_scale + (u_time / max(u_cycle, 0.001));\n      float v = dot(tcL, ortho) * u_scale;\n\n      vec3 colBP = palette(u,\n        vec3(0.55, 0.50, 0.58),\n        vec3(0.25, 0.20, 0.28),\n        vec3(1.00, 1.00, 1.00),\n        vec3(0.10, 0.43, 0.78)\n      );\n      vec3 colWide = palette(u,\n        vec3(0.52), vec3(0.12), vec3(1.0), vec3(0.00, 0.33, 0.66)\n      );\n      vec3 outRGB = mix(colWide, colBP, clamp(u_mixBP, 0.0, 1.0));\n\n      float Y = dot(outRGB, vec3(0.2126, 0.7152, 0.0722));\n      outRGB = mix(vec3(Y), outRGB, max(0.0, u_saturation));\n      outRGB *= max(0.0, u_colorGain);\n\n      float pulse = 0.92 + 0.08 * sin(u_time * 2.2);\n      float aOut = clamp(u_alpha, 0.0, 1.0) * alpha * pulse;\n      return vec4(outRGB, aOut);\n    }\n  "
	local ok, res = pcall(love.graphics.newShader, v1)

	s57 = ok and res or false

	return s57 or nil
end

local s58

local function fn49()
	if s58 ~= nil then
		return s58 or nil
	end

	local v1 = "    extern vec2 texelStep;    // 1 screen pixel in texture coords\n    extern vec4 glowColor;    // RGB + intensity alpha\n    extern float threshold;   // alpha threshold for silhouette\n    extern float radiusPx;    // Blur radius\n    extern vec4 u_frameUV;    // minU, minV, sizeU, sizeV\n    extern float u_time;      // For pulsing\n\n    float sampleA(Image tex, vec2 tc) {\n      vec2 uvMin = u_frameUV.xy;\n      vec2 uvMax = u_frameUV.xy + u_frameUV.zw;\n      vec2 pad = texelStep * 0.5;\n      vec2 c = clamp(tc, uvMin + pad, uvMax - pad);\n      return Texel(tex, c).a;\n    }\n\n    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n      float a0 = sampleA(tex, tc);\n      // Only draw glow OUTSIDE the sprite.\n      if (a0 > threshold) return vec4(0.0);\n\n      float total = 0.0;\n      float totalWeight = 0.0;\n\n      // Constant integer loops are portable across the older GLSL compilers\n      // still used by a few Windows iGPUs. Avoid float-loop termination here:\n      // a driver fault in this promotion-only shader presents as green/black\n      // full frames rather than a recoverable LÖVE shader error.\n      for (int ring = 1; ring <= 2; ring++) {\n        float dist = float(ring) * 0.5;\n        // Weight falls off with distance\n        float w = 1.0 - (dist * 0.5);\n\n        // Rotate each ring slightly to interleave samples\n        float angleOffset = float(ring) * 0.3926991;\n\n        for (int sampleIndex = 0; sampleIndex < 8; sampleIndex++) {\n          float angle = float(sampleIndex) * 0.7853982 + angleOffset;\n          vec2 dir = vec2(cos(angle), sin(angle));\n          total += sampleA(tex, tc + dir * texelStep * radiusPx * dist) * w;\n          totalWeight += w;\n        }\n      }\n\n      // Normalize\n      float alpha = total / totalWeight;\n\n      // Soften the curve to make it look like a glow rather than a hard outline\n      // smoothstep(min, max, x) -> smooth transition\n      // Increased multiplier and adjusted range for higher contrast\n      alpha = smoothstep(0.1, 0.9, alpha * 3.0);\n\n      // Subtle pulse\n      float pulse = 0.9 + 0.1 * sin(u_time * 3.0);\n\n      return vec4(glowColor.rgb, glowColor.a * alpha * pulse);\n    }\n  "
	local ok, res = pcall(love.graphics.newShader, v1)

	s58 = ok and res or false

	return s58 or nil
end

local function fn50(img, a1)
	if not img or not a1 then
		return {
			0,
			0,
			0,
			0
		}
	end

	local width = img:getWidth()
	local height = img:getHeight()
	local qx, qy, qw, qh = a1:getViewport()
	local v1 = width > 0 and qx / width or 0
	local v2 = height > 0 and qy / height or 0
	local v3 = width > 0 and qw / width or 0
	local v4 = height > 0 and qh / height or 0

	return {
		v1,
		v2,
		v3,
		v4
	}
end

local s59
local s60 = false

local function fn51()
	if s59 then
		return s59
	end

	if s60 then
		return nil
	end

	if not love or not love.image or not love.image.newImageData or not love.graphics then
		return nil
	end

	local ok, res = pcall(function()
		local v1 = 128
		local imgData = love.image.newImageData(v1, v1)

		local function fn109(a1, a2, dist3)
			local v10 = math.max(0, math.min(1, (dist3 - a1) / (a2 - a1)))

			return v10 * v10 * (3 - 2 * v10)
		end

		for i = 0, v1 - 1 do
			for j = 0, v1 - 1 do
				local v2 = ((j + 0.5) / v1 - 0.5) * 2
				local v3 = ((i + 0.5) / v1 - 0.5) * 2
				local v4 = v2 * 0.9
				local v5 = v3 * 0.9 * 1.6
				local angle = math.atan2 and math.atan2(v5, v4) or math.atan(v5, v4)
				local distSq = v4 * v4 + v5 * v5
				local dist = 0.5 + 0.5 * math.sin(angle * 7)
				local v6 = fn109(0.2, 0.85, dist)
				local v7 = math.exp(-distSq * 1.8)
				local dist2 = math.sqrt(v2 * v2 + v3 * v3)
				local v8 = 1 - fn109(0.7, 0.995, dist2)
				local v9 = math.max(0, math.min(1, v6 * v7 * v8))

				imgData:setPixel(j, i, 1, 0.9, 0.4, v9)
			end
		end

		local img = love.graphics.newImage(imgData)

		if imgData.release then
			pcall(imgData.release, imgData)
		end

		img:setFilter("linear", "linear")

		return img
	end)

	if not ok or not res then
		s60 = true

		return nil
	end

	s59 = res

	return s59
end

function M.prepareClassSelectionResources()
	return fn51() ~= nil
end

function M.drawClassSelectSunlight(a1, a2, a3, a4, a5)
	if a4 <= 0 then
		return
	end

	local v1 = s59

	if not v1 then
		return
	end

	local prevBlend, prevAlphaMode = love.graphics.getBlendMode()

	love.graphics.setBlendMode("add", "alphamultiply")

	local v2 = 130 * a3
	local imgW, imgH = v1:getDimensions()

	love.graphics.setShader()
	love.graphics.setColor(1, 1, 1, a4)
	love.graphics.draw(v1, a1, a2, -(a5 or 0) * 0.3, v2 / imgW, v2 / imgH, imgW * 0.5, imgH * 0.5)
	love.graphics.setBlendMode(prevBlend, prevAlphaMode)
	love.graphics.setColor(1, 1, 1, 1)
end

function M.drawClassCardUnitEffects(ui, a1, a2, a3, a4, a5, a6, a7, a8)
	if not a2 or not a3 then
		return
	end

	local grade = a1 and a1.grade or "normal"

	if grade == "legend" or grade == "l" then
		grade = "legendary"
	end

	local v1 = a1 and a1.jackpot5th == true or grade == "prism"
	local now = love.timer.getTime()
	local v2

	v2 = a1 and a1.sym

	local v3 = a8 or 1

	if v3 <= 0.01 then
		return
	end

	local width = a2:getWidth()
	local height = a2:getHeight()
	local v4 = 1 / (math.max(1, width) * math.max(0.001, math.abs(a6)))
	local v5 = 1 / (math.max(1, height) * math.max(0.001, math.abs(a7)))
	local v6 = fn50(a2, a3)

	if v1 then
		local v7 = fn48()

		if v7 then
			local jackpotRainbow = ui and ui.battle and (ui.battle.jackpotFoil or ui.battle.jackpotRainbow) or {}
			local v8 = (jackpotRainbow.angleDeg or 20) * math.pi / 180
			local cosA = math.cos(v8)
			local sinA = math.sin(v8)
			local cycleSec = jackpotRainbow.cycleSec or 4

			love.graphics.setShader(v7)
			v7:send("texelStep", {
				v4,
				v5
			})
			v7:send("threshold", 0.01)
			v7:send("radiusPx", 3)
			v7:send("u_frameUV", v6)
			v7:send("u_time", now)
			v7:send("u_alpha", 0.92 * v3)
			v7:send("u_dir", {
				cosA,
				sinA
			})
			v7:send("u_cycle", cycleSec)
			v7:send("u_scale", jackpotRainbow.scale or 2.5)
			v7:send("u_colorGain", 1.25)
			v7:send("u_saturation", 1.6)
			v7:send("u_mixBP", (jackpotRainbow.mixBP or 0.55) * 0.3)
			love.graphics.setColor(1, 1, 1, 1)
			love.graphics.draw(a2, a3, a4, a5, 0, a6, a7)
			love.graphics.setShader()
		end
	else
		local v9
		local v10

		if grade == "special" then
			v9, v10 = {
				0.9411764705882353,
				0.30980392156862746,
				0.8470588235294118
			}, 0.85
		elseif grade == "advanced" then
			v9, v10 = {
				0.32,
				0.68,
				0.42
			}, 0.85
		elseif grade == "rare" then
			v9, v10 = {
				0.24,
				0.48,
				0.76
			}, 0.85
		elseif grade == "legendary" then
			v9, v10 = {
				0.79,
				0.6,
				0.12
			}, 0.85
		end

		if v9 then
			local v11 = fn49()

			if v11 then
				love.graphics.setShader(v11)
				v11:send("texelStep", {
					v4,
					v5
				})
				v11:send("glowColor", {
					v9[1],
					v9[2],
					v9[3],
					(v10 or 0.85) * v3
				})
				v11:send("threshold", 0.01)
				v11:send("radiusPx", 3)
				v11:send("u_frameUV", v6)
				v11:send("u_time", now)
				love.graphics.setColor(1, 1, 1, 1)
				love.graphics.draw(a2, a3, a4, a5, 0, a6, a7)
				love.graphics.setShader()
			end
		end
	end

	love.graphics.setColor(1, 1, 1, v3)
	love.graphics.draw(a2, a3, a4, a5, 0, a6, a7)
	love.graphics.setColor(1, 1, 1, 1)

	local jackpotRainbow2 = ui and ui.battle and (ui.battle.legendaryFoil or ui.battle.jackpotFoil or ui.battle.jackpotRainbow) or {}
	local v12

	if v1 then
		v12 = fn44()
	elseif grade == "legendary" then
		v12 = fn46()
	elseif grade == "advanced" or grade == "rare" then
		v12 = fn47()
	end

	if v12 then
		local v13 = fn50(a2, a3)
		local v14 = (jackpotRainbow2.angleDeg or 20) * math.pi / 180
		local cosA2 = math.cos(v14)
		local sinA2 = math.sin(v14)
		local cycleSec2 = jackpotRainbow2.cycleSec or 4
		local prevBlend, prevAlphaMode = love.graphics.getBlendMode()

		love.graphics.setShader(v12)
		v12:send("u_time", now)
		v12:send("u_alpha", (jackpotRainbow2.alpha ~= nil and jackpotRainbow2.alpha or 0.2) * v3)
		v12:send("u_dir", {
			cosA2,
			sinA2
		})
		v12:send("u_cycle", cycleSec2)
		v12:send("u_scale", jackpotRainbow2.scale or 2.5)

		local grain = jackpotRainbow2.grain or {}
		local film = jackpotRainbow2.film or {}

		v12:send("u_grainScale", grain.scale or 3)
		v12:send("u_grainAmp", grain.amp or 0.2)
		v12:send("u_filmFreq", film.freq or 2)
		v12:send("u_filmAmp", film.amp or 0.25)
		v12:send("u_specular", jackpotRainbow2.specular or 0.35)
		v12:send("u_fresnelPow", jackpotRainbow2.fresnelPow or 2.5)
		v12:send("u_colorGain", jackpotRainbow2.colorGain or 1)
		v12:send("u_saturation", jackpotRainbow2.saturation or 1)
		v12:send("u_frameUV", v13)

		if v12:hasUniform("u_mixBP") then
			v12:send("u_mixBP", jackpotRainbow2.mixBP or 0.55)
		end

		if grade == "advanced" or grade == "rare" then
			local v15
			local v16
			local v17
			local v18

			if grade == "advanced" then
				v15, v16 = {
					0.32,
					0.68,
					0.42
				}, {
					0.65,
					0.92,
					0.7
				}
				v17, v18 = {
					0.55,
					0.9,
					0.7
				}, {
					0.85,
					1,
					0.9
				}
			else
				v15, v16 = {
					0.24,
					0.48,
					0.76
				}, {
					0.55,
					0.78,
					1
				}
				v17, v18 = {
					0.45,
					0.7,
					0.95
				}, {
					0.8,
					0.95,
					1
				}
			end

			v12:send("u_tintLo", v15)
			v12:send("u_tintHi", v16)
			v12:send("u_sweepLo", v17)
			v12:send("u_sweepHi", v18)
			v12:send("u_pulseAmp", 0)
			v12:send("u_pulseHz", 0)
			v12:send("u_pulseSharpness", 2)
			v12:send("u_pulseMin", 0.65)
			v12:send("u_sweepEnable", 1)
		end

		love.graphics.setColor(1, 1, 1, v3)

		if prevAlphaMode ~= nil then
			love.graphics.setBlendMode("add", "alphamultiply")
		else
			love.graphics.setBlendMode("add")
		end

		love.graphics.draw(a2, a3, a4, a5, 0, a6, a7)
		love.graphics.setShader()

		if prevAlphaMode ~= nil then
			love.graphics.setBlendMode(prevBlend, prevAlphaMode)
		else
			love.graphics.setBlendMode(prevBlend)
		end

		love.graphics.setColor(1, 1, 1, 1)
	end
end

M.getUnitColorSwapShader = fn43
M.getPrismFoilShader = fn44
M.getSilhouetteShader = fn38
M.getLegendarySweepShader = fn45
M.getLegendaryFoilShader = fn46
M.getTintedFoilShader = fn47
M.getPrismGlowShader = fn48
M.getGradeGlowShader = fn49

function M.addOverdriveEffect(a1, a2)
	if not a1 or not a2 then
		return
	end

	table.insert(list, {
		t = 0,
		type = "slice",
		dur = 0.3,
		x = a1,
		y = a2
	})
end

function M.addSoulExtractEffect(a1, a2)
	if not a1 or not a2 then
		return
	end

	table.insert(list, {
		t = 0,
		type = "soul_extract",
		dur = 0.4,
		x = a1,
		y = a2
	})
end

function M.addKnockbackEffect(a1, a2)
	if not a1 or not a2 then
		return
	end

	table.insert(list, {
		t = 0,
		type = "knockback",
		dur = 0.35,
		x = a1,
		y = a2
	})
end

function M.addBashEffect(a1, a2)
	if not a1 or not a2 then
		return
	end

	table.insert(list, {
		t = 0,
		type = "bash",
		dur = 0.3,
		x = a1,
		y = a2
	})
end

function M.addPoisonTickEffect(a1, a2)
	if not a1 or not a2 then
		return
	end

	table.insert(list, {
		t = 0,
		type = "poison_tick",
		dur = 0.35,
		x = a1,
		y = a2
	})
end

function M.addBleedSlashEffect(a1, a2)
	if not a1 or not a2 then
		return
	end

	table.insert(list, {
		t = 0,
		type = "bleed_slash",
		dur = 0.3,
		x = a1,
		y = a2
	})
end

function M.addBleedTickEffect(a1, a2)
	if not a1 or not a2 then
		return
	end

	table.insert(list, {
		t = 0,
		type = "bleed_tick",
		dur = 0.4,
		x = a1,
		y = a2
	})
end

function M.addRuinTickEffect(a1, a2)
	if not a1 or not a2 then
		return
	end

	table.insert(list, {
		t = 0,
		type = "ruin_tick",
		dur = 0.5,
		x = a1,
		y = a2
	})
end

function M.addBloodSurgeHitEffect(self)
	if not self then
		return
	end

	local hpBarX = self._hpBarX or self.x or 0
	local v1 = self._hpBarY and self._hpBarY - 6 or (self.y or 0) - 20

	table.insert(list, {
		t = 0,
		type = "blood_surge_hit",
		dur = 0.28,
		x = hpBarX,
		y = v1
	})
end

function M.addBloodPriceTickEffect(self)
	if not self then
		return
	end

	local hpBarX = self._hpBarX or self.x or 0
	local v1 = self._hpBarY and self._hpBarY - 6 or (self.y or 0) - 20

	table.insert(list, {
		t = 0,
		type = "blood_price_tick",
		dur = 0.26,
		x = hpBarX,
		y = v1
	})
end

function M.addBloodMistBurst(a1, a2, a3)
	if a1 == nil or a2 == nil then
		return
	end

	table.insert(list, {
		t = 0,
		type = "blood_mist",
		dur = 0.22,
		x = a1,
		y = a2,
		s = a3 or 1
	})
end

function M.addBloodAxeTrail(a1, a2, a3)
	if a1 == nil or a2 == nil then
		return
	end

	table.insert(list, {
		t = 0,
		type = "blood_axe_trail",
		dur = 0.28,
		x = a1,
		y = a2,
		dir = a3 or 1
	})
end

function M.addBloodPriceHitX(a1, a2, a3)
	if a1 == nil or a2 == nil then
		return
	end

	table.insert(list, {
		t = 0,
		type = "blood_price_hit_x",
		dur = 0.22,
		x = a1,
		y = a2,
		s = a3 or 1
	})
end

function M.addSlamHitEffect(a1, a2)
	if not a1 or not a2 then
		return
	end

	table.insert(list2, {
		t = 0,
		type = "slam_hit",
		dur = 0.5,
		x = a1,
		y = a2
	})
end

function M.addShockwaveEffect(a1, a2)
	if not a1 or not a2 then
		return
	end

	table.insert(list2, {
		t = 0,
		type = "shockwave_hit",
		dur = 0.5,
		x = a1,
		y = a2
	})
end

function M.addArcaneCoreEffect(a1, a2, a3)
	local v1 = {
		t = 0,
		type = "arcane_core",
		alive = true,
		x = a1,
		y = a2,
		dur = a3 or 2
	}

	table.insert(list2, v1)

	return v1
end

function M.addArcaneOrbEffect(a1, a2, a3, a4, target)
	local v1 = {
		t = 0,
		type = "arcane_orb",
		dur = 0.8,
		x1 = a1,
		y1 = a2,
		x2 = a3,
		y2 = a4,
		target = target
	}

	table.insert(list, v1)

	return v1
end

function M.addArcaneExplodeEffect(a1, a2)
	table.insert(list, {
		t = 0,
		type = "arcane_explode",
		dur = 0.35,
		x = a1,
		y = a2
	})
end

function M.addCrushingSlamHitEffect(a1, a2)
	if not a1 or not a2 then
		return
	end

	table.insert(list2, {
		t = 0,
		type = "crushing_slam_hit",
		dur = 0.5,
		x = a1,
		y = a2
	})
end

function M.addCrushingShockwaveEffect(a1, a2)
	if not a1 or not a2 then
		return
	end

	table.insert(list2, {
		t = 0,
		type = "crushing_shockwave_hit",
		dur = 0.5,
		x = a1,
		y = a2
	})
end

function M.addEarthquakeEffect(a1, a2, a3, a4)
	local earthquake = Constants.vfx.earthquake

	s19 = a1 or earthquake.duration
	s20 = a2 or earthquake.floatDuration or 1.2
	s18 = s19
	s21 = earthquake.magnitude

	require("src.ui.effects").earthquake.start(a3, a4)
end

function M.preDrawBattlefield(a1, bf)
	if not bf then
		return
	end

	_currentBattlefield = bf
	_currentBattleArea = a1

	if bf.timeStopT and bf.timeStopT > 0 or _timeStopPhase and _timeStopPhase ~= "idle" then
		local shader = fn32()

		if shader then
			love.graphics.setShader(shader)
			shader:send("u_strength", 1)
			M.applyTimeStopWaveUniforms(shader, a1, bf)
		end
	end

	if s18 > 0 then
		local v1 = 0.8
		local v2 = s19 - s18
		local v3 = math.max(0, 1 - v2 / v1)
		local v4 = s21 * v3

		love.graphics.push()

		if v4 > 0 and require("src.ui.screen").shake.enabled() then
			local now = love.timer.getTime() * 10
			local v5 = (love.math.noise(now, 10) * 2 - 1) * v4
			local v6 = (love.math.noise(now, 20) * 2 - 1) * v4

			love.graphics.translate(v5, v6)
		end
	end
end

function M.drawEarthquakeAnimation(a1, a2)
	if s18 > 0 then
		require("src.ui.effects").earthquake.draw(a1, s19 - s18, a2 or _currentBattlefield, s19)
	end
end

function M.postDrawBattlefield()
	_currentBattlefield = nil
	_currentBattleArea = nil

	love.graphics.setShader()

	if s18 > 0 then
		love.graphics.pop()
	end
end

function M.addExplosionEffect(a1, a2, a3, a4)
	if not a1 or not a2 then
		return
	end

	local SelfDestruct = require("src.ui.effects").self_destruct

	table.insert(list, {
		t = 0,
		type = "explosion",
		x = a1,
		y = a2,
		footY = a4,
		style = SelfDestruct.STYLE,
		dur = SelfDestruct.duration(SelfDestruct.STYLE),
		radius = a3 or 80
	})
end

function M.addAnnihilationEffect(a1, a2)
	if not a1 or not a2 then
		return
	end

	local v1 = 0.6

	if Assets and Assets.projectiles and Assets.projectiles.FireCone then
		local FireCone = Assets.projectiles.FireCone

		if FireCone.frames and FireCone.speed then
			v1 = FireCone.frames * FireCone.speed
		end
	end

	table.insert(list, {
		t = 0,
		type = "fire_cone",
		x = a1,
		y = a2,
		dur = v1
	})
end

function M.addSkywardEffect(unit, fx)
	if not unit or not fx then
		return
	end

	local v1 = (tonumber(fx.dur) or 0.8) + 1
	local roll = love.math.random() * 7

	table.insert(list, {
		type = "skyward",
		t = 0,
		unit = unit,
		st = fx,
		x = fx.x,
		y = fx.y,
		dur = v1,
		seed = roll
	})
	table.insert(list2, {
		type = "skyward_ground",
		t = 0,
		unit = unit,
		st = fx,
		x = fx.x,
		y = fx.y,
		dur = v1,
		seed = roll
	})
end

function M.addMeteorEffect(a1, a2, radius)
	if not a1 or not a2 then
		return
	end

	local Meteor = require("src.ui.effects").meteor

	radius = tonumber(radius) or Meteor.BLAST

	local v1 = 1.3
	local v2 = v1 + Meteor.GROUND + 0.25
	local roll = love.math.random() * 7

	table.insert(list, {
		t = 0,
		type = "meteor",
		x = a1,
		y = a2,
		fallDur = v1,
		dur = v2,
		seed = roll,
		radius = radius
	})
	table.insert(list2, {
		t = 0,
		type = "meteor_ground",
		x = a1,
		y = a2,
		fallDur = v1,
		dur = v2,
		seed = roll,
		radius = radius
	})
end

function M.itemEffects()
	return list
end

function M.addLifestealEffect(a1, a2, a3, a4, a5)
	if not a1 or not a2 or not a3 or not a4 then
		return
	end

	table.insert(list, require("src.ui.effects").lifesteal.new(a1, a2, a3, a4, a5))
end

function M.addShadowSuckEffect(a1, a2, a3, a4)
	if not a1 or not a2 or not a3 or not a4 then
		return
	end

	local list4 = {}
	local roll = love and love.math and love.math.random or math.random
	local v1 = 7

	for i = 1, v1 do
		table.insert(list4, {
			delay = (i - 1) * 0.1,
			spreadX = (roll() - 0.5) * 16,
			spreadY = (roll() - 0.5) * 16,
			curve = (roll() - 0.5) * 45,
			speedOffset = 0.8 + roll() * 0.4,
			seed = roll() * 1000
		})
	end

	table.insert(list, {
		t = 0,
		_shadowConsumed = false,
		type = "shadow_suck",
		dur = 0.85,
		x1 = a1,
		y1 = a2,
		x2 = a3,
		y2 = a4,
		pData = list4
	})
end

function M.addBlindEffect(a1, a2)
	if not a1 or not a2 then
		return
	end
end

function M.addChainEffect(a1, a2, a3, a4)
	if not a1 or not a2 or not a3 or not a4 then
		return
	end

	table.insert(list, {
		t = 0,
		type = "chain",
		dur = 0.48,
		x1 = a1,
		y1 = a2,
		x2 = a3,
		y2 = a4
	})
end

function M.addExecuteEffect(a1, a2)
	if not a1 or not a2 then
		return
	end

	local v1 = require("src.ui.imprint"):getShortIconImage("execute")

	table.insert(list, {
		t = 0,
		type = "execute",
		dur = 1.2,
		x = a1,
		y = a2,
		icon = v1
	})
end

local s61 = 0
local s62 = 0
local s63
local s64 = "idle"
local total2 = 0
local s65 = 1
local s66 = 1
local s67 = 18
local s68
local s69

local function fn52(rect, bf)
	if not (bf and (bf.timeStopT or 0) > 0 or s64 and s64 ~= "idle") then
		return nil
	end

	local v1
	local v2

	if s68 then
		v1, v2 = s68[1], s68[2]
	elseif bf and bf.timeStopSource then
		v1, v2 = bf.timeStopSource.x or 0, bf.timeStopSource.y or 0
	elseif rect then
		v1, v2 = rect.x + rect.w * 0.5, rect.y + rect.h * 0.5
	else
		local screenW, screenH = love.graphics.getDimensions()

		v1, v2 = screenW * 0.5, screenH * 0.5
	end

	local v3

	if rect then
		local v4 = rect.x
		local v5 = rect.y
		local v6 = rect.x + rect.w
		local v7 = rect.y + rect.h
		local v8 = math.max(math.abs(v1 - v4), math.abs(v1 - v6))
		local v9 = math.max(math.abs(v2 - v5), math.abs(v2 - v7))

		v3 = math.sqrt(v8 * v8 + v9 * v9)
	else
		local screenW2, screenH2 = love.graphics.getDimensions()
		local v10 = math.max(v1, screenW2 - v1)
		local v11 = math.max(v2, screenH2 - v2)

		v3 = math.sqrt(v10 * v10 + v11 * v11)
	end

	local radius = v3

	if s64 == "in" then
		local countdown = s65 > 0 and total2 / s65 or 1

		radius = v3 * fn2(countdown)
	elseif s64 == "out" then
		local countdown2 = s66 > 0 and total2 / s66 or 1

		radius = v3 * (1 - fn2(countdown2))
	else
		radius = v3
	end

	if radius < 0 then
		radius = 0
	end

	local v12 = 1

	if bf and bf.ui and bf.ui.scale then
		v12 = bf.ui.scale
	end

	return {
		active = true,
		cx = v1,
		cy = v2,
		radius = radius,
		softness = s67 * v12
	}
end

function M.getCurrentTargetDPIScale()
	if not love or not love.graphics or not love.graphics.getCanvas then
		return 1
	end

	local prevCanvas = love.graphics.getCanvas()

	if not prevCanvas or not prevCanvas.getDPIScale then
		return 1
	end

	local ok, res = pcall(prevCanvas.getDPIScale, prevCanvas)

	if not ok then
		return 1
	end

	local v1

	v1 = tonumber(res) or 1

	if v1 <= 0 then
		return 1
	end

	return v1
end

function M.applyTimeStopWaveUniforms(shader, a1, bf)
	if not shader then
		return
	end

	local v1 = fn52(a1 or s69, bf or s63)

	if shader:hasUniform("u_ts_active") then
		shader:send("u_ts_active", v1 and true or false)
	end

	if not v1 then
		return
	end

	local currentTargetDPIScale = M.getCurrentTargetDPIScale()

	if shader:hasUniform("u_ts_center") then
		shader:send("u_ts_center", {
			v1.cx * currentTargetDPIScale,
			v1.cy * currentTargetDPIScale
		})
	end

	if shader:hasUniform("u_ts_radius") then
		shader:send("u_ts_radius", v1.radius * currentTargetDPIScale)
	end

	if shader:hasUniform("u_ts_softness") then
		shader:send("u_ts_softness", v1.softness * currentTargetDPIScale)
	end
end

function M.isTimeStopAnimBlocking()
	return s64 == "in" or s64 == "out"
end

local function fn53(unit)
	local v1 = s63

	if v1 and (v1.timeStopT or 0) > 0 and (not unit or not fn24(unit, "timeless")) then
		return 1
	end

	return 0
end

function M.addTimeStopEffect(a1, a2, a3)
	s61 = a1
	s62 = a1
	s64 = "in"
	total2 = 0

	if a2 and a3 then
		s68 = {
			a2,
			a3
		}
	else
		s68 = nil
	end
end

function M.updateBattle(a1, bf)
	if bf and bf.enemies then
		local v1 = a1 or 0

		for i, unit in ipairs(bf.enemies) do
			if fn4(unit) then
				local v2 = s69 or bf.area
				local v3 = true

				if v2 and v2.x and v2.w then
					v3 = unit.x <= v2.x + v2.w + 20
				end

				if v3 and not unit._bloodScentUsed and not unit.dying then
					unit._bloodTrailAlpha = math.min(1, (unit._bloodTrailAlpha or 0) + v1 * 1.5)
				else
					unit._bloodTrailAlpha = math.max(0, (unit._bloodTrailAlpha or 0) - v1 * 2)
				end
			end
		end
	end

	if not bf or not bf.allies then
		return
	end

	a1 = a1 or 0

	local v4 = bf.timeStopT and bf.timeStopT > 0

	total = total + a1

	local v5 = 0

	for j, ally in ipairs(bf.allies) do
		if ally and ally.alive and not ally.dying and ally.imprints then
			for k, v in pairs(ally.imprints) do
				if v.id == "majesty" then
					v5 = math.max(v5, v.level or 1)
				end
			end
		end
	end

	s22 = v5

	if s18 > 0 then
		s18 = math.max(0, s18 - a1)
	end

	if s61 > 0 then
		s61 = math.max(0, s61 - a1)
	end

	if s64 ~= "idle" then
		if s64 == "in" then
			total2 = total2 + a1

			if total2 >= (s65 or 0) then
				s64 = "hold"
				total2 = 0
			end
		elseif s64 == "hold" then
			if not v4 and bf and (bf.timeStopT or 0) <= 0 then
				s64 = "out"
				total2 = 0
			end
		elseif s64 == "out" then
			total2 = total2 + a1

			if total2 >= (s66 or 0) then
				s64 = "idle"
				total2 = 0
				s68 = nil
			end
		end
	elseif v4 then
		s64 = "hold"
		total2 = 0
	end

	for i2 = #list, 1, -1 do
		local v6 = list[i2]
		local v7 = a1

		v6.t = v6.t + v7

		if v6.type == "lifesteal" then
			require("src.ui.effects").lifesteal.update(v6)
		end

		if v6.t >= v6.dur then
			table.remove(list, i2)
		end
	end

	for i3 = #list2, 1, -1 do
		local v8 = list2[i3]

		v8.t = v8.t + a1

		if v8.t >= v8.dur then
			table.remove(list2, i3)
		end
	end

	for i4, ally2 in ipairs(bf.allies) do
		if ally2 and ally2._lifestealGlow then
			require("src.ui.effects").lifesteal.tick(ally2, a1)
		end

		if ally2 and ally2._lifestealSpritePulse then
			local lifestealSpritePulse = ally2._lifestealSpritePulse

			lifestealSpritePulse.t = (lifestealSpritePulse.t or 0) + a1

			if lifestealSpritePulse.t >= (lifestealSpritePulse.dur or 0.16) then
				ally2._lifestealSpritePulse = nil
			end
		end

		if ally2 and ally2.alive and not ally2.dying then
			if ally2._impactSquash then
				ally2._impactSquash.t = (ally2._impactSquash.t or 0) + a1

				if (ally2._impactSquash.t or 0) >= (ally2._impactSquash.dur or 0.2) then
					ally2._impactSquash = nil
				end
			end

			if ally2._overdriveActive then
				ally2._overdriveAuraT = (ally2._overdriveAuraT or 0) + a1
			else
				ally2._overdriveAuraT = nil
			end

			if not ((ally2.fearT or 0) > 0) then
				if ally2.anim and (ally2.anim.name == "attack" or ally2.anim.name == "attack2" or ally2.anim.name == "attack3") then
					if ally2._attackFacing then
						ally2.facing = ally2._attackFacing
					end
				elseif ally2.facing == nil then
					local target = ally2.target

					if target and target.x and ally2.x and target.alive and not target.dying then
						ally2.facing = target.x < ally2.x and -1 or 1
					else
						ally2.facing = 1
					end
				end
			else
				ally2.facing = -1
			end
		elseif ally2 and ally2.alive and ally2.dying and ally2._overdriveActive then
			ally2._overdriveAuraT = (ally2._overdriveAuraT or 0) + a1
		end
	end

	if bf.enemies then
		for i5, enemy in ipairs(bf.enemies) do
			if enemy and enemy._lifestealGlow then
				require("src.ui.effects").lifesteal.tick(enemy, a1)
			end

			if enemy and enemy._lifestealSpritePulse then
				local lifestealSpritePulse2 = enemy._lifestealSpritePulse

				lifestealSpritePulse2.t = (lifestealSpritePulse2.t or 0) + a1

				if lifestealSpritePulse2.t >= (lifestealSpritePulse2.dur or 0.16) then
					enemy._lifestealSpritePulse = nil
				end
			end

			if enemy and enemy.alive and not enemy.dying then
				if enemy._impactSquash then
					enemy._impactSquash.t = (enemy._impactSquash.t or 0) + a1

					if (enemy._impactSquash.t or 0) >= (enemy._impactSquash.dur or 0.2) then
						enemy._impactSquash = nil
					end
				end

				if not ((enemy.fearT or 0) > 0) then
					if not (enemy.anim and (enemy.anim.name == "attack" or enemy.anim.name == "attack2" or enemy.anim.name == "attack3")) and enemy.facing == nil then
						local target2 = enemy.target

						if not target2 or not target2.x or not enemy.x or not target2.alive or not not target2.dying then
							enemy.facing = -1
						else
							enemy.facing = target2.x > enemy.x and 1 or -1
						end
					end
				else
					enemy.facing = 1
				end
			end
		end
	end
end

function M.unitCleanup(unit)
	if unit and unit._render2Pushed then
		love.graphics.pop()

		unit._render2Pushed = false
	end

	local v1 = s63

	if v1 and (v1.timeStopT or 0) > 0 and fn24(unit, "timeless") then
		local shader = fn32()

		if shader then
			love.graphics.setShader(shader)
			shader:send("u_strength", 1)
			M.applyTimeStopWaveUniforms(shader)
		end
	end

	if unit then
		unit._useManualCleanup = false
	end
end

function M.getUnitVisualScale(unit, a1)
	local demonLordDominionScale = math.max(0.1, tonumber(unit and unit.demonLordDominionScale) or 1)
	local endlessElite = unit and unit.endlessElite

	if endlessElite and not endlessElite.boss then
		demonLordDominionScale = demonLordDominionScale * math.max(0.1, tonumber(endlessElite.scale) or 1)
	elseif unit and unit.endlessSplitChild then
		demonLordDominionScale = demonLordDominionScale * 0.75
	end

	if math.abs(demonLordDominionScale - 1) > 0.0001 then
		local visualScale = ShrinkImprint.getVisualScale(unit) * demonLordDominionScale
		local v1 = math.max(1, tonumber(a1) or 32)
		local v2 = math.max(0.01, tonumber(rawget(_G, "__slotGameplayCanvasDensity")) or 1)
		local v3 = v1 / 32 * v2

		if v3 < 3.9999 then
			return visualScale
		end

		local v4 = math.max(1, math.floor(v3 * visualScale + 0.5))

		return math.max(0.1, v4 / v3)
	end

	return ShrinkImprint.getPixelPerfectVisualScale(unit, a1, rawget(_G, "__slotGameplayCanvasDensity"))
end

function M.getUnitDominionVisualScale(self, a1)
	local demonLordDominionScale = math.max(0.1, tonumber(self and self.demonLordDominionScale) or 1)

	if math.abs(demonLordDominionScale - 1) <= 0.0001 then
		return 1
	end

	local v1 = math.max(1, tonumber(a1) or 32)
	local v2 = math.max(0.01, tonumber(rawget(_G, "__slotGameplayCanvasDensity")) or 1)
	local v3 = v1 / 32 * v2

	if v3 < 3.9999 then
		return demonLordDominionScale
	end

	local v4 = math.max(1, math.floor(v3 * demonLordDominionScale + 0.5))

	return math.max(0.1, v4 / v3)
end

function M.getUnitShadowScale(unit, a1, a2)
	return (tonumber(a2) or 1) * M.getUnitVisualScale(unit, a1)
end

function M.drawUnitWrapperPre(unit, a1)
	if not unit then
		return
	end

	local v1 = s63

	if v1 and (v1.timeStopT or 0) > 0 and fn24(unit, "timeless") then
		love.graphics.setShader()
	end

	if unit.dying or unit.revivedAlready then
		love.graphics.setColor(1, 1, 1, 0)
	end

	local unitVisualScale = M.getUnitVisualScale(unit, a1)
	local v2 = (unit.enlargeScale or 1) * unitVisualScale
	local v3 = 0

	if s18 > 0 then
		local v4 = s19 - s18

		if v4 < s20 then
			local v5 = v4 / s20

			v3 = -24 * (4 * v5 * (1 - v5))
		end
	end

	local v6 = 0
	local v7 = 1
	local v8 = 1
	local v9 = 0
	local v10 = 1
	local v11 = 1
	local v12 = 1
	local v13 = 1
	local emperorsRoarFollowup = unit._emperorsRoarFollowup

	if emperorsRoarFollowup and unit.anim and unit.anim.name == "attack" then
		local frame = unit.anim.frame or 1
		local peakY = emperorsRoarFollowup.peakY or 6

		if not not emperorsRoarFollowup.released then
			local fallDur = math.max(0.001, emperorsRoarFollowup.fallDur or 0.12)
			local v14 = fn2((emperorsRoarFollowup.releaseT or 0) / fallDur)

			v6 = -peakY * (1 - v14)
		else
			local squashX = emperorsRoarFollowup.squashX or 0.04
			local squashY = emperorsRoarFollowup.squashY or 0.08

			if frame < 5 then
				local squashDur = math.max(0.001, emperorsRoarFollowup.squashDur or 0.06)
				local v15 = 0

				if frame == 4 then
					v15 = fn2((unit.anim.t or 0) / squashDur)
				end

				v7 = 1 + squashX * v15
				v8 = 1 - squashY * v15
			else
				local riseDur = math.max(0.001, emperorsRoarFollowup.riseDur or 0.08)
				local v16 = fn2((emperorsRoarFollowup.holdT or 0) / riseDur)

				v6 = -peakY * v16
				v7 = 1 + squashX * (1 - v16)
				v8 = 1 - squashY * (1 - v16)
			end
		end
	end

	local impactSquash = unit._impactSquash

	if impactSquash then
		local dur = math.max(0.001, impactSquash.dur or 0.2)
		local v17 = fn1((impactSquash.t or 0) / dur, 0, 1)
		local squashX2 = impactSquash.squashX or 0.16
		local squashY2 = impactSquash.squashY or 0.24
		local recoilX = impactSquash.recoilX or 0
		local dir = impactSquash.dir or 1

		if not (v17 < 0.35) then
			local v18 = fn2((v17 - 0.35) / 0.65)

			v10 = 1 + squashX2 + (1 - squashX2 * 0.35 - (1 + squashX2)) * v18
			v11 = 1 - squashY2 + (1 + squashY2 * 0.18 - (1 - squashY2)) * v18
			v9 = dir * recoilX * (1 - v18)
		else
			local v19 = fn2(v17 / 0.35)

			v10 = 1 + squashX2 * v19
			v11 = 1 - squashY2 * v19
			v9 = dir * recoilX * v19
		end
	end

	local lifestealSpritePulse = unit._lifestealSpritePulse

	if lifestealSpritePulse then
		v12, v13 = require("src.ui.effects").lifesteal.pulseScale(lifestealSpritePulse)
	end

	if unit._render2Pushed then
		return
	end

	if math.abs(v2 - 1) > 0.001 or v3 ~= 0 or v6 ~= 0 or math.abs(v7 - 1) > 0.001 or math.abs(v8 - 1) > 0.001 or math.abs(v10 - 1) > 0.001 or math.abs(v11 - 1) > 0.001 or math.abs(v9) > 0.001 or math.abs(v12 - 1) > 0.001 or math.abs(v13 - 1) > 0.001 then
		love.graphics.push()

		local v20 = a1 or 32

		if (tonumber(unit.demonLordDominionScale) or 1) > 1.0001 then
			local skin = unit.skin or unit.unit and unit.unit.skin
			local units = skin and Assets and Assets.units and Assets.units[skin] or nil

			if units and tonumber(units.frameH) then
				local v21 = math.max(1, math.floor(v20 / 32 + 0.5))

				v20 = units.frameH * v21
			end
		end

		local v22 = math.floor(unit.x or 0)
		local v23 = math.floor((unit.y or 0) + v20 * 0.5)

		if math.abs(unitVisualScale - 1) > 0.001 then
			v22 = math.floor((unit.x or 0) + 0.5)
			v23 = math.floor((unit.y or 0) + 0.5) + math.floor(v20 * 0.5 + 0.5)
		end

		if lifestealSpritePulse and v1 and v1.entityFootPoint then
			local v24, v25 = v1:entityFootPoint(unit, a1)

			if v25 then
				v23 = math.floor(v25 + 0.5)
			end
		end

		love.graphics.translate(v22 + v9, v23 + v3 + v6)

		local v26 = v2 * v7 * v10 * v12
		local v27 = v2 * v8 * v11 * v13

		if math.abs(v26 - 1) > 0.001 or math.abs(v27 - 1) > 0.001 then
			love.graphics.scale(v26, v27)
		end

		love.graphics.translate(-v22, -v23)

		unit._render2Pushed = true
		unit._useManualCleanup = true
	end
end

local s70
local s71

local function fn54(a1, img)
	if s71 ~= a1 then
		s70 = setmetatable({}, {
			__mode = "k"
		})
		s71 = a1
	end

	local v1 = s70[img]

	if v1 == nil then
		v1 = false

		for k, v in pairs(a1) do
			if v.image == img then
				v1 = v

				break
			end
		end

		s70[img] = v1
	end

	return v1
end

local function fn55(unit, img)
	if not unit then
		return nil
	end

	local v1 = Assets
	local skin = unit.skin or unit.unit and unit.unit.skin

	if skin and v1.units and v1.units[skin] then
		return v1.units[skin]
	end

	if img and v1.units then
		local v2 = fn54(v1.units, img)

		if v2 then
			return v2
		end
	end

	if (unit.symbol or unit.sym) and v1.units then
		local symbol = unit.symbol or unit.sym
		local rank = tonumber(unit.rank or 1) or 1
		local subclassKey = unit.subclassKey or unit.subclassName or unit.subclass

		if symbol == "Joker" or symbol == "J" then
			if subclassKey and v1.units[subclassKey] then
				return v1.units[subclassKey]
			end

			if rank >= 3 and v1.units.Illusionist then
				return v1.units.Illusionist
			end

			if rank >= 2 and v1.units.Trickster then
				return v1.units.Trickster
			end

			return v1.units.Jester or v1.units.Joker or v1.units.J
		elseif symbol == "W" then
			if subclassKey and v1.units[subclassKey] then
				return v1.units[subclassKey]
			end

			if rank <= 1 and (unit.grade == "prism" or unit.jackpot5th == true) and v1.units.슬레이어 then
				return v1.units.슬레이어
			end

			if rank >= 3 then
				return v1.units.MiniSwordMan03 or v1.units.MiniSwordMan
			elseif rank >= 2 then
				return v1.units.MiniSwordMan02 or v1.units.MiniSwordMan
			else
				return v1.units.MiniSwordMan
			end
		elseif symbol == "A" then
			if subclassKey and v1.units[subclassKey] then
				return v1.units[subclassKey]
			end

			if rank <= 1 and (unit.grade == "prism" or unit.jackpot5th == true) and v1.units.명궁 then
				return v1.units.명궁
			end

			if rank >= 3 then
				return v1.units.MiniArcherMan03 or v1.units.MiniArcherMan
			elseif rank >= 2 then
				return v1.units.MiniArcherMan02 or v1.units.MiniArcherMan
			else
				return v1.units.MiniArcherMan
			end
		elseif symbol == "S" then
			if (subclassKey == "랜서" or subclassKey == "Lancer" or subclassKey == "랜서 (Lancer)") and v1.units[subclassKey] then
				return v1.units[subclassKey]
			end

			if rank <= 1 and (unit.grade == "prism" or unit.jackpot5th == true) and v1.units.랜서 then
				return v1.units.랜서
			end

			if rank >= 3 then
				if subclassKey == "우드워든" or subclassKey == "WoodWarden" then
					return v1.units.우드워든 or v1.units.MiniSpearMan03 or v1.units.MiniSpearMan
				end

				return v1.units.MiniSpearMan03 or v1.units.MiniSpearMan
			elseif rank >= 2 then
				return v1.units.MiniSpearMan02 or v1.units.MiniSpearMan
			else
				return v1.units.MiniSpearMan
			end
		elseif symbol == "M" then
			if rank <= 1 and (unit.grade == "prism" or unit.jackpot5th == true) and v1.units.금단술사 then
				return v1.units.금단술사
			end

			if rank == 2 and (subclassKey == "리치" or subclassKey == "Lich" or subclassKey == "리치 (Lich)") and v1.units.리치 then
				return v1.units.리치
			end

			if rank == 2 and (unit.grade == "prism" or unit.jackpot5th == true) and v1.units.예지술사 then
				return v1.units.예지술사
			end

			if rank == 3 and (subclassKey == "리치로드" or subclassKey == "Lich Lord" or subclassKey == "리치로드 (Lich Lord)") and v1.units.리치로드 then
				return v1.units.리치로드
			end

			if rank == 3 and (unit.grade == "prism" or unit.jackpot5th == true) and v1.units.예언자 then
				return v1.units.예언자
			end

			if rank >= 3 then
				if subclassKey == "본메이지" or subclassKey == "BoneMage" then
					return v1.units.본메이지 or v1.units["현자 엘프"] or v1.units.MiniMage
				elseif subclassKey == "엘프 현자" then
					return v1.units["엘프 현자"] or v1.units["현자 엘프"] or v1.units.MiniMage
				elseif subclassKey == "원시법사" then
					return v1.units.원시법사 or v1.units["현자 엘프"] or v1.units.MiniMage
				end

				return v1.units["현자 엘프"] or v1.units.MiniMage
			elseif rank >= 2 then
				if subclassKey == "엘프법사" and v1.units.엘프법사 then
					return v1.units.엘프법사
				end

				if subclassKey == "야생법사" and v1.units.야생법사 then
					return v1.units.야생법사
				end

				return v1.units.주술사 or v1.units.MiniMage
			else
				if subclassKey == "마도사" and v1.units.마도사 then
					return v1.units.마도사
				end

				local grade = unit.grade and tostring(unit.grade):lower() or "normal"

				if grade == "l" or grade == "legend" then
					grade = "legendary"
				end

				if grade == "advanced" and v1.units.마도사 then
					return v1.units.마도사
				end

				return v1.units.MiniMage
			end
		elseif symbol == "H" then
			local rank2 = tonumber(unit.rank or 1) or 1
			local grade2 = unit.grade and tostring(unit.grade):lower() or "normal"

			if grade2 == "l" or grade2 == "legend" then
				grade2 = "legendary"
			end

			if subclassKey == "크로노워커" or subclassKey == "Chrono Walker" or subclassKey == "크로노워커 (Chrono Walker)" then
				return v1.units[subclassKey] or v1.units.크로노워커
			end

			if subclassKey == "페이즈" or subclassKey == "Phase" or subclassKey == "페이즈 (Phase)" then
				return v1.units[subclassKey] or v1.units.페이즈
			end

			if subclassKey == "숲의 심장" or subclassKey == "Wildheart" or subclassKey == "숲의 심장 (Wildheart)" then
				return v1.units[subclassKey] or v1.units["숲의 심장"]
			end

			if rank2 == 3 and (grade2 == "prism" or unit.jackpot5th == true) and v1.units["숲의 심장"] then
				return v1.units["숲의 심장"]
			end

			if subclassKey == "실반" or subclassKey == "Sylvan" or subclassKey == "실반 (Sylvan)" then
				return v1.units[subclassKey] or v1.units.실반
			end

			if rank2 == 2 and (grade2 == "prism" or unit.jackpot5th == true) and v1.units.실반 then
				return v1.units.실반
			end

			if subclassKey == "나이트메어" or subclassKey == "Nightmare" or subclassKey == "나이트메어 (Nightmare)" then
				return v1.units[subclassKey] or v1.units.나이트메어
			end

			if subclassKey == "월광사제" or subclassKey == "Moon Priestess" or subclassKey == "월광사제 (Moon Priestess)" then
				return v1.units[subclassKey] or v1.units.월광사제
			end

			if subclassKey == "초승달 여왕" or subclassKey == "Crescent Queen" or subclassKey == "초승달 여왕 (Crescent Queen)" then
				return v1.units[subclassKey] or v1.units["초승달 여왕"]
			end

			if subclassKey == "아포칼립스" or subclassKey == "Apocalypse" or subclassKey == "아포칼립스 (Apocalypse)" then
				return v1.units[subclassKey] or v1.units.아포칼립스
			end

			if rank2 <= 1 and (grade2 == "prism" or unit.jackpot5th == true) and v1.units.환수기병 then
				return v1.units.환수기병
			end

			if rank2 <= 1 and grade2 == "legendary" and v1.units.사령기병 then
				return v1.units.사령기병
			end

			if rank2 <= 1 and grade2 == "advanced" and v1.units.철기병 then
				return v1.units.철기병
			end

			if rank2 >= 3 then
				if subclassKey == "엘프기병" then
					return v1.units.MiniHorseMan03_hp03 or v1.units.MiniHorseMan03
				elseif subclassKey == "성기병" then
					return v1.units.MiniHorseMan03_hp02 or v1.units.MiniHorseMan03
				end

				return v1.units.MiniHorseMan03 or v1.units.기병
			elseif rank2 >= 2 then
				return v1.units.돌격병 or v1.units.기병
			else
				return v1.units.기병
			end
		elseif symbol == "D" then
			if subclassKey == "CrownRevenant" or subclassKey == "타이탄" or subclassKey == "Titan" or subclassKey == "타이탄 (Titan)" or subclassKey == "레버넌트" or subclassKey == "Revenant" or subclassKey == "레버넌트 (Revenant)" then
				return v1.units.CrownRevenant
			end

			if subclassKey == "LegendarySpecter" or subclassKey == "스펙터" or subclassKey == "Specter" or subclassKey == "스펙터 (Specter)" then
				return v1.units.LegendarySpecter
			end

			if subclassKey == "리퍼" or subclassKey == "Reaper" or subclassKey == "리퍼 (Reaper)" then
				return v1.units.리퍼
			end

			if subclassKey == "소울리퍼" or subclassKey == "Soul Reaper" or subclassKey == "소울리퍼 (Soul Reaper)" then
				return v1.units.소울리퍼
			end

			if subclassKey == "파멸의 천사" or subclassKey == "Angel of Ruin" or subclassKey == "파멸의 천사 (Angel of Ruin)" then
				return v1.units[subclassKey] or v1.units["파멸의 천사"]
			end

			if subclassKey == "도미니온" or subclassKey == "Dominion" or subclassKey == "도미니온 (Dominion)" then
				return v1.units[subclassKey] or v1.units.도미니온
			end

			if subclassKey == "대천사" or subclassKey == "Archangel" or subclassKey == "대천사 (Archangel)" then
				return v1.units[subclassKey] or v1.units.대천사
			end

			if subclassKey == "타락천사" or subclassKey == "Fallen Angel" or subclassKey == "타락천사 (Fallen Angel)" then
				return v1.units[subclassKey] or v1.units.타락천사
			end

			if subclassKey == "천사" or subclassKey == "Angel" or subclassKey == "천사 (Angel)" then
				return v1.units[subclassKey] or v1.units.천사
			end

			if subclassKey == "셰이드" or subclassKey == "Shade" or subclassKey == "셰이드 (Shade)" then
				return v1.units[subclassKey] or v1.units.셰이드
			end

			if subclassKey == "심판관" or subclassKey == "Arbiter" or subclassKey == "심판관 (Arbiter)" then
				return v1.units.심판관
			end

			if subclassKey == "빙결여제" or subclassKey == "Frost Empress" or subclassKey == "빙결여제 (Frost Empress)" then
				return v1.units.빙결여제
			end

			if subclassKey == "서리칼날" or subclassKey == "Frostblade" or subclassKey == "서리칼날 (Frostblade)" then
				return v1.units.서리칼날
			end

			if subclassKey == "RarePaladin" or subclassKey == "Paladin" or subclassKey == "팔라딘 (Paladin)" then
				return v1.units.RarePaladin
			end

			if subclassKey == "드루이드" and v1.units.드루이드 then
				return v1.units.드루이드
			end

			if subclassKey == "엔트" and v1.units.엔트 then
				return v1.units.엔트
			end

			if subclassKey == "빅터" and v1.units.빅터 then
				return v1.units.빅터
			end

			if subclassKey == "엔트로드" and v1.units.엔트로드 then
				return v1.units.엔트로드
			end

			if subclassKey == "프랑켄슈타인" and v1.units.프랑켄슈타인 then
				return v1.units.프랑켄슈타인
			end

			if subclassKey == "검황" then
				return v1.units.검황
			elseif subclassKey == "암흑장군" then
				return v1.units.암흑장군
			end

			local grade3 = unit.grade and tostring(unit.grade):lower() or "normal"

			if grade3 == "l" or grade3 == "legend" then
				grade3 = "legendary"
			end

			if rank <= 1 and (grade3 == "prism" or unit.jackpot5th == true) and v1.units.천사 then
				return v1.units.천사
			elseif rank <= 1 and grade3 == "legendary" and v1.units.셰이드 then
				return v1.units.셰이드
			elseif rank <= 1 and grade3 == "rare" and v1.units.수호자 then
				return v1.units.수호자
			elseif rank <= 1 and grade3 == "advanced" and v1.units.드루이드 then
				return v1.units.드루이드
			end

			if rank >= 3 then
				return v1.units.MiniDuelist03 or v1.units.MiniDuelist
			elseif rank >= 2 then
				return v1.units.MiniDuelist02 or v1.units.MiniDuelist
			else
				return v1.units.MiniDuelist
			end
		end
	end

	return nil
end

local function fn56(opts, img)
	local v1 = fn55(opts, img)

	if v1 and img and v1.image ~= img and v1.imageData and img.getDimensions then
		local imgW, imgH = img:getDimensions()
		local imgW2, imgH2 = v1.imageData:getDimensions()

		if imgW2 < imgW or imgH2 < imgH then
			return nil
		end
	end

	return v1
end

local function fn57(a1, idle)
	if not a1 or not a1.quads or not a1.bounds then
		return nil, nil, nil
	end

	for k, v in pairs(a1.quads) do
		for i, item in ipairs(v) do
			if item == idle then
				local bounds = a1.bounds[k] and a1.bounds[k][i]

				if bounds then
					return bounds.x + bounds.w * 0.5, bounds.y + bounds.h * 0.5, bounds.y
				end
			end
		end
	end

	return nil, nil, nil
end

local function fn58(a1, a2)
	if not a1 or not a1.quads or not a1.bounds then
		return nil, nil, nil
	end

	for k, v in pairs(a1.quads) do
		for i, item in ipairs(v) do
			if item == a2 then
				local bounds = a1.bounds[k] and a1.bounds[k][i]

				if bounds and (bounds.w or 0) > 0 and (bounds.h or 0) > 0 then
					return bounds, k, i
				end
			end
		end
	end

	if a2 and a2.getViewport then
		local qx, qy, qw, qh = a2:getViewport()

		for k2, v2 in pairs(a1.quads) do
			for j, item2 in ipairs(v2) do
				if item2 and item2.getViewport then
					local qx2, qy2, qw2, qh2 = item2:getViewport()

					if qx == qx2 and qy == qy2 and qw == qw2 and qh == qh2 then
						local bounds2 = a1.bounds[k2] and a1.bounds[k2][j]

						if bounds2 and (bounds2.w or 0) > 0 and (bounds2.h or 0) > 0 then
							return bounds2, k2, j
						end
					end
				end
			end
		end
	end

	return nil, nil, nil
end

function M.getUnitScalePoofBounds(opts, img, a1)
	if not a1 then
		return nil
	end

	local v1 = fn56(opts, img)
	local v2 = v1 and ({
		fn58(v1, a1)
	})[1]

	if v2 and (v2.w or 0) > 0 and (v2.h or 0) > 0 then
		return v2
	end

	if v1 and v1.bounds and v1.bounds.idle and v1.bounds.idle[1] then
		local idle = v1.bounds.idle[1]

		if idle and (idle.w or 0) > 0 and (idle.h or 0) > 0 then
			return idle
		end
	end

	local qx, qy, qw, qh = a1:getViewport()

	return {
		x = 0,
		y = 0,
		w = qw,
		h = qh
	}
end

local function fn59(unit)
	return unit and (unit.kind == "Shield Gnoll" or unit.kind == "방패 놀" or unit.kind == "방패 놀 (Shield Gnoll)" or unit.skin == "방패 놀 (Shield Gnoll)")
end

local function fn60(opts, img, a1, a2, a3, a4, a5, a6, a7, a8)
	if not fn59(opts) then
		return
	end

	local shieldBlockCharges = opts.shieldBlockCharges
	local v1 = shieldBlockCharges == nil or (shieldBlockCharges or 0) > 0
	local shieldOrbBreakT = opts.shieldOrbBreakT or 0

	if not v1 and shieldOrbBreakT <= 0 then
		return
	end

	local v2 = fn56(opts, img)
	local v3

	if v2 then
		v3 = ({
			fn58(v2, a1)
		})[1]
	end

	local qx, qy, qw, qh = a1:getViewport()
	local spriteAnchorIdleFootX = require("src.ui.widgets").sprite_anchor.idleFootX(v2) or v3 and v3.x + v3.w * 0.5 or qw * 0.5
	local v4 = v3 and v3.y + v3.h * 0.5 or qh * 0.5
	local v5 = v3 and v3.w or qw
	local v6 = v3 and v3.h or qh
	local v7 = a2 + (spriteAnchorIdleFootX - (a7 or 0)) * (a5 or 1)
	local v8 = a3 + (v4 - (a8 or 0)) * (a6 or 1)
	local v9 = math.max(v5 * math.abs(a5 or 1), v6 * math.abs(a6 or 1)) * 0.4
	local now = love.timer.getTime()
	local shieldOrbPulseT = math.max(0, math.min(1, (opts.shieldOrbPulseT or 0) / 0.28))
	local v10 = v9 + math.sin(now * 5.5) * 1 + shieldOrbPulseT * 2
	local prevBlend, prevAlphaMode = love.graphics.getBlendMode()
	local prevLineWidth = love.graphics.getLineWidth()

	love.graphics.setLineStyle("smooth")
	love.graphics.setBlendMode("alpha")

	local function fn109(shieldOrbSeed3)
		local v65 = shieldOrbSeed3

		return function()
			v65 = (v65 * 1103515245 + 12345) % 2147483648

			return v65 / 2147483648
		end
	end

	local function fn110(a9, a10, a11, shieldOrbSeed3)
		local v65 = fn109(shieldOrbSeed3)
		local v66 = v65() * math.pi * 2
		local v67 = (v65() - 0.5) * a11 * 0.35
		local v68 = a9 + math.cos(v66) * v67
		local v69 = a10 + math.sin(v66) * v67
		local v70 = -math.sin(v66)
		local cosA3 = math.cos(v66)
		local v71 = math.sqrt(math.max(0, a11^2 - v67^2))
		local v72 = 5
		local v73 = {
			{
				x = v68 - v70 * v71,
				y = v69 - cosA3 * v71
			},
			[v72] = {
				x = v68 + v70 * v71,
				y = v69 + cosA3 * v71
			}
		}
		local cosA4 = math.cos(v66)
		local sinA3 = math.sin(v66)

		for k = 2, v72 - 1 do
			local v74 = (k - 1) / (v72 - 1)
			local v75 = v68 + v70 * (v71 * (2 * v74 - 1))
			local v76 = v69 + cosA3 * (v71 * (2 * v74 - 1))
			local v77 = (v65() - 0.5) * a11 * 0.22

			v73[k] = {
				x = v75 + cosA4 * v77,
				y = v76 + sinA3 * v77
			}
		end

		return v73, v66, v67
	end

	local function fn111(a9, a10, a11, shieldOrbSeed3, a12, a13)
		local v65 = math.max(1, math.floor(math.abs(a13 or 1) + 0.5))

		love.graphics.setLineWidth(v65 * 2.2)
		love.graphics.setColor(0.3, 0.85, 1, 0.22 * a12)

		for k = 1, #a9 - 1 do
			love.graphics.line(a9[k].x, a9[k].y, a9[k + 1].x, a9[k + 1].y)
		end

		love.graphics.setLineWidth(v65 * 1.5)
		love.graphics.setColor(0.02, 0.1, 0.2, 0.55 * a12)

		for i2 = 1, #a9 - 1 do
			love.graphics.line(a9[i2].x - 0.5, a9[i2].y - 0.5, a9[i2 + 1].x - 0.5, a9[i2 + 1].y - 0.5)
		end

		love.graphics.setLineWidth(v65 * 0.8)
		love.graphics.setColor(1, 1, 1, 0.95 * a12)

		for i3 = 1, #a9 - 1 do
			love.graphics.line(a9[i3].x, a9[i3].y, a9[i3 + 1].x, a9[i3 + 1].y)
		end

		local v66 = fn109(shieldOrbSeed3 * 7 + 13)

		love.graphics.setLineWidth(v65 * 0.6)

		for i4 = 2, #a9 - 1 do
			local v67 = a9[i4]
			local v68 = 1 + math.floor(v66() * 2)

			for i5 = 1, v68 do
				local v69 = a10 + (v66() > 0.5 and 1 or -1) * math.pi * 0.5 + (v66() - 0.5) * 0.8
				local v70 = a11 * (0.12 + v66() * 0.12)
				local v71 = v67.x + math.cos(v69) * v70
				local v72 = v67.y + math.sin(v69) * v70

				love.graphics.setColor(0.9, 0.98, 1, 0.85 * a12)
				love.graphics.line(v67.x, v67.y, v71, v72)

				if v66() > 0.4 then
					local v73 = v69 + (v66() - 0.5) * 1
					local v74 = v70 * 0.6
					local v75 = v71 + math.cos(v73) * v74
					local v76 = v72 + math.sin(v73) * v74

					love.graphics.line(v71, v72, v75, v76)
				end
			end
		end
	end

	local v11 = v10

	if v1 then
		local shieldOrbPulseT2 = math.max(0, math.min(1, (opts.shieldOrbPulseT or 0) / 0.28))

		love.graphics.setColor(0.25, 0.65, 0.95, 0.14 + 0.08 * shieldOrbPulseT2)
		love.graphics.circle("fill", v7, v8, v11, 36)
		love.graphics.setColor(0.4, 0.8, 1, 0.06)
		love.graphics.circle("fill", v7, v8, v11 * 0.92, 36)
		love.graphics.setLineWidth(math.max(1, math.floor(math.abs(a5 or 1) * 0.6 + 0.5)))
		love.graphics.setColor(0.6, 0.88, 1, 0.65 + 0.2 * shieldOrbPulseT2)
		love.graphics.circle("line", v7, v8, v11, 36)
		love.graphics.setLineWidth(1)
		love.graphics.setColor(0.85, 0.95, 1, 0.4)
		love.graphics.circle("line", v7, v8, v11 + 1, 36)
		love.graphics.setColor(1, 1, 1, 0.35 + 0.15 * shieldOrbPulseT2)
		love.graphics.setLineWidth(math.max(1, math.floor(math.abs(a5 or 1) * 0.4 + 0.5)))

		local v12 = math.pi * 1.05
		local v13 = math.pi * 1.45

		love.graphics.arc("line", "open", v7, v8, v11 * 0.86, v12, v13, 16)
		love.graphics.setColor(1, 1, 1, 0.65)
		love.graphics.circle("fill", v7 - v11 * 0.38, v8 - v11 * 0.38, v11 * 0.12, 16)
		love.graphics.setColor(0.3, 0.7, 1, 0.25)
		love.graphics.arc("line", "open", v7, v8, v11 * 0.9, math.pi * 0.05, math.pi * 0.45, 16)

		if shieldBlockCharges == 1 then
			if not opts.shieldOrbSeed then
				opts.shieldOrbSeed = love.math.random(1, 100000)
			end

			local shieldOrbSeed = opts.shieldOrbSeed
			local v14, v15, v16 = fn110(v7, v8, v11, shieldOrbSeed)

			fn111(v14, v15, v11, shieldOrbSeed, 1, a5)
		end
	end

	if shieldOrbBreakT > 0 then
		local v17 = 1 - (1 - (1 - math.max(0, math.min(1, shieldOrbBreakT / 0.45))))^3

		if not opts.shieldOrbSeed then
			opts.shieldOrbSeed = love.math.random(1, 100000)
		end

		local shieldOrbSeed2 = opts.shieldOrbSeed
		local v18 = fn109(shieldOrbSeed2 * 23 + 203)
		local v19 = (1 - v17) * 0.65
		local v20 = v10 * (1 + v17 * 0.35)

		love.graphics.setColor(0.7, 0.92, 1, v19)
		love.graphics.setLineWidth(math.max(1, math.floor(math.abs(a5 or 1) * 0.8)))
		love.graphics.circle("line", v7, v8, v20, 36)

		if v17 < 0.35 then
			local v21 = (1 - v17 / 0.35) * 0.8

			love.graphics.setColor(1, 1, 1, v21)
			love.graphics.circle("fill", v7, v8, v10 * (0.2 + v17 * 0.6), 24)
		end

		local v22, v23, v24 = fn110(v7, v8, v10, shieldOrbSeed2)
		local v25 = v17 * v10 * 0.5
		local cosA = math.cos(v23 + math.pi) * v25
		local sinA = math.sin(v23 + math.pi) * v25
		local cosA2 = math.cos(v23) * v25
		local sinA2 = math.sin(v23) * v25
		local v26 = v7 + cosA
		local v27 = v8 + sinA
		local v28 = 1 - v17

		love.graphics.setColor(0.25, 0.65, 0.95, 0.14 * v28)
		love.graphics.arc("fill", v26, v27, v10, v23 + math.pi * 0.5, v23 + math.pi * 1.5, 18)
		love.graphics.setColor(0.4, 0.8, 1, 0.06 * v28)
		love.graphics.arc("fill", v26, v27, v10 * 0.92, v23 + math.pi * 0.5, v23 + math.pi * 1.5, 18)
		love.graphics.setLineWidth(math.max(1, math.floor(math.abs(a5 or 1) * 0.6 + 0.5)))
		love.graphics.setColor(0.6, 0.88, 1, 0.65 * v28)
		love.graphics.arc("line", "open", v26, v27, v10, v23 + math.pi * 0.5, v23 + math.pi * 1.5, 18)
		love.graphics.setLineWidth(1)
		love.graphics.setColor(0.85, 0.95, 1, 0.4 * v28)
		love.graphics.arc("line", "open", v26, v27, v10 + 1, v23 + math.pi * 0.5, v23 + math.pi * 1.5, 18)
		love.graphics.setColor(1, 1, 1, 0.35 * v28)
		love.graphics.setLineWidth(math.max(1, math.floor(math.abs(a5 or 1) * 0.4 + 0.5)))
		love.graphics.arc("line", "open", v26, v27, v10 * 0.86, v23 + math.pi * 1.05, v23 + math.pi * 1.45, 16)
		love.graphics.setColor(1, 1, 1, 0.65 * v28)

		local v29 = v26 + math.cos(v23 + math.pi * 1.25) * v10 * 0.54
		local v30 = v27 + math.sin(v23 + math.pi * 1.25) * v10 * 0.54

		love.graphics.circle("fill", v29, v30, v10 * 0.12, 16)

		local v31 = fn110(v26, v27, v10, shieldOrbSeed2)

		fn111(v31, v23, v10, shieldOrbSeed2, v28, a5)

		local v32 = v7 + cosA2
		local v33 = v8 + sinA2
		local v34 = 1 - v17

		love.graphics.setColor(0.25, 0.65, 0.95, 0.14 * v34)
		love.graphics.arc("fill", v32, v33, v10, v23 - math.pi * 0.5, v23 + math.pi * 0.5, 18)
		love.graphics.setColor(0.4, 0.8, 1, 0.06 * v34)
		love.graphics.arc("fill", v32, v33, v10 * 0.92, v23 - math.pi * 0.5, v23 + math.pi * 0.5, 18)
		love.graphics.setLineWidth(math.max(1, math.floor(math.abs(a5 or 1) * 0.6 + 0.5)))
		love.graphics.setColor(0.6, 0.88, 1, 0.65 * v34)
		love.graphics.arc("line", "open", v32, v33, v10, v23 - math.pi * 0.5, v23 + math.pi * 0.5, 18)
		love.graphics.setLineWidth(1)
		love.graphics.setColor(0.85, 0.95, 1, 0.4 * v34)
		love.graphics.arc("line", "open", v32, v33, v10 + 1, v23 - math.pi * 0.5, v23 + math.pi * 0.5, 18)
		love.graphics.setColor(0.3, 0.7, 1, 0.25 * v34)
		love.graphics.arc("line", "open", v32, v33, v10 * 0.9, v23 + math.pi * 0.05, v23 + math.pi * 0.45, 16)

		local v35 = fn110(v32, v33, v10, shieldOrbSeed2)

		fn111(v35, v23, v10, shieldOrbSeed2, v34, a5)

		local v36 = {
			2,
			3,
			4
		}
		local v37 = fn109(shieldOrbSeed2 * 3 + 17)

		for i, item in ipairs(v36) do
			local v38 = v22[item]
			local v39 = (i % 2 == 0 and v23 or v23 + math.pi) + (v37() - 0.5) * 0.3
			local v40 = v38.x
			local v41 = v38.y
			local v42 = v10 * (0.3 + v37() * 0.35)
			local v43 = v40 + math.cos(v39) * v42 * v17
			local v44 = v41 + math.sin(v39) * v42 * v17
			local v45 = (v37() - 0.5) * 4 * v17
			local v46 = v10 * (0.24 + v37() * 0.16)
			local v47 = 0
			local v48 = -v46 * 0.6
			local v49 = -v46 * 0.45
			local v50 = v46 * 0.45
			local v51 = v46 * 0.45
			local v52 = v46 * 0.3

			local function fn112(a9, a10)
				local v65 = a9 * math.cos(v45) - a10 * math.sin(v45)
				local v66 = a9 * math.sin(v45) + a10 * math.cos(v45)

				return v43 + v65, v44 + v66
			end

			local v53, v54 = fn112(v47, v48)
			local v55, v56 = fn112(v49, v50)
			local v57, v58 = fn112(v51, v52)
			local v59 = (1 - v17) * 0.55

			love.graphics.setColor(0.75, 0.92, 1, v59)
			love.graphics.polygon("fill", v53, v54, v55, v56, v57, v58)

			local v60 = (1 - v17) * 0.9

			love.graphics.setLineWidth(math.max(1, math.floor(math.abs(a5 or 1) * 1.5)))
			love.graphics.setColor(0.3, 0.8, 1, 0.4 * v60)
			love.graphics.polygon("line", v53, v54, v55, v56, v57, v58)
			love.graphics.setLineWidth(1)
			love.graphics.setColor(1, 1, 1, v60)
			love.graphics.polygon("line", v53, v54, v55, v56, v57, v58)
		end

		local v61 = 6

		love.graphics.setLineWidth(1.5)

		for j = 1, v61 do
			local v62 = j / v61 * math.pi * 2 + (v18() - 0.5) * 0.3
			local v63 = v10 * (0.2 + v17 * 0.4)
			local v64 = v10 * (0.5 + v17 * 0.8)

			love.graphics.setColor(0.85, 0.95, 1, (1 - v17) * 0.75)
			love.graphics.line(v7 + math.cos(v62) * v63, v8 + math.sin(v62) * v63, v7 + math.cos(v62) * v64, v8 + math.sin(v62) * v64)
		end
	end

	love.graphics.setLineWidth(prevLineWidth or 1)

	if prevAlphaMode == nil then
		love.graphics.setBlendMode(prevBlend)
	else
		love.graphics.setBlendMode(prevBlend, prevAlphaMode)
	end

	love.graphics.setColor(1, 1, 1, 1)
	love.graphics.setLineStyle("rough")
end

local s72 = {}

local function fn61(a1, a2, a3, a4, a5)
	if not a1 or not a1.imageData or not a2 then
		return nil, nil
	end

	local v1, v2, v3 = fn58(a1, a2)

	if not v2 or not v3 then
		return nil, nil
	end

	local v4 = s72[a1]

	if not v4 then
		v4 = {}
		s72[a1] = v4
	end

	local v5 = tostring(v2) .. ":" .. tostring(v3) .. ":" .. a3 .. ":" .. a4 .. ":" .. a5
	local v6 = v4[v5]

	if v6 ~= nil then
		if v6 == false then
			return nil, nil
		end

		return v6.x, v6.y
	end

	local qx, qy, qw, qh = a2:getViewport()
	local v7
	local v8

	for i = 0, math.max(0, math.floor(qh) - 1) do
		for j = 0, math.max(0, math.floor(qw) - 1) do
			local pxR, pxG, pxB, pxA = a1.imageData:getPixel(qx + j, qy + i)

			if pxA and pxA > 0 then
				local v9 = math.floor((pxR or 0) * 255 + 0.5)
				local v10 = math.floor((pxG or 0) * 255 + 0.5)
				local v11 = math.floor((pxB or 0) * 255 + 0.5)

				if v9 == a3 and v10 == a4 and v11 == a5 and (not v7 or v7 < j) then
					v7, v8 = j, i
				end
			end
		end
	end

	if not v7 then
		v4[v5] = false

		return nil, nil
	end

	v4[v5] = {
		x = v7 + 0.5,
		y = v8 + 0.5
	}

	return v4[v5].x, v4[v5].y
end

local function fn62(unit, img, a1, a2, a3, a4, a5, a6, a7)
	if not unit or not unit._pendingPrecisionShot or not unit.anim or unit.anim.name ~= "attack" then
		return
	end

	local frame = unit.anim.frame or 1

	if frame < 5 or frame > 8 then
		return
	end

	local pendingPrecisionShot = unit._pendingPrecisionShot
	local countdown = tonumber(pendingPrecisionShot and pendingPrecisionShot.countdown)

	if not countdown then
		return
	end

	local countdown2 = fn2((0.54 - fn1(countdown, 0, 0.54)) / 0.54)

	if frame == 5 then
		countdown2 = countdown2 * 0.45
	elseif frame == 6 then
		countdown2 = 0.25 + countdown2 * 0.55
	elseif frame == 7 then
		countdown2 = 0.55 + countdown2 * 0.35
	else
		countdown2 = 1
	end

	local v1 = fn1(countdown2, 0, 1)
	local v2 = math.abs(a4 or 1)
	local v3 = math.abs(a5 or 1)
	local v4 = math.max(0.8, (v2 + v3) * 0.5)
	local v5 = fn56(unit, img)
	local v6, v7 = fn61(v5, a1, 37, 35, 34)

	if not v6 or not v7 then
		return
	end

	local v8 = a2 + (v6 - (a6 or 0)) * (a4 or 1)
	local v9, v10 = a3 + (v7 - (a7 or 0)) * (a5 or 1), v8
	local v11 = v4 * (0.4 + v1 * 0.72)
	local v12 = v4 * (1.8 + v1 * 3.8)
	local v13 = v12 * 0.42
	local v14 = v12 * (0.52 + v1 * 0.1)
	local v15 = 0.1 + v1 * 0.16
	local v16 = 0.34 + v1 * 0.38
	local v17 = 0.22 + v1 * 0.28
	local v18 = 0.78 + v1 * 0.18
	local v19 = math.sqrt(3) * 0.5
	local v20 = 0.5

	love.graphics.setBlendMode("add")
	love.graphics.setColor(1, 0.88, 0.6, v15)
	love.graphics.circle("fill", v10, v9, v14)
	love.graphics.setLineStyle("smooth")
	love.graphics.setLineWidth(math.max(1, v4 * 0.85))
	love.graphics.setColor(1, 0.97, 0.82, v16 * 0.42)

	local v21 = v12

	love.graphics.line(v10 - v21, v9, v10 + v21, v9)
	love.graphics.line(v10 - v21 * v20, v9 - v21 * v19, v10 + v21 * v20, v9 + v21 * v19)
	love.graphics.line(v10 + v21 * v20, v9 - v21 * v19, v10 - v21 * v20, v9 + v21 * v19)
	love.graphics.setLineWidth(math.max(1, v4 * 0.28))
	love.graphics.setColor(1, 0.99, 0.92, v16)

	local v22 = v13

	love.graphics.line(v10 - v22, v9, v10 + v22, v9)
	love.graphics.line(v10 - v22 * v20, v9 - v22 * v19, v10 + v22 * v20, v9 + v22 * v19)
	love.graphics.line(v10 + v22 * v20, v9 - v22 * v19, v10 - v22 * v20, v9 + v22 * v19)
	love.graphics.setColor(1, 0.99, 0.92, v18)
	love.graphics.circle("fill", v10, v9, math.max(1, v11))
	love.graphics.setColor(1, 1, 0.98, 0.7 + v1 * 0.16)
	love.graphics.circle("fill", v10, v9, math.max(1, v11 * 0.45))
	love.graphics.setLineStyle("rough")
	love.graphics.setLineWidth(1)
	love.graphics.setBlendMode("alpha")
	love.graphics.setColor(1, 1, 1, 1)
end

local function fn63(unit, img, a1, a2, a3, a4, a5, a6, a7)
	if not unit or not unit._pendingHeadshot or not unit.anim or unit.anim.name ~= "attack" then
		return
	end

	local frame = unit.anim.frame or 1

	if frame < 1 or frame > 3 then
		return
	end

	local pendingHeadshot = unit._pendingHeadshot
	local countdown = tonumber(pendingHeadshot and pendingHeadshot.countdown)

	if not countdown then
		return
	end

	local countdown2 = fn2((0.4 - fn1(countdown, 0, 0.4)) / 0.4)

	if frame == 1 then
		countdown2 = countdown2 * 0.5
	elseif frame == 2 then
		countdown2 = 0.3 + countdown2 * 0.55
	else
		countdown2 = 1
	end

	local v1 = fn1(countdown2, 0, 1)
	local v2 = math.abs(a4 or 1)
	local v3 = math.abs(a5 or 1)
	local v4 = math.max(0.8, (v2 + v3) * 0.5)
	local v5 = fn56(unit, img)
	local v6, v7 = fn61(v5, a1, 37, 35, 34)

	if not v6 or not v7 then
		return
	end

	local v8 = a2 + (v6 - (a6 or 0)) * (a4 or 1)
	local v9, v10 = a3 + (v7 - (a7 or 0)) * (a5 or 1), v8
	local v11 = v4 * (0.55 + v1 * 1.1)
	local v12 = v4 * (2.8 + v1 * 6)
	local v13 = v12 * 0.62
	local v14 = v12 * 0.36
	local v15 = v12 * (0.58 + v1 * 0.16)
	local v16 = v11 * (2.2 + v1 * 1.4)
	local v17 = v12 * (0.3 + v1 * 0.38)
	local v18 = 0.14 + v1 * 0.22
	local v19 = 0.28 + v1 * 0.44
	local v20 = 0.46 + v1 * 0.38
	local v21 = 0.62 + v1 * 0.3
	local v22 = 0.8 + v1 * 0.18
	local v23 = 0.18 + v1 * 0.3
	local v24 = math.sqrt(3) * 0.5
	local v25 = 0.5

	love.graphics.setBlendMode("add")
	love.graphics.setColor(0.2, 0.55, 1, v18 * 0.7)
	love.graphics.circle("fill", v10, v9, v15)
	love.graphics.setColor(0.55, 0.9, 1, v18)
	love.graphics.circle("fill", v10, v9, v16)
	love.graphics.setLineStyle("smooth")
	love.graphics.setLineWidth(math.max(1, v4 * 0.55))
	love.graphics.setColor(0.7, 0.96, 1, v23)
	love.graphics.circle("line", v10, v9, v17)
	love.graphics.setLineWidth(math.max(1, v4 * 1.1))
	love.graphics.setColor(0.5, 0.82, 1, v19 * 0.4)

	local v26 = v12

	love.graphics.line(v10 - v26, v9, v10 + v26, v9)
	love.graphics.line(v10 - v26 * v25, v9 - v26 * v24, v10 + v26 * v25, v9 + v26 * v24)
	love.graphics.line(v10 + v26 * v25, v9 - v26 * v24, v10 - v26 * v25, v9 + v26 * v24)
	love.graphics.setLineWidth(math.max(1, v4 * 0.55))
	love.graphics.setColor(0.75, 0.94, 1, v20 * 0.55)

	local v27 = v13

	love.graphics.line(v10 - v27, v9, v10 + v27, v9)
	love.graphics.line(v10 - v27 * v25, v9 - v27 * v24, v10 + v27 * v25, v9 + v27 * v24)
	love.graphics.line(v10 + v27 * v25, v9 - v27 * v24, v10 - v27 * v25, v9 + v27 * v24)
	love.graphics.setLineWidth(math.max(1, v4 * 0.3))
	love.graphics.setColor(0.88, 0.98, 1, v21)

	local v28 = v14

	love.graphics.line(v10 - v28, v9, v10 + v28, v9)
	love.graphics.line(v10 - v28 * v25, v9 - v28 * v24, v10 + v28 * v25, v9 + v28 * v24)
	love.graphics.line(v10 + v28 * v25, v9 - v28 * v24, v10 - v28 * v25, v9 + v28 * v24)
	love.graphics.setColor(0.88, 1, 1, v22)
	love.graphics.circle("fill", v10, v9, math.max(1, v11))
	love.graphics.setColor(1, 1, 1, 0.88 + v1 * 0.1)
	love.graphics.circle("fill", v10, v9, math.max(1, v11 * 0.42))
	love.graphics.setColor(0.8, 0.95, 1, 1)
	love.graphics.circle("fill", v10, v9, math.max(1, v11 * 0.18))
	love.graphics.setLineStyle("rough")
	love.graphics.setLineWidth(1)
	love.graphics.setBlendMode("alpha")
	love.graphics.setColor(1, 1, 1, 1)
end

local function fn64(unit, img, idle, a1, a2, a3, a4, a5, a6, a7)
	local pendingBloodSurge = unit and unit._pendingBloodSurge

	if not pendingBloodSurge and unit and unit.skill and unit.skill.kind == "FrenziedAssault" and (unit._aspdBuffT or 0) > 0 then
		local dur = math.max(0.01, tonumber(unit._aspdBuffDur) or tonumber(unit.skill.dur) or 2)

		pendingBloodSurge = {
			totalT = dur - math.max(0, tonumber(unit._aspdBuffT) or 0),
			dur = dur
		}
	end

	if not pendingBloodSurge or not img or not idle then
		return
	end

	local dur2 = math.max(0.01, tonumber(pendingBloodSurge.dur) or 2)
	local v1 = fn1(tonumber(pendingBloodSurge.totalT) or 0, 0, dur2)
	local v2 = 3
	local v3 = dur2 / v2
	local v4 = math.floor(v1 / v3)

	if v2 <= v4 then
		v4 = v2 - 1
	end

	local v5 = v1 - v4 * v3
	local v6 = math.min(v3 * 0.88, 0.54)

	if v5 < 0 or v6 < v5 then
		return
	end

	local countdown = fn1(v5 / v6, 0, 1)
	local v7 = fn2(countdown)
	local v8 = 1 - fn2(countdown)
	local v9 = math.abs(a4 or 1)
	local v10 = math.abs(a5 or 1)
	local v11 = math.max(1, (v9 + v10) * 0.5)
	local v12 = v11 * (2.2 + 5.4 * v7)
	local v13 = 1 + 0.05 * v7
	local qx, qy, qw, qh = idle:getViewport()
	local v14 = a1 + (qw * 0.5 - (a6 or 0)) * (a4 or 1)
	local v15 = a2 + (qh - (a7 or 0)) * (a5 or 1)
	local shader = fn38()

	if not shader then
		return
	end

	local prevBlend, prevAlphaMode = love.graphics.getBlendMode()

	love.graphics.setShader(shader)

	if shader:hasUniform("u_grayscale") then
		shader:send("u_grayscale", fn53(unit))
	end

	M.applyTimeStopWaveUniforms(shader)
	love.graphics.setColor(1, 1, 1, 1)

	local now = math.sin(love.timer.getTime() * 7 + v4 * 0.9) * v11 * 0.35
	local v16 = v14 + now
	local v17 = v15 - v12
	local v18 = v14 + now * 0.45
	local v19 = v15 - v12 * 0.58

	shader:send("u_color", {
		0.3,
		0.01,
		0.02,
		(0.18 + 0.05 * (v2 - v4 - 1)) * v8
	})
	love.graphics.setBlendMode("alpha")
	love.graphics.draw(img, idle, v18, v19, a3 or 0, (a4 or 1) * v13 * 0.98, (a5 or 1) * v13 * 0.98, qw * 0.5, qh)
	shader:send("u_color", {
		0.88,
		0.05,
		0.06,
		(0.22 + 0.05 * v8) * v8
	})

	if prevAlphaMode ~= nil then
		love.graphics.setBlendMode("add", "alphamultiply")
	else
		love.graphics.setBlendMode("add")
	end

	love.graphics.draw(img, idle, v16, v17, a3 or 0, (a4 or 1) * v13, (a5 or 1) * v13, qw * 0.5, qh)
	love.graphics.setShader()

	if prevAlphaMode ~= nil then
		love.graphics.setBlendMode(prevBlend, prevAlphaMode)
	else
		love.graphics.setBlendMode(prevBlend)
	end

	love.graphics.setColor(1, 1, 1, 1)
end

function M.drawUnitOverdrivePre(unit, img, idle, a1, a2, a3, a4, a5, a6, a7)
	if not unit or unit.dying and not unit.reviving then
		return
	end

	if unit.endlessBoss then
		require("src.ui.effects").endless_look.drawPre(unit, img, idle, a1, a2, a3, a4, a5, a6, a7)
	end

	local qx, qy, qw, qh = idle:getViewport()
	local enlargeScale = unit.enlargeScale or 1

	if not unit._render2Pushed and enlargeScale > 1.001 then
		love.graphics.push()

		local v1 = a1 + (qw * 0.5 - (a6 or 0)) * a4
		local v2 = a2 + (qh - (a7 or 0)) * a5

		love.graphics.translate(v1, v2)
		love.graphics.scale(enlargeScale, enlargeScale)
		love.graphics.translate(-v1, -v2)

		unit._render2Pushed = true
	end

	local frameCount = _G.frameCount or 0

	if unit._lastOverdrivePreFrame == frameCount then
		return
	end

	unit._lastOverdrivePreFrame = frameCount

	if unit._victorySignalFX or unit._victorySignalT then
		require("src.ui.effects").victory_signal.drawBehind(unit, fn56(unit, img), idle, a1, a2, a3, a4, a5, a6, a7)
	end

	if unit._spaceHunterGravityRange or unit._suppressiveRound or unit._shatterCannon then
		require("src.ui.effects").space_hunter.drawBehind(unit, img, idle, a1, a2, a4, a5, a6, a7, fn56(unit, img))
	end

	if unit._starlightTheft and idle then
		require("src.ui.effects").starlight_paladin.drawUnitBehind(unit, img, idle, a1, a2, a4, a5, a6, a7)
	end

	if (unit._spaceWizardExchangeMotion or unit._spaceWizardLanded) and idle then
		require("src.ui.effects").space_wizard.drawUnitBehind(unit, img, idle, a1, a2, a4, a5, a6, a7)
	end

	local v3 = qw / 2
	local v4 = qh / 2
	local v5 = fn56(unit, img)

	if v5 and v5.bounds and v5.bounds.idle and v5.bounds.idle[1] then
		local idle2 = v5.bounds.idle[1]

		v3 = idle2.x + idle2.w * 0.5
		v4 = idle2.y + idle2.h * 0.5
	else
		local v6, v7 = fn57(v5, idle)

		if v6 then
			v3, v4 = v6, v7
		end
	end

	local v8 = fn24(unit, "majesty")

	if fn24(unit, "overlord") and not unit.isShadowMinion and img and idle then
		require("src.ui.effects").overlord_aura.draw(img, idle, a1, a2, a4, a5, a6, a7, v5, total, nil, fn53(unit))
	end

	if v8 then
		if s23 == nil then
			local ok, res = pcall(love.graphics.newImage, "src/sprites/projectile/fireback.png")

			if ok and res then
				res:setFilter("nearest", "nearest")

				local imgW, imgH = res:getDimensions()

				for i = 0, 7 do
					s24[i + 1] = love.graphics.newQuad(i * 24, 0, 24, 40, imgW, imgH)
				end

				s23 = res
			else
				s23 = false
			end
		end

		if s23 and v8 then
			local v9 = math.floor(total * 10) % 8 + 1
			local v10 = s24[v9]

			love.graphics.push()
			love.graphics.translate(a1, a2)
			love.graphics.rotate(a3 or 0)
			love.graphics.scale(a4 or 1, a5 or 1)
			love.graphics.translate(-(a6 or 0), -(a7 or 0))

			local shader = fn42()

			love.graphics.setShader(shader)

			if shader:hasUniform("u_grayscale") then
				shader:send("u_grayscale", fn53(unit))
			end

			M.applyTimeStopWaveUniforms(shader)
			love.graphics.setBlendMode("add")
			love.graphics.setColor(0.8, 0.9, 1, 0.45)
			love.graphics.draw(s23, v10, require("src.ui.widgets").sprite_anchor.idleFootX(v5) or v3, v4 - 10, 0, 1, 1, 12, 20)
			love.graphics.setShader()
			love.graphics.setBlendMode("alpha")
			love.graphics.setColor(1, 1, 1, 1)
			love.graphics.pop()
		end
	end

	if (unit.skin == "DeceiverForm2" or unit.deceiverForm == 2 or unit.form == 2 or unit._deceiverChanged == true) and img and idle then
		local now = love.timer.getTime()
		local prevBlend, prevAlphaMode = love.graphics.getBlendMode()
		local prevR, prevG, prevB, prevA = love.graphics.getColor()

		unit._trailHistory = unit._trailHistory or {}

		local trailHistory = unit._trailHistory
		local frameCount2 = _G.frameCount or 0

		if not trailHistory.lastFrame or trailHistory.lastFrame ~= frameCount2 then
			local v11 = trailHistory[12] or {}

			for j = math.min(#trailHistory + 1, 12), 2, -1 do
				trailHistory[j] = trailHistory[j - 1]
			end

			v11.x, v11.y = a1, a2
			v11.sx, v11.sy, v11.quad = a4, a5, idle
			trailHistory[1] = v11
			trailHistory.lastFrame = frameCount2
		end

		love.graphics.setBlendMode("add", "alphamultiply")

		local v12 = fn38()

		if v12 then
			love.graphics.setShader(v12)

			if v12:hasUniform("u_grayscale") then
				v12:send("u_grayscale", 0)
			end

			if v12:hasUniform("u_ts_active") then
				v12:send("u_ts_active", false)
			end

			local v13 = trailHistory[8]

			if v13 and v13.quad then
				v12:send("u_color", {
					0.85,
					0.05,
					0.15,
					0.12
				})
				love.graphics.draw(img, v13.quad, v13.x, v13.y, a3 or 0, v13.sx, v13.sy, a6, a7)
			end

			local v14 = trailHistory[4]

			if v14 and v14.quad then
				v12:send("u_color", {
					0.85,
					0.05,
					0.15,
					0.24
				})
				love.graphics.draw(img, v14.quad, v14.x, v14.y, a3 or 0, v14.sx, v14.sy, a6, a7)
			end

			love.graphics.setShader()
		end

		love.graphics.setBlendMode(prevBlend, prevAlphaMode)
		love.graphics.setColor(prevR, prevG, prevB, prevA)
	end

	local v15 = a1 + (v3 - (a6 or 0)) * a4
	local v16 = a2 + (v4 - (a7 or 0)) * a5

	if unit._bloodSurgeActive or unit.skill and unit.skill.kind == "FrenziedAssault" and (unit._aspdBuffT or 0) > 0 then
		fn64(unit, img, idle, a1, a2, a3, a4, a5, a6, a7)
	end

	if unit.guardianChallengeBurst then
		local guardianChallengeBurst = unit.guardianChallengeBurst
		local v17 = fn1((guardianChallengeBurst.t or 0) / math.max(0.01, guardianChallengeBurst.dur or 0.4), 0, 1)
		local v18 = 1 - v17
		local shader2 = fn38()

		if shader2 then
			local prevBlend2, prevAlphaMode2 = love.graphics.getBlendMode()

			love.graphics.setShader(shader2)

			if shader2:hasUniform("u_grayscale") then
				shader2:send("u_grayscale", fn53(unit))
			end

			M.applyTimeStopWaveUniforms(shader2)

			if prevAlphaMode2 ~= nil then
				love.graphics.setBlendMode("add", "alphamultiply")
			else
				love.graphics.setBlendMode("add")
			end

			for k = 1, 3 do
				local v19 = 1 + fn1(v17 + (k - 1) * 0.08, 0, 1) * (0.18 + k * 0.07)
				local v20 = v18 * (0.62 - k * 0.1)

				shader2:send("u_color", {
					0.72,
					1,
					0.68,
					v20
				})
				love.graphics.draw(img, idle, v15, v16, a3 or 0, a4 * v19, a5 * v19, v3, v4)
			end

			love.graphics.setShader()

			if prevAlphaMode2 == nil then
				love.graphics.setBlendMode(prevBlend2)
			else
				love.graphics.setBlendMode(prevBlend2, prevAlphaMode2)
			end

			love.graphics.setColor(1, 1, 1, 1)
		end
	end

	if (unit._spaceGuardianShieldActive or unit._spaceGuardianShieldSpawnBurst) and img and idle then
		local now2 = love.timer.getTime()
		local shader3 = fn38()

		if shader3 then
			local prevBlend3, prevAlphaMode3 = love.graphics.getBlendMode()

			love.graphics.setShader(shader3)

			if shader3:hasUniform("u_grayscale") then
				shader3:send("u_grayscale", fn53(unit))
			end

			M.applyTimeStopWaveUniforms(shader3)

			if prevAlphaMode3 ~= nil then
				love.graphics.setBlendMode("add", "alphamultiply")
			else
				love.graphics.setBlendMode("add")
			end

			local spaceGuardianShieldT = math.max(0, tonumber(unit._spaceGuardianShieldT) or 0)
			local v21 = math.max(0, math.min(1, spaceGuardianShieldT / 0.22))
			local spaceGuardianShieldHitT = math.max(0, math.min(1, (tonumber(unit._spaceGuardianShieldHitT) or 0) / 0.18))
			local v22 = unit._spaceGuardianShieldSpawnBurst
			local dur = v22 and math.min(1, (tonumber(v22.t) or 0) / math.max(0.01, tonumber(v22.dur) or 0.35)) or 1

			if v22 and dur < 1 then
				local v23 = (1 - dur) * (unit._spaceGuardianShieldActive and v21 or 1)

				for i2 = 1, 3 do
					local v24 = 1 + fn1(dur + (i2 - 1) * 0.08, 0, 1) * (0.28 + i2 * 0.12)
					local v25 = v23 * (0.9 - i2 * 0.18)
					local v26 = i2 == 1 and 1 or 0.25
					local v27 = i2 == 1 and 0.92 or 0.85
					local v28 = i2 == 1 and 0.45 or 1

					shader3:send("u_color", {
						v26,
						v27,
						v28,
						v25
					})
					love.graphics.draw(img, idle, v15, v16, a3 or 0, a4 * v24, a5 * v24, v3, v4)
				end
			end

			if unit._spaceGuardianShieldActive and v21 > 0.001 then
				if spaceGuardianShieldHitT > 0 then
					local v29 = 1 + spaceGuardianShieldHitT * 0.14

					shader3:send("u_color", {
						1,
						1,
						1,
						spaceGuardianShieldHitT * 0.95 * v21
					})
					love.graphics.draw(img, idle, v15, v16, a3 or 0, a4 * v29, a5 * v29, v3, v4)
				end

				for i3 = 1, 3 do
					local v30 = (0.3 + 0.25 * (math.sin(now2 * (16 + i3 * 5) + i3 * 2.1) * 0.5 + 0.5) + spaceGuardianShieldHitT * 0.35) * v21 * (1.1 - i3 * 0.18)
					local sinA = math.sin(now2 * 30 + i3 * 2.3) * (0.9 + i3 * 0.4)
					local cosA = math.cos(now2 * 34 + i3 * 1.9) * (0.9 + i3 * 0.4)
					local v31 = 1.04 + i3 * 0.04 + math.sin(now2 * 6 + i3) * 0.02
					local v32 = i3 == 3 and 1 or 0.15 + i3 * 0.12
					local v33 = i3 == 3 and 0.88 or 0.8 + i3 * 0.06
					local v34 = i3 == 3 and 0.35 or 1

					shader3:send("u_color", {
						v32,
						v33,
						v34,
						v30
					})
					love.graphics.draw(img, idle, v15 + sinA, v16 + cosA, a3 or 0, a4 * v31, a5 * v31, v3, v4)
				end
			end

			love.graphics.setShader()

			if prevAlphaMode3 == nil then
				love.graphics.setBlendMode(prevBlend3)
			else
				love.graphics.setBlendMode(prevBlend3, prevAlphaMode3)
			end

			love.graphics.setColor(1, 1, 1, 1)
		end
	end

	local spaceKnightBurn = unit._spaceKnightBurn

	if spaceKnightBurn and require("src.ui.effects").space_knight.replaces(unit) then
		spaceKnightBurn = nil
	end

	if spaceKnightBurn and img and idle and (tonumber(spaceKnightBurn.u) or 0) > 0.02 then
		local shader4 = fn38()

		if shader4 then
			local now3 = love.timer.getTime()
			local v35 = fn1(tonumber(spaceKnightBurn.u) or 0, 0, 1)
			local v36 = (tonumber(spaceKnightBurn.dir) or -1) >= 0 and 1 or -1
			local v37 = fn1(tonumber(spaceKnightBurn.flash) or 0, 0, 1)
			local prevBlend4, prevAlphaMode4 = love.graphics.getBlendMode()

			love.graphics.setShader(shader4)

			if shader4:hasUniform("u_grayscale") then
				shader4:send("u_grayscale", fn53(unit))
			end

			M.applyTimeStopWaveUniforms(shader4)

			if prevAlphaMode4 == nil then
				love.graphics.setBlendMode("add")
			else
				love.graphics.setBlendMode("add", "alphamultiply")
			end

			local v38 = math.abs(a4 or 1) * (3 + 6 * v35)

			for i4 = 1, 4 do
				local v39 = i4 / 4
				local v40 = 0.75 + 0.25 * math.sin(now3 * (24 + i4 * 8) + i4 * 1.5)
				local v41 = v35 * (0.68 - v39 * 0.42) * v40

				if v41 > 0.004 then
					local v42 = 0.25 + (1 - v39) * 0.7
					local v43 = 0.05 + (1 - v39) * 0.35
					local v44 = 0.45 + (1 - v39) * 0.45
					local v45 = math.floor(math.sin(now3 * 30 + i4 * 2) * (0.5 + v39 * 1.2))
					local v46 = math.floor(math.cos(now3 * 26 + i4 * 1.5) * (0.5 + v39 * 1))
					local v47 = 1 + v39 * (0.04 + 0.08 * v35)

					shader4:send("u_color", {
						v42,
						v43,
						v44,
						v41
					})
					love.graphics.draw(img, idle, v15 - v36 * v38 * v39 + v45, v16 + v46, a3 or 0, a4 * v47, a5 * v47, v3, v4)
				end
			end

			if v37 > 0.004 then
				local v48 = 1 + v37 * 0.16

				shader4:send("u_color", {
					1,
					0.9,
					0.98,
					v37 * 0.92
				})
				love.graphics.draw(img, idle, v15, v16, a3 or 0, a4 * v48, a5 * v48, v3, v4)
			end

			love.graphics.setShader()

			if prevAlphaMode4 == nil then
				love.graphics.setBlendMode(prevBlend4)
			else
				love.graphics.setBlendMode(prevBlend4, prevAlphaMode4)
			end

			love.graphics.setColor(1, 1, 1, 1)
		end
	end

	if unit.fearT and unit.fearT > 0 then
		local now4 = love.timer.getTime()
		local shader5 = fn38()

		if shader5 then
			love.graphics.setShader(shader5)

			if shader5:hasUniform("u_grayscale") then
				shader5:send("u_grayscale", fn53(unit))
			end

			M.applyTimeStopWaveUniforms(shader5)
			love.graphics.setBlendMode("add")

			for i5 = 1, 3 do
				local v49 = 0.15 + 0.2 * (math.sin(now4 * (20 + i5 * 5) + i5) * 0.5 + 0.5)
				local sinA2 = math.sin(now4 * 40 + i5) * 1.5
				local cosA2 = math.cos(now4 * 45 + i5) * 1.5

				shader5:send("u_color", {
					0.3 + i5 * 0.1,
					0,
					0.6,
					v49
				})

				local v50 = 1.02 + i5 * 0.03

				love.graphics.draw(img, idle, v15 + sinA2, v16 + cosA2, a3 or 0, a4 * v50, a5 * v50, v3, v4)
			end

			love.graphics.setShader()
			love.graphics.setBlendMode("alpha")
		end
	end
end

local function fn65(opts, a1, a2, a3)
	local v1 = math.abs(a2 or 1)
	local v2 = math.abs(a3 or 1)

	if opts._bodyColX and opts._bodyColY and (opts._bodyColW or 0) > 0 and (opts._bodyColH or 0) > 0 then
		return opts._bodyColX + opts._bodyColW * 0.5, opts._bodyColY + opts._bodyColH * 0.5, opts._bodyColW, opts._bodyColH
	end

	local qx, qy, qw, qh = a1:getViewport()

	return opts.x or 0, opts.y or 0, qw * v1, qh * v2
end

local function fn66(opts, img, a1, a2, a3, a4, a5, a6, a7, a8)
	local shrinkScalePoof = opts and opts._shrinkScalePoof

	if not shrinkScalePoof or not img or not a1 then
		return
	end

	local dur = math.max(0.01, tonumber(shrinkScalePoof.dur) or 0.4)
	local v1 = fn1((tonumber(shrinkScalePoof.t) or 0) / dur, 0, 1)

	if v1 >= 1 then
		return
	end

	local unitScalePoofBounds = M.getUnitScalePoofBounds(opts, img, a1)

	if not unitScalePoofBounds or (unitScalePoofBounds.w or 0) <= 0 or (unitScalePoofBounds.h or 0) <= 0 then
		local qx, qy, qw, qh = a1:getViewport()

		unitScalePoofBounds = {
			x = 0,
			y = 0,
			w = qw,
			h = qh
		}
	end

	local v2 = math.floor((unitScalePoofBounds.x or 0) + 0.5)
	local v3 = math.floor((unitScalePoofBounds.y or 0) + 0.5)
	local v4 = math.max(6, math.floor((unitScalePoofBounds.w or 0) + 0.5))
	local v5 = math.max(6, math.floor((unitScalePoofBounds.h or 0) + 0.5))
	local v6 = math.floor(v2 + v4 * 0.5)
	local v7 = math.floor(v3 + v5 * 0.5)
	local v8 = shrinkScalePoof.kind == "grow"
	local v9 = ShrinkImprint and ShrinkImprint.getVisualScale(opts) or 1
	local v10 = not v8 and v9 < 0.999 and v9 > 0.01 and 1 / v9 or 1
	local v11 = v4 * 0.5 * v10
	local v12 = v5 * 0.5 * v10
	local v13 = math.min(v4, v5)
	local v14 = math.max(1.8, v13 * 0.2) * v10
	local v15 = (tonumber(opts.id) or tonumber(opts.spawnIndex) or 1) * 37 + 89

	local function fn109(a9)
		local sinA2 = math.sin(v15 * 12.9898 + (a9 or 0) * 78.233) * 43758.5453

		return sinA2 - math.floor(sinA2)
	end

	local v16

	if v1 < 0.2 then
		v16 = (v1 / 0.2)^0.5 * 1.08
	elseif v1 < 0.6 then
		v16 = 1.08 + (v1 - 0.2) / 0.4 * 0.1
	else
		v16 = 1.18 + (v1 - 0.6) / 0.4 * 0.08
	end

	local v17 = fn2(fn1(v1 / 0.1, 0, 1)) * (v1 < 0.42 and 1 or (1 - (v1 - 0.42) / 0.58)^1.45)

	if v17 <= 0.001 then
		return
	end

	local v18 = -math.floor(v5 * v10 * 0.12 * v1^0.75 + 0.5)
	local list4 = {}

	list4[#list4 + 1] = {
		cx = v6,
		cy = v7 + v18,
		r = v14 * 1.25 * v16
	}

	local v19 = {
		{
			-0.22,
			-0.15
		},
		{
			0.22,
			-0.15
		},
		{
			0,
			0.2
		}
	}

	for i, item in ipairs(v19) do
		list4[#list4 + 1] = {
			cx = math.floor(v6 + item[1] * v11 * v16 + 0.5),
			cy = math.floor(v7 + item[2] * v12 * v16 + v18 + 0.5),
			r = v14 * 0.95 * v16
		}
	end

	local v20 = fn1(math.floor((v4 + v5) / 5.5 + 0.5), 5, 8)

	for j = 1, v20 do
		local v21 = (j - 1) / v20 * math.pi * 2 + (fn109(j) - 0.5) * 0.25
		local v22 = 0.75 + 0.25 * fn109(j + 20)
		local v23 = 0.75 + 0.25 * fn109(j + 40)
		local v24 = v11 * v22 * (0.5 + 0.35 * v16)
		local v25 = v12 * v23 * (0.5 + 0.35 * v16)
		local sinA = math.sin(v1 * 15 + j * 1.7) * 0.6
		local cosA = math.cos(v1 * 13 + j * 1.9) * 0.5

		list4[#list4 + 1] = {
			cx = math.floor(v6 + math.cos(v21) * v24 + sinA + 0.5),
			cy = math.floor(v7 + math.sin(v21) * v25 + v18 + cosA + 0.5),
			r = v14 * (0.75 + 0.25 * fn109(j + 60)) * v16
		}
	end

	local v26 = 100000
	local v27 = -100000
	local v28 = 100000
	local v29 = -100000
	local grid = {}

	local function fn110(a9, a10)
		if not grid[a10] then
			grid[a10] = {}
		end

		if not grid[a10][a9] then
			grid[a10][a9] = true

			if a9 < v26 then
				v26 = a9
			end

			if a9 > v27 then
				v27 = a9
			end

			if a10 < v28 then
				v28 = a10
			end

			if a10 > v29 then
				v29 = a10
			end
		end
	end

	for k, item2 in ipairs(list4) do
		local cx = item2.cx
		local cy = item2.cy
		local v30 = item2.r
		local v31 = math.floor(v30 + 0.5)

		for i2 = -v31, v31 do
			local v32 = cy + i2

			for i3 = -v31, v31 do
				local v33 = cx + i3

				if i3 * i3 + i2 * i2 <= v30 * v30 then
					fn110(v33, v32)
				end
			end
		end
	end

	local v34 = {
		1,
		1,
		1,
		v17 * 0.95
	}
	local v35 = {
		1,
		0.88,
		0.45,
		v17
	}

	love.graphics.push("all")
	love.graphics.setShader()
	love.graphics.setBlendMode("alpha", "alphamultiply")
	love.graphics.translate(a2 or 0, a3 or 0)
	love.graphics.rotate(a4 or 0)
	love.graphics.scale(a5 or 1, a6 or 1)
	love.graphics.translate(-(a7 or 0), -(a8 or 0))

	if v28 <= v29 and v26 <= v27 then
		love.graphics.setColor(v34[1], v34[2], v34[3], v34[4])

		for i4 = v28, v29 do
			local v36 = grid[i4]

			if v36 then
				local v37 = false
				local v38

				for i5 = v26, v27 + 1 do
					local v39 = v36[i5]

					if v39 and not v37 then
						v37 = true
						v38 = i5
					elseif not v39 and v37 then
						v37 = false

						love.graphics.rectangle("fill", v38, i4, i5 - v38, 1)
					end
				end
			end
		end
	end

	for i6 = 1, 3 do
		local v40 = fn109(i6 + 110) * math.pi * 2
		local v41 = (v11 + v12) * 0.5 * (0.65 + v1 * 1.2)
		local v42 = math.floor(v6 + math.cos(v40) * v41 + 0.5)
		local v43 = math.floor(v7 + math.sin(v40) * v41 + v18 * 1.2 + 0.5)
		local v44 = v17 * math.max(0, 1 - v1 * 1.3)

		if v44 > 0.05 then
			love.graphics.setColor(v34[1], v34[2], v34[3], v44)
			love.graphics.rectangle("fill", v42, v43, 1, 1)
		end
	end

	local v45 = fn1(math.sin(v1 * math.pi)^1.2, 0, 1) * v17

	if v45 > 0.05 then
		for i7 = 1, 3 do
			local v46 = fn109(i7 + 150) * math.pi * 2
			local v47 = (v11 + v12) * 0.5 * (0.45 + v1 * 1.45)
			local v48 = math.floor(v6 + math.cos(v46) * v47 + 0.5)
			local v49 = math.floor(v7 + math.sin(v46) * v47 + v18 * 1.3 + 0.5)

			love.graphics.setColor(v35[1], v35[2], v35[3], v45 * 0.85)
			love.graphics.rectangle("fill", v48 - 1, v49, 3, 1)
			love.graphics.rectangle("fill", v48, v49 - 1, 1, 3)
			love.graphics.setColor(1, 1, 1, v45)
			love.graphics.rectangle("fill", v48, v49, 1, 1)
		end
	end

	love.graphics.pop()
end

function M.drawUnitScalePoof(opts, img, a1, a2, a3, a4, a5, a6, a7, a8)
	return fn66(opts, img, a1, a2, a3, a4, a5, a6, a7, a8)
end

function M.drawImpExplosion(fx)
	if not fx or not love or not love.graphics then
		return
	end

	local v1 = math.max(0, tonumber(fx.t) or 0)
	local dur = math.max(0.01, tonumber(fx.dur) or 0.42)
	local prevBlend, prevAlphaMode = love.graphics.getBlendMode()

	love.graphics.setBlendMode("alpha", "alphamultiply")

	local ImpExplosion = require("src.game.projectiles").imp_explosion

	ImpExplosion.forEachRect(v1, dur, function(a1, a2, a3, a4, a5, a6, a7, a8)
		local v2, v3, v4, v5 = ImpExplosion.getWorldRect(fx, a1, a2, a3, a4)

		love.graphics.setColor(a5, a6, a7, a8)
		love.graphics.rectangle("fill", v2, v3, v4, v5)
	end)

	if not prevAlphaMode then
		love.graphics.setBlendMode(prevBlend)
	else
		love.graphics.setBlendMode(prevBlend, prevAlphaMode)
	end

	love.graphics.setColor(1, 1, 1, 1)
end

function M.drawImpExplosionDebug(fx)
	if not fx or not love or not love.graphics then
		return
	end

	local ImpExplosion = require("src.game.projectiles").imp_explosion
	local frameInfo = ImpExplosion.getFrameInfo(fx.t, fx.dur)

	if not frameInfo then
		return
	end

	local v1 = math.floor((fx.x or 0) + 0.5)
	local v2 = math.floor((fx.y or 0) + 0.5)
	local v3
	local v4
	local v5
	local v6
	local v7 = 0
	local prevR, prevG, prevB, prevA = love.graphics.getColor()
	local prevBlend, prevAlphaMode = love.graphics.getBlendMode()
	local prevLineWidth = love.graphics.getLineWidth()

	love.graphics.setBlendMode("alpha", "alphamultiply")
	ImpExplosion.forEachResolvedPixel(fx.t, fx.dur, function(a1, a2, a3, a4, a5, a6, a7)
		if not a6 or a6 <= 0 then
			return
		end

		local v17, v18, v19, v20 = ImpExplosion.getWorldRect(fx, a1, a2, 1, 1)
		local v21 = v17 + v19
		local v22 = v18 + v20

		if not a7 then
			love.graphics.setColor(0.62, 0.7, 0.76, 0.2 * a6)
		else
			v3 = v3 and math.min(v3, v17) or v17
			v4 = v4 and math.min(v4, v18) or v18
			v5 = v5 and math.max(v5, v21) or v21
			v6 = v6 and math.max(v6, v22) or v22

			local v23 = math.max(math.abs(v17 - v1), math.abs(v21 - v1))
			local v24 = math.max(math.abs(v18 - v2), math.abs(v22 - v2))

			v7 = math.max(v7, v23 * v23 + v24 * v24)

			love.graphics.setColor(1, 0.12, 0.1, 0.42 * a6)
		end

		love.graphics.rectangle("fill", v17, v18, v19, v20)
	end)

	if v3 then
		local v8 = 1
		local v9 = 0.18
		local v10 = 0.14
		local v11 = math.ceil(math.sqrt(v7))

		love.graphics.setLineWidth(1)
		love.graphics.setColor(1, 0.22, 0.24, 0.95)
		love.graphics.line(v1 - 3, v2, v1 + 3, v2)
		love.graphics.line(v1, v2 - 3, v1, v2 + 3)

		local formatted = string.format("임프 피해 판정  프레임 %d  반경 %d  빨간 영역만", frameInfo, v11)
		local prevFont = love.graphics.getFont()
		local v12 = FontResolver.developerFont(prevFont)

		love.graphics.setFont(v12)

		local v13 = math.max(1, (v12 and v12:getWidth(formatted) or 112) + 4)
		local v14 = math.max(1, (v12 and v12:getHeight() or 9) + 2)

		love.graphics.setColor(0.04, 0.04, 0.05, 0.82)
		love.graphics.rectangle("fill", v3, v4 - v14 - 1, v13, v14)
		love.graphics.setColor(v8, v9, v10, 1)
		love.graphics.print(formatted, v3 + 2, v4 - v14)
		love.graphics.setFont(prevFont)
	end

	for i, hitContact in ipairs(fx.hitContacts or {}) do
		if hitContact.x and hitContact.y then
			local v15 = math.floor(hitContact.x)
			local v16 = math.floor(hitContact.y)

			love.graphics.setColor(1, 0.92, 0.16, 0.95)
			love.graphics.rectangle("line", v15 - 1.5, v16 - 1.5, 3, 3)
			love.graphics.line(v15 - 3, v16, v15 + 3, v16)
			love.graphics.line(v15, v16 - 3, v15, v16 + 3)
		end
	end

	love.graphics.setLineWidth(prevLineWidth)

	if not prevAlphaMode then
		love.graphics.setBlendMode(prevBlend)
	else
		love.graphics.setBlendMode(prevBlend, prevAlphaMode)
	end

	love.graphics.setColor(prevR, prevG, prevB, prevA)
end

local function fn67(opts, img, a1, a2, a3, a4, a5, a6, a7)
	local qx, qy, qw, qh = a1:getViewport()
	local v1 = math.abs(a4 or 1)
	local v2 = math.abs(a5 or 1)
	local v3 = fn56 and fn56(opts, img)
	local idle = v3 and v3.bounds and v3.bounds.idle and v3.bounds.idle[1] or opts and opts.bounds and opts.bounds.idle and opts.bounds.idle[1]

	if idle and (idle.w or 0) > 0 and (idle.h or 0) > 0 then
		local v4 = idle.x or 0
		local v5 = idle.y or 0
		local v6 = idle.w or qw
		local v7 = idle.h or qh
		local v8 = a2 + (v4 + v6 * 0.5 - (a6 or 0)) * a4
		local v9 = a3 + (v5 + v7 * 0.5 - (a7 or 0)) * a5
		local v10 = v6 * v1
		local v11 = v7 * v2

		return v8, v9, v10, v11
	end

	if opts and opts._bodyColX and opts._bodyColY and (opts._bodyColW or 0) > 0 and (opts._bodyColH or 0) > 0 then
		return opts._bodyColX + opts._bodyColW * 0.5, opts._bodyColY + opts._bodyColH * 0.5, opts._bodyColW, opts._bodyColH
	end

	local v12 = a2 + (qw * 0.5 - (a6 or 0)) * a4
	local v13 = a3 + (qh * 0.5 - (a7 or 0)) * a5

	return v12, v13, qw * v1 * 0.45, qh * v2 * 0.5
end

local function fn68(unit, img, a1, a2, a3, a4, a5, a6, a7, a8)
	local spaceKnightBurn = unit and unit._spaceKnightBurn

	if spaceKnightBurn and require("src.ui.effects").space_knight.replaces(unit) then
		return
	end

	if not spaceKnightBurn or not img or not a1 then
		return
	end

	local v1 = fn1(tonumber(spaceKnightBurn.u) or 0, 0, 1)

	if v1 <= 0.01 then
		return
	end

	local v2, v3, v4, v5 = fn67(unit, img, a1, a2, a3, a5, a6, a7, a8)
	local v6 = math.floor(v2)
	local v7 = math.floor(v3)
	local now = love.timer.getTime()
	local prevBlend, prevAlphaMode = love.graphics.getBlendMode()
	local prevR, prevG, prevB, prevA = love.graphics.getColor()
	local facing = unit and unit.facing or a5 and a5 < 0 and -1 or 1

	if facing == 0 then
		facing = -1
	end

	local v8 = -facing
	local shader = fn37()

	if shader then
		local prevShader = love.graphics.getShader()
		local qx, qy, qw, qh = a1:getViewport()

		love.graphics.setBlendMode("alpha", "alphamultiply")
		love.graphics.setShader(shader)
		fn3(shader, "u_time", now)
		fn3(shader, "u_heat", v1)
		fn3(shader, "u_flash", fn1(tonumber(spaceKnightBurn.flash) or 0, 0, 1) * 0.75)
		fn3(shader, "u_dir", facing)
		fn3(shader, "u_quadRect", fn50(img, a1))
		fn3(shader, "u_frameSize", {
			qw,
			qh
		})
		love.graphics.setColor(1, 1, 1, prevA)
		love.graphics.draw(img, a1, a2, a3, a4 or 0, a5, a6, a7, a8)
		love.graphics.setShader(prevShader)
	end

	love.graphics.setBlendMode("add", "alphamultiply")

	local v9 = math.floor(v6 + facing * (v4 * 0.32))
	local v10 = math.floor(v7 + 1)

	if not (v1 <= 0.22) then
		local v11 = fn1((v1 - 0.2) / 0.8, 0, 1)

		for i = 1, 2 do
			local v12 = a2 + v8 * math.floor(i * 10 * v11)
			local v13 = v11 * (0.42 - i * 0.14)

			love.graphics.setColor(0.22, 0.75, 1, v13)
			love.graphics.draw(img, a1, v12, a3, a4 or 0, a5, a6, a7, a8)
		end

		local v14 = v11 * (0.9 + 0.1 * math.sin(now * 24))

		love.graphics.setColor(1, 0.92, 0.4, v14 * 0.9)
		love.graphics.rectangle("fill", v9 - 1, v10 - 2, 2, 5)
		love.graphics.setColor(1, 1, 1, v14)
		love.graphics.rectangle("fill", v9, v10 - 1, 1, 3)

		local v15 = math.floor(8 * v11)

		love.graphics.setColor(0.35, 0.85, 1, v14 * 0.85)
		love.graphics.line(v9, v10, v9 + facing * v15, v10)

		local v16 = math.floor(v7 + v5 * 0.5 + 1)

		for j = 1, 4 do
			local v17 = math.floor((8 + j * 6) * v11)
			local v18 = v6 + v8 * (math.floor(j * 7 * v11) + 6)
			local v19 = v11 * (0.85 - j * 0.15)

			love.graphics.setColor(1, 0.95, 0.6, v19)

			local v20 = v8 > 0 and v18 or v18 - v17

			love.graphics.rectangle("fill", v20, v16 - j % 2, v17, 1)
		end
	else
		local v21 = fn1(v1 / 0.2, 0, 1)

		love.graphics.setColor(1, 0.9, 0.35, v21 * 0.9)
		love.graphics.rectangle("fill", v9 - 1, v10 - 1, 3, 3)
		love.graphics.setColor(1, 1, 1, v21)
		love.graphics.rectangle("fill", v9, v10, 1, 1)
	end

	if prevAlphaMode then
		love.graphics.setBlendMode(prevBlend, prevAlphaMode)
	else
		love.graphics.setBlendMode(prevBlend)
	end

	love.graphics.setColor(prevR, prevG, prevB, prevA)
end

local function fn69(unit)
	if not unit or unit.alive == false or unit.dying then
		return 0, 0
	end

	local v1 = 0
	local v2 = 0

	for i = 1, 3 do
		local v3

		if i == 1 then
			v3 = unit._spaceHunterGravityRange

			if v3 and require("src.ui.effects").space_hunter.replaces(v3) then
				v3 = nil
			end
		else
			v3 = i == 2 and unit._suppressiveRound or unit._shatterCannon

			if v3 and require("src.ui.effects").space_hunter.replacesSkill(v3) then
				v3 = nil
			end
		end

		local v4 = math.max(0, tonumber(v3 and v3.t) or 0)

		if v4 > 0 then
			local dur = math.max(0.01, tonumber(v3.dur) or v4)
			local v5 = math.max(0, dur - v4)

			v1 = math.max(v1, math.min(fn2(fn1(v5 / 0.22, 0, 1)), fn2(fn1(v4 / 0.45, 0, 1))))
			v2 = math.max(v2, fn1((tonumber(v3.hitT) or 0) / 0.34, 0, 1))
		end
	end

	return v1, v2
end

local function fn70(opts, img, a1, a2, a3, a4, a5, a6, a7, a8)
	if not img or not a1 then
		return
	end

	local v1, v2 = fn69(opts)

	if v1 <= 0.004 then
		return
	end

	local shader = fn36()

	if not shader then
		return
	end

	local qx, qy, qw, qh = a1:getViewport()
	local prevShader = love.graphics.getShader()
	local prevBlend, prevAlphaMode = love.graphics.getBlendMode()
	local prevR, prevG, prevB, prevA = love.graphics.getColor()

	love.graphics.setBlendMode("alpha", "alphamultiply")
	love.graphics.setShader(shader)
	fn3(shader, "u_time", love.timer.getTime())
	fn3(shader, "u_strength", v1)
	fn3(shader, "u_flash", v2 * 0.85)
	fn3(shader, "u_quadRect", fn50(img, a1))
	fn3(shader, "u_frameSize", {
		qw,
		qh
	})
	love.graphics.setColor(1, 1, 1, prevA)
	love.graphics.draw(img, a1, a2, a3, a4 or 0, a5, a6, a7, a8)
	love.graphics.setShader(prevShader)
	love.graphics.setBlendMode(prevBlend, prevAlphaMode)
	love.graphics.setColor(prevR, prevG, prevB, prevA)
end

local function fn71(opts, img, a1, a2, a3, a4, a5, a6, a7)
	if not a1 then
		return
	end

	local v1, v2 = fn69(opts)

	if v1 <= 0.004 then
		return
	end

	local v3, v4, v5, v6 = fn67(opts, img, a1, a2, a3, a4, a5, a6, a7)
	local v7 = math.floor(v3)
	local v8 = math.floor(v4)
	local now = love.timer.getTime()
	local prevBlend, prevAlphaMode = love.graphics.getBlendMode()
	local prevR, prevG, prevB, prevA = love.graphics.getColor()
	local v9 = math.max(6, math.floor(v5 * 0.5 + 2))
	local v10 = math.max(8, math.floor(v6 * 0.5 + 2))

	love.graphics.setBlendMode("add", "alphamultiply")

	local v11 = (tonumber(opts.id) or tonumber(opts.spawnIndex) or 1) * 23 + 47

	for i = 1, 4 do
		local sinA = math.sin(v11 * 11.17 + i * 31.41) * 43758.5453
		local v12 = sinA - math.floor(sinA)
		local v13 = (now * (1.6 + v12 * 0.8) + v12) % 1
		local v14 = math.floor(v7 + (v12 * 2 - 1) * (v9 * 0.9))
		local v15 = math.floor(v8 + v10 - v13 * (v10 * 2))
		local v16 = v1 * math.sin(v13 * math.pi) * 0.85

		love.graphics.setColor(1, 0.94, 0.4, v16)
		love.graphics.rectangle("fill", v14, v15, 2, 2)
		love.graphics.setColor(0.85, 0.45, 0.05, v16 * 0.5)
		love.graphics.rectangle("fill", v14, v15 + 2, 2, 1)
	end

	if v2 > 0.001 then
		local v17 = v2 * 0.95

		love.graphics.setColor(1, 1, 1, v17)
		love.graphics.rectangle("fill", v7 - 4, v8 - 1, 9, 3)
		love.graphics.rectangle("fill", v7 - 1, v8 - 4, 3, 9)
	end

	if prevAlphaMode then
		love.graphics.setBlendMode(prevBlend, prevAlphaMode)
	else
		love.graphics.setBlendMode(prevBlend)
	end

	love.graphics.setColor(prevR, prevG, prevB, prevA)
end

function M.drawUnitOverdrivePost(opts, img, a1, a2, a3, a4, a5, a6, a7, a8)
	if not opts then
		return
	end

	if opts.endlessElite or opts.endlessBoss then
		require("src.ui.effects").endless_look.drawPost(opts, img, a1, a2, a3, a4, a5, a6, a7, a8)
	end

	local v1 = math.abs(a5 or 1)
	local v2 = math.abs(a6 or 1)

	if opts.skill and (opts.skill.kind == "CleansingWave" or opts.skill.kind == "TripleTide") and opts.anim then
		require("src.ui.effects").cleansing_wave.drawCaster(opts, img, a1, a2, a3, a5, a6, a7, a8, "over")
	end

	if (opts.skin == "DeceiverForm2" or opts.deceiverForm == 2 or opts.form == 2 or opts._deceiverChanged == true) and img and a1 then
		local now = love.timer.getTime()
		local prevBlend, prevAlphaMode = love.graphics.getBlendMode()
		local prevR, prevG, prevB, prevA = love.graphics.getColor()

		love.graphics.setBlendMode("add", "alphamultiply")

		local v3 = fn38()

		if v3 then
			love.graphics.setShader(v3)

			local v4 = 0.14 + 0.06 * math.sin(now * 4)

			v3:send("u_color", {
				0.9,
				0.1,
				0.2,
				v4
			})

			if v3:hasUniform("u_grayscale") then
				v3:send("u_grayscale", 0)
			end

			if v3:hasUniform("u_ts_active") then
				v3:send("u_ts_active", false)
			end

			love.graphics.draw(img, a1, a2, a3, a4 or 0, a5, a6, a7, a8)
			love.graphics.setShader()
		end

		love.graphics.setBlendMode(prevBlend, prevAlphaMode)
		love.graphics.setColor(prevR, prevG, prevB, prevA)
	end

	if (opts.guardThrustSlow and (opts.guardThrustSlow.dur or 0) > 0 or opts.observerSlow and (opts.observerSlow.dur or 0) > 0 or opts.gazerAtkDown and (opts.gazerAtkDown.dur or 0) > 0) and img and a1 then
		local v5 = opts.gazerAtkDown and (opts.gazerAtkDown.dur or 0) > 0 and "gazer" or "observer"

		M.drawSlowDebuffOverlay(img, a1, a2, a3, a4, a5, a6, a7, a8, 1, v5)
	end

	if opts and ((opts.bindingT or 0) > 0 or (opts._ankleTrapT or 0) > 0 or (opts._gateNetT or 0) > 0) and img and a1 then
		local now2 = love.timer.getTime()
		local prevBlend2, prevAlphaMode2 = love.graphics.getBlendMode()
		local prevR2, prevG2, prevB2, prevA2 = love.graphics.getColor()

		love.graphics.setBlendMode("alpha", "alphamultiply")

		local v6 = fn34()

		love.graphics.setShader(v6)
		v6:send("u_time", now2)
		love.graphics.setColor(1, 1, 1, 1)
		love.graphics.draw(img, a1, a2, a3, a4 or 0, a5, a6, a7, a8)
		love.graphics.setShader()
		love.graphics.setBlendMode(prevBlend2, prevAlphaMode2)
		love.graphics.setColor(prevR2, prevG2, prevB2, prevA2)
	end

	if opts and (opts.overloadShockT or 0) > 0 and img and a1 then
		local now3 = love.timer.getTime()
		local prevBlend3, prevAlphaMode3 = love.graphics.getBlendMode()
		local prevR3, prevG3, prevB3, prevA3 = love.graphics.getColor()
		local v7 = fn35()

		love.graphics.setShader(v7)
		v7:send("u_time", now3 + (opts.x or 0) * 0.013 + (opts.y or 0) * 0.017)
		love.graphics.setBlendMode("add", "alphamultiply")
		love.graphics.setColor(1, 1, 1, 1)
		love.graphics.draw(img, a1, a2, a3, a4 or 0, a5, a6, a7, a8)
		love.graphics.setShader()
		love.graphics.setBlendMode(prevBlend3, prevAlphaMode3)
		love.graphics.setColor(prevR3, prevG3, prevB3, prevA3)
	end

	fn70(opts, img, a1, a2, a3, a4, a5, a6, a7, a8)
	fn68(opts, img, a1, a2, a3, a4, a5, a6, a7, a8)

	local reviving = opts.dying and opts.reviving or opts.revivedAlready
	local frameCount = _G.frameCount or 0

	if opts._lastOverdrivePostFrame == frameCount then
		if not opts._useManualCleanup and opts._render2Pushed then
			love.graphics.pop()

			opts._render2Pushed = false
		end

		return
	end

	opts._lastOverdrivePostFrame = frameCount

	fn66(opts, img, a1, a2, a3, a4, a5, a6, a7, a8)
	fn71(opts, img, a1, a2, a3, a5, a6, a7, a8)

	if (opts._spaceHunterGravityRange or opts._suppressiveRound or opts._shatterCannon) and a1 then
		require("src.ui.effects").space_hunter.drawMark(opts, img, a1, a2, a3, a5, a6, a7, a8, fn67(opts, img, a1, a2, a3, a5, a6, a7, a8))
	end

	if (opts._starlightTheft or opts._starlightReturn) and a1 then
		require("src.ui.effects").starlight_paladin.drawUnitFront(opts, img, a1, a2, a3, a5, a6, a7, a8, fn67(opts, img, a1, a2, a3, a5, a6, a7, a8))
	end

	if (opts._spaceWizardExchangeMotion or opts._spaceWizardLanded) and a1 then
		require("src.ui.effects").space_wizard.drawUnitFront(opts, img, a1, a2, a3, a5, a6, a7, a8, fn67(opts, img, a1, a2, a3, a5, a6, a7, a8))
	end

	if opts._victorySignalFX or opts._victorySignalT or opts.skill and opts.skill.kind == "VictorySignal" then
		require("src.ui.effects").victory_signal.draw(opts, fn56(opts, img), a1, a2, a3, a4, a5, a6, a7, a8)
	end

	if opts.skill and opts.skill.kind == "CallOfThePlains" then
		require("src.ui.effects").call_of_the_plains.draw(opts, fn56(opts, img), a2, a3, a4, a5, a6, a7, a8)
	end

	if opts.skill and opts.skill.kind == "CrushingCounter" then
		require("src.ui.effects").crushing_counter.draw(opts, fn56(opts, img), a1, a2, a3, a4, a5, a6, a7, a8)
	end

	if opts.skill and opts.skill.kind == "BurstThrust" then
		require("src.ui.effects").burst_thrust.draw(opts, fn56(opts, img), a1, a2, a3, a4, a5, a6, a7, a8)
	end

	if opts.skill and opts.skill.kind == "ShatterCannon" then
		require("src.ui.effects").shatter_cannon.drawCharge(opts, fn56(opts, img), a1, a2, a3, a4, a5, a6, a7, a8)
	end

	if reviving then
		local prevR4, prevG4, prevB4, prevA4 = love.graphics.getColor()

		love.graphics.setColor(1, 1, 1, 1)

		local grade = opts.grade or "normal"
		local v8 = s52[grade]
		local sym = opts.sym or opts.symbol
		local v9 = sym == "W" or sym == "S" or sym == "A" or sym == "H" or sym == "M" or sym == "D"
		local v10 = false

		if v9 and v8 then
			local v11 = fn43()

			love.graphics.setShader(v11)

			v10 = true

			if sym ~= "D" then
				v11:send("u_swapClothesH", false)
				v11:send("u_swapCloak", false)
			else
				v11:send("u_swapClothesH", true)
				v11:send("u_srcClothesH", {
					0.596,
					0.847,
					0.973
				})
				v11:send("u_dstClothesH", v8.clothesH or v8.clothes)

				if v8.cloakH then
					v11:send("u_swapCloak", true)
					v11:send("u_srcCloakH", {
						0.816,
						0.063,
						0
					})
					v11:send("u_srcCloakC", {
						0.565,
						0.063,
						0
					})
					v11:send("u_dstCloakH", v8.cloakH)
					v11:send("u_dstCloakC", v8.cloak)
				else
					v11:send("u_swapCloak", false)
				end
			end

			v11:send("u_srcClothes", {
				0.376,
				0.596,
				0.91
			})
			v11:send("u_srcShadow", {
				0.251,
				0.345,
				0.753
			})
			v11:send("u_dstClothes", v8.clothes)
			v11:send("u_dstShadow", v8.shadow)

			if v8.ironHighlight then
				v11:send("u_swapIron", true)
				v11:send("u_srcIronH", {
					0.71,
					0.839,
					0.871
				})
				v11:send("u_srcIronC", {
					0.549,
					0.678,
					0.776
				})
				v11:send("u_srcIronS", {
					0.353,
					0.482,
					0.58
				})
				v11:send("u_dstIronH", v8.ironHighlight)
				v11:send("u_dstIronC", v8.ironColor)
				v11:send("u_dstIronS", v8.ironShadow)
			else
				v11:send("u_swapIron", false)
			end

			v11:send("u_tolerance", 0.01)
			v11:send("u_judgementActive", false)

			if v11:hasUniform("u_poisonStrength") then
				v11:send("u_poisonStrength", 0)
			end

			if v11:hasUniform("u_chillStrength") then
				v11:send("u_chillStrength", 0)
			end
		end

		love.graphics.draw(img, a1, a2, a3, a4 or 0, a5, a6, a7, a8)

		if v10 then
			love.graphics.setShader()
		end

		if not opts._twinStarBarrierActive and opts.hitFlash and opts.hitFlash.t and opts.hitFlash.t < (opts.hitFlash.dur or 0.16) then
			local v12 = (1 - math.max(0, math.min(1, opts.hitFlash.t / (opts.hitFlash.dur or 0.16)))) * (Constants and Constants.ui and Constants.ui.battle and Constants.ui.battle.hitFlashMaxAlpha or 0.6)
			local v13 = fn38()

			if v13 then
				local color = opts.hitFlash.color
				local v14 = 1
				local v15 = 1
				local v16 = 1
				local v17 = 1

				if type(color) == "table" then
					v14 = color[1] or v14
					v15 = color[2] or v15
					v16 = color[3] or v16
					v17 = color[4] or v17
				end

				love.graphics.setShader(v13)
				v13:send("u_color", {
					v14,
					v15,
					v16,
					v12 * v17
				})
				love.graphics.draw(img, a1, a2, a3, a4 or 0, a5, a6, a7, a8)
				love.graphics.setShader()
			end
		end

		fn60(opts, img, a1, a2, a3, a4 or 0, a5, a6, a7, a8)
		love.graphics.setColor(prevR4, prevG4, prevB4, prevA4)
	end

	local ui = _G.ui
	local v18 = false

	if ui and ui.tooltip and ui.tooltip.isHighlighted then
		if ui.tooltip:isHighlighted(opts.isEnemy and "enemy" or "ally", opts) then
			v18 = true
		elseif ui.tooltip:isHighlighted("roster", opts) then
			v18 = true
		end
	end

	if v18 then
		local grade2 = opts.grade or "normal"
		local v19 = {
			1,
			1,
			1,
			1
		}
		local v20 = false

		if ui.tooltip and ui.tooltip._heldRef == opts and ui.tooltip._predTarget then
			v20 = true
		end

		if v20 then
			v19 = {
				0.7,
				0.4,
				1,
				1
			}
		elseif opts.jackpot5th == true then
			v19 = {
				prism = true
			}
		elseif grade2 == "advanced" then
			v19 = {
				0.5,
				1,
				0.6,
				1
			}
		elseif grade2 == "rare" then
			v19 = {
				0.5,
				0.8,
				1,
				1
			}
		elseif grade2 == "legendary" then
			v19 = {
				1,
				0.9,
				0.4,
				1
			}
		end

		if ui.tooltip.drawOutlineImage then
			ui.tooltip:drawOutlineImage(img, a2, a3, a5, a6, a7, a8, v19, false, nil, nil, nil, nil, nil, a1, opts, fn56(opts, img))
		end
	end

	if opts.reviving and not (opts.hitFlash and opts.hitFlash.t < (opts.hitFlash.dur or 0.16)) then
		local now4 = love.timer.getTime()
		local sinA = math.sin(now4 * 22) * 0.5 + 0.5
		local v21 = 0.2 + (opts.anim and opts.anim.reverse and 0.6 or 0.4) * sinA

		love.graphics.setBlendMode("add")

		local v22 = 0.85 + 0.15 * love.math.noise(now4 * 15)

		love.graphics.setColor(v22, v22, v22 * 0.8, v21)
		love.graphics.draw(img, a1, a2, a3, a4 or 0, a5, a6, a7, a8)
		love.graphics.setBlendMode("alpha")
	end

	if opts._overdriveActive then
		local overdriveAuraT = opts._overdriveAuraT or 0
		local v23 = 0.28 + 0.42 * (math.sin(overdriveAuraT * 18) * 0.5 + 0.5)

		love.graphics.setBlendMode("add")
		love.graphics.setColor(1, 0.32, 0, v23)
		love.graphics.draw(img, a1, a2, a3, a4 or 0, a5, a6, a7 or 0, a8 or 0)
		love.graphics.setBlendMode("alpha")
	end

	if (opts.enlargeScale or 0) > 1.001 then
		local now5 = love.timer.getTime()
		local v24 = 0.05 + 0.15 * (math.sin(now5 * 5) * 0.5 + 0.5)

		love.graphics.setBlendMode("add")
		love.graphics.setColor(1, 0.84, 0, v24)
		love.graphics.draw(img, a1, a2, a3, a4 or 0, a5, a6, a7 or 0, a8 or 0)
		love.graphics.setBlendMode("alpha")
	end

	fn62(opts, img, a1, a2, a3, a5, a6, a7, a8)
	fn63(opts, img, a1, a2, a3, a5, a6, a7, a8)

	if opts.side == "enemy" and s22 > 0 then
		local qx, qy, qw, qh = a1:getViewport()
		local v25 = qw / 2
		local v26 = qh / 2
		local v27 = 0
		local v28 = fn56(opts, img)
		local idle = v28 and v28.quads and v28.quads.idle and v28.quads.idle[1] or a1
		local v29, v30, v31 = fn57(v28, idle)

		if v29 then
			local v32

			v25, v32, v27 = v29, v30, v31
		end

		local v33 = a2 + (v25 - (a7 or 0)) * a5
		local v34 = a3 + (v27 - (a8 or 0)) * a6

		love.graphics.setLineStyle("smooth")

		for i = 1, 2 do
			local v35 = 0.85
			local v36 = (i - 1) * 0.5
			local v37 = (opts.id or 0) * 0.1
			local v38 = math.fmod(total * v35 + v36 + v37, 1)
			local sinA2 = math.sin(v38 * math.pi) * 0.8
			local v39 = v33 + (i - 1.5) * 10
			local v40 = v34 - 14 + v38 * 15

			love.graphics.setColor(1, 0.35, 0.35, sinA2)

			local v41 = 1.2
			local v42 = 3.5
			local v43 = 5
			local v44 = 3

			love.graphics.rectangle("fill", v39 - v41 / 2, v40 - v42 - v44, v41, v42)
			love.graphics.polygon("fill", v39 - v43 / 2, v40 - v44, v39 + v43 / 2, v40 - v44, v39, v40)
		end

		love.graphics.setColor(1, 1, 1, 1)
		love.graphics.setLineStyle("rough")
		love.graphics.setBlendMode("alpha")
	end

	local poison = opts.poison

	if poison and (poison.dur or 0) > 0 or (opts._poisonVisualT or 0) > 0 then
		local now6 = love.timer.getTime()
		local v45 = math.abs(a5 or 1)
		local v46 = math.abs(a6 or 1)
		local v47 = 0.2 + 0.3 * (math.sin(now6 * 8) * 0.5 + 0.5)
		local v48 = fn25()

		love.graphics.setShader(v48)

		local stacks = math.min(1, (poison and poison.stacks or 1) / 3)
		local v49 = 1 - 0.95 * stacks
		local v50 = 1 - 0.25 * stacks
		local v51 = 1 - 0.95 * stacks

		v48:send("u_tint", {
			v49,
			v50,
			v51
		})
		love.graphics.setBlendMode("multiply", "premultiplied")
		love.graphics.setColor(1, 1, 1, 1)
		love.graphics.draw(img, a1, a2, a3, a4 or 0, a5, a6, a7 or 0, a8 or 0)
		love.graphics.setShader()
		love.graphics.setBlendMode("add")
		love.graphics.setColor(0.02, 0.25 * stacks, 0.02, v47)
		love.graphics.draw(img, a1, a2, a3, a4 or 0, a5, a6, a7 or 0, a8 or 0)

		local v52, v53, v54 = fn65(opts, a1, a5, a6)
		local v55 = 4
		local v56 = (v54 or v45 * 20) * 0.45

		for j = 1, v55 do
			local v57 = (now6 * 0.55 + j * 0.25) % 1
			local v58 = v52 + math.sin(j * 15 + now6 * 2.5) * v56
			local v59 = v53 - v57 * 22 * v46
			local v60 = math.max(1.5, math.floor(3 * (1 - v57) * v45 + 0.5))

			love.graphics.setColor(0.1, 0.8, 0.1, 0.7 * (1 - v57))
			love.graphics.circle("fill", v58, v59, v60 * 0.5)
			love.graphics.setColor(0.4, 1, 0.4, 0.5 * (1 - v57))
			love.graphics.circle("fill", v58, v59, v60 * 0.2)
		end

		love.graphics.setBlendMode("alpha")
	end

	if opts.poisonHitFlash and not opts._twinStarBarrierActive then
		local v61 = 0.8 * (1 - fn1(opts.poisonHitFlash.t / opts.poisonHitFlash.dur, 0, 1))
		local v62 = fn38()

		if v62 then
			love.graphics.setShader(v62)
			v62:send("u_color", {
				0.1,
				1,
				0.1,
				v61
			})
			love.graphics.setBlendMode("add")
			love.graphics.setColor(1, 1, 1, 1)
			love.graphics.draw(img, a1, a2, a3, a4 or 0, a5, a6, a7 or 0, a8 or 0)
			love.graphics.setShader()
			love.graphics.setBlendMode("alpha")
		end
	end

	if opts.bleedHitFlash and not opts._twinStarBarrierActive then
		local v63 = 0.8 * (1 - fn1(opts.bleedHitFlash.t / opts.bleedHitFlash.dur, 0, 1))
		local v64 = fn38()

		if v64 then
			love.graphics.setShader(v64)
			v64:send("u_color", {
				0.95,
				0.02,
				0.1,
				v63
			})
			love.graphics.setBlendMode("add")
			love.graphics.setColor(1, 1, 1, 1)
			love.graphics.draw(img, a1, a2, a3, a4 or 0, a5, a6, a7 or 0, a8 or 0)
			love.graphics.setShader()
			love.graphics.setBlendMode("alpha")
		end
	end

	local v65
	local v66

	if opts.selfDestructing and opts.selfDestructT and opts.selfDestructDur then
		v65 = fn1(opts.selfDestructT / math.max(0.001, opts.selfDestructDur), 0, 1) * 0.95
		v66 = 0.8
	elseif opts.dying and (tonumber(opts.impExplosionDamage) or 0) > 0 then
		local impExplosionDelay = math.max(0.001, tonumber(opts.impExplosionDelay) or 0.25)
		local deathT = math.max(0, tonumber(opts.deathT) or 0)

		if not not opts._impExplosionTriggered then
			v65 = fn1(1 - (deathT - impExplosionDelay) / 0.12, 0, 1)
		else
			v65 = 0.15 + 0.85 * fn1(deathT / impExplosionDelay, 0, 1)
		end

		v66 = 1
	end

	if v65 and v65 > 0 then
		local v67 = fn38()

		if v67 then
			love.graphics.push("all")
			love.graphics.setShader(v67)
			v67:send("u_color", {
				1,
				1,
				v66,
				v65
			})
			love.graphics.setBlendMode("add")
			love.graphics.setColor(1, 1, 1, 1)
			love.graphics.draw(img, a1, a2, a3, a4 or 0, a5, a6, a7 or 0, a8 or 0)
			love.graphics.pop()
		end
	end

	if require("src.ui.effects").frost_freeze.active(opts) then
		require("src.ui.effects").frost_freeze.draw(opts, img, a1, a2, a3, a4, a5, a6, a7, a8)
	end

	if opts and (opts.stunT or 0) > 0 and not rawget(opts, "_skyward") and not require("src.game.combat").drowned_scepter.held(opts) and not require("src.game.combat").brimstone_gust.pushing(opts) and not require("src.ui.effects").frost_freeze.active(opts) then
		local prevR5, prevG5, prevB5, prevA5 = love.graphics.getColor()
		local v68 = a7 or 0
		local v69 = a8 or 0

		love.graphics.setColor(0.55, 0.55, 0.7, 0.6 * prevA5)
		love.graphics.draw(img, a1, a2, a3, a4 or 0, a5, a6, v68, v69)

		local now7 = love.timer.getTime() * 5
		local qx2, qy2, qw2, qh2 = a1:getViewport()
		local v70

		v70 = qh2 or 32

		local v71 = math.abs(a6 or 1)
		local v72 = a3 - v69 * a6 - 6
		local isSubclassMatch = opts and (opts.subclass == "플레어" or opts.subclassName == "플레어") and -2 or 0
		local v73

		if opts and opts.x then
			v73 = math.floor(opts.x + isSubclassMatch + 0.5)
		else
			v73 = a2 - v68 * a5 + qw2 * 0.5 * a5
		end

		love.graphics.setColor(1, 0.9, 0.2, prevA5)

		local v74 = 14
		local v75 = 5

		for k = 0, 2 do
			local v76 = now7 + k * (math.pi * 2 / 3)
			local v77 = v73 + math.cos(v76) * v74
			local v78 = v72 + math.sin(v76) * v75

			love.graphics.polygon("fill", v77, v78 - 3, v77 + 2, v78, v77, v78 + 3, v77 - 2, v78)
		end

		love.graphics.setColor(prevR5, prevG5, prevB5, prevA5)
	end

	if opts.sym ~= "W" or not opts.invuln or opts.dying or not fn24(opts, "amplify") then
		opts._amplifyShieldStampStart = nil
	else
		local isMiniSwordMan03 = opts.subclassName == "기사" or opts.subclass == "MiniSwordMan03" or opts.subclassKey == "MiniSwordMan03"

		if not opts._amplifyShieldStampStart then
			opts._amplifyShieldStampStart = love.timer.getTime()
		end

		local qx3, qy3, qw3, qh3 = a1:getViewport()
		local now8 = love.timer.getTime()
		local v79 = now8 - opts._amplifyShieldStampStart
		local v80 = 0.35
		local v81 = 1

		if v79 < v80 then
			local v82 = v79 / v80

			v81 = 1 + math.exp(-v82 * 8) * 0.7
		end

		local v83 = 0

		if v79 < 0.55 then
			v83 = (1 - v79 / 0.55) * 0.65
		end

		local v84 = 0.55 + 0.2 * math.sin(now8 * 6)
		local v85 = qw3 * v1
		local v86 = qh3 * v2
		local v87 = a5 >= 0 and 1 or -1
		local v88 = a2 + (qw3 * 0.5 - (a7 or 0)) * a5
		local v89 = a3 + (qh3 * 0.42 - (a8 or 0)) * a6
		local v90 = v88 + v87 * v85 * 0.12
		local v91 = v89 + v86 * 0.42
		local v92 = 1
		local imprints = opts.imprints or opts.imps or opts.unit and (opts.unit.imprints or opts.unit.imps)

		if imprints then
			for k2, v in pairs(imprints) do
				if v and v.id == "amplify" then
					v92 = tonumber(v.level) or 1

					break
				end
			end
		end

		local v93 = 1 + (v92 - 1) * 0.1
		local v94 = v85 * 0.05 * v81 * v93
		local v95 = v86 * 0.24 * v81 * v93
		local v96 = {
			v90 - v94,
			v91 - v95,
			v90 + v94,
			v91 - v95,
			v90 + v94,
			v91 + v95 * 0.65,
			v90 - v94,
			v91 + v95 * 0.5
		}

		love.graphics.setBlendMode("alpha")

		if isMiniSwordMan03 then
			local v97 = {
				v90 - v94,
				v91 - v95,
				v90 + v94,
				v91 - v95,
				v90 + v94,
				v91 + v95 * 0.6,
				v90,
				v91 + v95 * 0.82,
				v90 - v94,
				v91 + v95 * 0.6
			}
			local v98 = 0.75 + v84 * 0.25

			love.graphics.setColor(1, 0.78, 0.78, v98)
			love.graphics.polygon("fill", v97)

			if v83 > 0 then
				love.graphics.setColor(1, 0.88, 0.88, v83)
				love.graphics.polygon("fill", v97)
			end
		else
			love.graphics.setColor(1, 1, 1, 0.7 + v84 * 0.3)
			love.graphics.polygon("fill", v96)

			if v83 > 0 then
				love.graphics.setColor(1, 1, 1, v83)
				love.graphics.polygon("fill", v96)
			end
		end

		love.graphics.setColor(1, 1, 1, 1)
	end

	if not opts._useManualCleanup and opts._render2Pushed then
		love.graphics.pop()

		opts._render2Pushed = false
	end
end

function M.drawRosterSpawnScreenEdgeGlow(bf, ui)
	if not bf or not bf.rosterUnits then
		return
	end

	local v1
	local v2 = -1

	for i, rosterUnit in ipairs(bf.rosterUnits) do
		if rosterUnit and rosterUnit.firstSpawnSheetFx then
			local firstSpawnSheetFx = rosterUnit.firstSpawnSheetFx
			local frameDur = firstSpawnSheetFx.frameDur or 0.0875
			local frames = math.max(1, firstSpawnSheetFx.frames or 8)
			local v3 = math.max(0.0001, frameDur * frames)
			local v4 = fn1((firstSpawnSheetFx.t or 0) / v3, 0, 1)
			local sinA = math.sin(math.pi * v4)

			if v2 < sinA then
				v2 = sinA
				v1 = rosterUnit
			end
		end
	end

	if not v1 or v2 < 0.03 then
		return
	end

	local absorb = ui and ui.battle and ui.battle.absorb or ui and ui.absorb or {}
	local v5 = v1.grade == "prism"
	local v6 = fn26(v1.grade)
	local v7 = v6.hi[1] * 0.32 + v6.glow[1] * 0.68
	local v8 = v6.hi[2] * 0.32 + v6.glow[2] * 0.68
	local v9 = v6.hi[3] * 0.32 + v6.glow[3] * 0.68

	if v5 then
		v7, v8, v9 = 0.74, 0.48, 1
	end

	local v10 = ui and ui.virtual and ui.virtual.W
	local v11 = ui and ui.virtual and ui.virtual.H

	if not v10 or not v11 then
		v10, v11 = love.graphics.getDimensions()
	end

	local v12 = math.floor(v10 + 0.5)
	local v13 = math.floor(v11 + 0.5)
	local v14 = fn29(v12, v13)

	if not v14 then
		return
	end

	local width = v14:getWidth()
	local height = v14:getHeight()

	if width <= 0 or height <= 0 then
		return
	end

	local v15 = 2
	local v16 = -v15
	local v17 = -v15
	local v18 = (v12 + v15 * 2) / v12
	local v19 = (v13 + v15 * 2) / v13
	local v20 = (absorb.glowMaxRadiusPx or 15) + 16
	local glowFalloff = math.max(1.5, (absorb.glowFalloff or 1) * 1.55)
	local v21 = (absorb.glowAlpha or 0.9) * v2 * 1.12
	local v22 = (absorb.innerTintAlpha or 0.25) * v2 * 1.1
	local v23 = fn31(v12, v13, v20, glowFalloff)

	if not v23 then
		return
	end

	local prevBlend, prevAlphaMode = love.graphics.getBlendMode()

	love.graphics.setBlendMode("alpha", "alphamultiply")
	love.graphics.setShader()
	love.graphics.setColor(v7, v8, v9, v22)
	love.graphics.draw(v14, v16, v17, 0, v18, v19)
	love.graphics.setColor(1, 1, 1, 1)
	love.graphics.setBlendMode("add", "alphamultiply")

	local now = love.timer and love.timer.getTime and love.timer.getTime() or 0
	local glowPulseHz = absorb.glowPulseHz or 1.2
	local v24 = 0.6 + 0.4 * (math.sin(2 * math.pi * glowPulseHz * now) * 0.5 + 0.5)
	local v25 = v5 and fn27() or nil

	if not v25 then
		love.graphics.setShader()
		love.graphics.setColor(v7, v8, v9, v21 * v24)
	else
		love.graphics.setShader(v25)
		v25:send("u_time", now % 10000)
		v25:send("baseAlpha", v21)
		v25:send("pulse", v24)
		love.graphics.setColor(1, 1, 1, 1)
	end

	love.graphics.draw(v23, v16, v17, 0, v18, v19)
	love.graphics.setColor(1, 1, 1, 1)
	love.graphics.setShader()

	if prevAlphaMode ~= nil then
		love.graphics.setBlendMode(prevBlend, prevAlphaMode)
	else
		love.graphics.setBlendMode(prevBlend)
	end
end

function M.drawOverdriveState(a1, bf, a2)
	if not bf or not bf.allies then
		return
	end

	for i, item in ipairs(list) do
		if item.type == "slice" then
			local v1 = fn1(item.t / item.dur, 0, 1)
			local v2 = 0.9 * (1 - v1 * v1)
			local v3 = 24 + v1 * 12
			local v4 = 7 * (1 - v1)

			love.graphics.push()
			love.graphics.translate(item.x, item.y)
			love.graphics.setBlendMode("add")
			;(function(a3)
				love.graphics.push()
				love.graphics.rotate(a3)
				love.graphics.setColor(0.5, 0.05, 0.8, v2 * 0.4)
				love.graphics.polygon("fill", -v3 / 2, 0, 0, -v4 / 1.2, v3 / 2, 0, 0, v4 / 1.2)
				love.graphics.setColor(0.7, 0.15, 0.95, v2)
				love.graphics.polygon("fill", -v3 / 2.2, 0, 0, -v4 / 2.5, v3 / 2.2, 0, 0, v4 / 2.5)
				love.graphics.setColor(1, 1, 1, v2 * 0.9)
				love.graphics.rectangle("fill", math.floor(-v3 / 2 + 0.5), -0.5, math.floor(v3 + 0.5), 1)
				love.graphics.pop()
			end)(-math.pi * 0.25)
			love.graphics.setBlendMode("alpha")
			love.graphics.pop()
		elseif item.type == "soul_extract" then
			local v5 = fn1(item.t / item.dur, 0, 1)
			local v6 = 1 - v5 * v5
			local v7 = v5 < 0.2 and v5 / 0.2 or (1 - (v5 - 0.2) / 0.8)^2
			local v8 = math.floor(20 * v7 + 0.5)
			local v9 = math.floor(4 * v7 + 0.5)

			love.graphics.push()
			love.graphics.translate(item.x, item.y)
			love.graphics.setBlendMode("add")
			love.graphics.setColor(0.5, 0.05, 0.8, v6 * 0.4)
			love.graphics.polygon("fill", -v8 * 1.2, 0, 0, -v9 * 1.5, v8 * 1.2, 0, 0, v9 * 1.5)
			love.graphics.setColor(0.75, 0.25, 1, v6)
			love.graphics.polygon("fill", -v8, 0, 0, -v9, v8, 0, 0, v9)
			love.graphics.polygon("fill", -v9, 0, 0, -v8 * 0.6, v9, 0, 0, v8 * 0.6)
			love.graphics.setColor(1, 1, 1, v6 * 0.9)

			local v10 = math.floor(3 * v7 + 0.5)

			love.graphics.rectangle("fill", -v10, 0, v10 * 2, 1)
			love.graphics.rectangle("fill", 0, -v10, 1, v10 * 2)
			love.graphics.setBlendMode("alpha")
			love.graphics.pop()
		elseif item.type == "knockback" then
			local v11 = fn1(item.t / item.dur, 0, 1)
			local v12 = 0.9 * (1 - v11)
			local v13 = math.floor(1 + v11 * 10 + 0.5)
			local v14 = math.floor(item.x + 0.5)
			local v15 = math.floor(item.y + 0.5)

			love.graphics.setBlendMode("add")
			love.graphics.setColor(0.5, 0.7, 1, v12)
			love.graphics.rectangle("fill", v14 - v13, v15, v13 * 2, 1)
			love.graphics.rectangle("fill", v14, v15 - v13, 1, v13 * 2)

			local v16 = math.floor(v13 * 0.4 + 0.5)

			love.graphics.setColor(1, 1, 1, v12)
			love.graphics.rectangle("fill", v14 - v16, v15, v16 * 2, 1)
			love.graphics.rectangle("fill", v14, v15 - v16, 1, v16 * 2)
			love.graphics.setBlendMode("alpha")
		elseif item.type == "bash" then
			local v17 = fn1(item.t / item.dur, 0, 1)
			local v18 = 1 * (1 - v17)
			local v19 = math.floor(1 + v17 * 8 + 0.5)
			local v20 = math.floor(item.x + 0.5)
			local v21 = math.floor(item.y + 0.5)

			love.graphics.setBlendMode("add")
			love.graphics.setColor(1, 0.9, 0.3, v18)
			love.graphics.rectangle("fill", v20 - v19, v21, v19 * 2, 1)
			love.graphics.rectangle("fill", v20, v21 - v19, 1, v19 * 2)
			love.graphics.rectangle("fill", v20 - v19 + 2, v21 - v19 + 2, 1, 1)
			love.graphics.rectangle("fill", v20 + v19 - 2, v21 - v19 + 2, 1, 1)
			love.graphics.rectangle("fill", v20 - v19 + 2, v21 + v19 - 2, 1, 1)
			love.graphics.rectangle("fill", v20 + v19 - 2, v21 + v19 - 2, 1, 1)
			love.graphics.setColor(1, 1, 1, v18)
			love.graphics.rectangle("fill", v20 - 1, v21 - 1, 2, 2)
			love.graphics.setBlendMode("alpha")
		elseif item.type == "bleed_slash" then
			local v22 = fn1(item.t / item.dur, 0, 1)
			local v23 = 0.9 * (1 - v22 * v22)
			local v24 = 24 + v22 * 12
			local v25 = 7 * (1 - v22)

			love.graphics.push()
			love.graphics.translate(item.x, item.y)
			love.graphics.setBlendMode("add")

			local function fn109(a3)
				love.graphics.push()
				love.graphics.rotate(a3)
				love.graphics.setColor(1, 0.05, 0.15, v23 * 0.4)
				love.graphics.polygon("fill", -v24 / 2, 0, 0, -v25 / 1.2, v24 / 2, 0, 0, v25 / 1.2)
				love.graphics.setColor(1, 0.15, 0.25, v23)
				love.graphics.polygon("fill", -v24 / 2.2, 0, 0, -v25 / 2.5, v24 / 2.2, 0, 0, v25 / 2.5)
				love.graphics.setColor(1, 1, 1, v23 * 0.9)
				love.graphics.rectangle("fill", math.floor(-v24 / 2 + 0.5), -0.5, math.floor(v24 + 0.5), 1)
				love.graphics.pop()
			end

			fn109(math.pi * 0.25)
			fn109(-math.pi * 0.25)
			love.graphics.setBlendMode("alpha")
			love.graphics.pop()
		elseif item.type == "bleed_tick" then
			local v26 = fn1(item.t / item.dur, 0, 1)
			local v27 = 1 * (1 - v26)
			local v28 = math.floor(2 + v26 * 5 + 0.5)
			local v29 = math.floor(item.x + 0.5)
			local v30 = math.floor(item.y + v26 * 3 + 0.5)

			love.graphics.setBlendMode("add")
			love.graphics.setColor(1, 0.05, 0.1, v27 * 0.9)
			love.graphics.rectangle("fill", v29 - v28, v30, v28 * 2, 1)
			love.graphics.rectangle("fill", v29, v30 - v28, 1, v28 * 2)
			love.graphics.setColor(1, 0.6, 0.6, v27)
			love.graphics.rectangle("fill", v29 - 1, v30 - 1, 2, 2)
			love.graphics.setBlendMode("alpha")
		elseif item.type == "poison_tick" then
			local v31 = fn1(item.t / item.dur, 0, 1)
			local v32 = 1 * (1 - v31)
			local v33 = math.floor(3 + v31 * 6 + 0.5)
			local v34 = math.floor(item.x + 0.5)
			local v35 = math.floor(item.y + 0.5)

			love.graphics.setBlendMode("add")
			love.graphics.setColor(0, 1, 0, v32 * 0.9)
			love.graphics.rectangle("fill", v34 - v33, v35, v33 * 2, 1)
			love.graphics.rectangle("fill", v34, v35 - v33, 1, v33 * 2)
			love.graphics.setColor(0.9, 1, 0.9, v32)
			love.graphics.rectangle("fill", v34 - 1, v35 - 1, 2, 2)
			love.graphics.setBlendMode("alpha")
		elseif item.type == "blood_surge_hit" then
			local v36 = fn1(item.t / item.dur, 0, 1)
			local v37 = 0.95 * (1 - v36 * v36)
			local v38 = 10 + v36 * 8
			local v39 = 5 * (1 - v36)
			local v40 = math.floor(item.x + 0.5)
			local v41 = math.floor(item.y + 0.5)

			love.graphics.push()
			love.graphics.translate(v40, v41)
			love.graphics.setBlendMode("add")
			love.graphics.setColor(1, 0.05, 0.1, v37 * 0.5)
			love.graphics.polygon("fill", -v38 / 2, 0, 0, -v39 / 1.5, v38 / 2, 0, 0, v39 / 1.5)

			for j, item2 in ipairs({
				math.pi * 0.22,
				-math.pi * 0.22
			}) do
				love.graphics.push()
				love.graphics.rotate(item2)
				love.graphics.setColor(1, 0.12, 0.18, v37)
				love.graphics.polygon("fill", -v38 / 2.2, 0, 0, -v39 / 2.8, v38 / 2.2, 0, 0, v39 / 2.8)
				love.graphics.setColor(1, 0.85, 0.85, v37 * 0.85)
				love.graphics.rectangle("fill", math.floor(-v38 / 2 + 0.5), -0.5, math.floor(v38 + 0.5), 1)
				love.graphics.pop()
			end

			love.graphics.setColor(1, 1, 1, v37 * 0.9)
			love.graphics.rectangle("fill", v40 - 1 - v40, v41 - 1 - v41, 2, 2)
			love.graphics.setBlendMode("alpha")
			love.graphics.pop()
		elseif item.type == "blood_price_tick" then
			local v42 = fn1(item.t / item.dur, 0, 1)
			local v43 = 0.95 * (1 - v42)
			local v44 = math.floor(4 + v42 * 7 + 0.5)
			local v45 = math.floor(item.x + 0.5)
			local v46 = math.floor(item.y + 0.5)

			love.graphics.setBlendMode("add")
			love.graphics.setColor(0.65, 0.02, 0.06, v43 * 0.85)
			love.graphics.rectangle("fill", v45 - v44, v46, v44 * 2, 1)
			love.graphics.rectangle("fill", v45, v46 - v44, 1, v44 * 2)
			love.graphics.setColor(1, 0.1, 0.14, v43 * 0.55)
			love.graphics.rectangle("fill", v45 - v44 + 1, v46 - v44 + 1, 1, 1)
			love.graphics.rectangle("fill", v45 + v44 - 1, v46 - v44 + 1, 1, 1)
			love.graphics.rectangle("fill", v45 - v44 + 1, v46 + v44 - 1, 1, 1)
			love.graphics.rectangle("fill", v45 + v44 - 1, v46 + v44 - 1, 1, 1)

			local v47 = 4 + v42 * 6

			love.graphics.setColor(0.9, 0.08, 0.1, v43 * 0.35)
			love.graphics.circle("line", v45, v46, v47)
			love.graphics.setColor(1, 0.85, 0.85, v43 * 0.9)
			love.graphics.rectangle("fill", v45 - 1, v46 - 1, 2, 2)
			love.graphics.setBlendMode("alpha")
		elseif item.type == "blood_mist" then
			local v48 = fn1(item.t / item.dur, 0, 1)
			local v49 = (1 - v48)^1.6
			local v50 = item.s or 1
			local v51 = math.floor(item.x + 0.5)
			local v52 = math.floor(item.y + 0.5)

			love.graphics.setBlendMode("add")
			love.graphics.setColor(0.45, 0.01, 0.03, v49 * 0.85)

			local v53 = (10 + 18 * v48) * v50

			love.graphics.circle("fill", v51, v52, v53)
			love.graphics.setColor(1, 0.1, 0.14, v49 * 0.55)

			local v54 = (6 + 10 * v48) * v50

			love.graphics.circle("fill", v51, v52, v54)
			love.graphics.setColor(1, 0.18, 0.2, v49 * 0.55)

			local v55 = (14 + 22 * v48) * v50

			love.graphics.rectangle("fill", v51 - v55, v52, v55 * 2, 1)
			love.graphics.rectangle("fill", v51, v52 - v55, 1, v55 * 2)
			love.graphics.setBlendMode("alpha")
		elseif item.type == "blood_axe_trail" then
			local v56 = fn1(item.t / item.dur, 0, 1)
			local v57 = 0.95 * (1 - v56 * v56)
			local v58 = item.x
			local v59 = item.y
			local v60 = (item.dir or 1) >= 0 and 1 or -1

			love.graphics.push()
			love.graphics.translate(v58, v59)
			love.graphics.setBlendMode("add")

			local v61 = 64 + v56 * 18
			local v62 = 18 * (1 - v56) + 6
			local v63 = v60 * (-math.pi * 0.33)

			love.graphics.rotate(v63)
			love.graphics.setColor(0.2, 0, 0.02, v57 * 0.55)
			love.graphics.polygon("fill", -v61 / 2, 0, 0, -v62, v61 / 2, 0, 0, v62)
			love.graphics.setColor(0.65, 0.02, 0.06, v57 * 0.7)
			love.graphics.polygon("fill", -v61 / 2.2, 0, 0, -v62 / 1.8, v61 / 2.2, 0, 0, v62 / 1.8)
			love.graphics.setColor(1, 0.12, 0.16, v57 * 0.4)
			love.graphics.rectangle("fill", math.floor(-v61 / 2 + 0.5), -1, math.floor(v61 + 0.5), 2)
			love.graphics.setBlendMode("alpha")
			love.graphics.pop()
		elseif item.type == "blood_price_hit_x" then
			local v64 = fn1(item.t / item.dur, 0, 1)
			local v65 = 0.98 * (1 - v64 * v64)
			local v66 = item.s or 1
			local v67 = math.floor(item.x + 0.5)
			local v68 = math.floor(item.y + 0.5)

			love.graphics.push()
			love.graphics.translate(v67, v68)
			love.graphics.setBlendMode("add")

			local v69 = (30 + v64 * 10) * v66
			local v70 = 10 * (1 - v64) * v66 + 2

			for k, item3 in ipairs({
				math.pi * 0.25,
				-math.pi * 0.25
			}) do
				love.graphics.push()
				love.graphics.rotate(item3)
				love.graphics.setColor(0.25, 0, 0.02, v65 * 0.45)
				love.graphics.polygon("fill", -v69 / 2, 0, 0, -v70, v69 / 2, 0, 0, v70)
				love.graphics.setColor(1, 0.06, 0.1, v65 * 0.75)
				love.graphics.polygon("fill", -v69 / 2.2, 0, 0, -v70 / 1.8, v69 / 2.2, 0, 0, v70 / 1.8)
				love.graphics.setColor(1, 0.85, 0.85, v65 * 0.65)
				love.graphics.rectangle("fill", math.floor(-v69 / 2 + 0.5), -1, math.floor(v69 + 0.5), 2)
				love.graphics.pop()
			end

			love.graphics.setColor(1, 1, 1, v65 * 0.85)
			love.graphics.rectangle("fill", -2, -2, 4, 4)
			love.graphics.setBlendMode("alpha")
			love.graphics.pop()
		elseif item.type == "ruin_tick" then
			local v71 = fn1(item.t / item.dur, 0, 1)
			local v72 = 1 * (1 - v71)
			local v73 = math.floor(4 + v71 * 8 + 0.5)
			local v74 = math.floor(item.x + 0.5)
			local v75 = math.floor(item.y + 0.5)

			love.graphics.setBlendMode("add")
			love.graphics.setColor(0.7, 0.1, 1, v72 * 0.9)

			for i2 = -1, 1, 2 do
				for i3 = -1, 1, 2 do
					love.graphics.rectangle("fill", v74 + v73 * 0.3 * i2 - 1, v75 + v73 * 0.3 * i3 - 1, 2, 2)
				end
			end

			love.graphics.rectangle("fill", v74 - v73, v75, v73 * 2, 1)
			love.graphics.rectangle("fill", v74, v75 - v73, 1, v73 * 2)
			love.graphics.setColor(1, 0.4, 0.8, v72)
			love.graphics.rectangle("fill", v74 - 1, v75 - 1, 2, 2)
			love.graphics.setBlendMode("alpha")
		elseif item.type == "explosion" then
			require("src.ui.effects").self_destruct.draw(item)
			love.graphics.setBlendMode("alpha")
		elseif item.type == "fire_cone" then
			if Assets and Assets.projectiles and Assets.projectiles.FireCone then
				local FireCone = Assets.projectiles.FireCone
				local frames = math.floor(item.t / item.dur * FireCone.frames) + 1

				if frames < 1 then
					frames = 1
				end

				if frames > FireCone.frames then
					frames = FireCone.frames
				end

				love.graphics.setColor(1, 1, 1, 1)
				love.graphics.draw(FireCone.image, FireCone.quads[frames], math.floor(item.x), math.floor(item.y + 1), 0, 2, 2, FireCone.frameW / 2, FireCone.frameH / 2)
			end
		elseif item.type == "skyward" then
			require("src.ui.effects").skyward_strike.draw(item, true)
		elseif item.type == "meteor" then
			if item._drewDepth then
				item._drewDepth = nil
			else
				require("src.ui.effects").meteor.draw(item, true)
			end
		elseif item.type == "chain" then
			local v76 = fn1(item.t / item.dur, 0, 1)
			local v77 = 1 - v76
			local x1 = math.floor(item.x1 + 0.5)
			local y1 = math.floor(item.y1 + 0.5)
			local x2 = math.floor(item.x2 + 0.5)
			local y2 = math.floor(item.y2 + 0.5)
			local prevBlend, prevAlphaMode = love.graphics.getBlendMode()
			local prevLineWidth = love.graphics.getLineWidth()
			local prevR, prevG, prevB, prevA = love.graphics.getColor()

			love.graphics.setBlendMode("add")

			local v78 = fn1(v76 / 0.35, 0, 1)
			local v79 = fn1((v76 - 0.15) / 0.35, 0, 1)
			local v80 = x1 + (x2 - x1) * v78
			local v81 = y1 + (y2 - y1) * v78
			local v82 = x1 + (x2 - x1) * v79
			local v83 = y1 + (y2 - y1) * v79
			local now = love.timer.getTime()
			local v84 = item.x1 + item.y1 + math.floor(v76 * 15)
			local sinA = math.sin(now * 70 + v84) * 1.5
			local cosA = math.cos(now * 75 + v84) * 1.5

			love.graphics.setColor(1, 0.85, 0.1, v77 * 0.7)
			love.graphics.setLineWidth(4)
			love.graphics.line(v82, v83, v80 + sinA, v81 + cosA)
			love.graphics.setColor(1, 1, 1, v77)
			love.graphics.setLineWidth(1.8)
			love.graphics.line(v82, v83, v80 + sinA, v81 + cosA)

			if v78 > 0 and v78 < 1 then
				local v85 = 4.5

				love.graphics.setColor(1, 1, 1, v77)
				love.graphics.rectangle("fill", v80 - 1.7 + sinA, v81 - 1.7 + cosA, v85, v85)
				love.graphics.setColor(1, 0.8, 0, v77 * 0.5)
				love.graphics.rectangle("fill", v80 - 0.7 + sinA * 0.5, v81 - 0.7 + cosA * 0.5, 3, 3)
			end

			if v78 >= 1 then
				local v86 = 0.5
				local v87 = fn1((v76 - 0.35) / v86, 0, 1)

				if v87 < 1 then
					local v88 = 1 - (1 - v87) * (1 - v87)
					local v89 = math.floor((1 - v88) * 12 + 0.5)

					love.graphics.setColor(1, 1, 1, (1 - v88) * v77)

					if v89 > 0 then
						love.graphics.rectangle("fill", x2 - v89 / 2, y2 - v89 / 2, v89, v89)
					end

					local v90 = math.floor((1 - v88) * 8 + 0.5)

					if v90 > 0 then
						love.graphics.line(x2 - v90, y2 - v90, x2 + v90, y2 + v90)
						love.graphics.line(x2 + v90, y2 - v90, x2 - v90, y2 + v90)
					end
				end
			end

			if prevAlphaMode == nil then
				love.graphics.setBlendMode(prevBlend)
			else
				love.graphics.setBlendMode(prevBlend, prevAlphaMode)
			end

			love.graphics.setLineWidth(prevLineWidth or 1)
			love.graphics.setColor(prevR, prevG, prevB, prevA)
		elseif item.type == "execute" then
			if item.icon then
				love.graphics.setColor(1, 1, 1, 1)

				local v91 = item.t
				local dur = item.dur
				local v92 = 2
				local v93 = v92
				local v94 = 0.5
				local v95 = 0

				if v91 < 0.15 then
					v93 = v92 * (0.5 + v91 / 0.15 * 0.7)
				elseif v91 < 0.25 then
					v93 = v92 * (1.2 - (v91 - 0.15) / 0.1 * 0.2)
				else
					v93 = v92
				end

				local v96 = -15 * (v91 / dur)

				if v91 > dur - 0.3 then
					v94 = 0.5 * (1 - (v91 - (dur - 0.3)) / 0.3)
				end

				love.graphics.setColor(1, 1, 1, v94)

				local imgW, imgH = item.icon:getDimensions()

				love.graphics.draw(item.icon, math.floor(item.x - 6), math.floor(item.y + v96 - 25), 0, v93, v93, math.floor(imgW / 2), math.floor(imgH / 2))
				love.graphics.setColor(1, 1, 1, 1)
			end
		elseif item.type == "lifesteal" then
			require("src.ui.effects").lifesteal.draw(item)
		elseif item.type == "arcane_core" then
			if not _G._arcaneCoreLogged then
				print("[ARCANE_CORE] Rendering at", item.x, item.y, "State:", item.state)

				_G._arcaneCoreLogged = true
			end

			if item.state == nil then
				item.state = "spawn"
				item.stateT = 0
			end

			item.stateT = item.stateT + love.timer.getDelta()

			local v97 = 1

			if item.state == "spawn" then
				local stateT = math.floor(item.stateT / 0.08)

				if stateT >= 5 then
					item.state = "idle"
					item.stateT = 0
				else
					v97 = 1 + stateT
				end
			elseif item.state == "idle" then
				v97 = 11 + math.floor(item.stateT / 0.12) % 5
				item.canDamage = true

				if item.stateT >= (item.dur or 2) then
					item.state = "explode"
					item.stateT = 0
					item.canDamage = false
				end
			elseif item.state == "explode" then
				local stateT2 = math.floor(item.stateT / 0.08)

				if not (stateT2 >= 5) then
					v97 = 6 + stateT2
				else
					item.alive = false
				end
			end

			love.graphics.setBlendMode("alpha")

			local ArcaneCore = Assets and Assets.projectiles and Assets.projectiles.ArcaneCore

			if ArcaneCore then
				local quads = ArcaneCore.quads[v97]

				if quads then
					love.graphics.draw(ArcaneCore.image, quads, math.floor(item.x), math.floor(item.y), 0, 2, 2, 8, 8)
				end
			end
		elseif item.type == "shadow_suck" then
			local v98 = fn1(item.t / item.dur, 0, 1)

			love.graphics.setBlendMode("alpha")

			local v99 = {
				0.25,
				0.08,
				0.4
			}
			local v100 = {
				0.7,
				0.25,
				0.9
			}
			local v101 = {
				0.95,
				0.8,
				1
			}
			local pData = item.pData or {}

			for i4 = 1, #pData do
				local v102 = pData[i4]
				local countdown = (item.t - (v102.delay or 0)) / (item.dur * 0.7 * (v102.speedOffset or 1))

				if countdown > 0 and countdown < 1.1 then
					local v103 = fn1(countdown, 0, 1)
					local v104 = v103 * v103 * (3 - 2 * v103)
					local v105 = item.x2 - item.x1
					local v106 = item.y2 - item.y1
					local dist = math.sqrt(v105 * v105 + v106 * v106 + 1)
					local v107 = -v106 / dist
					local v108 = v105 / dist
					local v109 = 5

					for i5 = 0, v109 do
						local v110 = fn1(v103 - i5 * 0.04, 0, 1)
						local v111 = v110 * v110 * (3 - 2 * v110)
						local sinA2 = math.sin(v110 * math.pi + (v102.seed or 0)) * (v102.curve or 30)
						local v112 = item.x1 + v105 * v111 + v107 * sinA2 + (v102.spreadX or 0)
						local v113 = item.y1 + v106 * v111 + v108 * sinA2 + (v102.spreadY or 0)
						local v114 = math.floor(v112 + 0.5)
						local v115 = math.floor(v113 + 0.5)
						local v116 = fn1(1 - i5 / v109, 0, 1) * fn1(1.1 - countdown, 0, 1)

						if i5 ~= 0 then
							love.graphics.setColor(v100[1], v100[2], v100[3], v116 * 0.6)
							love.graphics.rectangle("fill", v114, v115, 1, 1)
						else
							love.graphics.setColor(v99[1], v99[2], v99[3], v116 * 0.5)
							love.graphics.rectangle("fill", v114 - 1, v115 - 2, 3, 5)
							love.graphics.rectangle("fill", v114 - 2, v115 - 1, 5, 3)
							love.graphics.setColor(v100[1], v100[2], v100[3], v116)
							love.graphics.rectangle("fill", v114, v115 - 1, 1, 3)
							love.graphics.rectangle("fill", v114 - 1, v115, 3, 1)
							love.graphics.setColor(v101[1], v101[2], v101[3], v116 * 0.9)
							love.graphics.rectangle("fill", v114, v115, 1, 1)
						end
					end
				end
			end

			local v117 = fn1((v98 - 0.7) / 0.3, 0, 1)

			if v117 > 0 and v117 < 1 then
				local v118 = 1 - v117
				local v119 = math.floor(8 * v117 + 0.5)

				love.graphics.setColor(v100[1], v100[2], v100[3], v118 * 0.5)
				love.graphics.rectangle("line", math.floor(item.x2 - v119), math.floor(item.y2 - v119), v119 * 2, v119 * 2)
				love.graphics.setColor(v101[1], v101[2], v101[3], v118)
				love.graphics.rectangle("fill", math.floor(item.x2 - 1), math.floor(item.y2 - 1), 3, 3)
			end

			love.graphics.setBlendMode("alpha")
		elseif item.type == "arcane_orb" then
			local v120 = fn1(item.t / item.dur, 0, 1)
			local v121 = item.x1 + (item.x2 - item.x1) * v120
			local v122 = item.y1 + (item.y2 - item.y1) * v120

			love.graphics.setBlendMode("alpha")

			local ArcaneOrb = Assets and Assets.projectiles and Assets.projectiles.ArcaneOrb

			if ArcaneOrb then
				local v123 = 1

				if not (item.t <= 0.15) then
					v123 = 3 + math.floor((item.t - 0.15) / 0.08) % 3
				else
					v123 = math.min(5, math.floor(item.t / 0.03) + 1)
				end

				local v124 = item.x2 - item.x1
				local v125 = item.y2 - item.y1
				local angle = math.atan2(v125, v124)
				local quads2 = ArcaneOrb.quads[v123]

				if quads2 then
					local v126 = angle + math.pi / 2

					love.graphics.draw(ArcaneOrb.image, quads2, math.floor(v121), math.floor(v122), v126, 2, 2, 8, 8)
				end
			end
		elseif item.type == "arcane_explode" then
			local v127 = fn1(item.t / item.dur, 0, 1)

			love.graphics.setBlendMode("alpha")

			local ArcaneOrb2 = Assets and Assets.projectiles and Assets.projectiles.ArcaneOrb

			if ArcaneOrb2 then
				local v128 = 5 + math.min(2, math.floor(v127 * 2 + 1))
				local quads3 = ArcaneOrb2.quads[v128]

				if quads3 then
					love.graphics.draw(ArcaneOrb2.image, quads3, math.floor(item.x - 16), math.floor(item.y - 16), 0, 2, 2)
				end
			end
		end
	end

	if bf and bf.enemies then
		for i6, unit in ipairs(bf.enemies) do
			local bloodTrailAlpha = unit._bloodTrailAlpha or 0

			if fn4(unit) and bloodTrailAlpha > 0 then
				local target = unit.target

				if not target or not target.alive or not not target.dying then
					target = fn5(unit, bf.allies)
				end

				if target and target.x and target.y then
					local v129 = unit.x
					local v130 = unit.y

					if not not unit._trailEndX then
						local v131 = love.timer.getDelta() * 10

						unit._trailEndX = unit._trailEndX + (target.x - unit._trailEndX) * math.min(1, v131)
						unit._trailEndY = unit._trailEndY + (target.y - unit._trailEndY) * math.min(1, v131)
					else
						unit._trailEndX = target.x
						unit._trailEndY = target.y
					end

					local trailEndX = unit._trailEndX
					local trailEndY = unit._trailEndY
					local v132 = (v129 + trailEndX) * 0.5
					local v133 = (v130 + trailEndY) * 0.5
					local v134 = math.abs(v129 - trailEndX)
					local v135 = v133 - math.min(80, v134 * 0.2)
					local v136 = v132

					love.graphics.push("all")
					love.graphics.setBlendMode("add")

					local now2 = love.timer.getTime()

					local function fn110(a3, a4, a5, a6, a7, a8, a9, a10, a11)
						local v137 = trailEndX - v129
						local v138 = trailEndY - v130
						local dist2 = math.sqrt(v137 * v137 + v138 * v138)
						local v139 = math.max(24, math.min(56, math.ceil(dist2 / 4)))
						local v140 = s17
						local count = #v140
						local v141 = (v139 + 1) * 2

						for i7 = 0, v139 do
							local v142 = i7 / v139
							local v143 = (1 - v142)^2 * v129 + 2 * (1 - v142) * v142 * v136 + v142^2 * trailEndX
							local v144 = (1 - v142)^2 * v130 + 2 * (1 - v142) * v142 * v135 + v142^2 * trailEndY
							local sinA3 = math.sin(v142 * math.pi) * math.sin(now2 * a9 + v142 * a10 + a11) * 2.4
							local v145 = v143 + math.sin(v142 * math.pi) * math.cos(now2 * (a9 * 0.8) + v142 * (a10 - 1) + a11) * 1.2
							local v146 = v144 + sinA3
							local v147 = i7 * 2 + 1

							v140[v147] = v145
							v140[v147 + 1] = v146
						end

						for i8 = v141 + 1, count do
							v140[i8] = nil
						end

						if #v140 >= 4 then
							love.graphics.setLineStyle("smooth")
							love.graphics.setLineJoin("none")
							love.graphics.setLineWidth((a3 + a4 * 0.72) * 2)
							love.graphics.setColor(a5, a6, a7, bloodTrailAlpha * a8 * 0.42)
							love.graphics.line(v140)
						end

						for i9 = 0, v139 do
							local v148 = i9 * 2 + 1
							local v149 = i9 / v139
							local sinA4 = math.sin(v149 * math.pi)
							local v150 = sinA4 * (0.7 + 0.3 * sinA4)
							local v151 = a3 + v150 * a4
							local v152 = bloodTrailAlpha * a8 * v150

							love.graphics.setColor(a5, a6, a7, v152)
							love.graphics.circle("fill", v140[v148], v140[v148 + 1], v151, 12)
						end
					end

					fn110(6.8, 5.8, 0.42, 0, 0.01, 0.02, 2.5, 5, 0)
					fn110(4.6, 3.8, 0.68, 0, 0.01, 0.03, 3.2, 7, 2)
					fn110(2.6, 1.8, 0.95, 0.04, 0.05, 0.036, 4, 9, 4)
					love.graphics.setLineWidth(1)
					love.graphics.pop()
				end
			end
		end
	end

	function M.drawItemEffectsBehind(a3, bf2)
		if not bf2 or not bf2.allies then
			return
		end

		for i7, item4 in ipairs(list2) do
			if item4.type == "meteor_ground" then
				require("src.ui.effects").meteor.draw(item4, false)
			elseif item4.type == "skyward_ground" then
				require("src.ui.effects").skyward_strike.draw(item4, false)
			elseif item4.type == "slam_hit" then
				local v137 = fn1(item4.t / item4.dur, 0, 1)
				local v138 = 1 - v137 * v137

				love.graphics.setBlendMode("add")

				local v139 = v137 * 35

				love.graphics.setColor(0.95, 0.85, 0.65, v138 * 1)
				love.graphics.setLineWidth(2 + (1 - v137) * 1.8)
				love.graphics.ellipse("line", math.floor(item4.x), math.floor(item4.y), v139, v139 * 0.4)
				love.graphics.setBlendMode("alpha")
				love.graphics.setColor(1, 1, 1, 1)
			elseif item4.type == "shockwave_hit" then
				local v140 = fn1(item4.t / item4.dur, 0, 1)
				local v141 = 1 - v140 * v140

				love.graphics.setBlendMode("add")

				local v142 = v140 * 35

				love.graphics.setColor(0.95, 0.85, 0.65, v141 * 1)
				love.graphics.setLineWidth(2 + (1 - v140) * 1.8)
				love.graphics.ellipse("line", math.floor(item4.x), math.floor(item4.y), v142, v142 * 0.4)
				love.graphics.setBlendMode("alpha")
				love.graphics.setColor(1, 1, 1, 1)
			elseif item4.type == "crushing_slam_hit" or item4.type == "crushing_shockwave_hit" then
				local v143 = fn1(item4.t / item4.dur, 0, 1)
				local v144 = 1 - v143 * v143

				love.graphics.setBlendMode("add")

				local v145 = v143 * 35

				love.graphics.setColor(1, 0.9, 0.5, v144 * 0.6)
				love.graphics.setLineWidth(5 + (1 - v143) * 3)
				love.graphics.ellipse("line", math.floor(item4.x), math.floor(item4.y), v145, v145 * 0.4)
				love.graphics.setColor(1, 1, 1, v144 * 1)
				love.graphics.setLineWidth(2 + (1 - v143) * 2)
				love.graphics.ellipse("line", math.floor(item4.x), math.floor(item4.y), v145, v145 * 0.4)
				love.graphics.setBlendMode("alpha")
				love.graphics.setColor(1, 1, 1, 1)
			end
		end
	end

	love.graphics.setColor(1, 1, 1, 1)
end

local function fn72(ui)
	if not ui then
		return nil
	end

	ui._dpsWindow = ui._dpsWindow or {
		progress = 0,
		open = false,
		pressUntil = 0
	}

	return ui._dpsWindow
end

local function fn73(ui, a1)
	local ui2 = a1 and a1.ui

	if not ui2 then
		return nil
	end

	local v1 = fn72(ui)
	local now = love.timer and love.timer.getTime and love.timer.getTime() or 0

	if v1 and now < (v1.pressUntil or 0) then
		if v1.pressKind == "close" then
			return ui2.dpsButtonClosePressed or ui2.dpsButtonClose or ui2.dpsButton
		end

		return ui2.dpsButtonPressed or ui2.dpsButton
	end

	if v1 and (v1.open == true or (v1.progress or 0) > 0.5) then
		return ui2.dpsButtonClose or ui2.dpsButton
	end

	return ui2.dpsButton
end

local function fn74(ui)
	if not ui then
		return nil
	end

	ui._synergyWindow = ui._synergyWindow or {
		progress = 0,
		open = false,
		pressUntil = 0
	}

	return ui._synergyWindow
end

function M.getSynergyFactionCounts(bf)
	return Faction.countUniqueTypes(bf and bf.rosterUnits or {})
end

function M.getVisibleSynergyFactionIds(synergyFactionCounts)
	local list4 = {}
	local v1 = {}
	local v2 = {}

	for i, id in ipairs(Faction.ids) do
		local v3 = tonumber(synergyFactionCounts and synergyFactionCounts[id]) or 0

		if v3 >= 1 then
			list4[#list4 + 1] = id
			v1[id] = i

			local v4, v5 = Faction.getTierProgress(id, v3)

			v2[id] = {
				tiers = v5,
				progress = v4
			}
		end
	end

	table.sort(list4, function(a, b)
		if v2[a].tiers ~= v2[b].tiers then
			return v2[a].tiers > v2[b].tiers
		end

		if v2[a].progress ~= v2[b].progress then
			return v2[a].progress > v2[b].progress
		end

		return v1[a] < v1[b]
	end)

	return list4
end

function M.getSynergyBarSegmentFill(a1, a2, a3)
	local thresholds = Faction.getThresholds(a3) or {
		2,
		4,
		6
	}
	local v1 = math.max(0, tonumber(a1) or 0)
	local v2 = math.floor(tonumber(a2) or 0)

	if v2 < 1 or v2 > #thresholds then
		return 0
	end

	local v3 = thresholds[v2 - 1] or 0

	return fn1((v1 - v3) / math.max(1, thresholds[v2] - v3), 0, 1)
end

function M.getSynergyFactionCountText(a1, visibleSynergyFactionId)
	local dur = math.max(1, Faction.getMaxThreshold(visibleSynergyFactionId))
	local v1 = fn1(math.floor(tonumber(a1) or 0), 0, dur)

	return string.format("%d/%d", v1, Faction.getNextThreshold(visibleSynergyFactionId, v1) or dur)
end

function M.getSynergyFactionIconHoverRect(a1, a2, width, height, iconScale, iconOffsetY, iconHoverPad)
	local v1 = math.max(0.25, tonumber(iconScale) or 1)
	local v2 = tonumber(iconHoverPad) or 2
	local v3 = math.max(0, tonumber(width) or 0) * v1
	local v4 = math.max(0, tonumber(height) or 0) * v1
	local v5 = math.floor((tonumber(a2) or 0) - v4 * 0.5 + (tonumber(iconOffsetY) or 0) + 0.5)

	return {
		x = (tonumber(a1) or 0) - v2,
		y = v5 - v2,
		w = v3 + v2 * 2,
		h = v4 + v2 * 2,
		drawY = v5
	}
end

function M.updateSynergyFactionHover(ui, visibleSynergyFactionId, rect, mouseX, mouseY, a1)
	if not Faction.isEnabled() or not ui or not visibleSynergyFactionId or not rect or ui._synergyFactionHoverDisabled then
		return false
	end

	mouseX, mouseY = tonumber(mouseX), tonumber(mouseY)

	if not mouseX or not mouseY then
		return false
	end

	if mouseX < rect.x or mouseX > rect.x + rect.w or mouseY < rect.y or mouseY > rect.y + rect.h then
		return false
	end

	ui._synergyHoveredFaction = {
		factionId = visibleSynergyFactionId,
		unitCount = math.max(0, math.floor(tonumber(a1) or 0)),
		anchor = {
			source = "synergyFaction",
			x = rect.x,
			y = rect.y,
			w = rect.w,
			h = rect.h
		}
	}

	return true
end

local function fn75(ui, a1)
	local ui2 = a1 and a1.ui

	if not ui2 then
		return nil
	end

	local v1 = fn74(ui)
	local now = love.timer and love.timer.getTime and love.timer.getTime() or 0

	if v1 and now < (v1.pressUntil or 0) then
		if v1.pressKind == "close" then
			return ui2.synergyButtonClosePressed or ui2.synergyButtonClose or ui2.synergyButton
		end

		return ui2.synergyButtonPressed or ui2.synergyButton
	end

	if v1 and (v1.open == true or (v1.progress or 0) > 0.5) then
		return ui2.synergyButtonClose or ui2.synergyButton
	end

	return ui2.synergyButton
end

local function fn76(a1)
	if a1 and a1.mode == "battle" and a1.getCurrentBattleDpsRows then
		local v1, v2 = a1:getCurrentBattleDpsRows()

		if type(v2) == "table" then
			return #v2
		end
	end

	local lastBattleDpsRows = a1 and a1._lastBattleDpsRows or a1 and a1.ui and a1.ui._lastBattleDpsRows

	if type(lastBattleDpsRows) == "table" then
		return #lastBattleDpsRows
	end

	if a1 then
		local lastBattleUnitCount = tonumber(a1._lastBattleUnitCount)

		if lastBattleUnitCount ~= nil then
			return math.max(0, math.floor(lastBattleUnitCount))
		end
	end

	local lastBattleUnitCount2 = a1 and a1.ui and tonumber(a1.ui._lastBattleUnitCount)

	if lastBattleUnitCount2 ~= nil then
		return math.max(0, math.floor(lastBattleUnitCount2))
	end

	return 0
end

local function fn77(a1, ui)
	local v1

	if a1 and a1.mode == "battle" and a1.getCurrentBattleDpsRows then
		local v2, v3 = a1:getCurrentBattleDpsRows()

		if type(v3) == "table" then
			v1 = v3
		end
	end

	v1 = v1 or a1 and a1._lastBattleDpsRows or a1 and a1.ui and a1.ui._lastBattleDpsRows

	if type(v1) ~= "table" then
		return nil
	end

	return M.dpsTabRows(v1, M.getDpsTab(ui))
end

local function fn78(opts, a1)
	local battleUnit = opts and (opts.battleUnit or opts)

	return tonumber(opts and opts.displayOrder) or tonumber(battleUnit and battleUnit._dpsDisplayOrder) or a1
end

local function fn79(a1, a2, a3, a4)
	for i = #a1, 1, -1 do
		local v1 = a1[i]
		local v2 = (fn78(v1, i) - 1) * a3

		if v2 <= a2 and a2 <= v2 + a4 then
			return v1, i, v2
		end
	end

	return nil
end

local function fn80(ui, a1, a2)
	local v1 = fn72(ui)

	if not v1 then
		return 0, 0, 0
	end

	local dpsSlot = a2 and a2.ui and a2.ui.dpsSlot
	local slotList = ui and ui.dpsWindow and ui.dpsWindow.slotList or {}
	local v2 = fn76(a1)

	if not dpsSlot or v2 <= 0 then
		v1.scroll = 0
		v1.scrollTarget = 0

		return 0, 0, v2
	end

	local scale = math.max(1, math.floor(tonumber(slotList.scale or 2) or 2))
	local height = dpsSlot:getHeight() * scale
	local gap = tonumber(slotList.gap or 4) or 4
	local viewH = math.max(1, tonumber(slotList.viewH or 156) or 156)
	local v3 = v2 * height + math.max(0, v2 - 1) * gap
	local dur = math.max(0, v3 - viewH)

	v1.scrollTarget = fn1(tonumber(v1.scrollTarget or 0) or 0, 0, dur)
	v1.scroll = fn1(tonumber(v1.scroll or 0) or 0, 0, dur)

	return dur, v3, v2
end

local function fn81(ui, a1)
	if not ui or not a1 then
		return
	end

	local dpsWindow = ui.dpsWindow or {}
	local emptyText = dpsWindow.emptyText

	if emptyText == false then
		return
	end

	emptyText = emptyText or {}

	local currentGameLang = _G.currentGameLang or "ko"
	local textKey = emptyText.textKey or emptyText.langKey
	local v1 = textKey and Language.getText(textKey, currentGameLang) or nil
	local text = Language.getText("dps_window_empty", currentGameLang)

	if currentGameLang == "ko" and emptyText.text then
		text = emptyText.text
	end

	local v2 = tostring(v1 and v1 ~= textKey and v1 or text)

	if v2 == "" then
		return
	end

	local v3, v4, v5 = fn11(ui)
	local prevFont = love.graphics.getFont()
	local prevR, prevG, prevB, prevA = love.graphics.getColor()

	if v3 then
		love.graphics.setFont(v3)
	end

	local scale = tonumber(emptyText.scale or v4 or 1) or 1
	local color = emptyText.color or v5 or {
		0.82,
		0.84,
		0.86,
		1
	}
	local slotList = dpsWindow.slotList or {}
	local v6

	if emptyText.x ~= nil then
		v6 = tonumber(emptyText.x) or 0
	else
		v6 = (tonumber(slotList.x or 485) or 485) + (tonumber(slotList.wheelW or 150) or 150) * 0.5
	end

	local v7

	if emptyText.y ~= nil then
		v7 = tonumber(emptyText.y) or 0
	else
		v7 = (tonumber(slotList.y or 48) or 48) + (tonumber(slotList.viewH or 156) or 156) * 0.5
	end

	local prevFont2 = love.graphics.getFont()

	if not prevFont2 or not prevFont2:getWidth(v2) then
		local v8 = 0
	end

	if not prevFont2 or not prevFont2:getHeight() then
		local v9 = 10
	end

	love.graphics.setColor(color[1] or 1, color[2] or 1, color[3] or 1, color[4] or 1)
	M.drawWindowMessageFitted(ui, v2, prevFont2, scale, a1.x + v6, a1.y + v7, (tonumber(dpsWindow.offsetX or 0) or 0) + v6)

	if prevFont then
		love.graphics.setFont(prevFont)
	end

	love.graphics.setColor(prevR, prevG, prevB, prevA)
end

local function fn82(ui, a1)
	if not ui or not a1 then
		return
	end

	local emptyText = ui.synergyWindow and ui.synergyWindow.emptyText or nil

	if emptyText == false then
		return
	end

	emptyText = emptyText or {}

	local currentGameLang = _G.currentGameLang or "ko"
	local textKey = emptyText.textKey or emptyText.langKey or "synergy_window_empty"
	local text = Language.getText(textKey, currentGameLang)
	local text2 = Language.getText("synergy_window_empty", currentGameLang)

	if currentGameLang == "ko" and emptyText.text then
		text2 = emptyText.text
	end

	local v1 = tostring(text and text ~= textKey and text or text2)

	if v1 == "" then
		return
	end

	local v2, v3, v4 = fn11(ui)
	local prevFont = love.graphics.getFont()
	local prevR, prevG, prevB, prevA = love.graphics.getColor()

	if v2 then
		love.graphics.setFont(v2)
	end

	local scale = tonumber(emptyText.scale or v3 or 1) or 1
	local color = emptyText.color or v4 or {
		0.82,
		0.84,
		0.86,
		1
	}
	local prevFont2 = love.graphics.getFont()

	if not prevFont2 or not prevFont2:getWidth(v1) then
		local v5 = 0
	end

	if not prevFont2 or not prevFont2:getHeight() then
		local v6 = 10
	end

	local v7 = tonumber(emptyText.x or 573) or 573
	local v8 = tonumber(emptyText.y or 126) or 126

	love.graphics.setColor(color[1] or 1, color[2] or 1, color[3] or 1, color[4] or 1)
	M.drawWindowMessageFitted(ui, v1, prevFont2, scale, a1.x + v7, a1.y + v8, (tonumber(ui.synergyWindow and ui.synergyWindow.offsetX or 0) or 0) + v7)

	if prevFont then
		love.graphics.setFont(prevFont)
	end

	love.graphics.setColor(prevR, prevG, prevB, prevA)
end

local function fn83(ui, a1, slotList, a2, dur, a3)
	if not ui or not a1 or not slotList then
		return
	end

	a2 = a2 or {}

	local viewH = math.max(1, tonumber(slotList.viewH or 156) or 156)

	dur = math.max(0, tonumber(dur or 0) or 0)
	a3 = math.max(viewH, tonumber(a3 or viewH) or viewH)

	local v1 = math.floor(a1.x + (tonumber(slotList.scrollbarX or 622) or 622) + 0.5)
	local v2 = math.floor(a1.y + (tonumber(slotList.scrollbarY or slotList.y or 52) or 52) + 0.5)
	local scrollbarW = math.max(1, math.floor(tonumber(slotList.scrollbarW or 2) or 2))
	local scrollbarH = math.max(8, math.floor(tonumber(slotList.scrollbarH or viewH) or viewH))

	love.graphics.setColor(slotList.scrollbarTrackColor or {
		0.1843137254901961,
		0.1607843137254902,
		0.2196078431372549,
		0.9
	})
	love.graphics.rectangle("fill", v1, v2, scrollbarW, scrollbarH)

	if dur > 0 then
		local v3 = math.max(8, math.floor(scrollbarH * math.min(1, viewH / math.max(viewH, a3)) + 0.5))
		local v4 = v2 + math.floor((scrollbarH - v3) * ((a2.scroll or 0) / dur) + 0.5)

		love.graphics.setColor(slotList.scrollbarColor or {
			0.45098039215686275,
			0.40784313725490196,
			0.4980392156862745,
			0.95
		})
		love.graphics.rectangle("fill", v1, v4, scrollbarW, v3)
	end

	love.graphics.setColor(1, 1, 1, 1)
end

function M.synergyListMetrics(factionList, a1)
	factionList = factionList or {}

	local viewTop = tonumber(factionList.viewTop or 46) or 46
	local viewH = math.max(1, tonumber(factionList.viewH or 143) or 143)
	local v1 = (tonumber(factionList.y or 52) or 52) + math.max(0, (tonumber(a1) or 0) - 1) * (tonumber(factionList.rowGap or 27) or 27) + (tonumber(factionList.rowH or 16) or 16)

	return viewTop, viewH, math.max(0, v1 + (tonumber(factionList.bottomAir or 6) or 6) - (viewTop + viewH))
end

local function fn84(ui, a1, synergyFactionCounts)
	if not ui or not a1 then
		return
	end

	local factionList = ui.synergyWindow and ui.synergyWindow.factionList or nil

	if factionList == false then
		return
	end

	factionList = factionList or {}
	synergyFactionCounts = synergyFactionCounts or {}

	local prevFont = love.graphics.getFont()
	local prevR, prevG, prevB, prevA = love.graphics.getColor()
	local v1 = love.graphics.getLineWidth and love.graphics.getLineWidth() or 1
	local v2 = fn10(ui)

	if v2 then
		love.graphics.setFont(v2)
	end

	local v3 = math.floor(a1.y + (tonumber(factionList.y or 52) or 52) + 0.5)
	local rowGap = tonumber(factionList.rowGap or 27) or 27
	local visibleSynergyFactionIds = M.getVisibleSynergyFactionIds(synergyFactionCounts)
	local v4, v5, dur = M.synergyListMetrics(factionList, #visibleSynergyFactionIds)
	local v6 = a1.y + v4
	local v7 = v6 + v5
	local v8 = fn74(ui)

	v8.scrollTarget = fn1(tonumber(v8.scrollTarget or 0) or 0, 0, dur)

	local v9 = math.min(1, (love.timer and love.timer.getDelta and love.timer.getDelta() or 0) * 14)

	v8.scroll = fn1((v8.scroll or 0) + (v8.scrollTarget - (v8.scroll or 0)) * v9, 0, dur)

	local v10
	local v11
	local v12
	local v13

	if dur > 0 then
		v10, v11, v12, v13 = love.graphics.getScissor()

		local v14, v15 = love.graphics.transformPoint(a1.x, v6)
		local v16, v17 = love.graphics.transformPoint(a1.x + (tonumber(a1.w) or 640), v7)

		love.graphics.intersectScissor(math.floor(math.min(v14, v16) + 0.5), math.floor(math.min(v15, v17) + 0.5), math.max(1, math.floor(math.abs(v16 - v14) + 0.5)), math.max(1, math.floor(math.abs(v17 - v15) + 0.5)))
	end

	local scale = tonumber(factionList.scale or 1) or 1
	local v18 = tonumber(factionList.x or 0) or 0
	local v19 = math.floor(a1.x + v18 + (tonumber(factionList.iconX or 513) or 513) + 0.5)
	local iconScale = math.max(0.25, tonumber(factionList.iconScale or 1) or 1)
	local iconOffsetY = tonumber(factionList.iconOffsetY or 0) or 0
	local v20 = math.floor(a1.x + v18 + (tonumber(factionList.countX or 552) or 552) + 0.5)
	local v21 = math.floor(a1.x + v18 + (tonumber(factionList.barX or 564) or 564) + 0.5)
	local barW = math.max(8, math.floor(tonumber(factionList.barW or 76) or 76))
	local barH = math.max(1, math.floor(tonumber(factionList.barH or 3) or 3))
	local barOffsetY = tonumber(factionList.barOffsetY or 0) or 0
	local countColor = factionList.countColor or {
		1,
		1,
		1,
		1
	}
	local fillColor = factionList.fillColor or {
		0.89,
		0.776,
		0.353,
		1
	}
	local previewColor = factionList.previewColor or fillColor
	local bgColor = factionList.bgColor or {
		0.16,
		0.12,
		0.03,
		0.85
	}
	local gridColor = factionList.gridColor or {
		0.12,
		0.09,
		0.02,
		0.55
	}
	local cellTintColor = factionList.cellTintColor
	local promotionBar = ui.imprintPanel and ui.imprintPanel.promotionBar or {}
	local valType = type(promotionBar.bloom) == "table" and promotionBar.bloom or {}
	local valType2 = type(factionList.bloom) == "table" and factionList.bloom or {}
	local v22 = {
		enabled = valType2.enabled == nil and valType.enabled or valType2.enabled,
		color = valType2.color or previewColor,
		alpha = valType2.alpha or valType.alpha,
		pulseAmp = valType2.pulseAmp or valType.pulseAmp,
		pulseHz = valType2.pulseHz or valType.pulseHz,
		expand = valType2.expand or valType.expand,
		layers = valType2.layers or valType.layers,
		softness = valType2.softness or valType.softness
	}
	local prevFont2 = love.graphics.getFont()
	local v23 = prevFont2 and prevFont2:getHeight() or 10

	for i, visibleSynergyFactionId in ipairs(visibleSynergyFactionIds) do
		local scroll = math.floor(v3 + (i - 1) * rowGap - v8.scroll + 0.5)
		local v24 = math.max(0, math.floor(tonumber(synergyFactionCounts[visibleSynergyFactionId]) or 0))
		local v25 = scroll + v23 * scale * 0.5
		local v26 = math.floor(v25 - barH * 0.5 + barOffsetY + 0.5)
		local v27 = s15[visibleSynergyFactionId]

		if v27 == nil then
			local iconPath = Faction.getIconPath(visibleSynergyFactionId)
			local v28

			if iconPath then
				local ok, res = pcall(love.graphics.newImage, iconPath)

				if ok then
					v28 = res
				end
			end

			if v28 then
				v28:setFilter("nearest", "nearest")
			end

			v27 = v28 or false
			s15[visibleSynergyFactionId] = v27
		end

		local iconHoverPad = tonumber(factionList.iconHoverPad or 2) or 2
		local mouseX = ui.tooltip and ui.tooltip.mouseX or -9999
		local mouseY = ui.tooltip and ui.tooltip.mouseY or -9999

		if mouseY < v6 or v7 < mouseY then
			mouseX, mouseY = -9999, -9999
		end

		local rect
		local v29 = false

		if v27 then
			local width = v27:getWidth()
			local height = v27:getHeight()

			rect = M.getSynergyFactionIconHoverRect(v19, v25, width, height, iconScale, iconOffsetY, iconHoverPad)
			v29 = M.updateSynergyFactionHover(ui, visibleSynergyFactionId, rect, mouseX, mouseY, v24)

			if Controller and Controller.mark and not ui._synergyFactionHoverDisabled and v6 <= v25 and v25 <= v7 then
				Controller.mark("hud", "synergy_" .. tostring(visibleSynergyFactionId), rect.x, rect.y, rect.w, rect.h)
			end
		end

		if v27 then
			local width2 = v27:getWidth()
			local height2 = v27:getHeight()
			local drawY = rect.drawY

			if factionList.iconOutline ~= false then
				local v30 = fn28()

				if v30 then
					v30:send("texelStep", {
						1 / math.max(1, width2),
						1 / math.max(1, height2)
					})
					v30:send("outlineColor", factionList.iconOutlineColor or {
						0.08235294117647059,
						0.08235294117647059,
						0.10980392156862745,
						1
					})
					v30:send("threshold", tonumber(factionList.iconOutlineThreshold or 0.05) or 0.05)
					v30:send("radiusPx", tonumber(factionList.iconOutlineRadiusPx or 1) or 1)
					love.graphics.setShader(v30)
					love.graphics.setColor(1, 1, 1, 1)
					love.graphics.draw(v27, v19, drawY, 0, iconScale, iconScale)
					love.graphics.setShader()
				end
			end

			love.graphics.setColor(1, 1, 1, 1)
			love.graphics.draw(v27, v19, drawY, 0, iconScale, iconScale)

			if v29 then
				local prevBlend, prevAlphaMode = love.graphics.getBlendMode()

				love.graphics.setBlendMode("add", "alphamultiply")
				love.graphics.setColor(1, 1, 1, tonumber(factionList.iconHoverBrightAlpha or 0.22) or 0.22)
				love.graphics.draw(v27, v19, drawY, 0, iconScale, iconScale)
				love.graphics.setBlendMode(prevBlend or "alpha", prevAlphaMode or "alphamultiply")
			end
		end

		love.graphics.setColor(countColor[1] or 1, countColor[2] or 1, countColor[3] or 1, countColor[4] or 1)
		love.graphics.print(M.getSynergyFactionCountText(v24, visibleSynergyFactionId), v20, scroll, 0, scale, scale)

		local v31, v32, v33 = Faction.getTierProgress(visibleSynergyFactionId, v24)

		ProgressBar.draw({
			x = v21,
			y = v26,
			w = barW,
			h = barH,
			progress = v31,
			bloomProgress = fn1(v32 / math.max(1, v33), 0, 1),
			fillColor = fillColor,
			previewColor = previewColor,
			bgColor = bgColor,
			gridColor = gridColor,
			cellTintColor = cellTintColor,
			bloom = v22,
			steps = v33,
			alphaMul = tonumber(factionList.alpha or 1) or 1,
			scale = tonumber(factionList.effectScale or ui.scale or 1) or 1
		})
	end

	if dur > 0 then
		love.graphics.setScissor(v10, v11, v12, v13)
		fn83(ui, a1, factionList, v8, dur, v5 + dur)
	end

	if prevFont then
		love.graphics.setFont(prevFont)
	end

	love.graphics.setLineWidth(v1)
	love.graphics.setColor(prevR, prevG, prevB, prevA)
end

local function pointInRect(mx, my, rect)
	return rect and mx >= rect.x and mx <= rect.x + rect.w and my >= rect.y and my <= rect.y + rect.h
end

M.DPS_HEAL_TARGET_ROWS = 6

function M.dpsSplitRound(a1, damage)
	local v1 = {}
	local v2 = {}
	local total3 = 0

	for i, item in ipairs(a1) do
		v1[i] = math.floor(math.max(0, tonumber(item) or 0))
		total3 = total3 + v1[i]
		v2[i] = i
	end

	table.sort(v2, function(a, b)
		local v5 = a1[a] - v1[a]
		local v6 = a1[b] - v1[b]

		if v5 ~= v6 then
			return v6 < v5
		end

		return a < b
	end)

	local v3 = math.max(0, math.floor((tonumber(damage) or 0) + 0.5) - total3)
	local v4 = 1

	while v3 > 0 and #v2 > 0 do
		v1[v2[v4]] = v1[v2[v4]] + 1
		v3 = v3 - 1
		v4 = v4 % #v2 + 1
	end

	return v1
end

function M.dpsSkillName(unit, a1)
	if type(unit) ~= "table" then
		return nil
	end

	local okSkill, Skill = pcall(require, "src.data.skill")
	local v1 = okSkill and Skill.getSkillsForUnit and Skill.getSkillsForUnit(unit) or {}
	local kind = unit.skill and unit.skill.kind
	local v2

	for i, item in ipairs(v1) do
		if kind and item and item.runtime and item.runtime.kind == kind then
			v2 = item

			break
		end
	end

	v2 = v2 or unit.primarySkillDef or unit.skillDefs and unit.skillDefs[1] or v1[1]

	if v2 and v2.name and v2.name ~= "" and v2.name ~= "전직 특성" then
		return Language.getSkillName(v2.id, v2.name, a1)
	end

	return nil
end

function M.dpsHealSourceName(a1, unit, a2)
	local v1, v2 = tostring(a1 or ""):match("^([^:]*):?(.*)$")

	if v1 == "item" then
		local byId = require("src.game.item").getById(v2)

		return Language.getItemName(byId and byId.id or v2, byId and byId.name or v2, a2)
	elseif v1 == "lifesteal" then
		return Language.getImprintName("lifesteal", "흡혈", a2)
	elseif v1 == "basic" then
		return Language.getText("dps_heal_basic", a2)
	elseif v1 == "skill" then
		return M.dpsSkillName(unit, a2) or Language.getText("dps_heal_skill", a2)
	elseif v1 == "awakening" then
		local Awakening = require("src.game.awakening")
		local valType = type(unit) == "table" and Awakening.catalog(unit) or nil
		local v3 = v2 ~= "" and valType and valType.candidates and valType.candidates[v2]

		if v3 then
			return Language.getAwakeningText(valType, v3, "name", nil, a2)
		end

		return Language.getText("dps_heal_awakening", a2)
	elseif v1 == "synergy" and v2 ~= "" then
		return Language.getText("synergy." .. v2 .. ".effect_name", a2)
	elseif v1 == "option" and v2 ~= "" then
		return Language.getImprintName(v2, nil, a2)
	end

	return Language.getText("dps_heal_others", a2)
end

function M.dpsUnitName(unit, a1)
	if type(unit) ~= "table" then
		return ""
	end

	if unit.isShadowMinion then
		return Language.translateUnitName(Language.normalizeUnitName(Language.getEnemyName(unit.kind, unit.displayName, a1)), a1)
	elseif unit.isColossus then
		return Language.translateUnitName("거신", a1)
	elseif unit.subclassName then
		return Language.translateUnitName(tostring(unit.subclassName), a1)
	elseif unit.name then
		return Language.translateUnitName(tostring(unit.name), a1)
	elseif type(_G.classNameBy) == "function" then
		return _G.classNameBy(unit.sym, unit.rank or unit.star or 1, unit.grade)
	end

	return tostring(unit.sym or "")
end

function M.dpsHealRows(candidates, damage)
	table.sort(candidates, function(a, b)
		if a.last == true ~= (b.last == true) then
			return b.last == true
		end

		if a.raw ~= b.raw then
			return a.raw > b.raw
		end

		return a.name < b.name
	end)

	local v1 = {}

	for i, item in ipairs(candidates) do
		v1[i] = item.raw
	end

	local v2 = M.dpsSplitRound(v1, damage)
	local v3 = {}

	for j, item2 in ipairs(v2) do
		v3[j] = damage > 0 and item2 * 100 / damage or 0
	end

	local v4 = M.dpsSplitRound(v3, damage > 0 and 100 or 0)
	local list4 = {}

	for k, item3 in ipairs(candidates) do
		if v2[k] > 0 then
			list4[#list4 + 1] = {
				name = item3.name,
				amount = tostring(v2[k]),
				pct = tostring(v4[k]) .. "%"
			}
		end
	end

	return list4
end

function M.dpsHealBreakdown(opts, a1)
	local damage = math.max(0, math.floor((tonumber(opts and opts.damage) or 0) + 0.5))
	local unit2 = opts and (opts.battleUnit or opts.unit)
	local v1 = {
		columns = true,
		text = Language.getText("dps_heal_amount", a1),
		total = tostring(damage),
		sections = {}
	}

	if damage <= 0 then
		return v1
	end

	local candidates = {}

	for k, v in pairs(opts.healSrc or {}) do
		if (tonumber(v) or 0) > 0 then
			candidates[#candidates + 1] = {
				name = M.dpsHealSourceName(k, unit2, a1),
				raw = tonumber(v)
			}
		end
	end

	if #candidates == 0 then
		candidates[1] = {
			name = Language.getText("dps_heal_others", a1),
			raw = damage
		}
	end

	v1.sections[1] = {
		rows = M.dpsHealRows(candidates, damage)
	}

	local candidates2 = {}
	local v3 = false

	for unit, v2 in pairs(opts.healTo or {}) do
		if (tonumber(v2) or 0) > 0 then
			candidates2[#candidates2 + 1] = {
				name = M.dpsUnitName(unit, a1),
				raw = tonumber(v2)
			}

			if unit ~= opts.battleUnit and unit ~= opts.unit then
				v3 = true
			end
		end
	end

	if v3 then
		local DPS_HEAL_TARGET_ROWS = M.DPS_HEAL_TARGET_ROWS

		if DPS_HEAL_TARGET_ROWS < #candidates2 then
			table.sort(candidates2, function(a, b)
				if a.raw ~= b.raw then
					return a.raw > b.raw
				end

				return a.name < b.name
			end)

			local total3 = 0

			for i = #candidates2, DPS_HEAL_TARGET_ROWS, -1 do
				total3 = total3 + candidates2[i].raw
				candidates2[i] = nil
			end

			candidates2[#candidates2 + 1] = {
				last = true,
				name = Language.getText("dps_heal_others", a1),
				raw = total3
			}
		end

		v1.sections[2] = {
			title = Language.getText("dps_heal_targets", a1),
			rows = M.dpsHealRows(candidates2, damage)
		}
	end

	return v1
end

function M.dpsShieldSourceName(a1, unit, a2)
	local v1 = tostring(a1 or ""):match("^([^:]*)")

	if v1 == "skill" then
		return M.dpsSkillName(unit, a2) or Language.getText("dps_heal_others", a2)
	elseif v1 == "awakening" or v1 == "item" or v1 == "synergy" then
		local v2 = M.dpsHealSourceName(a1, unit, a2)

		if v2 ~= Language.getText("dps_heal_awakening", a2) then
			return v2
		end
	end

	return Language.getText("dps_heal_others", a2)
end

function M.dpsTakenBreakdown(opts, a1)
	local damage = math.max(0, math.floor((tonumber(opts and opts.damage) or 0) + 0.5))
	local skillDamage = math.min(damage, math.max(0, math.floor((tonumber(opts and opts.skillDamage) or 0) + 0.5)))
	local unit2 = opts and (opts.battleUnit or opts.unit)
	local v1 = {
		columns = true,
		text = Language.getText("dps_tab_taken", a1),
		total = tostring(damage),
		sections = {}
	}

	if damage <= 0 then
		return v1
	end

	v1.sections[1] = {
		rows = M.dpsHealRows({
			{
				name = Language.getText("dps_taken_hp", a1),
				raw = damage - skillDamage
			},
			{
				name = Language.getText("dps_taken_shield", a1),
				raw = skillDamage
			}
		}, damage)
	}

	if skillDamage <= 0 then
		return v1
	end

	local candidates = {}

	for k, v in pairs(opts.shieldSrc or {}) do
		if (tonumber(v) or 0) > 0 then
			candidates[#candidates + 1] = {
				name = M.dpsShieldSourceName(k, unit2, a1),
				raw = tonumber(v)
			}
		end
	end

	for unit, v2 in pairs(opts.shieldFrom or {}) do
		if (tonumber(v2) or 0) > 0 then
			candidates[#candidates + 1] = {
				name = M.dpsUnitName(unit, a1),
				raw = tonumber(v2)
			}
		end
	end

	if #candidates == 0 then
		candidates[1] = {
			name = Language.getText("dps_heal_others", a1),
			raw = skillDamage
		}
	end

	local DPS_HEAL_TARGET_ROWS = M.DPS_HEAL_TARGET_ROWS

	if DPS_HEAL_TARGET_ROWS < #candidates then
		table.sort(candidates, function(a, b)
			if a.raw ~= b.raw then
				return a.raw > b.raw
			end

			return a.name < b.name
		end)

		local total3 = 0

		for i = #candidates, DPS_HEAL_TARGET_ROWS, -1 do
			total3 = total3 + candidates[i].raw
			candidates[i] = nil
		end

		candidates[#candidates + 1] = {
			last = true,
			name = Language.getText("dps_heal_others", a1),
			raw = total3
		}
	end

	v1.sections[2] = {
		title = Language.getText("dps_shield_sources", a1),
		rows = M.dpsHealRows(candidates, skillDamage)
	}

	return v1
end

function M.drawDpsHealTip(ui, ctx)
	local font = ui.tooltip and ui.tooltip.font or ui.font

	if not font then
		return
	end

	local mx = tonumber(ctx.mx or 0) or 0
	local my = tonumber(ctx.my or 0) or 0
	local v1 = 4
	local v2 = 4
	local v3 = 8
	local v4 = 4
	local prevFont = love.graphics.getFont()
	local prevR, prevG, prevB, prevA = love.graphics.getColor()

	love.graphics.setFont(font)

	local width = font:getWidth(ctx.text)
	local v5 = 0
	local width2 = font:getWidth(ctx.total or "")
	local v6 = 1
	local count = 0

	for i, section in ipairs(ctx.sections or {}) do
		if i > 1 then
			count = count + 1
		end

		if section.title then
			width = math.max(width, font:getWidth(section.title))
			v6 = v6 + 1
		end

		for j, row in ipairs(section.rows) do
			width = math.max(width, font:getWidth(row.name))
			v5 = math.max(v5, font:getWidth(row.pct))
			width2 = math.max(width2, font:getWidth(row.amount))
			v6 = v6 + 1
		end
	end

	local height = font:getHeight() + 1 + 4
	local v7 = v1 + width + v3 + v5
	local v8 = math.floor(v7 + (v5 > 0 and v3 or 0) + width2 + v1 + 0.5)

	if v5 == 0 then
		v8 = math.floor(v1 + width + v3 + width2 + v1 + 0.5)
	end

	local v9 = math.floor(font:getHeight() + height * (v6 - 1) + v4 * count + v1 * 2 + (v6 > 1 and 1 or 0) + 0.5)
	local countdown = math.floor(mx + v2 + 0.5)
	local countdown2 = math.floor(my - v9 - v2 + 0.5)
	local v10 = ui.virtual and ui.virtual.W or 640
	local v11 = ui.virtual and ui.virtual.H or 360

	if v10 < countdown + v8 then
		countdown = math.floor(mx - v8 - v2 + 0.5)
	end

	if countdown2 < 0 then
		countdown2 = math.floor(my + v2 + 0.5)
	end

	local v12 = fn1(countdown, 0, math.max(0, v10 - v8))
	local v13 = fn1(countdown2, 0, math.max(0, v11 - v9))

	if not ui.tooltip or not ui.tooltip.drawPixelRoundedRect then
		love.graphics.setColor(0, 0, 0, 0.95)
		love.graphics.rectangle("fill", v12, v13, v8, v9)
	else
		ui.tooltip:drawPixelRoundedRect(v12, v13, v8, v9, {
			0,
			0,
			0,
			0.95
		}, nil)
	end

	local v14 = v12 + v8 - v1 + 1

	local function fn109(a1, a2, a3)
		love.graphics.print(a1, a2 - font:getWidth(a1), a3)
	end

	local v15 = v13 + v1 - 1

	love.graphics.setColor(1, 1, 1, 1)
	love.graphics.print(ctx.text, v12 + v1, v15)
	fn109(ctx.total or "", v14, v15)

	for k, section2 in ipairs(ctx.sections or {}) do
		if k > 1 then
			v15 = v15 + v4
		end

		if section2.title then
			v15 = v15 + height

			love.graphics.setColor(1, 1, 1, 1)
			love.graphics.print(section2.title, v12 + v1, v15)
		end

		for i2, row2 in ipairs(section2.rows) do
			v15 = v15 + height

			love.graphics.setColor(0.88, 0.82, 0.73, 1)
			love.graphics.print(row2.name, v12 + v1, v15)
			fn109(row2.amount, v14, v15)
			love.graphics.setColor(0.6, 0.56, 0.5, 1)
			fn109(row2.pct, v12 + v7 + 1, v15)
		end
	end

	if prevFont then
		love.graphics.setFont(prevFont)
	end

	love.graphics.setColor(prevR, prevG, prevB, prevA)
end

local function fn85(ui, slotMachine)
	if not ui or not slotMachine or not slotMachine.text then
		return
	end

	if slotMachine.columns then
		return M.drawDpsHealTip(ui, slotMachine)
	end

	local font = ui.tooltip and ui.tooltip.font or ui.font

	if not font then
		return
	end

	local mx = tonumber(slotMachine.mx or 0) or 0
	local my = tonumber(slotMachine.my or 0) or 0
	local text = tostring(slotMachine.text or "")

	if text == "" then
		return
	end

	local valType = type(slotMachine.lines) == "table" and slotMachine.lines or {}
	local v1 = 4
	local v2 = 4
	local prevFont = love.graphics.getFont()
	local prevR, prevG, prevB, prevA = love.graphics.getColor()

	love.graphics.setFont(font)

	local width = font:getWidth(text)

	for i, item in ipairs(valType) do
		width = math.max(width, font:getWidth(item))
	end

	local height = font:getHeight() + 1 + 4
	local v3 = math.floor(width + v1 * 2 + 0.5)
	local v4 = math.floor(font:getHeight() + height * #valType + v1 * 2 + 0.5)
	local countdown = math.floor(mx + v2 + 0.5)
	local countdown2 = math.floor(my - v4 - v2 + 0.5)
	local v5 = ui.virtual and ui.virtual.W or 640
	local v6 = ui.virtual and ui.virtual.H or 360

	if v5 < countdown + v3 then
		countdown = math.floor(mx - v3 - v2 + 0.5)
	end

	if countdown2 < 0 then
		countdown2 = math.floor(my + v2 + 0.5)
	end

	local v7 = fn1(countdown, 0, math.max(0, v5 - v3))
	local v8 = fn1(countdown2, 0, math.max(0, v6 - v4))

	if ui.tooltip and ui.tooltip.drawPixelRoundedRect then
		ui.tooltip:drawPixelRoundedRect(v7, v8, v3, v4, {
			0,
			0,
			0,
			0.95
		}, nil)
	else
		love.graphics.setColor(0, 0, 0, 0.95)
		love.graphics.rectangle("fill", v7, v8, v3, v4)
	end

	love.graphics.setColor(1, 1, 1, 1)
	love.graphics.print(text, v7 + v1, v8 + v1 - 1)
	love.graphics.setColor(0.88, 0.82, 0.73, 1)

	for j, item2 in ipairs(valType) do
		love.graphics.print(item2, v7 + v1, v8 + v1 - 1 + height * j)
	end

	if prevFont then
		love.graphics.setFont(prevFont)
	end

	love.graphics.setColor(prevR, prevG, prevB, prevA)
end

function M.updateDpsRowAnimations(ui, a1, a2, a3)
	if type(a1) ~= "table" then
		return a1
	end

	local slotList = ui and ui.dpsWindow and ui.dpsWindow.slotList or {}
	local countUpDur = math.max(0.05, tonumber(slotList.countUpDur or 0.65) or 0.65)
	local barFollowSpeed = math.max(0.1, tonumber(slotList.barFollowSpeed or 9) or 9)
	local orderFollowSpeed = math.max(0.1, tonumber(slotList.orderFollowSpeed or 8) or 8)
	local v1 = math.max(0, math.min(0.1, tonumber(a3) or 0))
	local v2 = a2 and a2.mode == "battle"
	local v3 = 0

	for i, item in ipairs(a1) do
		v3 = math.max(v3, math.max(0, tonumber(item and item.damage) or 0))
	end

	local function fn109(battleUnit2, a4, a5)
		local v10 = a4 .. "Value"
		local v11 = a4 .. "Start"
		local v12 = a4 .. "Target"
		local v13 = a4 .. "Time"
		local v14 = tonumber(battleUnit2[v10])

		if v14 == nil then
			v14 = v2 and 0 or a5
		end

		if tonumber(battleUnit2[v12]) ~= a5 then
			battleUnit2[v11] = v14
			battleUnit2[v12] = a5
			battleUnit2[v13] = 0
		end

		if a5 < v14 then
			v14 = a5
			battleUnit2[v11] = a5
			battleUnit2[v13] = countUpDur
		elseif v14 < a5 then
			local v15 = math.min(countUpDur, (tonumber(battleUnit2[v13]) or 0) + v1)
			local v16 = tonumber(battleUnit2[v11]) or v14

			v14 = v16 + (a5 - v16) * (v15 / countUpDur)
			battleUnit2[v13] = v15

			if v15 >= countUpDur then
				v14 = a5
			end
		end

		battleUnit2[v10] = v14

		return math.max(0, math.floor(v14 + 0.0001))
	end

	local v4 = 1 - math.exp(-barFollowSpeed * v1)
	local v5 = 1 - math.exp(-orderFollowSpeed * v1)

	for j, item2 in ipairs(a1) do
		local battleUnit = item2.battleUnit or item2
		local damage = math.max(0, math.floor((tonumber(item2.damage) or 0) + 0.5))
		local skillDamage = math.min(damage, math.max(0, math.floor((tonumber(item2.skillDamage) or 0) + 0.5)))

		item2.displayDamage = fn109(battleUnit, "_dpsDisplayDamage", damage)
		item2.displaySkillDamage = fn109(battleUnit, "_dpsDisplaySkillDamage", skillDamage)

		local v6 = v3 > 0 and fn1(damage / v3, 0, 1) or 0
		local v7 = v3 > 0 and fn1(skillDamage / v3, 0, 1) or 0
		local dpsDisplayBar = tonumber(battleUnit._dpsDisplayBar)
		local dpsDisplaySkillBar = tonumber(battleUnit._dpsDisplaySkillBar)

		if dpsDisplayBar == nil then
			dpsDisplayBar = v2 and 0 or v6
		end

		if dpsDisplaySkillBar == nil then
			dpsDisplaySkillBar = v2 and 0 or v7
		end

		local countdown = dpsDisplayBar + (v6 - dpsDisplayBar) * v4
		local countdown2 = dpsDisplaySkillBar + (v7 - dpsDisplaySkillBar) * v4

		if math.abs(countdown - v6) < 0.0005 then
			countdown = v6
		end

		if math.abs(countdown2 - v7) < 0.0005 then
			countdown2 = v7
		end

		battleUnit._dpsDisplayBar = countdown
		battleUnit._dpsDisplaySkillBar = countdown2
		item2.displayBar = fn1(countdown, 0, 1)
		item2.displaySkillBar = fn1(countdown2, 0, item2.displayBar)

		local itemDamage = math.min(damage - skillDamage, math.max(0, math.floor((tonumber(item2.itemDamage) or 0) + 0.5)))
		local v8 = v3 > 0 and fn1(itemDamage / v3, 0, 1) or 0
		local dpsDisplayItemBar = tonumber(battleUnit._dpsDisplayItemBar)

		if dpsDisplayItemBar == nil then
			dpsDisplayItemBar = v2 and 0 or v8
		end

		local countdown3 = dpsDisplayItemBar + (v8 - dpsDisplayItemBar) * v4

		if math.abs(countdown3 - v8) < 0.0005 then
			countdown3 = v8
		end

		battleUnit._dpsDisplayItemBar = countdown3
		item2.displayItemBar = fn1(countdown3, 0, math.max(0, item2.displayBar - item2.displaySkillBar))

		local dpsDisplayOrder = tonumber(battleUnit._dpsDisplayOrder)

		if dpsDisplayOrder == nil then
			dpsDisplayOrder = j
		end

		local v9 = dpsDisplayOrder + (j - dpsDisplayOrder) * v5

		if math.abs(v9 - j) < 0.001 then
			v9 = j
		end

		battleUnit._dpsDisplayOrder = v9
		item2.displayOrder = v9
	end

	return a1
end

M.DPS_ITEM_COLOR = {
	0.8784313725490196,
	0.6588235294117647,
	0.22745098039215686,
	1
}

function M.dpsItemShareWidth(opts, a1, damageBarW, a2, weight)
	if not opts then
		return 0
	end

	local itemDamage = math.max(0, math.floor((tonumber(opts.itemDamage) or 0) + 0.5))
	local displayItemBar = opts.displayItemBar or a1 > 0 and fn1(itemDamage / a1, 0, 1) or 0

	return math.min(math.max(0, a2 - weight), math.floor(damageBarW * displayItemBar + 0.5))
end

M.DPS_TABS = {
	{
		id = "damage",
		nameKey = "dps_tab_damage"
	},
	{
		id = "taken",
		nameKey = "dps_tab_taken"
	},
	{
		id = "heal",
		nameKey = "dps_tab_heal"
	},
	{
		id = "kills",
		nameKey = "dps_tab_kills"
	}
}
M.DPS_TAB_TOP = 228
M.DPS_BAR_COLORS = {
	damage = {
		base = {
			0.788235294117647,
			0.35294117647058826,
			0.21176470588235294,
			1
		},
		shadow = {
			0.4235294117647059,
			0.14901960784313725,
			0.058823529411764705,
			1
		}
	},
	taken = {
		base = {
			0.7529411764705882,
			0.2196078431372549,
			0.2196078431372549,
			1
		},
		shadow = {
			0.3607843137254902,
			0.10588235294117647,
			0.10588235294117647,
			1
		},
		second = {
			0.5843137254901961,
			0.6784313725490196,
			0.7058823529411765,
			1
		}
	},
	heal = {
		base = {
			0.30980392156862746,
			0.6588235294117647,
			0.35294117647058826,
			1
		},
		shadow = {
			0.14901960784313725,
			0.3137254901960784,
			0.16862745098039217,
			1
		}
	},
	kills = {
		base = {
			0.5843137254901961,
			0.6784313725490196,
			0.7058823529411765,
			1
		},
		shadow = {
			0.30980392156862746,
			0.37254901960784315,
			0.40784313725490196,
			1
		}
	}
}
M.DPS_PANEL_TONES = {
	light = {
		0.3843137254901961,
		0.3333333333333333,
		0.396078431372549,
		1
	},
	dark = {
		0.1803921568627451,
		0.13333333333333333,
		0.1843137254901961,
		1
	},
	body = {
		0.24313725490196078,
		0.20784313725490197,
		0.27450980392156865,
		1
	},
	hover = {
		0.21176470588235294,
		0.17254901960784313,
		0.23137254901960785,
		1
	}
}

function M.getDpsTab(ui)
	local dpsWindow = ui and ui._dpsWindow

	return dpsWindow and dpsWindow.tab or "damage"
end

function M.dpsBarColors(slotList, opts)
	local tab = M.DPS_BAR_COLORS[opts and opts.tab or "damage"] or M.DPS_BAR_COLORS.damage

	return tab.base, tab.shadow, tab.second or slotList and slotList.skillDamageColor or {
		0.2901960784313726,
		0.5607843137254902,
		0.9058823529411765,
		1
	}
end

function M.dpsTabRows(a1, a2)
	if type(a1) ~= "table" or a2 == nil or a2 == "damage" then
		return a1
	end

	local list4 = {}

	for i, item in ipairs(a1) do
		local v1 = {
			unit = item.unit,
			battleUnit = item.battleUnit,
			kind = item.kind,
			sym = item.sym,
			tab = a2,
			_order = i
		}

		if a2 == "taken" then
			v1.damage = (tonumber(item.taken) or 0) + (tonumber(item.takenShield) or 0)
			v1.skillDamage, v1.itemDamage = tonumber(item.takenShield) or 0, 0
			v1.shieldSrc, v1.shieldFrom = item.shieldSrc, item.shieldFrom
		elseif a2 == "kills" then
			v1.damage, v1.skillDamage, v1.itemDamage = tonumber(item.kills) or 0, 0, 0
			v1.runKills = tonumber(item.runKills) or 0
		else
			v1.damage, v1.skillDamage = tonumber(item.healed) or 0, 0
			v1.itemDamage, v1.itemDamageBy = tonumber(item.healedItem) or 0, item.healedItemBy
			v1.healSrc, v1.healTo = item.healSrc, item.healTo
		end

		list4[#list4 + 1] = v1
	end

	table.sort(list4, function(a, b)
		if a.damage ~= b.damage then
			return a.damage > b.damage
		end

		return a._order < b._order
	end)

	return list4
end

M.DPS_TAB_HANG = 28

function M.dpsTabRects(ui, a1)
	local tabs = ui and ui.dpsWindow and ui.dpsWindow.tabs or {}
	local v1 = a1.x + (tonumber(tabs.x) or 502)
	local v2 = a1.y + M.DPS_TAB_TOP
	local weight = tonumber(tabs.w) or 30
	local gap = tonumber(tabs.gap) or 2
	local v3 = {}

	for i, item in ipairs(M.DPS_TABS) do
		v3[i] = {
			tab = item,
			x = v1 + (i - 1) * (weight + gap),
			y = v2,
			w = weight,
			h = M.DPS_TAB_HANG
		}
	end

	return v3
end

function M.dpsTabIconPath(self)
	return "src/sprites/icons/dpstab/" .. self.id .. ".png"
end

M._dpsTabIcons = {}

function M.dpsTabIcon(a1)
	local dpsTabIcons = M._dpsTabIcons[a1]

	if dpsTabIcons == nil then
		local ok, res = pcall(love.graphics.newImage, a1)

		dpsTabIcons = ok and res or false

		if dpsTabIcons then
			dpsTabIcons:setFilter("nearest", "nearest")
		end

		M._dpsTabIcons[a1] = dpsTabIcons
	end

	return dpsTabIcons or nil
end

function M.dpsTabFill(a1, a2, a3, a4, a5)
	if a3 <= 0 or a4 <= 0 then
		return
	end

	love.graphics.setColor(a5)
	love.graphics.rectangle("fill", a1, a2, a3, a4)
end

function M.drawDpsTabs(ui, a1, bf)
	if not ui or not a1 then
		return
	end

	local DPS_PANEL_TONES = M.DPS_PANEL_TONES
	local dpsTabFill = M.dpsTabFill
	local dpsTab = M.getDpsTab(ui)
	local dpsTabHover = ui._dpsTabHover

	love.graphics.push("all")
	love.graphics.setShader()

	for i, dpsTabRect in ipairs(M.dpsTabRects(ui, a1)) do
		local v1 = dpsTabRect.tab.id == dpsTab
		local v2 = dpsTabRect.x
		local v3 = dpsTabRect.x + dpsTabRect.w
		local v4 = dpsTabRect.w
		local v5 = v1 and dpsTabRect.y - 6 or dpsTabRect.y
		local v6 = dpsTabRect.y + dpsTabRect.h - 6

		dpsTabFill(v2 + 4, v5, v4 - 8, v6 - v5, v1 and DPS_PANEL_TONES.body or dpsTabHover == dpsTabRect.tab.id and DPS_PANEL_TONES.hover or DPS_PANEL_TONES.dark)
		dpsTabFill(v2, v5, 4, v6 - v5, DPS_PANEL_TONES.light)
		dpsTabFill(v3 - 4, v5, 4, v6 - v5, DPS_PANEL_TONES.light)
		dpsTabFill(v2 + 4, v6 - 2, 2, 2, DPS_PANEL_TONES.light)
		dpsTabFill(v3 - 6, v6 - 2, 2, 2, DPS_PANEL_TONES.light)
		dpsTabFill(v2, v6, 2, 2, DPS_PANEL_TONES.dark)
		dpsTabFill(v2 + 2, v6, v4 - 4, 2, DPS_PANEL_TONES.light)
		dpsTabFill(v3 - 2, v6, 2, 2, DPS_PANEL_TONES.dark)
		dpsTabFill(v2 + 2, v6 + 2, 2, 2, DPS_PANEL_TONES.dark)
		dpsTabFill(v2 + 4, v6 + 2, v4 - 8, 2, DPS_PANEL_TONES.light)
		dpsTabFill(v3 - 4, v6 + 2, 2, 2, DPS_PANEL_TONES.dark)
		dpsTabFill(v2 + 4, v6 + 4, v4 - 8, 2, DPS_PANEL_TONES.dark)

		local v7 = M.dpsTabIcon(M.dpsTabIconPath(dpsTabRect.tab))

		if v7 then
			local v8 = v1 and 1 or dpsTabHover == dpsTabRect.tab.id and 0.82 or 0.55
			local width = v7:getWidth() * 2
			local height = v7:getHeight() * 2

			love.graphics.setColor(v8, v8, v8, 1)
			love.graphics.draw(v7, v2 + 4 + math.floor((v4 - 8 - width) * 0.5), dpsTabRect.y + math.floor((v6 - dpsTabRect.y - height) * 0.5), 0, 2, 2)
		end
	end

	love.graphics.pop()
end

function M.setDpsTab(ui, a1, a2)
	local v1 = fn72(ui)

	if not v1 or M.getDpsTab(ui) == a2 then
		return false
	end

	v1.tab = a2

	for i, item in ipairs(fn77(a1, ui) or {}) do
		local battleUnit = item.battleUnit or item

		for j, item2 in ipairs({
			"_dpsDisplayDamage",
			"_dpsDisplaySkillDamage"
		}) do
			battleUnit[item2 .. "Value"], battleUnit[item2 .. "Start"], battleUnit[item2 .. "Target"], battleUnit[item2 .. "Time"] = 0, 0, nil, 0
		end

		battleUnit._dpsDisplayBar, battleUnit._dpsDisplaySkillBar, battleUnit._dpsDisplayItemBar = 0, 0, 0
	end

	return true
end

function M.drawDpsItemShare(slotList, opts, a1, damageBarX, a2, damageBarW, damageBarH, damageBarShadowBottomPx, a3, weight)
	local v1 = M.dpsItemShareWidth(opts, a1, damageBarW, a3, weight)

	if v1 <= 0 then
		return 0
	end

	local itemDamageColor = slotList and slotList.itemDamageColor or M.DPS_ITEM_COLOR
	local v2 = damageBarX + a3 - weight - v1

	love.graphics.setColor(itemDamageColor[1] * 0.48, itemDamageColor[2] * 0.48, itemDamageColor[3] * 0.48, itemDamageColor[4] or 1)

	if damageBarShadowBottomPx > 0 then
		love.graphics.rectangle("fill", v2, a2 + damageBarH, v1, damageBarShadowBottomPx)
	end

	love.graphics.setColor(itemDamageColor[1], itemDamageColor[2], itemDamageColor[3], itemDamageColor[4] or 1)
	love.graphics.rectangle("fill", v2, a2, v1, damageBarH)

	return v1
end

function M.dpsListOffstage(ui, a1, a2)
	local dpsWindow = ui and ui._dpsWindow

	if not dpsWindow or not a1 or not ui.virtual then
		return false
	end

	if dpsWindow.open == true or (tonumber(dpsWindow.progress) or 0) ~= 0 then
		return false
	end

	if a2 and a2.gameOver == true then
		return false
	end

	local v1 = tonumber(ui.virtual.W) or 640
	local mouseX = ui.tooltip and tonumber(ui.tooltip.mouseX)

	if mouseX and v1 <= mouseX then
		return false
	end

	local slotList = ui.dpsWindow and ui.dpsWindow.slotList or {}

	return math.floor(a1.x + (tonumber(slotList.x or 476) or 476) + 0.5) >= v1 + 10
end

local function fn86(ui, a1, a2, bf)
	if not ui or not a1 or not a2 or not a2.ui then
		return
	end

	local dpsSlot = a2.ui.dpsSlot
	local v1 = fn72(ui)

	if not v1 then
		return
	end

	local slotList = ui.dpsWindow and ui.dpsWindow.slotList or {}
	local v2 = fn77(bf, ui)
	local v3 = love.timer and love.timer.getDelta and love.timer.getDelta() or 0

	M.updateDpsRowAnimations(ui, v2, bf, v3)

	local v4 = v2 and #v2 or fn76(bf)

	if v4 <= 0 then
		v1.scroll = 0
		v1.scrollTarget = 0

		fn83(ui, a1, slotList, v1, 0, math.max(1, tonumber(slotList.viewH or 156) or 156))

		ui._dpsEmptyOverlayVisible = true

		local emptyText = ui.dpsWindow and ui.dpsWindow.emptyText

		if not emptyText or emptyText.highRes ~= false then
			ui._dpsEmptyOverlayPanelRect = a1
		else
			fn81(ui, a1)
		end

		return
	end

	ui._dpsEmptyOverlayVisible = false
	ui._dpsEmptyOverlayPanelRect = nil

	if not dpsSlot then
		return
	end

	local scale = math.max(1, math.floor(tonumber(slotList.scale or 2) or 2))
	local width = dpsSlot:getWidth()
	local height = dpsSlot:getHeight()
	local gap = tonumber(slotList.gap or 4) or 4
	local viewH = math.max(1, tonumber(slotList.viewH or 156) or 156)
	local dur, v5 = fn80(ui, bf, a2)
	local v6 = love.timer and love.timer.getDelta and love.timer.getDelta() or 0
	local v7 = math.min(1, v6 * 14)

	v1.scroll = (v1.scroll or 0) + ((v1.scrollTarget or 0) - (v1.scroll or 0)) * v7
	v1.scroll = fn1(v1.scroll or 0, 0, dur)

	if M.dpsListOffstage(ui, a1, bf) then
		love.graphics.setColor(1, 1, 1, 1)

		return
	end

	local v8 = math.floor(a1.x + (tonumber(slotList.x or 476) or 476) + 0.5)
	local v9 = math.floor(a1.y + (tonumber(slotList.y or 52) or 52) + 0.5)
	local damageBarX = tonumber(slotList.damageBarX or 40) or 40
	local damageBarW = math.max(1, tonumber(slotList.damageBarW or 92) or 92)
	local damageBarH = math.max(2, tonumber(slotList.damageBarH or 5) or 5)
	local damageBarOffsetY = tonumber(slotList.damageBarOffsetY or 15) or 15
	local damageBarShadowBottomPx = math.max(0, math.floor(tonumber(slotList.damageBarShadowBottomPx or 1) or 1))
	local damageBarShadowLeftPx = math.max(0, math.floor(tonumber(slotList.damageBarShadowLeftPx or 2) or 2))
	local damageTextOffsetX = tonumber(slotList.damageTextOffsetX or 0) or 0
	local damageTextOffsetY = tonumber(slotList.damageTextOffsetY or 2) or 2
	local portraitX = tonumber(slotList.portraitX or 3) or 3
	local portraitY = tonumber(slotList.portraitY or 3) or 3
	local portraitScale = math.max(1, math.floor(tonumber(slotList.portraitScale or 1) or 1))
	local dpsHoverRowIndex = tonumber(ui._dpsHoverRowIndex or 0) or 0
	local v10 = 0

	if v2 then
		for i, item in ipairs(v2) do
			v10 = math.max(v10, tonumber(item and item.damage or 0) or 0)
		end
	end

	if bf and bf.gameOver == true then
		love.graphics.push("all")

		local v11 = fn9(ui)

		if v11 then
			love.graphics.setFont(v11)
		end

		local v12 = math.max(1, math.floor(math.max(width * scale, damageBarX + damageBarW + 28) + 0.5))
		local v13, v14 = love.graphics.transformPoint(v8, v9)
		local v15, v16 = love.graphics.transformPoint(v8 + v12, v9 + viewH)
		local v17 = math.floor(math.min(v13, v15) + 0.5)
		local v18 = math.floor(math.min(v14, v16) + 0.5)
		local v19 = math.max(1, math.floor(math.abs(v15 - v13) + 0.5))
		local v20 = math.max(1, math.floor(math.abs(v16 - v14) + 0.5))

		love.graphics.intersectScissor(v17, v18, v19, v20)

		for j = 1, v4 do
			local opts = v2 and v2[j]
			local v21 = fn78(opts, j)
			local v22 = math.floor((v21 - 1) * (height * scale + gap) - (v1.scroll or 0) + 0.5)

			if v22 + height * scale >= 0 and v22 <= viewH then
				love.graphics.setShader()
				love.graphics.setColor(1, 1, 1, 1)

				if opts and j == dpsHoverRowIndex then
					local hoverOutlineRadiusPx = slotList.hoverOutlineRadiusPx or ui and ui.dpsButton and ui.dpsButton.outlineRadiusPx or 1
					local v23 = fn15(hoverOutlineRadiusPx) or dpsSlot
					local hoverOutlineColor = slotList.hoverOutlineColor or ui and ui.dpsButton and ui.dpsButton.outlineColor or {
						0.9294117647058824,
						0.9019607843137255,
						0.9529411764705882,
						1
					}

					love.graphics.setColor(hoverOutlineColor[1] or 1, hoverOutlineColor[2] or 1, hoverOutlineColor[3] or 1, hoverOutlineColor[4] or 1)
					love.graphics.draw(v23, v8, v9 + v22, 0, scale, scale)
					love.graphics.setColor(1, 1, 1, 1)
				end

				if opts then
					local v24 = fn13(a2, bf, opts)

					if v24 then
						love.graphics.setColor(1, 1, 1, 1)
						love.graphics.draw(v24, v8 + portraitX, v9 + v22 + portraitY, 0, portraitScale, portraitScale)
					end
				end

				local v25 = fn20(opts)

				if not opts or not fn23(ui, v25) then
					love.graphics.draw(dpsSlot, v8, v9 + v22, 0, scale, scale)
				else
					love.graphics.draw(dpsSlot, v8, v9 + v22, 0, scale, scale)
					love.graphics.setShader()
				end

				if opts then
					local damage = math.max(0, math.floor((tonumber(opts.displayDamage or opts.damage or 0) or 0) + 0.5))
					local skillDamage = math.max(0, math.floor((tonumber(opts.displaySkillDamage or opts.skillDamage or 0) or 0) + 0.5))
					local v26 = math.min(skillDamage, damage)
					local displayBar = opts.displayBar or v10 > 0 and fn1(damage / v10, 0, 1) or 0
					local displaySkillBar = opts.displaySkillBar or v10 > 0 and fn1(v26 / v10, 0, 1) or 0
					local damageBarX2 = v8 + damageBarX
					local v27 = v9 + v22 + damageBarOffsetY
					local v28 = math.floor(damageBarW * displayBar + 0.5)
					local weight = math.min(v28, math.floor(damageBarW * displaySkillBar + 0.5))
					local v29 = math.max(damageBarH, damageBarH + damageBarShadowBottomPx)

					love.graphics.setColor(0.14, 0.11, 0.16, 0.72)
					love.graphics.rectangle("fill", damageBarX2, v27, damageBarW, v29)

					if v28 > 0 then
						local v30, v31, v32 = M.dpsBarColors(slotList, opts)

						love.graphics.setColor(v31)

						if damageBarShadowBottomPx > 0 then
							love.graphics.rectangle("fill", damageBarX2, v27 + damageBarH, v28, damageBarShadowBottomPx)
						end

						local v33 = math.min(damageBarShadowLeftPx, v28)

						if v33 > 0 then
							love.graphics.rectangle("fill", damageBarX2, v27, v33, damageBarH)
						end

						love.graphics.setColor(v30)
						love.graphics.rectangle("fill", damageBarX2 + v33, v27, math.max(0, v28 - v33), damageBarH)

						if weight > 0 then
							local v34 = v32[1]
							local v35 = v32[2]
							local v36 = v32[3]
							local v37 = v32[4] or 1
							local v38 = damageBarX2 + math.max(0, v28 - weight)

							love.graphics.setColor(v34 * 0.48, v35 * 0.48, v36 * 0.48, v37)

							if damageBarShadowBottomPx > 0 then
								love.graphics.rectangle("fill", v38, v27 + damageBarH, weight, damageBarShadowBottomPx)
							end

							love.graphics.setColor(v34, v35, v36, v37)
							love.graphics.rectangle("fill", v38, v27, weight, damageBarH)
						end

						M.drawDpsItemShare(slotList, opts, v10, damageBarX2, v27, damageBarW, damageBarH, damageBarShadowBottomPx, v28, weight)
					end

					local v39 = tostring(damage)
					local prevFont = love.graphics.getFont()
					local v40 = prevFont and prevFont:getWidth(v39) or 0
					local v41 = math.floor(damageBarX2 + (damageBarW - v40) * 0.5 + damageTextOffsetX + 0.5)
					local v42 = math.floor(v9 + v22 + damageTextOffsetY + 0.5)

					love.graphics.setColor(0.88, 0.82, 0.73, 0.95)
					love.graphics.print(v39, v41, v42)
				end

				love.graphics.setShader()
				love.graphics.setColor(1, 1, 1, 1)
			end
		end

		love.graphics.pop()
		fn83(ui, a1, slotList, v1, dur, v5)

		return
	end

	local v43 = math.max(1, math.floor(math.max(width * scale, damageBarX + damageBarW + 28) + 0.5))
	local v44 = math.max(1, math.ceil(viewH))

	if not s7 or v43 > s7:getWidth() or v44 > s7:getHeight() then
		local ok, res = pcall(love.graphics.newCanvas, v43, v44)

		if not ok or not res then
			return
		end

		res:setFilter("nearest", "nearest")

		if s7 then
			pcall(s7.release, s7)
		end

		s7 = res
	end

	love.graphics.push("all")

	local v45 = fn9(ui)

	love.graphics.setCanvas(s7)
	love.graphics.origin()
	love.graphics.setScissor()
	love.graphics.setStencilTest()
	love.graphics.setShader()
	love.graphics.setBlendMode("alpha", "alphamultiply")
	love.graphics.clear(0, 0, 0, 0)
	love.graphics.setColor(1, 1, 1, 1)

	if v45 then
		love.graphics.setFont(v45)
	end

	for k = 1, v4 do
		local v46 = v2 and v2[k]
		local v47 = fn78(v46, k)
		local v48 = math.floor((v47 - 1) * (height * scale + gap) - (v1.scroll or 0) + 0.5)

		if v48 + height * scale >= 0 and v48 <= viewH then
			if v46 and k == dpsHoverRowIndex then
				local hoverOutlineRadiusPx2 = slotList.hoverOutlineRadiusPx or ui and ui.dpsButton and ui.dpsButton.outlineRadiusPx or 1
				local v49 = fn15(hoverOutlineRadiusPx2) or dpsSlot
				local hoverOutlineColor2 = slotList.hoverOutlineColor or ui and ui.dpsButton and ui.dpsButton.outlineColor or {
					0.9294117647058824,
					0.9019607843137255,
					0.9529411764705882,
					1
				}

				love.graphics.setShader()
				love.graphics.setColor(hoverOutlineColor2[1] or 1, hoverOutlineColor2[2] or 1, hoverOutlineColor2[3] or 1, hoverOutlineColor2[4] or 1)
				love.graphics.draw(v49, 0, v48, 0, scale, scale)
				love.graphics.setColor(1, 1, 1, 1)
			end

			if v2 and v2[k] then
				local v50 = fn13(a2, bf, v2[k])

				if v50 then
					love.graphics.setColor(1, 1, 1, 1)
					love.graphics.draw(v50, portraitX, v48 + portraitY, 0, portraitScale, portraitScale)
				end
			end

			local v51 = fn20(v46)

			if not v46 or not fn23(ui, v51) then
				love.graphics.draw(dpsSlot, 0, v48, 0, scale, scale)
			else
				love.graphics.draw(dpsSlot, 0, v48, 0, scale, scale)
				love.graphics.setShader()
			end

			if v2 and v2[k] then
				local damage2 = math.max(0, math.floor((tonumber(v2[k].displayDamage or v2[k].damage or 0) or 0) + 0.5))
				local skillDamage2 = math.max(0, math.floor((tonumber(v2[k].displaySkillDamage or v2[k].skillDamage or 0) or 0) + 0.5))
				local v52 = math.min(skillDamage2, damage2)
				local displayBar2 = v2[k].displayBar or v10 > 0 and fn1(damage2 / v10, 0, 1) or 0
				local displaySkillBar2 = v2[k].displaySkillBar or v10 > 0 and fn1(v52 / v10, 0, 1) or 0
				local v53 = v48 + damageBarOffsetY
				local v54 = math.floor(damageBarW * displayBar2 + 0.5)
				local weight2 = math.min(v54, math.floor(damageBarW * displaySkillBar2 + 0.5))
				local v55 = math.max(damageBarH, damageBarH + damageBarShadowBottomPx)

				love.graphics.setColor(0.14, 0.11, 0.16, 0.72)
				love.graphics.rectangle("fill", damageBarX, v53, damageBarW, v55)

				if v54 > 0 then
					local v56, v57, v58 = M.dpsBarColors(slotList, v2[k])

					love.graphics.setColor(v57)

					if damageBarShadowBottomPx > 0 then
						love.graphics.rectangle("fill", damageBarX, v53 + damageBarH, v54, damageBarShadowBottomPx)
					end

					local v59 = math.min(damageBarShadowLeftPx, v54)

					if v59 > 0 then
						love.graphics.rectangle("fill", damageBarX, v53, v59, damageBarH)
					end

					love.graphics.setColor(v56)
					love.graphics.rectangle("fill", damageBarX + v59, v53, math.max(0, v54 - v59), damageBarH)

					if weight2 > 0 then
						local v60 = v58[1] or 0.2901960784313726
						local v61 = v58[2] or 0.5607843137254902
						local v62 = v58[3] or 0.9058823529411765
						local v63 = v58[4] or 1
						local v64 = damageBarX + math.max(0, v54 - weight2)

						love.graphics.setColor(v60 * 0.48, v61 * 0.48, v62 * 0.48, v63)

						if damageBarShadowBottomPx > 0 then
							love.graphics.rectangle("fill", v64, v53 + damageBarH, weight2, damageBarShadowBottomPx)
						end

						love.graphics.setColor(v60, v61, v62, v63)
						love.graphics.rectangle("fill", v64, v53, weight2, damageBarH)
					end

					M.drawDpsItemShare(slotList, v2[k], v10, damageBarX, v53, damageBarW, damageBarH, damageBarShadowBottomPx, v54, weight2)
				end

				local v65 = tostring(damage2)
				local prevFont2 = love.graphics.getFont()
				local v66 = prevFont2 and prevFont2:getWidth(v65) or 0
				local v67 = math.floor(damageBarX + (damageBarW - v66) * 0.5 + damageTextOffsetX + 0.5)
				local v68 = math.floor(v48 + damageTextOffsetY + 0.5)

				love.graphics.setColor(0.88, 0.82, 0.73, 0.95)
				love.graphics.print(v65, v67, v68)
				love.graphics.setColor(1, 1, 1, 1)
			end
		end
	end

	love.graphics.pop()

	local width2 = s7:getWidth()
	local height2 = s7:getHeight()

	if not s8 then
		s8 = love.graphics.newQuad(0, 0, v43, v44, width2, height2)
	else
		s8:setViewport(0, 0, v43, v44, width2, height2)
	end

	local prevBlend, prevAlphaMode = love.graphics.getBlendMode()

	love.graphics.setBlendMode("alpha", "premultiplied")
	love.graphics.setColor(1, 1, 1, 1)
	love.graphics.draw(s7, s8, v8, v9)
	love.graphics.setBlendMode(prevBlend, prevAlphaMode)
	fn83(ui, a1, slotList, v1, dur, v5)
end

function M.windowTitleFit(ui, a1, a2, scale, a3, a4)
	a2 = a2 or love.graphics.getFont()

	local TextFit = require("src.ui.widgets").text_fit
	local v1 = (ui and ui.virtual and ui.virtual.W or 640) - 4 - a3

	local function fn109(scale3, a5)
		return TextFit.fit(a5, v1, a2, {
			maxLines = 2,
			maxH = 22,
			scale = scale3,
			steps = {
				1
			}
		})
	end

	local scale2 = scale

	for i, item in ipairs(a4 or {}) do
		local v2 = fn109(scale, item)

		if not v2.small and not v2.scroll then
			scale2 = math.min(scale2, v2.scale or scale2)
		end
	end

	return fn109(scale2, a1), v1
end

function M.windowTitleTop(slotMachine, a1, scale, a2, a3)
	local scale2 = slotMachine.scale or 1
	local v1 = math.ceil(slotMachine.font:getHeight() * scale2)
	local v2 = v1 + (#slotMachine.lines - 1) * (v1 + 2)

	if a3 and (#slotMachine.lines > 1 or scale2 ~= scale or slotMachine.small or slotMachine.scroll) then
		local v3 = (scale2 + (v2 - v1) + (slotMachine.font:getHeight() + 2) * scale2) * 0.5

		return math.floor(a3.y + a3.h * 0.5 - v3), v2
	end

	return math.floor(a2 + a1:getHeight() * scale * 0.5 - 12 + 0.5) + math.floor((24 - v2) * 0.5 + 0.5), v2
end

function M.drawWindowTitleFitted(ui, a1, a2, scale, a3, a4, a5, a6, a7)
	a2 = a2 or love.graphics.getFont()

	local slotMachine, v1 = M.windowTitleFit(ui, a1, a2, scale, a5 or a3, a7)
	local v2, v3 = M.windowTitleTop(slotMachine, a2, scale, a4, a6)

	require("src.ui.widgets").text_fit.draw(slotMachine, a3, v2, v1, v3, {
		lineGap = 2,
		key = "window_title:" .. a1
	})

	return slotMachine, v2
end

function M.drawWindowMessageFitted(ui, a1, prevFont, scale, a2, a3, a4)
	prevFont = prevFont or love.graphics.getFont()

	local TextFit = require("src.ui.widgets").text_fit
	local v1 = ui and ui.virtual and ui.virtual.W or 640
	local v2 = math.max(16, v1 - 4 - (a4 or a2))
	local v3 = TextFit.fit(a1, v2 * 2, prevFont, {
		maxLines = 2,
		scale = scale
	})

	TextFit.draw(v3, math.floor(a2 - v2 + 0.5), math.floor(a3 - 14 + 0.5), v2 * 2, 28, {
		align = "center",
		key = "window_message:" .. a1
	})
end

function M.dpsWindowTitleText(ui, a1, a2)
	local title = ui and ui.dpsWindow and ui.dpsWindow.title or {}
	local currentGameLang = _G.currentGameLang or "ko"
	local v1 = a1 and a1.mode == "battle"

	if a2 and a2 ~= "damage" then
		return tostring(Language.getText((v1 and "dps_window_title_current_" or "dps_window_title_") .. a2, currentGameLang))
	end

	local v2 = v1 and "dps_window_title_current" or title.textKey or title.langKey
	local v3 = v2 and Language.getText(v2, currentGameLang) or nil
	local text = Language.getText(v1 and "dps_window_title_current" or "dps_window_title", currentGameLang)

	text = currentGameLang == "ko" and (v1 and "현재 전투 피해량" or title.text) or text

	return tostring(v3 and v3 ~= v2 and v3 or text)
end

local function fn87(ui, a1, bf)
	if not ui or not a1 then
		return
	end

	local title = ui.dpsWindow and ui.dpsWindow.title or nil

	if title == false then
		return
	end

	title = title or {}

	local v1 = bf or rawget(_G, "battlefield")
	local v2 = M.dpsWindowTitleText(ui, v1, M.getDpsTab(ui))

	if v2 == "" then
		return
	end

	local v3 = fn10(ui)
	local prevFont = love.graphics.getFont()
	local prevR, prevG, prevB, prevA = love.graphics.getColor()

	if v3 then
		love.graphics.setFont(v3)
	end

	local scale = tonumber(title.scale or 1.5) or 1.5
	local v4 = math.floor(a1.x + (tonumber(title.x or 510) or 510) + 0.5)
	local v5 = math.floor(a1.y + (tonumber(title.y or 26) or 26) + 0.5)
	local color = title.color or {
		1,
		0.9,
		0.5,
		1
	}

	love.graphics.setColor(color[1] or 1, color[2] or 1, color[3] or 1, color[4] or 1)

	local v6 = (tonumber(ui.dpsWindow and ui.dpsWindow.offsetX or 0) or 0) + (tonumber(title.x or 510) or 510)
	local list4 = {}

	for i, item in ipairs(M.DPS_TABS) do
		list4[#list4 + 1] = M.dpsWindowTitleText(ui, v1, item.id)
	end

	local v7 = {
		y = a1.y + (tonumber(title.barY or 16) or 16),
		h = tonumber(title.barH or 24) or 24
	}

	M.drawWindowTitleFitted(ui, v2, v3, scale, v4, v5, v6, v7, list4)

	if prevFont then
		love.graphics.setFont(prevFont)
	end

	love.graphics.setColor(prevR, prevG, prevB, prevA)
end

local function fn88(ui, a1)
	if not ui or not a1 then
		return
	end

	local title = ui.synergyWindow and ui.synergyWindow.title or nil

	if title == false then
		return
	end

	title = title or {}

	local currentGameLang = _G.currentGameLang or "ko"
	local textKey = title.textKey or title.langKey or "synergy_window_title"
	local text = Language.getText(textKey, currentGameLang)
	local text2 = Language.getText("synergy_window_title", currentGameLang)

	if currentGameLang == "ko" and title.text then
		text2 = title.text
	end

	local v1 = tostring(text and text ~= textKey and text or text2)

	if v1 == "" then
		return
	end

	local v2 = fn10(ui)
	local prevFont = love.graphics.getFont()
	local prevR, prevG, prevB, prevA = love.graphics.getColor()

	if v2 then
		love.graphics.setFont(v2)
	end

	local scale = tonumber(title.scale or 1.5) or 1.5
	local v3 = math.floor(a1.x + (tonumber(title.x or 510) or 510) + 0.5)
	local v4 = math.floor(a1.y + (tonumber(title.y or 19) or 19) + 0.5)
	local color = title.color or {
		1,
		0.9,
		0.5,
		1
	}

	love.graphics.setColor(color[1] or 1, color[2] or 1, color[3] or 1, color[4] or 1)

	local v5 = (tonumber(ui.synergyWindow and ui.synergyWindow.offsetX or 0) or 0) + (tonumber(title.x or 510) or 510)
	local v6 = {
		y = a1.y + (tonumber(title.barY or 16) or 16),
		h = tonumber(title.barH or 24) or 24
	}

	M.drawWindowTitleFitted(ui, v1, v2, scale, v3, v4, v5, v6)

	if prevFont then
		love.graphics.setFont(prevFont)
	end

	love.graphics.setColor(prevR, prevG, prevB, prevA)
end

local function fn89(ui, a1)
	if not ui or not a1 or a1.sandboxMode ~= true then
		return false
	end

	local v1 = fn72(ui)

	return v1 and v1.open == true and (v1.progress or 0) >= 0.98
end

local function fn90(ui)
	if not ui then
		return nil
	end

	ui._dpsScrollEditor = ui._dpsScrollEditor or {
		active = false,
		savedUntil = 0
	}

	return ui._dpsScrollEditor
end

local function fn91(ui, a1)
	if not ui or not a1 then
		return nil
	end

	local slotList = ui.dpsWindow and ui.dpsWindow.slotList or {}
	local v1 = math.floor(a1.x + (tonumber(slotList.x or 476) or 476) + 0.5)
	local v2 = math.floor(a1.y + (tonumber(slotList.y or 52) or 52) + 0.5)
	local wheelW = math.max(24, math.floor(tonumber(slotList.wheelW or 150) or 150))
	local viewH = math.max(24, math.floor(tonumber(slotList.viewH or 156) or 156))
	local weight = 64
	local v3 = 16
	local v4 = math.floor(v1 + math.max(0, (wheelW - weight) * 0.5) + 0.5)
	local v5 = math.floor(v2 + viewH + 10 + 0.5)

	return {
		box = {
			x = v1,
			y = v2,
			w = wheelW,
			h = viewH
		},
		adjust = {
			x = v4,
			y = v5,
			w = weight,
			h = v3
		},
		save = {
			x = v4,
			y = v5 + 20,
			w = weight,
			h = v3
		}
	}
end

local function pointInRect2(mx, my, rect)
	return rect and mx and my and mx >= rect.x and mx <= rect.x + rect.w and my >= rect.y and my <= rect.y + rect.h
end

local function fn92(rect, a1, a2)
	if not rect then
		return
	end

	if a2 then
		love.graphics.setColor(0.24, 0.34, 0.26, 0.92)
	else
		love.graphics.setColor(0.18, 0.15, 0.2, 0.88)
	end

	love.graphics.rectangle("fill", rect.x, rect.y, rect.w, rect.h)
	love.graphics.setColor(0.72, 0.66, 0.74, 0.95)
	love.graphics.rectangle("line", rect.x + 0.5, rect.y + 0.5, rect.w - 1, rect.h - 1)
	love.graphics.setColor(0.88, 0.84, 0.76, 1)

	local prevFont = love.graphics.getFont()
	local v1 = prevFont and prevFont:getWidth(a1) or 0
	local v2 = prevFont and prevFont:getHeight() or 10

	love.graphics.print(a1, math.floor(rect.x + (rect.w - v1) * 0.5), math.floor(rect.y + (rect.h - v2) * 0.5 - 1))
	love.graphics.setColor(1, 1, 1, 1)
end

local function fn93(ui)
	if not ui or not ui.dpsWindow or not ui.dpsWindow.slotList then
		return false
	end

	local v1 = love and love.filesystem

	if not v1 or not v1.write then
		return false
	end

	local slotList = ui.dpsWindow.slotList

	local function fn109(a1)
		return tonumber(a1 or 0) or 0
	end

	local formatted = string.format("return {\n  slotList = {\n    x = %.3f,\n    y = %.3f,\n    viewH = %.3f,\n    wheelW = %.3f,\n    scrollbarX = %.3f,\n    scrollbarY = %.3f,\n    scrollbarH = %.3f,\n  },\n}\n", fn109(slotList.x), fn109(slotList.y), fn109(slotList.viewH), fn109(slotList.wheelW), fn109(slotList.scrollbarX), fn109(slotList.scrollbarY), fn109(slotList.scrollbarH))

	return v1.write("dps_scroll_tuning.lua", formatted) == true
end

local function fn94(ui, a1, rect)
	if not ui or not ui.dpsWindow or not ui.dpsWindow.slotList or not a1 or not rect then
		return
	end

	local slotList = ui.dpsWindow.slotList

	slotList.x = math.floor(rect.x - a1.x + 0.5)
	slotList.y = math.floor(rect.y - a1.y + 0.5)
	slotList.wheelW = math.max(24, math.floor(rect.w + 0.5))
	slotList.viewH = math.max(24, math.floor(rect.h + 0.5))
	slotList.scrollbarX = math.floor(rect.x - a1.x + slotList.wheelW - 4 + 0.5)
	slotList.scrollbarY = slotList.y
	slotList.scrollbarH = slotList.viewH

	local v1 = fn72(ui)

	if v1 then
		v1.scroll = 0
		v1.scrollTarget = 0
	end
end

local function fn95(ui, a1, bf)
	if not fn89(ui, bf) then
		return
	end

	local v1 = fn90(ui)
	local v2 = fn91(ui, a1)

	if not v2 then
		return
	end

	local prevFont = love.graphics.getFont()

	love.graphics.setFont(FontResolver.developerFont(prevFont))
	fn92(v2.adjust, Language.getText(v1 and v1.active and "editor_editing" or "editor_adjust", "ko"), v1 and v1.active)

	if v1 and v1.active then
		local box = v2.box

		love.graphics.setColor(0.95, 0.9, 0.55, 0.18)
		love.graphics.rectangle("fill", box.x, box.y, box.w, box.h)
		love.graphics.setColor(0.98, 0.92, 0.58, 0.95)
		love.graphics.setLineWidth(1)
		love.graphics.rectangle("line", box.x + 0.5, box.y + 0.5, box.w - 1, box.h - 1)
		love.graphics.setColor(0.98, 0.92, 0.58, 1)

		local v3 = 5

		love.graphics.rectangle("fill", box.x + box.w - v3, box.y + box.h - v3, v3, v3)
		love.graphics.rectangle("fill", box.x + box.w - v3, box.y + math.floor(box.h * 0.5) - 2, v3, v3)
		love.graphics.rectangle("fill", box.x + math.floor(box.w * 0.5) - 2, box.y + box.h - v3, v3, v3)
		fn92(v2.save, Language.getText("editor_save", "ko"), false)

		if (love.timer and love.timer.getTime and love.timer.getTime() or 0) < (v1.savedUntil or 0) then
			love.graphics.setColor(0.78, 0.95, 0.72, 1)
			love.graphics.print(Language.getText("editor_saved", "ko"), v2.save.x + v2.save.w + 6, v2.save.y + 1)
		end

		love.graphics.setColor(1, 1, 1, 1)
	end

	love.graphics.setFont(prevFont)
end

local function fn96(ui)
	local v1 = fn72(ui)

	if not v1 then
		return 0
	end

	local dpsWindow = ui and ui.dpsWindow or {}
	local v2 = love.timer and love.timer.getDelta and love.timer.getDelta() or 0
	local slideDur = math.max(0.001, tonumber(dpsWindow.slideDur or 0.32) or 0.32)
	local open = v1.open and 1 or 0

	if v1.progress == nil then
		v1.progress = open
	end

	local v3 = v2 / slideDur

	if open > v1.progress then
		v1.progress = math.min(open, v1.progress + v3)
	elseif open < v1.progress then
		v1.progress = math.max(open, v1.progress - v3)
	end

	local v4 = fn1(v1.progress or 0, 0, 1)

	if (dpsWindow.ease or "outCubic") == "linear" then
		return v4
	end

	return 1 - (1 - v4) * (1 - v4) * (1 - v4)
end

local function fn97(ui)
	local v1 = fn74(ui)

	if not v1 then
		return 0
	end

	if not Faction.isEnabled() then
		v1.open = false
		v1.progress = 0
		v1.pressUntil = 0
		v1.pressKind = nil

		return 0
	end

	local synergyWindow = ui and ui.synergyWindow or {}
	local v2 = love.timer and love.timer.getDelta and love.timer.getDelta() or 0
	local slideDur = math.max(0.001, tonumber(synergyWindow.slideDur or 0.32) or 0.32)
	local open = v1.open and 1 or 0

	if v1.progress == nil then
		v1.progress = open
	end

	local v3 = v2 / slideDur

	if open > v1.progress then
		v1.progress = math.min(open, v1.progress + v3)
	elseif open < v1.progress then
		v1.progress = math.max(open, v1.progress - v3)
	end

	local v4 = fn1(v1.progress or 0, 0, 1)

	if (synergyWindow.ease or "outCubic") == "linear" then
		return v4
	end

	return 1 - (1 - v4) * (1 - v4) * (1 - v4)
end

local function fn98(ui, a1, a2)
	local dpsWindow = a1 and a1.ui and a1.ui.dpsWindow

	if not dpsWindow or not ui or not ui.virtual then
		return nil
	end

	local dpsWindow2 = ui and ui.dpsWindow or {}
	local width = dpsWindow:getWidth()
	local height = dpsWindow:getHeight()
	local v1 = (ui.virtual.W or 640) / math.max(1, width)
	local v2 = (ui.virtual.H or 360) / math.max(1, height)
	local offsetX = tonumber(dpsWindow2.offsetX or 0) or 0
	local offsetY = tonumber(dpsWindow2.offsetY or 0) or 0
	local dpsButton = a1 and a1.ui and a1.ui.dpsButton
	local dpsButton2 = ui and ui.dpsButton or {}
	local v3 = 1
	local v4 = 0

	if dpsButton then
		local scale = math.max(1, math.floor(tonumber(dpsButton2.scaleStep or dpsButton2.scale or 1) or 1))

		v4 = dpsButton:getWidth() * scale
	end

	local panelLeftX = tonumber(dpsButton2.panelLeftX or dpsWindow2.panelLeftX or 464) or 464
	local panelAttachX = tonumber(dpsButton2.panelAttachX)

	if panelAttachX == nil then
		panelAttachX = panelLeftX - v4
	end

	local v5 = (ui.virtual.W or 640) - v4 + tonumber(dpsButton2.offsetX or 0) - panelAttachX - tonumber(dpsButton2.offsetX or 0)
	local v6 = fn1(a2 or 0, 0, 1)
	local v7 = math.floor(v5 * (1 - v6) + offsetX * v6 + 0.5)
	local v8 = math.floor(offsetY + 0.5)

	return {
		x = v7,
		y = v8,
		w = width * v1,
		h = height * v2,
		sx = v1,
		sy = v2,
		img = dpsWindow,
		iw = width,
		ih = height
	}
end

local function fn99(ui, rect, a1, a2)
	local dpsButton = a1 and a1.ui and a1.ui.dpsButton

	if not dpsButton or not ui or not ui.virtual or not rect then
		return nil
	end

	local dpsButton2 = ui and ui.dpsButton or {}
	local scale = math.max(1, math.floor(tonumber(dpsButton2.scaleStep or dpsButton2.scale or 1) or 1))
	local width = dpsButton:getWidth()
	local height = dpsButton:getHeight()
	local v1

	if dpsButton2.attachToWindow ~= false then
		local v2 = fn98(ui, a1, a2)
		local v3 = tonumber(dpsButton2.panelLeftX or (ui.dpsWindow or {}).panelLeftX or 464) or 464
		local panelAttachX = tonumber(dpsButton2.panelAttachX)

		if panelAttachX == nil then
			panelAttachX = v3 - width * scale
		end

		v1 = math.floor((v2 and v2.x or 0) + panelAttachX + tonumber(dpsButton2.offsetX or 0) + 0.5)
	else
		local v4

		if dpsButton2.x ~= nil then
			v4 = tonumber(dpsButton2.x) or 0
		elseif dpsButton2.alignRight ~= false then
			v4 = (ui.virtual.W or 640) - width * scale
		else
			v4 = rect.x + rect.w - width * scale
		end

		v1 = math.floor(v4 + tonumber(dpsButton2.offsetX or 0) + 0.5)
	end

	local v5
	local fireman = _G.fireman

	if dpsButton2.followFiremanY ~= false and fireman and fireman.image then
		local frameH = fireman.frameH or 20
		local fireman2 = ui and ui.fireman or {}
		local scaleStep = math.max(1, math.floor(fireman2.scaleStep or 2))

		v5 = rect.y + rect.h + (fireman2.offsetY or -16) - frameH * scaleStep
	else
		v5 = rect.y + rect.h - height * scale
	end

	local offsetY = math.floor(v5 + tonumber(dpsButton2.offsetY or 0) + 0.5)

	return {
		x = v1,
		y = offsetY,
		w = width * scale,
		h = height * scale,
		scale = scale,
		img = dpsButton,
		iw = width,
		ih = height
	}
end

local function fn100(ui, a1, a2)
	local dpsWindow = a1 and a1.ui and (a1.ui.synergyWindow or a1.ui.dpsWindow)

	if not dpsWindow or not ui or not ui.virtual then
		return nil
	end

	local synergyWindow = ui and ui.synergyWindow or {}
	local width = dpsWindow:getWidth()
	local height = dpsWindow:getHeight()
	local v1 = (ui.virtual.W or 640) / math.max(1, width)
	local v2 = (ui.virtual.H or 360) / math.max(1, height)
	local offsetX = tonumber(synergyWindow.offsetX or 0) or 0
	local offsetY = tonumber(synergyWindow.offsetY or 0) or 0
	local synergyButton = a1 and a1.ui and a1.ui.synergyButton
	local synergyButton2 = ui and ui.synergyButton or {}
	local v3 = 1
	local v4 = 0

	if synergyButton then
		local scale = math.max(1, math.floor(tonumber(synergyButton2.scaleStep or synergyButton2.scale or 1) or 1))

		v4 = synergyButton:getWidth() * scale
	end

	local panelLeftX = tonumber(synergyButton2.panelLeftX or synergyWindow.panelLeftX or 464) or 464
	local panelAttachX = tonumber(synergyButton2.panelAttachX)

	if panelAttachX == nil then
		panelAttachX = panelLeftX - v4
	end

	local v5 = (ui.virtual.W or 640) - v4 + tonumber(synergyButton2.offsetX or 0) - panelAttachX - tonumber(synergyButton2.offsetX or 0)
	local v6 = fn1(a2 or 0, 0, 1)
	local v7 = math.floor(v5 * (1 - v6) + offsetX * v6 + 0.5)
	local v8 = math.floor(offsetY + 0.5)

	return {
		x = v7,
		y = v8,
		w = width * v1,
		h = height * v2,
		sx = v1,
		sy = v2,
		img = dpsWindow,
		iw = width,
		ih = height
	}
end

local function fn101(ui, rect, a1, a2)
	local synergyButton = a1 and a1.ui and a1.ui.synergyButton

	if not synergyButton or not ui or not ui.virtual or not rect then
		return nil
	end

	local synergyButton2 = ui and ui.synergyButton or {}
	local scale = math.max(1, math.floor(tonumber(synergyButton2.scaleStep or synergyButton2.scale or 1) or 1))
	local width = synergyButton:getWidth()
	local height = synergyButton:getHeight()
	local v1

	if synergyButton2.attachToWindow == false then
		local v2 = synergyButton2.x ~= nil and (tonumber(synergyButton2.x) or 0) or (ui.virtual.W or 640) - width * scale

		v1 = math.floor(v2 + tonumber(synergyButton2.offsetX or 0) + 0.5)
	else
		local v3 = fn100(ui, a1, a2)
		local v4 = tonumber(synergyButton2.panelLeftX or (ui.synergyWindow or {}).panelLeftX or 464) or 464
		local panelAttachX = tonumber(synergyButton2.panelAttachX)

		if panelAttachX == nil then
			panelAttachX = v4 - width * scale
		end

		v1 = math.floor((v3 and v3.x or 0) + panelAttachX + tonumber(synergyButton2.offsetX or 0) + 0.5)
	end

	local v5 = fn99(ui, rect, a1, a2)
	local v6

	if v5 then
		v6 = v5.y + v5.h + (tonumber(synergyButton2.gapY or 4) or 4)
	else
		v6 = rect.y + rect.h - height * scale
	end

	local offsetY = math.floor(v6 + tonumber(synergyButton2.offsetY or 0) + 0.5)

	return {
		x = v1,
		y = offsetY,
		w = width * scale,
		h = height * scale,
		scale = scale,
		img = synergyButton,
		iw = width,
		ih = height
	}
end

local function fn102(ui, bf)
	if ui and ui._stoneActivated and ui._stoneActivated.active then
		return true
	end

	local gTutorial = rawget(_G, "Tutorial")

	if gTutorial then
		if gTutorial.isRunning and gTutorial.isRunning() then
			return true
		end

		if gTutorial.isPending and gTutorial.isPending() then
			return true
		end

		if gTutorial.isActive and gTutorial.isActive() then
			return true
		end
	elseif ui and ui._tutorialRunning then
		return true
	end

	return false
end

local function fn103(ui, bf)
	if fn102(ui, bf) then
		return true
	end

	local v1 = bf or rawget(_G, "battlefield")

	return v1 and v1.mode == "battle" or false
end

local function fn104(ui, a1, a2, a3)
	if not ui or not a1 or not a2 or ui._sectionShortcut then
		return nil
	end

	if fn102(ui, a3) then
		return nil
	end

	if ui._shopMode or ui._stoneMode then
		return nil
	end

	if ui.pauseOverlayState and ui.pauseOverlayState.active then
		return nil
	end

	local v1 = fn72(ui)

	if not v1 or v1.open ~= true or not ((v1.progress or 0) > 0.98) then
		return nil
	end

	local v2 = fn98(ui, a2, 1)

	return v2 and M.dpsTabRects(ui, v2) or nil
end

M.SIDE_WINDOW_BOX = {
	dps = {
		498,
		10,
		640,
		228
	},
	synergy = {
		498,
		10,
		640,
		195
	}
}

function M.overSideWindow(ui, a1, a2, a3)
	if not ui or not a1 or not a2 or not a3 or ui._sectionShortcut then
		return false
	end

	if ui._shopMode or ui._stoneMode then
		return false
	end

	if ui.pauseOverlayState and ui.pauseOverlayState.active then
		return false
	end

	for i, item in ipairs({
		"dps",
		"synergy"
	}) do
		local v1 = ui["_" .. item .. "Window"]

		if v1 and (v1.open or (v1.progress or 0) > 0.01) then
			local v2 = fn1(v1.progress or 0, 0, 1)
			local v3 = 1 - (1 - v2)^3

			if item == "synergy" and (ui.synergyWindow or {}).ease == "linear" then
				v3 = v2
			end

			local v4 = item == "dps" and fn98(ui, a1, v3) or fn100(ui, a1, v3)

			if v4 then
				local SIDE_WINDOW_BOX = M.SIDE_WINDOW_BOX[item]

				if a2 >= v4.x + SIDE_WINDOW_BOX[1] and a2 < v4.x + SIDE_WINDOW_BOX[3] and a3 >= v4.y + SIDE_WINDOW_BOX[2] and a3 < v4.y + SIDE_WINDOW_BOX[4] then
					return true
				end

				if item == "dps" then
					local v5 = M.dpsTabRects(ui, v4)
					local v6 = v5[1]
					local v7 = v5[#v5]

					if a2 >= v6.x and a2 < v7.x + v7.w and a3 >= v6.y and a3 < v6.y + v6.h then
						return true
					end
				end
			end
		end
	end

	return false
end

function M.hitTestDpsTab(ui, a1, a2, a3, mx, my)
	local v1 = mx and my and fn104(ui, a1, a2, a3)

	if not v1 then
		return nil
	end

	for i, item in ipairs(v1) do
		if mx >= item.x and mx < item.x + item.w and my >= item.y and my < item.y + item.h then
			return item.tab, item
		end
	end

	return nil
end

function M.battleReadyShiftX(ui, a1, a2)
	local dpsWindow = ui and ui._dpsWindow
	local v1 = dpsWindow and fn1(tonumber(dpsWindow.progress) or 0, 0, 1) or 0

	if v1 <= 0 or not a2 then
		return 0
	end

	local v2 = fn98(ui, a1, 1)

	if not v2 then
		return 0
	end

	local v3 = v2.x + (tonumber((ui.dpsButton or {}).panelLeftX or (ui.dpsWindow or {}).panelLeftX or 464) or 464)
	local readyIcon = ui.battle and ui.battle.readyIcon or {}
	local v4 = a2 - (v3 - (tonumber(readyIcon.dpsWindowGap) or 0))

	if v4 <= 0 then
		return 0
	end

	local v5 = v1

	if ((ui.dpsWindow or {}).ease or "outCubic") ~= "linear" then
		v5 = 1 - (1 - v1) * (1 - v1) * (1 - v1)
	end

	return -math.floor(v4 * v5 + 0.5)
end

function M.handleDpsTabClick(ui, rect, a1, a2, a3, a4)
	local v1 = M.hitTestDpsTab(ui, rect, a1, a2, a3, a4)

	if not v1 then
		return false
	end

	M.setDpsTab(ui, a2, v1.id)

	return true
end

function M.hitTestDpsButton(ui, rect, a1, a2, a3, a4)
	if not ui or not rect or not a1 or not a2 or not a3 then
		return false
	end

	if a4 and a4.gameOver == true then
		return false
	end

	if fn102(ui, a4) then
		return false
	end

	if ui._shopMode or ui._stoneMode then
		return false
	end

	if ui.pauseOverlayState and ui.pauseOverlayState.active then
		return false
	end

	local v1 = Faction.isEnabled() and fn74(ui) or nil

	if v1 and v1.open == true then
		return false
	end

	local v2 = fn72(ui)
	local v3 = v2 and fn1(v2.progress or 0, 0, 1) or 0
	local v4 = 1 - (1 - v3) * (1 - v3) * (1 - v3)
	local v5 = fn99(ui, rect, a1, v4)

	if not v5 then
		return false
	end

	return a2 >= v5.x and a2 <= v5.x + v5.w and a3 >= v5.y and a3 <= v5.y + v5.h
end

function M.toggleDpsWindow(ui, a1)
	if fn102(ui, a1) then
		return false
	end

	local v1 = fn72(ui)

	if not v1 then
		return false
	end

	if a1 and a1.gameOver == true then
		v1.open = true
		v1.pressUntil = 0
		v1.pressKind = nil

		return true
	end

	local dpsButton = ui and ui.dpsButton or {}
	local now = love.timer and love.timer.getTime and love.timer.getTime() or 0

	v1.pressKind = v1.open and "close" or "open"
	v1.pressUntil = now + math.max(0, tonumber(dpsButton.pressDur or 0.12) or 0.12)

	if not v1.open then
		local v2 = fn74(ui)

		if v2 then
			v2.open = false
		end
	end

	v1.open = not v1.open

	return true
end

function M.closeDpsWindow(ui, a1)
	local v1 = fn72(ui)

	if not v1 then
		return false
	end

	v1.open = false

	if a1 then
		v1.progress = 0
		v1.scroll = 0
		v1.scrollTarget = 0
		v1.pressUntil = 0
		v1.pressKind = nil
	end

	return true
end

function M.hitTestSynergyButton(ui, rect, a1, a2, a3, bf)
	if not Faction.isEnabled() then
		return false
	end

	if not ui or not rect or not a1 or not a2 or not a3 then
		return false
	end

	if bf and bf.gameOver == true then
		return false
	end

	if fn103(ui, bf) then
		return false
	end

	if ui._shopMode or ui._stoneMode then
		return false
	end

	if ui.pauseOverlayState and ui.pauseOverlayState.active then
		return false
	end

	local v1 = fn72(ui)

	if v1 and v1.open == true then
		return false
	end

	local v2 = fn74(ui)
	local v3 = v2 and fn1(v2.progress or 0, 0, 1) or 0
	local synergyWindow = ui and ui.synergyWindow or {}
	local v4 = v3

	if (synergyWindow.ease or "outCubic") ~= "linear" then
		v4 = 1 - (1 - v3) * (1 - v3) * (1 - v3)
	end

	local v5 = fn101(ui, rect, a1, v4)

	if not v5 then
		return false
	end

	return a2 >= v5.x and a2 <= v5.x + v5.w and a3 >= v5.y and a3 <= v5.y + v5.h
end

function M.addPadTargets(ui, rect, a1, a2, a3)
	if not ui or not rect or not a1 or not a3 then
		return a3
	end

	local v1 = fn72(ui)
	local v2 = v1 and fn1(v1.progress or 0, 0, 1) or 0
	local v3 = fn99(ui, rect, a1, 1 - (1 - v2) * (1 - v2) * (1 - v2))

	if v3 and M.hitTestDpsButton(ui, rect, a1, v3.x + v3.w * 0.5, v3.y + v3.h * 0.5, a2) then
		a3[#a3 + 1] = {
			action = "dps",
			group = "hud",
			id = "dps",
			x = v3.x,
			y = v3.y,
			w = v3.w,
			h = v3.h
		}
	end

	if Faction.isEnabled() then
		local v4 = fn74(ui)
		local v5 = v4 and fn1(v4.progress or 0, 0, 1) or 0
		local synergyWindow = ui and ui.synergyWindow or {}
		local v6 = v5

		if (synergyWindow.ease or "outCubic") ~= "linear" then
			v6 = 1 - (1 - v5) * (1 - v5) * (1 - v5)
		end

		local v7 = fn101(ui, rect, a1, v6)

		if v7 and M.hitTestSynergyButton(ui, rect, a1, v7.x + v7.w * 0.5, v7.y + v7.h * 0.5, a2) then
			a3[#a3 + 1] = {
				action = "synergy",
				group = "hud",
				id = "synergy",
				x = v7.x,
				y = v7.y,
				w = v7.w,
				h = v7.h
			}
		end
	end

	if M.addDpsRowPadTargets then
		M.addDpsRowPadTargets(ui, rect, a1, a2, a3)
	end

	return a3
end

function M.toggleSynergyWindow(ui, bf)
	if not Faction.isEnabled() then
		M.closeSynergyWindow(ui, true)

		return false
	end

	if fn103(ui, bf) then
		return false
	end

	local v1 = fn74(ui)

	if not v1 then
		return false
	end

	local synergyButton = ui and ui.synergyButton or {}
	local now = love.timer and love.timer.getTime and love.timer.getTime() or 0

	v1.pressKind = v1.open and "close" or "open"
	v1.pressUntil = now + math.max(0, tonumber(synergyButton.pressDur or 0.12) or 0.12)

	if not v1.open then
		local v2 = fn72(ui)

		if v2 then
			v2.open = false
		end
	end

	v1.open = not v1.open

	return true
end

function M.closeSynergyWindow(ui, a1)
	local v1 = fn74(ui)

	if not v1 then
		return false
	end

	v1.open = false

	if a1 then
		v1.progress = 0
		v1.pressUntil = 0
		v1.pressKind = nil
	end

	return true
end

function M.hitTestBattleSidePanel(ui, a1, a2, a3)
	if not ui or not a1 or not a2 or not a3 then
		return false
	end

	for i, item in ipairs({
		"dps",
		"synergy"
	}) do
		local v1 = ui["_" .. item .. "Window"]

		if v1 and (v1.open or (v1.progress or 0) > 0.01) and (item ~= "synergy" or Faction.isEnabled()) then
			local v2 = fn1(v1.progress or 0, 0, 1)
			local v3 = ui[item .. "Window"] or {}
			local v4 = ui[item .. "Button"] or {}
			local v5 = 1 - (1 - v2)^3

			if item == "synergy" and v3.ease == "linear" then
				v5 = v2
			end

			local v6 = item == "dps" and fn98(ui, a1, v5) or fn100(ui, a1, v5)
			local panelLeftX = tonumber(v4.panelLeftX or v3.panelLeftX or 464) or 464

			if v6 and a2 >= v6.x + panelLeftX and a2 <= v6.x + v6.w and a3 >= v6.y and a3 <= v6.y + v6.h then
				return true
			end
		end
	end

	return false
end

M.SIDE_TAB_HOLD = 0.5

function M.noteSideTabPress(self, rect, a1, a2)
	if not self then
		return
	end

	local v1 = a2 == "dps" and fn99 or fn101
	local v2 = v1(self, rect, a1, 1)
	local v3 = v1(self, rect, a1, 0)

	if not v2 or not v3 then
		self._sideTabHold = nil

		return
	end

	local now = love.timer and love.timer.getTime and love.timer.getTime() or 0

	self._sideTabHold = {
		x0 = math.min(v2.x, v3.x),
		x1 = math.max(v2.x + v2.w, v3.x + v3.w),
		y0 = math.min(v2.y, v3.y),
		y1 = math.max(v2.y + v2.h, v3.y + v3.h),
		untilT = now + M.SIDE_TAB_HOLD
	}
end

function M.sideTabHolds(self, a1, a2)
	local sideTabHold = self and self._sideTabHold

	if not sideTabHold or not a1 or not a2 then
		return false
	end

	if (love.timer and love.timer.getTime and love.timer.getTime() or 0) >= sideTabHold.untilT then
		self._sideTabHold = nil

		return false
	end

	return a1 >= sideTabHold.x0 and a1 <= sideTabHold.x1 and a2 >= sideTabHold.y0 and a2 <= sideTabHold.y1
end

function M.pointerOnSideInfo(ui, rect, a1, a2, a3, a4)
	if not ui or not rect or not a1 or not a3 or not a4 then
		return false
	end

	if M.sideTabHolds(ui, a3, a4) then
		return true
	end

	if M.hitTestSynergyButton(ui, rect, a1, a3, a4, a2) then
		return true
	end

	if M.hitTestDpsButton(ui, rect, a1, a3, a4, a2) then
		return true
	end

	return M.overSideWindow(ui, a1, a3, a4)
end

function M.handleClassSelectionSideWindowClick(ui, rect, a1, a2, mx, my, a3)
	if a3 == 1 then
		if M.sideTabHolds(ui, mx, my) then
			return true, false
		end

		if M.hitTestSynergyButton(ui, rect, a1, mx, my, a2) then
			local v1 = M.toggleSynergyWindow(ui, a2)

			if v1 then
				M.noteSideTabPress(ui, rect, a1, "synergy")
			end

			return true, v1
		end

		if M.hitTestDpsButton(ui, rect, a1, mx, my, a2) then
			local v2 = M.toggleDpsWindow(ui, a2)

			if v2 then
				M.noteSideTabPress(ui, rect, a1, "dps")
			end

			return true, v2
		end

		if M.handleDpsTabClick(ui, rect, a1, a2, mx, my) then
			return true, true
		end

		if M.hitTestDpsSlotList(ui, rect, a1, a2, mx, my) then
			return true
		end
	end

	return M.hitTestBattleSidePanel(ui, a1, mx, my)
end

function M.closeBattleSideWindows(ui, a1)
	if not ui then
		return false
	end

	local v1 = M.closeDpsWindow(ui, a1)
	local v2 = M.closeSynergyWindow(ui, a1)

	if ui._dpsWindow then
		ui._dpsWindow.pressUntil = 0
		ui._dpsWindow.pressKind = nil
	end

	if ui._synergyWindow then
		ui._synergyWindow.pressUntil = 0
		ui._synergyWindow.pressKind = nil
	end

	return v1 or v2
end

function M.resetDpsWindow(ui, a1)
	if ui then
		M.closeDpsWindow(ui, true)
		M.closeSynergyWindow(ui, true)

		ui._lastBattleUnitCount = nil
		ui._lastBattleDpsRows = nil
		ui._currentBattleUnitCount = nil
		ui._dpsHoverUnit = nil
		ui._dpsHoverRow = nil
		ui._dpsHoverRowIndex = nil
		ui._dpsHoverTarget = nil
		ui._dpsDamageHoverTip = nil
		ui._dpsTabHover = nil

		if ui._dpsWindow then
			ui._dpsWindow.tab = nil
		end

		ui._dpsTitleOverlayPanelRect = nil
		ui._dpsEmptyOverlayPanelRect = nil
		ui._dpsEmptyOverlayVisible = false
	end

	if a1 then
		a1._lastBattleUnitCount = nil
		a1._lastBattleDpsRows = nil
		a1._currentBattleUnitCount = nil
	end

	return true
end

function M.handleDpsWheel(ui, a1, a2, a3, a4, a5, a6)
	if not ui or not a1 or not a2 or not a4 or not a5 or not a6 or a6 == 0 then
		return false
	end

	if fn102(ui, a3) then
		return false
	end

	if ui._shopMode or ui._stoneMode then
		return false
	end

	if ui.pauseOverlayState and ui.pauseOverlayState.active then
		return false
	end

	local v1 = fn72(ui)

	if not v1 or v1.open ~= true and not ((v1.progress or 0) > 0.01) then
		return false
	end

	local v2 = fn1(v1.progress or 0, 0, 1)
	local v3 = 1 - (1 - v2) * (1 - v2) * (1 - v2)
	local v4 = fn98(ui, a2, v3)

	if not v4 then
		return false
	end

	local slotList = ui.dpsWindow and ui.dpsWindow.slotList or {}
	local v5 = v4.x + (tonumber(slotList.x or 476) or 476)
	local v6 = v4.y + (tonumber(slotList.y or 52) or 52)
	local dpsSlot = a2 and a2.ui and a2.ui.dpsSlot
	local scale = math.max(1, math.floor(tonumber(slotList.scale or 2) or 2))
	local wheelW = math.max(dpsSlot and dpsSlot:getWidth() * scale or 32, tonumber(slotList.wheelW or 150) or 150)
	local viewH = math.max(1, tonumber(slotList.viewH or 156) or 156)
	local dur = fn80(ui, a3, a2)

	if dur <= 0 then
		return false
	end

	if a4 < v5 or a4 > v5 + wheelW or a5 < v6 or a5 > v6 + viewH then
		return false
	end

	local scrollSpeed = tonumber(slotList.scrollSpeed or 18) or 18

	v1.scrollTarget = fn1((v1.scrollTarget or v1.scroll or 0) - a6 * scrollSpeed, 0, dur)

	return true
end

function M.handleSynergyWheel(ui, a1, a2, bf, a3, a4, a5)
	if not ui or not a1 or not a2 or not a3 or not a4 or not a5 or a5 == 0 then
		return false
	end

	if not Faction.isEnabled() or fn103(ui, bf) then
		return false
	end

	if ui._shopMode or ui._stoneMode then
		return false
	end

	if ui.pauseOverlayState and ui.pauseOverlayState.active then
		return false
	end

	local v1 = fn74(ui)

	if not v1 or v1.open ~= true and not ((v1.progress or 0) > 0.01) then
		return false
	end

	local synergyWindow = ui.synergyWindow or {}
	local v2 = fn1(v1.progress or 0, 0, 1)
	local v3 = v2

	if (synergyWindow.ease or "outCubic") ~= "linear" then
		v3 = 1 - (1 - v2) * (1 - v2) * (1 - v2)
	end

	local v4 = fn100(ui, a2, v3)

	if not v4 then
		return false
	end

	local factionList = synergyWindow.factionList or {}
	local v5, v6, dur = M.synergyListMetrics(factionList, #M.getVisibleSynergyFactionIds(M.getSynergyFactionCounts(bf)))

	if dur <= 0 then
		return false
	end

	local v7 = v4.x + (tonumber(factionList.wheelX or 498) or 498)
	local v8 = v4.y + v5

	if a3 < v7 or a4 < v8 or a4 > v8 + v6 then
		return false
	end

	v1.scrollTarget = fn1((v1.scrollTarget or v1.scroll or 0) - a5 * (tonumber(factionList.scrollSpeed or 18) or 18), 0, dur)

	return true
end

local function fn105(ui, a1, a2, a3, mx, my)
	if not ui or not a1 or not a2 or not mx or not my then
		return nil
	end

	if fn102(ui, a3) then
		return nil
	end

	if ui._shopMode or ui._stoneMode then
		return nil
	end

	if ui.pauseOverlayState and ui.pauseOverlayState.active then
		return nil
	end

	local v1 = fn77(a3, ui)

	if not v1 or not (#v1 > 0) then
		return nil
	end

	local v2 = fn72(ui)

	if not v2 or v2.open ~= true and not ((v2.progress or 0) > 0.01) then
		return nil
	end

	local v3 = fn1(v2.progress or 0, 0, 1)
	local v4 = 1 - (1 - v3) * (1 - v3) * (1 - v3)
	local v5 = fn98(ui, a2, v4)

	if not v5 then
		return nil
	end

	local slotList = ui.dpsWindow and ui.dpsWindow.slotList or {}
	local dpsSlot = a2 and a2.ui and a2.ui.dpsSlot
	local scale = math.max(1, math.floor(tonumber(slotList.scale or 2) or 2))
	local v6 = dpsSlot and dpsSlot:getWidth() or 17
	local v7 = dpsSlot and dpsSlot:getHeight() or 18
	local v8 = v5.x + (tonumber(slotList.x or 476) or 476)
	local v9 = v5.y + (tonumber(slotList.y or 52) or 52)
	local wheelW = math.max(dpsSlot and dpsSlot:getWidth() * scale or 32, tonumber(slotList.wheelW or 150) or 150)
	local viewH = math.max(1, tonumber(slotList.viewH or 156) or 156)

	if mx < v8 or mx > v8 + wheelW or my < v9 or my > v9 + viewH then
		return nil
	end

	local gap = tonumber(slotList.gap or 4) or 4
	local v10 = v7 * scale + gap
	local v11 = my - v9 + (v2.scroll or 0)
	local v12, v13, v14 = fn79(v1, v11, math.max(1, v10), v7 * scale)

	if not v12 then
		return nil
	end

	local v15 = v9 + v14 - (v2.scroll or 0)
	local rect = {
		x = v8,
		y = v15,
		w = v6 * scale,
		h = v7 * scale
	}
	local v16 = pointInRect(mx, my, rect)

	if v12 then
		local v17 = fn13(a2, a3, v12)

		if v17 then
			local portraitX = tonumber(slotList.portraitX or 3) or 3
			local portraitY = tonumber(slotList.portraitY or 3) or 3
			local portraitScale = math.max(1, math.floor(tonumber(slotList.portraitScale or 1) or 1))
			local rect2 = {
				x = v8 + portraitX,
				y = v15 + portraitY,
				w = v17:getWidth() * portraitScale,
				h = v17:getHeight() * portraitScale
			}

			v16 = v16 or pointInRect(mx, my, rect2)
		end
	end

	if v16 then
		return v12, v13
	end

	return nil
end

local function fn106(ui, a1, a2, a3, mx, my)
	if not ui or not a1 or not a2 or not mx or not my then
		return nil
	end

	if fn102(ui, a3) then
		return nil
	end

	if ui._shopMode or ui._stoneMode then
		return nil
	end

	if ui.pauseOverlayState and ui.pauseOverlayState.active then
		return nil
	end

	local v1 = fn77(a3, ui)

	if not v1 or not (#v1 > 0) then
		return nil
	end

	local v2 = fn72(ui)

	if not v2 or v2.open ~= true and not ((v2.progress or 0) > 0.01) then
		return nil
	end

	local v3 = fn1(v2.progress or 0, 0, 1)
	local v4 = 1 - (1 - v3) * (1 - v3) * (1 - v3)
	local v5 = fn98(ui, a2, v4)

	if not v5 then
		return nil
	end

	local slotList = ui.dpsWindow and ui.dpsWindow.slotList or {}
	local dpsSlot = a2 and a2.ui and a2.ui.dpsSlot
	local scale = math.max(1, math.floor(tonumber(slotList.scale or 2) or 2))
	local v6 = dpsSlot and dpsSlot:getHeight() or 18
	local v7 = v5.x + (tonumber(slotList.x or 476) or 476)
	local v8 = v5.y + (tonumber(slotList.y or 52) or 52)
	local viewH = math.max(1, tonumber(slotList.viewH or 156) or 156)

	if mx < v7 or my < v8 or my > v8 + viewH then
		return nil
	end

	local gap = tonumber(slotList.gap or 4) or 4
	local v9 = v6 * scale + gap
	local v10 = my - v8 + (v2.scroll or 0)
	local opts, v11, v12 = fn79(v1, v10, math.max(1, v9), v6 * scale)

	if not opts then
		return nil
	end

	if opts.tab == "kills" then
		return {
			columns = true,
			text = Language.getText("dps_kills_run", _G.currentGameLang or "ko"),
			total = tostring(opts.runKills or 0),
			sections = {},
			mx = mx,
			my = my
		}
	end

	if opts.tab == "heal" then
		local v13 = M.dpsHealBreakdown(opts, _G.currentGameLang or "ko")

		v13.mx, v13.my = mx, my

		return v13
	end

	if opts.tab == "taken" then
		local v14 = M.dpsTakenBreakdown(opts, _G.currentGameLang or "ko")

		v14.mx, v14.my = mx, my

		return v14
	end

	local v15 = 0

	for i, item in ipairs(v1) do
		v15 = math.max(v15, tonumber(item and item.damage or 0) or 0)
	end

	if v15 <= 0 then
		return nil
	end

	local damage = math.max(0, math.floor((tonumber(opts.damage or 0) or 0) + 0.5))
	local skillDamage = math.min(damage, math.max(0, math.floor((tonumber(opts.skillDamage or 0) or 0) + 0.5)))
	local damageBarX = tonumber(slotList.damageBarX or 40) or 40
	local damageBarW = math.max(1, tonumber(slotList.damageBarW or 92) or 92)
	local damageBarH = math.max(2, tonumber(slotList.damageBarH or 5) or 5)
	local damageBarOffsetY = tonumber(slotList.damageBarOffsetY or 15) or 15
	local damageBarShadowBottomPx = math.max(0, math.floor(tonumber(slotList.damageBarShadowBottomPx or 1) or 1))
	local v16 = v8 + v12 - (v2.scroll or 0) + damageBarOffsetY
	local v17 = math.floor(damageBarW * fn1(damage / v15, 0, 1) + 0.5)
	local weight = math.min(v17, math.floor(damageBarW * fn1(skillDamage / v15, 0, 1) + 0.5))
	local weight2 = M.dpsItemShareWidth({
		itemDamage = opts.itemDamage
	}, v15, damageBarW, v17, weight)
	local weight3 = math.max(0, v17 - weight - weight2)
	local rect = {
		x = v7 + damageBarX,
		y = v16,
		w = weight3,
		h = damageBarH + damageBarShadowBottomPx
	}
	local rect2 = {
		x = v7 + damageBarX + math.max(0, v17 - weight),
		y = v16,
		w = weight,
		h = damageBarH + damageBarShadowBottomPx
	}
	local rect3 = {
		x = v7 + damageBarX + math.max(0, v17 - weight - weight2),
		y = v16,
		w = weight2,
		h = damageBarH + damageBarShadowBottomPx
	}
	local currentGameLang = _G.currentGameLang or "ko"
	local tab = opts.tab or "damage"
	local text = Language.getText(tab == "taken" and "dps_taken_shield" or "dps_skill_damage", currentGameLang)
	local text2 = Language.getText(tab == "taken" and "dps_taken_hp" or tab == "heal" and "dps_heal_amount" or "dps_basic_damage", currentGameLang)

	if weight > 0 and pointInRect(mx, my, rect2) then
		return {
			text = text,
			mx = mx,
			my = my
		}
	end

	if weight2 > 0 and pointInRect(mx, my, rect3) then
		local Item = require("src.game.item")
		local list4 = {}

		for k, v in pairs(opts.itemDamageBy or {}) do
			local byId = Item.getById(k)
			local v18 = byId and Language.getText("item.name." .. tostring(byId.id), currentGameLang) or tostring(k)

			list4[#list4 + 1] = {
				name = v18,
				amount = math.floor((tonumber(v) or 0) + 0.5)
			}
		end

		table.sort(list4, function(a, b)
			if a.amount ~= b.amount then
				return a.amount > b.amount
			end

			return a.name < b.name
		end)

		local lines = {}

		for j, item2 in ipairs(list4) do
			lines[#lines + 1] = item2.name .. " " .. tostring(item2.amount)
		end

		return {
			text = Language.getText(tab == "heal" and "dps_item_heal" or "dps_item_damage", currentGameLang),
			lines = lines,
			mx = mx,
			my = my
		}
	end

	if weight3 > 0 and pointInRect(mx, my, rect) then
		return {
			text = text2,
			mx = mx,
			my = my
		}
	end

	return nil
end

function M.addDpsRowPadTargets(ui, rect, a1, a2, a3)
	if not ui or not rect or not a1 or not a3 then
		return a3
	end

	if fn102(ui, a2) or ui._shopMode or ui._stoneMode then
		return a3
	end

	local v1 = fn72(ui)

	if not v1 or v1.open ~= true or not ((v1.progress or 0) > 0.98) then
		return a3
	end

	local v2 = fn98(ui, a1, 1)

	if not v2 then
		return a3
	end

	for i, dpsTabRect in ipairs(M.dpsTabRects(ui, v2)) do
		a3[#a3 + 1] = {
			group = "hud",
			order = 40,
			id = "dpstab" .. i,
			x = dpsTabRect.x,
			y = dpsTabRect.y,
			w = dpsTabRect.w,
			h = dpsTabRect.h
		}
	end

	local v3 = fn77(a2, ui)

	if not v3 or not (#v3 > 0) then
		return a3
	end

	local slotList = ui.dpsWindow and ui.dpsWindow.slotList or {}
	local dpsSlot = a1.ui and a1.ui.dpsSlot
	local scale = math.max(1, math.floor(tonumber(slotList.scale or 2) or 2))
	local v4 = dpsSlot and dpsSlot:getWidth() or 17
	local v5 = dpsSlot and dpsSlot:getHeight() or 18
	local v6 = v2.x + (tonumber(slotList.x or 476) or 476)
	local v7 = v2.y + (tonumber(slotList.y or 52) or 52)
	local viewH = math.max(1, tonumber(slotList.viewH or 156) or 156)
	local v8 = math.max(1, v5 * scale + (tonumber(slotList.gap or 4) or 4))

	for j, item in ipairs(v3) do
		local v9 = v7 + (fn78(item, j) - 1) * v8 - (v1.scroll or 0)
		local v10 = v9 + v5 * scale * 0.5

		if v7 <= v10 and v10 <= v7 + viewH then
			a3[#a3 + 1] = {
				group = "hud",
				id = "dpsrow" .. j,
				x = v6,
				y = v9,
				w = v4 * scale,
				h = v5 * scale,
				order = 40 + j
			}
		end
	end

	return a3
end

function M.updateDpsHoverUnit(ui, a1, a2, a3, mx, my)
	if not ui then
		return nil
	end

	local v1, v2 = fn105(ui, a1, a2, a3, mx, my)

	ui._dpsHoverUnit = v1 and v1.unit or nil
	ui._dpsHoverRow = v1 or nil
	ui._dpsHoverRowIndex = v2

	local v3 = M.hitTestDpsTab(ui, a1, a2, a3, mx, my)

	ui._dpsTabHover = v3 and v3.id or nil
	ui._dpsDamageHoverTip = v3 and {
		text = Language.getText(v3.nameKey, _G.currentGameLang or "ko"),
		mx = mx,
		my = my
	} or fn106(ui, a1, a2, a3, mx, my)

	if not v1 then
		ui._dpsHoverTarget = nil
	else
		local battleUnit = v1.battleUnit
		local unit = v1.unit
		local v4 = a3 and a3.gameOver == true
		local v5 = not v4 and battleUnit and battleUnit.alive ~= false and a3 and a3.mode == "battle"
		local v6 = v4 and unit or v5 and battleUnit or unit or battleUnit

		ui._dpsHoverTarget = v6 and {
			kind = v6 == battleUnit and "ally" or v1.kind or "roster",
			ref = v6,
			sym = v1.sym or v6.sym,
			x = v6.x or mx,
			y = v6.y or my
		} or nil
	end

	return ui._dpsHoverUnit
end

function M.hitTestDpsSlotList(ui, rect, a1, a2, mx, my)
	return fn105(ui, rect, a1, a2, mx, my) ~= nil
end

function M.handleDpsSandboxTuningMousePressed(ui, a1, a2, a3, mx, my, a4)
	if a4 ~= 1 then
		return false
	end

	if not fn89(ui, a3) then
		return false
	end

	local v1 = fn72(ui)
	local v2 = 1 - (1 - fn1(v1.progress or 0, 0, 1)) * (1 - fn1(v1.progress or 0, 0, 1)) * (1 - fn1(v1.progress or 0, 0, 1))
	local v3 = fn98(ui, a2, v2)
	local v4 = fn91(ui, v3)
	local v5 = fn90(ui)

	if not v3 or not v4 or not v5 then
		return false
	end

	if pointInRect2(mx, my, v4.adjust) then
		v5.active = not v5.active
		v5.drag = nil

		return true
	end

	if not v5.active then
		return false
	end

	if pointInRect2(mx, my, v4.save) then
		if fn93(ui) then
			v5.savedUntil = (love.timer and love.timer.getTime and love.timer.getTime() or 0) + 1.25
		end

		return true
	end

	local box = v4.box

	if pointInRect2(mx, my, box) then
		local v6 = "move"

		if mx >= box.x + box.w - 8 and my >= box.y + box.h - 8 then
			v6 = "resizeBoth"
		elseif mx >= box.x + box.w - 8 then
			v6 = "resizeW"
		elseif my >= box.y + box.h - 8 then
			v6 = "resizeH"
		end

		v5.drag = {
			mode = v6,
			startX = mx,
			startY = my,
			boxX = box.x,
			boxY = box.y,
			boxW = box.w,
			boxH = box.h
		}

		return true
	end

	return false
end

function M.handleDpsSandboxTuningMouseMoved(ui, a1, a2, a3, a4, a5)
	if not fn89(ui, a3) then
		return false
	end

	local v1 = fn90(ui)

	if not v1 or not v1.active or not v1.drag then
		return false
	end

	local v2 = fn72(ui)
	local v3 = fn1(v2.progress or 0, 0, 1)
	local v4 = 1 - (1 - v3) * (1 - v3) * (1 - v3)
	local v5 = fn98(ui, a2, v4)

	if not v5 then
		return false
	end

	local drag = v1.drag
	local v6 = a4 - (drag.startX or a4)
	local v7 = a5 - (drag.startY or a5)
	local rect = {
		x = drag.boxX,
		y = drag.boxY,
		w = drag.boxW,
		h = drag.boxH
	}

	if drag.mode == "move" then
		rect.x = drag.boxX + v6
		rect.y = drag.boxY + v7
	elseif drag.mode == "resizeW" then
		rect.w = drag.boxW + v6
	elseif drag.mode == "resizeH" then
		rect.h = drag.boxH + v7
	elseif drag.mode == "resizeBoth" then
		rect.w = drag.boxW + v6
		rect.h = drag.boxH + v7
	end

	rect.x = fn1(rect.x, v5.x, v5.x + v5.w - 24)
	rect.y = fn1(rect.y, v5.y, v5.y + v5.h - 24)
	rect.w = fn1(rect.w, 24, v5.x + v5.w - rect.x)
	rect.h = fn1(rect.h, 24, v5.y + v5.h - rect.y)

	fn94(ui, v5, rect)

	return true
end

function M.handleDpsSandboxTuningMouseReleased(ui)
	local v1 = fn90(ui)

	if v1 and v1.drag then
		v1.drag = nil

		return true
	end

	return false
end

local function fn107(ui, rect, a1, bf, a2)
	if not Faction.isEnabled() then
		return
	end

	local v1 = fn101(ui, rect, a1, a2)

	if not v1 then
		return
	end

	local v2 = fn75(ui, a1) or v1.img
	local v3 = v1.x
	local v4 = v1.y
	local scale = v1.scale
	local iw = v1.iw
	local ih = v1.ih
	local synergyButton = ui and ui.synergyButton or {}
	local v5 = false

	if synergyButton.hover ~= false and not fn103(ui, bf) and (not bf or bf.gameOver ~= true) and (not ui or not ui.pauseOverlayState or not ui.pauseOverlayState.active) then
		local mouseX = ui and ui.tooltip and ui.tooltip.mouseX
		local mouseY = ui and ui.tooltip and ui.tooltip.mouseY

		if mouseX and mouseY then
			v5 = v3 <= mouseX and mouseX <= v3 + iw * scale and v4 <= mouseY and mouseY <= v4 + ih * scale
		end
	end

	if v5 then
		local v6 = fn14()

		if v6 then
			love.graphics.setShader(v6)
			v6:send("texelStep", {
				1 / math.max(1, iw),
				1 / math.max(1, ih)
			})
			v6:send("outlineColor", synergyButton.outlineColor or {
				0.9294117647058824,
				0.9019607843137255,
				0.9529411764705882,
				1
			})
			v6:send("threshold", synergyButton.outlineThreshold or 0.5)
			v6:send("radiusPx", synergyButton.outlineRadiusPx or 2)
			love.graphics.setColor(1, 1, 1, 1)
			love.graphics.draw(v2, v3, v4, 0, scale, scale)
			love.graphics.setShader()
		end
	end

	local v7 = fn100(ui, a1, a2)

	if v7 and ui and ui.virtual and rect then
		local synergyWindow = ui and ui.synergyWindow or {}
		local title = synergyWindow.title
		local emptyText = synergyWindow.emptyText
		local factionList = synergyWindow.factionList
		local v8 = not title or title.highRes ~= false
		local v9 = emptyText ~= false
		local highRes = v9 and (not emptyText or emptyText.highRes ~= false)
		local v10 = factionList ~= false
		local highRes2 = v10 and (not factionList or factionList.highRes ~= false)
		local synergyFactionCounts = M.getSynergyFactionCounts(bf)
		local v11 = #M.getVisibleSynergyFactionIds(synergyFactionCounts) == 0

		ui._synergyTitleOverlayPanelRect = v8 and v7 or nil
		ui._synergyEmptyOverlayPanelRect = highRes and v7 or nil
		ui._synergyEmptyOverlayVisible = highRes and v11
		ui._synergyFactionOverlayPanelRect = highRes2 and v7 or nil
		ui._synergyFactionOverlayCounts = highRes2 and synergyFactionCounts or nil

		love.graphics.setColor(1, 1, 1, synergyWindow.alpha or 1)
		love.graphics.draw(v7.img, v7.x, v7.y, 0, v7.sx, v7.sy)
		love.graphics.setColor(1, 1, 1, 1)

		if not v8 then
			fn88(ui, v7)
		end

		if v11 and v9 and not highRes then
			fn82(ui, v7)
		end

		if v10 and not highRes2 then
			fn84(ui, v7, synergyFactionCounts)
		end
	end

	local dpsShadow = a1 and a1.ui and a1.ui.dpsShadow

	if dpsShadow then
		local width = dpsShadow:getWidth()
		local height = dpsShadow:getHeight()
		local shadowOffsetX = math.floor(v3 + (iw * scale - width * scale) * 0.5 + tonumber(synergyButton.shadowOffsetX or 0) + 0.5)
		local shadowOffsetY = math.floor(v4 + (ih * scale - height * scale) * 0.5 + tonumber(synergyButton.shadowOffsetY or 0) + 0.5)

		love.graphics.setColor(1, 1, 1, 1)
		love.graphics.draw(dpsShadow, shadowOffsetX, shadowOffsetY, 0, scale, scale)
	end

	love.graphics.setColor(1, 1, 1, 1)
	love.graphics.draw(v2, v3, v4, 0, scale, scale)
	love.graphics.setColor(1, 1, 1, 1)

	if Controller and Controller.badge and not fn103(ui, bf) and (not bf or bf.gameOver ~= true) then
		Controller.badge("synergy", v2, v3, v4, scale, scale, {
			corner = "br"
		})
	end
end

function M.drawDpsButton(ui, rect, a1, a2, a3, bf)
	local v1 = Faction.isEnabled()

	if ui then
		ui._dpsHoverTipLate = nil
		ui._dpsTitleOverlayPanelRect = nil
		ui._dpsEmptyOverlayPanelRect = nil
		ui._dpsEmptyOverlayVisible = false
		ui._synergyTitleOverlayPanelRect = nil
		ui._synergyEmptyOverlayPanelRect = nil
		ui._synergyEmptyOverlayVisible = false
		ui._synergyFactionOverlayPanelRect = nil
		ui._synergyFactionOverlayCounts = nil
		ui._synergyHoveredFaction = nil
		ui._synergyFactionHoverDisabled = not v1 or fn103(ui, bf)
	end

	if not v1 then
		M.closeSynergyWindow(ui, true)
	end

	if a2 or a3 then
		return
	end

	local v2 = fn72(ui)

	if v2 and bf and bf.gameOver == true then
		v2.open = true

		local v3 = fn74(ui)

		if v3 then
			v3.open = false
		end
	end

	local v4 = fn96(ui)
	local v5 = v1 and fn97(ui) or 0
	local v6 = v1 and fn74(ui) or nil
	local v7 = bf and bf.gameOver == true
	local v8 = v2 and v2.open == true

	if not v8 and (not v6 or v6.open ~= true) then
		v8 = v5 < v4
	end

	local v9 = fn99(ui, rect, a1, v4)

	if not v9 then
		return
	end

	local v10 = fn73(ui, a1) or v9.img
	local v11 = v9.x
	local v12 = v9.y
	local scale = v9.scale
	local iw = v9.iw
	local ih = v9.ih
	local dpsButton = ui and ui.dpsButton or {}

	if v1 and v8 and not v7 then
		fn107(ui, rect, a1, bf, v5)
	end

	local v13 = false

	if dpsButton.hover ~= false and not fn102(ui, bf) and (not bf or bf.gameOver ~= true) and (not ui or not ui.pauseOverlayState or not ui.pauseOverlayState.active) then
		local mouseX = ui and ui.tooltip and ui.tooltip.mouseX
		local mouseY = ui and ui.tooltip and ui.tooltip.mouseY

		if mouseX and mouseY then
			v13 = v11 <= mouseX and mouseX <= v11 + iw * scale and v12 <= mouseY and mouseY <= v12 + ih * scale
		end
	end

	if v13 then
		local v14 = fn14()

		if v14 then
			love.graphics.setShader(v14)
			v14:send("texelStep", {
				1 / math.max(1, iw),
				1 / math.max(1, ih)
			})
			v14:send("outlineColor", dpsButton.outlineColor or {
				0.9294117647058824,
				0.9019607843137255,
				0.9529411764705882,
				1
			})
			v14:send("threshold", dpsButton.outlineThreshold or 0.5)
			v14:send("radiusPx", dpsButton.outlineRadiusPx or 2)
			love.graphics.setColor(1, 1, 1, 1)
			love.graphics.draw(v10, v11, v12, 0, scale, scale)
			love.graphics.setShader()
		end
	end

	local v15 = fn98(ui, a1, v4)

	if v15 and ui and ui.virtual and rect then
		local dpsWindow = ui and ui.dpsWindow or {}
		local title = dpsWindow and dpsWindow.title
		local v16 = not title or title.highRes ~= false

		if v16 then
			ui._dpsTitleOverlayPanelRect = v15
		else
			ui._dpsTitleOverlayPanelRect = nil
		end

		love.graphics.setColor(1, 1, 1, dpsWindow.alpha or 1)
		love.graphics.draw(v15.img, v15.x, v15.y, 0, v15.sx, v15.sy)
		love.graphics.setColor(1, 1, 1, 1)

		if not v16 then
			fn87(ui, v15, bf)
		end

		fn86(ui, v15, a1, bf)
		M.drawDpsTabs(ui, v15, bf)
		fn95(ui, v15, bf)
	end

	local dpsShadow = a1 and a1.ui and a1.ui.dpsShadow

	if dpsShadow then
		local width = dpsShadow:getWidth()
		local height = dpsShadow:getHeight()
		local shadowOffsetX = math.floor(v11 + (iw * scale - width * scale) * 0.5 + tonumber(dpsButton.shadowOffsetX or 0) + 0.5)
		local shadowOffsetY = math.floor(v12 + (ih * scale - height * scale) * 0.5 + tonumber(dpsButton.shadowOffsetY or 0) + 0.5)

		love.graphics.setColor(1, 1, 1, 1)
		love.graphics.draw(dpsShadow, shadowOffsetX, shadowOffsetY, 0, scale, scale)
	end

	love.graphics.setColor(1, 1, 1, 1)
	love.graphics.draw(v10, v11, v12, 0, scale, scale)
	love.graphics.setColor(1, 1, 1, 1)

	if Controller and Controller.badge and not fn102(ui, bf) and (not bf or bf.gameOver ~= true) then
		Controller.badge("dps", v10, v11, v12, scale, scale, {
			corner = "tr"
		})
	end

	if v1 and not v8 and not v7 then
		fn107(ui, rect, a1, bf, v5)
	end

	if v15 and ui and ui.virtual and rect then
		ui._dpsHoverTipLate = ui._dpsDamageHoverTip
	end
end

local function fn108(a1, a2, a3)
	local v1
	local v2
	local v3
	local v4 = math.floor(a1 * 6)
	local v5 = a1 * 6 - v4
	local v6 = a3 * (1 - a2)
	local v7 = a3 * (1 - v5 * a2)
	local v8 = a3 * (1 - (1 - v5) * a2)
	local v9 = v4 % 6

	if v9 == 0 then
		v1, v2, v3 = a3, v8, v6
	elseif v9 == 1 then
		v1, v2, v3 = v7, a3, v6
	elseif v9 == 2 then
		v1, v2, v3 = v6, a3, v8
	elseif v9 == 3 then
		v1, v2, v3 = v6, v7, a3
	elseif v9 == 4 then
		v1, v2, v3 = v8, v6, a3
	elseif v9 == 5 then
		v1, v2, v3 = a3, v6, v7
	end

	return v1, v2, v3
end

local list3 = {}

function M.triggerSlotWinEffects(a1, rect, a2, a3, a4)
	local v1 = ({
		{
			{
				1,
				1
			},
			{
				1,
				2
			},
			{
				1,
				3
			}
		},
		{
			{
				2,
				1
			},
			{
				2,
				2
			},
			{
				2,
				3
			}
		},
		{
			{
				3,
				1
			},
			{
				3,
				2
			},
			{
				3,
				3
			}
		},
		{
			{
				1,
				1
			},
			{
				2,
				2
			},
			{
				3,
				3
			}
		},
		{
			{
				1,
				3
			},
			{
				2,
				2
			},
			{
				3,
				1
			}
		},
		{
			{
				1,
				1
			},
			{
				2,
				1
			},
			{
				3,
				1
			}
		},
		{
			{
				1,
				2
			},
			{
				2,
				2
			},
			{
				3,
				2
			}
		},
		{
			{
				1,
				3
			},
			{
				2,
				3
			},
			{
				3,
				3
			}
		}
	})[a2]

	if not v1 or not rect then
		return
	end

	local v2 = rect.x
	local v3 = rect.y
	local v4 = rect.w
	local v5 = rect.h
	local v6 = 3
	local v7 = 3
	local v8 = v4 / v6
	local v9 = v5 / v7
	local v10 = v3 + v5 + 40
	local v11 = 6
	local v12 = 1
	local v13 = 0
	local v14 = 0
	local v15 = {
		1,
		1,
		1
	}
	local v16
	local v17 = {
		1,
		0.9,
		0.3
	}
	local v18 = false

	if a3 == "advanced" then
		v11 = 12
		v12 = 3
		v14 = 0.08
		v15 = {
			0.5,
			1,
			0.5
		}
		v17 = {
			0.5,
			1,
			0.5
		}
	elseif a3 == "rare" then
		v11 = 20
		v12 = 5
		v14 = 0.18
		v15 = {
			0.3,
			0.6,
			1
		}
		v17 = {
			0.3,
			0.7,
			1
		}
	elseif a3 == "special" then
		v11 = 20
		v12 = 5
		v14 = 0.18
		v15 = {
			0.9411764705882353,
			0.30980392156862746,
			0.8470588235294118
		}
		v17 = {
			0.9411764705882353,
			0.30980392156862746,
			0.8470588235294118
		}
	elseif a3 == "legendary" then
		v11 = 35
		v12 = 8
		v13 = 0
		v14 = 0.35
		v15 = {
			1,
			0.75,
			0.15
		}
		v17 = {
			1,
			0.75,
			0.1
		}
	elseif a3 == "prism" then
		v11 = 75
		v12 = 15
		v13 = 0
		v14 = 0.6
		v15 = {
			1,
			0.95,
			1
		}
		v18 = true
	end

	if a4 and a4.noFlash then
		v14 = 0
	end

	if a4 and a4.confettiMul then
		v11 = math.max(1, math.floor(v11 * a4.confettiMul + 0.5))
	end

	if a4 and a4.sparkleMul then
		v12 = math.floor(v12 * a4.sparkleMul + 0.5)
	end

	local list4 = {}

	for i, item in ipairs(v1) do
		local v19 = item[1]
		local v20 = v2 + (item[2] - 1) * v8
		local v21 = math.floor(v20 + v8 / 2 + 0.5)
		local v22 = math.floor(v3 + (v19 - 0.5) * v9 + 0.5)

		table.insert(list4, {
			x = v21,
			y = v22
		})
	end

	for j, item2 in ipairs(list4) do
		for k = 1, v12 do
			local roll = math.random() * math.pi * 2
			local roll2 = math.random(5, 25)

			table.insert(list3, {
				t = 0,
				type = "sparkle",
				x = item2.x + math.cos(roll) * roll2,
				y = item2.y + math.sin(roll) * roll2,
				size = math.random(10, 20),
				angle = math.random() * math.pi * 2,
				vangle = (math.random() > 0.5 and 1 or -1) * (2 + math.random() * 4),
				r = v17[1],
				g = v17[2],
				b = v17[3],
				dur = 0.4 + math.random() * 0.3
			})
		end

		for i2 = 1, v11 do
			local roll3 = math.random() * math.pi * 2
			local v23 = 60
			local v24 = 150

			if a3 == "advanced" then
				v23, v24 = 80, 200
			elseif a3 == "rare" or a3 == "special" then
				v23, v24 = 100, 260
			elseif a3 == "legendary" then
				v23, v24 = 120, 340
			elseif a3 == "prism" then
				v23, v24 = 150, 480
			end

			local roll4 = math.random(v23, v24)
			local v25 = v17[1]
			local v26 = v17[2]
			local v27 = v17[3]

			if a3 == "prism" then
				v25, v26, v27 = fn108(math.random(), 0.9, 1)
			elseif math.random() < 0.38 then
				v25, v26, v27 = fn108(math.random(), 0.78, 1)
			elseif a3 == "normal" then
				local roll5 = 0.55 + math.random() * 0.15

				v25, v26, v27 = roll5, roll5, roll5
			else
				local roll6 = (math.random() * 2 - 1) * 0.15

				v25 = fn1(v25 + roll6, 0, 1)
				v26 = fn1(v26 + roll6, 0, 1)
				v27 = fn1(v27 + roll6, 0, 1)
			end

			table.insert(list3, {
				type = "confetti",
				t = 0,
				x = item2.x,
				y = item2.y,
				vx = math.cos(roll3) * roll4,
				vy = math.sin(roll3) * roll4 - 150,
				size = math.random(6, 12),
				angle = math.random() * math.pi * 2,
				vangle = (math.random() * 2 - 1) * (10 + math.random() * 15),
				r = v25,
				g = v26,
				b = v27,
				dur = 1 + math.random() * 0.8
			})
		end
	end

	if v13 > 0 then
		local v28 = v2 + v4 / 2
		local v29 = v3 + v5 - 15

		for i3 = 1, v13 do
			table.insert(list3, {
				t = 0,
				type = "coin",
				x = v28 + (math.random() * 60 - 30),
				y = v29,
				vx = math.random() * 320 - 160,
				vy = -(350 + math.random() * 350),
				angle = math.random() * math.pi * 2,
				vangle = (math.random() * 2 - 1) * (8 + math.random() * 12),
				groundY = v10,
				dur = 1.8 + math.random() * 0.6,
				volume = a3 == "prism" and 0.5 or 0.35
			})
		end
	end

	if v14 > 0 then
		table.insert(list3, {
			type = "screenFlash",
			dur = 0.35,
			t = 0,
			r = v15[1],
			g = v15[2],
			b = v15[3],
			maxAlpha = v14
		})
	end

	if v16 then
		local v30 = v2 + v4 / 2
		local v31 = v3 + v5 / 2

		if #list4 == 3 then
			v30 = list4[2].x
			v31 = list4[2].y
		end

		table.insert(list3, {
			t = 0,
			vy = -90,
			type = "floatText",
			dur = 1.1,
			text = v16,
			x = v30,
			y = v31 - 20,
			r = v17[1],
			g = v17[2],
			b = v17[3],
			rainbow = v18
		})
	end

	local audio = Assets and Assets.audio

	if audio then
		local v32

		if a3 == "normal" or a3 == "advanced" then
			v32 = audio.custom_win
		end

		if v32 then
			if a3 == "advanced" and v32.setPitch then
				v32:setPitch(1.15)
			elseif v32.setPitch then
				v32:setPitch(1)
			end

			if v32:isPlaying() then
				v32:stop()
			end

			v32:play()
		end
	end
end

function M.updateSlotWinEffects(a1)
	a1 = a1 or 0

	for i = #list3, 1, -1 do
		local v1 = list3[i]

		v1.t = v1.t + a1

		if not (v1.t >= v1.dur) then
			if v1.type == "confetti" then
				v1.x = v1.x + v1.vx * a1
				v1.y = v1.y + v1.vy * a1
				v1.vy = v1.vy + 750 * a1
				v1.vx = v1.vx * math.pow(0.96, a1 * 60)
				v1.angle = v1.angle + v1.vangle * a1
			elseif v1.type == "coin" then
				v1.x = v1.x + v1.vx * a1
				v1.y = v1.y + v1.vy * a1
				v1.vy = v1.vy + 1100 * a1
				v1.angle = v1.angle + v1.vangle * a1

				if v1.y >= v1.groundY and v1.vy > 0 then
					v1.y = v1.groundY
					v1.vy = -v1.vy * 0.45
					v1.vx = v1.vx * 0.65
					v1.vangle = v1.vangle * 0.5

					if math.abs(v1.vy) > 35 then
						local coinClink = Assets and Assets.audio and Assets.audio.coinClink

						if coinClink then
							coinClink:setPitch(0.85 + math.random() * 0.3)
							coinClink:setVolume(v1.volume or 0.3)

							if coinClink:isPlaying() then
								coinClink:stop()
							end

							coinClink:play()
						end
					end
				end
			elseif v1.type == "sparkle" then
				v1.angle = v1.angle + v1.vangle * a1
			elseif v1.type == "floatText" then
				v1.y = v1.y + v1.vy * a1
				v1.vy = v1.vy * math.pow(0.9, a1 * 60)
			end
		else
			table.remove(list3, i)
		end
	end
end

function M.drawSlotWinEffects(ui, a1)
	if not a1 then
		return
	end

	if #list3 == 0 then
		return
	end

	love.graphics.push("all")

	local screenW, screenH = love.graphics.getDimensions()

	for i, item in ipairs(list3) do
		if item.type == "screenFlash" then
			local maxAlpha = math.max(0, 1 - item.t / item.dur) * item.maxAlpha

			love.graphics.setColor(item.r, item.g, item.b, maxAlpha)
			love.graphics.rectangle("fill", 0, 0, screenW, screenH)
		end
	end

	for j, item2 in ipairs(list3) do
		if item2.type == "sparkle" then
			local v1 = item2.t / item2.dur
			local sinA = math.sin(v1 * math.pi)
			local v2 = item2.size * sinA

			love.graphics.setColor(item2.r, item2.g, item2.b, 0.9 * (1 - v1))
			love.graphics.push()
			love.graphics.translate(item2.x, item2.y)
			love.graphics.rotate(item2.angle)
			love.graphics.setLineWidth(2.5)
			love.graphics.line(-v2, 0, v2, 0)
			love.graphics.line(0, -v2, 0, v2)
			love.graphics.rectangle("fill", -v2 * 0.25, -v2 * 0.25, v2 * 0.5, v2 * 0.5)
			love.graphics.pop()
		end
	end

	for k, item3 in ipairs(list3) do
		if item3.type == "confetti" then
			local dur = math.max(0, 1 - item3.t / item3.dur)

			love.graphics.setColor(item3.r, item3.g, item3.b, dur)
			love.graphics.push()
			love.graphics.translate(item3.x, item3.y)
			love.graphics.rotate(item3.angle)
			love.graphics.rectangle("fill", -item3.size / 2, -item3.size / 4, item3.size, item3.size / 2)
			love.graphics.pop()
		end
	end

	for i2, item4 in ipairs(list3) do
		if item4.type == "coin" then
			local dur2 = math.max(0, 1 - item4.t / item4.dur)

			love.graphics.push()
			love.graphics.translate(item4.x, item4.y)
			love.graphics.rotate(item4.angle)
			love.graphics.setColor(1, 0.85, 0.15, dur2)
			love.graphics.circle("fill", 0, 0, 7)
			love.graphics.setColor(0.85, 0.65, 0, dur2)
			love.graphics.setLineWidth(1.5)
			love.graphics.circle("line", 0, 0, 7)
			love.graphics.setColor(0.2, 0.2, 0.2, dur2 * 0.8)
			love.graphics.rectangle("fill", -2, -2, 4, 4)
			love.graphics.pop()
		end
	end

	local v3 = fn10(ui) or love.graphics.getFont()

	love.graphics.setFont(v3)

	for i3, item5 in ipairs(list3) do
		if item5.type == "floatText" then
			local v4 = item5.t / item5.dur
			local v5 = 1
			local v6 = 1

			if v4 < 0.15 then
				v5 = v4 / 0.15 * 1.5
			elseif v4 < 0.8 then
				v5 = 1.5 - (v4 - 0.15) * 0.77 * 0.5
			else
				v5 = 1.11
				v6 = math.max(0, 1 - (v4 - 0.8) / 0.2)
			end

			local width = v3:getWidth(item5.text)
			local height = v3:getHeight()

			love.graphics.push()
			love.graphics.translate(item5.x, item5.y)
			love.graphics.scale(v5, v5)
			love.graphics.setColor(0, 0, 0, v6 * 0.8)
			love.graphics.print(item5.text, -width / 2 + 1.5, -height / 2 + 1.5)

			if item5.rainbow then
				local v7, v8, v9 = fn108((love.timer.getTime() * 1.5 + item5.x * 0.005) % 1, 0.9, 1)

				love.graphics.setColor(v7, v8, v9, v6)
			else
				love.graphics.setColor(item5.r, item5.g, item5.b, v6)
			end

			love.graphics.print(item5.text, -width / 2, -height / 2)
			love.graphics.pop()
		end
	end

	love.graphics.pop()
end

function M.drawDpsTitleOverlay(ui)
	if not ui then
		return
	end

	if ui._dpsTitleOverlayPanelRect or ui._dpsEmptyOverlayPanelRect then
		local title = ui.dpsWindow and ui.dpsWindow.title

		if ui._dpsTitleOverlayPanelRect and title ~= false and (not title or title.highRes ~= false) then
			fn87(ui, ui._dpsTitleOverlayPanelRect, rawget(_G, "battlefield"))
		end

		if ui._dpsEmptyOverlayVisible and ui._dpsEmptyOverlayPanelRect then
			fn81(ui, ui._dpsEmptyOverlayPanelRect)
		end
	end

	if Faction.isEnabled() then
		local title2 = ui.synergyWindow and ui.synergyWindow.title

		if ui._synergyTitleOverlayPanelRect and title2 ~= false and (not title2 or title2.highRes ~= false) then
			fn88(ui, ui._synergyTitleOverlayPanelRect)
		end

		if ui._synergyEmptyOverlayVisible and ui._synergyEmptyOverlayPanelRect then
			fn82(ui, ui._synergyEmptyOverlayPanelRect)
		end

		if ui._synergyFactionOverlayPanelRect then
			fn84(ui, ui._synergyFactionOverlayPanelRect, ui._synergyFactionOverlayCounts)
		end
	end

	if ui._dpsHoverTipLate then
		love.graphics.push("all")
		fn85(ui, ui._dpsHoverTipLate)
		love.graphics.pop()

		ui._dpsHoverTipLate = nil
	end
end

function M.releaseTransientResources()
	if s59 then
		pcall(s59.release, s59)
	end

	if s7 then
		pcall(s7.release, s7)
	end

	if s8 then
		pcall(s8.release, s8)
	end

	for k, v in pairs(s9) do
		if v then
			pcall(v.release, v)
		end
	end

	for k2, v2 in pairs(s14) do
		if v2 then
			pcall(v2.release, v2)
		end
	end

	for k3, v3 in pairs(s15) do
		if v3 then
			pcall(v3.release, v3)
		end
	end

	s15 = {}

	if s16 then
		pcall(s16.release, s16)

		s16 = nil
	end

	if s10 then
		pcall(s10.release, s10)
	end

	if s12 and s12 ~= s10 then
		pcall(s12.release, s12)
	end

	if s28 then
		pcall(s28.release, s28)
	end

	if s33 then
		pcall(s33.release, s33)
	end

	if s26 then
		pcall(s26.release, s26)
	end

	if s48 then
		pcall(s48.release, s48)
	end

	if s49 then
		pcall(s49.release, s49)
	end

	s7 = nil
	s8 = nil
	s9 = {}
	s14 = {}
	s10 = nil
	s11 = nil
	s12 = nil
	s13 = nil
	s28 = nil
	s29, s30 = 0, 0
	s31 = 0
	s33 = nil
	s34, s35 = 0, 0
	s36, s37 = 0, 0
	s26 = nil
	s48 = nil
	s49 = nil
	s59 = nil
	s60 = false
	list = {}
	list2 = {}
	list3 = {}
end

M.dpsPortraitImage = fn13

return M
