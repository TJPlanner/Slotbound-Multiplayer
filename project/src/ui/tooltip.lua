if jit then
	jit.off(true, true)
end

local M = {}
local Power = require("src.game.power")
local Constants = require("src.data.constants")
local Imprint = require("src.ui.imprint")
local Language = require("src.data.language")
local Faction = require("src.data.faction")

local function fn1(a1)
	if not a1 then
		return "normal"
	end

	a1 = a1:lower()

	if a1 == "special" then
		return "special"
	end

	if a1 == "rare" or a1 == "r" then
		return "rare"
	end

	if a1 == "advanced" or a1 == "a" then
		return "advanced"
	end

	if a1 == "legendary" or a1 == "legend" or a1 == "l" then
		return "legendary"
	end

	if a1 == "prism" or a1 == "p" then
		return "prism"
	end

	return "normal"
end

local function fn2(a1)
	if not Imprint or not Imprint.getImprintFromUnit then
		return nil
	end

	return Imprint.getImprintFromUnit(a1)
end

M.getImprintDefFromUnit = fn2

local function fn3(a1, a2)
	if not a1 or not a2 or not a1.imprints then
		return false
	end

	for k, v in pairs(a1.imprints) do
		if v and v.id == a2.id then
			return true
		end
	end

	return false
end

local s1

local function fn4(a1)
	local v1 = tonumber(a1 or 1) or 1

	if v1 == 2 then
		return {
			0.6,
			1,
			0.6,
			1
		}
	end

	if v1 == 3 then
		return {
			0.6,
			0.75,
			1,
			1
		}
	end

	if v1 == 4 then
		return {
			1,
			0.75,
			0.3,
			1
		}
	end

	if v1 >= 5 then
		return "prism"
	end

	return nil
end

local s2

local function fn5()
	if s2 ~= nil then
		return s2 or nil
	end

	local ok, res = pcall(love.graphics.newShader, "    vec4 effect(vec4 color, Image texture, vec2 texture_coords, vec2 screen_coords){\n      vec4 t = Texel(texture, texture_coords);\n      return vec4(color.rgb, t.a * color.a);\n    }\n  ")

	s2 = ok and res and res or false

	return s2 or nil
end

local s3

local function fn6()
	if s3 then
		return s3
	end

	local v1 = "    extern number u_time;     // seconds\n    extern number u_alpha;    // overlay opacity (0..1), masked by sprite alpha\n    extern vec2   u_dir;      // normalized drift direction in UV space\n    extern number u_cycle;    // seconds per full color cycle (3..5)\n    extern number u_scale;    // spatial scale of pattern\n    extern number u_grainScale; // grain density (screen-space)\n    extern number u_grainAmp; // grain strength (0..1)\n    extern number u_filmFreq; // thin-film interference frequency\n    extern number u_filmAmp;  // thin-film amplitude\n    extern number u_specular; // metallic/specular band strength\n    extern number u_fresnelPow; // fresnel shaping power (>=1)\n    extern vec4   u_frameUV;  // {minU, minV, sizeU, sizeV}; for full images use {0,0,1,1}\n    extern number u_colorGain; // overall color gain (1.0 = neutral)\n    extern number u_saturation; // color saturation multiplier (1.0 = neutral)\n    extern number u_mixBP;    // mix factor between wide and blue-purple palette (0..1)\n\n    vec3 palette(float x, vec3 a, vec3 b, vec3 c, vec3 d){\n      return a + b * cos(6.28318 * (c * x + d));\n    }\n    float hash(vec2 p){\n      return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);\n    }\n    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc){\n      vec4 base = Texel(tex, tc) * color; // includes source alpha\n      if (base.a <= 0.001) return vec4(0.0);\n      float alpha = clamp(u_alpha, 0.0, 1.0) * base.a;\n      if (alpha <= 0.0) return vec4(0.0);\n\n      vec2 dir = u_dir;\n      if (length(dir) < 0.001) dir = vec2(0.94, 0.34);\n      else dir = normalize(dir);\n      vec2 ortho = vec2(-dir.y, dir.x);\n      vec2 tcL = tc;\n      if (u_frameUV.z > 0.0 && u_frameUV.w > 0.0){\n        tcL = (tc - u_frameUV.xy) / u_frameUV.zw;\n        tcL = clamp(tcL, 0.0, 1.0);\n      }\n      float u = dot(tcL, dir) * u_scale + (u_time / max(u_cycle, 0.001));\n      float v = dot(tcL, ortho) * u_scale;\n      float grainLine = abs(sin(dot(tcL, ortho) * u_grainScale));\n      float grainNoise = hash(tcL * 97.0 + vec2(13.3,7.7));\n      float grain = mix(grainLine, grainNoise, 0.25);\n      float film = u_filmAmp * (0.5 + 0.5 * sin(6.28318 * (u * u_filmFreq + grainNoise * 0.15)));\n      float x = u + film;\n      vec3 colBP = palette(x,\n        vec3(0.55, 0.50, 0.58),\n        vec3(0.25, 0.20, 0.28),\n        vec3(1.00, 1.00, 1.00),\n        vec3(0.10, 0.43, 0.78)\n      );\n      vec3 colWide = palette(u, vec3(0.52), vec3(0.12), vec3(1.0), vec3(0.00, 0.33, 0.66));\n      vec3 foil = mix(colWide, colBP, clamp(u_mixBP, 0.0, 1.0));\n      float band = 0.5 + 0.5 * sin(6.28318 * (u * 0.05 + v * 0.03));\n      float fres = pow(0.5 + 0.5 * sin(6.28318 * v * 0.10), max(1.0, u_fresnelPow));\n      float spec = u_specular * band * (0.2 + 0.8 * fres) * 0.15;\n      float grainMul = 1.0 + u_grainAmp * (grain * 0.15 - 0.03);\n      vec3 outRGB = foil * grainMul + spec;\n      // Apply saturation boost and color gain (icon-sized legibility)\n      float Y = dot(outRGB, vec3(0.2126, 0.7152, 0.0722));\n      outRGB = mix(vec3(Y), outRGB, max(0.0, u_saturation));\n      outRGB *= max(0.0, u_colorGain);\n      return vec4(outRGB, alpha);\n    }\n  "

	s3 = love.graphics.newShader(v1)

	return s3
end

local s4

local function fn7()
	if s4 then
		return s4
	end

	local v1 = "    extern number u_time;     // seconds\n    extern number u_alpha;    // overlay opacity (0..1), masked by sprite alpha\n    extern vec2   u_dir;      // normalized drift direction in UV space\n    extern number u_cycle;    // seconds per full color cycle (3..5)\n    extern number u_scale;    // spatial scale of pattern\n    extern number u_grainScale; // grain density (screen-space)\n    extern number u_grainAmp; // grain strength (0..1)\n    extern number u_filmFreq; // thin-film interference frequency\n    extern number u_filmAmp;  // thin-film amplitude\n    extern number u_specular; // metallic/specular band strength\n    extern number u_fresnelPow; // fresnel shaping power (>=1)\n    extern vec4   u_frameUV;  // {minU, minV, sizeU, sizeV}; for full images use {0,0,1,1}\n    extern number u_colorGain; // overall color gain (1.0 = neutral)\n    extern number u_saturation; // color saturation multiplier (1.0 = neutral)\n    extern number u_mixBP;    // mix factor between wide and blue-purple palette (0..1)\n\n    vec3 palette(float x, vec3 a, vec3 b, vec3 c, vec3 d){\n      return a + b * cos(6.28318 * (c * x + d));\n    }\n    float hash(vec2 p){\n      return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);\n    }\n    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc){\n      // IMPORTANT: treat input as an ALPHA MASK (text canvas). Only alpha matters.\n      float maskA = Texel(tex, tc).a;\n      if (maskA <= 0.001) return vec4(0.0);\n      float alpha = clamp(u_alpha, 0.0, 1.0) * maskA;\n      if (alpha <= 0.0) return vec4(0.0);\n\n      vec2 dir = u_dir;\n      if (length(dir) < 0.001) dir = vec2(0.94, 0.34);\n      else dir = normalize(dir);\n      vec2 ortho = vec2(-dir.y, dir.x);\n      vec2 tcL = tc;\n      if (u_frameUV.z > 0.0 && u_frameUV.w > 0.0){\n        tcL = (tc - u_frameUV.xy) / u_frameUV.zw;\n        tcL = clamp(tcL, 0.0, 1.0);\n      }\n      float u = dot(tcL, dir) * u_scale + (u_time / max(u_cycle, 0.001));\n      float v = dot(tcL, ortho) * u_scale;\n      float grainLine = abs(sin(dot(tcL, ortho) * u_grainScale));\n      float grainNoise = hash(tcL * 97.0 + vec2(13.3,7.7));\n      float grain = mix(grainLine, grainNoise, 0.25);\n      float film = u_filmAmp * (0.5 + 0.5 * sin(6.28318 * (u * u_filmFreq + grainNoise * 0.15)));\n      float x = u + film;\n      vec3 colBP = palette(x,\n        vec3(0.55, 0.50, 0.58),\n        vec3(0.25, 0.20, 0.28),\n        vec3(1.00, 1.00, 1.00),\n        vec3(0.10, 0.43, 0.78)\n      );\n      vec3 colWide = palette(u, vec3(0.52), vec3(0.12), vec3(1.0), vec3(0.00, 0.33, 0.66));\n      vec3 foil = mix(colWide, colBP, clamp(u_mixBP, 0.0, 1.0));\n      float band = 0.5 + 0.5 * sin(6.28318 * (u * 0.05 + v * 0.03));\n      float fres = pow(0.5 + 0.5 * sin(6.28318 * v * 0.10), max(1.0, u_fresnelPow));\n      float spec = u_specular * band * (0.2 + 0.8 * fres) * 0.15;\n      float grainMul = 1.0 + u_grainAmp * (grain * 0.15 - 0.03);\n      vec3 outRGB = foil * grainMul + spec;\n      float Y = dot(outRGB, vec3(0.2126, 0.7152, 0.0722));\n      outRGB = mix(vec3(Y), outRGB, max(0.0, u_saturation));\n      outRGB *= max(0.0, u_colorGain);\n      // Premultiply to guarantee no color outside the mask.\n      return vec4(outRGB * alpha, alpha);\n    }\n  "

	s4 = love.graphics.newShader(v1)

	return s4
end

local function fn8(a1)
	return math.floor(a1 or 0)
end

local function fn9(a1)
	return ({
		"I",
		"II",
		"III",
		"IV",
		"V"
	})[tonumber(a1) or 1] or tostring(a1)
end

local function fn10(font, a1, scale)
	if not font then
		return 0
	end

	return font:getWidth(a1 or "") * (scale or 1)
end

local s5 = {
	{
		text = "[장난]",
		color = {
			1,
			0.45,
			0.24,
			1
		}
	},
	{
		text = "[PRANK]",
		color = {
			1,
			0.45,
			0.24,
			1
		}
	},
	{
		text = "[いたずら]",
		color = {
			1,
			0.45,
			0.24,
			1
		}
	},
	{
		text = "[恶作剧]",
		color = {
			1,
			0.45,
			0.24,
			1
		}
	},
	{
		text = "[응원]",
		color = {
			0.35,
			1,
			0.58,
			1
		}
	},
	{
		text = "[CHEER]",
		color = {
			0.35,
			1,
			0.58,
			1
		}
	},
	{
		text = "[応援]",
		color = {
			0.35,
			1,
			0.58,
			1
		}
	},
	{
		text = "[助威]",
		color = {
			0.35,
			1,
			0.58,
			1
		}
	}
}

local function fn11(a1, a2, valueColor, a3, fn, fn43)
	a1 = tostring(a1 or "")

	local v1 = 1

	while v1 <= #a1 do
		local v2
		local v3
		local v4

		for i, item in ipairs(s5) do
			local v5, v6 = a1:find(item.text, v1, true)

			if v5 and (not v2 or v5 < v2) then
				v2, v3, v4 = v5, v6, item.color
			end
		end

		if not v2 then
			local v7 = a1:sub(v1)

			if v7 ~= "" then
				fn43(v7, valueColor, a2, a3)

				a2 = a2 + fn(v7)
			end

			break
		end

		if v1 < v2 then
			local v8 = a1:sub(v1, v2 - 1)

			fn43(v8, valueColor, a2, a3)

			a2 = a2 + fn(v8)
		end

		local v9 = a1:sub(v2, v3)

		fn43(v9, v4, a2, a3)

		a2 = a2 + fn(v9)
		v1 = v3 + 1
	end

	return a2
end

local function fn12(font, scale)
	if not font then
		return 0
	end

	return font:getHeight() * (scale or 1)
end

local function fn13(a1, a2, a3, a4)
	if not a1 or not a2 or not love or not love.graphics or not love.graphics.newCanvas then
		return nil
	end

	a3 = tostring(a3 or "")

	if a3 == "" then
		return nil
	end

	a4 = a4 or 1

	local v1 = math.max(1, math.floor(a2:getWidth(a3) * a4 + 0.5))
	local v2 = math.max(1, math.floor(a2:getHeight() * a4 + 0.5))
	local titleMaskCache = a1._titleMaskCache

	if not titleMaskCache then
		titleMaskCache = {}
		a1._titleMaskCache = titleMaskCache
	end

	local titleMaskCanvas = a1._titleMaskCanvas

	if not titleMaskCanvas or titleMaskCache.w ~= v1 or titleMaskCache.h ~= v2 or titleMaskCache.text ~= a3 or titleMaskCache.scale ~= a4 or titleMaskCache.font ~= a2 then
		if not titleMaskCanvas or titleMaskCache.w ~= v1 or titleMaskCache.h ~= v2 then
			if titleMaskCanvas then
				titleMaskCanvas:release()
			end

			titleMaskCanvas = love.graphics.newCanvas(v1, v2)
			a1._titleMaskCanvas = titleMaskCanvas
		end

		titleMaskCache.w, titleMaskCache.h, titleMaskCache.text, titleMaskCache.scale, titleMaskCache.font = v1, v2, a3, a4, a2

		love.graphics.push("all")
		love.graphics.setCanvas(titleMaskCanvas)
		love.graphics.clear(0, 0, 0, 0)
		love.graphics.setFont(a2)
		love.graphics.setColor(1, 1, 1, 1)
		love.graphics.print(a3, 0, 0, 0, a4, a4)
		love.graphics.pop()
	end

	return titleMaskCanvas
end

local function fn14(a1)
	a1 = a1:gsub("#", "")

	local v1 = tonumber(a1:sub(1, 2), 16) / 255
	local v2 = tonumber(a1:sub(3, 4), 16) / 255
	local v3 = tonumber(a1:sub(5, 6), 16) / 255

	return v1, v2, v3, 1
end

local s6 = (function()
	local v1, v2, v3 = fn14("#EDE6F3")

	return {
		v1,
		v2,
		v3,
		1
	}
end)()
local s7 = {
	normal = {
		aspd = 1,
		atk = 1,
		hp = 1
	},
	advanced = {
		aspd = 1.08,
		atk = 1.5,
		hp = 1.5
	},
	rare = {
		aspd = 1.15,
		atk = 2,
		hp = 2
	},
	legendary = {
		aspd = 1.3,
		atk = 3,
		hp = 3
	},
	prism = {
		aspd = 1.3,
		atk = 4,
		hp = 4
	}
}

local function fn15(a1)
	if a1 < 0 then
		return 0
	end

	if a1 > 1 then
		return 1
	end

	return a1
end

local function fn16(a1, a2, a3)
	a3 = fn15(a3 or 0)

	return {
		fn15((a1[1] or 1) * (1 - a3) + (a2[1] or 1) * a3),
		fn15((a1[2] or 1) * (1 - a3) + (a2[2] or 1) * a3),
		fn15((a1[3] or 1) * (1 - a3) + (a2[3] or 1) * a3),
		a1[4] ~= nil and a1[4] or 1
	}
end

local proxy = setmetatable({}, {
	__mode = "k"
})

local function fn17(a1)
	if not a1 or not a1.getData then
		return nil
	end

	local ok, res = pcall(a1.getData, a1)

	if ok then
		return res
	end

	return nil
end

local function fn18(img, qx, qy, qw, qh)
	if not img then
		return nil
	end

	qx, qy = math.floor(qx or 0), math.floor(qy or 0)
	qw, qh = math.floor(qw or 0), math.floor(qh or 0)

	if qw <= 0 or qh <= 0 then
		return nil
	end

	local v1 = proxy[img]

	if not v1 then
		v1 = {}
		proxy[img] = v1
	end

	local joined = table.concat({
		qx,
		qy,
		qw,
		qh
	}, ":")

	if v1[joined] ~= nil then
		return v1[joined]
	end

	local imgW, imgH = img:getDimensions()
	local v2 = qw
	local v3 = qh
	local v4 = -1
	local v5 = -1

	for i = 0, qh - 1 do
		for j = 0, qw - 1 do
			local v6 = qx + j
			local v7 = qy + i

			if v6 >= 0 and v7 >= 0 and v6 < imgW and v7 < imgH then
				local pxR, pxG, pxB, pxA = img:getPixel(v6, v7)

				if pxA and pxA > 0.05 then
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
	end

	local v8

	if v2 <= v4 and v3 <= v5 then
		v8 = {
			x = v2,
			y = v3,
			w = v4 - v2 + 1,
			h = v5 - v3 + 1
		}
	end

	v1[joined] = v8 or false

	return v8
end

local function fn19(a1, a2)
	if not a1 or not a1.locked or not a2 then
		return false
	end

	local v1 = a2

	if v1 and v1.ref then
		v1 = v1.ref
	end

	local lockedTarget = a1.lockedTarget or a1.target

	if lockedTarget and lockedTarget.ref then
		lockedTarget = lockedTarget.ref
	end

	return lockedTarget ~= nil and v1 ~= nil and lockedTarget == v1
end

local function fn20(a1, a2)
	if not a2 then
		return s6
	end

	if a2._held and a1.battlefield and require("src.game.combat").wooden_watchtower.overlaps(a1.battlefield, a2) then
		return {
			0.7,
			0.4,
			1,
			1
		}
	end

	local v1 = fn1(a2.grade)
	local sym = a2.sym or a2.ref and a2.ref.sym

	if sym == "Joker" or sym == "J" then
		v1 = "special"
	end

	if a2.jackpot5th == true or v1 == "prism" then
		return {
			1,
			1,
			1,
			1,
			prism = true
		}
	end

	if v1 == "special" then
		local v2 = {
			0.9411764705882353,
			0.30980392156862746,
			0.8470588235294118,
			selected and pulse or 1
		}

		if selected then
			v2 = fn16(v2, {
				1,
				1,
				1,
				v2[4]
			}, 0.2)
		end

		return v2
	elseif v1 == "advanced" then
		local v3 = {
			0.45,
			1,
			0.55,
			selected and pulse or 1
		}

		if selected then
			v3 = fn16(v3, {
				1,
				1,
				1,
				v3[4]
			}, 0.25)
		end

		return v3
	elseif v1 == "rare" then
		local v4 = {
			0.35,
			0.75,
			1,
			selected and pulse or 1
		}

		if selected then
			v4 = fn16(v4, {
				1,
				1,
				1,
				v4[4]
			}, 0.25)
		end

		return v4
	elseif v1 == "legendary" then
		local v5 = {
			0.9215686274509803,
			0.5725490196078431,
			0.16862745098039217,
			selected and pulse or 1
		}

		if selected then
			v5 = fn16(v5, {
				1,
				1,
				1,
				v5[4]
			}, 0.2)
		end

		return v5
	end

	if selected then
		return {
			s6[1] or 1,
			s6[2] or 1,
			s6[3] or 1,
			pulse
		}
	end

	return s6
end

local s8 = {
	boxFill = {
		0,
		0,
		0,
		0.8
	},
	boxBorder = (function()
		local v1, v2, v3 = fn14("#333333")

		return {
			v1,
			v2,
			v3,
			1
		}
	end)(),
	label = (function()
		local v1, v2, v3 = fn14("#999999")

		return {
			v1,
			v2,
			v3,
			1
		}
	end)(),
	value = {
		1,
		1,
		1,
		1
	},
	gaugeBg = (function()
		local v1, v2, v3 = fn14("#2A2A2A")

		return {
			v1,
			v2,
			v3,
			1
		}
	end)(),
	gaugeFill = (function()
		local v1, v2, v3 = fn14("#4FC3F7")

		return {
			v1,
			v2,
			v3,
			1
		}
	end)(),
	hint = s6
}
local s9 = 3
local s10 = 8
local s11 = 4
local s12 = 24
local s13 = 0.12
local s14 = 0.25

local function fn21()
	if jit and jit.os == "OSX" then
		return true
	end

	return love and love.system and love.system.getOS and love.system.getOS() == "OS X" or false
end

local s15 = 0.15
local s16 = 0.08
local s17 = 0.15

local function fn22(symbol)
	local currentGameLang = _G.currentGameLang or "ko"

	if symbol == "W" then
		return {
			dur = 0,
			cd = 3,
			name = Language.getText("pseudo_skill_crush_name", currentGameLang),
			trigger = Language.getText("pseudo_skill_on_approach", currentGameLang),
			effect = Language.getText("pseudo_skill_crush_effect", currentGameLang)
		}
	elseif symbol == "A" then
		return {
			dur = 0,
			cd = 2.5,
			name = Language.getText("pseudo_skill_snipe_name", currentGameLang),
			trigger = Language.getText("pseudo_skill_ranged_shot", currentGameLang),
			effect = Language.getText("pseudo_skill_snipe_effect", currentGameLang)
		}
	elseif symbol == "S" then
		return {
			dur = 0,
			cd = 0.8,
			name = Language.getText("pseudo_skill_charge_name", currentGameLang),
			trigger = Language.getText("pseudo_skill_on_approach", currentGameLang),
			effect = Language.getText("pseudo_skill_charge_effect", currentGameLang)
		}
	else
		return {
			dur = 0,
			cd = 0,
			effect = "-",
			trigger = "-",
			name = Language.getText("pseudo_skill_basic_name", currentGameLang)
		}
	end
end

local function fn23(symbol, a1, a2)
	local v1 = fn1(a2)
	local v2 = tonumber(a1 or 1) or 1

	if symbol == "W" and v2 == 1 and v1 == "prism" then
		return "슬레이어"
	end

	if symbol == "W" and v2 == 1 and v1 == "legendary" then
		return "해골 투사"
	end

	if symbol == "W" and v2 == 1 and v1 == "rare" then
		return "투사"
	end

	if symbol == "W" and v2 == 1 and v1 == "advanced" then
		return "철퇴병"
	end

	if symbol == "A" and v2 == 1 and v1 == "prism" then
		return "명궁"
	end

	if symbol == "A" and v2 == 1 and v1 == "legendary" then
		return "해골궁수"
	end

	if symbol == "S" and v2 == 1 and v1 == "prism" then
		return "랜서"
	end

	if symbol == "S" and v2 == 1 and v1 == "legendary" then
		return "백골 창병"
	end

	if symbol == "M" and v2 == 1 and v1 == "legendary" then
		return "해골술사"
	end

	if symbol == "M" and v2 == 1 and v1 == "prism" then
		return "금단술사"
	end

	if symbol == "H" and v2 == 1 and v1 == "prism" then
		return "환수기병"
	end

	if symbol == "H" and v2 == 1 and v1 == "legendary" then
		return "사령기병"
	end

	if symbol == "D" and v2 == 1 and v1 == "prism" then
		return "천사"
	end

	if symbol == "D" and v2 == 1 and v1 == "legendary" then
		return "셰이드"
	end

	if symbol == "H" and v2 == 1 and v1 == "advanced" then
		return "철기병"
	end

	return classNameBy(symbol, a1, a2)
end

local function fn24(unit, bf, a1)
	if not unit then
		return nil
	end

	local v1 = "⚔"

	if unit.role == "archer" then
		v1 = "🏹"
	elseif unit.role == "spear" then
		v1 = "🔱"
	end

	local sym = unit.sym or unit.role == "archer" and "A" or unit.role == "spear" and "S" or "W"
	local v2 = fn23(sym, unit.rank or unit.star or 1, unit.grade)

	if unit.isShadowMinion then
		v2 = Language.getEnemyName(unit.kind, unit.displayName, _G.currentGameLang or "ko")
	elseif unit.isColossus then
		v2 = "거신"
	elseif unit.subclassName then
		v2 = unit.subclassName
	end

	local currentGameLang = _G.currentGameLang or "ko"
	local v3 = unit.subclassName and not unit.isShadowMinion and Language.translateUnitName(tostring(unit.subclassName), currentGameLang) or unit.isShadowMinion and Language.translateUnitName(Language.normalizeUnitName(v2), currentGameLang) or unit.name and Language.translateUnitName(tostring(unit.name), currentGameLang) or Language.translateUnitName(Language.normalizeUnitName(v2), currentGameLang)
	local v4

	if unit.atkPeriod and unit.atkPeriod > 0 then
		v4 = 1 / unit.atkPeriod
	elseif unit.atkTicks and unit.atkTicks > 0 then
		v4 = 60 / unit.atkTicks
	else
		v4 = 0
	end

	if unit._aspdBuff and unit._aspdBuff > 0 then
		v4 = v4 * (1 + unit._aspdBuff)
	end

	if unit._randomOptionKillHasteASPD and unit._randomOptionKillHasteASPD > 0 then
		v4 = v4 * (1 + unit._randomOptionKillHasteASPD)
	end

	if (unit._victorySignalASPD or 0) > 0 then
		v4 = v4 * (1 + unit._victorySignalASPD)
	end

	if unit._relentlessASPD and unit._relentlessASPD > 0 then
		v4 = v4 * (1 + unit._relentlessASPD)
	end

	local attackMultiplier = require("src.game.combat").slow_effects.attackMultiplier(unit)
	local v5 = v4 * attackMultiplier
	local v6 = fn22(unit.sym or "W")
	local v7 = {
		name = (unit.isGuardianGolem or unit.isColossus or unit.isShadowMinion or sym == "Joker" or sym == "J") and v3 or v3 .. "(" .. v1 .. ")",
		class = v3,
		sym = sym,
		star = unit.star or 1,
		rank = unit.rank or unit.star or 1,
		hp = unit.hp or unit.maxhp or 0,
		hpMax = unit.maxhp or unit.hp or 0,
		atk = unit.dmg or 0,
		aspd = v5,
		isShadowMinion = unit.isShadowMinion,
		isGuardianGolem = unit.isGuardianGolem,
		isColossus = unit.isColossus,
		aspdBuffActive = (unit._aspdBuff and unit._aspdBuff > 0 or unit._randomOptionKillHasteASPD and unit._randomOptionKillHasteASPD > 0 or unit._victorySignalASPD and unit._victorySignalASPD > 0 or unit._relentlessASPD and unit._relentlessASPD > 0) and true or false,
		aspdDebuffActive = attackMultiplier < 1,
		distance = unit.distance or unit.range or 0,
		pseudoSkills = {
			v6
		},
		absorbLV = unit.absorbLV or 1
	}
	local rosterIndex = bf and bf.rosterUnits and unit.rosterIndex and bf.rosterUnits[unit.rosterIndex]
	local atk = rosterIndex and rosterIndex.stats and tonumber(rosterIndex.stats.atk)

	if atk ~= nil then
		local randomOptionAtkMul = tonumber(rosterIndex._randomOptionAtkMul) or 1

		v7.baseAtk = atk / (randomOptionAtkMul > 0 and randomOptionAtkMul or 1)
	end

	v7.atkBuffActive = bf and bf.mode == "battle" and atk ~= nil and math.floor((v7.atk or 0) + 0.5) > math.floor(atk + 0.5) or false

	require("src.game.combat").anchored_stance.applyStatPreview(v7, unit)
	require("src.game.combat").tense_string.applyStatPreview(v7, unit, bf, a1)
	require("src.game.combat").pursuit_wedge.applyStatPreview(v7, unit, bf)
	require("src.game.combat").rapid_fire_manual.applyStatPreview(v7, unit, bf)
	require("src.game.combat").faction.applyStatPreview(v7, unit, bf)

	if unit.isGuardianGolem or unit.isColossus then
		v7.absorbLV = nil
		v7.pseudoSkills = {}
	end

	v7.shadowBaseStats = unit.shadowBaseStats
	v7.grade = unit.grade
	v7.jackpot5th = unit.jackpot5th == true

	local power = unit.power

	if attackMultiplier < 1 or v7.tenseStringActive or v7.pursuitWedgeActive or v7.auraOfDeathActive or not power then
		local v8 = Power.power(v7.hpMax or v7.hp or 0, v7.atk or 0, v7.aspd or 0)

		power = v8 and v8 or 0
	end

	v7.power = power

	return v7
end

local function fn25(unit)
	if not unit then
		return nil
	end

	local v1

	if unit.atkPeriod and unit.atkPeriod > 0 then
		v1 = 1 / unit.atkPeriod
	elseif unit.atkTicks and unit.atkTicks > 0 then
		v1 = 60 / unit.atkTicks
	else
		v1 = 0
	end

	local v2 = v1 * require("src.game.combat").slow_effects.attackMultiplier(unit)
	local gEnemyPresets = rawget(_G, "enemyPresets") or {}
	local kind = unit.kind and gEnemyPresets[unit.kind] or nil
	local enemyName = Language.getEnemyName(unit.kind, unit.displayName or kind and kind.nameKo or unit.kind, _G.currentGameLang or "ko")
	local v3 = {
		isEnemy = true,
		name = enemyName,
		class = enemyName,
		sym = "ENEMY_" .. (unit.kind or "Goblin"),
		hp = unit.hp or unit.maxhp or 0,
		hpMax = unit.maxhp or unit.hp or 0,
		atk = unit.dmg or 0,
		aspd = v2,
		distance = unit.distance or 40,
		rank = unit.rank or 1,
		grade = unit.grade or "normal",
		isShadowMinion = unit.isShadowMinion,
		noBasicAttack = unit.noBasicAttack == true
	}
	local v4

	if Power and Power.combatPower then
		v4 = select(1, Power.combatPower(unit, {
			hp = v3.hpMax or v3.hp or 0,
			atk = v3.atk or 0,
			aspd = v2
		}))
	else
		v4 = Power.power(v3.hpMax or v3.hp or 0, v3.atk or 0, v2)
	end

	v3.power = type(v4) == "table" and (v4[1] or 0) or v4 or 0

	return v3
end

local function fn26(unit, a1, a2, a3)
	if unit and unit.isEnemy == true and tonumber(unit.power) ~= nil then
		return tonumber(unit.power)
	end

	local v1 = Power and Power.power and Power.power(a1 or 0, a2 or 0, a3 or 0) or 0

	return type(v1) == "table" and (v1[1] or 0) or v1 or 0
end

M.getDisplayPower = fn26

local function fn27(unit, bf, a1, unit2)
	if not unit then
		return
	end

	local v1 = a1 or bf and bf.ui or rawget(_G, "ui")
	local itemPurchased = v1 and v1._itemPurchased

	for i, getBasicTrainingBonuse in ipairs(require("src.game.item").getBasicTrainingBonuses(unit2 or unit, itemPurchased)) do
		local hp = getBasicTrainingBonuse.hp
		local atk = getBasicTrainingBonuse.atk
		local aspd = getBasicTrainingBonuse.aspd

		if hp > 0 then
			local hp2 = math.max(1, tonumber(unit.hpMax or unit.hp or 1) or 1)

			unit.hpMax = hp2 + math.max(1, math.floor(hp2 * hp + 0.5))
			unit.hp = unit.hpMax
			unit.trainingHpBuffActive = true
		end

		if atk > 0 then
			unit.atk = math.max(0, (tonumber(unit.atk) or 0) * (1 + atk))
			unit.trainingAtkBuffActive = true
		end

		if aspd > 0 then
			unit.aspd = math.max(0.05, (tonumber(unit.aspd) or 0.05) * (1 + aspd))
			unit.trainingAspdBuffActive = true
		end
	end
end

local s18

