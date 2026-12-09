if jit then
	jit.off(true, true)
end

local M = {}
local Mainmenu = require("src.ui.mainmenu")
local Constants = require("src.data.constants")
local Language = require("src.data.language")
local FontResolver = require("src.data.font_resolver")
local Config = require("src.ui.config")
local CountImpact = require("src.ui.widgets").count_impact
local s1 = {}
local s2 = {
	startgold = "src/sprites/icons/menu/upgrade/13startgold.png",
	slotadvanced2 = "src/sprites/icons/menu/upgrade/19advancedresearch2.png",
	maxhp2 = "src/sprites/icons/menu/upgrade/18heartII.png",
	slotadvanced = "src/sprites/icons/menu/upgrade/04advancedresearch1.png",
	maxhp = "src/sprites/icons/menu/upgrade/02heart.png",
	slotodds = "src/sprites/icons/menu/upgrade/01slotodds.png",
	noviceshield = "src/sprites/icons/menu/upgrade/12noviceshield.png",
	stonebreeze = "src/sprites/icons/menu/upgrade/38stonebreeze.png",
	slotrare2 = "src/sprites/icons/menu/upgrade/21rareresearch2.png",
	stonetwin = "src/sprites/icons/menu/upgrade/37stonetwin.png",
	slotlegend = "src/sprites/icons/menu/upgrade/35legendresearch1.png",
	fatestone = "src/sprites/icons/menu/upgrade/36fatestone.png",
	slotlegend3 = "src/sprites/icons/menu/upgrade/35legendresearch3.png",
	slotprism3 = "src/sprites/icons/menu/upgrade/36prismresearch3.png",
	slotprism = "src/sprites/icons/menu/upgrade/36prismresearch1.png",
	slotprism2 = "src/sprites/icons/menu/upgrade/36prismresearch2.png",
	slotlegend2 = "src/sprites/icons/menu/upgrade/35legendresearch2.png",
	slotnudge = "src/sprites/icons/menu/upgrade/05nudge.png",
	slotrare3 = "src/sprites/icons/menu/upgrade/21rareresearch3.png",
	startgold2 = "src/sprites/icons/menu/upgrade/17startgold2.png",
	maxunit3 = "src/sprites/icons/menu/upgrade/11maxunit3.png",
	comebackgold = "src/sprites/icons/menu/upgrade/16comebackgold.png",
	stoneomen = "src/sprites/icons/menu/upgrade/39stoneomen.png",
	gateheal = "src/sprites/icons/menu/upgrade/15regenhp.png",
	stonespecial = "src/sprites/icons/menu/upgrade/40stonespecial.png",
	comebackspin = "src/sprites/icons/menu/upgrade/14emergencygrant.png",
	stonemastery = "src/sprites/icons/menu/upgrade/41stonemastery.png",
	startingmerccontract = "src/sprites/icons/menu/upgrade/31merccontract.png",
	factionsynergy = "src/sprites/icons/menu/upgrade/34factionsynergy.png",
	growthbranch = "src/sprites/icons/menu/upgrade/33growthbranch.png",
	preptimerdisabled = "src/sprites/icons/menu/upgrade/09prephourglass3.png",
	dormantpower = "src/sprites/icons/menu/upgrade/32dormantpower.png",
	preptime2 = "src/sprites/icons/menu/upgrade/08prephourglass2.png",
	interest = "src/sprites/icons/menu/upgrade/07InterestBonus.png",
	stonegambit = "src/sprites/icons/menu/upgrade/45stonegambit.png",
	preptime = "src/sprites/icons/menu/upgrade/06prephourglass.png",
	stonesanctum = "src/sprites/icons/menu/upgrade/44stonesanctum.png",
	maxunit2 = "src/sprites/icons/menu/upgrade/10maxunit2.png",
	stoneconstellation = "src/sprites/icons/menu/upgrade/43stoneconstellation.png",
	maxunit = "src/sprites/icons/menu/upgrade/03maxunit.png",
	stonerift = "src/sprites/icons/menu/upgrade/42stonerift.png",
	shoppin = "src/sprites/icons/menu/upgrade/28shoppin.png",
	itemresearch = "src/sprites/icons/menu/upgrade/27debuffitemresearch.png",
	iteminventory2 = "src/sprites/icons/menu/upgrade/26iteminventory2.png",
	itemrefund = "src/sprites/icons/menu/upgrade/25refundbook.png",
	iteminventory = "src/sprites/icons/menu/upgrade/24iteminventory.png",
	shopreroll = "src/sprites/icons/menu/upgrade/23shopreroll.png",
	firstcoreuncommon = "src/sprites/icons/menu/upgrade/30corechoice.png",
	firstcorespin = "src/sprites/icons/menu/upgrade/29firstcorespin.png",
	corereroll = "src/sprites/icons/menu/upgrade/22corereroll.png",
	slotrare = "src/sprites/icons/menu/upgrade/21rareresearch1.png",
	slotadvanced3 = "src/sprites/icons/menu/upgrade/20advancedresearch3.png"
}
local s3
local s4
local s5
local s6
local s7
local s8
local s9
local s10
local s11
local s12
local s13
local s14
local img
local img2
local img3
local s15
local s16 = {
	pressed = false,
	scale = 0.9
}
local s17
local s18
local s19 = 0
local s20 = "src/data/font/Chinese/arkpixel10.ttf"
local s21 = 10
local s22 = "normal"
local s23
local s24 = 0
local s25 = {}

local function fn1()
	return FontResolver.isChinese()
end

local function fn2()
	return _G.currentGameLang or "ko"
end

local function fn3(a1)
	local gGetChineseLatinFallbackFont = rawget(_G, "getChineseLatinFallbackFont")

	if type(gGetChineseLatinFallbackFont) == "function" then
		local v1 = gGetChineseLatinFallbackFont(a1)

		if v1 then
			return v1
		end
	end

	return a1
end

local function fn4(a1, a2)
	if fn1() then
		a1 = s20
		a2 = a2 or s21
	end

	if type(a1) ~= "string" or a1 == "" or not love.filesystem.getInfo(a1) then
		return nil
	end

	local v1
	local v7

	if a1:lower():match("%.ttf$") or a1:lower():match("%.otf$") then
		v1, v7 = pcall(love.graphics.newFont, a1, a2 or s21, s22)
	else
		v1, v7 = pcall(love.graphics.newFont, a1)
	end

	if v1 and v7 then
		v7:setFilter("nearest", "nearest")
		FontResolver.attachFallbacks(v7, a1)

		if fn1() and _G.registerChineseShadowFont then
			_G.registerChineseShadowFont(v7)
		end

		return v7
	end

	return nil
end

local function fn5(a1, a2)
	if type(a1) ~= "string" or a1 == "" or not love.filesystem.getInfo(a1) then
		return nil
	end

	local v1
	local v7
	local v8 = tostring(a1):lower()

	if v8:match("%.ttf$") or v8:match("%.otf$") then
		v1, v7 = pcall(love.graphics.newFont, a1, a2 or s21, s22)
	else
		v1, v7 = pcall(love.graphics.newFont, a1)
	end

	if v1 and v7 then
		v7:setFilter("nearest", "nearest")

		return v7
	end

	return nil
end

local function fn6(a1)
	local v1 = fn2()
	local v7 = fn1() and s20 or FontResolver.resolve(a1, v1)

	if type(v7) ~= "string" or v7 == "" then
		v7 = a1
	end

	return v7, v1
end

local function fn7(a1, a2, a3)
	local v1, v7 = fn6(a3)
	local v8 = tostring(v7) .. "|" .. tostring(v1)

	if a2 == v8 then
		return a1, a2
	end

	local v9 = fn4(v1, fn1() and s21 or nil)

	if v9 then
		if _G.maybeRegisterSLineTtfTextEffect then
			_G.maybeRegisterSLineTtfTextEffect(v9, a3, v1, v7)
		end

		if fn1() and _G.registerChineseLatinFallbackFont then
			local v10 = _G.resolveChineseLatinFallbackPath and _G.resolveChineseLatinFallbackPath(a3) or a3

			_G.registerChineseLatinFallbackFont(v9, fn5(v10, s21))
		end

		return v9, v8
	end

	return nil, v8
end

function M.getOriginiteFont()
	s8, s9 = fn7(s8, s9, "src/data/font/Galmuri9WSLine.fnt")

	return s8
end

function M.getTooltipFont()
	s10, s11 = fn7(s10, s11, "src/data/font/Galmuri9WS.fnt")

	return s10
end

function M.reloadLanguageFonts()
	s8 = nil
	s9 = nil
	s10 = nil
	s11 = nil
	s13 = nil
	s14 = nil
end

local s26
local s27 = "    extern number time;\n    extern number scale;\n\n    // Precision-safe scalar hash. The old sin(dot(...)) hash multiplied a\n    // large trigonometric result by 43758, which becomes blocky on fragment\n    // hardware with reduced float precision. This version keeps coordinates\n    // bounded and uses only small fract/dot operations.\n    float hash12(vec2 p) {\n        p = mod(p, 71.0);\n        vec3 p3 = fract(vec3(p.x, p.y, p.x) * 0.1031);\n        p3 += dot(p3, vec3(p3.y, p3.z, p3.x) + 33.33);\n        return fract((p3.x + p3.y) * p3.z);\n    }\n\n    float valueNoise(vec2 st) {\n        vec2 i = floor(st);\n        vec2 f = fract(st);\n        float a = hash12(i);\n        float b = hash12(i + vec2(1.0, 0.0));\n        float c = hash12(i + vec2(0.0, 1.0));\n        float d = hash12(i + vec2(1.0, 1.0));\n        vec2 u = f * f * (3.0 - 2.0 * f);\n        return mix(a, b, u.x)\n            + (c - a) * u.y * (1.0 - u.x)\n            + (d - b) * u.x * u.y;\n    }\n\n    float fbm(vec2 st) {\n        float value = 0.0;\n        float amplitude = 0.5;\n        for (int i = 0; i < 4; i++) {\n            value += amplitude * valueNoise(st);\n            st *= 2.0;\n            amplitude *= 0.5;\n        }\n        return value;\n    }\n\n    vec4 effect(vec4 color, Image texture, vec2 texture_coords, vec2 screen_coords) {\n        // Preserve the original three-pixel cloudy/pixelated appearance.\n        float pixelSize = max(1.0, 3.0 * scale);\n        vec2 samplePx = floor(screen_coords / pixelSize);\n        vec2 uv = samplePx / 200.0;\n\n        // A cosine loop follows nearly the same slow drift as the old linear\n        // timer for its first half, then returns smoothly without ever sending\n        // large time values to the shader.\n        const float TAU = 6.28318530718;\n        float phase = time * (TAU / 100.0);\n        float drift = 0.5 - 0.5 * cos(phase);\n        uv += vec2(drift, drift * 0.5);\n        float n = fbm(uv);\n        float n2 = fbm(uv + vec2(n * 2.0, n * 0.5) - vec2(drift * 2.5));\n        float finalNoise = mix(n, n2, 0.6);\n\n        // Original upgrade-screen palette.\n\n        vec3 colDeep = vec3(0.10, 0.08, 0.14); // Darker than #2e222f (Abyss)\n        vec3 colBase = vec3(0.18, 0.13, 0.18); // #2e222f (UI Dark)\n        vec3 colMid  = vec3(0.24, 0.21, 0.28); // #3e3546 (UI Light)\n        vec3 colHigh = vec3(0.35, 0.25, 0.35); // Faint Highlight\n\n        vec3 col = colDeep;\n\n        // Smooth mixing based on noise height.\n        col = mix(col, colBase, smoothstep(0.2, 0.5, finalNoise));\n        col = mix(col, colMid,  smoothstep(0.5, 0.7, finalNoise));\n        col = mix(col, colHigh, smoothstep(0.7, 1.0, finalNoise));\n\n        // Darken edges to focus on the upgrade tree.\n        vec2 vUV = screen_coords / love_ScreenSize.xy;\n        float vignette = 1.0 - smoothstep(0.5, 1.5, length(vUV - 0.5) * 1.5);\n        col *= vignette;\n\n        // A one-LSB interleaved dither prevents visible color bands on 8/10-bit\n        // output without introducing another grid into the cloud field.\n        float dither = fract(52.9829189\n            * fract(dot(screen_coords, vec2(0.06711056, 0.00583715)))) - 0.5;\n        col += vec3(dither * (1.0 / 255.0));\n\n        return vec4(clamp(col, vec3(0.0), vec3(1.0)), 1.0) * color;\n    }\n"
local total = 0
local total2 = 0
local s28 = 1
local s29 = {
	0.3,
	0.34,
	0.39,
	0.45,
	0.51,
	0.59,
	0.67,
	0.77,
	0.88,
	1,
	1.1,
	1.2
}
local s30 = 1
local s31 = 0
local s32 = 0
local s33 = false
local s34 = 1280
local s35 = 720
local s36 = false
local total3 = 0
local total4 = 0
local s37 = 0
local s38 = 0
local s39 = 0
local s40 = 0
local s41 = 680

M.TREE_SPREAD = 1.2

local s42 = {}
local s43 = 80
local s44 = 64

local function fn8(a1)
	local v1 = math.max(0, a1 - 1) * s41 * 0.5
	local v8 = -(50 + v1)
	local v9 = 50 + v1
	local v10 = -(270 + v1)
	local v11 = 190 + v1
	local v12
	local v13
	local v14
	local v15

	for k7, v7 in pairs(s42) do
		local v16 = math.floor((v7.x + v7.w / 2 - s34 / 2) / 20 + 0.5) * 20
		local v17 = math.floor((v7.y + v7.h / 2 - s35 / 2) / 20 + 0.5) * 20

		v12 = math.min(v12 or v16, v16)
		v13 = math.max(v13 or v16, v16)
		v14 = math.min(v14 or v17, v17)
		v15 = math.max(v15 or v17, v17)
	end

	if v12 then
		local v18 = s43

		v8 = math.min(v8, -(v13 + v18) * a1)
		v9 = math.max(v9, -(v12 - v18) * a1)
		v10 = math.min(v10, -(v15 + v18) * a1)
		v11 = math.max(v11, -(v14 - v18) * a1)
	end

	return v8, v9, v10, v11
end

local function fn9(a1, a2, a3, a4, a5)
	local v1, v7, v8, v9 = fn8(a3)

	if a4 then
		v1, v7 = math.min(v1, a4), math.max(v7, a4)
	end

	if a5 then
		v8, v9 = math.min(v8, a5), math.max(v9, a5)
	end

	return math.max(v1, math.min(v7, a1)), math.max(v8, math.min(v9, a2))
end

local function fn10(a1, a2, a3, a4)
	local v1 = 0
	local v7 = 1
	local v8 = a3

	if a3 < a1 then
		v1 = a1 - a3
	elseif a1 < a2 then
		v1, v7, v8 = a2 - a1, -1, a2
	else
		return a1
	end

	local v9 = s44

	if a4 then
		v1 = math.min(v1, v9 * 0.95)

		return v8 + v7 * v1 * v9 / (v9 - v1)
	end

	return v8 + v7 * v1 * v9 / (v1 + v9)
end

local function fn11(a1, a2, a3, a4, a5)
	local v1, v7, v8, v9 = fn8(a5)

	return fn10(fn10(a1, v1, v7, true) + a3, v1, v7), fn10(fn10(a2, v8, v9, true) + a4, v8, v9)
end

local s45 = false
local s46 = {}

function M.isSandboxActive()
	local v1 = love and love.filesystem

	return s45 and v1 and v1.getInfo and not v1.getInfo("release.flag", "file") and not v1.getInfo("build_release.flag", "file") or false
end

local s47 = {}

local function fn12(a1)
	if not s47[a1] then
		s47[a1] = {
			disappearTimer = 0,
			isDisappearing = false,
			appearTimer = 0,
			isAppearing = false,
			revealed = false,
			unlockLineProgress = 0,
			popTimer = 0,
			isPopping = false,
			flashT = 0,
			pulseT = 0,
			pressed = false,
			shakeDur = 0,
			shakeT = 0,
			pressTimer = 0,
			scaleY = 1,
			scaleX = 1,
			shakeAmp = 0,
			shineT = love.math.random() * -2,
			energyParticles = {}
		}
	end

	return s47[a1]
end

local function fn13(a1)
	if not a1 then
		return
	end

	a1.isDisappearing = true
	a1.disappearTimer = 0
	a1.isAppearing = false
end

fn12("slotodds").revealed = true
fn12("maxhp").revealed = false

fn12("maxhp2")
fn12("noviceshield")
fn12("startgold")
fn12("startingmerccontract")
fn12("comebackspin")
fn12("gateheal")
fn12("comebackgold")
fn12("startgold2")
fn12("maxunit")
fn12("maxunit2")
fn12("maxunit3")
fn12("slotnudge")
fn12("slotadvanced")
fn12("slotadvanced2")
fn12("slotadvanced3")
fn12("slotrare")
fn12("corereroll")
fn12("firstcorespin")
fn12("firstcoreuncommon")
fn12("shopreroll")
fn12("iteminventory")
fn12("itemrefund")
fn12("iteminventory2")
fn12("itemresearch")
fn12("shoppin")
fn12("preptime")
fn12("interest")
fn12("dormantpower")
fn12("growthbranch")
fn12("factionsynergy")
fn12("preptime2")
fn12("preptimerdisabled")

local s48
local s49

local function fn14()
	if s17 and s18 then
		return
	end

	local now = love.timer.getTime()

	if now < s19 then
		return
	end

	s19 = now + 3

	if not s17 then
		local buttonHover = loadedAssets and loadedAssets.audio and loadedAssets.audio.buttonHover

		if not buttonHover then
			local v1 = "src/audio/ui/buttonhover1.wav"
			local ok, res = pcall(love.audio.newSource, v1, "static")

			if not ok then
				local v7 = "audio/ui/buttonhover1.wav"

				ok, res = pcall(love.audio.newSource, v7, "static")
			end

			if ok and res then
				buttonHover = res
			end
		end

		if buttonHover then
			local sfxVolume = ui and ui.menuSettings and ui.menuSettings.sfxVolume or 1

			if buttonHover.setVolume then
				buttonHover:setVolume(sfxVolume * 1.6)
			end

			s17 = buttonHover
		end
	end

	if not s18 then
		local buttonClick = loadedAssets and loadedAssets.audio and loadedAssets.audio.buttonClick

		if not buttonClick then
			local v8 = "src/audio/ui/buttonclick1.wav"
			local ok2, res2 = pcall(love.audio.newSource, v8, "static")

			if not ok2 then
				local v9 = "audio/ui/buttonclick1.wav"

				ok2, res2 = pcall(love.audio.newSource, v9, "static")
			end

			if ok2 and res2 then
				buttonClick = res2
			end
		end

		if buttonClick then
			local sfxVolume2 = ui and ui.menuSettings and ui.menuSettings.sfxVolume or 1

			if buttonClick.setVolume then
				buttonClick:setVolume(sfxVolume2 * 1.6)
			end

			s18 = buttonClick
		end
	end
end

local s50
local list = {}
local s51 = 100
local s52 = 2000

for i = 1, s51 do
	table.insert(list, {
		x = love.math.random(-s52 / 2, s52 / 2),
		y = love.math.random(-s52 / 2, s52 / 2),
		size = love.math.random(1, 2),
		speedX = love.math.random(-5, 5),
		speedY = love.math.random(-5, 5),
		alpha = love.math.random() * 0.5 + 0.2,
		t = love.math.random() * 100,
		blinkSpeed = love.math.random() * 2 + 1
	})
end

local list2 = {}
local total5 = 0
local s53 = 2

function M.resetCamera()
	total = 0
	total2 = 0
	s28 = 1
	s31 = 0
	s32 = 0
	s30 = 1
	s33 = false
	s36 = false
	total3, total4 = 0, 0

	for k7, v7 in pairs(s47) do
		v7.scaleX = 1
		v7.scaleY = 1
		v7.pressed = false
		v7.shakeT = 0
	end

	s48 = nil

	if s16 then
		s16.pressed = false
		s16.scale = 0.9
	end

	for i2, item2 in ipairs(list) do
		item2.x = love.math.random(-s52 / 2, s52 / 2)
		item2.y = love.math.random(-s52 / 2, s52 / 2)
	end
end

local function fn15(maxed)
	maxed = maxed:gsub("#", "")

	if maxed == "6FAACC" then
		maxed = "73A1B8"
	elseif maxed == "5FAF6F" then
		maxed = "69A873"
	elseif maxed == "A84F5A" then
		maxed = "A65B67"
	end

	local v1 = tonumber(maxed:sub(1, 2), 16) / 255
	local v7 = tonumber(maxed:sub(3, 4), 16) / 255
	local v8 = tonumber(maxed:sub(5, 6), 16) / 255

	return v1, v7, v8, 1
end

local function fn16(a1)
	return math.floor(a1 or 0)
end

