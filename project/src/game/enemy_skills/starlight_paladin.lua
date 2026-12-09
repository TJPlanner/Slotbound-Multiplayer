-- Submodule: src.game.enemy_skills.starlight_paladin

local M = {}
local Constants = require("src.data.constants")
local Power = require("src.game.power")
local PromotionStats = require("src.game.promotion_stats")
local Faction = require("src.data.faction")
local StarlightPaladinProjectile = require("src.game.projectiles").starlight_paladin_projectile
local s1 = 5
local s2 = 10
local s3 = 4
local s4 = 0.08
local s5 = 6
local s6 = "attack3"
local s7 = 13
local s8 = 0.4
local s9 = 0.9
local s10 = 0.25
local s11 = 2.5
local s12 = 350
local s13 = 0.3
local s14 = {
	W = {
		distance = 50,
		aspd = 1.5,
		hp = 70,
		atk = 9
	},
	A = {
		distance = 150,
		aspd = 1.3,
		hp = 40,
		atk = 8
	},
	S = {
		distance = 55,
		aspd = 1.25,
		hp = 65,
		atk = 12
	},
	M = {
		distance = 140,
		aspd = 1.135,
		hp = 55,
		atk = 17
	},
	H = {
		distance = 55,
		aspd = 1.135,
		hp = 90,
		atk = 17
	},
	D = {
		distance = 60,
		aspd = 1.2,
		hp = 120,
		atk = 23
	},
	Joker = {
		distance = 140,
		aspd = 1,
		hp = 90,
		atk = 32
	},
	J = {
		distance = 140,
		aspd = 1,
		hp = 90,
		atk = 32
	}
}

M.baseUnitStats = s14

local function fn1(a1, a2, a3)
	return {
		id = a1,
		name = a2 or a1,
		key = a3 or a1
	}
end

