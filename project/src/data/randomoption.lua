local M = {}

M.iconCanvasSize = 18
M.catalog = {
	{
		source = "Spawn",
		icon = "src/sprites/icons/randomoption/01attackup.png",
		name = "전투 본능",
		effect = "{atk.png} +6~10%",
		id = "01",
		rarity = "common",
		variants = {
			{
				chance = 0.4,
				value = "+6%"
			},
			{
				chance = 0.25,
				value = "+7%"
			},
			{
				chance = 0.18,
				value = "+8%"
			},
			{
				chance = 0.12,
				value = "+9%"
			},
			{
				chance = 0.05,
				value = "+10%"
			}
		}
	},
	{
		source = "Spawn",
		icon = "src/sprites/icons/randomoption/02hpup.png",
		name = "생존 본능",
		effect = "{hp.png} +8~12%",
		id = "02",
		rarity = "common",
		variants = {
			{
				chance = 0.4,
				value = "+8%"
			},
			{
				chance = 0.25,
				value = "+9%"
			},
			{
				chance = 0.18,
				value = "+10%"
			},
			{
				chance = 0.12,
				value = "+11%"
			},
			{
				chance = 0.05,
				value = "+12%"
			}
		}
	},
	{
		source = "Spawn",
		icon = "src/sprites/icons/randomoption/03aspdup.png",
		name = "반사 신경",
		effect = "{aspd.png} +4~8%",
		id = "03",
		rarity = "common",
		variants = {
			{
				chance = 0.4,
				value = "+4%"
			},
			{
				chance = 0.25,
				value = "+5%"
			},
			{
				chance = 0.18,
				value = "+6%"
			},
			{
				chance = 0.12,
				value = "+7%"
			},
			{
				chance = 0.05,
				value = "+8%"
			}
		}
	},
	{
		source = "Both",
		icon = "src/sprites/icons/randomoption/04firsthit.png",
		name = "개시 일격",
		effect = "첫 공격 피해 {atk.png} +60~120%",
		id = "04",
		rarity = "common",
		variants = {
			{
				chance = 0.4,
				value = "+60%"
			},
			{
				chance = 0.25,
				value = "+75%"
			},
			{
				chance = 0.18,
				value = "+90%"
			},
			{
				chance = 0.12,
				value = "+105%"
			},
			{
				chance = 0.05,
				value = "+120%"
			}
		}
	},
	{
		source = "Both",
		icon = "src/sprites/icons/randomoption/05lasthit.png",
		name = "마무리 일격",
		effect = "마지막 적 피해 {atk.png} +12~24%",
		id = "05",
		rarity = "common",
		variants = {
			{
				chance = 0.4,
				value = "+12%"
			},
			{
				chance = 0.25,
				value = "+15%"
			},
			{
				chance = 0.18,
				value = "+18%"
			},
			{
				chance = 0.12,
				value = "+21%"
			},
			{
				chance = 0.05,
				value = "+24%"
			}
		}
	},
	{
		source = "Both",
		icon = "src/sprites/icons/randomoption/06killhaste.png",
		name = "처치 가속",
		effect = "적 처치 시 5초간 {aspd.png} +15~35%",
		id = "06",
		rarity = "rare",
		variants = {
			{
				chance = 0.4,
				value = "+15%"
			},
			{
				chance = 0.25,
				value = "+20%"
			},
			{
				chance = 0.18,
				value = "+25%"
			},
			{
				chance = 0.12,
				value = "+30%"
			},
			{
				chance = 0.05,
				value = "+35%"
			}
		}
	},
	{
		source = "Both",
		icon = "src/sprites/icons/randomoption/07survive.png",
		name = "불굴",
		effect = "사망시 {hp.png} 1로 한번 1초간 생존",
		id = "07",
		rarity = "common",
		variants = {
			{
				chance = 1,
				value = "1회"
			}
		}
	},
	{
		source = "Both",
		icon = "src/sprites/icons/randomoption/08berserk.png",
		name = "광기",
		effect = "{atk.png} +18~32% / 받는 피해 +10~18%",
		id = "08",
		rarity = "rare",
		variants = {
			{
				dmgTaken = "+10%",
				chance = 0.4,
				value = "+18%"
			},
			{
				dmgTaken = "+12%",
				chance = 0.25,
				value = "+22%"
			},
			{
				dmgTaken = "+14%",
				chance = 0.18,
				value = "+26%"
			},
			{
				dmgTaken = "+16%",
				chance = 0.12,
				value = "+29%"
			},
			{
				dmgTaken = "+18%",
				chance = 0.05,
				value = "+32%"
			}
		}
	},
	{
		source = "Both",
		icon = "src/sprites/icons/randomoption/09bloodrage.png",
		name = "피의 사투",
		effect = "잃은 HP 비례 {atk.png} 최대 +25~45%",
		id = "09",
		rarity = "rare",
		variants = {
			{
				chance = 0.4,
				value = "+25%"
			},
			{
				chance = 0.25,
				value = "+30%"
			},
			{
				chance = 0.18,
				value = "+35%"
			},
			{
				chance = 0.12,
				value = "+40%"
			},
			{
				chance = 0.05,
				value = "+45%"
			}
		}
	},
	{
		source = "Both",
		icon = "src/sprites/icons/randomoption/10battlefervor.png",
		name = "전투 고조",
		effect = "전투 시작 후 2초마다 {atk.png} +3~7% (최대 5중첩)",
		id = "10",
		rarity = "rare",
		variants = {
			{
				chance = 0.4,
				value = "+3%"
			},
			{
				chance = 0.25,
				value = "+4%"
			},
			{
				chance = 0.18,
				value = "+5%"
			},
			{
				chance = 0.12,
				value = "+6%"
			},
			{
				chance = 0.05,
				value = "+7%"
			}
		}
	},
	{
		rarity = "rare",
		source = "Both",
		name = "혈전",
		effect = "쓰러진 아군 1명당 {atk.png} +4~8%",
		id = "11",
		icon = "src/sprites/icons/randomoption/11allydeath.png",
		initiallyUnlocked = false,
		variants = {
			{
				chance = 0.4,
				value = "+4%"
			},
			{
				chance = 0.25,
				value = "+5%"
			},
			{
				chance = 0.18,
				value = "+6%"
			},
			{
				chance = 0.12,
				value = "+7%"
			},
			{
				chance = 0.05,
				value = "+8%"
			}
		}
	},
	{
		icon = "src/sprites/icons/randomoption/12concentrate.png",
		name = "도시락",
		effect = "흡수될 시 흡수 LV +1~5",
		id = "12",
		source = "Spawn",
		rarity = "common",
		permittedGrades = {
			rare = true,
			normal = true,
			advanced = true
		},
		variants = {
			{
				chance = 0.4,
				value = "+1"
			},
			{
				chance = 0.25,
				value = "+2"
			},
			{
				chance = 0.18,
				value = "+3"
			},
			{
				chance = 0.12,
				value = "+4"
			},
			{
				chance = 0.05,
				value = "+5"
			}
		}
	},
	{
		icon = "src/sprites/icons/randomoption/13jungsu.png",
		name = "황금알",
		effect = "흡수될 시 {essence.png} +1~5",
		id = "13",
		source = "Spawn",
		rarity = "common",
		permittedGrades = {
			rare = true,
			normal = true,
			advanced = true
		},
		variants = {
			{
				chance = 0.4,
				value = "+1"
			},
			{
				chance = 0.25,
				value = "+2"
			},
			{
				chance = 0.18,
				value = "+3"
			},
			{
				chance = 0.12,
				value = "+4"
			},
			{
				chance = 0.05,
				value = "+5"
			}
		}
	},
	{
		rarity = "legend",
		incompatibleWith = "32",
		icon = "src/sprites/icons/randomoption/14slotsplus.png",
		initiallyUnlocked = false,
		name = "통솔력",
		effect = "최대 유닛수에 해당 유닛 미적용",
		id = "14",
		source = "Promotion",
		variants = {
			{
				chance = 1,
				value = "적용"
			}
		}
	},
	{
		source = "Promotion",
		icon = "src/sprites/icons/randomoption/15combatshift.png",
		name = "공수 전환",
		effect = "HP 50% 초과: {atk.png} +20%, HP 50% 이하: 받는 피해 -20%",
		id = "15",
		rarity = "legend",
		variants = {
			{
				chance = 1,
				damageReduction = "-20%",
				value = "+20%"
			}
		}
	},
	{
		source = "Both",
		icon = "src/sprites/icons/randomoption/16victoryfeast.png",
		name = "처치 회복",
		effect = "적 처치 시 최대 {hp.png}의 4~8% 회복. 전투당 최대 3회",
		id = "16",
		rarity = "rare",
		variants = {
			{
				chance = 0.4,
				value = "4%"
			},
			{
				chance = 0.25,
				value = "5%"
			},
			{
				chance = 0.18,
				value = "6%"
			},
			{
				chance = 0.12,
				value = "7%"
			},
			{
				chance = 0.05,
				value = "8%"
			}
		}
	},
	{
		source = "Promotion",
		icon = "src/sprites/icons/randomoption/17lonewolf.png",
		name = "독보적",
		effect = "같은 계열의 다른 아군이 없으면 {atk.png} +8~16%, 받는 피해 -3~7%",
		id = "17",
		rarity = "rare",
		variants = {
			{
				chance = 0.4,
				damageReduction = "-3%",
				value = "+8%"
			},
			{
				chance = 0.25,
				damageReduction = "-4%",
				value = "+10%"
			},
			{
				chance = 0.18,
				damageReduction = "-5%",
				value = "+12%"
			},
			{
				chance = 0.12,
				damageReduction = "-6%",
				value = "+14%"
			},
			{
				chance = 0.05,
				damageReduction = "-7%",
				value = "+16%"
			}
		}
	},
	{
		icon = "src/sprites/icons/randomoption/18gold.png",
		name = "비상금",
		effect = "흡수될 시 {gold.png} +50~250",
		id = "18",
		source = "Spawn",
		rarity = "common",
		permittedGrades = {
			rare = true,
			normal = true,
			advanced = true
		},
		variants = {
			{
				chance = 0.4,
				value = "+50"
			},
			{
				chance = 0.25,
				value = "+75"
			},
			{
				chance = 0.18,
				value = "+100"
			},
			{
				chance = 0.12,
				value = "+150"
			},
			{
				chance = 0.05,
				value = "+250"
			}
		}
	},
	{
		source = "Promotion",
		icon = "src/sprites/icons/randomoption/19baseguardian.png",
		name = "기지 수호자",
		effect = "기지 근처의 적을 우선 공격하고, 해당 적에게 주는 피해 {atk.png} +15~35%",
		id = "19",
		rarity = "rare",
		variants = {
			{
				chance = 0.4,
				value = "+15%"
			},
			{
				chance = 0.25,
				value = "+20%"
			},
			{
				chance = 0.18,
				value = "+25%"
			},
			{
				chance = 0.12,
				value = "+30%"
			},
			{
				chance = 0.05,
				value = "+35%"
			}
		}
	},
	{
		source = "Both",
		icon = "src/sprites/icons/randomoption/20judgementprep.png",
		name = "결전의 날",
		effect = "심판 웨이브 전투시 {atk.png} +30~50%",
		id = "20",
		rarity = "legend",
		variants = {
			{
				chance = 0.4,
				value = "+30%"
			},
			{
				chance = 0.25,
				value = "+35%"
			},
			{
				chance = 0.18,
				value = "+40%"
			},
			{
				chance = 0.12,
				value = "+45%"
			},
			{
				chance = 0.05,
				value = "+50%"
			}
		}
	},
	{
		source = "Both",
		icon = "src/sprites/icons/randomoption/21bossprep.png",
		name = "보스 슬레이어",
		effect = "보스 웨이브 전투시 {atk.png} +30~50%",
		id = "21",
		rarity = "legend",
		variants = {
			{
				chance = 0.4,
				value = "+30%"
			},
			{
				chance = 0.25,
				value = "+35%"
			},
			{
				chance = 0.18,
				value = "+40%"
			},
			{
				chance = 0.12,
				value = "+45%"
			},
			{
				chance = 0.05,
				value = "+50%"
			}
		}
	},
	{
		source = "Promotion",
		icon = "src/sprites/icons/randomoption/22skillmastery.png",
		name = "기술 가속",
		effect = "액티브 스킬 쿨타임 -8~16%",
		id = "22",
		requiresActiveSkill = true,
		rarity = "rare",
		variants = {
			{
				chance = 0.4,
				value = "-8%"
			},
			{
				chance = 0.25,
				value = "-10%"
			},
			{
				chance = 0.18,
				value = "-12%"
			},
			{
				chance = 0.12,
				value = "-14%"
			},
			{
				chance = 0.05,
				value = "-16%"
			}
		}
	},
	{
		rarity = "rare",
		source = "Spawn",
		name = "노림수",
		effect = "넛지나 폭파로 새 당첨선을 2회 만들 때마다 {atk.png} +1%.",
		id = "23",
		icon = "src/sprites/icons/randomoption/23calculatedluck.png",
		initiallyUnlocked = false,
		variants = {
			{
				chance = 1,
				value = "+1%"
			}
		}
	},
	{
		source = "Spawn",
		icon = "src/sprites/icons/randomoption/24combatexperience.png",
		name = "전투 경험",
		effect = "적을 10명 처치할 때마다 기본 공격 피해 +1%.",
		id = "24",
		requiresBasicAttack = true,
		rarity = "common",
		variants = {
			{
				chance = 1
			}
		}
	},
	{
		rarity = "rare",
		icon = "src/sprites/icons/randomoption/25predatoryinstinct.png",
		requiresBasicAttack = true,
		initiallyUnlocked = false,
		name = "사냥 본능",
		effect = "기본 공격 시, 공격 가능한 적 중 현재 {hp.png}이 가장 적은 적을 우선 공격합니다.",
		id = "25",
		source = "Both",
		variants = {
			{
				chance = 1
			}
		}
	},
	{
		rarity = "legend",
		source = "Promotion",
		name = "다재다능",
		effect = "자신의 계열과 관계없이 모든 계열의 기본 훈련서 효과를 받습니다.",
		id = "26",
		icon = "src/sprites/icons/randomoption/26versatile.png",
		initiallyUnlocked = false,
		variants = {
			{
				chance = 1
			}
		}
	},
	{
		source = "Both",
		icon = "src/sprites/icons/randomoption/27opportunitystrikes.png",
		name = "기회 포착",
		effect = "디버프 상태인 적에게 기본 공격 피해 +15~35%.",
		id = "27",
		requiresBasicAttack = true,
		rarity = "common",
		variants = {
			{
				chance = 0.4,
				value = "+15%"
			},
			{
				chance = 0.25,
				value = "+20%"
			},
			{
				chance = 0.18,
				value = "+25%"
			},
			{
				chance = 0.12,
				value = "+30%"
			},
			{
				chance = 0.05,
				value = "+35%"
			}
		}
	},
	{
		rarity = "rare",
		icon = "src/sprites/icons/randomoption/28rapidstrikes.png",
		requiresBasicAttack = true,
		initiallyUnlocked = false,
		name = "속공",
		effect = "{aspd.png} +40%. {atk.png} -30%.",
		id = "28",
		source = "Promotion",
		variants = {
			{
				chance = 1
			}
		}
	},
	{
		requiresRangedBasicAttack = true,
		rarity = "rare",
		notForHealers = true,
		icon = "src/sprites/icons/randomoption/29anchoredstance.png",
		initiallyUnlocked = false,
		name = "고정 태세",
		effect = "이동할 수 없는 대신 {dist.png} +40, {atk.png} +15%.",
		id = "29",
		source = "Promotion",
		variants = {
			{
				chance = 1
			}
		}
	},
	{
		source = "Promotion",
		icon = "src/sprites/icons/randomoption/30chaincasting.png",
		name = "연쇄 시전",
		effect = "공격 스킬로 적을 처치하면 해당 스킬의 남은 쿨타임 -15~35%. 스킬 1회당 한 번만 발동합니다.",
		id = "30",
		requiresAttackSkill = true,
		rarity = "rare",
		variants = {
			{
				chance = 0.4,
				value = "-15%"
			},
			{
				chance = 0.25,
				value = "-20%"
			},
			{
				chance = 0.18,
				value = "-25%"
			},
			{
				chance = 0.12,
				value = "-30%"
			},
			{
				chance = 0.05,
				value = "-35%"
			}
		}
	},
	{
		requiresBountySource = true,
		icon = "src/sprites/icons/randomoption/31bounty.png",
		rarity = "common",
		name = "현상금",
		effect = "적을 처치할 때마다 {gold.png} +5~9.",
		id = "31",
		source = "Both",
		permittedGrades = {
			rare = true,
			normal = true,
			advanced = true
		},
		variants = {
			{
				chance = 0.4,
				value = "+5"
			},
			{
				chance = 0.25,
				value = "+6"
			},
			{
				chance = 0.18,
				value = "+7"
			},
			{
				chance = 0.12,
				value = "+8"
			},
			{
				chance = 0.05,
				value = "+9"
			}
		}
	},
	{
		rarity = "rare",
		incompatibleWith = "14",
		icon = "src/sprites/icons/randomoption/32heavyweight.png",
		initiallyUnlocked = false,
		requiresDeploymentRoom = true,
		name = "거물",
		effect = "유닛 슬롯을 2명분 차지하는 대신 {hp.png} +50%, {atk.png} +35%.",
		id = "32",
		source = "Promotion",
		variants = {
			{
				chance = 1
			}
		}
	}
}

