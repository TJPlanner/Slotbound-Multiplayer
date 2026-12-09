if jit then
	jit.off(true, true)
end

local M = {}

M.FORMAT = 1
M.EVIDENCE = 2
M.DIR = "endless_reports"
M.CAMPAIGN_DIR = "campaign_reports"
M.MAX_WAVES = 3000
M.MAX_INPUTS = 90000

local s1 = {
	"normal",
	"advanced",
	"rare",
	"legendary",
	"prism",
	"special"
}
local s2 = {
	special = "s",
	prism = "p",
	legendary = "l",
	rare = "r",
	advanced = "a",
	normal = "n"
}
local proxy = setmetatable({}, {
	__mode = "k"
})

local function fn1()
	if love and love.timer and love.timer.getTime then
		return love.timer.getTime()
	end

	return os.clock()
end

local function fn2(a1)
	local v1 = tonumber(a1)

	if not v1 or v1 ~= v1 or v1 == math.huge or v1 == -math.huge then
		return 0
	end

	return math.floor(v1)
end

local function fn3(a1)
	local v1 = tonumber(a1)

	if not v1 or v1 ~= v1 or v1 == math.huge or v1 == -math.huge then
		return 0
	end

	return math.floor(v1 * 10 + 0.5) / 10
end

local function fn4(a1)
	if a1 == nil then
		return ""
	end

	return (tostring(a1):gsub("[|;:\r\n]", "_"))
end

local function fn5(a1)
	if a1 == nil then
		return ""
	end

	return (tostring(a1):gsub("[|\r\n]", "_"))
end

local function fn6(snapshot)
	local v1 = fn1()
	local v2 = proxy[snapshot]

	if v2 and v2 <= v1 then
		snapshot.played = (tonumber(snapshot.played) or 0) + (v1 - v2)
	end

	proxy[snapshot] = v1

	return tonumber(snapshot.played) or 0
end

local function fn7()
	return fn2(rawget(_G, "coins"))
end

local function fn8()
	return fn2(rawget(_G, "jungsu"))
end

local function fn9(ally)
	if type(ally) ~= "table" or ally.sym == nil then
		return false
	end

	local okCombat, Combat = pcall(require, "src.game.combat")
	local isRosterUnit = okCombat and Combat and Combat.battle_results and Combat.battle_results.isRosterUnit

	return not isRosterUnit or isRosterUnit(ally) == true
end

