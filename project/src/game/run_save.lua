if jit then
	jit.off(true, true)
end

local M = {}

-- 局内进度快照序列化模块：剔除运行态临时引用/UI 字段并兼容旧版职业名迁移
M.VERSION = 1

local LEGACY_CLASS_ALIASES = {
	오딘 = "템플러"
}
local LEGACY_WARRIOR_CLASSES = {
	라이스 = true,
	베일 = true,
	스카우트 = true,
	스펙터 = true,
	크루세이더 = true
}
local TRANSIENT_FIELDS = {
	area = true,
	target = true,
	attackTarget = true,
	_held = true,
	lift = true,
	promoteVis = true,
	firstSpawnSheetFx = true,
	spawnHold = true,
	spawnVFX = true,
	customImage = true,
	allyRef = true,
	awakeningModal = true,
	_awakeningDamage = true,
	_awakeningBattle = true,
	_awakening = true,
	_laneMemo = true,
	_groundMemo = true,
	_assetMemo = true
}

-- 递归清洗对象为纯 JSON/Lua 可序列化表（防循环引用、过滤 NaN/Inf 及临时运行时引用）
local function sanitizeValue(val, visited, depth)
	local valType = type(val)

	if valType == "string" then
		return LEGACY_CLASS_ALIASES[val] or val
	end

	if valType == "nil" or valType == "boolean" then
		return val
	end

	if valType == "number" then
		if val ~= val or val == math.huge or val == -math.huge then
			return nil
		end

		return val
	end

	if valType ~= "table" or depth > 24 then
		return nil
	end

	if visited[val] then
		return nil
	end

	visited[val] = true

	local out = {}

	for k, v in pairs(val) do
		local keyType = type(k)
		local skip = keyType ~= "number" and keyType ~= "string"

		if not skip and keyType == "string" then
			skip = TRANSIENT_FIELDS[k] == true or k:match("^_ui") ~= nil
		end

		if not skip then
			local cleanVal = sanitizeValue(v, visited, depth + 1)
			local cleanKey = LEGACY_CLASS_ALIASES[k] or k

			if cleanVal ~= nil and (cleanKey == k or val[cleanKey] == nil) then
				out[cleanKey] = cleanVal
			end
		end
	end

	visited[val] = nil

	if out.sym == "W" and (LEGACY_WARRIOR_CLASSES[out.subclass] or LEGACY_WARRIOR_CLASSES[out.subclassName] or LEGACY_WARRIOR_CLASSES[out.subclassKey]) then
		local star = tonumber(out.rank or out.star or 1) or 1
		local fallbackClass = star >= 3 and "MiniSwordMan03" or star >= 2 and "MiniSwordMan02" or "MiniSwordMan"

		out.subclass, out.subclassKey = fallbackClass, fallbackClass
		out.subclassName = star >= 3 and "기사" or star >= 2 and "병사" or "전사"
	end

	if (out.subclass == "CrownRevenant" or out.subclassKey == "CrownRevenant") and (out.subclassName == "레버넌트" or out.subclassName == "Revenant" or out.subclassName == "레버넌트 (Revenant)") then
		out.subclassName = "타이탄"
	end

	return out
end

function M.copySerializable(data)
	return sanitizeValue(data, {}, 0)
end

function M.captureItemShop(shop)
	if not shop or type(shop._itemOffers) ~= "table" then
		return nil
	end

	local offers = {}

	for k, v in pairs(shop._itemOffers) do
		if type(k) == "number" and type(v) == "table" then
			offers[k] = v.id or v.key
		end
	end

	return {
		offers = offers,
		cycleId = shop._itemOfferCycleId,
		rerollCost = shop._itemRerollCost
	}
end

function M.restoreItemShop(shop, savedShop)
	shop._itemOffers, shop._itemOfferCycleId, shop._itemRerollCost = nil

	if type(savedShop) ~= "table" or type(savedShop.offers) ~= "table" then
		return
	end

	local Item = require("src.game.item")
	local restoredOffers = {}

	for k, v in pairs(savedShop.offers) do
		if type(k) == "number" and k >= 1 and k <= 3 and k == math.floor(k) then
			restoredOffers[k] = Item.getById(v)
		end
	end

	shop._itemOffers = restoredOffers

	local cycleId = tonumber(savedShop.cycleId)
	local rerollCost = tonumber(savedShop.rerollCost)

	shop._itemOfferCycleId = cycleId and math.max(0, math.floor(cycleId)) or nil
	shop._itemRerollCost = rerollCost and math.max(0, math.floor(rerollCost)) or nil
end

local function clampInt(val, minVal, maxVal, defaultVal)
	local num = tonumber(val)

	if not num then
		return defaultVal
	end

	local floored = math.floor(num)

	if minVal then
		floored = math.max(minVal, floored)
	end

	if maxVal then
		floored = math.min(maxVal, floored)
	end

	return floored
end

-- 构造标准化的局内存档快照结构
function M.make(stageArg, difficulty, wave, state)
	local stage = clampInt(stageArg, 1, nil, nil)

	if not stage then
		return nil
	end

	return {
		version = M.VERSION,
		stage = stage,
		difficulty = clampInt(difficulty, 1, 3, 1),
		wave = clampInt(wave, 1, nil, 1),
		savedAt = os and os.time and os.time() or 0,
		state = M.copySerializable(state or {})
	}
end

function M.normalizeSnapshot(snapshot, expectedStage)
	if type(snapshot) ~= "table" then
		return nil
	end

	local stage = clampInt(snapshot.stage or expectedStage, 1, nil, nil)

	if not stage then
		return nil
	end

	if expectedStage and stage ~= clampInt(expectedStage, 1, nil, stage) then
		return nil
	end

	local serializable = M.copySerializable(snapshot.state or {})

	if type(serializable) ~= "table" then
		return nil
	end

	return {
		version = clampInt(snapshot.version, 1, M.VERSION, M.VERSION),
		stage = stage,
		difficulty = clampInt(snapshot.difficulty, 1, 3, 1),
		wave = clampInt(snapshot.wave, 1, nil, 1),
		savedAt = clampInt(snapshot.savedAt, 0, nil, 0),
		state = serializable
	}
end

function M.normalizeSlots(rawSlots)
	local cleanSlots = {}

	if type(rawSlots) ~= "table" then
		return cleanSlots
	end

	for rawKey, rawSnap in pairs(rawSlots) do
		local stageKey = clampInt(rawKey, 1, nil, nil)

		if stageKey then
			local cleanSnap = M.normalizeSnapshot(rawSnap, stageKey)

			if cleanSnap then
				cleanSlots[stageKey] = cleanSnap
			end
		end
	end

	return cleanSlots
end

return M
