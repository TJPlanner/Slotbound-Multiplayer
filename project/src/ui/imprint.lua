if jit then
	jit.off(true, true)
end

local M = {}

M._cancelTriggered = false
M._convertTriggered = false
M._upgradeTriggered = false
M._upgradeSlot = nil
M._confirmTriggered = false
M._confirmSlot = nil
M._confirmAction = nil
M._changeTriggered = false
M._changeSlot = nil

local Constants = require("src.data.constants")
local Layout = require("src.ui.screen").layout
local Assets = require("src.data.assets")
local Randomoption = require("src.data.randomoption")
local Language = require("src.data.language")
local FontResolver = require("src.data.font_resolver")
local Skill = require("src.data.skill")
local Faction = require("src.data.faction")
local ProgressBar = require("src.ui.widgets").progress_bar
local s1 = "src/data/font/Chinese/arkpixel10.ttf"
local s2 = 10
local s3 = "normal"

local function fn1()
	return FontResolver.isChinese()
end

local function fn2()
	return _G.currentGameLang or "ko"
end

local function fn3(font2)
	local gGetChineseLatinFallbackFont = rawget(_G, "getChineseLatinFallbackFont")

	if type(gGetChineseLatinFallbackFont) == "function" then
		local v1 = gGetChineseLatinFallbackFont(font2)

		if v1 then
			return v1
		end
	end

	return font2
end

local function fn4(font2, text)
	if not font2 then
		return 0
	end

	local v1 = rawget(_G, "measureChineseMixedTextWidth")

	if type(v1) == "function" then
		local ok, res = pcall(v1, tostring(text or ""), font2)

		if ok and type(res) == "number" then
			return res
		end
	end

	return font2:getWidth(tostring(text or ""))
end

local function fn5(font2, a1)
	local v1 = fn3(font2)

	return v1 and v1:getHeight() or font2 and font2:getHeight() or a1 or 12
end

local function fn6(a1, a2)
	if fn1() then
		a1 = s1
		a2 = a2 or s2
	end

	if type(a1) ~= "string" or a1 == "" or not love.filesystem.getInfo(a1) then
		return nil
	end

	local v1
	local v2

	if not a1:lower():match("%.ttf$") and not a1:lower():match("%.otf$") then
		v1, v2 = pcall(love.graphics.newFont, a1)
	else
		v1, v2 = pcall(love.graphics.newFont, a1, a2 or s2, s3)
	end

	if v1 and v2 then
		v2:setFilter("nearest", "nearest")
		FontResolver.attachFallbacks(v2, a1)

		if fn1() and _G.registerChineseShadowFont then
			_G.registerChineseShadowFont(v2)
		end

		return v2
	end

	return nil
end

local function fn7(a1, a2)
	if type(a1) ~= "string" or a1 == "" or not love.filesystem.getInfo(a1) then
		return nil
	end

	local v1
	local v2
	local v3 = tostring(a1):lower()

	if v3:match("%.ttf$") or v3:match("%.otf$") then
		v1, v2 = pcall(love.graphics.newFont, a1, a2 or s2, s3)
	else
		v1, v2 = pcall(love.graphics.newFont, a1)
	end

	if v1 and v2 then
		v2:setFilter("nearest", "nearest")

		return v2
	end

	return nil
end

local function fn8(a1, a2, a3, a4)
	if _G.maybeRegisterSLineTtfTextEffect then
		_G.maybeRegisterSLineTtfTextEffect(a1, a2, a3, a4)
	end

	if fn1() and _G.registerChineseLatinFallbackFont then
		local v1 = _G.resolveChineseLatinFallbackPath and _G.resolveChineseLatinFallbackPath(a2) or a2

		_G.registerChineseLatinFallbackFont(a1, fn7(v1, s2))
	end

	return a1
end

local function fn9(a1)
	local v1 = fn2()
	local v2 = fn1() and s1 or FontResolver.resolve(a1, v1)

	if type(v2) ~= "string" or v2 == "" then
		v2 = a1
	end

	return v2, v1
end

local s4

local function fn10()
	if s4 then
		return s4
	end

	local v1 = "    extern vec2 texelStep;      // texture coord offset equal to 1 screen pixel\n    extern vec4 outlineColor;   // RGBA\n    extern float threshold;     // alpha threshold\n    extern float radiusPx;      // outline radius in px (1.0 to 2.0 for sub-pixel logic)\n    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc){\n      float a0 = Texel(tex, tc).a;\n      if (a0 <= threshold){\n        vec2 s = texelStep;\n\n        // Layer 1: Immediate cardinal neighbors (1px) -> Always Solid\n        float aL = Texel(tex, tc + vec2(-s.x, 0.0)).a;\n        float aR = Texel(tex, tc + vec2( s.x, 0.0)).a;\n        float aU = Texel(tex, tc + vec2(0.0, -s.y)).a;\n        float aD = Texel(tex, tc + vec2(0.0,  s.y)).a;\n        \n        if (max(max(aL, aR), max(aU, aD)) > threshold) {\n            return outlineColor;\n        }\n\n        // Layer 2: Sub-pixel extension (Hard Cut)\n        // If radius is 1.15, we draw 15% of the 2nd pixel layer solid, then cut off.\n        if (radiusPx > 1.0) {\n            float extra = radiusPx - 1.0;\n            vec2 pos = tc / texelStep;\n            vec2 f = fract(pos); // 0..1 within current texel\n\n            // Left-Left Source (Expanding Right)\n            float aLL = Texel(tex, tc + vec2(-s.x * 2.0, 0.0)).a;\n            if (aLL > threshold && f.x < extra) return outlineColor;\n\n            // Right-Right Source (Expanding Left)\n            float aRR = Texel(tex, tc + vec2( s.x * 2.0, 0.0)).a;\n            if (aRR > threshold && f.x > (1.0 - extra)) return outlineColor;\n\n            // Up-Up Source (Expanding Down)\n            float aUU = Texel(tex, tc + vec2(0.0, -s.y * 2.0)).a;\n            if (aUU > threshold && f.y < extra) return outlineColor;\n\n            // Down-Down Source (Expanding Up)\n            float aDD = Texel(tex, tc + vec2(0.0,  s.y * 2.0)).a;\n            if (aDD > threshold && f.y > (1.0 - extra)) return outlineColor;\n        }\n      }\n      return vec4(0.0);\n    }\n  "

	s4 = love.graphics.newShader(v1)

	return s4
end

local s5

local function fn11()
	if s5 then
		return s5
	end

	local v1 = "    extern vec4 glowColor;\n    vec4 effect(vec4 color, Image texture, vec2 texture_coords, vec2 screen_coords) {\n        vec2 uv = texture_coords - 0.5;\n        vec2 d = abs(uv) - 0.22; // Slightly larger core\n        float dist = length(max(d, 0.0)) + min(max(d.x, d.y), 0.0);\n        // Sharper transition for \"less blurry\" look\n        float alpha = 1.0 - smoothstep(0.0, 0.12, dist);\n        alpha = pow(alpha, 1.2);\n        return glowColor * alpha;\n    }\n  "

	s5 = love.graphics.newShader(v1)

	return s5
end

local s6

local function fn12()
	if s6 then
		return s6
	end

	local imgData = love.image.newImageData(1, 1)

	imgData:setPixel(0, 0, 1, 1, 1, 1)

	s6 = love.graphics.newImage(imgData)

	return s6
end

local s7

local function fn13()
	if s7 == false then
		return nil
	end

	if not s7 then
		local ok, res = pcall(love.graphics.newImage, "src/sprites/icons/sloticons/statinfo.png")

		if not ok or not res then
			s7 = false
		else
			res:setFilter("nearest", "nearest")

			s7 = res
		end
	end

	return s7 or nil
end

local s8

local function fn14()
	if s8 == false then
		return nil
	end

	if not s8 then
		local v1 = {
			unlocked = "src/sprites/icons/sloticons/absorbunlock.png",
			locked = "src/sprites/icons/sloticons/absorblock.png"
		}
		local v2 = {}

		for k, v in pairs(v1) do
			local ok, res = pcall(love.graphics.newImage, v)

			if not ok or not res then
				s8 = false

				return nil
			end

			res:setFilter("nearest", "nearest")

			v2[k] = res
		end

		s8 = v2
	end

	return s8
end

local s9 = {
	convertBtnPressed = false,
	cancelBtnPressed = false,
	changeBtnScale = 1,
	confirmBtnScale = 1,
	upgradeBtnScale = 1,
	convertBtnScale = 1,
	cancelBtnScale = 1,
	previewScale = 1,
	previewTargetY = 0,
	previewAlpha = 0,
	previewY = -100,
	convertHovering = false,
	blinkTimer = 0,
	holdTimer = 0,
	replaceHoveringNext = false,
	replaceHovering = false,
	v = 0,
	changeBtnTimer = 0,
	confirmBtnTimer = 0,
	upgradeBtnTimer = 0,
	convertBtnTimer = 0,
	cancelBtnTimer = 0,
	changeBtnPressed = false,
	confirmBtnPressed = false,
	upgradeBtnPressed = false,
	slotScales = {
		1,
		1,
		1,
		1,
		1
	},
	impactScales = {
		0,
		0,
		0,
		0,
		0
	},
	floatOffsets = {
		0,
		0,
		0,
		0,
		0
	},
	actionBtnScales = {
		1,
		1,
		1,
		1,
		1
	}
}
local s10
local s11

local function fn15()
	local v1, v2 = fn9("src/data/font/Galmuri9WS.fnt")
	local v3 = tostring(v2) .. "|" .. tostring(v1)

	if s11 ~= v3 then
		local v4 = fn6(v1, fn1() and s2 or nil)

		if v4 then
			fn8(v4, "src/data/font/Galmuri9WS.fnt", v1, v2)
		end

		s10 = v4 or nil
		s11 = v3
	end

	return s10
end

local s12

local function fn16()
	if s12 == nil then
		local v1 = "      extern vec3 u_old1; extern vec3 u_new1;\n      extern vec3 u_old2; extern vec3 u_new2;\n      extern vec3 u_old3; extern vec3 u_new3;\n\n      vec4 effect(vec4 color, Image texture, vec2 texture_coords, vec2 screen_coords) {\n          vec4 texColor = Texel(texture, texture_coords);\n          vec3 rgb = texColor.rgb;\n          float tol = 0.05;\n          if (distance(rgb, u_old1) < tol) {\n              rgb = u_new1;\n          } else if (distance(rgb, u_old2) < tol) {\n              rgb = u_new2;\n          } else if (distance(rgb, u_old3) < tol) {\n              rgb = u_new3;\n          }\n          return vec4(rgb, texColor.a) * color;\n      }\n    "
		local ok, res = pcall(love.graphics.newShader, v1)

		if not ok or not res then
			s12 = false
		else
			s12 = res

			res:send("u_old1", {
				0.3843137254901961,
				0.3333333333333333,
				0.396078431372549
			})
			res:send("u_new1", {
				0.6509803921568628,
				0.37254901960784315,
				0.6039215686274509
			})
			res:send("u_old2", {
				0.1803921568627451,
				0.13333333333333333,
				0.1843137254901961
			})
			res:send("u_new2", {
				0.25882352941176473,
				0.13333333333333333,
				0.23529411764705882
			})
			res:send("u_old3", {
				0.24313725490196078,
				0.20784313725490197,
				0.27450980392156865
			})
			res:send("u_new3", {
				0.44313725490196076,
				0.20392156862745098,
				0.3843137254901961
			})
		end
	end

	return s12 or nil
end

local s13

local function fn17()
	if s13 == nil then
		local v1 = "      extern vec3 u_old1; extern vec3 u_new1;\n      extern vec3 u_old2; extern vec3 u_new2;\n      extern vec3 u_old3; extern vec3 u_new3;\n\n      vec4 effect(vec4 color, Image texture, vec2 texture_coords, vec2 screen_coords) {\n          vec4 texColor = Texel(texture, texture_coords);\n          vec3 rgb = texColor.rgb;\n          float tol = 0.05; // Increased tolerance for robust color matching\n          if (distance(rgb, u_old1) < tol) {\n              rgb = u_new1;\n          } else if (distance(rgb, u_old2) < tol) {\n              rgb = u_new2;\n          } else if (distance(rgb, u_old3) < tol) {\n              rgb = u_new3;\n          }\n          return vec4(rgb, texColor.a) * color;\n      }\n    "
		local ok, res = pcall(love.graphics.newShader, v1)

		if not ok or not res then
			s13 = false
		else
			s13 = res

			res:send("u_old1", {
				0.3843137254901961,
				0.3333333333333333,
				0.396078431372549
			})
			res:send("u_new1", {
				0.41568627450980394,
				0.5490196078431373,
				0.4470588235294118
			})
			res:send("u_old2", {
				0.1803921568627451,
				0.13333333333333333,
				0.1843137254901961
			})
			res:send("u_new2", {
				0.17647058823529413,
				0.23921568627450981,
				0.19215686274509805
			})
			res:send("u_old3", {
				0.24313725490196078,
				0.20784313725490197,
				0.27450980392156865
			})
			res:send("u_new3", {
				0.25882352941176473,
				0.3607843137254902,
				0.28627450980392155
			})
		end
	end

	return s13 or nil
end

local s14

local function fn18()
	if s14 == nil then
		local v1 = "      extern vec3 u_old1; extern vec3 u_new1;\n      extern vec3 u_old2; extern vec3 u_new2;\n      extern vec3 u_old3; extern vec3 u_new3;\n\n      vec4 effect(vec4 color, Image texture, vec2 texture_coords, vec2 screen_coords) {\n          vec4 texColor = Texel(texture, texture_coords);\n          vec3 rgb = texColor.rgb;\n          float tol = 0.05; // Increased tolerance for robust color matching\n          if (distance(rgb, u_old1) < tol) {\n              rgb = u_new1;\n          } else if (distance(rgb, u_old2) < tol) {\n              rgb = u_new2;\n          } else if (distance(rgb, u_old3) < tol) {\n              rgb = u_new3;\n          }\n          return vec4(rgb, texColor.a) * color;\n      }\n    "
		local ok, res = pcall(love.graphics.newShader, v1)

		if not ok or not res then
			s14 = false
		else
			s14 = res

			res:send("u_old1", {
				0.3843137254901961,
				0.3333333333333333,
				0.396078431372549
			})
			res:send("u_new1", {
				0.3607843137254902,
				0.4549019607843137,
				0.5725490196078431
			})
			res:send("u_old2", {
				0.1803921568627451,
				0.13333333333333333,
				0.1843137254901961
			})
			res:send("u_new2", {
				0.13725490196078433,
				0.17647058823529413,
				0.23921568627450981
			})
			res:send("u_old3", {
				0.24313725490196078,
				0.20784313725490197,
				0.27450980392156865
			})
			res:send("u_new3", {
				0.20784313725490197,
				0.29411764705882354,
				0.4196078431372549
			})
		end
	end

	return s14 or nil
end

local s15

local function fn19()
	if s15 == nil then
		local v1 = "      extern vec3 u_old1; extern vec3 u_new1;\n      extern vec3 u_old2; extern vec3 u_new2;\n      extern vec3 u_old3; extern vec3 u_new3;\n\n      vec4 effect(vec4 color, Image texture, vec2 texture_coords, vec2 screen_coords) {\n          vec4 texColor = Texel(texture, texture_coords);\n          vec3 rgb = texColor.rgb;\n          float tol = 0.05;\n          if (distance(rgb, u_old1) < tol) {\n              rgb = u_new1;\n          } else if (distance(rgb, u_old2) < tol) {\n              rgb = u_new2;\n          } else if (distance(rgb, u_old3) < tol) {\n              rgb = u_new3;\n          }\n          return vec4(rgb, texColor.a) * color;\n      }\n    "
		local ok, res = pcall(love.graphics.newShader, v1)

		if ok and res then
			s15 = res

			res:send("u_old1", {
				0.3843137254901961,
				0.3333333333333333,
				0.396078431372549
			})
			res:send("u_new1", {
				0.6274509803921569,
				0.5294117647058824,
				0.35294117647058826
			})
			res:send("u_old2", {
				0.1803921568627451,
				0.13333333333333333,
				0.1843137254901961
			})
			res:send("u_new2", {
				0.21568627450980393,
				0.16470588235294117,
				0.11764705882352941
			})
			res:send("u_old3", {
				0.24313725490196078,
				0.20784313725490197,
				0.27450980392156865
			})
			res:send("u_new3", {
				0.43137254901960786,
				0.3333333333333333,
				0.19607843137254902
			})
		else
			s15 = false
		end
	end

	return s15 or nil
end

local s16

local function fn20()
	if s16 == nil then
		local v1 = "      extern number u_time;\n      extern vec3   u_uiBase;   // #3e3546\n      extern vec2   u_dir;      \n      extern number u_cycle;    \n      extern number u_scale;    \n      extern number u_grainScale;\n      extern number u_grainAmp;\n      extern number u_filmFreq;\n      extern number u_filmAmp;\n      extern number u_specular;\n      extern number u_fresnelPow;\n      extern number u_colorGain;\n      extern number u_saturation;\n      extern number u_mixBP;\n\n      vec3 palette(float x, vec3 a, vec3 b, vec3 c, vec3 d){\n        return a + b * cos(6.28318 * (c * x + d));\n      }\n      float hash(vec2 p){\n        return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);\n      }\n      vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc){\n        vec4 base = Texel(tex, tc); // The slot background image\n        if (base.a <= 0.001) return vec4(0.0);\n        \n        vec2 dir = u_dir;\n        if (length(dir) < 0.001) dir = vec2(0.94, 0.34);\n        else dir = normalize(dir);\n        vec2 ortho = vec2(-dir.y, dir.x); \n        \n        float u = dot(tc, dir) * u_scale + (u_time / max(u_cycle, 0.001));\n        float v = dot(tc, ortho) * u_scale;\n        \n        // Use grain uniforms as requested to match the tooltip filter perfectly\n        float grainLine = abs(sin(dot(tc, ortho) * u_grainScale));\n        float grainNoise = hash(tc * 97.0);\n        float grain = mix(grainLine, grainNoise, 0.25);\n        \n        float film = u_filmAmp * (0.5 + 0.5 * sin(6.28318 * (u * u_filmFreq + grainNoise * 0.15)));\n        float x = u + film;\n        \n        // Rainbow palettes matching the tooltip specifically (Substantially increased brightness)\n        vec3 colBP = palette(x, vec3(0.75, 0.70, 0.78), vec3(0.25, 0.20, 0.28), vec3(1.00, 1.00, 1.00), vec3(0.10, 0.43, 0.78));\n        vec3 colWide = palette(u, vec3(0.72), vec3(0.12), vec3(1.0), vec3(0.00, 0.33, 0.66));\n        vec3 foil = mix(colWide, colBP, clamp(u_mixBP, 0.0, 1.0));\n        \n        float band = 0.5 + 0.5 * sin(6.28318 * (u * 0.05 + v * 0.03));\n        float fres = pow(0.5 + 0.5 * sin(6.28318 * v * 0.10), max(1.0, u_fresnelPow));\n        float spec = u_specular * band * (0.2 + 0.8 * fres) * 0.15;\n        \n        // Apply grain multiplier like in tooltip foil\n        float grainMul = 1.0 + u_grainAmp * (grain * 0.15 - 0.03);\n        vec3 outRGB = foil * grainMul + spec;\n        \n        // Harmonize with UI Base (#3e3546) - Reduced UI base weight to let rainbow shine through much more\n        outRGB = mix(u_uiBase, outRGB, 0.82);\n        \n        // Saturation & Gain\n        float Y = dot(outRGB, vec3(0.2126, 0.7152, 0.0722));\n        outRGB = mix(vec3(Y), outRGB, max(0.0, u_saturation));\n        \n        // Apply to base slot lighting with massive gain multiplier to prevent \"darkening\" the slot\n        float luma = dot(base.rgb, vec3(0.299, 0.587, 0.114));\n        outRGB *= (luma * u_colorGain * 1.5);\n        \n        return vec4(outRGB, base.a) * color;\n      }\n    "
		local ok, res = pcall(love.graphics.newShader, v1)

		if not ok or not res then
			s16 = false
		else
			s16 = res
		end
	end

	return s16 or nil
end

local s17

local function fn21()
	if s17 == nil then
		local v1 = "      extern vec3 u_old1; extern vec3 u_new1;\n      extern vec3 u_old2; extern vec3 u_new2;\n\n      vec4 effect(vec4 color, Image texture, vec2 texture_coords, vec2 screen_coords) {\n          vec4 texColor = Texel(texture, texture_coords);\n          vec3 rgb = texColor.rgb;\n          float tol = 0.05;\n          if (distance(rgb, u_old1) < tol) {\n              rgb = u_new1;\n          } else if (distance(rgb, u_old2) < tol) {\n              rgb = u_new2;\n          }\n          return vec4(rgb, texColor.a) * color;\n      }\n    "
		local ok, res = pcall(love.graphics.newShader, v1)

		if ok and res then
			s17 = res

			res:send("u_old1", {
				0.5411764705882353,
				0.35294117647058826,
				0.41568627450980394
			})
			res:send("u_new1", {
				0.43137254901960786,
				0.5411764705882353,
				0.43529411764705883
			})
			res:send("u_old2", {
				0.30980392156862746,
				0.20392156862745098,
				0.23921568627450981
			})
			res:send("u_new2", {
				0.24313725490196078,
				0.35294117647058826,
				0.24705882352941178
			})
		else
			s17 = false
		end
	end

	return s17 or nil
end

local function fn22(a1)
	if a1 < 0 then
		return 0
	end

	if a1 > 1 then
		return 1
	end

	return a1
end

local function fn23(level)
	return ({
		"I",
		"II",
		"III",
		"IV",
		"V"
	})[tonumber(level) or 1] or tostring(level)
end

local function fn24(a1)
	return math.floor((a1 or 0) + 0.5)
end

local function fn25(font2, text, a1)
	if not font2 or not text then
		return text
	end

	if a1 <= 0 then
		return ""
	end

	if a1 >= fn4(font2, text) then
		return text
	end

	local v1 = text

	while #v1 > 0 and a1 < fn4(font2, v1 .. "…") do
		v1 = v1:gsub("[%z\x01-\x7F\xC2-\xF4][\x80-\xBF]*$", "")
	end

	if #v1 == 0 then
		return ""
	end

	return v1 .. "…"
end