local s15 = fn1("MiniSwordMan02", "병사", "MiniSwordMan02")
local s16 = fn1("MiniSwordMan03", "기사", "MiniSwordMan03")
local s17 = fn1("MiniArcherMan02", "석궁수", "MiniArcherMan02")
local s18 = fn1("MiniArcherMan03", "장궁병", "MiniArcherMan03")
local s19 = fn1("MiniSpearMan02", "창위병", "MiniSpearMan02")
local s20 = fn1("MiniSpearMan03", "근위병", "MiniSpearMan03")
local s21 = fn1("MiniHorseMan03", "중기병", "MiniHorseMan03")
local s22 = {
	[3] = {
		W = {
			MiniSwordMan03 = s15,
			기사 = s15,
			암기사 = s15,
			성기사 = s15,
			해적왕 = fn1("해적"),
			엘프기사 = fn1("엘프병사"),
			바그 = fn1("사수 병사"),
			템플러 = fn1("성기사"),
			플레어 = fn1("염투사"),
			게이즈 = fn1("마검사"),
			마그누스 = fn1("암검사")
		},
		A = {
			MiniArcherMan03 = s17,
			장궁병 = s17,
			명사수 = fn1("순찰자"),
			["하이 엘프"] = fn1("엘프 궁수"),
			데드아이 = fn1("레인저")
		},
		S = {
			MiniSpearMan03 = s19,
			근위병 = s19,
			허스칼 = s19,
			무법자 = fn1("약탈자"),
			["하이 엘프 보병"] = fn1("엘프 보병"),
			바바리안 = fn1("바이킹"),
			["엘프 근위병"] = fn1("엘프창병"),
			["해골 근위병"] = fn1("엘프창병")
		},
		M = {
			대주술사 = fn1("주술사"),
			대사제 = fn1("치유술사"),
			["엘프 현자"] = fn1("엘프법사"),
			원시법사 = fn1("야생법사"),
			["해골 마도사"] = fn1("엘프 주술사"),
			["현자 엘프"] = fn1("주술사"),
			암흑술사 = fn1("주술사"),
			본메이지 = fn1("주술사")
		},
		H = {
			MiniHorseMan03 = fn1("돌격병"),
			중기병 = fn1("돌격병"),
			워베어 = fn1("돌격병"),
			["무법 기병"] = fn1("도끼 기병"),
			["하이 엘프 기병"] = fn1("엘프 기병"),
			["광폭 기병"] = fn1("야만 기병")
		},
		D = {
			검황 = fn1("황제"),
			장군 = fn1("베테랑"),
			엔트로드 = fn1("엔트"),
			프랑켄슈타인 = fn1("빅터"),
			바그 = fn1("드루이드"),
			망령 = fn1("해적왕"),
			암흑장군 = fn1("황제"),
			우드워든 = fn1("베테랑")
		},
		Joker = {
			Illusionist = fn1("Trickster", "트릭스터", "Trickster"),
			Ringmaster = fn1("FerretTamer", "페럿 조련사", "FerretTamer")
		},
		J = {
			Illusionist = fn1("Trickster", "트릭스터", "Trickster"),
			Ringmaster = fn1("FerretTamer", "페럿 조련사", "FerretTamer")
		}
	},
	[4] = {
		W = {
			플레어 = s16,
			팔라딘 = fn1("성기사"),
			레버넌트 = fn1("성기사"),
			드루이드 = fn1("엘프기사"),
			마검사 = fn1("해골 투사"),
			암검사 = fn1("해골 투사")
		},
		A = {
			["로빈 후드"] = s18,
			바이올 = fn1("엘프 사수")
		},
		S = {
			크러셔 = s20,
			["소울 리퍼"] = fn1("엘프 근위병")
		},
		M = {
			["루나 현자"] = fn1("대주술사")
		},
		H = {
			그리즐 = s21,
			["데스 나이트"] = fn1("해골 중기병")
		},
		D = {
			글로리 = fn1("성황"),
			글룸 = fn1("검황")
		}
	},
	[5] = {
		W = {
			마그누스 = fn1("드루이드")
		},
		A = {
			["그린 섀도우"] = fn1("로빈 후드"),
			["바이올렛 둠"] = fn1("바이올")
		},
		S = {
			글로리 = fn1("크러셔")
		},
		M = {
			안틀러 = fn1("루나 현자")
		},
		H = {
			우르간 = fn1("그리즐"),
			["데스 로드"] = fn1("데스 나이트")
		},
		D = {
			루시엘 = fn1("글로리"),
			카오스 = fn1("글룸")
		}
	}
}
local s23 = {
	[2] = {
		W = s15,
		A = s17,
		S = s19,
		M = fn1("주술사"),
		H = fn1("돌격병"),
		D = fn1("황제"),
		Joker = fn1("Trickster", "트릭스터", "Trickster"),
		J = fn1("Trickster", "트릭스터", "Trickster")
	},
	[3] = {
		W = s16,
		A = s18,
		S = s20,
		M = fn1("현자 엘프"),
		H = s21,
		D = fn1("검황"),
		Joker = fn1("Illusionist", "환술사", "Illusionist"),
		J = fn1("Illusionist", "환술사", "Illusionist")
	}
}

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and not unit._venomMawSwallowed and not unit.isUndyingSoul and (tonumber(unit.hp) == nil or (tonumber(unit.hp) or 0) > 0)
end

local function fn2(unit)
	return math.max(1, math.floor(tonumber(unit and (unit.rank or unit.star)) or 1))
end

local function fn3(unit)
	if unit and unit.jackpot5th == true then
		return "prism"
	end

	local grade = tostring(unit and unit.grade or "normal"):lower()

	if grade == "legend" or grade == "l" then
		return "legendary"
	end

	if grade == "r" then
		return "rare"
	end

	return grade
end

M.RANK_ONE_CLASS = {
	W = {
		prism = "슬레이어",
		rare = "투사",
		legendary = "해골 투사",
		advanced = "철퇴병"
	},
	A = {
		prism = "명궁",
		rare = "총포수",
		legendary = "해골궁수",
		advanced = "정찰병"
	},
	S = {
		prism = "랜서",
		rare = "창투사",
		legendary = "백골 창병",
		advanced = "보병"
	},
	M = {
		prism = "금단술사",
		rare = "비술사",
		legendary = "해골술사",
		advanced = "마도사"
	},
	H = {
		prism = "환수기병",
		rare = "경기병",
		legendary = "사령기병",
		advanced = "철기병"
	},
	D = {
		prism = "천사",
		rare = "수호자",
		legendary = "셰이드",
		advanced = "드루이드"
	}
}