function M.isUnlocked(self)
	if self == nil then
		return false
	end

	if self.initiallyUnlocked ~= false then
		return true
	end

	local gBattlefield = rawget(_G, "battlefield")

	if gBattlefield and gBattlefield.sandboxMode then
		return true
	end

	local loaded = package.loaded["src.ui.upgrade"]

	return type(loaded) == "table" and type(loaded.isUnlockNodeOwned) == "function" and loaded.isUnlockNodeOwned("trait", self.id) == true
end

function M.isContextEligible(self, a1, a2)
	if not M.isUnlocked(self) then
		return false
	end

	if self.notForHealers then
		local unit = a1 and (a1.choice or a1.unit)

		if unit and require("src.data.skill").hasHealSkillForUnit(unit) then
			return false
		end
	end

	if self.incompatibleWith then
		if a2 and a2[self.incompatibleWith] and (not a1 or not a1.unit) then
			return false
		end

		local unit2 = a1 and a1.unit

		for i, item in ipairs(unit2 and (unit2.randomOptions or unit2.randomOption and {
			unit2.randomOption
		}) or {}) do
			if tostring(item.id) == self.incompatibleWith then
				return false
			end
		end
	end

	if self.requiresDeploymentRoom then
		return a1 ~= nil and require("src.game.combat").heavyweight.canAcquire(a1.battlefield, a1.unit)
	end

	return true
