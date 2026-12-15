if jit then
	jit.off(true, true)
end

local devConfig = require("src.dev_config")
local webMenu = require("src.web_menu_build")

local startupRejected = false
if webMenu.startupRuntime then
	-- LÖVE's default run calls love.load before returning its frame loop.
	-- End only a rejected PAS startup at that boundary, without the error loop.
	local run = love.run
	function love.run()
		local frame = run()
		if startupRejected then return function() return 0 end end
		return frame
	end
end

devConfig.initWindowsUnicodePaths()

local loaded = package.loaded
local s1 = require
local s2 = type

function require(a1)
	local v1 = loaded[a1]

	if s2(v1) == "table" then
		return v1
	end

	return s1(a1)
end

RuntimeDiagnostics = RuntimeDiagnostics or require("src.runtime_diagnostics")

RuntimeDiagnostics.installEarlyErrorHandler()

local s3 = "d54b4db5ead8db96993f21d8102f135827994dfb0bd8e84d22a9d31b83236f6b"

local function fn1(content2)
	local v1 = love and love.data

	if not v1 or not v1.hash or not v1.encode then
		error("SlotBound release integrity support is unavailable.", 0)
	end

	local v2 = v1.hash("sha256", content2)

	return v1.encode("string", "hex", v2):lower()
end

if not devConfig.DISABLE_RELEASE_INTEGRITY and type(s3) == "string" then
	local s4 = "src/release_integrity.lua"
	local fs = love.filesystem
	local s5 = false

	if type(fs._verifyProtected) ~= "function" then
		local content = fs.read(s4)

		s5 = type(content) == "string" and fn1(content) == s3
	else
		local fileInfo = fs.getInfo(s4, "file")

		s5 = type(fileInfo) == "table" and type(fileInfo.size) == "number" and fs._verifyProtected(s4, fileInfo.size, s3) == true
	end

	if not s5 then
		error("SlotBound could not start because its game files were modified or corrupted. " .. "Please reinstall an official copy. (integrity bootstrap mismatch)", 0)
	end
end

require("src.release_integrity").verify()

local PlatformWindow = require("src.platform_window")

MainMenuLeakMonitor = nil
TransitionStress = nil

local s6 = love and love.filesystem
local s7 = s6 and s6.getInfo and not s6.getInfo("release.flag", "file") and not s6.getInfo("build_release.flag", "file")

if s7 and os and os.getenv and os.getenv("SLOTBOUND_LEAK_MONITOR") then
	local okLeakProbe, LeakProbe = pcall(require, "src.dev.leak_probe")

	if okLeakProbe and LeakProbe then
		LeakProbe.install()
	end

	local okMainmenuLeakMonitor, MainmenuLeakMonitor = pcall(require, "src.dev.mainmenu_leak_monitor")

	if okMainmenuLeakMonitor and MainmenuLeakMonitor then
		MainMenuLeakMonitor = MainmenuLeakMonitor
	end
end

if s7 and os and os.getenv and (os.getenv("SLOTBOUND_TRANSITION_STRESS") or os.getenv("SLOTBOUND_WINDOW_STATE_TEST")) then
	local okTransitionStress, TransitionStress2 = pcall(require, "src.dev.transition_stress")

	if okTransitionStress and TransitionStress2 then
		TransitionStress = TransitionStress2
	end
end

PresentationPacer = PresentationPacer or require("src.presentation_pacer")

function getBorderlessDesktopArea()
	if love.window and love.window.getDesktopDimensions then
		local v1, v2, v3 = pcall(love.window.getDesktopDimensions)

		if v1 and v2 and v3 and v2 > 0 and v3 > 0 then
			return 0, 0, v2, v3
		end
	end

	return 0, 0, 1280, 720
end

function getBorderlessWindowBounds()
	local v1, v2, v3, v4 = getBorderlessDesktopArea()

	if PlatformWindow and PlatformWindow.getBorderlessWindowBounds then
		return PlatformWindow.getBorderlessWindowBounds(v1, v2, v3, v4)
	end

	return v1, v2, v3, v4
end

local Constants = require("src.data.constants")
local Assets = require("src.data.assets")
local Language = require("src.data.language")
local Config = require("src.ui.config")

if uiAssets then
	local pauseBackground = uiAssets.pauseBackground
end

local Layout = require("src.ui.screen").layout
local Render = require("src.ui.render")

Render2 = Render2 or require("src.ui.render2")
GameplayCanvas = GameplayCanvas or require("src.ui.screen").canvas
DisplayPreview = DisplayPreview or require("src.ui.screen").preview
AlphaRayGlow = AlphaRayGlow or require("src.game.alpha_ray_glow")
Tutorial = Tutorial or require("src.ui.tutorial")
CoreSelectFlow = CoreSelectFlow or require("src.ui.flow").core_select
BattleStartGuard = BattleStartGuard or require("src.game.combat").start_guard
PauseMotion = PauseMotion or require("src.ui.effects").pause_motion
EditionNotice = EditionNotice or require("src.ui.flow").edition_notice
StartupSplash = StartupSplash or require("src.ui.flow").startup_splash
UnitSpawnFX = UnitSpawnFX or require("src.ui.effects").unit_spawn
Controller = Controller or require("src.ui.controller")
AudioDeviceRouter = AudioDeviceRouter or require("src.audio.device_router")

pcall(AudioDeviceRouter.initialize)

local Tooltip = require("src.ui.tooltip")
local Slot = require("src.game.slot")
local Battlefield = require("src.game.battlefield")
local Postprocess = require("src.game.postprocess")
local Mainmenu = require("src.ui.mainmenu")
local Upgrade = require("src.ui.upgrade")
local Quest = require("src.game.quest")
local Hidden = require("src.game.luck").hidden

WinPity = WinPity or require("src.game.luck").pity
GradeFloor = GradeFloor or require("src.game.luck").grade
RunSave = RunSave or require("src.game.run_save")

local s8

_G.__hiddenLuckDebug = Hidden.getState()

local s9 = (function()
	local v1 = love and love.filesystem

	if not v1 or not v1.getInfo then
		return nil
	end

	local info = v1.getInfo("release.flag", "file")
	local info2 = v1.getInfo("build_release.flag", "file")

	if not info and not info2 then
		return nil
	end

	if info and v1.read then
		local ok, res = pcall(v1.read, "release.flag")

		if ok and type(res) == "string" then
			local v2 = res:lower():match("^%s*(.-)%s*$")

			if v2 == "full" then
				return "full"
			end

			if v2 == "semi" or v2 == "semi_demo" then
				return "semi_demo"
			end
		end
	end

	return "demo"
end)()
local s10 = s9 ~= nil
local s11

local function fn2(a1)
	local v1 = tostring(a1 or ""):lower():gsub("_", "-")

	if v1:match("^zh%-hant") or v1:match("^zh%-tw") or v1:match("^zh%-hk") or v1:match("^zh%-mo") then
		return "zh-Hant"
	end

	if v1:match("^zh") then
		return "zh"
	end

	if v1:match("^ja") then
		return "ja"
	end

	if v1:match("^ko") then
		return "ko"
	end

	if v1:match("^en") then
		return "en"
	end

	if v1:match("^fr") then
		return "fr"
	end

	if v1:match("^it") then
		return "it"
	end

	if v1:match("^de") then
		return "de"
	end

	if v1:match("^es") then
		return "es"
	end

	if v1:match("^ru") then
		return "ru"
	end

	if v1:match("^pl") then
		return "pl"
	end

	if v1:match("^pt") then
		return "pt"
	end

	if v1:match("^tr") then
		return "tr"
	end

	return "en"
end

local function fn3()
	local okFfi, ffi = pcall(require, "ffi")

	if not okFfi or not ffi then
		return nil
	end

	if not pcall(function()
		ffi.cdef("      typedef unsigned short WCHAR;\n      int GetUserDefaultLocaleName(WCHAR* lpLocaleName, int cchLocaleName);\n    ")
	end) then
		return nil
	end

	local ok, res = pcall(ffi.load, "kernel32")

	if not ok or not res then
		return nil
	end

	local wchar = ffi.new("WCHAR[85]")
	local ok2, res2 = pcall(res.GetUserDefaultLocaleName, wchar, 85)

	if ok2 and tonumber(res2 or 0) > 0 then
		local list = {}

		for i = 0, math.min(84, tonumber(res2 or 0) - 1) do
			local v1 = tonumber(wchar[i]) or 0

			if v1 == 0 then
				break
			end

			if v1 < 128 then
				list[#list + 1] = string.char(v1)
			end
		end

		return table.concat(list)
	end

	return nil
end

local function fn4(a1)
	if type(a1) == "table" then
		for i, item in ipairs(a1) do
			local v1 = tostring(item or ""):match("^%-%-system%-language=(.+)$")

			if v1 and v1 ~= "" then
				return fn2(v1)
			end
		end
	end

	if os and os.getenv then
		local v2 = {
			os.getenv("LANGUAGE"),
			os.getenv("LC_ALL"),
			os.getenv("LC_MESSAGES"),
			os.getenv("LANG")
		}

		for j, item2 in ipairs(v2) do
			if item2 and item2 ~= "" then
				return fn2(item2)
			end
		end
	end

	return fn2(fn3())
end

ui = nil
canvas = nil
masterCanvas = nil
masterDepthStencil = nil
screenScale = 1
screenScaleX, screenScaleY = 1, 1
screenOffsetX, screenOffsetY = 0, 0

local s12 = 0

local function fn5(a1)
	if not love or not love.graphics then
		return
	end

	if a1 then
		love.graphics.origin()
	end

	love.graphics.setShader()

	if love.graphics.setStencilTest then
		love.graphics.setStencilTest()
	end

	if love.graphics.setScissor then
		love.graphics.setScissor()
	end

	if love.graphics.setColorMask then
		love.graphics.setColorMask(true, true, true, true)
	end

	love.graphics.setBlendMode("alpha", "alphamultiply")
	love.graphics.setColor(1, 1, 1, 1)
end

local function fn6()
	love.graphics.setCanvas()
	fn5(true)
end

local s13

local function fn7()
	if s13 then
		return s13
	end

	if not love or not love.graphics or not love.graphics.newShader then
		return nil
	end

	local ok, res = pcall(love.graphics.newShader, "    extern vec4 tintColor;\n    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n      float a = Texel(tex, tc).a;\n      return vec4(tintColor.rgb, tintColor.a * a);\n    }\n  ")

	if ok and res then
		s13 = res
	end

	return s13
end

local function fn8(a1)
	if not ui or not ui.virtual then
		return
	end

	local v1 = math.max(0, tonumber(a1) or 0)
	local v2 = masterCanvas and masterCanvas:getWidth() or love.graphics.getWidth()
	local v3 = masterCanvas and masterCanvas:getHeight() or love.graphics.getHeight()
	local v4 = screenScaleX or screenScale or 1
	local v5 = screenScaleY or screenScale or 1
	local v6 = ui.virtual.W
	local v7 = ui.virtual.H
	local v8 = screenOffsetX
	local v9 = screenOffsetY

	love.graphics.setShader()
	love.graphics.setColor(0, 0, 0, 1)

	local v10 = v8 - v1
	local v11 = v9 - v1
	local v12 = v8 + v6 * v4 + v1
	local v13 = v9 + v7 * v5 + v1
	local v14 = math.max(0, math.floor(v11 + 0.0001))

	if v14 > 0 then
		love.graphics.rectangle("fill", 0, 0, v2, v14)
	end

	local v15 = math.min(v3, math.ceil(v13 - 0.0001))

	if v15 < v3 then
		love.graphics.rectangle("fill", 0, v15, v2, v3 - v15)
	end

	local v16 = math.max(0, math.floor(v10 + 0.0001))

	if v16 > 0 then
		love.graphics.rectangle("fill", 0, 0, v16, v3)
	end

	local v17 = math.min(v2, math.ceil(v12 - 0.0001))

	if v17 < v2 then
		love.graphics.rectangle("fill", v17, 0, v2 - v17, v3)
	end

	love.graphics.setColor(1, 1, 1, 1)
end

function __slotDrawCreditsScroll(a1, a2, a3, a4, a5, a6)
	local creditsText = a1 and a1.pauseOverlay and a1.pauseOverlay.creditsText

	if not creditsText or creditsText.enabled == false or not a2 then
		return
	end

	local scrollArea = creditsText.scrollArea or {}
	local v1 = creditsText.scaleWithBackground == false and 1 or a5 or 1
	local v2 = creditsText.textScaleWithBackground == false and 1 or a5 or 1
	local v3 = math.floor((a3 or 0) + (scrollArea.x or 0) * v1 + (creditsText.offsetX or 0) + 0.5)
	local v4 = math.floor((a4 or 0) + (scrollArea.y or 0) * v1 + (creditsText.offsetY or 0) + 0.5)
	local weight = math.max(1, math.floor((scrollArea.w or a2:getWidth()) * v1 + 0.5))
	local v5 = math.max(1, math.floor((scrollArea.h or a2:getHeight()) * v1 + 0.5))
	local currentGameLang = _G.currentGameLang or a1 and a1.menuSettings and a1.menuSettings.language or "ko"
	local v6 = currentGameLang == "en"
	local v7 = currentGameLang == "ja"
	local v8 = currentGameLang == "zh"
	local titleEn = v8 and (creditsText.titleZh or creditsText.titleEn or "CREDITS") or v7 and (creditsText.titleJa or "クレジット") or v6 and (creditsText.titleEn or "CREDITS") or creditsText.titleKo or "크레딧"
	local v9 = v8 and (creditsText.bodyZh or creditsText.bodyEn or {}) or v7 and (creditsText.bodyJa or {}) or v6 and (creditsText.bodyEn or {}) or creditsText.bodyKo or {}

	if currentGameLang == "zh-Hant" then
		titleEn = creditsText.titleZhHant or "製作團隊"
		v9 = creditsText.bodyZhHant or {}
	elseif currentGameLang == "fr" then
		titleEn = creditsText.titleFr or "CRÉDITS"
		v9 = creditsText.bodyFr or {}
	elseif currentGameLang == "it" then
		titleEn = creditsText.titleIt or "RICONOSCIMENTI"
		v9 = creditsText.bodyIt or {}
	elseif currentGameLang == "de" then
		titleEn = creditsText.titleDe or "MITWIRKENDE"
		v9 = creditsText.bodyDe or {}
	elseif currentGameLang == "es" then
		titleEn = creditsText.titleEs or "CRÉDITOS"
		v9 = creditsText.bodyEs or {}
	elseif currentGameLang == "ru" then
		titleEn = creditsText.titleRu or "АВТОРЫ"
		v9 = creditsText.bodyRu or {}
	elseif currentGameLang == "pl" then
		titleEn = creditsText.titlePl or "TWÓRCY"
		v9 = creditsText.bodyPl or {}
	elseif currentGameLang == "pt" then
		titleEn = creditsText.titlePt or "CRÉDITOS"
		v9 = creditsText.bodyPt or {}
	elseif currentGameLang == "tr" then
		titleEn = creditsText.titleTr or "YAPIMCILAR"
		v9 = creditsText.bodyTr or {}
	end

	local v10 = math.max(0, math.min(1, tonumber(a6) or 1))

	if v10 <= 0 then
		return
	end

	local prevFont = love.graphics.getFont()
	local titleFont = creditsText.titleFont or a1 and (a1.fontPauseTitle or a1.fontTitle or a1.font) or prevFont
	local bodyFont = creditsText.bodyFont or a1 and (a1.fontPauseTitle or a1.fontTitle or a1.font) or prevFont
	local v11 = (creditsText.titleScale or 1) * v2
	local scale = (creditsText.bodyScale or 1) * v2
	local v12 = (bodyFont and bodyFont:getHeight() or 12) * scale
	local v13 = (creditsText.lineGapPx or 2) * v2
	local v14 = (creditsText.blankLineGapPx or 10) * v2
	local title = creditsText.title or {}
	local v15 = math.floor((a3 or 0) + (title.x or scrollArea.x or 0) * v1 + (creditsText.titleOffsetX or 0) * v2 + 0.5)
	local v16 = math.floor((a4 or 0) + (title.y or scrollArea.y or 0) * v1 + (creditsText.titleOffsetY or 0) * v2 + 0.5)
	local weight2 = math.max(1, math.floor((title.w or scrollArea.w or a2:getWidth()) * v1 + 0.5))
	local v17 = v4
	local v18 = v5
	local TextFit = require("src.ui.widgets").text_fit
	local v19 = math.max(1, weight - math.floor(8 * v2 + 0.5))
	local v20 = {}
	local total2 = 0

	for i, item in ipairs(v9) do
		if tostring(item or "") == "" then
			total2 = total2 + v14
		else
			v20[i] = TextFit.fit(tostring(item), v19, bodyFont, {
				maxLines = 2,
				lang = currentGameLang,
				scale = scale
			})
			total2 = total2 + (v12 + v13) * #v20[i].lines
		end
	end

	local v21 = (creditsText.resetGapPx or 20) * v2
	local v22 = math.max(1, total2 + v21)
	local now = love.timer and love.timer.getTime and love.timer.getTime() or 0

	a1._creditsScrollStartTime = a1._creditsScrollStartTime or now

	local v23 = v17 - ((now - a1._creditsScrollStartTime) * (creditsText.speedPxPerSec or 12) + (creditsText.startOffsetPx or 0)) % v22

	local function fn122(titleFont2, titleEn2, a7, weight3, a8, a9, a10, a11)
		titleEn2 = tostring(titleEn2 or "")

		if titleFont2 then
			love.graphics.setFont(titleFont2)
		end

		local v35 = titleFont2 and titleFont2:getWidth(titleEn2) or 0
		local v36 = a7 + (a11 or creditsText.textOffsetX or 0)

		if creditsText.align ~= "left" then
			v36 = math.floor(a7 + (weight3 - v35 * a9) * 0.5 + (a11 or creditsText.textOffsetX or 0) + 0.5)
		end

		local v37 = a10 or {
			1,
			1,
			1,
			1
		}
		local v38 = love.graphics.getShader and love.graphics.getShader() or nil
		local v39 = fn7()

		if v39 and v39.send then
			v39:send("tintColor", {
				v37[1] or 1,
				v37[2] or 1,
				v37[3] or 1,
				(v37[4] or 1) * v10
			})
			love.graphics.setShader(v39)
			love.graphics.setColor(1, 1, 1, 1)
		else
			love.graphics.setColor(v37[1] or 1, v37[2] or 1, v37[3] or 1, (v37[4] or 1) * v10)
		end

		love.graphics.print(titleEn2, v36, math.floor(a8 + 0.5), 0, a9, a9)

		if v39 then
			love.graphics.setShader(v38)
		end
	end

	local function fn123(titleFont2, line, a7, a8, a9)
		fn122(titleFont2, line, v3, weight, a7, a8, a9, 0)
	end

	local function fn124(a7)
		local palette = creditsText.palette or {}
		local v35 = tostring(a7 or "")

		if v35 == "Slotbound" then
			return palette.heading or palette.brand or creditsText.bodyColor
		end

		if v35 == "제작" or v35 == "Created by" or v35 == "制作" or v35 == "Special Thanks" or v35 == "特别鸣谢" or v35 == "製作" or v35 == "特別感謝" or v35 == "Création" or v35 == "Remerciements" or v35 == "Creato da" or v35 == "Ringraziamenti speciali" or v35 == "Entwickelt von" or v35 == "Besonderer Dank" or v35 == "Creado por" or v35 == "Agradecimientos especiales" or v35 == "Разработка" or v35 == "Особая благодарность" or v35 == "Twórca" or v35 == "Specjalne podziękowania" or v35 == "Criação" or v35 == "Agradecimentos especiais" then
			return palette.heading or palette.label or creditsText.bodyColor
		end

		if v35 == "스테이지 음악" or v35 == "Stage Music" or v35 == "ステージ音楽" or v35 == "关卡音乐" or v35 == "關卡音樂" or v35 == "Musique des zones" or v35 == "Musica delle aree" or v35 == "Gebietsmusik" or v35 == "Música de las zonas" or v35 == "Музыка зон" or v35 == "Muzyka obszarów" or v35 == "Música das áreas" then
			return palette.heading or palette.music or palette.label or creditsText.bodyColor
		end

		if v35 == "플레이해주셔서" or v35 == "감사합니다." or v35 == "플레이해주셔서 감사합니다." or v35 == "Thank you for playing." or v35 == "遊んでいただき" or v35 == "ありがとうございます。" or v35 == "遊んでいただきありがとうございます。" or v35 == "感谢游玩。" or v35 == "感謝遊玩。" or v35 == "Merci d'avoir joué !" or v35 == "Grazie per aver giocato!" or v35 == "Danke fürs Spielen!" or v35 == "¡Gracias por jugar!" or v35 == "Спасибо за игру!" or v35 == "Dziękujemy za grę!" or v35 == "Obrigado por jogar!" then
			return palette.footer or palette.thanks or creditsText.bodyColor
		end

		if v35:find("©", 1, true) == 1 then
			return palette.footer or palette.copyright or creditsText.bodyColor
		end

		if v35 == "" then
			return creditsText.bodyColor
		end

		return palette.name or palette.credit or creditsText.bodyColor
	end

	local unitSpawnBannerState = a1 and a1.unitSpawnBannerState
	local renderRect = unitSpawnBannerState and unitSpawnBannerState.active and unitSpawnBannerState._renderRect or nil

	if renderRect then
		local v24 = 2

		renderRect = {
			x = math.floor(renderRect.x - v24),
			y = math.floor(renderRect.y - v24),
			w = math.ceil(renderRect.w + v24 * 2),
			h = math.ceil(renderRect.h + v24 * 2)
		}
	end

	local v25, v26 = love.graphics.getStencilTest()

	if renderRect then
		local v27 = a1 and a1.virtual and a1.virtual.W or love.graphics.getWidth()
		local v28 = a1 and a1.virtual and a1.virtual.H or love.graphics.getHeight()

		love.graphics.stencil(function()
			love.graphics.rectangle("fill", 0, 0, v27, v28)
		end, "replace", 1)
		love.graphics.stencil(function()
			love.graphics.rectangle("fill", renderRect.x, renderRect.y, renderRect.w, renderRect.h)
		end, "replace", 0, true)
		love.graphics.setStencilTest("greater", 0)
	end

	fn122(titleFont, titleEn, v15, weight2, v16, v11, creditsText.titleColor, 0)

	if renderRect then
		love.graphics.setStencilTest(v25, v26)
	end

	local v29 = false

	if creditsText.clip ~= false or renderRect then
		love.graphics.stencil(function()
			if creditsText.clip == false then
				local v35 = a1 and a1.virtual and a1.virtual.W or love.graphics.getWidth()
				local v36 = a1 and a1.virtual and a1.virtual.H or love.graphics.getHeight()

				love.graphics.rectangle("fill", 0, 0, v35, v36)
			else
				love.graphics.rectangle("fill", v3, v17, weight, v18)
			end
		end, "replace", 1)

		if renderRect then
			love.graphics.stencil(function()
				love.graphics.rectangle("fill", renderRect.x, renderRect.y, renderRect.w, renderRect.h)
			end, "replace", 0, true)
		end

		love.graphics.setStencilTest("greater", 0)

		v29 = true
	end

	local function fn125(a7)
		local v35 = a7

		for j, item2 in ipairs(v9) do
			if tostring(item2 or "") ~= "" then
				local v36 = v20[j]

				for k, line in ipairs(v36.lines) do
					fn123(v36.font, line, v35 + (v36.small and 1 or 0), v36.scale, fn124(item2, j))

					v35 = v35 + v12 + v13
				end
			else
				v35 = v35 + v14
			end
		end
	end

	fn125(v23)
	fn125(v23 + total2 + v21)

	if v29 then
		love.graphics.setStencilTest(v25, v26)
	end

	if a1._creditsTextEditor and a1._creditsTextEditor.active then
		local v30 = {
			x = v3,
			y = v4,
			w = weight,
			h = v5
		}

		love.graphics.setColor(0.95, 0.9, 0.55, 0.18 * v10)
		love.graphics.rectangle("fill", v30.x, v30.y, v30.w, v30.h)
		love.graphics.setColor(0.98, 0.92, 0.58, 0.95 * v10)
		love.graphics.rectangle("line", v30.x + 0.5, v30.y + 0.5, v30.w - 1, v30.h - 1)
		love.graphics.setColor(0.98, 0.92, 0.58, 1 * v10)

		local v31 = 5

		love.graphics.rectangle("fill", v30.x + v30.w - v31, v30.y + v30.h - v31, v31, v31)
		love.graphics.rectangle("fill", v30.x + v30.w - v31, v30.y + math.floor(v30.h * 0.5) - 2, v31, v31)
		love.graphics.rectangle("fill", v30.x + math.floor(v30.w * 0.5) - 2, v30.y + v30.h - v31, v31, v31)

		local v32 = {
			w = 64,
			h = 16,
			x = v30.x + math.floor((v30.w - 64) * 0.5 + 0.5),
			y = v30.y + v30.h + 8
		}

		a1._creditsTextEditor.saveRect = v32

		love.graphics.setColor(0.18, 0.15, 0.2, 0.88 * v10)
		love.graphics.rectangle("fill", v32.x, v32.y, v32.w, v32.h)
		love.graphics.setColor(0.72, 0.66, 0.74, 0.95 * v10)
		love.graphics.rectangle("line", v32.x + 0.5, v32.y + 0.5, v32.w - 1, v32.h - 1)
		love.graphics.setColor(0.88, 0.84, 0.76, 1 * v10)

		local text = Language.getText("editor_save", currentGameLang)
		local prevFont2 = love.graphics.getFont()
		local v33 = prevFont2 and prevFont2:getWidth(text) or 0
		local v34 = prevFont2 and prevFont2:getHeight() or 10

		love.graphics.print(text, math.floor(v32.x + (v32.w - v33) * 0.5), math.floor(v32.y + (v32.h - v34) * 0.5 - 1))

		if now < (a1._creditsTextEditor.savedUntil or 0) then
			love.graphics.setColor(0.78, 0.95, 0.72, 1 * v10)
			love.graphics.print(Language.getText("editor_saved", currentGameLang), v32.x + v32.w + 6, v32.y + 1)
		end
	end

	love.graphics.setColor(1, 1, 1, 1)

	if prevFont then
		love.graphics.setFont(prevFont)
	end
end

local function pointInRect(mx, my, rect)
	return rect and mx and my and mx >= rect.x and mx <= rect.x + rect.w and my >= rect.y and my <= rect.y + rect.h
end

function __slotGetCreditsEditorRect(a1, a2, a3, a4, a5)
	local creditsText = a1 and a1.pauseOverlay and a1.pauseOverlay.creditsText

	if not creditsText or not a2 then
		return nil
	end

	local scrollArea = creditsText.scrollArea or {}
	local scale = creditsText.scaleWithBackground == false and 1 or a5 or 1

	return {
		x = math.floor((a3 or 0) + (scrollArea.x or 0) * scale + (creditsText.offsetX or 0) + 0.5),
		y = math.floor((a4 or 0) + (scrollArea.y or 0) * scale + (creditsText.offsetY or 0) + 0.5),
		w = math.max(1, math.floor((scrollArea.w or a2:getWidth()) * scale + 0.5)),
		h = math.max(1, math.floor((scrollArea.h or a2:getHeight()) * scale + 0.5)),
		bgX = a3 or 0,
		bgY = a4 or 0,
		scale = scale
	}
end

function __slotSaveCreditsTextTuning(a1)
	local creditsText = a1 and a1.pauseOverlay and a1.pauseOverlay.creditsText
	local scrollArea = creditsText and creditsText.scrollArea
	local v1 = love and love.filesystem

	if not creditsText or not scrollArea or not v1 or not v1.write then
		return false
	end

	local function fn122(a2)
		return tonumber(a2 or 0) or 0
	end

	local formatted = string.format("return {\n  creditsText = {\n    bodyOnly = true,\n    scrollArea = { x = %.3f, y = %.3f, w = %.3f, h = %.3f },\n  },\n}\n", fn122(scrollArea.x), fn122(scrollArea.y), fn122(scrollArea.w), fn122(scrollArea.h))

	return v1.write("credits_scroll_tuning.lua", formatted) == true
end

function __slotToggleCreditsTextEditor(a1)
	if not a1 then
		return false
	end

	a1._creditsTextEditor = a1._creditsTextEditor or {}

	local creditsTextEditor = a1._creditsTextEditor

	creditsTextEditor.active = creditsTextEditor.active ~= true
	creditsTextEditor.drag = nil

	return true
end

function __slotHandleCreditsTextEditorMousePressed(a1, a2, a3, a4, a5, mx, my, a6)
	if a6 ~= 1 then
		return false
	end

	local creditsTextEditor = a1 and a1._creditsTextEditor

	if not creditsTextEditor or not creditsTextEditor.active then
		return false
	end

	if pointInRect(mx, my, creditsTextEditor.saveRect) then
		if __slotSaveCreditsTextTuning(a1) then
			creditsTextEditor.savedUntil = (love.timer and love.timer.getTime and love.timer.getTime() or 0) + 1.2
		end

		return true
	end

	local rect = __slotGetCreditsEditorRect(a1, a2, a3, a4, a5)

	if not rect then
		return false
	end

	local v1 = 8
	local v2

	if mx >= rect.x + rect.w - v1 and my >= rect.y + rect.h - v1 and mx <= rect.x + rect.w + v1 and my <= rect.y + rect.h + v1 then
		v2 = "resize-both"
	elseif mx >= rect.x + rect.w - v1 and mx <= rect.x + rect.w + v1 and my >= rect.y and my <= rect.y + rect.h then
		v2 = "resize-w"
	elseif my >= rect.y + rect.h - v1 and my <= rect.y + rect.h + v1 and mx >= rect.x and mx <= rect.x + rect.w then
		v2 = "resize-h"
	elseif pointInRect(mx, my, rect) then
		v2 = "move"
	end

	if not v2 then
		return false
	end

	local creditsText = a1.pauseOverlay and a1.pauseOverlay.creditsText
	local scrollArea = creditsText and creditsText.scrollArea

	if not scrollArea then
		return false
	end

	creditsTextEditor.drag = {
		mode = v2,
		mx = mx,
		my = my,
		x = scrollArea.x or 0,
		y = scrollArea.y or 0,
		w = scrollArea.w or rect.w,
		h = scrollArea.h or rect.h,
		scale = math.max(0.0001, rect.scale or 1)
	}

	return true
end

function __slotHandleCreditsTextEditorMouseMoved(a1, a2, a3)
	local creditsTextEditor = a1 and a1._creditsTextEditor
	local drag2 = creditsTextEditor and creditsTextEditor.drag
	local creditsText = a1 and a1.pauseOverlay and a1.pauseOverlay.creditsText
	local scrollArea = creditsText and creditsText.scrollArea

	if not drag2 or not scrollArea then
		return false
	end

	local v1 = (a2 - drag2.mx) / drag2.scale
	local v2 = (a3 - drag2.my) / drag2.scale

	if drag2.mode == "move" then
		scrollArea.x = math.floor(drag2.x + v1 + 0.5)
		scrollArea.y = math.floor(drag2.y + v2 + 0.5)
	elseif drag2.mode == "resize-w" then
		scrollArea.w = math.max(24, math.floor(drag2.w + v1 + 0.5))
	elseif drag2.mode == "resize-h" then
		scrollArea.h = math.max(24, math.floor(drag2.h + v2 + 0.5))
	elseif drag2.mode == "resize-both" then
		scrollArea.w = math.max(24, math.floor(drag2.w + v1 + 0.5))
		scrollArea.h = math.max(24, math.floor(drag2.h + v2 + 0.5))
	end

	return true
end

function __slotHandleCreditsTextEditorMouseReleased(a1)
	local creditsTextEditor = a1 and a1._creditsTextEditor

	if not creditsTextEditor or not creditsTextEditor.drag then
		return false
	end

	creditsTextEditor.drag = nil

	return true
end

function __slotGetCurrentCreditsBackgroundRect(a1, a2)
	local pauseOverlayState = a1 and a1.pauseOverlayState
	local creditsBackground = a2 and a2.ui and a2.ui.creditsBackground
	local creditsBackground2 = a1 and a1.pauseOverlay and a1.pauseOverlay.creditsBackground

	if not pauseOverlayState or not pauseOverlayState.active or not creditsBackground or not creditsBackground2 or creditsBackground2.enabled == false then
		return nil
	end

	if pauseOverlayState.settingsMode == true or pauseOverlayState._settingsPending then
		return nil
	end

	local settingsMode = pauseOverlayState._settingsPending and not pauseOverlayState.settingsMode
	local settingsDelaySec = a1.pauseOverlay and a1.pauseOverlay.settingsDelaySec or 0.35
	local settingsT = pauseOverlayState._settingsT or 0
	local v1 = settingsMode and math.min(1, settingsT / math.max(0.0001, settingsDelaySec)) or 0
	local v2 = 1 - (1 - v1) * (1 - v1) * (1 - v1)
	local scale = creditsBackground2.scale or 1
	local offsetX = math.floor((creditsBackground2.offsetX or 0) + 0.5)
	local offsetY = math.floor((creditsBackground2.offsetY or 0) + 0.5) - 28 * v2

	return {
		img = creditsBackground,
		x = offsetX,
		y = math.floor((pauseOverlayState.y or 0) + offsetY + 0.5),
		scale = scale
	}
end

cursorImage = nil
cursorHotspotX, cursorHotspotY = 0, 0
_linuxGameCursorImageData = nil
_linuxGameCursorScale = nil
_linuxGameCursorAppliedScale = nil
WindowActivityState = WindowActivityState or {
	secureDesktop = false,
	visible = true,
	focused = true,
	nextSecureDesktopCheck = 0
}
FpsCounterState = FpsCounterState or {
	visible = false
}

function __slotDrawFpsCounter()
	if not FpsCounterState or FpsCounterState.visible ~= true then
		return
	end

	return require("src.ui.widgets").fps_counter.draw()
end

function __slotCursorShown(a1, a2)
	if Controller and Controller.mode == "pad" then
		return true
	end

	local lwindow = love.window

	if lwindow and lwindow.hasMouseFocus and not lwindow.hasMouseFocus() then
		return false
	end

	a2 = tonumber(a2) or screenScaleX or screenScale or 1

	local v1 = math.ceil((screenOffsetX or 0) + (ui and ui.virtual and ui.virtual.W or 640) * a2 - 0.0001)
	local screenW = love.graphics.getWidth()

	if screenW and screenW < v1 then
		v1 = screenW
	end

	local v2 = (tonumber(a1) or 0) + ((cursorHotspotX or 0) + 1) * a2

	return v1 > math.ceil(v2 - 0.5)
end

SlotSteamOverlayOpen = SlotSteamOverlayOpen or false

function __slotKeysOnly()
	local lkeyboard = love.keyboard

	if lkeyboard and lkeyboard.setTextInput then
		pcall(lkeyboard.setTextInput, SlotSteamOverlayOpen == true)
	end
end

function __slotSteamOverlay(a1)
	SlotSteamOverlayOpen = a1 == true

	__slotKeysOnly()
end

function __slotToggleBattlefieldSandbox(a1)
	if not a1 then
		return nil
	end

	a1.sandboxMode = a1.sandboxMode ~= true

	if not a1.sandboxMode then
		if __slotReleaseSandboxStatusForces then
			__slotReleaseSandboxStatusForces(a1)
		end

		a1.sandboxStatusForces = {}
		a1._sandboxQuickRects = nil
		a1._sandboxStatusForceRects = nil
		a1._sandboxClassRects = nil
		a1._enemySpawnUI = nil
	end

	return a1.sandboxMode == true
end

function refreshSecureDesktopState(a1)
	if not WindowActivityState then
		return false
	end

	local v1 = love and love.system and love.system.getOS and love.system.getOS() or nil

	if v1 ~= "Windows" or WindowActivityState.focused ~= false then
		WindowActivityState.secureDesktop = false

		return false
	end

	local now = love and love.timer and love.timer.getTime and love.timer.getTime() or 0

	if not a1 and now < (WindowActivityState.nextSecureDesktopCheck or 0) then
		return WindowActivityState.secureDesktop == true
	end

	WindowActivityState.nextSecureDesktopCheck = now + 0.25

	local v2 = PlatformWindow.isInteractiveDesktopAvailable(v1)

	WindowActivityState.secureDesktop = v2 == false

	return WindowActivityState.secureDesktop
end

_blankCursor = nil

function applyLinuxGameCursorHardware()
	if not love or not love.system or not love.system.getOS or love.system.getOS() ~= "Linux" then
		return false
	end

	if not _linuxGameCursorImageData or not love.mouse or not love.mouse.newCursor or not love.image then
		return false
	end

	local v1 = math.max(1, math.floor((screenScale or 1) + 0.5))

	if v1 > 8 then
		v1 = 8
	end

	if _linuxGameCursorAppliedScale == v1 then
		if love.mouse.setVisible then
			love.mouse.setVisible(true)
		end

		return true
	end

	return (pcall(function()
		local v2 = _linuxGameCursorImageData
		local width = v2:getWidth()
		local height = v2:getHeight()
		local imgData = love.image.newImageData(width * v1, height * v1)

		for i = 0, height * v1 - 1 do
			local v3 = math.floor(i / v1)

			for j = 0, width * v1 - 1 do
				local v4 = math.floor(j / v1)

				imgData:setPixel(j, i, v2:getPixel(v4, v3))
			end
		end

		local v5 = math.max(0, math.min(width * v1 - 1, math.floor((cursorHotspotX or 0) * v1 + 0.5)))
		local v6 = math.max(0, math.min(height * v1 - 1, math.floor((cursorHotspotY or 0) * v1 + 0.5)))
		local v7 = love.mouse.newCursor(imgData, v5, v6)

		love.mouse.setCursor(v7)
		love.mouse.setVisible(true)

		_linuxGameCursorAppliedScale = v1
		_linuxGameCursorScale = v1
	end))
end

backgroundMainImage = nil
backgroundMainPaperGlowDistanceImage = nil
backgroundSettingBarImage = nil
backgroundCoreImage = nil
backgroundCoreNumberImage = nil
backgroundSlotImage = nil
backgroundSlotColourFilterImage = nil
backgroundSlotRopeImage = nil
backgroundSymbolOddsImage = nil
backgroundSlotLeftImage = nil
backgroundMonsterBodyImage = nil
backgroundMonsterHeadShadowImage = nil
backgroundMonsterHeadImage = nil
backgroundMonsterHeadData = nil
backgroundMonsterHeadLaughImage = nil
backgroundMonsterHeadLaughData = nil
monsterHeadAnim = nil
backgroundMonsterEyeShineImage = nil
backgroundFiremanBgImage = nil
backgroundFiremanBgData = nil
firemanSpriteImage = nil
firemanSpriteImageData = nil
fireman = nil
backgroundShopBackgroundImage = nil
backgroundShopInvenBackgroundImage = nil
shopkeeper = nil
backgroundShopInfoBackgroundImage = nil
backgroundStoneQuestBackgroundImage = nil
backgroundSpinBtnData = nil
backgroundSpinBtnImage = nil
backgroundSpinBtnOutlineImage = nil
backgroundSpinBtnPressedImage = nil
backgroundSlotShadowImage = nil
backgroundWaveCounterImage = nil
backgroundItemPanelData = nil
backgroundItemPanelBrokenImage = nil
backgroundItemPanelShadowUncommonImage = nil
backgroundCharacterPanelImage = nil
backgroundCharacterPanelData = nil
backgroundItemPanelCooltimeData = nil
backgroundItemPanelCooltimeBBox = nil
slotBgAnim = {
	state = "init",
	settleY = -10,
	bounceDur = 0.24,
	dropDur = 0.85,
	y = 0,
	t = 0
}
scrollIntroAnim = {
	frame = 0,
	fps = 8,
	squashT = -1,
	pulseStartT = -1,
	t = 0,
	countdownModalTriggered = false,
	countdownModalPending = false,
	spinCountdown = 5,
	slideT = 0,
	slideY = 0,
	slideState = "done",
	done = true,
	active = false
}
coreBgAnim = {
	state = "wait",
	riseDur = 0.45,
	y = 0,
	t = 0
}
absorbGlowAnim = {
	fadeT = 0,
	fadeDur = 0.6,
	state = "off",
	radiusDur = 0.5,
	radiusT = 0,
	active = false
}

local function fn9(a1)
	if not masterCanvas then
		love.graphics.setCanvas()

		return
	end

	if masterDepthStencil then
		love.graphics.setCanvas({
			masterCanvas,
			depthstencil = masterDepthStencil
		})
	elseif a1 then
		love.graphics.setCanvas({
			masterCanvas,
			stencil = true
		})
	else
		love.graphics.setCanvas(masterCanvas)
	end
end

local function fn10()
	if __slotStoveNotice then
		require("src.ui.flow").stove_notice.draw()
	end

	if not masterCanvas then
		fn6()
		DisplayPreview.draw()

		return
	end

	fn6()
	love.graphics.clear(0.1803921568627451, 0.13333333333333333, 0.1843137254901961, 1)
	love.graphics.setColor(1, 1, 1, 1)
	love.graphics.setBlendMode("replace", "premultiplied")

	if not Postprocess then
		love.graphics.draw(masterCanvas, 0, 0)
	else
		Postprocess.draw(masterCanvas)
	end

	love.graphics.setBlendMode("alpha", "alphamultiply")
	love.graphics.setColor(1, 1, 1, 1)
	DisplayPreview.draw()
end

function love.threaderror(a1, a2)
	local v1 = "worker thread stopped: " .. tostring(a2)

	if RuntimeDiagnostics and RuntimeDiagnostics.recordEvent then
		pcall(RuntimeDiagnostics.recordEvent, "THREAD_ERROR", v1)
	end

	print(v1)
end

function love.errorhandler(a1)
	a1 = tostring(a1)

	local v1 = debug and debug.traceback and debug.traceback("", 2) or ""
	if webMenu.enabled then
		print("SLOTBOUND_WEB_ERROR " .. a1 .. "\n" .. v1)
	end

	local v2 = WindowActivityState or {}
	local stoneActivated = ui and ui._stoneActivated
	local unitSpawnBannerState = ui and ui.unitSpawnBannerState
	local gMath = rawget(_G, "math")
	local v3 = "ok"

	if not package or not package.loaded or not rawequal(gMath, package.loaded.math) then
		v3 = type(gMath)

		if v3 == "number" then
			v3 = v3 .. ":" .. ("%.17g"):format(gMath)
		end
	end

	local v4 = jit and jit.status and (jit.status() and "on" or "off") or "none"
	local joined = table.concat({
		"phase=" .. tostring(phase),
		"focused=" .. tostring(v2.focused),
		"visible=" .. tostring(v2.visible),
		"stone=" .. tostring(stoneActivated and stoneActivated.phase or "none"),
		"spawnBanner=" .. tostring(unitSpawnBannerState and unitSpawnBannerState.active == true or false),
		"upgradeTransition=" .. tostring(upgradeTransition and upgradeTransition.state or "none"),
		"math=" .. v3,
		"jit=" .. v4,
		"cores=" .. tostring(rawget(_G, "__slotCpuCoresNote") or "all")
	}, ", ")
	local v5 = RuntimeDiagnostics and RuntimeDiagnostics.getLogPath and RuntimeDiagnostics.getLogPath() or "errorlog.txt"
	local formatted = ("SlotBound crashed:\n\n%s\n\nContext: %s\nLog: %s\n%s"):format(a1, joined, tostring(v5), v1)

	if RuntimeDiagnostics and RuntimeDiagnostics.recordFatal then
		pcall(RuntimeDiagnostics.recordFatal, a1, v1, joined)
	end

	if love and love.system and love.system.setClipboardText then
		pcall(love.system.setClipboardText, formatted)
	end

	if not love or not love.graphics or not love.event then
		return function()
			return
		end
	end

	pcall(function()
		if love.mouse and love.mouse.setVisible then
			love.mouse.setVisible(true)
		end

		if love.audio and love.audio.stop then
			love.audio.stop()
		end

		if love.graphics then
			if love.graphics.setCanvas then
				love.graphics.setCanvas()
			end

			if love.graphics.setShader then
				love.graphics.setShader()
			end

			if love.graphics.setScissor then
				love.graphics.setScissor()
			end

			if love.graphics.setStencilTest then
				love.graphics.setStencilTest()
			end

			if love.graphics.origin then
				love.graphics.origin()
			end

			if love.graphics.setBlendMode then
				love.graphics.setBlendMode("alpha", "alphamultiply")
			end
		end
	end)

	local function fn122()
		local screenW, screenH = love.graphics.getDimensions()

		love.graphics.clear(0.1, 0.2, 0.65, 1)
		love.graphics.setColor(1, 1, 1, 1)

		local v6 = 24
		local text = Language.getText("error_screen_title", _G.currentGameLang or "ko")

		love.graphics.print(text, v6, v6)

		local v7 = v6 + 28
		local v8 = screenW - v6 * 2

		if v8 < 100 then
			v8 = 100
		end

		love.graphics.printf(formatted, v6, v7, v8)
		love.graphics.print(Language.getText("error_screen_exit", _G.currentGameLang or "ko"), v6, screenH - v6 - 18)
	end

	return function()
		while true do
			love.event.pump()

			for i, j, idx, idx2, idx3 in love.event.poll() do
				if i == "quit" then
					return 1
				end

				if i == "keypressed" and j == "escape" then
					return 1
				end
			end

			love.graphics.origin()
			fn122()
			love.graphics.present()

			if love.timer then
				love.timer.sleep(0.01)
			end
		end
	end
end

function resetAbsorbGlowAnim()
	absorbGlowAnim.active = false
	absorbGlowAnim.state = "off"
	absorbGlowAnim.fadeT = 0
	absorbGlowAnim.radiusT = 0
	absorbGlowAnim.fadeDur = 0.6
	absorbGlowAnim.radiusDur = 0.5
end

local s14 = 30
local s15 = 2

function ensureStreamingBgm(a1, a2)
	if not a1 or a1.src or a1.loadDisabled then
		return
	end

	local now = love.timer.getTime()

	if now < (a1.nextAttempt or 0) then
		return
	end

	a1.loadAttempts = (a1.loadAttempts or 0) + 1
	a1.nextAttempt = now + s14

	local ok, res = pcall(love.audio.newSource, a1.path, "stream")

	if (not ok or not res) and a2 ~= a1.path and love.filesystem.getInfo(a2) then
		ok, res = pcall(love.audio.newSource, a2, "stream")

		if ok and res then
			a1.path = a2
		end
	end

	if ok and res then
		if res.setLooping then
			res:setLooping(true)
		end

		a1.src = res
		a1.loadAttempts = 0
		a1.nextAttempt = 0
	elseif a1.loadAttempts >= s15 then
		a1.loadDisabled = true
	end
end

MainMenuBgm = MainMenuBgm or {
	nextAttempt = 0,
	path = "src/audio/soundtrack/mainmenu.ogg"
}

function ensureMainMenuBgm()
	ensureStreamingBgm(MainMenuBgm, "audio/soundtrack/mainmenu.ogg")
end

Stage1Bgm = Stage1Bgm or {
	nextAttempt = 0,
	path = "src/audio/soundtrack/stage1.mp3"
}

function ensureStage1Bgm()
	if not webMenu.prepareStageBgm(1, Stage1Bgm) then return end
	ensureStreamingBgm(Stage1Bgm, "audio/soundtrack/stage1.mp3")
	webMenu.reportStageBgm(1, Stage1Bgm)
end

Stage2Bgm = Stage2Bgm or {
	nextAttempt = 0,
	path = "src/audio/soundtrack/stage2.mp3"
}

function ensureStage2Bgm()
	if not webMenu.prepareStageBgm(2, Stage2Bgm) then return end
	ensureStreamingBgm(Stage2Bgm, "audio/soundtrack/stage2.mp3")
	webMenu.reportStageBgm(2, Stage2Bgm)
end

Stage3Bgm = Stage3Bgm or {
	nextAttempt = 0,
	path = "src/audio/soundtrack/stage3.mp3"
}

function ensureStage3Bgm()
	if not webMenu.prepareStageBgm(3, Stage3Bgm) then return end
	ensureStreamingBgm(Stage3Bgm, "audio/soundtrack/stage3.mp3")
	webMenu.reportStageBgm(3, Stage3Bgm)
end

Stage4Bgm = Stage4Bgm or {
	nextAttempt = 0,
	path = "src/audio/soundtrack/stage4.mp3"
}

function ensureStage4Bgm()
	if not webMenu.prepareStageBgm(4, Stage4Bgm) then return end
	ensureStreamingBgm(Stage4Bgm, "audio/soundtrack/stage4.mp3")
	webMenu.reportStageBgm(4, Stage4Bgm)
end

Stage5Bgm = Stage5Bgm or {
	nextAttempt = 0,
	path = "src/audio/soundtrack/stage5.mp3"
}

function ensureStage5Bgm()
	if not webMenu.prepareStageBgm(5, Stage5Bgm) then return end
	ensureStreamingBgm(Stage5Bgm, "audio/soundtrack/stage5.mp3")
	webMenu.reportStageBgm(5, Stage5Bgm)
end

Stage6Bgm = Stage6Bgm or {
	nextAttempt = 0,
	path = "src/audio/soundtrack/stage6.mp3"
}

function ensureStage6Bgm()
	if not webMenu.prepareStageBgm(6, Stage6Bgm) then return end
	ensureStreamingBgm(Stage6Bgm, "audio/soundtrack/stage6.mp3")
	webMenu.reportStageBgm(6, Stage6Bgm)
end

BattleBgm = BattleBgm or {
	nextAttempt = 0,
	path = "src/audio/soundtrack/battle.ogg"
}

function ensureBattleBgm()
	ensureStreamingBgm(BattleBgm, "audio/soundtrack/battle.ogg")
end

JudgementBgm = JudgementBgm or {
	nextAttempt = 0,
	path = "src/audio/soundtrack/judgement.ogg"
}

function ensureJudgementBgm()
	ensureStreamingBgm(JudgementBgm, "audio/soundtrack/judgement.ogg")
end

BossBgm = BossBgm or {
	nextAttempt = 0,
	path = "src/audio/soundtrack/boss.ogg"
}

function ensureBossBgm()
	ensureStreamingBgm(BossBgm, "audio/soundtrack/boss.ogg")
end

BgmMixState = BgmMixState or {
	pauseMul = 1,
	menuVolumeMul = 1.25,
	stage6VolumeMul = 3.28,
	stage3IntroVolumeMul = 3.3,
	stage3VolumeMul = 3,
	stage2VolumeMul = 2,
	stage1VolumeMul = 1.08,
	masterMul = 0.3,
	gapDur = 0.4,
	gapDelay = 0,
	fadeSpeed = 0.7,
	boss = 0,
	judgement = 0,
	battle = 0,
	stage6 = 0,
	stage3 = 0,
	stage2 = 0,
	stage1 = 0,
	menu = 0,
	pauseFadeSpeed = 1.8,
	pauseDuck = 0.55
}
StoneSlotModSoundState = {
	volume = 0,
	fadeSpeed = 1.8,
	target = 0
}

function updateStoneSlotModFade(a1)
	local v1 = StoneSlotModSoundState
	local source = v1 and v1.source or loadedAssets and loadedAssets.audio and loadedAssets.audio.stoneSlotMod

	if not v1 or not source then
		return
	end

	local v2 = v1.fadeSpeed * (a1 or 0)

	if v1.volume < v1.target then
		v1.volume = math.min(v1.target, v1.volume + v2)
	elseif v1.volume > v1.target then
		v1.volume = math.max(v1.target, v1.volume - v2)
	end

	local stoneSlotMod = loadedAssets and loadedAssets.audioBaseGain and loadedAssets.audioBaseGain.stoneSlotMod or 1
	local sfxVolume = ui and ui.menuSettings and ui.menuSettings.sfxVolume or 1

	source:setVolume(v1.volume * stoneSlotMod * sfxVolume)

	if v1.volume <= 0 and v1.target == 0 and source:isPlaying() then
		source:stop()
	end
end

function updateBgmMix(a1, a2, a3, snapshot)
	local bgmVolume = a3 and a3.menuSettings and a3.menuSettings.bgmVolume or 1
	local masterMul = BgmMixState and BgmMixState.masterMul or 1
	local v1 = (a3 and a3.pauseOverlayState and a3.pauseOverlayState.active) == true
	local mode = snapshot and snapshot.mode or nil
	local v2 = a2 == "spin" or a2 == "prep" or a2 == "battle" or mode == "battle"
	local currentStage = tonumber(snapshot and (snapshot.stage or snapshot.currentStage) or CurrentStage) or 1
	local pauseDuck = 0
	local pauseDuck2 = 0
	local pauseDuck3 = 0
	local pauseDuck4 = 0
	local pauseDuck5 = 0
	local pauseDuck6 = 0
	local pauseDuck7 = 0
	local pauseDuck8 = 0
	local pauseDuck9 = 0
	local pauseDuck10 = 0

	if a2 == "menu" or a2 == "upgrade" then
		pauseDuck = 1
	elseif v2 then
		if currentStage == 6 then
			pauseDuck7 = 1
		elseif currentStage == 5 then
			pauseDuck6 = 1
		elseif currentStage == 4 then
			pauseDuck5 = 1
		elseif currentStage == 3 then
			pauseDuck4 = 1
		elseif currentStage == 2 then
			pauseDuck3 = 1
		else
			pauseDuck2 = 1
		end
	end

	local prevTarget = BgmMixState._prevTarget or "none"
	local v3 = "none"

	if pauseDuck10 == 1 then
		v3 = "boss"
	elseif pauseDuck9 == 1 then
		v3 = "judgement"
	elseif pauseDuck8 == 1 then
		v3 = "battle"
	elseif pauseDuck7 == 1 then
		v3 = "stage6"
	elseif pauseDuck6 == 1 then
		v3 = "stage5"
	elseif pauseDuck5 == 1 then
		v3 = "stage4"
	elseif pauseDuck4 == 1 then
		v3 = "stage3"
	elseif pauseDuck3 == 1 then
		v3 = "stage2"
	elseif pauseDuck2 == 1 then
		v3 = "stage1"
	elseif pauseDuck == 1 then
		v3 = "menu"
	end

	if (prevTarget == "stage1" and (v3 == "battle" or v3 == "judgement" or v3 == "boss") or (prevTarget == "battle" or prevTarget == "judgement" or prevTarget == "boss") and v3 == "stage1" or prevTarget == "battle" and (v3 == "judgement" or v3 == "boss") or prevTarget == "judgement" and (v3 == "battle" or v3 == "boss") or prevTarget == "boss" and (v3 == "battle" or v3 == "judgement") or prevTarget == "menu" and (v3 == "stage1" or v3 == "stage2" or v3 == "stage3" or v3 == "stage4" or v3 == "stage5" or v3 == "stage6" or v3 == "battle") or (prevTarget == "stage1" or prevTarget == "stage2" or prevTarget == "stage3" or prevTarget == "stage4" or prevTarget == "stage5" or prevTarget == "stage6" or prevTarget == "battle" or prevTarget == "judgement" or prevTarget == "boss") and v3 == "menu") and BgmMixState._transitionGap == nil then
		BgmMixState._transitionGap = BgmMixState.gapDur or 0.4
	end

	BgmMixState._prevTarget = v3

	if (BgmMixState._transitionGap or 0) > 0 then
		BgmMixState._transitionGap = BgmMixState._transitionGap - (a1 or 0)

		if BgmMixState._transitionGap <= 0 then
			BgmMixState._transitionGap = nil
		end

		if v3 ~= "menu" then
			pauseDuck2 = 0
			pauseDuck3 = 0
			pauseDuck4 = 0
			pauseDuck5 = 0
			pauseDuck6 = 0
			pauseDuck7 = 0
			pauseDuck8 = 0
			pauseDuck9 = 0
			pauseDuck10 = 0
		end
	end

	local function fn122(a4, pauseDuck12, a5)
		if a4 < pauseDuck12 then
			a4 = a4 + a5

			if pauseDuck12 < a4 then
				a4 = pauseDuck12
			end
		elseif pauseDuck12 < a4 then
			a4 = a4 - a5

			if a4 < pauseDuck12 then
				a4 = pauseDuck12
			end
		end

		return a4
	end

	local v4 = (BgmMixState.fadeSpeed or 0.7) * (a1 or 0)

	BgmMixState.menu = fn122(BgmMixState.menu or 0, pauseDuck, v4)

	if (pauseDuck2 or 0) > (BgmMixState.stage1 or 0) then
		BgmMixState.stage1 = pauseDuck2
	else
		BgmMixState.stage1 = fn122(BgmMixState.stage1 or 0, pauseDuck2, v4)
	end

	if (pauseDuck3 or 0) > (BgmMixState.stage2 or 0) then
		BgmMixState.stage2 = pauseDuck3
	else
		BgmMixState.stage2 = fn122(BgmMixState.stage2 or 0, pauseDuck3, v4)
	end

	if (pauseDuck4 or 0) > (BgmMixState.stage3 or 0) then
		BgmMixState.stage3 = pauseDuck4
	else
		BgmMixState.stage3 = fn122(BgmMixState.stage3 or 0, pauseDuck4, v4)
	end

	if not (pauseDuck5 > (BgmMixState.stage4 or 0)) then
		BgmMixState.stage4 = fn122(BgmMixState.stage4 or 0, pauseDuck5, v4)
	else
		BgmMixState.stage4 = pauseDuck5
	end

	BgmMixState.stage5 = fn122(BgmMixState.stage5 or 0, pauseDuck6, v4)
	BgmMixState.stage6 = fn122(BgmMixState.stage6 or 0, pauseDuck7, v4)
	BgmMixState.battle = fn122(BgmMixState.battle or 0, pauseDuck8, v4)
	BgmMixState.judgement = fn122(BgmMixState.judgement or 0, pauseDuck9, v4)
	BgmMixState.boss = fn122(BgmMixState.boss or 0, pauseDuck10, v4)

	local pauseDuck11 = v1 and (BgmMixState.pauseDuck or 0.45) or 1
	local v5 = (BgmMixState.pauseFadeSpeed or 1.8) * (a1 or 0)

	BgmMixState.pauseMul = fn122(BgmMixState.pauseMul or 1, pauseDuck11, v5)

	local v6 = bgmVolume * masterMul * (BgmMixState.pauseMul or 1)

	if BgmMixState.menu > 0 then
		ensureMainMenuBgm()
	end

	local src = MainMenuBgm and MainMenuBgm.src

	if src then
		if src.setLooping then
			src:setLooping(true)
		end

		if src.setVolume then
			src:setVolume(v6 * (BgmMixState.menuVolumeMul or 1.25) * BgmMixState.menu)
		end

		if src.isPlaying and not src:isPlaying() and BgmMixState.menu > 0.001 then
			src:play()
		end

		if src.isPlaying and src:isPlaying() and BgmMixState.menu <= 0.0005 then
			src:stop()
		end
	end

	if BgmMixState.stage1 > 0 then
		ensureStage1Bgm()
	end

	local src2 = Stage1Bgm and Stage1Bgm.src

	if src2 then
		if src2.setLooping then
			src2:setLooping(true)
		end

		if src2.setVolume then
			src2:setVolume(v6 * (BgmMixState.stage1VolumeMul or 1) * BgmMixState.stage1)
		end

		if src2.isPlaying and not src2:isPlaying() and BgmMixState.stage1 > 0.001 then
			src2:play()
		end

		if src2.isPlaying and src2:isPlaying() and BgmMixState.stage1 <= 0.0005 then
			src2:stop()
		end
	end

	if BgmMixState.stage2 > 0 then
		ensureStage2Bgm()
	end

	local src3 = Stage2Bgm and Stage2Bgm.src

	if src3 then
		if src3.setLooping then
			src3:setLooping(true)
		end

		if src3.setVolume then
			src3:setVolume(v6 * (BgmMixState.stage2VolumeMul or 1) * BgmMixState.stage2)
		end

		if src3.isPlaying and not src3:isPlaying() and BgmMixState.stage2 > 0.001 then
			src3:play()
		end

		if src3.isPlaying and src3:isPlaying() and BgmMixState.stage2 <= 0.0005 then
			src3:stop()
		end
	end

	if BgmMixState.stage3 > 0 then
		ensureStage3Bgm()
	end

	local src4 = Stage3Bgm and Stage3Bgm.src

	if src4 then
		if src4.setLooping then
			src4:setLooping(true)
		end

		local stage3VolumeMul = BgmMixState.stage3VolumeMul or 3

		if src4.tell then
			local v7 = math.max(0, tonumber(src4:tell("seconds")) or 0)

			if v7 < 15.5 then
				local stage3IntroVolumeMul = BgmMixState.stage3IntroVolumeMul or 3.3
				local v8 = math.max(0, math.min(1, (v7 - 10) / 5.5))

				stage3VolumeMul = stage3IntroVolumeMul + (stage3VolumeMul - stage3IntroVolumeMul) * v8
			end
		end

		if src4.setVolume then
			src4:setVolume(v6 * stage3VolumeMul * BgmMixState.stage3)
		end

		if src4.isPlaying and not src4:isPlaying() and BgmMixState.stage3 > 0.001 then
			src4:play()
		end

		if src4.isPlaying and src4:isPlaying() and BgmMixState.stage3 <= 0.0005 then
			src4:stop()
		end
	end

	if BgmMixState.stage4 > 0 then
		ensureStage4Bgm()
	end

	local src5 = Stage4Bgm and Stage4Bgm.src

	if src5 then
		if src5.setLooping then
			src5:setLooping(true)
		end

		if src5.setVolume then
			src5:setVolume(v6 * (BgmMixState.stage4VolumeMul or 3) * BgmMixState.stage4)
		end

		if src5.isPlaying and not src5:isPlaying() and BgmMixState.stage4 > 0.001 then
			src5:play()
		end

		if src5.isPlaying and src5:isPlaying() and BgmMixState.stage4 <= 0.0005 then
			src5:stop()
		end
	end

	if BgmMixState.stage5 > 0 then
		ensureStage5Bgm()
	end

	local src6 = Stage5Bgm and Stage5Bgm.src

	if src6 then
		if src6.setLooping then
			src6:setLooping(true)
		end

		if src6.setVolume then
			src6:setVolume(v6 * (BgmMixState.stage5VolumeMul or 1.15) * BgmMixState.stage5)
		end

		if src6.isPlaying and not src6:isPlaying() and BgmMixState.stage5 > 0.001 then
			src6:play()
		end

		if src6.isPlaying and src6:isPlaying() and BgmMixState.stage5 <= 0.0005 then
			src6:stop()
		end
	end

	if BgmMixState.stage6 > 0 then
		ensureStage6Bgm()
	end

	local src7 = Stage6Bgm and Stage6Bgm.src

	if src7 then
		if src7.setLooping then
			src7:setLooping(true)
		end

		if src7.setVolume then
			src7:setVolume(v6 * (BgmMixState.stage6VolumeMul or 3.28) * BgmMixState.stage6)
		end

		if src7.isPlaying and not src7:isPlaying() and BgmMixState.stage6 > 0.001 then
			src7:play()
		end

		if src7.isPlaying and src7:isPlaying() and BgmMixState.stage6 <= 0.0005 then
			src7:stop()
		end
	end

	if BgmMixState.battle > 0 then
		ensureBattleBgm()
	end

	local src8 = BattleBgm and BattleBgm.src

	if src8 then
		if src8.setLooping then
			src8:setLooping(true)
		end

		if src8.setVolume then
			src8:setVolume(v6 * BgmMixState.battle)
		end

		if src8.isPlaying and not src8:isPlaying() and BgmMixState.battle > 0.001 then
			src8:play()
		end

		if src8.isPlaying and src8:isPlaying() and BgmMixState.battle <= 0.0005 then
			src8:stop()
		end
	end

	if BgmMixState.judgement > 0 then
		ensureJudgementBgm()
	end

	local src9 = JudgementBgm and JudgementBgm.src

	if src9 then
		if src9.setLooping then
			src9:setLooping(true)
		end

		if src9.setVolume then
			src9:setVolume(v6 * BgmMixState.judgement)
		end

		if src9.isPlaying and not src9:isPlaying() and BgmMixState.judgement > 0.001 then
			src9:play()
		end

		if src9.isPlaying and src9:isPlaying() and BgmMixState.judgement <= 0.0005 then
			src9:stop()
		end
	end

	if BgmMixState.boss > 0 then
		ensureBossBgm()
	end

	local src10 = BossBgm and BossBgm.src

	if src10 then
		if src10.setLooping then
			src10:setLooping(true)
		end

		if src10.setVolume then
			src10:setVolume(v6 * BgmMixState.boss)
		end

		if src10.isPlaying and not src10:isPlaying() and BgmMixState.boss > 0.001 then
			src10:play()
		end

		if src10.isPlaying and src10:isPlaying() and BgmMixState.boss <= 0.0005 then
			src10:stop()
		end
	end
end

coreNumAnim = {
	slideDur = 0.45,
	t = 0,
	startDelay = 0,
	startAfter = "rise",
	fromX = 0,
	state = "wait",
	x = 0
}
slot = nil
battlefield = nil
loadedAssets = nil
spinCount = 0
coreSelectionsMade = 0
coreFreeRerollsRemaining = 0
lastLayout = nil
pendingBattle = {
	t = 0,
	delay = 0,
	active = false
}
WAVE_TIMER_ENABLED = false
waveTimer = {
	fadeT = 0,
	dur = 60,
	disabled = true,
	appearDur = 0.35,
	appearT = 0,
	state = "countdown",
	t = 0,
	hidden = true,
	fadeDur = 0.6
}

local function fn11()
	local v1 = Upgrade and Upgrade.getPrepTimeBonusSec and Upgrade.getPrepTimeBonusSec() or 0

	return 60 + math.max(0, tonumber(v1) or 0)
end

local function fn12()
	local v1 = Upgrade and Upgrade.getStartGoldBonus and Upgrade.getStartGoldBonus() or 0

	return 450 + math.max(0, tonumber(v1) or 0)
end

local function fn13()
	local v1 = Upgrade and Upgrade.getStartingMercContractCount and Upgrade.getStartingMercContractCount() or 0

	return math.max(0, math.floor(tonumber(v1) or 0))
end

local function fn14()
	return Upgrade and Upgrade.getComebackGoldBonus and Upgrade.getComebackGoldBonus() or 0
end

local function fn15()
	return Upgrade and Upgrade.getCoreFreeRerollBonus and Upgrade.getCoreFreeRerollBonus() or 0
end

local function fn16()
	return Upgrade and Upgrade.getFirstCoreSpinReqDelta and Upgrade.getFirstCoreSpinReqDelta() or 0
end

function hasFirstCoreUncommonGuarantee()
	return math.max(0, math.floor(tonumber(Upgrade and Upgrade.getFirstCoreUncommonGuarantee and Upgrade.getFirstCoreUncommonGuarantee() or 0) or 0))
end

local function fn17()
	return Upgrade and Upgrade.getShopFirstRerollDiscount and Upgrade.getShopFirstRerollDiscount() or 0
end

local function fn18()
	local v1 = math.max(0, math.floor(tonumber(fn17()) or 0))

	return math.max(0, 2 - v1)
end

function getItemInventoryCapacity()
	local v1 = Upgrade and Upgrade.getItemInventoryAdd and Upgrade.getItemInventoryAdd() or 0
	local v2 = math.max(0, math.floor(tonumber(v1) or 0))

	return math.min(8, 6 + v2)
end

function getItemRefundRate()
	return Upgrade and Upgrade.getItemRefundRate and Upgrade.getItemRefundRate() or 0.5
end

local function fn19()
	return not WAVE_TIMER_ENABLED or (Upgrade and Upgrade.isPrepTimerDisabled and Upgrade.isPrepTimerDisabled()) == true
end

local function fn20(a1)
	local v1 = Upgrade and Upgrade.getMaxInterestBonus and Upgrade.getMaxInterestBonus() or 0
	local v2 = math.max(0, tonumber(v1) or 0)

	if v2 <= 0 then
		return 0
	end

	local v3 = math.max(0, tonumber(a1 or coins) or 0)
	local v4 = math.min(v2, math.floor(v3 / 100) * 10)

	if v4 <= 0 then
		return 0
	end

	coins = math.max(0, (tonumber(coins) or 0) + v4)

	if ui then
		ui.coinsBalanceTarget = coins
	end

	if addCoinPopup then
		addCoinPopup(v4)
	end

	return v4
end

local function fn21()
	local id = battlefield and battlefield.wave and tonumber(battlefield.wave.id) or 0
	local v1 = battlefield and battlefield.wave and battlefield.wave.active == true

	return math.max(1, v1 and id or id + 1)
end

local function fn22(opts)
	local okCores, Cores = pcall(require, "src.game.cores")

	if not okCores or not Cores or not Cores.onBattleEnd then
		return 0
	end

	local v1 = Cores.onBattleEnd({
		waveId = tonumber(opts and opts.waveId) or fn21(),
		victory = opts and opts.victory == true
	})
	local gold = math.max(0, math.floor(tonumber(v1 and v1.gold or 0) or 0))

	if gold > 0 then
		coins = math.max(0, (tonumber(coins) or 0) + gold)

		if ui then
			ui.coinsBalanceTarget = coins
		end

		if addCoinPopup then
			addCoinPopup(gold)
		end
	end

	return gold
end

function __slotCanPrepareBattlefieldNow()
	if battlefield and battlefield.awakeningModal then
		return false
	end

	if not BattleStartGuard or not BattleStartGuard.canPrepare or not BattleStartGuard.canPrepare(battlefield) then
		return false
	end

	if phase ~= "spin" and phase ~= "prep" then
		return false
	end

	if slot then
		if slot.spin and slot.spin.active then
			return false
		end

		if slot.result and slot.result.winSeq and slot.result.winSeq.active then
			return false
		end

		if slot._witchTorchPending then
			return false
		end

		if slot._doubleLedgerCascade and slot._doubleLedgerCascade.active then
			return false
		end

		if slot._doubleLedgerCascadePending then
			return false
		end

		if slot._luckyNail and slot._luckyNail.active then
			return false
		end

		for i, reel in ipairs(slot.reels or {}) do
			if reel and reel.nudge and reel.nudge.active then
				return false
			end
		end
	end

	if drag and drag.active then
		return false
	end

	for k, v2 in pairs(battlefield and battlefield.rosterUnits or {}) do
		if v2 and v2._held then
			return false
		end
	end

	if scrollIntroAnim and scrollIntroAnim.countdownModalPending then
		return false
	end

	if coinPopups and #coinPopups > 0 then
		return false
	end

	if ui then
		if ui._coreSelect and ui._coreSelect.active then
			return false
		end

		if ui._preSpinSeq and ui._preSpinSeq.active then
			return false
		end

		if ui._stoneActivated and ui._stoneActivated.active then
			return false
		end

		if ui._shopMode or ui._stoneMode then
			return false
		end

		if ui.slot and ui.slot.crookedFangSwap and ui.slot.crookedFangSwap.active then
			return false
		end

		if ui.slot and ui.slot.tricksterCubeTurn and ui.slot.tricksterCubeTurn.active then
			return false
		end

		local pauseOverlayState = ui.pauseOverlayState

		if pauseOverlayState and (pauseOverlayState.active or pauseOverlayState.settingsMode) then
			return false
		end
	end

	return true
end

function __slotCanStartBattleNow()
	return __slotCanPrepareBattlefieldNow() and not CoreSelectFlow.hasPending(ui)
end

local function fn23(right)
	if not __slotCanStartBattleNow() then
		return false
	end

	if not BattleStartGuard.claim(battlefield) then
		return false
	end

	if s8 then
		s8()
	end

	if __slotTakeRunCheckpoint then
		__slotTakeRunCheckpoint()
	end

	if _G.Render2 and _G.Render2.closeDpsWindow then
		_G.Render2.closeDpsWindow(ui, false)
	end

	if _G.Render2 and _G.Render2.closeSynergyWindow then
		_G.Render2.closeSynergyWindow(ui, false)
	end

	local v1 = coins
	local waveId = fn21()
	local v2 = math.max(0, math.floor(tonumber(spinsLeft or 0) or 0))

	if battlefield:beginBattle(right) == false then
		return false
	end

	fn20(v1)

	local okCores, Cores = pcall(require, "src.game.cores")

	if okCores and Cores and Cores.onBattleStart then
		local v3 = Cores.onBattleStart({
			waveId = waveId,
			remainingBaseSpins = v2
		})
		local gold = math.max(0, math.floor(tonumber(v3 and v3.gold) or 0))

		if gold > 0 then
			coins = math.max(0, (tonumber(coins) or 0) + gold)

			if ui then
				ui.coinsBalanceTarget = coins
			end

			if addCoinPopup then
				addCoinPopup(gold)
			end
		end
	end

	if pendingBattle then
		pendingBattle.deferStart = false
	end

	return true
end

phase = "menu"
GameEditionMode = s9 or GameEditionMode or "full"

Upgrade.applyUpgradeEffects()

function isDemoMode()
	return GameEditionMode == "demo" or GameEditionMode == "semi_demo"
end

function isDemoContentLocked(a1, a2)
	local v1 = math.floor(tonumber(a1) or 1)

	if GameEditionMode == "full" then
		return false
	end

	if GameEditionMode == "semi_demo" then
		return v1 < 1 or v1 > 6
	end

	local v2 = math.floor(tonumber(a2) or 1)

	return v1 < 1 or v1 > 2 or v2 < 1 or v2 > 3 or v1 == 2 and v2 == 3
end

function toggleGameEditionMode()
	if s10 then
		GameEditionMode = s9

		return GameEditionMode
	end

	if GameEditionMode == "demo" then
		GameEditionMode = "full"
	elseif GameEditionMode == "full" then
		GameEditionMode = "semi_demo"
	else
		GameEditionMode = "demo"
	end

	require("src.ui.upgrade").applyUpgradeEffects()

	if EditionNotice and EditionNotice.show then
		EditionNotice.show(GameEditionMode)
	end

	return GameEditionMode
end

CurrentStage = CurrentStage or 1
OriginiteFirstReachedGates = OriginiteFirstReachedGates or {}
RunSaveSlots = RunSaveSlots or {}
upgradeTransition = {
	dur = 0.15,
	t = 0,
	cx = 0,
	cy = 0,
	maxR = 0,
	state = "idle",
	active = false
}
displayModeTransition = {
	fadeDur = 0.12,
	alpha = 0,
	vx = 0,
	phase = "idle",
	t = 0,
	vy = 0,
	active = false
}
WindowModeChangeState = WindowModeChangeState or {
	applying = false
}

function currentVSyncEnabled()
	return not ui or not ui.menuSettings or ui.menuSettings.vsyncEnabled ~= false
end

function resolveRequestedVSync(a1)
	local v1 = a1 or ui and ui.menuSettings and ui.menuSettings.displayMode or "borderless"
	local v2 = PlatformWindow.vsyncForMode(v1, currentVSyncEnabled())

	if PresentationPacer and PresentationPacer.adjustVSyncForMode then
		v2 = PresentationPacer.adjustVSyncForMode(v1, v2)
	end

	return v2
end

function applyVSyncSetting()
	if not love.window or not love.window.setVSync then
		return false
	end

	local v1 = pcall(love.window.setVSync, resolveRequestedVSync()) == true

	if v1 and PresentationPacer and PresentationPacer.refresh then
		PresentationPacer.refresh()
	end

	return v1
end

function applyDisplayMode(a1)
	local v1 = (a1 == "fullscreen" or a1 == "borderless") and a1 or "windowed"
	local v2 = PlatformWindow.isFullscreenMode(v1)
	local v3 = PlatformWindow.isBorderlessWindowMode(v1)
	local v4 = PlatformWindow.fullscreenTypeForMode(v1)
	local v5 = resolveRequestedVSync(v1)
	local v6
	local v7
	local v8 = 1280
	local v9 = 720

	if v3 then
		v6, v7, v8, v9 = getBorderlessWindowBounds()
		v8 = v8 or 1280
		v9 = v9 or 720
	elseif v2 then
		local v10, v11, v12, v13 = getBorderlessDesktopArea()

		v8 = v12 or 1280
		v9 = v13 or 720
	else
		v8, v9 = PlatformWindow.windowSizeForScale(PlatformWindow.clampWindowScale(ui and ui.menuSettings and ui.menuSettings.windowScale, PlatformWindow.windowUsableArea()))
	end

	local function fn122()
		local v18 = false
		local v19

		if love.window and love.window.getFullscreen then
			v18, v19 = love.window.getFullscreen()
		end

		if v2 ~= (v18 == true) then
			return false
		end

		if v2 and v19 ~= nil and v19 ~= v4 then
			return false
		end

		if not v2 and love.window and love.window.getMode then
			local v20, v21, v22, v23 = pcall(love.window.getMode)

			if not v20 or not v23 or v23.borderless == true ~= v3 then
				return false
			end

			if not v3 then
				return tonumber(v21) == v8 and tonumber(v22) == v9
			end

			if tonumber(v21) ~= tonumber(v8) or tonumber(v22) ~= tonumber(v9) then
				return false
			end
		end

		return true
	end

	if fn122() then
		applyVSyncSetting()

		return true
	end

	if love.window and love.window.setFullscreen and love.window.getMode then
		local v14, v15, v16 = love.window.getMode()

		if v2 or v16.fullscreen == true and v16.borderless == true == v3 then
			WindowModeChangeState.applying = true

			local ok, res = pcall(love.window.setFullscreen, v2, v4)

			WindowModeChangeState.applying = false

			if not ok or res == false then
				return false
			end

			applyVSyncSetting()

			local v17 = fn122()

			if v2 or v17 then
				return v17
			end
		end
	end

	if not love.window or not love.window.setMode then
		return false
	end

	WindowModeChangeState.applying = true

	local ok2, res2 = pcall(love.window.setMode, v8, v9, {
		stencil = false,
		usedpiscale = false,
		highdpi = true,
		resizable = false,
		fullscreen = v2,
		fullscreentype = v4,
		borderless = v3,
		centered = not v3,
		x = v3 and v6 or nil,
		y = v3 and v7 or nil,
		vsync = v5
	})

	WindowModeChangeState.applying = false

	if not ok2 or res2 == false then
		return false
	end

	if PresentationPacer and PresentationPacer.refresh then
		PresentationPacer.refresh()
	end

	return fn122()
end

SuddenDeathAlertBanner = SuddenDeathAlertBanner or {}

function SuddenDeathAlertBanner.start(a1, a2)
	return
end

function SuddenDeathAlertBanner.sandboxTrigger(ui2, battlefield2)
	return
end

function SuddenDeathAlertBanner.update(ui2, a1)
	if not ui2 or not ui2._suddenDeathAlertBanner then
		return
	end

	local suddenDeathAlertBanner = ui2._suddenDeathAlertBanner
	local suddenDeathAlert = ui2.suddenDeathAlert or {}

	ui2.suddenDeathAlertState = ui2.suddenDeathAlertState or {}
	suddenDeathAlertBanner.holdT = (suddenDeathAlertBanner.holdT or 0) + (a1 or 0)

	if suddenDeathAlertBanner.show == true and (suddenDeathAlertBanner.holdT or 0) >= (suddenDeathAlertBanner.holdDur or 2) then
		suddenDeathAlertBanner.show = false
	end

	local spring = suddenDeathAlert.spring or {}
	local v1 = spring.k or 90
	local damping = spring.damping or 12
	local maxVel = spring.maxVel or 2000
	local hiddenY = ui2.infoOverlay and ui2.infoOverlay.hiddenY or suddenDeathAlert.hiddenY ~= nil and suddenDeathAlert.hiddenY or -(ui2.virtual and ui2.virtual.H or 128)
	local visibleY = ui2.infoOverlay and ui2.infoOverlay.visibleY or suddenDeathAlert.visibleY ~= nil and suddenDeathAlert.visibleY or 0
	local v2 = suddenDeathAlertBanner.show == true and visibleY or hiddenY
	local suddenDeathAlertState = ui2.suddenDeathAlertState
	local v3 = suddenDeathAlertState.y or hiddenY
	local v4 = suddenDeathAlertState.v or 0
	local v5 = v4 + ((v2 - v3) * v1 - damping * v4) * (a1 or 0)

	if maxVel and maxVel > 0 then
		if maxVel < v5 then
			v5 = maxVel
		elseif v5 < -maxVel then
			v5 = -maxVel
		end
	end

	local v6 = v3 + v5 * (a1 or 0)

	suddenDeathAlertState.y, suddenDeathAlertState.v = v6, v5
	suddenDeathAlertBanner.active = suddenDeathAlertBanner.show == true or v6 > hiddenY + 0.5

	local snapEps = suddenDeathAlert.snapEps or 0.5

	if suddenDeathAlertBanner.show ~= true and math.abs(v5) < 0.02 and snapEps > math.abs(v6 - hiddenY) then
		ui2._suddenDeathAlertBanner = nil
	end
end

local function fn24(ui2)
	local upgradeRect = Mainmenu and Mainmenu.upgradeRect or nil

	if upgradeRect then
		upgradeTransition.cx = upgradeRect.x + upgradeRect.w / 2
		upgradeTransition.cy = upgradeRect.y + upgradeRect.h / 2
	else
		upgradeTransition.cx = (ui2 and ui2.virtual and ui2.virtual.W or 1280) / 2
		upgradeTransition.cy = (ui2 and ui2.virtual and ui2.virtual.H or 720) / 2
	end

	local v1 = ui2 and ui2.virtual and ui2.virtual.W or 1280
	local v2 = ui2 and ui2.virtual and ui2.virtual.H or 720
	local cx = math.max(upgradeTransition.cx, v1 - upgradeTransition.cx)
	local cy = math.max(upgradeTransition.cy, v2 - upgradeTransition.cy)

	upgradeTransition.maxR = math.sqrt(cx * cx + cy * cy)
end

local s16

beginRunFromMenuSelection = nil
menuPlayTransition = {
	resume = false,
	t = 0,
	stage = 1,
	hold = 0,
	durOut = 0.26,
	durIn = 0.26,
	state = "idle",
	active = false
}

function menuPlayEaseInOutCubic(a1)
	a1 = math.max(0, math.min(1, a1 or 0))

	if a1 < 0.5 then
		return 4 * a1 * a1 * a1
	end

	local v1 = -2 * a1 + 2

	return 1 - v1 * v1 * v1 / 2
end

function menuPlayFadeAlpha()
	if not menuPlayTransition or not menuPlayTransition.active then
		return 0
	end

	local state = menuPlayTransition.state

	if state == "out" then
		local v1 = menuPlayTransition.durOut and menuPlayTransition.durOut > 0 and menuPlayTransition.t / menuPlayTransition.durOut or 1

		return menuPlayEaseInOutCubic(v1)
	elseif state == "black" then
		return 1
	elseif state == "in" then
		local v2 = menuPlayTransition.durIn and menuPlayTransition.durIn > 0 and menuPlayTransition.t / menuPlayTransition.durIn or 1

		return 1 - menuPlayEaseInOutCubic(v2)
	end

	return 0
end

function drawMenuPlayFadeOverlay()
	local v1 = menuPlayFadeAlpha()

	if not v1 or v1 <= 0 then
		return
	end

	local screenW, screenH = love.graphics.getDimensions()

	love.graphics.setShader()
	love.graphics.setColor(0.1803921568627451, 0.13333333333333333, 0.1843137254901961, math.max(0, math.min(1, v1)))
	love.graphics.rectangle("fill", 0, 0, screenW, screenH)
	love.graphics.setColor(1, 1, 1, 1)
end

function drawDisplayModeTransitionOverlay()
	if not displayModeTransition or not displayModeTransition.active then
		return
	end

	if (love.system and love.system.getOS and love.system.getOS() or nil) ~= "OS X" then
		return
	end

	local alpha = displayModeTransition.alpha or 0

	if alpha <= 0 then
		return
	end

	local screenW, screenH = love.graphics.getDimensions()

	love.graphics.setShader()
	love.graphics.setColor(0, 0, 0, math.max(0, math.min(1, alpha)))
	love.graphics.rectangle("fill", 0, 0, screenW, screenH)
	love.graphics.setColor(1, 1, 1, 1)
end

function startMenuPlayTransition(a1, a2, a3)
	if webMenu.menuOnly then
		print("Gameplay is unavailable in the browser menu preview.")
		return false
	end

	if menuPlayTransition.active then
		return
	end

	if ui then
		ui._victorySprite = nil
		ui._defeatSprite = nil
	end

	local v1 = tonumber(a1 or 1) or 1
	local valType = type(a3) == "table" and a3.resume == true
	local valType2 = type(a3) == "table" and a3.endless == true
	local v2 = valType and RunSaveSlots and RunSaveSlots[math.floor(v1)] or nil

	if valType2 then
		v2 = valType and require("src.game.endless").slot(v1) or nil
	end

	local difficulty = tonumber(v2 and v2.difficulty or a2 or 1) or 1

	if isDemoContentLocked(v1, difficulty) then
		return false
	end

	local v3 = math.max(1, math.floor(v1))

	webMenu.selectStageMusic(v3)
	menuPlayTransition.stage = v3
	menuPlayTransition.difficulty = difficulty
	menuPlayTransition.resume = valType and v2 ~= nil
	menuPlayTransition.machine = type(a3) == "table" and a3.machine or nil
	menuPlayTransition.endless = valType2
	CurrentStage = v3
	menuPlayTransition.active = true
	menuPlayTransition.state = "out"
	menuPlayTransition.t = 0

	if phase == "menu" and Mainmenu and Mainmenu.isStageSelectOpen and Mainmenu.isStageSelectOpen() then
		-- block empty
	end
end

function updateMenuPlayTransition(a1)
	if not menuPlayTransition.active then
		return
	end

	menuPlayTransition.t = (menuPlayTransition.t or 0) + (a1 or 0)

	if menuPlayTransition.state == "out" then
		if menuPlayTransition.t >= (menuPlayTransition.durOut or 0) then
			local stage = menuPlayTransition.stage or 1
			local difficulty = menuPlayTransition.difficulty or 1
			local v1 = menuPlayTransition.resume == true

			if beginRunFromMenuSelection then
				beginRunFromMenuSelection(stage, difficulty, v1, menuPlayTransition.machine, menuPlayTransition.endless == true)
			end

			if _G.Render2 and _G.Render2.resetDpsWindow then
				_G.Render2.resetDpsWindow(ui, battlefield)
			end

			phase = "spin"

			if waveTimer then
				waveTimer.dur = fn11()
				waveTimer.t = 0
				waveTimer.state = "countdown"
			end

			if ui then
				ui._suddenDeathAlertBanner = nil
				ui.suddenDeathAlertState = nil
			end

			s16()

			if not v1 and Tutorial and Tutorial.beginForRun then
				Tutorial.beginForRun(stage, difficulty, ui)
			end

			if (menuPlayTransition.hold or 0) > 0 then
				menuPlayTransition.state = "black"
			else
				menuPlayTransition.state = "in"
			end

			menuPlayTransition.t = 0
		end
	elseif menuPlayTransition.state == "black" then
		if menuPlayTransition.t >= (menuPlayTransition.hold or 0) then
			menuPlayTransition.state = "in"
			menuPlayTransition.t = 0
		end
	elseif menuPlayTransition.state == "in" and menuPlayTransition.t >= (menuPlayTransition.durIn or 0) then
		menuPlayTransition.active = false
		menuPlayTransition.state = "idle"
		menuPlayTransition.t = 0
		menuPlayTransition.resume = false
	end
end

prepIdleT = 0
heartbeatT = 0
uiLocked = false
startShake = {
	amp = 1.5,
	dur = 0.2,
	t = 0,
	active = false
}
lastBattleMode = "spin"
tooltip = nil
drag = {
	ox = 0,
	oy = 0,
	active = false
}
spinHitRectDrag = {
	ox = 0,
	oy = 0,
	active = false
}
econ = Constants.economy or {}
coins = fn12()
jungsu = 0
displayJungsu = 0
jungsuAnim = {
	start = 0,
	target = 0,
	active = false,
	t = 0
}
displayCoins = 0
coinAnim = {
	start = 0,
	target = 0,
	active = false,
	t = 0
}
spinsInWave = 0
spinsLeft = 6
paidBought = 0
paidSpinsInWave = 0
spinCost = 100
spinCostStep = 50
lastSpinWasPaid = false
lastSpinWasFirstPaid = false
lastPaidSpinCost = 0
lastPaidSpinCoinsBefore = 0
lastPaidSpinIndex = 0
lastPaidSpinCostIncreaseApplied = 0

local s17
local s18

freeSpinCredits = 0
nudgeSpinDiscountPending = false

local s19
local s20
local s21

local function fn25()
	local id = battlefield and battlefield.wave and tonumber(battlefield.wave.id) or 0

	if battlefield and battlefield.gameOver then
		return math.max(1, id)
	end

	local v1 = battlefield and battlefield.wave and battlefield.wave.active == true

	return math.max(1, v1 and id or id + 1)
end

function __slotCoreAllyCount()
	return #(battlefield and battlefield.rosterSymbols or {})
end

function __slotHasGoldToothFreeSpin()
	if ui and ui._stoneActivated and ui._stoneActivated.active then
		return false
	end

	return require("src.game.cores").gold_tooth.hasPending(fn25(), spinsLeft)
end

function estimateWinPityFutureSpinCount()
	local v1 = math.max(0, math.floor(tonumber(spinsLeft or 0) or 0))

	if v1 <= 0 then
		return 0
	end

	local v2 = spinCost
	local v3 = coins
	local v4 = nudgeSpinDiscountPending
	local v5 = tonumber(spinCost or 0) or 0
	local v6 = math.max(0, tonumber(coins or 0) or 0)
	local v7 = math.max(0, math.floor(tonumber(freeSpinCredits or 0) or 0))
	local v8 = __slotHasGoldToothFreeSpin()
	local v9 = nudgeSpinDiscountPending == true

	if lastSpinWasPaid then
		local costStepReduction = slot and slot._coreSpinMods and tonumber(slot._coreSpinMods.costStepReduction or 0) or 0

		v5 = v5 + math.max(0, (tonumber(spinCostStep or 0) or 0) - costStepReduction)
	end

	local count = 0

	while v1 > 0 do
		if v8 then
			v8 = false
			count, v1 = count + 1, v1 - 1
		elseif v7 > 0 then
			v7 = v7 - 1
			count = count + 1
			v1 = v1 - 1
		else
			spinCost = v5
			coins = v6
			nudgeSpinDiscountPending = v9

			local v10 = math.max(0, tonumber(s21(true) or 0) or 0)

			if v6 < v10 then
				break
			end

			v6 = v6 - v10
			count = count + 1
			v1 = v1 - 1
			v5 = v5 + math.max(0, tonumber(spinCostStep or 0) or 0)
			v9 = false
		end
	end

	spinCost = v2
	coins = v3
	nudgeSpinDiscountPending = v4

	return count
end

local function fn26(a1)
	a1 = math.max(1, math.floor(tonumber(a1 or 1) or 1))

	local v1 = ({
		5,
		10,
		10,
		15,
		15,
		15,
		20,
		20
	})[a1] or 25

	if a1 == 1 and (not Tutorial or not Tutorial.isUnderway or not Tutorial.isUnderway()) then
		v1 = v1 + math.floor(tonumber(fn16()) or 0)
	end

	return math.max(1, v1)
end

local function fn27()
	return fn26((coreSelectionsMade or 0) + 1)
end

function isCoreSelectionCountdownReady()
	if not scrollIntroAnim then
		return false
	end

	return math.max(0, math.floor(tonumber(scrollIntroAnim.spinCountdown) or 0)) <= 0 and scrollIntroAnim.countdownModalPending == true and scrollIntroAnim.countdownModalTriggered ~= true
end

function canOpenCoreSelectionCountdownModal()
	if not isCoreSelectionCountdownReady() then
		return false
	end

	if battlefield and battlefield.awakeningModal then
		return false
	end

	if menuPlayTransition and menuPlayTransition.active then
		return false
	end

	if scrollIntroAnim.slideState ~= "done" or scrollIntroAnim.done ~= true then
		return false
	end

	if slot and slot.spin and slot.spin.active then
		return false
	end

	if slot and slot.result and slot.result.winSeq and slot.result.winSeq.active then
		return false
	end

	if slot and slot._witchTorchPending then
		return false
	end

	if slot and slot._doubleLedgerCascade and slot._doubleLedgerCascade.active then
		return false
	end

	if slot and slot._luckyNail and slot._luckyNail.active then
		return false
	end

	if ui and ui._preSpinSeq and ui._preSpinSeq.active then
		return false
	end

	if battlefield and (battlefield.mode == "battle" or battlefield.gameOver or battlefield.classSelect) then
		return false
	end

	if ui and ui.pauseOverlayState and ui.pauseOverlayState.active then
		return false
	end

	return true
end

local function matchLineSymbols(sA, sB, sC)
	if not sA or not sB or not sC then
		return nil
	end

	if sA == "Blank" or sB == "Blank" or sC == "Blank" then
		return nil
	end

	local v1
	local count = 0

	for i, item in ipairs({
		sA,
		sB,
		sC
	}) do
		if item == "Joker" or item == "J" then
			count = count + 1
		elseif not v1 then
			v1 = item
		elseif item ~= v1 then
			return nil
		end
	end

	if count == 3 then
		return "Joker"
	end

	return v1
end

local function fn28()
	if ui and CoreSelectFlow then
		CoreSelectFlow.clearDeferred(ui)
	end

	if not scrollIntroAnim then
		return
	end

	local target = fn27()
	local coreBonus = scrollIntroAnim.coreBonus

	if type(coreBonus) == "table" then
		if (tonumber(coreBonus.extra) or 0) > 0 then
			coreBonus.extra = coreBonus.extra - 1
			scrollIntroAnim.spinCountdown = 0
			scrollIntroAnim.countupAnim = nil
			scrollIntroAnim.countdownModalPending = true
			scrollIntroAnim.countdownModalTriggered = false

			return
		end

		scrollIntroAnim.coreBonus = nil

		local resume = tonumber(coreBonus.resume)

		if resume and resume >= 1 then
			target = math.min(target, math.floor(resume))
		end
	end

	scrollIntroAnim.spinCountdown = target
	scrollIntroAnim.countupAnim = {
		stamped = false,
		tickT = 0,
		target = target,
		current = target,
		stampT = love.timer.getTime()
	}
	scrollIntroAnim.countdownModalPending = false
	scrollIntroAnim.countdownModalTriggered = false
end

function exportCoreChoiceState()
	local spinCountdown = scrollIntroAnim and tonumber(scrollIntroAnim.spinCountdown)
	local v1 = {
		spinsLeft = spinCountdown and math.max(0, math.floor(spinCountdown)) or nil,
		rerollCost = ui and ui._coreSelectRerollCost or nil
	}
	local coreBonus = scrollIntroAnim and scrollIntroAnim.coreBonus

	if type(coreBonus) == "table" then
		v1.bonus = {
			resume = coreBonus.resume,
			extra = coreBonus.extra
		}
	end

	if v1.spinsLeft ~= 0 or not ui then
		return v1
	end

	local coreSelect = ui._coreSelect

	if not coreSelect or not coreSelect.active or coreSelect.mode == "detail" then
		coreSelect = ui._deferredCoreSelect
	end

	local v2 = coreSelect and coreSelect.mode ~= "detail" and coreSelect.offers

	if not v2 then
		local coreSelectOffersCache = ui._coreSelectOffersCache

		v2 = coreSelectOffersCache and coreSelectOffersCache.order == (coreSelectionsMade or 0) + 1 and coreSelectOffersCache.offers
	end

	if v2 then
		v1.offers = {}

		for i = 1, 3 do
			local v3 = v2[i]

			if not v3 then
				break
			end

			v1.offers[i] = v3.key or v3.id
		end
	end

	return v1
end

function setCoreChoiceState(a1)
	if not scrollIntroAnim then
		return
	end

	a1 = type(a1) == "table" and a1 or {}

	local v1 = fn27()
	local spinsLeft2 = tonumber(a1.spinsLeft)
	local v2

	v2 = spinsLeft2 and math.max(0, math.min(v1, math.floor(spinsLeft2))) or v1
	scrollIntroAnim.spinCountdown = v2
	scrollIntroAnim.countdownModalPending = v2 <= 0
	scrollIntroAnim.countdownModalTriggered = false
	scrollIntroAnim.coreBonus = nil

	if v2 <= 0 and type(a1.bonus) == "table" then
		local resume = tonumber(a1.bonus.resume)
		local extra = tonumber(a1.bonus.extra)

		scrollIntroAnim.coreBonus = {
			resume = resume and resume >= 1 and math.floor(resume) or nil,
			extra = extra and extra >= 1 and math.floor(extra) or nil
		}
	end

	if not ui then
		return
	end

	ui._coreSelectRerollCost = v2 <= 0 and tonumber(a1.rerollCost) or nil
	ui._coreSelectOffersCache = nil

	if v2 > 0 or type(a1.offers) ~= "table" then
		return
	end

	local Cores = require("src.game.cores")
	local offers = {}

	for i = 1, 3 do
		local v3 = a1.offers[i] ~= nil and Cores.getById(a1.offers[i]) or nil

		if not v3 then
			break
		end

		offers[i] = v3
	end

	if offers[1] then
		ui._coreSelectOffersCache = {
			waveId = battlefield and battlefield.wave and battlefield.wave.id or 0,
			order = (coreSelectionsMade or 0) + 1,
			offers = offers
		}
	end
end

function __slotGrantBonusCoreChoice()
	if not scrollIntroAnim then
		return false
	end

	local spinCountdown = math.max(0, math.floor(tonumber(scrollIntroAnim.spinCountdown) or 0))
	local valType = type(scrollIntroAnim.coreBonus) == "table" and scrollIntroAnim.coreBonus or {}

	if spinCountdown <= 0 then
		valType.extra = (tonumber(valType.extra) or 0) + 1
	else
		valType.resume = spinCountdown
		scrollIntroAnim.spinCountdown = 0
		scrollIntroAnim.countupAnim = nil
		scrollIntroAnim.countdownModalPending = true
		scrollIntroAnim.countdownModalTriggered = false

		if ui then
			ui._coreSelectRerollCost = nil
			ui._coreSelectOffersCache = nil
		end
	end

	scrollIntroAnim.coreBonus = valType

	return true
end

function __slotEndlessDoorReward(a1)
	if type(a1) ~= "table" then
		return false
	end

	local Endless = require("src.game.endless")
	local reward = a1.reward
	local depth = tonumber(a1.depth) or 1

	if reward == "fate" and Endless.finishFateCards(ui, a1) < 1 then
		reward = "essence"
	end

	if reward == "gold" then
		local v1 = Endless.doorGold(depth)

		coins = math.max(0, (coins or 0) + v1)

		if ui then
			ui.coinsBalanceTarget = coins
		end

		addCoinPopup(v1)
	elseif reward == "essence" then
		local v2 = Endless.doorEssence(depth)

		jungsu = (jungsu or 0) + v2

		if ui then
			ui.jungsuBalanceTarget = jungsu
		end

		addJungsuPopup(v2)

		if Quest and Quest.onEssenceChange then
			Quest.onEssenceChange(jungsu)
		end
	elseif reward == "core" then
		for i = 1, Endless.doorPicks(depth) do
			__slotGrantBonusCoreChoice()
		end
	end

	return true
end

function skipPendingCoreSelection()
	if not ui then
		return false
	end

	if not CoreSelectFlow or not CoreSelectFlow.skipPending or not CoreSelectFlow.skipPending(ui) then
		return false
	end

	coreSelectionsMade = (coreSelectionsMade or 0) + 1
	ui._coreSelectRerollCost = nil
	ui._coreSelectOffersCache = nil

	if ui._coreMsg then
		ui._coreMsg.phase = "leave"
		ui._coreMsg.startT = love.timer.getTime()
	end

	fn28()

	return true
end

coinPopups = {}
jungsuPopups = {}
hpPopups = {}

function clearSessionNumberEffects()
	coinPopups = {}
	jungsuPopups = {}
	hpPopups = {}
	displayCoins = coins or 0
	displayJungsu = jungsu or 0

	if coinAnim then
		coinAnim.t = 0
		coinAnim.start = displayCoins
		coinAnim.target = displayCoins
		coinAnim.active = false
	end

	if jungsuAnim then
		jungsuAnim.t = 0
		jungsuAnim.accum = 0
		jungsuAnim.start = displayJungsu
		jungsuAnim.target = displayJungsu
		jungsuAnim.active = false
	end

	if ui then
		ui._coinPopupsActive = false
		ui._goldPopups = coinPopups
		ui._jungsuPopups = jungsuPopups
		ui._hpPopups = hpPopups
		ui.goldBalance = displayCoins
		ui.jungsuBalance = displayJungsu
		ui.jungsuBalanceTarget = jungsu or 0
	end
end

spinBtnPressed = false
spinShake = {
	amp = 0,
	x = 0,
	y = 0,
	t = 0
}
slotSway = {
	x = 0,
	ampPx = 0,
	period = 8,
	t = 0
}
spinPressShake = {
	dur = 0.18,
	t = 0,
	freq = 8,
	ampPx = 3,
	y = 0,
	active = false
}
spinGoldDenyFX = {
	dur = 0.34,
	t = 0,
	x = 0,
	freq = 19,
	ampPx = 3,
	active = false
}
spinStickAnim = {
	playing = false,
	frame = 1,
	speed = 0.05,
	t = 0
}
rollingSoundMode = rollingSoundMode or "normal"

function playRollingSound(a1)
	if ui and ui.pauseOverlayState and ui.pauseOverlayState.active then
		return
	end

	if a1 == "greedyTail" or slot and slot.spin and slot.spin.fastRolling then
		rollingSoundMode = "greedyTail"
	end

	local audio = loadedAssets and loadedAssets.audio
	local v1 = rollingSoundMode == "greedyTail"
	local rolling = audio and (v1 and audio.rollingFast or audio.rolling)
	local rollingFast = audio and (v1 and audio.rolling or audio.rollingFast)

	if rollingFast and rollingFast.isPlaying and rollingFast:isPlaying() then
		rollingFast:stop()
	end

	if rolling then
		if rolling.setLooping then
			rolling:setLooping(true)
		end

		if rolling.setPitch then
			rolling:setPitch(v1 and 1 or 0.85)
		end

		if not rolling:isPlaying() then
			rolling:play()
		end
	end
end

function stopRollingSound()
	local audio = loadedAssets and loadedAssets.audio

	if audio then
		local v1 = {
			audio.rolling,
			audio.rollingFast
		}

		for i, item in ipairs(v1) do
			if item and item.isPlaying and item:isPlaying() then
				item:stop()
			end
		end
	end

	rollingSoundMode = "normal"
end

function playCopycapSound()
	if ui and ui.pauseOverlayState and ui.pauseOverlayState.active then
		return
	end

	local copycap = loadedAssets and loadedAssets.audio and loadedAssets.audio.copycap

	if not copycap then
		return
	end

	if copycap.setLooping then
		copycap:setLooping(false)
	end

	if copycap.setPitch then
		copycap:setPitch(1)
	end

	if copycap.isPlaying and copycap:isPlaying() then
		copycap:stop()
	end

	if copycap.seek then
		copycap:seek(0)
	end

	copycap:play()
end

function playStampSound()
	if ui and ui.pauseOverlayState and ui.pauseOverlayState.active then
		return
	end

	local stamp = loadedAssets and loadedAssets.audio and loadedAssets.audio.stamp

	if not stamp then
		return
	end

	if stamp.setLooping then
		stamp:setLooping(false)
	end

	if stamp.setPitch then
		stamp:setPitch(1)
	end

	if stamp.isPlaying and stamp:isPlaying() then
		stamp:stop()
	end

	if stamp.seek then
		stamp:seek(0)
	end

	stamp:play()
end

function playStoneSlotModSound()
	if ui and ui.pauseOverlayState and ui.pauseOverlayState.active then
		return
	end

	local stoneActivated = ui and ui._stoneActivated
	local audio = loadedAssets and loadedAssets.audio
	local stoneLoopSoundKey = require("src.game.stone").loopSoundKey(stoneActivated and stoneActivated.active and stoneActivated.stoneKey)
	local stoneSlotMod = audio and (stoneLoopSoundKey and audio[stoneLoopSoundKey] or audio.stoneSlotMod)

	if stoneSlotMod and StoneSlotModSoundState then
		local source = StoneSlotModSoundState.source

		if source and source ~= stoneSlotMod and source.isPlaying and source:isPlaying() then
			source:stop()
		end

		StoneSlotModSoundState.source = stoneSlotMod
	end

	if stoneSlotMod then
		if stoneSlotMod.setLooping then
			stoneSlotMod:setLooping(true)
		end

		if not stoneSlotMod:isPlaying() then
			stoneSlotMod:play()
			stoneSlotMod:setVolume(0)

			if StoneSlotModSoundState then
				StoneSlotModSoundState.volume = 0
			end
		end

		if StoneSlotModSoundState then
			StoneSlotModSoundState.target = 1
		end
	end
end

function stopStoneSlotModSound()
	if StoneSlotModSoundState then
		StoneSlotModSoundState.target = 0
	end
end

function stopSlotMachineSounds()
	stopRollingSound()
	stopStoneSlotModSound()

	local audio = loadedAssets and loadedAssets.audio

	if audio then
		local v1 = {
			audio.rollingFast,
			audio.reelStop,
			audio.greedyTailStop,
			audio.leverSound,
			audio.copycap,
			audio.stamp
		}

		for i, item in ipairs(v1) do
			if item and item.isPlaying and item:isPlaying() then
				item:stop()
			end
		end
	end
end

function stopHolyRaySound()
	local holyRay = loadedAssets and loadedAssets.audio and loadedAssets.audio.holyRay

	if holyRay and holyRay.isPlaying and holyRay:isPlaying() then
		holyRay:stop()
	end

	if battlefield and battlefield._holyRayFade then
		battlefield._holyRayFade = nil
	end
end

function playUnitEnteringSound()
	if ui and ui.pauseOverlayState and ui.pauseOverlayState.active then
		return
	end

	if battlefield and battlefield.mode ~= "spin" then
		return
	end

	local unitEntering = loadedAssets and loadedAssets.audio and loadedAssets.audio.unitEntering

	if unitEntering then
		local sfxVolume = ui and ui.menuSettings and ui.menuSettings.sfxVolume or 1
		local unitEntering2 = loadedAssets and loadedAssets.audioBaseGain and loadedAssets.audioBaseGain.unitEntering or 1

		if unitEntering.setVolume then
			unitEntering:setVolume(sfxVolume * unitEntering2)
		end

		if unitEntering.isPlaying and unitEntering:isPlaying() then
			unitEntering:stop()
		end

		unitEntering:play()
	end
end

function playWoodDropSound()
	local woodDrop = loadedAssets and loadedAssets.audio and loadedAssets.audio.woodDrop

	if woodDrop then
		local sfxVolume = ui and ui.menuSettings and ui.menuSettings.sfxVolume or 1
		local woodDrop2 = loadedAssets and loadedAssets.audioBaseGain and loadedAssets.audioBaseGain.woodDrop or 1

		if woodDrop.setVolume then
			woodDrop:setVolume(sfxVolume * woodDrop2)
		end

		if woodDrop.setPitch then
			woodDrop:setPitch(1)
		end

		if woodDrop.isPlaying and woodDrop:isPlaying() then
			woodDrop:stop()
		end

		woodDrop:play()
	end
end

function scheduleSfx(a1, a2)
	if not ui then
		return
	end

	ui._sfxTimers = ui._sfxTimers or {}

	table.insert(ui._sfxTimers, {
		t = a1 or 0,
		fn = a2
	})
end

function playButtonHoverSound()
	if Controller and Controller.muteHover and Controller.muteHover() then
		return
	end

	local buttonHover = loadedAssets and loadedAssets.audio and loadedAssets.audio.buttonHover

	if buttonHover then
		local sfxVolume = ui and ui.menuSettings and ui.menuSettings.sfxVolume or 1

		if buttonHover.setVolume then
			buttonHover:setVolume(sfxVolume * 1.6)
		end

		if buttonHover.isPlaying and buttonHover:isPlaying() then
			buttonHover:stop()
		end

		buttonHover:play()
	end
end

function playButtonClickSound()
	local buttonClick = loadedAssets and loadedAssets.audio and loadedAssets.audio.buttonClick

	if buttonClick then
		local sfxVolume = ui and ui.menuSettings and ui.menuSettings.sfxVolume or 1

		if buttonClick.setVolume then
			buttonClick:setVolume(sfxVolume * 1.6)
		end

		if buttonClick.isPlaying and buttonClick:isPlaying() then
			buttonClick:stop()
		end

		buttonClick:play()
	end
end

function playWoodDropSoundDelayed(a1)
	scheduleSfx(a1 or 0.2, playWoodDropSound)
end

function playWoodUpSound()
	local woodDropUp = loadedAssets and loadedAssets.audio and loadedAssets.audio.woodDropUp

	if woodDropUp then
		local sfxVolume = ui and ui.menuSettings and ui.menuSettings.sfxVolume or 1
		local woodDropUp2 = loadedAssets and loadedAssets.audioBaseGain and loadedAssets.audioBaseGain.woodDropUp or 1

		if woodDropUp.setVolume then
			woodDropUp:setVolume(sfxVolume * woodDropUp2)
		end

		if woodDropUp.setPitch then
			woodDropUp:setPitch(0.75)
		end

		if woodDropUp.isPlaying and woodDropUp:isPlaying() then
			woodDropUp:stop()
		end

		woodDropUp:play()
	end
end

function triggerSlotDropSound()
	if slotBgAnim and slotBgAnim._dropSfxPlayed then
		return
	end

	if slotBgAnim then
		slotBgAnim._playDropSfx = playWoodDropSound
		slotBgAnim._dropSfxPlayed = false
		slotBgAnim._dropSfxPending = true
		slotBgAnim._dropSfxT = 0
		slotBgAnim._dropSfxDelay = 2.8
	end
end

nudgeBtnAnims = {
	{
		t = 0,
		dur = 0.3,
		active = false
	},
	{
		t = 0,
		dur = 0.3,
		active = false
	},
	{
		t = 0,
		dur = 0.3,
		active = false
	}
}
slotBgSquash = {
	sx = 1,
	sy = 1,
	t = 0,
	dur = 0.4,
	active = false
}
slotBgJitter = {
	dur = 0.22,
	t = 0,
	x = 0,
	freq = 16,
	axis = "xy",
	ampPx = 2,
	y = 0,
	active = false
}
screenLineShake = {
	dur = 0.16,
	t = 0,
	x = 0,
	freq = 22,
	axis = "xy",
	ampPx = 1.2,
	y = 0,
	active = false
}
copycapHitStop = {
	t = 0,
	dur = 0.055,
	active = false
}

local s22 = {
	speedHz = 2.2,
	t = 0,
	maxAlpha = 0.65,
	enabled = true,
	minAlpha = 0.2,
	active = false
}
local s23 = {
	t = 0,
	dur = 0.46,
	grade = "normal",
	active = false,
	color = {
		1,
		1,
		1
	}
}

local function fn29(a1)
	if a1 == "advanced" then
		return {
			0.5,
			1,
			0.5
		}
	end

	if a1 == "special" then
		return {
			0.9411764705882353,
			0.30980392156862746,
			0.8470588235294118
		}
	end

	if a1 == "rare" then
		return {
			0.3,
			0.7,
			1
		}
	end

	if a1 == "legendary" then
		return {
			1,
			0.76,
			0.16
		}
	end

	if a1 == "prism" then
		return {
			1,
			0.95,
			1
		}
	end

	return nil
end

local function fn30(a1)
	local v1 = fn29(a1)

	if not v1 then
		return
	end

	local v2 = 0.46

	if a1 == "prism" then
		v2 = 2.2
	elseif a1 == "legendary" then
		v2 = 1.8
	elseif a1 == "rare" or a1 == "special" then
		v2 = 1.55
	elseif a1 == "advanced" then
		v2 = 1.1
	end

	s23.active = true
	s23.t = 0
	s23.dur = v2
	s23.grade = a1
	s23.color = v1
end

local function fn31(a1, a2)
	a1 = math.max(0, math.min(1, a1 or 0))

	local v1 = a2 == "prism" and 0.14 or 0.16
	local v2 = 0.4

	if a2 == "rare" or a2 == "special" then
		v2 = 0.46
	elseif a2 == "legendary" or a2 == "prism" then
		v2 = 0.5
	end

	local v3 = 0

	if a1 < v1 then
		local v4 = a1 / v1

		v3 = v4 * v4 * (3 - 2 * v4)
	elseif a1 < v2 then
		v3 = 1
	else
		local v5 = (a1 - v2) / (1 - v2)

		v3 = 1 - v5 * v5 * (3 - 2 * v5)
	end

	local v6 = 0.35

	if a2 == "prism" then
		v6 = 0.45
	elseif a2 == "legendary" then
		v6 = 0.38
	elseif a2 == "rare" or a2 == "special" then
		v6 = 0.32
	elseif a2 == "advanced" then
		v6 = 0.2
	end

	return v6 * v3
end

local s24 = {
	state = "idle",
	y = 0,
	t = 0,
	dropDur = slotBgAnim and slotBgAnim.dropDur or 0.85,
	bounceDur = slotBgAnim and slotBgAnim.bounceDur or 0.24,
	settleY = slotBgAnim and slotBgAnim.settleY or -6
}
local s25 = {
	dur = 0.22,
	t = 0,
	jx = 0,
	freq = 20,
	ampPx = 2,
	active = false
}
local s26 = {
	dur = 0.34,
	alpha = 0,
	t = 0,
	intensity = 0,
	active = false
}
local s27 = 0
local s28 = 0
local s29 = {
	dur = 0.35,
	t = 0,
	seenBanner = false,
	sustainUntilBannerEnd = false,
	pulseT = 0,
	fadeIn = 0.25,
	scaleTo = 1,
	scaleFrom = 0.1,
	active = false
}
local s30 = {
	spins = 0,
	won = false,
	active = true
}
local s31
local s32
local s33
local s34
local s35

stageIntroBanner = {
	stage = 1,
	state = "idle",
	t = 0,
	maxH = 64,
	durExit = 0.35,
	durHold = 1.5,
	durEnter = 0.35,
	difficulty = 1,
	active = false
}

local function fn32(a1)
	return 1 - math.pow(1 - a1, 3)
end

local function fn33(a1)
	return a1 * a1 * a1
end

function triggerStageIntroBanner(a1, a2)
	stageIntroBanner.active = true
	stageIntroBanner.state = "enter"
	stageIntroBanner.t = 0
	stageIntroBanner.stage = a1 or battlefield and battlefield.stage or 1
	stageIntroBanner.difficulty = a2 or battlefield and battlefield.difficulty or 1
end

function s16()
	if not ui or not ui.virtual then
		return
	end

	if monsterHeadAnim then
		monsterHeadAnim.mode = "idle"
		monsterHeadAnim.t = 0
	end

	s28 = 0

	if s29 then
		s29.active = false
		s29.t = 0
		s29.pulseT = 0
		s29.sustainUntilBannerEnd = false
		s29.seenBanner = false
	end

	if slotBgAnim then
		slotBgAnim.y = -ui.virtual.H
		slotBgAnim.t = 0
		slotBgAnim.state = "drop"
		slotBgAnim._dropSfxPlayed = nil

		triggerSlotDropSound()
	end

	if coreBgAnim then
		coreBgAnim.y = ui.virtual.H
		coreBgAnim.t = 0
		coreBgAnim.state = "wait"
	end

	if coreNumAnim then
		coreNumAnim.x = -ui.virtual.W
		coreNumAnim.t = 0
		coreNumAnim.state = "wait"
	end

	if s24 then
		s24.y = -ui.virtual.H
		s24.t = 0
		s24.state = "wait"
	end

	if scrollIntroAnim then
		scrollIntroAnim.active = false
		scrollIntroAnim.t = 0
		scrollIntroAnim.frame = 0
		scrollIntroAnim.done = false
		scrollIntroAnim.slideState = "wait"
		scrollIntroAnim.slideY = -50
		scrollIntroAnim.slideT = 0
	end

	ui.slot = ui.slot or {}
	ui.slot.bgAnimX = 0
	ui.slot.bgAnimY = slotBgAnim and slotBgAnim.y or 0

	if phase == "spin" then
		local stage = battlefield and battlefield.stage or 1
		local difficulty = battlefield and battlefield.difficulty or 1

		triggerStageIntroBanner(stage, difficulty)
	end
end

local function fn34(a1)
	a1 = a1 or {}

	if not ui then
		return false
	end

	if ui._coreSelect and ui._coreSelect.active then
		return true
	end

	if a1.force ~= true and not canOpenCoreSelectionCountdownModal() then
		return false
	end

	local okCores, Cores = pcall(require, "src.game.cores")

	if not okCores or not Cores or not Cores.offer then
		return false
	end

	local id = battlefield and battlefield.wave and battlefield.wave.id or 0
	local v1 = (coreSelectionsMade or 0) + 1
	local coreSelectOffersCache = ui._coreSelectOffersCache
	local offers

	if not coreSelectOffersCache or coreSelectOffersCache.waveId ~= id or coreSelectOffersCache.order ~= v1 or not coreSelectOffersCache.offers or not not Cores.anyOwned(coreSelectOffersCache.offers) then
		local v2 = Cores.offer(3, v1, hasFirstCoreUncommonGuarantee(), {
			MercContract = fn13() > 0
		})

		offers = {
			v2[1],
			v2[2],
			v2[3]
		}
		ui._coreSelectOffersCache = {
			waveId = id,
			order = v1,
			offers = offers
		}
	else
		offers = coreSelectOffersCache.offers
	end

	local v3 = false

	for i = 1, 3 do
		if offers[i] then
			v3 = true

			break
		end
	end

	if not v3 then
		return false
	end

	local coreSelectRerollCost = math.max(1, math.floor(tonumber(ui._coreSelectRerollCost ~= nil and ui._coreSelectRerollCost or 1) or 1))
	local v4 = (coreFreeRerollsRemaining or 0) > 0 and coreSelectRerollCost > 0

	ui._coreSelect = {
		active = true,
		startT = love.timer.getTime(),
		offers = offers,
		fromCountdown = a1.fromCountdown == true,
		rerollCost = v4 and 0 or coreSelectRerollCost,
		_paidRerollCost = coreSelectRerollCost,
		_usesUpgradeFreeReroll = v4
	}

	if RuntimeDiagnostics and RuntimeDiagnostics.note then
		local v5 = {}

		for j = 1, #offers do
			v5[j] = tostring(type(offers[j]) == "table" and (offers[j].key or offers[j].id) or offers[j])
		end

		RuntimeDiagnostics.note("core offer " .. table.concat(v5, " "))
	end

	stopRollingSound()

	spinBtnPressed = false

	if ui._coreMsg and ui._coreMsg.typeStartT and ui._coreMsg.phase == "hold" then
		ui._coreSelect.typeElapsed = love.timer.getTime() - ui._coreMsg.typeStartT
	end

	if a1.fromCountdown == true and scrollIntroAnim then
		scrollIntroAnim.countdownModalPending = false
		scrollIntroAnim.countdownModalTriggered = true
	end

	return true
end

function canResumeDeferredCoreSelect()
	if not ui or not ui._deferredCoreSelect then
		return false
	end

	if ui._coreSelect and ui._coreSelect.active then
		return false
	end

	if slot and slot.spin and slot.spin.active then
		return false
	end

	if slot and slot.result and slot.result.winSeq and slot.result.winSeq.active then
		return false
	end

	if slot and slot._witchTorchPending then
		return false
	end

	if slot and slot._doubleLedgerCascade and slot._doubleLedgerCascade.active then
		return false
	end

	if slot and slot._luckyNail and slot._luckyNail.active then
		return false
	end

	if ui._preSpinSeq and ui._preSpinSeq.active then
		return false
	end

	if ui._shopMode or ui._stoneMode then
		return false
	end

	if ui._stoneActivated and ui._stoneActivated.active then
		return false
	end

	if ui._promotionSelect and ui._promotionSelect.active then
		return false
	end

	if ui.pauseOverlayState and ui.pauseOverlayState.active then
		return false
	end

	if battlefield then
		if battlefield.mode == "battle" or battlefield.gameOver or battlefield.classSelect then
			return false
		end

		if battlefield.imprintModal and battlefield.imprintModal.active then
			return false
		end
	end

	return true
end

function resumeDeferredCoreSelect()
	local deferredCoreSelect = ui and ui._deferredCoreSelect

	if deferredCoreSelect and require("src.game.cores").anyOwned(deferredCoreSelect.offers) and canResumeDeferredCoreSelect() then
		CoreSelectFlow.clearDeferred(ui)

		ui._coreSelectOffersCache = nil

		return fn34({
			force = true,
			fromCountdown = true
		})
	end

	if not canResumeDeferredCoreSelect() then
		return false
	end

	return CoreSelectFlow.resume(ui, love.timer.getTime())
end

local function fn35(grid)
	if require("src.game.stone").blocksAssists(slot, ui) then
		return nil
	end

	if not slot or not grid then
		return nil
	end

	local v1, symbol = slot:evaluateGrid(grid)
	local v2 = {
		checked = true,
		won = v1 and #v1 > 0,
		winningLines = v1 or {},
		symbol = symbol
	}
	local v3 = {}
	local okCores, Cores = pcall(require, "src.game.cores")
	local v4 = {
		deferAnimation = true,
		grid = grid,
		waveId = fn25(),
		allyCount = __slotCoreAllyCount(),
		isPaidSpin = lastSpinWasPaid == true,
		isFirstSpin = (spinsInWave or 0) == 0,
		isFirstPaidSpin = lastSpinWasPaid == true and lastSpinWasFirstPaid == true,
		spinIndexInWave = (spinsInWave or 0) + 1,
		paidSpinIndex = lastPaidSpinIndex,
		forceJokerCell = slot._coreSpinMods and slot._coreSpinMods.forceJokerCell,
		forceJokerCells = slot._coreSpinMods and slot._coreSpinMods.forceJokerCells,
		forceCells = slot._coreSpinMods and slot._coreSpinMods.forceCells,
		jokerChance = slot._coreSpinMods and slot._coreSpinMods.jokerChance,
		goldenCell = slot._coreSpinMods and slot._coreSpinMods.goldenCell,
		goldenMaxGrade = slot._coreSpinMods and slot._coreSpinMods.goldenMaxGrade,
		rewardMul = slot and slot._coreSpinMods and slot._coreSpinMods.rewardMul or 1
	}
	local v5
	local v6 = v2 and v2.won ~= true and okCores and Cores and Cores.isGreedyTailPending and Cores.isGreedyTailPending(v4) == true

	if not v6 and not v2.won and okCores and Cores then
		if Cores.applyPostEvaluate then
			local v7 = Cores.applyPostEvaluate(v2, v4)

			if type(v7) == "table" then
				v5 = v7
				v3._deferredCorePostEvaluatePlan = v7
			elseif v7 == true then
				v3._preRevealCoreOutcomeChanged = true

				if slot._hiddenLuckSpinContext then
					slot._hiddenLuckSpinContext.automaticCoreOutcome = true
				end
			end
		end

		if not v5 and not v2.won and Cores.prepareFinalOutcome then
			Cores.prepareFinalOutcome(v2, v4)
		end
	end

	local hiddenLuckSpinContext = slot._hiddenLuckSpinContext

	if not v6 and not v5 and not v2.won and not v2._coreAutoReroll and hiddenLuckSpinContext and hiddenLuckSpinContext.eligible then
		local v8 = Hidden.tryCorrection({
			context = hiddenLuckSpinContext,
			grid = grid,
			lines = slot:getWinningLinesDefinition(),
			evaluate = function(a1)
				return slot:evaluateGrid(a1)
			end,
			protectedCells = slot:getProtectedSpinCells(),
			random = function()
				return love.math.random()
			end
		})

		if v8 then
			v3.wasHiddenLuckCorrection = true
			v3.hiddenLuckLineKind = v8.lineKind
		end
	end

	v3._coreFinalOutcomePrepared = v2._coreFinalOutcomePrepared
	v3._coreAutoReroll = v2._coreAutoReroll
	v3._twistedBellRerolled = v2._twistedBellRerolled

	return v3
end

local function fn36(respinPhase)
	stopRollingSound()

	local v1 = tonumber(respinPhase or 0) >= 2

	if triggerLineHitFX then
		triggerLineHitFX(3, {
			squash = {
				durMul = 0.72,
				ampMul = v1 and 1.55 or 1.3
			},
			jitter = {
				axis = "xy",
				durMul = 0.7,
				freqMul = 1.25,
				ampMul = v1 and 1.85 or 1.5
			},
			screenShake = {
				axis = "xy",
				durMul = 0.72,
				freqMul = 1.15,
				ampMul = v1 and 1.35 or 1.05
			}
		})
	end
end

local function fn37(a1)
	if require("src.game.stone").isSpin(a1) then
		return
	end

	local okCores, Cores = pcall(require, "src.game.cores")

	if not okCores or not Cores or not Cores.applyPostEvaluate or not slot then
		return
	end

	local v1 = {
		deferAnimation = true,
		grid = slot.grid,
		waveId = fn25(),
		allyCount = __slotCoreAllyCount(),
		isPaidSpin = lastSpinWasPaid == true,
		isFirstSpin = (spinsInWave or 0) == 0,
		isFirstPaidSpin = lastSpinWasPaid == true and lastSpinWasFirstPaid == true,
		spinIndexInWave = (spinsInWave or 0) + 1,
		paidSpinIndex = lastPaidSpinIndex,
		forceJokerCell = slot._coreSpinMods and slot._coreSpinMods.forceJokerCell,
		forceJokerCells = slot._coreSpinMods and slot._coreSpinMods.forceJokerCells,
		forceCells = slot._coreSpinMods and slot._coreSpinMods.forceCells,
		jokerChance = slot._coreSpinMods and slot._coreSpinMods.jokerChance,
		goldenCell = slot._coreSpinMods and slot._coreSpinMods.goldenCell,
		goldenMaxGrade = slot._coreSpinMods and slot._coreSpinMods.goldenMaxGrade,
		rewardMul = slot and slot._coreSpinMods and slot._coreSpinMods.rewardMul or 1
	}
	local deferredCorePostEvaluatePlan = a1 and a1._deferredCorePostEvaluatePlan or nil

	if a1 then
		a1._deferredCorePostEvaluatePlan = nil
	end

	local v2 = a1 and a1._allowCorePostEvaluateChain == true

	if a1 then
		a1._allowCorePostEvaluateChain = nil
	end

	local completedCoreRespinKey = a1 and a1._completedCoreRespinKey or nil
	local completedCoreRespinPhase = a1 and a1._completedCoreRespinPhase or nil

	if a1 then
		a1._completedCoreRespinKey = nil
		a1._completedCoreRespinPhase = nil
	end

	v1.isPlayerSpin = completedCoreRespinKey == nil

	local v3 = a1 and a1._corePostEvaluateComplete == true and not v2
	local v4 = deferredCorePostEvaluatePlan

	if not v4 and completedCoreRespinKey == "GreedyTail" and tonumber(completedCoreRespinPhase or 0) == 1 and a1 and a1.won ~= true and Cores.prepareGreedyTailRetry then
		v4 = Cores.prepareGreedyTailRetry(a1, v1, completedCoreRespinPhase)
	end

	if not v4 and not v3 then
		v4 = Cores.applyPostEvaluate(a1, v1)
	end

	if type(v4) == "table" and v4.key == "Copycap" and Cores.refreshCopycapPlan then
		local v5 = Cores.refreshCopycapPlan(v4, slot.grid, v1.waveId)

		if v5 then
			v4 = v5
		else
			v4 = Cores.applyPostEvaluate(a1, v1)
		end
	end

	if type(v4) == "table" and v4.key == "MagicLamp" and slot.startMagicLampShift then
		stopRollingSound()

		if slot:startMagicLampShift(v4) then
			if __slotMagicLampBegin then
				__slotMagicLampBegin(v4)
			end

			return true
		end

		Cores.magic_lamp.cancel(v4)

		return false
	elseif type(v4) == "table" and v4.key == "LuckyNail" and v4.candidates and slot.beginLuckyNailAuto then
		local function fn122()
			stopRollingSound()

			if slot:beginLuckyNailAuto(v4.candidates) then
				playRollingSound()
			end
		end

		if v4.inst and ui then
			local preSpin = ui.coreEquipped and ui.coreEquipped.preSpin or {}

			ui._preSpinSeq = {
				i = 1,
				t = 0,
				pendingPaid = false,
				phase = "init",
				active = true,
				queue = {
					v4.inst
				},
				moveSec = preSpin.moveSec or 0.25,
				holdSec = preSpin.holdSec or 0.3,
				returnSec = preSpin.returnSec or 0.25,
				shake = preSpin.shake or {
					pixelStep = 1,
					ampPx = 2,
					quantize = true,
					freqHz = 9
				},
				onComplete = fn122
			}

			return true
		end

		fn122()

		return true
	elseif type(v4) == "table" and v4.reels and slot.startMultiReelRespin then
		local v6 = v4.key == "GreedyTail"
		local respinPhase = tonumber(v4.respinPhase or 0) or 0

		local function fn123()
			local v8 = {
				vmax = 20,
				stopAt = 0.34,
				settleTime = 0.18,
				decelTime = 0.22,
				accelTime = 0.1
			}

			if v6 then
				v8.hardStop = true
				v8.stopAt = 0.72
				v8.vmax = 30
				v8.accelTime = 0.06
				v8.decelTime = 0.01
				v8.settleTime = 0.11
				v8.impactDur = 0.28
				v8.impactAmp = respinPhase >= 2 and 0.46 or 0.38
				v8.sparkWhileSpinning = true
				v8.sparkPhase = respinPhase
				v8.sparkCount = 2
				v8.sparkIntensity = respinPhase >= 2 and 1.22 or 1.1
				v8.sparkColor = {
					1,
					0.48,
					0.025
				}
				v8.stopSfx = loadedAssets and loadedAssets.audio and loadedAssets.audio.greedyTailStop
				v8.stopSfxPitch = 1
				v8.stopSfxVolumeMul = 1.3

				function v8.onImpact()
					fn36(respinPhase)
				end
			end

			slot:startMultiReelRespin(v4.reels, {
				delay = v6 and respinPhase >= 2 and 0.1 or 0,
				timing = v8,
				twistedBellReroll = v4.key == "TwistedBell",
				newWinsOnly = v4.newWinsOnly == true,
				allowPostEvaluateChain = v4.allowPostEvaluateChain == true,
				coreKey = v4.key,
				coreRespinPhase = v4.respinPhase
			})
			playRollingSound(v6 and "greedyTail" or nil)
		end

		local inst = v4.inst

		if v6 and not v4.skipCoreAnimation then
			stopRollingSound()
		end

		if inst and ui and not v4.skipCoreAnimation then
			local preSpin2 = ui.coreEquipped and ui.coreEquipped.preSpin or {}

			ui._preSpinSeq = {
				i = 1,
				t = 0,
				pendingPaid = false,
				phase = "init",
				active = true,
				queue = {
					inst
				},
				moveSec = preSpin2.moveSec or 0.25,
				holdSec = preSpin2.holdSec or 0.3,
				returnSec = preSpin2.returnSec or 0.25,
				shake = preSpin2.shake or {
					pixelStep = 1,
					ampPx = 2,
					quantize = true,
					freqHz = 9
				},
				middleReelAnchor = v6,
				onComplete = fn123
			}

			return true
		end

		fn123()

		return true
	elseif type(v4) == "table" and v4.col and v4.newSymbol and v4.key == "Copycap" and slot.startCellIconMorph then
		slot:prepareCopycapMorph(tonumber(v4.row or 2) or 2, tonumber(v4.col) or 2, v4.newSymbol, {
			settleDelay = 0.22,
			slamDur = 0.18,
			windupDur = 0.34,
			cycleInterval = 0.045,
			duration = 0.18,
			impactDur = 0.22,
			onStart = function()
				stopRollingSound()
				playCopycapSound()
			end,
			recheck = function(a2)
				if Cores.isCopycapPlanValid(v4, a2) then
					return v4.row or 2, v4.col, v4.newSymbol
				end

				local v8 = Cores.refreshCopycapPlan(v4, a2, v1.waveId)

				if not v8 then
					return nil
				end

				v4 = v8

				return v8.row or 2, v8.col, v8.newSymbol
			end
		})

		local function fn124()
			if (not slot._copycapPending or not slot._copycapPending.nudged) and Cores.isCopycapPlanValid and not Cores.isCopycapPlanValid(v4, slot.grid) then
				slot._copycapPending = nil

				if Cores.cancelCopycapPlan then
					Cores.cancelCopycapPlan(v4, v1.waveId)
				end

				fn37(a1)

				return
			end

			slot:releaseCopycapMorph()
		end

		local inst2 = v4.inst

		if inst2 and ui then
			local preSpin3 = ui.coreEquipped and ui.coreEquipped.preSpin or {}

			ui._preSpinSeq = {
				i = 1,
				t = 0,
				pendingPaid = false,
				phase = "init",
				active = true,
				queue = {
					inst2
				},
				moveSec = preSpin3.moveSec or 0.25,
				holdSec = preSpin3.holdSec or 0.3,
				returnSec = preSpin3.returnSec or 0.25,
				shake = preSpin3.shake or {
					pixelStep = 1,
					ampPx = 2,
					quantize = true,
					freqHz = 9
				},
				onComplete = fn124
			}

			return true
		end

		fn124()

		return true
	elseif type(v4) == "table" and v4.col and v4.newSymbol and slot.startSingleReelRespin then
		local col = tonumber(v4.col) or 2
		local v7 = {}

		for i = 1, 3 do
			v7[i] = slot.grid and slot.grid[i] and slot.grid[i][col]
		end

		v7[tonumber(v4.row or 2) or 2] = v4.newSymbol

		local function fn125()
			slot:startSingleReelRespin(col, v7, {
				delay = 0,
				timing = {
					vmax = 20,
					stopAt = 0.34,
					settleTime = 0.18,
					decelTime = 0.22,
					accelTime = 0.1
				}
			})
			playRollingSound()
		end

		local inst3 = v4.inst

		if inst3 and ui then
			local preSpin4 = ui.coreEquipped and ui.coreEquipped.preSpin or {}

			ui._preSpinSeq = {
				i = 1,
				t = 0,
				pendingPaid = false,
				phase = "init",
				active = true,
				queue = {
					inst3
				},
				moveSec = preSpin4.moveSec or 0.25,
				holdSec = preSpin4.holdSec or 0.3,
				returnSec = preSpin4.returnSec or 0.25,
				shake = preSpin4.shake or {
					pixelStep = 1,
					ampPx = 2,
					quantize = true,
					freqHz = 9
				},
				onComplete = fn125
			}

			return true
		end

		fn125()

		return true
	elseif v4 == true then
		slot.previousWinningLines = a1 and a1.winningLines or nil

		return true
	end

	if a1 and a1.checked and not a1.won and Cores.prepareFinalOutcome and Cores.prepareFinalOutcome(a1, v1) then
		return false
	end

	if v3 and a1 and a1.won and Cores.applyWinPostEvaluate then
		Cores.applyWinPostEvaluate(a1, v1)
	end

	return false
end

local function fn38(sym, a1, a2)
	if not battlefield or not battlefield.spawn then
		return
	end

	local v1 = math.max(0, tonumber(a1 or 0) or 0)

	if v1 <= 0 then
		return
	end

	Hidden.recordPermanentUnits(v1)

	local v3 = a2

	if sym == "Joker" or sym == "J" then
		local v4 = {}

		for k, v2 in pairs(a2 or {}) do
			v4[k] = v2
		end

		v4.grade = "special"
		v4.gradeChance = 1
		v4.rankOverride = 1
		v4.needsClassSelect = false
		v4.specialJackpot5th = false
		v4.gradeUpgradeSteps = nil
		v4.gradeUpgradeMax = nil
		v4.goldenLeverUpgrade = false

		playUnitEnteringSound()
		battlefield:spawn("Joker", v1, v4)

		return
	end

	if v3 and v3.ordinaryGradeRoll == true then
		playUnitEnteringSound()
		battlefield:spawn(sym, v1, v3)

		return
	end

	if v3 and v3.grade then
		if v3.grade == "prism" and v3.specialJackpot5th ~= true then
			v3.specialJackpot5th = true
		end

		playUnitEnteringSound()
		battlefield:spawn(sym, v1, v3)

		return
	end

	if v3 and v3.specialJackpot5th == true then
		playUnitEnteringSound()
		battlefield:spawn(sym, v1, v3)

		return
	end

	local v5 = 0

	if slot and slot._coreSpinMods and tonumber(slot._coreSpinMods.prismConvertChance or 0) then
		v5 = math.max(0, math.min(1, slot._coreSpinMods.prismConvertChance or 0))
	end

	if v5 <= 0 then
		playUnitEnteringSound()
		battlefield:spawn(sym, v1, v3)

		return
	end

	local count = 0
	local count2 = 0

	for i = 1, v1 do
		if v5 > love.math.random() then
			count = count + 1
		else
			count2 = count2 + 1
		end
	end

	local function fn122(a3)
		if not a3 then
			return nil
		end

		local v9 = {}

		for k2, v8 in pairs(a3) do
			v9[k2] = v8
		end

		return v9
	end

	if count2 > 0 then
		playUnitEnteringSound()
		battlefield:spawn(sym, count2, v3)
	end

	if count > 0 then
		local v6 = fn122(v3) or {}

		v6.specialJackpot5th = true

		playUnitEnteringSound()
		battlefield:spawn(sym, count, v6)

		if slot and slot._coreSpinMods and not slot._coreSpinMods._stellarPulseUsed then
			local okCores, Cores = pcall(require, "src.game.cores")

			if okCores and Cores and Cores.getActive then
				local v7 = Cores.getRuntimeActive and Cores.getRuntimeActive(fn25()) or {}
				local now = love.timer.getTime and love.timer.getTime() or 0

				for j, item in ipairs(v7) do
					if item and item.key == "StellarBlessing" then
						item._uiTrigger = true
						item._uiPulseT0 = now
						item._uiPulseDur = 0.6
					end
				end
			end

			slot._coreSpinMods._stellarPulseUsed = true
		end
	end
end

function spawnWinningLineUnits(a1, a2, sym, a3, a4)
	local v1 = math.max(0, math.floor(tonumber(a3 or 0) or 0))

	if v1 <= 0 then
		return
	end

	local v5 = {}

	for k, v2 in pairs(a4 or {}) do
		v5[k] = v2
	end

	a4 = v5

	if a1 and a1.stonePack and require("src.game.stone").spawnPackLine(a1, sym, v1, a4, fn38, a2) then
		return
	end

	local v6 = a4
	local coresGoldenLeverClaim = require("src.game.cores").goldenLeverClaim(a1, a2, slot)

	if coresGoldenLeverClaim then
		v6 = {}

		for k2, v3 in pairs(a4) do
			v6[k2] = v3
		end

		v6.gradeUpgradeSteps = 1
		v6.gradeUpgradeMax = coresGoldenLeverClaim
		v6.goldenLeverUpgrade = true
	end

	if require("src.game.cores").joker_grin.claim(a1, a2, sym, slot and slot.grid, fn25 and fn25() or 0, a4) then
		local v7 = {}

		for k3, v4 in pairs(v6) do
			v7[k3] = v4
		end

		v7.jokerGrin = true

		fn38(sym, 1, v7)

		if v1 > 1 then
			fn38(sym, v1 - 1, v6)
		end

		return
	end

	fn38(sym, v1, v6)
end

local s36 = 2.5

local function fn39()
	if fn19() then
		return false
	end

	local waveTimer2 = battlefield and battlefield.waveTimer

	if not waveTimer2 or not waveTimer2.dur or waveTimer2.dur <= 0 then
		return false
	end

	if waveTimer2.state == "fading" then
		return true
	end

	return (waveTimer2.dur or 0) - (waveTimer2.t or 0) <= s36
end

local s37 = 0

local function fn40(a1)
	a1 = math.max(0, math.floor(a1 or 0))

	local v1 = math.floor(a1 / 3600)
	local v2 = math.floor(a1 % 3600 / 60)
	local v3 = a1 % 60

	local function fn122(a2)
		return a2 < 10 and "0" .. tostring(a2) or tostring(a2)
	end

	return fn122(v1) .. ":" .. fn122(v2) .. ":" .. fn122(v3)
end

function s21(a1)
	if not a1 and __slotHasGoldToothFreeSpin() then
		return 0
	end

	local v1 = math.max(0, tonumber(spinCost or 0) or 0)
	local total2 = 0
	local okCores, Cores = pcall(require, "src.game.cores")

	if okCores and Cores and Cores.getSpinPriceDiscount then
		local v2 = fn25()

		total2 = total2 + math.max(0, tonumber(Cores.getSpinPriceDiscount(v2, {
			coins = coins,
			coreCapacity = ui and ui.coreCountDisplay and ui.coreCountDisplay.max or 8,
			nextSpinIndex = (spinsInWave or 0) + 1,
			nextPaidSpinIndex = (paidSpinsInWave or 0) + 1
		}) or 0) or 0)
	end

	if total2 > 0 then
		v1 = math.floor(v1 * (1 - total2))

		if v1 < 0 then
			v1 = 0
		end
	end

	local okCores2, Cores2 = pcall(require, "src.game.cores")

	if okCores2 and Cores2 and Cores2.getSpinPriceFlatReduction then
		local v3 = fn25()
		local v4 = math.max(0, tonumber(Cores2.getSpinPriceFlatReduction(v3, {
			coins = coins,
			pendingPaidFailure = s17 ~= nil
		}) or 0) or 0)

		v1 = math.max(0, v1 - v4)
	end

	if nudgeSpinDiscountPending then
		v1 = math.max(0, v1 - 50)
	end

	if (spinsLeft or 0) == 1 and Upgrade and Upgrade.getLastSpinDiscount then
		v1 = math.max(0, v1 - (Upgrade.getLastSpinDiscount() or 0))
	end

	if total2 > 0 then
		local v5 = v1

		if v5 < 0 then
			v5 = 0
		end

		return v5
	end

	return v1
end

local function fn41()
	local okCores, Cores = pcall(require, "src.game.cores")

	if not okCores or not Cores or not Cores.getX2ExtraCost then
		return 0
	end

	return math.max(0, tonumber(Cores.getX2ExtraCost(fn25()) or 0) or 0)
end

local function fn42()
	local v1 = (freeSpinCredits or 0) > 0 and 0 or s21()

	return math.max(0, v1 + fn41())
end

function __slotShopDiscountFor(a1)
	local v1 = tonumber(a1)

	if v1 and v1 > 1 and Upgrade and Upgrade.getShopDiscountEnabled and Upgrade.getShopDiscountEnabled() and battlefield and not battlefield._shopDiscountUsed then
		return v1 - 1, true
	end

	return a1, false
end

local function fn43(itemOffer, a1)
	if not itemOffer then
		return nil
	end

	local v1 = (a1 and a1.level or 0) + 1

	if type(itemOffer.prices) == "table" then
		return __slotShopDiscountFor(itemOffer.prices[v1] or itemOffer.prices[#itemOffer.prices] or itemOffer.price)
	end

	return __slotShopDiscountFor(itemOffer.price)
end

local function fn44(a1)
	if not a1 then
		return 0
	end

	local level = math.max(1, math.floor(tonumber(a1.level or 1) or 1))

	if type(a1.prices) == "table" then
		local total2 = 0

		for i = 1, level do
			total2 = total2 + (a1.prices[i] or a1.prices[#a1.prices] or a1.price or 0)
		end

		return total2
	end

	return (a1.price or 0) * level
end

local function fn45(a1)
	if uiLocked then
		return false
	end

	if ui and ui._coreSelect and ui._coreSelect.active then
		return false
	end

	if scrollIntroAnim and scrollIntroAnim.countdownModalPending == true then
		return false
	end

	if ui and ui.slot and ui.slot.crookedFangSwap and ui.slot.crookedFangSwap.active then
		return false
	end

	if ui and ui.slot and ui.slot.tricksterCubeTurn and ui.slot.tricksterCubeTurn.active then
		return false
	end

	if Tutorial and (Tutorial.isPending and Tutorial.isPending() or Tutorial.isActive and Tutorial.isActive()) then
		return false
	end

	if Tutorial and Tutorial.isRunning and Tutorial.isRunning() and (not Tutorial.canSpin or not Tutorial.canSpin()) then
		return false
	end

	if slotBgAnim and slotBgAnim.state ~= "done" then
		return false
	end

	local stoneActivated = ui and ui._stoneActivated
	local phase2 = stoneActivated and stoneActivated.active and (stoneActivated.phase == "fadein" or stoneActivated.phase == "active") or false

	if stoneActivated and stoneActivated.active and (not phase2 or a1 == "core-reroll") then
		return false
	end

	if not phase2 and s22 and s22.active and ui and ui.slotBlink and ui.slotBlink.lockSpin ~= false then
		return false
	end

	if ui and ui._preSpinSeq and ui._preSpinSeq.active then
		return false
	end

	if slot and slot.result and slot.result.winSeq and slot.result.winSeq.active then
		return false
	end

	if slot and slot._witchTorchPending then
		return false
	end

	if slot and slot._doubleLedgerCascade and slot._doubleLedgerCascade.active then
		return false
	end

	if slot and slot._luckyNail and slot._luckyNail.active then
		return false
	end

	if battlefield.mode == "battle" or battlefield.gameOver then
		return false
	end

	if slot.spin.active then
		return false
	end

	if slot.isNudging and slot:isNudging() then
		return false
	end

	if not phase2 and (spinsLeft or 0) <= 0 then
		return false
	end

	local v1 = (freeSpinCredits or 0) > 0
	local v2 = not phase2 and a1 ~= "core-reroll" and require("src.game.cores").gold_tooth.hasPending(fn25(), spinsLeft)
	local v3 = not phase2 and fn41() or 0
	local v4 = (phase2 or v1 or v2) and 0 or s21(true)

	if coins < v4 + v3 then
		spinGoldDenyFX.active = true
		spinGoldDenyFX.t = 0
		spinGoldDenyFX.x = 0

		return false
	end

	if not phase2 and not s18 and s8 then
		s8()
	end

	prepIdleT = 0

	if __slotTakeRunCheckpoint then
		__slotTakeRunCheckpoint()
	end

	local v5 = false

	if phase2 or v1 or v2 then
		if v2 then
			require("src.game.cores").gold_tooth.consume(fn25(), spinsLeft)
		else
			freeSpinCredits = math.max(0, (freeSpinCredits or 0) - 1)
		end

		local v6 = true

		lastSpinWasPaid = false
		lastSpinWasFirstPaid = false
		lastPaidSpinCost = 0
		lastPaidSpinCoinsBefore = 0
		lastPaidSpinIndex = 0
		lastPaidSpinCostIncreaseApplied = 0
	else
		local v7 = s21(true)

		lastPaidSpinCoinsBefore = coins
		coins = coins - v7

		if v7 > 0 then
			addCoinPopup(-v7)
		end

		require("src.game.run_report").note("pay", "spin", v7)

		lastSpinWasPaid = true
		lastSpinWasFirstPaid = (paidSpinsInWave or 0) == 0
		paidSpinsInWave = (paidSpinsInWave or 0) + 1
		lastPaidSpinCost = v7
		lastPaidSpinIndex = paidSpinsInWave
		lastPaidSpinCostIncreaseApplied = 0
		nudgeSpinDiscountPending = false
	end

	if v3 > 0 then
		coins = coins - v3

		addCoinPopup(-v3)
		require("src.game.run_report").note("pay", "x2", v3)

		local okCores, Cores = pcall(require, "src.game.cores")

		if okCores and Cores and Cores.markX2BetPaid then
			Cores.markX2BetPaid(fn25(), v3)
		end
	end

	if not phase2 then
		spinsLeft = math.max(0, (spinsLeft or 0) - 1)
	end

	slot._wave1GuaranteeArmed = false

	if not phase2 and battlefield and battlefield._comebackGuaranteedSpinPending then
		slot.forceWinOnce = true
		battlefield._comebackGuaranteedSpinPending = false
	end

	if not phase2 and s30.active and s30.spins + 1 == 3 and not s30.won then
		slot.forceWinOnce = true

		local id = battlefield and battlefield.wave and tonumber(battlefield.wave.id) or 0
		local v8 = battlefield and battlefield.wave and battlefield.wave.active == true and id or id + 1

		slot._wave1GuaranteeArmed = v8 == 1
	end

	if phase2 then
		require("src.game.stone").armSpin(slot, stoneActivated, fn25())
	end

	local spinPressFX = ui and ui.slot and ui.slot.spinPressFX or {}
	local emulateLineIndex = tonumber(spinPressFX.emulateLineIndex or 3) or 3
	local v9 = {
		squash = {
			ampMul = spinPressFX.squash and spinPressFX.squash.ampMul or 1,
			durMul = spinPressFX.squash and spinPressFX.squash.durMul or 1
		},
		jitter = {
			ampMul = spinPressFX.jitter and spinPressFX.jitter.ampMul or 1,
			durMul = spinPressFX.jitter and spinPressFX.jitter.durMul or 1,
			freqMul = spinPressFX.jitter and spinPressFX.jitter.freqMul or 1,
			axis = spinPressFX.jitter and spinPressFX.jitter.axis
		},
		screenShake = {
			ampMul = spinPressFX.screenShake and spinPressFX.screenShake.ampMul or 1,
			durMul = spinPressFX.screenShake and spinPressFX.screenShake.durMul or 1,
			freqMul = spinPressFX.screenShake and spinPressFX.screenShake.freqMul or 1,
			axis = spinPressFX.screenShake and spinPressFX.screenShake.axis
		}
	}

	triggerLineHitFX(emulateLineIndex, v9)

	local okCores2, Cores2 = pcall(require, "src.game.cores")

	if not phase2 and okCores2 and Cores2 and Cores2.prepareSpin then
		local v10 = {
			waveId = fn25(),
			isPaidSpin = lastSpinWasPaid == true,
			isFirstSpin = (spinsInWave or 0) == 0,
			isFirstPaidSpin = lastSpinWasPaid == true and lastSpinWasFirstPaid == true,
			spinIndexInWave = (spinsInWave or 0) + 1,
			isAutomaticCoreRepeat = a1 == "core-reroll",
			isStoneSpin = phase2,
			isGoldToothFreeSpin = v2,
			paidSpinIndex = lastPaidSpinIndex,
			paidCost = lastPaidSpinCost,
			spinCostStep = spinCostStep,
			coinsBeforeSpin = lastPaidSpinCoinsBefore,
			unitGradeProbabilities = stoneActivated and stoneActivated._origProbs or Constants and Constants.unitGrades and Constants.unitGrades.probabilities
		}

		slot._coreSpinMods = Cores2.prepareSpin(v10)

		if slot._coreSpinMods and (slot._coreSpinMods.rewardMul or 1) > 1 and ui and ui._manualCoreTargetingKey == "X2" then
			ui._manualCoreTargetingKey = nil
		end

		if ui and ui.slot then
			ui.slot.banStampSymbol = slot._coreSpinMods and slot._coreSpinMods.bannedSymbol or nil
		end

		if slot and slot._coreSpinMods and tonumber(slot._coreSpinMods.forceExactWinningLines or 0) and (slot._coreSpinMods.forceExactWinningLines or 0) > 0 then
			slot.sandboxNextWinLines = math.max(0, math.min(5, math.floor(slot._coreSpinMods.forceExactWinningLines)))
		end

		if slot and slot._coreSpinMods and slot._coreSpinMods.forceWinOnce == true then
			slot.forceWinOnce = true
		end

		local preSpin = ui and ui.coreEquipped and ui.coreEquipped.preSpin

		if preSpin and preSpin.enabled ~= false then
			local v11 = Cores2.getRuntimeActive and Cores2.getRuntimeActive(fn25()) or {}
			local seen = {}

			if preSpin.exclude and type(preSpin.exclude) == "table" then
				for i, item in ipairs(preSpin.exclude) do
					seen[item] = true
				end
			end

			seen.JokerSeed = true
			seen.Wildcard = true
			seen.OldCrown = true

			local list = {}

			for j, item2 in ipairs(v11 or {}) do
				if item2 and item2._uiActiveThisSpin and not seen[item2.key] then
					table.insert(list, item2)
				end
			end

			if #list > 0 then
				ui._preSpinSeq = {
					i = 1,
					t = 0,
					phase = "init",
					active = true,
					queue = list,
					moveSec = preSpin.moveSec or 0.22,
					holdSec = preSpin.holdSec or 0.28,
					returnSec = preSpin.returnSec or 0.2,
					shake = preSpin.shake or {
						pixelStep = 1,
						ampPx = 2,
						quantize = true,
						freqHz = 9
					},
					pendingPaid = lastSpinWasPaid == true
				}
			end
		end
	end

	if not phase2 and Tutorial and Tutorial.canSpin and Tutorial.canSpin() then
		local v12 = Tutorial.getGuidedSpinKind and Tutorial.getGuidedSpinKind() or "archer"

		slot._coreSpinMods = slot._coreSpinMods or {}

		if v12 == "mage_spear" then
			slot._coreSpinMods.forceCells = {
				{
					col = 1,
					row = 1,
					symbol = "S"
				},
				{
					col = 2,
					row = 1,
					symbol = "W"
				},
				{
					col = 3,
					row = 1,
					symbol = "A"
				},
				{
					col = 1,
					row = 2,
					symbol = "M"
				},
				{
					col = 2,
					row = 2,
					symbol = "S"
				},
				{
					col = 3,
					row = 2,
					symbol = "W"
				},
				{
					col = 1,
					row = 3,
					symbol = "A"
				},
				{
					col = 2,
					row = 3,
					symbol = "M"
				},
				{
					col = 3,
					row = 3,
					symbol = "S"
				}
			}
			slot.stopTimes = {
				1.45,
				1.9,
				2.35
			}
		elseif v12 == "nudge_setup" then
			slot._coreSpinMods.forceCells = {
				{
					col = 1,
					row = 1,
					symbol = "S"
				},
				{
					col = 2,
					row = 1,
					symbol = "W"
				},
				{
					col = 3,
					row = 1,
					symbol = "A"
				},
				{
					col = 1,
					row = 2,
					symbol = "W"
				},
				{
					col = 2,
					row = 2,
					symbol = "A"
				},
				{
					col = 3,
					row = 2,
					symbol = "W"
				},
				{
					col = 1,
					row = 3,
					symbol = "S"
				},
				{
					col = 2,
					row = 3,
					symbol = "M"
				},
				{
					col = 3,
					row = 3,
					symbol = "M"
				}
			}
			slot.stopTimes = {
				1.25,
				1.65,
				2.05
			}
		elseif v12 == "core_no_win" then
			slot._coreSpinMods.forceCells = {
				{
					col = 1,
					row = 1,
					symbol = "W"
				},
				{
					col = 2,
					row = 1,
					symbol = "S"
				},
				{
					col = 3,
					row = 1,
					symbol = "A"
				},
				{
					col = 1,
					row = 2,
					symbol = "S"
				},
				{
					col = 2,
					row = 2,
					symbol = "A"
				},
				{
					col = 3,
					row = 2,
					symbol = "W"
				},
				{
					col = 1,
					row = 3,
					symbol = "W"
				},
				{
					col = 2,
					row = 3,
					symbol = "M"
				},
				{
					col = 3,
					row = 3,
					symbol = "S"
				}
			}
			slot.stopTimes = {
				1.45,
				1.9,
				2.35
			}
		elseif v12 == "post_core_archer" then
			slot._coreSpinMods.forceCells = {
				{
					col = 1,
					row = 1,
					symbol = "W"
				},
				{
					col = 2,
					row = 1,
					symbol = "S"
				},
				{
					col = 3,
					row = 1,
					symbol = "W"
				},
				{
					col = 1,
					row = 2,
					symbol = "A"
				},
				{
					col = 2,
					row = 2,
					symbol = "A"
				},
				{
					col = 3,
					row = 2,
					symbol = "A"
				},
				{
					col = 1,
					row = 3,
					symbol = "S"
				},
				{
					col = 2,
					row = 3,
					symbol = "W"
				},
				{
					col = 3,
					row = 3,
					symbol = "S"
				}
			}
			slot.stopTimes = {
				1.45,
				1.9,
				2.35
			}
		elseif v12 == "post_core_spears" then
			slot._coreSpinMods.forceCells = {
				{
					col = 1,
					row = 1,
					symbol = "S"
				},
				{
					col = 2,
					row = 1,
					symbol = "A"
				},
				{
					col = 3,
					row = 1,
					symbol = "S"
				},
				{
					col = 1,
					row = 2,
					symbol = "S"
				},
				{
					col = 2,
					row = 2,
					symbol = "W"
				},
				{
					col = 3,
					row = 2,
					symbol = "S"
				},
				{
					col = 1,
					row = 3,
					symbol = "S"
				},
				{
					col = 2,
					row = 3,
					symbol = "A"
				},
				{
					col = 3,
					row = 3,
					symbol = "S"
				}
			}
			slot.stopTimes = {
				1.45,
				1.9,
				2.35
			}
		elseif v12 == "warrior" then
			slot._coreSpinMods.forceCells = {
				{
					col = 1,
					row = 1,
					symbol = "A"
				},
				{
					col = 2,
					row = 1,
					symbol = "W"
				},
				{
					col = 3,
					row = 1,
					symbol = "S"
				},
				{
					col = 1,
					row = 2,
					symbol = "S"
				},
				{
					col = 2,
					row = 2,
					symbol = "W"
				},
				{
					col = 3,
					row = 2,
					symbol = "A"
				},
				{
					col = 1,
					row = 3,
					symbol = "A"
				},
				{
					col = 2,
					row = 3,
					symbol = "W"
				},
				{
					col = 3,
					row = 3,
					symbol = "S"
				}
			}
			slot.stopTimes = {
				1.45,
				1.9,
				2.35
			}
		else
			slot._coreSpinMods.forceCells = {
				{
					col = 1,
					row = 1,
					symbol = "W"
				},
				{
					col = 2,
					row = 1,
					symbol = "S"
				},
				{
					col = 3,
					row = 1,
					symbol = "W"
				},
				{
					col = 1,
					row = 2,
					symbol = "A"
				},
				{
					col = 2,
					row = 2,
					symbol = "A"
				},
				{
					col = 3,
					row = 2,
					symbol = "A"
				},
				{
					col = 1,
					row = 3,
					symbol = "S"
				},
				{
					col = 2,
					row = 3,
					symbol = "W"
				},
				{
					col = 3,
					row = 3,
					symbol = "S"
				}
			}
			slot.stopTimes = {
				1.85,
				2.55,
				3.25
			}
		end

		slot._tutorialSpin = v12
	end

	local id2 = battlefield and battlefield.wave and tonumber(battlefield.wave.id) or 0
	local v13 = battlefield and battlefield.wave and battlefield.wave.active == true
	local waveId = math.max(1, v13 and id2 or id2 + 1)

	slot._winPityTrackWaveId = waveId >= 4 and not phase2 and waveId or nil

	local v14 = slot.forceWinOnce == true or type(slot.sandboxNextWinLines) == "number" or slot._tutorialSpin ~= nil or slot._coreSpinMods and (slot._coreSpinMods.forceWinOnce == true or (slot._coreSpinMods.forceExactWinningLines or 0) > 0)

	if WinPity and WinPity.shouldForceSpin and WinPity.shouldForceSpin({
		waveId = waveId,
		futureSpins = estimateWinPityFutureSpinCount(),
		excluded = phase2 or slot._tutorialSpin ~= nil,
		alreadyForced = v14
	}) then
		slot.forceWinOnce = true
		slot._winPityForcedThisSpin = true
	else
		slot._winPityForcedThisSpin = nil
	end

	if s18 then
		slot._hiddenLuckSpinContext = s18.hiddenContext
		slot._hiddenLuckSpinContext.automaticCoreOutcome = true
	elseif lastSpinWasPaid == true then
		local v15 = slot.forceWinOnce == true or type(slot.sandboxNextWinLines) == "number" or slot._tutorialSpin ~= nil
		local v16 = waveId >= 2 and not phase2 and not v15

		slot._hiddenLuckSpinContext = Hidden.beginPaidSpin(v16, waveId, require("src.game.endless").isActive(battlefield))
		slot._hiddenLuckSpinContext.wave1GuaranteeArmed = slot._wave1GuaranteeArmed == true
		slot._hiddenLuckSpinContext.specialGuaranteed = v15
		slot._hiddenLuckSpinContext.automaticCoreOutcome = slot._coreSpinMods and (slot._coreSpinMods.forceWinOnce == true or (slot._coreSpinMods.forceExactWinningLines or 0) > 0) or false
	else
		slot._hiddenLuckSpinContext = nil
	end

	if not phase2 and scrollIntroAnim and not scrollIntroAnim.countdownModalTriggered then
		local spinCountdown = math.max(0, (scrollIntroAnim.spinCountdown or 0) - 1)

		scrollIntroAnim.spinCountdown = spinCountdown
		scrollIntroAnim.squashT = love.timer.getTime()

		if spinCountdown <= (ui and ui.scrollIntroAnim and ui.scrollIntroAnim.label and ui.scrollIntroAnim.label.urgentThreshold or 2) and spinCountdown > 0 then
			scrollIntroAnim.pulseStartT = love.timer.getTime()
		end

		if spinCountdown <= 0 then
			scrollIntroAnim.countdownModalPending = true

			if battlefield then
				battlefield.absorbMode = false
			end

			if drag and drag.active then
				if battlefield and battlefield.setRosterHeld and drag.ref then
					battlefield:setRosterHeld(drag.ref, false)
				end

				drag.active = false
				drag.ref = nil
			end

			if ui and ui.tooltip then
				ui.tooltip._heldRef = nil
				ui.tooltip._predActive = false
				ui.tooltip._predSrcSym = nil
				ui.tooltip._predTarget = nil
			end
		end
	end

	slot._questAutomaticSpin = a1 == "core-reroll" or phase2

	if ui and ui.jackpotBannerState then
		ui.jackpotBannerState.active = false
		ui.jackpotBannerState.t = 0
	end

	if not ui or not ui._preSpinSeq or not ui._preSpinSeq.active then
		if Tutorial and Tutorial.onSpinStarted then
			Tutorial.onSpinStarted()
		end

		slot:startSpin()

		if slot and slot._tutorialSpin then
			slot.stopTimes = nil
		end

		playRollingSound()

		if not phase2 and Quest and Quest.onSpinUsed then
			Quest.onSpinUsed(1, slot and (slot._questAutomaticSpin == true or (slot.result and slot.result.stonePack) ~= nil))
		end

		if lastSpinWasPaid then
			local costStepReduction = slot and slot._coreSpinMods and tonumber(slot._coreSpinMods.costStepReduction or 0) or 0
			local v17 = math.max(0, (spinCostStep or 0) - costStepReduction)

			lastPaidSpinCostIncreaseApplied = v17
			spinCost = spinCost + v17
		end
	end

	return true
end

local M = {
	alphaBoundsCache = {},
	settingsLanguageOptionFonts = {},
	slotLeftBackgroundAlphaBounds = {
		w = 31,
		h = 22,
		y = 68,
		x = 27
	},
	banStampBaseSymbols = {
		H = true,
		W = true,
		M = true,
		A = true,
		S = true,
		D = true
	}
}

function M.getGodRayShader()
	if M._godRayShader then
		return M._godRayShader
	end

	local v1 = "    extern number time;\n    extern vec4 rayColor;\n    extern number density; // Number of rays\n    extern number speed;   // Rotation speed\n    extern number pixelSize; // Pixelation factor\n\n    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n        // Pixelate coordinates for that blocky feel\n        vec2 p_tc = floor(tc * pixelSize) / pixelSize;\n\n        // Adjust UV to squash vertically and SCALE UP (making the effect smaller)\n        vec2 uv = (p_tc - 0.5) * 2.5;\n        uv.y *= 2.0; // Squash vertically\n\n        // Convert to polar\n        float angle = atan(uv.y, uv.x);\n        float dist = length(uv);\n\n        // Rotation\n        float rotAngle = angle + time * speed;\n\n        // Sharp stepped rays\n        float rayValue = sin(rotAngle * density);\n        float ray = step(0.2, rayValue);\n\n        // Radial fade (adjusted for the smaller size)\n        float fade = 1.0 - smoothstep(0.0, 0.8, dist);\n\n        // ADDITIVE BLENDING SIMULATION: Boost the output color significantly\n        // This ensures it glows and stays bright even against dark backgrounds\n        vec4 finalColor = rayColor * ray * fade * 2.0;\n        finalColor.a = rayColor.a * ray * fade;\n\n        return finalColor;\n    }\n  "

	M._godRayShader = love.graphics.newShader(v1)

	return M._godRayShader
end

function M.getBtnHoverOutlineShader()
	if M._btnHoverOutlineShader then
		return M._btnHoverOutlineShader
	end

	local v1 = "    extern vec2 texelStep;      // texture coord offset equal to 1 screen pixel\n    extern vec4 outlineColor;   // RGBA\n    extern float threshold;     // alpha threshold\n    extern float radiusPx;      // 1 = 1px, 2 = 2px\n    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc){\n      float a0 = Texel(tex, tc).a;\n      if (a0 <= threshold){\n        vec2 s = texelStep;\n        float a1 = Texel(tex, tc + vec2( s.x, 0.0)).a;\n        float a2 = Texel(tex, tc + vec2(-s.x, 0.0)).a;\n        float a3 = Texel(tex, tc + vec2(0.0,  s.y)).a;\n        float a4 = Texel(tex, tc + vec2(0.0, -s.y)).a;\n        float a5 = Texel(tex, tc + vec2( s.x,  s.y)).a;\n        float a6 = Texel(tex, tc + vec2(-s.x, -s.y)).a;\n        float a7 = Texel(tex, tc + vec2( s.x, -s.y)).a;\n        float a8 = Texel(tex, tc + vec2(-s.x,  s.y)).a;\n        float neighbor = max(max(max(a1,a2),max(a3,a4)), max(max(a5,a6),max(a7,a8)));\n        // Optional 2px radius: sample at 2*step\n        if (radiusPx > 1.5){\n          vec2 t = s * 2.0;\n          float b1 = Texel(tex, tc + vec2( t.x, 0.0)).a;\n          float b2 = Texel(tex, tc + vec2(-t.x, 0.0)).a;\n          float b3 = Texel(tex, tc + vec2(0.0,  t.y)).a;\n          float b4 = Texel(tex, tc + vec2(0.0, -t.y)).a;\n          float b5 = Texel(tex, tc + vec2( t.x,  t.y)).a;\n          float b6 = Texel(tex, tc + vec2(-t.x, -t.y)).a;\n          float b7 = Texel(tex, tc + vec2( t.x, -t.y)).a;\n          float b8 = Texel(tex, tc + vec2(-t.x,  t.y)).a;\n          float neighbor2 = max(max(max(b1,b2),max(b3,b4)), max(max(b5,b6),max(b7,b8)));\n          neighbor = max(neighbor, neighbor2);\n          // The cells between those rays (1-2 and 2-1 away): without them the\n          // ring had a hole every other cell along a slanted edge.\n          float k1 = Texel(tex, tc + vec2( s.x,  t.y)).a;\n          float k2 = Texel(tex, tc + vec2(-s.x,  t.y)).a;\n          float k3 = Texel(tex, tc + vec2( s.x, -t.y)).a;\n          float k4 = Texel(tex, tc + vec2(-s.x, -t.y)).a;\n          float k5 = Texel(tex, tc + vec2( t.x,  s.y)).a;\n          float k6 = Texel(tex, tc + vec2(-t.x,  s.y)).a;\n          float k7 = Texel(tex, tc + vec2( t.x, -s.y)).a;\n          float k8 = Texel(tex, tc + vec2(-t.x, -s.y)).a;\n          neighbor = max(neighbor, max(max(max(k1,k2),max(k3,k4)), max(max(k5,k6),max(k7,k8))));\n        }\n        if (neighbor > threshold){ return outlineColor; }\n      }\n      return vec4(0.0);\n    }\n  "

	M._btnHoverOutlineShader = love.graphics.newShader(v1)

	return M._btnHoverOutlineShader
end

function M.getImageOutlineShader()
	if M._imgOutlineShader then
		return M._imgOutlineShader
	end

	local v1 = "    extern vec2 texelStep;      // texture coord offset equal to 1 screen pixel\n    extern vec4 outlineColor;   // RGBA\n    extern float threshold;     // alpha threshold\n    extern float radiusPx;      // outline radius in px (1=1px)\n    // Every texel within the radius counts (a filled square round each\n    // pixel): testing eight rays left a hole every other cell wherever an\n    // edge ran at a slant. Explicit samples, no loops (older NVIDIA GL\n    // compilers folded the loop version to a constant).\n    #define A(dx, dy) Texel(tex, tc + vec2(s.x * (dx), s.y * (dy))).a\n    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc){\n      float a0 = Texel(tex, tc).a;\n      if (a0 <= threshold){\n        vec2 s = texelStep;\n        float n = max(max(max(A( 1.0, 0.0), A(-1.0, 0.0)), max(A(0.0,  1.0), A(0.0, -1.0))),\n                      max(max(A( 1.0, 1.0), A(-1.0,-1.0)), max(A(1.0, -1.0), A(-1.0, 1.0))));\n        if (radiusPx > 1.5){\n          n = max(n, max(max(max(A( 2.0, 0.0), A(-2.0, 0.0)), max(A(0.0,  2.0), A(0.0, -2.0))),\n                         max(max(A( 2.0, 2.0), A(-2.0,-2.0)), max(A(2.0, -2.0), A(-2.0, 2.0)))));\n          n = max(n, max(max(max(A( 1.0, 2.0), A(-1.0, 2.0)), max(A(1.0, -2.0), A(-1.0,-2.0))),\n                         max(max(A( 2.0, 1.0), A(-2.0, 1.0)), max(A(2.0, -1.0), A(-2.0,-1.0)))));\n        }\n        if (radiusPx > 2.5){\n          n = max(n, max(max(max(A( 3.0, 0.0), A(-3.0, 0.0)), max(A(0.0,  3.0), A(0.0, -3.0))),\n                         max(max(A( 3.0, 3.0), A(-3.0,-3.0)), max(A(3.0, -3.0), A(-3.0, 3.0)))));\n          n = max(n, max(max(max(A( 1.0, 3.0), A(-1.0, 3.0)), max(A(1.0, -3.0), A(-1.0,-3.0))),\n                         max(max(A( 3.0, 1.0), A(-3.0, 1.0)), max(A(3.0, -1.0), A(-3.0,-1.0)))));\n          n = max(n, max(max(max(A( 2.0, 3.0), A(-2.0, 3.0)), max(A(2.0, -3.0), A(-2.0,-3.0))),\n                         max(max(A( 3.0, 2.0), A(-3.0, 2.0)), max(A(3.0, -2.0), A(-3.0,-2.0)))));\n        }\n        if (n > threshold){ return outlineColor; }\n      }\n      return vec4(0.0);\n    }\n  "

	M._imgOutlineShader = love.graphics.newShader(v1)

	return M._imgOutlineShader
end

function M.getManualReadyOutlineShader()
	return M.getImageOutlineShader()
end

function M.getRainbowOutlineShader()
	if M._rainbowOutlineShader then
		return M._rainbowOutlineShader
	end

	local v1 = "    extern vec2  texelStep;   // texture coord offset equal to 1 screen pixel\n    extern float threshold;  // alpha threshold\n    extern float radiusPx;   // outline radius in px\n    extern float u_time;     // elapsed seconds for color animation\n    extern float u_targetDpi;\n    // Prism unit outline formula (matches getPrismBorderShader in render.lua)\n    vec3 prismColor(vec2 sc, float t){\n      vec2 logicalSc = sc / max(1.0, u_targetDpi);\n      float p = (logicalSc.x * 0.06 + logicalSc.y * 0.04) + t * 1.5;\n      return vec3(\n        0.70 + 0.30 * sin(p + 0.0),\n        0.65 + 0.35 * sin(p + 2.1),\n        0.75 + 0.25 * sin(p + 4.2)\n      );\n    }\n    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc){\n      float a0 = Texel(tex, tc).a;\n      if (a0 <= threshold){\n        vec2 s = texelStep;\n        float a1 = Texel(tex, tc + vec2( s.x, 0.0)).a;\n        float a2 = Texel(tex, tc + vec2(-s.x, 0.0)).a;\n        float a3 = Texel(tex, tc + vec2(0.0,  s.y)).a;\n        float a4 = Texel(tex, tc + vec2(0.0, -s.y)).a;\n        float a5 = Texel(tex, tc + vec2( s.x,  s.y)).a;\n        float a6 = Texel(tex, tc + vec2(-s.x, -s.y)).a;\n        float a7 = Texel(tex, tc + vec2( s.x, -s.y)).a;\n        float a8 = Texel(tex, tc + vec2(-s.x,  s.y)).a;\n        float neighbor = max(max(max(a1,a2),max(a3,a4)), max(max(a5,a6),max(a7,a8)));\n        if (radiusPx > 1.5){\n          vec2 t = s * 2.0;\n          float b1 = Texel(tex, tc + vec2( t.x, 0.0)).a;\n          float b2 = Texel(tex, tc + vec2(-t.x, 0.0)).a;\n          float b3 = Texel(tex, tc + vec2(0.0,  t.y)).a;\n          float b4 = Texel(tex, tc + vec2(0.0, -t.y)).a;\n          float b5 = Texel(tex, tc + vec2( t.x,  t.y)).a;\n          float b6 = Texel(tex, tc + vec2(-t.x, -t.y)).a;\n          float b7 = Texel(tex, tc + vec2( t.x, -t.y)).a;\n          float b8 = Texel(tex, tc + vec2(-t.x,  t.y)).a;\n          float neighbor2 = max(max(max(b1,b2),max(b3,b4)), max(max(b5,b6),max(b7,b8)));\n          neighbor = max(neighbor, neighbor2);\n          // The cells between those rays (1-2 and 2-1 away): without them the\n          // ring had a hole every other cell along a slanted edge.\n          float k1 = Texel(tex, tc + vec2( s.x,  t.y)).a;\n          float k2 = Texel(tex, tc + vec2(-s.x,  t.y)).a;\n          float k3 = Texel(tex, tc + vec2( s.x, -t.y)).a;\n          float k4 = Texel(tex, tc + vec2(-s.x, -t.y)).a;\n          float k5 = Texel(tex, tc + vec2( t.x,  s.y)).a;\n          float k6 = Texel(tex, tc + vec2(-t.x,  s.y)).a;\n          float k7 = Texel(tex, tc + vec2( t.x, -s.y)).a;\n          float k8 = Texel(tex, tc + vec2(-t.x, -s.y)).a;\n          neighbor = max(neighbor, max(max(max(k1,k2),max(k3,k4)), max(max(k5,k6),max(k7,k8))));\n        }\n        if (neighbor > threshold){\n          // Prism color using screen coords (same formula as prism unit border)\n          vec3 col = prismColor(sc, u_time);\n          return vec4(col, 1.0);\n        }\n      }\n      return vec4(0.0);\n    }\n  "

	M._rainbowOutlineShader = love.graphics.newShader(v1)

	return M._rainbowOutlineShader
end

function M.getStoneSlotBackEffectShader()
	if M._stoneSlotBackEffectShader then
		return M._stoneSlotBackEffectShader
	end

	local v1 = "    extern float u_time;\n    extern vec2 u_center; // in window pixels\n    extern vec2 u_resolution;\n    extern float u_intensity;\n    // 0 = OriginStone, 1 = MileStone, 2 = BlessingStone\n    extern float u_stone_type;\n\n    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n        float minDim = min(u_resolution.y, u_resolution.x);\n        vec2 uv = (sc.xy - u_center) / minDim;\n\n        float dist     = length(uv);\n        float rawAngle = atan(uv.y, uv.x);\n        float t        = u_time;\n\n        // ── Per-stone globals ──\n        // OriginStone (0) + MileStone (1): small, simple, no micro-tendrils\n        // BlessingStone (2): full organic deform\n        bool isSimple = (u_stone_type < 1.5);  // Origin or Mile\n        float warpAmp  = isSimple ? 0.45 : 1.0;\n        float microAmp = isSimple ? 0.0  : 1.0;\n\n        // ── Domain warp pass 1: large-scale organic deformation, pinned at origin ──\n        float w1 = t * 0.52;\n        float w2 = t * 0.37;\n        vec2 warpUV = uv + dist * warpAmp * vec2(\n            sin(uv.y * 2.6 + dist * 1.4 + w1) * 0.22 +\n            cos(uv.x * 3.3 - dist * 1.9 + w2) * 0.14,\n            cos(uv.x * 2.3 + dist * 1.7 - w1) * 0.18 +\n            sin(uv.y * 3.8 + dist * 0.8 + w2) * 0.12\n        );\n        float wDist0 = length(warpUV);\n\n        // ── Domain warp pass 2: medium wrinkles, pinned at origin ──\n        vec2 warpUV2 = warpUV + wDist0 * warpAmp * vec2(\n            sin(warpUV.y * 5.1 - dist * 3.2 + t * 0.81) * 0.08,\n            cos(warpUV.x * 4.7 + dist * 2.8 - t * 0.64) * 0.07\n        );\n        float wDist1 = length(warpUV2);\n\n        // ── Domain warp pass 3: fine local twist for Balatro-style curling tips ──\n        vec2 warpUV3 = warpUV2 + wDist1 * warpAmp * vec2(\n            cos(warpUV2.x * 8.3 + warpUV2.y * 3.7 - t * 1.20) * 0.04,\n            sin(warpUV2.y * 7.1 - warpUV2.x * 4.2 + t * 0.95) * 0.04\n        );\n\n        float wDist = length(warpUV3);\n        float angle = atan(warpUV3.y, warpUV3.x) + wDist * 3.4;\n\n        // ── Layer A: primary 4-arm body (3 async sub-layers) ──\n        float f1 = sin(angle * 4.0 + wDist *  8.5 + t * 2.10);\n        float f2 = sin(angle * 4.0 - wDist *  6.2 - t * 1.73 + 1.05);\n        float f3 = sin(angle * 4.0 + wDist * 11.0 + t * 2.90 + 2.09);\n        // 2-arm sub-harmonic: asymmetric weight so the 4 arms breathe unevenly\n        float fs = sin(angle * 2.0 + wDist * 4.8 - t * 1.40 + 0.52);\n        float body = f1 * 0.38 + f2 * 0.32 + f3 * 0.22 + fs * 0.28;\n\n        // ── Layer B: surface fiber texture (integer angular freq = no atan seam) ──\n        float fd1 = sin(angle * 4.0 + wDist * 18.0 + t * 5.10);\n        float fd2 = sin(angle * 8.0 - wDist * 14.0 - t * 3.80 + 1.80);\n        float fd3 = sin(angle * 4.0 + wDist * 22.0 - t * 6.20 + 0.95);\n        float fd4 = sin(angle * 8.0 + wDist * 30.0 + t * 7.50 + 3.14);\n        float fiber = fd1 * 0.35 + fd2 * 0.28 + fd3 * 0.22 + fd4 * 0.15;\n\n        // Mix body + fiber → raw signal\n        float combo = body * 0.62 + fiber * 0.38;\n        combo = combo * 0.5 + 0.5;   // remap to [0,1]\n\n        // Narrow-band threshold → wide dark gaps, sharp arm edges (~4 arms)\n        float mainShape = smoothstep(0.50, 0.80, combo);\n\n        // ── Volumetric ribbon profile ──\n        // ramp: 0 at arm center, 1 at flanks — gives Balatro-style thick glowing ribbons\n        float armCenter = 0.65;\n        float ramp = clamp(abs(combo - armCenter) * 3.2, 0.0, 1.0);\n        float softCore = exp(-ramp * ramp * 3.5);        // wide luminous core\n        float edgeRing = exp(-ramp * ramp * 14.0) * 0.6; // tight bright edge ring\n        float volumetric = mainShape * (0.55 + softCore * 0.80 + edgeRing);\n\n        // ── Layer C: micro sub-tendrils (2x warped space, finer branches) ──\n        // Computed in a separately-warped coordinate so they feel independent\n        vec2 microUV = warpUV2 * 2.1 + vec2(\n            sin(t * 0.44 + wDist1 * 2.0) * wDist1 * 0.05,\n            cos(t * 0.33 - wDist1 * 1.6) * wDist1 * 0.05\n        );\n        float mDist  = length(microUV);\n        float mAngle = atan(microUV.y, microUV.x) + mDist * 2.8;\n        float mb1 = sin(mAngle * 4.0 + mDist * 12.0 + t * 3.40);\n        float mb2 = sin(mAngle * 4.0 - mDist *  9.0 - t * 2.60 + 1.57);\n        float mb3 = sin(mAngle * 8.0 + mDist * 20.0 + t * 4.80 + 0.78);\n        float micro = (mb1 * 0.45 + mb2 * 0.35 + mb3 * 0.20) * 0.5 + 0.5;\n        float microShape = smoothstep(0.54, 0.76, micro) * 0.40 * microAmp;\n\n        float finalShape = clamp(volumetric + microShape, 0.0, 1.8);\n\n        // ── Per-stone radius scale ──\n        // Origin + Mile: tighter radius; BlessingStone: full radius\n        float radiusScale = isSimple ? 0.62 : 1.0;\n        float outerEdge   = 1.10 * radiusScale;\n        float innerEdge   = 0.30 * radiusScale;\n\n        // ── Radial fades: hollow center + soft outer edge ──\n        float innerFade = smoothstep(0.00, 0.18, dist);\n        float outerFade = smoothstep(outerEdge, innerEdge, dist);\n        finalShape *= innerFade * outerFade;\n\n        // ── Origin + Mile: suppress overall brightness for simpler look ──\n        if (isSimple) {\n            finalShape *= 0.80;\n        }\n\n        // ── Prism color (all angular multipliers = integers → no seam) ──\n        float p_val = wDist * 4.0 - rawAngle * 1.0 + t * 1.90;\n        vec3 rainbow = vec3(\n            0.5 + 0.5 * sin(p_val + 0.00),\n            0.5 + 0.5 * sin(p_val + 2.09),\n            0.5 + 0.5 * sin(p_val + 4.18)\n        );\n        // Per-arm hue shift: adjacent arms get different colour temperature\n        float ctShift = sin(rawAngle * 2.0 + t * 0.80) * 0.30;\n        rainbow = clamp(rainbow + ctShift * vec3(0.30, -0.08, 0.40), 0.0, 1.0);\n\n        // ── OriginStone: desaturate to white/silver, gentle cool tint ──\n        if (u_stone_type < 0.5) {\n            float lum = dot(rainbow, vec3(0.299, 0.587, 0.114));\n            rainbow = mix(vec3(lum), rainbow, 0.10) + vec3(0.05, 0.06, 0.12);\n            rainbow = clamp(rainbow, 0.0, 1.0);\n        }\n        // ── MileStone: the icon's greens, #367f63 deep to #89ab83 sage (2026-10-08,\n        //    effect_assets/stone/milestone_aura.lua A). The sage is kept at 0.75 so the\n        //    doubled core below stays green instead of going white. ──\n        if (u_stone_type > 0.5 && u_stone_type < 1.5) {\n            float lum = dot(rainbow, vec3(0.299, 0.587, 0.114));\n            vec3 mileDeep = vec3(0.212, 0.498, 0.388);\n            vec3 mileSage = vec3(0.404, 0.503, 0.383);\n            rainbow = mix(mileDeep, mileSage, smoothstep(0.20, 0.55, lum)) * (0.85 + 0.15 * lum);\n            rainbow = clamp(rainbow, 0.0, 1.0);\n        }\n        // ── BlessingStone: the icon's rust #b64336, orange #ff9700 and gold #ffc300\n        //    (2026-10-08, effect_assets/stone/blessing_aura.lua A). The old gold→warm\n        //    white mix still drives the brightness; the colours sit at 0.55 so the\n        //    doubled core below stays gold instead of going white. ──\n        if (u_stone_type > 1.5) {\n            float lum = dot(rainbow, vec3(0.299, 0.587, 0.114));\n            vec3 gold  = vec3(1.00, 0.765, 0.00);\n            vec3 warm  = vec3(1.00, 0.95,  0.80);\n            vec3 blessColor = mix(gold, warm, smoothstep(0.3, 0.85, lum));\n            blessColor *= 0.75 + 0.25 * lum;\n            float lumB = dot(blessColor, vec3(0.299, 0.587, 0.114));\n            vec3 rustB = vec3(0.71, 0.26, 0.21) * 0.55;\n            vec3 orangeB = vec3(1.0, 0.59, 0.0) * 0.55;\n            vec3 goldB = vec3(1.0, 0.765, 0.0) * 0.55;\n            vec3 ramp = mix(rustB, orangeB, smoothstep(0.35, 0.60, lumB));\n            rainbow = clamp(mix(ramp, goldB, smoothstep(0.60, 0.85, lumB)), 0.0, 1.0);\n        }\n\n        // Core brighter & more saturated; edges tinted cooler/darker\n        vec3 coreColor = rainbow * 2.0;\n        vec3 edgeColor = rainbow * 0.80 + vec3(0.04, 0.02, 0.14);\n        vec3 baseColor = mix(edgeColor, coreColor, softCore);\n\n        // Sparkle: 2-axis shimmer — fine fibres catch light differently\n        float shimmer = sin(wDist * 26.0 + t * 8.0) * sin(angle * 6.0 + t * 3.2);\n        shimmer = shimmer * 0.09 + 0.91;\n        // Slow pulse that makes the whole effect breathe (Balatro-style energy)\n        // Origin + Mile pulse slower and calmer; BlessingStone is more energetic\n        float pulseFreq = isSimple ? 0.9 : 1.7;\n        float pulseAmp  = isSimple ? 0.07 : 0.12;\n        float pulse = (1.0 - pulseAmp) + pulseAmp * sin(t * pulseFreq + dist * 2.0);\n        baseColor *= shimmer * pulse;\n\n        vec3 finalCol = baseColor * finalShape * u_intensity;\n        float alpha   = clamp(finalShape * u_intensity * 0.95, 0.0, 1.0);\n\n        return vec4(finalCol, alpha);\n    }\n  "

	M._stoneSlotBackEffectShader = love.graphics.newShader(v1)

	return M._stoneSlotBackEffectShader
end

function M.getImageGlowShader()
	if M._imgGlowShader then
		return M._imgGlowShader
	end

	M._imgGlowShader = AlphaRayGlow.getShader()

	return M._imgGlowShader
end

function M.getAlphaMaskTintShader()
	if M._alphaMaskTintShader then
		return M._alphaMaskTintShader
	end

	local v1 = "    extern vec4 tintColor; // RGBA\n    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc){\n      float a = Texel(tex, tc).a;\n      // Output solid tint color masked by source alpha\n      return vec4(tintColor.rgb, tintColor.a * a);\n    }\n  "

	M._alphaMaskTintShader = love.graphics.newShader(v1)

	return M._alphaMaskTintShader
end

function M.getSlotPrismMaskShader()
	if M._slotPrismMaskShader then
		return M._slotPrismMaskShader
	end

	local v1 = "    extern float u_time;\n    extern float u_alpha;\n    extern float u_targetDpi;\n    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc){\n      float a = Texel(tex, tc).a * color.a * clamp(u_alpha, 0.0, 1.0);\n      vec2 logicalSc = sc / max(1.0, u_targetDpi);\n      float p = (logicalSc.x * 0.055 + logicalSc.y * 0.040) + u_time * 3.8;\n      float r = 0.64 + 0.36 * sin(p + 0.0);\n      float g = 0.64 + 0.36 * sin(p + 2.094);\n      float b = 0.64 + 0.36 * sin(p + 4.188);\n      return vec4(r, g, b, a);\n    }\n  "

	M._slotPrismMaskShader = love.graphics.newShader(v1)

	return M._slotPrismMaskShader
end

function M.getAlphaDiscardShader()
	if M._alphaDiscardShader then
		return M._alphaDiscardShader
	end

	M._alphaDiscardShader = love.graphics.newShader("    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc){\n      float a = Texel(tex, tc).a * color.a;\n      if (a < 0.01) discard;\n      return vec4(1.0);\n    }\n  ")

	return M._alphaDiscardShader
end

function M.getPaletteSwapShader()
	if M._paletteSwapShader then
		return M._paletteSwapShader
	end

	local v1 = "    extern vec4 sourceColors[5];\n    extern vec4 targetColors[5];\n    extern float threshold;\n    extern float u_mix; // Transition progress (0..1)\n\n    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n        vec4 texColor = Texel(tex, tc) * color;\n        if (texColor.a < 0.01) return texColor;\n\n        for (int i = 0; i < 5; i++) {\n            if (distance(texColor.rgb, sourceColors[i].rgb) < threshold) {\n                vec3 base = texColor.rgb;\n                vec3 swapped = targetColors[i].rgb;\n                // Gradually mix between original and stone-themed neutral gray\n                return vec4(mix(base, swapped, u_mix), texColor.a);\n            }\n        }\n        return texColor;\n    }\n  "

	M._paletteSwapShader = love.graphics.newShader(v1)

	return M._paletteSwapShader
end

local function fn46()
	local jackpotBannerState = ui and ui.jackpotBannerState
	local jackpotBanner = ui and ui.jackpotBanner

	if not jackpotBannerState or not jackpotBanner or not jackpotBannerState.active then
		return 0
	end

	if not require("src.ui.screen").shake.enabled() then
		return 0
	end

	local elapsed = jackpotBannerState.t or 0
	local fadeInSec = jackpotBanner.fadeInSec or 0.2
	local holdSec = jackpotBanner.holdSec or 1
	local fadeOutSec = jackpotBanner.fadeOutSec or 0.5
	local v1 = 1

	if elapsed < fadeInSec then
		v1 = math.max(0, math.min(1, elapsed / math.max(0.0001, fadeInSec)))
	elseif elapsed < fadeInSec + holdSec then
		v1 = 1
	else
		local v2 = (elapsed - fadeInSec - holdSec) / math.max(0.0001, fadeOutSec)

		v1 = math.max(0, math.min(1, 1 - v2))
	end

	if v1 <= 0 then
		return 0
	end

	local machineShake = jackpotBanner.machineShake or {
		pixelStep = 1,
		ampPx = 2,
		quantize = true,
		freqHz = 2.8
	}
	local ampPx = math.max(0, tonumber(machineShake.ampPx or 0) or 0)
	local freqHz = tonumber(machineShake.freqHz or 0) or 0

	if ampPx <= 0 or freqHz <= 0 then
		return 0
	end

	local sinA = math.sin(2 * math.pi * freqHz * elapsed) * ampPx * v1

	if machineShake.quantize ~= false then
		local pixelStep = math.max(1, math.floor((machineShake.pixelStep or 1) + 0))

		sinA = pixelStep * math.floor(sinA / pixelStep + 0.5)
	end

	return math.floor(sinA + 0.5)
end

function M.getPrismFoilShader()
	if M._prismFoilShader then
		return M._prismFoilShader
	end

	local v1 = "    extern number u_time;     // seconds\n    extern number u_alpha;    // overlay opacity (0..1), masked by sprite alpha\n    extern vec2   u_dir;      // normalized drift direction in UV space\n    extern number u_cycle;    // seconds per full color cycle (3..5)\n    extern number u_scale;    // spatial scale of pattern\n    extern number u_grainScale; // grain density (screen-space)\n    extern number u_grainAmp; // grain strength (0..1)\n    extern number u_filmFreq; // thin-film interference frequency\n    extern number u_filmAmp;  // thin-film amplitude\n    extern number u_specular; // metallic/specular band strength\n    extern number u_fresnelPow; // fresnel shaping power (>=1)\n    extern vec4   u_frameUV;  // {minU, minV, sizeU, sizeV}; for fonts leave zeros to use tc\n    extern number u_colorGain; // overall color gain (1.0 = neutral)\n    extern number u_saturation; // color saturation multiplier (1.0 = neutral)\n    extern number u_mixBP;    // mix factor between wide and blue-purple palette (0..1)\n\n    vec3 palette(float x, vec3 a, vec3 b, vec3 c, vec3 d){\n      return a + b * cos(6.28318 * (c * x + d));\n    }\n    float hash(vec2 p){\n      return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);\n    }\n    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc){\n      vec4 base = Texel(tex, tc) * color; // includes source alpha\n      if (base.a <= 0.001) return vec4(0.0);\n      float alpha = clamp(u_alpha, 0.0, 1.0) * base.a;\n      if (alpha <= 0.0) return vec4(0.0);\n\n      vec2 dir = u_dir;\n      if (length(dir) < 0.001) dir = vec2(0.94, 0.34);\n      else dir = normalize(dir);\n      vec2 ortho = vec2(-dir.y, dir.x);\n      vec2 tcL = tc;\n      if (u_frameUV.z > 0.0 && u_frameUV.w > 0.0){\n        tcL = (tc - u_frameUV.xy) / u_frameUV.zw;\n        tcL = clamp(tcL, 0.0, 1.0);\n      }\n      float u = dot(tcL, dir) * u_scale + (u_time / max(u_cycle, 0.001));\n      float v = dot(tcL, ortho) * u_scale;\n      float grainLine = abs(sin(dot(tcL, ortho) * u_grainScale));\n      float grainNoise = hash(tcL * 97.0 + vec2(13.3,7.7));\n      float grain = mix(grainLine, grainNoise, 0.25);\n      float film = u_filmAmp * (0.5 + 0.5 * sin(6.28318 * (u * u_filmFreq + grainNoise * 0.15)));\n      float x = u + film;\n      vec3 colBP = palette(x,\n        vec3(0.55, 0.50, 0.58),\n        vec3(0.25, 0.20, 0.28),\n        vec3(1.00, 1.00, 1.00),\n        vec3(0.10, 0.43, 0.78)\n      );\n      vec3 colWide = palette(u, vec3(0.52), vec3(0.12), vec3(1.0), vec3(0.00, 0.33, 0.66));\n      vec3 foil = mix(colWide, colBP, clamp(u_mixBP, 0.0, 1.0));\n      float band = 0.5 + 0.5 * sin(6.28318 * (u * 0.05 + v * 0.03));\n      float fres = pow(0.5 + 0.5 * sin(6.28318 * v * 0.10), max(1.0, u_fresnelPow));\n      float spec = u_specular * band * (0.2 + 0.8 * fres) * 0.15;\n      float grainMul = 1.0 + u_grainAmp * (grain * 0.15 - 0.03);\n      vec3 outRGB = foil * grainMul + spec;\n      float Y = dot(outRGB, vec3(0.2126, 0.7152, 0.0722));\n      outRGB = mix(vec3(Y), outRGB, max(0.0, u_saturation));\n      outRGB *= max(0.0, u_colorGain);\n      return vec4(outRGB, alpha);\n    }\n  "

	M._prismFoilShader = love.graphics.newShader(v1)

	return M._prismFoilShader
end

function __slotWarmShaders()
	local v1 = os.clock()

	if __slotWarmHeadBounds then
		__slotWarmHeadBounds()
	end

	for i, item in ipairs({
		"getAlphaMaskTintShader",
		"getGodRayShader",
		"getPrismFoilShader",
		"getSlotPrismMaskShader"
	}) do
		if type(M[item]) == "function" then
			pcall(M[item])
		end
	end

	pcall(function()
		require("src.ui.render").warmShaders()
	end)
	pcall(function()
		require("src.ui.effects").unit_spawn.warmShaders()
	end)
	pcall(function()
		require("src.ui.effects").rarity_text.warm()
	end)

	local v2 = os.clock()
	local shaderWarmupFinish = require("src.ui.widgets").shader_warmup.finish()

	print(string.format("[warmup] arrival shaders and textures %.0f ms, %d shaders drawn once %.0f ms", (v2 - v1) * 1000, shaderWarmupFinish, (os.clock() - v2) * 1000))
end

local function fn47()
	if ui then
		ui._echoShellChoosing = nil
	end

	if s8 then
		s8()
	end

	if WinPity and WinPity.finishWave then
		WinPity.finishWave(battlefield and battlefield.wave and battlefield.wave.id or 0)
	end

	Hidden.onWaveStart()
	require("src.game.cores").four_leaf_clover.getState(fn25())

	spinsInWave = 0
	paidBought = 0
	paidSpinsInWave = 0
	spinCost = 100
	spinsLeft = 6
	lastSpinWasPaid = false
	lastSpinWasFirstPaid = false
	lastPaidSpinCost = 0
	lastPaidSpinCoinsBefore = 0
	lastPaidSpinIndex = 0
	lastPaidSpinCostIncreaseApplied = 0

	if Quest and Quest.onRoundStart then
		Quest.onRoundStart()
	end

	if ui then
		ui._nudgeUsedWaveId = nil
		ui._nudgeUsedSpinWaveId = nil
		ui._nudgeUsedSpinIndex = nil
		ui._nudgeBonusWaveId = nil
		ui._nudgeBonusCount = 0
		ui._reboundAxisWaveId = nil
		ui._reboundAxisSpinIndex = nil
		ui._reboundAxisRequiredCol = nil
		ui._reboundAxisPending = false
		ui._blastUsedWaveId = nil
		ui._blastAim = nil
	end
end

local function fn48()
	return fn25()
end

local function fn49()
	if not slot or not slot.reels or not ui or not ui.slot then
		return false
	end

	for i = 1, ui.slot.cols or 0 do
		local reels = slot.reels[i]
		local nudge = reels and reels.nudge

		if nudge and nudge.active then
			return true
		end
	end

	return false
end

local function fn50(a1)
	if require("src.game.stone").blocksAssists(slot, ui) then
		return false, "stone"
	end

	if not ui or not slot or not battlefield then
		return false, "no_state"
	end

	if battlefield.imprintModal and battlefield.imprintModal.active then
		return false, "modal"
	end

	if ui.pauseOverlayState and ui.pauseOverlayState.active then
		return false, "pause"
	end

	if battlefield.mode == "battle" then
		return false, "battle"
	end

	if ui._preSpinSeq and ui._preSpinSeq.active and not slot:canNudgeBeforeCopycap() then
		return false, "core_activation"
	end

	if slot._hammerFate and slot._hammerFate.active then
		return slot:canHammerFateStop(a1), "hammer_fate_stop"
	end

	local luckyNail = slot._luckyNail

	if luckyNail and luckyNail.active then
		if luckyNail.phase == "spinning" and tonumber(a1) == tonumber(luckyNail.col) then
			return true, "lucky_nail_stop"
		end

		return false, "lucky_nail"
	end

	if require("src.game.machines").assist() ~= "nudge" then
		return false, "machine"
	end

	if slot.spin and slot.spin.active then
		return false, "spinning"
	end

	if slot._witchTorchPending then
		return false, "witch_torch"
	end

	if slot._doubleLedgerCascade and slot._doubleLedgerCascade.active then
		return false, "double_ledger_cascade"
	end

	if slot.result and slot.result._luckyNailResolved then
		return false, "lucky_nail_resolved"
	end

	if require("src.game.cores").echo_shell.assistLocked(fn48()) then
		return false, "core_assist_lock"
	end

	if slot:hasJackpotResult() then
		return false, "jackpot"
	end

	if ui.slot and ui.slot.crookedFangSwap and ui.slot.crookedFangSwap.active then
		return false, "crooked_fang_swap"
	end

	if ui.slot and ui.slot.tricksterCubeTurn and ui.slot.tricksterCubeTurn.active then
		return false, "trickster_cube_turn"
	end

	if fn49() then
		return false, "nudge_anim"
	end

	if slot.result and slot.result.winSeq and slot.result.winSeq.active then
		return false, "win_seq"
	end

	local nudgeSpinIndex = slot:getNudgeSpinIndex(spinsInWave)

	if nudgeSpinIndex < 1 then
		return false, "need_spin"
	end

	local v1 = fn48()
	local v2 = ui._reboundAxisPending == true and (ui._reboundAxisWaveId or -1) == v1 and (ui._reboundAxisSpinIndex or -1) == nudgeSpinIndex

	if ui._reboundAxisPending and not v2 then
		ui._reboundAxisPending = false
		ui._reboundAxisRequiredCol = nil
	end

	if v2 then
		if a1 and tonumber(a1) ~= tonumber(ui._reboundAxisRequiredCol) then
			return false, "rebound_other_reel"
		end

		return true, nil
	end

	if (ui._nudgeUsedSpinWaveId or -1) == v1 and (ui._nudgeUsedSpinIndex or -1) == nudgeSpinIndex then
		return false, "used_this_spin"
	end

	local v3 = 0

	if (ui._nudgeBonusWaveId or -1) == v1 then
		v3 = math.max(0, math.floor(tonumber(ui._nudgeBonusCount or 0) or 0))
	end

	if (ui._nudgeUsedWaveId or -1) == v1 and v3 <= 0 then
		return false, "used_this_wave"
	end

	return true, nil
end

function canUseBlastNow(a1)
	if require("src.game.stone").blocksAssists(slot, ui) then
		return false, "stone"
	end

	a1 = a1 or {}

	if (a1.burstberry or a1.keg) and (ui and (ui._coreSelect and ui._coreSelect.active or ui._stoneMode) or pendingBattle and pendingBattle.active or scrollIntroAnim and scrollIntroAnim.countdownModalPending) then
		return false, "modal"
	end

	if not ui or not slot or not battlefield then
		return false, "no_state"
	end

	local Machines = require("src.game.machines")

	if Machines.assist() ~= "blast" then
		return false, "machine"
	end

	if battlefield.gameOver then
		return false, "game_over"
	end

	if battlefield.imprintModal and battlefield.imprintModal.active then
		return false, "modal"
	end

	if battlefield.classSelect or battlefield.awakeningModal then
		return false, "modal"
	end

	if ui.pauseOverlayState and ui.pauseOverlayState.active then
		return false, "pause"
	end

	if battlefield.mode == "battle" then
		return false, "battle"
	end

	if ui._stoneActivated and ui._stoneActivated.active then
		return false, "stone"
	end

	if ui._preSpinSeq and ui._preSpinSeq.active then
		return false, "core_activation"
	end

	if slot._luckyNail and slot._luckyNail.active then
		return false, "lucky_nail"
	end

	if slot.spin and slot.spin.active then
		return false, "spinning"
	end

	if slot._witchTorchPending then
		return false, "witch_torch"
	end

	if slot._doubleLedgerCascade and slot._doubleLedgerCascade.active or slot._doubleLedgerCascadePending then
		return false, "cascade"
	end

	if slot._copycapPending or slot._cellIconMorph or slot._cellIconMorphImpactDelay then
		return false, "copycap"
	end

	if slot.result and slot.result._luckyNailResolved then
		return false, "lucky_nail_resolved"
	end

	if require("src.game.cores").echo_shell.assistLocked(fn48()) then
		return false, "core_assist_lock"
	end

	if slot:hasJackpotResult() and not a1.burstberry then
		return false, "jackpot"
	end

	if ui.slot and ui.slot.crookedFangSwap and ui.slot.crookedFangSwap.active then
		return false, "crooked_fang_swap"
	end

	if ui.slot and ui.slot.tricksterCubeTurn and ui.slot.tricksterCubeTurn.active then
		return false, "trickster_cube_turn"
	end

	if slot.result and slot.result.winSeq and slot.result.winSeq.active then
		return false, "win_seq"
	end

	if (spinsInWave or 0) < 1 then
		return false, "need_spin"
	end

	if not a1.burstberry and not a1.keg and (ui._blastUsedWaveId or -1) == fn48() then
		return false, "used_this_wave"
	end

	if a1.burstberry then
		local burstberryGetState = require("src.game.cores").burstberry.getState(fn25())

		if not burstberryGetState or not burstberryGetState.available then
			return false, "burstberry_used"
		end

		if not slot.grid or #require("src.game.cores").burstberry.candidates(slot.grid) == 0 then
			return false, "no_target"
		end

		return true, nil
	end

	if a1.keg then
		if not slot.grid or not require("src.game.cores").powder_keg.target(slot.grid, fn25()) then
			return false, "no_target"
		end

		return true, nil
	end

	local v1 = __slotHotChiliArmed and __slotHotChiliArmed()

	if not slot.grid or #(v1 and Machines.blastableRows(slot.grid) or Machines.blastableSymbols(slot.grid)) == 0 then
		return false, "no_target"
	end

	return true, nil
end

function __slotHotChiliArmed()
	if require("src.game.machines").assist() ~= "blast" then
		return false
	end

	return require("src.game.cores").hot_chili.isArmed(fn25()) == true
end

function __slotBlastOptions()
	local v1 = __slotHotChiliArmed()
	local v2 = __slotUpdraftArmed and __slotUpdraftArmed()

	if not v1 and not v2 then
		return nil
	end

	return {
		row = v1 or nil,
		rise = v2 or nil
	}
end

function __slotUpdraftArmed()
	if require("src.game.machines").assist() ~= "blast" then
		return false
	end

	return require("src.game.cores").updraft_feather.isArmed(fn25()) == true
end

function __slotUpdraftUsable()
	local updraftFeatherGetState = require("src.game.cores").updraft_feather.getState(fn25())

	if not updraftFeatherGetState or not updraftFeatherGetState.available then
		return false
	end

	local v1, v2 = canUseBlastNow()

	return v1 == true or v2 == "need_spin" or updraftFeatherGetState.armed == true
end

function __slotHotChiliUsable()
	local hotChiliGetState = require("src.game.cores").hot_chili.getState(fn25())

	if not hotChiliGetState or not hotChiliGetState.available then
		return false
	end

	local v1, v2 = canUseBlastNow()

	if v1 ~= true and v2 ~= "need_spin" and v2 ~= "no_target" then
		return false
	end

	return hotChiliGetState.armed or v2 == "need_spin" or #require("src.game.machines").blastableRows(slot.grid) > 0
end

function __slotNudgeSplit()
	if not slot or require("src.game.machines").assist() ~= "nudge" then
		return false
	end

	if slot._hammerFate and slot._hammerFate.active then
		return false
	end

	return require("src.game.cores").reverse_axis.isEquipped(fn25()) == true
end

function __slotReverseNudgeArgs(a1)
	local nudgeBtns = lastLayout and lastLayout.nudgeBtns and lastLayout.nudgeBtns[a1]
	local slot2 = ui and ui.slot or {}

	return nudgeBtns, slot2.lastNudgeExtraX or 0, slot2.lastNudgeExtraY or 0
end

function __slotNudgeHalfAt(a1, a2, a3)
	local v1, v2, v3 = __slotReverseNudgeArgs(a3)

	if not __slotNudgeSplit() or not v1 or not a1 or not a2 then
		return "down"
	end

	return require("src.ui.screen").reverse_nudge.halfAt(v1, v2, v3, a1, a2)
end

function __slotNudgeExtraHit(a1, a2, a3)
	local v1, v2, v3 = __slotReverseNudgeArgs(a3)

	if not v1 or not __slotNudgeSplit() then
		return false
	end

	return require("src.ui.screen").reverse_nudge.extraHit(v1, v2, v3, a1, a2)
end

function __slotApplyMachineSkin(a1)
	local Machines = require("src.game.machines")

	a1 = Machines.set(a1)

	local machineSelectImages = require("src.ui.flow").machine_select.images(a1)

	backgroundSlotImage = machineSelectImages.slot or backgroundSlotImage
	backgroundSlotLeftImage = machineSelectImages.left or backgroundSlotLeftImage
	backgroundMonsterBodyImage = machineSelectImages.body or backgroundMonsterBodyImage
	backgroundMonsterHeadImage = machineSelectImages.head or backgroundMonsterHeadImage
	backgroundMonsterHeadData = machineSelectImages.headData or backgroundMonsterHeadData
	backgroundMonsterHeadLaughImage = machineSelectImages.laugh or backgroundMonsterHeadLaughImage
	backgroundMonsterHeadLaughData = machineSelectImages.laughData or backgroundMonsterHeadLaughData
	backgroundMonsterHeadShadowImage = machineSelectImages.shadow or backgroundMonsterHeadShadowImage

	if __slotWarmHeadBounds then
		__slotWarmHeadBounds()
	end

	local v1 = Machines.skinPaths(a1)

	if v1.eyes and ui and ui.monster and ui.monster.eyesShine then
		ui.monster.eyesShine.left = {
			x = v1.eyes.left.x,
			y = v1.eyes.left.y
		}
		ui.monster.eyesShine.right = {
			x = v1.eyes.right.x,
			y = v1.eyes.right.y
		}
	end

	if ui then
		ui._monsterHeadPadFocus = nil
		ui._blastAim = nil
	end

	require("src.ui.effects").stone_slot_aura.setSprites(v1.slot, v1.body, v1.head)

	return a1
end

local s38
local s39

function handleNudgeComplete(a1, a2, a3)
	if battlefield and battlefield.applyCalculatedLuckNudge then
		battlefield:applyCalculatedLuckNudge(a3 and (a3.nudgeEvent or a3.blastEvent))
	end

	local v1 = false

	if a2 == true and WinPity and WinPity.noteSpinResult then
		local winPityWaveId = a1 and a1._winPityWaveId

		if winPityWaveId then
			WinPity.noteSpinResult(winPityWaveId, true)
		end
	end

	if (not a3 or not a3.goldenMoved and (not a3.nudgeEvent or not a3.nudgeEvent.goldenMoved)) and slot and slot._coreSpinMods and slot._coreSpinMods.goldenCell and a3 and tonumber(a3.nudgeCol) == tonumber(slot._coreSpinMods.goldenCell.col) then
		local v2 = (tonumber(slot._coreSpinMods.goldenCell.row) or 0) + 1

		if v2 <= 3 then
			slot._coreSpinMods.goldenCell.row = v2
		else
			slot._coreSpinMods.goldenCell = nil
		end
	end

	local okCores, Cores = pcall(require, "src.game.cores")

	if okCores and Cores and Cores.onNudgeComplete then
		local waveId = fn48()

		if a2 == true and Cores.applyWinPostEvaluate then
			Cores.applyWinPostEvaluate(a1, {
				waveId = waveId,
				grid = slot and slot.grid,
				isPaidSpin = lastSpinWasPaid == true,
				isNudgeWin = not a3 or not a3.isBlast,
				newNudgeWin = not a3 or not a3.nudgeEvent or not a3.nudgeEvent.newRewardWinningLines or #a3.nudgeEvent.newRewardWinningLines > 0,
				allyCount = __slotCoreAllyCount(),
				actionKey = tostring(a3 and (a3.nudgeEvent or a3.blastEvent) or a1),
				goldenCell = slot and slot._coreSpinMods and slot._coreSpinMods.goldenCell,
				goldenMaxGrade = slot and slot._coreSpinMods and slot._coreSpinMods.goldenMaxGrade,
				rewardMul = slot and slot._coreSpinMods and slot._coreSpinMods.rewardMul or 1
			})
		end

		local v3 = Cores.onNudgeComplete(a1, {
			waveId = waveId,
			spinWaveId = fn25(),
			spinKey = tostring(fn25()) .. ":" .. tostring(slot:getNudgeSpinIndex(spinsInWave)),
			nudgeCol = a3 and a3.nudgeCol,
			isReboundAxisFollowup = a3 and a3.isReboundAxisFollowup == true,
			nudgeEvent = a3 and a3.nudgeEvent
		})

		if v3 and (v3.refundNudge == true or v3.preserveNudge == true) and ui then
			if (ui._nudgeBonusWaveId or -1) ~= waveId then
				ui._nudgeBonusWaveId = waveId
				ui._nudgeBonusCount = 0
			end

			ui._nudgeBonusCount = math.max(0, math.floor(tonumber(ui._nudgeBonusCount or 0) or 0)) + 1

			if v3.preserveNudge == true then
				ui._nudgeUsedSpinWaveId, ui._nudgeUsedSpinIndex = nil
			end
		end

		if s38 then
			s38(v3)
		end

		if a2 ~= true and Cores.refreshCrookedFangPending then
			v1 = Cores.refreshCrookedFangPending(a1, {
				waveId = waveId,
				spinKey = tostring(fn25()) .. ":" .. tostring(slot:getNudgeSpinIndex(spinsInWave)),
				grid = slot and slot.grid
			}) == true
		end
	end

	if s17 and s39 and (a2 == true or not v1) then
		s39(a2 == true, a1, a2 == true and "nudge" or "failure")
	end

	if a2 == true then
		return
	end

	if a3 and a3.isBlast == true then
		if Upgrade and Upgrade.getBlastMissDiscountEnabled and Upgrade.getBlastMissDiscountEnabled() then
			nudgeSpinDiscountPending = true
		end

		return
	end

	if a3 and a3.isReboundAxisFollowup == true then
		return
	end

	if Upgrade and Upgrade.getNudgeMissDiscountEnabled and Upgrade.getNudgeMissDiscountEnabled() then
		nudgeSpinDiscountPending = true
	end
end

function __slotNoteChaliceWin(a1)
	if not slot then
		return false
	end

	require("src.game.cores").gold_tooth.noteWin(a1, fn25(), slot._goldToothSpinKey, spinsLeft)

	return require("src.game.cores").chalice_greed.noteWin(a1, fn25(), slot._chaliceGreedSpinKey)
end

function __slotQueueWitchTorch(a1)
	if not slot then
		return false
	end

	return require("src.game.cores").witch_torch.queue(slot, a1, fn25())
end

function __slotWitchTorchBurn(a1)
	if not ui or not a1 or not (#a1 > 0) then
		return 0
	end

	local WitchTorch = require("src.ui.effects").witch_torch
	local v1 = WitchTorch.begin(a1)

	ui._witchTorchFX = v1
	v1.lead = 0

	local witchTorchGetState = require("src.game.cores").witch_torch.getState(fn25())

	if witchTorchGetState and witchTorchGetState.instance and (not ui._preSpinSeq or not ui._preSpinSeq.active) then
		local preSpin = ui.coreEquipped and ui.coreEquipped.preSpin or {}
		local moveSec = preSpin.moveSec or 0.25
		local holdSec = preSpin.holdSec or 0.3

		ui._preSpinSeq = {
			i = 1,
			t = 0,
			pendingPaid = false,
			middleReelAnchor = true,
			phase = "init",
			active = true,
			queue = {
				witchTorchGetState.instance
			},
			moveSec = moveSec,
			holdSec = holdSec,
			returnSec = preSpin.returnSec or 0.25,
			shake = preSpin.shake or {
				pixelStep = 1,
				ampPx = 2,
				quantize = true,
				freqHz = 9
			},
			onComplete = function()
				return
			end
		}
		v1.lead = moveSec + holdSec * 0.5 + 0.016666666666666666

		scheduleSfx(moveSec + 0.016666666666666666, function()
			__slotPlayWitchTorchSound("witchTorchRub")
		end)
	end

	if not (v1.lead > 0) then
		__slotPlayWitchTorchSound("witchTorchBurn")
	else
		scheduleSfx(v1.lead, function()
			__slotPlayWitchTorchSound("witchTorchBurn")
		end)
	end

	return v1.lead + WitchTorch.duration(v1)
end

function __slotPlayWitchTorchSound(a1)
	local audio = loadedAssets and loadedAssets.audio and loadedAssets.audio[a1]

	if not audio or not ui then
		return
	end

	if ui.pauseOverlayState and ui.pauseOverlayState.active then
		return
	end

	local sfxVolume = ui.menuSettings and ui.menuSettings.sfxVolume or 1
	local audioBaseGain = loadedAssets.audioBaseGain and loadedAssets.audioBaseGain[a1] or 1

	if audio.setVolume then
		audio:setVolume(sfxVolume * audioBaseGain)
	end

	if audio.isPlaying and audio:isPlaying() then
		audio:stop()
	end

	audio:play()
end

function __slotUpdateWitchTorchFX()
	local witchTorchFX = ui and ui._witchTorchFX

	if not witchTorchFX then
		return
	end

	local witchTorchPending = slot and slot._witchTorchPending

	if not witchTorchPending or not witchTorchPending.plan then
		ui._witchTorchFX = nil

		return
	end

	local witchTorchSetTime = require("src.ui.effects").witch_torch.setTime(witchTorchFX, (witchTorchPending.burnT or 0) - (witchTorchFX.lead or 0))

	if witchTorchSetTime and triggerLineHitFX then
		triggerLineHitFX(3, witchTorchSetTime)
	end
end

function __slotDrawWitchTorch(a1)
	local witchTorchFX = ui and ui._witchTorchFX

	if not witchTorchFX or not a1 then
		return
	end

	local WitchTorch = require("src.ui.effects").witch_torch

	WitchTorch.draw(witchTorchFX, WitchTorch.geometry(ui, a1), loadedAssets)
end

function __slotJokerGrinStart(a1)
	if not ui or not a1 then
		return
	end

	local JokerGrin = require("src.ui.effects").joker_grin
	local winSeq = slot and slot.result and slot.result.winSeq
	local v1 = winSeq and winSeq.steps and winSeq.steps[winSeq.i]

	a1.lineId = v1 and v1.lineId or nil

	if winSeq then
		winSeq._grinFx = a1
	end

	a1.onBeat = __slotJokerGrinBeat
	a1.lead = 0

	local jokerGrinGetInstance = require("src.game.cores").joker_grin.getInstance(fn25())

	if jokerGrinGetInstance and (not ui._preSpinSeq or not ui._preSpinSeq.active) then
		local preSpin = ui.coreEquipped and ui.coreEquipped.preSpin or {}
		local moveSec = preSpin.moveSec or 0.25

		ui._preSpinSeq = {
			i = 1,
			t = 0,
			pendingPaid = false,
			middleReelAnchor = true,
			phase = "init",
			active = true,
			queue = {
				jokerGrinGetInstance
			},
			moveSec = moveSec,
			holdSec = JokerGrin.BEATS[#JokerGrin.BEATS] + 0.12,
			returnSec = preSpin.returnSec or 0.25,
			shake = preSpin.shake or {
				pixelStep = 1,
				ampPx = 2,
				quantize = true,
				freqHz = 9
			},
			onComplete = function()
				return
			end
		}
		a1.lead = moveSec + 0.016666666666666666
	end

	JokerGrin.live = a1
end

function __slotJokerGrinBeat(a1, a2, a3, a4)
	if not ui then
		return
	end

	local result = slot and slot.result

	if result then
		result.ht, result.hd = 0, a4 and 0.5 or 0.34
	end

	local v1 = ({
		prism = 2.5,
		legendary = 2,
		rare = 1.5,
		special = 1.5,
		advanced = 1.2
	})[a3] or 1

	if not a4 then
		v1 = 0.8 + 0.2 * a2
	end

	if triggerLineHitFX then
		triggerLineHitFX(3, {
			squash = {
				ampMul = v1,
				durMul = a4 and 1.2 or 0.8
			},
			jitter = {
				ampMul = v1
			},
			screenShake = {
				ampMul = a4 and v1 or 0.6 * v1
			}
		})
	end

	if a4 then
		fn30(a3)
	end

	if Render2 and Render2.triggerSlotWinEffects and a1.lineId then
		Render2.triggerSlotWinEffects(ui, lastLayout and lastLayout.grid, a1.lineId, a3, not a4 and {
			sparkleMul = 0,
			confettiMul = 0.2,
			noFlash = true
		} or nil)
	end

	local win = not (ui.pauseOverlayState and ui.pauseOverlayState.active) and loadedAssets and loadedAssets.audio and loadedAssets.audio.win

	if win then
		if win.setPitch then
			win:setPitch(({
				1,
				1.12,
				1.26
			})[a2] or 1)
		end

		if win:isPlaying() then
			win:stop()
		end

		win:play()
	end
end

function __slotJokerGrinShownGrade(a1)
	if not a1 or not a1._grinStep or a1._grinStep ~= a1.i then
		return nil
	end

	local grinFx = a1._grinFx

	if grinFx and grinFx.done then
		return nil
	end

	return grinFx and require("src.ui.effects").joker_grin.shownGrade(grinFx) or "normal"
end

function __slotDrawJokerGrin(a1)
	local JokerGrin = require("src.ui.effects").joker_grin

	if JokerGrin.live and a1 then
		JokerGrin.drawOver(JokerGrin.live, ui, a1)
	end
end

function __slotCloverPendingCell()
	local result = slot and slot.result

	if result and result._cloverCell and not result._cloverHanded and result.winSeq and result.winSeq.active then
		return result._cloverCell
	end

	return nil
end

function __slotDrawCloverMarker(a1, a2)
	if not ui or not a1 or not battlefield then
		return
	end

	if battlefield.mode == "battle" or battlefield.gameOver then
		return
	end

	if a2 == "back" and __slotDrawKegMarker then
		__slotDrawKegMarker(a1)
	end

	local Effects = require("src.ui.effects")
	local Cores = require("src.game.cores")
	local icon = Cores.getIcon(Cores.getById("30"))
	local v1 = Cores.four_leaf_clover.getCell(fn25()) or __slotCloverPendingCell()
	local v2 = 1
	local v3 = false

	if not v1 then
		local live = Effects.clover_burst.live

		if not live or not live.cell then
			return
		end

		v1, v3 = live.cell, true
		v2 = 1 - math.min(1, math.max(0, ((live.t or 0) - (live.lead or 0)) / 0.25))

		if v2 <= 0 then
			return
		end
	end

	if a2 == "back" then
		Effects.clover_marker.drawBack(ui, a1, v1, icon, v2)
	else
		Effects.clover_marker.draw(ui, a1, v1, icon, v2, v3)
	end
end

function __slotCloverStart(a1)
	if not ui or not a1 then
		return
	end

	local CloverBurst = require("src.ui.effects").clover_burst
	local Cores = require("src.game.cores")
	local result = slot and slot.result
	local winSeq = result and result.winSeq
	local v1 = winSeq and winSeq.steps and winSeq.steps[winSeq.i]
	local cloverCell = result and result._cloverCell

	if result then
		result._cloverHanded = true
	end

	a1.cell = cloverCell and {
		row = cloverCell.row,
		col = cloverCell.col
	} or nil
	a1.sym = cloverCell and slot.grid and slot.grid[cloverCell.row] and slot.grid[cloverCell.row][cloverCell.col] or v1 and v1.sym
	a1.lineId = v1 and v1.lineId or nil
	a1.icon = Cores.getIcon(Cores.getById("30"))
	a1.assets = loadedAssets
	a1.onBeat, a1.onSlam = __slotCloverBeat, __slotCloverSlam
	a1.lead = 0

	local v2 = Cores.four_leaf_clover.getState(fn25())
	local instance = v2 and v2.instance

	if instance and (not ui._preSpinSeq or not ui._preSpinSeq.active) then
		local preSpin = ui.coreEquipped and ui.coreEquipped.preSpin or {}
		local moveSec = preSpin.moveSec or 0.25

		ui._preSpinSeq = {
			i = 1,
			t = 0,
			pendingPaid = false,
			middleReelAnchor = true,
			phase = "init",
			active = true,
			queue = {
				instance
			},
			moveSec = moveSec,
			holdSec = CloverBurst.span(a1) + 0.1,
			returnSec = preSpin.returnSec or 0.25,
			shake = preSpin.shake or {
				pixelStep = 1,
				ampPx = 2,
				quantize = true,
				freqHz = 9
			},
			onComplete = function()
				return
			end
		}
		a1.lead = moveSec + 0.016666666666666666
	end

	CloverBurst.live = a1
end

function __slotCloverSlam(a1)
	if triggerLineHitFX then
		triggerLineHitFX(3, {
			squash = {
				ampMul = 0.9
			},
			jitter = {
				ampMul = 0.9
			},
			screenShake = {
				ampMul = 0.5
			}
		})
	end

	if playStampSound then
		playStampSound()
	end
end

function __slotCloverBeat(a1, a2, a3)
	if not ui then
		return
	end

	if triggerLineHitFX then
		triggerLineHitFX(3, {
			squash = {
				ampMul = 0.7
			},
			jitter = {
				ampMul = 0.7
			},
			screenShake = {
				ampMul = 0.4
			}
		})
	end

	local win = not (ui.pauseOverlayState and ui.pauseOverlayState.active) and loadedAssets and loadedAssets.audio and loadedAssets.audio.win

	if win then
		if win.setPitch then
			win:setPitch(1.3 + 0.12 * math.min(4, a2 - 1))
		end

		if win:isPlaying() then
			win:stop()
		end

		win:play()
	end
end

function __slotDrawClover(a1)
	local CloverBurst = require("src.ui.effects").clover_burst

	if CloverBurst.live and a1 then
		CloverBurst.drawOver(CloverBurst.live, ui, a1)
	end
end

function handleWitchTorchComplete(a1)
	require("src.game.cores").followCrookedFangBoard(a1, {
		waveId = fn25(),
		grid = slot and slot.grid,
		spinKey = tostring(fn25()) .. ":" .. tostring(slot:getNudgeSpinIndex(spinsInWave))
	})

	if not a1 or not a1.won then
		return
	end

	require("src.game.cores").applyWinPostEvaluate(a1, {
		isWitchTorchReroll = true,
		waveId = fn25(),
		allyCount = __slotCoreAllyCount(),
		actionKey = tostring(a1),
		grid = slot and slot.grid,
		isPaidSpin = lastSpinWasPaid == true,
		goldenCell = slot and slot._coreSpinMods and slot._coreSpinMods.goldenCell,
		goldenMaxGrade = slot and slot._coreSpinMods and slot._coreSpinMods.goldenMaxGrade,
		rewardMul = slot and slot._coreSpinMods and slot._coreSpinMods.rewardMul or 1
	})
end

function handleDoubleLedgerCascadeComplete(a1)
	if not a1 then
		return
	end

	if a1.won == true then
		local okCores, Cores = pcall(require, "src.game.cores")

		if okCores and Cores and Cores.applyWinPostEvaluate then
			Cores.applyWinPostEvaluate(a1, {
				isDoubleLedgerCascade = true,
				waveId = fn48(),
				allyCount = __slotCoreAllyCount(),
				actionKey = tostring(a1),
				grid = slot and slot.grid,
				isPaidSpin = lastSpinWasPaid == true,
				rewardMul = slot and slot._coreSpinMods and slot._coreSpinMods.rewardMul or 1
			})
		end

		if slot and type(slot.onWin) == "function" then
			pcall(slot.onWin, a1)
		end
	end

	a1.awarded = true
end

function handleDoubleLedgerDropImpact(a1, a2)
	a1 = math.max(1, math.min(3, math.floor(tonumber(a1 or 1) or 1)))

	local v1 = a2 and 1 or 0.62 + a1 * 0.1

	if type(triggerLineHitFX) == "function" then
		triggerLineHitFX(2, {
			squash = {
				durMul = 0.34,
				ampMul = 0.68 * v1
			},
			jitter = {
				axis = "y",
				durMul = 0.3,
				freqMul = 1.65,
				ampMul = 0.62 * v1
			},
			screenShake = {
				axis = "y",
				durMul = 0.28,
				freqMul = 1.65,
				ampMul = 0.34 * v1
			}
		})
	end

	local reelStop = loadedAssets and loadedAssets.audio and loadedAssets.audio.reelStop

	if reelStop then
		ui._doubleLedgerImpactSources = ui._doubleLedgerImpactSources or {}

		local v2 = reelStop

		if reelStop.clone then
			local ok, res = pcall(reelStop.clone, reelStop)

			if ok and res then
				v2 = res
			end
		end

		local doubleLedgerImpactSources = ui._doubleLedgerImpactSources[a1]

		if doubleLedgerImpactSources and doubleLedgerImpactSources ~= v2 and doubleLedgerImpactSources.stop then
			pcall(doubleLedgerImpactSources.stop, doubleLedgerImpactSources)
		end

		ui._doubleLedgerImpactSources[a1] = v2

		local sfxVolume = ui.menuSettings and tonumber(ui.menuSettings.sfxVolume) or 1

		if v2.setVolume then
			v2:setVolume(sfxVolume * (a2 and 0.82 or 0.68))
		end

		if v2.setPitch then
			v2:setPitch(1.04 + a1 * 0.055)
		end

		if v2.isPlaying and v2:isPlaying() then
			v2:stop()
		end

		if v2.play then
			v2:play()
		end
	end
end

function handleBlastComplete(a1, a2, a3)
	local blastCartApply = require("src.game.cores").blast_cart.apply(a3 and a3.blastEvent, {
		waveId = fn25()
	})

	if blastCartApply > 0 and s38 then
		s38({
			goldGain = blastCartApply
		})

		if ui then
			ui.coinsBalanceTarget = coins
		end
	end

	handleNudgeComplete(a1, a2, {
		isBlast = true,
		blastEvent = a3 and a3.blastEvent
	})
end

function handleBlastBurst(a1)
	if not ui or not a1 then
		return
	end

	local popOrder = a1.popOrder

	if not popOrder or not (#popOrder > 0) then
		popOrder = {}

		for i in pairs(a1.targetCells or {}) do
			local v1, v2 = i:match("^(%d+):(%d+)$")

			if v1 then
				popOrder[#popOrder + 1] = {
					delay = 0,
					row = tonumber(v1),
					col = tonumber(v2)
				}
			end
		end
	end

	local v3 = {}

	for j, item in ipairs(popOrder) do
		v3[j] = {
			item.row,
			item.col,
			item.delay or 0
		}
	end

	ui._blastBurstFX = require("src.ui.effects").blast_burst.begin(v3, a1.symbol)

	local count = #popOrder

	for k, item2 in ipairs(popOrder) do
		local v4 = k == count

		local function fn122()
			if __slotPlayBlastPop then
				__slotPlayBlastPop(k, count)
			end

			if type(triggerLineHitFX) == "function" then
				local v5 = v4 and math.min(1, 0.55 + count * 0.08) or 0.5

				triggerLineHitFX(2, {
					squash = {
						durMul = 0.4,
						ampMul = 0.75 * v5
					},
					jitter = {
						durMul = 0.34,
						freqMul = 1.4,
						ampMul = 0.7 * v5
					},
					screenShake = v4 and {
						durMul = 0.3,
						freqMul = 1.4,
						ampMul = 0.4 * v5
					} or nil
				})
			end
		end

		if (item2.delay or 0) <= 0 or not scheduleSfx then
			fn122()
		else
			scheduleSfx(item2.delay, fn122)
		end
	end
end

local s40

function addCoinPopup(a1)
	for i, coinPopup in ipairs(coinPopups) do
		if coinPopup.t < 0.5 and coinPopup.amt >= 0 == (a1 >= 0) then
			coinPopup.amt = coinPopup.amt + a1
			coinPopup.t = 0

			return
		end
	end

	table.insert(coinPopups, {
		yOff = 0,
		dur = 1.35,
		t = 0,
		amt = a1
	})
end

function addJungsuPopup(a1)
	for i, jungsuPopup in ipairs(jungsuPopups) do
		if jungsuPopup.t < 0.5 then
			jungsuPopup.amt = jungsuPopup.amt + a1
			jungsuPopup.t = 0

			return
		end
	end

	table.insert(jungsuPopups, {
		dur = 1.35,
		t = 0,
		amt = a1
	})
end

function s38(a1)
	if not a1 then
		return
	end

	if a1.nudgePreview and slot then
		local col = math.max(1, math.min(3, math.floor(tonumber(a1.nudgePreview.col or 1) or 1)))
		local symbol = a1.nudgePreview.symbol

		if symbol == "W" or symbol == "A" or symbol == "S" or symbol == "M" or symbol == "H" or symbol == "D" or symbol == "Joker" then
			slot._resonoscopeNudgePreview = {
				col = col,
				symbol = symbol
			}
		end
	end

	local essence = math.max(0, math.floor(tonumber(a1.essence or 0) or 0))

	if essence > 0 then
		jungsu = (jungsu or 0) + essence

		if ui then
			ui.jungsuBalanceTarget = jungsu
		end

		addJungsuPopup(essence)

		if Quest and Quest.onEssenceChange then
			Quest.onEssenceChange(jungsu)
		end
	end

	local goldGain = math.max(0, math.floor(tonumber(a1.goldRefund or 0) or 0)) + math.max(0, math.floor(tonumber(a1.goldGain or 0) or 0))

	if goldGain > 0 then
		coins = math.max(0, (coins or 0) + goldGain)

		addCoinPopup(goldGain)
	end

	local spinCostRollback = math.max(0, math.floor(tonumber(a1.spinCostRollback or 0) or 0))

	if spinCostRollback > 0 then
		spinCost = math.max(0, (spinCost or 0) - spinCostRollback)
	end

	local bonusNudge = math.max(0, math.floor(tonumber(a1.bonusNudge or 0) or 0))

	if bonusNudge > 0 and ui then
		local v1 = fn48()

		if (ui._nudgeBonusWaveId or -1) ~= v1 then
			ui._nudgeBonusWaveId = v1
			ui._nudgeBonusCount = 0
		end

		ui._nudgeBonusCount = math.max(0, math.floor(tonumber(ui._nudgeBonusCount or 0) or 0)) + bonusNudge
	end

	local reboundNudgeCol = math.floor(tonumber(a1.reboundNudgeCol or 0) or 0)

	if reboundNudgeCol >= 1 and reboundNudgeCol <= 3 and ui then
		ui._reboundAxisWaveId = fn48()
		ui._reboundAxisSpinIndex = slot:getNudgeSpinIndex(spinsInWave)
		ui._reboundAxisRequiredCol = reboundNudgeCol
		ui._reboundAxisPending = true
	end

	local doubleLedgerCascade = a1.doubleLedgerCascade

	if type(doubleLedgerCascade) == "table" and slot and (type(doubleLedgerCascade.lineIds) == "table" or tonumber(doubleLedgerCascade.lineId)) then
		local list = {}

		for i, lineId in ipairs(doubleLedgerCascade.lineIds or {
			doubleLedgerCascade.lineId
		}) do
			local v2 = math.floor(tonumber(lineId or 0) or 0)

			if v2 >= 1 and v2 <= 8 then
				table.insert(list, v2)
			end
		end

		slot._doubleLedgerCascadePending = {
			lineId = list[1],
			lineIds = list,
			spinKey = doubleLedgerCascade.spinKey
		}
	end

	if a1.extraSpawnSym and battlefield and battlefield.spawn then
		local v3

		if a1.extraSpawnNoAbsorbEssence == true then
			v3 = {
				noAbsorbEssence = true
			}
		end

		if playUnitEnteringSound then
			playUnitEnteringSound()
		end

		Hidden.recordPermanentUnits(1)
		battlefield:spawn(a1.extraSpawnSym, 1, v3)
	end
end

function __slotSpawnCoreExtra(a1)
	if not a1 or not a1.sym or not battlefield then
		return
	end

	local v1 = {
		noAbsorbEssence = a1.noAbsorbEssence == true,
		ordinaryGradeRoll = a1.ordinaryGradeRoll == true
	}

	if a1.forceGrade then
		v1.grade, v1.gradeChance, v1.rankOverride = a1.forceGrade, 1, 1
		v1.needsClassSelect = false
	end

	fn38(a1.sym, math.max(1, math.floor(tonumber(a1.count) or 1)), v1)
end

function __slotDrainCoreExtraSpawns(a1)
	if not a1 then
		return
	end

	for i, coreExtraSpawn in ipairs(a1._coreExtraSpawns or {}) do
		if not coreExtraSpawn.consumed then
			coreExtraSpawn.consumed = true

			__slotSpawnCoreExtra(coreExtraSpawn)
		end
	end

	if a1._coreExtraSpawns then
		a1._coreExtraSpawnConsumed = true
	end
end

local function fn51()
	if slot and slot._witchTorchPending then
		if battlefield and (battlefield.mode == "battle" or battlefield.gameOver or battlefield.classSelect or battlefield.awakeningModal or battlefield.imprintModal and battlefield.imprintModal.active) then
			return false
		end

		if ui and ui.pauseOverlayState and ui.pauseOverlayState.active then
			return false
		end

		if slot:resolveWitchTorchReroll() then
			return true
		end

		return false
	end

	if not slot or not slot._doubleLedgerCascadePending or not slot.startDoubleLedgerCascade then
		return false
	end

	if slot.spin and slot.spin.active then
		return false
	end

	if slot._copycapPending then
		return false
	end

	if slot.result and slot.result.winSeq and slot.result.winSeq.active then
		return false
	end

	if slot._doubleLedgerCascade and slot._doubleLedgerCascade.active then
		return false
	end

	local doubleLedgerCascadePending = slot._doubleLedgerCascadePending
	local v1, v2 = slot:startDoubleLedgerCascade(doubleLedgerCascadePending.lineIds or doubleLedgerCascadePending.lineId)

	if v1 == true then
		slot._doubleLedgerCascadePending = nil

		return true
	end

	if v2 == "bad_line" then
		slot._doubleLedgerCascadePending = nil
	end

	return false
end

function getAbsorbRandomOptionRewards(unit)
	if not unit then
		return 0, 0
	end

	local randomOptions = unit.randomOptions

	if type(randomOptions) ~= "table" or #randomOptions == 0 then
		randomOptions = unit.randomOption and {
			unit.randomOption
		} or {}
	end

	local total2 = 0
	local total3 = 0

	for i, opt in ipairs(randomOptions) do
		local id = opt and tostring(opt.id or "") or ""

		if id == "13" or id == "18" then
			local value = tostring(opt.variant and opt.variant.value or "0")
			local v1 = tonumber(value:match("[-+]?%d+")) or 0

			if id ~= "13" then
				total3 = total3 + v1
			else
				total2 = total2 + v1
			end
		end
	end

	return total2, total3
end

local function fn52(a1, opts)
	if require("src.game.stone").isSpin(a1) then
		return
	end

	local okCores, Cores = pcall(require, "src.game.cores")

	if okCores and Cores and Cores.onSpinResult then
		local v1 = Cores.onSpinResult(a1, opts or {})

		s38(v1)
	end

	if ui and ui.slot then
		local v2

		if okCores and Cores and Cores.getBanStampState then
			local banStampState = Cores.getBanStampState(opts and opts.waveId or fn25())

			v2 = banStampState and banStampState.pendingSymbol or nil
		end

		ui.slot.banStampSymbol = v2
	end
end

function s39(a1, a2, a3)
	local v1 = s17

	if not v1 then
		return false
	end

	s17 = nil

	local v2 = a2 or v1.result or {
		checked = true,
		won = a1 == true,
		winningLines = {}
	}

	v2.checked = true
	v2.won = a1 == true

	fn52(v2, v1.coreContext)
	Hidden.finalizePaidSpinOutcome(v1.hiddenContext, a1 == true, a3)

	if a1 and v1.hiddenContext and v1.hiddenContext.wave1GuaranteeArmed then
		Hidden.resetDebtAfterWave1Guarantee()
	end

	if not a1 then
		local refundOnFail = econ.spins and econ.spins.refundOnFail or 0

		if refundOnFail and refundOnFail > 0 then
			coins = math.max(0, coins + refundOnFail)

			addCoinPopup(refundOnFail)
		end
	end

	return true
end

function s8()
	if s17 then
		return s39(false, s17.result, "failure")
	end

	if s18 then
		local v1 = s18

		s18 = nil
		s17 = {
			hiddenContext = v1.hiddenContext,
			coreContext = v1.coreContext,
			result = v1.result
		}

		return s39(false, v1.result, "failure")
	end

	return false
end

local function fn53(a1)
	if require("src.game.stone").isSpin(a1) then
		return
	end

	if slot then
		require("src.game.cores").chalice_greed.noteOutcome(a1, fn25(), slot._chaliceGreedSpinKey)
		require("src.game.cores").gold_tooth.noteWin(a1, fn25(), slot._goldToothSpinKey, spinsLeft)
	end

	local v1 = lastSpinWasPaid == true
	local v2 = s18
	local hiddenContext = v2 and v2.hiddenContext or slot and slot._hiddenLuckSpinContext
	local v3 = v1 or v2 ~= nil

	if not v3 and a1 and a1.won and Hidden.noteWin then
		Hidden.noteWin()
	end

	local coreContext = v2 and v2.coreContext or {
		grid = slot and slot.grid,
		waveId = fn25(),
		isPaidSpin = v1,
		isFirstSpin = (spinsInWave or 0) == 0,
		isFirstPaidSpin = v1 and lastSpinWasFirstPaid == true,
		spinIndexInWave = (spinsInWave or 0) + 1,
		paidSpinIndex = lastPaidSpinIndex,
		spinKey = tostring(fn25()) .. ":" .. tostring((spinsInWave or 0) + 1),
		paidCost = lastPaidSpinCost,
		spinCostIncreaseApplied = lastPaidSpinCostIncreaseApplied
	}

	coreContext.grid = slot and slot.grid

	if a1 and a1._coreAutoReroll then
		local okCores, Cores = pcall(require, "src.game.cores")

		if okCores and Cores and Cores.finishSpinModifiers then
			Cores.finishSpinModifiers()
		end

		if v3 then
			s18 = {
				hiddenContext = hiddenContext,
				coreContext = coreContext,
				result = a1
			}
		else
			fn52(a1, coreContext)
		end

		return "autoReroll"
	end

	if a1 and a1.checked and not a1.won then
		local okCores2, Cores2 = pcall(require, "src.game.cores")

		if okCores2 and Cores2 and Cores2.onVisibleSpinLoss then
			s38(Cores2.onVisibleSpinLoss(a1, coreContext))
		end
	end

	if not v3 then
		fn52(a1, coreContext)
	else
		coreContext.isPaidSpin = true
		s17 = {
			hiddenContext = hiddenContext,
			coreContext = coreContext,
			result = a1
		}
		s18 = nil

		if a1 and a1.won then
			local v4 = "natural"

			if a1.wasHiddenLuckCorrection then
				v4 = "correction"
			elseif hiddenContext and hiddenContext.automaticCoreOutcome or a1._corePostEvaluateComplete then
				v4 = "core"
			elseif hiddenContext and hiddenContext.specialGuaranteed then
				v4 = "special"
			end

			s39(true, a1, v4)
		else
			local okCores3, Cores3 = pcall(require, "src.game.cores")

			if okCores3 and Cores3 and Cores3.finishSpinModifiers then
				Cores3.finishSpinModifiers()
			end
		end
	end

	if a1 and a1.won and slot and slot._wave1GuaranteeArmed then
		Hidden.resetDebtAfterWave1Guarantee()
	end

	return "complete"
end

function noteWinPitySpinEnd(a1, a2)
	if not a1 or not a1._winPityTrackWaveId or not WinPity or not WinPity.noteSpinResult then
		return
	end

	if a2 then
		a2._winPityWaveId = a1._winPityTrackWaveId
	end

	WinPity.noteSpinResult(a1._winPityTrackWaveId, a2 and a2.checked and a2.won == true)

	a1._winPityTrackWaveId = nil
end

function addHPPopup(a1)
	table.insert(hpPopups, {
		dur = 1.35,
		t = 0,
		amt = a1
	})
end

local function clamp(val, minVal, maxVal)
	return math.max(minVal, math.min(maxVal, val))
end

function triggerLineHitFX(a1, a2)
	local v1 = tonumber(a1 or 3) or 3
	local lineHitSquash = ui and ui.slot and ui.slot.lineHitSquash or {
		amp = 0.06,
		dur = 0.4
	}

	slotBgSquash.active = true
	slotBgSquash.t = 0
	slotBgSquash.dur = lineHitSquash.dur or 0.4

	local v2 = 1

	if lineHitSquash.ampByLine and type(lineHitSquash.ampByLine) == "table" then
		v2 = tonumber(lineHitSquash.ampByLine[v1] or 1) or 1
	end

	local ampMul = a2 and a2.squash and a2.squash.ampMul or 1
	local durMul = a2 and a2.squash and a2.squash.durMul or 1

	slotBgSquash.amp = (lineHitSquash.amp or 0.06) * v2 * ampMul
	slotBgSquash.dur = math.max(0.01, slotBgSquash.dur * durMul)

	local shake = lineHitSquash.shake or {}

	slotBgJitter.active = true
	slotBgJitter.t = 0

	local durMul2 = a2 and a2.jitter and a2.jitter.durMul or 1
	local freqMul = a2 and a2.jitter and a2.jitter.freqMul or 1

	slotBgJitter.dur = math.max(0.01, (shake.dur or 0.22) * durMul2)
	slotBgJitter.freq = math.max(0.01, (shake.freq or 16) * freqMul)
	slotBgJitter.axis = a2 and a2.jitter and a2.jitter.axis or shake.axis or "xy"

	local v3 = 1

	if shake.byLine and type(shake.byLine) == "table" then
		v3 = tonumber(shake.byLine[v1] or 1) or 1
	end

	local ampMul2 = a2 and a2.jitter and a2.jitter.ampMul or 1

	slotBgJitter.ampPx = (shake.ampPx or 2) * v3 * ampMul2

	local screenShake = lineHitSquash.screenShake or {}
	local v4 = 1

	if screenShake.byLine and type(screenShake.byLine) == "table" then
		v4 = tonumber(screenShake.byLine[v1] or 1) or 1
	end

	local durMul3 = a2 and a2.screenShake and a2.screenShake.durMul or 1
	local freqMul2 = a2 and a2.screenShake and a2.screenShake.freqMul or 1
	local ampMul3 = a2 and a2.screenShake and a2.screenShake.ampMul or 1

	screenLineShake.active = true
	screenLineShake.t = 0
	screenLineShake.dur = math.max(0.01, (screenShake.dur or screenLineShake.dur or 0.16) * durMul3)
	screenLineShake.freq = math.max(0.01, (screenShake.freq or screenLineShake.freq or 22) * freqMul2)
	screenLineShake.axis = a2 and a2.screenShake and a2.screenShake.axis or screenShake.axis or screenLineShake.axis or "xy"
	screenLineShake.ampPx = (screenShake.ampPx or screenLineShake.ampPx or 1.2) * v4 * ampMul3
	screenLineShake.x, screenLineShake.y = 0, 0
end

function love.load(a1)
	local Save
	local startupSave
	if webMenu.startupRuntime then
		Save = require("src.save")
		local accepted
		startupSave, accepted = Save.load()
		if accepted == false then
			startupRejected = true
			print("SLOTBOUND_PAS_STARTUP_REJECTED")
			return
		end
	end
	pcall(function()
		require("src.ui.widgets").shader_warmup.begin()
	end)
	require("src.cpu_cores").set(false)

	if TransitionStress then
		TransitionStress.start()
	end

	if MainMenuLeakMonitor then
		MainMenuLeakMonitor.start()
		MainMenuLeakMonitor.setMenuCountsProvider(function()
			return {
				sfxTimers = ui and ui._sfxTimers and #ui._sfxTimers or 0,
				particles = Mainmenu and Mainmenu.getDebugCounts and Mainmenu.getDebugCounts().particles or 0,
				floatingTexts = Mainmenu and Mainmenu.getDebugCounts and Mainmenu.getDebugCounts().floatingTexts or 0
			}
		end)
	end

	love.graphics.setDefaultFilter("nearest", "nearest", 1)

	if UnitSpawnFX and UnitSpawnFX.load then
		UnitSpawnFX.load()
	end

	love.graphics.setBackgroundColor(0.0392156862745098, 0.0392156862745098, 0.0392156862745098, 1)

	if not webMenu.randseedRelease and s9 ~= nil and StartupSplash and StartupSplash.load then
		StartupSplash.load()
	end

	local function fn122(a2)
		return love.graphics.newImage(a2)
	end

	ui = Config.init()
	_G.ui = ui

	if Mainmenu and Mainmenu.setUI then
		Mainmenu.setUI(ui)
	end

	Save = Save or require("src.save")
	if not webMenu.startupRuntime then startupSave = Save.load() end
	local v1 = Save.reviewPrepare(startupSave)

	RunSaveSlots = RunSave.normalizeSlots(v1 and v1.runSaves or {})

	require("src.game.endless").load(v1 and v1.endless)
	require("src.game.achievements").load(v1 and v1.achievements, v1 and v1.clearedDifficulties)

	if Mainmenu and Mainmenu.setRunSaves then
		Mainmenu.setRunSaves(RunSaveSlots)
	end

	local v2 = fn4(a1)

	if v1 then
		if v1.originite and Mainmenu.setOriginiteAmount then
			Mainmenu.setOriginiteAmount(v1.originite)
		end

		if v1.upgrades and Upgrade.setUpgradeState then
			Upgrade.setUpgradeState(v1.upgrades)
		end

		if Save.isReviewBuild() and Upgrade.ownAll then
			Upgrade.ownAll()
		end

		if v1.unlockedStages and Mainmenu.stageSelect then
			Mainmenu.stageSelect.unlockedStages = v1.unlockedStages
			Mainmenu.stageSelect.newStages = Mainmenu.stageSelect.newStages or {}

			if v1.newStages then
				Mainmenu.stageSelect.newStages = v1.newStages
			else
				for i = 2, 3 do
					if v1.unlockedStages[i] then
						Mainmenu.stageSelect.newStages[i] = true
					end
				end
			end
		end

		if v1.unlockedDifficulties and Mainmenu.stageSelect then
			Mainmenu.stageSelect.unlockedDifficulties = v1.unlockedDifficulties
		end

		if v1.clearedDifficulties and Mainmenu.stageSelect then
			Mainmenu.stageSelect.clearedDifficulties = v1.clearedDifficulties
		end

		if type(v1.originiteFirstReachedGates) == "table" then
			OriginiteFirstReachedGates = v1.originiteFirstReachedGates
		end

		require("src.game.discovery").load(v1.discovery)

		if Save.isReviewBuild() then
			require("src.ui.collection").recordAll()
			require("src.game.endless").seeAll()
		end

		if Upgrade and Upgrade.migrateLegacyTree then
			Upgrade.migrateLegacyTree()
		end

		if v1.settings then
			ui.menuSettings = ui.menuSettings or {}

			if v1.settings.displayMode then
				ui.menuSettings.displayMode = v1.settings.displayMode
			end

			ui.menuSettings.windowScale = tonumber(v1.settings.windowScale)
			ui.menuSettings.fpsCap = tonumber(v1.settings.fpsCap)

			require("src.game.combat").battle_speed.setPreferred(v1.settings.battleSpeed)

			if v1.settings.masterVolume then
				ui.menuSettings.masterVolume = v1.settings.masterVolume
			end

			if v1.settings.sfxVolume then
				ui.menuSettings.sfxVolume = v1.settings.sfxVolume
			end

			ui.menuSettings.battleSfxVolume = v1.settings.battleSfxVolume or v1.settings.sfxVolume or 1

			if v1.settings.bgmVolume then
				ui.menuSettings.bgmVolume = v1.settings.bgmVolume
			end

			if v1.settings.language then
				ui.menuSettings.language = v1.settings.language
				_G.currentGameLang = v1.settings.language
			end

			if v1.settings.tutorialEnabled ~= nil then
				ui.menuSettings.tutorialEnabled = v1.settings.tutorialEnabled == true
			end

			if v1.settings.vsyncEnabled ~= nil then
				ui.menuSettings.vsyncEnabled = v1.settings.vsyncEnabled == true
			end

			if v1.settings.screenShake ~= nil then
				ui.menuSettings.screenShake = v1.settings.screenShake == true
			end

			ui.menuSettings.cpuStability = v1.settings.cpuStability == true

			require("src.cpu_cores").set(ui.menuSettings.cpuStability)

			if applyVSyncSetting then
				applyVSyncSetting()
			end

			require("src.presentation_pacer").setFrameCap(ui.menuSettings.fpsCap)

			if love.audio and love.audio.setVolume then
				love.audio.setVolume(ui.menuSettings.masterVolume or 1)
			end
		end
	else
		ui.menuSettings = ui.menuSettings or {}
		ui.menuSettings.displayMode = "borderless"
	end

	ui.menuSettings = ui.menuSettings or {}

	if not ui.menuSettings.language then
		ui.menuSettings.language = v2
	end

	if Controller and Controller.init then
		Controller.init(v1 and v1.settings and v1.settings.controls)
	end

	_G.currentGameLang = ui.menuSettings.language or v2 or "en"

	if Config and Config.reloadLanguageFonts then
		Config.reloadLanguageFonts(ui)
	end

	if Render2 and Render2.reloadLanguageFonts then
		Render2.reloadLanguageFonts(ui)
	end

	if Upgrade and Upgrade.reloadLanguageFonts then
		Upgrade.reloadLanguageFonts(ui)
	end

	if Mainmenu and Mainmenu.reloadFonts then
		Mainmenu.reloadFonts()
	end

	econ = Constants.economy or {}
	coins = fn12()
	jungsu = Upgrade and Upgrade.getStartEssenceBonus and Upgrade.getStartEssenceBonus() or 0
	displayJungsu = jungsu
	jungsuAnim.accum = 0
	spinsInWave = 0
	spinsLeft = 6
	paidBought = 0
	paidSpinsInWave = 0
	spinCost = econ and econ.spins and econ.spins.paidStartCost or 100
	spinCostStep = econ and econ.spins and econ.spins.paidCostStep or 50
	lastSpinWasPaid = false
	lastSpinWasFirstPaid = false
	lastPaidSpinCost = 0
	lastPaidSpinCoinsBefore = 0
	lastPaidSpinIndex = 0
	lastPaidSpinCostIncreaseApplied = 0
	lastSpinWasFirstPaid = false
	freeSpinCredits = 0
	nudgeSpinDiscountPending = false
	spinCount = 0
	coreSelectionsMade = 0
	coreFreeRerollsRemaining = math.max(0, math.floor(tonumber(fn15()) or 0))

	clearSessionNumberEffects()

	if ui then
		ui._coreSelectRerollCost = nil
	end

	s30 = {
		spins = 0,
		won = false,
		active = true
	}

	Hidden.reset()

	if GradeFloor and GradeFloor.reset then
		GradeFloor.reset()
	end

	_G.__hiddenLuckDebug = Hidden.getState()
	s17 = nil
	s18 = nil
	phase = "menu"

	if waveTimer then
		waveTimer.t = 0
		waveTimer.state = "countdown"
		waveTimer.fadeT = 0
		waveTimer.appearT = 0
	end

	ui.pauseOverlayState = {
		settingsMode = false,
		v = 0,
		active = false,
		y = ui and ui.pauseOverlay and ui.pauseOverlay.hiddenY or -(ui and ui.virtual and ui.virtual.H or 128)
	}

	if ui._preSpinSeq then
		ui._preSpinSeq = nil
	end

	local okCores, Cores = pcall(require, "src.game.cores")

	if okCores and Cores and Cores.reset then
		Cores.reset()
	end

	ui.jungsuBalance = displayJungsu
	ui.jungsuBalanceTarget = jungsu

	local slotBlink = ui and ui.slotBlink or nil

	if slotBlink then
		s22.enabled = slotBlink.enabled ~= false

		if tonumber(slotBlink.speedHz or 0) and slotBlink.speedHz > 0 then
			s22.speedHz = slotBlink.speedHz
		end

		if tonumber(slotBlink.minAlpha or 0) then
			s22.minAlpha = slotBlink.minAlpha
		end

		if tonumber(slotBlink.maxAlpha or 0) then
			s22.maxAlpha = slotBlink.maxAlpha
		end

		if slotBlink.color and type(slotBlink.color) == "table" then
			s22.color = slotBlink.color
		end
	end

	if coreBgAnim and ui and ui.coreBackground and ui.coreBackground.riseDur then
		coreBgAnim.riseDur = ui.coreBackground.riseDur
	end

	if ui and ui.coreBackgroundNumber then
		if ui.coreBackgroundNumber.slideDur then
			coreNumAnim.slideDur = ui.coreBackgroundNumber.slideDur
		end

		if ui.coreBackgroundNumber.fromX then
			coreNumAnim.fromX = ui.coreBackgroundNumber.fromX
		else
			coreNumAnim.fromX = -32
		end

		if ui.coreBackgroundNumber.startAfter then
			coreNumAnim.startAfter = ui.coreBackgroundNumber.startAfter
		end

		if ui.coreBackgroundNumber.startDelay then
			coreNumAnim.startDelay = ui.coreBackgroundNumber.startDelay
		end

		coreNumAnim.x = coreNumAnim.fromX or -ui.virtual.W
	else
		coreNumAnim.fromX = -32
		coreNumAnim.x = coreNumAnim.fromX
	end

	if ui and ui.font then
		love.graphics.setFont(ui.font)
	end

	ui.infoOverlayState = ui.infoOverlayState or {
		v = 0,
		y = ui and ui.infoOverlay and ui.infoOverlay.hiddenY or -(ui and ui.virtual and ui.virtual.H or 128)
	}
	ui.itemInfoOverlayState = ui.itemInfoOverlayState or {
		v = 0,
		y = ui and ui.itemInfoOverlay and ui.itemInfoOverlay.hiddenY or -(ui and ui.virtual and ui.virtual.H or 128)
	}
	ui.shopOverlayState = ui.shopOverlayState or {
		v = 0,
		y = ui and ui.infoOverlay and ui.infoOverlay.hiddenY or -(ui and ui.virtual and ui.virtual.H or 128)
	}
	ui.pauseOverlayState = ui.pauseOverlayState or {
		settingsMode = false,
		v = 0,
		active = false,
		y = ui and ui.pauseOverlay and ui.pauseOverlay.hiddenY or -(ui and ui.virtual and ui.virtual.H or 128)
	}

	local v3 = "src/sprites/background/cursor.png"
	local v4 = love.system and love.system.getOS and love.system.getOS() or nil

	if love.filesystem.getInfo(v3) then
		cursorImage = fn122(v3)

		cursorImage:setFilter("nearest", "nearest")

		if v4 == "Linux" and love.image and love.image.newImageData then
			local ok, res = pcall(love.image.newImageData, v3)

			if ok and res then
				_linuxGameCursorImageData = res
				_linuxGameCursorAppliedScale = nil
			end
		end

		if v4 == "OS X" then
			pcall(function()
				if love.mouse.newCursor and love.image then
					local imgData = love.image.newImageData(16, 16)

					_blankCursor = love.mouse.newCursor(imgData, 0, 0)
				end
			end)
		end

		if _blankCursor then
			pcall(love.mouse.setCursor, _blankCursor)
		end

		love.mouse.setVisible(false)

		local width = cursorImage:getWidth()
		local height = cursorImage:getHeight()
		local v5
		local v6

		if ui and ui.cursor then
			v5 = ui.cursor.hotspotX
			v6 = ui.cursor.hotspotY
		end

		if v5 == nil or v6 == nil then
			v5 = math.floor((width - 1) / 2)
			v6 = math.floor((height - 1) / 2)
			v5 = v5 - 2

			if v5 < 0 then
				v5 = 0
			end

			if v5 > width - 1 then
				v5 = width - 1
			end
		end

		cursorHotspotX = v5
		cursorHotspotY = v6
		ui.cursor = ui.cursor or {}
		ui.cursor.spriteW = width
		ui.cursor.spriteH = height

		if ui.cursor.hotspotX == nil then
			ui.cursor.hotspotX = v5
		end

		if ui.cursor.hotspotY == nil then
			ui.cursor.hotspotY = v6
		end

		if v4 == "Linux" and _linuxGameCursorImageData then
			cursorImage = nil

			if applyLinuxGameCursorHardware then
				applyLinuxGameCursorHardware()
			end
		end
	else
		love.mouse.setVisible(true)
	end

	ui.firemanShake = ui.firemanShake or {
		jx = 0,
		dur = 0,
		t = 0,
		freq = 18,
		ampPx = 2,
		active = false
	}

	local heartShake = ui.heartShake or {}

	s25.active = false
	s25.t = 0
	s25.dur = heartShake.dur or s25.dur
	s25.ampPx = heartShake.ampPx or s25.ampPx
	s25.freq = heartShake.freq or s25.freq
	s25.jx = 0
	canvas = select(1, GameplayCanvas.ensure(nil, ui.virtual.W, ui.virtual.H, screenScale, true))

	if not canvas then
		canvas = love.graphics.newCanvas(ui.virtual.W, ui.virtual.H)

		canvas:setFilter("nearest", "nearest")
	end

	_G.__slotGameplayCanvasDensity = GameplayCanvas.getDensity(canvas)
	slotBgAnim.y = -ui.virtual.H
	slotBgAnim.t = 0
	slotBgAnim.state = "drop"
	slotBgAnim._dropSfxPlayed = nil

	triggerSlotDropSound()

	coreBgAnim.y = ui.virtual.H
	coreBgAnim.t = 0
	coreBgAnim.state = "wait"
	coreNumAnim.x = -ui.virtual.W
	coreNumAnim.t = 0
	coreNumAnim.state = "wait"
	s24.y = -ui.virtual.H
	s24.t = 0
	s24.state = "wait"
	ui.slot = ui.slot or {}
	ui.slot.bgAnimX = 0
	ui.slot.bgAnimY = slotBgAnim.y or -ui.virtual.H

	local v7 = "src/sprites/background/mainbackground/mainbackground.png"

	if love.filesystem.getInfo(v7) then
		backgroundMainImage = fn122(v7)

		backgroundMainImage:setFilter("nearest", "nearest")
	end

	local v8 = "src/sprites/background/menu/settingbar.png"

	if love.filesystem.getInfo(v8) then
		backgroundSettingBarImage = fn122(v8)

		backgroundSettingBarImage:setFilter("nearest", "nearest")
	end

	local v9 = "src/sprites/background/mainbackground/mainbackgroundpaper.png"

	if love.filesystem.getInfo(v9) then
		backgroundMainPaperImage = fn122(v9)

		backgroundMainPaperImage:setFilter("nearest", "nearest")

		local ok2, res2 = pcall(love.image.newImageData, v9)

		if ok2 and res2 and AlphaRayGlow then
			local absorb = ui and ui.battle and ui.battle.absorb or ui and ui.absorb or {}
			local ok3, res3 = pcall(AlphaRayGlow.buildDistanceImage, res2, ui.virtual.W, ui.virtual.H, 32, absorb.outlineAlphaThreshold or 0.01)

			if ok3 then
				backgroundMainPaperGlowDistanceImage = res3
			end
		end
	end

	local v10 = "src/sprites/background/button/itempanel.png"

	if love.filesystem.getInfo(v10) then
		backgroundItemPanelImage = fn122(v10)

		backgroundItemPanelImage:setFilter("nearest", "nearest")

		local ok4, res4 = pcall(love.image.newImageData, v10)

		if ok4 and res4 then
			backgroundItemPanelData = res4
		end
	end

	local v11 = "src/sprites/background/button/itempanelbroken.png"

	if love.filesystem.getInfo(v11) then
		backgroundItemPanelBrokenImage = fn122(v11)

		backgroundItemPanelBrokenImage:setFilter("nearest", "nearest")
	end

	_stonePassivePanelShader = love.graphics.newShader("      extern vec3 cIn1;\n      extern vec3 cOut1;\n      extern vec3 cIn2;\n      extern vec3 cOut2;\n      vec4 effect(vec4 color, Image tex, vec2 texture_coords, vec2 screen_coords) {\n          vec4 texColor = Texel(tex, texture_coords);\n          vec3 c = texColor.rgb;\n          float d1 = distance(c, cIn1);\n          float d2 = distance(c, cIn2);\n          if (d1 < 0.05) { return color * vec4(cOut1, texColor.a); }\n          if (d2 < 0.05) { return color * vec4(cOut2, texColor.a); }\n          return color * texColor;\n      }\n    ")

	local v12 = "src/sprites/background/button/itempanelshadow.png"

	if love.filesystem.getInfo(v12) then
		backgroundItemPanelShadowImage = fn122(v12)

		backgroundItemPanelShadowImage:setFilter("nearest", "nearest")
	end

	local v13 = "src/sprites/background/button/itempanelshadowuncommon.png"

	if love.filesystem.getInfo(v13) then
		backgroundItemPanelShadowUncommonImage = fn122(v13)

		backgroundItemPanelShadowUncommonImage:setFilter("nearest", "nearest")
	end

	require("src.ui.widgets").item_panel_style.loadShadows(fn122)

	local v14 = "src/sprites/background/button/chracterpanel.png"

	if love.filesystem.getInfo(v14) then
		backgroundCharacterPanelImage = fn122(v14)

		backgroundCharacterPanelImage:setFilter("nearest", "nearest")

		local ok5, res5 = pcall(love.image.newImageData, v14)

		if ok5 and res5 then
			backgroundCharacterPanelData = res5
		end
	end

	local v15 = "src/sprites/background/button/itempanelcooltime.png"

	if love.filesystem.getInfo(v15) then
		backgroundItemPanelCooltimeImage = fn122(v15)

		backgroundItemPanelCooltimeImage:setFilter("nearest", "nearest")

		local ok6, res6 = pcall(love.image.newImageData, v15)

		if ok6 and res6 then
			backgroundItemPanelCooltimeData = res6

			local width2 = res6:getWidth()
			local height2 = res6:getHeight()
			local v16 = 0.05
			local v17 = height2
			local v18 = -1
			local v19 = {}

			for j = 0, height2 - 1 do
				local v20 = false
				local count = 0
				local list = {}

				while count < width2 do
					local pxR, pxG, pxB, pxA = res6:getPixel(count, j)

					if not pxA or not (v16 < pxA) then
						count = count + 1
					else
						v20 = true

						local v21 = count

						count = count + 1

						while count < width2 do
							local pxR2, pxG2, pxB2, pxA2 = res6:getPixel(count, j)

							if not pxA2 or not (v16 < pxA2) then
								break
							end

							count = count + 1
						end

						local v22 = count - 1

						table.insert(list, {
							start = v21,
							finish = v22
						})
					end
				end

				if v20 then
					if j < v17 then
						v17 = j
					end

					if v18 < j then
						v18 = j
					end

					v19[j] = {
						segments = list
					}
				end
			end

			if v17 <= v18 and v17 >= 0 and v18 < height2 then
				backgroundItemPanelCooltimeBBox = {
					top = v17,
					bottom = v18,
					height = v18 - v17 + 1
				}

				local list2 = {}

				for k = v17, v18 do
					local v23 = v19[k]

					if v23 and v23.segments and #v23.segments > 0 then
						v23.y = k

						table.insert(list2, v23)
					end
				end

				backgroundItemPanelCooltimeRowSpans = list2
			end
		end
	end

	local v24 = "src/sprites/background/mainbackground/mainbackgroundpaperfront.png"

	if love.filesystem.getInfo(v24) then
		backgroundMainPaperFrontImage = fn122(v24)

		backgroundMainPaperFrontImage:setFilter("nearest", "nearest")
	end

	local v25 = "src/sprites/background/mainbackground/shopbackground.png"

	if love.filesystem.getInfo(v25) then
		backgroundShopBackgroundImage = fn122(v25)

		backgroundShopBackgroundImage:setFilter("nearest", "nearest")
	end

	local v26 = "src/sprites/background/mainbackground/shopbackgroundinvenbackground.png"

	if love.filesystem.getInfo(v26) then
		backgroundShopInvenBackgroundImage = fn122(v26)

		backgroundShopInvenBackgroundImage:setFilter("nearest", "nearest")
	end

	local v27 = {
		"src/sprites/background/mainbackground/shopkeeper.png",
		"sprites/background/mainbackground/shopkeeper.png"
	}
	local v28

	for i2, item in ipairs(v27) do
		if love.filesystem.getInfo(item) then
			local ok7, res7 = pcall(fn122, item)

			if ok7 and res7 then
				v28 = res7

				break
			end
		end
	end

	if v28 then
		v28:setFilter("nearest", "nearest")

		local width3 = v28:getWidth()
		local height3 = v28:getHeight()
		local v29 = 63
		local v30 = 68
		local v31 = 4
		local v32 = {}

		for i3 = 1, v31 do
			v32[i3] = love.graphics.newQuad((i3 - 1) * v29, 0, v29, v30, width3, height3)
		end

		shopkeeper = {
			image = v28,
			frameW = v29,
			frameH = v30,
			frameCount = v31,
			quads = v32,
			anim = {
				frame = 1,
				t = 0
			}
		}
	end

	local v33 = "src/sprites/background/mainbackground/shopbackgroundinfobackground.png"

	if love.filesystem.getInfo(v33) then
		backgroundShopInfoBackgroundImage = fn122(v33)

		backgroundShopInfoBackgroundImage:setFilter("nearest", "nearest")
	end

	local v34 = "src/sprites/background/mainbackground/stonequestbackground.png"

	if love.filesystem.getInfo(v34) then
		backgroundStoneQuestBackgroundImage = fn122(v34)

		backgroundStoneQuestBackgroundImage:setFilter("nearest", "nearest")
	end

	local v35 = "src/sprites/background/mainbackground/corebackground.png"

	if love.filesystem.getInfo(v35) then
		backgroundCoreImage = fn122(v35)

		backgroundCoreImage:setFilter("nearest", "nearest")
	end

	local v36 = "src/sprites/background/mainbackground/corebackgroundnumber.png"

	if love.filesystem.getInfo(v36) then
		backgroundCoreNumberImage = fn122(v36)

		backgroundCoreNumberImage:setFilter("nearest", "nearest")
	else
		local v37 = "src/sprites/background/mainbackground/corebackground number.png"

		if love.filesystem.getInfo(v37) then
			backgroundCoreNumberImage = fn122(v37)

			backgroundCoreNumberImage:setFilter("nearest", "nearest")
		end
	end

	local v38 = "src/sprites/background/mainbackground/slotbackground.png"

	if love.filesystem.getInfo(v38) then
		backgroundSlotImage = fn122(v38)

		backgroundSlotImage:setFilter("nearest", "nearest")
	end

	local v39 = "src/sprites/background/mainbackground/slotbackgroundcolourfilter.png"

	if love.filesystem.getInfo(v39) then
		backgroundSlotColourFilterImage = fn122(v39)

		backgroundSlotColourFilterImage:setFilter("nearest", "nearest")
	end

	local v40 = "src/sprites/background/mainbackground/slotrope.png"

	if love.filesystem.getInfo(v40) then
		backgroundSlotRopeImage = fn122(v40)

		backgroundSlotRopeImage:setFilter("nearest", "nearest")
	end

	local v41 = "src/sprites/background/mainbackground/slotshadow.png"

	if love.filesystem.getInfo(v41) then
		backgroundSlotShadowImage = fn122(v41)

		backgroundSlotShadowImage:setFilter("nearest", "nearest")
	end

	local v42 = "src/sprites/background/mainbackground/slotleftbackground.png"

	if love.filesystem.getInfo(v42) then
		backgroundSlotLeftImage = fn122(v42)

		backgroundSlotLeftImage:setFilter("nearest", "nearest")
	end

	local v43 = {
		"src/sprites/background/mainbackground/symbolodds.png.png",
		"src/sprites/background/mainbackground/symbolodds.png"
	}

	for i4, item2 in ipairs(v43) do
		if love.filesystem.getInfo(item2) then
			backgroundSymbolOddsImage = fn122(item2)

			backgroundSymbolOddsImage:setFilter("nearest", "nearest")

			break
		end
	end

	local v44 = "src/sprites/background/mainbackground/monsterbody.png"

	if love.filesystem.getInfo(v44) then
		backgroundMonsterBodyImage = fn122(v44)

		backgroundMonsterBodyImage:setFilter("nearest", "nearest")
	end

	local v45 = "src/sprites/background/mainbackground/monsterheadshadow.png"

	if love.filesystem.getInfo(v45) then
		backgroundMonsterHeadShadowImage = fn122(v45)

		backgroundMonsterHeadShadowImage:setFilter("nearest", "nearest")
	end

	local v46 = "src/sprites/background/mainbackground/monsterhead.png"

	if love.filesystem.getInfo(v46) then
		backgroundMonsterHeadImage = fn122(v46)

		backgroundMonsterHeadImage:setFilter("nearest", "nearest")

		local ok8, res8 = pcall(love.image.newImageData, v46)

		if ok8 then
			backgroundMonsterHeadData = res8
		end
	end

	local v47 = "src/sprites/background/mainbackground/monsterheadlaugh.png"

	if love.filesystem.getInfo(v47) then
		backgroundMonsterHeadLaughImage = fn122(v47)

		backgroundMonsterHeadLaughImage:setFilter("nearest", "nearest")

		local ok9, res9 = pcall(love.image.newImageData, v47)

		if ok9 then
			backgroundMonsterHeadLaughData = res9
		end
	end

	local headLaugh = ui and ui.monster and ui.monster.headLaugh or {}

	monsterHeadAnim = {
		t = 0,
		mode = "idle",
		dur = headLaugh.dur or 0.7,
		ampPx = headLaugh.ampPx or 2,
		freq = headLaugh.freq or 4
	}

	local v48 = "src/sprites/background/mainbackground/monstereyeshine.png"

	if love.filesystem.getInfo(v48) then
		backgroundMonsterEyeShineImage = fn122(v48)

		backgroundMonsterEyeShineImage:setFilter("nearest", "nearest")
	end

	require("src.ui.flow").machine_select.adopt("nudge", {
		slot = backgroundSlotImage,
		left = backgroundSlotLeftImage,
		body = backgroundMonsterBodyImage,
		head = backgroundMonsterHeadImage,
		headData = backgroundMonsterHeadData,
		laugh = backgroundMonsterHeadLaughImage,
		laughData = backgroundMonsterHeadLaughData,
		shadow = backgroundMonsterHeadShadowImage
	})

	if ui and ui.monster and ui.monster.eyesShine then
		local eyesShine = ui.monster.eyesShine

		s29.dur = eyesShine.dur or s29.dur
		s29.scaleFrom = eyesShine.scaleFrom ~= nil and eyesShine.scaleFrom or s29.scaleFrom
		s29.scaleTo = eyesShine.scaleTo ~= nil and eyesShine.scaleTo or s29.scaleTo
		s29.fadeIn = eyesShine.fadeIn ~= nil and eyesShine.fadeIn or s29.fadeIn
	end

	local v49 = "src/sprites/background/mainbackground/wavecounter.png"

	if love.filesystem.getInfo(v49) then
		backgroundWaveCounterImage = fn122(v49)

		backgroundWaveCounterImage:setFilter("nearest", "nearest")
	end

	local v50 = "src/sprites/background/mainbackground/firemanbackground.png"

	if love.filesystem.getInfo(v50) then
		backgroundFiremanBgImage = fn122(v50)

		backgroundFiremanBgImage:setFilter("nearest", "nearest")

		local ok10, res10 = pcall(love.image.newImageData, v50)

		if ok10 and res10 then
			backgroundFiremanBgData = res10
		end
	end

	local v51 = "src/sprites/background/mainbackground/fireman.png"

	if love.filesystem.getInfo(v51) then
		firemanSpriteImage = fn122(v51)

		firemanSpriteImage:setFilter("nearest", "nearest")

		local ok11, res11 = pcall(love.image.newImageData, v51)

		if ok11 and res11 then
			firemanSpriteImageData = res11
		end

		local width4 = firemanSpriteImage:getWidth()
		local height4 = firemanSpriteImage:getHeight()
		local v52 = 20
		local v53 = 20

		if width4 > 0 and height4 > 0 then
			local v54 = math.max(1, math.floor(width4 / v52))
			local v55 = math.max(1, math.floor(height4 / v53))

			fireman = {
				image = firemanSpriteImage,
				frameW = v52,
				frameH = v53,
				rows = {},
				anim = {
					frame = 1,
					name = "offidle",
					t = 0
				},
				animations = {
					offidle = {
						loop = true,
						row = 1,
						frames = 1,
						speed = 0.2
					},
					on = {
						loop = false,
						row = 2,
						frames = 5,
						speed = 0.1
					},
					onidle = {
						loop = true,
						row = 3,
						frames = 5,
						speed = 0.12
					},
					off = {
						loop = false,
						row = 4,
						frames = 5,
						speed = 0.1
					}
				}
			}

			for i5 = 1, v55 do
				fireman.rows[i5] = {}

				for i6 = 1, v54 do
					local quad = love.graphics.newQuad((i6 - 1) * v52, (i5 - 1) * v53, v52, v53, width4, height4)

					table.insert(fireman.rows[i5], quad)
				end
			end
		end
	end

	updateScreenScale()

	if not webMenu.enabled and SlotPopupTextAtlas and SlotPopupTextAtlas.prewarm then
		pcall(SlotPopupTextAtlas.prewarm)
	end

	if (love.system and love.system.getOS and love.system.getOS() or nil) == "Windows" then
		local v56 = false

		pcall(function()
			if masterCanvas then
				love.graphics.push("all")

				v56 = true

				fn9(true)
				love.graphics.stencil(function()
					love.graphics.rectangle("fill", 0, 0, 1, 1)
				end, "replace", 1)
				love.graphics.setStencilTest()
				love.graphics.setCanvas()
			end
		end)
		pcall(love.graphics.setStencilTest)
		pcall(love.graphics.setCanvas)

		if v56 then
			pcall(love.graphics.pop)
		end

		if Render2 and Render2.prepareWaveStartResources then
			pcall(Render2.prepareWaveStartResources, ui)
		end
	end

	loadedAssets = Assets.load()

	if Mainmenu and Mainmenu.setAssets then
		Mainmenu.setAssets(loadedAssets)
	end

	if loadedAssets and loadedAssets.audio and ui and ui.menuSettings then
		require("src.audio.procedural_audio").applyVolumes(loadedAssets, ui)
	end

	if loadedAssets then
		loadedAssets.ui = loadedAssets.ui or {}
		loadedAssets.ui.firemanBackground = backgroundFiremanBgImage
		loadedAssets.ui.firemanBackgroundData = backgroundFiremanBgData

		require("src.ui.widgets").sprite_mask.opaqueCentre(backgroundFiremanBgData, 0.05)
	end

	slot = Slot.new(ui)

	slot:initGrid()

	slot.onNudgeComplete = handleNudgeComplete
	slot.onTricksterCubeComplete = handleTricksterCubeComplete
	slot.onBlastComplete = handleBlastComplete
	slot.onBlastBurst = handleBlastBurst
	slot.onDoubleLedgerCascadeComplete = handleDoubleLedgerCascadeComplete
	slot.onWitchTorchComplete = handleWitchTorchComplete
	slot.onWitchTorchBurn = __slotWitchTorchBurn
	slot.onDoubleLedgerDropImpact = handleDoubleLedgerDropImpact
	slot.reelStopSfx = loadedAssets and loadedAssets.audio and loadedAssets.audio.reelStop
	battlefield = Battlefield.new(ui)
	ui.battlefield = battlefield

	if _G.Render2 and _G.Render2.resetDpsWindow then
		_G.Render2.resetDpsWindow(ui, battlefield)
	end

	battlefield.assets = loadedAssets
	battlefield.waveTimer = waveTimer

	function battlefield.onCoinEvent(a2)
		local amount = a2 and a2.amount or 0

		if amount ~= 0 then
			coins = math.max(0, coins + amount)
		end

		addCoinPopup(amount)
	end

	function battlefield.onSymbolsChange(a2, a3, a4, a5, a6, a7, a8, a9)
		if Quest and Quest.onUnitsChange then
			Quest.onUnitsChange(a2)
		end

		if Quest and Quest.onUniqueUnitsChange then
			Quest.onUniqueUnitsChange(a3)
		end

		if Quest and Quest.onRosterAbsorbChange then
			Quest.onRosterAbsorbChange(a4)
		end

		if Quest and Quest.onMaxImprintsChange then
			Quest.onMaxImprintsChange(a5)
		end

		if Quest and Quest.onMaxRankChange then
			Quest.onMaxRankChange(a6)
		end

		if Quest and Quest.onMaxAbsorbedUniqueSymbolsChange then
			Quest.onMaxAbsorbedUniqueSymbolsChange(a7)
		end

		if Quest and Quest.onRosterCompositionChange then
			Quest.onRosterCompositionChange(a8, a9)
		end
	end

	function battlefield.onAbsorb(a2)
		if Tutorial and Tutorial.onAbsorbCompleted then
			Tutorial.onAbsorbCompleted(ui, a2)
		end

		local okCores2, Cores2 = pcall(require, "src.game.cores")

		if okCores2 and Cores2 and Cores2.onAbsorb then
			local v57 = Cores2.onAbsorb({
				waveId = fn25(),
				info = a2
			})

			s38(v57)
		end

		local v58, v59 = getAbsorbRandomOptionRewards(a2 and a2.victim)
		local v60 = v58

		if v60 > 0 then
			jungsu = (jungsu or 0) + v60
			ui.jungsuBalanceTarget = jungsu

			if Quest and Quest.onEssenceChange then
				Quest.onEssenceChange(jungsu)
			end

			addJungsuPopup(v60)
		end

		if Quest and Quest.onAbsorb then
			Quest.onAbsorb()
		end

		if v59 > 0 then
			coins = (coins or 0) + v59
			ui.coinsBalanceTarget = coins

			addCoinPopup(v59)
		end
	end

	function battlefield.onWaveEnd(opts)
		local wave = econ and econ.wave or {}
		local baseClear = wave.baseClear or 0
		local fastClearBonusMax = wave.fastClearBonusMax or 0
		local fastClearTime = wave.fastClearTime or 20
		local survivalBonusMax = wave.survivalBonusMax or 0
		local condolenceOnFail = wave.condolenceOnFail or 0
		local victory = opts and opts.victory
		local id = tonumber(opts and opts.waveId or battlefield and battlefield.wave and battlefield.wave.id or 0) or 0
		local duration = opts and opts.duration or 0
		local allyDeaths = opts and opts.allyDeaths or 0

		if Quest and Quest.onWaveEnd then
			Quest.onWaveEnd(opts)
		end

		awardOriginiteForGate(opts)
		fn22(opts)

		ui._lastWaveEndJungsuWaveId = ui._lastWaveEndJungsuWaveId or -1

		if id ~= (ui._lastWaveEndJungsuWaveId or -1) then
			local v57 = 1

			if victory then
				if id % 10 == 0 then
					v57 = v57 + 5
				elseif id % 10 == 5 then
					v57 = v57 + 3
				end
			end

			if v57 > 0 then
				jungsu = (jungsu or 0) + v57
				ui.jungsuBalanceTarget = jungsu

				if Quest and Quest.onEssenceChange then
					Quest.onEssenceChange(jungsu)
				end

				addJungsuPopup(v57)
			end

			ui._lastWaveEndJungsuWaveId = id
		end

		local total2 = 0

		if not victory then
			total2 = total2 + condolenceOnFail

			if battlefield and not battlefield.gameOver then
				total2 = total2 + math.max(0, tonumber(fn14()) or 0)
			end
		else
			total2 = total2 + baseClear
			total2 = total2 + (Upgrade and Upgrade.getWinGoldBonus and Upgrade.getWinGoldBonus() or 0)

			if fastClearBonusMax > 0 and fastClearTime > 0 then
				local v58 = 1 - math.max(0, math.min(fastClearTime, duration)) / fastClearTime

				total2 = total2 + math.floor(fastClearBonusMax * v58 + 0.5)
			end

			if survivalBonusMax > 0 then
				local v59 = 1 - math.max(0, math.min(1, allyDeaths / 3))

				total2 = total2 + math.floor(survivalBonusMax * v59 + 0.5)
			end
		end

		local v60 = total2 + require("src.game.endless").takeWaveGold(battlefield)

		if v60 ~= 0 then
			coins = math.max(0, coins + v60)
		end

		if v60 ~= 0 then
			addCoinPopup(v60)
		end

		local okCores2, Cores2 = pcall(require, "src.game.cores")

		if okCores2 and Cores2 and type(Cores2.getActive) == "function" then
			local v61 = Cores2.getRuntimeActive and Cores2.getRuntimeActive(fn25()) or {}
			local v62 = false

			for i7, item3 in ipairs(v61 or {}) do
				if item3 and item3.key == "Triggerchest" then
					v62 = true

					break
				end
			end

			if v62 then
				freeSpinCredits = 1
			end
		end

		local v63 = 400

		coins = math.max(0, coins + v63)

		addCoinPopup(v63)
		require("src.game.stone").reopenAfterBoss(ui, battlefield, opts)
		require("src.game.endless").onWaveEnd(battlefield, opts)
		require("src.game.achievements").onWaveEnd(battlefield, opts)

		if Tutorial and Tutorial.onWaveEnded then
			Tutorial.onWaveEnded(ui, opts, v60 + 400)
		end

		fn47()

		phase = "spin"
		prepIdleT = 0
		uiLocked = false

		if waveTimer then
			waveTimer.t = 0
			waveTimer.state = "countdown"
			waveTimer.fadeT = 0
			waveTimer.appearT = 0
		end

		markRunClearedIfFinalWave(opts)

		if battlefield and battlefield.gameOver and not battlefield.gameClear then
			clearRunSaveForStage(battlefield.stage or battlefield.currentStage or CurrentStage or 1)

			if s11 then
				s11({
					captureRun = false
				})
			end
		end

		if battlefield and battlefield.gameOver then
			__slotSettleRunOriginite()
			__slotSavePasTerminal()
		end
		if __slotAutoPasWaveActive and not battlefield.gameOver and not battlefield.gameClear
			and (webMenu.writable or webMenu.writeSmoke and victory and id == 1 and battlefield.stage == 1) then
			s11({ webCheckpointTracer = true })
		end
	end

	tooltip = Tooltip.new(ui)
	tooltip.battlefield = battlefield
	ui.tooltip = tooltip
	battlefield.rosterSymbols = {}
	battlefield.rosterUnits = {}
	battlefield.awakeningVersion = 10
	battlefield.waves = {}
	battlefield.waveId = 1
	battlefield.mode = "spin"
	battlefield.gameOver = false
	battlefield.gameClear = false
	battlefield.clearWaveTarget = nil
	battlefield.clearRewardGranted = false
	battlefield.originiteEarnedThisRun = 0
	battlefield.originitePending = 0
	battlefield.originiteGateWins, battlefield.originiteDefeatShare = 0
	battlefield._shopDiscountUsed = nil
	battlefield._earlyBaseShieldUsed = false
	battlefield._comebackGuaranteedSpinUsed = false
	battlefield._comebackGuaranteedSpinPending = false
	slot.onPreRevealOutcome = fn35
	slot.onPostEvaluate = fn37

	function slot.onCopycapImpact()
		if triggerCopycapImpactFX then
			triggerCopycapImpactFX()
		end
	end

	function slot.onWin(slotMachine)
		if not slotMachine or not slotMachine.won or not slotMachine.winningLines then
			return
		end

		if not require("src.game.stone").isSpin(slotMachine) and Quest and Quest.onSlotWin then
			Quest.onSlotWin(slotMachine)
		end

		if not require("src.game.stone").isSpin(slotMachine) and slot._spinInitiatedNearBattleStart and Quest and Quest.onClutchWin then
			Quest.onClutchWin()
		end

		local newWinningLines = slotMachine.newWinningLines or slotMachine.winningLines

		if not newWinningLines or #newWinningLines == 0 then
			return
		end

		local v57 = {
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
		}
		local grid = slot.grid or slotMachine.grid
		local list3 = {}

		if grid then
			for i7, newWinningLine in ipairs(newWinningLines) do
				local v58 = v57[newWinningLine]

				if v58 then
					local sA = grid[v58[1][1]][v58[1][2]]
					local sB = grid[v58[2][1]][v58[2][2]]
					local sC = grid[v58[3][1]][v58[3][2]]
					local symbolsByLine = slotMachine.symbolsByLine and slotMachine.symbolsByLine[newWinningLine] or matchLineSymbols(sA, sB, sC)

					if symbolsByLine then
						table.insert(list3, {
							lineId = newWinningLine,
							sym = symbolsByLine
						})
					end
				end
			end
		end

		if slotMachine._burstberry then
			list3 = {
				{
					lineId = 0,
					sym = slotMachine.symbol,
					baseCount = slotMachine._burstberryBaseCount or 2
				}
			}
		end

		if #list3 == 0 then
			return
		end

		slot:recordPaidWinningLines(newWinningLines)
		require("src.game.achievements").onSlotWin(slotMachine)

		if not require("src.game.stone").isSpin(slotMachine) then
			require("src.game.cores").four_leaf_clover.applyWin(slotMachine, {
				waveId = fn25(),
				grid = grid,
				rewardMul = slot._coreSpinMods and slot._coreSpinMods.rewardMul or 1
			})
			__slotNoteChaliceWin(slotMachine)
			__slotQueueWitchTorch(slotMachine)
		end

		local v59 = false

		if grid then
			local cell = grid[1] and grid[1][1]

			if cell then
				v59 = true

				for i8 = 1, 3 do
					for i9 = 1, 3 do
						if grid[i8] == nil or grid[i8][i9] ~= cell then
							v59 = false

							break
						end
					end

					if not v59 then
						break
					end
				end
			end
		end

		slotMachine.winSeq = {
			i = 0,
			t = 0,
			dur = 0.55,
			spawnedForStep = false,
			active = true,
			steps = list3
		}

		if slot and slot._tutorialSpin then
			slotMachine.winSeq.dur = 1.05
			slotMachine.winSeq.spawnDelay = 0.48
		end

		slotMachine.visibleWinningLines = nil
		slotMachine.highlightActive = false
		slotMachine.ht = 0

		if not require("src.game.stone").isSpin(slotMachine) and s30.active and s30.spins < 3 then
			s30.won = true
		end

		if v59 then
			if ui and ui.monster and ui.monster.eyesShine and ui.monster.eyesShine.enabled ~= false then
				s29.active = true
				s29.t = 0
				s29.pulseT = 0
				s29.sustainUntilBannerEnd = true
				s29.seenBanner = false
			end
		elseif monsterHeadAnim then
			monsterHeadAnim.mode = "laugh"
			monsterHeadAnim.t = 0
		end
	end

	function slot.onSpinEnd(a2)
		stopRollingSound()

		if require("src.game.stone").finishSpin(ui, a2) then
			return
		end

		if ui and ui.slot then
			ui.slot.banStampSymbol = nil
		end

		noteWinPitySpinEnd(slot, a2)
		fn53(a2)

		local okCores2, Cores2 = pcall(require, "src.game.cores")

		if okCores2 and Cores2 and Cores2.getActive then
			local v57 = Cores2.getRuntimeActive and Cores2.getRuntimeActive(fn25()) or {}

			if v57 and #v57 > 0 then
				local now = love.timer.getTime()

				for i7, item3 in ipairs(v57) do
					if item3 and item3._uiTrigger then
						item3._uiPulseT0 = now
						item3._uiPulseDur = 0.6
					end
				end
			end
		end

		if a2 and a2.won and a2.winningLines then
			local winningLines = a2.winningLines
			local count2 = 0

			for idx in ipairs(winningLines) do
				count2 = count2 + 1
			end

			if count2 >= 5 then
				jungsu = (jungsu or 0) + 2
				ui.jungsuBalanceTarget = jungsu

				if Quest and Quest.onEssenceChange then
					Quest.onEssenceChange(jungsu)
				end
			end
		end

		spinCount = spinCount + 1
		spinsInWave = spinsInWave + 1

		local stoneActivated = ui and ui._stoneActivated

		if stoneActivated and stoneActivated.active and (stoneActivated.phase == "spinning" or stoneActivated.phase == "active") then
			stoneActivated.phase = "fadeout"
			stoneActivated.t = 0
		end

		if s30.active then
			s30.spins = s30.spins + 1

			if s30.spins >= 3 or s30.won then
				s30.active = false
			end
		end

		if a2 and a2._coreAutoReroll and not battlefield.gameOver and battlefield.mode ~= "battle" then
			freeSpinCredits = math.max(0, freeSpinCredits or 0) + 1
			spinsLeft = math.max(0, spinsLeft or 0) + 1

			fn45("core-reroll")

			return
		end
	end

	displayCoins = coins

	if battlefield and battlefield.baseHP then
		battlefield._prevBaseHP = battlefield.baseHP
	end

	if __slotWarmShaders then
		pcall(__slotWarmShaders)
	end

	if __slotKeysOnly then
		__slotKeysOnly()
	end

	if jit and jit.off then
		jit.off()

		if jit.flush then
			jit.flush()
		end
	end
end

GoldenLeverSpinStickShader = GoldenLeverSpinStickShader or nil
GoldenLeverSpinStickGlowShader = GoldenLeverSpinStickGlowShader or nil

function isGoldenLeverSpinStickActive()
	if require("src.game.stone").suppressesCores() then
		return false
	end

	local okCores, Cores = pcall(require, "src.game.cores")

	if not okCores or not Cores or not Cores.getActive then
		return false
	end

	for i, item in ipairs(Cores.getActive() or {}) do
		if item and item.key == "GoldenLever" then
			local goldenLeverSpinCount = math.max(0, math.floor(tonumber(item._goldenLeverSpinCount or 0) or 0))

			if slot and slot.spin and slot.spin.active == true then
				return goldenLeverSpinCount > 0 and goldenLeverSpinCount % 5 == 0
			end

			return (goldenLeverSpinCount + 1) % 5 == 0
		end
	end

	return false
end

function getGoldenLeverSpinStickShader()
	if GoldenLeverSpinStickShader then
		return GoldenLeverSpinStickShader
	end

	GoldenLeverSpinStickShader = love.graphics.newShader("    extern float u_time;\n    extern float u_flash;\n    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n      vec4 px = Texel(tex, tc);\n      vec3 rgb = px.rgb;\n      float e = 1.0 / 510.0;\n      float goldMask = 0.0;\n      if (all(lessThanEqual(abs(rgb - vec3(195.0, 94.0, 94.0) / 255.0), vec3(e))))\n        { rgb = vec3(255.0, 255.0, 255.0) / 255.0; goldMask = 1.0; }\n      else if (all(lessThanEqual(abs(rgb - vec3(152.0, 61.0, 61.0) / 255.0), vec3(e))))\n        { rgb = vec3(255.0, 195.0, 0.0) / 255.0; goldMask = 1.0; }\n      else if (all(lessThanEqual(abs(rgb - vec3(102.0, 35.0, 35.0) / 255.0), vec3(e))))\n        { rgb = vec3(255.0, 151.0, 0.0) / 255.0; goldMask = 1.0; }\n      else if (all(lessThanEqual(abs(rgb - vec3(86.0, 31.0, 31.0) / 255.0), vec3(e))))\n        { rgb = vec3(182.0, 67.0, 54.0) / 255.0; goldMask = 1.0; }\n      else if (all(lessThanEqual(abs(rgb - vec3(62.0, 20.0, 20.0) / 255.0), vec3(e))))\n        { rgb = vec3(141.0, 44.0, 68.0) / 255.0; goldMask = 1.0; }\n      else if (all(lessThanEqual(abs(rgb - vec3(40.0, 11.0, 11.0) / 255.0), vec3(e))))\n        { rgb = vec3(108.0, 29.0, 48.0) / 255.0; goldMask = 1.0; }\n      if (goldMask > 0.5) {\n        float sweep = 0.5 + 0.5 * sin((tc.x + tc.y) * 135.0 - u_time * 5.5);\n        float glint = pow(sweep, 18.0) * (0.55 + 0.25 * sin(u_time * 4.0));\n        rgb = mix(rgb, vec3(1.0, 0.93, 0.56), clamp(glint, 0.0, 0.62));\n      }\n      rgb = mix(rgb, vec3(1.0, 0.94, 0.72), clamp(u_flash, 0.0, 1.0) * 0.22);\n      return vec4(rgb, px.a) * color;\n    }\n  ")

	return GoldenLeverSpinStickShader
end

function getGoldenLeverSpinStickGlowShader()
	if GoldenLeverSpinStickGlowShader then
		return GoldenLeverSpinStickGlowShader
	end

	GoldenLeverSpinStickGlowShader = love.graphics.newShader("    extern vec2 u_texelStep;\n    extern vec2 u_uvMin;\n    extern vec2 u_uvMax;\n    extern float u_time;\n\n    float paletteMask(vec3 rgb) {\n      float e = 1.0 / 510.0;\n      if (all(lessThanEqual(abs(rgb - vec3(195.0, 94.0, 94.0) / 255.0), vec3(e)))) return 1.0;\n      if (all(lessThanEqual(abs(rgb - vec3(152.0, 61.0, 61.0) / 255.0), vec3(e)))) return 1.0;\n      if (all(lessThanEqual(abs(rgb - vec3(102.0, 35.0, 35.0) / 255.0), vec3(e)))) return 1.0;\n      if (all(lessThanEqual(abs(rgb - vec3(86.0, 31.0, 31.0) / 255.0), vec3(e)))) return 1.0;\n      if (all(lessThanEqual(abs(rgb - vec3(62.0, 20.0, 20.0) / 255.0), vec3(e)))) return 1.0;\n      if (all(lessThanEqual(abs(rgb - vec3(40.0, 11.0, 11.0) / 255.0), vec3(e)))) return 1.0;\n      return 0.0;\n    }\n\n    float sampleMask(Image tex, vec2 uv) {\n      float inside = step(u_uvMin.x, uv.x) * step(uv.x, u_uvMax.x)\n        * step(u_uvMin.y, uv.y) * step(uv.y, u_uvMax.y);\n      return inside * paletteMask(Texel(tex, uv).rgb);\n    }\n\n    float ringMask(Image tex, vec2 tc, float radius) {\n      vec2 s = u_texelStep * radius;\n      float m = sampleMask(tex, tc + vec2( s.x, 0.0));\n      m = max(m, sampleMask(tex, tc + vec2(-s.x, 0.0)));\n      m = max(m, sampleMask(tex, tc + vec2(0.0,  s.y)));\n      m = max(m, sampleMask(tex, tc + vec2(0.0, -s.y)));\n      m = max(m, sampleMask(tex, tc + vec2( s.x,  s.y)));\n      m = max(m, sampleMask(tex, tc + vec2(-s.x,  s.y)));\n      m = max(m, sampleMask(tex, tc + vec2( s.x, -s.y)));\n      m = max(m, sampleMask(tex, tc + vec2(-s.x, -s.y)));\n      return m;\n    }\n\n    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n      float center = sampleMask(tex, tc);\n      float nearGlow = ringMask(tex, tc, 1.0);\n      float midGlow = ringMask(tex, tc, 2.0);\n      float farGlow = max(ringMask(tex, tc, 3.0), ringMask(tex, tc, 4.0));\n      float aura = max(nearGlow * 0.82, max(midGlow * 0.48, farGlow * 0.22));\n      aura *= (1.0 - center);\n      float pulse = 0.72 + 0.28 * (0.5 + 0.5 * sin(u_time * 4.6));\n      float alpha = aura * pulse;\n      return vec4(1.0, 0.68, 0.08, alpha) * color;\n    }\n  ")

	return GoldenLeverSpinStickGlowShader
end

function drawSpinStickImage(a1, a2, a3, a4)
	if not a1 or not a2 then
		return
	end

	love.graphics.draw(a1, a2, a3, a4)
end

function drawSpinStickWithCorePalette(a1, a2, a3, a4, a5)
	if not a1 or not a2 then
		return
	end

	local prevShader = love.graphics.getShader()
	local v1 = isGoldenLeverSpinStickActive()

	if v1 and not a5 then
		local v2 = getGoldenLeverSpinStickGlowShader()
		local qx, qy, qw, qh = a2:getViewport()
		local width = a1:getWidth()
		local height = a1:getHeight()

		v2:send("u_texelStep", {
			1 / width,
			1 / height
		})
		v2:send("u_uvMin", {
			(qx + 0.5) / width,
			(qy + 0.5) / height
		})
		v2:send("u_uvMax", {
			(qx + qw - 0.5) / width,
			(qy + qh - 0.5) / height
		})
		v2:send("u_time", love.timer and love.timer.getTime and love.timer.getTime() or 0)
		love.graphics.push("all")
		love.graphics.setBlendMode("add", "alphamultiply")
		love.graphics.setShader(v2)
		love.graphics.setColor(1, 1, 1, 1)
		love.graphics.draw(a1, a2, a3, a4)
		love.graphics.pop()
	end

	if v1 then
		local now = love.timer and love.timer.getTime and love.timer.getTime() or 0
		local v3 = 0.5 + 0.5 * math.sin(now * math.pi * 1.8)
		local v4 = v3 * v3 * v3
		local v5 = getGoldenLeverSpinStickShader()

		v5:send("u_time", now)
		v5:send("u_flash", v4)
		love.graphics.setShader(v5)
	end

	drawSpinStickImage(a1, a2, a3, a4)
	love.graphics.setShader(prevShader)
end

local function fn54(mouseX, mouseY)
	local loaded2 = package.loaded and package.loaded["src.ui.imprint"]

	return loaded2 and loaded2.isPanelHovered and loaded2.isPanelHovered(mouseX, mouseY) or false
end

local function fn55(vx, vy)
	if Tutorial and (Tutorial.isPending and Tutorial.isPending() or Tutorial.isActive and Tutorial.isActive()) then
		return false
	end

	if slotBgAnim and slotBgAnim.state ~= "done" then
		return false
	end

	if battlefield and battlefield.imprintModal and battlefield.imprintModal.active then
		return false
	end

	if ui and ui.pauseOverlayState and ui.pauseOverlayState.active then
		return false
	end

	if fn54(vx, vy) then
		return false
	end

	local spinstick = loadedAssets and loadedAssets.ui and loadedAssets.ui.spinstick

	if not spinstick or not spinstick.image or not spinstick.imageData or not spinstick.quads or not spinstick.quads[1] or not lastLayout or not lastLayout.slotPanel then
		return false
	end

	if spinStickAnim and spinStickAnim.playing then
		return false
	end

	local slotPanel = lastLayout.slotPanel
	local spinstick2 = ui and ui.spinstick or {}
	local v1 = slotPanel.x + slotPanel.w + (spinstick2.offsetX or 4)
	local v2 = slotPanel.y + (spinstick2.offsetY or 0)
	local v3 = slotBgJitter and slotBgJitter.x or 0
	local v4 = slotBgJitter and slotBgJitter.y or 0
	local v5 = math.floor(v1 + (spinShake.x or 0) + v3 + 0.5)
	local v6 = math.floor(v2 + (slotBgAnim and slotBgAnim.y or 0) + (spinShake.y or 0) + (ui and ui.slot and ui.slot.stickyOffsetY or 0) + fn46() + v4 + 0.5)
	local frameW = spinstick.frameW
	local frameH = spinstick.frameH
	local hitExpandPx = tonumber(spinstick2.hitExpandPx or 0) or 0
	local hitExpandX = tonumber(spinstick2.hitExpandX or hitExpandPx) or 0
	local hitExpandY = tonumber(spinstick2.hitExpandY or hitExpandPx) or 0
	local hitOffsetX = tonumber(spinstick2.hitOffsetX or 0) or 0
	local hitOffsetY = tonumber(spinstick2.hitOffsetY or 0) or 0
	local v7 = v5 + hitOffsetX
	local v8 = v6 + hitOffsetY

	if vx >= v7 - hitExpandX and vx <= v7 + frameW + hitExpandX and vy >= v8 - hitExpandY and vy <= v8 + frameH + hitExpandY then
		return true
	end

	local v9 = vx - v5
	local v10 = vy - v6

	if v9 < 0 or v10 < 0 or frameW <= v9 or frameH <= v10 then
		return false
	end

	local frames = spinstick.frames or #spinstick.quads or 1
	local v11 = 1

	if spinStickAnim and spinStickAnim.playing and frames > 1 then
		v11 = math.max(1, math.min(frames, spinStickAnim.frame or 1))
	end

	local quads = spinstick.quads[v11] or spinstick.quads[1]
	local v12 = 0
	local v13 = 0

	if quads and quads.getViewport then
		local qx, qy = quads:getViewport()

		v12, v13 = qx or 0, qy or 0
	end

	local v14 = v12 + v9
	local v15 = v13 + v10
	local iw = spinstick.iw
	local ih = spinstick.ih

	if v14 < 0 or v15 < 0 or iw <= v14 or ih <= v15 then
		return false
	end

	local pxR, pxG, pxB, pxA = spinstick.imageData:getPixel(v14, v15)

	return pxA and pxA > 0.05
end

local function fn56(vx, vy, a1)
	if fn54(vx, vy) then
		return false
	end

	if not lastLayout or not lastLayout.nudgeBtns then
		return false
	end

	if fn50(a1) ~= true then
		return false
	end

	local nudgeBtns = lastLayout.nudgeBtns[a1]

	if not nudgeBtns then
		return false
	end

	local luckyNail = slot and slot._luckyNail
	local active = slot and slot._hammerFate and slot._hammerFate.active or luckyNail and luckyNail.active and tonumber(luckyNail.col) == tonumber(a1)
	local nudgeButtonData = loadedAssets and loadedAssets.ui and (active and loadedAssets.ui.stopButtonData or loadedAssets.ui.nudgeButtonData)
	local scale = math.max(1, math.floor((ui and ui.scale or 1) + 0.5))
	local lastNudgeExtraX = ui and ui.slot and ui.slot.lastNudgeExtraX or 0
	local lastNudgeExtraY = ui and ui.slot and ui.slot.lastNudgeExtraY or 0
	local gridFX = ui and ui.slot and ui.slot.gridFX or nil

	if gridFX and gridFX.active == true then
		local ax = gridFX.ax or 0
		local ay = gridFX.ay or 0
		local sx = gridFX.sx or 1
		local sy = gridFX.sy or 1

		if sx ~= 0 and sy ~= 0 then
			vx = ax + (vx - ax) / sx
			vy = ay + (vy - ay) / sy
		end
	end

	if __slotNudgeExtraHit and __slotNudgeExtraHit(vx, vy, a1) then
		return true
	end

	local v1 = math.floor(nudgeBtns.x + lastNudgeExtraX + 0.5)
	local v2 = math.floor(nudgeBtns.y + lastNudgeExtraY + 0.5)
	local v3 = math.floor((vx - v1) / scale)
	local v4 = math.floor((vy - v2) / scale)

	if v3 < 0 or v4 < 0 or v3 >= 39 or v4 >= 28 then
		return false
	end

	if nudgeButtonData then
		local v5 = nudgeBtnAnims and nudgeBtnAnims[a1]
		local active2 = v5 and v5.active and 39 or 0
		local pxR, pxG, pxB, pxA = nudgeButtonData:getPixel(v3 + active2, v4)

		return (pxA or 0) > 0.05
	end

	return true
end

function hitTestBlastButton(mouseX, mouseY)
	if not mouseX or not mouseY or not ui or not lastLayout or not lastLayout.nudgeBtns then
		return false
	end

	if require("src.game.machines").assist() ~= "blast" then
		return false
	end

	if slot and slot._luckyNail and slot._luckyNail.active then
		return false
	end

	if slot and slot._hammerFate and slot._hammerFate.active then
		return false
	end

	if fn54(mouseX, mouseY) then
		return false
	end

	local nudgeBtns = lastLayout.nudgeBtns[2]
	local machineSelectImages = require("src.ui.flow").machine_select.images("blast")

	if not nudgeBtns or not machineSelectImages.button then
		return false
	end

	local gridFX = ui.slot and ui.slot.gridFX

	if gridFX and gridFX.active == true and (gridFX.sx or 1) ~= 0 and (gridFX.sy or 1) ~= 0 then
		mouseX = (gridFX.ax or 0) + (mouseX - (gridFX.ax or 0)) / (gridFX.sx or 1)
		mouseY = (gridFX.ay or 0) + (mouseY - (gridFX.ay or 0)) / (gridFX.sy or 1)
	end

	local scale = math.max(1, math.floor((ui and ui.scale or 1) + 0.5))
	local v1 = math.floor((mouseX - math.floor(nudgeBtns.x + (ui.slot and ui.slot.lastNudgeExtraX or 0) + 0.5)) / scale)
	local v2 = math.floor((mouseY - math.floor(nudgeBtns.y + (ui.slot and ui.slot.lastNudgeExtraY or 0) + 0.5)) / scale)

	if v1 < 0 or v2 < 0 or v1 >= 39 or v2 >= 28 then
		return false
	end

	if not machineSelectImages.buttonData then
		return true
	end

	local pxR, pxG, pxB, pxA = machineSelectImages.buttonData:getPixel(v1, v2)

	return (pxA or 0) > 0.05
end

function __slotPlayBlastPop(a1, a2)
	local blastBurst = loadedAssets and loadedAssets.audio and loadedAssets.audio.blastBurst

	if not blastBurst or not blastBurst.clone or not ui then
		return
	end

	ui._blastPopVoices = ui._blastPopVoices or {}

	local v1 = (a1 - 1) % 6 + 1
	local blastPopVoices = ui._blastPopVoices[v1]

	if not blastPopVoices then
		blastPopVoices = blastBurst:clone()
		ui._blastPopVoices[v1] = blastPopVoices
	end

	local sfxVolume = ui.menuSettings and ui.menuSettings.sfxVolume or 1
	local blastBurst2 = loadedAssets.audioBaseGain and loadedAssets.audioBaseGain.blastBurst or 1
	local v2 = a2 <= a1
	local v3 = ({
		1.04,
		0.98,
		1.07,
		1,
		1.05,
		0.97
	})[v1]
	local v4 = v2 and 1 or a2 >= 5 and 0.6 or 0.72

	if blastPopVoices.setVolume then
		blastPopVoices:setVolume(sfxVolume * blastBurst2 * v4)
	end

	if blastPopVoices.setPitch then
		blastPopVoices:setPitch(v2 and (a2 > 1 and 0.92 or 1) or v3)
	end

	if blastPopVoices.isPlaying and blastPopVoices:isPlaying() then
		blastPopVoices:stop()
	end

	blastPopVoices:play()
end

function __slotPlayBlastSound(a1)
	local audio = loadedAssets and loadedAssets.audio and loadedAssets.audio[a1]

	if not audio then
		return playButtonClickSound()
	end

	local sfxVolume = ui and ui.menuSettings and ui.menuSettings.sfxVolume or 1
	local audioBaseGain = loadedAssets.audioBaseGain and loadedAssets.audioBaseGain[a1] or 1

	if audio.setVolume then
		audio:setVolume(sfxVolume * audioBaseGain)
	end

	if audio.isPlaying and audio:isPlaying() then
		audio:stop()
	end

	audio:play()
end

function __slotBlastPressKick()
	if triggerLineHitFX then
		triggerLineHitFX(3, {
			squash = {
				ampMul = 0.75,
				durMul = 0.8
			},
			jitter = {
				ampMul = 0.6,
				durMul = 0.6
			},
			screenShake = {
				ampMul = 0.8,
				durMul = 0.7
			}
		})
	end

	require("src.ui.effects").blast_fuse.flare()
end

function __slotBlastClick(a1, a2, a3)
	if not ui or not slot or require("src.game.machines").assist() ~= "blast" then
		return false
	end

	local BlastAssist = require("src.ui.flow").blast_assist
	local v1 = BlastAssist.isAiming(ui)
	local v2 = v1 and ui._blastAim.stage == "extra"

	if hitTestBlastButton(a1, a2) and (a3 == 1 or a3 == 2) then
		if v2 and a3 == 1 then
			return __slotBlastDetonate(nil)
		end

		if v1 then
			BlastAssist.disarm(ui)
			playButtonClickSound()

			return true
		end

		if canUseBlastNow() ~= true then
			return true
		end

		if BlastAssist.arm(ui, slot.grid, __slotBlastOptions and __slotBlastOptions()) then
			ui._blastAim.oraclePreview = slot:prepareOracleHandMirror(fn25())
			ui._blastButtonPressT = love.timer.getTime()

			if not __slotPlayBlastSound then
				playButtonClickSound()
			else
				__slotPlayBlastSound("blastPress")
			end

			if __slotBlastPressKick then
				__slotBlastPressKick()
			end
		end

		return true
	end

	if not v1 then
		return false
	end

	if a3 == 2 then
		if v2 then
			BlastAssist.unlock(ui)
		else
			BlastAssist.disarm(ui)
		end

		playButtonClickSound()

		return true
	end

	if a3 ~= 1 then
		return false
	end

	local row, col = BlastAssist.cellAt(lastLayout and lastLayout.grid, a1, a2)

	if not row then
		BlastAssist.disarm(ui)
		playButtonClickSound()

		return true
	end

	if v2 then
		if ui._blastAim.locked.cells[row .. ":" .. col] then
			return __slotBlastDetonate(nil)
		end

		if BlastAssist.extraEligible(ui._blastAim, slot.grid, row, col) then
			return __slotBlastDetonate({
				row = row,
				col = col
			})
		end

		return true
	end

	local grid = slot.grid and slot.grid[row] and slot.grid[row][col]
	local v3 = ui._blastAim.rowMode == true

	if v3 then
		if not ui._blastAim.eligibleRows or not ui._blastAim.eligibleRows[row] then
			return true
		end
	elseif not ui._blastAim.eligible or not ui._blastAim.eligible[grid] then
		return true
	end

	local v4 = ui._blastAim.options and ui._blastAim.options.burstberry == true

	if canUseBlastNow(v4 and {
		burstberry = true
	} or nil) ~= true then
		BlastAssist.disarm(ui)

		return true
	end

	BlastAssist.lock(ui, slot.grid, not v3 and grid or nil, v3 and row or nil, {
		row = row,
		col = col
	})

	if not v4 and __slotArsonistLighter and __slotArsonistLighter() then
		require("src.game.cores").arsonist_lighter.noteUse(fn25(), false)
		playButtonClickSound()

		return true
	end

	return __slotBlastDetonate(nil)
end

function __slotBlastDetonate(a1)
	local BlastAssist = require("src.ui.flow").blast_assist
	local locked = ui and ui._blastAim and ui._blastAim.locked
	local v1 = ui and ui._blastAim and ui._blastAim.options and ui._blastAim.options.burstberry == true

	if not locked or not slot or canUseBlastNow(v1 and {
		burstberry = true
	} or nil) ~= true then
		BlastAssist.disarm(ui)

		return true
	end

	local okCores, Cores = pcall(require, "src.game.cores")

	if okCores and Cores and Cores.cancelCrookedFangPending then
		Cores.cancelCrookedFangPending(fn25())
	end

	local v2 = not v1 and __slotUpdraftArmed and __slotUpdraftArmed() or nil
	local v3 = {
		origin = locked.origin,
		waveId = fn25(),
		row = locked.row,
		extraCell = a1,
		burstberry = v1,
		rise = v2
	}
	local v4 = slot:startBlast(locked.sym, v3)

	BlastAssist.disarm(ui)

	if v4 then
		if locked.row then
			require("src.game.cores").hot_chili.consume(fn25())

			ui._hotChiliFX = require("src.ui.effects").hot_chili.begin(slot._doubleLedgerCascade)
		end

		if a1 then
			require("src.game.cores").arsonist_lighter.noteUse(fn25(), true)
		end

		if v2 then
			require("src.game.cores").updraft_feather.consume(fn25())
		end

		if not v1 then
			ui._blastUsedWaveId = fn48()
		end

		ui._blastButtonPressT = love.timer.getTime()

		if not __slotPlayBlastSound then
			playButtonClickSound()
		else
			__slotPlayBlastSound("blastPick")
		end
	end

	return true
end

function __slotPowderKegFire()
	if canUseBlastNow({
		keg = true
	}) ~= true then
		return false
	end

	local Cores = require("src.game.cores")
	local v1, v2 = Cores.powder_keg.target(slot.grid, fn25())

	if not v1 then
		return false
	end

	if Cores.cancelCrookedFangPending then
		Cores.cancelCrookedFangPending(fn25())
	end

	if not slot:startBlast(v1, {
		keg = true,
		origin = {
			row = v2.row,
			col = v2.col
		},
		waveId = fn25()
	}) then
		return false
	end

	Cores.powder_keg.consume(fn25())

	if __slotBlastPressKick then
		__slotBlastPressKick()
	end

	if __slotPlayBlastSound then
		__slotPlayBlastSound("blastPick")
	end

	return true
end

function __slotDrawKegMarker(a1)
	local Cores = require("src.game.cores")
	local v1 = Cores.powder_keg.getState(fn25())

	if not v1 or not v1.available then
		return
	end

	local Effects = require("src.ui.effects")

	Effects.clover_marker.drawBack(ui, a1, v1.cell, Cores.getIcon(Cores.getById("47")), 1, Effects.clover_marker.KEG)
end

function __slotArsonistLighter()
	if require("src.game.machines").assist() ~= "blast" then
		return false
	end

	return require("src.game.cores").arsonist_lighter.isEquipped(fn25()) == true
end

function __slotUpdateBlastAssist(a1)
	if not ui then
		return
	end

	local blastBurstFX = ui._blastBurstFX

	if blastBurstFX and not require("src.ui.effects").blast_burst.update(blastBurstFX, a1 or 0) then
		ui._blastBurstFX = nil
	end

	if ui._hotChiliFX and not require("src.ui.effects").hot_chili.update(ui._hotChiliFX, a1 or 0) then
		ui._hotChiliFX = nil
	end

	if require("src.game.machines").assist() ~= "blast" then
		ui._blastAim, ui._blastEnabled, ui._blastHover = nil, false, false

		return
	end

	local burstberry = ui._blastAim and ui._blastAim.options and ui._blastAim.options.burstberry
	local v1 = burstberry and {
		burstberry = true
	} or __slotBlastOptions and __slotBlastOptions()
	local v2 = canUseBlastNow(v1) == true

	ui._blastEnabled = canUseBlastNow() == true

	local mouseX, mouseY = love.mouse.getPosition()
	local v3 = (mouseX - (screenOffsetX or 0)) / (screenScaleX or screenScale or 1)
	local v4 = (mouseY - (screenOffsetY or 0)) / (screenScaleY or screenScale or 1)

	ui._blastHover = v2 and hitTestBlastButton(v3, v4) or false

	require("src.ui.flow").blast_assist.update(ui, a1, v2, slot and slot.grid, lastLayout and lastLayout.grid, v3, v4, v1)

	if ui._blastAim and ui._blastAim.active then
		ui._blastAim.oraclePreview = not burstberry and slot and slot:prepareOracleHandMirror(fn25()) or nil
	end
end

function __slotDrawBlastBurst(a1)
	if ui and ui._hotChiliFX then
		require("src.ui.effects").hot_chili.draw(ui._hotChiliFX, a1, ui.slot and ui.slot.rows or 3, ui.slot and ui.slot.cols or 3)
	end

	if ui and ui._blastBurstFX then
		require("src.ui.effects").blast_burst.draw(ui._blastBurstFX, a1, ui.slot and ui.slot.rows or 3, ui.slot and ui.slot.cols or 3)
	end
end

function __slotPlayMagicLampSound(a1)
	local audio = loadedAssets and loadedAssets.audio and loadedAssets.audio[a1]

	if not audio then
		return
	end

	local sfxVolume = ui and ui.menuSettings and ui.menuSettings.sfxVolume or 1
	local audioBaseGain = loadedAssets.audioBaseGain and loadedAssets.audioBaseGain[a1] or 1

	if audio.setVolume then
		audio:setVolume(sfxVolume * audioBaseGain)
	end

	if audio.isPlaying and audio:isPlaying() then
		audio:stop()
	end

	audio:play()
end

function __slotMagicLampBegin(a1)
	if not ui or not slot or not slot.reels then
		return
	end

	for i, reel in ipairs(slot.reels) do
		local nudge = reel.nudge

		if nudge and nudge.active and nudge.kind == "magic_lamp" then
			ui._magicLampFX = require("src.ui.effects").magic_lamp.begin(a1 and a1.inst, i, nudge.direction == -1 and -1 or 1)

			__slotPlayMagicLampSound("magicLampRise")

			return
		end
	end
end

function __slotUpdateMagicLampFX(a1)
	local magicLampFX = ui and ui._magicLampFX

	if not magicLampFX then
		return
	end

	local col = slot and slot.reels and slot.reels[magicLampFX.col]
	local v1, v2 = require("src.ui.effects").magic_lamp.update(magicLampFX, a1 or 0, col)

	if v2 then
		__slotPlayMagicLampSound("magicLampSnap")
	end

	if not v1 then
		ui._magicLampFX = nil
	end
end

function __slotDrawMagicLampFX(a1)
	local magicLampFX = ui and ui._magicLampFX

	if magicLampFX and lastLayout then
		require("src.ui.effects").magic_lamp.draw(magicLampFX, ui, lastLayout, slot, a1)
	end
end

function __slotBlastPadTargets(rng)
	if not ui or not lastLayout or require("src.game.machines").assist() ~= "blast" then
		return
	end

	local BlastAssist = require("src.ui.flow").blast_assist

	if BlastAssist.isAiming(ui) then
		BlastAssist.padTargets(ui, slot and slot.grid, lastLayout.grid, rng)

		return
	end

	local nudgeBtns = lastLayout.nudgeBtns and lastLayout.nudgeBtns[2]

	if nudgeBtns and canUseBlastNow() == true then
		local lastNudgeExtraX = ui.slot and ui.slot.lastNudgeExtraX or 0
		local lastNudgeExtraY = ui.slot and ui.slot.lastNudgeExtraY or 0

		rng({
			id = "blast",
			x = math.floor(nudgeBtns.x + lastNudgeExtraX + 0.5),
			y = math.floor(nudgeBtns.y + lastNudgeExtraY + 0.5),
			w = nudgeBtns.w,
			h = nudgeBtns.h
		})
	end
end

local function fn57(a1)
	if not ui then
		return
	end

	if __slotUpdateBlastAssist then
		__slotUpdateBlastAssist(a1)
	end

	if __slotUpdateMagicLampFX then
		__slotUpdateMagicLampFX(a1)
	end

	if __slotUpdateWitchTorchFX then
		__slotUpdateWitchTorchFX()
	end

	local v1 = {}
	local v2 = false
	local cols = ui.slot and ui.slot.cols or 3

	for i = 1, cols do
		v1[i] = fn50(i) == true

		if v1[i] then
			v2 = true
		end
	end

	ui._nudgeEnabled = v2
	ui._nudgeEnabledByIndex = v1

	local nudgeButtons = ui.nudgeButtons

	ui._nudgeDisabledDimMul = tonumber(nudgeButtons and nudgeButtons.disabledDimMul or 0.72) or 0.72

	local v3 = 0
	local v4 = {
		1,
		1,
		1
	}
	local v5 = 0

	if v2 then
		local enabledPulse = nudgeButtons and nudgeButtons.enabledPulse or {}

		if enabledPulse.enabled ~= false then
			local now = love.timer.getTime()
			local freqHz = tonumber(enabledPulse.freqHz or 1.15) or 1.15
			local alphaMin = tonumber(enabledPulse.alphaMin or 0.06) or 0.06
			local alphaMax = tonumber(enabledPulse.alphaMax or 0.2) or 0.2
			local v6 = 0.5 + 0.5 * math.sin(2 * math.pi * (freqHz * now))

			v3 = alphaMin + (alphaMax - alphaMin) * v6
			v4 = enabledPulse.color or v4
		end

		if lastLayout and lastLayout.nudgeBtns then
			local mouseX, mouseY = love.mouse.getPosition()
			local vx = (mouseX - screenOffsetX) / (screenScaleX or screenScale)
			local vy = (mouseY - screenOffsetY) / (screenScaleY or screenScale)

			for j = 1, #lastLayout.nudgeBtns do
				if fn56(vx, vy, j) then
					v5 = j
					ui._nudgeHoverHalf = __slotNudgeSplit and __slotNudgeSplit() and __slotNudgeHalfAt(vx, vy, j) or nil

					break
				end
			end
		end
	end

	ui._nudgePulseAlpha = v3
	ui._nudgePulseCol = v4
	ui._nudgeHoverIdx = v5
end

function __slotQuestContext()
	return {
		ui = ui,
		battlefield = battlefield,
		coins = coins or 0,
		essence = jungsu or 0,
		endless = require("src.game.endless").isActive(battlefield) or nil
	}
end

function __slotOpenRunPrep(a1)
	local v1 = battlefield

	if not v1 or not Mainmenu or not Mainmenu.openRunPrep then
		return false
	end

	local endlessIsActive = require("src.game.endless").isActive(v1)
	local currentStage = tonumber(v1.stage or v1.currentStage) or 1
	local v2 = endlessIsActive and 2 or tonumber(v1.difficulty) or 1

	if Mainmenu.isTutorialRun(currentStage, v2) then
		return false
	end

	if not require("src.ui.flow").machine_select.opens() then
		return false
	end

	if not a1 then
		s11()
	else
		clearRunSaveForStage(currentStage)
		s11({
			captureRun = false
		})
	end

	if Tutorial and Tutorial.stop then
		Tutorial.stop(ui)
	end

	restartGameSession({
		deferQuestInit = true
	})
	Mainmenu.resetLogoAnim()

	if not Mainmenu.openRunPrep(currentStage, v2, endlessIsActive) then
		Mainmenu.resetMenuState(ui)
	end

	phase = "menu"

	return true
end

function restartGameSession(snapshot)
	local v1 = "spin"
	local v2 = false

	if type(snapshot) == "table" then
		if type(snapshot.targetPhase) == "string" then
			v1 = snapshot.targetPhase
		end

		v2 = snapshot.skipIntro == true
	elseif type(snapshot) == "string" then
		v1 = snapshot
	end

	if webMenu.menuOnly and v1 == "spin" then
		print("Gameplay is unavailable in the browser menu preview.")
		return false
	end

	stopSlotMachineSounds()

	econ = Constants.economy or {}
	coins = fn12()

	resetAbsorbGlowAnim()

	jungsu = Upgrade and Upgrade.getStartEssenceBonus and Upgrade.getStartEssenceBonus() or 0

	if ui then
		displayJungsu = jungsu
		jungsuAnim.accum = 0
		ui.jungsuBalance = displayJungsu
		ui.jungsuBalanceTarget = jungsu
		ui._coreSelectRerollCost = nil
		ui._victorySprite = nil
		ui._defeatSprite = nil
		ui._gameOverDpsUnavailable = nil
		ui._nudgeUsedWaveId = nil
		ui._nudgeUsedSpinWaveId = nil
		ui._nudgeUsedSpinIndex = nil
		ui._nudgeBonusWaveId = nil
		ui._nudgeBonusCount = 0
		ui._reboundAxisWaveId = nil
		ui._reboundAxisSpinIndex = nil
		ui._reboundAxisRequiredCol = nil
		ui._reboundAxisPending = false
		ui._nudgeEnabled = false
		ui._nudgeHoverIdx = 0
		ui._nudgePulseAlpha = 0
		ui._blastUsedWaveId = nil
		ui._blastAim = nil
		ui._blastBurstFX = nil
		ui._magicLampFX = nil
		ui._witchTorchFX = nil
		ui._itemPurchased = nil
		ui._itemPurchasedKeys = nil
		ui._itemShopPurchased = nil
		ui._itemOffers = nil
		ui._itemOfferCycleId = nil
		ui._itemRerollCost = nil
		ui._freeRerollPending = false
		ui._deleteMode = false
		ui._itemPanelDrop = nil
		ui._itemPanelHover = nil
		ui._itemPanelCooldown = nil
		ui._itemPanelClickPop = nil
		ui._itemPanelRipple = nil
		ui._itemPanelShapeRipple = nil
		ui._itemPanelShake = nil
		ui._shopMode = false
		ui._stoneMode = false
		ui._stoneActivated = nil

		require("src.game.stone").clearPending()

		ui._stoneT = nil
		ui._stoneQuests = nil
		ui._stoneQuestHoverProgs = nil
		ui._ownedStones = nil
		ui._stoneReopenWave = nil
		ui._stoneInitialized = nil
		ui._stoneRerollUsed = nil
		ui._boughtStone = nil

		require("src.game.cores").endPickups(ui)

		ui._stoneQuestSeen = nil
		ui._stoneQuestCardHitAreas = nil
		ui._shopRefreshAnim = nil
		ui._coreSelect = nil

		CoreSelectFlow.clearDeferred(ui)

		ui._coreSelectOffersCache = nil
		ui._coreMsg = nil
		ui.unitSpawnBannerState = nil
		ui._suddenDeathAlertBanner = nil
		ui.suddenDeathAlertState = nil
		ui._coreScrollHoverHard = false
		ui.gameOverButtons = nil

		if ui.shopOverlayState and ui.shopOverlay and ui.shopOverlay.hiddenY then
			ui.shopOverlayState.y = ui.shopOverlay.hiddenY
			ui.shopOverlayState.v = 0
		end
	end

	if Quest and Quest.resetAllProgress then
		Quest.resetAllProgress()
	end

	s37 = 0
	spinsInWave = 0
	spinsLeft = 6
	paidBought = 0
	paidSpinsInWave = 0
	spinCost = econ and econ.spins and econ.spins.paidStartCost or 100
	spinCostStep = econ and econ.spins and econ.spins.paidCostStep or 50
	lastSpinWasPaid = false
	lastSpinWasFirstPaid = false
	lastPaidSpinCost = 0
	lastPaidSpinCoinsBefore = 0
	lastPaidSpinIndex = 0
	lastPaidSpinCostIncreaseApplied = 0
	freeSpinCredits = 0
	nudgeSpinDiscountPending = false
	spinCount = 0
	coreSelectionsMade = 0
	coreFreeRerollsRemaining = math.max(0, math.floor(tonumber(fn15()) or 0))

	setCoreChoiceState()
	clearSessionNumberEffects()

	s30 = {
		spins = 0,
		won = false,
		active = true
	}

	Hidden.reset()

	if WinPity and WinPity.reset then
		WinPity.reset()
	end

	if GradeFloor and GradeFloor.reset then
		GradeFloor.reset()
	end

	_G.__hiddenLuckDebug = Hidden.getState()
	s17 = nil
	s18 = nil
	phase = v1

	if not v2 and phase == "spin" then
		s16()
	end

	if waveTimer then
		waveTimer.t = 0
		waveTimer.state = "countdown"
		waveTimer.fadeT = 0
		waveTimer.appearT = 0
	end

	if pendingBattle then
		pendingBattle.active = false
		pendingBattle.t = 0
		pendingBattle.deferStart = false
	end

	if ui and ui.pauseOverlayState then
		ui.pauseOverlayState.active = false
		ui.pauseOverlayState.settingsMode = false
		ui.pauseOverlayState._settingsPending = false
		ui.pauseOverlayState._settingsT = 0
		ui.pauseOverlayState.settingsPaperT = 0
		ui.pauseOverlayState.playHovered = false
		ui.pauseOverlayState.replayHovered = false
		ui.pauseOverlayState.forfeitHovered = false
		ui.pauseOverlayState.optionHovered = false
		ui.pauseOverlayState.toMainHovered = false
		ui.pauseOverlayState.buttonRopeDrop = {}
		ui.pauseOverlayState.v = 0
		ui.pauseOverlayState.y = ui.pauseOverlay and ui.pauseOverlay.hiddenY or -(ui.virtual and ui.virtual.H or 128)
	end

	stopHolyRaySound()

	if ui and ui._preSpinSeq then
		ui._preSpinSeq = nil
	end

	local okCores, Cores = pcall(require, "src.game.cores")

	if okCores and Cores then
		if Cores.reset then
			Cores.reset()
		end

		if v1 == "spin" and fn13() > 0 and Cores.getById and Cores.select then
			local byId = Cores.getById("MercContract")

			if byId then
				Cores.select(byId, 1)
			end
		end
	end

	local valType = type(snapshot) == "table" and tonumber(snapshot.difficulty) or nil
	local valType2 = type(snapshot) == "table" and tonumber(snapshot.stage) or nil
	local v3 = valType or battlefield and battlefield.difficulty or 1
	local v4 = valType2 or battlefield and (battlefield.stage or battlefield.currentStage) or CurrentStage or 1
	local v5 = math.max(1, math.min(3, math.floor(v3)))
	local v6 = math.max(1, math.floor(v4))

	CurrentStage = v6

	local endlessRestartIsEndless = require("src.game.endless").restartIsEndless(snapshot, battlefield)

	slot = Slot.new(ui)

	slot:initGrid()

	slot.onNudgeComplete = handleNudgeComplete
	slot.onTricksterCubeComplete = handleTricksterCubeComplete
	slot.onBlastComplete = handleBlastComplete
	slot.onBlastBurst = handleBlastBurst
	slot.onDoubleLedgerCascadeComplete = handleDoubleLedgerCascadeComplete
	slot.onWitchTorchComplete = handleWitchTorchComplete
	slot.onWitchTorchBurn = __slotWitchTorchBurn
	slot.onDoubleLedgerDropImpact = handleDoubleLedgerDropImpact
	slot.reelStopSfx = loadedAssets and loadedAssets.audio and loadedAssets.audio.reelStop
	battlefield = Battlefield.new(ui)
	battlefield.difficulty = v5
	battlefield.stage = v6
	battlefield.currentStage = v6

	if endlessRestartIsEndless then
		require("src.game.endless").beginRun(battlefield)
	else
		require("src.game.run_report").beginCampaign(battlefield)
	end

	require("src.game.combat").battle_speed.restore(battlefield)
	require("src.game.combat").battle_speed.noteStart(battlefield)

	ui.battlefield = battlefield

	if _G.Render2 and _G.Render2.resetDpsWindow then
		_G.Render2.resetDpsWindow(ui, battlefield)
	end

	battlefield.assets = loadedAssets
	battlefield.waveTimer = waveTimer
	battlefield.gameClear = false
	battlefield.clearWaveTarget = nil
	battlefield.clearRewardGranted = false
	battlefield.originiteEarnedThisRun = 0
	battlefield.originitePending = 0
	battlefield.originiteGateWins, battlefield.originiteDefeatShare = 0
	battlefield._shopDiscountUsed = nil
	battlefield._earlyBaseShieldUsed = false
	battlefield._comebackGuaranteedSpinUsed = false
	battlefield._comebackGuaranteedSpinPending = false

	function battlefield.onCoinEvent(a1)
		local amount = a1 and a1.amount or 0

		if amount ~= 0 then
			coins = math.max(0, coins + amount)
		end

		addCoinPopup(amount)
	end

	function battlefield.onSymbolsChange(a1, a2, a3, a4, a5, a6, a7, a8)
		if Quest and Quest.onUnitsChange then
			Quest.onUnitsChange(a1)
		end

		if Quest and Quest.onUniqueUnitsChange then
			Quest.onUniqueUnitsChange(a2)
		end

		if Quest and Quest.onRosterAbsorbChange then
			Quest.onRosterAbsorbChange(a3)
		end

		if Quest and Quest.onMaxImprintsChange then
			Quest.onMaxImprintsChange(a4)
		end

		if Quest and Quest.onMaxRankChange then
			Quest.onMaxRankChange(a5)
		end

		if Quest and Quest.onMaxAbsorbUniqueSymbolsChange then
			Quest.onMaxAbsorbUniqueSymbolsChange(a6)
		end

		if Quest and Quest.onMaxAbsorbedUniqueSymbolsChange then
			Quest.onMaxAbsorbedUniqueSymbolsChange(a6)
		end

		if Quest and Quest.onRosterCompositionChange then
			Quest.onRosterCompositionChange(a7, a8)
		end
	end

	function battlefield.onAbsorb(a1)
		if Tutorial and Tutorial.onAbsorbCompleted then
			Tutorial.onAbsorbCompleted(ui, a1)
		end

		local okCores2, Cores2 = pcall(require, "src.game.cores")

		if okCores2 and Cores2 and Cores2.onAbsorb then
			local v7 = Cores2.onAbsorb({
				waveId = fn25(),
				info = a1
			})

			s38(v7)
		end

		local v8, v9 = getAbsorbRandomOptionRewards(a1 and a1.victim)
		local v10 = v8

		if v10 > 0 then
			jungsu = (jungsu or 0) + v10
			ui.jungsuBalanceTarget = jungsu

			if Quest and Quest.onEssenceChange then
				Quest.onEssenceChange(jungsu)
			end

			addJungsuPopup(v10)
		end

		if Quest and Quest.onAbsorb then
			Quest.onAbsorb()
		end

		if v9 > 0 then
			coins = (coins or 0) + v9
			ui.coinsBalanceTarget = coins

			addCoinPopup(v9)
		end
	end

	function battlefield.onWaveEnd(opts)
		local id = tonumber(opts and opts.waveId or battlefield and battlefield.wave and battlefield.wave.id or 0) or 0
		local wave = econ and econ.wave or {}
		local baseClear = wave.baseClear or 0
		local fastClearBonusMax = wave.fastClearBonusMax or 0
		local fastClearTime = wave.fastClearTime or 20
		local survivalBonusMax = wave.survivalBonusMax or 0
		local condolenceOnFail = wave.condolenceOnFail or 0
		local victory = opts and opts.victory
		local duration = opts and opts.duration or 0
		local allyDeaths = opts and opts.allyDeaths or 0

		if Quest and Quest.onWaveEnd then
			Quest.onWaveEnd(opts)
		end

		awardOriginiteForGate(opts)
		fn22(opts)

		ui._lastWaveEndJungsuWaveId = ui._lastWaveEndJungsuWaveId or -1

		if id ~= (ui._lastWaveEndJungsuWaveId or -1) then
			local v7 = 1

			if victory then
				if id % 10 == 0 then
					v7 = v7 + 5
				elseif id % 10 == 5 then
					v7 = v7 + 3
				end
			end

			if v7 > 0 then
				jungsu = (jungsu or 0) + v7
				ui.jungsuBalanceTarget = jungsu

				if Quest and Quest.onEssenceChange then
					Quest.onEssenceChange(jungsu)
				end

				addJungsuPopup(v7)
			end

			ui._lastWaveEndJungsuWaveId = id
		end

		local total2 = 0

		if victory then
			total2 = total2 + baseClear
			total2 = total2 + (Upgrade and Upgrade.getWinGoldBonus and Upgrade.getWinGoldBonus() or 0)

			if fastClearBonusMax > 0 and fastClearTime > 0 then
				local v8 = 1 - math.max(0, math.min(fastClearTime, duration)) / fastClearTime

				total2 = total2 + math.floor(fastClearBonusMax * v8 + 0.5)
			end

			if survivalBonusMax > 0 then
				local v9 = 1 - math.max(0, math.min(1, allyDeaths / 3))

				total2 = total2 + math.floor(survivalBonusMax * v9 + 0.5)
			end
		else
			total2 = total2 + condolenceOnFail

			if battlefield and not battlefield.gameOver then
				total2 = total2 + math.max(0, tonumber(fn14()) or 0)
			end
		end

		local v10 = total2 + require("src.game.endless").takeWaveGold(battlefield)

		if v10 ~= 0 then
			coins = math.max(0, coins + v10)
		end

		if v10 ~= 0 then
			addCoinPopup(v10)
		end

		local okCores2, Cores2 = pcall(require, "src.game.cores")

		if okCores2 and Cores2 and type(Cores2.getActive) == "function" then
			local v11 = Cores2.getRuntimeActive and Cores2.getRuntimeActive(fn25()) or {}
			local v12 = false

			for i, item in ipairs(v11 or {}) do
				if item and item.key == "Triggerchest" then
					v12 = true

					break
				end
			end

			if v12 then
				freeSpinCredits = 1
			end
		end

		local v13 = 400

		coins = math.max(0, coins + v13)

		addCoinPopup(v13)
		require("src.game.stone").reopenAfterBoss(ui, battlefield, opts)
		require("src.game.endless").onWaveEnd(battlefield, opts)
		require("src.game.achievements").onWaveEnd(battlefield, opts)

		if Tutorial and Tutorial.onWaveEnded then
			Tutorial.onWaveEnded(ui, opts, v10 + 400)
		end

		fn47()

		phase = "spin"
		prepIdleT = 0
		uiLocked = false

		if waveTimer then
			waveTimer.t = 0
			waveTimer.state = "countdown"
			waveTimer.fadeT = 0
			waveTimer.appearT = 0
		end

		markRunClearedIfFinalWave(opts)

		if battlefield and battlefield.gameOver and not battlefield.gameClear then
			clearRunSaveForStage(battlefield.stage or battlefield.currentStage or CurrentStage or 1)

			if s11 then
				s11({
					captureRun = false
				})
			end
		end

		if battlefield and battlefield.gameOver then
			__slotSettleRunOriginite()
			__slotSavePasTerminal()
		end
		if __slotAutoPasWaveActive and not battlefield.gameOver and not battlefield.gameClear
			and (webMenu.writable or webMenu.writeSmoke and victory and id == 1 and battlefield.stage == 1) then
			s11({ webCheckpointTracer = true })
		end
	end

	if tooltip then
		tooltip.battlefield = battlefield
	end

	battlefield.rosterSymbols = {}
	battlefield.rosterUnits = {}
	battlefield.awakeningVersion = 10
	battlefield.waves = {}
	battlefield.waveId = 1
	battlefield.mode = "spin"
	battlefield.gameOver = false
	battlefield.gameClear = false
	battlefield.clearWaveTarget = nil
	battlefield.clearRewardGranted = false
	slot.onPreRevealOutcome = fn35
	slot.onPostEvaluate = fn37

	function slot.onWin(slotMachine)
		if not slotMachine or not slotMachine.won or not slotMachine.winningLines then
			return
		end

		if not require("src.game.stone").isSpin(slotMachine) and Quest and Quest.onSlotWin then
			Quest.onSlotWin(slotMachine)
		end

		if not require("src.game.stone").isSpin(slotMachine) and slot._spinInitiatedNearBattleStart and Quest and Quest.onClutchWin then
			Quest.onClutchWin()
		end

		local newWinningLines = slotMachine.newWinningLines or slotMachine.winningLines

		if not newWinningLines or #newWinningLines == 0 then
			return
		end

		local v7 = {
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
		}
		local grid = slot.grid or slotMachine.grid
		local list = {}

		if grid then
			for i, newWinningLine in ipairs(newWinningLines) do
				local v8 = v7[newWinningLine]

				if v8 then
					local sA = grid[v8[1][1]][v8[1][2]]
					local sB = grid[v8[2][1]][v8[2][2]]
					local sC = grid[v8[3][1]][v8[3][2]]
					local symbolsByLine = slotMachine.symbolsByLine and slotMachine.symbolsByLine[newWinningLine] or matchLineSymbols(sA, sB, sC)

					if symbolsByLine then
						table.insert(list, {
							lineId = newWinningLine,
							sym = symbolsByLine
						})
					end
				end
			end
		end

		if slotMachine._burstberry then
			list = {
				{
					lineId = 0,
					sym = slotMachine.symbol,
					baseCount = slotMachine._burstberryBaseCount or 2
				}
			}
		end

		if #list == 0 then
			return
		end

		slot:recordPaidWinningLines(newWinningLines)
		require("src.game.achievements").onSlotWin(slotMachine)

		if not require("src.game.stone").isSpin(slotMachine) then
			require("src.game.cores").four_leaf_clover.applyWin(slotMachine, {
				waveId = fn25(),
				grid = grid,
				rewardMul = slot._coreSpinMods and slot._coreSpinMods.rewardMul or 1
			})
			__slotNoteChaliceWin(slotMachine)
			__slotQueueWitchTorch(slotMachine)
		end

		local v9 = false

		if grid then
			local cell = grid[1] and grid[1][1]

			if cell then
				v9 = true

				for j = 1, 3 do
					for k = 1, 3 do
						if grid[j] == nil or grid[j][k] ~= cell then
							v9 = false

							break
						end
					end

					if not v9 then
						break
					end
				end
			end
		end

		slotMachine.winSeq = {
			i = 0,
			t = 0,
			dur = 0.55,
			spawnedForStep = false,
			active = true,
			steps = list
		}
		slotMachine.visibleWinningLines = nil
		slotMachine.highlightActive = false
		slotMachine.ht = 0

		if not require("src.game.stone").isSpin(slotMachine) and s30.active and s30.spins < 3 then
			s30.won = true
		end

		if v9 then
			if ui and ui.monster and ui.monster.eyesShine and ui.monster.eyesShine.enabled ~= false then
				s29.active = true
				s29.t = 0
				s29.pulseT = 0
				s29.sustainUntilBannerEnd = true
				s29.seenBanner = false
			end
		elseif monsterHeadAnim then
			monsterHeadAnim.mode = "laugh"
			monsterHeadAnim.t = 0
		end
	end

	function slot.onSpinEnd(a1)
		stopRollingSound()

		if require("src.game.stone").finishSpin(ui, a1) then
			return
		end

		if ui and ui.slot then
			ui.slot.banStampSymbol = nil
		end

		noteWinPitySpinEnd(slot, a1)
		fn53(a1)

		local okCores2, Cores2 = pcall(require, "src.game.cores")

		if okCores2 and Cores2 and Cores2.getActive then
			local v7 = Cores2.getRuntimeActive and Cores2.getRuntimeActive(fn25()) or {}

			if v7 and #v7 > 0 then
				local now = love.timer.getTime()

				for i, item in ipairs(v7) do
					if item and item._uiTrigger then
						item._uiPulseT0 = now
						item._uiPulseDur = 0.6
					end
				end
			end
		end

		spinCount = spinCount + 1
		spinsInWave = spinsInWave + 1

		local stoneActivated = ui and ui._stoneActivated

		if stoneActivated and stoneActivated.active and (stoneActivated.phase == "spinning" or stoneActivated.phase == "active") then
			stoneActivated.phase = "fadeout"
			stoneActivated.t = 0
		end

		if s30.active then
			s30.spins = s30.spins + 1

			if s30.spins >= 3 or s30.won then
				s30.active = false
			end
		end

		if a1 and a1._coreAutoReroll and not battlefield.gameOver and battlefield.mode ~= "battle" then
			freeSpinCredits = math.max(0, freeSpinCredits or 0) + 1
			spinsLeft = math.max(0, spinsLeft or 0) + 1

			fn45("core-reroll")

			return
		end
	end

	s16()

	if ui and ui.pauseOverlayState then
		ui.pauseOverlayState.playHovered = false
		ui.pauseOverlayState.replayHovered = false
		ui.pauseOverlayState.forfeitHovered = false
		ui.pauseOverlayState.optionHovered = false
		ui.pauseOverlayState.toMainHovered = false
		ui.pauseOverlayState.buttonRopeDrop = {}
	end

	displayCoins = coins

	if battlefield and battlefield.baseHP then
		battlefield._prevBaseHP = battlefield.baseHP
	end

	if resetSymbolOddsAttentionBaseline then
		resetSymbolOddsAttentionBaseline()
	end

	if v1 == "spin" and (type(snapshot) ~= "table" or not snapshot.deferQuestInit) then
		require("src.game.stone").initializeRun(ui, battlefield, {
			wave = 1
		})
	end
end

function syncRunSaveSlotsToMenu()
	if Mainmenu and Mainmenu.setRunSaves then
		Mainmenu.setRunSaves(RunSaveSlots or {})
	end
end

function collectStoneQuestProgress()
	local v1 = {}

	if not ui or type(ui._stoneQuests) ~= "table" then
		return v1
	end

	local okStone, Stone = pcall(require, "src.game.stone")

	if not okStone or not Stone or not Stone.getQuestDef then
		return v1
	end

	for k, v2 in pairs(ui._stoneQuests) do
		local questDef = Stone.getQuestDef(k, v2)

		if questDef then
			v1[k] = {
				number = v2,
				current = tonumber(questDef.current or 0) or 0,
				completed = questDef.completed == true
			}
		end
	end

	return v1
end

function restoreStoneQuestProgress(a1)
	if not ui or type(a1) ~= "table" then
		return
	end

	local okStone, Stone = pcall(require, "src.game.stone")

	if not okStone or not Stone or not Stone.getQuestDef then
		return
	end

	ui._stoneQuests = ui._stoneQuests or {}

	for k, v2 in pairs(a1) do
		if type(v2) == "table" then
			local number = v2.number

			ui._stoneQuests[k] = number

			local questDef = Stone.getQuestDef(k, number)

			if questDef then
				questDef.current = math.max(0, math.min(tonumber(questDef.target or math.huge) or math.huge, tonumber(v2.current or 0) or 0))
				questDef.completed = v2.completed == true or questDef.current >= (tonumber(questDef.target or math.huge) or math.huge)
			end
		end
	end
end

function collectRunState()
	if battlefield then
		require("src.game.awakening").bindRun(battlefield)
	end

	local v1 = {}
	local okCores, Cores = pcall(require, "src.game.cores")

	if okCores and Cores and Cores.exportState then
		v1 = Cores.exportState()
	end

	local v2 = Hidden and Hidden.getState and Hidden.getState() or {}
	local v3 = WinPity and WinPity.getState and WinPity.getState() or {}
	local v4 = GradeFloor and GradeFloor.getState and GradeFloor.getState() or {}

	return {
		economy = {
			coins = coins,
			jungsu = jungsu,
			sessionPlayTimeSec = s37,
			spinsInWave = spinsInWave,
			spinsLeft = spinsLeft,
			paidBought = paidBought,
			paidSpinsInWave = paidSpinsInWave,
			spinCost = spinCost,
			spinCostStep = spinCostStep,
			lastSpinWasPaid = lastSpinWasPaid,
			lastSpinWasFirstPaid = lastSpinWasFirstPaid,
			lastPaidSpinCost = lastPaidSpinCost,
			lastPaidSpinCoinsBefore = lastPaidSpinCoinsBefore,
			lastPaidSpinIndex = lastPaidSpinIndex,
			lastPaidSpinCostIncreaseApplied = lastPaidSpinCostIncreaseApplied,
			freeSpinCredits = freeSpinCredits,
			nudgeSpinDiscountPending = nudgeSpinDiscountPending,
			spinCount = spinCount,
			coreSelectionsMade = coreSelectionsMade,
			coreFreeRerollsRemaining = coreFreeRerollsRemaining,
			first3Guarantee = s30
		},
		battlefield = {
			awakeningVersion = battlefield and battlefield.awakeningVersion or 10,
			baseHP = battlefield and battlefield.baseHP,
			originiteEarnedThisRun = battlefield and battlefield.originiteEarnedThisRun,
			originitePending = battlefield and battlefield.originitePending,
			originiteGateWins = battlefield and battlefield.originiteGateWins,
			originiteDefeatShare = battlefield and battlefield.originiteDefeatShare,
			shopDiscountUsed = battlefield and battlefield._shopDiscountUsed == true or nil,
			earlyBaseShieldUsed = battlefield and battlefield._earlyBaseShieldUsed,
			comebackGuaranteedSpinUsed = battlefield and battlefield._comebackGuaranteedSpinUsed,
			comebackGuaranteedSpinPending = battlefield and battlefield._comebackGuaranteedSpinPending,
			rosterSymbols = battlefield and battlefield.rosterSymbols or {},
			rosterUnits = battlefield and battlefield.rosterUnits or {},
			rosterSpawnMeta = battlefield and battlefield.rosterSpawnMeta or {},
			bonusEnemies = battlefield and battlefield.bonusEnemies or {}
		},
		slot = {
			grid = slot and slot.grid or {}
		},
		inventory = {
			purchased = require("src.game.combat").peddlers_pack.kept(ui and ui._itemPurchased),
			purchasedKeys = ui and ui._itemPurchasedKeys or {},
			panelNextId = ui and ui._itemPanelNextId or 0,
			itemShopPurchased = ui and ui._itemShopPurchased or {},
			itemShop = RunSave.captureItemShop(ui),
			ownedStones = ui and ui._ownedStones or {},
			stoneQuests = ui and ui._stoneQuests or {},
			stoneQuestProgress = collectStoneQuestProgress(),
			stoneOfferState = require("src.game.stone").exportRun(ui),
			freeRerollPending = ui and ui._freeRerollPending == true
		},
		nudge = {
			usedWaveId = ui and ui._nudgeUsedWaveId,
			usedSpinWaveId = ui and ui._nudgeUsedSpinWaveId,
			usedSpinIndex = ui and ui._nudgeUsedSpinIndex,
			bonusWaveId = ui and ui._nudgeBonusWaveId,
			bonusCount = ui and ui._nudgeBonusCount,
			reboundWaveId = ui and ui._reboundAxisWaveId,
			reboundSpinIndex = ui and ui._reboundAxisSpinIndex,
			reboundRequiredCol = ui and ui._reboundAxisRequiredCol,
			reboundPending = ui and ui._reboundAxisPending == true
		},
		machine = require("src.game.machines").get(),
		blast = {
			usedWaveId = ui and ui._blastUsedWaveId
		},
		cores = v1,
		endless = require("src.game.endless").exportRun(battlefield),
		campaign = require("src.game.run_report").exportCampaign(battlefield),
		coreChoice = exportCoreChoiceState and exportCoreChoiceState() or nil,
		quests = Quest and Quest.exportState and Quest.exportState() or {},
		hiddenLuck = v2,
		winPity = v3,
		gradeFloor = v4
	}
end

function clearRunSaveForStage(a1)
	local v1 = math.max(1, math.floor(tonumber(a1 or CurrentStage or 1) or 1))

	if require("src.game.endless").isActive(battlefield) then
		local endlessClearSlot = require("src.game.endless").clearSlot(v1)

		syncRunSaveSlotsToMenu()

		return endlessClearSlot
	end

	if type(RunSaveSlots) ~= "table" then
		RunSaveSlots = {}
	end

	local v2 = RunSaveSlots[v1] ~= nil

	RunSaveSlots[v1] = nil

	syncRunSaveSlotsToMenu()

	return v2
end

function __slotRunInTransit()
	if battlefield and battlefield.mode == "battle" then
		return true
	end

	return slot ~= nil and slot.spin ~= nil and slot.spin.active == true
end

function __slotTakeRunCheckpoint()
	__slotRunCheckpoint = nil

	if not battlefield or phase == "menu" or phase == "upgrade" then
		return
	end

	if battlefield.sandboxMode or battlefield.gameOver or battlefield.gameClear then
		return
	end

	local currentStage = math.max(1, math.floor(tonumber(battlefield.stage or battlefield.currentStage or CurrentStage or 1) or 1))
	local difficulty = math.max(1, math.min(3, math.floor(tonumber(battlefield.difficulty or 1) or 1)))

	__slotRunCheckpoint = RunSave.make(currentStage, difficulty, fn25(), collectRunState())
end

function __slotRunCheckpointTick()
	if __slotRunCheckpoint and not __slotRunInTransit() then
		__slotRunCheckpoint = nil
	end
end

function captureRunSaveForCurrentStage()
	if not battlefield or phase == "menu" or phase == "upgrade" then
		return false
	end

	local currentStage = math.max(1, math.floor(tonumber(battlefield.stage or battlefield.currentStage or CurrentStage or 1) or 1))

	if battlefield.gameOver or battlefield.gameClear then
		clearRunSaveForStage(currentStage)

		return false
	end

	local difficulty = math.max(1, math.min(3, math.floor(tonumber(battlefield.difficulty or 1) or 1)))
	local v1 = fn25()
	local v2 = __slotRunInTransit and __slotRunInTransit() and __slotRunCheckpoint or nil or RunSave.make(currentStage, difficulty, v1, collectRunState())

	if not v2 then
		return false
	end

	if require("src.game.endless").isActive(battlefield) then
		require("src.game.endless").setSlot(currentStage, v2)
		syncRunSaveSlotsToMenu()

		return true
	end

	RunSaveSlots = type(RunSaveSlots) == "table" and RunSaveSlots or {}
	RunSaveSlots[currentStage] = v2

	syncRunSaveSlotsToMenu()

	return true
end

function restorePurchasedItems(a1)
	if not ui then
		return
	end

	local list = {}
	local okItem, Item = pcall(require, "src.game.item")

	for i, item in ipairs(type(a1) == "table" and a1 or {}) do
		if type(item) == "table" then
			local v1 = item.key == "HuntersMark" and "05" or item.id or item.key

			if item.key == "GateNet" or tostring(item.id) == "12" then
				v1 = "12"
			end

			if item.key == "BattleCryItem" then
				v1 = "15"
			end

			if item.key == "HookChain" then
				v1 = "58"
			end

			if item.key == "VolleyManual" then
				v1 = "38"
			end

			local v10 = okItem and Item and Item.getById and Item.getById(v1) or nil
			local v11 = {}

			if v10 then
				for k, v2 in pairs(v10) do
					v11[k] = v2
				end
			end

			for k2, v3 in pairs(item) do
				v11[k2] = v3
			end

			if v10 and v10.key == "SturdyFist" then
				v11.basicAttackDamageBonus = v10.basicAttackDamageBonus
			elseif v10 and v10.key == "SturdyShield" then
				v11.maxHpBonus = nil
				v11.shieldMaxHpRatio, v11.shieldDuration = v10.shieldMaxHpRatio, v10.shieldDuration
			elseif v10 and v10.key == "FirstAid" then
				v11.healPct = v10.healPct
			elseif v10 and v10.key == "BrokenShield" then
				v11.damageReduction = nil
				v11.shieldMaxHpRatio, v11.shieldDuration = v10.shieldMaxHpRatio, v10.shieldDuration
				v11.triggerCooldown = v10.triggerCooldown
			elseif v10 and v10.key == "HuntersLens" then
				for k3, v4 in pairs(v10) do
					v11[k3] = v4
				end

				v11.level = math.max(1, math.min(3, math.floor(tonumber(item.level) or 1)))
				v11.damageTakenBonus = nil
			elseif v10 and v10.key == "RapidFireManual" then
				for k4, v5 in pairs(v10) do
					v11[k4] = v5
				end

				v11.level = math.max(1, math.min(2, math.floor(tonumber(item.level) or 1)))
				v11.attackCount, v11.bonusDamage = nil
			elseif v10 and v10.key == "EyeOfConfusion" then
				for k5, v6 in pairs(v10) do
					v11[k5] = v6
				end

				v11.level = math.max(1, math.min(2, math.floor(tonumber(item.level) or 1)))
				v11.triggerInterval = nil
			elseif v10 and v10.key == "DustCloak" then
				v11.blocks, v11.gearLevel, v11.rangeThreshold = v10.blocks, v10.gearLevel, v10.rangeThreshold
				v11.damageReduction = nil
			elseif v10 and v10.key == "FrontlineArmor" then
				v11.damageReduction = v10.damageReduction
				v11.stage, v11.initiallyUnlocked, v11.buildTypes = v10.stage, v10.initiallyUnlocked, v10.buildTypes
			elseif v10 and v10.key == "VanguardDrum" then
				v11.basicAttackBonus, v11.buffDuration = v10.basicAttackBonus, v10.buffDuration
			elseif v10 and v10.key == "AnkleTrap" then
				for k6, v7 in pairs(v10) do
					v11[k6] = v7
				end

				v11.level = math.max(1, math.min(3, math.floor(tonumber(item.level) or 1)))
				v11.bindTargets, v11.triggerDistanceFraction = nil
			elseif v10 and (v10.key == "CrownOfBlades" or v10.key == "WoodenWatchtower" or v10.key == "NecklaceOfUnity") then
				for k7, v8 in pairs(v10) do
					v11[k7] = v8
				end

				v11.level = 1
			elseif v10 and (v10.key == "GateNet" or v10.key == "OathHelm" or v10.key == "ScatterScope" or v10.key == "SolitaryOath" or v10.key == "TenseString" or v10.key == "CommandBanner" or v10.key == "CrossfireFlare") then
				for k8, v9 in pairs(v10) do
					v11[k8] = v9
				end

				v11.level = math.max(1, math.min(2, math.floor(tonumber(item.level) or 1)))

				if v10.key == "SolitaryOath" then
					v11.atkBonus, v11.damageReduction, v11.maxAllies = nil
				end
			end

			if v11.updateEffectString then
				pcall(v11.updateEffectString, v11)
			end

			list[#list + 1] = v11
		end
	end

	ui._itemPurchased = list
end

function applyRunSnapshot(a1)
	local v1 = RunSave.normalizeSnapshot(a1)

	if not v1 then
		return false
	end

	local state = v1.state or {}
	local economy = state.economy or {}
	local battlefield2 = state.battlefield or {}
	local inventory = state.inventory or {}
	local nudge = state.nudge or {}

	CurrentStage = v1.stage
	coins = math.max(0, tonumber(economy.coins or fn12()) or fn12())
	displayCoins = coins
	jungsu = math.max(0, tonumber(economy.jungsu or 0) or 0)
	displayJungsu = jungsu
	s37 = math.max(0, tonumber(economy.sessionPlayTimeSec or 0) or 0)
	spinsInWave = math.max(0, math.floor(tonumber(economy.spinsInWave or 0) or 0))
	spinsLeft = math.max(0, math.floor(tonumber(economy.spinsLeft or 0) or 0))
	paidBought = math.max(0, math.floor(tonumber(economy.paidBought or 0) or 0))
	paidSpinsInWave = math.max(0, math.floor(tonumber(economy.paidSpinsInWave or 0) or 0))
	spinCost = math.max(0, tonumber(economy.spinCost or 100) or 100)
	spinCostStep = math.max(0, tonumber(economy.spinCostStep or 50) or 50)
	lastSpinWasPaid = economy.lastSpinWasPaid == true
	lastSpinWasFirstPaid = economy.lastSpinWasFirstPaid == true
	lastPaidSpinCost = math.max(0, tonumber(economy.lastPaidSpinCost or 0) or 0)
	lastPaidSpinCoinsBefore = math.max(0, tonumber(economy.lastPaidSpinCoinsBefore or 0) or 0)
	lastPaidSpinIndex = math.max(0, math.floor(tonumber(economy.lastPaidSpinIndex or 0) or 0))
	lastPaidSpinCostIncreaseApplied = math.max(0, tonumber(economy.lastPaidSpinCostIncreaseApplied or 0) or 0)
	freeSpinCredits = math.max(0, math.floor(tonumber(economy.freeSpinCredits or 0) or 0))
	nudgeSpinDiscountPending = economy.nudgeSpinDiscountPending == true
	spinCount = math.max(0, math.floor(tonumber(economy.spinCount or 0) or 0))
	coreSelectionsMade = math.max(0, math.floor(tonumber(economy.coreSelectionsMade or 0) or 0))
	coreFreeRerollsRemaining = math.max(0, math.floor(tonumber(economy.coreFreeRerollsRemaining or 0) or 0))
	s30 = RunSave.copySerializable(economy.first3Guarantee) or {
		spins = 0,
		won = false,
		active = false
	}

	if battlefield then
		battlefield.stage = v1.stage
		battlefield.currentStage = v1.stage
		battlefield.difficulty = v1.difficulty
		battlefield.baseHP = math.max(0, tonumber(battlefield2.baseHP or battlefield.baseHP or 5) or 5)
		battlefield._prevBaseHP = battlefield.baseHP
		battlefield.originiteEarnedThisRun = math.max(0, tonumber(battlefield2.originiteEarnedThisRun or 0) or 0)
		battlefield.originitePending = math.max(0, math.floor(tonumber(battlefield2.originitePending or 0) or 0))
		battlefield.originiteGateWins = math.max(0, math.min(4, math.floor(tonumber(battlefield2.originiteGateWins or 0) or 0)))
		battlefield.originiteDefeatShare = tonumber(battlefield2.originiteDefeatShare)
		battlefield._shopDiscountUsed = battlefield2.shopDiscountUsed == true or nil
		battlefield._earlyBaseShieldUsed = battlefield2.earlyBaseShieldUsed == true
		battlefield._comebackGuaranteedSpinUsed = battlefield2.comebackGuaranteedSpinUsed == true
		battlefield._comebackGuaranteedSpinPending = battlefield2.comebackGuaranteedSpinPending == true

		require("src.game.endless").importRun(battlefield, state.endless)
		require("src.game.run_report").importCampaign(battlefield, state.campaign)

		battlefield.rosterSymbols = RunSave.copySerializable(battlefield2.rosterSymbols) or {}
		battlefield.rosterUnits = RunSave.copySerializable(battlefield2.rosterUnits) or {}

		require("src.game.awakening").bindRun(battlefield, battlefield2.awakeningVersion or 4)

		battlefield.rosterSpawnMeta = RunSave.copySerializable(battlefield2.rosterSpawnMeta) or {}
		battlefield.bonusEnemies = RunSave.copySerializable(battlefield2.bonusEnemies) or {}

		local okFaction, Faction = pcall(require, "src.data.faction")
		local imprintSlots = require("src.data.constants").imprint.slots

		for i, rosterUnit in ipairs(battlefield.rosterUnits) do
			require("src.data.constants").evolution.rebaseLegacyAbsorbStats(rosterUnit)

			rosterUnit.index = i
			rosterUnit.allyRef = nil
			rosterUnit.anim = {
				frame = 1,
				name = "idle",
				t = 0
			}

			if rosterUnit.isShadowMinion then
				require("src.ui.effects").shadow_minion.apply(rosterUnit)
			end

			rosterUnit.randomOption = rosterUnit.randomOptions and rosterUnit.randomOptions[1] or rosterUnit.randomOption

			if rosterUnit.grade == "special" then
				rosterUnit.maxImprintSlots = imprintSlots.special
			end

			if okFaction and Faction and Faction.apply then
				Faction.apply(rosterUnit)
			end
		end

		battlefield.wave = battlefield.wave or {}
		battlefield.wave.id = math.max(0, v1.wave - 1)
		battlefield.wave.active = false
		battlefield.waveId = v1.wave
		battlefield.mode = "spin"
		battlefield.gameOver = false
		battlefield.gameClear = false
		battlefield.gameOverT = 0
		battlefield.baseDamageBuffer = 0
		battlefield.baseDamageTimer = 0
		battlefield.allies = {}
		battlefield.enemies = {}
		battlefield.projectiles = {}
		battlefield.meteors = {}
	end

	if setCoreChoiceState then
		setCoreChoiceState(state.coreChoice)
	end

	if slot and type(state.slot) == "table" and type(state.slot.grid) == "table" then
		slot.grid = RunSave.copySerializable(state.slot.grid) or slot.grid
		slot.reels = {}

		if slot.restoreStoppedReels then
			slot:restoreStoppedReels()
		end
	end

	if ui then
		ui.coinsBalanceTarget = coins
		ui.jungsuBalance = jungsu
		ui.jungsuBalanceTarget = jungsu
		ui._hpCountImpact = {
			value = battlefield and battlefield.baseHP or 0
		}

		restorePurchasedItems(inventory.purchased)

		ui._itemPurchasedKeys = RunSave.copySerializable(inventory.purchasedKeys) or {}
		ui._itemPanelNextId = math.max(0, math.floor(tonumber(inventory.panelNextId or 0) or 0))
		ui._itemShopPurchased = RunSave.copySerializable(inventory.itemShopPurchased) or {}

		RunSave.restoreItemShop(ui, inventory.itemShop)

		ui._ownedStones = RunSave.copySerializable(inventory.ownedStones) or {}
		ui._stoneQuests = RunSave.copySerializable(inventory.stoneQuests) or {}
		ui._freeRerollPending = inventory.freeRerollPending == true
		ui._nudgeUsedWaveId = nudge.usedWaveId
		ui._nudgeUsedSpinWaveId = nudge.usedSpinWaveId
		ui._nudgeUsedSpinIndex = nudge.usedSpinIndex
		ui._nudgeBonusWaveId = nudge.bonusWaveId
		ui._nudgeBonusCount = math.max(0, math.floor(tonumber(nudge.bonusCount or 0) or 0))
		ui._reboundAxisWaveId = nudge.reboundWaveId
		ui._reboundAxisSpinIndex = nudge.reboundSpinIndex
		ui._reboundAxisRequiredCol = nudge.reboundRequiredCol
		ui._reboundAxisPending = nudge.reboundPending == true
		ui._blastUsedWaveId = (state.blast or {}).usedWaveId
		ui._blastAim = nil
	end

	if __slotApplyMachineSkin then
		__slotApplyMachineSkin(state.machine or "nudge")
	end

	restoreStoneQuestProgress(inventory.stoneQuestProgress)

	local okCores, Cores = pcall(require, "src.game.cores")

	if okCores and Cores and Cores.importState then
		Cores.importState(state.cores)
	end

	if Quest and Quest.importState then
		Quest.importState(state.quests)
	end

	require("src.game.stone").restoreRun(ui, battlefield, inventory.stoneOfferState)

	if Hidden and Hidden.importState then
		Hidden.importState(state.hiddenLuck)
	end

	if WinPity and WinPity.importState then
		WinPity.importState(state.winPity)
	end

	if GradeFloor and GradeFloor.importState then
		GradeFloor.importState(state.gradeFloor)
	end

	_G.__hiddenLuckDebug = Hidden and Hidden.getState and Hidden.getState() or {}
	phase = "spin"
	prepIdleT = 0
	uiLocked = false

	if waveTimer then
		waveTimer.dur = fn11()
		waveTimer.t = 0
		waveTimer.state = "countdown"
		waveTimer.fadeT = 0
		waveTimer.appearT = 0
	end

	if resetSymbolOddsAttentionBaseline then
		resetSymbolOddsAttentionBaseline()
	end

	return true
end

function beginRunFromMenuSelection(a1, a2, a3, a4, a5)
	local stage = math.max(1, math.floor(tonumber(a1 or 1) or 1))
	__slotAutoPasWaveActive = webMenu.writable
		or webMenu.writeSmoke and __slotAutoPasWaveTracer and stage == 1 and not a3 and not a5
	local v1 = a3 and RunSaveSlots and RunSaveSlots[stage] or nil

	if a5 then
		v1 = a3 and require("src.game.endless").slot(stage) or nil
		a2 = require("src.game.endless").DIFFICULTY
	end

	if not a3 then
		__slotSettleSlotOriginite(a5 and require("src.game.endless").slot(stage) or RunSaveSlots and RunSaveSlots[stage])
	end

	local difficulty = math.max(1, math.min(3, math.floor(tonumber(v1 and v1.difficulty or a2 or 1) or 1)))

	if __slotApplyMachineSkin then
		__slotApplyMachineSkin(v1 and v1.state and v1.state.machine or a4 or "nudge")
	end

	restartGameSession({
		skipIntro = true,
		targetPhase = "spin",
		stage = stage,
		difficulty = difficulty,
		deferQuestInit = v1 ~= nil,
		endless = a5 == true
	})

	if v1 and applyRunSnapshot(v1) then
		require("src.game.combat").battle_speed.noteStart(battlefield)

		if s11 then
			s11({
				captureRun = false
			})
		end

		return true
	end

	if battlefield then
		battlefield.stage = stage
		battlefield.currentStage = stage
		battlefield.difficulty = difficulty
	end

	require("src.game.stone").initializeRun(ui, battlefield, {
		wave = 1
	})
	captureRunSaveForCurrentStage()

	if s11 then
		s11({
			captureRun = false,
			webCheckpointTracer = __slotAutoPasWaveActive and (not webMenu.writable or not v1)
		})
	end

	return false
end

local function fn58()
	local slotBookIcon = ui and ui.slotBookIcon
	local ui2 = loadedAssets and loadedAssets.ui
	local slotBook = ui2 and ui2.slotBook
	local slotBookShadow = ui2 and ui2.slotBookShadow

	if not slotBookIcon or slotBookIcon.enabled == false or not slotBook or not slotBookShadow or not lastLayout or not lastLayout.slotPanel then
		return nil
	end

	local slotPanel = lastLayout.slotPanel
	local v1 = slotPanel.x + slotPanel.w
	local v2 = slotPanel.y
	local scale = slotBookIcon.scale or 1
	local v3 = slotBgJitter and slotBgJitter.x or 0
	local v4 = slotBgJitter and slotBgJitter.y or 0
	local v5 = math.floor((spinShake.x or 0) + v3 + 0)
	local v6 = math.floor((slotBgAnim and slotBgAnim.y or 0) + (spinShake.y or 0) + (ui and ui.slot and ui.slot.stickyOffsetY or 0) + fn46() + v4 + 0.5)
	local width = slotBook:getWidth()
	local height = slotBook:getHeight()
	local v7 = math.floor(v1 - width * scale * 0.5 + (slotBookIcon.offsetX or 0) + v5 + 0.5)
	local v8 = math.floor(v2 - height * scale + (slotBookIcon.offsetY or 0) + v6 + 0.5)

	return {
		dx = v7,
		dy = v8,
		scale = scale,
		bw = width,
		bh = height,
		book = slotBook,
		shadow = slotBookShadow,
		bookData = ui2 and ui2.slotBookData
	}
end

local function fn59(mouseX, mouseY)
	if battlefield and battlefield.gameOver then
		return false
	end

	if battlefield and battlefield.imprintModal and battlefield.imprintModal.active then
		return false
	end

	if ui and ui.pauseOverlayState and ui.pauseOverlayState.active then
		return false
	end

	if fn54(mouseX, mouseY) then
		return false
	end

	local v1 = fn58()

	if not v1 then
		return false
	end

	local dx = v1.dx
	local dy = v1.dy
	local scale = v1.scale
	local bw = v1.bw
	local bh = v1.bh
	local v2 = (mouseX - dx) / math.max(0.0001, scale)
	local v3 = (mouseY - dy) / math.max(0.0001, scale)

	if v2 < 0 or v3 < 0 or bw <= v2 or bh <= v3 then
		return false
	end

	if not v1.bookData or not v1.bookData.getPixel then
		return true
	else
		local v4 = math.floor(v2)
		local v5 = math.floor(v3)
		local pxR, pxG, pxB, pxA = v1.bookData:getPixel(v4, v5)

		return pxA and pxA > 0.05
	end
end

local function fn60()
	if not backgroundSlotLeftImage then
		return nil
	end

	local v1 = slotBgJitter and slotBgJitter.x or 0
	local v2 = slotBgJitter and slotBgJitter.y or 0
	local v3 = math.floor((spinShake and spinShake.x or 0) + v1 + 0)
	local v4 = math.floor((slotBgAnim and slotBgAnim.y or 0) + (spinShake and spinShake.y or 0) + (ui and ui.slot and ui.slot.stickyOffsetY or 0) + fn46() + v2 + 0.5)
	local v5 = M.slotLeftBackgroundAlphaBounds

	return {
		x = v3 + v5.x,
		y = v4 + v5.y,
		w = v5.w,
		h = v5.h
	}
end

local function fn61(mouseX, mouseY)
	if battlefield and battlefield.imprintModal and battlefield.imprintModal.active then
		return false
	end

	if ui and ui.pauseOverlayState and ui.pauseOverlayState.active then
		return false
	end

	if fn54(mouseX, mouseY) then
		return false
	end

	local v1 = fn60()

	return v1 and mouseX >= v1.x and mouseX <= v1.x + v1.w and mouseY >= v1.y and mouseY <= v1.y + v1.h
end

local function fn62()
	local spinLeftTooltipState = ui and ui.spinLeftTooltipState
	local fade = spinLeftTooltipState and tonumber(spinLeftTooltipState.fade or 0) or 0

	if fade <= 0.001 or not ui or not ui.tooltip or not ui.virtual then
		return
	end

	local rect = spinLeftTooltipState.rect or fn60()

	if not rect then
		return
	end

	local Language2 = require("src.data.language")
	local text = Language2.getText("slot_remaining_spins_tooltip", _G.currentGameLang or "ko")
	local font = ui.tooltip and ui.tooltip.font or ui.font

	if not font or not text then
		return
	end

	love.graphics.setFont(font)

	local v1 = 4
	local v2 = 4
	local v3 = math.floor(font:getWidth(text) + v1 * 2 + 0.5)
	local v4 = math.floor(font:getHeight() + v1 * 2 + 0.5)
	local v5 = math.floor(rect.x + rect.w * 0.5 - v3 * 0.5 + 0.5)
	local v6 = math.floor(rect.y - v4 - v2 + 0.5)

	if v6 < 0 then
		v6 = math.floor(rect.y + rect.h + v2 + 0.5)
	end

	local v7 = math.max(0, math.min(v5, ui.virtual.W - v3))
	local v8 = math.max(0, math.min(v6, ui.virtual.H - v4))

	if ui.tooltip.drawPixelRoundedRect then
		ui.tooltip:drawPixelRoundedRect(v7, v8, v3, v4, {
			0,
			0,
			0,
			0.95 * fade
		}, nil)
	else
		love.graphics.setColor(0, 0, 0, 0.95 * fade)
		love.graphics.rectangle("fill", v7, v8, v3, v4)
	end

	local text2 = Language2.getText("keyword_core", _G.currentGameLang or "ko")
	local v9, v10 = tostring(text):find(text2, 1, true)
	local v11 = v7 + v1
	local v12 = v8 + v1 - 1
	local v13 = {
		1,
		1,
		1,
		fade
	}
	local v14 = {
		0.95,
		0.74,
		0.32,
		fade
	}

	if not v9 or not v10 then
		love.graphics.setColor(v13)
		love.graphics.print(text, v11, v12)
	else
		local v15 = text:sub(1, v9 - 1)
		local v16 = text:sub(v9, v10)
		local v17 = text:sub(v10 + 1)

		if v15 ~= "" then
			love.graphics.setColor(v13)
			love.graphics.print(v15, v11, v12)

			v11 = v11 + font:getWidth(v15)
		end

		love.graphics.setColor(v14)
		love.graphics.print(v16, v11, v12)

		local v18 = v11 + font:getWidth(v16)

		if v17 ~= "" then
			love.graphics.setColor(v13)
			love.graphics.print(v17, v18, v12)
		end
	end

	love.graphics.setColor(1, 1, 1, 1)
end

local function fn63()
	local v1 = scrollIntroAnim
	local scrollIntroAnim2 = loadedAssets and loadedAssets.ui and loadedAssets.ui.scrollIntroAnim

	if not v1 or not scrollIntroAnim2 or v1.slideState ~= "slide" and v1.slideState ~= "done" then
		return nil
	end

	local frameW = scrollIntroAnim2.frameW
	local frameH = scrollIntroAnim2.frameH

	if not frameW or not frameH or not (frameW > 0) or not (frameH > 0) then
		return nil
	end

	local scrollIntroAnim3 = ui and ui.scrollIntroAnim
	local scale = scrollIntroAnim3 and scrollIntroAnim3.scale or 1
	local v2 = ui and ui.virtual and ui.virtual.W or 640
	local v3 = ui and ui.virtual and ui.virtual.H or 360
	local v4 = math.floor((v2 - frameW * scale) * 0.5 + 0.5)
	local v5 = math.floor((v3 - frameH * scale) * 0.5 + 0.5)
	local v6 = scrollIntroAnim3 and scrollIntroAnim3.x ~= nil and scrollIntroAnim3.x or v4
	local v7 = (scrollIntroAnim3 and scrollIntroAnim3.y ~= nil and scrollIntroAnim3.y or v5) + (v1.slideY or 0)

	return {
		x = math.floor(v6 + 0.5),
		y = math.floor(v7 + 0.5),
		w = math.floor(frameW * scale + 0.5),
		h = math.floor(frameH * scale + 0.5)
	}
end

local function fn64(mouseX, mouseY)
	local v1 = fn63()

	if not v1 or mouseX < v1.x or mouseX >= v1.x + v1.w or mouseY < v1.y or mouseY >= v1.y + v1.h then
		return false
	end

	local v2 = scrollIntroAnim
	local scrollIntroAnim2 = loadedAssets and loadedAssets.ui and loadedAssets.ui.scrollIntroAnim
	local imageData = scrollIntroAnim2 and scrollIntroAnim2.imageData
	local frameW = scrollIntroAnim2 and scrollIntroAnim2.frameW
	local frameH = scrollIntroAnim2 and scrollIntroAnim2.frameH

	if not v2 or not imageData or not frameW or not frameH or not (frameW > 0) or not (frameH > 0) then
		return true
	end

	local v3 = math.floor((mouseX - v1.x) * frameW / math.max(1, v1.w))
	local v4 = math.floor((mouseY - v1.y) * frameH / math.max(1, v1.h))

	if v3 < 0 or frameW <= v3 or v4 < 0 or frameH <= v4 then
		return false
	end

	local frameCount = scrollIntroAnim2.frameCount or 1
	local frame = math.max(1, math.min(frameCount, (v2.frame or 0) + 1))
	local v5, v6, v7, v8, v9 = pcall(imageData.getPixel, imageData, (frame - 1) * frameW + v3, v4)

	return v5 and (v9 or 0) > 0.05
end

local function fn65()
	if not ui or not ui._deferredCoreSelect then
		return 1, 1, 0
	end

	local returnPrompt = ui.scrollIntroAnim and ui.scrollIntroAnim.returnPrompt or {}
	local now = love.timer.getTime()
	local returnPromptT0 = ui._deferredCoreSelect._returnPromptT0 or now
	local v1 = math.max(0, now - returnPromptT0) * math.pi * 2 * (returnPrompt.pulseHz or 0.55)
	local v2 = 0.5 - 0.5 * math.cos(v1)
	local v3 = 1 + (returnPrompt.scaleAmp or 0.04) * v2
	local v4 = 1 - (1 - math.max(0, math.min(1, returnPrompt.minAlpha or 0.94))) * v2
	local v5, v6, v7 = require("src.ui.effects").core_selection.values(ui, now)

	return math.max(v3, v6), v4, math.max(v2, v7)
end

function hitTestDeferredCoreSelectIcon(mouseX, mouseY)
	if not ui or not ui._deferredCoreSelect then
		return false
	end

	if fn54(mouseX, mouseY) then
		return false
	end

	return fn64(mouseX, mouseY)
end

function drawDeferredCoreSelectIcon()
	if not ui or not ui._deferredCoreSelect then
		return
	end

	local v1 = scrollIntroAnim
	local scrollIntroAnim2 = loadedAssets and loadedAssets.ui and loadedAssets.ui.scrollIntroAnim
	local image = scrollIntroAnim2 and scrollIntroAnim2.image
	local frame = scrollIntroAnim2 and scrollIntroAnim2.quads and scrollIntroAnim2.quads[math.max(1, math.min(scrollIntroAnim2.frameCount or 1, (v1 and v1.frame or 0) + 1))]
	local v2 = fn63()

	if not v1 or not image or not frame or not v2 then
		return
	end

	ui._coreSelectReturnHover = ui._coreSelectReturnHover or {
		hard = false,
		u = 0
	}

	local coreSelectReturnHover = ui._coreSelectReturnHover
	local mouseX = tooltip and tooltip.mouseX or -9999
	local mouseY = tooltip and tooltip.mouseY or -9999
	local v3 = canResumeDeferredCoreSelect() and mouseX ~= -9999 and hitTestDeferredCoreSelectIcon(mouseX, mouseY) or false

	coreSelectReturnHover.hard = v3

	local v4 = v3 and 1 or 0

	coreSelectReturnHover.u = (coreSelectReturnHover.u or 0) + (v4 - (coreSelectReturnHover.u or 0)) * 0.25

	local v5 = math.max(0, math.min(1, coreSelectReturnHover.u or 0))
	local v6, v7, v8 = fn65()
	local frameW = scrollIntroAnim2.frameW
	local frameH = scrollIntroAnim2.frameH
	local v9 = v2.w / math.max(1, frameW) * v6
	local v10 = v2.x + v2.w * 0.5
	local v11 = v2.y + v2.h * 0.5
	local v12 = v10 - frameW * v9 * 0.5
	local v13 = v11 - frameH * v9 * 0.5

	love.graphics.push("all")

	local v14 = M and M.getBtnHoverOutlineShader and M.getBtnHoverOutlineShader()

	if v14 then
		local returnPrompt = ui.scrollIntroAnim and ui.scrollIntroAnim.returnPrompt or {}
		local outlineColor = returnPrompt.outlineColor or {
			1,
			0.68,
			0.22,
			1
		}
		local v15 = {
			0.9294117647058824,
			0.9019607843137255,
			0.9529411764705882
		}

		v14:send("texelStep", {
			1 / math.max(1, image:getWidth() * v9),
			1 / math.max(1, image:getHeight() * v9)
		})
		v14:send("outlineColor", {
			outlineColor[1] + (v15[1] - outlineColor[1]) * v5,
			outlineColor[2] + (v15[2] - outlineColor[2]) * v5,
			outlineColor[3] + (v15[3] - outlineColor[3]) * v5,
			math.min(1, 0.28 + 0.32 * v8 + 0.4 * v5)
		})
		v14:send("threshold", 0.01)
		v14:send("radiusPx", returnPrompt.outlineRadiusPx or 2)
		love.graphics.setShader(v14)
		love.graphics.setColor(1, 1, 1, 1)
		love.graphics.draw(image, frame, v12, v13, 0, v9, v9)
	end

	love.graphics.pop()
end

local function fn66(mouseX, mouseY)
	local loaded2 = package.loaded and package.loaded["src.ui.imprint"]

	return loaded2 and loaded2.isSkillFrameHovered and loaded2.isSkillFrameHovered(mouseX, mouseY) or false
end

local function fn67(mouseX, mouseY)
	if battlefield and battlefield.imprintModal and battlefield.imprintModal.active then
		return false
	end

	if ui and ui.pauseOverlayState and ui.pauseOverlayState.active then
		return false
	end

	if battlefield and battlefield.classSelect then
		return false
	end

	if fn54(mouseX, mouseY) then
		return false
	end

	if fn66(mouseX, mouseY) then
		return false
	end

	return fn64(mouseX, mouseY)
end

local function fn68()
	if tooltip and tooltip.mouseX and tooltip.mouseY and fn66(tooltip.mouseX, tooltip.mouseY) then
		return
	end

	local coreScrollTooltipState = ui and ui.coreScrollTooltipState
	local fade = coreScrollTooltipState and tonumber(coreScrollTooltipState.fade or 0) or 0

	if fade <= 0.001 or not ui or not ui.tooltip or not ui.virtual then
		return
	end

	local rect = coreScrollTooltipState.rect or fn63()

	if not rect then
		return
	end

	local text = require("src.data.language").getText("core_scroll_remaining_spins_tooltip", _G.currentGameLang or "ko")
	local font = ui.tooltip and ui.tooltip.font or ui.font

	if not font or not text then
		return
	end

	love.graphics.setFont(font)

	local v1 = 4
	local v2 = 4
	local v3 = math.floor(font:getWidth(text) + v1 * 2 + 0.5)
	local v4 = math.floor(font:getHeight() + v1 * 2 + 0.5)
	local v5 = math.floor(rect.x + rect.w * 0.5 - v3 * 0.5 + 0.5)
	local v6 = math.floor(rect.y + rect.h + v2 + 0.5)

	if v6 + v4 > ui.virtual.H then
		v6 = math.floor(rect.y - v4 - v2 + 0.5)
	end

	local v7 = math.max(0, math.min(v5, ui.virtual.W - v3))
	local v8 = math.max(0, math.min(v6, ui.virtual.H - v4))

	if ui.tooltip.drawPixelRoundedRect then
		ui.tooltip:drawPixelRoundedRect(v7, v8, v3, v4, {
			0,
			0,
			0,
			0.95 * fade
		}, nil)
	else
		love.graphics.setColor(0, 0, 0, 0.95 * fade)
		love.graphics.rectangle("fill", v7, v8, v3, v4)
	end

	love.graphics.setColor(1, 1, 1, fade)
	love.graphics.print(text, v7 + v1, v8 + v1 - 1)
	love.graphics.setColor(1, 1, 1, 1)
end

local function fn69(a1)
	a1 = tonumber(a1) or 0

	local v1 = math.floor(a1 + 0.5)

	if math.abs(a1 - v1) < 0.05 then
		return string.format("%d%%", v1)
	end

	return string.format("%.1f%%", a1)
end

local function fn70()
	local total2 = 0
	local okCores, Cores = pcall(require, "src.game.cores")

	if not okCores or not Cores or not Cores.getJokerChance then
		local v1 = okCores and Cores and Cores.getRuntimeActive and Cores.getRuntimeActive(fn25()) or nil

		for i, item in ipairs(type(v1) == "table" and v1 or {}) do
			if item and item.key == "Wildcard" then
				total2 = total2 + 0.02
			elseif item and item.key == "JokerSeed" then
				total2 = total2 + 0.015
			end
		end
	else
		total2 = tonumber(Cores.getJokerChance(fn25()) or 0) or 0
	end

	return math.max(0, math.min(0.05, total2 or 0))
end

local function fn71()
	local v1 = {
		{
			iconKey = "W",
			key = "W"
		},
		{
			iconKey = "A",
			key = "A"
		},
		{
			iconKey = "S",
			key = "S"
		},
		{
			iconKey = "H",
			key = "H"
		},
		{
			iconKey = "M",
			key = "M"
		},
		{
			iconKey = "D",
			key = "D"
		},
		{
			iconKey = "joker_tooltip",
			key = "Joker"
		}
	}
	local symbolWeights = Constants and Constants.slot and Constants.slot.symbolWeights or {}
	local v2 = symbolWeights
	local okCores, Cores = pcall(require, "src.game.cores")

	if okCores and Cores and Cores.getProjectedSymbolWeights then
		local v3 = fn25()
		local v4 = (freeSpinCredits or 0) <= 0 and not __slotHasGoldToothFreeSpin()
		local v5, v6 = Cores.getProjectedSymbolWeights(v3, {
			isPaidSpin = v4
		})

		if v5 then
			symbolWeights = v5
		end

		if v6 then
			v2 = v6
		end
	end

	local total2 = 0
	local total3 = 0

	for i, item in ipairs(v1) do
		if item.key ~= "Joker" then
			total2 = total2 + math.max(0, tonumber(v2[item.key] or 0) or 0)
			total3 = total3 + math.max(0, tonumber(symbolWeights[item.key] or 0) or 0)
		end
	end

	local v7 = fn70()
	local list = {}

	for j, item2 in ipairs(v1) do
		local v8 = 0
		local v9 = 0

		if item2.key == "Joker" then
			v8 = v7 * 100
			v9 = 0
		elseif total3 > 0 then
			v8 = math.max(0, tonumber(symbolWeights[item2.key] or 0) or 0) / total3 * (1 - v7) * 100

			if total2 > 0 then
				v9 = math.max(0, tonumber(v2[item2.key] or 0) or 0) / total2 * (1 - v7) * 100
			else
				v9 = 0.16666666666666666 * (1 - v7) * 100
			end
		else
			v8 = 0.16666666666666666 * (1 - v7) * 100
			v9 = 0.16666666666666666 * (1 - v7) * 100
		end

		local v10 = item2.key == "Joker" and loadedAssets and loadedAssets.tooltipStatIcons and loadedAssets.tooltipStatIcons.joker_tooltip or loadedAssets and loadedAssets.iconsSmall and loadedAssets.iconsSmall[item2.iconKey]

		table.insert(list, {
			key = item2.key,
			icon = v10,
			text = fn69(v8),
			probability = v8,
			locked = v8 <= 0.0001,
			boosted = v8 > v9 + 0.05
		})
	end

	return list
end

local function fn72(a1)
	local v1 = {}

	for i, item in ipairs(a1 or {}) do
		v1[i] = string.format("%s:%.9f", tostring(item.key or i), tonumber(item.probability or 0) or 0)
	end

	return table.concat(v1, "|")
end

function resetSymbolOddsAttentionBaseline()
	if not ui then
		return
	end

	local symbolOddsTooltipState = ui.symbolOddsTooltipState or {}

	symbolOddsTooltipState.fade = 0
	symbolOddsTooltipState.hovered = false
	symbolOddsTooltipState.cursor = nil
	symbolOddsTooltipState.attentionT = nil
	symbolOddsTooltipState.attentionDur = nil
	symbolOddsTooltipState.oddsFingerprint = fn72(fn71())
	ui.symbolOddsTooltipState = symbolOddsTooltipState
end

local function fn73(img, alphaThreshold)
	if not img then
		return nil
	end

	alphaThreshold = alphaThreshold or 0.01

	local v1 = tostring(img) .. ":" .. tostring(alphaThreshold)

	if M.alphaBoundsCache[v1] then
		return M.alphaBoundsCache[v1]
	end

	local imgW, imgH = img:getDimensions()
	local v2 = imgW
	local v3 = imgH
	local v4 = -1
	local v5 = -1

	for i = 0, imgH - 1 do
		for j = 0, imgW - 1 do
			local pxR, pxG, pxB, pxA = img:getPixel(j, i)

			if alphaThreshold < pxA then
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

	if v4 < v2 or v5 < v3 then
		return nil
	end

	local v6 = {
		x = v2,
		y = v3,
		w = v4 - v2 + 1,
		h = v5 - v3 + 1
	}

	M.alphaBoundsCache[v1] = v6

	return v6
end

if jit then
	jit.on(fn73, true)
end

function __slotWarmHeadBounds()
	local v1 = (ui and ui.monster and ui.monster.headHover or {}).alphaThreshold or 0.01

	if backgroundMonsterHeadData then
		pcall(fn73, backgroundMonsterHeadData, v1)
	end

	if backgroundMonsterHeadLaughData then
		pcall(fn73, backgroundMonsterHeadLaughData, v1)
	end
end

local function fn74(rect, a1, fade)
	local v1 = fn71()
	local font = ui and ui.tooltip and ui.tooltip.font or ui.font

	if font then
		love.graphics.setFont(font)
	end

	local function fn122(text2)
		local v35 = rawget(_G, "measureChineseMixedTextWidth")

		if type(v35) == "function" then
			local ok, res = pcall(v35, text2, font)

			if ok and type(res) == "number" then
				return res
			end
		end

		return font and font:getWidth(text2) or 0
	end

	fade = fade or 1

	local padPx = ui and ui.tooltip and ui.tooltip.padPx or math.floor(6 * (ui.scale or 1) + 0.5)
	local v2 = math.max(1, math.floor(5 * (ui.scale or 1) + 0.5))
	local v3 = font and font:getHeight() or 8
	local v4 = math.max(8, math.floor(v3 * 0.92 + 0.5))
	local v5 = math.max(5, math.floor(7 * (ui.scale or 1) + 0.5))
	local slotLock = loadedAssets and loadedAssets.ui and loadedAssets.ui.slotLock
	local tooltipLockScale = slotLock and (ui and ui.slotBookIcon and ui.slotBookIcon.tooltipLockScale or 1) or 1
	local v6 = slotLock and math.floor(slotLock:getWidth() * tooltipLockScale + 0.5) or math.max(8, math.floor(v3 * 0.75 + 0.5))
	local v7 = slotLock and math.floor(slotLock:getHeight() * tooltipLockScale + 0.5) or math.max(7, math.floor(v3 * 0.7 + 0.5))
	local text = Language.getText("slot_symbols_title", _G.currentGameLang or "ko")
	local v8 = v3
	local v9 = v2 + 2
	local v10 = v2 + 2
	local v11 = v8 + v9 + 1 + v10
	local v12 = fn122(text)
	local v13 = v11

	for i, item in ipairs(v1) do
		local v14 = v4
		local v15 = v4

		if item.icon then
			local imgW, imgH = item.icon:getDimensions()
			local v16 = math.max(1, math.floor(v4 / math.max(1, imgH) + 0.5))

			v14, v15 = imgW * v16, imgH * v16
			item._iconScale = v16
			item._iconW = v14
			item._iconH = v15
		end

		item._rowH = math.max(v3, v15, item.locked and v7 or 0)

		local locked = item.locked and v6 or fn122(item.text)

		v12 = math.max(v12, v14 + v5 + locked)
		v13 = v13 + item._rowH
	end

	local v17 = v13 + math.max(0, #v1 - 1) * v2
	local tooltipPadLeftPx = ui and ui.slotBookIcon and ui.slotBookIcon.tooltipPadLeftPx or math.floor(2 * (ui.scale or 1) + 0.5)
	local tooltipPadRightPx = ui and ui.slotBookIcon and ui.slotBookIcon.tooltipPadRightPx or math.floor(2 * (ui.scale or 1) + 0.5)
	local tooltipPadTopPx = ui and ui.slotBookIcon and ui.slotBookIcon.tooltipPadTopPx or math.floor(2 * (ui.scale or 1) + 0.5)
	local tooltipPadBottomPx = ui and ui.slotBookIcon and ui.slotBookIcon.tooltipPadBottomPx or math.floor(3 * (ui.scale or 1) + 0.5)
	local v18 = padPx * 2 + tooltipPadLeftPx + tooltipPadRightPx + v12
	local v19 = padPx * 2 + tooltipPadTopPx + tooltipPadBottomPx + v17
	local tooltipGapPx = ui and ui.slotBookIcon and ui.slotBookIcon.tooltipGapPx or math.floor(6 * (ui.scale or 1) + 0.5)
	local v20
	local v21

	if type(rect) == "table" then
		v20 = math.floor((rect.x or 0) + ((rect.w or 0) - v18) * 0.5 + 0.5)
		v21 = math.floor((rect.y or 0) + (rect.h or 0) + tooltipGapPx + 0.5)
	else
		v20 = math.floor((rect or 0) + tooltipGapPx + 0.5)
		v21 = math.floor((a1 or 0) + tooltipGapPx + 0.5)
	end

	if v20 + v18 > ui.virtual.W - 2 then
		v20 = ui.virtual.W - 2 - v18
	end

	if v21 + v19 > ui.virtual.H - 2 then
		v21 = ui.virtual.H - 2 - v19
	end

	if v20 < 2 then
		v20 = 2
	end

	if v21 < 2 then
		v21 = 2
	end

	local v22 = math.floor(v20 + 0.5)
	local v23 = math.floor(v21 + 0.5)
	local v24 = {
		0,
		0,
		0,
		math.min(1, 0.85 * fade)
	}

	if ui and ui.tooltip and ui.tooltip.drawPixelRoundedRect then
		ui.tooltip:drawPixelRoundedRect(v22, v23, v18, v19, v24, nil)
	else
		love.graphics.setColor(v24[1], v24[2], v24[3], v24[4])
		love.graphics.rectangle("fill", v22, v23, v18, v19, 6, 6)
	end

	local v25 = math.floor(v20 + padPx + tooltipPadLeftPx + 0.5)
	local v26 = math.floor(v21 + padPx + tooltipPadTopPx + 0.5)

	love.graphics.setColor(0.83, 0.78, 0.64, fade)
	love.graphics.print(text, v25, v26)

	local v27 = math.floor(v26 + v8 + v9 + 1 + 0.5)

	love.graphics.setColor(0.35, 0.35, 0.35, 0.8 * fade)
	love.graphics.rectangle("fill", v25, v27, v12, 1)

	local v28 = v26 + v11

	local function fn123(a2, a3, fade2)
		if slotLock then
			love.graphics.setColor(1, 1, 1, fade2 or 1)
			love.graphics.draw(slotLock, math.floor(a2 + 0.5), math.floor(a3 + 0.5), 0, tooltipLockScale, tooltipLockScale)

			return
		end

		local v35 = v6
		local v36 = v7
		local v37 = math.max(7, math.floor(v35 * 0.92 + 0.5))
		local v38 = math.max(5, math.floor(v36 * 0.5 + 0.5))
		local v39 = math.floor(a2 + (v35 - v37) * 0.5 + 0.5)
		local v40 = math.floor(a3 + v36 - v38 + 0.5)
		local v41 = math.max(5, v37 - 3)
		local v42 = math.max(4, math.floor(v36 * 0.48 + 0.5))
		local v43 = math.floor(a2 + (v35 - v41) * 0.5 + 0.5)
		local v44 = math.floor(a3 + 0.5)
		local scale = math.max(1, math.floor((ui.scale or 1) + 0.5))

		love.graphics.setColor(0.58, 0.58, 0.58, fade2 or 1)
		love.graphics.rectangle("fill", v43, v44, v41, scale)
		love.graphics.rectangle("fill", v43, v44, scale, v42)
		love.graphics.rectangle("fill", v43 + v41 - scale, v44, scale, v42)
		love.graphics.setColor(0.48, 0.48, 0.48, fade2 or 1)
		love.graphics.rectangle("fill", v39, v40, v37, v38)
		love.graphics.setColor(0.28, 0.28, 0.28, fade2 or 1)
		love.graphics.rectangle("fill", v39 + math.floor(v37 * 0.5), v40 + 2, scale, math.max(1, v38 - 3))
	end

	local v29 = v25 + v12

	for j, item2 in ipairs(v1) do
		local rowH = item2._rowH or v3
		local v30 = v28 + math.floor((rowH - (item2._iconH or v4)) * 0.5 + 0.5)

		if item2.icon then
			local iconScale = item2._iconScale or 1

			love.graphics.setColor(1, 1, 1, fade)
			love.graphics.draw(item2.icon, v25, v30, 0, iconScale, iconScale)
		end

		if item2.locked then
			local v31 = v29 - v6
			local v32 = v28 + math.floor((rowH - v7) * 0.5 + 0.5)

			fn123(v31, v32, fade)
		else
			local v33 = v28 + math.floor((rowH - v3) * 0.5 + 0.5) - 1
			local v34 = fn122(item2.text)

			if not item2.boosted then
				love.graphics.setColor(1, 1, 1, fade)
			else
				love.graphics.setColor(0.6, 1, 0.6, fade)
			end

			love.graphics.print(item2.text, v29 - v34, v33)
		end

		v28 = v28 + rowH + v2
	end

	love.graphics.setColor(1, 1, 1, 1)
end

function updateScreenScale()
	local screenW = love.graphics.getWidth()
	local screenH = love.graphics.getHeight()
	local v1, v2 = math.floor(tonumber(screenW) or 0), math.floor(tonumber(screenH) or 0)

	if v1 <= 0 or v2 <= 0 then
		return false
	end

	local v3 = ui.virtual.W
	local v4 = ui.virtual.H
	local v5 = DisplayPreview and DisplayPreview.layout(v1, v2, v3, v4)
	local v6 = love.window and love.window.getFullscreen and love.window.getFullscreen()
	local v7 = false

	if love.window and love.window.getMode then
		local v8, v9, v10, v11 = pcall(love.window.getMode)

		v7 = v8 and v11 and v11.borderless == true
	end

	local v12 = ui and ui.windowIntegerScale ~= false
	local v13 = math.min(v1 / v3, v2 / v4)

	local function fn122()
		local v23 = math.floor(v1 / v3)
		local v24 = math.floor(v2 / v4)
		local v25 = math.min(v23, v24)

		if v25 >= 1 then
			return v25
		end

		return nil
	end

	local v14

	if v5 then
		v14 = v5.scale
	elseif v6 or v7 then
		v14 = math.max(0.1, v13)
	else
		v14 = v12 and fn122() or nil
		v14 = v14 or math.max(0.1, v13)
	end

	if not masterCanvas or masterCanvas:getWidth() ~= v1 or masterCanvas:getHeight() ~= v2 then
		local ok, res = pcall(love.graphics.newCanvas, v1, v2, {
			format = webMenu.enabled and "normal" or "rgba8",
			msaa = 0
		})

		if not ok or not res then
			return false
		end

		local v15
		local v16 = love.graphics.getCanvasFormats and love.graphics.getCanvasFormats() or nil

		if not v16 or v16.depth24stencil8 ~= false then
			local ok2, res2 = pcall(love.graphics.newCanvas, v1, v2, {
				msaa = 0,
				format = "depth24stencil8",
				readable = false
			})

			if ok2 and res2 then
				v15 = res2
			end
		end

		if not v15 and (not v16 or v16.stencil8 ~= false) then
			local ok3, res3 = pcall(love.graphics.newCanvas, v1, v2, {
				msaa = 0,
				format = "stencil8",
				readable = false
			})

			if ok3 and res3 then
				v15 = res3
			end
		end

		local v17 = masterCanvas
		local v18 = masterDepthStencil

		masterCanvas = res
		masterDepthStencil = v15

		if v17 then
			pcall(v17.release, v17)
		end

		if v18 then
			pcall(v18.release, v18)
		end
	end

	screenScale = v14
	screenScaleX = v14
	screenScaleY = v14
	screenOffsetX = v5 and v5.gameX or math.floor((v1 - v3 * v14) * 0.5 + 0.5)
	screenOffsetY = v5 and v5.gameY or math.floor((v2 - v4 * v14) * 0.5 + 0.5)

	if GameplayCanvas and GameplayCanvas.ensure then
		local v19, v20, v21, v22 = GameplayCanvas.ensure(canvas, v3, v4, v14, false)

		if v19 then
			canvas = v19
		end

		_G.__slotGameplayCanvasDensity = v21 or GameplayCanvas.getDensity(canvas)
		_G.__slotGameplayCanvasError = v22
	end

	if applyLinuxGameCursorHardware then
		applyLinuxGameCursorHardware()
	end

	return true
end

local function fn75(a1, a2, a3, a4, a5)
	Render.drawPanel(ui, a1, a2, a3, a4, a5)
end

local function fn76()
	return Layout.compute(ui)
end

local function fn77()
	if not lastLayout then
		return nil
	end

	local v1 = lastLayout.slotPanel.x
	local v2 = lastLayout.slotPanel.y
	local v3 = lastLayout.slotPanel.w
	local sandboxNextLines = ui and ui.sandboxNextLines or {}
	local v4 = math.floor(v1 + 8 + (sandboxNextLines.offsetX or 0))
	local v5 = math.floor(v2 + 18 + (sandboxNextLines.offsetY or 0))
	local stickyOffsetY = math.floor((ui and ui.slot and ui.slot.stickyOffsetY or 0) + 0.5)
	local v6 = math.floor((spinShake.x or 0) + 0)
	local v7 = math.floor((slotBgAnim and slotBgAnim.y or 0) + (spinShake.y or 0) + stickyOffsetY + 0.5)
	local v8 = v4 + v6
	local v9 = v5 + v7
	local labelDY = sandboxNextLines.labelDY or math.floor(6 * (ui.scale or 1))
	local v10 = sandboxNextLines.controlsDY ~= nil and sandboxNextLines.controlsDY or labelDY
	local btnW = sandboxNextLines.btnW or math.floor(14 * (ui.scale or 1))
	local btnH = sandboxNextLines.btnH or math.floor(10 * (ui.scale or 1))
	local gap = sandboxNextLines.gap or math.floor(4 * (ui.scale or 1))
	local v11 = v8
	local v12 = v8 + math.floor(64 * (ui.scale or 1))
	local v13 = v12 + btnW + gap + math.floor(18 * (ui.scale or 1))

	return {
		label = {
			x = v11,
			y = v9 + labelDY
		},
		valueX = v12 + btnW + gap,
		valueY = v9 + v10,
		minus = {
			x = v12,
			y = v9 + v10,
			w = btnW,
			h = btnH
		},
		plus = {
			x = v13,
			y = v9 + v10,
			w = btnW,
			h = btnH
		}
	}
end

local function fn78()
	if not lastLayout then
		return nil
	end

	local v1 = lastLayout.slotPanel.x
	local v2 = lastLayout.slotPanel.y
	local sandboxJungsu = ui and ui.sandboxJungsu or {}
	local v3 = math.floor(v1 + 8 + (sandboxJungsu.offsetX or 0))
	local v4 = math.floor(v2 + 18 + (sandboxJungsu.offsetY or 0))
	local stickyOffsetY = math.floor((ui and ui.slot and ui.slot.stickyOffsetY or 0) + 0.5)
	local v5 = math.floor((spinShake.x or 0) + 0)
	local v6 = math.floor((slotBgAnim and slotBgAnim.y or 0) + (spinShake.y or 0) + stickyOffsetY + 0.5)
	local v7 = v3 + v5
	local v8 = v4 + v6
	local sandboxNextLines = ui and ui.sandboxNextLines or {}
	local btnW = sandboxJungsu.btnW or sandboxNextLines.btnW or math.floor(14 * (ui.scale or 1))
	local btnH = sandboxJungsu.btnH or sandboxNextLines.btnH or math.floor(10 * (ui.scale or 1))
	local gap = sandboxJungsu.gap or sandboxNextLines.gap or math.floor(4 * (ui.scale or 1))
	local addW = sandboxJungsu.addW or math.floor(30 * (ui.scale or 1))
	local addH = sandboxJungsu.addH or math.floor(12 * (ui.scale or 1))
	local v9 = v7
	local v10 = v8 + math.floor(6 * (ui.scale or 1))
	local v11 = v7 + math.floor(64 * (ui.scale or 1))
	local v12 = v11 + btnW + gap
	local v13 = v12 + math.floor(18 * (ui.scale or 1))
	local v14 = v13 + btnW + math.floor(10 * (ui.scale or 1))
	local v15 = v8 + math.floor(6 * (ui.scale or 1))

	return {
		label = {
			x = v9,
			y = v10
		},
		valueX = v12,
		valueY = v15,
		minus = {
			x = v11,
			y = v15,
			w = btnW,
			h = btnH
		},
		plus = {
			x = v13,
			y = v15,
			w = btnW,
			h = btnH
		},
		add = {
			x = v14,
			y = v15 - 1,
			w = addW,
			h = addH
		}
	}
end

local function fn79()
	local v1 = fn78()

	if not v1 then
		return nil
	end

	local v2 = (ui and ui.sandboxGold or {}).rowGap or math.floor(16 * (ui.scale or 1))

	return {
		label = {
			x = v1.label.x,
			y = v1.label.y + v2
		},
		valueX = v1.valueX,
		valueY = v1.valueY + v2,
		minus = {
			x = v1.minus.x,
			y = v1.minus.y + v2,
			w = v1.minus.w,
			h = v1.minus.h
		},
		plus = {
			x = v1.plus.x,
			y = v1.plus.y + v2,
			w = v1.plus.w,
			h = v1.plus.h
		},
		add = {
			x = v1.add.x,
			y = v1.add.y + v2,
			w = v1.add.w,
			h = v1.add.h
		}
	}
end

local function fn80()
	if not lastLayout then
		return nil
	end

	if not battlefield or not battlefield.sandboxMode or battlefield.mode == "battle" then
		return nil
	end

	local right = lastLayout.right

	if not right then
		return nil
	end

	local sandboxCoreEquip = ui and ui.sandboxCoreEquip or {}
	local v1 = math.floor(right.x + (sandboxCoreEquip.offsetX or 0))
	local v2 = math.floor(right.y + right.h + (sandboxCoreEquip.offsetY or 0))
	local labelDY = sandboxCoreEquip.labelDY or math.floor(6 * (ui.scale or 1))
	local v3 = sandboxCoreEquip.controlsDY ~= nil and sandboxCoreEquip.controlsDY or labelDY
	local btnW = sandboxCoreEquip.btnW or math.floor(14 * (ui.scale or 1))
	local btnH = sandboxCoreEquip.btnH or math.floor(10 * (ui.scale or 1))
	local gap = sandboxCoreEquip.gap or math.floor(4 * (ui.scale or 1))
	local equipW = sandboxCoreEquip.equipW or math.floor(40 * (ui.scale or 1))
	local equipH = sandboxCoreEquip.equipH or math.floor(12 * (ui.scale or 1))
	local alertW = sandboxCoreEquip.alertW or math.floor(44 * (ui.scale or 1))
	local alertH = sandboxCoreEquip.alertH or equipH
	local alertGap = sandboxCoreEquip.alertGap or math.floor(10 * (ui.scale or 1))
	local v4 = v1
	local v5 = v4 + math.floor(64 * (ui.scale or 1))
	local v6 = v5 + btnW + gap
	local v7 = v6 + math.floor(18 * (ui.scale or 1))
	local v8 = v7 + btnW + math.floor(10 * (ui.scale or 1))
	local v9 = v8 + equipW + alertGap

	return {
		label = {
			x = v4,
			y = v2 + labelDY
		},
		valueX = v6,
		valueY = v2 + v3,
		minus = {
			x = v5,
			y = v2 + v3,
			w = btnW,
			h = btnH
		},
		plus = {
			x = v7,
			y = v2 + v3,
			w = btnW,
			h = btnH
		},
		equip = {
			x = v8,
			y = v2 + v3 - 1,
			w = equipW,
			h = equipH
		},
		alert = {
			x = v9,
			y = v2 + v3 - 1,
			w = alertW,
			h = alertH
		}
	}
end

function getVictoryClearWaveForDifficulty(a1)
	if require("src.game.endless").isActive(battlefield) then
		return math.huge
	end

	local v1 = tonumber(a1 or 1) or 1

	if v1 <= 1 then
		return 10
	end

	if v1 == 2 then
		return 20
	end

	return 30
end

local s41 = {
	2,
	3,
	4,
	6,
	9,
	13,
	18,
	24
}
local s42 = {
	1,
	2,
	3
}

function awardOriginiteForGate(opts)
	if not battlefield or not opts then
		return nil
	end

	local id = math.floor(tonumber(opts.waveId or battlefield.wave and battlefield.wave.id or 0) or 0)

	if id > 0 then
		if id % 5 ~= 0 then
			if opts.victory then
				battlefield.originiteGateWins = math.min(4, (tonumber(battlefield.originiteGateWins) or 0) + 1)
			end
		elseif opts.victory or not battlefield.gameOver then
			battlefield.originiteGateWins = 0
		end
	end

	if not opts.victory then
		return nil
	end

	if id <= 0 or id % 5 ~= 0 then
		return nil
	end

	local endlessGateOriginite = require("src.game.endless").gateOriginite(battlefield, id)

	if endlessGateOriginite then
		battlefield.originiteEarnedThisRun = math.max(0, (tonumber(battlefield.originiteEarnedThisRun) or 0) + endlessGateOriginite)

		if endlessGateOriginite > 0 then
			battlefield.originitePending = math.max(0, (tonumber(battlefield.originitePending) or 0) + endlessGateOriginite)

			if s11 then
				pcall(s11)
			end
		end

		if ui and ui._victorySprite then
			ui._victorySprite.originiteReward = {
				firstReachBonus = 0,
				kind = id % 10 == 0 and "boss" or "judgement",
				amount = endlessGateOriginite
			}
		end

		return endlessGateOriginite
	end

	local currentStage = math.max(1, math.min(8, math.floor(tonumber(battlefield.stage or battlefield.currentStage or CurrentStage or 1) or 1)))
	local difficulty = math.max(1, math.min(3, math.floor(tonumber(battlefield.difficulty or 1) or 1)))
	local v1 = math.floor(id / 5)
	local amount = v1 * (s41[currentStage] or 1) * (s42[difficulty] or 1)

	OriginiteFirstReachedGates[currentStage] = OriginiteFirstReachedGates[currentStage] or {}
	OriginiteFirstReachedGates[currentStage][difficulty] = OriginiteFirstReachedGates[currentStage][difficulty] or {}

	local v2 = OriginiteFirstReachedGates[currentStage][difficulty]
	local v3 = v2[v1] ~= true

	if v3 then
		v2[v1] = true
	end

	local v4 = v3 and amount or 0
	local v5 = amount + v4

	battlefield.originiteEarnedThisRun = math.max(0, (tonumber(battlefield.originiteEarnedThisRun) or 0) + v5)

	if v5 > 0 then
		battlefield.originitePending = math.max(0, (tonumber(battlefield.originitePending) or 0) + v5)

		if s11 then
			pcall(s11)
		end
	end

	if ui and ui._victorySprite then
		ui._victorySprite.originiteReward = {
			kind = id % 10 == 0 and "boss" or "judgement",
			amount = amount,
			firstReachBonus = v4
		}
	end

	return v5
end

function __slotDefeatShare(a1)
	if not a1 or not a1.gameOver or not not a1.gameClear or a1.sandboxMode then
		return 0
	end

	if a1.originiteDefeatShare ~= nil then
		return 0
	end

	local v1 = __slotDefeatShareAmount(a1)

	a1.originiteDefeatShare = v1

	if v1 > 0 then
		a1.originiteEarnedThisRun = math.max(0, (tonumber(a1.originiteEarnedThisRun) or 0) + v1)
		a1.originitePending = math.max(0, (tonumber(a1.originitePending) or 0) + v1)
	end

	return v1
end

function __slotDefeatShareAmount(snapshot)
	if not snapshot or snapshot.sandboxMode then
		return 0
	end

	local originiteGateWins = math.max(0, math.min(4, math.floor(tonumber(snapshot.originiteGateWins) or 0)))
	local id = math.max(1, math.floor(tonumber(snapshot.wave and snapshot.wave.id) or 1))
	local v1 = math.floor((id - 1) / 5) + 1
	local endlessGateOriginite = require("src.game.endless").gateOriginite(snapshot, v1 * 5)

	if not endlessGateOriginite then
		local currentStage = math.max(1, math.min(8, math.floor(tonumber(snapshot.stage or snapshot.currentStage or CurrentStage or 1) or 1)))
		local difficulty = math.max(1, math.min(3, math.floor(tonumber(snapshot.difficulty or 1) or 1)))

		endlessGateOriginite = v1 * (s41[currentStage] or 1) * (s42[difficulty] or 1)
	end

	return originiteGateWins > 0 and math.max(1, math.floor(endlessGateOriginite * originiteGateWins / 5)) or 0
end

function __slotSettleRunOriginite(a1)
	local Stone = require("src.game.stone")
	local v1 = ui and Stone.carryUnused(ui)
	local v2 = Stone.restockAfterRun(battlefield)

	if (v1 or v2) and s11 then
		pcall(s11, {
			captureRun = false
		})
	end

	local v3 = battlefield

	if __slotDefeatShare then
		__slotDefeatShare(v3)
	end

	local originitePending = v3 and math.floor(tonumber(v3.originitePending) or 0) or 0

	if originitePending <= 0 then
		return 0
	end

	if a1 or v3.gameOver then
		clearRunSaveForStage(v3.stage or v3.currentStage or CurrentStage or 1)
	end

	v3.originitePending = 0

	if Mainmenu and Mainmenu.addOriginite then
		pcall(Mainmenu.addOriginite, originitePending)
	end

	if s11 then
		pcall(s11, {
			captureRun = false
		})
	end

	return originitePending
end

function __slotSavePasTerminal()
	if not webMenu.writable or not __slotAutoPasWaveActive or not battlefield
		or not battlefield.gameOver or battlefield._pasTerminalCaptured then
		return
	end
	battlefield._pasTerminalCaptured = true
	clearRunSaveForStage(battlefield.stage or battlefield.currentStage or CurrentStage or 1)
	s11({ captureRun = false, webCheckpointTracer = true })
	__slotAutoPasWaveActive = false
end

function __slotSettleSlotOriginite(a1)
	require("src.game.stone").carryFromSnapshot(a1)

	local valType = type(a1) == "table" and type(a1.state) == "table" and a1.state.battlefield or nil
	local valType2 = type(valType) == "table" and math.floor(tonumber(valType.originitePending) or 0) or 0

	if valType2 <= 0 then
		return 0
	end

	valType.originitePending = 0

	if Mainmenu and Mainmenu.addOriginite then
		pcall(Mainmenu.addOriginite, valType2)
	end

	return valType2
end

function __slotForfeitAvailable()
	local v1 = battlefield

	if not v1 or not ui or v1.sandboxMode or v1.gameOver then
		return false
	end

	if phase ~= "spin" and phase ~= "prep" and phase ~= "battle" then
		return false
	end

	if v1.victoryPending and v1.victoryPending.active then
		return false
	end

	if v1.awakeningModal or v1.classSelect or v1.imprintModal or v1._imprintModalResolve then
		return false
	end

	if ui._coreSelect and ui._coreSelect.active or ui._stoneActivated and ui._stoneActivated.active then
		return false
	end

	if CoreSelectFlow and CoreSelectFlow.hasPending and CoreSelectFlow.hasPending(ui) then
		return false
	end

	if Tutorial and (Tutorial.isRunning and Tutorial.isRunning() or Tutorial.isPending and Tutorial.isPending() or Tutorial.isActive and Tutorial.isActive()) then
		return false
	end

	if slot and v1.mode ~= "battle" then
		if slot.spin and slot.spin.active or slot.result and slot.result.winSeq and slot.result.winSeq.active then
			return false
		end

		if slot._witchTorchPending or slot._doubleLedgerCascadePending or slot._doubleLedgerCascade and slot._doubleLedgerCascade.active or slot._luckyNail and slot._luckyNail.active then
			return false
		end

		for i, reel in ipairs(slot.reels or {}) do
			if reel and reel.nudge and reel.nudge.active then
				return false
			end
		end
	end

	return true
end

function __slotForfeitOriginite(a1)
	if not a1 then
		return 0
	end

	return math.max(0, math.floor(tonumber(a1.originitePending) or 0)) + (a1.originiteDefeatShare == nil and __slotDefeatShareAmount(a1) or 0)
end

function __slotOpenForfeitConfirm()
	if not __slotForfeitAvailable() then
		return false
	end

	local ui2 = loadedAssets and loadedAssets.ui
	local messageWindow = ui2 and ui2.messageWindow
	local v1 = messageWindow and messageWindow:getHeight() or 160
	local restartConfirm = ui and ui.restartConfirm or {}
	local centerY = restartConfirm.centerY or math.floor(ui.virtual.H * (restartConfirm.centerFracY or 0.5) + 0.5)

	ui._restartConfirm = {
		action = "forfeit",
		v = 0,
		active = true,
		y = ui.virtual.H + 10,
		targetY = math.floor(centerY - v1 * 0.5 + (restartConfirm.boardOffsetY or 0) + 0.5),
		prompt = Language.getText("pause_forfeit_confirm", _G.currentGameLang or "ko"),
		reward = __slotForfeitOriginite(battlefield)
	}

	return true
end

function __slotDrawForfeitReward(a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12)
	local originiteIcon = loadedAssets and loadedAssets.ui and loadedAssets.ui.originiteIcon
	local v1 = "+" .. tostring(math.max(0, math.floor(tonumber(a1.reward) or 0)))
	local Ink = require("src.ui.widgets").ink
	local v2 = Ink.text(a2, v1)
	local v3 = originiteIcon and Ink.image(originiteIcon) or nil

	if not v2 then
		return
	end

	local bright = v2.bright or v2
	local v4 = a7 and Ink.text(a2, a5) or nil
	local v5 = v4 and a6 + v4.b or a8
	local v6 = Ink.text(a2, a9)
	local v7 = Ink.text(a2, a11)
	local v8 = math.min(a10 + (v6 and v6.t or 0), a12 + (v7 and v7.t or 0))
	local v9 = v2.r - v2.l + 1
	local v10 = v3 and v3.r - v3.l + 1 or 0
	local v11 = v3 and v3.b - v3.t + 1 or 0
	local v12 = v3 and 2 or 0

	if v3 and (a4 - (v10 + v12 + v9)) % 2 ~= 0 then
		v12 = v12 + 1
	end

	local v13 = a3 + math.floor((a4 - (v10 + v12 + v9)) / 2)
	local v14 = bright.b - bright.t + 1
	local v15 = math.floor((v14 - v11) / 2)
	local v16 = v2.t - bright.t
	local v17 = v2.b - bright.t
	local v18 = v3 and math.min(v15, v16) or v16
	local v19 = (v3 and math.max(v15 + v11 - 1, v17) or v17) - v18 + 1
	local v20 = v5 + 1 + math.floor((v8 - v5 - 1 - v19) / 2) - v18

	if v3 then
		love.graphics.setColor(1, 1, 1, 1)
		love.graphics.draw(originiteIcon, v13 - v3.l, v20 + v15 - v3.t)
	end

	love.graphics.setColor(0.45, 1, 0.65, 1)
	love.graphics.print(v1, v13 + v10 + v12 - v2.l, v20 - bright.t)
end

function __slotForfeitRun()
	if not __slotForfeitAvailable() then
		return false
	end

	local v1 = battlefield
	local stage = v1.stage or v1.currentStage or CurrentStage or 1

	v1._forfeited = true

	if v1.mode ~= "battle" then
		require("src.game.endless").noteDefeat(v1, {
			unranked = true,
			pct = 99
		})
		require("src.game.run_report").finishCampaign(v1, false)

		v1.mode = "spin"
		v1.gameOver = true
		v1.gameOverT = 0

		if v1.wave then
			v1.wave.active = false
		end
	else
		v1.baseHP = 0

		v1:endBattle()
	end

	if not v1.gameOver then
		return false
	end

	phase = "spin"
	uiLocked = false

	clearRunSaveForStage(stage)
	__slotSettleRunOriginite()
	__slotSavePasTerminal()

	if s11 then
		pcall(s11, {
			captureRun = false
		})
	end

	return true
end

function showSandboxOriginiteVictoryPreview(a1)
	if not battlefield or not battlefield.sandboxMode or not ui then
		return false
	end

	local v1 = a1 == "boss"
	local currentStage = math.max(1, math.min(8, math.floor(tonumber(battlefield.stage or battlefield.currentStage or CurrentStage or 1) or 1)))
	local difficulty = math.max(1, math.min(3, math.floor(tonumber(battlefield.difficulty or 1) or 1)))
	local v2 = v1 and 2 or 1
	local endlessGateOriginite = require("src.game.endless").gateOriginite(battlefield, v2 * 5)
	local amount = endlessGateOriginite or v2 * (s41[currentStage] or 1) * (s42[difficulty] or 1)
	local dur = ui.victorySprite and ui.victorySprite.dur or 2

	ui._defeatSprite = nil
	ui._victorySprite = {
		t = 0,
		active = true,
		dur = dur,
		originiteReward = {
			kind = v1 and "boss" or "judgement",
			amount = amount,
			firstReachBonus = endlessGateOriginite and 0 or amount
		}
	}

	return true
end

function markRunClearedIfFinalWave(opts)
	if not battlefield or not opts or not opts.victory then
		return false
	end

	local id = tonumber(opts.waveId or battlefield.wave and battlefield.wave.id or 0) or 0
	local v1 = getVictoryClearWaveForDifficulty(battlefield.difficulty)

	if id < v1 then
		return false
	end

	if battlefield.snapshotLastBattleDpsRows then
		battlefield:snapshotLastBattleDpsRows()
	end

	battlefield.gameOver = true
	battlefield.gameClear = true
	battlefield.clearWaveTarget = v1
	battlefield.gameOverT = 0
	battlefield.clearRewardGranted = true

	require("src.game.run_report").finishCampaign(battlefield, true)
	clearRunSaveForStage(battlefield.stage or battlefield.currentStage or CurrentStage or 1)

	if Mainmenu and Mainmenu.markDifficultyCleared then
		pcall(Mainmenu.markDifficultyCleared, battlefield.stage or battlefield.currentStage or CurrentStage or 1, battlefield.difficulty or 1)
	end

	if battlefield.wave then
		battlefield.wave.active = false
	end

	uiLocked = false

	if s11 then
		s11({
			captureRun = false
		})
	end

	return true
end

local function fn81()
	local v1 = fn80()

	if not v1 then
		return nil
	end

	local scale = ui.scale or 1
	local v2 = v1.minus.y + math.floor(17 * scale)
	local weight = v1.minus.w
	local v3 = v1.minus.h
	local v4 = math.floor(4 * scale)
	local v5 = v1.minus.x + weight + v4
	local v6 = v5 + math.floor(110 * scale)
	local v7 = v6 + weight + math.floor(8 * scale)

	return {
		label = {
			x = v1.label.x,
			y = v2
		},
		valueX = v5,
		valueY = v2,
		minus = {
			x = v1.minus.x,
			y = v2,
			w = weight,
			h = v3
		},
		plus = {
			x = v6,
			y = v2,
			w = weight,
			h = v3
		},
		clear = {
			x = v7,
			y = v2 - 1,
			w = math.floor(34 * scale),
			h = math.floor(12 * scale)
		}
	}
end

local function fn82(a1)
	local v1

	if slot.result and slot.result.highlightActive and slot.result.winningLines then
		local v2 = {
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
		}
		local v3 = {
			{},
			{},
			{}
		}
		local visibleWinningLines = slot.result.visibleWinningLines or slot.result.winningLines

		for i, visibleWinningLine in ipairs(visibleWinningLines) do
			local v4 = v2[visibleWinningLine]

			if v4 then
				for j, item in ipairs(v4) do
					local v5 = item[1]
					local v6 = item[2]

					v3[v5][v6] = true
				end
			end
		end

		local v7 = "normal"
		local winSeq = slot.result.winSeq

		if winSeq and winSeq.i and winSeq.i > 0 and winSeq.steps then
			local v8 = winSeq.i

			if winSeq._prismByStep and winSeq._prismByStep[v8] then
				v7 = "prism"
			elseif winSeq._legendByStep and winSeq._legendByStep[v8] then
				v7 = "legendary"
			elseif winSeq._specialByStep and winSeq._specialByStep[v8] then
				v7 = "special"
			elseif winSeq._rareByStep and winSeq._rareByStep[v8] then
				v7 = "rare"
			elseif winSeq._advByStep and winSeq._advByStep[v8] then
				v7 = "advanced"
			end
		elseif winSeq and winSeq.steps then
			for k = 1, #winSeq.steps do
				if winSeq._prismByStep and winSeq._prismByStep[k] then
					v7 = "prism"

					break
				elseif winSeq._legendByStep and winSeq._legendByStep[k] then
					if v7 ~= "prism" then
						v7 = "legendary"
					end
				elseif winSeq._specialByStep and winSeq._specialByStep[k] then
					if v7 ~= "prism" and v7 ~= "legendary" then
						v7 = "special"
					end
				elseif winSeq._rareByStep and winSeq._rareByStep[k] then
					if v7 ~= "prism" and v7 ~= "legendary" and v7 ~= "special" then
						v7 = "rare"
					end
				elseif winSeq._advByStep and winSeq._advByStep[k] and v7 == "normal" then
					v7 = "advanced"
				end
			end
		end

		v7 = __slotJokerGrinShownGrade and __slotJokerGrinShownGrade(winSeq) or v7
		v1 = {
			active = true,
			cells = v3,
			t = slot.result.ht or 0,
			d = slot.result.hd or 0.35,
			winGrade = v7
		}
	end

	if __slotDrawCloverMarker then
		__slotDrawCloverMarker(a1, "back")
	end

	Render.drawGrid(ui, a1, slot.grid, loadedAssets, slot.reels, v1, slot and slot._doubleLedgerCascade or nil, slot and slot._coreSpinMods and slot._coreSpinMods.goldenCell or nil)

	if __slotDrawBlastBurst then
		__slotDrawBlastBurst(a1)
	end

	if __slotDrawWitchTorch then
		__slotDrawWitchTorch(a1)
	end

	if __slotDrawJokerGrin then
		__slotDrawJokerGrin(a1)
	end

	if __slotDrawClover then
		__slotDrawClover(a1)
	end

	if __slotDrawCloverMarker then
		__slotDrawCloverMarker(a1, "front")
	end

	if Render.drawLuckyNailOverlay then
		Render.drawLuckyNailOverlay(ui, a1, slot and slot._luckyNail or nil)
	end

	if Render2 and Render2.drawSlotWinEffects then
		Render2.drawSlotWinEffects(ui, a1)
	end
end

local function fn83()
	if M.banStampMarkImage then
		return M.banStampMarkImage
	end

	local ok, res = pcall(love.graphics.newImage, "src/sprites/icons/relics icon/core icons/04 Stamp.png")

	if not ok or not res then
		return nil
	end

	res:setFilter("nearest", "nearest")

	M.banStampMarkImage = res

	return M.banStampMarkImage
end

local function fn84(a1)
	if not slot or not slot.grid or not battlefield or battlefield.mode == "battle" or not not battlefield.gameOver then
		return false
	end

	if require("src.game.stone").locksBesideCores(slot, ui) then
		return false
	end

	if slot.spin and slot.spin.active then
		return false
	end

	if slot._witchTorchPending then
		return false
	end

	if slot.result and slot.result.winSeq and slot.result.winSeq.active then
		return false
	end

	if not a1 and (spinsLeft or 0) <= 0 then
		return false
	end

	if pendingBattle and pendingBattle.active then
		return false
	end

	if scrollIntroAnim and scrollIntroAnim.countdownModalPending then
		return false
	end

	if ui and (ui._stoneMode or ui._coreSelect and ui._coreSelect.active or ui._preSpinSeq and ui._preSpinSeq.active or ui._stoneActivated and ui._stoneActivated.active or ui.pauseOverlayState and ui.pauseOverlayState.active) then
		return false
	end

	if battlefield.classSelect or battlefield.awakeningModal or battlefield.imprintModal and battlefield.imprintModal.active then
		return false
	end

	return true
end

local function fn85()
	local okCores, Cores = pcall(require, "src.game.cores")

	if not okCores or not Cores or not Cores.getBanStampState then
		return nil, nil
	end

	return Cores.getBanStampState(fn25()), Cores
end

local function fn86(rect, vx, vy)
	if not rect or vx < rect.x or vx >= rect.x + rect.w or vy < rect.y or vy >= rect.y + rect.h then
		return nil
	end

	local cols = ui and ui.slot and ui.slot.cols or 3
	local rows = ui and ui.slot and ui.slot.rows or 3
	local v1 = math.max(1, math.min(cols, math.floor((vx - rect.x) / (rect.w / cols)) + 1))

	return math.max(1, math.min(rows, math.floor((vy - rect.y) / (rect.h / rows)) + 1)), v1
end

function handleLuckyNailGridClick(a1, a2, a3)
	local luckyNail = slot and slot._luckyNail

	if not luckyNail or not luckyNail.active or luckyNail.phase ~= "choose" then
		return false
	end

	if a3 ~= 1 or not lastLayout or not lastLayout.grid then
		return true
	end

	local grid = lastLayout.grid
	local v1 = grid.w / math.max(1, ui.slot and ui.slot.cols or 3)
	local v2 = grid.h / math.max(1, ui.slot and ui.slot.rows or 3)

	local function fn122(cell)
		local v9 = cell[1] or cell.row
		local v10 = cell[2] or cell.col

		return grid.x + (v10 - 0.5) * v1, grid.y + (v9 - 0.5) * v2
	end

	local function fn123(a4, a5, a6, a7, a8, a9)
		local v9 = a8 - a6
		local v10 = a9 - a7
		local distSq = v9 * v9 + v10 * v10
		local v11 = distSq > 0 and ((a4 - a6) * v9 + (a5 - a7) * v10) / distSq or 0
		local v12 = math.max(0, math.min(1, v11))
		local v13 = a6 + v9 * v12
		local v14 = a7 + v10 * v12
		local v15 = a4 - v13
		local v16 = a5 - v14

		return math.sqrt(v15 * v15 + v16 * v16)
	end

	local v3
	local huge = math.huge

	for i, candidate in ipairs(luckyNail.candidates or {}) do
		local cells = candidate.cells or {}

		if cells[1] and cells[#cells] then
			local v4, v5 = fn122(cells[1])
			local v6, v7 = fn122(cells[#cells])
			local v8 = fn123(a1, a2, v4, v5, v6, v7)

			if v8 < huge then
				v3, huge = candidate, v8
			end
		end
	end

	if v3 and huge <= math.min(v1, v2) * 0.34 and slot.selectLuckyNailCandidate and slot:selectLuckyNailCandidate(v3) then
		playButtonClickSound()
		playRollingSound()
	end

	return true
end

function isManualCoreTargeting(a1)
	if a1 == "CycleBell" then
		return require("src.game.cores").cycle_bell.isArmed(fn25())
	end

	if a1 == "HotChili" then
		return require("src.game.cores").hot_chili.isArmed(fn25())
	end

	if a1 == "UpdraftFeather" then
		return require("src.game.cores").updraft_feather.isArmed(fn25())
	end

	if a1 == "Burstberry" then
		return ui and ui._blastAim and ui._blastAim.options and ui._blastAim.options.burstberry == true or false
	end

	if a1 == "HammerOfFate" then
		local v1 = fn25()

		return require("src.game.cores").hammer_fate.isArmed(v1) or slot and slot._hammerFate and slot._hammerFate.active and slot._hammerFate.waveId == v1 or false
	end

	if a1 == "X2" then
		local okCores, Cores = pcall(require, "src.game.cores")
		local v2 = okCores and Cores and Cores.getX2State and Cores.getX2State(fn25()) or nil

		return v2 and v2.available == true and v2.armed == true or false
	end

	return ui and ui._manualCoreTargetingKey == a1 or false
end

local function fn87(rect)
	local v1 = fn85()

	if not v1 or not rect or not slot or not slot.grid then
		return
	end

	for i = 1, ui and ui.slot and ui.slot.cols or 3 do
		local reels = slot.reels and slot.reels[i]

		if reels and reels.nudge and reels.nudge.active then
			return
		end
	end

	local pendingSymbol = v1.pendingSymbol
	local v2

	if v1.available and fn84() and isManualCoreTargeting("BanStamp") then
		local mouseX, mouseY = love.mouse.getPosition()
		local vx, vy = toVirtual(mouseX, mouseY)
		local v3, v4 = fn86(rect, vx, vy)
		local grid = v3 and slot.grid[v3] and slot.grid[v3][v4] or nil

		if M.banStampBaseSymbols[grid] then
			v2 = grid
		end
	end

	local v5 = pendingSymbol or v2

	if not v5 then
		return
	end

	local banStamp = ui and ui.coreEquipped and ui.coreEquipped.banStamp or {}
	local v6 = pendingSymbol ~= nil
	local v7 = fn83()

	if not v7 then
		return
	end

	local cols = ui.slot.cols or 3
	local rows = ui.slot.rows or 3
	local v8 = rect.w / cols
	local v9 = rect.h / rows
	local now = love.timer.getTime()
	local v10 = 1
	local v11 = 1
	local v12 = 0
	local total2 = 0

	if v6 and v1.instance and v1.instance._banStampSelectedT then
		local impactDurSec = math.max(0.01, tonumber(banStamp.impactDurSec or 0.24) or 0.24)
		local banStampSelectedT = math.max(0, math.min(1, (now - v1.instance._banStampSelectedT) / impactDurSec))
		local shake = banStamp.shake or {}
		local landingRatio = math.max(0.1, math.min(0.9, tonumber(shake.landingRatio or 0.52) or 0.52))

		if banStampSelectedT < landingRatio then
			local v13 = banStampSelectedT / landingRatio
			local v14 = 1 - (1 - v13) * (1 - v13) * (1 - v13)

			v10 = 1.55 + -0.47 * v14
			v11 = 1.55 + -0.7300000000000001 * v14
			total2 = -(tonumber(banStamp.dropPx or 10) or 10) * (1 - v14)
		else
			local v15 = (banStampSelectedT - landingRatio) / (1 - landingRatio)
			local v16 = 1 - (1 - v15) * (1 - v15)

			v10 = 1.08 + -0.08000000000000007 * v16
			v11 = 0.82 + 0.18000000000000005 * v16

			local v17 = 1 - v15
			local v18 = (now - v1.instance._banStampSelectedT) * math.pi * 2 * (tonumber(shake.stampFreqHz or 28) or 28)
			local v19 = (tonumber(shake.stampAmpPx or 2) or 2) * v17

			v12 = math.floor(math.sin(v18) * v19 + 0.5)
			total2 = total2 + math.floor(math.cos(v18 * 0.83) * v19 * 0.5 + 0.5)
		end
	end

	local v20 = math.max(1, math.floor(math.min(v8, v9) * (banStamp.markSizeMul or 0.72) + 0.5)) / math.max(1, v7:getWidth())
	local selectedAlpha = v6 and (banStamp.selectedAlpha or 1) or banStamp.hoverAlpha or 0.52

	love.graphics.push("all")
	love.graphics.setColor(1, 1, 1, selectedAlpha)

	for j = 1, rows do
		for k = 1, cols do
			if slot.grid[j] and slot.grid[j][k] == v5 then
				local v21 = math.floor(rect.x + (k - 0.5) * v8 + v12 + 0.5)
				local v22 = math.floor(rect.y + (j - 0.5) * v9 + total2 + 0.5)

				love.graphics.draw(v7, v21, v22, 0, v20 * v10, v20 * v11, v7:getWidth() * 0.5, v7:getHeight() * 0.5)
			end
		end
	end

	love.graphics.pop()
end

local function fn88(vx, vy, a1)
	if a1 ~= 1 and a1 ~= 2 or not isManualCoreTargeting("BanStamp") or not fn84() or not lastLayout or not lastLayout.grid then
		return false
	end

	local v1, v2 = fn85()

	if not v1 or not v1.available or not v2 or not v2.selectBanStampSymbol then
		return false
	end

	local v3, v4 = fn86(lastLayout.grid, vx, vy)
	local grid = v3 and slot.grid[v3] and slot.grid[v3][v4] or nil

	if not M.banStampBaseSymbols[grid] then
		return false
	end

	if v2.selectBanStampSymbol(grid, {
		waveId = fn25(),
		grid = slot.grid
	}) then
		if ui and ui.slot then
			ui.slot.banStampSymbol = grid
		end

		ui._manualCoreTargetingKey = nil

		local banStamp = ui and ui.coreEquipped and ui.coreEquipped.banStamp or {}
		local shake = banStamp.shake or {}
		local impactDurSec = math.max(0.01, tonumber(banStamp.impactDurSec or 0.24) or 0.24)
		local landingRatio = math.max(0.1, math.min(0.9, tonumber(shake.landingRatio or 0.52) or 0.52))

		M.banStampImpactPendingAt = love.timer.getTime() + impactDurSec * landingRatio

		playButtonClickSound()

		return true
	end

	return false
end

function canInteractWithOldCrown()
	return fn84()
end

function getOldCrownCoreState()
	local okCores, Cores = pcall(require, "src.game.cores")

	if not okCores or not Cores or not Cores.getOldCrownState then
		return nil, nil
	end

	return Cores.getOldCrownState(fn25()), Cores
end

function handleOldCrownGridClick(vx, vy, a1)
	if a1 ~= 1 and a1 ~= 2 or not isManualCoreTargeting("OldCrown") or not canInteractWithOldCrown() or not lastLayout or not lastLayout.grid then
		return false
	end

	local v1, v2 = getOldCrownCoreState()

	if not v1 or not v1.available or not v2 or not v2.selectOldCrownSymbol then
		return false
	end

	local v3, v4 = fn86(lastLayout.grid, vx, vy)
	local grid = v3 and slot.grid[v3] and slot.grid[v3][v4] or nil

	if not M.banStampBaseSymbols[grid] then
		return false
	end

	if v2.selectOldCrownSymbol(grid, {
		waveId = fn25(),
		grid = slot.grid
	}) then
		ui._manualCoreTargetingKey = nil

		playButtonClickSound()

		return true
	end

	return false
end

function canInteractWithCrookedFang()
	if not slot or not slot.grid or not battlefield or battlefield.mode == "battle" or not not battlefield.gameOver then
		return false
	end

	if require("src.game.stone").locksCores(slot, ui, fn25()) then
		return false
	end

	if slot.spin and slot.spin.active then
		return false
	end

	if slot:hasJackpotResult() then
		return false
	end

	if slot.result and slot.result.winSeq and slot.result.winSeq.active then
		return false
	end

	if scrollIntroAnim and scrollIntroAnim.countdownModalPending then
		return false
	end

	if ui and (ui._stoneMode or ui._coreSelect and ui._coreSelect.active or ui._preSpinSeq and ui._preSpinSeq.active or ui._stoneActivated and ui._stoneActivated.active or ui.pauseOverlayState and ui.pauseOverlayState.active) then
		return false
	end

	if battlefield.classSelect or battlefield.awakeningModal or battlefield.imprintModal and battlefield.imprintModal.active then
		return false
	end

	if ui and ui.slot and ui.slot.crookedFangSwap and ui.slot.crookedFangSwap.active then
		return false
	end

	if ui and ui.slot and ui.slot.tricksterCubeTurn and ui.slot.tricksterCubeTurn.active then
		return false
	end

	return slot and slot.result and slot.result.checked and slot.result.won ~= true
end

function getCrookedFangCoreState()
	local okCores, Cores = pcall(require, "src.game.cores")

	if not okCores or not Cores or not Cores.getCrookedFangState then
		return nil, nil
	end

	return Cores.getCrookedFangState(fn25()), Cores
end

function hasPendingCrookedFangChoice()
	if slot and slot:hasJackpotResult() then
		return false
	end

	local v1 = getCrookedFangCoreState()

	return v1 and v1.available == true and v1.candidates and #v1.candidates > 0 or false
end

function completeCrookedFangSwap()
	local crookedFangSwap = ui and ui.slot and ui.slot.crookedFangSwap

	if not crookedFangSwap or not crookedFangSwap.active or not slot or not slot.grid then
		return false
	end

	local okCores, Cores = pcall(require, "src.game.cores")

	if slot.ensurePayoutTokens then
		slot:ensurePayoutTokens()
	end

	local v1 = okCores and Cores and Cores.completeCrookedFangSwap and Cores.completeCrookedFangSwap(crookedFangSwap.plan, slot.result, slot.grid) or nil

	ui.slot.crookedFangSwap = nil

	if not v1 then
		return false
	end

	if slot.swapPayoutTokens then
		slot:swapPayoutTokens(crookedFangSwap.plan.row, crookedFangSwap.plan.col)
	end

	local goldenCell = slot._coreSpinMods and slot._coreSpinMods.goldenCell

	if goldenCell then
		local row = tonumber(goldenCell.row)
		local col = tonumber(goldenCell.col)

		if row == 2 and col == 2 then
			goldenCell.row = crookedFangSwap.plan.row
			goldenCell.col = crookedFangSwap.plan.col
		elseif row == tonumber(crookedFangSwap.plan.row) and col == tonumber(crookedFangSwap.plan.col) then
			goldenCell.row = 2
			goldenCell.col = 2
		end
	end

	for i = 1, ui.slot.cols or 3 do
		local reels = slot.reels and slot.reels[i]

		if reels then
			reels.finalSymbols = {
				slot.grid[1] and slot.grid[1][i],
				slot.grid[2] and slot.grid[2][i],
				slot.grid[3] and slot.grid[3][i]
			}
		end
	end

	slot.previousWinningLines = v1.allWinningLines

	local v2 = v1.won == true

	if v2 and WinPity and WinPity.noteSpinResult and slot.result._winPityWaveId then
		WinPity.noteSpinResult(slot.result._winPityWaveId, true)
	end

	if v2 and Cores.applyWinPostEvaluate then
		Cores.applyWinPostEvaluate(slot.result, {
			isCrookedFangWin = true,
			waveId = fn25(),
			allyCount = __slotCoreAllyCount(),
			actionKey = tostring(crookedFangSwap.plan or slot.result),
			grid = slot.grid,
			isPaidSpin = lastSpinWasPaid == true,
			goldenCell = slot and slot._coreSpinMods and slot._coreSpinMods.goldenCell,
			goldenMaxGrade = slot and slot._coreSpinMods and slot._coreSpinMods.goldenMaxGrade,
			rewardMul = slot and slot._coreSpinMods and slot._coreSpinMods.rewardMul or 1
		})
	end

	if v2 and Cores.onNudgeComplete then
		local v3 = Cores.onNudgeComplete(slot.result, {
			isCrookedFangWin = true,
			waveId = fn25(),
			spinWaveId = fn25(),
			spinKey = crookedFangSwap.plan and crookedFangSwap.plan.spinKey
		})

		if s38 then
			s38(v3)
		end
	end

	if v2 and slot.onWin then
		pcall(slot.onWin, slot.result)
	end

	slot.result.awarded = true

	if s17 and s39 then
		local v4 = not v2 and (fn50() == true or canUseBlastNow and canUseBlastNow() == true)

		if v2 or not v4 then
			s39(v2, slot.result, v2 and "core" or "failure")
		end
	end

	if v2 then
		triggerLineHitFX(1, {
			squash = {
				ampMul = 0.35,
				durMul = 0.55
			},
			jitter = {
				durMul = 0.45,
				ampMul = 0.45,
				freqMul = 1.4
			},
			screenShake = {
				durMul = 0.5,
				ampMul = 0.55,
				freqMul = 1.2
			}
		})
	end

	return true
end

function handleCrookedFangGridClick(vx, vy, a1)
	if a1 ~= 1 and a1 ~= 2 or not isManualCoreTargeting("CrookedFang") or not canInteractWithCrookedFang() or not lastLayout or not lastLayout.grid then
		return false
	end

	local v1, v2 = getCrookedFangCoreState()

	if not v1 or not v1.available or not v2 or not v2.beginCrookedFangSwap then
		return false
	end

	local row, col = fn86(lastLayout.grid, vx, vy)

	if not row or row == 2 and col == 2 then
		return false
	end

	local v3 = v2.beginCrookedFangSwap(row, col, {
		waveId = fn25(),
		grid = slot.grid,
		result = slot.result
	})

	if not v3 then
		return false
	end

	ui._manualCoreTargetingKey = nil

	local crookedFang = ui and ui.coreEquipped and ui.coreEquipped.crookedFang or {}

	ui.slot.crookedFangSwap = {
		t = 0,
		active = true,
		dur = math.max(0.05, tonumber(crookedFang.swapDurSec or 0.3) or 0.3),
		row = row,
		col = col,
		centerSymbol = v3.centerSymbol,
		targetSymbol = v3.targetSymbol,
		plan = v3
	}
	ui._crookedFangUsedSpinWaveId = fn48()
	ui._crookedFangUsedSpinIndex = spinsInWave or 0

	playButtonClickSound()

	return true
end

function __slotCanUseTricksterCube()
	if not slot or not slot.canRotateTricksterCube or not slot:canRotateTricksterCube() or not battlefield or battlefield.mode == "battle" or not not battlefield.gameOver then
		return false
	end

	if (spinsInWave or 0) < 1 then
		return false
	end

	if require("src.game.stone").locksCores(slot, ui, fn25()) then
		return false
	end

	if scrollIntroAnim and scrollIntroAnim.countdownModalPending then
		return false
	end

	if ui and (ui._stoneMode or ui._coreSelect and ui._coreSelect.active or ui._preSpinSeq and ui._preSpinSeq.active or ui._stoneActivated and ui._stoneActivated.active or ui.pauseOverlayState and ui.pauseOverlayState.active or ui.slot and ui.slot.crookedFangSwap and ui.slot.crookedFangSwap.active or ui.slot and ui.slot.tricksterCubeTurn and ui.slot.tricksterCubeTurn.active) then
		return false
	end

	if battlefield.classSelect or battlefield.awakeningModal or battlefield.imprintModal and battlefield.imprintModal.active then
		return false
	end

	local tricksterCubeGetState = require("src.game.cores").trickster_cube.getState(fn25())

	return tricksterCubeGetState and tricksterCubeGetState.available == true or false
end

function handleTricksterCubeComplete(a1)
	require("src.game.cores").followCrookedFangBoard(a1, {
		waveId = fn25(),
		grid = slot.grid,
		spinKey = tostring(fn25()) .. ":" .. tostring(slot:getNudgeSpinIndex(spinsInWave))
	})

	if not a1 or not a1.won then
		return
	end

	require("src.game.cores").applyWinPostEvaluate(a1, {
		isTricksterCubeWin = true,
		waveId = fn25(),
		grid = slot.grid,
		allyCount = __slotCoreAllyCount(),
		actionKey = tostring(a1),
		isPaidSpin = lastSpinWasPaid == true,
		goldenCell = slot._coreSpinMods and slot._coreSpinMods.goldenCell,
		goldenMaxGrade = slot._coreSpinMods and slot._coreSpinMods.goldenMaxGrade,
		rewardMul = slot and slot._coreSpinMods and slot._coreSpinMods.rewardMul or 1
	})
	s38(require("src.game.cores").trickster_cube.winRewards(a1, {
		waveId = fn25(),
		spinKey = tostring(fn25()) .. ":" .. tostring(slot:getNudgeSpinIndex(spinsInWave))
	}))

	if WinPity and WinPity.noteSpinResult and a1._winPityWaveId then
		WinPity.noteSpinResult(a1._winPityWaveId, true)
	end

	if s17 and s39 then
		s39(true, a1, "core")
	end
end

function handleTricksterCubeGridClick(a1, a2, a3)
	if a3 ~= 1 and a3 ~= 2 or not isManualCoreTargeting("TricksterCube") or not __slotCanUseTricksterCube() or not lastLayout or not lastLayout.grid then
		return false
	end

	local TricksterCube = require("src.game.cores").trickster_cube
	local v1 = TricksterCube.pick(lastLayout.grid, a1, a2)

	if not v1 then
		return false
	end

	local row = v1.row
	local col = v1.col

	if not TricksterCube.plan(slot.grid, row, col) then
		return false
	end

	ui._manualCoreTargetingKey = nil

	local tricksterCube = ui.coreEquipped and ui.coreEquipped.tricksterCube or {}

	ui.slot.tricksterCubeTurn = {
		t = 0,
		active = true,
		row = row,
		col = col,
		dur = math.max(0.05, tonumber(tricksterCube.turnDurSec or 0.5) or 0.5),
		symbols = {
			{
				slot.grid[row][col],
				slot.grid[row][col + 1]
			},
			{
				slot.grid[row + 1][col],
				slot.grid[row + 1][col + 1]
			}
		}
	}

	playButtonClickSound()

	return true
end

function __slotCompleteTricksterCubeTurn()
	local tricksterCubeTurn = ui and ui.slot and ui.slot.tricksterCubeTurn

	if not tricksterCubeTurn or not tricksterCubeTurn.active then
		return false
	end

	ui.slot.tricksterCubeTurn = nil

	return require("src.game.cores").trickster_cube.use(slot, tricksterCubeTurn.row, tricksterCubeTurn.col, fn25()) ~= nil
end

function __slotEchoShellContext()
	return {
		waveId = fn25(),
		waveSpins = spinsInWave or 0,
		canInteract = fn84()
	}
end

function isManualCoreUsable(a1, a2)
	if not a1 or not a2 then
		return false
	end

	if require("src.game.stone").locksCore(a1.key, slot, ui, fn25()) then
		return false
	end

	if a1.key == "CycleBell" then
		local v1 = a2.cycle_bell.getState(fn25())
		local v2, v3 = fn50()

		return v1 and v1.available and (v2 == true or v3 == "need_spin") and (not ui or (not ui._coreSelect or not ui._coreSelect.active) and not ui._stoneMode and (not ui._stoneActivated or not ui._stoneActivated.active)) or false
	end

	if a1.key == "EchoShell" then
		return require("src.ui.flow").echo_shell.canChange(__slotEchoShellContext())
	end

	if a1.key == "HotChili" then
		return __slotHotChiliUsable and __slotHotChiliUsable() or false
	end

	if a1.key == "UpdraftFeather" then
		return __slotUpdraftUsable and __slotUpdraftUsable() or false
	end

	if a1.key == "Burstberry" then
		return canUseBlastNow({
			burstberry = true
		}) == true
	end

	if a1.key == "PowderKeg" then
		return canUseBlastNow({
			keg = true
		}) == true
	end

	if a1.key == "TricksterCube" then
		return __slotCanUseTricksterCube()
	end

	if a1.key == "HammerOfFate" then
		local v4 = a2.hammer_fate.getState(fn25())

		return fn84() and v4 and v4.available == true or false
	end

	if a1.key == "MercContract" then
		local v5 = a2.getMercContractState and a2.getMercContractState(fn25()) or nil
		local v6 = v5 and v5.candidates and #v5.candidates == 3
		local cost = v5 and v5.cost or a2.MERC_CONTRACT_COST or 200

		return fn84(true) and v5 and v5.available == true and (v6 or cost <= (tonumber(coins or 0) or 0)) or false
	end

	if a1.key == "X2" then
		local v7 = a2.getX2State and a2.getX2State(fn25()) or nil

		return fn84() and v7 and v7.available == true or false
	end

	if a1.key == "CrookedFang" then
		local v8 = a2.getCrookedFangState and a2.getCrookedFangState(fn25()) or nil

		return canInteractWithCrookedFang() and v8 and v8.available == true and v8.candidates and #v8.candidates == 8 or false
	end

	if a1.key == "BanStamp" then
		local v9 = a2.getBanStampState and a2.getBanStampState(fn25()) or nil

		return fn84() and v9 and v9.available == true or false
	end

	if a1.key == "OldCrown" then
		local v10 = a2.getOldCrownState and a2.getOldCrownState(fn25()) or nil

		return canInteractWithOldCrown() and v10 and v10.available == true or false
	end

	return false
end

function isManualCoreReady(a1, a2)
	if not isManualCoreUsable(a1, a2) then
		return false
	end

	if a1.key == "CycleBell" then
		return not a2.cycle_bell.isArmed(fn25())
	end

	if a1.key == "HotChili" then
		return not a2.hot_chili.isArmed(fn25())
	end

	if a1.key == "UpdraftFeather" then
		return not a2.updraft_feather.isArmed(fn25())
	end

	if a1.key == "HammerOfFate" then
		return not a2.hammer_fate.isArmed(fn25())
	end

	if a1.key == "X2" then
		local v1 = a2.getX2State and a2.getX2State(fn25()) or nil

		return v1 and v1.armed ~= true or false
	end

	if a1.key == "OldCrown" then
		local v2 = a2.getOldCrownState and a2.getOldCrownState(fn25()) or nil

		return v2 and v2.selectedSymbol == nil or false
	end

	return true
end

function handleManualCoreInventoryRightClick(a1, a2, a3)
	if a3 ~= 2 or not ui or not ui._equippedCoreRects then
		return false
	end

	local okCores, Cores = pcall(require, "src.game.cores")

	if not okCores or not Cores then
		return false
	end

	for i, equippedCoreRect in ipairs(ui._equippedCoreRects) do
		local inst = equippedCoreRect.inst

		if inst and isManualCoreUsable(inst, Cores) and require("src.ui.widgets").core_inventory_hit.contains(equippedCoreRect, a1, a2) then
			if inst.key == "MercContract" and Cores.beginMercContract then
				local v1 = Cores.getMercContractState and Cores.getMercContractState(fn25()) or nil
				local cost = v1 and v1.cost or Cores.MERC_CONTRACT_COST or 200
				local v2, v3 = Cores.beginMercContract(fn25())

				if not v2 or #v2 ~= 3 then
					return false
				end

				if v3 then
					if cost > (tonumber(coins or 0) or 0) then
						return false
					end

					coins = math.max(0, (tonumber(coins or 0) or 0) - cost)

					require("src.game.run_report").note("pay", "merc", cost)
				end

				local v4 = fn25()
				local instance = v1 and v1.instance

				if not (battlefield and battlefield.openMercContractSelection and battlefield:openMercContractSelection(v2, v4, function(unit)
					if not unit or not battlefield or not battlefield.spawn then
						return false
					end

					if not Cores.canCompleteMercContract or not Cores.canCompleteMercContract(v4, instance, unit) then
						return true
					end

					if not pcall(function()
						battlefield:spawn(unit.sym, 1, {
							rankOverride = 1,
							grade = "normal",
							needsClassSelect = false,
							randomOptions = unit.randomOptions
						})
					end) then
						return false
					end

					if not Cores.completeMercContract(v4, instance, unit) then
						return true
					end

					playButtonClickSound()

					return true
				end)) then
					if v3 then
						coins = (tonumber(coins or 0) or 0) + cost

						require("src.game.run_report").note("pay", "merc", -cost)
					end

					return false
				end

				if Render and Render.prepareClassSelectionModalAssets then
					battlefield.classSelect._assetsPrepared = Render.prepareClassSelectionModalAssets(loadedAssets, battlefield.classSelect) == true
				end

				ui._manualCoreTargetingKey = nil
			elseif inst.key == "CycleBell" then
				if not Cores.cycle_bell.setArmed(not Cores.cycle_bell.isArmed(fn25()), fn25()) then
					return false
				end

				ui._manualCoreTargetingKey = nil
			elseif inst.key == "Burstberry" then
				local BlastAssist = require("src.ui.flow").blast_assist

				if isManualCoreTargeting("Burstberry") then
					BlastAssist.disarm(ui)
				elseif not BlastAssist.arm(ui, slot.grid, {
					burstberry = true
				}) then
					return false
				end

				ui._manualCoreTargetingKey = nil
			elseif inst.key == "HotChili" then
				if not Cores.hot_chili.setArmed(not Cores.hot_chili.isArmed(fn25()), fn25()) then
					return false
				end

				ui._manualCoreTargetingKey = nil
			elseif inst.key == "PowderKeg" then
				if not __slotPowderKegFire or not __slotPowderKegFire() then
					return false
				end

				ui._manualCoreTargetingKey = nil
			elseif inst.key == "UpdraftFeather" then
				if not Cores.updraft_feather.setArmed(not Cores.updraft_feather.isArmed(fn25()), fn25()) then
					return false
				end

				ui._manualCoreTargetingKey = nil
			elseif inst.key == "HammerOfFate" then
				if not Cores.hammer_fate.setArmed(not Cores.hammer_fate.isArmed(fn25()), fn25()) then
					return false
				end

				ui._manualCoreTargetingKey = nil
			elseif inst.key == "X2" and Cores.getX2State and Cores.setX2Armed then
				local x2State = Cores.getX2State(fn25())
				local v5 = not x2State or x2State.armed ~= true

				if not Cores.setX2Armed(v5, {
					waveId = fn25()
				}) then
					return false
				end

				ui._manualCoreTargetingKey = nil
			else
				local v6 = ui

				if ui._manualCoreTargetingKey == inst.key then
					-- block empty
				end

				v6._manualCoreTargetingKey = inst.key
			end

			inst._uiManualPressT0 = love.timer.getTime()

			playButtonClickSound()

			return true
		end
	end

	return false
end

local function fn89(slotMachine)
	if ui then
		ui._equippedCoreRects = {}
	end

	if not slotMachine or not slotMachine.slotPanel or not slotMachine.grid or not slotMachine.spinBtn then
		return
	end

	local okCores, Cores = pcall(require, "src.game.cores")

	if not okCores or not Cores or type(Cores.getActive) ~= "function" then
		return
	end

	local active = Cores.getActive()

	if not active or #active == 0 then
		return
	end

	local coreEquipped = ui and ui.coreEquipped or {
		anchor = "below",
		gapPx = 4
	}
	local coreSelect = ui and ui.coreSelect or {}
	local scale = coreSelect.scale or 2
	local icon = coreSelect.content and coreSelect.content.icon or {}
	local sizePx = math.max(1, math.floor((icon.sizePx or 16 * scale) + 0.5))
	local gapPx = math.max(0, math.floor((coreEquipped.gapPx or 4) + 0.5))
	local v1 = 0
	local v2 = 0
	local v3 = 0
	local v4 = math.floor(tonumber(coreBgAnim and coreBgAnim.y or 0) or 0)
	local count = #active
	local align = coreEquipped.align or "left"
	local v5

	if coreEquipped.x ~= nil then
		if align ~= "left" then
			local v6 = count * sizePx + (count - 1) * gapPx

			v5 = math.floor((coreEquipped.x or 0) - v6 * 0.5 + 0.5) + v3
		else
			v5 = math.floor((coreEquipped.x or 0) + 0.5) + v3
		end
	elseif align ~= "left" then
		local v7 = count * sizePx + (count - 1) * gapPx

		v5 = slotMachine.slotPanel.x + math.floor((slotMachine.slotPanel.w - v7) / 2 + 0.5) + v3
	else
		v5 = math.floor(slotMachine.slotPanel.x + slotMachine.slotPanel.w * 0.5 - sizePx * 0.5 + 0.5) + v3
	end

	local v8

	if coreEquipped.y == nil then
		if coreEquipped.anchor == "below" then
			v8 = slotMachine.spinBtn.y + slotMachine.spinBtn.h + v2 + v4
		else
			v8 = slotMachine.spinBtn.y - v1 - sizePx + v4
		end
	else
		v8 = math.floor((coreEquipped.y or 0) + 0.5) + v4
	end

	local wrapCols = math.max(1, math.floor((coreEquipped.wrapCols or 4) + 0))
	local rowGapPx = math.max(0, math.floor((coreEquipped.rowGapPx or gapPx) + 0.5))
	local active2 = slot and slot.spin and slot.spin.active and true or false

	for i = 1, count do
		local v9 = active[i]
		local def = v9 and v9.def
		local v10 = def and Cores.getIcon(def)

		if v10 then
			if v9._uiHideInBar then
				local width = v10:getWidth()
				local height = v10:getHeight()
				local v11 = sizePx / math.max(1, width)
				local v12 = sizePx / math.max(1, height)
				local v13 = math.floor((i - 1) / wrapCols)
				local v14 = (i - 1) % wrapCols
				local v15

				if align == "center" then
					local v16 = count - v13 * wrapCols
					local v17 = math.max(1, math.min(wrapCols, v16))
					local v18 = v17 * sizePx + (v17 - 1) * gapPx
					local v19

					if coreEquipped.x == nil then
						v19 = slotMachine.slotPanel.x + math.floor((slotMachine.slotPanel.w - v18) / 2 + 0.5) + v3
					else
						v19 = math.floor((coreEquipped.x or 0) - v18 * 0.5 + 0.5) + v3
					end

					v15 = v19 + v14 * (sizePx + gapPx)
				else
					v15 = v5 + v14 * (sizePx + gapPx)
				end

				local v20 = v8 + v13 * (sizePx + rowGapPx)

				ui._equippedCoreRects = ui._equippedCoreRects or {}

				local v21 = math.floor(v15 + width * v11 * 0.5 + 0.5)
				local v22 = math.floor(v20 + height * v12 * 0.5 + 0.5)

				table.insert(ui._equippedCoreRects, {
					hidden = true,
					def = def,
					inst = v9,
					cx = v21,
					cy = v22,
					sx = v11,
					sy = v12,
					iw = width,
					ih = height
				})
			else
				local width2 = v10:getWidth()
				local height2 = v10:getHeight()
				local v23 = sizePx / math.max(1, width2)
				local v24 = sizePx / math.max(1, height2)
				local v25 = math.floor((i - 1) / wrapCols)
				local v26 = (i - 1) % wrapCols
				local v27

				if align == "center" then
					local v28 = count - v25 * wrapCols
					local v29 = math.max(1, math.min(wrapCols, v28))
					local v30 = v29 * sizePx + (v29 - 1) * gapPx
					local v31

					if coreEquipped.x ~= nil then
						v31 = math.floor((coreEquipped.x or 0) - v30 * 0.5 + 0.5) + v3
					else
						v31 = slotMachine.slotPanel.x + math.floor((slotMachine.slotPanel.w - v30) / 2 + 0.5) + v3
					end

					v27 = v31 + v26 * (sizePx + gapPx)
				else
					v27 = v5 + v26 * (sizePx + gapPx)
				end

				local v32 = v8 + v25 * (sizePx + rowGapPx)
				local v33 = 1
				local scale2 = ui and ui.coreEquipped and ui.coreEquipped.fx and ui.coreEquipped.fx.scale or {}
				local amp = scale2.amp or 0.08
				local speedHz = scale2.speedHz or 2
				local now = love.timer.getTime()

				if v9._uiSustainSpin and active2 then
					v33 = 1 + amp * math.sin(2 * math.pi * speedHz * now + i * 0.3)
				elseif v9._uiPulseT0 and v9._uiPulseDur and now - (v9._uiPulseT0 or 0) <= (v9._uiPulseDur or 0) then
					local v34 = now - (v9._uiPulseT0 or 0)

					v33 = 1 + amp * math.sin(2 * math.pi * speedHz * v34 + i * 0.3)
				end

				local v35 = 0

				if v9._uiManualPressT0 then
					local manualReady = ui and ui.coreEquipped and ui.coreEquipped.manualReady or {}
					local pressDurSec = math.max(0.05, tonumber(manualReady.pressDurSec or 0.24) or 0.24)
					local v36 = (now - v9._uiManualPressT0) / pressDurSec

					if not (v36 >= 1) then
						local v37 = math.max(0, v36)
						local sinA = math.sin(math.pi * v37) * (1 - 0.18 * v37)

						v33 = v33 * (1 - (tonumber(manualReady.pressScaleDepth or 0.14) or 0.14) * sinA)
						v35 = math.floor((tonumber(manualReady.pressDropPx or 3) or 3) * sinA + 0.5)
					else
						v9._uiManualPressT0 = nil
					end
				end

				local v38 = v33 * require("src.ui.flow").echo_shell.iconScale(ui, v9)
				local v39 = v23 * v38
				local v40 = v24 * v38
				local v41 = math.floor(v27 + width2 * v23 * 0.5 + 0.5)
				local v42 = math.floor(v32 + height2 * v24 * 0.5 + 0.5)
				local v43 = {
					hitSlopPx = 1,
					def = def,
					inst = v9,
					cx = v41,
					cy = v42,
					sx = v39,
					sy = v40,
					baseSx = v23,
					baseSy = v24,
					restCX = v41,
					restCY = v42,
					iw = width2,
					ih = height2,
					idata = Cores.getIconData and Cores.getIconData(def) or nil
				}
				local mouseX = ui and ui.tooltip and ui.tooltip.mouseX or nil
				local mouseY = ui and ui.tooltip and ui.tooltip.mouseY or nil
				local v44 = 6
				local v45 = false
				local active3 = not active2 and (not battlefield or battlefield.mode ~= "battle") and (not ui or not ui.pauseOverlayState or not ui.pauseOverlayState.active) and (not battlefield or not battlefield.imprintModal or not battlefield.imprintModal.active)

				if ui and ui._coreSelect and ui._coreSelect.active then
					active3 = false
				end

				if battlefield and battlefield.gameOver then
					active3 = false
				end

				if active3 and mouseX and mouseY then
					local uiHoverU = math.max(0, math.min(1, tonumber(v9._uiHoverU or 0) or 0))

					v43.cy = v42 + -math.floor(v44 * uiHoverU + 0.5) + v35
					v45 = require("src.ui.widgets").core_inventory_hit.contains(v43, mouseX, mouseY)
				end

				v9._uiHoverHard = v45

				local v46 = v45 and 1 or 0

				v9._uiHoverU = (v9._uiHoverU or 0) + (v46 - (v9._uiHoverU or 0)) * 0.25

				local v47 = v32 + -math.floor(v44 * (v9._uiHoverU or 0) + 0.5) + v35
				local v48 = math.floor(v47 + height2 * v24 * 0.5 + 0.5)

				v43.cy = v48

				local v49 = isManualCoreUsable(v9, Cores)
				local v50 = isManualCoreReady(v9, Cores)
				local v51 = isManualCoreTargeting(v9.key)

				v9._uiManualReady = v50 == true

				if v51 and not v49 and v9.key ~= "HammerOfFate" then
					ui._manualCoreTargetingKey = nil
					v51 = false
				end

				require("src.ui.flow").echo_shell.drawBehind(ui, v9, v43, __slotEchoShellContext and __slotEchoShellContext() or nil)

				local echoShellIconAlpha = require("src.ui.flow").echo_shell.iconAlpha(ui, v9)
				local v52, v53 = Cores.getRarity(def)
				local v54

				v54 = v53 or {
					1,
					1,
					1,
					1
				}

				local v55 = 1
				local v56, v57 = Cores.getOutlineIcon(def)

				if not v56 or not v57 then
					v56, v57 = v10, 0
				end

				local v58 = width2 + 2 * v57
				local v59 = height2 + 2 * v57
				local imageOutlineShader = M.getImageOutlineShader()
				local v60 = v51 or v9.key == "EchoShell" and v49 and ui and (ui._echoShellChoosing or Cores.echo_shell.targetKey() ~= nil)

				if v60 then
					local manualReady2 = ui and ui.coreEquipped and ui.coreEquipped.manualReady or {}
					local color = manualReady2.color or {
						1,
						0.72,
						0.18,
						1
					}
					local manualReadyOutlineShader = M.getManualReadyOutlineShader()

					love.graphics.setShader(manualReadyOutlineShader)
					manualReadyOutlineShader:send("texelStep", {
						1 / (math.max(1, v58) * v39),
						1 / (math.max(1, v59) * v40)
					})
					manualReadyOutlineShader:send("outlineColor", {
						color[1],
						color[2],
						color[3],
						color[4] or 1
					})
					manualReadyOutlineShader:send("threshold", 0.01)
					manualReadyOutlineShader:send("radiusPx", manualReady2.radiusPx or 2)
					love.graphics.setColor(1, 1, 1, 1)
					love.graphics.draw(v56, v41, v48, 0, v39, v40, v58 * 0.5, v59 * 0.5)
				elseif v50 and not v60 then
					local manualReady3 = ui and ui.coreEquipped and ui.coreEquipped.manualReady or {}
					local v61 = 0.5 + 0.5 * math.sin(now * math.pi * 2 * (manualReady3.pulseHz or 1.25))
					local v62 = v61 * v61 * (3 - 2 * v61)
					local alphaMin = tonumber(manualReady3.alphaMin or 0.12) or 0.12
					local v63 = alphaMin + ((tonumber(manualReady3.alphaMax or 0.68) or 0.68) - alphaMin) * v62
					local color2 = manualReady3.color or {
						1,
						0.72,
						0.18,
						1
					}
					local v64 = {
						color2[1],
						color2[2],
						color2[3],
						(color2[4] or 1) * v63
					}
					local radiusPx = manualReady3.radiusPx or 2
					local manualReadyOutlineShader2 = M.getManualReadyOutlineShader()

					love.graphics.setShader(manualReadyOutlineShader2)
					manualReadyOutlineShader2:send("texelStep", {
						1 / (math.max(1, v58) * v39),
						1 / (math.max(1, v59) * v40)
					})
					manualReadyOutlineShader2:send("outlineColor", v64)
					manualReadyOutlineShader2:send("threshold", 0.01)
					manualReadyOutlineShader2:send("radiusPx", radiusPx)
					love.graphics.setColor(1, 1, 1, 1)
					love.graphics.draw(v56, v41, v48, 0, v39, v40, v58 * 0.5, v59 * 0.5)
				end

				local v65 = v53 or {
					1,
					1,
					1,
					1
				}
				local v66 = 1
				local imageOutlineShader2 = M.getImageOutlineShader()

				love.graphics.setShader(imageOutlineShader2)
				imageOutlineShader2:send("texelStep", {
					1 / (math.max(1, v58) * v39),
					1 / (math.max(1, v59) * v40)
				})
				imageOutlineShader2:send("outlineColor", {
					v65[1],
					v65[2],
					v65[3],
					(v65[4] or 1) * echoShellIconAlpha
				})
				imageOutlineShader2:send("threshold", 0.01)
				imageOutlineShader2:send("radiusPx", v66)
				love.graphics.setColor(1, 1, 1, 1)
				love.graphics.draw(v56, v41, v48, 0, v39, v40, v58 * 0.5, v59 * 0.5)
				love.graphics.setShader()
				love.graphics.setColor(1, 1, 1, echoShellIconAlpha)
				love.graphics.draw(v10, v41, v48, 0, v39, v40, width2 * 0.5, height2 * 0.5)

				local uiSpawnVFX = v9._uiSpawnVFX

				if uiSpawnVFX then
					local now2 = love.timer and love.timer.getTime and love.timer.getTime() or 0
					local startT = uiSpawnVFX.startT or now2
					local dur = uiSpawnVFX.dur and uiSpawnVFX.dur[1] or 0.45
					local dur2 = uiSpawnVFX.dur and uiSpawnVFX.dur[2] or 0.35
					local dur3 = uiSpawnVFX.dur and uiSpawnVFX.dur[3] or 0.25
					local v67 = math.max(0, now2 - startT)
					local v68 = height2 * v40
					local v69 = v41
					local v70 = v48

					if v67 < dur then
						local v71 = dur > 0 and v67 / dur or 1
						local v72 = math.max(0, 1 - v71)^2

						if v72 > 0.001 and Render.getWhiteFlashShader then
							local whiteFlashShader = Render.getWhiteFlashShader()

							love.graphics.setShader(whiteFlashShader)
							whiteFlashShader:send("u_intensity", v72)
							love.graphics.setColor(1, 1, 1, 1)
							love.graphics.draw(v10, v69, v70, 0, v39, v40, width2 * 0.5, height2 * 0.5)
							love.graphics.setShader()
							love.graphics.setColor(1, 1, 1, 1)
						end
					elseif v67 < dur + dur2 then
						local v73 = v67 - dur
						local v74 = dur2 > 0 and v73 / dur2 or 1
						local v75 = math.max(0, 1 - v74)
						local v76 = v75 * v75
						local v77 = 1
						local v78 = 1
						local v79 = 1

						if uiSpawnVFX.tint and #uiSpawnVFX.tint >= 3 then
							v77, v78, v79 = uiSpawnVFX.tint[1], uiSpawnVFX.tint[2], uiSpawnVFX.tint[3]
						end

						local prevBlend, prevAlphaMode = love.graphics.getBlendMode()

						love.graphics.setBlendMode("add", "alphamultiply")
						love.graphics.setColor(v77 or 1, v78 or 1, v79 or 1, 0.45 * v76)
						love.graphics.draw(v10, v69, v70, 0, v39, v40, width2 * 0.5, height2 * 0.5)
						require("src.ui.widgets").core_rim.draw(def, v69, v70, v39, v40, width2 * 0.5, height2 * 0.5, {
							v77 or 1,
							v78 or 1,
							v79 or 1,
							0.85
						}, 1.5)

						local v80 = 0.06 * v76

						if v80 > 0.001 then
							love.graphics.setColor(v77 or 1, v78 or 1, v79 or 1, 0.22 * v76)
							love.graphics.draw(v10, v69, v70, 0, v39 * (1 + v80), v40 * (1 + v80), width2 * 0.5, height2 * 0.5)
						end

						love.graphics.setColor(1, 1, 1, 1)
						love.graphics.setBlendMode(prevBlend or "alpha", prevAlphaMode or "alphamultiply")
					elseif v67 < dur + dur2 + dur3 then
						local v81 = v67 - dur - dur2
						local v82 = dur3 > 0 and v81 / dur3 or 1
						local v83 = 0

						if v82 < 0.5 then
							local sinA2 = math.sin(v82 * math.pi)

							v83 = 0.2 * sinA2 * sinA2
						end

						if v83 > 0.001 then
							local prevBlend2, prevAlphaMode2 = love.graphics.getBlendMode()

							love.graphics.setBlendMode("add", "alphamultiply")
							love.graphics.setColor(1, 1, 1, 0.18 * v83)
							love.graphics.draw(v10, v69, v70, 0, v39, v40, width2 * 0.5, height2 * 0.5)
							love.graphics.setColor(1, 1, 1, 1)
							love.graphics.setBlendMode(prevBlend2 or "alpha", prevAlphaMode2 or "alphamultiply")
						end
					else
						v9._uiSpawnVFX = nil
					end
				end

				if v9.key == "CoinSack" or v9.key == "ChaliceGreed" then
					local v84 = v9.key == "ChaliceGreed" and Cores.chalice_greed.getSavedAmount(v9, fn25()) or Cores.getCoinSackSavedAmount and Cores.getCoinSackSavedAmount(v9) or 0
					local coinSackAmount = coreEquipped.coinSackAmount or {}
					local scale3 = math.max(0.1, tonumber(coinSackAmount.scale or 1) or 1)
					local v85 = v84
					local v86 = 1
					local v87 = 0
					local v88 = 0
					local v89 = 0
					local v90 = v9.key == "CoinSack" and v9._coinSackAmountFx or v9._uiChaliceAmountFx

					if v90 then
						local v91
						local v92

						v85, v86, v87, v88, v89, v92 = require("src.ui.effects").savings_amount.sample(v90, now, v84)

						if v92 then
							if v9.key ~= "CoinSack" then
								v9._uiChaliceAmountFx = nil
							else
								v9._coinSackAmountFx = nil
							end
						end
					end

					local v93 = Render2 and Render2.getDpsDamageFont and Render2.getDpsDamageFont(ui) or ui and ui.font or love.graphics.getFont()

					if v93 then
						local prevFont = love.graphics.getFont()
						local prevR, prevG, prevB, prevA = love.graphics.getColor()

						love.graphics.setShader()
						love.graphics.setFont(v93)

						local v94 = tostring(v85)
						local width3 = v93:getWidth(v94)
						local height3 = v93:getHeight()
						local v95 = math.floor(v41 + (tonumber(coinSackAmount.offsetX or 0) or 0) + v87 + 0.5)
						local v96 = math.floor(v48 + (tonumber(coinSackAmount.offsetY or 0) or 0) + v88 + 0.5)
						local v97 = scale3 * v86
						local shadowColor = coinSackAmount.shadowColor or {
							0.18,
							0.1,
							0.02,
							0.95
						}
						local color3 = coinSackAmount.color or {
							1,
							0.78,
							0.2,
							1
						}
						local v98 = color3[1] + (1 - color3[1]) * v89
						local v99 = color3[2] + (1 - color3[2]) * v89
						local v100 = color3[3] + (1 - color3[3]) * v89

						love.graphics.push()
						love.graphics.translate(v95, v96)
						love.graphics.scale(v97, v97)
						love.graphics.setColor(shadowColor)
						love.graphics.print(v94, -width3 * 0.5 + 1, -height3 * 0.5 + 1)
						love.graphics.setColor(v98, v99, v100, color3[4] or 1)
						love.graphics.print(v94, -width3 * 0.5, -height3 * 0.5)
						love.graphics.pop()

						if prevFont then
							love.graphics.setFont(prevFont)
						end

						love.graphics.setColor(prevR, prevG, prevB, prevA)
					end
				end

				local iconCounter = Cores.getIconCounter(v9, spinsInWave)
				local mercContractUses = ui and ui.coreEquipped and ui.coreEquipped.mercContractUses or {}
				local v101 = Render2 and Render2.getDpsDamageFont and Render2.getDpsDamageFont(ui) or ui and ui.font or love.graphics.getFont()

				if v101 then
					local v102 = v41 + width2 * v39 * 0.5
					local v103 = v48 + height2 * v40 * 0.5

					require("src.ui.widgets").count_impact.drawCounter(v9, iconCounter, v101, math.floor(v102 + (tonumber(mercContractUses.offsetX or -1) or -1) + 0.5), math.floor(v103 + (tonumber(mercContractUses.offsetY or -6) or -6) + 0.5), math.max(0.1, tonumber(mercContractUses.scale or 1) or 1), mercContractUses.color or {
						0.88,
						0.82,
						0.73,
						0.95
					})
				end

				local v104 = v9.key == "OldCrown" and v9._oldCrownTargetSym or nil

				if v104 and v104 ~= "" then
					local v105 = math.max(8, math.floor(sizePx * 0.42 + 0.5))
					local v106 = v41 + width2 * v39 * 0.5
					local v107 = v48 + height2 * v40 * 0.5
					local v108 = math.floor(v106 - v105 + 2 + 0.5)
					local v109 = math.floor(v107 - v105 + 2 + 0.5)

					love.graphics.setShader()

					local iconsSmall = loadedAssets and loadedAssets.iconsSmall and loadedAssets.iconsSmall[v104]

					if iconsSmall then
						local width4 = iconsSmall:getWidth()
						local height4 = iconsSmall:getHeight()
						local v110 = math.max(1, v105)
						local v111 = math.min(1, v110 / math.max(1, width4), v110 / math.max(1, height4))
						local v112 = math.floor(v108 + (v105 - width4 * v111) * 0.5 + 0.5)
						local v113 = math.floor(v109 + (v105 - height4 * v111) * 0.5 + 0.5)

						love.graphics.setColor(0, 0, 0, 1)
						love.graphics.draw(iconsSmall, v112 - 1, v113, 0, v111, v111)
						love.graphics.draw(iconsSmall, v112 + 1, v113, 0, v111, v111)
						love.graphics.draw(iconsSmall, v112, v113 - 1, 0, v111, v111)
						love.graphics.draw(iconsSmall, v112, v113 + 1, 0, v111, v111)
						love.graphics.setColor(1, 1, 1, 1)
						love.graphics.draw(iconsSmall, v112, v113, 0, v111, v111)
					else
						Render.drawSymbol(v104, v108, v109, math.max(1, v105), loadedAssets)
					end

					love.graphics.setColor(1, 1, 1, 1)
				end

				ui._equippedCoreRects = ui._equippedCoreRects or {}

				table.insert(ui._equippedCoreRects, v43)
			end
		end
	end

	require("src.ui.flow").echo_shell.draw(ui, __slotEchoShellContext())
end

local function fn90(right)
	if not right or not ui or not battlefield or not loadedAssets or not loadedAssets.ui or not loadedAssets.ui.fastForwardButton then
		return false
	end

	if not (phase == "spin" or phase == "prep" or phase == "battle") or battlefield.gameOver then
		return false
	end

	if ui._shopMode or ui._stoneMode then
		return false
	end

	if Tutorial and Tutorial.isRunning and Tutorial.isRunning() then
		return false
	end

	return true
end

local function fn91(right)
	if not fn90(right) then
		return false
	end

	if ui.pauseOverlayState and ui.pauseOverlayState.active then
		return false
	end

	return true
end

local function fn92(right)
	local fastForwardButton = loadedAssets and loadedAssets.ui and loadedAssets.ui.fastForwardButton

	if not right or not fastForwardButton then
		return nil
	end

	local fastForwardButton2 = ui and ui.fastForwardButton or {}
	local scale = 1
	local v1 = math.floor(5 * (ui and ui.scale or 1) + 0.5)
	local offsetX = tonumber(fastForwardButton2.offsetX) or 0
	local offsetY = tonumber(fastForwardButton2.offsetY) or 0
	local weight = math.floor(fastForwardButton:getWidth() * scale + 0.5)
	local v2 = math.floor(fastForwardButton:getHeight() * scale + 0.5)

	return {
		x = math.floor((right.x or 0) + (right.w or 0) - weight - v1 + offsetX + 0.5),
		y = math.floor((right.y or 0) + v1 + offsetY + 0.5),
		w = weight,
		h = v2,
		scale = scale
	}
end

local function fn93(right, a1, a2)
	if not fn91(right) then
		return false
	end

	local v1 = fn92(right)

	if not v1 or a1 < v1.x or a1 > v1.x + v1.w or a2 < v1.y or a2 > v1.y + v1.h then
		return false
	end

	local fastForwardButtonData = loadedAssets and loadedAssets.ui and loadedAssets.ui.fastForwardButtonData

	if fastForwardButtonData then
		local v2 = (a1 - v1.x) / math.max(0.0001, v1.scale or 1)
		local v3 = (a2 - v1.y) / math.max(0.0001, v1.scale or 1)

		if v2 < 0 or v3 < 0 or v2 >= fastForwardButtonData:getWidth() or v3 >= fastForwardButtonData:getHeight() then
			return false
		end

		local pxR, pxG, pxB, pxA = fastForwardButtonData:getPixel(math.floor(v2), math.floor(v3))

		return (pxA or 0) > 0.05
	end

	return true
end

_G.__slotHitTestBattleFastForwardButton = fn93

local function fn94(right)
	if not fn90(right) then
		if ui then
			ui._battleFastForwardButtonRect = nil
		end

		return
	end

	local ui2 = loadedAssets and loadedAssets.ui
	local battleSpeedLevel = require("src.game.combat").battle_speed.level(battlefield)
	local fastForwardButton = ui2 and (battleSpeedLevel == 3 and ui2.fastForwardButtonTriple or battleSpeedLevel >= 2 and ui2.fastForwardButtonActive or ui2.fastForwardButton)
	local v1 = fastForwardButton
	local battleFastForwardPressState = ui and ui._battleFastForwardPressState

	if battleFastForwardPressState and (battleFastForwardPressState.untilTime or 0) > love.timer.getTime() then
		local wasLevel = battleFastForwardPressState.wasLevel or 1

		v1 = ui2 and (wasLevel == 3 and ui2.fastForwardButtonTriplePressed or wasLevel == 2 and ui2.fastForwardButtonActivePressed or wasLevel == 1 and ui2.fastForwardButtonPressed) or fastForwardButton
	end

	local v2 = fn92(right)

	if not v1 or not v2 then
		return
	end

	ui._battleFastForwardButtonRect = v2

	if not fn91(right) then
		love.graphics.setColor(1, 1, 1, 1)
	else
		love.graphics.setColor(1, 1, 1, 1)
	end

	love.graphics.draw(v1, v2.x, v2.y, 0, v2.scale or 1, v2.scale or 1)

	local v3 = false

	if fn91(right) and tooltip and tooltip.mouseX and tooltip.mouseY then
		v3 = fn93(right, tooltip.mouseX, tooltip.mouseY)
	end

	if v3 and M and M.getBtnHoverOutlineShader then
		local btnHoverOutlineShader = M.getBtnHoverOutlineShader()

		if btnHoverOutlineShader then
			local width = v1:getWidth()
			local height = v1:getHeight()
			local scale = v2.scale or 1

			love.graphics.setShader(btnHoverOutlineShader)
			btnHoverOutlineShader:send("texelStep", {
				1 / math.max(1, width * scale),
				1 / math.max(1, height * scale)
			})
			btnHoverOutlineShader:send("outlineColor", {
				0.9294117647058824,
				0.9019607843137255,
				0.9529411764705882,
				1
			})
			btnHoverOutlineShader:send("threshold", 0.01)
			btnHoverOutlineShader:send("radiusPx", 2)
			love.graphics.setColor(1, 1, 1, 1)
			love.graphics.draw(v1, v2.x, v2.y, 0, scale, scale)
			love.graphics.setShader()
		end
	end

	if Controller and Controller.badge and fn91(right) and not __slotPadStoneOnTrigger() then
		Controller.badge("fastforward", v1, v2.x, v2.y, v2.scale or 1, v2.scale or 1, {
			corner = "bl"
		})
	end

	love.graphics.setColor(1, 1, 1, 1)
end

_G.__slotDrawBattleFastForwardButton = fn94

function __slotRequestManualBattleStart(a1)
	if CoreSelectFlow.hasPending(ui) then
		require("src.ui.effects").core_selection.trigger(ui, love.timer.getTime())

		return
	end

	if not __slotCanStartBattleNow() then
		return
	end

	if slot and slot._witchTorchPending then
		return
	end

	if slot and slot._doubleLedgerCascade and slot._doubleLedgerCascade.active then
		return
	end

	if slot and slot._doubleLedgerCascadePending then
		return
	end

	if slot and slot._luckyNail and slot._luckyNail.active then
		return
	end

	if slot and slot.result and slot.result.winSeq and slot.result.winSeq.active then
		return
	end

	if slot and slot.spin and slot.spin.active then
		return
	end

	for i, reel in ipairs(slot and slot.reels or {}) do
		if reel and reel.nudge and reel.nudge.active then
			return
		end
	end

	if pendingBattle and pendingBattle.deferStart then
		return
	end

	if ui and ui.slot and ui.slot.crookedFangSwap and ui.slot.crookedFangSwap.active then
		return
	end

	if ui and ui.slot and ui.slot.tricksterCubeTurn and ui.slot.tricksterCubeTurn.active then
		return
	end

	local cooldown = ui and ui.battle and ui.battle.readyIcon and ui.battle.readyIcon.cooldown or 0.6

	battlefield._readyClickCooldown = battlefield._readyClickCooldown or 0

	if battlefield.waveTimer and battlefield.waveTimer.state == "fading" or (battlefield._readyClickCooldown or 0) > 0 then
		return
	end

	if battlefield.waveTimer then
		battlefield.waveTimer.state = "fading"
		battlefield.waveTimer.fadeT = 0
		battlefield.waveTimer.manualStart = true

		local fadeDur = battlefield.waveTimer.fadeDur or 0.6
		local postStartLockBufferSec = ui and ui.battlefieldSections and ui.battlefieldSections.postStartLockBufferSec or 0.05

		ui._shopModeLockUntil = love.timer.getTime() + fadeDur + postStartLockBufferSec
		battlefield._readyClickCooldown = cooldown
	end

	if a1 and Tutorial and Tutorial.onBattleStarted then
		Tutorial.onBattleStarted(ui)
	end
end

function __slotPadStoneOnTrigger()
	return battlefield ~= nil and battlefield.mode ~= "battle" and require("src.game.stone").isSystemUnlocked(battlefield) == true
end

function __slotCodexTabLive()
	if not ui or not battlefield or not ui.pauseOverlayState then
		return false
	end

	if phase ~= "spin" and phase ~= "prep" and phase ~= "battle" then
		return false
	end

	local pauseOverlayState = ui.pauseOverlayState

	if pauseOverlayState.active or pauseOverlayState.settingsMode then
		return false
	end

	if battlefield.gameOver then
		return false
	end

	if ui._restartConfirm and ui._restartConfirm.active then
		return false
	end

	if ui._coreSelect and ui._coreSelect.active then
		return false
	end

	if ui._stoneActivated and ui._stoneActivated.active then
		return false
	end

	if Tutorial and (Tutorial.isRunning and Tutorial.isRunning() or Tutorial.isPending and Tutorial.isPending() or Tutorial.isActive and Tutorial.isActive()) then
		return false
	end

	return (Mainmenu and Mainmenu.isCollectionAvailable and Mainmenu.isCollectionAvailable()) == true
end

function __slotOpenCodexInGame()
	if not __slotCodexTabLive() then
		return false
	end

	local pauseOverlayState = ui.pauseOverlayState
	local pauseOverlay = ui.pauseOverlay or {}

	pauseOverlayState.active = true
	pauseOverlayState.langDropdownOpen = false
	pauseOverlayState.playHovered, pauseOverlayState.replayHovered, pauseOverlayState.forfeitHovered = false, false, false
	pauseOverlayState.optionHovered, pauseOverlayState.toMainHovered = false, false
	pauseOverlayState.settingsMode, pauseOverlayState._settingsPending, pauseOverlayState._settingsT = false, false, 0
	pauseOverlayState.y = pauseOverlay.hiddenY or -(ui.virtual and ui.virtual.H or 128)
	pauseOverlayState.v = 0
	pauseOverlayState.codexOpen, pauseOverlayState.codexBook = true
	pauseOverlayState.codexT = pauseOverlay.settingsDelaySec or 0.35
	pauseOverlayState.codexDirect = true

	if drag and drag.active then
		if battlefield.setRosterHeld and drag.ref then
			battlefield:setRosterHeld(drag.ref, false)
		end

		if battlefield.dropRoster and drag.ref then
			battlefield:dropRoster(drag.ref)
		end

		drag.active = false
		drag.ref = nil
	end

	stopSlotMachineSounds()
	stopHolyRaySound()

	local tooltip2 = ui.tooltip

	if tooltip2 then
		tooltip2.locked = false
		tooltip2.state = "IDLE"
		tooltip2.target = nil
		tooltip2.candidate = nil
		tooltip2.fade = 0
		tooltip2.pinSide = nil
	end

	return true
end

function __slotRunShortcutAction(a1)
	if not battlefield or not ui then
		return false
	end

	if phase ~= "spin" and phase ~= "prep" and phase ~= "battle" then
		return false
	end

	if ui._stoneActivated and ui._stoneActivated.active then
		return false
	end

	local pauseOverlayState = ui.pauseOverlayState

	if pauseOverlayState and (pauseOverlayState.active or pauseOverlayState.settingsMode) then
		return false
	end

	if battlefield.gameOver then
		return false
	end

	if a1 == "codex" then
		if not __slotOpenCodexInGame() then
			return false
		end

		playButtonClickSound()

		return true
	end

	if a1 == "battle" then
		local v1 = Tutorial and Tutorial.isBattleReadyStep and Tutorial.isBattleReadyStep()

		if battlefield.mode == "battle" or battlefield.classSelect or battlefield.awakeningModal then
			return false
		end

		if battlefield.imprintModal and battlefield.imprintModal.active then
			return false
		end

		if ui._stoneActivated and ui._stoneActivated.active then
			return false
		end

		if ui._shopMode or ui._stoneMode then
			return false
		end

		if ui._coreSelect and ui._coreSelect.active then
			return false
		end

		local waveTimer2 = battlefield.waveTimer

		if not waveTimer2 or not waveTimer2.dur or not (waveTimer2.dur > 0) then
			return false
		end

		__slotRequestManualBattleStart(v1)

		return true
	elseif a1 == "shop" then
		local shopMode = ui._shopMode and "section_battlefield" or "section_shop"
		local v2 = Controller and Controller.marks and Controller.marks.find(shopMode)

		if not v2 then
			return false
		end

		ui._sectionShortcut = true

		Controller.clickAt(v2.x + v2.w * 0.5, v2.y + v2.h * 0.5)

		ui._sectionShortcut = nil

		return true
	elseif a1 == "stone" then
		local v3 = Controller and Controller.marks and Controller.marks.find(ui._stoneMode and "section_battlefield" or "section_stone")

		if not v3 then
			return false
		end

		ui._sectionShortcut = true

		Controller.clickAt(v3.x + v3.w * 0.5, v3.y + v3.h * 0.5)

		ui._sectionShortcut = nil

		return true
	elseif a1 == "reroll" or a1 == "nudge1" or a1 == "nudge2" or a1 == "nudge3" then
		for i, slotPadGameTarget in ipairs(__slotPadGameTargets and __slotPadGameTargets() or {}) do
			local valType = type(slotPadGameTarget.id) == "string" and slotPadGameTarget.id or ""

			if a1 == "reroll" and valType:sub(1, 11) == "shop_reroll" or a1 ~= "reroll" and (valType == a1 or valType == a1 .. "d") then
				Controller.clickAt(slotPadGameTarget.x + slotPadGameTarget.w * 0.5, slotPadGameTarget.y + slotPadGameTarget.h * 0.5)

				return true
			end
		end

		return false
	elseif a1 == "synergy" or a1 == "dps" then
		if ui._shopMode or ui._stoneMode then
			return false
		end

		if battlefield.classSelect or battlefield.awakeningModal then
			return false
		end

		if battlefield.imprintModal and battlefield.imprintModal.active then
			return false
		end

		if ui._coreSelect and ui._coreSelect.active then
			return false
		end

		local toggleDpsWindow = Render2 and (a1 == "synergy" and Render2.toggleSynergyWindow or Render2.toggleDpsWindow)

		if not toggleDpsWindow or not toggleDpsWindow(ui, battlefield) then
			return false
		end

		playButtonClickSound()

		return true
	elseif a1 == "fastforward" then
		local right = lastLayout and lastLayout.right

		if not right or not fn91(right) then
			return false
		end

		local battleSpeedLevel = require("src.game.combat").battle_speed.level(battlefield)

		require("src.game.combat").battle_speed.cycle(battlefield)

		ui._battleFastForwardPressState = ui._battleFastForwardPressState or {}
		ui._battleFastForwardPressState.wasLevel = battleSpeedLevel

		local fastForwardButton = ui and ui.fastForwardButton or {}
		local pressDur = tonumber(fastForwardButton.pressDur) or 0.1

		if pressDur < 0 then
			pressDur = 0
		end

		ui._battleFastForwardPressState.untilTime = love.timer.getTime() + pressDur

		playButtonClickSound()

		return true
	end

	return false
end

local function fn95(a1)
	if _G.Render2 and _G.Render2.preDrawBattlefield then
		_G.Render2.preDrawBattlefield(a1, battlefield)
	end

	local v1 = (phase == "spin" or phase == "prep" or phase == "battle") and battlefield

	Render.drawBattlefield(ui, a1, battlefield, loadedAssets, v1)
	require("src.ui.widgets").shop_funds.drawLabel(ui)

	if _G.Render2 and _G.Render2.postDrawBattlefield then
		_G.Render2.postDrawBattlefield()
	end
end

function ensureMenuSettingsOverlayState()
	if not ui then
		return nil
	end

	ui.menuSettingsOverlayState = ui.menuSettingsOverlayState or {}

	local menuSettingsOverlayState = ui.menuSettingsOverlayState
	local v1 = (ui.pauseOverlay or {}).hiddenY or -(ui and ui.virtual and ui.virtual.H or 128)

	if menuSettingsOverlayState.y == nil then
		menuSettingsOverlayState.y = v1
	end

	if menuSettingsOverlayState.v == nil then
		menuSettingsOverlayState.v = 0
	end

	if menuSettingsOverlayState.open == nil then
		menuSettingsOverlayState.open = false
	end

	if menuSettingsOverlayState.paperT == nil then
		menuSettingsOverlayState.paperT = 0
	end

	if menuSettingsOverlayState.settingsScrollY == nil then
		menuSettingsOverlayState.settingsScrollY = 0
	end

	if menuSettingsOverlayState.settingsScrollMax == nil then
		menuSettingsOverlayState.settingsScrollMax = 0
	end

	if menuSettingsOverlayState.langDropdownOpen == nil then
		menuSettingsOverlayState.langDropdownOpen = false
	end

	ui.menuSettings = ui.menuSettings or {}

	local menuSettings = ui.menuSettings

	if menuSettings.masterVolume == nil then
		menuSettings.masterVolume = 1
	end

	if menuSettings.bgmVolume == nil then
		menuSettings.bgmVolume = 1
	end

	if menuSettings.sfxVolume == nil then
		menuSettings.sfxVolume = 1
	end

	if menuSettings.battleSfxVolume == nil then
		menuSettings.battleSfxVolume = menuSettings.sfxVolume
	end

	if menuSettings.language == nil then
		menuSettings.language = "ko"
	end

	if menuSettings.tutorialEnabled == nil then
		menuSettings.tutorialEnabled = true
	end

	if menuSettings.screenShake == nil then
		menuSettings.screenShake = true
	end

	if menuSettings.displayMode == nil then
		local v2 = false

		if love.window and love.window.getFullscreen then
			v2 = love.window.getFullscreen()
		end

		local v3 = false

		if not v2 and love.window and love.window.getMode then
			local v4, v5, v6, v7 = pcall(love.window.getMode)

			v3 = v4 and v7 and v7.borderless == true or false
		end

		menuSettings.displayMode = v2 and "fullscreen" or v3 and "borderless" or "windowed"
	end

	return menuSettingsOverlayState
end

local function fn96(a1, a2)
	if not ui or not ui.virtual then
		return
	end

	local ui2 = loadedAssets and loadedAssets.ui
	local messageWindow = ui2 and ui2.messageWindow
	local v1 = messageWindow and messageWindow:getHeight() or 160
	local restartConfirm = ui and ui.restartConfirm or {}
	local centerY = restartConfirm.centerY or math.floor(ui.virtual.H * (restartConfirm.centerFracY or 0.5) + 0.5)
	local boardOffsetY = restartConfirm.boardOffsetY or 0
	local v2 = math.floor(centerY - v1 * 0.5 + boardOffsetY + 0.5)

	ui._restartConfirm = {
		v = 0,
		active = true,
		y = v2,
		targetY = v2,
		action = a1,
		prompt = a2
	}
end

local function fn97()
	if webMenu.writable then
		return false
	end
	local v1 = fn4() or "en"
	local v2 = {
		screenShake = true,
		sfxVolume = 1,
		tutorialEnabled = true,
		battleSfxVolume = 1,
		masterVolume = 1,
		bgmVolume = 1,
		displayMode = "borderless",
		vsyncEnabled = true,
		language = v1
	}

	ui = ui or {}
	ui.menuSettings = {
		displayMode = v2.displayMode,
		masterVolume = v2.masterVolume,
		sfxVolume = v2.sfxVolume,
		battleSfxVolume = v2.battleSfxVolume,
		bgmVolume = v2.bgmVolume,
		language = v2.language,
		tutorialEnabled = v2.tutorialEnabled,
		vsyncEnabled = v2.vsyncEnabled,
		screenShake = v2.screenShake
	}
	_G.currentGameLang = v2.language

	if Controller and Controller.resetToDefaults then
		Controller.resetToDefaults()

		v2.controls = Controller.serialize()
	end

	if love.audio and love.audio.setVolume then
		love.audio.setVolume(v2.masterVolume)
	end

	if displayModeTransition then
		displayModeTransition.active = false
		displayModeTransition.phase = "idle"
		displayModeTransition.alpha = 0
	end

	if applyDisplayMode then
		applyDisplayMode(v2.displayMode)
	end

	if applyVSyncSetting then
		applyVSyncSetting()
	end

	require("src.presentation_pacer").setFrameCap(nil)

	if updateScreenScale then
		updateScreenScale()
	end

	if Mainmenu and Mainmenu.setOriginiteAmount then
		Mainmenu.setOriginiteAmount(0)
	end

	if Upgrade and Upgrade.setUpgradeState then
		Upgrade.setUpgradeState({})
	end

	local v3 = {
		true,
		false,
		false,
		false,
		false
	}
	local v4 = {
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
	local v5 = {
		{},
		{},
		{}
	}

	if Mainmenu and Mainmenu.stageSelect then
		local stageSelect = Mainmenu.stageSelect

		stageSelect.unlockedStages = v3
		stageSelect.newStages = {}
		stageSelect.unlockedDifficulties = v4
		stageSelect.clearedDifficulties = v5
	end

	OriginiteFirstReachedGates = {}
	RunSaveSlots = {}

	require("src.game.endless").reset()
	require("src.game.discovery").reset()
	require("src.game.achievements").load(nil)

	if Mainmenu and Mainmenu.setRunSaves then
		Mainmenu.setRunSaves(RunSaveSlots)
	end

	local okSave, Save = pcall(require, "src.save")

	if not okSave or not Save or not Save.save then
		return false
	end

	local v6 = {
		originite = 0,
		upgrades = {},
		unlockedStages = v3,
		unlockedDifficulties = v4,
		newStages = {},
		clearedDifficulties = v5,
		originiteFirstReachedGates = OriginiteFirstReachedGates,
		runSaves = RunSaveSlots,
		settings = v2
	}
	local ok, res = pcall(Save.save, v6)

	return ok and res == true
end

local function fn98(a1)
	local v1 = a1 == "pause" and ui and ui.pauseOverlayState or ui and ui.menuSettingsOverlayState

	if v1 and v1.page == "controls" and Controller and Controller.settingsItems then
		return Controller.settingsItems()
	end

	local list = {}
	local language = ui and ui.menuSettings and ui.menuSettings.language or "ko"
	local v2 = a1 == "pause"

	table.insert(list, {
		kind = "radio",
		key = "displayMode",
		label = Language.getText("settings_display_mode", language),
		options = {
			{
				value = "windowed",
				label = Language.getText("settings_windowed", language)
			},
			{
				value = "borderless",
				label = Language.getText("settings_borderless", language)
			},
			{
				value = "fullscreen",
				label = Language.getText("settings_fullscreen", language)
			}
		},
		get = function()
			return ui and ui.menuSettings and ui.menuSettings.displayMode or "windowed"
		end,
		set = function(a2)
			if not ui or not ui.menuSettings then
				return
			end

			if a2 ~= "windowed" and a2 ~= "fullscreen" and a2 ~= "borderless" then
				return
			end

			if ui.menuSettings.displayMode == a2 then
				return
			end

			local mouseX, mouseY = love.mouse.getPosition()
			local v10 = 0
			local v11 = 0

			if not toVirtual then
				v10 = (mouseX - (screenOffsetX or 0)) / (screenScale or 1)
				v11 = (mouseY - (screenOffsetY or 0)) / (screenScale or 1)
			else
				v10, v11 = toVirtual(mouseX, mouseY)
			end

			displayModeTransition.active = true
			displayModeTransition.phase = "fade_in"
			displayModeTransition.alpha = 0
			displayModeTransition.t = 0
			displayModeTransition.targetMode = a2
			displayModeTransition.vx = v10
			displayModeTransition.vy = v11
		end
	})

	local PlatformWindow2 = require("src.platform_window")
	local v3, v4 = PlatformWindow2.windowUsableArea()
	local v5 = PlatformWindow2.windowScales(v3, v4)

	if #v5 > 1 and ui and ui.menuSettings and ui.menuSettings.displayMode == "windowed" then
		local v6 = {}

		for i, item in ipairs(v5) do
			local v7, v8 = PlatformWindow2.windowSizeForScale(item)

			v6[i] = {
				value = item,
				label = v7 .. "x" .. v8
			}
		end

		table.insert(list, {
			kind = "radio",
			key = "windowScale",
			label = Language.getText("settings_window_size", language),
			options = v6,
			get = function()
				return PlatformWindow2.clampWindowScale(ui and ui.menuSettings and ui.menuSettings.windowScale, v3, v4)
			end,
			set = function(a2)
				if not ui or not ui.menuSettings then
					return
				end

				if displayModeTransition.active then
					return
				end

				a2 = PlatformWindow2.clampWindowScale(a2, v3, v4)

				local v10 = PlatformWindow2.clampWindowScale(ui.menuSettings.windowScale, v3, v4)

				if a2 == v10 then
					return
				end

				local mouseX, mouseY = love.mouse.getPosition()
				local v11 = 0
				local v12 = 0

				if toVirtual then
					v11, v12 = toVirtual(mouseX, mouseY)
				else
					v11 = (mouseX - (screenOffsetX or 0)) / (screenScale or 1)
					v12 = (mouseY - (screenOffsetY or 0)) / (screenScale or 1)
				end

				ui.menuSettings.windowScale = a2
				displayModeTransition.active = true
				displayModeTransition.phase = "fade_in"
				displayModeTransition.alpha = 0
				displayModeTransition.t = 0
				displayModeTransition.targetMode = "windowed"
				displayModeTransition.vx = v11
				displayModeTransition.vy = v12
				displayModeTransition.revertWindowScale = v10
			end
		})
	end

	table.insert(list, {
		kind = "checkbox",
		key = "vsyncEnabled",
		label = Language.getText("settings_vsync", language),
		get = function()
			return not ui or not ui.menuSettings or ui.menuSettings.vsyncEnabled ~= false
		end,
		set = function(a2)
			if not ui then
				return
			end

			ui.menuSettings = ui.menuSettings or {}
			ui.menuSettings.vsyncEnabled = a2 == true

			if applyVSyncSetting then
				applyVSyncSetting()
			end
		end
	})

	local PresentationPacer2 = require("src.presentation_pacer")
	local v9 = PresentationPacer2.frameCaps(PresentationPacer2.monitorHz())

	if #v9 > 0 then
		local list2 = {}

		for j, item2 in ipairs(v9) do
			list2[j] = {
				value = item2,
				label = tostring(item2)
			}
		end

		list2[#list2 + 1] = {
			value = 0,
			label = Language.getText("settings_max_fps_unlimited", language)
		}

		table.insert(list, {
			kind = "radio",
			key = "fpsCap",
			label = Language.getText("settings_max_fps", language),
			options = list2,
			get = function()
				local v10 = PresentationPacer2.frameCapValue(ui and ui.menuSettings and ui.menuSettings.fpsCap)

				for k, item3 in ipairs(v9) do
					if item3 == v10 then
						return item3
					end
				end

				return 0
			end,
			set = function(a2)
				if not ui then
					return
				end

				ui.menuSettings = ui.menuSettings or {}
				ui.menuSettings.fpsCap = PresentationPacer2.setFrameCap(a2)
			end
		})
	end

	local CpuCores = require("src.cpu_cores")

	if CpuCores.available() then
		table.insert(list, {
			kind = "checkbox",
			key = "cpuStability",
			label = Language.getText("settings_cpu_stability", language),
			get = function()
				return CpuCores.enabled()
			end,
			set = function(a2)
				if not ui then
					return
				end

				ui.menuSettings = ui.menuSettings or {}
				ui.menuSettings.cpuStability = a2 == true

				CpuCores.set(a2 == true)
			end
		})
	end

	table.insert(list, {
		kind = "checkbox",
		key = "screenShake",
		label = Language.getText("settings_screen_shake", language),
		get = function()
			return require("src.ui.screen").shake.enabled()
		end,
		set = function(a2)
			if not ui then
				return
			end

			ui.menuSettings = ui.menuSettings or {}
			ui.menuSettings.screenShake = a2 == true
		end
	})
	table.insert(list, {
		step = 0.01,
		max = 1,
		min = 0,
		kind = "slider",
		key = "bgmVolume",
		label = Language.getText("settings_bgm_volume", language),
		get = function()
			return ui and ui.menuSettings and ui.menuSettings.bgmVolume or 1
		end,
		set = function(a2)
			if not ui or not ui.menuSettings then
				return
			end

			a2 = tonumber(a2) or 1

			if a2 < 0 then
				a2 = 0
			elseif a2 > 1 then
				a2 = 1
			end

			ui.menuSettings.bgmVolume = a2
		end
	})
	table.insert(list, {
		step = 0.01,
		max = 1,
		min = 0,
		kind = "slider",
		key = "sfxVolume",
		label = Language.getText("settings_sfx_volume", language),
		get = function()
			return ui and ui.menuSettings and ui.menuSettings.sfxVolume or 1
		end,
		set = function(a2)
			if not ui or not ui.menuSettings then
				return
			end

			a2 = tonumber(a2) or 1

			if a2 < 0 then
				a2 = 0
			elseif a2 > 1 then
				a2 = 1
			end

			if ui.menuSettings.battleSfxVolume == nil then
				ui.menuSettings.battleSfxVolume = require("src.audio.procedural_audio").battleVolume(ui)
			end

			ui.menuSettings.sfxVolume = a2

			require("src.audio.procedural_audio").applyVolumes(loadedAssets, ui, "sfx")
		end
	})
	table.insert(list, {
		step = 0.01,
		max = 1,
		min = 0,
		kind = "slider",
		key = "battleSfxVolume",
		label = Language.getText("settings_battle_sfx_volume", language),
		get = function()
			return require("src.audio.procedural_audio").battleVolume(ui)
		end,
		set = function(a2)
			if not ui or not ui.menuSettings then
				return
			end

			a2 = math.max(0, math.min(1, tonumber(a2) or 1))
			ui.menuSettings.battleSfxVolume = a2

			require("src.audio.procedural_audio").applyVolumes(loadedAssets, ui, "battle")
		end
	})
	table.insert(list, {
		kind = "link",
		key = "controls",
		label = Language.getText("settings_controls", language),
		valueLabel = Language.getText("settings_controls_open", language),
		set = function()
			local pauseOverlayState = v2 and ui and ui.pauseOverlayState or ui and ui.menuSettingsOverlayState

			__slotSettingsOpenControlsPage(pauseOverlayState)
		end
	})
	table.insert(list, {
		kind = "dropdown",
		key = "language",
		label = Language.getText("settings_language", language),
		options = {
			{
				value = "ko",
				fontLang = "ko",
				label = Language.getText("settings_korean", "ko")
			},
			{
				value = "en",
				fontLang = "en",
				label = Language.getText("settings_english", "en")
			},
			{
				value = "ja",
				fontLang = "ja",
				label = Language.getText("settings_japanese", "ja")
			},
			{
				value = "zh",
				fontLang = "zh",
				label = Language.getText("settings_chinese", "zh")
			},
			{
				value = "zh-Hant",
				fontLang = "zh-Hant",
				label = Language.getText("settings_chinese_traditional", "zh-Hant")
			},
			{
				value = "fr",
				fontLang = "fr",
				label = Language.getText("settings_french", "fr")
			},
			{
				value = "it",
				fontLang = "it",
				label = Language.getText("settings_italian", "it")
			},
			{
				value = "de",
				fontLang = "de",
				label = Language.getText("settings_german", "de")
			},
			{
				value = "es",
				fontLang = "es",
				label = Language.getText("settings_spanish", "es")
			},
			{
				value = "ru",
				fontLang = "ru",
				label = Language.getText("settings_russian", "ru")
			},
			{
				value = "pl",
				fontLang = "pl",
				label = Language.getText("settings_polish", "pl")
			},
			{
				value = "pt",
				fontLang = "pt",
				label = Language.getText("settings_portuguese_brazil", "pt")
			},
			{
				value = "tr",
				fontLang = "tr",
				label = Language.getText("settings_turkish", "tr")
			}
		},
		get = function()
			return ui and ui.menuSettings and ui.menuSettings.language or "ko"
		end,
		set = function(a2)
			if not ui or not ui.menuSettings then
				return
			end

			ui.menuSettings.language = a2
			_G.currentGameLang = a2

			if Config and Config.reloadLanguageFonts then
				Config.reloadLanguageFonts(ui)
			end

			if Render2 and Render2.reloadLanguageFonts then
				Render2.reloadLanguageFonts(ui)
			end

			if Upgrade and Upgrade.reloadLanguageFonts then
				Upgrade.reloadLanguageFonts(ui)
			end

			if Mainmenu and Mainmenu.reloadFonts then
				Mainmenu.reloadFonts()
			end
		end
	})
	table.insert(list, {
		kind = "radio",
		key = "tutorialEnabled",
		label = Language.getText("settings_tutorial", language),
		options = {
			{
				value = true,
				label = Language.getText("settings_enabled", language)
			},
			{
				value = false,
				label = Language.getText("settings_disabled", language)
			}
		},
		get = function()
			return not ui or not ui.menuSettings or ui.menuSettings.tutorialEnabled ~= false
		end,
		set = function(a2)
			if not ui then
				return
			end

			ui.menuSettings = ui.menuSettings or {}
			ui.menuSettings.tutorialEnabled = a2 == true
		end
	})
	table.insert(list, {
		kind = "button",
		key = "resetSaveData",
		label = Language.getText("settings_reset_save_data", language),
		disabled = v2 or webMenu.writable,
		set = function()
			if v2 or webMenu.writable then
				return
			end

			if Mainmenu and Mainmenu.openConfirm then
				Mainmenu.openConfirm(ui, "resetsave", Language.getText("settings_reset_save_data_prompt", language))
			end
		end
	})

	return list
end

local function fn99(a1, a2, weight, a3, optionPaperBackground)
	local content2 = optionPaperBackground and optionPaperBackground.content or {}
	local padX = tonumber(content2.padX) or 72
	local padY = tonumber(content2.padY) or 48
	local extraTop = tonumber(content2.extraTop) or 16
	local offsetX = tonumber(content2.offsetX) or 0
	local offsetY = tonumber(content2.offsetY) or 0
	local widthAlign = tostring(content2.widthAlign or "center")
	local widthPx = tonumber(content2.widthPx)
	local v1 = widthPx ~= nil
	local v2 = math.max(1, weight - padX * 2)
	local v3 = v2

	if v1 then
		if widthPx > 0 then
			v3 = widthPx
		elseif widthPx < 0 then
			v3 = v2 + widthPx
		end
	end

	local v4 = math.max(1, math.min(v3, weight))
	local v5

	if v1 and widthAlign == "center" then
		v5 = a1 + math.floor((weight - v4) * 0.5 + 0.5) + offsetX
	else
		v5 = a1 + padX + offsetX
	end

	local v6 = a2 + padY + extraTop + offsetY
	local v7 = math.max(1, a3 - padY * 2 - extraTop)

	return v5, v6, v4, v7
end

local function fn100(menuSettingsOverlayState, pauseOverlay, ui2)
	if not menuSettingsOverlayState or not pauseOverlay or not ui2 then
		return nil
	end

	local optionPaperBackground = ui2.optionPaperBackground
	local optionPaperBackground2 = pauseOverlay.optionPaperBackground

	if not optionPaperBackground or not optionPaperBackground2 or optionPaperBackground2.enabled == false then
		return nil
	end

	local hiddenY = pauseOverlay.hiddenY or -(ui and ui.virtual and ui.virtual.H or 128)
	local v1 = math.floor((menuSettingsOverlayState.y or hiddenY) + 0.5)

	local function fn122(a1)
		return 1 - (1 - a1) * (1 - a1) * (1 - a1)
	end

	local v2 = 0.08
	local v3 = 0.45
	local paperT = menuSettingsOverlayState.paperT or 0

	if paperT < v2 then
		return nil
	end

	local v4 = math.min(1, (paperT - v2) / v3)
	local v5 = -40 * (1 - fn122(v4))
	local scale = optionPaperBackground2.scale or 1
	local width = optionPaperBackground:getWidth()
	local height = optionPaperBackground:getHeight()
	local weight = math.floor(width * scale + 0.5)
	local v6, v7 = math.floor((ui.virtual.W - weight) / 2), math.floor((optionPaperBackground2.offsetY or 0) + 0.5)
	local v8 = math.floor(v1 + v7 + v5 + 0.5)
	local v9 = math.floor(height * scale + 0.5)
	local v10, v11, weight2, v12 = fn99(v6, v8, weight, v9, optionPaperBackground2)

	return {
		paper = {
			x = v6,
			y = v8,
			w = weight,
			h = v9,
			s = scale
		},
		content = {
			x = v10,
			y = v11,
			w = weight2,
			h = v12
		}
	}
end

function isMenuSettingsOverlayBlocking()
	local menuSettingsOverlayState = ui and ui.menuSettingsOverlayState
	local pauseOverlay = ui and ui.pauseOverlay

	if not menuSettingsOverlayState or not pauseOverlay then
		return false
	end

	local hiddenY = pauseOverlay.hiddenY or -(ui and ui.virtual and ui.virtual.H or 128)
	local v1 = menuSettingsOverlayState.y or hiddenY
	local v2 = menuSettingsOverlayState.v or 0

	if menuSettingsOverlayState.open then
		return true
	end

	if math.abs(v2) > 0.02 then
		return true
	end

	if math.abs(v1 - hiddenY) > (pauseOverlay and pauseOverlay.snapEps or 0.5) then
		return true
	end

	return false
end

function openMenuSettingsOverlay()
	local v1 = ensureMenuSettingsOverlayState()

	if not v1 then
		return
	end

	v1.open = true
	v1.paperT = 0
	v1.settingsScrollY = 0

	require("src.ui.widgets").smooth_scroll.stop(v1, "settingsScrollY")

	v1.draggingSettingsScrollbar = nil
	v1.draggingSlider = nil
	v1.langDropdownOpen = false
	v1.page = nil

	playWoodDropSoundDelayed(0.2)

	if webMenu.enabled then
		print("SLOTBOUND_WEB_SETTINGS_OPEN")
	end
end

function closeMenuSettingsOverlay()
	local v1 = ensureMenuSettingsOverlayState()

	if not v1 then
		return
	end

	if v1.open then
		playWoodUpSound()
		if webMenu.enabled then
			print("SLOTBOUND_WEB_SETTINGS_CLOSED")
		end
	end

	v1.open = false

	require("src.ui.widgets").smooth_scroll.stop(v1, "settingsScrollY")

	v1.langDropdownOpen = false
	if webMenu.writable and phase == "menu" and s11 then
		s11({ captureRun = false })
	end
end

function getSettingsScrollbarGeometry(a1, a2, a3, a4, a5)
	if not a5 then
		return nil
	end

	local settingsScrollMax = a5.settingsScrollMax or 0
	local v1 = 5
	local v2 = math.floor(a1 + a3 - 8 + 0.5)
	local v3 = math.floor(a2 + 6 + 0.5)
	local v4 = math.max(1, math.floor(a4 - 12 + 0.5))
	local v5 = math.max(1, a4)
	local v6 = v5 + settingsScrollMax
	local v7 = math.max(16, math.floor(v4 * (v5 / math.max(1, v6)) + 0.5))
	local v8 = math.min(v4, v7)
	local v9 = math.max(0, v4 - v8)
	local settingsScrollY = math.max(0, math.min(settingsScrollMax, a5.settingsScrollY or 0))
	local v10 = v3

	if settingsScrollMax > 0 and v9 > 0 then
		v10 = math.floor(v3 + settingsScrollY / settingsScrollMax * v9 + 0.5)
	end

	return {
		trackX = v2,
		trackY = v3,
		trackW = v1,
		trackH = v4,
		thumbX = v2 - 1,
		thumbY = v10,
		thumbW = v1 + 2,
		thumbH = v8
	}
end

local function fn101(a1, a2, a3, a4)
	local v1 = math.min(a4, 108)

	return a1 + 3, a2, a3, v1
end

function __slotSettingsDropdownGeometry(a1, a2, a3, a4, a5)
	local v1 = 26
	local v2 = 100
	local v3 = 10
	local v4 = math.floor(a1 + a2 - v2 - v3 + 0.5)
	local v5 = (v4 - 36 + (v4 + v2)) * 0.5
	local v6 = 120
	local v7 = v1 - 8
	local v8 = math.floor(v5 - v6 * 0.5 + 0.5)
	local v9 = a3 + 4

	a4 = a4 or 0

	local v10 = ui and ui.virtual and ui.virtual.H or 360
	local v11 = 2
	local v12 = math.min(a4, 5)
	local v13 = math.floor((v10 - v11 - (v9 + v7)) / v1)
	local v14 = math.floor((v9 - v11) / v1)
	local v15 = math.min(v12, v13)
	local v16 = false

	if v15 < math.min(v12, 3) and v13 < v14 then
		v16 = true
		v15 = math.min(v12, v14)
	end

	local v17 = math.max(math.min(1, a4), v15)
	local v18 = v17 * v1
	local v19 = v16 and v9 - v18 or v9 + v7
	local v20 = math.max(0, a4 - v17)
	local v21 = 0

	if a5 then
		v21 = math.max(0, math.min(v20, math.floor(tonumber(a5.langDropdownScroll) or 0)))
		a5.langDropdownScroll = v21
		a5._langDropdownMaxScroll = v20
	end

	return {
		boxX = v8,
		boxY = v9,
		boxW = v6,
		boxH = v7,
		listTop = v19,
		listH = v18,
		optH = v1,
		up = v16,
		visible = v17,
		first = v21,
		maxScroll = v20
	}
end

function __slotSettingsLayout(a1, a2, a3)
	a1 = a1 or {}

	local font = ui and ui.font or love.graphics.getFont()
	local language = ui and ui.menuSettings and ui.menuSettings.language or _G.currentGameLang or "ko"
	local v1 = {}
	local v2 = {}

	for i, item in ipairs(a1) do
		local label = item.label

		if type(label) == "function" then
			label = label()
		end

		v1[i] = tostring(label or "")
		v2[i] = tostring(item.kind) .. ":" .. v1[i] .. ":" .. tostring(item.valueLabel or "")
	end

	local joined = table.concat(v2, "\x01") .. "\x02" .. a2 .. "," .. a3 .. "," .. language .. "," .. tostring(font)
	local settingsLayouts = M.settingsLayouts

	if not settingsLayouts or settingsLayouts.n > 48 then
		settingsLayouts = {
			n = 0,
			map = {}
		}
		M.settingsLayouts = settingsLayouts
	end

	if settingsLayouts.map[joined] then
		return settingsLayouts.map[joined]
	end

	local TextFit = require("src.ui.widgets").text_fit
	local v3 = 6
	local v4 = 9
	local v5 = 4
	local v6 = math.floor(a2 + a3 - 110 + 0.5)
	local v7 = v6 + 32
	local v8 = math.floor(v7 - 70 + 0.5)
	local v9 = math.floor(v7 - 60 + 0.5)
	local width = font:getWidth("100%")
	local v10 = 0
	local v11 = 0
	local v12 = 0
	local v13 = 0
	local v14 = 0

	for j, item2 in ipairs(a1) do
		local width2 = font:getWidth(v1[j])

		if item2.kind == "radio" then
			v10 = math.max(v10, a2 + width2 + v4 - (v8 + 4))

			for k, option in ipairs(item2.options or {}) do
				v13 = math.max(v13, font:getWidth(tostring(option.label or "")))
			end
		elseif item2.kind == "slider" then
			v11 = math.max(v11, a2 + width2 + v3 + width + 6 - v6)
		elseif item2.kind == "link" then
			v12 = math.max(v12, a2 + width2 + v3 - v9)
			v14 = math.max(v14, font:getWidth(tostring(item2.valueLabel or "")))
		end
	end

	local function fn122(a4, a5)
		return math.max(0, math.min(math.ceil(a4), math.floor(a5)))
	end

	local v15 = fn122(v10, math.min(30, 112 - v5 * 2 - 2 - v13))
	local v16 = fn122(v11, 30)
	local v17 = fn122(v12, math.min(20, 96 - v14))
	local v18 = {
		lang = language,
		center = v7,
		rows = {},
		radioLeft = v8 + v15
	}

	v18.radioValueX = v18.radioLeft + 14
	v18.radioRightArrow = v8 + 126
	v18.radioValueW = v18.radioRightArrow - v18.radioValueX
	v18.barX = v6 + v16
	v18.barW = 100 - v16
	v18.pctRight = v18.barX - 6
	v18.checkX = v9 + 108
	v18.dropX = v9
	v18.linkX = v9 + v17
	v18.linkW = v9 + 120 - v18.linkX

	for i2, item3 in ipairs(a1) do
		local v19

		if item3.kind == "radio" then
			v19 = v18.radioLeft + 4
		elseif item3.kind == "slider" then
			v19 = v18.pctRight - width
		elseif item3.kind == "checkbox" then
			v19 = v18.checkX
		elseif item3.kind == "dropdown" then
			v19 = v18.dropX
		elseif item3.kind == "link" then
			v19 = v18.linkX
		elseif item3.kind == "binding" then
			v19 = v7 - 22
		end

		if v19 then
			local v20 = v19 - (item3.kind == "radio" and v4 or v3) - a2

			v18.rows[i2] = {
				limit = v20,
				label = TextFit.fit(v1[i2], v20, font, {
					maxLines = 2,
					lang = language
				})
			}
		end
	end

	settingsLayouts.map[joined] = v18
	settingsLayouts.n = settingsLayouts.n + 1

	return v18
end

local function fn102(a1, pauseOverlayState)
	local v1 = 26

	return #(a1 or {}) * v1
end

local function fn103(menuSettingsOverlayState, a1, a2)
	if not menuSettingsOverlayState or not a1 or a1 == 0 then
		return false
	end

	if menuSettingsOverlayState.langDropdownOpen == true then
		local langDropdownMaxScroll = menuSettingsOverlayState._langDropdownMaxScroll or 0

		menuSettingsOverlayState.langDropdownScroll = math.max(0, math.min(langDropdownMaxScroll, (menuSettingsOverlayState.langDropdownScroll or 0) + (a1 > 0 and -1 or 1)))

		return true
	end

	local settingsScrollMax = menuSettingsOverlayState.settingsScrollMax or 0

	if settingsScrollMax <= 0 then
		return true
	end

	require("src.ui.widgets").smooth_scroll.shift(menuSettingsOverlayState, "settingsScrollY", -a1 * (a2 or 24), settingsScrollMax)

	return true
end

function __slotSettingsArrowKey(a1)
	local v1 = a1 == "up" and 1 or a1 == "down" and -1 or a1 == "pageup" and 4 or a1 == "pagedown" and -4

	if not v1 then
		return false
	end

	local menuSettingsOverlayState = ui and ui.menuSettingsOverlayState

	if phase ~= "menu" or not menuSettingsOverlayState or menuSettingsOverlayState.open ~= true then
		menuSettingsOverlayState = ui and ui.pauseOverlayState

		if not menuSettingsOverlayState or menuSettingsOverlayState.active ~= true or menuSettingsOverlayState.settingsMode ~= true then
			return false
		end
	end

	for i = 1, math.abs(v1) do
		fn103(menuSettingsOverlayState, v1 > 0 and 1 or -1, 24)
	end

	return true
end

function __slotSettingsUpdateScroll(a1, a2)
	if not a1 then
		return
	end

	require("src.ui.widgets").smooth_scroll.update(a1, "settingsScrollY", a2, a1.settingsScrollMax or 0)
end

local function fn104(a1, a2, a3, a4, a5, vx, vy)
	local v1 = getSettingsScrollbarGeometry(a2, a3, a4, a5, a1)

	if not v1 then
		return false
	end

	if (a1.settingsScrollMax or 0) <= 0 then
		return false
	end

	local v2 = 5

	if not (vx >= v1.trackX - v2 and vx <= v1.trackX + v1.trackW + v2 and vy >= v1.trackY and vy <= v1.trackY + v1.trackH) then
		return false
	end

	local v3 = vx >= v1.thumbX - v2 and vx <= v1.thumbX + v1.thumbW + v2 and vy >= v1.thumbY and vy <= v1.thumbY + v1.thumbH
	local v4 = v3 and vy - v1.thumbY or v1.thumbH * 0.5

	require("src.ui.widgets").smooth_scroll.stop(a1, "settingsScrollY")

	a1.draggingSettingsScrollbar = {
		grabY = v4
	}

	if not v3 then
		local settingsScrollMax = a1.settingsScrollMax or 0
		local thumbH = math.max(1, v1.trackH - v1.thumbH)
		local v5 = (vy - v4 - v1.trackY) / thumbH
		local v6 = math.max(0, math.min(1, v5))

		require("src.ui.widgets").smooth_scroll.snap(a1, "settingsScrollY", v6 * settingsScrollMax, settingsScrollMax)
	end

	return true
end

function updateSettingsDrag(a1, a2)
	if a1 and a1.draggingSettingsScrollbar then
		if not love.mouse.isDown(1) then
			a1.draggingSettingsScrollbar = nil

			return
		end

		if not a2 then
			return
		end

		local draggingSettingsScrollbar = a1.draggingSettingsScrollbar
		local v1 = a2.content.x
		local v2 = a2.content.y
		local v3 = a2.content.w
		local v4 = a2.content.h
		local v5 = getSettingsScrollbarGeometry(v1, v2, v3, v4, a1)

		if not v5 then
			a1.draggingSettingsScrollbar = nil

			return
		end

		local mouseX, mouseY = love.mouse.getPosition()
		local vx, vy = toVirtual(mouseX, mouseY)
		local settingsScrollMax = a1.settingsScrollMax or 0
		local thumbH = math.max(1, v5.trackH - v5.thumbH)
		local v6 = (vy - (draggingSettingsScrollbar.grabY or v5.thumbH * 0.5) - v5.trackY) / thumbH
		local v7 = math.max(0, math.min(1, v6))

		require("src.ui.widgets").smooth_scroll.snap(a1, "settingsScrollY", v7 * settingsScrollMax, settingsScrollMax)

		return
	end

	if not a1 or not a1.draggingSlider then
		return
	end

	if not love.mouse.isDown(1) then
		a1.draggingSlider = nil

		return
	end

	local draggingSlider = a1.draggingSlider
	local valType = type(draggingSlider) == "table" and draggingSlider.item or draggingSlider

	if type(valType) ~= "table" then
		a1.draggingSlider = nil

		return
	end

	local valType2 = type(draggingSlider) == "table" and draggingSlider.grabDx or 0

	if not a2 then
		return
	end

	local v8 = a2.content.x
	local v9 = a2.content.y
	local v10 = a2.content.w
	local v11 = a2.content.h
	local mouseX2, mouseY2 = love.mouse.getPosition()
	local vx2, vy2 = toVirtual(mouseX2, mouseY2)
	local v12 = fn98(ui and a1 == ui.pauseOverlayState and "pause" or nil)
	local v13 = 26
	local settingsScrollY = a1.settingsScrollY or 0
	local total2 = 0
	local key = valType.key or type(draggingSlider) == "table" and draggingSlider.key or nil

	for i, item in ipairs(v12) do
		if key and item.key == key then
			local v14 = v9 + total2 - settingsScrollY
			local valType3 = type(draggingSlider) == "table" and draggingSlider.barW or 100
			local valType4 = type(draggingSlider) == "table" and draggingSlider.handleW or 8
			local valType5 = type(draggingSlider) == "table" and draggingSlider.barX or v8 + v10 - valType3 - 10
			local v15 = math.floor(valType5 + 0.5)
			local v16 = (vx2 - (valType2 or 0) - (v15 + valType4 / 2)) / math.max(1, valType3 - valType4)
			local v17 = math.max(0, math.min(1, v16))

			valType.set(v17)

			break
		end

		total2 = total2 + v13
	end
end

function updateMenuSettingsOverlay(a1)
	local v1 = ensureMenuSettingsOverlayState()
	local pauseOverlay = ui and ui.pauseOverlay

	if not v1 or not pauseOverlay then
		return
	end

	local hiddenY = pauseOverlay.hiddenY or -(ui and ui.virtual and ui.virtual.H or 128)
	local visibleY = pauseOverlay.visibleY or 0
	local open = v1.open and visibleY or hiddenY
	local v2 = pauseOverlay.spring and pauseOverlay.spring.k or 90
	local damping = pauseOverlay.spring and pauseOverlay.spring.damping or 12
	local maxVel = pauseOverlay.spring and pauseOverlay.spring.maxVel or 2000
	local v3 = v1.y or hiddenY
	local v4 = v1.v or 0
	local v5 = v4 + ((open - v3) * v2 - damping * v4) * (a1 or 0)

	if maxVel and maxVel > 0 then
		if maxVel < v5 then
			v5 = maxVel
		elseif v5 < -maxVel then
			v5 = -maxVel
		end
	end

	local v6 = v3 + v5 * (a1 or 0)
	local snapEps = pauseOverlay and pauseOverlay.snapEps or 0.5

	if math.abs(v5) < 0.02 and snapEps > math.abs(open - v6) then
		v6 = open
		v5 = 0
	end

	v1.y = v6
	v1.v = v5

	if v1.open then
		v1.paperT = (v1.paperT or 0) + (a1 or 0)
	end

	local ui2 = loadedAssets and loadedAssets.ui
	local v7 = fn100(v1, pauseOverlay, ui2)

	if not v7 or v1.open ~= true then
		require("src.ui.widgets").smooth_scroll.stop(v1, "settingsScrollY")

		v1.settingsScrollMax = 0

		if v1.settingsScrollY < 0 then
			v1.settingsScrollY = 0
		end
	else
		local v8, v9, weight, v10 = fn101(v7.content.x, v7.content.y, v7.content.w, v7.content.h)

		updateSettingsDrag(v1, {
			content = {
				x = v8,
				y = v9,
				w = weight,
				h = v10
			}
		})

		local v11 = fn98()
		local v12 = fn102(v11, v1)

		v1.settingsScrollMax = math.max(0, v12 - v10)

		if v1.settingsScrollY < 0 then
			v1.settingsScrollY = 0
		end

		if v1.settingsScrollY > v1.settingsScrollMax then
			v1.settingsScrollY = v1.settingsScrollMax
		end

		__slotSettingsUpdateScroll(v1, a1)
	end

	v1.buttonRopeDrop = v1.buttonRopeDrop or {}
	v1.menuButtonsHovered = v1.menuButtonsHovered or {
		back = false,
		option = false
	}

	local back = v1.menuButtonsHovered.back
	local option = v1.menuButtonsHovered.option

	v1.menuButtonsHovered.back = false
	v1.menuButtonsHovered.option = false

	local ui3 = loadedAssets and loadedAssets.ui
	local buttonRopes = pauseOverlay.buttonRopes or {}
	local positions = buttonRopes.positions or {}
	local list = {}
	local offsetX = math.floor((buttonRopes.offsetX or 0) + 0.5)

	for i, position in ipairs(positions) do
		local v13 = math.floor((position.x or 0) + offsetX + 0.5)

		table.insert(list, {
			idx = i,
			x = v13
		})
	end

	table.sort(list, function(a, b)
		return a.x < b.x
	end)

	local idx = list[1] and list[1].idx or nil
	local idx2 = list[2] and list[2].idx or nil
	local v14 = idx and positions[idx] or nil
	local v15 = idx2 and positions[idx2] or nil

	if not ui3 or not v14 or not v15 or v1.open ~= true then
		for j = 1, #positions do
			local buttonRopeDrop = v1.buttonRopeDrop[j] or 0
			local v16 = math.min(1, (a1 or 0) * 18)

			v1.buttonRopeDrop[j] = buttonRopeDrop + (0 - buttonRopeDrop) * v16
		end
	else
		local mouseX, mouseY = love.mouse.getPosition()
		local vx, vy = toVirtual(mouseX, mouseY)
		local offsetX2 = math.floor((buttonRopes.offsetX or 0) + 0.5)
		local offsetY = math.floor((buttonRopes.offsetY or 0) + 0.5)
		local playButtonDark = pauseOverlay.playButtonDark or {
			offsetY = 20,
			scale = 1,
			offsetX = 22,
			hoverDropPx = 6
		}
		local optionButtonDark = pauseOverlay.optionButtonDark or {
			offsetY = 20,
			scale = 1,
			offsetX = 22,
			hoverDropPx = 6
		}

		local function fn122(a2, a3, scale, a4)
			if not a4 then
				return a2
			end

			local v19 = a3 and a3:getWidth() or 0

			return math.floor(a2 - v19 * (scale or 1) * 0.5 + 0.5)
		end

		local function fn123(a2, a3, a4, a5, a6)
			local v19 = math.floor((a3.x or 0) + offsetX2 + 0.5)
			local v20 = math.floor((a3.y or 0) + offsetY + (v1.y or 0) + 0.5)
			local v21 = math.floor(v19 + (a4.offsetX or 0) + 0.5)
			local v22 = math.floor(v20 + (a4.offsetY or 0) + 0.5)
			local scale = a4.scale or 1
			local v23 = fn122(v21, a5, scale, a4.alignCenterX)

			if require("src.ui.widgets").rope_button.hit(a5, a6, vx, vy, v23, v22, scale, a4.hoverDropPx, buttonRopes.motion) then
				v1.menuButtonsHovered[a2] = true

				return true
			end

			return false
		end

		local pauseBackButtonDark = ui3.pauseBackButtonDark or ui3.pauseBackButton
		local pauseBackButtonDarkData = ui3.pauseBackButtonDarkData or ui3.pauseBackButtonData
		local optionButton = ui3.optionButton
		local optionButtonData = ui3.optionButtonData
		local v17 = fn123("back", v14, playButtonDark, pauseBackButtonDark, pauseBackButtonDarkData)
		local v18 = fn123("option", v15, optionButtonDark, optionButton, optionButtonData)

		if v17 and not back or v18 and not option then
			playButtonHoverSound()
		end

		local function fn124(idx3, a2, a3)
			local hoverDropPx = a2 and (a3.hoverDropPx or 6) or 0
			local buttonRopeDrop2 = v1.buttonRopeDrop[idx3] or 0
			local v19 = 18
			local v20 = math.min(1, (a1 or 0) * v19)

			v1.buttonRopeDrop[idx3] = buttonRopeDrop2 + (hoverDropPx - buttonRopeDrop2) * v20
		end

		fn124(idx, v17, playButtonDark)
		fn124(idx2, v18, optionButtonDark)
	end
end

local function fn105(a1, a2, a3, a4, a5)
	local v1 = getSettingsScrollbarGeometry(a1, a2, a3, a4, a5)

	if not v1 then
		return
	end

	love.graphics.setColor(0.19607843137254902, 0.16862745098039217, 0.2196078431372549, 0.4)
	love.graphics.rectangle("fill", v1.trackX, v1.trackY, v1.trackW, v1.trackH)
	love.graphics.setColor(0.7215686274509804, 0.6784313725490196, 0.5137254901960784, 0.95)
	love.graphics.rectangle("fill", v1.thumbX + 1, v1.thumbY, v1.thumbW - 2, v1.thumbH)
	love.graphics.rectangle("fill", v1.thumbX, v1.thumbY + 1, v1.thumbW, v1.thumbH - 2)
	love.graphics.setColor(0.22745098039215686, 0.19215686274509805, 0.25882352941176473, 0.98)
	love.graphics.rectangle("fill", v1.thumbX + 1, v1.thumbY, v1.thumbW - 2, 1)
	love.graphics.rectangle("fill", v1.thumbX + 1, v1.thumbY + v1.thumbH - 1, v1.thumbW - 2, 1)
	love.graphics.rectangle("fill", v1.thumbX, v1.thumbY + 1, 1, v1.thumbH - 2)
	love.graphics.rectangle("fill", v1.thumbX + v1.thumbW - 1, v1.thumbY + 1, 1, v1.thumbH - 2)

	if v1.thumbH >= 14 then
		local thumbW = math.max(3, v1.thumbW - 4)
		local thumbX = math.floor(v1.thumbX + (v1.thumbW - thumbW) * 0.5 + 0.5)
		local thumbH = math.floor(v1.thumbY + v1.thumbH * 0.5 - 2 + 0.5)

		love.graphics.setColor(0.3568627450980392, 0.2901960784313726, 0.37254901960784315, 0.95)
		love.graphics.rectangle("fill", thumbX, thumbH, thumbW, 1)
		love.graphics.rectangle("fill", thumbX, thumbH + 4, thumbW, 1)
	end
end

local function fn106(fontLang, font)
	fontLang = tostring(fontLang or "")

	if fontLang == "" then
		return font
	end

	if fontLang == (_G.currentGameLang or "ko") and not require("src.data.font_resolver").isChinese(fontLang) then
		return font
	end

	local settingsLanguageOptionFonts = M.settingsLanguageOptionFonts[fontLang]

	if settingsLanguageOptionFonts ~= nil then
		return settingsLanguageOptionFonts or font
	end

	local v1

	if require("src.data.font_resolver").isChinese(fontLang) then
		v1 = "src/data/font/Chinese/arkpixel10.ttf"
	else
		local okFontResolver, FontResolver = pcall(require, "src.data.font_resolver")

		if not okFontResolver or not FontResolver or not FontResolver.resolve then
			M.settingsLanguageOptionFonts[fontLang] = false

			return font
		end

		v1 = FontResolver.resolve("src/data/font/Galmuri9W.fnt", fontLang)
	end

	if type(v1) ~= "string" or v1 == "" or not love.filesystem.getInfo(v1) then
		M.settingsLanguageOptionFonts[fontLang] = false

		return font
	end

	local v2
	local v3
	local v4 = v1:lower()

	if v4:match("%.ttf$") or v4:match("%.otf$") then
		v2, v3 = pcall(love.graphics.newFont, v1, 10, "normal")
	else
		v2, v3 = pcall(love.graphics.newFont, v1)
	end

	if v2 and v3 then
		v3:setFilter("nearest", "nearest")
		require("src.data.font_resolver").attachFallbacks(v3, v1)

		M.settingsLanguageOptionFonts[fontLang] = v3

		return v3
	end

	M.settingsLanguageOptionFonts[fontLang] = false

	return font
end

local function fn107(a1, a2, a3, a4, settingsScrollY, a5, a6)
	local v1 = a3
	local v2 = a6 ~= nil

	if v2 then
		a3 = math.max(1, a3 - 20)
	end

	love.graphics.stencil(function()
		love.graphics.rectangle("fill", a1, a2, a3, a4)
	end, "replace", 1)
	love.graphics.setStencilTest("greater", 0)
	love.graphics.setLineWidth(1)

	local v3 = 26
	local total2 = 0
	local prevFont = love.graphics.getFont()
	local font = ui and ui.font or prevFont

	if font then
		love.graphics.setFont(font)
	end

	local getHeight = font and font.getHeight and font:getHeight() or 12
	local TextFit = require("src.ui.widgets").text_fit
	local v4 = __slotSettingsLayout(a5, a1, a3)

	local function fn122(formatted3, a7, a8)
		love.graphics.setColor(0, 0, 0, 0.92)
		love.graphics.print(formatted3, a7, a8)
	end

	local function fn123(a7, fontLang2, a8, a9)
		local prevFont2 = love.graphics.getFont()
		local v39 = fn106(fontLang2, font)

		if v39 then
			love.graphics.setFont(v39)
		end

		love.graphics.setColor(0, 0, 0, 0.92)
		love.graphics.print(a7, a8, a9)

		if prevFont2 then
			love.graphics.setFont(prevFont2)
		end
	end

	local function fn124(fontLang2)
		local v39 = fn106(fontLang2, font)

		return v39 and v39.getHeight and v39:getHeight() or getHeight
	end

	local function fn125(a7, a8, a9, a10)
		love.graphics.setColor(0.7333333333333333, 0.7176470588235294, 0.6, 1)
		love.graphics.rectangle("fill", a7 + 1, a8, a9 - 2, a10)
		love.graphics.rectangle("fill", a7, a8 + 1, a9, a10 - 2)
		love.graphics.setColor(0.24313725490196078, 0.20784313725490197, 0.27450980392156865, 1)
		love.graphics.rectangle("fill", a7 + 1, a8, a9 - 2, 1)
		love.graphics.rectangle("fill", a7 + 1, a8 + a10 - 1, a9 - 2, 1)
		love.graphics.rectangle("fill", a7, a8 + 1, 1, a10 - 2)
		love.graphics.rectangle("fill", a7 + a9 - 1, a8 + 1, 1, a10 - 2)
	end

	local function fn126(barX2, a7, barW2, a8, a9)
		a9 = math.max(0, math.min(1, a9 or 0))

		local v39 = 8
		local v40 = math.floor(barX2 + a9 * (barW2 - v39) + 0.5)
		local v41 = 2
		local v42 = a7 + a8 / 2 - v41 / 2

		love.graphics.setColor(0.6352941176470588, 0.6196078431372549, 0.5215686274509804, 1)
		love.graphics.rectangle("fill", barX2, v42, barW2, v41)

		local v43 = v39
		local v44 = a8 + 4
		local v45 = v40
		local v46 = a7 - 2

		love.graphics.setColor(0.9333333333333333, 0.9137254901960784, 0.7647058823529411, 1)
		love.graphics.rectangle("fill", v45 + 1, v46, v43 - 2, v44)
		love.graphics.rectangle("fill", v45, v46 + 1, v43, v44 - 2)
		love.graphics.setColor(0.24313725490196078, 0.20784313725490197, 0.27450980392156865, 1)
		love.graphics.rectangle("fill", v45 + 1, v46, v43 - 2, 1)
		love.graphics.rectangle("fill", v45 + 1, v46 + v44 - 1, v43 - 2, 1)
		love.graphics.rectangle("fill", v45, v46 + 1, 1, v44 - 2)
		love.graphics.rectangle("fill", v45 + v43 - 1, v46 + 1, 1, v44 - 2)
	end

	local function fn127(a7, a8, a9, a10)
		local v39 = math.min(12, v3 - 8)

		if v39 < 6 then
			v39 = 6
		end

		local v40 = a8 + math.floor((getHeight - v39) * 0.5 + 0.5) + 1

		fn125(a7, v40, v39, v39)

		if a10 then
			local v41 = 3
			local v42 = math.max(2, v39 - v41 * 2)

			love.graphics.setColor(0.24313725490196078, 0.20784313725490197, 0.27450980392156865, 1)
			love.graphics.rectangle("fill", a7 + v41, v40 + v41, v42, v42)
		end

		fn122(tostring(a9 or ""), a7 + v39 + 6, a8)
	end

	local function fn128(linkX3, a7, linkW3, a8, label4, fontLang2, formatted3)
		love.graphics.setColor(0.9333333333333333, 0.9137254901960784, 0.7647058823529411, 1)
		love.graphics.rectangle("fill", linkX3 + 1, a7, linkW3 - 2, a8)
		love.graphics.rectangle("fill", linkX3, a7 + 1, linkW3, a8 - 2)
		love.graphics.setColor(0.24313725490196078, 0.20784313725490197, 0.27450980392156865, 1)
		love.graphics.rectangle("fill", linkX3 + 1, a7, linkW3 - 2, 1)
		love.graphics.rectangle("fill", linkX3 + 1, a7 + a8 - 1, linkW3 - 2, 1)
		love.graphics.rectangle("fill", linkX3, a7 + 1, 1, a8 - 2)
		love.graphics.rectangle("fill", linkX3 + linkW3 - 1, a7 + 1, 1, a8 - 2)

		local v39 = fontLang2 and fn106(fontLang2, font) or font
		local v40 = TextFit.fit(label4, linkW3 - 22, v39, {
			lang = fontLang2 or v4.lang
		})

		love.graphics.setColor(0, 0, 0, 0.92)
		TextFit.draw(v40, linkX3 + 8, a7, linkW3 - 22, a8, {
			dy = -1,
			scrollInset = 4,
			key = "settings_box:" .. tostring(label4)
		})

		local v41 = a7 + math.floor((a8 - getHeight) * 0.5 + 0.5)

		if formatted3 then
			fn122(formatted3, linkX3 + linkW3 - 12, v41 - 1)
		else
			fn122("v", linkX3 + linkW3 - 12, v41 - 2)
		end
	end

	for i, item in ipairs(a5) do
		local v5 = math.floor(a2 + total2 - settingsScrollY + 0.5)
		local label = item.label

		if type(label) == "function" then
			label = label()
		end

		local formatted = tostring(label or "")
		local rows = v4.rows[i]

		if a2 <= v5 + v3 and v5 <= a2 + a4 then
			local v6 = v5
			local v7 = v6 + math.floor((v3 - getHeight) * 0.5 + 0.5)

			if Controller and Controller.drawSettingsRowFocus then
				Controller.drawSettingsRowFocus(item, a1, v6, a3, v3, a2, a4)

				if font then
					love.graphics.setFont(font)
				end
			end

			if item.kind ~= "button" then
				if rows then
					love.graphics.setColor(0, 0, 0, 0.92)
					TextFit.draw(rows.label, a1, v6, rows.limit, v3, {
						key = "settings_label:" .. formatted
					})
				else
					fn122(formatted, a1, v7)
				end
			end

			local v8 = 10
			local v9 = 100
			local v10 = math.floor(a1 + a3 - v9 - v8 + 0.5)
			local v11 = (v10 - 36 + (v10 + v9)) * 0.5
			local v12 = 140
			local v13 = math.floor(v11 - v12 * 0.5 + 0.5) + 6

			if item.kind == "radio" and item.options then
				local v14

				if item.get then
					v14 = item.get()
				end

				local label2 = item.options[1] and item.options[1].label or ""

				for j, option in ipairs(item.options) do
					if option.value == v14 then
						label2 = option.label
					end
				end

				local v15 = v7 - 1
				local radioLeft = v4.radioLeft
				local radioValueX = v4.radioValueX
				local radioValueW = v4.radioValueW
				local radioRightArrow = v4.radioRightArrow

				fn122("<", radioLeft + 4, v15)
				love.graphics.setColor(0, 0, 0, 0.92)
				TextFit.draw(TextFit.fit(tostring(label2), radioValueW - 2, font, {
					lang = v4.lang
				}), radioValueX + 1, v6, radioValueW - 2, v3, {
					align = "center",
					scrollInset = 3,
					key = "settings_value:" .. tostring(label2)
				})
				fn122(">", radioRightArrow + 4, v15)
			elseif item.kind == "checkbox" then
				local v16 = math.min(12, v3 - 8)

				if v16 < 6 then
					v16 = 6
				end

				local v17 = 120
				local v18 = math.floor(v11 - v17 * 0.5 + 0.5) + v17 - v16

				fn127(v18, v7, "", item.get and item.get() == true)
			elseif item.kind == "slider" then
				local v19 = item.get and item.get() or 0
				local barW = v4.barW
				local v20 = 10
				local barX = v4.barX
				local v21 = v6 + math.floor((v3 - v20) * 0.5 + 0.5)

				fn126(barX, v21, barW, v20, v19)

				if not item.hidePercent then
					local formatted2 = string.format("%d%%", math.floor((v19 or 0) * 100 + 0.5))

					fn122(formatted2, v4.pctRight - font:getWidth(formatted2), v7)
				end
			elseif item.kind == "dropdown" and item.options then
				local v22 = item.get and item.get() or "ko"
				local value = item.options[1] and (item.options[1].fontLang or item.options[1].value) or nil
				local label3 = item.options[1] and item.options[1].label or "한국어"

				for k, option2 in ipairs(item.options) do
					if option2.value == v22 then
						label3 = option2.label
						value = option2.fontLang or option2.value
					end
				end

				local linkW = 120
				local v23 = v3 - 8
				local linkX = math.floor(v11 - linkW * 0.5 + 0.5)
				local v24 = v6 + 4

				fn128(linkX, v24, linkW, v23, label3, value)
			elseif item.kind == "button" then
				local v25 = math.min(a3 - 4, 170)
				local v26 = v3 - 8
				local v27 = math.floor(a1 + (a3 - v25) * 0.5 + 0.5)
				local v28 = v6 + 4

				if item.disabled then
					love.graphics.setColor(0.6784313725490196, 0.6627450980392157, 0.5686274509803921, 0.85)
					love.graphics.rectangle("fill", v27 + 1, v28, v25 - 2, v26)
					love.graphics.rectangle("fill", v27, v28 + 1, v25, v26 - 2)
					love.graphics.setColor(0.47843137254901963, 0.4549019607843137, 0.40784313725490196, 0.95)
					love.graphics.rectangle("fill", v27 + 1, v28, v25 - 2, 1)
					love.graphics.rectangle("fill", v27 + 1, v28 + v26 - 1, v25 - 2, 1)
					love.graphics.rectangle("fill", v27, v28 + 1, 1, v26 - 2)
					love.graphics.rectangle("fill", v27 + v25 - 1, v28 + 1, 1, v26 - 2)
				else
					fn125(v27, v28, v25, v26)
				end

				if item.disabled then
					love.graphics.setColor(0.33725490196078434, 0.3215686274509804, 0.2980392156862745, 0.78)
				elseif item.tone == "normal" then
					love.graphics.setColor(0.24313725490196078, 0.20784313725490197, 0.27450980392156865, 1)
				else
					love.graphics.setColor(0.6392156862745098, 0.22745098039215686, 0.22745098039215686, 1)
				end

				TextFit.draw(TextFit.fit(formatted, v25 - 8, font, {
					lang = v4.lang
				}), v27 + 4, v28, v25 - 8, v26, {
					dy = -1,
					align = "center",
					key = "settings_button:" .. formatted
				})
			elseif item.kind == "link" then
				local linkW2 = v4.linkW
				local v29 = v3 - 8
				local linkX2 = v4.linkX
				local v30 = v6 + 4

				fn128(linkX2, v30, linkW2, v29, tostring(item.valueLabel or ""), nil, ">")
			elseif item.kind == "binding" and Controller and Controller.drawBindingValue then
				Controller.drawBindingValue(item, v11, v6 + v3 * 0.5, font, a1 + (rows and rows.label.width or font:getWidth(formatted)))

				if font then
					love.graphics.setFont(font)
				end
			end
		end

		total2 = total2 + v3
	end

	love.graphics.setStencilTest()

	if a6 and a6.langDropdownOpen then
		local total3 = 0

		for i2, item2 in ipairs(a5) do
			if item2.kind == "dropdown" and item2.options then
				local v31 = math.floor(a2 + total3 - settingsScrollY + 0.5)

				if a2 <= v31 + v3 and v31 <= a2 + a4 then
					local v32 = __slotSettingsDropdownGeometry(a1, a3, v31, #item2.options, a6)
					local boxW = v32.boxW
					local boxX = v32.boxX
					local listTop = v32.listTop

					for i3 = v32.first + 1, v32.first + v32.visible do
						local options = item2.options[i3]
						local v33 = listTop + (i3 - v32.first - 1) * v3

						love.graphics.setColor(0.9333333333333333, 0.9137254901960784, 0.7647058823529411, 1)
						love.graphics.rectangle("fill", boxX + 1, v33, boxW - 2, v3)
						love.graphics.rectangle("fill", boxX, v33 + 1, boxW, v3 - 2)

						if Controller and Controller.drawSettingsOptionFocus then
							Controller.drawSettingsOptionFocus(boxX, v33, boxW, v3)
						end

						love.graphics.setColor(0.24313725490196078, 0.20784313725490197, 0.27450980392156865, 1)
						love.graphics.rectangle("fill", boxX + 1, v33, boxW - 2, 1)
						love.graphics.rectangle("fill", boxX + 1, v33 + v3 - 1, boxW - 2, 1)
						love.graphics.rectangle("fill", boxX, v33 + 1, 1, v3 - 2)
						love.graphics.rectangle("fill", boxX + boxW - 1, v33 + 1, 1, v3 - 2)

						local fontLang = options.fontLang or options.value
						local v34 = fn106(fontLang, font)

						love.graphics.setColor(0, 0, 0, 0.92)
						TextFit.draw(TextFit.fit(options.label, boxW - 18, v34, {
							lang = fontLang
						}), boxX + 8, v33, boxW - 18, v3, {
							dy = -1,
							key = "settings_lang:" .. tostring(options.value)
						})
					end

					love.graphics.setColor(0.24313725490196078, 0.20784313725490197, 0.27450980392156865, 1)

					local listH = v32.listH

					love.graphics.rectangle("fill", boxX, listTop, 1, listH)
					love.graphics.rectangle("fill", boxX + boxW - 1, listTop, 1, listH)

					if v32.maxScroll > 0 then
						local v35 = boxX + boxW - 6
						local v36 = listTop + 3
						local v37 = listH - 6

						love.graphics.setColor(0.8392156862745098, 0.8117647058823529, 0.6666666666666666, 1)
						love.graphics.rectangle("fill", v35, v36, 3, v37)

						local options2 = math.max(8, math.floor(v37 * v32.visible / #item2.options + 0.5))
						local v38 = v36 + math.floor((v37 - options2) * v32.first / v32.maxScroll + 0.5)

						love.graphics.setColor(0.24313725490196078, 0.20784313725490197, 0.27450980392156865, 1)
						love.graphics.rectangle("fill", v35, v38, 3, options2)
					end
				end
			end

			total3 = total3 + v3
		end
	end

	if prevFont then
		love.graphics.setFont(prevFont)
	end

	if v2 then
		fn105(a1, a2, v1, a4, a6)
	end
end

local function fn108(vx, vy, a1, a2, a3, a4, settingsScrollY, a5, a6)
	local v1 = a3

	if a6 then
		a3 = math.max(1, a3 - 20)
	end

	local v2 = 26
	local total2 = 0

	if a6 and a6.langDropdownOpen == true then
		for i, item in ipairs(a5) do
			if item.kind == "dropdown" and item.options then
				local v3 = __slotSettingsDropdownGeometry(a1, a3, a2 + (i - 1) * v2 - settingsScrollY, #item.options, a6)

				if vx >= v3.boxX and vx <= v3.boxX + v3.boxW and vy >= v3.listTop and vy < v3.listTop + v3.listH then
					if v3.maxScroll > 0 and vx >= v3.boxX + v3.boxW - 8 then
						return true
					end

					local optH = item.options[v3.first + math.floor((vy - v3.listTop) / v3.optH) + 1]

					if optH then
						if item.set then
							item.set(optH.value)
						end

						a6.langDropdownOpen = false

						playButtonClickSound()

						return true
					end
				end

				break
			end
		end

		a6.langDropdownOpen = false

		playButtonClickSound()

		return true
	end

	if vx < a1 or vx > a1 + v1 or vy < a2 or vy > a2 + (a4 or 0) then
		return false
	end

	local function fn122(a7, a8)
		local v47 = vy - a2 + settingsScrollY

		return a7 <= v47 and v47 < a7 + a8
	end

	local v4 = __slotSettingsLayout(a5, a1, a3)

	for j, item2 in ipairs(a5) do
		if fn122(total2, v2) then
			local v5 = 10
			local v6 = 100
			local v7 = math.floor(a1 + a3 - v6 - v5 + 0.5)
			local v8 = (v7 - 36 + (v7 + v6)) * 0.5
			local v9 = 140
			local v10 = math.floor(v8 - v9 * 0.5 + 0.5) + 6

			if item2.kind == "radio" and item2.options and item2.set then
				local v11

				if item2.get then
					v11 = item2.get()
				end

				local v12 = 1

				for k, option in ipairs(item2.options) do
					if option.value == v11 then
						v12 = k

						break
					end
				end

				local v13 = a2 + total2 - settingsScrollY
				local v14 = 14
				local radioValueW = v4.radioValueW
				local radioLeft = v4.radioLeft
				local radioValueX = v4.radioValueX
				local radioRightArrow = v4.radioRightArrow

				local function fn123(a7)
					local options = #item2.options

					if options <= 0 then
						return
					end

					while a7 < 1 do
						a7 = a7 + options
					end

					while options < a7 do
						a7 = a7 - options
					end

					item2.set(item2.options[a7].value)
				end

				if v13 <= vy and vy <= v13 + v2 and radioLeft <= vx and vx <= radioLeft + v14 then
					fn123(v12 - 1)
					playButtonClickSound()

					return true
				end

				if v13 <= vy and vy <= v13 + v2 and radioRightArrow <= vx and vx <= radioRightArrow + v14 then
					fn123(v12 + 1)
					playButtonClickSound()

					return true
				end

				if v13 <= vy and vy <= v13 + v2 and radioValueX <= vx and vx <= radioValueX + radioValueW then
					fn123(v12 + 1)
					playButtonClickSound()

					return true
				end
			elseif item2.kind == "checkbox" and item2.set then
				local v15 = a2 + total2 - settingsScrollY
				local v16 = math.min(12, v2 - 8)

				if v16 < 6 then
					v16 = 6
				end

				local v17 = math.max(v16 + 24, 48)
				local v18 = 120
				local v19 = math.floor(v8 - v18 * 0.5 + 0.5) + v18 - v16
				local v20 = math.floor(v19 + v16 * 0.5 - v17 * 0.5 + 0.5)
				local v21 = math.floor(a1 + a3 - 10 + 0.5)

				if v21 < v20 + v17 then
					v20 = v21 - v17
				end

				if v15 <= vy and vy <= v15 + v2 and v20 <= vx and vx <= v20 + v17 then
					item2.set(not item2.get or item2.get() ~= true)
					playButtonClickSound()

					return true
				end
			elseif item2.kind == "slider" and item2.set and item2.get then
				local v22 = a2 + total2 - settingsScrollY
				local barW = v4.barW
				local v23 = 8
				local v24 = 10
				local barX = v4.barX
				local v25 = v22 + math.floor((v2 - v24) * 0.5 + 0.5)

				if barX <= vx and vx <= barX + barW and vy >= v25 - 6 and vy <= v25 + v24 + 6 then
					local v26 = item2.get() or 0
					local v27 = math.max(0, math.min(1, v26))
					local v28 = math.floor(barX + v27 * (barW - v23) + 0.5)
					local v29 = v25 - 6
					local v30 = v24 + 12
					local v31 = v28 + v23 / 2

					if v28 <= vx and vx <= v28 + v23 and v29 <= vy and vy <= v29 + v30 then
						local v32 = vx - v31

						a6.draggingSlider = {
							key = item2.key,
							item = item2,
							grabDx = v32,
							barX = barX,
							barW = barW,
							handleW = v23
						}

						playButtonClickSound()

						return true
					end

					local v33 = (vx - 0 - (barX + v23 / 2)) / math.max(1, barW - v23)
					local v34 = math.max(0, math.min(1, v33))

					item2.set(v34)

					a6.draggingSlider = {
						grabDx = 0,
						key = item2.key,
						item = item2,
						barX = barX,
						barW = barW,
						handleW = v23
					}

					playButtonClickSound()

					return true
				end
			elseif item2.kind == "dropdown" and item2.options and item2.set then
				local v35 = a2 + total2 - settingsScrollY
				local v36 = 120
				local v37 = math.floor(v8 - v36 * 0.5 + 0.5)
				local v38 = v35 + 4
				local v39 = v2 - 8

				if v37 <= vx and vx <= v37 + v36 and v38 <= vy and vy <= v38 + v39 then
					a6.langDropdownOpen = a6.langDropdownOpen ~= true

					if a6.langDropdownOpen then
						require("src.ui.widgets").smooth_scroll.stop(a6, "settingsScrollY")

						local settingsScrollMax = math.min(a6.settingsScrollMax or 0, total2)

						if settingsScrollMax > (a6.settingsScrollY or 0) then
							a6.settingsScrollY = settingsScrollMax
							v35 = a2 + total2 - settingsScrollMax
						end

						local v40 = item2.get and item2.get()
						local v41 = 1

						for i2, option2 in ipairs(item2.options) do
							if option2.value == v40 then
								v41 = i2
							end
						end

						a6.langDropdownScroll = v41 - 3

						__slotSettingsDropdownGeometry(a1, a3, v35, #item2.options, a6)
					end

					playButtonClickSound()

					return true
				end
			elseif item2.kind == "button" and item2.set then
				local v42 = a2 + total2 - settingsScrollY
				local v43 = math.min(a3 - 4, 170)
				local v44 = v2 - 8
				local v45 = math.floor(a1 + (a3 - v43) * 0.5 + 0.5)
				local v46 = v42 + 4

				if v45 <= vx and vx <= v45 + v43 and v46 <= vy and vy <= v46 + v44 then
					if item2.disabled then
						return true
					end

					item2.set()
					playButtonClickSound()

					return true
				end
			elseif item2.kind == "link" and item2.set then
				playButtonClickSound()
				item2.set()

				return true
			elseif item2.kind == "binding" and item2.activate then
				if item2.activate() then
					playButtonClickSound()
				end

				return true
			end
		end

		total2 = total2 + v2
	end

	return false
end

function __slotSettingsOpenControlsPage(a1)
	if not a1 then
		return
	end

	a1.page = "controls"
	a1.settingsScrollY = 0

	require("src.ui.widgets").smooth_scroll.stop(a1, "settingsScrollY")

	a1.langDropdownOpen = false
	a1.draggingSlider = nil
	a1.draggingSettingsScrollbar = nil
end

function __slotSettingsLeaveControlsPage(a1)
	if not a1 then
		return
	end

	if Controller and Controller.leaveSettingsPage then
		Controller.leaveSettingsPage()
	end

	a1.page = nil
	a1.draggingSlider = nil
	a1.draggingSettingsScrollbar = nil

	require("src.ui.widgets").smooth_scroll.stop(a1, "settingsScrollY")

	a1._padFocusKey = "controls"

	local v1 = fn98(ui and a1 == ui.pauseOverlayState and "pause" or nil)

	for i, item in ipairs(v1) do
		if item.key == "controls" then
			a1.settingsScrollY = math.max(0, (i - 1) * 26 - 26)

			break
		end
	end

	playButtonClickSound()
end

function __slotPauseSettingsListRect(a1)
	local optionPaperBackground = ui and ui.pauseOverlay and ui.pauseOverlay.optionPaperBackground
	local optionPaperBackground2 = loadedAssets and loadedAssets.ui and loadedAssets.ui.optionPaperBackground

	if not optionPaperBackground or not optionPaperBackground2 or not a1 then
		return nil
	end

	local scale = optionPaperBackground.scale or 1
	local weight = math.floor(optionPaperBackground2:getWidth() * scale + 0.5)
	local v1 = math.floor((ui.virtual.W - weight) / 2)
	local offsetY = math.floor((optionPaperBackground.offsetY or 0) + 0.5)
	local settingsPaperT = a1.settingsPaperT or 0
	local v2 = -40

	if settingsPaperT >= 0.08 then
		local v3 = math.min(1, (settingsPaperT - 0.08) / 0.45)

		v2 = -40 * (1 - (1 - (1 - v3) * (1 - v3) * (1 - v3)))
	end

	local v4 = math.floor((a1.y or 0) + 0.5)
	local v5 = math.floor(optionPaperBackground2:getHeight() * scale + 0.5)
	local v6, v7, v8, v9 = fn99(v1, v4 + offsetY + v2, weight, v5, optionPaperBackground)

	return fn101(v6, v7, v8, v9)
end

function __slotPadSettingsView()
	if not ui then
		return nil
	end

	local ui2 = loadedAssets and loadedAssets.ui
	local pauseOverlay = ui.pauseOverlay

	if not ui2 or not pauseOverlay then
		return nil
	end

	local menuSettingsOverlayState
	local v1
	local v2
	local v3
	local v4
	local v5
	local v6

	if phase == "menu" then
		menuSettingsOverlayState = ui.menuSettingsOverlayState

		if not menuSettingsOverlayState or menuSettingsOverlayState.open ~= true then
			return nil
		end

		local v7 = fn100(menuSettingsOverlayState, pauseOverlay, ui2)

		if not v7 then
			return nil
		end

		v1, v2, v3, v4 = fn101(v7.content.x, v7.content.y, v7.content.w, v7.content.h)
		v5 = fn98()
		v6 = (menuSettingsOverlayState.paperT or 0) >= 0.55 and math.abs(menuSettingsOverlayState.v or 0) < 30
	else
		menuSettingsOverlayState = ui.pauseOverlayState

		if not menuSettingsOverlayState or not menuSettingsOverlayState.active or not menuSettingsOverlayState.settingsMode then
			return nil
		end

		v1, v2, v3, v4 = __slotPauseSettingsListRect(menuSettingsOverlayState)

		if not v1 then
			return nil
		end

		v5 = fn98("pause")
		v6 = (menuSettingsOverlayState.settingsPaperT or 0) >= 0.55 and math.abs(menuSettingsOverlayState.v or 0) < 30
	end

	return {
		hasScrollbar = true,
		rowH = 26,
		cx = v1,
		cy = v2,
		cw = v3,
		ch = v4,
		scrollY = menuSettingsOverlayState.settingsScrollY or 0,
		items = v5,
		st = menuSettingsOverlayState,
		settled = v6
	}
end

function __slotSettingsRowAnchor(unit, a1, a2, a3, a4, a5)
	local v1 = 26

	if a4 then
		a2 = math.max(1, a2 - 20)
	end

	local v2 = __slotSettingsLayout(a5 or {
		unit
	}, a1, a2)
	local center = v2.center
	local v3 = a3 + v1 * 0.5

	if not unit then
		return center, v3
	end

	if unit.kind == "slider" then
		local v4 = tonumber(unit.get and unit.get()) or 0
		local v5 = math.max(0, math.min(1, v4))

		return math.floor(v2.barX + v5 * (v2.barW - 8) + 0.5) + 4, v3
	elseif unit.kind == "checkbox" then
		return v2.checkX + 6, v3
	elseif unit.kind == "button" then
		return math.floor(a1 + a2 * 0.5 + 0.5), v3
	elseif unit.kind == "radio" then
		return math.floor(v2.radioValueX + v2.radioValueW * 0.5 + 0.5), v3
	elseif unit.kind == "link" then
		return math.floor(v2.linkX + v2.linkW * 0.5 + 0.5), v3
	end

	return math.floor(center + 0.5), v3
end

function menuSettingsOverlayMousepressed(vx, vy, a1)
	local menuSettingsOverlayState = ui and ui.menuSettingsOverlayState
	local pauseOverlay = ui and ui.pauseOverlay
	local ui2 = loadedAssets and loadedAssets.ui

	if not menuSettingsOverlayState or not pauseOverlay or not ui2 then
		return true
	end

	if menuSettingsOverlayState.open ~= true then
		return true
	end

	if a1 ~= 1 then
		return true
	end

	local buttonRopes = pauseOverlay.buttonRopes or {}
	local positions = buttonRopes.positions or {}
	local list = {}
	local offsetX = math.floor((buttonRopes.offsetX or 0) + 0.5)

	for i, position in ipairs(positions) do
		local v1 = math.floor((position.x or 0) + offsetX + 0.5)

		table.insert(list, {
			idx = i,
			x = v1
		})
	end

	table.sort(list, function(a, b)
		return a.x < b.x
	end)

	local idx = list[1] and list[1].idx or nil
	local idx2 = list[2] and list[2].idx or nil
	local v2 = idx and positions[idx] or nil
	local v3 = idx2 and positions[idx2] or nil

	if not v2 or not v3 then
		return true
	end

	local offsetX2 = math.floor((buttonRopes.offsetX or 0) + 0.5)
	local offsetY = math.floor((buttonRopes.offsetY or 0) + 0.5)
	local playButtonDark = pauseOverlay.playButtonDark or {
		offsetY = 20,
		scale = 1,
		offsetX = 22
	}
	local optionButtonDark = pauseOverlay.optionButtonDark or {
		offsetY = 20,
		scale = 1,
		offsetX = 22
	}

	local function fn122(a2, a3, scale, a4)
		if not a4 then
			return a2
		end

		local v10 = a3 and a3:getWidth() or 0

		return math.floor(a2 - v10 * (scale or 1) * 0.5 + 0.5)
	end

	local function fn123(a2, a3, a4, a5)
		local v10 = math.floor((a2.x or 0) + offsetX2 + 0.5)
		local v11 = math.floor((a2.y or 0) + offsetY + (menuSettingsOverlayState.y or 0) + 0.5)
		local v12 = math.floor(v10 + (a3.offsetX or 0) + 0.5)
		local v13 = math.floor(v11 + (a3.offsetY or 0) + 0.5)
		local scale = a3.scale or 1
		local v14 = fn122(v12, a4, scale, a3.alignCenterX)

		return require("src.ui.widgets").rope_button.hit(a4, a5, vx, vy, v14, v13, scale, a3.hoverDropPx, buttonRopes.motion)
	end

	if fn123(v2, playButtonDark, ui2.pauseBackButtonDark or ui2.pauseBackButton, ui2.pauseBackButtonDarkData or ui2.pauseBackButtonData) then
		if menuSettingsOverlayState.page == "controls" then
			__slotSettingsLeaveControlsPage(menuSettingsOverlayState)

			return true
		end

		playButtonClickSound()
		closeMenuSettingsOverlay()

		return true
	end

	if fn123(v3, optionButtonDark, ui2.optionButton, ui2.optionButtonData) then
		if menuSettingsOverlayState.page == "controls" then
			__slotSettingsLeaveControlsPage(menuSettingsOverlayState)

			return true
		end

		playButtonClickSound()

		return true
	end

	local v4 = fn100(menuSettingsOverlayState, pauseOverlay, ui2)

	if v4 then
		local v5, v6, v7, v8 = fn101(v4.content.x, v4.content.y, v4.content.w, v4.content.h)
		local v9 = fn98()
		local settingsScrollY = menuSettingsOverlayState.settingsScrollY or 0

		if menuSettingsOverlayState.langDropdownOpen == true and fn108(vx, vy, v5, v6, v7, v8, settingsScrollY, v9, menuSettingsOverlayState) then
			return true
		end

		if v5 <= vx and vx <= v5 + v7 and v6 <= vy and vy <= v6 + v8 then
			if fn104(menuSettingsOverlayState, v5, v6, v7, v8, vx, vy) then
				return true
			end

			if fn108(vx, vy, v5, v6, v7, v8, settingsScrollY, v9, menuSettingsOverlayState) then
				return true
			end
		end
	end

	return true
end

function drawMenuSettingsOverlay()
	local menuSettingsOverlayState = ui and ui.menuSettingsOverlayState
	local pauseOverlay = ui and ui.pauseOverlay

	if not menuSettingsOverlayState or not pauseOverlay then
		return
	end

	if not isMenuSettingsOverlayBlocking() then
		return
	end

	local ui2 = loadedAssets and loadedAssets.ui

	if not ui2 then
		return
	end

	local optionWindowRope = ui2.optionWindowRope
	local optionWindow = ui2.optionWindow
	local pauseBackground2 = ui2.pauseBackground
	local optionPaperBackground = ui2.optionPaperBackground
	local optionWindowTopbar = ui2.optionWindowTopbar
	local optionButtonRope = ui2.optionButtonRope
	local pauseBackButton = ui2.pauseBackButton
	local pauseBackButtonDark = ui2.pauseBackButtonDark
	local optionButton = ui2.optionButton
	local optionButtonDark = ui2.optionButtonDark

	if not optionWindow and not optionWindowRope then
		return
	end

	local hiddenY = pauseOverlay.hiddenY or -(ui and ui.virtual and ui.virtual.H or 128)

	if not pauseOverlay.visibleY then
		local v1 = 0
	end

	local v2 = math.floor((menuSettingsOverlayState.y or hiddenY) + 0.5)

	local function fn122(a1)
		return 1 - (1 - a1) * (1 - a1) * (1 - a1)
	end

	if menuSettingsOverlayState.open == true then
		love.graphics.setColor(0, 0, 0, 0.65)
		love.graphics.rectangle("fill", 0, 0, ui.virtual.W, ui.virtual.H)
		love.graphics.setColor(1, 1, 1, 1)
	end

	if optionWindow then
		love.graphics.setColor(1, 1, 1, 1)
		love.graphics.draw(optionWindow, 0, v2)
	end

	local v3 = 0.08
	local v4 = 0.45
	local paperT = menuSettingsOverlayState.paperT or 0
	local v5 = v3 <= paperT
	local v6 = -40

	if v5 then
		local v7 = math.min(1, (paperT - v3) / v4)

		v6 = -40 * (1 - fn122(v7))
	end

	local pauseBackground3 = pauseOverlay.pauseBackground

	if pauseBackground2 and pauseBackground3 and pauseBackground3.enabled ~= false then
		local scale = pauseBackground3.scale or 1
		local offsetX = math.floor((pauseBackground3.offsetX or 0) + 0.5)
		local offsetY = math.floor((pauseBackground3.offsetY or 0) + 0.5)

		if v5 then
			love.graphics.setColor(1, 1, 1, 1)
			love.graphics.draw(pauseBackground2, offsetX, v2 + offsetY + v6, 0, scale, scale)
			love.graphics.setColor(1, 1, 1, 1)
		end
	end

	local optionPaperBackground2 = pauseOverlay.optionPaperBackground

	if optionPaperBackground and optionPaperBackground2 and optionPaperBackground2.enabled ~= false then
		local scale2 = optionPaperBackground2.scale or 1
		local offsetX2 = math.floor((optionPaperBackground2.offsetX or 0) + 0.5)
		local offsetY2 = math.floor((optionPaperBackground2.offsetY or 0) + 0.5)

		if v5 then
			love.graphics.setColor(1, 1, 1, 1)
			love.graphics.draw(optionPaperBackground, offsetX2, v2 + offsetY2 + v6, 0, scale2, scale2)
			love.graphics.setColor(1, 1, 1, 1)
		end
	end

	if v5 then
		local v8 = fn100(menuSettingsOverlayState, pauseOverlay, ui2)

		if v8 then
			local v9 = fn98()
			local settingsScrollY = menuSettingsOverlayState.settingsScrollY or 0
			local v10, v11, v12, v13 = fn101(v8.content.x, v8.content.y, v8.content.w, v8.content.h)

			fn107(v10, v11, v12, v13, settingsScrollY, v9, menuSettingsOverlayState)
			love.graphics.setColor(1, 1, 1, 1)
		end
	end

	local pauseTitle = pauseOverlay.pauseTitle
	local pauseBackground4 = pauseOverlay.pauseBackground

	if pauseTitle and pauseBackground4 and pauseBackground2 and pauseTitle.enabled ~= false then
		local prevFont = love.graphics.getFont()
		local fontPauseTitle = ui and ui.fontPauseTitle or prevFont

		if fontPauseTitle then
			love.graphics.setFont(fontPauseTitle)
		end

		local language = ui and ui.menuSettings and ui.menuSettings.language or "ko"
		local v14 = tostring(pauseTitle.settingsText or Language.getText("settings_title", language))

		if menuSettingsOverlayState.page == "controls" then
			v14 = tostring(Language.getText("controls_title", language))
		end

		local scale3 = pauseTitle.scale or 1
		local width = pauseBackground2:getWidth()
		local height = pauseBackground2:getHeight()
		local offsetX3 = math.floor((pauseBackground4.offsetX or 0) + 0.5)
		local offsetY3 = math.floor((pauseBackground4.offsetY or 0) + 0.5)
		local v15 = offsetX3 + math.floor(width * 0.5 + 0.5)
		local v16 = offsetY3 + v6 + math.floor((pauseTitle.yFrac or 0.22) * height + 0.5)
		local v17 = fontPauseTitle and fontPauseTitle:getWidth(v14) or 0
		local v18

		if pauseTitle.align == "left" then
			v18 = offsetX3 + (pauseTitle.offsetX or 0)
		else
			v18 = math.floor(v15 - v17 * scale3 * 0.5 + (pauseTitle.offsetX or 0) + 0.5)
		end

		local v19 = math.floor(v2 + v16 + (pauseTitle.offsetY or 0) + 0.5)
		local color = pauseTitle.color or {
			1,
			1,
			1,
			1
		}

		if v5 then
			love.graphics.setColor(color[1] or 1, color[2] or 1, color[3] or 1, color[4] or 1)
			love.graphics.print(v14, v18, v19, 0, scale3, scale3)
			love.graphics.setColor(1, 1, 1, 1)
		end

		if prevFont then
			love.graphics.setFont(prevFont)
		end
	end

	local buttonRopes = pauseOverlay.buttonRopes or {}

	if buttonRopes.enabled ~= false and optionButtonRope then
		local positions = buttonRopes.positions or {}
		local list = {}
		local offsetX4 = math.floor((buttonRopes.offsetX or 0) + 0.5)

		for i, position in ipairs(positions) do
			local v20 = math.floor((position.x or 0) + offsetX4 + 0.5)

			table.insert(list, {
				idx = i,
				x = v20
			})
		end

		table.sort(list, function(a, b)
			return a.x < b.x
		end)

		local idx = list[1] and list[1].idx or nil
		local idx2 = list[2] and list[2].idx or nil
		local v21 = idx and positions[idx] or nil
		local v22 = idx2 and positions[idx2] or nil

		if v21 and v22 and idx and idx2 then
			local function fn123(idx3)
				local motion = buttonRopes.motion or {}

				if motion.enabled == false then
					return 0
				end

				local amplitudePx = tonumber(motion.amplitudePx) or 0
				local periodSec = tonumber(motion.periodSec) or 0

				if amplitudePx == 0 or periodSec == 0 then
					return 0
				end

				local phaseStep = tonumber(motion.phaseStep) or 0
				local basePhase = tonumber(motion.basePhase) or 0
				local now = love.timer and love.timer.getTime and love.timer.getTime() or 0
				local v33 = basePhase + (idx3 or 1) * phaseStep

				return amplitudePx * math.sin(now / periodSec * (2 * math.pi) + v33)
			end

			local offsetX5 = math.floor((buttonRopes.offsetX or 0) + 0.5)
			local offsetY4 = math.floor((buttonRopes.offsetY or 0) + 0.5)
			local scale4 = buttonRopes.scale or 1

			menuSettingsOverlayState.buttonRopeDrop = menuSettingsOverlayState.buttonRopeDrop or {}

			local buttonRopeDrop = menuSettingsOverlayState.buttonRopeDrop[idx] or 0
			local buttonRopeDrop2 = menuSettingsOverlayState.buttonRopeDrop[idx2] or 0
			local v23 = math.floor((v21.x or 0) + offsetX5 + 0.5)
			local v24 = math.floor((v21.y or 0) + offsetY4 + v2 + fn123(idx) + buttonRopeDrop + 0.5)
			local v25 = math.floor((v22.x or 0) + offsetX5 + 0.5)
			local v26 = math.floor((v22.y or 0) + offsetY4 + v2 + fn123(idx2) + buttonRopeDrop2 + 0.5)
			local playButtonDark = pauseOverlay.playButtonDark or {
				offsetY = 20,
				scale = 1,
				offsetX = 22
			}
			local optionButtonDark2 = pauseOverlay.optionButtonDark or {
				offsetY = 20,
				scale = 1,
				offsetX = 22
			}

			local function fn124(a1, optionButton3, scale7, a2)
				if not a2 then
					return a1
				end

				local v33 = optionButton3 and optionButton3:getWidth() or 0

				return math.floor(a1 - v33 * (scale7 or 1) * 0.5 + 0.5)
			end

			local v27 = math.floor(v23 + (playButtonDark.offsetX or 0) + 0.5)
			local v28 = math.floor(v24 + (playButtonDark.offsetY or 0) + 0.5)
			local scale5 = playButtonDark.scale or 1
			local optionButton2 = pauseBackButtonDark or pauseBackButton
			local v29 = fn124(v27, optionButton2, scale5, playButtonDark.alignCenterX)
			local v30 = math.floor(v25 + (optionButtonDark2.offsetX or 0) + 0.5)
			local v31 = math.floor(v26 + (optionButtonDark2.offsetY or 0) + 0.5)
			local scale6 = optionButtonDark2.scale or 1
			local v32 = fn124(v30, optionButton, scale6, optionButtonDark2.alignCenterX)

			love.graphics.setColor(1, 1, 1, 1)

			if (menuSettingsOverlayState.menuButtonsHovered or {}).back and pauseBackButton then
				love.graphics.draw(pauseBackButton, v29, v28, 0, scale5, scale5)
			elseif pauseBackButtonDark then
				love.graphics.draw(pauseBackButtonDark, v29, v28, 0, scale5, scale5)
			elseif pauseBackButton then
				love.graphics.draw(pauseBackButton, v29, v28, 0, scale5, scale5)
			end

			if optionButtonDark then
				love.graphics.draw(optionButtonDark, v32, v31, 0, scale6, scale6)
			end

			if optionButton then
				love.graphics.draw(optionButton, v32, v31, 0, scale6, scale6)
			end

			love.graphics.setColor(1, 1, 1, 1)
			love.graphics.draw(optionButtonRope, v23, v24, 0, scale4, scale4)
			love.graphics.draw(optionButtonRope, v25, v26, 0, scale4, scale4)
			love.graphics.setColor(1, 1, 1, 1)
		end
	end

	if optionWindowTopbar then
		local topbarYOffsetPx = pauseOverlay.topbarYOffsetPx or 0

		love.graphics.setColor(1, 1, 1, 1)
		love.graphics.draw(optionWindowTopbar, 0, v2 + topbarYOffsetPx)
	end

	if optionWindowRope then
		local ropeYOffsetPx = pauseOverlay.ropeYOffsetPx or 0

		love.graphics.setColor(1, 1, 1, 1)
		love.graphics.draw(optionWindowRope, 0, v2 + ropeYOffsetPx)
	end

	if AudioDeviceRouter and AudioDeviceRouter.initialize then
		AudioDeviceRouter.initialize()
	end
end

function love.draw()
	if MainMenuLeakMonitor then
		MainMenuLeakMonitor.countDraw()
	end

	if Controller and Controller.beginDraw then
		Controller.beginDraw()
	end

	fn6()

	if _canvasRefreshPending then
		_canvasRefreshPending = false

		updateScreenScale()

		if canvas and ui and ui.virtual and GameplayCanvas and GameplayCanvas.ensure then
			local v1, v5, v6, v7 = GameplayCanvas.ensure(canvas, ui.virtual.W, ui.virtual.H, screenScale, true)

			if v1 then
				canvas = v1
			end

			_G.__slotGameplayCanvasDensity = v6 or GameplayCanvas.getDensity(canvas)
			_G.__slotGameplayCanvasError = v7
		end
	end

	if not masterCanvas then
		local now = love.timer and love.timer.getTime and love.timer.getTime() or 0

		if now >= (_G.__slotMasterCanvasRetryAt or 0) and not updateScreenScale() then
			_G.__slotMasterCanvasRetryAt = now + 1
		end
	end

	fn9(false)
	love.graphics.clear(0, 0, 0, 1)
	love.graphics.setCanvas(canvas)
	love.graphics.clear(0.1803921568627451, 0.13333333333333333, 0.1843137254901961, 1)

	local active = ui and ui.pauseOverlayState and ui.pauseOverlayState.active or battlefield and battlefield.awakeningModal or Tutorial and Tutorial.isActive and Tutorial.isActive()
	local v8
	local v9

	if tooltip then
		v8, v9 = tooltip.mouseX, tooltip.mouseY

		if active then
			tooltip.mouseX, tooltip.mouseY = -9999, -9999
		end
	end

	if phase == "menu" then
		if not (upgradeTransition.active and upgradeTransition.state == "in" or Mainmenu and Mainmenu.isStageSelectOpen and Mainmenu.isStageSelectOpen() or isMenuSettingsOverlayBlocking()) then
			fn9(false)
		else
			fn9(true)
		end

		love.graphics.clear(0, 0, 0, 1)
		love.graphics.push()
		love.graphics.translate(screenOffsetX, screenOffsetY)
		love.graphics.scale(screenScaleX or screenScale, screenScaleY or screenScale)
		Mainmenu.drawBackground(ui.virtual.W, ui.virtual.H)
		Mainmenu.drawUI(ui)

		if upgradeTransition.active and upgradeTransition.state == "in" then
			love.graphics.stencil(function()
				local v695 = upgradeTransition.t / upgradeTransition.dur * upgradeTransition.maxR

				love.graphics.circle("fill", upgradeTransition.cx, upgradeTransition.cy, v695)
			end, "replace", 1)
			love.graphics.setStencilTest("greater", 0)
			Upgrade.draw(ui, Mainmenu.getOriginiteAmount and Mainmenu.getOriginiteAmount() or 0, true)
			love.graphics.setStencilTest()
		end

		drawMenuSettingsOverlay()
		Mainmenu.drawExitConfirm(ui, loadedAssets)

		if Controller and Controller.drawOverlay then
			Controller.drawOverlay()
		end

		love.graphics.pop()

		if cursorImage and tooltip and tooltip.mouseX and tooltip.mouseY and (not Controller or not Controller.hideCursor) then
			love.graphics.setColor(1, 1, 1, 1)
			love.graphics.setShader()

			local mouseX, mouseY = love.mouse.getPosition()
			local v10 = screenScaleX or screenScale
			local v11 = screenScaleY or screenScale
			local v12 = math.floor(mouseX - (cursorHotspotX or 0) * v10 + 0.5)
			local v13 = math.floor(mouseY - (cursorHotspotY or 0) * v11 + 0.5)

			if __slotCursorShown(v12, v10) then
				love.graphics.draw(cursorImage, v12, v13, 0, v10, v11)
			end
		end

		fn5(true)
		fn8()
		fn10()

		if EditionNotice and EditionNotice.draw then
			EditionNotice.draw(ui, screenOffsetX, screenOffsetY, screenScaleX or screenScale, screenScaleY or screenScale)
		end

		drawDisplayModeTransitionOverlay()

		if StartupSplash and StartupSplash.draw then
			StartupSplash.draw()
		end

		__slotDrawFpsCounter()

		if webMenu.enabled and (not StartupSplash or not StartupSplash.isActive()) then
			webMenu.reportReady(Mainmenu, screenScaleX or screenScale, screenScaleY or screenScale, screenOffsetX, screenOffsetY)
		end

		return
	end

	if phase == "upgrade" then
		local v14 = upgradeTransition.active and upgradeTransition.state == "out"

		fn9(true)
		love.graphics.push()
		love.graphics.translate(screenOffsetX, screenOffsetY)
		love.graphics.scale(screenScaleX or screenScale, screenScaleY or screenScale)

		if not v14 then
			Upgrade.draw(ui, Mainmenu.getOriginiteAmount and Mainmenu.getOriginiteAmount() or 0, false)
		else
			Mainmenu.drawBackground(ui.virtual.W, ui.virtual.H)
			Mainmenu.drawUI(ui)
			love.graphics.stencil(function()
				local v695 = (1 - upgradeTransition.t / upgradeTransition.dur) * upgradeTransition.maxR

				love.graphics.circle("fill", upgradeTransition.cx, upgradeTransition.cy, v695)
			end, "replace", 1)
			love.graphics.setStencilTest("greater", 0)
			Upgrade.draw(ui, Mainmenu.getOriginiteAmount and Mainmenu.getOriginiteAmount() or 0, true)
			love.graphics.setStencilTest()
		end

		if Controller and Controller.drawOverlay then
			Controller.drawOverlay()
		end

		love.graphics.pop()

		if cursorImage and tooltip and tooltip.mouseX and tooltip.mouseY and (not Controller or not Controller.hideCursor) then
			love.graphics.setColor(1, 1, 1, 1)
			love.graphics.setShader()

			local mouseX2, mouseY2 = love.mouse.getPosition()
			local v15 = math.floor(mouseX2 - (cursorHotspotX or 0) * screenScale + 0.5)
			local v16 = math.floor(mouseY2 - (cursorHotspotY or 0) * screenScale + 0.5)

			if __slotCursorShown(v15, screenScale) then
				love.graphics.draw(cursorImage, v15, v16, 0, screenScale, screenScale)
			end
		end

		fn5(true)
		fn8(0)
		fn10()

		if EditionNotice and EditionNotice.draw then
			EditionNotice.draw(ui, screenOffsetX, screenOffsetY, screenScaleX or screenScale, screenScaleY or screenScale)
		end

		drawDisplayModeTransitionOverlay()

		if StartupSplash and StartupSplash.draw then
			StartupSplash.draw()
		end

		__slotDrawFpsCounter()

		return
	end

	local stickyOffsetY = math.floor((ui and ui.slot and ui.slot.stickyOffsetY or 0) + 0.5)
	local v17 = 0
	local jackpotBannerState = ui and ui.jackpotBannerState
	local jackpotBanner = ui and ui.jackpotBanner

	if jackpotBannerState and jackpotBannerState.active and jackpotBanner and require("src.ui.screen").shake.enabled() then
		local elapsed = jackpotBannerState.t or 0
		local fadeInSec = jackpotBanner.fadeInSec or 0.2
		local holdSec = jackpotBanner.holdSec or 1
		local fadeOutSec = jackpotBanner.fadeOutSec or 0.5
		local v18 = 1

		if elapsed < fadeInSec then
			v18 = math.max(0, math.min(1, elapsed / math.max(0.0001, fadeInSec)))
		elseif elapsed < fadeInSec + holdSec then
			v18 = 1
		else
			local v19 = (elapsed - fadeInSec - holdSec) / math.max(0.0001, fadeOutSec)

			v18 = math.max(0, math.min(1, 1 - v19))
		end

		if v18 > 0 then
			local machineShake = jackpotBanner.machineShake or {
				pixelStep = 1,
				ampPx = 2,
				quantize = true,
				freqHz = 2.8
			}
			local ampPx = math.max(0, tonumber(machineShake.ampPx or 0) or 0)
			local freqHz = tonumber(machineShake.freqHz or 0) or 0

			if ampPx > 0 and freqHz > 0 then
				local sinA = math.sin(2 * math.pi * freqHz * elapsed) * ampPx * v18

				if machineShake.quantize then
					local pixelStep = math.max(1, math.floor((machineShake.pixelStep or 1) + 0))

					sinA = pixelStep * math.floor(sinA / pixelStep + 0.5)
				end

				v17 = math.floor(sinA + 0.5)
			end
		end
	end

	local ropeOffsetY = math.floor((ui and ui.slot and ui.slot.ropeOffsetY or 0) + 0.5)
	local v20 = math.floor((spinPressShake and spinPressShake.y or 0) + 0.5)

	local function fn122(a1, a2)
		if not a1 then
			return
		end

		local width24 = a1:getWidth()
		local height14 = a1:getHeight()

		if width24 > 0 and height14 > 0 then
			local v695 = tonumber(a2) or 1

			love.graphics.setColor(v695, v695, v695, 1)

			if width24 ~= ui.virtual.W or height14 ~= ui.virtual.H then
				local v696 = ui.virtual.W / width24
				local v697 = ui.virtual.H / height14

				love.graphics.draw(a1, 0, 0, 0, v696, v697)
			else
				love.graphics.draw(a1, 0, 0)
			end
		end
	end

	local function fn123(a1, a2, a3)
		if not a1 then
			return
		end

		local width24 = a1:getWidth()
		local height14 = a1:getHeight()

		if width24 > 0 and height14 > 0 then
			love.graphics.setColor(1, 1, 1, 1)

			if width24 ~= ui.virtual.W or height14 ~= ui.virtual.H then
				local v695 = ui.virtual.W / width24
				local v696 = ui.virtual.H / height14

				love.graphics.draw(a1, a2 or 0, a3 or 0, 0, v695, v696)
			else
				love.graphics.draw(a1, a2 or 0, a3 or 0)
			end
		end
	end

	local function fn124(a1, a2, a3, a4, a5)
		if not a1 then
			return
		end

		local width24 = a1:getWidth()
		local height14 = a1:getHeight()

		if width24 > 0 and height14 > 0 then
			love.graphics.setColor(1, 1, 1, 1)

			if width24 == ui.virtual.W and height14 == ui.virtual.H then
				love.graphics.draw(a1, a2 or 0, a3 or 0, 0, a4 or 1, a5 or 1)
			else
				local v695 = ui.virtual.W / width24
				local v696 = ui.virtual.H / height14

				love.graphics.draw(a1, a2 or 0, a3 or 0, 0, v695 * (a4 or 1), v696 * (a5 or 1))
			end
		end
	end

	local function fn125(a1, a2, a3, a4, a5, sx5, sy5)
		if not a1 then
			return
		end

		local width24 = a1:getWidth()
		local height14 = a1:getHeight()

		if width24 <= 0 or height14 <= 0 then
			return
		end

		local v695 = (ui and ui.virtual and ui.virtual.W or width24) / width24
		local v696 = (ui and ui.virtual and ui.virtual.H or height14) / height14
		local v697 = sx5 or 1
		local v698 = sy5 or 1
		local v699 = (a2 or 0) + (1 - v697) * (a4 or 0)
		local v700 = (a3 or 0) + (1 - v698) * (a5 or 0)

		if a1 == backgroundSlotImage then
			v699 = v699 + (require("src.game.machines").skinPaths().slotOffsetX or 0)
		end

		love.graphics.setColor(1, 1, 1, 1)
		love.graphics.draw(a1, v699, v700, 0, v695 * v697, v696 * v698)
	end

	local v21 = Tutorial and Tutorial.getMainBackgroundDimAlpha and Tutorial.getMainBackgroundDimAlpha()

	if v21 == nil then
		v21 = Tutorial and Tutorial.shouldDimMainBackground and Tutorial.shouldDimMainBackground() and 0.35 or 1
	end

	fn122(backgroundMainImage, v21)
	love.graphics.setColor(1, 1, 1, 1)

	local absorb = ui and ui.battle and ui.battle.absorb or ui and ui.absorb or {}
	local absorbMode = battlefield and battlefield.absorbMode or false

	if absorbMode and absorbGlowAnim.state == "off" then
		absorbGlowAnim.state = "fadein"
		absorbGlowAnim.fadeT = 0
		absorbGlowAnim.radiusT = 0
		absorbGlowAnim.fadeDur = absorb.glowFadeInSec or 0.6
		absorbGlowAnim.radiusDur = absorb.glowRadiusInSec or 0.5
		absorbGlowAnim.active = true
	elseif not absorbMode and (absorbGlowAnim.state == "on" or absorbGlowAnim.state == "fadein") then
		absorbGlowAnim.state = "fadeout"
		absorbGlowAnim.fadeT = 0
		absorbGlowAnim.radiusT = 0
		absorbGlowAnim.fadeDur = absorb.glowFadeOutSec or 0.6
		absorbGlowAnim.radiusDur = absorb.glowRadiusOutSec or 0.5
	end

	if absorbGlowAnim.active and backgroundMainPaperImage and ui and ui.virtual then
		local width = backgroundMainPaperImage:getWidth()
		local height = backgroundMainPaperImage:getHeight()

		if width > 0 and height > 0 then
			local v22 = width == ui.virtual.W and 1 or ui.virtual.W / width
			local v23 = height == ui.virtual.H and 1 or ui.virtual.H / height
			local absorb2 = ui and ui.battle and ui.battle.absorb or ui and ui.absorb or {}
			local borderColor = absorb2.borderColor or {
				0.525,
				0.294,
				0.757,
				1
			}
			local glowMaxRadiusPx = absorb2.glowMaxRadiusPx or 20
			local glowFalloff = absorb2.glowFalloff or 0.6
			local glowAlpha = absorb2.glowAlpha or 0.9
			local fadeDur = math.min(1, absorbGlowAnim.fadeT / absorbGlowAnim.fadeDur)
			local v24 = 1

			if absorbGlowAnim.state == "fadein" then
				v24 = fadeDur
			elseif absorbGlowAnim.state == "fadeout" then
				v24 = 1 - fadeDur
			end

			local radiusDur = math.min(1, absorbGlowAnim.radiusT / absorbGlowAnim.radiusDur)
			local v25 = 1

			if absorbGlowAnim.state == "fadein" then
				v25 = radiusDur
			elseif absorbGlowAnim.state == "fadeout" then
				v25 = 1 - radiusDur
			end

			local v26 = math.min(32, glowMaxRadiusPx * v25)

			if v26 < 0.5 then
				v26 = 0.5
			end

			love.graphics.setBlendMode("alpha", "alphamultiply")

			local v27 = (absorb2.innerTintAlpha or 0.25) * v24

			love.graphics.setColor(borderColor[1] or 1, borderColor[2] or 1, borderColor[3] or 1, v27)
			love.graphics.draw(backgroundMainPaperImage, 0, 0, 0, v22, v23)
			love.graphics.setColor(1, 1, 1, 1)

			local v28 = M.getImageGlowShader and M.getImageGlowShader()

			if v28 and backgroundMainPaperGlowDistanceImage then
				love.graphics.setBlendMode("add", "alphamultiply")
				love.graphics.setShader(v28)
				v28:send("glowColor", {
					borderColor[1] or 1,
					borderColor[2] or 1,
					borderColor[3] or 1,
					borderColor[4] or 1
				})
				v28:send("maxRadius", v26)
				v28:send("falloff", glowFalloff)
				v28:send("baseAlpha", glowAlpha * v24)

				local now2 = love.timer.getTime()
				local glowPulseHz = absorb2.glowPulseHz or 1.2
				local v29 = 0.6 + 0.4 * (math.sin(2 * math.pi * glowPulseHz * now2) * 0.5 + 0.5)

				v28:send("pulse", v29)
				love.graphics.setColor(1, 1, 1, 1)
				love.graphics.draw(backgroundMainPaperGlowDistanceImage, 0, 0)
				love.graphics.setShader()
				love.graphics.setBlendMode("alpha", "alphamultiply")
			end
		end
	end

	local v30 = math.floor((coreBgAnim and coreBgAnim.y or 0) + 0.5)
	local v31 = math.floor((coreNumAnim and coreNumAnim.x or 0) + 0.5)

	fn123(backgroundCoreNumberImage, v31, v30)

	local coreCountDisplay = ui and ui.coreCountDisplay

	if coreCountDisplay then
		local v32 = 0
		local okCores, Cores = pcall(require, "src.game.cores")

		if okCores and Cores and type(Cores.getActive) == "function" then
			local active2 = Cores.getActive()

			if active2 and type(active2) == "table" then
				v32 = #active2
			end
		end

		local max = coreCountDisplay.max or 8
		local v33 = tostring(v32) .. "/" .. tostring(max)
		local font = coreCountDisplay.font or ui.coreMessage and ui.coreMessage.font or ui.infoOverlay and ui.infoOverlay.text and ui.infoOverlay.text.titleFont or ui.font

		if font then
			love.graphics.setFont(font)
		end

		local scale = coreCountDisplay.scale or 1
		local color = coreCountDisplay.color or {
			1,
			1,
			1,
			1
		}

		love.graphics.setColor(color)

		local v34 = math.floor((coreCountDisplay.x or 0) + (coreNumAnim and coreNumAnim.x or 0) + 0.5)
		local v35 = math.floor((coreCountDisplay.y or 0) + 0.5) + v30

		if font and coreCountDisplay.align == "right" then
			local width2 = font:getWidth(v33) * (scale or 1)

			v34 = v34 - math.floor(width2 + 0.5)
		end

		love.graphics.print(v33, v34, v35, 0, scale, scale)
		love.graphics.setColor(1, 1, 1, 1)
	end

	fn123(backgroundCoreImage, 0, v30)

	local v36
	local v37
	local v38

	if require("src.ui.effects").stone_slot_aura.capacityWarning(ui, s22 and s22.active) and s22.enabled ~= false then
		local speedHz = s22.speedHz or 2.2
		local v39 = (s22.t or 0) * speedHz
		local waveShape = ui and ui.slotBlink and ui.slotBlink.waveShape or "abs-sin"
		local v40

		if waveShape == "sin" then
			v40 = math.sin(2 * math.pi * v39) * 0.5 + 0.5
		elseif waveShape == "pulse" then
			v40 = math.sin(math.pi * v39) > 0 and 1 or 0
		else
			v40 = math.abs(math.sin(math.pi * v39))
		end

		local minAlpha = s22.minAlpha or 0.2

		v37 = minAlpha + ((s22.maxAlpha or 0.65) - minAlpha) * v40

		local color2 = s22.color or {
			1,
			0.4196078431,
			0.368627451,
			1
		}

		v38 = {
			color2[1] or 1,
			color2[2] or 1,
			color2[3] or 1
		}
		v36 = true
	end

	local stoneActivated = ui and ui._stoneActivated
	local v41 = stoneActivated and require("src.game.stone").visualKey(stoneActivated.stoneKey)
	local v42 = stoneActivated and stoneActivated.active and (v41 == "OriginStone" or v41 == "MileStone" or v41 == "BlessingStone" or v41 == "BreezeStone" or v41 == "TwinStone" or v41 == "OmenStone" or v41 == "RiftStone" or v41 == "SpecialStone" or v41 == "GambitStone" or v41 == "ConstellationStone" or v41 == "SanctumStone" or v41 == "MasteryStone" or v41 == "ZenithStone" or v41 == "EclipseStone" or v41 == "GalaxyStone") and M.getPaletteSwapShader()

	if v42 then
		local v43 = 0

		if stoneActivated.phase == "fadein" then
			v43 = math.min(1, (stoneActivated.t or 0) / math.max(0.001, stoneActivated.fadeInDur or 0.5))
		elseif stoneActivated.phase == "fadeout" then
			v43 = math.max(0, 1 - (stoneActivated.t or 0) / math.max(0.001, stoneActivated.fadeOutDur or 0.4))
		else
			v43 = 1
		end

		if v43 >= 1 then
			v43 = 1 + math.sin(love.timer.getTime() * 1.5) * 0.04
		end

		love.graphics.setShader(v42)
		v42:send("u_mix", v43)
		v42:send("sourceColors", unpack(require("src.game.machines").swapSources()))

		if v41 == "MileStone" then
			v42:send("targetColors", {
				0.21176470588235294,
				0.4980392156862745,
				0.38823529411764707,
				1
			}, {
				0.1450980392156863,
				0.30196078431372547,
				0.2823529411764706,
				1
			}, {
				0.32941176470588235,
				0.5607843137254902,
				0.43529411764705883,
				1
			}, {
				0.5372549019607843,
				0.6705882352941176,
				0.5137254901960784,
				1
			}, {
				0.1450980392156863,
				0.30196078431372547,
				0.2823529411764706,
				1
			})
		elseif v41 == "BreezeStone" then
			v42:send("targetColors", {
				0.22745098039215686,
				0.4980392156862745,
				0.5019607843137255,
				1
			}, {
				0.1411764705882353,
				0.2823529411764706,
				0.2980392156862745,
				1
			}, {
				0.3254901960784314,
				0.5843137254901961,
				0.5686274509803921,
				1
			}, {
				0.4980392156862745,
				0.7372549019607844,
				0.6901960784313725,
				1
			}, {
				0.1411764705882353,
				0.2823529411764706,
				0.2980392156862745,
				1
			})
		elseif v41 == "TwinStone" then
			v42:send("targetColors", {
				0.4980392156862745,
				0.3607843137254902,
				0.5490196078431373,
				1
			}, {
				0.2901960784313726,
				0.20392156862745098,
				0.33725490196078434,
				1
			}, {
				0.592156862745098,
				0.4470588235294118,
				0.6392156862745098,
				1
			}, {
				0.7647058823529411,
				0.6039215686274509,
				0.796078431372549,
				1
			}, {
				0.2901960784313726,
				0.20392156862745098,
				0.33725490196078434,
				1
			})
		elseif v41 == "OmenStone" then
			v42:send("targetColors", {
				0.27058823529411763,
				0.3803921568627451,
				0.6784313725490196,
				1
			}, {
				0.1568627450980392,
				0.22745098039215686,
				0.4588235294117647,
				1
			}, {
				0.34901960784313724,
				0.4627450980392157,
				0.7490196078431373,
				1
			}, {
				0.48627450980392156,
				0.611764705882353,
				0.8784313725490196,
				1
			}, {
				0.1568627450980392,
				0.22745098039215686,
				0.4588235294117647,
				1
			})
		elseif v41 == "RiftStone" then
			v42:send("targetColors", {
				0.5411764705882353,
				0.4588235294117647,
				0.7411764705882353,
				1
			}, {
				0.34901960784313724,
				0.2901960784313726,
				0.5490196078431373,
				1
			}, {
				0.6039215686274509,
				0.5294117647058824,
				0.7803921568627451,
				1
			}, {
				0.7176470588235294,
				0.6509803921568628,
				0.8509803921568627,
				1
			}, {
				0.34901960784313724,
				0.2901960784313726,
				0.5490196078431373,
				1
			})
		elseif v41 == "SpecialStone" then
			v42:send("targetColors", {
				0.7215686274509804,
				0.27058823529411763,
				0.6235294117647059,
				1
			}, {
				0.41568627450980394,
				0.1450980392156863,
				0.38823529411764707,
				1
			}, {
				0.796078431372549,
				0.35294117647058826,
				0.7019607843137254,
				1
			}, {
				0.9333333333333333,
				0.4980392156862745,
				0.8392156862745098,
				1
			}, {
				0.41568627450980394,
				0.1450980392156863,
				0.38823529411764707,
				1
			})
		elseif v41 == "GambitStone" then
			v42:send("targetColors", {
				0.6588235294117647,
				0.1843137254901961,
				0.22745098039215686,
				1
			}, {
				0.3803921568627451,
				0.10980392156862745,
				0.16470588235294117,
				1
			}, {
				0.7411764705882353,
				0.23921568627450981,
				0.25098039215686274,
				1
			}, {
				0.8862745098039215,
				0.3333333333333333,
				0.2901960784313726,
				1
			}, {
				0.3803921568627451,
				0.10980392156862745,
				0.16470588235294117,
				1
			})
		elseif v41 == "ConstellationStone" then
			v42:send("targetColors", {
				0.7686274509803922,
				0.5647058823529412,
				0.1803921568627451,
				1
			}, {
				0.4196078431372549,
				0.2901960784313726,
				0.11764705882352941,
				1
			}, {
				0.8392156862745098,
				0.6549019607843137,
				0.24313725490196078,
				1
			}, {
				0.9607843137254902,
				0.8117647058823529,
				0.35294117647058826,
				1
			}, {
				0.4196078431372549,
				0.2901960784313726,
				0.11764705882352941,
				1
			})
		elseif v41 == "SanctumStone" then
			v42:send("targetColors", {
				0.6901960784313725,
				0.6039215686274509,
				0.4470588235294118,
				1
			}, {
				0.3686274509803922,
				0.2901960784313726,
				0.20784313725490197,
				1
			}, {
				0.7607843137254902,
				0.6901960784313725,
				0.5450980392156862,
				1
			}, {
				0.8901960784313725,
				0.8392156862745098,
				0.7215686274509804,
				1
			}, {
				0.3686274509803922,
				0.2901960784313726,
				0.20784313725490197,
				1
			})
		elseif v41 == "MasteryStone" then
			v42:send("targetColors", {
				0.6039215686274509,
				0.37254901960784315,
				0.20784313725490197,
				1
			}, {
				0.3607843137254902,
				0.20784313725490197,
				0.12549019607843137,
				1
			}, {
				0.6901960784313725,
				0.4549019607843137,
				0.2627450980392157,
				1
			}, {
				0.8392156862745098,
				0.6,
				0.3568627450980392,
				1
			}, {
				0.3607843137254902,
				0.20784313725490197,
				0.12549019607843137,
				1
			})
		elseif v41 == "ZenithStone" then
			v42:send("targetColors", {
				0.7215686274509804,
				0.5254901960784314,
				0.17254901960784313,
				1
			}, {
				0.3686274509803922,
				0.2627450980392157,
				0.09411764705882353,
				1
			}, {
				0.8,
				0.6078431372549019,
				0.2235294117647059,
				1
			}, {
				0.9411764705882353,
				0.7529411764705882,
				0.3137254901960784,
				1
			}, {
				0.3686274509803922,
				0.2627450980392157,
				0.09411764705882353,
				1
			})
		elseif v41 == "EclipseStone" then
			v42:send("targetColors", {
				0.3686274509803922,
				0.16470588235294117,
				0.13333333333333333,
				1
			}, {
				0.22745098039215686,
				0.10196078431372549,
				0.10980392156862745,
				1
			}, {
				0.47843137254901963,
				0.16470588235294117,
				0.09411764705882353,
				1
			}, {
				0.8313725490196079,
				0.34509803921568627,
				0.11764705882352941,
				1
			}, {
				0.22745098039215686,
				0.10196078431372549,
				0.10980392156862745,
				1
			})
		elseif v41 == "GalaxyStone" then
			v42:send("targetColors", {
				0.39215686274509803,
				0.2823529411764706,
				0.7843137254901961,
				1
			}, {
				0.20784313725490197,
				0.15294117647058825,
				0.47058823529411764,
				1
			}, {
				0.4666666666666667,
				0.34901960784313724,
				0.8392156862745098,
				1
			}, {
				0.6039215686274509,
				0.47058823529411764,
				0.9411764705882353,
				1
			}, {
				0.20784313725490197,
				0.15294117647058825,
				0.47058823529411764,
				1
			})
		elseif v41 == "BlessingStone" then
			v42:send("targetColors", {
				1,
				0.592156862745098,
				0,
				1
			}, {
				0.7137254901960784,
				0.2627450980392157,
				0.21176470588235294,
				1
			}, {
				1,
				0.6549019607843137,
				0,
				1
			}, {
				1,
				0.7647058823529411,
				0,
				1
			}, {
				0.7137254901960784,
				0.2627450980392157,
				0.21176470588235294,
				1
			})
		else
			v42:send("targetColors", {
				0.3215686274509804,
				0.3215686274509804,
				0.3215686274509804,
				1
			}, {
				0.21176470588235294,
				0.21176470588235294,
				0.21176470588235294,
				1
			}, {
				0.4,
				0.4,
				0.4,
				1
			}, {
				0.5215686274509804,
				0.5215686274509804,
				0.5215686274509804,
				1
			}, {
				0.21176470588235294,
				0.27450980392156865,
				0.20784313725490197,
				1
			})
		end

		v42:send("threshold", 0.01)
		love.graphics.setShader()
	end

	local sx = slotBgSquash and slotBgSquash.sx or 1
	local sy = slotBgSquash and slotBgSquash.sy or 1
	local v44 = slotBgJitter and slotBgJitter.x or 0
	local v45 = slotBgJitter and slotBgJitter.y or 0
	local v46 = math.floor((spinShake.x or 0) + 0) + v44
	local v47 = math.floor((slotBgAnim and slotBgAnim.y or 0) + (spinShake.y or 0) + v20 + stickyOffsetY + v17 + 0.5) + v45
	local v48 = 0
	local v49 = 0

	if lastLayout and lastLayout.slotPanel then
		local lineHitSquash = ui and ui.slot and ui.slot.lineHitSquash or {}
		local slotPanel = lastLayout.slotPanel

		v48 = slotPanel.x + slotPanel.w * 0.5 + (lineHitSquash.anchorOffsetX or 0)
		v49 = slotPanel.y + slotPanel.h * 0.5 + (lineHitSquash.anchorOffsetY or 0)
	else
		v48 = (ui and ui.virtual and ui.virtual.W or 0) * 0.5
		v49 = (ui and ui.virtual and ui.virtual.H or 0) * 0.5
	end

	require("src.ui.effects").blast_fuse.drawGlow(v46, v47 + (require("src.game.machines").skinPaths().headOffsetY or 0))

	if v42 then
		love.graphics.setShader(v42)
	end

	fn125(backgroundSlotImage, v46, v47, v48, v49, sx, sy)

	if v42 then
		love.graphics.setShader()
	end

	if v36 then
		local alphaMaskTintShader = M.getAlphaMaskTintShader()

		love.graphics.setShader(alphaMaskTintShader)
		alphaMaskTintShader:send("tintColor", {
			v38 and v38[1] or 1,
			v38 and v38[2] or 1,
			v38 and v38[3] or 1,
			v37 or 0
		})
		love.graphics.setColor(1, 1, 1, 1)
		fn125(backgroundSlotImage, v46, v47, v48, v49, sx, sy)
		love.graphics.setShader()
	end

	if backgroundSlotColourFilterImage and s23 and s23.active then
		local dur = math.max(0.001, s23.dur or 0.46)
		local v50 = math.max(0, math.min(1, (s23.t or 0) / dur))
		local v51 = fn31(v50, s23.grade)

		if v51 > 0.001 then
			local v52

			if s23.grade ~= "prism" then
				local color3 = s23.color or {
					1,
					1,
					1
				}
				local alphaMaskTintShader2 = M.getAlphaMaskTintShader()

				love.graphics.setShader(alphaMaskTintShader2)
				alphaMaskTintShader2:send("tintColor", {
					color3[1] or 1,
					color3[2] or 1,
					color3[3] or 1,
					v51
				})
			else
				local slotPrismMaskShader = M.getSlotPrismMaskShader()

				love.graphics.setShader(slotPrismMaskShader)
				slotPrismMaskShader:send("u_time", love.timer.getTime())
				slotPrismMaskShader:send("u_alpha", v51)
				slotPrismMaskShader:send("u_targetDpi", Render2 and Render2.getCurrentTargetDPIScale and Render2.getCurrentTargetDPIScale() or 1)
			end

			love.graphics.setColor(1, 1, 1, 1)
			fn125(backgroundSlotColourFilterImage, v46, v47, v48, v49, sx, sy)
			love.graphics.setShader()
		end
	end

	if v42 then
		love.graphics.setShader(v42)
	end

	fn123(backgroundSlotRopeImage, math.floor((spinShake.x or 0) + 0) + (slotBgJitter and slotBgJitter.x or 0), math.floor((slotBgAnim and slotBgAnim.y or 0) + (spinShake.y or 0) + stickyOffsetY + v17 + ropeOffsetY + 0.5) + (slotBgJitter and slotBgJitter.y or 0))
	fn123(backgroundMonsterBodyImage, math.floor((spinShake.x or 0) + (slotBgJitter and slotBgJitter.x or 0) + 0) + (require("src.game.machines").skinPaths().bodyOffsetX or 0), math.floor((slotBgAnim and slotBgAnim.y or 0) + (spinShake.y or 0) + stickyOffsetY + v17 + (slotBgJitter and slotBgJitter.y or 0) + 0.5))

	local v53 = backgroundMonsterHeadImage
	local img = backgroundMonsterHeadData

	if monsterHeadAnim and monsterHeadAnim.mode == "laugh" and backgroundMonsterHeadLaughImage then
		v53 = backgroundMonsterHeadLaughImage
		img = backgroundMonsterHeadLaughData or img
	end

	local v54 = 0
	local headIdle = ui and ui.monster and ui.monster.headIdle or {
		freq = 0.5,
		ampPx = 1
	}
	local ampPx2 = math.max(0, headIdle.ampPx or 1)
	local freq = headIdle.freq or 0.5

	if ampPx2 > 0 and freq > 0 then
		if not monsterHeadAnim or monsterHeadAnim.mode ~= "laugh" then
			v54 = math.floor(math.sin(2 * math.pi * freq * (s28 or 0)) * ampPx2 + 0.5)
		else
			local ampPx3 = monsterHeadAnim.ampPx or 2
			local freq2 = monsterHeadAnim.freq or 12

			v54 = math.floor(math.sin(2 * math.pi * freq2 * (monsterHeadAnim.t or 0)) * ampPx3 + 0.5)
		end
	end

	local v55 = math.floor((spinShake.x or 0) + (slotBgJitter and slotBgJitter.x or 0) + 0)
	local oddsAttention = ui and ui.monster and ui.monster.oddsAttention or {}
	local symbolOddsTooltipState = ui and ui.symbolOddsTooltipState
	local v56 = 0
	local v57 = 0

	if symbolOddsTooltipState and symbolOddsTooltipState.attentionT then
		local attentionT = math.max(0, tonumber(symbolOddsTooltipState.attentionT) or 0)
		local duration = math.max(0.01, tonumber(symbolOddsTooltipState.attentionDur) or tonumber(oddsAttention.duration) or 2.8)

		if attentionT < duration then
			local fadeIn = math.min(1, attentionT / math.max(0.01, tonumber(oddsAttention.fadeIn) or 0.12))
			local fadeOut = math.min(1, (duration - attentionT) / math.max(0.01, tonumber(oddsAttention.fadeOut) or 0.45))
			local pulseHz = math.max(0, tonumber(oddsAttention.pulseHz) or 2.4)
			local v58 = 0.5 + 0.5 * math.sin(2 * math.pi * pulseHz * attentionT)

			v56 = fadeIn * fadeOut * (0.48 + 0.52 * v58)

			local bouncePx = math.max(0, tonumber(oddsAttention.bouncePx) or 3)
			local bounceHz = math.max(0, tonumber(oddsAttention.bounceHz) or 3.6)
			local v59 = math.exp(-attentionT * math.max(0, tonumber(oddsAttention.bounceDecay) or 2.2))

			v57 = -math.floor(math.abs(math.sin(2 * math.pi * bounceHz * attentionT)) * bouncePx * v59 + 0.5)
		end
	end

	local v60 = math.floor((slotBgAnim and slotBgAnim.y or 0) + (spinShake.y or 0) + stickyOffsetY + v17 + v54 + (slotBgJitter and slotBgJitter.y or 0) + v57 + 0.5)

	fn123(backgroundMonsterHeadShadowImage, v55, v60)

	local v61 = v60 + (require("src.game.machines").skinPaths().headOffsetY or 0)
	local keepHeadColours = v42 and require("src.game.machines").skinPaths().keepHeadColours

	if keepHeadColours then
		love.graphics.setShader()
	end

	fn123(v53, v55, v61)

	if keepHeadColours then
		love.graphics.setShader(v42)
	end

	require("src.ui.effects").blast_fuse.drawFlame(v55, v61)

	if v53 and v56 > 0.001 then
		local width3 = v53:getWidth()
		local height2 = v53:getHeight()
		local v62 = width3 == ui.virtual.W and 1 or ui.virtual.W / width3
		local v63 = height2 == ui.virtual.H and 1 or ui.virtual.H / height2
		local alphaThreshold = oddsAttention.alphaThreshold or 0.01
		local outlineColor = oddsAttention.outlineColor or {
			1,
			0.78,
			0.28,
			1
		}
		local v64 = M.getImageOutlineShader and M.getImageOutlineShader()

		if v64 then
			love.graphics.setShader(v64)
			v64:send("texelStep", {
				1 / math.max(1, width3 * v62),
				1 / math.max(1, height2 * v63)
			})
			v64:send("outlineColor", {
				outlineColor[1] or 1,
				outlineColor[2] or 0.78,
				outlineColor[3] or 0.28,
				(outlineColor[4] or 1) * v56
			})
			v64:send("threshold", alphaThreshold)
			v64:send("radiusPx", oddsAttention.outlineRadiusPx or 3)
			love.graphics.setColor(1, 1, 1, 1)
			fn123(v53, v55, v61)

			if v42 then
				love.graphics.setShader(v42)
			else
				love.graphics.setShader()
			end
		end

		local glowColor = oddsAttention.glowColor or {
			1,
			0.68,
			0.18
		}
		local prevBlend, prevAlphaMode = love.graphics.getBlendMode()

		love.graphics.setBlendMode("add", "alphamultiply")
		love.graphics.setColor(glowColor[1] or 1, glowColor[2] or 0.68, glowColor[3] or 0.18, (tonumber(oddsAttention.glowAlpha) or 0.18) * v56)

		if width3 ~= ui.virtual.W or height2 ~= ui.virtual.H then
			love.graphics.draw(v53, v55, v61, 0, v62, v63)
		else
			love.graphics.draw(v53, v55, v61)
		end

		love.graphics.setBlendMode(prevBlend, prevAlphaMode)
		love.graphics.setColor(1, 1, 1, 1)
	end

	if v53 and img and Controller and Controller.mark then
		local width4 = v53:getWidth()
		local height3 = v53:getHeight()
		local v65 = width4 == ui.virtual.W and 1 or ui.virtual.W / width4
		local v66 = height3 == ui.virtual.H and 1 or ui.virtual.H / height3
		local alphaThreshold2 = (ui.monster and ui.monster.headHover or {}).alphaThreshold or 0.01
		local monsterHeadPadFocus = ui._monsterHeadPadFocus

		if not monsterHeadPadFocus or monsterHeadPadFocus.data ~= img then
			local v67 = fn73(img, alphaThreshold2)

			monsterHeadPadFocus = {
				data = img,
				b = v67
			}

			if v67 then
				local v68 = math.floor(v67.x + v67.w * 0.5)
				local v69 = math.floor(v67.y + v67.h * 0.5)

				for i = 0, math.max(v67.w, v67.h) do
					for j = -i, i do
						for k = -i, i do
							if not monsterHeadPadFocus.px and (math.abs(k) == i or math.abs(j) == i) then
								local v70 = v68 + k
								local v71 = v69 + j

								if v70 >= 0 and v71 >= 0 and v70 < width4 and v71 < height3 and alphaThreshold2 < select(4, img:getPixel(v70, v71)) then
									monsterHeadPadFocus.px, monsterHeadPadFocus.py = v70, v71
								end
							end
						end
					end

					if monsterHeadPadFocus.px then
						break
					end
				end
			end

			ui._monsterHeadPadFocus = monsterHeadPadFocus
		end

		if monsterHeadPadFocus.b and monsterHeadPadFocus.px then
			Controller.mark("hud", "monsterhead", v55 + monsterHeadPadFocus.b.x * v65, v61 + monsterHeadPadFocus.b.y * v66, monsterHeadPadFocus.b.w * v65, monsterHeadPadFocus.b.h * v66, {
				fx = v55 + (monsterHeadPadFocus.px + 0.5) * v65,
				fy = v61 + (monsterHeadPadFocus.py + 0.5) * v66
			})
		end
	end

	local v72 = false
	local v73
	local mouseX3 = tooltip and tooltip.mouseX
	local mouseY3 = tooltip and tooltip.mouseY

	if v53 and img and mouseX3 and mouseY3 and not fn54(mouseX3, mouseY3) then
		local width5 = v53:getWidth()
		local height4 = v53:getHeight()
		local v74 = width5 == ui.virtual.W and 1 or ui.virtual.W / width5
		local v75 = height4 == ui.virtual.H and 1 or ui.virtual.H / height4
		local v76 = math.floor((mouseX3 - v55) / v74)
		local v77 = math.floor((mouseY3 - v61) / v75)

		if v76 >= 0 and v77 >= 0 and v76 < width5 and v77 < height4 then
			local pxR, pxG, pxB, pxA = img:getPixel(v76, v77)
			local headHover = ui and ui.monster and ui.monster.headHover or {}
			local alphaThreshold3 = headHover.alphaThreshold or 0.01

			if alphaThreshold3 < pxA then
				v72 = true

				local v78 = fn73(img, alphaThreshold3)

				if v78 then
					v73 = {
						x = v55 + v78.x * v74,
						y = v61 + v78.y * v75,
						w = v78.w * v74,
						h = v78.h * v75
					}
				else
					v73 = {
						x = v55,
						y = v61,
						w = width5 * v74,
						h = height4 * v75
					}
				end

				local v79 = M.getImageOutlineShader and M.getImageOutlineShader()

				if v79 then
					love.graphics.setShader(v79)
					v79:send("texelStep", {
						1 / math.max(1, width5 * v74),
						1 / math.max(1, height4 * v75)
					})
					v79:send("outlineColor", headHover.outlineColor or {
						0.9294117647058824,
						0.9019607843137255,
						0.9529411764705882,
						1
					})
					v79:send("threshold", alphaThreshold3)
					v79:send("radiusPx", headHover.outlineRadiusPx or 2)
					love.graphics.setColor(1, 1, 1, 1)
					fn123(v53, v55, v61)

					if v42 then
						love.graphics.setShader(v42)
					else
						love.graphics.setShader()
					end
				end
			end
		end
	end

	if ui then
		ui._monsterHeadHovered = v72

		if v73 then
			ui._monsterHeadTooltipAnchor = v73
		end
	end

	local eyesShine = ui and ui.monster and ui.monster.eyesShine
	local jackpotBannerState2 = ui and ui.jackpotBannerState

	if eyesShine and eyesShine.enabled ~= false and backgroundMonsterEyeShineImage ~= nil then
		if s29.active then
			s29.t = (s29.t or 0) + 0
		end

		if s29.active or jackpotBannerState2 and jackpotBannerState2.active then
			local width6 = backgroundMonsterEyeShineImage:getWidth()
			local height5 = backgroundMonsterEyeShineImage:getHeight()
			local dur2 = math.max(0, math.min((s29.t or 0) / math.max(0.0001, s29.dur or 0.35), 1))
			local v80 = 1 - (1 - dur2) * (1 - dur2) * (1 - dur2)
			local scaleFrom = s29.scaleFrom or 0.1
			local v81 = scaleFrom + ((s29.scaleTo or 1) - scaleFrom) * v80
			local pulse = eyesShine and eyesShine.pulse

			if dur2 >= 1 and pulse then
				local freq3 = tonumber(pulse.freq or 0) or 0
				local v82 = 0

				if freq3 > 0 then
					v82 = math.sin((s29.pulseT or 0) * (2 * math.pi) * freq3)
				end

				local minScale = tonumber(pulse.minScale or 0)
				local maxScale = tonumber(pulse.maxScale or 0)

				if minScale and maxScale and minScale > 0 and maxScale > 0 then
					if maxScale < minScale then
						minScale, maxScale = maxScale, minScale
					end

					local v83 = 0.5 * (v82 + 1)

					v81 = minScale + (maxScale - minScale) * v83
				else
					local amp = tonumber(pulse.amp or 0) or 0

					if amp > 0 and freq3 > 0 then
						v81 = v81 * (1 + amp * v82)
					end
				end
			end

			local v84 = 1
			local fadeIn2 = s29.fadeIn or 0

			if fadeIn2 and fadeIn2 > 0 then
				v84 = math.max(0, math.min((s29.t or 0) / fadeIn2, 1))
			end

			love.graphics.setColor(1, 1, 1, v84)

			local v85 = eyesShine.left and eyesShine.left.x or 0
			local v86 = eyesShine.left and eyesShine.left.y or 0

			love.graphics.draw(backgroundMonsterEyeShineImage, math.floor(v55 + v85 + 0.5), math.floor(v61 + v86 + 0.5), 0, v81, v81, width6 * 0.5, height5 * 0.5)

			local v87 = eyesShine.right and eyesShine.right.x or 0
			local v88 = eyesShine.right and eyesShine.right.y or 0

			love.graphics.draw(backgroundMonsterEyeShineImage, math.floor(v55 + v87 + 0.5), math.floor(v61 + v88 + 0.5), 0, v81, v81, width6 * 0.5, height5 * 0.5)
			love.graphics.setColor(1, 1, 1, 1)
		end
	end

	local v89 = math.floor((spinShake.x or 0) + (slotBgJitter and slotBgJitter.x or 0) + 0)
	local v90 = math.floor((slotBgAnim and slotBgAnim.y or 0) + (spinShake.y or 0) + stickyOffsetY + v17 + (slotBgJitter and slotBgJitter.y or 0) + 0.5)

	fn123(backgroundSlotLeftImage, v89, v90)

	if v36 then
		local alphaMaskTintShader3 = M.getAlphaMaskTintShader()

		love.graphics.setShader(alphaMaskTintShader3)
		alphaMaskTintShader3:send("tintColor", {
			v38 and v38[1] or 1,
			v38 and v38[2] or 1,
			v38 and v38[3] or 1,
			v37 or 0
		})
		love.graphics.setColor(1, 1, 1, 1)
		fn123(backgroundSlotLeftImage, v89, v90)
		love.graphics.setShader()
	end

	local v91 = math.floor((slotBgAnim and slotBgAnim.y or 0) + (spinShake.y or 0) + v20 + stickyOffsetY + v17 + (slotBgJitter and slotBgJitter.y or 0) + 0.5)

	if tooltip then
		tooltip:beginFrame()
	end

	local v92 = fn76()

	lastLayout = v92

	if ui then
		ui._deferSlotBookTooltip = nil
		ui._deferSymbolOddsTooltip = nil
	end

	ui.slot = ui.slot or {}

	local lineHitSquash2 = ui and ui.slot and ui.slot.lineHitSquash or {}
	local slotPanel2 = lastLayout and lastLayout.slotPanel
	local v93
	local v94

	if not slotPanel2 then
		v93 = (ui and ui.virtual and ui.virtual.W or 0) * 0.5
		v94 = (ui and ui.virtual and ui.virtual.H or 0) * 0.5
	else
		v93 = slotPanel2.x + slotPanel2.w * 0.5 + (lineHitSquash2.anchorOffsetX or 0)
		v94 = slotPanel2.y + slotPanel2.h * 0.5 + (lineHitSquash2.anchorOffsetY or 0)
	end

	local sx2 = slotBgSquash and slotBgSquash.sx or 1
	local sy2 = slotBgSquash and slotBgSquash.sy or 1
	local v95 = slotBgJitter and slotBgJitter.x or 0
	local v96 = slotBgJitter and slotBgJitter.y or 0

	ui.slot.gridFX = {
		active = (slotBgSquash and slotBgSquash.active or slotBgJitter and slotBgJitter.active or v17 ~= 0) and true or false,
		sx = sx2,
		sy = sy2,
		jx = v95,
		jy = v96,
		ax = v93,
		ay = v94
	}

	local v97 = v92.grid and {
		x = v92.grid.x,
		y = v92.grid.y + v17,
		w = v92.grid.w,
		h = v92.grid.h
	} or v92.grid

	fn82(v97 or v92.grid)
	fn87(v97 or v92.grid)

	local sx3 = slotBgSquash and slotBgSquash.sx or 1
	local sy3 = slotBgSquash and slotBgSquash.sy or 1
	local v98 = math.floor((spinShake.x or 0) + 0) + (slotBgJitter and slotBgJitter.x or 0)
	local v99 = math.floor((slotBgAnim and slotBgAnim.y or 0) + (spinShake.y or 0) + stickyOffsetY + v17 + 0.5) + (slotBgJitter and slotBgJitter.y or 0)
	local v100 = 0
	local v101 = 0

	if lastLayout and lastLayout.slotPanel then
		local lineHitSquash3 = ui and ui.slot and ui.slot.lineHitSquash or {}
		local slotPanel3 = lastLayout.slotPanel

		v100 = slotPanel3.x + slotPanel3.w * 0.5 + (lineHitSquash3.anchorOffsetX or 0)
		v101 = slotPanel3.y + slotPanel3.h * 0.5 + (lineHitSquash3.anchorOffsetY or 0)
	else
		v100 = (ui and ui.virtual and ui.virtual.W or 0) * 0.5
		v101 = (ui and ui.virtual and ui.virtual.H or 0) * 0.5
	end

	fn125(backgroundSlotShadowImage, v98, v99, v100, v101, sx3, sy3)

	if Render.drawCubeFrame then
		Render.drawCubeFrame(ui, v97 or v92.grid, slot and slot.reels)
	end

	local active3 = slot and slot.spin and slot.spin.active or slot and slot.result and slot.result.winSeq and slot.result.winSeq.active or slot and slot.result and slot.result.highlightActive
	local symbolOddsTooltipState2 = ui and ui.symbolOddsTooltipState

	if ui and symbolOddsTooltipState2 and (symbolOddsTooltipState2.fade or 0) > 0 and not active3 then
		local cursor = symbolOddsTooltipState2.cursor
		local fade = symbolOddsTooltipState2.fade or 0

		function ui._deferSymbolOddsTooltip()
			if cursor then
				fn74(cursor.x, cursor.y, fade)
			end
		end
	end

	if v92.nudgeBtns and Render and Render.drawNudgeButtons then
		local v102 = slotBgJitter and slotBgJitter.x or 0
		local v103 = slotBgJitter and slotBgJitter.y or 0
		local v104 = math.floor((spinShake.x or 0) + v102 + 0.5)
		local v105 = math.floor((slotBgAnim and slotBgAnim.y or 0) + (spinShake.y or 0) + (stickyOffsetY or 0) + (v17 or 0) + v103 + 0.5)

		if ui and ui.slot then
			ui.slot.lastNudgeExtraX = v104
			ui.slot.lastNudgeExtraY = v105
		end

		local v106 = (ui and ui._nudgeEnabled) == true
		local nudgePulseAlpha = ui and ui._nudgePulseAlpha or 0
		local nudgePulseCol = ui and ui._nudgePulseCol or {
			1,
			1,
			1
		}
		local nudgeDisabledDimMul = ui and ui._nudgeDisabledDimMul or 0.72

		if v42 then
			love.graphics.setShader(v42)
		end

		if require("src.game.machines").assist() ~= "blast" or slot and slot._hammerFate and not not slot._hammerFate.active then
			Render.drawNudgeButtons(ui, v92.nudgeBtns, loadedAssets, nudgeBtnAnims, {
				stopAll = slot and slot._hammerFate and slot._hammerFate.active == true,
				dx = v104,
				dy = v105,
				blinkAlpha = v37,
				blinkCol = v38,
				nudgeEnabled = v106,
				enabledByIndex = ui and ui._nudgeEnabledByIndex,
				pulseAlpha = nudgePulseAlpha,
				pulseCol = nudgePulseCol,
				disabledDimMul = nudgeDisabledDimMul,
				hoverIdx = ui and ui._nudgeHoverIdx or 0,
				luckyNailCol = slot and slot._luckyNail and slot._luckyNail.active and slot._luckyNail.col or nil,
				reverse = __slotNudgeSplit and __slotNudgeSplit() or false,
				hoverHalf = ui and ui._nudgeHoverHalf
			})
		else
			Render.drawBlastButton(ui, v92.nudgeBtns, loadedAssets, require("src.ui.flow").machine_select.images("blast"), {
				dx = v104,
				dy = v105,
				blinkAlpha = v37,
				blinkCol = v38,
				enabled = ui and ui._blastEnabled == true,
				armed = require("src.ui.flow").blast_assist.isAiming(ui),
				hover = ui and ui._blastHover == true,
				pressT = ui and ui._blastButtonPressT,
				disabledDimMul = nudgeDisabledDimMul,
				luckyNailCol = slot and slot._luckyNail and slot._luckyNail.active and slot._luckyNail.col or nil,
				anims = nudgeBtnAnims,
				enabledByIndex = ui and ui._nudgeEnabledByIndex,
				hoverIdx = ui and ui._nudgeHoverIdx or 0,
				pulseAlpha = nudgePulseAlpha,
				pulseCol = nudgePulseCol
			})
		end

		if v42 then
			love.graphics.setShader()
		end
	end

	if Render and Render.drawGreedyTailSpinSparksOverlay then
		Render.drawGreedyTailSpinSparksOverlay(ui, v97 or v92.grid, slot.reels)
	end

	local spinstick = loadedAssets and loadedAssets.ui and loadedAssets.ui.spinstick

	if spinstick and spinstick.image and spinstick.quads and spinstick.quads[1] and lastLayout and lastLayout.slotPanel then
		local slotPanel4 = lastLayout.slotPanel
		local spinstick2 = ui and ui.spinstick or {}
		local v107 = slotPanel4.x + slotPanel4.w + (spinstick2.offsetX or 4)
		local v108 = slotPanel4.y + (spinstick2.offsetY or 0)
		local v109 = slotBgJitter and slotBgJitter.x or 0
		local v110 = slotBgJitter and slotBgJitter.y or 0
		local v111 = math.floor(v107 + (spinShake.x or 0) + v109 + 0.5)
		local v112 = math.floor(v108 + (slotBgAnim and slotBgAnim.y or 0) + (spinShake.y or 0) + (ui and ui.slot and ui.slot.stickyOffsetY or 0) + v17 + v110 + 0.5)
		local frames = spinstick.frames or #spinstick.quads
		local v113 = 1

		if spinStickAnim and spinStickAnim.playing and frames and frames > 1 then
			v113 = math.max(1, math.min(frames, spinStickAnim.frame or 1))
		end

		local quads = spinstick.quads[v113] or spinstick.quads[1]

		love.graphics.setColor(1, 1, 1, 1)
		drawSpinStickWithCorePalette(spinstick.image, quads, v111, v112)

		local active4 = ui and ui._coreSelect and ui._coreSelect.active
		local active5 = battlefield and battlefield.imprintModal and battlefield.imprintModal.active
		local v114 = Tutorial and Tutorial.getSpinStickOutlinePulse and Tutorial.getSpinStickOutlinePulse()

		if (tooltip and tooltip.mouseX and tooltip.mouseY or v114) and (not battlefield or battlefield.mode ~= "battle") and not fn39() and (not ui or not ui.pauseOverlayState or not ui.pauseOverlayState.active) and not active4 and not active5 and (not battlefield or not battlefield.gameOver) then
			local v115 = Tutorial and Tutorial.isSlotStep and Tutorial.isSlotStep()
			local tutorialCursorX = v115 and ui and ui._tutorialCursorX or tooltip and tooltip.mouseX
			local tutorialCursorY = v115 and ui and ui._tutorialCursorY or tooltip and tooltip.mouseY
			local v116 = not v115 or Tutorial and Tutorial.canSpin and Tutorial.canSpin()
			local v117 = v114 ~= nil

			if v116 and (v117 or fn55(tutorialCursorX, tutorialCursorY)) then
				local btnHoverOutlineShader = M.getBtnHoverOutlineShader()

				love.graphics.setShader(btnHoverOutlineShader)

				local iw = spinstick.iw
				local ih = spinstick.ih

				btnHoverOutlineShader:send("texelStep", {
					1 / iw,
					1 / ih
				})

				if isGoldenLeverSpinStickActive() then
					btnHoverOutlineShader:send("outlineColor", {
						1,
						0.72,
						0.05,
						v114 and v114.alpha or 1
					})
				else
					btnHoverOutlineShader:send("outlineColor", {
						1,
						1,
						1,
						v114 and v114.alpha or 1
					})
				end

				btnHoverOutlineShader:send("threshold", 0.01)
				btnHoverOutlineShader:send("radiusPx", v114 and v114.radius or 2)
				love.graphics.setColor(1, 1, 1, 1)
				drawSpinStickImage(spinstick.image, quads, v111, v112)
				love.graphics.setShader()
				drawSpinStickWithCorePalette(spinstick.image, quads, v111, v112, true)
			end
		end

		if Controller and Controller.badge and (not battlefield or battlefield.mode ~= "battle") then
			Controller.badge("spin", spinstick.image, v111, v112, 1, 1, {
				keyCenter = true,
				corner = "tr",
				quad = quads
			})
		end

		if battlefield and battlefield.sandboxMode and (not battlefield or battlefield.mode ~= "battle") then
			local frameW = spinstick.frameW
			local frameH = spinstick.frameH
			local spinstick3 = ui and ui.spinstick or {}
			local hitExpandPx = tonumber(spinstick3.hitExpandPx or 0) or 0
			local hitExpandX = tonumber(spinstick3.hitExpandX or hitExpandPx) or 0
			local hitExpandY = tonumber(spinstick3.hitExpandY or hitExpandPx) or 0
			local hitOffsetX = tonumber(spinstick3.hitOffsetX or 0) or 0
			local hitOffsetY = tonumber(spinstick3.hitOffsetY or 0) or 0
			local v118 = v111 + hitOffsetX
			local v119 = v112 + hitOffsetY
			local v120 = frameW + hitExpandX * 2
			local v121 = frameH + hitExpandY * 2

			love.graphics.setColor(0, 1, 0, 0.12)
			love.graphics.rectangle("fill", math.floor(v118 - hitExpandX + 0.5), math.floor(v119 - hitExpandY + 0.5), v120, v121)
			love.graphics.setColor(0.1, 0.95, 0.2, 0.9)
			love.graphics.rectangle("line", math.floor(v118 - hitExpandX + 0.5), math.floor(v119 - hitExpandY + 0.5), v120, v121)
			love.graphics.setColor(1, 1, 1, 1)
		end
	end

	local v122 = fn58()

	if v122 then
		local v123 = 1
		local pauseOverlayState = ui and ui.pauseOverlayState

		if pauseOverlayState then
			local pauseOverlay = ui and ui.pauseOverlay or {}
			local hiddenY = pauseOverlay and pauseOverlay.hiddenY or -(ui and ui.virtual and ui.virtual.H or 128)
			local visibleY = pauseOverlay and pauseOverlay.visibleY or 0
			local v124 = math.floor((pauseOverlayState.y or 0) + 0.5)
			local v125 = math.max(1, math.abs(visibleY - hiddenY))

			v123 = 1 - 0.5 * math.max(0, math.min(1, (v124 - hiddenY) / v125))
		end

		love.graphics.setColor(v123, v123, v123, 1)

		local active6 = ui and ui._stoneActivated and ui._stoneActivated.active

		if not active6 then
			love.graphics.draw(v122.shadow, v122.dx, v122.dy, 0, v122.scale, v122.scale)
		end

		love.graphics.draw(v122.book, v122.dx, v122.dy, 0, v122.scale, v122.scale)

		local stoneActivated2 = ui and ui._stoneActivated

		if stoneActivated2 and stoneActivated2.active then
			local rainbowOutlineShader = M.getRainbowOutlineShader()

			love.graphics.setShader(rainbowOutlineShader)

			local bw = v122.bw
			local bh = v122.bh
			local scale2 = v122.scale
			local scale3 = v122.scale

			rainbowOutlineShader:send("texelStep", {
				1 / (math.max(1, bw) * scale2),
				1 / (math.max(1, bh) * scale3)
			})
			rainbowOutlineShader:send("threshold", 0.01)

			local stoneOutlineRadiusPx = ui and ui.slotBookIcon and ui.slotBookIcon.stoneOutlineRadiusPx or ui and ui.slotBookIcon and ui.slotBookIcon.outlineRadiusPx or 2.5

			rainbowOutlineShader:send("radiusPx", stoneOutlineRadiusPx)
			rainbowOutlineShader:send("u_time", love.timer.getTime())
			rainbowOutlineShader:send("u_targetDpi", Render2 and Render2.getCurrentTargetDPIScale and Render2.getCurrentTargetDPIScale() or 1)
			love.graphics.setColor(1, 1, 1, 1)
			love.graphics.draw(v122.book, v122.dx, v122.dy, 0, v122.scale, v122.scale)
			love.graphics.setShader()
		end

		if v36 then
			local alphaMaskTintShader4 = M.getAlphaMaskTintShader()

			love.graphics.setShader(alphaMaskTintShader4)
			alphaMaskTintShader4:send("tintColor", {
				v38 and v38[1] or 1,
				v38 and v38[2] or 1,
				v38 and v38[3] or 1,
				v37 or 0
			})
			love.graphics.setColor(v123, v123, v123, 1)

			if not active6 then
				love.graphics.draw(v122.shadow, v122.dx, v122.dy, 0, v122.scale, v122.scale)
			end

			love.graphics.draw(v122.book, v122.dx, v122.dy, 0, v122.scale, v122.scale)
			love.graphics.setShader()
		end

		local active7 = battlefield and battlefield.imprintModal and battlefield.imprintModal.active

		if tooltip and tooltip.mouseX and tooltip.mouseY and (not ui or not ui.pauseOverlayState or not ui.pauseOverlayState.active) and not active7 and (not battlefield or not battlefield.gameOver) then
			local mouseX4 = tooltip.mouseX
			local mouseY4 = tooltip.mouseY
			local v126 = fn59(mouseX4, mouseY4)

			if v126 then
				local imageOutlineShader = M.getImageOutlineShader()

				love.graphics.setShader(imageOutlineShader)

				local bw2 = v122.bw
				local bh2 = v122.bh
				local scale4 = v122.scale
				local scale5 = v122.scale

				imageOutlineShader:send("texelStep", {
					1 / (math.max(1, bw2) * scale4),
					1 / (math.max(1, bh2) * scale5)
				})
				imageOutlineShader:send("outlineColor", {
					0.9294117647058824,
					0.9019607843137255,
					0.9529411764705882,
					1
				})
				imageOutlineShader:send("threshold", 0.01)

				local outlineRadiusPx = ui and ui.slotBookIcon and ui.slotBookIcon.outlineRadiusPx or 2.5

				imageOutlineShader:send("radiusPx", outlineRadiusPx)
				love.graphics.setColor(1, 1, 1, 1)
				love.graphics.draw(v122.book, v122.dx, v122.dy, 0, v122.scale, v122.scale)
				love.graphics.setShader()
			end

			local fade2 = ui and ui.slotBookIconState and ui.slotBookIconState.fade or v126 and 1 or 0

			if fade2 and fade2 > 0 then
				local function fn126()
					local unitGrades = Constants and Constants.unitGrades
					local order = unitGrades and unitGrades.order or {
						"normal",
						"advanced",
						"rare",
						"legendary",
						"prism"
					}
					local labels = unitGrades and unitGrades.labels or {}
					local probabilities = unitGrades and unitGrades.probabilities or {}
					local colors = unitGrades and unitGrades.colors or {}
					local v695, v696 = require("src.game.stone").getBookOdds(ui and ui._stoneActivated, probabilities, order)
					local font2 = ui and ui.tooltip and ui.tooltip.font or ui.font

					if font2 then
						love.graphics.setFont(font2)
					end

					local function fn141(a1)
						local v769 = rawget(_G, "measureChineseMixedTextWidth")

						if type(v769) == "function" then
							local ok2, res2 = pcall(v769, a1, font2)

							if ok2 and type(res2) == "number" then
								return res2
							end
						end

						return font2 and font2:getWidth(a1) or 0
					end

					local padPx = ui and ui.tooltip and ui.tooltip.padPx or math.floor(6 * (ui.scale or 1) + 0.5)
					local tooltipRowGapPx = ui and ui.slotBookIcon and ui.slotBookIcon.tooltipRowGapPx or math.floor(4 * (ui.scale or 1) + 0.5)
					local v697 = font2 and font2:getHeight() or 8
					local tooltipIconGapPx = ui and ui.slotBookIcon and ui.slotBookIcon.tooltipIconGapPx or math.floor(12 * (ui.scale or 1) + 0.5)
					local slotLock = loadedAssets and loadedAssets.ui and loadedAssets.ui.slotLock
					local tooltipLockScale = slotLock and (ui and ui.slotBookIcon and ui.slotBookIcon.tooltipLockScale or 1) or 1
					local v698 = slotLock and math.floor(slotLock:getWidth() * tooltipLockScale + 0.5) or math.max(9, math.floor(v697 * 0.95 + 0.5))
					local v699 = slotLock and math.floor(slotLock:getHeight() * tooltipLockScale + 0.5) or math.max(9, math.floor(v697 * 0.9 + 0.5))

					local function fn142(a1)
						a1 = tonumber(a1) or 0

						if a1 > 0 and a1 < 1 then
							return string.format("%.2f", a1):gsub("0+$", ""):gsub("%.$", "") .. "%"
						end

						local v769 = math.floor(a1 + 0.5)

						if math.abs(a1 - v769) < 0.05 then
							return string.format("%d%%", v769)
						end

						return string.format("%.1f%%", a1)
					end

					local list2 = {}
					local v700 = 0
					local v701 = 0
					local v702 = 0

					for i32, item8 in ipairs(v696) do
						local gradeLabel = Language.getGradeLabel(item8, labels[item8] or item8, _G.currentGameLang or "ko")
						local v703 = fn141(gradeLabel)

						v702 = math.max(v702, v703)
					end

					local v704 = 0
					local total7 = 0

					for i33, item9 in ipairs(v696) do
						local v705 = (v695[item9] or 0) * 100
						local v706 = fn142(v705)
						local v707 = v705 <= 0
						local gradeLabel2 = Language.getGradeLabel(item9, labels[item9] or item9, _G.currentGameLang or "ko")
						local v708 = v707 and v698 or fn141(v706)
						local v709 = v707 and math.max(v697, v699) or v697
						local v710 = v702 + tooltipIconGapPx + v708

						v704 = math.max(v704, v710)
						total7 = total7 + v709

						table.insert(list2, {
							key = item9,
							label = gradeLabel2,
							color = colors[item9] or {
								1,
								1,
								1,
								1
							},
							text = v706,
							locked = v707,
							rowH = v709,
							rowW = v710,
							tw = v708
						})
					end

					local v711 = total7 + math.max(0, #list2 - 1) * tooltipRowGapPx
					local list3 = {}
					local v712 = {
						{
							iconKey = "W",
							key = "W"
						},
						{
							iconKey = "A",
							key = "A"
						},
						{
							iconKey = "S",
							key = "S"
						},
						{
							iconKey = "H",
							key = "H"
						},
						{
							iconKey = "M",
							key = "M"
						},
						{
							iconKey = "D",
							key = "D"
						},
						{
							iconKey = "joker_tooltip",
							key = "Joker"
						}
					}
					local symbolWeights = Constants and Constants.slot and Constants.slot.symbolWeights or {}
					local okCores5, Cores5 = pcall(require, "src.game.cores")

					if okCores5 and Cores5 and Cores5.getProjectedSymbolWeights then
						local projectedSymbolWeights = Cores5.getProjectedSymbolWeights(fn25(), {
							isPaidSpin = (freeSpinCredits or 0) <= 0 and not __slotHasGoldToothFreeSpin()
						})

						if projectedSymbolWeights then
							symbolWeights = projectedSymbolWeights
						end
					end

					local total8 = 0

					for i34, item10 in ipairs(v712) do
						if item10.key ~= "Joker" then
							total8 = total8 + math.max(0, tonumber(symbolWeights[item10.key] or 0) or 0)
						end
					end

					local v713 = fn70()
					local v714 = math.max(4, math.floor(5 * (ui.scale or 1) + 0.5))
					local v715 = 0
					local total9 = 0
					local v716 = math.max(8, math.floor(v697 * 0.92 + 0.5))

					for i35, item11 in ipairs(v712) do
						local v717 = 0

						if item11.key == "Joker" then
							v717 = v713 * 100
						elseif total8 > 0 then
							v717 = math.max(0, tonumber(symbolWeights[item11.key] or 0) or 0) / total8 * (1 - v713) * 100
						else
							v717 = 0.16666666666666666 * (1 - v713) * 100
						end

						local v718 = fn142(v717)
						local v719 = item11.key == "Joker" and loadedAssets and loadedAssets.tooltipStatIcons and loadedAssets.tooltipStatIcons.joker_tooltip or loadedAssets and loadedAssets.iconsSmall and loadedAssets.iconsSmall[item11.iconKey]
						local v720 = v716
						local v721 = v716
						local v722 = 1

						if v719 then
							local imgW3, imgH3 = v719:getDimensions()

							v722 = math.max(1, math.floor(v716 / math.max(1, imgH3) + 0.5))
							v720, v721 = imgW3 * v722, imgH3 * v722
						end

						local v723 = fn141(v718)
						local v724 = math.max(v697, v721)
						local v725 = v720 + v714 + v723

						v715 = math.max(v715, v725)
						total9 = total9 + v724

						table.insert(list3, {
							key = item11.key,
							icon = v719,
							iconScale = v722,
							iconW = v720,
							iconH = v721,
							text = v718,
							rowH = v724
						})
					end

					local v726 = total9 + math.max(0, #list3 - 1) * tooltipRowGapPx
					local v727 = 1
					local v728 = v697
					local v729 = tooltipRowGapPx + 1
					local v730 = tooltipRowGapPx + 2
					local v731 = v728 + v729 + 1 + v730
					local text8 = Language.getText("rarity_title", _G.currentGameLang or "ko")
					local v732 = math.max(v704, fn141(text8))
					local v733 = v732
					local v734 = v731 + v711
					local text9 = Language.getText("slot_book_jackpot_hint", _G.currentGameLang or "ko")
					local v735
					local v736 = 0
					local v737 = tooltipRowGapPx + 2

					if type(text9) == "string" and text9 ~= "" and text9 ~= "slot_book_jackpot_hint" and font2 then
						local v738 = math.max(v732, math.floor(176 * (ui.scale or 1) + 0.5))

						v735 = require("src.ui.widgets").text_fit.fitBlock(text9, v738, v697 * 3 + tooltipRowGapPx * 2, font2, {
							lineH = v697 + tooltipRowGapPx,
							lang = _G.currentGameLang or "ko"
						})

						local scale14 = math.ceil(v735.font:getHeight() * v735.scale)

						v736 = (#v735.lines - 1) * v735.lineH + scale14

						local v739 = 0

						for i36, line in ipairs(v735.lines) do
							v739 = math.max(v739, math.ceil(v735.font:getWidth(line) * v735.scale))
						end

						v735.boxW = math.max(v738, v739)
						v733 = math.max(v733, v735.boxW)
						v734 = v734 + v737 + v736
					end

					local v740 = padPx * 2 + v733
					local tooltipPadLeftPx = ui and ui.slotBookIcon and ui.slotBookIcon.tooltipPadLeftPx or math.floor(2 * (ui.scale or 1) + 0.5)
					local tooltipPadRightPx = ui and ui.slotBookIcon and ui.slotBookIcon.tooltipPadRightPx or math.floor(2 * (ui.scale or 1) + 0.5)
					local v741 = v740 + tooltipPadLeftPx + tooltipPadRightPx
					local tooltipPadTopPx = ui and ui.slotBookIcon and ui.slotBookIcon.tooltipPadTopPx or math.floor(2 * (ui.scale or 1) + 0.5)
					local v742 = math.max(0, tooltipPadTopPx - 1)
					local tooltipPadBottomPx = ui and ui.slotBookIcon and ui.slotBookIcon.tooltipPadBottomPx or math.floor(3 * (ui.scale or 1) + 0.5)
					local v743 = padPx * 2 + v742 + tooltipPadBottomPx + v734
					local tooltipGapPx = ui and ui.slotBookIcon and ui.slotBookIcon.tooltipGapPx or math.floor(6 * (ui.scale or 1) + 0.5)
					local dx2 = v122.dx
					local dy2 = v122.dy
					local v744 = v122.bw * v122.scale
					local v745 = v122.bh * v122.scale
					local v746 = dx2 + math.floor((v744 - v741) * 0.5 + 0.5)
					local v747 = dy2 + v745 + tooltipGapPx
					local tooltipOffsetX = ui and ui.slotBookIcon and ui.slotBookIcon.tooltipOffsetX or 0
					local tooltipOffsetY = ui and ui.slotBookIcon and ui.slotBookIcon.tooltipOffsetY or 0
					local v748 = v746 + tooltipOffsetX
					local v749 = v747 + tooltipOffsetY

					if v748 + v741 > ui.virtual.W - 2 then
						v748 = ui.virtual.W - 2 - v741
					end

					if v748 < 2 then
						v748 = 2
					end

					if v749 + v743 > ui.virtual.H - 2 then
						v749 = ui.virtual.H - 2 - v743
					end

					if v749 < 2 then
						v749 = 2
					end

					local v750 = math.floor(v748 + 0.5)
					local v751 = math.floor(v749 + 0.5)
					local v752 = {
						0,
						0,
						0,
						math.min(1, 0.85 * fade2)
					}

					if ui and ui.tooltip and ui.tooltip.drawPixelRoundedRect then
						ui.tooltip:drawPixelRoundedRect(v750, v751, v741, v743, v752, nil)
					else
						love.graphics.setColor(v752[1], v752[2], v752[3], v752[4])

						local cornerRadiusPx = ui and ui.tooltip and ui.tooltip.cornerRadiusPx or 6

						love.graphics.rectangle("fill", v750, v751, v741, v743, cornerRadiusPx, cornerRadiusPx)
					end

					local v753 = math.floor(v748 + padPx + tooltipPadLeftPx + 0.5)
					local v754 = math.floor(v749 + padPx + v742 + 0.5)

					local function fn143(a1, a2, fade3)
						if slotLock then
							love.graphics.setColor(1, 1, 1, fade3 or 1)
							love.graphics.draw(slotLock, math.floor(a1 + 0.5), math.floor(a2 + 0.5), 0, tooltipLockScale, tooltipLockScale)

							return
						end

						local v769 = v698
						local v770 = v699
						local v771 = math.max(7, math.floor(v769 * 0.92 + 0.5))
						local v772 = math.max(5, math.floor(v770 * 0.5 + 0.5))
						local v773 = math.floor(a1 + (v769 - v771) * 0.5 + 0.5)
						local v774 = math.floor(a2 + v770 - v772 + 0.5)
						local v775 = math.max(5, v771 - 3)
						local v776 = math.max(4, math.floor(v770 * 0.48 + 0.5))
						local v777 = math.floor(a1 + (v769 - v775) * 0.5 + 0.5)
						local v778 = math.floor(a2 + 0.5)
						local scale15 = math.max(1, math.floor((ui.scale or 1) + 0.5))

						love.graphics.setColor(0.58, 0.58, 0.58, fade3 or 1)
						love.graphics.rectangle("fill", v777, v778, v775, scale15)
						love.graphics.rectangle("fill", v777, v778, scale15, v776)
						love.graphics.rectangle("fill", v777 + v775 - scale15, v778, scale15, v776)
						love.graphics.setColor(0.48, 0.48, 0.48, fade3 or 1)
						love.graphics.rectangle("fill", v773, v774, v771, v772)
						love.graphics.setColor(0.28, 0.28, 0.28, fade3 or 1)
						love.graphics.rectangle("fill", v773 + math.floor(v771 * 0.5), v774 + 2, scale15, math.max(1, v772 - 3))
					end

					local v755 = {
						0.83,
						0.78,
						0.64,
						fade2
					}

					love.graphics.setColor(v755)

					local v756 = v753

					love.graphics.print(text8, v756, v754, 0, v727, v727)

					local v757 = math.floor(v754 + v728 + v729 + 1 + 0.5)

					love.graphics.setColor(0.35, 0.35, 0.35, 0.8 * fade2)
					love.graphics.rectangle("fill", v756, v757, v732, 1)

					local v758 = v754 + v731

					for i37, item12 in ipairs(list2) do
						local v759 = v758
						local rowH = item12.rowH or v697
						local v760 = v756
						local v761 = v759 + math.floor((rowH - v697) * 0.5 + 0.5) - 1
						local color12 = item12.color

						if item12.key == "prism" then
							local now13 = (love.timer.getAtTime and love.timer.getAtTime() or love.timer.getTime() or 0) * 0.5 % 1
							local v762 = 2 * math.pi
							local v763 = 0.7 + 0.3 * math.cos(v762 * (now13 + 0))
							local v764 = 0.7 + 0.3 * math.cos(v762 * (now13 + 0.33))
							local v765 = 0.7 + 0.3 * math.cos(v762 * (now13 + 0.66))

							love.graphics.setColor(v763, v764, v765, fade2)
						else
							love.graphics.setColor(color12[1], color12[2], color12[3], fade2)
						end

						if not require("src.ui.effects").rarity_text.draw(item12.label, v760, v761, item12.key, fade2) then
							love.graphics.print(item12.label, v760, v761)
						end

						local v766 = v760 + v702 + tooltipIconGapPx
						local v767 = v761

						if not item12.locked then
							local stoneActivated5 = ui and ui._stoneActivated

							if stoneActivated5 and stoneActivated5.active and stoneActivated5.probs then
								love.graphics.setColor(0.6, 1, 0.6, fade2)
							else
								love.graphics.setColor(1, 1, 1, fade2)
							end

							love.graphics.print(item12.text, v766, v767)
						else
							fn143(v766, v767 + math.floor((v697 - v699) * 0.5 + 0.5), fade2)
						end

						v758 = v758 + rowH + tooltipRowGapPx
					end

					if v735 then
						local v768 = v758 - tooltipRowGapPx + v737

						love.graphics.setColor(0.75, 0.75, 0.75, fade2)
						require("src.ui.widgets").text_fit.drawBlock(v735, v756, v768, v735.boxW, v736 + 2, {})

						if font2 then
							love.graphics.setFont(font2)
						end
					end

					love.graphics.setColor(1, 1, 1, 1)
				end

				ui._deferSlotBookTooltip = fn126
			end
		end
	end

	local jackpotBannerState3 = ui.jackpotBannerState
	local jackpotBanner2 = ui.jackpotBanner or {}

	if jackpotBannerState3 and jackpotBannerState3.active and lastLayout and lastLayout.slotPanel and ui.fontJackpot then
		local slotPanel5 = lastLayout.slotPanel
		local v127 = slotPanel5.x + slotPanel5.w * 0.5 + (jackpotBanner2.offsetX or 0)
		local v128 = slotPanel5.y + slotPanel5.h * 0.5 + (jackpotBanner2.offsetY or 0) + v17
		local v129 = "JACKPOT"
		local fontJackpot = ui.fontJackpot
		local fontJackpotScale = ui.fontJackpotScale or 1
		local elapsed2 = jackpotBannerState3.t or 0
		local v130 = fontJackpotScale
		local scalePulse = jackpotBanner2.scalePulse or {}

		if scalePulse.enabled ~= false then
			local freqHz2 = tonumber(scalePulse.freqHz or 0) or 0
			local phase2 = tonumber(scalePulse.phase or 0) or 0

			if scalePulse.smooth then
				local amp2 = tonumber(scalePulse.amp or 0) or 0

				if freqHz2 > 0 and amp2 ~= 0 then
					local v131 = 2 * math.pi * (freqHz2 * elapsed2 + phase2)
					local v132 = 1 + amp2 * math.sin(v131)
					local minMul = tonumber(scalePulse.minMul or 0)

					if minMul and minMul > 0 then
						v132 = math.max(minMul, v132)
					end

					v130 = fontJackpotScale * v132
				end
			else
				local step = math.max(0, math.floor((scalePulse.step or 0) + 0))
				local duty = math.max(0, math.min(1, tonumber(scalePulse.duty or 0.18) or 0.18))

				if step > 0 and freqHz2 > 0 and duty > 0 then
					local v133 = freqHz2 * elapsed2 + phase2

					if duty > v133 - math.floor(v133) then
						v130 = math.max(1, math.floor(fontJackpotScale + step + 0))
					end
				end
			end
		end

		love.graphics.setFont(fontJackpot)

		local fadeInSec2 = jackpotBanner2.fadeInSec or 0.2
		local holdSec2 = jackpotBanner2.holdSec or 1
		local fadeOutSec2 = jackpotBanner2.fadeOutSec or 0.5
		local v134 = 1

		if elapsed2 < fadeInSec2 then
			v134 = math.max(0, math.min(1, elapsed2 / math.max(0.0001, fadeInSec2)))
		elseif elapsed2 < fadeInSec2 + holdSec2 then
			v134 = 1
		else
			local v135 = (elapsed2 - fadeInSec2 - holdSec2) / math.max(0.0001, fadeOutSec2)

			v134 = math.max(0, math.min(1, 1 - v135))
		end

		local width7 = fontJackpot:getWidth(v129) * v130
		local height6 = fontJackpot:getHeight() * v130
		local v136 = math.floor(v127 - width7 * 0.5 + 0.5)
		local v137 = math.floor(v128 - height6 * 0.5 + 0.5)
		local shake = jackpotBanner2.shake or {}

		if shake.enabled ~= false then
			local ampPx4 = math.max(0, tonumber(shake.ampPx or 0) or 0)
			local freqHz3 = tonumber(shake.freqHz or 0) or 0

			if ampPx4 > 0 and freqHz3 > 0 then
				local sinA2 = math.sin(2 * math.pi * freqHz3 * elapsed2) * ampPx4

				if shake.quantize then
					local pixelStep2 = math.max(1, math.floor(shake.pixelStep or 1))

					sinA2 = pixelStep2 * math.floor(sinA2 / pixelStep2 + 0.5)
				end

				v137 = v137 + math.floor(sinA2 + 0.5)
			end
		end

		local wave = jackpotBanner2.wave or {
			phaseShift = 0.45,
			ampPx = 3,
			freqHz = 4
		}
		local ampPx5 = math.max(0, wave.ampPx or 0)
		local freqHz4 = wave.freqHz or 0
		local phaseShift = wave.phaseShift or 0.45
		local perCharDelaySec = wave.perCharDelaySec
		local bounceDurSec = wave.bounceDurSec or 0.28
		local restDurSec = wave.restDurSec or 0
		local v138 = v136

		for i2 = 1, #v129 do
			local v139 = v129:sub(i2, i2)
			local width8 = fontJackpot:getWidth(v139) * v130
			local v140 = 0

			if ampPx5 > 0 then
				if perCharDelaySec and perCharDelaySec > 0 then
					local v141 = #v129 * perCharDelaySec + bounceDurSec + restDurSec
					local v142 = (v141 > 0 and elapsed2 % v141 or elapsed2) - (i2 - 1) * perCharDelaySec

					if v142 >= 0 and v142 < bounceDurSec then
						local v143 = v142 / math.max(0.0001, bounceDurSec)
						local sinA3 = math.sin(math.pi * v143) * ampPx5

						v140 = -math.floor(sinA3 + 0.5)
					else
						v140 = 0
					end
				elseif freqHz4 > 0 then
					local v144 = 2 * math.pi * (freqHz4 * elapsed2 - (i2 - 1) * phaseShift)

					v140 = -math.floor(math.sin(v144) * ampPx5 + 0.5)
				end
			end

			local v145 = math.floor(v138 + 0.5)
			local v146 = math.floor(v137 + v140 + 0.5)

			if jackpotBanner2.shadow and jackpotBanner2.shadow.color then
				local color4 = jackpotBanner2.shadow.color
				local dx = jackpotBanner2.shadow.dx or 1
				local dy = jackpotBanner2.shadow.dy or 1

				love.graphics.setColor(color4[1], color4[2], color4[3], (color4[4] or 1) * v134)
				love.graphics.print(v139, v145 + dx, v146 + dy, 0, v130, v130)
			end

			if jackpotBanner2.outline and jackpotBanner2.outline.color then
				local color5 = jackpotBanner2.outline.color
				local radiusPx = math.max(1, math.floor((jackpotBanner2.outline.radiusPx or 1) + 0.5))

				love.graphics.setColor(color5[1], color5[2], color5[3], (color5[4] or 1) * v134)
				love.graphics.print(v139, v145 - radiusPx, v146, 0, v130, v130)
				love.graphics.print(v139, v145 + radiusPx, v146, 0, v130, v130)
				love.graphics.print(v139, v145, v146 - radiusPx, 0, v130, v130)
				love.graphics.print(v139, v145, v146 + radiusPx, 0, v130, v130)
				love.graphics.print(v139, v145 - radiusPx, v146 - radiusPx, 0, v130, v130)
				love.graphics.print(v139, v145 - radiusPx, v146 + radiusPx, 0, v130, v130)
				love.graphics.print(v139, v145 + radiusPx, v146 - radiusPx, 0, v130, v130)
				love.graphics.print(v139, v145 + radiusPx, v146 + radiusPx, 0, v130, v130)
			end

			local color6 = jackpotBanner2.color or {
				1,
				1,
				1,
				1
			}

			love.graphics.setColor(color6[1], color6[2], color6[3], (color6[4] or 1) * v134)
			love.graphics.print(v139, v145, v146, 0, v130, v130)

			local foil = jackpotBanner2.foil or {}
			local v147 = (foil.alpha or 0) * v134

			if v147 and v147 > 0 then
				local prismFoilShader = M.getPrismFoilShader()

				love.graphics.setShader(prismFoilShader)

				local v148 = (foil.angleDeg or 20) * math.pi / 180
				local cosA = math.cos(v148)
				local sinA4 = math.sin(v148)

				prismFoilShader:send("u_time", love.timer.getTime() % 10000)
				prismFoilShader:send("u_alpha", v147)
				prismFoilShader:send("u_dir", {
					cosA,
					sinA4
				})
				prismFoilShader:send("u_cycle", foil.cycleSec or 4)
				prismFoilShader:send("u_scale", foil.scale or 2.5)

				local grain = foil.grain or {}
				local film = foil.film or {}

				prismFoilShader:send("u_grainScale", grain.scale or 3)
				prismFoilShader:send("u_grainAmp", grain.amp or 0.2)
				prismFoilShader:send("u_filmFreq", film.freq or 2)
				prismFoilShader:send("u_filmAmp", film.amp or 0.25)
				prismFoilShader:send("u_specular", foil.specular or 0.35)
				prismFoilShader:send("u_fresnelPow", foil.fresnelPow or 2.5)
				prismFoilShader:send("u_colorGain", foil.colorGain or 1)
				prismFoilShader:send("u_saturation", foil.saturation or 1)
				prismFoilShader:send("u_mixBP", foil.mixBP or 0.55)
				prismFoilShader:send("u_frameUV", {
					0,
					0,
					0,
					0
				})
				love.graphics.setColor(1, 1, 1, 1)
				love.graphics.print(v139, v145, v146, 0, v130, v130)
				love.graphics.setShader()
			end

			v138 = v138 + width8
		end

		love.graphics.setColor(1, 1, 1, 1)
	end

	if ui then
		ui._itemHoverDef = nil
	end

	if ui then
		ui._tutorialPurchasedItemRect = nil
	end

	if ui then
		ui._peddlersPackPanel = nil
	end

	local itemPurchased = ui and ui._itemPurchased
	local v149 = backgroundItemPanelImage
	local v150 = backgroundItemPanelShadowImage

	if v149 then
		ui._itemPanelHover = ui._itemPanelHover or {}

		local now3 = love.timer and love.timer.getTime and love.timer.getTime() or 0
		local itemPanelHoverLastT = ui._itemPanelHoverLastT or now3
		local v151 = math.max(0, now3 - itemPanelHoverLastT)

		ui._itemPanelHoverLastT = now3

		local itemInventory = ui and ui.itemInventory or {}
		local panel = itemInventory.panel or {}
		local icon = itemInventory.icon or {}
		local scale6 = panel.scale or 1
		local width9 = v149:getWidth()
		local height7 = v149:getHeight()
		local v152
		local v153

		if panel.anchor == "battlefield-bottom-left" and lastLayout and lastLayout.right then
			local right = lastLayout.right

			v152 = (right.x or 0) + (panel.offsetX or 0)
			v153 = (right.y or 0) + (right.h or 0) - height7 * scale6 - (panel.offsetY or 0)
		elseif panel.anchor == "screen-bottom-left" and ui and ui.virtual then
			v152 = (panel.x or 0) + (panel.offsetX or 0)
			v153 = (ui.virtual.H or 0) - height7 * scale6 - (panel.offsetY or 0)
		else
			v152 = panel.x or 20
			v153 = panel.y or 90
		end

		local v154 = math.floor(v152 + 0.5)
		local v155 = math.floor(v153 + 0.5)
		local gapX = panel.gapX or 8
		local v156 = math.floor(width9 * scale6 + 0.5)
		local v157 = math.floor(v156 + gapX + 0.5)
		local v158 = backgroundItemPanelBrokenImage

		if v158 then
			love.graphics.setColor(1, 1, 1, 1)

			local shadowOffsetX = math.floor((panel.shadowOffsetX or 0) + 0.5)
			local shadowOffsetY = math.floor((panel.shadowOffsetY or 0) + 0.5)

			for i3 = getItemInventoryCapacity(), 7 do
				local v159 = v154 + v157 * i3

				love.graphics.draw(v158, v159, v155, 0, scale6, scale6)

				if v150 then
					love.graphics.draw(v150, v159 + shadowOffsetX, v155 + shadowOffsetY, 0, scale6, scale6)
				end
			end
		end

		local okItem, Item = pcall(require, "src.game.item")
		local v160 = math.min(itemPurchased and #itemPurchased or 0, getItemInventoryCapacity())
		local v161
		local v162

		for i4 = 1, v160 do
			local v163 = itemPurchased[i4]

			if v163 and not v163._peddler then
				local v164 = i4 - 1
				local v165 = (ui._itemPurchasedKeys or {})[i4] or v163
				local v166 = v149
				local v167 = backgroundItemPanelData

				if not panel.cooldown then
					local v168 = {}
				end

				local v169 = false
				local v170 = 0
				local v171 = 0

				if ui and ui._deleteMode then
					local now4 = love.timer.getTime()
					local v172 = i4

					if type(v165) == "string" and v165:sub(1, 1) == "p" then
						v172 = tonumber(v165:sub(2)) or i4
					end

					local v173 = 20 + v172 * 13 % 15
					local v174 = 0.8
					local v175 = v172 * 1234.567
					local v176 = v172 * 8765.432

					v170 = math.sin(now4 * v173 + v175) * v174
					v171 = math.cos(now4 * (v173 * 0.8) + v176) * v174
				end

				local v177 = 0

				if ui and ui._itemShift then
					local itemShift = ui._itemShift

					if i4 >= itemShift.index then
						local now5 = love.timer.getTime() - itemShift.startTime
						local v178 = 1

						if now5 < itemShift.delay then
							v177 = itemShift.step * v178
						elseif now5 < itemShift.delay + itemShift.dur then
							local v179 = (now5 - itemShift.delay) / itemShift.dur
							local v180 = 1 - (1 - v179) * (1 - v179) * (1 - v179)

							v177 = itemShift.step * v178 * (1 - v180)
						else
							v177 = 0
						end
					end
				end

				local v181 = v154 + v157 * v164 + v170 + v177
				local v182 = v155 + v171
				local v183 = false
				local v184 = false
				local mouseX5 = tooltip and tooltip.mouseX or nil
				local mouseY5 = tooltip and tooltip.mouseY or nil
				local v185 = false
				local v186 = false

				if ui then
					if ui._coreSelect and ui._coreSelect.active then
						v186 = true
					end

					if ui.pauseOverlayState and (ui.pauseOverlayState.settingsMode or ui.pauseOverlayState.active) then
						v186 = true
					end

					if ui._infoOverlayUnit then
						v186 = true
					end

					if battlefield and battlefield.gameOver then
						v186 = true
					end
				end

				if mouseX5 and mouseY5 and v167 and not v186 then
					local v187 = (mouseX5 - v181) / scale6
					local v188 = (mouseY5 - v182) / scale6

					if v187 >= 0 and v188 >= 0 and v187 < width9 and v188 < height7 then
						local v189 = math.floor(v187)
						local v190 = math.floor(v188)
						local pxR2, pxG2, pxB2, pxA2 = v167:getPixel(v189, v190)

						if (pxA2 or 0) > 0.05 then
							v185 = true
						end
					end
				end

				local itemPanelCooldown = ui and ui._itemPanelCooldown
				local v191 = itemPanelCooldown and (itemPanelCooldown[v165] or itemPanelCooldown[v163])

				if v191 and not v191.done then
					v184 = true
				end

				if v185 and not v161 then
					v161 = v163
					v162 = v165
				end

				local v192 = v185 and (v162 == nil or v162 == v165)
				local v193 = 0
				local itemPanelHover = ui._itemPanelHover and ui._itemPanelHover[v165] or ui._itemPanelHover and ui._itemPanelHover[v163]

				if not itemPanelHover then
					itemPanelHover = {
						u = 0
					}
					ui._itemPanelHover = ui._itemPanelHover or {}
					ui._itemPanelHover[v165] = itemPanelHover
				end

				if ui and ui.pauseOverlayState and ui.pauseOverlayState.active and ui.pauseOverlayState.settingsMode then
					itemPanelHover.u = 0
					v192 = false
					v193 = 0
				else
					local hoverInRate = panel.hoverInRate or 12
					local hoverOutRate = panel.hoverOutRate or 10

					if not v192 and v184 then
						hoverOutRate = hoverOutRate * (panel.hoverOutRateCooldownMul or 3.5)
					end

					local v194 = (v192 and hoverInRate or -hoverOutRate) * v151

					itemPanelHover.u = itemPanelHover.u + v194

					if itemPanelHover.u < 0 then
						itemPanelHover.u = 0
					elseif itemPanelHover.u > 1 then
						itemPanelHover.u = 1
					end

					local hoverDownPx = panel.hoverDownPx or 3
					local hoverUpOnCooldownPx = panel.hoverUpOnCooldownPx or hoverDownPx
					local v195 = v184 and hoverUpOnCooldownPx or hoverDownPx

					v193 = (v184 and -1 or 1) * math.floor(v195 * itemPanelHover.u + 0.5)

					if not v192 and v184 and math.abs(v193) <= 1 then
						v193 = 0
						itemPanelHover.u = 0
					end
				end

				local v196 = 0
				local itemPanelDrop = ui and ui._itemPanelDrop
				local v197 = itemPanelDrop and (itemPanelDrop[v165] or itemPanelDrop[v163])

				if v197 then
					local dropDur = math.max(0.001, v197.dur or panel.dropDur or 0.35)
					local v198 = math.min(1, (v197.t or 0) / dropDur)
					local v199 = 1 - (1 - v198) * (1 - v198) * (1 - v198)
					local start = v197.start

					if start == nil then
						start = panel.dropStartOffsetPx ~= nil and panel.dropStartOffsetPx or -(panel.dropOffsetPx or 16)
					end

					local finish = v197.finish

					if finish == nil then
						finish = panel.dropEndOffsetPx ~= nil and panel.dropEndOffsetPx or 0
					end

					v196 = math.floor(start + (finish - start) * v199 + 0.5)
				end

				local v200 = 0
				local itemPanelClickPop = ui and ui._itemPanelClickPop
				local v201 = itemPanelClickPop and (itemPanelClickPop[v165] or itemPanelClickPop[v163])

				if v201 and v201.offsetY then
					v200 = math.floor(v201.offsetY + 0.5)
				end

				local v202 = v182 + v196 + v193 + v200
				local v203 = v182 + v196

				if v163.key == "PeddlersPack" then
					ui._peddlersPackPanel = {
						x = v181,
						y = v202,
						w = width9 * scale6,
						h = height7 * scale6,
						scale = scale6,
						key = v165
					}
				end

				if v163.key == "SturdyFist" then
					ui._tutorialPurchasedItemRect = {
						x = math.floor(v181 + 0.5),
						y = math.floor(v202 + 0.5),
						w = math.floor(width9 * scale6 + 0.5),
						h = math.floor(height7 * scale6 + 0.5)
					}
				end

				local itemPanelShapeRipple = ui and ui._itemPanelShapeRipple and ui._itemPanelShapeRipple[v165]

				if itemPanelShapeRipple and itemPanelShapeRipple.t and itemPanelShapeRipple.dur then
					local v204 = (itemPanelShapeRipple.t or 0) - (itemPanelShapeRipple.delay or 0)
					local dur3 = math.max(0, math.min(1, v204 / math.max(0.0001, itemPanelShapeRipple.dur)))

					if v204 >= 0 and dur3 < 1 then
						local v205 = v181 + width9 * scale6 * 0.5
						local v206 = v202 + height7 * scale6 * 0.5
						local impact = itemPanelShapeRipple.impact and 6 or 8
						local v207 = math.floor(dur3 * impact) / impact
						local alphaMaskTintShader5 = M.getAlphaMaskTintShader()

						love.graphics.setShader(alphaMaskTintShader5)
						love.graphics.setBlendMode("add")

						if not itemPanelShapeRipple.impact then
							local v208 = 0.6 * (1 - dur3)

							if v208 > 0 then
								local v209 = scale6 * (1 + v207 * 0.35)

								alphaMaskTintShader5:send("tintColor", {
									0.56,
									0.49,
									0.6,
									v208
								})
								love.graphics.draw(v166, v205, v206, 0, v209, v209, width9 * 0.5, height7 * 0.5)
							end
						else
							local v210 = 0.9 * (1 - dur3) * (1 - dur3)
							local v211 = math.max(0, 1 - dur3 * 1.45)

							if v210 > 0 then
								local v212 = scale6 * (1.04 + v207 * 0.48)

								alphaMaskTintShader5:send("tintColor", {
									0.7,
									0.56,
									0.88,
									v210
								})
								love.graphics.draw(v166, v205, v206, 0, v212, v212, width9 * 0.5, height7 * 0.5)
							end

							if v211 > 0 then
								local v213 = scale6 * (1.02 + v207 * 0.25)

								alphaMaskTintShader5:send("tintColor", {
									0.94,
									0.84,
									1,
									v211
								})
								love.graphics.draw(v166, v205, v206, 0, v213, v213, width9 * 0.5, height7 * 0.5)
							end
						end

						love.graphics.setBlendMode("alpha")
						love.graphics.setShader()
					elseif v204 >= (itemPanelShapeRipple.dur or 0) then
						ui._itemPanelShapeRipple[v165] = nil
					end
				end

				local v214 = scale6
				local itemPanelRipple = ui and ui._itemPanelRipple and ui._itemPanelRipple[v165]

				if itemPanelRipple and itemPanelRipple.t and itemPanelRipple.dur and not itemPanelRipple.done then
					local dur4 = math.max(0, math.min(1, itemPanelRipple.t / math.max(0.0001, itemPanelRipple.dur)))
					local v215 = 10.5
					local v216 = 0.1
					local v217 = 4.2
					local v218 = v216 * math.exp(-v217 * dur4) * math.sin(v215 * dur4)

					v214 = scale6 * (1 + math.max(-0.06, v218))
				end

				if false then
					if not itemPassiveGearIconImage then
						local v219 = "src/sprites/icons/relics icon/item icons/00 gear.png"

						if love.filesystem.getInfo(v219) then
							itemPassiveGearIconImage = love.graphics.newImage(v219)

							itemPassiveGearIconImage:setFilter("nearest", "nearest")
						end
					end

					local v220 = itemPassiveGearIconImage

					if v220 then
						local v221 = {}
						local v222 = width9 * scale6
						local v223 = height7 * scale6
						local v224 = (v221.scale or 1) * scale6
						local width10 = v220:getWidth()
						local height8 = v220:getHeight()
						local v225 = width10 * v224
						local v226 = height8 * v224
						local anchor = v221.anchor or "bottom-center"
						local v227
						local v228

						if anchor == "bottom-center" then
							v227 = v181 + (v222 - v225) * 0.5
							v228 = v202 + v223 - v226
						elseif anchor == "bottom-left" then
							v227 = v181
							v228 = v202 + v223 - v226
						elseif anchor == "bottom-right" then
							v227 = v181 + v222 - v225
							v228 = v202 + v223 - v226
						elseif anchor == "center" then
							v227 = v181 + (v222 - v225) * 0.5
							v228 = v202 + (v223 - v226) * 0.5
						elseif anchor == "top-center" then
							v227 = v181 + (v222 - v225) * 0.5
							v228 = v202
						elseif anchor == "top-left" then
							v227 = v181
							v228 = v202
						elseif anchor == "top-right" then
							v227 = v181 + v222 - v225
							v228 = v202
						else
							v227 = v181 + (v222 - v225) * 0.5
							v228 = v202 + v223 - v226
						end

						local v229 = v227 + (v221.offsetX or 0)
						local v230 = v228 + (v221.offsetY or 0)
						local alpha = v221.alpha or 1

						love.graphics.setColor(1, 1, 1, alpha)
						love.graphics.draw(v220, math.floor(v229 + 0.5), math.floor(v230 + 0.5), v221.rotation or 0, v224, v224)
					end
				end

				love.graphics.setColor(1, 1, 1, 1)

				local v231 = v163 and v163.id and type(v163.id) == "string" and v163.id:sub(1, 6) == "stone_"
				local v232 = v163 and v163.rarity == "U" and not v231
				local rarity = not v231 and v163 and (v163.rarity == "U" or v163.rarity == "R" or v163.rarity == "L")

				require("src.ui.widgets").item_panel_style.apply(_stonePassivePanelShader, v163 and v163.rarity, v231)
				love.graphics.draw(v166, v181, v202, 0, v214, v214)

				if v231 or rarity then
					love.graphics.setShader()
				end

				local itemPanelRipple2 = ui and ui._itemPanelRipple and ui._itemPanelRipple[v165]

				if itemPanelRipple2 and itemPanelRipple2.t and itemPanelRipple2.dur and not itemPanelRipple2.done then
					local dur5 = math.max(0, math.min(1, itemPanelRipple2.t / math.max(0.0001, itemPanelRipple2.dur)))
					local v233 = v181 + width9 * scale6 * 0.5
					local v234 = v202 + height7 * scale6 * 0.5
					local v235 = math.min(width9, height7) * scale6 * 0.3
					local v236 = 3

					love.graphics.setBlendMode("add")

					for i5 = 1, v236 do
						local v237 = dur5 + (i5 - 1) * 0.1

						if v237 <= 1.2 then
							local v238 = v235 + v237 * (width9 * scale6 * 0.55)
							local v239 = math.max(0, 1 - v237)
							local v240 = 1 + (1 - v239) * 2

							love.graphics.setColor(0.85, 0.9, 1, 0.22 * v239)

							for i6 = 0, v240 do
								love.graphics.circle("line", math.floor(v233 + 0.5), math.floor(v234 + 0.5), v238 + i6, 32)
							end
						end
					end

					love.graphics.setBlendMode("alpha")
					love.graphics.setColor(1, 1, 1, 1)
				end

				if okItem and Item and type(Item.getIcon) == "function" then
					local icon2 = Item.getIcon(v163)

					if icon2 then
						local iconScale = v163 and v163.iconScale or icon.scale or 1
						local offsetX = math.floor((icon.offsetX or 0) + 0.5)
						local offsetY = math.floor((icon.offsetY or 0) + 0.5)
						local v241 = v181 + offsetX
						local v242 = v202 + offsetY

						if icon.center then
							local v243 = width9 * scale6
							local width11 = icon2:getWidth() * iconScale

							v241 = v181 + math.floor((v243 - width11) / 2 + 0.5) + offsetX
						end

						love.graphics.setColor(1, 1, 1, 1)

						if v163.key ~= "PeddlersPack" or not require("src.ui.effects").peddlers_pack.packIcon(ui, icon2, v241, v242, iconScale, v167) then
							love.graphics.draw(icon2, v241, v242, 0, iconScale, iconScale)
						end

						if v163.key == "FrontlineArmor" then
							require("src.ui.widgets").item_target_badge.draw(battlefield, loadedAssets, v241, v242, icon2:getWidth() * iconScale, icon2:getHeight() * iconScale, iconScale)
						elseif v163.key == "DemonPact" then
							require("src.ui.widgets").item_target_badge.drawPact(battlefield, loadedAssets, v241, v242, icon2:getWidth() * iconScale, icon2:getHeight() * iconScale, iconScale)
						elseif v163.key == "BrokenPiperMask" then
							require("src.ui.widgets").item_target_badge.drawPiper(battlefield, loadedAssets, v241, v242, icon2:getWidth() * iconScale, icon2:getHeight() * iconScale, iconScale)
						end
					end
				end

				local v244 = false
				local itemPanelCooldown2 = ui and ui._itemPanelCooldown
				local v245 = itemPanelCooldown2 and (itemPanelCooldown2[v165] or itemPanelCooldown2[v163])
				local cooldown = panel.cooldown or {}
				local v246 = battlefield and battlefield.mode == "battle"
				local done = v245 and not v245.done
				local v247 = v163 and v163.id and type(v163.id) == "string" and v163.id:sub(1, 6) == "stone_"

				if done then
					local durSec = math.max(0.0001, v245 and v245.dur or cooldown.durSec or 0)
					local v248 = 1 - math.max(0, math.min(1, (v245 and v245.t or 0) / durSec))
					local baseAlpha = cooldown.baseAlpha or 0.4

					love.graphics.setColor(0, 0, 0, baseAlpha)

					if (v247 or rarity) and _stonePassivePanelShader then
						love.graphics.setShader(_stonePassivePanelShader)
					end

					love.graphics.draw(v166, v181, v202, 0, scale6, scale6)

					if v247 or rarity then
						love.graphics.setShader()
					end

					love.graphics.setColor(1, 1, 1, 1)

					v169 = true
					v244 = true

					local v249 = backgroundItemPanelCooltimeBBox
					local v250 = backgroundItemPanelCooltimeRowSpans

					if v249 and v250 and #v250 > 0 then
						local count = #v250
						local v251 = math.min(count, math.floor(count * v248 + 0.5))

						if v251 > 0 then
							local progressColor = cooldown.progressColor or cooldown.color or {
								0,
								0,
								0,
								1
							}
							local progressAlpha = cooldown.progressAlpha or cooldown.alpha or 0.45

							love.graphics.setColor(progressColor[1] or 0, progressColor[2] or 0, progressColor[3] or 0, progressAlpha)

							local cooltimeOffsetY = panel and panel.cooltimeOffsetY or 0

							for i7 = 1, v251 do
								local v252 = v250[i7]
								local v253 = v252.y
								local v254 = v202 + cooltimeOffsetY + v253 * scale6

								for i8, segment in ipairs(v252.segments) do
									local v255 = v181 + segment.start * scale6
									local v256 = (segment.finish - segment.start + 1) * scale6

									love.graphics.rectangle("fill", v255, v254, v256, scale6)
								end
							end

							love.graphics.setColor(1, 1, 1, 1)
						end
					end
				elseif v247 and v246 then
					local baseAlpha2 = cooldown.baseAlpha or 0.4

					love.graphics.setColor(0, 0, 0, baseAlpha2)

					if (v247 or rarity) and _stonePassivePanelShader then
						love.graphics.setShader(_stonePassivePanelShader)
					end

					love.graphics.draw(v166, v181, v202, 0, scale6, scale6)

					if v247 or rarity then
						love.graphics.setShader()
					end

					love.graphics.setColor(1, 1, 1, 1)

					v169 = true
				end

				if v150 then
					local shadowOffsetX2 = math.floor((panel.shadowOffsetX or 0) + 0.5)
					local shadowOffsetY2 = math.floor((panel.shadowOffsetY or 0) + 0.5)
					local shadow = panel.shadow or {}
					local rarity2 = not v231 and require("src.ui.widgets").item_panel_style.shadows[v163 and v163.rarity] or v232 and backgroundItemPanelShadowUncommonImage or v150

					if v169 then
						local v257

						if not v244 then
							v257 = shadow.greyoutBrightness or 0.7
						else
							v257 = shadow.greyoutBrightnessCooldown or 0.5
						end

						love.graphics.setColor(v257, v257, v257, 1)
					else
						love.graphics.setColor(1, 1, 1, 1)
					end

					if v231 and _stonePassivePanelShader then
						love.graphics.setShader(_stonePassivePanelShader)
					end

					if not v231 then
						require("src.ui.widgets").item_panel_style.applyShadow(_stonePassivePanelShader, v163 and v163.rarity)
					end

					love.graphics.draw(rarity2, v181 + shadowOffsetX2, v203 + shadowOffsetY2, 0, scale6, scale6)

					if v231 or v163 and v163.rarity == "L" then
						love.graphics.setShader()
					end
				end

				require("src.ui.effects").item_activation.draw(ui._itemPanelShapeRipple and ui._itemPanelShapeRipple[v165], v166, v181, v202, v214, M.getAlphaMaskTintShader)
			end
		end

		local peddlersPackBarHover = require("src.ui.effects").peddlers_pack.barHover(ui, v161)

		ui._itemHoverDef = peddlersPackBarHover

		if peddlersPackBarHover then
			ui._itemHoverSource = "inventory"
		end

		if not peddlersPackBarHover and ui._monsterHeadHovered and not ui._shopMode then
			ui._itemHoverDef = require("src.game.machines").hoverDef()
			ui._itemHoverSource = "machine"
		end
	end

	local itemDeleting = ui and ui._itemDeleting

	if itemDeleting and #itemDeleting > 0 and v149 then
		local now6 = love.timer and love.timer.getTime and love.timer.getTime() or 0
		local v258 = 1

		while v258 <= #itemDeleting do
			local v259 = itemDeleting[v258]

			if not v259 then
				v258 = v258 + 1
			else
				if shadowDim then
					local baseAlpha3 = cdCfg and cdCfg.baseAlpha or 0.4
					local v260 = math.max(0, 1 - baseAlpha3 * 1.2)

					love.graphics.setColor(v260, v260, v260, 1)
				else
					love.graphics.setColor(1, 1, 1, 1)
				end

				local v261 = now6 - (v259.lastT or now6)

				v259.lastT = now6
				v259.t = v259.t + v261

				if not (v259.t >= v259.dur) then
					local v262 = v259.t / v259.dur
					local v263 = 40 * (1 - (1 - v262) * (1 - v262) * (1 - v262))
					local v264 = 1
					local scale7 = v259.scale or 1
					local v265 = v259.x
					local v266 = v259.y - v263

					love.graphics.setColor(1, 1, 1, v264)
					require("src.ui.widgets").item_panel_style.apply(_stonePassivePanelShader, v259.def and v259.def.rarity)
					love.graphics.draw(v149, v265, v266, 0, scale7, scale7)
					love.graphics.setShader()

					local okItem2, Item2 = pcall(require, "src.game.item")

					if okItem2 and Item2 and type(Item2.getIcon) == "function" then
						local icon3 = Item2.getIcon(v259.def)

						if icon3 then
							local icon4 = ui and ui.itemInventory and ui.itemInventory.icon or {}
							local iconScale2 = v259.def and v259.def.iconScale or icon4.scale or 1
							local offsetX2 = math.floor((icon4.offsetX or 0) + 0.5)
							local offsetY2 = math.floor((icon4.offsetY or 0) + 0.5)
							local v267 = v265 + offsetX2
							local v268 = v266 + offsetY2
							local width12 = v149:getWidth()

							if icon4.center then
								local v269 = width12 * scale7
								local width13 = icon3:getWidth() * iconScale2

								v267 = v265 + math.floor((v269 - width13) / 2 + 0.5) + offsetX2
							end

							love.graphics.setColor(1, 1, 1, v264)
							love.graphics.draw(icon3, v267, v268, 0, iconScale2, iconScale2)
						end
					end

					v258 = v258 + 1
				else
					table.remove(itemDeleting, v258)
				end
			end
		end

		love.graphics.setColor(1, 1, 1, 1)
	end

	if Render and Render.drawBattlefieldSectionIcons and lastLayout and lastLayout.right then
		Render.drawBattlefieldSectionIcons(ui, lastLayout.right, loadedAssets)
	end

	fn122(backgroundMainPaperFrontImage)

	if ui and (ui._shopMode or ui._stoneMode) then
		if ui._stoneMode then
			ui._stoneT = (ui._stoneT or 0) + love.timer.getDelta()

			if backgroundStoneQuestBackgroundImage then
				fn122(backgroundStoneQuestBackgroundImage)
			end
		else
			ui._stoneT = nil

			if backgroundShopBackgroundImage then
				fn122(backgroundShopBackgroundImage)
			end

			if backgroundShopInvenBackgroundImage then
				if not ui or not ui._deleteMode then
					love.graphics.setColor(1, 1, 1, 1)
				else
					love.graphics.setColor(0.5, 0.5, 0.5, 1)
				end

				local v270 = backgroundShopInvenBackgroundImage
				local width14 = v270:getWidth()
				local height9 = v270:getHeight()

				if width14 > 0 and height9 > 0 then
					if width14 == ui.virtual.W and height9 == ui.virtual.H then
						love.graphics.draw(v270, 0, 0)
					else
						local v271 = ui.virtual.W / width14
						local v272 = ui.virtual.H / height9

						love.graphics.draw(v270, 0, 0, 0, v271, v272)
					end
				end

				love.graphics.setColor(1, 1, 1, 1)
			end

			if Render and Render.drawShopKeeper then
				Render.drawShopKeeper(ui)
			end

			if backgroundShopInfoBackgroundImage then
				fn122(backgroundShopInfoBackgroundImage)
			end
		end
	end

	if ui then
		ui._classSelectHighResOverlay = battlefield and battlefield.classSelect and true or nil
	end

	fn95(v92.right)

	if ui and ui._deferSlotBookTooltip then
		ui._deferSlotBookTooltip()

		ui._deferSlotBookTooltip = nil
	end

	fn62()

	local classSelect = battlefield and battlefield.classSelect
	local stoneMode = ui and ui._stoneMode

	if (classSelect or stoneMode) and loadedAssets and loadedAssets.ui and loadedAssets.ui.classTitle and (not ui or not ui._classSelectHighResOverlay) then
		local classTitleFade = ui and ui.classTitleFade or {
			startAlpha = 0,
			dur = 0.15
		}
		local v273 = classSelect and battlefield.classSelect.t or stoneMode and (ui._stoneT or 0.5) or 0
		local dur6 = classTitleFade.dur or 0.5

		if dur6 <= 0 then
			dur6 = 0.0001
		end

		local v274 = math.min(1, v273 / dur6)

		local function fn127(a1)
			return 1 - (1 - a1) * (1 - a1) * (1 - a1)
		end

		if classTitleFade.ease == "outCubic" then
			local v275 = fn127(v274)
		end

		local v276 = 1
		local classTitle = loadedAssets.ui.classTitle

		if classTitle then
			local width15 = classTitle:getWidth()
			local height10 = classTitle:getHeight()

			if width15 > 0 and height10 > 0 then
				love.graphics.setColor(1, 1, 1, v276)

				local classTitleBounds = loadedAssets.ui.classTitleBounds
				local classTitleQuad = loadedAssets.ui.classTitleQuad

				if classTitleBounds and classTitleQuad and ui and ui.virtual then
					local v277 = ui.virtual.W / classTitleBounds.iw
					local v278 = ui.virtual.H / classTitleBounds.ih
					local currentGameLang = _G.currentGameLang or "ko"
					local v279 = stoneMode and Language.getText("stone_panel_title", currentGameLang) or Language.getText(classSelect and classSelect.titleKey or "class_promotion", currentGameLang)
					local TitlePlaque = require("src.ui.widgets").title_plaque

					TitlePlaque.draw(classTitle, classTitleQuad, classTitleBounds, v277, v278, TitlePlaque.fit(v279, ui.fontTitle or love.graphics.getFont(), currentGameLang))
				elseif ui and ui.virtual and width15 == ui.virtual.W and height10 == ui.virtual.H then
					love.graphics.draw(classTitle, 0, 0)
				else
					local v280 = (ui and ui.virtual and ui.virtual.W or width15) / width15
					local v281 = (ui and ui.virtual and ui.virtual.H or height10) / height10

					love.graphics.draw(classTitle, 0, 0, 0, v280, v281)
				end

				love.graphics.setColor(1, 1, 1, 1)
			end
		end

		local classTitleBounds2 = loadedAssets.ui.classTitleBounds
		local v282 = ui

		if classTitleBounds2 and v282 and v282.virtual then
			local v283 = v282.virtual.W
			local v284 = v282.virtual.H
			local iw2 = classTitleBounds2.iw
			local ih2 = classTitleBounds2.ih

			if iw2 > 0 and ih2 > 0 then
				local v285 = v283 / iw2
				local v286 = v284 / ih2
				local v287 = math.floor(classTitleBounds2.x * v285 + 0.5)
				local v288 = math.floor(classTitleBounds2.y * v286 + 0.5)
				local v289 = math.floor(classTitleBounds2.w * v285 + 0.5)
				local v290 = math.floor(classTitleBounds2.h * v286 + 0.5)
				local classTitleText = v282.classTitleText or {}
				local insetPx = math.max(0, classTitleText.insetPx or 0)
				local v291 = v287 + insetPx
				local v292 = v288 + insetPx
				local v293 = math.max(1, v289 - insetPx * 2)
				local v294 = math.max(1, v290 - insetPx * 2)
				local fontTitle = v282.fontTitle or love.graphics.getFont()

				if fontTitle then
					love.graphics.setFont(fontTitle)
				end

				local titleKey = classSelect and classSelect.titleKey or "class_promotion"
				local v295 = stoneMode and Language.getText("stone_panel_title", _G.currentGameLang or "ko") or Language.getText(titleKey, _G.currentGameLang or "ko")
				local v296 = fontTitle and fontTitle:getWidth(v295) or 0
				local v297 = fontTitle and fontTitle:getHeight() or 0
				local maxWidthPadPx = math.max(0, classTitleText.maxWidthPadPx or 0)
				local v298 = 1

				if classTitleText.scaleOverride and classTitleText.scaleOverride > 0 then
					v298 = classTitleText.scaleOverride
				elseif fontTitle then
					local v299, v300, v301 = require("src.ui.widgets").title_plaque.fit(v295, fontTitle, _G.currentGameLang or "ko")

					if v300 ~= fontTitle then
						local v302

						v302, v298 = v300, v301

						love.graphics.setFont(v302)

						v296, v297 = v302:getWidth(v295), v302:getHeight()
					end
				end

				local v303

				if classTitleText.align == "left" then
					v303 = v291 + maxWidthPadPx / 2
				elseif classTitleText.align == "right" then
					v303 = v291 + v293 - maxWidthPadPx / 2 - v296 * v298
				else
					v303 = v291 + math.floor((v293 - v296 * v298) / 2 + 0.5)
				end

				local v304 = v292 + math.floor((v294 - v297 * v298) / 2 + 0.5)
				local v305 = v303 + math.floor((classTitleText.offsetX or 0) + 0.5)
				local v306 = v304 + math.floor((classTitleText.offsetY or 0) + (classTitleText.baselineShiftPx or 0) + 0.5)
				local outline = classTitleText.outline or {}
				local color7 = outline.color or {
					0,
					0,
					0,
					1
				}
				local thicknessPx = math.max(1, outline.thicknessPx or 1)
				local passes = math.max(1, outline.passes or 4)
				local diagonal = outline.diagonal or false

				love.graphics.setColor(color7[1], color7[2], color7[3], (color7[4] or 1) * v276)

				local function fn128(thicknessPx3, thicknessPx4)
					love.graphics.print(v295, v305 + thicknessPx3, v306 + thicknessPx4, 0, v298, v298)
				end

				fn128(-thicknessPx, 0)
				fn128(thicknessPx, 0)
				fn128(0, -thicknessPx)
				fn128(0, thicknessPx)

				if diagonal then
					fn128(-thicknessPx, -thicknessPx)
					fn128(thicknessPx, thicknessPx)
					fn128(-thicknessPx, thicknessPx)
					fn128(thicknessPx, -thicknessPx)
				end

				local color8 = classTitleText.color or {
					1,
					1,
					1,
					1
				}

				love.graphics.setColor(color8[1], color8[2], color8[3], (color8[4] or 1) * v276)
				love.graphics.print(v295, v305, v306, 0, v298, v298)
				love.graphics.setColor(1, 1, 1, 1)
			end
		end

		if ui and ui.classSelectHoverPreview and tooltip and tooltip.drawCustom then
			local classSelectHoverPreview = ui.classSelectHoverPreview
			local assets = battlefield.assets
			local v307 = assets

			if assets then
				local v308 = {}

				for k2, v2 in pairs(assets) do
					v308[k2] = v2
				end

				local tooltipStatIcons = assets.tooltipStatIcons or {}
				local tooltipStatIconsClassCard = assets.tooltipStatIconsClassCard
				local v309 = {}

				for k3, v3 in pairs(tooltipStatIcons) do
					v309[k3] = v3
				end

				if tooltipStatIconsClassCard then
					for k4, v4 in pairs(tooltipStatIconsClassCard) do
						v309[k4] = v4
					end
				end

				v308.tooltipStatIcons = v309
				v307 = v308
			end

			tooltip:drawCustom(classSelectHoverPreview.title, classSelectHoverPreview.iconSym, classSelectHoverPreview.items, classSelectHoverPreview.anchorX, classSelectHoverPreview.anchorY, {
				assets = v307
			})

			ui.classSelectHoverPreview = nil
		end
	end

	local active8 = ui and ui._coreSelect and ui._coreSelect.active
	local v310 = false
	local active9 = battlefield and battlefield.imprintModal and battlefield.imprintModal.active

	if tooltip and tooltip.mouseX and tooltip.mouseY and battlefield and battlefield.mode ~= "battle" and not battlefield.classSelect and (not ui or not ui._tutorialBlockNonSlot or not not ui._tutorialAllowFiremanHover) and (not ui or not ui.pauseOverlayState or not ui.pauseOverlayState.active) and (not ui or not ui._shopMode and not ui._stoneMode) and (not ui or not ui._stoneActivated or not ui._stoneActivated.active) and not active8 and not active9 then
		local mouseX6 = tooltip.mouseX
		local mouseY6 = tooltip.mouseY

		v310 = s34(mouseX6, mouseY6) or s35(mouseX6, mouseY6)
	end

	if v310 and loadedAssets and loadedAssets.ui and loadedAssets.ui.firemanBackground then
		local v311 = s32()

		if v311 then
			local scaleStep = math.max(1, math.floor(ui and ui.fireman and ui.fireman.scaleStep or 2))
			local shadowExtraPx = math.max(0, math.floor(ui and ui.fireman and ui.fireman.shadowExtraPx or 8))
			local v312 = math.floor(v311.x - scaleStep + 0.5)
			local v313 = math.floor(v311.y - scaleStep + 0.5)
			local v314 = v311.w + scaleStep * 2
			local v315 = v311.h + scaleStep * 2 + shadowExtraPx

			love.graphics.setScissor(v312, v313, v314, v315)

			local jx = ui and ui.firemanShake and ui.firemanShake.jx or 0
			local v316 = 1
			local right2 = lastLayout and lastLayout.right

			if right2 and loadedAssets and loadedAssets.units then
				local v317 = 32
				local scale8 = math.floor(10 * ui.scale)
				local v318 = right2.w - scale8 * 2
				local v319 = right2.h - scale8 * 2 - math.floor(22 * ui.scale)
				local v320

				if ui.battle and ui.battle.allySize32 and ui.battle.allySize32 > 0 then
					v320 = math.max(v317, math.floor(ui.battle.allySize32 / v317) * v317)
				else
					local v321 = math.floor(math.min(v318, v319) * 0.12 * (ui.battle and ui.battle.unitScale or 1))

					v320 = v317 * math.max(1, math.ceil(v321 / v317))
				end

				local MiniSwordMan = loadedAssets.units.MiniSwordMan or loadedAssets.units.MiniArcherMan or loadedAssets.units.MiniSpearMan
				local frameW2 = MiniSwordMan and MiniSwordMan.frameW or v317

				v316 = math.max(1, v320 / math.max(1, frameW2))
			end

			local btnHoverOutlineShader2 = M.getBtnHoverOutlineShader()

			love.graphics.setShader(btnHoverOutlineShader2)

			local firemanBackground = loadedAssets.ui.firemanBackground
			local width16 = firemanBackground:getWidth()
			local height11 = firemanBackground:getHeight()
			local v322 = 1
			local v323 = 1

			btnHoverOutlineShader2:send("texelStep", {
				1 / (width16 * v322),
				1 / (height11 * v323)
			})
			btnHoverOutlineShader2:send("outlineColor", {
				0.9294117647058824,
				0.9019607843137255,
				0.9529411764705882,
				1
			})
			btnHoverOutlineShader2:send("threshold", 0.01)
			btnHoverOutlineShader2:send("radiusPx", v316)
			love.graphics.setColor(1, 1, 1, 1)

			local v324 = false

			if battlefield and ui and ui.maxUnit and (battlefield.getOwnedUnitCount and battlefield:getOwnedUnitCount() or 0) > 5 + (Upgrade.getMaxUnitBonus and Upgrade.getMaxUnitBonus() or 0) then
				v324 = true
			end

			if v324 then
				local v325
				local v326

				if ui._firemanBounds then
					v325, v326 = math.floor(ui._firemanBounds.cx), math.floor(ui._firemanBounds.cy)
				else
					v325, v326 = math.floor(width16 * 0.5), math.floor(height11 * 0.5)
				end

				local now7 = love.timer.getTime()
				local v327 = 1
				local v328 = 0.06
				local v329 = 10
				local v330 = v327 + math.sin(now7 * v329) * v328

				love.graphics.draw(firemanBackground, math.floor(jx + v325), math.floor(v326), 0, v330, v330, v325, v326)
			else
				love.graphics.draw(firemanBackground, jx, 0, 0, v322, v323)
			end

			love.graphics.setShader()
			love.graphics.setScissor()
		end
	end

	fn9(true)
	love.graphics.clear(0, 0, 0, 1)
	love.graphics.setColor(1, 1, 1, 1)
	love.graphics.push()
	love.graphics.translate(screenOffsetX, screenOffsetY)
	love.graphics.scale(screenScaleX or screenScale, screenScaleY or screenScale)

	if startShake and startShake.active and require("src.ui.screen").shake.enabled() then
		local v331 = math.max(0, math.min(1, (startShake.t or 0) / (startShake.dur or 0.2)))
		local v332 = (startShake.amp or 1.5) * (1 - v331)
		local roll = math.floor((love.math.random() - 0.5) * 2 * v332)
		local roll2 = math.floor((love.math.random() - 0.5) * 2 * v332)

		love.graphics.translate(roll, roll2)
	end

	if screenLineShake and screenLineShake.active and require("src.ui.screen").shake.enabled() then
		love.graphics.translate(screenLineShake.x or 0, screenLineShake.y or 0)
	end

	local v333 = s12
	local v334 = screenScaleX or screenScale or 1
	local v335 = screenScaleY or screenScale or 1
	local v336 = ui and ui.virtual and ui.virtual.W or canvas:getWidth()
	local v337 = ui and ui.virtual and ui.virtual.H or canvas:getHeight()
	local v338 = v333 / math.max(v334, 0.0001)
	local v339 = v333 / math.max(v335, 0.0001)

	if (startShake and startShake.active or screenLineShake and screenLineShake.active) and require("src.ui.screen").shake.enabled() then
		local v340 = screenLineShake or {}

		GameplayCanvas.drawShakeEdges(canvas, 2 + math.ceil(math.max(math.abs(v340.x or 0), math.abs(v340.y or 0))) + math.ceil(v338))
	elseif ((screenOffsetX or 0) + v336 * v334) % 1 > 0.001 or ((screenOffsetY or 0) + v337 * v335) % 1 > 0.001 then
		GameplayCanvas.drawEdgeSeams(canvas)
	end

	love.graphics.draw(canvas, -v338, -v339, 0, (v336 + v338 * 2) / v336, (v337 + v339 * 2) / v337)
	require("src.ui.effects").soul_backflow_impact.drawScreen(battlefield, ui.virtual.W, ui.virtual.H)
	require("src.ui.effects").doom_dragon_fx.drawScreen(battlefield, ui.virtual.W, ui.virtual.H)

	if (not battlefield or not battlefield.classSelect) and _G.Render2 and _G.Render2.drawDpsTitleOverlay then
		_G.Render2.drawDpsTitleOverlay(ui)
	end

	if ui and ui._itemInfoOverlayLate then
		love.graphics.push("all")
		ui._itemInfoOverlayLate()
		love.graphics.pop()

		ui._itemInfoOverlayLate = nil
	end

	local right3 = lastLayout and lastLayout.right

	if battlefield and battlefield.classSelect and Render and Render.drawClassSelectionModal and ui and right3 and loadedAssets then
		local Shadow = require("src.ui.widgets").shadow
		local shadow2 = ui and ui.battle and ui.battle.shadow or {}
		local v341 = {}
		local v342 = {}

		local function fn129(a1)
			if not a1 then
				return 16
			end

			local image2 = tostring(a1.image)
			local v696 = v342[image2]

			if v696 then
				return v696
			end

			local v697

			if not a1.bounds or not a1.bounds.idle or not a1.bounds.idle[1] or not a1.bounds.idle[1].w then
				for k5, v695 in pairs(a1.bounds or {}) do
					if type(v695) == "table" and v695[1] and v695[1].w then
						v697 = v695[1].w

						break
					end
				end
			else
				v697 = a1.bounds.idle[1].w
			end

			v697 = v697 or a1.frameW or 16
			v342[image2] = v697

			return v697
		end

		local function fn130(a1)
			if not a1 then
				return 11, 7
			end

			local image2 = tostring(a1.image)
			local v695 = v341[image2]

			if v695 then
				return v695.w, v695.h
			end

			local v696 = fn129(a1)
			local widthMul = shadow2.widthMul or 0.75
			local weight2 = math.floor(v696 * widthMul + 0.5)

			if shadow2.minWidthPx then
				weight2 = math.max(weight2, shadow2.minWidthPx)
			end

			if shadow2.maxWidthPx and shadow2.maxWidthPx > 0 then
				weight2 = math.min(weight2, shadow2.maxWidthPx)
			end

			if weight2 % 2 == 0 then
				if shadow2.maxWidthPx and not (weight2 + 1 <= shadow2.maxWidthPx) then
					weight2 = math.max(1, weight2 - 1)
				else
					weight2 = weight2 + 1
				end
			end

			if weight2 < 1 then
				weight2 = 1
			end

			local v697 = math.floor(weight2 * (shadow2.heightRatio or 0.4) + 0.5)

			if shadow2.minHeightPx then
				v697 = math.max(v697, shadow2.minHeightPx)
			end

			if shadow2.maxHeightPx and shadow2.maxHeightPx > 0 then
				v697 = math.min(v697, shadow2.maxHeightPx)
			end

			if v697 % 2 == 0 then
				if shadow2.maxHeightPx and not (v697 + 1 <= shadow2.maxHeightPx) then
					v697 = math.max(1, v697 - 1)
				else
					v697 = v697 + 1
				end
			end

			if v697 < 1 then
				v697 = 1
			end

			local v698 = {
				w = weight2,
				h = v697
			}

			v341[image2] = v698

			return weight2, v697
		end

		local function fn131(a1, a2, a3, a4, a5, a6)
			if not a1 or not a2 or a2 <= 0 then
				return
			end

			local strength = a5 and (shadow2.dyingStrength or shadow2.strength or 0.9) or shadow2.strength or 0.9

			if a6 then
				strength = strength * a6
			end

			local yOffsetPx = shadow2.yOffsetPx or 0
			local v695, v696 = fn130(a1)

			Shadow.draw(a3, a4 + yOffsetPx, v695, v696, a2, strength)
		end

		love.graphics.push("all")
		Render.drawClassSelectionModal(ui, right3, battlefield, loadedAssets, right3.x, right3.y, right3.w, right3.h, fn131)

		if ui._deferCoreScrollShadow and ui._deferCoreScrollShadow.image then
			love.graphics.setColor(1, 1, 1, 1)
			love.graphics.draw(ui._deferCoreScrollShadow.image, 0, 0)

			ui._deferCoreScrollShadow = nil
		end

		if ui._deferCoreScroll and ui._deferCoreScroll.image then
			love.graphics.setColor(1, 1, 1, 1)
			love.graphics.draw(ui._deferCoreScroll.image, 0, 0)

			ui._deferCoreScroll = nil
		end

		love.graphics.pop()
	end

	local v343 = scrollIntroAnim
	local scrollIntroAnim2 = loadedAssets and loadedAssets.ui and loadedAssets.ui.scrollIntroAnim

	if v343 and scrollIntroAnim2 and (v343.slideState == "slide" or v343.slideState == "done") then
		local image = scrollIntroAnim2.image
		local frameW3 = scrollIntroAnim2.frameW
		local frameH2 = scrollIntroAnim2.frameH
		local quads2 = scrollIntroAnim2.quads
		local v344 = (v343.frame or 0) + 1

		if v344 < 1 then
			v344 = 1
		end

		local frameCount = scrollIntroAnim2.frameCount or 1

		if frameCount < v344 then
			v344 = frameCount
		end

		local v345 = quads2 and quads2[v344]

		if image and v345 then
			local scrollIntroAnim3 = ui and ui.scrollIntroAnim
			local scale9 = scrollIntroAnim3 and scrollIntroAnim3.scale or 1
			local v346 = ui and ui.virtual and ui.virtual.W or 640
			local v347 = ui and ui.virtual and ui.virtual.H or 360
			local v348 = math.floor((v346 - frameW3 * scale9) * 0.5 + 0.5)
			local v349 = math.floor((v347 - frameH2 * scale9) * 0.5 + 0.5)
			local v350 = scrollIntroAnim3 and scrollIntroAnim3.x ~= nil and scrollIntroAnim3.x or v348
			local v351 = (scrollIntroAnim3 and scrollIntroAnim3.y ~= nil and scrollIntroAnim3.y or v349) + (v343.slideY or 0)

			love.graphics.setShader()
			love.graphics.setColor(1, 1, 1, 1)

			local v352 = 1
			local v353 = 1
			local tickImpactT = v343.tickImpactT or -1
			local squashT = v343.squashT or -1
			local v354
			local v355
			local v356
			local v357
			local v358
			local v359

			if not (tickImpactT >= 0) or not (squashT < 0) and not (squashT < tickImpactT) then
				v354 = love.timer.getTime() - squashT
				v358 = 0.85
				v355 = 3.5
				v356 = 1.4
				v359 = -0.15
			else
				v354 = love.timer.getTime() - tickImpactT
				v358 = 0.1
				v355 = 28
				v356 = 0
				v359 = 0.15
			end

			if (squashT >= 0 or tickImpactT >= 0) and v354 < v358 then
				if v356 == 0 then
					v352 = 1 + v359 * math.exp(-v355 * v354)
					v353 = 1 / math.max(v352, 0.1)
				else
					v353 = 1 + v359 * math.exp(-v355 * v354) * math.cos(v356 * 2 * math.pi * v354)
					v352 = 1 / math.max(v353, 0.1)
				end
			end

			local v360 = v350 + frameW3 * scale9 * 0.5
			local v361 = v351 + frameH2 * scale9 * 0.5
			local v362, v363 = fn65()

			love.graphics.push()
			love.graphics.translate(v360, v361)
			love.graphics.scale(v352 * v362, v353 * v362)
			love.graphics.setColor(1, 1, 1, v363)
			love.graphics.draw(image, v345, -frameW3 * scale9 * 0.5, -frameH2 * scale9 * 0.5, 0, scale9, scale9)
			love.graphics.pop()
			love.graphics.setColor(1, 1, 1, 1)

			local label = scrollIntroAnim3 and scrollIntroAnim3.label
			local spinCountdown = tostring(v343.spinCountdown or 0)

			if label and spinCountdown ~= "" and v343.done then
				local m6x11 = loadedAssets and loadedAssets.ui and loadedAssets.ui.m6x11
				local spinCountdown2 = v343.spinCountdown or 0
				local v364 = spinCountdown2 <= 0
				local scale10 = label.scale or 2
				local v365 = spinCountdown2 <= (label.urgentThreshold or 2) and spinCountdown2 > 0
				local v366 = false
				local v367 = 0

				if v365 then
					local pulseFreq = label.pulseFreq or 1.6
					local pulseAmp = label.pulseAmp or 0.22
					local pulseCount = label.pulseCount or 3
					local pulseStartT = v343.pulseStartT or -1

					if pulseStartT >= 0 then
						local now8 = love.timer.getTime() - pulseStartT

						if now8 < pulseCount / pulseFreq then
							local v368 = 0.5 - 0.5 * math.cos(now8 * pulseFreq * 2 * math.pi)

							scale10 = scale10 * (1 + pulseAmp * v368)
							v366 = true
							v367 = v368
						end
					end
				end

				local v369 = frameW3 * scale9
				local v370 = frameH2 * scale9
				local v371 = math.floor(v350 + v369 * 0.5 + (label.offsetX or 0) + 0.5)
				local v372 = math.floor(v351 + v370 * 0.5 + (label.offsetY or 0) + 0.5)
				local color9 = label.color or {
					0.4235294118,
					0.2980392157,
					0.168627451,
					1
				}
				local urgentColor = label.urgentColor or color9
				local v373

				if v366 then
					local v374 = v367

					v373 = {
						color9[1] + (urgentColor[1] - color9[1]) * v374,
						color9[2] + (urgentColor[2] - color9[2]) * v374,
						color9[3] + (urgentColor[3] - color9[3]) * v374,
						(color9[4] or 1) + ((urgentColor[4] or 1) - (color9[4] or 1)) * v374
					}
				else
					v373 = color9
				end

				if v364 then
					v373 = label.completeColor or urgentColor
				end

				love.graphics.setColor(v373[1], v373[2], v373[3], (v373[4] or 1) * v363)

				if v364 then
					local v375 = {
						{
							-4,
							0
						},
						{
							-3,
							1
						},
						{
							-2,
							2
						},
						{
							-1,
							3
						},
						{
							0,
							2
						},
						{
							1,
							1
						},
						{
							2,
							0
						},
						{
							3,
							-1
						},
						{
							4,
							-2
						}
					}

					love.graphics.push()
					love.graphics.translate(v371 + (label.completeOffsetX or -1), v372)
					love.graphics.scale(scale10 * v352 * v362, scale10 * v353 * v362)

					for i9 = 1, #v375 do
						local v376 = v375[i9]

						love.graphics.rectangle("fill", v376[1], v376[2], 2, 2)
					end

					love.graphics.pop()
				elseif m6x11 then
					local letterSpacing = label.letterSpacing or 0
					local v377, v378 = m6x11:measure(spinCountdown, {
						scale = 1,
						spacing = letterSpacing
					})
					local v379 = -math.floor(v377 * 0.5 + 0.5)
					local v380 = -math.floor(v378 * 0.5 + 0.5)
					local v381 = 1
					local countupAnim = v343.countupAnim

					if countupAnim and countupAnim.stampT and countupAnim.stampT >= 0 then
						local now9 = love.timer.getTime() - countupAnim.stampT
						local v382 = 0.3

						if now9 < v382 then
							local v383 = 0.4

							if not (now9 < v382 * v383) then
								local v384 = (now9 - v382 * v383) / (v382 * (1 - v383))

								v381 = 1.7 - 0.7 * (1 - (1 - v384) * (1 - v384))
							else
								v381 = 1 + 0.7 * (now9 / (v382 * v383))
							end
						else
							countupAnim.stampT = -1
							countupAnim.countupAnim = nil
							v343.countupAnim = nil
							v343.squashT = love.timer.getTime()
						end
					end

					love.graphics.push()
					love.graphics.translate(v371, v372)
					love.graphics.scale(scale10 * v352 * v381 * v362, scale10 * v353 * v381 * v362)
					m6x11:draw(spinCountdown, v379, v380, {
						scale = 1,
						spacing = letterSpacing
					})
					love.graphics.pop()
				end

				love.graphics.setColor(1, 1, 1, 1)
			end
		end
	end

	drawDeferredCoreSelectIcon()
	fn68()

	if battlefield and battlefield.classSelect and loadedAssets and loadedAssets.ui and loadedAssets.ui.classTitle then
		local classTitleFade2 = ui and ui.classTitleFade or {
			startAlpha = 0,
			dur = 0.15
		}
		local v385 = battlefield.classSelect and battlefield.classSelect.t or 0
		local dur7 = classTitleFade2.dur or 0.5

		if dur7 <= 0 then
			dur7 = 0.0001
		end

		local v386 = math.min(1, v385 / dur7)

		local function fn132(a1)
			return 1 - (1 - a1) * (1 - a1) * (1 - a1)
		end

		if classTitleFade2.ease == "outCubic" then
			local v387 = fn132(v386)
		end

		local v388 = 1
		local classTitle2 = loadedAssets.ui.classTitle

		if classTitle2 then
			local width17 = classTitle2:getWidth()
			local height12 = classTitle2:getHeight()

			if width17 > 0 and height12 > 0 then
				love.graphics.setColor(1, 1, 1, v388)

				local classTitleBounds3 = loadedAssets.ui.classTitleBounds
				local classTitleQuad2 = loadedAssets.ui.classTitleQuad

				if classTitleBounds3 and classTitleQuad2 and ui and ui.virtual then
					local v389 = ui.virtual.W / classTitleBounds3.iw
					local v390 = ui.virtual.H / classTitleBounds3.ih
					local currentGameLang2 = _G.currentGameLang or "ko"
					local text = Language.getText(battlefield.classSelect.titleKey or "class_promotion", currentGameLang2)
					local TitlePlaque2 = require("src.ui.widgets").title_plaque

					TitlePlaque2.draw(classTitle2, classTitleQuad2, classTitleBounds3, v389, v390, TitlePlaque2.fit(text, ui.fontTitle or love.graphics.getFont(), currentGameLang2))
				elseif ui and ui.virtual and width17 == ui.virtual.W and height12 == ui.virtual.H then
					love.graphics.draw(classTitle2, 0, 0)
				else
					local v391 = (ui and ui.virtual and ui.virtual.W or width17) / width17
					local v392 = (ui and ui.virtual and ui.virtual.H or height12) / height12

					love.graphics.draw(classTitle2, 0, 0, 0, v391, v392)
				end

				love.graphics.setColor(1, 1, 1, 1)
			end
		end

		local classTitleBounds4 = loadedAssets.ui.classTitleBounds
		local v393 = ui

		if classTitleBounds4 and v393 and v393.virtual then
			local v394 = v393.virtual.W
			local v395 = v393.virtual.H
			local iw3 = classTitleBounds4.iw
			local ih3 = classTitleBounds4.ih

			if iw3 > 0 and ih3 > 0 then
				local v396 = v394 / iw3
				local v397 = v395 / ih3
				local v398 = math.floor(classTitleBounds4.x * v396 + 0.5)
				local v399 = math.floor(classTitleBounds4.y * v397 + 0.5)
				local v400 = math.floor(classTitleBounds4.w * v396 + 0.5)
				local v401 = math.floor(classTitleBounds4.h * v397 + 0.5)
				local classTitleText2 = v393.classTitleText or {}
				local insetPx2 = math.max(0, classTitleText2.insetPx or 0)
				local v402 = v398 + insetPx2
				local v403 = v399 + insetPx2
				local v404 = math.max(1, v400 - insetPx2 * 2)
				local v405 = math.max(1, v401 - insetPx2 * 2)
				local fontTitle2 = v393.fontTitle or love.graphics.getFont()

				if fontTitle2 then
					love.graphics.setFont(fontTitle2)
				end

				local titleKey2 = battlefield.classSelect.titleKey or "class_promotion"
				local text2 = Language.getText(titleKey2, _G.currentGameLang or "ko")
				local v406 = fontTitle2 and fontTitle2:getWidth(text2) or 0
				local v407 = fontTitle2 and fontTitle2:getHeight() or 0
				local maxWidthPadPx2 = math.max(0, classTitleText2.maxWidthPadPx or 0)
				local v408 = 1

				if classTitleText2.scaleOverride and classTitleText2.scaleOverride > 0 then
					v408 = classTitleText2.scaleOverride
				elseif fontTitle2 then
					local v409, v410, v411 = require("src.ui.widgets").title_plaque.fit(text2, fontTitle2, _G.currentGameLang or "ko")

					if v410 ~= fontTitle2 then
						local v412

						v412, v408 = v410, v411

						love.graphics.setFont(v412)

						v406, v407 = v412:getWidth(text2), v412:getHeight()
					end
				end

				local v413

				if classTitleText2.align == "left" then
					v413 = v402 + maxWidthPadPx2 / 2
				elseif classTitleText2.align == "right" then
					v413 = v402 + v404 - maxWidthPadPx2 / 2 - v406 * v408
				else
					v413 = v402 + math.floor((v404 - v406 * v408) / 2 + 0.5)
				end

				local v414 = v403 + math.floor((v405 - v407 * v408) / 2 + 0.5)
				local v415 = v413 + math.floor((classTitleText2.offsetX or 0) + 0.5)
				local v416 = v414 + math.floor((classTitleText2.offsetY or 0) + (classTitleText2.baselineShiftPx or 0) + 0.5)
				local outline2 = classTitleText2.outline or {}
				local color10 = outline2.color or {
					0,
					0,
					0,
					1
				}
				local thicknessPx2 = math.max(1, outline2.thicknessPx or 1)
				local diagonal2 = outline2.diagonal or false

				love.graphics.setColor(color10[1], color10[2], color10[3], (color10[4] or 1) * v388)

				local function fn133(thicknessPx3, thicknessPx4)
					love.graphics.print(text2, v415 + thicknessPx3, v416 + thicknessPx4, 0, v408, v408)
				end

				fn133(-thicknessPx2, 0)
				fn133(thicknessPx2, 0)
				fn133(0, -thicknessPx2)
				fn133(0, thicknessPx2)

				if diagonal2 then
					fn133(-thicknessPx2, -thicknessPx2)
					fn133(thicknessPx2, thicknessPx2)
					fn133(-thicknessPx2, thicknessPx2)
					fn133(thicknessPx2, -thicknessPx2)
				end

				local color11 = classTitleText2.color or {
					1,
					1,
					1,
					1
				}

				love.graphics.setColor(color11[1], color11[2], color11[3], (color11[4] or 1) * v388)
				love.graphics.print(text2, v415, v416, 0, v408, v408)
				love.graphics.setColor(1, 1, 1, 1)
			end
		end
	end

	require("src.ui.flow").awakening.draw(ui, battlefield)

	if battlefield and battlefield.classSelect and _G.Render2 and lastLayout and lastLayout.right then
		love.graphics.push("all")
		_G.Render2.drawDpsButton(ui, lastLayout.right, loadedAssets, ui._shopMode, ui._stoneMode, battlefield)
		_G.Render2.drawDpsTitleOverlay(ui)
		love.graphics.pop()
	end

	if ui._victorySprite and ui._victorySprite.active and loadedAssets and loadedAssets.ui and loadedAssets.ui.victory and not ui._shopMode and not ui._stoneMode then
		local victorySprite = ui._victorySprite
		local victory = loadedAssets.ui.victory
		local victorySprite2 = ui and ui.victorySprite or ui and ui.unitSpawnBanner or {}
		local right4 = lastLayout and lastLayout.right
		local v417
		local v418
		local v419 = right4 and right4.x + right4.w * 0.5 or ui.virtual.W * 0.5
		local v420 = math.floor(v419 + (victorySprite2.offsetX or 0) + 0.5)
		local v421 = math.floor((right4 and right4.y or 0) + (victorySprite2.offsetY or 60) + 0.5)
		local v422 = 1
		local elapsed3 = victorySprite.t or 0
		local dur8 = victorySprite.dur or victorySprite2.dur or 2

		if elapsed3 < 0.2 then
			v422 = elapsed3 / 0.2
		elseif elapsed3 > dur8 - 0.3 then
			v422 = math.max(0, (dur8 - elapsed3) / 0.3)
		end

		love.graphics.push("all")
		love.graphics.setShader()
		love.graphics.setColor(1, 1, 1, v422)

		local imgW, imgH = victory:getDimensions()
		local scale11 = victorySprite2.scale or 1

		love.graphics.draw(victory, v420, v421, 0, scale11, scale11, imgW * 0.5, imgH * 0.5)

		local originiteReward = victorySprite.originiteReward

		if originiteReward and (originiteReward.amount or 0) > 0 then
			local prevFont = love.graphics.getFont()
			local v423 = Upgrade.getOriginiteFont and Upgrade.getOriginiteFont() or ui and ui.coreMessage and ui.coreMessage.font or ui and ui.font or prevFont

			love.graphics.setFont(v423)

			local v424 = {
				{
					label = Language.getText(originiteReward.kind == "boss" and "originite_boss_clear" or "originite_judgement_clear", _G.currentGameLang or "ko"),
					targetAmount = math.max(0, math.floor(tonumber(originiteReward.amount) or 0))
				}
			}

			if (originiteReward.firstReachBonus or 0) > 0 then
				v424[#v424 + 1] = {
					label = Language.getText("originite_first_reach_bonus", _G.currentGameLang or "ko"),
					targetAmount = math.max(0, math.floor(tonumber(originiteReward.firstReachBonus) or 0))
				}
			end

			local rewardTextScale = victorySprite2.rewardTextScale or 1
			local originiteIcon = loadedAssets and loadedAssets.ui and loadedAssets.ui.originiteIcon
			local rewardIconScale = victorySprite2.rewardIconScale or 1
			local v425 = originiteIcon and originiteIcon:getWidth() * rewardIconScale or 0
			local v426 = originiteIcon and originiteIcon:getHeight() * rewardIconScale or 0
			local rewardIconGap = originiteIcon and (victorySprite2.rewardIconGap or 3) or 0
			local rewardNumberGap = originiteIcon and (victorySprite2.rewardNumberGap or 1) or 0
			local v427 = math.max(v423:getHeight() * rewardTextScale, v426)
			local v428 = v427 + (victorySprite2.rewardLineGap or 2)
			local v429 = v421 + imgH * scale11 * 0.5 + (victorySprite2.rewardOffsetY or 7)
			local rewardCountDuration = victorySprite2.rewardCountDuration or 0.45
			local v430 = math.min(1, math.max(0, (victorySprite.t or 0) / math.max(0.001, rewardCountDuration)))

			for i10, item in ipairs(v424) do
				local targetAmount = item.targetAmount

				if item.targetAmount >= 1 then
					targetAmount = math.floor(item.targetAmount * v430 + 0.5)
				end

				local v431 = "+" .. tostring(targetAmount)
				local v432 = "+" .. tostring(item.targetAmount)
				local width18 = v423:getWidth(item.label) * rewardTextScale
				local width19 = v423:getWidth(v432) * rewardTextScale
				local v433 = width18 + rewardIconGap + v425 + rewardNumberGap + width19
				local v434 = math.floor(v420 - v433 * 0.5 + 0.5)
				local v435 = math.floor(v434 + width18 + rewardIconGap + 0.5)
				local v436 = math.floor(v435 + v425 + rewardNumberGap + 0.5)
				local v437 = v429 + (i10 - 1) * v428
				local v438 = math.floor(v437 + (v427 - v423:getHeight() * rewardTextScale) * 0.5 + 0.5)

				if i10 ~= 1 then
					love.graphics.setColor(1, 0.86, 0.35, v422)
				else
					love.graphics.setColor(0.92, 0.96, 1, v422)
				end

				love.graphics.print(item.label, v434, v438, 0, rewardTextScale, rewardTextScale)

				local rewardNumberColor = victorySprite2.rewardNumberColor or {
					0.45,
					1,
					0.65,
					1
				}

				love.graphics.setColor(rewardNumberColor[1], rewardNumberColor[2], rewardNumberColor[3], (rewardNumberColor[4] or 1) * v422)

				local v439 = (victorySprite.t or 0) - (victorySprite.rewardTickImpactT or -10)
				local v440 = 0

				if v439 >= 0 and v439 < 0.09 then
					v440 = math.exp(-32 * v439)
				end

				local v441 = (victorySprite.rewardTickSerial or 0) % 2 == 0 and -1 or 1
				local v442 = rewardTextScale * (1 + 0.18 * v440)
				local v443 = rewardTextScale * (1 - 0.09 * v440)
				local v444 = v436 + (v423:getWidth(v431) * rewardTextScale - v423:getWidth(v431) * v442) * 0.5 + v441 * 1.5 * v440
				local v445 = v438 + v423:getHeight() * (rewardTextScale - v443) * 0.5

				love.graphics.print(v431, math.floor(v444 + 0.5), math.floor(v445 + 0.5), 0, v442, v443)

				if originiteIcon then
					local v446 = math.floor(v437 + (v427 - v426) * 0.5 + (victorySprite2.rewardIconOffsetY or 2) + 0.5)

					love.graphics.setColor(1, 1, 1, v422)
					love.graphics.draw(originiteIcon, v435, v446, 0, rewardIconScale, rewardIconScale)
				end
			end

			love.graphics.setFont(prevFont)
		end

		love.graphics.pop()
	end

	if ui._defeatSprite and ui._defeatSprite.active and loadedAssets and loadedAssets.ui and loadedAssets.ui.defeat and not ui._shopMode and not ui._stoneMode then
		local defeatSprite = ui._defeatSprite
		local defeat = loadedAssets.ui.defeat
		local defeatSprite2 = ui and ui.defeatSprite or ui and ui.unitSpawnBanner or {}
		local right5 = lastLayout and lastLayout.right
		local v447
		local v448
		local v449 = right5 and right5.x + right5.w * 0.5 or ui.virtual.W * 0.5
		local v450 = math.floor(v449 + (defeatSprite2.offsetX or 0) + 0.5)
		local v451 = math.floor((right5 and right5.y or 0) + (defeatSprite2.offsetY or 60) + 0.5)
		local v452 = 1
		local elapsed4 = defeatSprite.t or 0
		local dur9 = defeatSprite.dur or defeatSprite2.dur or 2

		if elapsed4 < 0.2 then
			v452 = elapsed4 / 0.2
		elseif elapsed4 > dur9 - 0.3 then
			v452 = math.max(0, (dur9 - elapsed4) / 0.3)
		end

		love.graphics.push("all")
		love.graphics.setShader()
		love.graphics.setColor(1, 1, 1, v452)

		local imgW2, imgH2 = defeat:getDimensions()
		local scale12 = defeatSprite2.scale or 1

		love.graphics.draw(defeat, v450, v451, 0, scale12, scale12, imgW2 * 0.5, imgH2 * 0.5)
		love.graphics.pop()
	end

	local function fn134()
		local unitSpawnBannerState = ui and ui.unitSpawnBannerState

		if unitSpawnBannerState and unitSpawnBannerState.active and (unitSpawnBannerState.text1 or unitSpawnBannerState.text2) and lastLayout and lastLayout.right then
			local function fn141(a1, a2)
				local valType5 = type(a1) == "number" and a1 or tonumber(a1)

				if type(valType5) ~= "number" or valType5 ~= valType5 or valType5 == math.huge or valType5 == -math.huge then
					return a2
				end

				return valType5
			end

			local valType = type(ui and ui.unitSpawnBanner) == "table" and ui.unitSpawnBanner or {}
			local right6 = lastLayout.right
			local prevFont2 = love.graphics.getFont()
			local fontGameOver = ui and ui.fontGameOver or ui and ui.font or prevFont2

			love.graphics.push("all")
			love.graphics.setShader()

			if fontGameOver then
				fontGameOver:setFilter("nearest", "nearest")
				love.graphics.setFont(fontGameOver)
			end

			local v695
			local v696
			local v697 = fn141(right6.x, 0)
			local v698 = fn141(right6.y, 0)
			local v699 = fn141(right6.w, 0)
			local v700 = fn141(valType.offsetX, 0)
			local v701 = fn141(valType.offsetY, 0)

			if valType.anchor == "battlefield_top" and right6 then
				local v702 = v697 + v699 * 0.5

				v695 = math.floor(v702 + v700 + 0.5)
				v696 = math.floor(v698 + v701 + 0.5)
			else
				v695 = math.floor(fn141(valType.x, 16) + v700 + 0.5)
				v696 = math.floor(fn141(valType.y, 16) + v701 + 0.5)
			end

			local v703 = 1
			local v704 = math.max(0, fn141(unitSpawnBannerState.activeDur, fn141(unitSpawnBannerState.dur, 2)))
			local v705 = math.max(0, fn141(unitSpawnBannerState.t, 0))
			local v706 = math.max(0.01, fn141(unitSpawnBannerState.fadeInDur, 0.2))
			local v707 = math.max(0.01, math.min(v704, fn141(unitSpawnBannerState.fadeOutDur, 0.9)))

			if v705 < v706 then
				local v708 = math.max(0, math.min(1, v705 / v706))

				v703 = v708 * v708 * (3 - 2 * v708)
			elseif v705 > v704 - v707 then
				local v709 = math.max(0, math.min(1, (v704 - v705) / v707))

				v703 = v709 * v709 * (3 - 2 * v709)
			end

			local text1 = unitSpawnBannerState.text1 or ""
			local text8 = unitSpawnBannerState.text2 or ""
			local valType2 = type(unitSpawnBannerState.gradeColor) == "table" and unitSpawnBannerState.gradeColor or {}
			local v710 = {
				fn141(valType2[1], 1),
				fn141(valType2[2], 1),
				fn141(valType2[3], 1),
				fn141(valType2[4], 1)
			}
			local v711 = unitSpawnBannerState.isPrism == true
			local v712 = fn141(unitSpawnBannerState.fxTime, 0)

			local function fn142(a1)
				local v758 = 2 * math.pi
				local v759 = 0.5 + 0.5 * math.cos(v758 * (a1 + 0))
				local v760 = 0.5 + 0.5 * math.cos(v758 * (a1 + 0.33))
				local v761 = 0.5 + 0.5 * math.cos(v758 * (a1 + 0.66))

				return v759, v760, v761
			end

			local v713 = math.max(0.01, fn141(valType.scale, 1))
			local v714 = math.max(0.01, fn141(valType.text1Scale, 1)) * v713
			local v715 = math.max(0.01, fn141(valType.text2Scale, 0.75)) * v713
			local width24 = fontGameOver:getWidth(text1) * v714
			local width25 = fontGameOver:getWidth(text8) * v715
			local height14 = fontGameOver:getHeight()
			local v716 = height14 * v714
			local v717 = text8 ~= "" and height14 * v715 or 0
			local v718 = math.max(width24, width25)
			local v719 = 24 * v713
			local v720 = 6 * v713
			local weight2 = math.floor(v718 + v719 * 2)
			local v721 = text8 ~= "" and math.floor(fn141(valType.gapPx, 6) * v713 + 0.5) or 0
			local v722 = math.floor(v716 + v717 + v721 + v720 * 2 + 4 * v713)
			local v723 = math.floor(v695 - weight2 * 0.5)
			local v724 = math.floor(v696 - v720)

			unitSpawnBannerState._renderRect = {
				x = v723,
				y = v724,
				w = weight2,
				h = v722
			}

			local grade = unitSpawnBannerState.grade

			if (grade == "legendary" or grade == "prism") and M.getGodRayShader then
				local godRayShader = M.getGodRayShader()

				if godRayShader then
					if ui and not ui._unitSpawnBannerWhitePixel and love and love.image and love.image.newImageData then
						local imgData2 = love.image.newImageData(1, 1)

						imgData2:setPixel(0, 0, 1, 1, 1, 1)

						ui._unitSpawnBannerWhitePixel = love.graphics.newImage(imgData2)

						ui._unitSpawnBannerWhitePixel:setFilter("nearest", "nearest")
					end

					local unitSpawnBannerWhitePixel2 = ui and ui._unitSpawnBannerWhitePixel

					if unitSpawnBannerWhitePixel2 then
						love.graphics.setBlendMode("add")
						love.graphics.setShader(godRayShader)
						godRayShader:send("time", v712 % 10000)
						godRayShader:send("density", 12)
						godRayShader:send("speed", 0.5)
						godRayShader:send("pixelSize", 256)

						local v725 = {
							1,
							1,
							0,
							1 * v703
						}

						if grade == "prism" then
							v725 = {
								1,
								1,
								1,
								1 * v703
							}
						end

						godRayShader:send("rayColor", v725)

						local v726 = math.max(weight2, v722) * 2.5

						love.graphics.setColor(1, 1, 1, 1)

						local v727 = v723 + weight2 * 0.5
						local v728 = v724 + v722 * 0.5

						love.graphics.draw(unitSpawnBannerWhitePixel2, v727, v728, 0, v726, v726, 0.5, 0.5)
						love.graphics.setShader()
						love.graphics.setBlendMode("alpha")
					end
				end
			end

			local v729 = (function()
				local v758 = 1
				local right7 = lastLayout and lastLayout.right

				if ui and right7 and loadedAssets and loadedAssets.units then
					local v759 = 32
					local v760 = math.max(0.01, fn141(ui.scale, 1))
					local v761 = math.floor(10 * v760)
					local v762 = fn141(right7.w, 0) - v761 * 2
					local v763 = fn141(right7.h, 0) - v761 * 2 - math.floor(22 * v760)
					local v764
					local v765 = fn141(ui.battle and ui.battle.allySize32, 0)

					if not (v765 > 0) then
						local v766 = math.floor(math.min(v762, v763) * 0.12 * math.max(0.01, fn141(ui.battle and ui.battle.unitScale, 1)))

						v764 = v759 * math.max(1, math.ceil(v766 / v759))
					else
						v764 = math.max(v759, math.floor(v765 / v759) * v759)
					end

					local MiniSwordMan2 = loadedAssets.units.MiniSwordMan or loadedAssets.units.MiniArcherMan or loadedAssets.units.MiniSpearMan
					local v767 = math.max(1, fn141(MiniSwordMan2 and MiniSwordMan2.frameW, v759))
					local v768 = v764 / math.max(1, v767)

					v758 = math.max(1, math.floor(v768 + 0.5))
				end

				return v758
			end)()

			local function fn143(weight3, a1)
				local v758 = 3 * v713
				local v759 = math.max(1, math.floor((v758 or 3) / v729 + 0.5))
				local v760 = math.min(math.floor(weight3 / (2 * v729)), math.floor(a1 / (2 * v729)))

				if v760 < 1 then
					v760 = 1
				end

				if v760 < v759 then
					v759 = v760
				end

				return v759 * v729
			end

			local function fn144(a1, a2, weight3, a3, a4)
				if weight3 <= 0 or a3 <= 0 then
					return
				end

				a4 = math.max(0, math.floor((a4 or 0) + 0.5))

				local v758 = math.floor(math.min(weight3, a3) / 2)

				if v758 < a4 then
					a4 = v758
				end

				local v759 = math.max(0, math.floor(a4 / v729 + 0.5))

				if v759 < 1 then
					love.graphics.rectangle("fill", math.floor(a1 + 0.5), math.floor(a2 + 0.5), math.floor(weight3 + 0.5), math.floor(a3 + 0.5))

					return
				end

				local v760 = v759 * v729

				if v758 < v760 then
					v760 = v758
				end

				local v761 = math.floor(a1 + 0.5)
				local v762 = math.floor(a2 + 0.5)
				local v763 = math.floor(weight3 + 0.5)
				local v764 = math.floor(a3 + 0.5)

				if v764 - 2 * v760 > 0 then
					love.graphics.rectangle("fill", v761 + v760, v762 + v760, v763 - 2 * v760, v764 - 2 * v760)
					love.graphics.rectangle("fill", v761, v762 + v760, v760, v764 - 2 * v760)
					love.graphics.rectangle("fill", v761 + v763 - v760, v762 + v760, v760, v764 - 2 * v760)
				end

				for i32 = 0, v759 - 1 do
					local v765 = v760 - (i32 + 1) * v729

					if v765 < 0 then
						v765 = 0
					end

					local v766 = v763 - 2 * v765

					if v766 > 0 then
						love.graphics.rectangle("fill", v761 + v765, v762 + i32 * v729, v766, v729)
						love.graphics.rectangle("fill", v761 + v765, v762 + v764 - (i32 + 1) * v729, v766, v729)
					end
				end
			end

			local v730 = fn143(weight2, v722)

			if v711 then
				love.graphics.stencil(function()
					fn144(v723, v724, weight2, v722, v730)
				end, "replace", 1)
				love.graphics.setStencilTest("greater", 0)
				love.graphics.setColor(0, 0, 0, 0.35 * v703)
				love.graphics.rectangle("fill", v723, v724, weight2, v722)

				if ui and not ui._unitSpawnBannerWhitePixel and love and love.image and love.image.newImageData then
					local imgData3 = love.image.newImageData(1, 1)

					imgData3:setPixel(0, 0, 1, 1, 1, 1)

					ui._unitSpawnBannerWhitePixel = love.graphics.newImage(imgData3)

					ui._unitSpawnBannerWhitePixel:setFilter("nearest", "nearest")
				end

				local unitSpawnBannerWhitePixel3 = ui and ui._unitSpawnBannerWhitePixel
				local v731 = M.getPrismFoilShader and M.getPrismFoilShader() or nil

				if unitSpawnBannerWhitePixel3 and v731 then
					local iconFoil = ui and ui.tooltipCfg and ui.tooltipCfg.iconFoil or ui and ui.tooltip and ui.tooltip.iconFoil or {}

					if type(iconFoil) ~= "table" then
						iconFoil = {}
					end

					local valType3 = type(iconFoil.grain) == "table" and iconFoil.grain or {}
					local valType4 = type(iconFoil.film) == "table" and iconFoil.film or {}
					local v732 = math.rad(fn141(iconFoil.angleDeg, 20))
					local cosA2 = math.cos(v732)
					local sinA5 = math.sin(v732)

					love.graphics.setShader(v731)
					v731:send("u_time", v712 % 10000)
					v731:send("u_alpha", math.max(0, math.min(1, fn141(iconFoil.alpha, 0.7) * 1.05)) * v703)
					v731:send("u_dir", {
						cosA2,
						sinA5
					})
					v731:send("u_cycle", fn141(iconFoil.cycleSec, 3.2))
					v731:send("u_scale", fn141(iconFoil.scale, 0.5) * 2.2)
					v731:send("u_grainScale", fn141(valType3.scale, 2))
					v731:send("u_grainAmp", fn141(valType3.amp, 0.04))
					v731:send("u_filmFreq", fn141(valType4.freq, 2))
					v731:send("u_filmAmp", fn141(valType4.amp, 0.1))
					v731:send("u_specular", fn141(iconFoil.specular, 0.04))
					v731:send("u_fresnelPow", fn141(iconFoil.fresnelPow, 2))
					v731:send("u_frameUV", {
						0,
						0,
						1,
						1
					})
					v731:send("u_colorGain", fn141(iconFoil.colorGain, 1.35))
					v731:send("u_saturation", fn141(iconFoil.saturation, 1.35))
					v731:send("u_mixBP", fn141(iconFoil.mixBP, 0.72))
					love.graphics.setColor(1, 1, 1, 1)
					love.graphics.draw(unitSpawnBannerWhitePixel3, v723, v724, 0, weight2, v722)
					love.graphics.setShader()
				end

				love.graphics.setColor(0, 0, 0, 0.18 * v703)
				love.graphics.rectangle("fill", v723, v724, weight2, v722)
				love.graphics.setStencilTest()

				local v733 = {
					v710[1],
					v710[2],
					v710[3],
					0.6 * v703
				}
				local v734 = math.max(1, math.floor(2 * v713 + 0.5))

				love.graphics.setShader()
				love.graphics.setColor(1, 1, 1, 1)
				love.graphics.stencil(function()
					fn144(v723, v724, weight2, v722, v730)
				end, "replace", 1)
				love.graphics.stencil(function()
					local v758 = v723 + v734
					local v759 = v724 + v734
					local weight3 = weight2 - 2 * v734
					local v760 = v722 - 2 * v734

					if weight3 > 0 and v760 > 0 then
						local v761 = math.min(v730, math.floor(math.min(weight3, v760) / 2))

						fn144(v758, v759, weight3, v760, v761)
					end
				end, "replace", 0, true)
				love.graphics.setStencilTest("equal", 1)
				love.graphics.setColor(v733[1], v733[2], v733[3], v733[4])
				love.graphics.rectangle("fill", v723, v724, weight2, v722)
				love.graphics.setStencilTest()

				local grade2 = unitSpawnBannerState.grade

				if grade2 == "prism" or grade2 == "legendary" then
					local v735 = 0.8
					local v736 = v712 % 3

					if v736 < v735 then
						local v737 = v736 / v735

						love.graphics.stencil(function()
							fn144(v723, v724, weight2, v722, v730)
						end, "replace", 1)
						love.graphics.setStencilTest("greater", 0)
						love.graphics.setColor(1, 1, 1, 0.4 * (1 - math.abs(v737 - 0.5) * 2) * v703)

						local v738 = 40 * v713
						local v739 = v723 - v738
						local v740 = v739 + (v723 + weight2 + v738 - v739) * v737

						love.graphics.push()
						love.graphics.translate(v740, v724 + v722 * 0.5)
						love.graphics.rotate(-0.5)

						local v741 = v722 * 4

						love.graphics.rectangle("fill", -v738 / 2, -v741 / 2, v738, v741)
						love.graphics.pop()
						love.graphics.setStencilTest()
					end
				end
			else
				local v742 = 0.18
				local v743 = {
					math.min(1, (v710[1] or 1) * v742),
					math.min(1, (v710[2] or 1) * v742),
					math.min(1, (v710[3] or 1) * v742),
					0.85 * v703
				}
				local v744 = {
					v710[1],
					v710[2],
					v710[3],
					0.6 * v703
				}

				love.graphics.setColor(v743[1], v743[2], v743[3], v743[4])
				fn144(v723, v724, weight2, v722, v730)

				local v745 = math.max(1, math.floor(2 * v713 + 0.5))

				love.graphics.setShader()
				love.graphics.setColor(1, 1, 1, 1)
				love.graphics.stencil(function()
					fn144(v723, v724, weight2, v722, v730)
				end, "replace", 1)
				love.graphics.stencil(function()
					local v758 = v723 + v745
					local v759 = v724 + v745
					local weight3 = weight2 - 2 * v745
					local v760 = v722 - 2 * v745

					if weight3 > 0 and v760 > 0 then
						local v761 = math.min(v730, math.floor(math.min(weight3, v760) / 2))

						fn144(v758, v759, weight3, v760, v761)
					end
				end, "replace", 0, true)
				love.graphics.setStencilTest("equal", 1)
				love.graphics.setColor(v744[1], v744[2], v744[3], v744[4])
				love.graphics.rectangle("fill", v723, v724, weight2, v722)
				love.graphics.setStencilTest()

				if unitSpawnBannerState.grade == "legendary" then
					local v746 = 0.8
					local v747 = v712 % 3

					if v747 < v746 then
						local v748 = v747 / v746

						love.graphics.stencil(function()
							fn144(v723, v724, weight2, v722, v730)
						end, "replace", 1)
						love.graphics.setStencilTest("greater", 0)
						love.graphics.setColor(1, 1, 1, 0.4 * (1 - math.abs(v748 - 0.5) * 2) * v703)

						local v749 = 40 * v713
						local v750 = v723 - v749
						local v751 = v750 + (v723 + weight2 + v749 - v750) * v748

						love.graphics.push()
						love.graphics.translate(v751, v724 + v722 * 0.5)
						love.graphics.rotate(-0.5)

						local v752 = v722 * 4

						love.graphics.rectangle("fill", -v749 / 2, -v752 / 2, v749, v752)
						love.graphics.pop()
						love.graphics.setStencilTest()
					end
				end
			end

			local function fn145(a1, a2, a3, a4, a5, a6)
				local v758 = math.floor(fontGameOver:getWidth(a1) / 2)
				local v759 = math.floor(fontGameOver:getHeight() / 2)
				local v760 = math.floor(a2 + 0.5)
				local v761 = math.floor(a3 + 0.5)

				love.graphics.setColor(a5[1], a5[2], a5[3], a6)
				love.graphics.print(a1, v760, v761, 0, a4, a4, v758, v759)
			end

			local function fn146(a1, a2, a3, a4, a5)
				if a1 == "" then
					return
				end

				local v758 = math.floor(fontGameOver:getHeight() / 2)
				local v759 = math.floor(a2 + 0.5)
				local v760 = math.floor(a3 + 0.5)
				local width26 = fontGameOver:getWidth(a1) * a4
				local v761 = math.floor(v759 - width26 * 0.5 + 0.5)
				local iconFoil2 = ui and ui.tooltipCfg and ui.tooltipCfg.iconFoil or ui and ui.tooltip and ui.tooltip.iconFoil or {}

				if type(iconFoil2) ~= "table" then
					iconFoil2 = {}
				end

				local v762 = fn141(iconFoil2.cycleSec, 3.2)
				local v763 = 1 / math.max(0.1, v762)
				local v764 = 2
				local v765 = v712 * v763
				local v766 = v761
				local v767 = 1
				local v768 = 0.58
				local v769 = 1.1

				while v767 <= #a1 do
					local v770 = utf8 and utf8.offset and utf8.offset(a1, 2, v767)

					v770 = v770 or #a1 + 1

					local v771 = string.sub(a1, v767, v770 - 1)
					local width27 = fontGameOver:getWidth(v771) * a4
					local v772 = 0

					if width26 > 1e-06 then
						v772 = (v766 - v761 + width27 * 0.5) / width26
					end

					local v773 = v765 + v772 * v764
					local v774, v775, v776 = fn142(v773)
					local v777 = v774 * (1 - v768) + v768
					local v778 = v775 * (1 - v768) + v768
					local v779 = v776 * (1 - v768) + v768
					local v780 = math.min(1, v777 * v769)
					local v781 = math.min(1, v778 * v769)
					local v782 = math.min(1, v779 * v769)

					love.graphics.setColor(v780, v781, v782, a5)
					love.graphics.print(v771, math.floor(v766 + 0.5), v760, 0, a4, a4, 0, v758)

					v766 = v766 + width27
					v767 = v770
				end
			end

			local v753 = v695 + fn141(valType.textOffsetX, 0)
			local v754 = v696 + fn141(valType.textOffsetY, 0)
			local v755 = v754 + v716 * 0.5
			local v756 = v754 + v716 + v721 + v717 * 0.5
			local v757 = false

			if text1 ~= "" and require("src.ui.effects").rarity_text.fancy(grade) then
				v757 = require("src.ui.effects").rarity_text.draw(text1, math.floor(v753 + 0.5) - math.floor(fontGameOver:getWidth(text1) / 2) * v714, math.floor(v755 + 0.5) - math.floor(fontGameOver:getHeight() / 2) * v714, grade, v703, v714, v714, {
					font = fontGameOver,
					t = v712
				})
			end

			if v711 then
				if not v757 then
					fn146(text1, v753, v755, v714, v703)
				end

				fn146(text8, v753, v756, v715, 0.9 * v703)
			else
				if not v757 then
					fn145(text1, v753, v755, v714, v710, v703)
				end

				fn145(text8, v753, v756, v715, v710, 0.9 * v703)
			end

			love.graphics.pop()

			if prevFont2 then
				love.graphics.setFont(prevFont2)
			end
		end
	end

	if UnitSpawnFX and UnitSpawnFX.drawRareScreen then
		local virtual = ui and ui.virtual or {}

		UnitSpawnFX.drawRareScreen({
			area = {
				y = 0,
				x = 0,
				w = tonumber(virtual.W) or love.graphics.getWidth(),
				h = tonumber(virtual.H) or love.graphics.getHeight()
			},
			battlefield = battlefield,
			assets = loadedAssets,
			ui = ui,
			lastLayout = lastLayout
		})
	end

	fn134()
	love.graphics.setColor(1, 1, 1, 1)

	if lastLayout then
		local v453 = 1
		local pauseOverlayState2 = ui and ui.pauseOverlayState

		if pauseOverlayState2 then
			local pauseOverlay2 = ui and ui.pauseOverlay or {}
			local v454 = PauseMotion.progress(pauseOverlayState2, pauseOverlay2, ui and ui.virtual and ui.virtual.H)

			if pauseOverlayState2.codexOpen and not pauseOverlayState2.codexDirect then
				v454 = 1
			end

			v453 = 1 - 0.5 * v454
		end

		local v455 = lastLayout.slotPanel.x
		local v456 = lastLayout.slotPanel.y
		local v457 = lastLayout.slotPanel.w
		local v458 = tostring(displayCoins)
		local v459 = {
			0.8431372549,
			0.7058823529,
			0.4156862745,
			1
		}
		local coinDigits = loadedAssets and loadedAssets.ui and loadedAssets.ui.coinDigits
		local v460 = 8
		local total2 = 0

		if not coinDigits then
			local fontCoin = ui.fontCoin or ui.font
			local fontCoinScale = ui.fontCoinScale or 1

			love.graphics.setFont(fontCoin)

			local v461 = rawget(_G, "measureChineseMixedTextWidth")

			if type(v461) ~= "function" then
				total2 = fontCoin:getWidth(v458) * fontCoinScale
			else
				local ok, res = pcall(v461, v458, fontCoin)

				total2 = (ok and type(res) == "number" and res or fontCoin:getWidth(v458)) * fontCoinScale
			end
		else
			local frameW4 = coinDigits.frameW
			local frameH3 = coinDigits.frameH
			local v462 = frameH3 > 0 and v460 / frameH3 or 1

			for i11 = 1, #v458 do
				if v458:sub(i11, i11):match("%d") then
					total2 = total2 + frameW4 * v462
				end
			end
		end

		local moneyDisplay = ui.moneyDisplay or {}

		if moneyDisplay.enabled ~= false then
			local v463 = v455 + v457 + (moneyDisplay.offsetX or -12)
			local v464 = v456 + (moneyDisplay.offsetY or 10)
			local v465 = math.floor((spinShake.x or 0) + (slotBgJitter and slotBgJitter.x or 0) + 0)
			local v466 = math.floor((slotBgAnim and slotBgAnim.y or 0) + (spinShake.y or 0) + stickyOffsetY + v17 + (slotBgJitter and slotBgJitter.y or 0) + 0.5)
			local v467

			if (moneyDisplay.align or "right") ~= "right" then
				v467 = math.floor(v463)
			else
				v467 = math.floor(v463 - total2)
			end

			local v468 = math.floor(v464)
			local v469 = v467 + v465
			local v470 = v468 + v466

			if coinDigits then
				local frameW5 = coinDigits.frameW
				local frameH4 = coinDigits.frameH
				local v471 = frameH4 > 0 and v460 / frameH4 or 1

				love.graphics.setColor(v453, v453, v453, 1)

				local v472 = v469

				for i12 = 1, #v458 do
					local v473 = v458:sub(i12, i12)

					if v473:match("%d") then
						local v474

						if v473 ~= "0" then
							v474 = tonumber(v473)
						else
							v474 = 10
						end

						local quads3 = coinDigits.quads[v474]

						if quads3 then
							love.graphics.draw(coinDigits.image, quads3, math.floor(v472 + 0.5), math.floor(v470 + 0.5), 0, v471, v471)

							v472 = v472 + frameW5 * v471
						end
					end
				end
			else
				local fontCoin2 = ui.fontCoin or ui.font
				local fontCoinScale2 = ui.fontCoinScale or 1

				love.graphics.setFont(fontCoin2)
				love.graphics.setColor((v459[1] or 1) * v453, (v459[2] or 1) * v453, (v459[3] or 1) * v453, v459[4] or 1)
				love.graphics.print(v458, v469, v470, 0, fontCoinScale2, fontCoinScale2)
			end
		end

		local spinCountDisplay = ui.spinCountDisplay or {
			offsetY = 0,
			align = "left",
			offsetX = 0,
			targetH = 8
		}
		local v475 = math.floor((spinShake.x or 0) + (slotBgJitter and slotBgJitter.x or 0) + 0)
		local v476 = math.floor((slotBgAnim and slotBgAnim.y or 0) + (spinShake.y or 0) + stickyOffsetY + v17 + (slotBgJitter and slotBgJitter.y or 0) + 0.5)
		local v477 = math.floor(v455 + (spinCountDisplay.offsetX or 0))
		local v478 = math.floor(v456 + (spinCountDisplay.offsetY or 0))
		local v479 = v477 + v475
		local v480 = v478 + v476
		local v481 = math.max(0, tonumber(spinsLeft or 0) or 0)
		local v482 = tostring(v481)

		if v481 == 0 then
			v482 = "-"
		end

		local spinDigitsPink = loadedAssets and loadedAssets.ui and loadedAssets.ui.spinDigitsPink

		if spinDigitsPink then
			local frameW6 = spinDigitsPink.frameW
			local frameH5 = spinDigitsPink.frameH
			local targetH = spinCountDisplay.targetH or 8
			local v483 = frameH5 > 0 and targetH / frameH5 or 1
			local total3 = 0

			for i13 = 1, #v482 do
				total3 = total3 + frameW6 * v483
			end

			if (spinCountDisplay.align or "left") == "right" then
				v479 = v479 - total3
			end

			local v484 = v479

			love.graphics.setColor(v453, v453, v453, 1)

			for i14 = 1, #v482 do
				local v485 = v482:sub(i14, i14)
				local v486
				local v487 = v485 == "-" and 10 or v485 == "0" and 10 or tonumber(v485)
				local quads4 = spinDigitsPink.quads[v487]

				if quads4 then
					love.graphics.draw(spinDigitsPink.image, quads4, math.floor(v479 + 0.5), math.floor(v480 + 0.5), 0, v483, v483)

					v479 = v479 + frameW6 * v483
				end
			end

			if v36 and v38 and v37 and v37 > 0 then
				local alphaMaskTintShader6 = M.getAlphaMaskTintShader()

				love.graphics.setShader(alphaMaskTintShader6)
				alphaMaskTintShader6:send("tintColor", {
					v38[1] or 1,
					v38[2] or 1,
					v38[3] or 1,
					v37 or 0
				})
				love.graphics.setColor(1, 1, 1, 1)

				local v488 = v484

				for i15 = 1, #v482 do
					local v489 = v482:sub(i15, i15)
					local v490
					local v491 = v489 == "-" and 10 or v489 == "0" and 10 or tonumber(v489)
					local quads5 = spinDigitsPink.quads[v491]

					if quads5 then
						love.graphics.draw(spinDigitsPink.image, quads5, math.floor(v488 + 0.5), math.floor(v480 + 0.5), 0, v483, v483)

						v488 = v488 + frameW6 * v483
					end
				end

				love.graphics.setShader()
			end
		else
			local v492 = math.floor(v479 + 0.5)
			local v493 = math.floor(v480 + 0.5)

			love.graphics.setColor(1 * v453, 0.6 * v453, 0.8 * v453, 1)
			love.graphics.setFont(ui.font)
			love.graphics.print(v482, v492, v493)

			if v36 and v38 and v37 and v37 > 0 then
				local alphaMaskTintShader7 = M.getAlphaMaskTintShader()

				love.graphics.setShader(alphaMaskTintShader7)
				alphaMaskTintShader7:send("tintColor", {
					v38[1] or 1,
					v38[2] or 1,
					v38[3] or 1,
					v37 or 0
				})
				love.graphics.setColor(1, 1, 1, 1)
				love.graphics.print(v482, v492, v493)
				love.graphics.setShader()
			end
		end

		local spinPriceDisplay = ui.spinPriceDisplay or {
			offsetY = 8,
			align = "center",
			offsetX = 0,
			targetH = 8
		}
		local v494 = fn42() <= 0
		local v495 = slotBgJitter and slotBgJitter.x or 0
		local v496 = slotBgJitter and slotBgJitter.y or 0
		local v497 = math.floor((spinShake.x or 0) + v495 + 0)
		local v498 = math.floor((slotBgAnim and slotBgAnim.y or 0) + (spinShake.y or 0) + (v20 or 0) + stickyOffsetY + v17 + v496 + 0.5)
		local v499 = math.floor(v455 + v457 * 0.5 + (spinPriceDisplay.offsetX or 0) + 0.5)
		local v500 = math.floor(v456 + lastLayout.slotPanel.h + (spinPriceDisplay.offsetY or 0) + 0.5)
		local v501 = v499 + v497
		local v502 = v500 + v498
		local coinDigits2 = loadedAssets and loadedAssets.ui and loadedAssets.ui.coinDigits
		local active10 = spinGoldDenyFX and spinGoldDenyFX.active and not v494
		local v503 = 0

		if active10 then
			local elapsed5 = spinGoldDenyFX.t or 0

			v503 = 0.45 + 0.55 * math.abs(math.sin(elapsed5 * math.pi * 16))
		end

		local function fn135()
			if not active10 then
				love.graphics.setColor(v453, v453, v453, 1)
			else
				love.graphics.setColor(0.65 + 0.12 * v503, 0.36 - 0.08 * v503, 0.4 - 0.08 * v503, 1)
			end
		end

		if v494 and coinDigits2 and coinDigits2.order and coinDigits2.order:find("F", 1, true) then
			local v504 = "FREE"
			local frameW7 = coinDigits2.frameW
			local frameH6 = coinDigits2.frameH
			local targetH2 = spinPriceDisplay.targetH or 8
			local v505 = frameH6 > 0 and targetH2 / frameH6 or 1
			local v506 = frameW7 * v505 * #v504
			local align = spinPriceDisplay.align or "center"

			if align == "center" then
				v501 = v501 - math.floor(v506 / 2 + 0.5)
			elseif align == "right" then
				v501 = v501 - v506
			end

			local v507 = v501

			love.graphics.setColor(v453, v453, v453, 1)

			local v508 = v501

			for i16 = 1, #v504 do
				local v509 = v504:sub(i16, i16)
				local v510 = coinDigits2.order:find(v509, 1, true)

				if v510 then
					local quads6 = coinDigits2.quads[v510]

					if quads6 then
						love.graphics.draw(coinDigits2.image, quads6, math.floor(v508 + 0.5), math.floor(v502 + 0.5), 0, v505, v505)

						v508 = v508 + frameW7 * v505
					end
				end
			end

			if v36 and v38 and v37 and v37 > 0 then
				local alphaMaskTintShader8 = M.getAlphaMaskTintShader()

				love.graphics.setShader(alphaMaskTintShader8)
				alphaMaskTintShader8:send("tintColor", {
					v38[1] or 1,
					v38[2] or 1,
					v38[3] or 1,
					v37 or 0
				})
				love.graphics.setColor(1, 1, 1, 1)

				local v511 = v507

				for i17 = 1, #v504 do
					local v512 = v504:sub(i17, i17)
					local v513 = coinDigits2.order:find(v512, 1, true)

					if v513 then
						local quads7 = coinDigits2.quads[v513]

						if quads7 then
							love.graphics.draw(coinDigits2.image, quads7, math.floor(v511 + 0.5), math.floor(v502 + 0.5), 0, v505, v505)

							v511 = v511 + frameW7 * v505
						end
					end
				end

				love.graphics.setShader()
			end
		else
			local v514 = fn42()
			local v515 = tostring(v514)

			if v494 or not coinDigits2 then
				local fontHudYS = ui and ui.fontHudYS or ui.fontCoin or ui.font or love.graphics.getFont()
				local fontHudYSScale = ui and ui.fontHudYSScale or ui.fontCoinScale or 1

				love.graphics.setFont(fontHudYS)

				local v516 = v494 and "FREE" or v515
				local width20 = fontHudYS:getWidth(v516) * fontHudYSScale
				local align2 = spinPriceDisplay.align or "center"

				if align2 == "center" then
					v501 = v501 - math.floor(width20 / 2 + 0.5)
				elseif align2 == "right" then
					v501 = v501 - width20
				end

				local v517 = math.floor(v501 + 0.5)
				local v518 = math.floor(v502 + 0.5)

				fn135()
				love.graphics.print(v516, v517, v518, 0, fontHudYSScale, fontHudYSScale)

				if v36 and v38 and v37 and v37 > 0 then
					local alphaMaskTintShader9 = M.getAlphaMaskTintShader()

					love.graphics.setShader(alphaMaskTintShader9)
					alphaMaskTintShader9:send("tintColor", {
						v38[1] or 1,
						v38[2] or 1,
						v38[3] or 1,
						v37 or 0
					})
					love.graphics.setColor(1, 1, 1, 1)
					love.graphics.print(v516, v517, v518, 0, fontHudYSScale, fontHudYSScale)
					love.graphics.setShader()
				end
			else
				local frameW8 = coinDigits2.frameW
				local frameH7 = coinDigits2.frameH
				local targetH3 = spinPriceDisplay.targetH or 8
				local v519 = frameH7 > 0 and targetH3 / frameH7 or 1
				local total4 = 0

				for i18 = 1, #v515 do
					local v520 = v515:sub(i18, i18)

					if coinDigits2.order and coinDigits2.order:find(v520, 1, true) then
						total4 = total4 + frameW8 * v519
					end
				end

				local align3 = spinPriceDisplay.align or "center"

				if align3 == "center" then
					v501 = v501 - math.floor(total4 / 2 + 0.5)
				elseif align3 == "right" then
					v501 = v501 - total4
				end

				local v521 = v501

				fn135()

				local v522 = v501

				for i19 = 1, #v515 do
					local v523 = v515:sub(i19, i19)
					local v524 = coinDigits2.order and coinDigits2.order:find(v523, 1, true)

					if v524 then
						local quads8 = coinDigits2.quads[v524]

						if quads8 then
							love.graphics.draw(coinDigits2.image, quads8, math.floor(v522 + 0.5), math.floor(v502 + 0.5), 0, v519, v519)

							v522 = v522 + frameW8 * v519
						end
					end
				end

				if v36 and v38 and v37 and v37 > 0 then
					local alphaMaskTintShader10 = M.getAlphaMaskTintShader()

					love.graphics.setShader(alphaMaskTintShader10)
					alphaMaskTintShader10:send("tintColor", {
						v38[1] or 1,
						v38[2] or 1,
						v38[3] or 1,
						v37 or 0
					})
					love.graphics.setColor(1, 1, 1, 1)

					local v525 = v521

					for i20 = 1, #v515 do
						local v526 = v515:sub(i20, i20)
						local v527 = coinDigits2.order and coinDigits2.order:find(v526, 1, true)

						if v527 then
							local quads9 = coinDigits2.quads[v527]

							if quads9 then
								love.graphics.draw(coinDigits2.image, quads9, math.floor(v525 + 0.5), math.floor(v502 + 0.5), 0, v519, v519)

								v525 = v525 + frameW8 * v519
							end
						end
					end

					love.graphics.setShader()
				end
			end
		end
	end

	if Render and Render.drawResonoscopeNudgePreview then
		Render.drawResonoscopeNudgePreview(ui, v97 or v92.grid, loadedAssets, slot and slot._resonoscopeNudgePreview or nil, {
			direction = 1
		})
	end

	if Render and Render.drawOracleHandMirrorPreview then
		Render.drawOracleHandMirrorPreview(ui, v97 or v92.grid, loadedAssets, ui and ui._blastAim and ui._blastAim.oraclePreview)
	end

	if ui and ui._deferSymbolOddsTooltip then
		ui._deferSymbolOddsTooltip()

		ui._deferSymbolOddsTooltip = nil
	end

	if lastLayout then
		fn89(lastLayout)
	end

	if __slotDrawMagicLampFX then
		__slotDrawMagicLampFX(v17)
	end

	local preSpinSeq = ui and ui._preSpinSeq

	if preSpinSeq and preSpinSeq.active and preSpinSeq.phase ~= "init" and preSpinSeq.cur and preSpinSeq.queue and preSpinSeq.queue[preSpinSeq.i] then
		local v528 = preSpinSeq.queue[preSpinSeq.i]
		local def = v528 and v528.def
		local okCores2, Cores2 = pcall(require, "src.game.cores")
		local v529 = okCores2 and Cores2 and def and Cores2.getIcon(def)

		if v529 then
			local width21 = v529:getWidth()
			local height13 = v529:getHeight()
			local sx4 = preSpinSeq.cur.sx or 1
			local sy4 = preSpinSeq.cur.sy or sx4
			local preSpin = ui and ui.coreEquipped and ui.coreEquipped.preSpin
			local v530 = lastLayout and lastLayout.slotPanel and lastLayout.slotPanel.x + lastLayout.slotPanel.w * 0.5 or ui.virtual.W * 0.5
			local v531 = lastLayout and lastLayout.slotPanel and lastLayout.slotPanel.y + lastLayout.slotPanel.h or ui.virtual.H * 0.5
			local v532 = math.floor((slotBgAnim and slotBgAnim.y or 0) + (spinShake.y or 0) + stickyOffsetY + v17 + (slotBgJitter and slotBgJitter.y or 0) + 0.5)

			if preSpin and preSpin.dest and preSpin.dest.anchor == "slot-bottom-center" then
				if lastLayout and lastLayout.grid then
					v530 = lastLayout.grid.x + lastLayout.grid.w * 0.5
				else
					v530 = v530 + (preSpin.dest.offsetX or 0)
				end

				v531 = v531 + (preSpin.dest.offsetY or 0) + v532
			else
				v531 = v531 + v532
			end

			local function fn136(a1)
				if a1 <= 0 then
					return 0
				end

				if a1 >= 1 then
					return 1
				end

				return 1 - (1 - a1) * (1 - a1) * (1 - a1)
			end

			local v533
			local v534

			if preSpinSeq.phase == "move" then
				local v535 = fn136(math.max(0, math.min(1, (preSpinSeq.t or 0) / math.max(0.0001, preSpinSeq.moveSec or 0.22))))

				v533 = (preSpinSeq.cur.ox or 0) + (v530 - (preSpinSeq.cur.ox or 0)) * v535
				v534 = (preSpinSeq.cur.oy or 0) + (v531 - (preSpinSeq.cur.oy or 0)) * v535
			elseif preSpinSeq.phase == "hold" then
				v533, v534 = v530, v531

				local shake2 = preSpinSeq.shake or {
					pixelStep = 1,
					ampPx = 2,
					quantize = true,
					freqHz = 9
				}
				local ampPx6 = math.max(0, shake2.ampPx or 0)
				local freqHz5 = shake2.freqHz or 0

				if ampPx6 > 0 and freqHz5 > 0 then
					local now10 = love.timer.getTime()
					local v536 = ampPx6 * math.sin(2 * math.pi * freqHz5 * now10)
					local v537 = ampPx6 * math.cos(2 * math.pi * freqHz5 * now10)

					if shake2.quantize then
						local pixelStep3 = math.max(1, math.floor((shake2.pixelStep or 1) + 0))

						v536 = pixelStep3 * math.floor(v536 / pixelStep3 + 0.5)
						v537 = pixelStep3 * math.floor(v537 / pixelStep3 + 0.5)
					end

					v533 = v533 + v536
					v534 = v534 + v537
				end
			elseif preSpinSeq.phase == "return" then
				local v538 = fn136(math.max(0, math.min(1, (preSpinSeq.t or 0) / math.max(0.0001, preSpinSeq.returnSec or 0.2))))

				v533 = v530 + ((preSpinSeq.cur.ox or 0) - v530) * v538
				v534 = v531 + ((preSpinSeq.cur.oy or 0) - v531) * v538
			else
				v533, v534 = preSpinSeq.cur.ox or 0, preSpinSeq.cur.oy or 0
			end

			local v539

			if okCores2 and Cores2 and Cores2.getRarity then
				local v540, v541 = Cores2.getRarity(def)

				v539 = v541
			end

			require("src.ui.widgets").core_rim.draw(def, math.floor(v533 + 0.5), math.floor(v534 + 0.5), sx4, sy4, width21 * 0.5, height13 * 0.5, v539 or {
				1,
				1,
				1,
				1
			}, 1)
			love.graphics.setColor(1, 1, 1, 1)
			love.graphics.draw(v529, math.floor(v533 + 0.5), math.floor(v534 + 0.5), 0, sx4, sy4, width21 * 0.5, height13 * 0.5)
		end
	end

	if battlefield and battlefield.sandboxMode and battlefield.mode ~= "battle" then
		love.graphics.push("all")

		local developerFont = require("src.data.font_resolver").developerFont(ui.font)
		local v542 = fn77()

		if v542 then
			require("src.ui.flow").sandbox_slot.drawStone(ui, battlefield, slot, loadedAssets, v542.label.x, v542.label.y - math.max(24, developerFont:getHeight() + 12), developerFont)
			require("src.ui.flow").sandbox_slot.drawJokerWin(ui, battlefield, slot, v542.plus.x + v542.plus.w + 12, v542.plus.y - 2, developerFont)

			local v543 = slot and type(slot.sandboxNextWinLines) == "number" and math.max(0, math.min(5, math.floor(slot.sandboxNextWinLines))) or nil
			local text3 = Language.getText("sandbox_win_lines_label", "ko")

			love.graphics.setColor(1, 1, 1, 0.9)
			love.graphics.setFont(developerFont)
			love.graphics.print(text3, v542.label.x, v542.label.y)
			love.graphics.setColor(0, 0, 0, 0.35)
			love.graphics.rectangle("fill", v542.minus.x, v542.minus.y, v542.minus.w, v542.minus.h, 2, 2)
			love.graphics.setColor(1, 1, 1, 0.9)
			love.graphics.rectangle("line", v542.minus.x, v542.minus.y, v542.minus.w, v542.minus.h, 2, 2)
			love.graphics.print("-", v542.minus.x + 3, v542.minus.y - 1)

			local v544 = v543 and tostring(v543) or "-"

			love.graphics.setColor(1, 1, 1, 0.95)
			love.graphics.print(v544, v542.valueX, v542.valueY)
			love.graphics.setColor(0, 0, 0, 0.35)
			love.graphics.rectangle("fill", v542.plus.x, v542.plus.y, v542.plus.w, v542.plus.h, 2, 2)
			love.graphics.setColor(1, 1, 1, 0.9)
			love.graphics.rectangle("line", v542.plus.x, v542.plus.y, v542.plus.w, v542.plus.h, 2, 2)
			love.graphics.print("+", v542.plus.x + 3, v542.plus.y - 1)

			local v545 = v542.label.y + math.floor(54 * (ui.scale or 1))
			local v546 = v542.label.x
			local text4 = Language.getText("sandbox_symbol_label", "ko")

			love.graphics.setColor(1, 1, 1, 0.9)
			love.graphics.setFont(developerFont)
			love.graphics.print(text4, v546, v545)

			local v547 = {
				"W",
				"A",
				"S",
				"M",
				"H",
				"D",
				"Joker"
			}
			local sandboxNextWinSymbol = slot.sandboxNextWinSymbol
			local v548 = math.floor(16 * (ui.scale or 1))
			local v549 = math.floor(12 * (ui.scale or 1))
			local gap = math.floor(4 * (ui.scale or 1))
			local v550 = v546 + 44

			for i21, item2 in ipairs(v547) do
				local v551 = v550 + (i21 - 1) * (v548 + gap)

				love.graphics.setColor(0, 0, 0, 0.35)
				love.graphics.rectangle("fill", v551, v545 - 2, v548, v549, 2, 2)

				if sandboxNextWinSymbol == item2 then
					love.graphics.setColor(1, 1, 1, 0.95)
				else
					love.graphics.setColor(1, 1, 1, 0.5)
				end

				love.graphics.rectangle("line", v551, v545 - 2, v548, v549, 2, 2)

				local v552 = item2 == "Joker" and "J" or item2
				local width22 = developerFont:getWidth(v552)

				love.graphics.print(v552, v551 + math.floor((v548 - width22) / 2), v545 - 3)
			end

			local v553 = v550 + #v547 * (v548 + gap)

			love.graphics.setColor(0, 0, 0, 0.35)
			love.graphics.rectangle("fill", v553, v545 - 2, v548 + 12, v549, 2, 2)
			love.graphics.setColor(sandboxNextWinSymbol == nil and 1 or 1, sandboxNextWinSymbol == nil and 1 or 1, sandboxNextWinSymbol == nil and 1 or 1, sandboxNextWinSymbol == nil and 0.95 or 0.5)
			love.graphics.rectangle("line", v553, v545 - 2, v548 + 12, v549, 2, 2)

			local text5 = Language.getText("sandbox_random", "ko")
			local v554 = math.min(1, (v548 + 8) / math.max(1, developerFont:getWidth(text5)))

			love.graphics.print(text5, v553 + 2, v545 - 3, 0, v554, v554)

			slot._sandboxSymbolPicker = {
				x = v550,
				y = v545 - 2,
				w = #v547 * (v548 + gap) - gap,
				h = v549,
				btnW = v548,
				btnH = v549,
				gap = gap,
				symbols = v547,
				randX = v553,
				randW = v548 + 12
			}

			local v555 = v542.label.y + math.floor(70 * (ui.scale or 1))
			local v556 = v542.label.x
			local text6 = Language.getText("sandbox_rarity_label", "ko")

			love.graphics.setColor(1, 1, 1, 0.9)
			love.graphics.setFont(developerFont)
			love.graphics.print(text6, v556, v555)

			local v557 = {
				{
					label = "일반",
					key = "normal"
				},
				{
					label = "고급",
					key = "advanced"
				},
				{
					label = "희귀",
					key = "rare"
				},
				{
					label = "전설",
					key = "legendary"
				},
				{
					label = "프리즘",
					key = "prism"
				}
			}
			local sandboxNextWinGrade = slot.sandboxNextWinGrade
			local v558 = math.floor(30 * (ui.scale or 1))
			local v559 = math.floor(12 * (ui.scale or 1))
			local gap2 = math.floor(4 * (ui.scale or 1))
			local v560 = v556 + math.floor(52 * (ui.scale or 1))

			for i22, item3 in ipairs(v557) do
				item3.label = Language.getGradeLabel(item3.key, item3.label, "ko")

				local v561 = v560 + (i22 - 1) * (v558 + gap2)

				love.graphics.setColor(0, 0, 0, 0.35)
				love.graphics.rectangle("fill", v561, v555 - 2, v558, v559, 2, 2)

				if sandboxNextWinGrade == item3.key then
					love.graphics.setColor(1, 1, 1, 0.95)
				else
					love.graphics.setColor(1, 1, 1, 0.5)
				end

				love.graphics.rectangle("line", v561, v555 - 2, v558, v559, 2, 2)

				local width23 = developerFont:getWidth(item3.label)
				local v562 = math.min(1, (v558 - 4) / math.max(1, width23))

				love.graphics.print(item3.label, v561 + math.floor((v558 - width23 * v562) / 2), v555 - 3, 0, v562, v562)
			end

			local v563 = v560 + #v557 * (v558 + gap2)

			love.graphics.setColor(0, 0, 0, 0.35)
			love.graphics.rectangle("fill", v563, v555 - 2, v558 + 12, v559, 2, 2)
			love.graphics.setColor(sandboxNextWinGrade == nil and 1 or 1, sandboxNextWinGrade == nil and 1 or 1, sandboxNextWinGrade == nil and 1 or 1, sandboxNextWinGrade == nil and 0.95 or 0.5)
			love.graphics.rectangle("line", v563, v555 - 2, v558 + 12, v559, 2, 2)

			local text7 = Language.getText("sandbox_random", "ko")
			local v564 = math.min(1, (v558 + 8) / math.max(1, developerFont:getWidth(text7)))

			love.graphics.print(text7, v563 + 2, v555 - 3, 0, v564, v564)

			slot._sandboxRarityPicker = {
				x = v560,
				y = v555 - 2,
				w = #v557 * (v558 + gap2) - gap2,
				h = v559,
				btnW = v558,
				btnH = v559,
				gap = gap2,
				items = v557,
				randX = v563,
				randW = v558 + 12
			}

			local v565 = v542.label.y + math.floor(88 * (ui.scale or 1))
			local v566 = v542.label.x
			local scale13 = ui.scale or 1
			local v567 = {
				"normal",
				"advanced",
				"rare",
				"legendary",
				"prism"
			}
			local v568 = {
				prism = "P",
				legendary = "L",
				rare = "R",
				advanced = "A",
				normal = "N"
			}
			local getSandboxGradeProbabilities = battlefield.getSandboxGradeProbabilities and battlefield:getSandboxGradeProbabilities() or {}
			local sandboxGradeWeightKey = battlefield.sandboxGradeWeightKey or "normal"
			local weight = math.floor(14 * scale13)
			local v569 = math.floor(12 * scale13)
			local v570 = math.floor(4 * scale13)

			love.graphics.setColor(1, 1, 1, 0.9)
			love.graphics.setFont(developerFont)
			love.graphics.print(Language.getText("sandbox_grade_chance_label", "ko"), v566, v565)

			local v571 = v566 + math.floor(48 * scale13)
			local v572 = v571 + weight + v570
			local v573 = v572 + math.floor(30 * scale13) + v570
			local v574 = v573 + weight + v570 * 2
			local v575 = v574 + weight + v570
			local v576 = v575 + weight + v570
			local v577 = v565 - 2

			local function fn137(a1, weight2, a2, a3)
				love.graphics.setColor(0, 0, 0, 0.35)
				love.graphics.rectangle("fill", a1, v577, weight2, v569, 2, 2)
				love.graphics.setColor(1, 1, 1, a3 and 0.95 or 0.65)
				love.graphics.rectangle("line", a1, v577, weight2, v569, 2, 2)

				local width24 = developerFont:getWidth(a2)
				local v695 = math.min(1, (weight2 - 4) / math.max(1, width24))

				love.graphics.print(a2, a1 + math.floor((weight2 - width24 * v695) / 2), v577 - 1, 0, v695, v695)
			end

			fn137(v571, weight, "<", true)
			fn137(v572, math.floor(30 * scale13), v568[sandboxGradeWeightKey] or "?", true)
			fn137(v573, weight, ">", true)
			fn137(v574, weight, "-", true)
			fn137(v575, weight, "+", true)
			fn137(v576, math.floor(22 * scale13), Language.getText("sandbox_reset", "ko"), true)

			local v578 = v576 + math.floor(28 * scale13)
			local list = {}

			for i23, item4 in ipairs(v567) do
				table.insert(list, string.format("%s%d", v568[item4] or "?", math.floor((getSandboxGradeProbabilities[item4] or 0) * 100 + 0.5)))
			end

			love.graphics.setColor(1, 1, 1, 0.78)
			love.graphics.print(table.concat(list, " "), v578, v565)

			slot._sandboxGradeProbControl = {
				prev = {
					x = v571,
					y = v577,
					w = weight,
					h = v569
				},
				next = {
					x = v573,
					y = v577,
					w = weight,
					h = v569
				},
				minus = {
					x = v574,
					y = v577,
					w = weight,
					h = v569
				},
				plus = {
					x = v575,
					y = v577,
					w = weight,
					h = v569
				},
				reset = {
					x = v576,
					y = v577,
					w = math.floor(22 * scale13),
					h = v569
				}
			}
			ui._sandboxLineProb = ui._sandboxLineProb or {
				trials = 0,
				t = 0
			}

			local now11 = love.timer and love.timer.getTime and love.timer.getTime() or 0

			if ui._sandboxLineProb.p == nil or now11 - (ui._sandboxLineProb.t or 0) > 2 then
				local okSim, Sim = pcall(require, "src.game.sim")

				if okSim and Sim and type(Sim.simulateEffective) == "function" then
					local v579 = Sim.simulateEffective(5000)

					ui._sandboxLineProb.p = v579 and v579.effectiveAtLeastOne or 0
					ui._sandboxLineProb.trials = v579 and v579.trials or 0
					ui._sandboxLineProb.t = now11
				else
					ui._sandboxLineProb.p = 0
					ui._sandboxLineProb.trials = 0
					ui._sandboxLineProb.t = now11
				end
			end

			local v580 = tonumber(ui._sandboxLineProb.p or 0) or 0
			local v581 = math.max(0, math.min(100, v580 * 100))
			local formatted = string.format(Language.getText("sandbox_natural_line_chance_fmt", "ko"), v581)

			love.graphics.setColor(1, 1, 1, 0.85)
			love.graphics.setFont(developerFont)

			local v582 = math.max(v542.label.y, v542.minus.y + v542.minus.h)

			if slot and slot._sandboxRarityPicker then
				v582 = math.max(v582, slot._sandboxRarityPicker.y + slot._sandboxRarityPicker.h)
			elseif slot and slot._sandboxSymbolPicker then
				v582 = math.max(v582, slot._sandboxSymbolPicker.y + slot._sandboxSymbolPicker.h)
			end

			if slot and slot._sandboxGradeProbControl and slot._sandboxGradeProbControl.reset then
				v582 = math.max(v582, slot._sandboxGradeProbControl.reset.y + slot._sandboxGradeProbControl.reset.h)
			end

			local v583 = math.floor(4 * (ui.scale or 1))

			love.graphics.print(formatted, v542.label.x, v582 + v583)

			if false then
				local okCores3, Cores3 = pcall(require, "src.game.cores")
				local v584 = false
				local v585 = false
				local v586 = false

				if okCores3 and Cores3 and type(Cores3.getActive) == "function" then
					local v587 = Cores3.getRuntimeActive and Cores3.getRuntimeActive(fn25()) or {}

					for i24, item5 in ipairs(v587 or {}) do
						if item5 and item5.key == "Wishlamp" then
							if item5._wishJackpotNext then
								v584 = true
							end

							if item5._uiActiveThisSpin then
								v585 = true
							end

							if item5._uiActiveThisSpin and item5._uiTrigger then
								v586 = true
							end
						end
					end
				end

				local v588
				local v589 = v584 and "연속 잭팟 확률: 10% (대기)" or v585 and v586 and "연속 잭팟: 성공 (강제 5줄)" or v585 and "연속 잭팟: 시도 중 (10%)" or "연속 잭팟 확률: 0%"

				love.graphics.setColor(1, 1, 0.8, 0.85)
				love.graphics.setFont(developerFont)

				local v590 = math.max(v542.label.y, v542.minus.y + v542.minus.h)
				local v591 = math.floor(4 * (ui.scale or 1))

				love.graphics.print(v589, v542.label.x, v590 + v591 + 12)
			end

			local v592 = 0
			local v593

			if v543 and v543 == 5 then
				v592 = 1
				v593 = Language.getText("sandbox_override_note", "ko")
			else
				local okCores4, Cores4 = pcall(require, "src.game.cores")

				if okCores4 and Cores4 and type(Cores4.getActive) == "function" then
					local v594 = Cores4.getRuntimeActive and Cores4.getRuntimeActive(fn25()) or {}
					local id = battlefield and battlefield.wave and tonumber(battlefield.wave.id) or nil
					local v595 = 0
					local v596 = 0

					for i25, item6 in ipairs(v594 or {}) do
						if item6 then
							if item6.key == "Resonoscope" and item6._resonoJackpotNext then
								v595 = 0.01
							end

							if id ~= nil and item6.key == "PurusaVerdict" and (item6._purusaUsedWave or -1) ~= id then
								v596 = 0.004
							end

							if item6._uiActiveThisSpin and item6._uiTrigger and (item6.key == "Resonoscope" or item6.key == "PurusaVerdict") then
								v592 = 1
							end
						end
					end

					if v592 < 1 then
						v592 = 1 - (1 - v595) * (1 - v596)
					end
				end
			end

			local v597 = math.max(0, math.min(100, (v592 or 0) * 100))
			local v598

			if not (v592 >= 1) then
				v598 = string.format(Language.getText("sandbox_jackpot_chance_fmt", "ko"), v597)
			else
				v598 = string.format(Language.getText("sandbox_jackpot_chance_fmt", "ko"), 100) .. " " .. (v593 or Language.getText("sandbox_forced_note", "ko"))
			end

			love.graphics.setColor(0.8, 1, 0.9, 0.9)
			love.graphics.setFont(developerFont)

			local v599 = math.max(v542.label.y, v542.minus.y + v542.minus.h)
			local v600 = math.floor(4 * (ui.scale or 1))

			love.graphics.print(v598, v542.label.x, v599 + v600 + 24)
		end

		local v601 = fn78()

		if v601 then
			ui._sandboxJungsuAmt = ui._sandboxJungsuAmt or 1

			if ui._sandboxJungsuAmt < 0 then
				ui._sandboxJungsuAmt = 0
			end

			local sandboxJungsuAmt = ui._sandboxJungsuAmt

			love.graphics.setColor(1, 1, 1, 0.9)
			love.graphics.setFont(developerFont)
			love.graphics.print(Language.getText("sandbox_essence_label", "ko"), v601.label.x, v601.label.y)
			love.graphics.setColor(0, 0, 0, 0.35)
			love.graphics.rectangle("fill", v601.minus.x, v601.minus.y, v601.minus.w, v601.minus.h, 2, 2)
			love.graphics.setColor(1, 1, 1, 0.9)
			love.graphics.rectangle("line", v601.minus.x, v601.minus.y, v601.minus.w, v601.minus.h, 2, 2)
			love.graphics.print("-", v601.minus.x + 3, v601.minus.y - 1)
			love.graphics.setColor(1, 1, 1, 0.95)
			love.graphics.print(tostring(sandboxJungsuAmt), v601.valueX, v601.valueY)
			love.graphics.setColor(0, 0, 0, 0.35)
			love.graphics.rectangle("fill", v601.plus.x, v601.plus.y, v601.plus.w, v601.plus.h, 2, 2)
			love.graphics.setColor(1, 1, 1, 0.9)
			love.graphics.rectangle("line", v601.plus.x, v601.plus.y, v601.plus.w, v601.plus.h, 2, 2)
			love.graphics.print("+", v601.plus.x + 3, v601.plus.y - 1)
			love.graphics.setColor(0, 0, 0, 0.35)
			love.graphics.rectangle("fill", v601.add.x, v601.add.y, v601.add.w, v601.add.h, 2, 2)
			love.graphics.setColor(1, 1, 1, 0.9)
			love.graphics.rectangle("line", v601.add.x, v601.add.y, v601.add.w, v601.add.h, 2, 2)
			love.graphics.print(Language.getText("sandbox_add", "ko"), v601.add.x + 3, v601.add.y - 1)
		end

		local v602 = fn79()

		if v602 then
			ui._sandboxGoldAmt = ui._sandboxGoldAmt or 100

			if ui._sandboxGoldAmt < 0 then
				ui._sandboxGoldAmt = 0
			end

			local sandboxGoldAmt = ui._sandboxGoldAmt

			love.graphics.setColor(1, 1, 1, 0.9)
			love.graphics.setFont(developerFont)
			love.graphics.print(Language.getText("sandbox_gold_label", "ko"), v602.label.x, v602.label.y)
			love.graphics.setColor(0, 0, 0, 0.35)
			love.graphics.rectangle("fill", v602.minus.x, v602.minus.y, v602.minus.w, v602.minus.h, 2, 2)
			love.graphics.setColor(1, 1, 1, 0.9)
			love.graphics.rectangle("line", v602.minus.x, v602.minus.y, v602.minus.w, v602.minus.h, 2, 2)
			love.graphics.print("-", v602.minus.x + 3, v602.minus.y - 1)
			love.graphics.setColor(1, 1, 1, 0.95)
			love.graphics.print(tostring(sandboxGoldAmt), v602.valueX, v602.valueY)
			love.graphics.setColor(0, 0, 0, 0.35)
			love.graphics.rectangle("fill", v602.plus.x, v602.plus.y, v602.plus.w, v602.plus.h, 2, 2)
			love.graphics.setColor(1, 1, 1, 0.9)
			love.graphics.rectangle("line", v602.plus.x, v602.plus.y, v602.plus.w, v602.plus.h, 2, 2)
			love.graphics.print("+", v602.plus.x + 3, v602.plus.y - 1)
			love.graphics.setColor(0, 0, 0, 0.35)
			love.graphics.rectangle("fill", v602.add.x, v602.add.y, v602.add.w, v602.add.h, 2, 2)
			love.graphics.setColor(1, 1, 1, 0.9)
			love.graphics.rectangle("line", v602.add.x, v602.add.y, v602.add.w, v602.add.h, 2, 2)
			love.graphics.print(Language.getText("sandbox_add", "ko"), v602.add.x + 3, v602.add.y - 1)
		end

		love.graphics.pop()
	end

	if battlefield and battlefield.sandboxMode and battlefield.mode ~= "battle" then
		love.graphics.push("all")

		local developerFont2 = require("src.data.font_resolver").developerFont(ui.font)
		local v603 = fn80()

		if v603 then
			battlefield._coreIds = battlefield._coreIds or (function()
				local okCores5, Cores5 = pcall(require, "src.game.cores")
				local v695 = okCores5 and Cores5 and Cores5.getIds and Cores5.getIds() or {}

				return #v695 > 0 and v695 or {
					"01"
				}
			end)()
			battlefield._coreIdx = math.max(1, math.floor(battlefield._coreIdx or 1))

			if battlefield._coreIdx > #battlefield._coreIds then
				battlefield._coreIdx = #battlefield._coreIds
			end

			local coreIdx = battlefield._coreIds[battlefield._coreIdx] or "-"

			love.graphics.setColor(1, 1, 1, 0.9)
			love.graphics.setFont(developerFont2)
			love.graphics.print(Language.getText("sandbox_core_id_label", "ko"), v603.label.x, v603.label.y)
			love.graphics.setColor(0, 0, 0, 0.35)
			love.graphics.rectangle("fill", v603.minus.x, v603.minus.y, v603.minus.w, v603.minus.h, 2, 2)
			love.graphics.setColor(1, 1, 1, 0.9)
			love.graphics.rectangle("line", v603.minus.x, v603.minus.y, v603.minus.w, v603.minus.h, 2, 2)
			love.graphics.print("-", v603.minus.x + 3, v603.minus.y - 1)
			love.graphics.setColor(1, 1, 1, 0.95)
			love.graphics.print(tostring(coreIdx), v603.valueX, v603.valueY)
			love.graphics.setColor(0, 0, 0, 0.35)
			love.graphics.rectangle("fill", v603.plus.x, v603.plus.y, v603.plus.w, v603.plus.h, 2, 2)
			love.graphics.setColor(1, 1, 1, 0.9)
			love.graphics.rectangle("line", v603.plus.x, v603.plus.y, v603.plus.w, v603.plus.h, 2, 2)
			love.graphics.print("+", v603.plus.x + 3, v603.plus.y - 1)
			love.graphics.setColor(0, 0, 0, 0.35)
			love.graphics.rectangle("fill", v603.equip.x, v603.equip.y, v603.equip.w, v603.equip.h, 2, 2)
			love.graphics.setColor(1, 1, 1, 0.9)
			love.graphics.rectangle("line", v603.equip.x, v603.equip.y, v603.equip.w, v603.equip.h, 2, 2)
			love.graphics.print(Language.getText("sandbox_equip", "ko"), v603.equip.x + 4, v603.equip.y - 1)

			if v603.alert then
				love.graphics.setColor(0, 0, 0, 0.35)
				love.graphics.rectangle("fill", v603.alert.x, v603.alert.y, v603.alert.w, v603.alert.h, 2, 2)
				love.graphics.setColor(1, 1, 1, 0.9)
				love.graphics.rectangle("line", v603.alert.x, v603.alert.y, v603.alert.w, v603.alert.h, 2, 2)
				love.graphics.print(Language.getText("sandbox_alert", "ko"), v603.alert.x + 4, v603.alert.y - 1)
			end
		end

		love.graphics.pop()
	end

	if battlefield and battlefield.sandboxMode and battlefield.mode ~= "battle" then
		love.graphics.push("all")

		local developerFont3 = require("src.data.font_resolver").developerFont(ui.font)
		local v604 = fn81()

		if v604 then
			local okItem3, Item3 = pcall(require, "src.game.item")
			local v605 = okItem3 and Item3 and Item3.getAll and Item3.getAll() or {}

			battlefield._sandboxItemIndex = math.max(1, math.floor(battlefield._sandboxItemIndex or 1))

			if #v605 > 0 and battlefield._sandboxItemIndex > #v605 then
				battlefield._sandboxItemIndex = #v605
			end

			local sandboxForcedNextItemId = ui and ui._sandboxForcedNextItemId
			local v606 = sandboxForcedNextItemId and Item3 and Item3.getById and Item3.getById(sandboxForcedNextItemId) or #v605 > 0 and v605[battlefield._sandboxItemIndex] or nil
			local v607 = "ko"
			local v608 = "-"

			if v606 then
				local name = tostring(v606.name or "")
				local itemName = Language.getItemName(v606.id, name, v607)

				if v607 ~= "en" then
					itemName = tostring(itemName or ""):gsub("%s*%b()$", "")
				end

				v608 = tostring(v606.id) .. " " .. tostring(itemName or "")
			end

			love.graphics.setFont(developerFont3)
			love.graphics.setColor(1, 1, 1, 0.9)
			love.graphics.print(Language.getText("next_item_label", v607), v604.label.x, v604.label.y)

			for i26, item7 in ipairs({
				v604.minus,
				v604.plus,
				v604.clear
			}) do
				love.graphics.setColor(0, 0, 0, 0.35)
				love.graphics.rectangle("fill", item7.x, item7.y, item7.w, item7.h, 2, 2)
				love.graphics.setColor(1, 1, 1, 0.9)
				love.graphics.rectangle("line", item7.x, item7.y, item7.w, item7.h, 2, 2)
			end

			love.graphics.print("-", v604.minus.x + 3, v604.minus.y - 1)
			love.graphics.print("+", v604.plus.x + 3, v604.plus.y - 1)
			love.graphics.print(Language.getText("clear_label", v607), v604.clear.x + 4, v604.clear.y - 1)
			love.graphics.setColor(sandboxForcedNextItemId and 1 or 0.72, sandboxForcedNextItemId and 0.84 or 0.72, sandboxForcedNextItemId and 0.32 or 0.72, 1)
			love.graphics.print(v608, v604.valueX, v604.valueY)
		end

		love.graphics.pop()
	end

	require("src.ui.flow").awakening.drawPicker(ui, battlefield)

	if ui and ui.pauseOverlayState then
		local active11 = ui.pauseOverlayState.active
	end

	local active12 = ui and ui._suddenDeathAlertBanner and ui._suddenDeathAlertBanner.active or false

	if Render and Render.drawSuddenDeathAlertBanner then
		Render.drawSuddenDeathAlertBanner(ui, battlefield, loadedAssets)
	end

	if drawStageIntroBanner then
		drawStageIntroBanner()
	end

	love.graphics.pop()

	if battlefield and battlefield.awakeningModal and battlefield.awakeningModal.doors then
		love.graphics.push("all")
		love.graphics.translate(screenOffsetX, screenOffsetY)
		love.graphics.scale(screenScaleX or screenScale, screenScaleY or screenScale)
		require("src.ui.flow").abyss_doors.draw(ui, battlefield, battlefield.awakeningModal)
		love.graphics.pop()
	end

	if Render and Render.drawCoreSelectModal then
		love.graphics.push()
		love.graphics.translate(screenOffsetX, screenOffsetY)
		love.graphics.scale(screenScaleX or screenScale, screenScaleY or screenScale)
		Render.drawCoreSelectModal(ui, loadedAssets)
		love.graphics.pop()
	end

	if not active12 and tooltip and battlefield and not battlefield.gameOver then
		if battlefield.awakeningModal and v8 and v9 and (not ui or not ui.pauseOverlayState or not ui.pauseOverlayState.active and not ui.pauseOverlayState.settingsMode) and (not Tutorial or not Tutorial.isActive or not Tutorial.isActive()) then
			tooltip.mouseX, tooltip.mouseY = v8, v9
		end

		love.graphics.push()
		love.graphics.translate(screenOffsetX, screenOffsetY)
		love.graphics.scale(screenScaleX or screenScale, screenScaleY or screenScale)
		tooltip:draw(battlefield)
		love.graphics.pop()
	end

	love.graphics.setStencilTest()
	love.graphics.setShader()

	if tooltip and v8 then
		tooltip.mouseX, tooltip.mouseY = v8, v9
	end

	local function fn138(a1)
		local ui2 = loadedAssets and loadedAssets.ui
		local optionWindowRope = ui2 and ui2.optionWindowRope
		local optionWindow = ui2 and ui2.optionWindow
		local pauseBackground2 = ui2 and ui2.pauseBackground
		local optionPaperBackground = ui2 and ui2.optionPaperBackground
		local optionWindowTopbar = ui2 and ui2.optionWindowTopbar
		local playtimeBackground = ui2 and ui2.playtimeBackground
		local creditsBackground = ui2 and ui2.creditsBackground
		local optionButtonRope = ui2 and ui2.optionButtonRope
		local playButtonDark = ui2 and ui2.playButtonDark
		local playButton = ui2 and ui2.playButton
		local replayButtonDark = ui2 and ui2.replayButtonDark
		local replayButton = ui2 and ui2.replayButton
		local forfeitButtonDark = ui2 and ui2.forfeitButtonDark
		local forfeitButton = ui2 and ui2.forfeitButton
		local optionButtonDark = ui2 and ui2.optionButtonDark
		local optionButton = ui2 and ui2.optionButton
		local toMainMenuButtonDark = ui2 and ui2.toMainMenuButtonDark
		local toMainMenuButton = ui2 and ui2.toMainMenuButton
		local pauseOverlayState5 = ui and ui.pauseOverlayState

		if pauseOverlayState5 and (optionWindowRope or optionWindow) then
			love.graphics.push()
			love.graphics.translate(screenOffsetX, screenOffsetY)
			love.graphics.scale(screenScaleX or screenScale, screenScaleY or screenScale)

			local v695 = math.floor((pauseOverlayState5.y or 0) + 0.5)
			local v696 = pauseOverlayState5 and pauseOverlayState5.settingsMode == true
			local settingsMode2 = pauseOverlayState5 and pauseOverlayState5._settingsPending and not pauseOverlayState5.settingsMode
			local pauseOverlay4 = ui and ui.pauseOverlay or {}
			local settingsDelaySec = pauseOverlay4 and pauseOverlay4.settingsDelaySec or 0.35
			local settingsT = pauseOverlayState5 and pauseOverlayState5._settingsT or 0
			local v697 = settingsMode2 and math.min(1, settingsT / math.max(0.0001, settingsDelaySec)) or 0

			local function fn141(a2)
				return 1 - (1 - a2) * (1 - a2) * (1 - a2)
			end

			local v698 = fn141(v697)
			local v699 = 28

			if not a1 then
				local pauseOverlay5 = ui and ui.pauseOverlay or {}
				local v700 = PauseMotion.progress(pauseOverlayState5, pauseOverlay5, ui and ui.virtual and ui.virtual.H)

				if pauseOverlayState5.codexOpen and not pauseOverlayState5.codexDirect then
					v700 = 1
				end

				local v701 = 0.65 * v700

				if v701 > 0 then
					love.graphics.setColor(0, 0, 0, v701)
					love.graphics.rectangle("fill", 0, 0, ui.virtual.W, ui.virtual.H)
					love.graphics.setColor(1, 1, 1, 1)
				end
			end

			if optionWindow then
				love.graphics.setColor(1, 1, 1, 1)
				love.graphics.draw(optionWindow, 0, v695)
			end

			local pauseBackground3 = ui and ui.pauseOverlay and ui.pauseOverlay.pauseBackground

			if pauseBackground2 and pauseBackground3 and pauseBackground3.enabled ~= false then
				local scale14 = pauseBackground3.scale or 1
				local offsetX3 = math.floor((pauseBackground3.offsetX or 0) + (pauseOverlayState5.forfeitShown and pauseOverlay4.forfeitNoteShiftX or 0) + 0.5)
				local offsetY3 = math.floor((pauseBackground3.offsetY or 0) + 0.5)
				local v702 = offsetY3
				local v703 = 1

				if settingsMode2 and not v696 then
					v702 = offsetY3 - v699 * v698
					v703 = 1 - v698
				elseif v696 then
					local v704 = 0.08
					local v705 = 0.45
					local settingsPaperT = pauseOverlayState5.settingsPaperT or 0
					local v706

					if not (settingsPaperT < v704) then
						local v707 = math.min(1, (settingsPaperT - v704) / v705)
						local v708 = fn141(v707)

						v703 = v707
						v706 = -40 * (1 - v708)
					else
						v703 = 0
						v706 = -40
					end

					v702 = offsetY3 + v706
				end

				love.graphics.setColor(1, 1, 1, v703)
				love.graphics.draw(pauseBackground2, offsetX3, v695 + v702, 0, scale14, scale14)
				love.graphics.setColor(1, 1, 1, 1)
			end

			if not v696 then
				local playtimeBackground2 = ui and ui.pauseOverlay and ui.pauseOverlay.playtimeBackground

				if playtimeBackground and playtimeBackground2 and playtimeBackground2.enabled ~= false then
					local scale15 = playtimeBackground2.scale or 1
					local offsetX4 = math.floor((playtimeBackground2.offsetX or 0) + 0.5)
					local offsetY4 = math.floor((playtimeBackground2.offsetY or 0) + 0.5) - v699 * v698
					local v709 = 1 - v698

					love.graphics.setColor(1, 1, 1, v709)
					love.graphics.draw(playtimeBackground, offsetX4, v695 + offsetY4, 0, scale15, scale15)
					love.graphics.setColor(1, 1, 1, 1)
				end
			end

			local hiddenY3 = pauseOverlay4 and pauseOverlay4.hiddenY or -(ui and ui.virtual and ui.virtual.H or 128)

			if (pauseOverlayState5.active == true or v695 > hiddenY3 + 0.5) and not v696 and not settingsMode2 then
				local creditsBackground2 = ui and ui.pauseOverlay and ui.pauseOverlay.creditsBackground

				if creditsBackground and creditsBackground2 and creditsBackground2.enabled ~= false then
					local scale16 = creditsBackground2.scale or 1
					local offsetX5 = math.floor((creditsBackground2.offsetX or 0) + 0.5)
					local offsetY5 = math.floor((creditsBackground2.offsetY or 0) + 0.5)
					local v710 = 1

					love.graphics.setColor(1, 1, 1, v710)
					love.graphics.draw(creditsBackground, offsetX5, v695 + offsetY5, 0, scale16, scale16)
					love.graphics.setColor(1, 1, 1, 1)

					if __slotDrawCreditsScroll then
						__slotDrawCreditsScroll(ui, creditsBackground, offsetX5, v695 + offsetY5, scale16, v710)
					end
				end
			end

			if v696 then
				local optionPaperBackground2 = ui and ui.pauseOverlay and ui.pauseOverlay.optionPaperBackground

				if optionPaperBackground and optionPaperBackground2 and optionPaperBackground2.enabled ~= false then
					local scale17 = optionPaperBackground2.scale or 1
					local v711 = math.floor(optionPaperBackground:getWidth() * scale17 + 0.5)
					local v712 = math.floor((ui.virtual.W - v711) / 2)
					local offsetY6 = math.floor((optionPaperBackground2.offsetY or 0) + 0.5)
					local v713 = 0.08
					local v714 = 0.45
					local settingsPaperT2 = pauseOverlayState5.settingsPaperT or 0
					local v715
					local v716
					local v717

					if settingsPaperT2 < v713 then
						v715 = 0
						v717 = -40
					else
						local v718 = math.min(1, (settingsPaperT2 - v713) / v714)
						local v719 = fn141(v718)

						v715 = v718
						v717 = -40 * (1 - v719)
					end

					local v720 = offsetY6 + v717

					love.graphics.setColor(1, 1, 1, v715)
					love.graphics.draw(optionPaperBackground, v712, v695 + v720, 0, scale17, scale17)
					love.graphics.setColor(1, 1, 1, 1)

					if v696 and v715 > 0 then
						local weight2 = math.floor(optionPaperBackground:getWidth() * scale17 + 0.5)
						local v721 = math.floor(optionPaperBackground:getHeight() * scale17 + 0.5)
						local v722, v723, v724, v725 = fn99(v712, v695 + v720, weight2, v721, optionPaperBackground2)
						local v726, v727, v728, v729 = fn101(v722, v723, v724, v725)
						local v730 = fn98("pause")
						local settingsScrollY = pauseOverlayState5.settingsScrollY or 0

						fn107(v726, v727, v728, v729, settingsScrollY, v730, pauseOverlayState5)
						love.graphics.setColor(1, 1, 1, 1)
					end
				end
			end

			local playtimeText = ui and ui.pauseOverlay and ui.pauseOverlay.playtimeText
			local playtimeBackground3 = ui and ui.pauseOverlay and ui.pauseOverlay.playtimeBackground

			if not v696 and playtimeText and playtimeText.enabled ~= false and playtimeBackground and playtimeBackground3 then
				local prevFont2 = love.graphics.getFont()
				local fontPauseTitle = ui and ui.fontPauseTitle or prevFont2

				if fontPauseTitle then
					love.graphics.setFont(fontPauseTitle)
				end

				local width24 = playtimeBackground:getWidth()
				local height14 = playtimeBackground:getHeight()
				local offsetX6 = math.floor((playtimeBackground3.offsetX or 0) + 0.5)
				local offsetY7 = math.floor((playtimeBackground3.offsetY or 0) + 0.5) - v699 * v698
				local v731 = 1 - v698
				local v732 = offsetX6 + math.floor(width24 * 0.5 + 0.5)
				local text8 = Language.getText("play_time_label", _G.currentGameLang or "ko")

				if text8 ~= "" then
					local titleScale = playtimeText.titleScale or 1
					local v733 = fontPauseTitle and fontPauseTitle:getWidth(text8) or 0
					local v734

					if playtimeText.align ~= "left" then
						v734 = math.floor(v732 - v733 * titleScale * 0.5 + (playtimeText.offsetX or 0) + 0.5)
					else
						v734 = offsetX6 + (playtimeText.offsetX or 0)
					end

					local v735 = offsetY7 + math.floor((playtimeText.yFracTitle or 0.18) * height14 + 0.5)
					local v736 = math.floor(v695 + v735 + (playtimeText.titleOffsetY or 0) + 0.5)
					local titleColor = playtimeText.titleColor or {
						1,
						1,
						1,
						1
					}

					love.graphics.setColor(titleColor[1] or 1, titleColor[2] or 1, titleColor[3] or 1, (titleColor[4] or 1) * v731)

					local titleMaxW = playtimeText.titleMaxW

					if not fontPauseTitle or not titleMaxW or playtimeText.align == "left" or not (titleMaxW < v733 * titleScale) then
						love.graphics.print(text8, v734, v736, 0, titleScale, titleScale)
					else
						local TextFit = require("src.ui.widgets").text_fit
						local v737 = TextFit.fit(text8, titleMaxW, fontPauseTitle, {
							scale = titleScale,
							lang = _G.currentGameLang or "ko"
						})

						TextFit.draw(v737, math.floor(v732 - titleMaxW * 0.5 + (playtimeText.offsetX or 0) + 0.5), v736, titleMaxW, math.ceil(fontPauseTitle:getHeight() * titleScale), {
							align = "center",
							key = "pause_play_time"
						})
					end
				end

				local v738 = fn40(s37 or 0)

				if v738 ~= "" then
					local timeScale = playtimeText.timeScale or 1
					local v739 = fontPauseTitle and fontPauseTitle:getWidth(v738) or 0
					local v740

					if playtimeText.align == "left" then
						v740 = offsetX6 + (playtimeText.offsetX or 0)
					else
						v740 = math.floor(v732 - v739 * timeScale * 0.5 + (playtimeText.offsetX or 0) + 0.5)
					end

					local v741 = offsetY7 + math.floor((playtimeText.yFracTime or 0.35) * height14 + 0.5)
					local v742 = math.floor(v695 + v741 + (playtimeText.timeOffsetY or 0) + 0.5)
					local timeColor = playtimeText.timeColor or {
						1,
						1,
						1,
						1
					}

					love.graphics.setColor(timeColor[1] or 1, timeColor[2] or 1, timeColor[3] or 1, (timeColor[4] or 1) * v731)
					love.graphics.print(v738, v740, v742, 0, timeScale, timeScale)
				end

				love.graphics.setColor(1, 1, 1, 1)

				if prevFont2 then
					love.graphics.setFont(prevFont2)
				end
			end

			local pauseTitle = ui and ui.pauseOverlay and ui.pauseOverlay.pauseTitle

			if pauseTitle and pauseTitle.enabled ~= false and pauseBackground2 then
				local prevFont3 = love.graphics.getFont()
				local fontPauseTitle2 = ui and ui.fontPauseTitle or prevFont3

				if fontPauseTitle2 then
					love.graphics.setFont(fontPauseTitle2)
				end

				local language = ui and ui.menuSettings and ui.menuSettings.language or "ko"
				local text9 = Language.getText(pauseTitle.text or "menu_pause", language)
				local settingsText = pauseTitle.settingsText or Language.getText("settings_title", language)

				if pauseOverlayState5 and pauseOverlayState5.page == "controls" then
					settingsText = Language.getText("controls_title", language)
				end

				local v743

				if v696 then
					v743 = tostring(settingsText)
				else
					v743 = tostring(text9)
				end

				local scale18 = pauseTitle.scale or 1
				local width25 = pauseBackground2:getWidth()
				local height15 = pauseBackground2:getHeight()
				local offsetX7 = math.floor((ui and ui.pauseOverlay and ui.pauseOverlay.pauseBackground and ui.pauseOverlay.pauseBackground.offsetX or 0) + (pauseOverlayState5 and pauseOverlayState5.forfeitShown and pauseOverlay4.forfeitNoteShiftX or 0) + 0.5)
				local offsetY8 = math.floor((ui and ui.pauseOverlay and ui.pauseOverlay.pauseBackground and ui.pauseOverlay.pauseBackground.offsetY or 0) + 0.5)
				local v744 = offsetY8
				local v745 = 1

				if settingsMode2 and not v696 then
					v744 = offsetY8 - v699 * v698
					v745 = 1 - v698
				elseif v696 then
					local v746 = 0.08
					local v747 = 0.45
					local settingsPaperT3 = pauseOverlayState5.settingsPaperT or 0

					if settingsPaperT3 < v746 then
						v745 = 0
						v744 = offsetY8 - 40
					else
						local v748 = math.min(1, (settingsPaperT3 - v746) / v747)
						local v749 = fn141(v748)

						v745 = v748
						v744 = offsetY8 - 40 * (1 - v749)
					end
				end

				local v750 = offsetX7 + math.floor(width25 * 0.5 + 0.5)
				local v751 = v744 + math.floor((pauseTitle.yFrac or 0.22) * height15 + 0.5)
				local v752 = fontPauseTitle2 and fontPauseTitle2:getWidth(v743) or 0
				local v753

				if pauseTitle.align ~= "left" then
					v753 = math.floor(v750 - v752 * scale18 * 0.5 + (pauseTitle.offsetX or 0) + 0.5)
				else
					v753 = offsetX7 + (pauseTitle.offsetX or 0)
				end

				local v754 = math.floor(v695 + v751 + (pauseTitle.offsetY or 0) + 0.5)
				local color12 = pauseTitle.color or {
					1,
					1,
					1,
					1
				}

				love.graphics.setColor(color12[1] or 1, color12[2] or 1, color12[3] or 1, v745 * (color12[4] or 1))
				love.graphics.print(v743, v753, v754, 0, scale18, scale18)
				love.graphics.setColor(1, 1, 1, 1)

				if prevFont3 then
					love.graphics.setFont(prevFont3)
				end
			end

			local buttonRopes = ui and ui.pauseOverlay and ui.pauseOverlay.buttonRopes

			if optionButtonRope and buttonRopes and buttonRopes.enabled and buttonRopes.positions then
				local scale19 = buttonRopes.scale or 1
				local offsetX8 = math.floor((buttonRopes.offsetX or 0) + 0.5)
				local offsetY9 = math.floor((buttonRopes.offsetY or 0) + 0.5)

				love.graphics.setColor(1, 1, 1, 1)

				local motion = buttonRopes.motion
				local now13 = love.timer and love.timer.getTime and love.timer.getTime() or 0

				local function fn142(idx10)
					if motion and motion.enabled and (motion.amplitudePx or 0) > 0 and (motion.periodSec or 0) > 0 then
						local amplitudePx = motion.amplitudePx or 0
						local v810 = 2 * math.pi / (motion.periodSec or 1)
						local v811 = (motion.basePhase or 0) + (idx10 - 1) * (motion.phaseStep or 0)
						local v812 = amplitudePx * math.sin(v811 + v810 * now13)

						return math.floor(v812 + 0.5)
					end

					return 0
				end

				local list2 = {}

				for i32, position in ipairs(buttonRopes.positions) do
					local v755 = math.floor((position.x or 0) + offsetX8 + 0.5)

					table.insert(list2, {
						idx = i32,
						x = v755
					})
				end

				table.sort(list2, function(a, b)
					return a.x < b.x
				end)

				local idx2 = list2[1] and list2[1].idx or nil
				local idx3 = list2[2] and list2[2].idx or nil
				local idx4 = list2[3] and list2[3].idx or nil
				local idx5 = list2[4] and list2[4].idx or nil

				if not list2[5] or not list2[5].idx then
					local v756
				end

				local forfeitButtonDark2 = ui and ui.pauseOverlay and ui.pauseOverlay.forfeitButtonDark
				local idx6 = list2[5] and list2[5].idx or nil
				local forfeitShown = forfeitButtonDark2 and forfeitButtonDark2.enabled and pauseOverlayState5 and pauseOverlayState5.forfeitShown and true or false
				local idx7, idx8, idx9 = forfeitShown and idx6 or nil, idx4, idx5
				local playButtonDark2 = ui and ui.pauseOverlay and ui.pauseOverlay.playButtonDark
				local playHovered = pauseOverlayState5 and pauseOverlayState5.playHovered or false
				local v757
				local v758
				local v759
				local buttonRopeDrop = pauseOverlayState5 and pauseOverlayState5.buttonRopeDrop and idx2 and pauseOverlayState5.buttonRopeDrop[idx2] or 0

				if (playButtonDark or playButton) and playButtonDark2 and playButtonDark2.enabled and idx2 then
					local positions = buttonRopes.positions[idx2]
					local scale20 = playButtonDark2.scale or 1
					local offsetX9 = math.floor((playButtonDark2.offsetX or 0) + 0.5)
					local offsetY10 = math.floor((playButtonDark2.offsetY or 0) + 0.5)
					local v760 = math.floor((positions.x or 0) + offsetX8 + offsetX9 + 0.5)
					local v761 = math.floor((positions.y or 0) + offsetY9 + v695 + offsetY10 + fn142(idx2) + buttonRopeDrop + 0.5)
					local v762 = playButtonDark and playButtonDark:getWidth() or playButton and playButton:getWidth() or 0
					local v763 = v760

					if playButtonDark2.alignCenterX then
						v763 = math.floor(v760 - v762 * scale20 * 0.5 + 0.5)
					end

					local v764, v765 = v763, v761, scale20

					if Controller and playButtonDark and not v696 then
						local v766 = math.floor((positions.y or 0) + offsetY9 + v695 + offsetY10 + 0.5)
						local v767, v768, v769, v770 = require("src.ui.widgets").rope_button.bounds(playButtonDark, v763, v766, scale20, playButtonDark2.hoverDropPx, motion)

						Controller.mark("pause", "play", v767, v768, v769, v770, {
							default = true,
							order = 1
						})
					end

					love.graphics.setColor(1, 1, 1, 1)

					if playHovered and playButton then
						love.graphics.draw(playButton, v763, v761, 0, scale20, scale20)
					elseif playButtonDark then
						love.graphics.draw(playButtonDark, v763, v761, 0, scale20, scale20)
					end
				end

				local replayButtonDark2 = ui and ui.pauseOverlay and ui.pauseOverlay.replayButtonDark
				local v771 = (ui and ui._restartConfirm and ui._restartConfirm.active) == true and (ui._restartConfirm.action == "restart" or ui._restartConfirm.action == nil)
				local replayHovered = (pauseOverlayState5 and pauseOverlayState5.replayHovered or v771) and true or false
				local buttonRopeDrop2 = pauseOverlayState5 and pauseOverlayState5.buttonRopeDrop and idx3 and pauseOverlayState5.buttonRopeDrop[idx3] or 0

				if (replayButtonDark or replayButton) and replayButtonDark2 and replayButtonDark2.enabled and idx3 then
					local positions2 = buttonRopes.positions[idx3]
					local scale21 = replayButtonDark2.scale or 1
					local offsetX10 = math.floor((replayButtonDark2.offsetX or 0) + 0.5)
					local offsetY11 = math.floor((replayButtonDark2.offsetY or 0) + 0.5)
					local v772 = math.floor((positions2.x or 0) + offsetX8 + offsetX10 + 0.5)
					local v773 = math.floor((positions2.y or 0) + offsetY9 + v695 + offsetY11 + fn142(idx3) + buttonRopeDrop2 + 0.5)
					local v774 = replayButtonDark and replayButtonDark:getWidth() or replayButton and replayButton:getWidth() or 0
					local v775 = v772

					if replayButtonDark2.alignCenterX then
						v775 = math.floor(v772 - v774 * scale21 * 0.5 + 0.5)
					end

					if Controller and replayButtonDark and not v696 then
						local v776 = math.floor((positions2.y or 0) + offsetY9 + v695 + offsetY11 + 0.5)
						local v777, v778, v779, v780 = require("src.ui.widgets").rope_button.bounds(replayButtonDark, v775, v776, scale21, replayButtonDark2.hoverDropPx, motion)

						Controller.mark("pause", "replay", v777, v778, v779, v780, {
							order = 2
						})
					end

					love.graphics.setColor(1, 1, 1, 1)

					if replayHovered and replayButton then
						love.graphics.draw(replayButton, v775, v773, 0, scale21, scale21)
					elseif replayButtonDark then
						love.graphics.draw(replayButtonDark, v775, v773, 0, scale21, scale21)
					end
				end

				local forfeitButtonDark3 = ui and ui.pauseOverlay and ui.pauseOverlay.forfeitButtonDark
				local forfeitHovered = pauseOverlayState5 and pauseOverlayState5.forfeitHovered or false
				local buttonRopeDrop3 = pauseOverlayState5 and pauseOverlayState5.buttonRopeDrop and idx7 and pauseOverlayState5.buttonRopeDrop[idx7] or 0

				if (forfeitButtonDark or forfeitButton) and forfeitButtonDark3 and forfeitButtonDark3.enabled and idx7 then
					local positions3 = buttonRopes.positions[idx7]
					local scale22 = forfeitButtonDark3.scale or 1
					local offsetX11 = math.floor((forfeitButtonDark3.offsetX or 0) + 0.5)
					local offsetY12 = math.floor((forfeitButtonDark3.offsetY or 0) + 0.5)
					local v781 = math.floor((positions3.x or 0) + offsetX8 + offsetX11 + 0.5)
					local v782 = math.floor((positions3.y or 0) + offsetY9 + v695 + offsetY12 + fn142(idx7) + buttonRopeDrop3 + 0.5)
					local v783 = forfeitButtonDark and forfeitButtonDark:getWidth() or forfeitButton and forfeitButton:getWidth() or 0
					local v784 = v781

					if forfeitButtonDark3.alignCenterX then
						v784 = math.floor(v781 - v783 * scale22 * 0.5 + 0.5)
					end

					if Controller and forfeitButtonDark and not v696 then
						local v785 = math.floor((positions3.y or 0) + offsetY9 + v695 + offsetY12 + 0.5)
						local v786, v787, v788, v789 = require("src.ui.widgets").rope_button.bounds(forfeitButtonDark, v784, v785, scale22, forfeitButtonDark3.hoverDropPx, motion)

						Controller.mark("pause", "forfeit", v786, v787, v788, v789, {
							order = 6
						})
					end

					love.graphics.setColor(1, 1, 1, 1)

					if forfeitHovered and forfeitButton then
						love.graphics.draw(forfeitButton, v784, v782, 0, scale22, scale22)
					elseif forfeitButtonDark then
						love.graphics.draw(forfeitButtonDark, v784, v782, 0, scale22, scale22)
					end
				end

				local optionButtonDark2 = ui and ui.pauseOverlay and ui.pauseOverlay.optionButtonDark
				local optionHovered = (pauseOverlayState5 and pauseOverlayState5.optionHovered or v696 == true) and true or false
				local buttonRopeDrop4 = pauseOverlayState5 and pauseOverlayState5.buttonRopeDrop and idx8 and pauseOverlayState5.buttonRopeDrop[idx8] or 0

				if (optionButtonDark or optionButton) and optionButtonDark2 and optionButtonDark2.enabled and idx8 then
					local positions4 = buttonRopes.positions[idx8]
					local scale23 = optionButtonDark2.scale or 1
					local offsetX12 = math.floor((optionButtonDark2.offsetX or 0) + 0.5)
					local offsetY13 = math.floor((optionButtonDark2.offsetY or 0) + 0.5)
					local v790 = math.floor((positions4.x or 0) + offsetX8 + offsetX12 + 0.5)
					local v791 = math.floor((positions4.y or 0) + offsetY9 + v695 + offsetY13 + fn142(idx8) + buttonRopeDrop4 + 0.5)
					local v792 = optionButtonDark and optionButtonDark:getWidth() or optionButton and optionButton:getWidth() or 0
					local v793 = v790

					if optionButtonDark2.alignCenterX then
						v793 = math.floor(v790 - v792 * scale23 * 0.5 + 0.5)
					end

					if Controller and optionButtonDark and not v696 then
						local v794 = math.floor((positions4.y or 0) + offsetY9 + v695 + offsetY13 + 0.5)
						local v795, v796, v797, v798 = require("src.ui.widgets").rope_button.bounds(optionButtonDark, v793, v794, scale23, optionButtonDark2.hoverDropPx, motion)

						Controller.mark("pause", "option", v795, v796, v797, v798, {
							order = 4
						})
					end

					love.graphics.setColor(1, 1, 1, 1)

					if optionHovered and optionButton then
						love.graphics.draw(optionButton, v793, v791, 0, scale23, scale23)
					elseif optionButtonDark then
						love.graphics.draw(optionButtonDark, v793, v791, 0, scale23, scale23)
					end
				end

				local toMainMenuButtonDark2 = ui and ui.pauseOverlay and ui.pauseOverlay.toMainMenuButtonDark
				local toMainHovered = pauseOverlayState5 and pauseOverlayState5.toMainHovered or false
				local buttonRopeDrop5 = pauseOverlayState5 and pauseOverlayState5.buttonRopeDrop and idx9 and pauseOverlayState5.buttonRopeDrop[idx9] or 0

				if (toMainMenuButtonDark or toMainMenuButton) and toMainMenuButtonDark2 and toMainMenuButtonDark2.enabled and idx9 then
					local positions5 = buttonRopes.positions[idx9]
					local scale24 = toMainMenuButtonDark2.scale or 1
					local offsetX13 = math.floor((toMainMenuButtonDark2.offsetX or 0) + 0.5)
					local offsetY14 = math.floor((toMainMenuButtonDark2.offsetY or 0) + 0.5)
					local v799 = math.floor((positions5.x or 0) + offsetX8 + offsetX13 + 0.5)
					local v800 = math.floor((positions5.y or 0) + offsetY9 + v695 + offsetY14 + fn142(idx9) + buttonRopeDrop5 + 0.5)
					local v801 = toMainMenuButtonDark and toMainMenuButtonDark:getWidth() or toMainMenuButton and toMainMenuButton:getWidth() or 0
					local v802 = v799

					if toMainMenuButtonDark2.alignCenterX then
						v802 = math.floor(v799 - v801 * scale24 * 0.5 + 0.5)
					end

					if Controller and toMainMenuButtonDark and not v696 then
						local v803 = math.floor((positions5.y or 0) + offsetY9 + v695 + offsetY14 + 0.5)
						local v804, v805, v806, v807 = require("src.ui.widgets").rope_button.bounds(toMainMenuButtonDark, v802, v803, scale24, toMainMenuButtonDark2.hoverDropPx, motion)

						Controller.mark("pause", "tomain", v804, v805, v806, v807, {
							order = 5
						})
					end

					love.graphics.setColor(1, 1, 1, 1)

					if toMainHovered and toMainMenuButton then
						love.graphics.draw(toMainMenuButton, v802, v800, 0, scale24, scale24)
					elseif toMainMenuButtonDark then
						love.graphics.draw(toMainMenuButtonDark, v802, v800, 0, scale24, scale24)
					end
				end

				for idx, position2 in ipairs(buttonRopes.positions) do
					if forfeitShown or idx ~= idx6 then
						local v808 = math.floor((position2.x or 0) + offsetX8 + 0.5)
						local buttonRopeDrop6 = pauseOverlayState5 and pauseOverlayState5.buttonRopeDrop and pauseOverlayState5.buttonRopeDrop[idx] or 0
						local v809 = math.floor((position2.y or 0) + offsetY9 + v695 + fn142(idx) + buttonRopeDrop6 + 0.5)

						love.graphics.draw(optionButtonRope, v808, v809, 0, scale19, scale19)
					end
				end
			end

			if optionWindowTopbar then
				local topbarYOffsetPx = ui and ui.pauseOverlay and ui.pauseOverlay.topbarYOffsetPx or 0

				love.graphics.setColor(1, 1, 1, 1)
				love.graphics.draw(optionWindowTopbar, 0, v695 + topbarYOffsetPx)
			end

			if optionWindowRope then
				local ropeYOffsetPx = ui and ui.pauseOverlay and ui.pauseOverlay.ropeYOffsetPx or 0

				love.graphics.setColor(1, 1, 1, 1)
				love.graphics.draw(optionWindowRope, 0, v695 + ropeYOffsetPx)
			end

			love.graphics.pop()
		end
	end

	fn138(false)

	if battlefield and battlefield.gameOver then
		love.graphics.push()
		love.graphics.translate(screenOffsetX, screenOffsetY)
		love.graphics.scale(screenScaleX or screenScale, screenScaleY or screenScale)
		love.graphics.push("all")
		Render.drawGameOverScreen(ui, nil, battlefield, loadedAssets)
		love.graphics.pop()

		if not ui._gameOverDpsUnavailable and _G.Render2 and _G.Render2.drawDpsButton and lastLayout and lastLayout.right and ui and ui.virtual then
			if ui._gameOverDpsCanvas then
				pcall(ui._gameOverDpsCanvas.release, ui._gameOverDpsCanvas)

				ui._gameOverDpsCanvas = nil
			end

			love.graphics.push("all")

			local v609 = pcall(_G.Render2.drawDpsButton, ui, lastLayout.right, loadedAssets, false, false, battlefield)

			love.graphics.pop()

			if v609 then
				if _G.Render2.drawDpsTitleOverlay then
					love.graphics.push("all")
					pcall(_G.Render2.drawDpsTitleOverlay, ui)
					love.graphics.pop()
				end
			else
				ui._gameOverDpsUnavailable = true
			end
		end

		if tooltip then
			tooltip:draw(battlefield)
		end

		love.graphics.pop()
	end

	if upgradeTransition.active and upgradeTransition.state == "in" then
		love.graphics.push()
		love.graphics.translate(screenOffsetX, screenOffsetY)
		love.graphics.scale(screenScaleX or screenScale, screenScaleY or screenScale)

		local maxR = upgradeTransition.maxR

		if not maxR or maxR <= 0 then
			local v610 = ui and ui.virtual and ui.virtual.W or 1280
			local v611 = ui and ui.virtual and ui.virtual.H or 720
			local cx = math.max(upgradeTransition.cx or v610 / 2, v610 - (upgradeTransition.cx or v610 / 2))
			local cy = math.max(upgradeTransition.cy or v611 / 2, v611 - (upgradeTransition.cy or v611 / 2))

			maxR = math.sqrt(cx * cx + cy * cy)
		end

		love.graphics.stencil(function()
			local v695 = upgradeTransition.dur and upgradeTransition.dur > 0 and upgradeTransition.t / upgradeTransition.dur * maxR or maxR

			love.graphics.circle("fill", upgradeTransition.cx, upgradeTransition.cy, v695)
		end, "replace", 1)
		love.graphics.setStencilTest("greater", 0)
		Upgrade.draw(ui, Mainmenu.getOriginiteAmount and Mainmenu.getOriginiteAmount() or 0, true)
		love.graphics.setStencilTest()
		love.graphics.pop()
	end

	local function fn139()
		local restartConfirm = ui and ui._restartConfirm
		local messageWindow = loadedAssets and loadedAssets.ui and loadedAssets.ui.messageWindow

		if restartConfirm and restartConfirm.active and messageWindow then
			love.graphics.push()
			love.graphics.translate(screenOffsetX, screenOffsetY)
			love.graphics.scale(screenScaleX or screenScale, screenScaleY or screenScale)

			local width24 = messageWindow:getWidth()
			local height14 = messageWindow:getHeight()
			local restartConfirm2 = ui and ui.restartConfirm or {}
			local centerX = restartConfirm2.centerX or math.floor(ui.virtual.W * (restartConfirm2.centerFracX or 0.5) + 0.5)

			if not restartConfirm2.centerY then
				local v695 = math.floor(ui.virtual.H * (restartConfirm2.centerFracY or 0.5) + 0.5)
			end

			local boardOffsetX = restartConfirm2.boardOffsetX or 0

			if not restartConfirm2.boardOffsetY then
				local v696 = 0
			end

			local v697 = math.floor(centerX - width24 * 0.5 + boardOffsetX + 0.5)
			local v698 = math.floor((restartConfirm.y or ui.virtual.H) + 0.5)

			Mainmenu.drawMessageWindow(messageWindow, v697, v698, ui, 1)

			local font2 = restartConfirm2.font or ui and ui.coreMessage and ui.coreMessage.font or ui.font or love.graphics.getFont()

			love.graphics.setFont(font2)

			local prompt = restartConfirm.prompt or Language.getText("pause_restart_confirm", _G.currentGameLang or "ko")
			local width25 = font2:getWidth(prompt)
			local height15 = font2:getHeight()
			local prompt2 = restartConfirm2.prompt or {}
			local v699 = math.floor((ui.virtual.W - width25) * 0.5 + (prompt2.offsetX or 0) + 0.5)
			local v700 = v698 + math.max(prompt2.topPadMinPx or 16, math.floor(height14 * (prompt2.yFrac or 0.24))) + (prompt2.offsetY or 0)
			local color12 = prompt2.color or {
				0.898,
				0.886,
				0.941,
				1
			}

			love.graphics.setColor(color12)

			local v701 = width24 - 32

			if width25 <= v701 then
				local inkText = require("src.ui.widgets").ink.text(font2, prompt)

				if inkText then
					v699 = require("src.ui.widgets").ink.centreX(inkText, v697, width24) + (prompt2.offsetX or 0)
				end

				love.graphics.print(prompt, v699, v700)
			else
				local TextFit = require("src.ui.widgets").text_fit
				local v702 = TextFit.fit(prompt, v701, font2, {
					maxLines = 2,
					lang = _G.currentGameLang or "ko"
				})

				TextFit.draw(v702, math.floor((ui.virtual.W - v701) * 0.5 + (prompt2.offsetX or 0) + 0.5), math.floor(v700 + height15 * 0.5 - 20 + 0.5), v701, 40, {
					align = "center",
					key = "restart_confirm"
				})
				love.graphics.setFont(font2)
			end

			local v703 = restartConfirm.action == "mainmenu_locked"
			local text8 = Language.getText("pause_yes", _G.currentGameLang or "ko")
			local text9 = Language.getText(v703 and "pause_ok" or "pause_no", _G.currentGameLang or "ko")
			local width26 = font2:getWidth(text8)
			local width27 = font2:getWidth(text9)
			local v704 = height15
			local v705 = restartConfirm2.hitPad and restartConfirm2.hitPad.x or 12
			local v706 = restartConfirm2.hitPad and restartConfirm2.hitPad.y or 6
			local yes = restartConfirm2.yes or {}
			local no = restartConfirm2.no or {}
			local v707 = v698 + height14 - v704 - math.max(restartConfirm2.bottomPadMinPx or 10, math.floor(height14 * (yes.yFracFromBottom or 0.1)))
			local sidePadMinPx = math.max(restartConfirm2.sidePadMinPx or 10, math.floor(width24 * (yes.xFrac or 0.06)))
			local sidePadMinPx2 = math.max(restartConfirm2.sidePadMinPx or 10, math.floor(width24 * (no.xFrac or 0.06)))
			local v708 = v697 + sidePadMinPx + (yes.offsetX or 0)
			local v709 = v697 + width24 - sidePadMinPx2 - width27 + (no.offsetX or 0)

			if v703 then
				v709 = math.floor(v697 + (width24 - width27) * 0.5 + 0.5)
			end

			local Ink = require("src.ui.widgets").ink
			local v710 = Ink.text(font2, text8)
			local v711 = Ink.text(font2, text9)

			if v710 then
				v708 = v697 + sidePadMinPx + (yes.offsetX or 0) - v710.l
			end

			if v711 then
				v709 = v703 and Ink.centreX(v711, v697, width24) or v697 + width24 - sidePadMinPx2 + (no.offsetX or 0) - 1 - v711.r
			end

			local v712 = v707 + (yes.offsetY or 0)
			local v713 = v707 + (no.offsetY or 0)
			local color13 = yes.color or {
				0.949,
				0.902,
				0.788,
				1
			}
			local color14 = no.color or {
				0.949,
				0.902,
				0.788,
				1
			}

			if not v703 then
				love.graphics.setColor(color13)
				love.graphics.print(text8, v708, v712)
			end

			love.graphics.setColor(color14)
			love.graphics.print(text9, v709, v713)

			if restartConfirm.action == "forfeit" then
				__slotDrawForfeitReward(restartConfirm, font2, v697, width24, prompt, v700, width25 <= v701, math.floor(v700 + height15 * 0.5 + 20 + 0.5), text8, v712, text9, v713)
				love.graphics.setFont(font2)
			end

			restartConfirm.rectYes = not v703 and {
				x = v708 - v705,
				y = v712 - v706,
				w = width26 + v705 * 2,
				h = v704 + v706 * 2
			} or nil
			restartConfirm.rectNo = {
				x = v709 - v705,
				y = v713 - v706,
				w = width27 + v705 * 2,
				h = v704 + v706 * 2
			}

			local hoverUnderline = restartConfirm2.hoverUnderline

			if hoverUnderline and hoverUnderline.enabled ~= false and not restartConfirm.leaving then
				local unitScale = ui and ui.battle and ui.battle.unitScale or 1
				local thicknessSourcePx = math.max(1, math.floor((hoverUnderline.thicknessSourcePx or 1) * unitScale + 0.5))
				local gapPx = hoverUnderline.gapPx or 2
				local padX = hoverUnderline.padX or 0

				love.graphics.setColor(hoverUnderline.color or {
					0.9490196078431372,
					0.6509803921568628,
					0.3686274509803922,
					1
				})

				if restartConfirm.ulYesProg and restartConfirm.ulYesProg > 0 then
					local v714 = v708 - v705 - padX
					local v715 = width26 + v705 * 2 + padX * 2
					local ulYesProg = math.max(1, math.floor(v715 * restartConfirm.ulYesProg + 0.5))
					local v716 = v712 + v704 + gapPx

					love.graphics.rectangle("fill", math.floor(v714 + 0.5), math.floor(v716 + 0.5), ulYesProg, thicknessSourcePx)
				end

				if restartConfirm.ulNoProg and restartConfirm.ulNoProg > 0 then
					local v717 = v709 - v705 - padX
					local v718 = width27 + v705 * 2 + padX * 2
					local ulNoProg = math.max(1, math.floor(v718 * restartConfirm.ulNoProg + 0.5))
					local v719 = v713 + v704 + gapPx

					love.graphics.rectangle("fill", math.floor(v717 + 0.5), math.floor(v719 + 0.5), ulNoProg, thicknessSourcePx)
				end
			end

			love.graphics.pop()
		end
	end

	local stoneActivated3 = ui and ui._stoneActivated

	if stoneActivated3 and stoneActivated3.active and lastLayout and (not battlefield or not battlefield.gameOver) then
		local v612 = 0

		if stoneActivated3.phase == "fadein" then
			v612 = math.min(1, (stoneActivated3.t or 0) / math.max(0.001, stoneActivated3.fadeInDur or 0.5))
		elseif stoneActivated3.phase == "fadeout" then
			v612 = math.max(0, 1 - (stoneActivated3.t or 0) / math.max(0.001, stoneActivated3.fadeOutDur or 0.4))
		else
			v612 = 1
		end

		local v613 = v612 * 0.65

		if ui and ui.pauseOverlayState and ui.pauseOverlayState.active and stoneActivated3._pauseReleaseDur and stoneActivated3._pauseReleaseDur > 0 then
			v613 = v613 * (1 - math.max(0, math.min(1, (stoneActivated3._pauseReleaseT or 0) / stoneActivated3._pauseReleaseDur)))
		end

		if v613 > 0.001 then
			love.graphics.push()
			love.graphics.translate(screenOffsetX, screenOffsetY)
			love.graphics.scale(screenScaleX or screenScale, screenScaleY or screenScale)

			local v614 = ui and ui.virtual and ui.virtual.W or 640
			local v615 = ui and ui.virtual and ui.virtual.H or 360
			local active13 = ui and ui.pauseOverlayState and ui.pauseOverlayState.active
			local stickyOffsetY2 = math.floor((ui and ui.slot and ui.slot.stickyOffsetY or 0) + 0.5)
			local v616 = math.floor((spinPressShake and spinPressShake.y or 0) + 0.5)
			local v617 = fn46()
			local v618 = slotBgJitter and slotBgJitter.x or 0
			local v619 = slotBgJitter and slotBgJitter.y or 0
			local v620 = spinShake.x or 0
			local v621 = spinShake.y or 0
			local v622 = slotBgAnim and slotBgAnim.y or 0
			local ropeOffsetY2 = math.floor((ui and ui.slot and ui.slot.ropeOffsetY or 0) + 0.5)

			local function fn140(a1, a2, a3)
				if not a1 then
					return
				end

				local width24 = a1:getWidth()
				local height14 = a1:getHeight()

				if width24 > 0 and height14 > 0 then
					if width24 == v614 and height14 == v615 then
						love.graphics.draw(a1, a2 or 0, a3 or 0)
					else
						love.graphics.draw(a1, a2 or 0, a3 or 0, 0, v614 / width24, v615 / height14)
					end
				end
			end

			local alphaDiscardShader = M.getAlphaDiscardShader()

			love.graphics.stencil(function()
				love.graphics.setShader(alphaDiscardShader)
				love.graphics.setColor(1, 1, 1, 1)

				local sx5 = slotBgSquash and slotBgSquash.sx or 1
				local sy5 = slotBgSquash and slotBgSquash.sy or 1
				local v695 = math.floor(v620 + 0) + v618 + (require("src.game.machines").skinPaths().slotOffsetX or 0)
				local v696 = math.floor(v622 + v621 + v616 + stickyOffsetY2 + v617 + 0.5) + v619
				local v697 = v614 * 0.5
				local v698 = v615 * 0.5
				local slotPanel10 = lastLayout.slotPanel

				if slotPanel10 then
					local lineHitSquash4 = ui and ui.slot and ui.slot.lineHitSquash or {}

					v697 = slotPanel10.x + slotPanel10.w * 0.5 + (lineHitSquash4.anchorOffsetX or 0)
					v698 = slotPanel10.y + slotPanel10.h * 0.5 + (lineHitSquash4.anchorOffsetY or 0)
				end

				if backgroundSlotImage then
					local width24 = backgroundSlotImage:getWidth()
					local height14 = backgroundSlotImage:getHeight()

					if width24 > 0 and height14 > 0 then
						local v699 = v614 / width24
						local v700 = v615 / height14

						love.graphics.draw(backgroundSlotImage, v695 + (1 - sx5) * v697, v696 + (1 - sy5) * v698, 0, v699 * sx5, v700 * sy5)
					end
				end

				fn140(backgroundSlotRopeImage, math.floor(v620 + 0) + v618, math.floor(v622 + v621 + stickyOffsetY2 + v617 + ropeOffsetY2 + 0.5) + v619)
				fn140(backgroundMonsterBodyImage, math.floor(v620 + v618 + 0) + (require("src.game.machines").skinPaths().bodyOffsetX or 0), math.floor(v622 + v621 + stickyOffsetY2 + v617 + v619 + 0.5))

				local v701 = backgroundMonsterHeadImage

				if monsterHeadAnim and monsterHeadAnim.mode == "laugh" and backgroundMonsterHeadLaughImage then
					v701 = backgroundMonsterHeadLaughImage
				end

				if v701 then
					local v702 = 0
					local headIdle2 = ui and ui.monster and ui.monster.headIdle or {
						freq = 0.5,
						ampPx = 1
					}
					local ampPx7 = math.max(0, headIdle2.ampPx or 1)
					local freq4 = headIdle2.freq or 0.5

					if ampPx7 > 0 and freq4 > 0 then
						if not monsterHeadAnim or monsterHeadAnim.mode ~= "laugh" then
							v702 = math.floor(math.sin(2 * math.pi * freq4 * (s28 or 0)) * ampPx7 + 0.5)
						else
							v702 = math.floor(math.sin(2 * math.pi * (monsterHeadAnim.freq or 12) * (monsterHeadAnim.t or 0)) * (monsterHeadAnim.ampPx or 2) + 0.5)
						end
					end

					local v703 = math.floor(v620 + v618 + 0)
					local v704 = math.floor(v622 + v621 + stickyOffsetY2 + v617 + v702 + v619 + 0.5)

					fn140(backgroundMonsterHeadShadowImage, v703, v704)

					local v705 = v704 + (require("src.game.machines").skinPaths().headOffsetY or 0)

					fn140(v701, v703, v705)
				end

				fn140(backgroundSlotLeftImage, math.floor(v620 + v618 + 0), math.floor(v622 + v621 + stickyOffsetY2 + v617 + v619 + 0.5))

				local sx6 = slotBgSquash and slotBgSquash.sx or 1
				local sy6 = slotBgSquash and slotBgSquash.sy or 1
				local v706 = math.floor(v620 + 0) + v618
				local v707 = math.floor(v622 + v621 + stickyOffsetY2 + v617 + 0.5) + v619
				local v708 = v614 * 0.5
				local v709 = v615 * 0.5
				local slotPanel11 = lastLayout.slotPanel

				if slotPanel11 then
					local lineHitSquash5 = ui and ui.slot and ui.slot.lineHitSquash or {}

					v708 = slotPanel11.x + slotPanel11.w * 0.5 + (lineHitSquash5.anchorOffsetX or 0)
					v709 = slotPanel11.y + slotPanel11.h * 0.5 + (lineHitSquash5.anchorOffsetY or 0)
				end

				if backgroundSlotShadowImage then
					local width25 = backgroundSlotShadowImage:getWidth()
					local height15 = backgroundSlotShadowImage:getHeight()

					if width25 > 0 and height15 > 0 then
						local v710 = v614 / width25
						local v711 = v615 / height15

						love.graphics.draw(backgroundSlotShadowImage, v706 + (1 - sx6) * v708, v707 + (1 - sy6) * v709, 0, v710 * sx6, v711 * sy6)
					end
				end

				local spinstick8 = loadedAssets and loadedAssets.ui and loadedAssets.ui.spinstick
				local slotPanel12 = lastLayout.slotPanel

				if spinstick8 and spinstick8.image and spinstick8.quads and spinstick8.quads[1] and slotPanel12 then
					local spinstick9 = ui and ui.spinstick or {}
					local v712 = slotPanel12.x + slotPanel12.w + (spinstick9.offsetX or 4)
					local v713 = slotPanel12.y + (spinstick9.offsetY or 0)
					local v714 = math.floor(v712 + v620 + v618 + 0.5)
					local v715 = math.floor(v713 + v622 + v621 + stickyOffsetY2 + v617 + v619 + 0.5)
					local frames4 = spinstick8.frames or #spinstick8.quads
					local v716 = 1

					if spinStickAnim and spinStickAnim.playing and frames4 > 1 then
						v716 = math.max(1, math.min(frames4, spinStickAnim.frame or 1))
					end

					love.graphics.draw(spinstick8.image, spinstick8.quads[v716] or spinstick8.quads[1], v714, v715)
				end

				if lastLayout and lastLayout.nudgeBtns then
					local nudgeButton = loadedAssets and loadedAssets.ui and loadedAssets.ui.nudgeButton
					local nudgeButtonQuads = loadedAssets and loadedAssets.ui and loadedAssets.ui.nudgeButtonQuads

					if nudgeButton and nudgeButtonQuads then
						local scale14 = math.max(1, math.floor((ui and ui.scale or 1) + 0.5))
						local v717 = math.floor(v620 + v618 + 0.5)
						local v718 = math.floor(v622 + v621 + stickyOffsetY2 + v617 + v616 + v619 + 0.5)

						for i32, nudgeBtn in ipairs(lastLayout.nudgeBtns) do
							local v719 = math.floor(nudgeBtn.x + v717 + 0.5)
							local v720 = math.floor(nudgeBtn.y + v718 + 0.5)

							love.graphics.draw(nudgeButton, nudgeButtonQuads[1], v719, v720, 0, scale14, scale14)
						end
					end
				end

				love.graphics.setShader()
			end, "replace", 1)
			love.graphics.setStencilTest("equal", 0)
			love.graphics.setColor(0, 0, 0, v613)
			love.graphics.rectangle("fill", 0, 0, v614, v615)

			local v623 = stoneActivated3 and require("src.game.stone").visualKey(stoneActivated3.stoneKey)
			local StoneSlotAura = require("src.ui.effects").stone_slot_aura
			local v624 = StoneSlotAura.ready(v623) and StoneSlotAura.shader(v623)
			local v625 = v624 or M.getStoneSlotBackEffectShader()

			if v625 then
				local v626 = math.floor(v620 + 0) + v618
				local v627 = math.floor(v622 + v621 + v616 + stickyOffsetY2 + v617 + 0.5) + v619
				local v628, v629 = StoneSlotAura.centre()
				local v630, v631 = v626 + v628, v627 + v629
				local v632 = 1

				if stoneActivated3.phase == "fadein" then
					v632 = math.min(1, (stoneActivated3.t or 0) / math.max(0.001, stoneActivated3.fadeInDur or 0.5))
				elseif stoneActivated3.phase == "fadeout" then
					v632 = math.max(0, 1 - (stoneActivated3.t or 0) / math.max(0.001, stoneActivated3.fadeOutDur or 0.4))
				end

				local prevBlend2, prevAlphaMode2 = love.graphics.getBlendMode()

				love.graphics.setShader(v625)
				love.graphics.setBlendMode("add", "alphamultiply")
				v625:send("u_time", love.timer.getTime())

				local v633 = screenOffsetX + v630 * screenScale
				local v634 = screenOffsetY + v631 * screenScale
				local v635 = screenOffsetX * 2 + v614 * screenScale
				local v636 = screenOffsetY * 2 + v615 * screenScale

				if v625:hasUniform("u_center") then
					v625:send("u_center", {
						v633,
						v634
					})
				end

				if v625:hasUniform("u_resolution") then
					v625:send("u_resolution", {
						v635,
						v636
					})
				end

				v625:send("u_intensity", v632)

				if not v624 then
					local v637 = 1

					if v623 == "OriginStone" then
						v637 = 0
					elseif v623 == "MileStone" then
						v637 = 1
					elseif v623 == "BlessingStone" then
						v637 = 2
					end

					v625:send("u_stone_type", v637)
				else
					StoneSlotAura.send(v623, v625, screenOffsetX + v626 * screenScale, screenOffsetY + v627 * screenScale, v614 * screenScale, v615 * screenScale)
				end

				if ui and not ui._unitSpawnBannerWhitePixel then
					local imgData = love.image.newImageData(1, 1)

					imgData:setPixel(0, 0, 1, 1, 1, 1)

					ui._unitSpawnBannerWhitePixel = love.graphics.newImage(imgData)
				end

				local unitSpawnBannerWhitePixel = ui and ui._unitSpawnBannerWhitePixel

				if unitSpawnBannerWhitePixel then
					love.graphics.setColor(1, 1, 1, 1)

					local v638 = math.max(v614, v615) * 2.5

					love.graphics.draw(unitSpawnBannerWhitePixel, v630, v631, 0, v638, v638, 0.5, 0.5)
				end

				love.graphics.setBlendMode(prevBlend2, prevAlphaMode2)
				love.graphics.setShader()
			end

			love.graphics.setStencilTest()
			love.graphics.setShader()

			if not active13 and (not battlefield or not battlefield.gameOver) then
				local spinstick4 = loadedAssets and loadedAssets.ui and loadedAssets.ui.spinstick
				local slotPanel6 = lastLayout.slotPanel

				if spinstick4 and spinstick4.image and spinstick4.quads and spinstick4.quads[1] and slotPanel6 then
					local v639 = Tutorial and Tutorial.getSpinStickOutlinePulse and Tutorial.getSpinStickOutlinePulse()

					if v639 or tooltip and tooltip.mouseX and tooltip.mouseY and fn55(tooltip.mouseX, tooltip.mouseY) then
						local spinstick5 = ui and ui.spinstick or {}
						local v640 = slotPanel6.x + slotPanel6.w + (spinstick5.offsetX or 4)
						local v641 = slotPanel6.y + (spinstick5.offsetY or 0)
						local v642 = math.floor(v640 + v620 + v618 + 0.5)
						local v643 = math.floor(v641 + v622 + v621 + stickyOffsetY2 + v617 + v619 + 0.5)
						local frames2 = spinstick4.frames or #spinstick4.quads
						local v644 = 1

						if spinStickAnim and spinStickAnim.playing and frames2 > 1 then
							v644 = math.max(1, math.min(frames2, spinStickAnim.frame or 1))
						end

						local btnHoverOutlineShader3 = M.getBtnHoverOutlineShader()

						love.graphics.setShader(btnHoverOutlineShader3)
						btnHoverOutlineShader3:send("texelStep", {
							1 / spinstick4.iw,
							1 / spinstick4.ih
						})

						if not isGoldenLeverSpinStickActive() then
							btnHoverOutlineShader3:send("outlineColor", {
								1,
								1,
								1,
								v639 and v639.alpha or 1
							})
						else
							btnHoverOutlineShader3:send("outlineColor", {
								1,
								0.72,
								0.05,
								v639 and v639.alpha or 1
							})
						end

						btnHoverOutlineShader3:send("threshold", 0.01)
						btnHoverOutlineShader3:send("radiusPx", v639 and v639.radius or 2)
						love.graphics.setColor(1, 1, 1, 1)
						drawSpinStickImage(spinstick4.image, spinstick4.quads[v644] or spinstick4.quads[1], v642, v643)
						love.graphics.setShader()
						drawSpinStickWithCorePalette(spinstick4.image, spinstick4.quads[v644] or spinstick4.quads[1], v642, v643, true)
					end
				end

				local slotPanel7 = lastLayout.slotPanel

				if slotPanel7 then
					local spinCountDisplay2 = ui.spinCountDisplay or {
						offsetY = 0,
						align = "left",
						offsetX = 0,
						targetH = 8
					}
					local v645 = math.floor(v620 + v618 + 0)
					local v646 = math.floor(v622 + v621 + stickyOffsetY2 + v617 + v619 + 0.5)
					local v647 = math.floor(slotPanel7.x + (spinCountDisplay2.offsetX or 0))
					local v648 = math.floor(slotPanel7.y + (spinCountDisplay2.offsetY or 0))
					local v649 = v647 + v645
					local v650 = v648 + v646
					local v651 = math.max(0, tonumber(spinsLeft or 0) or 0)
					local v652 = tostring(v651)

					if v651 == 0 then
						v652 = "-"
					end

					local spinDigitsPink2 = loadedAssets and loadedAssets.ui and loadedAssets.ui.spinDigitsPink

					if spinDigitsPink2 then
						local frameW9 = spinDigitsPink2.frameW
						local frameH8 = spinDigitsPink2.frameH
						local targetH4 = spinCountDisplay2.targetH or 8
						local v653 = frameH8 > 0 and targetH4 / frameH8 or 1
						local total5 = 0

						for i27 = 1, #v652 do
							total5 = total5 + frameW9 * v653
						end

						if (spinCountDisplay2.align or "left") == "right" then
							v649 = v649 - total5
						end

						love.graphics.setColor(1, 1, 1, 1)

						for i28 = 1, #v652 do
							local v654 = v652:sub(i28, i28)
							local v655
							local v656 = v654 == "-" and 10 or v654 == "0" and 10 or tonumber(v654)
							local quads10 = spinDigitsPink2.quads[v656]

							if quads10 then
								love.graphics.draw(spinDigitsPink2.image, quads10, math.floor(v649 + 0.5), math.floor(v650 + 0.5), 0, v653, v653)

								v649 = v649 + frameW9 * v653
							end
						end
					end
				end

				local slotPanel8 = lastLayout.slotPanel

				if slotPanel8 then
					local spinPriceDisplay2 = ui.spinPriceDisplay or {
						offsetY = 8,
						align = "center",
						offsetX = 0,
						targetH = 8
					}
					local v657 = fn42() <= 0
					local v658 = v618
					local v659 = v619
					local v660 = math.floor(v620 + v658 + 0)
					local v661 = math.floor(v622 + v621 + v616 + stickyOffsetY2 + v617 + v659 + 0.5)
					local v662 = math.floor(slotPanel8.x + slotPanel8.w * 0.5 + (spinPriceDisplay2.offsetX or 0) + 0.5)
					local v663 = math.floor(slotPanel8.y + slotPanel8.h + (spinPriceDisplay2.offsetY or 0) + 0.5)
					local v664 = v662 + v660
					local v665 = v663 + v661
					local coinDigits3 = loadedAssets and loadedAssets.ui and loadedAssets.ui.coinDigits

					if v657 and coinDigits3 and coinDigits3.order and coinDigits3.order:find("F", 1, true) then
						local v666 = "FREE"
						local frameW10 = coinDigits3.frameW
						local frameH9 = coinDigits3.frameH
						local targetH5 = spinPriceDisplay2.targetH or 8
						local v667 = frameH9 > 0 and targetH5 / frameH9 or 1
						local v668 = frameW10 * v667 * #v666
						local align4 = spinPriceDisplay2.align or "center"

						if align4 == "center" then
							v664 = v664 - math.floor(v668 / 2 + 0.5)
						elseif align4 == "right" then
							v664 = v664 - v668
						end

						love.graphics.setColor(1, 1, 1, 1)

						for i29 = 1, #v666 do
							local v669 = v666:sub(i29, i29)
							local v670 = coinDigits3.order:find(v669, 1, true)

							if v670 then
								local quads11 = coinDigits3.quads[v670]

								if quads11 then
									love.graphics.draw(coinDigits3.image, quads11, math.floor(v664 + 0.5), math.floor(v665 + 0.5), 0, v667, v667)

									v664 = v664 + frameW10 * v667
								end
							end
						end
					elseif coinDigits3 then
						local v671 = fn42()
						local v672 = tostring(v671)
						local frameW11 = coinDigits3.frameW
						local frameH10 = coinDigits3.frameH
						local targetH6 = spinPriceDisplay2.targetH or 8
						local v673 = frameH10 > 0 and targetH6 / frameH10 or 1
						local total6 = 0

						for i30 = 1, #v672 do
							local v674 = v672:sub(i30, i30)

							if coinDigits3.order and coinDigits3.order:find(v674, 1, true) then
								total6 = total6 + frameW11 * v673
							end
						end

						local align5 = spinPriceDisplay2.align or "center"

						if align5 == "center" then
							v664 = v664 - math.floor(total6 / 2 + 0.5)
						elseif align5 == "right" then
							v664 = v664 - total6
						end

						love.graphics.setColor(1, 1, 1, 1)

						for i31 = 1, #v672 do
							local v675 = v672:sub(i31, i31)
							local v676 = coinDigits3.order and coinDigits3.order:find(v675, 1, true)

							if v676 then
								local quads12 = coinDigits3.quads[v676]

								if quads12 then
									love.graphics.draw(coinDigits3.image, quads12, math.floor(v664 + 0.5), math.floor(v665 + 0.5), 0, v673, v673)

									v664 = v664 + frameW11 * v673
								end
							end
						end
					end
				end

				local v677 = fn58()

				if v677 then
					love.graphics.setColor(1, 1, 1, 1)

					local active14 = ui and ui._stoneActivated and ui._stoneActivated.active

					if not active14 then
						love.graphics.draw(v677.shadow, v677.dx, v677.dy, 0, v677.scale, v677.scale)
					end

					local stone_book = active14 and require("src.ui.effects").stone_book
					local now12 = love.timer.getTime()
					local v678 = stone_book and stone_book.intensity(ui._stoneActivated) or 0

					if stone_book then
						stone_book.back(v677.dx, v677.dy, v677.scale, now12, v678)
					end

					love.graphics.setColor(1, 1, 1, 1)
					love.graphics.draw(v677.book, v677.dx, v677.dy, 0, v677.scale, v677.scale)

					if stone_book then
						stone_book.front(v677.bookData, v677.dx, v677.dy, v677.scale, now12, v678)
					end
				end
			end

			love.graphics.setColor(1, 1, 1, 1)
			love.graphics.pop()
		end
	end

	local stoneActivated4 = ui and ui._stoneActivated
	local pauseOverlayState3 = ui and ui.pauseOverlayState
	local settingsMode = pauseOverlayState3 and (pauseOverlayState3.active or pauseOverlayState3.settingsMode)

	if stoneActivated4 and stoneActivated4.active and settingsMode and fn138 then
		fn138(false)
	end

	if fn139 then
		fn139()
	end

	if phase ~= "menu" and Mainmenu and Mainmenu.collection and Mainmenu.collection.isOpen() then
		love.graphics.push()
		love.graphics.translate(screenOffsetX, screenOffsetY)
		love.graphics.scale(screenScaleX or screenScale, screenScaleY or screenScale)
		Mainmenu.collection.draw(ui, ui.pauseOverlayState and ui.pauseOverlayState.codexDirect and 1 or 0)
		love.graphics.pop()
	end

	if phase ~= "menu" and package.loaded["src.ui.ranking"] and package.loaded["src.ui.ranking"].isOpen() then
		love.graphics.push()
		love.graphics.translate(screenOffsetX, screenOffsetY)
		love.graphics.scale(screenScaleX or screenScale, screenScaleY or screenScale)
		package.loaded["src.ui.ranking"].draw()
		love.graphics.pop()
	end

	local v679 = false
	local pauseOverlayState4 = ui and ui.pauseOverlayState
	local pauseOverlay3 = ui and ui.pauseOverlay

	if pauseOverlayState4 then
		local hiddenY2 = pauseOverlay3 and pauseOverlay3.hiddenY or -(ui and ui.virtual and ui.virtual.H or 128)

		v679 = pauseOverlayState4.active == true or pauseOverlayState4.settingsMode == true

		if not v679 then
			local visibleY2 = pauseOverlay3 and pauseOverlay3.visibleY or 0
			local v680 = math.max(1, math.abs(visibleY2 - hiddenY2))

			v679 = math.max(0, math.min(1, (visibleY2 - (pauseOverlayState4.y or hiddenY2)) / v680)) < 0.35
		end
	end

	if not v679 and Tutorial and Tutorial.draw and Tutorial.isOverlayVisible and Tutorial.isOverlayVisible() then
		love.graphics.push()
		love.graphics.translate(screenOffsetX, screenOffsetY)
		love.graphics.scale(screenScaleX or screenScale, screenScaleY or screenScale)
		love.graphics.setShader()

		if ui and s32 then
			ui._tutorialFiremanRect = s32()
		end

		Tutorial.draw(ui, lastLayout)

		if tooltip and tooltip.drawClassSelectRandomOptionOverlay and battlefield and battlefield.classSelect then
			love.graphics.setStencilTest()
			love.graphics.setShader()
			tooltip:drawClassSelectRandomOptionOverlay(battlefield)
			love.graphics.setStencilTest()
			love.graphics.setShader()
		end

		if (Tutorial.isUnitHoverStep and Tutorial.isUnitHoverStep() or Tutorial.isPromotedUnitStep and Tutorial.isPromotedUnitStep() or Tutorial.isPanelOverGreyStep and Tutorial.isPanelOverGreyStep() or Tutorial.isFinalReadyStep and Tutorial.isFinalReadyStep() or Tutorial.isFreeAbsorbStep and Tutorial.isFreeAbsorbStep()) and tooltip and battlefield and (not battlefield.imprintModal or not battlefield.imprintModal.active) then
			love.graphics.setStencilTest()
			love.graphics.setShader()
			tooltip:draw(battlefield)
			love.graphics.setStencilTest()
			love.graphics.setShader()
		end

		if Tutorial.isTraitInspectStep and Tutorial.isTraitInspectStep() and tooltip and tooltip.drawImprintRandomOptionOverlay then
			love.graphics.setStencilTest()
			love.graphics.setShader()
			tooltip:drawImprintRandomOptionOverlay()
		end

		local v681 = Tutorial and Tutorial.getSpinStickOutlinePulse and Tutorial.getSpinStickOutlinePulse()

		if Tutorial.canSpin and Tutorial.canSpin() and lastLayout and lastLayout.slotPanel and (not battlefield or not battlefield.gameOver) and (v681 or ui and ui._tutorialCursorX and ui._tutorialCursorY and fn55(ui._tutorialCursorX, ui._tutorialCursorY)) then
			local spinstick6 = loadedAssets and loadedAssets.ui and loadedAssets.ui.spinstick
			local slotPanel9 = lastLayout.slotPanel

			if spinstick6 and spinstick6.image and spinstick6.quads and spinstick6.quads[1] and slotPanel9 then
				local spinstick7 = ui and ui.spinstick or {}
				local v682 = slotPanel9.x + slotPanel9.w + (spinstick7.offsetX or 4)
				local v683 = slotPanel9.y + (spinstick7.offsetY or 0)
				local v684 = slotBgJitter and slotBgJitter.x or 0
				local v685 = slotBgJitter and slotBgJitter.y or 0
				local v686 = math.floor(v682 + (spinShake.x or 0) + v684 + 0.5)
				local v687 = math.floor(v683 + (slotBgAnim and slotBgAnim.y or 0) + (spinShake.y or 0) + (ui and ui.slot and ui.slot.stickyOffsetY or 0) + fn46() + v685 + 0.5)
				local frames3 = spinstick6.frames or #spinstick6.quads
				local v688 = 1

				if spinStickAnim and spinStickAnim.playing and frames3 and frames3 > 1 then
					v688 = math.max(1, math.min(frames3, spinStickAnim.frame or 1))
				end

				local quads13 = spinstick6.quads[v688] or spinstick6.quads[1]
				local btnHoverOutlineShader4 = M.getBtnHoverOutlineShader()

				love.graphics.setShader(btnHoverOutlineShader4)
				btnHoverOutlineShader4:send("texelStep", {
					1 / spinstick6.iw,
					1 / spinstick6.ih
				})

				if not isGoldenLeverSpinStickActive() then
					btnHoverOutlineShader4:send("outlineColor", {
						1,
						1,
						1,
						v681 and v681.alpha or 1
					})
				else
					btnHoverOutlineShader4:send("outlineColor", {
						1,
						0.72,
						0.05,
						v681 and v681.alpha or 1
					})
				end

				btnHoverOutlineShader4:send("threshold", 0.01)
				btnHoverOutlineShader4:send("radiusPx", v681 and v681.radius or 2)
				love.graphics.setColor(1, 1, 1, 1)
				drawSpinStickImage(spinstick6.image, quads13, v686, v687)
				love.graphics.setShader()
				drawSpinStickWithCorePalette(spinstick6.image, quads13, v686, v687, true)
			end
		end

		love.graphics.pop()
	end

	local webPauseRect = webMenu.pauseRect(ui, battlefield, phase, Tutorial, Mainmenu)
	if webPauseRect then
		love.graphics.push()
		love.graphics.translate(screenOffsetX, screenOffsetY)
		love.graphics.scale(screenScaleX or screenScale, screenScaleY or screenScale)
		webMenu.drawPause(webPauseRect, ui, Language)
		love.graphics.pop()
	end

	if Controller and Controller.drawGameOverlay then
		Controller.drawGameOverlay()
	end

	if cursorImage and tooltip and tooltip.mouseX and tooltip.mouseY and (not Controller or not Controller.hideCursor) then
		love.graphics.push()
		love.graphics.translate(screenOffsetX, screenOffsetY)
		love.graphics.scale(screenScaleX or screenScale, screenScaleY or screenScale)
		love.graphics.setColor(1, 1, 1, 1)
		love.graphics.setShader()

		local v689 = not v679 and Tutorial and Tutorial.isOverlayVisible and Tutorial.isOverlayVisible()
		local tutorialCursorX2 = v689 and ui and ui._tutorialCursorX or tooltip.mouseX
		local tutorialCursorY2 = v689 and ui and ui._tutorialCursorY or tooltip.mouseY
		local v690 = math.floor((tutorialCursorX2 or 0) - (cursorHotspotX or 0) + 0.5)
		local v691 = math.floor((tutorialCursorY2 or 0) - (cursorHotspotY or 0) + 0.5)
		local v692 = screenScaleX or screenScale

		if __slotCursorShown(screenOffsetX + v690 * v692, v692) then
			love.graphics.draw(cursorImage, v690, v691)
		end

		love.graphics.pop()
	end

	if s26 and (s26.alpha or 0) > 0 then
		local alpha2 = s26.alpha or 0
		local v693 = masterCanvas and masterCanvas:getWidth() or love.graphics.getWidth()
		local v694 = masterCanvas and masterCanvas:getHeight() or love.graphics.getHeight()

		love.graphics.setShader()
		love.graphics.setColor(0.82, 0.04, 0.03, alpha2)
		love.graphics.rectangle("fill", 0, 0, v693, v694)
		love.graphics.setColor(1, 1, 1, 1)
	end

	fn5(true)
	fn8(s12)
	fn10()
	drawMenuPlayFadeOverlay()

	if EditionNotice and EditionNotice.draw then
		EditionNotice.draw(ui, screenOffsetX, screenOffsetY, screenScaleX or screenScale, screenScaleY or screenScale)
	end

	drawDisplayModeTransitionOverlay()

	if StartupSplash and StartupSplash.draw then
		StartupSplash.draw()
	end

	__slotDrawFpsCounter()
end

function s11(a1)
	local explicit = type(a1) == "table" and a1.webCheckpointTracer == true
	local menuSave = webMenu.writable and not __slotAutoPasWaveActive and (phase == "menu" or phase == "upgrade")
	local pasSave = webMenu.writable and (explicit or menuSave)
	if (not webMenu.writable or explicit)
		and (type(a1) ~= "table" or a1.captureRun ~= false) then
		if not captureRunSaveForCurrentStage() and webMenu.writable then
			print("SLOTBOUND_PAS_SAVE_ERROR")
			return false
		end
	end

	local okSave, Save = pcall(require, "src.save")

	if not okSave or not Save or not Save.save then
		if pasSave then print("SLOTBOUND_PAS_SAVE_ERROR") end
		return false
	end

	local v1 = {
		originite = Mainmenu and Mainmenu.getOriginiteAmount and Mainmenu.getOriginiteAmount() or 0,
		upgrades = Upgrade and Upgrade.getUpgradeState and Upgrade.getUpgradeState() or {},
		unlockedStages = Mainmenu and Mainmenu.stageSelect and Mainmenu.stageSelect.unlockedStages or nil,
		unlockedDifficulties = Mainmenu and Mainmenu.stageSelect and Mainmenu.stageSelect.unlockedDifficulties or nil,
		newStages = Mainmenu and Mainmenu.stageSelect and Mainmenu.stageSelect.newStages or nil,
		clearedDifficulties = Mainmenu and Mainmenu.stageSelect and Mainmenu.stageSelect.clearedDifficulties or nil,
		originiteFirstReachedGates = OriginiteFirstReachedGates,
		runSaves = RunSaveSlots,
		endless = require("src.game.endless").serialize(),
		discovery = require("src.game.discovery").serialize(),
		settings = {
			displayMode = ui and ui.menuSettings and ui.menuSettings.displayMode or love.window and love.window.getFullscreen and love.window.getFullscreen() and "fullscreen" or "windowed",
			windowScale = ui and ui.menuSettings and tonumber(ui.menuSettings.windowScale) or nil,
			fpsCap = ui and ui.menuSettings and tonumber(ui.menuSettings.fpsCap) or nil,
			battleSpeed = require("src.game.combat").battle_speed.preferred(),
			masterVolume = ui and ui.menuSettings and ui.menuSettings.masterVolume or 1,
			sfxVolume = ui and ui.menuSettings and ui.menuSettings.sfxVolume or 1,
			battleSfxVolume = require("src.audio.procedural_audio").battleVolume(ui),
			bgmVolume = ui and ui.menuSettings and ui.menuSettings.bgmVolume or 1,
			language = ui and ui.menuSettings and ui.menuSettings.language or _G.currentGameLang or "ko",
			tutorialEnabled = not ui or not ui.menuSettings or ui.menuSettings.tutorialEnabled ~= false,
			vsyncEnabled = not ui or not ui.menuSettings or ui.menuSettings.vsyncEnabled ~= false,
			screenShake = not ui or not ui.menuSettings or ui.menuSettings.screenShake ~= false,
			cpuStability = ui and ui.menuSettings and ui.menuSettings.cpuStability == true or nil,
			controls = Controller and Controller.serialize and Controller.serialize() or nil
		}
	}

	v1.achievements = require("src.game.achievements").fromProgress(v1)

	local ok, res = pcall(Save.save, v1, pasSave or webMenu.writeSmoke and explicit)

	if not ok and pasSave then
		print("SLOTBOUND_PAS_SAVE_ERROR")
	end
	return ok and res == true
end

require("src.game.combat").battle_speed.onChoice = function()
	s11({
		captureRun = false
	})
end

function __slotSaveCodexVisibility()
	if s10 then
		return false
	end

	return s11({
		captureRun = false
	})
end

function __slotSaveAwakeningChoices()
	if battlefield and not battlefield.sandboxMode then
		return s11()
	end

	return true
end

local function fn109()
	ui = ui or {}
	ui.menuSettings = ui.menuSettings or {}
	ui.menuSettings.tutorialEnabled = false

	s11()
end

local function fn110()
	return Tutorial and Tutorial.isSlotStep and Tutorial.isSlotStep()
end

local function fn111()
	return Tutorial and Tutorial.canSpin and Tutorial.canSpin()
end

function __slotTutorialAllowsAction(a1)
	if not fn110() then
		return true
	end

	if a1 == "spin" then
		return fn111() == true
	end

	if a1 == "battle" then
		return (Tutorial.isBattleReadyStep and Tutorial.isBattleReadyStep()) == true
	end

	if a1 == "absorb" then
		return (Tutorial.isAbsorbButtonStep and Tutorial.isAbsorbButtonStep()) == true
	end

	if a1 == "back" then
		return (Tutorial.isShopReturnStep and Tutorial.isShopReturnStep()) == true
	end

	if a1 == "shop" then
		return (Tutorial.isShopIntroStep and Tutorial.isShopIntroStep() or Tutorial.isShopReturnStep and Tutorial.isShopReturnStep()) == true
	end

	return false
end

local function fn112()
	local pauseOverlayState = ui and ui.pauseOverlayState

	return pauseOverlayState and (pauseOverlayState.active == true or pauseOverlayState.settingsMode == true)
end

local function fn113(a1, a2)
	if not ui then
		return
	end

	ui._tutorialCursorX, ui._tutorialCursorY = a1, a2
	ui._tutorialBlockNonSlot = true

	local v1 = Tutorial and Tutorial.isBattleReadyStep and Tutorial.isBattleReadyStep()
	local v3 = Tutorial and Tutorial.allowsUnitHover and Tutorial.allowsUnitHover()
	local v4 = Tutorial and Tutorial.isAbsorbButtonStep and Tutorial.isAbsorbButtonStep()
	local v5 = Tutorial and Tutorial.isClassPromotionStep and Tutorial.isClassPromotionStep()
	local v6 = Tutorial and Tutorial.isShopIntroStep and Tutorial.isShopIntroStep()
	local v7 = Tutorial and Tutorial.isShopBuyStep and Tutorial.isShopBuyStep()
	local v8 = Tutorial and Tutorial.isShopReturnStep and Tutorial.isShopReturnStep()

	ui._tutorialAllowReadyIcon = v1 == true
	ui._tutorialAllowUnitInteraction = v3 == true
	ui._tutorialAllowFiremanHover = v4 == true
	ui._nudgeHoverIdx = nil
	ui._monsterHeadHovered = false
	ui._itemHoverDef = nil
	ui._itemHoverKey = nil
	ui._coreScrollHoverHard = false

	if ui.slotBookIconState then
		ui.slotBookIconState.hovered = false
		ui.slotBookIconState.fade = 0
	end

	if ui.symbolOddsTooltipState then
		ui.symbolOddsTooltipState.hovered = false
		ui.symbolOddsTooltipState.fade = 0
		ui.symbolOddsTooltipState.cursor = nil
	end

	if ui._itemPanelHover then
		for k, v2 in pairs(ui._itemPanelHover) do
			if type(v2) == "table" then
				v2.u = 0
				v2.hoverY = 0
			end
		end
	end

	if tooltip then
		if v3 or v5 then
			tooltip.mouseX, tooltip.mouseY = a1, a2
		else
			local v9 = v1 or v4 or v6 or v7 or v8

			tooltip.mouseX = v9 and a1 or -9999
			tooltip.mouseY = v9 and a2 or -9999
			tooltip.candidate = nil
			tooltip.target = nil
			tooltip.fade = 0
			tooltip.state = "IDLE"
		end
	end
end

function love.keypressed(a1)
	if Controller and Controller.keypressed and Controller.keypressed(a1) then
		return
	end

	if __slotSettingsArrowKey and __slotSettingsArrowKey(a1) then
		return
	end

	if s10 then
		local valType = type(a1) == "string" and a1:match("^f(%d+)$")
		local v1

		v1 = valType and tonumber(valType) or nil

		if v1 and v1 >= 1 and v1 <= 12 then
			return
		end
	end

	if phase ~= "menu" and Mainmenu and Mainmenu.collectionKeypressed and Mainmenu.isCollectionOpen and Mainmenu.isCollectionOpen() and Controller and Controller.keyAction and Controller.keyAction(a1) == "codex" then
		Mainmenu.collectionKeypressed("escape")

		return
	end

	if Mainmenu and Mainmenu.collectionKeypressed and Mainmenu.collectionKeypressed(a1) then
		return
	end

	if package and package.loaded["src.ui.ranking"] and package.loaded["src.ui.ranking"].keypressed(a1) then
		return
	end

	if package and package.loaded["src.ui.achievements"] and package.loaded["src.ui.achievements"].keypressed(a1) then
		return
	end

	if a1 == "f8" then
		return
	end

	if a1 == "f2" and not (love.keyboard and love.keyboard.isDown and (love.keyboard.isDown("lshift") or love.keyboard.isDown("rshift"))) then
		if (phase == "spin" or phase == "battle") and battlefield then
			FpsCounterState.visible = __slotToggleBattlefieldSandbox(battlefield)
		else
			FpsCounterState.visible = FpsCounterState.visible ~= true

			if phase == "menu" and Mainmenu and Mainmenu.isStageSelectOpen and Mainmenu.isStageSelectOpen() then
				if Mainmenu.toggleDebugUnlockPanel then
					Mainmenu.toggleDebugUnlockPanel()
				end
			elseif phase == "upgrade" and Upgrade and Upgrade.keypressed then
				Upgrade.keypressed(a1)
			end
		end

		return
	end

	if StartupSplash and StartupSplash.isActive and StartupSplash.isActive() then
		return
	end

	if phase == "menu" and Mainmenu and Mainmenu.modeKeypressed and Mainmenu.modeKeypressed(a1) then
		return
	end

	if phase == "menu" and Mainmenu and Mainmenu.machineKeypressed and Mainmenu.machineKeypressed(a1) then
		return
	end

	if battlefield and battlefield.gameOver and (not ui or not ui.gameOverButtons) and (type(a1) ~= "string" or not a1:match("^f%d+$")) then
		battlefield.gameOverT = math.max(battlefield.gameOverT or 0, Render and Render.gameOverRevealSec or 2.5)

		return
	end

	if a1 == "f5" then
		toggleGameEditionMode()

		return
	end

	if Tutorial and Tutorial.isActive and Tutorial.isActive() and a1 ~= "escape" then
		local v2 = Tutorial.keypressed and Tutorial.keypressed(a1) or "blocked"

		if v2 == "start" or v2 == "skip" then
			playButtonClickSound()
		end

		if v2 == "skip" then
			fn109()
		end

		return
	end

	if Tutorial and Tutorial.isPending and Tutorial.isPending() and a1 ~= "escape" then
		return
	end

	if fn110() and a1 ~= "escape" then
		local v3 = Controller and Controller.keyAction(a1)

		if not v3 or not __slotTutorialAllowsAction(v3) then
			return
		end
	end

	if a1 == "escape" and __slotSettingsLeaveControlsPage then
		local v4 = phase == "menu" and ui and ui.menuSettingsOverlayState or ui and ui.pauseOverlayState and ui.pauseOverlayState.settingsMode and ui.pauseOverlayState

		if v4 and v4.page == "controls" and (phase ~= "menu" or v4.open) then
			__slotSettingsLeaveControlsPage(v4)

			return
		end
	end

	if phase == "menu" and a1 == "escape" then
		if isMenuSettingsOverlayBlocking() then
			closeMenuSettingsOverlay()

			return
		end

		if Mainmenu and Mainmenu.isStageSelectOpen and Mainmenu.isStageSelectOpen() then
			if Mainmenu.cancelConfirm and Mainmenu.cancelConfirm() then
				return
			end

			if Mainmenu.closeStageSelect then
				Mainmenu.closeStageSelect()
			end

			return
		end
	end

	if a1 == "f9" then
		if ui then
			local ok, res = pcall(function()
				package.loaded["src.ui.config"] = nil

				local Config2 = require("src.ui.config")

				if Config2 and Config2.init then
					local v10 = Config2.init()

					if v10 and v10.imprintPanel then
						ui.imprintPanel = v10.imprintPanel

						print("[ui] Reloaded imprintPanel config (F9).")
					else
						print("[ui] Reload imprintPanel failed: fresh config missing imprintPanel.")
					end
				end
			end)

			if not ok then
				print("[ui] Reload imprintPanel failed: " .. tostring(res))
			end
		end

		return
	end

	if a1 == "f2" then
		if __slotGetCurrentCreditsBackgroundRect and __slotGetCurrentCreditsBackgroundRect(ui, loadedAssets) and ui and ui.pauseOverlayState and ui.pauseOverlayState.active then
			__slotToggleCreditsTextEditor(ui)

			return
		end

		if phase == "menu" and Mainmenu and Mainmenu.isStageSelectOpen and Mainmenu.isStageSelectOpen() then
			if Mainmenu.toggleDebugUnlockPanel then
				Mainmenu.toggleDebugUnlockPanel()
			end

			return
		end

		if phase == "upgrade" then
			if Upgrade and Upgrade.keypressed then
				Upgrade.keypressed(a1)
			end

			return
		end

		if battlefield then
			__slotToggleBattlefieldSandbox(battlefield)
		end

		return
	elseif a1 == "f3" then
		if battlefield then
			battlefield.baseHP = 0

			battlefield:endBattle()

			if phase == "menu" or phase == "upgrade" then
				phase = "spin"
			end

			if battlefield.mode == "battle" then
				battlefield.mode = "spin"
			end

			if battlefield.gameOver then
				battlefield.gameOverT = 0
			end

			if ui then
				ui._gameOverDpsUnavailable = nil
			end

			if menuPlayTransition and menuPlayTransition.active then
				menuPlayTransition.active = false
				menuPlayTransition.state = "idle"
				menuPlayTransition.t = 0
			end
		end

		return
	elseif a1 == "f4" then
		if battlefield then
			local v5 = getVictoryClearWaveForDifficulty and getVictoryClearWaveForDifficulty(battlefield.difficulty) or 10

			if v5 == math.huge then
				v5 = math.max(1, battlefield.wave and battlefield.wave.id or 1)
			end

			battlefield.gameOver = true
			battlefield.gameClear = true
			battlefield.clearWaveTarget = v5
			battlefield.gameOverT = 0
			battlefield.baseHP = math.max(1, tonumber(battlefield.baseHP or 1) or 1)
			battlefield.mode = "spin"

			if battlefield.wave then
				battlefield.wave.id = v5
				battlefield.wave.active = false
			end

			if phase == "menu" or phase == "upgrade" then
				phase = "spin"
			end

			if ui then
				ui._victorySprite = nil
				ui._defeatSprite = nil
				ui.gameOverButtons = nil
				ui.pendingGameOverAction = nil
				ui._gameOverDpsUnavailable = nil
			end

			if menuPlayTransition and menuPlayTransition.active then
				menuPlayTransition.active = false
				menuPlayTransition.state = "idle"
				menuPlayTransition.t = 0
			end
		end

		return
	elseif a1 == "f6" then
		if battlefield and battlefield.sandboxMode then
			showSandboxOriginiteVictoryPreview("boss")
		end

		return
	end

	if menuPlayTransition.active then
		return
	end

	if phase == "upgrade" then
		if not upgradeTransition.active and Upgrade.keypressed(a1) == "back" then
			fn24(ui)

			upgradeTransition.state = "out"
			upgradeTransition.active = true
			upgradeTransition.t = 0
		end

		return
	end

	local v6 = Controller and Controller.keyAction and Controller.keyAction(a1) or nil

	if v6 == "fastforward" and tostring(a1):sub(1, 4) == "pad:" and __slotPadStoneOnTrigger() then
		v6 = "stone"
	end

	if (v6 == "absorb" or v6 == "spin") and battlefield and battlefield.imprintModal and battlefield.imprintModal.active then
		if not ui or not ui.pauseOverlayState or not ui.pauseOverlayState.active then
			require("src.ui.imprint").boardShortcut(v6, battlefield, a1)
		end

		return
	end

	if v6 == "battle" or v6 == "shop" or v6 == "stone" or v6 == "fastforward" or v6 == "synergy" or v6 == "dps" or v6 == "reroll" or v6 == "nudge1" or v6 == "nudge2" or v6 == "nudge3" or v6 == "codex" then
		if __slotRunShortcutAction then
			__slotRunShortcutAction(v6)
		end
	elseif v6 == "absorb" then
		if battlefield and battlefield.mode ~= "battle" and not battlefield.gameOver then
			if ui and ui._stoneActivated and ui._stoneActivated.active then
				return
			end

			if ui and ui.pauseOverlayState and ui.pauseOverlayState.active then
				return
			end

			if scrollIntroAnim and scrollIntroAnim.countdownModalPending then
				return
			end

			if battlefield.classSelect or battlefield.imprintModal and battlefield.imprintModal.active then
				return
			end

			if ui and (ui._coreSelect and ui._coreSelect.active or ui._shopMode or ui._stoneMode) then
				return
			end

			battlefield._absorbToggleCooldown = battlefield._absorbToggleCooldown or 0

			if (battlefield._absorbToggleCooldown or 0) > 0 then
				return
			end

			local v7 = battlefield.absorbMode ~= true

			battlefield.absorbMode = v7

			if v7 then
				s31("on")

				if Tutorial and Tutorial.onAbsorbButtonPressed then
					Tutorial.onAbsorbButtonPressed()
				end
			else
				s31("off")

				if ui and ui.tooltip then
					local tooltip2 = ui.tooltip

					tooltip2._predActive = false
					tooltip2._predSrcSym = nil
					tooltip2._predTarget = nil
					tooltip2._predTargetSym = nil
				end

				local loaded2 = package.loaded["src.ui.imprint"]

				if loaded2 and loaded2.hideBattlefieldPreview then
					loaded2.hideBattlefieldPreview()
				end
			end

			battlefield._absorbToggleCooldown = 0.5
		end
	elseif v6 == "spin" then
		if battlefield and battlefield.mode ~= "battle" and not battlefield.gameOver and not battlefield.classSelect and not battlefield.awakeningModal and (not battlefield.imprintModal or not battlefield.imprintModal.active) and (not slotBgAnim or slotBgAnim.state == "done") and (not Tutorial or not Tutorial.isPending or not Tutorial.isPending()) and (not ui or not ui.pauseOverlayState or not ui.pauseOverlayState.active) then
			if loadedAssets and loadedAssets.ui and loadedAssets.ui.spinstick then
				spinBtnPressed = true
				spinStickAnim.playing = true
				spinStickAnim.t = 0
				spinStickAnim.frame = 1
				spinPressShake.active = true
				spinPressShake.t = 0
				spinPressShake.y = 0
			end

			if not battlefield.gameOver then
				local v8 = fn45("mouse")
			end
		end
	elseif a1 == "escape" then
		if phase == "menu" then
			return
		end

		local restartConfirm = ui and ui._restartConfirm

		if restartConfirm and restartConfirm.active then
			return
		end

		local coreSelect = ui and ui._coreSelect

		if coreSelect and coreSelect.active then
			return
		end

		if battlefield and battlefield.gameOver then
			return
		end

		if ui and ui.pauseOverlayState then
			local v9 = ui.pauseOverlayState.active ~= true

			ui.pauseOverlayState.active = v9
			ui.pauseOverlayState.langDropdownOpen = false

			if v9 then
				ui.pauseOverlayState.playHovered = false
				ui.pauseOverlayState.replayHovered = false
				ui.pauseOverlayState.forfeitHovered = false
				ui.pauseOverlayState.optionHovered = false
				ui.pauseOverlayState.toMainHovered = false
				ui.pauseOverlayState.codexOpen, ui.pauseOverlayState.codexBook = false
				ui.pauseOverlayState.codexDirect = nil
				ui.pauseOverlayState.forfeitShown = __slotForfeitAvailable() == true

				if drag and drag.active then
					if battlefield and battlefield.setRosterHeld and drag.ref then
						battlefield:setRosterHeld(drag.ref, false)
					end

					if battlefield and battlefield.dropRoster and drag.ref then
						battlefield:dropRoster(drag.ref)
					end

					drag.active = false
					drag.ref = nil
				end

				ui._creditsScrollStartTime = nil
				ui._creditsTextEditor = ui._creditsTextEditor or {}
				ui._creditsTextEditor.drag = nil

				stopSlotMachineSounds()
				stopHolyRaySound()
				playWoodDropSoundDelayed(0.2)

				ui.pauseOverlayState.settingsMode = false
				ui.pauseOverlayState._settingsPending = false
				ui.pauseOverlayState._settingsT = 0

				if ui and ui.tooltip then
					local tooltip3 = ui.tooltip

					tooltip3.locked = false
					tooltip3.state = "IDLE"
					tooltip3.target = nil
					tooltip3.candidate = nil
					tooltip3.fade = 0
					tooltip3.pinSide = nil
				end
			else
				ui._creditsScrollStartTime = nil

				if ui._creditsTextEditor then
					ui._creditsTextEditor.active = false
					ui._creditsTextEditor.drag = nil
				end

				playWoodUpSound()

				ui.pauseOverlayState.settingsMode = false
			end
		end
	end
end

local s43 = false
local s44 = 0
local s45 = false
local s46 = 4
local s47 = s46

local function fn114()
	if cursorImage and love.mouse then
		local v1 = love.system and love.system.getOS and love.system.getOS() or nil

		if v1 ~= "OS X" then
			if v1 ~= "Linux" and love.mouse.setVisible then
				love.mouse.setVisible(false)
			end

			return
		end

		pcall(function()
			if love.mouse.newCursor and love.image then
				local imgData = love.image.newImageData(16, 16)
				local v2 = love.mouse.newCursor(imgData, 0, 0)

				love.mouse.setCursor(v2)
			end
		end)
		love.mouse.setVisible(false)
	end
end

local function fn115()
	if not s45 then
		return
	end

	if WindowActivityState.focused == false or WindowActivityState.visible == false then
		return
	end

	s45 = false

	updateScreenScale()
end

local s48 = 0
local s49 = 0.35

local function fn116(a1)
	local now = love.timer and love.timer.getTime and love.timer.getTime() or 0

	if not a1 and now < s48 then
		fn115()

		return
	end

	s48 = now + s49

	fn115()
end

function love.focus(a1)
	a1 = a1 and true or false

	if PresentationPacer and PresentationPacer.refresh then
		PresentationPacer.refresh()
	end

	local v1 = WindowActivityState.focused ~= a1

	WindowActivityState.focused = a1

	refreshSecureDesktopState(true)

	if a1 and __slotKeysOnly then
		__slotKeysOnly()
	end

	if a1 and v1 then
		local v2 = love.system and love.system.getOS and love.system.getOS() or nil

		fn116()

		s43 = v2 == "OS X"
		s44 = v2 == "OS X" and 1.5 or 0

		fn114()

		if AudioDeviceRouter and AudioDeviceRouter.onFocusGained then
			AudioDeviceRouter.onFocusGained()
		end
	end
end

function triggerCopycapImpactFX()
	if copycapHitStop then
		copycapHitStop.active = true
		copycapHitStop.t = 0
		copycapHitStop.dur = 0.048
	end

	if triggerLineHitFX then
		triggerLineHitFX(3, {
			squash = {
				ampMul = 0.85,
				durMul = 0.75
			},
			jitter = {
				axis = "xy",
				durMul = 0.55,
				ampMul = 0.85,
				freqMul = 1.15
			},
			screenShake = {
				axis = "xy",
				durMul = 0.65,
				ampMul = 0.95,
				freqMul = 1
			}
		})

		if slotBgSquash and slotBgSquash.active then
			slotBgSquash.t = math.max(0, (slotBgSquash.dur or 0.3) * 0.12)
		end
	end
end

function love.mousefocus(a1)
	if a1 then
		s44 = (love.system and love.system.getOS and love.system.getOS() or nil) == "OS X" and 1.5 or 0

		fn114()
	end
end

function love.gamepadpressed(a1, a2)
	if StartupSplash and StartupSplash.isActive and StartupSplash.isActive() then
		return
	end

	if Controller and Controller.gamepadpressed then
		Controller.gamepadpressed(a1, a2)
	end
end

function love.gamepadreleased(a1, a2)
	if Controller and Controller.gamepadreleased then
		Controller.gamepadreleased(a1, a2)
	end
end

function love.gamepadaxis(a1, a2, a3)
	if StartupSplash and StartupSplash.isActive and StartupSplash.isActive() then
		return
	end

	if Controller and Controller.gamepadaxis then
		Controller.gamepadaxis(a1, a2, a3)
	end
end

function love.joystickadded(a1)
	if Controller and Controller.joystickadded then
		Controller.joystickadded(a1)
	end
end

function love.joystickremoved(a1)
	if Controller and Controller.joystickremoved then
		Controller.joystickremoved(a1)
	end
end

function love.resize(a1, a2)
	a1, a2 = tonumber(a1), tonumber(a2)

	if not a1 or not a2 or a1 <= 0 or a2 <= 0 then
		return
	end

	if PresentationPacer and PresentationPacer.refresh then
		PresentationPacer.refresh()
	end

	if WindowModeChangeState and WindowModeChangeState.applying then
		s45 = true

		return
	end

	updateScreenScale()

	s44 = (love.system and love.system.getOS and love.system.getOS() or nil) == "OS X" and 1.5 or 0

	fn114()
end

function love.visible(a1)
	a1 = a1 and true or false

	if PresentationPacer and PresentationPacer.refresh then
		PresentationPacer.refresh()
	end

	local v1 = WindowActivityState.visible ~= a1

	WindowActivityState.visible = a1

	if a1 and v1 then
		local v2 = love.system and love.system.getOS and love.system.getOS() or nil

		fn116()

		s44 = v2 == "OS X" and 1.5 or 0

		fn114()
	end
end

function reconcileWindowActivityState()
	if not love.window or not WindowActivityState then
		return
	end

	local focused = WindowActivityState.focused
	local visible = WindowActivityState.visible
	local v1 = focused
	local v2 = visible

	if love.window.hasFocus then
		local ok, res = pcall(love.window.hasFocus)

		if ok then
			v1 = res and true or false
		end
	end

	if love.window.isVisible then
		local ok2, res2 = pcall(love.window.isVisible)

		if ok2 then
			v2 = res2 and true or false
		end
	end

	if love.window.isMinimized then
		local ok3, res3 = pcall(love.window.isMinimized)

		if ok3 and res3 then
			v2 = false
		end
	end

	local v3 = v1 ~= focused or v2 ~= visible

	WindowActivityState.focused = v1
	WindowActivityState.visible = v2

	if v3 and PresentationPacer and PresentationPacer.refresh then
		PresentationPacer.refresh()
	end

	if v3 then
		refreshSecureDesktopState(true)
	end

	if v1 and focused == false or v2 and visible == false then
		fn116()
	end
end

function toVirtual(a1, a2)
	local v1 = (a1 - screenOffsetX) / screenScale
	local v2 = (a2 - screenOffsetY) / screenScale

	return v1, v2
end

function s32()
	if not fireman or not fireman.image or not lastLayout or not lastLayout.right then
		return nil
	end

	local frameW = fireman.frameW or 20
	local frameH = fireman.frameH or 20
	local fireman2 = ui.fireman or {}
	local scaleStep = math.max(1, math.floor(fireman2.scaleStep or 2))
	local right = lastLayout.right
	local v1 = right.x + (fireman2.offsetX or 16)
	local v2 = right.y + right.h + (fireman2.offsetY or -16) - frameH * scaleStep
	local jx = ui and ui.firemanShake and ui.firemanShake.jx or 0
	local v3 = math.floor(v1 + jx + 0.5)
	local v4 = math.floor(v2 + 0.5)

	return {
		x = v3,
		y = v4,
		w = frameW * scaleStep,
		h = frameH * scaleStep
	}
end

function __slotPadGameTargets(a1)
	a1 = a1 or {}

	if not ui or not lastLayout or not battlefield or not loadedAssets then
		return a1
	end

	if ui._echoShellChoosing and require("src.ui.flow").echo_shell.padTargets(ui, a1, __slotEchoShellContext()) then
		return a1
	end

	local ui2 = loadedAssets.ui or {}
	local v1 = battlefield.mode == "battle"
	local shopMode = ui._shopMode or ui._stoneMode

	local function fn122(a2)
		a1[#a1 + 1] = a2
		a2.group = a2.group or "hud"

		return a2
	end

	local spinstick = ui2.spinstick

	if spinstick and spinstick.frameW and lastLayout.slotPanel and not v1 and (not slotBgAnim or slotBgAnim.state == "done") then
		local slotPanel = lastLayout.slotPanel
		local spinstick2 = ui.spinstick or {}
		local v3 = math.floor(slotPanel.x + slotPanel.w + (spinstick2.offsetX or 4) + (spinShake.x or 0) + 0.5)
		local v4 = math.floor(slotPanel.y + (spinstick2.offsetY or 0) + (slotBgAnim and slotBgAnim.y or 0) + (spinShake.y or 0) + (ui.slot and ui.slot.stickyOffsetY or 0) + fn46() + 0.5)
		local hitExpandPx = tonumber(spinstick2.hitExpandPx or 0) or 0
		local hitExpandX = tonumber(spinstick2.hitExpandX or hitExpandPx) or 0
		local hitExpandY = tonumber(spinstick2.hitExpandY or hitExpandPx) or 0
		local v5 = v3 + (tonumber(spinstick2.hitOffsetX or 0) or 0) - hitExpandX
		local v6 = v4 + (tonumber(spinstick2.hitOffsetY or 0) or 0) - hitExpandY
		local weight = spinstick.frameW + hitExpandX * 2
		local v7 = spinstick.frameH + hitExpandY * 2

		if weight > 0 and v7 > 0 then
			fn122({
				action = "spin",
				id = "spin",
				x = v5,
				y = v6,
				w = weight,
				h = v7
			})
		end
	end

	if ui._stoneActivated and ui._stoneActivated.active then
		return a1
	end

	if not v1 and ui._manualCoreTargetingKey == "TricksterCube" and __slotCanUseTricksterCube() then
		for i, region in ipairs(require("src.game.cores").trickster_cube.regions(lastLayout.grid)) do
			fn122({
				id = "cube" .. region.row .. region.col,
				x = region.x,
				y = region.y,
				w = region.w,
				h = region.h
			})
		end
	end

	if not v1 and __slotBlastPadTargets then
		__slotBlastPadTargets(fn122)
	end

	if lastLayout.nudgeBtns and not v1 then
		local lastNudgeExtraX = ui.slot and ui.slot.lastNudgeExtraX or 0
		local lastNudgeExtraY = ui.slot and ui.slot.lastNudgeExtraY or 0
		local v8 = __slotNudgeSplit and __slotNudgeSplit()

		for j, nudgeBtn in ipairs(lastLayout.nudgeBtns) do
			if fn50(j) == true then
				if v8 then
					require("src.ui.screen").reverse_nudge.padTargets(j, nudgeBtn, lastNudgeExtraX, lastNudgeExtraY, fn122)
				else
					fn122({
						id = "nudge" .. j,
						x = math.floor(nudgeBtn.x + lastNudgeExtraX + 0.5),
						y = math.floor(nudgeBtn.y + lastNudgeExtraY + 0.5),
						w = nudgeBtn.w,
						h = nudgeBtn.h
					})
				end
			end
		end
	end

	local v9 = fn58()

	if v9 then
		fn122({
			id = "book",
			x = v9.dx,
			y = v9.dy,
			w = v9.bw * v9.scale,
			h = v9.bh * v9.scale
		})
	end

	local v10 = fn63 and fn63()

	if v10 and v10.w and v10.h then
		fn122({
			id = "corescroll",
			x = v10.x,
			y = v10.y,
			w = v10.w,
			h = v10.h
		})
	end

	for k, equippedCoreRect in ipairs(ui._equippedCoreRects or {}) do
		local v11, v12, v13, v14 = require("src.ui.widgets").core_inventory_hit.getBounds(equippedCoreRect)

		if v11 then
			fn122({
				id = "core" .. k,
				x = v11,
				y = v12,
				w = v13 - v11,
				h = v14 - v12
			})
		end
	end

	local itemPurchased = ui._itemPurchased
	local v15 = backgroundItemPanelImage

	if itemPurchased and v15 and #itemPurchased > 0 then
		local panel = ui.itemInventory and ui.itemInventory.panel or {}
		local scale = panel.scale or 1
		local width = v15:getWidth()
		local height = v15:getHeight()
		local v16
		local v17

		if panel.anchor == "battlefield-bottom-left" and lastLayout.right then
			local right = lastLayout.right

			v16 = (right.x or 0) + (panel.offsetX or 0)
			v17 = (right.y or 0) + (right.h or 0) - height * scale - (panel.offsetY or 0)
		elseif panel.anchor == "screen-bottom-left" and ui.virtual then
			v16 = (panel.x or 0) + (panel.offsetX or 0)
			v17 = (ui.virtual.H or 0) - height * scale - (panel.offsetY or 0)
		else
			v16 = panel.x or 20
			v17 = panel.y or 90
		end

		local v18 = math.floor(v16 + 0.5)
		local v19 = math.floor(v17 + 0.5)
		local v20 = math.floor(math.floor(width * scale + 0.5) + (panel.gapX or 8) + 0.5)

		for i2 = 1, math.min(#itemPurchased, getItemInventoryCapacity()) do
			if not itemPurchased[i2]._peddler then
				fn122({
					id = "item" .. i2,
					x = v18 + v20 * (i2 - 1),
					y = v19,
					w = width * scale,
					h = height * scale
				})
			end
		end
	end

	local right2 = lastLayout.right
	local battleFastForwardButtonRect = ui._battleFastForwardButtonRect

	if right2 and battleFastForwardButtonRect and fn91(right2) then
		fn122({
			action = "fastforward",
			id = "fastforward",
			x = battleFastForwardButtonRect.x,
			y = battleFastForwardButtonRect.y,
			w = battleFastForwardButtonRect.w,
			h = battleFastForwardButtonRect.h
		})
	end

	if not v1 and not shopMode then
		local v21 = s32()

		if v21 then
			fn122({
				action = "absorb",
				id = "absorb",
				x = v21.x,
				y = v21.y,
				w = v21.w,
				h = v21.h
			})
		end
	end

	if ui._shopMode and Render.getItemShopSlotRects then
		for i3, getItemShopSlotRect in ipairs(Render.getItemShopSlotRects(ui, loadedAssets) or {}) do
			fn122({
				id = "shop_" .. getItemShopSlotRect.kind .. getItemShopSlotRect.index,
				x = getItemShopSlotRect.x,
				y = getItemShopSlotRect.y,
				w = getItemShopSlotRect.w,
				h = getItemShopSlotRect.h
			})
		end
	end

	if ui._stoneMode and ui._stoneQuestCardHitAreas then
		for k2, v2 in pairs(ui._stoneQuestCardHitAreas) do
			if v2 and v2.x and v2.w then
				fn122({
					id = "stonequest" .. tostring(k2),
					x = v2.x,
					y = v2.y,
					w = v2.w,
					h = v2.h
				})

				local icon = v2.icon

				if icon and icon.w and icon.w > 0 then
					fn122({
						id = "stoneicon" .. tostring(k2),
						x = icon.x,
						y = icon.y,
						w = icon.w,
						h = icon.h
					})
				end
			end
		end
	end

	if Render2 and Render2.addPadTargets and lastLayout.right then
		Render2.addPadTargets(ui, lastLayout.right, loadedAssets, battlefield, a1)
	end

	if not shopMode then
		local WoodenWatchtower = require("src.game.combat").wooden_watchtower
		local allies = v1 and battlefield.allies or battlefield.rosterUnits

		for i4, ally in ipairs(allies or {}) do
			if ally and ally.x and ally.y and ally.alive ~= false and not ally.spawnHold and not ally._held then
				local v22 = WoodenWatchtower and WoodenWatchtower.visualY and WoodenWatchtower.visualY(ally, ally.y) or ally.y

				fn122({
					h = 24,
					w = 22,
					group = "unit",
					id = ally,
					x = ally.x - 12,
					y = v22 + 6,
					fx = ally.x + 3,
					fy = v22 + 18
				})
			end
		end

		require("src.ui.effects").wasteland_camel.padTarget(battlefield, lastLayout and lastLayout.right, fn122)
	end

	local v23 = ui.tooltip and ui.tooltip.locked and require("src.ui.imprint").panelPadTargets(fn122)

	if v23 then
		local count = 0

		for i5 = 1, #a1 do
			local v24 = a1[i5]
			local fx = v24.fx or v24.x + v24.w * 0.5
			local fy = v24.fy or v24.y + v24.h * 0.5

			if v24.panel or not (fx >= v23.x) or not (fx < v23.x + v23.w) or not (fy >= v23.y) or not (fy < v23.y + v23.h) then
				count = count + 1
				a1[count] = v24
			end
		end

		for i6 = #a1, count + 1, -1 do
			a1[i6] = nil
		end
	end

	return a1
end

function __slotPadResultTargets(a1)
	a1 = a1 or {}

	if Render2 and Render2.addDpsRowPadTargets and ui and lastLayout and lastLayout.right and loadedAssets then
		Render2.addDpsRowPadTargets(ui, lastLayout.right, loadedAssets, battlefield, a1)
	end

	return a1
end

function __slotPadModalTargets(a1)
	a1 = a1 or {}

	if not ui or not loadedAssets then
		return a1
	end

	if ui._coreSelect and ui._coreSelect.active then
		if Render.getCoreSelectPadTargets then
			Render.getCoreSelectPadTargets(ui, loadedAssets, a1)
		end

		return a1
	end

	if battlefield and battlefield.imprintModal and battlefield.imprintModal.active then
		require("src.ui.imprint").padTargets(function(a2)
			a1[#a1 + 1] = a2
		end)

		return a1
	end

	local right = lastLayout and lastLayout.right
	local classSelect = battlefield and battlefield.classSelect

	if classSelect and right and not classSelect.resolving then
		local weight = math.floor(math.min(180, right.w * 0.28))
		local v1 = math.floor(math.min(320, right.h * 0.8))
		local v2 = math.floor(weight * (ui.classCard and ui.classCard.gapMul or 0.2))
		local options = classSelect.options or {}
		local v3 = math.max(1, math.min(3, #options))
		local v4 = right.x + math.floor((right.w - (weight * v3 + v2 * math.max(0, v3 - 1))) / 2)
		local v5 = right.y + math.floor((right.h - v1) / 2)

		for i = 1, v3 do
			if options[i] then
				a1[#a1 + 1] = {
					group = "modal",
					id = "class" .. i,
					x = v4,
					y = v5,
					w = weight,
					h = v1,
					order = i,
					fy = v5 + v1 * 0.3
				}
			end

			v4 = v4 + weight + v2
		end

		return a1
	end

	local awakeningModal = battlefield and battlefield.awakeningModal

	if awakeningModal and awakeningModal.rects and not awakeningModal.resolving then
		for j, rect in ipairs(awakeningModal.rects) do
			a1[#a1 + 1] = {
				group = "modal",
				id = "awakening" .. j,
				x = rect.x,
				y = rect.y,
				w = rect.w,
				h = rect.h,
				order = j,
				fy = rect.y + rect.h * 0.3
			}
		end
	end

	return a1
end

local function fn117()
	if not fireman or not fireman.image or not lastLayout or not lastLayout.right then
		return nil
	end

	local frameW = fireman.frameW or 20
	local frameH = fireman.frameH or 20
	local fireman2 = ui.fireman or {}
	local scaleStep = math.max(1, math.floor(fireman2.scaleStep or 2))
	local right = lastLayout.right
	local v1 = right.x + (fireman2.offsetX or 16)
	local v2 = right.y + right.h + (fireman2.offsetY or -16) - frameH * scaleStep
	local jx = ui and ui.firemanShake and ui.firemanShake.jx or 0
	local v3 = math.floor(v1 + jx + 0.5)
	local v4 = math.floor(v2 + 0.5)
	local name = fireman.animations[fireman.anim.name] or fireman.animations.onidle
	local row = name and name.row or 3
	local rows = fireman.rows[row] and #fireman.rows[row] or 1
	local frames = math.max(1, math.min(name and name.frames or rows, rows))
	local frame = math.max(1, math.min(fireman.anim.frame or 1, frames))
	local rows2 = fireman.rows[row] and fireman.rows[row][frame]

	return {
		x = v3,
		y = v4,
		scale = scaleStep,
		frameW = frameW,
		frameH = frameH,
		animName = fireman.anim.name,
		frame = frame,
		quad = rows2
	}
end

function s34(mouseX, mouseY)
	if battlefield and battlefield.imprintModal and battlefield.imprintModal.active then
		return false
	end

	if ui and ui.pauseOverlayState and ui.pauseOverlayState.active then
		return false
	end

	if ui and ui._coinPopupsActive then
		return false
	end

	if battlefield and battlefield.gameOver then
		return false
	end

	if fn54(mouseX, mouseY) then
		return false
	end

	if not firemanSpriteImageData or not fireman or not fireman.image then
		return false
	end

	local v1 = fn117()

	if not v1 or not v1.quad then
		return false
	end

	local v2 = (mouseX - v1.x) / math.max(1e-09, v1.scale)
	local v3 = (mouseY - v1.y) / math.max(1e-09, v1.scale)

	if v2 < 0 or v3 < 0 or v2 >= v1.frameW or v3 >= v1.frameH then
		return false
	end

	local imgW, imgH = fireman.image:getDimensions()
	local qx, qy = v1.quad:getViewport()
	local v4 = math.floor(qx + v2)
	local v5 = math.floor(qy + v3)

	if v4 < 0 or v5 < 0 or imgW <= v4 or imgH <= v5 then
		return false
	end

	local pxR, pxG, pxB, pxA = firemanSpriteImageData:getPixel(v4, v5)

	return (pxA or 0) > 0.01
end

function s35(mouseX, mouseY)
	if battlefield and battlefield.imprintModal and battlefield.imprintModal.active then
		return false
	end

	if ui and ui.pauseOverlayState and ui.pauseOverlayState.active then
		return false
	end

	if ui and ui._coinPopupsActive then
		return false
	end

	if battlefield and battlefield.gameOver then
		return false
	end

	if fn54(mouseX, mouseY) then
		return false
	end

	if not backgroundFiremanBgData then
		return false
	end

	local v1 = s32()

	if not v1 then
		return false
	end

	local scaleStep = math.max(1, math.floor(ui and ui.fireman and ui.fireman.scaleStep or 2))
	local shadowExtraPx = math.max(0, math.floor(ui and ui.fireman and ui.fireman.shadowExtraPx or 8))
	local v2 = v1.x - scaleStep
	local v3 = v1.y - scaleStep
	local v4 = v1.x + v1.w + scaleStep
	local v5 = v1.y + v1.h + scaleStep + shadowExtraPx

	if mouseX < v2 or v4 < mouseX or mouseY < v3 or v5 < mouseY then
		return false
	end

	local jx = ui and ui.firemanShake and ui.firemanShake.jx or 0
	local v6 = backgroundFiremanBgData
	local v7 = math.floor(mouseX - jx + 0.5)
	local v8 = math.floor(mouseY + 0.5)
	local imgW, imgH = v6:getDimensions()

	if v7 < 0 or v8 < 0 or imgW <= v7 or imgH <= v8 then
		return false
	end

	local pxR, pxG, pxB, pxA = v6:getPixel(v7, v8)

	return (pxA or 0) > 0.01
end

function s31(a1)
	if not fireman then
		return
	end

	if fireman.anim and fireman.anim.name == a1 then
		return
	end

	fireman.anim.name = a1
	fireman.anim.t = 0
	fireman.anim.frame = 1

	if ui and ui.firemanShake and (a1 == "on" or a1 == "off") then
		local animations = fireman.animations and fireman.animations[a1]
		local v1 = 0.25

		if animations and animations.frames and animations.speed then
			v1 = animations.frames * animations.speed
		end

		ui.firemanShake.active = true
		ui.firemanShake.t = 0
		ui.firemanShake.dur = v1

		local fireman2 = ui.fireman or {}

		ui.firemanShake.ampPx = math.max(1, math.floor((fireman2.shakeAmpPx or 2) + 0.5))
		ui.firemanShake.freq = fireman2.shakeFreq or 18
	end
end

local total = 0
local s50 = 60

local function fn118()
	if s11 then
		s11()
	end
end

function updateStageIntroBanner(a1)
	if not stageIntroBanner.active then
		return
	end

	if ui and ui.pauseOverlayState and ui.pauseOverlayState.active then
		return
	end

	stageIntroBanner.t = stageIntroBanner.t + a1

	if stageIntroBanner.state == "enter" then
		if stageIntroBanner.t >= stageIntroBanner.durEnter then
			stageIntroBanner.state = "hold"
			stageIntroBanner.t = 0
		end
	elseif stageIntroBanner.state == "hold" then
		if stageIntroBanner.t >= stageIntroBanner.durHold then
			stageIntroBanner.state = "exit"
			stageIntroBanner.t = 0
		end
	elseif stageIntroBanner.state == "exit" and stageIntroBanner.t >= stageIntroBanner.durExit then
		stageIntroBanner.state = "idle"
		stageIntroBanner.active = false
		stageIntroBanner.t = 0
	end
end

local function fn119(a1, currentGameLang)
	local Language2 = require("src.data.language")
	local v1 = "menu_stage_name_" .. tostring(a1)
	local text = Language2.getText(v1, currentGameLang)

	if text == v1 then
		return Language2.getText("menu_stage", currentGameLang) .. " " .. tostring(a1)
	end

	return text
end

local function fn120(a1, currentGameLang)
	if currentGameLang ~= "ko" then
		local Language2 = require("src.data.language")
		local v1 = a1 == 1 and "difficulty_easy" or a1 == 2 and "difficulty_normal" or a1 == 3 and "difficulty_hard" or nil
		local text = Language2.getText("difficulty_label", currentGameLang)

		if text == "difficulty_label" then
			text = "Difficulty"
		end

		local v2 = v1 and Language2.getText(v1, currentGameLang) or nil

		if not v2 or v2 == v1 then
			v2 = a1 == 1 and "Easy" or a1 == 2 and "Normal" or a1 == 3 and "Hard" or ""
		end

		return v2 ~= "" and text .. " - " .. v2 or text
	end

	if currentGameLang == "en" then
		if a1 == 1 then
			return "Difficulty - Easy"
		elseif a1 == 2 then
			return "Difficulty - Normal"
		elseif a1 == 3 then
			return "Difficulty - Hard"
		else
			return "Difficulty"
		end
	elseif currentGameLang == "ja" then
		if a1 == 1 then
			return "難易度 - イージー"
		elseif a1 == 2 then
			return "難易度 - ノーマル"
		elseif a1 == 3 then
			return "難易度 - ハード"
		else
			return "難易度"
		end
	elseif a1 == 1 then
		return "난이도 - 쉬움"
	elseif a1 == 2 then
		return "난이도 - 보통"
	elseif a1 == 3 then
		return "난이도 - 어려움"
	else
		return "난이도"
	end
end

local function fn121(a1, fontGameOver, a2, a3, a4)
	love.graphics.setFont(fontGameOver)

	local width = fontGameOver:getWidth(a1) * a3
	local height = fontGameOver:getHeight() * a3
	local v1 = (ui.virtual.W - width) / 2
	local v2 = a2 - height / 2

	love.graphics.setColor(a4[1], a4[2], a4[3], a4[4])
	love.graphics.print(a1, math.floor(v1 + 0.5), math.floor(v2 + 0.5), 0, a3, a3)
end

function drawStageIntroBanner()
	if not stageIntroBanner.active then
		return
	end

	local v1 = 0
	local v2 = 0
	local v3 = 0

	if stageIntroBanner.state == "enter" then
		local durEnter = math.min(1, stageIntroBanner.t / stageIntroBanner.durEnter)

		v1 = 1 - math.pow(1 - durEnter, 3)
		v2 = v1
		v3 = math.max(0, math.min(1, (durEnter - 0.4) / 0.6))
	elseif stageIntroBanner.state == "hold" then
		v1 = 1
		v2 = 1
		v3 = 1
	elseif stageIntroBanner.state == "exit" then
		local durExit = math.min(1, stageIntroBanner.t / stageIntroBanner.durExit)

		v1 = 1 - durExit * durExit * durExit
		v2 = v1
		v3 = math.max(0, math.min(1, 1 - durExit / 0.6))
	end

	if v2 > 0 and ui and ui.virtual then
		love.graphics.setColor(0, 0, 0, 0.25 * v2)
		love.graphics.rectangle("fill", 0, 0, ui.virtual.W, ui.virtual.H)
	end

	local v4 = stageIntroBanner.maxH * v1

	if v4 > 0 and ui and ui.virtual then
		local v5 = ui.virtual.H / 2

		love.graphics.setColor(0, 0, 0, 0.75)
		love.graphics.rectangle("fill", 0, v5 - v4 / 2, ui.virtual.W, v4)

		if v3 > 0 and v4 > 15 then
			local currentGameLang = _G.currentGameLang or ui and ui.menuSettings and ui.menuSettings.language or "ko"
			local v6 = fn119(stageIntroBanner.stage, currentGameLang)
			local v7 = fn120(stageIntroBanner.difficulty, currentGameLang)
			local endlessIsActive = require("src.game.endless").isActive(battlefield)

			if endlessIsActive then
				v7 = Language.getText("menu_mode_endless", currentGameLang)
			end

			local fontGameOver = ui.fontGameOver or ui.font or love.graphics.getFont()
			local fontGameOver2 = fontGameOver
			local v8 = 2.2
			local v9 = 1.2

			fn121(v6, fontGameOver2, v5 - 14, v8, {
				1,
				1,
				1,
				v3
			})

			local v10 = {
				1,
				1,
				1,
				v3
			}

			if stageIntroBanner.difficulty == 1 then
				v10 = {
					0.45,
					0.92,
					0.55,
					v3
				}
			elseif stageIntroBanner.difficulty == 2 then
				v10 = {
					0.95,
					0.7,
					0.3,
					v3
				}
			elseif stageIntroBanner.difficulty == 3 then
				v10 = {
					1,
					0.4,
					0.35,
					v3
				}
			end

			if endlessIsActive then
				local COLOR = require("src.game.endless").COLOR

				v10 = {
					COLOR[1],
					COLOR[2],
					COLOR[3],
					v3
				}
			end

			fn121(v7, fontGameOver, v5 + 14, v9, v10)
		end
	end

	love.graphics.setColor(1, 1, 1, 1)
end

function love.update(a1)
	webMenu.updateStageMusic(phase, menuPlayTransition.active)
	if MainMenuLeakMonitor then
		MainMenuLeakMonitor.countUpdate(a1)
		MainMenuLeakMonitor.update()
	end

	if TransitionStress then
		TransitionStress.update(a1)
	end

	local v1 = tonumber(a1) or 0

	if v1 ~= v1 or v1 < 0 or v1 == math.huge then
		v1 = 0
	end

	a1 = math.min(v1, 0.1)

	if slot and slot.advanceManualReels then
		local v10 = __slotReelsUpdated == false and a1 or 0

		if v10 + (v1 - a1) > 0 then
			slot:advanceManualReels(v10 + (v1 - a1))
		end
	end

	__slotReelsUpdated = false

	require("src.game.discovery").observe(a1)
	require("src.leaderboard").update(v1)
	require("src.game.achievements").update(v1)
	require("src.ui.ranking").update(v1)
	require("src.ui.achievements").update(v1)

	if battlefield and battlefield.gameOver then
		battlefield.gameOverT = (battlefield.gameOverT or 0) + a1

		if ui then
			if ui._coreSelect then
				ui._coreSelect = nil

				CoreSelectFlow.clearDeferred(ui)
			end

			if ui.pauseOverlayState and ui.pauseOverlayState.active then
				ui.pauseOverlayState.active = false
				ui.pauseOverlayState.settingsMode = false
			end
		end
	end

	if StartupSplash and StartupSplash.isActive and StartupSplash.isActive() then
		StartupSplash.update(v1)

		if StartupSplash.isActive() then
			if StartupSplash.isRevealing and StartupSplash.isRevealing() and phase == "menu" and Mainmenu and Mainmenu.update then
				Mainmenu.update(a1, -10000, -10000)

				if Mainmenu.updateCurrency then
					Mainmenu.updateCurrency(a1)
				end
			end

			return
		end
	end

	if Controller and Controller.update then
		Controller.update(a1)
	end

	if EditionNotice and EditionNotice.update then
		EditionNotice.update(a1)
	end

	if Render and Render.prewarmClassSelectionStaticStep and loadedAssets then
		Render.prewarmClassSelectionStaticStep(loadedAssets)
	end

	local crookedFangSwap = ui and ui.slot and ui.slot.crookedFangSwap
	local active = ui and ui.pauseOverlayState and ui.pauseOverlayState.active

	if crookedFangSwap and crookedFangSwap.active and not active then
		crookedFangSwap.t = (crookedFangSwap.t or 0) + v1

		if crookedFangSwap.t >= (crookedFangSwap.dur or 0.3) then
			completeCrookedFangSwap()
		end
	end

	local tricksterCubeTurn = ui and ui.slot and ui.slot.tricksterCubeTurn

	if tricksterCubeTurn and tricksterCubeTurn.active and not active then
		tricksterCubeTurn.t = (tricksterCubeTurn.t or 0) + v1

		if tricksterCubeTurn.t >= (tricksterCubeTurn.dur or 0.5) and __slotCompleteTricksterCubeTurn then
			__slotCompleteTricksterCubeTurn()
		end
	end

	if M.banStampImpactPendingAt and love.timer.getTime() >= M.banStampImpactPendingAt then
		playStampSound()

		local v11 = (ui and ui.coreEquipped and ui.coreEquipped.banStamp or {}).shake or {}

		screenLineShake.active = true
		screenLineShake.t = 0
		screenLineShake.dur = math.max(0.01, tonumber(v11.screenDurSec or 0.14) or 0.14)
		screenLineShake.ampPx = math.max(0, tonumber(v11.screenAmpPx or 0.55) or 0.55)
		screenLineShake.freq = math.max(0.01, tonumber(v11.screenFreqHz or 28) or 28)
		screenLineShake.axis = "xy"
		screenLineShake.x, screenLineShake.y = 0, 0
		M.banStampImpactPendingAt = nil
	end

	if reconcileWindowActivityState then
		reconcileWindowActivityState()
	end

	if AudioDeviceRouter and AudioDeviceRouter.update then
		AudioDeviceRouter.update(v1, not WindowActivityState or WindowActivityState.secureDesktop ~= true)
	end

	if copycapHitStop and copycapHitStop.active then
		copycapHitStop.t = (copycapHitStop.t or 0) + v1

		if not ((copycapHitStop.t or 0) < (copycapHitStop.dur or 0.055)) then
			copycapHitStop.active = false
			copycapHitStop.t = 0
		else
			a1 = 0
		end
	end

	pcall(require("src.ui.widgets").shader_warmup.idle, battlefield)

	if UnitSpawnFX and UnitSpawnFX.update then
		UnitSpawnFX.update(v1)

		if UnitSpawnFX.isHitStopping and UnitSpawnFX.isHitStopping() then
			a1 = 0
		end

		local v12 = UnitSpawnFX.takeDescentCue and UnitSpawnFX.takeDescentCue()
		local audio = v12 and (not ui or not ui.pauseOverlayState or not ui.pauseOverlayState.active) and loadedAssets and loadedAssets.audio and loadedAssets.audio[v12]

		if audio then
			if audio.setPitch then
				audio:setPitch(1)
			end

			if audio:isPlaying() then
				audio:stop()
			end

			audio:play()
		end

		local v13 = UnitSpawnFX.takeDescentKick and UnitSpawnFX.takeDescentKick()

		if v13 then
			screenLineShake.active = true
			screenLineShake.t = 0
			screenLineShake.dur = v13[1]
			screenLineShake.ampPx = v13[2]
			screenLineShake.freq = v13[3]
			screenLineShake.axis = "xy"
			screenLineShake.x, screenLineShake.y = 0, 0
		end
	end

	if Render2 and Render2.updateSlotWinEffects then
		Render2.updateSlotWinEffects(a1)
	end

	if s23 and s23.active then
		s23.t = (s23.t or 0) + (a1 or 0)

		if s23.t >= (s23.dur or 0.46) then
			s23.active = false
			s23.t = 0
		end
	end

	_G.frameCount = (_G.frameCount or 0) + 1

	if updateStageIntroBanner then
		updateStageIntroBanner(a1)
	end

	if Postprocess and Postprocess.update then
		Postprocess.update(a1)
	end

	if s44 > 0 then
		local v14 = s44

		s44 = s44 - a1

		if math.floor(v14 / 0.3) ~= math.floor(s44 / 0.3) and fn114 then
			fn114()
		end
	end

	if cursorImage and love.system and love.system.getOS and love.system.getOS() == "OS X" then
		s47 = s47 - a1

		if s47 <= 0 then
			s47 = s46

			fn114()
		end
	end

	total = total + a1

	if total >= s50 then
		total = 0

		fn118()
	end

	if displayModeTransition.active then
		local v15 = displayModeTransition

		v15.t = v15.t + a1

		if v15.phase == "fade_in" then
			v15.alpha = math.min(1, v15.t / v15.fadeDur)

			if v15.t >= v15.fadeDur then
				v15.phase = "switch"
				v15.t = 0

				local targetMode = v15.targetMode
				local v16 = applyDisplayMode and applyDisplayMode(targetMode) or false

				if v16 and ui and ui.menuSettings then
					ui.menuSettings.displayMode = targetMode
				end

				if not v16 and v15.revertWindowScale and ui and ui.menuSettings then
					ui.menuSettings.windowScale = v15.revertWindowScale
				end

				v15.revertWindowScale = nil

				if updateScreenScale then
					updateScreenScale()

					s45 = false
				end

				local v17 = v15.vx * (screenScale or 1) + (screenOffsetX or 0)
				local v18 = v15.vy * (screenScale or 1) + (screenOffsetY or 0)

				if love.mouse and love.mouse.setPosition then
					love.mouse.setPosition(v17, v18)
				end

				if fn114 then
					fn114()
				end
			end
		elseif v15.phase == "switch" then
			v15.phase = "fade_out"
			v15.t = 0
			v15.alpha = 1
		elseif v15.phase == "fade_out" then
			v15.alpha = math.max(0, 1 - v15.t / v15.fadeDur)

			if v15.t >= v15.fadeDur then
				v15.active = false
				v15.phase = "idle"
				v15.alpha = 0

				if fn114 then
					fn114()
				end
			end
		end
	end

	if updateBgmMix then
		updateBgmMix(a1, phase, ui, battlefield)
	end

	if updateStoneSlotModFade then
		updateStoneSlotModFade(a1)
	end

	if ui and ui._sfxTimers then
		for i = #ui._sfxTimers, 1, -1 do
			local sfxTimers = ui._sfxTimers[i]

			sfxTimers.t = (sfxTimers.t or 0) - a1

			if sfxTimers.t <= 0 then
				local fn = sfxTimers.fn

				table.remove(ui._sfxTimers, i)

				if fn then
					fn()
				end
			end
		end
	end

	updateMenuPlayTransition(a1)

	if Tutorial and Tutorial.isPending and Tutorial.isPending() and phase == "spin" and not fn112() and not menuPlayTransition.active and (not stageIntroBanner or not stageIntroBanner.active) and (not slotBgAnim or slotBgAnim.state == "done") and (not coreBgAnim or coreBgAnim.state == "done") and (not coreNumAnim or coreNumAnim.state == "done") and (not s24 or s24.state == "done") and (not scrollIntroAnim or scrollIntroAnim.slideState == "done" and scrollIntroAnim.done == true) and Tutorial.activatePending then
		Tutorial.activatePending()
	end

	if not fn112() and Tutorial and Tutorial.isActive and Tutorial.isActive() then
		local mouseX, mouseY = love.mouse.getPosition()
		local v19 = (mouseX - screenOffsetX) / (screenScaleX or screenScale)
		local v20 = (mouseY - screenOffsetY) / (screenScaleY or screenScale)

		if ui then
			ui._tutorialCursorX, ui._tutorialCursorY = v19, v20
			ui._nudgeHoverIdx = 0
			ui._monsterHeadHovered = false
			ui._itemHoverDef = nil
			ui._itemHoverKey = nil
			ui._coreScrollHoverHard = false

			if ui.slotBookIconState then
				ui.slotBookIconState.hovered = false
				ui.slotBookIconState.fade = 0
				ui.slotBookIconState.cursor = nil
			end

			if ui.symbolOddsTooltipState then
				ui.symbolOddsTooltipState.hovered = false
				ui.symbolOddsTooltipState.fade = 0
				ui.symbolOddsTooltipState.cursor = nil
			end

			if ui._itemPanelHover then
				for k, v2 in pairs(ui._itemPanelHover) do
					if type(v2) == "table" then
						v2.u = 0
						v2.hoverY = 0
					end
				end
			end
		end

		if tooltip then
			tooltip.mouseX, tooltip.mouseY = -9999, -9999
			tooltip.candidate = nil
			tooltip.target = nil
			tooltip.fade = 0
			tooltip.state = "IDLE"
		end

		Tutorial.update(a1, v19, v20, ui)
		Mainmenu.updateCurrency(a1)

		return
	end

	if upgradeTransition.active then
		upgradeTransition.t = upgradeTransition.t + a1

		if upgradeTransition.t >= upgradeTransition.dur then
			upgradeTransition.active = false

			if upgradeTransition.state == "in" then
				phase = "upgrade"

				if ui and ui._restartAfterUpgradeEnter == true then
					ui._restartAfterUpgradeEnter = false

					restartGameSession({
						targetPhase = "upgrade",
						skipIntro = true
					})
				end
			elseif upgradeTransition.state == "out" then
				phase = "menu"
			end

			upgradeTransition.state = "idle"
		end
	end

	if phase == "upgrade" then
		local mouseX2, mouseY2 = love.mouse.getPosition()
		local v21 = (mouseX2 - screenOffsetX) / screenScale
		local v22 = (mouseY2 - screenOffsetY) / screenScale

		if Upgrade.update(a1, v21, v22) == "back" and not upgradeTransition.active then
			fn24(ui)

			upgradeTransition.state = "out"
			upgradeTransition.active = true
			upgradeTransition.t = 0
		end

		Mainmenu.updateCurrency(a1)

		return
	end

	if phase == "menu" then
		ensureMenuSettingsOverlayState()
		updateMenuSettingsOverlay(a1)

		if menuPlayTransition.active then
			local mouseX3, mouseY3 = love.mouse.getPosition()
			local v23 = (mouseX3 - screenOffsetX) / screenScale
			local v24 = (mouseY3 - screenOffsetY) / screenScale

			Mainmenu.update(a1, v23, v24)
			Mainmenu.updateCurrency(a1)

			return
		end

		local mouseX4, mouseY4 = love.mouse.getPosition()
		local v25 = (mouseX4 - screenOffsetX) / screenScale
		local v26 = (mouseY4 - screenOffsetY) / screenScale
		local v27 = (ui and ui.menuSettingsOverlayState and ui.menuSettingsOverlayState.open) == true
		local v28 = v25
		local v29 = v26

		if v27 then
			v28, v29 = -10000, -10000

			if Mainmenu and Mainmenu.exitConfirm and Mainmenu.exitConfirm.active then
				v28, v29 = v25, v26
			end
		end

		local v30 = Mainmenu.update(a1, v28, v29)

		if not v27 and v30 then
			if v30 == "play" or type(v30) == "table" and (v30.type == "play" or v30.type == "continue") then
				local v31 = 1
				local v32 = 1
				local v33 = false

				if type(v30) == "table" then
					v31 = tonumber(v30.stage or 1) or 1
					v32 = tonumber(v30.difficulty or 1) or 1
					v33 = v30.type == "continue"
				end

				startMenuPlayTransition(v31, v32, {
					resume = v33,
					machine = type(v30) == "table" and v30.machine or nil,
					endless = type(v30) == "table" and v30.endless == true or nil
				})
			elseif v30 == "upgrade" then
				Upgrade.resetCamera()

				local upgradeRect = Mainmenu.upgradeRect

				if upgradeRect then
					upgradeTransition.cx = upgradeRect.x + upgradeRect.w / 2
					upgradeTransition.cy = upgradeRect.y + upgradeRect.h / 2
				else
					upgradeTransition.cx = (ui and ui.virtual and ui.virtual.W or 1280) / 2
					upgradeTransition.cy = (ui and ui.virtual and ui.virtual.H or 720) / 2
				end

				local v34 = ui and ui.virtual and ui.virtual.W or 1280
				local v35 = ui and ui.virtual and ui.virtual.H or 720
				local cx = math.max(upgradeTransition.cx, v34 - upgradeTransition.cx)
				local cy = math.max(upgradeTransition.cy, v35 - upgradeTransition.cy)

				upgradeTransition.maxR = math.sqrt(cx * cx + cy * cy)
				upgradeTransition.state = "in"
				upgradeTransition.active = true
				upgradeTransition.t = 0
			elseif v30 == "collection" then
				print("Collection clicked")
			elseif v30 == "achievement" then
				require("src.ui.achievements").open()
			elseif v30 == "settings" then
				openMenuSettingsOverlay()
			end
		end

		if tooltip then
			tooltip.mouseX, tooltip.mouseY = v25, v26
		end

		return
	end

	if fn110() and not fn112() then
		local mouseX5, mouseY5 = love.mouse.getPosition()
		local v36 = (mouseX5 - screenOffsetX) / screenScale
		local v37 = (mouseY5 - screenOffsetY) / screenScale

		Tutorial.update(a1, v36, v37, ui)
		fn113(v36, v37)
	elseif ui then
		ui._tutorialBlockNonSlot = false
		ui._tutorialAllowReadyIcon = false
		ui._tutorialAllowUnitInteraction = false
		ui._tutorialAllowFiremanHover = false
	end

	local v38 = (ui and ui.pauseOverlayState and ui.pauseOverlayState.active and ui.pauseOverlayState.settingsMode) == true or fn110() and not fn112() and (not Tutorial or not Tutorial.allowsUnitHover or not Tutorial.allowsUnitHover()) and (not Tutorial or not Tutorial.isAbsorbModalStep or not Tutorial.isAbsorbModalStep())
	local pauseOverlayState = ui and ui.pauseOverlayState
	local pauseOverlay = ui and ui.pauseOverlay

	if pauseOverlayState and pauseOverlayState.active and pauseOverlay then
		local visibleY = pauseOverlayState.active and not pauseOverlayState.codexOpen and (pauseOverlay.visibleY or 0) or pauseOverlay.hiddenY or -(ui and ui.virtual and ui.virtual.H or 128)
		local v39 = pauseOverlay.spring and pauseOverlay.spring.k or 90
		local damping = pauseOverlay.spring and pauseOverlay.spring.damping or 12
		local maxVel = pauseOverlay.spring and pauseOverlay.spring.maxVel or 2000
		local v40 = pauseOverlayState.y or 0
		local v41 = pauseOverlayState.v or 0
		local v42 = v41 + ((visibleY - v40) * v39 - damping * v41) * (a1 or 0)

		if maxVel and maxVel > 0 then
			if maxVel < v42 then
				v42 = maxVel
			elseif v42 < -maxVel then
				v42 = -maxVel
			end
		end

		local v43 = v40 + v42 * (a1 or 0)
		local snapEps = pauseOverlay and pauseOverlay.snapEps or 0.5

		if math.abs(v42) < 0.02 and snapEps > math.abs(visibleY - v43) then
			v43 = visibleY
			v42 = 0
		end

		pauseOverlayState.y = v43
		pauseOverlayState.v = v42

		if pauseOverlayState._settingsPending and not pauseOverlayState.settingsMode then
			pauseOverlayState._settingsT = (pauseOverlayState._settingsT or 0) + (a1 or 0)

			if (pauseOverlay and pauseOverlay.settingsDelaySec or 0.35) <= (pauseOverlayState._settingsT or 0) then
				pauseOverlayState.settingsMode = true
				pauseOverlayState.langDropdownOpen = false
				pauseOverlayState._settingsPending = false
				pauseOverlayState._settingsT = 0
				pauseOverlayState.settingsPaperT = 0
			end
		end

		if pauseOverlayState.settingsMode then
			pauseOverlayState.settingsPaperT = (pauseOverlayState.settingsPaperT or 0) + (a1 or 0)

			local ui2 = loadedAssets and loadedAssets.ui
			local optionPaperBackground = ui2 and ui2.optionPaperBackground
			local optionPaperBackground2 = pauseOverlay.optionPaperBackground

			if optionPaperBackground and optionPaperBackground2 then
				local scale = optionPaperBackground2.scale or 1
				local weight = math.floor(optionPaperBackground:getWidth() * scale + 0.5)
				local v44 = math.floor((ui.virtual.W - weight) / 2)
				local offsetY = math.floor((optionPaperBackground2.offsetY or 0) + 0.5)
				local v45 = 0.08
				local v46 = 0.45
				local settingsPaperT = pauseOverlayState.settingsPaperT or 0
				local v47 = -40

				if v45 <= settingsPaperT then
					local v48 = math.min(1, (settingsPaperT - v45) / v46)

					v47 = -40 * (1 - (1 - (1 - v48) * (1 - v48) * (1 - v48)))
				end

				local v49 = math.floor((pauseOverlayState.y or 0) + 0.5)
				local v50 = offsetY + v47
				local v51 = math.floor(optionPaperBackground:getHeight() * scale + 0.5)
				local v52, v53, v54, v55 = fn99(v44, v49 + v50, weight, v51, optionPaperBackground2)
				local v56, v57, weight2, v58 = fn101(v52, v53, v54, v55)

				updateSettingsDrag(pauseOverlayState, {
					content = {
						x = v56,
						y = v57,
						w = weight2,
						h = v58
					}
				})

				local v59 = fn98("pause")
				local v60 = fn102(v59, pauseOverlayState)

				pauseOverlayState.settingsScrollMax = math.max(0, v60 - v58)
				pauseOverlayState.settingsScrollY = pauseOverlayState.settingsScrollY or 0

				if pauseOverlayState.settingsScrollY < 0 then
					pauseOverlayState.settingsScrollY = 0
				end

				if pauseOverlayState.settingsScrollY > pauseOverlayState.settingsScrollMax then
					pauseOverlayState.settingsScrollY = pauseOverlayState.settingsScrollMax
				end

				__slotSettingsUpdateScroll(pauseOverlayState, a1)
			end
		else
			require("src.ui.widgets").smooth_scroll.stop(pauseOverlayState, "settingsScrollY")

			pauseOverlayState.settingsPaperT = nil
			pauseOverlayState.settingsScrollMax = 0

			if pauseOverlayState.settingsScrollY and pauseOverlayState.settingsScrollY < 0 then
				pauseOverlayState.settingsScrollY = 0
			end
		end

		local mouseX6, mouseY6 = love.mouse.getPosition()
		local v61 = (mouseX6 - screenOffsetX) / screenScale
		local v62 = (mouseY6 - screenOffsetY) / screenScale

		if tooltip then
			tooltip.mouseX, tooltip.mouseY = v61, v62
			tooltip.candidate = nil

			if tooltip.state then
				tooltip.state = "IDLE"
			end
		end

		pauseOverlayState.forfeitShown = __slotForfeitAvailable() == true

		if pauseOverlayState.codexOpen then
			if pauseOverlayState.codexBook == nil then
				pauseOverlayState.codexT = (pauseOverlayState.codexT or 0) + (a1 or 0)

				if pauseOverlayState.codexT >= (pauseOverlay and pauseOverlay.settingsDelaySec or 0.35) then
					pauseOverlayState.codexBook = Mainmenu.openCollectionInGame() and "open" or "done"
				end
			elseif pauseOverlayState.codexBook == "open" and Mainmenu.collection.update(a1, v61, v62) == "closed" then
				pauseOverlayState.codexBook = "done"
			end

			if pauseOverlayState.codexBook == "done" then
				pauseOverlayState.codexOpen, pauseOverlayState.codexBook, pauseOverlayState.codexT = false, nil, 0

				if pauseOverlayState.codexDirect then
					pauseOverlayState.codexDirect = nil
					pauseOverlayState.active = false
				else
					playWoodDropSound()
				end
			end

			v61, v62 = -10000, -10000
		end

		local ui3 = loadedAssets and loadedAssets.ui
		local optionButtonRope = ui3 and ui3.optionButtonRope
		local playButtonDarkData = ui3 and ui3.playButtonDarkData
		local replayButtonDarkData = ui3 and ui3.replayButtonDarkData
		local forfeitButtonDarkData = ui3 and ui3.forfeitButtonDarkData
		local optionButtonDarkData = ui3 and ui3.optionButtonDarkData
		local toMainMenuButtonDarkData = ui3 and ui3.toMainMenuButtonDarkData
		local buttonRopes = ui and ui.pauseOverlay and ui.pauseOverlay.buttonRopes
		local playButtonDark = ui and ui.pauseOverlay and ui.pauseOverlay.playButtonDark
		local replayButtonDark = ui and ui.pauseOverlay and ui.pauseOverlay.replayButtonDark
		local forfeitButtonDark = ui and ui.pauseOverlay and ui.pauseOverlay.forfeitButtonDark
		local optionButtonDark = ui and ui.pauseOverlay and ui.pauseOverlay.optionButtonDark
		local toMainMenuButtonDark = ui and ui.pauseOverlay and ui.pauseOverlay.toMainMenuButtonDark

		if not optionButtonRope or not buttonRopes or not buttonRopes.positions then
			pauseOverlayState.playHovered = false
			pauseOverlayState.replayHovered = false
			pauseOverlayState.forfeitHovered = false
			pauseOverlayState.optionHovered = false
			pauseOverlayState.toMainHovered = false
		else
			local playHovered = pauseOverlayState.playHovered
			local replayHovered = pauseOverlayState.replayHovered
			local forfeitHovered = pauseOverlayState.forfeitHovered
			local optionHovered = pauseOverlayState.optionHovered
			local toMainHovered = pauseOverlayState.toMainHovered
			local offsetX = math.floor((buttonRopes.offsetX or 0) + 0.5)
			local offsetY2 = math.floor((buttonRopes.offsetY or 0) + 0.5)
			local list = {}

			for j, position in ipairs(buttonRopes.positions) do
				local v63 = math.floor((position.x or 0) + offsetX + 0.5)

				table.insert(list, {
					idx = j,
					x = v63
				})
			end

			table.sort(list, function(a, b)
				return a.x < b.x
			end)

			local idx = list[1] and list[1].idx or nil
			local idx2 = list[2] and list[2].idx or nil
			local idx3 = list[3] and list[3].idx or nil
			local idx4 = list[4] and list[4].idx or nil

			if not list[5] or not list[5].idx then
				local v64
			end

			local forfeitButtonDark2 = ui and ui.pauseOverlay and ui.pauseOverlay.forfeitButtonDark
			local idx5 = list[5] and list[5].idx or nil
			local v65, v66, v67 = (forfeitButtonDark2 and forfeitButtonDark2.enabled and pauseOverlayState and pauseOverlayState.forfeitShown and true or false) and idx5 or nil, idx3, idx4
			local v68 = math.floor((pauseOverlayState.y or 0) + 0.5)
			local motion = buttonRopes.motion

			pauseOverlayState.buttonRopeDrop = pauseOverlayState.buttonRopeDrop or {}

			local v69 = false

			if playButtonDark and playButtonDark.enabled and playButtonDarkData and idx then
				local positions = buttonRopes.positions[idx]
				local scale2 = playButtonDark.scale or 1
				local v70 = math.floor((positions.x or 0) + offsetX + (playButtonDark.offsetX or 0) + 0.5)
				local v71 = math.floor((positions.y or 0) + offsetY2 + v68 + (playButtonDark.offsetY or 0) + 0.5)
				local width = playButtonDarkData:getWidth()
				local v72 = v70

				if playButtonDark.alignCenterX then
					v72 = math.floor(v70 - width * scale2 * 0.5 + 0.5)
				end

				v69 = require("src.ui.widgets").rope_button.hit(playButtonDarkData, playButtonDarkData, v61, v62, v72, v71, scale2, playButtonDark.hoverDropPx, motion)
			end

			pauseOverlayState.playHovered = v69

			if idx then
				local buttonRopeDrop = pauseOverlayState.buttonRopeDrop[idx] or 0
				local hoverDropPx = v69 and math.max(0, math.floor((playButtonDark and playButtonDark.hoverDropPx or 6) + 0.5)) or 0
				local v73 = buttonRopeDrop < hoverDropPx and 18 or 16

				pauseOverlayState.buttonRopeDrop[idx] = buttonRopeDrop + (hoverDropPx - buttonRopeDrop) * math.min(1, v73 * (a1 or 0))
			end

			local v74 = false

			if replayButtonDark and replayButtonDark.enabled and replayButtonDarkData and idx2 then
				local positions2 = buttonRopes.positions[idx2]
				local scale3 = replayButtonDark.scale or 1
				local v75 = math.floor((positions2.x or 0) + offsetX + (replayButtonDark.offsetX or 0) + 0.5)
				local v76 = math.floor((positions2.y or 0) + offsetY2 + v68 + (replayButtonDark.offsetY or 0) + 0.5)
				local width2 = replayButtonDarkData:getWidth()
				local v77 = v75

				if replayButtonDark.alignCenterX then
					v77 = math.floor(v75 - width2 * scale3 * 0.5 + 0.5)
				end

				v74 = require("src.ui.widgets").rope_button.hit(replayButtonDarkData, replayButtonDarkData, v61, v62, v77, v76, scale3, replayButtonDark.hoverDropPx, motion)
			end

			local v78 = (ui and ui._restartConfirm and ui._restartConfirm.active) == true and (ui._restartConfirm.action == "restart" or ui._restartConfirm.action == nil)

			pauseOverlayState.replayHovered = v74 or v78

			if idx2 then
				local buttonRopeDrop2 = pauseOverlayState.buttonRopeDrop[idx2] or 0
				local hoverDropPx2 = ((v74 or v78) and true or false) and math.max(0, math.floor((replayButtonDark and replayButtonDark.hoverDropPx or 6) + 0.5)) or 0
				local v79 = buttonRopeDrop2 < hoverDropPx2 and 18 or 16

				pauseOverlayState.buttonRopeDrop[idx2] = buttonRopeDrop2 + (hoverDropPx2 - buttonRopeDrop2) * math.min(1, v79 * (a1 or 0))
			end

			local v80 = false

			if forfeitButtonDark and forfeitButtonDark.enabled and forfeitButtonDarkData and v65 then
				local positions3 = buttonRopes.positions[v65]
				local scale4 = forfeitButtonDark.scale or 1
				local v81 = math.floor((positions3.x or 0) + offsetX + (forfeitButtonDark.offsetX or 0) + 0.5)
				local v82 = math.floor((positions3.y or 0) + offsetY2 + v68 + (forfeitButtonDark.offsetY or 0) + 0.5)
				local width3 = forfeitButtonDarkData:getWidth()
				local v83 = v81

				if forfeitButtonDark.alignCenterX then
					v83 = math.floor(v81 - width3 * scale4 * 0.5 + 0.5)
				end

				v80 = require("src.ui.widgets").rope_button.hit(forfeitButtonDarkData, forfeitButtonDarkData, v61, v62, v83, v82, scale4, forfeitButtonDark.hoverDropPx, motion)
			end

			local v84 = (ui and ui._restartConfirm and ui._restartConfirm.active) == true and ui._restartConfirm.action == "forfeit"

			pauseOverlayState.forfeitHovered = v80 or v84

			if v65 then
				local buttonRopeDrop3 = pauseOverlayState.buttonRopeDrop[v65] or 0
				local hoverDropPx3 = (v80 or v84) and math.max(0, math.floor((forfeitButtonDark and forfeitButtonDark.hoverDropPx or 6) + 0.5)) or 0
				local v85 = buttonRopeDrop3 < hoverDropPx3 and 18 or 16

				pauseOverlayState.buttonRopeDrop[v65] = buttonRopeDrop3 + (hoverDropPx3 - buttonRopeDrop3) * math.min(1, v85 * (a1 or 0))
			end

			local v86 = false

			if optionButtonDark and optionButtonDark.enabled and optionButtonDarkData and v66 then
				local positions4 = buttonRopes.positions[v66]
				local scale5 = optionButtonDark.scale or 1
				local v87 = math.floor((positions4.x or 0) + offsetX + (optionButtonDark.offsetX or 0) + 0.5)
				local v88 = math.floor((positions4.y or 0) + offsetY2 + v68 + (optionButtonDark.offsetY or 0) + 0.5)
				local width4 = optionButtonDarkData:getWidth()
				local v89 = v87

				if optionButtonDark.alignCenterX then
					v89 = math.floor(v87 - width4 * scale5 * 0.5 + 0.5)
				end

				v86 = require("src.ui.widgets").rope_button.hit(optionButtonDarkData, optionButtonDarkData, v61, v62, v89, v88, scale5, optionButtonDark.hoverDropPx, motion)
			end

			pauseOverlayState.optionHovered = v86 or pauseOverlayState and pauseOverlayState.settingsMode == true

			if v66 then
				local buttonRopeDrop4 = pauseOverlayState.buttonRopeDrop[v66] or 0
				local hoverDropPx4 = ((v86 or pauseOverlayState and pauseOverlayState.settingsMode == true) and true or false) and math.max(0, math.floor((optionButtonDark and optionButtonDark.hoverDropPx or 6) + 0.5)) or 0
				local v90 = buttonRopeDrop4 < hoverDropPx4 and 18 or 16

				pauseOverlayState.buttonRopeDrop[v66] = buttonRopeDrop4 + (hoverDropPx4 - buttonRopeDrop4) * math.min(1, v90 * (a1 or 0))
			end

			local v91 = false

			if toMainMenuButtonDark and toMainMenuButtonDark.enabled and toMainMenuButtonDarkData and v67 then
				local positions5 = buttonRopes.positions[v67]
				local scale6 = toMainMenuButtonDark.scale or 1
				local v92 = math.floor((positions5.x or 0) + offsetX + (toMainMenuButtonDark.offsetX or 0) + 0.5)
				local v93 = math.floor((positions5.y or 0) + offsetY2 + v68 + (toMainMenuButtonDark.offsetY or 0) + 0.5)
				local width5 = toMainMenuButtonDarkData:getWidth()
				local v94 = v92

				if toMainMenuButtonDark.alignCenterX then
					v94 = math.floor(v92 - width5 * scale6 * 0.5 + 0.5)
				end

				v91 = require("src.ui.widgets").rope_button.hit(toMainMenuButtonDarkData, toMainMenuButtonDarkData, v61, v62, v94, v93, scale6, toMainMenuButtonDark.hoverDropPx, motion)
			end

			local v95 = (ui and ui._restartConfirm and ui._restartConfirm.active) == true and (ui._restartConfirm.action == "mainmenu" or ui._restartConfirm.action == "mainmenu_locked")

			pauseOverlayState.toMainHovered = v91 or v95

			if v67 then
				local buttonRopeDrop5 = pauseOverlayState.buttonRopeDrop[v67] or 0
				local hoverDropPx5 = (v91 or v95) and math.max(0, math.floor((toMainMenuButtonDark and toMainMenuButtonDark.hoverDropPx or 6) + 0.5)) or 0
				local v96 = buttonRopeDrop5 < hoverDropPx5 and 18 or 16

				pauseOverlayState.buttonRopeDrop[v67] = buttonRopeDrop5 + (hoverDropPx5 - buttonRopeDrop5) * math.min(1, v96 * (a1 or 0))
			end

			if pauseOverlayState.playHovered and not playHovered or pauseOverlayState.replayHovered and not replayHovered or pauseOverlayState.forfeitHovered and not forfeitHovered or pauseOverlayState.optionHovered and not optionHovered or pauseOverlayState.toMainHovered and not toMainHovered then
				playButtonHoverSound()
			end

			for k2, v3 in pairs(pauseOverlayState.buttonRopeDrop) do
				if (not idx or k2 ~= idx) and (not idx2 or k2 ~= idx2) and (not v65 or k2 ~= v65) and (not v66 or k2 ~= v66) and (not v67 or k2 ~= v67) then
					local v97 = v3 + (0 - v3) * math.min(1, 16 * (a1 or 0))

					if math.abs(v97) < 0.01 then
						v97 = 0
					end

					pauseOverlayState.buttonRopeDrop[k2] = v97
				end
			end
		end

		local restartConfirm = ui and ui._restartConfirm

		if restartConfirm and restartConfirm.active then
			local restartConfirm2 = ui and ui.restartConfirm or {}
			local spring = restartConfirm2.spring or {}
			local v98 = spring.k or 90
			local damping2 = spring.damping or 12
			local maxVel2 = spring.maxVel or 2000
			local v99 = restartConfirm.y or ui.virtual.H
			local v100 = restartConfirm.v or 0
			local targetY = restartConfirm.targetY or 0
			local v101 = v100 + ((targetY - v99) * v98 - damping2 * v100) * (a1 or 0)

			if maxVel2 < v101 then
				v101 = maxVel2
			elseif v101 < -maxVel2 then
				v101 = -maxVel2
			end

			local v102 = v99 + v101 * (a1 or 0)

			if restartConfirm.leaving and v102 >= (ui and ui.virtual and ui.virtual.H or 720) - 1 then
				restartConfirm.active = false
			end

			if math.abs(v101) < 0.02 and math.abs(targetY - v102) < 0.5 then
				v102, v101 = targetY, 0

				if restartConfirm.leaving then
					restartConfirm.active = false
				end
			end

			restartConfirm.y, restartConfirm.v = v102, v101

			local hoverUnderline = restartConfirm2.hoverUnderline

			if hoverUnderline and hoverUnderline.enabled ~= false and not restartConfirm.leaving then
				restartConfirm.ulYesProg = restartConfirm.ulYesProg or 0
				restartConfirm.ulNoProg = restartConfirm.ulNoProg or 0

				local mouseX7, mouseY7 = love.mouse.getPosition()
				local v103 = (mouseX7 - screenOffsetX) / screenScale
				local v104 = (mouseY7 - screenOffsetY) / screenScale

				local function fn122(rect)
					return rect and v103 >= rect.x and v103 <= rect.x + rect.w and v104 >= rect.y and v104 <= rect.y + rect.h
				end

				local v105 = fn122(restartConfirm.rectYes)
				local v106 = fn122(restartConfirm.rectNo)
				local drawDurSec = math.max(hoverUnderline.drawDurSec or 0.15, 0.001)
				local retractDurSec = math.max(hoverUnderline.retractDurSec or 0.1, 0.001)
				local v107 = (a1 or 0) / drawDurSec
				local v108 = (a1 or 0) / retractDurSec

				if v105 then
					restartConfirm.ulYesProg = restartConfirm.ulYesProg + v107
				else
					restartConfirm.ulYesProg = restartConfirm.ulYesProg - v108
				end

				if v106 then
					restartConfirm.ulNoProg = restartConfirm.ulNoProg + v107
				else
					restartConfirm.ulNoProg = restartConfirm.ulNoProg - v108
				end

				if restartConfirm.ulYesProg < 0 then
					restartConfirm.ulYesProg = 0
				elseif restartConfirm.ulYesProg > 1 then
					restartConfirm.ulYesProg = 1
				end

				if restartConfirm.ulNoProg < 0 then
					restartConfirm.ulNoProg = 0
				elseif restartConfirm.ulNoProg > 1 then
					restartConfirm.ulNoProg = 1
				end
			end
		end

		return
	end

	require("src.game.run_report").frame(v1)
	require("src.game.achievements").frame(v1)

	local active2 = ui and ui._coreSelect and ui._coreSelect.active

	if active2 then
		if not slot or not slot.spin or not slot.spin.active then
			stopRollingSound()
		else
			local coreSelect = ui._coreSelect

			coreSelect.active = false
			ui._coreSelect = nil

			if coreSelect.fromCountdown == true and scrollIntroAnim then
				scrollIntroAnim.countdownModalPending = true
				scrollIntroAnim.countdownModalTriggered = false
			end

			active2 = false
		end
	end

	if active2 then
		local mouseX8, mouseY8 = love.mouse.getPosition()
		local v109 = (mouseX8 - screenOffsetX) / screenScale
		local v110 = (mouseY8 - screenOffsetY) / screenScale

		if tooltip then
			tooltip.mouseX, tooltip.mouseY = v109, v110
			tooltip.candidate = nil
			tooltip.target = nil
			tooltip.fade = 0
			tooltip.state = "IDLE"
		end

		return
	end

	if canOpenCoreSelectionCountdownModal() then
		fn34({
			fromCountdown = true
		})
	end

	if not battlefield or not battlefield.gameOver then
		s37 = (s37 or 0) + (a1 or 0)

		if ui then
			ui.sessionPlayTimeSec = s37
		end
	end

	local slotBlink = ui and ui.slotBlink
	local v111 = (slotBlink and slotBlink.enabled) ~= false
	local v112 = 5 + (Upgrade.getMaxUnitBonus and Upgrade.getMaxUnitBonus() or 0)
	local v113 = 0

	if battlefield then
		v113 = battlefield.getOwnedUnitCount and battlefield:getOwnedUnitCount() or 0
	end

	s22.enabled = v111
	s22.speedHz = slotBlink and slotBlink.speedHz or s22.speedHz or 2.2
	s22.minAlpha = slotBlink and slotBlink.minAlpha or s22.minAlpha or 0.2
	s22.maxAlpha = slotBlink and slotBlink.maxAlpha or s22.maxAlpha or 0.65
	s22.color = slotBlink and slotBlink.color or ui and ui.maxUnit and ui.maxUnit.overColor or {
		1,
		0.4196078431,
		0.368627451,
		1
	}

	local active3 = s22.active

	s22.active = v111 and v112 < v113

	if not s22.active then
		s22.t = 0
	else
		s22.t = (s22.t or 0) + (a1 or 0)

		if not active3 and battlefield and not battlefield.absorbMode and (not Tutorial or not Tutorial.isSlotStep or not Tutorial.isSlotStep()) then
			battlefield.absorbMode = true

			if s31 then
				s31("on")
			end
		end
	end

	local slotBlink2 = ui and ui.slotBlink
	local shake = slotBlink2 and slotBlink2.shake

	if not (require("src.ui.effects").stone_slot_aura.capacityWarning(ui, s22 and s22.active) and shake and shake.enabled ~= false) then
		require("src.ui.effects").stone_slot_aura.clearCapacityJitter(slotBgJitter)
	else
		slotBgJitter.active = true
		slotBgJitter.persistent = true

		if shake.ampPx then
			slotBgJitter.ampPx = shake.ampPx
		end

		if shake.freq then
			slotBgJitter.freq = shake.freq
		end

		if shake.axis then
			slotBgJitter.axis = shake.axis
		end
	end

	if scrollIntroAnim then
		local countupAnim = scrollIntroAnim.countupAnim

		if countupAnim and countupAnim.current < countupAnim.target then
			countupAnim.tickT = (countupAnim.tickT or 0) + a1

			if countupAnim.tickT >= (countupAnim.tickInterval or 0.055) then
				countupAnim.tickT = countupAnim.tickT - (countupAnim.tickInterval or 0.055)
				countupAnim.current = countupAnim.current + 1
				scrollIntroAnim.spinCountdown = countupAnim.current
				scrollIntroAnim.tickImpactT = love.timer.getTime()

				if countupAnim.current >= countupAnim.target then
					countupAnim.stampT = love.timer.getTime()
				end
			end
		end

		if scrollIntroAnim.slideState == "wait" then
			local v114 = 0

			if slotBgAnim then
				if slotBgAnim.state == "done" then
					v114 = 1
				elseif slotBgAnim.state == "bounce" then
					v114 = 1
				elseif slotBgAnim.state == "drop" then
					v114 = math.min(1, slotBgAnim.t / math.max(0.001, slotBgAnim.dropDur or 0.55))
				end
			end

			if v114 >= 0.5 then
				local scrollIntroAnim2 = ui and ui.scrollIntroAnim

				scrollIntroAnim.slideState = "slide"
				scrollIntroAnim.slideT = 0
				scrollIntroAnim.slideY = scrollIntroAnim2 and scrollIntroAnim2.slideFromY or -50
			end
		elseif scrollIntroAnim.slideState == "slide" then
			scrollIntroAnim.slideT = (scrollIntroAnim.slideT or 0) + (a1 or 0)

			local scrollIntroAnim3 = ui and ui.scrollIntroAnim
			local slideDur = scrollIntroAnim3 and scrollIntroAnim3.slideDur or 0.38
			local slideFromY = scrollIntroAnim3 and scrollIntroAnim3.slideFromY or -50
			local slideT = math.min(1, scrollIntroAnim.slideT / math.max(0.001, slideDur))
			local v115 = 1 - (1 - slideT) * (1 - slideT) * (1 - slideT)

			scrollIntroAnim.slideY = math.floor(slideFromY * (1 - v115) + 0.5)

			if slideT >= 1 then
				scrollIntroAnim.slideState = "done"
				scrollIntroAnim.slideY = 0
				scrollIntroAnim.active = true
				scrollIntroAnim.t = 0
				scrollIntroAnim.frame = 0
				scrollIntroAnim.done = false
			end
		end
	end

	if scrollIntroAnim and scrollIntroAnim.active and not scrollIntroAnim.done then
		scrollIntroAnim.t = scrollIntroAnim.t + (a1 or 0)

		local scrollIntroAnim4 = loadedAssets and loadedAssets.ui and loadedAssets.ui.scrollIntroAnim
		local frameCount = scrollIntroAnim4 and scrollIntroAnim4.frameCount or 1
		local fps = scrollIntroAnim.fps or 8
		local v116 = math.floor(scrollIntroAnim.t * fps)

		if not (frameCount <= v116) then
			scrollIntroAnim.frame = v116
		else
			scrollIntroAnim.frame = frameCount - 1
			scrollIntroAnim.done = true
			scrollIntroAnim.active = false
		end
	end

	if slotBgAnim and slotBgAnim.state ~= "done" then
		slotBgAnim.t = slotBgAnim.t + a1

		if slotBgAnim._dropSfxPending then
			slotBgAnim._dropSfxT = (slotBgAnim._dropSfxT or 0) + a1

			if (slotBgAnim._dropSfxT or 0) >= (slotBgAnim._dropSfxDelay or 0.08) then
				if slotBgAnim._playDropSfx then
					slotBgAnim._playDropSfx()
				end

				slotBgAnim._dropSfxPending = false
				slotBgAnim._dropSfxPlayed = true
			end
		end

		if slotBgAnim.state == "drop" then
			local v117 = math.min(1, slotBgAnim.t / (slotBgAnim.dropDur or 0.55))
			local v118 = 1 - (1 - v117) * (1 - v117) * (1 - v117)

			slotBgAnim.y = -ui.virtual.H * (1 - v118)

			if v117 >= 1 then
				slotBgAnim.state = "bounce"
				slotBgAnim.t = 0
			end
		elseif slotBgAnim.state == "bounce" then
			local v119 = math.min(1, slotBgAnim.t / (slotBgAnim.bounceDur or 0.18))
			local v120 = 1 - (1 - v119) * (1 - v119)
			local settleY = slotBgAnim.settleY or -6

			slotBgAnim.y = 0 + (settleY - 0) * v120

			if v119 >= 1 then
				slotBgAnim.state = "done"
				slotBgAnim.t = 0
			end
		end
	end

	if coreBgAnim then
		if coreBgAnim.state == "wait" then
			if slotBgAnim then
				local startPhase = ui and ui.coreBackground and ui.coreBackground.startPhase or "done"
				local startU = ui and ui.coreBackground and ui.coreBackground.startU or 0
				local v121 = false

				if startPhase == "bounce" and slotBgAnim.state == "bounce" then
					local bounceDur = slotBgAnim.bounceDur or 0.24

					v121 = startU <= (bounceDur > 0 and math.min(1, (slotBgAnim.t or 0) / bounceDur) or 1)
				elseif startPhase == "drop" and slotBgAnim.state == "drop" then
					local dropDur = slotBgAnim.dropDur or 0.85

					v121 = startU <= (dropDur > 0 and math.min(1, (slotBgAnim.t or 0) / dropDur) or 1)
				elseif startPhase == "done" then
					v121 = slotBgAnim.state == "done"
				else
					v121 = slotBgAnim.state == "done"
				end

				if v121 then
					coreBgAnim.state = "rise"
					coreBgAnim.t = 0
					coreBgAnim.y = ui.virtual.H
				end
			end
		elseif coreBgAnim.state == "rise" then
			coreBgAnim.t = (coreBgAnim.t or 0) + (a1 or 0)

			local riseDur = math.min(1, (coreBgAnim.t or 0) / math.max(0.001, coreBgAnim.riseDur or 0.45))
			local v122 = 1 - (1 - riseDur) * (1 - riseDur) * (1 - riseDur)

			coreBgAnim.y = ui.virtual.H * (1 - v122)

			if riseDur >= 1 then
				coreBgAnim.state = "done"
				coreBgAnim.t = 0
				coreBgAnim.y = 0
			end
		end
	end

	if coreNumAnim then
		if coreNumAnim.state == "wait" then
			local startAfter = coreNumAnim.startAfter or "rise"
			local v123 = false

			if startAfter == "rise" then
				v123 = coreBgAnim and coreBgAnim.state == "rise"
			elseif startAfter == "done" then
				v123 = coreBgAnim and coreBgAnim.state == "done"
			else
				v123 = coreBgAnim and coreBgAnim.state ~= "wait"
			end

			if v123 then
				coreNumAnim.t = (coreNumAnim.t or 0) + (a1 or 0)

				if (coreNumAnim.t or 0) >= (coreNumAnim.startDelay or 0) then
					coreNumAnim.state = "slide"
					coreNumAnim.t = 0
					coreNumAnim.x = coreNumAnim.fromX or -ui.virtual.W
				end
			end
		elseif coreNumAnim.state == "slide" then
			coreNumAnim.t = (coreNumAnim.t or 0) + (a1 or 0)

			local slideDur2 = math.max(0.001, coreNumAnim.slideDur or 0.45)
			local v124 = math.min(1, (coreNumAnim.t or 0) / slideDur2)
			local v125 = 1 - (1 - v124) * (1 - v124) * (1 - v124)
			local fromX = coreNumAnim.fromX or -ui.virtual.W

			coreNumAnim.x = math.floor(fromX + (0 - fromX) * v125 + 0.5)

			if v124 >= 1 then
				coreNumAnim.state = "done"
				coreNumAnim.t = 0
				coreNumAnim.x = 0
			end
		end
	end

	local itemPanelDrop = ui and ui._itemPanelDrop

	if itemPanelDrop then
		local list2 = {}

		for k3, v4 in pairs(itemPanelDrop) do
			if v4 then
				local dur = math.max(0.001, v4.dur or 0.35)

				if dur > (v4.t or 0) then
					v4.t = (v4.t or 0) + (a1 or 0)

					if dur < v4.t then
						v4.t = dur
					end
				end

				if dur <= (v4.t or 0) then
					if v4.consumeOnDone then
						list2[#list2 + 1] = k3
					end

					itemPanelDrop[k3] = nil
				end
			end
		end

		if #list2 > 0 and ui and ui._itemPurchased then
			local itemPurchased = ui._itemPurchased
			local itemPurchasedKeys = ui._itemPurchasedKeys

			for i2, item in ipairs(list2) do
				local v126

				if itemPurchasedKeys then
					for i3, itemPurchasedKey in ipairs(itemPurchasedKeys) do
						if itemPurchasedKey == item then
							v126 = i3

							break
						end
					end
				end

				if not v126 and type(item) == "table" then
					for i4, item2 in ipairs(itemPurchased) do
						if item2 == item then
							v126 = i4

							break
						end
					end
				end

				if v126 then
					local v127 = itemPurchased[v126]

					table.remove(itemPurchased, v126)

					if itemPurchasedKeys then
						table.remove(itemPurchasedKeys, v126)
					end

					if ui._itemHoverDef == v127 then
						ui._itemHoverDef = nil
					end

					if ui._itemHoverDefLast == v127 then
						ui._itemHoverDefLast = nil
					end

					local itemPanelCooldown = ui._itemPanelCooldown

					if itemPanelCooldown then
						itemPanelCooldown[item] = nil
						itemPanelCooldown[v127] = nil
					end

					local itemPanelClickPop = ui._itemPanelClickPop

					if itemPanelClickPop then
						itemPanelClickPop[item] = nil
						itemPanelClickPop[v127] = nil
					end

					local itemPanelHover = ui._itemPanelHover

					if itemPanelHover then
						itemPanelHover[item] = nil
						itemPanelHover[v127] = nil
					end

					local itemPanelShapeRipple = ui._itemPanelShapeRipple

					if itemPanelShapeRipple then
						itemPanelShapeRipple[item] = nil
					end
				end
			end
		end
	end

	local itemPanelCooldown2 = ui and ui._itemPanelCooldown

	if itemPanelCooldown2 and battlefield and battlefield.mode == "battle" then
		for k4, v5 in pairs(itemPanelCooldown2) do
			if v5 and not v5.done then
				v5.t = (v5.t or 0) + (a1 or 0)

				if v5.t >= (v5.dur or 0) then
					v5.t = v5.dur or v5.t
					v5.done = true
				end
			end
		end
	end

	local itemPanelClickPop2 = ui and ui._itemPanelClickPop

	if itemPanelClickPop2 then
		for k5, v6 in pairs(itemPanelClickPop2) do
			if v6 and v6.phase and v6.phase ~= "done" then
				v6.t = (v6.t or 0) + (a1 or 0)

				local v128 = (ui and ui.itemInventory and ui.itemInventory.panel or {}).clickPop or {}
				local upDurSec = math.max(0.001, v6.upDurSec or v128.upDurSec or 0.08)
				local downDurSec = math.max(0.001, v6.downDurSec or v128.downDurSec or 0.12)
				local upPx = v6.upPx or v128.upPx or 14

				if v6.phase == "press" then
					local pressDurSec = math.max(0.001, v6.pressDurSec or 0.1)
					local v129 = math.min(1, (v6.t or 0) / pressDurSec)
					local v130 = v129 * v129 * (3 - 2 * v129)

					v6.offsetY = (v6.pressPx or 5) * v130

					if v129 >= 1 then
						v6.phase = "rebound"
						v6.t = 0
					end
				elseif v6.phase == "rebound" then
					local reboundDurSec = math.max(0.001, v6.reboundDurSec or 0.12)
					local v131 = math.min(1, (v6.t or 0) / reboundDurSec)
					local v132 = 1 - (1 - v131) * (1 - v131) * (1 - v131)
					local pressPx = v6.pressPx or 5

					v6.offsetY = pressPx + (-(v6.reboundPx or 4) - pressPx) * v132

					if v131 >= 1 then
						v6.phase = "settle"
						v6.t = 0
					end
				elseif v6.phase == "settle" then
					local settleDurSec = math.max(0.001, v6.settleDurSec or 0.18)
					local v133 = math.min(1, (v6.t or 0) / settleDurSec)
					local v134 = 1 - (1 - v133) * (1 - v133) * (1 - v133)

					v6.offsetY = -(v6.reboundPx or 4) * (1 - v134)

					if v133 >= 1 then
						v6.phase = "done"
						v6.t = 0
						v6.offsetY = 0
					end
				elseif v6.phase == "wait" then
					local waitSec = math.max(0, v6.waitSec or 0.08)

					v6.offsetY = 0

					if waitSec <= (v6.t or 0) then
						v6.phase = "up"
						v6.t = 0
					end
				elseif v6.phase == "up" then
					local v135 = math.min(1, (v6.t or 0) / upDurSec)
					local v136 = 1 - (1 - v135) * (1 - v135) * (1 - v135)

					v6.offsetY = -upPx * v136

					if v135 >= 1 then
						v6.phase = "down"
						v6.t = 0
					end
				elseif v6.phase == "down" then
					local v137 = math.min(1, (v6.t or 0) / downDurSec)
					local v138 = 1 - (1 - v137) * (1 - v137) * (1 - v137)

					v6.offsetY = -upPx * (1 - v138)

					if v137 >= 1 then
						v6.phase = "done"
						v6.t = 0
						v6.offsetY = 0
					end
				end
			end
		end
	end

	local itemPanelRipple = ui and ui._itemPanelRipple

	if itemPanelRipple then
		for k6, v7 in pairs(itemPanelRipple) do
			if v7 and not v7.done then
				v7.t = (v7.t or 0) + (a1 or 0)

				if v7.t >= (v7.dur or 0.6) then
					v7.t = v7.dur or v7.t
					v7.done = true
				end
			end
		end
	end

	local itemPanelShapeRipple2 = ui and ui._itemPanelShapeRipple

	if itemPanelShapeRipple2 then
		for k7, v8 in pairs(itemPanelShapeRipple2) do
			if v8 then
				v8.t = (v8.t or 0) + (a1 or 0)
			end
		end
	end

	if battlefield and battlefield._requestAbsorbOffAnim then
		s31("off")

		battlefield._requestAbsorbOffAnim = nil

		if ui and ui.tooltip then
			local tooltip2 = ui.tooltip

			tooltip2._predActive = false
			tooltip2._predSrcSym = nil
			tooltip2._predTarget = nil
			tooltip2._predTargetSym = nil
			tooltip2.state = "IDLE"
			tooltip2.target = nil
			tooltip2.fade = 0
		end
	end

	if ui and ui.slot then
		local reelsStopped = slot and slot.spin and slot.spin.active and not slot.spin.reelsStopped and 1 or 0
		local v139 = 6

		spinShake.amp = spinShake.amp + (reelsStopped - spinShake.amp) * math.min(1, v139 * (a1 or 0))
		spinShake.t = (spinShake.t or 0) + (a1 or 0)

		local spinShake2 = ui.slot and ui.slot.spinShake or {}
		local ampPx = spinShake2.ampPx or 2
		local scale7 = math.max(1, math.floor(ampPx * ui.scale + 0.2))
		local amp = math.floor(scale7 * spinShake.amp + 0.5)
		local v140 = 0
		local v141 = 0

		if amp > 0 and require("src.ui.screen").shake.enabled() then
			local v142 = spinShake.t
			local mixA = spinShake2.mixA or 0.7
			local freqA = spinShake2.freqA or 2.1
			local freqB = spinShake2.freqB or 3
			local phaseB = spinShake2.phaseB or 0.8
			local v143 = mixA * math.sin(2 * math.pi * freqA * v142) + (1 - mixA) * math.sin(2 * math.pi * freqB * v142 + phaseB)

			v141 = math.floor(amp * v143 + 0.5)
		end

		local v144 = 0

		if spinPressShake and spinPressShake.active then
			spinPressShake.t = (spinPressShake.t or 0) + (a1 or 0)

			local dur2 = math.max(0, math.min(1, (spinPressShake.t or 0) / math.max(0.001, spinPressShake.dur or 0.18)))
			local v145 = (1 - dur2) * (1 - dur2)
			local v146 = (spinPressShake.ampPx or 3) * v145
			local freq = spinPressShake.freq or 8
			local sinA = math.sin(2 * math.pi * freq * (spinPressShake.t or 0))
			local v147 = v146 * 0.5
			local v148 = math.floor(v146 * sinA - v147 + 0.5)

			if not require("src.ui.screen").shake.enabled() then
				v148 = 0
			end

			spinPressShake.y = v148

			if (spinPressShake.t or 0) >= (spinPressShake.dur or 0.18) then
				spinPressShake.active = false
				spinPressShake.t = 0
				spinPressShake.y = 0
			end
		else
			spinPressShake.y = 0
		end

		local v149 = 0

		if spinGoldDenyFX and spinGoldDenyFX.active then
			spinGoldDenyFX.t = (spinGoldDenyFX.t or 0) + (a1 or 0)

			local dur3 = math.max(0.001, spinGoldDenyFX.dur or 0.34)
			local v150 = math.max(0, math.min(1, spinGoldDenyFX.t / dur3))
			local v151 = (1 - v150) * (1 - v150)
			local sinA2 = math.sin(2 * math.pi * (spinGoldDenyFX.freq or 19) * spinGoldDenyFX.t)

			v149 = math.floor((spinGoldDenyFX.ampPx or 3) * v151 * sinA2 + 0.5)
			spinGoldDenyFX.x = v149

			if dur3 <= spinGoldDenyFX.t then
				spinGoldDenyFX.active = false
				spinGoldDenyFX.t = 0
				spinGoldDenyFX.x = 0
				v149 = 0
			end
		elseif spinGoldDenyFX then
			spinGoldDenyFX.x = 0
		end

		spinShake.x, spinShake.y = v149, v141

		if slotSway then
			slotSway.x = 0
		end

		ui.slot.bgAnimX = 0
		ui.slot.bgAnimY = math.floor((slotBgAnim and slotBgAnim.y or 0) + v141 + 0.5)

		if s24 then
			if s24.state == "wait" then
				if slotBgAnim and slotBgAnim.state == "done" then
					s24.dropDur = slotBgAnim.dropDur or s24.dropDur
					s24.bounceDur = slotBgAnim.bounceDur or s24.bounceDur
					s24.settleY = slotBgAnim.settleY or s24.settleY
					s24.state = "drop"
					s24.t = 0
					s24.y = -ui.virtual.H
				end
			elseif s24.state == "drop" then
				s24.t = s24.t + (a1 or 0)

				local v152 = math.min(1, s24.t / (s24.dropDur or 0.85))
				local v153 = 1 - (1 - v152) * (1 - v152) * (1 - v152)

				s24.y = -ui.virtual.H * (1 - v153)

				if v152 >= 1 then
					s24.state = "bounce"
					s24.t = 0
				end
			elseif s24.state == "bounce" then
				s24.t = s24.t + (a1 or 0)

				local v154 = math.min(1, s24.t / (s24.bounceDur or 0.18))
				local v155 = 1 - (1 - v154) * (1 - v154)
				local settleY2 = s24.settleY or 0

				s24.y = 0 + (settleY2 - 0) * v155

				if v154 >= 1 then
					s24.state = "done"
					s24.t = 0
				end
			end

			if s24.state == "done" then
				s27 = (s27 or 0) + (a1 or 0)
			end

			local v156 = 0
			local heartIdle = ui and ui.heartIdle or {
				freq = 0.6,
				ampPx = 2
			}

			if s24.state == "done" then
				local ampPx2 = math.max(0, heartIdle.ampPx or 2)
				local freq2 = heartIdle.freq or 0.6

				if ampPx2 > 0 and freq2 > 0 then
					v156 = math.sin(2 * math.pi * freq2 * (s27 or 0)) * ampPx2
				end
			end

			ui.slot.heartAnimY = (s24.y or 0) + v156
		end
	end

	__slotReelsUpdated = true

	slot:update(a1)

	if slot and slot.spin and (not slot.spin.active or slot.spin.reelsStopped) then
		stopRollingSound()
	end

	require("src.game.stone").update()

	local stoneActivated = ui and ui._stoneActivated

	if stoneActivated and stoneActivated.active then
		stoneActivated.t = (stoneActivated.t or 0) + (a1 or 0)

		local pauseOverlayState2 = ui and ui.pauseOverlayState
		local pauseOverlay2 = ui and ui.pauseOverlay or {}
		local hiddenY = pauseOverlay2 and pauseOverlay2.hiddenY or -(ui and ui.virtual and ui.virtual.H or 128)
		local visibleY2 = pauseOverlay2 and pauseOverlay2.visibleY or 0
		local v157 = pauseOverlayState2 and pauseOverlayState2.y or hiddenY
		local snapEps2 = pauseOverlay2 and pauseOverlay2.snapEps or 0.5
		local v158 = pauseOverlayState2 and pauseOverlayState2.active and snapEps2 >= math.abs((v157 or 0) - (visibleY2 or 0))

		stoneActivated._pauseReleaseDur = stoneActivated._pauseReleaseDur or 0.45

		if v158 then
			stoneActivated._pauseReleaseT = math.min(stoneActivated._pauseReleaseDur, (stoneActivated._pauseReleaseT or 0) + (a1 or 0))
		else
			stoneActivated._pauseReleaseT = 0
		end

		if stoneActivated.phase == "fadein" then
			if stoneActivated.t >= (stoneActivated.fadeInDur or 0.5) then
				stoneActivated.phase = "active"
				stoneActivated.t = 0
			end
		elseif stoneActivated.phase == "active" then
			if slot and slot.spin and slot.spin.active then
				stoneActivated.phase = "spinning"
			end
		elseif stoneActivated.phase == "spinning" then
			-- block empty
		elseif stoneActivated.phase == "fadeout" and stoneActivated.t >= (stoneActivated.fadeOutDur or 0.4) then
			if stoneActivated._origProbs then
				local Constants2 = require("src.data.constants")

				if Constants2 and Constants2.unitGrades and Constants2.unitGrades.probabilities then
					for k8, v9 in pairs(stoneActivated._origProbs) do
						Constants2.unitGrades.probabilities[k8] = v9
					end
				end
			end

			local panelKey = stoneActivated.panelKey
			local def = stoneActivated.def
			local panelConfig = stoneActivated.panelConfig or {}

			if panelKey and def then
				local okItem, Item = pcall(require, "src.game.item")

				if okItem and Item and type(Item.activate) == "function" then
					Item.activate(def, battlefield, ui)
				end

				ui._itemPanelDrop = ui._itemPanelDrop or {}

				local v159 = panelConfig.dropStartOffsetPx ~= nil and panelConfig.dropStartOffsetPx or -(panelConfig.dropOffsetPx or 16)
				local v160 = panelConfig.dropEndOffsetPx ~= nil and panelConfig.dropEndOffsetPx or 0

				ui._itemPanelDrop[panelKey] = {
					consumeOnDone = true,
					t = 0,
					dur = panelConfig.dropDur or 0.35,
					start = v160,
					finish = v159
				}
			end

			ui._stoneActivated = nil

			stopStoneSlotModSound()
		end
	end

	local active4 = slot and slot.spin and slot.spin.active
	local active5 = slot and slot.result and slot.result.winSeq and slot.result.winSeq.active

	if not active4 and not active5 then
		fn51()
	end

	if pendingBattle and pendingBattle.deferStart and __slotCanStartBattleNow() then
		local v161 = fn76()
		local right = v161 and v161.right or {
			y = 0,
			x = 0,
			w = ui.virtual.W,
			h = ui.virtual.H
		}

		if fn23(right) then
			if ui then
				ui._coreSelectOffersCache = nil
			end

			phase = "battle"

			if waveTimer then
				waveTimer.t = 0
				waveTimer.state = "countdown"
				waveTimer.fadeT = 0
				waveTimer.appearT = 0
				waveTimer.manualStart = false
			end
		end
	end

	fn57(a1)
	__slotRunCheckpointTick()

	local result = slot and slot.result
	local winSeq = result and result.winSeq

	if winSeq and winSeq.active and winSeq.steps and #winSeq.steps > 0 then
		if winSeq.i <= 0 then
			winSeq.i = 1
			winSeq.t = 0
			winSeq.spawnedForStep = false
		end

		local v162 = winSeq.steps[winSeq.i]

		if v162 then
			result.visibleWinningLines = {
				v162.lineId
			}

			if not result.highlightActive or result.ht == 0 then
				result.highlightActive = true
				result.ht = 0
				result.hd = math.max(0.1, winSeq.dur or 0.55)

				if winSeq.steps then
					local list3 = {}

					for i5, step in ipairs(winSeq.steps) do
						if step and step.lineId and step.lineId <= 5 then
							table.insert(list3, i5)
						end
					end

					table.sort(list3)

					if slot and slot.sequenceJackpot and slot:sequenceJackpot(winSeq) and #list3 >= 1 and winSeq.i == list3[#list3] then
						local jackpotBannerState = ui.jackpotBannerState or {}

						ui.jackpotBannerState = jackpotBannerState

						if not jackpotBannerState.active and not winSeq.jackpotAwarded then
							winSeq.jackpotAwarded = true
							jackpotBannerState.active = true
							jackpotBannerState.t = 0
							jungsu = (jungsu or 0) + 2
							ui.jungsuBalanceTarget = jungsu

							if Quest and Quest.onEssenceChange then
								Quest.onEssenceChange(jungsu)
							end

							addJungsuPopup(2)

							local monster = ui.monster

							if monster and monster.eyesShine and monster.eyesShine.enabled ~= false then
								if not s29.active then
									s29.active = true
									s29.t = 0
									s29.pulseT = 0
								end

								s29.sustainUntilBannerEnd = true
								s29.seenBanner = false
							end
						end
					end
				end
			end

			if not winSeq.spawnedForStep and battlefield and v162.sym and (not winSeq.spawnDelay or (winSeq.t or 0) >= winSeq.spawnDelay) then
				local v163 = false

				if winSeq.steps then
					local list4 = {}

					for i6, step2 in ipairs(winSeq.steps) do
						if step2 and step2.lineId and step2.lineId <= 5 then
							table.insert(list4, i6)
						end
					end

					table.sort(list4)

					if slot and slot.sequenceJackpot and slot:sequenceJackpot(winSeq) and winSeq.i == #winSeq.steps then
						v163 = true
					end
				end

				local v164 = 0

				if battlefield.spawnAnnouncements and #battlefield.spawnAnnouncements > 0 then
					v164 = #battlefield.spawnAnnouncements
				end

				local baseCount = math.max(1, math.floor(tonumber(v162.baseCount) or 1))
				local sandboxNextWinGrade = not s10 and (not slot or not slot.result or not slot.result.stonePack) and slot and slot.sandboxNextWinGrade or nil
				local v165 = sandboxNextWinGrade and sandboxNextWinGrade ~= "prism"

				local function fn123(a2)
					if not sandboxNextWinGrade then
						return a2
					end

					a2 = a2 or {}
					a2.grade = sandboxNextWinGrade

					local v305

					if battlefield and battlefield.getSandboxGradeProbabilities then
						local gradeProbabilities = battlefield:getSandboxGradeProbabilities()

						v305 = gradeProbabilities and gradeProbabilities[sandboxNextWinGrade]
					end

					a2.gradeChance = tonumber(v305) or nil
					a2.sandboxForcedGrade = true

					if sandboxNextWinGrade == "prism" then
						a2.specialJackpot5th = true
					end

					return a2
				end

				local v166 = 1

				if slot and slot._coreSpinMods and tonumber(slot._coreSpinMods.rewardMul or 1) and (slot._coreSpinMods.rewardMul or 1) > 1 then
					v166 = math.max(1, math.floor(slot._coreSpinMods.rewardMul))
				end

				local v167 = baseCount * v166
				local allyStatMul = slot and slot._coreSpinMods and tonumber(slot._coreSpinMods.allyStatMul or 1) or 1
				local v168

				if allyStatMul and allyStatMul > 1 then
					v168 = {
						statBuffMul = allyStatMul
					}
				end

				local v169 = fn123(v168)

				if v163 and not v165 then
					if not v169 then
						v169 = {
							specialJackpot5th = true
						}
					else
						v169.specialJackpot5th = true
					end
				end

				local v170
				local tutorialSpin = slot and slot._tutorialSpin or nil
				local v171 = (tutorialSpin == "warrior" or tutorialSpin == "nudge_setup") and "W" or (tutorialSpin == "mage_spear" or tutorialSpin == "post_core_spears") and "S" or "A"
				local v172 = (tutorialSpin == "mage_spear" or tutorialSpin == "post_core_spears") and v162.sym == "S" or v162.sym == v171

				if tutorialSpin and v172 and battlefield.rosterSymbols then
					v170 = #battlefield.rosterSymbols + 1
				end

				spawnWinningLineUnits(slot.result, v162.lineId, v162.sym, v167, v169)

				local okCores, Cores = pcall(require, "src.game.cores")

				if okCores and Cores and Cores.getActive then
					local v173 = Cores.getRuntimeActive and Cores.getRuntimeActive(fn25()) or {}
					local v174 = false

					for i7, item3 in ipairs(v173 or {}) do
						if item3 and item3.key == "EchoMirror" then
							v174 = true

							break
						end
					end

					if v174 then
						local count = 0

						for i8 = 1, math.max(0, tonumber(v167 or 0) or 0) do
							if love.math.random() < 0.1 then
								count = count + 1
							end
						end

						if count > 0 then
							local v175
							local allyStatMul2 = slot and slot._coreSpinMods and tonumber(slot._coreSpinMods.allyStatMul or 1) or 1

							if allyStatMul2 and allyStatMul2 > 1 then
								v175 = {
									statBuffMul = allyStatMul2
								}
							end

							local v176 = fn123(v175)

							if v163 and not v165 then
								v176 = v176 or {}
								v176.specialJackpot5th = true
							end

							fn38(v162.sym, count, v176)

							local now = love.timer.getTime()

							for i9, item4 in ipairs(v173 or {}) do
								if item4 and item4.key == "EchoMirror" then
									item4._uiTrigger = true
									item4._uiPulseT0 = now
									item4._uiPulseDur = 0.6
								end
							end
						end
					end
				end

				local result2 = slot and slot.result
				local list5 = {}

				if result2 and type(result2._coreExtraSpawns) == "table" then
					for i10, coreExtraSpawn in ipairs(result2._coreExtraSpawns) do
						if coreExtraSpawn and coreExtraSpawn.consumed ~= true and coreExtraSpawn.sym == v162.sym and (not coreExtraSpawn.lineId or coreExtraSpawn.lineId == v162.lineId) then
							table.insert(list5, coreExtraSpawn)
						end
					end
				elseif result2 and result2._coreExtraSpawnPending and not result2._coreExtraSpawnConsumed and result2._coreExtraSpawnSym == v162.sym then
					table.insert(list5, {
						count = 1,
						legacy = true,
						sym = result2._coreExtraSpawnSym,
						noAbsorbEssence = result2._coreExtraSpawnNoAbsorbEssence == true
					})
				end

				if #list5 > 0 then
					local okCores2, Cores2 = pcall(require, "src.game.cores")
					local v177 = okCores2 and Cores2 and Cores2.getRuntimeActive and Cores2.getRuntimeActive(fn25()) or {}
					local v178 = false

					for i11, item5 in ipairs(v177 or {}) do
						if item5 and item5.key == "EchoMirror" then
							v178 = true

							break
						end
					end

					local v179 = {}
					local v180 = false

					local function fn124(a2, a3)
						if a3 and a3.forceGrade then
							return {
								needsClassSelect = false,
								rankOverride = 1,
								gradeChance = 1,
								grade = a3.forceGrade,
								noAbsorbEssence = a2 == true
							}
						end

						local v305
						local allyStatMul5 = slot and slot._coreSpinMods and tonumber(slot._coreSpinMods.allyStatMul or 1) or 1

						if allyStatMul5 and allyStatMul5 > 1 then
							v305 = {
								statBuffMul = allyStatMul5
							}
						end

						if a3 and a3.ordinaryGradeRoll == true then
							v305 = v305 or {}
							v305.ordinaryGradeRoll = true
							v305.noAbsorbEssence = a2 == true

							if a3.sourceKey == "FourLeafClover" then
								v305.cloverExtra = true
							end

							return v305
						end

						local v306 = fn123(v305)

						if v163 and not v165 then
							v306 = v306 or {}
							v306.specialJackpot5th = true
						end

						if a2 == true then
							v306 = v306 or {}
							v306.noAbsorbEssence = true
						end

						return v306
					end

					for i12, item6 in ipairs(list5) do
						local count2 = math.max(1, math.floor(tonumber(item6.count or 1) or 1))
						local v181 = item6.noAbsorbEssence == true

						fn38(v162.sym, count2, fn124(v181, item6))

						item6.consumed = true

						if item6.sourceKey then
							v179[item6.sourceKey] = true
						end

						if v178 and not item6.expandedReward then
							local count3 = 0

							for i13 = 1, count2 do
								if love.math.random() < 0.1 then
									count3 = count3 + 1
								end
							end

							if count3 > 0 then
								fn38(v162.sym, count3, fn124(v181))

								v180 = true
							end
						end
					end

					result2._coreExtraSpawnConsumed = true

					if okCores2 and Cores2 and Cores2.getActive then
						local now2 = love.timer.getTime()

						for i14, item7 in ipairs(v177 or {}) do
							local v182 = next(v179) == nil and item7 and (item7.key == "Chainshroom" or item7.key == "EchoLantern" or item7.key == "ResonantAnvil" or item7.key == "Wildcard")

							if item7 and (v179[item7.key] or v182) then
								item7._uiPulseT0 = now2
								item7._uiPulseDur = 0.6
							end
						end

						if v180 then
							for i15, item8 in ipairs(v177 or {}) do
								if item8 and item8.key == "EchoMirror" then
									item8._uiTrigger = true
									item8._uiPulseT0 = now2
									item8._uiPulseDur = 0.6
								end
							end
						end
					end
				end

				local v183 = false
				local v184 = false
				local v185 = false
				local v186 = false
				local v187 = false

				if battlefield.spawnAnnouncements and v164 < #battlefield.spawnAnnouncements then
					for i16 = v164 + 1, #battlefield.spawnAnnouncements do
						local spawnAnnouncements = battlefield.spawnAnnouncements[i16]

						if spawnAnnouncements and spawnAnnouncements.jokerGrin then
							winSeq._grinStep = winSeq.i
						end

						if spawnAnnouncements and (spawnAnnouncements.grade == "prism" or spawnAnnouncements.specialJackpot5th == true) then
							v187 = true

							break
						elseif spawnAnnouncements and spawnAnnouncements.grade == "legendary" then
							v186 = true

							break
						elseif spawnAnnouncements and spawnAnnouncements.grade == "special" then
							v185 = true
						elseif spawnAnnouncements and spawnAnnouncements.grade == "rare" then
							v184 = true
						elseif spawnAnnouncements and spawnAnnouncements.grade == "advanced" then
							v183 = true
						end
					end
				end

				winSeq._advByStep = winSeq._advByStep or {}
				winSeq._rareByStep = winSeq._rareByStep or {}
				winSeq._specialByStep = winSeq._specialByStep or {}
				winSeq._legendByStep = winSeq._legendByStep or {}
				winSeq._prismByStep = winSeq._prismByStep or {}
				winSeq._advByStep[winSeq.i] = v183
				winSeq._rareByStep[winSeq.i] = v184
				winSeq._specialByStep[winSeq.i] = v185
				winSeq._legendByStep[winSeq.i] = v186
				winSeq._prismByStep[winSeq.i] = v187
				winSeq.spawnedForStep = true

				if tutorialSpin and v172 and Tutorial and Tutorial.onTutorialWinSpawned then
					local v188 = fn76 and fn76() or nil

					if Tutorial.onTutorialWinSpawned(ui, v188, v170, tutorialSpin) then
						slot._tutorialSpin = false
					end
				end

				local lineHitSquash = ui and ui.slot and ui.slot.lineHitSquash or {
					amp = 0.06,
					startIndex = 3,
					dur = 0.4
				}
				local startIndex = math.max(1, tonumber(lineHitSquash.startIndex or 3) or 3)
				local v189 = v183 or v184 or v185 or v186 or v187

				if (startIndex <= winSeq.i or v189) and winSeq._grinStep ~= winSeq.i then
					local v190 = 1
					local v191 = 1

					if v187 then
						v190 = 2.5
						v191 = 1.5
					elseif v186 then
						v190 = 2
						v191 = 1.3
					elseif v184 or v185 then
						v190 = 1.5
						v191 = 1.2
					elseif v183 then
						v190 = 1.2
						v191 = 1.1
					end

					slotBgSquash.active = true
					slotBgSquash.t = 0
					slotBgSquash.dur = (lineHitSquash.dur or 0.4) * v191

					local v192 = 1

					if lineHitSquash.ampByLine and type(lineHitSquash.ampByLine) == "table" then
						v192 = tonumber(lineHitSquash.ampByLine[winSeq.i] or 1) or 1
					end

					slotBgSquash.amp = (lineHitSquash.amp or 0.06) * v192 * v190

					local shake2 = lineHitSquash.shake or {}

					slotBgJitter.active = true
					slotBgJitter.t = 0
					slotBgJitter.dur = (shake2.dur or 0.22) * v191
					slotBgJitter.freq = shake2.freq or 16
					slotBgJitter.axis = shake2.axis or "xy"

					local v193 = 1

					if shake2.byLine and type(shake2.byLine) == "table" then
						v193 = tonumber(shake2.byLine[winSeq.i] or 1) or 1
					end

					slotBgJitter.ampPx = (shake2.ampPx or 2) * v193 * v190

					local screenShake = lineHitSquash.screenShake or {}
					local v194 = 1

					if screenShake.byLine and type(screenShake.byLine) == "table" then
						v194 = tonumber(screenShake.byLine[winSeq.i] or 1) or 1
					end

					screenLineShake.active = true
					screenLineShake.t = 0
					screenLineShake.dur = (screenShake.dur or screenLineShake.dur or 0.16) * v191
					screenLineShake.freq = screenShake.freq or screenLineShake.freq or 22
					screenLineShake.axis = screenShake.axis or screenLineShake.axis or "xy"
					screenLineShake.ampPx = (screenShake.ampPx or screenLineShake.ampPx or 1.2) * v194 * v190
					screenLineShake.x, screenLineShake.y = 0, 0
				end
			end

			if winSeq._lastWinSfxStep ~= winSeq.i and winSeq._grinStep ~= winSeq.i then
				local active6 = ui and ui.pauseOverlayState and ui.pauseOverlayState.active
				local audio2 = loadedAssets and loadedAssets.audio
				local v195 = winSeq._prismByStep and winSeq._prismByStep[winSeq.i]
				local v196 = winSeq._legendByStep and winSeq._legendByStep[winSeq.i]
				local v197 = winSeq._rareByStep and winSeq._rareByStep[winSeq.i]
				local v198 = winSeq._specialByStep and winSeq._specialByStep[winSeq.i]
				local win = not active6 and audio2 and audio2.win

				if win then
					local v199 = 1 + 0.06 * (math.max(1, math.min(8, tonumber(winSeq.i or 1) or 1)) - 1)

					if win.setPitch then
						win:setPitch(v199)
					end

					if win:isPlaying() then
						win:stop()
					end

					win:play()
				end

				if Render2 and Render2.triggerSlotWinEffects and v162 then
					local v200 = "normal"

					if v195 then
						v200 = "prism"
					elseif v196 then
						v200 = "legendary"
					elseif v198 then
						v200 = "special"
					elseif v197 then
						v200 = "rare"
					elseif winSeq._advByStep and winSeq._advByStep[winSeq.i] then
						v200 = "advanced"
					end

					fn30(v200)
					Render2.triggerSlotWinEffects(ui, lastLayout and lastLayout.grid, v162.lineId, v200)
				end

				winSeq._lastWinSfxStep = winSeq.i
			end

			winSeq.t = winSeq.t + (a1 or 0)

			if math.max(0.1, winSeq.dur or 0.55) <= winSeq.t and (not UnitSpawnFX or not UnitSpawnFX.holdsWinSequence or not UnitSpawnFX.holdsWinSequence()) then
				winSeq.i = winSeq.i + 1
				winSeq.t = 0
				winSeq.spawnedForStep = false
				result.highlightActive = false
				result.ht = 0
			end
		end

		if winSeq.i > #winSeq.steps then
			winSeq.active = false
			result.visibleWinningLines = nil
			result.highlightActive = false
			result.ht = 0

			if winSeq.steps and not winSeq.jackpotAwarded and slot and slot.sequenceJackpot and slot:sequenceJackpot(winSeq) then
				ui.jackpotBannerState = ui.jackpotBannerState or {}

				if not ui.jackpotBannerState.active then
					winSeq.jackpotAwarded = true
					ui.jackpotBannerState.active = true
					ui.jackpotBannerState.t = 0
					jungsu = (jungsu or 0) + 2
					ui.jungsuBalanceTarget = jungsu

					if Quest and Quest.onEssenceChange then
						Quest.onEssenceChange(jungsu)
					end

					addJungsuPopup(2)

					if ui and ui.monster and ui.monster.eyesShine and ui.monster.eyesShine.enabled ~= false then
						if not s29.active then
							s29.active = true
							s29.t = 0
							s29.pulseT = 0
						end

						s29.sustainUntilBannerEnd = true
						s29.seenBanner = false
					end
				end
			end

			__slotDrainCoreExtraSpawns(slot and slot.result)

			local result3 = slot and slot.result

			if result3 and result3._coreExtraSpawnPending and not result3._coreExtraSpawnConsumed and winSeq and winSeq.steps and #winSeq.steps > 0 then
				local sym = winSeq.steps[1] and winSeq.steps[1].sym

				if sym then
					local v201
					local allyStatMul3 = slot and slot._coreSpinMods and tonumber(slot._coreSpinMods.allyStatMul or 1) or 1

					if allyStatMul3 and allyStatMul3 > 1 then
						v201 = {
							statBuffMul = allyStatMul3
						}
					end

					if result3._coreExtraSpawnNoAbsorbEssence == true then
						v201 = v201 or {}
						v201.noAbsorbEssence = true
					end

					fn38(sym, 1, v201)

					local okCores3, Cores3 = pcall(require, "src.game.cores")

					if okCores3 and Cores3 and Cores3.getActive then
						local v202 = Cores3.getRuntimeActive and Cores3.getRuntimeActive(fn25()) or {}
						local v203 = false

						for i17, item9 in ipairs(v202 or {}) do
							if item9 and item9.key == "EchoMirror" then
								v203 = true

								break
							end
						end

						if v203 and love.math.random() < 0.1 then
							local v204
							local allyStatMul4 = slot and slot._coreSpinMods and tonumber(slot._coreSpinMods.allyStatMul or 1) or 1

							if allyStatMul4 and allyStatMul4 > 1 then
								v204 = {
									statBuffMul = allyStatMul4
								}
							end

							fn38(sym, 1, v204)

							local now3 = love.timer.getTime()

							for i18, item10 in ipairs(v202 or {}) do
								if item10 and item10.key == "EchoMirror" then
									item10._uiTrigger = true
									item10._uiPulseT0 = now3
									item10._uiPulseDur = 0.6
								end
							end
						end
					end
				end

				result3._coreExtraSpawnConsumed = true
			end

			if not fn51() and pendingBattle and pendingBattle.deferStart and __slotCanStartBattleNow() then
				local v205 = fn76()
				local right2 = v205 and v205.right or {
					y = 0,
					x = 0,
					w = ui.virtual.W,
					h = ui.virtual.H
				}

				if fn23(right2) then
					if ui then
						ui._coreSelectOffersCache = nil
					end

					phase = "battle"

					if waveTimer then
						waveTimer.t = 0
						waveTimer.state = "countdown"
						waveTimer.fadeT = 0
						waveTimer.appearT = 0
						waveTimer.manualStart = false
					end
				end
			end
		end
	end

	if not (ui and ui.pauseOverlayState and ui.pauseOverlayState.active) then
		if slot and slot.spin and slot.spin.active and not slot._copycapPending and not slot._cellIconMorph and not slot._cellIconMorphImpactDelay then
			playRollingSound()
		end

		if ui and ui._stoneActivated and ui._stoneActivated.active then
			playStoneSlotModSound()
		end
	else
		stopSlotMachineSounds()
	end

	if slotBgSquash and slotBgSquash.active then
		local lineHitSquash2 = ui and ui.slot and ui.slot.lineHitSquash or {
			amp = 0.06,
			dur = 0.4
		}
		local amp2 = math.max(0, slotBgSquash.amp or lineHitSquash2.amp or 0.06)

		slotBgSquash.t = (slotBgSquash.t or 0) + (a1 or 0)

		local dur4 = math.max(0.05, slotBgSquash.dur or lineHitSquash2.dur or 0.4)
		local v206 = math.max(0, math.min(1, (slotBgSquash.t or 0) / dur4))
		local v207 = 1
		local v208 = 1

		if not (v206 < 0.5) then
			local v209 = (v206 - 0.5) * 2
			local sinA3 = math.sin(math.pi * v209)

			v207 = 1 - amp2 * sinA3
			v208 = 1 + amp2 * 0.4 * sinA3
		else
			local v210 = v206 * 2
			local sinA4 = math.sin(math.pi * v210)

			v208 = 1 - amp2 * sinA4
			v207 = 1 + amp2 * 0.6 * sinA4
		end

		slotBgSquash.sx = v207
		slotBgSquash.sy = v208

		if dur4 <= (slotBgSquash.t or 0) then
			slotBgSquash.active = false
			slotBgSquash.t = 0
			slotBgSquash.sx = 1
			slotBgSquash.sy = 1
		end
	else
		slotBgSquash.sx = 1
		slotBgSquash.sy = 1
	end

	if slotBgJitter and slotBgJitter.active then
		slotBgJitter.t = (slotBgJitter.t or 0) + (a1 or 0)

		local dur5 = math.max(0.05, slotBgJitter.dur or 0.22)
		local v211 = math.max(0, math.min(1, (slotBgJitter.t or 0) / dur5))
		local persistent = slotBgJitter.persistent and 1 or 1 - v211
		local v212 = (slotBgJitter.ampPx or 2) * persistent
		local freq3 = slotBgJitter.freq or 16
		local elapsed = slotBgJitter.t or 0
		local axis = slotBgJitter.axis or "xy"
		local v213 = 0
		local v214 = 0

		if axis == "x" then
			v213 = math.floor(v212 * math.sin(2 * math.pi * freq3 * elapsed) + 0.5)
		elseif axis == "y" then
			v214 = math.floor(v212 * math.sin(2 * math.pi * freq3 * elapsed) + 0.5)
		else
			v213 = math.floor(v212 * math.sin(2 * math.pi * freq3 * elapsed) + 0.5)
			v214 = math.floor(v212 * 0.6 * math.sin(2 * math.pi * freq3 * elapsed + math.pi / 2) + 0.5)
		end

		if not require("src.ui.screen").shake.enabled() then
			v213, v214 = 0, 0
		end

		slotBgJitter.x, slotBgJitter.y = v213, v214

		if not slotBgJitter.persistent and dur5 <= (slotBgJitter.t or 0) then
			slotBgJitter.active = false
			slotBgJitter.t = 0
			slotBgJitter.x = 0
			slotBgJitter.y = 0
		end
	else
		slotBgJitter.x = 0
		slotBgJitter.y = 0
	end

	if screenLineShake and screenLineShake.active then
		screenLineShake.t = (screenLineShake.t or 0) + (a1 or 0)

		local dur6 = math.max(0.05, screenLineShake.dur or 0.16)
		local v215 = 1 - math.max(0, math.min(1, (screenLineShake.t or 0) / dur6))
		local v216 = (screenLineShake.ampPx or 1.2) * v215
		local freq4 = screenLineShake.freq or 22
		local elapsed2 = screenLineShake.t or 0
		local axis2 = screenLineShake.axis or "xy"
		local v217 = 0
		local v218 = 0

		if axis2 == "x" then
			v217 = math.floor(v216 * math.sin(2 * math.pi * freq4 * elapsed2) + 0.5)
		elseif axis2 == "y" then
			v218 = math.floor(v216 * math.sin(2 * math.pi * freq4 * elapsed2) + 0.5)
		else
			v217 = math.floor(v216 * math.sin(2 * math.pi * freq4 * elapsed2) + 0.5)
			v218 = math.floor(v216 * 0.7 * math.sin(2 * math.pi * freq4 * elapsed2 + math.pi / 2) + 0.5)
		end

		if not require("src.ui.screen").shake.enabled() then
			v217, v218 = 0, 0
		end

		screenLineShake.x, screenLineShake.y = v217, v218

		if dur6 <= (screenLineShake.t or 0) then
			screenLineShake.active = false
			screenLineShake.t = 0
			screenLineShake.x, screenLineShake.y = 0, 0
		end
	else
		screenLineShake.x, screenLineShake.y = 0, 0
	end

	local eyesShine = ui and ui.monster and ui.monster.eyesShine
	local jackpotBannerState2 = ui and ui.jackpotBannerState

	if eyesShine and eyesShine.enabled ~= false then
		if s29.active then
			s29.t = (s29.t or 0) + (a1 or 0)
		end

		local v219 = (s29.t or 0) >= (s29.dur or 0.35)
		local active7 = jackpotBannerState2 and jackpotBannerState2.active

		if active7 then
			s29.seenBanner = true
		end

		if active7 or s29.active then
			s29.pulseT = (s29.pulseT or 0) + (a1 or 0)
		end

		if not active7 then
			if s29.seenBanner and s29.sustainUntilBannerEnd then
				s29.active = false
				s29.t = 0
				s29.pulseT = 0
				s29.sustainUntilBannerEnd = false
				s29.seenBanner = false
			elseif v219 and not s29.sustainUntilBannerEnd then
				s29.active = false
				s29.t = 0
				s29.pulseT = 0
			end
		end
	end

	if monsterHeadAnim and monsterHeadAnim.mode == "laugh" then
		monsterHeadAnim.t = (monsterHeadAnim.t or 0) + (a1 or 0)

		if (monsterHeadAnim.t or 0) >= (monsterHeadAnim.dur or 0.6) then
			monsterHeadAnim.mode = "idle"
			monsterHeadAnim.t = 0
		end
	end

	local preSpinSeq = ui and ui._preSpinSeq

	if preSpinSeq and preSpinSeq.active then
		local function fn125()
			preSpinSeq.active = false

			if type(preSpinSeq.onComplete) == "function" then
				pcall(preSpinSeq.onComplete)
			else
				if Tutorial and Tutorial.onSpinStarted then
					Tutorial.onSpinStarted()
				end

				slot:startSpin()

				if slot and slot._tutorialSpin then
					slot.stopTimes = nil
				end

				playRollingSound()

				if Quest and Quest.onSpinUsed then
					Quest.onSpinUsed(1, slot and (slot._questAutomaticSpin == true or (slot.result and slot.result.stonePack) ~= nil))
				end

				if preSpinSeq.pendingPaid then
					local costStepReduction = slot and slot._coreSpinMods and tonumber(slot._coreSpinMods.costStepReduction or 0) or 0
					local v305 = math.max(0, (spinCostStep or 0) - costStepReduction)

					lastPaidSpinCostIncreaseApplied = v305
					spinCost = spinCost + v305
				end
			end

			ui._preSpinSeq = nil
		end

		local v220 = preSpinSeq.queue[preSpinSeq.i]

		if not v220 then
			fn125()
		elseif preSpinSeq.phase == "init" then
			preSpinSeq.cur = nil

			local v221
			local v222
			local v223
			local v224
			local v225
			local v226

			if ui and ui._equippedCoreRects then
				for i19, equippedCoreRect in ipairs(ui._equippedCoreRects) do
					if equippedCoreRect.def == (v220.def or v220) then
						v221, v222, v223, v224, v225, v226 = equippedCoreRect.cx, equippedCoreRect.cy, equippedCoreRect.sx, equippedCoreRect.sy, equippedCoreRect.iw, equippedCoreRect.ih

						break
					end
				end
			end

			if v221 and not not v222 then
				preSpinSeq.cur = {
					ox = v221,
					oy = v222,
					sx = v223 or 1,
					sy = v224 or v223 or 1,
					iw = v225 or 32,
					ih = v226 or 32
				}
				v220._uiHideInBar = true
				preSpinSeq.phase = "move"
				preSpinSeq.t = 0
			else
				preSpinSeq.i = preSpinSeq.i + 1
				preSpinSeq.phase = "init"
				preSpinSeq.t = 0

				if preSpinSeq.i > #preSpinSeq.queue then
					fn125()
				end
			end
		else
			preSpinSeq.t = (preSpinSeq.t or 0) + (a1 or 0)

			local v227 = false

			if preSpinSeq.phase == "move" then
				if (preSpinSeq.t or 0) >= (preSpinSeq.moveSec or 0.22) then
					local v228 = true

					preSpinSeq.phase = "hold"
					preSpinSeq.t = 0
				end
			elseif preSpinSeq.phase == "hold" then
				if (preSpinSeq.t or 0) >= (preSpinSeq.holdSec or 0.28) then
					local v229 = true

					preSpinSeq.phase = "return"
					preSpinSeq.t = 0
				end
			elseif preSpinSeq.phase == "return" and (preSpinSeq.t or 0) >= (preSpinSeq.returnSec or 0.2) then
				v220._uiHideInBar = nil
				preSpinSeq.i = preSpinSeq.i + 1
				preSpinSeq.phase = "init"
				preSpinSeq.t = 0
				preSpinSeq.cur = nil

				if preSpinSeq.i > #preSpinSeq.queue then
					fn125()
				end
			end
		end
	end

	local spinstick = loadedAssets and loadedAssets.ui and loadedAssets.ui.spinstick

	if spinstick and spinStickAnim then
		local animSpeedSecPerFrame = ui and ui.spinstick and ui.spinstick.animSpeedSecPerFrame or spinStickAnim.speed or 0.05

		if not spinStickAnim.playing then
			spinStickAnim.frame = 1
		else
			spinStickAnim.t = (spinStickAnim.t or 0) + (a1 or 0)

			while (spinStickAnim.t or 0) >= (animSpeedSecPerFrame or 0.05) do
				spinStickAnim.t = (spinStickAnim.t or 0) - (animSpeedSecPerFrame or 0.05)
				spinStickAnim.frame = (spinStickAnim.frame or 1) + 1

				if spinStickAnim.frame > (spinstick.frames or #spinstick.quads or 1) then
					spinStickAnim.playing = false
					spinStickAnim.frame = 1
					spinStickAnim.t = 0

					break
				end
			end
		end
	end

	if nudgeBtnAnims then
		for i20 = 1, #nudgeBtnAnims do
			local nudgeBtnAnim = nudgeBtnAnims[i20]

			if nudgeBtnAnim.active then
				nudgeBtnAnim.t = nudgeBtnAnim.t + a1

				if nudgeBtnAnim.t >= nudgeBtnAnim.dur then
					nudgeBtnAnim.active = false
					nudgeBtnAnim.t = 0
				end
			end
		end
	end

	s28 = (s28 or 0) + (a1 or 0)

	if shopkeeper and shopkeeper.image and ui and ui._shopMode then
		local shopKeeper = ui and ui.shopKeeper or {}
		local frameCount2 = math.max(1, shopkeeper.frameCount or 4)
		local frameDur = tonumber(shopKeeper.frameDur) or 0.12
		local pauseDur = tonumber(shopKeeper.pauseDur) or 1.4
		local holdFrame = math.max(1, math.min(frameCount2, math.floor(tonumber(shopKeeper.holdFrame) or 1)))

		shopkeeper.anim = shopkeeper.anim or {
			frame = 1,
			phase = "play",
			t = 0
		}

		local anim = shopkeeper.anim

		anim.phase = anim.phase or "play"
		anim.t = (anim.t or 0) + (a1 or 0)

		if anim.phase ~= "pause" then
			while frameDur <= anim.t do
				anim.t = anim.t - frameDur

				local v230 = (anim.frame or 1) + 1

				if frameCount2 < v230 then
					anim.phase = "pause"
					anim.frame = holdFrame
					anim.t = 0

					break
				end

				anim.frame = v230
			end
		else
			anim.frame = holdFrame

			if pauseDur <= anim.t then
				anim.t = 0
				anim.phase = "play"
				anim.frame = 1
			end
		end
	elseif shopkeeper and shopkeeper.anim then
		shopkeeper.anim = {
			frame = 1,
			phase = "play",
			t = 0
		}
	end

	if fireman and fireman.image then
		local name = fireman.animations[fireman.anim.name] or fireman.animations.onidle
		local speed = tonumber(name and name.speed) or 0.12

		if speed ~= speed or speed == math.huge or speed == -math.huge or speed <= 0 then
			speed = 0.12
		end

		fireman.anim.t = (fireman.anim.t or 0) + (a1 or 0)

		local row = name and name.row or 3
		local rows = fireman.rows[row] and #fireman.rows[row] or 1
		local frames = math.max(1, math.min(name and name.frames or rows, rows))
		local v231 = math.floor(math.max(0, fireman.anim.t) / speed)

		if v231 > 0 then
			fireman.anim.t = fireman.anim.t - v231 * speed

			local frame = math.max(1, math.min(frames, math.floor(tonumber(fireman.anim.frame) or 1)))

			if name and name.loop then
				fireman.anim.frame = (frame - 1 + v231) % frames + 1
			else
				fireman.anim.frame = math.min(frames, frame + v231)
			end
		end

		if name and not name.loop then
			local row2 = name.row or 3
			local rows2 = fireman.rows[row2] and #fireman.rows[row2] or 1

			if math.max(1, math.min(name.frames or rows2, rows2)) <= fireman.anim.frame then
				if fireman.anim.name == "on" then
					s31("onidle")
				elseif fireman.anim.name == "off" then
					s31("offidle")
				end
			end
		elseif not battlefield or battlefield.absorbMode ~= true then
			if fireman.anim.name == "onidle" then
				s31("offidle")
			end
		elseif fireman.anim.name == "offidle" then
			s31("onidle")
		end
	end

	if ui and ui.firemanShake then
		local firemanShake = ui.firemanShake

		if firemanShake.active then
			firemanShake.t = (firemanShake.t or 0) + (a1 or 0)

			local v232 = 1 - math.max(0, math.min(1, (firemanShake.t or 0) / math.max(0.001, firemanShake.dur or 0.25)))
			local v233 = (firemanShake.ampPx or 2) * v232
			local freq5 = firemanShake.freq or 18
			local sinA5 = math.sin(2 * math.pi * freq5 * (firemanShake.t or 0))

			firemanShake.jx = math.floor(v233 * sinA5 + 0.5)

			if firemanShake.t >= (firemanShake.dur or 0.25) then
				firemanShake.active = false
				firemanShake.t = 0
				firemanShake.jx = 0
			end
		else
			firemanShake.jx = 0
		end
	end

	if battlefield and battlefield.baseHP ~= nil then
		local prevBaseHP = battlefield._prevBaseHP
		local baseHP = battlefield.baseHP

		if prevBaseHP ~= nil and baseHP ~= nil and baseHP < prevBaseHP then
			local heartShake = ui and ui.heartShake or {}

			s25.active = true
			s25.t = 0
			s25.dur = heartShake.dur or s25.dur or 0.22

			local v234 = math.max(1, prevBaseHP - baseHP)
			local ampPx3 = heartShake.ampPx or s25.ampPx or 2

			s25.ampPx = math.min(ampPx3 + (v234 - 1), ampPx3 * 2)
			s25.freq = heartShake.freq or s25.freq or 20

			local now4 = love.timer.getTime()

			if not s26.startedAt or not (now4 >= s26.startedAt) or not (now4 - s26.startedAt < 0.34) then
				s26.startedAt = now4
				s26.active = true
				s26.t = 0
				s26.dur = 0.34
				s26.intensity = math.min(1, 0.75 + (v234 - 1) * 0.12)

				if screenLineShake then
					screenLineShake.active = true
					screenLineShake.t = 0
					screenLineShake.dur = 0.22
					screenLineShake.freq = 24
					screenLineShake.axis = "xy"
					screenLineShake.ampPx = math.min(4, 2.2 + (v234 - 1) * 0.6)
					screenLineShake.x, screenLineShake.y = 0, 0
				end
			end

			addHPPopup(baseHP - prevBaseHP)
		elseif prevBaseHP ~= nil and baseHP ~= nil and prevBaseHP < baseHP then
			addHPPopup(baseHP - prevBaseHP)
		end

		battlefield._prevBaseHP = baseHP
	end

	if s25.active then
		s25.t = (s25.t or 0) + (a1 or 0)

		local v235 = 1 - math.max(0, math.min(1, (s25.t or 0) / math.max(0.001, s25.dur or 0.22)))
		local v236 = (s25.ampPx or 2) * v235
		local freq6 = s25.freq or 20
		local sinA6 = math.sin(2 * math.pi * freq6 * (s25.t or 0))

		s25.jx = math.floor(v236 * sinA6 + 0.5)

		if s25.t >= (s25.dur or 0.22) then
			s25.active = false
			s25.t = 0
			s25.jx = 0
		end
	else
		s25.jx = 0
	end

	ui.slot.heartAnimX = s25.jx or 0

	if s26.active then
		s26.t = (s26.t or 0) + (a1 or 0)

		local dur7 = math.max(0.001, s26.dur or 0.34)
		local v237 = math.max(0, math.min(1, (s26.t or 0) / dur7))
		local v238 = 0.16
		local v239

		if v237 < v238 then
			local v240 = v237 / v238

			v239 = v240 * v240 * (3 - 2 * v240)
		else
			local v241 = (v237 - v238) / (1 - v238)

			v239 = 1 - v241 * v241 * (3 - 2 * v241)
		end

		s26.alpha = math.max(0, math.min(0.32, v239 * (s26.intensity or 1) * 0.32))

		if v237 >= 1 then
			s26.active = false
			s26.t = 0
			s26.alpha = 0
		end
	else
		s26.alpha = 0
	end

	heartbeatT = heartbeatT + a1

	if heartbeatT > math.pi * 10 then
		heartbeatT = heartbeatT - math.pi * 10
	end

	if #coinPopups > 0 then
		local list6 = {}

		for i21, coinPopup in ipairs(coinPopups) do
			coinPopup.t = coinPopup.t + a1

			if coinPopup.t < coinPopup.dur then
				table.insert(list6, coinPopup)
			end
		end

		coinPopups = list6
	end

	if ui then
		ui._coinPopupsActive = #coinPopups > 0
		ui._goldPopups = coinPopups
		ui.goldBalance = displayCoins
	end

	if #jungsuPopups > 0 then
		local list7 = {}

		for i22, jungsuPopup in ipairs(jungsuPopups) do
			jungsuPopup.t = jungsuPopup.t + a1

			if jungsuPopup.t < jungsuPopup.dur then
				table.insert(list7, jungsuPopup)
			end
		end

		jungsuPopups = list7
	end

	if ui then
		ui._jungsuPopups = jungsuPopups
		ui.jungsuBalance = displayJungsu
	end

	if #hpPopups > 0 then
		local list8 = {}

		for i23, hpPopup in ipairs(hpPopups) do
			hpPopup.t = hpPopup.t + a1

			if hpPopup.t < hpPopup.dur then
				table.insert(list8, hpPopup)
			end
		end

		hpPopups = list8
	end

	if ui then
		ui._hpPopups = hpPopups
	end

	local v242 = coins or 0

	if coinAnim.target ~= v242 then
		coinAnim.start = displayCoins or 0
		coinAnim.target = v242
		coinAnim.t = 0
		coinAnim.active = true
	end

	if not coinAnim.active then
		displayCoins = v242
	else
		coinAnim.t = coinAnim.t + (a1 or 0)

		local v243 = 1
		local v244 = math.min(1, coinAnim.t / math.max(0.001, v243))
		local v245 = coinAnim.start + (coinAnim.target - coinAnim.start) * v244

		displayCoins = math.floor(v245 + 0.5)

		if v244 >= 1 then
			displayCoins = coinAnim.target
			coinAnim.active = false
		end
	end

	local jungsuBalanceTarget = ui and ui.jungsuBalanceTarget

	if jungsuBalanceTarget == nil then
		jungsuBalanceTarget = jungsu or 0
	end

	if jungsuAnim.target ~= jungsuBalanceTarget then
		jungsuAnim.start = displayJungsu or 0
		jungsuAnim.target = jungsuBalanceTarget
		jungsuAnim.t = 0
		jungsuAnim.active = true
	end

	if not jungsuAnim.active then
		displayJungsu = jungsuBalanceTarget
	else
		jungsuAnim.t = jungsuAnim.t + (a1 or 0)

		local v246 = 1
		local v247 = math.min(1, jungsuAnim.t / math.max(0.001, v246))
		local v248 = jungsuAnim.start + (jungsuAnim.target - jungsuAnim.start) * v247

		displayJungsu = math.floor(v248 + 0.5)

		if v247 >= 1 then
			displayJungsu = jungsuAnim.target
			jungsuAnim.active = false
		end
	end

	if ui then
		ui.jungsuBalance = displayJungsu
	end

	local function fn126(a2)
		if not battlefield or not battlefield.gameOver then
			return
		end

		if ui and ui.gameOverButtons then
			ui.gameOverButtonState = ui.gameOverButtonState or {
				replay = {
					scale = 1,
					pressed = false
				},
				upgrade = {
					scale = 1,
					pressed = false
				},
				main = {
					scale = 1,
					pressed = false
				}
			}
			ui.gameOverButtonState.rank = ui.gameOverButtonState.rank or {
				scale = 1,
				pressed = false
			}
			ui.gameOverButtonState.rankLine = ui.gameOverButtonState.rankLine or {
				scale = 1,
				pressed = false
			}

			local mouseX11, mouseY18 = love.mouse.getPosition()
			local v305 = (mouseX11 - screenOffsetX) / screenScale
			local v306 = (mouseY18 - screenOffsetY) / screenScale

			local function fn127(rect)
				return rect and v305 >= rect.x and v305 < rect.x + rect.w and v306 >= rect.y and v306 < rect.y + rect.h
			end

			local function fn128(a3, rect)
				local gameOverButtonState = ui.gameOverButtonState[a3]

				if not gameOverButtonState then
					return
				end

				local v309 = fn127(rect)

				gameOverButtonState.hover = v309 or nil

				local v310 = 1

				if gameOverButtonState.pressed then
					local v311 = 0.95

					gameOverButtonState.scale = gameOverButtonState.scale + (v311 - gameOverButtonState.scale) * math.min(1, a2 * 20)
				elseif v309 then
					local v312 = 1.15

					gameOverButtonState.scale = gameOverButtonState.scale + (v312 - gameOverButtonState.scale) * math.min(1, a2 * 12)
				else
					local v313 = 1

					gameOverButtonState.scale = gameOverButtonState.scale + (v313 - gameOverButtonState.scale) * math.min(1, a2 * 10)
				end
			end

			fn128("replay", ui.gameOverButtons.replay)
			fn128("upgrade", ui.gameOverButtons.upgrade)
			fn128("main", ui.gameOverButtons.main)
			fn128("rank", ui.gameOverButtons.rank)
			fn128("rankLine", ui.gameOverButtons.rankLine)
		end

		if ui.pendingGameOverAction then
			ui.pendingGameOverTimer = (ui.pendingGameOverTimer or 0) - a2

			if ui.pendingGameOverTimer <= 0 then
				local pendingGameOverAction = ui.pendingGameOverAction

				ui.pendingGameOverAction = nil
				ui.gameOverButtonState.replay.pressed = false
				ui.gameOverButtonState.upgrade.pressed = false
				ui.gameOverButtonState.main.pressed = false

				if ui.gameOverButtonState.rank then
					ui.gameOverButtonState.rank.pressed = false
				end

				if pendingGameOverAction == "ranking" then
					require("src.ui.ranking").openResult(battlefield)
				elseif pendingGameOverAction == "restart" then
					if not __slotOpenRunPrep() then
						restartGameSession()
						captureRunSaveForCurrentStage()
						s11({
							captureRun = false,
							webCheckpointTracer = webMenu.writable
						})

						if Tutorial and Tutorial.beginForRun then
							Tutorial.beginForRun(battlefield and (battlefield.stage or battlefield.currentStage) or 1, battlefield and battlefield.difficulty or 1, ui)
						end
					end
				elseif pendingGameOverAction == "upgrade" then
					s11()

					if Tutorial and Tutorial.stop then
						Tutorial.stop(ui)
					end

					Upgrade.resetCamera()

					if Mainmenu and Mainmenu.resetMenuState then
						Mainmenu.resetMenuState(ui)
					end

					local pendingGameOverUpgradeCenter = ui._pendingGameOverUpgradeCenter

					ui._pendingGameOverUpgradeCenter = nil
					upgradeTransition.cx = pendingGameOverUpgradeCenter and pendingGameOverUpgradeCenter.x or (ui and ui.virtual and ui.virtual.W or 1280) / 2
					upgradeTransition.cy = pendingGameOverUpgradeCenter and pendingGameOverUpgradeCenter.y or (ui and ui.virtual and ui.virtual.H or 720) / 2

					local v307 = ui and ui.virtual and ui.virtual.W or 1280
					local v308 = ui and ui.virtual and ui.virtual.H or 720
					local cx2 = math.max(upgradeTransition.cx, v307 - upgradeTransition.cx)
					local cy2 = math.max(upgradeTransition.cy, v308 - upgradeTransition.cy)

					upgradeTransition.maxR = math.sqrt(cx2 * cx2 + cy2 * cy2)
					upgradeTransition.active = true
					upgradeTransition.t = 0
					upgradeTransition.state = "in"
					ui._restartAfterUpgradeEnter = true
				elseif pendingGameOverAction == "menu" then
					s11()

					if Tutorial and Tutorial.stop then
						Tutorial.stop(ui)
					end

					restartGameSession()
					Mainmenu.resetLogoAnim()

					if Mainmenu and Mainmenu.resetMenuState then
						Mainmenu.resetMenuState(ui)
					end

					phase = "menu"
				end
			end
		end
	end

	if battlefield and lastLayout and lastLayout.right then
		local awakeningModal = battlefield.awakeningModal or battlefield.imprintModal and battlefield.imprintModal.active
		local stoneActivated2 = ui and ui._stoneActivated
		local phase2 = stoneActivated2 and stoneActivated2.active and (stoneActivated2.phase == "fadein" or stoneActivated2.phase == "active") or false

		if not awakeningModal and not phase2 then
			battlefield:update(a1, lastLayout.right)

			if battlefield.classSelect and not battlefield.classSelect._assetsPrepared and Render and Render.prepareClassSelectionModalAssets then
				battlefield.classSelect._assetsPrepared = Render.prepareClassSelectionModalAssets(loadedAssets, battlefield.classSelect) == true
			end
		end

		if not phase2 then
			require("src.ui.flow").awakening.update(ui, battlefield, a1)
		end

		if battlefield.awakeningModal then
			v38 = true
		end

		if _G.Render2 and _G.Render2.updateBattle then
			_G.Render2.updateBattle(a1, battlefield)
		end

		if ui and battlefield.spawnAnnouncements and #battlefield.spawnAnnouncements > 0 then
			if type(ui.unitSpawnBannerState) ~= "table" then
				ui.unitSpawnBannerState = {
					dur = 2,
					t = 0,
					active = false,
					queue = {}
				}
			end

			if type(ui.unitSpawnBannerState.queue) ~= "table" then
				ui.unitSpawnBannerState.queue = {}
			end

			for i24, spawnAnnouncement in ipairs(battlefield.spawnAnnouncements) do
				table.insert(ui.unitSpawnBannerState.queue, spawnAnnouncement)

				if spawnAnnouncement and UnitSpawnFX and UnitSpawnFX.triggerDescent then
					(UnitSpawnFX.triggerReveal or UnitSpawnFX.triggerDescent)(spawnAnnouncement.specialJackpot5th == true and "prism" or spawnAnnouncement.grade, {
						event = spawnAnnouncement,
						unit = spawnAnnouncement.rosterIndex and battlefield.rosterUnits and battlefield.rosterUnits[spawnAnnouncement.rosterIndex] or nil,
						battlefield = battlefield,
						assets = loadedAssets,
						ui = ui,
						lastLayout = lastLayout,
						onJokerGrin = __slotJokerGrinStart,
						onClover = __slotCloverStart
					})
				end
			end

			battlefield.spawnAnnouncements = {}
		end

		if ui and ui.unitSpawnBannerState ~= nil and type(ui.unitSpawnBannerState) ~= "table" then
			ui.unitSpawnBannerState = nil
		end

		local unitSpawnBannerState = ui and ui.unitSpawnBannerState

		if unitSpawnBannerState then
			if type(unitSpawnBannerState.queue) ~= "table" then
				unitSpawnBannerState.queue = {}
			end

			local v249 = PauseMotion.isVisible(ui and ui.pauseOverlayState, ui and ui.pauseOverlay, ui and ui.virtual and ui.virtual.H)

			if unitSpawnBannerState.active and not v249 then
				local v250 = tonumber(a1) or 0

				unitSpawnBannerState.t = (tonumber(unitSpawnBannerState.t) or 0) + v250
				unitSpawnBannerState.fxTime = (tonumber(unitSpawnBannerState.fxTime) or 0) + v250

				local activeDur = tonumber(unitSpawnBannerState.activeDur) or tonumber(unitSpawnBannerState.dur) or 2

				if #unitSpawnBannerState.queue > 0 and unitSpawnBannerState.queueFadeStarted ~= true then
					local v251 = 1.65

					if unitSpawnBannerState.grade == "rare" then
						v251 = 2.2
					elseif unitSpawnBannerState.grade == "special" or unitSpawnBannerState.grade == "legendary" or unitSpawnBannerState.grade == "prism" then
						v251 = 2.45
					end

					local fadeOutDur = tonumber(unitSpawnBannerState.fadeOutDur) or 0.9

					activeDur = math.min(tonumber(unitSpawnBannerState.dur) or activeDur, math.max(v251, unitSpawnBannerState.t + fadeOutDur))
					unitSpawnBannerState.activeDur = activeDur
					unitSpawnBannerState.queueFadeStarted = true
				end

				if activeDur <= unitSpawnBannerState.t then
					unitSpawnBannerState.active = false
					unitSpawnBannerState.t = 0
				end
			end

			if not unitSpawnBannerState.active and #unitSpawnBannerState.queue > 0 and not v249 and (not UnitSpawnFX or not UnitSpawnFX.isDescending or not UnitSpawnFX.isDescending()) then
				local v252 = table.remove(unitSpawnBannerState.queue, 1)

				unitSpawnBannerState.active = true
				unitSpawnBannerState.t = 0
				unitSpawnBannerState.fxTime = 0
				unitSpawnBannerState.queueFadeStarted = false

				local sym2 = v252 and v252.sym
				local grade = v252 and v252.grade
				local currentGameLang = _G.currentGameLang or "ko"
				local name2 = v252 and v252.name or type(_G.classNameBy) == "function" and _G.classNameBy(sym2, 1, grade) or tostring(sym2 or "")
				local v253 = Language.translateUnitName(name2, currentGameLang)

				unitSpawnBannerState.isPrism = grade == "prism" or (v252 and v252.specialJackpot5th) == true

				local v254 = {
					1,
					1,
					1,
					1
				}
				local gradeLabel = Language.getGradeLabel("normal", "일반", currentGameLang)

				if grade == "special" then
					gradeLabel = Language.getGradeLabel("special", "특수", currentGameLang)
					v254 = {
						0.9411764705882353,
						0.30980392156862746,
						0.8470588235294118,
						1
					}
				elseif grade == "advanced" then
					gradeLabel = Language.getGradeLabel("advanced", "고급", currentGameLang)
					v254 = {
						0.6,
						1,
						0.6,
						1
					}
				elseif grade == "rare" then
					gradeLabel = Language.getGradeLabel("rare", "희귀", currentGameLang)
					v254 = {
						0.6,
						0.75,
						1,
						1
					}
				elseif grade == "legendary" then
					gradeLabel = Language.getGradeLabel("legendary", "전설", currentGameLang)
					v254 = {
						1,
						0.65,
						0.25,
						1
					}
				elseif grade == "prism" then
					gradeLabel = Language.getGradeLabel("prism", "프리즘", currentGameLang)
					v254 = {
						0.8,
						0.4,
						1,
						1
					}
				end

				local v255 = Language.spawnChanceText(v252, currentGameLang)

				unitSpawnBannerState.text1 = string.format("%s (%s)", v253, gradeLabel)
				unitSpawnBannerState.text2 = (sym2 == "Joker" or sym2 == "J") and "" or string.format(Language.getText("spawn_chance_fmt", currentGameLang), v255)
				unitSpawnBannerState.gradeColor = v254
				unitSpawnBannerState.grade = grade
				unitSpawnBannerState.dur = tonumber(ui and ui.unitSpawnBanner and ui.unitSpawnBanner.durationSec) or 4.4
				unitSpawnBannerState.fadeInDur = tonumber(ui and ui.unitSpawnBanner and ui.unitSpawnBanner.fadeInSec) or 0.2
				unitSpawnBannerState.fadeOutDur = tonumber(ui and ui.unitSpawnBanner and ui.unitSpawnBanner.fadeOutSec) or 0.9
				unitSpawnBannerState.activeDur = unitSpawnBannerState.dur
			end
		end

		fn126(a1)

		if lastBattleMode ~= "battle" and battlefield.mode == "battle" then
			startShake.active = true
			startShake.t = 0
			startShake.dur = 0.2
			startShake.amp = 1.5
		end

		if lastBattleMode == "battle" and battlefield.mode ~= "battle" and waveTimer then
			waveTimer.t = 0
			waveTimer.state = "countdown"
			waveTimer.fadeT = 0
			waveTimer.appearT = 0
			waveTimer.manualStart = false
		end

		lastBattleMode = battlefield.mode

		if battlefield.mode == "spin" and spinCount > 0 then
			if battlefield.baseHP <= 0 and not battlefield.gameOver then
				battlefield.gameOver = true
				battlefield.gameOverT = 0
			end

			if battlefield.gameOver then
				__slotSettleRunOriginite()
				__slotSavePasTerminal()
			end
		end
	end

	if battlefield and battlefield.gameOver and (not lastLayout or not lastLayout.right) then
		fn126(a1)
	end

	local mouseX9, mouseY9 = love.mouse.getPosition()
	local v256 = (mouseX9 - screenOffsetX) / screenScale
	local v257 = (mouseY9 - screenOffsetY) / screenScale

	if tooltip and battlefield then
		if not battlefield.awakeningModal and _G.Render2 and _G.Render2.updateDpsHoverUnit and lastLayout and lastLayout.right then
			_G.Render2.updateDpsHoverUnit(ui, lastLayout.right, loadedAssets, battlefield, v256, v257)
		elseif ui then
			ui._dpsHoverUnit = nil
			ui._dpsHoverRow = nil
			ui._dpsHoverRowIndex = nil
			ui._dpsHoverTarget = nil
			ui._dpsDamageHoverTip = nil
		end

		local active8 = ui and ui._suddenDeathAlertBanner and ui._suddenDeathAlertBanner.active or false
		local active9 = ui and ui.pauseOverlayState and ui.pauseOverlayState.active or ui and ui._coreSelect and ui._coreSelect.active or battlefield.awakeningModal
		local active10 = ui and ui._stoneActivated and ui._stoneActivated.active

		if v38 or active8 or active10 then
			tooltip.mouseX, tooltip.mouseY = v256, v257
			tooltip.candidate = nil
			tooltip.target = nil
			tooltip.fade = 0
			tooltip.state = "IDLE"
		elseif active9 then
			tooltip.mouseX, tooltip.mouseY = v256, v257
			tooltip.candidate = nil
			tooltip.target = nil
			tooltip.fade = 0
			tooltip.state = "IDLE"
		else
			tooltip:update(a1, v256, v257, battlefield)
		end
	end

	if SuddenDeathAlertBanner and SuddenDeathAlertBanner.update then
		SuddenDeathAlertBanner.update(ui, a1)
	end

	if battlefield and battlefield.gameOver and tooltip and not (ui and ui._coreSelect and ui._coreSelect.active) then
		local mouseX10, mouseY10 = love.mouse.getPosition()
		local v258 = (mouseX10 - screenOffsetX) / screenScale
		local v259 = (mouseY10 - screenOffsetY) / screenScale

		tooltip:update(a1, v258, v259, battlefield)
	end

	ui.slotBookIconState = ui.slotBookIconState or {
		fade = 0,
		hovered = false
	}

	local slotBookIconState = ui.slotBookIconState
	local mouseY11 = tooltip and tooltip.mouseX and tooltip.mouseY and fn54(tooltip.mouseX, tooltip.mouseY)
	local mouseY12 = not v38 and not mouseY11 and tooltip and tooltip.mouseX and tooltip.mouseY
	local v260 = false

	if mouseY12 then
		v260 = fn59(tooltip.mouseX, tooltip.mouseY)
	end

	slotBookIconState.hovered = v260

	local v261 = v260 and 1 or 0
	local v262 = 0.15

	if mouseY11 then
		slotBookIconState.fade = 0
	elseif v261 > slotBookIconState.fade then
		slotBookIconState.fade = math.min(1, slotBookIconState.fade + (a1 or 0) / v262)
	elseif v261 < slotBookIconState.fade then
		slotBookIconState.fade = math.max(0, slotBookIconState.fade - (a1 or 0) / v262)
	end

	ui.spinLeftTooltipState = ui.spinLeftTooltipState or {
		fade = 0,
		hovered = false
	}

	local spinLeftTooltipState = ui.spinLeftTooltipState
	local mouseY13 = tooltip and tooltip.mouseX and tooltip.mouseY and fn54(tooltip.mouseX, tooltip.mouseY)
	local mouseY14 = not v38 and not mouseY13 and tooltip and tooltip.mouseX and tooltip.mouseY
	local v263 = false

	if mouseY14 then
		v263 = fn61(tooltip.mouseX, tooltip.mouseY)
	end

	spinLeftTooltipState.hovered = v263

	if v263 then
		spinLeftTooltipState.rect = fn60()
	end

	local v264 = v263 and 1 or 0
	local v265 = 0.15

	if mouseY13 then
		spinLeftTooltipState.fade = 0
	elseif v264 > spinLeftTooltipState.fade then
		spinLeftTooltipState.fade = math.min(1, spinLeftTooltipState.fade + (a1 or 0) / v265)
	elseif v264 < spinLeftTooltipState.fade then
		spinLeftTooltipState.fade = math.max(0, spinLeftTooltipState.fade - (a1 or 0) / v265)
	end

	if spinLeftTooltipState.fade <= 0 then
		spinLeftTooltipState.rect = nil
	end

	ui.coreScrollTooltipState = ui.coreScrollTooltipState or {
		fade = 0,
		hovered = false
	}

	local coreScrollTooltipState = ui.coreScrollTooltipState
	local mouseY15 = tooltip and tooltip.mouseX and tooltip.mouseY and fn54(tooltip.mouseX, tooltip.mouseY)
	local mouseY16 = not v38 and not mouseY15 and (not ui or not ui._deferredCoreSelect) and tooltip and tooltip.mouseX and tooltip.mouseY
	local v266 = false

	if mouseY16 then
		v266 = fn67(tooltip.mouseX, tooltip.mouseY)
	end

	coreScrollTooltipState.hovered = v266

	if v266 then
		coreScrollTooltipState.rect = fn63()
	end

	local v267 = v266 and 1 or 0
	local v268 = 0.15

	if mouseY15 then
		coreScrollTooltipState.fade = 0
	elseif v267 > coreScrollTooltipState.fade then
		coreScrollTooltipState.fade = math.min(1, coreScrollTooltipState.fade + (a1 or 0) / v268)
	elseif v267 < coreScrollTooltipState.fade then
		coreScrollTooltipState.fade = math.max(0, coreScrollTooltipState.fade - (a1 or 0) / v268)
	end

	if coreScrollTooltipState.fade <= 0 then
		coreScrollTooltipState.rect = nil
	end

	ui.symbolOddsTooltipState = ui.symbolOddsTooltipState or {
		fade = 0,
		hovered = false
	}

	local symbolOddsTooltipState = ui.symbolOddsTooltipState
	local oddsAttention = ui and ui.monster and ui.monster.oddsAttention or {}
	local active11 = slot and slot.spin and slot.spin.active or slot and slot.result and slot.result.winSeq and slot.result.winSeq.active or slot and slot.result and slot.result.highlightActive
	local mouseY17 = tooltip and tooltip.mouseX and tooltip.mouseY and fn54(tooltip.mouseX, tooltip.mouseY)
	local v269 = not v38 and not mouseY17 and not active11 and ui._monsterHeadHovered == true

	symbolOddsTooltipState.hovered = v269

	if v269 and tooltip and tooltip.mouseX and tooltip.mouseY then
		symbolOddsTooltipState.cursor = {
			x = tooltip.mouseX,
			y = tooltip.mouseY
		}
	end

	local v270 = v269 and 1 or 0
	local v271 = 0.15

	if mouseY17 then
		symbolOddsTooltipState.fade = 0
	elseif v270 > symbolOddsTooltipState.fade then
		symbolOddsTooltipState.fade = math.min(1, symbolOddsTooltipState.fade + (a1 or 0) / v271)
	elseif v270 < symbolOddsTooltipState.fade then
		symbolOddsTooltipState.fade = math.max(0, symbolOddsTooltipState.fade - (a1 or 0) / v271)
	end

	if symbolOddsTooltipState.fade <= 0 then
		symbolOddsTooltipState.cursor = nil
	end

	local v272 = fn72(fn71())

	if symbolOddsTooltipState.oddsFingerprint == nil then
		symbolOddsTooltipState.oddsFingerprint = v272
	elseif symbolOddsTooltipState.oddsFingerprint ~= v272 then
		symbolOddsTooltipState.oddsFingerprint = v272

		if not v269 then
			symbolOddsTooltipState.attentionT = 0
			symbolOddsTooltipState.attentionDur = math.max(0.01, tonumber(oddsAttention.duration) or 2.8)
		end
	end

	if v269 then
		symbolOddsTooltipState.attentionT = nil
	elseif symbolOddsTooltipState.attentionT and not active11 then
		symbolOddsTooltipState.attentionT = (tonumber(symbolOddsTooltipState.attentionT) or 0) + (a1 or 0)

		if symbolOddsTooltipState.attentionT >= (tonumber(symbolOddsTooltipState.attentionDur) or 2.8) then
			symbolOddsTooltipState.attentionT = nil
		end
	end

	local v273 = false

	if battlefield and battlefield.mode ~= "battle" and not battlefield.classSelect and tooltip and tooltip.candidate and tooltip.candidate.kind == "roster" and tooltip.candidate.ref then
		v273 = true
	end

	local infoOverlay = ui and ui.infoOverlay or {}
	local infoOverlayState = ui and ui.infoOverlayState

	if infoOverlayState and infoOverlay then
		local visibleY3 = v273 and (infoOverlay.visibleY or 0) or infoOverlay.hiddenY or -(ui.virtual and ui.virtual.H or 128)
		local v274 = infoOverlay.spring and infoOverlay.spring.k or 90
		local damping3 = infoOverlay.spring and infoOverlay.spring.damping or 12
		local maxVel3 = infoOverlay.spring and infoOverlay.spring.maxVel or 2000
		local v275 = infoOverlayState.y or 0
		local v276 = infoOverlayState.v or 0
		local v277 = v276 + ((visibleY3 - v275) * v274 - damping3 * v276) * (a1 or 0)

		if maxVel3 and maxVel3 > 0 then
			if maxVel3 < v277 then
				v277 = maxVel3
			elseif v277 < -maxVel3 then
				v277 = -maxVel3
			end
		end

		local v278 = v275 + v277 * (a1 or 0)
		local snapEps3 = infoOverlay.snapEps or 0.5

		if math.abs(v277) < 0.02 and snapEps3 > math.abs(visibleY3 - v278) then
			v278 = visibleY3
			v277 = 0
		end

		infoOverlayState.y = v278
		infoOverlayState.v = v277
	end

	local shopMode = not v38 and ui and ui._itemHoverDef and (not ui or not ui._shopMode) and true or false
	local itemInfoOverlay = ui and ui.itemInfoOverlay or {}
	local itemInfoOverlayState = ui and ui.itemInfoOverlayState

	if itemInfoOverlayState and itemInfoOverlay then
		local visibleY4 = shopMode and (itemInfoOverlay.visibleY or 0) or itemInfoOverlay.hiddenY or -(ui and ui.virtual and ui.virtual.H or 128)
		local v279 = itemInfoOverlay.spring and itemInfoOverlay.spring.k or 90
		local damping4 = itemInfoOverlay.spring and itemInfoOverlay.spring.damping or 14
		local maxVel4 = itemInfoOverlay.spring and itemInfoOverlay.spring.maxVel or 2000
		local v280 = itemInfoOverlayState.y or 0
		local v281 = itemInfoOverlayState.v or 0
		local v282 = v281 + ((visibleY4 - v280) * v279 - damping4 * v281) * (a1 or 0)

		if maxVel4 and maxVel4 > 0 then
			if maxVel4 < v282 then
				v282 = maxVel4
			elseif v282 < -maxVel4 then
				v282 = -maxVel4
			end
		end

		local v283 = v280 + v282 * (a1 or 0)
		local snapEps4 = itemInfoOverlay.snapEps or 0.5

		if math.abs(v282) < 0.02 and snapEps4 > math.abs(visibleY4 - v283) then
			v283 = visibleY4
			v282 = 0
		end

		itemInfoOverlayState.y = v283
		itemInfoOverlayState.v = v282
	end

	local v284 = (ui and ui._shopMode) == true
	local v285, v286 = ui and ui.shopOverlay or {}, ui and ui.infoOverlay or {}
	local shopOverlayState = ui and ui.shopOverlayState

	if shopOverlayState and v285 then
		local v287 = v285.visibleY ~= nil and v285.visibleY or v286.visibleY or 0
		local v288 = v285.hiddenY ~= nil and v285.hiddenY or v286.hiddenY or -(ui.virtual and ui.virtual.H or 128)
		local v289 = v284 and v287 or v288
		local v290 = shopOverlayState.y or v288
		local v291 = shopOverlayState.v or 0
		local speedInPx = v285.speedInPx or nil
		local speedOutPx = v285.speedOutPx or nil

		if not speedInPx and not speedOutPx then
			local v292 = v285.spring and v285.spring.k or v286.spring and v286.spring.k or 90
			local damping5 = v285.spring and v285.spring.damping or v286.spring and v286.spring.damping or 12
			local maxVel5 = v285.spring and v285.spring.maxVel or v286.spring and v286.spring.maxVel or 2000

			v291 = v291 + ((v289 - v290) * v292 - damping5 * v291) * (a1 or 0)

			if maxVel5 and maxVel5 > 0 then
				if maxVel5 < v291 then
					v291 = maxVel5
				elseif v291 < -maxVel5 then
					v291 = -maxVel5
				end
			end

			v290 = v290 + v291 * (a1 or 0)

			local snapEps5 = v285.snapEps or v286.snapEps or 0.5

			if math.abs(v291) < 0.02 and snapEps5 > math.abs(v289 - v290) then
				v290 = v289
				v291 = 0
			end
		else
			local v293 = v284 and (speedInPx or speedOutPx or 1200) or speedOutPx or speedInPx or 1200
			local v294 = v290 < v289 and 1 or -1
			local v295 = v290 + v293 * (a1 or 0) * v294

			if v294 > 0 and v289 < v295 or v294 < 0 and v295 < v289 then
				v295 = v289
			end

			v290 = v295
			v291 = 0
		end

		shopOverlayState.y, shopOverlayState.v = v290, v291
	end

	local pauseOverlay3 = ui and ui.pauseOverlay or {}
	local pauseOverlayState3 = ui and ui.pauseOverlayState

	if pauseOverlayState3 and pauseOverlay3 then
		local visibleY5 = pauseOverlayState3.active and not pauseOverlayState3.codexOpen and (pauseOverlay3.visibleY or 0) or pauseOverlay3.hiddenY or -(ui.virtual and ui.virtual.H or 128)
		local v296 = pauseOverlay3.spring and pauseOverlay3.spring.k or 90
		local damping6 = pauseOverlay3.spring and pauseOverlay3.spring.damping or 12
		local maxVel6 = pauseOverlay3.spring and pauseOverlay3.spring.maxVel or 2000
		local v297 = pauseOverlayState3.y or 0
		local v298 = pauseOverlayState3.v or 0
		local v299 = v298 + ((visibleY5 - v297) * v296 - damping6 * v298) * (a1 or 0)

		if maxVel6 and maxVel6 > 0 then
			if maxVel6 < v299 then
				v299 = maxVel6
			elseif v299 < -maxVel6 then
				v299 = -maxVel6
			end
		end

		local v300 = v297 + v299 * (a1 or 0)
		local snapEps6 = pauseOverlay3.snapEps or 0.5

		if math.abs(v299) < 0.02 and snapEps6 > math.abs(visibleY5 - v300) then
			v300 = visibleY5
			v299 = 0
		end

		pauseOverlayState3.y = v300
		pauseOverlayState3.v = v299
	end

	local jackpotBannerState3 = ui.jackpotBannerState
	local jackpotBanner = ui.jackpotBanner or {}

	if jackpotBannerState3 and jackpotBannerState3.active then
		jackpotBannerState3.t = (jackpotBannerState3.t or 0) + (a1 or 0)

		if (jackpotBanner.fadeInSec or 0.2) + (jackpotBanner.holdSec or 1) + (jackpotBanner.fadeOutSec or 0.5) <= jackpotBannerState3.t then
			jackpotBannerState3.active = false
		end
	end

	if battlefield and battlefield._readyClickCooldown and battlefield._readyClickCooldown > 0 then
		battlefield._readyClickCooldown = math.max(0, (battlefield._readyClickCooldown or 0) - (a1 or 0))
	end

	if battlefield and battlefield._absorbToggleCooldown and battlefield._absorbToggleCooldown > 0 then
		battlefield._absorbToggleCooldown = math.max(0, (battlefield._absorbToggleCooldown or 0) - (a1 or 0))
	end

	if absorbGlowAnim.state == "fadein" then
		absorbGlowAnim.fadeT = absorbGlowAnim.fadeT + (a1 or 0)
		absorbGlowAnim.radiusT = absorbGlowAnim.radiusT + (a1 or 0)

		if absorbGlowAnim.fadeT >= absorbGlowAnim.fadeDur then
			absorbGlowAnim.state = "on"
		end
	elseif absorbGlowAnim.state == "fadeout" then
		absorbGlowAnim.fadeT = absorbGlowAnim.fadeT + (a1 or 0)
		absorbGlowAnim.radiusT = absorbGlowAnim.radiusT + (a1 or 0)

		if absorbGlowAnim.fadeT >= absorbGlowAnim.fadeDur then
			absorbGlowAnim.state = "off"
			absorbGlowAnim.active = false
		end
	end

	if phase ~= "prep" or battlefield.mode == "battle" or not not uiLocked then
		prepIdleT = 0
	else
		prepIdleT = math.min(60, (prepIdleT or 0) + a1)
	end

	local awakeningModal2 = battlefield.awakeningModal or battlefield.classSelect or battlefield.imprintModal and battlefield.imprintModal.active or ui and ui._coreSelect and ui._coreSelect.active or ui and ui.pauseOverlayState and ui.pauseOverlayState.active

	if waveTimer then
		waveTimer.disabled = fn19()
	end

	if battlefield and battlefield.mode ~= "battle" and fn110() and waveTimer and waveTimer.dur and waveTimer.dur > 0 and waveTimer.state == "countdown" then
		local appearDur = waveTimer.appearDur or 0.35

		waveTimer.appearT = math.min(appearDur, (waveTimer.appearT or 0) + a1)
	end

	if battlefield and battlefield.mode ~= "battle" and not fn110() and not awakeningModal2 and not CoreSelectFlow.hasPending(ui) and (not ui or not ui._shopMode and not ui._stoneMode) and not battlefield.gameOver and #coinPopups == 0 and (not ui or not ui._stoneActivated or not ui._stoneActivated.active) and waveTimer and waveTimer.dur and waveTimer.dur > 0 then
		if waveTimer.state == "countdown" then
			local appearDur2 = waveTimer.appearDur or 0.35

			waveTimer.appearT = math.min(appearDur2, (waveTimer.appearT or 0) + a1)

			if not waveTimer.disabled then
				waveTimer.t = (waveTimer.t or 0) + a1

				if waveTimer.t >= waveTimer.dur then
					waveTimer.state = "fading"
					waveTimer.fadeT = 0
					waveTimer.manualStart = false
				end
			end
		elseif waveTimer.state == "fading" then
			waveTimer.fadeT = (waveTimer.fadeT or 0) + a1

			if (waveTimer.fadeT or 0) >= (waveTimer.fadeDur or 0.6) then
				local active12 = slot and slot.spin and slot.spin.active
				local active13 = slot and slot.result and slot.result.winSeq and slot.result.winSeq.active

				if active12 or active13 or not __slotCanStartBattleNow() then
					pendingBattle.deferStart = true
				else
					local v301 = fn76()
					local right3 = v301 and v301.right or {
						y = 0,
						x = 0,
						w = ui.virtual.W,
						h = ui.virtual.H
					}

					if fn23(right3) then
						if ui then
							ui._coreSelectOffersCache = nil
						end

						phase = "battle"
						waveTimer.t = 0
						waveTimer.dur = fn11()
						waveTimer.fadeT = 0
						waveTimer.state = "countdown"
						waveTimer.manualStart = false
					else
						pendingBattle.deferStart = true
					end
				end
			end
		end
	end

	if ui then
		ui._waveTimer = waveTimer
		ui._promotionSelect = battlefield and battlefield.classSelect

		if ui._promotionSelect then
			ui._promotionSelect.active = true
		end
	end

	if startShake and startShake.active then
		startShake.t = (startShake.t or 0) + a1

		if (startShake.t or 0) >= (startShake.dur or 0.2) then
			startShake.active = false
		end
	end

	if ui and ui._victorySprite and ui._victorySprite.active then
		ui._victorySprite.t = ui._victorySprite.t + a1

		local victorySprite = ui.victorySprite or {}
		local originiteReward = ui._victorySprite.originiteReward

		if originiteReward then
			local rewardCountDuration = victorySprite.rewardCountDuration or 0.45
			local v302 = math.min(1, math.max(0, (ui._victorySprite.t or 0) / math.max(0.001, rewardCountDuration)))
			local firstReachBonus = math.max(tonumber(originiteReward.amount) or 0, tonumber(originiteReward.firstReachBonus) or 0)
			local v303 = math.floor(firstReachBonus * v302 + 0.5)

			if v303 > (ui._victorySprite.rewardDisplayedTick or 0) then
				ui._victorySprite.rewardDisplayedTick = v303
				ui._victorySprite.rewardTickImpactT = ui._victorySprite.t
				ui._victorySprite.rewardTickSerial = (ui._victorySprite.rewardTickSerial or 0) + 1

				local rewardTickSoundT = ui._victorySprite.rewardTickSoundT or -10

				if ui._victorySprite.t - rewardTickSoundT >= 0.035 or v302 >= 1 then
					local buttonHover = loadedAssets and loadedAssets.audio and loadedAssets.audio.buttonHover

					if buttonHover and buttonHover.clone then
						ui._victorySprite.rewardTickSounds = ui._victorySprite.rewardTickSounds or {}

						local rewardTickSounds = ui._victorySprite.rewardTickSounds
						local v304

						for i25, rewardTickSound in ipairs(rewardTickSounds) do
							if rewardTickSound and rewardTickSound.isPlaying and not rewardTickSound:isPlaying() then
								v304 = rewardTickSound

								break
							end
						end

						if not v304 and #rewardTickSounds < 4 then
							v304 = buttonHover:clone()
							rewardTickSounds[#rewardTickSounds + 1] = v304
						end

						if v304 then
							local sfxVolume = ui.menuSettings and ui.menuSettings.sfxVolume or 1

							if v304.setVolume then
								v304:setVolume(sfxVolume * 0.28)
							end

							if v304.setPitch then
								v304:setPitch(1.15 + 0.18 * v302 + 0.03 * ((ui._victorySprite.rewardTickSerial or 0) % 2))
							end

							v304:play()
						end
					end

					ui._victorySprite.rewardTickSoundT = ui._victorySprite.t
				end
			end
		end

		if (ui._victorySprite.dur or victorySprite.dur or 2) <= ui._victorySprite.t then
			ui._victorySprite.active = false
		end
	end

	if ui and ui._defeatSprite and ui._defeatSprite.active then
		ui._defeatSprite.t = ui._defeatSprite.t + a1

		local defeatSprite = ui.defeatSprite or {}

		if (ui._defeatSprite.dur or defeatSprite.dur or 2) <= ui._defeatSprite.t then
			ui._defeatSprite.active = false
		end
	end
end

function love.wheelmoved(a1, a2)
	if StartupSplash and StartupSplash.isActive and StartupSplash.isActive() then
		return
	end

	if package.loaded["src.ui.ranking"] and package.loaded["src.ui.ranking"].wheelmoved(a1, a2) then
		return
	end

	if package.loaded["src.ui.achievements"] and package.loaded["src.ui.achievements"].wheelmoved(a1, a2) then
		return
	end

	if Mainmenu and Mainmenu.collectionWheel and Mainmenu.collectionWheel(a1, a2) then
		return
	end

	if phase == "upgrade" then
		local mouseX, mouseY = love.mouse.getPosition()
		local vx, vy = toVirtual(mouseX, mouseY)

		if Upgrade and Upgrade.wheelmoved then
			Upgrade.wheelmoved(a1, a2, vx, vy)
		end

		return
	end

	local menuSettingsOverlayState = ui and ui.menuSettingsOverlayState

	if phase == "menu" and menuSettingsOverlayState and menuSettingsOverlayState.open == true then
		fn103(menuSettingsOverlayState, a2, 24)

		return
	end

	local pauseOverlayState = ui and ui.pauseOverlayState

	if pauseOverlayState and pauseOverlayState.active == true and pauseOverlayState.settingsMode == true then
		fn103(pauseOverlayState, a2, 24)

		return
	end

	if battlefield and battlefield.awakeningModal then
		return
	end

	if _G.Render2 and _G.Render2.handleDpsWheel and lastLayout and lastLayout.right and _G.Render2.handleDpsWheel(ui, lastLayout.right, loadedAssets, battlefield, ui and ui.tooltip and ui.tooltip.mouseX, ui and ui.tooltip and ui.tooltip.mouseY, a2) then
		return
	end

	if _G.Render2 and _G.Render2.handleSynergyWheel and lastLayout and lastLayout.right and _G.Render2.handleSynergyWheel(ui, lastLayout.right, loadedAssets, battlefield, ui and ui.tooltip and ui.tooltip.mouseX, ui and ui.tooltip and ui.tooltip.mouseY, a2) then
		return
	end

	if not fn112() then
		if Tutorial and (Tutorial.isActive and Tutorial.isActive() or Tutorial.isPending and Tutorial.isPending()) then
			return
		end

		if fn110() then
			return
		end
	end

	if ui and ui.pauseOverlayState and ui.pauseOverlayState.active then
		return
	end

	if ui and ui._stoneActivated and ui._stoneActivated.active then
		return
	end

	if uiLocked then
		return
	end

	if not ui or not tooltip or not battlefield then
		return
	end

	if not battlefield.classSelect and Render.handleItemDescriptionWheel(ui, a2) then
		return
	end

	if battlefield.mode == "battle" or battlefield.classSelect then
		return
	end

	do return end

	local candidate = tooltip and tooltip.candidate

	if not candidate or candidate.kind ~= "roster" or not candidate.ref then
		return
	end

	local ref = candidate.ref
	local v1 = {
		"가까운",
		"먼",
		"약한",
		"강한"
	}

	if not ref.attackTarget or type(ref.attackTarget) ~= "string" then
		ref.attackTarget = "가까운"
		ref._uiAttackTargetDisplay = ref.attackTarget
	end

	local v2 = 1

	for i, item in ipairs(v1) do
		if item == ref.attackTarget then
			v2 = i

			break
		end
	end

	local v3 = 0

	if a2 and a2 ~= 0 then
		v3 = -math.floor(a2)
	end

	if a1 and a1 ~= 0 and v3 == 0 then
		v3 = -math.floor(a1)
	end

	if v3 == 0 then
		return
	end

	local count = #v1

	ref.attackTarget = v1[(v2 - 1 + v3) % count + 1]
	ref._uiAttackTargetDisplay = ref.attackTarget
end

function love.mousepressed(a1, a2, a3)
	if StartupSplash and StartupSplash.isActive and StartupSplash.isActive() then
		return
	end

	if a3 == 2 and ui and ui.tooltip then
		ui.tooltip._macRightPress = nil
	end

	if Controller and not Controller.isSynthesizing() then
		if Controller.mousepressed(a1, a2, a3) then
			return
		end

		Controller.realMouseUsed()
	end

	local vx, vy = toVirtual(a1, a2)

	local webPauseRect = webMenu.pauseRect(ui, battlefield, phase, Tutorial, Mainmenu)
	if a3 == 1 and webPauseRect and vx >= webPauseRect.x and vx <= webPauseRect.x + webPauseRect.w
		and vy >= webPauseRect.y and vy <= webPauseRect.y + webPauseRect.h then
		love.keypressed("escape")
		return
	end

	if phase ~= "menu" and Mainmenu and Mainmenu.collection and Mainmenu.collection.isOpen() then
		Mainmenu.collection.mousepressed(vx, vy, a3)

		return
	end

	if phase == "upgrade" then
		if Upgrade.mousepressed then
			local v1 = Upgrade.mousepressed(vx, vy, a3)

			if v1 == "back" then
				if not upgradeTransition.active then
					fn24(ui)

					upgradeTransition.state = "out"
					upgradeTransition.active = true
					upgradeTransition.t = 0
				end
			elseif v1 and v1.action == "add_originite" then
				Mainmenu.addOriginite(v1.amount)
			end
		end

		return
	end

	if ui and ui._stoneActivated and ui._stoneActivated.active and (not battlefield or not battlefield.gameOver) and not fn112() and (not battlefield or not battlefield.classSelect and not battlefield.awakeningModal and (not battlefield.imprintModal or not battlefield.imprintModal.active)) and (a3 ~= 1 or not fn55(vx, vy)) then
		return
	end

	if ui and ui.slot and ui.slot.crookedFangSwap and ui.slot.crookedFangSwap.active then
		return
	end

	if ui and ui.slot and ui.slot.tricksterCubeTurn and ui.slot.tricksterCubeTurn.active then
		return
	end

	if not battlefield or not battlefield.classSelect and not battlefield.awakeningModal then
		if handleLuckyNailGridClick(vx, vy, a3) then
			return
		end

		if handleTricksterCubeGridClick(vx, vy, a3) then
			return
		end

		if handleCrookedFangGridClick(vx, vy, a3) then
			return
		end

		if fn88(vx, vy, a3) then
			return
		end

		if handleOldCrownGridClick(vx, vy, a3) then
			return
		end

		if __slotBlastClick and __slotBlastClick(vx, vy, a3) then
			return
		end

		if require("src.ui.flow").echo_shell.click(ui, vx, vy, a3, __slotEchoShellContext()) then
			playButtonClickSound()

			return
		end

		if handleManualCoreInventoryRightClick(vx, vy, a3) then
			return
		end

		if ui and ui._manualCoreTargetingKey then
			ui._manualCoreTargetingKey = nil

			playButtonClickSound()

			return
		end
	end

	local v6 = fn112()

	if not v6 and Tutorial and Tutorial.isActive and Tutorial.isActive() then
		local v7 = Tutorial.mousepressed and Tutorial.mousepressed(vx, vy, a3, ui) or "blocked"

		if v7 == "start" or v7 == "skip" then
			playButtonClickSound()
		end

		if v7 == "skip" then
			fn109()
		end

		return
	end

	if not v6 and Tutorial and Tutorial.isPending and Tutorial.isPending() then
		return
	end

	if not v6 and fn110() then
		local v8 = Tutorial and Tutorial.canContinueFromWin and Tutorial.canContinueFromWin()
		local v9 = Tutorial and Tutorial.isBattleReadyStep and Tutorial.isBattleReadyStep()
		local v10 = Tutorial and Tutorial.isFinalReadyStep and Tutorial.isFinalReadyStep()
		local v11 = Tutorial and Tutorial.isPositionStep and Tutorial.isPositionStep()
		local v12 = Tutorial and Tutorial.isNudgeActionStep and Tutorial.isNudgeActionStep()
		local v13 = Tutorial and Tutorial.isAbsorbButtonStep and Tutorial.isAbsorbButtonStep()
		local v14 = Tutorial and Tutorial.isAbsorbDragStep and Tutorial.isAbsorbDragStep()
		local v15 = Tutorial and Tutorial.isFreeAbsorbStep and Tutorial.isFreeAbsorbStep()
		local v16 = Tutorial and Tutorial.isAbsorbModalStep and Tutorial.isAbsorbModalStep()
		local v17 = Tutorial and Tutorial.isImprintInspectStep and Tutorial.isImprintInspectStep()
		local v18 = Tutorial and Tutorial.isCoreSelectStep and Tutorial.isCoreSelectStep()
		local v19 = Tutorial and Tutorial.isClassSkillHoverStep and Tutorial.isClassSkillHoverStep()
		local v20 = Tutorial and Tutorial.isClassChooseStep and Tutorial.isClassChooseStep()
		local v21 = Tutorial and Tutorial.isShopIntroStep and Tutorial.isShopIntroStep()
		local v22 = Tutorial and Tutorial.isShopBuyStep and Tutorial.isShopBuyStep()
		local v23 = Tutorial and Tutorial.isShopReturnStep and Tutorial.isShopReturnStep()

		if v8 and a3 == 1 then
			local v24 = Tutorial.continueFromWin and Tutorial.continueFromWin()

			if v24 then
				playButtonClickSound()
			end

			if v24 == "complete" then
				fn109()
			end

			return
		elseif v18 then
			-- block empty
		elseif v19 then
			return
		elseif v20 then
			-- block empty
		elseif v21 then
			if not (Tutorial and Tutorial.hitTestShopIntro and Tutorial.hitTestShopIntro(ui, lastLayout, vx, vy)) then
				return
			end
		elseif v22 then
			if not (Tutorial and Tutorial.hitTestShopBuy and Tutorial.hitTestShopBuy(ui, vx, vy)) then
				return
			end
		elseif v23 then
			if not (Tutorial and Tutorial.hitTestBattlefieldReturn and Tutorial.hitTestBattlefieldReturn(ui, lastLayout, vx, vy)) then
				return
			end
		elseif v10 then
			local v25 = Tutorial.hitTestBattleReady and Tutorial.hitTestBattleReady(ui, lastLayout, vx, vy)

			v25 = v25 or Render and Render.hitTestReadyIcon and lastLayout and lastLayout.right and Render.hitTestReadyIcon(ui, lastLayout.right, battlefield, loadedAssets, vx, vy)

			local candidate = tooltip and tooltip.candidate
			local v26 = candidate and candidate.kind == "roster" and candidate.ref

			if s34(vx, vy) or s35(vx, vy) then
				return
			end

			if not v25 and not v26 then
				if tooltip and tooltip.mousepressed then
					tooltip:mousepressed(vx, vy, a3)
				end

				return
			end
		elseif v9 then
			local v27 = Tutorial.hitTestBattleReady and Tutorial.hitTestBattleReady(ui, lastLayout, vx, vy)

			v27 = v27 or Render and Render.hitTestReadyIcon and lastLayout and lastLayout.right and Render.hitTestReadyIcon(ui, lastLayout.right, battlefield, loadedAssets, vx, vy)

			if not v27 then
				return
			end
		elseif v11 then
			local candidate2 = tooltip and tooltip.candidate
			local v28 = candidate2 and candidate2.kind == "roster" and candidate2.ref or nil

			if not v28 or not Tutorial.isTutorialRosterUnit or not Tutorial.isTutorialRosterUnit(v28) then
				return
			end
		elseif v12 then
			if a3 ~= 1 or not fn56(vx, vy, 2) then
				return
			end
		elseif v13 then
			local v29 = s34(vx, vy) or s35(vx, vy)

			if a3 ~= 1 or not v29 then
				return
			end
		elseif v14 then
			local candidate3 = tooltip and tooltip.candidate
			local v30 = candidate3 and candidate3.kind == "roster" and candidate3.ref or nil

			if a3 ~= 1 or not v30 or not Tutorial.isAllowedAbsorbVictim or not Tutorial.isAllowedAbsorbVictim(v30) then
				return
			end
		elseif v15 then
			if s34(vx, vy) or s35(vx, vy) then
				return
			end
		elseif v16 then
			-- block empty
		elseif v17 then
			if webMenu.enabled and a3 == 1 then
				local hit = tooltip and tooltip:probeUnit(battlefield, vx, vy)

				if hit and hit.kind == "roster" and Tutorial.isArcherUnit(hit.ref) then
					tooltip:pinHoveredUnit(battlefield, hit)
				end

				return
			end

			local candidate4 = tooltip and tooltip.candidate
			local v31 = candidate4 and candidate4.kind == "roster" and candidate4.ref or nil

			if a3 ~= 2 or not v31 or not Tutorial.isArcherUnit or not Tutorial.isArcherUnit(v31) then
				return
			end
		elseif not fn55(vx, vy) or not fn111() then
			return
		end
	end

	if not uiLocked and not v6 and require("src.ui.flow").awakening.pickerClick(ui, battlefield, vx, vy, a3) then
		return
	end

	if not uiLocked and not v6 and (phase == "spin" or phase == "prep" or phase == "battle") and require("src.ui.flow").sandbox_slot.click(ui, battlefield, slot, vx, vy, a3) then
		return
	end

	if a3 == 1 and not v6 and _G.Render2 and _G.Render2.sideTabHolds and _G.Render2.sideTabHolds(ui, vx, vy) then
		return
	end

	if a3 == 1 and not v6 and Render and Render.hitTestCodexSection and lastLayout and lastLayout.right and Render.hitTestCodexSection(ui, lastLayout.right, loadedAssets, vx, vy) then
		if __slotOpenCodexInGame() then
			playButtonClickSound()
		end

		return
	end

	if require("src.ui.flow").awakening.click(ui, battlefield, vx, vy, a3) then
		return
	end

	if battlefield and battlefield.classSelect and not v6 then
		if (not ui or not ui._stoneActivated or not ui._stoneActivated.active) and _G.Render2 and _G.Render2.handleClassSelectionSideWindowClick and lastLayout and lastLayout.right then
			local v32, v33 = _G.Render2.handleClassSelectionSideWindowClick(ui, lastLayout.right, loadedAssets, battlefield, vx, vy, a3)

			if v32 then
				if v33 then
					playButtonClickSound()
				end

				return
			end
		end

		if ui and (not ui._stoneActivated or not ui._stoneActivated.active) and ui.tooltip and ui.tooltip.factionMousepressed and ui.tooltip:factionMousepressed(vx, vy, a3, battlefield) then
			return
		end

		if battlefield.handleClick and lastLayout and lastLayout.right then
			battlefield:handleClick(vx, vy, lastLayout.right, a3)
		end

		return
	end

	if ui and ui.tooltip and ui.tooltip.mousepressed and ui.tooltip:mousepressed(vx, vy, a3) == true then
		return
	end

	if battlefield and battlefield.imprintModal and battlefield.imprintModal.active and (not ui or not ui.pauseOverlayState or not ui.pauseOverlayState.active) then
		return
	end

	if menuPlayTransition.active then
		return
	end

	local v34 = __slotGetCurrentCreditsBackgroundRect and __slotGetCurrentCreditsBackgroundRect(ui, loadedAssets)

	if v34 and __slotHandleCreditsTextEditorMousePressed and __slotHandleCreditsTextEditorMousePressed(ui, v34.img, v34.x, v34.y, v34.scale, vx, vy, a3) then
		playButtonClickSound()

		return
	end

	if a3 == 1 and _G.Render2 and _G.Render2.handleDpsSandboxTuningMousePressed and lastLayout and lastLayout.right and _G.Render2.handleDpsSandboxTuningMousePressed(ui, lastLayout.right, loadedAssets, battlefield, vx, vy, a3) then
		playButtonClickSound()

		return
	end

	if a3 == 1 and _G.Render2 and _G.Render2.handleDpsTabClick and lastLayout and lastLayout.right and _G.Render2.handleDpsTabClick(ui, lastLayout.right, loadedAssets, battlefield, vx, vy) then
		playButtonClickSound()

		return
	end

	if a3 == 1 and _G.Render2 and _G.Render2.hitTestDpsSlotList and lastLayout and lastLayout.right and _G.Render2.hitTestDpsSlotList(ui, lastLayout.right, loadedAssets, battlefield, vx, vy) then
		return
	end

	if a3 == 1 and _G.Render2 and _G.Render2.hitTestSynergyButton and lastLayout and lastLayout.right and _G.Render2.hitTestSynergyButton(ui, lastLayout.right, loadedAssets, vx, vy, battlefield) then
		if _G.Render2.toggleSynergyWindow and _G.Render2.toggleSynergyWindow(ui, battlefield) and _G.Render2.noteSideTabPress then
			_G.Render2.noteSideTabPress(ui, lastLayout.right, loadedAssets, "synergy")
		end

		playButtonClickSound()

		return
	end

	if a3 == 1 and _G.Render2 and _G.Render2.hitTestDpsButton and lastLayout and lastLayout.right and _G.Render2.hitTestDpsButton(ui, lastLayout.right, loadedAssets, vx, vy, battlefield) then
		if _G.Render2.toggleDpsWindow and _G.Render2.toggleDpsWindow(ui, battlefield) and _G.Render2.noteSideTabPress then
			_G.Render2.noteSideTabPress(ui, lastLayout.right, loadedAssets, "dps")
		end

		playButtonClickSound()

		return
	end

	if battlefield and battlefield.gameOver and ui then
		if ui.pendingGameOverAction then
			return
		end

		if not ui.gameOverButtons then
			battlefield.gameOverT = math.max(battlefield.gameOverT or 0, Render and Render.gameOverRevealSec or 2.5)

			return
		end

		if package.loaded["src.ui.ranking"] and package.loaded["src.ui.ranking"].isOpen() then
			package.loaded["src.ui.ranking"].mousepressed(vx, vy, a3)

			return
		end

		local replay = ui.gameOverButtons.replay
		local upgrade = ui.gameOverButtons.upgrade
		local main = ui.gameOverButtons.main

		local function fn122(rect)
			return vx >= rect.x and vx < rect.x + rect.w and vy >= rect.y and vy < rect.y + rect.h
		end

		if ui.gameOverButtons.rank and fn122(ui.gameOverButtons.rank) then
			playButtonClickSound()

			if ui.gameOverButtonState and ui.gameOverButtonState.rank then
				ui.gameOverButtonState.rank.pressed = true
			end

			ui.pendingGameOverAction = "ranking"
			ui.pendingGameOverTimer = 0.15

			return
		end

		if ui.gameOverButtons.rankLine and fn122(ui.gameOverButtons.rankLine) then
			playButtonClickSound()
			require("src.ui.ranking").openResult(battlefield)

			return
		end

		if replay and fn122(replay) then
			if ui.gameOverButtonState and ui.gameOverButtonState.replay then
				ui.gameOverButtonState.replay.pressed = true
			end

			ui.pendingGameOverAction = "restart"
			ui.pendingGameOverTimer = 0.15

			return
		end

		if upgrade and fn122(upgrade) then
			if ui.gameOverButtonState and ui.gameOverButtonState.upgrade then
				ui.gameOverButtonState.upgrade.pressed = true
			end

			ui.pendingGameOverAction = "upgrade"
			ui.pendingGameOverTimer = 0.15
			ui._pendingGameOverUpgradeCenter = {
				x = upgrade.x + upgrade.w / 2,
				y = upgrade.y + upgrade.h / 2
			}

			return
		end

		if main and fn122(main) then
			if ui.gameOverButtonState and ui.gameOverButtonState.main then
				ui.gameOverButtonState.main.pressed = true
			end

			ui.pendingGameOverAction = "menu"
			ui.pendingGameOverTimer = 0.15

			return
		end

		return
	end

	if phase == "menu" then
		if (ui and ui.menuSettingsOverlayState and ui.menuSettingsOverlayState.open) == true then
			if Mainmenu and Mainmenu.exitConfirm and Mainmenu.exitConfirm.active then
				local v35 = Mainmenu.mousepressed(vx, vy, a3)

				if v35 == "resetsave" then
					if fn97() then
						ui.menuSettingsOverlayState.open = false

						if Tutorial and Tutorial.stop then
							Tutorial.stop(ui)
						end

						phase = "menu"

						restartGameSession()

						phase = "menu"

						Mainmenu.resetLogoAnim()

						if Mainmenu and Mainmenu.resetMenuState then
							Mainmenu.resetMenuState(ui)
						end
					end
				elseif v35 == "exit" then
					love.event.quit()
				end

				return
			end

			menuSettingsOverlayMousepressed(vx, vy, a3)

			return
		end

		local v36 = Mainmenu.mousepressed(vx, vy, a3)

		if v36 == "play" or type(v36) == "table" and (v36.type == "play" or v36.type == "continue") then
			local v37 = 1
			local v38 = 1
			local v39 = false

			if type(v36) == "table" then
				v37 = tonumber(v36.stage or 1) or 1
				v38 = tonumber(v36.difficulty or 1) or 1
				v39 = v36.type == "continue"
			end

			startMenuPlayTransition(v37, v38, {
				resume = v39,
				machine = type(v36) == "table" and v36.machine or nil,
				endless = type(v36) == "table" and v36.endless == true or nil
			})
		elseif v36 == "upgrade" then
			print("Upgrade clicked")
		elseif v36 == "collection" then
			print("Collection clicked")
		elseif v36 == "achievement" then
			require("src.ui.achievements").open()
		elseif v36 == "settings" then
			openMenuSettingsOverlay()
		elseif v36 == "exit" then
			love.event.quit()
		elseif v36 == "resetsave" and fn97() then
			if ui and ui.menuSettingsOverlayState then
				ui.menuSettingsOverlayState.open = false
			end

			if Tutorial and Tutorial.stop then
				Tutorial.stop(ui)
			end

			phase = "menu"

			restartGameSession()

			phase = "menu"

			Mainmenu.resetLogoAnim()

			if Mainmenu and Mainmenu.resetMenuState then
				Mainmenu.resetMenuState(ui)
			end
		end

		return
	end

	if a3 == 1 and battlefield and lastLayout and lastLayout.right and _G.__slotHitTestBattleFastForwardButton and _G.__slotHitTestBattleFastForwardButton(lastLayout.right, vx, vy) then
		local battleSpeedLevel = require("src.game.combat").battle_speed.level(battlefield)

		require("src.game.combat").battle_speed.cycle(battlefield)

		ui._battleFastForwardPressState = ui._battleFastForwardPressState or {}
		ui._battleFastForwardPressState.wasLevel = battleSpeedLevel

		local fastForwardButton = ui and ui.fastForwardButton or {}
		local pressDur = tonumber(fastForwardButton.pressDur) or 0.1

		if pressDur < 0 then
			pressDur = 0
		end

		ui._battleFastForwardPressState.untilTime = love.timer.getTime() + pressDur

		playButtonClickSound()

		return
	end

	local restartConfirm = ui and ui._restartConfirm

	if restartConfirm and restartConfirm.active then
		if a3 ~= 1 then
			return
		end

		if restartConfirm.leaving then
			local v40 = ui and ui.virtual and ui.virtual.H or 720

			if not ((restartConfirm.y or v40 + 1) >= v40 - 1) then
				return
			else
				restartConfirm.active = false
			end
		end

		local vx2, vy2 = toVirtual(a1, a2)

		local function fn123(rect)
			return rect and vx2 >= rect.x and vx2 <= rect.x + rect.w and vy2 >= rect.y and vy2 <= rect.y + rect.h
		end

		if fn123(restartConfirm.rectYes) then
			playButtonClickSound()

			restartConfirm.active = false

			if ui and ui.pauseOverlayState then
				ui.pauseOverlayState.active = false
			end

			if restartConfirm.action == "resetsave" then
				if fn97() then
					if ui and ui.menuSettingsOverlayState then
						ui.menuSettingsOverlayState.open = false
					end

					if Tutorial and Tutorial.stop then
						Tutorial.stop(ui)
					end

					phase = "menu"

					restartGameSession()

					phase = "menu"

					Mainmenu.resetLogoAnim()

					if Mainmenu and Mainmenu.resetMenuState then
						Mainmenu.resetMenuState(ui)
					end
				end
			elseif restartConfirm.action == "forfeit" then
				__slotForfeitRun()
			elseif restartConfirm.action == "mainmenu" then
				if webMenu.writable then
					print("SLOTBOUND_PAS_RETURN_TO_MENU")
					return
				end
				s11()

				if Tutorial and Tutorial.stop then
					Tutorial.stop(ui)
				end

				phase = "menu"

				restartGameSession()

				phase = "menu"

				Mainmenu.resetLogoAnim()

				if Mainmenu and Mainmenu.resetMenuState then
					Mainmenu.resetMenuState(ui)
				end
			else
				__slotSettleRunOriginite(true)

				if not __slotOpenRunPrep(true) then
					restartGameSession()
					captureRunSaveForCurrentStage()
					s11({
						captureRun = false,
						webCheckpointTracer = webMenu.writable
					})

					if Tutorial and Tutorial.beginForRun then
						Tutorial.beginForRun(battlefield and (battlefield.stage or battlefield.currentStage) or 1, battlefield and battlefield.difficulty or 1, ui)
					end
				end
			end

			return
		elseif fn123(restartConfirm.rectNo) then
			playButtonClickSound()

			restartConfirm.leaving = true
			restartConfirm.targetY = (ui and ui.virtual and ui.virtual.H or 720) + 10
			restartConfirm.rectYes, restartConfirm.rectNo = nil

			return
		else
			return
		end
	end

	local pauseOverlayState = ui and ui.pauseOverlayState

	if pauseOverlayState and pauseOverlayState.active then
		if loadedAssets and loadedAssets.audio then
			local buttonClick = loadedAssets.audio.buttonClick
		end

		if a3 ~= 1 then
			return
		end

		if pauseOverlayState.playHovered then
			playButtonClickSound()

			pauseOverlayState.active = false

			playWoodUpSound()

			pauseOverlayState.settingsMode = false
			pauseOverlayState.langDropdownOpen = false
			pauseOverlayState._settingsPending = false
			pauseOverlayState._settingsT = 0

			return
		end

		if pauseOverlayState.forfeitHovered and pauseOverlayState.forfeitShown then
			playButtonClickSound()
			__slotOpenForfeitConfirm()

			return
		end

		if pauseOverlayState.replayHovered then
			playButtonClickSound()

			local ui2 = loadedAssets and loadedAssets.ui
			local messageWindow = ui2 and ui2.messageWindow
			local v41 = messageWindow and messageWindow:getHeight() or 160
			local restartConfirm2 = ui and ui.restartConfirm or {}
			local centerY = restartConfirm2.centerY or math.floor(ui.virtual.H * (restartConfirm2.centerFracY or 0.5) + 0.5)
			local boardOffsetY = restartConfirm2.boardOffsetY or 0
			local v42 = math.floor(centerY - v41 * 0.5 + boardOffsetY + 0.5)

			ui._restartConfirm = {
				action = "restart",
				v = 0,
				active = true,
				y = ui.virtual.H + 10,
				targetY = v42,
				prompt = Language.getText("pause_restart_confirm", _G.currentGameLang or "ko")
			}

			return
		end

		if pauseOverlayState.toMainHovered then
			playButtonClickSound()

			local ui3 = loadedAssets and loadedAssets.ui
			local messageWindow2 = ui3 and ui3.messageWindow
			local v43 = messageWindow2 and messageWindow2:getHeight() or 160
			local restartConfirm3 = ui and ui.restartConfirm or {}
			local centerY2 = restartConfirm3.centerY or math.floor(ui.virtual.H * (restartConfirm3.centerFracY or 0.5) + 0.5)
			local boardOffsetY2 = restartConfirm3.boardOffsetY or 0
			local v44 = math.floor(centerY2 - v43 * 0.5 + boardOffsetY2 + 0.5)

			ui._restartConfirm = {
				action = "mainmenu",
				v = 0,
				active = true,
				y = ui.virtual.H + 10,
				targetY = v44,
				prompt = webMenu.solo and webMenu.returnWarning(Language, _G.currentGameLang)
					or Language.getText("pause_mainmenu_confirm", _G.currentGameLang or "ko")
			}

			if battlefield and battlefield.mode == "battle" and not battlefield.sandboxMode then
				ui._restartConfirm.action = "mainmenu_locked"
				ui._restartConfirm.prompt = Language.getText("pause_mainmenu_battle_locked", _G.currentGameLang or "ko")
			end

			return
		end

		if pauseOverlayState.optionHovered and not pauseOverlayState.settingsMode then
			playButtonClickSound()

			pauseOverlayState.settingsMode = true
			pauseOverlayState.langDropdownOpen = false
			pauseOverlayState._settingsPending = false
			pauseOverlayState._settingsT = 0
			pauseOverlayState.settingsPaperT = 0
			pauseOverlayState.page = nil

			return
		end

		if pauseOverlayState.settingsMode then
			local optionPaperBackground = ui and ui.pauseOverlay and ui.pauseOverlay.optionPaperBackground
			local optionPaperBackground2 = loadedAssets and loadedAssets.ui and loadedAssets.ui.optionPaperBackground

			if optionPaperBackground and optionPaperBackground2 then
				local scale = optionPaperBackground.scale or 1
				local weight = math.floor(optionPaperBackground2:getWidth() * scale + 0.5)
				local v45 = math.floor((ui.virtual.W - weight) / 2)
				local offsetY = math.floor((optionPaperBackground.offsetY or 0) + 0.5)
				local v46 = 0.08
				local v47 = 0.45
				local settingsPaperT = pauseOverlayState.settingsPaperT or 0
				local v48 = -40

				if v46 <= settingsPaperT then
					local v49 = math.min(1, (settingsPaperT - v46) / v47)

					v48 = -40 * (1 - (1 - (1 - v49) * (1 - v49) * (1 - v49)))
				end

				local v50 = math.floor((pauseOverlayState.y or 0) + 0.5)
				local v51 = offsetY + v48
				local v52 = math.floor(optionPaperBackground2:getHeight() * scale + 0.5)
				local v53, v54, v55, v56 = fn99(v45, v50 + v51, weight, v52, optionPaperBackground)
				local v57, v58, v59, v60 = fn101(v53, v54, v55, v56)
				local v61 = fn98("pause")
				local settingsScrollY = pauseOverlayState.settingsScrollY or 0

				if pauseOverlayState.langDropdownOpen == true and fn108(vx, vy, v57, v58, v59, v60, settingsScrollY, v61, pauseOverlayState) then
					return
				end

				if fn104(pauseOverlayState, v57, v58, v59, v60, vx, vy) then
					return
				end

				if fn108(vx, vy, v57, v58, v59, v60, settingsScrollY, v61, pauseOverlayState) then
					return
				end
			end
		end

		return
	end

	if a3 == 2 then
		if uiLocked then
			return
		end

		local vx3, vy3 = toVirtual(a1, a2)

		if battlefield and battlefield.sandboxMode and (not battlefield or battlefield.mode ~= "battle") then
			local spinstick = loadedAssets and loadedAssets.ui and loadedAssets.ui.spinstick

			if spinstick and lastLayout and lastLayout.slotPanel then
				local slotPanel = lastLayout.slotPanel
				local spinstick2 = ui and ui.spinstick or {}
				local v62 = slotPanel.x + slotPanel.w + (spinstick2.offsetX or 4)
				local v63 = slotPanel.y + (spinstick2.offsetY or 0)
				local v64 = math.floor(v62 + (spinShake.x or 0) + 0.5)
				local v65 = math.floor(v63 + (slotBgAnim and slotBgAnim.y or 0) + (spinShake.y or 0) + (ui and ui.slot and ui.slot.stickyOffsetY or 0) + fn46() + 0.5)
				local hitExpandPx = tonumber(spinstick2.hitExpandPx or 0) or 0
				local hitExpandX = tonumber(spinstick2.hitExpandX or hitExpandPx) or 0
				local hitExpandY = tonumber(spinstick2.hitExpandY or hitExpandPx) or 0
				local hitOffsetX = tonumber(spinstick2.hitOffsetX or 0) or 0
				local hitOffsetY = tonumber(spinstick2.hitOffsetY or 0) or 0
				local v66 = v64 + hitOffsetX
				local v67 = v65 + hitOffsetY
				local frameW = spinstick.frameW
				local frameH = spinstick.frameH
				local v68 = v66 - hitExpandX
				local v69 = v67 - hitExpandY
				local v70 = v66 + frameW + hitExpandX
				local v71 = v67 + frameH + hitExpandY

				if v68 <= vx3 and vx3 <= v70 and v69 <= vy3 and vy3 <= v71 then
					spinHitRectDrag.active = true
					spinHitRectDrag.ox = vx3 - v68
					spinHitRectDrag.oy = vy3 - v69

					return
				end
			end
		end

		if ui and ui._stoneMode then
			require("src.game.stone").rerollAt(ui, battlefield, vx3, vy3)
		end

		return
	end

	if a3 ~= 1 then
		return
	end

	if uiLocked then
		return
	end

	local vx4, vy4 = toVirtual(a1, a2)
	local active = ui and ui._coreSelect and ui._coreSelect.active
	local settingsMode = ui and ui.pauseOverlayState and ui.pauseOverlayState.settingsMode

	if ui and not active and not settingsMode then
		local itemPurchased = ui and ui._itemPurchased
		local v72 = backgroundItemPanelImage

		if itemPurchased and v72 and #itemPurchased > 0 then
			local v73 = (ui and ui.itemInventory or {}).panel or {}
			local scale2 = v73.scale or 1
			local width = v72:getWidth()
			local height = v72:getHeight()
			local v74
			local v75

			if v73.anchor == "battlefield-bottom-left" and lastLayout and lastLayout.right then
				local right = lastLayout.right

				v74 = (right.x or 0) + (v73.offsetX or 0)
				v75 = (right.y or 0) + (right.h or 0) - height * scale2 - (v73.offsetY or 0)
			elseif v73.anchor == "screen-bottom-left" and ui and ui.virtual then
				v74 = (v73.x or 0) + (v73.offsetX or 0)
				v75 = (ui.virtual.H or 0) - height * scale2 - (v73.offsetY or 0)
			else
				v74 = v73.x or 20
				v75 = v73.y or 90
			end

			local v76 = math.floor(v74 + 0.5)
			local v77 = math.floor(v75 + 0.5)
			local gapX = v73.gapX or 8
			local v78 = math.floor(width * scale2 + 0.5)
			local v79 = math.floor(v78 + gapX + 0.5)

			for i = 1, math.min(#itemPurchased, getItemInventoryCapacity()) do
				local v80 = itemPurchased[i]

				if v80 then
					local v81 = i - 1
					local v82 = (ui._itemPurchasedKeys or {})[i] or v80
					local v83 = v76 + v79 * v81
					local v84 = v77

					if v83 <= vx4 and vx4 <= v83 + width * scale2 and v84 <= vy4 and vy4 <= v84 + height * scale2 then
						local v85 = false

						if backgroundItemPanelData then
							local v86 = (vx4 - v83) / math.max(0.0001, scale2)
							local v87 = (vy4 - v84) / math.max(0.0001, scale2)

							if v86 >= 0 and v87 >= 0 and v86 < width and v87 < height then
								local pxR, pxG, pxB, pxA = backgroundItemPanelData:getPixel(math.floor(v86), math.floor(v87))

								v85 = (pxA or 0) > 0.05
							end
						else
							v85 = true
						end

						if v85 then
							if ui and ui._deleteMode then
								local v88 = math.floor(fn44(v80) * getItemRefundRate())

								jungsu = (jungsu or 0) + v88
								ui.jungsuBalanceTarget = jungsu

								if v88 > 0 then
									addJungsuPopup(v88)
								end

								ui._itemDeleting = ui._itemDeleting or {}

								table.insert(ui._itemDeleting, {
									t = 0,
									dur = 0.5,
									def = v80,
									x = v83,
									y = v84,
									scale = scale2,
									lastT = love.timer.getTime()
								})

								ui._itemShift = {
									delay = 0.5,
									dur = 0.3,
									index = i,
									deletedType = v80.type,
									startTime = love.timer.getTime(),
									step = v79
								}

								table.remove(itemPurchased, i)

								if ui._itemPurchasedKeys then
									table.remove(ui._itemPurchasedKeys, i)
								end

								if ui._itemHoverDef == v80 then
									ui._itemHoverDef = nil
								end

								return
							end

							local itemHoverDef = ui and ui._itemHoverDef

							if not itemHoverDef or itemHoverDef == v80 then
								local v89 = v80 and v80.id and type(v80.id) == "string" and v80.id:sub(1, 6) == "stone_"
								local v90 = battlefield and battlefield.mode == "battle"

								if ui and ui._stoneActivated and ui._stoneActivated.active then
									return
								end

								if not v89 then
									break
								end

								if v90 then
									return
								end

								local itemPanelCooldown = ui and ui._itemPanelCooldown
								local v91 = itemPanelCooldown and (itemPanelCooldown[v82] or itemPanelCooldown[v80])

								if v91 and not v91.done then
									return
								end

								local panel = ui and ui.itemInventory and ui.itemInventory.panel or {}

								if v89 then
									ui._itemPanelClickPop = ui._itemPanelClickPop or {}
									ui._itemPanelClickPop[v82] = {
										offsetY = 0,
										waitSec = 0.08,
										t = 0,
										phase = "wait"
									}
									ui._itemPanelShapeRipple = ui._itemPanelShapeRipple or {}
									ui._itemPanelShapeRipple[v82] = {
										dur = 0.55,
										t = 0
									}
									screenLineShake.active = true
									screenLineShake.t = 0
									screenLineShake.dur = 0.09
									screenLineShake.freq = 22
									screenLineShake.axis = "y"
									screenLineShake.ampPx = 0.9
									screenLineShake.x, screenLineShake.y = 0, 0

									local v92 = v80.id:sub(7)
									local Stone = require("src.game.stone")

									if not Stone.canActivate(ui, battlefield, slot) then
										return
									end

									local v93 = Stone.get(v92)
									local v94 = Stone.effectiveProbs(v93 and v93.effect and v93.effect.type == "unit_spawn_probability" and v93.effect.probabilities or nil)

									ui._stoneActivated = {
										fadeOutDur = 0.4,
										fadeInDur = 0.5,
										t = 0,
										phase = "fadein",
										active = true,
										stoneKey = v92,
										probs = v94,
										def = v80,
										panelKey = v82,
										panelConfig = panel
									}

									if slot then
										slot.forceWinOnce = true
									end

									freeSpinCredits = math.max(0, freeSpinCredits or 0) + 1

									playStoneSlotModSound()

									return
								end

								ui._itemPanelClickPop = ui._itemPanelClickPop or {}
								ui._itemPanelClickPop[v82] = {
									offsetY = 0,
									t = 0,
									phase = "up"
								}
								ui._itemPanelCooldown = ui._itemPanelCooldown or {}

								local cooldownSec = v80 and v80.cooldownSec or panel.cooldown and panel.cooldown.durSec or 3

								ui._itemPanelCooldown[v82] = {
									t = 0,
									dur = cooldownSec
								}

								local okItem, Item = pcall(require, "src.game.item")

								if okItem and Item and type(Item.activate) == "function" then
									Item.activate(v80, battlefield, ui)

									if Quest and Quest.onItemUsed then
										Quest.onItemUsed()
									end

									ui._itemPanelShapeRipple = ui._itemPanelShapeRipple or {}
									ui._itemPanelShapeRipple[v82] = {
										dur = 0.55,
										t = 0
									}
									screenLineShake.active = true
									screenLineShake.t = 0
									screenLineShake.dur = 0.09
									screenLineShake.freq = 22
									screenLineShake.axis = "y"
									screenLineShake.ampPx = 0.9
									screenLineShake.x, screenLineShake.y = 0, 0
								end

								return
							end
						end
					end
				end
			end
		end
	end

	if ui and ui._coreSelect and ui._coreSelect.active then
		if Render and Render.hitTestCoreSelectButtons then
			local v95 = Render.hitTestCoreSelectButtons(ui, loadedAssets, vx4, vy4)

			if v95 == "back" then
				if ui._coreSelect.mode ~= "detail" then
					CoreSelectFlow.defer(ui, love.timer.getTime())
				else
					ui._coreSelect._discardConfirm = nil
					ui._coreSelect.active = false
					ui._coreSelect = nil
				end

				return
			elseif v95 == "skip" then
				skipPendingCoreSelection()

				return
			elseif v95 == "reroll" then
				if Tutorial and Tutorial.isRunning and Tutorial.isRunning() then
					return
				end

				local okCores, Cores = pcall(require, "src.game.cores")

				if okCores and Cores and Cores.offer then
					local v96 = (coreSelectionsMade or 0) + 1
					local v97 = 1
					local rerollCost = ui._coreSelect.rerollCost

					if rerollCost == nil then
						rerollCost = ui._coreSelectRerollCost
					end

					if rerollCost == nil then
						rerollCost = v97
					end

					local v98 = math.max(0, math.floor(tonumber(rerollCost) or v97))
					local v99 = ui._coreSelect._usesUpgradeFreeReroll == true and (coreFreeRerollsRemaining or 0) > 0
					local paidRerollCost = math.max(0, math.floor(tonumber(ui._coreSelect._paidRerollCost or v97) or v97))

					if not v99 and v98 > (jungsu or 0) then
						ui._coreSelect._rerollDenyT = love.timer.getTime()

						return
					end

					local v100 = Cores.offer(3, v96, hasFirstCoreUncommonGuarantee(), {
						MercContract = fn13() > 0
					})
					local v101 = {
						v100[1],
						v100[2],
						v100[3]
					}
					local v102 = false

					for j = 1, 3 do
						if v101[j] then
							v102 = true

							break
						end
					end

					if not v102 then
						ui._coreSelect.active = false
						ui._coreSelect = nil
					else
						if not v99 then
							jungsu = math.max(0, (jungsu or 0) - v98)
						else
							coreFreeRerollsRemaining = math.max(0, (coreFreeRerollsRemaining or 0) - 1)
						end

						displayJungsu = jungsu
						ui.jungsuBalance = displayJungsu
						ui.jungsuBalanceTarget = jungsu
						ui._coreSelect._paidRerollCost = (v99 and paidRerollCost or v98) + 1
						ui._coreSelect._usesUpgradeFreeReroll = (coreFreeRerollsRemaining or 0) > 0
						ui._coreSelect.rerollCost = ui._coreSelect._usesUpgradeFreeReroll and 0 or ui._coreSelect._paidRerollCost
						ui._coreSelectRerollCost = ui._coreSelect._paidRerollCost
						ui._coreSelect.offers = v101

						local id = battlefield and battlefield.wave and battlefield.wave.id or 0

						ui._coreSelectOffersCache = {
							waveId = id,
							order = v96,
							offers = ui._coreSelect.offers
						}
						ui._coreSelect.startT = love.timer.getTime()
						ui._coreSelect.left = nil
						ui._coreSelect.mid = nil
						ui._coreSelect.right = nil
						ui._coreSelect._rerollDenyT = nil
					end
				end

				return
			elseif v95 == "discard" then
				local coreSelect = ui._coreSelect

				if not coreSelect or coreSelect._discardConfirm ~= true then
					if coreSelect then
						coreSelect._discardConfirm = true
						coreSelect._discardConfirmT = love.timer.getTime()
					end

					return
				end

				local offers = coreSelect and coreSelect.offers and coreSelect.offers[2]

				if offers then
					local okCores2, Cores2 = pcall(require, "src.game.cores")

					if okCores2 and Cores2 and Cores2.remove then
						local v103 = Cores2.remove(offers)

						if v103 and offers.key == "ResonoscopeChain" and slot then
							slot._resonoscopeNudgePreview = nil
						end

						if v103 and offers.key == "ReboundAxis" and ui then
							ui._reboundAxisPending = false
							ui._reboundAxisRequiredCol = nil
						end
					end

					local rarity = offers.rarity or offers.tier or nil
					local v104 = 0

					if rarity == "U" then
						v104 = 1
					elseif rarity == "R" then
						v104 = 2
					elseif rarity == "L" then
						v104 = 3
					end

					if v104 > 0 then
						jungsu = (jungsu or 0) + v104
						ui.jungsuBalanceTarget = jungsu

						if Quest and Quest.onEssenceChange then
							Quest.onEssenceChange(jungsu)
						end

						addJungsuPopup(v104)
					end
				end

				ui._coreSelect.active = false
				ui._coreSelect = nil

				return
			end
		end

		if ui._coreSelect and ui._coreSelect.mode == "detail" then
			return
		end

		if Render and Render.hitTestCoreSelectChoice then
			if slot and slot.spin and slot.spin.active or battlefield and battlefield.mode == "battle" then
				return
			end

			local v105 = Render.hitTestCoreSelectChoice(ui, loadedAssets, vx4, vy4)

			if v105 then
				local offers2 = ui._coreSelect and ui._coreSelect.offers
				local v106 = offers2 and offers2[v105]

				if v106 then
					local okCores3, Cores3 = pcall(require, "src.game.cores")

					if okCores3 and Cores3 then
						if Cores3.isOwned(v106) then
							return
						end

						local getActive = Cores3.getActive
						local v107 = getActive and getActive() or {}

						if (type(v107) == "table" and #v107 or 0) >= (ui and ui.coreCountDisplay and ui.coreCountDisplay.max or 8) then
							if ui and ui._coreSelect then
								local v108 = v105 == 1 and "left" or v105 == 2 and "mid" or "right"

								ui._coreSelect._denyShake = {
									freq = 14,
									amp = 3,
									dur = 0.35,
									which = v108,
									t0 = love.timer.getTime()
								}
							end

							return
						end

						if Cores3.select then
							local v109 = fn25()

							Cores3.select(v106, v109)

							coreSelectionsMade = (coreSelectionsMade or 0) + 1
							ui._coreSelectRerollCost = nil
						end
					end
				end

				ui._coreSelect.active = false
				ui._coreSelect = nil

				if ui then
					ui._coreSelectOffersCache = nil
				end

				if ui._coreMsg then
					ui._coreMsg.phase = "leave"
					ui._coreMsg.startT = love.timer.getTime()
				end

				fn28()

				if Tutorial and Tutorial.onCoreSelected then
					Tutorial.onCoreSelected(ui)
				end

				return
			end
		end

		return
	end

	if ui and ui._deferredCoreSelect and hitTestDeferredCoreSelectIcon(vx4, vy4) then
		if resumeDeferredCoreSelect() then
			playButtonClickSound()
		end

		return
	end

	if ui and ui._coreMsg and ui._coreMsg.phase and ui._coreMsg.phase ~= "idle" and Render and Render.hitTestCoreScroll and Render.hitTestCoreScroll(ui, loadedAssets, vx4, vy4) then
		if canOpenCoreSelectionCountdownModal() then
			fn34({
				fromCountdown = true
			})
		end

		return
	end

	local v110 = phase == "spin" or phase == "prep" or phase == "battle"
	local active2 = ui and ui._coreSelect and ui._coreSelect.active and true or false

	if fn110() and (not Tutorial or not Tutorial.isShopIntroStep or not Tutorial.isShopIntroStep()) and (not Tutorial or not Tutorial.isShopReturnStep or not Tutorial.isShopReturnStep()) then
		active2 = true
	end

	if v110 and not active2 and Render and Render.hitTestBattlefieldSectionIcons and lastLayout and lastLayout.right then
		local v111 = Render.hitTestBattlefieldSectionIcons(ui, lastLayout.right, loadedAssets, vx4, vy4)
		local v112 = battlefield and battlefield.mode == "battle" or false

		if v112 and (v111 == "shop" or v111 == "stone") then
			local battlefieldSections = ui and ui.battlefieldSections or {}
			local preBattleClickShakeCycles = battlefieldSections.preBattleClickShakeCycles or 2
			local preBattleClickShakeHz = battlefieldSections.preBattleClickShakeHz or 10

			ui._bfSecDenyShake = ui._bfSecDenyShake or {}
			ui._bfSecDenyShake[v111] = {
				t0 = love.timer.getTime(),
				dur = math.max(0.05, preBattleClickShakeCycles / math.max(0.001, preBattleClickShakeHz)),
				amp = battlefieldSections.preBattleClickShakeAmp or 2,
				freq = preBattleClickShakeHz
			}

			return
		end

		if v111 == "shop" and not v112 then
			ui._shopRefreshAnim = nil
			ui._shopMode = true
			ui._stoneMode = false

			if Tutorial and Tutorial.onShopIntroOpened then
				Tutorial.onShopIntroOpened()
			end

			if Tutorial and Tutorial.isRunning and Tutorial.isRunning() and (jungsu or 0) <= 2 then
				jungsu = 2
				displayJungsu = jungsu
				ui.jungsuBalance = displayJungsu
				ui.jungsuBalanceTarget = jungsu

				if Quest and Quest.onEssenceChange then
					Quest.onEssenceChange(jungsu)
				end
			end

			if shopkeeper then
				shopkeeper.anim = {
					frame = 1,
					phase = "play",
					t = 0
				}
			end

			if ui and ui.tooltip then
				local tooltip2 = ui.tooltip

				tooltip2.locked = false
				tooltip2.state = "IDLE"
				tooltip2.target = nil
				tooltip2.candidate = nil
				tooltip2.fade = 0
				tooltip2.pinSide = nil
				tooltip2.hoverT = 0
				tooltip2.hideT = 0
				tooltip2.crossPrevLayout = nil
				tooltip2.crossPrevInfo = nil
				tooltip2.crossT = 0
				tooltip2._predActive = false
				tooltip2._predSrcSym = nil
				tooltip2._predTarget = nil
				tooltip2._predTargetSym = nil
				tooltip2._heldRef = nil
				tooltip2._heldSym = nil
			end

			local id2 = battlefield and battlefield.wave and battlefield.wave.id or 0
			local v113 = math.max(0, math.floor((id2 - 1) / 2))
			local v114 = ui._itemOfferCycleId == v113 + 1
			local okItem2, Item2 = pcall(require, "src.game.item")
			local v115 = false

			if okItem2 and Item2 and Item2.isMaxed and ui._itemOffers then
				for k, v2 in pairs(ui._itemOffers) do
					if (not ui._itemShopPurchased or not ui._itemShopPurchased[k]) and (not Item2.isAvailableInEdition(v2) or Item2.isMaxed(v2, ui._itemPurchased) or not Item2.isAvailableForStage(v2, battlefield and (battlefield.stage or battlefield.currentStage)) and (not battlefield or not battlefield.sandboxMode or k ~= 1 or ui._sandboxForcedActiveOfferId ~= v2.id)) then
						v115 = true

						break
					end
				end
			end

			if ui._itemOfferCycleId ~= v113 and not v114 or not ui._itemOffers or v115 then
				if not okItem2 or not Item2 or not Item2.offer then
					ui._itemOffers = {}
					ui._itemOfferCycleId = v113
					ui._itemShopPurchased = {}
					ui._itemRerollCost = fn18()
				else
					local v116 = Item2.offer(3, id2, ui._itemPurchased, nil, battlefield and (battlefield.stage or battlefield.currentStage)) or {}

					ui._itemOffers = v116
					ui._sandboxForcedActiveOfferId = nil
					ui._itemOfferCycleId = v113
					ui._itemShopPurchased = {}
					ui._itemRerollCost = fn18()
				end
			end

			if Tutorial and Tutorial.prepareShopOffers then
				Tutorial.prepareShopOffers(ui)
			end

			return
		elseif v111 == "stone" and not v112 then
			if not require("src.game.stone").isSystemUnlocked(battlefield) then
				return
			end

			ui._shopMode = false
			ui._stoneMode = true

			return
		elseif v111 == "battlefield" and ui and (ui._shopMode or ui._stoneMode) and not v112 then
			ui._shopMode = false
			ui._stoneMode = false
			ui._deleteMode = false

			if Tutorial and Tutorial.onBattlefieldReturned then
				Tutorial.onBattlefieldReturned()
			end

			return
		end
	end

	if ui and ui._stoneMode and ui._stoneQuestCardHitAreas then
		for k2, v3 in pairs(ui._stoneQuestCardHitAreas) do
			if v3.canClaim and v3.stoneDef and vx4 >= v3.x and vx4 < v3.x + v3.w and vy4 >= v3.y and vy4 < v3.y + v3.h then
				if require("src.game.stone").useCard(k2, v3.stoneDef) and Tutorial and Tutorial.onBattlefieldReturned then
					Tutorial.onBattlefieldReturned()
				end

				return
			end
		end
	end

	if ui and ui._stoneMode and battlefield and battlefield.sandboxMode and ui._stoneQuestSandboxBtns then
		local Stone2 = require("src.game.stone")

		for k3, v4 in pairs(ui._stoneQuestSandboxBtns) do
			local v117 = Stone2.cardStone(ui, k3)

			if v117 then
				local key = ui._stoneQuests and ui._stoneQuests[v117.key]
				local questDef = Stone2.getQuestDef(v117.key, key)

				if questDef then
					if v4.plus then
						local plus = v4.plus

						if vx4 >= plus.x and vx4 < plus.x + plus.w and vy4 >= plus.y and vy4 < plus.y + plus.h then
							questDef.current = math.min(questDef.target, (questDef.current or 0) + 1)
							questDef.completed = questDef.current >= questDef.target

							return
						end
					end

					if v4.minus then
						local minus = v4.minus

						if vx4 >= minus.x and vx4 < minus.x + minus.w and vy4 >= minus.y and vy4 < minus.y + minus.h then
							questDef.current = math.max(0, (questDef.current or 0) - 1)
							questDef.completed = questDef.current >= questDef.target

							return
						end
					end
				end
			end
		end
	end

	if not (ui and ui._coreSelect and ui._coreSelect.active and true or false) and ui and ui._shopMode and Render and Render.hitTestItemShopSlots then
		local v118 = Render.hitTestItemShopSlots(ui, loadedAssets, vx4, vy4)

		if v118 and v118.kind == "sell" then
			local index = v118.index or 0
			local itemOffers = ui._itemOffers or {}
			local itemOffer = itemOffers[index]

			if not itemOffer then
				return
			end

			ui._itemShopPurchased = ui._itemShopPurchased or {}

			if ui._itemShopPurchased[index] then
				return
			end

			ui._itemPurchased = ui._itemPurchased or {}

			local v119

			for i2, item in ipairs(ui._itemPurchased) do
				local id3 = tostring(item.id or "") == tostring(itemOffer.id or "")
				local id4 = tonumber(item.id) and tonumber(itemOffer.id) and tonumber(item.id) == tonumber(itemOffer.id)
				local v120 = item.key and itemOffer.key and tostring(item.key) == tostring(itemOffer.key)

				if id3 or id4 or v120 then
					v119 = item

					break
				end
			end

			local maxLevel = math.max(1, math.floor(tonumber(itemOffer.maxLevel) or 1))
			local level = v119 and math.max(1, math.floor(tonumber(v119.level) or 1)) or 0

			if v119 and maxLevel <= level then
				ui._itemShopDenyShake = ui._itemShopDenyShake or {}
				ui._itemShopDenyShake[index] = {
					amp = 2,
					dur = 0.4,
					freq = 13,
					t = 0
				}

				return
			end

			if not v119 and #ui._itemPurchased >= getItemInventoryCapacity() then
				ui._itemShopDenyShake = ui._itemShopDenyShake or {}
				ui._itemShopDenyShake[index] = {
					amp = 2,
					dur = 0.4,
					freq = 13,
					t = 0
				}

				return
			end

			local v121, v122 = fn43(itemOffer, v119)

			if itemOffer and v121 and v121 <= jungsu then
				jungsu = math.max(0, jungsu - v121)

				if v122 and battlefield then
					battlefield._shopDiscountUsed = true
				end

				ui.jungsuBalanceTarget = jungsu

				if Quest and Quest.onEssenceChange then
					Quest.onEssenceChange(jungsu)
				end

				if v121 > 0 then
					addJungsuPopup(-v121)
				end

				ui._itemPurchased = ui._itemPurchased or {}

				if not v119 then
					local v123 = {}

					for k4, v5 in pairs(itemOffer) do
						v123[k4] = v5
					end

					v123.level = 1

					if v123.updateEffectString then
						v123:updateEffectString()
					end

					table.insert(ui._itemPurchased, v123)

					ui._itemPurchasedKeys = ui._itemPurchasedKeys or {}
					ui._itemPanelNextId = (ui._itemPanelNextId or 0) + 1

					local v124 = "p" .. tostring(ui._itemPanelNextId)

					table.insert(ui._itemPurchasedKeys, v124)

					ui._itemPanelDrop = ui._itemPanelDrop or {}

					local panel2 = ui and ui.itemInventory and ui.itemInventory.panel or {}
					local v125 = panel2.dropStartOffsetPx ~= nil and panel2.dropStartOffsetPx or -(panel2.dropOffsetPx or 16)

					ui._itemPanelDrop[v124] = {
						t = 0,
						dur = panel2.dropDur or 0.35,
						start = v125
					}
				else
					v119.level = math.min(maxLevel, level + 1)

					if v119.updateEffectString then
						v119:updateEffectString()
					end
				end

				ui._itemShopPurchased[index] = true

				require("src.game.run_report").note("item", itemOffer.id or itemOffer.key, v121)
				require("src.game.achievements").onBuy()

				ui._itemOffers = itemOffers

				if Tutorial and Tutorial.onShopItemPurchased then
					Tutorial.onShopItemPurchased(itemOffer, index, ui)
				end

				if Quest and Quest.onShopUsed then
					Quest.onShopUsed()
				end
			else
				ui._itemShopDenyShake = ui._itemShopDenyShake or {}
				ui._itemShopDenyShake[index] = {
					amp = 2,
					dur = 0.4,
					freq = 13,
					t = 0
				}

				require("src.ui.widgets").shop_funds.deny(ui, "sell" .. index)
			end

			return
		elseif v118 and v118.kind == "delete" then
			ui._deleteMode = not ui._deleteMode

			if ui._deleteMode then
				ui._itemPanelShake = {
					t = 0,
					active = true
				}
			else
				ui._itemPanelShake = nil
			end

			return
		elseif v118 and v118.kind == "reroll" then
			if Tutorial and Tutorial.isRunning and Tutorial.isRunning() then
				return
			end

			local itemRerollCost = ui and ui._itemRerollCost or fn18()
			local v126 = ui and ui._freeRerollPending == true
			local v127 = v126 and 0 or itemRerollCost

			if not (v127 <= jungsu) then
				require("src.ui.widgets").shop_funds.deny(ui, "reroll" .. (v118.index or 1))
			else
				if v127 > 0 then
					jungsu = math.max(0, jungsu - v127)
					ui.jungsuBalanceTarget = jungsu

					if Quest and Quest.onEssenceChange then
						Quest.onEssenceChange(jungsu)
					end

					addJungsuPopup(-v127)
				end

				local okItem3, Item3 = pcall(require, "src.game.item")

				if okItem3 and Item3 and Item3.offer then
					local id5 = battlefield and battlefield.wave and battlefield.wave.id or 0
					local sandboxForcedNextItemId = battlefield and battlefield.sandboxMode and ui._sandboxForcedNextItemId or nil
					local v128 = Item3.offer(3, id5, ui._itemPurchased, sandboxForcedNextItemId, battlefield and (battlefield.stage or battlefield.currentStage), battlefield and battlefield.sandboxMode == true) or {}

					ui._itemOffers = v128
					ui._sandboxForcedActiveOfferId = sandboxForcedNextItemId and v128[1] and v128[1].id == sandboxForcedNextItemId and sandboxForcedNextItemId or nil

					if v126 then
						ui._freeRerollPending = false
					end

					if sandboxForcedNextItemId then
						ui._sandboxForcedNextItemId = nil
					end

					ui._itemShopPurchased = {}

					if not v126 then
						ui._itemRerollCost = itemRerollCost + 1
					end

					if Quest and Quest.onShopUsed then
						Quest.onShopUsed()
					end
				end
			end

			return
		end
	end

	if slot and slot.spin and slot.spin.active or battlefield and battlefield.mode == "battle" then
		-- block empty
	elseif ui and ui._coreSelect and ui._coreSelect.active then
		-- block empty
	elseif a3 == 1 and ui and ui._equippedCoreRects and #ui._equippedCoreRects > 0 then
		local v129 = vx4
		local v130 = vy4

		for i3, equippedCoreRect in ipairs(ui._equippedCoreRects) do
			if require("src.ui.widgets").core_inventory_hit.contains(equippedCoreRect, v129, v130) then
				local def = equippedCoreRect.def

				ui._coreSelect = {
					mode = "detail",
					active = true,
					startT = love.timer.getTime(),
					waveId = fn25(),
					offers = {
						[2] = def
					}
				}

				return
			end
		end
	end

	if battlefield and battlefield.handleClick and (not ui or not ui._stoneActivated or not ui._stoneActivated.active) and lastLayout and lastLayout.right and battlefield:handleClick(vx4, vy4, lastLayout.right, a3) then
		return
	end

	if battlefield and battlefield.sandboxMode and battlefield.mode ~= "battle" then
		local v131 = fn77()

		if v131 then
			local function fn124(rect)
				return vx4 >= rect.x and vx4 <= rect.x + rect.w and vy4 >= rect.y and vy4 <= rect.y + rect.h
			end

			if fn124(v131.minus) then
				local sandboxNextWinLines = tonumber(slot.sandboxNextWinLines or 0) or 0
				local v132 = math.max(0, math.min(5, math.floor(sandboxNextWinLines)))
				local v133 = math.max(0, v132 - 1)

				slot.sandboxNextWinLines = v133
				slot.sandboxNextJokerWin = nil

				return
			elseif fn124(v131.plus) then
				local sandboxNextWinLines2 = tonumber(slot.sandboxNextWinLines or 0) or 0
				local v134 = math.max(0, math.min(5, math.floor(sandboxNextWinLines2)))
				local v135 = math.min(5, v134 + 1)

				slot.sandboxNextWinLines = v135
				slot.sandboxNextJokerWin = nil

				return
			end

			local sandboxSymbolPicker = slot and slot._sandboxSymbolPicker

			if sandboxSymbolPicker then
				if vx4 >= sandboxSymbolPicker.x and vx4 <= sandboxSymbolPicker.x + sandboxSymbolPicker.w and vy4 >= sandboxSymbolPicker.y and vy4 <= sandboxSymbolPicker.y + sandboxSymbolPicker.h then
					local v136 = vx4 - sandboxSymbolPicker.x
					local v137 = sandboxSymbolPicker.btnW + sandboxSymbolPicker.gap
					local v138 = math.floor(v136 / v137) + 1

					if v138 >= 1 and v138 <= #sandboxSymbolPicker.symbols and vx4 <= sandboxSymbolPicker.x + (v138 - 1) * v137 + sandboxSymbolPicker.btnW then
						slot.sandboxNextWinSymbol = sandboxSymbolPicker.symbols[v138]
						slot.sandboxNextJokerWin = nil

						if slot.sandboxNextWinSymbol == "Joker" and type(slot.sandboxNextWinLines) == "number" and slot.sandboxNextWinLines > 1 then
							slot.sandboxNextWinLines = 1
						end

						return
					end
				end

				if vx4 >= sandboxSymbolPicker.randX and vx4 <= sandboxSymbolPicker.randX + sandboxSymbolPicker.randW and vy4 >= sandboxSymbolPicker.y and vy4 <= sandboxSymbolPicker.y + sandboxSymbolPicker.h then
					slot.sandboxNextWinSymbol = nil
					slot.sandboxNextJokerWin = nil

					return
				end
			end

			local sandboxGradeProbControl = slot and slot._sandboxGradeProbControl

			if sandboxGradeProbControl and battlefield then
				local function fn125(rect)
					return rect and vx4 >= rect.x and vx4 <= rect.x + rect.w and vy4 >= rect.y and vy4 <= rect.y + rect.h
				end

				if fn125(sandboxGradeProbControl.prev) then
					if battlefield.cycleSandboxGradeWeightKey then
						battlefield:cycleSandboxGradeWeightKey(-1)
					end

					return
				elseif fn125(sandboxGradeProbControl.next) then
					if battlefield.cycleSandboxGradeWeightKey then
						battlefield:cycleSandboxGradeWeightKey(1)
					end

					return
				elseif fn125(sandboxGradeProbControl.minus) then
					if battlefield.adjustSandboxGradeWeight then
						battlefield:adjustSandboxGradeWeight(battlefield.sandboxGradeWeightKey, -0.05)
					end

					return
				elseif fn125(sandboxGradeProbControl.plus) then
					if battlefield.adjustSandboxGradeWeight then
						battlefield:adjustSandboxGradeWeight(battlefield.sandboxGradeWeightKey, 0.05)
					end

					return
				elseif fn125(sandboxGradeProbControl.reset) then
					if battlefield.resetSandboxGradeWeights then
						battlefield:resetSandboxGradeWeights()
					end

					return
				end
			end
		end

		local v139 = fn80()

		if v139 then
			local function fn126(rect)
				return vx4 >= rect.x and vx4 <= rect.x + rect.w and vy4 >= rect.y and vy4 <= rect.y + rect.h
			end

			battlefield._coreIds = battlefield._coreIds or (function()
				local okCores6, Cores6 = pcall(require, "src.game.cores")
				local v170 = okCores6 and Cores6 and Cores6.getIds and Cores6.getIds() or {}

				return #v170 > 0 and v170 or {
					"01"
				}
			end)()
			battlefield._coreIdx = math.max(1, math.floor(battlefield._coreIdx or 1))

			if battlefield._coreIdx > #battlefield._coreIds then
				battlefield._coreIdx = #battlefield._coreIds
			end

			if fn126(v139.minus) then
				battlefield._coreIdx = battlefield._coreIdx - 1

				if battlefield._coreIdx < 1 then
					battlefield._coreIdx = #battlefield._coreIds
				end

				return
			elseif fn126(v139.plus) then
				battlefield._coreIdx = battlefield._coreIdx + 1

				if battlefield._coreIdx > #battlefield._coreIds then
					battlefield._coreIdx = 1
				end

				return
			elseif fn126(v139.equip) then
				local coreIdx = battlefield._coreIds[battlefield._coreIdx]

				if coreIdx then
					local okCores4, Cores4 = pcall(require, "src.game.cores")

					if okCores4 and Cores4 and Cores4.getById and Cores4.select then
						local byId = Cores4.getById(coreIdx)

						if byId then
							local v140 = fn25()

							Cores4.select(byId, v140)
						end
					end
				end

				return
			elseif v139.alert and fn126(v139.alert) then
				if SuddenDeathAlertBanner and SuddenDeathAlertBanner.sandboxTrigger then
					SuddenDeathAlertBanner.sandboxTrigger(ui, battlefield)
				end

				return
			end
		end

		local v141 = fn81()

		if v141 and battlefield then
			local function fn127(rect)
				return rect and vx4 >= rect.x and vx4 <= rect.x + rect.w and vy4 >= rect.y and vy4 <= rect.y + rect.h
			end

			local okItem4, Item4 = pcall(require, "src.game.item")
			local v142 = okItem4 and Item4 and Item4.getAll and Item4.getAll() or {}

			if #v142 > 0 then
				battlefield._sandboxItemIndex = math.max(1, math.min(#v142, math.floor(battlefield._sandboxItemIndex or 1)))

				if fn127(v141.minus) then
					battlefield._sandboxItemIndex = battlefield._sandboxItemIndex - 1

					if battlefield._sandboxItemIndex < 1 then
						battlefield._sandboxItemIndex = #v142
					end

					ui._sandboxForcedNextItemId = v142[battlefield._sandboxItemIndex].id

					return
				elseif fn127(v141.plus) then
					battlefield._sandboxItemIndex = battlefield._sandboxItemIndex + 1

					if battlefield._sandboxItemIndex > #v142 then
						battlefield._sandboxItemIndex = 1
					end

					ui._sandboxForcedNextItemId = v142[battlefield._sandboxItemIndex].id

					return
				elseif fn127(v141.clear) then
					ui._sandboxForcedNextItemId = nil

					return
				end
			end
		end

		local v143 = fn78()

		if v143 then
			if vx4 >= v143.minus.x and vx4 <= v143.minus.x + v143.minus.w and vy4 >= v143.minus.y and vy4 <= v143.minus.y + v143.minus.h then
				ui._sandboxJungsuAmt = math.max(0, (ui._sandboxJungsuAmt or 1) - (love.keyboard.isDown("lshift", "rshift") and 10 or 1))

				return
			end

			if vx4 >= v143.plus.x and vx4 <= v143.plus.x + v143.plus.w and vy4 >= v143.plus.y and vy4 <= v143.plus.y + v143.plus.h then
				ui._sandboxJungsuAmt = math.min(9999, (ui._sandboxJungsuAmt or 1) + (love.keyboard.isDown("lshift", "rshift") and 10 or 1))

				return
			end

			if vx4 >= v143.add.x and vx4 <= v143.add.x + v143.add.w and vy4 >= v143.add.y and vy4 <= v143.add.y + v143.add.h then
				local sandboxJungsuAmt = math.max(0, math.floor((ui._sandboxJungsuAmt or 0) + 0))

				if sandboxJungsuAmt > 0 then
					jungsu = (jungsu or 0) + sandboxJungsuAmt
					ui.jungsuBalanceTarget = jungsu

					addJungsuPopup(sandboxJungsuAmt)
				end

				return
			end
		end

		local v144 = fn79()

		if v144 then
			local v145 = love.keyboard.isDown("lshift", "rshift") and 100 or 10

			if vx4 >= v144.minus.x and vx4 <= v144.minus.x + v144.minus.w and vy4 >= v144.minus.y and vy4 <= v144.minus.y + v144.minus.h then
				ui._sandboxGoldAmt = math.max(0, (ui._sandboxGoldAmt or 100) - v145)

				return
			end

			if vx4 >= v144.plus.x and vx4 <= v144.plus.x + v144.plus.w and vy4 >= v144.plus.y and vy4 <= v144.plus.y + v144.plus.h then
				ui._sandboxGoldAmt = math.min(999999, (ui._sandboxGoldAmt or 100) + v145)

				return
			end

			if vx4 >= v144.add.x and vx4 <= v144.add.x + v144.add.w and vy4 >= v144.add.y and vy4 <= v144.add.y + v144.add.h then
				local sandboxGoldAmt = math.max(0, math.floor((ui._sandboxGoldAmt or 0) + 0))

				if sandboxGoldAmt > 0 then
					coins = math.max(0, (coins or 0) + sandboxGoldAmt)

					addCoinPopup(sandboxGoldAmt)
				end

				return
			end
		end
	end

	if lastLayout and lastLayout.nudgeBtns then
		for i4, nudgeBtn in ipairs(lastLayout.nudgeBtns) do
			if fn56(vx4, vy4, i4) then
				local v146 = slot and slot._luckyNail and slot._luckyNail.active and slot._luckyNail.phase == "spinning" and tonumber(slot._luckyNail.col) == tonumber(i4)

				if fn50(i4) ~= true then
					return
				end

				if nudgeBtnAnims and nudgeBtnAnims[i4] then
					local nudgeButtons = ui and ui.nudgeButtons or {}
					local pressAnimDurSec = tonumber(nudgeButtons.pressAnimDurSec or 0) or 0

					if pressAnimDurSec > 0 then
						nudgeBtnAnims[i4].dur = pressAnimDurSec
					end

					nudgeBtnAnims[i4].active = true
					nudgeBtnAnims[i4].t = 0
					nudgeBtnAnims[i4].half = __slotNudgeSplit and __slotNudgeSplit() and __slotNudgeHalfAt(vx4, vy4, i4) or nil

					if loadedAssets and loadedAssets.audio and loadedAssets.audio.ui and loadedAssets.audio.ui.click then
						loadedAssets.audio.ui.click:stop()
						loadedAssets.audio.ui.click:play()
					end

					if slot and slot._hammerFate and slot._hammerFate.active then
						slot:requestHammerFateStop(i4)

						return
					end

					if v146 then
						if slot and slot.requestLuckyNailStop then
							slot:requestLuckyNailStop()
						end

						return
					end

					if battlefield and battlefield.mode == "battle" then
						return
					end

					if slot and slot.result and slot.result.winSeq and slot.result.winSeq.active then
						return
					end

					if slot and slot.nudgeColumn then
						local okCores5, Cores5 = pcall(require, "src.game.cores")

						if okCores5 and Cores5 and Cores5.cancelCrookedFangPending then
							Cores5.cancelCrookedFangPending(fn25())
						end

						local v147 = false

						if Tutorial and Tutorial.isNudgeActionStep and Tutorial.isNudgeActionStep() and Tutorial.onNudgePressed and i4 == 2 then
							v147 = Tutorial.onNudgePressed(i4) == true
						end

						local waveId = fn48()
						local v148 = ui and ui._reboundAxisPending == true and (ui._reboundAxisWaveId or -1) == waveId and (ui._reboundAxisSpinIndex or -1) == slot:getNudgeSpinIndex(spinsInWave)
						local v149 = {
							direction = nudgeBtnAnims[i4].half == "up" and -1 or 1,
							isReboundAxisFollowup = v148,
							spentNudge = not v148,
							cycle = require("src.game.cores").cycle_bell.isArmed(fn25()),
							waveId = waveId,
							spinKey = tostring(waveId) .. ":" .. tostring(slot:getNudgeSpinIndex(spinsInWave))
						}
						local v150 = slot:nudgeColumn(i4, v149)

						if v150 and v149.cycle then
							require("src.game.cores").cycle_bell.consume(fn25())
						end

						if v150 and v149.direction == -1 then
							require("src.game.cores").reverse_axis.noteUse(fn25())
						end

						if v150 and ui then
							if not v148 then
								if (ui._nudgeUsedWaveId or -1) ~= waveId then
									ui._nudgeUsedWaveId = waveId
								else
									local v151 = 0

									if (ui._nudgeBonusWaveId or -1) == waveId then
										v151 = math.max(0, math.floor(tonumber(ui._nudgeBonusCount or 0) or 0))
									end

									ui._nudgeBonusWaveId = waveId
									ui._nudgeBonusCount = math.max(0, v151 - 1)
								end

								ui._nudgeUsedSpinWaveId = waveId
								ui._nudgeUsedSpinIndex = slot:getNudgeSpinIndex(spinsInWave)
							else
								ui._reboundAxisPending = false
								ui._reboundAxisRequiredCol = nil
							end

							if not v147 and Tutorial and Tutorial.onNudgePressed then
								Tutorial.onNudgePressed(i4)
							end
						end
					end

					return
				end
			end
		end
	end

	if battlefield and battlefield.mode ~= "battle" and fn55(vx4, vy4) then
		spinBtnPressed = true

		local leverSound = loadedAssets and loadedAssets.audio and loadedAssets.audio.leverSound

		if leverSound then
			if leverSound:isPlaying() then
				leverSound:stop()
			end

			leverSound:play()
		end

		if not battlefield.gameOver and (not ui or not ui._preSpinSeq or not ui._preSpinSeq.active) then
			local v152 = fn45("mouse")
		end

		if loadedAssets and loadedAssets.ui and loadedAssets.ui.spinstick then
			spinStickAnim.playing = true
			spinStickAnim.t = 0
			spinStickAnim.frame = 1
			spinPressShake.active = true
			spinPressShake.t = 0
			spinPressShake.y = 0
		end

		return
	end

	local v153 = Tutorial and Tutorial.isPositionStep and Tutorial.isPositionStep()
	local v154 = Tutorial and Tutorial.isBattleReadyStep and Tutorial.isBattleReadyStep()
	local v155 = Tutorial and Tutorial.isAbsorbButtonStep and Tutorial.isAbsorbButtonStep()
	local v156 = Tutorial and Tutorial.isAbsorbDragStep and Tutorial.isAbsorbDragStep()
	local v157 = Tutorial and Tutorial.isFreeAbsorbStep and Tutorial.isFreeAbsorbStep()
	local v158 = Tutorial and Tutorial.isAbsorbModalStep and Tutorial.isAbsorbModalStep()
	local v159 = Tutorial and Tutorial.isFinalReadyStep and Tutorial.isFinalReadyStep()

	if fn110() and not v153 and not v154 and not v155 and not v156 and not v157 and not v158 then
		return
	end

	if v159 and (s34(vx4, vy4) or s35(vx4, vy4)) then
		return
	end

	if v157 and (s34(vx4, vy4) or s35(vx4, vy4)) then
		return
	end

	if (v155 or not fn110()) and battlefield and battlefield.mode ~= "battle" then
		if scrollIntroAnim and scrollIntroAnim.countdownModalPending then
			return
		end

		if ui and ui._stoneActivated and ui._stoneActivated.active then
			return
		end

		if battlefield.classSelect then
			return
		end

		if battlefield.imprintModal and battlefield.imprintModal.active then
			return
		end

		if ui and ui._coreSelect and ui._coreSelect.active then
			return
		end

		if ui and (ui._shopMode or ui._stoneMode) then
			return
		end

		battlefield._absorbToggleCooldown = battlefield._absorbToggleCooldown or 0

		if (battlefield._absorbToggleCooldown or 0) > 0 then
			return
		end

		if s34(vx4, vy4) or s35(vx4, vy4) then
			local v160 = battlefield.absorbMode ~= true

			battlefield.absorbMode = v160

			if v160 and Tutorial and Tutorial.onAbsorbButtonPressed then
				Tutorial.onAbsorbButtonPressed()
			end

			if not v160 then
				s31("off")

				if ui and ui.tooltip then
					local tooltip3 = ui.tooltip

					tooltip3._predActive = false
					tooltip3._predSrcSym = nil
					tooltip3._predTarget = nil
					tooltip3._predTargetSym = nil
				end

				local Imprint = require("src.ui.imprint")

				if Imprint and Imprint.hideBattlefieldPreview then
					Imprint.hideBattlefieldPreview()
				end
			else
				s31("on")
			end

			battlefield._absorbToggleCooldown = 0.5

			return
		end
	end

	local v161 = Tutorial and Tutorial.isBattleReadyStep and Tutorial.isBattleReadyStep()
	local v162 = Tutorial and Tutorial.isFinalReadyStep and Tutorial.isFinalReadyStep()
	local v163 = Tutorial and Tutorial.isPositionStep and Tutorial.isPositionStep()
	local v164 = Tutorial and Tutorial.isAbsorbDragStep and Tutorial.isAbsorbDragStep()
	local v165 = Tutorial and Tutorial.isFreeAbsorbStep and Tutorial.isFreeAbsorbStep()

	if fn110() and not v161 and not v163 and not v164 and not v165 then
		return
	end

	local active3 = battlefield and battlefield.imprintModal and battlefield.imprintModal.active

	if battlefield and battlefield.mode ~= "battle" and loadedAssets and not battlefield.classSelect and not active3 then
		if ui and ui._stoneActivated and ui._stoneActivated.active then
			return
		end

		local v166 = fn76()
		local v167 = v161 and Tutorial and Tutorial.hitTestBattleReady and Tutorial.hitTestBattleReady(ui, v166, vx4, vy4)
		local v168 = v166 and v166.right and Render.hitTestReadyIcon and Render.hitTestReadyIcon(ui, v166.right, battlefield, loadedAssets, vx4, vy4)

		if v167 or v168 then
			__slotRequestManualBattleStart(v161)

			return
		end
	end

	if v161 and not v162 then
		return
	end

	local v169 = scrollIntroAnim and scrollIntroAnim.countdownModalPending == true
	local active4 = slot and slot.result and slot.result.winSeq and slot.result.winSeq.active
	local doubleLedgerCascadePending = slot and (slot._doubleLedgerCascade and slot._doubleLedgerCascade.active or slot._doubleLedgerCascadePending)

	if battlefield and battlefield.mode ~= "battle" and __slotCanPrepareBattlefieldNow() and not slot.spin.active and (not pendingBattle or not pendingBattle.deferStart) and (not waveTimer or waveTimer.state ~= "fading") and not active4 and not doubleLedgerCascadePending and not v169 and not battlefield.gameOver and (not ui or not ui._stoneActivated or not ui._stoneActivated.active) then
		prepIdleT = 0

		if battlefield.classSelect or battlefield.imprintModal then
			return
		end

		if a3 == 1 and require("src.ui.effects").wasteland_camel.grab(battlefield, drag, vx4, vy4, lastLayout and lastLayout.right) then
			return
		end

		if tooltip and tooltip.candidate and tooltip.candidate.kind == "roster" and tooltip.candidate.ref then
			if a3 == 1 and not battlefield.absorbMode and require("src.ui.flow").awakening.open(battlefield, tooltip.candidate.ref) then
				return
			end

			if Tutorial and Tutorial.isPositionStep and Tutorial.isPositionStep() and Tutorial.isTutorialRosterUnit and not Tutorial.isTutorialRosterUnit(tooltip.candidate.ref) then
				return
			end

			if Tutorial and Tutorial.isAbsorbDragStep and Tutorial.isAbsorbDragStep() and Tutorial.isAllowedAbsorbVictim and not Tutorial.isAllowedAbsorbVictim(tooltip.candidate.ref) then
				return
			end

			drag.active = true
			drag.ref = tooltip.candidate.ref

			if Tutorial and Tutorial.isPositionStep and Tutorial.isPositionStep() and Tutorial.onRosterDragStarted then
				Tutorial.onRosterDragStarted(drag.ref)
			end

			if drag.ref._watchtowerSeated then
				local watchtowerSeatLift = drag.ref._watchtowerSeatLift or 0

				require("src.game.combat").wooden_watchtower.unboard(battlefield, drag.ref)

				drag.ref.y = (drag.ref.y or vy4) - watchtowerSeatLift
			end

			require("src.game.combat").wasteland_camel.pickUp(battlefield, drag.ref)

			drag.fromX, drag.fromY = drag.ref.x, drag.ref.y
			drag.ox = vx4 - (drag.ref.x or vx4)
			drag.oy = vy4 - (drag.ref.y or vy4)

			if battlefield.beginRosterLift then
				battlefield:beginRosterLift(drag.ref)
			end

			if battlefield.setRosterHeld then
				battlefield:setRosterHeld(drag.ref, true)
			end
		end
	end
end

function love.mousemoved(a1, a2, a3, a4)
	if StartupSplash and StartupSplash.isActive and StartupSplash.isActive() then
		return
	end

	if Controller and Controller.mousemoved then
		Controller.mousemoved(a1, a2)
	end

	if phase == "upgrade" then
		local vx, vy = toVirtual(a1, a2)
		local vx2, vy2 = toVirtual(a1 - a3, a2 - a4)
		local v1 = vx - vx2
		local v2 = vy - vy2

		if Upgrade.mousemoved then
			Upgrade.mousemoved(vx, vy, v1, v2)
		end

		return
	end

	local vx3, vy3 = toVirtual(a1, a2)

	if __slotHandleCreditsTextEditorMouseMoved and __slotHandleCreditsTextEditorMouseMoved(ui, vx3, vy3) then
		return
	end

	local vx4, vy4 = toVirtual(a1, a2)

	if _G.Render2 and _G.Render2.handleDpsSandboxTuningMouseMoved and lastLayout and lastLayout.right and _G.Render2.handleDpsSandboxTuningMouseMoved(ui, lastLayout.right, loadedAssets, battlefield, vx4, vy4) then
		return
	end

	if (phase == "spin" or phase == "prep" or phase == "battle") and not fn110() and Render and Render.hitTestBattlefieldSectionIcons and lastLayout and lastLayout.right then
		local vx5, vy5 = toVirtual(a1, a2)
		local v3 = Render.hitTestBattlefieldSectionIcons(ui, lastLayout.right, loadedAssets, vx5, vy5)

		ui._lastHoveredSection = ui._lastHoveredSection or nil

		if v3 and v3 ~= ui._lastHoveredSection then
			local v4 = false

			if v3 == "battlefield" then
				v4 = ui and (ui._shopMode or ui._stoneMode)
			elseif v3 == "shop" then
				v4 = not ui or not ui._shopMode
			elseif v3 == "stone" then
				v4 = not ui or not ui._stoneMode
			end

			if v4 and (not ui or not ui._coreSelect or not ui._coreSelect.active) and (not battlefield or not battlefield.gameOver) and loadedAssets and loadedAssets.audio and loadedAssets.audio.paperHover then
				local paperHover = loadedAssets.audio.paperHover

				if paperHover:isPlaying() then
					paperHover:stop()
				end

				paperHover:play()
			end
		end

		ui._lastHoveredSection = v3
	end

	if spinHitRectDrag and spinHitRectDrag.active then
		if not lastLayout or not lastLayout.slotPanel then
			return
		end

		local vx6, vy6 = toVirtual(a1, a2)
		local slotPanel = lastLayout.slotPanel
		local spinstick = ui and ui.spinstick or {}
		local v5 = slotPanel.x + slotPanel.w + (spinstick.offsetX or 4)
		local v6 = slotPanel.y + (spinstick.offsetY or 0)
		local v7 = math.floor(v5 + (spinShake.x or 0) + 0.5)
		local v8 = math.floor(v6 + (slotBgAnim and slotBgAnim.y or 0) + (spinShake.y or 0) + (ui and ui.slot and ui.slot.stickyOffsetY or 0) + fn46() + 0.5)
		local hitExpandPx = tonumber(spinstick.hitExpandPx or 0) or 0
		local hitExpandX = tonumber(spinstick.hitExpandX or hitExpandPx) or 0
		local hitExpandY = tonumber(spinstick.hitExpandY or hitExpandPx) or 0
		local v9 = vx6 - (spinHitRectDrag.ox or 0)
		local v10 = vy6 - (spinHitRectDrag.oy or 0)
		local v11 = v9 + hitExpandX - v7
		local v12 = v10 + hitExpandY - v8

		ui.spinstick = ui.spinstick or {}
		ui.spinstick.hitOffsetX = math.floor(v11 + 0.5)
		ui.spinstick.hitOffsetY = math.floor(v12 + 0.5)

		return
	end

	if ui and ui._stoneActivated and ui._stoneActivated.active then
		if drag.active and drag.ref and battlefield and battlefield.setRosterHeld then
			battlefield:setRosterHeld(drag.ref, false)
		end

		drag.active = false
		drag.ref = nil

		return
	end

	if not drag.active or not drag.ref then
		return
	end

	if uiLocked then
		return
	end

	if not lastLayout or not lastLayout.right then
		return
	end

	local vx7, vy7 = toVirtual(a1, a2)
	local v13 = vx7 - drag.ox
	local v14 = vy7 - drag.oy
	local v15 = 0
	local v16 = 0
	local v17 = 0
	local v18 = 0

	if battlefield and battlefield.getRosterClamp then
		v15, v16, v17, v18 = battlefield:getRosterClamp(lastLayout.right)
	end

	if require("src.game.combat").wooden_watchtower.dragRegion(battlefield, drag.ref, v13, v14, lastLayout.right) then
		v15, v16 = math.min(v15, v13), math.max(v16, v13)
		v17, v18 = math.min(v17, v14), math.max(v18, v14)
	end

	if v13 < v15 then
		v13 = v15
	elseif v16 < v13 then
		v13 = v16
	end

	if v14 < v17 then
		v14 = v17
	elseif v18 < v14 then
		v14 = v18
	end

	drag.ref.x = v13
	drag.ref.y = v14

	if drag.ref.promoteVis then
		drag.ref.promoteVis.prevX = v13
		drag.ref.promoteVis.prevY = v14
	end

	if battlefield and battlefield.setRosterHeld then
		battlefield:setRosterHeld(drag.ref, true)
	end
end

function love.mousereleased(a1, a2, a3)
	if StartupSplash and StartupSplash.isActive and StartupSplash.isActive() then
		return
	end

	if phase ~= "menu" and package.loaded["src.ui.ranking"] and package.loaded["src.ui.ranking"].isOpen() then
		package.loaded["src.ui.ranking"].mousereleased((a1 - screenOffsetX) / screenScale, (a2 - screenOffsetY) / screenScale, a3)

		return
	end

	if phase ~= "menu" and Mainmenu and Mainmenu.collection and Mainmenu.collection.isOpen() then
		local vx, vy = toVirtual(a1, a2)

		Mainmenu.collection.mousereleased(vx, vy, a3)

		return
	end

	if __slotHandleCreditsTextEditorMouseReleased and __slotHandleCreditsTextEditorMouseReleased(ui) then
		return
	end

	if _G.Render2 and _G.Render2.handleDpsSandboxTuningMouseReleased and _G.Render2.handleDpsSandboxTuningMouseReleased(ui) then
		return
	end

	if a3 == 2 and phase ~= "menu" and phase ~= "upgrade" then
		if ui and ui.tooltip and ui.tooltip.mousereleased then
			local vx2, vy2 = toVirtual(a1, a2)

			ui.tooltip:mousereleased(vx2, vy2, a3)
		end

		return
	end

	if Tutorial and (Tutorial.isActive and Tutorial.isActive() or Tutorial.isPending and Tutorial.isPending()) then
		return
	end

	local v1 = Tutorial and Tutorial.isPositionStep and Tutorial.isPositionStep()
	local v2 = Tutorial and Tutorial.isAbsorbDragStep and Tutorial.isAbsorbDragStep()
	local v3 = Tutorial and Tutorial.isFreeAbsorbStep and Tutorial.isFreeAbsorbStep()
	local v4 = Tutorial and Tutorial.isFinalReadyStep and Tutorial.isFinalReadyStep()

	if fn110() and not v1 and not v2 and not v3 and not v4 then
		return
	end

	if ui and ui.pauseOverlayState and ui.pauseOverlayState.active then
		return
	end

	if upgradeTransition.active then
		return
	end

	if menuPlayTransition.active then
		return
	end

	if phase == "upgrade" then
		local vx3, vy3 = toVirtual(a1, a2)

		if Upgrade.mousereleased then
			Upgrade.mousereleased(vx3, vy3, a3)
		end

		return
	end

	if phase == "menu" then
		if (ui and ui.menuSettingsOverlayState and ui.menuSettingsOverlayState.open) == true then
			return
		end

		local vx4, vy4 = toVirtual(a1, a2)
		local v5 = Mainmenu.mousereleased(vx4, vy4, a3)

		if v5 == "play" or type(v5) == "table" and (v5.type == "play" or v5.type == "continue") then
			local v6 = 1
			local v7 = 1
			local v8 = false

			if type(v5) == "table" then
				v6 = tonumber(v5.stage or 1) or 1
				v7 = tonumber(v5.difficulty or 1) or 1
				v8 = v5.type == "continue"
			end

			startMenuPlayTransition(v6, v7, {
				resume = v8,
				machine = type(v5) == "table" and v5.machine or nil,
				endless = type(v5) == "table" and v5.endless == true or nil
			})
		elseif v5 == "upgrade" then
			upgradeTransition.active = true
			upgradeTransition.t = 0
			upgradeTransition.state = "in"
			upgradeTransition.cx = vx4
			upgradeTransition.cy = vy4

			Upgrade.resetCamera()
		elseif v5 == "collection" then
			print("Collection clicked")
		elseif v5 == "achievement" then
			require("src.ui.achievements").open()
		elseif v5 == "settings" then
			openMenuSettingsOverlay()
		elseif v5 == "exit" then
			love.event.quit()
		end

		return
	end

	if a3 ~= 1 then
		return
	end

	if uiLocked then
		return
	end

	spinBtnPressed = false

	if spinHitRectDrag and spinHitRectDrag.active then
		spinHitRectDrag.active = false
	end

	if scrollIntroAnim and scrollIntroAnim.countdownModalPending and drag.active then
		if battlefield and battlefield.setRosterHeld and drag.ref then
			battlefield:setRosterHeld(drag.ref, false)
		end

		drag.active = false
		drag.ref = nil

		return
	end

	if drag.active then
		local ref = drag.ref
		local v9 = false

		if battlefield and lastLayout and lastLayout.right and drag.ref then
			local vx5, vy5 = toVirtual(a1, a2)

			drag.ref.x, drag.ref.y = vx5 - drag.ox, vy5 - drag.oy
			v9 = require("src.game.combat").wooden_watchtower.board(battlefield, drag.ref, vx5, vy5, lastLayout.right)
			v9 = v9 or require("src.game.combat").wasteland_camel.board(battlefield, drag.ref, lastLayout.right)
		end

		if not v9 and lastLayout and lastLayout.right and drag.ref then
			local vx6, vy6 = toVirtual(a1, a2)
			local v10 = vx6 - drag.ox
			local v11 = vy6 - drag.oy
			local v12 = 0
			local v13 = 0
			local v14 = 0
			local v15 = 0

			if battlefield and battlefield.getRosterClamp then
				v12, v13, v14, v15 = battlefield:getRosterClamp(lastLayout.right)
			end

			if v10 < v12 then
				v10 = v12
			elseif v13 < v10 then
				v10 = v13
			end

			if v11 < v14 then
				v11 = v14
			elseif v15 < v11 then
				v11 = v15
			end

			drag.ref.x = v10
			drag.ref.y = v11

			if drag.ref.promoteVis then
				drag.ref.promoteVis.prevX = v10
				drag.ref.promoteVis.prevY = v11
			end
		end

		drag.active = false

		if battlefield and battlefield.dropRoster and (not drag.ref or not drag.ref._watchtowerSeated) then
			battlefield:dropRoster(drag.ref)
		end

		if battlefield and battlefield.setRosterHeld then
			battlefield:setRosterHeld(drag.ref, false)
		end

		require("src.ui.effects").wasteland_camel.drop(battlefield, drag)

		drag.ref = nil

		if v1 and Tutorial and Tutorial.onRosterDropped then
			Tutorial.onRosterDropped(ref)
		end
	end
end

function love.quit()
	stopSlotMachineSounds()

	if Controller and Controller.shutdown then
		Controller.shutdown()
	end

	if package.loaded["src.leaderboard"] then
		package.loaded["src.leaderboard"].shutdown()
	end

	if AudioDeviceRouter and AudioDeviceRouter.shutdown then
		AudioDeviceRouter.shutdown()
	end

	if love.audio and love.audio.stop then
		love.audio.stop()
	end

	if s11 and not webMenu.writable then
		s11()
	end

	if package.loaded["src.game.run_report"] then
		pcall(package.loaded["src.game.run_report"].closeLedger)
	end

	if love.graphics and love.graphics.flushBatch then
		pcall(love.graphics.flushBatch)
	end

	if ui and ui.tooltip and ui.tooltip.releaseResources then
		pcall(ui.tooltip.releaseResources, ui.tooltip)
	end

	if Render2 and Render2.releaseTransientResources then
		pcall(Render2.releaseTransientResources)
	end

	if Render and Render.releaseTransientResources then
		pcall(Render.releaseTransientResources)
	end

	if backgroundMainPaperGlowDistanceImage then
		pcall(backgroundMainPaperGlowDistanceImage.release, backgroundMainPaperGlowDistanceImage)

		backgroundMainPaperGlowDistanceImage = nil
	end

	if AlphaRayGlow and AlphaRayGlow.release then
		pcall(AlphaRayGlow.release)
	end

	if ui and ui._gameOverDpsCanvas then
		pcall(ui._gameOverDpsCanvas.release, ui._gameOverDpsCanvas)

		ui._gameOverDpsCanvas = nil
	end

	if canvas then
		pcall(canvas.release, canvas)

		canvas = nil
	end

	if masterDepthStencil then
		pcall(masterDepthStencil.release, masterDepthStencil)

		masterDepthStencil = nil
	end

	if masterCanvas then
		pcall(masterCanvas.release, masterCanvas)

		masterCanvas = nil
	end

	collectgarbage("collect")
end

RuntimeDiagnostics.install()
if not webMenu.enabled then
	PresentationPacer.install()
end

if devConfig.ENABLE_DEV_OVERLAY then
	pcall(function()
		require("src.dev_tools").install()
	end)
end

for _, v in ipairs(arg or {}) do
	local hookPath = type(v) == "string" and v:match("^%-%-verify%-script=(.+)$")

	if hookPath then
		assert(loadfile(hookPath))()

		break
	end
end
