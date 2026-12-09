if jit then
	jit.off(true, true)
end

local M = {}

M.LOOP_FROM = 30
M.HP_GROWTH = 0.036
M.DMG_GROWTH = 0.018
M.EASE = 0.05
M.EASE_WAVES = 10

function M.easeAt(LOOP_FROM)
	return 1 - M.EASE * math.min(1, math.max(0, tonumber(LOOP_FROM) or 0) / M.EASE_WAVES)
end

M.BATTLEFIELD_WEIGHT = {
	1.7,
	1.5,
	1.3,
	1.2,
	1.1,
	1
}
M.WEIGHT_FROM, M.WEIGHT_FULL_AT = 20, 40

function M.weightAt(a1, a2)
	local BATTLEFIELD_WEIGHT = M.BATTLEFIELD_WEIGHT[a1] or 1

	a2 = math.max(0, tonumber(a2) or 0)

	if a2 <= M.LOOP_FROM and a2 % 10 == 0 then
		return 1
	end

	local WEIGHT_FROM = math.min(1, math.max(0, a2 - M.WEIGHT_FROM) / (M.WEIGHT_FULL_AT - M.WEIGHT_FROM))

	return 1 + (BATTLEFIELD_WEIGHT - 1) * WEIGHT_FROM
end

M.NORMAL_WAVES = {
	21,
	22,
	23,
	24,
	26,
	27,
	28,
	29
}
M.BOSS_WAVES = {
	10,
	20,
	30
}
M.JUDGEMENT_WAVE = 25
M.DIFFICULTY = 3
M.STAGES = 6
M.UNLOCK_STAGE, M.UNLOCK_DIFFICULTY = 6, 1
M.ORIGINITE_STAGE_MULTIPLIERS = {
	2,
	3,
	4,
	6,
	9,
	13
}
M.ORIGINITE_HARD_MULTIPLIER = 3
M.ORIGINITE_HARD_TO_WAVE = 30
M.ORIGINITE_DEEP_GATE = 20
M.RECENT_MAX = 10
M.COLOR = {
	0.74,
	0.56,
	1,
	1
}

local s1 = {
	best = {},
	recent = {}
}
local s2 = {}
local s3

local function fn1(waveId, a1, a2, a3)
	local v1 = tonumber(waveId)

	if not v1 or v1 ~= v1 then
		return a3
	end

	local v2 = math.floor(v1)

	if a1 and v2 < a1 then
		v2 = a1
	end

	if a2 and a2 < v2 then
		v2 = a2
	end

	return v2
end

function M.isActive(snapshot)
	return type(snapshot) == "table" and type(snapshot.endless) == "table"
end

function M.isEditionLocked()
	local gIsDemoMode = rawget(_G, "isDemoMode")

	return type(gIsDemoMode) ~= "function" or gIsDemoMode() == true
end

function M.isUnlocked()
	if M.isEditionLocked() then
		return false
	end

	local loaded = package.loaded["src.ui.mainmenu"]

	return type(loaded) == "table" and type(loaded.isDifficultyCleared) == "function" and loaded.isDifficultyCleared(M.UNLOCK_STAGE, M.UNLOCK_DIFFICULTY) == true
end

function M.beginRun(snapshot, waveId)
	if type(snapshot) ~= "table" then
		return nil
	end

	local roll = love and love.math and love.math.random or math.random

	snapshot.endless = {
		seed = fn1(waveId, 1, 2147483646, nil) or roll(1, 2147483646)
	}
	snapshot.difficulty = M.DIFFICULTY
	snapshot.endless.report = require("src.game.run_report").new(snapshot, snapshot.endless.seed)

	return snapshot.endless
end

function M.endRun(self)
	if type(self) == "table" then
		self.endless = nil
	end
end

function M.restartIsEndless(self, snapshot)
	if type(self) == "table" and self.endless ~= nil then
		return self.endless == true
	end

	return M.isActive(snapshot)
end

function M.exportRun(snapshot)
	if not M.isActive(snapshot) then
		return nil
	end

	local endless = snapshot.endless
	local v1

	if type(endless.tribes) == "table" then
		v1 = {}

		for i, tribe in ipairs(endless.tribes) do
			v1[i] = tribe
		end
	end

	return {
		seed = endless.seed,
		tribes = v1,
		doorDepth = endless.doorDepth,
		doorOffer = endless.doorOffer,
		report = require("src.game.run_report").export(endless.report)
	}
end

function M.importRun(snapshot, a1)
	if type(snapshot) ~= "table" then
		return
	end

	if type(a1) == "table" then
		local v1 = M.beginRun(snapshot, a1.seed)

		if type(a1.tribes) == "table" then
			v1.tribes = {}

			for i, tribe in ipairs(a1.tribes) do
				local v2
				local v3

				if type(tribe) == "string" then
					v2, v3 = tribe:match("^(%a+)|(%a+)$")
				end

				if not v2 or not M.TRIBE_TRAITS[v2] or not M.TRIBE_TRAITS[v3] then
					break
				end

				v1.tribes[i] = tribe
			end
		end

		v1.doorDepth = fn1(a1.doorDepth, 1, nil, nil)
		v1.doorOffer = v1.doorDepth and M.cleanOffer(a1.doorOffer, v1.doorDepth) or nil

		local RunReport = require("src.game.run_report")

		v1.report = RunReport.import(a1.report) or RunReport.partial(snapshot, v1.seed)
	end
end

local function fn2(a1)
	return a1 * 48271 % 2147483647
end

local function fn3(waveId, LOOP_FROM)
	local v1 = (fn1(waveId, 1, nil, 1) + LOOP_FROM * 7919) % 2147483646 + 1

	for i = 1, 3 do
		v1 = fn2(v1)
	end

	local v2 = {}

	for j, item in ipairs(M.NORMAL_WAVES) do
		v2[j] = item
	end

	for i2 = #v2, 2, -1 do
		v1 = fn2(v1)

		local v3 = v1 % i2 + 1

		v2[i2], v2[v3] = v2[v3], v2[i2]
	end

	return v2
end

local s4 = {
	1,
	2,
	3,
	4,
	nil,
	5,
	6,
	7,
	8
}