local function fn28(unit, bf, a1)
	if not unit then
		return nil
	end

	if unit.isGuardianGolem then
		return fn24(unit, bf, a1)
	end

	local v1 = unit.sym == "A" and "🏹" or unit.sym == "S" and "🔱" or unit.sym == "M" and "✨" or unit.sym == "H" and "🐎" or unit.sym == "D" and "🗡" or "⚔"
	local v2 = fn23(unit.sym, unit.rank or unit.star or 1, unit.grade)

	if unit.isShadowMinion then
		v2 = Language.getEnemyName(unit.kind, unit.displayName, _G.currentGameLang or "ko")
	elseif unit.subclassName then
		v2 = unit.subclassName
	end

	local currentGameLang = _G.currentGameLang or "ko"
	local v3 = unit.subclassName and not unit.isShadowMinion and Language.translateUnitName(tostring(unit.subclassName), currentGameLang) or Language.translateUnitName(Language.normalizeUnitName(v2), currentGameLang)
	local hp = 0
	local atk = 0
	local v4 = 0
	local v5 = 0

	if not unit.stats then
		local v6 = s18(unit.sym)

		hp = v6.hp or 0
		atk = v6.atk or 0
		v4 = v6.aspd or 0
		v5 = v6.distance or 0
	else
		hp = unit.stats.hp or 0
		atk = unit.stats.atk or 0
		v4 = unit.stats.aspd or 0
		v5 = unit.stats.distance or 0
	end

	local unit2 = {
		name = (unit.isShadowMinion or unit.sym == "Joker" or unit.sym == "J") and v3 or v3 .. "(" .. v1 .. ")",
		class = v3,
		sym = unit.sym,
		star = unit.star or 1,
		rank = unit.rank or unit.star or 1,
		isShadowMinion = unit.isShadowMinion,
		hp = hp,
		hpMax = hp,
		atk = atk,
		baseAtk = atk,
		aspd = v4,
		distance = v5,
		absorbLV = unit.absorbLV or 1,
		shadowBaseStats = unit.shadowBaseStats,
		grade = unit.grade,
		jackpot5th = unit.jackpot5th == true
	}

	if bf and bf.computeRandomOptionAtkMul and bf.computeRandomOptionHpMul and bf.computeRandomOptionAspdMul and bf.computeRandomOptionRangeMul and unit and unit.stats then
		local jungsuBalance = bf.ui and bf.ui.jungsuBalance or 0
		local v7 = true

		if bf.rosterUnits then
			for i, rosterUnit in ipairs(bf.rosterUnits) do
				if rosterUnit and rosterUnit ~= unit and rosterUnit.sym == unit.sym then
					v7 = false

					break
				end
			end
		end

		local v8 = {
			isBossWave = false,
			isJudgementWave = false,
			deadAllyCount = 0,
			maxHp = 1,
			currentHp = 1,
			enemyCount = 0,
			isBattleMode = false,
			uniqueFamily = v7
		}
		local v9 = {
			randomOptions = unit.randomOptions,
			sym = unit.sym,
			firstHitUsed = unit.firstHitUsed
		}
		local v10 = tonumber(bf.computeRandomOptionAtkMul(v9, v8)) or 1
		local v11 = tonumber(bf.computeRandomOptionHpMul(v9)) or 1
		local v12 = tonumber(bf.computeRandomOptionAspdMul(v9, jungsuBalance)) or 1
		local v13 = tonumber(bf.computeRandomOptionRangeMul(v9, unit.sym)) or 1

		if v10 <= 0 then
			v10 = 1
		end

		if v11 <= 0 then
			v11 = 1
		end

		if v12 <= 0 then
			v12 = 1
		end

		if v13 <= 0 then
			v13 = 1
		end

		local v14 = (tonumber(unit.stats.atk) or 0) / v10
		local v15 = (tonumber(unit.stats.hp) or 0) / v11
		local v16 = (tonumber(unit.stats.aspd) or 0.05) / v12
		local v17 = (tonumber(unit.stats.distance) or 0) / v13
		local v18 = {
			isBossWave = false,
			isJudgementWave = false,
			deadAllyCount = 0,
			enemyCount = 2,
			isBattleMode = true,
			currentHp = v15,
			maxHp = v15,
			uniqueFamily = v7
		}
		local v19 = {
			randomOptions = unit.randomOptions,
			sym = unit.sym,
			firstHitUsed = bf.mode ~= "battle" or unit.firstHitUsed
		}
		local v20 = tonumber(bf.computeRandomOptionAtkMul(v19, v18)) or 1
		local v21 = tonumber(bf.computeRandomOptionHpMul(v19)) or 1
		local v22 = tonumber(bf.computeRandomOptionAspdMul(v19, jungsuBalance)) or 1
		local v23 = tonumber(bf.computeRandomOptionRangeMul(v19, unit.sym)) or 1

		if v20 <= 0 then
			v20 = 1
		end

		if v21 <= 0 then
			v21 = 1
		end

		if v22 <= 0 then
			v22 = 1
		end

		if v23 <= 0 then
			v23 = 1
		end

		unit2.atk = math.max(0, v14 * v20)
		unit2.baseAtk = v14
		unit2.hpMax = math.max(0, math.floor(v15 * v21 + 0.5))
		unit2.hp = unit2.hpMax
		unit2.aspd = math.max(0, v16 * v22)
		unit2.distance = math.max(0, v17 * v23)
	end

	local function fn43()
		fn27(unit2, bf, a1, unit)
		require("src.game.combat").tense_string.applyStatPreview(unit2, unit, bf, a1)
		require("src.game.combat").wooden_watchtower.applyStatPreview(unit2, unit, bf)
		require("src.game.combat").wasteland_camel.applyStatPreview(unit2, unit, bf)
		require("src.game.combat").anchored_stance.applyStatPreview(unit2, unit)
		require("src.game.combat").burning_heart.applyStatPreview(unit2, unit, bf, a1)
	end

	if not bf or bf.mode == "battle" then
		fn43()
	else
		local v24, v25 = require("src.game.combat").faction.gearOf(bf)

		require("src.game.item").withGearBonus(v24, v25, fn43)
	end

	local v26 = Power.power(unit2.hpMax or unit2.hp or 0, unit2.atk or 0, unit2.aspd or v4)

	unit2.power = type(v26) == "table" and (v26[1] or 0) or v26 or 0

	return unit2
end

function s18(symbol)
	local v1 = "⚔"
	local atk = 9
	local hp = 70
	local v2 = 1.5
	local v3 = 50

	if symbol == "A" then
		v1 = "🏹"
		atk = 8
		hp = 40
		v2 = 1.3
		v3 = 150
	elseif symbol == "S" then
		v1 = "🔱"
		atk = 12
		hp = 65
		v2 = 1.25
		v3 = 55
	elseif symbol == "M" then
		v1 = "✨"
		atk = 17
		hp = 55
		v2 = 1.135
		v3 = 140
	elseif symbol == "H" then
		v1 = "🐎"
		atk = 17
		hp = 90
		v2 = 1.135
		v3 = 55
	elseif symbol == "D" then
		v1 = "🗡"
		atk = 23
		hp = 120
		v2 = 1.2
		v3 = 60
	elseif symbol == "Joker" or symbol == "J" then
		atk = 32
		hp = 90
		v2 = 1
		v3 = 140
	elseif type(symbol) == "string" and symbol:find("ENEMY_") then
		v1 = "🌘"
		atk = 10
		hp = 50
		v2 = 1
		v3 = 40
	end

	local v4 = classNameBy(symbol, 1)
	local v5 = fn22(symbol)
	local v6 = {
		rank = 1,
		absorbLV = 1,
		star = 1,
		name = (symbol == "Joker" or symbol == "J") and v4 or v4 .. "(" .. v1 .. ")",
		class = v4,
		sym = symbol,
		hp = hp,
		hpMax = hp,
		atk = atk,
		aspd = v2,
		distance = v3,
		pseudoSkills = {
			v5
		}
	}

	v6.jackpot5th = false
	v6.power = Power.power(v6.hpMax or v6.hp or 0, v6.atk or 0, v2) or 0

	return v6
end

local function fn29(font, a1, a2, scale)
	scale = scale or 1

	if a2 >= fn10(font, a1, scale) then
		return a1
	end

	local v1 = "..."
	local v2 = fn10(font, v1, scale)
	local gUtf8 = rawget(_G, "utf8")

	if not gUtf8 then
		local okUtf8, Utf8 = pcall(require, "utf8")

		if okUtf8 then
			gUtf8 = Utf8
		end
	end

	if not gUtf8 or not gUtf8.len or not gUtf8.offset then
		local v3 = 0
		local count = #a1

		while v3 < count do
			local v4 = math.floor((v3 + count + 1) / 2)
			local v5 = a1:sub(1, v4)

			if a2 >= fn10(font, v5, scale) + v2 then
				v3 = v4
			else
				count = v4 - 1
			end
		end

		return a1:sub(1, v3) .. v1
	end

	local v6 = gUtf8.len(a1)

	if not v6 then
		return a1
	end

	local function fn43(a3, a4)
		if a4 <= 0 then
			return ""
		end

		local v11 = gUtf8.offset(a3, a4 + 1)

		if not v11 then
			return a3
		else
			return a3:sub(1, v11 - 1)
		end
	end

	local v7 = 0
	local v8 = v6

	while v7 < v8 do
		local v9 = math.floor((v7 + v8 + 1) / 2)
		local v10 = fn43(a1, v9)

		if not (a2 >= fn10(font, v10, scale) + v2) then
			v8 = v9 - 1
		else
			v7 = v9
		end
	end

	return fn43(a1, v7) .. v1
end