local function fn4(unit)
	local sym = M.RANK_ONE_CLASS[unit and unit.sym]
	local v1 = sym and sym[fn3(unit)]

	return v1 and fn1(v1) or nil
end

local s24 = {
	S = "MiniSpearMan",
	A = "MiniArcherMan",
	W = "MiniSwordMan",
	M = "MiniMage",
	D = "결투사",
	H = "기병"
}

function M.lineageParent(unit)
	if not M._lineage then
		local Promotion = require("src.game.promotion")
		local v1 = {}

		for k, v in pairs(M.RANK_ONE_CLASS) do
			v1[k] = v1[k] or {}

			for i, item in ipairs({
				"normal",
				"advanced",
				"rare",
				"legendary",
				"prism"
			}) do
				local v2 = item == "normal" and s24[k] or v[item]

				if v2 then
					local v3 = {
						rank = 1,
						sym = k,
						grade = item,
						subclass = v2,
						subclassName = v2,
						subclassKey = v2
					}

					for j, getPromotionOption in ipairs(Promotion.getPromotionOptions(v3, 2) or {}) do
						local v4 = fn1(getPromotionOption.id, getPromotionOption.name, getPromotionOption.asset or getPromotionOption.id)
						local v5 = {
							rank = 2,
							sym = k,
							grade = item,
							subclass = v4.id,
							subclassName = v4.name,
							subclassKey = v4.key
						}

						for i2, getPromotionOption2 in ipairs(Promotion.getPromotionOptions(v5, 3) or {}) do
							for i3, item2 in ipairs({
								getPromotionOption2.id,
								getPromotionOption2.name,
								getPromotionOption2.asset
							}) do
								if item2 and v1[k][item2] == nil then
									v1[k][item2] = v4
								end
							end
						end
					end
				end
			end
		end

		M._lineage = v1
	end

	local sym = M._lineage[unit and unit.sym]

	if not sym then
		return nil
	end

	for i4, item3 in ipairs({
		unit.subclassKey,
		unit.subclass,
		unit.subclassName
	}) do
		if item3 and sym[item3] then
			return sym[item3]
		end
	end

	return nil
end

local function fn5(unit, a1)
	if a1 <= 2 then
		return fn4(unit)
	end

	if a1 == 3 then
		local v1 = M.lineageParent(unit)

		if v1 then
			return v1
		end
	end

	local v2 = s22[a1]
	local sym = v2 and v2[unit and unit.sym]

	if sym then
		local v3 = {
			unit.subclassKey,
			unit.subclass,
			unit.subclassName
		}

		for i, item in ipairs(v3) do
			if item and sym[item] then
				return sym[item]
			end
		end
	end

	local v4 = math.max(1, a1 - 1)
	local v5 = s23[v4]

	return v5 and v5[unit and unit.sym] or nil
end

local function fn6(unit, a1, a2, a3)
	local v1
	local v2

	if a1 then
		v1 = a1.key or a1.id
		v2 = a1.name or a1.id
	elseif a3 then
		v1 = unit and (unit.subclassKey or unit.subclass)
		v2 = unit and (unit.subclassName or unit.subclass)
	end

	if v1 or v2 then
		local subclassBaseStats = PromotionStats.getSubclassBaseStats({
			id = v1 or "",
			name = v2 or ""
		})

		if subclassBaseStats then
			return subclassBaseStats
		end
	end

	if (tonumber(a2) or 1) <= 1 then
		return s14[unit and unit.sym]
	end

	return nil
end

local function fn7(unit, a1)
	if not a1 then
		unit.subclass = nil
		unit.subclassName = nil
		unit.subclassKey = nil
	else
		unit.subclass = a1.id
		unit.subclassName = a1.name
		unit.subclassKey = a1.key
	end

	Faction.apply(unit)
