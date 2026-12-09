if jit then
	jit.off(true, true)
end

local M = {}

M.STAGES = 6
M.DIFFICULTIES = 3
M.NORMAL = 2
M.HARD = 3
M.START_DELAY = 2
M.RETRY_WAIT = 60
M.STATS_RETRY = 1
M.HOUR = 3600
M.SPIN_LINES = 4
M.BLAST_SYMBOLS = 6
M.NUDGE_LINES = 3
M.BLAST_LINES = 4
M.SPIN_UNITS = 8
M.FIVE_RANK3 = 5
M.SOLO_WAVE = 5
M.FEW_UNITS = 3
M.FREE_SLOT_OPTION = "14"
M.ABSORB_LV = 100
M.GOLD = 10000
M.JUDGEMENT_WAVE = 5
M.ABSORB_LINES = {
	"W",
	"A",
	"S",
	"M",
	"H",
	"D"
}
M.LIST = {
	{
		id = "ACH_FIRST_WIN",
		kind = "win"
	},
	{
		id = "ACH_FIRST_CLEAR",
		kind = "clearAny"
	},
	{
		id = "ACH_HARD_S1",
		kind = "clear",
		stage = 1,
		difficulty = M.HARD
	},
	{
		id = "ACH_HARD_S2",
		kind = "clear",
		stage = 2,
		difficulty = M.HARD
	},
	{
		id = "ACH_HARD_S3",
		kind = "clear",
		stage = 3,
		difficulty = M.HARD
	},
	{
		id = "ACH_HARD_S4",
		kind = "clear",
		stage = 4,
		difficulty = M.HARD
	},
	{
		id = "ACH_HARD_S5",
		kind = "clear",
		stage = 5,
		difficulty = M.HARD
	},
	{
		id = "ACH_HARD_S6",
		kind = "clear",
		stage = 6,
		difficulty = M.HARD
	},
	{
		id = "ACH_ALL_CLEARS",
		kind = "clearAll"
	},
	{
		id = "ACH_ENDLESS_10",
		wave = 11,
		kind = "reach"
	},
	{
		id = "ACH_ENDLESS_50",
		medal = "bronze",
		kind = "reach"
	},
	{
		id = "ACH_ENDLESS_70",
		medal = "silver",
		kind = "reach"
	},
	{
		id = "ACH_ENDLESS_90",
		medal = "gold",
		kind = "reach"
	},
	{
		id = "ACH_ENDLESS_110",
		medal = "abyss",
		kind = "reach"
	},
	{
		id = "ACH_ENDLESS_130",
		wave = 130,
		kind = "reach"
	},
	{
		id = "ACH_ENDLESS_ALL_ABYSS",
		medal = "abyss",
		kind = "reachAll"
	},
	{
		id = "ACH_RANKED",
		kind = "event"
	},
	{
		id = "ACH_SPEEDRUN",
		kind = "event"
	},
	{
		id = "ACH_JACKPOT",
		kind = "event"
	},
	{
		id = "ACH_FIRST_JUDGEMENT_LOSS",
		hidden = true,
		kind = "event"
	},
	{
		id = "ACH_FOUR_LINES",
		kind = "event"
	},
	{
		id = "ACH_STONE",
		kind = "event"
	},
	{
		id = "ACH_BLAST_6",
		kind = "event"
	},
	{
		id = "ACH_QUEST_30",
		need = 30,
		kind = "count",
		count = "quests"
	},
	{
		id = "ACH_ABSORB",
		kind = "event"
	},
	{
		id = "ACH_RANK3",
		kind = "event"
	},
	{
		id = "ACH_LEGENDARY",
		kind = "event"
	},
	{
		id = "ACH_PRISM",
		kind = "event"
	},
	{
		id = "ACH_IMPRINT",
		kind = "event"
	},
	{
		id = "ACH_SYNERGY_MAX",
		kind = "event"
	},
	{
		id = "ACH_SYNERGY_ALL",
		count = "factions",
		kind = "count"
	},
	{
		id = "ACH_FIVE_RANK3",
		kind = "event"
	},
	{
		id = "ACH_ABSORB_SIX",
		kind = "event"
	},
	{
		id = "ACH_ABSORB_LV100",
		kind = "event"
	},
	{
		id = "ACH_JOKERS_2",
		hidden = true,
		kind = "event"
	},
	{
		id = "ACH_NO_BASE_DAMAGE",
		kind = "event"
	},
	{
		id = "ACH_NO_DEATHS",
		kind = "event"
	},
	{
		id = "ACH_NORMAL_ONLY_BOSS",
		kind = "event"
	},
	{
		id = "ACH_SOLO_WIN",
		kind = "event"
	},
	{
		id = "ACH_CLOSE_CALL",
		kind = "event"
	},
	{
		id = "ACH_NO_SHOP",
		kind = "event"
	},
	{
		id = "ACH_JUDGE_CLEAN",
		kind = "event"
	},
	{
		id = "ACH_GOLD_10000",
		kind = "event"
	},
	{
		id = "ACH_LAST_HEART",
		hidden = true,
		kind = "event"
	},
	{
		id = "ACH_DAVID",
		kind = "event"
	},
	{
		id = "ACH_THREE_UNITS",
		kind = "event"
	},
	{
		id = "ACH_BABYLON",
		kind = "event"
	},
	{
		id = "ACH_NO_RANK2",
		kind = "event"
	},
	{
		id = "ACH_LOYAL",
		kind = "event"
	},
	{
		id = "ACH_NO_ASSIST",
		kind = "event"
	},
	{
		id = "ACH_NUDGE_3LINES",
		kind = "event"
	},
	{
		id = "ACH_BLAST_4LINES",
		kind = "event"
	},
	{
		id = "ACH_PURE_FACTION",
		kind = "event"
	},
	{
		id = "ACH_EIGHT_SUMMONS",
		kind = "event"
	},
	{
		id = "ACH_CODEX_UNITS",
		count = "codex",
		kind = "count",
		set = "units"
	},
	{
		id = "ACH_CODEX_ENEMIES",
		count = "codex",
		kind = "count",
		set = "enemies"
	},
	{
		id = "ACH_CODEX_CORES",
		count = "codex",
		kind = "count",
		set = "cores"
	},
	{
		id = "ACH_CODEX_ITEMS",
		count = "codex",
		kind = "count",
		set = "items"
	},
	{
		id = "ACH_UPGRADE_30",
		need = 30,
		kind = "count",
		count = "upgrades"
	},
	{
		id = "ACH_UPGRADE_ALL",
		count = "upgrades",
		kind = "count"
	},
	{
		id = "ACH_PLAY_50H",
		need = 50,
		kind = "count",
		count = "hours"
	},
	{
		id = "ACH_RUNS_100",
		need = 100,
		kind = "count",
		count = "runs"
	},
	{
		id = "ACH_BOSS_100",
		need = 100,
		kind = "count",
		count = "bosses"
	},
	{
		id = "ACH_ALL",
		count = "all",
		kind = "count"
	}
}

