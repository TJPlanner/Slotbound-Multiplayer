if jit then
	jit.off(true, true)
end

local M = {
	data = require("src.data.awakening")
}
local Constants = require("src.data.constants")

M.aliasesByVersion = {}

for k, v in pairs(M.data.catalogs) do
	local s1 = {}

	M.aliasesByVersion[k] = s1

	for k2, v2 in pairs(v.units) do
		local sym = s1[v2.sym] or {}

		s1[v2.sym] = sym

		for i, item in ipairs({
			v2.key or v2.name,
			v2.name,
			v2.english,
			v2.name .. " (" .. v2.english .. ")"
		}) do
			sym[item] = k2
		end

		local units = M.data.units[k2]

		if units and units.name == v2.name then
			sym[units.key or units.name] = k2
		end
	end
end

local function isUnitAlive(unit)
	return unit and unit.alive ~= false and not unit.dying and (unit.hp == nil or unit.hp > 0)
end

local function fn1(valType, a1)
	valType = tonumber(valType)

	return valType and valType == valType and valType ~= math.huge and valType ~= -math.huge and valType or a1
end

local function fn2(ally)
	return ally and (ally.sym == "Joker" and "J" or ally.sym)
end

function M.identity(unit)
	if not unit then
		return
	end

	local v1 = M.catalog(unit)
	local v10 = (M.aliasesByVersion[v1.version] or {})[fn2(unit)] or {}
	local subclassKey = v10[unit.subclassKey] or v10[unit.subclass] or v10[unit.subclassName] or v10[unit.skin] or v10[unit.name]

	subclassKey = subclassKey or unit.awakening and unit.awakening.unitId

	if subclassKey and v1.units[subclassKey] and v1.units[subclassKey].sym == fn2(unit) then
		return subclassKey
	end
end

function M.maxRank(unit)
	local evolution = Constants.evolution or {}

	return fn1(unit and unit.maxRank, fn1(evolution.maxRank, fn1((evolution.maxRankByGrade or {})[unit and unit.grade or "normal"], 3)))
end

function M.capacity(unit)
	local count = 0

	for i2, milestone in ipairs(M.data.milestones) do
		if milestone.rank <= M.maxRank(unit) then
			count = count + 1
		end
	end

	return count
end

function M.catalog(unit)
	local awakeningVersion = unit and (unit.awakening and unit.awakening.version or unit.awakeningVersion)

	return M.data.catalogs[awakeningVersion or 10] or M.data
end

local function fn3(unit, bf)
	local awakeningVersion = unit and (unit.awakening and unit.awakening.version or unit.awakeningVersion)

	bf = bf or unit and unit._awakeningBattle

	return awakeningVersion or bf and bf.awakeningVersion or 10
end

function M.isV7(unit, bf)
	return fn3(unit, bf) == 7
end

function M.isV8(unit, bf)
	return fn3(unit, bf) == 8
end

function M.isV10(unit, bf)
	return fn3(unit, bf) == 10
end

function M.isV8Family(unit, bf)
	local v1 = fn3(unit, bf)

	return v1 == 8 or v1 == 10
end

function M.isModern(unit, bf)
	local v1 = fn3(unit, bf)

	return v1 == 7 or v1 == 8 or v1 == 10
end

function M.bindRun(bf, a1)
	bf.awakeningVersion = a1 or bf.awakeningVersion or 10

	for i2, rosterUnit in ipairs(bf.rosterUnits or {}) do
		rosterUnit.awakeningVersion = bf.awakeningVersion
	end
end