end

local function fn8(unit, a1)
	if (tonumber(a1) or 0) >= 70 then
		return "archer"
	end

	if unit and unit.sym == "S" then
		return "spear"
	end

	return "warrior"
end

local function fn9(unit)
	if not unit then
		return
	end

	unit.target = nil
	unit.pendingTarget = nil
	unit.shotPending = false
	unit._meleeLoop = nil
	unit._pendingSpearHit = nil

	if unit.anim then
		unit.anim.name = "idle"
		unit.anim.frame = 1
		unit.anim.t = 0
		unit.anim.reverse = nil
		unit.anim._desynced = true
	end
end

local function fn10(unit, a1)
	if not unit then
		return
	end

	unit._shrinkScalePoof = {
		t = 0,
		starlightTheft = true,
		dur = s8,
		kind = a1
	}
end

local function fn11(unit)
	unit.target = nil
	unit.pendingTarget = nil
	unit.shotPending = false
	unit._meleeLoop = nil
	unit._pendingGoblinHit = nil
	unit._pendingOrcHit = nil
	unit._pendingHowlHit = nil
	unit._pendingJesterPrankHit = nil
end

local function fn12(unit, a1)
	if not unit or not unit.anim then
		return
	end

	unit.anim.name = s6
	unit.anim.frame = math.max(1, math.min(s7, math.floor(tonumber(a1) or 1)))
	unit.anim.t = 0
	unit.anim.reverse = nil
	unit.anim._desynced = true
end

local function fn13(a1, a2)
	local allySize32 = tonumber(a1 and a1.ui and a1.ui.battle and a1.ui.battle.allySize32) or 32

	if a1 and type(a1.entityGroundPoint) == "function" then
		local v1, v2 = a1:entityGroundPoint(a2, allySize32)

		if v1 and v2 then
			return v1, v2
		end
	end

	return tonumber(a2 and a2.x) or 0, tonumber(a2 and a2.y) or 0
end

local function fn14(a1, a2, a3)
	local v1, v2 = fn13(a1, a2)
	local v3, v4 = fn13(a1, a3)
	local rangeEllipseYScale = tonumber(a1 and a1.ui and a1.ui.battle and a1.ui.battle.rangeEllipseYScale) or 0.5
	local v5 = math.max(0.1, math.min(1, rangeEllipseYScale))
	local v6 = v3 - v1
	local v7 = (v4 - v2) / v5

	return v6 * v6 + v7 * v7
end

local function fn15(a1)
	if a1 <= 1 then
		return 1
	end

	if love and love.math and love.math.random then
		return love.math.random(a1)
	end

	return math.random(a1)
end

local function fn16(unit, a1)
	local v1 = (Constants and Constants.evolution or {}).rankMultipliers or {}
	local grade = v1[unit and unit.grade or "normal"] or v1.normal or {}
	local v2 = tonumber(grade[a1])
	local v3 = tonumber(grade[a1 - 1])

	if v2 and v2 > 0 and v3 and v3 > 0 then
		return math.max(0.05, math.min(0.95, v3 / v2))
	end

	return 0.5
end

local function fn17(unit, a1)
	local hp = math.max(0, tonumber(unit and (unit.maxhp or unit.hp)) or 0)
	local dmg = math.max(0, tonumber(unit and unit.dmg) or 0)
	local atkPeriod = tonumber(unit and unit.atkPeriod)
	local v1 = atkPeriod and atkPeriod > 0 and 1 / atkPeriod or 0
	local v2 = Power.power(hp, dmg, v1)
	local v3 = v2 * math.max(0.05, math.min(0.95, a1))

	if v2 <= 0 or hp <= 0 or dmg <= 0 or v1 <= 0 then
		return math.max(0.05, math.min(0.95, a1^0.425531914893617))
	end

	local v4 = 0.05
	local v5 = 1

	for i = 1, 24 do
		local v6 = (v4 + v5) * 0.5

		if v3 > Power.power(hp * v6, dmg * v6, v1 * v6) then
			v4 = v6
		else
			v5 = v6
		end
	end

	return (v4 + v5) * 0.5