end

local s1 = {
	"subclass",
	"subclassName",
	"subclassKey",
	"id",
	"name",
	"asset"
}

function M.canBasicAttack(unit)
	if not unit or unit.isSummon or unit.isShadowMinion or unit.isUndyingSoul or unit.isFireSpirit or unit.isTower or unit.isDecoyDummy or unit.isClone then
		return false
	end

	local skill = unit.skill

	if skill and (skill.kind == "SavageTusk" or skill.kind == "MountainRoar") then
		return false
	end

	for i, item in ipairs(s1) do
		local v1 = unit[item]

		if v1 == "야생법사" or v1 == "원시법사" or v1 == "Wild Mage" or v1 == "Primal Mage" then
			return false
		end
	end

	return true
end

function M.canEarnBounty(unit)
	if not unit or unit.isItemEffect or unit.isGuardianGolem or unit.isStructure or unit.isSummon or unit.isShadowMinion or unit.isUndyingSoul or unit.isFireSpirit or unit.isTower or unit.isDecoyDummy or unit.isClone then
		return false
	end

	if M.canBasicAttack(unit) then
		return true
	end

	local skill = unit.skill

	if skill and (skill.kind == "SavageTusk" or skill.kind == "MountainRoar") then
		return true
	end

	for i, item in ipairs(s1) do
		local v1 = unit[item]

		if v1 == "야생법사" or v1 == "원시법사" or v1 == "Wild Mage" or v1 == "Primal Mage" then
			return true
		end
	end

	return false
