if jit then
	jit.off(true, true)
end

local M = {}
-- 图鉴四大收集分类：单位 / 敌人 / 道具 / 核心
local CATEGORIES = {
	"units",
	"enemies",
	"items",
	"cores"
}
local VALID_SYMBOLS = {
	H = true,
	S = true,
	A = true,
	W = true,
	M = true,
	J = true,
	Joker = true,
	D = true
}
local OBSERVE_INTERVAL = 0.25
local discovered = {}
local observeAccum = 0
local codexVisibilityMap = {}

function M.reset()
	discovered, codexVisibilityMap = {}, {}

	for i, cat in ipairs(CATEGORIES) do
		discovered[cat] = {}
	end

	observeAccum = 0
end

M.reset()

local function markSeen(category, key)
	if key == nil or key == "" then
		return
	end

	discovered[category][tostring(key)] = true
end

function M.seen(category, key)
	if category == "enemies" then
		key = M.enemyKey(key)
	end

	return key ~= nil and discovered[category] ~= nil and discovered[category][tostring(key)] == true
end

function M.size(category)
	local count = 0

	for i in pairs(discovered[category] or {}) do
		count = count + 1
	end

	return count
end

function M.unitKey(sym, grade, targetRank, subclass)
	if sym == "Joker" then
		sym = "J"
	end

	if (tonumber(targetRank) or 1) <= 1 then
		if sym == "J" then
			return "R1:J"
		end

		return "R1:" .. tostring(sym) .. ":" .. tostring(grade or "normal")
	end

	return subclass ~= nil and "S:" .. tostring(subclass) or nil
end

local ENEMY_KEY_ALIASES = {
	["Deceiver Form2"] = "Deceiver",
	DeceiverForm2 = "Deceiver",
	Orc_War_Chief = "Orc War Chief",
	MiniWolfRider = "Goblin Rider",
	MiniOrc = "Orc",
	MiniGoblinThief = "GoblinThief",
	MiniGoblin = "Goblin",
	["Goblin Thief"] = "GoblinThief",
	GoblinTheif = "GoblinThief",
	["Twin Star Lords 2"] = "Twin Star Lords"
}

-- 将敌人多语言显示名或形态变体名归一化为图鉴唯一英文 Key
function M.enemyKey(rawName)
	if type(rawName) ~= "string" then
		return nil
	end

	local trimmed = (rawName:match("%(([^()]+)%)%s*$") or rawName:match("^%b()%s+([%w%s]+)$") or rawName):match("^%s*(.-)%s*$")

	if trimmed == "" then
		return nil
	end

	if ENEMY_KEY_ALIASES[trimmed] then
		return ENEMY_KEY_ALIASES[trimmed]
	end

	for i, enemyNameAliasKey in ipairs(require("src.data.language").enemyNameAliasKeys[trimmed] or {}) do
		if not enemyNameAliasKey:find("[\x80-\xFF]") then
			return ENEMY_KEY_ALIASES[enemyNameAliasKey] or enemyNameAliasKey
		end
	end

	return trimmed
end

function M.unit(unit)
	if type(unit) ~= "table" or unit.isSummon or unit.isShadowMinion or unit.isUndyingSoul or not VALID_SYMBOLS[unit.sym] then
		return
	end

	markSeen("units", M.unitKey(unit.sym, unit.grade, unit.rank, unit.subclass))
end

function M.enemy(rawName)
	markSeen("enemies", M.enemyKey(rawName))
end

function M.enemySpawn(bf, unit)
	if type(bf) ~= "table" or bf.sandboxMode or type(unit) ~= "table" then
		return false
	end

	local key = M.enemyKey(unit.kind or unit.skin)

	if not key then
		return false
	end

	markSeen("enemies", key)

	if codexVisibilityMap["enemy:" .. key] == false then
		codexVisibilityMap["enemy:" .. key] = nil
	end

	return true
end

function M.item(itemOrId)
	if type(itemOrId) == "table" then
		markSeen("items", itemOrId.id or type(itemOrId.def) == "table" and itemOrId.def.id or nil)
	elseif type(itemOrId) == "string" then
		markSeen("items", itemOrId)
	end
end

function M.core(coreObj)
	if type(coreObj) ~= "table" then
		return
	end

	local def = type(coreObj.def) == "table" and coreObj.def or coreObj

	markSeen("cores", coreObj.key or def.key)
	markSeen("cores", coreObj.id or def.id)
end