local s54 = {
	boxFill = {
		0,
		0,
		0,
		0.8
	},
	label = (function()
		local v1, v7, v8 = fn15("#999999")

		return {
			v1,
			v7,
			v8,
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
		local v1, v7, v8 = fn15("#2A2A2A")

		return {
			v1,
			v7,
			v8,
			1
		}
	end)(),
	gaugeFill = (function()
		local v1, v7, v8 = fn15("#4FC3F7")

		return {
			v1,
			v7,
			v8,
			1
		}
	end)(),
	hint = (function()
		local v1, v7, v8 = fn15("#EDE6F3")

		return {
			v1,
			v7,
			v8,
			1
		}
	end)(),
	separator = {
		1,
		1,
		1,
		0.2
	}
}
local s55 = 3

local function fn17()
	return 1
end

local function fn18(a1, a2, a3, a4, a5, a6)
	local v1 = fn17()
	local v7 = math.max(1, math.floor((s55 or 3) / v1 + 0.5))
	local v8 = math.min(math.floor(a3 / (2 * v1)), math.floor(a4 / (2 * v1)))

	if v8 < 1 then
		v8 = 1
	end

	if v8 < v7 then
		v7 = v8
	end

	local v9 = v7 * v1

	if a5 then
		love.graphics.setColor(a5[1], a5[2], a5[3], a5[4] or 1)
	end

	if a4 - 2 * v9 > 0 then
		love.graphics.rectangle("fill", fn16(a1 + v9), fn16(a2 + v9), fn16(a3 - 2 * v9), fn16(a4 - 2 * v9))
	end

	if a4 - 2 * v9 > 0 then
		love.graphics.rectangle("fill", fn16(a1), fn16(a2 + v9), fn16(v9), fn16(a4 - 2 * v9))
		love.graphics.rectangle("fill", fn16(a1 + a3 - v9), fn16(a2 + v9), fn16(v9), fn16(a4 - 2 * v9))
	end

	for i2 = 0, v7 - 1 do
		local v10 = v9 - (i2 + 1) * v1

		if v10 < 0 then
			v10 = 0
		end

		local v11 = a3 - 2 * v10

		if v11 > 0 then
			love.graphics.rectangle("fill", fn16(a1 + v10), fn16(a2 + i2 * v1), fn16(v11), fn16(v1))
			love.graphics.rectangle("fill", fn16(a1 + v10), fn16(a2 + a4 - (i2 + 1) * v1), fn16(v11), fn16(v1))
		end
	end

	if a6 then
		love.graphics.setColor(a6[1], a6[2], a6[3], a6[4] or 1)

		local v12 = v1

		for i3 = 0, v7 - 1 do
			local v13 = v9 - (i3 + 1) * v1

			if v13 < 0 then
				v13 = 0
			end

			if i3 ~= 0 then
				love.graphics.rectangle("fill", fn16(a1 + v13), fn16(a2 + i3 * v1), fn16(v12), fn16(v12))
				love.graphics.rectangle("fill", fn16(a1 + a3 - v13 - v12), fn16(a2 + i3 * v1), fn16(v12), fn16(v12))
				love.graphics.rectangle("fill", fn16(a1 + v13), fn16(a2 + a4 - (i3 + 1) * v1), fn16(v12), fn16(v12))
				love.graphics.rectangle("fill", fn16(a1 + a3 - v13 - v12), fn16(a2 + a4 - (i3 + 1) * v1), fn16(v12), fn16(v12))
			else
				local v14 = a3 - 2 * v13

				if v14 > 0 then
					love.graphics.rectangle("fill", fn16(a1 + v13), fn16(a2 + i3 * v1), fn16(v14), fn16(v12))
					love.graphics.rectangle("fill", fn16(a1 + v13), fn16(a2 + a4 - (i3 + 1) * v1), fn16(v14), fn16(v12))
				end
			end
		end

		local v15 = a4 - 2 * v9

		if v15 > 0 then
			love.graphics.rectangle("fill", fn16(a1), fn16(a2 + v9), fn16(v12), fn16(v15))
			love.graphics.rectangle("fill", fn16(a1 + a3 - v12), fn16(a2 + v9), fn16(v12), fn16(v15))
		end
	end
end

local s56
local s57 = {
	maxhp = {
		cost = 1,
		descKey = "upgrade_maxhp_desc",
		nameKey = "upgrade_maxhp_name",
		nodeId = "A01",
		stat = "5 -> 6"
	},
	maxhp2 = {
		descKey = "upgrade_maxhp2_desc",
		statKey = "upgrade_maxhp2_stat",
		cost = 22,
		nameKey = "upgrade_maxhp2_name",
		nodeId = "A11",
		stat = "6 -> 7"
	},
	noviceshield = {
		descKey = "upgrade_noviceshield_desc",
		statKey = "upgrade_noviceshield_stat",
		cost = 4,
		nameKey = "upgrade_noviceshield_name",
		nodeId = "A03",
		stat = "First life loss 0 -> 1"
	},
	startgold = {
		descKey = "upgrade_startgold_desc",
		statKey = "upgrade_startgold_stat",
		cost = 2,
		nameKey = "upgrade_startgold_name",
		nodeId = "A02",
		stat = "Starting {gold.png} 450 -> 500"
	},
	startingmerccontract = {
		unlockCoreKey = "MercContract",
		descKey = "upgrade_startingmerccontract_desc",
		cost = 12,
		nameKey = "upgrade_startingmerccontract_name",
		nodeId = "A07",
		stat = "startingmerccontract 0 -> 1"
	},
	comebackspin = {
		descKey = "upgrade_comebackspin_desc",
		statKey = "upgrade_comebackspin_stat",
		cost = 20,
		nameKey = "upgrade_comebackspin_name",
		nodeId = "A06",
		stat = "First spin guaranteed win"
	},
	gateheal = {
		descKey = "upgrade_gateheal_desc",
		statKey = "upgrade_gateheal_stat",
		cost = 48,
		nameKey = "upgrade_gateheal_name",
		nodeId = "A09",
		stat = "Life recovery"
	},
	comebackgold = {
		descKey = "upgrade_comebackgold_desc",
		statKey = "upgrade_comebackgold_stat",
		cost = 9,
		nameKey = "upgrade_comebackgold_name",
		nodeId = "A05",
		stat = "After defeat {gold.png} 0 -> 100"
	},
	startgold2 = {
		descKey = "upgrade_startgold2_desc",
		statKey = "upgrade_startgold2_stat",
		cost = 7,
		nameKey = "upgrade_startgold2_name",
		nodeId = "A04",
		stat = "Starting {gold.png} 500 -> 550"
	},
	slotnudge = {
		descKey = "upgrade_slotnudge_desc",
		statKey = "upgrade_slotnudge_stat",
		cost = 3,
		nameKey = "upgrade_slotnudge_name",
		nodeId = "B02",
		stat = "Nudge spin cost reduction"
	},
	interest = {
		descKey = "upgrade_interest_desc",
		statKey = "upgrade_interest_stat",
		cost = 8,
		nameKey = "upgrade_interest_name",
		nodeId = "B03",
		stat = "Interest 0 -> 50"
	},
	dormantpower = {
		descKey = "upgrade_dormantpower_desc",
		statKey = "upgrade_dormantpower_stat",
		cost = 12,
		nameKey = "upgrade_dormantpower_name",
		nodeId = "B04",
		stat = "awakeningUnlocked 0 -> 1"
	},
	growthbranch = {
		descKey = "upgrade_growthbranch_desc",
		statKey = "upgrade_growthbranch_stat",
		cost = 45,
		nameKey = "upgrade_growthbranch_name",
		nodeId = "B05",
		stat = "promotionTraitChoice 0 -> 1"
	},
	factionsynergy = {
		descKey = "upgrade_factionsynergy_desc",
		statKey = "upgrade_factionsynergy_stat",
		cost = 60,
		nameKey = "upgrade_factionsynergy_name",
		nodeId = "B10",
		stat = "factionSynergyUnlocked 0 -> 1"
	},
	slotodds = {
		descKey = "upgrade_slotodds_desc",
		statKey = "upgrade_slotodds_stat",
		cost = 1,
		nameKey = "upgrade_slotodds_name",
		nodeId = "S01",
		stat = "Locked -> Unsealed"
	},
	slotadvanced = {
		descKey = "upgrade_slotadvanced_desc",
		statKey = "upgrade_slotadvanced_stat",
		cost = 4,
		nameKey = "upgrade_slotadvanced_name",
		nodeId = "R01",
		stat = "怨좉툒 0% -> 5%"
	},
	slotadvanced2 = {
		descKey = "upgrade_slotadvanced2_desc",
		statKey = "upgrade_slotadvanced2_stat",
		cost = 12,
		nameKey = "upgrade_slotadvanced2_name",
		nodeId = "R02",
		stat = "Advanced 5% -> 10%"
	},
	slotadvanced3 = {
		descKey = "upgrade_slotadvanced3_desc",
		statKey = "upgrade_slotadvanced3_stat",
		cost = 28,
		nameKey = "upgrade_slotadvanced3_name",
		nodeId = "R03",
		stat = "Advanced 10% -> 15%"
	},
	slotrare = {
		nameKey = "upgrade_slotrare_name",
		statKey = "upgrade_slotrare_stat",
		cost = 70,
		stat = "Rare 0% -> 2%",
		descKey = "upgrade_slotrare_desc",
		reqFull = true,
		reqDiff = 2,
		reqStage = 2,
		nodeId = "R04"
	},
	corereroll = {
		descKey = "upgrade_corereroll_desc",
		statKey = "upgrade_corereroll_stat",
		cost = 10,
		nameKey = "upgrade_corereroll_name",
		nodeId = "K01",
		stat = "Free reroll 0 -> 1"
	},
	firstcorespin = {
		descKey = "upgrade_firstcorespin_desc",
		statKey = "upgrade_firstcorespin_stat",
		cost = 30,
		nameKey = "upgrade_firstcorespin_name",
		nodeId = "K02",
		stat = "First core required spins 0 -> -1"
	},
	firstcoreuncommon = {
		descKey = "upgrade_firstcoreuncommon_desc",
		statKey = "upgrade_firstcoreuncommon_stat",
		cost = 60,
		nameKey = "upgrade_firstcoreuncommon_name",
		nodeId = "K03",
		stat = "Uncommon core appears"
	},
	shopreroll = {
		descKey = "upgrade_shopreroll_desc",
		statKey = "upgrade_shopreroll_stat",
		cost = 6,
		nameKey = "upgrade_shopreroll_name",
		nodeId = "M01",
		stat = "Shop reroll discount 0 -> 1"
	},
	iteminventory = {
		descKey = "upgrade_iteminventory_desc",
		statKey = "upgrade_iteminventory_stat",
		cost = 45,
		nameKey = "upgrade_iteminventory_name",
		nodeId = "M03",
		stat = "Item slots 6 -> 7"
	},
	itemrefund = {
		descKey = "upgrade_itemrefund_desc",
		statKey = "upgrade_itemrefund_stat",
		cost = 35,
		nameKey = "upgrade_itemrefund_name",
		nodeId = "M04",
		stat = "Refund rate 50% -> 80%"
	},
	iteminventory2 = {
		descKey = "upgrade_iteminventory2_desc",
		statKey = "upgrade_iteminventory2_stat",
		cost = 160,
		nameKey = "upgrade_iteminventory2_name",
		nodeId = "M12",
		stat = "Item slots 7 -> 8"
	},
	itemresearch = {
		statKey = "upgrade_itemresearch_stat",
		descKey = "upgrade_itemresearch_desc",
		stat = "2 specialist items added",
		nameKey = "upgrade_itemresearch_name",
		cost = 24,
		nodeId = "M05",
		hidden = true
	},
	shoppin = {
		statKey = "upgrade_shoppin_stat",
		descKey = "upgrade_shoppin_desc",
		stat = "Pin product",
		nameKey = "upgrade_shoppin_name",
		cost = 30,
		nodeId = "M02",
		hidden = true
	},
	maxunit = {
		cost = 6,
		descKey = "upgrade_maxunit_desc",
		nameKey = "upgrade_maxunit_name",
		nodeId = "B01",
		stat = "5 -> 6"
	},
	maxunit2 = {
		descKey = "upgrade_maxunit2_desc",
		statKey = "upgrade_maxunit2_stat",
		cost = 70,
		nameKey = "upgrade_maxunit2_name",
		nodeId = "B06",
		stat = "6 -> 7"
	},
	maxunit3 = {
		descKey = "upgrade_maxunit3_desc",
		statKey = "upgrade_maxunit3_stat",
		cost = 180,
		nameKey = "upgrade_maxunit3_name",
		nodeId = "B09",
		stat = "7 -> 8"
	}
}

local function fn19(a1, a2, a3, a4, a5, a6, a7)
	local v1 = {
		nodeId = a2,
		nameKey = "upgrade_" .. a1 .. "_name",
		descKey = "upgrade_" .. a1 .. "_desc",
		statKey = "upgrade_" .. a1 .. "_stat",
		stat = a7.stat,
		cost = a4,
		parent = a3,
		posX = a5,
		posY = a6,
		maxedGrade = a7.grade,
		maxedValue = a7.value,
		reqStage = a7.reqStage,
		reqDiff = a7.reqDiff,
		reqFull = a7.reqFull
	}

	s57[a1] = v1
end

fn19("slotrare2", "R05", "slotrare", 100, -140, -300, {
	value = "3%",
	grade = "rare",
	stat = "Rare 2% -> 3%"
})
fn19("slotrare3", "R06", "slotrare2", 140, -200, -360, {
	value = "4.5%",
	grade = "rare",
	stat = "Rare 3% -> 4.5%"
})
fn19("slotlegend", "R07", "slotrare", 120, -80, -320, {
	value = "0.1%",
	reqFull = true,
	reqDiff = 1,
	reqStage = 4,
	grade = "legendary",
	stat = "Legendary 0% -> 0.1%"
})
fn19("slotlegend2", "R08", "slotlegend", 170, -140, -380, {
	value = "0.2%",
	grade = "legendary",
	stat = "Legendary 0.1% -> 0.2%"
})
fn19("slotlegend3", "R09", "slotlegend2", 230, -200, -440, {
	value = "0.4%",
	grade = "legendary",
	stat = "Legendary 0.2% -> 0.4%"
})
fn19("slotprism", "R10", "slotlegend", 200, -80, -400, {
	value = "0.02%",
	reqFull = true,
	reqDiff = 1,
	reqStage = 5,
	grade = "prism",
	stat = "Prism 0% -> 0.02%"
})
fn19("slotprism2", "R11", "slotprism", 280, -140, -460, {
	value = "0.05%",
	grade = "prism",
	stat = "Prism 0.02% -> 0.05%"
})
fn19("slotprism3", "R12", "slotprism2", 380, -200, -520, {
	value = "0.1%",
	grade = "prism",
	stat = "Prism 0.05% -> 0.1%"
})
fn19("fatestone", "F01", "slotlegend", 90, 0, -400, {
	stat = "Locked -> Unlocked"
})
fn19("stonetwin", "F02", "fatestone", 45, 60, -460, {
	stat = "Locked -> Unlocked"
})
fn19("stonebreeze", "F03", "stonetwin", 90, 120, -520, {
	reqStage = 5,
	reqDiff = 2,
	stat = "Locked -> Unlocked"
})
fn19("stoneomen", "F04", "stonebreeze", 120, 180, -580, {
	reqStage = 5,
	reqDiff = 2,
	stat = "Locked -> Unlocked"
})
fn19("stonespecial", "F05", "fatestone", 70, 80, -400, {
	stat = "Locked -> Unlocked"
})
fn19("stonemastery", "F06", "stonespecial", 130, 140, -460, {
	reqStage = 5,
	reqDiff = 2,
	stat = "Locked -> Unlocked"
})
fn19("stonerift", "F07", "stonemastery", 170, 200, -520, {
	reqStage = 5,
	reqDiff = 2,
	stat = "Locked -> Unlocked"
})
fn19("stoneconstellation", "F08", "fatestone", 110, 0, -480, {
	stat = "Locked -> Unlocked"
})
fn19("stonesanctum", "F09", "stoneconstellation", 180, 60, -540, {
	reqStage = 5,
	reqDiff = 2,
	stat = "Locked -> Unlocked"
})
fn19("stonegambit", "F10", "stonesanctum", 230, 120, -600, {
	reqStage = 5,
	reqDiff = 2,
	stat = "Locked -> Unlocked"
})

for k, v in pairs(s57) do
	if v.parent then
		fn12(k)
	end
end

local s58 = {
	item = function(a1)
		return "item.name." .. a1.id, "item.effect." .. a1.id .. ".1"
	end,
	core = function(a1)
		return "core.name." .. a1.key, "core.desc." .. a1.key
	end,
	trait = function(a1)
		return "random_option.name." .. a1.id, "random_option.effect." .. a1.id
	end,
	machine = function(a1)
		return "machine_" .. a1.id .. "_name", "machine_" .. a1.id .. "_desc"
	end,
	faction = function(a1)
		return "faction." .. a1.id, nil
	end
}
local s59 = {
	core = "upgrade_unlock_label",
	item = "upgrade_unlock_item_label",
	trait = "upgrade_unlock_trait_label"
}

local function fn20(a1, a2, a3, a4, a5, a6, a7, unit)
	local v1 = {
		stat = "Locked -> Unlocked",
		tree2 = true,
		nodeId = a2,
		cost = a4,
		parent = a3,
		posX = a5,
		posY = a6
	}

	if a7 then
		v1.reqStage, v1.reqDiff = a7[1], a7[2]

		if a7[1] >= 2 then
			v1.reqNoDemo = true
		end
	end

	if unit then
		v1.unlock = unit
		v1.wideTooltip = true
		v1.nameKey, v1.descKey = s58[unit.kind](unit)
		v1.statKey = "upgrade_unlock_" .. unit.kind .. "_stat"

		if unit.kind == "faction" then
			v1.descKey = "upgrade_unlock_faction_desc"
			v1.descNamed = true
		elseif unit.kind == "machine" then
			v1.nameKey = "upgrade_unlock_machine_" .. unit.id .. "_name"
			v1.descNameKey = "machine_" .. unit.id .. "_name"
			v1.descKey = "upgrade_unlock_machine_" .. unit.id .. "_desc"
			v1.descNamed = true
		end

		if s59[unit.kind] then
			v1.unlockSection = {
				labelKey = s59[unit.kind],
				nameKey = v1.nameKey,
				descKey = v1.descKey,
				dropLevel = unit.kind == "item"
			}
			v1.descKey = "upgrade_unlock_" .. unit.kind .. "_desc"
		end
	else
		v1.nameKey = "upgrade_" .. a1 .. "_name"
		v1.descKey = "upgrade_" .. a1 .. "_desc"
		v1.statKey = "upgrade_" .. a1 .. "_stat"
	end

	s57[a1] = v1
	s2[a1] = "src/sprites/icons/menu/upgrade/placeholder/" .. a1 .. ".png"

	fn12(a1)
end

fn20("corereroll2", "K04", "corereroll", 24, -80, -160, {
	1,
	2
}, nil)
fn20("unlock_core_31", "C31", "corereroll", 8, -160, -80, nil, {
	kind = "core",
	key = "GoldTooth",
	id = "31"
})
fn20("unlock_core_28", "C28", "unlock_core_31", 8, -220, -140, nil, {
	kind = "core",
	key = "ChaliceGreed",
	id = "28"
})
fn20("unlock_core_29", "C29", "unlock_core_28", 12, -280, -200, {
	1,
	2
}, {
	kind = "core",
	key = "JokerGrin",
	id = "29"
})
fn20("unlock_core_27", "C27", "unlock_core_29", 14, -340, -260, {
	1,
	2
}, {
	kind = "core",
	key = "WitchTorch",
	id = "27"
})
fn20("unlock_core_19", "C19", "unlock_core_31", 12, -240, -80, nil, {
	kind = "core",
	key = "BlackNote",
	id = "19"
})
fn20("unlock_core_20", "C20", "unlock_core_19", 12, -300, -140, nil, {
	kind = "core",
	key = "ResonantAnvil",
	id = "20"
})
fn20("unlock_core_21", "C21", "unlock_core_20", 20, -360, -200, {
	1,
	2
}, {
	kind = "core",
	key = "CrookedFang",
	id = "21"
})
fn20("unlock_core_25", "C25", "unlock_core_21", 40, -420, -260, {
	2,
	2
}, {
	kind = "core",
	key = "TricksterCube",
	id = "25"
})
fn20("unlock_core_24", "C24", "unlock_core_25", 40, -480, -320, {
	2,
	2
}, {
	kind = "core",
	key = "MagicLamp",
	id = "24"
})
fn20("unlock_core_30", "C30", "unlock_core_24", 45, -540, -380, {
	2,
	2
}, {
	kind = "core",
	key = "FourLeafClover",
	id = "30"
})
fn20("unlock_core_26", "C26", "unlock_core_30", 60, -600, -440, {
	3,
	2
}, {
	kind = "core",
	key = "HammerOfFate",
	id = "26"
})
fn20("unlock_core_22", "C22", "unlock_core_19", 40, -320, -80, {
	1,
	2
}, {
	kind = "core",
	key = "Wildcard",
	id = "22"
})
fn20("unlock_core_23", "C23", "unlock_core_22", 45, -380, -140, {
	1,
	2
}, {
	kind = "core",
	key = "GoldenLever",
	id = "23"
})
fn20("unlock_core_32", "C32", "unlock_core_23", 150, -440, -200, {
	4,
	2
}, {
	kind = "core",
	key = "EchoShell",
	id = "32"
})
fn20("secondcoreuncommon", "K05", "firstcoreuncommon", 80, -300, -20, {
	3,
	2
}, nil)
fn20("corefav", "K06", "corereroll2", 20, -160, -160, {
	1,
	2
}, nil)

s57.corefav.reqNoDemo = true

fn20("corefav2", "K07", "corereroll2", 150, -140, -220, {
	5,
	2
}, nil)
fn20("mercextend", "A12", "startingmerccontract", 18, -280, 120, {
	1,
	2
}, nil)
fn20("startessence", "A13", "maxhp", 30, -140, 60, {
	2,
	2
}, nil)
fn20("wingold", "A14", "interest", 45, -340, 180, {
	2,
	2
}, nil)
fn20("lastspin", "A15", "wingold", 70, -420, 180, {
	3,
	2
}, nil)
fn20("comebackgold2", "A16", "comebackgold", 35, -120, 280, {
	2,
	2
}, nil)
fn20("unlock_item_07", "I07", "shopreroll", 5, 160, -80, nil, {
	kind = "item",
	id = "07"
})
fn20("unlock_item_08", "I08", "unlock_item_07", 8, 240, -80, {
	1,
	2
}, {
	kind = "item",
	id = "08"
})
fn20("unlock_item_37", "I37", "unlock_item_08", 10, 320, -80, {
	1,
	2
}, {
	kind = "item",
	id = "37"
})
fn20("unlock_item_17", "I17", "unlock_item_08", 24, 300, -140, {
	2,
	2
}, {
	kind = "item",
	id = "17"
})
fn20("unlock_item_27", "I27", "unlock_item_17", 50, 360, -200, {
	3,
	2
}, {
	kind = "item",
	id = "27"
})
fn20("unlock_item_24", "I24", "unlock_item_27", 80, 420, -260, {
	4,
	2
}, {
	kind = "item",
	id = "24"
})
fn20("unlock_item_11", "I11", "unlock_item_37", 28, 380, -140, {
	2,
	2
}, {
	kind = "item",
	id = "11"
})
fn20("unlock_item_40", "I40", "unlock_item_11", 28, 440, -200, {
	2,
	2
}, {
	kind = "item",
	id = "40"
})
fn20("unlock_item_28", "I28", "unlock_item_40", 55, 500, -260, {
	3,
	2
}, {
	kind = "item",
	id = "28"
})
fn20("unlock_item_45", "I45", "unlock_item_28", 160, 560, -320, {
	4,
	2
}, {
	kind = "item",
	id = "45"
})
fn20("unlock_item_23", "I23", "unlock_item_37", 55, 400, -80, {
	3,
	2
}, {
	kind = "item",
	id = "23"
})
fn20("unlock_item_48", "I48", "unlock_item_23", 140, 460, -140, {
	4,
	2
}, {
	kind = "item",
	id = "48"
})
fn20("shopdiscount", "M06", "itemrefund", 50, 280, -200, {
	3,
	2
}, nil)
fn20("unlock_core_38", "C38", "slotnudge", 5, -280, 40, nil, {
	kind = "core",
	key = "GreedyPearl",
	id = "38"
})
fn20("unlock_core_36", "C36", "unlock_core_38", 10, -360, 40, {
	1,
	2
}, {
	kind = "core",
	key = "ReverseAxis",
	id = "36"
})
fn20("unlock_core_37", "C37", "unlock_core_36", 12, -440, 40, {
	1,
	2
}, {
	kind = "core",
	key = "CycleBell",
	id = "37"
})
fn20("unlock_core_39", "C39", "unlock_core_35", 36, -580, 100, {
	2,
	2
}, {
	kind = "core",
	key = "JesterCandle",
	id = "39"
})
fn20("unlock_core_40", "C40", "unlock_core_39", 110, -660, 100, {
	3,
	2
}, {
	kind = "core",
	key = "GoldenCrest",
	id = "40"
})
fn20("unlock_core_35", "C35", "unlock_core_37", 16, -500, 100, {
	1,
	2
}, {
	kind = "core",
	key = "ReboundAxis",
	id = "35"
})
fn20("blastmachine", "X01", "slotodds", 60, 80, 0, {
	2,
	2
}, {
	kind = "machine",
	id = "blast"
})
fn20("unlock_core_43", "C43", "blastmachine", 20, 160, 0, {
	2,
	2
}, {
	kind = "core",
	key = "BlastCart",
	id = "43"
})
fn20("unlock_core_44", "C44", "unlock_core_43", 20, 240, 0, {
	2,
	2
}, {
	kind = "core",
	key = "UpdraftFeather",
	id = "44"
})
fn20("unlock_core_45", "C45", "unlock_core_44", 22, 320, 0, {
	2,
	2
}, {
	kind = "core",
	key = "SporeShroom",
	id = "45"
})
fn20("unlock_core_46", "C46", "unlock_core_45", 50, 380, 60, {
	3,
	2
}, {
	kind = "core",
	key = "ArsonistLighter",
	id = "46"
})
fn20("unlock_core_47", "C47", "unlock_core_46", 55, 460, 60, {
	3,
	2
}, {
	kind = "core",
	key = "PowderKeg",
	id = "47"
})
fn20("unlock_core_48", "C48", "unlock_core_47", 150, 540, 60, {
	4,
	2
}, {
	kind = "core",
	key = "Burstberry",
	id = "48"
})
fn20("blastmastery", "X02", "blastmachine", 30, 140, 60, {
	2,
	2
}, nil)
fn20("unlock_trait_23", "T23", "dormantpower", 12, 260, 180, {
	1,
	2
}, {
	kind = "trait",
	id = "23"
})
fn20("unlock_trait_11", "T11", "unlock_trait_23", 24, 340, 180, {
	2,
	2
}, {
	kind = "trait",
	id = "11"
})
fn20("unlock_trait_25", "T25", "unlock_trait_11", 28, 420, 180, {
	2,
	2
}, {
	kind = "trait",
	id = "25"
})
fn20("unlock_trait_28", "T28", "unlock_trait_25", 40, 500, 180, {
	3,
	2
}, {
	kind = "trait",
	id = "28"
})
fn20("unlock_trait_26", "T26", "unlock_trait_28", 130, 580, 180, {
	4,
	2
}, {
	kind = "trait",
	id = "26"
})
fn20("unlock_trait_29", "T29", "unlock_trait_23", 28, 260, 260, {
	2,
	2
}, {
	kind = "trait",
	id = "29"
})
fn20("unlock_trait_32", "T32", "unlock_trait_29", 48, 340, 260, {
	3,
	2
}, {
	kind = "trait",
	id = "32"
})
fn20("unlock_faction_arcane", "P01", "factionsynergy", 40, 0, 200, {
	2,
	2
}, {
	kind = "faction",
	id = "arcane"
})
fn20("unlock_faction_abyss", "P02", "unlock_faction_arcane", 70, 0, 280, {
	3,
	2
}, {
	kind = "faction",
	id = "abyss"
})
fn20("unlock_faction_undead", "P03", "unlock_faction_abyss", 70, 0, 360, {
	3,
	2
}, {
	kind = "faction",
	id = "undead"
})
fn20("unlock_faction_celestial", "P04", "unlock_faction_undead", 120, 0, 440, {
	4,
	1
}, {
	kind = "faction",
	id = "celestial"
})
fn20("questreroll", "F11", "fatestone", 60, -60, -460, {
	4,
	2
}, nil)
fn20("stoneshop", "F12", "fatestone", 60, 60, -340, {
	5,
	1
}, nil)
fn20("stoneshop2", "F13", "stoneshop", 150, 140, -340, {
	5,
	2
}, nil)

s2.stoneshop = "src/sprites/icons/menu/upgrade/46stoneshop.png"
s2.stoneshop2 = "src/sprites/icons/menu/upgrade/47stoneshop2.png"
s2.questreroll = "src/sprites/icons/menu/upgrade/48questreroll.png"
s2.secondcoreuncommon = "src/sprites/icons/menu/upgrade/49secondcoreuncommon.png"
s2.corereroll2 = "src/sprites/icons/menu/upgrade/50corereroll2.png"
s2.comebackgold2 = "src/sprites/icons/menu/upgrade/51comebackgold2.png"
s2.mercextend = "src/sprites/icons/menu/upgrade/52mercextend.png"
s2.corefav = "src/sprites/icons/menu/upgrade/108corefav.png"
s2.corefav2 = "src/sprites/icons/menu/upgrade/109corefav2.png"
s2.unlock_faction_arcane = "src/sprites/icons/menu/upgrade/53factionarcane.png"
s2.unlock_faction_abyss = "src/sprites/icons/menu/upgrade/54factionabyss.png"
s2.unlock_faction_undead = "src/sprites/icons/menu/upgrade/55factionundead.png"
s2.unlock_faction_celestial = "src/sprites/icons/menu/upgrade/56factioncelestial.png"

for k2, v2 in pairs({
	["31"] = "69coregoldtooth",
	["25"] = "63coretrickstercube",
	["40"] = "76coregoldencrest",
	["26"] = "64corehammeroffate",
	["22"] = "60corewildcard",
	["21"] = "59corecrookedfang",
	["36"] = "72corereverseaxis",
	["20"] = "58coreresonantanvil",
	["23"] = "61coregoldenlever",
	["32"] = "70coreechoshell",
	["38"] = "74coregreedypearl",
	["28"] = "66corechalicegreed",
	["43"] = "77coreblastcart",
	["19"] = "57coreblacknote",
	["44"] = "78coreupdraftfeather",
	["37"] = "73corecyclebell",
	["46"] = "80corearsonistlighter",
	["27"] = "65corewitchtorch",
	["47"] = "81corepowderkeg",
	["48"] = "82coreburstberry",
	["45"] = "79coresporeshroom",
	["29"] = "67corejokergrin",
	["35"] = "71corereboundaxis",
	["30"] = "68corefourleafclover",
	["24"] = "62coremagiclamp",
	["39"] = "75corejestercandle"
}) do
	s2["unlock_core_" .. k2] = "src/sprites/icons/menu/upgrade/" .. v2 .. ".png"
end

for k3, v3 in pairs({
	["25"] = "85traitpredatoryinstinct",
	["28"] = "86traitrapidstrikes",
	["11"] = "84traitallydeath",
	["26"] = "87traitversatile",
	["29"] = "88traitanchoredstance",
	["23"] = "83traitcalculatedluck",
	["32"] = "89traitheavyweight"
}) do
	s2["unlock_trait_" .. k3] = "src/sprites/icons/menu/upgrade/" .. v3 .. ".png"
end

s2.blastmachine = "src/sprites/icons/menu/upgrade/90blastmachine.png"
s2.blastmastery = "src/sprites/icons/menu/upgrade/91blastmastery.png"

for k4, v4 in pairs({
	["11"] = "98itemhealingspring",
	["27"] = "96itemtunnel",
	["40"] = "99itemmagiccircle",
	["08"] = "93itemcursedmushroom",
	["45"] = "101itempeddlerspack",
	["07"] = "92itemdustcloak",
	["23"] = "102itemoverflowingchalice",
	["48"] = "103itemburningheart",
	["28"] = "97itemreapershourglass",
	["17"] = "95itemricochetstone",
	["24"] = "100itemguardiantotem",
	["37"] = "94itemshieldmanual"
}) do
	s2["unlock_item_" .. k4] = "src/sprites/icons/menu/upgrade/" .. v4 .. ".png"
end

s2.startessence = "src/sprites/icons/menu/upgrade/104startessence.png"
s2.wingold = "src/sprites/icons/menu/upgrade/105wingold.png"
s2.shopdiscount = "src/sprites/icons/menu/upgrade/106shopdiscount.png"
s2.lastspin = "src/sprites/icons/menu/upgrade/107lastspin.png"

fn20("codex", "D01", "slotodds", 3, -80, 0, nil, nil)

s57.codex.reqFullEdition = true
s2.codex = "src/sprites/icons/menu/upgrade/49codex.png"

fn20("battlespeed3", "D02", "maxunit3", 60, 200, 200, {
	6,
	1
}, nil)

s2.battlespeed3 = "src/sprites/icons/menu/upgrade/110battlespeed3.png"
s57.factionsynergy.parent = "slotodds"
s57.factionsynergy.posX, s57.factionsynergy.posY = 0, 80
s57.factionsynergy.cost = 15

for k5, v5 in pairs({
	slotnudge = {
		"firstcorespin",
		-200,
		40
	},
	interest = {
		"startgold2",
		-260,
		180
	},
	dormantpower = {
		"maxunit2",
		200,
		120
	},
	growthbranch = {
		"maxunit",
		60,
		140
	},
	itemrefund = {
		"unlock_item_07",
		220,
		-140
	}
}) do
	s57[k5].parent, s57[k5].posX, s57[k5].posY = v5[1], v5[2], v5[3]
end

s57.firstcorespin.posX, s57.firstcorespin.posY = -140, -20
s57.firstcoreuncommon.posX, s57.firstcoreuncommon.posY = -220, -20

local s60 = {}

for k6, v6 in pairs(s57) do
	local unlock = v6.unlock

	if unlock then
		s60[unlock.kind] = s60[unlock.kind] or {}
		s60[unlock.kind][unlock.id] = k6
	end
end

M._unlockNodeFor = s60
M._demoCoreNodes = {}

for j, item in ipairs({
	"19",
	"20",
	"21",
	"22",
	"23",
	"35"
}) do
	M._demoCoreNodes[#M._demoCoreNodes + 1] = s60.core[item]
end

function M.isEditionLocked(self)
	if not self then
		return false
	end

	if self.reqNoDemo and _G.GameEditionMode == "demo" then
		return true
	end

	return self.reqFullEdition == true and (_G.GameEditionMode == "demo" or _G.GameEditionMode == "semi_demo")
end

local function fn21()
	local stageSelect = Mainmenu and Mainmenu.stageSelect
	local clearedDifficulties = stageSelect and stageSelect.clearedDifficulties

	return clearedDifficulties and clearedDifficulties[1] and clearedDifficulties[1][1] == true
end

local function fn22()
	local stageSelect = Mainmenu and Mainmenu.stageSelect
	local clearedDifficulties = stageSelect and stageSelect.clearedDifficulties

	return clearedDifficulties and clearedDifficulties[3] and clearedDifficulties[3][2] == true
end

local function fn23(a1, a2)
	local stageSelect = Mainmenu and Mainmenu.stageSelect
	local clearedDifficulties = stageSelect and stageSelect.clearedDifficulties

	return clearedDifficulties and clearedDifficulties[a1] and clearedDifficulties[a1][a2] == true
end

local function fn24(a1)
	local v1 = s57 and s57[a1]

	if M.isEditionLocked(v1) then
		return false
	end

	if v1 and v1.reqStage then
		if v1.reqFull and _G.GameEditionMode ~= "full" then
			return false
		end

		return fn23(v1.reqStage, v1.reqDiff or 1) == true
	end

	if a1 == "slotadvanced" then
		return fn21()
	end

	if a1 == "itemresearch" then
		return false
	end

	if a1 == "shoppin" then
		return false
	end

	return true
end

local function fn25(a1)
	if not M.sectionRewardMet(a1) then
		return false
	end

	local v1 = s57[a1]

	if v1 and v1.parent then
		return s57[v1.parent] ~= nil and s57[v1.parent].maxed == true and fn24(a1)
	end

	if a1 == "noviceshield" then
		return s57.maxhp and s57.maxhp.maxed == true
	end

	if a1 == "startgold" then
		return s57.maxhp and s57.maxhp.maxed == true
	end

	if a1 == "startingmerccontract" then
		return s57.startgold and s57.startgold.maxed == true
	end

	if a1 == "comebackspin" then
		return s57.noviceshield and s57.noviceshield.maxed == true
	end

	if a1 == "gateheal" then
		return s57.comebackspin and s57.comebackspin.maxed == true
	end

	if a1 == "comebackgold" then
		return s57.startgold and s57.startgold.maxed == true
	end

	if a1 == "startgold2" then
		return s57.startgold and s57.startgold.maxed == true
	end

	if a1 == "maxhp2" then
		return s57.comebackgold and s57.comebackgold.maxed == true
	end

	if a1 == "maxunit2" then
		return s57.maxunit and s57.maxunit.maxed == true
	end

	if a1 == "maxunit3" then
		return s57.maxunit2 and s57.maxunit2.maxed == true
	end

	if a1 == "slotadvanced" then
		return s57.slotadvanced and s57.slotadvanced.maxed == true or fn24(a1)
	end

	if a1 == "slotadvanced2" then
		return s57.slotadvanced and s57.slotadvanced.maxed == true
	end

	if a1 == "slotadvanced3" then
		return s57.slotadvanced2 and s57.slotadvanced2.maxed == true
	end

	if a1 == "slotrare" then
		return s57.slotadvanced3 and s57.slotadvanced3.maxed == true and fn24(a1)
	end

	if a1 == "corereroll" then
		return s57.slotadvanced and s57.slotadvanced.maxed == true
	end

	if a1 == "firstcorespin" then
		return s57.corereroll and s57.corereroll.maxed == true
	end

	if a1 == "firstcoreuncommon" then
		return s57.firstcorespin and s57.firstcorespin.maxed == true
	end

	if a1 == "shopreroll" then
		return s57.slotadvanced and s57.slotadvanced.maxed == true
	end

	if a1 == "iteminventory" then
		return s57.shopreroll and s57.shopreroll.maxed == true
	end

	if a1 == "iteminventory2" then
		return s57.iteminventory and s57.iteminventory.maxed == true
	end

	if a1 == "itemresearch" then
		return s57.shopreroll and s57.shopreroll.maxed == true and fn24(a1)
	end

	if a1 == "shoppin" then
		return s57.shopreroll and s57.shopreroll.maxed == true and fn24(a1)
	end

	return true
end

local function fn26(a1)
	return a1 == "slotadvanced" or a1 == "itemresearch" or a1 == "shoppin" or s57[a1] ~= nil and (s57[a1].reqStage ~= nil or s57[a1].reqNoDemo == true or s57[a1].reqFullEdition == true)
end

local s61 = {
	"difficulty_easy",
	"difficulty_normal",
	"difficulty_hard"
}

local function fn27(a1, language)
	local v1 = s57[a1]

	if M.isEditionLocked(v1) then
		return Language.getText("full_version_hint", language)
	end

	if v1 and v1.reqStage then
		if v1.reqFull and _G.GameEditionMode ~= "full" then
			return Language.getText("full_version_hint", language)
		end

		return Language.getText("menu_stage_name_" .. tostring(v1.reqStage), language) .. " " .. Language.getText(s61[v1.reqDiff or 1] or "difficulty_easy", language) .. " " .. Language.getText("clear_label", language)
	end

	if a1 == "itemresearch" or a1 == "shoppin" then
		return Language.getText("full_version_hint", language)
	end

	if a1 == "slotadvanced" then
		return Language.getText("clear_open_forest_easy_hint", language)
	end

	return nil
end

local function fn28(a1, language)
	local v1 = s57[a1]

	if M.isEditionLocked(v1) then
		return nil
	end

	if v1 and v1.reqStage then
		if v1.reqFull and _G.GameEditionMode ~= "full" then
			return nil
		end

		return {
			{
				kind = "stage",
				text = Language.getText("menu_stage_name_" .. tostring(v1.reqStage), language)
			},
			{
				kind = "difficulty",
				text = Language.getText(s61[v1.reqDiff or 1] or "difficulty_easy", language)
			},
			{
				kind = "clear",
				text = Language.getText("clear_label", language)
			}
		}
	end

	if a1 == "itemresearch" or a1 == "shoppin" then
		return nil
	end

	if a1 == "slotadvanced" then
		return {
			{
				kind = "stage",
				text = Language.getText("menu_stage_name_1", language)
			},
			{
				kind = "difficulty",
				text = Language.getText("difficulty_easy", language)
			},
			{
				kind = "clear",
				text = Language.getText("clear_label", language)
			}
		}
	end

	return nil
end

local function fn29(maxed, a1)
	if maxed then
		return {
			stage = {
				fn15("#9EDFFF")
			},
			difficulty = {
				fn15("#6FAACC")
			},
			clear = {
				fn15("#C7F1FF")
			}
		}
	elseif a1 then
		return {
			stage = {
				fn15("#8DFFB2")
			},
			difficulty = {
				fn15("#D7FF7A")
			},
			clear = {
				fn15("#5FAF6F")
			}
		}
	end

	return {
		stage = {
			fn15("#FF9A9A")
		},
		difficulty = {
			fn15("#FFB05F")
		},
		clear = {
			fn15("#A84F5A")
		}
	}
end

function M.isPrismOpen()
	local function fn46(a1)
		return s57[a1] ~= nil and s57[a1].maxed == true
	end

	return _G.GameEditionMode == "full" and fn46("slotrare") and fn46("slotprism")
end

function M.applyUpgradeEffects()
	if Constants and Constants.slot then
		Constants.slot.winSuppressProb = 0
		Constants.slot.forceWinProb = 0
	end

	if Constants and Constants.unitGrades and Constants.unitGrades.probabilities then
		local probabilities = Constants.unitGrades.probabilities

		local function fn46(a1)
			return s57[a1] ~= nil and s57[a1].maxed == true
		end

		local v1 = _G.GameEditionMode == "full"
		local v7 = _G.GameEditionMode == "semi_demo" and 0.02 or 0
		local v8 = 0
		local v9 = 0

		if v1 and fn46("slotrare") then
			probabilities.advanced = 0.15
			v7 = fn46("slotrare3") and 0.045 or fn46("slotrare2") and 0.03 or 0.02

			if fn46("slotlegend") then
				v8 = fn46("slotlegend3") and 0.004 or fn46("slotlegend2") and 0.002 or 0.001
			end

			if fn46("slotprism") then
				v9 = fn46("slotprism3") and 0.001 or fn46("slotprism2") and 0.0005 or 0.0002
			end
		elseif fn46("slotadvanced3") then
			probabilities.advanced = 0.15
		elseif fn46("slotadvanced2") then
			probabilities.advanced = 0.1
		elseif fn46("slotadvanced") then
			probabilities.advanced = 0.05
		else
			probabilities.advanced = 0
		end

		probabilities.rare = v7
		probabilities.legendary = v8
		probabilities.prism = v9
		probabilities.normal = 1 - probabilities.advanced - v7 - v8 - v9

		local okLuck, Luck = pcall(require, "src.game.luck")

		if okLuck and type(Luck) == "table" and type(Luck.grade) == "table" and Luck.grade.setResearch then
			local v10 = 0

			if v1 and fn46("slotrare") and fn46("slotlegend") then
				v10 = fn46("slotlegend3") and 3 or fn46("slotlegend2") and 2 or 1
			end

			Luck.grade.setResearch({
				full = v1,
				rare = v1 and fn46("slotrare"),
				legendaryTier = v10
			})
		end
	end
end

M.applyUpgradeEffects()

function M.getUpgradeState()
	local seen = {}

	for k7, v7 in pairs(s57) do
		if v7.maxed then
			seen[k7] = true
		end
	end

	seen.__tree2 = true
	seen.__codex = true
	seen.__standRoll = M._standRoll or 0
	seen.__standSold = M._standSold and 1 or nil
	seen.__standCarry = M._standCarry and {
		unpack(M._standCarry)
	} or nil

	if M._coreFav then
		local v1 = {}
		local v8 = {}
		local v9 = false

		for i2 = 1, 2 do
			v1[i2] = M._coreFav[i2] or ""
			v8[i2] = M._coreFav[i2] and not M.isCoreFavoriteOn(i2) and 1 or 0
			v9 = v9 or v8[i2] == 1
		end

		seen.__coreFav = v1
		seen.__coreFavOff = v9 and v8 or nil
	end

	return seen
end

function M.setUpgradeState(self)
	if not self then
		return
	end

	M._sandboxUnlockRestore = nil

	if self.stonejester and self.stonespecial == nil then
		self.stonespecial = true
	end

	M._legacyTreeState = self.__tree2 ~= true
	M._standRoll = math.max(0, math.floor(tonumber(self.__standRoll) or 0))
	M._standSold = tonumber(self.__standSold) == 1 or nil
	M._standCarry = nil
	M._coreFav, M._coreFavOff = nil

	if type(self.__coreFav) == "table" then
		local v1 = {}
		local v10 = {}

		for i2 = 1, 2 do
			local coreFav = self.__coreFav[i2]

			v1[i2] = type(coreFav) == "string" and coreFav ~= "" and coreFav or nil
			v10[i2] = v1[i2] and type(self.__coreFavOff) == "table" and tonumber(self.__coreFavOff[i2]) == 1 or nil
		end

		M._coreFav, M._coreFavOff = v1, v10
	end

	if type(self.__standCarry) == "table" then
		local list3 = {}

		for i3, item2 in ipairs(self.__standCarry) do
			if type(item2) == "string" then
				list3[#list3 + 1] = item2
			end
		end

		M._standCarry = #list3 > 0 and list3 or nil
	end

	for k7, v7 in pairs(s57) do
		if not self[k7] then
			v7.maxed = false
		else
			v7.maxed = true
		end
	end

	if self.__codex ~= true and s57.codex and not s57.codex.maxed then
		for k8, v8 in pairs(s57) do
			if v8.maxed then
				s57.codex.maxed = true

				break
			end
		end
	end

	if not s57.slotodds.maxed then
		local v11 = fn12("maxunit")

		v11.revealed = false
		v11.unlockLineProgress = 0
		v11.isAppearing = false
		v11.isDisappearing = false
		v11.scaleX = 0
		v11.scaleY = 0

		local v12 = fn12("maxhp")

		v12.revealed = false
		v12.unlockLineProgress = 0
		v12.isAppearing = false
		v12.isDisappearing = false
		v12.scaleX = 0
		v12.scaleY = 0

		local v13 = fn12("noviceshield")

		v13.revealed = false
		v13.unlockLineProgress = 0
		v13.isAppearing = false
		v13.isDisappearing = false
		v13.scaleX = 0
		v13.scaleY = 0

		local v14 = fn12("startgold")

		v14.revealed = false
		v14.unlockLineProgress = 0
		v14.isAppearing = false
		v14.isDisappearing = false
		v14.scaleX = 0
		v14.scaleY = 0

		local v15 = fn12("comebackspin")

		v15.revealed = false
		v15.unlockLineProgress = 0
		v15.isAppearing = false
		v15.isDisappearing = false
		v15.scaleX = 0
		v15.scaleY = 0

		local v16 = fn12("gateheal")

		v16.revealed = false
		v16.unlockLineProgress = 0
		v16.isAppearing = false
		v16.isDisappearing = false
		v16.scaleX = 0
		v16.scaleY = 0

		local v17 = fn12("comebackgold")

		v17.revealed = false
		v17.unlockLineProgress = 0
		v17.isAppearing = false
		v17.isDisappearing = false
		v17.scaleX = 0
		v17.scaleY = 0

		local v18 = fn12("maxhp2")

		v18.revealed = false
		v18.unlockLineProgress = 0
		v18.isAppearing = false
		v18.isDisappearing = false
		v18.scaleX = 0
		v18.scaleY = 0

		local v19 = fn12("startgold2")

		v19.revealed = false
		v19.unlockLineProgress = 0
		v19.isAppearing = false
		v19.isDisappearing = false
		v19.scaleX = 0
		v19.scaleY = 0

		local v20 = fn12("slotnudge")

		v20.revealed = false
		v20.unlockLineProgress = 0
		v20.isAppearing = false
		v20.isDisappearing = false
		v20.scaleX = 0
		v20.scaleY = 0

		local v21 = fn12("preptime")

		v21.revealed = false
		v21.unlockLineProgress = 0
		v21.isAppearing = false
		v21.isDisappearing = false
		v21.scaleX = 0
		v21.scaleY = 0

		local v22 = fn12("maxunit2")

		v22.revealed = false
		v22.unlockLineProgress = 0
		v22.isAppearing = false
		v22.isDisappearing = false
		v22.scaleX = 0
		v22.scaleY = 0

		local v23 = fn12("maxunit3")

		v23.revealed = false
		v23.unlockLineProgress = 0
		v23.isAppearing = false
		v23.isDisappearing = false
		v23.scaleX = 0
		v23.scaleY = 0

		local v24 = fn12("interest")

		v24.revealed = false
		v24.unlockLineProgress = 0
		v24.isAppearing = false
		v24.isDisappearing = false
		v24.scaleX = 0
		v24.scaleY = 0

		local v25 = fn12("preptime2")

		v25.revealed = false
		v25.unlockLineProgress = 0
		v25.isAppearing = false
		v25.isDisappearing = false
		v25.scaleX = 0
		v25.scaleY = 0

		local v26 = fn12("preptimerdisabled")

		v26.revealed = false
		v26.unlockLineProgress = 0
		v26.isAppearing = false
		v26.isDisappearing = false
		v26.scaleX = 0
		v26.scaleY = 0

		local v27 = fn12("slotadvanced")

		v27.revealed = false
		v27.unlockLineProgress = 0
		v27.isAppearing = false
		v27.isDisappearing = false
		v27.scaleX = 0
		v27.scaleY = 0

		local v28 = fn12("slotadvanced2")

		v28.revealed = false
		v28.unlockLineProgress = 0
		v28.isAppearing = false
		v28.isDisappearing = false
		v28.scaleX = 0
		v28.scaleY = 0

		local v29 = fn12("corereroll")

		v29.revealed = false
		v29.unlockLineProgress = 0
		v29.isAppearing = false
		v29.isDisappearing = false
		v29.scaleX = 0
		v29.scaleY = 0

		local v30 = fn12("firstcorespin")

		v30.revealed = false
		v30.unlockLineProgress = 0
		v30.isAppearing = false
		v30.isDisappearing = false
		v30.scaleX = 0
		v30.scaleY = 0

		local v31 = fn12("firstcoreuncommon")

		v31.revealed = false
		v31.unlockLineProgress = 0
		v31.isAppearing = false
		v31.isDisappearing = false
		v31.scaleX = 0
		v31.scaleY = 0

		local v32 = fn12("shopreroll")

		v32.revealed = false
		v32.unlockLineProgress = 0
		v32.isAppearing = false
		v32.isDisappearing = false
		v32.scaleX = 0
		v32.scaleY = 0

		local v33 = fn12("iteminventory")

		v33.revealed = false
		v33.unlockLineProgress = 0
		v33.isAppearing = false
		v33.isDisappearing = false
		v33.scaleX = 0
		v33.scaleY = 0

		local v34 = fn12("itemrefund")

		v34.revealed = false
		v34.unlockLineProgress = 0
		v34.isAppearing = false
		v34.isDisappearing = false
		v34.scaleX = 0
		v34.scaleY = 0

		local v35 = fn12("iteminventory2")

		v35.revealed = false
		v35.unlockLineProgress = 0
		v35.isAppearing = false
		v35.isDisappearing = false
		v35.scaleX = 0
		v35.scaleY = 0

		local v36 = fn12("itemresearch")

		v36.revealed = false
		v36.unlockLineProgress = 0
		v36.isAppearing = false
		v36.isDisappearing = false
		v36.scaleX = 0
		v36.scaleY = 0

		local v37 = fn12("shoppin")

		v37.revealed = false
		v37.unlockLineProgress = 0
		v37.isAppearing = false
		v37.isDisappearing = false
		v37.scaleX = 0
		v37.scaleY = 0

		local v38 = fn12("slotadvanced3")

		v38.revealed = false
		v38.unlockLineProgress = 0
		v38.isAppearing = false
		v38.isDisappearing = false
		v38.scaleX = 0
		v38.scaleY = 0

		local v39 = fn12("slotrare")

		v39.revealed = false
		v39.unlockLineProgress = 0
		v39.isAppearing = false
		v39.isDisappearing = false
		v39.scaleX = 0
		v39.scaleY = 0
	else
		local v40 = fn12("maxunit")

		v40.revealed = true
		v40.unlockLineProgress = 1
		v40.isAppearing = false
		v40.scaleX = 1
		v40.scaleY = 1

		local v41 = fn12("maxhp")

		v41.revealed = true
		v41.unlockLineProgress = 1
		v41.isAppearing = false
		v41.scaleX = 1
		v41.scaleY = 1

		local v42 = fn12("noviceshield")
		local v43 = s57.maxhp and s57.maxhp.maxed == true

		v42.revealed = v43
		v42.unlockLineProgress = v43 and 1 or 0
		v42.isAppearing = false
		v42.scaleX = v43 and 1 or 0
		v42.scaleY = v43 and 1 or 0

		local v44 = fn12("startgold")

		v44.revealed = v43
		v44.unlockLineProgress = v43 and 1 or 0
		v44.isAppearing = false
		v44.scaleX = v43 and 1 or 0
		v44.scaleY = v43 and 1 or 0

		local v45 = fn12("comebackspin")
		local v46 = s57.noviceshield and s57.noviceshield.maxed == true

		v45.revealed = v46
		v45.unlockLineProgress = v46 and 1 or 0
		v45.isAppearing = false
		v45.scaleX = v46 and 1 or 0
		v45.scaleY = v46 and 1 or 0

		local v47 = fn12("gateheal")
		local v48 = s57.comebackspin and s57.comebackspin.maxed == true

		v47.revealed = v48
		v47.unlockLineProgress = v48 and 1 or 0
		v47.isAppearing = false
		v47.scaleX = v48 and 1 or 0
		v47.scaleY = v48 and 1 or 0

		local v49 = fn12("comebackgold")
		local v50 = s57.startgold and s57.startgold.maxed == true

		v49.revealed = v50
		v49.unlockLineProgress = v50 and 1 or 0
		v49.isAppearing = false
		v49.scaleX = v50 and 1 or 0
		v49.scaleY = v50 and 1 or 0

		local v51 = fn12("maxhp2")
		local v52 = s57.comebackgold and s57.comebackgold.maxed == true

		v51.revealed = v52
		v51.unlockLineProgress = v52 and 1 or 0
		v51.isAppearing = false
		v51.scaleX = v52 and 1 or 0
		v51.scaleY = v52 and 1 or 0

		local v53 = fn12("startgold2")

		v53.revealed = v50
		v53.unlockLineProgress = v50 and 1 or 0
		v53.isAppearing = false
		v53.scaleX = v50 and 1 or 0
		v53.scaleY = v50 and 1 or 0

		local v54 = fn12("slotnudge")
		local v55 = s57.maxunit and s57.maxunit.maxed == true

		v54.revealed = v55
		v54.unlockLineProgress = v55 and 1 or 0
		v54.isAppearing = false
		v54.scaleX = v55 and 1 or 0
		v54.scaleY = v55 and 1 or 0

		local v56 = fn12("preptime")

		v56.revealed = false
		v56.unlockLineProgress = 0
		v56.isAppearing = false
		v56.scaleX = 0
		v56.scaleY = 0

		local v57 = fn12("maxunit2")

		v57.revealed = v55
		v57.unlockLineProgress = v55 and 1 or 0
		v57.isAppearing = false
		v57.scaleX = v55 and 1 or 0
		v57.scaleY = v55 and 1 or 0

		local v58 = fn12("maxunit3")
		local v59 = s57.maxunit2 and s57.maxunit2.maxed == true

		v58.revealed = v59
		v58.unlockLineProgress = v59 and 1 or 0
		v58.isAppearing = false
		v58.scaleX = v59 and 1 or 0
		v58.scaleY = v59 and 1 or 0

		local v60 = fn12("interest")

		v60.revealed = v55
		v60.unlockLineProgress = v55 and 1 or 0
		v60.isAppearing = false
		v60.scaleX = v55 and 1 or 0
		v60.scaleY = v55 and 1 or 0

		local v61 = fn12("preptime2")

		v61.revealed = false
		v61.unlockLineProgress = 0
		v61.isAppearing = false
		v61.scaleX = 0
		v61.scaleY = 0

		local v62 = fn12("preptimerdisabled")

		v62.revealed = false
		v62.unlockLineProgress = 0
		v62.isAppearing = false
		v62.scaleX = 0
		v62.scaleY = 0

		local v63 = fn12("slotadvanced")

		v63.revealed = true
		v63.unlockLineProgress = 1
		v63.isAppearing = false
		v63.scaleX = 1
		v63.scaleY = 1

		local v64 = fn12("slotadvanced2")
		local v65 = s57.slotadvanced and s57.slotadvanced.maxed == true

		v64.revealed = v65
		v64.unlockLineProgress = v65 and 1 or 0
		v64.isAppearing = false
		v64.scaleX = v65 and 1 or 0
		v64.scaleY = v65 and 1 or 0

		local v66 = fn12("corereroll")

		v66.revealed = v65
		v66.unlockLineProgress = v65 and 1 or 0
		v66.isAppearing = false
		v66.scaleX = v65 and 1 or 0
		v66.scaleY = v65 and 1 or 0

		local v67 = fn12("firstcorespin")
		local v68 = s57.corereroll and s57.corereroll.maxed == true

		v67.revealed = v68
		v67.unlockLineProgress = v68 and 1 or 0
		v67.isAppearing = false
		v67.scaleX = v68 and 1 or 0
		v67.scaleY = v68 and 1 or 0

		local v69 = fn12("firstcoreuncommon")
		local v70 = s57.firstcorespin and s57.firstcorespin.maxed == true

		v69.revealed = v70
		v69.unlockLineProgress = v70 and 1 or 0
		v69.isAppearing = false
		v69.scaleX = v70 and 1 or 0
		v69.scaleY = v70 and 1 or 0

		local v71 = fn12("shopreroll")

		v71.revealed = v65
		v71.unlockLineProgress = v65 and 1 or 0
		v71.isAppearing = false
		v71.scaleX = v65 and 1 or 0
		v71.scaleY = v65 and 1 or 0

		local v72 = fn12("iteminventory")
		local v73 = s57.shopreroll and s57.shopreroll.maxed == true

		v72.revealed = v73
		v72.unlockLineProgress = v73 and 1 or 0
		v72.isAppearing = false
		v72.scaleX = v73 and 1 or 0
		v72.scaleY = v73 and 1 or 0

		local v74 = fn12("itemrefund")
		local v75 = s57.iteminventory and s57.iteminventory.maxed == true

		v74.revealed = v75
		v74.unlockLineProgress = v75 and 1 or 0
		v74.isAppearing = false
		v74.scaleX = v75 and 1 or 0
		v74.scaleY = v75 and 1 or 0

		local v76 = fn12("iteminventory2")

		v76.revealed = v75
		v76.unlockLineProgress = v75 and 1 or 0
		v76.isAppearing = false
		v76.scaleX = v75 and 1 or 0
		v76.scaleY = v75 and 1 or 0

		local v77 = fn12("itemresearch")

		v77.revealed = v73
		v77.unlockLineProgress = v73 and 1 or 0
		v77.isAppearing = false
		v77.scaleX = v73 and 1 or 0
		v77.scaleY = v73 and 1 or 0

		local v78 = fn12("shoppin")

		v78.revealed = v73
		v78.unlockLineProgress = v73 and 1 or 0
		v78.isAppearing = false
		v78.scaleX = v73 and 1 or 0
		v78.scaleY = v73 and 1 or 0

		local v79 = fn12("slotadvanced3")
		local v80 = s57.slotadvanced2 and s57.slotadvanced2.maxed == true

		v79.revealed = v80
		v79.unlockLineProgress = v80 and 1 or 0
		v79.isAppearing = false
		v79.scaleX = v80 and 1 or 0
		v79.scaleY = v80 and 1 or 0

		local v81 = fn12("slotrare")
		local v82 = s57.slotadvanced3 and s57.slotadvanced3.maxed == true

		v81.revealed = v82
		v81.unlockLineProgress = v82 and 1 or 0
		v81.isAppearing = false
		v81.scaleX = v82 and 1 or 0
		v81.scaleY = v82 and 1 or 0
	end

	local v83 = fn12("startingmerccontract")
	local v84 = s57.slotodds and s57.slotodds.maxed == true and s57.startgold and s57.startgold.maxed == true

	v83.revealed = v84
	v83.unlockLineProgress = v84 and 1 or 0
	v83.isAppearing = false
	v83.isDisappearing = false
	v83.scaleX = v84 and 1 or 0
	v83.scaleY = v84 and 1 or 0

	for k9, v9 in pairs(s57) do
		if v9.parent then
			local v85 = fn12(k9)
			local v86 = s57.slotodds.maxed == true and s57[v9.parent] ~= nil and (s57[v9.parent].maxed == true or v9.maxed == true)

			v85.revealed = v86
			v85.unlockLineProgress = v86 and 1 or 0
			v85.isAppearing = false
			v85.isDisappearing = false
			v85.scaleX = v86 and 1 or 0
			v85.scaleY = v86 and 1 or 0
		end
	end

	M.applyUpgradeEffects()
end

function M.toggleSandboxUnlockAll()
	if not M.isSandboxActive() then
		return false
	end

	local sandboxUnlockRestore = M._sandboxUnlockRestore

	if sandboxUnlockRestore then
		M.setUpgradeState(sandboxUnlockRestore)
	else
		local upgradeState = M.getUpgradeState()
		local upgradeState2 = M.getUpgradeState()

		for idx in pairs(s57) do
			upgradeState2[idx] = true
		end

		M.setUpgradeState(upgradeState2)

		M._sandboxUnlockRestore = upgradeState
	end

	for k7, v7 in pairs(s47) do
		v7.pressed, v7.isPopping = false, false
		v7.pressTimer, v7.popTimer, v7.flashT, v7.shakeT = 0, 0, 0, 0
		v7.energyParticles = {}
	end

	s48, s49, s50 = nil

	return true
end

function M.sandboxUnlockHover(a1, a2)
	local unlockAll = s46.unlockAll

	M._sandboxAllHover = M.isSandboxActive() and unlockAll and a1 and a2 and a1 >= unlockAll.x and a1 < unlockAll.x + unlockAll.w and a2 >= unlockAll.y and a2 < unlockAll.y + unlockAll.h or false

	return M._sandboxAllHover
end

function M.drawSandboxUnlockAll(ui2, a1)
	s46.unlockAll = nil

	if not M.isSandboxActive() then
		M._sandboxAllHover = false

		return
	end

	local lg = love.graphics
	local TextFit = require("src.ui.widgets").text_fit
	local tooltipFont = M.getTooltipFont() or lg.getFont()
	local v1 = fn2()
	local text = Language.getText("upgrade_sandbox_unlock_all", v1)
	local weight = math.min(ui2.virtual.W - 40, math.max(132, math.ceil(tooltipFont:getWidth(text)) + 44))
	local v7 = math.max(30, tooltipFont:getHeight() + 16)
	local v8 = {
		x = math.floor(ui2.virtual.W - 20 - weight),
		y = math.floor(a1),
		w = weight,
		h = v7
	}

	s46.unlockAll = v8

	local v9 = M._sandboxUnlockRestore ~= nil

	lg.push("all")
	lg.setColor(0.11, 0.08, 0.16, 0.97)
	lg.rectangle("fill", v8.x, v8.y, v8.w, v8.h)

	if v9 then
		lg.setColor(0.82, 0.7, 0.44, 1)
	elseif M._sandboxAllHover then
		lg.setColor(0.72, 0.65, 0.84, 1)
	else
		lg.setColor(0.45, 0.38, 0.55, 1)
	end

	lg.rectangle("fill", v8.x, v8.y, v8.w, 1)
	lg.rectangle("fill", v8.x, v8.y + v8.h - 1, v8.w, 1)
	lg.rectangle("fill", v8.x, v8.y, 1, v8.h)
	lg.rectangle("fill", v8.x + v8.w - 1, v8.y, 1, v8.h)

	local v10 = v8.y + math.floor((v8.h - 12) / 2)

	lg.rectangle("fill", v8.x + 10, v10, 12, 12)
	lg.setColor(0.11, 0.08, 0.16, 1)
	lg.rectangle("fill", v8.x + 11, v10 + 1, 10, 10)

	if v9 then
		lg.setColor(0.66, 0.89, 0.64, 1)
		lg.rectangle("fill", v8.x + 13, v10 + 3, 6, 6)
	end

	local v11 = TextFit.fit(text, v8.w - 42, tooltipFont, {
		maxLines = 1,
		maxH = v8.h - 16,
		lang = v1
	})

	lg.setColor(0.94, 0.91, 0.84, 1)
	TextFit.draw(v11, v8.x + 32, v8.y + 8, v8.w - 42, v8.h - 16, {
		key = "upgrade_sandbox_unlock_all"
	})
	lg.pop()
end

local function fn30(text, a1, scale, a2)
	local list3 = {}
	local v1 = 1

	text = tostring(text or "")

	while v1 <= #text do
		local v7, v8, v9 = text:find("{([%w_]+)%.png}", v1)
		local v10, v11 = text:find("{infinity}", v1, true)
		local v12
		local v13
		local v14

		if v7 and (not v10 or v7 < v10) then
			v12, v13, v14 = v7, v8, v9 == "gold" and "gold" or "staticon"
		elseif v10 then
			v12, v13, v14 = v10, v11, "infinity"
		end

		if not v12 then
			local v15 = text:sub(v1)

			if #v15 > 0 then
				table.insert(list3, {
					type = "text",
					text = v15
				})
			end

			break
		end

		if v1 < v12 then
			table.insert(list3, {
				type = "text",
				text = text:sub(v1, v12 - 1)
			})
		end

		local v16 = v13 + 1

		if v14 == "infinity" then
			table.insert(list3, {
				fallback = "INF",
				type = "infinity"
			})

			v1 = v16
		elseif v14 == "staticon" then
			local ok, res = pcall(require("src.data.assets").getTooltipStatIcon, nil, v9)

			if ok and res then
				table.insert(list3, {
					type = "icon",
					fallback = "",
					icon = res
				})
			end

			v1 = v16
		else
			local v17 = text:sub(v16)
			local v18, v19 = v17:match("^(%s*)(%S+)")

			if v19 then
				local v20, v21 = v19:match("^(%d+)(.*)$")
				local v22 = 0

				if v20 and (not v21 or v21 == "") then
					local v23, v24 = v17:sub(#v18 + #v19 + 1):match("^(%s+)(%S+)")

					if v24 == "s" or v24 == "sec" or v24 == "seconds" then
						v21 = v24
						v22 = #v23 + #v24
					end
				end

				table.insert(list3, {
					type = "iconword",
					icon = s7,
					word = v19,
					number = v20,
					suffix = v21,
					fallback = "G" .. v19
				})

				v1 = v16 + #v18 + #v19 + v22
			else
				table.insert(list3, {
					type = "icon",
					fallback = "G",
					icon = s7
				})

				v1 = v16
			end
		end
	end

	return list3
end

local function fn31(a1)
	a1 = tostring(a1 or "")

	return a1:find("{[%w_]+%.png}") ~= nil or a1:find("{infinity}", 1, true) ~= nil
end

local function fn32(a1, a2, scale)
	a1 = tostring(a1 or "")
	scale = scale or 1

	local v1 = rawget(_G, "measureChineseMixedTextWidth")

	if type(v1) == "function" then
		local ok, res = pcall(v1, a1, a2)

		if ok and type(res) == "number" then
			return res * scale
		end
	end

	return a2:getWidth(a1) * scale
end

function M.requirementRowWidth(a1, a2, a3, scale, a4, gap)
	return fn32(a1, a3, scale) + fn32(" ", a3, scale) + fn32(a2, a3, scale) + a4 + gap
end

function M.drawRequirementRow(self)
	local v1 = self.maxed and {
		fn15("#6FAACC")
	} or self.met and {
		fn15("#5FAF6F")
	} or {
		fn15("#A84F5A")
	}
	local v7 = fn29(self.maxed, self.met)

	fn18(math.floor(self.barX), math.floor(self.y), math.floor(self.barW), math.floor(self.h), {
		v1[1] * 0.25,
		v1[2] * 0.25,
		v1[3] * 0.25,
		1
	}, nil)

	local v8 = fn17()
	local v9 = math.floor(self.x)
	local box = math.floor(self.box)
	local box2 = math.floor(self.y + math.floor((self.h - self.box) / 2))

	local function fn46(a1)
		love.graphics.rectangle("fill", v9, box2 + a1, box, v8)
		love.graphics.rectangle("fill", v9, box2 + a1 + box - v8, box, v8)
		love.graphics.rectangle("fill", v9, box2 + a1, v8, box)
		love.graphics.rectangle("fill", v9 + box - v8, box2 + a1, v8, box)

		if self.met then
			for i2, item2 in ipairs({
				{
					2,
					5
				},
				{
					3,
					6
				},
				{
					4,
					5
				},
				{
					5,
					4
				},
				{
					6,
					3
				},
				{
					7,
					2
				}
			}) do
				love.graphics.rectangle("fill", v9 + item2[1] * v8, box2 + a1 + item2[2] * v8, v8, v8)
			end
		end
	end

	love.graphics.setColor(0, 0, 0, 0.45)
	fn46(v8)
	love.graphics.setColor(v1[1], v1[2], v1[3], 1)
	fn46(0)

	local v10 = self.x + self.box + self.gap
	local textH = math.floor(self.y + math.floor((self.h - self.textH) / 2) - 2)
	local stage = v7.stage

	love.graphics.setColor(stage[1], stage[2], stage[3], 1)
	love.graphics.print(self.label, math.floor(v10), textH, 0, self.scale, self.scale)

	local v11 = v10 + fn32(self.label, self.font, self.scale) + fn32(" ", self.font, self.scale)
	local difficulty = v7.difficulty

	love.graphics.setColor(difficulty[1], difficulty[2], difficulty[3], 1)
	love.graphics.print(self.count, math.floor(v11), textH, 0, self.scale, self.scale)
end

local function fn33(a1, a2, scale, a3)
	local total6 = 0
	local v1 = fn3(a2):getHeight() * scale

	for i2, item2 in ipairs(a1 or {}) do
		if item2.type == "icon" and item2.icon then
			local imgW, imgH = item2.icon:getDimensions()

			total6 = total6 + imgW * a3
			v1 = math.max(v1, imgH * a3)
		elseif item2.type == "iconword" and item2.icon then
			local imgW2, imgH2 = item2.icon:getDimensions()
			local v7 = math.max(3, math.floor(4 * scale))

			total6 = total6 + imgW2 * a3 + v7

			if item2.number then
				local v8 = item2.suffix and item2.suffix ~= "" and " " .. item2.suffix or ""

				total6 = total6 + fn32(item2.number, a2, scale) + fn32(v8, a2, scale)
			else
				total6 = total6 + fn32(item2.word or "", a2, scale)
			end

			v1 = math.max(v1, imgH2 * a3)
		elseif item2.type == "infinity" then
			local v9 = fn17()

			total6 = total6 + 16 * v9
			v1 = math.max(v1, 7 * v9)
		else
			total6 = total6 + fn32(item2.text or item2.fallback or "", a2, scale)
		end
	end

	return total6, v1
end

local function fn34(a1, a2, a3)
	local v1 = fn17()
	local v7 = {
		{
			2,
			0
		},
		{
			3,
			0
		},
		{
			4,
			0
		},
		{
			10,
			0
		},
		{
			11,
			0
		},
		{
			12,
			0
		},
		{
			1,
			1
		},
		{
			5,
			1
		},
		{
			9,
			1
		},
		{
			13,
			1
		},
		{
			0,
			2
		},
		{
			6,
			2
		},
		{
			8,
			2
		},
		{
			14,
			2
		},
		{
			0,
			3
		},
		{
			7,
			3
		},
		{
			14,
			3
		},
		{
			0,
			4
		},
		{
			6,
			4
		},
		{
			8,
			4
		},
		{
			14,
			4
		},
		{
			1,
			5
		},
		{
			5,
			5
		},
		{
			9,
			5
		},
		{
			13,
			5
		},
		{
			2,
			6
		},
		{
			3,
			6
		},
		{
			4,
			6
		},
		{
			10,
			6
		},
		{
			11,
			6
		},
		{
			12,
			6
		}
	}
	local v8 = math.floor(a1)
	local v9 = math.floor(a2)

	local function fn46(a4)
		for i2, item2 in ipairs(v7) do
			love.graphics.rectangle("fill", v8 + item2[1] * v1, v9 + item2[2] * v1 + a4, v1, v1)
		end
	end

	love.graphics.setColor(0, 0, 0, 0.45)
	fn46(v1)
	love.graphics.setColor(a3 or {
		1,
		1,
		1,
		1
	})
	fn46(0)
end

local function fn35(a1, a2, a3, a4, scale, a5, a6, a7, a8, a9)
	local v1 = a2
	local v7 = fn3(a4):getHeight() * scale
	local v8 = ""

	local function fn46()
		if v8 == "" then
			return
		end

		v1 = v1 + require("src.ui.widgets").text_color.drawRich(v8, v1, a3, {
			font = a4,
			scale = scale,
			color = a6 or {
				1,
				1,
				1,
				1
			},
			numberColor = a8,
			terms = a9 and a9.terms,
			lang = a9 and a9.lang,
			extra = a9 and a9.extra,
			measure = function(a10)
				return fn32(a10, a4, scale)
			end
		})
		v8 = ""
	end

	for i2, item2 in ipairs(a1 or {}) do
		if not not ((item2.type == "icon" or item2.type == "iconword") and item2.icon or item2.type == "infinity") then
			fn46()
		else
			v8 = v8 .. tostring(item2.text or item2.fallback or "")
		end

		if item2.type == "icon" and item2.icon then
			local imgW, imgH = item2.icon:getDimensions()

			love.graphics.setColor(a7 or {
				1,
				1,
				1,
				1
			})

			local v9 = a3 + math.floor((v7 - imgH * a5) / 2) + 2

			love.graphics.draw(item2.icon, math.floor(v1), math.floor(v9), 0, a5, a5)

			v1 = v1 + imgW * a5
		elseif item2.type == "iconword" and item2.icon then
			local imgW2, imgH2 = item2.icon:getDimensions()
			local v10 = math.max(3, math.floor(4 * scale))

			love.graphics.setColor(a7 or {
				1,
				1,
				1,
				1
			})

			local v11 = a3 + math.floor((v7 - imgH2 * a5) / 2) + 2

			love.graphics.draw(item2.icon, math.floor(v1), math.floor(v11), 0, a5, a5)

			v1 = v1 + imgW2 * a5 + v10

			if item2.number then
				love.graphics.setColor(a8 or a6 or {
					1,
					1,
					1,
					1
				})
				love.graphics.print(item2.number, math.floor(v1), math.floor(a3), 0, scale, scale)

				v1 = v1 + fn32(item2.number, a4, scale)

				if item2.suffix and item2.suffix ~= "" then
					local v12 = " " .. item2.suffix

					love.graphics.setColor(a6 or {
						1,
						1,
						1,
						1
					})
					love.graphics.print(v12, math.floor(v1), math.floor(a3), 0, scale, scale)

					v1 = v1 + fn32(v12, a4, scale)
				end
			else
				love.graphics.setColor(a6 or {
					1,
					1,
					1,
					1
				})

				local word = item2.word or ""

				love.graphics.print(word, math.floor(v1), math.floor(a3), 0, scale, scale)

				v1 = v1 + fn32(word, a4, scale)
			end
		elseif item2.type == "infinity" then
			local v13 = fn17()
			local v14 = a3 + math.floor((v7 - 7 * v13) / 2) + v13 * 2

			fn34(v1, v14, a6 or {
				1,
				1,
				1,
				1
			})

			v1 = v1 + 16 * v13
		end
	end

	fn46()
end

local function fn36(text, a1, a2, scale, a3)
	local v1 = fn30(text, a1, scale, a3)
	local list3 = {}

	for i2, item2 in ipairs(v1) do
		if item2.type == "text" then
			for idx in tostring(item2.text):gmatch("%s*%S+") do
				table.insert(list3, {
					type = "text",
					text = idx
				})
			end
		else
			table.insert(list3, item2)
		end
	end

	for i3 = #list3 - 1, 1, -1 do
		local v7 = list3[i3]
		local v8 = list3[i3 + 1]

		if v7.type ~= "text" and v7.type ~= "glued" and v8.type == "text" and tostring(v8.text):match("^%s*%d") then
			list3[i3] = {
				type = "glued",
				parts = {
					v7,
					v8
				}
			}

			table.remove(list3, i3 + 1)
		end
	end

	for i4 = #list3 - 1, 1, -1 do
		local v9 = list3[i4]
		local v10 = list3[i4 + 1]
		local v11 = v10.type == "text" and tostring(v10.text) or ""

		if v9.type == "text" and (v11:match("^%s+[%%:;!%?]") or v11:match("^%s+»")) then
			list3[i4] = {
				type = "text",
				text = tostring(v9.text) .. v11
			}

			table.remove(list3, i4 + 1)
		end
	end

	local list4 = {}
	local list5 = {}
	local total6 = 0

	local function fn46()
		table.insert(list4, list5)

		list5, total6 = {}, 0
	end

	local function fn47(a4)
		local list6 = {}
		local v15 = ""

		for idx2 in tostring(a4 or ""):gmatch("[%z\x01-\x7F\xC2-\xF4][\x80-\xBF]*") do
			if v15 == "" and idx2:match("%s") then
				v15 = idx2
			elseif v15 ~= "" and v15:match("^%s+$") then
				v15 = v15 .. idx2
			else
				if v15 ~= "" then
					list6[#list6 + 1] = v15
				end

				v15 = idx2
			end
		end

		if v15 ~= "" then
			list6[#list6 + 1] = v15
		end

		return list6
	end

	for i5, item3 in ipairs(list3) do
		local v12 = fn33(item3.parts or {
			item3
		}, a1, scale, a3)

		if item3.parts then
			if total6 > 0 and a2 < total6 + v12 then
				fn46()
			end

			for i6, part in ipairs(item3.parts) do
				table.insert(list5, part)
			end

			total6 = total6 + v12
		elseif item3.type == "text" and a2 < v12 then
			for i7, item4 in ipairs(fn47(item3.text)) do
				local v13 = {
					type = "text",
					text = item4
				}
				local v14 = fn33({
					v13
				}, a1, scale, a3)

				if total6 > 0 and a2 < total6 + v14 then
					fn46()

					v13.text = tostring(v13.text):gsub("^%s+", "")
					v14 = fn33({
						v13
					}, a1, scale, a3)
				end

				if v13.text ~= "" then
					table.insert(list5, v13)

					total6 = total6 + v14
				end
			end
		else
			if total6 > 0 and a2 < total6 + v12 then
				fn46()

				if item3.type == "text" then
					item3 = {
						type = "text",
						text = tostring(item3.text):gsub("^%s+", "")
					}
					v12 = fn33({
						item3
					}, a1, scale, a3)
				end
			end

			table.insert(list5, item3)

			total6 = total6 + v12
		end
	end

	if #list5 > 0 then
		table.insert(list4, list5)
	end

	if #list4 == 0 then
		table.insert(list4, {})
	end

	return list4
end

_G.__slotUpgradeLazyFailed = _G.__slotUpgradeLazyFailed or {}

function _G.__slotUpgradeLoadLazyImage(a1, a2)
	local slotUpgradeLazyFailed = _G.__slotUpgradeLazyFailed

	if slotUpgradeLazyFailed[a1] then
		return nil
	end

	local ok, res = pcall(love.graphics.newImage, a2)

	if ok and res then
		res:setFilter("nearest", "nearest")

		return res
	end

	slotUpgradeLazyFailed[a1] = true

	return nil
end

function _G.__slotUpgradeLoadLazyShader(a1, a2)
	local slotUpgradeLazyFailed = _G.__slotUpgradeLazyFailed

	if slotUpgradeLazyFailed[a1] then
		return nil
	end

	local ok, res = pcall(love.graphics.newShader, a2)

	if ok and res then
		return res
	end

	slotUpgradeLazyFailed[a1] = true

	return nil
end

function M.draw(ui2, a1, a2)
	local v1 = ui2.virtual.W
	local v12 = ui2.virtual.H

	s34, s35 = v1, v12

	if s48 ~= s49 then
		s50 = nil
		s49 = s48

		if s48 then
			require("src.runtime_diagnostics").note("upgrade description " .. tostring(s48))
		end
	end

	if not s26 then
		s26 = __slotUpgradeLoadLazyShader("bgShader", s27)
	end

	love.graphics.setColor(1, 1, 1, 1)

	if s26 then
		s26:send("time", love.timer.getTime() % 100)

		local v13 = _G.Render2 and _G.Render2.getCurrentTargetDPIScale and _G.Render2.getCurrentTargetDPIScale() or 1

		s26:send("scale", love.graphics.getHeight() / 720 * v13)
		love.graphics.setShader(s26)
		love.graphics.rectangle("fill", 0, 0, v1 + 1, v12 + 1)
		love.graphics.setShader()
	else
		love.graphics.setColor(0.1, 0.08, 0.15, 1)
		love.graphics.rectangle("fill", 0, 0, v1 + 1, v12 + 1)
	end

	love.graphics.setColor(1, 1, 1, 1)

	for i2, item2 in ipairs(list2) do
		local v14 = item2.x - math.cos(item2.angle) * item2.len
		local v15 = item2.y - math.sin(item2.angle) * item2.len

		love.graphics.setLineWidth(item2.thickness)
		love.graphics.setColor(1, 1, 1, item2.life)
		love.graphics.line(item2.x, item2.y, v14, v15)
	end

	love.graphics.setLineWidth(1)

	local v16 = love.timer.getDelta()

	for i3, item3 in ipairs(list) do
		item3.x = item3.x + item3.speedX * v16
		item3.y = item3.y + item3.speedY * v16
		item3.t = item3.t + v16

		local v17 = s52

		if item3.x < -v17 / 2 then
			item3.x = item3.x + v17
		end

		if item3.x > v17 / 2 then
			item3.x = item3.x - v17
		end

		if item3.y < -v17 / 2 then
			item3.y = item3.y + v17
		end

		if item3.y > v17 / 2 then
			item3.y = item3.y - v17
		end

		local v18 = v1 / 2 + item3.x + total * 0.2
		local v19 = v12 / 2 + item3.y + total2 * 0.2

		if v18 > -10 and v18 < v1 + 10 and v19 > -10 and v19 < v12 + 10 then
			local sinA = math.sin(item3.t * item3.blinkSpeed) * 0.3 + 0.7

			love.graphics.setColor(1, 1, 1, item3.alpha * sinA)
			love.graphics.rectangle("fill", math.floor(v18), math.floor(v19), item3.size, item3.size)
		end
	end

	love.graphics.push()
	love.graphics.translate(v1 / 2 + total, v12 / 2 + total2)
	love.graphics.scale(s28, s28)
	love.graphics.translate(-v1 / 2, -v12 / 2)

	local v20 = s41
	local v21 = (v1 - v20) / 2
	local v22 = (v12 - v20) / 2

	for k7, v7 in pairs(s2) do
		if s1[k7] == nil then
			local ok, res = pcall(love.graphics.newImage, v7)

			if ok and res then
				res:setFilter("nearest", "nearest")

				s1[k7] = res
			else
				s1[k7] = false
			end
		end
	end

	if not s6 then
		s6 = __slotUpgradeLoadLazyImage("originiteIcon", "src/sprites/icons/menu/originite.png")
	end

	if not s7 then
		s7 = __slotUpgradeLoadLazyImage("goldIcon", "src/sprites/icons/tooltip/gold.png")
	end

	M.getOriginiteFont()

	s10, s11 = fn7(s10, s11, "src/data/font/Galmuri9WS.fnt")

	if not s12 then
		s12 = __slotUpgradeLoadLazyImage("titleBg", "src/sprites/mainmenu/upgradetitle.png")
	end

	s13, s14 = fn7(s13, s14, "src/data/font/Galmuri9WS.fnt")

	if not img then
		img = __slotUpgradeLoadLazyImage("mouseRightIcon", "src/sprites/icons/menu/mouseright.png")
	end

	if not img2 then
		img2 = __slotUpgradeLoadLazyImage("mouseLeftIcon", "src/sprites/icons/menu/mouseleft.png")
	end

	if not img3 then
		img3 = __slotUpgradeLoadLazyImage("mouseWheelIcon", "src/sprites/icons/menu/mousewheel.png")
	end

	if not s15 then
		s15 = __slotUpgradeLoadLazyImage("backButtonImg", "src/sprites/mainmenu/backbutton.png")
	end

	if not s3 then
		s3 = __slotUpgradeLoadLazyShader("solidColorShader", "            vec4 effect(vec4 color, Image texture, vec2 texture_coords, vec2 screen_coords) {\n                vec4 texcolor = Texel(texture, texture_coords);\n                if (texcolor.a == 0.0) discard;\n                return color;\n            }\n        ")
	end

	if not s4 then
		s4 = __slotUpgradeLoadLazyShader("glowShader", "            extern vec4 glowColor;\n\n            vec4 effect(vec4 color, Image texture, vec2 texture_coords, vec2 screen_coords) {\n                vec2 uv = texture_coords - 0.5;\n\n                // Improved Rounded Box SDF to eliminate \"X\" artifact\n                // Box half-size 0.25, Corner radius is handled by the distance field nature\n                vec2 d = abs(uv) - 0.2;\n                float dist = length(max(d, 0.0)) + min(max(d.x, d.y), 0.0);\n\n                // Smooth falloff from the edge of the box\n                // 0.0 is the edge of the box, 0.3 is the fade out distance\n                float alpha = 1.0 - smoothstep(0.0, 0.3, dist);\n\n                // Sharper falloff to reduce \"large area\" feel\n                alpha = pow(alpha, 2.0);\n\n                return glowColor * alpha;\n            }\n        ")
	end

	if not s5 and not _G.__slotUpgradeLazyFailed.whitePixel then
		local ok2, res2 = pcall(function()
			return love.graphics.newImage(love.image.newImageData(1, 1))
		end)

		if ok2 and res2 then
			s5 = res2
		else
			_G.__slotUpgradeLazyFailed.whitePixel = true
		end
	end

	s42 = {}

	local v23 = v1 / 2
	local v24 = v12 / 2
	local v25 = {
		maxhp = {
			x = v23 - 60,
			y = v24 + 60
		},
		noviceshield = {
			x = v23 - 60,
			y = v24 + 140
		},
		startgold = {
			x = v23 - 120,
			y = v24 + 120
		},
		startingmerccontract = {
			x = v23 - 200,
			y = v24 + 120
		},
		comebackspin = {
			x = v23 - 60,
			y = v24 + 220
		},
		gateheal = {
			x = v23 - 60,
			y = v24 + 300
		},
		comebackgold = {
			x = v23 - 120,
			y = v24 + 200
		},
		maxhp2 = {
			x = v23 - 180,
			y = v24 + 260
		},
		startgold2 = {
			x = v23 - 180,
			y = v24 + 180
		},
		slotodds = {
			x = v23,
			y = v24
		},
		factionsynergy = {
			x = v23 + 120,
			y = v24 + 360
		},
		maxunit = {
			x = v23 + 60,
			y = v24 + 60
		},
		maxunit2 = {
			x = v23 + 120,
			y = v24 + 120
		},
		maxunit3 = {
			x = v23 + 120,
			y = v24 + 200
		},
		slotnudge = {
			x = v23 + 140,
			y = v24 + 60
		},
		interest = {
			x = v23 + 60,
			y = v24 + 140
		},
		dormantpower = {
			x = v23 + 60,
			y = v24 + 220
		},
		growthbranch = {
			x = v23 + 120,
			y = v24 + 280
		},
		preptime2 = {
			x = v23 + 120,
			y = v24 + 200
		},
		preptimerdisabled = {
			x = v23 + 180,
			y = v24 + 260
		},
		slotadvanced = {
			x = v23,
			y = v24 - 80
		},
		slotadvanced2 = {
			x = v23,
			y = v24 - 160
		},
		slotadvanced3 = {
			x = v23,
			y = v24 - 240
		},
		slotrare = {
			x = v23 - 80,
			y = v24 - 240
		},
		corereroll = {
			x = v23 - 80,
			y = v24 - 80
		},
		firstcorespin = {
			x = v23 - 160,
			y = v24 - 80
		},
		firstcoreuncommon = {
			x = v23 - 240,
			y = v24 - 80
		},
		shopreroll = {
			x = v23 + 80,
			y = v24 - 80
		},
		iteminventory = {
			x = v23 + 140,
			y = v24 - 140
		},
		itemrefund = {
			x = v23 + 220,
			y = v24 - 140
		},
		iteminventory2 = {
			x = v23 + 200,
			y = v24 - 200
		},
		itemresearch = {
			x = v23 + 80,
			y = v24 - 160
		},
		shoppin = {
			x = v23 + 220,
			y = v24 - 80
		}
	}

	for k8, v8 in pairs(s57) do
		if v8.posX then
			v25[k8] = {
				x = v23 + v8.posX,
				y = v24 + v8.posY
			}
		end
	end

	for k9, v9 in pairs(v25) do
		v9.x, v9.y = v23 + (v9.x - v23) * M.TREE_SPREAD, v24 + (v9.y - v24) * M.TREE_SPREAD
	end

	local v26 = s57.slotodds.maxed == true
	local v27 = s57.maxhp and s57.maxhp.maxed == true
	local v28 = fn12("noviceshield")
	local v29 = fn12("startgold")
	local v30 = fn12("startingmerccontract")
	local v31 = fn12("comebackspin")
	local v32 = s57.noviceshield and s57.noviceshield.maxed == true
	local v33 = fn12("gateheal")
	local v34 = s57.comebackspin and s57.comebackspin.maxed == true
	local v35 = fn12("comebackgold")
	local v36 = s57.startgold and s57.startgold.maxed == true
	local v37 = fn12("maxhp2")
	local v38 = s57.comebackgold and s57.comebackgold.maxed == true
	local v39 = fn12("startgold2")
	local v40 = s57.maxunit and s57.maxunit.maxed == true
	local v41 = fn12("maxunit2")
	local v42 = fn12("maxunit3")
	local v43 = s57.maxunit2 and s57.maxunit2.maxed == true
	local v44 = fn12("preptime")
	local v45 = fn12("preptime2")
	local v46 = fn12("preptimerdisabled")
	local v47 = fn12("slotadvanced2")
	local v48 = s57.slotadvanced and s57.slotadvanced.maxed == true
	local v49 = fn12("corereroll")
	local v50 = fn12("firstcorespin")
	local v51 = s57.corereroll and s57.corereroll.maxed == true
	local v52 = fn12("firstcoreuncommon")
	local v53 = s57.firstcorespin and s57.firstcorespin.maxed == true
	local v54 = fn12("shopreroll")
	local v55 = fn12("iteminventory")
	local v56 = s57.shopreroll and s57.shopreroll.maxed == true
	local v57 = s57.iteminventory and s57.iteminventory.maxed == true
	local v58 = fn12("iteminventory2")
	local v59 = fn12("itemresearch")
	local v60 = fn12("shoppin")
	local v61 = fn12("slotadvanced3")
	local v62 = s57.slotadvanced2 and s57.slotadvanced2.maxed == true
	local v63 = fn12("slotrare")
	local v64 = s57.slotadvanced3 and s57.slotadvanced3.maxed == true
	local v65 = fn12("maxhp")

	if v26 and (v65.revealed or (v65.unlockLineProgress or 0) > 0) or v65.isDisappearing then
		local v66 = {
			1,
			1,
			1,
			1
		}
		local maxhp = s57.maxhp
		local maxed = maxhp and maxhp.maxed or false
		local v67 = maxhp and a1 >= maxhp.cost

		if maxed then
			v66 = {
				fn15("#6FAACC")
			}
		elseif v67 then
			v66 = {
				fn15("#5FAF6F")
			}
		else
			v66 = {
				fn15("#A84F5A")
			}
		end

		local v68 = v25.slotodds.x
		local v69 = v25.slotodds.y
		local v70 = v25.maxhp.x
		local v71 = v25.maxhp.y
		local unlockLineProgress = v65.unlockLineProgress or 0
		local v72 = v68 + (v70 - v68) * unlockLineProgress
		local v73 = v69 + (v71 - v69) * unlockLineProgress
		local prevBlend, prevAlphaMode = love.graphics.getBlendMode()

		love.graphics.setBlendMode("add", "alphamultiply")

		local v74 = 0.18
		local v75 = 0
		local v76 = 0
		local v77 = 6
		local v78 = 10
		local v79 = 2.3
		local v80 = v74 + v75 * 1

		for i4 = 1, v78 do
			local v81 = (i4 - 0.5) / v78
			local v82 = v77 * v81^1.05
			local v83 = v80 * math.exp(-v81 * v79) * 0.7

			love.graphics.setColor(v66[1], v66[2], v66[3], v83)
			love.graphics.setLineWidth(2 + v82 * 1.2)
			love.graphics.line(v68, v69, v72, v73)
		end

		love.graphics.setBlendMode(prevBlend or "alpha", prevAlphaMode or "alphamultiply")
		love.graphics.setColor(v66[1], v66[2], v66[3], 1)
		love.graphics.setLineWidth(2)
		love.graphics.line(v68, v69, v72, v73)
		love.graphics.setLineWidth(1)
	end

	if (v27 or v28.isDisappearing) and v28.unlockLineProgress > 0 then
		local v84 = {
			1,
			1,
			1,
			1
		}
		local noviceshield = s57.noviceshield
		local maxed2 = noviceshield and noviceshield.maxed or false
		local v85 = noviceshield and v27 and a1 >= noviceshield.cost

		if maxed2 then
			v84 = {
				fn15("#6FAACC")
			}
		elseif v85 then
			v84 = {
				fn15("#5FAF6F")
			}
		else
			v84 = {
				fn15("#A84F5A")
			}
		end

		local v86 = v25.maxhp.x
		local v87 = v25.maxhp.y
		local v88 = v25.noviceshield.x
		local v89 = v25.noviceshield.y
		local unlockLineProgress2 = v28.unlockLineProgress
		local v90 = v86 + (v88 - v86) * unlockLineProgress2
		local v91 = v87 + (v89 - v87) * unlockLineProgress2
		local prevBlend2, prevAlphaMode2 = love.graphics.getBlendMode()

		love.graphics.setBlendMode("add", "alphamultiply")

		local v92 = 0.18
		local v93 = 6
		local v94 = 10
		local v95 = 2.3

		for i5 = 1, v94 do
			local v96 = (i5 - 0.5) / v94
			local v97 = v93 * v96^1.05
			local v98 = v92 * math.exp(-v96 * v95) * 0.7

			love.graphics.setColor(v84[1], v84[2], v84[3], v98)
			love.graphics.setLineWidth(2 + v97 * 1.2)
			love.graphics.line(v86, v87, v90, v91)
		end

		love.graphics.setBlendMode(prevBlend2 or "alpha", prevAlphaMode2 or "alphamultiply")
		love.graphics.setColor(v84[1], v84[2], v84[3], 1)
		love.graphics.setLineWidth(2)
		love.graphics.line(v86, v87, v90, v91)
		love.graphics.setLineWidth(1)
	end

	if (v27 or v29.isDisappearing) and v29.unlockLineProgress > 0 then
		local v99 = {
			1,
			1,
			1,
			1
		}
		local startgold = s57.startgold
		local maxed3 = startgold and startgold.maxed or false
		local v100 = startgold and v27 and a1 >= startgold.cost

		if maxed3 then
			v99 = {
				fn15("#6FAACC")
			}
		elseif v100 then
			v99 = {
				fn15("#5FAF6F")
			}
		else
			v99 = {
				fn15("#A84F5A")
			}
		end

		local v101 = v25.maxhp.x
		local v102 = v25.maxhp.y
		local v103 = v25.startgold.x
		local v104 = v25.startgold.y
		local unlockLineProgress3 = v29.unlockLineProgress
		local v105 = v101 + (v103 - v101) * unlockLineProgress3
		local v106 = v102 + (v104 - v102) * unlockLineProgress3
		local prevBlend3, prevAlphaMode3 = love.graphics.getBlendMode()

		love.graphics.setBlendMode("add", "alphamultiply")

		local v107 = 0.18
		local v108 = 6
		local v109 = 10
		local v110 = 2.3

		for i6 = 1, v109 do
			local v111 = (i6 - 0.5) / v109
			local v112 = v108 * v111^1.05
			local v113 = v107 * math.exp(-v111 * v110) * 0.7

			love.graphics.setColor(v99[1], v99[2], v99[3], v113)
			love.graphics.setLineWidth(2 + v112 * 1.2)
			love.graphics.line(v101, v102, v105, v106)
		end

		love.graphics.setBlendMode(prevBlend3 or "alpha", prevAlphaMode3 or "alphamultiply")
		love.graphics.setColor(v99[1], v99[2], v99[3], 1)
		love.graphics.setLineWidth(2)
		love.graphics.line(v101, v102, v105, v106)
		love.graphics.setLineWidth(1)
	end

	if (v36 or v30.isDisappearing) and v30.unlockLineProgress > 0 then
		local v114 = {
			1,
			1,
			1,
			1
		}
		local startingmerccontract = s57.startingmerccontract
		local maxed4 = startingmerccontract and startingmerccontract.maxed or false
		local v115 = startingmerccontract and v36 and a1 >= startingmerccontract.cost

		if maxed4 then
			v114 = {
				fn15("#6FAACC")
			}
		elseif v115 then
			v114 = {
				fn15("#5FAF6F")
			}
		else
			v114 = {
				fn15("#A84F5A")
			}
		end

		local v116 = v25.startgold.x
		local v117 = v25.startgold.y
		local v118 = v25.startingmerccontract.x
		local v119 = v25.startingmerccontract.y
		local unlockLineProgress4 = v30.unlockLineProgress
		local v120 = v116 + (v118 - v116) * unlockLineProgress4
		local v121 = v117 + (v119 - v117) * unlockLineProgress4
		local prevBlend4, prevAlphaMode4 = love.graphics.getBlendMode()

		love.graphics.setBlendMode("add", "alphamultiply")

		local v122 = 0.18
		local v123 = 6
		local v124 = 10
		local v125 = 2.3

		for i7 = 1, v124 do
			local v126 = (i7 - 0.5) / v124
			local v127 = v123 * v126^1.05
			local v128 = v122 * math.exp(-v126 * v125) * 0.7

			love.graphics.setColor(v114[1], v114[2], v114[3], v128)
			love.graphics.setLineWidth(2 + v127 * 1.2)
			love.graphics.line(v116, v117, v120, v121)
		end

		love.graphics.setBlendMode(prevBlend4 or "alpha", prevAlphaMode4 or "alphamultiply")
		love.graphics.setColor(v114[1], v114[2], v114[3], 1)
		love.graphics.setLineWidth(2)
		love.graphics.line(v116, v117, v120, v121)
		love.graphics.setLineWidth(1)
	end

	if (v32 or v31.isDisappearing) and v31.unlockLineProgress > 0 then
		local v129 = {
			1,
			1,
			1,
			1
		}
		local comebackspin = s57.comebackspin
		local maxed5 = comebackspin and comebackspin.maxed or false
		local v130 = comebackspin and v32 and a1 >= comebackspin.cost

		if maxed5 then
			v129 = {
				fn15("#6FAACC")
			}
		elseif v130 then
			v129 = {
				fn15("#5FAF6F")
			}
		else
			v129 = {
				fn15("#A84F5A")
			}
		end

		local v131 = v25.noviceshield.x
		local v132 = v25.noviceshield.y
		local v133 = v25.comebackspin.x
		local v134 = v25.comebackspin.y
		local unlockLineProgress5 = v31.unlockLineProgress
		local v135 = v131 + (v133 - v131) * unlockLineProgress5
		local v136 = v132 + (v134 - v132) * unlockLineProgress5
		local prevBlend5, prevAlphaMode5 = love.graphics.getBlendMode()

		love.graphics.setBlendMode("add", "alphamultiply")

		local v137 = 0.18
		local v138 = 6
		local v139 = 10
		local v140 = 2.3

		for i8 = 1, v139 do
			local v141 = (i8 - 0.5) / v139
			local v142 = v138 * v141^1.05
			local v143 = v137 * math.exp(-v141 * v140) * 0.7

			love.graphics.setColor(v129[1], v129[2], v129[3], v143)
			love.graphics.setLineWidth(2 + v142 * 1.2)
			love.graphics.line(v131, v132, v135, v136)
		end

		love.graphics.setBlendMode(prevBlend5 or "alpha", prevAlphaMode5 or "alphamultiply")
		love.graphics.setColor(v129[1], v129[2], v129[3], 1)
		love.graphics.setLineWidth(2)
		love.graphics.line(v131, v132, v135, v136)
		love.graphics.setLineWidth(1)
	end

	if (v34 or v33.isDisappearing) and v33.unlockLineProgress > 0 then
		local v144 = {
			1,
			1,
			1,
			1
		}
		local gateheal = s57.gateheal
		local maxed6 = gateheal and gateheal.maxed or false
		local v145 = gateheal and v34 and a1 >= gateheal.cost

		if maxed6 then
			v144 = {
				fn15("#6FAACC")
			}
		elseif v145 then
			v144 = {
				fn15("#5FAF6F")
			}
		else
			v144 = {
				fn15("#A84F5A")
			}
		end

		local v146 = v25.comebackspin.x
		local v147 = v25.comebackspin.y
		local v148 = v25.gateheal.x
		local v149 = v25.gateheal.y
		local unlockLineProgress6 = v33.unlockLineProgress
		local v150 = v146 + (v148 - v146) * unlockLineProgress6
		local v151 = v147 + (v149 - v147) * unlockLineProgress6
		local prevBlend6, prevAlphaMode6 = love.graphics.getBlendMode()

		love.graphics.setBlendMode("add", "alphamultiply")

		local v152 = 0.18
		local v153 = 6
		local v154 = 10
		local v155 = 2.3

		for i9 = 1, v154 do
			local v156 = (i9 - 0.5) / v154
			local v157 = v153 * v156^1.05
			local v158 = v152 * math.exp(-v156 * v155) * 0.7

			love.graphics.setColor(v144[1], v144[2], v144[3], v158)
			love.graphics.setLineWidth(2 + v157 * 1.2)
			love.graphics.line(v146, v147, v150, v151)
		end

		love.graphics.setBlendMode(prevBlend6 or "alpha", prevAlphaMode6 or "alphamultiply")
		love.graphics.setColor(v144[1], v144[2], v144[3], 1)
		love.graphics.setLineWidth(2)
		love.graphics.line(v146, v147, v150, v151)
		love.graphics.setLineWidth(1)
	end

	if (v36 or v35.isDisappearing) and v35.unlockLineProgress > 0 then
		local v159 = {
			1,
			1,
			1,
			1
		}
		local comebackgold = s57.comebackgold
		local maxed7 = comebackgold and comebackgold.maxed or false
		local v160 = comebackgold and v36 and a1 >= comebackgold.cost

		if maxed7 then
			v159 = {
				fn15("#6FAACC")
			}
		elseif v160 then
			v159 = {
				fn15("#5FAF6F")
			}
		else
			v159 = {
				fn15("#A84F5A")
			}
		end

		local v161 = v25.startgold.x
		local v162 = v25.startgold.y
		local v163 = v25.comebackgold.x
		local v164 = v25.comebackgold.y
		local unlockLineProgress7 = v35.unlockLineProgress
		local v165 = v161 + (v163 - v161) * unlockLineProgress7
		local v166 = v162 + (v164 - v162) * unlockLineProgress7
		local prevBlend7, prevAlphaMode7 = love.graphics.getBlendMode()

		love.graphics.setBlendMode("add", "alphamultiply")

		local v167 = 0.18
		local v168 = 6
		local v169 = 10
		local v170 = 2.3

		for i10 = 1, v169 do
			local v171 = (i10 - 0.5) / v169
			local v172 = v168 * v171^1.05
			local v173 = v167 * math.exp(-v171 * v170) * 0.7

			love.graphics.setColor(v159[1], v159[2], v159[3], v173)
			love.graphics.setLineWidth(2 + v172 * 1.2)
			love.graphics.line(v161, v162, v165, v166)
		end

		love.graphics.setBlendMode(prevBlend7 or "alpha", prevAlphaMode7 or "alphamultiply")
		love.graphics.setColor(v159[1], v159[2], v159[3], 1)
		love.graphics.setLineWidth(2)
		love.graphics.line(v161, v162, v165, v166)
		love.graphics.setLineWidth(1)
	end

	if (v38 or v37.isDisappearing) and v37.unlockLineProgress > 0 then
		local v174 = {
			1,
			1,
			1,
			1
		}
		local maxhp2 = s57.maxhp2
		local maxed8 = maxhp2 and maxhp2.maxed or false
		local v175 = maxhp2 and v38 and a1 >= maxhp2.cost

		if maxed8 then
			v174 = {
				fn15("#6FAACC")
			}
		elseif v175 then
			v174 = {
				fn15("#5FAF6F")
			}
		else
			v174 = {
				fn15("#A84F5A")
			}
		end

		local v176 = v25.comebackgold.x
		local v177 = v25.comebackgold.y
		local v178 = v25.maxhp2.x
		local v179 = v25.maxhp2.y
		local unlockLineProgress8 = v37.unlockLineProgress
		local v180 = v176 + (v178 - v176) * unlockLineProgress8
		local v181 = v177 + (v179 - v177) * unlockLineProgress8
		local prevBlend8, prevAlphaMode8 = love.graphics.getBlendMode()

		love.graphics.setBlendMode("add", "alphamultiply")

		local v182 = 0.18
		local v183 = 6
		local v184 = 10
		local v185 = 2.3

		for i11 = 1, v184 do
			local v186 = (i11 - 0.5) / v184
			local v187 = v183 * v186^1.05
			local v188 = v182 * math.exp(-v186 * v185) * 0.7

			love.graphics.setColor(v174[1], v174[2], v174[3], v188)
			love.graphics.setLineWidth(2 + v187 * 1.2)
			love.graphics.line(v176, v177, v180, v181)
		end

		love.graphics.setBlendMode(prevBlend8 or "alpha", prevAlphaMode8 or "alphamultiply")
		love.graphics.setColor(v174[1], v174[2], v174[3], 1)
		love.graphics.setLineWidth(2)
		love.graphics.line(v176, v177, v180, v181)
		love.graphics.setLineWidth(1)
	end

	if (v36 or v39.isDisappearing) and v39.unlockLineProgress > 0 then
		local v189 = {
			1,
			1,
			1,
			1
		}
		local startgold2 = s57.startgold2
		local maxed9 = startgold2 and startgold2.maxed or false
		local v190 = startgold2 and v36 and a1 >= startgold2.cost

		if maxed9 then
			v189 = {
				fn15("#6FAACC")
			}
		elseif v190 then
			v189 = {
				fn15("#5FAF6F")
			}
		else
			v189 = {
				fn15("#A84F5A")
			}
		end

		local v191 = v25.startgold.x
		local v192 = v25.startgold.y
		local v193 = v25.startgold2.x
		local v194 = v25.startgold2.y
		local unlockLineProgress9 = v39.unlockLineProgress
		local v195 = v191 + (v193 - v191) * unlockLineProgress9
		local v196 = v192 + (v194 - v192) * unlockLineProgress9
		local prevBlend9, prevAlphaMode9 = love.graphics.getBlendMode()

		love.graphics.setBlendMode("add", "alphamultiply")

		local v197 = 0.18
		local v198 = 6
		local v199 = 10
		local v200 = 2.3

		for i12 = 1, v199 do
			local v201 = (i12 - 0.5) / v199
			local v202 = v198 * v201^1.05
			local v203 = v197 * math.exp(-v201 * v200) * 0.7

			love.graphics.setColor(v189[1], v189[2], v189[3], v203)
			love.graphics.setLineWidth(2 + v202 * 1.2)
			love.graphics.line(v191, v192, v195, v196)
		end

		love.graphics.setBlendMode(prevBlend9 or "alpha", prevAlphaMode9 or "alphamultiply")
		love.graphics.setColor(v189[1], v189[2], v189[3], 1)
		love.graphics.setLineWidth(2)
		love.graphics.line(v191, v192, v195, v196)
		love.graphics.setLineWidth(1)
	end

	local v204 = fn12("maxunit")

	if (v26 or v204.isDisappearing) and v204.unlockLineProgress > 0 then
		local v205 = {
			1,
			1,
			1,
			1
		}
		local maxunit = s57.maxunit
		local maxed10 = maxunit.maxed or false
		local v206 = a1 >= maxunit.cost

		if maxed10 then
			v205 = {
				fn15("#6FAACC")
			}
		elseif v206 then
			v205 = {
				fn15("#5FAF6F")
			}
		else
			v205 = {
				fn15("#A84F5A")
			}
		end

		local v207 = v25.slotodds.x
		local v208 = v25.slotodds.y
		local v209 = v25.maxunit.x
		local v210 = v25.maxunit.y
		local unlockLineProgress10 = v204.unlockLineProgress
		local v211 = v207 + (v209 - v207) * unlockLineProgress10
		local v212 = v208 + (v210 - v208) * unlockLineProgress10
		local prevBlend10, prevAlphaMode10 = love.graphics.getBlendMode()

		love.graphics.setBlendMode("add", "alphamultiply")

		local v213 = 0.18
		local v214 = 0
		local v215 = 0
		local v216 = 6
		local v217 = 10
		local v218 = 2.3
		local v219 = v213 + v214 * 1

		for i13 = 1, v217 do
			local v220 = (i13 - 0.5) / v217
			local v221 = v216 * v220^1.05
			local v222 = v219 * math.exp(-v220 * v218) * 0.7

			love.graphics.setColor(v205[1], v205[2], v205[3], v222)
			love.graphics.setLineWidth(2 + v221 * 1.2)
			love.graphics.line(v207, v208, v211, v212)
		end

		love.graphics.setBlendMode(prevBlend10 or "alpha", prevAlphaMode10 or "alphamultiply")
		love.graphics.setColor(v205[1], v205[2], v205[3], 1)
		love.graphics.setLineWidth(2)
		love.graphics.line(v207, v208, v211, v212)
		love.graphics.setLineWidth(1)
	end

	if (v40 or v41.isDisappearing) and v41.unlockLineProgress > 0 then
		local v223 = {
			1,
			1,
			1,
			1
		}
		local maxunit2 = s57.maxunit2
		local maxed11 = maxunit2 and maxunit2.maxed or false
		local v224 = maxunit2 and v40 and a1 >= maxunit2.cost

		if maxed11 then
			v223 = {
				fn15("#6FAACC")
			}
		elseif v224 then
			v223 = {
				fn15("#5FAF6F")
			}
		else
			v223 = {
				fn15("#A84F5A")
			}
		end

		local v225 = v25.maxunit.x
		local v226 = v25.maxunit.y
		local v227 = v25.maxunit2.x
		local v228 = v25.maxunit2.y
		local unlockLineProgress11 = v41.unlockLineProgress
		local v229 = v225 + (v227 - v225) * unlockLineProgress11
		local v230 = v226 + (v228 - v226) * unlockLineProgress11
		local prevBlend11, prevAlphaMode11 = love.graphics.getBlendMode()

		love.graphics.setBlendMode("add", "alphamultiply")

		local v231 = 0.18
		local v232 = 6
		local v233 = 10
		local v234 = 2.3

		for i14 = 1, v233 do
			local v235 = (i14 - 0.5) / v233
			local v236 = v232 * v235^1.05
			local v237 = v231 * math.exp(-v235 * v234) * 0.7

			love.graphics.setColor(v223[1], v223[2], v223[3], v237)
			love.graphics.setLineWidth(2 + v236 * 1.2)
			love.graphics.line(v225, v226, v229, v230)
		end

		love.graphics.setBlendMode(prevBlend11 or "alpha", prevAlphaMode11 or "alphamultiply")
		love.graphics.setColor(v223[1], v223[2], v223[3], 1)
		love.graphics.setLineWidth(2)
		love.graphics.line(v225, v226, v229, v230)
		love.graphics.setLineWidth(1)
	end

	if (v43 or v42.isDisappearing) and v42.unlockLineProgress > 0 then
		local v238 = {
			1,
			1,
			1,
			1
		}
		local maxunit3 = s57.maxunit3
		local maxed12 = maxunit3 and maxunit3.maxed or false
		local v239 = maxunit3 and v43 and a1 >= maxunit3.cost

		if maxed12 then
			v238 = {
				fn15("#6FAACC")
			}
		elseif v239 then
			v238 = {
				fn15("#5FAF6F")
			}
		else
			v238 = {
				fn15("#A84F5A")
			}
		end

		local v240 = v25.maxunit2.x
		local v241 = v25.maxunit2.y
		local v242 = v25.maxunit3.x
		local v243 = v25.maxunit3.y
		local unlockLineProgress12 = v42.unlockLineProgress
		local v244 = v240 + (v242 - v240) * unlockLineProgress12
		local v245 = v241 + (v243 - v241) * unlockLineProgress12
		local prevBlend12, prevAlphaMode12 = love.graphics.getBlendMode()

		love.graphics.setBlendMode("add", "alphamultiply")

		local v246 = 0.18
		local v247 = 6
		local v248 = 10
		local v249 = 2.3

		for i15 = 1, v248 do
			local v250 = (i15 - 0.5) / v248
			local v251 = v247 * v250^1.05
			local v252 = v246 * math.exp(-v250 * v249) * 0.7

			love.graphics.setColor(v238[1], v238[2], v238[3], v252)
			love.graphics.setLineWidth(2 + v251 * 1.2)
			love.graphics.line(v240, v241, v244, v245)
		end

		love.graphics.setBlendMode(prevBlend12 or "alpha", prevAlphaMode12 or "alphamultiply")
		love.graphics.setColor(v238[1], v238[2], v238[3], 1)
		love.graphics.setLineWidth(2)
		love.graphics.line(v240, v241, v244, v245)
		love.graphics.setLineWidth(1)
	end

	if false and (v40 or v44.isDisappearing) and v44.unlockLineProgress > 0 then
		local v253 = {
			1,
			1,
			1,
			1
		}
		local preptime = s57.preptime
		local maxed13 = preptime and preptime.maxed or false
		local v254 = preptime and v40 and a1 >= preptime.cost

		if maxed13 then
			v253 = {
				fn15("#6FAACC")
			}
		elseif v254 then
			v253 = {
				fn15("#5FAF6F")
			}
		else
			v253 = {
				fn15("#A84F5A")
			}
		end

		local v255 = v25.maxunit.x
		local v256 = v25.maxunit.y
		local v257 = v25.preptime.x
		local v258 = v25.preptime.y
		local unlockLineProgress13 = v44.unlockLineProgress
		local v259 = v255 + (v257 - v255) * unlockLineProgress13
		local v260 = v256 + (v258 - v256) * unlockLineProgress13
		local prevBlend13, prevAlphaMode13 = love.graphics.getBlendMode()

		love.graphics.setBlendMode("add", "alphamultiply")

		local v261 = 0.18
		local v262 = 6
		local v263 = 10
		local v264 = 2.3

		for i16 = 1, v263 do
			local v265 = (i16 - 0.5) / v263
			local v266 = v262 * v265^1.05
			local v267 = v261 * math.exp(-v265 * v264) * 0.7

			love.graphics.setColor(v253[1], v253[2], v253[3], v267)
			love.graphics.setLineWidth(2 + v266 * 1.2)
			love.graphics.line(v255, v256, v259, v260)
		end

		love.graphics.setBlendMode(prevBlend13 or "alpha", prevAlphaMode13 or "alphamultiply")
		love.graphics.setColor(v253[1], v253[2], v253[3], 1)
		love.graphics.setLineWidth(2)
		love.graphics.line(v255, v256, v259, v260)
		love.graphics.setLineWidth(1)
	end

	for k10, v10 in pairs(s57) do
		local parent = v10.parent
		local v268 = parent and fn12(k10)
		local v269 = parent and s57[parent] and s57[parent].maxed == true
		local v270 = parent and s57[parent]
		local v271 = v10.maxed == true and v270 ~= nil and v270.parent ~= nil and s57[v270.parent] ~= nil and s57[v270.parent].maxed == true

		if v268 and (v269 or v271 or v268.isDisappearing) and v268.unlockLineProgress > 0 then
			local maxed14 = v10.maxed and "#6FAACC" or v269 and fn25(k10) and a1 >= v10.cost and "#5FAF6F" or "#A84F5A"
			local v272, v273, v274 = fn15(maxed14)
			local v275 = v25[parent]
			local v276 = v25[k10]
			local unlockLineProgress14 = v268.unlockLineProgress
			local v277 = v275.x + (v276.x - v275.x) * unlockLineProgress14
			local v278 = v275.y + (v276.y - v275.y) * unlockLineProgress14
			local prevBlend14, prevAlphaMode14 = love.graphics.getBlendMode()

			love.graphics.setBlendMode("add", "alphamultiply")

			for i17 = 1, 10 do
				local v279 = (i17 - 0.5) / 10
				local v280 = 6 * v279^1.05

				love.graphics.setColor(v272, v273, v274, 0.18 * math.exp(-v279 * 2.3) * 0.7)
				love.graphics.setLineWidth(2 + v280 * 1.2)
				love.graphics.line(v275.x, v275.y, v277, v278)
			end

			love.graphics.setBlendMode(prevBlend14 or "alpha", prevAlphaMode14 or "alphamultiply")
			love.graphics.setColor(v272, v273, v274, 1)
			love.graphics.setLineWidth(2)
			love.graphics.line(v275.x, v275.y, v277, v278)
			love.graphics.setLineWidth(1)
		end
	end

	if false and v45.isDisappearing and v45.unlockLineProgress > 0 then
		local v281 = {
			1,
			1,
			1,
			1
		}
		local preptime2 = s57.preptime2
		local maxed15 = preptime2 and preptime2.maxed or false
		local v282 = preptime2 and prepTimePurchased and a1 >= preptime2.cost

		if maxed15 then
			v281 = {
				fn15("#6FAACC")
			}
		elseif v282 then
			v281 = {
				fn15("#5FAF6F")
			}
		else
			v281 = {
				fn15("#A84F5A")
			}
		end

		local v283 = v25.preptime.x
		local v284 = v25.preptime.y
		local v285 = v25.preptime2.x
		local v286 = v25.preptime2.y
		local unlockLineProgress15 = v45.unlockLineProgress
		local v287 = v283 + (v285 - v283) * unlockLineProgress15
		local v288 = v284 + (v286 - v284) * unlockLineProgress15
		local prevBlend15, prevAlphaMode15 = love.graphics.getBlendMode()

		love.graphics.setBlendMode("add", "alphamultiply")

		local v289 = 0.18
		local v290 = 6
		local v291 = 10
		local v292 = 2.3

		for i18 = 1, v291 do
			local v293 = (i18 - 0.5) / v291
			local v294 = v290 * v293^1.05
			local v295 = v289 * math.exp(-v293 * v292) * 0.7

			love.graphics.setColor(v281[1], v281[2], v281[3], v295)
			love.graphics.setLineWidth(2 + v294 * 1.2)
			love.graphics.line(v283, v284, v287, v288)
		end

		love.graphics.setBlendMode(prevBlend15 or "alpha", prevAlphaMode15 or "alphamultiply")
		love.graphics.setColor(v281[1], v281[2], v281[3], 1)
		love.graphics.setLineWidth(2)
		love.graphics.line(v283, v284, v287, v288)
		love.graphics.setLineWidth(1)
	end

	if false and v46.isDisappearing and v46.unlockLineProgress > 0 then
		local v296 = {
			1,
			1,
			1,
			1
		}
		local preptimerdisabled = s57.preptimerdisabled
		local maxed16 = preptimerdisabled and preptimerdisabled.maxed or false
		local v297 = preptimerdisabled and prepTime2Purchased and a1 >= preptimerdisabled.cost

		if maxed16 then
			v296 = {
				fn15("#6FAACC")
			}
		elseif v297 then
			v296 = {
				fn15("#5FAF6F")
			}
		else
			v296 = {
				fn15("#A84F5A")
			}
		end

		local v298 = v25.preptime2.x
		local v299 = v25.preptime2.y
		local v300 = v25.preptimerdisabled.x
		local v301 = v25.preptimerdisabled.y
		local unlockLineProgress16 = v46.unlockLineProgress
		local v302 = v298 + (v300 - v298) * unlockLineProgress16
		local v303 = v299 + (v301 - v299) * unlockLineProgress16
		local prevBlend16, prevAlphaMode16 = love.graphics.getBlendMode()

		love.graphics.setBlendMode("add", "alphamultiply")

		local v304 = 0.18
		local v305 = 6
		local v306 = 10
		local v307 = 2.3

		for i19 = 1, v306 do
			local v308 = (i19 - 0.5) / v306
			local v309 = v305 * v308^1.05
			local v310 = v304 * math.exp(-v308 * v307) * 0.7

			love.graphics.setColor(v296[1], v296[2], v296[3], v310)
			love.graphics.setLineWidth(2 + v309 * 1.2)
			love.graphics.line(v298, v299, v302, v303)
		end

		love.graphics.setBlendMode(prevBlend16 or "alpha", prevAlphaMode16 or "alphamultiply")
		love.graphics.setColor(v296[1], v296[2], v296[3], 1)
		love.graphics.setLineWidth(2)
		love.graphics.line(v298, v299, v302, v303)
		love.graphics.setLineWidth(1)
	end

	local v311 = fn12("slotadvanced")
	local v312 = v26

	if (v312 or v311.isDisappearing) and v311.unlockLineProgress > 0 then
		local v313 = {
			1,
			1,
			1,
			1
		}
		local slotadvanced = s57.slotadvanced
		local maxed17 = slotadvanced and slotadvanced.maxed or false
		local v314 = slotadvanced and fn25("slotadvanced") and a1 >= slotadvanced.cost

		if maxed17 then
			v313 = {
				fn15("#6FAACC")
			}
		elseif v314 then
			v313 = {
				fn15("#5FAF6F")
			}
		else
			v313 = {
				fn15("#A84F5A")
			}
		end

		local v315 = v25.slotodds.x
		local v316 = v25.slotodds.y
		local v317 = v25.slotadvanced.x
		local v318 = v25.slotadvanced.y
		local unlockLineProgress17 = v311.unlockLineProgress
		local v319 = v315 + (v317 - v315) * unlockLineProgress17
		local v320 = v316 + (v318 - v316) * unlockLineProgress17
		local prevBlend17, prevAlphaMode17 = love.graphics.getBlendMode()

		love.graphics.setBlendMode("add", "alphamultiply")

		local v321 = 0.18
		local v322 = 6
		local v323 = 10
		local v324 = 2.3

		for i20 = 1, v323 do
			local v325 = (i20 - 0.5) / v323
			local v326 = v322 * v325^1.05
			local v327 = v321 * math.exp(-v325 * v324) * 0.7

			love.graphics.setColor(v313[1], v313[2], v313[3], v327)
			love.graphics.setLineWidth(2 + v326 * 1.2)
			love.graphics.line(v315, v316, v319, v320)
		end

		love.graphics.setBlendMode(prevBlend17 or "alpha", prevAlphaMode17 or "alphamultiply")
		love.graphics.setColor(v313[1], v313[2], v313[3], 1)
		love.graphics.setLineWidth(2)
		love.graphics.line(v315, v316, v319, v320)
		love.graphics.setLineWidth(1)
	end

	if (v48 or v49.isDisappearing) and v49.unlockLineProgress > 0 then
		local v328 = {
			1,
			1,
			1,
			1
		}
		local corereroll = s57.corereroll
		local maxed18 = corereroll and corereroll.maxed or false
		local v329 = corereroll and v48 and a1 >= corereroll.cost

		if maxed18 then
			v328 = {
				fn15("#6FAACC")
			}
		elseif v329 then
			v328 = {
				fn15("#5FAF6F")
			}
		else
			v328 = {
				fn15("#A84F5A")
			}
		end

		local v330 = v25.slotadvanced.x
		local v331 = v25.slotadvanced.y
		local v332 = v25.corereroll.x
		local v333 = v25.corereroll.y
		local unlockLineProgress18 = v49.unlockLineProgress
		local v334 = v330 + (v332 - v330) * unlockLineProgress18
		local v335 = v331 + (v333 - v331) * unlockLineProgress18
		local prevBlend18, prevAlphaMode18 = love.graphics.getBlendMode()

		love.graphics.setBlendMode("add", "alphamultiply")

		local v336 = 0.18
		local v337 = 6
		local v338 = 10
		local v339 = 2.3

		for i21 = 1, v338 do
			local v340 = (i21 - 0.5) / v338
			local v341 = v337 * v340^1.05
			local v342 = v336 * math.exp(-v340 * v339) * 0.7

			love.graphics.setColor(v328[1], v328[2], v328[3], v342)
			love.graphics.setLineWidth(2 + v341 * 1.2)
			love.graphics.line(v330, v331, v334, v335)
		end

		love.graphics.setBlendMode(prevBlend18 or "alpha", prevAlphaMode18 or "alphamultiply")
		love.graphics.setColor(v328[1], v328[2], v328[3], 1)
		love.graphics.setLineWidth(2)
		love.graphics.line(v330, v331, v334, v335)
		love.graphics.setLineWidth(1)
	end

	if (v51 or v50.isDisappearing) and v50.unlockLineProgress > 0 then
		local v343 = {
			1,
			1,
			1,
			1
		}
		local firstcorespin = s57.firstcorespin
		local maxed19 = firstcorespin and firstcorespin.maxed or false
		local v344 = firstcorespin and v51 and a1 >= firstcorespin.cost

		if maxed19 then
			v343 = {
				fn15("#6FAACC")
			}
		elseif v344 then
			v343 = {
				fn15("#5FAF6F")
			}
		else
			v343 = {
				fn15("#A84F5A")
			}
		end

		local v345 = v25.corereroll.x
		local v346 = v25.corereroll.y
		local v347 = v25.firstcorespin.x
		local v348 = v25.firstcorespin.y
		local unlockLineProgress19 = v50.unlockLineProgress
		local v349 = v345 + (v347 - v345) * unlockLineProgress19
		local v350 = v346 + (v348 - v346) * unlockLineProgress19
		local prevBlend19, prevAlphaMode19 = love.graphics.getBlendMode()

		love.graphics.setBlendMode("add", "alphamultiply")

		local v351 = 0.18
		local v352 = 6
		local v353 = 10
		local v354 = 2.3

		for i22 = 1, v353 do
			local v355 = (i22 - 0.5) / v353
			local v356 = v352 * v355^1.05
			local v357 = v351 * math.exp(-v355 * v354) * 0.7

			love.graphics.setColor(v343[1], v343[2], v343[3], v357)
			love.graphics.setLineWidth(2 + v356 * 1.2)
			love.graphics.line(v345, v346, v349, v350)
		end

		love.graphics.setBlendMode(prevBlend19 or "alpha", prevAlphaMode19 or "alphamultiply")
		love.graphics.setColor(v343[1], v343[2], v343[3], 1)
		love.graphics.setLineWidth(2)
		love.graphics.line(v345, v346, v349, v350)
		love.graphics.setLineWidth(1)
	end

	if (v53 or v52.isDisappearing) and v52.unlockLineProgress > 0 then
		local v358 = {
			1,
			1,
			1,
			1
		}
		local firstcoreuncommon = s57.firstcoreuncommon
		local maxed20 = firstcoreuncommon and firstcoreuncommon.maxed or false
		local v359 = firstcoreuncommon and v53 and a1 >= firstcoreuncommon.cost

		if maxed20 then
			v358 = {
				fn15("#6FAACC")
			}
		elseif v359 then
			v358 = {
				fn15("#5FAF6F")
			}
		else
			v358 = {
				fn15("#A84F5A")
			}
		end

		local v360 = v25.firstcorespin.x
		local v361 = v25.firstcorespin.y
		local v362 = v25.firstcoreuncommon.x
		local v363 = v25.firstcoreuncommon.y
		local unlockLineProgress20 = v52.unlockLineProgress
		local v364 = v360 + (v362 - v360) * unlockLineProgress20
		local v365 = v361 + (v363 - v361) * unlockLineProgress20
		local prevBlend20, prevAlphaMode20 = love.graphics.getBlendMode()

		love.graphics.setBlendMode("add", "alphamultiply")

		local v366 = 0.18
		local v367 = 6
		local v368 = 10
		local v369 = 2.3

		for i23 = 1, v368 do
			local v370 = (i23 - 0.5) / v368
			local v371 = v367 * v370^1.05
			local v372 = v366 * math.exp(-v370 * v369) * 0.7

			love.graphics.setColor(v358[1], v358[2], v358[3], v372)
			love.graphics.setLineWidth(2 + v371 * 1.2)
			love.graphics.line(v360, v361, v364, v365)
		end

		love.graphics.setBlendMode(prevBlend20 or "alpha", prevAlphaMode20 or "alphamultiply")
		love.graphics.setColor(v358[1], v358[2], v358[3], 1)
		love.graphics.setLineWidth(2)
		love.graphics.line(v360, v361, v364, v365)
		love.graphics.setLineWidth(1)
	end

	if (v48 or v54.isDisappearing) and v54.unlockLineProgress > 0 then
		local v373 = {
			1,
			1,
			1,
			1
		}
		local shopreroll = s57.shopreroll
		local maxed21 = shopreroll and shopreroll.maxed or false
		local v374 = shopreroll and v48 and a1 >= shopreroll.cost

		if maxed21 then
			v373 = {
				fn15("#6FAACC")
			}
		elseif v374 then
			v373 = {
				fn15("#5FAF6F")
			}
		else
			v373 = {
				fn15("#A84F5A")
			}
		end

		local v375 = v25.slotadvanced.x
		local v376 = v25.slotadvanced.y
		local v377 = v25.shopreroll.x
		local v378 = v25.shopreroll.y
		local unlockLineProgress21 = v54.unlockLineProgress
		local v379 = v375 + (v377 - v375) * unlockLineProgress21
		local v380 = v376 + (v378 - v376) * unlockLineProgress21
		local prevBlend21, prevAlphaMode21 = love.graphics.getBlendMode()

		love.graphics.setBlendMode("add", "alphamultiply")

		local v381 = 0.18
		local v382 = 6
		local v383 = 10
		local v384 = 2.3

		for i24 = 1, v383 do
			local v385 = (i24 - 0.5) / v383
			local v386 = v382 * v385^1.05
			local v387 = v381 * math.exp(-v385 * v384) * 0.7

			love.graphics.setColor(v373[1], v373[2], v373[3], v387)
			love.graphics.setLineWidth(2 + v386 * 1.2)
			love.graphics.line(v375, v376, v379, v380)
		end

		love.graphics.setBlendMode(prevBlend21 or "alpha", prevAlphaMode21 or "alphamultiply")
		love.graphics.setColor(v373[1], v373[2], v373[3], 1)
		love.graphics.setLineWidth(2)
		love.graphics.line(v375, v376, v379, v380)
		love.graphics.setLineWidth(1)
	end

	if false and (v56 or v60.isDisappearing) and v60.unlockLineProgress > 0 then
		local v388 = {
			1,
			1,
			1,
			1
		}
		local shoppin = s57.shoppin
		local maxed22 = shoppin and shoppin.maxed or false
		local v389 = shoppin and v56 and fn25("shoppin") and a1 >= shoppin.cost

		if maxed22 then
			v388 = {
				fn15("#6FAACC")
			}
		elseif v389 then
			v388 = {
				fn15("#5FAF6F")
			}
		else
			v388 = {
				fn15("#A84F5A")
			}
		end

		local v390 = v25.shopreroll.x
		local v391 = v25.shopreroll.y
		local v392 = v25.shoppin.x
		local v393 = v25.shoppin.y
		local unlockLineProgress22 = v60.unlockLineProgress
		local v394 = v390 + (v392 - v390) * unlockLineProgress22
		local v395 = v391 + (v393 - v391) * unlockLineProgress22
		local prevBlend22, prevAlphaMode22 = love.graphics.getBlendMode()

		love.graphics.setBlendMode("add", "alphamultiply")

		local v396 = 0.18
		local v397 = 6
		local v398 = 10
		local v399 = 2.3

		for i25 = 1, v398 do
			local v400 = (i25 - 0.5) / v398
			local v401 = v397 * v400^1.05
			local v402 = v396 * math.exp(-v400 * v399) * 0.7

			love.graphics.setColor(v388[1], v388[2], v388[3], v402)
			love.graphics.setLineWidth(2 + v401 * 1.2)
			love.graphics.line(v390, v391, v394, v395)
		end

		love.graphics.setBlendMode(prevBlend22 or "alpha", prevAlphaMode22 or "alphamultiply")
		love.graphics.setColor(v388[1], v388[2], v388[3], 1)
		love.graphics.setLineWidth(2)
		love.graphics.line(v390, v391, v394, v395)
		love.graphics.setLineWidth(1)
	end

	if false and (v56 or v59.isDisappearing) and v59.unlockLineProgress > 0 then
		local v403 = {
			1,
			1,
			1,
			1
		}
		local itemresearch = s57.itemresearch
		local maxed23 = itemresearch and itemresearch.maxed or false
		local v404 = itemresearch and v56 and fn25("itemresearch") and a1 >= itemresearch.cost

		if maxed23 then
			v403 = {
				fn15("#6FAACC")
			}
		elseif v404 then
			v403 = {
				fn15("#5FAF6F")
			}
		else
			v403 = {
				fn15("#A84F5A")
			}
		end

		local v405 = v25.shopreroll.x
		local v406 = v25.shopreroll.y
		local v407 = v25.itemresearch.x
		local v408 = v25.itemresearch.y
		local unlockLineProgress23 = v59.unlockLineProgress
		local v409 = v405 + (v407 - v405) * unlockLineProgress23
		local v410 = v406 + (v408 - v406) * unlockLineProgress23
		local prevBlend23, prevAlphaMode23 = love.graphics.getBlendMode()

		love.graphics.setBlendMode("add", "alphamultiply")

		local v411 = 0.18
		local v412 = 6
		local v413 = 10
		local v414 = 2.3

		for i26 = 1, v413 do
			local v415 = (i26 - 0.5) / v413
			local v416 = v412 * v415^1.05
			local v417 = v411 * math.exp(-v415 * v414) * 0.7

			love.graphics.setColor(v403[1], v403[2], v403[3], v417)
			love.graphics.setLineWidth(2 + v416 * 1.2)
			love.graphics.line(v405, v406, v409, v410)
		end

		love.graphics.setBlendMode(prevBlend23 or "alpha", prevAlphaMode23 or "alphamultiply")
		love.graphics.setColor(v403[1], v403[2], v403[3], 1)
		love.graphics.setLineWidth(2)
		love.graphics.line(v405, v406, v409, v410)
		love.graphics.setLineWidth(1)
	end

	if (v56 or v55.isDisappearing) and v55.unlockLineProgress > 0 then
		local v418 = {
			1,
			1,
			1,
			1
		}
		local iteminventory = s57.iteminventory
		local maxed24 = iteminventory and iteminventory.maxed or false
		local v419 = iteminventory and v56 and fn25("iteminventory") and a1 >= iteminventory.cost

		if maxed24 then
			v418 = {
				fn15("#6FAACC")
			}
		elseif v419 then
			v418 = {
				fn15("#5FAF6F")
			}
		else
			v418 = {
				fn15("#A84F5A")
			}
		end

		local v420 = v25.shopreroll.x
		local v421 = v25.shopreroll.y
		local v422 = v25.iteminventory.x
		local v423 = v25.iteminventory.y
		local unlockLineProgress24 = v55.unlockLineProgress
		local v424 = v420 + (v422 - v420) * unlockLineProgress24
		local v425 = v421 + (v423 - v421) * unlockLineProgress24
		local prevBlend24, prevAlphaMode24 = love.graphics.getBlendMode()

		love.graphics.setBlendMode("add", "alphamultiply")

		local v426 = 0.18
		local v427 = 6
		local v428 = 10
		local v429 = 2.3

		for i27 = 1, v428 do
			local v430 = (i27 - 0.5) / v428
			local v431 = v427 * v430^1.05
			local v432 = v426 * math.exp(-v430 * v429) * 0.7

			love.graphics.setColor(v418[1], v418[2], v418[3], v432)
			love.graphics.setLineWidth(2 + v431 * 1.2)
			love.graphics.line(v420, v421, v424, v425)
		end

		love.graphics.setBlendMode(prevBlend24 or "alpha", prevAlphaMode24 or "alphamultiply")
		love.graphics.setColor(v418[1], v418[2], v418[3], 1)
		love.graphics.setLineWidth(2)
		love.graphics.line(v420, v421, v424, v425)
		love.graphics.setLineWidth(1)
	end

	if (v57 or v58.isDisappearing) and v58.unlockLineProgress > 0 then
		local v433 = {
			1,
			1,
			1,
			1
		}
		local iteminventory2 = s57.iteminventory2
		local maxed25 = iteminventory2 and iteminventory2.maxed or false
		local v434 = iteminventory2 and v57 and fn25("iteminventory2") and a1 >= iteminventory2.cost

		if maxed25 then
			v433 = {
				fn15("#6FAACC")
			}
		elseif v434 then
			v433 = {
				fn15("#5FAF6F")
			}
		else
			v433 = {
				fn15("#A84F5A")
			}
		end

		local v435 = v25.iteminventory.x
		local v436 = v25.iteminventory.y
		local v437 = v25.iteminventory2.x
		local v438 = v25.iteminventory2.y
		local unlockLineProgress25 = v58.unlockLineProgress
		local v439 = v435 + (v437 - v435) * unlockLineProgress25
		local v440 = v436 + (v438 - v436) * unlockLineProgress25
		local prevBlend25, prevAlphaMode25 = love.graphics.getBlendMode()

		love.graphics.setBlendMode("add", "alphamultiply")

		local v441 = 0.18
		local v442 = 6
		local v443 = 10
		local v444 = 2.3

		for i28 = 1, v443 do
			local v445 = (i28 - 0.5) / v443
			local v446 = v442 * v445^1.05
			local v447 = v441 * math.exp(-v445 * v444) * 0.7

			love.graphics.setColor(v433[1], v433[2], v433[3], v447)
			love.graphics.setLineWidth(2 + v446 * 1.2)
			love.graphics.line(v435, v436, v439, v440)
		end

		love.graphics.setBlendMode(prevBlend25 or "alpha", prevAlphaMode25 or "alphamultiply")
		love.graphics.setColor(v433[1], v433[2], v433[3], 1)
		love.graphics.setLineWidth(2)
		love.graphics.line(v435, v436, v439, v440)
		love.graphics.setLineWidth(1)
	end

	if (v48 or v47.isDisappearing) and v47.unlockLineProgress > 0 then
		local v448 = {
			1,
			1,
			1,
			1
		}
		local slotadvanced2 = s57.slotadvanced2
		local maxed26 = slotadvanced2 and slotadvanced2.maxed or false
		local v449 = slotadvanced2 and v48 and a1 >= slotadvanced2.cost

		if maxed26 then
			v448 = {
				fn15("#6FAACC")
			}
		elseif v449 then
			v448 = {
				fn15("#5FAF6F")
			}
		else
			v448 = {
				fn15("#A84F5A")
			}
		end

		local v450 = v25.slotadvanced.x
		local v451 = v25.slotadvanced.y
		local v452 = v25.slotadvanced2.x
		local v453 = v25.slotadvanced2.y
		local unlockLineProgress26 = v47.unlockLineProgress
		local v454 = v450 + (v452 - v450) * unlockLineProgress26
		local v455 = v451 + (v453 - v451) * unlockLineProgress26
		local prevBlend26, prevAlphaMode26 = love.graphics.getBlendMode()

		love.graphics.setBlendMode("add", "alphamultiply")

		local v456 = 0.18
		local v457 = 6
		local v458 = 10
		local v459 = 2.3

		for i29 = 1, v458 do
			local v460 = (i29 - 0.5) / v458
			local v461 = v457 * v460^1.05
			local v462 = v456 * math.exp(-v460 * v459) * 0.7

			love.graphics.setColor(v448[1], v448[2], v448[3], v462)
			love.graphics.setLineWidth(2 + v461 * 1.2)
			love.graphics.line(v450, v451, v454, v455)
		end

		love.graphics.setBlendMode(prevBlend26 or "alpha", prevAlphaMode26 or "alphamultiply")
		love.graphics.setColor(v448[1], v448[2], v448[3], 1)
		love.graphics.setLineWidth(2)
		love.graphics.line(v450, v451, v454, v455)
		love.graphics.setLineWidth(1)
	end

	if (v62 or v61.isDisappearing) and v61.unlockLineProgress > 0 then
		local v463 = {
			1,
			1,
			1,
			1
		}
		local slotadvanced3 = s57.slotadvanced3
		local maxed27 = slotadvanced3 and slotadvanced3.maxed or false
		local v464 = slotadvanced3 and v62 and a1 >= slotadvanced3.cost

		if maxed27 then
			v463 = {
				fn15("#6FAACC")
			}
		elseif v464 then
			v463 = {
				fn15("#5FAF6F")
			}
		else
			v463 = {
				fn15("#A84F5A")
			}
		end

		local v465 = v25.slotadvanced2.x
		local v466 = v25.slotadvanced2.y
		local v467 = v25.slotadvanced3.x
		local v468 = v25.slotadvanced3.y
		local unlockLineProgress27 = v61.unlockLineProgress
		local v469 = v465 + (v467 - v465) * unlockLineProgress27
		local v470 = v466 + (v468 - v466) * unlockLineProgress27
		local prevBlend27, prevAlphaMode27 = love.graphics.getBlendMode()

		love.graphics.setBlendMode("add", "alphamultiply")

		local v471 = 0.18
		local v472 = 6
		local v473 = 10
		local v474 = 2.3

		for i30 = 1, v473 do
			local v475 = (i30 - 0.5) / v473
			local v476 = v472 * v475^1.05
			local v477 = v471 * math.exp(-v475 * v474) * 0.7

			love.graphics.setColor(v463[1], v463[2], v463[3], v477)
			love.graphics.setLineWidth(2 + v476 * 1.2)
			love.graphics.line(v465, v466, v469, v470)
		end

		love.graphics.setBlendMode(prevBlend27 or "alpha", prevAlphaMode27 or "alphamultiply")
		love.graphics.setColor(v463[1], v463[2], v463[3], 1)
		love.graphics.setLineWidth(2)
		love.graphics.line(v465, v466, v469, v470)
		love.graphics.setLineWidth(1)
	end

	if (v64 or v63.isDisappearing) and v63.unlockLineProgress > 0 then
		local v478 = {
			1,
			1,
			1,
			1
		}
		local slotrare = s57.slotrare
		local maxed28 = slotrare and slotrare.maxed or false
		local v479 = slotrare and v64 and fn25("slotrare") and a1 >= slotrare.cost

		if maxed28 then
			v478 = {
				fn15("#6FAACC")
			}
		elseif v479 then
			v478 = {
				fn15("#5FAF6F")
			}
		else
			v478 = {
				fn15("#A84F5A")
			}
		end

		local v480 = v25.slotadvanced3.x
		local v481 = v25.slotadvanced3.y
		local v482 = v25.slotrare.x
		local v483 = v25.slotrare.y
		local unlockLineProgress28 = v63.unlockLineProgress
		local v484 = v480 + (v482 - v480) * unlockLineProgress28
		local v485 = v481 + (v483 - v481) * unlockLineProgress28
		local prevBlend28, prevAlphaMode28 = love.graphics.getBlendMode()

		love.graphics.setBlendMode("add", "alphamultiply")

		local v486 = 0.18
		local v487 = 6
		local v488 = 10
		local v489 = 2.3

		for i31 = 1, v488 do
			local v490 = (i31 - 0.5) / v488
			local v491 = v487 * v490^1.05
			local v492 = v486 * math.exp(-v490 * v489) * 0.7

			love.graphics.setColor(v478[1], v478[2], v478[3], v492)
			love.graphics.setLineWidth(2 + v491 * 1.2)
			love.graphics.line(v480, v481, v484, v485)
		end

		love.graphics.setBlendMode(prevBlend28 or "alpha", prevAlphaMode28 or "alphamultiply")
		love.graphics.setColor(v478[1], v478[2], v478[3], 1)
		love.graphics.setLineWidth(2)
		love.graphics.line(v480, v481, v484, v485)
		love.graphics.setLineWidth(1)
	end

	local function fn46(a3, img4, a4, a5)
		local v687 = fn12(a3)
		local v688 = s57[a3]
		local maxed31 = v688.maxed or false
		local v689 = fn25(a3) and a1 >= v688.cost
		local v690 = {
			1,
			1,
			1,
			1
		}

		if maxed31 then
			v690 = {
				fn15("#6FAACC")
			}
		elseif v689 then
			v690 = {
				fn15("#5FAF6F")
			}
		else
			v690 = {
				fn15("#A84F5A")
			}
		end

		local imgW4, imgH4 = img4:getDimensions()
		local scaleX = v687.scaleX or 1
		local scaleY = v687.scaleY or 1
		local v691 = a4

		if v687.shakeT > 0 then
			v691 = v691 + v687.shakeX
		end

		local v692 = math.max(scaleX, scaleY)
		local v693 = v691 - imgW4 * v692 / 2
		local v694 = a5 - imgH4 * v692 / 2

		s42[a3] = {
			x = v693,
			y = v694,
			w = imgW4 * v692,
			h = imgH4 * v692
		}

		if (v689 or maxed31) and s4 and s5 then
			love.graphics.setShader(s4)

			local now = 0.8 + 0.2 * math.sin(love.timer.getTime() * 3)

			s4:send("glowColor", {
				v690[1],
				v690[2],
				v690[3],
				now
			})

			local v695 = math.max(imgW4, imgH4) * 2 * scaleX

			love.graphics.draw(s5, v691, a5, 0, v695, v695, 0.5, 0.5)
			love.graphics.setShader()
		end

		if v689 and not maxed31 then
			local now2 = love.timer.getTime()
			local v696 = 1 + 0.04 * math.sin(now2 * 3.5)

			scaleX = scaleX * v696
			scaleY = scaleY * v696

			local v697 = 0.05 + 0.05 * math.sin(now2 * 3.5)

			if s3 then
				love.graphics.setShader(s3)
				love.graphics.setColor(1, 1, 1, v697)
				love.graphics.draw(img4, v691, a5, 0, scaleX, scaleY, imgW4 / 2, imgH4 / 2)
				love.graphics.setShader()
			end
		end

		if v689 and not maxed31 then
			local v698 = math.max(0, love.timer.getDelta() or 0)
			local v699 = 1 - math.exp(-3 * v698)

			if #v687.energyParticles < 8 and v699 > love.math.random() then
				table.insert(v687.energyParticles, {
					type = "sparkle",
					life = 0.6,
					x = (love.math.random() - 0.5) * imgW4 * scaleX * 1.2,
					y = (love.math.random() - 0.5) * imgH4 * scaleY * 1.2,
					size = love.math.random(1, 3)
				})
			end

			for i37 = #v687.energyParticles, 1, -1 do
				local energyParticles = v687.energyParticles[i37]

				if energyParticles.type == "sparkle" then
					energyParticles.life = energyParticles.life - v698

					if not (energyParticles.life <= 0) then
						local sinA2 = math.sin(energyParticles.life / 0.6 * math.pi)

						love.graphics.setColor(1, 1, 1, sinA2)

						local size = math.floor(energyParticles.size)

						if not (size < 2) then
							local v700 = math.floor(v691 + energyParticles.x)
							local v701 = math.floor(a5 + energyParticles.y)
							local v702 = math.floor(size / 2)

							love.graphics.rectangle("fill", v700 - v702, v701, size, 1)
							love.graphics.rectangle("fill", v700, v701 - v702, 1, size)
						else
							love.graphics.rectangle("fill", math.floor(v691 + energyParticles.x), math.floor(a5 + energyParticles.y), 1, 1)
						end
					else
						table.remove(v687.energyParticles, i37)
					end
				end
			end
		end

		if s3 then
			love.graphics.setShader(s3)

			local v703 = {
				v690[1],
				v690[2],
				v690[3],
				v690[4]
			}

			if v689 and not maxed31 then
				local v704 = 0.5 + 0.5 * math.sin(v687.pulseT * 2)

				for i38 = 1, 3 do
					v703[i38] = v703[i38] + (1 - v703[i38]) * v704 * 0.5
				end
			end

			love.graphics.setColor(v703)

			local v705 = 0.5
			local v706 = 1.5

			for i39 = -v706, v706, v705 do
				for i40 = -v706, v706, v705 do
					if i39 ~= 0 or i40 ~= 0 then
						love.graphics.draw(img4, v691 + i39 * scaleX, a5 + i40 * scaleY, 0, scaleX, scaleY, imgW4 / 2, imgH4 / 2)
					end
				end
			end

			love.graphics.setShader()
		end

		love.graphics.setColor(1, 1, 1, 1)
		love.graphics.draw(img4, v691, a5, 0, scaleX, scaleY, imgW4 / 2, imgH4 / 2)

		if s45 and v688.nodeId then
			local v707 = s10 or love.graphics.getFont()
			local prevFont = love.graphics.getFont()

			love.graphics.setFont(v707)

			local nodeId = tostring(v688.nodeId)
			local v708 = 0.75
			local width7 = v707:getWidth(nodeId) * v708
			local v709 = math.floor(v691 - width7 / 2)
			local v710 = math.floor(a5 - imgH4 * scaleY / 2 - 12)

			love.graphics.setColor(0, 0, 0, 0.85)
			love.graphics.print(nodeId, v709 + 1, v710 + 1, 0, v708, v708)
			love.graphics.setColor(1, 0.92, 0.35, 1)
			love.graphics.print(nodeId, v709, v710, 0, v708, v708)
			love.graphics.setFont(prevFont)
		end

		if v687.flashT > 0 and s3 then
			love.graphics.setShader(s3)
			love.graphics.setColor(1, 1, 1, v687.flashT / 0.2)
			love.graphics.draw(img4, v691, a5, 0, scaleX, scaleY, imgW4 / 2, imgH4 / 2)
			love.graphics.setShader()
		end

		if v689 or maxed31 then
			local v711 = 0.6

			if v711 > v687.shineT then
				local v712 = v687.shineT / v711

				love.graphics.stencil(function()
					love.graphics.draw(img4, v691, a5, 0, scaleX, scaleY, imgW4 / 2, imgH4 / 2)
				end, "replace", 1)
				love.graphics.setStencilTest("greater", 0)
				love.graphics.setColor(1, 1, 1, 0.6 * (1 - math.abs(v712 - 0.5) * 2))

				local v713 = 20 * scaleX
				local v714 = v691 - imgW4 * scaleX / 2
				local v715 = imgW4 * scaleX
				local v716 = v714 - v713
				local v717 = v716 + (v714 + v715 + v713 - v716) * v712

				love.graphics.push()
				love.graphics.translate(v717, a5)
				love.graphics.rotate(-0.5)

				local v718 = imgH4 * scaleY * 4

				love.graphics.rectangle("fill", -v713 / 2, -v718 / 2, v713, v718)
				love.graphics.pop()
				love.graphics.setStencilTest()
			end
		end

		if s48 == a3 then
			local v719 = 2 * scaleX
			local v720 = 6 * scaleX
			local v721 = 2
			local v722 = imgW4 * scaleX
			local v723 = imgH4 * scaleY
			local v724 = v722 / 2 + v719
			local v725 = v723 / 2 + v719
			local v726 = v691 - v724
			local v727 = a5 - v725
			local v728 = v691 + v724
			local v729 = a5 + v725

			love.graphics.setColor(0, 0, 0, 1)

			local v730 = v721 + 2
			local v731 = v720 + 2
			local v732 = v726 - 1
			local v733 = v727 - 1
			local v734 = v728 + 1
			local v735 = v729 + 1

			love.graphics.rectangle("fill", v732 + 1, v733, v731 - 1, v730)
			love.graphics.rectangle("fill", v732, v733 + 1, v730, v731 - 1)
			love.graphics.rectangle("fill", v734 - v731, v733, v731 - 1, v730)
			love.graphics.rectangle("fill", v734 - v730, v733 + 1, v730, v731 - 1)
			love.graphics.rectangle("fill", v732 + 1, v735 - v730, v731 - 1, v730)
			love.graphics.rectangle("fill", v732, v735 - v731, v730, v731 - 1)
			love.graphics.rectangle("fill", v734 - v731, v735 - v730, v731 - 1, v730)
			love.graphics.rectangle("fill", v734 - v730, v735 - v731, v730, v731 - 1)
			love.graphics.setColor(1, 1, 1, 1)

			local v736 = v726
			local v737 = v727
			local v738 = v728
			local v739 = v729

			love.graphics.rectangle("fill", v736 + 1, v737, v720 - 1, v721)
			love.graphics.rectangle("fill", v736, v737 + 1, v721, v720 - 1)
			love.graphics.rectangle("fill", v738 - v720, v737, v720 - 1, v721)
			love.graphics.rectangle("fill", v738 - v721, v737 + 1, v721, v720 - 1)
			love.graphics.rectangle("fill", v736 + 1, v739 - v721, v720 - 1, v721)
			love.graphics.rectangle("fill", v736, v739 - v720, v721, v720 - 1)
			love.graphics.rectangle("fill", v738 - v720, v739 - v721, v720 - 1, v721)
			love.graphics.rectangle("fill", v738 - v721, v739 - v720, v721, v720 - 1)
		end
	end

	local UpgradeKeystone = require("src.ui.effects").upgrade_keystone
	local list3 = {}

	for idx in pairs(UpgradeKeystone.seen or {}) do
		local v493 = v25[idx]
		local v494 = s57[idx]

		if v493 and v494 and UpgradeKeystone.IDS[idx] then
			local maxed29 = v494.maxed and "maxed" or fn25(idx) and a1 >= v494.cost and "ready" or "locked"
			local v495 = s1[idx]
			local weight = v495 and v495:getWidth() or 32

			list3[#list3 + 1] = {
				x = v493.x - weight / 2,
				y = v493.y - weight / 2,
				w = weight,
				h = weight,
				state = maxed29,
				id = idx,
				size = weight
			}
		end
	end

	UpgradeKeystone.draw(list3, nil, love.timer.getTime())

	local v496 = fn12("maxhp")

	if s1.maxhp and (v26 and v496.revealed or v496.isDisappearing) then
		fn46("maxhp", s1.maxhp, v25.maxhp.x, v25.maxhp.y)
	end

	if s1.noviceshield and (v27 and v28.revealed or v28.isDisappearing) then
		fn46("noviceshield", s1.noviceshield, v25.noviceshield.x, v25.noviceshield.y)
	end

	if s1.startgold and (v27 and v29.revealed or v29.isDisappearing) then
		fn46("startgold", s1.startgold, v25.startgold.x, v25.startgold.y)
	end

	if s1.startingmerccontract and (v36 and v30.revealed or v30.isDisappearing) then
		fn46("startingmerccontract", s1.startingmerccontract, v25.startingmerccontract.x, v25.startingmerccontract.y)
	end

	if s1.comebackspin and (v32 and v31.revealed or v31.isDisappearing) then
		fn46("comebackspin", s1.comebackspin, v25.comebackspin.x, v25.comebackspin.y)
	end

	if s1.gateheal and (v34 and v33.revealed or v33.isDisappearing) then
		fn46("gateheal", s1.gateheal, v25.gateheal.x, v25.gateheal.y)
	end

	if s1.comebackgold and (v36 and v35.revealed or v35.isDisappearing) then
		fn46("comebackgold", s1.comebackgold, v25.comebackgold.x, v25.comebackgold.y)
	end

	if s1.maxhp2 and (v38 and v37.revealed or v37.isDisappearing) then
		fn46("maxhp2", s1.maxhp2, v25.maxhp2.x, v25.maxhp2.y)
	end

	if s1.startgold2 and (v36 and v39.revealed or v39.isDisappearing) then
		fn46("startgold2", s1.startgold2, v25.startgold2.x, v25.startgold2.y)
	end

	if s1.slotodds then
		fn46("slotodds", s1.slotodds, v25.slotodds.x, v25.slotodds.y)
	end

	for k11, v11 in pairs(s57) do
		local parent2 = v11.parent

		if parent2 and s1[k11] and v25[k11] then
			local v497 = fn12(k11)

			if (s57[parent2].maxed or v11.maxed) and v497.revealed or v497.isDisappearing then
				fn46(k11, s1[k11], v25[k11].x, v25[k11].y)
			end
		end
	end

	if s1.slotadvanced and (v312 and v311.revealed or v311.isDisappearing) then
		fn46("slotadvanced", s1.slotadvanced, v25.slotadvanced.x, v25.slotadvanced.y)
	end

	if s1.corereroll and (v48 and v49.revealed or v49.isDisappearing) then
		fn46("corereroll", s1.corereroll, v25.corereroll.x, v25.corereroll.y)
	end

	if s1.firstcorespin and (v51 and v50.revealed or v50.isDisappearing) then
		fn46("firstcorespin", s1.firstcorespin, v25.firstcorespin.x, v25.firstcorespin.y)
	end

	if s1.firstcoreuncommon and (v53 and v52.revealed or v52.isDisappearing) then
		fn46("firstcoreuncommon", s1.firstcoreuncommon, v25.firstcoreuncommon.x, v25.firstcoreuncommon.y)
	end

	if s1.shopreroll and (v48 and v54.revealed or v54.isDisappearing) then
		fn46("shopreroll", s1.shopreroll, v25.shopreroll.x, v25.shopreroll.y)
	end

	if s1.iteminventory and (v56 and v55.revealed or v55.isDisappearing) then
		fn46("iteminventory", s1.iteminventory, v25.iteminventory.x, v25.iteminventory.y)
	end

	if s1.iteminventory2 and (v57 and v58.revealed or v58.isDisappearing) then
		fn46("iteminventory2", s1.iteminventory2, v25.iteminventory2.x, v25.iteminventory2.y)
	end

	if false and s1.itemresearch and (v56 and v59.revealed or v59.isDisappearing) then
		fn46("itemresearch", s1.itemresearch, v25.itemresearch.x, v25.itemresearch.y)
	end

	if false and s1.shoppin and (v56 and v60.revealed or v60.isDisappearing) then
		fn46("shoppin", s1.shoppin, v25.shoppin.x, v25.shoppin.y)
	end

	if s1.slotadvanced2 and (v48 and v47.revealed or v47.isDisappearing) then
		fn46("slotadvanced2", s1.slotadvanced2, v25.slotadvanced2.x, v25.slotadvanced2.y)
	end

	if s1.slotadvanced3 and (v62 and v61.revealed or v61.isDisappearing) then
		fn46("slotadvanced3", s1.slotadvanced3, v25.slotadvanced3.x, v25.slotadvanced3.y)
	end

	if s1.slotrare and (v64 and v63.revealed or v63.isDisappearing) then
		fn46("slotrare", s1.slotrare, v25.slotrare.x, v25.slotrare.y)
	end

	if s1.maxunit and (v26 and v204.revealed or v204.isDisappearing) then
		fn46("maxunit", s1.maxunit, v25.maxunit.x, v25.maxunit.y)
	end

	if s1.maxunit2 and (v40 and v41.revealed or v41.isDisappearing) then
		fn46("maxunit2", s1.maxunit2, v25.maxunit2.x, v25.maxunit2.y)
	end

	if s1.maxunit3 and (v43 and v42.revealed or v42.isDisappearing) then
		fn46("maxunit3", s1.maxunit3, v25.maxunit3.x, v25.maxunit3.y)
	end

	local UpgradeKeystone2 = require("src.ui.effects").upgrade_keystone
	local seen = {}

	for idx2 in pairs(UpgradeKeystone2.IDS) do
		if s42[idx2] then
			seen[idx2] = true
		end
	end

	UpgradeKeystone2.seen = seen

	love.graphics.pop()
	love.graphics.setColor(0, 0, 0, 0.4)

	local v498 = 100

	for i32 = 0, v498 do
		local v499 = 0.6 * (1 - i32 / v498)

		love.graphics.setColor(0, 0, 0, v499)
		love.graphics.rectangle("fill", 0, i32, v1, 1)
		love.graphics.rectangle("fill", 0, v12 - 1 - i32, v1, 1)
		love.graphics.rectangle("fill", i32, 0, 1, v12)
		love.graphics.rectangle("fill", v1 - 1 - i32, 0, 1, v12)
	end

	M.drawSectionTitles(ui2, v25, v1, v12)

	if s6 then
		local imgW, imgH = s6:getDimensions()
		local v500 = 1.5
		local v501 = 20
		local v502 = 10
		local v503 = tostring(a1 or 0)
		local v504 = s8 or love.graphics.getFont()

		love.graphics.setFont(v504)

		local v505 = fn3(v504)
		local scale = 1.1
		local v506 = fn32(v503, v504, scale)
		local height = v505:getHeight() * scale

		CountImpact.track(s25, a1, ui2)

		local v507, v508, v509 = CountImpact.getPunch(s25)
		local scale2 = scale * v507
		local v510 = scale * v508
		local v511 = imgW * v500 + v502 + v506
		local v512 = v1 - v501 - v511
		local v513 = v501

		if not a2 then
			love.graphics.setColor(1, 1, 1, 1)
			love.graphics.draw(s6, math.floor(v512), math.floor(v513), 0, v500, v500)

			local v514 = v513 + (imgH * v500 - height) / 2
			local v515 = v512 + imgW * v500 + v502
			local v516 = fn32(v503, v504, scale2)
			local height2 = v505:getHeight() * v510
			local v517 = v515 + (v506 - v516) * 0.5 + v509
			local v518 = v514 + (height - height2) * 0.5

			love.graphics.print(v503, math.floor(v517), math.floor(v518), 0, scale2, v510)
		end

		if s45 then
			local weight2 = 20
			local v519 = 5
			local v520 = v513 + (imgH * v500 - weight2) / 2
			local v521 = v512 - weight2 - v519

			love.graphics.setColor(0.2, 0.8, 0.2, 1)
			love.graphics.rectangle("fill", v521, v520, weight2, weight2)
			love.graphics.setColor(1, 1, 1, 1)
			love.graphics.print("+", v521 + 5, v520 + 2)

			s46.plus = {
				x = v521,
				y = v520,
				w = weight2,
				h = weight2
			}

			local v522 = v521 - weight2 - v519

			love.graphics.setColor(0.8, 0.2, 0.2, 1)
			love.graphics.rectangle("fill", v522, v520, weight2, weight2)
			love.graphics.setColor(1, 1, 1, 1)
			love.graphics.print("-", v522 + 7, v520 + 2)

			s46.minus = {
				x = v522,
				y = v520,
				w = weight2,
				h = weight2
			}
		else
			s46 = {}
		end
	end

	M.drawSandboxUnlockAll(ui2, 32 + (s6 and s6:getHeight() * 1.5 or 32))
	love.graphics.setColor(1, 1, 1, 1)

	if s15 then
		local scale3 = s16.scale
		local imgW2, imgH2 = s15:getDimensions()
		local v523 = 60
		local v524 = 60
		local weight3 = imgW2 * scale3
		local v525 = imgH2 * scale3

		s16.rect = {
			x = v523 - weight3 / 2,
			y = v524 - v525 / 2,
			w = weight3,
			h = v525
		}

		love.graphics.draw(s15, v523, v524, 0, scale3, scale3, imgW2 / 2, imgH2 / 2)
	end

	if s12 then
		local imgW3, imgH3 = s12:getDimensions()
		local v526 = 1.15
		local v527 = math.floor((v1 - imgW3 * v526) / 2)
		local v528 = 25

		love.graphics.draw(s12, v527, v528, 0, v526, v526)
	else
		local fontTitle = ui2.fontTitle or love.graphics.getFont()

		love.graphics.setFont(fontTitle)

		local language = ui2 and ui2.menuSettings and ui2.menuSettings.language or "ko"
		local text = Language.getText("upgrade_title", language)
		local v529 = 2
		local width = fontTitle:getWidth(text) * v529
		local height3 = fontTitle:getHeight() * v529

		love.graphics.print(text, (v1 - width) / 2, 50, 0, v529, v529)
	end

	if img and img2 and img3 then
		local v530 = s13 or ui2.fontTitle or love.graphics.getFont()

		love.graphics.setFont(v530)
		love.graphics.setColor(1, 1, 1, 1)

		local v531 = 1
		local v532 = 1.2
		local v533 = 10
		local v534 = 20
		local v535 = 10
		local language2 = ui2 and ui2.menuSettings and ui2.menuSettings.language or "ko"
		local gController = rawget(_G, "Controller")

		if not gController or not gController.isPad or not gController.isPad() or not gController.glyphRowSize then
			gController = nil
		end

		local function fn47(img4, a3)
			if gController then
				return gController.glyphRowSize(a3)
			end

			local imgW4, imgH4 = img4:getDimensions()

			return imgW4 * v532, imgH4 * v532
		end

		local function fn48(img4, a3, a4, a5, a6)
			if gController then
				local v687, v688 = gController.glyphRowSize(a3)

				gController.drawGlyphRow(a3, math.floor(a4), math.floor(a5 + (a6 - v688) / 2))
				love.graphics.setColor(1, 1, 1, 1)

				return
			end

			love.graphics.draw(img4, math.floor(a4), math.floor(a5), 0, v532, v532)
		end

		local text2 = Language.getText("upgrade_action_select_move", language2)
		local width2 = v530:getWidth(text2) * v531
		local height4 = v530:getHeight() * v531
		local v536, v537 = fn47(img, {
			"rstick"
		})
		local v538 = math.max(height4, v537)
		local v539 = width2 + v533 + v536
		local v540 = v1 - v534 - v539
		local text3 = Language.getText("upgrade_action_zoom", language2)
		local width3 = v530:getWidth(text3) * v531
		local height5 = v530:getHeight() * v531
		local v541, v542 = fn47(img3, {
			"leftshoulder",
			"rightshoulder"
		})
		local v543 = math.max(height5, v542)
		local v544 = width3 + v533 + v541
		local v545 = v1 - v534 - v544
		local v546 = v12 - v534 - v543
		local v547 = v546 - v535 - v538
		local v548 = v547 + (v537 - height4) / 2

		love.graphics.print(text2, math.floor(v540), math.floor(v548), 0, v531, v531)
		fn48(img, {
			"rstick"
		}, v540 + width2 + v533, v547, v537)

		local text4 = Language.getText("upgrade_action_upgrade", language2)
		local width4 = v530:getWidth(text4) * v531
		local height6 = v530:getHeight() * v531
		local v549, v550 = fn47(img2, {
			"@confirm"
		})
		local v551 = math.max(height6, v550)
		local v552 = width4 + v533 + v549
		local v553 = v1 - v534 - v552
		local v554 = v547 - v535 - v551
		local v555 = v554 + (v550 - height6) / 2

		love.graphics.print(text4, math.floor(v553), math.floor(v555), 0, v531, v531)
		fn48(img2, {
			"@confirm"
		}, v553 + width4 + v533, v554, v550)

		local v556 = v546 + (v542 - height5) / 2

		love.graphics.print(text3, math.floor(v545), math.floor(v556), 0, v531, v531)
		fn48(img3, {
			"leftshoulder",
			"rightshoulder"
		}, v545 + width3 + v533, v546, v542)

		if gController then
			local text5 = Language.getText("pad_hint_back", language2)
			local width5 = v530:getWidth(text5) * v531
			local height7 = v530:getHeight() * v531
			local v557, v558 = fn47(nil, {
				"@back"
			})
			local v559 = math.max(height7, v558)
			local v560 = v1 - v534 - (width5 + v533 + v557)
			local v561 = v554 - v535 - v559

			love.graphics.print(text5, math.floor(v560), math.floor(v561 + (v558 - height7) / 2), 0, v531, v531)
			fn48(nil, {
				"@back"
			}, v560 + width5 + v533, v561, v558)
		end
	end

	if s48 and s57[s48] then
		local v562 = s57[s48]
		local maxed30 = v562.maxed or false
		local v563 = a1 >= v562.cost
		local v564 = fn25(s48) and v563
		local v565 = {
			1,
			1,
			1,
			1
		}

		if maxed30 then
			v565 = {
				fn15("#6FAACC")
			}
		elseif v564 then
			v565 = {
				fn15("#5FAF6F")
			}
		else
			v565 = {
				fn15("#A84F5A")
			}
		end

		local v566 = v565

		if not maxed30 then
			v566 = v563 and {
				fn15("#5FAF6F")
			} or {
				fn15("#A84F5A")
			}
		end

		local v567 = s10 or font or ui2 and ui2.font or love.graphics.getFont()

		if not v567 then
			return
		end

		local v568 = fn3(v567)
		local lineHeight = v567:getLineHeight()

		v567:setLineHeight(1)
		love.graphics.setFont(v567)

		local v569 = 6
		local v570 = 3
		local v571 = 1
		local scale4 = 1
		local v572 = 1.05
		local language3 = ui2 and ui2.menuSettings and ui2.menuSettings.language or "ko"
		local text6 = Language.getText(v562.nameKey, language3)
		local text7 = Language.getText(v562.descKey, language3)
		local v573 = v562.descNameKey and Language.getText(v562.descNameKey, language3) or text6

		if v562.descNamed then
			text7 = text7:gsub("{faction}", (tostring(v573):gsub("%%", "%%%%")))
		end

		local v574, v575, text8, v576, v577 = M.unlockSectionText(v562, language3)
		local v578 = v574 ~= nil
		local v579 = M.statKeyOf(s48, v562)
		local text9 = v579 and Language.getText(v579, language3) or v562.stat

		if maxed30 then
			if s48 == "slotadvanced" then
				text9 = Language.getGradeLabel("advanced", "Advanced", language3) .. " 5%"
			elseif s48 == "slotadvanced2" then
				text9 = Language.getGradeLabel("advanced", "Advanced", language3) .. " 10%"
			elseif s48 == "slotadvanced3" then
				text9 = Language.getGradeLabel("advanced", "Advanced", language3) .. " 15%"
			elseif s48 == "slotrare" then
				text9 = Language.getGradeLabel("rare", "Rare", language3) .. " 2%"
			elseif v562.maxedGrade then
				text9 = Language.getGradeLabel(v562.maxedGrade, v562.maxedGrade, language3) .. " " .. tostring(v562.maxedValue or "")
			else
				local v580 = tostring(text9):match("{[%w_]+%.png}")
				local v581 = text9:match("%->%s*(.+)$")

				if v581 then
					text9 = v580 and v580 .. " " .. v581 or v581
				end
			end
		end

		local cost = tostring(v562.cost)

		if maxed30 then
			cost = Language.getText("upgrade_maxed", language3)
		end

		local wideTooltip = (v578 or v562.wideTooltip) and 190 or 150
		local v582 = fn32(text6, v567, scale4)

		v567:setLineHeight(1.4)

		local v583 = fn32(text7, v567, scale4)
		local v584 = math.min(v583, wideTooltip)
		local v585 = math.max(wideTooltip, v582)

		if v562.descNamed then
			v585 = math.max(v585, math.min(v583 + 6, (v1 or 640) - 20 - v569 * 2))
			v584 = math.min(v583, v585)
		end

		local v586 = (v585 - 5) / scale4
		local v587 = fn36(text7, v567, v586, scale4, v572)
		local v588 = #v587 * v568:getHeight() * v567:getLineHeight() * scale4

		v567:setLineHeight(1)

		local v589
		local v590 = 0
		local v591 = 0
		local v592 = 0
		local v593 = 0
		local v594 = 0

		if v578 then
			v591 = fn32(v574, v567, scale4)
			v592 = fn32(v575, v567, scale4)

			if v576 then
				v594 = fn32(v576, v567, scale4)
			end

			v593 = math.min(fn32(text8, v567, scale4), wideTooltip)

			v567:setLineHeight(1.4)

			v589 = fn36(text8, v567, v586, scale4, v572)
			v590 = #v589 * v568:getHeight() * v567:getLineHeight() * scale4

			v567:setLineHeight(1)
		end

		local v595 = fn32(text9, v567, scale4)

		if fn31(text9) then
			local text10, text11 = text9:match("^(.*%->%s*)(.*)$")

			if text10 and text11 then
				local v596 = fn30(text10, v567, scale4, v572)
				local v597 = fn33(v596, v567, scale4, v572)
				local v598 = fn30(text11, v567, scale4, v572)

				v595 = v597 + fn33(v598, v567, scale4, v572)
			else
				local v599 = fn30(text9, v567, scale4, v572)

				v595 = fn33(v599, v567, scale4, v572)
			end
		end

		local v600 = v595

		if language3 == "ja" then
			v595 = v595 + math.floor(18 * scale4 + 0.5)
		end

		local v601 = 1
		local v602 = 0
		local v603 = 0

		if s6 and not maxed30 then
			v602, v603 = s6:getDimensions()
		end

		local v604 = 4
		local v605 = 0

		if not maxed30 then
			v605 = v602 * v601 + v604 + fn32(cost, v567, scale4)
		else
			v605 = fn32(cost, v567, scale4)
		end

		local v606
		local v607
		local v608 = true
		local v609 = 0
		local total6 = 0
		local v610 = FontResolver.isChinese(language3) and 32 or 0
		local v611 = 9 * scale4
		local gap = 4 * scale4
		local v612 = s48 ~= "itemresearch" and s48 ~= "shoppin" and (not v562.reqFull or _G.GameEditionMode == "full") and not M.isEditionLocked(v562)

		if fn26(s48) then
			v606 = fn27(s48, language3)
			v607 = fn28(s48, language3)
			v608 = fn24(s48)

			if v606 then
				local total7 = 0

				if not v607 then
					total7 = fn32(v606, v567, scale4)
				else
					local v613 = fn32(" ", v567, scale4)

					for i33, item4 in ipairs(v607) do
						total7 = total7 + fn32(item4.text, v567, scale4)

						if i33 < #v607 then
							total7 = total7 + v613
						end
					end
				end

				total6 = total7

				if v612 then
					total6 = total6 + v611 + gap
				end

				v609 = total6 + v610 * 2
			end
		end

		local v614
		local v615, v616, v617 = M.sectionRequirement(s48)

		if v615 then
			v614 = {
				label = Language.getText(v617, language3),
				count = v615 .. "/" .. v616,
				met = v616 <= v615
			}
			v614.w = M.requirementRowWidth(v614.label, v614.count, v567, scale4, v611, gap)
		end

		local v618 = math.max(v582, v584, v595, v605, v609, v614 and v614.w or 0, v591, v592, v593, v594)
		local v619 = math.max(wideTooltip, (v1 or 640) - 20 - v569 * 2)

		if v619 < v618 then
			v618 = v619
		end

		local height8 = v568:getHeight() * scale4
		local v620 = 3
		local v621 = 2
		local v622 = height8 + 4
		local v623 = 0
		local v624 = (v606 and v621 + v622 + v623 or 0) + (v614 and v621 + v622 + v623 or 0)
		local v625 = 1
		local v626 = 7
		local v627 = 2
		local v628 = v626
		local v629 = v627
		local v630 = height8

		if v578 then
			v630 = height8 * 2 + v590 + v626 + v571 + v627 + v628 + v571 + v629 - v625 + (v576 and math.floor(height8 * 1.4 + 0.5) or 0)
		end

		local v631 = height8 * 2 + v588 + v630 + (v570 * 2 + v571) * 3 + v569 * 2 + v620 + v624
		local v632 = v618 + v569 * 2
		local v633 = s42[s48]
		local v634 = v633.x + v633.w / 2
		local v635 = v633.y + v633.h / 2
		local v636 = v1 / 2 + total + (v634 - v1 / 2) * s28
		local v637 = v12 / 2 + total2 + (v635 - v12 / 2) * s28
		local v638 = v633.w * s28
		local v639 = v633.h * s28
		local v640 = v636 - v638 / 2
		local v641 = v637 - v639 / 2

		if not s50 then
			if not (v636 > v1 / 2) then
				s50 = "right"
			else
				s50 = "left"
			end
		end

		local v642
		local v643

		if s50 == "left" then
			v642 = v640 - v632 - 10
		else
			v642 = v640 + v638 + 10
		end

		local v644 = v641 + (v639 - v631) / 2

		if v644 < 10 then
			v644 = 10
		end

		if s12 then
			local width6 = s12:getWidth() * 1.15
			local height9 = s12:getHeight() * 1.15
			local v645 = (v1 - width6) / 2

			if v642 < v645 + width6 and v645 < v642 + v632 and v644 < 25 + height9 + 4 then
				v644 = 25 + height9 + 4
			end
		end

		if v644 + v631 > v12 - 10 then
			v644 = v12 - 10 - v631
		end

		if v642 < 10 then
			v642 = 10
		end

		if v642 + v632 > v1 - 10 then
			v642 = v1 - 10 - v632
		end

		if v642 < 10 then
			v642 = 10
		end

		local v646 = math.floor(v642)
		local v647 = math.floor(v644)

		fn18(v646, v647, v632, v631, {
			0.05,
			0.05,
			0.05,
			1
		}, v565)

		local tooltip = ui2 and ui2.upgrade and ui2.upgrade.tooltip or {}
		local nameOffsetY = tooltip.nameOffsetY or 0
		local descOffsetY = tooltip.descOffsetY or 0
		local statOffsetY = tooltip.statOffsetY or 0
		local costOffsetY = tooltip.costOffsetY or 0
		local costTextOffsetY = tooltip.costTextOffsetY or 0
		local v648 = v647 + v569
		local v649 = v646 + v569
		local v650 = v618

		require("src.ui.widgets").text_color.drawRich(text6, v646 + v569, math.floor(v648 + nameOffsetY), {
			font = v567,
			scale = scale4,
			color = {
				1,
				0.8,
				0.2,
				1
			},
			lang = language3,
			measure = function(a3)
				return fn32(a3, v567, scale4)
			end
		})

		local v651 = v648 + height8 + v570 + v620

		love.graphics.setColor(s54.separator)
		love.graphics.rectangle("fill", v649, math.floor(v651), v650, v571)

		local v652 = v651 + v571 + v570

		love.graphics.setColor(0.9, 0.9, 0.9, 1)
		v567:setLineHeight(1.4)

		if not v587 then
			love.graphics.printf(text7, v646 + v569, math.floor(v652 + descOffsetY), v586, "left", 0, scale4, scale4)
		else
			local height10 = v568:getHeight() * v567:getLineHeight() * scale4

			for i34, item5 in ipairs(v587) do
				fn35(item5, v646 + v569, math.floor(v652 + descOffsetY + (i34 - 1) * height10), v567, scale4, v572, {
					0.9,
					0.9,
					0.9,
					1
				}, {
					1,
					1,
					1,
					1
				}, {
					0.45,
					0.82,
					1,
					1
				}, {
					terms = true,
					lang = language3,
					extra = v562.descNamed and {
						v573
					} or nil
				})
			end
		end

		v567:setLineHeight(1)

		local v653 = v652 + v588 + v570

		love.graphics.setColor(s54.separator)
		love.graphics.rectangle("fill", v649, math.floor(v653), v650, v571)

		local v654 = v653 + v571 + v570

		if v578 then
			v654 = v654 - v625

			love.graphics.setColor(0.2, 1, 0.2, 1)
			love.graphics.print(v574, v646 + v569, math.floor(v654 + statOffsetY), 0, scale4, scale4)

			v654 = v654 + height8 + v626

			love.graphics.setColor(s54.separator)
			love.graphics.rectangle("fill", v649, math.floor(v654), v650, v571)

			v654 = v654 + v571 + v627

			love.graphics.setColor(1, 0.8, 0.2, 1)

			local v655 = v646 + v569 + (v618 - v592) / 2

			love.graphics.print(v575, math.floor(v655), math.floor(v654 + statOffsetY), 0, scale4, scale4)

			if v576 then
				v654 = v654 + math.floor(height8 * 1.4 + 0.5)

				if v577 == "blast" then
					love.graphics.setColor(1, 0.62, 0.36, 1)
				else
					love.graphics.setColor(0.58, 0.86, 1, 1)
				end

				love.graphics.print(v576, math.floor(v646 + v569 + (v618 - v594) / 2), math.floor(v654 + statOffsetY), 0, scale4, scale4)
			end

			v654 = v654 + height8 + v628

			love.graphics.setColor(s54.separator)
			love.graphics.rectangle("fill", v649, math.floor(v654), v650, v571)

			v654 = v654 + v571 + v629

			v567:setLineHeight(1.4)

			local height11 = v568:getHeight() * v567:getLineHeight() * scale4

			for i35, item6 in ipairs(v589 or {}) do
				local v656 = fn33(item6, v567, scale4, v572)
				local v657 = v646 + v569 + (v618 - v656) / 2

				fn35(item6, math.floor(v657), math.floor(v654 + statOffsetY + (i35 - 1) * height11), v567, scale4, v572, {
					0.9,
					0.9,
					0.9,
					1
				}, {
					1,
					1,
					1,
					1
				}, {
					0.45,
					0.82,
					1,
					1
				}, {
					lang = language3
				})
			end

			v567:setLineHeight(1)

			v654 = v654 + v590 + v570
		else
			local v658 = v646 + v569 + (v618 - v600) / 2

			if v658 < v646 + v569 then
				v658 = v646 + v569
			end

			local text12, text13 = text9:match("^(.*%->%s*)(.*)$")

			if not text12 or not text13 then
				if fn31(text9) then
					local v659 = fn30(text9, v567, scale4, v572)

					fn35(v659, math.floor(v658), math.floor(v654 + statOffsetY) - 2, v567, scale4, v572, {
						0.2,
						1,
						0.2,
						1
					}, {
						1,
						1,
						1,
						1
					}, nil, {
						lang = language3
					})
				else
					love.graphics.setColor(0.2, 1, 0.2, 1)
					require("src.ui.widgets").text_color.drawRich(text9, math.floor(v658), math.floor(v654 + statOffsetY) - 2, {
						font = v567,
						scale = scale4,
						color = {
							0.2,
							1,
							0.2,
							1
						},
						lang = language3,
						measure = function(a3)
							return fn32(a3, v567, scale4)
						end
					})
				end
			else
				local v660 = fn32(text12, v567, scale4)

				if fn31(text12) then
					local v661 = fn30(text12, v567, scale4, v572)

					v660 = fn33(v661, v567, scale4, v572)

					fn35(v661, math.floor(v658), math.floor(v654 + statOffsetY) - 2, v567, scale4, v572, {
						1,
						1,
						1,
						1
					}, {
						1,
						1,
						1,
						1
					}, nil, {
						lang = language3
					})
				else
					love.graphics.setColor(1, 1, 1, 1)
					require("src.ui.widgets").text_color.drawRich(text12, math.floor(v658), math.floor(v654 + statOffsetY) - 2, {
						font = v567,
						scale = scale4,
						color = {
							1,
							1,
							1,
							1
						},
						lang = language3,
						measure = function(a3)
							return fn32(a3, v567, scale4)
						end
					})
				end

				if not fn31(text13) then
					love.graphics.setColor(0.2, 1, 0.2, 1)
					require("src.ui.widgets").text_color.drawRich(text13, math.floor(v658 + v660), math.floor(v654 + statOffsetY) - 2, {
						font = v567,
						scale = scale4,
						color = {
							0.2,
							1,
							0.2,
							1
						},
						lang = language3,
						measure = function(a3)
							return fn32(a3, v567, scale4)
						end
					})
				else
					local v662 = fn30(text13, v567, scale4, v572)

					fn35(v662, math.floor(v658 + v660), math.floor(v654 + statOffsetY) - 2, v567, scale4, v572, {
						0.2,
						1,
						0.2,
						1
					}, {
						1,
						1,
						1,
						1
					}, nil, {
						lang = language3
					})
				end
			end

			v654 = v654 + height8 + v570
		end

		love.graphics.setColor(s54.separator)
		love.graphics.rectangle("fill", v649, math.floor(v654), v650, v571)

		local v663 = v654 + v571 + v570
		local v664 = v605
		local v665 = v646 + v569 + (v618 - v664) / 2
		local v666 = {
			v566[1] * 0.25,
			v566[2] * 0.25,
			v566[3] * 0.25,
			1
		}
		local v667 = height8 + 4
		local v668 = v663 - 1 + costOffsetY
		local v669 = v649
		local v670 = v650

		fn18(math.floor(v669), math.floor(v668), math.floor(v670), math.floor(v667), v666, nil)

		local height12 = v568:getHeight() * scale4
		local v671 = v668 + math.floor((v667 - height12) / 2) - 1
		local v672 = v668 + math.floor((v667 - v603 * v601) / 2) - 1

		if maxed30 then
			love.graphics.setColor(v566)
			love.graphics.print(cost, math.floor(v665), math.floor(v671 + costTextOffsetY), 0, scale4, scale4)
		else
			love.graphics.setColor(1, 1, 1, 1)

			if s6 then
				love.graphics.draw(s6, math.floor(v665), math.floor(v672), 0, v601, v601)
			end

			love.graphics.setColor(v566)
			love.graphics.print(cost, math.floor(v665 + v602 * v601 + v604), math.floor(v671 + costTextOffsetY), 0, scale4, scale4)
		end

		if v606 then
			v663 = v663 + v667 + v621

			local v673 = maxed30 and {
				fn15("#6FAACC")
			} or v608 and {
				fn15("#5FAF6F")
			} or {
				fn15("#A84F5A")
			}
			local v674 = fn29(maxed30, v608)
			local v675 = v646 + v569 + (v618 - total6) / 2
			local v676 = {
				v673[1] * 0.25,
				v673[2] * 0.25,
				v673[3] * 0.25,
				1
			}
			local v677 = v663 - 1
			local v678 = v677 + math.floor((v622 - v611) / 2)
			local v679 = v677 + math.floor((v622 - height12) / 2) - 2

			fn18(math.floor(v649), math.floor(v677), math.floor(v650), math.floor(v622), v676, nil)

			if v612 then
				local v680 = fn17()
				local v681 = math.floor(v675)
				local v682 = math.floor(v678)
				local v683 = math.floor(v611)

				local function fn49(a3, a4)
					love.graphics.rectangle("fill", v681 + a3, v682 + a4, v683, v680)
					love.graphics.rectangle("fill", v681 + a3, v682 + a4 + v683 - v680, v683, v680)
					love.graphics.rectangle("fill", v681 + a3, v682 + a4, v680, v683)
					love.graphics.rectangle("fill", v681 + a3 + v683 - v680, v682 + a4, v680, v683)

					if v608 then
						local v687 = {
							{
								2,
								5
							},
							{
								3,
								6
							},
							{
								4,
								5
							},
							{
								5,
								4
							},
							{
								6,
								3
							},
							{
								7,
								2
							}
						}

						for i37, item8 in ipairs(v687) do
							love.graphics.rectangle("fill", v681 + a3 + item8[1] * v680, v682 + a4 + item8[2] * v680, v680, v680)
						end
					end
				end

				love.graphics.setColor(0, 0, 0, 0.45)
				fn49(0, v680)
				love.graphics.setColor(v673[1], v673[2], v673[3], 1)
				fn49(0, 0)
			end

			local v684 = v675

			if v612 then
				v684 = v684 + v611 + gap
			end

			if not v607 then
				love.graphics.setColor(v673[1], v673[2], v673[3], 1)
				love.graphics.print(v606, math.floor(v684), math.floor(v679), 0, scale4, scale4)
			else
				local v685 = fn32(" ", v567, scale4)

				for i36, item7 in ipairs(v607) do
					local kind = v674[item7.kind] or v673

					love.graphics.setColor(kind[1], kind[2], kind[3], 1)
					love.graphics.print(item7.text, math.floor(v684), math.floor(v679), 0, scale4, scale4)

					v684 = v684 + fn32(item7.text, v567, scale4)

					if i36 < #v607 then
						v684 = v684 + v685
					end
				end
			end
		end

		if v614 then
			local v686 = v663 + (v606 and v622 or v667) + v621

			M.drawRequirementRow({
				label = v614.label,
				count = v614.count,
				met = v614.met,
				maxed = maxed30,
				barX = v649,
				barW = v650,
				y = v686 - 1,
				h = v622,
				x = v646 + v569 + (v618 - v614.w) / 2,
				box = v611,
				gap = gap,
				textH = height12,
				scale = scale4,
				font = v567
			})
		end

		v567:setLineHeight(lineHeight)
	end
end

function M.update(a1, a2, a3)
	fn14()

	local sfxVolume = ui and ui.menuSettings and ui.menuSettings.sfxVolume or 1

	if s17 and s17.setVolume then
		s17:setVolume(sfxVolume * 1.6)
	end

	if s18 and s18.setVolume then
		s18:setVolume(sfxVolume * 1.6)
	end

	if s33 and not s36 then
		local v1 = 1 - math.exp(-math.max(0, a1) * 11)

		s28 = s28 + (s30 - s28) * v1
		total = total + (s31 - total) * v1
		total2 = total2 + (s32 - total2) * v1

		if math.abs(s30 - s28) < 0.001 and math.abs(s31 - total) < 0.05 and math.abs(s32 - total2) < 0.05 then
			s28 = s30
			total, total2 = s31, s32
			s33 = false
		end
	end

	local count = 0
	local count2 = 0

	if love.keyboard and love.keyboard.isDown then
		if love.keyboard.isDown("a", "left") then
			count = count + 1
		end

		if love.keyboard.isDown("d", "right") then
			count = count - 1
		end

		if love.keyboard.isDown("w", "up") then
			count2 = count2 + 1
		end

		if love.keyboard.isDown("s", "down") then
			count2 = count2 - 1
		end
	end

	local v9 = count + (M._padPanX or 0)
	local v10 = count2 + (M._padPanY or 0)
	local v11 = v9 ~= 0 or v10 ~= 0
	local v12 = 0
	local v13 = 0

	if v11 then
		local dist = math.sqrt(v9 * v9 + v10 * v10)
		local v14 = 250 * math.min(1, dist)

		v12 = v9 / dist * v14
		v13 = v10 / dist * v14
	end

	local v15 = math.min(math.max(a1, 0), 0.05)
	local v16 = v11 and 11 or 7.5
	local v17 = 1 - math.exp(-v16 * v15)

	total3 = total3 + (v12 - total3) * v17
	total4 = total4 + (v13 - total4) * v17

	if not v11 then
		if math.abs(total3) < 0.5 then
			total3 = 0
		end

		if math.abs(total4) < 0.5 then
			total4 = 0
		end
	end

	if total3 ~= 0 or total4 ~= 0 then
		local v18 = total
		local v19 = total2
		local v20 = v18 + total3 * v15
		local v21 = v19 + total4 * v15

		total, total2 = fn9(v20, v21, s28, v18, v19)

		local v22 = total - v18
		local v23 = total2 - v19

		if math.abs(total - v20) > 0.001 then
			total3 = 0
		end

		if math.abs(total2 - v21) > 0.001 then
			total4 = 0
		end

		if not s33 then
			s31, s32 = total, total2
		else
			s31, s32 = fn9(s31 + v22, s32 + v23, s30)
		end
	end

	total5 = total5 + a1

	if total5 > s53 then
		total5 = 0
		s53 = love.math.random(2, 6)

		local roll = love.math.random(-200, 1480)
		local roll2 = love.math.random(-200, 500)

		table.insert(list2, {
			life = 1,
			x = roll,
			y = roll2,
			len = love.math.random(50, 150),
			speed = love.math.random(600, 1000),
			angle = math.pi / 4,
			thickness = love.math.random(1, 2)
		})
	end

	for i2 = #list2, 1, -1 do
		local v24 = list2[i2]

		v24.x = v24.x + math.cos(v24.angle) * v24.speed * a1
		v24.y = v24.y + math.sin(v24.angle) * v24.speed * a1
		v24.life = v24.life - a1 * 1.5

		if v24.life <= 0 then
			table.remove(list2, i2)
		end
	end

	if s23 then
		s24 = s24 - a1

		if s24 <= 0 then
			local v25 = s23

			s23 = nil

			return v25
		end
	end

	if s16 and s16.rect then
		local v26 = a2 or -9999
		local v27 = a3 or -9999
		local rect = s16.rect
		local v28 = v26 >= rect.x and v26 <= rect.x + rect.w and v27 >= rect.y and v27 <= rect.y + rect.h

		if v28 and not s16._hovered and s17 then
			if s17:isPlaying() then
				s17:stop()
			end

			s17:play()
		end

		s16._hovered = v28

		local v29 = 0.9
		local v30 = v29

		if s16.pressed then
			local v31 = v29 * 0.9

			s16.scale = s16.scale + (v31 - s16.scale) * math.min(1, a1 * 20)
		elseif v28 then
			local v32 = v29 * 1.15

			s16.scale = s16.scale + (v32 - s16.scale) * math.min(1, a1 * 12)
		else
			local v33 = v29

			s16.scale = s16.scale + (v33 - s16.scale) * math.min(1, a1 * 10)
		end
	end

	s48 = nil

	local v34 = false
	local v35 = false

	if ui and ui._coreSelect and ui._coreSelect.active then
		v35 = true
	end

	if M.sandboxUnlockHover(a2, a3) then
		v35 = true
	end

	if a2 and a3 and not v35 then
		local v36 = s34 / 2 + (a2 - s34 / 2 - total) / s28
		local v37 = s35 / 2 + (a3 - s35 / 2 - total2) / s28

		for k7, v7 in pairs(s42) do
			if v36 >= v7.x and v36 <= v7.x + v7.w and v37 >= v7.y and v37 <= v7.y + v7.h then
				s48 = k7

				local v38 = true

				break
			end
		end
	end

	for k8, v8 in pairs(s47) do
		v8.shakeX = 0

		if v8.shakeT > 0 then
			v8.shakeT = v8.shakeT - a1

			if v8.shakeT < 0 then
				v8.shakeT = 0
			end

			local v39 = 1 - v8.shakeT / v8.shakeDur
			local v40 = 1 - v39

			v8.shakeX = math.sin(v39 * math.pi * 8) * v8.shakeAmp * v40
		end

		v8.pulseT = (v8.pulseT or 0) + a1 * 4
		v8.shineT = (v8.shineT or 0) + a1

		if v8.shineT > 3 then
			v8.shineT = love.math.random() * -1
		end

		if v8.flashT > 0 then
			v8.flashT = v8.flashT - a1

			if v8.flashT < 0 then
				v8.flashT = 0
			end
		end

		local v41 = false

		if v8.isDisappearing then
			v8.disappearTimer = v8.disappearTimer + a1

			local disappearTimer = v8.disappearTimer

			if disappearTimer < 0.1 then
				local v42 = disappearTimer / 0.1

				v8.scaleX = 1 - v42 * 0.1
				v8.scaleY = 1 - v42 * 0.1
				v8.unlockLineProgress = math.max(0, 1 - disappearTimer / 0.4)
				v41 = true
			elseif disappearTimer < 0.2 then
				local v43 = (disappearTimer - 0.1) / 0.1

				v8.scaleX = 0.9 + v43 * 0.4
				v8.scaleY = 0.9 + v43 * 0.4
				v8.unlockLineProgress = math.max(0, 1 - disappearTimer / 0.4)
				v41 = true
			elseif disappearTimer < 0.4 then
				local v44 = (disappearTimer - 0.2) / 0.2

				v8.scaleX = 1.3 * (1 - v44)
				v8.scaleY = 1.3 * (1 - v44)
				v8.unlockLineProgress = math.max(0, 1 - disappearTimer / 0.4)
				v41 = true
			else
				v8.isDisappearing = false
				v8.revealed = false
				v8.unlockLineProgress = 0
				v8.scaleX = 0
				v8.scaleY = 0
				v41 = true
			end
		end

		if not v41 then
			if k8 == "maxunit" or k8 == "maxunit2" or k8 == "maxunit3" or k8 == "maxhp" or k8 == "maxhp2" or k8 == "noviceshield" or k8 == "startgold" or k8 == "startingmerccontract" or k8 == "startgold2" or k8 == "comebackspin" or k8 == "gateheal" or k8 == "comebackgold" or k8 == "slotnudge" or k8 == "slotadvanced" or k8 == "slotadvanced2" or k8 == "slotadvanced3" or k8 == "slotrare" or k8 == "corereroll" or k8 == "firstcorespin" or k8 == "firstcoreuncommon" or k8 == "shopreroll" or k8 == "iteminventory" or k8 == "itemrefund" or k8 == "iteminventory2" or k8 == "itemresearch" or k8 == "shoppin" or k8 == "interest" or k8 == "dormantpower" or k8 == "growthbranch" or k8 == "factionsynergy" or s57[k8] ~= nil and s57[k8].parent ~= nil then
				local maxed = s57.slotodds.maxed

				if k8 == "maxunit2" then
					maxed = s57.maxunit and s57.maxunit.maxed == true
				elseif k8 == "maxunit3" then
					maxed = s57.maxunit2 and s57.maxunit2.maxed == true
				elseif k8 == "noviceshield" then
					maxed = s57.maxhp and s57.maxhp.maxed == true
				elseif k8 == "startgold" then
					maxed = s57.maxhp and s57.maxhp.maxed == true
				elseif k8 == "startingmerccontract" then
					maxed = s57.startgold and s57.startgold.maxed == true
				elseif k8 == "comebackspin" then
					maxed = s57.noviceshield and s57.noviceshield.maxed == true
				elseif k8 == "gateheal" then
					maxed = s57.comebackspin and s57.comebackspin.maxed == true
				elseif k8 == "comebackgold" then
					maxed = s57.startgold and s57.startgold.maxed == true
				elseif k8 == "maxhp2" then
					maxed = s57.comebackgold and s57.comebackgold.maxed == true
				elseif k8 == "startgold2" then
					maxed = s57.startgold and s57.startgold.maxed == true
				elseif k8 == "slotadvanced2" then
					maxed = s57.slotadvanced and s57.slotadvanced.maxed == true
				elseif k8 == "corereroll" then
					maxed = s57.slotadvanced and s57.slotadvanced.maxed == true
				elseif k8 == "firstcorespin" then
					maxed = s57.corereroll and s57.corereroll.maxed == true
				elseif k8 == "firstcoreuncommon" then
					maxed = s57.firstcorespin and s57.firstcorespin.maxed == true
				elseif k8 == "shopreroll" then
					maxed = s57.slotadvanced and s57.slotadvanced.maxed == true
				elseif k8 == "iteminventory" then
					maxed = s57.shopreroll and s57.shopreroll.maxed == true
				elseif k8 == "iteminventory2" then
					maxed = s57.iteminventory and s57.iteminventory.maxed == true
				elseif k8 == "itemresearch" then
					maxed = s57.shopreroll and s57.shopreroll.maxed == true
				elseif k8 == "shoppin" then
					maxed = s57.shopreroll and s57.shopreroll.maxed == true
				elseif k8 == "slotadvanced3" then
					maxed = s57.slotadvanced2 and s57.slotadvanced2.maxed == true
				elseif k8 == "slotrare" then
					maxed = s57.slotadvanced3 and s57.slotadvanced3.maxed == true
				elseif s57[k8] and s57[k8].parent then
					local parent = s57[s57[k8].parent]

					maxed = s57.slotodds.maxed == true and parent ~= nil and parent.maxed == true
				end

				if maxed then
					if k8 == "maxhp" then
						local v45 = fn12("maxunit")

						if v45 and v45.unlockLineProgress then
							v8.unlockLineProgress = v45.unlockLineProgress
						end
					end

					if v8.unlockLineProgress < 1 then
						v8.unlockLineProgress = v8.unlockLineProgress + a1 * 4

						if v8.unlockLineProgress >= 1 then
							v8.unlockLineProgress = 1

							if not v8.revealed then
								v8.revealed = true
								v8.isAppearing = true
								v8.appearTimer = 0
								v8.scaleX = 0
								v8.scaleY = 0
							end
						end
					elseif not v8.revealed then
						v8.unlockLineProgress = 1
						v8.revealed = true
					end
				end

				if v8.isAppearing then
					v8.appearTimer = v8.appearTimer + a1

					local appearTimer = v8.appearTimer

					if appearTimer < 0.2 then
						local v46 = appearTimer / 0.2

						targetX = v46 * 1.3
						targetY = v46 * 1.3
						v8.scaleX = targetX
						v8.scaleY = targetY
						v41 = true
					elseif appearTimer < 0.3 then
						local v47 = (appearTimer - 0.2) / 0.1

						targetX = 1.3 - v47 * 0.4
						targetY = 1.3 - v47 * 0.4
						v8.scaleX = targetX
						v8.scaleY = targetY
						v41 = true
					elseif appearTimer < 0.4 then
						local v48 = (appearTimer - 0.3) / 0.1

						targetX = 0.9 + v48 * 0.1
						targetY = 0.9 + v48 * 0.1
						v8.scaleX = targetX
						v8.scaleY = targetY
						v41 = true
					else
						v8.isAppearing = false
						v8.scaleX = 1
						v8.scaleY = 1
					end
				end
			end

			if not v41 then
				local v49 = 1
				local v50 = v49
				local v51 = v49

				if v8.isPopping then
					v8.popTimer = v8.popTimer + a1

					if v8.popTimer < 0.08 then
						local v52 = 1.15
						local v53 = 0.85

						v8.scaleX = v8.scaleX + (v52 - v8.scaleX) * math.min(1, a1 * 30)
						v8.scaleY = v8.scaleY + (v53 - v8.scaleY) * math.min(1, a1 * 30)
					elseif v8.popTimer < 0.22 then
						local v54 = 0.9
						local v55 = 1.1

						v8.scaleX = v8.scaleX + (v54 - v8.scaleX) * math.min(1, a1 * 18)
						v8.scaleY = v8.scaleY + (v55 - v8.scaleY) * math.min(1, a1 * 18)
					elseif v8.popTimer < 0.35 then
						local v56 = 1.05
						local v57 = 0.95

						v8.scaleX = v8.scaleX + (v56 - v8.scaleX) * math.min(1, a1 * 15)
						v8.scaleY = v8.scaleY + (v57 - v8.scaleY) * math.min(1, a1 * 15)
					elseif v8.popTimer < 0.48 then
						local v58 = 0.98
						local v59 = 1.02

						v8.scaleX = v8.scaleX + (v58 - v8.scaleX) * math.min(1, a1 * 12)
						v8.scaleY = v8.scaleY + (v59 - v8.scaleY) * math.min(1, a1 * 12)
					else
						local v60 = 1
						local v61 = 1

						v8.scaleX = v8.scaleX + (v60 - v8.scaleX) * math.min(1, a1 * 8)
						v8.scaleY = v8.scaleY + (v61 - v8.scaleY) * math.min(1, a1 * 8)

						if math.abs(v8.scaleY - 1) < 0.005 and v8.popTimer > 0.6 then
							v8.isPopping = false
						end
					end
				elseif v8.pressed then
					local v62 = v49 * 0.9
					local v63 = v49 * 0.9

					v8.scaleX = v8.scaleX + (v62 - v8.scaleX) * math.min(1, a1 * 20)
					v8.scaleY = v8.scaleY + (v63 - v8.scaleY) * math.min(1, a1 * 20)
					v8.pressTimer = (v8.pressTimer or 0) + a1

					if v8.pressTimer > 0.1 then
						v8.pressed = false
						v8.pressTimer = 0
					end
				elseif s48 == k8 and v8.revealed ~= false then
					local v64 = v49 * 1.15
					local v65 = v49 * 1.15

					v8.scaleX = v8.scaleX + (v64 - v8.scaleX) * math.min(1, a1 * 12)
					v8.scaleY = v8.scaleY + (v65 - v8.scaleY) * math.min(1, a1 * 12)
				else
					local v66 = v49
					local v67 = v49

					v8.scaleX = v8.scaleX + (v66 - v8.scaleX) * math.min(1, a1 * 10)
					v8.scaleY = v8.scaleY + (v67 - v8.scaleY) * math.min(1, a1 * 10)
				end
			end
		end
	end
end

function M.mousepressed(a1, a2, a3)
	fn14()

	if M.sandboxUnlockHover(a1, a2) then
		if a3 == 1 and M.toggleSandboxUnlockAll() then
			if s18 then
				if s18:isPlaying() then
					s18:stop()
				end

				s18:play()
			end

			return {
				action = "sandbox_unlock_all"
			}
		end

		return nil
	end

	if s45 and a3 == 2 and s48 and s57[s48] and s57[s48].maxed then
		local v1 = s48
		local maxed = s57.maxhp and s57.maxhp.maxed and true or false

		M._sandboxUnlockRestore = nil
		s57[v1].maxed = false

		if v1 == "slotodds" then
			if s57.maxunit then
				s57.maxunit.maxed = false
			end

			if s57.maxunit2 then
				s57.maxunit2.maxed = false
			end

			if s57.maxunit3 then
				s57.maxunit3.maxed = false
			end

			if s57.maxhp then
				s57.maxhp.maxed = false
			end

			if s57.maxhp2 then
				s57.maxhp2.maxed = false
			end

			if s57.noviceshield then
				s57.noviceshield.maxed = false
			end

			if s57.comebackspin then
				s57.comebackspin.maxed = false
			end

			if s57.gateheal then
				s57.gateheal.maxed = false
			end

			if s57.startgold then
				s57.startgold.maxed = false
			end

			if s57.startingmerccontract then
				s57.startingmerccontract.maxed = false
			end

			if s57.startgold2 then
				s57.startgold2.maxed = false
			end

			if s57.comebackgold then
				s57.comebackgold.maxed = false
			end

			if s57.slotnudge then
				s57.slotnudge.maxed = false
			end

			if s57.preptime then
				s57.preptime.maxed = false
			end

			if s57.interest then
				s57.interest.maxed = false
			end

			if s57.dormantpower then
				s57.dormantpower.maxed = false
			end

			if s57.growthbranch then
				s57.growthbranch.maxed = false
			end

			if s57.factionsynergy then
				s57.factionsynergy.maxed = false
			end

			if s57.preptime2 then
				s57.preptime2.maxed = false
			end

			if s57.preptimerdisabled then
				s57.preptimerdisabled.maxed = false
			end

			if s57.slotadvanced then
				s57.slotadvanced.maxed = false
			end

			if s57.slotadvanced2 then
				s57.slotadvanced2.maxed = false
			end

			if s57.slotadvanced3 then
				s57.slotadvanced3.maxed = false
			end

			if s57.slotrare then
				s57.slotrare.maxed = false
			end

			if s57.corereroll then
				s57.corereroll.maxed = false
			end

			if s57.firstcorespin then
				s57.firstcorespin.maxed = false
			end

			if s57.firstcoreuncommon then
				s57.firstcoreuncommon.maxed = false
			end

			if s57.shopreroll then
				s57.shopreroll.maxed = false
			end

			if s57.iteminventory then
				s57.iteminventory.maxed = false
			end

			if s57.itemrefund then
				s57.itemrefund.maxed = false
			end

			if s57.iteminventory2 then
				s57.iteminventory2.maxed = false
			end

			if s57.itemresearch then
				s57.itemresearch.maxed = false
			end

			if s57.shoppin then
				s57.shoppin.maxed = false
			end

			fn13(fn12("maxunit"))
			fn13(fn12("maxunit2"))
			fn13(fn12("maxunit3"))
			fn13(fn12("maxhp"))
			fn13(fn12("maxhp2"))
			fn13(fn12("noviceshield"))
			fn13(fn12("comebackspin"))
			fn13(fn12("gateheal"))
			fn13(fn12("startgold"))
			fn13(fn12("startingmerccontract"))
			fn13(fn12("startgold2"))
			fn13(fn12("comebackgold"))
			fn13(fn12("slotnudge"))
			fn13(fn12("preptime"))
			fn13(fn12("interest"))
			fn13(fn12("dormantpower"))
			fn13(fn12("growthbranch"))
			fn13(fn12("factionsynergy"))
			fn13(fn12("preptime2"))
			fn13(fn12("preptimerdisabled"))
			fn13(fn12("slotadvanced"))
			fn13(fn12("slotadvanced2"))
			fn13(fn12("slotadvanced3"))
			fn13(fn12("slotrare"))
			fn13(fn12("corereroll"))
			fn13(fn12("firstcorespin"))
			fn13(fn12("firstcoreuncommon"))
			fn13(fn12("shopreroll"))
			fn13(fn12("iteminventory"))
			fn13(fn12("itemrefund"))
			fn13(fn12("iteminventory2"))
			fn13(fn12("itemresearch"))
			fn13(fn12("shoppin"))
		elseif v1 == "slotadvanced" then
			if s57.slotadvanced2 then
				s57.slotadvanced2.maxed = false
			end

			if s57.slotadvanced3 then
				s57.slotadvanced3.maxed = false
			end

			if s57.slotrare then
				s57.slotrare.maxed = false
			end

			if s57.corereroll then
				s57.corereroll.maxed = false
			end

			if s57.firstcorespin then
				s57.firstcorespin.maxed = false
			end

			if s57.firstcoreuncommon then
				s57.firstcoreuncommon.maxed = false
			end

			if s57.shopreroll then
				s57.shopreroll.maxed = false
			end

			if s57.iteminventory then
				s57.iteminventory.maxed = false
			end

			if s57.itemrefund then
				s57.itemrefund.maxed = false
			end

			if s57.iteminventory2 then
				s57.iteminventory2.maxed = false
			end

			if s57.itemresearch then
				s57.itemresearch.maxed = false
			end

			if s57.shoppin then
				s57.shoppin.maxed = false
			end

			fn13(fn12("slotadvanced2"))
			fn13(fn12("slotadvanced3"))
			fn13(fn12("slotrare"))
			fn13(fn12("corereroll"))
			fn13(fn12("firstcorespin"))
			fn13(fn12("firstcoreuncommon"))
			fn13(fn12("shopreroll"))
			fn13(fn12("iteminventory"))
			fn13(fn12("itemrefund"))
			fn13(fn12("iteminventory2"))
			fn13(fn12("itemresearch"))
			fn13(fn12("shoppin"))
		elseif v1 == "corereroll" then
			if s57.firstcorespin then
				s57.firstcorespin.maxed = false
			end

			if s57.firstcoreuncommon then
				s57.firstcoreuncommon.maxed = false
			end

			fn13(fn12("firstcorespin"))
			fn13(fn12("firstcoreuncommon"))
		elseif v1 == "firstcorespin" then
			if s57.firstcoreuncommon then
				s57.firstcoreuncommon.maxed = false
			end

			fn13(fn12("firstcoreuncommon"))
		elseif v1 == "shopreroll" then
			if s57.iteminventory then
				s57.iteminventory.maxed = false
			end

			if s57.itemrefund then
				s57.itemrefund.maxed = false
			end

			if s57.iteminventory2 then
				s57.iteminventory2.maxed = false
			end

			if s57.itemresearch then
				s57.itemresearch.maxed = false
			end

			if s57.shoppin then
				s57.shoppin.maxed = false
			end

			fn13(fn12("iteminventory"))
			fn13(fn12("itemrefund"))
			fn13(fn12("iteminventory2"))
			fn13(fn12("itemresearch"))
			fn13(fn12("shoppin"))
		elseif v1 == "iteminventory" then
			if s57.iteminventory2 then
				s57.iteminventory2.maxed = false
			end

			fn13(fn12("iteminventory2"))
		elseif v1 == "slotadvanced2" then
			if s57.slotadvanced3 then
				s57.slotadvanced3.maxed = false
			end

			if s57.slotrare then
				s57.slotrare.maxed = false
			end

			fn13(fn12("slotadvanced3"))
			fn13(fn12("slotrare"))
		elseif v1 == "slotadvanced3" then
			if s57.slotrare then
				s57.slotrare.maxed = false
			end

			fn13(fn12("slotrare"))
		elseif v1 == "maxhp" then
			if s57.noviceshield then
				s57.noviceshield.maxed = false
			end

			if s57.comebackspin then
				s57.comebackspin.maxed = false
			end

			if s57.gateheal then
				s57.gateheal.maxed = false
			end

			if s57.startgold then
				s57.startgold.maxed = false
			end

			if s57.startingmerccontract then
				s57.startingmerccontract.maxed = false
			end

			if s57.startgold2 then
				s57.startgold2.maxed = false
			end

			if s57.comebackgold then
				s57.comebackgold.maxed = false
			end

			if s57.maxhp2 then
				s57.maxhp2.maxed = false
			end

			fn13(fn12("noviceshield"))
			fn13(fn12("comebackspin"))
			fn13(fn12("gateheal"))
			fn13(fn12("startgold"))
			fn13(fn12("startingmerccontract"))
			fn13(fn12("startgold2"))
			fn13(fn12("comebackgold"))
			fn13(fn12("maxhp2"))
		elseif v1 == "noviceshield" then
			if s57.comebackspin then
				s57.comebackspin.maxed = false
			end

			if s57.gateheal then
				s57.gateheal.maxed = false
			end

			fn13(fn12("comebackspin"))
			fn13(fn12("gateheal"))
		elseif v1 == "comebackspin" then
			if s57.gateheal then
				s57.gateheal.maxed = false
			end

			fn13(fn12("gateheal"))
		elseif v1 == "startgold" then
			if s57.startingmerccontract then
				s57.startingmerccontract.maxed = false
			end

			if s57.comebackgold then
				s57.comebackgold.maxed = false
			end

			if s57.startgold2 then
				s57.startgold2.maxed = false
			end

			if s57.maxhp2 then
				s57.maxhp2.maxed = false
			end

			fn13(fn12("startingmerccontract"))
			fn13(fn12("comebackgold"))
			fn13(fn12("startgold2"))
			fn13(fn12("maxhp2"))
		elseif v1 == "comebackgold" then
			if s57.maxhp2 then
				s57.maxhp2.maxed = false
			end

			fn13(fn12("maxhp2"))
		elseif v1 == "maxunit" then
			if s57.maxunit2 then
				s57.maxunit2.maxed = false
			end

			if s57.maxunit3 then
				s57.maxunit3.maxed = false
			end

			if s57.preptime then
				s57.preptime.maxed = false
			end

			if s57.preptime2 then
				s57.preptime2.maxed = false
			end

			if s57.preptimerdisabled then
				s57.preptimerdisabled.maxed = false
			end

			fn13(fn12("maxunit2"))
			fn13(fn12("maxunit3"))
			fn13(fn12("preptime"))
			fn13(fn12("preptime2"))
			fn13(fn12("preptimerdisabled"))
		elseif v1 == "maxunit2" then
			if s57.maxunit3 then
				s57.maxunit3.maxed = false
			end

			fn13(fn12("maxunit3"))
		elseif v1 == "preptime" then
			if s57.interest then
				s57.interest.maxed = false
			end

			if s57.preptime2 then
				s57.preptime2.maxed = false
			end

			if s57.preptimerdisabled then
				s57.preptimerdisabled.maxed = false
			end

			fn13(fn12("interest"))
			fn13(fn12("preptime2"))
			fn13(fn12("preptimerdisabled"))
		elseif v1 == "preptime2" then
			if s57.preptimerdisabled then
				s57.preptimerdisabled.maxed = false
			end

			fn13(fn12("preptimerdisabled"))
		end

		local v9 = true

		while v9 do
			v9 = false

			for k7, v7 in pairs(s57) do
				local parent = v7.parent and s57[v7.parent]

				if parent and v7.maxed and not parent.maxed then
					v7.maxed = false
					v9 = true
				end
			end
		end

		for k8, v8 in pairs(s57) do
			local parent2 = v8.parent and s57[v8.parent]

			if parent2 and not parent2.maxed then
				local v10 = fn12(k8)

				if (v10.revealed or (v10.unlockLineProgress or 0) > 0) and not v10.isDisappearing then
					fn13(v10)
				end
			end
		end

		M.applyUpgradeEffects()

		if v1 == "maxhp" or v1 == "slotodds" and maxed then
			return {
				action = "downgrade_maxhp"
			}
		end

		return
	end

	if a3 == 1 then
		if s16 and s16.rect then
			local rect = s16.rect

			if a1 >= rect.x and a1 <= rect.x + rect.w and a2 >= rect.y and a2 <= rect.y + rect.h then
				if s18 then
					if s18:isPlaying() then
						s18:stop()
					end

					s18:play()
				end

				s16.pressed = true
				s23 = "back"
				s24 = 0.15

				return nil
			end
		end

		if s48 and s57[s48] then
			local v11 = s48
			local v12 = s57[v11]
			local v13 = fn12(v11)

			if v13.revealed == false then
				return
			end

			local v14 = Mainmenu.getOriginiteAmount and Mainmenu.getOriginiteAmount() or 0
			local v15 = fn25(v11) and v14 >= v12.cost
			local maxed2 = v12.maxed or false

			if not v15 and not maxed2 then
				v13.shakeT = 0.3
				v13.shakeDur = 0.4
				v13.shakeAmp = 2
			elseif not maxed2 and Mainmenu.spendOriginite(v12.cost) then
				M._sandboxUnlockRestore = nil
				v13.scaleX = 1.2
				v13.scaleY = 0.8
				v13.popTimer = 0
				v13.isPopping = true
				v13.flashT = 0.2
				v12.maxed = true

				M.applyUpgradeEffects()

				if v11 == "corefav" or v11 == "corefav2" then
					M.fillNewCoreFavorite()
				end

				if v11 == "slotodds" then
					local v16 = fn12("slotadvanced")

					v16.revealed = false
					v16.unlockLineProgress = 0
					v16.isAppearing = false
					v16.appearTimer = 0
					v16.scaleX = 0
					v16.scaleY = 0

					local v17 = fn12("slotadvanced2")

					v17.revealed = false
					v17.unlockLineProgress = 0
					v17.isAppearing = false
					v17.appearTimer = 0
					v17.scaleX = 0
					v17.scaleY = 0

					local v18 = fn12("corereroll")

					v18.revealed = false
					v18.unlockLineProgress = 0
					v18.isAppearing = false
					v18.appearTimer = 0
					v18.scaleX = 0
					v18.scaleY = 0

					local v19 = fn12("firstcorespin")

					v19.revealed = false
					v19.unlockLineProgress = 0
					v19.isAppearing = false
					v19.appearTimer = 0
					v19.scaleX = 0
					v19.scaleY = 0

					local v20 = fn12("firstcoreuncommon")

					v20.revealed = false
					v20.unlockLineProgress = 0
					v20.isAppearing = false
					v20.appearTimer = 0
					v20.scaleX = 0
					v20.scaleY = 0

					local v21 = fn12("shopreroll")

					v21.revealed = false
					v21.unlockLineProgress = 0
					v21.isAppearing = false
					v21.appearTimer = 0
					v21.scaleX = 0
					v21.scaleY = 0

					local v22 = fn12("iteminventory")

					v22.revealed = false
					v22.unlockLineProgress = 0
					v22.isAppearing = false
					v22.appearTimer = 0
					v22.scaleX = 0
					v22.scaleY = 0

					local v23 = fn12("itemrefund")

					v23.revealed = false
					v23.unlockLineProgress = 0
					v23.isAppearing = false
					v23.appearTimer = 0
					v23.scaleX = 0
					v23.scaleY = 0

					local v24 = fn12("iteminventory2")

					v24.revealed = false
					v24.unlockLineProgress = 0
					v24.isAppearing = false
					v24.appearTimer = 0
					v24.scaleX = 0
					v24.scaleY = 0

					local v25 = fn12("itemresearch")

					v25.revealed = false
					v25.unlockLineProgress = 0
					v25.isAppearing = false
					v25.appearTimer = 0
					v25.scaleX = 0
					v25.scaleY = 0

					local v26 = fn12("shoppin")

					v26.revealed = false
					v26.unlockLineProgress = 0
					v26.isAppearing = false
					v26.appearTimer = 0
					v26.scaleX = 0
					v26.scaleY = 0

					local v27 = fn12("slotadvanced3")

					v27.revealed = false
					v27.unlockLineProgress = 0
					v27.isAppearing = false
					v27.appearTimer = 0
					v27.scaleX = 0
					v27.scaleY = 0

					local v28 = fn12("slotrare")

					v28.revealed = false
					v28.unlockLineProgress = 0
					v28.isAppearing = false
					v28.appearTimer = 0
					v28.scaleX = 0
					v28.scaleY = 0

					local v29 = fn12("preptime")

					v29.revealed = false
					v29.unlockLineProgress = 0
					v29.isAppearing = false
					v29.appearTimer = 0
					v29.scaleX = 0
					v29.scaleY = 0

					local v30 = fn12("interest")

					v30.revealed = false
					v30.unlockLineProgress = 0
					v30.isAppearing = false
					v30.appearTimer = 0
					v30.scaleX = 0
					v30.scaleY = 0

					local v31 = fn12("preptime2")

					v31.revealed = false
					v31.unlockLineProgress = 0
					v31.isAppearing = false
					v31.appearTimer = 0
					v31.scaleX = 0
					v31.scaleY = 0

					local v32 = fn12("preptimerdisabled")

					v32.revealed = false
					v32.unlockLineProgress = 0
					v32.isAppearing = false
					v32.appearTimer = 0
					v32.scaleX = 0
					v32.scaleY = 0

					local v33 = fn12("maxhp2")

					v33.revealed = false
					v33.unlockLineProgress = 0
					v33.isAppearing = false
					v33.appearTimer = 0
					v33.scaleX = 0
					v33.scaleY = 0
				elseif v11 == "slotadvanced" then
					local v34 = fn12("slotadvanced2")

					v34.revealed = false
					v34.unlockLineProgress = 0
					v34.isAppearing = false
					v34.appearTimer = 0
					v34.scaleX = 0
					v34.scaleY = 0

					local v35 = fn12("corereroll")

					v35.revealed = false
					v35.unlockLineProgress = 0
					v35.isAppearing = false
					v35.appearTimer = 0
					v35.scaleX = 0
					v35.scaleY = 0

					local v36 = fn12("firstcorespin")

					v36.revealed = false
					v36.unlockLineProgress = 0
					v36.isAppearing = false
					v36.appearTimer = 0
					v36.scaleX = 0
					v36.scaleY = 0

					local v37 = fn12("firstcoreuncommon")

					v37.revealed = false
					v37.unlockLineProgress = 0
					v37.isAppearing = false
					v37.appearTimer = 0
					v37.scaleX = 0
					v37.scaleY = 0

					local v38 = fn12("shopreroll")

					v38.revealed = false
					v38.unlockLineProgress = 0
					v38.isAppearing = false
					v38.appearTimer = 0
					v38.scaleX = 0
					v38.scaleY = 0

					local v39 = fn12("iteminventory")

					v39.revealed = false
					v39.unlockLineProgress = 0
					v39.isAppearing = false
					v39.appearTimer = 0
					v39.scaleX = 0
					v39.scaleY = 0

					local v40 = fn12("itemrefund")

					v40.revealed = false
					v40.unlockLineProgress = 0
					v40.isAppearing = false
					v40.appearTimer = 0
					v40.scaleX = 0
					v40.scaleY = 0

					local v41 = fn12("iteminventory2")

					v41.revealed = false
					v41.unlockLineProgress = 0
					v41.isAppearing = false
					v41.appearTimer = 0
					v41.scaleX = 0
					v41.scaleY = 0

					local v42 = fn12("itemresearch")

					v42.revealed = false
					v42.unlockLineProgress = 0
					v42.isAppearing = false
					v42.appearTimer = 0
					v42.scaleX = 0
					v42.scaleY = 0

					local v43 = fn12("shoppin")

					v43.revealed = false
					v43.unlockLineProgress = 0
					v43.isAppearing = false
					v43.appearTimer = 0
					v43.scaleX = 0
					v43.scaleY = 0

					local v44 = fn12("slotadvanced3")

					v44.revealed = false
					v44.unlockLineProgress = 0
					v44.isAppearing = false
					v44.appearTimer = 0
					v44.scaleX = 0
					v44.scaleY = 0

					local v45 = fn12("slotrare")

					v45.revealed = false
					v45.unlockLineProgress = 0
					v45.isAppearing = false
					v45.appearTimer = 0
					v45.scaleX = 0
					v45.scaleY = 0
				elseif v11 == "iteminventory" then
					local v46 = fn12("iteminventory2")

					v46.revealed = false
					v46.unlockLineProgress = 0
					v46.isAppearing = false
					v46.appearTimer = 0
					v46.scaleX = 0
					v46.scaleY = 0
				elseif v11 == "slotadvanced2" then
					local v47 = fn12("slotadvanced3")

					v47.revealed = false
					v47.unlockLineProgress = 0
					v47.isAppearing = false
					v47.appearTimer = 0
					v47.scaleX = 0
					v47.scaleY = 0

					local v48 = fn12("slotrare")

					v48.revealed = false
					v48.unlockLineProgress = 0
					v48.isAppearing = false
					v48.appearTimer = 0
					v48.scaleX = 0
					v48.scaleY = 0
				elseif v11 == "slotadvanced3" then
					local v49 = fn12("slotrare")

					v49.revealed = false
					v49.unlockLineProgress = 0
					v49.isAppearing = false
					v49.appearTimer = 0
					v49.scaleX = 0
					v49.scaleY = 0
				elseif v11 == "maxhp" then
					local v50 = fn12("noviceshield")

					v50.revealed = false
					v50.unlockLineProgress = 0
					v50.isAppearing = false
					v50.appearTimer = 0
					v50.scaleX = 0
					v50.scaleY = 0

					local v51 = fn12("startgold")

					v51.revealed = false
					v51.unlockLineProgress = 0
					v51.isAppearing = false
					v51.appearTimer = 0
					v51.scaleX = 0
					v51.scaleY = 0
				elseif v11 == "noviceshield" then
					local v52 = fn12("comebackspin")

					v52.revealed = false
					v52.unlockLineProgress = 0
					v52.isAppearing = false
					v52.appearTimer = 0
					v52.scaleX = 0
					v52.scaleY = 0
				elseif v11 == "startgold" then
					local v53 = fn12("comebackgold")

					v53.revealed = false
					v53.unlockLineProgress = 0
					v53.isAppearing = false
					v53.appearTimer = 0
					v53.scaleX = 0
					v53.scaleY = 0

					local v54 = fn12("startgold2")

					v54.revealed = false
					v54.unlockLineProgress = 0
					v54.isAppearing = false
					v54.appearTimer = 0
					v54.scaleX = 0
					v54.scaleY = 0

					local v55 = fn12("maxhp2")

					v55.revealed = false
					v55.unlockLineProgress = 0
					v55.isAppearing = false
					v55.appearTimer = 0
					v55.scaleX = 0
					v55.scaleY = 0
				elseif v11 == "comebackgold" then
					local v56 = fn12("maxhp2")

					v56.revealed = false
					v56.unlockLineProgress = 0
					v56.isAppearing = false
					v56.appearTimer = 0
					v56.scaleX = 0
					v56.scaleY = 0
				elseif v11 == "comebackspin" then
					local v57 = fn12("gateheal")

					v57.revealed = false
					v57.unlockLineProgress = 0
					v57.isAppearing = false
					v57.appearTimer = 0
					v57.scaleX = 0
					v57.scaleY = 0
				elseif v11 == "maxunit" then
					local v58 = fn12("maxunit2")

					v58.revealed = false
					v58.unlockLineProgress = 0
					v58.isAppearing = false
					v58.appearTimer = 0
					v58.scaleX = 0
					v58.scaleY = 0

					local v59 = fn12("maxunit3")

					v59.revealed = false
					v59.unlockLineProgress = 0
					v59.isAppearing = false
					v59.appearTimer = 0
					v59.scaleX = 0
					v59.scaleY = 0

					local v60 = fn12("preptime")

					v60.revealed = false
					v60.unlockLineProgress = 0
					v60.isAppearing = false
					v60.appearTimer = 0
					v60.scaleX = 0
					v60.scaleY = 0

					local v61 = fn12("preptimerdisabled")

					v61.revealed = false
					v61.unlockLineProgress = 0
					v61.isAppearing = false
					v61.appearTimer = 0
					v61.scaleX = 0
					v61.scaleY = 0
				elseif v11 == "maxunit2" then
					local v62 = fn12("maxunit3")

					v62.revealed = false
					v62.unlockLineProgress = 0
					v62.isAppearing = false
					v62.appearTimer = 0
					v62.scaleX = 0
					v62.scaleY = 0
				elseif v11 == "preptime" then
					local v63 = fn12("interest")

					v63.revealed = false
					v63.unlockLineProgress = 0
					v63.isAppearing = false
					v63.appearTimer = 0
					v63.scaleX = 0
					v63.scaleY = 0

					local v64 = fn12("preptime2")

					v64.revealed = false
					v64.unlockLineProgress = 0
					v64.isAppearing = false
					v64.appearTimer = 0
					v64.scaleX = 0
					v64.scaleY = 0

					local v65 = fn12("preptimerdisabled")

					v65.revealed = false
					v65.unlockLineProgress = 0
					v65.isAppearing = false
					v65.appearTimer = 0
					v65.scaleX = 0
					v65.scaleY = 0
				elseif v11 == "preptime2" then
					local v66 = fn12("preptimerdisabled")

					v66.revealed = false
					v66.unlockLineProgress = 0
					v66.isAppearing = false
					v66.appearTimer = 0
					v66.scaleX = 0
					v66.scaleY = 0
				end

				return {
					action = "upgrade_" .. v11
				}
			end
		end
	end

	if a3 == 1 and s45 then
		if s46.plus then
			local plus = s46.plus

			if a1 >= plus.x and a1 <= plus.x + plus.w and a2 >= plus.y and a2 <= plus.y + plus.h then
				return {
					amount = 10,
					action = "add_originite"
				}
			end
		end

		if s46.minus then
			local minus = s46.minus

			if a1 >= minus.x and a1 <= minus.x + minus.w and a2 >= minus.y and a2 <= minus.y + minus.h then
				return {
					amount = -10,
					action = "add_originite"
				}
			end
		end
	end

	if a3 == 2 then
		s36 = true
		total3, total4 = 0, 0
		s37 = a1
		s38 = a2
		s39 = total
		s40 = total2
	end
end

function M.keypressed(a1)
	if a1 == "f2" then
		local v1 = love and love.filesystem

		if v1 and v1.getInfo and (v1.getInfo("release.flag", "file") or v1.getInfo("build_release.flag", "file")) then
			return
		end

		s45 = not s45
		s46 = {}
		M._sandboxAllHover = false

		return
	end

	if a1 == "escape" then
		return "back"
	end

	return nil
end

function M.wheelmoved(a1, a2, a3, a4)
	local v1 = tonumber(a2) or 0

	if v1 == 0 then
		v1 = tonumber(a1) or 0
	end

	if v1 == 0 then
		return false
	end

	local v7 = 1
	local huge = math.huge

	for i2, item2 in ipairs(s29) do
		local v8 = math.abs(item2 - s30)

		if v8 < huge then
			huge = v8
			v7 = i2
		end
	end

	if v1 > 0 then
		v7 = math.min(#s29, v7 + 1)
	else
		v7 = math.max(1, v7 - 1)
	end

	local v9 = s29[v7]

	if math.abs(v9 - s30) < 0.0001 then
		return true
	end

	local v10 = tonumber(a3) or s34 / 2
	local v11 = tonumber(a4) or s35 / 2
	local v12 = s34 / 2 + (v10 - s34 / 2 - total) / s28
	local v13 = s35 / 2 + (v11 - s35 / 2 - total2) / s28

	s31 = v10 - s34 / 2 - (v12 - s34 / 2) * v9
	s32 = v11 - s35 / 2 - (v13 - s35 / 2) * v9
	s31, s32 = fn9(s31, s32, v9)
	s30 = v9
	s33 = true

	return true
end

function M.mousereleased(a1, a2, a3)
	if a3 == 1 and s16 then
		s16.pressed = false
	end

	if a3 == 2 then
		s36 = false

		if s33 then
			local v1 = s30 / math.max(0.0001, s28)

			s31, s32 = fn9(total * v1, total2 * v1, s30)
		else
			local v7, v8 = fn9(total, total2, s28)

			if v7 ~= total or v8 ~= total2 then
				s31, s32 = v7, v8
				s33 = true
			end
		end
	end
end

function M.mousemoved(a1, a2, a3, a4)
	if s36 then
		total, total2 = fn11(s39, s40, a1 - s37, a2 - s38, s28)
	end
end

function M.getBattleSpeedMultiplier()
	return 1
end

function M.getSpinLuckForceWinProb()
	return 0
end

function M.getSpinLuckSuppressDelta()
	return 0
end

function M.getMaxUnitBonus()
	local gTutorial = rawget(_G, "Tutorial")

	if gTutorial and gTutorial.isUnderway and gTutorial.isUnderway() then
		return 0
	end

	if s57.maxunit3 and s57.maxunit3.maxed then
		return 3
	end

	if s57.maxunit2 and s57.maxunit2.maxed then
		return 2
	end

	if s57.maxunit.maxed then
		return 1
	end

	return 0
end

function M.getBaseHPBonus()
	if s57.maxhp2 and s57.maxhp2.maxed then
		return 2
	end

	if s57.maxhp and s57.maxhp.maxed then
		return 1
	end

	return 0
end

function M.getEarlyBaseShieldEnabled()
	return (s57.noviceshield and s57.noviceshield.maxed) == true
end

function M.getStartGoldBonus()
	if s57.startgold2 and s57.startgold2.maxed then
		return 100
	end

	return s57.startgold and s57.startgold.maxed and 50 or 0
end

function M.getComebackGuaranteedSpinEnabled()
	return (s57.comebackspin and s57.comebackspin.maxed) == true
end

function M.getGateRecoveryEnabled()
	return (s57.gateheal and s57.gateheal.maxed) == true
end

function M.getComebackGoldBonus()
	if not s57.comebackgold or not s57.comebackgold.maxed then
		return 0
	end

	return s57.comebackgold2 and s57.comebackgold2.maxed and 150 or 100
end

function M.getNudgeEnabled()
	local loaded = package.loaded["src.game.machines"]

	return not loaded or loaded.assist() == "nudge"
end

function M.getNudgeMissDiscountEnabled()
	return (s57.slotnudge and s57.slotnudge.maxed) == true
end

function M.getPrepTimeBonusSec()
	return 0
end

function M.getStartingMercContractCount()
	return s57.startingmerccontract and s57.startingmerccontract.maxed and 1 or 0
end

function M.isPrepTimerDisabled()
	return false
end

function M.getMaxInterestBonus()
	return s57.interest and s57.interest.maxed and 50 or 0
end

function M.getFactionSynergyUnlocked()
	return s57.factionsynergy and s57.factionsynergy.maxed == true
end

function M.getAwakeningUnlocked()
	return s57.dormantpower and s57.dormantpower.maxed == true
end

function M.getPromotionTraitChoiceUnlocked()
	return s57.growthbranch and s57.growthbranch.maxed == true
end

function M.getCoreFreeRerollBonus()
	local maxed = s57.corereroll and s57.corereroll.maxed and 1 or 0

	if s57.corereroll2 and s57.corereroll2.maxed then
		maxed = maxed + 1
	end

	return maxed
end

function M.getFirstCoreSpinReqDelta()
	return s57.firstcorespin and s57.firstcorespin.maxed and -1 or 0
end

function M.getFirstCoreUncommonGuarantee()
	if not s57.firstcoreuncommon or not s57.firstcoreuncommon.maxed then
		return 0
	end

	return s57.secondcoreuncommon and s57.secondcoreuncommon.maxed and 2 or 1
end

function M.getShopFirstRerollDiscount()
	return s57.shopreroll and s57.shopreroll.maxed and 1 or 0
end

function M.getItemInventoryAdd()
	if s57.iteminventory2 and s57.iteminventory2.maxed then
		return 2
	end

	return s57.iteminventory and s57.iteminventory.maxed and 1 or 0
end

function M.getItemRefundRate()
	return s57.itemrefund and s57.itemrefund.maxed and 0.8 or 0.5
end

function M.getItemResearchTier()
	return s57.itemresearch and s57.itemresearch.maxed and 1 or 0
end

function M.getShopPinCount()
	return s57.shoppin and s57.shoppin.maxed and 1 or 0
end

function M.isOwned(a1)
	return s57[a1] ~= nil and s57[a1].maxed == true
end

function M.boughtCount()
	local count = 0
	local count2 = 0

	for k7, v7 in pairs(s57) do
		if not v7.hidden and not M.isEditionLocked(v7) and (not v7.reqFull or _G.GameEditionMode == "full") then
			count2 = count2 + 1

			if v7.maxed == true then
				count = count + 1
			end
		end
	end

	return count, count2
end

function M.isContentUnlocked(a1, a2)
	local unlockNodeFor = M._unlockNodeFor and M._unlockNodeFor[a1]
	local v1 = unlockNodeFor and unlockNodeFor[tostring(a2)]

	if not v1 then
		return true
	end

	return s57[v1] ~= nil and s57[v1].maxed == true
end

local function fn37(a1, ...)
	local list3 = {}

	for i2, item2 in ipairs({
		...
	}) do
		list3[#list3 + 1] = a1 .. item2
	end

	return list3
end

local function fn38(...)
	local list3 = {}

	for i2, item2 in ipairs({
		...
	}) do
		for i3, item3 in ipairs(item2) do
			list3[#list3 + 1] = item3
		end
	end

	return list3
end

local s62 = fn37("unlock_core_", 31, 27, 28, 29, 19, 20, 21, 24, 30, 25, 26, 22, 23, 32, 38, 36, 37, 35, 39, 40)
local s63 = fn38({
	"shopreroll",
	"itemrefund",
	"shopdiscount"
}, fn37("unlock_item_", "07", "08", "37", "17", "27", "28", "11", "40", "24", "45", "23", "48"))
local s64 = fn38({
	"slotadvanced",
	"slotadvanced2",
	"slotadvanced3",
	"slotrare",
	"slotrare2",
	"slotrare3",
	"slotlegend",
	"slotlegend2",
	"slotlegend3",
	"slotprism",
	"slotprism2",
	"slotprism3"
}, {
	"fatestone",
	"stonetwin",
	"stonebreeze",
	"stoneomen",
	"stonespecial",
	"stonemastery",
	"stonerift",
	"stoneconstellation",
	"stonesanctum",
	"stonegambit",
	"questreroll"
})

M.SECTION_REWARDS = {
	corefav = {
		labelKey = "corefav_req_cores",
		need = 5,
		nodes = s62
	},
	corefav2 = {
		labelKey = "upgrade_section_req_blast",
		nodes = fn38({
			"blastmachine",
			"blastmastery"
		}, fn37("unlock_core_", 43, 44, 45, 46, 47, 48))
	},
	iteminventory = {
		labelKey = "upgrade_section_req_shop_progress",
		need = 8,
		nodes = s63
	},
	iteminventory2 = {
		labelKey = "upgrade_section_req_shop",
		nodes = s63
	},
	growthbranch = {
		labelKey = "upgrade_section_req_units",
		nodes = fn38({
			"maxunit",
			"maxunit2",
			"maxunit3",
			"dormantpower"
		}, fn37("unlock_trait_", 23, 11, 25, 28, 26, 29, 32))
	},
	startessence = {
		labelKey = "upgrade_section_req_supply",
		nodes = {
			"maxhp",
			"maxhp2",
			"noviceshield",
			"comebackspin",
			"gateheal",
			"startgold",
			"startgold2",
			"startingmerccontract",
			"mercextend",
			"comebackgold",
			"comebackgold2",
			"interest",
			"wingold",
			"lastspin"
		}
	},
	stoneshop = {
		labelKey = "upgrade_section_req_stones_progress",
		need = 16,
		nodes = s64
	},
	stoneshop2 = {
		labelKey = "upgrade_section_req_stones",
		nodes = s64
	}
}

function M.sectionRequirement(a1)
	local SECTION_REWARDS = M.SECTION_REWARDS[a1]

	if not SECTION_REWARDS then
		return nil
	end

	local count = 0
	local count2 = 0

	for i2, node in ipairs(SECTION_REWARDS.nodes) do
		local v1 = s57[node]

		if v1 and not M.isEditionLocked(v1) and (not v1.reqFull or _G.GameEditionMode == "full") then
			count2 = count2 + 1

			if v1.maxed == true then
				count = count + 1
			end
		end
	end

	if SECTION_REWARDS.need then
		local need = SECTION_REWARDS.need

		if count2 <= need and count2 < #SECTION_REWARDS.nodes then
			need = math.max(1, math.floor(need * count2 / #SECTION_REWARDS.nodes + 0.5))
		end

		count2 = math.min(need, count2)
		count = math.min(count, count2)
	end

	return count, count2, SECTION_REWARDS.labelKey
end

function M.sectionRewardMet(a1)
	local v1, v7 = M.sectionRequirement(a1)

	return v1 == nil or v7 <= v1
end

local s65 = "src/sprites/mainmenu/upgrade_sections/"
local s66 = {
	ja = "japanese",
	en = "english",
	ru = "russian",
	pl = "polish",
	es = "spanish",
	pt = "portuguese_brazil",
	de = "german",
	tr = "turkish",
	it = "italian",
	fr = "french",
	ko = "korean",
	["zh-Hant"] = "chinese_traditional",
	zh = "chinese"
}
local s67 = {
	"research",
	"core",
	"shop",
	"blast",
	"units",
	"supply"
}
local s68 = {
	core = "corereroll",
	research = "slotadvanced",
	units = "maxunit",
	shop = "shopreroll",
	blast = "blastmachine",
	supply = "maxhp"
}
local s69 = {
	"blastmachine",
	"blastmastery",
	"unlock_core_43",
	"unlock_core_44",
	"unlock_core_45",
	"unlock_core_46",
	"unlock_core_47",
	"unlock_core_48"
}
local s70 = {
	startgold = "maxhp",
	slotadvanced2 = "slotadvanced",
	comebackspin = "noviceshield",
	maxhp = "slotodds",
	noviceshield = "maxhp",
	maxunit3 = "maxunit2",
	slotadvanced = "slotodds",
	maxunit2 = "maxunit",
	comebackgold = "startgold",
	maxunit = "slotodds",
	maxhp2 = "comebackgold",
	startgold2 = "startgold",
	corereroll = "slotadvanced",
	firstcoreuncommon = "firstcorespin",
	iteminventory2 = "iteminventory",
	iteminventory = "shopreroll",
	shopreroll = "slotadvanced",
	gateheal = "comebackspin",
	firstcorespin = "corereroll",
	startingmerccontract = "startgold",
	slotrare = "slotadvanced3",
	slotadvanced3 = "slotadvanced2"
}
local s71 = 6
local s72 = 1
local s73 = 0.3
local s74 = 0.44
local s75 = {
	{
		"core",
		"shop"
	},
	{
		"blast"
	},
	{
		"supply",
		"units"
	}
}
local s76 = 0.51
local s77 = 536
local s78 = 430
local s79 = {
	{
		254,
		26,
		132,
		26
	},
	{
		40,
		38,
		40,
		42
	},
	{
		575,
		20,
		60,
		28
	}
}
local s80 = 258
local s81 = 92
local s82 = 5.5

M.SECTION_TITLE_FOLDERS, M.SECTION_TITLE_IDS = s66, s67

local s83 = {}

local function fn39(language)
	local v1 = s66[language] or s66.en
	local v7 = s83[v1]

	if v7 ~= nil then
		return v7
	end

	local v8 = {
		height = 0
	}

	for i2, item2 in ipairs(s67) do
		local ok, res = pcall(love.graphics.newImage, s65 .. v1 .. "/" .. item2 .. ".png")

		if not ok or not res then
			s83[v1] = false

			return false
		end

		res:setFilter("nearest", "nearest")

		local imgW, imgH = res:getDimensions()

		v8[item2] = {
			img = res,
			w = imgW
		}
		v8.height = math.max(v8.height, imgH)
	end

	s83[v1] = v8

	return v8
end

local function fn40(a1, a2, a3)
	local v1 = math.ceil(a1 - a2 / 2)

	if a3 > 0 then
		return v1
	end

	return -v1 - a2
end

local function fn41(a1, language, a2)
	local v1 = fn39(language)

	if not v1 then
		return nil
	end

	local height = v1.height
	local list3 = {}

	for k7, v7 in pairs(a1) do
		local v9 = s70[k7] or s57[k7] and s57[k7].parent
		local v10 = v9 and a1[v9]

		if v10 then
			list3[#list3 + 1] = {
				v7.x,
				v7.y,
				v10.x,
				v10.y
			}
		end
	end

	local function fn46(a3, a4, a5, a6)
		local v44 = 16 * a3 + 1
		local v45 = a4 * a3 - a6 / 2 - s72
		local v46 = a5 * a3 - height / 2 - s72
		local v47 = a4 * a3 + a6 / 2 + s72
		local v48 = a5 * a3 + height / 2 + s72

		for k9, v43 in pairs(a1) do
			local v49 = v43.x * a3
			local v50 = v43.y * a3

			if v47 > v49 - v44 and v45 < v49 + v44 and v48 > v50 - v44 and v46 < v50 + v44 then
				return false
			end
		end

		for i10, item8 in ipairs(list3) do
			local v51 = item8[1] * a3
			local v52 = item8[2] * a3
			local v53 = item8[3] * a3
			local v54 = item8[4] * a3

			if v47 >= math.min(v51, v53) and v45 <= math.max(v51, v53) and v48 >= math.min(v52, v54) and v46 <= math.max(v52, v54) then
				local v55 = math.ceil(math.max(math.abs(v51 - v53), math.abs(v52 - v54)))

				for i11 = 0, v55 do
					local v56 = i11 / math.max(v55, 1)
					local v57 = v51 + (v53 - v51) * v56
					local v58 = v52 + (v54 - v52) * v56

					if v45 <= v57 and v57 <= v47 and v46 <= v58 and v58 <= v48 then
						return false
					end
				end
			end
		end

		return true
	end

	local function fn47(a3, a4)
		local v43

		for i10 = #s29, 1, -1 do
			local v44 = s29[i10]
			local v45 = true

			if v44 < s74 then
				break
			end

			for i11, item8 in ipairs(a3) do
				local v46 = a4[item8]

				if a1[s68[item8]] and not fn46(v44, v46.x, v46.y, v1[item8].w) then
					v45 = false
				end
			end

			if not v45 then
				break
			end

			v43 = v44
		end

		return v43
	end

	local v11 = {
		core = {
			x = -72,
			y = -60
		},
		shop = {
			x = 72,
			y = -60
		},
		blast = {
			x = 210,
			y = 36
		},
		research = {
			x = 62,
			y = -150
		}
	}
	local v12 = {
		"supply",
		"units"
	}

	local function fn48(a3, a4)
		return {
			supply = {
				x = -a3,
				y = a4
			},
			units = {
				x = a3,
				y = a4
			}
		}
	end

	local v13 = fn48(math.max(84, 46 + math.max(v1.supply.w, v1.units.w) / 2), 36)
	local v14 = fn47(v12, v13)

	if not v14 or v14 > s76 then
		for i2 = 160, 300, 4 do
			local v15 = fn48(i2, 104)
			local v16 = fn47(v12, v15)

			if v16 and v16 <= s76 then
				v13 = v15

				break
			end
		end
	end

	v11.supply, v11.units = v13.supply, v13.units

	local v17 = s74

	for i3, item2 in ipairs(s75) do
		v17 = math.max(v17, fn47(item2, v11) or s29[#s29])
	end

	local v18 = v17 / 1.15

	for i4, item3 in ipairs(s29) do
		if item3 >= v17 - 0.001 then
			v17, v18 = item3, s29[i4 - 1] or item3 / 1.15

			break
		end
	end

	local v19 = fn47({
		"research"
	}, v11)

	if not v19 or v17 < v19 then
		v11.research = nil
	end

	local v20 = {}
	local v21 = s73
	local v22 = 16 * s73 + 1

	local function fn49(a3, a4, a5)
		v20[a3] = {
			x = (a4 + v1[a3].w / 2) / v21,
			y = (a5 + height / 2) / v21
		}
	end

	local v23 = math.floor(-96 * v21 + 0.5)
	local v24 = 0

	for k8, v8 in pairs(a1) do
		if math.abs(v8.y * v21 - v23) <= height / 2 + s72 + v22 then
			v24 = math.max(v24, math.abs(v8.x * v21) + v22)
		end
	end

	for i5, item4 in ipairs(list3) do
		local v25 = math.ceil(math.max(math.abs(item4[1] - item4[3]), math.abs(item4[2] - item4[4])) * v21)

		for i6 = 0, v25 do
			local v26 = i6 / math.max(v25, 1)

			if math.abs((item4[2] + (item4[4] - item4[2]) * v26) * v21 - v23) <= height / 2 + s72 then
				v24 = math.max(v24, math.abs(item4[1] + (item4[3] - item4[1]) * v26) * v21)
			end
		end
	end

	local v27 = math.ceil(v24 + s71) + math.ceil(math.max(v1.core.w, v1.shop.w) / 2)
	local v28 = v23 - math.floor(height / 2)

	if a1[s68.core] then
		fn49("core", fn40(v27, v1.core.w, -1), v28)
	end

	if a1[s68.shop] then
		fn49("shop", fn40(v27, v1.shop.w, 1), v28)
	end

	if a1[s68.blast] then
		local v29 = 0
		local v30 = 0

		for i7, item5 in ipairs(s69) do
			if a1[item5] then
				v29 = math.max(v29, a1[item5].y)
			end
		end

		for i8, item6 in ipairs(s69) do
			if a1[item6] and a1[item6].y == v29 then
				v30 = math.max(v30, a1[item6].x)
			end
		end

		fn49("blast", math.ceil(v30 * v21 + v22 + s71), math.floor(v29 * v21 + 0.5) - math.floor(height / 2))
	end

	local v31 = math.max(v1.supply.w, v1.units.w)
	local v32 = language == "ko" and s77 or s78
	local v33 = math.min(math.floor(264 * v21 + 0.5), v32 - s72 - a2 / 2 - math.ceil(v31 / 2))

	local function fn50(a3, a4)
		local v44

		for k9, v43 in pairs(a1) do
			local v45

			if not a4 then
				v45 = v43.x ~= 0 and math.abs(math.abs(v43.x * v21) - a3) <= v31 / 2 + s72 + v22
			else
				v45 = math.abs(v43.x) == 72
			end

			if v45 then
				local v46 = v43.y * v21 + v22

				if not v44 or v44 < v46 then
					v44 = v46
				end
			end
		end

		return v44 and math.ceil(v44 + s71)
	end

	local v34
	local v35 = math.floor(72 * v21 + 0.5)

	if not a1.comebackspin and v35 - v31 / 2 >= s72 + 1 then
		local v36 = fn50(v35, true)
		local v37 = fn40(v35, v1.supply.w, -1)
		local v38 = fn40(v35, v1.units.w, 1)

		if v36 and (not a1[s68.supply] or fn46(v21, (v37 + v1.supply.w / 2) / v21, (v36 + height / 2) / v21, v1.supply.w)) and (not a1[s68.units] or fn46(v21, (v38 + v1.units.w / 2) / v21, (v36 + height / 2) / v21, v1.units.w)) then
			v33, v34 = v35, v36
		end
	end

	v34 = v34 or fn50(v33, false) or fn50(v33, true)

	if v34 then
		if a1[s68.supply] then
			fn49("supply", fn40(v33, v1.supply.w, -1), v34)
		end

		if a1[s68.units] then
			fn49("units", fn40(v33, v1.units.w, 1), v34)
		end
	end

	local slotadvanced3 = a1.slotadvanced3 or a1.slotadvanced2 or a1.slotadvanced

	if slotadvanced3 then
		local v39 = -math.floor(v1.research.w / 2)
		local v40 = math.floor(slotadvanced3.y * v21 - v22 - s71 - height)

		if a1.slotrare then
			local v41 = v40 < (a1.slotlegend and a1.slotlegend.y * v21 + v22 + s72 or -math.huge) and v22 or 1

			if v39 < -math.floor(96 * v21 - v41 - s72) then
				v39 = -math.floor(96 * v21 - v41 - s71)
			end
		end

		fn49("research", v39, v40)
	end

	local v42 = {}

	for i9, item7 in ipairs(s67) do
		if a1[s68[item7]] then
			v42[item7] = {
				near = v11[item7],
				far = v20[item7],
				from = v18,
				to = v17,
				w = v1[item7].w,
				h = height,
				img = v1[item7].img
			}
		end
	end

	return v42
end

M.sectionTitlePlaces = fn41

local function fn42(place, a1)
	if not place.near then
		return false
	end

	return not place.far or a1 >= math.sqrt(place.from * place.to)
end

local function fn43(a1, a2, a3, a4, a5)
	local function fn46(a6, a7, a8, a9)
		return a1 < a6 + a8 and a6 < a1 + a3 and a2 < a7 + a9 and a7 < a2 + a4
	end

	for i2, item2 in ipairs(s79) do
		if fn46(item2[1], item2[2], item2[3], item2[4]) then
			return true
		end
	end

	local v1 = a5 == "ko" and s77 or s78

	return fn46(v1, s80, 640 - v1, s81)
end

M.sectionTitleUnderHud = fn43

function M.sectionTitleLayout(a1, a2, language, a3)
	local v1 = fn41(a1, language, a3)

	if not v1 then
		return nil
	end

	local v7 = {}

	for i2, item2 in ipairs(s67) do
		local place = v1[item2]

		if place then
			local v8 = fn42(place, a2)
			local near = v8 and place.near or place.far

			v7[item2] = {
				x = math.floor(near.x * a2 - place.w / 2 + 0.5),
				y = math.floor(near.y * a2 - place.h / 2 + 0.5),
				w = place.w,
				h = place.h,
				close = v8,
				nearFrom = place.to,
				hasClose = place.near ~= nil
			}
		end
	end

	return v7
end

local function fn44(a1, a2, a3, place, a4)
	if not a2 then
		a1.a, a1.x = 0

		return
	end

	if not a1.x or a4.snap then
		a1.x, a1.y = a2.x, a2.y
	else
		local dx = a2.x - a1.x
		local dy = a2.y - a1.y

		if not (dx * dx + dy * dy > 0.25) then
			a1.x, a1.y = a2.x, a2.y
		else
			a1.x, a1.y = a1.x + dx * a4.ease, a1.y + dy * a4.ease
		end
	end

	local v1 = a4.rootX + a1.x * a4.zoom - place.w / 2
	local v7 = a4.rootY + a1.y * a4.zoom - place.h / 2
	local v8 = a3 and not fn43(v1, v7, place.w, place.h, a4.lang) and 1 or 0

	if a4.snap then
		a1.a = v8
	elseif v8 > a1.a then
		a1.a = math.min(v8, a1.a + a4.fade)
	else
		a1.a = math.max(v8, a1.a - a4.fade)
	end

	if a1.a > 0 then
		love.graphics.setColor(1, 1, 1, a1.a)
		love.graphics.draw(place.img, math.floor(v1 * a4.device + 0.5) / a4.device, math.floor(v7 * a4.device + 0.5) / a4.device)
	end
end

local s84 = {}
local s85 = {}
local s86 = {}
local s87 = -1
local s88
local s89 = {}

function M.drawSectionTitles(ui2, a1, a2, a3)
	local language = ui2 and ui2.menuSettings and ui2.menuSettings.language or "ko"
	local v1 = 0
	local v7 = 0

	for idx in pairs(s42) do
		local v8 = a1[idx]

		if v8 then
			v1, v7 = v1 + 1, v7 + math.floor(v8.x) * 3 + math.floor(v8.y) * 7
		end
	end

	if v1 ~= s85.count or v7 ~= s85.sum or language ~= s85.lang then
		for idx2 in pairs(s84) do
			s84[idx2] = nil
		end

		for idx3 in pairs(s42) do
			local v9 = a1[idx3]

			if v9 then
				s84[idx3] = {
					x = v9.x - a2 / 2,
					y = v9.y - a3 / 2
				}
			end
		end

		s85.count, s85.sum, s85.lang = v1, v7, language
		s85.places = next(s84) and fn41(s84, language, a2) or nil
	end

	local places = s85.places

	if not places then
		return
	end

	local now = love.timer.getTime()
	local v10 = love.timer.getDelta()
	local v11 = love.graphics.transformPoint(0, 0)
	local v12 = love.graphics.transformPoint(1, 0)

	s89.snap = now - s87 > 0.25 or language ~= s88
	s87, s88 = now, language
	s89.device = math.max(1, v12 - v11)
	s89.ease = 1 - math.exp(-v10 * 14)
	s89.fade = v10 * s82
	s89.zoom, s89.lang = s28, language
	s89.rootX, s89.rootY = a2 / 2 + total, a3 / 2 + total2

	for i2, item2 in ipairs(s67) do
		local place = places[item2]

		if not place then
			s86[item2] = nil
		else
			local v13 = s86[item2]

			if not v13 then
				v13 = {
					close = {
						a = 0
					},
					wide = {
						a = 0
					}
				}
				s86[item2] = v13
			end

			local v14 = fn42(place, s28)

			fn44(v13.close, place.near, v14, place, s89)
			fn44(v13.wide, place.far, not v14, place, s89)
		end
	end

	love.graphics.setColor(1, 1, 1, 1)
end

function M.isUnlockNodeOwned(a1, a2)
	local unlockNodeFor = M._unlockNodeFor and M._unlockNodeFor[a1]
	local v1 = unlockNodeFor and unlockNodeFor[tostring(a2)]

	return v1 ~= nil and s57[v1] ~= nil and s57[v1].maxed == true
end

function M.dropLevelTag(text)
	return (tostring(text or ""):gsub("%s*%([^%s%d%(%)%.]+%.?%s*%d+%)%s*$", ""))
end

function M.coreMachineLabel(a1, language)
	if not a1 then
		return nil
	end

	local okMachines, Machines = pcall(require, "src.game.machines")

	if not okMachines or not Machines.coreMachine then
		return nil
	end

	local okCores, Cores = pcall(require, "src.game.cores")
	local v1 = okCores and Cores.getById and Cores.getById(a1) or {
		key = a1
	}
	local v7 = Machines.coreMachine(v1)

	if v7 == "nudge" or v7 == "blast" then
		return Language.getText("collection_core_" .. v7 .. "_only", language), v7
	end

	return nil
end

function M.unlockSectionText(self, language)
	if not self then
		return nil
	end

	if self.unlockCoreKey then
		local v1, v7 = M.coreMachineLabel(self.unlockCoreKey, language)

		return Language.getText("upgrade_unlock_label", language), Language.getText("core.name." .. self.unlockCoreKey, language), Language.formatCoreDesc(self.unlockCoreKey, Language.getText("core.desc." .. self.unlockCoreKey, language)), v1, v7
	end

	local unlockSection = self.unlockSection

	if not unlockSection then
		return nil
	end

	local text = Language.getText(unlockSection.descKey, language)

	if self.unlock and self.unlock.kind == "core" then
		text = Language.formatCoreDesc(self.unlock.key, text)
	end

	if unlockSection.dropLevel then
		text = M.dropLevelTag(text)
	end

	local v8
	local v9

	if self.unlock and self.unlock.kind == "core" then
		v8, v9 = M.coreMachineLabel(self.unlock.key, language)
	end

	return Language.getText(unlockSection.labelKey, language), Language.getText(unlockSection.nameKey, language), text, v8, v9
end

function M.isBlastMachineUnlocked()
	return M.isContentUnlocked("machine", "blast")
end

function M.isBlastMachineOffered()
	return s57.blastmachine ~= nil and s57.blastmachine.maxed ~= true and fn25("blastmachine") == true
end

function M.migrateLegacyTree()
	if M._legacyTreeState ~= true then
		return 0
	end

	M._legacyTreeState = false

	local okDiscovery, Discovery = pcall(require, "src.game.discovery")

	if not okDiscovery or not Discovery or not Discovery.seen then
		return 0
	end

	local count = 0

	for i2, demoCoreNode in ipairs(M._demoCoreNodes or {}) do
		local v1 = s57[demoCoreNode]
		local unlock2 = v1 and v1.unlock

		if unlock2 and not v1.maxed and (Discovery.seen("cores", unlock2.key) or Discovery.seen("cores", unlock2.id)) then
			v1.maxed = true
			count = count + 1
		end
	end

	if count > 0 then
		for k7, v7 in pairs(s57) do
			if v7.parent and v7.maxed then
				local v8 = fn12(k7)

				v8.revealed, v8.unlockLineProgress, v8.scaleX, v8.scaleY = true, 1, 1, 1
			end
		end
	end

	return count
end

local function fn45(a1)
	return s57[a1] ~= nil and s57[a1].maxed == true
end

function M.getStartEssenceBonus()
	return fn45("startessence") and 2 or 0
end

function M.getWinGoldBonus()
	return fn45("wingold") and 5 or 0
end

function M.getLastSpinDiscount()
	return fn45("lastspin") and 50 or 0
end

function M.getShopDiscountEnabled()
	return fn45("shopdiscount")
end

function M.getMercContractExtraUses()
	return fn45("mercextend") and 1 or 0
end

function M.getBlastMissDiscountEnabled()
	return fn45("blastmastery")
end

function M.getQuestRerollEnabled()
	return fn45("questreroll")
end

function M.isCodexUnlocked()
	return fn45("codex")
end

function M.isBattleSpeed3Unlocked()
	return fn45("battlespeed3")
end

function M.getCoreFavoriteSlots()
	return (fn45("corefav") and 1 or 0) + (fn45("corefav2") and 1 or 0)
end

function M.statKeyOf(a1, a2)
	if a1 == "corefav" or a1 == "corefav2" then
		return fn45(a1 == "corefav" and "corefav2" or "corefav") and "upgrade_corefav2_stat" or "upgrade_corefav_stat"
	end

	return a2 and a2.statKey
end

function M.getCoreFavorites()
	local v1 = {}
	local coreFavoriteSlots = M.getCoreFavoriteSlots()

	for i2 = 1, coreFavoriteSlots do
		v1[i2] = M._coreFav and M._coreFav[i2] or false
	end

	return v1
end

function M.setCoreFavorite(coreFavoriteSlots, a1)
	coreFavoriteSlots = math.floor(tonumber(coreFavoriteSlots) or 0)

	if coreFavoriteSlots < 1 or coreFavoriteSlots > M.getCoreFavoriteSlots() then
		return false
	end

	M._coreFav = M._coreFav or {}
	M._coreFavOff = M._coreFavOff or {}

	local coreFav = M._coreFav[coreFavoriteSlots]
	local coreFavOff = M._coreFavOff[coreFavoriteSlots]

	if a1 then
		for i2 = 1, 2 do
			if i2 ~= coreFavoriteSlots and M._coreFav[i2] == a1 then
				M._coreFav[i2], M._coreFavOff[i2] = coreFav, coreFav and coreFavOff or nil
			end
		end
	end

	M._coreFav[coreFavoriteSlots] = a1 or nil
	M._coreFavOff[coreFavoriteSlots] = nil

	return true
end

function M.isCoreFavoriteOn(a1)
	return not M._coreFavOff or not M._coreFavOff[a1]
end

function M.setCoreFavoriteOn(a1, a2)
	a1 = math.floor(tonumber(a1) or 0)

	if a1 < 1 or a1 > M.getCoreFavoriteSlots() or not M._coreFav or not M._coreFav[a1] then
		return false
	end

	M._coreFavOff = M._coreFavOff or {}
	M._coreFavOff[a1] = not a2 or nil

	return true
end

function M.fillNewCoreFavorite()
	local coreFavoriteSlots = M.getCoreFavoriteSlots()
	local coreFavorites = M.getCoreFavorites()

	if coreFavoriteSlots < 1 or coreFavorites[coreFavoriteSlots] then
		return false
	end

	local seen = {}
	local list3 = {}

	for i2, coreFavorite in ipairs(coreFavorites) do
		if coreFavorite then
			seen[coreFavorite] = true
		end
	end

	for i3, favoriteCandidate in ipairs(require("src.game.cores").favoriteCandidates()) do
		if not seen[favoriteCandidate.key] then
			list3[#list3 + 1] = favoriteCandidate.key
		end
	end

	if not list3[1] then
		return false
	end

	return M.setCoreFavorite(coreFavoriteSlots, list3[love.math.random(#list3)])
end

function M.getActiveCoreFavorites()
	local list3 = {}

	for i2, getCoreFavorite in ipairs(M.getCoreFavorites()) do
		if getCoreFavorite and M.isCoreFavoriteOn(i2) then
			list3[#list3 + 1] = getCoreFavorite
		end
	end

	return list3
end

function M.getStoneStandSlots()
	if not fn45("stoneshop") then
		return 0
	end

	return fn45("stoneshop2") and 4 or 3
end

function M.getStandRoll()
	return M._standRoll or 0
end

function M.bumpStandRoll()
	M._standRoll = (M._standRoll or 0) + 1
end

function M.isStandSold()
	return M._standSold == true
end

function M.setStandSold(a1)
	M._standSold = a1 and true or nil
end

function M.getStandCarry()
	local v1 = {}

	for i2, item2 in ipairs(M._standCarry or {}) do
		v1[i2] = item2
	end

	return v1
end

function M.setStandCarry(a1)
	local list3 = {}

	for i2, item2 in ipairs(type(a1) == "table" and a1 or {}) do
		if type(item2) == "string" then
			list3[#list3 + 1] = item2
		end
	end

	M._standCarry = #list3 > 0 and list3 or nil
end

local s90 = {
	2,
	3,
	4,
	6,
	9,
	13
}
local s91 = {
	"slotodds",
	"maxunit",
	"maxhp",
	"slotadvanced",
	"slotnudge",
	"startgold",
	"shopreroll",
	"corereroll",
	"slotadvanced2",
	"factionsynergy",
	"slotadvanced3",
	"maxunit2",
	"blastmachine",
	"slotrare",
	"maxunit3",
	"slotlegend",
	"slotprism",
	"fatestone",
	"stoneshop"
}

function M.devFirstClearBudget(a1)
	local total6 = 0

	for i2 = 1, math.min(#s90, (tonumber(a1) or 1) - 1) do
		total6 = total6 + 2 * s90[i2] * 23
	end

	return total6
end

function M.devPreset(a1, a2)
	for k7, v7 in pairs(s57) do
		v7.maxed = false
	end

	local v1 = a2 == "full"
	local v9 = v1 and math.huge or M.devFirstClearBudget(a1)
	local total6 = 0
	local count = 0

	local function fn46(a3)
		local v12 = s57[a3]
		local cost = v12 and tonumber(v12.cost) or 0

		return v12 ~= nil and not v12.maxed and cost > 0 and total6 + cost <= v9 and (a3 == "slotodds" or s57.slotodds.maxed) and fn25(a3)
	end

	local function fn47(a3)
		s57[a3].maxed = true
		total6 = total6 + s57[a3].cost
		count = count + 1
	end

	local v10 = true

	while v10 do
		v10 = false

		for i2, item2 in ipairs(s91) do
			if fn46(item2) then
				fn47(item2)

				v10 = true
			end
		end
	end

	while true do
		local v11

		for k8, v8 in pairs(s57) do
			if fn46(k8) and (not v11 or v8.cost < s57[v11].cost or v8.cost == s57[v11].cost and k8 < v11) then
				v11 = k8
			end
		end

		if not v11 then
			break
		end

		fn47(v11)
	end

	M.setUpgradeState(M.getUpgradeState())

	return {
		bought = count,
		spent = total6,
		budget = v1 and total6 or v9,
		left = v1 and 0 or v9 - total6
	}
end

function M.ownAll()
	for k7, v7 in pairs(s57) do
		v7.maxed = true
	end

	M.setUpgradeState(M.getUpgradeState())
end

function M.getPadTargets()
	local list3 = {}
	local unlockAll = M.isSandboxActive() and s46.unlockAll

	for k7, v7 in pairs(s42) do
		local v1 = s34 / 2 + total + (v7.x - s34 / 2) * s28
		local v8 = s35 / 2 + total2 + (v7.y - s35 / 2) * s28
		local weight = v7.w * s28
		local v9 = v7.h * s28
		local v10 = v1 + weight / 2
		local v11 = v8 + v9 / 2

		if not (unlockAll and v10 >= unlockAll.x and v10 < unlockAll.x + unlockAll.w and v11 >= unlockAll.y and v11 < unlockAll.y + unlockAll.h) and weight > 2 and v9 > 2 and v1 + weight > 0 and v8 + v9 > 0 and v1 < s34 and v8 < s35 then
			list3[#list3 + 1] = {
				id = k7,
				x = v1,
				y = v8,
				w = weight,
				h = v9
			}
		end
	end

	if M.isSandboxActive() and s46.unlockAll then
		local unlockAll2 = s46.unlockAll

		list3[#list3 + 1] = {
			id = "sandbox_unlock_all",
			x = unlockAll2.x,
			y = unlockAll2.y,
			w = unlockAll2.w,
			h = unlockAll2.h
		}
	end

	local rect = s16 and s16.rect

	if rect then
		list3[#list3 + 1] = {
			id = "back",
			x = rect.x,
			y = rect.y,
			w = rect.w,
			h = rect.h
		}
	end

	return list3
end

function M.setPadPan(a1, a2)
	M._padPanX = tonumber(a1) or 0
	M._padPanY = tonumber(a2) or 0
end

return M