local function fn26(font2, a1, a2, a3, a4, a5, a6)
	if not font2 then
		love.graphics.printf(a1 or "", a2, a3, a4, "left")

		return
	end

	local v1 = tostring(a1 or "")

	if v1 == "" or a4 <= 0 then
		return
	end

	if v1:find("{[%w_]+%.png}") and _G.__slotWrapRichTextWithStatIcons and _G.__slotDrawRichTextWithStatIcons then
		local TextFit = require("src.ui.widgets").text_fit
		local v2 = _G.__slotWrapRichTextWithStatIcons(v1, a4, {
			font = font2
		})
		local v3 = (math.max(1, a6 or #v2) - 1) * a5 + font2:getHeight()

		TextFit.drawBlock(TextFit.fitBlock(v1, a4, v3, font2, {
			lineH = a5,
			wrap = _G.__slotWrapRichTextWithStatIcons
		}), a2, a3, a4, v3, {
			key = "imprint:" .. v1,
			draw = _G.__slotDrawRichTextWithStatIcons
		})

		return
	end

	local wrapW, wrappedLines = font2:getWrap(v1, a4)

	if not wrappedLines or #wrappedLines == 0 then
		return
	end

	if a6 and a6 > 0 and a6 < #wrappedLines then
		local TextFit2 = require("src.ui.widgets").text_fit

		if a6 == 1 then
			TextFit2.draw(TextFit2.fit(v1, a4, font2, {}), a2, a3, a4, font2:getHeight(), {
				key = "imprint:" .. v1
			})

			return
		end

		local v4 = (a6 - 1) * a5 + font2:getHeight()

		TextFit2.drawBlock(TextFit2.fitBlock(v1, a4, v4, font2, {
			lineH = a5
		}), a2, a3, a4, v4, {
			key = "imprint:" .. v1
		})

		return
	end

	for i = 1, #wrappedLines do
		love.graphics.print(wrappedLines[i], a2, a3 + (i - 1) * a5)
	end
end

function M._printFitted(font2, imprintName, a1, a2, a3)
	local TextFit = require("src.ui.widgets").text_fit
	local v1 = TextFit.fit(imprintName, a3, font2, {})

	TextFit.draw(v1, a1, a2, a3, font2:getHeight(), {
		key = "imprint_name:" .. tostring(imprintName)
	})

	return v1.width, v1.font, v1.scale or 1
end

function M._buttonTextW(cancelBtnImage, weight)
	local v1 = cancelBtnImage and weight - 6 or weight

	return math.max(16, v1 - 16)
end

M.GAIN_TAB_INNER_W = 49
M.GAIN_TAB_MAX_EXTRA = 70

function M._drawGainPlate(img, a1, a2, GAIN_TAB_MAX_EXTRA)
	if not GAIN_TAB_MAX_EXTRA or GAIN_TAB_MAX_EXTRA <= 0 then
		love.graphics.draw(img, a1, a2)

		return
	end

	local imgW, imgH = img:getDimensions()

	GAIN_TAB_MAX_EXTRA = math.min(GAIN_TAB_MAX_EXTRA, M.GAIN_TAB_MAX_EXTRA)

	local v1 = 41
	local v2 = 20
	local v3 = 8
	local v4 = 24
	local gainPlateQuads = M._gainPlateQuads

	if not gainPlateQuads or gainPlateQuads.w ~= imgW or gainPlateQuads.h ~= imgH or gainPlateQuads.extra ~= GAIN_TAB_MAX_EXTRA then
		gainPlateQuads = {
			w = imgW,
			h = imgH,
			extra = GAIN_TAB_MAX_EXTRA,
			tabLeft = love.graphics.newQuad(0, 0, v1, v2, imgW, imgH),
			tabMid = love.graphics.newQuad(v1 - 1, 0, 1, v2, imgW, imgH),
			tabRight = love.graphics.newQuad(v1, 0, imgW - v1, v2, imgW, imgH),
			lipLeft = love.graphics.newQuad(0, v2, v1, v3, imgW, imgH),
			lipMid = love.graphics.newQuad(v1 - 1, v2, 1, v3, imgW, imgH),
			lipRight = love.graphics.newQuad(v1, v2, imgW - v4 - GAIN_TAB_MAX_EXTRA - v1, v3, imgW, imgH),
			lipCorner = love.graphics.newQuad(imgW - v4, v2, v4, v3, imgW, imgH),
			body = love.graphics.newQuad(0, v2 + v3, imgW, imgH - v2 - v3, imgW, imgH)
		}
		M._gainPlateQuads = gainPlateQuads
	end

	love.graphics.draw(img, gainPlateQuads.tabLeft, a1, a2)
	love.graphics.draw(img, gainPlateQuads.tabMid, a1 + v1, a2, 0, GAIN_TAB_MAX_EXTRA, 1)
	love.graphics.draw(img, gainPlateQuads.tabRight, a1 + v1 + GAIN_TAB_MAX_EXTRA, a2)
	love.graphics.draw(img, gainPlateQuads.lipLeft, a1, a2 + v2)
	love.graphics.draw(img, gainPlateQuads.lipMid, a1 + v1, a2 + v2, 0, GAIN_TAB_MAX_EXTRA, 1)
	love.graphics.draw(img, gainPlateQuads.lipRight, a1 + v1 + GAIN_TAB_MAX_EXTRA, a2 + v2)
	love.graphics.draw(img, gainPlateQuads.lipCorner, a1 + imgW - v4, a2 + v2)
	love.graphics.draw(img, gainPlateQuads.body, a1, a2 + v2 + v3)
end

local function fn27(a1, a2)
	if not a1 or not a2 or a2 <= 0 then
		return 1
	end

	return math.max(1, math.floor(a1 / a2))
end

local function fn28(font2, a1, a2)
	if not a1 then
		return 1
	end

	if not font2 or not font2.getWrap then
		return 1
	end

	if not a2 or a2 <= 0 then
		return 1
	end

	if tostring(a1):find("{hp.png}", 1, true) and _G.__slotWrapRichTextWithStatIcons then
		return math.max(1, #_G.__slotWrapRichTextWithStatIcons(a1, a2, {
			font = font2
		}))
	end

	local wrapW, wrappedLines = font2:getWrap(tostring(a1), a2)

	if not wrappedLines or #wrappedLines == 0 then
		return 1
	end

	return #wrappedLines
end

local function fn29(unit)
	if not unit then
		return Language.getText("unit.name.유닛", _G.currentGameLang or "ko")
	end

	local sym = unit.sym or unit.role == "archer" and "A" or unit.role == "spear" and "S" or "W"
	local rank = unit.rank or unit.star or 1
	local currentGameLang = _G.currentGameLang or "ko"
	local v1

	if type(_G.classNameBy) == "function" then
		local ok, res = pcall(_G.classNameBy, sym, rank)

		if ok then
			v1 = res
		end
	end

	if unit.subclassName then
		return Language.translateUnitName(tostring(unit.subclassName), currentGameLang)
	end

	if unit.name then
		return Language.translateUnitName(tostring(unit.name), currentGameLang)
	end

	if v1 then
		return Language.translateUnitName(tostring(v1), currentGameLang)
	end

	if unit.subclass then
		return Language.translateUnitName(tostring(unit.subclass), currentGameLang)
	end

	return tostring(sym)
end

local function fn30(unit)
	if not unit then
		return "⚔"
	end

	local sym = unit.sym

	if unit.role == "archer" or sym == "A" then
		return "🏹"
	end

	if unit.role == "spear" or sym == "S" then
		return "🔱"
	end

	if sym == "M" then
		return "✨"
	end

	if sym == "H" then
		return "🐎"
	end

	if sym == "D" then
		return "🗡"
	end

	return "⚔"
end

local function fn31(unit)
	local v1 = fn29(unit)
	local v2 = fn30(unit)

	return tostring(v2) .. " " .. tostring(v1)
end

local function fn32(a1)
	if not a1 then
		return "normal"
	end

	local v1 = tostring(a1):lower()

	if v1 == "normal" or v1 == "common" then
		return "normal"
	end

	if v1 == "special" then
		return "special"
	end

	if v1 == "advanced" then
		return "advanced"
	end

	if v1 == "rare" or v1 == "r" then
		return "rare"
	end

	if v1 == "legendary" or v1 == "legend" or v1 == "l" then
		return "legendary"
	end

	if v1 == "prism" or v1 == "p" then
		return "prism"
	end

	return "normal"
end

local function fn33(a1)
	if not a1 then
		return nil
	end

	local definitions = Constants.imprint and Constants.imprint.definitions

	if not definitions then
		return nil
	end

	local v1
	local v2 = fn32(a1.grade)

	if (a1.sym == "Joker" or a1.sym == "J") and v2 == "special" then
		v1 = definitions.shrink
	elseif a1.sym == "W" then
		if v2 == "prism" then
			v1 = definitions.majesty
		elseif v2 == "legendary" then
			v1 = definitions.earthquake
		elseif v2 == "rare" then
			v1 = definitions.self_destruct
		elseif v2 == "advanced" then
			v1 = definitions.bash
		else
			v1 = definitions.brace
		end
	elseif a1.sym == "S" then
		if v2 == "prism" then
			v1 = definitions.undying_soul
		elseif v2 == "legendary" then
			v1 = definitions.soul_split
		elseif v2 == "rare" then
			v1 = definitions.fear
		elseif v2 == "advanced" then
			v1 = definitions.knockback
		else
			v1 = definitions.pierce
		end
	elseif a1.sym == "A" then
		if v2 == "prism" then
			v1 = definitions.timeless
		elseif v2 == "legendary" then
			v1 = definitions.skyward_strike
		elseif v2 == "rare" then
			v1 = definitions.chain
		elseif v2 == "advanced" then
			v1 = definitions.blind
		else
			v1 = definitions.volley
		end
	elseif a1.sym == "M" then
		if v2 == "prism" then
			v1 = definitions.colossus_descent
		elseif v2 == "legendary" then
			v1 = definitions.meteor
		elseif v2 == "rare" then
			v1 = definitions.chill
		elseif v2 == "advanced" then
			v1 = definitions.poison
		else
			v1 = definitions.transfer
		end
	elseif a1.sym == "H" then
		if v2 == "prism" then
			v1 = definitions.ruin
		elseif v2 == "legendary" then
			v1 = definitions.revival
		elseif v2 == "rare" then
			v1 = definitions.enlarge
		elseif v2 == "advanced" then
			v1 = definitions.block
		else
			v1 = definitions.overdrive
		end
	elseif a1.sym == "D" then
		if v2 == "prism" then
			v1 = definitions.overlord
		elseif v2 == "legendary" then
			v1 = definitions.shadow_clone
		elseif v2 == "rare" then
			v1 = definitions.execute
		elseif v2 == "advanced" then
			v1 = definitions.lifesteal
		else
			v1 = definitions.relentless
		end
	else
		v1 = nil
	end

	if not v1 then
		return nil
	end

	local v3 = v2

	if a1.jackpot5th == true then
		v3 = "prism"
	end

	local v4 = {}

	for k, v in pairs(v1) do
		v4[k] = v
	end

	v4.rarity = v3

	return v4
end

M.getImprintFromUnit = fn33

local function fn34(a1)
	require("src.game.combat").soul_split.migrate(a1)

	if not a1 or not a1.id then
		return a1
	end

	if a1.name and a1.desc and a1.shortDesc and a1.icon then
		return a1
	end

	local definitions = Constants.imprint and Constants.imprint.definitions
	local id = definitions and definitions[a1.id]

	if not id then
		return a1
	end

	a1.name = a1.name or id.name
	a1.icon = a1.icon or id.icon
	a1.maxLevel = a1.maxLevel or id.maxLevel or 5

	local level = tonumber(a1.level) or 1
	local levels = id.levels and id.levels[level]

	if not a1.desc then
		a1.desc = levels and levels.desc or id.desc
	end

	if not a1.shortDesc then
		a1.shortDesc = levels and levels.shortDesc or id.shortDesc
	end

	if not a1.desc and id.levels and id.levels[1] then
		a1.desc = id.levels[1].desc
	end

	if not a1.shortDesc and id.levels and id.levels[1] then
		a1.shortDesc = id.levels[1].shortDesc
	end

	return a1
end

local function fn35(a1)
	if not a1 then
		return nil
	end

	local v1 = {}

	for k, v in pairs(a1) do
		v1[k] = v
	end

	return v1
end

local function fn36(a1)
	if a1._bgImage == nil then
		local v1 = "src/sprites/background/mainbackground/Imprintbackground.png"
		local ok, res = pcall(love.graphics.newImage, v1)

		if not ok or not res then
			a1._bgImage = false
		else
			res:setFilter("nearest", "nearest")

			a1._bgImage = res

			local ok2, res2 = pcall(love.image.newImageData, v1)

			if ok2 and res2 then
				local imgW, imgH = res2:getDimensions()
				local v2 = imgW
				local v3 = imgH
				local v4 = -1
				local v5 = -1

				for i = 0, imgH - 1 do
					for j = 0, imgW - 1 do
						local pxR, pxG, pxB, pxA = res2:getPixel(j, i)

						if pxA > 0 then
							if j < v2 then
								v2 = j
							end

							if i < v3 then
								v3 = i
							end

							if v4 < j then
								v4 = j
							end

							if v5 < i then
								v5 = i
							end
						end
					end
				end

				if v2 <= v4 and v3 <= v5 then
					a1._bgVisibleBounds = {
						x = v2,
						y = v3,
						w = v4 - v2 + 1,
						h = v5 - v3 + 1
					}
				end
			end
		end
	end

	return a1._bgImage or nil
end

local function fn37(a1, a2)
	if not a2 then
		return nil
	end

	if type(a2) == "userdata" then
		return a2
	end

	if type(a2) ~= "string" then
		return nil
	end

	if not a1._iconCache then
		a1._iconCache = {}
	end

	local iconCache = a1._iconCache[a2]

	if iconCache ~= nil then
		return iconCache or nil
	end

	local ok, res = pcall(love.graphics.newImage, a2)

	if ok and res then
		res:setFilter("nearest", "nearest")

		a1._iconCache[a2] = res

		return res
	end

	a1._iconCache[a2] = false

	return nil
end

local function fn38(a1, a2)
	if not a2 then
		return nil
	end

	if type(a2) ~= "string" then
		return nil
	end

	if not a1._iconDataCache then
		a1._iconDataCache = {}
	end

	local iconDataCache = a1._iconDataCache[a2]

	if iconDataCache ~= nil then
		return iconDataCache or nil
	end

	local ok, res = pcall(love.image.newImageData, a2)

	if ok and res then
		a1._iconDataCache[a2] = res

		return res
	end

	a1._iconDataCache[a2] = false

	return nil
end

local function fn39(a1, a2)
	if not a2 or type(a2) ~= "string" then
		return nil
	end

	if not a1._iconBounds then
		a1._iconBounds = {}
	end

	if a1._iconBounds[a2] ~= nil then
		return a1._iconBounds[a2] or nil
	end

	if not love or not love.image or not love.image.newImageData then
		a1._iconBounds[a2] = false

		return nil
	end

	local ok, res = pcall(love.image.newImageData, a2)

	if not ok or not res then
		a1._iconBounds[a2] = false

		return nil
	end

	local imgW, imgH = res:getDimensions()
	local v1 = imgW
	local v2 = imgH
	local v3 = -1
	local v4 = -1

	for i = 0, imgH - 1 do
		for j = 0, imgW - 1 do
			local pxR, pxG, pxB, pxA = res:getPixel(j, i)

			if pxA and pxA > 0.05 then
				if j < v1 then
					v1 = j
				end

				if i < v2 then
					v2 = i
				end

				if v3 < j then
					v3 = j
				end

				if v4 < i then
					v4 = i
				end
			end
		end
	end

	if not (v1 <= v3) or not (v2 <= v4) then
		a1._iconBounds[a2] = false
	else
		a1._iconBounds[a2] = {
			minX = v1,
			minY = v2,
			maxX = v3,
			maxY = v4
		}
	end

	return a1._iconBounds[a2] or nil
end

function M.getShortIconImage(self, a1)
	if not a1 then
		return nil
	end

	if not self._shortIconCache then
		self._shortIconCache = {}
	end

	local shortIconCache = self._shortIconCache[a1]

	if shortIconCache ~= nil then
		return shortIconCache or nil
	end

	local v1

	if a1 == "fortify" then
		v1 = "src/sprites/icons/imprinticons/shortsicons/shield.png"
	elseif a1 == "pierce" then
		v1 = "src/sprites/icons/imprinticons/shortsicons/multihit.png"
	elseif a1 == "volley" then
		v1 = "src/sprites/icons/imprinticons/shortsicons/swordplus.png"
	elseif a1 == "brace" then
		v1 = "src/sprites/icons/imprinticons/shortsicons/swordupgrade.png"
	elseif a1 == "relentless" then
		v1 = "src/sprites/icons/imprinticons/shortsicons/mad.png"
	elseif a1 == "transfer" then
		v1 = "src/sprites/icons/imprinticons/shortsicons/diffusion.png"
	elseif a1 == "overdrive" then
		v1 = "src/sprites/icons/imprinticons/shortsicons/hit.png"
	elseif a1 == "bash" then
		v1 = "src/sprites/icons/imprinticons/shortsicons/dizzy.png"
	elseif a1 == "knockback" then
		v1 = "src/sprites/icons/imprinticons/shortsicons/fist.png"
	elseif a1 == "blind" then
		v1 = "src/sprites/icons/imprinticons/shortsicons/blindx.png"
	elseif a1 == "noskill" then
		v1 = "src/sprites/icons/imprinticons/shortsicons/noskill.png"
	elseif a1 == "poison" then
		v1 = "src/sprites/icons/imprinticons/shortsicons/poison.png"
	elseif a1 == "block" then
		v1 = "src/sprites/icons/imprinticons/shortsicons/blockshield.png"
	elseif a1 == "lifesteal" then
		v1 = "src/sprites/icons/imprinticons/shortsicons/teeth.png"
	elseif a1 == "self_destruct" then
		v1 = "src/sprites/icons/imprinticons/shortsicons/explosion.png"
	elseif a1 == "earthquake" then
		v1 = "src/sprites/icons/imprinticons/shortsicons/earthquake.png"
	elseif a1 == "fear" then
		v1 = "src/sprites/icons/imprinticons/shortsicons/fireskeleton.png"
	elseif a1 == "chain" then
		v1 = "src/sprites/icons/imprinticons/shortsicons/multihit.png"
	elseif a1 == "chill" then
		v1 = "src/sprites/icons/imprinticons/shortsicons/ice.png"
	elseif a1 == "shrink" then
		v1 = "src/sprites/icons/imprinticons/shortsicons/shrink.png"
	elseif a1 == "enlarge" then
		v1 = "src/sprites/icons/imprinticons/shortsicons/enlarge.png"
	elseif a1 == "execute" then
		v1 = "src/sprites/icons/imprinticons/shortsicons/execute.png"
	elseif a1 == "meteor" then
		v1 = "src/sprites/icons/imprinticons/shortsicons/meteor.png"
	elseif a1 == "shadow_clone" then
		v1 = "src/sprites/icons/imprinticons/shortsicons/shadowclone.png"
	elseif a1 == "soul_split" then
		v1 = "src/sprites/icons/imprinticons/shortsicons/soul.png"
	elseif a1 == "revival" then
		v1 = "src/sprites/icons/imprinticons/shortsicons/cross.png"
	elseif a1 == "majesty" then
		v1 = "src/sprites/icons/imprinticons/shortsicons/angry.png"
	elseif a1 == "ruin" then
		v1 = "src/sprites/icons/imprinticons/shortsicons/eye.png"
	elseif a1 == "colossus_descent" then
		v1 = "src/sprites/icons/imprinticons/shortsicons/golem.png"
	elseif a1 == "overlord" then
		v1 = "src/sprites/icons/imprinticons/shortsicons/fear.png"
	elseif a1 == "undying_soul" then
		v1 = "src/sprites/icons/imprinticons/shortsicons/holy.png"
	elseif a1 == "timeless" then
		v1 = "src/sprites/icons/imprinticons/shortsicons/hourglass.png"
	elseif a1 == "skyward_strike" then
		v1 = "src/sprites/icons/imprinticons/shortsicons/launch.png"
	elseif a1 == "amplify" then
		v1 = "src/sprites/icons/imprinticons/shortsicons/skillsizeupgrade.png"
	elseif a1 == "starlight_theft" then
		v1 = "src/sprites/icons/imprinticons/shortsicons/stardebuff.png"
	end

	if v1 then
		local ok, res = pcall(love.graphics.newImage, v1)

		if ok and res then
			res:setFilter("nearest", "nearest")

			self._shortIconCache[a1] = res

			return res
		end
	end

	self._shortIconCache[a1] = false

	return nil
end

local function fn40(a1, a2, a3, a4, a5, a6)
	love.graphics.setColor(0, 0, 0, 0.5 * (a6 or 1))
	love.graphics.rectangle("fill", a3, a4, a5, a5)

	local v1 = fn37(a1, a2)

	if not v1 then
		return
	end

	love.graphics.setColor(1, 1, 1, 1 * (a6 or 1))

	local imgW, imgH = v1:getDimensions()

	if imgW <= 0 or imgH <= 0 then
		return
	end

	local v2 = math.min(a5 / imgW, a5 / imgH)
	local v3

	if not (v2 >= 1) then
		v3 = v2
	else
		v3 = math.max(1, math.floor(v2))
	end

	local v4 = imgW * v3
	local v5 = imgH * v3
	local v6 = math.floor(a3 + (a5 - v4) * 0.5 + 0.5)
	local v7 = math.floor(a4 + (a5 - v5) * 0.5 + 0.5)

	love.graphics.draw(v1, v6, v7, 0, v3, v3)
end

local s18

local function fn41()
	if s18 ~= nil then
		return s18 or nil
	end

	local ok, res = pcall(love.graphics.newShader, "    vec4 effect(vec4 color, Image texture, vec2 texture_coords, vec2 screen_coords){\n      vec4 t = Texel(texture, texture_coords);\n      return vec4(color.rgb, t.a * color.a);\n    }\n  ")

	s18 = ok and res and res or false

	return s18 or nil
end

local s19

local function fn42()
	if s19 then
		return s19
	end

	local v1 = "    extern number u_time;     // seconds\n    extern number u_alpha;    // overlay opacity (0..1), masked by sprite alpha\n    extern vec2   u_dir;      // normalized drift direction in UV space\n    extern number u_cycle;    // seconds per full color cycle (3..5)\n    extern number u_scale;    // spatial scale of pattern\n    extern number u_grainScale; // grain density (screen-space)\n    extern number u_grainAmp; // grain strength (0..1)\n    extern number u_filmFreq; // thin-film interference frequency\n    extern number u_filmAmp;  // thin-film amplitude\n    extern number u_specular; // metallic/specular band strength\n    extern number u_fresnelPow; // fresnel shaping power (>=1)\n    extern vec4   u_frameUV;  // {minU, minV, sizeU, sizeV}; for full images use {0,0,1,1}\n    extern number u_colorGain; // overall color gain (1.0 = neutral)\n    extern number u_saturation; // color saturation multiplier (1.0 = neutral)\n    extern number u_mixBP;    // mix factor between wide and blue-purple palette (0..1)\n\n    vec3 palette(float x, vec3 a, vec3 b, vec3 c, vec3 d){\n      return a + b * cos(6.28318 * (c * x + d));\n    }\n    float hash(vec2 p){\n      return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);\n    }\n    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc){\n      vec4 base = Texel(tex, tc) * color; // includes source alpha\n      if (base.a <= 0.001) return vec4(0.0);\n      float alpha = clamp(u_alpha, 0.0, 1.0) * base.a;\n      if (alpha <= 0.0) return vec4(0.0);\n\n      vec2 dir = u_dir;\n      if (length(dir) < 0.001) dir = vec2(0.94, 0.34);\n      else dir = normalize(dir);\n      vec2 ortho = vec2(-dir.y, dir.x); \n      vec2 tcL = tc;\n      if (u_frameUV.z > 0.0 && u_frameUV.w > 0.0){\n        tcL = (tc - u_frameUV.xy) / u_frameUV.zw;\n        tcL = clamp(tcL, 0.0, 1.0);\n      }\n      float u = dot(tcL, dir) * u_scale + (u_time / max(u_cycle, 0.001));\n      float v = dot(tcL, ortho) * u_scale;\n      float grainLine = abs(sin(dot(tcL, ortho) * u_grainScale));\n      float grainNoise = hash(tcL * 97.0 + vec2(13.3,7.7));\n      float grain = mix(grainLine, grainNoise, 0.25);\n      float film = u_filmAmp * (0.5 + 0.5 * sin(6.28318 * (u * u_filmFreq + grainNoise * 0.15)));\n      float x = u + film;\n      vec3 colBP = palette(x,\n        vec3(0.55, 0.50, 0.58),\n        vec3(0.25, 0.20, 0.28),\n        vec3(1.00, 1.00, 1.00),\n        vec3(0.10, 0.43, 0.78)\n      );\n      vec3 colWide = palette(u, vec3(0.52), vec3(0.12), vec3(1.0), vec3(0.00, 0.33, 0.66));\n      vec3 foil = mix(colWide, colBP, clamp(u_mixBP, 0.0, 1.0));\n      float band = 0.5 + 0.5 * sin(6.28318 * (u * 0.05 + v * 0.03));\n      float fres = pow(0.5 + 0.5 * sin(6.28318 * v * 0.10), max(1.0, u_fresnelPow));\n      float spec = u_specular * band * (0.2 + 0.8 * fres) * 0.15;\n      float grainMul = 1.0 + u_grainAmp * (grain * 0.15 - 0.03);\n      vec3 outRGB = foil * grainMul + spec;\n      // Apply saturation boost and color gain (icon-sized legibility)\n      float Y = dot(outRGB, vec3(0.2126, 0.7152, 0.0722));\n      outRGB = mix(vec3(Y), outRGB, max(0.0, u_saturation));\n      outRGB *= max(0.0, u_colorGain);\n      return vec4(outRGB, alpha);\n    }\n  "

	s19 = love.graphics.newShader(v1)

	return s19