local s1 = {}

for i, item in ipairs(M.LIST) do
	s1[item.id] = item
end

local function fn1()
	return {
		played = 0,
		won = false,
		runs = 0,
		bosses = 0,
		unlocked = {},
		reach = {},
		quests = {},
		factions = {}
	}
end

local s2 = fn1()
local s3 = {}
local total = 0
local s4 = 0
local s5 = false
local s6
local s7 = {}
local s8 = {
	units = 0
}

local function fn2()
	return M._steam or require("src.steam_client")
end

local function fn3()
	return M._fs or love and love.filesystem
end

local function fn4()
	return M._endless or require("src.game.endless")
end

local function fn5(a1, a2, a3)
	local v1 = tonumber(a1)

	if not v1 or v1 ~= v1 or v1 == math.huge or v1 == -math.huge then
		return nil
	end

	local v2 = math.floor(v1)

	if a2 and v2 < a2 or a3 and a3 < v2 then
		return nil
	end

	return v2
end

local function fn6(a1)
	local count = 0

	for j in pairs(a1) do
		count = count + 1
	end

	return count
end

local function fn7()
	if M._pushes ~= nil then
		return M._pushes
	end

	local v1 = fn3()

	if not v1 or not v1.getInfo then
		return false
	end

	if v1.getInfo("release.flag", "file") then
		local ok, res = pcall(v1.read, "release.flag")

		return ok and type(res) == "string" and res:lower():match("^%s*(.-)%s*$") == "full"
	end

	if v1.getInfo("build_release.flag", "file") then
		return false
	end

	return os and os.getenv and os.getenv("SLOTBOUND_ACH_DEV") == "1" or false
end

local function fn8(snapshot)
	return type(snapshot) == "table" and not snapshot.sandboxMode