local function fn10(bf)
	local list = {}
	local valType = type(bf.rosterSymbols) == "table" and bf.rosterSymbols or {}
	local valType2 = type(bf.rosterUnits) == "table" and bf.rosterUnits or {}
	local valType3 = type(bf.rosterSpawnMeta) == "table" and bf.rosterSpawnMeta or {}

	if #valType == 0 then
		for i, ally in ipairs(valType2) do
			if fn9(ally) then
				list[#list + 1] = ally
			end
		end

		return list
	end

	local v1 = #valType2 == #valType

	for j, item in ipairs(valType) do
		local ally2 = v1 and valType2[j] or nil

		if not ally2 or fn9(ally2) then
			local valType4 = type(valType3[j]) == "table" and valType3[j] or {}

			list[#list + 1] = {
				sym = item,
				rank = ally2 and ally2.rank or valType4.rankOverride or 1,
				grade = ally2 and ally2.grade or valType4.grade,
				subclass = ally2 and ally2.subclass or valType4.subclass,
				x = ally2 and ally2.x,
				y = ally2 and ally2.y
			}
		end
	end

	return list
end

local function fn11(a1)
	local v1 = {}

	for i, item in ipairs(a1) do
		local grade = s2[item.grade] and item.grade or "normal"

		v1[grade] = (v1[grade] or 0) + 1
	end

	local list = {}

	for j, item2 in ipairs(s1) do
		list[#list + 1] = s2[item2] .. tostring(v1[item2] or 0)
	end

	return table.concat(list)
end

local function fn12(a1)
	local list = {}

	for i, item in ipairs(a1) do
		list[#list + 1] = table.concat({
			fn4(item.sym),
			fn2(item.rank),
			s2[item.grade] or "n",
			fn4(item.subclass),
			item.x and fn2(item.x) or "",
			item.y and fn2(item.y) or ""
		}, ":")
	end

	return table.concat(list, ";")
end

local function fn13()
	local loaded = package.loaded["src.game.cores"]
	local list = {}

	if loaded and loaded.getActive then
		for i, item in ipairs(loaded.getActive() or {}) do
			if type(item) == "table" and item.key then
				list[#list + 1] = fn4(item.key)
			end
		end
	end

	return list
end

local function fn14()
	local gUi = rawget(_G, "ui")
	local list = {}

	for i, item in ipairs(type(gUi) == "table" and type(gUi._itemPurchased) == "table" and gUi._itemPurchased or {}) do
		if type(item) == "table" then
			list[#list + 1] = fn4(item.id or item.key) .. ":" .. fn2(item.level)
		end
	end

	return list
end

local function fn15()
	local loaded = package.loaded["src.ui.upgrade"]
	local list = {}

	if loaded and loaded.getUpgradeState then
		local ok, res = pcall(loaded.getUpgradeState)

		if ok and type(res) == "table" then
			for k, v in pairs(res) do
				if v == true and type(k) == "string" and k:sub(1, 2) ~= "__" then
					list[#list + 1] = k
				end
			end
		end
	end

	table.sort(list)

	return list
end

local function fn16()
	return require("src.data.constants").VERSION
end

local function fn17()
	local v1 = fn1()
	local v2 = fn2(os.time()) % 2147483647 + fn2(v1 % 1 * 1000000) + fn2(os.clock() * 1000000)
	local v3 = love and love.math and love.math.newRandomGenerator and love.math.newRandomGenerator(v2, fn2(v1 * 1000) % 2147483647)
	local v4 = {}

	for i = 1, 32 do
		local roll = v3 and v3:random(0, 15) or math.random(0, 15)

		v4[i] = ("%x"):format(roll)
	end

	return table.concat(v4)
end

local function fn18()
	local loaded = package.loaded["src.game.machines"]

	return loaded and loaded.get and fn4(loaded.get()) or nil
end

local function fn19(gBattlefield)
	if type(gBattlefield) ~= "table" or gBattlefield.sandboxMode then
		return nil
	end

	local valType = type(gBattlefield.endless) == "table" and gBattlefield.endless or type(gBattlefield.campaignRun) == "table" and gBattlefield.campaignRun
	local report = valType and valType.report

	if type(report) ~= "table" or report.result then
		return nil
	end

	return report
end

M.reportOf = fn19

local function fn20(snapshot, a1, ...)
	if #snapshot.inputs >= M.MAX_INPUTS then
		snapshot.truncated = true

		return
	end

	local v1 = {
		fn2(snapshot.next or 1),
		fn3(fn6(snapshot)),
		a1
	}

	for i = 1, select("#", ...) do
		v1[#v1 + 1] = fn5((select(i, ...)))
	end

	snapshot.inputs[#snapshot.inputs + 1] = table.concat(v1, "|")

	if snapshot.ledger == 1 and M._ledgerNote then
		M._ledgerNote(snapshot, a1)
	end
end

local function fn21(a1)
	local v1 = tonumber(a1)

	if not v1 or v1 ~= v1 or v1 == math.huge or v1 == -math.huge then
		return "0"
	end

	return ("%.14g"):format(v1)
end

function M.statLine(a1, a2, a3, a4)
	return table.concat({
		fn21(a1),
		fn21(a2),
		fn21(a3),
		fn21(a4)
	}, ":")
end

function M.gradeOddsLine()
	local Constants = require("src.data.constants")
	local valType = type(Constants.unitGrades) == "table" and type(Constants.unitGrades.probabilities) == "table" and Constants.unitGrades.probabilities or {}
	local v1 = {}

	for i = 1, 5 do
		v1[i] = fn21(valType[s1[i]])
	end

	return table.concat(v1, ":")
end

local s3 = {
	"W",
	"A",
	"S",
	"M",
	"H",
	"D",
	"Joker"
}

function M.symbolOddsLine()
	local Constants = require("src.data.constants")
	local loaded = package.loaded["src.game.cores"]
	local valType = type(loaded) == "table" and type(loaded.baseSymbolWeights) == "function" and loaded.baseSymbolWeights()

	if type(valType) ~= "table" then
		valType = type(Constants.slot) == "table" and Constants.slot.symbolWeights or {}
	end

	local v1 = {}

	for i, item in ipairs(s3) do
		v1[i] = fn21(valType[item])
	end

	return table.concat(v1, ":")
end

local function fn22()
	local v1 = {}
	local ok, res = pcall(M.gradeOddsLine)

	if ok then
		v1.grade = res
	end

	local ok2, res2 = pcall(M.symbolOddsLine)
	local v2 = res2

	if ok2 then
		v1.sym = v2
	end

	return v1
end

local function fn23(a1, unit)
	local subclass = unit.subclass

	if subclass ~= nil and subclass ~= "" then
		local PromotionStats = require("src.game.promotion_stats")
		local subclassBaseStats = PromotionStats.getSubclassBaseStats({
			id = subclass,
			name = subclass,
			sym = unit.sym
		})

		if type(subclassBaseStats) ~= "table" then
			return nil
		end

		local v1

		for k, v in pairs(type(PromotionStats.subclassStats) == "table" and PromotionStats.subclassStats or {}) do
			if v == subclassBaseStats and (v1 == nil or v1 > tostring(k)) then
				v1 = tostring(k)
			end
		end

		return fn4(v1 or subclass), M.statLine(subclassBaseStats.hp, subclassBaseStats.atk, subclassBaseStats.aspd, subclassBaseStats.distance)
	end

	if type(a1.reportPreset) ~= "function" then
		return nil
	end

	local v2, v3, v4, v5 = a1:reportPreset(unit.sym)

	if not v2 then
		return nil
	end

	return fn4(unit.sym), M.statLine(v2, v3, v4, v5)
end

local s4 = 300

local function fn24(a1, a2, a3)
	if type(a1.stats) ~= "table" then
		a1.stats = {}
	end

	local count2 = 0

	for i in pairs(a1.stats) do
		count2 = count2 + 1
	end

	for j, item in ipairs(a3) do
		local v1, v2, v3 = pcall(fn23, a2, item)

		if v1 and v2 and v3 then
			local stats = a1.stats[v2]

			if stats == nil then
				if count2 < s4 then
					a1.stats[v2] = v3
					count2 = count2 + 1
				end
			elseif stats ~= v3 and a1.stats[v2 .. "~"] == nil and count2 < s4 then
				a1.stats[v2 .. "~"] = v3
				count2 = count2 + 1
			end
		end
	end
end

local s5 = 200

local function fn25(a1, a2, a3)
	local grade = s2[a2.grade] or "n"
	local gradeChance = tonumber(a2.gradeChance)
	local valType = type(a3) == "table" and a3 or {}
	local v1 = "r"

	if a1 == "Joker" then
		v1, gradeChance = "k"
	elseif a2.sandboxForcedGrade == true then
		v1 = "x"
	elseif valType.specialJackpot5th == true then
		v1, gradeChance = "j"
	elseif a2.goldenLeverUpgrade == true and gradeChance == nil then
		v1 = "g"
	elseif a2.gradeFloor == true then
		v1 = "b"
	elseif type(valType.grade) == "string" then
		v1 = "f"
	elseif a2.jokerGrinRolls ~= nil then
		v1 = "q"
	else
		local gUi = rawget(_G, "ui")
		local valType2 = type(gUi) == "table" and gUi._stoneActivated

		if type(valType2) == "table" and valType2.active then
			v1 = "t"
		end
	end

	if gradeChance and (gradeChance ~= gradeChance or gradeChance < 0 or gradeChance > 1) then
		gradeChance = nil
	end

	return grade .. v1 .. (gradeChance and "@" .. ("%.6g"):format(gradeChance) or "")
end

function M.noteSpawn(gBattlefield, a1, a2, a3)
	local v1 = fn19(gBattlefield)

	if not v1 or not v1.ev or type(a2) ~= "table" then
		return
	end

	local ok, res = pcall(fn25, a1, a2, a3)

	if not ok or type(res) ~= "string" then
		return
	end

	if type(v1.got) ~= "table" then
		v1.got = {}
	end

	if v1.got[res] == nil then
		local count2 = 0

		for i in pairs(v1.got) do
			count2 = count2 + 1
		end

		if count2 >= s5 then
			return
		end
	end

	v1.got[res] = (tonumber(v1.got[res]) or 0) + 1
end

local function fn26(a1)
	if type(a1) ~= "table" then
		return nil
	end

	local list = {}

	for k, v in pairs(a1) do
		if type(k) == "string" and (tonumber(v) or 0) > 0 then
			list[#list + 1] = k
		end
	end

	if #list == 0 then
		return nil
	end

	table.sort(list)

	for i, item in ipairs(list) do
		list[i] = item .. "=" .. fn2(a1[item])
	end

	return table.concat(list, ";")
end

local function fn27(bf)
	local count2 = 0
	local total = 0
	local total2 = 0
	local total3 = 0
	local v1 = 0

	for i, ally in ipairs(type(bf.allies) == "table" and bf.allies or {}) do
		if type(ally) == "table" and ally.side == "ally" and fn9(ally) then
			local atkPeriod = tonumber(ally.atkPeriod) or 0
			local dmg = tonumber(ally.dmg) or 0

			count2 = count2 + 1
			total = total + (tonumber(ally.maxhp) or 0)
			total2 = total2 + dmg

			if atkPeriod > 0 then
				total3 = total3 + dmg / atkPeriod
			end

			v1 = math.max(v1, tonumber(ally.distance) or 0)
		end
	end

	if count2 == 0 then
		return nil
	end

	return table.concat({
		count2,
		fn21(math.floor(total + 0.5)),
		fn21(math.floor(total2 + 0.5)),
		fn21(math.floor(total3 + 0.5)),
		fn21(math.floor(v1 + 0.5))
	}, ":")
end

function M.new(snapshot, a1, a2)
	local snapshot2 = {
		next = 1,
		resumes = 0,
		played = 0,
		format = M.FORMAT,
		ev = M.EVIDENCE,
		build = fn2(require("src.data.constants").HOTFIX),
		odds = fn22(),
		stats = {},
		runId = fn17(),
		game = fn16(),
		edition = fn4(rawget(_G, "GameEditionMode")),
		stage = fn2(type(snapshot) == "table" and (snapshot.stage or snapshot.currentStage) or 1),
		seed = fn2(a1),
		machine = fn18(),
		started = fn2(os.time()),
		upgrades = fn15(),
		startGold = fn7(),
		startEssence = fn8(),
		waves = {},
		inputs = {}
	}

	if a2 == "campaign" then
		snapshot2.mode = "campaign"
		snapshot2.difficulty = math.max(1, math.min(3, fn2(type(snapshot) == "table" and snapshot.difficulty or 1)))
		snapshot2.clock = 0
		snapshot2.ledger = 1
	end

	fn6(snapshot2)

	return snapshot2
end

function M.export(a1)
	if type(a1) ~= "table" then
		return nil
	end

	return a1
end

local s6 = {
	"wave",
	"battle",
	"real",
	"prep",
	"gold0",
	"gold1",
	"ess0",
	"ess1",
	"base0",
	"base1",
	"deaths",
	"units",
	"cores",
	"items",
	"at",
	"rush"
}

local function fn28(wave)
	if type(wave) ~= "table" then
		return nil
	end

	local v1 = {}

	for i, item in ipairs(s6) do
		if wave[item] ~= nil then
			v1[item] = (item == "battle" or item == "real" or item == "prep" or item == "at" or item == "rush") and fn3(wave[item]) or fn2(wave[item])
		end
	end

	if wave.won ~= nil then
		v1.won = wave.won == true
	end

	if type(wave.grades) == "string" then
		v1.grades = wave.grades
	end

	if type(wave.got) == "string" and #wave.got <= 4000 then
		v1.got = wave.got
	end

	if type(wave.army) == "string" and #wave.army <= 200 then
		v1.army = wave.army
	end

	return v1
end

local function fn29(a1, a2, a3)
	local v1 = {}
	local count2 = 0

	for k, v in pairs(type(a1) == "table" and a1 or {}) do
		if a2 <= count2 then
			break
		end

		if type(k) == "string" and #k <= 120 then
			if a3 then
				if tonumber(v) then
					v1[k] = fn2(v)
					count2 = count2 + 1
				end
			elseif type(v) == "string" and #v <= 200 then
				v1[k] = v
				count2 = count2 + 1
			end
		end
	end

	return v1
end

local function fn30(a1, a2)
	local list = {}

	for i, item in ipairs(type(a1) == "table" and a1 or {}) do
		if type(item) ~= "string" then
			break
		end

		if a2 <= #list then
			break
		end

		list[#list + 1] = item
	end

	return list
end

function M.import(snapshot)
	if type(snapshot) ~= "table" or snapshot.format ~= M.FORMAT or snapshot.result ~= nil then
		return nil
	end

	local snapshot2 = {
		format = M.FORMAT,
		runId = type(snapshot.runId) == "string" and snapshot.runId:match("^%x+$") and #snapshot.runId == 32 and snapshot.runId or fn17(),
		game = type(snapshot.game) == "string" and snapshot.game or nil,
		edition = type(snapshot.edition) == "string" and snapshot.edition or nil,
		stage = fn2(snapshot.stage),
		seed = fn2(snapshot.seed),
		machine = type(snapshot.machine) == "string" and snapshot.machine or nil,
		started = fn2(snapshot.started),
		upgrades = fn30(snapshot.upgrades, 1000),
		startGold = snapshot.startGold ~= nil and fn2(snapshot.startGold) or nil,
		startEssence = snapshot.startEssence ~= nil and fn2(snapshot.startEssence) or nil,
		played = fn3(snapshot.played),
		resumes = fn2(snapshot.resumes) + 1,
		next = math.max(1, fn2(snapshot.next)),
		lastEnd = snapshot.lastEnd ~= nil and fn3(snapshot.lastEnd) or nil,
		form = type(snapshot.form) == "string" and snapshot.form or nil,
		partial = snapshot.partial == true or nil,
		truncated = snapshot.truncated == true or nil,
		waves = {},
		inputs = fn30(snapshot.inputs, M.MAX_INPUTS)
	}

	if snapshot.ev ~= nil then
		local v1 = fn2(require("src.data.constants").HOTFIX)

		snapshot2.ev = fn2(snapshot.ev)
		snapshot2.build = snapshot.build ~= nil and fn2(snapshot.build) or nil
		snapshot2.mixed = snapshot.mixed == true or snapshot2.build ~= v1 or nil
		snapshot2.odds = fn29(snapshot.odds, 8)
		snapshot2.stats = fn29(snapshot.stats, s4)
		snapshot2.got = fn29(snapshot.got, s5, true)
	end

	if snapshot.mode == "campaign" then
		snapshot2.mode = "campaign"
		snapshot2.difficulty = math.max(1, math.min(3, fn2(snapshot.difficulty)))
		snapshot2.clock = math.max(0, tonumber(snapshot.clock) or 0)
		snapshot2.ledger = snapshot.ledger == 1 and 1 or nil
		snapshot2.rewound = snapshot.rewound == true or nil
	end

	for i, wave in ipairs(type(snapshot.waves) == "table" and snapshot.waves or {}) do
		local v2 = fn28(wave)

		if not v2 or #snapshot2.waves >= M.MAX_WAVES then
			break
		end

		snapshot2.waves[#snapshot2.waves + 1] = v2
	end

	snapshot2.cur = fn28(snapshot.cur)

	fn6(snapshot2)
	fn20(snapshot2, "resume", fn16())

	return snapshot2
end

function M.partial(snapshot, a1, a2)
	local v1 = M.new(snapshot, a1, a2)

	v1.partial = true

	return v1
end

function M.waveStart(bf)
	local snapshot = fn19(bf)

	if not snapshot then
		return
	end

	local v1 = fn6(snapshot)
	local wave = fn2(bf.wave and bf.wave.id)

	snapshot.next = wave
	snapshot.machine = snapshot.machine or fn18()
	snapshot.cur = {
		wave = wave,
		at = fn3(v1),
		prep = fn3(v1 - (tonumber(snapshot.lastEnd) or 0)),
		gold0 = fn7(),
		ess0 = fn8(),
		base0 = fn2(bf.baseHP)
	}

	local v2 = fn10(bf)
	local v3 = fn12(v2)

	fn20(snapshot, "battle", v3 == snapshot.form and "=" or v3)

	snapshot.form = v3

	if snapshot.ev then
		snapshot.cur.got = fn26(snapshot.got)
		snapshot.got = nil

		pcall(fn24, snapshot, bf, v2)
	end
end

local function fn31(snapshot, bf, a1)
	local cur = snapshot.cur

	if type(cur) ~= "table" then
		return
	end

	local v1 = fn6(snapshot)
	local v2 = fn10(bf)

	cur.real = fn3(v1 - (tonumber(cur.at) or v1))
	cur.at = nil
	cur.battle = fn3(a1.duration)

	if cur.rush then
		cur.rush = fn3(cur.rush)
	end

	cur.won = a1.victory == true
	cur.deaths = fn2(a1.allyDeaths)
	cur.gold1, cur.ess1, cur.base1 = fn7(), fn8(), fn2(bf.baseHP)
	cur.units, cur.grades = #v2, fn11(v2)
	cur.cores, cur.items = #fn13(), #fn14()

	if #snapshot.waves < M.MAX_WAVES then
		snapshot.waves[#snapshot.waves + 1] = cur
	else
		snapshot.truncated = true
	end

	snapshot.cur = nil
	snapshot.lastEnd = fn3(v1)
	snapshot.next = fn2(cur.wave) + 1
end

function M.waveEnd(a1, a2)
	local snapshot = fn19(a1)

	if not snapshot or type(a2) ~= "table" then
		return
	end

	fn31(snapshot, a1, a2)
end

function M.finish(self, a1, a2, a3)
	local snapshot = fn19(self)

	if not snapshot or type(a1) ~= "table" then
		return nil
	end

	fn31(snapshot, self, {
		victory = false,
		duration = self._waveTimeAcc,
		allyDeaths = self._allyDeathsWave
	})

	snapshot.result = {
		wave = fn2(a1.wave),
		pct = fn2(a1.pct),
		score = fn2(a3),
		ended = fn2(os.time()),
		played = fn3(snapshot.played),
		cores = fn13(),
		items = fn14()
	}
	snapshot.played = fn3(snapshot.played)

	M.store(snapshot, a2 == true)
	require("src.game.achievements").onRunEnd(self, false)

	return snapshot
end

function M.beginCampaign(snapshot, a1)
	if type(snapshot) ~= "table" or type(snapshot.endless) == "table" then
		return nil
	end

	snapshot.campaignRun = {
		report = M.new(snapshot, a1, "campaign"),
		ach = require("src.game.achievements").newRun()
	}

	return snapshot.campaignRun
end

function M.exportCampaign(self)
	if type(self) ~= "table" or type(self.endless) == "table" or type(self.campaignRun) ~= "table" then
		return nil
	end

	return {
		report = M.export(self.campaignRun.report),
		ach = require("src.game.achievements").exportRun(self.campaignRun.ach)
	}
end

function M.importCampaign(snapshot, a1)
	if type(snapshot) ~= "table" or type(snapshot.endless) == "table" then
		return nil
	end

	local valType = type(a1) == "table" and M.import(a1.report) or nil

	if valType and valType.mode == "campaign" then
		M.settleResume(valType)
	else
		valType = M.partial(snapshot, 0, "campaign")
	end

	snapshot.campaignRun = {
		report = valType,
		ach = require("src.game.achievements").importRun(type(a1) == "table" and a1.ach or nil)
	}

	return snapshot.campaignRun
end

function M.frame(a1)
	M._drainLedger()

	local gBattlefield = rawget(_G, "battlefield")
	local snapshot = fn19(gBattlefield)

	if not snapshot then
		return
	end

	local cur = snapshot.cur

	if snapshot.ev and type(cur) == "table" and cur.army == nil and gBattlefield.mode == "battle" then
		local ok, res = pcall(fn27, gBattlefield)

		if ok and res then
			cur.army = res
		end
	end

	if snapshot.mode ~= "campaign" then
		return
	end

	a1 = tonumber(a1) or 0

	if a1 > 0 and a1 < 3600 then
		snapshot.clock = (tonumber(snapshot.clock) or 0) + a1
	end

	if snapshot.ledger == 1 then
		M._ledgerTick(snapshot)
	end
end

M.RUSH_REAL = 0.5263157894736842

function M.rush(gBattlefield, a1, a2)
	local v1 = fn19(gBattlefield)

	a1, a2 = tonumber(a1) or 0, math.max(0, tonumber(a2) or 0)

	if not v1 or not (a1 > 0) or not (a1 < 60) then
		return
	end

	local cur = v1.cur

	if type(cur) == "table" then
		cur.rush = (tonumber(cur.rush) or 0) + a1
	end

	local v2 = a1 * M.RUSH_REAL - a2

	if v2 <= 0 then
		return
	end

	v1.played = (tonumber(v1.played) or 0) + v2

	if v1.mode == "campaign" then
		v1.clock = (tonumber(v1.clock) or 0) + v2
	end
end

local function fn32(snapshot)
	local list = {}

	if (tonumber(snapshot.resumes) or 0) > 0 then
		if snapshot.rewound then
			list[#list + 1] = "rewound"
		elseif snapshot.ledger ~= 1 then
			list[#list + 1] = "resumed"
		end
	end

	if snapshot.partial then
		list[#list + 1] = "partial"
	end

	if snapshot.truncated then
		list[#list + 1] = "truncated"
	end

	local gTutorial = rawget(_G, "Tutorial")

	if type(gTutorial) == "table" and gTutorial.isRunning and gTutorial.isRunning() then
		list[#list + 1] = "tutorial"
	end

	return list
end

function M.finishCampaign(self, a1)
	local snapshot = fn19(self)

	if not snapshot or snapshot.mode ~= "campaign" then
		return nil
	end

	if not a1 then
		fn31(snapshot, self, {
			victory = false,
			duration = self._waveTimeAcc,
			allyDeaths = self._allyDeathsWave
		})
	end

	fn6(snapshot)

	local v1 = fn32(snapshot)
	local clock = math.floor((tonumber(snapshot.clock) or 0) * 1000 + 0.5)
	local waves = snapshot.waves[#snapshot.waves]

	snapshot.result = {
		cleared = a1 == true,
		wave = fn2(a1 and (self.clearWaveTarget or waves and waves.wave) or self.wave and self.wave.id),
		time = a1 and clock or nil,
		clock = clock,
		played = fn3(snapshot.played),
		ended = fn2(os.time()),
		cores = fn13(),
		items = fn14(),
		eligible = a1 == true and #v1 == 0,
		why = v1
	}
	snapshot.played = fn3(snapshot.played)

	M.storeCampaign(snapshot)

	if snapshot.result.eligible then
		require("src.leaderboard").submit(snapshot)
	end

	require("src.game.achievements").onRunEnd(self, a1 == true)

	return snapshot
end

function M.note(a1, ...)
	local snapshot = fn19(rawget(_G, "battlefield"))

	if snapshot then
		fn20(snapshot, a1, ...)
	end
end

function M.noteOn(gBattlefield, a1, ...)
	local snapshot = fn19(gBattlefield)

	if snapshot then
		fn20(snapshot, a1, ...)
	end
end

function M.mark()
	return {
		gold = fn7(),
		essence = fn8()
	}
end

local function fn33(a1)
	if type(a1) ~= "table" then
		return ""
	end

	return table.concat({
		fn4(a1.sym),
		fn2(a1.rank),
		s2[a1.grade] or "n"
	}, ":")
end

function M.noteAbsorb(gBattlefield, a1, a2, a3, a4)
	local snapshot = fn19(gBattlefield)

	if not snapshot then
		return
	end

	a4 = type(a4) == "table" and a4 or M.mark()

	fn20(snapshot, "absorb", fn33(a1), fn33(a2), fn2(a3 or a2 and a2.rank), fn7() - fn2(a4.gold), fn8() - fn2(a4.essence))
end

local function fn34(a1)
	return "\"" .. a1:gsub("[%c\"\\]", function(a2)
		if a2 == "\"" then
			return "\\\""
		end

		if a2 == "\\" then
			return "\\\\"
		end

		if a2 == "\n" then
			return "\\n"
		end

		if a2 == "\r" then
			return "\\r"
		end

		if a2 == "\t" then
			return "\\t"
		end

		return ("\\u%04x"):format(a2:byte())
	end) .. "\""
end

local function fn35(a1, a2, a3)
	local valType = type(a1)

	if valType == "string" then
		a2[#a2 + 1] = fn34(a1)
	elseif valType == "number" then
		if a1 ~= a1 or a1 == math.huge or a1 == -math.huge then
			a2[#a2 + 1] = "null"
		elseif a1 == math.floor(a1) and math.abs(a1) < 9007199254740992 then
			a2[#a2 + 1] = ("%d"):format(a1)
		else
			a2[#a2 + 1] = ("%.14g"):format(a1)
		end
	elseif valType == "boolean" then
		a2[#a2 + 1] = a1 and "true" or "false"
	elseif valType == "table" and a3 < 32 then
		local count2 = #a1
		local count3 = 0

		for i in pairs(a1) do
			count3 = count3 + 1
		end

		if count3 == count2 then
			a2[#a2 + 1] = "["

			for j = 1, count2 do
				if j > 1 then
					a2[#a2 + 1] = ","
				end

				fn35(a1[j], a2, a3 + 1)
			end

			a2[#a2 + 1] = "]"
		else
			local list = {}

			for idx in pairs(a1) do
				list[#list + 1] = tostring(idx)
			end

			table.sort(list)

			a2[#a2 + 1] = "{"

			for k, item in ipairs(list) do
				if k > 1 then
					a2[#a2 + 1] = ","
				end

				a2[#a2 + 1] = fn34(item) .. ":"

				local v1 = a1[item]

				if v1 == nil then
					v1 = a1[tonumber(item)]
				end

				fn35(v1, a2, a3 + 1)
			end

			a2[#a2 + 1] = "}"
		end
	else
		a2[#a2 + 1] = "null"
	end
end

function M.json(a1)
	local v1 = {}

	fn35(a1, v1, 0)

	return table.concat(v1)
end

function M.fileName(a1, a2)
	return ("%s/stage%d_%s.txt"):format(M.DIR, fn2(a1), a2)
end

local function fn36(a1, a2, a3)
	if M._write then
		return M._write(a1, a2)
	end

	local v1 = love and love.filesystem

	if not v1 or not v1.write then
		return false
	end

	if v1.createDirectory then
		pcall(v1.createDirectory, a3 or M.DIR)
	end

	local ok, res = pcall(v1.write, a1, a2)

	return ok and res == true
end

local function fn37(a1)
	if M._read then
		return M._read(a1)
	end

	local v1 = love and love.filesystem

	if not v1 or not v1.read or not v1.getInfo or not v1.getInfo(a1, "file") then
		return nil
	end

	local ok, res = pcall(v1.read, a1)

	return ok and type(res) == "string" and res or nil
end

M.LEDGER_EVERY = 5
M.LEDGER_SOON = 1

local s7 = {
	speed = true,
	resume = true
}
local s8 = {
	pay = true,
	spin = true,
	battle = true
}
local proxy2 = setmetatable({}, {
	__mode = "k"
})

local function fn38(a1)
	local count2 = 0

	for i, item in ipairs(type(a1) == "table" and a1 or {}) do
		local valType = type(item) == "string" and item:match("^[^|]*|[^|]*|([^|]*)")

		if valType and not s7[valType] then
			count2 = count2 + 1
		end
	end

	return count2
end

function M.ledgerFileName(a1)
	return ("%s/ledger_stage%d.txt"):format(M.CAMPAIGN_DIR, fn2(a1))
end

local s9
local s10
local s11
local count = 0
local s12 = {}

local function fn39(a1, a2)
	if jit then
		jit.off()
	end

	require("love.thread")
	require("love.filesystem")
	require("love.timer")

	repeat
		local v1 = a1:demand()
		local valType = type(v1) ~= "table"
		local v2 = {}
		local list = {}

		if not valType then
			v2[v1.name], list[1] = v1, v1.name
		end

		while not valType do
			local v3 = a1:pop()

			if v3 == nil then
				break
			end

			if type(v3) ~= "table" then
				valType = true

				break
			end

			if not v2[v3.name] then
				list[#list + 1] = v3.name
			end

			v2[v3.name] = v3
		end

		for i, item in ipairs(list) do
			local v4 = v2[item]
			local now = love.timer.getTime()

			if v4.dir then
				pcall(love.filesystem.createDirectory, v4.dir)
			end

			local ok, res = pcall(love.filesystem.write, v4.name, v4.content)

			a2:push({
				name = v4.name,
				seq = v4.seq,
				ok = ok and res == true,
				seconds = love.timer.getTime() - now
			})
		end
	until valType
end

local function fn40()
	local v1 = love and love.filesystem

	if not v1 or not v1.write or M._write then
		return false
	end

	local ok, res = pcall(debug.getinfo, v1.write, "S")

	return ok and type(res) == "table" and res.what == "C"
end

local function fn41()
	if s9 ~= nil then
		return s9 ~= false and s9:isRunning()
	end

	if not fn40() or not love.thread or not love.thread.newThread or not love.filesystem.newFileData then
		return false
	end

	local ok, res = pcall(function()
		return love.thread.newThread(love.filesystem.newFileData(string.dump(fn39), "ledger_writer.lua"))
	end)

	if not ok or not res then
		s9 = false

		return false
	end

	s10, s11 = love.thread.newChannel(), love.thread.newChannel()

	res:start(s10, s11)

	s9 = res

	return true
end

local function fn42()
	if not s11 then
		return
	end

	while true do
		local v1 = s11:pop()

		if type(v1) ~= "table" then
			break
		end

		local name = s12[v1.name]

		if name and name.seq == v1.seq and v1.ok then
			s12[v1.name] = nil
		end

		local seconds = tonumber(v1.seconds) or 0
		local loaded = package.loaded["src.runtime_diagnostics"]

		if seconds >= 0.25 and type(loaded) == "table" and loaded.recordOperation then
			pcall(loaded.recordOperation, "ledger write on its worker", seconds, tostring(v1.name))
		end
	end
end

M._drainLedger = fn42

function M.ledgerOnWorker()
	return s9 ~= nil and s9 ~= false and s9:isRunning()
end

function M.ledgerSettled()
	fn42()

	return next(s12) == nil
end

function M.closeLedger()
	if s9 and s9:isRunning() then
		s10:push("stop")
		s9:wait()
	end

	fn42()

	s9 = false
end

local function fn43(snapshot)
	local v1 = proxy2[snapshot] or {}

	proxy2[snapshot] = v1
	v1.at, v1.dirty = tonumber(snapshot.clock) or 0, false

	local v2 = "return " .. require("src.save").serialize({
		runId = snapshot.runId,
		n = fn38(snapshot.inputs),
		clock = tonumber(snapshot.clock) or 0,
		played = tonumber(snapshot.played) or 0
	})
	local v3 = M.ledgerFileName(snapshot.stage)

	if fn41() then
		count = count + 1
		s12[v3] = {
			seq = count,
			content = v2
		}

		s10:push({
			seq = count,
			name = v3,
			dir = M.CAMPAIGN_DIR,
			content = v2
		})

		return true
	end

	return fn36(v3, v2, M.CAMPAIGN_DIR)
end

function M.readLedger(a1)
	local v1 = M.ledgerFileName(a1)

	fn42()

	local v2 = s12[v1]
	local content = v2 and v2.content or fn37(v1)

	if not content then
		return nil
	end

	local safeLuaTableDecode = require("src.data.safe_lua_table").decode(content)

	return type(safeLuaTableDecode) == "table" and safeLuaTableDecode or nil
end

function M._ledgerNote(snapshot, a1)
	if s7[a1] then
		return
	end

	if s8[a1] then
		fn43(snapshot)

		return
	end

	local v1 = proxy2[snapshot] or {}

	proxy2[snapshot] = v1
	v1.dirty = true
end

function M._ledgerTick(snapshot)
	local v1 = proxy2[snapshot]

	if not v1 or v1.at == nil then
		fn43(snapshot)

		return
	end

	local v2 = (tonumber(snapshot.clock) or 0) - v1.at

	if v2 >= M.LEDGER_EVERY or v2 < 0 or v1.dirty and v2 >= M.LEDGER_SOON then
		fn43(snapshot)
	end
end

function M.settleResume(snapshot)
	if type(snapshot) ~= "table" or snapshot.ledger ~= 1 then
		return snapshot
	end

	local list = {}

	for i, input in ipairs(snapshot.inputs or {}) do
		list[i] = input
	end

	if #list > 0 and tostring(list[#list]):match("^[^|]*|[^|]*|resume") then
		list[#list] = nil
	end

	local ledger = M.readLedger(snapshot.stage)
	local valType = type(ledger) == "table" and ledger.runId == snapshot.runId

	if not valType or fn2(ledger.n) > fn38(list) then
		snapshot.rewound = true
	end

	if valType then
		for j, item in ipairs({
			"clock",
			"played"
		}) do
			local v1 = tonumber(ledger[item])

			if v1 and v1 == v1 and v1 < 10000000 and v1 > (tonumber(snapshot[item]) or 0) then
				snapshot[item] = v1
			end
		end
	end

	fn43(snapshot)

	return snapshot
end

function M.store(snapshot, a1)
	local v1 = "return " .. require("src.save").serialize(snapshot)
	local v2 = fn36(M.fileName(snapshot.stage, "last"), v1)

	v2 = (not a1 or fn36(M.fileName(snapshot.stage, "best"), v1)) and v2

	return v2
end

function M.read(a1, a2)
	local v1 = fn37(M.fileName(a1, a2))

	if not v1 then
		return nil
	end

	local safeLuaTableDecode = require("src.data.safe_lua_table").decode(v1)

	return type(safeLuaTableDecode) == "table" and safeLuaTableDecode.format == M.FORMAT and safeLuaTableDecode or nil
end

function M.campaignFileName(a1, a2, a3)
	return ("%s/stage%d_d%d_%s.txt"):format(M.CAMPAIGN_DIR, fn2(a1), fn2(a2), a3)
end

function M.readCampaign(a1, a2, a3)
	local v1 = fn37(M.campaignFileName(a1, a2, a3))

	if not v1 then
		return nil
	end

	local safeLuaTableDecode = require("src.data.safe_lua_table").decode(v1)

	return type(safeLuaTableDecode) == "table" and safeLuaTableDecode.format == M.FORMAT and safeLuaTableDecode.mode == "campaign" and safeLuaTableDecode or nil
end

local s13 = {}

function M.campaignBest(a1, a2)
	local v1 = fn2(a1) .. ":" .. fn2(a2)

	if s13[v1] == nil then
		local campaign = M.readCampaign(a1, a2, "best")

		s13[v1] = campaign and campaign.result and tonumber(campaign.result.time) or false
	end

	return s13[v1] or nil
end

function M.storeCampaign(snapshot)
	local result = snapshot.result or {}
	local v1 = fn2(snapshot.stage) .. ":" .. fn2(snapshot.difficulty)
	local v2 = M.campaignBest(snapshot.stage, snapshot.difficulty)

	result.newBest = result.eligible == true and (not v2 or v2 > result.time) or nil
	result.bestTime = result.newBest and result.time or v2

	local v3 = "return " .. require("src.save").serialize(snapshot)
	local v4 = fn36(M.campaignFileName(snapshot.stage, snapshot.difficulty, "last"), v3, M.CAMPAIGN_DIR)

	if result.newBest then
		v4 = fn36(M.campaignFileName(snapshot.stage, snapshot.difficulty, "best"), v3, M.CAMPAIGN_DIR) and v4
		s13[v1] = result.time
	end

	return v4
end

function M.finishedCampaign(self)
	local valType = type(self) == "table" and self.campaignRun
	local valType2 = type(valType) == "table" and valType.report

	if type(valType2) == "table" and valType2.mode == "campaign" and type(valType2.result) == "table" then
		return valType2
	end

	return nil
end

function M._resetCampaignBest()
	s13 = {}
end

return M