end

local s20

local function fn43()
	if s20 then
		return s20
	end

	local v1 = "    extern number u_time;     // seconds\n    extern number u_alpha;    // overlay opacity (0..1), masked by sprite alpha\n    extern vec2   u_dir;      // normalized drift direction in UV space\n    extern number u_cycle;    // seconds per full color cycle (3..5)\n    extern number u_scale;    // spatial scale of pattern\n    extern number u_grainScale; // grain density (screen-space)\n    extern number u_grainAmp; // grain strength (0..1)\n    extern number u_filmFreq; // thin-film interference frequency\n    extern number u_filmAmp;  // thin-film amplitude\n    extern number u_specular; // metallic/specular band strength\n    extern number u_fresnelPow; // fresnel shaping power (>=1)\n    extern vec4   u_frameUV;  // {minU, minV, sizeU, sizeV}; for full images use {0,0,1,1}\n    extern number u_colorGain; // overall color gain (1.0 = neutral)\n    extern number u_saturation; // color saturation multiplier (1.0 = neutral)\n    extern number u_mixBP;    // mix factor between wide and blue-purple palette (0..1)\n\n    vec3 palette(float x, vec3 a, vec3 b, vec3 c, vec3 d){\n      return a + b * cos(6.28318 * (c * x + d));\n    }\n    float hash(vec2 p){\n      return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);\n    }\n    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc){\n      // IMPORTANT: treat input as an ALPHA MASK (text canvas). Only alpha matters.\n      float maskA = Texel(tex, tc).a;\n      if (maskA <= 0.001) return vec4(0.0);\n      float alpha = clamp(u_alpha, 0.0, 1.0) * maskA;\n      if (alpha <= 0.0) return vec4(0.0);\n\n      vec2 dir = u_dir;\n      if (length(dir) < 0.001) dir = vec2(0.94, 0.34);\n      else dir = normalize(dir);\n      vec2 ortho = vec2(-dir.y, dir.x);\n      vec2 tcL = tc;\n      if (u_frameUV.z > 0.0 && u_frameUV.w > 0.0){\n        tcL = (tc - u_frameUV.xy) / u_frameUV.zw;\n        tcL = clamp(tcL, 0.0, 1.0);\n      }\n      float u = dot(tcL, dir) * u_scale + (u_time / max(u_cycle, 0.001));\n      float v = dot(tcL, ortho) * u_scale;\n      float grainLine = abs(sin(dot(tcL, ortho) * u_grainScale));\n      float grainNoise = hash(tcL * 97.0 + vec2(13.3,7.7));\n      float grain = mix(grainLine, grainNoise, 0.25);\n      float film = u_filmAmp * (0.5 + 0.5 * sin(6.28318 * (u * u_filmFreq + grainNoise * 0.15)));\n      float x = u + film;\n      vec3 colBP = palette(x,\n        vec3(0.55, 0.50, 0.58),\n        vec3(0.25, 0.20, 0.28),\n        vec3(1.00, 1.00, 1.00),\n        vec3(0.10, 0.43, 0.78)\n      );\n      vec3 colWide = palette(u, vec3(0.52), vec3(0.12), vec3(1.0), vec3(0.00, 0.33, 0.66));\n      vec3 foil = mix(colWide, colBP, clamp(u_mixBP, 0.0, 1.0));\n      float band = 0.5 + 0.5 * sin(6.28318 * (u * 0.05 + v * 0.03));\n      float fres = pow(0.5 + 0.5 * sin(6.28318 * v * 0.10), max(1.0, u_fresnelPow));\n      float spec = u_specular * band * (0.2 + 0.8 * fres) * 0.15;\n      float grainMul = 1.0 + u_grainAmp * (grain * 0.15 - 0.03);\n      vec3 outRGB = foil * grainMul + spec;\n      float Y = dot(outRGB, vec3(0.2126, 0.7152, 0.0722));\n      outRGB = mix(vec3(Y), outRGB, max(0.0, u_saturation));\n      outRGB *= max(0.0, u_colorGain);\n      // Premultiply to guarantee no color outside the mask.\n      return vec4(outRGB * alpha, alpha);\n    }\n  "

	s20 = love.graphics.newShader(v1)

	return s20
end

local s21
local s22

local function fn44()
	local v1, v2 = fn9("src/data/font/Galmuri9WS.fnt")
	local v3 = tostring(v2) .. "|" .. tostring(v1)

	if s22 ~= v3 then
		local v4 = fn6(v1, fn1() and s2 or nil)

		if v4 then
			fn8(v4, "src/data/font/Galmuri9WS.fnt", v1, v2)
		end

		s21 = v4 or nil
		s22 = v3
	end

	return s21
end

M.getNameFont = fn44

function M.reloadLanguageFonts()
	s10 = nil
	s11 = nil
	s21 = nil
	s22 = nil
end

local function fn45(unit)
	if not unit then
		return {
			1,
			1,
			1,
			1
		}
	end

	local grade = unit.grade or "normal"

	if grade == "special" then
		return {
			0.9411764705882353,
			0.30980392156862746,
			0.8470588235294118,
			1
		}
	end

	if grade == "advanced" then
		return {
			0.6,
			0.85,
			0.65,
			1
		}
	end

	if grade == "rare" then
		return {
			0.6,
			0.75,
			1,
			1
		}
	end

	if grade == "legendary" then
		return {
			0.9215686274509803,
			0.5725490196078431,
			0.16862745098039217,
			1
		}
	end

	return {
		1,
		1,
		1,
		1
	}
end

M._hit = M._hit or {
	active = false
}
M._modalHit = M._modalHit or {
	active = false
}
M._hudHit = M._hudHit or {
	active = false
}

function M.drawHudTab(self, a1, a2)
	if not self or not a1 then
		return
	end

	a2 = a2 or {}

	local scale = self.scale or 1
	local font2 = self.font

	if font2 then
		love.graphics.setFont(font2)
	end

	local v1 = Layout.compute(self)
	local v2 = self.virtual and self.virtual.W or v1 and v1.screen and v1.screen.W or 1280
	local v3 = self.virtual and self.virtual.H or v1 and v1.screen and v1.screen.H or 720
	local v4 = math.floor(200 * scale + 0.5)
	local v5 = math.floor(56 * scale + 0.5)
	local v6 = math.floor(4 * scale + 0.5)
	local v7 = math.floor(6 * scale + 0.5)
	local v8 = math.floor(4 * scale + 0.5)
	local v9 = math.floor(4 * scale + 0.5)
	local v10 = math.floor(22 * scale + 0.5)

	if v10 < 12 then
		v10 = 12
	end

	local v11 = fn5(font2, math.floor(12 * scale + 0.5))
	local v12 = math.max(1, v11)
	local v13 = math.max(1, math.floor(7 * scale + 0.5))
	local v14 = math.max(1, v11 + math.max(1, math.floor(5 * scale + 0.5)))
	local v15 = v4 - v7 * 3 - v10

	if v15 < 10 then
		v15 = 10
	end

	local v16 = fn28(font2, a1.desc or "", v15)
	local v17 = v8 + v12 + v13 + v16 * v14 + v9
	local v18 = math.floor(v10 + v8 + v9 + 0.5)
	local v19 = math.max(v5, v17, v18)
	local v20
	local v21

	if v1 and v1.right then
		v20 = math.floor(v1.right.x + (v1.right.w - v4) * 0.5 + 0.5)
		v21 = math.floor(v1.right.y - v19 - v6 + 0.5)
	else
		v20 = math.floor((v2 - v4) / 2 + 0.5)
		v21 = math.floor(2 * scale + 0.5)
	end

	local margin = self.margin or 0

	if v20 < margin then
		v20 = margin
	end

	if v20 + v4 > v2 - margin then
		v20 = v2 - margin - v4
	end

	if v21 < margin then
		v21 = margin
	end

	if v21 + v19 > v3 - margin then
		v21 = v3 - margin - v19
	end

	love.graphics.setColor(0.1, 0.1, 0.1, 0.92)
	love.graphics.rectangle("fill", v20, v21, v4, v19)
	love.graphics.setColor(0.45, 0.45, 0.45, 1)
	love.graphics.rectangle("line", v20 + 0.5, v21 + 0.5, v4 - 1, v19 - 1)

	local v22 = v20 + v7
	local v23 = v21 + math.floor((v19 - v10) / 2 + 0.5)

	fn40(M, a1.icon, v22, v23, v10, 1)

	local v24 = v22 + v10 + v7
	local v25 = v20 + v4 - v24 - v7

	if v25 < 10 then
		v25 = 10
	end

	local v26 = v21 + v8

	love.graphics.setColor(0.65, 1, 0.65, 1)
	M._printFitted(love.graphics.getFont(), Language.getImprintName(a1.id, a1.name or "New Imprint", _G.currentGameLang or "ko"), v24, v26, v25)
	love.graphics.setColor(0.9, 0.9, 0.9, 1)

	local v27 = v26 + v12 + v13

	fn26(font2, Language.getImprintDesc(a1.id, a1.level, a1.desc or "", _G.currentGameLang or "ko"), v24, v27, v25, v14, nil)
	love.graphics.setColor(1, 1, 1, 1)

	if not a2.showCancel then
		M._hudHit = {
			active = false
		}
	else
		local v28 = math.floor(26 * scale + 0.5)
		local v29 = math.floor(6 * scale + 0.5)
		local v30 = v20
		local v31 = v21 + v19 + v29
		local weight = v4
		local cancelLabel = a2.cancelLabel or Language.getText("imprint_absorb_cancel", _G.currentGameLang or "ko")

		if not (v31 + v28 <= v3 - margin) then
			M._hudHit = {
				active = false
			}
		else
			love.graphics.setColor(0.12, 0.12, 0.12, 0.94)
			love.graphics.rectangle("fill", v30, v31, weight, v28)
			love.graphics.setColor(0.55, 0.55, 0.55, 1)
			love.graphics.rectangle("line", v30 + 0.5, v31 + 0.5, weight - 1, v28 - 1)

			local v32 = fn4(font2, cancelLabel)
			local v33 = fn5(font2, math.floor(12 * scale + 0.5))
			local v34 = v30 + math.floor((weight - v32) * 0.5 + 0.5)
			local v35 = v31 + math.floor((v28 - v33) * 0.5 + 0.5)

			love.graphics.setColor(0.95, 0.95, 0.95, 1)
			love.graphics.print(cancelLabel, v34, v35)
			love.graphics.setColor(1, 1, 1, 1)

			M._hudHit = {
				active = true,
				cancelBtn = {
					kind = "cancel",
					x = v30,
					y = v31,
					w = weight,
					h = v28
				}
			}
		end
	end
end

function M.hudHitTest(a1, a2)
	local hudHit = M._hudHit

	if not hudHit or not hudHit.active then
		return nil
	end

	local cancelBtn = hudHit.cancelBtn

	if cancelBtn and a1 >= cancelBtn.x and a1 <= cancelBtn.x + cancelBtn.w and a2 >= cancelBtn.y and a2 <= cancelBtn.y + cancelBtn.h then
		return {
			kind = "cancel"
		}
	end

	return nil
end

function M.triggerCancel()
	s9.cancelBtnPressed = true
	s9.cancelBtnTimer = 0.15
	M._cancelTriggered = false
end

function M.triggerConvert()
	s9.convertBtnPressed = true
	s9.convertBtnTimer = 0.15
	M._convertTriggered = false
end

function M.triggerUpgrade(a1)
	s9.upgradeBtnPressed = true
	s9.upgradeBtnTimer = 0.15
	M._upgradeSlot = a1
	M._upgradeTriggered = false
end

function M.triggerConfirm(a1, a2)
	s9.confirmBtnPressed = true
	s9.confirmBtnTimer = 0.15
	M._confirmSlot = a1
	M._confirmAction = a2
	M._confirmTriggered = false
end

function M.triggerChange(a1)
	s9.changeBtnPressed = true
	s9.changeBtnTimer = 0.15
	M._changeSlot = a1
	M._changeTriggered = false
end

local function pointInRect(mx, my, rect)
	return rect and mx >= rect.x and mx <= rect.x + rect.w and my >= rect.y and my <= rect.y + rect.h
end

function M.hitTest(mx, my)
	local hit = M._hit

	if not hit or not hit.active then
		return nil
	end

	if hit.slots then
		for i, rect in ipairs(hit.slots) do
			if pointInRect(mx, my, rect) then
				return {
					kind = "slot",
					slot = rect.slot
				}
			end
		end
	end

	if pointInRect(mx, my, hit.replaceBtn) then
		return {
			kind = "mode",
			mode = "replace"
		}
	end

	if pointInRect(mx, my, hit.keepBtn) then
		return {
			kind = "mode",
			mode = "keep"
		}
	end

	return nil
end

function M.modalHitTest(mx, my)
	local modalHit = M._modalHit

	if not modalHit or not modalHit.active then
		return nil
	end

	if modalHit.buttons then
		for i, rect in ipairs(modalHit.buttons) do
			if pointInRect(mx, my, rect) then
				return {
					kind = rect.kind,
					slot = rect.slot
				}
			end
		end
	end

	if modalHit.arrows then
		for j, rect2 in ipairs(modalHit.arrows) do
			if pointInRect(mx, my, rect2) then
				return {
					kind = "arrow",
					slot = rect2.slot
				}
			end
		end
	end

	return nil
end

function M.padTargets(rng)
	local modalHit = M._modalHit

	if modalHit and modalHit.active then
		for i, button in ipairs(modalHit.buttons or {}) do
			rng({
				group = "modal",
				id = "imprint_" .. tostring(button.kind) .. "_" .. tostring(button.slot or i),
				x = button.x,
				y = button.y,
				w = button.w,
				h = button.h,
				order = i
			})
		end
	end

	local hudHit = M._hudHit
	local cancelBtn = hudHit and hudHit.active and hudHit.cancelBtn

	if cancelBtn then
		rng({
			order = 50,
			id = "imprint_cancel",
			group = "modal",
			x = cancelBtn.x,
			y = cancelBtn.y,
			w = cancelBtn.w,
			h = cancelBtn.h
		})
	end
end

function M.boardShortcut(a1, a2, a3)
	if a1 == "absorb" then
		local valType = type(a3) == "string" and a3:sub(1, 4) ~= "pad:" and a3 or nil

		require("src.game.combat").mass_absorb.press(a2, valType == nil, valType)

		return
	end

	for i, button in ipairs((M._modalHit or {}).buttons or {}) do
		if button.kind == "convert" and _G.Controller then
			_G.Controller.clickAt(button.x + button.w * 0.5, button.y + button.h * 0.5)

			return
		end
	end
end

function M.panelPadTargets(rng)
	local panelRect = M._panelRect
	local now = love.timer and love.timer.getTime and love.timer.getTime() or 0

	if not panelRect or not panelRect.drawnAt or not (now - panelRect.drawnAt <= 0.25) then
		return nil
	end

	if (panelRect.x or -1) < 0 then
		return nil
	end

	local function fn46(a1, rect4)
		if rect4 and rect4.x and rect4.y and rect4.w and rect4.h and rect4.w > 0 and rect4.h > 0 then
			rng({
				panel = true,
				group = "hud",
				id = a1,
				x = rect4.x,
				y = rect4.y,
				w = rect4.w,
				h = rect4.h
			})
		end
	end

	fn46("panel_faction", M._padFactionRect)
	fn46("panel_level", M._absorbLvRect)

	if M._absorbLockUnit then
		fn46("panel_lock", M._absorbLockRect)
	end

	for i, rect in ipairs(M._padSlotRects or {}) do
		fn46("panel_imprint" .. i, rect)
	end

	for j, rect2 in ipairs(M._padOptionRects or {}) do
		fn46("panel_option" .. j, rect2)
	end

	local skillFrameRect = M._skillFrameRect

	if skillFrameRect and skillFrameRect.drawnAt and now - skillFrameRect.drawnAt <= 0.25 then
		fn46("panel_skill", skillFrameRect)
	end

	local awakeningRuneRect = M._awakeningRuneRect

	if awakeningRuneRect and awakeningRuneRect.drawnAt and now - awakeningRuneRect.drawnAt <= 0.25 then
		for k, rect3 in ipairs(awakeningRuneRect.stones or {}) do
			fn46("panel_awakening" .. k, rect3)
		end
	end

	return panelRect
end

function M.absorbLvHitTest(a1, a2)
	local absorbLvRect = M._absorbLvRect

	if not absorbLvRect then
		return false
	end

	if a1 >= absorbLvRect.x and a1 <= absorbLvRect.x + absorbLvRect.w and a2 >= absorbLvRect.y and a2 <= absorbLvRect.y + absorbLvRect.h then
		return true
	end

	return false
end

function M.absorbLockHitTest(a1, a2)
	local absorbLockRect = M._absorbLockRect

	if not absorbLockRect or not M._absorbLockUnit then
		return nil
	end

	if a1 >= absorbLockRect.x and a1 <= absorbLockRect.x + absorbLockRect.w and a2 >= absorbLockRect.y and a2 <= absorbLockRect.y + absorbLockRect.h then
		return M._absorbLockUnit
	end

	return nil
end

function M.getAbsorbLvStats(unit)
	local absorbLV = math.max(1, math.floor(tonumber(unit and unit.absorbLV or 1) or 1))
	local v1 = Constants.evolution.getAbsorbLvMultipliers(absorbLV - 1, unit and unit.grade)

	return {
		atk = (v1.atk - 1) * 100,
		aspd = (v1.aspd - 1) * 100,
		hp = (v1.hp - 1) * 100
	}
end

function M.getAbsorbLvHoverText(unit)
	local absorbLvStats = M.getAbsorbLvStats(unit)

	return string.format(Language.getText("imprint_absorb_stat_fmt", _G.currentGameLang or "ko"), absorbLvStats.atk, absorbLvStats.aspd, absorbLvStats.hp)
end

function M.drawModal(self, a1)
	if not self or not a1 or not a1.active or not a1.absorber or not a1.pending then
		M._modalHit = {
			active = false
		}

		return
	end

	local scale = self.scale or 1
	local font2 = self.font

	if font2 then
		love.graphics.setFont(font2)
	end

	local v1 = Layout.compute(self)
	local v2 = self.virtual and self.virtual.W or v1 and v1.screen and v1.screen.W or 1280
	local v3 = self.virtual and self.virtual.H or v1 and v1.screen and v1.screen.H or 720
	local v4 = math.floor(520 * scale + 0.5)
	local v5 = math.floor(190 * scale + 0.5)
	local v6 = math.floor((v2 - v4) / 2 + 0.5)
	local v7 = v1 and v1.right and v1.right.y or math.floor(40 * scale + 0.5)
	local margin = math.floor(math.max((self.margin or 0) + 6 * scale, v7 - math.floor(26 * scale + 0.5)) + 0.5)

	if margin + v5 > v3 - (self.margin or 0) then
		margin = math.max(self.margin or 0, v3 - (self.margin or 0) - v5)
	end

	local v8 = fn36(M)

	if not v8 then
		love.graphics.setColor(0.08, 0.08, 0.08, 0.96)
		love.graphics.rectangle("fill", v6, margin, v4, v5)
		love.graphics.setColor(0.55, 0.55, 0.55, 1)
		love.graphics.rectangle("line", v6 + 0.5, margin + 0.5, v4 - 1, v5 - 1)
	else
		love.graphics.setColor(1, 1, 1, 1)
		love.graphics.draw(v8, 0, 0)
	end

	local v9 = math.floor(10 * scale + 0.5)
	local v10 = v6 + v9
	local v11 = margin + v9
	local v12 = v4 - v9 * 2
	local v13 = v5 - v9 * 2
	local v14 = math.floor(v12 * 0.62 + 0.5)
	local v15 = v12 - v14 - math.floor(10 * scale + 0.5)
	local v16 = v10
	local v17 = v16 + v14 + math.floor(10 * scale + 0.5)
	local maxSlots = math.max(1, math.min(5, math.floor(tonumber(a1.maxSlots or 1) or 1)))
	local imprints = a1.absorber.imprints or {}
	local v18 = math.floor(4 * scale + 0.5)
	local v19 = math.floor((v13 - v18 * (maxSlots - 1)) / maxSlots)

	if v19 < math.floor(24 * scale + 0.5) then
		v19 = math.floor(24 * scale + 0.5)
	end

	local v20 = fn5(font2, math.floor(12 * scale + 0.5))
	local v21 = math.max(1, v20)
	local v22 = math.max(1, math.floor(7 * scale + 0.5))
	local v23 = math.max(1, v20 + math.max(1, math.floor(5 * scale + 0.5)))
	local v24 = math.floor(20 * scale + 0.5)

	if v24 < 12 then
		v24 = 12
	end

	local weight = math.floor(18 * scale + 0.5)

	if weight < 14 then
		weight = 14
	end

	local v25 = math.floor(18 * scale + 0.5)

	if v25 < 14 then
		v25 = 14
	end

	M._modalHit = {
		active = true,
		arrows = {}
	}

	for i = 1, maxSlots do
		local v26 = v11 + (i - 1) * (v19 + v18)

		love.graphics.setColor(0.14, 0.14, 0.14, 1)
		love.graphics.rectangle("fill", v16, v26, v14, v19)
		love.graphics.setColor(0.25, 0.25, 0.25, 1)
		love.graphics.rectangle("line", v16 + 0.5, v26 + 0.5, v14 - 1, v19 - 1)

		local imprint = imprints[i]
		local v27 = v16 + math.floor(4 * scale + 0.5)
		local v28 = v26 + math.floor(4 * scale + 0.5)

		fn40(M, imprint and imprint.icon, v27, v28, math.min(v24, v19 - math.floor(8 * scale + 0.5)), 1)

		local v29 = v27 + v24 + math.floor(6 * scale + 0.5)
		local v30 = math.floor(6 * scale + 0.5)
		local v31 = v16 + v14 - v30 - weight
		local v32 = v26 + math.floor((v19 - v25) / 2 + 0.5)

		table.insert(M._modalHit.arrows, {
			x = v31,
			y = v32,
			w = weight,
			h = v25,
			slot = i
		})
		love.graphics.setColor(0.1, 0.1, 0.1, 1)
		love.graphics.rectangle("fill", v31, v32, weight, v25)
		love.graphics.setColor(0.55, 0.55, 0.55, 1)
		love.graphics.rectangle("line", v31 + 0.5, v32 + 0.5, weight - 1, v25 - 1)
		love.graphics.setColor(0.9, 0.9, 0.9, 1)
		love.graphics.printf(">", v31, v32 + math.floor((v25 - v20) / 2 + 0.5), weight, "center")

		local v33 = v31 - math.floor(6 * scale + 0.5) - v29

		if v33 < 10 then
			v33 = 10
		end

		local v34 = v26 + math.floor(3 * scale + 0.5)

		if not imprint then
			love.graphics.setColor(0.6, 0.6, 0.6, 1)
			love.graphics.print(Language.getText("imprint_empty_slot", _G.currentGameLang or "ko"), v29, v34)
		else
			love.graphics.setColor(1, 0.9, 0.5, 1)

			local imprintName = Language.getImprintName(imprint.id, imprint.name or "Unknown", _G.currentGameLang or "ko") .. " " .. fn23(imprint.level or 1)

			M._printFitted(love.graphics.getFont(), imprintName, v29, v34, v33)
			love.graphics.setColor(0.9, 0.9, 0.9, 1)

			local v35 = v34 + v21 + v22
			local v36 = v26 + v19 - v35 - math.floor(3 * scale + 0.5)
			local v37 = fn27(v36, v23)

			fn26(font2, Language.getImprintDesc(imprint.id, imprint.level, imprint.desc or "", _G.currentGameLang or "ko"), v29, v35, v33, v23, v37)
		end
	end

	love.graphics.setColor(0.14, 0.14, 0.14, 1)
	love.graphics.rectangle("fill", v17, v11, v15, v13)
	love.graphics.setColor(0.25, 0.25, 0.25, 1)
	love.graphics.rectangle("line", v17 + 0.5, v11 + 0.5, v15 - 1, v13 - 1)

	local pending = a1.pending
	local v38 = v17 + math.floor(6 * scale + 0.5)
	local v39 = v11 + math.floor(6 * scale + 0.5)
	local v40 = math.floor(28 * scale + 0.5)

	if v40 < 14 then
		v40 = 14
	end

	fn40(M, pending and pending.icon, v38, v39, v40, 1)

	local v41 = v38 + v40 + math.floor(8 * scale + 0.5)
	local v42 = v17 + v15 - v41 - math.floor(6 * scale + 0.5)

	if v42 < 10 then
		v42 = 10
	end

	local v43 = v11 + math.floor(6 * scale + 0.5)

	love.graphics.setColor(0.65, 1, 0.65, 1)

	local imprintName2 = Language.getImprintName(pending.id, pending.name or "New Imprint", _G.currentGameLang or "ko") .. " " .. fn23(pending.level or 1)

	M._printFitted(love.graphics.getFont(), imprintName2, v41, v43, v42)
	love.graphics.setColor(0.9, 0.9, 0.9, 1)

	local v44 = v43 + v21 + v22
	local v45 = v11 + v13 - v44 - math.floor(6 * scale + 0.5)
	local v46 = fn27(v45, v23)

	fn26(font2, Language.getImprintDesc(pending.id, pending.level, pending.desc or "", _G.currentGameLang or "ko"), v41, v44, v42, v23, v46)