end

local function fn18(unit)
	local atkPeriod = tonumber(unit and unit.atkPeriod)
	local v1 = atkPeriod and atkPeriod > 0 and 1 / atkPeriod or 0
	local v2, v3, v4 = Power.power(tonumber(unit and (unit.maxhp or unit.hp)) or 0, tonumber(unit and unit.dmg) or 0, v1)

	unit.power = v2
	unit._powerRaw = v3
	unit._powerMeta = v4
end

function M.cleanseCombatStats(unit)
	local starlightTheft = unit and unit._starlightTheft

	if not starlightTheft or (starlightTheft.t or 0) <= 0 then
		return false
	end

	local damageScale = math.max(0.0001, tonumber(starlightTheft.damageScale) or 1)
	local aspdScale = math.max(0.0001, tonumber(starlightTheft.aspdScale) or 1)
	local v1 = false

	if damageScale < 1 then
		unit.dmg = math.max(0, (unit.dmg or 0) / damageScale)
		starlightTheft.damageScale = 1
		v1 = true
	end

	if aspdScale < 1 then
		if unit.atkPeriod and unit.atkPeriod > 0 then
			unit.atkPeriod = unit.atkPeriod * aspdScale
			unit.atkTicks = math.max(1, math.floor(unit.atkPeriod * 60 + 0.5))
			unit.coolTicks = math.max(0, math.floor((unit.coolTicks or 0) * aspdScale + 0.5))
		end

		starlightTheft.aspdScale = 1
		v1 = true
	end

	if v1 then
		fn18(unit)
	end

	return v1
end

local function fn19(owner, unit)
	if require("src.game.combat").wooden_watchtower.mounted(unit) then
		return false
	end

	if not isUnitAlive(unit) or fn2(unit) < 2 or unit._starlightTheft then
		return false
	end

	local v1 = fn2(unit)
	local starlightTheftDuration = math.max(0.1, tonumber(owner and owner.starlightTheftDuration) or s3)
	local v2 = fn5(unit, v1)
	local v3 = fn6(unit, nil, v1, true)
	local v4 = fn6(unit, v2, v1 - 1, false)
	local v5 = fn17(unit, fn16(unit, v1))
	local v6 = v5
	local v7 = v5
	local v8 = v5

	if v3 and v4 and (tonumber(v3.hp) or 0) > 0 and (tonumber(v3.atk) or 0) > 0 and (tonumber(v3.aspd) or 0) > 0 then
		v6 = math.max(0.05, (tonumber(v4.hp) or 0) / v3.hp)
		v7 = math.max(0.05, (tonumber(v4.atk) or 0) / v3.atk)
		v8 = math.max(0.05, (tonumber(v4.aspd) or 0) / v3.aspd)
	end

	local v9 = {
		owner = owner,
		t = starlightTheftDuration,
		dur = starlightTheftDuration,
		hpScale = v6,
		damageScale = v7,
		aspdScale = v8,
		hadRank = unit.rank ~= nil,
		originalRank = unit.rank,
		hadStar = unit.star ~= nil,
		originalStar = unit.star,
		originalSubclass = unit.subclass,
		originalSubclassName = unit.subclassName,
		originalSubclassKey = unit.subclassKey,
		originalDistance = unit.distance,
		originalRole = unit.role,
		originalFaction = unit.faction
	}

	unit._starlightTheft = v9

	require("src.game.combat").spitecap.onDebuff(unit, nil, "_starlightTheft")

	unit.rank = v1 - 1

	if v9.hadStar then
		unit.star = v1 - 1
	end

	fn7(unit, v2)

	local hp = math.max(1, tonumber(unit.maxhp or unit.hp) or 1)
	local hp2 = math.max(0, math.min(1, (tonumber(unit.hp) or hp) / hp))

	unit.maxhp = math.max(1, hp * v6)
	unit.hp = math.max(0, math.min(unit.maxhp, unit.maxhp * hp2))
	unit.dmg = math.max(0, (tonumber(unit.dmg) or 0) * v7)

	local atkPeriod = tonumber(unit.atkPeriod)

	if atkPeriod and atkPeriod > 0 then
		unit.atkPeriod = atkPeriod / v8
		unit.atkTicks = math.max(1, math.floor(unit.atkPeriod * 60 + 0.5))
		unit.coolTicks = math.max(0, math.floor((tonumber(unit.coolTicks) or 0) / v8 + 0.5))
	end

	if v4 and v4.distance ~= nil then
		unit.distance = v4.distance
		unit.role = fn8(unit, unit.distance)
	end

	unit.hpbarShowT = math.max(tonumber(unit.hpbarShowT) or 0, starlightTheftDuration)

	fn9(unit)
	fn10(unit, "shrink")
	fn18(unit)
	require("src.game.combat").antidote_fruit.onDebuff(unit)

	return true