-- 每 0.25s 定时扫描战场与商店状态，自动登记玩家见过的单位、敌人、道具与核心
function M.observe(dt)
	observeAccum = observeAccum + (tonumber(dt) or 0)

	if observeAccum < OBSERVE_INTERVAL then
		return
	end

	observeAccum = 0

	if rawget(_G, "phase") == "menu" then
		return
	end

	local gBattlefield = rawget(_G, "battlefield")

	if type(gBattlefield) == "table" then
		if gBattlefield.sandboxMode then
			return
		end

		for i, unit in ipairs(gBattlefield.rosterUnits or {}) do
			M.unit(unit)
		end

		for j, unit2 in ipairs(gBattlefield.allies or {}) do
			M.unit(unit2)
		end

		local classSelect = gBattlefield.classSelect

		if type(classSelect) == "table" and type(classSelect.options) == "table" then
			local rosterUnit = type(classSelect.ru) == "table" and classSelect.ru or {}
			local targetRank = tonumber(classSelect.targetRank) or 2

			for k, option in ipairs(classSelect.options) do
				if type(option) == "table" then
					if targetRank <= 1 then
						M.unit({
							rank = 1,
							sym = option.sym or rosterUnit.sym,
							grade = option.grade or rosterUnit.grade
						})
					elseif option.id ~= nil then
						markSeen("units", M.unitKey(rosterUnit.sym, rosterUnit.grade, targetRank, option.id))
					end
				end
			end
		end

		for i2, unit3 in ipairs(gBattlefield.enemies or {}) do
			M.enemySpawn(gBattlefield, unit3)
		end
	end

	local gUi = rawget(_G, "ui")

	if type(gUi) == "table" then
		for k2, v in pairs(type(gUi._itemOffers) == "table" and gUi._itemOffers or {}) do
			M.item(v)
		end

		for k3, v2 in pairs(type(gUi._itemPurchased) == "table" and gUi._itemPurchased or {}) do
			if type(k3) == "string" then
				M.item(k3)
			end

			M.item(v2)
		end

		local coreSelect = gUi._coreSelect

		if type(coreSelect) == "table" and coreSelect.active then
			for k4, v3 in pairs(type(coreSelect.offers) == "table" and coreSelect.offers or {}) do
				M.core(v3)
			end
		end
	end

	local loaded = package.loaded["src.game.cores"]

	if loaded and loaded.getActive then
		local ok, res = pcall(loaded.getActive)

		for i3, activeCore in ipairs(ok and res or {}) do
			M.core(activeCore)
		end
	end
end

local function codexEntryKey(entry)
	if type(entry) ~= "table" or entry.id == nil then
		return nil
	end

	local kind = entry.kind

	if kind == "unit" then
		return "unit:" .. M.unitKey(entry.sym, entry.grade, entry.rank, entry.id)
	elseif kind == "enemy" or kind == "item" or kind == "core" or kind == "stone" or kind == "option" then
		return kind .. ":" .. tostring(entry.id)
	end
end

function M.codexVisibility(entry)
	local key = codexEntryKey(entry)

	return key and codexVisibilityMap[key]
end

function M.setCodexVisibility(entry, visible)
	local key = codexEntryKey(entry)

	if not key or type(visible) ~= "boolean" then
		return false
	end

	codexVisibilityMap[key] = visible

	return true
end

function M.serialize()
	local out = {
		codexVisibility = {}
	}

	for k, v in pairs(codexVisibilityMap) do
		out.codexVisibility[k] = v
	end

	for i, cat in ipairs(CATEGORIES) do
		local catCopy = {}

		for j in pairs(discovered[cat]) do
			catCopy[j] = true
		end

		out[cat] = catCopy
	end

	return out
end

function M.load(saved)
	M.reset()

	if type(saved) ~= "table" then
		return
	end

	for k, v in pairs(type(saved.codexVisibility) == "table" and saved.codexVisibility or {}) do
		if type(k) == "string" and type(v) == "boolean" then
			local entryKind, entryId = k:match("^(%a+):(.+)$")

			if entryId and (entryKind == "unit" or entryKind == "enemy" or entryKind == "item" or entryKind == "core" or entryKind == "stone" or entryKind == "option") then
				if entryKind == "enemy" then
					k = entryKind .. ":" .. (M.enemyKey(entryId) or entryId)
				end

				codexVisibilityMap[k] = v
			end
		end
	end

	for i, cat in ipairs(CATEGORIES) do
		for k2, v2 in pairs(type(saved[cat]) == "table" and saved[cat] or {}) do
			if type(k2) == "string" and v2 == true then
				local normKey = cat == "enemies" and M.enemyKey(k2) or k2

				if normKey then
					discovered[cat][normKey] = true
				end
			end
		end
	end
end

return M