end

M.RANGED_BASIC_RANGE = 100

function M.canRangedBasicAttack(unit, a1)
	if not M.canBasicAttack(unit) then
		return false
	end

	local role = unit.role or unit.stats and unit.stats.role or unit.base and unit.base.role

	if role then
		return role == "archer" or role == "mage" or role == "ranged"
	end

	local subclassBaseStats = require("src.game.promotion_stats").getSubclassBaseStats({
		id = unit.subclassKey or unit.subclass or unit.asset or unit.id,
		name = unit.subclassName or unit.name
	})

	if subclassBaseStats and subclassBaseStats.distance then
		return subclassBaseStats.distance >= M.RANGED_BASIC_RANGE
	end

	local sym = unit.sym or a1

	return sym == "A" or sym == "M" or sym == "Joker" or sym == "J"
end

function M.isNudgeEnabledForRun()
	local okUpgrade, Upgrade = pcall(require, "src.ui.upgrade")

	if not okUpgrade or not Upgrade or not Upgrade.getNudgeEnabled then
		return false
	end

	local ok, res = pcall(Upgrade.getNudgeEnabled)

	return ok and res == true
end

function M.getCalculatedLuckStacks(self)
	local calculatedLuckStacks = tonumber(self and self.calculatedLuckStacks) or 0

	if calculatedLuckStacks ~= calculatedLuckStacks or calculatedLuckStacks == math.huge then
		return 0
	end

	return math.max(0, math.floor(calculatedLuckStacks))
