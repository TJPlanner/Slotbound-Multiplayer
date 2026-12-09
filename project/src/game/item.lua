if jit then
	jit.off(true, true)
end

local Assets = require("src.data.assets")
local M = {}
local s1 = {
	C = {
		label = "COMMON",
		color = {
			1,
			1,
			1,
			1
		}
	},
	U = {
		label = "UNCOMMON",
		color = {
			0.55,
			0.9,
			0.55,
			1
		}
	},
	R = {
		label = "RARE",
		color = {
			0.55,
			0.65,
			0.95,
			1
		}
	},
	L = {
		label = "LEGEND",
		color = {
			0.95,
			0.65,
			0.25,
			1
		}
	}
}
local s2 = {
	BATTLE = {
		ko = "전투",
		en = "BATTLE"
	},
	TRAINING = {
		ko = "훈련",
		en = "TRAINING"
	}
}
local s3 = {}
local s4 = {}
local s5 = {
	{
		cooldownSec = 0,
		iconH = 32,
		currency = "정수",
		initiallyUnlocked = true,
		stage = "all",
		price = 2,
		rarity = "C",
		name = "굳센 주먹 (Sturdy Fist)",
		key = "SturdyFist",
		iconW = 32,
		id = "01",
		icon = "src/sprites/icons/relics icon/item icons/01 Sturdy Fist.png",
		type = "BATTLE",
		maxLevel = 3,
		effect = "모든 아군의 기본 공격 피해가 6% 증가합니다. (Lv.1)",
		typeKo = s2.BATTLE.ko,
		prices = {
			2,
			3,
			4
		},
		buildTypes = {
			"기본 공격",
			"범용 보강"
		},
		basicAttackDamageBonus = {
			0.06,
			0.09,
			0.12
		},
		gearLevel = {
			basicAttackDamageBonus = 0.15
		},
		getEffectDescription = function(a1, a2)
			a2 = a2 or 1

			local basicAttackDamageBonus = a1.basicAttackDamageBonus or {
				0.06,
				0.09,
				0.12
			}
			local v1 = basicAttackDamageBonus[math.max(1, math.min(a2, #basicAttackDamageBonus))] or basicAttackDamageBonus[#basicAttackDamageBonus] or 0

			return string.format("모든 아군의 기본 공격 피해가 %d%% 증가합니다. (Lv.%d)", math.floor(v1 * 100 + 0.5), a2)
		end,
		updateEffectString = function(a1)
			a1.effect = a1:getEffectDescription(a1.level)
		end
	},
	{
		cooldownSec = 0,
		currency = "정수",
		iconH = 32,
		initiallyUnlocked = true,
		stage = "all",
		price = 2,
		rarity = "C",
		shieldDuration = 5,
		name = "튼튼한 방패 (Sturdy Shield)",
		key = "SturdyShield",
		iconW = 32,
		id = "02",
		icon = "src/sprites/icons/relics icon/item icons/02 Sturdy Shield.png",
		type = "BATTLE",
		maxLevel = 3,
		effect = "전투 시작 시 모든 아군이 최대 {hp.png}의 8% 보호막을 얻습니다. 보호막은 처음 피해를 받은 뒤 5초간 유지됩니다. (Lv.1)",
		typeKo = s2.BATTLE.ko,
		prices = {
			2,
			3,
			4
		},
		buildTypes = {
			"보호막",
			"첫 교전",
			"생존"
		},
		shieldMaxHpRatio = {
			0.08,
			0.12,
			0.16
		},
		gearLevel = {
			shieldMaxHpRatio = 0.2
		},
		getEffectDescription = function(a1, a2)
			a2 = a2 or 1

			local shieldMaxHpRatio = a1.shieldMaxHpRatio or {
				0.08,
				0.12,
				0.16
			}
			local v1 = shieldMaxHpRatio[math.max(1, math.min(a2, #shieldMaxHpRatio))] or shieldMaxHpRatio[#shieldMaxHpRatio] or 0

			return string.format("전투 시작 시 모든 아군이 최대 {hp.png}의 %d%% 보호막을 얻습니다. 보호막은 처음 피해를 받은 뒤 5초간 유지됩니다. (Lv.%d)", math.floor(v1 * 100 + 0.5), a2)
		end,
		updateEffectString = function(a1)
			a1.effect = a1:getEffectDescription(a1.level)
		end
	},
	{
		cooldownSec = 0,
		currency = "정수",
		iconH = 32,
		initiallyUnlocked = true,
		stage = "all",
		price = 2,
		rarity = "C",
		name = "응급 처치 (First Aid)",
		key = "FirstAid",
		iconW = 32,
		id = "03",
		icon = "src/sprites/icons/relics icon/item icons/03 First Aid.png",
		type = "BATTLE",
		maxLevel = 3,
		effect = "전투당 1회, 처음 {hp.png} 30% 이하가 된 아군을 최대 {hp.png}의 20%만큼 즉시 회복시킵니다. (Lv.1)",
		typeKo = s2.BATTLE.ko,
		prices = {
			2,
			3,
			4
		},
		buildTypes = {
			"긴급 회복",
			"핵심 유닛 보호"
		},
		healPct = {
			0.2,
			0.28,
			0.36
		},
		gearLevel = {
			healPct = 0.44
		},
		getEffectDescription = function(a1, a2)
			a2 = a2 or 1

			local healPct = a1.healPct or {
				0.2,
				0.28,
				0.36
			}
			local v1 = healPct[math.max(1, math.min(a2, #healPct))] or healPct[#healPct] or 0

			return string.format("전투당 1회, 처음 {hp.png} 30%% 이하가 된 아군을 최대 {hp.png}의 %d%%만큼 즉시 회복시킵니다. (Lv.%d)", math.floor(v1 * 100 + 0.5), a2)
		end,
		updateEffectString = function(a1)
			a1.effect = a1:getEffectDescription(a1.level)
		end
	},
	{
		cooldownSec = 0,
		currency = "정수",
		triggerCooldown = 3,
		iconH = 32,
		initiallyUnlocked = true,
		stage = "all",
		price = 2,
		rarity = "C",
		shieldDuration = 4,
		name = "부서진 방패 (Broken Shield)",
		key = "BrokenShield",
		iconW = 32,
		id = "04",
		icon = "src/sprites/icons/relics icon/item icons/04 Broken Shield.png",
		type = "BATTLE",
		maxLevel = 3,
		effect = "아군의 보호막이 깨지면, {hp.png} 비율이 가장 낮은 다른 아군 1명이 최대 {hp.png}의 6% 보호막을 얻습니다. (Lv.1)",
		typeKo = s2.BATTLE.ko,
		prices = {
			2,
			3,
			4
		},
		buildTypes = {
			"보호막 전달",
			"전열·후열 연계"
		},
		shieldMaxHpRatio = {
			0.06,
			0.09,
			0.12
		},
		gearLevel = {
			shieldMaxHpRatio = 0.15
		},
		getEffectDescription = function(a1, a2)
			a2 = a2 or 1

			local shieldMaxHpRatio = a1.shieldMaxHpRatio or {
				0.06,
				0.09,
				0.12
			}
			local v1 = shieldMaxHpRatio[math.max(1, math.min(a2, #shieldMaxHpRatio))] or shieldMaxHpRatio[#shieldMaxHpRatio] or 0

			return string.format("아군의 보호막이 깨지면, {hp.png} 비율이 가장 낮은 다른 아군 1명이 최대 {hp.png}의 %d%% 보호막을 얻습니다. (Lv.%d)", math.floor(v1 * 100 + 0.5), a2)
		end,
		updateEffectString = function(a1)
			a1.effect = a1:getEffectDescription(a1.level)
		end
	},
	{
		cooldownSec = 0,
		currency = "정수",
		panelActivationFeedback = false,
		iconH = 32,
		initiallyUnlocked = true,
		stage = "all",
		price = 2,
		rarity = "C",
		name = "사냥꾼의 렌즈 (Hunter’s Lens)",
		key = "HuntersLens",
		iconW = 32,
		id = "05",
		icon = "src/sprites/icons/relics icon/item icons/05 Hunter’s Lens.png",
		type = "BATTLE",
		retargetRadius = 90,
		maxLevel = 3,
		effect = "날아가는 원거리 기본 공격의 대상이 먼저 죽으면, 다른 적을 추적해 20% 추가 피해를 줍니다. (Lv.1)",
		typeKo = s2.BATTLE.ko,
		prices = {
			2,
			3,
			4
		},
		buildTypes = {
			"원거리",
			"헛공격 방지",
			"처치 연계"
		},
		retargetDamageBonus = {
			0.2,
			0.35,
			0.5
		},
		gearLevel = {
			retargetDamageBonus = 0.65
		},
		getEffectDescription = function(a1, a2)
			a2 = a2 or 1

			local retargetDamageBonus = a1.retargetDamageBonus or {
				0.2,
				0.35,
				0.5
			}
			local v1 = retargetDamageBonus[math.max(1, math.min(a2, #retargetDamageBonus))] or retargetDamageBonus[#retargetDamageBonus] or 0

			return string.format("날아가는 원거리 기본 공격의 대상이 먼저 죽으면, 다른 적을 추적해 %d%% 추가 피해를 줍니다. (Lv.%d)", math.floor(v1 * 100 + 0.5), a2)
		end,
		updateEffectString = function(a1)
			a1.effect = a1:getEffectDescription(a1.level)
		end
	},
	{
		cooldownSec = 0,
		icon = "src/sprites/icons/relics icon/item icons/06 Frontline Armor.png",
		currency = "정수",
		iconH = 32,
		initiallyUnlocked = true,
		stage = "all",
		price = 2,
		rarity = "C",
		name = "전열 갑옷 (Frontline Armor)",
		key = "FrontlineArmor",
		iconW = 32,
		id = "06",
		type = "BATTLE",
		maxLevel = 3,
		effect = "가장 앞에 배치한 아군 1명이 받는 피해 -10%. (Lv.1)",
		typeKo = s2.BATTLE.ko,
		prices = {
			2,
			3,
			4
		},
		buildTypes = {
			"전열",
			"큰 피해 방어"
		},
		damageReduction = {
			0.1,
			0.15,
			0.2
		},
		gearLevel = {
			damageReduction = 0.25
		},
		getEffectDescription = function(a1, a2)
			a2 = a2 or 1

			local damageReduction = a1.damageReduction or {
				0.1,
				0.15,
				0.2
			}
			local v1 = damageReduction[math.max(1, math.min(a2, #damageReduction))] or damageReduction[#damageReduction] or 0

			return string.format("가장 앞에 배치한 아군 1명이 받는 피해 -%d%%. (Lv.%d)", math.floor(v1 * 100 + 0.5), a2)
		end,
		updateEffectString = function(a1)
			a1.effect = a1:getEffectDescription(a1.level)
		end
	},
	{
		cooldownSec = 0,
		currency = "정수",
		rangeThreshold = 100,
		iconH = 32,
		initiallyUnlocked = false,
		price = 2,
		rarity = "C",
		name = "먼지 망토 (Dust Cloak)",
		key = "DustCloak",
		iconW = 32,
		id = "07",
		icon = "src/sprites/icons/relics icon/item icons/07 Dust Cloak.png",
		type = "BATTLE",
		maxLevel = 3,
		effect = "원거리 아군은 전투마다 적의 원거리 기본 공격을 처음 1회 완전히 막습니다. (Lv.1)",
		typeKo = s2.BATTLE.ko,
		prices = {
			2,
			3,
			4
		},
		blocks = {
			1,
			2,
			3
		},
		gearLevel = {
			blocks = 4
		},
		getEffectDescription = function(a1, a2)
			a2 = a2 or 1

			local blocks = a1.blocks or {
				1,
				2,
				3
			}
			local v1 = blocks[math.max(1, math.min(a2, #blocks))] or blocks[#blocks] or 1

			if a2 > #blocks and a1.gearLevel and a1.gearLevel.blocks then
				v1 = a1.gearLevel.blocks
			end

			return string.format("원거리 아군은 전투마다 적의 원거리 기본 공격을 처음 %d회 완전히 막습니다. (Lv.%d)", v1, a2)
		end,
		updateEffectString = function(a1)
			a1.effect = a1:getEffectDescription(a1.level)
		end
	},
	{
		cooldownSec = 0,
		currency = "정수",
		iconH = 32,
		initiallyUnlocked = false,
		stage = "all",
		price = 2,
		rarity = "C",
		name = "저주버섯 (Cursed Mushroom)",
		key = "CursedMushroom",
		iconW = 32,
		id = "08",
		icon = "src/sprites/icons/relics icon/item icons/08 Cursed Mushroom.png",
		type = "BATTLE",
		maxLevel = 3,
		transferRadius = 70,
		effect = "독, 출혈, 화상에 걸린 적이 죽으면 남은 지속 피해의 60%가 가까운 다른 적 1명에게 옮겨갑니다.",
		typeKo = s2.BATTLE.ko,
		prices = {
			2,
			3,
			4
		},
		buildTypes = {
			"지속 피해",
			"확산",
			"물량 처리"
		},
		transferRatio = {
			0.6,
			0.8,
			1
		},
		gearLevel = {
			transferRatio = 1.2
		},
		effectTermColors = {
			ko = {
				독 = {
					0.42,
					0.88,
					0.43
				},
				출혈 = {
					1,
					0.38,
					0.38
				},
				화상 = {
					1,
					0.62,
					0.24
				}
			},
			en = {
				poison = {
					0.42,
					0.88,
					0.43
				},
				bleed = {
					1,
					0.38,
					0.38
				},
				burn = {
					1,
					0.62,
					0.24
				}
			},
			ja = {
				毒 = {
					0.42,
					0.88,
					0.43
				},
				出血 = {
					1,
					0.38,
					0.38
				},
				炎上 = {
					1,
					0.62,
					0.24
				}
			},
			zh = {
				中毒 = {
					0.42,
					0.88,
					0.43
				},
				流血 = {
					1,
					0.38,
					0.38
				},
				灼烧 = {
					1,
					0.62,
					0.24
				}
			},
			["zh-Hant"] = {
				中毒 = {
					0.42,
					0.88,
					0.43
				},
				流血 = {
					1,
					0.38,
					0.38
				},
				灼燒 = {
					1,
					0.62,
					0.24
				}
			}
		},
		getEffectDescription = function(a1, a2)
			a2 = math.max(1, math.min(3, math.floor(tonumber(a2) or 1)))

			local v1 = (a1.transferRatio or {
				0.6,
				0.8,
				1
			})[a2]

			return string.format("독, 출혈, 화상에 걸린 적이 죽으면 남은 지속 피해의 %d%%가 가까운 다른 적 1명에게 옮겨갑니다.", math.floor(v1 * 100 + 0.5))
		end,
		updateEffectString = function(a1)
			a1.effect = a1:getEffectDescription(a1.level)
		end
	},
	{
		cooldownSec = 0,
		currency = "정수",
		iconH = 32,
		buffDuration = 5,
		initiallyUnlocked = true,
		stage = "all",
		price = 2,
		rarity = "C",
		name = "진격의 북 (Vanguard Drum)",
		key = "VanguardDrum",
		iconW = 32,
		id = "09",
		icon = "src/sprites/icons/relics icon/item icons/09 Vanguard Drum.png",
		type = "BATTLE",
		maxLevel = 3,
		effect = "첫 적을 처치하면 북이 울립니다. 모든 아군의 다음 기본 공격 피해가 25% 증가합니다. (Lv.1)",
		typeKo = s2.BATTLE.ko,
		prices = {
			2,
			3,
			4
		},
		buildTypes = {
			"첫 처치",
			"부대 공격 신호"
		},
		basicAttackBonus = {
			0.25,
			0.4,
			0.55
		},
		gearLevel = {
			basicAttackBonus = 0.7
		},
		getEffectDescription = function(a1, a2)
			a2 = math.max(1, math.min(3, math.floor(tonumber(a2) or 1)))

			local basicAttackBonus = a1.basicAttackBonus or {
				0.25,
				0.4,
				0.55
			}

			return string.format("첫 적을 처치하면 북이 울립니다. 모든 아군의 다음 기본 공격 피해가 %d%% 증가합니다. (Lv.%d)", math.floor(basicAttackBonus[a2] * 100 + 0.5), a2)
		end,
		updateEffectString = function(a1)
			a1.effect = a1:getEffectDescription(a1.level)
		end
	},
	{
		cooldownSec = 0,
		currency = "정수",
		iconH = 32,
		initiallyUnlocked = true,
		stage = "all",
		price = 2,
		rarity = "C",
		name = "발목 덫 (Ankle Trap)",
		key = "AnkleTrap",
		iconW = 32,
		id = "10",
		icon = "src/sprites/icons/relics icon/item icons/10 Ankle Trap.png",
		type = "BATTLE",
		maxLevel = 3,
		effect = "이동 중인 적을 처음 기본 공격하면 0.8초간 속박합니다. (Lv.1)",
		typeKo = s2.BATTLE.ko,
		prices = {
			2,
			3,
			4
		},
		buildTypes = {
			"돌파 차단",
			"원거리",
			"속박"
		},
		bindDuration = {
			0.8,
			1.2,
			1.6
		},
		gearLevel = {
			bindDuration = 2
		},
		getEffectDescription = function(a1, a2)
			a2 = math.max(1, math.min(math.floor(tonumber(a2) or 1), 3))

			return string.format("이동 중인 적을 처음 기본 공격하면 %.1f초간 속박합니다. (Lv.%d)", (a1.bindDuration or {
				0.8,
				1.2,
				1.6
			})[a2], a2)
		end,
		updateEffectString = function(a1)
			a1.effect = a1:getEffectDescription(a1.level)
		end
	},
	{
		cooldownSec = 0,
		iconW = 32,
		currency = "정수",
		iconH = 32,
		initiallyUnlocked = false,
		stage = "all",
		price = 4,
		rarity = "U",
		name = "치유의 샘 (Healing Spring)",
		key = "HealingSpring",
		id = "11",
		icon = "src/sprites/icons/relics icon/item icons/11 Healing Spring.png",
		type = "BATTLE",
		maxLevel = 2,
		effect = "아군 진영에 샘이 하나 솟습니다. 샘 안에 선 아군은 매초 최대 {hp.png}의 1.5%를 회복합니다. (Lv.1)",
		typeKo = s2.BATTLE.ko,
		prices = {
			4,
			6
		},
		buildTypes = {
			"회복 지대",
			"배치",
			"가마솥·성배 연계"
		},
		healPerSecond = {
			0.015,
			0.025
		},
		gearLevel = {
			healPerSecond = 0.035
		},
		getEffectDescription = function(a1, a2)
			a2 = math.max(1, math.floor(tonumber(a2) or 1))

			local healPerSecond = a1.healPerSecond or {
				0.015,
				0.025
			}
			local v1 = healPerSecond[math.min(a2, #healPerSecond)]

			if a2 > #healPerSecond and a1.gearLevel and a1.gearLevel.healPerSecond then
				v1 = a1.gearLevel.healPerSecond
			end

			return string.format("아군 진영에 샘이 하나 솟습니다. 샘 안에 선 아군은 매초 최대 {hp.png}의 %.1f%%를 회복합니다. (Lv.%d)", v1 * 100, a2)
		end,
		updateEffectString = function(a1)
			a1.effect = a1:getEffectDescription(a1.level)
		end
	},
	{
		cooldownSec = 0,
		currency = "정수",
		bossBindDuration = 1,
		triggerCooldown = 6,
		initiallyUnlocked = true,
		maxActivations = 2,
		stage = 2,
		price = 4,
		rarity = "U",
		triggerDistanceFraction = 0.15,
		name = "방범 그물 (Gate Net)",
		key = "GateNet",
		iconW = 32,
		id = "12",
		icon = "src/sprites/icons/relics icon/item icons/12 Gate Net.png",
		iconH = 32,
		type = "BATTLE",
		bindDuration = 2,
		maxLevel = 2,
		effect = "기지에 가까워진 적 2명을 2초 동안 붙잡습니다. 전투당 두 번 발동합니다. (Lv.1)",
		typeKo = s2.BATTLE.ko,
		prices = {
			4,
			6
		},
		buildTypes = {
			"기지 방어",
			"돌파 차단"
		},
		bindTargets = {
			2,
			3
		},
		gearLevel = {
			bindTargets = 4
		},
		getEffectDescription = function(a1, a2)
			a2 = math.max(1, math.min(2, math.floor(tonumber(a2) or 1)))

			return string.format("기지에 가까워진 적 %d명을 2초 동안 붙잡습니다. 전투당 두 번 발동합니다. (Lv.%d)", a1.bindTargets[a2], a2)
		end,
		updateEffectString = function(a1)
			a1.effect = a1:getEffectDescription(a1.level)
		end
	},
	{
		cooldownSec = 0,
		currency = "정수",
		iconH = 32,
		initiallyUnlocked = true,
		stage = "all",
		price = 4,
		rarity = "U",
		name = "맹세의 투구 (Oath Helm)",
		key = "OathHelm",
		iconW = 32,
		id = "14",
		icon = "src/sprites/icons/relics icon/item icons/14 Oath Helm.png",
		type = "BATTLE",
		maxLevel = 2,
		effect = "처음 쓰러지는 아군은 1.5초간 석상이 되어 살아남고, 이후 최대 {hp.png}의 15%를 회복합니다. (Lv.1)",
		typeKo = s2.BATTLE.ko,
		prices = {
			4,
			6
		},
		buildTypes = {
			"치명 피해 방어",
			"회복 연계"
		},
		survivalDuration = {
			1.5,
			2
		},
		healPct = {
			0.15,
			0.22
		},
		gearLevel = {
			survivalDuration = 2.5,
			healPct = 0.29
		},
		getEffectDescription = function(a1, a2)
			a2 = math.max(1, math.min(math.floor(tonumber(a2) or 1), 2))

			return string.format("처음 쓰러지는 아군은 %g초간 석상이 되어 살아남고, 이후 최대 {hp.png}의 %d%%를 회복합니다. (Lv.%d)", (a1.survivalDuration or {
				1.5,
				2
			})[a2], math.floor((a1.healPct or {
				0.15,
				0.22
			})[a2] * 100 + 0.5), a2)
		end,
		updateEffectString = function(a1)
			a1.effect = a1:getEffectDescription(a1.level)
		end
	},
	{
		cooldownSec = 0,
		currency = "정수",
		panelActivationFeedback = false,
		iconH = 32,
		initiallyUnlocked = true,
		stage = "all",
		price = 4,
		rarity = "U",
		name = "분산 조준경 (Scatter Scope)",
		key = "ScatterScope",
		iconW = 32,
		id = "15",
		icon = "src/sprites/icons/relics icon/item icons/15 Scatter Scope.png",
		type = "BATTLE",
		maxLevel = 2,
		effect = "원거리 아군이 적을 번갈아 공격합니다. 대상을 바꾼 기본 공격의 피해가 15% 증가합니다. (Lv.1)",
		typeKo = s2.BATTLE.ko,
		prices = {
			4,
			6
		},
		buildTypes = {
			"상태 이상 확산",
			"원거리 분산 공격"
		},
		damageBonus = {
			0.15,
			0.25
		},
		gearLevel = {
			damageBonus = 0.35
		},
		getEffectDescription = function(a1, a2)
			a2 = math.max(1, math.min(2, math.floor(tonumber(a2) or 1)))

			return string.format("원거리 아군이 적을 번갈아 공격합니다. 대상을 바꾼 기본 공격의 피해가 %d%% 증가합니다. (Lv.%d)", math.floor((a1.damageBonus or {
				0.15,
				0.25
			})[a2] * 100 + 0.5), a2)
		end,
		updateEffectString = function(a1)
			a1.effect = a1:getEffectDescription(a1.level)
		end
	},
	{
		cooldownSec = 0,
		currency = "정수",
		iconH = 32,
		initiallyUnlocked = true,
		stage = "all",
		price = 4,
		rarity = "U",
		name = "고독한 맹세 (Solitary Oath)",
		key = "SolitaryOath",
		iconW = 32,
		id = "16",
		icon = "src/sprites/icons/relics icon/item icons/16 Solitary Oath.png",
		type = "BATTLE",
		maxLevel = 2,
		effect = "아군을 3명 이하로 출전시키면, 각 아군은 최대 {hp.png}의 20% 보호막을 얻습니다. (Lv.1)",
		typeKo = s2.BATTLE.ko,
		prices = {
			4,
			6
		},
		buildTypes = {
			"소수 정예",
			"전투 지속력"
		},
		shieldMaxHpRatio = {
			0.2,
			0.3
		},
		gearLevel = {
			shieldMaxHpRatio = 0.4
		},
		getEffectDescription = function(a1, a2)
			a2 = math.max(1, math.min(2, math.floor(tonumber(a2) or 1)))

			return string.format("아군을 3명 이하로 출전시키면, 각 아군은 최대 {hp.png}의 %d%% 보호막을 얻습니다. (Lv.%d)", math.floor((a1.shieldMaxHpRatio or {
				0.2,
				0.3
			})[a2] * 100 + 0.5), a2)
		end,
		updateEffectString = function(a1)
			a1.effect = a1:getEffectDescription(a1.level)
		end
	},
	{
		cooldownSec = 0,
		currency = "정수",
		iconH = 32,
		initiallyUnlocked = false,
		stage = "all",
		price = 4,
		rarity = "U",
		name = "도탄석 (Ricochet Stone)",
		key = "RicochetStone",
		iconW = 32,
		id = "17",
		icon = "src/sprites/icons/relics icon/item icons/17 Ricochet Stone.png",
		type = "BATTLE",
		maxLevel = 2,
		effect = "적을 처치하면 초과 피해의 50%만큼 피해를 주는 도탄석이 다른 적 1명에게 날아갑니다. (Lv.1)",
		typeKo = s2.BATTLE.ko,
		prices = {
			4,
			6
		},
		buildTypes = {
			"강한 한 방",
			"초과 피해",
			"처치 연결"
		},
		overkillRatio = {
			0.5,
			0.8
		},
		atkCap = {
			1.2,
			2
		},
		gearLevel = {
			overkillRatio = 1
		},
		getEffectDescription = function(a1, a2)
			a2 = math.max(1, math.floor(tonumber(a2) or 1))

			local overkillRatio = a1.overkillRatio or {
				0.5,
				0.8
			}
			local v1 = overkillRatio[math.min(a2, #overkillRatio)]

			if a2 > #overkillRatio and a1.gearLevel and a1.gearLevel.overkillRatio then
				v1 = a1.gearLevel.overkillRatio
			end

			return string.format("적을 처치하면 초과 피해의 %d%%만큼 피해를 주는 도탄석이 다른 적 1명에게 날아갑니다. (Lv.%d)", math.floor(v1 * 100 + 0.5), a2)
		end,
		updateEffectString = function(a1)
			a1.effect = a1:getEffectDescription(a1.level)
		end
	},
	{
		cooldownSec = 0,
		attackIntervalMul = 1.3333333333333333,
		currency = "정수",
		iconH = 32,
		initiallyUnlocked = true,
		stage = "all",
		price = 4,
		rarity = "U",
		name = "긴장한 활시위 (Tense String)",
		key = "TenseString",
		iconW = 32,
		id = "18",
		icon = "src/sprites/icons/relics icon/item icons/18 Tense String.png",
		projectileVisualScale = 1.15,
		type = "BATTLE",
		maxLevel = 2,
		effect = "원거리 아군의 기본 공격 피해가 45% 증가하지만, {aspd.png} -25%. (Lv.1)",
		typeKo = s2.BATTLE.ko,
		prices = {
			4,
			6
		},
		buildTypes = {
			"원거리",
			"안정적인 화력"
		},
		basicAttackDamageBonus = {
			0.45,
			0.65
		},
		gearLevel = {
			basicAttackDamageBonus = 0.85
		},
		getEffectDescription = function(a1, a2)
			a2 = math.max(1, math.min(2, math.floor(tonumber(a2) or 1)))

			return string.format("원거리 아군의 기본 공격 피해가 %d%% 증가하지만, {aspd.png} -25%%. (Lv.%d)", math.floor((a1.basicAttackDamageBonus or {
				0.45,
				0.65
			})[a2] * 100 + 0.5), a2)
		end,
		updateEffectString = function(a1)
			a1.effect = a1:getEffectDescription(a1.level)
		end
	},
	{
		cooldownSec = 0,
		iconH = 32,
		currency = "정수",
		initiallyUnlocked = true,
		stage = "all",
		price = 4,
		rarity = "U",
		name = "지휘 깃발 (Command Banner)",
		key = "CommandBanner",
		iconW = 32,
		id = "20",
		icon = "src/sprites/icons/relics icon/item icons/20 Command Banner.png",
		type = "BATTLE",
		maxLevel = 2,
		effect = "6초마다 모든 아군이 가장 앞에 있는 적을 2초간 집중 공격합니다. (Lv.1)",
		typeKo = s2.BATTLE.ko,
		prices = {
			4,
			6
		},
		buildTypes = {
			"집중 공격",
			"처치 연계",
			"단일 화력"
		},
		focusDuration = {
			2,
			3
		},
		gearLevel = {
			focusDuration = 4
		},
		getEffectDescription = function(a1, a2)
			a2 = math.max(1, math.min(2, math.floor(tonumber(a2) or 1)))

			return string.format("6초마다 모든 아군이 가장 앞에 있는 적을 %d초간 집중 공격합니다. (Lv.%d)", (a1.focusDuration or {
				2,
				3
			})[a2], a2)
		end,
		updateEffectString = function(a1)
			a1.effect = a1:getEffectDescription(a1.level)
		end
	},
	{
		cooldownSec = 0,
		initiallyUnlocked = false,
		currency = "정수",
		iconH = 32,
		overflowRatio = 0.75,
		stage = "all",
		price = 7,
		rarity = "R",
		name = "넘치는 성배 (Overflowing Chalice)",
		key = "OverflowingChalice",
		iconW = 32,
		id = "23",
		icon = "src/sprites/icons/relics icon/item icons/23 Overflowing Chalice.png",
		type = "BATTLE",
		maxLevel = 1,
		effect = "아군의 넘친 회복량 75%가 보호막으로 남습니다. 5초 동안 유지되며 최대 {hp.png}의 15%까지 쌓이고, 피해를 받은 뒤 2초 동안은 쌓이지 않습니다.",
		typeKo = s2.BATTLE.ko,
		prices = {
			7
		},
		buildTypes = {
			"초과 회복",
			"보호막",
			"치유의 샘 연계"
		},
		gearLevel = {
			overflowRatio = 1
		},
		getEffectDescription = function(a1, a2)
			a2 = math.max(1, math.floor(tonumber(a2) or 1))

			local v1 = a2 > 1 and a1.gearLevel and a1.gearLevel.overflowRatio or a1.overflowRatio or 0.75

			return string.format("아군의 넘친 회복량 %d%%가 보호막으로 남습니다. 5초 동안 유지되며 최대 {hp.png}의 15%%까지 쌓이고, 피해를 받은 뒤 2초 동안은 쌓이지 않습니다.%s", math.floor(v1 * 100 + 0.5), a2 > 1 and string.format(" (Lv.%d)", a2) or "")
		end,
		updateEffectString = function(a1)
			a1.effect = a1:getEffectDescription(a1.level)
		end
	},
	{
		cooldownSec = 0,
		atkRatio = 0.8,
		currency = "정수",
		iconH = 32,
		initiallyUnlocked = false,
		stage = "all",
		price = 7,
		rarity = "R",
		name = "수호 토템 (Guardian Totem)",
		key = "GuardianTotem",
		iconW = 32,
		id = "24",
		icon = "src/sprites/icons/relics icon/item icons/24 Guardian Totem.png",
		type = "BATTLE",
		maxLevel = 1,
		effect = "기지 앞에 수호 토템이 설치됩니다. 토템 선에 닿은 적은 2초마다 아군 최고 {atk.png}의 80% 피해를 받습니다.",
		typeKo = s2.BATTLE.ko,
		prices = {
			7
		},
		buildTypes = {
			"기지 방어",
			"돌파 저지"
		},
		gearLevel = {
			atkRatio = 1.2
		},
		getEffectDescription = function(a1, a2)
			a2 = math.max(1, math.floor(tonumber(a2) or 1))

			local v1 = a2 > 1 and a1.gearLevel and a1.gearLevel.atkRatio or a1.atkRatio or 0.8

			return string.format("기지 앞에 수호 토템이 설치됩니다. 토템 선에 닿은 적은 2초마다 아군 최고 {atk.png}의 %d%% 피해를 받습니다.%s", math.floor(v1 * 100 + 0.5), a2 > 1 and string.format(" (Lv.%d)", a2) or "")
		end,
		updateEffectString = function(a1)
			a1.effect = a1:getEffectDescription(a1.level)
		end
	},
	{
		cooldownSec = 0,
		currency = "정수",
		iconH = 32,
		initiallyUnlocked = false,
		stage = "all",
		price = 7,
		rarity = "R",
		name = "땅굴 (Tunnel)",
		key = "Tunnel",
		iconW = 32,
		id = "27",
		icon = "src/sprites/icons/relics icon/item icons/27 Tunnel.png",
		strikeBonus = 0.8,
		type = "BATTLE",
		maxLevel = 1,
		effect = "가장 뒤에 배치한 근접 아군이 전투 시작 때 땅속으로 들어가, 2초 뒤 가장 뒤에 있는 적의 등 뒤에서 튀어나옵니다. 튀어나온 뒤 첫 공격은 피해 +80%.",
		typeKo = s2.BATTLE.ko,
		prices = {
			7
		},
		buildTypes = {
			"배치",
			"적 후열 기습",
			"근접"
		},
		gearLevel = {
			strikeBonus = 1.2
		},
		getEffectDescription = function(a1, a2)
			a2 = math.max(1, math.floor(tonumber(a2) or 1))

			local v1 = a2 > 1 and a1.gearLevel and a1.gearLevel.strikeBonus or a1.strikeBonus or 0.8

			return string.format("가장 뒤에 배치한 근접 아군이 전투 시작 때 땅속으로 들어가, 2초 뒤 가장 뒤에 있는 적의 등 뒤에서 튀어나옵니다. 튀어나온 뒤 첫 공격은 피해 +%d%%.%s", math.floor(v1 * 100 + 0.5), a2 > 1 and string.format(" (Lv.%d)", a2) or "")
		end,
		updateEffectString = function(a1)
			a1.effect = a1:getEffectDescription(a1.level)
		end
	},
	{
		cooldownSec = 0,
		refundRatio = 0.3,
		currency = "정수",
		iconH = 32,
		initiallyUnlocked = false,
		stage = "all",
		price = 7,
		rarity = "R",
		name = "사신의 모래시계 (Reaper’s Hourglass)",
		key = "ReapersHourglass",
		iconW = 32,
		id = "28",
		icon = "src/sprites/icons/relics icon/item icons/28 Reaper’s Hourglass.png",
		type = "BATTLE",
		maxLevel = 1,
		effect = "스킬로 적을 처치하면 그 스킬 대기시간의 30%를 돌려받습니다. 유닛마다 8초에 한 번 발동합니다.",
		typeKo = s2.BATTLE.ko,
		prices = {
			7
		},
		buildTypes = {
			"스킬 처치",
			"연속 시전"
		},
		gearLevel = {
			refundRatio = 0.45
		},
		getEffectDescription = function(a1, a2)
			a2 = math.max(1, math.floor(tonumber(a2) or 1))

			local v1 = a2 > 1 and a1.gearLevel and a1.gearLevel.refundRatio or a1.refundRatio or 0.3

			return string.format("스킬로 적을 처치하면 그 스킬 대기시간의 %d%%를 돌려받습니다. 유닛마다 8초에 한 번 발동합니다.%s", math.floor(v1 * 100 + 0.5), a2 > 1 and string.format(" (Lv.%d)", a2) or "")
		end,
		updateEffectString = function(a1)
			a1.effect = a1:getEffectDescription(a1.level)
		end
	},
	{
		cooldownSec = 0,
		bladeDamage = 0.3,
		currency = "정수",
		iconH = 32,
		initiallyUnlocked = true,
		stage = "all",
		price = 7,
		rarity = "R",
		name = "호위검 (Guardian Blades)",
		key = "CrownOfBlades",
		iconW = 32,
		id = "25",
		icon = "src/sprites/icons/relics icon/item icons/25 Guardian Blades.png",
		type = "BATTLE",
		maxLevel = 1,
		effect = "LV이 가장 높은 아군 뒤에 수호검 2개가 떠다니며 적을 베어냅니다.",
		typeKo = s2.BATTLE.ko,
		prices = {
			7
		},
		buildTypes = {
			"흡수 집중",
			"주력 보호",
			"근접 화력"
		},
		gearLevel = {
			bladeDamage = 0.45
		},
		getEffectDescription = function(a1)
			return "LV이 가장 높은 아군 뒤에 수호검 2개가 떠다니며 적을 베어냅니다."
		end,
		updateEffectString = function(a1)
			a1.effect = a1:getEffectDescription()
		end
	},
	{
		cooldownSec = 0,
		iconH = 32,
		currency = "골드",
		initiallyUnlocked = true,
		stage = "all",
		price = 7,
		rarity = "R",
		name = "목제 사격탑 (Wooden Watchtower)",
		key = "WoodenWatchtower",
		iconW = 32,
		id = "29",
		icon = "src/sprites/icons/relics icon/item icons/29 Wooden Watchtower.png",
		rangeBonus = 100,
		type = "BATTLE",
		maxLevel = 1,
		effect = "원거리 아군 1명을 사격탑에 배치합니다. {dist.png} +100, 타워는 마지막 공격 대상이 됩니다.",
		typeKo = s2.BATTLE.ko,
		prices = {
			7
		},
		buildTypes = {
			"원거리 보호",
			"탑승",
			"배치"
		},
		gearLevel = {
			rangeBonus = 150
		},
		getEffectDescription = function(a1)
			return "원거리 아군 1명을 사격탑에 배치합니다. {dist.png} +100, 타워는 마지막 공격 대상이 됩니다."
		end,
		updateEffectString = function(a1)
			a1.effect = a1:getEffectDescription()
		end
	},
	{
		cooldownSec = 0,
		key = "MagicCircle",
		currency = "정수",
		iconH = 32,
		initiallyUnlocked = false,
		stage = "all",
		price = 4,
		rarity = "U",
		name = "마법진 (Magic Circle)",
		damageTakenBonus = 0.1,
		iconW = 32,
		id = "40",
		icon = "src/sprites/icons/relics icon/item icons/40 Magic Circle.png",
		type = "BATTLE",
		maxLevel = 2,
		effect = "아군 진영에 마법진이 하나 그려집니다. 마법진 위에 선 마법사는 스킬 대기시간 -20%, 받는 피해 +10%. (Lv.1)",
		typeKo = s2.BATTLE.ko,
		prices = {
			4,
			6
		},
		buildTypes = {
			"마법사",
			"배치",
			"스킬 회전"
		},
		cooldownCut = {
			0.2,
			0.3
		},
		gearLevel = {
			cooldownCut = 0.4
		},
		getEffectDescription = function(a1, a2)
			a2 = math.max(1, math.floor(tonumber(a2) or 1))

			local cooldownCut = a1.cooldownCut or {
				0.2,
				0.3
			}
			local v1 = cooldownCut[math.min(a2, #cooldownCut)]

			if a2 > #cooldownCut and a1.gearLevel and a1.gearLevel.cooldownCut then
				v1 = a1.gearLevel.cooldownCut
			end

			return string.format("아군 진영에 마법진이 하나 그려집니다. 마법진 위에 선 마법사는 스킬 대기시간 -%d%%, 받는 피해 +10%%. (Lv.%d)", math.floor(v1 * 100 + 0.5), a2)
		end,
		updateEffectString = function(a1)
			a1.effect = a1:getEffectDescription(a1.level)
		end
	},
	{
		cooldownSec = 0,
		currency = "정수",
		basicAttackBonus = 0.5,
		iconH = 32,
		maxHpRatio = 0.8,
		initiallyUnlocked = false,
		stage = "all",
		price = 10,
		rarity = "L",
		name = "불타는 심장 (Burning Heart)",
		key = "BurningHeart",
		iconW = 32,
		id = "48",
		icon = "src/sprites/icons/relics icon/item icons/48 Burning Heart.png",
		type = "BATTLE",
		maxLevel = 1,
		effect = "아군의 기본 공격 피해가 50% 증가하지만, 최대 {hp.png} -20%.",
		typeKo = s2.BATTLE.ko,
		prices = {
			10
		},
		buildTypes = {
			"기본 공격 집중",
			"위험 보상"
		},
		gearLevel = {
			basicAttackBonus = 0.6
		},
		getEffectDescription = function(a1, a2)
			a2 = math.max(1, math.floor(tonumber(a2) or 1))

			local v1 = a2 > 1 and a1.gearLevel and a1.gearLevel.basicAttackBonus or a1.basicAttackBonus or 0.5

			return string.format("아군의 기본 공격 피해가 %d%% 증가하지만, 최대 {hp.png} -20%%.%s", math.floor(v1 * 100 + 0.5), a2 > 1 and string.format(" (Lv.%d)", a2) or "")
		end,
		updateEffectString = function(a1)
			a1.effect = a1:getEffectDescription(a1.level)
		end
	},
	{
		cooldownSec = 0,
		iconH = 32,
		currency = "정수",
		initiallyUnlocked = false,
		stage = "all",
		price = 10,
		rarity = "L",
		name = "행상의 보따리 (Peddler’s Pack)",
		key = "PeddlersPack",
		iconW = 32,
		id = "45",
		icon = "src/sprites/icons/relics icon/item icons/45 Peddler’s Pack.png",
		type = "BATTLE",
		drawCount = 2,
		maxLevel = 1,
		effect = "전투가 시작될 때마다 보따리에서 가지고 있지 않은 아이템 2개를 무작위로 꺼냅니다. 꺼낸 아이템은 그 전투 동안만 Lv.1로 작동합니다.",
		typeKo = s2.BATTLE.ko,
		prices = {
			10
		},
		buildTypes = {
			"매 전투 변화",
			"아이템 실험",
			"빈칸 보완"
		},
		gearLevel = {
			drawCount = 3
		},
		getEffectDescription = function(a1, a2)
			a2 = math.max(1, math.floor(tonumber(a2) or 1))

			local v1 = a2 > 1 and a1.gearLevel and a1.gearLevel.drawCount or a1.drawCount or 2

			return string.format("전투가 시작될 때마다 보따리에서 가지고 있지 않은 아이템 %d개를 무작위로 꺼냅니다. 꺼낸 아이템은 그 전투 동안만 Lv.1로 작동합니다.%s", v1, a2 > 1 and string.format(" (Lv.%d)", a2) or "")
		end,
		updateEffectString = function(a1)
			a1.effect = a1:getEffectDescription(a1.level)
		end
	},
	{
		cooldownSec = 0,
		id = "44",
		currency = "정수",
		iconH = 32,
		initiallyUnlocked = true,
		stage = "all",
		price = 10,
		rarity = "L",
		name = "결속의 목걸이 (Necklace of Unity)",
		key = "NecklaceOfUnity",
		iconW = 32,
		damagePerType = 0.08,
		icon = "src/sprites/icons/relics icon/item icons/44 Necklace of Unity.png",
		type = "BATTLE",
		maxLevel = 1,
		effect = "같은 적을 공격하는 계열이 다양할수록 해당 적이 받는 피해가 증가합니다. 2종 8% / 3종 16% / 4종 이상 24%.",
		typeKo = s2.BATTLE.ko,
		prices = {
			10
		},
		buildTypes = {
			"혼합 계열",
			"집중 공격",
			"계열 조합"
		},
		gearLevel = {
			damagePerType = 0.12
		},
		getEffectDescription = function(a1)
			return "같은 적을 공격하는 계열이 다양할수록 해당 적이 받는 피해가 증가합니다. 2종 8% / 3종 16% / 4종 이상 24%."
		end,
		updateEffectString = function(a1)
			a1.effect = a1:getEffectDescription()
		end
	},
	{
		cooldownSec = 0,
		currency = "정수",
		minimumEnemyCount = 4,
		initiallyUnlocked = true,
		iconH = 32,
		stage = 1,
		spawnDelaySec = 2,
		price = 2,
		rarity = "C",
		name = "낙석 (Rockfall)",
		key = "Rockfall",
		iconW = 32,
		id = "49",
		icon = "src/sprites/icons/relics icon/item icons/49 Rockfall.png",
		type = "BATTLE",
		maxLevel = 3,
		effect = "적이 4명 이상이면 가장 뒤의 적 1명이 2초 늦게 등장합니다. (Lv.1)",
		typeKo = s2.BATTLE.ko,
		prices = {
			2,
			3,
			4
		},
		buildTypes = {
			"물량 분산",
			"단일 화력",
			"전열 안정"
		},
		delayedEnemyCount = {
			1,
			2,
			3
		},
		gearLevel = {
			delayedEnemyCount = 4
		},
		getEffectDescription = function(a1, a2)
			a2 = math.max(1, math.min(3, math.floor(tonumber(a2) or 1)))

			return string.format("적이 4명 이상이면 가장 뒤의 적 %d명이 2초 늦게 등장합니다. (Lv.%d)", a2, a2)
		end,
		updateEffectString = function(a1)
			a1.effect = a1:getEffectDescription(a1.level)
		end
	},
	{
		cooldownSec = 0,
		currency = "정수",
		retreatDuration = 0.66,
		effect = "아군이 처음 {hp.png} 30% 이하가 되면 뒤로 물러나며 최대 {hp.png}의 8% 보호막을 얻습니다. (Lv.1)",
		initiallyUnlocked = true,
		iconH = 32,
		stage = 1,
		price = 2,
		rarity = "C",
		name = "도피 망토 (Escape Cloak)",
		key = "EscapeCloak",
		iconW = 32,
		id = "50",
		icon = "src/sprites/icons/relics icon/item icons/50 Escape Cloak.png",
		type = "BATTLE",
		maxLevel = 3,
		retreatDistance = 45,
		hpThreshold = 0.3,
		typeKo = s2.BATTLE.ko,
		prices = {
			2,
			3,
			4
		},
		buildTypes = {
			"위기 탈출",
			"배치 변화",
			"보호막"
		},
		shieldMaxHpRatio = {
			0.08,
			0.12,
			0.16
		},
		gearLevel = {
			shieldMaxHpRatio = 0.2
		},
		getEffectDescription = function(a1, a2)
			a2 = math.max(1, math.min(3, math.floor(tonumber(a2) or 1)))

			return string.format("아군이 처음 {hp.png} 30%% 이하가 되면 뒤로 물러나며 최대 {hp.png}의 %d%% 보호막을 얻습니다. (Lv.%d)", math.floor(a1.shieldMaxHpRatio[a2] * 100 + 0.5), a2)
		end,
		updateEffectString = function(a1)
			a1.effect = a1:getEffectDescription(a1.level)
		end
	},
	{
		cooldownSec = 0,
		icon = "src/sprites/icons/relics icon/item icons/51 Decoy Dummy.png",
		currency = "정수",
		iconH = 32,
		initiallyUnlocked = true,
		stage = 1,
		price = 4,
		rarity = "U",
		name = "미끼 인형 (Decoy Dummy)",
		key = "DecoyDummy",
		iconW = 32,
		id = "51",
		type = "BATTLE",
		maxLevel = 2,
		effect = "전투 시작 시 전열에 미끼 인형을 세웁니다. 적들은 인형을 우선 공격하며, 인형이 한 번이라도 맞으면 모든 아군이 적을 감지합니다. (Lv.1)",
		typeKo = s2.BATTLE.ko,
		prices = {
			4,
			6
		},
		buildTypes = {
			"적 유인",
			"후열 보호",
			"광역 공격"
		},
		hpRatio = {
			0.35,
			0.5
		},
		gearLevel = {
			hpRatio = 0.65
		},
		getEffectDescription = function(a1, a2)
			return string.format("전투 시작 시 전열에 미끼 인형을 세웁니다. 적들은 인형을 우선 공격하며, 인형이 한 번이라도 맞으면 모든 아군이 적을 감지합니다. (Lv.%d)", math.max(1, math.min(2, math.floor(tonumber(a2) or 1))))
		end,
		updateEffectString = function(a1)
			a1.effect = a1:getEffectDescription(a1.level)
		end
	},
	{
		cooldownSec = 0,
		price = 4,
		currency = "정수",
		panelActivationFeedback = false,
		iconH = 32,
		initiallyUnlocked = true,
		stage = 1,
		rarity = "U",
		name = "갈래꽃 (Branching Bloom)",
		key = "BranchingBloom",
		iconW = 32,
		id = "52",
		icon = "src/sprites/icons/relics icon/item icons/52 Branching Bloom.png",
		type = "BATTLE",
		maxLevel = 2,
		effect = "2명 이상을 공격하는 아군 스킬이 적 1명을 추가로 공격합니다. 추가 대상에게는 50% 피해를 줍니다. (Lv.1)",
		typeKo = s2.BATTLE.ko,
		prices = {
			4,
			6
		},
		buildTypes = {
			"광역 스킬",
			"물량 처리",
			"스킬 조합"
		},
		extraTargetDamageRatio = {
			0.5,
			0.8
		},
		gearLevel = {
			extraTargetDamageRatio = 1
		},
		getEffectDescription = function(a1, a2)
			a2 = math.max(1, math.min(2, math.floor(tonumber(a2) or 1)))

			return string.format("2명 이상을 공격하는 아군 스킬이 적 1명을 추가로 공격합니다. 추가 대상에게는 %d%% 피해를 줍니다. (Lv.%d)", math.floor(a1.extraTargetDamageRatio[a2] * 100 + 0.5), a2)
		end,
		updateEffectString = function(a1)
			a1.effect = a1:getEffectDescription(a1.level)
		end
	},
	{
		cooldownSec = 0,
		iconH = 32,
		currency = "정수",
		panelActivationFeedback = false,
		initiallyUnlocked = true,
		stage = 1,
		price = 7,
		rarity = "R",
		name = "사냥 가면 (Hunting Mask)",
		key = "HuntingMask",
		iconW = 32,
		id = "53",
		icon = "src/sprites/icons/relics icon/item icons/53 Hunting Mask.png",
		damageBonus = 0.25,
		type = "BATTLE",
		maxLevel = 1,
		effect = "{atk.png}이 가장 높은 아군은 최대 {hp.png}이 가장 높은 적을 우선 공격하며, 그 적에게 주는 피해가 25% 증가합니다. (Lv.1)",
		typeKo = s2.BATTLE.ko,
		prices = {
			7
		},
		buildTypes = {
			"단일 주력",
			"강적 사냥",
			"보스"
		},
		gearLevel = {
			damageBonus = 0.4
		},
		getEffectDescription = function(a1)
			return a1.effect
		end
	},
	{
		cooldownSec = 0,
		iconH = 32,
		currency = "정수",
		initiallyUnlocked = true,
		stage = 1,
		price = 10,
		rarity = "L",
		name = "수호 골렘 (Guardian Golem)",
		key = "GuardianGolem",
		iconW = 32,
		id = "54",
		icon = "src/sprites/icons/relics icon/item icons/54 Guardian Golem.png",
		healShare = 0.3,
		type = "BATTLE",
		maxLevel = 1,
		effect = "돌 골렘 1마리가 전장에 추가됩니다. 아군이 회복받으면 회복량의 30%만큼 골렘도 회복합니다. (Lv.1)",
		typeKo = s2.BATTLE.ko,
		prices = {
			10
		},
		buildTypes = {
			"추가 전열",
			"회복",
			"소환"
		},
		gearLevel = {
			healShare = 0.5
		},
		getEffectDescription = function(a1)
			return a1.effect
		end
	},
	{
		cooldownSec = 0,
		iconW = 32,
		currency = "정수",
		iconH = 32,
		initiallyUnlocked = true,
		stage = 2,
		price = 2,
		rarity = "C",
		name = "추격의 쐐기 (Pursuit Wedge)",
		key = "PursuitWedge",
		id = "55",
		icon = "src/sprites/icons/relics icon/item icons/55 Pursuit Wedge.png",
		type = "BATTLE",
		maxLevel = 3,
		effect = "아군을 무시하고 기지로 향하는 적을 공격할 때 {aspd.png}가 15% 증가합니다. (Lv.1)",
		typeKo = s2.BATTLE.ko,
		prices = {
			2,
			3,
			4
		},
		buildTypes = {
			"기지 방어",
			"빠른 적 대응",
			"원거리"
		},
		attackSpeedBonus = {
			0.15,
			0.25,
			0.35
		},
		gearLevel = {
			attackSpeedBonus = 0.45
		},
		getEffectDescription = function(a1, a2)
			a2 = math.max(1, math.min(3, math.floor(tonumber(a2) or 1)))

			return string.format("아군을 무시하고 기지로 향하는 적을 공격할 때 {aspd.png}가 %d%% 증가합니다. (Lv.%d)", math.floor(a1.attackSpeedBonus[a2] * 100 + 0.5), a2)
		end,
		updateEffectString = function(a1)
			a1.effect = a1:getEffectDescription(a1.level)
		end
	},
	{
		cooldownSec = 0,
		currency = "정수",
		panelActivationFeedback = false,
		triggerCooldown = 4,
		initiallyUnlocked = true,
		iconH = 32,
		stage = 2,
		price = 2,
		rarity = "C",
		name = "심술버섯 (Spitecap)",
		key = "Spitecap",
		iconW = 32,
		id = "56",
		icon = "src/sprites/icons/relics icon/item icons/56 Spitecap.png",
		type = "BATTLE",
		maxLevel = 3,
		effect = "아군이 디버프 효과를 받으면 다음 기본 공격 피해가 20% 증가합니다. (Lv.1)",
		typeKo = s2.BATTLE.ko,
		prices = {
			2,
			3,
			4
		},
		buildTypes = {
			"약화 대응",
			"기본 공격",
			"반격"
		},
		basicAttackBonus = {
			0.2,
			0.3,
			0.4
		},
		gearLevel = {
			basicAttackBonus = 0.5
		},
		getEffectDescription = function(a1, a2)
			a2 = math.max(1, math.min(3, math.floor(tonumber(a2) or 1)))

			return string.format("아군이 디버프 효과를 받으면 다음 기본 공격 피해가 %d%% 증가합니다. (Lv.%d)", math.floor(a1.basicAttackBonus[a2] * 100 + 0.5), a2)
		end,
		updateEffectString = function(a1)
			a1.effect = a1:getEffectDescription(a1.level)
		end
	},
	{
		cooldownSec = 0,
		currency = "정수",
		iconH = 32,
		initiallyUnlocked = true,
		stage = "all",
		price = 4,
		rarity = "U",
		name = "협공 신호탄 (Crossfire Flare)",
		key = "CrossfireFlare",
		iconW = 32,
		id = "57",
		icon = "src/sprites/icons/relics icon/item icons/57 Crossfire Flare.png",
		type = "BATTLE",
		maxLevel = 2,
		effect = "근접 아군이 적을 처치하면 {atk.png}이 가장 높은 원거리 아군이 즉시 공격합니다(원거리 처치 시에는 반대). 4초에 한 번 발동합니다. (Lv.1)",
		typeKo = s2.BATTLE.ko,
		prices = {
			4,
			6
		},
		buildTypes = {
			"근접·원거리 혼합",
			"처치 연계",
			"협공"
		},
		triggerInterval = {
			4,
			3
		},
		gearLevel = {
			triggerInterval = 2
		},
		getEffectDescription = function(a1, a2)
			a2 = math.max(1, math.min(3, math.floor(tonumber(a2) or 1)))

			return string.format("근접 아군이 적을 처치하면 {atk.png}이 가장 높은 원거리 아군이 즉시 공격합니다(원거리 처치 시에는 반대). %d초에 한 번 발동합니다. (Lv.%d)", ({
				4,
				3,
				2
			})[a2], a2)
		end,
		updateEffectString = function(a1)
			a1.effect = a1:getEffectDescription(a1.level)
		end
	},
	{
		cooldownSec = 0,
		iconH = 32,
		currency = "정수",
		panelActivationFeedback = false,
		initiallyUnlocked = true,
		stage = 2,
		price = 4,
		rarity = "U",
		name = "혼란의 눈동자 (Eye of Confusion)",
		key = "EyeOfConfusion",
		iconW = 32,
		id = "58",
		icon = "src/sprites/icons/relics icon/item icons/58 Eye of Confusion.png",
		type = "BATTLE",
		maxLevel = 2,
		effect = "적의 원거리 기본 공격 경로에 다른 적이 있으면, 그 적에게도 {atk.png}의 15% 피해를 줍니다. (Lv.1)",
		typeKo = s2.BATTLE.ko,
		prices = {
			4,
			6
		},
		buildTypes = {
			"적 사격 역이용",
			"물량 대응"
		},
		damageRatio = {
			0.15,
			0.25
		},
		gearLevel = {
			damageRatio = 0.35
		},
		getEffectDescription = function(a1, a2)
			a2 = math.max(1, math.min(2, math.floor(tonumber(a2) or 1)))

			return string.format("적의 원거리 기본 공격 경로에 다른 적이 있으면, 그 적에게도 {atk.png}의 %d%% 피해를 줍니다. (Lv.%d)", math.floor(a1.damageRatio[a2] * 100 + 0.5), a2)
		end,
		updateEffectString = function(a1)
			a1.effect = a1:getEffectDescription(a1.level)
		end
	},
	{
		cooldownSec = 0,
		currency = "정수",
		panelActivationFeedback = false,
		iconH = 32,
		initiallyUnlocked = true,
		stage = 2,
		triggerCooldown = 8,
		price = 7,
		rarity = "R",
		name = "해독 열매 (Antidote Fruit)",
		key = "AntidoteFruit",
		iconW = 32,
		id = "59",
		icon = "src/sprites/icons/relics icon/item icons/59 Antidote Fruit.png",
		type = "BATTLE",
		maxLevel = 1,
		effect = "아군이 독이나 능력치 감소 효과를 받으면 즉시 제거합니다. 아군마다 8초에 한 번 발동합니다. (Lv.1)",
		typeKo = s2.BATTLE.ko,
		prices = {
			7
		},
		buildTypes = {
			"약화 대응",
			"후열 보호",
			"생존"
		},
		gearLevel = {
			triggerCooldown = 5
		},
		getEffectDescription = function(a1)
			return a1.effect
		end
	},
	{
		cooldownSec = 0,
		triggerCooldown = 8,
		currency = "정수",
		iconH = 32,
		initiallyUnlocked = true,
		stage = 2,
		price = 10,
		rarity = "L",
		name = "응전의 인장 (Retaliation Sigil)",
		key = "RetaliationSigil",
		iconW = 32,
		id = "60",
		icon = "src/sprites/icons/relics icon/item icons/60 Retaliation Sigil.png",
		type = "BATTLE",
		maxLevel = 1,
		effect = "적이 스킬을 사용하면 {atk.png}이 가장 높은 아군 1명이 즉시 스킬을 사용합니다. 8초에 한 번 발동합니다. (Lv.1)",
		typeKo = s2.BATTLE.ko,
		prices = {
			10
		},
		buildTypes = {
			"스킬",
			"주력 육성",
			"적 특수기 대응"
		},
		gearLevel = {
			triggerCooldown = 5
		},
		getEffectDescription = function(a1)
			return a1.effect
		end
	},
	{
		cooldownSec = 0,
		currency = "정수",
		panelActivationFeedback = false,
		iconH = 32,
		initiallyUnlocked = true,
		stage = 3,
		price = 2,
		rarity = "C",
		name = "녹슨 칼날 (Rusty Blade)",
		key = "RustyBlade",
		iconW = 32,
		id = "61",
		icon = "src/sprites/icons/relics icon/item icons/61 Rusty Blade.png",
		type = "BATTLE",
		maxLevel = 3,
		effect = "근접 아군이 적을 처음 벨 때 상처가 갈라집니다. 그 적은 3초 동안 매초 {atk.png}의 20% 출혈 피해를 받습니다. 적마다 한 번만 걸립니다. (Lv.1)",
		typeKo = s2.BATTLE.ko,
		prices = {
			2,
			3,
			4
		},
		buildTypes = {
			"근접",
			"첫 교전",
			"물량 정리"
		},
		bleedRatio = {
			0.2,
			0.3,
			0.4
		},
		gearLevel = {
			bleedRatio = 0.5
		},
		getEffectDescription = function(a1, a2)
			a2 = math.max(1, math.floor(tonumber(a2) or 1))

			local bleedRatio = a1.bleedRatio or {
				0.2,
				0.3,
				0.4
			}
			local v1 = bleedRatio[math.min(a2, #bleedRatio)]

			if a2 > #bleedRatio and a1.gearLevel and a1.gearLevel.bleedRatio then
				v1 = a1.gearLevel.bleedRatio
			end

			return string.format("근접 아군이 적을 처음 벨 때 상처가 갈라집니다. 그 적은 3초 동안 매초 {atk.png}의 %d%% 출혈 피해를 받습니다. 적마다 한 번만 걸립니다. (Lv.%d)", math.floor(v1 * 100 + 0.5), a2)
		end,
		updateEffectString = function(a1)
			a1.effect = a1:getEffectDescription(a1.level)
		end
	},
	{
		cooldownSec = 0,
		currency = "정수",
		panelActivationFeedback = false,
		initiallyUnlocked = true,
		iconH = 32,
		stage = 3,
		price = 4,
		rarity = "U",
		name = "가시 버클러 (Spiked Buckler)",
		key = "SpikedBuckler",
		iconW = 32,
		id = "64",
		icon = "src/sprites/icons/relics icon/item icons/64 Spiked Buckler.png",
		type = "BATTLE",
		maxLevel = 2,
		effect = "근접 아군의 기본 공격 피해가 8% 증가하고, 맞은 적이 받는 회복을 3초 동안 30% 줄입니다. (Lv.1)",
		typeKo = s2.BATTLE.ko,
		prices = {
			4,
			6
		},
		buildTypes = {
			"근접",
			"적 회복 차단"
		},
		basicAttackBonus = {
			0.08,
			0.12
		},
		healCut = {
			0.3,
			0.5
		},
		gearLevel = {
			healCut = 0.7,
			basicAttackBonus = 0.16
		},
		getEffectDescription = function(a1, a2)
			a2 = math.max(1, math.floor(tonumber(a2) or 1))

			local basicAttackBonus = a1.basicAttackBonus or {
				0.08,
				0.12
			}
			local healCut = a1.healCut or {
				0.3,
				0.5
			}
			local v1 = basicAttackBonus[math.min(a2, #basicAttackBonus)]
			local v2 = healCut[math.min(a2, #healCut)]

			if a2 > #basicAttackBonus and a1.gearLevel then
				v1, v2 = a1.gearLevel.basicAttackBonus or v1, a1.gearLevel.healCut or v2
			end

			return string.format("근접 아군의 기본 공격 피해가 %d%% 증가하고, 맞은 적이 받는 회복을 3초 동안 %d%% 줄입니다. (Lv.%d)", math.floor(v1 * 100 + 0.5), math.floor(v2 * 100 + 0.5), a2)
		end,
		updateEffectString = function(a1)
			a1.effect = a1:getEffectDescription(a1.level)
		end
	},
	{
		cooldownSec = 0,
		key = "BrokenPiperMask",
		currency = "정수",
		iconH = 32,
		initiallyUnlocked = true,
		stage = 3,
		price = 7,
		rarity = "R",
		name = "깨진 피리 가면 (Broken Piper Mask)",
		maxHpBonus = 0.2,
		iconW = 32,
		id = "65",
		icon = "src/sprites/icons/relics icon/item icons/65 Broken Piper Mask.png",
		type = "BATTLE",
		maxLevel = 1,
		effect = "{atk.png}이 가장 높은 아군 1명의 최대 {hp.png}이 20% 증가합니다. 그 아군의 첫 현혹·공포·석화는 가면이 깨지며 해제됩니다.",
		typeKo = s2.BATTLE.ko,
		prices = {
			7
		},
		buildTypes = {
			"주력 보호",
			"행동 방해 대응"
		},
		gearLevel = {
			maxHpBonus = 0.3
		},
		getEffectDescription = function(a1, a2)
			a2 = math.max(1, math.floor(tonumber(a2) or 1))

			local v1 = a2 > 1 and a1.gearLevel and a1.gearLevel.maxHpBonus or a1.maxHpBonus or 0.2

			return string.format("{atk.png}이 가장 높은 아군 1명의 최대 {hp.png}이 %d%% 증가합니다. 그 아군의 첫 현혹·공포·석화는 가면이 깨지며 해제됩니다.%s", math.floor(v1 * 100 + 0.5), a2 > 1 and string.format(" (Lv.%d)", a2) or "")
		end,
		updateEffectString = function(a1)
			a1.effect = a1:getEffectDescription(a1.level)
		end
	},
	{
		cooldownSec = 0,
		atkBonus = 0.25,
		currency = "정수",
		panelActivationFeedback = false,
		iconH = 32,
		initiallyUnlocked = true,
		stage = 3,
		price = 10,
		rarity = "L",
		camelHpRatio = 1,
		name = "황야의 낙타 (Wasteland Camel)",
		speedBonus = 0.6,
		key = "WastelandCamel",
		iconW = 32,
		id = "66",
		icon = "src/sprites/icons/relics icon/item icons/66 Wasteland Camel.png",
		type = "BATTLE",
		maxLevel = 1,
		effect = "전장에 낙타가 나타납니다. 낙타에 태운 아군은 {spd.png} +60%, {atk.png} +25%. 낙타가 먼저 피해를 받고, 쓰러지면 내려서 싸웁니다.",
		typeKo = s2.BATTLE.ko,
		prices = {
			10
		},
		buildTypes = {
			"전열",
			"돌진",
			"탑승"
		},
		gearLevel = {
			atkBonus = 0.35
		},
		getEffectDescription = function(a1, a2)
			a2 = math.max(1, math.floor(tonumber(a2) or 1))

			local v1 = (a2 > (a1.maxLevel or 1) and a1.gearLevel or {}).atkBonus or a1.atkBonus or 0.25

			return string.format("전장에 낙타가 나타납니다. 낙타에 태운 아군은 {spd.png} +%d%%, {atk.png} +%d%%. 낙타가 먼저 피해를 받고, 쓰러지면 내려서 싸웁니다.%s", math.floor((a1.speedBonus or 0.6) * 100 + 0.5), math.floor(v1 * 100 + 0.5), a2 > (a1.maxLevel or 1) and string.format(" (Lv.%d)", a2) or "")
		end,
		updateEffectString = function(a1)
			a1.effect = a1:getEffectDescription(a1.level)
		end
	},
	{
		cooldownSec = 0,
		currency = "정수",
		iconH = 32,
		initiallyUnlocked = true,
		stage = 4,
		price = 2,
		rarity = "C",
		name = "굳히는 가루 (Hardening Powder)",
		key = "HardeningPowder",
		iconW = 32,
		id = "67",
		icon = "src/sprites/icons/relics icon/item icons/67 Hardening Powder.png",
		type = "BATTLE",
		maxLevel = 3,
		effect = "아군이 밟은 늪은 4초 동안 굳어 {spd.png}·{aspd.png} 감소가 사라집니다. 늪마다 전투당 한 번. (Lv.1)",
		typeKo = s2.BATTLE.ko,
		prices = {
			2,
			3,
			4
		},
		buildTypes = {
			"늪 대응",
			"원거리 사격 유지"
		},
		hardenDuration = {
			4,
			6,
			8
		},
		gearLevel = {
			hardenDuration = 10
		},
		getEffectDescription = function(a1, a2)
			a2 = math.max(1, math.floor(tonumber(a2) or 1))

			local hardenDuration = a1.hardenDuration or {
				4,
				6,
				8
			}
			local v1 = hardenDuration[math.min(a2, #hardenDuration)]

			if a2 > #hardenDuration and a1.gearLevel and a1.gearLevel.hardenDuration then
				v1 = a1.gearLevel.hardenDuration
			end

			return string.format("아군이 밟은 늪은 %d초 동안 굳어 {spd.png}·{aspd.png} 감소가 사라집니다. 늪마다 전투당 한 번. (Lv.%d)", v1, a2)
		end,
		updateEffectString = function(a1)
			a1.effect = a1:getEffectDescription(a1.level)
		end
	},
	{
		cooldownSec = 0,
		iconH = 32,
		currency = "정수",
		initiallyUnlocked = true,
		stage = 4,
		price = 2,
		rarity = "C",
		name = "진흙 갑옷 (Mud Armor)",
		key = "MudArmor",
		iconW = 32,
		id = "68",
		icon = "src/sprites/icons/relics icon/item icons/68 Mud Armor.png",
		type = "BATTLE",
		maxLevel = 3,
		effect = "늪 안에 선 아군은 받는 피해가 15% 줄어듭니다. (Lv.1)",
		typeKo = s2.BATTLE.ko,
		prices = {
			2,
			3,
			4
		},
		buildTypes = {
			"늪 활용",
			"탱커 배치"
		},
		marshDamageReduction = {
			0.15,
			0.2,
			0.25
		},
		gearLevel = {
			marshDamageReduction = 0.3
		},
		getEffectDescription = function(a1, a2)
			a2 = math.max(1, math.floor(tonumber(a2) or 1))

			local marshDamageReduction = a1.marshDamageReduction or {
				0.15,
				0.2,
				0.25
			}
			local v1 = marshDamageReduction[math.min(a2, #marshDamageReduction)]

			if a2 > #marshDamageReduction and a1.gearLevel and a1.gearLevel.marshDamageReduction then
				v1 = a1.gearLevel.marshDamageReduction
			end

			return string.format("늪 안에 선 아군은 받는 피해가 %d%% 줄어듭니다. (Lv.%d)", math.floor(v1 * 100 + 0.5), a2)
		end,
		updateEffectString = function(a1)
			a1.effect = a1:getEffectDescription(a1.level)
		end
	},
	{
		cooldownSec = 0,
		maxLevel = 2,
		currency = "정수",
		panelActivationFeedback = false,
		key = "AncientBoomerang",
		initiallyUnlocked = true,
		iconH = 32,
		stage = 4,
		price = 4,
		rarity = "U",
		name = "고대 부메랑 (Ancient Boomerang)",
		every = 5,
		iconW = 32,
		id = "70",
		icon = "src/sprites/icons/relics icon/item icons/70 Ancient Boomerang.png",
		type = "BATTLE",
		effect = "원거리 아군의 기본 공격 5번째마다 부메랑이 날아가, 대상까지 가는 길과 돌아오는 길의 모든 적에게 {atk.png}의 50% 피해를 줍니다. (Lv.1)",
		typeKo = s2.BATTLE.ko,
		prices = {
			4,
			6
		},
		buildTypes = {
			"원거리",
			"일직선",
			"물량 정리"
		},
		atkRatio = {
			0.5,
			0.8
		},
		gearLevel = {
			atkRatio = 1.1
		},
		getEffectDescription = function(a1, a2)
			a2 = math.max(1, math.floor(tonumber(a2) or 1))

			local atkRatio = a1.atkRatio or {
				0.5,
				0.8
			}
			local v1 = atkRatio[math.min(a2, #atkRatio)]

			if a2 > #atkRatio and a1.gearLevel and a1.gearLevel.atkRatio then
				v1 = a1.gearLevel.atkRatio
			end

			return string.format("원거리 아군의 기본 공격 5번째마다 부메랑이 날아가, 대상까지 가는 길과 돌아오는 길의 모든 적에게 {atk.png}의 %d%% 피해를 줍니다. (Lv.%d)", math.floor(v1 * 100 + 0.5), a2)
		end,
		updateEffectString = function(a1)
			a1.effect = a1:getEffectDescription(a1.level)
		end
	},
	{
		cooldownSec = 0,
		initiallyUnlocked = true,
		currency = "정수",
		squadCooldown = 8,
		iconH = 32,
		holdCount = 2,
		holdDuration = 1,
		stage = 4,
		price = 10,
		rarity = "L",
		name = "익사자의 홀 (Drowned Scepter)",
		key = "DrownedScepter",
		iconW = 32,
		id = "72",
		icon = "src/sprites/icons/relics icon/item icons/72 Drowned Scepter.png",
		type = "BATTLE",
		maxLevel = 1,
		effect = "늪 안에 선 아군이 스킬을 쓰면, 같은 늪 안의 적 2명이 진흙에 발이 빠져 1초 동안 멈춥니다. 부대 전체 8초에 한 번. 보스는 빠지지 않습니다.",
		typeKo = s2.BATTLE.ko,
		prices = {
			10
		},
		buildTypes = {
			"늪 전투",
			"스킬",
			"진흙 갑옷·굳히는 가루와 세트"
		},
		gearLevel = {
			holdDuration = 1.5
		},
		getEffectDescription = function(a1, a2)
			a2 = math.max(1, math.floor(tonumber(a2) or 1))

			local holdDuration = tonumber(a1.holdDuration) or 1

			if a2 > (a1.maxLevel or 1) and a1.gearLevel and a1.gearLevel.holdDuration then
				holdDuration = a1.gearLevel.holdDuration
			end

			local v1 = holdDuration == math.floor(holdDuration) and string.format("%d", holdDuration) or string.format("%.1f", holdDuration)
			local formatted = string.format("늪 안에 선 아군이 스킬을 쓰면, 같은 늪 안의 적 2명이 진흙에 발이 빠져 %s초 동안 멈춥니다. 부대 전체 8초에 한 번. 보스는 빠지지 않습니다.", v1)

			if a2 > (a1.maxLevel or 1) then
				formatted = formatted .. string.format(" (Lv.%d)", a2)
			end

			return formatted
		end,
		updateEffectString = function(a1)
			a1.effect = a1:getEffectDescription(a1.level)
		end
	},
	{
		cooldownSec = 0,
		effect = "적이 처음 {hp.png} 30% 이하가 되면 유황 바람에 뒤로 40 밀려납니다. 보스는 밀리지 않습니다. (Lv.1)",
		currency = "정수",
		panelActivationFeedback = false,
		iconH = 32,
		initiallyUnlocked = true,
		stage = 5,
		price = 4,
		rarity = "U",
		name = "유황 바람 (Brimstone Gust)",
		key = "BrimstoneGust",
		iconW = 32,
		id = "75",
		icon = "src/sprites/icons/relics icon/item icons/75 Brimstone Gust.png",
		pushDistance = 40,
		type = "BATTLE",
		maxLevel = 2,
		typeKo = s2.BATTLE.ko,
		prices = {
			4,
			6
		},
		buildTypes = {
			"자폭 대응",
			"적 위치 조작"
		},
		hpThreshold = {
			0.3,
			0.4
		},
		gearLevel = {
			hpThreshold = 0.5
		},
		getEffectDescription = function(a1, a2)
			a2 = math.max(1, math.floor(tonumber(a2) or 1))

			local hpThreshold = a1.hpThreshold or {
				0.3,
				0.4
			}
			local v1 = hpThreshold[math.min(a2, #hpThreshold)]

			if a2 > #hpThreshold and a1.gearLevel and a1.gearLevel.hpThreshold then
				v1 = a1.gearLevel.hpThreshold
			end

			return string.format("적이 처음 {hp.png} %d%% 이하가 되면 유황 바람에 뒤로 %d 밀려납니다. 보스는 밀리지 않습니다. (Lv.%d)", math.floor(v1 * 100 + 0.5), a1.pushDistance or 40, a2)
		end,
		updateEffectString = function(a1)
			a1.effect = a1:getEffectDescription(a1.level)
		end
	},
	{
		cooldownSec = 0,
		iconH = 32,
		currency = "정수",
		initiallyUnlocked = true,
		stage = 5,
		price = 4,
		rarity = "U",
		name = "악마의 서약 (Demon Pact)",
		key = "DemonPact",
		iconW = 32,
		id = "76",
		icon = "src/sprites/icons/relics icon/item icons/76 Demon Pact.png",
		type = "BATTLE",
		maxLevel = 2,
		effect = "액티브 스킬이 있는 아군 중 {atk.png}이 높은 2명의 첫 스킬이 처음부터 준비됩니다. 대신 처음 사용할 때 각자 현재 {hp.png}의 15%를 바칩니다. (Lv.1)",
		typeKo = s2.BATTLE.ko,
		prices = {
			4,
			6
		},
		buildTypes = {
			"선스킬",
			"저체력",
			"위험 보상"
		},
		hpCost = {
			0.15,
			0.1
		},
		gearLevel = {
			hpCost = 0.05
		},
		getEffectDescription = function(opts, a1)
			a1 = math.max(1, math.floor(tonumber(a1) or 1))

			local hpCost = opts.hpCost or {
				0.15,
				0.1
			}
			local v1 = hpCost[math.min(a1, #hpCost)]

			if a1 > #hpCost and opts.gearLevel and opts.gearLevel.hpCost then
				v1 = opts.gearLevel.hpCost
			end

			return string.format("액티브 스킬이 있는 아군 중 {atk.png}이 높은 2명의 첫 스킬이 처음부터 준비됩니다. 대신 처음 사용할 때 각자 현재 {hp.png}의 %d%%를 바칩니다. (Lv.%d)", math.floor(v1 * 100 + 0.5), a1)
		end,
		updateEffectString = function(a1)
			a1.effect = a1:getEffectDescription(a1.level)
		end
	},
	{
		cooldownSec = 0,
		currency = "정수",
		iconH = 32,
		enemyBonus = 0.25,
		allyCut = 0.25,
		initiallyUnlocked = true,
		stage = 5,
		price = 10,
		rarity = "L",
		name = "방폭 방패 (Blast Shield)",
		key = "BlastShield",
		iconW = 32,
		id = "78",
		icon = "src/sprites/icons/relics icon/item icons/78 Blast Shield.png",
		type = "BATTLE",
		maxLevel = 1,
		effect = "적의 자폭이 아군에게 주는 피해는 25% 감소하고, 다른 적에게 주는 피해는 25% 증가합니다.",
		typeKo = s2.BATTLE.ko,
		prices = {
			10
		},
		buildTypes = {
			"적 자폭 역이용",
			"밀집 견제"
		},
		gearLevel = {
			enemyBonus = 0.35,
			allyCut = 0.35
		},
		getEffectDescription = function(a1, a2)
			a2 = math.max(1, math.floor(tonumber(a2) or 1))

			local v1 = a2 > (a1.maxLevel or 1) and a1.gearLevel or {}
			local allyCut = v1.allyCut or a1.allyCut or 0.25
			local enemyBonus = v1.enemyBonus or a1.enemyBonus or 0.25

			return string.format("적의 자폭이 아군에게 주는 피해는 %d%% 감소하고, 다른 적에게 주는 피해는 %d%% 증가합니다.%s", math.floor(allyCut * 100 + 0.5), math.floor(enemyBonus * 100 + 0.5), a2 > (a1.maxLevel or 1) and string.format(" (Lv.%d)", a2) or "")
		end,
		updateEffectString = function(a1)
			a1.effect = a1:getEffectDescription(a1.level)
		end
	},
	{
		cooldownSec = 0,
		currency = "정수",
		iconH = 32,
		initiallyUnlocked = true,
		stage = 6,
		price = 2,
		rarity = "C",
		name = "자석 장화 (Magnet Boots)",
		key = "MagnetBoots",
		iconW = 32,
		id = "79",
		icon = "src/sprites/icons/relics icon/item icons/79 Magnet Boots.png",
		type = "BATTLE",
		maxLevel = 3,
		effect = "아군이 적에게 밀려나거나 던져지는 거리가 40% 줄어듭니다. (Lv.1)",
		typeKo = s2.BATTLE.ko,
		prices = {
			2,
			3,
			4
		},
		buildTypes = {
			"강제 이동 대응",
			"재교전"
		},
		knockbackReduction = {
			0.4,
			0.6,
			0.8
		},
		gearLevel = {
			knockbackReduction = 0.9
		},
		getEffectDescription = function(a1, a2)
			a2 = math.max(1, math.floor(tonumber(a2) or 1))

			local knockbackReduction = a1.knockbackReduction or {
				0.4,
				0.6,
				0.8
			}
			local v1 = knockbackReduction[math.min(a2, #knockbackReduction)]

			if a2 > #knockbackReduction and a1.gearLevel and a1.gearLevel.knockbackReduction then
				v1 = a1.gearLevel.knockbackReduction
			end

			return string.format("아군이 적에게 밀려나거나 던져지는 거리가 %d%% 줄어듭니다. (Lv.%d)", math.floor(v1 * 100 + 0.5), a2)
		end,
		updateEffectString = function(a1)
			a1.effect = a1:getEffectDescription(a1.level)
		end
	},
	{
		cooldownSec = 0,
		currency = "정수",
		panelActivationFeedback = false,
		iconH = 32,
		initiallyUnlocked = true,
		stage = 6,
		price = 4,
		rarity = "U",
		name = "질풍검 (Gale Sword)",
		key = "GaleSword",
		iconW = 32,
		id = "82",
		icon = "src/sprites/icons/relics icon/item icons/82 Gale Sword.png",
		type = "BATTLE",
		maxLevel = 2,
		effect = "근접 아군은 가까이 때릴 적이 없으면, 4초마다 멀리 있는 적에게 {atk.png} 90%의 공간 참격을 날립니다. 반대 레인도 공격할 수 있습니다. (Lv.1)",
		typeKo = s2.BATTLE.ko,
		prices = {
			4,
			6
		},
		buildTypes = {
			"근접",
			"빈 레인 지원",
			"사거리 보완"
		},
		atkRatio = {
			0.9,
			1.4
		},
		gearLevel = {
			atkRatio = 1.9
		},
		getEffectDescription = function(a1, a2)
			a2 = math.max(1, math.floor(tonumber(a2) or 1))

			local atkRatio = a1.atkRatio or {
				0.9,
				1.4
			}
			local v1 = atkRatio[math.min(a2, #atkRatio)]

			if a2 > #atkRatio and a1.gearLevel and a1.gearLevel.atkRatio then
				v1 = a1.gearLevel.atkRatio
			end

			return string.format("근접 아군은 가까이 때릴 적이 없으면, 4초마다 멀리 있는 적에게 {atk.png} %d%%의 공간 참격을 날립니다. 반대 레인도 공격할 수 있습니다. (Lv.%d)", math.floor(v1 * 100 + 0.5), a2)
		end,
		updateEffectString = function(a1)
			a1.effect = a1:getEffectDescription(a1.level)
		end
	},
	{
		cooldownSec = 0,
		crossCount = 2,
		currency = "정수",
		iconH = 32,
		initiallyUnlocked = true,
		stage = 6,
		price = 7,
		rarity = "R",
		name = "어두운 두건 (Dark Hood)",
		key = "ShadowWing",
		iconW = 32,
		id = "83",
		icon = "src/sprites/icons/relics icon/item icons/83 Dark Hood.png",
		type = "BATTLE",
		maxLevel = 1,
		effect = "한쪽 레인에 적이 없어지면, 그곳의 근접 아군 최대 2명이 1초 뒤 반대 레인으로 건너갑니다. 전투당 한 번 작동합니다.",
		typeKo = s2.BATTLE.ko,
		prices = {
			7
		},
		buildTypes = {
			"한쪽 승리 후 지원",
			"두 레인 운영"
		},
		gearLevel = {
			crossCount = 3
		},
		getEffectDescription = function(a1, a2)
			a2 = math.max(1, math.floor(tonumber(a2) or 1))

			local crossCount = a1.crossCount or 2

			if a2 > (a1.maxLevel or 1) and a1.gearLevel and a1.gearLevel.crossCount then
				crossCount = a1.gearLevel.crossCount
			end

			local formatted = string.format("한쪽 레인에 적이 없어지면, 그곳의 근접 아군 최대 %d명이 1초 뒤 반대 레인으로 건너갑니다. 전투당 한 번 작동합니다.", crossCount)

			if a2 > (a1.maxLevel or 1) then
				formatted = formatted .. string.format(" (Lv.%d)", a2)
			end

			return formatted
		end,
		updateEffectString = function(a1)
			a1.effect = a1:getEffectDescription(a1.level)
		end
	},
	{
		cooldownSec = 0,
		currency = "정수",
		panelActivationFeedback = false,
		enemyBonus = 0.25,
		allyCut = 0.25,
		initiallyUnlocked = true,
		iconH = 32,
		stage = 6,
		price = 10,
		rarity = "L",
		name = "균열의 별 (Rift Star)",
		key = "RiftStar",
		iconW = 32,
		id = "84",
		icon = "src/sprites/icons/relics icon/item icons/84 Rift Star.png",
		type = "BATTLE",
		maxLevel = 1,
		effect = "반대 레인에서 날아오는 적 공격이 아군에게 주는 피해는 25% 감소하고, 아군이 반대 레인의 적에게 주는 피해는 25% 증가합니다.",
		typeKo = s2.BATTLE.ko,
		prices = {
			10
		},
		buildTypes = {
			"레인 교차",
			"원거리",
			"중앙 발판·질풍검 연계"
		},
		gearLevel = {
			enemyBonus = 0.35,
			allyCut = 0.35
		},
		getEffectDescription = function(a1, a2)
			a2 = math.max(1, math.floor(tonumber(a2) or 1))

			local v1 = a2 > (a1.maxLevel or 1) and a1.gearLevel or {}
			local allyCut = v1.allyCut or a1.allyCut or 0.25
			local enemyBonus = v1.enemyBonus or a1.enemyBonus or 0.25

			return string.format("반대 레인에서 날아오는 적 공격이 아군에게 주는 피해는 %d%% 감소하고, 아군이 반대 레인의 적에게 주는 피해는 %d%% 증가합니다.%s", math.floor(allyCut * 100 + 0.5), math.floor(enemyBonus * 100 + 0.5), a2 > (a1.maxLevel or 1) and string.format(" (Lv.%d)", a2) or "")
		end,
		updateEffectString = function(a1)
			a1.effect = a1:getEffectDescription(a1.level)
		end
	},
	{
		cooldownSec = 0,
		key = "WarriorTraining",
		currency = "정수",
		iconH = 32,
		initiallyUnlocked = true,
		stage = "all",
		price = 3,
		rarity = "C",
		name = "전사 훈련서 (Warrior Manual)",
		iconW = 32,
		id = "31",
		icon = "src/sprites/icons/relics icon/item icons/31 Warrior Manual.png",
		type = "TRAINING",
		maxLevel = 3,
		effect = "전사 계열의 {hp.png} +6%. (Lv.1)",
		typeKo = s2.TRAINING.ko,
		prices = {
			3,
			4,
			5
		},
		buildTypes = {
			"전사",
			"체력",
			"전열"
		},
		maxHpBonus = {
			0.06,
			0.12,
			0.18
		},
		gearLevel = {
			maxHpBonus = 0.24
		},
		getEffectDescription = function(a1, a2)
			a2 = math.max(1, math.min(tonumber(a2 or 1) or 1, 3))

			local maxHpBonus = math.floor((a1.maxHpBonus[a2] or 0) * 100 + 0.5)

			return string.format("전사 계열의 {hp.png} +%d%%. (Lv.%d)", maxHpBonus, a2)
		end,
		updateEffectString = function(a1)
			a1.effect = a1:getEffectDescription(a1.level)
		end
	},
	{
		cooldownSec = 0,
		iconW = 32,
		currency = "정수",
		iconH = 32,
		initiallyUnlocked = true,
		stage = "all",
		price = 3,
		rarity = "C",
		name = "궁수 훈련서 (Archer Manual)",
		key = "ArcherTraining",
		id = "32",
		icon = "src/sprites/icons/relics icon/item icons/32 Archer Manual.png",
		type = "TRAINING",
		maxLevel = 3,
		effect = "궁수 계열의 {aspd.png} +5%. (Lv.1)",
		typeKo = s2.TRAINING.ko,
		prices = {
			3,
			4,
			5
		},
		buildTypes = {
			"궁수",
			"공격속도",
			"기본 공격"
		},
		aspdBonus = {
			0.05,
			0.1,
			0.15
		},
		gearLevel = {
			aspdBonus = 0.2
		},
		getEffectDescription = function(a1, a2)
			a2 = math.max(1, math.min(tonumber(a2 or 1) or 1, 3))

			local aspdBonus = math.floor((a1.aspdBonus[a2] or 0) * 100 + 0.5)

			return string.format("궁수 계열의 {aspd.png} +%d%%. (Lv.%d)", aspdBonus, a2)
		end,
		updateEffectString = function(a1)
			a1.effect = a1:getEffectDescription(a1.level)
		end
	},
	{
		cooldownSec = 0,
		currency = "정수",
		iconH = 32,
		initiallyUnlocked = true,
		stage = "all",
		price = 3,
		rarity = "C",
		name = "창병 훈련서 (Spearman Manual)",
		key = "SpearmanTraining",
		iconW = 32,
		id = "33",
		icon = "src/sprites/icons/relics icon/item icons/33 Spearman Manual.png",
		type = "TRAINING",
		maxLevel = 3,
		effect = "창병 계열의 {atk.png} +6%. (Lv.1)",
		typeKo = s2.TRAINING.ko,
		prices = {
			3,
			4,
			5
		},
		buildTypes = {
			"창병",
			"공격력",
			"화력"
		},
		atkBonus = {
			0.06,
			0.12,
			0.18
		},
		gearLevel = {
			atkBonus = 0.24
		},
		getEffectDescription = function(a1, a2)
			a2 = math.max(1, math.min(tonumber(a2 or 1) or 1, 3))

			local atkBonus = math.floor((a1.atkBonus[a2] or 0) * 100 + 0.5)

			return string.format("창병 계열의 {atk.png} +%d%%. (Lv.%d)", atkBonus, a2)
		end,
		updateEffectString = function(a1)
			a1.effect = a1:getEffectDescription(a1.level)
		end
	},
	{
		cooldownSec = 0,
		currency = "정수",
		iconW = 32,
		iconH = 32,
		initiallyUnlocked = true,
		stage = "all",
		price = 3,
		rarity = "C",
		name = "마법사 훈련서 (Mage Manual)",
		key = "MageTraining",
		id = "34",
		icon = "src/sprites/icons/relics icon/item icons/34 Mage Manual.png",
		type = "TRAINING",
		maxLevel = 3,
		effect = "마법사 계열의 {atk.png} +5%, {aspd.png} +4%. (Lv.1)",
		typeKo = s2.TRAINING.ko,
		prices = {
			3,
			4,
			5
		},
		buildTypes = {
			"마법사",
			"공격력",
			"공격속도"
		},
		atkBonus = {
			0.05,
			0.1,
			0.15
		},
		aspdBonus = {
			0.04,
			0.08,
			0.12
		},
		gearLevel = {
			atkBonus = 0.2,
			aspdBonus = 0.16
		},
		getEffectDescription = function(a1, a2)
			a2 = math.max(1, math.min(tonumber(a2 or 1) or 1, 3))

			return string.format("마법사 계열의 {atk.png} +%d%%, {aspd.png} +%d%%. (Lv.%d)", math.floor((a1.atkBonus[a2] or 0) * 100 + 0.5), math.floor((a1.aspdBonus[a2] or 0) * 100 + 0.5), a2)
		end,
		updateEffectString = function(a1)
			a1.effect = a1:getEffectDescription(a1.level)
		end
	},
	{
		cooldownSec = 0,
		name = "기병 훈련서 (Cavalry Manual)",
		currency = "정수",
		key = "CavalryTraining",
		iconH = 32,
		initiallyUnlocked = true,
		stage = "all",
		price = 3,
		rarity = "C",
		iconW = 32,
		id = "35",
		icon = "src/sprites/icons/relics icon/item icons/35 Cavalry Manual.png",
		type = "TRAINING",
		maxLevel = 3,
		effect = "기병 계열의 {hp.png}와 {atk.png} +4%. (Lv.1)",
		typeKo = s2.TRAINING.ko,
		prices = {
			3,
			4,
			5
		},
		buildTypes = {
			"기병",
			"체력",
			"공격력"
		},
		maxHpBonus = {
			0.04,
			0.08,
			0.12
		},
		atkBonus = {
			0.04,
			0.08,
			0.12
		},
		gearLevel = {
			maxHpBonus = 0.16,
			atkBonus = 0.16
		},
		getEffectDescription = function(a1, a2)
			a2 = math.max(1, math.min(tonumber(a2 or 1) or 1, 3))

			local atkBonus = math.floor((a1.atkBonus[a2] or 0) * 100 + 0.5)

			return string.format("기병 계열의 {hp.png}와 {atk.png} +%d%%. (Lv.%d)", atkBonus, a2)
		end,
		updateEffectString = function(a1)
			a1.effect = a1:getEffectDescription(a1.level)
		end
	},
	{
		cooldownSec = 0,
		currency = "정수",
		iconH = 32,
		initiallyUnlocked = true,
		stage = "all",
		price = 3,
		rarity = "C",
		name = "결투사 훈련서 (Duelist Manual)",
		key = "DuelistTraining",
		iconW = 32,
		id = "36",
		icon = "src/sprites/icons/relics icon/item icons/36 Duelist Manual.png",
		type = "TRAINING",
		maxLevel = 3,
		effect = "결투사 계열의 {atk.png} +6%. (Lv.1)",
		typeKo = s2.TRAINING.ko,
		prices = {
			3,
			4,
			5
		},
		buildTypes = {
			"결투사",
			"공격력",
			"단일 화력"
		},
		atkBonus = {
			0.06,
			0.12,
			0.18
		},
		gearLevel = {
			atkBonus = 0.24
		},
		getEffectDescription = function(a1, a2)
			a2 = math.max(1, math.min(tonumber(a2 or 1) or 1, 3))

			local atkBonus = math.floor((a1.atkBonus[a2] or 0) * 100 + 0.5)

			return string.format("결투사 계열의 {atk.png} +%d%%. (Lv.%d)", atkBonus, a2)
		end,
		updateEffectString = function(a1)
			a1.effect = a1:getEffectDescription(a1.level)
		end
	},
	{
		cooldownSec = 0,
		icon = "src/sprites/icons/relics icon/item icons/37 Shield Manual.png",
		currency = "정수",
		iconH = 32,
		initiallyUnlocked = false,
		price = 4,
		rarity = "U",
		engagementDuration = 6,
		name = "방패술 교본 (Shield Manual)",
		key = "ShieldManual",
		iconW = 32,
		id = "37",
		type = "TRAINING",
		maxLevel = 2,
		effect = "전사 계열이 첫 교전 후 6초 동안 받는 피해가 10% 감소합니다. (Lv.1)",
		typeKo = s2.TRAINING.ko,
		prices = {
			4,
			6
		},
		damageReduction = {
			0.1,
			0.18
		},
		gearLevel = {
			damageReduction = 0.26
		},
		getEffectDescription = function(a1, a2)
			a2 = math.max(1, math.min(tonumber(a2 or 1) or 1, 2))

			local damageReduction = math.floor((a1.damageReduction[a2] or 0) * 100 + 0.5)

			return string.format("전사 계열이 첫 교전 후 6초 동안 받는 피해가 %d%% 감소합니다. (Lv.%d)", damageReduction, a2)
		end,
		updateEffectString = function(a1)
			a1.effect = a1:getEffectDescription(a1.level)
		end
	},
	{
		cooldownSec = 0,
		reloadDuration = 2,
		currency = "정수",
		burstDuration = 3,
		iconW = 32,
		initiallyUnlocked = true,
		iconH = 32,
		stage = "all",
		price = 4,
		rarity = "U",
		name = "속사 교본 (Rapid Fire Manual)",
		key = "RapidFireManual",
		id = "38",
		icon = "src/sprites/icons/relics icon/item icons/38 Rapid Fire Manual.png",
		type = "TRAINING",
		maxLevel = 2,
		effect = "궁수 계열은 3초 동안 {aspd.png} +90%, 이후 2초간 재장전합니다. (Lv.1)",
		typeKo = s2.TRAINING.ko,
		prices = {
			4,
			6
		},
		buildTypes = {
			"짧은 집중 사격",
			"전열이 버티는 재장전",
			"공격 횟수형 각인"
		},
		attackSpeedBonus = {
			0.9,
			1.2
		},
		gearLevel = {
			attackSpeedBonus = 1.5
		},
		getEffectDescription = function(a1, a2)
			a2 = math.max(1, math.min(tonumber(a2 or 1) or 1, 2))

			local attackSpeedBonus = math.floor(a1.attackSpeedBonus[a2] * 100 + 0.5)

			return string.format("궁수 계열은 3초 동안 {aspd.png} +%d%%, 이후 2초간 재장전합니다. (Lv.%d)", attackSpeedBonus, a2)
		end,
		updateEffectString = function(a1)
			a1.effect = a1:getEffectDescription(a1.level)
		end
	}
}
local s6 = {
	{
		max = 4,
		min = 1,
		w = {
			R = 0,
			C = 85,
			U = 15,
			L = 0
		}
	},
	{
		max = 10,
		min = 5,
		w = {
			R = 5,
			C = 70,
			U = 25,
			L = 0
		}
	},
	{
		max = 14,
		min = 11,
		w = {
			R = 8,
			C = 62,
			U = 30,
			L = 0
		}
	},
	{
		max = 20,
		min = 15,
		w = {
			R = 11,
			C = 52,
			U = 36,
			L = 1
		}
	},
	{
		min = 21,
		max = math.huge,
		w = {
			R = 13,
			C = 45,
			U = 40,
			L = 2
		}
	}
}

local function fn1(a1)
	a1 = tonumber(a1 or 1) or 1

	for i, item in ipairs(s6) do
		if a1 >= item.min and a1 <= item.max then
			return item.w
		end
	end

	return s6[#s6].w
end

M.weightsForWave = fn1

local function fn2(a1, a2)
	if not a1 or not a2 then
		return false
	end

	if a1.id ~= nil and a2.id ~= nil then
		if tostring(a1.id) == tostring(a2.id) then
			return true
		end

		local id = tonumber(a1.id)
		local id2 = tonumber(a2.id)

		if id and id2 and id == id2 then
			return true
		end
	end

	return a1.key ~= nil and a2.key ~= nil and tostring(a1.key) == tostring(a2.key)
end

function M.owns(a1, a2)
	for i, item in ipairs(type(a1) == "table" and a1 or {}) do
		if fn2(item, a2) then
			return true
		end
	end

	return false
end

local s7 = {
	TRAINING = 0,
	BATTLE = 0
}

function M.setGearBonus(a1, a2)
	s7.BATTLE = math.max(0, math.floor(tonumber(a1) or 0))
	s7.TRAINING = math.max(0, math.floor(tonumber(a2) or 0))
end

function M.withGearBonus(a1, a2, a3, ...)
	local BATTLE = s7.BATTLE
	local TRAINING = s7.TRAINING

	M.setGearBonus(a1, a2)

	local ok, res = pcall(a3, ...)

	s7.BATTLE, s7.TRAINING = BATTLE, TRAINING

	if not ok then
		error(res, 0)
	end

	return res
end

local s8

local function fn3(a1)
	if not s8 then
		s8 = {}

		for i, item in ipairs(s5) do
			s8[item.id], s8[item.key] = item, item
		end
	end

	return s8[a1.id] or s8[a1.key] or a1
end

local function fn4(a1, a2)
	return math.max(1, math.floor(tonumber(a2.maxLevel or a1.maxLevel) or 1))
end

function M.gearBonusOf(self)
	if type(self) ~= "table" or self._peddler then
		return 0
	end

	local v1 = fn3(self)
	local v2 = s7[v1.type or self.type] or 0

	if v2 <= 0 then
		return 0
	end

	local level = math.max(1, math.floor(tonumber(self.level) or 1))
	local v3 = fn4(self, v1) + (v1.gearLevel and 1 or 0)

	return math.max(0, math.min(v3, level + v2) - level)
end

function M.levelOf(self)
	return math.max(1, math.floor(tonumber(self and self.level) or 1)) + M.gearBonusOf(self)
end

function M.levelValue(a1, a2, a3)
	if type(a1) == "table" then
		local v1 = fn3(a1)
		local v2 = M.levelOf(a1)

		if v2 > fn4(a1, v1) and v1.gearLevel and v1.gearLevel[a2] ~= nil then
			return v1.gearLevel[a2]
		end

		if type(a3) == "table" then
			return a3[math.max(1, math.min(#a3, v2))] or a3[#a3]
		end
	end

	if type(a3) == "table" then
		return a3[1]
	end

	return a3
end

function M.isMaxed(byId, a1)
	if not a1 then
		return false
	end

	local valType = type(byId) == "table" and byId or M.getById(byId)

	if not valType then
		return false
	end

	local maxLevel = math.max(1, math.floor(tonumber(valType.maxLevel) or 1))

	for i, item in ipairs(a1) do
		if fn2(item, valType) then
			return maxLevel <= math.max(1, math.floor(tonumber(item.level) or 1))
		end
	end

	return false
end

function M.isAvailableInEdition(self)
	if not self then
		return false
	end

	return self.key ~= "NecklaceOfUnity" or not _G.isDemoMode or not _G.isDemoMode()
end

function M.isMetaUnlocked(snapshot)
	if not snapshot then
		return false
	end

	if snapshot.initiallyUnlocked ~= false then
		return true
	end

	local gBattlefield = rawget(_G, "battlefield")

	if gBattlefield and gBattlefield.sandboxMode then
		return true
	end

	local loaded = package.loaded["src.ui.upgrade"]

	return type(loaded) == "table" and type(loaded.isUnlockNodeOwned) == "function" and loaded.isUnlockNodeOwned("item", snapshot.id) == true
end

function M.isAvailableForStage(snapshot, a1)
	if not M.isAvailableInEdition(snapshot) or not M.isMetaUnlocked(snapshot) then
		return false
	end

	local stage = snapshot.stage

	if stage == nil or stage == "all" or stage == "모두" then
		return true
	end

	return tonumber(stage) ~= nil and tonumber(stage) == (tonumber(a1) or 1)
end

function M.offer(a1, a2, a3, byId, a4, a5)
	a1 = math.max(1, math.floor(tonumber(a1 or 3) or 3))

	local v1 = fn1(a2)
	local byId2 = M.getById(byId)
	local v2 = byId2 and 1 or nil

	local function fn5()
		local v8 = v1.C + v1.U + v1.R + v1.L

		if v8 <= 0 then
			return "C"
		end

		local roll = love.math.random() * v8

		local function fn6(a6)
			local v9 = v1[a6]

			if v9 > roll then
				return true
			end

			roll = roll - v9

			return false
		end

		if fn6("C") then
			return "C"
		end

		if fn6("U") then
			return "U"
		end

		if fn6("R") then
			return "R"
		end

		return "L"
	end

	if byId2 and (not M.isAvailableInEdition(byId2) or M.isMaxed(byId2, a3) or a5 ~= true and not M.isAvailableForStage(byId2, a4)) then
		byId2 = nil
		v2 = nil
	end

	local v3 = {}
	local v4 = {}

	if byId2 then
		v4[byId2.id] = true
	end

	for i = 1, a1 do
		if not byId2 or i ~= v2 then
			local v5 = {
				C = {},
				U = {},
				R = {},
				L = {}
			}

			for j, snapshot in ipairs(s5) do
				if not v4[snapshot.id] and not M.isMaxed(snapshot, a3) and M.isAvailableForStage(snapshot, a4) and v5[snapshot.rarity] then
					table.insert(v5[snapshot.rarity], snapshot)
				end
			end

			local v6 = v5[fn5()]

			if not v6 or #v6 == 0 then
				for k, item in ipairs({
					"C",
					"U",
					"R",
					"L"
				}) do
					if #v5[item] > 0 then
						v6 = v5[item]

						break
					end
				end
			end

			if v6 and #v6 > 0 then
				local v7 = v6[love.math.random(1, #v6)]

				v3[i] = v7
				v4[v7.id] = true
			end
		else
			v3[i] = byId2
		end
	end

	return v3
end

function M.getAll()
	return s5
end

function M.getById(byId)
	if not byId then
		return nil
	end

	for i, item in ipairs(s5) do
		if item.id == byId or item.key == byId then
			return item
		end
	end

	return nil
end

function M.getIcon(self)
	if not self or not self.icon then
		return nil
	end

	if self.proceduralIcon == "crown_of_blades" and not love.filesystem.getInfo(self.icon) then
		return (require("src.ui.effects").crown_of_blades.getIcon())
	end

	local icon = s3[self.icon]

	if icon ~= nil then
		return icon or nil
	end

	if not love.filesystem.getInfo(self.icon) then
		s3[self.icon] = false

		return nil
	end

	local ok, res = pcall(love.graphics.newImage, self.icon)

	if not ok or not res then
		s3[self.icon] = false

		return nil
	end

	res:setFilter("nearest", "nearest")

	s3[self.icon] = res

	return res
end

function M.getIconData(self)
	if not self or not self.icon then
		return nil
	end

	if self.proceduralIcon == "crown_of_blades" and not love.filesystem.getInfo(self.icon) then
		local v1, v2 = require("src.ui.effects").crown_of_blades.getIcon()

		return v2
	end

	local icon = s4[self.icon]

	if icon ~= nil then
		return icon or nil
	end

	if not love.filesystem.getInfo(self.icon) then
		s4[self.icon] = false

		return nil
	end

	local ok, res = pcall(love.image.newImageData, self.icon)

	if not ok or not res then
		s4[self.icon] = false

		return nil
	end

	s4[self.icon] = res

	return res
end

function M.getRarity(self)
	local rarity = self and self.rarity and s1[self.rarity]

	if rarity then
		return rarity.label, rarity.color
	end

	return self and (self.rarity or ""), {
		1,
		1,
		1,
		1
	}
end

function M.getType(self)
	if not self then
		return s2.BATTLE.ko, s2.BATTLE.en
	end

	local v1 = s2[self.type or "BATTLE"] or s2.BATTLE

	return v1.ko, v1.en
end

function M.activate(self, a1, a2)
	if not self or type(self.apply) ~= "function" then
		return
	end

	return self:apply(a1, a2)
end

function M.getBasicTrainingBonuses(unit, a1)
	local list = {}

	if not unit or type(a1) ~= "table" then
		return list
	end

	local v1 = false

	if not unit.isSummon and not unit.isClone and not unit.isShadowMinion and not unit.isUndyingSoul and not unit.isFireSpirit and not unit.isFlameSpirit and not unit.isTower and not unit.isDecoyDummy and not unit.isGuardianGolem and not unit.isHusk then
		local randomOptions = unit.randomOptions or unit.randomOption and {
			unit.randomOption
		} or {}

		for i, opt in ipairs(randomOptions) do
			if tostring(opt.id) == "26" then
				v1 = true

				break
			end
		end
	end

	for j, item in ipairs({
		"W",
		"A",
		"S",
		"M",
		"H",
		"D"
	}) do
		if v1 or unit.sym == item then
			local byId = M.getById(tostring(30 + j))

			for k, item2 in ipairs(a1) do
				if fn2(item2, byId) then
					list[#list + 1] = {
						hp = byId.maxHpBonus and M.levelValue(item2, "maxHpBonus", byId.maxHpBonus) or 0,
						atk = byId.atkBonus and M.levelValue(item2, "atkBonus", byId.atkBonus) or 0,
						aspd = byId.aspdBonus and M.levelValue(item2, "aspdBonus", byId.aspdBonus) or 0
					}

					break
				end
			end
		end
	end

	return list
end

return M