end

local function fn20(unit, starlightTheft)
	if not unit or not starlightTheft then
		return
	end

	local hpScale = math.max(0.0001, tonumber(starlightTheft.hpScale) or 1)
	local damageScale = math.max(0.0001, tonumber(starlightTheft.damageScale) or 1)
	local aspdScale = math.max(0.0001, tonumber(starlightTheft.aspdScale) or 1)
	local hp = math.max(1, tonumber(unit.maxhp or unit.hp) or 1)
	local hp2 = math.max(0, math.min(1, (tonumber(unit.hp) or hp) / hp))

	unit.maxhp = math.max(1, hp / hpScale)
	unit.hp = math.max(0, math.min(unit.maxhp, unit.maxhp * hp2))
	unit.dmg = math.max(0, (tonumber(unit.dmg) or 0) / damageScale)

	local atkPeriod = tonumber(unit.atkPeriod)

	if atkPeriod and atkPeriod > 0 then
		unit.atkPeriod = atkPeriod * aspdScale
		unit.atkTicks = math.max(1, math.floor(unit.atkPeriod * 60 + 0.5))
		unit.coolTicks = math.max(0, math.floor((tonumber(unit.coolTicks) or 0) * aspdScale + 0.5))
	end

	if starlightTheft.hadRank then
		unit.rank = starlightTheft.originalRank
	else
		unit.rank = nil
	end

	if starlightTheft.hadStar then
		unit.star = starlightTheft.originalStar
	else
		unit.star = nil
	end

	unit.subclass = starlightTheft.originalSubclass
	unit.subclassName = starlightTheft.originalSubclassName
	unit.subclassKey = starlightTheft.originalSubclassKey
	unit.distance = starlightTheft.originalDistance
	unit.role = starlightTheft.originalRole
	unit.faction = starlightTheft.originalFaction
	unit._starlightTheft = nil
	unit._starlightReturn = {
		t = 0,
		owner = starlightTheft.owner
	}

	fn9(unit)
	fn10(unit, "grow")
	fn18(unit)
end

function M.matches(unit)
	if not unit then
		return false
	end

	local kind = tostring(unit.kind or "")
	local skin = tostring(unit.skin or "")

	return kind == "Starlight Paladin" or kind == "별빛 성기사" or kind == "별빛 성기사 (Starlight Paladin)" or skin == "Starlight Paladin" or skin == "별빛 성기사" or skin == "별빛 성기사 (Starlight Paladin)"
end