end

function M.notifyAbsorb(a1, a2)
	if not a1 then
		return
	end

	s9.lastUnit = a1
	s9.holdTimer = 1.3

	if a2 then
		s9.blinkUnit = a1
		s9.blinkSlot = a2
		s9.blinkTimer = 1
		s9.impactScales[a2] = 1
		s9.floatOffsets[a2] = -8
	end
end

function M.isHoldActive()
	return (s9.holdTimer or 0) > 0
end

function M.cancelHold()
	s9.holdTimer = 0
	s9.blinkTimer = 0
	s9.blinkSlot = nil
	s9.blinkUnit = nil

	for i = 1, 5 do
		s9.impactScales[i] = 0
		s9.floatOffsets[i] = 0
	end
end

function M.hidePanelImmediately()
	s9.x = nil
	s9.v = 0
	s9.lastUnit = nil
	s9.holdTimer = 0
	s9.blinkTimer = 0
	s9.blinkSlot = nil
	s9.blinkUnit = nil
	s9.previewImprint = nil
	s9.lastPreviewImprint = nil
	s9.previewAlpha = 0

	for i = 1, 5 do
		s9.impactScales[i] = 0
		s9.floatOffsets[i] = 0
	end

	M._panelRect = nil
	M._hit = {
		active = false
	}
	M._hoveredSlot = nil
	M._hoveredAbsorbIcon = nil
	M._awakeningRuneRect = nil
	ui._awakeningPanelRect = nil
	ui._awakeningInfo = nil
	M._hoveredFaction = nil
	M._hoveredRandomOption = nil
	M._hoveredSkill = nil
	M._absorbLockRect = nil
	M._absorbLockUnit = nil
	M._absorbLockDisplayUnit = nil
end

function M.showBattlefieldPreview(a1)
	if a1 then
		fn34(a1)
	end

	s9.previewImprint = a1
end

function M.hideBattlefieldPreview()
	s9.previewImprint = nil
end

function M.drawBattlefieldPreview(self, a1, a2, a3, a4)
	s9.convertHovering = false

	local v1 = Layout.compute(self)
	local right = v1 and v1.right

	if not right then
		return
	end

	local scale = self.scale or 1
	local v2 = right.y + math.floor(10 * scale + 0.5)
	local v3 = right.y - math.floor(80 * scale + 0.5)

	if s9.previewImprint then
		if s9.previewAlpha <= 0 or not s9.lastPreviewImprint then
			s9.previewY = v3
			s9.lastPreviewImprint = s9.previewImprint
		elseif s9.lastPreviewImprint.id ~= s9.previewImprint.id then
			s9.lastPreviewImprint = s9.previewImprint
		end

		s9.previewY = s9.previewY + (v2 - s9.previewY) * math.min(1, a1 * 12)
		s9.previewAlpha = math.min(1, s9.previewAlpha + a1 * 8)
	else
		s9.previewY = s9.previewY + (v3 - s9.previewY) * math.min(1, a1 * 10)
		s9.previewAlpha = math.max(0, s9.previewAlpha - a1 * 10)
	end

	if s9.previewAlpha <= 0 and not s9.previewImprint then
		s9.lastPreviewImprint = nil
		s9.previewScale = 1

		return
	end

	local lastPreviewImprint = s9.lastPreviewImprint

	if not lastPreviewImprint then
		return
	end

	local slotBgImage = M._slotBgImage
	local v4 = slotBgImage and slotBgImage:getWidth() or 160
	local v5 = slotBgImage and slotBgImage:getHeight() or 40
	local v6 = v4

	if self.imprintPanel and self.imprintPanel.slotW then
		v6 = math.floor(self.imprintPanel.slotW * scale + 0.5)
	end

	local v7 = right.x + (right.w - v6) / 2
	local v8 = 0
	local v9 = 0

	if self.imprintPanel and self.imprintPanel.preview then
		v8 = tonumber(self.imprintPanel.preview.offsetX or 0) * scale
		v9 = tonumber(self.imprintPanel.preview.offsetY or 0) * scale
	end

	local v10 = v7 + v8
	local previewY = math.floor(s9.previewY + v9 + 0.5)

	M._hoveredSlot = M._hoveredSlot or nil

	local v11 = 0
	local v12 = 0

	if self.imprintPanel and self.imprintPanel.slotBg then
		v11 = tonumber(self.imprintPanel.slotBg.offsetX or 0)
		v12 = tonumber(self.imprintPanel.slotBg.offsetY or 0)
	end

	local v13 = false

	if s9.previewImprint and s9.previewAlpha > 0.5 then
		local v14 = v10 + v11
		local v15 = previewY + v12

		if v14 <= a3 and a3 <= v14 + v4 and v15 <= a4 and a4 <= v15 + v5 then
			v13 = true
		end
	end

	local v16 = v13 and 1.15 or 1

	s9.previewScale = s9.previewScale + (v16 - s9.previewScale) * math.min(1, a1 * 12)

	local previewScale = s9.previewScale

	if v13 then
		local v17 = v16
		local v18 = v10 + v11 + v4 / 2
		local v19 = previewY + v12 + v5 / 2
		local slotTrimmedOffsetX = M._slotTrimmedOffsetX or 0
		local slotTrimmedW = M._slotTrimmedW or v4
		local v20 = v10 + v11 + slotTrimmedOffsetX
		local v21 = previewY + v12
		local v22 = v18 + (v20 - v18) * v17
		local v23 = v19 + (v21 - v19) * v17

		M._hoveredSlot = {
			index = -1,
			imprint = lastPreviewImprint,
			x = v22,
			y = v23,
			w = slotTrimmedW * v17,
			h = v5 * v17,
			scale = previewScale,
			tooltipScale = v17
		}
	end

	local v24 = v10 + v11 + v4 / 2
	local v25 = previewY + v12 + v5 / 2

	if M._gainBgImage then
		local gainBgImage = M._gainBgImage
		local imgW, imgH = gainBgImage:getDimensions()
		local v26 = 0
		local v27 = -10

		if self.imprintPanel and self.imprintPanel.preview and self.imprintPanel.preview.gainBg then
			v26 = tonumber(self.imprintPanel.preview.gainBg.offsetX or 0)
			v27 = tonumber(self.imprintPanel.preview.gainBg.offsetY or -10)
		end

		local v28 = math.floor(v24 - imgW / 2 + v26 + 0.5)
		local v29 = math.floor(v25 - imgH / 2 + v27 + 0.5)
		local gainLabel = self.imprintPanel and self.imprintPanel.preview and self.imprintPanel.preview.gainLabel
		local text = gainLabel and gainLabel.text or Language.getText("imprint_gained_label", _G.currentGameLang or "ko")
		local font2 = fn15() or self.font
		local v30 = font2 and fn4(font2, text) or 0
		local GAIN_TAB_INNER_W = math.max(0, math.ceil(v30 + 16 - M.GAIN_TAB_INNER_W))
		local GAIN_TAB_MAX_EXTRA = math.min(GAIN_TAB_INNER_W, M.GAIN_TAB_MAX_EXTRA)

		love.graphics.setColor(1, 1, 1, s9.previewAlpha)
		M._drawGainPlate(gainBgImage, v28, v29, GAIN_TAB_MAX_EXTRA)

		if font2 then
			local prevFont = love.graphics.getFont()

			love.graphics.setFont(font2)

			local GAIN_TAB_INNER_W2 = math.min(v30, M.GAIN_TAB_INNER_W + GAIN_TAB_MAX_EXTRA - 16) - GAIN_TAB_MAX_EXTRA
			local v31 = -42
			local v32 = 5

			if gainLabel then
				v31 = tonumber(gainLabel.offsetX or -42)
				v32 = tonumber(gainLabel.offsetY or 5)
			end

			local v33 = math.floor(v24 - GAIN_TAB_INNER_W2 / 2 + v31 + 0.5)
			local v34 = v29 + math.floor(v32 + 0.5)

			love.graphics.setColor(1, 0.95, 0.8, s9.previewAlpha)

			local GAIN_TAB_INNER_W3 = math.min(v30, M.GAIN_TAB_INNER_W + GAIN_TAB_MAX_EXTRA - 16)
			local TextFit = require("src.ui.widgets").text_fit

			TextFit.draw(TextFit.fit(text, GAIN_TAB_INNER_W3, font2, {}), v33, v34, GAIN_TAB_INNER_W3, font2:getHeight(), {
				key = "imprint_gain:" .. text
			})
			love.graphics.setFont(prevFont)
		end
	end

	love.graphics.push()
	love.graphics.translate(v24, v25)
	love.graphics.scale(previewScale, previewScale)
	love.graphics.translate(-v24, -v25)

	if lastPreviewImprint.icon then
		local v35 = fn37(M, lastPreviewImprint.icon)

		if v35 then
			local imgW2, imgH2 = v35:getDimensions()
			local v36 = 4
			local v37 = 0

			if self.imprintPanel and self.imprintPanel.iconOffset then
				v36 = tonumber(self.imprintPanel.iconOffset.x) or 4
				v37 = tonumber(self.imprintPanel.iconOffset.y) or 0
			end

			love.graphics.setColor(1, 1, 1, s9.previewAlpha)
			love.graphics.draw(v35, v10 + math.floor(v36 * scale + 0.5), previewY + math.floor((v5 - imgH2) / 2) + math.floor(v37 * scale + 0.5))
		end
	end

	if slotBgImage then
		local rarity = lastPreviewImprint and tostring(lastPreviewImprint.rarity or ""):lower()
		local v38 = rarity == "special"
		local v39 = rarity == "advanced"
		local v40 = rarity == "rare" or rarity == "r"
		local v41 = rarity == "legendary" or rarity == "legend" or rarity == "l"
		local v42 = rarity == "prism" or rarity == "p"
		local v43 = v38 and fn16()
		local v44 = v39 and fn17()
		local v45 = v40 and fn18()
		local v46 = v41 and fn19()
		local v47 = v42 and fn20()
		local v48 = v43 or v44 or v45 or v46 or v47

		if v48 then
			if v42 and v48:hasUniform("u_time") then
				local v49 = v48

				local function fn46(a5, a6)
					if v49:hasUniform(a5) then
						v49:send(a5, a6)
					end
				end

				fn46("u_time", love.timer.getTime() % 10000)
				fn46("u_uiBase", {
					0.24313725490196078,
					0.20784313725490197,
					0.27450980392156865
				})
				fn46("u_dir", {
					1,
					0.4
				})
				fn46("u_cycle", 4)
				fn46("u_scale", 2)
				fn46("u_grainScale", 3)
				fn46("u_grainAmp", 0.2)
				fn46("u_filmFreq", 2)
				fn46("u_filmAmp", 0.25)
				fn46("u_specular", 0.5)
				fn46("u_fresnelPow", 2.5)
				fn46("u_colorGain", 1.8)
				fn46("u_saturation", 1.5)
				fn46("u_mixBP", 0.32)
			end

			love.graphics.setShader(v48)
		end

		love.graphics.setColor(1, 1, 1, s9.previewAlpha)
		love.graphics.draw(slotBgImage, v10 + v11, previewY + v12, 0, 1, 1)

		if v48 then
			love.graphics.setShader()
		end
	end

	local v50 = fn15()
	local prevFont2 = love.graphics.getFont()

	if v50 then
		love.graphics.setFont(v50)
	end

	local v51 = fn5(v50 or self and self.font, 12)
	local v52 = 32

	if lastPreviewImprint.icon then
		local v53 = fn37(M, lastPreviewImprint.icon)

		if v53 then
			v52 = v53:getWidth()
		end
	end

	local v54 = 8
	local v55 = 3
	local v56 = 8
	local v57 = 4

	if self.imprintPanel then
		if self.imprintPanel.imprintName then
			v54 = tonumber(self.imprintPanel.imprintName.offsetX) or 8
			v55 = tonumber(self.imprintPanel.imprintName.offsetY) or 3
		end

		if self.imprintPanel.imprintDesc then
			v56 = tonumber(self.imprintPanel.imprintDesc.offsetX) or 8
			v57 = tonumber(self.imprintPanel.imprintDesc.gapY) or 4
		end
	end

	local v58 = v10 + v52 + math.floor(v54 * scale + 0.5)
	local v59 = previewY + math.floor(v55 * scale + 0.5)

	love.graphics.setColor(1, 0.9, 0.5, s9.previewAlpha)

	local imprintName = Language.getImprintName(lastPreviewImprint.id, lastPreviewImprint.name or "Unknown Imprint", _G.currentGameLang or "ko") .. " " .. fn23(lastPreviewImprint.level or 1)

	M._printFitted(v50 or self.font, imprintName, v58, v59, v10 + v6 - v58 - math.floor(8 * scale + 0.5))

	local v60 = v10 + v52 + math.floor(v56 * scale + 0.5)
	local v61 = v59 + v51 + math.floor(v57 * scale + 0.5)
	local v62 = v10 + v6 - v60 - math.floor(4 * scale + 0.5)

	if v62 < 10 then
		v62 = 10
	end

	local v63 = math.max(1, v51 + math.max(1, math.floor(5 * scale + 0.5)))
	local v64 = previewY + v5 - v61 - math.floor(3 * scale + 0.5)
	local v65 = fn27(v64, v63)

	love.graphics.setColor(0.9, 0.9, 0.9, s9.previewAlpha)

	local shortIconImage = M.getShortIconImage(M, lastPreviewImprint.id)
	local v66 = v60

	if shortIconImage then
		local imgW3, imgH3 = shortIconImage:getDimensions()
		local v67 = v60
		local v68 = v61 + math.floor((v63 - imgH3) / 2)

		love.graphics.setColor(1, 1, 1, s9.previewAlpha)
		love.graphics.draw(shortIconImage, v67, v68)

		v66 = v66 + imgW3 + math.floor(2 * scale + 0.5)
	end

	love.graphics.setColor(0.9, 0.9, 0.9, s9.previewAlpha)
	fn26(v50 or self.font, Language.getImprintShortDesc(lastPreviewImprint.id, lastPreviewImprint.shortDesc or "", _G.currentGameLang or "ko"), v66, v61, v62 - (v66 - v60), v63, v65)

	if v50 then
		love.graphics.setFont(prevFont2)
	end

	love.graphics.pop()

	if not a2 or not (s9.previewAlpha > 0.5) then
		M._hudHit = {
			active = false
		}
		s9.cancelBtnScale = 1
		s9.cancelBtnPressed = false
		s9.cancelBtnTimer = 0
		s9.convertBtnScale = 1
		s9.convertBtnPressed = false
		s9.convertBtnTimer = 0
		s9.absorbAllBtnScale = 1

		if not a2 then
			M._cancelTriggered = false
			M._convertTriggered = false
			M._absorbAllTriggered = false
		end
	else
		local cancelBtnImage = M._cancelBtnImage
		local weight = v6
		local v69 = math.floor(26 * scale + 0.5)

		if cancelBtnImage then
			weight, v69 = cancelBtnImage:getDimensions()
		end

		local v70 = math.floor(6 * scale + 0.5)
		local previewConvertInfo = a2 and M._previewConvertInfo or nil
		local v71 = (previewConvertInfo and previewConvertInfo.label) ~= nil
		local v72 = 0

		if v71 and self.imprintPanel and self.imprintPanel.preview and self.imprintPanel.preview.cancelBtnWhenConvert then
			v72 = tonumber(self.imprintPanel.preview.cancelBtnWhenConvert.extraDown or 0) * scale
		elseif v71 then
			v72 = math.floor(8 * scale + 0.5)
		end

		local v73 = 0
		local v74 = 0

		if self.imprintPanel and self.imprintPanel.preview and self.imprintPanel.preview.cancelBtn then
			v73 = tonumber(self.imprintPanel.preview.cancelBtn.offsetX or 0) * scale
			v74 = tonumber(self.imprintPanel.preview.cancelBtn.offsetY or 0) * scale
		end

		local v75 = v10 + (v6 - weight) / 2 + v73
		local v76 = previewY + v5 + v70 + v74
		local v77 = v76 + v72
		local v78
		local v79 = false

		if v71 then
			local v80 = 0
			local v81 = 0

			if self.imprintPanel and self.imprintPanel.preview and self.imprintPanel.preview.convertBtn then
				v80 = tonumber(self.imprintPanel.preview.convertBtn.offsetX or 0) * scale
				v81 = tonumber(self.imprintPanel.preview.convertBtn.offsetY or 0) * scale
			end

			local v82 = v75 + v80
			local v83 = v76 - (v69 + v70) + v81

			v78 = {
				kind = "convert",
				x = v82,
				y = v83,
				w = weight,
				h = v69
			}

			if v82 <= a3 and a3 <= v82 + weight and v83 <= a4 and a4 <= v83 + v69 then
				v79 = true
				s9.convertHovering = true
			end

			local v84 = 1

			if s9.convertBtnPressed then
				v84 = 0.9
			elseif v79 then
				v84 = 1.08
			end

			s9.convertBtnScale = s9.convertBtnScale + (v84 - s9.convertBtnScale) * math.min(1, a1 * 15)

			local convertBtnScale = s9.convertBtnScale

			love.graphics.push()

			local v85 = v82 + weight / 2
			local v86 = v83 + v69 / 2

			love.graphics.translate(v85, v86)
			love.graphics.scale(convertBtnScale, convertBtnScale)
			love.graphics.translate(-v85, -v86)
			love.graphics.setColor(1, 1, 1, s9.previewAlpha)

			local v87 = fn21()
			local prevShader = love.graphics.getShader()

			if v87 then
				love.graphics.setShader(v87)
			end

			if not cancelBtnImage then
				love.graphics.setColor(0.12, 0.12, 0.12, 0.94 * s9.previewAlpha)
				love.graphics.rectangle("fill", v82, v83, weight, v69)
				love.graphics.setColor(0.55, 0.55, 0.55, s9.previewAlpha)
				love.graphics.rectangle("line", v82 + 0.5, v83 + 0.5, weight - 1, v69 - 1)
			else
				love.graphics.draw(cancelBtnImage, v82, v83)
			end

			if v87 then
				love.graphics.setShader(prevShader)
			end

			local label2 = tostring(previewConvertInfo.label)
			local v88 = fn15() or self.font
			local v89 = 0
			local v90 = 0

			if self.imprintPanel and self.imprintPanel.preview and self.imprintPanel.preview.convertLabel then
				v89 = tonumber(self.imprintPanel.preview.convertLabel.offsetX or 0) * scale
				v90 = tonumber(self.imprintPanel.preview.convertLabel.offsetY or 0) * scale
			end

			if v88 then
				local prevFont3 = love.graphics.getFont()

				love.graphics.setFont(v88)

				local height = v88:getHeight()
				local v91 = M._buttonTextW(cancelBtnImage, weight)
				local TextFit2 = require("src.ui.widgets").text_fit
				local v92 = math.floor(v82 + weight / 2 - v91 / 2 + v89 + 0.5)
				local v93 = math.floor(v83 + (v69 - height) / 2 + v90 + 0.5)

				love.graphics.setColor(1, 0.95, 0.8, s9.previewAlpha)
				TextFit2.draw(TextFit2.fit(label2, v91, v88, {}), v92, v93, v91, height, {
					align = "center",
					key = "imprint_convert"
				})
				love.graphics.setFont(prevFont3)
			end

			love.graphics.pop()

			if cancelBtnImage and _G.Controller then
				_G.Controller.badge("spin", cancelBtnImage, v85 - (v85 - v82) * convertBtnScale, v86 - (v86 - v83) * convertBtnScale, convertBtnScale, convertBtnScale, {
					ctx = "modal"
				})
			end
		else
			s9.convertBtnScale = 1
			s9.convertBtnPressed = false
			s9.convertBtnTimer = 0
		end

		local v94 = false

		if v75 <= a3 and a3 <= v75 + weight and v77 <= a4 and a4 <= v77 + v69 then
			v94 = true
		end

		local v95 = 1

		if s9.cancelBtnPressed then
			v95 = 0.9
		elseif v94 then
			v95 = 1.08
		end

		s9.cancelBtnScale = s9.cancelBtnScale + (v95 - s9.cancelBtnScale) * math.min(1, a1 * 15)

		local cancelBtnScale = s9.cancelBtnScale

		love.graphics.push()

		local v96 = v75 + weight / 2
		local v97 = v77 + v69 / 2

		love.graphics.translate(v96, v97)
		love.graphics.scale(cancelBtnScale, cancelBtnScale)
		love.graphics.translate(-v96, -v97)
		love.graphics.setColor(1, 1, 1, s9.previewAlpha)

		if cancelBtnImage then
			love.graphics.draw(cancelBtnImage, v75, v77)
		else
			love.graphics.setColor(0.12, 0.12, 0.12, 0.94 * s9.previewAlpha)
			love.graphics.rectangle("fill", v75, v77, weight, v69)
			love.graphics.setColor(0.55, 0.55, 0.55, s9.previewAlpha)
			love.graphics.rectangle("line", v75 + 0.5, v77 + 0.5, weight - 1, v69 - 1)

			local text2 = Language.getText("imprint_absorb_cancel", _G.currentGameLang or "ko")
			local font3 = self.font
			local v98 = fn4(font3, text2)
			local v99 = fn5(font3, math.floor(12 * scale + 0.5))
			local v100 = v75 + math.floor((weight - v98) * 0.5 + 0.5)
			local v101 = v77 + math.floor((v69 - v99) * 0.5 + 0.5)

			love.graphics.setColor(0.95, 0.95, 0.95, s9.previewAlpha)

			local prevFont4 = love.graphics.getFont()

			if font3 then
				love.graphics.setFont(font3)
			end

			love.graphics.print(text2, v100, v101)
			love.graphics.setFont(prevFont4)
		end

		local cancelLabel = self.imprintPanel and self.imprintPanel.preview and self.imprintPanel.preview.cancelLabel
		local text3 = cancelLabel and cancelLabel.text or Language.getText("imprint_absorb_cancel", _G.currentGameLang or "ko")
		local v102 = fn15() or self.font

		if v102 then
			local prevFont5 = love.graphics.getFont()

			love.graphics.setFont(v102)

			local v103 = 0
			local v104 = -12

			if cancelLabel then
				v103 = tonumber(cancelLabel.offsetX or 0) * scale
				v104 = tonumber(cancelLabel.offsetY or -12) * scale
			end

			local v105 = M._buttonTextW(cancelBtnImage, weight)
			local TextFit3 = require("src.ui.widgets").text_fit
			local v106 = math.floor(v75 + weight / 2 - v105 / 2 + v103 + 0.5)
			local v107 = math.floor(v77 + v104 + 0.5)

			love.graphics.setColor(1, 0.95, 0.8, s9.previewAlpha)
			TextFit3.draw(TextFit3.fit(text3, v105, v102, {}), v106, v107, v105, v102:getHeight(), {
				align = "center",
				key = "imprint_absorb_cancel"
			})
			love.graphics.setFont(prevFont5)
		end

		love.graphics.pop()

		if cancelBtnImage and _G.Controller then
			_G.Controller.badge("back", cancelBtnImage, v96 - (v96 - v75) * cancelBtnScale, v97 - (v97 - v77) * cancelBtnScale, cancelBtnScale, cancelBtnScale, {
				ctx = "modal"
			})
		end

		love.graphics.setColor(1, 1, 1, 1)

		M._hudHit = {
			active = true,
			cancelBtn = {
				kind = "cancel",
				x = v75,
				y = v77,
				w = weight,
				h = v69
			}
		}

		if v78 then
			M._modalHit = M._modalHit or {
				active = true,
				buttons = {},
				arrows = {}
			}
			M._modalHit.active = true
			M._modalHit.buttons = M._modalHit.buttons or {}

			table.insert(M._modalHit.buttons, v78)
		end

		local gBattlefield = rawget(_G, "battlefield")
		local massAbsorbCount = require("src.game.combat").mass_absorb.count(gBattlefield)

		if not (massAbsorbCount > 0) or not cancelBtnImage then
			s9.absorbAllBtnScale = 1
		else
			local v108 = gBattlefield._absorbHold ~= nil
			local preview = self.imprintPanel and self.imprintPanel.preview
			local v109 = preview and preview.cancelBtnWhenConvert and tonumber(preview.cancelBtnWhenConvert.extraDown or 0) * scale or math.floor(8 * scale + 0.5)
			local v110 = preview and preview.convertBtn and tonumber(preview.convertBtn.offsetY or 0) * scale or 0
			local v111 = v75
			local v112 = v77 + v109 + v69 + v70 - v110
			local v113 = {
				kind = "absorbAll",
				x = v111,
				y = v112,
				w = weight,
				h = v69
			}

			M._absorbAllRect = v113

			local v114 = v111 <= a3 and a3 <= v111 + weight and v112 <= a4 and a4 <= v112 + v69
			local v115 = v108 and 0.9 or v114 and 1.08 or 1

			s9.absorbAllBtnScale = (s9.absorbAllBtnScale or 1) + (v115 - (s9.absorbAllBtnScale or 1)) * math.min(1, a1 * 15)

			local absorbAllShader = M._absorbAllShader

			if absorbAllShader == nil then
				local ok, res = pcall(love.graphics.newShader, "            extern vec3 u_old1; extern vec3 u_new1;\n            extern vec3 u_old2; extern vec3 u_new2;\n            vec4 effect(vec4 color, Image texture, vec2 texture_coords, vec2 screen_coords) {\n                vec4 texColor = Texel(texture, texture_coords);\n                vec3 rgb = texColor.rgb;\n                if (distance(rgb, u_old1) < 0.05) { rgb = u_new1; }\n                else if (distance(rgb, u_old2) < 0.05) { rgb = u_new2; }\n                return vec4(rgb, texColor.a) * color;\n            }\n          ")

				absorbAllShader = ok and res or false
				M._absorbAllShader = absorbAllShader
			end

			love.graphics.push()

			local v116 = v111 + weight / 2
			local v117 = v112 + v69 / 2

			love.graphics.translate(v116, v117)
			love.graphics.scale(s9.absorbAllBtnScale, s9.absorbAllBtnScale)
			love.graphics.translate(-v116, -v117)

			local prevShader2 = love.graphics.getShader()

			if absorbAllShader then
				absorbAllShader:send("u_old1", {
					0.5411764705882353,
					0.35294117647058826,
					0.41568627450980394
				})
				absorbAllShader:send("u_old2", {
					0.30980392156862746,
					0.20392156862745098,
					0.23921568627450981
				})
				absorbAllShader:send("u_new1", v108 and {
					0.6392156862745098,
					0.5176470588235295,
					0.24705882352941178
				} or {
					0.43529411764705883,
					0.37254901960784315,
					0.5764705882352941
				})
				absorbAllShader:send("u_new2", v108 and {
					0.3686274509803922,
					0.2784313725490196,
					0.12549019607843137
				} or {
					0.24705882352941178,
					0.20392156862745098,
					0.34901960784313724
				})
				love.graphics.setShader(absorbAllShader)
			end

			love.graphics.setColor(1, 1, 1, s9.previewAlpha)
			love.graphics.draw(cancelBtnImage, v111, v112)

			if v108 then
				local now = love.timer and love.timer.getTime and love.timer.getTime() or 0
				local prevBlend, prevAlphaMode = love.graphics.getBlendMode()

				love.graphics.setBlendMode("add", "alphamultiply")
				love.graphics.setColor(1, 1, 1, (0.06 + 0.08 * (0.5 + 0.5 * math.sin(now * math.pi * 2))) * s9.previewAlpha)
				love.graphics.draw(cancelBtnImage, v111, v112)
				love.graphics.setBlendMode(prevBlend or "alpha", prevAlphaMode or "alphamultiply")
			end

			love.graphics.setShader(prevShader2)

			local v118 = fn15() or self.font

			if v118 then
				local prevFont6 = love.graphics.getFont()

				love.graphics.setFont(v118)

				local currentGameLang = _G.currentGameLang or "ko"
				local formatted = string.format(Language.getText("imprint_absorb_all_fmt", currentGameLang), massAbsorbCount)
				local v119 = M._buttonTextW(cancelBtnImage, weight)
				local TextFit4 = require("src.ui.widgets").text_fit
				local cancelLabel2 = self.imprintPanel and self.imprintPanel.preview and self.imprintPanel.preview.cancelLabel
				local v120 = math.floor(v111 + weight / 2 - v119 / 2 + 0.5)
				local v121 = math.floor(v112 + (tonumber(cancelLabel2 and cancelLabel2.offsetY) or -12) * scale + 0.5)

				love.graphics.setColor(1, 0.95, 0.8, s9.previewAlpha)
				TextFit4.draw(TextFit4.fit(formatted, v119, v118, {}), v120, v121, v119, v118:getHeight(), {
					align = "center",
					key = "imprint_absorb_all"
				})
				love.graphics.setFont(prevFont6)
			end

			love.graphics.pop()

			if _G.Controller then
				local absorbAllBtnScale = s9.absorbAllBtnScale

				_G.Controller.badge("absorb", cancelBtnImage, v116 - (v116 - v111) * absorbAllBtnScale, v117 - (v117 - v112) * absorbAllBtnScale, absorbAllBtnScale, absorbAllBtnScale, {
					ctx = "modal"
				})
			end

			love.graphics.setColor(1, 1, 1, 1)

			M._modalHit = M._modalHit or {
				active = true,
				buttons = {},
				arrows = {}
			}
			M._modalHit.active = true
			M._modalHit.buttons = M._modalHit.buttons or {}

			table.insert(M._modalHit.buttons, v113)
		end

		if s9.convertBtnTimer > 0 then
			s9.convertBtnTimer = s9.convertBtnTimer - a1

			if s9.convertBtnTimer <= 0 then
				s9.convertBtnPressed = false
				M._convertTriggered = true
			end
		end

		if s9.cancelBtnTimer > 0 then
			s9.cancelBtnTimer = s9.cancelBtnTimer - a1

			if s9.cancelBtnTimer <= 0 then
				s9.cancelBtnPressed = false
				M._cancelTriggered = true
			end
		end
	end