function M.normalize(unit)
	if not unit then
		return
	end

	local awakening = unit.awakening

	if type(awakening) ~= "table" then
		awakening = {
			stage = 0,
			version = unit.awakeningVersion or 10,
			selected = {},
			seen = {}
		}
		unit.awakening = awakening
	end

	awakening.version = awakening.version or unit.awakeningVersion or 4

	local v1 = M.catalog(unit)

	if type(awakening.selected) ~= "table" then
		awakening.selected = {}
	end

	if type(awakening.seen) ~= "table" then
		awakening.seen = {}
	end

	awakening.unitId = M.identity(unit)

	local seen = {}
	local list = {}
	local v10 = {}
	local valType = type(awakening.levels) == "table" and awakening.levels or {}

	for i2, item2 in ipairs(awakening.selected) do
		if v1.candidates[item2] and not seen[item2] and #list < 5 then
			seen[item2] = true
			list[#list + 1] = item2
			awakening.seen[item2] = true
			v10[item2] = math.max(1, math.min(5, math.floor(fn1(valType[item2], i2))))
		end
	end

	awakening.selected = list
	awakening.levels = v10
	awakening.stage = #list

	if awakening.version == 10 then
		for i3, item3 in ipairs(list) do
			v10[item3] = #list
		end
	end

	if type(awakening.pending) == "table" then
		local list2 = {}
		local seen2 = {}

		for i4, item4 in ipairs(awakening.pending) do
			if v1.candidates[item4] and not seen[item4] and not seen2[item4] then
				list2[#list2 + 1] = item4
				seen2[item4] = true
				awakening.seen[item4] = true
			end
		end

		awakening.pending = #list2 > 0 and list2 or nil
	else
		awakening.pending = nil
	end

	return awakening
end

function M.stage(unit)
	return unit and unit.awakening and #(unit.awakening.selected or {}) or 0
end

function M.eligible(unit)
	if not M.identity(unit) then
		return false
	end

	local v1 = M.data.milestones[M.stage(unit) + 1]

	return v1 ~= nil and v1.rank <= M.maxRank(unit) and fn1(unit.rank or unit.star, 1) >= v1.rank and fn1(unit.absorbLV or unit.level, 1) >= v1.level
end

function M.available(self, unit)
	local Upgrade = require("src.ui.upgrade")

	return (self and self.sandboxMode or not Upgrade.getAwakeningUnlocked or Upgrade.getAwakeningUnlocked()) and M.eligible(unit) or false
end

function M.pool(unit)
	local v1 = M.identity(unit)
	local list = {}

	for i2, candidate in ipairs(v1 and M.catalog(unit).units[v1] and M.catalog(unit).units[v1].candidates or {}) do
		if v1 ~= "D04" or candidate ~= "D14" then
			list[#list + 1] = candidate
		end
	end

	return list
end

function M.offer(unit, fn43)
	if not M.eligible(unit) then
		return
	end

	local v1 = M.normalize(unit)

	if v1.pending then
		return v1.pending
	end

	fn43 = fn43 or function(a1)
		return love.math.random(a1)
	end

	local seen = {}
	local v10 = {}
	local v11 = {}
	local list = {}

	for i2, item2 in ipairs(v1.selected) do
		seen[item2] = true
	end

	for i3, item3 in ipairs(M.pool(unit)) do
		if not seen[item3] then
			list[#list + 1] = item3

			local seen2 = v1.seen[item3] and v11 or v10

			seen2[#seen2 + 1] = item3
		end
	end

	local list2 = {}
	local seen3 = {}

	local function fn44(a1, a2)
		local list3 = {}

		for i6, item5 in ipairs(a1) do
			if not seen3[item5] then
				list3[#list3 + 1] = item5
			end
		end

		for i7 = 1, math.min(a2, #list3) do
			local v13 = table.remove(list3, fn43(#list3))

			list2[#list2 + 1] = v13
			seen3[v13] = true
		end
	end

	if v1.stage ~= 0 then
		fn44(v10, 2)
		fn44(v11, 1)
		fn44(list, 3 - #list2)
	else
		fn44(list, 3)
	end

	for i4 = #list2, 2, -1 do
		local v12 = fn43(i4)

		list2[i4], list2[v12] = list2[v12], list2[i4]
	end

	for i5, item4 in ipairs(list2) do
		v1.seen[item4] = true
	end

	v1.pending = list2

	return list2
end

function M.choose(unit, a1)
	if not M.eligible(unit) then
		return false
	end

	local v1 = M.normalize(unit)

	for i2, item2 in ipairs(v1.pending or {}) do
		if a1 == item2 then
			v1.selected[#v1.selected + 1] = a1
			v1.stage = #v1.selected
			v1.levels[a1] = v1.stage

			if v1.version == 10 then
				for i3, item3 in ipairs(v1.selected) do
					v1.levels[item3] = v1.stage
				end
			end

			v1.pending = nil

			return true
		end
	end

	return false
end

function M.summary(unit)
	local v1 = M.stage(unit)
	local milestones = M.data.milestones[v1 + 1]
	local v10 = milestones and "다음 각성: Lv." .. milestones.level .. (milestones.rank > 3 and " / " .. milestones.rank .. "성" or "") or "모든 각성 완료"

	return "각성 " .. v1 .. "/" .. M.capacity(unit), v10
end

function M.has(unit, a1)
	local selected = unit and unit.awakening and unit.awakening.selected

	if not selected then
		return false
	end

	local v1 = 1
	local v10 = selected[1]

	while v10 ~= nil and v10 ~= a1 do
		v1 = v1 + 1
		v10 = selected[v1]
	end

	if v10 == nil then
		return false
	end

	return M.catalog(unit).candidates[a1] and true or false
end

function M.level(target, a1)
	local selected = target and target.awakening and target.awakening.selected

	if not selected then
		return 0
	end

	local v1 = 1
	local v10 = selected[1]

	while v10 ~= nil and v10 ~= a1 do
		v1 = v1 + 1
		v10 = selected[v1]
	end

	if v10 == nil or not M.catalog(target).candidates[a1] then
		return 0
	end

	local awakening = target.awakening

	if awakening.version == 10 then
		return math.min(5, #awakening.selected)
	end

	local valType = type(awakening.levels) == "table" and awakening.levels[a1]

	return math.max(1, math.min(5, math.floor(fn1(valType, v1))))
end

M.values = {
	W01 = {
		12,
		10,
		8,
		7,
		6
	},
	W02 = {
		12,
		18,
		24,
		27,
		30
	},
	W03 = {
		8,
		12,
		16,
		18,
		20
	},
	W04 = {
		8,
		12,
		16,
		18,
		20
	},
	W05 = {
		6,
		9,
		12,
		14,
		16
	},
	W06 = {
		6,
		9,
		12,
		14,
		16
	},
	W07 = {
		10,
		15,
		20,
		23,
		25
	},
	W08 = {
		16,
		14,
		12,
		10,
		9
	},
	W09 = {
		35,
		50,
		65,
		75,
		85
	},
	W10 = {
		60,
		85,
		110,
		125,
		140
	},
	W11 = {
		8,
		12,
		16,
		18,
		20
	},
	W12 = {
		10,
		15,
		20,
		23,
		25
	},
	W13 = {
		10,
		14,
		18,
		20,
		22
	},
	W14 = {
		14,
		12,
		10,
		9,
		8
	},
	W15 = {
		8,
		12,
		16,
		20,
		24
	},
	W16 = {
		20,
		30,
		40,
		45,
		50
	},
	W17 = {
		10,
		16,
		22,
		25,
		28
	},
	W18 = {
		18,
		26,
		34,
		38,
		42
	},
	A01 = {
		8,
		12,
		16,
		18,
		20
	},
	A02 = {
		8,
		7,
		6,
		5.5,
		5
	},
	A03 = {
		50,
		75,
		100,
		125,
		150
	},
	A04 = {
		8,
		12,
		16,
		18,
		20
	},
	A05 = {
		6,
		9,
		12,
		14,
		16
	},
	A06 = {
		25,
		35,
		45,
		50,
		55
	},
	A07 = {
		8,
		12,
		16,
		18,
		20
	},
	A08 = {
		8,
		12,
		16,
		18,
		20
	},
	A09 = {
		15,
		22,
		30,
		34,
		38
	},
	A10 = {
		6,
		10,
		14,
		16,
		18
	},
	A11 = {
		18,
		16,
		14,
		12,
		10
	},
	A12 = {
		6,
		9,
		12,
		14,
		16
	},
	A13 = {
		8,
		12,
		16,
		20,
		24
	},
	A14 = {
		10,
		15,
		20,
		23,
		25
	},
	A15 = {
		20,
		30,
		40,
		45,
		50
	},
	S01 = {
		8,
		12,
		16,
		18,
		20
	},
	S02 = {
		16,
		14,
		12,
		10,
		9
	},
	S03 = {
		8,
		12,
		16,
		18,
		20
	},
	S04 = {
		0.3,
		0.4,
		0.5,
		0.6,
		0.7
	},
	S05 = {
		10,
		15,
		20,
		23,
		25
	},
	S06 = {
		6,
		10,
		14,
		17,
		20
	},
	S07 = {
		10,
		15,
		20,
		23,
		25
	},
	S08 = {
		5,
		8,
		10,
		12,
		14
	},
	S09 = {
		6,
		10,
		14,
		17,
		20
	},
	S10 = {
		16,
		14,
		12,
		11,
		10
	},
	S11 = {
		10,
		15,
		20,
		23,
		25
	},
	S12 = {
		25,
		38,
		50,
		58,
		65
	},
	S13 = {
		35,
		50,
		65,
		75,
		85
	},
	S14 = {
		70,
		85,
		100,
		110,
		120
	},
	S15 = {
		40,
		60,
		80,
		90,
		100
	},
	M01 = {
		10,
		15,
		20,
		23,
		25
	},
	M02 = {
		6,
		9,
		12,
		14,
		16
	},
	M03 = {
		10,
		15,
		20,
		23,
		25
	},
	M04 = {
		15,
		22,
		30,
		34,
		38
	},
	M05 = {
		10,
		15,
		20,
		23,
		25
	},
	M06 = {
		4,
		6,
		8,
		9,
		10
	},
	M07 = {
		12,
		18,
		24,
		27,
		30
	},
	M08 = {
		3,
		5,
		7,
		8,
		9
	},
	M09 = {
		6,
		9,
		12,
		14,
		16
	},
	M10 = {
		14,
		20,
		26,
		30,
		34
	},
	M11 = {
		20,
		28,
		35,
		40,
		45
	},
	M12 = {
		8,
		12,
		16,
		18,
		20
	},
	M13 = {
		40,
		55,
		70,
		80,
		90
	},
	M14 = {
		30,
		45,
		60,
		68,
		75
	},
	M15 = {
		12,
		18,
		24,
		27,
		30
	},
	M16 = {
		8,
		12,
		16,
		18,
		20
	},
	M17 = {
		6,
		9,
		12,
		14,
		16
	},
	M18 = {
		14,
		12,
		10,
		9,
		8
	},
	M19 = {
		8,
		12,
		16,
		18,
		20
	},
	M20 = {
		15,
		22,
		30,
		34,
		38
	},
	M21 = {
		6,
		9,
		12,
		14,
		16
	},
	M22 = {
		45,
		65,
		85,
		95,
		105
	},
	M23 = {
		8,
		12,
		16,
		18,
		20
	},
	M24 = {
		8,
		12,
		16,
		18,
		20
	},
	H01 = {
		15,
		22,
		30,
		34,
		38
	},
	H02 = {
		0.4,
		0.6,
		0.8,
		0.9,
		1
	},
	H03 = {
		6,
		9,
		12,
		14,
		16
	},
	H04 = {
		10,
		15,
		20,
		23,
		25
	},
	H05 = {
		25,
		38,
		50,
		58,
		65
	},
	H06 = {
		12,
		18,
		24,
		27,
		30
	},
	H07 = {
		8,
		12,
		16,
		18,
		20
	},
	H08 = {
		8,
		12,
		16,
		20,
		24
	},
	H09 = {
		20,
		30,
		40,
		45,
		50
	},
	H10 = {
		10,
		15,
		20,
		23,
		25
	},
	H11 = {
		10,
		15,
		20,
		23,
		25
	},
	H12 = {
		0.2,
		0.3,
		0.4,
		0.45,
		0.5
	},
	H13 = {
		14,
		12,
		10,
		9,
		8
	},
	H14 = {
		9,
		8,
		7,
		6,
		5
	},
	H15 = {
		6,
		9,
		12,
		14,
		16
	},
	D01 = {
		6,
		10,
		14,
		17,
		20
	},
	D02 = {
		15,
		22,
		30,
		34,
		38
	},
	D03 = {
		8,
		12,
		16,
		18,
		20
	},
	D04 = {
		6,
		10,
		14,
		16,
		20
	},
	D05 = {
		6,
		9,
		12,
		14,
		16
	},
	D06 = {
		12,
		18,
		24,
		27,
		30
	},
	D07 = {
		10,
		15,
		20,
		23,
		25
	},
	D08 = {
		4,
		7,
		10,
		12,
		14
	},
	D09 = {
		8,
		12,
		16,
		18,
		20
	},
	D10 = {
		6,
		9,
		12,
		14,
		16
	},
	D11 = {
		8,
		12,
		16,
		18,
		20
	},
	D12 = {
		16,
		14,
		12,
		11,
		10
	},
	D13 = {
		100,
		120,
		140,
		150,
		160
	},
	D14 = {
		6,
		10,
		14,
		17,
		20
	},
	D15 = {
		20,
		30,
		40,
		45,
		50
	},
	J01 = {
		8,
		12,
		16,
		18,
		20
	},
	J02 = {
		10,
		15,
		20,
		23,
		25
	},
	J03 = {
		15,
		22,
		30,
		34,
		38
	},
	J04 = {
		20,
		30,
		40,
		45,
		50
	},
	J05 = {
		10,
		15,
		20,
		23,
		25
	},
	J06 = {
		18,
		15,
		12,
		11,
		10
	},
	J07 = {
		10,
		15,
		20,
		23,
		25
	},
	J08 = {
		20,
		28,
		36,
		38,
		40
	},
	J09 = {
		15,
		22,
		30,
		34,
		38
	},
	J10 = {
		15,
		22,
		30,
		34,
		38
	},
	J11 = {
		8,
		12,
		16,
		18,
		20
	},
	J12 = {
		0.3,
		0.4,
		0.5,
		0.55,
		0.6
	},
	J13 = {
		20,
		35,
		50,
		65,
		80
	},
	J14 = {
		0.4,
		0.6,
		0.8,
		0.9,
		1
	},
	J15 = {
		6,
		9,
		12,
		14,
		16
	},
	J16 = {
		10,
		15,
		20,
		23,
		25
	}
}

function M.value(unit, a1)
	local selected = unit and unit.awakening and unit.awakening.selected

	if not selected then
		return 0
	end

	local v1 = 1
	local v10 = selected[1]

	while v10 ~= nil and v10 ~= a1 do
		v1 = v1 + 1
		v10 = selected[v1]
	end

	if v10 == nil then
		return 0
	end

	local valuesV10 = M.isV10(unit) and M.valuesV10 or M.isV8Family(unit) and M.valuesV8 or M.isV7(unit) and M.valuesV7 or M.values
	local v11 = M.level(unit, a1)

	return v11 > 0 and valuesV10 and valuesV10[a1] and valuesV10[a1][v11] or 0
end

local function fn4(unit)
	if not unit._awakening then
		unit._awakening = {
			time = 0,
			cd = {},
			tokens = {},
			hits = {}
		}
	end

	return unit._awakening
end

local function fn5(unit)
	return unit and unit._awakening and unit._awakening.time or 0
end

local function fn6(unit, unit2)
	local awakeningBattle = unit._awakeningBattle or unit2._awakeningBattle
	local px, py = M.groundPoint(unit, awakeningBattle)
	local px2, py2 = M.groundPoint(unit2, awakeningBattle)

	return math.sqrt((px - px2)^2 + (py - py2)^2)
end

function M.groundPoint(unit)
	return unit.x or 0, unit.groundY or unit._groundY or unit.y or 0
end

local function fn7(unit, unit2)
	if not unit or not unit2 or unit.lane and unit2.lane and unit.lane ~= unit2.lane then
		return false
	end

	local awakeningBattle = unit._awakeningBattle or unit2._awakeningBattle

	return not awakeningBattle or not _G.__slotStage6RiftTargetAllowed or _G.__slotStage6RiftTargetAllowed(awakeningBattle, unit, unit2)
end

local function fn8(unit)
	return unit.side == "enemy" and -1 or 1
end

local function fn9(unit)
	if not unit then
		return
	end

	return unit.pendingTarget or unit._awakening and unit._awakening.target or unit.target or unit._lastAttackTarget
end

local function fn10(unit)
	return isUnitAlive(unit) and not unit.isShadowMinion and not unit.isSummon and not unit.isFireSpirit and not unit.isWildBeast and not unit.isGuardianGolem and not unit.isWoodenWatchtower and not unit._tricksterCharm and not unit.isDecoyDummy and unit.rosterIndex ~= nil
end

local function canCastSkill(unit)
	return isUnitAlive(unit) and (unit.stunT or 0) <= 0 and (unit.freezeT or 0) <= 0 and (unit._frostSpikeFreezeT or 0) <= 0 and not unit._venomMawSwallowed and not unit._petrified and not unit._caveBasiliskPetrified and not unit._oathHelmStone and not unit._succubusCharm and not unit._wastelandPiperCharm and (unit.fearT or 0) <= 0 and not unit._spaceWizardExchangeMotion and not unit._escapeCloakRetreat and not unit._marshDriveAir and not unit._hellEnforcerExecutionLock and not unit._cosmicPressure
end

local function fn(unit)
	return unit and unit.role ~= "archer" and (unit.distance or 0) < 100
end

local function fn11(unit)
	return unit and (unit.isBoss or unit.boss or unit._bossSpec or unit.isBossUnit or unit.bossKind or unit.isFinalBoss or unit.finalBoss)
end

local s2 = {
	"_batSummonCasting",
	"_lizardWarlordRoarCasting",
	"_dragonkinBoilingCasting",
	"_bloodtailStingCasting",
	"_bloodMoonSlashCasting",
	"_curseDollCasting",
	"_lizardShamanSeedCasting",
	"_hellWitchSoulCasting",
	"_spineCarapaceCasting",
	"_huntingCommandCasting",
	"_archRageCasting",
	"_razorscaleRainCasting",
	"_gazerGazeCasting",
	"_caveDevourCasting"
}

M.CASTING_FLAGS = s2

local function fn12(unit)
	if not unit then
		return false
	end

	local skill = unit.skill

	if skill and (skill.state == "active" or skill.state == "casting" or skill.state == "precast" or skill.active == true) then
		return true
	end

	if unit._casting or unit._bossSkillBusy or unit._venomMawBusy or unit._spineCarapaceCasting then
		return true
	end

	if unit.side == "enemy" and require("src.game.combat").retaliation_sigil.enemyCasting(unit) then
		return true
	end

	for i2 = 1, #s2 do
		local v1 = unit[s2[i2]]

		if v1 == true or type(v1) == "number" and v1 > 0 then
			return true
		end
	end

	return false
end

local function fn13(unit)
	return unit and unit.anim and unit.anim.name:find("attack", 1, true) == 1 and not fn12(unit) and unit._awakening and unit._awakening.action and not unit._crossfireAttackMotion
end

local function fn14(bf, unit, a1)
	return M.has(unit, a1) and (fn4(unit).cd[a1] or 0) <= fn5(bf)
end

local function fn15(unit, unit2, a1, a2)
	fn4(unit2).cd[a1] = fn5(unit) + a2
end

local function fn16(bf, unit, a1)
	local tokens = fn4(unit).tokens[a1]

	if tokens and tokens.expires >= fn5(bf) then
		return tokens
	end
end

local function fn17(bf, unit, a1, a2, a3, target)
	local v1 = fn16(bf, unit, a1)

	if not v1 or a2 >= v1.p then
		fn4(unit).tokens[a1] = {
			p = a2,
			expires = fn5(bf) + a3,
			target = target
		}
	end
end

local function fn18(bf, ally, a1, fn43, a2)
	local list = {}
	local v1 = {}

	for i2, unit in ipairs(bf.allies or {}) do
		if unit ~= ally and fn10(unit) and fn7(ally, unit) then
			local v10 = fn6(ally, unit)

			if v10 <= a1 and (not fn43 or fn43(unit)) then
				list[#list + 1] = unit
				v1[unit] = v10
			end
		end
	end

	table.sort(list, function(a, b)
		local v11 = a2 and (a.hp or 0) / math.max(1, a.maxhp or 1) or v1[a]
		local v12 = a2 and (b.hp or 0) / math.max(1, b.maxhp or 1) or v1[b]

		if v11 ~= v12 then
			return v11 < v12
		end

		if a2 and M.isModern(ally, bf) and v1[a] ~= v1[b] then
			return v1[a] < v1[b]
		end

		return tostring(a.uuid or a.rosterIndex or "") < tostring(b.uuid or b.rosterIndex or "")
	end)

	return list
end

local function fn19(unit, ally)
	return ((ally.x or 0) - (unit.x or 0)) * fn8(unit) > 0
end

local function fn20(bf, ally, a1, a2)
	local v1
	local v10
	local v11
	local v12

	for i2, unit in ipairs(bf.allies or {}) do
		if unit ~= ally and fn10(unit) and fn7(ally, unit) then
			local v13 = fn6(ally, unit)

			if v13 <= a1 then
				local v14

				if not a2 then
					v14 = not fn19(ally, unit) and (not M.isModern(ally, bf) or (unit.x or 0) ~= (ally.x or 0))
				else
					v14 = fn19(ally, unit)
				end

				if v14 then
					if not v1 or v13 < v10 then
						v1, v10, v11, v12 = unit, v13, nil, false
					elseif v13 == v10 then
						v11 = v11 or tostring(v1.uuid or v1.rosterIndex or "")

						local rosterIndex = tostring(unit.uuid or unit.rosterIndex or "")

						if rosterIndex < v11 then
							v1, v11, v12 = unit, rosterIndex, false
						elseif rosterIndex == v11 then
							v12 = true
						end
					end
				end
			end
		end
	end

	return v1, v12
end

local function fn21(bf, unit, a1)
	local v1, v10 = fn20(bf, unit, a1, true)

	if v10 then
		return fn18(bf, unit, a1, function(ally)
			return fn19(unit, ally)
		end)[1]
	end

	return v1
end

local function fn22(bf, ally, a1)
	local v1, v10 = fn20(bf, ally, a1, false)

	if v10 then
		return fn18(bf, ally, a1, function(ally2)
			return not fn19(ally, ally2) and (not M.isModern(ally, bf) or (ally2.x or 0) ~= (ally.x or 0))
		end)[1]
	end

	return v1
end

local function fn23(bf, unit, a1)
	local list = {}
	local v1 = {}

	for i2, unit2 in ipairs(bf.enemies or {}) do
		if isUnitAlive(unit2) and not unit2._tricksterCharm and fn7(unit, unit2) then
			local v10 = fn6(unit, unit2)

			if v10 <= a1 and (not bf._awakeningValid or bf._awakeningValid(unit2, unit, bf)) then
				list[#list + 1] = unit2
				v1[unit2] = v10
			end
		end
	end

	table.sort(list, function(a, b)
		local v11 = v1[a]
		local v12 = v1[b]

		if v11 ~= v12 then
			return v11 < v12
		end

		return tostring(a.uuid or a._awakeningSerial or "") < tostring(b.uuid or b._awakeningSerial or "")
	end)

	return list
end

local function fn24(unit, unit2, a1, cooldown, a2)
	local v1 = fn4(unit2)

	if (v1.cd["team:" .. a1] or 0) > fn5(unit) then
		return false
	end

	if a2 then
		v1.cd["team:" .. a1] = fn5(unit) + cooldown
	end

	return true
end

function M.beginBattle(bf)
	if not bf.awakeningVersion then
		for k10, v10 in pairs(bf.rosterUnits or {}) do
			if v10.awakening then
				bf.awakeningVersion = v10.awakening.version

				break
			end
		end
	end

	M.bindRun(bf)

	local stage = 0

	for i2, unit in ipairs(bf.allies or {}) do
		local unit3 = (bf.rosterUnits or {})[unit.rosterIndex or 0]

		unit.awakening = unit3 and M.normalize(unit3) or nil
		unit.awakeningVersion = bf.awakeningVersion
		unit._awakening = nil
		unit._awakeningBattle = bf
		stage = math.max(stage, M.stage(unit))
	end

	bf._awakening = {
		serial = 0,
		time = 0,
		queue = {},
		budget = {},
		stage = stage
	}

	for i3, unit2 in ipairs(bf.allies or {}) do
		local v1 = fn4(unit2)

		v1.startHP = unit2.maxhp or unit2.hp or 1
		v1.h01 = fn21(bf, unit2, math.huge) ~= nil
		v1.lastBasic = 0
		v1.x = unit2.x
		v1.y = unit2.y
		v1.still = 0
		v1.firstBasic = false

		local rosterIndex = tostring(unit2.uuid or unit2.rosterIndex)

		bf._awakening.budget[rosterIndex] = {
			spent = 0,
			cap = v1.startHP * ({
				0,
				0.1,
				0.15,
				0.2,
				0.22,
				0.24
			})[stage + 1]
		}
		v1.budgetKey = rosterIndex
	end
end

function M.budget(unit, unit2)
	if not unit or not unit._awakening then
		return {
			spent = 0,
			cap = 0
		}
	end

	local budgetKey = fn4(unit2).budgetKey or tostring(unit2.uuid or unit2.rosterIndex or unit2)
	local budget = unit._awakening.budget[budgetKey]

	if not budget then
		budget = {
			spent = 0,
			cap = (unit2.maxhp or 0) * ({
				0,
				0.1,
				0.15,
				0.2,
				0.22,
				0.24
			})[unit._awakening.stage + 1]
		}
		unit._awakening.budget[budgetKey] = budget
	end

	return budget
end

function M.heal(unit, unit2, a1, unit3, a2)
	if not isUnitAlive(unit2) then
		return 0
	end

	local v1 = M.budget(unit, unit2)
	local maxhp = math.max(0, math.min(a1 or 0, v1.cap - v1.spent, (unit2.maxhp or 0) - (unit2.hp or 0)))

	unit2.hp = (unit2.hp or 0) + maxhp
	v1.spent = v1.spent + maxhp

	require("src.game.combat").battle_meter.healed(unit3, maxhp, nil, a2 and "awakening:" .. a2 or "awakening", unit2)

	return maxhp
end

function M.shield(unit, unit2, a1, a2, a3, a4)
	if not isUnitAlive(unit2) then
		return 0
	end

	local v1 = fn4(unit2)

	v1.shields = v1.shields or {}

	local shields = v1.shields[a1]
	local v10 = shields and shields.expires >= fn5(unit) and shields.amount or 0
	local v11 = M.budget(unit, unit2)
	local spent = math.max(0, math.min(a2 - v10, v11.cap - v11.spent))

	if spent > 0 then
		v1.shields[a1] = {
			amount = v10 + spent,
			expires = fn5(unit) + a3,
			by = a4
		}
		v11.spent = v11.spent + spent
	end

	return spent
end

function M.absorb(unit, unit2, a1)
	for k10, v10 in pairs(fn4(unit2).shields or {}) do
		if v10.expires >= fn5(unit) then
			local amount = math.min(v10.amount, a1)

			v10.amount = v10.amount - amount
			a1 = a1 - amount

			if amount > 0 then
				require("src.game.combat").battle_meter.shieldFrom(unit2, amount, "awakening:" .. tostring(k10), v10.by)
			end
		end
	end

	return a1
end

function M.schedule(unit, a1, a2)
	if unit and unit._awakening then
		unit._awakening.queue[#unit._awakening.queue + 1] = {
			at = fn5(unit) + a1,
			run = a2
		}
	end
end

function M.extra(bf, unit, target, a1)
	if not isUnitAlive(target) or a1 <= 0 or not bf._awakeningDamage then
		return
	end

	return bf._awakeningDamage(target, a1, unit, nil, {
		awakeningDamage = true,
		noProcs = true,
		indirect = true
	})
end

function M.cooldownCredit(unit, unit2, a1)
	local skill = unit2 and unit2.skill

	if not skill or not skill.cd or skill.cd <= 0 or skill.kind == "VictorySignal" then
		return 0
	end

	local v1 = fn4(unit2)
	local cast = v1.cast or {}
	local v10 = fn5(unit) - (cast.at or fn5(unit))
	local cdT = math.max(cast.external or 0, skill._chainResetCredit or 0, 0, (skill.cdT or 0) - v10 - (cast.credit or 0))
	local cd = math.min(skill.cd, math.max(0.75, 0.6 * skill.cd))
	local remainingCd = math.max(0, math.min(a1, skill.cd - (skill.cdT or 0), skill.cd * 0.4 - cdT - (cast.credit or 0), skill.cd - cd - (cast.credit or 0)))

	cast.credit = (cast.credit or 0) + remainingCd
	v1.cast = cast
	skill.cdT = (skill.cdT or 0) + remainingCd

	return remainingCd
end

function M.externalCooldown(unit, a1)
	if not unit or not unit._awakeningBattle then
		return
	end

	local v1 = fn4(unit)

	v1.cast = v1.cast or {
		at = fn5(unit._awakeningBattle),
		hits = {}
	}
	v1.cast.external = (v1.cast.external or 0) + math.max(0, a1 or 0)
end

function M.skillBegin(unit)
	local awakeningBattle = unit and unit._awakeningBattle

	if not awakeningBattle then
		return
	end

	local v1 = fn4(unit)
	local skill = unit.skill

	if v1.cast and v1.cast.skill == skill and fn12(unit) then
		return
	end

	v1.cast = {
		credit = 0,
		at = fn5(awakeningBattle),
		skill = skill,
		hits = {},
		target = v1.nextAim or fn9(unit),
		id = (v1.castSerial or 0) + 1
	}
	v1.castSerial = v1.cast.id
	v1.nextAim = nil

	local v10 = fn16(awakeningBattle, unit, "M12")

	if v10 then
		v1.cast.M12 = v10.p
		v1.tokens.M12 = nil
	end
end

function M.basicStart(bf, unit, unit2)
	if not bf or not bf._awakening or not unit or unit._crossfireAttackMotion then
		return
	end

	local v1 = fn4(unit)

	v1.serial = (v1.serial or 0) + 1
	v1.target = unit2
	v1.lastBasic = fn5(bf)
	v1.firstBasic = true
	v1.action = {
		clear = true,
		bonus = 0,
		id = v1.serial,
		target = unit2,
		at = fn5(bf),
		hits = {}
	}

	if isUnitAlive(unit2) and M.has(unit, "D04") then
		for i2, unit3 in ipairs(fn18(bf, unit, 70, fn)) do
			if fn9(unit3) == unit2 then
				v1.action.paired = true

				break
			end
		end
	end

	for i3, item2 in ipairs({
		"W02",
		"W18",
		"M07"
	}) do
		local v10 = fn16(bf, unit, item2)

		if v10 then
			v1.action.bonus = v1.action.bonus + v10.p
			v1.tokens[item2] = nil
		end
	end

	for i4, item3 in ipairs({
		"D08",
		"M10"
	}) do
		local v11 = fn16(bf, unit, item3)

		if v11 and v11.target == unit2 then
			v1.action.bonus = v1.action.bonus + v11.p
			v1.action[item3] = true

			if item3 == "M10" then
				fn15(bf, unit, item3, 5)
			end
		end

		v1.tokens[item3] = nil
	end

	if unit.side == "enemy" then
		if v1.previousTarget and v1.previousTarget ~= unit2 and fn10(unit2) then
			for i5, unit4 in ipairs(bf.allies or {}) do
				if unit4 == v1.previousTarget and fn14(bf, unit4, "W09") and canCastSkill(unit4) and fn6(unit4, unit) <= (unit4.distance or 35) and fn24(bf, unit, "W09", 3) then
					fn24(bf, unit, "W09", 3, true)
					fn15(bf, unit4, "W09", 6)
					M.extra(bf, unit4, unit, (unit4.dmg or 0) * M.value(unit4, "W09") / 100)
				end
			end
		end

		v1.previousTarget = unit2
		v1.action.entry = v1.approached and not v1.entryAttempted and fn(unit)

		if v1.action.entry then
			v1.entryAttempted = true
		end

		for i6, item4 in ipairs({
			"W11",
			"J02",
			"J11"
		}) do
			local v12 = fn16(bf, unit, item4)

			if v12 then
				v1.action[item4] = v12.p
				v1.tokens[item4] = nil
			end
		end
	end
end

function M.basicRelease(unit, target)
	if not unit._awakening or not target then
		return
	end

	local action = fn4(target).action

	if not action or action.released then
		return
	end

	action.released = true

	local target2 = action.target

	if isUnitAlive(target2) then
		local v1 = (target2.x or 0) - (target.x or 0)
		local v10 = (target2.y or 0) - (target.y or 0)
		local v11 = math.max(0.001, fn6(target, target2))

		for i2, item2 in ipairs(fn18(unit, target, v11)) do
			local v12 = (item2.x or 0) - (target.x or 0)
			local v13 = (item2.y or 0) - (target.y or 0)
			local v14 = (v12 * v1 + v13 * v10) / v11

			if v14 > 10 and v14 < v11 - 10 and math.abs(v12 * v10 - v13 * v1) / v11 <= 20 then
				action.clear = false
			end
		end
	end

	M.intercept(unit, target, true)

	if fn14(unit, target, "S12") then
		for i3, unit2 in ipairs(fn23(unit, target, target.distance or 35)) do
			if unit2 ~= target2 and (fn4(unit2).crossings or {})[target] and fn5(unit) - fn4(unit2).crossings[target] <= 1 then
				M.extra(unit, target, unit2, (target.dmg or 0) * M.value(target, "S12") / 100)
				fn15(unit, target, "S12", 6)

				break
			end
		end
	end

	fn4(target).tokens.H06 = nil
end

function M.retarget(bf, unit, a1)
	local v1 = fn4(unit)
	local action = v1.action

	if not a1 or not action or action.released or action.retargeted or isUnitAlive(a1.target) then
		return
	end

	local v10 = M.has(unit, "W07") and "W07" or M.has(unit, "A10") and "A10" or M.has(unit, "D09") and "D09"

	if not v10 or not fn14(bf, unit, v10) then
		return
	end

	local v11 = fn23(bf, unit, M.basicRange(bf, unit, nil, unit.distance or 35, false))[1]

	if not v11 then
		return
	end

	action.retargeted = true
	action.bonus = action.bonus + M.value(unit, v10)
	action.target = v11
	v1.target = v11
	a1.target = v11

	if unit.shotPending then
		unit.pendingTarget = v11
	end

	action.retargetId = v10

	if v10 ~= "D09" then
		fn15(bf, unit, v10, 6)
	end
end

function M.basicBonus(bf, unit, unit2, awakeningAction)
	if not unit or not unit2 then
		return 0
	end

	local v1 = fn4(unit)
	local bonus = awakeningAction and awakeningAction.bonus or 0

	local function fn43(a1, a2)
		if a2 then
			bonus = bonus + M.value(unit, a1)
		end
	end

	local v10 = fn6(unit, unit2)
	local v11 = (unit2.hp or 0) / math.max(1, unit2.maxhp or 1)

	fn43("W04", #fn23(bf, unit, 55) >= 2)

	local v12 = fn23(bf, unit, 70)

	fn43("W05", #v12 == 1 and v12[1] == unit2)
	fn43("W12", v11 <= 0.3)

	if fn14(bf, unit, "W17") and v1.lastHitTarget and v1.lastHitTarget ~= unit2 and fn5(bf) - (v1.lastHitAt or -99) <= 4 then
		fn43("W17", true)

		awakeningAction.w17 = true
	end

	fn43("A01", v10 >= 100)
	fn43("A05", awakeningAction and awakeningAction.clear)
	fn43("A09", fn12(unit2))
	fn43("D02", fn12(unit2))

	for i2, unit3 in ipairs(fn18(bf, unit, math.huge)) do
		if fn9(unit3) == unit2 then
			fn43("A04", true)

			break
		end
	end

	fn43("S01", v10 >= 35)
	fn43("S03", fn21(bf, unit, 55))
	fn43("S07", v11 >= 0.7)
	fn43("D07", v11 >= 0.7)

	for i3, ally in ipairs(fn23(bf, unit2, 45)) do
		if ally ~= unit2 and fn19(unit, ally) and ((ally.x or 0) - (unit2.x or 0)) * fn8(unit) > 0 and math.abs((ally.x or 0) - (unit2.x or 0)) <= 40 and math.abs((ally.y or 0) - (unit2.y or 0)) <= 20 then
			fn43("S11", true)

			break
		end
	end

	fn43("D03", #fn23(bf, unit2, 50) == 1)
	fn43("D05", fn9(unit2) == unit)
	fn43("H04", not fn(unit2))
	fn43("H07", fn18(bf, unit, 45)[1])
	fn43("D04", awakeningAction and awakeningAction.paired)

	if M.has(unit, "D15") and fn16(bf, unit2, "released") and fn24(bf, unit2, "D15", 6) then
		bonus = bonus + M.value(unit, "D15")
		awakeningAction.d15 = true
	end

	local v13 = 0

	for i4, unit4 in ipairs(bf.allies or {}) do
		if fn10(unit4) and M.has(unit4, "M06") and fn18(bf, unit4, 70, function(unit5)
			return fn2(unit4) ~= fn2(unit5) and fn(unit5)
		end)[1] == unit then
			v13 = math.max(v13, M.value(unit4, "M06"))
		end
	end

	bonus = bonus + v13

	local summonOwner = v1.summonOwner

	if isUnitAlive(summonOwner) and fn5(bf) - (fn4(summonOwner).lastBasic or 0) >= 2 then
		bonus = bonus + M.value(summonOwner, "M21")
	end

	if v1.charmOwner and not v1.charmHit then
		bonus = bonus + M.value(v1.charmOwner, "J09")
	end

	return math.min(60, bonus) / 100
end

function M.basicRange(unit, unit2, damage, distance, a1)
	if not unit._awakening or not unit2 then
		return distance
	end

	local v1 = fn4(unit2)
	local v10 = 0

	if a1 then
		v10 = math.max(M.value(unit2, "W15"), M.value(unit2, "S06"))
	end

	if (v1.still or 0) >= 3 then
		v10 = math.max(v10, M.value(unit2, "A08"))
	end

	if M.value(unit2, "J05") > 0 and fn21(unit, unit2, 60) then
		v10 = math.max(v10, M.value(unit2, "J05"))
	end

	if v1.lastHitTarget == damage and (v1.sameHits or 0) >= 2 then
		v10 = math.max(v10, M.value(unit2, "D01"))
	end

	if M.value(unit2, "S09") > 0 then
		for i2, unit3 in ipairs(fn18(unit, unit2, 55, function(ally)
			return fn19(unit2, ally)
		end)) do
			if fn9(unit3) == damage then
				v10 = math.max(v10, M.value(unit2, "S09"))

				break
			end
		end
	end

	for i3, item2 in ipairs({
		"A13",
		"S05",
		"H08"
	}) do
		local v11 = fn16(unit, unit2, item2)

		if v11 and v11.target == damage then
			v10 = math.max(v10, v11.p)
		end
	end

	local v12 = fn16(unit, unit2, "A07")

	if v12 then
		distance = math.min(distance, math.max(55, (v1.originalRange or distance) - v12.p))
	end

	return distance + v10
end

function M.damageReduction(bf, unit, target, opts)
	opts = opts or {}

	if target == unit or opts.awakeningDamage or opts.selfDamage or opts.execution then
		return 1
	end

	local v1 = {}

	local function fn43(a1, a2)
		v1[a1] = math.max(v1[a1] or 0, a2 or M.value(unit, a1))
	end

	local dot = opts.dot or opts.burn or opts.poison or opts.bleed

	if not target and not dot then
		return 1
	end

	local v11 = opts.basicAttack == true
	local area_damage = opts.area_damage or opts.aoe or opts.areaDamage
	local v12 = fn4(unit)

	if not dot then
		if v11 then
			if fn13(unit) then
				fn43("W06")
			end

			if not fn(target) and fn21(bf, unit, 60) then
				fn43("M02")
			end

			if v12.summonOwner and isUnitAlive(v12.summonOwner) and fn19(v12.summonOwner, unit) and isUnitAlive(fn9(unit)) then
				fn43("M23", M.value(v12.summonOwner, "M23"))
			end

			local v13 = fn16(bf, unit, "M19")

			if v13 then
				fn43("M19", v13.p)
			end

			for i2, unit2 in ipairs(bf.allies or {}) do
				if isUnitAlive(unit2) and fn4(unit2).summonOwner == unit and fn6(unit2, unit) <= 50 then
					fn43("M24")

					break
				end
			end

			local awakeningAction = opts.awakeningAction or target._awakening and target._awakening.action

			if awakeningAction then
				fn43("W11", awakeningAction.W11 or 0)
				fn43("jesterWeak", math.max(awakeningAction.J02 or 0, awakeningAction.J11 or 0))
			end

			if fn(target) and fn9(unit) ~= target and fn9(fn9(unit)) == unit and fn22(bf, unit, 60) then
				fn43("D11")
			end
		elseif not dot then
			local awakeningCast = opts.awakeningCast or fn4(target).cast

			if awakeningCast and awakeningCast.M12 then
				fn43("M12", awakeningCast.M12)
			end
		end

		if fn22(bf, unit, 60) then
			fn43("H03")
		end

		if area_damage then
			if not fn18(bf, unit, 60)[1] then
				fn43("A12")
			end

			if isUnitAlive(fn9(unit)) and fn9(unit) ~= target then
				fn43("D10")
			end
		end

		for i3, item2 in ipairs({
			"W03",
			"W13",
			"D06",
			"M03"
		}) do
			local v14 = fn16(bf, unit, item2)

			if v14 and (not v14.target or v14.target == target) then
				fn43(item2, v14.p)

				if item2 == "W03" or item2 == "M03" then
					v12.tokens[item2] = nil

					if item2 == "M03" then
						fn15(bf, unit, item2, 5)
					end
				end
			end
		end

		for i4, unit3 in ipairs(bf.allies or {}) do
			if fn10(unit3) then
				if v11 and fn(target) and M.has(unit3, "S08") and fn22(bf, unit3, 60) == unit then
					fn43("S08", M.value(unit3, "S08"))
				end

				if M.has(unit3, "J15") and not v12.firstBasic and v12.moving and fn18(bf, unit3, 70, function(unit5)
					return fn2(unit5) ~= fn2(unit3) and not fn4(unit5).firstBasic and fn4(unit5).moving
				end)[1] == unit then
					fn43("J15", M.value(unit3, "J15"))
				end

				if area_damage and M.has(unit3, "H15") and fn4(unit3).moving and v12.moving and fn22(bf, unit3, 60) == unit then
					fn43("H15", M.value(unit3, "H15"))
				end

				if area_damage and M.has(unit3, "M17") then
					local action = opts.basicAttack and fn4(target).action or fn4(target).cast
					local v15 = action and action["M17:" .. tostring(unit3)]

					if not v15 then
						v15 = fn18(bf, unit3, 70, function(unit5)
							return (unit5.hp or 0) < (unit5.maxhp or 0)
						end, true)

						if action then
							action["M17:" .. tostring(unit3)] = v15
						end
					end

					if #v15 >= 2 and (v15[1] == unit or v15[2] == unit) and fn6(unit3, unit) <= 70 then
						fn43("M17", M.value(unit3, "M17"))
					end
				end
			end
		end

		if v11 and opts.projectile and opts.projectile.pierce and not opts.projectile.bossSpecial and not opts.projectile.battleSkillDamage then
			fn43("M05")
		end
	elseif opts.burn or opts.poison or opts.bleed or opts.dotKind == "burn" or opts.dotKind == "poison" or opts.dotKind == "bleed" then
		fn43("J07")

		for i5, unit4 in ipairs(bf.allies or {}) do
			if canCastSkill(unit4) and M.has(unit4, "M16") and fn18(bf, unit4, 70, function(unit5)
				return (unit5.hp or 0) < (unit5.maxhp or 0)
			end, true)[1] == unit then
				fn43("M16", M.value(unit4, "M16"))
			end
		end
	end

	local v16 = 1

	for k10, v10 in pairs(v1) do
		v16 = v16 * (1 - v10 / 100)
	end

	return math.max(0.6, v16)
end

function M.stun(a1, unit, a2)
	if not isUnitAlive(unit) or fn11(unit) or unit.stunImmune or unit.ccImmune or unit.controlImmune or unit.isFinalBoss or unit.finalBoss then
		return false
	end

	unit.stunT = math.max(unit.stunT or 0, a2)

	return true
end

function M.knock(a1, target, target2, a2)
	if not a2 or a2 <= 0 then
		return false
	end

	if not isUnitAlive(target2) or fn11(target2) or target2.knockbackImmune or target2.ccImmune or target2.controlImmune then
		return false
	end

	local v1 = (target2.x or 0) - (target.x or 0)
	local v10 = (target2.y or 0) - (target.y or 0)
	local v11 = math.max(0.001, math.sqrt(v1 * v1 + v10 * v10))

	target2._kb = {
		awakening = true,
		dur = 0.4,
		t = 0,
		vx = v1 / v11 * a2 * 20,
		vy = v10 / v11 * a2 * 10,
		dx = v1 / v11 * a2,
		dy = v10 / v11 * a2
	}

	return true
end

function M.knockStep(self, fx, a1)
	if not fx or not fx.awakening then
		return false
	end

	local elapsed = fx.t or 0
	local dur = math.min(fx.dur, elapsed + math.max(0, a1))
	local v1 = (math.exp(-6 * elapsed) - math.exp(-6 * dur)) / (1 - math.exp(-6 * fx.dur))

	self.x = (self.x or 0) + (fx.dx or 0) * v1
	self.y = (self.y or 0) + (fx.dy or 0) * v1
	fx.t = dur

	return true
end

function M.blockKnockback(unit, target, target2)
	if not target or not target2 or target2.side == target.side or not unit._awakening then
		return false
	end

	local v1 = fn4(target)

	if fn16(unit, target, "H02") then
		return true
	end

	if fn14(unit, target, "W08") and fn13(target) then
		fn15(unit, target, "W08", M.value(target, "W08"))

		return true
	end

	if fn14(unit, target, "S02") and not v1.moving and isUnitAlive(fn9(target)) then
		fn15(unit, target, "S02", M.value(target, "S02"))

		return true
	end

	if M.has(target, "H02") and not v1.h02Used and v1.moving and isUnitAlive(fn9(target)) then
		v1.h02Used = true

		fn17(unit, target, "H02", 1, M.value(target, "H02"))

		return true
	end

	return false
end

function M.onKnockback(bf, unit, unit2)
	if not bf._awakening then
		return
	end

	for i2, unit3 in ipairs(bf.allies or {}) do
		if isUnitAlive(unit3) and fn14(bf, unit3, "S05") and fn4(unit3).lastHitTarget == unit and fn5(bf) - (fn4(unit3).lastHitAt or -99) <= 3 and unit2 and unit2.side == "ally" then
			fn17(bf, unit3, "S05", M.value(unit3, "S05"), 3, unit)
			fn15(bf, unit3, "S05", 6)
		end
	end

	if unit2 and fn14(bf, unit, "H13") and fn4(unit).lastHitTarget == unit2 and fn5(bf) - (fn4(unit).lastHitAt or -99) <= 3 and fn6(unit, unit2) <= (unit2.distance or 35) + 20 and fn24(bf, unit2, "H13", 3) and M.knock(bf, unit, unit2, 15) then
		fn15(bf, unit, "H13", M.value(unit, "H13"))
		fn24(bf, unit2, "H13", 3, true)
	end
end

function M.statusDuration(bf, unit, a1, a2, target)
	if not bf or not bf._awakening or target and target.side == unit.side then
		return a2
	end

	local v1 = 0

	if a1 == "stun" or a1 == "silence" then
		v1 = M.value(unit, "M01")
	end

	if a1 == "slow" or a1 == "root" then
		v1 = M.value(unit, "H09")
	end

	for i2, unit2 in ipairs(bf.allies or {}) do
		if fn10(unit2) and fn2(unit2) ~= fn2(unit) then
			local v10 = a1 == "stun" and "J16" or (a1 == "slow" or a1 == "root") and "M04"

			if v10 and M.has(unit2, v10) and fn18(bf, unit2, 70, function(ally)
				return fn2(ally) ~= fn2(unit2)
			end)[1] == unit then
				v1 = math.max(v1, M.value(unit2, v10))
			end
		end
	end

	return a2 * (1 - v1 / 100)
end

function M.onDodge(unit, unit2, target, a1, opts)
	if not opts or not opts.basicAttack or opts.awakeningDamage then
		return
	end

	if M.has(unit2, "D08") then
		fn17(unit, unit2, "D08", M.value(unit2, "D08"), 4, target)
	end

	if opts.projectile and fn14(unit, unit2, "A06") then
		M.extra(unit, unit2, target, a1 * M.value(unit2, "A06") / 100)
		fn15(unit, unit2, "A06", 5)
	end
end

function M.ignoreDodge(a1, unit, a2, opts)
	local awakeningAction = opts and opts.awakeningAction or unit and fn4(unit).action

	return opts and opts.basicAttack and awakeningAction and awakeningAction.target == a2 and awakeningAction.D08
end

function M.beforeDamage(target, unit, damage, a1, opts)
	if not target._awakening or not unit or not opts or opts.awakeningDamage or opts.indirect or opts.itemDamage or opts.imprintDamage or opts.crossfireAttack then
		return a1
	end

	if opts.basicAttack then
		local awakeningAction = opts.awakeningAction or fn4(unit).action

		M.basicRelease(target, unit)

		if awakeningAction and awakeningAction.target == damage then
			awakeningAction.bonusResolved = awakeningAction.bonusResolved or M.basicBonus(target, unit, damage, awakeningAction)

			return a1 * (1 + awakeningAction.bonusResolved)
		end
	elseif opts.battleSkillDamage or opts.skillDamage or opts.skillAttack then
		if opts.dot or opts.burn or opts.bleed or opts.poison then
			return a1
		end

		local awakeningCast = opts.awakeningCast or fn4(unit).cast
		local total = 0

		if awakeningCast then
			if not awakeningCast.target then
				awakeningCast.target = damage
			end

			if awakeningCast.target == damage then
				total = total + M.value(unit, "M08")
			end

			if awakeningCast.target and awakeningCast.target ~= damage then
				total = total + M.value(unit, "A14")
			end

			if awakeningCast.persistent then
				total = total + M.value(unit, "M09")
			end
		end

		if opts.cycloneFinal then
			total = total + M.value(unit, "S15")
		end

		return a1 * (1 + total / 100)
	end

	return a1
end

function M.splitDamage(self, target, damage, a1, opts)
	local action = opts and (opts.awakeningAction or target and fn4(target).action)

	if not opts or not opts.basicAttack or not action or not action.paired or action.target ~= damage or action.split then
		return a1
	end

	action.split = true

	local v1 = a1 / 2
	local distance = target.distance or 35

	M.schedule(self, 0.15, function()
		if isUnitAlive(target) and isUnitAlive(damage) and fn7(target, damage) and fn6(target, damage) <= M.basicRange(self, target, damage, distance, true) then
			self._awakeningDamage(damage, v1, target, nil, {
				awakeningDamage = true,
				resolvedDamage = true,
				noProcs = true,
				indirect = true
			})
		end
	end)

	return v1
end

function M.afterDamage(bf, unit, unit2, a1, opts)
	if not bf._awakening or not unit or a1 <= 0 or not opts or opts.awakeningDamage or opts.indirect or opts.itemDamage or opts.imprintDamage or opts.crossfireAttack then
		return
	end

	local v1 = fn4(unit)

	fn4(unit2).lastHurtSource = unit

	if opts.projectile then
		opts.projectile._awakeningHit = true
	end

	if opts.basicAttack then
		local awakeningAction = opts.awakeningAction or v1.action

		if not awakeningAction or awakeningAction.hits[unit2] then
			return
		end

		awakeningAction.hits[unit2] = true

		if awakeningAction.target ~= unit2 then
			if M.identity(unit) == "W08" then
				M.multiHit(bf, unit, awakeningAction)
			end

			return
		end

		if awakeningAction.w17 then
			fn15(bf, unit, "W17", 4)
		end

		if awakeningAction.d15 then
			fn24(bf, unit2, "D15", 6, true)
		end

		if awakeningAction.retargetId == "D09" then
			fn15(bf, unit, "D09", 8)
		end

		v1.h01 = false
		v1.charmHit = true
		v1.sameHits = v1.lastHitTarget == unit2 and (v1.sameHits or 0) + 1 or 1
		v1.lastHitTarget = unit2
		v1.lastHitAt = fn5(bf)

		for i2, item2 in ipairs({
			"S05",
			"H08",
			"A13"
		}) do
			v1.tokens[item2] = nil
		end

		for i3, item3 in ipairs({
			"S13",
			"J03"
		}) do
			local v10 = fn16(bf, unit, item3)

			if v10 then
				M.extra(bf, unit, unit2, (unit.dmg or 0) * v10.p / 100)

				v1.tokens[item3] = nil
			end
		end

		if fn14(bf, unit, "W03") then
			local unit4 = fn22(bf, unit, 60)

			if unit4 then
				fn17(bf, unit4, "W03", M.value(unit, "W03"), 2)
				fn15(bf, unit, "W03", 4)
			end
		end

		if fn14(bf, unit, "W11") then
			fn17(bf, unit2, "W11", M.value(unit, "W11"), 3)
			fn15(bf, unit, "W11", 6)
		end

		if fn14(bf, unit, "J02") then
			fn17(bf, unit2, "J02", M.value(unit, "J02"), 3)
			fn15(bf, unit, "J02", 5)
		end

		if fn14(bf, unit, "M12") and fn24(bf, unit2, "M12", 6) then
			fn17(bf, unit2, "M12", M.value(unit, "M12"), 3)
			fn15(bf, unit, "M12", 6)
			fn24(bf, unit2, "M12", 6, true)
		end

		if fn14(bf, unit, "A02") and fn6(unit, unit2) <= 60 and fn24(bf, unit2, "A02", 4) and M.knock(bf, unit, unit2, 15) then
			fn15(bf, unit, "A02", M.value(unit, "A02"))
			fn24(bf, unit2, "A02", 4, true)
		end

		if fn14(bf, unit, "A07") and not fn(unit2) and not fn11(unit2) then
			fn17(bf, unit2, "A07", M.value(unit, "A07"), 2)
			fn15(bf, unit, "A07", 6)
		end

		if M.has(unit, "J12") and fn10(fn9(unit2)) and fn9(unit2) ~= unit and fn24(bf, unit2, "J12", 8) and M.stun(bf, unit2, M.value(unit, "J12")) then
			fn24(bf, unit2, "J12", 8, true)
		end

		if fn14(bf, unit, "H05") and (v1.travel or 0) >= 30 then
			for i4, target in ipairs(fn23(bf, unit2, 35)) do
				if target ~= unit2 and fn7(unit, target) then
					M.extra(bf, unit, target, (unit.dmg or 0) * M.value(unit, "H05") / 100)

					v1.travel = 0

					fn15(bf, unit, "H05", 7)

					break
				end
			end
		end

		if fn10(unit) then
			for i5, unit3 in ipairs(bf.allies or {}) do
				if unit3 ~= unit and fn10(unit3) then
					if fn9(unit2) == unit3 and fn14(bf, unit3, "M03") and not fn16(bf, unit3, "M03") then
						fn17(bf, unit3, "M03", M.value(unit3, "M03"), 3, unit2)
					end

					if fn2(unit3) ~= fn2(unit) and fn9(unit3) == unit2 and fn14(bf, unit3, "M10") and not fn16(bf, unit3, "M10") then
						fn17(bf, unit3, "M10", M.value(unit3, "M10"), 4, unit2)
					end

					if fn2(unit3) ~= fn2(unit) and fn6(unit3, unit) <= 70 and fn7(unit3, unit) and fn14(bf, unit3, "J04") and canCastSkill(unit3) and isUnitAlive(unit2) and fn6(unit3, unit2) <= (unit3.distance or 120) then
						fn15(bf, unit3, "J04", 8)
						M.card(bf, unit3, unit2, (unit3.dmg or 0) * M.value(unit3, "J04") / 100)
					end
				end
			end
		end

		if M.identity(unit) == "W08" then
			M.multiHit(bf, unit, awakeningAction)
		end
	elseif (opts.battleSkillDamage or opts.skillDamage or opts.skillAttack) and not opts.dot and not opts.burn and not opts.bleed and not opts.poison then
		local awakeningCast = opts.awakeningCast or v1.cast

		if not awakeningCast then
			return
		end

		awakeningCast.hits[unit2] = true
		awakeningCast.success = true

		if M.has(unit, "A13") then
			fn17(bf, unit, "A13", M.value(unit, "A13"), 3, unit2)
		end

		if fn14(bf, unit, "A11") and not fn(unit2) and not fn11(unit2) and not awakeningCast.intercept then
			awakeningCast.a11Hits = awakeningCast.a11Hits or {}
			awakeningCast.a11Hits[unit2] = true

			if not awakeningCast.a11Queued then
				awakeningCast.a11Queued = true

				M.schedule(bf, 0, function()
					local a11Pending = v1.a11Pending and fn16(bf, v1.a11Pending, "A11")

					if a11Pending and a11Pending.target == unit or not fn14(bf, unit, "A11") then
						return
					end

					local unit6

					for i6, unit5 in ipairs(fn23(bf, unit, math.huge)) do
						if awakeningCast.a11Hits[unit5] and not fn16(bf, unit5, "A11") and fn24(bf, unit5, "A11", 6) then
							unit6 = unit5

							break
						end
					end

					if unit6 then
						fn17(bf, unit6, "A11", M.value(unit, "A11"), 3, unit)

						v1.a11Pending = unit6
						awakeningCast.intercept = true
					end
				end)
			end
		end

		if fn14(bf, unit, "A15") and opts.explosion then
			awakeningCast.radius = opts.explosionRadius or 30
			awakeningCast.explosion = {
				x = opts.impactX or unit2.x,
				y = opts.impactY or unit2.y,
				lane = unit2.lane
			}
			awakeningCast.lastExplosion = fn5(bf)

			if not awakeningCast.explosionScheduled then
				awakeningCast.explosionScheduled = true

				M.schedule(bf, 0.4, function()
					M.explodeAgain(bf, unit, awakeningCast)
				end)
			end
		end

		if opts.finalPulse and fn14(bf, unit, "M11") and not awakeningCast.finalPulse then
			awakeningCast.finalHits = awakeningCast.finalHits or {}
			awakeningCast.finalHits[unit2] = true

			if not awakeningCast.finalQueued then
				awakeningCast.finalQueued = true

				M.schedule(bf, 0, function()
					if not fn14(bf, unit, "M11") then
						return
					end

					local target2

					for i6, item4 in ipairs(fn23(bf, unit, math.huge)) do
						if awakeningCast.finalHits[item4] then
							target2 = item4

							break
						end
					end

					if target2 then
						awakeningCast.finalPulse = true

						fn15(bf, unit, "M11", 8)
						M.extra(bf, unit, target2, (unit.dmg or 0) * M.value(unit, "M11") / 100)
					end
				end)
			end
		end

		M.multiHit(bf, unit, awakeningCast)
	end
end

function M.multiHit(unit, unit2, awakeningAction)
	if not fn14(unit, unit2, "W14") or awakeningAction.interrupted then
		return
	end

	local list = {}

	for idx in pairs(awakeningAction.hits) do
		list[#list + 1] = idx
	end

	if #list < 2 then
		return
	end

	table.sort(list, function(a, b)
		return fn6(unit2, a) < fn6(unit2, b)
	end)

	for i2, unit3 in ipairs(list) do
		local action = fn4(unit3).action

		if isUnitAlive(unit3) and not fn11(unit3) and not fn12(unit3) and not unit3.ccImmune and not unit3.controlImmune and action and not action.released and fn24(unit, unit3, "W14", 6) then
			unit3.shotPending = false
			unit3.pendingTarget = nil
			unit3._meleeHitDone = true
			unit3._attackHitDone = true
			unit3.coolTicks = unit3.atkTicks or 60

			if unit3.anim then
				unit3.anim.name = "idle"
				unit3.anim.t = 0
				unit3.anim.frame = 1
			end

			for k10, v10 in pairs(unit3) do
				if type(k10) == "string" and k10:sub(1, 8) == "_pending" and k10:sub(-3) == "Hit" and type(v10) == "table" and v10.awakeningAction == action then
					unit3[k10] = nil
				end
			end

			action.released = true
			awakeningAction.interrupted = true

			fn24(unit, unit3, "W14", 6, true)
			fn15(unit, unit2, "W14", M.value(unit2, "W14"))

			break
		end
	end
end

function M.explodeAgain(bf, unit, fx)
	local v1 = 0.4 - (fn5(bf) - (fx.lastExplosion or 0))

	if v1 > 0 then
		M.schedule(bf, v1, function()
			M.explodeAgain(bf, unit, fx)
		end)

		return
	end

	if not fn14(bf, unit, "A15") or not fx.explosion then
		return
	end

	fn15(bf, unit, "A15", 8)

	if M.isV7(unit, bf) and fx.explosionAsset then
		bf.projectiles = bf.projectiles or {}
		bf.projectiles[#bf.projectiles + 1] = {
			animFrames = 6,
			vx = 0,
			awakeningDamage = true,
			visualOnly = true,
			life = 0.5,
			kind = "projectile",
			animT = 0.1,
			rot = 0,
			alive = true,
			vy = 0,
			side = "ally",
			frame = 2,
			asset = fx.explosionAsset,
			owner = unit,
			x = fx.explosion.x,
			y = fx.explosion.y,
			scale = fx.explosionScale or 1,
			hitTargets = {}
		}
	end

	local v10 = fn23(bf, fx.explosion, math.min(30, fx.radius or 30))

	for i2 = 1, math.min(2, #v10) do
		M.extra(bf, unit, v10[i2], (unit.dmg or 0) * M.value(unit, "A15") / 100)
	end
end

function M.onHurt(unit, unit2, unit3, a1, opts)
	if not unit._awakening or not unit3 or unit3 == unit2 or a1 <= 0 then
		return
	end

	opts = opts or {}

	if opts.dot or opts.burn or opts.poison or opts.bleed or opts.selfDamage or opts.awakeningDamage or opts.indirect then
		return
	end

	local v1 = fn4(unit2)

	v1.h01 = false
	v1.lastHurtSource = unit3

	if fn14(unit, unit2, "W02") then
		fn17(unit, unit2, "W02", M.value(unit2, "W02"), 4)
		fn15(unit, unit2, "W02", 4)
	end

	if fn14(unit, unit2, "D06") and a1 >= (v1.startHP or unit2.maxhp or 1) * 0.1 then
		fn17(unit, unit2, "D06", M.value(unit2, "D06"), 2)
		fn15(unit, unit2, "D06", 6)
	end

	if opts.basicAttack then
		if fn14(unit, unit2, "J01") and isUnitAlive(unit3) and not fn11(unit3) and not unit3.aspdImmune then
			fn17(unit, unit3, "J01", M.value(unit2, "J01"), 2)
			fn15(unit, unit2, "J01", 6)
		end

		local awakeningAction = opts.awakeningAction or fn4(unit3).action

		if awakeningAction and awakeningAction.entry and not fn4(unit3).s04Used and M.has(unit2, "S04") and M.stun(unit, unit3, M.value(unit2, "S04")) then
			fn4(unit3).s04Used = true
		end
	end

	if fn10(unit2) then
		for i2, unit4 in ipairs(fn18(unit, unit2, 60)) do
			if fn14(unit, unit4, "W18") then
				fn17(unit, unit4, "W18", M.value(unit4, "W18"), 4)
				fn15(unit, unit4, "W18", 5)
			end
		end
	end

	local summonOwner = v1.summonOwner

	if isUnitAlive(summonOwner) and M.has(summonOwner, "M22") and not fn4(summonOwner).m22Used then
		fn4(summonOwner).m22Used = true

		M.shield(unit, summonOwner, "M22", (summonOwner.dmg or 0) * M.value(summonOwner, "M22") / 100, 3, summonOwner)
	end
end

function M.projectileContact(unit, opts)
	if opts and M.has(unit, "M05") and opts.basicAttack and opts.projectile and opts.projectile.pierce and not opts.projectile.bossSpecial and not opts.projectile.battleSkillDamage then
		if type(opts.projectile.pierce) == "table" then
			opts.projectile.pierce.additionalHits = 0
		end

		if not M.isV7(unit, unit._awakeningBattle) then
			opts.projectile.alive = false
		else
			M.deflect(unit._awakeningBattle, opts.projectile, unit)
		end

		opts.projectile._awakeningStopPierce = true
	end
end

function M.nativeBlock(unit, unit2)
	if not unit or not unit._awakening then
		return
	end

	local cast = fn4(unit2).cast

	if cast and not cast.s13 and M.has(unit2, "S13") then
		cast.s13 = true

		fn17(unit, unit2, "S13", M.value(unit2, "S13"), 4)
	end
end

local function fn25(opts)
	return opts and opts.alive ~= false and opts.basicAttack and not opts.visualOnly and not opts._spearCycloneDeflect and not opts.battleSkillDamage and not opts.awakeningDamage and not opts.anchoredLaser and opts.kind ~= "laser" and not opts.bossSpecial and not opts.hit
end

function M.intercept(bf, unit, a1)
	if not bf._awakening or not canCastSkill(unit) then
		return
	end

	local list = {}

	for i2, opts in ipairs(bf.projectiles or {}) do
		if opts.side == "enemy" and fn25(opts) then
			local targetOnly = opts.targetOnly or opts.target or opts._awakeningTarget
			local v1
			local cooldown
			local v10

			if a1 and fn6(unit, opts) <= 45 then
				if fn14(bf, unit, "W01") and (targetOnly == unit or fn10(targetOnly) and not fn19(unit, targetOnly)) then
					v1 = "W01"
					cooldown = M.value(unit, v1)
				end

				if fn14(bf, unit, "J06") and targetOnly == unit then
					v1 = "J06"
					cooldown = M.value(unit, v1)
				end
			end

			if fn14(bf, unit, "S10") and fn10(targetOnly) and targetOnly ~= unit and fn(targetOnly) and fn7(unit, targetOnly) and fn6(unit, targetOnly) <= 55 and fn6(unit, opts) <= 45 then
				v1 = "S10"
				cooldown = M.value(unit, v1)
			end

			if fn14(bf, unit, "D12") and targetOnly == unit and fn9(fn9(unit)) == unit and opts.owner ~= fn9(unit) and fn6(unit, opts) <= 45 then
				v1 = "D12"
				cooldown = M.value(unit, v1)
			end

			if M.has(unit, "M18") and fn10(targetOnly) and targetOnly ~= unit and fn7(unit, targetOnly) and fn6(unit, targetOnly) <= 70 and (targetOnly.hp or 0) <= 0.5 * (targetOnly.maxhp or 1) and fn6(targetOnly, opts) <= 35 and fn24(bf, targetOnly, "M18", M.value(unit, "M18")) then
				v1 = "M18"
				cooldown = M.value(unit, v1)
				v10 = targetOnly
			end

			if v1 then
				list[#list + 1] = {
					p = opts,
					id = v1,
					cd = cooldown,
					beneficiary = v10,
					eta = fn6(opts, targetOnly or unit) / math.max(1, math.sqrt((opts.vx or 0)^2 + (opts.vy or 0)^2))
				}
			end
		end
	end

	table.sort(list, function(a, b)
		if a.id == "M18" and b.id == "M18" then
			local v11 = a.beneficiary.hp / a.beneficiary.maxhp
			local v12 = b.beneficiary.hp / b.beneficiary.maxhp

			if v11 ~= v12 then
				return v11 < v12
			end
		end

		return a.eta < b.eta
	end)

	for i3, item2 in ipairs(list) do
		if item2.p.alive ~= false and (item2.beneficiary and fn24(bf, item2.beneficiary, item2.id, item2.cd) or not item2.beneficiary and fn14(bf, unit, item2.id)) then
			item2.p.alive = false
			item2.p._awakeningRemoved = true

			if not item2.beneficiary then
				fn15(bf, unit, item2.id, item2.cd)
			else
				fn24(bf, item2.beneficiary, item2.id, item2.cd, true)
			end
		end
	end
end

function M.projectile(unit, opts, a1)
	if not unit._awakening or not opts or opts._awakeningInitialized then
		return
	end

	opts._awakeningInitialized = true
	opts._awakeningTarget = a1 or opts.targetOnly or opts.target or fn9(opts.owner)

	if opts.basicAttack and opts.owner then
		opts.awakeningAction = opts.awakeningAction or fn4(opts.owner).action

		M.basicRelease(unit, opts.owner)

		if opts.side ~= "enemy" and not opts.anchoredLaser and not opts.battleSkillDamage then
			local v1 = 1 + M.value(opts.owner, "A03") / 100

			opts._awakeningSpeed = v1

			if opts.flightDur then
				opts.flightDur = opts.flightDur / v1
			end

			opts.vx = (opts.vx or 0) * v1
			opts.vy = (opts.vy or 0) * v1

			if opts.speedFinal then
				opts.speedFinal = opts.speedFinal * v1
			end

			if opts.speedStart then
				opts.speedStart = opts.speedStart * v1
			end

			if not opts.maxTravel then
				opts.maxTravel = math.sqrt((opts.vx or 0)^2 + (opts.vy or 0)^2) / v1 * (opts.life or 2.5)
			end

			opts.startX = opts.startX or opts.x
			opts.startY = opts.startY or opts.y
		end

		local v10 = fn16(unit, opts.owner, "A11")

		if opts.side == "enemy" and fn25(opts) and v10 and fn14(unit, v10.target, "A11") and fn24(unit, opts.owner, "A11", 6) then
			opts.alive = false
			fn4(opts.owner).tokens.A11 = nil

			fn15(unit, v10.target, "A11", v10.p)
			fn24(unit, opts.owner, "A11", 6, true)
		end
	end

	opts.awakeningCast = opts.awakeningCast or opts.owner and fn4(opts.owner).cast

	if opts.awakeningCast and (opts.tricksterCharmProjectile or opts.ferretCourier) then
		opts.awakeningCast.pending = (opts.awakeningCast.pending or 0) + 1
	end
end

function M.projectileLost(unit, opts)
	if not opts or opts._awakeningLost or opts._awakeningRemoved or opts.awakeningDamage or not opts.owner then
		return
	end

	opts._awakeningLost = true

	if opts.awakeningCast and (opts.tricksterCharmProjectile or opts.ferretCourier) then
		local awakeningCast = opts.awakeningCast

		awakeningCast.pending = math.max(0, (awakeningCast.pending or 1) - 1)

		if awakeningCast.pending == 0 and not awakeningCast.success then
			M.failedSkill(unit, opts.owner, awakeningCast)
		end

		return
	end

	if not opts.basicAttack then
		return
	end

	if opts._awakeningHit or next(opts.hitTargets or {}) or isUnitAlive(opts._awakeningTarget) then
		return
	end

	if fn14(unit, opts.owner, "M07") then
		fn17(unit, opts.owner, "M07", M.value(opts.owner, "M07"), 4)
		fn15(unit, opts.owner, "M07", 6)
	end

	if fn14(unit, opts.owner, "J03") then
		fn17(unit, opts.owner, "J03", M.value(opts.owner, "J03"), 4)
		fn15(unit, opts.owner, "J03", 6)
	end
end

function M.card(bf, unit, unit2, damage)
	bf.projectiles = bf.projectiles or {}

	local v1 = {
		vy = 0,
		frame = 1,
		rot = 0,
		visualOnly = true,
		life = 2.5,
		kind = "arrow",
		animT = 0,
		scale = 1,
		awakeningDamage = true,
		alive = true,
		awakeningCard = true,
		vx = 0,
		side = "ally",
		hitTargets = {},
		asset = __slotGetJesterProjectileAsset and __slotGetJesterProjectileAsset(unit, false) or "JesterCard",
		owner = unit,
		x = unit.x,
		y = unit.y,
		_awakeningTarget = unit2,
		dmg = damage
	}

	bf.projectiles[#bf.projectiles + 1] = v1

	return v1
end

function M.updateCard(bf, unit, dt)
	local awakeningTarget = unit._awakeningTarget

	if not isUnitAlive(awakeningTarget) then
		unit.alive = false

		return
	end

	local v1 = (awakeningTarget.x or 0) - unit.x
	local v10 = (awakeningTarget.y or 0) - unit.y
	local dist = math.sqrt(v1 * v1 + v10 * v10)
	local v11 = 240 * dt

	if not (dist <= v11 + 5) then
		unit.x = unit.x + v1 / dist * v11
		unit.y = unit.y + v10 / dist * v11
	else
		if not unit.awakeningWeakness then
			M.extra(bf, unit.owner, awakeningTarget, unit.dmg)
		else
			fn17(bf, awakeningTarget, "J11", unit.awakeningWeakness, 3)
		end

		unit.alive = false
	end
end

function M.speed(bf, unit, a1)
	if not bf._awakening then
		return 1
	end

	local v1 = fn4(unit)
	local v10 = 0

	if v1.h01 and not v1.firstHit then
		v10 = M.value(unit, "H01")
	end

	local v11 = fn16(bf, unit, "H06")

	if v11 then
		v10 = math.max(v10, v11.p)
	end

	local v12 = fn16(bf, unit, "M20")

	if v12 and not v1.firstBasic then
		v10 = math.max(v10, v12.p)
	end

	for i2, unit2 in ipairs(bf.allies or {}) do
		if fn10(unit2) and fn4(unit2).moving and v1.moving and M.has(unit2, "H10") and fn22(bf, unit2, 60) == unit then
			v10 = math.max(v10, M.value(unit2, "H10"))
		end
	end

	local v13 = fn16(bf, unit, "J10")
	local v14 = a1 or require("src.game.combat").slow_effects.movementMultiplier(unit)

	return (1 + v10 / 100) * math.min(v14, 1 - (v13 and v13.p or 0) / 100) / math.max(0.001, v14)
end

function M.attackPeriod(bf, target, a1)
	return a1
end

function M.attackSpeedMultiplier(unit, unit2, a1)
	local awakening = unit._awakening and fn16(unit, unit2, "J01")

	return math.min(a1 or 1, 1 - (awakening and awakening.p or 0) / 100)
end

function M.onDeath(unit, target)
	if not unit._awakening or fn4(target).deathRecorded then
		return
	end

	local v1 = fn4(target)

	v1.deathRecorded = true

	if v1.summonOwner and (target.hp or 0) <= 0 and M.has(v1.summonOwner, "M19") and not target._summonExpired then
		fn4(v1.summonOwner).summonDeath = {
			x = target.x,
			y = target.y,
			lane = target.lane
		}
	end
end

function M.update(bf, dt)
	if not bf._awakening or bf.mode ~= "battle" or (bf.timeStopT or 0) > 0 or bf._judgementIntroLockActive then
		return
	end

	bf._awakening.time = fn5(bf) + dt

	local queue = bf._awakening.queue

	for i2 = #queue, 1, -1 do
		if queue[i2].at <= fn5(bf) then
			table.remove(queue, i2).run()
		end
	end

	for i3, item2 in ipairs({
		bf.allies or {},
		bf.enemies or {}
	}) do
		for i4, unit in ipairs(item2) do
			local v1 = fn4(unit)

			unit._awakeningBattle = bf
			unit._awakeningSerial = unit._awakeningSerial or i4
			v1.originalRange = v1.originalRange or unit.distance

			if not isUnitAlive(unit) then
				M.onDeath(bf, unit)
			else
				if unit.side == "enemy" then
					require("src.game.combat").retaliation_sigil.observeEnemy(bf, unit)
				end

				if unit.side == "enemy" then
					M.filterKnockback(bf, unit)
				end

				local v10 = v1.x and math.sqrt(((unit.x or 0) - v1.x)^2 + ((unit.y or 0) - v1.y)^2) or 0

				if v1.knockOrigin and fn6(unit, v1.knockOrigin) > 0.01 then
					M.onKnockback(bf, unit, v1.knockOrigin.source)

					v1.knockOrigin = nil
				end

				local v11 = v10 > 0.01 and not unit._kb and not unit._posLerp and canCastSkill(unit) and not unit._jump and not unit.lift

				v1.moving = v11 and isUnitAlive(fn9(unit)) and fn6(unit, fn9(unit)) <= fn6({
					x = v1.x,
					y = v1.y
				}, fn9(unit)) + 0.001
				v1.still = (v1.still or 0) + (canCastSkill(unit) and dt or 0)
				v1.stillTravel = (v1.stillTravel or 0) + v10

				if v1.stillTravel >= 3 then
					v1.still = 0
					v1.stillTravel = 0
				end

				v1.movement = v1.movement or {}

				if v1.moving then
					v1.movement[#v1.movement + 1] = {
						at = fn5(bf),
						n = v10
					}
					v1.approached = true
				end

				v1.travel = 0

				for i5 = #v1.movement, 1, -1 do
					local movement = v1.movement[i5]

					if fn5(bf) - movement.at > 2 then
						table.remove(v1.movement, i5)
					else
						v1.travel = v1.travel + movement.n
					end
				end

				if unit.side == "enemy" and v11 then
					v1.crossings = v1.crossings or {}

					for i6, unit2 in ipairs(bf.allies or {}) do
						if v1.x and v1.x >= (unit2.x or 0) and (unit.x or 0) < (unit2.x or 0) and fn7(unit, unit2) then
							v1.crossings[unit2] = fn5(bf)
						end
					end
				end

				v1.x = unit.x
				v1.y = unit.y

				if M.has(unit, "W10") and not v1.w10 and (unit.hp or 0) <= 0.35 * (unit.maxhp or 1) and (not M.isV7(unit, bf) or canCastSkill(unit)) then
					local unit4 = fn18(bf, unit, M.isV7(unit, bf) and 40 or 70, nil, true)[1]

					if unit4 and (M.shield(bf, unit4, "W10", (unit.dmg or 0) * M.value(unit, "W10") / 100, 3, unit) > 0 or not M.isV7(unit, bf)) then
						v1.w10 = true
					end
				end

				local unit5 = fn9(unit)

				if v1.previousLiveTarget and not isUnitAlive(v1.previousLiveTarget) and unit5 ~= v1.previousLiveTarget and isUnitAlive(unit5) then
					fn17(bf, unit, "H06", M.value(unit, "H06"), 3, unit5)
				end

				if isUnitAlive(unit5) then
					if not M.isV7(unit, bf) and v1.distanceTarget == unit5 and v1.targetPoint and fn6(unit, unit5) > fn6(unit, v1.targetPoint) + 0.1 and not unit5._posLerp and fn14(bf, unit, "H08") then
						fn17(bf, unit, "H08", M.value(unit, "H08"), 3, unit5)
						fn15(bf, unit, "H08", 5)
					end

					v1.previousLiveTarget = unit5
					v1.distanceTarget = unit5
					v1.targetPoint = {
						x = unit5.x,
						y = unit5.y
					}
				end

				if not M.isV7(unit, bf) then
					for i7, item3 in ipairs({
						"H08",
						"S05",
						"A13"
					}) do
						local v12 = fn16(bf, unit, item3)

						if v12 and (v12.target ~= unit5 or not isUnitAlive(unit5)) then
							v1.tokens[item3] = nil
						end
					end
				end

				for i8, item4 in ipairs({
					"_pendingArcaneCore",
					"_pendingArcaneOrb",
					"_pendingTwinBolt",
					"_pendingTripleShot",
					"_pendingPrecisionShot",
					"_pendingHeadshot"
				}) do
					M.trackSkill(bf, unit, unit[item4])
				end

				if unit.skill then
					M.trackSkill(bf, unit, unit.skill.kegCast)
					M.trackSkill(bf, unit, unit.skill.flameCast)
				end

				for i9, item5 in ipairs({
					"_pendingWarriorHit",
					"_pendingDuelistHit",
					"_pendingSpearHit",
					"_pendingCavalryHit",
					"_pendingMagnusHit"
				}) do
					M.retarget(bf, unit, unit[item5])
				end

				if unit.shotPending then
					local v13 = {
						target = unit.pendingTarget
					}

					M.retarget(bf, unit, v13)
				end

				local v14 = M.ownShield(unit) or unit._ironwallChallengeBlocking or (unit.guardianChallengeDR or 0) > 0 or unit.skill and (unit.skill.kind == "ShieldWall" or unit.skill.kind == "CounterStance" or unit.skill.kind == "HolyBarrier") and fn12(unit)

				if v1.defending and not v14 and M.has(unit, "W13") then
					fn17(bf, unit, "W13", M.value(unit, "W13"), 2)
				end

				v1.defending = v14

				local v15 = (unit.silenceT or 0) > 0 or (unit.freezeT or 0) > 0 or (unit._frostSpikeFreezeT or 0) > 0 or (unit._condemningSealT or 0) > 0

				if v1.cc and not v15 then
					if not M.isV7(unit, bf) then
						fn17(bf, unit, "released", 1, 2)
					else
						M.sealReleased(bf, unit)
					end
				end

				v1.cc = v15

				if not fn12(unit) and v1.wasCasting and v1.cast then
					v1.cast.finished = true
				end

				v1.wasCasting = fn12(unit)

				if v1.cast and not fn12(unit) and (v1.cast.pending or 0) == 0 and not v1.cast.success then
					M.failedSkill(bf, unit, v1.cast)
				end

				M.intercept(bf, unit, false)
			end
		end
	end

	for i10, unit3 in ipairs(bf.projectiles or {}) do
		if unit3.awakeningCard then
			M.updateCard(bf, unit3, dt)
		elseif unit3.alive ~= false then
			M.projectile(bf, unit3)
		end
	end
end

function M.incomingOptions(unit, target, opts)
	opts = opts or {}

	if not unit._awakening or not target then
		return opts
	end

	if target.side == "enemy" then
		require("src.game.combat").retaliation_sigil.observeEnemy(unit, target)
	end

	local projectile = opts.projectile

	if projectile and (projectile.splashRadius or projectile.explosionRadius or projectile.eyeWarlockDarkOrb or projectile.asset == "ArcaneOrb") then
		opts.area_damage = true
	end

	if opts.damageOverTime or opts.directDamage == false then
		opts.dot = true
	end

	if (target.side == "enemy" or not M.isV8Family(target, unit)) and not opts.dot and not opts.burn and not opts.poison and not opts.bleed and not opts.reflected and opts.basicAttack == nil and not opts.skillBig and not opts.skillDamage and not opts.battleSkillDamage and not opts.skillAttack then
		opts.basicAttack = true
	end

	if opts.basicAttack then
		M.basicRelease(unit, target)
	end

	opts.awakeningAction = opts.awakeningAction or projectile and projectile.awakeningAction or fn4(target).action
	opts.awakeningCast = opts.awakeningCast or projectile and projectile.awakeningCast or fn4(target).cast

	return opts
end

function M.statusApplied(unit, unit2, a1)
	unit2 = unit2 or unit and unit._awakeningBattle

	if not unit2 or not unit2._awakening or not unit or not a1 then
		return
	end

	local v1 = ({
		galeBowSlow = "slow",
		shackleArrowSlow = "slow",
		heavyKickSlow = "slow",
		chill = "slow",
		stunT = "stun",
		silenceT = "silence",
		rootT = "root",
		bindingT = "root",
		observerSlow = "slow"
	})[a1]

	if not v1 then
		return
	end

	local v10 = unit[a1]

	if type(v10) == "number" then
		unit[a1] = M.statusDuration(unit2, unit, v1, v10)
	elseif type(v10) == "table" and v10.dur then
		v10.dur = M.statusDuration(unit2, unit, v1, v10.dur)
	end
end

function M.summon(bf, unit, unit2)
	if not bf._awakening or not unit or not unit2.isSummon or unit2.master ~= unit then
		return
	end

	local v1 = M.identity(unit)

	if v1 ~= "M04" and v1 ~= "M06" then
		return
	end

	local v10 = fn4(unit2)

	v10.summonOwner = unit
	v10.lastBasic = fn5(bf)
	unit2._awakeningBattle = bf
	v10.budgetKey = tostring(unit.uuid or unit.rosterIndex) .. ":summon:1"

	if M.isV7(unit, bf) then
		v10.startHP = unit2.maxhp or unit2.hp or 1

		M.budget(bf, unit2)
	end

	local summonDeath = fn4(unit).summonDeath

	if summonDeath then
		if M.has(unit, "M19") then
			local area = bf.area or {}
			local v11 = area.x or -math.huge
			local v12 = v11 + (area.w or math.huge)
			local groundTopY = bf.groundTopY or -math.huge
			local groundBotY = bf.groundBotY or math.huge
			local v13 = fn7(unit, summonDeath) and v11 <= summonDeath.x and v12 >= summonDeath.x and groundTopY <= summonDeath.y and groundBotY >= summonDeath.y

			for i2, unit3 in ipairs(bf.enemies or {}) do
				if isUnitAlive(unit3) and unit3.isCrystalGuardWall and ((unit3.x or 0) - unit2.x) * ((unit3.x or 0) - summonDeath.x) < 0 then
					v13 = false
				end
			end

			if v13 then
				unit2.x = summonDeath.x
				unit2.y = summonDeath.y
			end

			fn17(bf, unit2, "M19", M.value(unit, "M19"), 3)
		end

		fn4(unit).summonDeath = nil
	end

	if M.has(unit, "M20") then
		fn17(bf, unit2, "M20", M.value(unit, "M20"), 3)
	end
end

function M.nativeHeal(bf, unit, unit2, a1, fx)
	if require("src.game.unit_abilities").dimensional_duel.separated(bf, unit, unit2) then
		return 0
	end

	a1 = require("src.game.unit_abilities").spell_echo.scaleHeal(bf, unit, unit2, a1, fx)
	fx = fx or {}

	local v1 = math.max(0, a1 or 0)

	if not bf._awakening then
		return require("src.game.combat").guardian_golem.heal(bf, unit2, v1, nil, nil, unit)
	end

	if fx.root and M.has(unit, "D13") then
		local unit4 = fn18(bf, unit, M.isV7(unit, bf) and 45 or 70, function(unit6)
			return unit6.hp < unit6.maxhp
		end, true)[1]

		if unit4 then
			local v10 = M.value(unit, "D13") / 100

			v1 = v1 - M.heal(bf, unit4, 0.2 * v1 * v10, unit, "D13") / v10
		end
	end

	local injured = fx.injured or 0

	if fx.multi and M.has(unit, "M15") then
		for i2, unit3 in ipairs(fx.injured == nil and bf.allies or {}) do
			local v11 = fx.contains and fx.contains(unit3) or not fx.contains and unit3 ~= unit and fn7(unit, unit3) and fn6(fx.origin or unit, unit3) <= (fx.radius or unit.skill.range or 120)

			if isUnitAlive(unit3) and not unit3.isDecoyDummy and not unit3.isGuardianGolem and v11 and (unit3.hp or 0) < (unit3.maxhp or 0) then
				injured = injured + 1
			end
		end
	end

	local guardianGolemHeal = require("src.game.combat").guardian_golem.heal(bf, unit2, v1, nil, nil, unit)

	if injured == 1 then
		M.heal(bf, unit2, v1 * M.value(unit, "M15") / 100, unit, "M15")
	end

	local v12 = math.max(0, v1 - guardianGolemHeal - (fx.overflowUsed or 0))

	if v12 > 0 and M.has(unit, "M14") then
		fx.awakeningOverflow = fx.awakeningOverflow or {}

		local heal_event_id = fx.heal_event_id and fx.awakeningOverflow[fx.heal_event_id]
		local unit5 = fn18(bf, M.isV7(unit, bf) and unit or unit2, M.isV7(unit, bf) and 45 or 60, function(unit6)
			return unit6 ~= unit and unit6 ~= unit2 and unit6.hp < unit6.maxhp
		end, true)[1]

		if unit5 and not heal_event_id then
			M.heal(bf, unit5, v12 * M.value(unit, "M14") / 100, unit, "M14")

			if fx.heal_event_id then
				fx.awakeningOverflow[fx.heal_event_id] = true
			end
		end
	end

	return guardianGolemHeal
end

function M.healTransfer(bf, unit, a1, unit2, a2)
	local cast = fn4(unit).cast

	if not cast or not M.has(unit, "M13") or cast.transfer and cast.transfer.ring ~= a1 then
		return 0
	end

	if not cast.transfer and isUnitAlive(unit2) and not unit2._venomMawSwallowed and fn7(unit, unit2) and fn6(a1, unit2) <= 32 then
		return 0
	end

	if not cast.transfer then
		local target = fn18(bf, a1, 60, function(unit3)
			return unit3 ~= unit and unit3 ~= unit2 and unit3.hp < unit3.maxhp
		end, true)[1]

		if not target then
			return 0
		end

		cast.transfer = {
			ring = a1,
			target = target
		}
		a1.awakeningTransferred = true
	end

	return M.heal(bf, cast.transfer.target, a2 * M.value(unit, "M13") / 100, unit, "M13")
end

function M.skillAim(bf, unit, a1, a2, a3, a4, fn43, distFn, distFn2)
	if not a1 or not M.has(unit, "M08") then
		return a1
	end

	local v1 = a1
	local v10 = -1
	local huge = math.huge

	for i2, unit2 in ipairs(bf.enemies or {}) do
		if isUnitAlive(unit2) and fn7(unit, unit2) and (not fn43 or fn43(unit2, unit, bf)) and (distFn and distFn(unit, unit2) or fn6(unit, unit2)^2) <= a2^2 then
			local v11 = 0

			for i3, unit3 in ipairs(bf.enemies or {}) do
				if isUnitAlive(unit3) and fn7(unit, unit3) and (not fn43 or fn43(unit3, unit, bf)) then
					local v12 = a3 >= fn6(unit2, unit3)

					if type(distFn2) == "function" then
						v12 = distFn2(unit2, unit3)
					elseif distFn2 == "cone" then
						local v13 = (unit2.x or 0) - (unit.x or 0)
						local v14 = (unit2.y or 0) - (unit.y or 0)
						local v15 = (unit3.x or 0) - (unit.x or 0)
						local v16 = (unit3.y or 0) - (unit.y or 0)

						v12 = a3 >= fn6(unit, unit3) and (v13 * v15 + v14 * v16) / math.max(0.001, fn6(unit, unit2) * fn6(unit, unit3)) >= math.cos(math.pi * 0.3)
					end

					if v12 then
						v11 = math.min(a4, v11 + 1)
					end
				end
			end

			local v17 = fn6(unit, unit2)

			if v10 < v11 or v11 == v10 and v17 < huge then
				v1, v10, huge = unit2, v11, v17
			end
		end
	end

	fn4(unit).nextAim = v1

	return v1
end

function M.persistTarget(unit, unit2, a1)
	if not a1 or not M.has(unit2, "M09") then
		return
	end

	if isUnitAlive(a1.target) then
		a1._awakeningPoint = {
			x = a1.target.x,
			y = a1.target.y,
			lane = a1.target.lane
		}
	elseif a1._awakeningPoint then
		a1.target = a1._awakeningPoint
		a1.target.alive = true
		a1.target.hp = 1
		a1.target.maxhp = 1
		a1.target.awakeningPoint = true

		local cast = fn4(unit2).cast

		if cast then
			cast.persistent = true
		end
	end
end

function M.burnStart(unit, unit2, target, a1)
	if not unit or not unit._awakening or not M.has(unit2, "W16") or not fn24(unit, target, "W16", 4) then
		return
	end

	fn24(unit, target, "W16", 4, true)

	a1._awakeningSkipFirst = true

	M.extra(unit, unit2, target, (a1.damage or 0) * (1 + M.value(unit2, "W16") / 100))
end

function M.bleedBurst(bf, unit, target)
	local cast = fn4(unit).cast
	local bleed = target and target._bleed

	if not cast or cast.bleedBurst or not bleed or bleed.source ~= unit or not M.has(unit, "S14") then
		return
	end

	cast.bleedBurst = true

	local tickInterval = bleed.tickInterval or 0.5
	local dur = math.max(0, math.floor(((bleed.dur or 0) - (bleed.t or 0) - (bleed.nextTick or tickInterval)) / tickInterval + 1 + 1e-06))

	target._bleed = nil

	M.extra(bf, unit, target, (bleed.dmg or 0) * dur * M.value(unit, "S14") / 100)
end

function M.nativeCost(unit, a1)
	return a1 * (1 - M.value(unit, "H11") / 100)
end

function M.victoryHit(a1, unit, unit2, opts, a2)
	if not M.has(unit, "H14") or fn11(unit2) or not opts or not opts.basicAttack or opts.awakeningDamage or opts.indirect then
		return 0
	end

	local v1 = fn4(unit)
	local awakeningAction = opts.awakeningAction or v1.action

	if not awakeningAction or awakeningAction.victoryCounted or awakeningAction.target ~= unit2 then
		return 0
	end

	awakeningAction.victoryCounted = true
	v1.wingHits = (v1.wingHits or 0) + 1

	if a2 then
		if v1.wingHits >= M.value(unit, "H14") then
			v1.wingHits = 0
		end

		return 0
	end

	if v1.wingHits >= M.value(unit, "H14") then
		v1.wingHits = 0

		return 1
	end

	return 0
end

function M.charm(unit, unit2, unit3, a1)
	if not unit or not unit._awakening then
		return
	end

	local v1 = fn4(unit3)

	if not a1 then
		if isUnitAlive(unit3) and v1.charmOwner and M.has(v1.charmOwner, "J10") then
			fn17(unit, unit3, "J10", M.value(v1.charmOwner, "J10"), 2)
		end

		v1.charmOwner = nil
	else
		v1.charmOwner = unit2
		v1.charmHit = false
		unit3._awakeningBattle = unit

		if fn4(unit2).cast then
			fn4(unit2).cast.success = true
		end
	end
end

function M.failedSkill(unit, unit2, awakeningCast)
	if not awakeningCast or not awakeningCast.targets or #awakeningCast.targets == 0 or fn12(unit2) or (awakeningCast.pending or 0) > 0 then
		return
	end

	for i2, unit3 in ipairs(awakeningCast.targets) do
		if isUnitAlive(unit3) then
			return
		end
	end

	if not awakeningCast.refunded and not awakeningCast.success and fn14(unit, unit2, "J08") and M.cooldownCredit(unit, unit2, (unit2.skill.cd or 0) * M.value(unit2, "J08") / 100) > 0 then
		fn15(unit, unit2, "J08", 8)

		awakeningCast.refunded = true
	end
end

function M.nativeTargets(unit, a1)
	local cast = unit._awakening and unit._awakening.cast

	if not cast or cast.targets then
		return
	end

	cast.targets = {}

	for i2, item2 in ipairs(a1 or {}) do
		cast.targets[#cast.targets + 1] = item2
	end
end

function M.charmFallback(bf, unit, fn43, a1)
	if not M.has(unit, "J11") then
		return false
	end

	local unit2 = fn23(bf, unit, math.huge)[1]

	if not unit2 or fn43 and not fn43(unit2, unit, bf) then
		return false
	end

	M.card(bf, unit, unit2, 0).awakeningWeakness = M.value(unit, "J11")
	unit.skill.cdT = 0
	unit.skill.ready = false

	return true
end

function M.courier(bf, a1)
	local owner = a1.owner

	if not owner or not a1.ferretCourier then
		return
	end

	a1.ferretMoveSpeed = (a1.ferretMoveSpeed or 84) * (1 + M.value(owner, "J13") / 100)

	if M.has(owner, "J14") and not fn4(owner).deliveryUsed then
		fn4(owner).deliveryUsed = true

		local seen = {}

		for i2, ferretCourierTarget in ipairs(a1.ferretCourierTargets or {}) do
			seen[ferretCourierTarget] = true
		end

		for i3, item2 in ipairs(fn18(bf, owner, math.huge, function(unit)
			return fn2(unit) ~= "J" and not seen[unit] and unit.skill and (unit.skill.cd or 0) > 0 and unit.skill.kind ~= "VictorySignal" and require("src.game.unit_abilities").ferret_courier.isValidTarget(owner, unit)
		end)) do
			a1._awakeningOriginalDeliveries = a1.ferretMaxDeliveries or 2
			a1.ferretCourierTargets[#a1.ferretCourierTargets + 1] = item2
			a1.ferretMaxDeliveries = a1._awakeningOriginalDeliveries + 1
			a1._awakeningDelivery = item2

			break
		end
	end
end

function M.deliver(unit, a1, unit2, distFn)
	local v1
	local v10

	if a1._awakeningDelivery == unit2 then
		v10 = M.cooldownCredit(unit, unit2, M.value(a1.owner, "J14"))
		v1 = v10 > 0
	else
		v1, v10 = distFn(unit2, a1.ferretCooldownReduction or 2)
	end

	if v1 and a1.awakeningCast then
		a1.awakeningCast.success = true
	end

	return v1, v10
end

function M.sandboxSpawn(self, a1)
	if not self.sandboxMode or self.mode == "battle" then
		return false
	end

	local units2 = M.data.units[a1]

	if not units2 then
		return false
	end

	local grade = units2.grade or a1:sub(1, 1) == "J" and "special" or ({
		W91 = "prism",
		S02 = "normal",
		S01 = "normal",
		W01 = "normal",
		W90 = "prism",
		W02 = "normal",
		D03 = "advanced",
		D02 = "normal",
		D01 = "normal",
		S04 = "advanced",
		M03 = "advanced",
		M04 = "advanced",
		S03 = "advanced",
		W04 = "advanced",
		A04 = "advanced",
		A03 = "advanced",
		A02 = "normal",
		A01 = "normal",
		M02 = "normal",
		M01 = "normal",
		W03 = "advanced",
		D04 = "advanced",
		H04 = "advanced",
		H03 = "advanced",
		H02 = "normal",
		H01 = "normal",
		W08 = "legendary",
		W07 = "legendary",
		W06 = "rare",
		W05 = "rare"
	})[a1] or "rare"
	local key = units2.key or ({
		W03 = "엘프기사",
		A01 = "MiniArcherMan03",
		S01 = "MiniSpearMan03",
		J01 = "Illusionist",
		J02 = "Ringmaster"
	})[a1] or units2.name

	self:spawn(units2.sym == "J" and "Joker" or units2.sym, 1, {
		needsClassSelect = false,
		rankOverride = 3,
		grade = grade,
		sandboxJokerRankOverride = units2.sym == "J",
		subclass = key,
		subclassName = units2.name,
		subclassKey = key
	})

	local rosterSpawnMeta = self.rosterSpawnMeta and self.rosterSpawnMeta[#self.rosterSpawnMeta]

	if rosterSpawnMeta then
		rosterSpawnMeta.awakeningSandboxLevel = self._awakeningSandboxLevel or 30
	end

	return true
end

function M.sandboxLevel(bf, a1)
	if not bf.sandboxMode or bf.mode == "battle" then
		return
	end

	bf._awakeningSandboxLevel = a1

	for i2, unit in ipairs(bf.rosterUnits or {}) do
		if M.identity(unit) and (unit.rank or 1) >= 3 then
			__slotSetAwakeningLevel(unit, a1)
		end
	end
end

local s3 = {
	"_pendingGoblinHit",
	"_pendingOrcHit",
	"_pendingHowlHit",
	"_pendingDuelistHit",
	"_pendingSpearHit",
	"_pendingWarriorHit",
	"_pendingJesterPrankHit",
	"_pendingCavalryHit",
	"_pendingSummonHit",
	"_pendingBerserkHit",
	"_pendingFirebreatherHit",
	"_pendingPantherHit",
	"_pendingColossusHit",
	"_pendingBoarHit",
	"_pendingMagnusHit",
	"_pendingFireSpiritHit",
	"_pendingEnemyBasicHit"
}

M.PENDING_HITS = s3

function M.scanActions(bf)
	if not bf._awakening then
		return
	end

	for i2, item2 in ipairs({
		bf.allies or {},
		bf.enemies or {}
	}) do
		for i3, unit in ipairs(item2) do
			if isUnitAlive(unit) then
				for i4 = 1, #s3 do
					local v1 = unit[s3[i4]]

					if type(v1) == "table" and v1.target and not v1.awakeningScanned then
						v1.awakeningScanned = true

						if not v1.skillDamage and not v1.skillBig and (v1.basicAttack or unit.side == "enemy") then
							if not fn4(unit).action or fn4(unit).action.released then
								M.basicStart(bf, unit, v1.target)
							end

							v1.awakeningAction = fn4(unit).action
						end
					end
				end
			end
		end
	end
end

function M.observeTarget(unit, unit2, a1)
	if unit._awakening and unit2 then
		fn4(unit2).target = a1
	end
end

function M.enemySkillBegin(unit, unit2)
	if not unit._awakening or not unit2 then
		return
	end

	local v1 = fn4(unit2)

	if v1.cast and v1.cast.enemyActiveSeen and not v1.cast.finished and fn12(unit2) then
		return
	end

	v1.cast = {
		at = fn5(unit),
		hits = {},
		target = fn9(unit2),
		enemyActiveSeen = fn12(unit2)
	}

	local v10 = fn16(unit, unit2, "M12")

	if v10 then
		v1.cast.M12 = v10.p
		v1.tokens.M12 = nil
	end
end

function M.filterKnockback(unit, unit2)
	if not unit._awakening then
		return false
	end

	local v1 = fn4(unit2)
	local kb = unit2._kb

	if not kb or v1.knock == kb or kb.waveHop or kb.awakening then
		return false
	end

	v1.knock = kb

	if M.blockKnockback(unit, unit2, v1.lastHurtSource) then
		unit2._kb = nil

		return true
	end

	v1.knockOrigin = {
		x = unit2.x,
		y = unit2.y,
		source = kb.source or v1.lastHurtSource
	}

	return false
end

function M.skillMetric(unit, a1, a2, a3)
	if not M.has(unit, "D14") or not a3 and not fn12(unit) or not a1 then
		return a2
	end

	local v1 = (a1.x or 0) - (unit.x or 0)

	if v1 * (unit._attackFacing or unit.facing or 1) <= 0 then
		return a2
	end

	local v10 = M.value(unit, "D14")
	local v11 = math.max(0, math.abs(v1) - v10)

	return math.max(0, a2 - v1 * v1 + v11 * v11)
end

function M.ownShield(unit)
	for i2, guardianOathShield in ipairs(unit._guardianOathShields or {}) do
		if guardianOathShield.owner == unit and (guardianOathShield.t or 0) > 0 and (guardianOathShield.hp or 0) > 0 then
			return true
		end
	end

	return false
end

function M.trackSkill(unit, unit2, a1)
	if not unit or not unit._awakening or not a1 then
		return
	end

	local cast = fn4(unit2).cast

	if cast and (a1.target or a1.target1) and not a1.awakeningCast then
		a1.awakeningCast = cast
		cast.target = a1.target or a1.target1
	end

	M.persistTarget(unit, unit2, a1)
end

function M.healRingEvent(bf, unit, a1)
	local v1 = {
		multi = true,
		injured = 0,
		contains = function(unit3)
			if unit3 == unit then
				return false
			end

			for i3, unit4 in ipairs(a1 or {}) do
				if not unit4.awakeningTransferred and fn7(unit, unit3) and fn6(unit4, unit3) <= 32 then
					return true
				end
			end

			return false
		end
	}

	for i2, unit2 in ipairs(bf.allies or {}) do
		if isUnitAlive(unit2) and not unit2.isDecoyDummy and not unit2.isGuardianGolem and unit2.hp < unit2.maxhp and v1.contains(unit2) then
			v1.injured = v1.injured + 1
		end
	end

	a1.awakeningHealEvent = v1
end

function M.healRings(bf, unit, unit2, a1, a2)
	if not a2.awakeningHealEvent then
		M.healRingEvent(bf, unit, a2)
	end

	return M.nativeHeal(bf, unit, unit2, a1, a2.awakeningHealEvent)
end

function M.extendedGroundContact(unit, a1, distFn)
	if distFn(unit, a1) then
		return true
	end

	local awakeningForward = unit.awakeningForward or 0

	if awakeningForward <= 0 or not unit._damageSource or ((a1.x or 0) - (unit._damageSource.x or 0)) * (unit.facing or 1) <= 0 then
		return false
	end

	local v1 = {}

	for k10, v10 in pairs(unit) do
		v1[k10] = v10
	end

	for i2 = 1, math.ceil(awakeningForward) do
		v1.x = unit.x + math.min(i2, awakeningForward) * (unit.facing or 1)

		if distFn(v1, a1) then
			return true
		end
	end

	return false
end

function M.basicContact(bf, unit, target, a1)
	if not isUnitAlive(target) or not fn7(unit, target) then
		return false
	end

	if bf._awakeningValid and not bf._awakeningValid(target, unit, bf) then
		return false
	end

	if bf._awakeningMeleeContact and fn(unit) then
		return bf._awakeningMeleeContact(unit, target, M.rangeBonus(bf, unit, target, true))
	end

	local v1 = M.basicRange(bf, unit, target, a1 or (unit.distance or 50) + 1, true)

	return (bf._awakeningMetric and bf._awakeningMetric(unit, target) or fn6(unit, target)^2) <= v1 * v1
end

function M.rangeBonus(bf, unit, target, a1)
	if M.isModern(unit, bf) and M.has(unit, "W15") and bf._awakeningMeleeContact then
		return 0
	end

	return math.max(0, M.basicRange(bf, unit, target, unit.distance or 50, a1) - (unit.distance or 50))
end

function M.bindingAim(bf, unit, a1, distFn, a2)
	local v1 = math.min(24, math.max(18, math.floor((a2 or 32) * 0.46 + 0.5)))
	local v10 = math.max(6, math.floor(v1 * 0.34 + 0.5))

	return M.skillAim(bf, unit, a1, unit.skill.range or unit.distance or 120, v1, unit.skill.maxTargets or 3, bf._awakeningValid, distFn, function(a3, a4)
		local v11 = a3.x
		local v12 = a3.y
		local v13 = a4.x
		local v14 = a4.y

		if bf.entityGroundPoint then
			v11, v12 = bf:entityGroundPoint(a3, a2)
			v13, v14 = bf:entityGroundPoint(a4, a2)
		end

		return ((v11 - v13) / v1)^2 + ((v12 - v14) / v10)^2 <= 1
	end)
end

function M.waveAim(bf, unit, a1, fn43, distFn)
	local v1 = (unit.distance or 140) + 1
	local allySize32 = bf.ui and bf.ui.battle and bf.ui.battle.allySize32 or 32
	local TripleTide = bf.assets and bf.assets.projectiles and bf.assets.projectiles.TripleTide
	local v11 = 0

	for k10, v10 in pairs(TripleTide and TripleTide.bounds or {}) do
		v11 = math.max(v11, (v10.h or 0) * allySize32 / 32)
	end

	local v12 = math.max(1, v11 * 0.5) + 5.5 * allySize32 / 32

	return M.skillAim(bf, unit, a1, v1, v1 + 32, 3, fn43, distFn, function(a2, a3)
		local dx = a2.x - unit.x
		local dy = a2.y - unit.y
		local v13 = math.max(0.001, math.sqrt(dx * dx + dy * dy))
		local dx2 = a3.x - unit.x
		local dy2 = a3.y - unit.y
		local v14 = (dx2 * dx + dy2 * dy) / v13

		return v14 >= 0 and v14 <= v1 + 32 and math.abs(dx2 * dy - dy2 * dx) / v13 <= v12
	end)
end

local s4 = {}

for k3, v3 in pairs(M) do
	if type(v3) == "function" then
		s4[k3] = v3
	end
end

M.valuesV7 = {}

for j in pairs(M.data.catalogs[7].candidates) do
	M.valuesV7[j] = M.values[j]
end

for k4, v4 in pairs({
	W02 = {
		10,
		15,
		20,
		23,
		25
	},
	W03 = {
		4,
		6,
		8,
		9,
		10
	},
	W04 = {
		6,
		9,
		12,
		14,
		16
	},
	W06 = {
		8,
		12,
		16,
		18,
		20
	},
	W09 = {
		20,
		30,
		40,
		45,
		50
	},
	W12 = {
		8,
		12,
		16,
		18,
		20
	},
	W14 = {
		0.3,
		0.4,
		0.5,
		0.55,
		0.6
	},
	W15 = {
		10,
		15,
		20,
		23,
		25
	},
	W17 = {
		20,
		30,
		40,
		45,
		50
	},
	W18 = {
		12,
		18,
		24,
		27,
		30
	},
	A01 = {
		6,
		9,
		12,
		14,
		16
	},
	A04 = {
		6,
		9,
		12,
		14,
		16
	},
	A05 = {
		5,
		8,
		10,
		12,
		14
	},
	A09 = {
		12,
		18,
		24,
		27,
		30
	},
	A13 = {
		20,
		30,
		40,
		45,
		50
	},
	A14 = {
		6,
		9,
		12,
		14,
		16
	},
	S01 = {
		6,
		9,
		12,
		14,
		16
	},
	S03 = {
		6,
		9,
		12,
		14,
		16
	},
	S05 = {
		15,
		20,
		25,
		28,
		30
	},
	S06 = {
		10,
		15,
		20,
		23,
		25
	},
	S07 = {
		8,
		12,
		16,
		18,
		20
	},
	S11 = {
		15,
		25,
		35,
		40,
		45
	},
	S12 = {
		20,
		30,
		40,
		45,
		50
	},
	S14 = {
		50,
		65,
		80,
		90,
		100
	},
	M03 = {
		6,
		9,
		12,
		14,
		16
	},
	M05 = {
		4,
		6,
		8,
		9,
		10
	},
	M06 = {
		3,
		5,
		7,
		8,
		9
	},
	M08 = {
		3,
		4,
		5,
		6,
		7
	},
	M10 = {
		8,
		12,
		16,
		18,
		20
	},
	M11 = {
		15,
		20,
		25,
		30,
		35
	},
	M22 = {
		6,
		9,
		12,
		14,
		16
	},
	M23 = {
		6,
		9,
		12,
		14,
		16
	},
	H04 = {
		8,
		12,
		16,
		18,
		20
	},
	H07 = {
		6,
		9,
		12,
		14,
		16
	},
	H08 = {
		8,
		12,
		16,
		18,
		20
	},
	H12 = {
		0.4,
		0.6,
		0.8,
		1,
		1.2
	},
	H13 = {
		16,
		14,
		12,
		10,
		9
	},
	H15 = {
		4,
		6,
		8,
		9,
		10
	},
	D01 = {
		2,
		3,
		4,
		5,
		6
	},
	D02 = {
		12,
		18,
		24,
		27,
		30
	},
	D03 = {
		6,
		9,
		12,
		14,
		16
	},
	D04 = {
		6,
		9,
		12,
		14,
		16
	},
	D05 = {
		5,
		8,
		10,
		12,
		14
	},
	D10 = {
		5,
		7,
		10,
		12,
		14
	},
	D11 = {
		4,
		6,
		8,
		9,
		10
	},
	D12 = {
		18,
		16,
		14,
		13,
		12
	},
	D14 = {
		4,
		6,
		8,
		10,
		12
	},
	D15 = {
		8,
		12,
		16,
		18,
		20
	},
	J08 = {
		16,
		14,
		12,
		11,
		10
	},
	J09 = {
		12,
		18,
		24,
		27,
		30
	},
	J11 = {
		6,
		9,
		12,
		14,
		16
	},
	J12 = {
		0.2,
		0.3,
		0.4,
		0.45,
		0.5
	}
}) do
	M.valuesV7[k4] = v4
end

local function fn26(opts)
	return opts and not opts.awakeningDamage and not opts.indirect and not opts.itemDamage and not opts.imprintDamage and not opts.crossfireAttack and not opts.dot and not opts.burn and not opts.bleed and not opts.poison and not opts.selfDamage and not opts.execution and not opts.fixedDamage
end

local function fn27(opts)
	return opts and (opts.battleSkillDamage or opts.skillDamage or opts.skillAttack or opts.skillBig)
end

local function fn28(unit)
	if not unit then
		return false
	end

	local v1 = fn4(unit)

	if v1.originalMelee == nil then
		v1.originalMelee = unit.isRanged ~= true and unit.role ~= "archer" and not ((unit.distance or 0) >= 100)
	end

	return v1.originalMelee
end

local function fn29(ally)
	return canCastSkill(ally) and not ally.invuln and (ally._invulnT or 0) <= 0 and not ally._amplifyShieldProtected
end

local function fn30(bf, unit, a1, a2, a3, target)
	if fn14(bf, unit, a1) and not fn16(bf, unit, a1) then
		fn17(bf, unit, a1, M.value(unit, a1), a2, target)
		fn15(bf, unit, a1, a3)
	end
end

function M.groundPoint(unit, awakeningBattle)
	awakeningBattle = awakeningBattle or unit._awakeningBattle

	if M.isModern(unit, awakeningBattle) and awakeningBattle and awakeningBattle.entityGroundPoint and unit.side and (unit.hp ~= nil or unit.rosterIndex) then
		return awakeningBattle:entityGroundPoint(unit, awakeningBattle.ui and awakeningBattle.ui.battle and awakeningBattle.ui.battle.allySize32 or 32)
	end

	return s4.groundPoint(unit)
end

function M.basicStart(unit, unit2, target)
	if not M.isV7(unit2, unit) then
		return s4.basicStart(unit, unit2, target)
	end

	if not unit._awakening or not unit2 or unit2._crossfireAttackMotion then
		return
	end

	local v1 = fn4(unit2)

	v1.serial = (v1.serial or 0) + 1
	v1.target = target
	v1.lastBasic = fn5(unit)
	v1.firstBasic = true
	v1.action = {
		bonus = 0,
		id = v1.serial,
		target = target,
		at = fn5(unit),
		hits = {}
	}

	local action = v1.action

	for i2, item2 in ipairs({
		"W02",
		"W18",
		"M10"
	}) do
		local v10 = fn16(unit, unit2, item2)

		if v10 then
			action.bonus = action.bonus + v10.p
			v1.tokens[item2] = nil
		end
	end

	local v11 = fn16(unit, unit2, "D08")

	if v11 and v11.target == target then
		action.D08 = v11.p
	end

	v1.tokens.D08 = nil

	local unit3 = fn18(unit, unit2, 45, fn28)[1]

	action.paired = unit3 and fn9(unit3) == target

	if v1.lastHitTarget and v1.lastHitTarget ~= target then
		v1.sameHits = 0
		v1.lastHitTarget = nil
	end

	action.focus = v1.lastHitTarget == target and math.min(3, v1.sameHits or 0) or 0

	if v1.charmOwner and not v1.charmHit then
		action.charmBonus = M.value(v1.charmOwner, "J09")
		v1.charmHit = true
	end

	for i3, item3 in ipairs({
		"W11",
		"J02"
	}) do
		local v12 = fn16(unit, unit2, item3)

		if v12 then
			action.weaken = math.max(action.weaken or 0, v12.p)
			v1.tokens[item3] = nil
		end
	end

	if v1.confusedTarget == target then
		action.confused = true
		v1.confusedTarget = nil
	end
end

function M.basicRelease(unit, unit2)
	if not M.isV7(unit2, unit) then
		return s4.basicRelease(unit, unit2)
	end

	if not unit._awakening or not unit2 then
		return
	end

	local action = fn4(unit2).action

	if not action or action.released then
		return
	end

	action.released = true
	action.alone = not fn18(unit, unit2, 40)[1]

	M.intercept(unit, unit2, true)
end

function M.basicBonus(bf, unit, unit2, awakeningAction)
	if not M.isV7(unit, bf) then
		return s4.basicBonus(bf, unit, unit2, awakeningAction)
	end

	if not unit or not unit2 then
		return 0
	end

	awakeningAction = awakeningAction or {}

	local v1 = (awakeningAction.bonus or 0) + (awakeningAction.charmBonus or 0)
	local v10 = fn6(unit, unit2)

	local function fn43(a1, a2)
		if a2 then
			v1 = v1 + M.value(unit, a1)
		end
	end

	local v11 = fn23(bf, unit, 40)
	local v12 = (unit2.hp or 0) / math.max(1, unit2.maxhp or 1)

	fn43("W04", #v11 >= 2)
	fn43("W05", #v11 == 1 and v11[1] == unit2 and awakeningAction.target == unit2)
	fn43("W12", v12 <= 0.3)
	fn43("A01", v10 >= 100)
	fn43("A05", awakeningAction.alone)
	fn43("A09", fn12(unit2))
	fn43("D02", fn12(unit2))

	for i2, unit3 in ipairs(fn18(bf, unit, math.huge)) do
		if fn9(unit3) == unit2 then
			fn43("A04", true)

			break
		end
	end

	fn43("S01", v10 > 45)
	fn43("S03", fn21(bf, unit, 45))
	fn43("S07", v12 >= 0.7)

	local v13 = true

	for i3, item2 in ipairs(fn23(bf, unit2, 40)) do
		if item2 ~= unit2 then
			v13 = false

			break
		end
	end

	fn43("D03", v13)
	fn43("D05", fn9(unit2) == unit)
	fn43("H04", not fn28(unit2))
	fn43("H07", fn18(bf, unit, 40)[1])
	fn43("H08", fn4(unit2).moving)

	if awakeningAction.target == unit2 then
		v1 = v1 + (awakeningAction.focus or 0) * M.value(unit, "D01")

		if awakeningAction.D08 and not awakeningAction.d08Hit then
			v1 = v1 + awakeningAction.D08
		end
	end

	local v14 = 0

	for i4, unit4 in ipairs(bf.allies or {}) do
		if canCastSkill(unit4) and fn10(unit4) and M.has(unit4, "M06") and fn18(bf, unit4, 45, function(unit5)
			return fn2(unit4) ~= fn2(unit5) and fn28(unit5)
		end)[1] == unit then
			v14 = math.max(v14, M.value(unit4, "M06"))
		end
	end

	local v15 = fn16(bf, unit, "M22")

	if v15 and v15.target == unit2 and isUnitAlive(fn4(unit).summonOwner) then
		v1 = v1 + v15.p
	end

	return math.min(60, v1 + v14) / 100
end

function M.basicRange(unit, unit2, damage, distance, a1)
	if not M.isV7(unit2, unit) then
		return s4.basicRange(unit, unit2, damage, distance, a1)
	end

	if not unit._awakening or not unit2 then
		return distance
	end

	local v1 = fn4(unit2)
	local v10 = distance * M.value(unit2, "W15") / 100

	if (v1.still or 0) >= 3 then
		v10 = math.max(v10, M.value(unit2, "A08"))
	end

	if (M.value(unit2, "J05") > 0 or M.value(unit2, "S09") > 0) and fn21(unit, unit2, 45) then
		v10 = math.max(v10, M.value(unit2, "J05"), M.value(unit2, "S09"))
	end

	local v11 = fn16(unit, unit2, "A07")

	if v11 then
		distance = math.min(distance, math.max(55, (v1.originalRange or distance) - v11.p))
	end

	return distance + v10
end

function M.beforeDamage(target, unit, damage, a1, opts)
	if not M.isV7(unit, target) then
		return s4.beforeDamage(target, unit, damage, a1, opts)
	end

	if not target._awakening or not unit or not fn26(opts) then
		return a1
	end

	if opts.basicAttack then
		M.basicRelease(target, unit)

		local awakeningAction = opts.awakeningAction or fn4(unit).action

		if awakeningAction and awakeningAction.confused then
			return a1
		end

		return a1 * (1 + M.basicBonus(target, unit, damage, awakeningAction))
	elseif fn27(opts) then
		local v1 = M.value(unit, "M08")

		if M.has(unit, "A14") then
			v1 = v1 + M.value(unit, "A14")
		end

		if opts.cycloneFinal then
			v1 = v1 + M.value(unit, "S15")
		end

		return a1 * (1 + v1 / 100)
	end

	return a1
end

function M.splitDamage(bf, target, damage, a1, opts)
	if M.isV7(target, bf) then
		return a1
	end

	return s4.splitDamage(bf, target, damage, a1, opts)
end

function M.damageReduction(bf, unit, damage, opts)
	if not M.isV7(unit, bf) then
		return s4.damageReduction(bf, unit, damage, opts)
	end

	opts = opts or {}

	if damage == unit or opts.awakeningDamage or opts.selfDamage or opts.execution or opts.fixedDamage or opts.indirect then
		return 1
	end

	local v1 = {}

	local function fn43(a1, a2)
		v1[a1] = math.max(v1[a1] or 0, a2 or M.value(unit, a1))
	end

	local dot = opts.dot or opts.burn or opts.poison or opts.bleed
	local area_damage = opts.area_damage or opts.aoe or opts.areaDamage or opts.explosion
	local v11 = opts.basicAttack == true
	local v12 = fn4(unit)

	if dot then
		if opts.burn or opts.poison or opts.bleed or opts.dotKind == "burn" or opts.dotKind == "poison" or opts.dotKind == "bleed" then
			fn43("J07")

			for i2, unit2 in ipairs(bf.allies or {}) do
				if canCastSkill(unit2) and M.has(unit2, "M16") and fn18(bf, unit2, 40, function(unit5)
					return unit5.hp < unit5.maxhp
				end, true)[1] == unit then
					fn43("M16", M.value(unit2, "M16"))
				end
			end
		end
	elseif damage and (v11 or fn27(opts)) then
		if not v11 then
			local awakeningCast = opts.awakeningCast or fn4(damage).cast

			if awakeningCast then
				fn43("M12", awakeningCast.M12 or 0)
			end
		else
			if not fn28(damage) and fn21(bf, unit, 45) then
				fn43("M02")
			end

			if fn28(damage) and fn22(bf, unit, 45) then
				fn43("D11")
			end

			local v13 = fn16(bf, unit, "M19")

			if v13 then
				fn43("M19", v13.p)
			end

			for i3, unit3 in ipairs(bf.allies or {}) do
				if isUnitAlive(unit3) and fn4(unit3).summonOwner == unit and fn7(unit, unit3) and fn6(unit3, unit) <= 45 then
					fn43("M24")

					break
				end
			end

			local awakeningAction = opts.awakeningAction or fn4(damage).action

			if awakeningAction then
				fn43("nextBasic", awakeningAction.weaken or 0)
			end

			local projectile = opts.projectile

			if projectile and not area_damage and not projectile.bossSpecial and not projectile.battleSkillDamage and not projectile.anchoredLaser and projectile.kind ~= "laser" then
				fn43("M05")
			end
		end

		local v14 = fn16(bf, damage, "J11")

		if v14 and not opts.percentHPDamage then
			fn43("J11", v14.p)
		end

		if fn22(bf, unit, 45) then
			fn43("H03")
		end

		if area_damage then
			if not fn18(bf, unit, 40)[1] then
				fn43("A12")
			end

			if #fn23(bf, unit, 40) == 1 then
				fn43("D10")
			end
		end

		for i4, item2 in ipairs({
			"W13",
			"D06"
		}) do
			local v15 = fn16(bf, unit, item2)

			if v15 then
				fn43(item2, v15.p)
			end
		end

		if isUnitAlive(v12.summonOwner) and #fn23(bf, unit, 40) >= 2 then
			fn43("M23", M.value(v12.summonOwner, "M23"))
		end

		for i5, unit4 in ipairs(bf.allies or {}) do
			if canCastSkill(unit4) and fn10(unit4) then
				if M.has(unit4, "W03") and fn22(bf, unit4, 45) == unit then
					fn43("W03", M.value(unit4, "W03"))
				end

				if v11 and fn28(damage) and M.has(unit4, "S08") and fn22(bf, unit4, 45) == unit then
					fn43("S08", M.value(unit4, "S08"))
				end

				if not v11 and M.has(unit4, "M03") and fn18(bf, unit4, 45)[1] == unit then
					fn43("M03", M.value(unit4, "M03"))
				end

				if M.has(unit4, "J15") and not v12.firstBasic and v12.moving and fn18(bf, unit4, 45, function(unit5)
					return fn2(unit5) ~= fn2(unit4) and not fn4(unit5).firstBasic and fn4(unit5).moving
				end)[1] == unit then
					fn43("J15", M.value(unit4, "J15"))
				end

				if M.has(unit4, "H15") and not fn28(damage) then
					local v16 = fn18(bf, unit4, 40, fn28)[1]

					if v16 and (unit4 == unit or v16 == unit) then
						fn43("H15", M.value(unit4, "H15"))
					end
				end

				if area_damage and M.has(unit4, "M17") then
					local action = v11 and (opts.awakeningAction or fn4(damage).action) or opts.awakeningCast or fn4(damage).cast
					local v17 = "M17:" .. tostring(unit4)
					local v18 = action and action[v17]

					if not v18 then
						v18 = fn18(bf, unit4, 40, function(unit5)
							return unit5.hp < unit5.maxhp
						end, true)

						if action then
							action[v17] = v18
						end
					end

					if #v18 >= 2 and (v18[1] == unit or v18[2] == unit) and fn6(unit4, unit) <= 40 then
						fn43("M17", M.value(unit4, "M17"))
					end
				end
			end
		end
	end

	local v19 = 1

	for k10, v10 in pairs(v1) do
		v19 = v19 * (1 - v10 / 100)
	end

	return math.max(0.6, v19)
end

function M.control(bf, unit, a1, a2, cooldown)
	if (unit.stunT or 0) > 0 or not fn24(bf, unit, "control", 6) or not fn24(bf, unit, a1, cooldown) then
		return false
	end

	if not s4.stun(bf, unit, a2) then
		return false
	end

	fn24(bf, unit, "control", 6, true)
	fn24(bf, unit, a1, cooldown, true)

	return true
end

function M.multiHit(bf, target, awakeningAction)
	if not M.isV7(target, bf) then
		return s4.multiHit(bf, target, awakeningAction)
	end

	if not fn14(bf, target, "W14") or awakeningAction.interrupted then
		return
	end

	local list = {}

	for idx in pairs(awakeningAction.hits) do
		list[#list + 1] = idx
	end

	if #list < 2 then
		return
	end

	table.sort(list, function(a, b)
		if fn6(target, a) ~= fn6(target, b) then
			return fn6(target, a) < fn6(target, b)
		end

		return tostring(a.uuid or a._awakeningSerial) < tostring(b.uuid or b._awakeningSerial)
	end)

	for i2, unit in ipairs(list) do
		if M.control(bf, unit, "W14", M.value(target, "W14"), 6) then
			awakeningAction.interrupted = true

			fn15(bf, target, "W14", 12)

			break
		end
	end
end

function M.finishBasic(bf, unit, bf2)
	if bf2.finished then
		return
	end

	bf2.finished = true

	if M.identity(unit) == "W08" and fn4(unit).action == bf2 and unit._pendingMagnusHit then
		bf2.finished = nil

		M.schedule(bf, 0.01, function()
			M.finishBasic(bf, unit, bf2)
		end)

		return
	end

	if not isUnitAlive(unit) or not bf2.hits[bf2.target] then
		return
	end

	local target3 = bf2.target

	if M.has(unit, "S06") then
		for i2, target in ipairs(fn23(bf, target3, math.sqrt(1450))) do
			local v1 = ((target.x or 0) - (target3.x or 0)) * fn8(unit)

			if not bf2.hits[target] and v1 > 0 and v1 <= 35 and math.abs((target.y or 0) - (target3.y or 0)) <= 15 then
				bf2.extra = target

				M.extra(bf, unit, target, (unit.dmg or 0) * M.value(unit, "S06") / 100)

				break
			end
		end
	end

	if fn14(bf, unit, "S12") then
		for i3, target2 in ipairs(fn23(bf, unit, math.huge)) do
			local v10 = ((target2.x or 0) - (unit.x or 0)) * fn8(unit)

			if target2 ~= bf2.extra and not bf2.hits[target2] and v10 / math.max(0.001, fn6(unit, target2)) < math.cos(math.pi / 6) and M.basicContact(bf, unit, target2) then
				M.extra(bf, unit, target2, (unit.dmg or 0) * M.value(unit, "S12") / 100)
				fn15(bf, unit, "S12", 8)

				break
			end
		end
	end
end

function M.afterDamage(target, target2, unit, a1, opts)
	if not M.isV7(target2, target) then
		return s4.afterDamage(target, target2, unit, a1, opts)
	end

	if not target._awakening or not target2 or a1 <= 0 or not fn26(opts) then
		return
	end

	local v1 = fn4(target2)

	fn4(unit).lastHurtSource = target2

	if opts.projectile then
		opts.projectile._awakeningHit = true
	end

	if opts.basicAttack then
		local awakeningAction = opts.awakeningAction or v1.action

		if not awakeningAction or awakeningAction.confused then
			return
		end

		local hits = not awakeningAction.hits[unit]

		awakeningAction.hits[unit] = true

		if hits and M.identity(target2) == "W08" then
			M.multiHit(target, target2, awakeningAction)
		end

		if not awakeningAction.finishQueued then
			awakeningAction.finishQueued = true

			M.schedule(target, 0, function()
				M.finishBasic(target, target2, awakeningAction)
			end)
		end

		if hits and fn10(target2) then
			for i2, unit2 in ipairs(fn18(target, target2, 45, function(unit3)
				return fn2(unit3) ~= fn2(target2) and canCastSkill(unit3)
			end)) do
				fn30(target, unit2, "M10", 4, 6)

				if fn14(target, unit2, "J04") and M.basicContact(target, unit2, unit) then
					fn15(target, unit2, "J04", 8)
					M.card(target, unit2, unit, (unit2.dmg or 0) * M.value(unit2, "J04") / 100)
				end
			end
		end

		if not hits or awakeningAction.target ~= unit then
			return
		end

		v1.h01 = false
		v1.sameHits = v1.lastHitTarget == unit and math.min(3, (v1.sameHits or 0) + 1) or 1
		v1.lastHitTarget = unit
		v1.lastHitAt = fn5(target)
		awakeningAction.d08Hit = true

		local v10 = fn16(target, target2, "S13")

		if v10 then
			v1.tokens.S13 = nil

			M.extra(target, target2, unit, (target2.dmg or 0) * v10.p / 100)
		end

		if M.has(target2, "D04") and awakeningAction.paired then
			local v11 = (target2.dmg or 0) * M.value(target2, "D04") / 100

			M.schedule(target, 0.15, function()
				if isUnitAlive(target2) and M.basicContact(target, target2, unit) then
					M.extra(target, target2, unit, v11)
				end
			end)
		end

		if fn14(target, target2, "W11") then
			fn17(target, unit, "W11", M.value(target2, "W11"), 3)
			fn15(target, target2, "W11", 6)
		end

		if fn14(target, target2, "J02") then
			fn17(target, unit, "J02", M.value(target2, "J02"), 3)
			fn15(target, target2, "J02", 5)
		end

		if fn14(target, target2, "M12") and fn24(target, unit, "M12", 6) then
			fn17(target, unit, "M12", M.value(target2, "M12"), 3)
			fn15(target, target2, "M12", 6)
			fn24(target, unit, "M12", 6, true)
		end

		if fn14(target, target2, "A02") and fn6(target2, unit) <= 45 and fn24(target, unit, "A02", 4) and M.knock(target, target2, unit, 15) then
			fn15(target, target2, "A02", M.value(target2, "A02"))
			fn24(target, unit, "A02", 4, true)
		end

		if fn14(target, target2, "A07") and not fn28(unit) and not fn11(unit) then
			fn17(target, unit, "A07", M.value(target2, "A07"), 2)
			fn15(target, target2, "A07", 6)
		end

		if fn14(target, target2, "J12") and M.control(target, unit, "J12", M.value(target2, "J12"), 8) then
			fn15(target, target2, "J12", 10)
		end

		if fn14(target, target2, "J08") and isUnitAlive(unit) and not fn11(unit) and fn24(target, unit, "J08", 12) and not fn16(target, unit, "J08") then
			fn17(target, unit, "J08", 1, 3, target2)
			fn15(target, target2, "J08", M.value(target2, "J08"))
			fn24(target, unit, "J08", 12, true)
		end

		if fn14(target, target2, "H05") and (v1.travel or 0) >= 30 then
			for i3, target3 in ipairs(fn23(target, unit, 35)) do
				if target3 ~= unit and fn7(target2, target3) then
					M.extra(target, target2, target3, (target2.dmg or 0) * M.value(target2, "H05") / 100)

					v1.travel = 0

					fn15(target, target2, "H05", 7)

					break
				end
			end
		end
	elseif fn27(opts) then
		local awakeningCast = opts.awakeningCast or v1.cast

		if not awakeningCast then
			return
		end

		awakeningCast.hits[unit] = true
		awakeningCast.success = true

		if fn14(target, target2, "A13") and not awakeningCast.followup and isUnitAlive(unit) and fn7(target2, unit) and not unit.invuln and (unit._invulnT or 0) <= 0 and (target._awakeningMetric and target._awakeningMetric(target2, unit) or fn6(target2, unit)^2) <= (target2.skill and target2.skill.range or target2.distance or 120)^2 then
			awakeningCast.followup = true

			fn15(target, target2, "A13", 8)

			local v12 = M.card(target, target2, unit, (target2.dmg or 0) * M.value(target2, "A13") / 100)

			v12.asset = opts.projectile and opts.projectile.asset or target2.projectile or "Arrow"
			v12.awakeningFollowup = true
		end

		if fn14(target, target2, "A15") and opts.explosion then
			awakeningCast.radius = opts.explosionRadius or 30
			awakeningCast.explosion = {
				x = opts.impactX or unit.x,
				y = opts.impactY or unit.y,
				lane = unit.lane
			}
			awakeningCast.lastExplosion = fn5(target)
			awakeningCast.explosionAsset = opts.projectile and opts.projectile.asset
			awakeningCast.explosionScale = opts.projectile and opts.projectile.scale

			if not awakeningCast.explosionScheduled then
				awakeningCast.explosionScheduled = true

				M.schedule(target, 0.4, function()
					M.explodeAgain(target, target2, awakeningCast)
				end)
			end
		end

		M.multiHit(target, target2, awakeningCast)
	end
end

function M.onHurt(bf, unit, target, a1, opts)
	if not M.isV7(unit, bf) then
		return s4.onHurt(bf, unit, target, a1, opts)
	end

	if not bf._awakening or not target or target == unit or a1 <= 0 or not fn26(opts) or target.side == unit.side then
		return
	end

	local v1 = fn4(unit)

	v1.h01 = false
	v1.lastHurtSource = target

	if canCastSkill(unit) then
		fn30(bf, unit, "W02", 4, 4)

		if fn14(bf, unit, "D06") and a1 >= (v1.startHP or unit.maxhp or 1) * 0.1 then
			fn17(bf, unit, "D06", M.value(unit, "D06"), 2)
			fn15(bf, unit, "D06", 6)
		end

		if fn14(bf, unit, "W09") and fn6(unit, target) <= 45 and M.basicContact(bf, unit, target) and fn24(bf, target, "W09", 3) then
			fn15(bf, unit, "W09", 6)
			fn24(bf, target, "W09", 3, true)
			M.extra(bf, unit, target, (unit.dmg or 0) * M.value(unit, "W09") / 100)
		end

		if opts.basicAttack then
			if fn14(bf, unit, "J01") and isUnitAlive(target) and not fn11(target) and not target.aspdImmune then
				fn17(bf, target, "J01", M.value(unit, "J01"), 2)
				fn15(bf, unit, "J01", 6)
			end

			if M.has(unit, "S04") and fn28(target) and not fn4(target).s04Used and M.basicContact(bf, unit, target) and M.control(bf, target, "S04", M.value(unit, "S04"), 6) then
				fn4(target).s04Used = true
			end
		end

		if fn14(bf, unit, "M22") and isUnitAlive(target) then
			local list = {}

			for i2, unit2 in ipairs(bf.allies or {}) do
				if isUnitAlive(unit2) and fn4(unit2).summonOwner == unit and fn7(unit, unit2) then
					list[#list + 1] = unit2
				end
			end

			table.sort(list, function(a, b)
				return fn6(unit, a) < fn6(unit, b)
			end)

			if list[1] and not fn16(bf, list[1], "M22") then
				fn17(bf, list[1], "M22", M.value(unit, "M22"), 3, target)
				fn15(bf, unit, "M22", 6)
			end
		end
	end

	if unit.rosterIndex and not unit.isSummon and not unit.isShadowMinion and not unit.isDecoyDummy and not unit.isWoodenWatchtower and not unit._tricksterCharm then
		for i3, unit3 in ipairs(fn18(bf, unit, 45, canCastSkill)) do
			fn30(bf, unit3, "W18", 4, 5)
		end
	end
end

function M.intercept(bf, unit, a1, a2)
	if not M.isV7(unit, bf) then
		return s4.intercept(bf, unit, a1)
	end

	if not bf._awakening or not canCastSkill(unit) then
		return
	end

	local list = {}

	for i2, opts in ipairs(bf.projectiles or {}) do
		if opts.side == "enemy" and fn25(opts) and fn7(unit, opts) then
			local targetOnly = opts.targetOnly or opts.target or opts._awakeningTarget

			local function fn43(a3, a4, targetOnly2)
				local cooldown = M.value(unit, a3)

				if a4 and M.has(unit, a3) and (targetOnly2 and fn24(bf, targetOnly2, a3, cooldown) or not targetOnly2 and fn14(bf, unit, a3)) then
					list[#list + 1] = {
						p = opts,
						id = a3,
						cd = cooldown,
						beneficiary = targetOnly2,
						index = i2,
						eta = fn6(opts, targetOnly or unit) / math.max(1, math.sqrt((opts.vx or 0)^2 + (opts.vy or 0)^2))
					}
				end
			end

			fn43("W01", a1 and fn6(unit, opts) <= 40 and (targetOnly == unit or fn10(targetOnly) and ((targetOnly.x or 0) - (unit.x or 0)) * fn8(unit) < 0))
			fn43("J06", a1 and targetOnly == unit and fn6(unit, opts) <= 45)
			fn43("A11", a2 and fn6(unit, opts) <= 40)
			fn43("S10", fn10(targetOnly) and targetOnly ~= unit and fn28(targetOnly) and fn7(unit, targetOnly) and fn6(unit, targetOnly) <= 45 and fn6(unit, opts) <= 45)
			fn43("D12", targetOnly == unit and fn6(unit, opts) <= 35)
			fn43("M18", fn10(targetOnly) and targetOnly ~= unit and fn7(unit, targetOnly) and fn6(unit, targetOnly) <= 40 and targetOnly.hp <= 0.5 * targetOnly.maxhp and fn6(targetOnly, opts) <= 35, targetOnly)
		end
	end

	table.sort(list, function(a, b)
		if a.id == "M18" and b.id == "M18" then
			local v11 = a.beneficiary.hp / a.beneficiary.maxhp
			local v12 = b.beneficiary.hp / b.beneficiary.maxhp

			if v11 ~= v12 then
				return v11 < v12
			end
		end

		if a.eta ~= b.eta then
			return a.eta < b.eta
		end

		return a.index < b.index
	end)

	local v1 = false

	for i3, item2 in ipairs(list) do
		if item2.p.alive ~= false then
			local v10 = item2.id == "W01" or item2.id == "J06" or item2.id == "A11"

			if not v10 or not v1 then
				if v10 then
					v1 = true
				end

				item2.p._awakeningBlocks = item2.p._awakeningBlocks or {}

				local awakeningBlocks = item2.p._awakeningBlocks[unit]

				if v10 or not awakeningBlocks or awakeningBlocks.expires < fn5(bf) then
					item2.p._awakeningBlocks[unit] = {
						owner = unit,
						target = item2.p.targetOnly or item2.p.target or item2.p._awakeningTarget,
						id = item2.id,
						cd = item2.cd,
						beneficiary = item2.beneficiary,
						expires = fn5(bf) + (v10 and 0.85 or 0.12)
					}
				end
			end
		end
	end
end

function M.deflect(unit, opts, a1)
	if not opts or opts._awakeningDeflect then
		return false
	end

	local vx = opts.vx or 0
	local vy = opts.vy or 0
	local dist = math.sqrt(vx * vx + vy * vy)
	local v1 = vx ~= 0 and (vx > 0 and -1 or 1) or (opts.x or 0) >= (a1.x or 0) and 1 or -1

	opts.vx = v1 * math.max(115, math.min(210, dist * 0.72))
	opts.vy = -math.max(90, math.min(155, dist * 0.4))
	opts._spearCycloneDeflect = {
		dur = 0.48,
		t = 0,
		spin = v1 * 12,
		alpha = opts.alpha or 1
	}
	opts._awakeningDeflect = true
	opts._awakeningRemoved = true
	opts.visualOnly = true
	opts.basicAttack = false
	opts.didDamage = true
	opts.pierce = nil
	opts.holdSpawnPosition = nil
	opts.anchoredLaser = nil
	opts.opaqueBottomAnchor = nil
	opts.renderAboveOwner = true
	opts.life = math.max(opts.life or 0, 0.55)
	opts._awakeningBlocks = nil

	return true
end

function M.resolveInterception(unit, unit2, unit3)
	if not unit2 or not unit3 or not fn25(unit2) or unit2.side ~= "enemy" then
		return false
	end

	local v1

	for k10, v10 in pairs(unit2._awakeningBlocks or {}) do
		local owner = v10.owner

		if v10.target == unit3 and canCastSkill(owner) and fn7(owner, unit3) and v10.expires >= fn5(unit) and (v10.beneficiary and fn24(unit, v10.beneficiary, v10.id, v10.cd) or not v10.beneficiary and fn14(unit, owner, v10.id)) and (not v1 or v10.expires < v1.expires) then
			v1 = v10
		end
	end

	if not v1 then
		return false
	end

	if v1.beneficiary then
		fn24(unit, v1.beneficiary, v1.id, v1.cd, true)
	else
		fn15(unit, v1.owner, v1.id, v1.cd)
	end

	return M.deflect(unit, unit2, unit3)
end

function M.projectile(bf, opts, a1)
	local awakeningInitialized = opts and not opts._awakeningInitialized

	s4.projectile(bf, opts, a1)

	if awakeningInitialized and opts and opts.basicAttack and opts.awakeningAction and opts.awakeningAction.confused then
		opts.side = "ally"
		opts.awakeningConfused = true
		opts.targetOnly = opts.awakeningAction.target
	end

	if awakeningInitialized and opts.owner and M.isV7(opts.owner, bf) and opts.battleSkillDamage and M.has(opts.owner, "A11") then
		local awakeningCast = opts.awakeningCast

		if not awakeningCast or not awakeningCast.a11Released then
			if awakeningCast then
				awakeningCast.a11Released = true
			end

			M.intercept(bf, opts.owner, false, true)
		end
	end
end

function M.statusDuration(bf, unit, a1, a2, target)
	if not M.isModern(unit, bf) then
		return s4.statusDuration(bf, unit, a1, a2, target)
	end

	if not bf or not bf._awakening or target and target.side == unit.side then
		return a2
	end

	local v1 = not M.isV10(unit, bf)
	local v10 = (a1 == "stun" or a1 == "silence") and M.value(unit, "M01") or (a1 == "slow" or a1 == "root") and v1 and M.value(unit, "H09") or 0

	for i2, unit2 in ipairs(bf.allies or {}) do
		if canCastSkill(unit2) and fn10(unit2) and fn2(unit2) ~= fn2(unit) then
			local v11 = a1 == "stun" and "J16" or (a1 == "slow" or a1 == "root") and v1 and "M04" or nil

			if v11 and M.has(unit2, v11) and fn18(bf, unit2, 45, function(ally)
				return fn2(ally) ~= fn2(unit2)
			end)[1] == unit then
				v10 = math.max(v10, M.value(unit2, v11))
			end
		end
	end

	return a2 * (1 - v10 / 100)
end

function M.onDodge(unit, unit2, target, a1, opts)
	if not M.isV7(unit2, unit) then
		return s4.onDodge(unit, unit2, target, a1, opts)
	end

	local action = opts and (opts.awakeningAction or unit2 and fn4(unit2).action)

	if not fn26(opts) or not opts.basicAttack or not action or action.target ~= target then
		return
	end

	if M.has(unit2, "D08") then
		fn17(unit, unit2, "D08", M.value(unit2, "D08"), 4, target)
	end

	if opts.projectile and fn14(unit, unit2, "A06") then
		M.extra(unit, unit2, target, a1 * M.value(unit2, "A06") / 100)
		fn15(unit, unit2, "A06", 5)
	end
end

function M.ignoreDodge(bf, unit, a1, opts)
	if not M.isV7(unit, bf) then
		return s4.ignoreDodge(bf, unit, a1, opts)
	end

	local action = opts and (opts.awakeningAction or unit and fn4(unit).action)

	return fn26(opts) and opts.basicAttack and action and action.target == a1 and action.D08 and not action.d08Hit
end

function M.speed(bf, unit, a1)
	if not M.isV7(unit, bf) then
		return s4.speed(bf, unit, a1)
	end

	if not bf._awakening then
		return 1
	end

	local v1 = fn4(unit)
	local v10 = 0

	if v1.h01 and v1.moving then
		v10 = M.value(unit, "H01")
	end

	local v11 = fn16(bf, unit, "M20")

	if v11 and not v1.firstBasic then
		v10 = math.max(v10, v11.p)
	end

	for i2, unit2 in ipairs(bf.allies or {}) do
		if canCastSkill(unit2) and fn10(unit2) and fn4(unit2).moving and v1.moving and M.has(unit2, "H10") then
			local unit3 = fn22(bf, unit2, 45)

			if unit3 and fn4(unit3).moving and (unit2 == unit or unit3 == unit) then
				v10 = math.max(v10, M.value(unit2, "H10"))
			end
		end
	end

	local v12 = 0

	for i3, item2 in ipairs({
		"J10",
		"S05"
	}) do
		local v13 = fn16(bf, unit, item2)

		if v13 then
			v12 = math.max(v12, v13.p)
		end
	end

	local v14 = a1 or require("src.game.combat").slow_effects.movementMultiplier(unit)

	return (1 + v10 / 100) * math.min(v14, 1 - v12 / 100) / math.max(0.001, v14)
end

function M.attackSpeedMultiplier(unit, unit2, a1)
	if not M.isV7(unit2, unit) then
		return s4.attackSpeedMultiplier(unit, unit2, a1)
	end

	local v1 = 0

	for i2, item2 in ipairs({
		"J01",
		"D15"
	}) do
		local awakening = unit._awakening and fn16(unit, unit2, item2)

		if awakening then
			v1 = math.max(v1, awakening.p)
		end
	end

	return math.min(a1 or 1, 1 - v1 / 100)
end

function M.onKnockback(unit, target, target2)
	if not M.isV7(target, unit) then
		return s4.onKnockback(unit, target, target2)
	end

	if not unit._awakening or not target2 or target2.side == target.side then
		return
	end

	if fn14(unit, target2, "S05") and canCastSkill(target2) then
		local v1 = fn4(target2)

		v1.knocked = v1.knocked or {}
		v1.knocked[target] = true

		if not v1.knockQueued then
			v1.knockQueued = true

			M.schedule(unit, 0, function()
				v1.knockQueued = nil

				local list = {}

				for idx in pairs(v1.knocked) do
					list[#list + 1] = idx
				end

				v1.knocked = {}

				table.sort(list, function(a, b)
					return fn6(target2, a) < fn6(target2, b)
				end)

				for i2, unit2 in ipairs(list) do
					if isUnitAlive(unit2) and not fn11(unit2) and not unit2.slowImmune and fn24(unit, unit2, "S05", 6) and fn14(unit, target2, "S05") then
						fn17(unit, unit2, "S05", M.value(target2, "S05"), 2)
						fn24(unit, unit2, "S05", 6, true)
						fn15(unit, target2, "S05", 6)

						break
					end
				end
			end)
		end
	end

	if canCastSkill(target) and fn14(unit, target, "H13") and fn6(target, target2) <= 45 and M.basicContact(unit, target, target2) and fn24(unit, target2, "H13", 3) and M.knock(unit, target, target2, 15) then
		fn15(unit, target, "H13", M.value(target, "H13"))
		fn24(unit, target2, "H13", 3, true)
	end
end

function M.failedSkill(bf, unit, awakeningCast)
	if not M.isV7(unit, bf) then
		return s4.failedSkill(bf, unit, awakeningCast)
	end
end

function M.bleedBurst(bf, unit, target)
	if not M.isV7(unit, bf) then
		return s4.bleedBurst(bf, unit, target)
	end

	local cast = fn4(unit).cast
	local bleed = target and target._bleed

	if not cast or cast.bleedBurst or not bleed or bleed.source ~= unit or not M.has(unit, "S14") then
		return
	end

	cast.bleedBurst = true

	local tickInterval = bleed.tickInterval or 0.5
	local dur = math.max(0, math.floor(((bleed.dur or 0) - (bleed.t or 0) - (bleed.nextTick or tickInterval)) / tickInterval + 1 + 1e-06))
	local v1 = M.value(unit, "S14") / 100
	local v10 = (bleed.dmg or 0) * dur * v1

	bleed.dmg = (bleed.dmg or 0) * (1 - v1)

	M.extra(bf, unit, target, v10)
end

function M.numericShields(bf, unit)
	local list = {}
	local seen = {}

	local function fn43(guardianOathShield4, a1)
		if guardianOathShield4 and not seen[guardianOathShield4] and (guardianOathShield4[a1] or 0) > 0 then
			list[#list + 1] = {
				pool = guardianOathShield4,
				key = a1
			}
			seen[guardianOathShield4] = true
		end
	end

	for i2, item2 in ipairs({
		"_sturdyShield",
		"_solitaryOathShield",
		"_escapeCloakShield",
		"_holyBarrierShield",
		"_brokenShield",
		"_chaliceShield"
	}) do
		local guardianOathShield3 = unit[item2]

		if guardianOathShield3 and (guardianOathShield3.t or 0) > 0 then
			fn43(guardianOathShield3, "hp")
		end
	end

	if (unit._factionShieldHP or 0) > 0 then
		fn43(unit, "_factionShieldHP")
	end

	for i3, guardianOathShield in ipairs(unit._guardianOathShields or {}) do
		if (guardianOathShield.t or 0) > 0 then
			fn43(guardianOathShield, "hp")
		end
	end

	for k10, guardianOathShield2 in pairs(fn4(unit).shields or {}) do
		if guardianOathShield2.expires >= fn5(bf) then
			fn43(guardianOathShield2, "amount")
		end
	end

	return list
end

function M.shieldCapacity(bf, unit)
	local total = 0

	for i2, numericShield in ipairs(M.numericShields(bf, unit)) do
		total = total + numericShield.pool[numericShield.key]
	end

	return total
end

function M.consumeShields(bf, unit, hp, a1)
	local v1 = M.numericShields(bf, unit)
	local v10 = math.min(hp, M.shieldCapacity(bf, unit))
	local v11 = v10 * (1 + (a1 or 0) / 100)

	for i2, item2 in ipairs(v1) do
		local key = math.min(v11, item2.pool[item2.key])

		item2.pool[item2.key] = item2.pool[item2.key] - key
		v11 = v11 - key
	end

	if v10 > 0 then
		unit._factionShieldHitT = 0.35
	end

	return hp - v10
end

function M.enemyShields(bf, unit, unit2, hp, opts)
	if not M.isModern(unit, bf) then
		return hp
	end

	local v1 = not M.isV10(unit, bf) and fn26(opts) and opts.basicAttack and M.value(unit, "W17") + M.value(unit, "S11") or 0

	return M.consumeShields(bf, unit2, hp, v1)
end

function M.transferDamage(bf, unit, target, a1, opts)
	if not M.isModern(unit, bf) or not fn26(opts) or not target or target.side ~= "enemy" or not opts.basicAttack and not fn27(opts) or a1 <= 0 then
		return a1
	end

	local list = {}

	for i2, unit2 in ipairs(bf.allies or {}) do
		if fn10(unit2) and fn29(unit2) and M.has(unit2, "W06") and fn22(bf, unit2, 45) == unit then
			list[#list + 1] = unit2
		end
	end

	table.sort(list, function(a, b)
		if M.stage(a) ~= M.stage(b) then
			return M.stage(a) > M.stage(b)
		end

		if fn6(unit, a) ~= fn6(unit, b) then
			return fn6(unit, a) < fn6(unit, b)
		end

		return tostring(a.uuid or a.rosterIndex) < tostring(b.uuid or b.rosterIndex)
	end)

	local unit3 = list[1]

	if not unit3 then
		return a1
	end

	local hp = math.min(a1 * M.value(unit3, "W06") / 100, M.shieldCapacity(bf, unit3) + math.max(0, unit3.hp or 0))
	local v1 = M.consumeShields(bf, unit3, hp)

	unit3.hp = (unit3.hp or 0) - v1
	unit3._factionShieldLastHP = unit3.hp

	require("src.game.unit_abilities").guardian_oath.recordHP(unit3)

	if v1 > 0 then
		unit3.hpbarShowT = 2
		unit3.damagePopups = unit3.damagePopups or {}
		unit3.damagePopups[#unit3.damagePopups + 1] = {
			transfer = true,
			t = 0,
			dur = 0.7,
			amt = v1
		}

		if unit3.hp <= 0 and bf._awakeningDeath then
			bf._awakeningDeath(unit3)
		end
	end

	return a1 - hp
end

function M.coreExpired(bf, a1)
	local owner = a1.owner

	if not owner or not M.isV7(owner, bf) or not isUnitAlive(owner) or not fn14(bf, owner, "M11") or a1.awakeningExpired then
		return
	end

	a1.awakeningExpired = true

	local unit = {
		x = (a1.x or 0) + 16,
		y = (a1.y or 0) + 6,
		lane = owner.lane,
		_awakeningBattle = bf
	}
	local v1 = fn23(bf, unit, 35)

	if #v1 == 0 then
		return
	end

	fn15(bf, owner, "M11", 8)

	for i2 = 1, math.min(2, #v1) do
		M.extra(bf, owner, v1[i2], (owner.dmg or 0) * M.value(owner, "M11") / 100)
	end
end

function M.healTransfer(bf, unit, a1, unit2, a2)
	if not M.isModern(unit, bf) then
		return s4.healTransfer(bf, unit, a1, unit2, a2)
	end

	local cast = fn4(unit).cast
	local transfer = cast and cast.transfer

	if transfer and transfer.ring == a1 and isUnitAlive(transfer.target) and fn7(unit, transfer.target) then
		return M.heal(bf, transfer.target, a2 * M.value(unit, "M13") / 100, unit, "M13")
	end

	return 0
end

function M.healRelayTick(bf, unit, a1, target, a2)
	if not M.isModern(unit, bf) or not M.has(unit, "M13") or not isUnitAlive(target) or target.hp < target.maxhp then
		return
	end

	local skill = unit.skill
	local cast = fn4(unit).cast
	local v1 = M.isV8Family(unit, bf)

	if not cast or v1 and a1.awakeningTransferred or not v1 and cast.transfer or not skill or (skill.activeT or 0) >= (skill.dur or 3) then
		return
	end

	local target2 = fn18(bf, unit, 45, function(unit2)
		if unit2 == target or unit2.hp >= unit2.maxhp then
			return false
		end

		for i2, item2 in ipairs(a2 or {}) do
			if item2 ~= a1 and (item2.awakeningTarget == unit2 or item2.awakeningRecipient == unit2 or item2.awakeningTransfer and item2.awakeningTransfer.target == unit2) then
				return false
			end
		end

		return true
	end, true)[1]

	if target2 then
		if v1 then
			a1.awakeningTransfer = {
				target = target2
			}
		else
			cast.transfer = {
				ring = a1,
				target = target2
			}
		end

		a1.awakeningTransferred = true
	end
end

function M.sealApplied(a1, unit, unit2)
	if not a1 or not M.isV7(unit, a1) or not unit2 or unit2.side ~= "ally" then
		return
	end

	fn4(unit).alliedSeal = true
	fn4(unit).cc = true
end

function M.sealReleased(bf, unit)
	local v1 = fn4(unit)

	if not v1.alliedSeal then
		return
	end

	v1.alliedSeal = nil

	if not isUnitAlive(unit) then
		return
	end

	local v10 = fn18(bf, unit, math.huge, function(unit2)
		return canCastSkill(unit2) and M.has(unit2, "D15") and fn6(unit2, unit) <= 45 and M.basicContact(bf, unit2, unit)
	end)

	table.sort(v10, function(a, b)
		return M.value(a, "D15") > M.value(b, "D15")
	end)

	if v10[1] and fn24(bf, unit, "D15", 6) then
		fn17(bf, unit, "D15", M.value(v10[1], "D15"), 2)
		fn24(bf, unit, "D15", 6, true)
	end
end

function M.guardTarget(bf, unit, a1, a2)
	if not M.isV7(unit, bf) or a2 or not canCastSkill(unit) or fn13(unit) or unit.shotPending or fn12(unit) then
		return a1
	end

	local v1 = fn16(bf, unit, "M22")
	local summonOwner = fn4(unit).summonOwner

	if v1 and isUnitAlive(summonOwner) and isUnitAlive(v1.target) and fn7(unit, v1.target) and (not bf._awakeningValid or bf._awakeningValid(v1.target, unit, bf)) then
		return v1.target
	end

	return a1
end

function M.redirectBasic(bf, unit, a1)
	if not M.isV7(unit, bf) or not canCastSkill(unit) or fn11(unit) or not fn16(bf, unit, "J08") then
		return a1
	end

	fn4(unit).tokens.J08 = nil

	for i2, target in ipairs(fn23(bf, unit, 40)) do
		if target ~= unit and M.basicContact(bf, unit, target) and not target.invuln and (target._invulnT or 0) <= 0 then
			fn4(unit).confusedTarget = target

			return target
		end
	end

	return a1
end

function M.confusedDamage(a1, unit, opts)
	local awakeningAction = opts and (opts.awakeningAction or opts.projectile and opts.projectile.awakeningAction) or unit and fn4(unit).action

	return awakeningAction and awakeningAction.confused and not fn27(opts) and (not opts or not opts.dot and not opts.burn and not opts.poison and not opts.bleed)
end

function M.skillMetric(unit, a1, a2, a3)
	if not M.isModern(unit) then
		return s4.skillMetric(unit, a1, a2, a3)
	end

	if not M.has(unit, "D14") or not a1 then
		return a2
	end

	local v1 = (a1.x or 0) - (unit.x or 0)

	if v1 * (unit._attackFacing or unit.facing or 1) <= 0 then
		return a2
	end

	local v10 = math.max(0, math.abs(v1) - M.value(unit, "D14"))

	return math.max(0, a2 - v1 * v1 + v10 * v10)
end

function M.originalBasicType(unit, a1)
	local v1 = fn4(unit)

	if not v1.originalTypeBound then
		v1.originalMelee = not a1
		v1.originalTypeBound = true
	end
end

function M.basicBox(unit, a1, a2, a3, a4)
	if not M.isModern(unit) or not M.has(unit, "W15") then
		return a1, a2, a3, a4
	end

	local v1 = 1 + M.value(unit, "W15") / 100
	local v10 = (a1 + a3) / 2
	local v11 = (a2 + a4) / 2

	return v10 + (a1 - v10) * v1, v11 + (a2 - v11) * v1, v10 + (a3 - v10) * v1, v11 + (a4 - v11) * v1
end

function M.basicVisual(unit, a1, a2, a3, a4)
	if not M.isModern(unit) or not M.has(unit, "W15") or not unit.anim or unit.anim.name ~= "attack" or fn12(unit) then
		return a1, a2, a3, a4
	end

	local v1 = 1 + M.value(unit, "W15") / 100

	return (unit.x or 0) + (a1 - (unit.x or 0)) * v1, (unit.y or 0) + (a2 - (unit.y or 0)) * v1, a3 * v1, a4 * v1
end

local s5 = {}

for k5, v5 in pairs(M) do
	if type(v5) == "function" then
		s5[k5] = v5
	end
end

M.valuesV8 = {
	W01 = {
		15,
		20,
		25,
		28,
		30
	},
	W02 = {
		8,
		12,
		16,
		18,
		20
	},
	W03 = {
		12,
		18,
		24,
		27,
		30
	},
	W04 = {
		10,
		15,
		20,
		23,
		25
	},
	W05 = {
		8,
		12,
		16,
		18,
		20
	},
	W06 = {
		12,
		18,
		24,
		27,
		30
	},
	W09 = {
		8,
		12,
		16,
		18,
		20
	},
	W10 = {
		8,
		10,
		12,
		14,
		16
	},
	W11 = {
		10,
		14,
		18,
		21,
		24
	},
	W12 = {
		10,
		14,
		18,
		21,
		24
	},
	W13 = {
		10,
		15,
		20,
		23,
		25
	},
	W14 = {
		15,
		20,
		25,
		28,
		30
	},
	W15 = {
		12,
		18,
		24,
		27,
		30
	},
	W16 = {
		20,
		25,
		30,
		35,
		40
	},
	W17 = {
		25,
		35,
		45,
		50,
		55
	},
	W18 = {
		10,
		14,
		18,
		20,
		22
	},
	A01 = {
		8,
		12,
		16,
		18,
		20
	},
	A02 = {
		16,
		22,
		28,
		32,
		36
	},
	A04 = {
		8,
		12,
		16,
		18,
		20
	},
	A05 = {
		10,
		15,
		20,
		23,
		25
	},
	A07 = {
		8,
		12,
		16,
		18,
		20
	},
	A08 = {
		15,
		20,
		25,
		28,
		30
	},
	A09 = {
		30,
		35,
		40,
		45,
		50
	},
	A11 = {
		30,
		40,
		50,
		55,
		60
	},
	A12 = {
		10,
		15,
		20,
		23,
		25
	},
	A13 = {
		20,
		30,
		40,
		45,
		50
	},
	A14 = {
		8,
		12,
		16,
		18,
		20
	},
	A15 = {
		15,
		20,
		25,
		30,
		35
	},
	S01 = {
		8,
		12,
		16,
		18,
		20
	},
	S03 = {
		8,
		12,
		16,
		18,
		20
	},
	S04 = {
		20,
		30,
		40,
		45,
		50
	},
	S05 = {
		10,
		15,
		20,
		23,
		25
	},
	S06 = {
		10,
		15,
		20,
		23,
		25
	},
	S07 = {
		10,
		14,
		18,
		21,
		24
	},
	S08 = {
		6,
		9,
		12,
		14,
		16
	},
	S09 = {
		8,
		12,
		16,
		18,
		20
	},
	S10 = {
		12,
		18,
		24,
		27,
		30
	},
	S11 = {
		20,
		30,
		40,
		45,
		50
	},
	S12 = {
		8,
		12,
		16,
		18,
		20
	},
	S13 = {
		25,
		35,
		45,
		50,
		55
	},
	S14 = {
		5,
		10,
		15,
		18,
		20
	},
	S15 = {
		40,
		60,
		80,
		90,
		100
	},
	M01 = {
		10,
		15,
		20,
		23,
		25
	},
	M02 = {
		8,
		12,
		16,
		18,
		20
	},
	M03 = {
		8,
		12,
		16,
		18,
		20
	},
	M04 = {
		15,
		22,
		30,
		34,
		38
	},
	M05 = {
		6,
		9,
		12,
		14,
		16
	},
	M06 = {
		5,
		8,
		11,
		13,
		15
	},
	M08 = {
		20,
		25,
		30,
		35,
		40
	},
	M10 = {
		3,
		4,
		5,
		6,
		7
	},
	M11 = {
		15,
		20,
		25,
		28,
		30
	},
	M12 = {
		6,
		9,
		12,
		14,
		16
	},
	M13 = {
		60,
		70,
		80,
		90,
		100
	},
	M14 = {
		15,
		20,
		25,
		28,
		30
	},
	M15 = {
		25,
		30,
		35,
		40,
		45
	},
	M16 = {
		12,
		18,
		24,
		27,
		30
	},
	M17 = {
		6,
		9,
		12,
		14,
		16
	},
	M18 = {
		-20,
		-17,
		-15,
		-12,
		-10
	},
	M19 = {
		8,
		12,
		16,
		18,
		20
	},
	M20 = {
		20,
		30,
		40,
		45,
		50
	},
	M22 = {
		6,
		9,
		12,
		14,
		16
	},
	M23 = {
		10,
		14,
		18,
		21,
		24
	},
	M24 = {
		8,
		12,
		16,
		18,
		20
	},
	H01 = {
		20,
		30,
		40,
		45,
		50
	},
	H02 = {
		4,
		6,
		8,
		9,
		10
	},
	H03 = {
		8,
		12,
		16,
		18,
		20
	},
	H04 = {
		10,
		15,
		20,
		23,
		25
	},
	H05 = {
		10,
		15,
		20,
		23,
		25
	},
	H07 = {
		8,
		12,
		16,
		18,
		20
	},
	H08 = {
		10,
		15,
		20,
		23,
		25
	},
	H09 = {
		20,
		30,
		40,
		45,
		50
	},
	H10 = {
		15,
		22,
		30,
		34,
		38
	},
	H11 = {
		10,
		15,
		20,
		23,
		25
	},
	H12 = {
		6,
		9,
		12,
		14,
		16
	},
	H13 = {
		15,
		22,
		30,
		34,
		38
	},
	H14 = {
		9,
		8,
		7,
		6,
		5
	},
	H15 = {
		6,
		9,
		12,
		14,
		16
	},
	D01 = {
		2,
		3,
		4,
		4.5,
		5
	},
	D02 = {
		15,
		20,
		25,
		28,
		30
	},
	D03 = {
		8,
		12,
		16,
		18,
		20
	},
	D04 = {
		8,
		12,
		16,
		18,
		20
	},
	D05 = {
		8,
		12,
		16,
		18,
		20
	},
	D06 = {
		10,
		15,
		20,
		23,
		25
	},
	D08 = {
		15,
		20,
		25,
		28,
		30
	},
	D10 = {
		8,
		12,
		16,
		18,
		20
	},
	D11 = {
		6,
		9,
		12,
		14,
		16
	},
	D12 = {
		12,
		18,
		24,
		27,
		30
	},
	D13 = {
		10,
		15,
		20,
		23,
		25
	},
	D14 = {
		10,
		14,
		18,
		22,
		25
	},
	D15 = {
		5,
		7,
		9,
		10,
		12
	},
	J01 = {
		6,
		9,
		12,
		14,
		16
	},
	J02 = {
		5,
		7,
		9,
		10,
		12
	},
	J04 = {
		5,
		7,
		10,
		12,
		15
	},
	J05 = {
		10,
		15,
		20,
		23,
		25
	},
	J06 = {
		6,
		9,
		12,
		14,
		16
	},
	J07 = {
		15,
		20,
		25,
		28,
		30
	},
	J08 = {
		60,
		70,
		80,
		90,
		100
	},
	J09 = {
		10,
		15,
		20,
		23,
		25
	},
	J10 = {
		15,
		20,
		25,
		28,
		30
	},
	J11 = {
		40,
		60,
		80,
		90,
		100
	},
	J12 = {
		30,
		45,
		60,
		70,
		80
	},
	J13 = {
		20,
		35,
		50,
		65,
		80
	},
	J14 = {
		30,
		40,
		50,
		55,
		60
	},
	J15 = {
		8,
		11,
		14,
		16,
		18
	},
	J16 = {
		10,
		15,
		20,
		23,
		25
	}
}

local function fn31(opts)
	return opts and (opts.basicAttack or opts.battleSkillDamage or opts.skillDamage or opts.skillAttack or opts.skillBig) and not opts.awakeningDamage and not opts.indirect and not opts.itemDamage and not opts.imprintDamage and not opts.crossfireAttack and not opts.dot and not opts.burn and not opts.bleed and not opts.poison and not opts.selfDamage and not opts.reflected and not opts.execution and not opts.fixedDamage
end

local function fn32(opts)
	return opts and (opts.battleSkillDamage or opts.skillDamage or opts.skillAttack or opts.skillBig)
end

local function fn33(unit)
	if not unit then
		return false
	end

	if fn4(unit).originalMelee ~= nil then
		return fn4(unit).originalMelee
	end

	return not unit.isRanged and unit.role ~= "archer" and not ((unit.distance or 0) >= 100)
end

local function fn34(opts)
	local projectile = opts and opts.projectile

	return projectile and not projectile.anchoredLaser and not projectile.laser and projectile.kind ~= "laser" and not projectile.beam and not projectile.groundEffect and not opts.groundEffect
end

local function fn35(unit, unit2)
	return isUnitAlive(unit) and isUnitAlive(unit2) and fn9(unit) == unit2 and fn7(unit, unit2) and (fn13(unit) or unit.shotPending or fn12(unit) or unit._awakening and not unit._awakening.moving and fn6(unit, unit2) <= (unit.distance or 50) + 1 + (unit.side == "ally" and M.value(unit, "A08") + require("src.game.combat").anchored_stance.bonus(unit) or 0))
end

local function fn36(unit)
	return M.ownShield(unit) or unit.skill and unit.skill.kind == "CrushingCounter" and unit.skill.state == "active" and unit.skill.counterCast and unit.anim and unit.anim.frame == 3 or unit._ironwallChallengeBlocking or (unit.guardianChallengeDR or 0) > 0 or unit.guardbladeDR and (unit.guardbladeDR.dur or 0) > 0 and (unit.guardbladeDR.source == nil or unit.guardbladeDR.source == unit) or unit.skill and (unit.skill.kind == "ShieldWall" or unit.skill.kind == "CounterStance" or unit.skill.kind == "HolyBarrier") and fn12(unit)
end

local function fn37(bf, unit)
	for i2, item2 in ipairs(fn23(bf, unit, 40)) do
		if item2 ~= unit then
			return false
		end
	end

	return true
end

local function fn38(target, a1, a2, unit)
	local v1 = fn4(target)

	v1.charges = v1.charges or {}

	local charges = v1.charges[a1] or {
		sources = {}
	}

	v1.charges[a1] = charges
	charges.sources[unit or target] = a2
end

local function fn39(target, a1)
	local v1 = fn4(target)
	local charges = v1.charges and v1.charges[a1]

	if v1.charges then
		v1.charges[a1] = nil
	end

	local v11 = 0
	local v12

	for unit, v10 in pairs(charges and charges.sources or {}) do
		if isUnitAlive(unit) and v11 < v10 then
			v11, v12 = v10, unit
		end
	end

	return v11, v12
end

local function fn40(unit, opts)
	return unit and (fn32(opts) and (opts.awakeningCast or fn4(unit).cast) or opts.awakeningAction or fn4(unit).action)
end

function M.beginBattle(bf)
	s5.beginBattle(bf)

	if not M.isV8Family(nil, bf) then
		return
	end

	bf._awakening.budget = {}

	for i2, ally in ipairs(bf.allies or {}) do
		if M.has(ally, "J15") then
			local unit = fn18(bf, ally, 45, function(ally2)
				return fn2(ally2) ~= fn2(ally)
			end)[1]

			if unit then
				M.shield(bf, unit, "J15", fn4(unit).startHP * M.value(ally, "J15") / 100, nil, ally)
			end
		end
	end
end

function M.heal(bf, unit, a1, unit2, a2)
	if not M.isV8Family(unit, bf) then
		return s5.heal(bf, unit, a1, unit2, a2)
	end

	if not isUnitAlive(unit) then
		return 0
	end

	local maxhp = math.max(0, math.min(a1 or 0, (unit.maxhp or 0) - (unit.hp or 0)))

	unit.hp = unit.hp + maxhp

	require("src.game.combat").battle_meter.healed(unit2, maxhp, nil, a2 and "awakening:" .. a2 or "awakening", unit)

	return maxhp
end

function M.shield(unit, unit2, a1, a2, a3, a4)
	if not M.isV8Family(unit2, unit) then
		return s5.shield(unit, unit2, a1, a2, a3, a4)
	end

	if not isUnitAlive(unit2) then
		return 0
	end

	local v1 = fn4(unit2)

	v1.shields = v1.shields or {}

	local v10 = v1.shields[a1] and v1.shields[a1].expires >= fn5(unit) and v1.shields[a1].amount or 0

	if a2 < v10 then
		a4 = v1.shields[a1].by
	end

	v1.shields[a1] = {
		amount = math.max(v10, a2),
		expires = M.isV10(unit2) and a3 and fn5(unit) + a3 or math.huge,
		by = a4
	}

	return math.max(0, a2 - v10)
end

function M.skillBegin(unit)
	if not M.isV8Family(unit) then
		return s5.skillBegin(unit)
	end

	local awakeningBattle = unit and unit._awakeningBattle

	if not awakeningBattle then
		return
	end

	local v1 = fn4(unit)

	if v1.cast and v1.cast.skill == unit.skill and not v1.cast.finished and fn12(unit) then
		return
	end

	if v1.action and not v1.action.released then
		v1.action.finished = true
		v1.action.cancelled = true
	end

	if v1.cast and not v1.cast.effectsFinished then
		v1.casts = v1.casts or {}
		v1.casts[#v1.casts + 1] = v1.cast
		v1.cast.finished = true
	end

	v1.castSerial = (v1.castSerial or 0) + 1

	local v10 = {}

	for i2, ally in ipairs(fn18(awakeningBattle, unit, 40, function(ally2)
		return fn2(ally2) ~= fn2(unit)
	end)) do
		v10[fn2(ally)] = true
	end

	local count = 0

	for idx in pairs(v10) do
		count = count + 1
	end

	v1.cast = {
		credit = 0,
		at = fn5(awakeningBattle),
		id = v1.castSerial,
		skill = unit.skill,
		hits = {},
		target = fn9(unit),
		symbolBonus = math.min(3, count) * M.value(unit, "M10")
	}

	M.damageActionStart(unit, v1.cast, true)
end

function M.damageActionStart(target, a1, damage, a2)
	if not M.isV8Family(target) or not a1 or a1.weaknessBound then
		return
	end

	if a2 == nil then
		a2 = not damage or target.side == "enemy" or require("src.data.skill").isAttackSkillKind(target.skill and target.skill.kind)
	end

	if not a2 then
		return
	end

	a1.weaknessBound = true
	a1.J02, a1.J02Owner = fn39(target, "J02")

	if damage then
		a1.M12, a1.M12Owner = fn39(target, "M12")
	end
end

function M.enemySkillBegin(unit, unit2)
	if not M.isV8Family(unit2, unit) then
		return s5.enemySkillBegin(unit, unit2)
	end

	if not unit._awakening or not unit2 then
		return
	end

	local v1 = fn4(unit2)

	if v1.cast and v1.cast.enemyActiveSeen and not v1.cast.finished and fn12(unit2) then
		return
	end

	v1.cast = {
		at = fn5(unit),
		hits = {},
		target = fn9(unit2),
		enemyActiveSeen = fn12(unit2)
	}

	local summonPending = unit2._summonPending or unit2._batSummonCasting or unit2._howlPending or unit2._berserkPending or unit2._berserkAuraPending or unit2._archRageCasting or unit2._huntingCommandCasting or unit2._lizardWarlordRoarCasting

	M.damageActionStart(unit2, v1.cast, true, not summonPending and unit2._awakeningNonDamagingCast ~= true)
end

function M.basicStart(unit, unit2, target)
	if not M.isV8Family(unit2, unit) then
		return s5.basicStart(unit, unit2, target)
	end

	if not unit or not unit._awakening or not unit2 or unit2._crossfireAttackMotion then
		return
	end

	local v1 = fn4(unit2)

	if v1.action and not v1.action.finished then
		local action = v1.action
		local v10 = false

		for idx in pairs(action.projectiles or {}) do
			if idx.alive ~= false then
				v10 = true
			end
		end

		if action.released and not v10 then
			M.finishBasic(unit, unit2, action)
		else
			v1.actions = v1.actions or {}
			v1.actions[#v1.actions + 1] = action
		end
	end

	v1.serial = (v1.serial or 0) + 1
	v1.target = target

	if v1.focusTarget ~= target or not isUnitAlive(target) then
		v1.focusCount = 0
		v1.focusTarget = target
	end

	local v11 = {
		bonus = 0,
		id = v1.serial,
		target = target,
		at = fn5(unit),
		hits = {},
		focus = math.min(5, v1.focusCount or 0),
		travel = (v1.travel or 0) >= 30
	}

	if v11.travel and M.has(unit2, "H05") then
		v1.travel = 0
	end

	v11.targetMoving = M.isV10(unit2, unit) and target and fn4(target).groundMoving == true
	v1.action = v11
	v11.h13Targets = {}

	for i2, item2 in ipairs(fn23(unit, unit2, math.huge)) do
		if not (v1.firstEnemies or {})[item2] then
			v11.h13Targets[item2] = true
		end
	end

	v11.h13 = v11.h13Targets[target]

	if v1.redirect and v1.redirect.target == target then
		v11.confused = true
		v11.confusedPercent = v1.redirect.p
		v1.redirect = nil
	end

	M.damageActionStart(unit2, v11, false)
end

function M.basicRelease(unit, target)
	if not M.isV8Family(target, unit) then
		return s5.basicRelease(unit, target)
	end

	if not target or not unit._awakening then
		return
	end

	local action = fn4(target).action

	if not action or action.released then
		return
	end

	fn4(target).firstBasic = true
	fn4(target).h01 = false
	action.released = true

	if M.isV10(target, unit) then
		action.a27 = fn4(target).a27
		fn4(target).a27 = nil
	end

	action.bonus = fn39(target, "W02")
	action.s13 = fn39(target, "S13")
	action.crowded = #fn23(unit, target, 40) >= 2
	action.alone = not fn18(unit, target, 40)[1]
end

function M.basicTargets(bf, unit, a1, a2, a3)
	if not M.isV8Family(unit, bf) then
		return
	end

	local action = fn4(unit).action

	if not action then
		return
	end

	action.nativeTargets = a1
	action.capacity = a2 or 1
	action.contains = a3
	action.targetCount = #a1
end

function M.basicBonus(bf, unit, unit2, awakeningAction)
	if not M.isV8Family(unit, bf) then
		return s5.basicBonus(bf, unit, unit2, awakeningAction)
	end

	if not unit or not unit2 then
		return 0
	end

	awakeningAction = awakeningAction or {}

	local bonus = awakeningAction.bonus or 0
	local v1 = fn6(unit, unit2)
	local v10 = (unit2.hp or 0) / math.max(1, unit2.maxhp or 1)

	local function fn43(a1, a2)
		if a2 then
			bonus = bonus + M.value(unit, a1)
		end
	end

	fn43("W04", awakeningAction.crowded)
	fn43("W05", (awakeningAction.targetCount or 1) == 1)
	fn43("W12", v10 <= 0.3)

	if not M.isV10(unit) and M.has(unit, "W18") then
		bonus = bonus - 10
	end

	fn43("A01", v1 >= 100)
	fn43("A02", v1 <= 45)
	fn43("A05", awakeningAction.alone)
	fn43("A09", true)

	for i2, unit3 in ipairs(fn18(bf, unit, math.huge)) do
		if fn35(unit3, unit2) then
			fn43("A04", true)

			break
		end
	end

	fn43("S01", v1 > 45)
	fn43("S03", fn21(bf, unit, 45))
	fn43("S07", v10 >= 0.7)
	fn43("H04", not fn33(unit2))
	fn43("H07", fn18(bf, unit, 40)[1])
	fn43("H08", fn4(unit2).groundMoving or M.isV10(unit, bf) and awakeningAction.target == unit2 and awakeningAction.targetMoving)
	fn43("H13", awakeningAction.h13Targets and awakeningAction.h13Targets[unit2] or not awakeningAction.h13Targets and awakeningAction.h13 and awakeningAction.target == unit2)
	fn43("D02", fn12(unit2))
	fn43("D03", fn37(bf, unit2))
	fn43("D05", fn35(unit2, unit))
	fn43("D08", true)

	if awakeningAction.target == unit2 then
		bonus = bonus + (awakeningAction.focus or 0) * M.value(unit, "D01")
	end

	local v11 = {
		M06 = 0,
		W18 = 0
	}

	for i3, unit4 in ipairs(bf.allies or {}) do
		if fn10(unit4) and canCastSkill(unit4) then
			if M.has(unit4, "M06") and fn18(bf, unit4, 45, function(unit5)
				return fn2(unit5) ~= fn2(unit4) and fn33(unit5)
			end)[1] == unit then
				v11.M06 = math.max(v11.M06, M.value(unit4, "M06"))
			end

			if M.has(unit4, "W18") and fn22(bf, unit4, 45) == unit then
				v11.W18 = math.max(v11.W18, M.value(unit4, "W18"))
			end
		end
	end

	bonus = bonus + v11.M06 + v11.W18

	if unit._tricksterCharm and isUnitAlive(fn4(unit).charmOwner) then
		bonus = bonus + M.value(fn4(unit).charmOwner, "J09")
	end

	local summonOwner = fn4(unit).summonOwner

	if isUnitAlive(summonOwner) and M.emergencyGuard(bf, unit, nil, false) == unit2 then
		bonus = bonus + M.value(summonOwner, "M22")
	end

	return bonus / 100
end

function M.basicRange(bf, unit, damage, distance, a1)
	if not M.isV8Family(unit, bf) then
		return s5.basicRange(bf, unit, damage, distance, a1)
	end

	if not bf or not unit then
		return distance
	end

	local v1 = distance * M.value(unit, "W15") / 100 + M.value(unit, "A08")

	if (M.value(unit, "S09") > 0 or M.value(unit, "J05") > 0) and fn21(bf, unit, 45) then
		v1 = v1 + M.value(unit, "S09") + M.value(unit, "J05")
	end

	local v10 = 0

	if unit.side == "enemy" and not fn33(unit) then
		for i2, unit2 in ipairs(bf.allies or {}) do
			if M.has(unit2, "A07") and fn10(unit2) and canCastSkill(unit2) and fn35(unit2, unit) then
				v10 = math.max(v10, M.value(unit2, "A07"))
			end
		end
	end

	return (v10 > 0 and math.max(55, distance - v10) or distance) + v1
end

function M.beforeDamage(target, unit, damage, a1, opts)
	if not M.isV8Family(unit, target) then
		return s5.beforeDamage(target, unit, damage, a1, opts)
	end

	if not target._awakening or not unit or not fn31(opts) then
		return a1
	end

	require("src.game.unit_abilities").spell_echo.record(target, unit, damage, a1, opts)

	local total = 0

	if opts.basicAttack then
		M.basicRelease(target, unit)

		total = M.basicBonus(target, unit, damage, opts.awakeningAction or fn4(unit).action) * 100
	elseif fn32(opts) then
		local awakeningCast = opts.awakeningCast or fn4(unit).cast

		total = (awakeningCast and awakeningCast.symbolBonus or 0) + M.value(unit, "A14") + M.skillBonus(unit, damage, opts)

		if not M.isV10(unit) and M.has(unit, "M08") then
			total = total - 10
		end

		if not M.isV10(unit) and M.has(unit, "D08") then
			total = total - 20
		end

		if opts.cycloneFinal then
			total = total + M.value(unit, "S15")
		end
	end

	local v1 = 0

	for unit2, v10 in pairs(fn4(damage).seals or {}) do
		if isUnitAlive(unit2) and (v10.expires or math.huge) > fn5(target) and (v10.silence and (damage._condemningSealT or 0) > 0 or v10.freeze and (damage._frostSpikeFreezeT or 0) > 0) then
			v1 = math.max(v1, M.value(unit2, "D15"))
		end
	end

	return a1 * math.max(0, 1 + (total + v1) / 100)
end

function M.splitDamage(bf, target, damage, a1, opts)
	if M.isV8Family(target, bf) then
		return a1
	end

	return s5.splitDamage(bf, target, damage, a1, opts)
end

function M.damageReduction(bf, unit, unit2, opts)
	if not M.isV8Family(unit, bf) then
		return s5.damageReduction(bf, unit, unit2, opts)
	end

	opts = opts or {}

	if not unit2 and not opts.dot and not opts.burn and not opts.poison and not opts.bleed or unit2 == unit or opts.awakeningDamage or opts.indirect or opts.selfDamage or opts.reflected or opts.execution or opts.fixedDamage then
		return 1
	end

	local v1 = {}

	local function fn43(a1, a2)
		v1[a1] = math.max(v1[a1] or 0, a2 or M.value(unit, a1))
	end

	local dot = opts.dot or opts.burn or opts.poison or opts.bleed
	local area_damage = opts.area_damage or opts.aoe or opts.areaDamage or opts.explosion
	local v13 = fn34(opts)
	local beam = not v13 and not opts.groundEffect and not opts.beam and fn33(unit2)
	local v14 = fn40(unit2, opts)
	local v15 = fn4(unit)

	if dot then
		if opts.burn or opts.poison or opts.bleed or opts.dotKind == "burn" or opts.dotKind == "poison" or opts.dotKind == "bleed" then
			fn43("J07")

			for i2, unit3 in ipairs(bf.allies or {}) do
				if canCastSkill(unit3) and fn10(unit3) and M.has(unit3, "M16") and fn18(bf, unit3, 40, function(unit8)
					return (unit8.hp or 0) < (unit8.maxhp or 0)
				end, true)[1] == unit then
					fn43("M16", M.value(unit3, "M16"))
				end
			end
		end
	elseif fn31(opts) then
		if v13 then
			if fn19(unit, unit2) then
				fn43("W01")
			end

			if fn21(bf, unit, 45) then
				fn43("M02")
			end

			fn43("M05")
			fn43("D12")
		elseif not M.isV10(unit) and beam and M.has(unit, "D12") then
			v1.meleeRisk = -5
		end

		if #fn23(bf, unit, 40) >= 2 then
			fn43("W11")
		end

		if fn22(bf, unit, 45) then
			fn43("H03")

			if beam then
				fn43("D11")
			end
		end

		if v15.moving and canCastSkill(unit) then
			fn43("H02")
		end

		if fn37(bf, unit2) then
			fn43("D10")
		end

		if area_damage and not fn18(bf, unit, 40)[1] then
			fn43("A12")
		end

		if beam and M.has(unit, "S04") then
			v15.firstMelee = v15.firstMelee or {}

			if v14 then
				v14.s04 = v14.s04 or {}

				if v14.s04[unit] == nil then
					v14.s04[unit] = not v15.firstMelee[unit2]
				end
			end

			if v14 and v14.s04[unit] or not v14 and not v15.firstMelee[unit2] then
				fn43("S04")
			end
		end

		if M.has(unit, "D06") then
			if v14 then
				v14.impactGuard = v14.impactGuard or {}
			end

			local impactGuard = v14 and v14.impactGuard[unit]

			if impactGuard == nil then
				impactGuard = (opts.nativeActionDamage or opts.awakeningPreDefenseDamage or 0) >= (v15.startHP or unit.maxhp or 1) * 0.1

				if v14 then
					v14.impactGuard[unit] = impactGuard
				end
			end

			if impactGuard then
				fn43("D06")
			end
		end

		if v14 then
			if not v14.J02Owner or isUnitAlive(v14.J02Owner) then
				fn43("J02", v14.J02 or 0)
			end

			if fn32(opts) and (not v14.M12Owner or isUnitAlive(v14.M12Owner)) then
				fn43("M12", v14.M12 or 0)
			end
		end

		local summonOwner = v15.summonOwner

		if isUnitAlive(summonOwner) and #fn23(bf, unit, 40) >= 2 then
			fn43("M23", M.value(summonOwner, "M23"))
		end

		for i3, unit4 in ipairs(bf.allies or {}) do
			if isUnitAlive(unit4) and fn4(unit4).summonOwner == unit and fn7(unit, unit4) and fn6(unit, unit4) <= 45 then
				fn43("M24")

				break
			end
		end

		if unit._tricksterCharm and isUnitAlive(v15.charmOwner) then
			fn43("J10", M.value(v15.charmOwner, "J10"))
		end

		if area_damage then
			for unit5, v10 in pairs(unit._victorySignalBuffs or {}) do
				if (v10.t or 0) > 0 then
					fn43("H12", M.value(unit5, "H12"))
				end
			end
		end

		for i4, unit6 in ipairs(bf.allies or {}) do
			if canCastSkill(unit6) and fn10(unit6) then
				if v13 and M.has(unit6, "W03") and fn22(bf, unit6, 45) == unit then
					fn43("W03", M.value(unit6, "W03"))
				end

				if M.has(unit6, "W13") and fn36(unit6) and fn22(bf, unit6, 45) == unit then
					fn43("W13", M.value(unit6, "W13"))
				end

				if beam and M.has(unit6, "S08") and fn22(bf, unit6, 45) == unit then
					fn43("S08", M.value(unit6, "S08"))
				end

				if v13 and M.has(unit6, "S10") and fn18(bf, unit6, 45, fn33)[1] == unit then
					fn43("S10", M.value(unit6, "S10"))
				end

				if fn32(opts) and M.has(unit6, "M03") and fn18(bf, unit6, 45)[1] == unit then
					fn43("M03", M.value(unit6, "M03"))
				end

				if v13 and M.has(unit6, "H15") then
					local v16 = fn18(bf, unit6, 40, fn33)[1]

					if v16 and (unit6 == unit or v16 == unit) then
						fn43("H15", M.value(unit6, "H15"))
					end
				end

				if area_damage and M.has(unit6, "M17") then
					local areaGuard = v14 and v14.areaGuard and v14.areaGuard[unit6]

					if not areaGuard then
						areaGuard = fn18(bf, unit6, 40)

						if v14 then
							v14.areaGuard = v14.areaGuard or {}
							v14.areaGuard[unit6] = areaGuard
						end
					end

					if areaGuard[1] == unit or areaGuard[2] == unit then
						fn43("M17", M.value(unit6, "M17"))
					end
				end
			end
		end
	end

	if M.isV10(unit, bf) and fn31(opts) then
		if require("src.game.unit_abilities").spear_cyclone.active(unit) then
			fn43("S18", M.param(unit, "S18", "direct_damage_reduction_pct"))
		end

		if require("src.game.unit_abilities").spectral_rush.wraith(unit) then
			fn43("S23", M.param(unit, "S23", "native_spectral_direct_dr_pct"))
		end

		if require("src.game.unit_abilities").lance_extension.extended(unit) then
			fn43("S27", M.param(unit, "S27", "native_lance_direct_dr_pct"))
		end

		if opts.basicAttack then
			for unit7, v11 in pairs(fn4(unit2).seals or {}) do
				if isUnitAlive(unit7) and v11.silence and (v11.expires or math.huge) > fn5(bf) and (unit2._condemningSealT or 0) > 0 then
					fn43("D16", M.param(unit7, "D16", "silenced_enemy_basic_damage_reduction_pct"))
				end
			end
		end
	end

	local total = 0

	for k10, v12 in pairs(v1) do
		total = total + v12
	end

	v15.directReduction = not dot and math.min(40, total) or v15.directReduction

	return math.max(0.6, 1 - total / 100)
end

function M.impactSnapshot(bf, unit, a1, a2)
	if not M.isV8Family(unit, bf) or not a1 then
		return
	end

	a1.awakeningHPBefore = unit.hp or 0
	a1.awakeningShieldBefore = M.shieldCapacity(bf, unit)

	if a2 then
		a1.awakeningPreDefenseDamage = a2

		if a1.nativeActionHitCount then
			a1.nativeActionDamage = a2 * a1.nativeActionHitCount
		end
	end
end

function M.actualLoss(bf, target, a1, opts)
	if not M.isV8Family(target, bf) or not opts or opts.awakeningHPBefore == nil then
		return a1
	end

	return math.min(math.max(0, a1), math.max(0, opts.awakeningHPBefore or 0)) + math.max(0, (opts.awakeningShieldBefore or 0) - M.shieldCapacity(bf, target))
end

function M.onHurt(unit, target, target2, a1, opts)
	if not M.isV8Family(target, unit) then
		return s5.onHurt(unit, target, target2, a1, opts)
	end

	a1 = M.actualLoss(unit, target, a1, opts)

	if not unit._awakening or not target2 or target2 == target or target2.side == target.side or a1 <= 0 then
		return
	end

	local v1 = fn4(target)

	v1.combatHurt = true

	if not fn31(opts) then
		return
	end

	v1.h01 = false
	v1.lastHurtSource = target2

	if not isUnitAlive(target) then
		return
	end

	if M.has(target, "W02") then
		fn38(target, "W02", M.value(target, "W02"))
	end

	if M.has(target, "W09") then
		M.extra(unit, target, target2, a1 * M.value(target, "W09") / 100)
	end

	if fn34(opts) and M.has(target, "J06") then
		M.extra(unit, target, target2, a1 * M.value(target, "J06") / 100)
	end

	if M.has(target, "S04") and fn33(target2) and not fn34(opts) and not opts.groundEffect and not opts.beam then
		v1.firstMelee = v1.firstMelee or {}

		if not v1.firstMelee[target2] then
			v1.firstMelee[target2] = true

			M.knock(unit, target, target2, 15)
		end
	end
end

function M.projectileContact(unit, opts)
	if not M.isV8Family(unit) then
		return s5.projectileContact(unit, opts)
	end

	local projectile = opts and opts.projectile

	if M.has(unit, "M05") and fn31(opts) and fn34(opts) and projectile.pierce and not projectile.bossSpecial then
		if type(projectile.pierce) == "table" then
			projectile.pierce.additionalHits = 0
		end

		projectile._awakeningStopPierce = true
		projectile.alive = false
	end
end

function M.nativeBlock(unit, unit2)
	if not M.isV8Family(unit2, unit) then
		return s5.nativeBlock(unit, unit2)
	end
end

function M.intercept(bf, unit, a1, a2)
	if not M.isV8Family(unit, bf) then
		return s5.intercept(bf, unit, a1, a2)
	end
end

function M.resolveInterception(unit, unit2, unit3)
	if M.isV8Family(unit3, unit) then
		return false
	end

	return s5.resolveInterception(unit, unit2, unit3)
end

function M.onDodge(unit, unit2, target, a1, opts)
	if not M.isV8Family(unit2, unit) then
		return s5.onDodge(unit, unit2, target, a1, opts)
	end
end

function M.ignoreDodge(bf, unit, a1, opts)
	if M.isV8Family(unit, bf) then
		return false
	end

	return s5.ignoreDodge(bf, unit, a1, opts)
end

function M.onKnockback(bf, target, a1)
	if not M.isV8Family(target, bf) then
		return s5.onKnockback(bf, target, a1)
	end
end

function M.blockKnockback(unit, unit2, target)
	if not M.isV8Family(unit2, unit) then
		return s5.blockKnockback(unit, unit2, target)
	end

	return M.has(unit2, "H02") and canCastSkill(unit2) and fn4(unit2).moving == true
end

local function fn41(bf, unit, target, damage, unit2, a1)
	local v1 = M.card(bf, unit, target, damage)

	v1.asset = a1 or unit.projectile or "Arrow"

	if type(v1.asset) ~= "string" then
		v1.asset = "Arrow"
	end

	if unit2 then
		v1.x, v1.y = unit2.x, unit2.y
	end

	return v1
end

local function fn42(bf, unit, bf2, a1, damage)
	if not M.has(unit, a1) or bf2[a1] or not bf2.contains then
		return
	end

	for i2, target in ipairs(fn23(bf, unit, math.huge)) do
		if not bf2.hits[target] and not (bf2.extras or {})[target] and bf2.contains(target) then
			bf2[a1] = true
			bf2.extras = bf2.extras or {}
			bf2.extras[target] = true

			local v1

			for idx in pairs(bf2.projectiles or {}) do
				v1 = idx.asset

				break
			end

			fn41(bf, unit, target, damage, nil, v1)

			return
		end
	end
end

function M.nativeProjectileArea(unit, a1, a2)
	if not a1 or not a2 or not a1.awakeningOrigin or not unit._awakeningProjectileContact then
		return false
	end

	local awakeningOrigin = a1.awakeningOrigin
	local vx = awakeningOrigin.vx
	local vy = awakeningOrigin.vy
	local dist = math.sqrt(vx * vx + vy * vy)

	if dist < 0.001 then
		return false
	end

	local v1 = (a2.colX or a2.x or 0) + (a2.colW or 0) * 0.5
	local v11 = (a2.colY or a2.y or 0) + (a2.colH or 0) * 0.5
	local v12 = ((v1 - awakeningOrigin.x) * vx + (v11 - awakeningOrigin.y) * vy) / dist

	if v12 < 0 or v12 > awakeningOrigin.reach then
		return false
	end

	local v13 = {}

	for k10, v10 in pairs(a1) do
		v13[k10] = v10
	end

	v13.x = awakeningOrigin.x + vx / dist * v12
	v13.y = awakeningOrigin.y + vy / dist * v12
	v13.colX = (a1.colX or a1.x) - (a1.x or 0) + v13.x
	v13.colY = (a1.colY or a1.y) - (a1.y or 0) + v13.y

	return unit._awakeningProjectileContact(v13, a2)
end

function M.skillCircle(a1, unit, unit2, a2, a3, a4)
	M.skillTargets(a1, unit, a4 or {}, a3, function(unit3)
		return fn7(unit, unit3) and fn6(unit2, unit3) <= a2
	end)
end

function M.finishBasic(bf, unit, bf2)
	if not M.isV8Family(unit, bf) then
		return s5.finishBasic(bf, unit, bf2)
	end

	if not bf2 or bf2.finished then
		return
	end

	bf2.finished = true

	if not isUnitAlive(unit) then
		return
	end

	local v1 = fn4(unit)
	local target3 = bf2.target

	if not bf2.hits[target3] then
		v1.focusCount = 0

		if bf2.travel and M.has(unit, "H05") then
			v1.travel = math.max(v1.travel or 0, 30)
		end

		return
	end

	v1.focusCount = v1.focusTarget == target3 and math.min(5, (v1.focusCount or 0) + 1) or 1
	v1.focusTarget = target3
	bf2.extras = bf2.extras or {}

	if bf2.s13 and bf2.s13 > 0 then
		M.extra(bf, unit, target3, (unit.dmg or 0) * bf2.s13 / 100)
	end

	if M.has(unit, "D04") then
		for i2, unit2 in ipairs(fn18(bf, unit, 45, fn33)) do
			if fn35(unit2, target3) then
				M.extra(bf, unit, target3, (unit.dmg or 0) * M.value(unit, "D04") / 100)

				break
			end
		end
	end

	if M.has(unit, "H05") and bf2.travel then
		for i3, target in ipairs(fn23(bf, target3, 40)) do
			if target ~= target3 and not bf2.hits[target] and fn7(unit, target) then
				fn41(bf, unit, target, (unit.dmg or 0) * M.value(unit, "H05") / 100)

				break
			end
		end
	end

	if M.has(unit, "S06") then
		for i4, unit3 in ipairs(fn23(bf, target3, math.sqrt(1450))) do
			local px, py = M.groundPoint(target3, bf)
			local px2, py2 = M.groundPoint(unit3, bf)
			local v11 = (px2 - px) * ((unit._attackFacing or unit.facing or fn8(unit)) < 0 and -1 or 1)

			if not bf2.hits[unit3] and v11 > 0 and v11 <= 35 and math.abs(py2 - py) <= 15 then
				bf2.extras[unit3] = true

				M.extra(bf, unit, unit3, (unit.dmg or 0) * M.value(unit, "S06") / 100)

				break
			end
		end
	end

	if M.has(unit, "S12") then
		for i5, target2 in ipairs(fn23(bf, unit, math.huge)) do
			local v12 = ((target2.x or 0) - (unit.x or 0)) * ((unit._attackFacing or unit.facing or fn8(unit)) < 0 and -1 or 1)

			if not bf2.hits[target2] and not bf2.extras[target2] and v12 >= 0 and v12 / math.max(0.001, fn6(unit, target2)) < math.cos(math.pi / 6) and M.basicContact(bf, unit, target2) then
				bf2.extras[target2] = true

				M.extra(bf, unit, target2, (unit.dmg or 0) * M.value(unit, "S12") / 100)

				break
			end
		end
	end

	if (bf2.capacity or 1) > 1 then
		fn42(bf, unit, bf2, "W14", (unit.dmg or 0) * M.value(unit, "W14") / 100)
	end

	for unit4, v10 in pairs(bf2.j04 or {}) do
		if isUnitAlive(v10.target) and canCastSkill(unit4) and canCastSkill(unit) and fn7(unit4, unit) and fn6(unit4, unit) <= 45 then
			fn41(bf, unit4, v10.target, v10.amount, unit, "JesterCard")
		end
	end
end

function M.finishSkill(bf, unit, bf2)
	if not bf2 or bf2.effectsFinished then
		return
	end

	bf2.effectsFinished = true

	if not isUnitAlive(unit) then
		return
	end

	if (bf2.capacity or 1) > 1 then
		fn42(bf, unit, bf2, "W14", (unit.dmg or 0) * M.value(unit, "W14") / 100)
	end

	if bf2.multiShot then
		fn42(bf, unit, bf2, "A11", M.originalShot(unit, bf2) * M.value(unit, "A11") / 100)
	end
end

function M.skillTargets(bf, unit, a1, a2, a3, a4)
	if not M.isV8Family(unit, bf) then
		return
	end

	local cast = fn4(unit).cast

	if not cast then
		return
	end

	cast.targets = a1
	cast.capacity = a2 or 1
	cast.contains = a3
	cast.multiShot = a4
end

function M.afterDamage(bf, unit, unit2, a1, opts)
	if not M.isV8Family(unit, bf) then
		return s5.afterDamage(bf, unit, unit2, a1, opts)
	end

	a1 = M.actualLoss(bf, unit2, a1, opts)

	if not bf._awakening or not unit or a1 <= 0 or not fn31(opts) then
		return
	end

	fn4(unit2).combatHurt = true
	fn4(unit2).lastHurtSource = unit

	local v1 = fn40(unit, opts)

	if not v1 or v1.confused then
		return
	end

	if opts.basicAttack and not v1.firstVictim and v1.target ~= unit2 and (not v1.target or not v1.hits[v1.target]) and not isUnitAlive(v1.target) then
		v1.target = unit2
	end

	local hits = not v1.hits[unit2]

	v1.hits[unit2] = true
	v1.success = true

	if opts.basicAttack then
		if not v1.firstVictim then
			v1.firstVictim = unit2
		end

		if fn10(unit) and v1.firstVictim == unit2 then
			v1.j04 = v1.j04 or {}

			for i2, unit3 in ipairs(bf.allies or {}) do
				if canCastSkill(unit3) and fn10(unit3) and M.has(unit3, "J04") and fn18(bf, unit3, 45, function(ally)
					return fn2(ally) ~= fn2(unit3)
				end)[1] == unit then
					local j04 = v1.j04[unit3] or {
						amount = 0,
						target = unit2
					}

					v1.j04[unit3] = j04
					j04.amount = j04.amount + a1 * M.value(unit3, "J04") / 100
				end
			end
		end

		if hits then
			local v10 = fn4(unit)

			v10.firstEnemies = v10.firstEnemies or {}
			v10.firstEnemies[unit2] = true

			if (v1.h13Targets and v1.h13Targets[unit2] or not v1.h13Targets and v1.h13 and v1.target == unit2) and M.has(unit, "H13") then
				M.knock(bf, unit, unit2, 15)
			end
		end

		if not hits or v1.target ~= unit2 then
			return
		end

		if M.has(unit, "M12") and isUnitAlive(unit2) then
			fn38(unit2, "M12", M.value(unit, "M12"), unit)
		end

		if M.has(unit, "J02") and isUnitAlive(unit2) then
			fn38(unit2, "J02", M.value(unit, "J02"), unit)
		end

		if M.has(unit, "J08") and isUnitAlive(unit2) and not fn11(unit2) and not fn4(unit2).j08Used then
			fn4(unit2).j08Used = true

			fn38(unit2, "J08", M.value(unit, "J08"), unit)
		end
	elseif fn32(opts) then
		v1.directTotals = v1.directTotals or {}
		v1.directTotals[unit2] = (v1.directTotals[unit2] or 0) + a1
		v1.nativePerTarget = math.max(v1.nativePerTarget or 0, v1.directTotals[unit2])

		if M.has(unit, "A13") and not v1.followup and isUnitAlive(unit2) then
			v1.followup = true

			fn41(bf, unit, unit2, (unit.dmg or 0) * M.value(unit, "A13") / 100, nil, opts.projectile and opts.projectile.asset)
		end

		if M.has(unit, "A15") and opts.explosion and not v1.explosion then
			v1.explosion = {
				x = opts.impactX or unit2.x,
				y = opts.impactY or unit2.y,
				lane = unit2.lane,
				_awakeningBattle = bf
			}
			v1.radius = opts.explosionRadius or 30
			v1.explosionProjectile = opts.projectile
		end
	end
end

function M.explosionStarted(bf, opts, a1)
	if not M.isV8Family(opts.owner, bf) or not opts.battleSkillDamage or not M.has(opts.owner, "A15") then
		return
	end

	local awakeningCast = opts.awakeningCast

	if not awakeningCast or awakeningCast.explosion then
		return
	end

	local bounds = a1 and a1.bounds and a1.bounds[2]

	awakeningCast.explosion = {
		x = opts.x,
		y = opts.y,
		lane = opts.owner.lane,
		_awakeningBattle = bf
	}
	awakeningCast.radius = math.min(bounds and bounds.w or 60, bounds and bounds.h or 60) * (opts.scale or 1) * 0.5
	awakeningCast.explosionProjectile = opts
end

function M.explodeAgain(bf, owner, fx)
	if not M.isV8Family(owner, bf) then
		return s5.explodeAgain(bf, owner, fx)
	end

	if not fx or fx.a15 or not fx.explosion or not isUnitAlive(owner) then
		return
	end

	fx.a15 = true

	require("src.ui.effects").awakening_combat.explosion(bf, fx.explosion, fx.explosionProjectile, math.min(40, fx.radius or 40))

	local explosion = fx.explosion
	local radius = math.min(40, fx.radius or 40)
	local list = {}
	local v1 = {}

	for i2, unit in ipairs(fn23(bf, explosion, math.huge)) do
		local v10 = fn6(explosion, unit)

		if unit.colX and unit.colY and unit.colW and unit.colH then
			local colW = math.max(unit.colX, math.min(explosion.x, unit.colX + unit.colW))
			local colH = math.max(unit.colY, math.min(explosion.y, unit.colY + unit.colH))

			v10 = math.sqrt((colW - explosion.x)^2 + (colH - explosion.y)^2)
		end

		if v10 <= radius then
			list[#list + 1] = unit
			v1[unit] = v10
		end
	end

	table.sort(list, function(a, b)
		if v1[a] ~= v1[b] then
			return v1[a] < v1[b]
		end

		return tostring(a.uuid or a._awakeningSerial or "") < tostring(b.uuid or b._awakeningSerial or "")
	end)

	for i3 = 1, math.min(2, #list) do
		M.extra(bf, owner, list[i3], (owner.dmg or 0) * M.value(owner, "A15") / 100)
	end
end

function M.projectile(unit, opts, a1)
	if not M.isV8Family(opts and opts.owner, unit) then
		return s5.projectile(unit, opts, a1)
	end

	if not unit._awakening or not opts or opts._awakeningInitialized or not opts.owner or opts.awakeningDamage then
		return
	end

	opts._awakeningInitialized = true
	opts._awakeningTarget = a1 or opts.targetOnly or opts.target or fn9(opts.owner)

	local v1 = fn4(opts.owner)

	if not opts.basicAttack then
		opts.awakeningCast = opts.awakeningCast or v1.cast
	else
		opts.awakeningAction = opts.awakeningAction or v1.action

		M.basicRelease(unit, opts.owner)

		if opts.awakeningAction and opts.awakeningAction.confused then
			opts.side = "ally"
			opts.awakeningConfused = true
			opts.targetOnly = opts.awakeningAction.target
		end
	end

	local awakeningAction = opts.basicAttack and opts.awakeningAction or opts.awakeningCast

	if awakeningAction then
		awakeningAction.projectiles = awakeningAction.projectiles or {}
		awakeningAction.projectiles[opts] = true
		opts.awakeningOrigin = {
			x = opts.x or 0,
			y = opts.y or 0,
			vx = opts._launchVx or opts.vx or 0,
			vy = opts._launchVy or opts.vy or 0,
			reach = opts.maxTravel or math.sqrt((opts.vx or 0)^2 + (opts.vy or 0)^2) * (opts.life or 2)
		}

		if not opts.basicAttack then
			awakeningAction.capacity = math.max(awakeningAction.capacity or 1, opts.maxTargets or 1)

			if opts.asset == "TripleShot" or opts.asset == "TwinBolt" then
				awakeningAction.multiShot = true
				awakeningAction.capacity = opts.asset == "TripleShot" and 3 or 2
			end

			awakeningAction.contains = awakeningAction.contains or function(a2)
				for idx in pairs(awakeningAction.projectiles) do
					if M.nativeProjectileArea(unit, idx, a2) then
						return true
					end
				end

				return false
			end
		end
	end
end

function M.projectileLost(bf, a1)
	if not M.isV8Family(a1 and a1.owner, bf) then
		return s5.projectileLost(bf, a1)
	end

	if not a1 or a1._awakeningLost then
		return
	end

	a1._awakeningLost = true

	local awakeningCast = a1.awakeningCast

	if awakeningCast and awakeningCast.explosionProjectile == a1 then
		M.explodeAgain(bf, a1.owner, awakeningCast)
	end
end

function M.redirectBasic(bf, unit, a1)
	if not M.isV8Family(unit, bf) then
		return s5.redirectBasic(bf, unit, a1)
	end

	if not canCastSkill(unit) or fn11(unit) then
		return a1
	end

	local v1 = fn39(unit, "J08")

	if v1 <= 0 then
		return a1
	end

	for i2, target in ipairs(fn23(bf, unit, math.huge)) do
		if target ~= unit and M.basicContact(bf, unit, target) then
			fn4(unit).redirect = {
				target = target,
				p = v1
			}

			return target
		end
	end

	return a1
end

function M.confusedMultiplier(unit, a1)
	local action = unit and (a1 and a1.awakeningAction or fn4(unit).action)

	return action and action.confused and (action.confusedPercent or 100) / 100 or 1
end

function M.confusedDamage(bf, unit, opts)
	if M.isV8Family(unit, bf) and opts and (opts.awakeningDamage or opts.indirect or opts.noProcs) then
		return false
	end

	return s5.confusedDamage(bf, unit, opts)
end

function M.attackPeriod(bf, target, a1)
	if not M.isV8Family(target, bf) then
		return s5.attackPeriod(bf, target, a1)
	end

	return a1 / (M.isV10(target) and (M.has(target, "A09") and 0.9 or 1) or (M.has(target, "A08") and 0.92 or 1) * (M.has(target, "A09") and 0.8 or 1))
end

function M.basicAnimationMultiplier(bf, unit)
	if not M.isV8Family(unit, bf) or fn12(unit) or not fn13(unit) or not fn4(unit).action or fn4(unit).action.cancelled then
		return 1
	end

	return 1 / M.attackPeriod(bf, unit, 1)
end

function M.attackSpeedMultiplier(bf, unit, a1)
	if not M.isV8Family(unit, bf) then
		return s5.attackSpeedMultiplier(bf, unit, a1)
	end

	local v1 = 0

	if not fn11(unit) and not unit.aspdImmune and not unit.slowImmune and not unit.ccImmune and not unit.controlImmune then
		for i2, unit2 in ipairs(bf.allies or {}) do
			if M.has(unit2, "J01") and canCastSkill(unit2) and fn10(unit2) and fn35(unit, unit2) then
				v1 = math.max(v1, M.value(unit2, "J01"))
			end
		end

		if v1 > 0 and fn12(unit) then
			v1 = 0
		end
	end

	return math.min(a1 or 1, 1 - v1 / 100)
end

function M.speed(bf, unit, a1)
	if not M.isV8Family(unit, bf) then
		return s5.speed(bf, unit, a1)
	end

	if not bf._awakening then
		return 1
	end

	local v1 = fn4(unit)
	local v10 = (M.isV10(unit, bf) or v1.h01) and M.value(unit, "H01") or 0

	if isUnitAlive(v1.summonOwner) and (M.isV10(v1.summonOwner, bf) or not v1.firstBasic) then
		v10 = v10 + M.value(v1.summonOwner, "M20")
	end

	local v11 = 0

	if unit.side == "ally" and fn10(unit) and (M.isV10(unit, bf) or v1.moving) then
		local h10Behind = bf._awakening.h10Behind

		if not h10Behind or h10Behind.at ~= fn5(bf) then
			h10Behind = {
				at = fn5(bf),
				of = {}
			}
			bf._awakening.h10Behind = h10Behind
		end

		for i2, unit2 in ipairs(bf.allies or {}) do
			if M.value(unit2, "H10") > 0 and fn10(unit2) and canCastSkill(unit2) and (M.isV10(unit2, bf) or fn4(unit2).moving) then
				local of = h10Behind.of[unit2]

				if of == nil then
					of = fn22(bf, unit2, 45) or false
					h10Behind.of[unit2] = of
				end

				if of == unit then
					v11 = math.max(v11, M.value(unit2, "H10"))
				end
			end
		end
	end

	local v12 = 0

	if unit.side == "enemy" and not fn11(unit) and not unit.slowImmune and not unit.ccImmune and not unit.controlImmune then
		for i3, unit3 in ipairs(bf.allies or {}) do
			if fn10(unit3) and canCastSkill(unit3) and M.value(unit3, "S05") > 0 and fn7(unit3, unit) and fn6(unit3, unit) <= 45 then
				v12 = math.max(v12, M.value(unit3, "S05"))
			end
		end
	end

	if a1 == nil then
		a1 = require("src.game.combat").slow_effects.movementMultiplier(unit)
	end

	local v13 = a1 or 1

	return (1 + (v10 + v11) / 100) * math.min(v13, 1 - v12 / 100) / math.max(0.001, v13)
end

function M.guardTarget(bf, unit, a1, a2)
	if not M.isV8Family(unit, bf) then
		return s5.guardTarget(bf, unit, a1, a2)
	end

	local summonOwner = fn4(unit).summonOwner

	if a2 or not canCastSkill(unit) or not isUnitAlive(summonOwner) or not M.has(summonOwner, "M22") then
		return a1
	end

	local unit4

	for i2, unit2 in ipairs(bf.allies or {}) do
		if isUnitAlive(unit2) and fn4(unit2).summonOwner == summonOwner and fn7(summonOwner, unit2) and (not unit4 or fn6(summonOwner, unit2) < fn6(summonOwner, unit4)) then
			unit4 = unit2
		end
	end

	if unit4 ~= unit then
		return a1
	end

	for i3, unit3 in ipairs(fn23(bf, summonOwner, math.huge)) do
		if fn35(unit3, summonOwner) and fn7(unit, unit3) then
			return unit3
		end
	end

	return a1
end

M.emergencyGuard = M.guardTarget

function M.summon(bf, unit, unit2)
	if not M.isV8Family(unit, bf) then
		return s5.summon(bf, unit, unit2)
	end

	if not bf._awakening or not unit2.isSummon or unit2.master ~= unit or M.identity(unit) ~= "M04" and M.identity(unit) ~= "M06" and (not M.isV10(unit) or M.identity(unit) ~= "M10") then
		return
	end

	unit2._awakeningBattle = bf
	unit2.awakeningVersion = unit.awakeningVersion or unit.awakening and unit.awakening.version or 10

	local v1 = fn4(unit2)

	v1.summonOwner = unit
	v1.startHP = unit2.maxhp or unit2.hp or 1

	local summonDeath = fn4(unit).summonDeath

	fn4(unit).summonDeath = nil

	if summonDeath and M.has(unit, "M19") then
		local area = bf.area or {}
		local v10 = fn7(unit, summonDeath) and summonDeath.x >= (area.x or -math.huge) and summonDeath.x <= (area.x or 0) + (area.w or math.huge) and summonDeath.y >= (bf.groundTopY or -math.huge) and summonDeath.y <= (bf.groundBotY or math.huge)

		for i2, unit3 in ipairs(bf.enemies or {}) do
			if isUnitAlive(unit3) and unit3.isCrystalGuardWall and ((unit3.x or 0) - unit2.x) * ((unit3.x or 0) - summonDeath.x) < 0 then
				v10 = false
			end
		end

		if v10 then
			unit2.x, unit2.y = summonDeath.x, summonDeath.y
		end

		M.shield(bf, unit2, "M19", v1.startHP * M.value(unit, "M19") / 100, nil, unit)
	end
end

function M.onDeath(unit, target)
	if not M.isV8Family(target, unit) then
		return s5.onDeath(unit, target)
	end

	if not unit._awakening or fn4(target).deathRecorded then
		return
	end

	local v1 = fn4(target)

	v1.deathRecorded = true
	v1.charges = nil
	v1.a27 = nil
	v1.focusCount = 0
	v1.focusTarget = nil

	if v1.action then
		v1.action.a27 = nil
		v1.action.finished = true
	end

	v1.actions = nil

	if v1.summonOwner and v1.combatHurt and (target.hp or 0) <= 0 and not target._summonExpired and isUnitAlive(v1.summonOwner) then
		fn4(v1.summonOwner).summonDeath = {
			x = target.x,
			y = target.y,
			lane = target.lane
		}
	end
end

function M.healCapacity(unit, a1)
	if not M.isV8Family(unit) then
		return a1
	end

	return math.max(1, a1 + (M.has(unit, "M18") and 1 or 0) - (a1 >= 2 and M.has(unit, "M15") and 1 or 0))
end

function M.healMultiplier(unit, a1)
	return 1 + ((a1 >= 2 and M.value(unit, "M15") or 0) + M.value(unit, "M18") + (unit.skill and unit.skill.kind == "TripleTide" and M.param(unit, "M25", "heal_bonus_pct") or 0)) / 100
end

function M.nativeHeal(bf, unit, unit2, a1, fx)
	if not M.isV8Family(unit, bf) then
		return s5.nativeHeal(bf, unit, unit2, a1, fx)
	end

	if require("src.game.unit_abilities").dimensional_duel.separated(bf, unit, unit2) then
		return 0
	end

	a1 = require("src.game.unit_abilities").spell_echo.scaleHeal(bf, unit, unit2, a1, fx)
	fx = fx or {}

	local v1 = math.max(0, a1 or 0)

	if fx.multi then
		v1 = v1 * M.healMultiplier(unit, fx.nativeMaxTargets or unit.skill and unit.skill.maxTargets or 2)
	end

	if fx.root and M.has(unit, "D13") then
		local unit3 = fn18(bf, unit, 45, function(unit5)
			return unit5.hp < unit5.maxhp
		end, true)[1]

		if unit3 then
			v1 = v1 - M.heal(bf, unit3, v1 * M.value(unit, "D13") / 100, unit, "D13")
		end
	end

	local v10 = {}
	local guardianGolemHeal = require("src.game.combat").guardian_golem.heal(bf, unit2, v1, nil, v10, unit)
	local v11 = math.max(0, v1 - guardianGolemHeal - (fx.overflowUsed or 0) - (v10.overflowUsed or 0))

	if v11 > 0 and M.has(unit, "M14") then
		fx.awakeningOverflow = fx.awakeningOverflow or {}

		if not fx.heal_event_id or not fx.awakeningOverflow[fx.heal_event_id] then
			local unit4 = fn18(bf, unit, 45, function(unit5)
				return unit5 ~= unit2 and unit5.hp < unit5.maxhp
			end, true)[1]

			if unit4 then
				M.heal(bf, unit4, v11 * M.value(unit, "M14") / 100, unit, "M14")
			end

			if fx.heal_event_id then
				fx.awakeningOverflow[fx.heal_event_id] = true
			end
		end
	end

	return guardianGolemHeal
end

function M.healTransfer(bf, unit, a1, unit2, a2)
	if not M.isV8Family(unit, bf) then
		return s5.healTransfer(bf, unit, a1, unit2, a2)
	end

	local awakeningTransfer = a1 and a1.awakeningTransfer

	if awakeningTransfer and isUnitAlive(awakeningTransfer.target) and fn7(unit, awakeningTransfer.target) then
		return M.heal(bf, awakeningTransfer.target, a2 * M.healMultiplier(unit, unit.skill and unit.skill.maxTargets or 3) * M.value(unit, "M13") / 100, unit, "M13")
	end

	return 0
end

function M.skillAim(bf, unit, a1, a2, a3, a4, fn43, distFn, distFn2)
	if M.isV8Family(unit, bf) then
		return a1
	end

	return s5.skillAim(bf, unit, a1, a2, a3, a4, fn43, distFn, distFn2)
end

function M.skillScale(unit)
	return M.isV8Family(unit) and 1 + M.value(unit, "M08") / 100 or 1
end

function M.burnStart(unit, unit2, target, a1)
	if not M.isV8Family(unit2, unit) then
		return s5.burnStart(unit, unit2, target, a1)
	end

	if not unit or not M.has(unit2, "W16") or a1.awakeningDerived then
		return
	end

	if M.isV10(unit2, unit) and a1.source ~= unit2 then
		return
	end

	local cast = fn4(unit2).cast

	if not cast or cast.burnSpread then
		return
	end

	cast.burnOrigins = cast.burnOrigins or {}
	cast.burnOrigins[#cast.burnOrigins + 1] = {
		target = target,
		burn = a1
	}
end

function M.bleedBurst(bf, unit, target)
	if not M.isV8Family(unit, bf) then
		return s5.bleedBurst(bf, unit, target)
	end

	local bleed = target and target._bleed

	if not bleed or bleed.source ~= unit or not M.has(unit, "S14") or bleed.awakeningCompressed then
		return
	end

	bleed.awakeningCompressed = true
	bleed.dmg = (bleed.dmg or 0) * (1 + M.value(unit, "S14") / 100)
	bleed.dur = (bleed.dur or 0) * 0.5
	bleed.t = (bleed.t or 0) * 0.5
	bleed.tickInterval = (bleed.tickInterval or 0.5) * 0.5
	bleed.nextTick = (bleed.nextTick or 0.5) * 0.5
end

function M.coreExpired(bf, a1)
	if not M.isV8Family(a1.owner, bf) then
		return s5.coreExpired(bf, a1)
	end

	local owner = a1.owner

	if not isUnitAlive(owner) or not M.has(owner, "M11") or a1.awakeningExpired then
		return
	end

	a1.awakeningExpired = true

	local v1 = (a1.x or 0) + 16
	local v10 = (a1.y or 0) + 6
	local list = {}
	local v11 = {}

	for i2, item2 in ipairs(fn23(bf, owner, math.huge)) do
		local v12 = ((item2.x or 0) - v1)^2 + ((item2.y or 0) - v10)^2

		if v12 <= 1600 then
			list[#list + 1] = item2
			v11[item2] = v12
		end
	end

	table.sort(list, function(a, b)
		if v11[a] ~= v11[b] then
			return v11[a] < v11[b]
		end

		return tostring(a.uuid or a._awakeningSerial or "") < tostring(b.uuid or b._awakeningSerial or "")
	end)

	for i3 = 1, math.min(2, #list) do
		M.extra(bf, owner, list[i3], (owner.dmg or 0) * M.value(owner, "M11") / 100)
	end
end

function M.sealApplied(unit, unit2, unit3)
	if not M.isV8Family(unit2, unit) then
		return s5.sealApplied(unit, unit2, unit3)
	end

	if not unit3 or unit3.side ~= "ally" then
		return
	end

	local v1 = fn4(unit2)

	v1.seals = v1.seals or {}

	local kind = unit3.skill and (unit3.skill.kind == "FrostSpike" or unit3.skill.kind == "GlacialShatter")

	v1.seals[unit3] = {
		silence = not kind and (unit2._condemningSealT or 0) > 0,
		freeze = kind and (unit2._frostSpikeFreezeT or 0) > 0,
		expires = fn5(unit) + (kind and (unit2._frostSpikeFreezeT or 0) or unit2._condemningSealT or 0)
	}
end

function M.charm(unit, unit2, unit3, a1, a2)
	if not M.isV8Family(unit2, unit) then
		return s5.charm(unit, unit2, unit3, a1)
	end

	if not unit or not unit._awakening then
		return
	end

	local v1 = fn4(unit3)

	if a1 then
		v1.charmOwner = unit2
		unit3._awakeningBattle = unit
	else
		local charmOwner = v1.charmOwner

		v1.charmOwner = nil

		if a2 and charmOwner == unit2 and isUnitAlive(unit2) and isUnitAlive(unit3) then
			M.extra(unit, unit2, unit3, (unit2.dmg or 0) * M.value(unit2, "J12") / 100)
		end
	end
end

function M.charmFallbackTarget(bf, unit, fn43)
	if not M.isV8Family(unit, bf) or not M.has(unit, "J11") then
		return nil
	end

	for i2, item2 in ipairs(fn23(bf, unit, math.huge)) do
		if not fn43 or fn43(item2, unit, bf) then
			return item2
		end
	end
end

function M.charmFallback(bf, unit, fn43, a1)
	if not M.isV8Family(unit, bf) then
		return s5.charmFallback(bf, unit, fn43, a1)
	end

	if not M.has(unit, "J11") then
		return false
	end

	for i2, item2 in ipairs(fn23(bf, unit, math.huge)) do
		if not fn43 or fn43(item2, unit, bf) then
			if bf._awakeningDamage then
				bf._awakeningDamage(item2, (unit.dmg or 0) * M.value(unit, "J11") / 100, unit, nil, {
					basicAttack = false,
					battleSkillDamage = true
				})
			end

			unit.skill.cdT = 0
			unit.skill.ready = false

			return true
		end
	end

	return false
end

function M.courier(bf, a1)
	if not M.isV8Family(a1.owner, bf) then
		return s5.courier(bf, a1)
	end

	local owner = a1.owner

	if not owner or not a1.ferretCourier or a1.awakeningCourierBound then
		return
	end

	a1.awakeningCourierBound = true
	a1.ferretMoveSpeed = (a1.ferretMoveSpeed or 84) * (1 + M.value(owner, "J13") / 100)

	if M.has(owner, "J14") then
		local seen = {}

		for i2, ferretCourierTarget in ipairs(a1.ferretCourierTargets or {}) do
			seen[ferretCourierTarget] = true
		end

		for i3, item2 in ipairs(fn18(bf, owner, math.huge, function(unit)
			return fn2(unit) ~= "J" and not seen[unit] and unit.skill and (unit.skill.cd or 0) > 0 and unit.skill.kind ~= "VictorySignal" and require("src.game.unit_abilities").ferret_courier.isValidTarget(owner, unit)
		end)) do
			a1._awakeningOriginalDeliveries = a1.ferretMaxDeliveries or 2
			a1.ferretMaxDeliveries = a1._awakeningOriginalDeliveries + 1
			a1.ferretCourierTargets[#a1.ferretCourierTargets + 1] = item2
			a1._awakeningDelivery = item2

			break
		end
	end
end

function M.deliver(unit, a1, unit2, distFn)
	if not M.isV8Family(a1.owner, unit) then
		return s5.deliver(unit, a1, unit2, distFn)
	end

	if a1._awakeningDelivery == unit2 then
		return distFn(unit2, (a1.ferretCooldownReduction or 2) * M.value(a1.owner, "J14") / 100)
	end

	return distFn(unit2, a1.ferretCooldownReduction or 2)
end

function M.update(bf, dt)
	if not M.isV8Family(nil, bf) then
		return s5.update(bf, dt)
	end

	if not bf._awakening or bf.mode ~= "battle" or (bf.timeStopT or 0) > 0 or bf._judgementIntroLockActive then
		return
	end

	bf._awakening.time = fn5(bf) + dt

	for i2, item2 in ipairs({
		bf.allies or {},
		bf.enemies or {}
	}) do
		for i3, unit in ipairs(item2) do
			unit._awakeningBattle = bf
			unit._awakeningSerial = unit._awakeningSerial or i3

			local v1 = fn4(unit)

			if not isUnitAlive(unit) then
				M.onDeath(bf, unit)
			else
				if v1.deathRecorded then
					v1.deathRecorded = nil
				end

				if unit.side == "enemy" then
					require("src.game.combat").retaliation_sigil.observeEnemy(bf, unit)
				end

				local px, py = M.groundPoint(unit, bf)
				local groundX = v1.groundX and math.sqrt((px - v1.groundX)^2 + (py - v1.groundY)^2) or 0

				v1.groundMoving = groundX > 0.01

				local awakeningTeleported = v1.groundMoving and canCastSkill(unit) and not unit._kb and not unit._posLerp and not unit._jump and not unit.lift and not unit._dimensionalPocket and not unit._awakeningTeleported

				unit._awakeningTeleported = nil

				local unit4 = fn9(unit)

				v1.moving = awakeningTeleported and isUnitAlive(unit4) and fn6(unit, unit4) <= fn6({
					x = v1.groundX,
					y = v1.groundY,
					_awakeningBattle = bf
				}, unit4) + 0.001

				if v1.moving then
					v1.travel = (v1.travel or 0) + groundX
				end

				v1.groundX, v1.groundY = px, py

				if M.has(unit, "W10") and not v1.w10 and canCastSkill(unit) then
					local unit5 = fn18(bf, unit, 40, function(unit6)
						if unit6.hp > unit6.maxhp * 0.35 then
							return false
						end

						local W10 = fn4(unit6).shields and fn4(unit6).shields.W10

						return not W10 or not (W10.expires >= fn5(bf)) or not (W10.amount >= (fn4(unit6).startHP or unit6.maxhp) * M.value(unit, "W10") / 100)
					end, true)[1]

					if unit5 and M.shield(bf, unit5, "W10", (fn4(unit5).startHP or unit5.maxhp) * M.value(unit, "W10") / 100, nil, unit) > 0 then
						v1.w10 = true
					end
				end

				local v11 = fn36(unit)

				if v1.defending and not v11 and M.has(unit, "S13") then
					fn38(unit, "S13", M.value(unit, "S13"))
				end

				v1.defending = v11

				for unit2, v10 in pairs(v1.seals or {}) do
					if not isUnitAlive(unit2) or (v10.expires or math.huge) <= fn5(bf) or (not v10.silence or not ((unit._condemningSealT or 0) > 0)) and (not v10.freeze or not ((unit._frostSpikeFreezeT or 0) > 0)) then
						v1.seals[unit2] = nil
					end
				end

				local action = v1.action

				if action and action.released and not action.finished and not fn13(unit) then
					local v12 = false

					for idx in pairs(action.projectiles or {}) do
						if idx.alive ~= false then
							v12 = true
						end
					end

					if not v12 then
						M.finishBasic(bf, unit, action)
					end
				end

				for i4 = #(v1.actions or {}), 1, -1 do
					local actions = v1.actions[i4]
					local v13 = false

					for idx2 in pairs(actions.projectiles or {}) do
						if idx2.alive ~= false then
							v13 = true
						end
					end

					if not v13 then
						M.finishBasic(bf, unit, actions)
						table.remove(v1.actions, i4)
					end
				end

				local cast = v1.cast

				if cast then
					if cast.burnOrigins and not cast.burnSpread then
						for i5, burnOrigin in ipairs(cast.burnOrigins) do
							for i6, item3 in ipairs(fn23(bf, burnOrigin.target, 40)) do
								if item3 ~= burnOrigin.target and not item3._flameEruptionBurn then
									local burn = burnOrigin.burn

									item3._flameEruptionBurn = {
										awakeningDerived = true,
										t = burn.t,
										tickT = burn.tickT,
										visualT = burn.visualT,
										source = unit,
										damage = burn.damage * M.value(unit, "W16") / 100,
										awakeningSpread = M.isV10(unit, bf) or nil
									}
									cast.burnSpread = true

									break
								end
							end

							if cast.burnSpread then
								break
							end
						end

						cast.burnOrigins = nil
					end

					if not fn12(unit) and v1.wasCasting then
						cast.finished = true
					end

					if cast.finished or cast.success and not fn12(unit) then
						local v14 = false

						for idx3 in pairs(cast.projectiles or {}) do
							if idx3.alive ~= false and not idx3.finished then
								v14 = true
							end
						end

						if not v14 then
							M.finishSkill(bf, unit, cast)

							if cast.explosion then
								M.explodeAgain(bf, unit, cast)
							end
						end
					end
				end

				for i7 = #(v1.casts or {}), 1, -1 do
					local casts = v1.casts[i7]
					local v15 = false

					for idx4 in pairs(casts.projectiles or {}) do
						if idx4.alive ~= false and not idx4.finished then
							v15 = true
						end
					end

					if not v15 then
						M.finishSkill(bf, unit, casts)

						if casts.explosion then
							M.explodeAgain(bf, unit, casts)
						end

						table.remove(v1.casts, i7)
					end
				end

				v1.wasCasting = fn12(unit)

				if v1.focusTarget and not isUnitAlive(v1.focusTarget) then
					v1.focusCount = 0
					v1.focusTarget = nil
				end

				M.filterKnockback(bf, unit)
			end
		end
	end

	for i8, unit3 in ipairs(bf.projectiles or {}) do
		if unit3.awakeningCard then
			M.updateCard(bf, unit3, dt)
		elseif unit3.alive ~= false then
			M.projectile(bf, unit3)
		else
			M.projectileLost(bf, unit3)
		end
	end
end

function M.applyStatPreview(unit, target, bf)
	if not M.isV8Family(target, bf) or M.stage(target) == 0 then
		return
	end

	local bf2 = bf or {
		allies = {}
	}

	if bf and bf.mode ~= "battle" then
		bf2 = {
			allies = bf.rosterUnits or {},
			enemies = {},
			awakeningVersion = bf.awakeningVersion
		}
	end

	unit.distance = M.basicRange(bf2, target, nil, unit.distance or target.distance or 0)

	local v1 = 1 / M.attackPeriod(bf2, target, 1)

	unit.aspd = (unit.aspd or 0) * v1

	if v1 < 1 then
		unit.aspdDebuffActive = true
	end

	unit.awakeningReduction = target._awakening and target._awakening.directReduction or 0
end

local s6 = {}

for k6, v6 in pairs(M) do
	if type(v6) == "function" then
		s6[k6] = v6
	end
end

M.valuesV10 = {}

for k7, v7 in pairs(M.valuesV8) do
	M.valuesV10[k7] = v7
end

for k8, v8 in pairs(M.data.catalogs[10].candidates) do
	if not v8.values then
		for k9, v9 in pairs(v8.params or {}) do
			if type(v9) == "table" and type(v9[1]) == "number" then
				M.valuesV10[k8] = v9

				break
			end
		end
	else
		M.valuesV10[k8] = v8.values
	end
end

function M.param(target, a1, a2, a3)
	if not M.isV10(target) or not M.has(target, a1) then
		return a3 or 0
	end

	local params = M.data.catalogs[10].candidates[a1].params[a2]

	if type(params) == "table" then
		params = params[M.level(target, a1)]
	end

	if params == nil then
		return a3 or 0
	end

	return params
end

function M.runtime(unit)
	local runtime = unit and unit.primarySkillDef and unit.primarySkillDef.runtime or {}

	if not M.isV10(unit) or M.stage(unit) == 0 then
		return runtime
	end

	local joined = table.concat(unit.awakening.selected, ",") .. ":" .. M.stage(unit)
	local awakeningRuntime = unit._awakeningRuntime

	if awakeningRuntime and awakeningRuntime.base == runtime and awakeningRuntime.key == joined then
		return awakeningRuntime.value
	end

	local v1 = {}

	for k10, v10 in pairs(runtime) do
		v1[k10] = v10
	end

	local function fn43(a1, a2)
		if M.has(unit, a1) then
			for k11, v12 in pairs(a2) do
				v1[k11] = v12
			end
		end
	end

	local function fn44(a1, a2)
		return M.param(unit, a1, a2)
	end

	fn43("W19", {
		maxTargets = 4
	})
	fn43("W23", {
		radius = (runtime.radius or 90) * (1 + fn44("W23", "radius_bonus_pct") / 100)
	})
	fn43("A19", {
		maxTargets = 5,
		dmgMul = fn44("A19", "target_atk_pct") / 100
	})
	fn43("A20", {
		maxTargets = 1
	})

	if M.has(unit, "A21") then
		local v11 = 1 + fn44("A21", "motion_speed_bonus_pct") / 100

		v1.animationSpeed = (runtime.animationSpeed or 0.09) / v11
		v1.gap = (runtime.gap or 0.16) / v11
		v1.fall = (runtime.fall or 0.55) / v11
	end

	fn43("A26", {
		maxTargets = 1,
		dmgMul = fn44("A26", "single_target_atk_pct") / 100,
		shotMuls = {
			fn44("A26", "single_target_atk_pct") / 100
		}
	})
	fn43("S17", {
		maxTargets = 1,
		dmgMul = fn44("S17", "target_atk_pct") / 100
	})
	fn43("S26", {
		maxTargets = 1,
		dmgMul = fn44("S26", "primary_atk_pct") / 100
	})

	if M.has(unit, "M29") or M.has(unit, "M30") then
		v1.steps = {}

		for i2, step in ipairs(runtime.steps or {}) do
			v1.steps[i2] = (M.has(unit, "M29") and runtime.steps[#runtime.steps - i2 + 1] or step) * (M.has(unit, "M30") and 0.75 or 1)
		end

		fn43("M30", {
			maxTargets = 4,
			beams = 4
		})

		v1.awakeningVariant = true
		v1.awakeningReverse = M.has(unit, "M29")
	end

	fn43("M32", {
		maxOrbs = 1,
		maxTargets = 1,
		dmgMul = fn44("M32", "single_target_skill_atk_pct") / 100
	})
	fn43("M33", {
		maxTargets = 1,
		ratio = fn44("M33", "mirror_power_pct") / 100
	})
	fn43("M34", {
		cooldown = fn44("M34", "cooldown_sec")
	})
	fn43("M35", {
		cooldown = fn44("M35", "cooldown_sec")
	})
	fn43("H16", {
		horseCount = 5,
		maxTargets = 5
	})
	fn43("H18", {
		aspdBonus = fn44("H18", "signal_aspd_pct") / 100
	})
	fn43("H23", {
		maxTargets = 1
	})
	fn43("H24", {
		cageHp = fn44("H24", "cage_maxhp_pct") / 100
	})
	fn43("H25", {
		maxTargets = 3,
		dmgMul = fn44("H25", "target_atk_pct") / 100
	})
	fn43("D20", {
		duration = fn44("D20", "shrink_duration_sec")
	})
	fn43("D22", {
		maxTargets = 2,
		dmgMul = fn44("D22", "target_atk_pct") / 100
	})
	fn43("D27", {
		reach = (runtime.reach or 34) * (1 + fn44("D27", "landing_reach_bonus_pct") / 100)
	})
	fn43("W27", {
		maxTargets = 2,
		dmgMul = fn44("W27", "first_slash_atk_pct") / 100,
		extraDmgMul = fn44("W27", "second_slash_atk_pct") / 100
	})
	fn43("W30", {
		maxTargets = (runtime.maxTargets or 3) + 1,
		duration = fn44("W30", "sword_duration_sec")
	})

	unit._awakeningRuntime = {
		base = runtime,
		key = joined,
		value = v1
	}

	return v1
end

function M.liveCooldown(unit, a1)
	a1 = a1 or unit and unit.primarySkillDef

	local cooldown = tonumber(a1 and a1.cooldown)

	if not unit or not cooldown or not (cooldown > 0) or a1.activationType ~= "active" then
		return a1 and a1.cooldown
	end

	cooldown = tonumber(M.runtime(unit).cooldown) or cooldown

	local gSlotGetSkillCooldownMul = rawget(_G, "__slotGetSkillCooldownMul")

	if type(gSlotGetSkillCooldownMul) == "function" then
		cooldown = cooldown * (tonumber(gSlotGetSkillCooldownMul(unit)) or 1)
	end

	return math.floor(cooldown * 10 + 0.5) / 10
end

function M.prepare(unit)
	if not M.isV10(unit) or not unit.skill then
		return
	end

	local runtime = M.runtime(unit)
	local skill = unit.skill

	for i2, item2 in ipairs({
		"dmgMul",
		"maxTargets",
		"radius",
		"horseCount",
		"aspdBonus",
		"animationSpeed"
	}) do
		if runtime[item2] ~= nil then
			skill[item2] = runtime[item2]
		end
	end

	local cd = tonumber(skill.cd)
	local cdT = tonumber(skill.cdT)

	if runtime.cooldown ~= nil then
		skill.cd = runtime.cooldown
	end

	if _G.__slotApplySkillCooldownOption then
		_G.__slotApplySkillCooldownOption(unit)
	end

	if runtime.cooldown ~= nil and cd and cdT and tonumber(skill.cd) and skill.cd ~= cd then
		skill.cdT = math.max(0, skill.cd - math.max(0, cd - cdT))
	end

	if runtime.duration ~= nil then
		skill.dur = runtime.duration
	end
end

function M.beginBattle(bf)
	s6.beginBattle(bf)

	if M.isV10(nil, bf) then
		for i2, unit in ipairs(bf.allies or {}) do
			unit._awakeningOpeningFlurry = nil

			M.prepare(unit)
		end
	end
end

function M.canMoveTarget(damage)
	return damage and not fn11(damage) and not damage.knockbackImmune and not damage.ccImmune and not damage.controlImmune and not damage.pullImmune and not damage.isCrystalGuardWall
end

function M.pull(target, target2, damage, a1)
	if not isUnitAlive(damage) or not M.canMoveTarget(damage) or a1 <= 0 then
		return
	end

	local v1 = (target2.x or 0) - (damage.x or 0)
	local v10 = (target2.y or 0) - (damage.y or 0)
	local dist = math.sqrt(v1 * v1 + v10 * v10)

	if dist <= 1 then
		return
	end

	damage._kb = {
		height = 0,
		dur = 0.3,
		waveHop = true,
		t = 0,
		dist = math.min(a1, dist - 1),
		dirX = v1 / dist,
		dirY = v10 / dist
	}
end

function M.ownedMark(unit, unit2, a1)
	if not unit2 then
		return false
	end

	if a1 == "cannon" then
		return unit2._shatterCannon and unit2._shatterCannon.source == unit and (unit2._shatterCannon.t or 0) > 0
	end

	if a1 == "shrink" then
		return unit2._shrinkRay and unit2._shrinkRay.source == unit
	end
end

function M.basicBonus(bf, unit, unit2, awakeningAction)
	local v1 = s6.basicBonus(bf, unit, unit2, awakeningAction)

	if not M.isV10(unit, bf) then
		return v1
	end

	if M.ownedMark(unit, unit2, "cannon") then
		v1 = v1 + M.param(unit, "A16", "basic_damage_bonus_pct") / 100
	end

	if not unit._salvationUsed then
		v1 = v1 + M.param(unit, "A25", "basic_damage_bonus_pct") / 100
	end

	if M.ownedMark(unit, unit2, "shrink") then
		v1 = v1 + M.param(unit, "D21", "marked_basic_bonus_pct") / 100
	end

	local summonOwner = fn4(unit).summonOwner

	if isUnitAlive(summonOwner) and fn9(summonOwner) == unit2 then
		v1 = v1 + M.param(summonOwner, "M36", "command_target_basic_damage_bonus_pct") / 100
	end

	return v1
end

function M.skillBonus(unit, damage, opts)
	if not M.isV10(unit) or not opts or opts.awakeningDamage or opts.indirect or opts.dot or opts.basicAttack then
		return 0
	end

	local kind = unit.skill and unit.skill.kind
	local total = 0

	local function fn43(a1, a2, a3)
		if a3 then
			total = total + M.param(unit, a1, a2)
		end
	end

	fn43("W22", "skill_direct_bonus_pct", kind == "CombustionBlast")
	fn43("A20", "skill_damage_bonus_pct", opts.arrowRain)
	fn43("A21", "skill_damage_bonus_pct", opts.arrowRain)
	fn43("S21", "unpullable_primary_direct_bonus_pct", opts.chainSpear and not M.canMoveTarget(damage))
	fn43("M26", "skill_damage_bonus_pct", kind == "TripleTide")
	fn43("M29", "total_ray_damage_bonus_pct", kind == "AbyssalRay")
	fn43("M30", "total_ray_damage_bonus_pct", kind == "AbyssalRay")
	fn43("H16", "skill_damage_bonus_pct", kind == "CallOfThePlains")
	fn43("H21", "opening_damage_bonus_pct", opts.awakeningOpeningFlurry)
	fn43("D17", "skill_damage_bonus_pct", kind == "JudgmentsRadiance")
	fn43("D19", "second_hit_bonus_pct", opts.awakeningGlacialSecond)
	fn43("S24", "first_spear_bonus_pct", opts.awakeningFirstSpear)
	fn43("S25", "extra_spear_damage_bonus_pct", opts.awakeningExtraSpear)
	fn43("D24", "opening_damage_bonus_pct", opts.heavensJudgment == 1)
	fn43("D26", "landing_damage_bonus_pct", opts.awakeningDescentSlam)

	return total
end

function M.spreadBasicBurn(target, source, damage, flameEruptionApplyBurn)
	if not M.isV10(source, target) or not M.has(source, "W16") or not flameEruptionApplyBurn or flameEruptionApplyBurn.source ~= source or flameEruptionApplyBurn.awakeningSpread or (flameEruptionApplyBurn.t or 0) <= 0 then
		return
	end

	for i2, item2 in ipairs(fn23(target, damage, 40)) do
		if item2 ~= damage and not item2._flameEruptionBurn then
			item2._flameEruptionBurn = {
				awakeningDerived = true,
				awakeningSpread = true,
				t = flameEruptionApplyBurn.t,
				tickT = flameEruptionApplyBurn.tickT,
				visualT = flameEruptionApplyBurn.visualT,
				source = source,
				damage = flameEruptionApplyBurn.damage * M.value(source, "W16") / 100
			}

			return
		end
	end
end

function M.afterDamage(target, target2, damage, a1, opts)
	s6.afterDamage(target, target2, damage, a1, opts)

	if not M.isV10(target2, target) or not target2 or not damage or not opts or opts.awakeningDamage or opts.indirect or opts.dot or opts.burn or opts.bleed or opts.poison or opts.noProcs or a1 <= 0 or not target._awakening then
		return
	end

	local action = opts.basicAttack and (opts.awakeningAction or fn4(target2).action) or opts.awakeningCast or fn4(target2).cast

	if not action then
		return
	end

	if opts.basicAttack and action.target == damage and not action.v10Basic then
		action.v10Basic = true

		if M.has(target2, "W21") and isUnitAlive(damage) then
			local flameEruptionApplyBurn = require("src.game.unit_abilities").flame_eruption.applyBurn(damage, target2, target2.dmg or 0, false, M.param(target2, "W21", "burn_tick_atk_pct") / 100)

			M.spreadBasicBurn(target, target2, damage, flameEruptionApplyBurn)
		end

		if action.a27 then
			M.extra(target, target2, damage, (target2.dmg or 0) * action.a27 / 100)

			action.a27 = nil
		end
	elseif opts.battleSkillDamage or opts.skillDamage then
		if target2.skill and target2.skill.kind == "ConcussionBomb" and M.has(target2, "A18") then
			M.knock(target, target2, damage, M.param(target2, "A18", "knockback_distance"))
		end

		if target2.skill and target2.skill.kind == "SpearCyclone" and M.has(target2, "S19") and (opts.cyclonePulse == nil or opts.cyclonePulse == 1) then
			action.s19 = action.s19 or {}

			if not action.s19[damage] then
				action.s19[damage] = true

				M.pull(target, target2, damage, M.param(target2, "S19", "pull_distance"))
			end
		end

		if opts.reapersDance then
			M.pull(target, target2, damage, M.param(target2, "D23", "pull_distance_internal"))
		end

		if opts.hollowArrow and not action.a22 then
			action.a22 = true

			M.shield(target, target2, "A22", (target2.maxhp or 0) * M.param(target2, "A22", "shield_maxhp_pct") / 100, nil, target2)
		end

		if opts.awakeningGlacialSecond and not action.d18 then
			action.d18 = true

			M.shield(target, target2, "D18", (fn4(target2).startHP or target2.maxhp or 0) * M.param(target2, "D18", "owner_battle_start_max_hp_shield_pct") / 100, nil, target2)
		end
	end
end

function M.nativeShieldBreak(bf, unit, a1, a2, a3, target, opts)
	if not M.isV10(unit, bf) or a2 ~= "RuinTremor" or not M.has(unit, "W25") or a1.awakeningW25 or not target or target.side == unit.side or a3 <= 0 or opts and (opts.indirect or opts.awakeningDamage or opts.selfDamage) then
		return
	end

	a1.awakeningW25 = true

	local target2 = fn23(bf, unit, 40)[1]

	if target2 then
		M.extra(bf, unit, target2, (unit.dmg or 0) * M.param(unit, "W25", "shield_break_atk_pct") / 100)
	end
end

function M.ruinShield(bf, a1, a2)
	if not M.isV10(a1, bf) then
		return
	end

	if a2 and a2.origin == "RuinTremor" then
		a2.awakeningW25 = nil
	end

	local unit = fn18(bf, a1, 45, nil, true)[1]

	if unit then
		M.shield(bf, unit, "W26", (a1.maxhp or 0) * M.param(a1, "W26", "ally_shield_maxhp_pct") / 100, 3, a1)
	end
end

function M.guardTarget(bf, unit, a1, a2)
	if not a2 then
		a1 = M.preferredBasic(bf, unit, a1, bf._awakeningValidEnemy)
	end

	local v1 = s6.guardTarget(bf, unit, a1, a2)

	if a2 or v1 ~= a1 or not M.isV10(unit, bf) or not canCastSkill(unit) then
		return v1
	end

	local summonOwner = fn4(unit).summonOwner

	if isUnitAlive(summonOwner) and M.has(summonOwner, "M36") and isUnitAlive(fn9(summonOwner)) and fn7(unit, fn9(summonOwner)) then
		return fn9(summonOwner)
	end

	return v1
end

function M.preferredBasic(bf, unit, a1, fn43)
	if not M.isV10(unit, bf) or not M.has(unit, "A16") and not M.has(unit, "D21") then
		return a1
	end

	for i2, target in ipairs(fn23(bf, unit, math.huge)) do
		if (M.has(unit, "A16") and M.ownedMark(unit, target, "cannon") or M.has(unit, "D21") and M.ownedMark(unit, target, "shrink")) and M.basicContact(bf, unit, target) and (not fn43 or fn43(target, unit, bf)) then
			return target
		end
	end

	return a1
end

function M.blockKnockback(unit, target, target2)
	if M.isV10(target, unit) and M.has(target, "S27") and require("src.game.unit_abilities").lance_extension.extended(target) then
		return true
	end

	return s6.blockKnockback(unit, target, target2)
end

function M.linkedGuard(bf, unit, a1, a2, opts)
	if not M.isV10(unit, bf) or not opts or not opts.basicAttack or opts.awakeningDamage or opts.indirect or a2 <= 0 then
		return a2
	end

	local v1
	local v10
	local v11

	for i2, item2 in ipairs(fn18(bf, unit, 45)) do
		local skill = item2.skill
		local counterCast = skill and skill.counterCast

		if M.has(item2, "S16") and skill.state == "active" and counterCast and not counterCast.s16Used and item2.anim and item2.anim.frame == 3 and fn(unit) and fn18(bf, item2, 45, fn)[1] == unit then
			local v12 = (item2.maxhp or 0) * M.param(item2, "S16", "owner_max_hp_absorb_pct") / 100

			if not v11 or v11 < v12 then
				v1, v10, v11 = item2, counterCast, v12
			end
		end
	end

	if v1 then
		v10.s16Used = true

		return math.max(0, a2 - v11)
	end

	return a2
end

function M.missingSlashes(bf, unit, fn43)
	if not M.isV10(unit, bf) or not M.has(unit, "W28") then
		return 0
	end

	local count = 0

	for i2, unit2 in ipairs(bf.enemies or {}) do
		if isUnitAlive(unit2) and fn7(unit, unit2) and (not fn43 or fn43(unit2, unit, bf)) then
			count = count + 1
		end
	end

	local runtime = M.runtime(unit)

	return math.max(0, (runtime.maxTargets or 3) - count) * (runtime.extraDmgMul or 0.8) * M.param(unit, "W28", "unused_native_slash_transfer_pct") / 100
end

function M.snipeKill(unit)
	if M.isV10(unit) and M.has(unit, "A27") then
		fn4(unit).a27 = M.param(unit, "A27", "next_basic_atk_pct")
	end
end

function M.cleanseSignal(bf, target)
	local v1 = M.param(target, "H19", "max_cleanse_allies")

	if v1 <= 0 then
		return
	end

	local v10 = {
		stunT = 1,
		fearT = 3,
		_condemningSealT = 2,
		silenceT = 2
	}
	local list = {}

	for i2, unit in ipairs(bf.allies or {}) do
		if isUnitAlive(unit) and (unit == target or fn10(unit)) then
			for i3, item2 in ipairs({
				"stunT",
				"_condemningSealT",
				"silenceT",
				"fearT"
			}) do
				if (unit[item2] or 0) > 0 then
					list[#list + 1] = {
						unit = unit,
						key = item2,
						rank = v10[item2],
						left = unit[item2]
					}

					break
				end
			end
		end
	end

	table.sort(list, function(a, b)
		if a.rank ~= b.rank then
			return a.rank < b.rank
		end

		if a.left ~= b.left then
			return a.left > b.left
		end

		local v11 = (a.unit.hp or 0) / math.max(1, a.unit.maxhp or 1)
		local v12 = (b.unit.hp or 0) / math.max(1, b.unit.maxhp or 1)

		if v11 ~= v12 then
			return v11 < v12
		end

		return tostring(a.unit.uuid or a.unit.rosterIndex or "") < tostring(b.unit.uuid or b.unit.rosterIndex or "")
	end)

	for i4 = 1, math.min(v1, #list) do
		list[i4].unit[list[i4].key] = 0
	end
end

function M.temporalSupport(unit, a1, unit2, a2)
	if not M.isV10(a1, unit) then
		return
	end

	local v1 = (a1.dmg or 0) * M.param(a1, "H27", "shield_atk_pct") / 100

	M.shield(unit, a1, "H27", v1, a2, a1)

	if isUnitAlive(unit2) then
		M.shield(unit, unit2, "H27", v1, a2, a1)

		local v10 = M.param(a1, "H26", "partner_aspd_pct") / 100

		if v10 > 0 then
			unit2._aspdBuff = math.max(unit2._aspdBuff or 0, v10)
			unit2._aspdBuffT = math.max(unit2._aspdBuffT or 0, a2)
			unit2._aspdBuffDur = math.max(unit2._aspdBuffDur or 0, a2)
		end
	end
end

function M.judgmentExtra(bf, unit, unit2, a1)
	if not M.isV10(unit, bf) or not M.has(unit, "D25") then
		return
	end

	for i2, target in ipairs(fn23(bf, unit2, 40)) do
		if target ~= unit2 and fn7(unit, target) then
			M.extra(bf, unit, target, (a1 or unit.dmg or 0) * M.param(unit, "D25", "secondary_atk_pct") / 100)

			return
		end
	end
end

function M.pathExtra(bf, target, a1, unit, a2, a3, a4)
	local v1 = M.param(target, a2, a3)

	if not bf or v1 <= 0 or unit["awakening" .. a2] then
		return
	end

	local awakeningPathX = unit.awakeningPathX or unit.startX or unit.sx or unit.hx or target.x or 0
	local awakeningPathY = unit.awakeningPathY or unit.startY or unit.sy or unit.hy or target.y or 0

	unit.awakeningPathX, unit.awakeningPathY = awakeningPathX, awakeningPathY

	local v10 = unit.x or awakeningPathX
	local v11 = unit.y or awakeningPathY

	if a4 and a1 then
		v10, v11 = a1.colX and a1.colX + (a1.colW or 0) * 0.5 or a1.x or v10, a1.colY and a1.colY + (a1.colH or 0) * 0.5 or a1.y or v11
	end

	local v12 = v10 - awakeningPathX
	local v13 = v11 - awakeningPathY
	local dist = math.sqrt(v12 * v12 + v13 * v13)

	if dist < 1 then
		return
	end

	local nx, ny = v12 / dist, v13 / dist
	local target2
	local v14

	for i2, unit2 in ipairs(fn23(bf, target, math.huge)) do
		if unit2 ~= a1 and fn7(target, unit2) then
			local v15 = (unit2.colX and unit2.colX + (unit2.colW or 0) * 0.5 or unit2.x or 0) - awakeningPathX
			local v16 = (unit2.colY and unit2.colY + (unit2.colH or 0) * 0.5 or unit2.y or 0) - awakeningPathY
			local v17 = v15 * nx + v16 * ny
			local v18 = math.abs(v15 * ny - v16 * nx)

			if v17 > 0 and v17 <= dist and v18 <= math.max(8, (unit2.colW or 16) * 0.5) and (not v14 or v17 < v14) then
				target2, v14 = unit2, v17
			end
		end
	end

	if target2 then
		unit["awakening" .. a2] = true

		M.extra(bf, target, target2, (unit.atk or target.dmg or 0) * v1 / 100)
	end
end

function M.projectile(bf, unit, a1)
	s6.projectile(bf, unit, a1)

	if unit and unit.shatterCannon and unit.alive ~= false then
		M.pathExtra(bf, unit.owner, unit.targetOnly, unit, "A17", "extra_target_atk_pct")
	end
end

function M.mirrorCast(a1, unit)
	local v1 = {}

	for i2, ally in ipairs(fn18(a1, unit, 40, function(ally2)
		return fn2(ally2) ~= fn2(unit)
	end)) do
		v1[fn2(ally)] = true
	end

	local count = 0

	for idx in pairs(v1) do
		count = count + 1
	end

	local v10 = {
		at = fn5(a1),
		skill = unit.skill,
		hits = {},
		target = fn9(unit),
		symbolBonus = math.min(3, count) * M.value(unit, "M10")
	}

	M.damageActionStart(unit, v10, true, true)

	return v10
end

function M.originalShot(unit, bf)
	local kind = unit.skill and unit.skill.kind

	if M.isV10(unit) then
		if kind == "TripleShot" then
			return unit.dmg or 0
		end

		if kind == "GaleBow" then
			return (unit.dmg or 0) * 0.85
		end

		if kind == "ArrowRain" then
			return (unit.dmg or 0) * 0.6
		end
	end

	return bf.nativePerTarget or 0
end

function M.defensePierce(bf, unit, opts)
	if not unit or not opts or not opts.basicAttack or not M.isV10(unit, bf) then
		return 0
	end

	if opts.awakeningDamage or opts.indirect or opts.dot or opts.burn or opts.bleed or opts.poison or opts.reflected or opts.crossfireAttack or opts.itemDamage or opts.imprintDamage then
		return 0
	end

	return math.max(0, math.min(1, (M.value(unit, "W17") + M.value(unit, "S11")) / 100))
end

function M.pierceDefense(bf, unit, opts, a1, a2)
	a1, a2 = tonumber(a1) or 0, tonumber(a2) or 0

	if a2 <= 0 or a1 <= a2 then
		return a2
	end

	local v1 = M.defensePierce(bf, unit, opts)

	if v1 <= 0 then
		return a2
	end

	return a1 - (a1 - a2) * (1 - v1)
end

function M.slowRelief(unit)
	local awakeningBattle = unit and unit._awakeningBattle

	if not awakeningBattle or not awakeningBattle._awakening or unit.side ~= "ally" or not M.isV10(unit, awakeningBattle) then
		return 0
	end

	local m04Ward = awakeningBattle._awakening.m04Ward

	if not m04Ward or m04Ward.at ~= fn5(awakeningBattle) then
		m04Ward = {
			at = fn5(awakeningBattle),
			of = {}
		}
		awakeningBattle._awakening.m04Ward = m04Ward

		for i2, unit2 in ipairs(awakeningBattle.allies or {}) do
			if M.value(unit2, "M04") > 0 and fn10(unit2) and canCastSkill(unit2) then
				local v1 = fn18(awakeningBattle, unit2, 45, function(ally)
					return fn2(ally) ~= fn2(unit2)
				end)[1]

				if v1 then
					m04Ward.of[v1] = math.max(m04Ward.of[v1] or 0, M.value(unit2, "M04"))
				end
			end
		end
	end

	return math.max(0, math.min(1, math.max(M.value(unit, "H09"), m04Ward.of[unit] or 0) / 100))
end

return M