function M.tableWave(snapshot, waveId)
	local waveId2 = fn1(waveId, nil, nil, 0)

	if not M.isActive(snapshot) or waveId2 <= M.LOOP_FROM then
		return waveId
	end

	local v1 = waveId2 % 10

	if v1 == 0 then
		if M.isGatekeeperWave(waveId2) then
			return M.BOSS_WAVES[#M.BOSS_WAVES]
		end

		return M.BOSS_WAVES[(waveId2 / 10 - 4) % #M.BOSS_WAVES + 1]
	elseif v1 == 5 then
		return M.JUDGEMENT_WAVE
	end

	local LOOP_FROM = math.floor((waveId2 - M.LOOP_FROM - 1) / 10)

	return fn3(snapshot.endless.seed, LOOP_FROM)[s4[v1]]
end

function M.enemyScale(snapshot)
	if not M.isActive(snapshot) then
		return 1, 1
	end

	local v1 = fn1(snapshot.stage or snapshot.currentStage, 1, M.STAGES, 1)
	local v2 = fn1(snapshot.wave and snapshot.wave.id, 0, nil, 0)
	local LOOP_FROM = math.max(0, v2 - M.LOOP_FROM)
	local v3 = M.weightAt(v1, v2)
	local v4 = 1 + M.traitSum(snapshot, "hp", v2)
	local v5 = 1 + M.traitSum(snapshot, "atk", v2)
	local v6 = M.easeAt(LOOP_FROM)

	return v3 * (1 + M.HP_GROWTH)^LOOP_FROM * v4 * v6, v3 * (1 + M.DMG_GROWTH)^LOOP_FROM * v5 * v6
end

M.POISON_FLAT_FROM = 150

function M.poisonScale(snapshot)
	if not M.isActive(snapshot) then
		return 1
	end

	local v1 = fn1(snapshot.wave and snapshot.wave.id, 0, nil, 0)

	if v1 <= M.POISON_FLAT_FROM then
		return 1
	end

	return (1 + M.HP_GROWTH)^-(v1 - M.POISON_FLAT_FROM)
end

M.BOSS_BASE = {
	["Doom Dragon"] = {
		hp = 23400,
		dmg = 32
	},
	["Cosmic Sovereign"] = {
		hp = 31500,
		dmg = 30
	}
}

for k, v in pairs({
	["Cosmic Sovereign"] = "우주 제왕",
	["Doom Dragon"] = "파멸 드래곤"
}) do
	M.BOSS_BASE[v] = M.BOSS_BASE[k]
	M.BOSS_BASE[v .. " (" .. k .. ")"] = M.BOSS_BASE[k]
end

function M.baseStats(snapshot, a1, a2, a3)
	local BOSS_BASE = M.isActive(snapshot) and M.BOSS_BASE[a1] or nil

	if BOSS_BASE then
		return BOSS_BASE.hp, BOSS_BASE.dmg
	end

	return a2, a3
end

function M.gateOriginite(snapshot, a1)
	if not M.isActive(snapshot) then
		return nil
	end

	local v1 = tonumber(a1) or 0
	local ORIGINITE_DEEP_GATE = M.ORIGINITE_DEEP_GATE

	if v1 <= M.ORIGINITE_HARD_TO_WAVE then
		local v2 = fn1(snapshot.stage or snapshot.currentStage, 1, M.STAGES, 1)

		ORIGINITE_DEEP_GATE = math.max(0, math.floor(v1 / 5)) * M.ORIGINITE_STAGE_MULTIPLIERS[v2] * M.ORIGINITE_HARD_MULTIPLIER
	end

	local v3 = 1 + M.traitSum(snapshot, "originite", a1)

	return math.floor(ORIGINITE_DEEP_GATE * v3 + 0.5)
end

M.DEPTH_FROM = 41
M.TRIBES = {
	"deep",
	"blood",
	"frost",
	"ash",
	"venom",
	"royal",
	"shadow",
	"sand"
}
M.TRIBE_TRAITS = {
	deep = {
		hp = 0.1
	},
	blood = {
		hp = -0.05,
		atk = 0.12
	},
	frost = {
		hp = 0.2,
		aspd = -0.1
	},
	ash = {
		hp = 0.06,
		dotTaken = -0.4
	},
	venom = {
		atk = 0.06,
		healCutDur = 2,
		healCut = 0.3
	},
	royal = {
		hp = 0.15,
		originite = 0.25
	},
	shadow = {
		meleeTaken = 0.1,
		rangedTaken = -0.2
	},
	sand = {
		hp = -0.08,
		aspd = 0.15
	}
}
M.RANGED_REACH = 80

function M.depthOf(waveId)
	local v1 = fn1(waveId, 0, nil, 0)

	if v1 < M.DEPTH_FROM then
		return 0
	end

	return math.floor((v1 - M.DEPTH_FROM) / 10) + 1
end

function M.depthWaves(waveId)
	waveId = fn1(waveId, 1, nil, 1)

	local v1 = M.DEPTH_FROM + (waveId - 1) * 10

	return v1, v1 + 9
end

function M.tribesAt(waveId)
	waveId = fn1(waveId, 0, nil, 0)

	if waveId < 1 then
		return nil
	end

	local TRIBES = #M.TRIBES
	local v1 = waveId - 1
	local v2 = math.floor(v1 / TRIBES)

	return M.TRIBES[v1 % TRIBES + 1], M.TRIBES[(v1 + v2 * 3) % TRIBES + 1], v2
end

function M.depthTribes(snapshot, waveId)
	local endless = M.isActive(snapshot) and snapshot.endless
	local v1 = endless and type(endless.tribes) == "table" and endless.tribes[waveId]

	if type(v1) == "string" then
		local v2, v3 = v1:match("^(%a+)|(%a+)$")

		if v2 and M.TRIBE_TRAITS[v2] and M.TRIBE_TRAITS[v3] then
			return v2, v3
		end
	end

	local v4, v5 = M.tribesAt(waveId)

	return v4, v5
end

function M.waveTribes(gBattlefield, waveId)
	if not M.isActive(gBattlefield) then
		return nil
	end

	local v1 = M.depthOf(waveId or gBattlefield.wave and gBattlefield.wave.id)

	if v1 < 1 then
		return nil
	end

	local v2, v3 = M.depthTribes(gBattlefield, v1)

	if not v2 then
		return nil
	end

	if v3 == v2 then
		return {
			v2
		}
	end

	return {
		v2,
		v3
	}
end

local function fn4(gBattlefield, a1, waveId)
	local total = 0

	for i, waveTribe in ipairs(M.waveTribes(gBattlefield, waveId) or {}) do
		total = total + (tonumber(M.TRIBE_TRAITS[waveTribe][a1]) or 0)
	end

	return total
end

M.traitSum = fn4

function M.strengthAt(gBattlefield, waveId)
	if not M.isActive(gBattlefield) then
		return 1, 1, 1
	end

	waveId = fn1(waveId, 0, nil, 0)

	local LOOP_FROM = math.max(0, waveId - M.LOOP_FROM)
	local v1 = M.easeAt(LOOP_FROM)
	local v2 = (1 + M.HP_GROWTH)^LOOP_FROM * (1 + fn4(gBattlefield, "hp", waveId)) * v1
	local v3 = (1 + M.DMG_GROWTH)^LOOP_FROM * (1 + fn4(gBattlefield, "atk", waveId)) * (1 + fn4(gBattlefield, "aspd", waveId)) * v1

	return math.sqrt(math.max(0, v2 * v3)), v2, v3
end

function M.strengthText(a1, a2)
	a1 = math.max(0, tonumber(a1) or 1)
	a2 = a2 or "x"

	if a1 >= 9.95 then
		return a2 .. tostring(math.floor(a1 + 0.5))
	end

	return a2 .. string.format("%.1f", math.floor(a1 * 10 + 0.5) / 10)
end

M.ELITES = {
	champion = {
		scale = 1.25,
		atk = 1.3,
		hp = 2.5,
		ring = true
	},
	giant = {
		atk = 1.5,
		aspd = 0.7,
		hp = 3,
		steady = true,
		move = 0.7,
		scale = 1.5
	},
	runt = {
		aspd = 1.3,
		hp = 1.2,
		move = 1.6,
		ring = true,
		scale = 0.75
	},
	ironclad = {
		move = 0.85,
		ring = true,
		hp = 1.5,
		directTaken = 0.6
	},
	regen = {
		regenDelay = 2,
		ring = true,
		hp = 2,
		regen = 0.04
	},
	berserk = {
		enrageAspd = 0.4,
		enrageScale = 1.4,
		hp = 2,
		enrageAtk = 0.6,
		enrageAt = 0.5,
		ring = true,
		scale = 1.25
	},
	splitter = {
		splitHp = 0.25,
		hp = 2,
		ring = true,
		scale = 1.25,
		split = 2
	},
	shade = {
		dodge = 0.25,
		hp = 1.8,
		look = true
	},
	wraith = {
		ignoreFirst = true,
		hp = 1.8,
		look = true
	},
	gilt = {
		scale = 1.25,
		look = true,
		hp = 2.5,
		gold = 25
	},
	statue = {
		aspd = 0.75,
		hp = 2.2,
		look = true,
		move = 0.6,
		hitCap = 0.1,
		scale = 1.25
	},
	frost = {
		look = true,
		hp = 1.8,
		chillDur = 2,
		chill = 0.2,
		ring = true
	},
	ember = {
		explodeR = 40,
		explode = 1,
		hp = 1.5,
		ring = true,
		scale = 0.75
	},
	vampire = {
		hp = 1.8,
		lifesteal = 0.3,
		look = true
	},
	guardian = {
		hp = 2,
		guardCut = 0.25,
		guardR = 80,
		ring = true,
		scale = 1.25
	},
	venom = {
		hp = 1.8,
		poisonDur = 3,
		poison = 0.2,
		look = true
	},
	mirror = {
		look = true,
		ring = true,
		hp = 1.8,
		reflect = 0.2
	},
	charger = {
		firstHit = 2,
		chargeMove = 1.5,
		hp = 1.8,
		ring = true
	}
}
M.ELITE_FAMILY = {
	{
		"champion",
		"giant",
		"berserk",
		"ironclad",
		"runt",
		"charger"
	},
	{
		"champion",
		"wraith",
		"shade",
		"venom",
		"splitter",
		"regen"
	},
	{
		"champion",
		"vampire",
		"runt",
		"charger",
		"berserk",
		"gilt"
	},
	{
		"champion",
		"ironclad",
		"regen",
		"venom",
		"statue",
		"giant"
	},
	{
		"champion",
		"ember",
		"vampire",
		"shade",
		"wraith",
		"berserk"
	},
	{
		"champion",
		"mirror",
		"frost",
		"guardian",
		"splitter",
		"gilt"
	}
}
M.BOSS_SKIP = {
	splitter = true,
	mirror = true,
	runt = true,
	giant = true,
	champion = true
}
M.STACK_FROM = {
	81,
	121,
	161
}
M.BOSS_STEPS = {
	100,
	130,
	160,
	190,
	220,
	250,
	300
}
M.GATEKEEPER_FROM, M.GATEKEEPER_EVERY = 100, 50
M.GATEKEEPER_HP = 1.5

function M.isGatekeeperWave(waveId)
	local v1 = fn1(waveId, 0, nil, 0)

	return v1 >= M.GATEKEEPER_FROM and (v1 - M.GATEKEEPER_FROM) % M.GATEKEEPER_EVERY == 0
end

local function fn5(snapshot)
	return fn1(snapshot and (snapshot.stage or snapshot.currentStage), 1, M.STAGES, 1)
end

function M.eliteCount(waveId)
	local v1 = fn1(waveId, 0, nil, 0)

	if v1 < M.DEPTH_FROM then
		return 0
	end

	if v1 <= 60 then
		return 1
	elseif v1 <= 90 then
		return 2
	elseif v1 <= 130 then
		return 3
	end

	return 4
end

function M.elitePool(waveId, a1)
	local ELITE_FAMILY = M.ELITE_FAMILY[fn1(waveId, 1, M.STAGES, 1)]
	local v1 = {}

	for i = 1, math.min(#ELITE_FAMILY, 2 + math.max(1, a1 or 1)) do
		v1[i] = ELITE_FAMILY[i]
	end

	return v1
end

function M.kindsPerElite(waveId)
	local v1 = fn1(waveId, 0, nil, 0)
	local v2 = 1

	for i, item in ipairs(M.STACK_FROM) do
		if item <= v1 then
			v2 = v2 + 1
		end
	end

	return v2
end

local function fn6(snapshot, waveId, a1)
	local v1 = (fn1(snapshot.endless and snapshot.endless.seed, 1, nil, 1) + waveId * 7919 + (a1 or 0) * 104729) % 2147483646 + 1

	for i = 1, 3 do
		v1 = fn2(v1)
	end

	return function(a2)
		v1 = fn2(v1)

		return v1 % a2 + 1
	end
end

local function fn7(seen, a1)
	local ELITES = M.ELITES[a1]

	if seen.giant and a1 == "runt" or seen.runt and a1 == "giant" then
		return false
	end

	if ELITES.look then
		for i in pairs(seen) do
			if M.ELITES[i].look then
				return false
			end
		end
	end

	if ELITES.ring then
		local count = 0

		for j in pairs(seen) do
			if M.ELITES[j].ring then
				count = count + 1
			end
		end

		if count >= 2 then
			return false
		end
	end

	return true
end

local function fn8(a1, a2, fn, a3, a4)
	local v1 = {}

	for i, item in ipairs(a1) do
		v1[i] = item
	end

	for j = #v1, 2, -1 do
		local v2 = fn(j)

		v1[j], v1[v2] = v1[v2], v1[j]
	end

	if a3 and a2 == 1 and v1[1] == "champion" then
		return {
			"champion"
		}
	end

	local seen = {}
	local list = {}

	for i2, item2 in ipairs(v1) do
		if a2 <= #list then
			break
		end

		if item2 ~= "champion" and (a4 or fn7(seen, item2)) then
			seen[item2] = true
			list[#list + 1] = item2
		end
	end

	if #list == 0 and a3 then
		list[1] = "champion"
	end

	return list
end

local function fn9()
	s1.seen = s1.seen or {
		tribes = {},
		elites = {},
		gatekeepers = {}
	}

	return s1.seen
end

function M.markTribesSeen(snapshot, waveId)
	for i, waveTribe in ipairs(M.waveTribes(snapshot, waveId) or {}) do
		fn9().tribes[waveTribe] = true
	end
end

M.DOOR_FROM = 40
M.DOOR_REWARDS = {
	core = true,
	essence = true,
	fate = true,
	gold = true
}
M.DOOR_GOLD_BASE, M.DOOR_GOLD_STEP = 900, 300
M.DOOR_ESSENCE_BASE, M.DOOR_ESSENCE_STEP = 6, 2
M.DOOR_TWICE_FROM = 5

function M.doorGold(waveId)
	return M.DOOR_GOLD_BASE + M.DOOR_GOLD_STEP * fn1(waveId, 1, nil, 1)
end

function M.doorEssence(waveId)
	return M.DOOR_ESSENCE_BASE + M.DOOR_ESSENCE_STEP * fn1(waveId, 1, nil, 1)
end

function M.doorPicks(waveId)
	return fn1(waveId, 1, nil, 1) >= M.DOOR_TWICE_FROM and 2 or 1
end

function M.isDoorWave(waveId)
	local v1 = fn1(waveId, 0, nil, 0)

	return v1 >= M.DOOR_FROM and v1 % 10 == 0
end

function M.onWaveEnd(snapshot, opts)
	require("src.game.run_report").waveEnd(snapshot, opts)

	if not M.isActive(snapshot) or type(opts) ~= "table" or not opts.victory or snapshot.gameOver then
		return
	end

	local waveId = fn1(opts.waveId, 0, nil, 0)

	if not M.isDoorWave(waveId) then
		return
	end

	local v1 = M.depthOf(waveId + 1)
	local endless = snapshot.endless

	if type(endless.tribes) == "table" and type(endless.tribes[v1]) == "string" then
		return
	end

	endless.doorDepth, endless.doorOffer = v1
end

function M.fateCards(self)
	local list = {}

	if not self or type(self._stoneQuests) ~= "table" then
		return list
	end

	local Stone = require("src.game.stone")
	local Quest = require("src.game.quest")

	for i, item in ipairs({
		3,
		2
	}) do
		local v1 = not Stone.isBoughtCard(self, item) and Stone.cardStone(self, item)
		local v2 = v1 and Quest.get(self._stoneQuests[v1.key])

		if v2 and v2.setProgress and not v2.completed and not v2.failed and ((self._ownedStones or {})[item] or 0) < 1 then
			list[#list + 1] = item
		end
	end

	return list
end

function M.fateCard(a1)
	return M.fateCards(a1)[1]
end

function M.finishFateCard(self, a1)
	if M.fateCard(self) == nil then
		return false
	end

	local Stone = require("src.game.stone")
	local Quest = require("src.game.quest")
	local v1 = Stone.cardStone(self, a1)
	local v2 = v1 and Quest.get(self._stoneQuests[v1.key])

	if not v2 or not v2.setProgress or v2.completed or not not v2.failed then
		return false
	end

	v2:setProgress(v2.target)

	return v2.completed == true
end

function M.finishFateCards(a1, a2)
	local count = 0

	for i, item in ipairs(type(a2) == "table" and (a2.cards or {
		a2.card
	}) or {}) do
		if M.finishFateCard(a1, item) then
			count = count + 1
		end
	end

	return count
end

local function fn10(a1, fn)
	for i = #a1, 2, -1 do
		local v1 = fn(i)

		a1[i], a1[v1] = a1[v1], a1[i]
	end

	return a1
end

function M.cleanOffer(self, a1)
	if type(self) ~= "table" or self.depth ~= a1 or type(self.doors) ~= "table" then
		return nil
	end

	local v1 = {
		depth = a1,
		doors = {}
	}

	for i = 1, 3 do
		local doors = self.doors[i]

		if type(doors) ~= "table" or not M.TRIBE_TRAITS[doors.body] or not M.TRIBE_TRAITS[doors.gear] or not M.DOOR_REWARDS[doors.reward] then
			break
		end

		local v2 = fn1(doors.card, 2, 3, nil)
		local v3

		if type(doors.cards) == "table" then
			v3 = {}

			for j, waveId in ipairs(doors.cards) do
				waveId = fn1(waveId, 2, 3, nil)

				if waveId and waveId ~= v3[1] and #v3 < 2 then
					v3[#v3 + 1] = waveId
				end
			end

			if #v3 < 2 then
				v3 = nil
			end
		end

		v1.doors[i] = {
			body = doors.body,
			gear = doors.gear,
			reward = doors.reward,
			card = v2,
			cards = v3,
			depth = a1
		}
	end

	return #v1.doors > 0 and v1 or nil
end

function M.doorOffer(snapshot, a1)
	local endless = M.isActive(snapshot) and snapshot.endless
	local waveId = endless and fn1(endless.doorDepth, 1, nil, nil)

	if not waveId then
		return nil
	end

	if M.cleanOffer(endless.doorOffer, waveId) then
		for i, door in ipairs(endless.doorOffer.doors) do
			door.depth = waveId
		end

		return endless.doorOffer
	end

	local fn = fn6(snapshot, waveId, 31)
	local v1
	local v2

	if waveId > 1 then
		v1, v2 = M.depthTribes(snapshot, waveId - 1)
	end

	local list = {}

	if waveId <= #M.TRIBES then
		for j, item in ipairs(M.TRIBES) do
			if item ~= v1 then
				list[#list + 1] = {
					item,
					item
				}
			end
		end
	else
		for i2, item2 in ipairs(M.TRIBES) do
			for i3, item3 in ipairs(M.TRIBES) do
				if item2 ~= item3 and (item2 ~= v1 or item3 ~= v2) then
					list[#list + 1] = {
						item2,
						item3
					}
				end
			end
		end
	end

	fn10(list, fn)

	local list2 = {}
	local v3 = {}

	for i4, item4 in ipairs(list) do
		if #list2 >= 3 then
			break
		end

		if not v3[item4[1]] then
			v3[item4[1]] = true
			list2[#list2 + 1] = item4
		end
	end

	local v4 = {
		"core",
		"gold",
		"essence"
	}
	local v5 = M.fateCards(a1)
	local v6 = v5[1]

	if v6 then
		v4[#v4 + 1] = "fate"
	end

	fn10(v4, fn)

	local v7 = M.doorPicks(waveId) >= 2 and #v5 >= 2 and {
		v5[1],
		v5[2]
	} or nil
	local v8 = {
		depth = waveId,
		doors = {}
	}

	for i5, item5 in ipairs(list2) do
		local v9 = v4[i5] == "fate"

		v8.doors[i5] = {
			body = item5[1],
			gear = item5[2],
			reward = v4[i5],
			card = v9 and v6 or nil,
			cards = v9 and v7 or nil,
			depth = waveId
		}
	end

	endless.doorOffer = v8

	return v8
end

function M.chooseDoor(snapshot, waveId)
	local endless = M.isActive(snapshot) and snapshot.endless
	local v1 = endless and M.cleanOffer(endless.doorOffer, fn1(endless.doorDepth, 1, nil, nil))
	local doors = v1 and v1.doors[fn1(waveId, 1, 3, 0)]

	if not doors then
		return nil
	end

	endless.tribes = type(endless.tribes) == "table" and endless.tribes or {}

	for waveId2 = 1, v1.depth - 1 do
		if type(endless.tribes[waveId2]) ~= "string" then
			local v2, v3 = M.tribesAt(waveId2)

			endless.tribes[waveId2] = v2 .. "|" .. v3
		end
	end

	endless.tribes[v1.depth] = doors.body .. "|" .. doors.gear
	endless.doorDepth, endless.doorOffer = nil

	require("src.game.run_report").noteOn(snapshot, "door", fn1(waveId, 1, 3, 0), doors.reward, doors.body .. "/" .. doors.gear)

	return doors
end

local function fn11(unit, a1)
	local atkPeriod = tonumber(unit.atkPeriod)

	a1 = tonumber(a1) or 1

	if not atkPeriod or not (atkPeriod > 0) or not (a1 > 0) or a1 == 1 then
		return
	end

	unit.atkPeriod = atkPeriod / a1
	unit.atkTicks = math.max(1, math.floor(unit.atkPeriod * 60 + 0.5))
	unit._aspdMul = (tonumber(unit._aspdMul) or 1) * a1
end

M.scaleAttackSpeed = fn11

local function fn12(unit, a1)
	local v1 = 1
	local v2 = 1
	local v3 = 1
	local v4 = 1
	local v5
	local v6
	local seen = {}

	for i, item in ipairs(a1) do
		local ELITES = M.ELITES[item]

		seen[item] = true
		v1, v2 = math.max(v1, ELITES.hp or 1), math.max(v2, ELITES.atk or 1)
		v3, v4 = v3 * (ELITES.move or 1), v4 * (ELITES.aspd or 1)

		if (ELITES.scale or 1) < 1 then
			v5 = math.min(v5 or 1, ELITES.scale)
		end

		if (ELITES.scale or 1) > 1 then
			v6 = math.max(v6 or 1, ELITES.scale)
		end
	end

	local v7 = #a1 - 1
	local v8, v9 = v1 * (1 + 0.25 * v7), v2 * (1 + 0.1 * v7)

	unit.maxhp = math.max(1, math.floor((tonumber(unit.maxhp) or 1) * v8 + 0.5))
	unit.hp = unit.maxhp
	unit.dmg = math.floor((tonumber(unit.dmg) or 0) * v9 + 0.5)
	unit._baseMaxHP, unit._baseDmg = unit.maxhp, unit.dmg

	if tonumber(unit.speed) then
		unit.speed = unit.speed * v3
	end

	fn11(unit, v4)

	unit.endlessElite = {
		kinds = a1,
		set = seen,
		scale = v5 or v6 or 1
	}

	if seen.charger then
		unit.endlessElite.chargeSpeed = tonumber(unit.speed)

		if tonumber(unit.speed) then
			unit.speed = unit.speed * M.ELITES.charger.chargeMove
		end
	end

	if seen.giant then
		unit.knockbackImmune = true
	end

	return unit.endlessElite
end

local function fn13(unit)
	local okEffects, Effects = pcall(require, "src.ui.effects")

	if okEffects and Effects and Effects.endless_look then
		pcall(Effects.endless_look.apply, unit)
	end
end

M.BOSS_TARGET = 3.6
M.BOSS_MEASURED = {
	{
		[20] = 3.957,
		[10] = 1.453,
		[30] = 5.187
	},
	{
		[20] = 3.274,
		[10] = 1.664,
		[30] = 3.364
	},
	{
		[20] = 3.456,
		[10] = 1.576,
		[30] = 3.748
	},
	{
		[20] = 3.851,
		[10] = 1.493,
		[30] = 3.101
	},
	{
		[20] = 3.101,
		[10] = 1.619,
		[30] = 2.636
	},
	{
		[20] = 2.636,
		[10] = 1.619,
		[30] = 3.018
	}
}

function M.bossWeight(snapshot, waveId)
	local waveId2 = fn1(waveId, 0, nil, 0)

	if not M.isActive(snapshot) or waveId2 <= M.LOOP_FROM or waveId2 % 10 ~= 0 then
		return 1
	end

	local BOSS_MEASURED = M.BOSS_MEASURED[fn5(snapshot)]
	local v1 = BOSS_MEASURED and BOSS_MEASURED[M.tableWave(snapshot, waveId2)]

	return v1 and M.BOSS_TARGET / v1 or 1
end

local function fn14(snapshot, unit, waveId)
	local v1 = M.bossWeight(snapshot, waveId)

	if v1 == 1 then
		return
	end

	unit.maxhp = math.max(1, math.floor((tonumber(unit.maxhp) or 1) * v1^1.5 + 0.5))
	unit.hp = unit.maxhp
	unit.dmg = math.floor((tonumber(unit.dmg) or 0) * v1^0.5 + 0.5)
	unit._baseMaxHP, unit._baseDmg = unit.maxhp, unit.dmg
end

function M.decorate(snapshot, unit, a1, a2)
	if not M.isActive(snapshot) or type(unit) ~= "table" then
		return
	end

	local waveId = fn1(snapshot.wave and snapshot.wave.id, 0, nil, 0)
	local isBoss = unit.isBoss or unit.isFinalBoss

	if isBoss then
		fn14(snapshot, unit, waveId)
	end

	local okEffects, Effects = pcall(require, "src.ui.effects")

	if okEffects and Effects and Effects.endless_look and Effects.endless_look.met then
		pcall(Effects.endless_look.met, fn5(snapshot), unit)
	end

	local v1 = M.depthOf(waveId)

	if v1 < 1 then
		if isBoss and M.isDoorWave(waveId) then
			M.decorateBoss(snapshot, unit, waveId, fn5(snapshot))
		end

		return
	end

	local v2 = fn5(snapshot)

	unit.endlessDepth = v1
	unit.endlessStage = v2

	local v3, v4 = M.depthTribes(snapshot, v1)

	unit.endlessTribes = {
		v3,
		v4
	}

	fn11(unit, 1 + fn4(snapshot, "aspd", waveId))

	if a1 == 1 then
		M.markTribesSeen(snapshot, waveId)

		snapshot._endlessGuardians = nil
	end

	if unit.isBoss or unit.isFinalBoss then
		M.decorateBoss(snapshot, unit, waveId, v2)
	end

	fn13(unit)
end

function M.decorateWave(snapshot)
	if not M.isActive(snapshot) then
		return
	end

	local waveId = fn1(snapshot.wave and snapshot.wave.id, 0, nil, 0)
	local v1 = M.depthOf(waveId)
	local endlessWaveEnemies = snapshot._endlessWaveEnemies

	if v1 < 1 or not endlessWaveEnemies or endlessWaveEnemies.waveId ~= (snapshot.wave and snapshot.wave.id) then
		return
	end

	local list = {}

	for i, endlessWaveEnemy in ipairs(endlessWaveEnemies) do
		if type(endlessWaveEnemy) == "table" and not endlessWaveEnemy.isBoss and not endlessWaveEnemy.isFinalBoss and not endlessWaveEnemy.endlessElite then
			list[#list + 1] = {
				e = endlessWaveEnemy,
				hp = tonumber(endlessWaveEnemy.maxhp) or 0,
				i = i
			}
		end
	end

	local v2 = math.min(#list, M.eliteCount(waveId) + (waveId % 10 == 5 and 1 or 0))

	if v2 < 1 then
		return
	end

	table.sort(list, function(a, b)
		if a.hp ~= b.hp then
			return a.hp > b.hp
		end

		return a.i < b.i
	end)

	local v3 = {}

	for j = 1, math.max(v2, math.ceil(#list / 2)) do
		v3[j] = list[j].e
	end

	local v4 = fn6(snapshot, waveId, 211)
	local waveId2 = fn5(snapshot)
	local elites = fn9().elites

	elites[waveId2] = elites[waveId2] or {}

	for i2 = 1, v2 do
		local unit = table.remove(v3, v4(#v3))
		local v5 = fn8(M.elitePool(waveId2, v1), M.kindsPerElite(waveId), fn6(snapshot, waveId, i2), true)

		if #v5 > 0 then
			local v6 = fn12(unit, v5)

			for i3, item in ipairs(v5) do
				elites[waveId2][item] = true
			end

			if v6.set.guardian then
				snapshot._endlessGuardians = snapshot._endlessGuardians or {}

				table.insert(snapshot._endlessGuardians, unit)
			end

			fn13(unit)
		end
	end
end

function M.bossStepAt(waveId)
	local v1 = 0

	for i, item in ipairs(M.BOSS_STEPS) do
		if item <= (tonumber(waveId) or 0) then
			v1 = i
		end
	end

	return v1
end

function M.decorateBoss(snapshot, unit, waveId, a1)
	local v1 = M.bossStepAt(waveId)
	local v2 = M.isGatekeeperWave(waveId)

	unit.endlessBoss = {
		step = v1,
		gatekeeper = v2
	}

	local v3 = v2 and 3 or waveId >= 100 and 3 or waveId >= 70 and 2 or waveId >= 40 and 1 or 0

	if v3 <= 0 then
		return
	end

	local list = {}

	for i, item in ipairs(M.ELITE_FAMILY[a1]) do
		if not M.BOSS_SKIP[item] then
			list[#list + 1] = item
		end
	end

	local v4 = fn8(list, v3, fn6(snapshot, waveId, 97), false, true)
	local seen = {}

	for j, item2 in ipairs(v4) do
		seen[item2] = true
	end

	local v5 = (1 + 0.25 * #v4) * (v2 and M.GATEKEEPER_HP or 1)

	unit.maxhp = math.max(1, math.floor((tonumber(unit.maxhp) or 1) * v5 + 0.5))
	unit.hp = unit.maxhp
	unit._baseMaxHP = unit.maxhp
	unit.endlessElite = {
		scale = 1,
		boss = true,
		kinds = v4,
		set = seen
	}

	if seen.guardian then
		snapshot._endlessGuardians = snapshot._endlessGuardians or {}

		table.insert(snapshot._endlessGuardians, unit)
	end

	if v2 then
		local gatekeepers = fn9().gatekeepers

		gatekeepers[a1] = math.max(tonumber(gatekeepers[a1]) or 0, waveId)
	end
end

M._clock = 0

local function fn15(target, a1)
	if target == nil then
		return false
	end

	return require("src.game.unit_abilities").shrink_imprint.direct(target, a1)
end

local function fn16(unit)
	return type(unit) == "table" and (tonumber(unit.distance) or 0) >= M.RANGED_REACH
end

function M.modifyDamageToEnemy(gBattlefield, target, target2, a1, a2)
	if not M.isActive(gBattlefield) or type(target) ~= "table" or target.side ~= "enemy" then
		return a1
	end

	a1 = tonumber(a1) or 0

	if a1 <= 0 then
		return a1
	end

	local v1 = fn15(target2, a2)

	if not v1 then
		local v2 = fn4(gBattlefield, "dotTaken")

		if v2 ~= 0 then
			a1 = a1 * (1 + v2)
		end
	elseif type(target2) == "table" and target2.side == "ally" then
		local v3 = fn4(gBattlefield, "rangedTaken")
		local v4 = fn4(gBattlefield, "meleeTaken")

		if not fn16(target2) then
			a1 = a1 * (1 + v4)
		else
			a1 = a1 * (1 + v3)
		end
	end

	for i, endlessGuardian in ipairs(gBattlefield._endlessGuardians or {}) do
		if endlessGuardian ~= target and endlessGuardian.alive and not endlessGuardian.dying then
			local v5 = (endlessGuardian.x or 0) - (target.x or 0)
			local v6 = (endlessGuardian.y or 0) - (target.y or 0)

			if v5 * v5 + v6 * v6 <= M.ELITES.guardian.guardR^2 then
				a1 = a1 * (1 - M.ELITES.guardian.guardCut)

				break
			end
		end
	end

	local endlessElite = target.endlessElite

	if not endlessElite then
		return a1
	end

	local set = endlessElite.set

	target._endlessCalmT = 0

	if set.wraith and not endlessElite.spent then
		endlessElite.spent = true

		return 0
	end

	if set.shade and v1 and (love and love.math and love.math.random or math.random)() < M.ELITES.shade.dodge then
		return 0
	end

	if set.ironclad and v1 then
		a1 = a1 * M.ELITES.ironclad.directTaken
	end

	if set.statue then
		a1 = math.min(a1, (tonumber(target.maxhp) or 0) * M.ELITES.statue.hitCap)
	end

	if set.mirror and v1 and fn16(target2) and target2.side == "ally" then
		endlessElite.reflects = endlessElite.reflects or {}

		table.insert(endlessElite.reflects, {
			target = target2,
			amount = a1 * M.ELITES.mirror.reflect
		})
	end

	return a1
end

function M.modifyDamageToAlly(target, target2, damage)
	if type(target2) ~= "table" or target2.side ~= "enemy" or not target2.endlessDepth and not target2.endlessElite then
		return damage
	end

	damage = tonumber(damage) or 0

	local gBattlefield = rawget(_G, "battlefield")

	if type(target) == "table" and gBattlefield and M.isActive(gBattlefield) then
		local v1 = fn4(gBattlefield, "healCut")

		if v1 > 0 then
			target._endlessHealCut = {
				mul = 1 - v1,
				untilT = M._clock + M.TRIBE_TRAITS.venom.healCutDur
			}
		end
	end

	local endlessElite = target2.endlessElite

	if not endlessElite or not (damage > 0) then
		return damage
	end

	local set = endlessElite.set

	if set.charger and not endlessElite.charged then
		endlessElite.charged = true
		damage = damage * M.ELITES.charger.firstHit

		if endlessElite.chargeSpeed then
			target2.speed = endlessElite.chargeSpeed
		end
	end

	if set.vampire then
		target2.hp = math.min(tonumber(target2.maxhp) or 0, (tonumber(target2.hp) or 0) + damage * M.ELITES.vampire.lifesteal)
	end

	if type(target) == "table" then
		if set.frost then
			require("src.game.combat").slow_effects.apply(target, "observerSlow", M.ELITES.frost.chill, M.ELITES.frost.chillDur)
		end

		if set.venom and not endlessElite.ticking then
			endlessElite.poisons = endlessElite.poisons or {}

			local poisonDur = M.ELITES.venom.poisonDur

			table.insert(endlessElite.poisons, {
				tick = 0,
				target = target,
				dps = damage * M.ELITES.venom.poison,
				left = poisonDur
			})
		end
	end

	return damage
end

function M.healMultiplier(self)
	local valType = type(self) == "table" and self._endlessHealCut

	if valType and M._clock < (tonumber(valType.untilT) or 0) then
		return tonumber(valType.mul) or 1
	end

	return 1
end

function M.updateEnemy(a1, unit, a2, fn)
	local endlessElite = unit and unit.endlessElite

	if not endlessElite or not unit.alive or unit.dying then
		return
	end

	a2 = tonumber(a2) or 0

	local set = endlessElite.set

	unit._endlessCalmT = (tonumber(unit._endlessCalmT) or 0) + a2

	if set.regen and unit._endlessCalmT >= M.ELITES.regen.regenDelay then
		unit.hp = math.min(tonumber(unit.maxhp) or 0, (tonumber(unit.hp) or 0) + (tonumber(unit.maxhp) or 0) * M.ELITES.regen.regen * a2 * require("src.game.combat").overtime.healMul(a1))
	end

	if set.berserk and not endlessElite.enraged and (tonumber(unit.hp) or 0) <= (tonumber(unit.maxhp) or 0) * M.ELITES.berserk.enrageAt then
		endlessElite.enraged = true
		unit.dmg = math.floor((tonumber(unit.dmg) or 0) * (1 + M.ELITES.berserk.enrageAtk) + 0.5)

		fn11(unit, 1 + M.ELITES.berserk.enrageAspd)

		if not endlessElite.boss then
			endlessElite.scale = math.max(endlessElite.scale or 1, M.ELITES.berserk.enrageScale)
			unit._shrinkScalePoof = {
				kind = "grow",
				t = 0,
				dur = 0.4
			}
		end
	end

	if type(fn) ~= "function" then
		return
	end

	if endlessElite.poisons then
		endlessElite.ticking = true

		for i = #endlessElite.poisons, 1, -1 do
			local poisons = endlessElite.poisons[i]

			poisons.left, poisons.tick = poisons.left - a2, poisons.tick + a2

			if poisons.tick >= 0.5 then
				poisons.tick = poisons.tick - 0.5

				if poisons.target and poisons.target.alive and not poisons.target.dying then
					fn(poisons.target, math.max(1, math.floor(poisons.dps * 0.5 + 0.5)), unit, {
						dot = true,
						indirect = true,
						poison = true
					})
				end
			end

			if poisons.left <= 0 or not poisons.target or not poisons.target.alive then
				table.remove(endlessElite.poisons, i)
			end
		end

		endlessElite.ticking = nil
	end

	if endlessElite.reflects then
		for j, reflect in ipairs(endlessElite.reflects) do
			if reflect.target and reflect.target.alive and not reflect.target.dying and reflect.amount >= 1 then
				fn(reflect.target, math.floor(reflect.amount + 0.5), unit, {
					reflected = true,
					indirect = true
				})
			end
		end

		endlessElite.reflects = nil
	end
end

function M.updateWorld(bf, a1, fn)
	if not M.isActive(bf) then
		return
	end

	M._clock = M._clock + (tonumber(a1) or 0)

	local endlessBlasts = bf._endlessBlasts

	if not endlessBlasts or not (#endlessBlasts > 0) or type(fn) ~= "function" then
		return
	end

	bf._endlessBlasts = nil

	for i, endlessBlast in ipairs(endlessBlasts) do
		for j, ally in ipairs(bf.allies or {}) do
			if ally.alive and not ally.dying then
				local v1 = (ally.x or 0) - endlessBlast.x
				local v2 = (ally.y or 0) - endlessBlast.y

				if v1 * v1 + v2 * v2 <= endlessBlast.r * endlessBlast.r then
					fn(ally, math.max(1, math.floor(endlessBlast.dmg + 0.5)), endlessBlast.source, {
						indirect = true,
						areaDamage = true
					})
				end
			end
		end
	end
end

function M.onEnemyDeath(snapshot, source)
	if not M.isActive(snapshot) or type(source) ~= "table" then
		return
	end

	local endlessElite = source.endlessElite

	if not endlessElite or endlessElite.dead then
		return
	end

	endlessElite.dead = true

	local set = endlessElite.set

	if set.gilt then
		snapshot._endlessGold = (tonumber(snapshot._endlessGold) or 0) + M.ELITES.gilt.gold
	end

	if set.ember then
		snapshot._endlessBlasts = snapshot._endlessBlasts or {}

		table.insert(snapshot._endlessBlasts, {
			x = source.x or 0,
			y = source.y or 0,
			r = M.ELITES.ember.explodeR,
			dmg = (tonumber(source.dmg) or 0) * M.ELITES.ember.explode,
			source = source
		})

		source._endlessEmberBurst = true
	end

	if set.splitter and not endlessElite.boss and type(snapshot.spawnEndlessSplit) == "function" then
		for i = 1, M.ELITES.splitter.split do
			snapshot:spawnEndlessSplit(source, i, M.ELITES.splitter.splitHp)
		end
	end
end

function M.takeWaveGold(self)
	if type(self) ~= "table" then
		return 0
	end

	local endlessGold = math.max(0, math.floor(tonumber(self._endlessGold) or 0))

	self._endlessGold = 0

	return endlessGold
end

function M.originiteBonus(gBattlefield, waveId)
	return fn4(gBattlefield, "originite", waveId)
end

M.MEDALS = {
	{
		id = "bronze",
		wave = 50
	},
	{
		id = "silver",
		wave = 70
	},
	{
		id = "gold",
		wave = 90
	},
	{
		id = "abyss",
		wave = 110
	}
}

function M.medalOf(waveId)
	local v1 = M.best(waveId)
	local wave = v1 and v1.wave or 0
	local v2

	for i, item in ipairs(M.MEDALS) do
		if wave >= item.wave then
			v2 = item.id
		end
	end

	return v2
end

function M.seenTribes()
	return fn9().tribes
end

function M.seenElites(waveId)
	return fn9().elites[fn1(waveId, 1, M.STAGES, 1)] or {}
end

function M.seenGatekeeper(waveId)
	return tonumber(fn9().gatekeepers[fn1(waveId, 1, M.STAGES, 1)]) or 0
end

function M.seeAll()
	local v1 = fn9()

	for i, item in ipairs(M.TRIBES) do
		v1.tribes[item] = true
	end

	for j = 1, M.STAGES do
		v1.elites[j] = v1.elites[j] or {}

		for i2, item2 in ipairs(M.ELITE_FAMILY[j] or {}) do
			v1.elites[j][item2] = true
		end

		v1.gatekeepers[j] = math.max(tonumber(v1.gatekeepers[j]) or 0, M.GATEKEEPER_FROM)
	end
end

function M.noteSpawn(snapshot, a1)
	if not M.isActive(snapshot) or type(a1) ~= "table" then
		return
	end

	local id = snapshot.wave and snapshot.wave.id or 0
	local endlessWaveEnemies = snapshot._endlessWaveEnemies

	if not endlessWaveEnemies or endlessWaveEnemies.waveId ~= id then
		endlessWaveEnemies = {
			waveId = id
		}
		snapshot._endlessWaveEnemies = endlessWaveEnemies
	end

	endlessWaveEnemies[#endlessWaveEnemies + 1] = a1
end

function M.waveProgress(snapshot)
	local valType = type(snapshot) == "table" and snapshot._endlessWaveEnemies or nil

	if not valType or #valType == 0 then
		return 0
	end

	local total = 0
	local total2 = 0

	for i, item in ipairs(valType) do
		local maxhp = math.max(0, tonumber(item.maxhp) or 0)

		total = total + maxhp

		local hp = tonumber(item.hp) or 0

		if hp > 0 then
			total2 = total2 + math.min(maxhp, hp)
		end
	end

	if total <= 0 then
		return 0
	end

	return math.max(0, math.min(99, math.floor((total - total2) / total * 100)))
end

local function fn17(bf)
	local list = {}
	local okCombat, Combat = pcall(require, "src.game.combat")
	local isRosterUnit = okCombat and Combat and Combat.battle_results and Combat.battle_results.isRosterUnit
	local Power = require("src.game.power")

	for i, rosterUnit in ipairs(bf.rosterUnits or {}) do
		if type(rosterUnit) == "table" and (not isRosterUnit or isRosterUnit(rosterUnit)) then
			local stats = rosterUnit.stats or {}

			list[#list + 1] = {
				sym = rosterUnit.sym,
				rank = rosterUnit.rank,
				grade = rosterUnit.grade,
				subclass = rosterUnit.subclass,
				subclassName = rosterUnit.subclassName,
				power = Power.powerSimple(stats.hp or 0, stats.atk or 0, stats.aspd or 0)
			}
		end
	end

	table.sort(list, function(a, b)
		return (a.power or 0) > (b.power or 0)
	end)

	local v1 = {}

	for j = 1, math.min(3, #list) do
		local v2 = list[j]

		v2.power = nil
		v1[j] = v2
	end

	return v1
end

local function fn18()
	local okCores, Cores = pcall(require, "src.game.cores")
	local list = {}

	if okCores and Cores and Cores.getActive then
		for i, item in ipairs(Cores.getActive() or {}) do
			if type(item) == "table" and item.key then
				list[#list + 1] = tostring(item.key)
			end
		end
	end

	return list
end

local function fn19(best)
	return (tonumber(best and best.wave) or 0) * 100 + (tonumber(best and best.pct) or 0)
end

M.score = fn19

function M.noteDefeat(snapshot, a1)
	if not M.isActive(snapshot) or snapshot._endlessRecorded or snapshot.sandboxMode then
		return nil
	end

	snapshot._endlessRecorded = true

	local stage = fn1(snapshot.stage or snapshot.currentStage, 1, M.STAGES, 1)
	local best = {
		stage = stage,
		wave = fn1(snapshot.wave and snapshot.wave.id, 1, nil, 1),
		pct = a1 and tonumber(a1.pct) or M.waveProgress(snapshot),
		machine = require("src.game.machines").get(),
		time = os and os.time and os.time() or 0,
		units = fn17(snapshot),
		cores = fn18()
	}
	local best2 = s1.best[stage]
	local v1 = not best2 or fn19(best) > fn19(best2)

	if v1 then
		s1.best[stage] = best
	end

	local runReportFinish = require("src.game.run_report").finish(snapshot, best, v1, fn19(best))
	local unranked = runReportFinish and (not a1 or not a1.unranked)

	if unranked then
		require("src.leaderboard").submit(runReportFinish)
	end

	table.insert(s1.recent, 1, best)

	while #s1.recent > M.RECENT_MAX do
		table.remove(s1.recent)
	end

	s3 = {
		entry = best,
		newBest = v1,
		best = s1.best[stage],
		bf = snapshot,
		runId = unranked and runReportFinish.runId or nil
	}

	return s3
end

function M.lastResult(a1)
	if s3 and (a1 == nil or s3.bf == a1) then
		return s3
	end

	return nil
end

function M.best(waveId)
	return s1.best[fn1(waveId, 1, M.STAGES, 1)]
end

function M.bestOverall()
	local best

	for i = 1, M.STAGES do
		local best2 = s1.best[i]

		if best2 and (not best or fn19(best2) > fn19(best)) then
			best = best2
		end
	end

	return best
end

function M.recent(a1)
	local list = {}

	for i, item in ipairs(s1.recent) do
		if a1 == nil or item.stage == a1 then
			list[#list + 1] = item
		end
	end

	return list
end

function M.slot(waveId)
	return s2[fn1(waveId, 1, nil, 1)]
end

function M.setSlot(waveId, a1)
	s2[fn1(waveId, 1, nil, 1)] = a1
end

function M.clearSlot(waveId)
	local v1 = fn1(waveId, 1, nil, 1)
	local v2 = s2[v1] ~= nil

	s2[v1] = nil

	return v2
end

function M.slots()
	return s2
end

local function fn20(a1)
	local v1 = tonumber(a1)

	if not v1 or v1 ~= math.floor(v1) or v1 < 1 or v1 > M.STAGES then
		return nil
	end

	return v1
end

local function fn21(snapshot)
	if type(snapshot) ~= "table" then
		return nil
	end

	local wave = fn1(snapshot.wave, 1, nil, nil)
	local stage = fn20(snapshot.stage)

	if not wave or not stage then
		return nil
	end

	local list = {}

	for i, unit in ipairs(type(snapshot.units) == "table" and snapshot.units or {}) do
		if i > 3 then
			break
		end

		if type(unit) == "table" then
			list[#list + 1] = {
				sym = type(unit.sym) == "string" and unit.sym or nil,
				rank = fn1(unit.rank, 1, 3, nil),
				grade = type(unit.grade) == "string" and unit.grade or nil,
				subclass = (type(unit.subclass) == "string" or type(unit.subclass) == "number") and unit.subclass or nil,
				subclassName = type(unit.subclassName) == "string" and unit.subclassName or nil
			}
		end
	end

	local list2 = {}

	for j, core in ipairs(type(snapshot.cores) == "table" and snapshot.cores or {}) do
		if type(core) == "string" then
			list2[#list2 + 1] = core
		end
	end

	return {
		stage = stage,
		wave = wave,
		pct = fn1(snapshot.pct, 0, 99, 0),
		machine = snapshot.machine == "blast" and "blast" or "nudge",
		time = fn1(snapshot.time, 0, nil, 0),
		units = list,
		cores = list2
	}
end

function M.serialize()
	return {
		version = 1,
		best = s1.best,
		recent = s1.recent,
		runSaves = s2,
		seen = s1.seen
	}
end

local function fn22(a1)
	local v1 = {
		tribes = {},
		elites = {},
		gatekeepers = {}
	}

	if type(a1) ~= "table" then
		return v1
	end

	for i in pairs(type(a1.tribes) == "table" and a1.tribes or {}) do
		if M.TRIBE_TRAITS[i] then
			v1.tribes[i] = true
		end
	end

	for k2, v2 in pairs(type(a1.elites) == "table" and a1.elites or {}) do
		local v3 = fn20(k2)

		if v3 and type(v2) == "table" then
			v1.elites[v3] = {}

			for j in pairs(v2) do
				if M.ELITES[j] then
					v1.elites[v3][j] = true
				end
			end
		end
	end

	for k3, waveId in pairs(type(a1.gatekeepers) == "table" and a1.gatekeepers or {}) do
		local v4 = fn20(k3)
		local v5 = fn1(waveId, 0, nil, nil)

		if v4 and v5 then
			v1.gatekeepers[v4] = v5
		end
	end

	return v1
end

function M.load(self)
	s1 = {
		best = {},
		recent = {}
	}
	s2 = {}
	s3 = nil

	if type(self) ~= "table" then
		return
	end

	for k2, snapshot in pairs(type(self.best) == "table" and self.best or {}) do
		local v1 = fn21(snapshot)
		local v2 = fn20(k2)

		if v1 and v2 and v1.stage == v2 then
			s1.best[v2] = v1
		end
	end

	for i, snapshot2 in ipairs(type(self.recent) == "table" and self.recent or {}) do
		local v3 = fn21(snapshot2)

		if v3 then
			s1.recent[#s1.recent + 1] = v3
		end

		if #s1.recent >= M.RECENT_MAX then
			break
		end
	end

	s2 = require("src.game.run_save").normalizeSlots(self.runSaves)
	s1.seen = fn22(self.seen)
end

function M.reset()
	M.load(nil)
end

return M