end

function M.draw(ui2, a1, ctx)
	if not ui2 then
		return
	end

	local v1, v2, v3, v4, v5, v6, v7, v8
	local unit, v9, v16, scale, v26, weight, v27, v28
	local v29, v48, v49, v51, v52, v53, v63, v64
	local v67, v68, v69

	do
		v1 = ctx and ctx.mx or -9999
		v2 = ctx and ctx.my or -9999
		v3 = M._hoveredRandomOption and M._hoveredRandomOption.anchor and M._hoveredRandomOption.anchor.index
		M._hoveredSlot = nil
		M._hoveredAbsorbIcon = nil
		M._hoveredFaction = nil
		M._absorbLockRect = nil
		M._absorbLockUnit = nil
		M._absorbLockDisplayUnit = nil
		M._previewConvertInfo = nil
		M._hoveredRandomOption = nil
		M._hoveredSkill = nil
		M._skillFrameRect = nil
		M._awakeningRuneRect = nil
		M._absorbLvRect = nil
		M._padFactionRect = nil
		M._padOptionRects = nil
		ui2._awakeningPanelRect = nil
		ui2._awakeningInfo = nil
		s9.replaceHovering = s9.replaceHoveringNext == true
		s9.replaceHoveringNext = false
		v4 = love.timer and love.timer.getTime and love.timer.getTime() or 0
		v5 = not s9.lastTime and 0 or v4 - s9.lastTime
		s9.lastTime = v4

		if v5 < 0 then
			v5 = 0
		end

		if v5 > 0.1 then
			v5 = 0.1
		end

		if s9.holdTimer > 0 then
			s9.holdTimer = s9.holdTimer - v5
		end

		if s9.blinkTimer > 0 then
			s9.blinkTimer = s9.blinkTimer - v5

			if s9.blinkTimer <= 0 then
				s9.blinkUnit = nil
				s9.blinkSlot = nil
			end
		end

		if not (s9.upgradeBtnTimer > 0) then
			if not (ctx and ctx.modal and ctx.modal.active) then
				M._upgradeTriggered = false
				M._upgradeSlot = nil
				s9.upgradeBtnPressed = false
				s9.upgradeBtnTimer = 0
			end
		else
			s9.upgradeBtnTimer = s9.upgradeBtnTimer - v5

			if s9.upgradeBtnTimer <= 0 then
				s9.upgradeBtnPressed = false
				M._upgradeTriggered = true
			end
		end

		if s9.confirmBtnTimer > 0 then
			s9.confirmBtnTimer = s9.confirmBtnTimer - v5

			if s9.confirmBtnTimer <= 0 then
				s9.confirmBtnPressed = false
				M._confirmTriggered = true
			end
		elseif not (ctx and ctx.modal and ctx.modal.active) then
			M._confirmTriggered = false
			M._confirmSlot = nil
			M._confirmAction = nil
			s9.confirmBtnPressed = false
			s9.confirmBtnTimer = 0

			for i = 1, 5 do
				s9.actionBtnScales[i] = 0.8
			end
		end

		if s9.changeBtnTimer > 0 then
			s9.changeBtnTimer = s9.changeBtnTimer - v5

			if s9.changeBtnTimer <= 0 then
				s9.changeBtnPressed = false
				M._changeTriggered = true
			end
		elseif not (ctx and ctx.modal and ctx.modal.active) then
			M._changeTriggered = false
			M._changeSlot = nil
			s9.changeBtnPressed = false
			s9.changeBtnTimer = 0
		end

		for j = 1, 5 do
			if s9.impactScales[j] > 0 then
				s9.impactScales[j] = s9.impactScales[j] - v5 * 3

				if s9.impactScales[j] < 0 then
					s9.impactScales[j] = 0
				end
			end

			if s9.floatOffsets[j] ~= 0 then
				s9.floatOffsets[j] = s9.floatOffsets[j] * math.exp(-v5 * 10)

				if math.abs(s9.floatOffsets[j]) < 0.1 then
					s9.floatOffsets[j] = 0
				end
			end
		end

		v6 = a1 ~= nil
		v7 = ctx and ctx.modal or nil
		v8 = v7 and v7.active and v7.absorber

		if ctx and ctx.progress ~= nil then
			v6 = fn22(tonumber(ctx.progress) or 0) > 0
		end

		if ctx and ctx.active ~= nil then
			v6 = ctx.active == true
		end

		if s9.holdTimer > 0 then
			v6 = true
		end

		if v6 and a1 then
			s9.lastUnit = a1
		end

		unit = a1 or s9.lastUnit
		v9 = v6 and (ctx and ctx.absorbLockUnit or unit) or nil

		if v9 and v9.isShadowMinion then
			v9 = nil
		end

		local v10 = Layout.compute(ui2)

		if not v10 then
			return
		end

		local slotPanel = v10.slotPanel

		if not slotPanel then
			return
		end

		local v11 = fn36(M)
		local v12 = slotPanel.w
		local v13 = v10.left and v10.left.h or slotPanel.h
		local v14 = slotPanel.x
		local v15 = v10.left and v10.left.y or slotPanel.y

		if v11 then
			v12 = v11:getWidth()
			v13 = v11:getHeight()
			v14 = 0
			v15 = 0
		end

		v16 = -v12 - math.floor(8 * (ui2.scale or 1) + 0.5)

		if s9.x == nil then
			s9.x = v16
		end

		local v17 = v6 and v14 or v16
		local v18 = 85
		local v19 = 15
		local v20 = 2000
		local v21 = s9.x
		local v22 = s9.v
		local v23 = v22 + ((v17 - v21) * v18 - v19 * v22) * v5

		if v20 and v20 > 0 then
			if v20 < v23 then
				v23 = v20
			elseif v23 < -v20 then
				v23 = -v20
			end
		end

		local v24 = v21 + v23 * v5
		local v25 = 0.5

		if math.abs(v23) < 0.02 and v25 > math.abs(v17 - v24) then
			v24 = v17
			v23 = 0
		end

		s9.x = v24
		s9.v = v23

		if not v6 and math.abs(v24 - v16) < 1 then
			M._panelRect = nil
			s9.lastUnit = nil
			s9.holdTimer = 0
			s9.blinkTimer = 0
			s9.blinkSlot = nil

			return
		end

		if not unit then
			M._panelRect = nil

			return
		end

		scale = ui2.scale or 1
		v26 = v13
		weight = v12
		v27 = fn24(s9.x)
		v28 = fn24(v15)

		local bgVisibleBounds = M._bgVisibleBounds

		if bgVisibleBounds then
			M._panelRect = {
				x = v27 + bgVisibleBounds.x,
				y = v28 + bgVisibleBounds.y,
				w = bgVisibleBounds.w,
				h = bgVisibleBounds.h,
				drawnAt = v4
			}
		else
			M._panelRect = {
				x = v27,
				y = v28,
				w = weight,
				h = v26,
				drawnAt = v4
			}
		end

		M._modalHit = M._modalHit or {
			active = false
		}
		M._modalHit.active = false
		M._modalHit.buttons = {}
		M._modalHit.arrows = {}
		v29 = 1

		local skillFrame = ui2.imprintPanel and ui2.imprintPanel.skillFrame

		if skillFrame and skillFrame.enabled ~= false then
			local v30 = Assets
			local classCardSkillFrame = v30 and v30.ui and v30.ui.classCardSkillFrame

			if require("src.ui.effects").grade_filter.isPrism(unit) and v30 and v30.ui and v30.ui.classCardSkillFramePrism then
				classCardSkillFrame = v30.ui.classCardSkillFramePrism
			elseif unit.grade == "legendary" and v30 and v30.ui and v30.ui.classCardSkillFrameLegendary then
				classCardSkillFrame = v30.ui.classCardSkillFrameLegendary
			elseif unit.grade == "rare" and v30 and v30.ui and v30.ui.classCardSkillFrameRare then
				classCardSkillFrame = v30.ui.classCardSkillFrameRare
			elseif unit.grade == "special" and v30 and v30.ui and v30.ui.classCardSkillFrameSpecial then
				classCardSkillFrame = v30.ui.classCardSkillFrameSpecial
			elseif unit.grade == "advanced" and v30 and v30.ui and v30.ui.classCardSkillFrameAdvanced then
				classCardSkillFrame = v30.ui.classCardSkillFrameAdvanced
			end

			local classCardSkillFrameShadow = v30 and v30.ui and v30.ui.classCardSkillFrameShadow

			if classCardSkillFrame then
				local skillsForUnit = Skill.getSkillsForUnit(unit)
				local v31 = skillsForUnit and skillsForUnit[1]
				local v32

				if v31 and v31.icon and v31.icon ~= "" then
					if not M._imprintSkillIconCache then
						M._imprintSkillIconCache = {}
					end

					local icon = v31.icon

					if M._imprintSkillIconCache[icon] == nil then
						local ok, res = pcall(love.graphics.newImage, icon)

						if ok and res then
							res:setFilter("nearest", "nearest")

							M._imprintSkillIconCache[icon] = res
						else
							M._imprintSkillIconCache[icon] = false
						end
					end

					v32 = M._imprintSkillIconCache[icon] or nil
				end

				local scale2 = skillFrame.scale or 1
				local imgW, imgH = classCardSkillFrame:getDimensions()
				local weight2 = imgW * scale2
				local v33 = imgH * scale2
				local v34 = v27 + weight - weight2 - math.floor((skillFrame.rightInsetPx or -16) + 0.5) + math.floor((skillFrame.offsetX or 0) + 0.5)
				local v35 = v28 + math.floor((skillFrame.topOffsetPx or 80) + 0.5) + math.floor((skillFrame.offsetY or 0) + 0.5)

				M._awakeningRuneRect = require("src.ui.flow").awakening.drawRunes(ui2, unit, M._panelRect, v34, v35, v1, v2, v5, ctx and ctx.battlefield)

				if v31 then
					local iconInsetPx = math.floor((skillFrame.iconInsetPx or 4) + 0.5)

					M._skillFrameRect = {
						x = v34,
						y = v35,
						w = weight2,
						h = v33,
						drawnAt = love.timer and love.timer.getTime and love.timer.getTime() or 0
					}

					local v36 = v34 <= v1 and v1 <= v34 + weight2 and v35 <= v2 and v2 <= v35 + v33

					if M._skillHoverProg == nil then
						M._skillHoverProg = 0
					end

					local v37 = v36 and 1 or 0
					local PanelHoverMotion = require("src.ui.widgets").panel_hover_motion

					M._skillHoverProg = PanelHoverMotion.step(M._skillHoverProg, v37, v5, skillFrame)

					local v38 = v34 - PanelHoverMotion.shift(M._skillHoverProg, skillFrame)

					if v36 then
						M._hoveredSkill = {
							skill = {
								id = v31.id,
								name = v31.name,
								desc = v31.description,
								cooldown = v31.cooldownLabel or require("src.game.awakening").liveCooldown(unit, v31)
							},
							anchor = {
								source = "imprintSkill",
								x = v34,
								y = v35,
								w = weight2,
								h = v33
							}
						}
					end

					if v32 then
						local imgW2, imgH2 = v32:getDimensions()
						local v39 = math.max(1, weight2 - iconInsetPx * 2)
						local v40 = math.max(1, v33 - iconInsetPx * 2)
						local v41 = 1
						local v42 = imgW2 * v41
						local v43 = imgH2 * v41
						local v44 = v38 + iconInsetPx + math.floor((v39 - v42) / 2 + 0.5) + math.floor((skillFrame.iconOffsetX or 0) + 0.5)
						local v45 = v35 + iconInsetPx + math.floor((v40 - v43) / 2 + 0.5) + math.floor((skillFrame.iconOffsetY or 0) + 0.5)

						love.graphics.setColor(1, 1, 1, 1)
						love.graphics.draw(v32, v44, v45, 0, v41, v41)
					end

					love.graphics.setColor(1, 1, 1, 1)
					love.graphics.draw(classCardSkillFrame, v38, v35, 0, scale2, scale2)

					if classCardSkillFrameShadow then
						love.graphics.setColor(1, 1, 1, 1)
						love.graphics.draw(classCardSkillFrameShadow, v34, v35, 0, scale2, scale2)
					end

					love.graphics.setColor(1, 1, 1, 1)
				end
			end
		end

		local v46 = fn36(M)

		if v46 then
			love.graphics.setColor(1, 1, 1, v29)
			love.graphics.draw(v46, v27, v28)
		else
			love.graphics.setColor(0.1, 0.1, 0.1, 0.95 * v29)
			love.graphics.rectangle("fill", v27, v28, weight, v26)
			love.graphics.setColor(0.5, 0.5, 0.5, 1 * v29)
			love.graphics.rectangle("line", v27, v28, weight, v26)
		end

		local v47 = fn44()

		if v47 then
			v47:setFilter("nearest", "nearest")
			love.graphics.setFont(v47)
		end

		local scale3 = 1.5

		v48 = ui2.imprintPanel and ui2.imprintPanel.text or nil

		local name = v48 and v48.name or nil

		v49 = tonumber(name and name.x) or 10

		local v50 = tonumber(name and name.y) or 8

		v51 = v27 + fn24(v49 * scale)
		v52 = v28 + fn24(v50 * scale)

		local sym = unit.sym or unit.role == "archer" and "A" or unit.role == "spear" and "S" or "W"
		local iconsSmall = Assets.iconsSmall and Assets.iconsSmall[sym]

		iconsSmall = iconsSmall or Assets.icons and Assets.icons[sym]
		v53 = require("src.ui.effects").grade_filter.isPrism(unit)

		local v54 = sym == "Joker" or sym == "J"

		if iconsSmall then
			iconsSmall:setFilter("nearest", "nearest")

			local v55 = fn41()

			if v55 then
				love.graphics.setShader(v55)
			end

			love.graphics.setColor(0, 0, 0, 0.5 * v29)
			love.graphics.draw(iconsSmall, v51 + 1, v52 + 1, 0, scale3, scale3)

			if v55 then
				love.graphics.setShader()
			end

			if v54 then
				love.graphics.setShader()
				love.graphics.setColor(1, 1, 1, 1 * v29)
				love.graphics.draw(iconsSmall, v51, v52, 0, scale3, scale3)
			elseif v53 then
				local v56 = fn41()

				if v56 then
					love.graphics.setShader(v56)
				end

				love.graphics.setColor(1, 1, 1, 1 * v29)
				love.graphics.draw(iconsSmall, v51, v52, 0, scale3, scale3)

				if v56 then
					love.graphics.setShader()
				end

				require("src.ui.effects").grade_filter.drawIconFoil(ui2, iconsSmall, v51, v52, scale3, v29, fn42(), love.timer.getTime())
			else
				local v57 = fn41()

				if v57 then
					love.graphics.setShader(v57)
				end

				local v58 = fn45(unit)

				love.graphics.setColor(v58[1], v58[2], v58[3], (v58[4] or 1) * v29)
				love.graphics.draw(iconsSmall, v51, v52, 0, scale3, scale3)

				if v57 then
					love.graphics.setShader()
				end
			end

			v51 = v51 + iconsSmall:getWidth() * scale3 + 2
		end

		if not v53 then
			local v59 = fn45(unit)

			love.graphics.setColor(v59[1], v59[2], v59[3], (v59[4] or 1) * v29)
		else
			local iconFoil = ui2 and ui2.tooltipCfg and ui2.tooltipCfg.iconFoil or ui2 and ui2.tooltip and ui2.tooltip.iconFoil or ui2 and ui2.battle and (ui2.battle.jackpotFoil or ui2.battle.jackpotRainbow) or {}
			local now = love.timer.getTime() / (iconFoil.cycleSec or 4) * 2 * math.pi
			local v60 = 0.6 + 0.4 * math.sin(now + 0)
			local v61 = 0.45 + 0.3 * math.sin(now + 2.1)
			local v62 = 0.8 + 0.2 * math.sin(now + 4.2)

			love.graphics.setColor(v60, v61, v62, 1 * v29)
		end

		v63 = fn29(unit)
		v64 = require("src.ui.widgets").text_fit

		local v65 = v47 or love.graphics.getFont()
		local bgVisibleBounds2 = M._bgVisibleBounds
		local v66 = v27 + (bgVisibleBounds2 and bgVisibleBounds2.x + bgVisibleBounds2.w or v46 and v46:getWidth() or weight)

		v67 = math.max(16, v66 - fn24(12 * scale) - v51)
		v68 = math.ceil(v65:getHeight() * scale3)
		v69 = v64.fit(v63, v67, v65, {
			scale = scale3,
			steps = {
				1
			}
		})
	end

	v64.draw(v69, v51, v52, v67, v68, {
		key = "imprint_title:" .. v63
	})

	if not v69.scroll then
		local v70 = v52 + math.floor((v68 - math.ceil(v69.font:getHeight() * v69.scale)) * 0.5 + 0.5) + (v69.small and 1 or 0)

		require("src.ui.widgets").unit_name_sweep.draw(v63, v51, v70, v69.scale, v69.scale, v53 and "prism" or unit.grade, v29, v69.font)
	end

	if ui2.font then
		love.graphics.setFont(ui2.font)
	end

	local v72, v77, v80, v85, v89, v101, v102, v103
	local v104, weight3, v105, v106, v107, v108, v111, v112
	local v113

	do
		local v71 = fn44() or ui2.font or love.graphics.getFont()

		v72 = 1.5

		local v73 = v71 and v71:getHeight() or 12
		local absorbLV = math.max(1, math.floor(tonumber(unit and unit.absorbLV or 1) or 1))
		local v74 = "LV. " .. tostring(absorbLV)
		local v75 = 0
		local v76 = true

		if v8 and v7 and v7.preview then
			local totalAbsorbLvGain = math.max(0, math.floor(tonumber(v7.preview.totalAbsorbLvGain or 0) or 0))
			local convertBonus = math.max(0, math.floor(tonumber(v7.preview.convertBonus or 0) or 0))

			v75 = totalAbsorbLvGain

			if v7.preview.convertAvailable then
				if s9.convertHovering then
					v75 = totalAbsorbLvGain + convertBonus
				elseif s9.replaceHovering then
					v75 = totalAbsorbLvGain
				else
					v76 = false
				end
			end
		end

		v77 = ""

		if v76 and v75 > 0 then
			v77 = " +" .. tostring(v75)
		end

		local absorbLv = v48 and v48.absorbLv or nil
		local v78 = tonumber(absorbLv and absorbLv.x) or v49
		local v79 = v27 + fn24(v78 * scale)
		local v81 = tonumber(absorbLv and absorbLv.y)

		if v81 then
			v80 = v28 + fn24(v81 * scale)
		else
			local dyFromName = tonumber(absorbLv and absorbLv.dyFromName) or 2

			v80 = v52 + v73 + fn24(dyFromName * scale)
		end

		if v71 then
			love.graphics.setFont(v71)
		end

		love.graphics.setColor(0.9, 0.9, 0.9, 1 * v29)

		local width = v71:getWidth(v74)
		local height = v71:getHeight()
		local v82 = math.ceil(width * v72)
		local v83 = math.ceil(height * v72)

		v71:setFilter("nearest", "nearest")
		love.graphics.print(v74, math.floor(v79), math.floor(v80), 0, v72, v72)

		local v84 = width * v72

		v85 = height * v72

		local forUnit = Faction.getForUnit(unit)
		local v86

		if not forUnit then
			forUnit = Faction.getLockedForUnit(unit)
			v86 = forUnit ~= nil or nil
		end

		local v87 = forUnit and Faction.getIconPath(forUnit) or nil
		local v88 = v87 and fn37(M, v87) or nil

		v89 = v79 + v84

		if v88 then
			local faction = v48 and v48.faction or nil
			local gap = tonumber(faction and faction.gap) or 8
			local dx = tonumber(faction and faction.dx) or 0
			local dy = tonumber(faction and faction.dy) or 0
			local imgW3, imgH3 = v88:getDimensions()
			local scale4 = math.max(0.25, tonumber(faction and faction.scale) or 1)
			local v90 = imgW3 * scale4
			local v91 = imgH3 * scale4
			local v92 = math.floor(v79 + v84 + gap + dx)
			local v93 = math.floor(v80 + (v85 - v91) * 0.5 + dy)
			local v94 = math.floor(v92 + v90 * 0.5)
			local v95 = math.floor(v93 + v91 * 0.5)
			local v96 = imgW3 * 0.5
			local v97 = imgH3 * 0.5
			local hoverPad = tonumber(faction and faction.hoverPad) or 2
			local v98 = v1 >= v92 - hoverPad and v1 <= v92 + v90 + hoverPad and v2 >= v93 - hoverPad and v2 <= v93 + v91 + hoverPad

			M._padFactionRect = {
				x = v92 - hoverPad,
				y = v93 - hoverPad,
				w = v90 + hoverPad * 2,
				h = v91 + hoverPad * 2
			}

			if v98 then
				M._hoveredFaction = {
					factionId = forUnit,
					locked = v86,
					anchor = {
						source = "imprintFaction",
						x = v92 - hoverPad,
						y = v93 - hoverPad,
						w = v90 + hoverPad * 2,
						h = v91 + hoverPad * 2
					}
				}
			end

			if not faction or faction.outline ~= false then
				local v99 = fn10()

				if v99 then
					v99:send("texelStep", {
						1 / imgW3,
						1 / imgH3
					})

					local randomOption = ui2 and ui2.imprintPanel and ui2.imprintPanel.randomOption
					local outlineColor = randomOption and randomOption.outlineColor or {
						0.55,
						0.48,
						0.43,
						1
					}

					v99:send("outlineColor", {
						outlineColor[1],
						outlineColor[2],
						outlineColor[3],
						(outlineColor[4] or 1) * v29
					})
					v99:send("threshold", 0.05)
					v99:send("radiusPx", 1.15)
					love.graphics.setColor(1, 1, 1, 1 * v29)
					love.graphics.setShader(v99)
					love.graphics.draw(v88, v94, v95, 0, scale4, scale4, v96, v97)
					love.graphics.setShader()
				end
			end

			love.graphics.setColor(1, 1, 1, 1 * v29)

			if v86 then
				love.graphics.setShader(require("src.ui.widgets").faction_badge.greyShader())
			end

			love.graphics.draw(v88, v94, v95, 0, scale4, scale4, v96, v97)

			if v98 then
				local prevBlend, prevAlphaMode = love.graphics.getBlendMode()

				love.graphics.setBlendMode("add", "alphamultiply")
				love.graphics.setColor(1, 1, 1, (tonumber(faction and faction.hoverBrightAlpha) or 0.22) * v29)
				love.graphics.draw(v88, v94, v95, 0, scale4, scale4, v96, v97)
				love.graphics.setBlendMode(prevBlend or "alpha", prevAlphaMode or "alphamultiply")
			end

			love.graphics.setShader()

			v89 = v92 + v90
		end

		local v100 = 8

		v101 = v48 and v48.infoIcon or nil
		v102 = fn13()

		local scale5 = math.max(0.25, tonumber(v101 and v101.scale) or 1)

		v103 = v102 and v102:getWidth() or 16
		v104 = v102 and v102:getHeight() or 16
		weight3 = math.max(1, math.floor(math.max(v103, v104) * scale5 + 0.5))

		local dx2 = tonumber(v101 and v101.dx) or 0
		local dy2 = tonumber(v101 and v101.dy) or 0
		local width2 = v71:getWidth("LV. 0") * v72

		v105 = math.floor(v79 + width2 + v100 + dx2)
		v106 = math.floor(v80 + (v85 - weight3) / 2 + dy2)
		v107 = v48 and v48.absorbLockIcon or nil
		v108 = fn14()

		local scale6 = math.max(0.25, tonumber(v107 and v107.scale) or 1)
		local v109 = v108 and v108.unlocked:getWidth() or 14
		local v110 = v108 and v108.unlocked:getHeight() or 14

		v111 = math.max(1, math.floor(v109 * scale6 + 0.5))
		v112 = math.max(1, math.floor(v110 * scale6 + 0.5))

		local gap2 = tonumber(v107 and v107.gap) or 4

		v113 = math.floor(v105 + weight3 + gap2 + (tonumber(v107 and v107.dx) or 0))
	end

	local v115, v119, v120, weight4, v121, v131, v146, v148
	local v150, weight5, v151

	do
		local v114 = math.floor(v106 + (weight3 - v112) * 0.5 + (tonumber(v107 and v107.dy) or 0))

		v115 = false

		local v116 = 8
		local v117 = 0
		local v118 = 2

		v119 = v105 - v116
		v120 = v106 - v118
		weight4 = weight3 + v116 + v117
		v121 = weight3 + v118 * 2

		if v119 <= v1 and v1 <= v119 + weight4 and v120 <= v2 and v2 <= v120 + v121 then
			v115 = true
		end

		if v102 then
			love.graphics.setColor(1, 1, 1, 1 * v29)

			local v122 = weight3 / math.max(1, v103)
			local v123 = weight3 / math.max(1, v104)

			love.graphics.draw(v102, v105, v106, 0, v122, v123)

			if v115 then
				local prevBlend2, prevAlphaMode2 = love.graphics.getBlendMode()

				love.graphics.setBlendMode("add", "alphamultiply")
				love.graphics.setColor(1, 1, 1, (tonumber(v101 and v101.hoverBrightAlpha) or 0.22) * v29)
				love.graphics.draw(v102, v105, v106, 0, v122, v123)
				love.graphics.setBlendMode(prevBlend2 or "alpha", prevAlphaMode2 or "alphamultiply")
			end
		else
			love.graphics.setColor(0.2, 0.2, 0.2, 0.9 * v29)
			love.graphics.rectangle("fill", v105, v106, weight3, weight3)
			love.graphics.setColor(0.9, 0.9, 0.9, 1 * v29)
			love.graphics.rectangle("line", v105 + 0.5, v106 + 0.5, weight3 - 1, weight3 - 1)

			local v124 = math.max(1, math.floor(weight3 / 8))
			local v125 = v105 + math.floor((weight3 - v124) / 2)

			love.graphics.rectangle("fill", v125, v106 + 3, v124, v124)
			love.graphics.rectangle("fill", v125, v106 + 6, v124, math.max(2, weight3 - 9))
		end

		if v9 then
			local v126 = 2
			local v127 = v1 >= v113 - v126 and v1 <= v113 + v111 + v126 and v2 >= v114 - v126 and v2 <= v114 + v112 + v126
			local v128 = v9.absorbLocked == true
			local unlocked = v108 and (v128 and v108.locked or v108.unlocked) or nil

			if unlocked then
				local v129 = v111 / math.max(1, unlocked:getWidth())
				local v130 = v112 / math.max(1, unlocked:getHeight())

				love.graphics.setColor(1, 1, 1, 1 * v29)
				love.graphics.draw(unlocked, v113, v114, 0, v129, v130)

				if v127 then
					local prevBlend3, prevAlphaMode3 = love.graphics.getBlendMode()

					love.graphics.setBlendMode("add", "alphamultiply")
					love.graphics.setColor(1, 1, 1, (tonumber(v107 and v107.hoverBrightAlpha) or 0.25) * v29)
					love.graphics.draw(unlocked, v113, v114, 0, v129, v130)
					love.graphics.setBlendMode(prevBlend3 or "alpha", prevAlphaMode3 or "alphamultiply")
				end
			else
				love.graphics.setColor(v128 and 0.75 or 0.45, 0.45, 0.8, 1 * v29)
				love.graphics.rectangle("line", v113 + 0.5, v114 + 0.5, v111 - 1, v112 - 1)
			end

			M._absorbLockRect = {
				x = v113 - v126,
				y = v114 - v126,
				w = v111 + v126 * 2,
				h = v112 + v126 * 2
			}
			M._absorbLockUnit = v9
			M._absorbLockDisplayUnit = unit
		end

		v131 = ui2.imprintPanel and ui2.imprintPanel.promotionBar

		local imprintPanel = ui2.imprintPanel
		local v132 = 0

		if v131 and v131.offsetX then
			v132 = fn24((v131.offsetX or 0) * scale)
		end

		local offsetY = v131 and v131.offsetY
		local v133 = tonumber(offsetY)

		if v133 == nil then
			v133 = 6
		end

		local v134 = v133 * scale
		local v135 = 3
		local v136 = fn24(10 * scale)
		local v137 = fn24(weight - v136 * 2)
		local v138 = v137
		local v139 = fn24(v27 + v136)
		local imprintPanel2 = ui2.imprintPanel

		if imprintPanel2 then
			local slotW = tonumber(imprintPanel2.slotW)

			if slotW and slotW > 0 then
				local v140 = fn24(slotW * scale)

				v138 = math.max(60, math.min(v137, v140))
				v139 = fn24(fn24(v27 + v136) + (v137 - v138) * 0.5)
			end

			local slotX = tonumber(imprintPanel2.slotX)

			if slotX then
				v139 = fn24(v27 + slotX * scale)
			end
		end

		if v131 and v131.width then
			v138 = fn24(v131.width * scale)
		end

		local rank = unit.rank or 1
		local v141 = unit.jackpot5th == true and "prism" or unit.grade or "normal"
		local absorbLV2 = math.max(0, math.floor(tonumber(unit and unit.absorbLV or 0) or 0))
		local rankThresholds = Constants.evolution.rankThresholds[v141]
		local v142 = rankThresholds and rankThresholds[rank + 1]
		local v143 = 0

		if rankThresholds and rankThresholds[rank] then
			v143 = rankThresholds[rank]
		end

		local v144 = 0

		if v8 and v7 and v7.preview then
			local totalAbsorbLvGain2 = math.max(0, math.floor(tonumber(v7.preview.totalAbsorbLvGain or 0) or 0))
			local convertBonus2 = math.max(0, math.floor(tonumber(v7.preview.convertBonus or 0) or 0))

			if v7.preview.convertAvailable then
				if s9.convertHovering then
					v144 = totalAbsorbLvGain2 + convertBonus2
				elseif s9.replaceHovering then
					v144 = totalAbsorbLvGain2
				end
			else
				v144 = totalAbsorbLvGain2
			end
		end

		local v145 = v138

		v146 = math.floor(v135 * scale + 0.5)

		local v147 = v139 + v132

		v148 = fn24(v80 + v85 + v134)

		local v149 = 0

		v150 = v147
		weight5 = v145

		local fillColor = v131 and v131.fillColor or {
			0.2,
			0.8,
			0.4,
			0.95
		}
		local previewColor = v131 and v131.previewColor or fillColor
		local bgColor = v131 and v131.bgColor or {
			0.05,
			0.05,
			0.05,
			0.85
		}

		v151 = v131 and v131.borderColor or {
			0.6,
			0.6,
			0.6,
			0.8
		}

		if not v131 or not v131.accentColor then
			local v152 = {
				1,
				1,
				1,
				0.15
			}
		end

		ProgressBar.drawTrack({
			x = v150,
			y = v148,
			w = weight5,
			h = v146,
			bgColor = bgColor,
			alphaMul = v29
		})

		if not v142 then
			love.graphics.setColor(0.35, 0.35, 0.35, 0.7 * v29)
			love.graphics.rectangle("fill", v150, v148, weight5, v146)

			local v153 = "MAX"
			local v154 = fn44()

			if v154 then
				local prevFont = love.graphics.getFont()

				love.graphics.setFont(v154)

				local textScale = v131 and v131.textScale or 1.3
				local v155 = (v131 and v131.textOffsetX or 0) * scale
				local v156 = (v131 and v131.textOffsetY or 0) * scale
				local v157 = {
					0.9,
					0.7,
					0.2,
					1
				}
				local width3 = v154:getWidth(v153) * textScale
				local height2 = v154:getHeight() * textScale
				local v158 = math.floor(v150 + v155)
				local v159 = math.floor(v148 + (v146 - height2) / 2 + v156 - 4 * scale)

				love.graphics.setColor(v157[1], v157[2], v157[3], (v157[4] or 1) * v29)
				love.graphics.print(v153, v158, v159, 0, textScale, textScale)
				love.graphics.setFont(prevFont)
			end
		else
			local v160 = v142 - v143
			local v161 = absorbLV2 - v143

			if v143 == 0 then
				v160 = math.max(1, v142 - 1)
				v161 = math.max(0, absorbLV2 - 1)
			end

			local v162 = 0

			if v160 > 0 then
				v162 = math.max(0, math.min(1, v161 / v160))
			end

			local v163 = v146
			local weight6 = v145

			ProgressBar.drawFill({
				x = v150,
				y = v148,
				w = weight6,
				h = v163,
				progress = v162,
				fillColor = fillColor,
				previewColor = previewColor,
				bloom = v131 and v131.bloom or nil,
				alphaMul = v29,
				scale = scale
			})

			if v144 > 0 then
				local previewAlphaMin = v131 and v131.previewAlphaMin
				local previewAlphaMax = v131 and v131.previewAlphaMax
				local previewPulseHz = v131 and v131.previewPulseHz
				local previewWhiteMixMax = v131 and v131.previewWhiteMixMax

				if previewAlphaMin == nil then
					previewAlphaMin = 0
				end

				if previewAlphaMax == nil then
					previewAlphaMax = 0.95
				end

				if previewPulseHz == nil then
					previewPulseHz = 1.6
				end

				if previewWhiteMixMax == nil then
					previewWhiteMixMax = 1
				end

				local now2 = 0.5 + 0.5 * math.sin(love.timer.getTime() * (math.pi * 2) * previewPulseHz)
				local v164 = previewAlphaMin + (previewAlphaMax - previewAlphaMin) * now2
				local v165 = math.max(0, v161)
				local v166 = math.max(0, v161 + v144)
				local v167 = math.floor(v150 + v165 / v160 * weight6)
				local v168 = math.floor(v150 + math.min(1, v166 / v160) * weight6) - v167

				if v168 > 0 then
					local v169 = math.max(0, math.min(1, previewWhiteMixMax * now2))
					local v170 = previewColor[1] + (1 - previewColor[1]) * v169
					local v171 = previewColor[2] + (1 - previewColor[2]) * v169
					local v172 = previewColor[3] + (1 - previewColor[3]) * v169

					love.graphics.setColor(v170, v171, v172, previewColor[4] * v164 * v29)
					love.graphics.rectangle("fill", v167, v148, v168, v163)
					love.graphics.setColor(1, 1, 1, 0.35 * v164 * v29)
					love.graphics.rectangle("line", v167 + 0.5, v148 + 0.5, v168 - 1, v163 - 1)
				end
			end

			if v160 < 30 then
				ProgressBar.drawGrid({
					x = v150,
					y = v148,
					w = weight6,
					h = v163,
					steps = v160,
					gridColor = v131 and v131.gridColor or {
						0,
						0,
						0,
						0.15
					},
					alphaMul = v29
				})
			end

			local v173 = tostring(absorbLV2) .. " / " .. tostring(v142)
			local v174 = fn44()

			if v174 then
				local prevFont2 = love.graphics.getFont()

				love.graphics.setFont(v174)

				local textScale2 = v131 and v131.textScale or 1.3
				local v175 = (v131 and v131.textOffsetX or 0) * scale
				local v176 = (v131 and v131.textOffsetY or 0) * scale
				local textColor = v131 and v131.textColor or {
					1,
					1,
					1,
					1
				}
				local width4 = v174:getWidth(v173) * textScale2
				local height3 = v174:getHeight() * textScale2
				local v177 = math.floor(v150 + v175)
				local v178 = math.floor(v148 + (v146 - height3) / 2 + v176 - 4 * scale)

				love.graphics.setColor(textColor[1], textColor[2], textColor[3], textColor[4] * v29)
				love.graphics.print(v173, v177, v178, 0, textScale2, textScale2)
				love.graphics.setFont(prevFont2)
			end
		end
	end

	local v221, v240

	do
		local v179 = unit

		if v179 and not v179.isShadowMinion then
			local awakeningMaxRank = require("src.game.awakening").maxRank(v179)
			local star = tonumber(v179.rank or v179.star or 1) or 1

			if star < 1 then
				star = 1
			elseif awakeningMaxRank < star then
				star = awakeningMaxRank
			end

			local v180 = 7
			local v181 = math.max(1, math.floor(1 * scale + 0.5))
			local v182 = 2 * v181
			local v183 = v180 * v181
			local v184 = awakeningMaxRank * v183 + (awakeningMaxRank - 1) * v182
			local v185 = (v131 and v131.starOffsetX or 0) * scale
			local v186 = (v131 and v131.starOffsetY or 0) * scale
			local v187 = math.floor(v150 + weight5 - v184 + v185)
			local v188 = math.floor(v148 + v146 + 3 * scale + v186)
			local v189 = v29
			local awakeningStage = require("src.game.awakening").stage(v179)

			for k = 1, awakeningMaxRank do
				local v190 = v187 + (k - 1) * (v183 + v182)

				require("src.ui.widgets").awakening_star.draw(v190, v188, v181, k <= star, k <= awakeningStage, v189)
			end

			love.graphics.setColor(1, 1, 1, 1)
		end

		love.graphics.setColor(v151[1], v151[2], v151[3], v151[4] * 0.5 * v29)
		love.graphics.setLineWidth(1)
		love.graphics.rectangle("line", v150 + 0.5, v148 + 0.5, weight5 - 1, v146 - 1)

		if v77 ~= "" then
			local v191 = v89
			local v192 = v80

			love.graphics.setColor(0.9, 0.9, 0.9, 1 * v29)
			love.graphics.print(v77, math.floor(v191), math.floor(v192), 0, v72, v72)
		end

		M._absorbLvRect = {
			x = v119,
			y = v120,
			w = weight4,
			h = v121
		}
		M._absorbLvAnchor = {
			x = v105,
			y = v106,
			w = weight3,
			h = weight3
		}

		if v115 then
			M._hoveredAbsorbIcon = {
				stats = M.getAbsorbLvStats(unit),
				anchor = M._absorbLvAnchor
			}
		end

		if ui2.font then
			love.graphics.setFont(ui2.font)
		end

		if v8 and v7 and v7.preview then
			local preview = v7.preview
			local v193 = fn5(font, 12)
			local v194 = v51
			local v195 = v52 + v193 * 2 + fn24(6 * scale)
			local totalAbsorbLvGain3 = math.max(0, math.floor(tonumber(preview.totalAbsorbLvGain or 0) or 0))
			local v196 = "흡수 결과: 흡수 LV +" .. tostring(totalAbsorbLvGain3)

			if preview.convertAvailable and preview.convertBonus then
				local convertBonus3 = math.max(0, math.floor(tonumber(preview.convertBonus) or 0))
				local v197 = v196 .. " (전환 +" .. tostring(convertBonus3) .. ")"
			end

			local incomingImprint = preview.incomingImprint
			local action = preview.action or {
				kind = "none"
			}
			local v198 = "각인: 변화 없음"

			if incomingImprint then
				local rarity = incomingImprint.rarity
				local labels = Constants and Constants.unitGrades and Constants.unitGrades.labels and Constants.unitGrades.labels[rarity] or rarity or ""

				if labels ~= "" then
					labels = "(" .. tostring(labels) .. ")"
				end

				local id = tostring(incomingImprint.name or incomingImprint.id or "각인") .. " " .. fn23(incomingImprint.level or 1)

				if action.kind == "insert" then
					local v199 = "각인 획득: " .. id .. labels
				elseif action.kind == "replace" then
					local v200 = "각인 교체: " .. id .. labels .. " (슬롯 선택)"
				elseif action.kind == "upgradeLevel" then
					local curLevel = tonumber(action.curLevel) or 1
					local toLevel = tonumber(action.toLevel) or curLevel + 1

					if toLevel < 1 then
						toLevel = 1
					end

					local v201 = " (Lv." .. tostring(curLevel) .. "→Lv." .. tostring(toLevel) .. ")"
					local v202 = "각인 업그레이드: " .. id .. v201
				elseif action.kind == "max" then
					local v203 = "각인 최대: " .. id .. labels
				else
					local v204 = "각인 유지: " .. id .. labels
				end
			end

			if (not preview.needsChoice or preview.needsChoice and preview.convertAvailable) and preview.convertAvailable then
				local convertBonus4 = math.max(0, math.floor(tonumber(preview.convertBonus or 0) or 0))
				local totalAbsorbLvGain4 = math.max(0, math.floor(tonumber(preview.totalAbsorbLvGain or 0) or 0)) + convertBonus4
				local text = Language.getText("imprint_convert_prefix", _G.currentGameLang or "ko") .. tostring(totalAbsorbLvGain4)

				M._previewConvertInfo = {
					label = text
				}
			end
		end

		local grade = unit.grade or "normal"

		if unit.jackpot5th == true then
			grade = "prism"
		end

		local maxImprintSlots = unit.maxImprintSlots or Constants and Constants.imprint and Constants.imprint.slots and Constants.imprint.slots[grade] or 1
		local v205 = math.max(1, math.min(5, math.floor(tonumber(maxImprintSlots) or 1)))
		local imprints = unit.imprints or {}
		local v206 = {}

		for i2 = 1, v205 do
			v206[i2] = imprints[i2]

			if v206[i2] then
				fn34(v206[i2])
			end
		end

		if ctx and ctx.predictionSource then
			local v207 = fn33(ctx.predictionSource)

			if v207 then
				local v208 = false

				for i3 = 1, v205 do
					local v209 = v206[i3]

					if v209 and v209.id == v207.id then
						v208 = true

						break
					end
				end

				local predictionSlot = ctx.predictionSlot

				if type(predictionSlot) ~= "number" then
					predictionSlot = tonumber(predictionSlot)
				end

				if not v208 then
					local v210

					if not predictionSlot or not (predictionSlot >= 1) or not (predictionSlot <= v205) then
						for i4 = 1, v205 do
							if v206[i4] == nil then
								v210 = i4

								break
							end
						end
					else
						v210 = predictionSlot
					end

					if v210 then
						local v211 = fn35(v207)

						v211._isPrediction = true
						v206[v210] = v211

						local v212 = v210
					end
				end
			end
		end

		local v213 = fn24(10 * scale)
		local v214 = fn24(52 * scale)
		local v215 = fn24(8 * scale)
		local v216 = fn24(3 * scale)
		local v217 = fn24(v27 + v213)
		local v218 = fn24(v28 + v214)
		local v219 = fn24(weight - v213 * 2)
		local v220 = fn24(v26 - v214 - v215)

		if v219 <= 1 or v220 <= 1 then
			return
		end

		v221 = v217

		local v222 = v219
		local v223 = v218
		local v224 = v220
		local imprintPanel3 = ui2.imprintPanel

		if imprintPanel3 then
			local slotW2 = tonumber(imprintPanel3.slotW)

			if slotW2 and slotW2 > 0 then
				local v225 = fn24(slotW2 * scale)

				v222 = math.max(60, math.min(v219, v225))
				v221 = fn24(v217 + (v219 - v222) * 0.5)
			end

			local slotX2 = tonumber(imprintPanel3.slotX)

			if slotX2 then
				v221 = fn24(v27 + slotX2 * scale)
			end

			local slotY = tonumber(imprintPanel3.slotY)

			if slotY then
				v223 = fn24(v28 + slotY * scale)
			end

			local slotH = tonumber(imprintPanel3.slotH)

			if slotH and slotH > 0 then
				local v226 = fn24(slotH * scale)
			end
		end

		local v227 = 5
		local v228 = math.max(1, math.min(v227, v205 or 1))

		if M._slotBgImage == nil then
			local v229 = "src/sprites/background/mainbackground/Imprintslot.png"
			local ok2, res2 = pcall(love.graphics.newImage, v229)

			if ok2 and res2 then
				res2:setFilter("nearest", "nearest")

				M._slotBgImage = res2

				local ok3, res3 = pcall(love.image.newImageData, v229)

				if ok3 and res3 then
					local imgW4, imgH4 = res3:getDimensions()
					local v230 = imgW4
					local v231 = 0

					for i5 = 0, imgH4 - 1 do
						for i6 = 0, imgW4 - 1 do
							local pxR, pxG, pxB, pxA = res3:getPixel(i6, i5)

							if pxA > 0 then
								if i6 < v230 then
									v230 = i6
								end

								if v231 < i6 then
									v231 = i6
								end
							end
						end
					end

					if v230 <= v231 then
						M._slotTrimmedW = v231 - v230 + 1
						M._slotTrimmedOffsetX = v230
					else
						M._slotTrimmedW = imgW4
						M._slotTrimmedOffsetX = 0
					end
				end
			else
				M._slotBgImage = false
			end
		end

		if M._gainBgImage == nil then
			local v232 = "src/sprites/background/mainbackground/Imprintgainbackground.png"
			local ok4, res4 = pcall(love.graphics.newImage, v232)

			if ok4 and res4 then
				res4:setFilter("nearest", "nearest")

				M._gainBgImage = res4
			else
				M._gainBgImage = false
			end
		end

		if M._cancelBtnImage == nil then
			local v233 = "src/sprites/background/button/cancelbutton.png"
			local ok5, res5 = pcall(love.graphics.newImage, v233)

			if ok5 and res5 then
				res5:setFilter("nearest", "nearest")

				M._cancelBtnImage = res5
			else
				M._cancelBtnImage = false
			end
		end

		if M._upgradeBtnImage == nil then
			local v234 = "src/sprites/background/button/imprintupgrade.png"
			local ok6, res6 = pcall(love.graphics.newImage, v234)

			if not ok6 or not res6 then
				M._upgradeBtnImage = false
			else
				res6:setFilter("nearest", "nearest")

				M._upgradeBtnImage = res6
			end
		end

		if M._confirmBtnImage == nil then
			local v235 = "src/sprites/background/button/imprintconfirm.png"
			local ok7, res7 = pcall(love.graphics.newImage, v235)

			if not ok7 or not res7 then
				M._confirmBtnImage = false
			else
				res7:setFilter("nearest", "nearest")

				M._confirmBtnImage = res7
			end
		end

		if M._changeBtnImage == nil then
			local v236 = "src/sprites/background/button/imprintchange.png"
			local ok8, res8 = pcall(love.graphics.newImage, v236)

			if not ok8 or not res8 then
				M._changeBtnImage = false
			else
				res8:setFilter("nearest", "nearest")

				M._changeBtnImage = res8
			end
		end

		if M._lockedIconImage == nil then
			local v237 = "src/sprites/icons/imprinticons/00locked.png"
			local ok9, res9 = pcall(love.graphics.newImage, v237)

			if not ok9 or not res9 then
				M._lockedIconImage = false
			else
				res9:setFilter("nearest", "nearest")

				M._lockedIconImage = res9
			end
		end

		local slotBgImage = M._slotBgImage
		local slotTrimmedW = M._slotTrimmedW or slotBgImage and slotBgImage:getWidth() or v222
		local slotTrimmedOffsetX = M._slotTrimmedOffsetX or 0
		local v238 = 40

		if slotBgImage then
			v238 = slotBgImage:getHeight()
		end

		if not slotBgImage then
			v238 = math.floor(v238 * scale + 0.5)
		end

		local v239 = 3

		if ui2.imprintPanel and ui2.imprintPanel.slotGap then
			v239 = tonumber(ui2.imprintPanel.slotGap) or 3
		end

		v240 = v223
		M._hit = {
			active = false
		}
		M._padSlotRects = {}

		local preview2 = v8 and v7 and v7.preview or nil
		local kind = preview2 and preview2.action and preview2.action.kind or nil

		if not v8 or kind ~= "upgradeLevel" then
			s9.upgradeBtnScale = s9.upgradeBtnScale + (0.8 - s9.upgradeBtnScale) * math.min(1, v5 * 15)
		end

		if v8 then
			M._modalHit.active = true
			M._modalHit.buttons = M._modalHit.buttons or {}
			M._modalHit.arrows = M._modalHit.arrows or {}
		end

		local v241 = 0
		local v242 = 0

		if ui2.imprintPanel and ui2.imprintPanel.slotBg then
			v241 = tonumber(ui2.imprintPanel.slotBg.offsetX or 0)
			v242 = tonumber(ui2.imprintPanel.slotBg.offsetY or 0)
		end

		local v243 = -9
		local v244 = 14

		if ui2.imprintPanel and ui2.imprintPanel.upgradeBtn then
			v243 = tonumber(ui2.imprintPanel.upgradeBtn.offsetX or 0)
			v244 = tonumber(ui2.imprintPanel.upgradeBtn.offsetY or 0)
		end

		for i7 = 1, 5 do
			local v245 = v240

			v240 = v240 + v238 + v239

			local v246 = i7 <= v205 and v206[i7] or nil
			local v247 = v205 < i7
			local v248 = v246 == nil
			local v249 = false
			local weight7 = slotBgImage and slotBgImage:getWidth() or v222
			local v250 = v238

			if not v247 and not v248 then
				local v251 = v221 + v241
				local v252 = v245 + v242

				if v251 <= v1 and v1 <= v251 + weight7 and v252 <= v2 and v2 <= v252 + v250 then
					v249 = true
				end

				M._padSlotRects[#M._padSlotRects + 1] = {
					x = v251,
					y = v252,
					w = weight7,
					h = v250
				}
			end

			s9.slotScales[i7] = s9.slotScales[i7] or 1

			local v253 = v249 and 1.15 or 1

			s9.slotScales[i7] = s9.slotScales[i7] + (v253 - s9.slotScales[i7]) * math.min(1, v5 * 12)

			local v254 = unit == s9.blinkUnit and (s9.impactScales[i7] or 0) or 0
			local scale7 = s9.slotScales[i7] + v254 * 0.1
			local v255 = unit == s9.blinkUnit and (s9.floatOffsets[i7] or 0) or 0

			local function fn46(a2, a3, a4)
				local v421 = 1.15
				local v422 = slotBgImage and slotBgImage:getWidth() or v222
				local v423 = v238
				local v424 = v221 + v241 + v422 / 2
				local v425 = v245 + v242 + v423 / 2 + v255
				local v426 = v221 + v241 + slotTrimmedOffsetX
				local v427 = v245 + v242 + v255
				local v428 = v424 + (v426 - v424) * v421
				local v429 = v425 + (v427 - v425) * v421
				local v430 = a4 and v426 or v428
				local weight12 = a4 and slotTrimmedW or slotTrimmedW * v421

				M._hoveredSlot = {
					index = a2,
					imprint = a3,
					x = v430,
					y = v429,
					w = weight12,
					h = v423 * v421,
					scale = scale7,
					tooltipScale = v421,
					previewUpgrade = a4 or false
				}
			end

			if v249 then
				fn46(i7, v246, false)
			end

			love.graphics.push()
			love.graphics.translate(0, v255)

			local v256
			local v257

			if v8 and not v247 then
				if kind == "upgradeLevel" then
					if i7 == (preview2.action and preview2.action.slot) then
						v256 = M._upgradeBtnImage
						v257 = "upgrade"
					end
				elseif kind == "insert" and v246 == nil then
					v256 = M._confirmBtnImage
					v257 = "insert"
				elseif preview2 and preview2.needsChoice and v246 then
					v256 = M._changeBtnImage
					v257 = "replace"
				end
			end

			if v256 and v257 then
				local imgW5, imgH5 = v256:getDimensions()
				local v258 = v221 + v241 + weight7 + math.floor(4 * scale + 0.5) + math.floor(v243 * scale + 0.5)
				local v259 = v245 + math.floor((v238 - imgH5) / 2 + 0.5) + math.floor(v244 * scale + 0.5)
				local v260 = false

				if v258 <= v1 and v1 <= v258 + imgW5 and v259 <= v2 and v2 <= v259 + imgH5 then
					v260 = true
				end

				local v261 = 0.8
				local v262 = false

				if v257 == "upgrade" then
					v262 = s9.upgradeBtnPressed and M._upgradeSlot == i7
				elseif v257 == "replace" then
					v262 = s9.changeBtnPressed and M._changeSlot == i7
				else
					v262 = s9.confirmBtnPressed and M._confirmSlot == i7
				end

				if v262 then
					v261 = 0.7
				elseif v260 then
					v261 = 0.95

					if v257 == "upgrade" and v246 then
						fn46(i7, v246, true)
					elseif v257 == "replace" and v246 then
						s9.replaceHoveringNext = true

						fn46(i7, v246, false)
					end
				end

				s9.actionBtnScales[i7] = s9.actionBtnScales[i7] or 0.8
				s9.actionBtnScales[i7] = s9.actionBtnScales[i7] + (v261 - s9.actionBtnScales[i7]) * math.min(1, v5 * 15)

				local actionBtnScales = s9.actionBtnScales[i7]

				love.graphics.push()
				love.graphics.translate(v258 + imgW5 / 2, v259 + imgH5 / 2)
				love.graphics.scale(actionBtnScales, actionBtnScales)
				love.graphics.translate(-(v258 + imgW5 / 2), -(v259 + imgH5 / 2))
				love.graphics.setColor(1, 1, 1, 1 * v29)
				love.graphics.draw(v256, v258, v259)
				love.graphics.pop()

				if _G.Controller then
					_G.Controller.badge("confirm", v256, v258 + imgW5 / 2 - imgW5 / 2 * actionBtnScales, v259 + imgH5 / 2 - imgH5 / 2 * actionBtnScales, actionBtnScales, actionBtnScales, {
						ctx = "modal",
						alpha = v260 and 1 or 0.5
					})
				end

				local weight8 = imgW5 * actionBtnScales
				local v263 = imgH5 * actionBtnScales
				local v264 = v258 + (imgW5 - weight8) / 2
				local v265 = v259 + (imgH5 - v263) / 2
				local v266 = {
					x = v264,
					y = v265,
					w = weight8,
					h = v263,
					kind = v257,
					slot = i7
				}

				table.insert(M._modalHit.buttons, v266)
			end

			love.graphics.push()

			local v267 = v221 + v241 + weight7 / 2
			local v268 = v245 + v242 + v250 / 2

			love.graphics.translate(v267, v268)

			local v269 = scale7

			love.graphics.scale(v269, v269)
			love.graphics.translate(-v267, -v268)

			if i7 <= v205 then
				if v246 and v246.icon and not v246._isPrediction then
					local v270 = fn37(M, v246.icon)

					if v270 then
						local imgW6, imgH6 = v270:getDimensions()
						local v271 = 4
						local v272 = 0

						if ui2.imprintPanel and ui2.imprintPanel.iconOffset then
							v271 = tonumber(ui2.imprintPanel.iconOffset.x) or 4
							v272 = tonumber(ui2.imprintPanel.iconOffset.y) or 0
						end

						local v273 = v221 + math.floor(v271 * scale + 0.5)
						local v274 = v245 + math.floor((v238 - imgH6) / 2) + math.floor(v272 * scale + 0.5)

						love.graphics.setColor(1, 1, 1, 1 * v29)
						love.graphics.draw(v270, v273, v274)
					end
				end
			else
				local lockedIconImage = M._lockedIconImage

				if lockedIconImage then
					local imgW7, imgH7 = lockedIconImage:getDimensions()
					local v275 = 4
					local v276 = 0

					if ui2.imprintPanel and ui2.imprintPanel.iconOffset then
						v275 = tonumber(ui2.imprintPanel.iconOffset.x) or 4
						v276 = tonumber(ui2.imprintPanel.iconOffset.y) or 0
					end

					local v277 = v221 + math.floor(v275 * scale + 0.5)
					local v278 = v245 + math.floor((v238 - imgH7) / 2) + math.floor(v276 * scale + 0.5)

					love.graphics.setColor(0.5, 0.5, 0.5, 1 * v29)
					love.graphics.draw(lockedIconImage, v277, v278)
				end
			end

			if not slotBgImage then
				local rarity2 = v246 and tostring(v246.rarity or ""):lower()
				local v279 = rarity2 == "special"
				local v280 = rarity2 == "advanced"
				local v281 = rarity2 == "rare" or rarity2 == "r"
				local v282 = rarity2 == "legendary" or rarity2 == "legend" or rarity2 == "l"
				local v283 = rarity2 == "prism" or rarity2 == "p"

				if not (i7 <= v205) then
					love.graphics.setColor(0.1, 0.1, 0.1, 0.5 * v29)
				elseif v283 then
					love.graphics.setColor(0.35294117647058826, 0.1568627450980392, 0.47058823529411764, 1 * v29)
				elseif v279 then
					love.graphics.setColor(0.44313725490196076, 0.20392156862745098, 0.3843137254901961, 1 * v29)
				elseif v282 then
					love.graphics.setColor(0.43137254901960786, 0.3333333333333333, 0.19607843137254902, 1 * v29)
				elseif v281 then
					love.graphics.setColor(0.20784313725490197, 0.29411764705882354, 0.4196078431372549, 1 * v29)
				elseif v280 then
					love.graphics.setColor(0.1568627450980392, 0.30196078431372547, 0.18823529411764706, 1 * v29)
				else
					love.graphics.setColor(0.2, 0.2, 0.2, 1 * v29)
				end

				love.graphics.rectangle("fill", v221, v245, v222, v238)

				if v254 > 0 then
					love.graphics.setBlendMode("add")
					love.graphics.setColor(1, 0.9, 0.5, v254 * 0.6 * v29)
					love.graphics.rectangle("fill", v221 - 2, v245 - 2, v222 + 4, v238 + 4)
					love.graphics.setBlendMode("alpha")
				end

				if s9.blinkSlot == i7 and unit == s9.blinkUnit and math.abs(s9.x - v16) > 2 then
					local v284 = 8
					local v285 = 0.3

					if s9.blinkTimer > 0 then
						v284 = 15
						v285 = 0.5
					end

					love.graphics.setBlendMode("add")

					local v286 = (0.5 + 0.5 * math.sin(v4 * v284)) * v285

					love.graphics.setColor(1, 0.9, 0.6, v286 * v29)
					love.graphics.rectangle("fill", v221, v245, v222, v238)
					love.graphics.setBlendMode("alpha")
				end

				if v279 then
					love.graphics.setColor(0.6509803921568628, 0.37254901960784315, 0.6039215686274509, 1 * v29)
				elseif v280 then
					love.graphics.setColor(0.2901960784313726, 0.5568627450980392, 0.34901960784313724, 1 * v29)
				else
					love.graphics.setColor(0.3, 0.3, 0.3, 1 * v29)
				end

				local prevLineWidth = love.graphics.getLineWidth()

				love.graphics.setLineWidth(1)
				love.graphics.rectangle("line", v221 + 0.5, v245 + 0.5, v222 - 1, v238 - 1)
				love.graphics.setLineWidth(prevLineWidth)
			else
				local rarity3 = v246 and tostring(v246.rarity or ""):lower()
				local v287 = rarity3 == "special"
				local v288 = rarity3 == "advanced"
				local v289 = rarity3 == "rare" or rarity3 == "r"
				local v290 = rarity3 == "legendary" or rarity3 == "legend" or rarity3 == "l"
				local v291 = rarity3 == "prism" or rarity3 == "p"
				local v292 = v287 and fn16()
				local v293 = v288 and fn17()
				local v294 = v289 and fn18()
				local v295 = v290 and fn19()
				local v296 = v291 and fn20()
				local v297 = v292 or v293 or v294 or v295 or v296

				if i7 <= v205 then
					love.graphics.setColor(1, 1, 1, 1 * v29)
				else
					love.graphics.setColor(0.5, 0.5, 0.5, 1 * v29)
				end

				if v297 then
					if v291 and v297:hasUniform("u_time") then
						local v298 = v297

						local function fn47(a2, a3)
							if v298:hasUniform(a2) then
								v298:send(a2, a3)
							end
						end

						fn47("u_time", love.timer.getTime() % 10000)
						fn47("u_uiBase", {
							0.24313725490196078,
							0.20784313725490197,
							0.27450980392156865
						})
						fn47("u_dir", {
							1,
							0.4
						})
						fn47("u_cycle", 4)
						fn47("u_scale", 2)
						fn47("u_grainScale", 3)
						fn47("u_grainAmp", 0.2)
						fn47("u_filmFreq", 2)
						fn47("u_filmAmp", 0.25)
						fn47("u_specular", 0.5)
						fn47("u_fresnelPow", 2.5)
						fn47("u_colorGain", 1.8)
						fn47("u_saturation", 1.5)
						fn47("u_mixBP", 0.32)
					end

					love.graphics.setShader(v297)
				end

				love.graphics.draw(slotBgImage, v221 + v241, v245 + v242, 0, 1, 1)

				if v297 then
					love.graphics.setShader()
				end

				if M._hoveredSlot and M._hoveredSlot.index == i7 and M._hoveredSlot.previewUpgrade then
					love.graphics.setBlendMode("add")

					local now3 = (0.5 + 0.5 * math.sin(love.timer.getTime() * 15)) * 0.4

					love.graphics.setColor(1, 1, 1, now3 * v29)

					if v297 then
						love.graphics.setShader(v297)
					end

					love.graphics.draw(slotBgImage, v221 + v241, v245 + v242, 0, 1, 1)

					if v297 then
						love.graphics.setShader()
					end

					love.graphics.setBlendMode("alpha")
				end

				if v254 > 0 then
					love.graphics.setBlendMode("add")
					love.graphics.setColor(1, 0.9, 0.5, v254 * 0.4 * v29)

					for i8 = 1, 3 do
						local v299 = 1 + i8 * 0.02 * v254

						if v297 then
							love.graphics.setShader(v297)
						end

						love.graphics.draw(slotBgImage, v221 + v241 + weight7 / 2, v245 + v242 + v250 / 2, 0, v299, v299, weight7 / 2, v250 / 2)

						if v297 then
							love.graphics.setShader()
						end
					end

					love.graphics.setColor(1, 1, 1, v254 * 0.8 * v29)

					if v297 then
						love.graphics.setShader(v297)
					end

					love.graphics.draw(slotBgImage, v221 + v241, v245 + v242, 0, 1, 1)

					if v297 then
						love.graphics.setShader()
					end

					love.graphics.setBlendMode("alpha")
				end

				if s9.blinkSlot == i7 and unit == s9.blinkUnit and math.abs(s9.x - v16) > 2 then
					local v300 = 8
					local v301 = 0.3

					if s9.blinkTimer > 0 then
						v300 = 15
						v301 = 0.5
					end

					love.graphics.setBlendMode("add")

					local v302 = (0.5 + 0.5 * math.sin(v4 * v300)) * v301

					love.graphics.setColor(1, 0.9, 0.6, v302 * v29)

					if v297 then
						love.graphics.setShader(v297)
					end

					love.graphics.draw(slotBgImage, v221 + v241, v245 + v242, 0, 1, 1)

					if v297 then
						love.graphics.setShader()
					end

					love.graphics.setBlendMode("alpha")
				end
			end

			if i7 <= v205 then
				if v246 and v246._isPrediction then
					local imprint = imprints[i7]
					local v303 = v246
					local now4 = love.timer.getTime()
					local v304 = 0.6 + 0.4 * math.abs(math.sin(now4 * 6))
					local v305 = math.floor(4 * scale + 0.5)
					local v306 = math.floor(4 * scale + 0.5)
					local v307 = fn5(font, math.floor(12 * scale + 0.5))
					local v308 = math.max(1, math.floor(v307 + 2 * scale + 0.5))
					local v309 = math.max(1, v307 + math.max(1, math.floor(5 * scale + 0.5)))
					local v310 = math.floor((v222 - v305 * 2 - v306) / 2)

					if v310 < 10 then
						v310 = 10
					end

					local v311 = v221 + v305
					local v312 = v311 + v310 + v306
					local v313 = math.floor(18 * scale + 0.5)
					local v314 = math.floor(v238 - math.floor(8 * scale + 0.5))

					if v314 < v313 then
						v313 = v314
					end

					if v313 < 10 then
						v313 = 10
					end

					local v315 = v245 + math.floor(4 * scale + 0.5)
					local v316 = v315
					local v317 = v316 + v308
					local v318 = v310 - (v313 + math.floor(4 * scale + 0.5))

					if v318 < 10 then
						v318 = 10
					end

					if v318 < math.floor(90 * scale + 0.5) then
						local v319 = math.floor(6 * scale + 0.5)
						local v320 = math.floor(6 * scale + 0.5)
						local v321 = math.floor((v238 - v320 * 2 - v319) / 2)

						if v321 < math.floor(14 * scale + 0.5) then
							v321 = math.floor(14 * scale + 0.5)
						end

						local v322 = v245 + v320
						local v323 = v322 + v321 + v319
						local v324 = math.min(v313, v321)
						local v325 = v322
						local v326 = v323
						local prevLineWidth2 = love.graphics.getLineWidth()

						love.graphics.setLineWidth(1)
						love.graphics.setColor(0.25, 0.25, 0.25, 1 * v29)

						local v327 = v322 + v321 + math.floor(v319 / 2)

						love.graphics.line(v221 + 2, v327 + 0.5, v221 + v222 - 2, v327 + 0.5)
						love.graphics.setLineWidth(prevLineWidth2)

						local v328 = v221 + v305 + v324 + math.floor(4 * scale + 0.5)
						local v329 = v221 + v222 - v305 - v328

						if v329 < 10 then
							v329 = 10
						end

						local v330 = fn27(v321 - v308, v309)

						fn40(M, imprint and imprint.icon, v221 + v305, v325, v324, 1 * v29)

						local currentGameLang = _G.currentGameLang or "ko"

						love.graphics.setColor(0.6, 0.6, 0.6, 1 * v29)
						M._printFitted(love.graphics.getFont(), imprint and Language.getImprintName(imprint.id, imprint.name, currentGameLang) or "Empty", v328, v322, v329)
						love.graphics.setColor(0.85, 0.85, 0.85, 1 * v29)

						local v331 = imprint and M.getShortIconImage(M, imprint.id)
						local v332 = v328

						if v331 then
							local imgW8, imgH8 = v331:getDimensions()

							love.graphics.setColor(1, 1, 1, 1 * v29)
							love.graphics.draw(v331, v332, v322 + v308 + math.floor((v309 - imgH8) / 2))

							v332 = v332 + imgW8 + math.floor(2 * scale + 0.5)
						end

						love.graphics.setColor(0.85, 0.85, 0.85, 1 * v29)
						fn26(font, imprint and Language.getImprintShortDesc(imprint.id, imprint.shortDesc, currentGameLang) or "", v332, v322 + v308, v329 - (v332 - v328), v309, v330)
						fn40(M, v303 and v303.icon, v221 + v305, v326, v324, 1 * v29)
						love.graphics.setColor(0.4, 1, 0.4, v304 * v29)
						M._printFitted(love.graphics.getFont(), v303 and Language.getImprintName(v303.id, v303.name, currentGameLang) or "Empty", v328, v323, v329)
						love.graphics.setColor(0.9, 0.9, 0.9, 1 * v29)

						local v333 = v303 and M.getShortIconImage(M, v303.id)
						local v334 = v328

						if v333 then
							local imgW9, imgH9 = v333:getDimensions()

							love.graphics.setColor(1, 1, 1, 1 * v29)
							love.graphics.draw(v333, v334, v323 + v308 + math.floor((v309 - imgH9) / 2))

							v334 = v334 + imgW9 + math.floor(2 * scale + 0.5)
						end

						love.graphics.setColor(0.9, 0.9, 0.9, 1 * v29)
						fn26(font, v303 and Language.getImprintShortDesc(v303.id, v303.shortDesc, currentGameLang) or "", v334, v323 + v308, v329 - (v334 - v328), v309, v330)
					else
						local prevLineWidth3 = love.graphics.getLineWidth()

						love.graphics.setLineWidth(1)
						love.graphics.setColor(0.25, 0.25, 0.25, 1 * v29)

						local v335 = v221 + math.floor(v222 / 2)

						love.graphics.line(v335 + 0.5, v245 + 2, v335 + 0.5, v245 + v238 - 2)
						love.graphics.setLineWidth(prevLineWidth3)
						fn40(M, imprint and imprint.icon, v311, v315, v313, 1 * v29)

						local v336 = v311 + v313 + math.floor(6 * scale + 0.5)
						local currentGameLang2 = _G.currentGameLang or "ko"
						local imprintName = imprint and Language.getImprintName(imprint.id, imprint.name, currentGameLang2) or "Empty"
						local v337 = imprint and Language.getImprintShortDesc(imprint.id, imprint.shortDesc, currentGameLang2) or ""

						love.graphics.setColor(0.6, 0.6, 0.6, 1 * v29)
						M._printFitted(love.graphics.getFont(), imprintName, v336, v316, v318)
						love.graphics.setColor(0.85, 0.85, 0.85, 1 * v29)

						local v338 = v245 + v238 - v317 - math.floor(4 * scale + 0.5)
						local v339 = fn27(v338, v309)
						local v340 = imprint and M.getShortIconImage(M, imprint.id)
						local v341 = v336

						if v340 then
							local imgW10, imgH10 = v340:getDimensions()

							love.graphics.setColor(1, 1, 1, 1 * v29)
							love.graphics.draw(v340, v341, v317 + math.floor((v309 - imgH10) / 2))

							v341 = v341 + imgW10 + math.floor(2 * scale + 0.5)
						end

						love.graphics.setColor(0.85, 0.85, 0.85, 1 * v29)
						fn26(font, v337, v341, v317, v318 - (v341 - v336), v309, v339)
						fn40(M, v303 and v303.icon, v312, v315, v313, 1 * v29)

						local v342 = v312 + v313 + math.floor(6 * scale + 0.5)
						local imprintName2 = v303 and Language.getImprintName(v303.id, v303.name, currentGameLang2) or "Empty"
						local v343 = v303 and Language.getImprintShortDesc(v303.id, v303.shortDesc, currentGameLang2) or ""

						love.graphics.setColor(0.4, 1, 0.4, v304 * v29)
						M._printFitted(love.graphics.getFont(), imprintName2, v342, v316, v318)
						love.graphics.setColor(0.9, 0.9, 0.9, 1 * v29)

						local v344 = v303 and M.getShortIconImage(M, v303.id)
						local v345 = v342

						if v344 then
							local imgW11, imgH11 = v344:getDimensions()

							love.graphics.setColor(1, 1, 1, 1 * v29)
							love.graphics.draw(v344, v345, v317 + math.floor((v309 - imgH11) / 2))

							v345 = v345 + imgW11 + math.floor(2 * scale + 0.5)
						end

						love.graphics.setColor(0.9, 0.9, 0.9, 1 * v29)
						fn26(font, v343, v345, v317, v318 - (v345 - v342), v309, v339)
					end

					if ctx and ctx.replaceUI then
						local replaceSlot = tonumber(ctx.replaceSlot) or tonumber(ctx.predictionSlot) or i7
						local v346 = ctx.replaceMode == "keep" and "keep" or "replace"
						local v347 = math.floor(14 * scale + 0.5)
						local v348 = math.floor(4 * scale + 0.5)
						local v349 = v245 + v238 - v347 - v348
						local v350 = v221 + v348
						local v351 = v222 - v348 * 2

						if v351 > 20 and v349 >= v245 + v348 then
							local weight9 = math.floor(16 * scale + 0.5)

							if weight9 < 12 then
								weight9 = 12
							end

							local v352 = math.floor(3 * scale + 0.5)
							local v353 = math.floor(6 * scale + 0.5)
							local weight10 = math.floor(50 * scale + 0.5)

							if weight10 < 38 then
								weight10 = 38
							end

							if v351 < weight9 * v205 + v352 * (v205 - 1) + v353 + weight10 * 2 + v352 then
								weight10 = math.max(34, math.floor((v351 - weight9 * v205 - v352 * (v205 - 1) - v353 - v352) / 2))
							end

							M._hit = {
								active = true,
								slots = {}
							}

							local v354 = v350

							for i9 = 1, v205 do
								local v355 = {
									x = v354,
									y = v349,
									w = weight9,
									h = v347,
									slot = i9
								}

								table.insert(M._hit.slots, v355)

								local v356 = i9 == replaceSlot

								love.graphics.setColor(0.15, 0.15, 0.15, 0.85 * v29)
								love.graphics.rectangle("fill", v355.x, v355.y, v355.w, v355.h)
								love.graphics.setColor(v356 and 0.9 or 0.4, v356 and 0.9 or 0.4, v356 and 0.9 or 0.4, 1 * v29)
								love.graphics.rectangle("line", v355.x + 0.5, v355.y + 0.5, v355.w - 1, v355.h - 1)
								love.graphics.setColor(0.9, 0.9, 0.9, 1 * v29)
								love.graphics.printf(tostring(i9), v355.x, v355.y + math.floor((v347 - v307) / 2 + 0.5), v355.w, "center")

								v354 = v354 + weight9 + v352
							end

							local v357 = v354 + v353
							local rect = {
								x = v357,
								y = v349,
								w = weight10,
								h = v347
							}
							local v358 = v357 + weight10 + v352
							local rect2 = {
								x = v358,
								y = v349,
								w = weight10,
								h = v347
							}

							M._hit.replaceBtn = rect
							M._hit.keepBtn = rect2

							local function fn48(rect3, a2, a3)
								love.graphics.setColor(0.15, 0.15, 0.15, 0.85 * v29)
								love.graphics.rectangle("fill", rect3.x, rect3.y, rect3.w, rect3.h)
								love.graphics.setColor(a3 and 0.9 or 0.4, a3 and 0.9 or 0.4, a3 and 0.9 or 0.4, 1 * v29)
								love.graphics.rectangle("line", rect3.x + 0.5, rect3.y + 0.5, rect3.w - 1, rect3.h - 1)
								love.graphics.setColor(0.9, 0.9, 0.9, 1 * v29)
								love.graphics.printf(a2, rect3.x + 2, rect3.y + math.floor((v347 - v307) / 2 + 0.5), rect3.w - 4, "center")
							end

							fn48(rect, Language.getText("imprint_mode_replace", _G.currentGameLang or "ko"), v346 == "replace")
							fn48(rect2, Language.getText("imprint_mode_keep", _G.currentGameLang or "ko"), v346 == "keep")
						end
					end
				else
					if math.floor(18 * scale + 0.5) > math.floor(v238 - 6 * scale) then
						local v359 = math.max(10, math.floor(v238 - 6 * scale))
					end

					if not v246 then
						local v360 = fn15()
						local prevFont3 = love.graphics.getFont()

						if v360 then
							love.graphics.setFont(v360)
						end

						love.graphics.setColor(0.9, 0.9, 0.9, 1 * v29)

						local text2 = Language.getText("imprint_empty_slot", _G.currentGameLang or "ko")
						local v361 = 40
						local v362 = -7

						if ui2.imprintPanel and ui2.imprintPanel.emptyText then
							v361 = tonumber(ui2.imprintPanel.emptyText.offsetX) or 40
							v362 = tonumber(ui2.imprintPanel.emptyText.offsetY) or -7
						end

						love.graphics.print(text2, v221 + math.floor(v361 * scale + 0.5), v245 + math.floor(v238 / 2 + v362 * scale))

						if v360 then
							love.graphics.setFont(prevFont3)
						end
					else
						local v363 = fn15()
						local prevFont4 = love.graphics.getFont()

						do
							local font2 = v363 or ui2 and ui2.font or prevFont4

							if v363 then
								love.graphics.setFont(v363)
							end

							local v364 = fn5(font2, 12)
							local v365 = 32

							if v246.icon then
								local v366 = fn37(M, v246.icon)

								if v366 then
									v365 = v366:getWidth()
								end
							end

							local v367 = 8
							local v368 = 3
							local v369 = 8
							local v370 = 4

							if ui2.imprintPanel then
								if ui2.imprintPanel.imprintName then
									v367 = tonumber(ui2.imprintPanel.imprintName.offsetX) or 8
									v368 = tonumber(ui2.imprintPanel.imprintName.offsetY) or 3
								end

								if ui2.imprintPanel.imprintDesc then
									v369 = tonumber(ui2.imprintPanel.imprintDesc.offsetX) or 8
									v370 = tonumber(ui2.imprintPanel.imprintDesc.gapY) or 4
								end
							end

							local v371 = v221 + v365 + math.floor(v367 * scale + 0.5)
							local v372 = v245 + math.floor(v368 * scale + 0.5)
							local v373 = 1
							local level = v246.level or 1

							if M._hoveredSlot and M._hoveredSlot.index == i7 and M._hoveredSlot.previewUpgrade then
								v373 = 0.4 + 0.6 * (0.5 + 0.5 * math.sin(love.timer.getTime() * 15))
								level = level + 1
							end

							local imprintName3 = Language.getImprintName(v246.id, v246.name or "Unknown Imprint", _G.currentGameLang or "ko")
							local text3 = " " .. fn23(level)

							love.graphics.setColor(1, 0.9, 0.5, 1 * v29)

							local v374 = v221 + v222 - v371 - math.floor(8 * scale + 0.5) - fn4(font2, text3)
							local v375 = M._printFitted(font2, imprintName3, v371, v372, v374)

							love.graphics.setColor(1, 0.9, 0.5, v373 * v29)
							love.graphics.print(text3, v371 + v375, v372)

							local v376 = v221 + v365 + math.floor(v369 * scale + 0.5)
							local v377 = v372 + v364 + math.floor(v370 * scale + 0.5)
							local v378 = v221 + v222 - v376 - math.floor(4 * scale + 0.5)

							if v378 < 10 then
								v378 = 10
							end

							local v379 = math.max(1, v364 + math.max(1, math.floor(5 * scale + 0.5)))
							local v380 = v245 + v238 - v377 - math.floor(3 * scale + 0.5)
							local v381 = fn27(v380, v379)

							love.graphics.setColor(0.9, 0.9, 0.9, 1 * v29)

							local shortIconImage = M.getShortIconImage(M, v246.id)
							local v382 = v376

							if shortIconImage then
								local imgW12, imgH12 = shortIconImage:getDimensions()
								local v383 = v376
								local v384 = v377 + math.floor((v379 - imgH12) / 2)

								love.graphics.setColor(1, 1, 1, 1 * v29)
								love.graphics.draw(shortIconImage, v383, v384)

								v382 = v382 + imgW12 + math.floor(2 * scale + 0.5)
							end

							love.graphics.setColor(0.9, 0.9, 0.9, 1 * v29)
							fn26(font2, Language.getImprintShortDesc(v246.id, v246.shortDesc or "", _G.currentGameLang or "ko"), v382, v377, v378 - (v382 - v376), v379, v381)
						end

						if v363 then
							love.graphics.setFont(prevFont4)
						end
					end
				end
			else
				local v385 = fn15()
				local prevFont5 = love.graphics.getFont()

				if v385 then
					love.graphics.setFont(v385)
				end

				love.graphics.setColor(0.7, 0.7, 0.7, 1 * v29)

				local text4 = Language.getText("imprint_locked", _G.currentGameLang or "ko")
				local v386 = 42
				local v387 = -7

				if ui2.imprintPanel and ui2.imprintPanel.lockedText then
					v386 = tonumber(ui2.imprintPanel.lockedText.offsetX) or 42
					v387 = tonumber(ui2.imprintPanel.lockedText.offsetY) or -7
				end

				love.graphics.print(text4, v221 + math.floor(v386 * scale + 0.5), v245 + math.floor(v238 / 2 + v387 * scale))

				if v385 then
					love.graphics.setFont(prevFont5)
				end
			end

			love.graphics.pop()
			love.graphics.pop()
		end
	end

	local randomOptions = unit.randomOptions or unit.meta and unit.meta.randomOptions or unit.rosterSpawnMeta and unit.rosterSpawnMeta.randomOptions

	if not randomOptions then
		local randomOption2 = unit.randomOption or unit.meta and unit.meta.randomOption or unit.rosterSpawnMeta and unit.rosterSpawnMeta.randomOption

		if randomOption2 then
			randomOptions = {
				randomOption2
			}
		end
	end

	local randomOption3 = ui2.imprintPanel and ui2.imprintPanel.randomOption or nil
	local v388 = v27 + fn24((randomOption3 and randomOption3.x or 168) * scale)
	local v389 = v28 + fn24((randomOption3 and randomOption3.y or 24) * scale)
	local weight11 = fn24((randomOption3 and randomOption3.size or 22) * scale)
	local v390 = fn24((randomOption3 and randomOption3.gap or 4) * scale)
	local maxSlots = math.max(1, math.floor(tonumber(randomOption3 and randomOption3.maxSlots or 5) or 5))

	for i10 = 1, maxSlots do
		local v391 = randomOptions and randomOptions[i10]

		if v391 then
			local v392 = Randomoption and Randomoption.getIconPath and Randomoption.getIconPath(v391)

			if v392 then
				local v393 = fn37(M, v392)

				if v393 then
					M._roHoverProgs = M._roHoverProgs or {}
					M._roHoverProgs[i10] = M._roHoverProgs[i10] or 0

					local v394 = tonumber(v3 or 0) == i10 and 1 or 0
					local roHoverProgs = M._roHoverProgs[i10]
					local v395 = 12

					M._roHoverProgs[i10] = roHoverProgs + (v394 - roHoverProgs) * math.min((v5 or 0.016) * v395, 1)

					local v396 = 1 + 0.15 * M._roHoverProgs[i10]
					local imgW13, imgH13 = v393:getDimensions()
					local v397 = weight11 / Randomoption.iconCanvasSize * v396
					local v398 = v388 + (i10 - 1) * (weight11 + v390)
					local v399 = math.floor(v398 + weight11 * 0.5)
					local v400 = math.floor(v389 + weight11 * 0.5)
					local v401 = imgW13 * 0.5
					local v402 = imgH13 * 0.5
					local v403 = fn32(v391.rarity)

					if v403 == "legendary" then
						local v404 = fn11()
						local v405 = fn12()

						if v404 and v405 then
							local prevShader = love.graphics.getShader()
							local prevBlend4, prevAlphaMode4 = love.graphics.getBlendMode()

							love.graphics.setShader(v404)
							love.graphics.setBlendMode("add", "alphamultiply")

							local v406 = {
								0.99,
								0.82,
								0.18
							}

							v404:send("glowColor", {
								v406[1],
								v406[2],
								v406[3],
								0.55 * v29
							})

							local v407 = weight11 * 1.7 * v396

							love.graphics.draw(v405, v399, v400, 0, v407, v407, 0.5, 0.5)
							love.graphics.setShader(prevShader)
							love.graphics.setBlendMode(prevBlend4, prevAlphaMode4)
						end
					end

					local v408 = fn10()

					if v408 then
						v408:send("texelStep", {
							1 / imgW13,
							1 / imgH13
						})

						local randomOption4 = ui2 and ui2.imprintPanel and ui2.imprintPanel.randomOption
						local outlineColor2 = randomOption4 and randomOption4.outlineColor or {
							0.55,
							0.48,
							0.43,
							1
						}
						local gTutorial = rawget(_G, "Tutorial")
						local v409 = gTutorial and gTutorial.getTraitIconPulse and gTutorial.getTraitIconPulse()

						if v409 then
							v408:send("outlineColor", {
								1,
								1,
								1,
								v409.alpha * v29
							})
						else
							v408:send("outlineColor", {
								outlineColor2[1],
								outlineColor2[2],
								outlineColor2[3],
								(outlineColor2[4] or 1) * v29
							})
						end

						v408:send("threshold", 0.05)
						v408:send("radiusPx", v409 and v409.radius or 1.15)
						love.graphics.setShader(v408)
						love.graphics.draw(v393, v399, v400, 0, v397, v397, v401, v402)
						love.graphics.setShader()
					end

					love.graphics.setColor(1, 1, 1, 1 * v29)
					love.graphics.draw(v393, v399, v400, 0, v397, v397, v401, v402)

					if v391 and v391.rarity and _G.Render and _G.Render.drawLegendarySpriteEffects then
						local v410 = v403

						if v410 == "rare" or v410 == "legendary" or v410 == "advanced" then
							_G.Render.drawLegendarySpriteEffects(ui2, v391, v393, nil, v399, v400, v397, v397, 0, v401, v402)
						elseif v410 == "prism" and _G.Render.getPrismFoilShader then
							local v411 = _G.Render.getPrismFoilShader()

							if v411 then
								local jackpotRainbow = ui2 and ui2.battle and (ui2.battle.jackpotFoil or ui2.battle.jackpotRainbow) or {}
								local v412 = jackpotRainbow.alpha ~= nil and jackpotRainbow.alpha or 0.32
								local prevShader2 = love.graphics.getShader()
								local prevBlend5, prevAlphaMode5 = love.graphics.getBlendMode()

								love.graphics.setShader(v411)

								local v413 = (jackpotRainbow.angleDeg or 20) * math.pi / 180
								local cosA = math.cos(v413)
								local sinA = math.sin(v413)
								local cycleSec = jackpotRainbow.cycleSec or 4

								v411:send("u_time", _G.Render.getPhasedSweepTime(love.timer.getTime(), v391, cycleSec))
								v411:send("u_alpha", v412 * (v29 or 1))
								v411:send("u_dir", {
									cosA,
									sinA
								})
								v411:send("u_cycle", cycleSec)
								v411:send("u_scale", jackpotRainbow.scale or 2.5)

								local grain = jackpotRainbow.grain or {}
								local film = jackpotRainbow.film or {}

								v411:send("u_grainScale", grain.scale or 3)
								v411:send("u_grainAmp", grain.amp or 0.2)
								v411:send("u_filmFreq", film.freq or 2)
								v411:send("u_filmAmp", film.amp or 0.25)
								v411:send("u_specular", jackpotRainbow.specular or 0.35)
								v411:send("u_fresnelPow", jackpotRainbow.fresnelPow or 2.5)
								v411:send("u_colorGain", jackpotRainbow.colorGain or 1)
								v411:send("u_saturation", jackpotRainbow.saturation or 1)
								v411:send("u_mixBP", jackpotRainbow.mixBP or 0.55)
								v411:send("u_frameUV", {
									0,
									0,
									1,
									1
								})
								love.graphics.setColor(1, 1, 1, v29 or 1)

								if prevAlphaMode5 ~= nil then
									love.graphics.setBlendMode("add", "alphamultiply")
								else
									love.graphics.setBlendMode("add")
								end

								love.graphics.draw(v393, v399, v400, 0, v397, v397, v401, v402)
								love.graphics.setColor(1, 1, 1, 1)
								love.graphics.setShader(prevShader2)

								if prevAlphaMode5 ~= nil then
									love.graphics.setBlendMode(prevBlend5, prevAlphaMode5)
								else
									love.graphics.setBlendMode(prevBlend5)
								end
							end
						end
					end

					love.graphics.setColor(1, 1, 1, 1)

					M._padOptionRects = M._padOptionRects or {}
					M._padOptionRects[#M._padOptionRects + 1] = {
						x = v398,
						y = v389,
						w = weight11,
						h = weight11
					}

					if not M._hoveredRandomOption and v398 <= v1 and v1 <= v398 + weight11 and v389 <= v2 and v2 <= v389 + weight11 then
						M._hoveredRandomOption = {
							option = v391,
							anchor = {
								source = "imprint",
								x = v398,
								y = v389,
								w = weight11,
								h = weight11,
								index = i10
							},
							sym = unit and unit.sym or "W"
						}
					end
				end
			end
		end
	end

	local rank2 = unit.rank or 1
	local v414 = unit.jackpot5th == true and "prism" or unit.grade or "normal"
	local rankThresholds2 = Constants.evolution.rankThresholds[v414]
	local v415 = rank2 + 1
	local v416

	v416 = rankThresholds2 and rankThresholds2[v415]

	if false then
		local v417 = fn44()
		local v418 = 1.5

		if v417 then
			v417:setFilter("nearest", "nearest")
			love.graphics.setFont(v417)
		end

		love.graphics.setColor(0.9, 0.9, 0.9, 1 * v29)

		local v419 = v221 + 8
		local v420 = v240 + fn24(4 * scale) + 16

		love.graphics.print(label, math.floor(v419), math.floor(v420), 0, v418, v418)
	end

	if not v6 and math.abs(s9.x - v16) < 1 and math.abs(s9.v) < 1 then
		s9.lastUnit = nil
		s9.holdTimer = 0
		s9.blinkTimer = 0
		s9.blinkSlot = nil

		for i11 = 1, 5 do
			s9.impactScales[i11] = 0
			s9.floatOffsets[i11] = 0
		end
	end