end

local function fn9()
	return rawget(_G, "battlefield")
end

local function fn10()
	local gTutorial = rawget(_G, "Tutorial")

	return type(gTutorial) == "table" and type(gTutorial.isRunning) == "function" and gTutorial.isRunning() == true
end

local function fn11(snapshot)
	if snapshot.wave then
		return snapshot.wave
	end

	for j, item2 in ipairs(fn4().MEDALS or {}) do
		if item2.id == snapshot.medal then
			return item2.wave
		end
	end

	return nil
end

local function fn12(a1, a2, a3)
	if type(a1) ~= "table" then
		return false
	end

	local v1 = a1[a2] or a1[tostring(a2)]

	return type(v1) == "table" and (v1[a3] == true or v1[tostring(a3)] == true)
end

local function fn13(a1)
	for j = 1, M.STAGES do
		for k = 1, M.DIFFICULTIES do
			if fn12(a1, j, k) then
				return true
			end
		end
	end

	return false
end

local function fn14()
	local v1 = 0

	for j = 1, M.STAGES do
		v1 = math.max(v1, s2.reach[j] or 0)
	end

	return v1
end

local function fn15()
	local okFaction, Faction = pcall(require, "src.data.faction")

	return okFaction and type(Faction) == "table" and type(Faction.ids) == "table" and #Faction.ids or 10
end

local function fn16()
	local upgrade = M._upgrade or package.loaded["src.ui.upgrade"]

	if type(upgrade) ~= "table" or type(upgrade.boughtCount) ~= "function" then
		return nil
	end

	local v1, v2, v3 = pcall(upgrade.boughtCount)

	if not v1 or not tonumber(v3) or v3 <= 0 then
		return nil
	end

	return tonumber(v2) or 0, v3
end

local function fn17(a1, a2)
	local discovery = M._discovery or package.loaded["src.game.discovery"]

	if type(discovery) ~= "table" or type(discovery.size) ~= "function" then
		return nil
	end

	local v1 = discovery.size(a1) or 0
	local v2 = s7[a1]

	if v2 and v2.size == v1 then
		return v2.have, v2.need
	end

	if a2 and v1 <= 0 then
		return nil
	end

	local collection = M._collection

	if not collection then
		local okCollection, Collection = pcall(require, "src.ui.collection")

		collection = okCollection and Collection or nil
	end

	if type(collection) ~= "table" or type(collection.completion) ~= "function" then
		return nil
	end

	local v3, v4, v5 = pcall(collection.completion, a1)

	if not v3 or not tonumber(v5) or v5 <= 0 then
		return nil
	end

	s7[a1] = {
		size = v1,
		have = tonumber(v4) or 0,
		need = v5
	}

	return s7[a1].have, v5
end

local function fn18(snapshot, a1)
	local count = snapshot.count

	if count == "quests" then
		return fn6(s2.quests), snapshot.need
	elseif count == "factions" then
		return fn6(s2.factions), fn15()
	elseif count == "hours" then
		return math.floor(s2.played / M.HOUR), snapshot.need
	elseif count == "runs" then
		return s2.runs, snapshot.need
	elseif count == "bosses" then
		return s2.bosses, snapshot.need
	elseif count == "upgrades" then
		local v1, v2 = fn16()

		if not v1 then
			return nil
		end

		return math.min(v1, snapshot.need or v2), snapshot.need or v2
	elseif count == "codex" then
		return fn17(snapshot.set, a1)
	elseif count == "all" then
		local count2 = 0

		for j in pairs(s2.unlocked) do
			if j ~= snapshot.id then
				count2 = count2 + 1
			end
		end

		return count2, #M.LIST - 1
	end

	return nil
end

local function fn19(snapshot, a1)
	if snapshot.kind == "win" then
		return s2.won
	elseif snapshot.kind == "clearAny" then
		return fn13(a1)
	elseif snapshot.kind == "clear" then
		return fn12(a1, snapshot.stage, snapshot.difficulty)
	elseif snapshot.kind == "clearAll" then
		for j = 1, M.STAGES do
			for k = 1, M.DIFFICULTIES do
				if not fn12(a1, j, k) then
					return false
				end
			end
		end

		return true
	elseif snapshot.kind == "reach" then
		local v1 = fn11(snapshot)

		return v1 ~= nil and v1 <= fn14()
	elseif snapshot.kind == "reachAll" then
		local v2 = fn11(snapshot)

		if not v2 then
			return false
		end

		for i2 = 1, M.STAGES do
			if v2 > (s2.reach[i2] or 0) then
				return false
			end
		end

		return true
	elseif snapshot.kind == "count" then
		local v3, v4 = fn18(snapshot, true)

		return v3 ~= nil and v4 ~= nil and v4 > 0 and v4 <= v3
	end

	return false