end

function M.getCalculatedLuckProgress(a1)
	local calculatedLuckStacks = M.getCalculatedLuckStacks(a1)

	return math.floor(calculatedLuckStacks / 2), calculatedLuckStacks % 2
end

function M.getCombatExperienceProgress(self)
	local combatExperienceKills = tonumber(self and self.combatExperienceKills) or 0

	if combatExperienceKills ~= combatExperienceKills or combatExperienceKills == math.huge or combatExperienceKills == -math.huge then
		combatExperienceKills = 0
	end

	local v1 = math.max(0, math.floor(combatExperienceKills))

	return math.floor(v1 / 10), v1 % 10, v1
end

local function fn1(a1)
	if a1 then
		return a1
	end

	if love and love.math and love.math.random then
		return love.math.random
	end

	return math.random
end

local function fn2(a1, a2)
	if not a1 or #a1 == 0 then
		return nil
	end

	local totalWeight = 0

	for i, item in ipairs(a1) do
		local weight = tonumber(item.chance or item.weight) or 1

		if weight > 0 then
			totalWeight = totalWeight + weight
		end
	end

	if totalWeight <= 0 then
		return a1[1]
	end

	local v1 = fn1(a2)() * totalWeight

	for j, item2 in ipairs(a1) do
		local weight2 = tonumber(item2.chance or item2.weight) or 1

		if weight2 > 0 then
			v1 = v1 - weight2

			if v1 <= 0 then
				return item2
			end
		end
	end

	return a1[1]