end

function M.isSkillFrameHovered(a1, a2)
	local skillFrameRect = M._skillFrameRect

	if not skillFrameRect or not a1 or not a2 then
		return false
	end

	local now = love.timer and love.timer.getTime and love.timer.getTime() or 0

	if skillFrameRect.drawnAt and now - skillFrameRect.drawnAt > 0.25 then
		return false
	end

	return a1 >= skillFrameRect.x and a1 <= skillFrameRect.x + skillFrameRect.w and a2 >= skillFrameRect.y and a2 <= skillFrameRect.y + skillFrameRect.h
end

function M.isPanelHovered(mx, my)
	local panelRect = M._panelRect

	if not panelRect or not mx or not my then
		return false
	end

	local now = love.timer and love.timer.getTime and love.timer.getTime() or 0

	if panelRect.drawnAt and now - panelRect.drawnAt > 0.25 then
		return false
	end

	local awakeningRuneRect = M._awakeningRuneRect

	if awakeningRuneRect and (not awakeningRuneRect.drawnAt or not (now - awakeningRuneRect.drawnAt > 0.25)) and require("src.ui.flow").awakening.hitRunes(awakeningRuneRect, mx, my) then
		return true
	end

	return pointInRect(mx, my, panelRect)
end

function M.getHoveredSlot()
	return M._hoveredSlot
end

return M
