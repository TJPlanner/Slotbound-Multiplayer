local M = {
	isEnabled = function()
		local loaded = package.loaded["src.ui.upgrade"]

		return type(loaded) == "table" and type(loaded.getFactionSynergyUnlocked) == "function" and loaded.getFactionSynergyUnlocked() == true
	end
}
local VALID_FACTIONS = {
	engineer = true,
	holy = true,
	undead = true,
	arcane = true,
	celestial = true,
	abyss = true,
	tribe = true,
	forest = true,
	outlaw = true,
	empire = true
}

M.ids = {
	"empire",
	"outlaw",
	"forest",
	"tribe",
	"abyss",
	"celestial",
	"arcane",
	"undead",
	"holy",
	"engineer"
}

-- 10 大阵营羁绊阶梯定义（thresholds 人数阈值 + values 加成数值）
local SYNERGY_DEFS = {
	empire = {
		valueFormatKey = "synergy.empire.value_fmt",
		conditionKey = "synergy.empire.condition",
		effectNameKey = "synergy.empire.effect_name",
		thresholds = {
			2,
			4,
			6
		},
		values = {
			10,
			20,
			35
		}
	},
	outlaw = {
		valueFormatKey = "synergy.outlaw.value_fmt",
		conditionKey = "synergy.outlaw.condition",
		effectNameKey = "synergy.outlaw.effect_name",
		thresholds = {
			2,
			4,
			6
		},
		values = {
			15,
			35,
			60
		}
	},
	forest = {
		footerKey = "synergy.once_per_battle",
		valueFormatKey = "synergy.forest.value_fmt",
		conditionKey = "synergy.forest.condition",
		effectNameKey = "synergy.forest.effect_name",
		thresholds = {
			2,
			4,
			6
		},
		values = {
			10,
			18,
			30
		}
	},
	tribe = {
		valueFormatKey = "synergy.tribe.value_fmt",
		fallenShare = 0.5,
		conditionKey = "synergy.tribe.condition",
		effectNameKey = "synergy.tribe.effect_name",
		thresholds = {
			2,
			4,
			6
		},
		values = {
			8,
			16,
			30
		}
	},
	abyss = {
		valueFormatKey = "synergy.abyss.value_fmt",
		markDuration = 5,
		conditionKey = "synergy.abyss.condition",
		effectNameKey = "synergy.abyss.effect_name",
		thresholds = {
			2,
			3,
			4
		},
		values = {
			20,
			30,
			40
		}
	},
	celestial = {
		footerKey = "synergy.once_per_battle",
		valueFormatKey = "synergy.celestial.value_fmt",
		conditionKey = "synergy.celestial.condition",
		effectNameKey = "synergy.celestial.effect_name",
		thresholds = {
			2,
			3
		},
		values = {
			20,
			40
		}
	},
	arcane = {
		valueFormatKey = "synergy.arcane.value_fmt",
		conditionKey = "synergy.arcane.condition",
		effectNameKey = "synergy.arcane.effect_name",
		thresholds = {
			2,
			3,
			4
		},
		values = {
			12,
			22,
			40
		}
	},
	undead = {
		valueFormatKey = "synergy.undead.value_fmt",
		maxStacks = 10,
		conditionKey = "synergy.undead.condition",
		effectNameKey = "synergy.undead.effect_name",
		thresholds = {
			2,
			3,
			4
		},
		values = {
			3,
			4,
			5
		}
	},
	holy = {
		valueFormatKey = "synergy.holy.value_fmt",
		conditionKey = "synergy.holy.condition",
		effectNameKey = "synergy.holy.effect_name",
		thresholds = {
			2,
			3
		},
		values = {
			20,
			35
		}
	},
	engineer = {
		trainingFromTier = 2,
		conditionKey = "synergy.engineer.condition",
		effectNameKey = "synergy.engineer.effect_name",
		thresholds = {
			2,
			3
		},
		tierTextKeys = {
			"synergy.engineer.tier1",
			"synergy.engineer.tier2"
		},
		values = {
			1,
			1
		}
	}
}

function M.normalizeId(rawId)
	local lowered = type(rawId) == "string" and rawId:lower() or nil

	if lowered and VALID_FACTIONS[lowered] then
		return lowered
	end

	return nil
end

function M.getSynergyDef(factionId)
	local normId = M.normalizeId(factionId)

	return normId and SYNERGY_DEFS[normId] or nil
