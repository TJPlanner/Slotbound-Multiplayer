-- Submodule: src.ui.flow.edition_notice

local M = {}
local s1 = {
	mode = "demo",
	active = false,
	duration = 2.05,
	t = 0
}
local s2 = {
	ko = {
		full = "풀버전",
		demo = "데모 버전",
		prefix = "현재 버전: ",
		semi_demo = "세미 데모 버전"
	},
	en = {
		full = "Full Version",
		demo = "Demo Version",
		prefix = "Current version: ",
		semi_demo = "Semi Demo Version"
	},
	ja = {
		full = "製品版",
		demo = "デモ版",
		prefix = "現在のバージョン: ",
		semi_demo = "セミデモ版"
	},
	["zh-Hant"] = {
		full = "完整版",
		demo = "試玩版",
		prefix = "目前版本：",
		semi_demo = "部分試玩版"
	},
	zh = {
		full = "完整版",
		demo = "试玩版",
		prefix = "当前版本：",
		semi_demo = "半试玩版"
	},
	fr = {
		full = "Version complète",
		demo = "Démo",
		prefix = "Version actuelle : ",
		semi_demo = "Démo partielle"
	},
	it = {
		full = "Versione completa",
		demo = "Demo",
		prefix = "Versione attuale: ",
		semi_demo = "Demo parziale"
	},
	de = {
		full = "Vollversion",
		demo = "Demo",
		prefix = "Aktuelle Version: ",
		semi_demo = "Teildemo"
	},
	es = {
		full = "Versión completa",
		demo = "Demo",
		prefix = "Versión actual: ",
		semi_demo = "Demo parcial"
	},
	ru = {
		full = "Полная версия",
		demo = "Демоверсия",
		prefix = "Текущая версия: ",
		semi_demo = "Частичная демоверсия"
	},
	pl = {
		full = "Pełna wersja",
		demo = "Demo",
		prefix = "Bieżąca wersja: ",
		semi_demo = "Częściowe demo"
	},
	pt = {
		full = "Versão completa",
		demo = "Demo",
		prefix = "Versão atual: ",
		semi_demo = "Demo parcial"
	},
	tr = {
		full = "Tam Sürüm",
		demo = "Demo",
		prefix = "Geçerli sürüm: ",
		semi_demo = "Kısmi Demo"
	}
}
local s3 = {
	demo = {
		0.95,
		0.7,
		0.3
	},
	full = {
		0.45,
		0.92,
		0.55
	},
	semi_demo = {
		0.48,
		0.78,
		1
	}
}

local function fn1(a1)
	local v1 = math.max(0, math.min(1, tonumber(a1) or 0))

	return v1 * v1 * (3 - 2 * v1)
end

local function fn2(a1)
	local language = tostring(rawget(_G, "currentGameLang") or a1 and a1.menuSettings and a1.menuSettings.language or "ko"):lower()

	if language:match("^ja") then
		return "ja"
	end

	if language == "zh-hant" then
		return "zh-Hant"
	end

	if language:match("^zh") then
		return "zh"
	end

	if language:match("^en") then
		return "en"
	end

	if language:match("^fr") then
		return "fr"
	end

	if language:match("^it") then
		return "it"
	end

	if language:match("^de") then
		return "de"
	end

	if language:match("^es") then
		return "es"
	end

	if language:match("^ru") then
		return "ru"
	end

	if language:match("^pl") then
		return "pl"
	end

	if language:match("^pt") then
		return "pt"
	end

	if language:match("^tr") then
		return "tr"
	end

	return "ko"
end

function M.show(a1)
	s1.mode = s2.ko[a1] and a1 or "demo"
	s1.t = 0
	s1.active = true
end

function M.update(dt)
	if not s1.active then
		return
	end

	s1.t = s1.t + math.max(0, tonumber(dt) or 0)

	if s1.t >= s1.duration then
		s1.t = s1.duration
		s1.active = false
	end
end

function M.draw(self, a1, a2, a3, a4)
	if not s1.active or not love or not love.graphics then
		return
	end

	local v1 = 0.18
	local v2 = 0.48
	local v3

	if v1 > s1.t then
		v3 = fn1(s1.t / v1)
	elseif s1.t > s1.duration - v2 then
		v3 = fn1((s1.duration - s1.t) / v2)
	else
		v3 = 1
	end

	if v3 <= 0 then
		return
	end

	local v4 = s2[fn2(self)] or s2.ko
	local v5 = v4.prefix .. (v4[s1.mode] or s2.ko[s1.mode] or s2.ko.demo)
	local font = self and (self.fontGameOver or self.font) or love.graphics.getFont()
	local v6 = self and self.virtual and self.virtual.W or 640
	local width = font:getWidth(v5)
	local height = font:getHeight()
	local v7 = 10
	local v8 = 6
	local v9 = width + v7 * 2
	local v10 = height + v8 * 2
	local v11 = fn1(s1.t / v1)
	local v12 = fn1(math.max(0, s1.t - (s1.duration - v2)) / v2)
	local v13 = math.floor((v6 - v9) * 0.5 + 0.5)
	local v14 = math.floor(18 + (1 - v11) * 4 - v12 * 3 + 0.5)
	local mode = s3[s1.mode] or s3.demo

	love.graphics.push("all")
	love.graphics.origin()
	love.graphics.translate(tonumber(a1) or 0, tonumber(a2) or 0)
	love.graphics.scale(tonumber(a3) or 1, tonumber(a4) or tonumber(a3) or 1)
	love.graphics.setShader()
	love.graphics.setStencilTest()
	love.graphics.setScissor()
	love.graphics.setBlendMode("alpha", "alphamultiply")
	love.graphics.setFont(font)
	love.graphics.setColor(0.08, 0.07, 0.1, 0.86 * v3)
	love.graphics.rectangle("fill", v13, v14, v9, v10, 5, 5)
	love.graphics.setColor(mode[1], mode[2], mode[3], 0.92 * v3)
	love.graphics.rectangle("fill", v13, v14 + v10 - 2, v9, 2, 2, 2)
	love.graphics.setColor(1, 1, 1, v3)
	love.graphics.print(v5, v13 + v7, v14 + v8)
	love.graphics.pop()
end

return M
