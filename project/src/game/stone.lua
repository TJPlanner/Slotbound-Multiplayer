if jit then
	jit.off(true, true)
end

local M = {}
local s1 = {
	"C",
	"B",
	"A"
}

M.CARD_GRADES = s1
M.GRADE_ORDER = {
	"normal",
	"advanced",
	"rare",
	"legendary",
	"prism"
}

local s2 = {}

for i, item in ipairs({
	"C",
	"B",
	"A",
	"S"
}) do
	local list = {}

	for j, definition in ipairs(require("src.game.quest").definitions) do
		if definition.grade == item then
			list[#list + 1] = definition.number
		end
	end

	s2[item] = {
		difficulty = ({
			B = "중",
			C = "하",
			S = "S",
			A = "상"
		})[item],
		questNumbers = list
	}
end

local s3 = "src/sprites/icons/stoneicon/"

local function fn1(a1, a2, a3, a4, a5)
	return {
		normal = a1,
		advanced = a2,
		rare = a3,
		legendary = a4,
		prism = a5
	}
end

M.defs = {
	{
		id = "01",
		name = "근원 스톤",
		grade = "C",
		desc = "",
		key = "OriginStone",
		icon = s3 .. "01Origin Stone.png",
		glowColor = {
			0.35,
			0.75,
			1,
			1
		},
		probs = fn1(0.55, 0.33, 0.11, 0.008, 0.002)
	},
	{
		id = "02",
		name = "미풍 스톤",
		grade = "C",
		key = "BreezeStone",
		unlock = "stonebreeze",
		desc = "",
		icon = s3 .. "02Breeze Stone.png",
		glowColor = {
			0.55,
			0.9,
			0.85,
			1
		},
		probs = fn1(0.7, 0.1, 0.18, 0.017, 0.003)
	},
	{
		lines = 2,
		id = "03",
		name = "쌍둥이 스톤",
		grade = "C",
		key = "TwinStone",
		unlock = "stonetwin",
		desc = "유닛 2명 소환",
		icon = s3 .. "03Twin Stone.png",
		glowColor = {
			0.85,
			0.7,
			0.95,
			1
		},
		probs = fn1(0.7, 0.24, 0.055, 0.004, 0.001)
	},
	{
		id = "04",
		desc = "후보 3명 중 1명 선택",
		name = "점괘 스톤",
		grade = "C",
		key = "OmenStone",
		unlock = "stoneomen",
		pick = 3,
		icon = s3 .. "04Omen Stone.png",
		glowColor = {
			0.45,
			0.65,
			1,
			1
		},
		probs = fn1(0.55, 0.33, 0.11, 0.008, 0.002)
	},
	{
		id = "08",
		name = "마일 스톤",
		grade = "B",
		desc = "",
		key = "MileStone",
		icon = s3 .. "08Milestone.png",
		glowColor = {
			0.8,
			0.8,
			0.8,
			1
		},
		probs = fn1(0, 0.78, 0.19, 0.025, 0.005)
	},
	{
		id = "09",
		name = "균열 스톤",
		grade = "B",
		key = "RiftStone",
		unlock = "stonerift",
		desc = "",
		icon = s3 .. "09Rift Stone.png",
		glowColor = {
			0.75,
			0.4,
			1,
			1
		},
		probs = fn1(0.9, 0, 0, 0.09, 0.01)
	},
	{
		grade = "B",
		id = "10",
		name = "특수 스톤",
		special = 0.15,
		key = "SpecialStone",
		unlock = "stonespecial",
		desc = "",
		icon = s3 .. "10Special Stone.png",
		glowColor = {
			0.94,
			0.31,
			0.85,
			1
		},
		probs = fn1(0.35, 0.3, 0.17, 0.025, 0.005)
	},
	{
		id = "11",
		desc = "{pwr.png}2 유닛 1명 소환\n클래스 2종 중 선택",
		name = "숙련 스톤",
		grade = "B",
		key = "MasteryStone",
		unlock = "stonemastery",
		rankTarget = 2,
		icon = s3 .. "11Mastery Stone.png",
		glowColor = {
			1,
			0.7,
			0.4,
			1
		},
		probs = fn1(0.6, 0.3, 0.09, 0.008, 0.002)
	},
	{
		id = "14",
		name = "축복 스톤",
		grade = "A",
		desc = "",
		key = "BlessingStone",
		icon = s3 .. "14Blessing Stone.png",
		glowColor = {
			1,
			0.84,
			0,
			1
		},
		probs = fn1(0, 0.65, 0.28, 0.06, 0.01)
	},
	{
		id = "15",
		name = "승부 스톤",
		grade = "A",
		key = "GambitStone",
		unlock = "stonegambit",
		desc = "",
		icon = s3 .. "15Gambit Stone.png",
		glowColor = {
			1,
			0.35,
			0.3,
			1
		},
		probs = fn1(0, 0.85, 0, 0.135, 0.015)
	},
	{
		lines = 3,
		id = "16",
		name = "별무리 스톤",
		grade = "A",
		key = "ConstellationStone",
		unlock = "stoneconstellation",
		desc = "유닛 3명 소환",
		icon = s3 .. "16Constellation Stone.png",
		glowColor = {
			1,
			0.9,
			0.45,
			1
		},
		probs = fn1(0.4, 0.42, 0.15, 0.026, 0.004)
	},
	{
		id = "17",
		name = "성역 스톤",
		grade = "A",
		key = "SanctumStone",
		unlock = "stonesanctum",
		desc = "",
		icon = s3 .. "17Sanctum Stone.png",
		glowColor = {
			0.85,
			0.92,
			1,
			1
		},
		probs = fn1(0, 0, 0.97, 0.027, 0.003)
	},
	{
		id = "20",
		name = "정점 스톤",
		grade = "S",
		infiniteOnly = true,
		key = "ZenithStone",
		desc = "",
		icon = s3 .. "20Zenith Stone.png",
		glowColor = {
			1,
			1,
			1,
			1
		},
		probs = fn1(0, 0.2, 0.6, 0.17, 0.03)
	},
	{
		needsPrism = true,
		id = "21",
		name = "일식 스톤",
		grade = "S",
		infiniteOnly = true,
		key = "EclipseStone",
		desc = "",
		icon = s3 .. "21Eclipse Stone.png",
		glowColor = {
			1,
			0.6,
			0.2,
			1
		},
		probs = fn1(0, 0.5, 0.45, 0, 0.05)
	},
	{
		id = "22",
		desc = "{pwr.png}3 유닛 1명 소환\n클래스 2종 중 선택",
		name = "은하 스톤",
		grade = "S",
		infiniteOnly = true,
		key = "GalaxyStone",
		rankTarget = 3,
		icon = s3 .. "22Galaxy Stone.png",
		glowColor = {
			0.7,
			0.5,
			1,
			1
		},
		probs = fn1(0, 0.6, 0.36, 0.035, 0.005)
	}
}

local s4 = {}

for k, item2 in ipairs(M.defs) do
	item2.questRequirements = s2[item2.grade]
	item2.effect = {
		type = "unit_spawn_probability",
		probabilities = item2.probs
	}
	s4[item2.key] = item2
	s4[item2.id] = item2
end

function M.isSpin(result)
	return type(result) == "table" and (result.isStoneSpin == true or result.stonePack ~= nil) or false
end

function M.isActive(self)
	self = self or rawget(_G, "ui")

	return self and self._stoneActivated and self._stoneActivated.active == true or false
end

function M.blocksAssists(slotMachine, a1)
	return M.isActive(a1 or slotMachine and slotMachine.ui) or slotMachine and (slotMachine.stoneSpinOnce == true or slotMachine.stonePackOnce ~= nil or slotMachine.stoneWinLinesOnce ~= nil or M.isSpin(slotMachine.result)) or false
end

function M.suppressesCores()
	if M.isActive() or M._pendingPick then
		return true
	end

	local gSlot = rawget(_G, "slot")
	local result = gSlot and gSlot.result

	if M.isSpin(result) and (gSlot.spin and gSlot.spin.active or result.winSeq and result.winSeq.active) then
		return true
	end

	local gBattlefield = rawget(_G, "battlefield")

	return gBattlefield and gBattlefield.classSelect and gBattlefield.classSelect.stonePick == true or false
end

function M.locksCores(slotMachine, a1, a2)
	a1 = a1 or slotMachine and slotMachine.ui or rawget(_G, "ui")

	if M.isActive(a1) or M.suppressesCores() then
		return true
	end

	if not slotMachine then
		return false
	end

	if slotMachine.stoneSpinOnce == true or slotMachine.stonePackOnce ~= nil or slotMachine.stoneWinLinesOnce ~= nil then
		return true
	end

	if not M.isSpin(slotMachine.result) then
		return false
	end

	return a2 == nil or slotMachine.stoneSpinWave == nil or slotMachine.stoneSpinWave == a2
end

M.CORES_BESIDE_STONE = {
	EchoShell = true,
	HammerOfFate = true,
	X2 = true,
	OldCrown = true,
	BanStamp = true,
	MercContract = true
}

function M.locksBesideCores(slotMachine, a1)
	a1 = a1 or slotMachine and slotMachine.ui or rawget(_G, "ui")

	if M.isActive(a1) or M.suppressesCores() then
		return true
	end

	return slotMachine ~= nil and (slotMachine.stoneSpinOnce == true or slotMachine.stonePackOnce ~= nil or slotMachine.stoneWinLinesOnce ~= nil)
end

function M.locksCore(a1, slotMachine, a2, a3)
	if M.CORES_BESIDE_STONE[a1] then
		return M.locksBesideCores(slotMachine, a2)
	end

	return M.locksCores(slotMachine, a2, a3)
end

function M.finishSpin(self, result)
	if not M.isSpin(result) then
		return false
	end

	local stoneActivated = self and self._stoneActivated

	if stoneActivated and stoneActivated.active then
		stoneActivated.phase, stoneActivated.t = "fadeout", 0
	end

	return true
end

function M.getAll()
	return M.defs
end

function M.get(a1)
	return s4[a1]
end

function M.gradeOfCard(a1)
	return s1[a1]
end

local function fn2()
	local loaded = package.loaded["src.ui.upgrade"]

	if loaded then
		return loaded
	end

	local okUpgrade, Upgrade = pcall(require, "src.ui.upgrade")

	return okUpgrade and Upgrade or nil
end

local function fn3()
	local gBattlefield = rawget(_G, "battlefield")

	return gBattlefield and gBattlefield.sandboxMode == true
end

function M.isSystemUnlocked(self)
	if self and self.sandboxMode == true or not self and fn3() then
		return true
	end

	if rawget(_G, "GameEditionMode") == "demo" then
		return false
	end

	local v1 = fn2()

	return v1 and v1.isOwned and v1.isOwned("fatestone") or false
end

function M.isPrismOpen()
	if fn3() then
		return true
	end

	local v1 = fn2()

	if type(v1) ~= "table" then
		return false
	end

	if type(v1.isPrismOpen) == "function" then
		return v1.isPrismOpen() == true
	end

	return type(v1.isOwned) == "function" and v1.isOwned("slotprism") == true
end

function M.lockedGrade(a1)
	if a1 == "prism" and not M.isPrismOpen() then
		return "legendary"
	end

	return a1
end

function M.effectiveProbs(self)
	if type(self) ~= "table" or (tonumber(self.prism) or 0) <= 0 or M.isPrismOpen() then
		return self
	end

	local v1 = {}

	for k2, v in pairs(self) do
		v1[k2] = v
	end

	v1.legendary = (tonumber(v1.legendary) or 0) + (tonumber(v1.prism) or 0)
	v1.prism = 0

	return v1
end

function M.isPrismLocked(self)
	return type(self) == "table" and (tonumber(self.prism) or 0) > 0 and not M.isPrismOpen()
end

function M.isUnlocked(self)
	if not self then
		return false
	end

	if self.needsPrism and not M.isPrismOpen() then
		return false
	end

	if not self.unlock or fn3() then
		return true
	end

	local v1 = fn2()

	return v1 and v1.isOwned and v1.isOwned(self.unlock) or false
end

function M.cardGradeOf(forGrade)
	if not forGrade then
		return nil
	end

	return forGrade.grade == "S" and "A" or forGrade.grade
end

function M.poolForGrade(symbol)
	local list2 = {}

	for i2, item3 in ipairs(M.defs) do
		if item3.grade == symbol and (symbol == "S" or not item3.infiniteOnly) and M.isUnlocked(item3) then
			list2[#list2 + 1] = item3
		end
	end

	return list2
end

function M.pickForGrade(symbol, fn)
	local v1 = M.poolForGrade(symbol)

	if #v1 == 0 then
		return nil
	end

	fn = fn or love.math.random

	return v1[fn(#v1)]
end

function M.cardStone(gUi, a1)
	local v1 = s1[a1]

	if not gUi or not v1 then
		return nil
	end

	if M.isBoughtCard(gUi, a1) then
		return M.get(gUi._boughtStone.key)
	end

	for idx in pairs(gUi._stoneQuests or {}) do
		local forGrade = M.get(idx)

		if forGrade and M.cardGradeOf(forGrade) == v1 then
			return forGrade
		end
	end
end

function M.readyCount(gUi)
	if not gUi or not gUi._stoneQuests then
		return 0
	end

	local Quest = require("src.game.quest")
	local count = 0

	for i2 = 1, #s1 do
		if M.isBoughtCard(gUi, i2) then
			count = count + 1
		else
			local v1 = M.cardStone(gUi, i2)
			local v2 = v1 and Quest.get(gUi._stoneQuests[v1.key])

			if v2 and v2.completed and not v2.failed and ((gUi._ownedStones or {})[i2] or 0) < 1 then
				count = count + 1
			end
		end
	end

	return count
end

function M.getQuestDef(a1, a2)
	local v1 = M.get(a1)
	local questGet = require("src.game.quest").get(a2)

	if not v1 or not questGet then
		return nil
	end

	if questGet.grade and questGet.grade ~= v1.grade then
		return nil
	end

	return questGet
end

function M.getRandomQuestNumber(a1, a2)
	local v1 = M.get(a1)

	if not v1 then
		return nil
	end

	local Quest = require("src.game.quest")
	local list2 = {}
	local v2 = Quest.context(a2 and a2.ui, a2 and a2.battlefield, a2)

	for i2, questNumber in ipairs(v1.questRequirements.questNumbers) do
		if Quest.get(questNumber):isAvailable(v2) and (not v2.ui or not v2.ui._stoneQuestSeen or not v2.ui._stoneQuestSeen[questNumber]) then
			list2[#list2 + 1] = questNumber
		end
	end

	if #list2 > 0 then
		return list2[love.math.random(#list2)]
	end
end

M.STAND_PRICES = {
	B = 40,
	C = 20,
	A = 75
}
M.STAND_PRICE_TABLES = {
	easy = {
		B = 20,
		C = 10,
		A = 40
	},
	normal = M.STAND_PRICES,
	hard = {
		B = 80,
		C = 40,
		A = 150
	},
	endless = {
		B = 120,
		C = 60,
		A = 225
	}
}

function M.isBoughtCard(gUi, a1)
	local boughtStone = gUi and gUi._boughtStone

	return type(boughtStone) == "table" and boughtStone.index == a1 and M.get(boughtStone.key) ~= nil
end

function M.sellsOnStand(slotMachine)
	return slotMachine ~= nil and math.floor(tonumber(slotMachine.lines) or 1) <= 1 and not slotMachine.pick and not slotMachine.rankTarget and not ((tonumber(slotMachine.special) or 0) > 0)
end

function M.standOffer(a1, a2)
	a1 = math.max(0, math.floor(tonumber(a1) or 0))

	local v1 = love.math.newRandomGenerator(7919 + math.floor(tonumber(a2) or 0) % 100000 * 104729)
	local v2 = {}
	local v3 = {}

	local function fn8(a3)
		local list3 = {}

		for i5, slotMachine in ipairs(a3) do
			if not v3[slotMachine.key] and M.sellsOnStand(slotMachine) then
				list3[#list3 + 1] = slotMachine
			end
		end

		if #list3 == 0 then
			return false
		end

		local v4 = list3[v1:random(#list3)]

		v3[v4.key] = true

		return v4
	end

	for i2 = 1, a1 do
		if i2 <= #s1 then
			v2[i2] = fn8(M.poolForGrade(s1[i2]))
		else
			local list2 = {}

			for i3, symbol in ipairs(s1) do
				for i4, item3 in ipairs(M.poolForGrade(symbol)) do
					list2[#list2 + 1] = item3
				end
			end

			v2[i2] = fn8(list2)
		end
	end

	return v2
end

function M.standPriceTable(a1, a2)
	if a2 then
		return M.STAND_PRICE_TABLES.endless
	end

	local v1 = math.floor(tonumber(a1) or 2)

	return v1 <= 1 and M.STAND_PRICE_TABLES.easy or v1 >= 3 and M.STAND_PRICE_TABLES.hard or M.STAND_PRICES
end

function M.standPrice(self, a1, a2)
	return self and (M.standPriceTable(a1, a2)[self.grade] or 0) or 0
end

function M.setPurchase(a1, a2, a3)
	local v1 = a1 and M.get(a1)

	M._purchase = v1 and {
		key = v1.key,
		price = M.standPrice(v1, a2, a3)
	} or nil
end

function M.purchase()
	return M._purchase
end

function M.carriedStones()
	local v1 = fn2()
	local list2 = {}

	for i2, item3 in ipairs(v1 and v1.getStandCarry and v1.getStandCarry() or {}) do
		if M.get(item3) then
			list2[#list2 + 1] = item3
		end
	end

	return list2
end

function M.standState()
	local v1 = M.carriedStones()

	if v1[1] then
		return "carry", M.get(v1[1])
	end

	local v2 = fn2()

	if v2 and v2.isStandSold and v2.isStandSold() then
		return "sold"
	end

	return "open"
end

function M.restockStand()
	local v1 = fn2()

	if not v1 or not v1.bumpStandRoll then
		return false
	end

	v1.bumpStandRoll()

	if v1.setStandSold then
		v1.setStandSold(false)
	end

	return true
end

function M.restockAfterRun(self)
	if type(self) ~= "table" or not self.gameOver or self._standRestocked then
		return false
	end

	self._standRestocked = true

	if self.sandboxMode then
		return false
	end

	return M.restockStand()
end

function M.carryKey(a1)
	local v1 = fn2()

	if not a1 or not M.get(a1) or not v1 or not v1.setStandCarry then
		return false
	end

	local v2 = M.carriedStones()

	v2[#v2 + 1] = a1

	v1.setStandCarry(v2)

	return true
end

function M.carryUnused(self)
	local boughtStone = self and self._boughtStone
	local valType = type(boughtStone) == "table" and M.get(boughtStone.key)

	if not valType then
		return false
	end

	self._boughtStone = nil

	return M.carryKey(valType.key)
end

function M.carryFromSnapshot(self)
	local valType = type(self) == "table" and type(self.state) == "table" and self.state.inventory
	local valType2 = type(valType) == "table" and valType.stoneOfferState
	local valType3 = type(valType2) == "table" and valType2.bought
	local valType4 = type(valType3) == "table" and M.get(valType3.key)

	if not valType4 then
		return false
	end

	valType2.bought = nil

	return M.carryKey(valType4.key)
end

local function fn4(gUi)
	local purchase = M._purchase

	M._purchase = nil

	local v1 = fn2()
	local v2

	if not purchase then
		v2 = M.carriedStones()

		if v2[1] then
			purchase = {
				price = 0,
				key = v2[1]
			}
		end
	end

	local v3 = purchase and M.get(purchase.key)

	if not v3 or rawget(_G, "GameEditionMode") == "demo" then
		return nil
	end

	local v4

	for i2, item3 in ipairs(s1) do
		if item3 == v3.grade then
			v4 = i2
		end
	end

	if not v4 then
		return nil
	end

	local price = tonumber(purchase.price) or 0
	local loaded = package.loaded["src.ui.mainmenu"]

	if price > 0 and (type(loaded) ~= "table" or not loaded.spendOriginite or not loaded.spendOriginite(price)) then
		return nil
	end

	gUi._boughtStone = {
		key = v3.key,
		index = v4
	}

	if v2 then
		table.remove(v2, 1)

		if v1 and v1.setStandCarry then
			v1.setStandCarry(v2)
		end
	elseif v1 and v1.setStandSold then
		v1.setStandSold(true)
	end

	return v4
end

function M.assignCards(gUi, gBattlefield, a1, questContext, fn)
	local Quest = require("src.game.quest")
	local v1 = Quest.context(gUi, gBattlefield, questContext)

	fn = fn or love.math.random
	gUi._stoneQuests = gUi._stoneQuests or {}
	gUi._ownedStones = gUi._ownedStones or {
		0,
		0,
		0
	}
	gUi._stoneQuestSeen = gUi._stoneQuestSeen or {}

	local v2 = {}

	for i2, item3 in ipairs(a1) do
		v2[s1[item3]] = true
	end

	local list2 = {}

	for k2, v in pairs(gUi._stoneQuests) do
		local forGrade = M.get(k2)
		local v3 = Quest.get(v)

		if forGrade and v3 and not v2[M.cardGradeOf(forGrade)] then
			list2[#list2 + 1] = v3
		end
	end

	local grid = {}
	local endlessIsActive = require("src.game.endless").isActive(gBattlefield)
	local v4 = {}

	local function fn8(a2)
		grid[a2] = {}

		for i8, questNumber in ipairs(s2[v4[a2]].questNumbers) do
			local v11 = Quest.get(questNumber)

			if not gUi._stoneQuestSeen[questNumber] and v11:isAvailable(v1) then
				grid[a2][#grid[a2] + 1] = v11
			end
		end
	end

	local function fn9(a2)
		for i8, questNumber in ipairs(s2[v4[a2]].questNumbers) do
			gUi._stoneQuestSeen[questNumber] = nil
		end

		fn8(a2)
	end

	for i3, item4 in ipairs(a1) do
		local symbol = s1[item4]

		if endlessIsActive and symbol == "A" and #M.poolForGrade("S") > 0 and fn(2) == 1 then
			symbol = "S"
		end

		v4[item4] = symbol
		grid[item4] = {}

		if #M.poolForGrade(symbol) > 0 then
			fn8(item4)

			if #grid[item4] == 0 and endlessIsActive then
				fn9(item4)
			end
		end
	end

	local v5
	local v6 = -1
	local huge = math.huge
	local count = 0
	local v7 = {}

	local function fn10(a2, a3, a4)
		if a2 > #a1 then
			a4 = math.max(0, a4 - 1)

			if a3 > v6 or a3 == v6 and a4 < huge then
				v6 = a3
				huge = a4
				count = 0
				v5 = nil
			end

			if a3 == v6 and a4 == huge then
				count = count + 1

				if fn(count) == 1 then
					v5 = {}

					for k3, v11 in pairs(v7) do
						v5[k3] = v11
					end
				end
			end

			return
		end

		local v13 = a1[a2]

		for i8, item9 in ipairs(grid[v13]) do
			local v14 = a4 + (Quest.restricted(item9) and 1 or 0)
			local v15 = v14 <= 2

			for i9, item10 in ipairs(list2) do
				if not Quest.compatible(item9, item10) then
					v15 = false
				end
			end

			for k4, v12 in pairs(v7) do
				if not Quest.compatible(item9, v12) then
					v15 = false
				end
			end

			if v15 then
				v7[v13] = item9

				fn10(a2 + 1, a3 + 1, v14)

				v7[v13] = nil
			end
		end

		fn10(a2 + 1, a3, a4)
	end

	local count2 = 0

	for i4, item5 in ipairs(list2) do
		if Quest.restricted(item5) then
			count2 = count2 + 1
		end
	end

	fn10(1, 0, count2)

	if endlessIsActive and v6 < #a1 then
		local v8 = false

		for i5, item6 in ipairs(a1) do
			if #M.poolForGrade(v4[item6]) > 0 then
				fn9(item6)

				v8 = true
			end
		end

		if v8 then
			v5, v6, huge, count = nil, -1, math.huge, 0

			fn10(1, 0, count2)
		end
	end

	if endlessIsActive and v6 < #a1 then
		local v9 = false

		for i6, item7 in ipairs(a1) do
			if (not v5 or not v5[item7]) and v4[item7] == "S" and #M.poolForGrade("A") > 0 then
				v4[item7] = "A"

				fn8(item7)

				if #grid[item7] == 0 then
					fn9(item7)
				end

				v9 = true
			end
		end

		if v9 then
			v5, v6, huge, count = nil, -1, math.huge, 0

			fn10(1, 0, count2)
		end
	end

	local count3 = 0

	for i7, item8 in ipairs(a1) do
		local v10 = v5 and v5[item8]

		if not v10 then
			gUi._ownedStones[item8] = 1
		else
			local forGrade2 = M.pickForGrade(v4[item8] or s1[item8], fn)

			for idx in pairs(gUi._stoneQuests) do
				local forGrade3 = M.get(idx)

				if forGrade3 and M.cardGradeOf(forGrade3) == M.cardGradeOf(forGrade2) then
					gUi._stoneQuests[idx] = nil
				end
			end

			gUi._stoneQuests[forGrade2.key] = v10.id
			gUi._ownedStones[item8] = 0
			gUi._stoneQuestSeen[v10.id] = true

			Quest.assign(v10, v1)

			count3 = count3 + 1
		end
	end

	Quest.bind(gUi, gBattlefield)

	return count3
end

function M.initializeRun(gUi, gBattlefield, a1)
	if not gUi or not gBattlefield then
		return 0
	end

	require("src.game.quest").bind(gUi, gBattlefield)

	if gUi._stoneInitialized then
		return 0
	end

	gUi._stoneInitialized = true

	local questContext = a1 or {}

	questContext.initial = true

	local v1 = {
		1,
		2,
		3
	}
	local v2 = fn4(gUi)

	if v2 then
		table.remove(v1, v2)
	end

	require("src.game.cores").takePickups(gUi)

	return M.assignCards(gUi, gBattlefield, v1, questContext)
end

function M.restoreRun(gUi, gBattlefield, a1)
	local Quest = require("src.game.quest")

	gUi._stoneInitialized = true
	gUi._stoneQuestSeen = a1 and a1.seen or {}
	gUi._stoneReopenWave = a1 and a1.reopenWave
	gUi._stoneRerollUsed = a1 and a1.rerollUsed == true or nil
	gUi._boughtStone = a1 and type(a1.bought) == "table" and {
		key = a1.bought.key,
		index = a1.bought.index
	} or nil

	local list2 = {}

	for i2, pickup in ipairs(a1 and type(a1.pickups) == "table" and a1.pickups or {}) do
		if type(pickup) == "string" then
			list2[#list2 + 1] = pickup
		end
	end

	gUi._pickupCores = list2[1] and list2 or nil
	gUi._stoneActivated = nil
	M._pendingPick = nil

	if a1 and type(a1.pick) == "table" and #a1.pick > 0 then
		local list3 = {}

		for i3, item3 in ipairs(a1.pick) do
			if type(item3) == "table" and item3.sym then
				list3[#list3 + 1] = item3
			end
		end

		if #list3 > 0 then
			M._pendingPick = list3
		end
	end

	local v1 = a1 and type(a1.armed) == "table" and M.get(a1.armed.key)

	if v1 then
		gUi._stoneActivated = {
			t = 0,
			active = true,
			fadeOutDur = 0.4,
			fadeInDur = 0.5,
			phase = "fadein",
			stoneKey = v1.key,
			probs = M.effectiveProbs(v1.probs),
			pack = M.makePack(v1.key),
			cardIndex = tonumber(a1.armed.index)
		}
	end

	if gUi._boughtStone and not M.isBoughtCard(gUi, gUi._boughtStone.index) then
		gUi._boughtStone = nil
	end

	local gSlot = rawget(_G, "slot")

	if a1 and type(a1.board) == "table" and gSlot and type(gSlot.result) == "table" then
		gSlot.result.isStoneSpin = true
		gSlot.stoneSpinWave = tonumber(a1.board.wave)
	end

	Quest.bind(gUi, gBattlefield)

	local list4 = {}

	for i4 = 1, 3 do
		local v2 = M.cardStone(gUi, i4)

		if M.isBoughtCard(gUi, i4) then
			-- block empty
		elseif v2 then
			local key = gUi._stoneQuests[v2.key]

			gUi._stoneQuestSeen[key] = true

			local v3 = Quest.get(key)

			if v3 and v3.grade and not v3.assignedWave then
				local v4 = Quest.context(gUi, gBattlefield)
				local current = v3.current
				local completed = v3.completed

				Quest.assign(v3, v4)

				v3.current = current
				v3.completed = completed
			end
		elseif not a1 and (gUi._ownedStones[i4] or 0) < 1 then
			list4[#list4 + 1] = i4
		end
	end

	if #list4 > 0 then
		M.assignCards(gUi, gBattlefield, list4, {
			initial = false
		})
	end
end

function M.exportRun(self)
	local boughtStone = self and self._boughtStone
	local stoneActivated = self and self._stoneActivated
	local v1 = stoneActivated and stoneActivated.active and (stoneActivated.phase == "fadein" or stoneActivated.phase == "active") and stoneActivated.stoneKey and {
		key = stoneActivated.stoneKey,
		index = stoneActivated.cardIndex
	} or nil
	local pendingPick = M._pendingPick
	local gBattlefield = rawget(_G, "battlefield")
	local classSelect = gBattlefield and gBattlefield.classSelect

	if not pendingPick and classSelect and classSelect.stonePick and type(classSelect.options) == "table" then
		pendingPick = {}

		for i2, option in ipairs(classSelect.options) do
			pendingPick[i2] = option.mercCandidate
		end
	end

	if type(pendingPick) ~= "table" or #pendingPick == 0 then
		pendingPick = nil
	end

	local gSlot = rawget(_G, "slot")
	local v2 = gSlot and M.isSpin(gSlot.result) and {
		wave = tonumber(gSlot.stoneSpinWave)
	} or nil

	return {
		version = 2,
		seen = self and self._stoneQuestSeen or {},
		reopenWave = self and self._stoneReopenWave,
		rerollUsed = self and self._stoneRerollUsed == true or nil,
		bought = type(boughtStone) == "table" and {
			key = boughtStone.key,
			index = boughtStone.index
		} or nil,
		armed = v1,
		pick = pendingPick,
		board = v2,
		pickups = self and type(self._pickupCores) == "table" and self._pickupCores[1] and {
			unpack(self._pickupCores)
		} or nil
	}
end

function M.canReroll(gUi, a1)
	local loaded = package.loaded["src.ui.upgrade"]

	if type(loaded) ~= "table" or not loaded.getQuestRerollEnabled or not loaded.getQuestRerollEnabled() then
		return false
	end

	if not gUi or gUi._stoneRerollUsed or M.isBoughtCard(gUi, a1) then
		return false
	end

	local stoneQuestCardHitAreas = gUi._stoneQuestCardHitAreas and gUi._stoneQuestCardHitAreas[a1]

	if not stoneQuestCardHitAreas or not stoneQuestCardHitAreas.stoneDef or stoneQuestCardHitAreas.canClaim then
		return false
	end

	if ((gUi._ownedStones or {})[a1] or 0) >= 1 then
		return false
	end

	local questDef = M.getQuestDef(stoneQuestCardHitAreas.stoneDef.key, gUi._stoneQuests and gUi._stoneQuests[stoneQuestCardHitAreas.stoneDef.key])

	return questDef ~= nil and not questDef.completed and not questDef.failed
end

function M.rerollAt(gUi, gBattlefield, a1, a2)
	if not gUi or not gUi._stoneMode or not gUi._stoneQuestCardHitAreas then
		return false
	end

	for k2, v in pairs(gUi._stoneQuestCardHitAreas) do
		if a1 >= v.x and a1 < v.x + v.w and a2 >= v.y and a2 < v.y + v.h then
			if not M.canReroll(gUi, k2) then
				return false
			end

			local v1 = {}
			local v4 = {}

			for k3, v2 in pairs(gUi._stoneQuests or {}) do
				v1[k3] = v2
			end

			for k4, v3 in pairs(gUi._ownedStones or {}) do
				v4[k4] = v3
			end

			if M.assignCards(gUi, gBattlefield, {
				k2
			}, {
				initial = false
			}) > 0 then
				gUi._stoneRerollUsed = true

				return true
			end

			gUi._stoneQuests, gUi._ownedStones = v1, v4

			require("src.game.quest").bind(gUi, gBattlefield)

			return false
		end
	end

	return false
end

function M.reopenAfterBoss(gUi, gBattlefield, opts, a1)
	if not gUi or not opts or not opts.victory then
		return 0
	end

	local waveId = tonumber(opts.waveId) or 0
	local questContext = require("src.game.quest").context(gUi, gBattlefield, a1)

	if waveId <= 0 or waveId % 10 ~= 0 or waveId >= questContext.finalWave or gUi._stoneReopenWave == waveId then
		return 0
	end

	gUi._stoneReopenWave = waveId
	gUi._stoneRerollUsed = nil

	local list2 = {}

	for i2 = 1, 3 do
		local v1 = M.cardStone(gUi, i2)
		local v2 = v1 and M.getQuestDef(v1.key, gUi._stoneQuests[v1.key])

		if ((gUi._ownedStones or {})[i2] or 0) >= 1 or v2 and v2.failed then
			list2[#list2 + 1] = i2
		end
	end

	if #list2 == 0 then
		return 0
	end

	questContext.wave = waveId + 1
	questContext.initial = false

	return M.assignCards(gUi, gBattlefield, list2, questContext)
end

function M.applySpawnEffect(a1, a2)
	local v1 = M.get(a1)

	return v1 and M.effectiveProbs(v1.probs) or a2
end

local s5 = {
	OmenStone = true,
	TwinStone = true,
	ConstellationStone = true,
	BreezeStone = true,
	MasteryStone = true,
	ZenithStone = true,
	RiftStone = true,
	GambitStone = true,
	SpecialStone = true,
	EclipseStone = true,
	SanctumStone = true,
	GalaxyStone = true
}

function M.visualKey(a1)
	local v1 = M.get(a1)

	if v1 and s5[v1.key] then
		return v1.key
	end

	local grade = v1 and v1.grade

	if grade == "B" then
		return "MileStone"
	end

	if grade == "A" or grade == "S" then
		return "BlessingStone"
	end

	return "OriginStone"
end

M.LOOP_SOUNDS = {
	OmenStone = "src/audio/slotmachine/stoneloop_omen.wav",
	TwinStone = "src/audio/slotmachine/stoneloop_twin.wav",
	EclipseStone = "src/audio/slotmachine/stoneloop_eclipse.wav",
	SanctumStone = "src/audio/slotmachine/stoneloop_sanctum.wav",
	MasteryStone = "src/audio/slotmachine/stoneloop_mastery.wav",
	ZenithStone = "src/audio/slotmachine/stoneloop_zenith.wav",
	RiftStone = "src/audio/slotmachine/stoneloop_rift.wav",
	GambitStone = "src/audio/slotmachine/stoneloop_gambit.wav",
	SpecialStone = "src/audio/slotmachine/stoneloop_special.wav",
	BlessingStone = "src/audio/slotmachine/stoneloop_blessing.wav",
	BreezeStone = "src/audio/slotmachine/stoneloop_breeze.wav",
	GalaxyStone = "src/audio/slotmachine/stoneloop_galaxy.wav"
}

function M.loopSoundKey(a1)
	return a1 and M.LOOP_SOUNDS[a1] and "stoneLoop_" .. a1 or nil
end

function M.makePack(a1)
	local v1 = M.get(a1)

	if not v1 then
		return nil
	end

	return {
		key = v1.key,
		probs = M.effectiveProbs(v1.probs),
		special = v1.special,
		lines = v1.lines,
		pick = v1.pick,
		rankTarget = v1.rankTarget
	}
end

function M.getBookOdds(self, a1, a2)
	if not self or not self.active or not self.probs then
		return a1, a2
	end

	local v1 = {}
	local list2 = {}

	for k2, v in pairs(self.probs) do
		v1[k2] = v
	end

	local pack = self.pack or M.makePack(self.stoneKey)

	v1.special = tonumber(pack and pack.special) or 0

	for i2, item3 in ipairs(a2) do
		if item3 ~= "special" then
			list2[#list2 + 1] = item3

			if item3 == "advanced" and v1.special > 0 then
				list2[#list2 + 1] = "special"
			end
		end
	end

	return v1, list2
end

M.SPECIAL_SYMBOLS = {
	"Joker"
}

function M.rollUnit(stonePack, rng)
	rng = rng or love.math.random

	local probs = stonePack and stonePack.probs or {}
	local special = math.max(0, tonumber(stonePack and stonePack.special or 0) or 0)
	local v1 = special

	for i2, item3 in ipairs(M.GRADE_ORDER) do
		v1 = v1 + math.max(0, tonumber(probs[item3] or 0) or 0)
	end

	if v1 <= 0 then
		return "normal", 1
	end

	local v2 = rng() * v1

	if special > 0 then
		if v2 < special then
			return "special", special / v1
		end

		v2 = v2 - special
	end

	local total = 0
	local v3 = "normal"

	for i3, item4 in ipairs(M.GRADE_ORDER) do
		local v4 = math.max(0, tonumber(probs[item4] or 0) or 0)

		if v4 > 0 then
			total = total + v4
			v3 = item4

			if v2 < total then
				return item4, v4 / v1
			end
		end
	end

	return v3, math.max(0, tonumber(probs[v3] or 0) or 0) / v1
end

function M.rollLine(stonePack, a1, fn)
	fn = fn or love.math.random

	local v1, v2 = M.rollUnit(stonePack, fn)
	local symbol = a1

	if v1 == "special" then
		symbol = M.SPECIAL_SYMBOLS[fn(#M.SPECIAL_SYMBOLS)]
	end

	return {
		sym = symbol,
		grade = v1,
		gradeChance = v2
	}
end

M.SPIN_TIMING = {
	settleTime = 0.11,
	accelTime = 0.06,
	vmax = 30,
	winHold = 0,
	stopSfxVolumeMul = 1.25,
	stopSfxPitch = 1.2,
	impactAmp = 0.34,
	impactDur = 0.24,
	hardStop = true,
	stopTimes = {
		1.5,
		1.75,
		2
	}
}

function M.SPIN_TIMING.onImpact(a1, a2)
	if a2 == nil then
		a2 = a1 == 3
	end

	local gTriggerLineHitFX = rawget(_G, "triggerLineHitFX")

	if type(gTriggerLineHitFX) == "function" then
		gTriggerLineHitFX(3, {
			squash = {
				durMul = 0.55,
				ampMul = a2 and 1.15 or 0.8
			},
			jitter = {
				freqMul = 1.3,
				axis = "y",
				durMul = 0.5,
				ampMul = a2 and 1.4 or 1
			},
			screenShake = {
				freqMul = 1.2,
				axis = "y",
				durMul = 0.5,
				ampMul = a2 and 0.9 or 0.6
			}
		})
	end

	local gUi = rawget(_G, "ui")

	if gUi and gUi.pauseOverlayState and gUi.pauseOverlayState.active then
		return
	end

	local gLoadedAssets = rawget(_G, "loadedAssets")
	local stamp = gLoadedAssets and gLoadedAssets.audio and gLoadedAssets.audio.stamp

	if stamp and stamp.clone then
		local ok, res = pcall(stamp.clone, stamp)

		if ok and res then
			local sfxVolume = gUi and gUi.menuSettings and tonumber(gUi.menuSettings.sfxVolume) or 1

			res:setVolume(sfxVolume * (a2 and 0.5 or 0.38))
			res:setPitch(a2 and 1.05 or 1.15)
			res:play()
		end
	end
end

function M.armSpin(slotMachine, a1, a2)
	if not slotMachine or not a1 then
		return
	end

	local pack = a1.pack or M.makePack(a1.stoneKey)

	a1.pack = pack
	slotMachine.stoneSpinOnce = true
	slotMachine.stoneSpinWave = a2
	slotMachine._coreSpinMods = {}

	if slotMachine.ui and slotMachine.ui.slot then
		slotMachine.ui.slot.banStampSymbol = nil
	end

	slotMachine.sandboxNextWinLines, slotMachine.sandboxNextJokerWin = nil

	if not pack then
		slotMachine.forceWinOnce = true

		return
	end

	slotMachine.stonePackOnce = pack
	slotMachine.stoneWinLinesOnce = pack.pick and 1 or math.max(1, math.floor(tonumber(pack.lines or 1) or 1))
	slotMachine.stoneSpinTimingOnce = M.SPIN_TIMING
	slotMachine.forceWinOnce = true
end

local function fn5(a1)
	local v1 = {}

	for k2, v in pairs(a1 or {}) do
		v1[k2] = v
	end

	return v1
end

local SYMBOLS = {
	"W",
	"A",
	"S",
	"M",
	"H",
	"D"
}

local function fn6(rng, seen)
	local Constants = require("src.data.constants")
	local symbolWeights = Constants.slot and Constants.slot.symbolWeights or {}
	local total = 0

	for i2, symbol in ipairs(SYMBOLS) do
		if not seen[symbol] then
			total = total + math.max(0, tonumber(symbolWeights[symbol] or 0) or 0)
		end
	end

	local v1 = rng() * total
	local v2

	for i3, symbol2 in ipairs(SYMBOLS) do
		if not seen[symbol2] then
			v2 = symbol2
			v1 = v1 - math.max(0, tonumber(symbolWeights[symbol2] or 0) or 0)

			if v1 < 0 then
				return symbol2
			end
		end
	end

	return v2
end

function M.rollPickCandidates(stonePack, a1, rng)
	rng = rng or love.math.random

	local Randomoption = require("src.data.randomoption")
	local seen = {}
	local v1 = {}
	local v2 = {}
	local pick = math.max(1, math.min(3, math.floor(tonumber(stonePack and stonePack.pick or 3) or 3)))

	for i2 = 1, pick do
		local symbol = i2 == 1 and a1 and a1 ~= "Joker" and a1 ~= "J" and a1 or fn6(rng, seen)

		seen[symbol] = true

		local v3, v4 = M.rollUnit({
			probs = stonePack.probs
		}, rng)
		local v5 = M.lockedGrade(v3)
		local v6 = Randomoption.rollForSpawnExcluding(v1, nil, v5, nil, false, true)

		if v6 and v6.id then
			v1[tostring(v6.id)] = true
		end

		v2[i2] = {
			rank = 1,
			sym = symbol,
			grade = v5,
			gradeChance = v4,
			randomOption = v6,
			randomOptions = v6 and {
				v6
			} or nil
		}
	end

	return v2
end

local function fn7(a1)
	local gBattlefield = rawget(_G, "battlefield")

	if not gBattlefield or not gBattlefield.openMercContractSelection or gBattlefield.classSelect then
		return false
	end

	local id = gBattlefield.wave and tonumber(gBattlefield.wave.id) or 0
	local v1 = gBattlefield:openMercContractSelection(a1, id, function(unit)
		if not unit or not gBattlefield.spawn then
			return false
		end

		local v2 = M.lockedGrade(unit.grade)

		if not pcall(function()
			gBattlefield:spawn(unit.sym, 1, {
				needsClassSelect = false,
				rankOverride = 1,
				grade = v2,
				gradeChance = unit.gradeChance,
				randomOptions = unit.randomOptions,
				specialJackpot5th = v2 == "prism" or nil
			})
		end) then
			return false
		end

		if type(rawget(_G, "playButtonClickSound")) == "function" then
			playButtonClickSound()
		end

		return true
	end, {
		titleKey = "stone.name.OmenStone",
		stonePick = true
	})

	if v1 then
		local loaded = package.loaded["src.ui.render"]
		local gLoadedAssets = rawget(_G, "loadedAssets")

		if loaded and loaded.prepareClassSelectionModalAssets and gBattlefield.classSelect then
			gBattlefield.classSelect._assetsPrepared = loaded.prepareClassSelectionModalAssets(gLoadedAssets, gBattlefield.classSelect) == true
		end
	end

	return v1
end

function M.spawnPackLine(self, a1, a2, a3, fn, a4)
	local stonePack = self and self.stonePack

	if not stonePack or type(fn) ~= "function" then
		return false
	end

	a2 = math.max(0, math.floor(tonumber(a2 or 0) or 0))

	if a2 <= 0 then
		return true
	end

	if stonePack.pick then
		if self._stonePickOpened then
			return true
		end

		self._stonePickOpened = true

		local v1 = M.rollPickCandidates(stonePack, a1)

		if not fn7(v1) then
			M._pendingPick = v1
		end

		return true
	end

	for i2 = 1, a2 do
		local v2 = i2 == 1 and self.stoneUnitsByLine and self.stoneUnitsByLine[a4]
		local v3
		local v4

		if v2 then
			v3, v4 = v2.grade, v2.gradeChance
		else
			v3, v4 = M.rollUnit(stonePack)
		end

		local v5 = M.lockedGrade(v3)
		local v6 = fn5(a3)

		v6.specialJackpot5th = nil

		if v5 == "special" then
			local SPECIAL_SYMBOLS = M.SPECIAL_SYMBOLS

			fn(v2 and v2.sym or SPECIAL_SYMBOLS[love.math.random(#SPECIAL_SYMBOLS)], 1, v6)
		else
			v6.grade = v5
			v6.gradeChance = v4

			if v5 == "prism" then
				v6.specialJackpot5th = true
			end

			if stonePack.rankTarget and stonePack.rankTarget > 1 then
				v6.stoneRankTarget = stonePack.rankTarget
			end

			local v7 = a1

			for i3, item3 in ipairs(M.SPECIAL_SYMBOLS) do
				if v7 == item3 then
					v7 = fn6(love.math.random, {})

					break
				end
			end

			fn(v7, 1, v6)
		end
	end

	return true
end

function M.update()
	if M._pendingPick and fn7(M._pendingPick) then
		M._pendingPick = nil
	end
end

function M.clearPending()
	M._pendingPick = nil
end

function M.canActivate(gUi, gBattlefield, slotMachine)
	if not gUi or not slotMachine or not gBattlefield then
		return false
	end

	if gBattlefield.mode == "battle" or gBattlefield.gameOver or gBattlefield.classSelect or gBattlefield.awakeningModal or gBattlefield.imprintModal and gBattlefield.imprintModal.active or gBattlefield._awakeningPicker then
		return false
	end

	if gUi.pauseOverlayState and gUi.pauseOverlayState.active or gUi._coreSelect and gUi._coreSelect.active or M._pendingPick then
		return false
	end

	local gScrollIntroAnim = rawget(_G, "scrollIntroAnim")

	if gScrollIntroAnim and gScrollIntroAnim.countdownModalPending then
		return false
	end

	if gUi._stoneActivated and gUi._stoneActivated.active then
		return false
	end

	if slotMachine.spin and slotMachine.spin.active then
		return false
	end

	if gUi._preSpinSeq and gUi._preSpinSeq.active or slotMachine.isNudging and slotMachine:isNudging() or slotMachine._witchTorchPending or slotMachine._copycapPending or slotMachine._cellIconMorph or slotMachine._doubleLedgerCascadePending or slotMachine._doubleLedgerCascade and slotMachine._doubleLedgerCascade.active or slotMachine._luckyNail and slotMachine._luckyNail.active then
		return false
	end

	if slotMachine.result and slotMachine.result.winSeq and slotMachine.result.winSeq.active then
		return false
	end

	return true
end

function M.activate(gUi, gBattlefield, gSlot, a1, a2)
	if not a1 or not M.canActivate(gUi, gBattlefield, gSlot) then
		return false
	end

	gUi._stoneMode = false
	gUi._shopMode = false
	gUi._stoneActivated = {
		t = 0,
		active = true,
		fadeOutDur = 0.4,
		fadeInDur = 0.5,
		phase = "fadein",
		stoneKey = a1.key,
		probs = M.effectiveProbs(a1.probs),
		pack = M.makePack(a1.key),
		cardIndex = a2
	}

	require("src.game.run_report").note("stone", a1.key)
	require("src.game.achievements").onStone()
	require("src.ui.effects").stone_slot_aura.clearCapacityJitter(rawget(_G, "slotBgJitter"))

	_G.freeSpinCredits = math.max(0, tonumber(rawget(_G, "freeSpinCredits") or 0) or 0) + 1

	if type(rawget(_G, "playStoneSlotModSound")) == "function" then
		playStoneSlotModSound()
	end

	return true
end

function M.useCard(a1, a2)
	local gUi = rawget(_G, "ui")
	local gBattlefield = rawget(_G, "battlefield")
	local gSlot = rawget(_G, "slot")

	if not M.canActivate(gUi, gBattlefield, gSlot) or not a2 then
		return false
	end

	gUi._ownedStones = gUi._ownedStones or {
		0,
		0,
		0
	}

	if (gUi._ownedStones[a1] or 0) >= 1 then
		return false
	end

	if M.isBoughtCard(gUi, a1) then
		if a2.key ~= gUi._boughtStone.key or not M.activate(gUi, gBattlefield, gSlot, a2, a1) then
			return false
		end

		gUi._boughtStone = nil

		M.assignCards(gUi, gBattlefield, {
			a1
		}, {
			initial = false
		})

		return true
	end

	local questDef = M.getQuestDef(a2.key, gUi._stoneQuests and gUi._stoneQuests[a2.key])

	if not questDef or not questDef.completed then
		return false
	end

	if not M.activate(gUi, gBattlefield, gSlot, a2, a1) then
		return false
	end

	gUi._ownedStones[a1] = 1

	if questDef.completedWave and questDef.completedWave == gUi._stoneReopenWave then
		M.assignCards(gUi, gBattlefield, {
			a1
		}, {
			initial = false
		})
	end

	return true
end

function M.activateSandbox(a1, gUi, gBattlefield, gSlot)
	if not gBattlefield or gBattlefield.sandboxMode ~= true then
		return false
	end

	return M.activate(gUi, gBattlefield, gSlot, M.get(a1))
end

return M