end

function M.getThresholds(factionId)
	local synergyDef = M.getSynergyDef(factionId)

	return synergyDef and synergyDef.thresholds or nil
end

function M.getMaxThreshold(factionId)
	local thresholds = M.getThresholds(factionId)

	return thresholds and thresholds[#thresholds] or 0
end

function M.getNextThreshold(factionId, unitCount)
	local thresholds = M.getThresholds(factionId)

	if not thresholds then
		return nil
	end

	local clampedCount = math.max(0, math.floor(tonumber(unitCount) or 0))

	for i4, threshold in ipairs(thresholds) do
		if clampedCount < threshold then
			return threshold
		end
	end

	return thresholds[#thresholds]
end

function M.getTierProgress(factionId, unitCount)
	local thresholds = M.getThresholds(factionId)

	if not thresholds or #thresholds == 0 then
		return 0, 0, 1
	end

	local clampedCount = math.max(0, math.floor(tonumber(unitCount) or 0))
	local count = #thresholds
	local activeTier = 0
	local prevThreshold = 0

	for i4, threshold in ipairs(thresholds) do
		if not (threshold <= clampedCount) then
			local segRatio = (clampedCount - prevThreshold) / math.max(1, threshold - prevThreshold)

			return (activeTier + math.max(0, math.min(1, segRatio))) / count, activeTier, count
		else
			activeTier, prevThreshold = i4, threshold
		end
	end

	return 1, count, count
end

function M.getSynergyTooltip(factionId, langArg)
	if not M.isEnabled() then
		return nil
	end

	local normId = M.normalizeId(factionId)
	local def = normId and SYNERGY_DEFS[normId] or nil

	if not def then
		return nil
	end

	local Language = require("src.data.language")
	local lang = langArg or _G.currentGameLang or "ko"
	local valueFmt = def.valueFormatKey and Language.getText(def.valueFormatKey, lang)
	local tiers = {}

	for i4, threshold in ipairs(def.thresholds) do
		local tierText

		if def.tierTextKeys then
			tierText = Language.getText(def.tierTextKeys[i4], lang)
		else
			local ok, res = pcall(string.format, valueFmt, def.values[i4])

			tierText = ok and res or tostring(def.values[i4])
		end

		tiers[i4] = {
			required = threshold,
			value = tierText
		}
	end

	return {
		effectName = Language.getText(def.effectNameKey, lang),
		condition = Language.getText(def.conditionKey, lang),
		footer = def.footerKey and Language.getText(def.footerKey, lang) or nil,
		tiers = tiers
	}
end

-- 各阵营包含的进阶/终阶职业名清单（启动时自动构建反向索引 M.byClass）
local FACTION_CLASSES = {
	empire = {
		"MiniSwordMan02",
		"병사",
		"MiniSwordMan03",
		"기사",
		"MiniArcherMan02",
		"석궁수",
		"MiniArcherMan03",
		"장궁병",
		"MiniSpearMan02",
		"창위병",
		"MiniSpearMan03",
		"근위병",
		"돌격병",
		"MiniHorseMan03",
		"중기병",
		"황제",
		"검황",
		"고대 창병",
		"스파르타",
		"후사르",
		"윙드 후사르",
		"창술사",
		"랜스마스터"
	},
	outlaw = {
		"해적",
		"해적대장",
		"해적왕",
		"약탈자",
		"무법자",
		"도끼 기병",
		"무법 기병",
		"베테랑",
		"장군",
		"레인저",
		"데드아이",
		"화포수",
		"캐노니어",
		"투기 창병",
		"글래디에이터"
	},
	forest = {
		"엘프병사",
		"엘프 병사",
		"엘프기사",
		"엘프 기사",
		"엘프궁수",
		"엘프 궁수",
		"하이 엘프",
		"엘프 보병",
		"하이 엘프 보병",
		"엘프법사",
		"엘프 법사",
		"엘프 현자",
		"엘프 기병",
		"하이 엘프 기병",
		"엔트",
		"엔트로드",
		"수정술사",
		"운디네",
		"실반",
		"숲의 심장"
	},
	tribe = {
		"순찰자",
		"명사수",
		"주술사",
		"대주술사",
		"사수 병사",
		"바그",
		"바이킹",
		"바바리안",
		"야생법사",
		"원시법사",
		"야만 기병",
		"광폭 기병",
		"초원 기병",
		"켄타로우스",
		"켄타우로스"
	},
	abyss = {
		"마검사",
		"게이즈",
		"암검사",
		"마그누스",
		"암흑사수",
		"레이븐",
		"흑위병",
		"처형자",
		"심연술사",
		"아크메이지",
		"리퍼",
		"소울리퍼",
		"타락천사",
		"파멸의 천사"
	},
	celestial = {
		"월광사제",
		"초승달 여왕",
		"큐피드",
		"세라프",
		"천공병",
		"발키리",
		"대천사",
		"도미니온"
	},
	arcane = {
		"염투사",
		"플레어",
		"화령술사",
		"샐러맨더",
		"서리칼날",
		"빙결여제",
		"예지술사",
		"예언자",
		"페이즈",
		"크로노워커"
	},
	undead = {
		"환영사수",
		"미라지",
		"망령병",
		"SpearRevenant",
		"흑마법사",
		"워록",
		"나이트메어",
		"아포칼립스",
		"LegendarySpecter",
		"스펙터",
		"CrownRevenant",
		"타이탄",
		"레버넌트",
		"듀라한",
		"팬텀",
		"리치",
		"리치로드"
	},
	holy = {
		"치유술사",
		"대사제",
		"성기사",
		"템플러",
		"RarePaladin",
		"팔라딘",
		"심판관",
		"백기사",
		"성배기사"
	},
	engineer = {
		"빅터",
		"프랑켄슈타인",
		"척탄병",
		"폭파대장",
		"은빛사수",
		"이클립스"
	}
}
local classToFaction = {}

for i, id in ipairs(M.ids) do
	for j, item in ipairs(FACTION_CLASSES[id]) do
		assert(classToFaction[item] == nil, "class listed in two factions: " .. item)

		classToFaction[item] = id
	end
end

local okAsset2, Asset2 = pcall(require, "src.data.asset2")

for k, unitSprite in ipairs(okAsset2 and type(Asset2) == "table" and Asset2.unitSprites or {}) do
	local matchedFaction

	for i2, name in ipairs(unitSprite.names or {}) do
		matchedFaction = matchedFaction or classToFaction[name]
	end

	if matchedFaction then
		for i3, name2 in ipairs(unitSprite.names) do
			if classToFaction[name2] == nil then
				classToFaction[name2] = matchedFaction
			end
		end
	end
end

M.byClass = classToFaction

function M.getSynergyValue(factionId, unitCount)
	if not M.isEnabled() then
		return nil, nil, nil
	end

	local synergyDef = M.getSynergyDef(factionId)

	if not synergyDef then
		return nil, nil, nil
	end

	local clampedCount = math.max(0, math.floor(tonumber(unitCount) or 0))
	local activeTier

	for i4, threshold in ipairs(synergyDef.thresholds) do
		if threshold <= clampedCount then
			activeTier = i4
		else
			break
		end
	end

	if not activeTier then
		return nil, nil, nil
	end

	return synergyDef.values[activeTier], synergyDef.thresholds[activeTier], activeTier
end

local DEFAULT_UNLOCKED_FACTIONS = {
	forest = true,
	outlaw = true,
	empire = true,
	holy = true,
	engineer = true,
	tribe = true
}

function M.isFactionUnlocked(factionId)
	local normId = M.normalizeId(factionId)

	if not normId then
		return false
	end

	if DEFAULT_UNLOCKED_FACTIONS[normId] then
		return true
	end

	local gBattlefield = rawget(_G, "battlefield")

	if gBattlefield and gBattlefield.sandboxMode then
		return true
	end

	local loaded = package.loaded["src.ui.upgrade"]

	if type(loaded) ~= "table" or type(loaded.isContentUnlocked) ~= "function" then
		return true
	end

	return loaded.isContentUnlocked("faction", normId) == true
end

local function resolveUnlockedFaction(factionId)
	local normId = M.normalizeId(factionId)

	if normId and M.isFactionUnlocked(normId) then
		return normId
	end

	return nil
end

function M.getForClass(className)
	if not M.isEnabled() then
		return nil
	end

	if type(className) ~= "string" or className == "" then
		return nil
	end

	return resolveUnlockedFaction(classToFaction[className])
end

function M.getForChoice(choice, rankArg)
	if not M.isEnabled() then
		return nil
	end

	local star = math.floor(tonumber(rankArg or choice and (choice.rank or choice.star)) or 0)

	if star ~= 2 and star ~= 3 then
		return nil
	end

	if type(choice) ~= "table" then
		return nil
	end

	return M.getForClass(choice.id) or M.getForClass(choice.name) or M.getForClass(choice.asset) or resolveUnlockedFaction(choice.faction)
end

function M.getForUnit(unit)
	if not M.isEnabled() then
		return nil
	end

	if type(unit) ~= "table" then
		return nil
	end

	local rankOverride = math.floor(tonumber(unit.rank or unit.star or unit.rankOverride) or 1)

	if rankOverride ~= 2 and rankOverride ~= 3 then
		return nil
	end

	return M.getForClass(unit.subclass) or M.getForClass(unit.subclassName) or M.getForClass(unit.subclassKey) or M.getForClass(unit.id) or M.getForClass(unit.name) or resolveUnlockedFaction(unit.faction)
end

local function resolveLockedFaction(factionId)
	local normId = M.normalizeId(factionId)

	if normId and not M.isFactionUnlocked(normId) then
		return normId
	end

	return nil
end

local function firstKnownClassFaction(...)
	for i4 = 1, select("#", ...) do
		local candidate = select(i4, ...)

		if type(candidate) == "string" and candidate ~= "" and classToFaction[candidate] then
			return classToFaction[candidate]
		end
	end

	return nil
end

function M.getLockedForUnit(unit)
	if not M.isEnabled() or type(unit) ~= "table" then
		return nil
	end

	local rankOverride = math.floor(tonumber(unit.rank or unit.star or unit.rankOverride) or 1)

	if rankOverride ~= 2 and rankOverride ~= 3 then
		return nil
	end

	return resolveLockedFaction(firstKnownClassFaction(unit.subclass, unit.subclassName, unit.subclassKey, unit.id, unit.name) or unit.faction)
end

function M.getLockedForChoice(choice, rankArg)
	if not M.isEnabled() or type(choice) ~= "table" then
		return nil
	end

	local star = math.floor(tonumber(rankArg or choice.rank or choice.star) or 0)

	if star ~= 2 and star ~= 3 then
		return nil
	end

	return resolveLockedFaction(firstKnownClassFaction(choice.id, choice.name, choice.asset) or choice.faction)
end

function M.getUnitTypeKey(unit)
	if type(unit) ~= "table" then
		return nil
	end

	local KEY_FIELDS = {
		"subclassKey",
		"subclass",
		"subclassName",
		"classKey",
		"id",
		"name"
	}

	for i4, fieldName in ipairs(KEY_FIELDS) do
		local val = unit[fieldName]

		if type(val) == "string" and val ~= "" then
			return val
		end
	end

	return nil
end

-- 统计场上各阵营不重复兵种数量（用于实时激活对应羁绊档位）
function M.countUniqueTypes(units)
	local counts = {}
	local seenByFaction = {}

	for i4, id2 in ipairs(M.ids) do
		counts[id2] = 0
		seenByFaction[id2] = {}
	end

	if not M.isEnabled() then
		return counts
	end

	for i5, unit in ipairs(units or {}) do
		local forUnit = M.getForUnit(unit)
		local unitTypeKey = M.getUnitTypeKey(unit)

		if forUnit and unitTypeKey and counts[forUnit] ~= nil and not seenByFaction[forUnit][unitTypeKey] then
			seenByFaction[forUnit][unitTypeKey] = true
			counts[forUnit] = counts[forUnit] + 1
		end
	end

	return counts
end

function M.apply(unit)
	if type(unit) ~= "table" then
		return nil
	end

	if not M.isEnabled() then
		unit.faction = nil

		return nil
	end

	unit.faction = M.getForUnit(unit)

	return unit.faction
end

function M.getName(factionId, lang)
	if not M.isEnabled() then
		return nil
	end

	local normId = M.normalizeId(factionId)

	if not normId then
		return nil
	end

	return require("src.data.language").getText("faction." .. normId, lang or _G.currentGameLang or "ko")
end

function M.getIconPath(factionId)
	if not M.isEnabled() then
		return nil
	end

	local normId = M.normalizeId(factionId)

	if not normId then
		return nil
	end

	return "src/sprites/icons/sloticons/" .. normId .. ".png"
end

return M