end

local function fn3(a1, a2, a3)
	if not a1 or #a1 == 0 then
		return nil
	end

	local v1 = {
		legend = 5,
		rare = 25,
		common = 70
	}

	if a3 == 2 then
		v1 = {
			legend = 2,
			rare = 38,
			common = 60
		}
	elseif a3 == 3 then
		v1 = {
			legend = 10,
			rare = 50,
			common = 40
		}
	elseif a3 == 4 then
		v1 = {
			legend = 20,
			rare = 60,
			common = 20
		}
	elseif a3 == 5 then
		v1 = {
			legend = 30,
			rare = 60,
			common = 10
		}
	end

	local grid = {}
	local list = {}
	local total = 0

	for i, item in ipairs(a1) do
		local rarity = (item.rarity or "common"):lower()

		if not grid[rarity] then
			grid[rarity] = {}
		end

		table.insert(grid[rarity], item)
	end

	for k, v in pairs(grid) do
		if #v > 0 and v1[k] then
			table.insert(list, k)

			total = total + v1[k]
		end
	end

	if total <= 0 then
		return a1[math.floor(fn1(a2)() * #a1) + 1]
	end

	local v2 = fn1(a2)() * total
	local v3 = list[1]

	for j, item2 in ipairs(list) do
		local v4 = v1[item2]

		if v2 <= v4 then
			v3 = item2

			break
		else
			v2 = v2 - v4
		end
	end

	local v5 = grid[v3]

	return v5[math.floor(fn1(a2)() * #v5) + 1]
end

function M.rollForSpawn(a1, a2, a3, a4, a5, a6, a7, a8, a9)
	local v1 = a1
	local v2 = a2

	if type(v1) == "string" and v2 == nil then
		v2 = v1
		v1 = nil
	end

	local gTutorial = rawget(_G, "Tutorial")
	local v3 = gTutorial and gTutorial.isRunning and gTutorial.isRunning() == true
	local v4 = M.isNudgeEnabledForRun()
	local list = {}

	for i, item in ipairs(M.catalog) do
		local v5 = not v3 or tostring(item.id) ~= "12" and tostring(item.id) ~= "13"
		local permittedGrades = not item.permittedGrades or v2 and item.permittedGrades[v2]
		local requiresBountySource = (not item.requiresActiveSkill or a4 == true) and (not item.requiresAttackSkill or a6 == true) and (not item.requiresRangedBasicAttack or a7 == true) and (not item.requiresBountySource or a8 == true or a8 == nil and a5 == true)
		local v6 = true

		if a3 then
			v6 = item.source == "Promotion" or item.source == "Both"
		else
			v6 = item.source ~= "Promotion"
		end

		if v5 and permittedGrades and v6 and requiresBountySource and M.isContextEligible(item, a9) and (not item.requiresNudge or v4) and (not item.requiresBasicAttack or a5 == true) then
			table.insert(list, item)
		end
	end

	if #list == 0 then
		for j, item2 in ipairs(M.catalog) do
			local requiresBountySource2 = (not item2.requiresActiveSkill or a4 == true) and (not item2.requiresAttackSkill or a6 == true) and (not item2.requiresRangedBasicAttack or a7 == true) and (not item2.requiresBountySource or a8 == true or a8 == nil and a5 == true)
			local source = a3 and (item2.source == "Promotion" or item2.source == "Both") or not a3 and item2.source ~= "Promotion"

			if requiresBountySource2 and source and M.isContextEligible(item2, a9) and (not item2.requiresNudge or v4) and (not item2.requiresBasicAttack or a5 == true) and (not v3 or tostring(item2.id) ~= "12" and tostring(item2.id) ~= "13") then
				table.insert(list, item2)
			end
		end
	end

	local v7 = fn3(list, v1, a3)

	if not v7 then
		return nil
	end

	local v8 = fn2(v7.variants, v1)

	if not v8 then
		return nil
	end

	local v9 = {
		id = v7.id,
		name = v7.name,
		rarity = v7.rarity,
		effect = v7.effect,
		source = v7.source,
		icon = v7.icon,
		variant = {}
	}

	for k, v in pairs(v8) do
		if k ~= "chance" and k ~= "weight" then
			v9.variant[k] = v
		end
	end

	return v9
end

function M.rollForId(a1, a2)
	local v1

	for i, item in ipairs(M.catalog) do
		if item.id == a1 then
			v1 = item

			break
		end
	end

	if not M.isUnlocked(v1) then
		return nil
	end

	local v2 = fn2(v1.variants, a2)

	if not v2 then
		return nil
	end

	local v3 = {
		id = v1.id,
		name = v1.name,
		rarity = v1.rarity,
		effect = v1.effect,
		source = v1.source,
		icon = v1.icon,
		variant = {}
	}

	for k, v in pairs(v2) do
		if k ~= "chance" and k ~= "weight" then
			v3.variant[k] = v
		end
	end

	return v3
end

local function fn4(a1)
	if type(a1) ~= "table" then
		return {}
	end

	local v1 = {}

	if #a1 > 0 then
		for i, item in ipairs(a1) do
			if item ~= nil then
				v1[tostring(item)] = true
			end
		end
	else
		for k, v in pairs(a1) do
			if v then
				v1[tostring(k)] = true
			end
		end
	end

	return v1
end

function M.rollForSpawnExcluding(a1, a2, a3, a4, a5, a6, a7, a8, a9, a10)
	local v1 = a2
	local v2 = a3

	if type(v1) == "string" and v2 == nil then
		v2 = v1
		v1 = nil
	end

	local v3 = fn4(a1)
	local v4 = M.isNudgeEnabledForRun()
	local gTutorial = rawget(_G, "Tutorial")

	if gTutorial and gTutorial.isRunning and gTutorial.isRunning() == true then
		v3["12"] = true
		v3["13"] = true
	end

	local list = {}

	for i, item in ipairs(M.catalog or {}) do
		local id = item and item.id and not v3[tostring(item.id)]
		local permittedGrades = not item.permittedGrades or v2 and item.permittedGrades[v2]
		local requiresBountySource = (not item.requiresActiveSkill or a5 == true) and (not item.requiresAttackSkill or a7 == true) and (not item.requiresRangedBasicAttack or a8 == true) and (not item.requiresBountySource or a9 == true or a9 == nil and a6 == true)
		local v5 = true

		if a4 then
			v5 = item.source == "Promotion" or item.source == "Both"
		else
			v5 = item.source ~= "Promotion"
		end

		if id and permittedGrades and v5 and requiresBountySource and M.isContextEligible(item, a10, v3) and (not item.requiresNudge or v4) and (not item.requiresBasicAttack or a6 == true) then
			table.insert(list, item)
		end
	end

	if #list == 0 and #M.catalog > 0 then
		for j, item2 in ipairs(M.catalog) do
			local id2 = item2 and item2.id and not v3[tostring(item2.id)]
			local requiresBountySource2 = (not item2.requiresActiveSkill or a5 == true) and (not item2.requiresAttackSkill or a7 == true) and (not item2.requiresRangedBasicAttack or a8 == true) and (not item2.requiresBountySource or a9 == true or a9 == nil and a6 == true)
			local v6 = true

			if not a4 then
				v6 = item2.source ~= "Promotion"
			else
				v6 = item2.source == "Promotion" or item2.source == "Both"
			end

			if id2 and v6 and requiresBountySource2 and M.isContextEligible(item2, a10, v3) and (not item2.requiresNudge or v4) and (not item2.requiresBasicAttack or a6 == true) then
				table.insert(list, item2)
			end
		end
	end

	local v7 = fn3(list, v1, a4)

	if not v7 then
		return nil
	end

	local v8 = fn2(v7.variants, v1)

	if not v8 then
		return nil
	end

	local v9 = {
		id = v7.id,
		name = v7.name,
		rarity = v7.rarity,
		effect = v7.effect,
		source = v7.source,
		icon = v7.icon,
		variant = {}
	}

	for k, v in pairs(v8) do
		if k ~= "chance" and k ~= "weight" then
			v9.variant[k] = v
		end
	end

	return v9
end

function M.rollList(a1, a2, a3, unit)
	local v1 = math.max(0, math.min(5, math.floor(tonumber(a1) or 0)))
	local v2 = {}

	for i = 1, v1 do
		v2[i] = M.rollForSpawn(a2, a3, nil, nil, M.canBasicAttack(unit), nil, nil, M.canEarnBounty(unit))
	end

	return v2
end

function M.normalizeOption(self)
	if not self then
		return self
	end

	local id = tostring(self.id or "")

	if id ~= "10" and id ~= "15" and id ~= "16" and id ~= "17" and id ~= "19" and id ~= "22" then
		return self
	end

	local v1

	for i, item in ipairs(M.catalog or {}) do
		if tostring(item.id or "") == id then
			v1 = item

			break
		end
	end

	if v1 then
		self.name = v1.name
		self.rarity = v1.rarity
		self.effect = v1.effect
		self.source = v1.source
		self.icon = v1.icon
	end

	if id == "10" and self.variant and self.variant.value then
		local value = tonumber(tostring(self.variant.value):match("[-+]?%d+%.?%d*"))

		if value and value >= 0.4 and value <= 0.8 then
			local v2 = math.max(0, math.min(4, math.floor((value - 0.4) * 10 + 0.5)))

			self.variant.value = ("+%d%%"):format(3 + v2)
		end
	elseif id == "15" then
		self.variant = self.variant or {}
		self.variant.value = "+20%"
		self.variant.damageReduction = "-20%"
	elseif id == "16" then
		self.variant = self.variant or {}

		local value2 = tostring(self.variant.value or "")

		if not tonumber(value2:match("%d+%.?%d*")) then
			self.variant.value = "4%"
		end
	elseif id == "17" then
		self.variant = self.variant or {}

		local value3 = tonumber(tostring(self.variant.value or ""):match("[-+]?%d+%.?%d*"))
		local v3 = {
			nil,
			nil,
			nil,
			nil,
			nil,
			nil,
			nil,
			"-3%",
			nil,
			"-4%",
			nil,
			"-5%",
			nil,
			"-6%",
			nil,
			"-7%"
		}

		if not v3[value3] then
			value3 = 8
			self.variant.value = "+8%"
		end

		self.variant.damageReduction = v3[value3]
	elseif id == "19" then
		self.variant = self.variant or {}

		local value4 = tonumber(tostring(self.variant.value or ""):match("[-+]?%d+%.?%d*"))

		if not ({
			[15] = true,
			[25] = true,
			[20] = true,
			[30] = true,
			[35] = true
		})[value4] then
			self.variant.value = "+15%"
		end
	elseif id == "22" then
		self.variant = self.variant or {}

		local value5 = math.abs(tonumber(tostring(self.variant.value or ""):match("[-+]?%d+%.?%d*")) or 0)

		if not ({
			nil,
			nil,
			nil,
			nil,
			nil,
			nil,
			nil,
			true,
			nil,
			true,
			nil,
			true,
			nil,
			true,
			nil,
			true
		})[value5] then
			value5 = 8
		end

		self.variant.value = ("-%d%%"):format(value5)
	end

	return self
end

function M.getIconPath(self)
	self = M.normalizeOption(self)

	return self and self.icon or nil
end

return M