end

local ACH_ALL = s1.ACH_ALL

function M.unlock(a1)
	if not s1[a1] or s2.unlocked[a1] then
		return false
	end

	s2.unlocked[a1] = os and os.time and os.time() or 0
	s4 = 0

	if a1 ~= ACH_ALL.id and not s2.unlocked[ACH_ALL.id] and fn19(ACH_ALL) then
		M.unlock(ACH_ALL.id)
	end

	return true
end

local unlock = M.unlock

local function fn20(a1)
	if type(a1) == "table" then
		s6 = a1
	end

	if fn13(a1) or fn14() >= 2 then
		s2.won = true
	end

	local count = 0

	for j, snapshot in ipairs(M.LIST) do
		if not s2.unlocked[snapshot.id] and fn19(snapshot, a1) and M.unlock(snapshot.id) then
			count = count + 1
		end
	end

	return count
end

local function fn21(a1, a2)
	local v1 = fn5(a1, 1, M.STAGES)
	local v2 = fn5(a2, 0)

	if v1 and v2 and v2 > (s2.reach[v1] or 0) then
		s2.reach[v1] = v2
	end
end

local function fn22()
	local v1 = fn4()

	if type(v1.best) ~= "function" then
		return
	end

	for j = 1, M.STAGES do
		local v2 = v1.best(j)

		if type(v2) == "table" then
			fn21(j, v2.wave)
		end
	end
end

local function fn23(a1, a2)
	local seen = {}
	local count = 0

	for k, v in pairs(type(a1) == "table" and a1 or {}) do
		if v == true and type(k) == "string" and #k <= 40 and k:match("^[%w_]+$") and count < a2 then
			seen[k] = true
			count = count + 1
		end
	end

	return seen
end

function M.load(self, a1)
	s2 = fn1()
	s3, s4, s6, s5 = {}, 0, nil, false
	s7, s8 = {}, {
		units = 0
	}

	if type(self) == "table" then
		for k, v in pairs(type(self.unlocked) == "table" and self.unlocked or {}) do
			if s1[k] then
				s2.unlocked[k] = tonumber(v) or 0
			end
		end

		for k2, v2 in pairs(type(self.reach) == "table" and self.reach or {}) do
			fn21(k2, v2)
		end

		s2.won = self.won == true
		s2.quests = fn23(self.quests, 200)
		s2.factions = fn23(self.factions, 40)
		s2.played = math.max(0, tonumber(self.played) or 0)
		s2.runs = fn5(self.runs, 0) or 0
		s2.bosses = fn5(self.bosses, 0) or 0
	end

	fn22()
	fn20(a1)
end

function M.serialize()
	local v1 = {}
	local v3 = {}
	local seen = {}
	local seen2 = {}

	for k, v in pairs(s2.unlocked) do
		v1[k] = v
	end

	for k2, v2 in pairs(s2.reach) do
		v3[k2] = v2
	end

	for j in pairs(s2.quests) do
		seen[j] = true
	end

	for idx in pairs(s2.factions) do
		seen2[idx] = true
	end

	return {
		version = 2,
		unlocked = v1,
		reach = v3,
		won = s2.won,
		quests = seen,
		factions = seen2,
		played = math.floor(s2.played),
		runs = s2.runs,
		bosses = s2.bosses
	}
end

function M.fromProgress(self)
	fn22()
	fn20(type(self) == "table" and self.clearedDifficulties or nil)

	return M.serialize()
end

function M.newRun()
	return {
		star2 = false,
		most = 0,
		assist = false,
		bought = false,
		judge = 0,
		deaths = 0,
		hit = false
	}
end

function M.exportRun(self)
	if type(self) ~= "table" then
		return nil
	end

	return {
		hit = self.hit == true,
		deaths = fn5(self.deaths, 0) or 0,
		judge = fn5(self.judge, 0) or 0,
		bought = self.bought == true,
		assist = self.assist == true,
		most = fn5(self.most, 0) or 0,
		star2 = self.star2 == true,
		left = fn5(self.left, 0),
		partial = self.partial == true or nil
	}
