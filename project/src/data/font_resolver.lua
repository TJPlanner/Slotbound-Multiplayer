local M = {}

local function currentLang()
	return _G.currentGameLang or "ko"
end

function M.isChinese(lang)
	lang = lang or currentLang()

	return lang == "zh" or lang == "zh-Hant"
end

local fileExistsCache = {}
local cachedGetInfoFn

local function fileExists(path)
	if type(path) ~= "string" or path == "" then
		return false
	end

	local getInfo = love and love.filesystem and love.filesystem.getInfo

	if not getInfo then
		return getInfo
	end

	if getInfo ~= cachedGetInfoFn then
		fileExistsCache, cachedGetInfoFn = {}, getInfo
	end

	local exists = fileExistsCache[path]

	if exists == nil then
		exists = getInfo(path) ~= nil
		fileExistsCache[path] = exists
	end

	return exists
end

local RUSSIAN_FONT_MAP = {
	galmuri9wsline = "Galmuri9WSLine_Ru",
	galmuri7ws = "PizelWS_Ru",
	galmuri9ws = "Galmuri9WS_Ru",
	galmuri9w = "Galmuri9W_Ru",
	galmuri7w = "Pizel7W_Ru"
}
local russianToBaseKey = {}

for k, v in pairs(RUSSIAN_FONT_MAP) do
	russianToBaseKey[v:lower()] = k
end

local BASE_FONT_PATHS = {
	galmuri9wsline = "src/data/font/Galmuri9WSLine.fnt",
	galmuri7ws = "src/data/font/Galmuri7WS.fnt",
	galmuri9ws = "src/data/font/Galmuri9WS.fnt",
	galmuri9w = "src/data/font/Galmuri9W.fnt",
	galmuri7w = "src/data/font/Galmuri7W.fnt"
}

-- 按当前游戏语言将基础 .fnt 路由至对应多语种字体（中文优先 arkpixel10.ttf）
function M.resolve(fontPath, lang)
	if type(fontPath) ~= "string" or fontPath == "" then
		return fontPath
	end

	if fontPath:find("/coinfont/", 1, true) or fontPath:find("\\coinfont\\", 1, true) then
		return fontPath
	end

	lang = lang or currentLang()

	local dirPrefix, fileName = fontPath:gsub("\\", "/"):match("^(.-)([^/]+)$")

	if not fileName then
		return fontPath
	end

	local stem, ext = fileName:match("^(.*)(%.[^%.]+)$")

	if not stem or ext:lower() ~= ".fnt" then
		return fontPath
	end

	if (lang == "ko" or lang == "en") and stem:lower():find("sline", 1, true) then
		local ttfPath = dirPrefix .. stem .. ".ttf"

		if fileExists(ttfPath) then
			return ttfPath
		end

		local otfPath = dirPrefix .. stem .. ".otf"

		if fileExists(otfPath) then
			return otfPath
		end
	end

	if lang == "fr" or lang == "it" or lang == "de" or lang == "es" or lang == "tr" then
		local latinPath = "src/data/font/Latin/" .. stem .. "_La" .. ext

		if fileExists(latinPath) then
			return latinPath
		end
	end

	if lang == "ru" then
		local ruFontName = RUSSIAN_FONT_MAP[stem:lower()]
		local ruPath = ruFontName and "src/data/font/Russian/" .. ruFontName .. ext

		if ruPath and fileExists(ruPath) then
			return ruPath
		end

		return fontPath
	end

	if lang == "pl" or lang == "pt" then
		local otherPath = "src/data/font/Other/" .. stem .. "_L" .. ext

		if fileExists(otherPath) then
			return otherPath
		end
	end

	if lang ~= "ja" and not M.isChinese(lang) then
		return fontPath
	end

	if lang == "ja" then
		local jaPath = "src/data/font/Japanese/" .. stem .. "_J" .. ext

		if fileExists(jaPath) then
			return jaPath
		end
	elseif M.isChinese(lang) then
		local zhTtfPath = "src/data/font/Chinese/arkpixel10.ttf"

		if fileExists(zhTtfPath) then
			return zhTtfPath
		end

		local zhFntPath = "src/data/font/Chinese/" .. stem .. "_Zh" .. ext

		if fileExists(zhFntPath) then
			return zhFntPath
		end
	end

	return fontPath
end

function M.pagePath(fontPath)
	return M.resolve(fontPath)
end

local fontPathMap = setmetatable({}, {
	__mode = "k"
})

function M.rememberPath(fontObj, path)
	if fontObj and type(path) == "string" then
		fontPathMap[fontObj] = path
	end

	return fontObj
end

function M.pathOf(fontObj)
	return fontObj and fontPathMap[fontObj] or nil
end

function M.styleOf(fontObj)
	local path = M.pathOf(fontObj)

	if not path then
		return nil
	end

	if (path:gsub("\\", "/"):match("([^/]+)$") or path):lower():find("ws", 1, true) then
		return "shadow"
	end

	return "plain"
end

if love and love.graphics and love.graphics.newFont and not M._newFontHooked then
	M._newFontHooked = true

	local font = love.graphics.newFont

	function love.graphics.newFont(source, ...)
		local createdFont = font(source, ...)

		if createdFont then
			if type(source) == "string" then
				fontPathMap[createdFont] = source
			elseif type(source) == "userdata" and source.typeOf and source:typeOf("FileData") then
				fontPathMap[createdFont] = source:getFilename()
			end
		end

		return createdFont
	end
end

local fallbackFontCache = {}

local function loadCachedFont(path)
	if not fileExists(path) then
		return nil
	end

	local cached = fallbackFontCache[path]

	if cached == nil then
		local ok, res = pcall(love.graphics.newFont, path)

		cached = ok and res or false

		if cached then
			cached:setFilter("nearest", "nearest")
		end

		fallbackFontCache[path] = cached
	end

	return cached or nil
end

-- 为俄语字体自动挂载拉丁与韩文回退字库，避免缺失符号变方框
function M.attachFallbacks(fontObj, fontPath)
	M.rememberPath(fontObj, fontPath)

	if not fontObj or not fontObj.setFallbacks or type(fontPath) ~= "string" then
		return fontObj
	end

	local ruName = fontPath:gsub("\\", "/"):match("/Russian/([^/]+)%.fnt$")
	local baseKey = ruName and russianToBaseKey[ruName:lower()]
	local basePath = baseKey and BASE_FONT_PATHS[baseKey]

	if not basePath then
		return fontObj
	end

	local latinPath = basePath:gsub("^src/data/font/(.+)%.fnt$", "src/data/font/Latin/%1_La.fnt")
	local fallbacks = {}

	fallbacks[#fallbacks + 1] = loadCachedFont(latinPath)
	fallbacks[#fallbacks + 1] = loadCachedFont(basePath)

	if #fallbacks > 0 then
		pcall(fontObj.setFallbacks, fontObj, unpack(fallbacks))
	end

	return fontObj
end

function M.developerFont(fallbackFont)
	if not M._developerFont and love and love.graphics and love.graphics.newFont then
		M._developerFont = love.graphics.newFont("src/data/font/Galmuri9W.fnt")

		M._developerFont:setFilter("nearest", "nearest")
	end

	return M._developerFont or fallbackFont
end

return M