local function fn30(a1, unit)
	local v1 = a1

	if a1 and a1.battlefield then
		v1 = a1.battlefield
	end

	if not v1 then
		return 1
	end

	local v2 = 1
	local global = v1.itemBuffs and v1.itemBuffs.global

	if global then
		local primeStrength = global.primeStrength

		if primeStrength and primeStrength.active and love.timer.getTime() - (primeStrength.t0 or 0) < (primeStrength.dur or 0) then
			v2 = v2 * (primeStrength.atkMul or 1)
		end

		local forestFragment = global.forestFragment

		if forestFragment and forestFragment.active and unit and love.timer.getTime() - (forestFragment.t0 or 0) < (forestFragment.dur or 0) then
			local role = unit.role
			local distance = unit.distance or 0

			if role == "archer" or role == "mage" or distance >= 100 then
				v2 = v2 * (forestFragment.atkMul or 1.15)
			end
		end
	end

	local count = 0

	for i, ally in ipairs(v1.allies or {}) do
		if ally and ally.alive and not ally.dying and (tonumber(ally.hp) or 0) > 0 then
			count = count + 1
		end
	end

	local itemPurchased = v1.ui and v1.ui._itemPurchased or v1._itemPurchased or a1 and a1._itemPurchased

	if type(itemPurchased) == "table" then
		for j, item in ipairs(itemPurchased) do
			if item and item.key == "BattleCryItem" and count >= (tonumber(item.requiredAllies) or 5) then
				local atkBonus = item.atkBonus
				local level = math.max(1, math.floor(tonumber(item.level or 1) or 1))

				v2 = v2 * (1 + (type(atkBonus) == "table" and tonumber(atkBonus[math.min(level, #atkBonus)] or atkBonus[#atkBonus]) or 0 or 0))
			elseif item and item.key == "SolitaryOath" and count <= (tonumber(item.maxAllies) or 3) then
				local atkBonus2 = item.atkBonus
				local level2 = math.max(1, math.floor(tonumber(item.level or 1) or 1))

				v2 = v2 * (1 + (type(atkBonus2) == "table" and tonumber(atkBonus2[math.min(level2, #atkBonus2)] or atkBonus2[#atkBonus2]) or 0 or 0))
			end
		end
	end

	return v2
end

local function fn31(a1)
	local v1 = a1

	if a1 and a1.battlefield then
		v1 = a1.battlefield
	end

	if not v1 or not v1.itemBuffs or not v1.itemBuffs.global then
		return false
	end

	local brickShield = v1.itemBuffs.global.brickShield

	if brickShield and brickShield.active and love.timer.getTime() - (brickShield.t0 or 0) < (brickShield.dur or 0) then
		return true
	end

	return false
end

local s19 = {
	ATK = "atk",
	HP = "hp",
	PWR = "pwr",
	DIST = "dist",
	ASPD = "aspd"
}
local s20 = {
	pwr = "stat_tooltip_pwr",
	dist = "stat_tooltip_dist",
	aspd = "stat_tooltip_aspd",
	atk = "stat_tooltip_atk",
	hp = "stat_tooltip_hp"
}

local function fn32(a1)
	if not a1 then
		return nil
	end

	if s19[a1] then
		return s19[a1]
	end

	local v1 = string.upper(tostring(a1))

	return s19[v1]
end

local function fn33(assets, labelIcon)
	if not labelIcon then
		return nil
	end

	return require("src.data.assets").getTooltipStatIcon(assets, labelIcon)
end

local function fn34(assets, a1, font, scale)
	local labelIcon = a1.labelIcon or fn32(a1.label)
	local v1 = fn33(assets, labelIcon)

	if v1 then
		return math.floor(v1:getWidth() * (scale or 1) + 4 + 0.5)
	end

	if a1.label then
		return fn10(font, a1.label .. ": ", scale)
	end

	return 0
end

local function fn35(assets, lines, font, scale, a1)
	local v1 = 0

	for i, item in ipairs(lines or {}) do
		if item.labelIcon or a1 and item.label then
			v1 = math.max(v1, fn34(assets, item, font, item.scale or scale or 1))
		end
	end

	return math.ceil(v1)
end

local function fn36(a1, assets, line, a2, a3, scale, font, locked, a4, statIconTint)
	local labelIcon = line.labelIcon or fn32(line.label)
	local v1 = fn33(assets, labelIcon)

	if v1 then
		local v2 = fn12(font, scale)
		local height = v1:getHeight() * scale
		local v3 = math.floor(a3 + (v2 - height) * 0.5 + 0.5) + 1

		if type(statIconTint) ~= "table" or statIconTint[1] == nil then
			love.graphics.setColor(1, 1, 1, (locked or 1) * (a4 or 1))
		else
			love.graphics.setColor(statIconTint[1], statIconTint[2], statIconTint[3], (statIconTint[4] or 1) * (locked or 1) * (a4 or 1))
		end

		love.graphics.draw(v1, a2, v3, 0, scale, scale)

		local mouseX = a1 and a1.mouseX
		local mouseY = a1 and a1.mouseY
		local width = v1:getWidth() * scale
		local height2 = v1:getHeight() * scale

		if s20[labelIcon] and mouseX and mouseY and (locked or 1) * (a4 or 1) > 0.05 and a2 <= mouseX and mouseX <= a2 + width and v3 <= mouseY and mouseY <= v3 + height2 then
			a1._statIconHover = {
				key = labelIcon,
				x = a2,
				y = v3,
				w = width,
				h = height2
			}
		end

		local statRowsCollect = a1 and a1._statRowsCollect

		if statRowsCollect and s20[labelIcon] then
			statRowsCollect[#statRowsCollect + 1] = {
				key = labelIcon,
				x = a2,
				y = v3,
				w = width,
				h = height2,
				rowY = a3,
				rowH = v2
			}
		end

		return a2 + v1:getWidth() * scale + 4
	end

	if line.label then
		local labelColor = line.labelColor or s8.label

		if labelColor == "prism" then
			local v4 = (a1.ui and a1.ui.tooltipCfg and a1.ui.tooltipCfg.iconFoil or a1.ui and a1.ui.tooltip and a1.ui.tooltip.iconFoil or a1.ui and a1.ui.battle and (a1.ui.battle.jackpotFoil or a1.ui.battle.jackpotRainbow) or {}).cycleSec or 4
			local now = love.timer.getTime() / v4 * 2 * math.pi
			local v5 = 0.6 + 0.4 * math.sin(now + 0)
			local v6 = 0.45 + 0.3 * math.sin(now + 2.1)
			local v7 = 0.8 + 0.2 * math.sin(now + 4.2)

			love.graphics.setColor(v5, v6, v7, (locked or 1) * (a4 or 1))
		else
			love.graphics.setColor(labelColor[1], labelColor[2], labelColor[3], (labelColor[4] or 1) * (locked or 1) * (a4 or 1))
		end

		love.graphics.print(line.label .. ": ", a2, a3, 0, scale, scale)

		return a2 + fn10(font, line.label .. ": ", scale)
	end

	return a2
end

local function fn37(a1, unit, a2, assets, a3, a4, a5, a6)
	local font = a1.font
	local scale = 1
	local scale2 = 1
	local v1 = 5
	local v2 = 4
	local v3 = 0
	local v4 = 0
	local sym = unit and unit.sym
	local v5

	if assets and assets.iconsSmall and sym and assets.iconsSmall[sym] then
		v5 = assets.iconsSmall[sym]
	elseif assets and assets.icons and sym and assets.icons[sym] then
		v5 = assets.icons[sym]
	end

	if v5 then
		v4 = v5:getWidth() + 2
	else
		v4 = 12
	end

	local lines = {}
	local v6 = a6 and a6.sandboxMode == true
	local v7 = {
		0.6,
		1,
		0.6,
		1
	}
	local grade = unit and unit.grade or a3 and a3.grade
	local v8 = {
		1,
		1,
		1,
		1
	}

	if grade == "special" then
		v8 = {
			0.9411764705882353,
			0.30980392156862746,
			0.8470588235294118,
			1
		}
	elseif grade == "advanced" then
		v8 = {
			0.6,
			1,
			0.6,
			1
		}
	elseif grade == "rare" then
		v8 = {
			0.6,
			0.75,
			1,
			1
		}
	elseif grade == "legendary" then
		v8 = {
			0.9215686274509803,
			0.5725490196078431,
			0.16862745098039217,
			1
		}
	end

	local v9 = unit.sym == "Joker" or unit.sym == "J"
	local v10 = {
		isTitle = true,
		value = tostring(unit.class or ""),
		scale = scale,
		icon = v9 and "Joker" or unit.sym,
		titleColor = v8,
		iconColor = v8,
		nameSweepGrade = (grade == "legendary" or grade == "prism") and grade or nil,
		iconOriginalColor = v9
	}

	if unit and unit.jackpot5th or a3 and a3.jackpot5th then
		v10.iconFoil = true
		v10.nameSweepGrade = "prism"
	end

	table.insert(lines, v10)
	table.insert(lines, {
		padBefore = 1,
		kind = "thinSep",
		padAfter = 1
	})

	local v11

	if unit and unit.sym then
		v11 = s18(unit.sym)
	end

	local grade2 = s7[unit.grade or "normal"] or s7.normal
	local hp = math.floor((unit.hp or 0) + 0.5)
	local hp2 = math.floor((unit.hpMax or unit.hp or 0) + 0.5)
	local v12 = fn30(a6 or a1, unit)
	local v13 = (unit.atk or 0) * v12
	local v14 = math.floor(v13 + 0.5)
	local hp3 = v11 and math.floor((v11.hp or v11.hpMax or 0) * grade2.hp + 0.5) or 0
	local v15 = unit.baseAtk ~= nil and math.floor(unit.baseAtk + 0.5) or v11 and math.floor((v11.atk or 0) * grade2.atk + 0.5) or 0
	local v16 = fn31(a6 or a1) and v7 or hp3 < hp and v7 or s8.value
	local tenseStringActive = (unit.atkBuffActive or unit.tenseStringActive or v12 and v12 > 1) and v7 or v15 < v14 and v7 or s8.value

	if unit.isShadowMinion or unit.isColossus then
		if unit.shadowBaseStats then
			local hp4 = math.floor((unit.shadowBaseStats.hp or 0) + 0.5)
			local atk = math.floor((unit.shadowBaseStats.atk or 0) + 0.5)

			v16 = hp4 < hp and v7 or s8.value
			tenseStringActive = (unit.atkBuffActive or atk < v14) and v7 or s8.value
		else
			v16 = s8.value
			tenseStringActive = unit.atkBuffActive and v7 or s8.value
		end
	end

	local v17 = tostring(hp)

	if a6 and a6.mode == "battle" and hp2 > 0 then
		v17 = string.format("%d/%d", hp, hp2)
	end

	local v18 = {
		labelIcon = "hp",
		value = v17,
		scale = scale2,
		valueColor = v16
	}
	local v19 = {
		labelIcon = "atk",
		value = tostring(v14),
		scale = scale2,
		valueColor = tenseStringActive
	}
	local v20
	local aspd = Constants and Constants.ui and Constants.ui.aspd or nil
	local displayScale = aspd and aspd.displayScale or 10

	if displayScale <= 0 then
		displayScale = 10
	end

	local aspd2 = unit.aspd or 0
	local aspd3 = v11 and (v11.aspd or 0) or 0
	local v21 = math.floor(aspd2 * displayScale + 0.5)
	local aspd4 = math.floor(aspd3 * grade2.aspd * displayScale + 0.5)
	local v22 = {
		1,
		0.35,
		0.25,
		1
	}
	local v23 = aspd4 < v21 and v7 or s8.value

	if unit.aspdBuffActive then
		v23 = v7
	end

	if unit.isShadowMinion or unit.isColossus then
		if not unit.shadowBaseStats then
			v23 = s8.value
		else
			local aspd5 = unit.shadowBaseStats.aspd or 0

			v23 = v21 > math.floor(aspd5 * displayScale + 0.5) and v7 or s8.value
		end
	end

	if unit.aspdDebuffActive then
		v23 = v22
	end

	local v24 = {
		labelIcon = "aspd",
		value = tostring(v21),
		scale = scale2,
		valueColor = v23
	}
	local distance = math.floor(unit.distance or 0)
	local v25 = distance > (v11 and math.floor(v11.distance or 0) or 0) and not unit.isColossus and v7 or s8.value
	local v26 = {
		labelIcon = "dist",
		value = tostring(distance),
		scale = scale2,
		valueColor = v25
	}

	table.insert(lines, v18)
	table.insert(lines, v19)
	table.insert(lines, v24)
	table.insert(lines, v26)

	if v6 then
		local v27 = fn26(unit, unit.hpMax or unit.hp or 0, v13, unit.aspd or 0)
		local v28 = tostring(math.floor((v27 or 0) + 0.5))

		table.insert(lines, {
			labelIcon = "pwr",
			value = v28,
			scale = scale2
		})
	end

	if unit.skillDesc and unit.skillDesc ~= "" then
		table.insert(lines, {
			label = Language.getText("skill_label", _G.currentGameLang or "ko"),
			value = tostring(unit.skillDesc),
			scale = scale2
		})
	end

	local v29 = fn35(assets, lines, font, scale2, false)
	local v30 = 0
	local v31 = math.max(0, math.floor(s10 * 0.75 + 0.5) - 1)
	local v32 = v31

	for i, item in ipairs(lines) do
		local total = 0
		local scale3 = item.scale or scale2

		if item.kind ~= "thinSep" then
			if item.icon then
				total = total + v4
			end

			if item.labelIcon then
				total = total + v29
			elseif item.label then
				total = total + fn34(assets, item, font, scale3)
			end

			if not item.parts then
				total = total + fn10(font, item.value or "", scale3)
			else
				total = total + fn10(font, item.parts.cur or "", scale3)
				total = total + fn10(font, " → ", scale3)
				total = total + fn10(font, item.parts.nxt or "", scale3)
				total = total + fn10(font, "  ", scale3)
				total = total + fn10(font, item.parts.delta or "", scale3)
			end
		else
			total = 0
		end

		if v30 < total then
			v30 = total
		end

		local isTitle = item.isTitle and v2 or v1

		if item.kind == "thinSep" then
			local padBefore = item.padBefore or 1
			local padAfter = item.padAfter or 2
			local v33 = item.sepTailSpacing ~= nil and item.sepTailSpacing or 1

			v32 = v32 + padBefore + 1 + padAfter + v33
		else
			v32 = v32 + fn12(font, scale3) + isTitle
		end
	end

	if not unit or not unit.isShadowMinion and not unit.isGuardianGolem and not unit.isColossus then
		local v34 = 1
		local v35 = 3
		local v36 = 7

		v32 = v32 + v35 + v36 * v34
	end

	local v37 = v32 + v31
	local v38 = 1
	local v39 = v37 + v38
	local v40 = 40

	if v30 < v40 then
		v30 = v40
	end

	local v41 = v30 + v31 * 2

	return {
		lines = lines,
		width = fn8(v41),
		height = fn8(v39),
		starsScale = starsScale,
		starsGapY = starsGapY,
		starPx = starPx,
		bottomExtra = v38,
		lineSpacing = v1,
		scaledPad = v31,
		titleScale = scale,
		statScale = scale2,
		iconAdvance = v4,
		statIconColumnW = v29,
		titleLeftNudge = v3,
		titleSpacing = v2
	}
end

local function fn38(a1)
	local v1 = tonumber(a1 or 1) or 1

	if v1 >= 3 then
		return 3
	elseif v1 >= 2 then
		return 2
	else
		return 1
	end
end

function _G.classNameBy(a1, a2, a3)
	local v1 = a1

	if v1 == "archer" or v1 == "MiniArcherMan" then
		v1 = "A"
	elseif v1 == "spear" or v1 == "MiniSpearMan" then
		v1 = "S"
	elseif v1 == "warrior" or v1 == "MiniSwordMan" then
		v1 = "W"
	elseif v1 == "mage" or v1 == "MiniMage" then
		v1 = "M"
	elseif v1 == "cavalry" or v1 == "MiniHorseMan" then
		v1 = "H"
	elseif v1 == "duelist" or v1 == "MiniPrinceMan" then
		v1 = "D"
	elseif v1 == "jester" or v1 == "Jester" or v1 == "J" then
		v1 = "Joker"
	end

	if type(v1) == "string" and v1:find("ENEMY_") then
		local v2 = v1:sub(7)
		local v3 = "그림자 " .. v2

		return Language.translateUnitName(v3, _G.currentGameLang or "ko")
	end

	if v1 ~= "A" and v1 ~= "S" and v1 ~= "M" and v1 ~= "H" and v1 ~= "D" and v1 ~= "Joker" then
		v1 = "W"
	end

	local v4 = fn38(a2)
	local v5 = fn1(a3)
	local v6
	local v8

	if v1 == "Joker" then
		local v7 = tonumber(a2 or 1) or 1

		if v7 >= 3 then
			v8 = "환술사"
		elseif v7 >= 2 then
			v8 = "트릭스터"
		else
			v8 = "광대"
		end
	elseif v1 == "A" then
		if v4 == 1 and v5 == "prism" then
			v8 = "명궁"
		elseif v4 == 1 and v5 == "legendary" then
			v8 = "해골궁수"
		elseif v4 == 1 then
			v8 = "궁수"
		elseif v4 == 2 then
			v8 = "석궁수"
		else
			v8 = "명궁"
		end
	elseif v1 == "S" then
		if v4 == 1 and v5 == "prism" then
			v8 = "랜서"
		elseif v4 == 1 and v5 == "legendary" then
			v8 = "백골 창병"
		elseif v4 == 1 then
			v8 = "창병"
		elseif v4 == 2 then
			v8 = "창위병"
		else
			v8 = "근위병"
		end
	elseif v1 == "D" then
		local v9 = tonumber(a2 or 1) or 1

		if v9 >= 3 then
			v8 = "현자 엘프"
		elseif v9 >= 2 then
			v8 = "황제"
		elseif v4 == 1 and v5 == "prism" then
			v8 = "천사"
		elseif v4 == 1 and v5 == "legendary" then
			v8 = "셰이드"
		elseif v4 == 1 and v5 == "rare" then
			v8 = "수호자"
		elseif v4 == 1 and v5 == "advanced" then
			v8 = "드루이드"
		else
			v8 = "결투사"
		end
	elseif v1 == "H" then
		local v10 = tonumber(a2 or 1) or 1

		if v10 == 3 and v5 == "prism" then
			v8 = "숲의 심장"
		elseif v10 >= 3 then
			v8 = "중기병"
		elseif v10 == 2 and v5 == "prism" then
			v8 = "실반"
		elseif v10 >= 2 then
			v8 = "돌격병"
		elseif v4 == 1 and v5 == "prism" then
			v8 = "환수기병"
		elseif v4 == 1 and v5 == "legendary" then
			v8 = "사령기병"
		elseif v4 == 1 and v5 == "advanced" then
			v8 = "철기병"
		else
			v8 = "기병"
		end
	elseif v1 == "M" then
		local v11 = tonumber(a2 or 1) or 1

		if v11 == 3 and v5 == "prism" then
			v8 = "예언자"
		elseif v11 == 2 and v5 == "prism" then
			v8 = "예지술사"
		elseif v11 >= 3 then
			v8 = "대마법사"
		elseif v11 >= 2 then
			v8 = "주술사"
		elseif v4 == 1 and v5 == "prism" then
			v8 = "금단술사"
		elseif v4 == 1 and v5 == "legendary" then
			v8 = "해골술사"
		elseif v4 == 1 and v5 == "advanced" then
			v8 = "마도사"
		else
			v8 = "마법사"
		end
	else
		v8 = v4 == 1 and v5 == "prism" and "슬레이어" or v4 == 1 and v5 == "legendary" and "해골 투사" or v4 == 1 and v5 == "rare" and "투사" or v4 == 1 and v5 == "advanced" and "철퇴병" or v4 == 1 and "전사" or v4 == 2 and "병사" or "기사"
	end

	return Language.translateUnitName(v8, _G.currentGameLang or "ko")
end

local s21 = {}
local s22 = 0.35
local s23 = 0.25
local s24 = 0.4
local s25 = 1
local s26 = 0.18
local s27 = {
	1,
	0.85,
	0.35
}

local function fn39(a1)
	if a1 <= 0 then
		return 0
	end

	if a1 >= 1 then
		return 1
	end

	return 1 - (1 - a1)^3
end

local function fn40(unit, a1, a2, a3)
	local v1 = unit.x + unit.w + a2
	local v2 = a3 - 2 - v1
	local v3 = unit.x - a2 - 2
	local v4 = unit.right ~= false

	for i, item in ipairs({
		v4,
		not v4
	}) do
		if a1 <= (item and v2 or v3) then
			return item and v1 or unit.x - a2 - a1, a1, item
		end
	end

	local v5 = v3 <= v2
	local v6 = math.max(0, v5 and v2 or v3)

	return v5 and v1 or unit.x - a2 - v6, v6, v5
end

local function fn41(rect, a1)
	if a1 <= 0 then
		return
	end

	love.graphics.setColor(s27[1], s27[2], s27[3], 0.9 * a1)

	local v1 = fn8(rect.x) - 2
	local v2 = fn8(rect.y) - 2
	local v3 = fn8(rect.w + 0.5) + 4
	local v4 = fn8(rect.h + 0.5) + 4

	love.graphics.rectangle("fill", v1 + 1, v2, v3 - 2, 1)
	love.graphics.rectangle("fill", v1 + 1, v2 + v4 - 1, v3 - 2, 1)
	love.graphics.rectangle("fill", v1, v2 + 1, 1, v4 - 2)
	love.graphics.rectangle("fill", v1 + v3 - 1, v2 + 1, 1, v4 - 2)
end

local function fn42(a1, unit, rows, a2, a3, a4, a5, fn, currentGameLang)
	local font = a1.ui.font
	local v1 = 4
	local v2 = 5
	local v3 = 3
	local width = font:getWidth(a2[a3])
	local height = font:getHeight()
	local v4 = v1 * 2 + height

	local function fn43(a6)
		return a6.rowY + a6.rowH * 0.5
	end

	local v5 = fn43(rows[a3])

	if a3 > 1 and a4 < 1 then
		local v6 = fn43(rows[a3 - 1])
		local v7 = fn39(a4)

		v5 = v6 + (v5 - v6) * v7

		local width2 = font:getWidth(a2[a3 - 1])

		width = fn8(width2 + (width - width2) * v7 + 0.5)
	end

	local v8
	local v9
	local v10, v11, v12 = fn40(unit, width + v1 * 2, v2 + v3, a1.ui.virtual.W)
	local v13 = math.max(1, v11 - v1 * 2)
	local v14 = fn8(v5 - v4 * 0.5 + 0.5)
	local v15 = math.max(0, math.min(v14, a1.ui.virtual.H - v4))
	local v16 = {
		0,
		0,
		0,
		0.95 * a5 * unit.alpha
	}

	fn(a1, v10, v15, v11, v4, v16, nil)

	local v17 = fn8(v5 + 0.5)

	love.graphics.setColor(v16[1], v16[2], v16[3], v16[4])

	for i = 1, v3 do
		local v18 = v3 - i
		local v19 = v12 and v10 - i or v10 + v11 + i - 1

		love.graphics.rectangle("fill", v19, v17 - v18, 1, v18 * 2 + 1)
	end

	local value = s8.value

	love.graphics.setFont(font)
	love.graphics.setColor(value[1], value[2], value[3], a5 * unit.alpha)

	local TextFit = require("src.ui.widgets").text_fit

	TextFit.draw(TextFit.fit(a2[a3], v13, font, {
		maxLines = 1,
		lang = currentGameLang
	}), v10 + v1, v15 + v1 - 1, v13, height, {
		key = "statn_" .. rows[a3].key
	})
end

function s21.draw(self, unit, fn)
	if not self.ui or not self.ui.font or not self.ui.virtual or not unit or unit.kind ~= "roster" or not unit.rows or not (#unit.rows > 0) or not ((unit.alpha or 0) > 0) then
		self._statExplain = nil

		return
	end

	local now = love.timer.getTime()
	local statExplain = self._statExplain

	if not statExplain or statExplain.ref ~= unit.ref then
		local loaded = package.loaded["src.ui.tutorial"]

		if not loaded or not loaded.isUnitHoverStep or not loaded.isUnitHoverStep() then
			self._statExplain = nil

			return
		end

		statExplain = {
			ref = unit.ref,
			t0 = now
		}
		self._statExplain = statExplain
	end

	local v1 = now - statExplain.t0 - s22

	if v1 < 0 then
		return
	end

	local rows = unit.rows
	local rows2 = #unit.rows
	local v2 = fn39(v1 / s23) * (1 - fn39((v1 - rows2 * s25 + s24) / s24))

	if v2 <= 0 then
		return
	end

	local currentGameLang = _G.currentGameLang or "ko"
	local v3 = {}

	for i, row in ipairs(rows) do
		v3[i] = Language.getText(s20[row.key], currentGameLang)
	end

	local v4 = math.min(rows2, math.floor(v1 / s25) + 1)

	fn42(self, unit, rows, v3, v4, (v1 - (v4 - 1) * s25) / s26, v2, fn, currentGameLang)
	fn41(rows[v4], v2 * unit.alpha)
	love.graphics.setColor(1, 1, 1, 1)
end

M.stat_explain = s21

function M.new(self)
	local v1 = {
		mouseX = 0,
		locked = false,
		crossT = 0,
		_outlineDrawnThisFrame = false,
		time = 0,
		fade = 0,
		hideT = 0,
		hoverT = 0,
		mouseY = 0,
		state = "IDLE",
		ui = self,
		releaseResources = function(a1)
			if a1._titleMaskCanvas then
				pcall(a1._titleMaskCanvas.release, a1._titleMaskCanvas)
			end

			if a1._outlineShader then
				pcall(a1._outlineShader.release, a1._outlineShader)
			end

			if a1._innerOutlineShader then
				pcall(a1._innerOutlineShader.release, a1._innerOutlineShader)
			end

			a1._titleMaskCanvas = nil
			a1._titleMaskCache = nil
			a1._outlineShader = nil
			a1._innerOutlineShader = nil
			a1.cache = nil
			a1.crossPrevLayout = nil
			a1.crossPrevInfo = nil
		end,
		factionMousepressed = function(a1, a2, a3, a4, a5)
			local ui = a1.ui or _G.ui

			a5 = a5 or a1.battlefield

			if a4 ~= 2 or not a5 or not Faction.isEnabled() or ui and ui.pauseOverlayState and ui.pauseOverlayState.active then
				return false
			end

			local classSelect = a5.classSelect
			local v2

			if classSelect then
				v2 = classSelect._hoveredFaction
			elseif Imprint then
				v2 = Imprint._hoveredFaction
			end

			local anchor = v2 and not v2.locked and v2.anchor

			if not anchor or a2 < anchor.x or a2 > anchor.x + anchor.w or a3 < anchor.y or a3 > anchor.y + anchor.h then
				return false
			end

			a1._expandedFactionTooltip = {
				factionId = v2.factionId,
				anchor = anchor,
				battlefield = a5,
				selection = classSelect
			}

			return true
		end,
		pinHoveredUnit = function(a1, a2, a3)
			a3 = a3 or a1.candidate

			if a2.absorbMode and a3 and a3.ref then
				local v2 = fn2(a3.ref)

				if v2 then
					Imprint.showBattlefieldPreview(v2)
				else
					Imprint.hideBattlefieldPreview()
				end
			end

			if a1.locked and a1.target and a3 and a3.ref == a1.target.ref then
				return true
			end

			if a3 and a3.ref then
				a1.locked = true
				a1.target = a3
				a1.lockedTarget = a3
				a1.state = "VISIBLE"
				a1.fade = 1
				a1.pinSide = nil

				return true
			end

			return a1.locked == true
		end
	}

	local function fn43()
		local gPhase = rawget(_G, "phase")

		return gPhase == "menu" or gPhase == "upgrade"
	end

	function v1.mousereleased(self2, a1, a2, a3)
		if a3 ~= 2 then
			return false
		end

		if fn43() then
			self2._macRightPress = nil

			return false
		end

		local macRightPress = self2._macRightPress

		self2._macRightPress = nil

		if not macRightPress then
			return false
		end

		local battlefield = self2.battlefield

		if not battlefield then
			return false
		end

		local ui = self2.ui or _G.ui

		if ui and ui.pauseOverlayState and ui.pauseOverlayState.active then
			return false
		end

		if battlefield.imprintModal and battlefield.imprintModal.active then
			return true
		end

		if self2._heldRef or love.mouse and love.mouse.isDown and love.mouse.isDown(1) then
			return true
		end

		if math.abs(a1 - macRightPress.x) + math.abs(a2 - macRightPress.y) > 6 then
			return true
		end

		local cand = macRightPress.cand

		if cand and cand.ref and macRightPress.mode == battlefield.mode then
			local ref = cand.ref

			if ref.alive == false or ref.dying == true then
				return true
			end

			return self2:pinHoveredUnit(battlefield, cand)
		end

		local candidate = self2.candidate

		if macRightPress.ref and (not candidate or candidate.ref ~= macRightPress.ref) then
			return true
		end

		return self2:pinHoveredUnit(battlefield)
	end

	function v1.mousepressed(self2, a1, a2, a3)
		if fn43() then
			return false
		end

		local ui = self2.ui or _G.ui

		if ui and ui.pauseOverlayState and ui.pauseOverlayState.active then
			return false
		end

		local battlefield = self2.battlefield

		if not battlefield then
			return false
		end

		if self2:factionMousepressed(a1, a2, a3, battlefield) then
			return true
		end

		if a3 == 2 then
			if battlefield.imprintModal and battlefield.imprintModal.active then
				return true
			end

			if Imprint and Imprint.isPanelHovered and Imprint.isPanelHovered(a1, a2) then
				return true
			end

			local gController = rawget(_G, "Controller")

			if fn21() and (not gController or not gController.isSynthesizing or not gController.isSynthesizing()) then
				self2._macRightPress = nil

				if not self2.candidate or not self2.candidate.ref then
					return self2:pinHoveredUnit(battlefield)
				end

				if gController and gController.rightClickPin == false then
					local loaded = package.loaded["src.ui.tutorial"]

					if type(loaded) ~= "table" or not loaded.isImprintInspectStep or not loaded.isImprintInspectStep() then
						return true
					end
				end

				if self2._heldRef or love.mouse and love.mouse.isDown and love.mouse.isDown(1) then
					return true
				end

				self2._macRightPress = {
					x = a1,
					y = a2,
					ref = self2.candidate and self2.candidate.ref or nil,
					cand = self2.candidate,
					mode = battlefield.mode
				}

				return true
			end

			return self2:pinHoveredUnit(battlefield)
		end

		if a3 ~= 1 then
			return false
		end

		if (not battlefield.imprintModal or not battlefield.imprintModal.active) and Imprint and Imprint.absorbLockHitTest then
			local v2 = Imprint.absorbLockHitTest(a1, a2)

			if v2 then
				v2.absorbLocked = v2.absorbLocked ~= true

				local absorbLockDisplayUnit = Imprint._absorbLockDisplayUnit

				if absorbLockDisplayUnit and absorbLockDisplayUnit ~= v2 then
					absorbLockDisplayUnit.absorbLocked = v2.absorbLocked
				end

				return true
			end
		end

		if Imprint and Imprint.isHoldActive and Imprint.isHoldActive() and (not battlefield.imprintModal or not battlefield.imprintModal.active) and Imprint.cancelHold then
			Imprint.cancelHold()
		end

		if self2.locked and self2.target and (not battlefield.imprintModal or not battlefield.imprintModal.active) then
			local candidate = self2.candidate
			local v3 = candidate and candidate.ref and self2.target.ref and candidate.ref == self2.target.ref
			local v4 = false

			if not v3 and Imprint then
				if Imprint.hitTest and Imprint.hitTest(a1, a2) then
					v4 = true
				elseif Imprint.absorbLvHitTest and Imprint.absorbLvHitTest(a1, a2) then
					v4 = true
				elseif Imprint.absorbLockHitTest and Imprint.absorbLockHitTest(a1, a2) then
					v4 = true
				elseif Imprint.isPanelHovered and Imprint.isPanelHovered(a1, a2) then
					v4 = true
				end
			end

			if not v3 and not v4 then
				self2:toggleLock()
			end
		end

		if battlefield.imprintModal and battlefield.imprintModal.active then
			if ui and ui.pauseOverlayState and ui.pauseOverlayState.active then
				return false
			end

			if Imprint and Imprint.hudHitTest then
				local v5 = Imprint.hudHitTest(a1, a2)

				if v5 and v5.kind == "cancel" then
					local gTutorial = rawget(_G, "Tutorial")

					if gTutorial and gTutorial.requiresAbsorbConfirmOnly and gTutorial.requiresAbsorbConfirmOnly() then
						return true
					end

					if Imprint.triggerCancel then
						Imprint.triggerCancel()
					else
						battlefield._imprintModalResolve = nil
						battlefield.imprintModal = nil
					end

					return true
				end
			end

			if Imprint and Imprint.modalHitTest then
				local v6 = Imprint.modalHitTest(a1, a2)

				if v6 then
					local gTutorial2 = rawget(_G, "Tutorial")

					if gTutorial2 and gTutorial2.requiresAbsorbConfirmOnly and gTutorial2.requiresAbsorbConfirmOnly() and v6.kind ~= "confirm" and v6.kind ~= "insert" then
						return true
					end

					local imprintModal = battlefield.imprintModal
					local absorber = imprintModal and imprintModal.absorber
					local victim = imprintModal and imprintModal.victim
					local maxSlots = tonumber(imprintModal and imprintModal.maxSlots) or 1

					if v6.kind == "confirm" then
						battlefield._imprintModalResolve = {
							action = "confirm",
							absorber = absorber,
							victim = victim
						}
						battlefield.imprintModal = nil

						if victim and battlefield.dropRoster then
							battlefield:dropRoster(victim)
						end

						return true
					elseif v6.kind == "upgrade" then
						if Imprint and Imprint.triggerUpgrade then
							Imprint.triggerUpgrade(v6.slot)
						else
							local slot = tonumber(v6.slot) or 1

							battlefield._imprintModalResolve = {
								action = "confirm",
								absorber = absorber,
								victim = victim,
								slot = slot
							}
							battlefield.imprintModal = nil

							if victim and battlefield.dropRoster then
								battlefield:dropRoster(victim)
							end
						end

						return true
					elseif v6.kind == "absorbAll" then
						require("src.game.combat").mass_absorb.press(battlefield)

						return true
					elseif v6.kind == "convert" then
						if Imprint and Imprint.triggerConvert then
							Imprint.triggerConvert()
						else
							battlefield._imprintModalResolve = {
								action = "convert",
								absorber = absorber,
								victim = victim
							}
							battlefield.imprintModal = nil

							if victim and battlefield.dropRoster then
								battlefield:dropRoster(victim)
							end
						end

						return true
					elseif v6.kind == "replace" or v6.kind == "insert" then
						if Imprint and Imprint.triggerConfirm and v6.kind == "insert" then
							Imprint.triggerConfirm(v6.slot, v6.kind)
						elseif Imprint and Imprint.triggerChange and v6.kind == "replace" then
							Imprint.triggerChange(v6.slot)
						else
							local slot2 = tonumber(v6.slot) or 1

							if slot2 < 1 then
								slot2 = 1
							end

							if maxSlots < slot2 then
								slot2 = maxSlots
							end

							battlefield._imprintModalResolve = {
								absorber = absorber,
								victim = victim,
								action = v6.kind,
								slot = slot2
							}
							battlefield.imprintModal = nil

							if victim and battlefield.dropRoster then
								battlefield:dropRoster(victim)
							end
						end

						return true
					end
				end
			end

			return true
		end

		return false
	end

	local function fn44(bf, unit)
		if not bf or not unit then
			return false
		end

		if unit.ref and unit.ref.spawnHold then
			return false
		end

		if bf.gameOver and unit.kind == "ally" and unit.ref then
			return unit.ref.alive ~= false
		end

		if bf.mode == "battle" then
			if unit.kind == "enemy" and unit.ref and bf.sandboxMode == true then
				for i, enemy in ipairs(bf.enemies or {}) do
					if enemy == unit.ref and enemy.alive and not enemy.dying then
						return true
					end
				end

				return false
			end

			if unit.kind ~= "ally" or not unit.ref then
				return false
			end

			for j, ally in ipairs(bf.allies or {}) do
				if ally == unit.ref and ally.alive and not ally._miracleHidden then
					return true
				end
			end

			return false
		else
			if unit.kind ~= "roster" or not unit.ref then
				return false
			end

			if unit.ref.isGuardianGolem then
				return require("src.game.combat").guardian_golem.owned(bf) and unit.ref == bf._guardianGolemPreview
			end

			for k, rosterUnit in ipairs(bf.rosterUnits or {}) do
				if rosterUnit == unit.ref then
					return true
				end
			end

			return false
		end
	end

	function v1.toggleLock(self2)
		self2.locked = not self2.locked

		if self2.locked and self2.candidate then
			if self2.target == nil then
				self2.target = self2.candidate
			end

			self2.lockedTarget = self2.target
			self2.state = "VISIBLE"
			self2.fade = 1
			self2.pinSide = nil
		elseif not self2.locked then
			self2.lockedTarget = nil
			self2.state = "IDLE"
			self2.fade = 0
			self2.target = nil
			self2.pinSide = nil
		end
	end

	local function fn45(bf, a1, a2, a3)
		if not bf or type(bf.area) ~= "table" or type(bf.area.x) ~= "number" or type(bf.area.y) ~= "number" or type(bf.area.w) ~= "number" or type(bf.area.h) ~= "number" then
			return nil
		end

		local function fn65(unit5, a4, assets)
			if unit5 and (unit5.subclass == "마그누스" or unit5.subclassName == "마그누스" or unit5.subclassKey == "마그누스") then
				return true
			end

			if assets and assets.units and assets.units.마그누스 and a4 == assets.units.마그누스 then
				return true
			end

			return false
		end

		local function fn66(unit5, a4, assets)
			if unit5 and (unit5.subclass == "카오스" or unit5.subclassName == "카오스" or unit5.subclassKey == "카오스") then
				return true
			end

			if assets and assets.units and assets.units.카오스 and a4 == assets.units.카오스 then
				return true
			end

			return false
		end

		local function fn67(unit5, a4, assets)
			if unit5 and (unit5.subclass == "크러셔" or unit5.subclassName == "크러셔" or unit5.subclassKey == "크러셔") then
				return true
			end

			if assets and assets.units and assets.units.크러셔 and a4 == assets.units.크러셔 then
				return true
			end

			return false
		end

		local function fn68(a4, a5, a6, a7)
			if not a4 or not a4.bounds then
				return 0
			end

			local bounds = a4.bounds[a5] and a4.bounds[a5][a6]

			bounds = bounds or a4.bounds.idle and a4.bounds.idle[1]

			if not bounds then
				return 0
			end

			local frameW = a4.frameW or 0

			return (bounds.x + bounds.w * 0.5 - frameW * 0.5) * (a7 or 1)
		end

		local function fn69(a4, a5)
			if not a4 or not a4.bounds or not a4.bounds.idle or not a4.bounds.idle[1] then
				return 0
			end

			local idle = a4.bounds.idle[1]
			local frameW = a4.frameW or 0

			return (idle.x + idle.w * 0.5 - frameW * 0.5) * (a5 or 1)
		end

		local function fn70(a4, a5)
			if not a4 or not a4.bounds or not a4.bounds.idle or not a4.bounds.idle[1] then
				return nil
			end

			local idle = a4.bounds.idle[1]

			return (idle.y + idle.h or 0) * (a5 or 1)
		end

		local function fn71(a4, a5)
			local magnusSpriteOffset = v1.ui and v1.ui.battle and v1.ui.battle.magnusSpriteOffset
			local v6 = magnusSpriteOffset and magnusSpriteOffset.x or -3
			local v7 = magnusSpriteOffset and magnusSpriteOffset.y or -1
			local v8 = a5 or 1

			return math.floor(v6 * v8 + 0.5), math.floor(v7 * v8 + 0.5)
		end

		local v2
		local v3
		local v4

		local function fn72(unit5, a4, symbol2, a5, a6)
			if unit5 and (unit5.isUndyingSoul or unit5.spawnHold) then
				return
			end

			a6 = require("src.game.combat").wooden_watchtower.visualY(unit5, a6)

			local v6 = a5
			local v7 = a6

			if unit5 and unit5.hitShake and unit5.hitShake.t and unit5.hitShake.dur then
				local v8 = math.max(0, math.min(1, (unit5.hitShake.t or 0) / (unit5.hitShake.dur or 0.11)))
				local amp = math.floor((unit5.hitShake.amp or 2) * (1 - v8) + 0.5)

				if amp > 0 then
					v6 = v6 + amp * (math.floor((unit5.hitShake.t or 0) * 60) % 2 == 0 and -1 or 1)
				end
			end

			local v9 = a1 - v6
			local v10 = a2 - v7
			local distSq = v9 * v9 + v10 * v10
			local v11 = s12

			if fn65(unit5, nil, bf.assets) or fn66(unit5, nil, bf.assets) or fn67(unit5, nil, bf.assets) then
				v11 = v11 * 2.5
			elseif unit5 and (unit5.sym == "M" or unit5.sym == "D" or unit5.isColossus) then
				v11 = v11 * 2
			end

			local units = bf.assets and bf.assets.units
			local subclass = unit5 and units and units[unit5.subclassKey or unit5.subclassName or unit5.subclass]

			if subclass and subclass.pixelScaleBase then
				local spriteAnchorUniformScale = require("src.ui.widgets").sprite_anchor.uniformScale(subclass, v1.ui.battle and v1.ui.battle.allySize32 or 64)

				v11 = math.max(v11, math.max(subclass.frameW, subclass.frameH) * spriteAnchorUniformScale)
			end

			if a3 and a3.ref == unit5 then
				v11 = v11 * 1.8
			end

			local v12 = false

			if a4 == "enemy" and bf.sandboxMode == true and unit5 and unit5.colX and unit5.colY and unit5.colW and unit5.colH then
				local v13 = 0

				v12 = a1 >= unit5.colX - v13 and a1 <= unit5.colX + unit5.colW + v13 and a2 >= unit5.colY - v13 and a2 <= unit5.colY + unit5.colH + v13
			end

			if v12 or distSq <= v11 * v11 then
				local assets = bf.assets
				local v14
				local v15
				local v16
				local v17
				local v18

				if bf.mode == "battle" and a4 == "ally" and unit5 then
					if unit5.sym == "Joker" or unit5.sym == "J" then
						local star = tonumber(unit5.rank or unit5.star or 1) or 1

						v14 = assets and assets.units and (unit5.subclassKey and assets.units[unit5.subclassKey] or unit5.subclassName and assets.units[unit5.subclassName] or unit5.subclass and assets.units[unit5.subclass] or star >= 3 and assets.units.Illusionist or star >= 2 and assets.units.Trickster or assets.units.Jester or assets.units.Joker or assets.units.J)
					elseif unit5.sym == "W" then
						if assets and assets.units then
							if unit5.subclassKey and assets.units[unit5.subclassKey] then
								v14 = assets.units[unit5.subclassKey]
							elseif unit5.subclassName and assets.units[unit5.subclassName] then
								v14 = assets.units[unit5.subclassName]
							else
								local rank = unit5.rank or unit5.star or 1

								if rank >= 3 and assets.units.MiniSwordMan03 then
									v14 = assets.units.MiniSwordMan03
								elseif rank >= 2 and assets.units.MiniSwordMan02 then
									v14 = assets.units.MiniSwordMan02
								else
									v14 = assets.units.MiniSwordMan
								end
							end
						end
					elseif unit5.sym == "A" then
						if assets and assets.units then
							if unit5.subclassKey and assets.units[unit5.subclassKey] then
								v14 = assets.units[unit5.subclassKey]
							elseif unit5.subclassName and assets.units[unit5.subclassName] then
								v14 = assets.units[unit5.subclassName]
							else
								local rank2 = unit5.rank or unit5.star or 1

								if rank2 >= 3 and assets.units.MiniArcherMan03 then
									v14 = assets.units.MiniArcherMan03
								elseif rank2 >= 2 and assets.units.MiniArcherMan02 then
									v14 = assets.units.MiniArcherMan02
								else
									v14 = assets.units.MiniArcherMan
								end
							end
						end
					elseif unit5.sym == "S" then
						if assets and assets.units then
							if unit5.subclassKey and assets.units[unit5.subclassKey] then
								v14 = assets.units[unit5.subclassKey]
							elseif unit5.subclassName and assets.units[unit5.subclassName] then
								v14 = assets.units[unit5.subclassName]
							elseif unit5.subclass and assets.units[unit5.subclass] then
								v14 = assets.units[unit5.subclass]
							else
								local rank3 = unit5.rank or unit5.star or 1

								if rank3 >= 3 and assets.units.MiniSpearMan03 then
									v14 = assets.units.MiniSpearMan03
								elseif rank3 >= 2 and assets.units.MiniSpearMan02 then
									v14 = assets.units.MiniSpearMan02
								else
									v14 = assets.units.MiniSpearMan
								end
							end
						end
					elseif unit5.sym == "M" then
						if assets and assets.units then
							if unit5.subclassKey and assets.units[unit5.subclassKey] then
								v14 = assets.units[unit5.subclassKey]
							elseif unit5.subclassName and assets.units[unit5.subclassName] then
								v14 = assets.units[unit5.subclassName]
							elseif unit5.subclass and assets.units[unit5.subclass] then
								v14 = assets.units[unit5.subclass]
							else
								local rank4 = unit5.rank or unit5.star or 1
								local v19 = unit5 and fn1(unit5.grade) or "normal"

								if rank4 >= 3 and assets.units["현자 엘프"] then
									v14 = assets.units["현자 엘프"]
								elseif rank4 >= 2 and assets.units.주술사 then
									v14 = assets.units.주술사
								elseif rank4 <= 1 and v19 == "advanced" and assets.units.마도사 then
									v14 = assets.units.마도사
								else
									v14 = assets.units.MiniMage
								end
							end
						end
					elseif unit5.sym == "H" then
						if assets and assets.units then
							if unit5.subclassKey and assets.units[unit5.subclassKey] then
								v14 = assets.units[unit5.subclassKey]
							elseif unit5.subclassName and assets.units[unit5.subclassName] then
								v14 = assets.units[unit5.subclassName]
							elseif unit5.subclass and assets.units[unit5.subclass] then
								v14 = assets.units[unit5.subclass]
							else
								local rank5 = unit5.rank or unit5.star or 1
								local v20 = fn1(unit5.grade)

								if rank5 == 3 and (v20 == "prism" or unit5 and unit5.jackpot5th == true) and assets.units["숲의 심장"] then
									v14 = assets.units["숲의 심장"]
								elseif rank5 == 2 and (v20 == "prism" or unit5 and unit5.jackpot5th == true) and assets.units.실반 then
									v14 = assets.units.실반
								elseif rank5 <= 1 and (v20 == "prism" or unit5 and unit5.jackpot5th == true) and assets.units.환수기병 then
									v14 = assets.units.환수기병
								elseif rank5 <= 1 and v20 == "advanced" and assets.units.철기병 then
									v14 = assets.units.철기병
								elseif rank5 >= 3 and assets.units.MiniHorseMan03 then
									v14 = assets.units.MiniHorseMan03
								elseif rank5 >= 2 and assets.units.돌격병 then
									v14 = assets.units.돌격병
								else
									v14 = assets.units.기병
								end
							end
						end
					elseif unit5.sym == "D" then
						if assets and assets.units then
							if unit5.subclassKey and assets.units[unit5.subclassKey] then
								v14 = assets.units[unit5.subclassKey]
							elseif unit5.subclassName and assets.units[unit5.subclassName] then
								v14 = assets.units[unit5.subclassName]
							elseif unit5.subclass and assets.units[unit5.subclass] then
								v14 = assets.units[unit5.subclass]
							else
								local rank6 = unit5.rank or unit5.star or 1
								local v21 = fn1(unit5.grade)

								if rank6 <= 1 and v21 == "prism" and assets.units.천사 then
									v14 = assets.units.천사
								elseif rank6 <= 1 and v21 == "legendary" and assets.units.셰이드 then
									v14 = assets.units.셰이드
								elseif rank6 <= 1 and v21 == "rare" and assets.units.수호자 then
									v14 = assets.units.수호자
								elseif rank6 <= 1 and v21 == "advanced" and assets.units.드루이드 then
									v14 = assets.units.드루이드
								elseif rank6 >= 3 and assets.units["현자 엘프"] then
									v14 = assets.units["현자 엘프"]
								elseif rank6 >= 2 and assets.units.황제 then
									v14 = assets.units.황제
								else
									v14 = assets.units.결투사
								end
							end
						end
					elseif type(unit5.sym) == "string" and unit5.sym:find("ENEMY_") then
						local v22 = unit5.sym:sub(7)

						if assets and assets.units then
							if assets.units[v22] then
								v14 = assets.units[v22]
							elseif unit5.skin and assets.units[unit5.skin] then
								v14 = assets.units[unit5.skin]
							elseif assets.units["Mini" .. v22] then
								v14 = assets.units["Mini" .. v22]
							end
						end
					end

					v15 = unit5.anim and unit5.anim.name or "idle"
					v16 = unit5.anim and unit5.anim.frame or 1
				else
					if symbol2 == "Joker" or symbol2 == "J" then
						local star2 = tonumber(unit5 and (unit5.rank or unit5.star) or 1) or 1

						v14 = assets and assets.units and (unit5 and unit5.subclassKey and assets.units[unit5.subclassKey] or unit5 and unit5.subclassName and assets.units[unit5.subclassName] or unit5 and unit5.subclass and assets.units[unit5.subclass] or star2 >= 3 and assets.units.Illusionist or star2 >= 2 and assets.units.Trickster or assets.units.Jester or assets.units.Joker or assets.units.J)
					elseif symbol2 == "W" then
						if assets and assets.units then
							if unit5 and unit5.subclassKey and assets.units[unit5.subclassKey] then
								v14 = assets.units[unit5.subclassKey]
							elseif unit5 and unit5.subclassName and assets.units[unit5.subclassName] then
								v14 = assets.units[unit5.subclassName]
							else
								local star3 = unit5 and (unit5.rank or unit5.star) or 1

								if star3 >= 3 and assets.units.MiniSwordMan03 then
									v14 = assets.units.MiniSwordMan03
								elseif star3 >= 2 and assets.units.MiniSwordMan02 then
									v14 = assets.units.MiniSwordMan02
								else
									v14 = assets.units.MiniSwordMan
								end
							end
						end
					elseif symbol2 == "A" then
						if assets and assets.units then
							if unit5 and unit5.subclassKey and assets.units[unit5.subclassKey] then
								v14 = assets.units[unit5.subclassKey]
							elseif unit5 and unit5.subclassName and assets.units[unit5.subclassName] then
								v14 = assets.units[unit5.subclassName]
							else
								local star4 = unit5 and (unit5.rank or unit5.star) or 1

								if star4 >= 3 and assets.units.MiniArcherMan03 then
									v14 = assets.units.MiniArcherMan03
								elseif star4 >= 2 and assets.units.MiniArcherMan02 then
									v14 = assets.units.MiniArcherMan02
								else
									v14 = assets.units.MiniArcherMan
								end
							end
						end
					elseif symbol2 == "S" then
						if assets and assets.units then
							if unit5 and unit5.subclassKey and assets.units[unit5.subclassKey] then
								v14 = assets.units[unit5.subclassKey]
							elseif unit5 and unit5.subclassName and assets.units[unit5.subclassName] then
								v14 = assets.units[unit5.subclassName]
							elseif unit5 and unit5.subclass and assets.units[unit5.subclass] then
								v14 = assets.units[unit5.subclass]
							else
								local star5 = unit5 and (unit5.rank or unit5.star) or 1

								if star5 >= 3 and assets.units.MiniSpearMan03 then
									v14 = assets.units.MiniSpearMan03
								elseif star5 >= 2 and assets.units.MiniSpearMan02 then
									v14 = assets.units.MiniSpearMan02
								else
									v14 = assets.units.MiniSpearMan
								end
							end
						end
					elseif symbol2 == "M" then
						if assets and assets.units then
							if unit5 and unit5.subclassKey and assets.units[unit5.subclassKey] then
								v14 = assets.units[unit5.subclassKey]
							elseif unit5 and unit5.subclassName and assets.units[unit5.subclassName] then
								v14 = assets.units[unit5.subclassName]
							elseif unit5 and unit5.subclass and assets.units[unit5.subclass] then
								v14 = assets.units[unit5.subclass]
							else
								local star6 = unit5 and (unit5.rank or unit5.star) or 1
								local v23 = unit5 and fn1(unit5.grade) or "normal"

								if star6 >= 3 and assets.units["현자 엘프"] then
									v14 = assets.units["현자 엘프"]
								elseif star6 >= 2 and assets.units.주술사 then
									v14 = assets.units.주술사
								elseif star6 <= 1 and v23 == "advanced" and assets.units.마도사 then
									v14 = assets.units.마도사
								else
									v14 = assets.units.MiniMage
								end
							end
						end
					elseif symbol2 == "H" then
						if assets and assets.units then
							if unit5 and unit5.subclassKey and assets.units[unit5.subclassKey] then
								v14 = assets.units[unit5.subclassKey]
							elseif unit5 and unit5.subclassName and assets.units[unit5.subclassName] then
								v14 = assets.units[unit5.subclassName]
							elseif unit5 and unit5.subclass and assets.units[unit5.subclass] then
								v14 = assets.units[unit5.subclass]
							else
								local star7 = unit5 and (unit5.rank or unit5.star) or 1
								local v24 = unit5 and fn1(unit5.grade) or "normal"

								if star7 == 3 and (v24 == "prism" or unit5 and unit5.jackpot5th == true) and assets.units["숲의 심장"] then
									v14 = assets.units["숲의 심장"]
								elseif star7 == 2 and (v24 == "prism" or unit5 and unit5.jackpot5th == true) and assets.units.실반 then
									v14 = assets.units.실반
								elseif star7 <= 1 and (v24 == "prism" or unit5 and unit5.jackpot5th == true) and assets.units.환수기병 then
									v14 = assets.units.환수기병
								elseif star7 <= 1 and v24 == "advanced" and assets.units.철기병 then
									v14 = assets.units.철기병
								elseif star7 >= 3 and assets.units.MiniHorseMan03 then
									v14 = assets.units.MiniHorseMan03
								elseif star7 >= 2 and assets.units.돌격병 then
									v14 = assets.units.돌격병
								else
									v14 = assets.units.기병
								end
							end
						end
					elseif symbol2 == "D" then
						if assets and assets.units then
							if unit5 and unit5.subclassKey and assets.units[unit5.subclassKey] then
								v14 = assets.units[unit5.subclassKey]
							elseif unit5 and unit5.subclassName and assets.units[unit5.subclassName] then
								v14 = assets.units[unit5.subclassName]
							elseif unit5 and unit5.subclass and assets.units[unit5.subclass] then
								v14 = assets.units[unit5.subclass]
							else
								local star8 = unit5 and (unit5.rank or unit5.star) or 1
								local v25 = fn1(unit5 and unit5.grade)

								if star8 <= 1 and v25 == "prism" and assets.units.천사 then
									v14 = assets.units.천사
								elseif star8 <= 1 and v25 == "legendary" and assets.units.셰이드 then
									v14 = assets.units.셰이드
								elseif star8 <= 1 and v25 == "rare" and assets.units.수호자 then
									v14 = assets.units.수호자
								elseif star8 <= 1 and v25 == "advanced" and assets.units.드루이드 then
									v14 = assets.units.드루이드
								elseif star8 >= 3 and assets.units["현자 엘프"] then
									v14 = assets.units["현자 엘프"]
								elseif star8 >= 2 and assets.units.황제 then
									v14 = assets.units.황제
								else
									v14 = assets.units.결투사
								end
							end
						end
					elseif type(symbol2) == "string" and symbol2:find("ENEMY_") then
						local v26 = symbol2:sub(7)

						if assets and assets.units then
							if assets.units[v26] then
								v14 = assets.units[v26]
							elseif unit5 and unit5.skin and assets.units[unit5.skin] then
								v14 = assets.units[unit5.skin]
							elseif assets.units["Mini" .. v26] then
								v14 = assets.units["Mini" .. v26]
							end
						end
					end

					v15 = unit5 and unit5.anim and unit5.anim.name or "idle"
					v16 = unit5 and unit5.anim and unit5.anim.frame or 1
				end

				local v27 = false

				if unit5 and unit5.isGuardianGolem then
					v14 = assets and assets.units and assets.units.GuardianGolem
					v15 = unit5.anim and unit5.anim.name or "idle"
					v16 = unit5.anim and unit5.anim.frame or 1

					local v28 = 32, 32
				end

				if unit5 and unit5.isColossus then
					v14 = assets and assets.units and (assets.units["거신 (Colossus)"] or assets.units.MiniColossus)
					v15 = unit5.anim and unit5.anim.name or "idle"
					v16 = unit5.anim and unit5.anim.frame or 1
				end

				if v14 and v14.imageData and v14.quads and v14.quads[v15] and v14.quads[v15][v16] then
					local v29, v30 = v14.frameW, v14.frameH
					local area = bf.area
					local scale = math.floor(12 * v1.ui.scale)
					local v31 = area.x + scale
					local v32 = area.y + scale + math.floor(28 * v1.ui.scale)
					local v33 = area.w - scale * 2
					local v34 = area.h - scale * 2 - math.floor(28 * v1.ui.scale)
					local v35 = 32
					local v36

					if bf.mode == "battle" then
						if v1.ui.battle and v1.ui.battle.allySize32 and v1.ui.battle.allySize32 > 0 then
							v36 = math.max(v35, math.floor(v1.ui.battle.allySize32 / v35) * v35)
						else
							local v37 = math.floor(math.min(v33, v34) * 0.12 * (v1.ui.battle and v1.ui.battle.unitScale or 1))

							v36 = v35 * math.max(1, math.ceil(v37 / v35))
						end
					elseif v1.ui.battle and v1.ui.battle.allySize32 and v1.ui.battle.allySize32 > 0 then
						v36 = math.max(v35, math.floor(v1.ui.battle.allySize32 / v35) * v35)
					else
						local v38 = math.floor(math.min(v33, v34) * 0.12 * (v1.ui.battle and v1.ui.battle.rosterScale or 1))

						v36 = v35 * math.max(1, math.ceil(v38 / v35))
					end

					local v39 = v36 / math.max(1, v30 or 32)
					local v40
					local v41

					if v14.pixelScaleBase and a4 ~= "enemy" then
						v40, v41, v39 = require("src.ui.widgets").sprite_anchor.allyTransform({
							x = a5,
							y = a6,
							sym = unit5 and unit5.sym
						}, v14, v36, v1.ui.battle)
					elseif v29 and v29 >= 40 or v30 and v30 >= 40 then
						v39 = v36 / math.max(1, v30 or 32)

						local v42 = v29 * v39
						local v43 = v30 * v39

						if fn65(unit5, v14, assets) then
							local v44 = v36
							local v45 = math.floor(a5 - v44 / 2)
							local v46 = math.floor(a6 - v44 / 2)
							local v47 = math.floor((v44 - v42) / 2 + 0.5)
							local v48 = fn69(v14, v39)

							v40 = v45 + v47 - v48

							local v49 = v46 + v44
							local v50 = fn70(v14, v39)

							if not v50 then
								v41 = v46
							else
								v41 = math.floor(v49 - v50 + 0.5)
							end

							local v51, v52 = fn71(v1.ui, math.abs(v39))

							v40 = v40 + v51
							v41 = v41 + v52
						elseif fn67(unit5, v14, assets) then
							if bf.mode ~= "battle" or a4 ~= "ally" then
								local v53 = v36
								local v54 = math.floor(a5 - v53 / 2)

								v41, v40 = math.floor(a6 - v53 / 2), v54 + math.floor((v53 - v42) / 2 + 0.5)
							else
								v40 = math.floor(a5 - v42 * 0.5)
								v41 = math.floor(a6 - v36 / 2)
							end
						elseif fn66(unit5, v14, assets) then
							local v55 = v36 / math.max(1, v29 or 32)
							local v56

							if v29 and v29 >= 48 or v30 and v30 >= 48 then
								v56 = math.max(1, math.ceil(v55 - 1e-06))
							else
								v56 = math.max(1, math.floor(v55 + 0.5))
							end

							v39 = v56
							v42 = v29 * v39
							v43 = v30 * v39

							if bf.mode == "battle" and a4 == "ally" then
								v40 = math.floor(a5 - v42 / 2)
								v41 = math.floor(a6 - v36 / 2) + v36 - v43
							else
								local v57 = v36
								local v58 = math.floor(a5 - v57 / 2)
								local v59 = math.floor(a6 - v57 / 2)
								local v60 = math.floor((v57 - v42) / 2 + 0.5)
								local v61 = v57 - v43

								v40 = v58 + v60
								v41 = v59 + v61
							end
						else
							v40 = math.floor(a5 - v42 / 2 + 0.5)
							v41 = math.floor(a6 + v36 / 2 - v43 + 0.5)
						end
					else
						local v62 = (v29 or 32) * v39
						local v63 = fn65(unit5, v14, assets) and fn68(v14, v15, v16, v39) or 0

						v40 = fn8(a5 - v62 / 2 - v63)
						v41 = fn8(a6 - v36 / 2)
					end

					if unit5 and unit5.hitShake and unit5.hitShake.t and unit5.hitShake.dur then
						local v64 = math.max(0, math.min(1, (unit5.hitShake.t or 0) / (unit5.hitShake.dur or 0.11)))
						local amp2 = math.floor((unit5.hitShake.amp or 2) * (1 - v64) + 0.5)

						if amp2 > 0 then
							v40 = v40 + amp2 * (math.floor((unit5.hitShake.t or 0) * 60) % 2 == 0 and -1 or 1)
						end
					end

					if a4 ~= "enemy" and unit5 then
						v40 = v40 + require("src.ui.widgets").sprite_anchor.turnShift(unit5, v14, v39)
					end

					if a4 == "enemy" then
						v39 = math.max(1, math.floor(v36 / 32 + 0.5))

						local v65 = (v29 or 32) * v39
						local v66 = (v30 or 32) * v39

						v40 = math.floor(a5 + 0.5) - math.floor(v65 / 2) + (unit5 and tonumber(unit5._enemyTurnX) or 0)
						v41 = math.floor(a6 + 0.5) - math.floor(v66 / 2)

						if unit5 and unit5.hitShake and unit5.hitShake.t and unit5.hitShake.dur then
							local v67 = math.max(0, math.min(1, (unit5.hitShake.t or 0) / (unit5.hitShake.dur or 0.11)))
							local amp3 = math.floor((unit5.hitShake.amp or 2) * (1 - v67) + 0.5)

							if amp3 > 0 then
								local v68 = math.floor((unit5.hitShake.t or 0) * 60) % 2 == 0 and -1 or 1

								v40 = math.floor(a5 + 0.5) + amp3 * v68 - math.floor(v65 / 2)
							end
						end
					end

					local v69 = v39
					local v70 = v39
					local v71 = (a1 - v40) / v69

					if a4 == "ally" and unit5 and unit5.facing == -1 then
						v71 = v29 - 1 - v71
					elseif a4 == "enemy" and unit5 and (unit5.facing or -1) < 0 then
						v71 = v29 - 1 - v71
					end

					local v72 = v71
					local v73 = (a2 - v41) / v70

					if not (v72 < 0) and not (v73 < 0) and not (v29 <= v72) and not (v30 <= v73) then
						local imgW, imgH = v14.image:getDimensions()
						local qx, qy, qw, qh = v14.quads[v15][v16]:getViewport()
						local v74 = math.floor(qx + v72)
						local v75 = math.floor(qy + v73)

						if v74 < 0 or v75 < 0 or imgW <= v74 or imgH <= v75 then
							v27 = false
						else
							local pxR, pxG, pxB, pxA = v14.imageData:getPixel(v74, v75)

							v27 = (pxA or 0) > 0.01
						end
					else
						v27 = false
					end

					if not v27 and a4 == "enemy" and bf.sandboxMode == true and unit5 and unit5.colX and unit5.colY and unit5.colW and unit5.colH and not (v14 and v14.imageData and v14.quads and v14.quads[v15] and v14.quads[v15][v16]) then
						local v76 = 0

						v27 = a1 >= unit5.colX - v76 and a1 <= unit5.colX + unit5.colW + v76 and a2 >= unit5.colY - v76 and a2 <= unit5.colY + unit5.colH + v76
					end

					if not v27 and v12 and not (v14 and v14.imageData and v14.quads and v14.quads[v15] and v14.quads[v15][v16]) then
						v27 = true
					end
				end

				if v27 and (not v3 or distSq < v3 or distSq == v3 and a6 > (v4 or -1000000000) or distSq == v3 and a6 == v4 and unit5 == v1.lastSelectedRef) then
					v2 = {
						ref = unit5,
						kind = a4,
						sym = symbol2,
						x = a5,
						y = a6
					}
					v3 = distSq
					v4 = a6
				end
			end
		end

		if bf.mode ~= "battle" then
			local unit4
			local v5

			if bf.rosterUnits and bf.rosterSymbols then
				for i, rosterUnit in ipairs(bf.rosterUnits) do
					if rosterUnit and rosterUnit._held then
						unit4 = rosterUnit
						v5 = bf.rosterSymbols[i]

						break
					end
				end
			end

			if bf._guardianGolemPreview and bf._guardianGolemPreview._held then
				unit4 = bf._guardianGolemPreview
				v5 = unit4.sym
			end

			if unit4 and unit4.x and unit4.y then
				fn72(unit4, "roster", v5 or "W", unit4.x, unit4.y)

				return v2
			end
		end

		if bf.mode == "battle" then
			for j, unit in ipairs(bf.allies or {}) do
				if unit.alive and not unit._miracleHidden then
					fn72(unit, "ally", unit.sym, unit.x, unit.y)
				end
			end

			if bf.sandboxMode == true then
				for k, unit2 in ipairs(bf.enemies or {}) do
					if unit2.alive and not unit2.dying then
						fn72(unit2, "enemy", unit2.sym or "ENEMY_" .. tostring(unit2.kind or "Goblin"), unit2.x, unit2.y)
					end
				end
			end
		else
			local guardianGolemPreparation = require("src.game.combat").guardian_golem.preparation(bf, 0, bf.area)

			if guardianGolemPreparation then
				fn72(guardianGolemPreparation, "roster", guardianGolemPreparation.sym, guardianGolemPreparation.x, guardianGolemPreparation.y)
			end

			for i2, symbol in ipairs(bf.rosterSymbols or {}) do
				local rosterUnits = bf.rosterUnits and bf.rosterUnits[i2]

				if rosterUnits then
					fn72(rosterUnits, "roster", symbol, rosterUnits.x, rosterUnits.y)
				end
			end

			if bf.sandboxMode == true then
				for i3, unit3 in ipairs(bf.enemies or {}) do
					if unit3.alive and not unit3.dying then
						fn72(unit3, "enemy", unit3.sym or "ENEMY_" .. tostring(unit3.kind or "Goblin"), unit3.x, unit3.y)
					end
				end
			end
		end

		return v2
	end

	local function fn46(a1, a2)
		return a1 and a2 and a1.ref == a2.ref
	end

	local function fn47(a1)
		if not a1.target then
			a1.cache = nil

			return
		end

		local battlefield = a1.battlefield
		local unit

		if a1.target.kind == "ally" then
			unit = fn24(a1.target.ref, battlefield, a1.ui)
		elseif a1.target.kind == "enemy" then
			unit = fn25(a1.target.ref)
		elseif not a1.target.ref or not a1.target.ref.stats then
			unit = s18(a1.target.sym)

			require("src.game.combat").tense_string.applyStatPreview(unit, a1.target.ref or {
				sym = a1.target.sym
			}, battlefield, a1.ui)
		else
			unit = fn28(a1.target.ref, battlefield, a1.ui)
		end

		if unit and a1.target.kind ~= "enemy" and a1.target.ref then
			local ref = a1.target.ref
			local Awakening = require("src.game.awakening")

			Awakening.applyStatPreview(unit, ref, battlefield)

			unit.awakeningStage = Awakening.stage(ref)
			unit.awakeningMaxRank = Awakening.maxRank(ref)

			if a1.target.kind ~= "ally" and not ref.stats then
				unit.rank = ref.rank or ref.star or unit.rank
			end
		end

		if not a1.cache or not a1.cache.info then
			a1.cache = {
				info = unit
			}
		else
			a1.cache.info = unit
		end

		local v2

		if a1._predActive and a1._predTarget then
			v2 = a1._predTarget
		elseif a1.target and a1.target.kind == "roster" then
			v2 = a1.target.ref
		end

		a1.cache.layout = fn37(a1.ui, unit, 120, a1.battlefield and a1.battlefield.assets, v2, a1._heldRef, a1._predSrcSym, a1.battlefield)
	end

	function v1.probeUnit(a1, bf, a2, a3)
		return fn45(bf, a2, a3, nil)
	end

	function v1.update(self2, a1, a2, a3, bf)
		self2.time = self2.time + a1
		self2.mouseX, self2.mouseY = fn8(a2), fn8(a3)
		self2.battlefield = bf

		if bf and bf.awakeningModal then
			self2.locked = false
			self2.state = "IDLE"
			self2.fade = 0
			self2.hoverT = 0
			self2.hideT = 0
			self2.target = nil
			self2.lockedTarget = nil
			self2.candidate = nil
			self2.cache = nil
			self2._predActive = false
			self2._predSrcSym = nil
			self2._predTarget = nil
			self2._predTargetSym = nil
			self2._heldRef = nil
			self2._heldSym = nil
			self2.crossPrevLayout = nil
			self2.crossPrevInfo = nil
			self2.crossT = 0
			self2._expandedFactionTooltip = nil

			return
		end

		if self2._expandedFactionTooltip then
			local expandedFactionTooltip = self2._expandedFactionTooltip
			local anchor = expandedFactionTooltip.anchor
			local v2

			if bf and bf.classSelect then
				v2 = bf.classSelect._hoveredFaction
			elseif Imprint then
				v2 = Imprint._hoveredFaction
			end

			if bf ~= expandedFactionTooltip.battlefield or (bf and bf.classSelect) ~= expandedFactionTooltip.selection or not v2 or v2.factionId ~= expandedFactionTooltip.factionId or a2 < anchor.x or a2 > anchor.x + anchor.w or a3 < anchor.y or a3 > anchor.y + anchor.h then
				self2._expandedFactionTooltip = nil
			end
		end

		local v3
		local v4

		if bf and bf.rosterUnits and bf.rosterSymbols then
			for i, rosterUnit in ipairs(bf.rosterUnits) do
				if rosterUnit and rosterUnit._held then
					v3 = rosterUnit
					v4 = bf.rosterSymbols[i]

					break
				end
			end
		end

		if bf and bf._guardianGolemPreview and bf._guardianGolemPreview._held then
			v3 = bf._guardianGolemPreview
			v4 = v3.sym
		end

		self2._heldRef = v3
		self2._heldSym = v4

		if bf and bf.imprintModal and bf.imprintModal.active then
			if Imprint and Imprint._cancelTriggered then
				Imprint._cancelTriggered = false
				bf._imprintModalResolve = nil
				bf.imprintModal = nil
			end

			if bf._absorbHold then
				local absorbAllRect = Imprint and Imprint._absorbAllRect
				local v5 = love.mouse.isDown(1) and absorbAllRect and a2 >= absorbAllRect.x and a2 <= absorbAllRect.x + absorbAllRect.w and a3 >= absorbAllRect.y and a3 <= absorbAllRect.y + absorbAllRect.h

				if bf._absorbHold.byPad then
					v5 = _G.Controller and _G.Controller.padHeld("absorb")
				end

				if bf._absorbHold.byKey then
					v5 = love.keyboard and love.keyboard.isDown(bf._absorbHold.byKey) or false
				end

				require("src.game.combat").mass_absorb.update(bf, a1, v5)
			end

			if bf.imprintModal and (bf._absorbHold or bf.imprintModal.veilLift) then
				require("src.game.combat").mass_absorb.easeVeil(bf, a1)
			end

			if Imprint and Imprint._convertTriggered then
				local imprintModal = bf.imprintModal
				local absorber = imprintModal and imprintModal.absorber
				local victim = imprintModal and imprintModal.victim

				Imprint._convertTriggered = false
				bf._imprintModalResolve = {
					action = "convert",
					absorber = absorber,
					victim = victim
				}
				bf.imprintModal = nil

				if victim and bf.dropRoster then
					bf:dropRoster(victim)
				end
			end

			if Imprint and Imprint._upgradeTriggered then
				local upgradeSlot = Imprint._upgradeSlot or 1
				local imprintModal2 = bf.imprintModal
				local absorber2 = imprintModal2 and imprintModal2.absorber
				local victim2 = imprintModal2 and imprintModal2.victim

				Imprint._upgradeTriggered = false
				Imprint._upgradeSlot = nil
				bf._imprintModalResolve = {
					action = "confirm",
					absorber = absorber2,
					victim = victim2,
					slot = upgradeSlot
				}
				bf.imprintModal = nil

				if victim2 and bf.dropRoster then
					bf:dropRoster(victim2)
				end
			end

			if Imprint and Imprint._confirmTriggered then
				local confirmSlot = Imprint._confirmSlot or 1
				local confirmAction = Imprint._confirmAction or "insert"
				local imprintModal3 = bf.imprintModal
				local absorber3 = imprintModal3 and imprintModal3.absorber
				local victim3 = imprintModal3 and imprintModal3.victim

				Imprint._confirmTriggered = false
				Imprint._confirmSlot = nil
				Imprint._confirmAction = nil
				bf._imprintModalResolve = {
					absorber = absorber3,
					victim = victim3,
					action = confirmAction,
					slot = confirmSlot
				}
				bf.imprintModal = nil

				if victim3 and bf.dropRoster then
					bf:dropRoster(victim3)
				end
			end

			if Imprint and Imprint._changeTriggered then
				local changeSlot = Imprint._changeSlot or 1
				local imprintModal4 = bf.imprintModal
				local absorber4 = imprintModal4 and imprintModal4.absorber
				local victim4 = imprintModal4 and imprintModal4.victim

				Imprint._changeTriggered = false
				Imprint._changeSlot = nil
				bf._imprintModalResolve = {
					action = "replace",
					absorber = absorber4,
					victim = victim4,
					slot = changeSlot
				}
				bf.imprintModal = nil

				if victim4 and bf.dropRoster then
					bf:dropRoster(victim4)
				end
			end
		end

		local mode = bf and bf.mode or nil

		if self2._lastMode ~= mode then
			local lastMode = self2._lastMode

			self2._lastMode = mode

			local v6 = false

			if self2.locked and self2.target and self2.target.ref then
				if lastMode ~= "battle" and mode == "battle" then
					if self2.target.kind == "roster" then
						local allyRef = self2.target.ref.allyRef

						if not allyRef and bf.allies then
							local v7

							if bf.rosterUnits then
								for j, rosterUnit2 in ipairs(bf.rosterUnits) do
									if rosterUnit2 == self2.target.ref then
										v7 = j

										break
									end
								end
							end

							if v7 then
								for k, ally in ipairs(bf.allies) do
									if ally.rosterIndex == v7 then
										allyRef = ally

										break
									end
								end
							end
						end

						if allyRef then
							self2.target = {
								kind = "ally",
								ref = allyRef,
								sym = self2.target.sym,
								x = allyRef.x,
								y = allyRef.y
							}
							self2.lockedTarget = self2.target
							v6 = true
						end
					end
				elseif lastMode == "battle" and mode ~= "battle" then
					v6 = false
				end
			end

			if not v6 then
				self2.locked = false
				self2.target = nil
				self2.lockedTarget = nil
				self2.state = "IDLE"
				self2.fade = 0
			end

			self2.candidate = nil
			self2._predActive = false
			self2._predTarget = nil
			self2._predTargetSym = nil
			self2._heldRef = nil
			self2._heldSym = nil
			self2.crossPrevLayout = nil
			self2.crossPrevInfo = nil
			self2.crossT = 0
		end

		if self2.crossT and self2.crossPrevLayout then
			self2.crossT = self2.crossT + a1

			if self2.crossT >= s16 then
				self2.crossPrevLayout = nil
				self2.crossPrevInfo = nil
				self2.crossT = 0
			end
		end

		if bf and (bf.gameOver or bf.victoryPending and bf.victoryPending.active or bf.imprintModal and bf.imprintModal.active) or self and self.pauseOverlayState and self.pauseOverlayState.active then
			local dpsHoverTarget = bf and bf.gameOver and self and self._dpsHoverTarget

			if dpsHoverTarget and require("src.game.combat").battle_results.isRosterUnit(dpsHoverTarget.ref) then
				local ref = dpsHoverTarget.ref
				local v8 = {
					kind = dpsHoverTarget.kind or "roster",
					ref = ref,
					sym = dpsHoverTarget.sym or ref.sym,
					x = dpsHoverTarget.x or self2.mouseX,
					y = dpsHoverTarget.y or self2.mouseY
				}

				if self2.target and self2.target.ref == ref and self2.target.kind == v8.kind then
					self2.target.x = v8.x
					self2.target.y = v8.y
					self2.target.sym = v8.sym
				else
					self2.target = v8
					self2.pinSide = nil
				end

				self2.locked = false
				self2.candidate = v8
				self2.state = "VISIBLE"
				self2.fade = 1
				self2.hoverT = 0
				self2.hideT = 0

				fn47(self2)

				return
			end

			if bf and bf.gameOver and self and self._gameOverBestUnitRect then
				local gameOverBestUnitRect = self._gameOverBestUnitRect
				local mouseX = self2.mouseX
				local mouseY = self2.mouseY

				if require("src.game.combat").battle_results.isRosterUnit(gameOverBestUnitRect.unit) and mouseX >= gameOverBestUnitRect.x and mouseX <= gameOverBestUnitRect.x + gameOverBestUnitRect.w and mouseY >= gameOverBestUnitRect.y and mouseY <= gameOverBestUnitRect.y + gameOverBestUnitRect.h then
					local v9 = true

					if gameOverBestUnitRect.imageData and gameOverBestUnitRect.quad and gameOverBestUnitRect.sx and gameOverBestUnitRect.sy then
						local sx = math.floor((mouseX - gameOverBestUnitRect.x) / gameOverBestUnitRect.sx)
						local sy = math.floor((mouseY - gameOverBestUnitRect.y) / gameOverBestUnitRect.sy)
						local qx, qy, qw, qh = gameOverBestUnitRect.quad:getViewport()
						local v10 = qx + sx
						local v11 = qy + sy

						if not (v10 >= 0) or not (v11 >= 0) or not (v10 < qx + qw) or not (v11 < qy + qh) then
							v9 = false
						else
							local v12, v13, v14, v15, v16 = pcall(function()
								return gameOverBestUnitRect.imageData:getPixel(v10, v11)
							end)

							if v12 then
								v9 = (v16 or 0) > 0.05
							end
						end
					end

					if not v9 then
						self2.locked = false
						self2.state = "IDLE"
						self2.fade = 0
						self2.target = nil
						self2.candidate = nil
					else
						local unit = gameOverBestUnitRect.unit
						local v17 = {
							kind = "roster",
							ref = unit,
							sym = unit.sym,
							x = gameOverBestUnitRect.x + gameOverBestUnitRect.w * 0.5,
							y = gameOverBestUnitRect.y + gameOverBestUnitRect.h * 0.5
						}

						if not self2.target or self2.target.ref ~= unit then
							self2.target = v17
							self2.pinSide = nil

							fn47(self2)
						end

						self2.state = "VISIBLE"
						self2.fade = 1

						return
					end
				end
			end

			self2.locked = false
			self2.state = "IDLE"
			self2.fade = 0
			self2.hoverT = 0
			self2.hideT = 0
			self2.pinSide = nil
			self2.target = nil
			self2.candidate = nil
			self2._predActive = false
			self2._predSrcSym = nil
			self2._predTarget = nil
			self2._predTargetSym = nil
			self2._heldRef = nil
			self2._heldSym = nil
			self2.crossPrevLayout = nil
			self2.crossPrevInfo = nil
			self2.crossT = 0
		elseif self2.locked then
			if self2.target and (self2.target.kind == "ally" or self2.target.kind == "enemy") and self2.target.ref then
				local ref2 = self2.target.ref

				if ref2.alive == false or ref2.dying == true then
					self2.locked = false
					self2.target = nil

					if self2.state ~= "IDLE" then
						self2.state = "PENDING_HIDE"
						self2.hideT = 0
					end
				end
			end

			if self2.locked and self2.target then
				fn47(self2)

				if self2.target.ref and self2.target.ref.x and self2.target.ref.y then
					self2.target.x = self2.target.ref.x
					self2.target.y = require("src.game.combat").wooden_watchtower.visualY(self2.target.ref)
				end
			end

			if bf and bf.classSelect and not bf.classSelect.resolving then
				self2.candidate = nil
				self2.hoverT = 0
				self2._predActive = false
				self2._predSrcSym = nil
				self2._predTarget = nil
				self2._predTargetSym = nil
			else
				self2.candidate = fn45(bf, self2.mouseX, self2.mouseY, self2.target)
			end
		elseif bf and bf.classSelect and not bf.classSelect.resolving then
			self2.locked = false
			self2.state = "IDLE"
			self2.fade = 0
			self2.hoverT = 0
			self2.hideT = 0
			self2.pinSide = nil
			self2.target = nil
			self2.candidate = nil
			self2._predActive = false
			self2._predSrcSym = nil
			self2._predTarget = nil
			self2._predTargetSym = nil
			self2._heldRef = nil
			self2._heldSym = nil
			self2.crossPrevLayout = nil
			self2.crossPrevInfo = nil
			self2.crossT = 0
		elseif self2.ui and (self2.ui._shopMode or self2.ui._stoneMode) then
			self2.locked = false
			self2.state = "IDLE"
			self2.fade = 0
			self2.hoverT = 0
			self2.hideT = 0
			self2.pinSide = nil
			self2.target = nil
			self2.candidate = nil
			self2._predActive = false
			self2._predSrcSym = nil
			self2._predTarget = nil
			self2._predTargetSym = nil
			self2._heldRef = nil
			self2._heldSym = nil
			self2.crossPrevLayout = nil
			self2.crossPrevInfo = nil
			self2.crossT = 0
		else
			self2.candidate = fn45(bf, self2.mouseX, self2.mouseY, self2.target)
		end

		if not self2.locked and self2.ui and self2.ui._dpsHoverTarget then
			local dpsHoverTarget2 = self2.ui._dpsHoverTarget

			if dpsHoverTarget2 and dpsHoverTarget2.ref then
				self2.candidate = {
					kind = dpsHoverTarget2.kind or "roster",
					ref = dpsHoverTarget2.ref,
					sym = dpsHoverTarget2.sym or dpsHoverTarget2.ref.sym,
					x = dpsHoverTarget2.ref.x or dpsHoverTarget2.x or self2.mouseX,
					y = dpsHoverTarget2.ref.y or dpsHoverTarget2.y or self2.mouseY
				}
			end
		end

		if bf and bf.mode ~= "battle" then
			if bf.absorbMode ~= false then
				local v18
				local symbol

				if self2._heldRef and self2._showConfirm then
					self2._showConfirm = false
					self2._confirmT = 0
					self2.state = "IDLE"
					self2.target = nil
					self2.fade = 0
				end

				if self2._heldRef and not self2._heldRef.isGuardianGolem and not self2._heldRef.isShadowMinion and self2._heldRef.absorbLocked ~= true and not self2._heldRef._camelCarry then
					local absorbTargetAim = require("src.game.combat").absorb_target.aim(bf, self2._heldRef, self2._heldSym, self2.mouseX, self2.mouseY)

					if absorbTargetAim then
						v18 = absorbTargetAim.ref
						symbol = absorbTargetAim.sym
					end
				end

				local heldRef = self2._heldRef
				local heldSym = self2._heldSym

				self2._predOver = self2._predOver or 0
				self2._predOut = self2._predOut or 0
				self2._predActive = self2._predActive or false

				if not v18 or not heldRef then
					if self2._predActive then
						local v19 = self2._heldRef and {
							kind = "roster",
							ref = self2._heldRef,
							sym = self2._heldSym,
							x = self2._heldRef.x,
							y = self2._heldRef.y
						} or self2.locked and self2.lockedTarget

						if v19 and self2.target and self2.target.ref ~= v19.ref then
							self2.crossPrevLayout = self2.cache and self2.cache.layout or nil
							self2.crossPrevInfo = self2.cache and self2.cache.info or nil
							self2.crossT = 0
							self2.target = v19

							fn47(self2)
						end

						self2._predOut = self2._predOut + a1

						if self2._predOut >= 0.1 then
							self2._predActive = false
							self2._predSrcSym = nil

							local v20 = self2._heldRef and {
								kind = "roster",
								ref = self2._heldRef,
								sym = self2._heldSym,
								x = self2._heldRef.x,
								y = self2._heldRef.y
							} or self2.locked and self2.lockedTarget

							if v20 and (not self2.target or self2.target.ref ~= v20.ref) then
								self2.crossPrevLayout = nil
								self2.crossPrevInfo = nil
								self2.crossT = 0
								self2.target = v20

								fn47(self2)
							end
						end
					end

					self2._predOver = 0
					self2._predTarget = nil
					self2._predTargetSym = nil
				else
					if not self2._predTarget or self2._predTarget ~= v18 then
						self2._predOver = 0
					end

					self2._predTarget = v18
					self2._predTargetSym = symbol
					self2._predOver = self2._predOver + a1
					self2._predOut = 0

					if not self2._predActive and self2._predOver >= 0.2 then
						self2._predActive = true
						self2._predSrcSym = heldSym
						self2.crossPrevLayout = self2.cache and self2.cache.layout or nil
						self2.crossPrevInfo = self2.cache and self2.cache.info or nil
						self2.crossT = 0
						self2.target = {
							kind = "roster",
							ref = v18,
							sym = symbol,
							x = v18.x,
							y = v18.y
						}

						fn47(self2)
					end
				end

				if self2._predActive and self2._predTarget then
					self2.candidate = {
						kind = "roster",
						ref = self2._predTarget,
						sym = self2._predTargetSym,
						x = self2._predTarget.x,
						y = self2._predTarget.y
					}
				end

				if self2._predActive and (not self2._heldRef or not self2._heldRef._held) then
					self2._predActive = false
					self2._predSrcSym = nil

					if not self2.locked or not self2.lockedTarget then
						self2.state = "IDLE"
						self2.target = nil
						self2.fade = 0
					else
						self2.target = self2.lockedTarget
						self2.state = "VISIBLE"
						self2.fade = 1

						fn47(self2)
					end
				end
			else
				self2._predActive = false
				self2._predSrcSym = nil
				self2._predTarget = nil
				self2._predTargetSym = nil
			end
		else
			self2._predActive = false
			self2._showConfirm = false
			self2._predSrcSym = nil
			self2._predTarget = nil
			self2._predTargetSym = nil
		end

		require("src.ui.effects").wasteland_camel.hover(self2, bf)

		if self2.candidate then
			self2.lastSelectedRef = self2.candidate.ref
		end

		local candidate = self2.candidate
		local lastHoverRef = self2._lastHoverRef
		local lastHoverKind = self2._lastHoverKind

		if not (self2._heldRef and self2._heldRef._held or self2._heldRef ~= nil) and candidate and candidate.ref and (candidate.ref ~= lastHoverRef or candidate.kind ~= lastHoverKind) then
			local unitHover = bf and bf.assets and bf.assets.audio and bf.assets.audio.unitHover

			if unitHover then
				local sfxVolume = self2.ui and self2.ui.menuSettings and self2.ui.menuSettings.sfxVolume or 1
				local unitHover2 = bf.assets and bf.assets.audioBaseGain and bf.assets.audioBaseGain.unitHover or 1

				if unitHover.setVolume then
					unitHover:setVolume(sfxVolume * unitHover2)
				end

				if unitHover.isPlaying and unitHover:isPlaying() then
					unitHover:stop()
				end

				unitHover:play()
			end
		end

		if not candidate or not candidate.ref then
			self2._lastHoverRef = nil
			self2._lastHoverKind = nil
		else
			self2._lastHoverRef = candidate.ref
			self2._lastHoverKind = candidate.kind
		end

		if self2.target and self2.target.ref then
			local v21 = bf and bf.mode == "battle"
			local v22 = bf and bf.gameOver and self2.target.kind == "ally"
			local v23 = bf and bf.sandboxMode == true and self2.target.kind == "enemy"

			if v21 and self2.target.kind == "roster" or not v21 and not v22 and (self2.target.kind == "ally" or self2.target.kind == "enemy" and not v23) then
				self2.locked = false
				self2.target = nil
				self2.lockedTarget = nil
				self2.state = "IDLE"
				self2.fade = 0
			end
		end

		if not self2.locked then
			if self2.state == "IDLE" then
				self2.state = "HOVERING"
				self2.hoverT = 0
			elseif self2.state == "HOVERING" then
				if not not self2.candidate then
					if not self2.target or not fn46(self2.candidate, self2.target) then
						self2.hoverT = self2.hoverT + a1

						if self2.hoverT >= s13 then
							self2.target = self2.candidate
							self2.state = "VISIBLE"
							self2.fade = 0
							self2.pinSide = nil

							fn47(self2)
						end
					end
				else
					self2.state = "IDLE"
					self2.hoverT = 0
				end
			elseif self2.state == "VISIBLE" then
				if self2.fade < 1 then
					self2.fade = math.min(1, self2.fade + a1 / s15)
				end

				if not self2.candidate then
					self2.state = "PENDING_HIDE"
					self2.hideT = 0
				elseif not fn46(self2.candidate, self2.target) then
					self2.crossPrevLayout = self2.cache and self2.cache.layout or nil
					self2.crossPrevInfo = self2.cache and self2.cache.info or nil
					self2.crossT = 0
					self2.target = self2.candidate
					self2.pinSide = nil

					fn47(self2)
				else
					fn47(self2)
				end
			elseif self2.state == "PENDING_HIDE" then
				self2.hideT = self2.hideT + a1

				if self2.candidate and fn46(self2.candidate, self2.target) then
					self2.state = "VISIBLE"
					self2.fade = 1
				elseif self2.candidate and not fn46(self2.candidate, self2.target) then
					self2.crossPrevLayout = self2.cache and self2.cache.layout or nil
					self2.crossPrevInfo = self2.cache and self2.cache.info or nil
					self2.crossT = 0
					self2.target = self2.candidate
					self2.state = "VISIBLE"
					self2.pinSide = nil

					fn47(self2)
				elseif self2.hideT >= s14 then
					if self2.fade > 0 then
						self2.fade = math.max(0, self2.fade - a1 / s15)

						if self2.fade <= 0 then
							self2.state = "IDLE"
							self2.target = nil
							self2.pinSide = nil
						end
					else
						self2.state = "IDLE"
						self2.target = nil
						self2.pinSide = nil
					end
				else
					self2.fade = 1
				end
			end
		else
			if self2.state == "IDLE" then
				self2.state = "VISIBLE"
				self2.fade = 1
			end

			if self2.fade < 1 then
				self2.fade = math.min(1, self2.fade + a1 / s15)
			end

			if not self2._predActive then
				if self2.lockedTarget and (not self2.target or self2.target.ref ~= self2.lockedTarget.ref) then
					self2.target = self2.lockedTarget
					self2.pinSide = nil

					fn47(self2)
				end

				if self2.target and self2.target.ref then
					self2.target.x = self2.target.ref.x
					self2.target.y = require("src.game.combat").wooden_watchtower.visualY(self2.target.ref)
				end
			end

			fn47(self2)
		end
	end

	function v1.beginFrame(self2)
		self2._iconTooltipFrame = (self2._iconTooltipFrame or 0) + 1
		self2._outlineDrawnThisFrame = false
		self2._selectedOutlineDrawnThisFrame = false
		self2._statIconHover = nil
		self2._statBox = nil
	end

	function v1.iconTooltipReveal(self2, a1, a2, a3)
		local tooltip = self2.ui and self2.ui.synergyWindow and self2.ui.synergyWindow.tooltip or {}
		local now = love.timer and love.timer.getTime and love.timer.getTime() or os.clock()
		local iconTooltipFrame = self2._iconTooltipFrame or 0
		local classSelect = self2.battlefield and self2.battlefield.classSelect or self2.target and self2.target.ref

		self2._iconTooltipAnim = self2._iconTooltipAnim or {}

		local iconTooltipAnim = self2._iconTooltipAnim[a1]

		if not iconTooltipAnim or iconTooltipAnim.key ~= a2 or iconTooltipAnim.owner ~= classSelect or iconTooltipAnim.frame < iconTooltipFrame - 1 then
			iconTooltipAnim = {
				key = a2,
				owner = classSelect,
				t0 = now
			}
			self2._iconTooltipAnim[a1] = iconTooltipAnim
		end

		iconTooltipAnim.frame = iconTooltipFrame

		local fadeTime = math.max(0.001, tonumber(tooltip.fadeTime) or s15)
		local v2 = 1 - (1 - math.max(0, math.min(1, (now - iconTooltipAnim.t0 - (a3 or 0)) / fadeTime)))^3

		return v2, (1 - v2) * (tonumber(tooltip.risePx) or 2)
	end

	function v1.isHighlighted(self2, a1, a2)
		if a2 and a2.spawnHold then
			return false
		end

		local battlefield = self2.battlefield

		if battlefield and battlefield.imprintModal and battlefield.imprintModal.active then
			return false
		end

		if self2.ui and self2.ui.pauseOverlayState and self2.ui.pauseOverlayState.active then
			return false
		end

		local v2 = self2.target and self2.target.kind == a1 and self2.target.ref == a2
		local v3 = self2.candidate and self2.candidate.kind == a1 and self2.candidate.ref == a2
		local v4 = a1 == "roster" and self2._heldRef == a2
		local v5 = a1 == "roster" and self2._predTarget == a2

		return v2 or v3 or v4 or v5
	end

	local function fn48(a1)
		local now = love.timer and love.timer.getTime and love.timer.getTime() or 0
		local v2 = 0.5 + 0.5 * math.sin(now * 8)

		return 0.68 + 0.32 * (v2 * v2)
	end

	local function fn49(a1)
		local now = love.timer and love.timer.getTime and love.timer.getTime() or 0
		local v2 = 0.5 + 0.5 * math.sin(now * 8)

		return v2 * v2
	end

	local function fn50(bf, unit)
		if not unit then
			return
		end

		local area = bf.area

		if not area then
			return
		end

		local scale = math.floor(12 * v1.ui.scale)
		local v2 = area.x + scale
		local v3 = area.y + scale + math.floor(28 * v1.ui.scale)
		local v4 = area.w - scale * 2
		local v5 = area.h - scale * 2 - math.floor(28 * v1.ui.scale)
		local v6 = 32
		local v7

		if bf.mode ~= "battle" then
			if not v1.ui.battle or not v1.ui.battle.allySize32 or not (v1.ui.battle.allySize32 > 0) then
				local v8 = math.floor(math.min(v4, v5) * 0.12 * (v1.ui.battle and v1.ui.battle.rosterScale or 1))

				v7 = v6 * math.max(1, math.ceil(v8 / v6))
			else
				v7 = math.max(v6, math.floor(v1.ui.battle.allySize32 / v6) * v6)
			end
		elseif v1.ui.battle and v1.ui.battle.allySize32 and v1.ui.battle.allySize32 > 0 then
			v7 = math.max(v6, math.floor(v1.ui.battle.allySize32 / v6) * v6)
		else
			local v9 = math.floor(math.min(v4, v5) * 0.12 * (v1.ui.battle and v1.ui.battle.unitScale or 1))

			v7 = v6 * math.max(1, math.ceil(v9 / v6))
		end

		local assets = bf.assets
		local v10
		local v11 = "idle"
		local v12 = 1

		if (bf.mode == "battle" or bf.gameOver) and unit.kind == "ally" and unit.ref then
			if unit.ref.sym == "Joker" or unit.ref.sym == "J" then
				local star = tonumber(unit.ref.rank or unit.ref.star or 1) or 1

				v10 = assets and assets.units and (unit.ref.subclassKey and assets.units[unit.ref.subclassKey] or unit.ref.subclassName and assets.units[unit.ref.subclassName] or unit.ref.subclass and assets.units[unit.ref.subclass] or star >= 3 and assets.units.Illusionist or star >= 2 and assets.units.Trickster or assets.units.Jester or assets.units.Joker or assets.units.J)
			elseif unit.ref.sym == "W" then
				if assets and assets.units then
					if unit.ref.subclassKey and assets.units[unit.ref.subclassKey] then
						v10 = assets.units[unit.ref.subclassKey]
					elseif unit.ref.subclassName and assets.units[unit.ref.subclassName] then
						v10 = assets.units[unit.ref.subclassName]
					else
						local rank = unit.ref.rank or unit.ref.star or 1

						if rank >= 3 and assets.units.MiniSwordMan03 then
							v10 = assets.units.MiniSwordMan03
						elseif rank >= 2 and assets.units.MiniSwordMan02 then
							v10 = assets.units.MiniSwordMan02
						else
							v10 = assets.units.MiniSwordMan
						end
					end
				end
			elseif unit.ref.sym == "A" then
				if assets and assets.units then
					local rank2 = unit.ref.rank or unit.ref.star or 1

					if rank2 >= 3 and assets.units.MiniArcherMan03 then
						v10 = assets.units.MiniArcherMan03
					elseif rank2 >= 2 and assets.units.MiniArcherMan02 then
						v10 = assets.units.MiniArcherMan02
					else
						v10 = assets.units.MiniArcherMan
					end
				end
			elseif unit.ref.sym == "S" then
				if assets and assets.units then
					local rank3 = unit.ref.rank or unit.ref.star or 1

					if rank3 >= 3 and assets.units.MiniSpearMan03 then
						v10 = assets.units.MiniSpearMan03
					elseif rank3 >= 2 and assets.units.MiniSpearMan02 then
						v10 = assets.units.MiniSpearMan02
					else
						v10 = assets.units.MiniSpearMan
					end
				end
			elseif unit.ref.sym == "H" and assets and assets.units then
				if unit.ref.subclassKey and assets.units[unit.ref.subclassKey] then
					v10 = assets.units[unit.ref.subclassKey]
				elseif unit.ref.subclassName and assets.units[unit.ref.subclassName] then
					v10 = assets.units[unit.ref.subclassName]
				elseif unit.ref.subclass and assets.units[unit.ref.subclass] then
					v10 = assets.units[unit.ref.subclass]
				else
					local rank4 = unit.ref.rank or unit.ref.star or 1
					local v13 = fn1(unit.ref.grade)

					if rank4 <= 1 and v13 == "advanced" and assets.units.철기병 then
						v10 = assets.units.철기병
					elseif rank4 >= 3 and assets.units.MiniHorseMan03 then
						v10 = assets.units.MiniHorseMan03
					elseif rank4 >= 2 and assets.units.돌격병 then
						v10 = assets.units.돌격병
					else
						v10 = assets.units.기병
					end
				end
			end

			if unit.ref.anim then
				v11 = unit.ref.anim.name or "idle"
				v12 = unit.ref.anim.frame or 1
			end
		elseif bf.mode == "battle" and unit.kind == "enemy" and unit.ref then
			local ref = unit.ref

			if assets and assets.units then
				local kind = tostring(ref.kind or "")

				v10 = ref.skin and assets.units[ref.skin] or kind ~= "" and assets.units[kind] or kind ~= "" and assets.units["Mini" .. kind] or nil
			end

			if ref.anim then
				v11 = ref.anim.name or "idle"
				v12 = ref.anim.frame or 1
			end
		else
			local sym = unit.sym

			if sym == "Joker" or sym == "J" then
				local star2 = tonumber(unit.ref and (unit.ref.rank or unit.ref.star) or 1) or 1

				v10 = assets and assets.units and (unit.ref and unit.ref.subclassKey and assets.units[unit.ref.subclassKey] or unit.ref and unit.ref.subclassName and assets.units[unit.ref.subclassName] or unit.ref and unit.ref.subclass and assets.units[unit.ref.subclass] or star2 >= 3 and assets.units.Illusionist or star2 >= 2 and assets.units.Trickster or assets.units.Jester or assets.units.Joker or assets.units.J)
			elseif sym == "W" then
				if assets and assets.units then
					if unit.ref and unit.ref.subclassKey and assets.units[unit.ref.subclassKey] then
						v10 = assets.units[unit.ref.subclassKey]
					elseif unit.ref and unit.ref.subclassName and assets.units[unit.ref.subclassName] then
						v10 = assets.units[unit.ref.subclassName]
					else
						local star3 = unit.ref and (unit.ref.rank or unit.ref.star) or 1

						if star3 >= 3 and assets.units.MiniSwordMan03 then
							v10 = assets.units.MiniSwordMan03
						elseif star3 >= 2 and assets.units.MiniSwordMan02 then
							v10 = assets.units.MiniSwordMan02
						else
							v10 = assets.units.MiniSwordMan
						end
					end
				end
			elseif sym == "A" then
				if assets and assets.units then
					local star4 = unit.ref and (unit.ref.rank or unit.ref.star) or 1

					if star4 >= 3 and assets.units.MiniArcherMan03 then
						v10 = assets.units.MiniArcherMan03
					elseif star4 >= 2 and assets.units.MiniArcherMan02 then
						v10 = assets.units.MiniArcherMan02
					else
						v10 = assets.units.MiniArcherMan
					end
				end
			elseif sym == "S" then
				if assets and assets.units then
					local star5 = unit.ref and (unit.ref.rank or unit.ref.star) or 1

					if star5 >= 3 and assets.units.MiniSpearMan03 then
						v10 = assets.units.MiniSpearMan03
					elseif star5 >= 2 and assets.units.MiniSpearMan02 then
						v10 = assets.units.MiniSpearMan02
					else
						v10 = assets.units.MiniSpearMan
					end
				end
			elseif sym == "H" then
				if assets and assets.units then
					if unit.ref and unit.ref.subclassKey and assets.units[unit.ref.subclassKey] then
						v10 = assets.units[unit.ref.subclassKey]
					elseif unit.ref and unit.ref.subclassName and assets.units[unit.ref.subclassName] then
						v10 = assets.units[unit.ref.subclassName]
					elseif unit.ref and unit.ref.subclass and assets.units[unit.ref.subclass] then
						v10 = assets.units[unit.ref.subclass]
					else
						local star6 = unit.ref and (unit.ref.rank or unit.ref.star) or 1
						local ref2 = unit.ref and fn1(unit.ref.grade) or "normal"

						if star6 <= 1 and ref2 == "advanced" and assets.units.철기병 then
							v10 = assets.units.철기병
						elseif star6 >= 3 and assets.units.MiniHorseMan03 then
							v10 = assets.units.MiniHorseMan03
						elseif star6 >= 2 and assets.units.돌격병 then
							v10 = assets.units.돌격병
						else
							v10 = assets.units.기병
						end
					end
				end
			elseif sym == "M" then
				if assets and assets.units then
					local star7 = unit.ref and (unit.ref.rank or unit.ref.star) or 1
					local ref3 = unit.ref and fn1(unit.ref.grade) or "normal"

					if star7 >= 3 then
						v10 = assets.units.MiniMage03 or assets.units["현자 엘프"] or assets.units.MiniMage
					elseif star7 >= 2 then
						v10 = assets.units.MiniMage02 or assets.units.암흑술사 or assets.units.MiniMage
					elseif star7 <= 1 and ref3 == "advanced" and assets.units.마도사 then
						v10 = assets.units.마도사
					else
						v10 = assets.units.MiniMage or assets.units.마법사
					end
				end
			elseif sym == "D" and assets and assets.units then
				local star8 = unit.ref and (unit.ref.rank or unit.ref.star) or 1
				local ref4 = unit.ref and fn1(unit.ref.grade) or "normal"

				if star8 >= 3 then
					v10 = assets.units.MiniPrinceMan03 or assets.units.검황 or assets.units.MiniPrinceMan
				elseif star8 >= 2 then
					v10 = assets.units.MiniPrinceMan02 or assets.units.황제 or assets.units.MiniPrinceMan
				elseif star8 <= 1 and ref4 == "prism" and assets.units.천사 then
					v10 = assets.units.천사
				elseif star8 <= 1 and ref4 == "legendary" and assets.units.셰이드 then
					v10 = assets.units.셰이드
				elseif star8 <= 1 and ref4 == "rare" and assets.units.수호자 then
					v10 = assets.units.수호자
				elseif star8 <= 1 and ref4 == "advanced" and assets.units.드루이드 then
					v10 = assets.units.드루이드
				else
					v10 = assets.units.MiniPrinceMan or assets.units.결투사
				end
			end

			if unit.ref and unit.ref.anim then
				v11 = unit.ref.anim.name or "idle"
				v12 = unit.ref.anim.frame or 1
			end
		end

		if unit.ref and unit.ref.isGuardianGolem then
			v10 = assets and assets.units and assets.units.GuardianGolem
			v11 = unit.ref.anim and unit.ref.anim.name or "idle"
			v12 = unit.ref.anim and unit.ref.anim.frame or 1
		end

		if unit.ref and unit.ref.isColossus then
			v10 = assets and assets.units and (assets.units["거신 (Colossus)"] or assets.units.MiniColossus)
			v11 = unit.ref.anim and unit.ref.anim.name or "idle"
			v12 = unit.ref.anim and unit.ref.anim.frame or 1
		end

		local v14 = false

		if v10 and v10.image and v10.quads and v10.quads[v11] then
			local animations = v10.animations and v10.animations[v11] or v10.animations and v10.animations.idle or {
				frames = 1
			}
			local frames = math.max(1, math.min(v12, animations.frames or v12))

			if v10.quads[v11][frames] and unit and unit.x and unit.y then
				local v15 = fn8(unit.x - v7 / 2)
				local v16 = fn8(unit.y - v7 / 2)
				local v17 = v7 / v10.frameW
				local v18 = v7 / v10.frameH

				if v10.pixelScaleBase then
					v15, v16, v17, v18 = require("src.ui.widgets").sprite_anchor.allyTransform({
						x = unit.x,
						y = unit.y,
						sym = unit.ref and unit.ref.sym
					}, v10, v7, v1.ui.battle)
				end

				local sym2 = unit.ref and unit.ref.sym or unit.sym
				local v19

				if sym2 == "Joker" or sym2 == "J" then
					v19 = {
						0.9411764705882353,
						0.30980392156862746,
						0.8470588235294118,
						1
					}
				end

				v1:drawOutlineSprite(v10, v11, frames, v15, v16, v17, v18, v19, nil, unit.ref)

				v14 = true
			end
		end

		if not v14 then
			local sym3 = unit.ref and unit.ref.sym or unit.sym

			if sym3 == "Joker" or sym3 == "J" then
				love.graphics.setColor(0.9411764705882353, 0.30980392156862746, 0.8470588235294118, 1)
			else
				love.graphics.setColor(s8.hint)
			end

			love.graphics.setLineWidth(1)
			love.graphics.setLineStyle("rough")

			local v20 = fn8(unit.x - v7 / 2)
			local v21 = fn8(unit.y - v7 / 2)

			love.graphics.rectangle("line", v20, v21, v7, v7)
			love.graphics.setColor(1, 1, 1, 1)
		end
	end

	local function fn51(a1)
		if a1._outlineShader then
			return a1._outlineShader
		end

		a1._outlineShader = love.graphics.newShader(" \n      extern vec2 texelSize;\n      extern vec4 outlineColor;\n      extern float threshold;\n      extern number u_usePrism; \n      extern number u_time;     \n      extern number u_targetDpi;\n      // UV rect for atlas clamping: x, y, width, height (0..1)\n      extern vec4 u_frameUV;     \n      // Radial mask (optional)\n      extern number u_useRadMask; \n      extern vec2 u_center;       \n      extern float u_innerRadius; \n      // Outer-only gating (optional)\n      extern number u_useOuterOnly; \n      extern float u_step;          \n      // Ring exclusion mask in SCREEN space\n      extern number u_useRingMask;  \n      extern vec2   u_ringCenter;   \n      extern float  u_ringInner;    \n      extern float  u_ringOuter;    \n      extern number u_selectedSweep;\n      extern vec2 u_sweepCenter;\n\n      vec4 safeTexel(Image tex, vec2 tc) {\n        // Use a small epsilon to avoid floating point precision issues at bounds\n        float eps = 0.00001;\n        vec4 color = Texel(tex, clamp(tc, u_frameUV.xy, u_frameUV.xy + u_frameUV.zw));\n        vec2 mask = step(u_frameUV.xy - eps, tc) * step(tc, u_frameUV.xy + u_frameUV.zw + eps);\n        return color * (mask.x * mask.y);\n      }\n\n      vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc){\n        vec2 logicalSc = sc / max(1.0, u_targetDpi);\n        float a0 = safeTexel(tex, tc).a;\n        if (a0 <= threshold) {\n          float a1 = safeTexel(tex, tc + vec2(texelSize.x, 0.0)).a;\n          float a2 = safeTexel(tex, tc + vec2(-texelSize.x, 0.0)).a;\n          float a3 = safeTexel(tex, tc + vec2(0.0, texelSize.y)).a;\n          float a4 = safeTexel(tex, tc + vec2(0.0, -texelSize.y)).a;\n          float a5 = safeTexel(tex, tc + vec2(texelSize.x, texelSize.y)).a;\n          float a6 = safeTexel(tex, tc + vec2(-texelSize.x, texelSize.y)).a;\n          float a7 = safeTexel(tex, tc + vec2(texelSize.x, -texelSize.y)).a;\n          float a8 = safeTexel(tex, tc + vec2(-texelSize.x, -texelSize.y)).a;\n          float neighbor = max(max(max(a1,a2),max(a3,a4)), max(max(a5,a6),max(a7,a8)));\n          if (neighbor > threshold) {\n            if (u_useRadMask > 0.5) {\n              float r = length(tc - u_center);\n              if (r < u_innerRadius) return vec4(0.0);\n            }\n            if (u_useOuterOnly > 0.5) {\n              vec2 dir = tc - u_center;\n              float len = length(dir);\n              if (len > 0.0001) {\n                vec2 stepv = dir * (u_step / len);\n                float aOut = safeTexel(tex, tc + stepv).a;\n                if (aOut > threshold) return vec4(0.0);\n              }\n            }\n            if (u_useRingMask > 0.5) {\n              float d = length(logicalSc - u_ringCenter);\n              if (d >= u_ringInner && d <= u_ringOuter) return vec4(0.0);\n            }\n            if (u_usePrism > 0.5) {\n              float p = (logicalSc.x * 0.06 + logicalSc.y * 0.04) + u_time * 1.5;\n              float pr = 0.70 + 0.30 * sin(p + 0.0);\n              float pg = 0.65 + 0.35 * sin(p + 2.1);\n              float pb = 0.75 + 0.25 * sin(p + 4.2);\n              vec3 rgb = clamp(vec3(pr, pg, pb), 0.0, 1.0);\n              if (u_selectedSweep > 0.5) {\n                vec2 d = tc - u_sweepCenter;\n                float angle = atan(d.y, d.x) / 6.2831853 + 0.5;\n                float sweepPos = fract(angle - u_time * 0.55);\n                float sweep = 1.0 - smoothstep(0.0, 0.16, abs(sweepPos - 0.5));\n                rgb = mix(rgb, vec3(1.0, 0.95, 0.72), sweep * 0.75);\n              }\n              return vec4(rgb, outlineColor.a);\n            }\n            if (u_selectedSweep > 0.5) {\n              vec2 d = tc - u_sweepCenter;\n              float angle = atan(d.y, d.x) / 6.2831853 + 0.5;\n              float sweepPos = fract(angle - u_time * 0.55);\n              float sweep = 1.0 - smoothstep(0.0, 0.16, abs(sweepPos - 0.5));\n              vec3 rgb = mix(outlineColor.rgb, vec3(1.0, 0.92, 0.58), sweep * 0.85);\n              float alpha = min(1.0, outlineColor.a + sweep * 0.25);\n              return vec4(rgb, alpha);\n            }\n            return outlineColor;\n          }\n        }\n        return vec4(0.0,0.0,0.0,0.0);\n      }\n    ")

		return a1._outlineShader
	end

	local function fn52(a1)
		if a1._innerOutlineShader then
			return a1._innerOutlineShader
		end

		a1._innerOutlineShader = love.graphics.newShader(" \n      extern vec2 texelSize;\n      extern vec4 outlineColor;\n      extern float threshold;\n      // Optional radial mask to suppress inner-hole edges\n      extern number u_useRadMask; // 0 or 1\n      extern vec2 u_center;       // texture coords 0..1\n      extern float u_innerRadius; // texture coord units\n      vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc){\n        float a0 = Texel(tex, tc).a;\n        if (a0 > threshold) {\n          float a1 = Texel(tex, tc + vec2(texelSize.x, 0.0)).a;\n          float a2 = Texel(tex, tc + vec2(-texelSize.x, 0.0)).a;\n          float a3 = Texel(tex, tc + vec2(0.0, texelSize.y)).a;\n          float a4 = Texel(tex, tc + vec2(0.0, -texelSize.y)).a;\n          float a5 = Texel(tex, tc + vec2(texelSize.x, texelSize.y)).a;\n          float a6 = Texel(tex, tc + vec2(-texelSize.x, texelSize.y)).a;\n          float a7 = Texel(tex, tc + vec2(texelSize.x, -texelSize.y)).a;\n          float a8 = Texel(tex, tc + vec2(-texelSize.x, -texelSize.y)).a;\n          float neighborMin = min(min(min(a1,a2),min(a3,a4)), min(min(a5,a6),min(a7,a8)));\n          if (neighborMin <= threshold) {\n            if (u_useRadMask > 0.5) {\n              float r = length(tc - u_center);\n              if (r < u_innerRadius) return vec4(0.0);\n            }\n            return outlineColor;\n          }\n        }\n        return vec4(0.0,0.0,0.0,0.0);\n      }\n    ")

		return a1._innerOutlineShader
	end

	function v1.drawOutlineSprite(self2, a1, a2, a3, a4, a5, a6, a7, a8, a9, unit)
		if unit and unit.spawnHold then
			return
		end

		if not a1 or not a1.image or not a1.quads or not a1.quads[a2] then
			return
		end

		local battlefield = self2.battlefield

		if battlefield and battlefield.imprintModal and battlefield.imprintModal.active then
			return
		end

		if self2.ui and self2.ui.pauseOverlayState and self2.ui.pauseOverlayState.active then
			return
		end

		local quads = a1.quads[a2][a3]

		if not quads then
			return
		end

		local v2 = a4
		local v3 = a5
		local v4 = a6
		local v5 = a7

		if unit and unit.facing == -1 then
			local qx, qy, qw, qh = quads:getViewport()

			v4 = -a6
			v2 = a4 + qw * math.abs(a6)
		end

		self2._outlineShader = fn51(self2)

		local v6 = a1.image:getWidth()
		local v7 = a1.image:getHeight()
		local v8 = a9 ~= nil and a9 or 1
		local v9 = fn19(self2, unit or a1)
		local v10 = a8 or fn20(self2, unit or a1)
		local v11 = 0

		if v9 and v10 then
			local prism = v10.prism
			local v12 = fn48(self2)
			local v13 = fn49(self2)
			local now = love.timer and love.timer.getTime and love.timer.getTime() or 0

			v11 = 0.5 + 0.5 * math.sin(now * 7)
			v11 = v11 * v11

			local v14 = unit or a1
			local v15 = fn1(v14 and v14.grade)
			local sym = v14 and v14.sym
			local v16 = v15 == "special" or sym == "Joker" or sym == "J"
			local v17 = v16 and 0.08 + 0.1 * v13 or 0.22 + 0.26 * v13
			local v18 = v10[1] or 1
			local v19 = v10[2] or 1
			local v20 = v10[3] or 1

			if not v16 then
				v10 = {
					math.min(1, v18 * (1 - v17) + 1 * v17),
					math.min(1, v19 * (1 - v17) + 0.84 * v17),
					math.min(1, v20 * (1 - v17) + 0.42 * v17),
					math.min(1, (v10[4] or 1) * v12)
				}
			else
				v10 = {
					math.min(1, v18 * (1 - v17) + v17),
					math.min(1, v19 * (1 - v17) + v17),
					math.min(1, v20 * (1 - v17) + v17),
					math.min(1, (v10[4] or 1) * v12)
				}
			end

			v10.prism = prism
		end

		self2._outlineShader:send("threshold", 0.01)
		self2._outlineShader:send("u_useRadMask", 0)
		self2._outlineShader:send("u_innerRadius", 0)

		local qx2, qy2, qw2, qh2 = quads:getViewport()

		self2._outlineShader:send("u_frameUV", {
			qx2 / v6,
			qy2 / v7,
			qw2 / v6,
			qh2 / v7
		})

		local v21 = (qx2 + qw2 / 2) / math.max(1, v6)
		local v22 = (qy2 + qh2 / 2) / math.max(1, v7)

		self2._outlineShader:send("u_center", {
			v21,
			v22
		})

		local v23 = v21
		local v24 = v22
		local bounds = a1.bounds and a1.bounds[a2] and a1.bounds[a2][a3]

		bounds = bounds or fn18(a1.imageData, qx2, qy2, qw2, qh2)

		if bounds and bounds.w and bounds.h and bounds.w > 0 and bounds.h > 0 then
			v23 = (qx2 + (bounds.x or 0) + bounds.w * 0.5) / math.max(1, v6)
			v24 = (qy2 + (bounds.y or 0) + bounds.h * 0.5) / math.max(1, v7)
		end

		self2._outlineShader:send("u_sweepCenter", {
			v23,
			v24
		})
		self2._outlineShader:send("u_useOuterOnly", 0)
		self2._outlineShader:send("u_step", math.max(1 / v6, 1 / v7) * 1.5)
		self2._outlineShader:send("u_useRingMask", 0)
		self2._outlineShader:send("u_ringCenter", {
			0,
			0
		})
		self2._outlineShader:send("u_ringInner", 0)
		self2._outlineShader:send("u_ringOuter", 0)
		self2._outlineShader:send("u_selectedSweep", 0)
		self2._outlineShader:send("u_usePrism", v10 and v10.prism and 1 or 0)
		self2._outlineShader:send("u_time", love.timer.getTime() % 10000)
		self2._outlineShader:send("u_targetDpi", _G.Render2 and _G.Render2.getCurrentTargetDPIScale and _G.Render2.getCurrentTargetDPIScale() or 1)
		self2._outlineShader:send("texelSize", {
			v8 / v6,
			v8 / v7
		})
		love.graphics.setShader(self2._outlineShader)
		love.graphics.setColor(1, 1, 1, 1)

		if v9 then
			self2._outlineShader:send("u_selectedSweep", 0)
			self2._outlineShader:send("outlineColor", {
				0,
				0,
				0,
				0.8
			})
			self2._outlineShader:send("u_usePrism", 0)
			love.graphics.draw(a1.image, quads, fn8(v2), fn8(v3), 0, v4, v5)
		end

		self2._outlineShader:send("u_selectedSweep", v9 and 1 or 0)
		self2._outlineShader:send("outlineColor", {
			v10[1] or 1,
			v10[2] or 1,
			v10[3] or 1,
			v10[4] or 1
		})
		self2._outlineShader:send("u_usePrism", v10 and v10.prism and 1 or 0)
		self2._outlineShader:send("u_time", love.timer.getTime() % 10000)
		love.graphics.draw(a1.image, quads, fn8(v2), fn8(v3), 0, v4, v5)

		if v9 and v10 then
			local prevBlend, prevAlphaMode = love.graphics.getBlendMode()

			love.graphics.setBlendMode("add")
			self2._outlineShader:send("u_selectedSweep", 1)
			self2._outlineShader:send("outlineColor", {
				v10[1] or 1,
				v10[2] or 1,
				v10[3] or 1,
				(v10[4] or 1) * 0.24
			})
			love.graphics.draw(a1.image, quads, fn8(v2), fn8(v3), 0, v4, v5)

			local v25 = fn5()

			if v25 then
				love.graphics.setShader(v25)

				local isGuardianGolem = unit and unit.isGuardianGolem and 0.12 or 0.4

				love.graphics.setColor(1, 1, 1, isGuardianGolem * v11)
				love.graphics.draw(a1.image, quads, fn8(v2), fn8(v3), 0, v4, v5)
			end

			love.graphics.setBlendMode(prevBlend, prevAlphaMode)
		end

		love.graphics.setShader()

		self2._outlineDrawnThisFrame = true

		if v9 then
			self2._selectedOutlineDrawnThisFrame = true
		end
	end

	function v1.drawInnerOutlineSprite(self2, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10)
		if not a1 or not a1.image or not a1.quads or not a1.quads[a2] then
			return
		end

		local quads = a1.quads[a2][a3]

		if not quads then
			return
		end

		self2._innerOutlineShader = fn52(self2)

		local v2 = a1.image:getWidth()
		local v3 = a1.image:getHeight()
		local v4 = a9 ~= nil and a9 or 1

		self2._innerOutlineShader:send("texelSize", {
			v4 / v2,
			v4 / v3
		})

		local v5 = a8 or {
			0,
			0,
			0,
			1
		}

		self2._innerOutlineShader:send("outlineColor", {
			v5[1] or 0,
			v5[2] or 0,
			v5[3] or 0,
			v5[4] or 1
		})
		self2._innerOutlineShader:send("threshold", 0.01)

		if a10 and a10 > 0 then
			self2._innerOutlineShader:send("u_useRadMask", 1)
			self2._innerOutlineShader:send("u_center", {
				0.5,
				0.5
			})
			self2._innerOutlineShader:send("u_innerRadius", a10)
		else
			self2._innerOutlineShader:send("u_useRadMask", 0)
			self2._innerOutlineShader:send("u_center", {
				0.5,
				0.5
			})
			self2._innerOutlineShader:send("u_innerRadius", 0)
		end

		love.graphics.setShader(self2._innerOutlineShader)
		love.graphics.setColor(1, 1, 1, 1)
		love.graphics.draw(a1.image, quads, fn8(a4), fn8(a5), 0, a6, a7)
		love.graphics.setShader()

		self2._outlineDrawnThisFrame = true
	end

	function v1.drawOutlineImage(self2, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15, a16, a17)
		if not a1 then
			return
		end

		local v2 = fn19(self2, a16)
		local v3 = a8 or s6
		local v4 = 0

		if v2 and v3 then
			local prism = v3.prism
			local v5 = fn48(self2)
			local v6 = fn49(self2)
			local now = love.timer and love.timer.getTime and love.timer.getTime() or 0

			v4 = 0.5 + 0.5 * math.sin(now * 7)
			v4 = v4 * v4

			local v7 = 0.22 + 0.26 * v6
			local v8 = v3[1] or 1
			local v9 = v3[2] or 1
			local v10 = v3[3] or 1

			v3 = {
				math.min(1, v8 * (1 - v7) + 1 * v7),
				math.min(1, v9 * (1 - v7) + 0.84 * v7),
				math.min(1, v10 * (1 - v7) + 0.42 * v7),
				math.min(1, (v3[4] or 1) * v5)
			}
			v3.prism = prism
		end

		self2._outlineShader = fn51(self2)

		local width = a1:getWidth()
		local height = a1:getHeight()
		local v11 = a14 ~= nil and a14 or 1

		self2._outlineShader:send("texelSize", {
			v11 / width,
			v11 / height
		})
		self2._outlineShader:send("u_usePrism", v3 and v3.prism and 1 or 0)
		self2._outlineShader:send("u_time", love.timer.getTime() % 10000)
		self2._outlineShader:send("u_targetDpi", _G.Render2 and _G.Render2.getCurrentTargetDPIScale and _G.Render2.getCurrentTargetDPIScale() or 1)
		self2._outlineShader:send("threshold", 0.01)

		local v12 = a9 and 1 or 0

		self2._outlineShader:send("u_useOuterOnly", v12)

		if a15 then
			local qx, qy, qw, qh = a15:getViewport()

			self2._outlineShader:send("u_frameUV", {
				qx / width,
				qy / height,
				qw / width,
				qh / height
			})
		else
			self2._outlineShader:send("u_frameUV", {
				0,
				0,
				1,
				1
			})
		end

		local v13 = (a6 or 0) / math.max(1, width)
		local v14 = (a7 or 0) / math.max(1, height)

		if a15 then
			local qx2, qy2 = a15:getViewport()

			v13 = (qx2 + (a6 or 0)) / math.max(1, width)
			v14 = (qy2 + (a7 or 0)) / math.max(1, height)
		end

		self2._outlineShader:send("u_center", {
			v13,
			v14
		})

		local v15 = 0.5
		local v16 = 0.5

		if a15 then
			local qx3, qy3, qw2, qh2 = a15:getViewport()
			local v17

			if a17 and a17.bounds and a17.quads then
				for k, v in pairs(a17.quads) do
					for i, item in ipairs(v) do
						if item == a15 then
							v17 = a17.bounds[k] and a17.bounds[k][i]

							break
						end
					end

					if v17 then
						break
					end
				end
			end

			if not v17 then
				local imageData = a17 and a17.imageData or fn17(a1)

				v17 = fn18(imageData, qx3, qy3, qw2, qh2)
			end

			if not v17 or not v17.w or not v17.h or not (v17.w > 0) or not (v17.h > 0) then
				v15 = (qx3 + qw2 * 0.5) / math.max(1, width)
				v16 = (qy3 + qh2 * 0.5) / math.max(1, height)
			else
				v15 = (qx3 + (v17.x or 0) + v17.w * 0.5) / math.max(1, width)
				v16 = (qy3 + (v17.y or 0) + v17.h * 0.5) / math.max(1, height)
			end
		else
			local img = fn17(a1)
			local v18 = fn18(img, 0, 0, width, height)

			if v18 and v18.w and v18.h and v18.w > 0 and v18.h > 0 then
				v15 = ((v18.x or 0) + v18.w * 0.5) / math.max(1, width)
				v16 = ((v18.y or 0) + v18.h * 0.5) / math.max(1, height)
			end
		end

		self2._outlineShader:send("u_sweepCenter", {
			v15,
			v16
		})
		self2._outlineShader:send("u_step", math.max(1 / width, 1 / height) * 1.5)
		self2._outlineShader:send("u_selectedSweep", 0)
		self2._outlineShader:send("u_useRadMask", 0)
		self2._outlineShader:send("u_innerRadius", 0)

		if not a10 or not a11 or not a12 or not a13 then
			self2._outlineShader:send("u_useRingMask", 0)
		else
			self2._outlineShader:send("u_useRingMask", 1)
			self2._outlineShader:send("u_ringCenter", {
				a10,
				a11
			})
			self2._outlineShader:send("u_ringInner", a12)
			self2._outlineShader:send("u_ringOuter", a13)
		end

		love.graphics.setShader(self2._outlineShader)
		love.graphics.setColor(1, 1, 1, 1)

		if v2 then
			self2._outlineShader:send("u_selectedSweep", 0)
			self2._outlineShader:send("outlineColor", {
				0,
				0,
				0,
				0.8
			})
			self2._outlineShader:send("u_usePrism", 0)

			if a15 then
				love.graphics.draw(a1, a15, fn8(a2), fn8(a3), 0, a4 or 1, a5 or 1, a6 or 0, a7 or 0)
			else
				love.graphics.draw(a1, fn8(a2), fn8(a3), 0, a4 or 1, a5 or 1, a6 or 0, a7 or 0)
			end
		end

		self2._outlineShader:send("u_selectedSweep", v2 and 1 or 0)
		self2._outlineShader:send("outlineColor", {
			v3[1] or 1,
			v3[2] or 1,
			v3[3] or 1,
			v3[4] or 1
		})
		self2._outlineShader:send("u_usePrism", v3 and v3.prism and 1 or 0)
		self2._outlineShader:send("u_time", love.timer.getTime() % 10000)

		if not a15 then
			love.graphics.draw(a1, fn8(a2), fn8(a3), 0, a4 or 1, a5 or 1, a6 or 0, a7 or 0)
		else
			love.graphics.draw(a1, a15, fn8(a2), fn8(a3), 0, a4 or 1, a5 or 1, a6 or 0, a7 or 0)
		end

		if v2 then
			local prevBlend, prevAlphaMode = love.graphics.getBlendMode()

			love.graphics.setBlendMode("add")
			self2._outlineShader:send("u_selectedSweep", 1)
			self2._outlineShader:send("outlineColor", {
				v3[1] or 1,
				v3[2] or 1,
				v3[3] or 1,
				(v3[4] or 1) * 0.24
			})

			if a15 then
				love.graphics.draw(a1, a15, fn8(a2), fn8(a3), 0, a4 or 1, a5 or 1, a6 or 0, a7 or 0)
			else
				love.graphics.draw(a1, fn8(a2), fn8(a3), 0, a4 or 1, a5 or 1, a6 or 0, a7 or 0)
			end

			local v19 = fn5()

			if v19 then
				love.graphics.setShader(v19)
				love.graphics.setColor(1, 1, 1, 0.4 * v4)

				if a15 then
					love.graphics.draw(a1, a15, fn8(a2), fn8(a3), 0, a4 or 1, a5 or 1, a6 or 0, a7 or 0)
				else
					love.graphics.draw(a1, fn8(a2), fn8(a3), 0, a4 or 1, a5 or 1, a6 or 0, a7 or 0)
				end
			end

			love.graphics.setBlendMode(prevBlend, prevAlphaMode)
		end

		love.graphics.setShader()

		self2._outlineDrawnThisFrame = true

		if v2 then
			self2._selectedOutlineDrawnThisFrame = true
		end
	end

	function v1.hitTestImageAlpha(a1, img, a2, a3, a4, a5, a6, a7, a8, a9, a10)
		if not img then
			return false
		end

		a4 = a4 or 1
		a5 = a5 or 1
		a6 = a6 or 0
		a7 = a7 or 0

		local v2 = a2 - a6 * a4
		local v3 = a3 - a7 * a5
		local v4 = (a8 - v2) / math.max(1e-09, a4)
		local v5 = (a9 - v3) / math.max(1e-09, a5)
		local imgW, imgH = img:getDimensions()

		if v4 < 0 or v5 < 0 or imgW <= v4 or imgH <= v5 then
			return false
		end

		local v6 = math.floor(v4)
		local v7 = math.floor(v5)

		if v6 < 0 or v7 < 0 or imgW <= v6 or imgH <= v7 then
			return false
		end

		local pxR, pxG, pxB, pxA = img:getPixel(v6, v7)

		return (a10 ~= nil and a10 or 0.05) < (pxA or 0)
	end

	local function fn53(a1)
		local ui = a1.ui
		local battlefield = a1.battlefield
		local area = battlefield and battlefield.area

		if not ui or not area or not battlefield or not battlefield.assets or not battlefield.assets.units then
			return 1
		end

		local v2 = 32
		local scale = math.floor(10 * ui.scale)
		local v3 = area.w - scale * 2
		local v4 = area.h - scale * 2 - math.floor(22 * ui.scale)
		local v5

		if not ui.battle or not ui.battle.allySize32 or not (ui.battle.allySize32 > 0) then
			local v6 = math.floor(math.min(v3, v4) * 0.12 * (ui.battle and ui.battle.unitScale or 1))

			v5 = v2 * math.max(1, math.ceil(v6 / v2))
		else
			v5 = math.max(v2, math.floor(ui.battle.allySize32 / v2) * v2)
		end

		local MiniSwordMan = battlefield.assets.units.MiniSwordMan or battlefield.assets.units.MiniArcherMan or battlefield.assets.units.MiniSpearMan
		local frameW = MiniSwordMan and MiniSwordMan.frameW or v2
		local v7 = v5 / math.max(1, frameW)

		return (math.max(1, math.floor(v7 + 0.5)))
	end

	local function fn54(a1, a2, a3, width, height, a4, a5)
		local v2 = fn53(a1)
		local v3 = math.max(1, math.floor((s9 or 3) / v2 + 0.5))
		local v4 = math.min(math.floor(width / (2 * v2)), math.floor(height / (2 * v2)))

		if v4 < 1 then
			v4 = 1
		end

		if v4 < v3 then
			v3 = v4
		end

		local v5 = v3 * v2

		if a4 then
			love.graphics.setColor(a4[1], a4[2], a4[3], a4[4] or 1)
		end

		if height - 2 * v5 > 0 then
			love.graphics.rectangle("fill", fn8(a2 + v5), fn8(a3 + v5), fn8(width - 2 * v5), fn8(height - 2 * v5))
		end

		if height - 2 * v5 > 0 then
			love.graphics.rectangle("fill", fn8(a2), fn8(a3 + v5), fn8(v5), fn8(height - 2 * v5))
			love.graphics.rectangle("fill", fn8(a2 + width - v5), fn8(a3 + v5), fn8(v5), fn8(height - 2 * v5))
		end

		for i = 0, v3 - 1 do
			local v6 = v5 - (i + 1) * v2

			if v6 < 0 then
				v6 = 0
			end

			local v7 = width - 2 * v6

			if v7 > 0 then
				love.graphics.rectangle("fill", fn8(a2 + v6), fn8(a3 + i * v2), fn8(v7), fn8(v2))
				love.graphics.rectangle("fill", fn8(a2 + v6), fn8(a3 + height - (i + 1) * v2), fn8(v7), fn8(v2))
			end
		end

		if a5 then
			love.graphics.setColor(a5[1], a5[2], a5[3], a5[4] or 1)

			local v8 = v2

			for j = 0, v3 - 1 do
				local v9 = v5 - (j + 1) * v2

				if v9 < 0 then
					v9 = 0
				end

				local v10 = width - 2 * v9

				if v10 > 0 then
					love.graphics.rectangle("fill", fn8(a2 + v9), fn8(a3 + j * v2), fn8(v10), fn8(v8))
					love.graphics.rectangle("fill", fn8(a2 + v9), fn8(a3 + height - (j + 1) * v2), fn8(v10), fn8(v8))
				end
			end

			local v11 = height - 2 * v5

			if v11 > 0 then
				love.graphics.rectangle("fill", fn8(a2), fn8(a3 + v5), fn8(v8), fn8(v11))
				love.graphics.rectangle("fill", fn8(a2 + width - v8), fn8(a3 + v5), fn8(v8), fn8(v11))
			end
		end
	end

	function v1.drawSkillStyleBox(a1, a2, a3, width, height)
		local v2 = {
			s8.boxFill[1],
			s8.boxFill[2],
			s8.boxFill[3],
			1
		}

		fn54(a1, a2, a3, width, height, v2, v2)
	end

	local function fn55(a1)
		if a1 then
			M.stat_explain.draw(a1, a1._statBox, fn54)
		end

		local statIconHover = a1 and a1._statIconHover
		local key = statIconHover and s20[statIconHover.key]
		local ui = a1 and a1.ui
		local font = ui and ui.font

		if not key or not ui or not ui.virtual or not font then
			return
		end

		local v2, v3 = a1:iconTooltipReveal("stat", statIconHover.key)

		if v2 <= 0 then
			return
		end

		local text = Language.getText(key, _G.currentGameLang or "ko")
		local v4 = 4
		local v5 = 4
		local width = math.floor(font:getWidth(text) + v4 * 2 + 0.5)
		local height = math.floor(font:getHeight() + v4 * 2 + 0.5)
		local v6 = math.floor(statIconHover.x + statIconHover.w + v5 + 0.5)

		if v6 + width > ui.virtual.W then
			v6 = math.floor(statIconHover.x - width - v5 + 0.5)
		end

		local v7 = math.floor(statIconHover.y + (statIconHover.h - height) * 0.5 + v3 + 0.5)
		local v8 = math.max(0, math.min(v6, ui.virtual.W - width))
		local v9 = math.max(0, math.min(v7, ui.virtual.H - height))

		fn54(a1, v8, v9, width, height, {
			0,
			0,
			0,
			0.95 * v2
		}, nil)
		love.graphics.setFont(font)
		love.graphics.setColor(1, 1, 1, v2)
		love.graphics.print(text, v8 + v4, v9 + v4 - 1)
		love.graphics.setColor(1, 1, 1, 1)
	end

	local function fn56(unit)
		return unit and (unit.subclass == "마그누스" or unit.subclassName == "마그누스" or unit.subclassKey == "마그누스")
	end

	local function fn57(unit)
		return unit and (unit.subclass == "크러셔" or unit.subclassName == "크러셔" or unit.subclassKey == "크러셔")
	end

	local function fn58(a1, a2, a3)
		if not a1.target or not a1.cache or not a1.cache.layout then
			return
		end

		local layout = a1.cache.layout
		local width = layout.width
		local height = layout.height
		local v2 = a1.ui.virtual.W
		local v3 = a1.ui.virtual.H
		local v4 = a2 or a1.mouseX
		local v5 = a3 or a1.mouseY
		local v6 = 10

		if not a1.pinSide then
			local v7 = v2 >= v4 + width + v6
			local v8 = v5 - height - v6 >= 0

			a1.pinSide = {
				right = v7,
				above = v8
			}
		end

		local right = a1.pinSide.right
		local above = a1.pinSide.above
		local v9 = right and v4 + v6 or v4 - v6 - width
		local v10 = above and v5 - v6 - height or v5 + v6

		if v9 < 0 then
			v9 = 0
		end

		if v2 < v9 + width then
			v9 = v2 - width
		end

		if v10 < 0 then
			v10 = 0
		end

		if v3 < v10 + height then
			v10 = v3 - height
		end

		local v11, v12 = fn8(v9), fn8(v10)
		local locked = a1.locked and 1 or a1.fade
		local v13 = 1

		if a1.crossPrevLayout then
			v13 = math.min(1, (a1.crossT or 0) / s16)
		end

		local function fn65(slotMachine, a4, a5)
			if not slotMachine then
				return
			end

			local width2 = slotMachine.width
			local height2 = slotMachine.height
			local v15 = {
				s8.boxFill[1],
				s8.boxFill[2],
				s8.boxFill[3],
				(s8.boxFill[4] or 0.75) * locked * a5
			}

			fn54(a1, v11, v12, width2, height2, v15, nil)

			local font = a1.ui.font

			love.graphics.setFont(font)

			local scaledPad = slotMachine.scaledPad or s10 * 0.5
			local lineSpacing = slotMachine.lineSpacing or 3
			local titleSpacing = slotMachine.titleSpacing or 8
			local titleLeftNudge = slotMachine.titleLeftNudge or 0
			local iconAdvance = slotMachine.iconAdvance or 12
			local v16 = fn8(v12 + scaledPad)
			local assets = a1.battlefield and a1.battlefield.assets

			for i, line in ipairs(slotMachine.lines) do
				local scale = line.scale or slotMachine.statScale or 1
				local v17 = v16
				local v18 = fn8(v11 + scaledPad - (line.isTitle and titleLeftNudge or 0))

				if line.kind ~= "thinSep" then
					if line.icon and assets then
						local icon = assets.iconsSmall and assets.iconsSmall[line.icon] or assets.icons and assets.icons[line.icon]

						if icon then
							local v19 = fn8(v17)
							local iconFoil = line.iconFoil or a4 and a4.jackpot5th

							if line.iconOriginalColor then
								love.graphics.setShader()
								love.graphics.setColor(1, 1, 1, locked * a5)
								love.graphics.draw(icon, v18, v19)
							elseif iconFoil then
								local v20 = fn5()

								if v20 then
									love.graphics.setShader(v20)
								end

								local iconColor = line.iconColor or {
									1,
									1,
									1,
									1
								}

								love.graphics.setColor(iconColor[1] or 1, iconColor[2] or 1, iconColor[3] or 1, (iconColor[4] or 1) * locked * a5)
								love.graphics.draw(icon, v18, v19)

								if v20 then
									love.graphics.setShader()
								end

								local iconFoil2 = a1.ui and a1.ui.tooltipCfg and a1.ui.tooltipCfg.iconFoil or a1.ui and a1.ui.tooltip and a1.ui.tooltip.iconFoil or a1.ui and a1.ui.battle and (a1.ui.battle.jackpotFoil or a1.ui.battle.jackpotRainbow) or {}
								local v21 = iconFoil2.alpha ~= nil and iconFoil2.alpha or 0.32

								if v21 > 0 then
									local v22 = fn6()

									love.graphics.setShader(v22)

									local v23 = (iconFoil2.angleDeg or 20) * math.pi / 180
									local cosA = math.cos(v23)
									local sinA = math.sin(v23)

									v22:send("u_time", love.timer.getTime() % 10000)
									v22:send("u_alpha", v21 * (locked * a5))
									v22:send("u_dir", {
										cosA,
										sinA
									})
									v22:send("u_cycle", iconFoil2.cycleSec or 4)
									v22:send("u_scale", iconFoil2.scale or 2.5)

									local grain = iconFoil2.grain or {}
									local film = iconFoil2.film or {}

									v22:send("u_grainScale", grain.scale or 3)
									v22:send("u_grainAmp", grain.amp or 0.2)
									v22:send("u_filmFreq", film.freq or 2)
									v22:send("u_filmAmp", film.amp or 0.25)
									v22:send("u_specular", iconFoil2.specular or 0.35)
									v22:send("u_fresnelPow", iconFoil2.fresnelPow or 2.5)
									v22:send("u_frameUV", {
										0,
										0,
										1,
										1
									})
									v22:send("u_colorGain", iconFoil2.colorGain or 1.85)
									v22:send("u_saturation", iconFoil2.saturation or 1.5)
									v22:send("u_mixBP", iconFoil2.mixBP or 0.32)
									love.graphics.setColor(1, 1, 1, 1)

									local v24 = love.graphics.getBlendMode()

									love.graphics.setBlendMode("alpha", "alphamultiply")
									love.graphics.draw(icon, v18, v19)
									love.graphics.setBlendMode(v24)
									love.graphics.setShader()
								end
							else
								local v25 = fn5()

								if v25 then
									love.graphics.setShader(v25)
								end

								local iconColor2 = line.iconColor or {
									1,
									1,
									1,
									1
								}

								love.graphics.setColor(iconColor2[1] or 1, iconColor2[2] or 1, iconColor2[3] or 1, (iconColor2[4] or 1) * locked * a5)
								love.graphics.draw(icon, v18, v19)

								if v25 then
									love.graphics.setShader()
								end
							end

							v18 = v18 + iconAdvance
						end
					end

					if line.label or line.labelIcon then
						local v26 = fn36(a1, assets, line, v18, v17, scale, font, locked, a5)
						local v27 = line.labelIcon and v18 + (slotMachine.statIconColumnW or v26 - v18) or v26

						if not line.parts then
							local valueColor = line.valueColor or s8.value

							fn11(line.value, fn8(v27), valueColor, locked * a5, function(a6)
								return fn10(font, a6, scale)
							end, function(a6, a7, a8, a9)
								love.graphics.setColor(a7[1], a7[2], a7[3], (a7[4] or 1) * a9)
								love.graphics.print(a6, fn8(a8), v17, 0, scale, scale)
							end)
						else
							local cur = line.parts.cur or ""
							local nxt = line.parts.nxt or ""
							local delta = line.parts.delta or ""
							local nxtColor = line.parts.nxtColor or s8.value
							local deltaColor = line.parts.deltaColor or nxtColor
							local curColor = line.parts.curColor or s8.value

							love.graphics.setColor(curColor[1], curColor[2], curColor[3], (curColor[4] or 1) * locked * a5)
							love.graphics.print(cur, fn8(v27), v17, 0, scale, scale)

							local v28 = v27 + fn10(font, cur, scale)
							local v29 = " → "

							love.graphics.print(v29, fn8(v28), v17, 0, scale, scale)

							local v30 = v28 + fn10(font, v29, scale)

							love.graphics.setColor(nxtColor[1], nxtColor[2], nxtColor[3], (nxtColor[4] or 1) * locked * a5)
							love.graphics.print(nxt, fn8(v30), v17, 0, scale, scale)

							local v31 = v30 + fn10(font, nxt, scale)
							local v32 = "  "

							love.graphics.setColor(s8.value[1], s8.value[2], s8.value[3], (s8.value[4] or 1) * locked * a5)
							love.graphics.print(v32, fn8(v31), v17, 0, scale, scale)

							local v33 = v31 + fn10(font, v32, scale)

							love.graphics.setColor(deltaColor[1], deltaColor[2], deltaColor[3], (deltaColor[4] or 1) * locked * a5)
							love.graphics.print(delta, fn8(v33), v17, 0, scale, scale)
						end
					else
						if line and line.isTitle and (line.iconFoil or a4 and a4.jackpot5th) and line.value and line.value ~= "" then
							local v34 = (a1.ui and a1.ui.tooltipCfg and a1.ui.tooltipCfg.iconFoil or a1.ui and a1.ui.tooltip and a1.ui.tooltip.iconFoil or a1.ui and a1.ui.battle and (a1.ui.battle.jackpotFoil or a1.ui.battle.jackpotRainbow) or {}).cycleSec or 4
							local now = love.timer.getTime() / v34 * 2 * math.pi
							local v35 = 0.6 + 0.4 * math.sin(now + 0)
							local v36 = 0.45 + 0.3 * math.sin(now + 2.1)
							local v37 = 0.8 + 0.2 * math.sin(now + 4.2)

							love.graphics.setColor(v35, v36, v37, locked * a5)
							love.graphics.print(line.value, v18, v17, 0, scale, scale)
						else
							local titleColor = line.isTitle and line.titleColor or line.isTitle and s8.value or s8.label

							love.graphics.setColor(titleColor[1], titleColor[2], titleColor[3], (titleColor[4] or 1) * locked * a5)
							love.graphics.print(line.value, v18, v17, 0, scale, scale)
						end

						if line.nameSweepGrade then
							require("src.ui.widgets").unit_name_sweep.draw(line.value, v18, v17, scale, scale, line.nameSweepGrade, locked * a5, font)
						end
					end

					local isTitle = line.isTitle and titleSpacing or lineSpacing

					v16 = v16 + fn12(font, scale) + isTitle
					v16 = fn8(v16)
				else
					local padBefore = line.padBefore or 1
					local padAfter = line.padAfter or 2
					local v38 = line.sepTailSpacing ~= nil and line.sepTailSpacing or 2

					v16 = v16 + padBefore

					love.graphics.setColor(0.35, 0.35, 0.35, 0.8 * locked * a5)
					love.graphics.rectangle("fill", v11 + scaledPad, v16, width2 - scaledPad * 2, 1)
					love.graphics.setColor(1, 1, 1, 1)

					v16 = v16 + 1 + padAfter + v38
					v16 = fn8(v16)
				end
			end

			if not a4 or not a4.isShadowMinion and not a4.isGuardianGolem and not a4.isColossus then
				local v39 = 3

				if a4 and a4.grade == "normal" then
					v39 = 3
				elseif a4 and a4.grade == "advanced" then
					v39 = 3
				elseif a4 and a4.grade == "rare" then
					v39 = 3
				elseif a4 and a4.grade == "legendary" then
					v39 = 3
				elseif a4 and a4.grade == "prism" then
					v39 = 3
				elseif a4 then
					v39 = ((Constants and Constants.evolution or {}).maxRankByGrade or {})[a4.grade or "normal"] or 3
				end

				if a4 and a4.awakeningMaxRank then
					v39 = a4.awakeningMaxRank
				end

				local rank = tonumber(a4 and a4.rank or 1) or 1

				if rank < 1 then
					rank = 1
				elseif v39 < rank then
					rank = v39
				end

				local starPx2 = slotMachine.starPx or 7
				local starsScale2 = math.max(1, math.floor((slotMachine.starsScale or 1) + 0.5))
				local v40 = 2 * starsScale2
				local v41 = starPx2 * starsScale2
				local v42 = v39 * v41 + (v39 - 1) * v40
				local v43 = math.floor(v11 + (width2 - v42) / 2 + 0.5)
				local v44 = math.floor(v16 + (slotMachine.starsGapY or 3) + 0.5)
				local v45 = locked * a5

				for j = 1, v39 do
					local v46 = v43 + (j - 1) * (v41 + v40)

					require("src.ui.widgets").awakening_star.draw(v46, v44, starsScale2, j <= rank, j <= (a4 and a4.awakeningStage or 0), v45)
				end

				love.graphics.setColor(1, 1, 1, 1)
			end

			love.graphics.setColor(1, 1, 1, 1)
		end

		local v14 = {}

		if not a1.crossPrevLayout then
			a1._statRowsCollect = v14

			fn65(layout, a1.cache and a1.cache.info, 1)
		else
			fn65(a1.crossPrevLayout, a1.crossPrevInfo, 1 - v13)

			a1._statRowsCollect = v14

			fn65(layout, a1.cache and a1.cache.info, v13)
		end

		a1._statRowsCollect = nil
		a1._statBox = {
			x = v11,
			y = v12,
			w = layout.width,
			h = layout.height,
			alpha = locked * v13,
			rows = v14,
			ref = a1.target.ref,
			kind = a1.target.kind,
			right = right
		}
	end

	local function fn59(a1, unit, a2)
		if not unit then
			return
		end

		local font = a1.ui.font

		if font then
			love.graphics.setFont(font)
		end

		local function fn65(a3)
			if a3 ~= math.floor(a3) then
				return string.format("+%.1f%%", a3)
			else
				return string.format("+%d%%", a3)
			end
		end

		local lines = {
			{
				labelIcon = "hp",
				value = fn65(unit.hp)
			},
			{
				labelIcon = "atk",
				value = fn65(unit.atk)
			},
			{
				labelIcon = "aspd",
				value = fn65(unit.aspd)
			}
		}
		local assets = a1.battlefield and a1.battlefield.assets
		local v2 = 6
		local v3 = 4
		local valType = type(rawget(_G, "getChineseLatinFallbackFont")) == "function" and _G.getChineseLatinFallbackFont(font) or font
		local v4 = valType and valType:getHeight() or font and font:getHeight() or 12
		local scale = 1
		local v5 = fn35(assets, lines, font, scale, true)
		local v6 = 0
		local v7 = 8

		for i, item in ipairs(lines) do
			local v8 = valType and valType:getWidth(item.value) or 0

			if v6 < v8 then
				v6 = v8
			end
		end

		local v9 = v5 + v7 + v6
		local v10 = #lines * v4 + (#lines - 1) * v3
		local width = v9 + v2 * 2
		local height = v10 + v2 * 2
		local v11 = 6
		local v12 = a2.x
		local v13 = a2.y - height - v11
		local v14 = a1.ui.virtual.W
		local v15 = a1.ui.virtual.H

		if v14 < v12 + width then
			v12 = v14 - width
		end

		if v12 < 0 then
			v12 = 0
		end

		if v13 < 0 then
			v13 = a2.y + a2.h + v11
		end

		if v15 < v13 + height then
			v13 = v15 - height
		end

		local v16, v17 = math.floor(v12), math.floor(v13)
		local v18 = {
			s8.boxFill[1],
			s8.boxFill[2],
			s8.boxFill[3],
			0.95
		}

		fn54(a1, v16, v17, width, height, v18, nil)

		local v19 = v17 + v2 - 1

		for j, line in ipairs(lines) do
			fn36(a1, assets, line, v16 + v2, v19, scale, font, 1, 1)

			local v20 = v16 + v2 + v5 + v7

			love.graphics.setColor(0.6, 1, 0.6, 1)
			love.graphics.print(line.value, v20, v19)

			v19 = v19 + v4 + v3
		end

		love.graphics.setColor(1, 1, 1, 1)
	end

	local function fn60(a1, a2, rect)
		if not a2 then
			return
		end

		local font = a1.ui.font
		local assets = a1.battlefield and a1.battlefield.assets

		if font then
			love.graphics.setFont(font)
		end

		local function fn65()
			if love and love.timer and love.timer.getTime then
				return love.timer.getTime()
			end

			return os.clock()
		end

		local function fn66(a3)
			if a3 < 0 then
				return 0
			end

			if a3 > 1 then
				return 1
			end

			return a3
		end

		local function fn67(a3)
			a3 = fn66(a3)

			local v73 = 1 - a3

			return 1 - v73 * v73 * v73
		end

		local name = tostring(rect and rect.index or "") .. "|" .. tostring(a2.id or a2.name or "")
		local v2 = fn65()

		a1._imprintSlotTipAnim = a1._imprintSlotTipAnim or {}

		local v3, v4 = require("src.ui.widgets").panel_hover_motion.appear(a1._imprintSlotTipAnim, name, v2)
		local desc = a2.desc or ""
		local level = a2.level or 1

		if not a2.name then
			local v5 = ""
		end

		if rect.previewUpgrade then
			local v6 = level + 1

			require("src.game.combat").soul_split.migrate(a2)

			local id = Constants and Constants.imprint and Constants.imprint.definitions and Constants.imprint.definitions[a2.id]

			if id and id.levels and id.levels[v6] then
				desc = id.levels[v6].desc or id.desc or desc
				level = v6
			end
		end

		local imprintDesc = Language.getImprintDesc(a2.id, level, desc, _G.currentGameLang or "ko")
		local v7 = 5
		local v8 = v7
		local v9 = v7 + 1
		local valType = type(rawget(_G, "getChineseLatinFallbackFont")) == "function" and _G.getChineseLatinFallbackFont(font) or font
		local v10 = valType and valType:getHeight() or font and font:getHeight() or 12
		local v11 = 5
		local id2 = tostring(a2.id or "")
		local v12 = id2:sub(1, 13) == "randomOption_"
		local v13 = id2:sub(1, 11) == "classSkill_"
		local width = math.floor(rect.w) - 2
		local v14 = width

		local function fn68(a3)
			a3 = tostring(a3 or "")

			if a3 == "" then
				return ""
			end

			local list = {}
			local v73 = 1
			local count2 = #a3

			while v73 <= count2 do
				local v74 = a3:byte(v73)

				if not v74 then
					break
				end

				if v74 < 128 then
					list[#list + 1] = string.char(v74)
					v73 = v73 + 1
				elseif v74 >= 194 and v74 <= 223 then
					local v75 = a3:byte(v73 + 1)

					if not v75 or not (v75 >= 128) or not (v75 <= 191) then
						list[#list + 1] = "?"
						v73 = v73 + 1
					else
						list[#list + 1] = a3:sub(v73, v73 + 1)
						v73 = v73 + 2
					end
				elseif v74 >= 224 and v74 <= 239 then
					local v76 = a3:byte(v73 + 1)
					local v77 = a3:byte(v73 + 2)
					local v78 = v76 and v77 and v76 >= 128 and v76 <= 191 and v77 >= 128 and v77 <= 191

					if v78 then
						if v74 == 224 and v76 < 160 then
							v78 = false
						end

						if v74 == 237 and v76 > 159 then
							v78 = false
						end
					end

					if not v78 then
						list[#list + 1] = "?"
						v73 = v73 + 1
					else
						list[#list + 1] = a3:sub(v73, v73 + 2)
						v73 = v73 + 3
					end
				elseif v74 >= 240 and v74 <= 244 then
					local v79 = a3:byte(v73 + 1)
					local v80 = a3:byte(v73 + 2)
					local v81 = a3:byte(v73 + 3)
					local v82 = v79 and v80 and v81 and v79 >= 128 and v79 <= 191 and v80 >= 128 and v80 <= 191 and v81 >= 128 and v81 <= 191

					if v82 then
						if v74 == 240 and v79 < 144 then
							v82 = false
						end

						if v74 == 244 and v79 > 143 then
							v82 = false
						end
					end

					if v82 then
						list[#list + 1] = a3:sub(v73, v73 + 3)
						v73 = v73 + 4
					else
						list[#list + 1] = "?"
						v73 = v73 + 1
					end
				else
					list[#list + 1] = "?"
					v73 = v73 + 1
				end
			end

			return table.concat(list)
		end

		local function fn69(font2, cooldownLabel5)
			local v73 = rawget(_G, "measureChineseMixedTextWidth")

			if type(v73) == "function" then
				local ok, res = pcall(v73, cooldownLabel5, font2)

				if ok and type(res) == "number" then
					return res
				end
			end

			local ok2, res2 = pcall(font2.getWidth, font2, cooldownLabel5)

			if ok2 and type(res2) == "number" then
				return res2
			end

			local v74 = fn68(cooldownLabel5)
			local ok3, res3 = pcall(font2.getWidth, font2, v74)

			if ok3 and type(res3) == "number" then
				return res3
			end

			return 0
		end

		local function fn70(a3)
			return tostring(a3 or ""):match("[%z\x01-\x7F\xC2-\xF4][\x80-\xBF]*")
		end

		local function fn71(a3)
			local v73

			for idx5 in tostring(a3 or ""):gmatch("[%z\x01-\x7F\xC2-\xF4][\x80-\xBF]*") do
				v73 = idx5
			end

			return v73
		end

		local function fn72(a3)
			if type(a3) ~= "string" or a3 == "" then
				return nil
			end

			if #a3 ~= 1 or a3:byte() > 127 then
				return "nonAscii"
			end

			if a3:match("%s") then
				return "space"
			end

			if a3:match("%a") then
				return "letter"
			end

			if a3:match("%d") or a3 == "+" or a3 == "-" or a3 == "%" then
				return "number"
			end

			return "punct"
		end

		local function fn73(a3, a4, a5)
			if not require("src.data.font_resolver").isChinese() then
				return 0
			end

			if not a3 or not a4 or a4 == "space" then
				return 0
			end

			if a3 ~= "nonAscii" ~= (a4 ~= "nonAscii") then
				return 2
			end

			if a5 == "%" then
				return 2
			end

			return 0
		end

		local v15 = {
			hp = {
				r = 1,
				l = 1
			},
			atk = {
				r = 1,
				l = 1
			},
			aspd = {
				r = 1,
				l = 2
			},
			dist = {
				r = 1,
				l = 1
			},
			spd = {
				r = 0,
				l = 1
			},
			essence = {
				r = 2,
				l = 2
			},
			gold = {
				r = 1,
				l = 1
			}
		}
		local v16 = 4

		local function fn74(a3)
			local labelIcon = tostring(a3 or ""):match("^%{([%w_]+)%.png%}$")

			if not labelIcon then
				return nil
			end

			return fn33(assets, labelIcon), labelIcon
		end

		local function fn75(a3, a4)
			if not a3 then
				return 0
			end

			local v73 = v15[a4] or {
				r = 0,
				l = 0
			}

			return math.max(1, a3:getWidth() - (v73.l or 0) - (v73.r or 0)) + (a4 == "fire" and 2 or v16)
		end

		local function fn76(font2, a3)
			local v73 = tostring(a3 or "")
			local total = 0
			local v74 = 1

			for idx5, idx6, idx7 in v73:gmatch("()(%{[%w_]+%.png%})()") do
				if v74 < idx5 then
					total = total + fn69(font2, v73:sub(v74, idx5 - 1))
				end

				local v75, v76 = fn74(idx6)

				total = total + (v75 and fn75(v75, v76) or fn69(font2, idx6))
				v74 = idx7
			end

			if v74 <= #v73 then
				total = total + fn69(font2, v73:sub(v74))
			end

			return total
		end

		local v17 = {
			， = true,
			〛 = true,
			〙 = true,
			[":"] = true,
			〕 = true,
			』 = true,
			["?"] = true,
			》 = true,
			〉 = true,
			】 = true,
			｝ = true,
			］ = true,
			） = true,
			[";"] = true,
			["!"] = true,
			["."] = true,
			[","] = true,
			["}"] = true,
			["]"] = true,
			[")"] = true,
			〗 = true,
			」 = true,
			… = true,
			、 = true,
			。 = true,
			； = true,
			： = true,
			？ = true,
			！ = true,
			． = true
		}

		local function fn77(font2, a3, a4, fn)
			local v73 = ""
			local v74
			local gUtf8 = rawget(_G, "utf8")

			if type(gUtf8) ~= "table" or not gUtf8.codes or not gUtf8.char then
				local okUtf8, Utf8 = pcall(require, "utf8")

				if okUtf8 and type(Utf8) == "table" then
					gUtf8 = Utf8
				end
			end

			local valType2 = type(gUtf8) == "table" and gUtf8.codes and gUtf8.char

			local function fn81(a5)
				local v82 = a5:match("^%s+$") ~= nil

				if v73 == "" and v82 then
					return
				end

				local v83 = v73 .. a5

				if fn76(font2, v83) <= a4 then
					v73 = v83
				elseif v73 ~= "" then
					if not v17[a5] then
						fn(v73)

						v73 = v82 and "" or a5
					else
						local v84 = v74 and not v74:match("^%s+$") and v73:sub(1, #v73 - #v74)

						if v84 and v84:find("%S") then
							fn(v84)

							v73 = v74 .. a5
						else
							v73 = v83
						end
					end
				else
					fn(a5)

					v73 = ""
				end

				v74 = v73 ~= "" and a5 or nil
			end

			local function fn82(a5)
				if a5 == "" then
					return
				end

				if valType2 then
					for k2, v in gUtf8.codes(a5) do
						fn81(gUtf8.char(v))
					end
				else
					for i4 = 1, #a5 do
						fn81(a5:sub(i4, i4))
					end
				end
			end

			local v75 = 1

			while v75 <= #a3 do
				local v76, v77 = a3:find("%{[%w_]+%.png%}", v75)

				if v76 == v75 then
					local v78 = a3:sub(v77 + 1)
					local v79, v80 = v78:find("^%s*[%+%-]?%d[%d,%.]*")

					if not v80 then
						fn81(a3:sub(v76, v77))

						v75 = v77 + 1
					else
						fn81(a3:sub(v76, v77) .. v78:sub(1, v80))

						v75 = v77 + v80 + 1
					end
				else
					local v81 = v76 and v76 - 1 or #a3

					fn82(a3:sub(v75, v81))

					v75 = v81 + 1
				end
			end

			if v73 ~= "" then
				fn(v73)
			end
		end

		local function fn78(font2, a3, a4)
			local list = {}

			if not font2 or a4 <= 0 then
				table.insert(list, tostring(a3 or ""))

				return list
			end

			local v73 = fn68(a3)

			if v73 == "" then
				table.insert(list, "")

				return list
			end

			local list2 = {}

			for idx5 in (v73 .. "\n"):gmatch("(.-)\n") do
				table.insert(list2, idx5)
			end

			if #list2 == 0 then
				list2 = {
					v73
				}
			end

			local function fn(a5)
				a5 = (a5 or ""):gsub("%s+$", "")

				table.insert(list, a5)
			end

			for i4 = 1, #list2 do
				local v74 = fn68(list2[i4] or "")

				if v74 == "" then
					fn("")
				elseif a4 >= fn76(font2, v74) then
					fn(v74)
				elseif v74:find("%s") then
					local v75 = ""
					local list3 = {}

					for idx6 in v74:gmatch("%S+") do
						table.insert(list3, idx6)
					end

					local function fn81(a5)
						return tostring(a5 or ""):match("^%{[%w_]+%.png%}$") ~= nil
					end

					local function fn82(a5)
						return tostring(a5 or ""):match("%{[%w_]+%.png%}$") ~= nil
					end

					local function fn83(a5)
						local v90 = tostring(a5 or "")

						return v90:match("^[%+%-]?%d") ~= nil or v90:match("^%d+%+$") ~= nil
					end

					local function fn84(a5, a6, a7)
						if not a5 or not a6 or not a7 or not fn83(a7) then
							return false
						end

						local v90 = tostring(a5) .. " " .. tostring(a6)

						return v90 == "받는 피해" or v90 == "Damage Taken" or v90 == "First attack" or v90 == "Last enemy" or v90 == "per fallen" or v90 == "wave end"
					end

					local v76 = 1

					while v76 <= #list3 do
						local v77 = list3[v76]
						local v78 = list3[v76 + 1]
						local v79 = list3[v76 + 2]

						if fn84(v77, v78, v79) then
							v77 = v77 .. " " .. v78 .. " " .. v79
							v76 = v76 + 2
						elseif v78 and (fn82(v77) and fn83(v78) or fn83(v77) and fn81(v78)) then
							v77 = v77 .. " " .. v78
							v76 = v76 + 1
						end

						if v75 ~= "" then
							local v80 = v75 .. " " .. v77

							if a4 >= fn76(font2, v80) then
								v75 = v80
							else
								fn(v75)

								if not (a4 >= fn76(font2, v77)) then
									fn77(font2, v77, a4, fn)

									v75 = ""
								else
									v75 = v77
								end
							end
						elseif not (a4 >= fn76(font2, v77)) then
							fn77(font2, v77, a4, fn)

							v75 = ""
						else
							v75 = v77
						end

						v76 = v76 + 1
					end

					if v75 ~= "" then
						fn(v75)
					end
				else
					fn77(font2, v74, a4, fn)
				end
			end

			local v81 = 2

			while v81 <= #list do
				local v82 = list[v81] or ""
				local v83 = fn70(v82)

				while v83 and v17[v83] do
					list[v81 - 1] = (list[v81 - 1] or "") .. v83
					v82 = v82:sub(#v83 + 1)
					v83 = fn70(v82)
				end

				if v82 ~= "" then
					list[v81] = v82
					v81 = v81 + 1
				else
					table.remove(list, v81)
				end
			end

			local v84 = 1

			while v84 < #list do
				local v85 = list[v84] or ""
				local v86 = list[v84 + 1] or ""
				local v87 = v85:match("(%{[%w_]+%.png%})%s*$")

				if v87 and v86:match("^[%+%-]?%d") then
					local v88 = v85:gsub("%s*%{[%w_]+%.png%}%s*$", "")
					local v89 = v87 .. " " .. v86:gsub("^%s+", "")

					if v88 ~= "" then
						list[v84] = v88
						list[v84 + 1] = v89
						v84 = v84 + 1
					else
						list[v84 + 1] = v89

						table.remove(list, v84)
					end
				else
					v84 = v84 + 1
				end
			end

			while #list > 1 and list[#list] == "" do
				table.remove(list)
			end

			if #list == 0 then
				table.insert(list, "")
			end

			return list
		end

		local v18 = tostring(imprintDesc or ""):gsub("(%{[%w_]+%.png%})%s+([%+%-]?%d)", "%1%2")
		local v19 = fn68(v18)
		local v20

		if v12 or v13 then
			local v21

			if v13 then
				v21 = tonumber(a1.ui and a1.ui.classCard and a1.ui.classCard.classSkillTooltipWidth) or 160
			else
				v21 = tonumber(a1.ui and a1.ui.classCard and a1.ui.classCard.randomOptionTooltipWidth) or 120

				if (_G.currentGameLang or "ko") == "ja" then
					v21 = v21 + 10
				end
			end

			local v22 = math.max(40, math.floor(v21))
			local v23 = v19:match("^[^\n]*")
			local v24
			local v25

			v20, v25 = require("src.ui.widgets").text_fit.titleLines(v23, v22 - v7 * 2, function(a3)
				return fn76(font, a3)
			end, {
				lang = _G.currentGameLang or "ko"
			})

			local v26 = v25

			for i in (v19:sub(#v23 + 2) .. "\n"):gmatch("(.-)\n") do
				local v27 = fn76(font, i)

				if v26 < v27 then
					v26 = v27
				end
			end

			local v28 = math.ceil(v26 + v7 * 2 + 2)

			if v28 < 40 then
				v28 = 40
			end

			if v22 < v28 then
				v28 = v22
			end

			width = math.max(v28, math.ceil(v25 + v7 * 2))
			v14 = width
		end

		local v29

		if v20 then
			v29 = {}

			for j, item in ipairs(v20) do
				v29[#v29 + 1] = item
			end

			local v30 = v19:match("^[^\n]*\n(.*)$")

			if v30 and v30:find("%S") then
				for k, item2 in ipairs(fn78(font, v30, v14 - v7 * 2)) do
					v29[#v29 + 1] = item2
				end
			end
		else
			v29 = fn78(font, v19, v14 - v7 * 2)
		end

		local v31 = {}
		local v32

		if a2.paragraphStyles then
			v29 = {}

			local count = 0

			for idx in (v19 .. "\n"):gmatch("(.-)\n") do
				count = count + 1

				if a2.paragraphStyles[count] and a2.paragraphStyles[count].separator then
					v32 = #v29 + 1
				end

				local v33 = count == 1 and v20 or fn78(font, idx, v14 - v7 * 2)

				for i2, item3 in ipairs(v33) do
					v29[#v29 + 1] = item3
					v31[#v29] = a2.paragraphStyles[count]
				end
			end
		end

		local v34 = v20 and #v20 or 0
		local v35 = #v29 * v10 + math.max(0, #v29 - 1) * v11
		local cooldown = a2.cooldown and tonumber(a2.cooldown)
		local cooldownLabel = not cooldown and a2.cooldownLabel or nil
		local v36 = (cooldown or cooldownLabel) and 2 * v11 + 1 + v10 or 0
		local v37 = v34 > 0 and v34 < #v29
		local v38 = v37 and v11 + 1 or 0
		local v39 = 7
		local v40 = 4
		local v41 = v32 and v39 + 1 + v40 - v11 or 0
		local height = math.ceil(v35 + v8 + v9 + 2 + v36 + v38 + v41)
		local v42 = 4
		local v43 = 8
		local v44 = rect.x + (rect.previewUpgrade and 1 or 2)
		local v45 = rect.y + rect.h + v42
		local v46 = 0

		if v12 or v13 then
			v44 = rect.x + rect.w / 2 - width / 2

			if v12 and rect and rect.source == "imprint" then
				v46 = tonumber(a1.ui and a1.ui.imprintPanel and a1.ui.imprintPanel.randomOption and a1.ui.imprintPanel.randomOption.tooltipOffsetY) or 0
			elseif v12 then
				v46 = tonumber(a1.ui and a1.ui.classCard and a1.ui.classCard.randomOptionTooltipOffsetY) or 0
			elseif rect and rect.source == "imprintSkill" then
				v46 = tonumber(a1.ui and a1.ui.imprintPanel and a1.ui.imprintPanel.skillFrame and a1.ui.imprintPanel.skillFrame.tooltipOffsetY) or 0
			else
				v46 = tonumber(a1.ui and a1.ui.classCard and a1.ui.classCard.classSkillTooltipOffsetY) or 0
			end
		end

		local v47 = a1.ui.virtual.W
		local v48 = a1.ui.virtual.H

		if v47 < v44 + width then
			v44 = v47 - width
		end

		if v44 < 0 then
			v44 = 0
		end

		if v48 < v45 + height then
			v45 = rect.y - height - v42
		end

		local v49 = v45 - v43

		if (v12 or v13) and v46 ~= 0 then
			v49 = v49 + v46
		end

		if v48 < v49 + height then
			v49 = v48 - height
		end

		if v49 < 0 then
			v49 = 0
		end

		local v50, v51 = math.floor(v44), math.floor(v49)
		local v52 = v51 + v4
		local v53 = {
			s8.boxFill[1],
			s8.boxFill[2],
			s8.boxFill[3],
			1
		}

		fn54(a1, v50, v52, width, height, v53, v53)

		local valueColor = {
			0.6,
			1,
			0.6,
			1 * v3
		}
		local v54 = {
			0.9,
			0.9,
			0.9,
			1 * v3
		}

		local function fn79(cooldownLabel5, a3, a4)
			local v73 = tostring(cooldownLabel5 or "")

			if pcall(love.graphics.print, v73, a3, a4) then
				return true
			end

			local v74 = fn68(v73)

			return pcall(love.graphics.print, v74, a3, a4)
		end

		local v55

		v55 = tostring(a2.id or ""):sub(1, 13) == "randomOption_"

		for i3, item4 in ipairs(v29) do
			local v56 = v50 + v7
			local v57 = v37 and v34 < i3 and v38 or 0

			if v32 and v32 <= i3 then
				v57 = v57 + v41
			end

			local v58 = v52 + v8 + (i3 - 1) * (v10 + v11) + v57

			if i3 == v32 then
				local v59 = v58 - v40 - 1

				love.graphics.setColor(0.35, 0.35, 0.35, 0.8 * v3)
				love.graphics.rectangle("fill", v50 + v7, v59, width - v7 * 2, 1)
			end

			local valueColor2 = v54
			local v60 = v31[i3]

			if v60 then
				valueColor2 = {
					v60.text[1],
					v60.text[2],
					v60.text[3],
					v3
				}
			end

			if i3 <= v34 then
				valueColor2 = {
					1,
					0.9,
					0.5,
					1 * v3
				}
			end

			local function fn80(a3)
				local v73
				local v74

				local function fn81(a4, valueColor3)
					a4 = tostring(a4 or "")

					if a4 == "" then
						return
					end

					v56 = v56 + fn73(v73, fn72(fn70(a4)), v74)
					v56 = fn11(a4, v56, valueColor3, 1, function(a5)
						return fn69(font, a5)
					end, function(cooldownLabel5, a5, a6, a7)
						love.graphics.setColor(a5[1], a5[2], a5[3], (a5[4] or 1) * a7)
						fn79(cooldownLabel5, a6, v58)
					end)
					v74 = fn71(a4) or v74
					v73 = fn72(v74) or v73
				end

				local v75 = 1

				for k2, v in a3:gmatch("()[%d%.%%]+()") do
					if v75 < k2 then
						local v76 = a3:sub(v75, k2 - 1)

						fn81(v76, valueColor2)
					end

					local v77 = a3:sub(k2, v - 1)

					fn81(v77, valueColor)

					v75 = v
				end

				if v75 <= #a3 then
					local v78 = a3:sub(v75)

					fn81(v78, valueColor2)
				end
			end

			local v61 = 1

			for idx2, idx3, idx4 in item4:gmatch("()(%{[%w_]+%.png%})()") do
				if v61 < idx2 then
					fn80(item4:sub(v61, idx2 - 1))
				end

				local v62, v63 = fn74(idx3)

				if not v62 then
					fn80(idx3)
				else
					local v64 = v15[v63] or {
						r = 0,
						l = 0
					}
					local v65 = math.floor(v58 + (v10 - v62:getHeight()) * 0.5 + 0.5) + 1

					love.graphics.setColor(1, 1, 1, v3)
					love.graphics.draw(v62, v56 - (v64.l or 0), v65)

					v56 = v56 + fn75(v62, v63)
				end

				v61 = idx4
			end

			if v61 <= #item4 then
				fn80(item4:sub(v61))
			end
		end

		love.graphics.setColor(1, 1, 1, 1)

		if v37 then
			local v66 = v52 + v8 + v34 * (v10 + v11) + 1

			love.graphics.setColor(0.35, 0.35, 0.35, 0.8 * v3)
			love.graphics.rectangle("fill", v50 + v7, v66, width - v7 * 2, 1)
		end

		if cooldownLabel then
			local v67 = v52 + v8 + v35 + v38 + v41 + v11 + 1

			love.graphics.setColor(0.35, 0.35, 0.35, 0.8 * v3)
			love.graphics.rectangle("fill", v50 + v7, v67, width - v7 * 2, 1)
			love.graphics.setColor(0.89, 0.776, 0.353, 1 * v3)
			fn79(cooldownLabel, v50 + v7, v67 + v11)
			love.graphics.setColor(1, 1, 1, 1)
		elseif cooldown then
			local v68 = v52 + v8 + v35 + v38 + v41 + v11 + 1
			local v69 = v68 + v11

			love.graphics.setColor(0.35, 0.35, 0.35, 0.8 * v3)
			love.graphics.rectangle("fill", v50 + v7, v68, width - v7 * 2, 1)

			local currentGameLang = _G.currentGameLang or "ko"
			local text = Language.getText("cooldown_fmt", currentGameLang)

			if type(text) ~= "string" or text == "" or text == "cooldown_fmt" then
				text = "쿨타임 %d초"
			end

			local cooldownLabel2 = tostring(cooldown)
			local cooldownLabel3, cooldownLabel4 = text:match("^(.-)%%d(.*)$")

			if not cooldownLabel3 then
				cooldownLabel3, cooldownLabel4 = "", text
			end

			local v70 = v50 + v7

			love.graphics.setColor(0.55, 0.55, 0.55, 1 * v3)
			fn79(cooldownLabel3, v70, v69)

			local v71 = v70 + fn69(font, cooldownLabel3)

			love.graphics.setColor(0.35, 0.85, 1, 1 * v3)
			fn79(cooldownLabel2, v71, v69)

			local v72 = v71 + fn69(font, cooldownLabel2)

			love.graphics.setColor(0.55, 0.55, 0.55, 1 * v3)
			fn79(cooldownLabel4, v72, v69)
			love.graphics.setColor(1, 1, 1, 1)
		end
	end

	local function fn61(a1, a2, rect, a3, a4)
		if not Faction.isEnabled() then
			return
		end

		if not a1 or not a1.ui or not a2 or not rect then
			return
		end

		local currentGameLang = _G.currentGameLang or "ko"
		local name = Faction.getName(a2, currentGameLang)

		if not name or name == "" then
			return
		end

		local tooltip = a1.ui.synergyWindow and a1.ui.synergyWindow.tooltip or {}
		local v2 = a4 and 0 or math.max(0, tonumber(tooltip.hoverDelay) or s13)
		local v3, v4 = a1:iconTooltipReveal("faction", tostring(rect.source) .. "|" .. tostring(a2) .. "|effects", v2)

		if v3 <= 0 then
			return
		end

		local v5 = rect.source == "collection"
		local synergyTooltip = Faction.getSynergyTooltip(a2, currentGameLang)
		local thresholds = Faction.getThresholds(a2) or {
			2,
			4,
			6
		}
		local v6 = thresholds[#thresholds]
		local v7 = math.max(0, math.min(v6, math.floor(tonumber(a3) or 0)))
		local v8
		local v9

		for i, threshold in ipairs(thresholds) do
			if threshold <= v7 then
				v8 = threshold
			else
				v9 = v9 or threshold
			end
		end

		local v10 = v9 or v6

		local function fn65(a5, ...)
			local text = Language.getText(a5, currentGameLang)
			local ok, res = pcall(string.format, text, ...)

			return ok and res or tostring(text)
		end

		local v11 = fn65("synergy.tooltip.count_fmt", string.format("%d/%d", v7, v10))
		local prevFont = love.graphics.getFont()
		local font = a1.ui.font or prevFont
		local valType = type(rawget(_G, "getChineseLatinFallbackFont")) == "function" and _G.getChineseLatinFallbackFont(font) or nil

		if font then
			love.graphics.setFont(font)
		end

		local v12 = math.max(font and font:getHeight() or 12, valType and valType:getHeight() or 0)
		local v13 = 7
		local v14 = 6
		local descriptionLineGap = math.max(0, tonumber(tooltip.descriptionLineGap) or 3)
		local effectDescriptionGap = math.max(0, tonumber(tooltip.effectDescriptionGap) or 6)
		local v15 = (tooltip.factionTextColors or {})[a2] or {
			1,
			0.86,
			0.42,
			1
		}
		local v16 = {
			{
				text = name,
				color = {
					1,
					0.9,
					0.5,
					1
				}
			},
			{
				separator = true,
				gap = math.max(0, tonumber(tooltip.headerSeparatorGap) or 5)
			},
			{
				gap = 4,
				text = v11,
				color = {
					1,
					1,
					1,
					1
				}
			}
		}

		if v5 then
			table.remove(v16, 3)
		end

		if synergyTooltip then
			v16[#v16 + 1] = {
				gap = 8,
				text = synergyTooltip.effectName,
				color = {
					1,
					0.94,
					0.78,
					1
				}
			}
			v16[#v16 + 1] = {
				text = synergyTooltip.condition,
				color = {
					0.76,
					0.76,
					0.76,
					1
				},
				highlightText = name,
				highlightColor = v15,
				gap = effectDescriptionGap
			}

			for j, tier in ipairs(synergyTooltip.tiers or {}) do
				local color = {
					0.43,
					0.43,
					0.43,
					1
				}

				if v5 then
					color = {
						1,
						1,
						1,
						1
					}
				end

				if tier.required == v8 then
					color = {
						1,
						0.82,
						0.3,
						1
					}
				elseif tier.required == v9 then
					color = {
						1,
						1,
						1,
						1
					}
				end

				v16[#v16 + 1] = {
					columnLabel = fn65("synergy.tooltip.count_fmt", tostring(tier.required)),
					columnValue = tier.value,
					color = color,
					gap = j == 1 and 8 or 3
				}
			end

			if synergyTooltip.footer and synergyTooltip.footer ~= "" then
				v16[#v16 + 1] = {
					gap = 7,
					text = synergyTooltip.footer,
					color = {
						0.65,
						0.65,
						0.65,
						1
					}
				}
			end
		end

		local assets = a1.battlefield and a1.battlefield.assets
		local v17 = 4
		local v18 = {
			hp = {
				r = 1,
				l = 1
			},
			atk = {
				r = 1,
				l = 1
			},
			aspd = {
				r = 1,
				l = 2
			},
			dist = {
				r = 1,
				l = 1
			},
			spd = {
				r = 0,
				l = 1
			},
			essence = {
				r = 2,
				l = 2
			},
			gold = {
				r = 1,
				l = 1
			}
		}

		local function fn66(a5)
			a5 = tostring(a5 or "")

			local v36 = rawget(_G, "measureChineseMixedTextWidth")

			if type(v36) == "function" then
				local ok, res = pcall(v36, a5, font)

				if ok and type(res) == "number" then
					return res
				end
			end

			if not font then
				return 0
			end

			local ok2, res2 = pcall(font.getWidth, font, a5)

			return ok2 and tonumber(res2) or 0
		end

		local function fn67(a5)
			local labelIcon = tostring(a5 or ""):match("^%{([%w_]+)%.png%}$")

			if not labelIcon then
				return nil
			end

			return fn33(assets, labelIcon), labelIcon
		end

		local function fn68(a5, a6)
			if not a5 then
				return 0
			end

			local v36 = v18[a6] or {
				r = 0,
				l = 0
			}

			return math.max(1, a5:getWidth() - (v36.l or 0) - (v36.r or 0)) + (a6 == "fire" and 2 or v17)
		end

		local function fn69(a5)
			a5 = tostring(a5 or "")

			local list = {}

			for idx in (a5 .. "\n"):gmatch("(.-)\n") do
				list[#list + 1] = idx
			end

			if #list == 0 then
				list[1] = ""
			end

			return list
		end

		local function fn70(a5)
			a5 = tostring(a5 or "")

			local total = 0
			local v36 = 1

			for idx, idx2, idx3 in a5:gmatch("()(%{[%w_]+%.png%})()") do
				if v36 < idx then
					total = total + fn66(a5:sub(v36, idx - 1))
				end

				local v37, v38 = fn67(idx2)

				total = total + (v37 and fn68(v37, v38) or fn66(idx2))
				v36 = idx3
			end

			if v36 <= #a5 then
				total = total + fn66(a5:sub(v36))
			end

			return total
		end

		local function fn71(a5)
			local v36 = 0

			for i5, item4 in ipairs(fn69(a5)) do
				v36 = math.max(v36, fn70(item4))
			end

			return v36
		end

		local function fn72(textLine2, a5, a6, a7, a8, a9)
			textLine2 = tostring(textLine2 or "")
			a7 = a7 or {
				1,
				1,
				1,
				1
			}

			local v36 = a5
			local v37 = 1

			local function fn73(a10, a11)
				if a10 == "" then
					return
				end

				a11 = a11 or a7

				love.graphics.setColor(a11[1], a11[2], a11[3], a11[4] or 1)
				love.graphics.print(a10, v36, a6)

				v36 = v36 + fn66(a10)
			end

			local function fn74(a10)
				if a10 == "" then
					return
				end

				if not a8 or a8 == "" or not a9 then
					fn73(a10, a7)

					return
				end

				local v42 = 1

				while v42 <= #a10 do
					local v43, v44 = a10:find(a8, v42, true)

					if not v43 then
						fn73(a10:sub(v42), a7)

						break
					end

					if v42 < v43 then
						fn73(a10:sub(v42, v43 - 1), a7)
					end

					fn73(a10:sub(v43, v44), a9)

					v42 = v44 + 1
				end
			end

			for idx, idx2, idx3 in textLine2:gmatch("()(%{[%w_]+%.png%})()") do
				if v37 < idx then
					fn74(textLine2:sub(v37, idx - 1))
				end

				local v38, v39 = fn67(idx2)

				if v38 then
					local v40 = v18[v39] or {
						r = 0,
						l = 0
					}
					local v41 = math.floor(a6 + (v12 - v38:getHeight()) * 0.5 + 0.5) + 1

					love.graphics.setColor(1, 1, 1, a7[4] or 1)
					love.graphics.draw(v38, v36 - (v40.l or 0), v41)

					v36 = v36 + fn68(v38, v39)
				else
					fn74(idx2)
				end

				v37 = idx3
			end

			if v37 <= #textLine2 then
				fn74(textLine2:sub(v37))
			end
		end

		local v19 = 0
		local v20 = 0
		local v21 = 8

		for k, item in ipairs(v16) do
			if item.columnLabel then
				v20 = math.max(v20, fn71(item.columnLabel))
			end
		end

		local v22 = v14

		for i2, item2 in ipairs(v16) do
			v22 = v22 + (item2.gap or 0)
			item2.drawY = v22

			if item2.separator then
				v22 = v22 + 1
			elseif item2.columnLabel then
				v19 = math.max(v19, v20 + v21 + fn71(item2.columnValue))
				v22 = v22 + v12
			else
				item2.textLines = fn69(item2.text)
				v19 = math.max(v19, fn71(item2.text))
				v22 = v22 + #item2.textLines * v12 + math.max(0, #item2.textLines - 1) * descriptionLineGap
			end
		end

		local width = math.ceil(v19 + v13 * 2)
		local height = math.ceil(v22 + v14)
		local v23 = 4
		local v24 = a1.ui.virtual.W
		local v25 = a1.ui.virtual.H
		local v26 = rect.x - width - v23

		if v26 < 0 then
			v26 = rect.x + rect.w + v23
		end

		local v27 = rect.y + rect.h * 0.5 - height * 0.5 + v4
		local v28 = math.max(0, math.min(v26, v24 - width))
		local v29 = math.max(0, math.min(v27, v25 - height))
		local v30, v31 = math.floor(v28), math.floor(v29)
		local v32 = {
			s8.boxFill[1],
			s8.boxFill[2],
			s8.boxFill[3],
			0.98 * v3
		}

		fn54(a1, v30, v31, width, height, v32, nil)

		for i3, item3 in ipairs(v16) do
			if not item3.separator then
				local color2 = item3.color or {
					1,
					1,
					1,
					1
				}
				local v33 = {
					color2[1],
					color2[2],
					color2[3],
					(color2[4] or 1) * v3
				}

				if item3.columnLabel then
					local v34 = fn71(item3.columnLabel)

					fn72(item3.columnLabel, v30 + v13 + v20 - v34, v31 + item3.drawY - 1, v33)
					fn72(item3.columnValue, v30 + v13 + v20 + v21, v31 + item3.drawY - 1, v33)
				else
					local v35 = item3.highlightColor and {
						item3.highlightColor[1],
						item3.highlightColor[2],
						item3.highlightColor[3],
						(item3.highlightColor[4] or 1) * v3
					} or nil

					for i4, textLine in ipairs(item3.textLines or {
						item3.text
					}) do
						fn72(textLine, v30 + v13, v31 + item3.drawY - 1 + (i4 - 1) * (v12 + descriptionLineGap), v33, item3.highlightText, v35)
					end
				end
			else
				love.graphics.setColor(0.35, 0.35, 0.35, 0.9 * v3)
				love.graphics.rectangle("fill", v30 + v13, v31 + item3.drawY, width - v13 * 2, 1)
			end
		end

		if prevFont then
			love.graphics.setFont(prevFont)
		end

		love.graphics.setColor(1, 1, 1, 1)
	end

	function v1.drawCollectionFactionTip(a1, a2, a3)
		local isEnabled = Faction.isEnabled

		function Faction.isEnabled()
			return true
		end

		local ok, res = pcall(fn61, a1, a2, a3, 0)

		Faction.isEnabled = isEnabled

		if not ok then
			error(res, 0)
		end
	end

	local function fn62(a1, a2, rect, a3, a4)
		if not Faction.isEnabled() then
			return
		end

		if not a1 or not a1.ui or not a2 or not rect then
			return
		end

		if rect.source == "synergyFaction" then
			return fn61(a1, a2, rect, a3)
		end

		local expandedFactionTooltip = a1._expandedFactionTooltip

		if not a4 and expandedFactionTooltip and expandedFactionTooltip.factionId == a2 and expandedFactionTooltip.anchor.source == rect.source then
			expandedFactionTooltip.anchor = rect

			local v2 = Faction.countUniqueTypes(expandedFactionTooltip.battlefield and expandedFactionTooltip.battlefield.rosterUnits or {})

			return fn61(a1, a2, rect, v2[a2], true)
		end

		local currentGameLang = _G.currentGameLang or "ko"
		local v3 = "faction." .. tostring(a2)
		local text = Language.getText(v3, currentGameLang)

		if not text or text == v3 or text == "" then
			return
		end

		local v4, v5 = a1:iconTooltipReveal("faction", tostring(rect.source) .. "|" .. tostring(a2) .. (a4 and "|locked" or "|name"))

		if v4 <= 0 then
			return
		end

		local prevFont = love.graphics.getFont()
		local font = a1.ui.font or prevFont
		local valType = type(rawget(_G, "getChineseLatinFallbackFont")) == "function" and _G.getChineseLatinFallbackFont(font) or nil

		if font then
			love.graphics.setFont(font)
		end

		local v6 = rawget(_G, "measureChineseMixedTextWidth")

		local function fn65(text3)
			local v21 = 0

			if type(v6) == "function" then
				local ok, res = pcall(v6, text3, font)

				if ok and type(res) == "number" then
					v21 = res
				end
			end

			if v21 == 0 and font then
				local ok2, res2 = pcall(font.getWidth, font, text3)

				if ok2 and type(res2) == "number" then
					v21 = res2
				end
			end

			return v21
		end

		local text2 = a4 and Language.getText("faction_locked_upgrade_hint", currentGameLang) or nil
		local v7 = math.max(fn65(text), text2 and fn65(text2) or 0)
		local v8 = math.max(font and font:getHeight() or 12, valType and valType:getHeight() or 0)
		local v9 = 6
		local v10 = 4
		local width = math.ceil(v7 + v9 * 2)
		local v11 = v8 + 1
		local height = math.ceil(v8 + (text2 and v11 + 4 or 0) + v10 * 2)
		local v12 = 0
		local v13 = rect.x + rect.w * 0.5 - width * 0.5
		local v14 = rect.y - height - v12
		local v15 = a1.ui.virtual.W
		local v16 = a1.ui.virtual.H

		if v15 < v13 + width then
			v13 = v15 - width
		end

		if v13 < 0 then
			v13 = 0
		end

		if v14 < 0 then
			v14 = rect.y + rect.h + v12
		end

		local v17 = v14 + v5

		if v16 < v17 + height then
			v17 = v16 - height
		end

		local v18, v19 = math.floor(v13), math.floor(v17)
		local v20 = {
			s8.boxFill[1],
			s8.boxFill[2],
			s8.boxFill[3],
			0.98 * v4
		}

		fn54(a1, v18, v19, width, height, v20, nil)
		love.graphics.setColor(1, 0.9, 0.5, v4)
		love.graphics.print(text, v18 + v9, v19 + v10 - 1)

		if text2 then
			love.graphics.setColor(0.95, 0.9, 0.78, v4)
			love.graphics.print(text2, v18 + v9, v19 + v10 - 1 + v11 + 4)
		end

		if prevFont then
			love.graphics.setFont(prevFont)
		end

		love.graphics.setColor(1, 1, 1, 1)
	end

	local function fn63(a1, a2, rect, a3)
		if not a2 or not rect then
			return
		end

		local currentGameLang = _G.currentGameLang or "ko"
		local randomOptionEffect = Language.getRandomOptionEffect(a2.id, a2.effect or a2.desc or "", currentGameLang, a2)

		if a2.variant then
			randomOptionEffect = Language.applyRandomOptionVariant(randomOptionEffect, a2.variant)
		end

		local imprintName = Language.getImprintName(a2.id, a2.name or "Random Option", currentGameLang)

		if randomOptionEffect ~= "" then
			randomOptionEffect = imprintName .. "\n" .. randomOptionEffect
		else
			randomOptionEffect = imprintName
		end

		local v2 = {
			level = 1,
			id = "randomOption_" .. tostring(a2.id or a2.name or ""),
			name = imprintName,
			desc = randomOptionEffect,
			paragraphStyles = tostring(a2.id) == "24" and {
				[3] = {
					separator = true,
					text = {
						0.72,
						0.84,
						0.65
					}
				},
				[4] = {
					text = {
						0.62,
						0.7,
						0.78
					}
				}
			} or nil
		}
		local rect2 = {
			previewUpgrade = false,
			x = rect.x,
			y = rect.y,
			w = rect.w,
			h = rect.h,
			index = rect.index,
			source = rect.source
		}

		fn60(a1, v2, rect2)
	end

	function v1.drawCollectionTip(a1, a2, a3, rect)
		a2, a3 = tostring(a2 or ""), tostring(a3 or "")

		if a2 == "" and a3 == "" then
			return
		end

		fn60(a1, {
			level = 1,
			id = "classSkill_" .. a2,
			name = a2,
			desc = a3 == "" and a2 or a2 .. "\n" .. a3
		}, rect)
	end

	local function fn64(a1, a2, rect)
		if not a2 or not rect then
			return
		end

		local currentGameLang = _G.currentGameLang or "ko"
		local v2 = tostring(Language.getSkillName(a2.id, a2.name, currentGameLang) or "")
		local v3 = tostring(Language.getSkillDesc(a2.id, a2.desc, currentGameLang) or "")

		if v2 == "" and v3 == "" then
			return
		end

		if v2 == "" then
			v2 = Language.getText("skill_label", currentGameLang)
		end

		local cooldown = a2.cooldown and tonumber(a2.cooldown)

		if cooldown and cooldown <= 0 then
			cooldown = nil
		end

		local v4 = a2.cooldown == "passive" and Language.getText("passive_label", currentGameLang) or nil
		local v5 = {
			level = 1,
			id = "classSkill_" .. v2,
			name = v2,
			desc = v3 == "" and v2 or v2 .. "\n" .. v3,
			cooldown = cooldown,
			cooldownLabel = v4
		}
		local rect2 = {
			previewUpgrade = false,
			x = rect.x,
			y = rect.y,
			w = rect.w,
			h = rect.h,
			index = rect.index,
			source = rect.source or "classSkill"
		}

		fn60(a1, v5, rect2)
	end

	function v1.draw(self2, bf)
		local mouseX = self2.mouseX
		local mouseY = self2.mouseY
		local ui = self2.ui or bf and bf.ui or _G.ui

		if ui and ui.pauseOverlayState and ui.pauseOverlayState.active then
			mouseX, mouseY = -9999, -9999
		end

		if bf and bf.classSelect and bf.classSelect.mode == "merc_contract" then
			if not Imprint or not Imprint.hidePanelImmediately then
				if Imprint and Imprint.cancelHold then
					Imprint.cancelHold()
				end

				if Imprint and Imprint.hideBattlefieldPreview then
					Imprint.hideBattlefieldPreview()
				end
			else
				Imprint.hidePanelImmediately()
			end

			local hoveredRandomOption = bf.classSelect._hoveredRandomOption

			if hoveredRandomOption then
				fn63(self2, hoveredRandomOption.option, hoveredRandomOption.anchor, hoveredRandomOption.sym)
			end

			fn55(self2)

			return
		end

		if bf and bf.gameOver then
			local ui2 = self2.ui or bf and bf.ui or _G.ui

			if ui2 then
				local battleResultsBestUnit = require("src.game.combat").battle_results.bestUnit(bf)
				local ref = ui2._dpsHoverTarget and ui2._dpsHoverTarget.ref
				local rosterUnit = require("src.game.combat").battle_results.isRosterUnit(ref) and ref or battleResultsBestUnit

				if rosterUnit and Imprint and Imprint.draw then
					Imprint.draw(ui2, rosterUnit, {
						active = true,
						mx = mouseX,
						my = mouseY
					})

					local rect = Imprint.getHoveredSlot and Imprint.getHoveredSlot()

					if rect and rect.imprint then
						fn60(self2, rect.imprint, rect)
					elseif Imprint and Imprint._hoveredRandomOption then
						local hoveredRandomOption2 = Imprint._hoveredRandomOption

						fn63(self2, hoveredRandomOption2.option, hoveredRandomOption2.anchor, hoveredRandomOption2.sym)
					elseif Imprint and Imprint._hoveredSkill then
						local hoveredSkill = Imprint._hoveredSkill

						fn64(self2, hoveredSkill.skill, hoveredSkill.anchor)
					end

					if Imprint and Imprint._hoveredAbsorbIcon then
						local hoveredAbsorbIcon = Imprint._hoveredAbsorbIcon

						fn59(self2, hoveredAbsorbIcon.stats, hoveredAbsorbIcon.anchor)
					end

					if Imprint and Imprint._hoveredFaction then
						local hoveredFaction = Imprint._hoveredFaction

						fn62(self2, hoveredFaction.factionId, hoveredFaction.anchor, nil, hoveredFaction.locked)
					end
				elseif Imprint and Imprint.hidePanelImmediately then
					Imprint.hidePanelImmediately()
				end
			end

			if self2.target and self2.cache and self2.cache.layout and self2.state == "VISIBLE" and self2.fade > 0 then
				fn58(self2)
			end

			fn55(self2)

			return
		end

		if bf and bf.imprintModal and bf.imprintModal.active then
			local ui3 = self2.ui or bf and bf.ui or _G.ui

			if ui3 and ui3.virtual then
				local v2 = ui3.virtual.W
				local v3 = ui3.virtual.H
				local active = ui3.pauseOverlayState and ui3.pauseOverlayState.active

				love.graphics.setColor(0, 0, 0, (active and 0.45 or 0.65) * require("src.game.combat").mass_absorb.veil(bf))
				love.graphics.rectangle("fill", 0, 0, v2, v3)

				local imprintModal = bf.imprintModal
				local victim = imprintModal and (imprintModal.pending or imprintModal.victim and fn2(imprintModal.victim))

				if victim and Imprint and Imprint.showBattlefieldPreview then
					Imprint.showBattlefieldPreview(victim)
				end

				local absorber = imprintModal and imprintModal.absorber

				if absorber and Imprint and Imprint.draw then
					Imprint.draw(ui3, absorber, {
						active = true,
						modal = imprintModal,
						mx = mouseX,
						my = mouseY
					})
				end

				if Imprint and Imprint._hoveredAbsorbIcon then
					local hoveredAbsorbIcon2 = Imprint._hoveredAbsorbIcon

					fn59(self2, hoveredAbsorbIcon2.stats, hoveredAbsorbIcon2.anchor)
				end

				if Imprint and Imprint.drawBattlefieldPreview then
					local v4 = math.max(0.001, love.timer.getDelta())

					Imprint.drawBattlefieldPreview(ui3, v4, true, mouseX, mouseY)
				end

				local rect2 = Imprint.getHoveredSlot and Imprint.getHoveredSlot()

				if rect2 and rect2.imprint then
					fn60(self2, rect2.imprint, rect2)
				elseif Imprint and Imprint._hoveredRandomOption then
					local hoveredRandomOption3 = Imprint._hoveredRandomOption

					fn63(self2, hoveredRandomOption3.option, hoveredRandomOption3.anchor, hoveredRandomOption3.sym)
				end

				if Imprint and Imprint._hoveredFaction then
					local hoveredFaction2 = Imprint._hoveredFaction

					fn62(self2, hoveredFaction2.factionId, hoveredFaction2.anchor, nil, hoveredFaction2.locked)
				end
			end

			fn55(self2)

			return
		end

		if not self2._outlineDrawnThisFrame then
			local target = self2.locked and self2.target or self2.candidate or self2.target

			if fn44(bf, target) then
				fn50(bf, target)

				if self2.locked and self2.target and target and target.ref and target.ref == self2.target.ref then
					self2._selectedOutlineDrawnThisFrame = true
				end
			end
		end

		if self2.locked and self2.target and not self2._selectedOutlineDrawnThisFrame and fn44(bf, self2.target) then
			fn50(bf, self2.target)

			self2._selectedOutlineDrawnThisFrame = true
		end

		local ui4 = self2.ui or bf and bf.ui

		if ui4 then
			local v5 = bf and bf.mode == "battle"
			local v6

			if not v5 then
				v6 = (self2.locked and self2.target) ~= nil or self2.candidate ~= nil
			else
				v6 = (self2.locked and self2.target) ~= nil or self2.state == "VISIBLE" or self2.state == "PENDING_HIDE"
			end

			local target2 = self2.locked and self2.target or self2.candidate or self2.target
			local ref2 = target2 and fn44(bf, target2) and (target2.ref or target2) or nil

			if bf and bf.awakeningModal then
				ref2 = bf.awakeningModal.unit
				v6 = true
			elseif not ref2 and bf and bf.classSelect and bf.classSelect.ru then
				ref2 = bf.classSelect.ru
				v6 = true
			end

			if ref2 then
				local v7 = v6

				if ref2.isShadowMinion or ref2.isGuardianGolem or ref2.isColossus then
					v7 = false
				end

				local slot = _G.slot

				if slot and slot.spin and slot.spin.active then
					v7 = false
				end

				local v8 = ref2

				if bf and bf.mode == "battle" and bf.rosterUnits then
					v8 = require("src.game.combat").roster_link.of(bf, ref2) or ref2
				end

				Imprint.draw(ui4, ref2, {
					active = v7,
					mx = mouseX,
					my = mouseY,
					absorbLockUnit = v8,
					battlefield = bf
				})

				local v9

				if bf and bf.absorbMode then
					if self2._heldRef then
						v9 = self2._heldRef
					elseif self2.locked and self2.target then
						v9 = self2.target.ref or self2.target
					end
				end

				if not v9 or not not v9.isShadowMinion then
					if not bf or not bf.imprintModal or not bf.imprintModal.active then
						Imprint.hideBattlefieldPreview()
					end
				else
					local v10 = fn2(v9)

					if v10 then
						Imprint.showBattlefieldPreview(v10)
					else
						Imprint.hideBattlefieldPreview()
					end
				end

				if Imprint and Imprint._hoveredAbsorbIcon then
					local hoveredAbsorbIcon3 = Imprint._hoveredAbsorbIcon

					fn59(self2, hoveredAbsorbIcon3.stats, hoveredAbsorbIcon3.anchor)
				end
			else
				Imprint.draw(ui4, nil, {
					active = false,
					mx = mouseX,
					my = mouseY
				})

				local v11

				if bf and bf.absorbMode and self2._heldRef then
					v11 = self2._heldRef
				end

				if v11 and not v11.isShadowMinion then
					local v12 = fn2(v11)

					if not v12 then
						Imprint.hideBattlefieldPreview()
					else
						Imprint.showBattlefieldPreview(v12)
					end
				elseif not bf or not bf.imprintModal or not bf.imprintModal.active then
					Imprint.hideBattlefieldPreview()
				end
			end
		end

		if self2.locked and self2.target or self2.state == "VISIBLE" or self2.state == "PENDING_HIDE" then
			local target3 = self2.locked and self2.target or self2.candidate or self2.target
			local v13
			local v14

			if target3 then
				if target3.ref and target3.ref.x and target3.ref.y then
					v13, v14 = fn8(target3.ref.x), fn8(target3.ref.y)
				elseif target3.x and target3.y then
					v13, v14 = fn8(target3.x), fn8(target3.y)
				end
			end

			if target3 and fn56(target3.ref) then
				local magnusOffsetY = self2.ui and self2.ui.tooltipCfg and self2.ui.tooltipCfg.magnusOffsetY or self2.ui and self2.ui.battle and self2.ui.battle.magnusTooltipOffsetY
				local v15 = magnusOffsetY ~= nil and magnusOffsetY or -10

				v14 = (v14 or 0) + math.floor(v15 + 0.5)
			end

			if target3 and target3.ref and (target3.ref.subclass == "우르간" or target3.ref.subclassName == "우르간" or target3.ref.subclassKey == "우르간" or target3.ref.subclass == "Urgan" or target3.ref.subclassName == "Urgan" or target3.ref.subclassKey == "Urgan") then
				local urganOffsetY = self2.ui and self2.ui.tooltipCfg and self2.ui.tooltipCfg.urganOffsetY or self2.ui and self2.ui.battle and self2.ui.battle.urganTooltipOffsetY
				local v16 = urganOffsetY ~= nil and urganOffsetY or -14

				v14 = (v14 or 0) + math.floor(v16 + 0.5)
			end

			if target3 and (fn57(target3.ref) or target3.ref and (target3.ref.subclass == "젠" or target3.ref.subclassName == "젠" or target3.ref.subclassKey == "젠")) then
				v14 = (v14 or 0) - 6
			end

			if target3 and target3.ref and (target3.ref.subclass == "안틀러" or target3.ref.subclassName == "안틀러" or target3.ref.subclassKey == "안틀러") then
				v14 = (v14 or 0) - 10
			end

			if target3 and target3.ref and (target3.ref.subclass == "데스 로드" or target3.ref.subclassName == "데스 로드" or target3.ref.subclassKey == "데스 로드" or target3.ref.subclass == "Death Lord" or target3.ref.subclassKey == "Death Lord") then
				v14 = (v14 or 0) - 14
			end

			if target3 and target3.ref and target3.ref.sym == "D" then
				v14 = (v14 or 0) - 16
			end

			if target3 and target3.ref and target3.ref.isColossus then
				v14 = (v14 or 0) - 22
			end

			fn58(self2, v13, v14)
		end

		local ui5 = self2.ui or bf and bf.ui

		if ui5 and Imprint and Imprint.drawBattlefieldPreview then
			local v17 = love.timer.getDelta()
			local active2 = bf and bf.imprintModal and bf.imprintModal.active

			Imprint.drawBattlefieldPreview(ui5, v17, active2, mouseX, mouseY)
		end

		if Imprint and Imprint.getHoveredSlot then
			local hoveredSlot = Imprint.getHoveredSlot()

			if hoveredSlot and hoveredSlot.imprint then
				fn60(self2, hoveredSlot.imprint, hoveredSlot)
			elseif Imprint and Imprint._hoveredRandomOption then
				local hoveredRandomOption4 = Imprint._hoveredRandomOption

				fn63(self2, hoveredRandomOption4.option, hoveredRandomOption4.anchor, hoveredRandomOption4.sym)
			elseif Imprint and Imprint._hoveredSkill then
				local hoveredSkill2 = Imprint._hoveredSkill

				fn64(self2, hoveredSkill2.skill, hoveredSkill2.anchor)
			elseif bf and bf.classSelect and bf.classSelect._hoveredSkill then
				local hoveredSkill3 = bf.classSelect._hoveredSkill

				fn64(self2, hoveredSkill3.skill, hoveredSkill3.anchor)
			elseif bf and bf.classSelect and bf.classSelect._hoveredRandomOption then
				local hoveredRandomOption5 = bf.classSelect._hoveredRandomOption

				fn63(self2, hoveredRandomOption5.option, hoveredRandomOption5.anchor, hoveredRandomOption5.sym)
			end
		elseif bf and bf.classSelect and bf.classSelect._hoveredSkill then
			local hoveredSkill4 = bf.classSelect._hoveredSkill

			fn64(self2, hoveredSkill4.skill, hoveredSkill4.anchor)
		elseif bf and bf.classSelect and bf.classSelect._hoveredRandomOption then
			local hoveredRandomOption6 = bf.classSelect._hoveredRandomOption

			fn63(self2, hoveredRandomOption6.option, hoveredRandomOption6.anchor, hoveredRandomOption6.sym)
		end

		local hoveredFaction3 = bf and bf.classSelect and bf.classSelect._hoveredFaction or Imprint and Imprint._hoveredFaction or self2.ui and self2.ui._synergyHoveredFaction

		if hoveredFaction3 then
			local v18 = hoveredFaction3

			fn62(self2, v18.factionId, v18.anchor, v18.unitCount, v18.locked)
		end

		fn55(self2)

		if bf then
			require("src.ui.flow").awakening.drawInfo(self2.ui, bf, self2)
		end
	end

	function v1.drawClassSelectRandomOptionOverlay(a1, a2)
		local hoveredFaction = a2 and a2.classSelect and a2.classSelect._hoveredFaction

		if hoveredFaction then
			fn62(a1, hoveredFaction.factionId, hoveredFaction.anchor, nil, hoveredFaction.locked)

			return
		end

		if not a2 or not a2.classSelect or not a2.classSelect._hoveredRandomOption then
			return
		end

		local hoveredRandomOption = a2.classSelect._hoveredRandomOption

		fn63(a1, hoveredRandomOption.option, hoveredRandomOption.anchor, hoveredRandomOption.sym)
	end

	function v1.drawImprintRandomOptionOverlay(a1)
		local hoveredRandomOption = Imprint and Imprint._hoveredRandomOption

		if not hoveredRandomOption or not hoveredRandomOption.option then
			return
		end

		fn63(a1, hoveredRandomOption.option, hoveredRandomOption.anchor, hoveredRandomOption.sym)
	end

	function v1.drawPixelRoundedRect(a1, a2, a3, width, height, a4, a5)
		return fn54(a1, a2, a3, width, height, a4, a5)
	end

	function v1.drawCustom(self2, a1, a2, a3, a4, a5, a6)
		if not self2.ui then
			return
		end

		local assets = a6 and a6.assets or self2.battlefield and self2.battlefield.assets
		local statIconTint = a6 and a6.statIconTint
		local font = self2.ui.font
		local scale = 1
		local scale2 = 1
		local v2 = 5
		local v3 = 8
		local v4 = math.floor(s10 * 0.75 + 0.5)
		local v5 = 0
		local v6

		if assets and assets.iconsSmall and a2 and assets.iconsSmall[a2] then
			v6 = assets.iconsSmall[a2]
		elseif assets and assets.icons and a2 and assets.icons[a2] then
			v6 = assets.icons[a2]
		end

		if v6 then
			v5 = v6:getWidth() + 2
		else
			v5 = 12
		end

		local lines = {}

		table.insert(lines, {
			isTitle = true,
			value = tostring(a1 or ""),
			icon = a2,
			scale = scale,
			titleColor = s8.value
		})

		local function fn65(a7, a8)
			if not a8 or a8 <= 0 then
				return tostring(math.floor((a7 or 0) + 0.5))
			end

			local v48 = math.max(0, math.floor(a8 + 0.5))
			local v49 = 10^v48
			local v50 = math.floor((a7 or 0) * v49 + 0.5) / v49

			return string.format("%." .. tostring(v48) .. "f", v50)
		end

		for i, item in ipairs(a3 or {}) do
			local v7 = fn65(item.cur, item.precision)
			local v8 = fn65(item.nxt, item.precision)
			local v9 = (item.nxt or 0) - (item.cur or 0)
			local v10 = v9 > 0 and "▲" or v9 < 0 and "▼" or "—"
			local v11 = fn65(math.abs(v9), item.precision)
			local v12 = v9 == 0 and " -" or string.format("(%s%s) %s", v9 > 0 and "+" or v9 < 0 and "-" or "", v11, v10)
			local v13 = v9 > 0 and {
				0.6,
				1,
				0.6,
				1
			} or v9 < 0 and {
				1,
				0.55,
				0.55,
				1
			} or {
				0.7,
				0.7,
				0.7,
				1
			}

			table.insert(lines, {
				labelIcon = fn32(item.label),
				label = item.label,
				parts = {
					cur = v7,
					nxt = v8,
					delta = v12,
					nxtColor = v13,
					deltaColor = v13
				},
				scale = scale2
			})
		end

		local v14 = fn35(assets, lines, font, scale2, true)
		local v15 = 0
		local v16 = v4

		for j, item2 in ipairs(lines) do
			local scale3 = item2.scale or scale2
			local total = 0

			if item2.isTitle and item2.icon then
				total = total + v5
			end

			if item2.label or item2.labelIcon then
				total = total + v14
			end

			if not item2.parts then
				total = total + fn10(font, item2.value or "", scale3)
			else
				total = total + fn10(font, item2.parts.cur or "", scale3)
				total = total + fn10(font, " → ", scale3)
				total = total + fn10(font, item2.parts.nxt or "", scale3)
				total = total + fn10(font, "  ", scale3)
				total = total + fn10(font, item2.parts.delta or "", scale3)
			end

			if v15 < total then
				v15 = total
			end

			v16 = v16 + fn12(font, scale3) + (item2.isTitle and v3 or v2)
		end

		local height = v16 + math.floor(2.5) + v4
		local width = v15 + v4 * 2
		local v17 = self2.ui.virtual.W
		local v18 = self2.ui.virtual.H
		local v19 = a4 or self2.mouseX
		local v20 = a5 or self2.mouseY
		local gap = self2.ui and self2.ui.classCard and self2.ui.classCard.tooltip and self2.ui.classCard.tooltip.gap or nil
		local gap2 = a6 and a6.gap or gap or 10
		local spriteW = self2.ui and self2.ui.cursor and self2.ui.cursor.spriteW or 16
		local spriteH = self2.ui and self2.ui.cursor and self2.ui.cursor.spriteH or 16
		local hotspotX = self2.ui and self2.ui.cursor and self2.ui.cursor.hotspotX
		local hotspotY = self2.ui and self2.ui.cursor and self2.ui.cursor.hotspotY

		if hotspotX == nil then
			hotspotX = (self2.ui and self2.ui.cursor and self2.ui.cursor.autoCenter) == true and math.floor(spriteW / 2) or 0
		end

		if hotspotY == nil then
			hotspotY = (self2.ui and self2.ui.cursor and self2.ui.cursor.autoCenter) == true and math.floor(spriteH / 2) or 0
		end

		local v21 = v19 - hotspotX
		local v22 = v20 - hotspotY
		local v23 = v21 + spriteW
		local v24 = v22 + spriteH
		local v25 = v17 >= v23 + gap2 + width
		local v26 = v22 - gap2 - height >= 0
		local v27 = v25 and v23 + gap2 or v21 - gap2 - width
		local v28 = v26 and v22 - gap2 - height or v24 + gap2

		if v27 < 0 then
			v27 = 0
		end

		if v17 < v27 + width then
			v27 = v17 - width
		end

		if v28 < 0 then
			v28 = 0
		end

		if v18 < v28 + height then
			v28 = v18 - height
		end

		local v29, v30 = fn8(v27), fn8(v28)
		local v31 = {
			s8.boxFill[1],
			s8.boxFill[2],
			s8.boxFill[3],
			s8.boxFill[4] or 0.8
		}

		fn54(self2, v29, v30, width, height, v31, nil)
		love.graphics.setFont(font)

		local v32 = fn8(v30 + v4)
		local v33

		for k, line in ipairs(lines) do
			local scale4 = line.scale or scale2
			local v34 = fn8(v29 + v4)

			if not line.isTitle then
				fn36(self2, assets, line, v34, v32, scale4, font, 1, 1, statIconTint)

				local v35 = v34 + v14

				if line.parts then
					local cur = line.parts.cur or ""
					local nxt = line.parts.nxt or ""
					local delta = line.parts.delta or ""
					local nxtColor = line.parts.nxtColor or s8.value
					local deltaColor = line.parts.deltaColor or nxtColor

					love.graphics.setColor(s8.value[1], s8.value[2], s8.value[3], s8.value[4] or 1)
					love.graphics.print(cur, fn8(v35), v32, 0, scale4, scale4)

					local v36 = v35 + fn10(font, cur, scale4)
					local v37 = " → "

					love.graphics.print(v37, fn8(v36), v32, 0, scale4, scale4)

					local v38 = v36 + fn10(font, v37, scale4)

					love.graphics.setColor(nxtColor[1], nxtColor[2], nxtColor[3], nxtColor[4] or 1)
					love.graphics.print(nxt, fn8(v38), v32, 0, scale4, scale4)

					local v39 = v38 + fn10(font, nxt, scale4)
					local v40 = "  "

					love.graphics.setColor(s8.value[1], s8.value[2], s8.value[3], s8.value[4] or 1)
					love.graphics.print(v40, fn8(v39), v32, 0, scale4, scale4)

					local v41 = v39 + fn10(font, v40, scale4)

					love.graphics.setColor(deltaColor[1], deltaColor[2], deltaColor[3], deltaColor[4] or 1)
					love.graphics.print(delta, fn8(v41), v32, 0, scale4, scale4)
				end
			else
				if line.icon and assets then
					local icon = assets.iconsSmall and assets.iconsSmall[line.icon] or assets.icons and assets.icons[line.icon]

					if icon then
						if self2 and self2.target and self2.target.ref and self2.target.ref.jackpot5th or self2 and self2.candidate and self2.candidate.ref and self2.candidate.ref.jackpot5th or false then
							local v42 = fn5()

							if v42 then
								love.graphics.setShader(v42)
							end

							love.graphics.setColor(1, 1, 1, 1)
							love.graphics.draw(icon, v34, v32)

							if v42 then
								love.graphics.setShader()
							end

							local iconFoil = self2.ui and self2.ui.tooltipCfg and self2.ui.tooltipCfg.iconFoil or self2.ui and self2.ui.tooltip and self2.ui.tooltip.iconFoil or self2.ui and self2.ui.battle and (self2.ui.battle.jackpotFoil or self2.ui.battle.jackpotRainbow) or {}
							local v43 = iconFoil.alpha ~= nil and iconFoil.alpha or 0.32

							if v43 > 0 then
								local v44 = fn6()

								love.graphics.setShader(v44)

								local v45 = (iconFoil.angleDeg or 20) * math.pi / 180
								local cosA = math.cos(v45)
								local sinA = math.sin(v45)

								v44:send("u_time", love.timer.getTime() % 10000)
								v44:send("u_alpha", v43)
								v44:send("u_dir", {
									cosA,
									sinA
								})
								v44:send("u_cycle", iconFoil.cycleSec or 4)
								v44:send("u_scale", iconFoil.scale or 2.5)

								local grain = iconFoil.grain or {}
								local film = iconFoil.film or {}

								v44:send("u_grainScale", grain.scale or 3)
								v44:send("u_grainAmp", grain.amp or 0.2)
								v44:send("u_filmFreq", film.freq or 2)
								v44:send("u_filmAmp", film.amp or 0.25)
								v44:send("u_specular", iconFoil.specular or 0.35)
								v44:send("u_fresnelPow", iconFoil.fresnelPow or 2.5)
								v44:send("u_frameUV", {
									0,
									0,
									1,
									1
								})
								v44:send("u_colorGain", iconFoil.colorGain or 1.85)
								v44:send("u_saturation", iconFoil.saturation or 1.5)
								v44:send("u_mixBP", iconFoil.mixBP or 0.32)
								love.graphics.setColor(1, 1, 1, 1)

								local v46 = love.graphics.getBlendMode()

								love.graphics.setBlendMode("alpha", "alphamultiply")
								love.graphics.draw(icon, v34, v32)
								love.graphics.setBlendMode(v46)
								love.graphics.setShader()
							end
						else
							local v47 = fn5()

							if v47 then
								love.graphics.setShader(v47)
							end

							love.graphics.setColor(1, 1, 1, 1)
							love.graphics.draw(icon, v34, v32)

							if v47 then
								love.graphics.setShader()
							end
						end

						v34 = v34 + v5
					end
				end

				local titleColor = line.titleColor or s8.value

				love.graphics.setColor(titleColor[1], titleColor[2], titleColor[3], titleColor[4] or 1)
				love.graphics.print(line.value or "", v34, v32, 0, scale4, scale4)
			end

			local isTitle = line.isTitle and v3 or v2

			v32 = fn8(v32 + fn12(font, scale4) + isTitle)
		end

		love.graphics.setColor(1, 1, 1, 1)
	end

	return v1
end

function M.drawInlineText(assets, a1, a2, a3, a4, scale, a5, a6, a7)
	scale = scale or 1
	a7 = a7 or {}

	local prevFont = love.graphics.getFont()
	local v1 = math.floor(prevFont:getHeight() * scale + (a7.lineGapPx or 3) + 0.5)
	local v2 = {
		font = prevFont,
		scale = scale,
		assets = assets,
		bodyColor = a5 or {
			1,
			1,
			1,
			1
		},
		numberColor = a7.numberColor or a5 or {
			1,
			1,
			1,
			1
		},
		outline = a7.outline or false,
		numberFilter = a7.numberFilter
	}

	if _G.__slotWrapRichTextWithStatIcons and _G.__slotDrawRichTextWithStatIcons then
		local v3 = __slotWrapRichTextWithStatIcons(tostring(a1 or ""), a4, v2)

		if not a6 then
			for i, item in ipairs(v3) do
				__slotDrawRichTextWithStatIcons(item, a2, a3 + (i - 1) * v1, v2)
			end
		end

		return #v3 * v1
	end

	local function fn43(a8, a9, a10, a11)
		local v4 = a9
		local v5 = 1

		while v5 <= #a8 do
			local v6, v7, labelIcon = a8:find("%{([%w_]+)%.png%}", v5)
			local v8 = a8:sub(v5, v6 and v6 - 1 or #a8)

			if a11 then
				love.graphics.print(v8, math.floor(v4), math.floor(a10), 0, scale, scale)
			end

			v4 = v4 + prevFont:getWidth(v8) * scale

			if not v6 then
				break
			end

			local v9 = fn33(assets, labelIcon)

			if not v9 then
				local v10 = a8:sub(v6, v7)

				if a11 then
					love.graphics.print(v10, v4, a10, 0, scale, scale)
				end

				v4 = v4 + prevFont:getWidth(v10) * scale
			else
				if a11 then
					love.graphics.draw(v9, math.floor(v4), math.floor(a10), 0, scale, scale)
				end

				v4 = v4 + (v9:getWidth() + 2) * scale
			end

			v5 = v7 + 1

			if v9 then
				while a8:sub(v5, v5):match("%s") do
					v5 = v5 + 1
				end
			end
		end

		return v4 - a9
	end

	local textWrapWrap = require("src.ui.widgets").text_wrap.wrap(tostring(a1 or ""), a4, function(a8)
		return fn43(a8, 0, 0, false)
	end, true)

	if not a6 then
		love.graphics.setColor(unpack(a5 or {
			1,
			1,
			1,
			1
		}))

		for j, item2 in ipairs(textWrapWrap) do
			fn43(item2, a2, a3 + (j - 1) * v1, true)
		end
	end

	return #textWrapWrap * v1
end

return M