end

function M.importRun(a1)
	if type(a1) ~= "table" then
		local v1 = M.newRun()

		v1.partial = true

		return v1
	end

	return M.exportRun(a1)
end

local function fn24(snapshot)
	if not fn8(snapshot) or type(snapshot.endless) == "table" or type(snapshot.campaignRun) ~= "table" then
		return nil
	end

	local campaignRun = snapshot.campaignRun

	if type(campaignRun.ach) ~= "table" then
		campaignRun.ach = M.importRun(nil)
	end

	return campaignRun.ach
end

M.runOf = fn24

local s9 = {
	"isSummon",
	"isShadowMinion",
	"isGuardianGolem",
	"isDecoyDummy",
	"isClone",
	"isFireSpirit",
	"isUndyingSoul",
	"isHusk"
}

local function fn25(a1)
	if type(a1) ~= "table" then
		return false
	end

	for j, item2 in ipairs(s9) do
		if a1[item2] then
			return false
		end
	end

	return true
end

local function fn26(bf)
	local list = {}
	local valType = type(bf.rosterUnits) == "table" and bf.rosterUnits or {}
	local valType2 = type(bf.rosterSpawnMeta) == "table" and bf.rosterSpawnMeta or {}
	local valType3 = type(bf.rosterSymbols) == "table" and bf.rosterSymbols or {}

	if #valType3 == 0 then
		for j, item2 in ipairs(valType) do
			if fn25(item2) and item2.sym ~= nil then
				list[#list + 1] = item2
			end
		end

		return list
	end

	for k, item3 in ipairs(valType3) do
		local v1 = valType[k]

		if type(v1) ~= "table" then
			local valType4 = type(valType2[k]) == "table" and valType2[k] or {}

			v1 = {
				sym = item3,
				rank = valType4.rankOverride or 1,
				grade = valType4.grade
			}
		end

		if fn25(v1) then
			list[#list + 1] = v1
		end
	end

	return list
end

local function fn27(bf)
	local lastBattleDpsRows = bf._lastBattleDpsRows

	if type(lastBattleDpsRows) ~= "table" then
		return fn26(bf)
	end

	local list = {}

	for j, lastBattleDpsRow in ipairs(lastBattleDpsRows) do
		if type(lastBattleDpsRow) == "table" and lastBattleDpsRow.kind == "roster" and fn25(lastBattleDpsRow.unit) then
			list[#list + 1] = lastBattleDpsRow.unit
		end
	end

	return list
end

local function fn28(a1)
	local count = 0

	for j, item2 in ipairs(a1) do
		local v1 = false

		for k, opt in ipairs(item2.randomOptions or item2.randomOption and {
			item2.randomOption
		} or {}) do
			if type(opt) == "table" and tostring(opt.id) == M.FREE_SLOT_OPTION then
				v1 = true

				break
			end
		end

		if not v1 then
			count = count + 1
		end
	end

	if #a1 > 0 and count < 1 then
		count = 1
	end

	return count
end

local function fn29(a1)
	return tonumber(a1.rank or a1.star) or 1
end

local function fn30(a1)
	return a1.grade or "normal"
end

local function fn31(a1)
	local okFaction, Faction = pcall(require, "src.data.faction")

	if not okFaction or type(Faction) ~= "table" or type(Faction.getForUnit) ~= "function" then
		return nil
	end

	local list = {}

	for j, item2 in ipairs(a1) do
		local forUnit = Faction.getForUnit(item2)

		if not forUnit then
			return nil
		end

		list[#list + 1] = forUnit
	end

	return list
end

local function fn32(a1, snapshot, opts, a2)
	local baseStart = tonumber(opts.baseStart)
	local baseLeft = tonumber(opts.baseLeft)

	if baseStart and baseLeft and baseLeft < baseStart then
		a1.hit = true
	end

	if baseLeft then
		a1.left = math.floor(baseLeft)
	end

	local v1 = fn26(snapshot)

	a1.most = math.max(fn5(a1.most, 0) or 0, fn28(v1))

	for j, item2 in ipairs(v1) do
		if fn29(item2) >= 2 then
			a1.star2 = true
		end

		if a2 == 1 then
			item2.achFirst = true
		end
	end
end

local function fn33(snapshot, opts, a1)
	local v1 = a1 > 0 and a1 % 10 == 0

	if v1 then
		s2.bosses = s2.bosses + 1
	end

	local v2 = fn27(snapshot)
	local count = 0
	local count2 = 0

	for j, item2 in ipairs(v2) do
		if fn29(item2) >= 3 then
			count = count + 1
		end

		if fn30(item2) == "normal" then
			count2 = count2 + 1
		end
	end

	if count >= M.FIVE_RANK3 then
		unlock("ACH_FIVE_RANK3")
	end

	if #v2 == 1 and a1 >= M.SOLO_WAVE then
		unlock("ACH_SOLO_WIN")
	end

	if v1 and #v2 > 0 and count2 == #v2 then
		unlock("ACH_NORMAL_ONLY_BOSS")
	end

	if v1 and #v2 == 1 and count2 == 1 and #fn26(snapshot) == 1 then
		unlock("ACH_DAVID")
	end

	local baseLeft = tonumber(opts.baseLeft) or tonumber(opts.basehp)

	if baseLeft and math.floor(baseLeft) == 1 then
		unlock("ACH_CLOSE_CALL")
	end
end

function M.onWaveEnd(snapshot, opts)
	if not fn8(snapshot) or type(opts) ~= "table" then
		return
	end

	local v1 = fn5(opts.waveId, 0) or 0
	local v2 = fn24(snapshot)

	if v2 then
		fn32(v2, snapshot, opts, v1)
	end

	if not opts.victory then
		if v1 == M.JUDGEMENT_WAVE and not fn10() then
			unlock("ACH_FIRST_JUDGEMENT_LOSS")
		end

		return
	end

	s2.won = true

	local v3 = fn4()

	if v3.isActive and v3.isActive(snapshot) then
		fn21(snapshot.stage or snapshot.currentStage, v1 + 1)
	end

	fn33(snapshot, opts, v1)
	fn20(nil)
end

function M.onAllyDeath(snapshot, a1)
	local v1 = fn24(snapshot)

	if not v1 or not fn25(a1) or a1.rosterIndex == nil then
		return
	end

	v1.deaths = (fn5(v1.deaths, 0) or 0) + 1

	if snapshot.isJudgementWave then
		v1.judge = (fn5(v1.judge, 0) or 0) + 1
	end
end

function M.onRunEnd(snapshot, a1)
	if not fn8(snapshot) or fn10() then
		return
	end

	s2.runs = s2.runs + 1

	if a1 and type(snapshot.endless) ~= "table" then
		local v1 = fn5(snapshot.difficulty, 1, M.DIFFICULTIES) or 1
		local v2 = fn24(snapshot)
		local v3 = fn26(snapshot)

		if v2 and v2.left == 1 then
			unlock("ACH_LAST_HEART")
		end

		if v2 and not v2.partial then
			local star2 = v2.star2

			for j, item2 in ipairs(v3) do
				if fn29(item2) >= 2 then
					star2 = true
				end
			end

			if v1 >= M.NORMAL then
				if not v2.hit then
					unlock("ACH_NO_BASE_DAMAGE")
				end

				if (v2.deaths or 0) == 0 then
					unlock("ACH_NO_DEATHS")
				end

				if not v2.bought then
					unlock("ACH_NO_SHOP")
				end

				if (v2.judge or 0) == 0 then
					unlock("ACH_JUDGE_CLEAN")
				end

				if not star2 then
					unlock("ACH_NO_RANK2")
				end

				if not v2.assist then
					unlock("ACH_NO_ASSIST")
				end
			end

			if v1 >= M.HARD and (v2.most or 0) > 0 and v2.most <= M.FEW_UNITS then
				unlock("ACH_THREE_UNITS")
			end
		end

		for k, item3 in ipairs(v3) do
			if item3.achFirst then
				unlock("ACH_LOYAL")

				break
			end
		end

		if v1 >= M.HARD and #v3 >= 2 then
			local v4 = fn31(v3)

			if v4 then
				local seen = {}
				local count = 0

				for i2, item4 in ipairs(v4) do
					if not seen[item4] then
						seen[item4] = true
						count = count + 1
					end
				end

				if count == #v4 then
					unlock("ACH_BABYLON")
				end

				if count == 1 then
					unlock("ACH_PURE_FACTION")
				end
			end
		end
	end

	fn20(nil)
end

local s10 = {
	"allWinningLinesAfterNudge",
	"allWinningLinesAfterCascade",
	"allWinningLinesAfterTorch",
	"allWinningLinesAfterCube",
	"winningLines"
}

function M.onSlotWin(slotMachine)
	if not fn8(fn9()) or type(slotMachine) ~= "table" or slotMachine._burstberry then
		return
	end

	local gSlot = rawget(_G, "slot")
	local valType = type(gSlot) == "table" and gSlot.grid or slotMachine.grid
	local okSlot, Slot = pcall(require, "src.game.slot")

	if okSlot and Slot.isJackpotGrid and Slot.isJackpotGrid(valType) then
		unlock("ACH_JACKPOT")
	end

	local v1

	for j, item2 in ipairs(s10) do
		if type(slotMachine[item2]) == "table" then
			v1 = slotMachine[item2]

			break
		end
	end

	local count = 0

	for k, item3 in ipairs(v1 or {}) do
		if tonumber(item3) and item3 >= 1 and item3 <= 8 then
			count = count + 1
		end
	end

	if count >= M.SPIN_LINES then
		unlock("ACH_FOUR_LINES")
	end
end

function M.onAssist()
	local v1 = fn24(fn9())

	if v1 then
		v1.assist = true
	end
end

function M.onNudge(a1)
	if not fn8(fn9()) then
		return
	end

	if (tonumber(a1) or 0) >= M.NUDGE_LINES then
		unlock("ACH_NUDGE_3LINES")
	end
end

function M.onBlast(a1, a2)
	if not fn8(fn9()) then
		return
	end

	if (tonumber(a1) or 0) >= M.BLAST_SYMBOLS then
		unlock("ACH_BLAST_6")
	end

	if (tonumber(a2) or 0) >= M.BLAST_LINES then
		unlock("ACH_BLAST_4LINES")
	end
end

function M.onStone()
	if fn8(fn9()) then
		unlock("ACH_STONE")
	end
end

function M.onQuestDone(self)
	if not fn8(fn9()) or type(self) ~= "string" or not self:match("^[%w_]+$") then
		return
	end

	if not s2.quests[self] then
		s2.quests[self] = true

		fn20(nil)
	end
end

function M.onBuy()
	local v1 = fn24(fn9())

	if v1 then
		v1.bought = true
	end
end

function M.onSpawn(bf, a1, a2)
	if not fn8(bf) then
		return
	end

	local valType = type(a2) == "table" and a2.grade or nil

	if valType == "legendary" then
		unlock("ACH_LEGENDARY")
	elseif valType == "prism" then
		unlock("ACH_PRISM")
	end

	local count = 0

	for j, rosterSymbol in ipairs(type(bf.rosterSymbols) == "table" and bf.rosterSymbols or {}) do
		if rosterSymbol == "Joker" or rosterSymbol == "J" then
			count = count + 1
		end
	end

	if count >= 2 then
		unlock("ACH_JOKERS_2")
	end

	local gSlot = rawget(_G, "slot")
	local valType2 = type(gSlot) == "table" and gSlot.result or nil
	local valType3 = type(valType2) == "table" and valType2.winSeq or nil

	if type(valType3) == "table" and valType3.active then
		if s8.result ~= valType2 then
			s8.result, s8.units = valType2, 0
		end

		s8.units = s8.units + 1

		if s8.units >= M.SPIN_UNITS then
			unlock("ACH_EIGHT_SUMMONS")
		end
	end
end

function M.onAbsorb(snapshot, a1, a2, a3)
	if not fn8(snapshot) or type(a2) ~= "table" then
		return
	end

	unlock("ACH_ABSORB")

	local v1 = tonumber(a3) or fn29(a2)

	if v1 >= 3 then
		unlock("ACH_RANK3")
	end

	if v1 >= 2 then
		local v2 = fn24(snapshot)

		if v2 then
			v2.star2 = true
		end
	end

	for k, v in pairs(type(a2.imprints) == "table" and a2.imprints or {}) do
		if v then
			unlock("ACH_IMPRINT")

			break
		end
	end

	if (tonumber(a2.absorbLV) or 0) >= M.ABSORB_LV then
		unlock("ACH_ABSORB_LV100")
	end

	local valType = type(a2.absorbedSymbols) == "table" and a2.absorbedSymbols or {}
	local v3 = true

	for j, item2 in ipairs(M.ABSORB_LINES) do
		if not valType[item2] then
			v3 = false

			break
		end
	end

	if v3 then
		unlock("ACH_ABSORB_SIX")
	end
end

function M.onSynergy(snapshot, a1)
	if not fn8(snapshot) or type(a1) ~= "table" then
		return
	end

	local okFaction, Faction = pcall(require, "src.data.faction")

	if not okFaction or type(Faction) ~= "table" then
		return
	end

	local v1 = false

	for j, id in ipairs(Faction.ids or {}) do
		local v2 = a1[id]
		local v3 = Faction.getThresholds and Faction.getThresholds(id)

		if type(v2) == "table" and v2.value ~= nil and v3 and #v3 > 0 and (tonumber(v2.tierIndex) or 0) >= #v3 then
			unlock("ACH_SYNERGY_MAX")

			if not s2.factions[id] then
				s2.factions[id] = true
				v1 = true
			end
		end
	end

	if v1 then
		fn20(nil)
	end
end

function M.onRanked(a1)
	unlock(a1 == "campaign" and "ACH_SPEEDRUN" or "ACH_RANKED")
end

function M.frame(a1)
	local snapshot = fn9()

	if not fn8(snapshot) then
		return
	end

	local loaded = package.loaded["src.game.run_report"]

	if not loaded or not loaded.reportOf or not loaded.reportOf(snapshot) then
		return
	end

	a1 = tonumber(a1) or 0

	if a1 > 0 then
		s2.played = s2.played + math.min(a1, 0.25)
	end

	if not s2.unlocked.ACH_PLAY_50H and s2.played >= 50 * M.HOUR then
		fn20(nil)
	end

	if (tonumber(rawget(_G, "coins")) or 0) >= M.GOLD then
		unlock("ACH_GOLD_10000")
	end
end

function M.isUnlocked(a1)
	return s2.unlocked[a1] ~= nil
end

function M.unlockedAt(a1)
	return s2.unlocked[a1]
end

function M.get(a1)
	return s1[a1]
end

function M.isHidden(a1)
	local v1 = s1[a1]

	return v1 ~= nil and v1.hidden == true and s2.unlocked[a1] == nil
end

function M.progress(a1)
	local snapshot = s1[a1]

	if not snapshot then
		return nil
	end

	if snapshot.kind == "clearAll" then
		local count = 0

		for j = 1, M.STAGES do
			for k = 1, M.DIFFICULTIES do
				if fn12(s6, j, k) then
					count = count + 1
				end
			end
		end

		return count, M.STAGES * M.DIFFICULTIES
	elseif snapshot.kind == "reach" then
		local v1 = fn11(snapshot)

		if not v1 then
			return nil
		end

		return math.min(fn14(), v1), v1
	elseif snapshot.kind == "reachAll" then
		local v2 = fn11(snapshot)

		if not v2 then
			return nil
		end

		local count2 = 0

		for i2 = 1, M.STAGES do
			if v2 <= (s2.reach[i2] or 0) then
				count2 = count2 + 1
			end
		end

		return count2, M.STAGES
	elseif snapshot.kind == "count" then
		local v3, v4 = fn18(snapshot, false)

		if not v3 or not v4 then
			return nil
		end

		return math.min(v3, v4), v4
	end

	return nil
end

function M.factionDone(a1)
	return s2.factions[a1] == true
end

function M.unlockedCount()
	local count = 0

	for j in pairs(s2.unlocked) do
		count = count + 1
	end

	return count
end

function M.update(dt)
	total = total + (tonumber(dt) or 0)

	if total < M.START_DELAY then
		return
	end

	if not s5 then
		s5 = true

		fn20(nil)
	end

	if total < s4 then
		return
	end

	local v1 = false

	for j in pairs(s2.unlocked) do
		if not s3[j] then
			v1 = true

			break
		end
	end

	if not v1 then
		s4 = math.huge

		return
	end

	local v2 = fn2()

	if not fn7() or not v2.available or not v2.available() then
		s4 = total + M.RETRY_WAIT

		return
	end

	if v2.statsReady and not v2.statsReady() then
		s4 = total + M.STATS_RETRY

		return
	end

	local v3 = false
	local v4 = false

	for k, item2 in ipairs(M.LIST) do
		if s2.unlocked[item2.id] and not s3[item2.id] then
			local ok, res = pcall(v2.setAchievement, item2.id)

			if not ok or not res then
				v4 = true
			else
				s3[item2.id] = true
				v3 = true
			end
		end
	end

	if v3 then
		pcall(v2.storeStats)
	end

	s4 = v4 and total + M.RETRY_WAIT or math.huge
end

return M