function M.findTarget(bf, unit, a1)
	a1 = require("src.game.combat").wooden_watchtower.targets(unit, a1, nil, bf)

	if not bf or not isUnitAlive(unit) then
		return nil
	end

	local v1 = 1
	local list = {}

	for i, unit2 in ipairs(a1 or {}) do
		local v2 = fn2(unit2)

		if unit2.side == "ally" and isUnitAlive(unit2) and v2 >= 2 and not unit2._starlightTheft and not require("src.game.unit_abilities").dimensional_duel.separated(bf, unit, unit2) then
			if v1 < v2 then
				v1 = v2
				list = {
					unit2
				}
			elseif v2 == v1 then
				list[#list + 1] = unit2
			end
		end
	end

	if #list <= 0 then
		return nil
	end

	return list[fn15(#list)]
end

local function fn21(unit, target, starlightTheftCd)
	unit._starlightTheftCast = {
		t = 0,
		fired = false,
		target = target
	}
	unit._starlightTheftNext = unit._starlightTheftClock + starlightTheftCd
	unit._bossSkillBusy = true
	unit._bossSkillManualAnim = true

	fn11(unit)

	unit.facing = (tonumber(target.x) or 0) >= (tonumber(unit.x) or 0) and 1 or -1

	fn12(unit, 1)
end

local function fn22(unit)
	unit._starlightTheftCast = nil
	unit._bossSkillBusy = nil
	unit._bossSkillManualAnim = nil

	if isUnitAlive(unit) and unit.anim then
		unit.anim.name = "idle"
		unit.anim.frame = 1
		unit.anim.t = 0
		unit.anim.reverse = nil
		unit.anim._desynced = true
	end
end

function M.update(bf, unit, a1, a2, a3, a4)
	if not bf or not M.matches(unit) or not isUnitAlive(unit) then
		return false
	end

	local v1 = math.max(0, tonumber(a1) or 0)
	local remainingCd = math.max(0, (tonumber(unit._starlightBasicKnockbackIcdT) or 0) - v1)

	unit._starlightBasicKnockbackIcdT = remainingCd > 0 and remainingCd or nil

	local starlightTheftCd = math.max(0.1, tonumber(unit.starlightTheftCd) or s2)

	unit._starlightTheftClock = tonumber(unit._starlightTheftClock) or 0
	unit._starlightTheftNext = tonumber(unit._starlightTheftNext) or math.max(0.1, tonumber(unit.starlightTheftFirstDelay) or s1)

	if a4 then
		unit._starlightTheftClock = unit._starlightTheftClock + v1
	end

	local starlightTheftCast = unit._starlightTheftCast

	if not starlightTheftCast then
		unit._bossSkillBusy = nil
		unit._bossSkillManualAnim = nil

		if a4 and unit._starlightTheftClock >= unit._starlightTheftNext then
			local target = M.findTarget(bf, unit, bf.allies)

			if target then
				fn21(unit, target, starlightTheftCd)

				return true
			end
		end

		return false
	end

	unit._bossSkillBusy = true
	unit._bossSkillManualAnim = true

	fn11(unit)

	if not a4 then
		return true
	end

	starlightTheftCast.t = (tonumber(starlightTheftCast.t) or 0) + v1

	local starlightTheftFrameDur = math.max(0.01, tonumber(unit.starlightTheftFrameDur) or s4)
	local starlightTheftReleaseFrame = math.max(1, math.min(s7, math.floor(tonumber(unit.starlightTheftReleaseFrame) or s5)))
	local v2 = math.min(s7, 1 + math.floor(starlightTheftCast.t / starlightTheftFrameDur + 1e-06))

	if not starlightTheftCast.fired and starlightTheftReleaseFrame <= v2 then
		v2 = starlightTheftReleaseFrame
	end

	fn12(unit, v2)

	if v2 == starlightTheftReleaseFrame and not starlightTheftCast.fired then
		local target2 = M.findTarget(bf, unit, bf.allies)

		if target2 then
			unit.facing = (tonumber(target2.x) or 0) >= (tonumber(unit.x) or 0) and 1 or -1

			StarlightPaladinProjectile.spawn(bf, unit, target2)
		end

		starlightTheftCast.fired = true
	end

	if starlightTheftCast.t >= starlightTheftFrameDur * s7 then
		fn22(unit)
	end

	return true
end

function M.onProjectileHit(owner, a1, unit)
	if not a1 or not a1.starlightTheftProjectile or not unit or not isUnitAlive(unit) or not (fn2(unit) >= 2) then
		return false
	end

	if owner and require("src.game.unit_abilities").dimensional_duel.separated(nil, owner, unit) then
		return false
	end

	return fn19(owner, unit)
end

function M.afterBasicAttackHit(a1, unit, unit2)
	if not a1 or not M.matches(unit) or not isUnitAlive(unit) or not isUnitAlive(unit2) then
		return false
	end

	if (tonumber(unit._starlightBasicKnockbackIcdT) or 0) > 0 then
		return false
	end

	if require("src.game.unit_abilities").dimensional_duel.separated(a1, unit, unit2) then
		return false
	end

	local v1 = math.max(0, math.min(1, tonumber(unit.starlightBasicKnockbackChance) or s10))
	local v2

	if love and love.math and love.math.random then
		v2 = love.math.random()
	else
		v2 = math.random()
	end

	if v1 <= v2 then
		return false
	end

	local v3 = (tonumber(unit2.x) or 0) - (tonumber(unit.x) or 0)
	local v4 = (tonumber(unit2.y) or 0) - (tonumber(unit.y) or 0)
	local dist = math.sqrt(v3 * v3 + v4 * v4)
	local v5
	local v6

	if dist > 0.001 then
		v5, v6 = v3 / dist, v4 / dist
	else
		v5 = (tonumber(unit.facing) or -1) >= 0 and 1 or -1
		v6 = 0
	end

	local starlightBasicKnockbackForce = math.max(0, tonumber(unit.starlightBasicKnockbackForce) or s12)
	local v7 = math.max(0.01, tonumber(unit.starlightBasicKnockbackDuration) or s13)

	unit2._kb = unit2._kb or {}
	unit2._kb.vx = (tonumber(unit2._kb.vx) or 0) + v5 * starlightBasicKnockbackForce
	unit2._kb.vy = (tonumber(unit2._kb.vy) or 0) + v6 * starlightBasicKnockbackForce * 0.5
	unit2._kb.t = 0
	unit2._kb.dur = math.max(v7, tonumber(unit2._kb.dur) or 0)
	unit._starlightBasicKnockbackIcdT = math.max(0.01, tonumber(unit.starlightBasicKnockbackIcd) or s11)

	return true
end

function M.updateWorld(bf, a1)
	if not bf then
		return
	end

	local v1 = math.max(0, tonumber(a1) or 0)

	for i, unit in ipairs(bf.allies or {}) do
		local shrinkScalePoof = unit._shrinkScalePoof

		if shrinkScalePoof and shrinkScalePoof.starlightTheft then
			shrinkScalePoof.t = (tonumber(shrinkScalePoof.t) or 0) + v1

			if shrinkScalePoof.t >= (tonumber(shrinkScalePoof.dur) or s8) then
				unit._shrinkScalePoof = nil
			end
		end

		local starlightTheft = unit._starlightTheft

		if starlightTheft then
			starlightTheft.t = math.max(0, (tonumber(starlightTheft.t) or 0) - v1)

			if starlightTheft.t <= 0 then
				fn20(unit, starlightTheft)
			end
		end

		local starlightReturn = unit._starlightReturn

		if starlightReturn then
			starlightReturn.t = (tonumber(starlightReturn.t) or 0) + v1

			if starlightReturn.t >= s9 then
				unit._starlightReturn = nil
			end
		end
	end
end

function M.drawAbove(a1)
	local StarlightPaladin = require("src.ui.effects").starlight_paladin

	if StarlightPaladin.hides() then
		return StarlightPaladin.drawAbove(a1, M.matches)
	end
end

function M.releaseOnDeath(self)
	if not self then
		return
	end

	self._starlightTheftCast = nil
	self._starlightBasicKnockbackIcdT = nil
	self._bossSkillBusy = nil
	self._bossSkillManualAnim = nil
end

M.constants = {
	FIRST_DELAY = s1,
	COOLDOWN = s2,
	DURATION = s3,
	FRAME_DURATION = s4,
	RELEASE_FRAME = s5,
	CAST_ANIMATION = s6,
	CAST_FINAL_FRAME = s7,
	BASIC_KNOCKBACK_CHANCE = s10,
	BASIC_KNOCKBACK_ICD = s11,
	BASIC_KNOCKBACK_FORCE = s12,
	BASIC_KNOCKBACK_DURATION = s13
}
M.previousClass = fn5

return M
