local M = {}
local Language = require("src.data.language")

M.definitions = {
	guard_stance = {
		description = "방패를 들어 1초 동안 모든 피해를 막습니다.",
		owner = "병사",
		duration = 1,
		cooldown = 4,
		icon = "src/sprites/icons/skills/01GuardStance.png",
		category = "defense",
		activationType = "active",
		target = "self",
		nameEn = "Guard Stance",
		id = "guard_stance",
		name = "방어 태세",
		ownerKey = "MiniSwordMan02",
		effects = {
			invulnerable = true
		},
		runtime = {
			invulnerableWhileActive = true,
			activeAnim = "shield",
			duration = 1,
			cooldown = 4,
			invulnerableWhilePrecast = false,
			triggerRangePadding = 6,
			requireNearbyEnemy = true,
			preDuration = 0,
			minRank = 2,
			suppressAttackWhileActive = true,
			kind = "ShieldWall",
			hpBarLiftBars = 1,
			alwaysShowBarInBattle = true,
			showBarInBattle = true
		}
	},
	counter_stance = {
		description = "방패를 들어 1.5초 동안 모든 피해를 막고, 공격한 적에게 피해를 반사합니다.",
		owner = "기사",
		duration = 1.5,
		cooldown = 4,
		icon = "src/sprites/icons/skills/02CounterStance.png",
		category = "defense_counter",
		activationType = "active",
		target = "self",
		nameEn = "Counter Stance",
		id = "counter_stance",
		name = "반격 태세",
		ownerKey = "MiniSwordMan03",
		effects = {
			invulnerable = true,
			reflect = true
		},
		runtime = {
			invulnerableWhileActive = true,
			activeAnim = "shield",
			duration = 1.5,
			cooldown = 4,
			invulnerableWhilePrecast = false,
			triggerRangePadding = 6,
			requireNearbyEnemy = true,
			preDuration = 0,
			minRank = 3,
			suppressAttackWhileActive = true,
			kind = "CounterStance",
			reflectFrac = 1,
			hpBarLiftBars = 1,
			alwaysShowBarInBattle = true,
			showBarInBattle = true
		}
	}
}
M.definitions.holy_barrier = {
	maxTargets = 1,
	owner = "성기사",
	duration = 1,
	cooldown = 5,
	description = "방패를 들어 1초 동안 모든 피해를 막고, 막은 피해만큼 {hp.png}이 가장 낮은 아군 1명에게 3초간 보호막을 부여합니다.",
	category = "defense_support",
	icon = "src/sprites/icons/skills/52HolyBarrier.png",
	activationType = "active",
	target = "self_ally",
	nameEn = "Holy Barrier",
	id = "holy_barrier",
	name = "신성 보호막",
	ownerKey = "성기사",
	effects = {
		shieldDamageRatio = 1,
		invulnerable = true,
		shieldDuration = 3,
		shieldMaxHpRatio = 0.4
	},
	runtime = {
		invulnerableWhileActive = true,
		activeAnim = "shield",
		duration = 1,
		cooldown = 5,
		invulnerableWhilePrecast = false,
		triggerRangePadding = 6,
		requireNearbyEnemy = true,
		preDuration = 0,
		minRank = 2,
		suppressAttackWhileActive = true,
		kind = "ShieldWall",
		maxTargets = 1,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.flame_eruption = {
	maxTargets = 3,
	owner = "염투사",
	duration = 3,
	cooldown = 5,
	description = "검을 땅에 꽂아 불길을 솟구치게 해 최대 3명에게 각각 {atk.png} 110% 피해를 입히고 {fire.png}을 부여합니다.",
	category = "aoe_dot",
	icon = "src/sprites/icons/skills/53FlameEruption.png",
	activationType = "active",
	target = "enemy",
	nameEn = "Flame Eruption",
	id = "flame_eruption",
	name = "화염 분출",
	ownerKey = "염투사",
	effects = {
		burnTickMul = 0.15,
		burnDuration = 3
	},
	runtime = {
		kind = "FlameEruption",
		activeAnim = "attack2",
		cooldown = 5,
		minRank = 2,
		radius = 110,
		dmgMul = 1.1,
		maxTargets = 3,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.guardian_oath = {
	maxTargets = 3,
	owner = "템플러",
	duration = 3,
	cooldown = 6,
	description = "포효해 자신과 {hp.png}이 가장 낮은 아군 2명이 3초 동안 템플러 최대 {hp.png}의 40% 보호막을 공유합니다.",
	category = "defense_support",
	icon = "src/sprites/icons/skills/54GuardianOath.png",
	activationType = "active",
	target = "self_ally",
	nameEn = "Guardian Oath",
	id = "guardian_oath",
	name = "수호의 맹세",
	ownerKey = "템플러",
	effects = {
		shieldDuration = 3,
		shieldMaxHpRatio = 0.4
	},
	runtime = {
		animationSpeed = 0.18,
		activeAnim = "attack2",
		duration = 3,
		cooldown = 6,
		minRank = 3,
		kind = "GuardianOath",
		maxTargets = 3,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.combustion_blast = {
	maxTargets = 3,
	owner = "플레어",
	duration = 3,
	cooldown = 6,
	description = "불꽃을 발사해 최대 3명에게 각각 {atk.png} 100% 피해와 {fire.png}을 부여합니다. 이미 {fire.png}상태인 적은 {fire.png}이 폭발해 {atk.png} 80% 추가 피해를 받습니다.",
	category = "aoe_dot",
	icon = "src/sprites/icons/skills/55CombustionBlast.png",
	activationType = "active",
	target = "enemy",
	nameEn = "Combustion Blast",
	id = "combustion_blast",
	name = "연소 폭발",
	ownerKey = "플레어",
	effects = {
		burnTickMul = 0.15,
		burnDuration = 3,
		explosionMul = 0.8
	},
	runtime = {
		kind = "CombustionBlast",
		activeAnim = "attack3",
		cooldown = 6,
		range = 135,
		minRank = 3,
		radius = 65,
		dmgMul = 1,
		maxTargets = 3,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.condemning_strike = {
	maxTargets = 1,
	owner = "팔라딘",
	duration = 2,
	cooldown = 6,
	description = "빛나는 망치로 적을 내려쳐 {atk.png} 180% 피해를 입히고, 2초 동안 스킬 사용을 막습니다.",
	category = "attack_disrupt",
	icon = "src/sprites/icons/skills/72CondemningStrike.png",
	activationType = "active",
	target = "enemy",
	nameEn = "Condemning Strike",
	id = "condemning_strike",
	name = "단죄의 일격",
	ownerKey = "RarePaladin",
	runtime = {
		animationSpeed = 0.14,
		activeAnim = "attack3",
		duration = 2,
		cooldown = 6,
		releaseFrame = 5,
		kind = "CondemningStrike",
		suppressAttackWhileActive = true,
		range = 40,
		minRank = 2,
		bossDuration = 1,
		dmgMul = 1.8,
		maxTargets = 1,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.judgments_radiance = {
	maxTargets = 2,
	owner = "심판관",
	duration = 3,
	cooldown = 7,
	description = "망치를 들어 빛을 터뜨려 주변 최대 2명에게 각각 {atk.png} 180% 피해를 입히고, 3초 동안 스킬 사용을 막습니다.",
	category = "attack_disrupt",
	icon = "src/sprites/icons/skills/74JudgmentsRadiance.png",
	activationType = "active",
	target = "enemy",
	nameEn = "Judgment’s Radiance",
	id = "judgments_radiance",
	name = "심판의 광휘",
	ownerKey = "심판관",
	runtime = {
		animationSpeed = 0.14,
		activeAnim = "attack3",
		duration = 3,
		cooldown = 7,
		releaseFrame = 5,
		kind = "JudgmentsRadiance",
		suppressAttackWhileActive = true,
		range = 40,
		minRank = 3,
		bossDuration = 1.5,
		dmgMul = 1.8,
		maxTargets = 2,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.frost_spike = {
	maxTargets = 2,
	owner = "서리칼날",
	duration = 1,
	cooldown = 6,
	description = "얼음 가시를 솟구쳐 전방 최대 2명에게 각각 {atk.png} 110% 피해를 입히고, 1초간 얼립니다.",
	category = "attack_freeze",
	icon = "src/sprites/icons/skills/73FrostSpike.png",
	activationType = "active",
	target = "enemy",
	nameEn = "Frost Spike",
	id = "frost_spike",
	name = "서리 쐐기",
	ownerKey = "서리칼날",
	runtime = {
		animationSpeed = 0.18,
		activeAnim = "attack3",
		duration = 1,
		cooldown = 6,
		releaseFrame = 4,
		kind = "FrostSpike",
		suppressAttackWhileActive = true,
		range = 130,
		minRank = 2,
		dmgMul = 1.1,
		maxTargets = 2,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.glacial_shatter = {
	maxTargets = 3,
	owner = "빙결여제",
	duration = 1.5,
	cooldown = 7,
	description = "얼음 덩어리로 전방 최대 3명에게 각각 {atk.png} 80% 피해를 입히고 1.5초간 얼립니다. 덩어리가 깨지면 각각 {atk.png} 70% 추가 피해를 입힙니다.",
	category = "attack_freeze",
	icon = "src/sprites/icons/skills/75GlacialShatter.png",
	activationType = "active",
	target = "enemy",
	nameEn = "Glacial Shatter",
	id = "glacial_shatter",
	name = "빙하 파쇄",
	ownerKey = "빙결여제",
	runtime = {
		animationSpeed = 0.18,
		activeAnim = "attack2",
		duration = 1.5,
		cooldown = 7,
		releaseFrame = 4,
		kind = "GlacialShatter",
		suppressAttackWhileActive = true,
		range = 130,
		minRank = 3,
		dmgMul = 0.8,
		maxTargets = 3,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.spellblade_vortex = {
	maxTargets = 2,
	owner = "마검사",
	duration = 0.8,
	cooldown = 6,
	description = "가장 먼 적에게 마검을 던집니다.\n마검이 회전하며 대상과 그 대상에게 가장 가까운 적 1명에게 피해를 입히고, 그 적을 대상 쪽으로 끌어당깁니다.",
	category = "attack_disrupt",
	icon = "src/sprites/icons/skills/76SpellbladeVortex.png",
	activationType = "active",
	target = "enemy",
	nameEn = "Spellblade Vortex",
	id = "spellblade_vortex",
	name = "마검 소용돌이",
	ownerKey = "마검사",
	runtime = {
		animationSpeed = 0.1,
		activeAnim = "attack2",
		duration = 0.8,
		cooldown = 6,
		kind = "SpellbladeVortex",
		releaseFrame = 3,
		dmgMul = 1.4,
		suppressAttackWhileActive = true,
		minRank = 2,
		pullDistance = 50,
		splashDmgMul = 0.8,
		maxTargets = 2,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.arcane_collapse = {
	maxTargets = 3,
	owner = "게이즈",
	duration = 1,
	cooldown = 7,
	description = "가장 먼 적에게 초록 구체를 던집니다. 구체가 주변 적 최대 2명을 끌어당긴 뒤 폭발해 각각 {atk.png} 90% 피해를 입힙니다.",
	category = "aoe_disrupt_amplify",
	icon = "src/sprites/icons/skills/77ArcaneCollapse.png",
	activationType = "active",
	target = "enemy",
	nameEn = "Arcane Collapse",
	id = "arcane_collapse",
	name = "마력 붕괴",
	ownerKey = "게이즈",
	runtime = {
		animationSpeed = 0.1,
		activeAnim = "attack3",
		duration = 1,
		cooldown = 7,
		radius = 90,
		releaseFrame = 5,
		kind = "ArcaneCollapse",
		suppressAttackWhileActive = true,
		minRank = 3,
		pullDistance = 50,
		dmgMul = 0.9,
		maxTargets = 3,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.shadow_harvest = {
	description = "적을 처치하면 그림자를 흡수해\n2초 동안 자신의 최대 {hp.png} 15% 만큼 보호막을 얻습니다.",
	owner = "암검사",
	duration = 2,
	cooldown = 0,
	icon = "src/sprites/icons/skills/78ShadowHarvest.png",
	category = "lethal_survival",
	activationType = "passive",
	target = "self",
	cooldownLabel = "passive",
	nameEn = "Shadow Harvest",
	id = "shadow_harvest",
	name = "그림자 수확",
	ownerKey = "암검사",
	effects = {
		shieldMaxHpRatio = 0.15
	},
	runtime = {
		minRank = 2,
		duration = 2,
		kind = "ShadowHarvest",
		cooldown = 0,
		alwaysShowBarInBattle = true,
		hpBarLiftBars = 1,
		internalCooldown = 3,
		showBarInBattle = true
	}
}
M.definitions.ruin_tremor = {
	maxTargets = 3,
	owner = "마그누스",
	duration = 3,
	cooldown = 5,
	description = "적을 처치하면 발을 굴러 주변 최대 3명에게\n각각 {atk.png} 70% 피해를 입히고 3초간 보호막을 얻습니다.",
	category = "aoe_survival",
	icon = "src/sprites/icons/skills/79RuinTremor.png",
	activationType = "passive",
	target = "self_enemy",
	nameEn = "Ruin Tremor",
	id = "ruin_tremor",
	name = "파멸의 진동",
	ownerKey = "마그누스",
	effects = {
		shieldMaxHpRatio = 0.15
	},
	runtime = {
		animationSpeed = 0.18,
		activeAnim = "attack3",
		duration = 3,
		cooldown = 5,
		releaseFrame = 3,
		kind = "RuinTremor",
		suppressAttackWhileActive = true,
		minRank = 3,
		radius = 64,
		dmgMul = 0.7,
		maxTargets = 3,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.arrow_rain = {
	maxTargets = 3,
	owner = "암흑사수",
	duration = 0,
	cooldown = 7,
	durationText = "낙하 종료까지",
	category = "attack_disrupt",
	description = "화살비를 차례로 떨어뜨려 적을 뒤로 밀어내고,\n한 발마다 {atk.png} 70% 피해를 입힙니다.",
	activationType = "active",
	maxArrows = 3,
	target = "enemy",
	icon = "src/sprites/icons/skills/80ArrowRain.png",
	nameEn = "Arrow Rain",
	id = "arrow_rain",
	name = "화살비",
	ownerKey = "암흑사수",
	runtime = {
		animationSpeed = 0.09,
		activeAnim = "attack3",
		arrows = 3,
		cooldown = 7,
		minRank = 2,
		kind = "ArrowRain",
		suppressAttackWhileActive = true,
		releaseFrame = 12,
		dmgMul = 0.7,
		maxTargets = 3,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.twilight_barrage = {
	maxTargets = 4,
	owner = "레이븐",
	duration = 0,
	cooldown = 8,
	durationText = "낙하 종료까지",
	category = "attack_disrupt",
	description = "화살 폭우를 쏟아내 적들을 밀어내고,\n한 발마다 {atk.png} 60% 피해를 입힙니다.",
	activationType = "active",
	maxArrows = 5,
	target = "enemy",
	icon = "src/sprites/icons/skills/81TwilightBarrage.png",
	nameEn = "Twilight Barrage",
	id = "twilight_barrage",
	name = "황혼 폭우",
	ownerKey = "레이븐",
	runtime = {
		animationSpeed = 0.09,
		height = 135,
		arrows = 5,
		cooldown = 8,
		maxTargets = 4,
		kind = "ArrowRain",
		releaseFrame = 12,
		dmgMul = 0.6,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true,
		activeAnim = "attack3",
		suppressAttackWhileActive = true,
		fall = 0.55,
		minRank = 3,
		style = "twilight",
		gap = 0.16
	}
}
M.definitions.hollow_arrow = {
	maxTargets = 1,
	maxProjectiles = 2,
	duration = 0,
	cooldown = 7,
	owner = "환영사수",
	category = "attack_defense",
	durationText = "화살 소멸까지",
	activationType = "active",
	description = "{atk.png} 170% 피해를 주는 큰 환영 화살을 쏩니다.\n날아가며 적의 기본 공격 투사체를 최대 2개 삼켜 더 강해집니다.",
	target = "enemy_projectile",
	icon = "src/sprites/icons/skills/82HollowArrow.png",
	nameEn = "Hollow Arrow",
	id = "hollow_arrow",
	name = "허상 화살",
	ownerKey = "환영사수",
	runtime = {
		animationSpeed = 0.09,
		activeAnim = "attack2",
		suppressAttackWhileActive = true,
		cooldown = 7,
		maxProjectiles = 2,
		releaseFrame = 8,
		maxTargets = 1,
		kind = "HollowArrow",
		minRank = 2,
		dmgMul = 1.7,
		swallowDmgMul = 0.3,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.devouring_arrow = {
	maxTargets = 1,
	maxProjectiles = 3,
	duration = 0,
	cooldown = 8,
	owner = "미라지",
	category = "attack_defense",
	durationText = "화살 소멸까지",
	activationType = "active",
	description = "{atk.png} 240% 피해를 주는 거대한 환영 화살을 쏩니다.\n날아가며 적의 기본 공격 투사체를 최대 3개 삼켜 더 강해집니다.",
	target = "enemy_projectile",
	icon = "src/sprites/icons/skills/83DevouringArrow.png",
	nameEn = "Devouring Arrow",
	id = "devouring_arrow",
	name = "탐식의 화살",
	ownerKey = "미라지",
	runtime = {
		animationSpeed = 0.09,
		maxProjectiles = 3,
		sheet = "src/sprites/units/ArcherMan/04Legend/03LegendArcherMan_02_01Skill.png",
		cooldown = 8,
		sizeStep = 1,
		style = "devouring",
		releaseFrame = 8,
		dmgMul = 2.4,
		swallowDmgMul = 0.3,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true,
		activeAnim = "attack2",
		suppressAttackWhileActive = true,
		minRank = 3,
		kind = "HollowArrow",
		maxTargets = 1
	}
}
M.definitions.chain_spear = {
	maxTargets = 1,
	owner = "흑위병",
	duration = 0,
	cooldown = 7,
	durationText = "끌어오기 종료까지",
	category = "attack_disrupt",
	description = "가장 먼 적에게 사슬창을 던져\n{atk.png} 150% 피해를 입히고 자신의 앞으로 끌어옵니다.",
	activationType = "active",
	icon = "src/sprites/icons/skills/84ChainSpear.png",
	target = "enemy",
	nameEn = "Chain Spear",
	id = "chain_spear",
	name = "철쇄 투창",
	ownerKey = "흑위병",
	runtime = {
		animationSpeed = 0.1,
		activeAnim = "attack2",
		suppressAttackWhileActive = true,
		cooldown = 7,
		releaseFrame = 3,
		kind = "ChainSpear",
		minRank = 2,
		range = 180,
		pullTo = 55,
		dmgMul = 1.5,
		maxTargets = 1,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.execution_chain = {
	maxTargets = 1,
	owner = "처형자",
	duration = 3,
	cooldown = 7,
	description = "가장 먼 적에게 사슬창을 던져\n{atk.png} 180% 피해를 입히고 자신의 앞으로 끌어옵니다.\n맞은 적은 3초 동안 출혈합니다.",
	category = "attack_disrupt",
	icon = "src/sprites/icons/skills/85ExecutionChain.png",
	activationType = "active",
	target = "enemy",
	nameEn = "Execution Chain",
	id = "execution_chain",
	name = "처형 사슬",
	ownerKey = "처형자",
	runtime = {
		animationSpeed = 0.1,
		kind = "ChainSpear",
		minRank = 3,
		cooldown = 7,
		bleedDmgMulPerTick = 0.1,
		showBarInBattle = true,
		alwaysShowBarInBattle = true,
		releaseFrame = 4,
		dmgMul = 1.8,
		hpBarLiftBars = 1,
		bleedDur = 3,
		bleedTickInterval = 0.5,
		activeAnim = "attack2",
		suppressAttackWhileActive = true,
		range = 180,
		pullTo = 55,
		style = "execution",
		maxTargets = 1,
		marker = {
			72,
			72,
			107
		},
		spear = {
			cut = 23,
			row = 16.5,
			sheet = "src/sprites/units/SpearMan/04Legend/03LegendSpearMan_01_01Projectile.png",
			chainX = 2.5,
			tip = 31
		}
	}
}
M.definitions.spectral_rush = {
	maxTargets = 3,
	owner = "망령병",
	duration = 0,
	cooldown = 7,
	durationText = "망령 귀환까지",
	category = "attack_pierce",
	description = "몸에서 망령이 빠져나와 적들을 관통하며\n최대 3명에게 각각 {atk.png} 130% 피해를 입힌 뒤 돌아옵니다.",
	activationType = "active",
	icon = "src/sprites/icons/skills/86SpectralRush.png",
	target = "enemy",
	nameEn = "Spectral Rush",
	id = "spectral_rush",
	name = "혼령 돌파",
	ownerKey = "망령병",
	runtime = {
		animationSpeed = 0.1,
		activeAnim = "attack2",
		suppressAttackWhileActive = true,
		cooldown = 7,
		kind = "SpectralRush",
		minRank = 2,
		range = 150,
		releaseFrame = 4,
		dmgMul = 1.3,
		maxTargets = 3,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.spectral_return = {
	maxTargets = 4,
	owner = "레버넌트",
	duration = 0,
	cooldown = 8,
	durationText = "망령 귀환까지",
	category = "attack_pierce",
	description = "망령이 몸에서 빠져나와 적 최대 4명을 관통해\n각각 {atk.png} 100% 피해를 입히고,\n돌아오며 다시 각각 {atk.png} 80% 피해를 입힙니다.",
	activationType = "active",
	icon = "src/sprites/icons/skills/87SpectralReturn.png",
	target = "enemy",
	nameEn = "Spectral Return",
	id = "spectral_return",
	name = "망령 회귀",
	ownerKey = "SpearRevenant",
	runtime = {
		animationSpeed = 0.1,
		sheet = "src/sprites/units/SpearMan/04Legend/03LegendSpearMan_02_01Skill.png",
		cooldown = 8,
		style = "revenant",
		releaseFrame = 4,
		dmgMul = 1,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true,
		activeAnim = "attack2",
		suppressAttackWhileActive = true,
		anchorY = 23.5,
		anchorX = 18.5,
		returnDmgMul = 0.8,
		range = 150,
		minRank = 3,
		kind = "SpectralRush",
		maxTargets = 4,
		streaks = {
			x = 1,
			spear = 19,
			rows = {
				13,
				19,
				17
			}
		}
	}
}
M.definitions.abyssal_ray = {
	maxTargets = 1,
	owner = "심연술사",
	duration = 3,
	cooldown = 6,
	durationText = "광선 3초",
	category = "attack_channel",
	description = "점점 강해지는 광선을 3초간 쏘아 총 {atk.png} 480% 피해를 입힙니다.\n대상이 쓰러지면 남은 광선을 다른 적에게 돌립니다.",
	activationType = "active",
	icon = "src/sprites/icons/skills/88AbyssalRay.png",
	target = "enemy",
	nameEn = "Abyssal Ray",
	id = "abyssal_ray",
	name = "심연 광선",
	ownerKey = "심연술사",
	runtime = {
		animationSpeed = 0.08,
		swayPeriod = 0.25,
		cooldown = 6,
		beam = 3,
		windup = 0.4,
		interval = 0.5,
		releaseFrame = 4,
		alwaysShowBarInBattle = true,
		hpBarLiftBars = 1,
		showBarInBattle = true,
		activeAnim = "attack2",
		suppressAttackWhileActive = true,
		minRank = 2,
		kind = "AbyssalRay",
		maxTargets = 1,
		steps = {
			0.4,
			0.4,
			0.8,
			0.8,
			1.2,
			1.2
		},
		marker = {
			214,
			182,
			241
		},
		sway = {
			0.35,
			0.6
		}
	}
}
M.definitions.arcane_unleashing = {
	maxTargets = 3,
	owner = "아크메이지",
	duration = 3,
	cooldown = 6,
	durationText = "광선 3초",
	category = "attack_channel",
	description = "점점 강해지는 세 갈래 광선으로 3초간 총 {atk.png} 660% 피해를 나눠 줍니다.\n적이 적으면 여러 광선을 한 적에게 집중합니다.",
	activationType = "active",
	icon = "src/sprites/icons/skills/89ArcaneUnleashing.png",
	target = "enemy",
	nameEn = "Arcane Unleashing",
	id = "arcane_unleashing",
	name = "마력 해방",
	ownerKey = "아크메이지",
	runtime = {
		animationSpeed = 0.08,
		swayPeriod = 0.25,
		cooldown = 6,
		beam = 3,
		windup = 0.4,
		interval = 0.5,
		style = "arcane",
		releaseFrame = 4,
		alwaysShowBarInBattle = true,
		hpBarLiftBars = 1,
		showBarInBattle = true,
		activeAnim = "attack2",
		suppressAttackWhileActive = true,
		minRank = 3,
		beams = 3,
		kind = "AbyssalRay",
		maxTargets = 3,
		steps = {
			0.2,
			0.2,
			0.35,
			0.35,
			0.55,
			0.55
		},
		marker = {
			247,
			247,
			247
		},
		sway = {
			0.35,
			0.6
		}
	}
}
M.definitions.life_siphon = {
	maxTargets = 1,
	owner = "흑마법사",
	duration = 10,
	cooldown = 6,
	durationText = "구슬 최대 10초",
	category = "attack_heal_support",
	description = "해골탄을 쏘아 {atk.png} 160% 피해를 주고,\n빼앗은 체력의 절반을 구슬에 담습니다.\n구슬은 체력이 70% 이하인 아군을 회복시킵니다.",
	activationType = "active",
	icon = "src/sprites/icons/skills/90LifeSiphon.png",
	target = "enemy_ally",
	nameEn = "Life Siphon",
	id = "life_siphon",
	name = "생명 착취",
	ownerKey = "흑마법사",
	runtime = {
		kind = "LifeSiphon",
		activeAnim = "attack",
		suppressAttackWhileActive = true,
		cooldown = 6,
		maxTargets = 1,
		releaseFrame = 5,
		maxOrbs = 1,
		alwaysShowBarInBattle = true,
		minRank = 2,
		hpBarLiftBars = 1,
		dmgMul = 1.6,
		orbLife = 10,
		healBelow = 0.7,
		drainRatio = 0.5,
		showBarInBattle = true,
		marker = {
			70,
			204,
			94
		}
	}
}
M.definitions.soul_feast = {
	maxTargets = 2,
	owner = "워록",
	duration = 10,
	cooldown = 7,
	durationText = "구슬 최대 10초",
	category = "attack_heal_support",
	description = "해골탄을 쏘아 적 최대 2명에게 각각 {atk.png} 180% 피해를 주고,\n빼앗은 체력의 절반을 구슬에 담습니다.\n구슬은 체력이 70% 이하인 아군을 회복시킵니다.",
	activationType = "active",
	icon = "src/sprites/icons/skills/90SoulFeast.png",
	target = "enemy_ally",
	nameEn = "Soul Feast",
	id = "soul_feast",
	name = "영혼 연회",
	ownerKey = "워록",
	runtime = {
		gone = 2,
		frames = 4,
		sheet = "src/sprites/units/Mage/04Legend/03LegendMage_02_01Skill.png",
		cooldown = 7,
		maxOrbs = 2,
		style = "feast",
		alwaysShowBarInBattle = true,
		releaseFrame = 5,
		hpBarLiftBars = 1,
		dmgMul = 1.8,
		orbLife = 10,
		healBelow = 0.7,
		drainRatio = 0.5,
		showBarInBattle = true,
		activeAnim = "attack",
		suppressAttackWhileActive = true,
		anchorY = 8,
		anchorX = 9.5,
		range = 200,
		minRank = 3,
		kind = "LifeSiphon",
		maxTargets = 2,
		bend = 0.7,
		overshoot = 8,
		sink = 6,
		pixelHit = true,
		marker = {
			139,
			171,
			195
		},
		hovers = {
			{
				y = -28,
				x = -18
			},
			{
				y = -44,
				x = 8
			}
		}
	}
}
M.definitions.nightmare_flurry = {
	maxTargets = 1,
	owner = "나이트메어",
	duration = 0,
	cooldown = 0,
	description = "기본 공격 시 20% 확률로 마력 찌르기를 3회 연속 발동해,\n총 {atk.png} 200% 피해를 입힙니다.",
	category = "attack_combo",
	icon = "src/sprites/icons/skills/91NightmareFlurry.png",
	activationType = "passive",
	target = "enemy",
	cooldownLabel = "passive",
	nameEn = "Nightmare Flurry",
	id = "nightmare_flurry",
	name = "악몽 연격",
	ownerKey = "나이트메어",
	runtime = {
		chance = 0.2,
		activeAnim = "attack3",
		cooldown = 0,
		suppressAttackWhileActive = true,
		showBarInBattle = true,
		internalCooldown = 2,
		minRank = 2,
		kind = "NightmareFlurry",
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		steps = {
			0.4,
			0.4,
			1.2
		},
		tip = {
			y = 19.5,
			x = 30.5
		},
		charge = {
			y = 20.5,
			x = 21.5
		}
	}
}
M.definitions.shrink_ray = {
	maxTargets = 1,
	owner = "LegendarySpecter",
	duration = 3,
	cooldown = 7,
	description = "축소 광선을 발사해\n{atk.png} 140% 피해를 입힙니다.\n맞은 적은 3초간 작아져 주는 직접 피해가 30% 감소합니다.",
	category = "attack_debuff",
	icon = "src/sprites/icons/skills/95ShrinkRay.png",
	activationType = "active",
	target = "enemy",
	nameEn = "Shrink Ray",
	id = "shrink_ray",
	name = "축소 광선",
	ownerKey = "LegendarySpecter",
	runtime = {
		animationSpeed = 0.08,
		cooldown = 7,
		duration = 3,
		bossScale = 0.9,
		scale = 0.75,
		bossCut = 0.1,
		castOnCooldown = true,
		cut = 0.3,
		releaseFrame = 7,
		alwaysShowBarInBattle = true,
		dmgMul = 1.4,
		hpBarLiftBars = 1,
		showBarInBattle = true,
		activeAnim = "attack2",
		suppressAttackWhileActive = true,
		range = 150,
		minRank = 2,
		kind = "ShrinkRay",
		marker = {
			235,
			209,
			10
		}
	}
}
M.definitions.titans_gaze = {
	maxTargets = 2,
	owner = "CrownRevenant",
	duration = 3,
	cooldown = 7,
	description = "축소 광선을 발사해\n전방 최대 2명에게 각각 {atk.png} 140% 피해를 입힙니다.\n맞은 적들은 3초간 작아져 주는 직접 피해가 35% 감소합니다.",
	category = "attack_debuff",
	icon = "src/sprites/icons/skills/96Titan’sGaze.png",
	activationType = "active",
	target = "enemy",
	nameEn = "Titan's Gaze",
	id = "titans_gaze",
	name = "거인의 마안",
	ownerKey = "CrownRevenant",
	runtime = {
		animationSpeed = 0.08,
		cooldown = 7,
		duration = 3,
		bossScale = 0.9,
		scale = 0.75,
		bossCut = 0.1,
		castOnCooldown = true,
		cut = 0.35,
		releaseFrame = 7,
		style = "titan",
		dmgMul = 1.4,
		alwaysShowBarInBattle = true,
		hpBarLiftBars = 1,
		showBarInBattle = true,
		activeAnim = "attack2",
		suppressAttackWhileActive = true,
		range = 190,
		minRank = 3,
		kind = "ShrinkRay",
		maxTargets = 2,
		marker = {
			218,
			141,
			39
		}
	}
}
M.definitions.guardian_swordfall = {
	maxTargets = 2,
	owner = "백기사",
	duration = 5,
	cooldown = 7,
	description = "아군 최대 2명 앞에 빛의 검을 떨어뜨려 주변 적에게\n{atk.png} 60% 피해를 줍니다.\n각 검은 해당 아군이 받는 직접 공격 1회를 막고 깨지며\n주변 적에게 {atk.png} 40% 피해를 줍니다.",
	category = "defense_support_aoe",
	icon = "src/sprites/icons/skills/100GuardianSwordfall.png",
	activationType = "active",
	target = "ally_enemy",
	nameEn = "Guardian Swordfall",
	id = "guardian_swordfall",
	name = "수호검 강림",
	ownerKey = "백기사",
	runtime = {
		animationSpeed = 0.08,
		cooldown = 7,
		sheet = "src/sprites/units/SwordMan/05Prism/02PrismSwordMan_02Skill.png",
		threat = 90,
		breakDmgMul = 0.4,
		maxHits = 2,
		duration = 5,
		style = "prism",
		releaseFrame = 6,
		dmgMul = 0.6,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true,
		activeAnim = "attack2",
		suppressAttackWhileActive = true,
		minRank = 2,
		kind = "GuardianSwordfall",
		maxTargets = 2
	}
}
M.definitions.grail_swordfall = {
	maxTargets = 3,
	owner = "성배기사",
	duration = 6,
	cooldown = 8,
	description = "아군 최대 3명 앞에 거대한 빛의 검을 떨어뜨려 주변 적에게\n{atk.png} 70% 피해를 줍니다.\n각 검은 해당 아군이 받는 직접 공격 1회를 막고 깨지며\n주변 적에게 {atk.png} 50% 피해를 줍니다.",
	category = "defense_support_aoe",
	icon = "src/sprites/icons/skills/101GrailSwordfall.png",
	activationType = "active",
	target = "ally_enemy",
	nameEn = "Grail Swordfall",
	id = "grail_swordfall",
	name = "성배검 강림",
	ownerKey = "성배기사",
	runtime = {
		animationSpeed = 0.08,
		stagger = 0.18,
		sheet = "src/sprites/units/SwordMan/05Prism/03PrismSwordMan_02_01Skill.png",
		threat = 90,
		breakDmgMul = 0.5,
		maxHits = 2,
		cooldown = 8,
		duration = 6,
		releaseFrame = 6,
		style = "grail_meteor",
		dmgMul = 0.7,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true,
		activeAnim = "attack2",
		suppressAttackWhileActive = true,
		minRank = 3,
		kind = "GuardianSwordfall",
		maxTargets = 3
	}
}
M.definitions.salvation_arrow = {
	maxTargets = 1,
	owner = "큐피드",
	duration = 0,
	cooldown = 0,
	description = "처음 쓰러진 아군 1명을 최대 {hp.png}의 40%로 부활시킵니다.",
	category = "support_revive",
	icon = "src/sprites/icons/skills/102CelestialRescue.png",
	activationType = "passive",
	target = "dead_ally",
	nameEn = "Salvation Arrow",
	id = "salvation_arrow",
	name = "구원의 화살",
	ownerKey = "큐피드",
	runtime = {
		animationSpeed = 0.08,
		activeAnim = "attack2",
		sheet = "src/sprites/units/ArcherMan/05Prism/02PrismArcherMan_01Skill.png",
		cooldown = 0,
		duration = 0,
		releaseFrame = 8,
		kind = "SalvationArrow",
		arrowY = 0,
		minRank = 2,
		arrowX = 14,
		style = "heaven",
		suppressAttackWhileActive = true,
		bodySheet = "src/sprites/units/ArcherMan/05Prism/02PrismArcherMan_01.png",
		hpFrac = 0.4
	}
}
M.definitions.celestial_return = {
	maxTargets = 1,
	owner = "세라프",
	duration = 0,
	cooldown = 0,
	description = "처음 쓰러진 아군 1명을 최대 {hp.png}의 60%로 부활시키고,\n그 아군의 스킬을 즉시 사용 가능한 상태로 만듭니다.",
	category = "support_revive",
	icon = "src/sprites/icons/skills/103CelestialRescue.png",
	activationType = "passive",
	target = "dead_ally",
	nameEn = "Celestial Return",
	id = "celestial_return",
	name = "천상의 귀환",
	ownerKey = "세라프",
	runtime = {
		animationSpeed = 0.11,
		refreshSkill = true,
		sheet = "src/sprites/units/ArcherMan/05Prism/03PrismArcherMan_01_01Skill.png",
		cooldown = 0,
		duration = 0,
		style = "seraph_gate",
		releaseFrame = 8,
		skyMargin = 40,
		arrowY = 1,
		arrowX = 18.5,
		alwaysShowBarInBattle = true,
		bodySheet = "src/sprites/units/ArcherMan/05Prism/03PrismArcherMan_01_01.png",
		hpBarLiftBars = 1,
		hpFrac = 0.6,
		showBarInBattle = true,
		activeAnim = "attack2",
		suppressAttackWhileActive = true,
		minRank = 3,
		kind = "SalvationArrow",
		fade = 0.4,
		stand = 0.25,
		arrowQuad = {
			16,
			1,
			5,
			11
		}
	}
}
M.definitions.chain_snipe = {
	maxTargets = 2,
	owner = "은빛사수",
	duration = 0,
	cooldown = 7,
	durationText = "연속 사격 종료까지",
	category = "attack_finisher",
	description = "{hp.png} 가장 낮은 적을 저격해 {atk.png} 240% 피해를 줍니다.\n처치하면 다른 적을 한 번 더 저격합니다.",
	activationType = "active",
	icon = "src/sprites/icons/skills/104ChainSnipe.png",
	target = "enemy",
	nameEn = "Chain Snipe",
	id = "chain_snipe",
	name = "연쇄 저격",
	ownerKey = "은빛사수",
	runtime = {
		animationSpeed = 0.08,
		kind = "ChainSnipe",
		sheet = "src/sprites/units/ArcherMan/05Prism/02PrismArcherMan_02Skill.png",
		cooldown = 7,
		hpBarLiftBars = 1,
		releaseFrame = 5,
		dmgMul = 2.4,
		shotSound = "silverSnipeShot",
		chargeSound = "silverSnipeCharge",
		alwaysShowBarInBattle = true,
		showBarInBattle = true,
		chainDmgMul = 1.6,
		activeAnim = "attack2",
		suppressAttackWhileActive = true,
		minRank = 2,
		style = "rail_flash",
		maxTargets = 2
	}
}
M.definitions.eclipse_snipe = {
	maxTargets = 3,
	owner = "이클립스",
	duration = 0,
	cooldown = 8,
	durationText = "연속 사격 종료까지",
	category = "attack_finisher",
	description = "{hp.png} 가장 낮은 적을 저격해 {atk.png} 300% 피해를 줍니다.\n처치할 때마다 다음 적을 저격하며, 최대 3명까지 공격합니다.",
	activationType = "active",
	icon = "src/sprites/icons/skills/105EclipseSnipe.png",
	target = "enemy",
	nameEn = "Eclipse Snipe",
	id = "eclipse_snipe",
	name = "일식 저격",
	ownerKey = "이클립스",
	runtime = {
		animationSpeed = 0.08,
		sheet = "src/sprites/units/ArcherMan/05Prism/03PrismArcherMan_02_01Skill.png",
		cooldown = 8,
		kind = "ChainSnipe",
		hpBarLiftBars = 1,
		releaseFrame = 5,
		dmgMul = 3,
		shotSound = "eclipseSnipeShot",
		chargeSound = "eclipseSnipeCharge",
		alwaysShowBarInBattle = true,
		showBarInBattle = true,
		activeAnim = "attack2",
		suppressAttackWhileActive = true,
		minRank = 3,
		style = "eclipse_flare",
		maxTargets = 3,
		shotMuls = {
			3,
			1.5,
			1
		}
	}
}
M.definitions.rift_arsenal = {
	maxTargets = 3,
	owner = "천공병",
	duration = 4,
	cooldown = 7,
	description = "균열에서 창을 꺼내서 발사해 {atk.png} 180% 피해를 줍니다.\n4초간 다른 아군이 액티브 스킬을 쓰면 추가 창을 최대 2개 발사합니다.",
	category = "attack_combo",
	icon = "src/sprites/icons/skills/106RiftArsenal.png",
	activationType = "active",
	target = "enemy",
	nameEn = "Rift Arsenal",
	id = "rift_arsenal",
	name = "균열 무기고",
	ownerKey = "천공병",
	runtime = {
		animationSpeed = 0.08,
		range = 170,
		sheet = "src/sprites/units/SpearMan/05Prism/02PrismSpearMan_01Skill.png",
		cooldown = 7,
		duration = 4,
		style = "golden_heaven",
		releaseFrame = 6,
		dmgMul = 1.8,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true,
		activeAnim = "attack2",
		suppressAttackWhileActive = true,
		riftSheet = "src/sprites/units/SpearMan/05Prism/02PrismSpearMan_01Skill2.png",
		maxExtra = 2,
		extraDmgMul = 1,
		minRank = 2,
		kind = "RiftArsenal"
	}
}
M.definitions.celestial_arsenal = {
	maxTargets = 4,
	owner = "발키리",
	duration = 5,
	cooldown = 8,
	description = "균열에서 창을 꺼내서 발사해 {atk.png} 200% 피해를 줍니다.\n5초간 다른 아군이 액티브 스킬을 쓰면 추가 창을 최대 3개 발사합니다.",
	category = "attack_combo",
	icon = "src/sprites/icons/skills/107CelestialArsenal.png",
	activationType = "active",
	target = "enemy",
	nameEn = "Celestial Arsenal",
	id = "celestial_arsenal",
	name = "천공 무기고",
	ownerKey = "발키리",
	runtime = {
		animationSpeed = 0.08,
		style = "valhalla_gate",
		sheet = "src/sprites/units/SpearMan/05Prism/03PrismSpearMan_01_01Skill.png",
		cooldown = 8,
		range = 180,
		duration = 5,
		impactTime = 0.9,
		releaseFrame = 6,
		dmgMul = 2,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true,
		activeAnim = "attack2",
		suppressAttackWhileActive = true,
		riftSheet = "src/sprites/units/SpearMan/05Prism/03PrismSpearMan_01_01Skill2.png",
		maxExtra = 3,
		extraDmgMul = 1,
		minRank = 3,
		kind = "RiftArsenal"
	}
}
M.definitions.lance_extension = {
	maxTargets = 2,
	owner = "창술사",
	duration = 3,
	cooldown = 7,
	description = "3초간 창이 길어져 기본 공격으로 전방 최대 2명을 꿰뚫습니다.\n주 대상에게 {atk.png} 130%, 뒤의 적에게 60% 피해를 줍니다.",
	category = "enhance_pierce",
	icon = "src/sprites/icons/skills/108LanceExtension.png",
	activationType = "active",
	target = "self_enemy",
	nameEn = "Lance Extension",
	id = "lance_extension",
	name = "장창 전개",
	ownerKey = "창술사",
	runtime = {
		animationSpeed = 0.06,
		duration = 3,
		cooldown = 7,
		joinX = 30,
		kind = "LanceExtension",
		activeAnim = "attack2",
		range = 130,
		showBarInBattle = true,
		dmgMul = 1.3,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		swingAnim = "attack3",
		paletteCore = "FFF6B1",
		hitFrame = 4,
		minRank = 2,
		riseFrom = 5,
		style = "crimson_edge",
		maxTargets = 2,
		skillSheet = "src/sprites/units/SpearMan/05Prism/02PrismSpearMan_02Skill.png",
		riseSheet = "src/sprites/units/SpearMan/05Prism/02PrismSpearMan_02Rise.png",
		pierceDmgMul = 0.6,
		swingSkill = {
			1,
			2,
			3,
			4,
			4,
			5,
			5
		},
		palette = {
			"AB3F2F",
			"F5E462",
			"AB3F2F",
			"6B181A"
		}
	}
}
M.definitions.peerless_spear = {
	maxTargets = 3,
	owner = "랜스마스터",
	duration = 4,
	cooldown = 8,
	description = "4초간 창이 길어져 기본 공격으로 전방 최대 3명을 꿰뚫습니다.\n주 대상에게 {atk.png} 130%, 뒤의 적들에게 각각 60% 피해를 줍니다.",
	category = "enhance_pierce",
	icon = "src/sprites/icons/skills/109PeerlessSpear.png",
	activationType = "active",
	target = "self_enemy",
	nameEn = "Peerless Spear",
	id = "peerless_spear",
	name = "무쌍 창술",
	ownerKey = "랜스마스터",
	runtime = {
		animationSpeed = 0.06,
		kind = "LanceExtension",
		duration = 4,
		handX = 40,
		alignSeam = true,
		joinW = 64,
		hitFrame = 4,
		style = "peerless_radiance",
		dmgMul = 1.3,
		paletteAccent = "B5D6DE",
		activeAnim = "attack2",
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		swingAnim = "attack3",
		showBarInBattle = true,
		paletteCore = "FFFFFF",
		cooldown = 8,
		range = 160,
		minRank = 3,
		riseFrom = 7,
		joinX = 62,
		maxTargets = 3,
		skillSheet = "src/sprites/units/SpearMan/05Prism/03PrismSpearMan_02_01Skill.png",
		riseSheet = "src/sprites/units/SpearMan/05Prism/03PrismSpearMan_02_01Rise.png",
		pierceDmgMul = 0.6,
		chargeAt = {
			28,
			24
		},
		swingSkill = {
			1,
			2,
			3,
			4,
			4,
			5,
			5
		},
		palette = {
			"F5E462",
			"AB3F2F",
			"BF9F3B",
			"6B181A"
		}
	}
}
M.definitions.flash_slash = {
	maxTargets = 1,
	owner = "듀라한",
	duration = 0,
	cooldown = 0,
	description = "기본 공격 7회마다 가장 먼 적에게 순간이동해\n{atk.png} 150% 피해를 입히고 돌아옵니다.",
	category = "attack_assault",
	icon = "src/sprites/icons/skills/98FlashSlash.png",
	activationType = "passive",
	target = "enemy",
	cooldownLabel = "passive",
	nameEn = "Flash Slash",
	id = "flash_slash",
	name = "섬광 참격",
	ownerKey = "듀라한",
	runtime = {
		animationSpeed = 0.08,
		activeAnim = "attack2",
		suppressAttackWhileActive = true,
		teleportAnim = "attack3",
		sameLane = true,
		charges = 7,
		releaseFrame = 6,
		cooldown = 0,
		minRank = 2,
		kind = "FlashSlash",
		dmgMul = 1.5,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.flash_barrage = {
	maxTargets = 3,
	owner = "팬텀",
	duration = 0,
	cooldown = 0,
	description = "기본 공격 7회마다 적들 사이를 순간이동하며\n서로 다른 적 최대 3명을 차례로 베고 돌아옵니다.",
	category = "attack_assault_aoe",
	icon = "src/sprites/icons/skills/99FlashBarrage.png",
	activationType = "passive",
	target = "enemy",
	cooldownLabel = "passive",
	nameEn = "Flash Barrage",
	id = "flash_barrage",
	name = "섬광 난무",
	ownerKey = "팬텀",
	runtime = {
		animationSpeed = 0.03,
		kind = "FlashSlash",
		cooldown = 0,
		releaseFrame = 6,
		dmgMul = 3,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true,
		activeAnim = "attack2",
		suppressAttackWhileActive = true,
		teleportAnim = "attack3",
		sameLane = true,
		charges = 7,
		extraDmgMul = 1.5,
		minRank = 3,
		style = "grand_gate",
		maxTargets = 3
	}
}
M.definitions.reapers_dance = {
	maxTargets = 3,
	owner = "리퍼",
	duration = 0,
	cooldown = 7,
	description = "쌍낫을 펼쳐 자신을 중심으로 사방을 베고,\n주변 적 최대 3명에게 각각 {atk.png} 160% 피해를 입힙니다.",
	category = "aoe_attack",
	icon = "src/sprites/icons/skills/97Reaper’sDance.png",
	activationType = "active",
	target = "nearby_enemy",
	nameEn = "Reaper's Dance",
	id = "reapers_dance",
	name = "사신의 원무",
	ownerKey = "리퍼",
	runtime = {
		animationSpeed = 0.08,
		activeAnim = "attack3",
		suppressAttackWhileActive = true,
		cooldown = 7,
		kind = "ReapersDance",
		minRank = 2,
		releaseFrame = 7,
		radius = 70,
		dmgMul = 1.6,
		maxTargets = 3,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.soul_severance = {
	maxTargets = 4,
	owner = "소울리퍼",
	duration = 0,
	cooldown = 8,
	description = "쌍낫의 힘을 사방으로 터뜨려,\n주변 적 최대 4명에게 각각 {atk.png} 180% 피해를 입힙니다.",
	category = "aoe_attack",
	icon = "src/sprites/icons/skills/97SoulSeverance.png",
	activationType = "active",
	target = "nearby_enemy",
	nameEn = "Soul Severance",
	id = "soul_severance",
	name = "영혼 절단",
	ownerKey = "소울리퍼",
	runtime = {
		animationSpeed = 0.08,
		activeAnim = "attack3",
		suppressAttackWhileActive = true,
		cooldown = 8,
		kind = "ReapersDance",
		linger = 1.2,
		style = "soul_tempest",
		minRank = 3,
		releaseFrame = 7,
		radius = 80,
		dmgMul = 1.8,
		maxTargets = 4,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.cataclysm_flurry = {
	maxTargets = 1,
	owner = "아포칼립스",
	duration = 0,
	cooldown = 0,
	description = "기본 공격 시 20% 확률로 마력 찌르기를 5회 연속 발동해,\n총 {atk.png} 280% 피해를 입힙니다.",
	category = "attack_combo",
	icon = "src/sprites/icons/skills/92CataclysmFlurry.png",
	activationType = "passive",
	target = "enemy",
	cooldownLabel = "passive",
	nameEn = "Cataclysm Flurry",
	id = "cataclysm_flurry",
	name = "재앙 연격",
	ownerKey = "아포칼립스",
	runtime = {
		chance = 0.2,
		activeAnim = "attack2",
		cooldown = 0,
		style = "cataclysm",
		suppressAttackWhileActive = true,
		internalCooldown = 2,
		minRank = 3,
		showBarInBattle = true,
		kind = "NightmareFlurry",
		alwaysShowBarInBattle = true,
		hpBarLiftBars = 1,
		jabs = 5,
		steps = {
			0.4,
			0.4,
			0.4,
			0.4,
			1.2
		},
		tip = {
			y = 18.5,
			x = 31.5
		},
		charge = {
			y = 18.5,
			x = 22.5
		}
	}
}
M.definitions.crescent_requital = {
	maxTargets = 3,
	owner = "초승달 여왕",
	duration = 5,
	cooldown = 9,
	description = "5초 동안 아군이 받은 직접 피해의 35%를 달빛이 기억합니다.\n종료 시 기억한 피해만큼 아군 최대 3명을 회복하고,\n그 절반만큼 체력이 가장 높은 적에게 피해를 줍니다.",
	category = "support_heal_attack",
	icon = "src/sprites/icons/skills/94CrescentRequital.png",
	activationType = "active",
	target = "ally_enemy",
	nameEn = "Crescent Requital",
	id = "crescent_requital",
	name = "초승의 환원",
	ownerKey = "초승달 여왕",
	runtime = {
		animationSpeed = 0.1,
		style = "queen",
		duration = 5,
		cooldown = 9,
		strikeRatio = 0.5,
		suppressAttackWhileActive = true,
		showBarInBattle = true,
		alwaysShowBarInBattle = true,
		releaseFrame = 4,
		hpBarLiftBars = 1,
		hover = 34,
		strikeDelay = 0.75,
		strikeRange = 260,
		activeAnim = "attack2",
		split = true,
		capMul = 4,
		ratio = 0.35,
		minRank = 3,
		kind = "MoonlitMemory",
		maxTargets = 3,
		marker = {
			247,
			247,
			247
		}
	}
}
M.definitions.moonlit_memory = {
	maxTargets = 2,
	owner = "월광사제",
	duration = 4,
	cooldown = 8,
	description = "4초 동안 아군이 받은 직접 피해의 30%를 달빛이 기억합니다.\n효과가 끝나면 기억한 피해만큼\n체력이 낮은 아군 최대 2명을 회복합니다.",
	category = "support_heal",
	icon = "src/sprites/icons/skills/93MoonlitMemory.png",
	activationType = "active",
	target = "ally",
	nameEn = "Moonlit Memory",
	id = "moonlit_memory",
	name = "달빛 기억",
	ownerKey = "월광사제",
	runtime = {
		animationSpeed = 0.1,
		activeAnim = "attack3",
		duration = 4,
		capMul = 3,
		atkCap = 150,
		cooldown = 8,
		releaseFrame = 4,
		ratio = 0.3,
		minRank = 2,
		suppressAttackWhileActive = true,
		kind = "MoonlitMemory",
		maxTargets = 2,
		alwaysShowBarInBattle = true,
		hpBarLiftBars = 1,
		showBarInBattle = true,
		marker = {
			247,
			247,
			247
		}
	}
}
M.definitions.spell_echo = {
	maxTargets = 1,
	owner = "예지술사",
	duration = 5,
	cooldown = 8,
	description = "아군 1명의 다음 스킬을 복제해,\n기존 원본 스킬의 절반의 효과를 냅니다.",
	category = "support",
	icon = "src/sprites/icons/skills/110SpellEcho.png",
	activationType = "active",
	target = "ally",
	nameEn = "Spell Echo",
	id = "spell_echo",
	name = "주문 복제",
	ownerKey = "예지술사",
	runtime = {
		animationSpeed = 0.075,
		activeAnim = "attack2",
		duration = 5,
		cooldown = 8,
		firstReady = 2,
		kind = "SpellEcho",
		releaseFrame = 5,
		ratio = 0.5,
		minRank = 2,
		suppressAttackWhileActive = true,
		style = "seer_orb",
		maxTargets = 1,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.prophetic_mirror = {
	maxTargets = 2,
	owner = "예언자",
	duration = 6,
	cooldown = 9,
	description = "아군 최대 2명의 다음 공격 주문을 각각 한 번 더 펼칩니다.\n복제 주문은 자신의 공격력을 기준으로 80% 위력을 냅니다.",
	category = "support",
	icon = "src/sprites/icons/skills/111PropheticMirror.png",
	activationType = "active",
	target = "ally",
	nameEn = "Prophetic Mirror",
	id = "prophetic_mirror",
	name = "예언의 거울",
	ownerKey = "예언자",
	runtime = {
		animationSpeed = 0.075,
		style = "oracle_orb",
		duration = 6,
		cooldown = 9,
		ratio = 0.8,
		flyTime = 0.42,
		releaseFrame = 7,
		orbY = 18,
		attackOnly = true,
		ownAtk = true,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true,
		activeAnim = "attack2",
		suppressAttackWhileActive = true,
		firstReady = 2,
		minRank = 3,
		kind = "SpellEcho",
		maxTargets = 2,
		core = {
			8625880,
			15451135,
			16360140,
			13086966
		}
	}
}
M.definitions.suppressive_round = {
	maxTargets = 1,
	owner = "화포수",
	duration = 3,
	cooldown = 5,
	description = "사거리가 가장 긴 적을 사격해 {atk.png} 150% 피해를 입히고, {dist.png} -35%를 부여합니다.",
	category = "attack_debuff",
	icon = "src/sprites/icons/skills/56SuppressiveRound.png",
	activationType = "active",
	target = "enemy",
	nameEn = "Suppressive Round",
	id = "suppressive_round",
	name = "제압탄",
	ownerKey = "화포수",
	runtime = {
		kind = "SuppressiveRound",
		activeAnim = "attack",
		duration = 3,
		cooldown = 5,
		minRank = 2,
		dmgMul = 1.5,
		maxTargets = 1,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.shatter_cannon = {
	maxTargets = 1,
	owner = "캐노니어",
	duration = 4,
	cooldown = 6,
	description = "{dist.png}가 가장 긴 적에게 강력한 포탄을 발사해 {atk.png} 200% 피해를 입히고, 4초 동안 {dist.png}를 60으로 감소시킵니다.",
	category = "attack_debuff",
	icon = "src/sprites/icons/skills/58ShatterCannon.png",
	activationType = "active",
	target = "enemy",
	nameEn = "Shatter Cannon",
	id = "shatter_cannon",
	name = "파쇄 포격",
	ownerKey = "캐노니어",
	runtime = {
		kind = "ShatterCannon",
		activeAnim = "attack2",
		duration = 4,
		cooldown = 6,
		minRank = 3,
		releaseFrame = 4,
		dmgMul = 2,
		maxTargets = 1,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.flame_descent = {
	durationText = "소환수 사망까지",
	description = "화염 정령 1마리를 소환합니다. 이미 있으면 정령과 함께 거대한 화염구를 발사해 최대 3명에게 각각 {atk.png} 110% 피해를 입힙니다.",
	duration = 0,
	cooldown = 8,
	category = "summon_attack",
	activationType = "active",
	target = "summon_enemy",
	nameEn = "Flame Descent",
	id = "flame_descent",
	name = "화령 강림",
	ownerKey = "샐러맨더",
	owner = "샐러맨더",
	maxSummons = 1,
	maxTargets = 3,
	icon = "src/sprites/icons/skills/67FlameDescent.png",
	effects = {
		burnDuration = 3,
		burnImmune = true,
		summonSpeed = 55,
		summonDistance = 55,
		summonASPD = 16,
		summonAtk = 18,
		summonHp = 170,
		burnTickMul = 0.3
	},
	runtime = {
		animationSpeed = 0.16,
		activeAnim = "attack2",
		suppressAttackWhileActive = true,
		cooldown = 8,
		minRank = 3,
		kind = "FlameDescent",
		releaseFrame = 3,
		dmgMul = 1.1,
		maxTargets = 3,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.call_of_the_dead = {
	maxTargets = 3,
	owner = "리치",
	duration = 0,
	maxSummons = 3,
	cooldown = 8,
	category = "summon",
	durationText = "소환수 사망까지",
	activationType = "active",
	description = "언데드 3마리를 소환합니다.\n재사용 시 쓰러진 소환수를 최대 2마리 보충합니다.",
	target = "summon",
	icon = "src/sprites/icons/skills/112CalloftheDead.png",
	nameEn = "Call of the Dead",
	id = "call_of_the_dead",
	name = "망자의 부름",
	ownerKey = "리치",
	runtime = {
		animationSpeed = 0.12,
		activeAnim = "attack2",
		suppressAttackWhileActive = true,
		cooldown = 8,
		style = "soul_aura",
		minRank = 2,
		showBarInBattle = true,
		alwaysShowBarInBattle = true,
		releaseFrame = 5,
		kind = "CallOfTheDead",
		hpBarLiftBars = 1,
		refill = 2,
		summons = 3
	}
}
M.definitions.legion_of_the_dead = {
	maxTargets = 3,
	owner = "리치로드",
	duration = 0,
	maxSummons = 3,
	cooldown = 8,
	category = "summon",
	durationText = "소환수 사망까지",
	activationType = "active",
	description = "언데드 3마리를 소환합니다.\n재사용 시 쓰러진 소환수를 최대 2마리 보충합니다.",
	target = "summon",
	icon = "src/sprites/icons/skills/113LegionOfTheDead.png",
	nameEn = "Legion of the Dead",
	id = "legion_of_the_dead",
	name = "망자의 군단",
	ownerKey = "리치로드",
	runtime = {
		animationSpeed = 0.06153846153846154,
		activeAnim = "attack2",
		suppressAttackWhileActive = true,
		cooldown = 8,
		style = "legion_aura",
		minRank = 3,
		showBarInBattle = true,
		roster = "lich_lord",
		releaseFrame = 6,
		alwaysShowBarInBattle = true,
		kind = "CallOfTheDead",
		hpBarLiftBars = 1,
		refill = 2,
		summons = 3
	}
}
M.definitions.bramble_prison = {
	maxTargets = 1,
	owner = "실반",
	duration = 3,
	cooldown = 7,
	durationText = "감옥 최대 3초",
	category = "defense_disrupt_attack",
	description = "적에게 {atk.png} 120% 피해를 주고 나무 감옥에 가둡니다.\n갇힌 적은 공격으로 감옥부터 부숩니다.",
	activationType = "active",
	icon = "src/sprites/icons/skills/114BramblePrison.png",
	target = "enemy",
	nameEn = "Bramble Prison",
	id = "bramble_prison",
	name = "가시 감옥",
	ownerKey = "실반",
	runtime = {
		animationSpeed = 0.09,
		immune = 4,
		duration = 3,
		cooldown = 7,
		kind = "BramblePrison",
		releaseFrame = 5,
		bossDuration = 1,
		dmgMul = 1.2,
		cageHp = 0.15,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true,
		activeAnim = "attack2",
		suppressAttackWhileActive = true,
		range = 70,
		minRank = 2,
		style = "antler_cage"
	}
}
M.definitions.elderwood_prison = {
	maxTargets = 2,
	owner = "숲의 심장",
	duration = 3.5,
	cooldown = 8,
	durationText = "감옥 최대 3.5초",
	category = "defense_disrupt_attack",
	description = "적 최대 2명에게 각각 {atk.png} 140% 피해를 주고 나무 감옥에 가둡니다.\n갇힌 적들은 공격으로 각자의 감옥부터 부숩니다.",
	activationType = "active",
	icon = "src/sprites/icons/skills/115ElderwoodPrison.png",
	target = "enemy",
	nameEn = "Elderwood Prison",
	id = "elderwood_prison",
	name = "고대림의 감옥",
	ownerKey = "숲의 심장",
	runtime = {
		animationSpeed = 0.09,
		duration = 3.5,
		cooldown = 8,
		immune = 4,
		kind = "BramblePrison",
		releaseFrame = 5,
		bossDuration = 1.5,
		dmgMul = 1.4,
		cageHp = 0.15,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true,
		activeAnim = "attack2",
		suppressAttackWhileActive = true,
		range = 100,
		minRank = 3,
		style = "elder_antler",
		maxTargets = 2,
		stomp = "wave",
		frameSpeeds = {
			0.08,
			0.08,
			0.12,
			0.15,
			0.11,
			0.09,
			0.09
		}
	}
}
M.definitions.dimensional_duel = {
	maxTargets = 1,
	owner = "페이즈",
	duration = 2.5,
	cooldown = 8,
	durationText = "결투 2.5초",
	category = "attack_isolate_buff",
	description = "적을 베어 {atk.png} 200% 피해를 주고, 시간 틈에서 2.5초간 단둘이 싸웁니다.\n그동안 자신의 {aspd.png}가 50% 증가합니다.",
	activationType = "active",
	icon = "src/sprites/icons/skills/116DimensionalDuel.png",
	target = "enemy_self",
	nameEn = "Dimensional Duel",
	id = "dimensional_duel",
	name = "차원 결투",
	ownerKey = "페이즈",
	runtime = {
		animationSpeed = 0.08,
		activeAnim = "attack2",
		duration = 2.5,
		aspdBonus = 0.5,
		kind = "DimensionalDuel",
		releaseFrame = 6,
		cooldown = 8,
		range = 70,
		minRank = 2,
		style = "prism_fault",
		dmgMul = 2,
		suppressAttackWhileActive = true,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.temporal_assault = {
	id = "temporal_assault",
	owner = "크로노워커",
	duration = 3,
	cooldown = 9,
	maxTargets = 1,
	category = "attack_isolate_support",
	durationText = "협공 3초",
	activationType = "active",
	description = "적을 베어 {atk.png} 240% 피해를 주고, 아군 1명과 시간 틈에서 3초간 협공합니다.\n그동안 자신의 {aspd.png}가 50% 증가합니다.",
	target = "enemy_self_ally",
	icon = "src/sprites/icons/skills/117TemporalAssault.png",
	nameEn = "Temporal Assault",
	maxAllies = 1,
	name = "시간 협공",
	ownerKey = "크로노워커",
	runtime = {
		animationSpeed = 0.08,
		kind = "DimensionalDuel",
		duration = 3,
		cooldown = 9,
		showBarInBattle = true,
		slashLife = 0.75,
		allyRange = 90,
		releaseFrame = 6,
		dmgMul = 2.4,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		charge = true,
		activeAnim = "attack2",
		suppressAttackWhileActive = true,
		aspdBonus = 0.5,
		range = 70,
		minRank = 3,
		style = "golden_dial"
	}
}
M.definitions.heavens_judgment = {
	maxTargets = 1,
	owner = "대천사",
	duration = 0,
	cooldown = 8,
	durationText = "없음",
	category = "attack_focus",
	description = "빛으로 적을 심판해 {atk.png} 400% 피해를 줍니다.\n같은 적을 연속으로 심판하면 피해가 550%, 이후 700%로 증가합니다.",
	activationType = "active",
	icon = "src/sprites/icons/skills/118HeavensJudgment.png",
	target = "enemy",
	nameEn = "Heaven's Judgment",
	id = "heavens_judgment",
	name = "천벌",
	ownerKey = "대천사",
	runtime = {
		animationSpeed = 0.13,
		activeAnim = "attack2",
		suppressAttackWhileActive = true,
		cooldown = 8,
		minRank = 2,
		style = "holy_descent",
		kind = "HeavensJudgment",
		range = 150,
		releaseFrame = 6,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true,
		dmgMul = {
			4,
			5.5,
			7
		}
	}
}
M.definitions.absolute_judgment = {
	maxTargets = 1,
	owner = "도미니온",
	duration = 0,
	cooldown = 9,
	durationText = "없음",
	category = "attack_focus",
	description = "빛으로 적을 심판해 {atk.png} 450% 피해를 줍니다.\n같은 적을 연속으로 심판하면 피해가 650%, 이후 850%로 증가합니다.",
	activationType = "active",
	icon = "src/sprites/icons/skills/119AbsoluteJudgment.png",
	target = "enemy",
	nameEn = "Absolute Judgment",
	id = "absolute_judgment",
	name = "절대 심판",
	ownerKey = "도미니온",
	runtime = {
		animationSpeed = 0.115,
		activeAnim = "attack2",
		suppressAttackWhileActive = true,
		cooldown = 9,
		minRank = 3,
		style = "absolute_descent",
		kind = "HeavensJudgment",
		range = 160,
		releaseFrame = 6,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true,
		dmgMul = {
			4.5,
			6.5,
			8.5
		}
	}
}
M.definitions.rupturing_descent = {
	maxTargets = 3,
	owner = "타락천사",
	duration = 0,
	cooldown = 8,
	durationText = "없음",
	category = "attack_aoe_echo",
	description = "내려찍어 적 최대 3명에게 각각 {atk.png} 180% 피해를 줍니다.\n맞은 적마다 충격파가 터져, 함께 맞은 주변 적에게 {atk.png} 60% 피해를 줍니다.",
	activationType = "active",
	icon = "src/sprites/icons/skills/120RupturingDescent.png",
	target = "enemy",
	nameEn = "Rupturing Descent",
	id = "rupturing_descent",
	name = "파열 강하",
	ownerKey = "타락천사",
	runtime = {
		dmgMul = 1.8,
		activeAnim = "attack2",
		suppressAttackWhileActive = true,
		cooldown = 8,
		kind = "RupturingDescent",
		style = "shadow_wings",
		maxTargets = 3,
		range = 110,
		minRank = 2,
		echoMax = 2,
		echoMul = 0.6,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.doom_resonance = {
	maxTargets = 4,
	owner = "파멸의 천사",
	duration = 0,
	cooldown = 9,
	durationText = "없음",
	category = "attack_aoe_echo",
	description = "내려찍어 적 최대 4명에게 각각 {atk.png} 200% 피해를 줍니다.\n맞은 적마다 충격파가 터져, 함께 맞은 주변 적에게 {atk.png} 60% 피해를 줍니다.",
	activationType = "active",
	icon = "src/sprites/icons/skills/121DoomResonance.png",
	target = "enemy",
	nameEn = "Doom Resonance",
	id = "doom_resonance",
	name = "종말의 공명",
	ownerKey = "파멸의 천사",
	runtime = {
		echoReach = 33,
		reach = 34,
		cooldown = 9,
		kind = "RupturingDescent",
		height = 64,
		dmgMul = 2,
		echoMax = 3,
		echoMul = 0.6,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true,
		activeAnim = "attack2",
		suppressAttackWhileActive = true,
		range = 120,
		minRank = 3,
		style = "doom_wings",
		maxTargets = 4,
		swordCell = {
			24,
			33
		}
	}
}
M.definitions.flame_call = {
	durationText = "소환수 사망까지",
	description = "불 정령 1마리를 소환합니다. 이미 있으면 정령이 불꽃을 터뜨려 주변 최대 2명에게 각각 {atk.png} 70% 피해를 입힙니다.",
	duration = 0,
	cooldown = 8,
	category = "summon_attack",
	activationType = "active",
	target = "summon_enemy",
	nameEn = "Flame Call",
	id = "flame_call",
	name = "화령 소환",
	ownerKey = "화령술사",
	owner = "화령술사",
	maxSummons = 1,
	maxTargets = 2,
	icon = "src/sprites/icons/skills/65FlameCall.png",
	effects = {
		burnDuration = 3,
		burnImmune = true,
		summonSpeed = 60,
		summonDistance = 50,
		summonASPD = 14,
		summonAtk = 12,
		summonHp = 100,
		burnTickMul = 0.3
	},
	runtime = {
		animationSpeed = 0.16,
		activeAnim = "attack2",
		suppressAttackWhileActive = true,
		cooldown = 8,
		minRank = 2,
		burstRange = 50,
		kind = "FlameCall",
		releaseFrame = 3,
		dmgMul = 0.7,
		maxTargets = 2,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.victory_signal = {
	maxTargets = "all",
	owner = "후사르",
	duration = 4,
	cooldown = 0,
	description = "적 처치 1회 또는 보스에게 기본 공격 6회 적중마다 깃발을 1칸 채웁니다. 4칸 완충 시 모든 아군에게 4초간 {aspd.png} +15% 효과를 부여합니다.",
	category = "support_buff",
	icon = "src/sprites/icons/skills/69VictorySignal.png",
	activationType = "passive",
	target = "all_allies",
	nameEn = "Victory Signal",
	id = "victory_signal",
	name = "승전 신호",
	ownerKey = "후사르",
	effects = {
		bossBasicHitsPerCharge = 6,
		chargeRequired = 4,
		aspdBonus = 0.15
	},
	runtime = {
		duration = 4,
		activeAnim = "skill",
		suppressAttackWhileActive = true,
		aspdBonus = 0.15,
		cooldown = 0,
		minRank = 2,
		kind = "VictorySignal",
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.wings_of_victory = {
	maxTargets = "all",
	owner = "윙드 후사르",
	duration = 4,
	cooldown = 0,
	description = "적 처치 1회 또는 보스에게 기본 공격 6회 적중마다 날개를 1칸 채웁니다. 4칸 완충 시 모든 아군에게 4초간 {aspd.png} +25%, {spd.png} +30% 효과를 부여합니다.",
	category = "support_buff",
	icon = "src/sprites/icons/skills/71WingsOfVictory.png",
	activationType = "passive",
	target = "all_allies",
	nameEn = "Wings of Victory",
	id = "wings_of_victory",
	name = "승리의 날개",
	ownerKey = "윙드 후사르",
	effects = {
		bossBasicHitsPerCharge = 6,
		chargeRequired = 4,
		moveBonus = 0.3,
		aspdBonus = 0.25
	},
	runtime = {
		duration = 4,
		activeAnim = "skill",
		suppressAttackWhileActive = true,
		aspdBonus = 0.25,
		cooldown = 0,
		moveBonus = 0.3,
		minRank = 3,
		kind = "VictorySignal",
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.call_of_the_plains = {
	maxTargets = 3,
	owner = "초원 기병",
	duration = 0,
	cooldown = 7,
	durationText = "야생마 통과까지",
	category = "attack_aoe_disrupt",
	description = "야생마 2마리가 전장을 가로질러 경로의 적 최대 3명에게 각각 {atk.png} 120% 피해를 입히고 밀어냅니다.",
	activationType = "active",
	icon = "src/sprites/icons/skills/68CallOfThePlains.png",
	target = "enemy",
	nameEn = "Call of the Plains",
	id = "call_of_the_plains",
	name = "초원의 부름",
	ownerKey = "초원 기병",
	effects = {
		oncePerTarget = true,
		knockbackDistance = 24,
		horseCount = 2,
		bossKnockbackImmune = true
	},
	runtime = {
		animationSpeed = 0.24,
		activeAnim = "skill",
		suppressAttackWhileActive = true,
		cooldown = 7,
		minRank = 2,
		kind = "CallOfThePlains",
		releaseFrame = 2,
		dmgMul = 1.2,
		maxTargets = 3,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.wild_stampede = {
	maxTargets = 4,
	owner = "켄타우로스",
	duration = 0,
	cooldown = 8,
	durationText = "야생마 통과까지",
	category = "attack_aoe_disrupt",
	description = "야생마 4마리가 전장을 질주하며 적 최대 4명에게 각각 {atk.png} 160% 피해를 입히고 밀어냅니다.",
	activationType = "active",
	icon = "src/sprites/icons/skills/70WildStampede.png",
	target = "enemy",
	nameEn = "Wild Stampede",
	id = "wild_stampede",
	name = "야생마 쇄도",
	ownerKey = "켄타우로스",
	effects = {
		knockbackOncePerTarget = true,
		bossKnockbackImmune = true,
		oncePerTarget = true,
		knockbackDistance = 24,
		horseCount = 4
	},
	runtime = {
		animationSpeed = 0.24,
		activeAnim = "skill",
		suppressAttackWhileActive = true,
		cooldown = 8,
		releaseFrame = 2,
		knockbackOncePerTarget = true,
		kind = "CallOfThePlains",
		alwaysShowBarInBattle = true,
		minRank = 3,
		dmgMul = 1.6,
		maxTargets = 4,
		hpBarLiftBars = 1,
		horseCount = 4,
		showBarInBattle = true
	}
}
M.definitions.triple_tide = {
	id = "triple_tide",
	owner = "운디네",
	maxTargets = 3,
	cooldown = 7,
	description = "파도를 일으켜 최대 3명에게 각각 {atk.png} 110% 피해를 입히고 밀어냅니다. 파도가 지나간 아군 최대 2명의 {hp.png}를 6% 회복하고 디버프를 제거합니다.",
	category = "attack_disrupt_heal_support",
	icon = "src/sprites/icons/skills/66TripleTide.png",
	activationType = "active",
	target = "enemy_ally",
	nameEn = "Triple Tide",
	maxAllies = 2,
	name = "삼중 해일",
	ownerKey = "운디네",
	effects = {
		excludeIncapacitation = true,
		cleanseCount = 1,
		healFracOfMaxHp = 0.06,
		bossKnockbackImmune = true,
		knockbackDistance = 24
	},
	runtime = {
		kind = "TripleTide",
		activeAnim = "attack2",
		suppressAttackWhileActive = true,
		cooldown = 7,
		minRank = 3,
		releaseFrame = 9,
		dmgMul = 1.1,
		maxTargets = 3,
		maxAllies = 2,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.cleansing_wave = {
	id = "cleansing_wave",
	owner = "수정술사",
	maxTargets = 2,
	cooldown = 6,
	description = "파도를 일으켜 최대 2명에게 각각 {atk.png} 110% 피해를 입히고 밀어냅니다. 파도가 지나간 아군 1명의 디버프를 제거합니다.",
	category = "attack_disrupt_support",
	icon = "src/sprites/icons/skills/64CleansingWave.png",
	activationType = "active",
	target = "enemy_ally",
	nameEn = "Cleansing Wave",
	maxAllies = 1,
	name = "정화의 파도",
	ownerKey = "수정술사",
	effects = {
		excludeIncapacitation = true,
		knockbackDistance = 24,
		cleanseCount = 1,
		bossKnockbackImmune = true
	},
	runtime = {
		kind = "CleansingWave",
		activeAnim = "attack3",
		suppressAttackWhileActive = true,
		cooldown = 6,
		minRank = 2,
		releaseFrame = 9,
		dmgMul = 1.1,
		maxTargets = 2,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.spear_cyclone = {
	maxTargets = 3,
	maxProjectiles = 2,
	duration = 1,
	cooldown = 6,
	owner = "글래디에이터",
	category = "attack_defense",
	description = "창을 빠르게 회전시켜 주변 최대 3명에게 {atk.png} 25% 피해를 5회 입히고, 기본 공격 투사체를 최대 2개 쳐냅니다.",
	activationType = "active",
	icon = "src/sprites/icons/skills/63SpearCyclone.png",
	target = "nearby_enemy_projectile",
	nameEn = "Spear Cyclone",
	id = "spear_cyclone",
	name = "투창 선풍",
	ownerKey = "글래디에이터",
	runtime = {
		kind = "SpearCyclone",
		activeAnim = "attack2",
		duration = 1,
		cooldown = 6,
		invulnerableWhilePrecast = false,
		suppressAttackWhileActive = true,
		range = 40,
		minRank = 3,
		dmgMul = 0.25,
		maxTargets = 3,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.crushing_counter = {
	maxTargets = 2,
	owner = "스파르타",
	duration = "shield_animation",
	cooldown = 6,
	description = "방패로 기본 공격 1회를 막고, 창을 내려쳐 전방에 충격파를 일으킵니다. 최대 2명에게 각각 {atk.png} 150% 피해를 입힙니다.",
	category = "defense_attack",
	icon = "src/sprites/icons/skills/62CrushingCounter.png",
	activationType = "active",
	target = "self_enemy",
	nameEn = "Crushing Counter",
	id = "crushing_counter",
	name = "파쇄 반격",
	ownerKey = "스파르타",
	runtime = {
		kind = "CrushingCounter",
		activeAnim = "attack2",
		suppressAttackWhileActive = true,
		cooldown = 6,
		invulnerableWhilePrecast = false,
		minRank = 3,
		releaseFrame = 6,
		dmgMul = 1.5,
		maxTargets = 2,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.collision_drive = {
	maxTargets = 2,
	owner = "투기 창병",
	duration = 0.5,
	cooldown = 5,
	description = "창으로 적을 밀어붙여 {atk.png} 130% 피해를 입힙니다. 다른 적과 충돌하면 두 적에게 각각 {atk.png} 60% 추가 피해를 입히고 0.5초간 기절시킵니다.",
	category = "attack_disrupt",
	icon = "src/sprites/icons/skills/61CollisionDrive.png",
	activationType = "active",
	target = "enemy",
	nameEn = "Collision Drive",
	id = "collision_drive",
	name = "충돌 돌진",
	ownerKey = "투기 창병",
	runtime = {
		kind = "CollisionDrive",
		stunDur = 0.5,
		duration = 0.5,
		cooldown = 5,
		activeAnim = "attack2",
		releaseFrame = 4,
		range = 35,
		minRank = 2,
		dmgMul = 1.3,
		maxTargets = 2,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.burst_thrust = {
	maxTargets = 2,
	owner = "고대 창병",
	duration = 0.5,
	cooldown = 5,
	description = "창끝에서 충격파를 터뜨려 전방 최대 2명에게 각각 {atk.png} 120% 피해를 입히고, 0.5초간 공중으로 띄웁니다.",
	category = "attack_disrupt",
	icon = "src/sprites/icons/skills/60BurstThrust.png",
	activationType = "active",
	target = "enemy",
	nameEn = "Burst Thrust",
	id = "burst_thrust",
	name = "파열 찌르기",
	ownerKey = "고대 창병",
	runtime = {
		kind = "BurstThrust",
		activeAnim = "attack2",
		duration = 0.5,
		cooldown = 5,
		minRank = 2,
		releaseFrame = 4,
		dmgMul = 1.2,
		maxTargets = 2,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.concussion_bomb = {
	maxTargets = 3,
	owner = "폭파대장",
	description = "대형 폭탄을 발사해 최대 3명에게 각각 {atk.png} 140% 피해를 입힙니다. 디버프 상태인 적은 0.5초간 기절합니다.",
	cooldown = 7,
	icon = "src/sprites/icons/skills/59ConcussionBomb.png",
	category = "attack_disrupt",
	activationType = "active",
	target = "enemy",
	nameEn = "Concussion Bomb",
	id = "concussion_bomb",
	name = "충격 폭탄",
	ownerKey = "폭파대장",
	runtime = {
		kind = "ConcussionBomb",
		activeAnim = "attack2",
		stunDur = 0.5,
		cooldown = 7,
		minRank = 3,
		releaseFrame = 4,
		dmgMul = 1.4,
		maxTargets = 3,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.timed_keg = {
	maxTargets = 3,
	owner = "척탄병",
	duration = 1.5,
	cooldown = 6,
	description = "체력이 가장 높은 적에게 폭약통을 던집니다. 1.5초 후 폭발해 대상과 주변 최대 2명에게 각각 {atk.png} 110% 피해를 입히고 넉백시킵니다.",
	category = "aoe_disrupt",
	icon = "src/sprites/icons/skills/57TimedKeg.png",
	activationType = "active",
	target = "enemy",
	nameEn = "Timed Keg",
	id = "timed_keg",
	name = "시한 폭약통",
	ownerKey = "척탄병",
	runtime = {
		kind = "TimedKeg",
		activeAnim = "attack2",
		duration = 1.5,
		cooldown = 6,
		minRank = 2,
		dmgMul = 1.1,
		maxTargets = 3,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.blade_wave = {
	description = "전방으로 {atk.png} 100%의 칼날 파동을 날려 적에게 피해를 입힙니다.",
	owner = "해적",
	icon = "src/sprites/icons/skills/03BladeWave.png",
	cooldown = 4,
	category = "attack",
	activationType = "active",
	target = "enemy",
	nameEn = "Blade Wave",
	id = "blade_wave",
	name = "칼날 파동",
	ownerKey = "해적",
	runtime = {
		minRank = 2,
		dmgMul = 1,
		kind = "BladeWave",
		cooldown = 4,
		maxTargets = 2,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.storm_blade = {
	description = "전방으로 {atk.png} 130%의 폭풍의 칼날을 날려 적에게 피해를 입힙니다.",
	owner = "해적왕",
	icon = "src/sprites/icons/skills/04StormBlade.png",
	cooldown = 4,
	category = "attack",
	activationType = "active",
	target = "enemy",
	nameEn = "Storm Blade",
	id = "storm_blade",
	name = "폭풍의 칼날",
	ownerKey = "해적왕",
	runtime = {
		minRank = 3,
		dmgMul = 1.3,
		kind = "StormBlade",
		cooldown = 4,
		maxTargets = 3,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.twin_bolt = {
	description = "2개의 화살을 발사해 최대 2명의 적에게 각각 {atk.png} 80% 피해를 입힙니다.",
	owner = "석궁수",
	icon = "src/sprites/icons/skills/05Multishot.png",
	cooldown = 4,
	category = "attack",
	activationType = "active",
	target = "enemy",
	nameEn = "Multishot",
	id = "twin_bolt",
	name = "멀티샷",
	ownerKey = "MiniArcherMan02",
	runtime = {
		minRank = 2,
		dmgMul = 0.8,
		kind = "TwinBolt",
		cooldown = 4,
		maxTargets = 2,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.triple_shot = {
	description = "3개의 화살을 발사해 최대 3명의 적에게 각각 {atk.png} 100% 피해를 입힙니다.",
	owner = "장궁병",
	icon = "src/sprites/icons/skills/06TripleShot.png",
	cooldown = 4,
	category = "attack",
	activationType = "active",
	target = "enemy",
	nameEn = "TripleShot",
	id = "triple_shot",
	name = "트리플샷",
	ownerKey = "MiniArcherMan03",
	runtime = {
		minRank = 3,
		dmgMul = 1,
		kind = "TripleShot",
		cooldown = 4,
		maxTargets = 3,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.shackle_arrow = {
	description = "화살을 발사해 {atk.png} 120% 피해를 입히고, 대상에게 {spd.png} -35%를 부여합니다.",
	owner = "엘프 궁수",
	duration = 3,
	cooldown = 4,
	icon = "src/sprites/icons/skills/27ShackleArrow.png",
	category = "attack_disrupt",
	activationType = "active",
	target = "enemy",
	nameEn = "Shackle Arrow",
	id = "shackle_arrow",
	name = "족쇄 화살",
	ownerKey = "엘프 궁수",
	runtime = {
		moveSlowFrac = 0.35,
		kind = "ShackleArrow",
		duration = 3,
		cooldown = 4,
		minRank = 2,
		dmgMul = 1.2,
		maxTargets = 1,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.piercing_bullet = {
	description = "관통탄을 발사해 최대 2명에게 각각 {atk.png} 120% 피해를 입힙니다.",
	owner = "레인저",
	icon = "src/sprites/icons/skills/28PiercingBullet.png",
	cooldown = 4,
	category = "attack",
	activationType = "active",
	target = "enemy",
	nameEn = "Piercing Bullet",
	id = "piercing_bullet",
	name = "관통탄",
	ownerKey = "레인저",
	runtime = {
		minRank = 2,
		dmgMul = 1.2,
		kind = "PiercingBullet",
		cooldown = 4,
		maxTargets = 2,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.gale_bow = {
	description = "빠르게 화살 3발을 쏘아 발마다 {atk.png} 85% 피해를 입히고, 맞은 적에게 {spd.png} -25%를 부여합니다.",
	owner = "하이 엘프",
	duration = 2,
	cooldown = 4,
	icon = "src/sprites/icons/skills/29GaleBow.png",
	category = "attack_disrupt",
	activationType = "active",
	target = "enemy",
	nameEn = "Gale Bow",
	id = "gale_bow",
	name = "질풍궁",
	ownerKey = "하이 엘프",
	runtime = {
		moveSlowFrac = 0.25,
		kind = "GaleBow",
		duration = 2,
		cooldown = 4,
		minRank = 3,
		dmgMul = 0.85,
		maxTargets = 3,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.deadly_bullet = {
	description = "가장 체력이 높은 적을 조준해 {atk.png} 200% 피해를 입히고, 대상에게 받는 피해 +15%를 부여합니다.",
	owner = "데드아이",
	duration = 3,
	cooldown = 5,
	icon = "src/sprites/icons/skills/30DeadlyBullet.png",
	category = "attack_debuff",
	activationType = "active",
	target = "enemy",
	nameEn = "Deadly Bullet",
	id = "deadly_bullet",
	name = "치명탄",
	ownerKey = "데드아이",
	runtime = {
		dmgMul = 2,
		kind = "DeadlyBullet",
		duration = 3,
		cooldown = 5,
		minRank = 3,
		damageTakenFrac = 0.15,
		maxTargets = 1,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.precision_shot = {
	description = "적의 약점을 노려 {atk.png} 180% 피해를 입힙니다.",
	owner = "순찰자",
	icon = "src/sprites/icons/skills/07PrecisionShot.png",
	cooldown = 4,
	category = "attack",
	activationType = "active",
	target = "enemy",
	nameEn = "Precision Shot",
	id = "precision_shot",
	name = "정밀 사격",
	ownerKey = "순찰자",
	runtime = {
		minRank = 2,
		dmgMul = 1.8,
		kind = "PrecisionShot",
		cooldown = 4,
		maxTargets = 1,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.down_strike = {
	description = "적을 강하게 내려쳐 {atk.png} 140% 피해를 입힙니다.",
	owner = "창위병",
	icon = "src/sprites/icons/skills/09DownStrike.png",
	cooldown = 4,
	category = "attack",
	activationType = "active",
	target = "enemy",
	nameEn = "Down Strike",
	id = "down_strike",
	name = "내려치기",
	ownerKey = "MiniSpearMan02",
	runtime = {
		minRank = 2,
		dmgMul = 1.4,
		kind = "DownStrike",
		cooldown = 4,
		maxTargets = 1,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.bleeding_strike = {
	description = "적을 베어 3초 동안 출혈을 일으켜 매초 {atk.png} 20% 피해를 입힙니다.",
	owner = "약탈자",
	duration = 3,
	cooldown = 4,
	icon = "src/sprites/icons/skills/11BleedingStrike.png",
	category = "attack_dot",
	activationType = "active",
	target = "enemy",
	nameEn = "Bleeding Strike",
	id = "bleeding_strike",
	name = "출혈 베기",
	ownerKey = "약탈자",
	runtime = {
		bleedTickInterval = 0.5,
		bleedDmgMulPerTick = 0.1,
		hitDmgMul = 0.5,
		cooldown = 4,
		showBarInBattle = true,
		minRank = 2,
		kind = "BleedingStrike",
		maxTargets = 1,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		bleedDur = 3
	}
}
M.definitions.blood_price = {
	description = "체력을 10% 소모하여 최대 2명의 적에게 {atk.png} 200% 피해를 입힙니다.",
	owner = "도끼 기병",
	icon = "src/sprites/icons/skills/13BloodPrice.png",
	cooldown = 4,
	category = "attack",
	activationType = "active",
	target = "enemy",
	nameEn = "Blood Price",
	id = "blood_price",
	name = "피의 대가",
	ownerKey = "도끼 기병",
	runtime = {
		kind = "BloodPrice",
		hpCostFrac = 0.1,
		cooldown = 4,
		minRank = 2,
		dmgMul = 2,
		maxTargets = 2,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.blood_rampage = {
	description = "체력을 15% 소모하여 전방의 최대 3명의 적에게 각각 {atk.png} 220% 피해를 입힙니다.",
	owner = "무법 기병",
	icon = "src/sprites/icons/skills/15BloodRampage.png",
	cooldown = 4,
	category = "attack",
	activationType = "active",
	target = "enemy",
	nameEn = "Blood Rampage",
	id = "blood_rampage",
	name = "피의 폭주",
	ownerKey = "무법 기병",
	runtime = {
		kind = "BloodPrice",
		hpCostFrac = 0.15,
		cooldown = 4,
		minRank = 2,
		dmgMul = 2.2,
		maxTargets = 3,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.impact_strike = {
	description = "적을 강하게 내려쳐 {atk.png} 170% 피해를 입히고, 대상에게 넉백을 가합니다.",
	owner = "근위병",
	icon = "src/sprites/icons/skills/10ImpactStrike.png",
	cooldown = 4,
	category = "attack",
	activationType = "active",
	target = "enemy",
	nameEn = "Impact Strike",
	id = "impact_strike",
	name = "충격 타격",
	ownerKey = "MiniSpearMan03",
	runtime = {
		minRank = 3,
		dmgMul = 1.7,
		kind = "ImpactStrike",
		cooldown = 4,
		maxTargets = 1,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.savage_slash = {
	description = "적을 베어 {atk.png} 130% 피해를 입히고, 더 강한 출혈을 일으켜 매초 {atk.png} 30% 피해를 입힙니다. 이미 출혈 상태인 적에게는 {atk.png} 170% 피해를 입힙니다.",
	owner = "무법자",
	duration = 3,
	cooldown = 4,
	icon = "src/sprites/icons/skills/12SavageSlash.png",
	category = "attack_dot",
	activationType = "active",
	target = "enemy",
	nameEn = "Savage Slash",
	id = "savage_slash",
	name = "잔혹 베기",
	ownerKey = "무법자",
	runtime = {
		bleedTickInterval = 0.5,
		bleedDmgMulPerTick = 0.15,
		hitDmgMul = 1.3,
		cooldown = 4,
		hitDmgMulBleeding = 1.7,
		showBarInBattle = true,
		minRank = 3,
		kind = "SavageSlash",
		maxTargets = 1,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		bleedDur = 3
	}
}
M.definitions.ground_slam = {
	description = "지면을 강타해 전방에 충격파를 날려, 최대 2명의 적에게 각각 {atk.png} 60% 피해를 2회 입힙니다.",
	owner = "돌격병",
	duration = 0,
	cooldown = 4,
	icon = "src/sprites/icons/skills/13GroundSlam.png",
	category = "attack",
	activationType = "active",
	target = "enemy",
	nameEn = "Ground Slam",
	id = "ground_slam",
	name = "지면 강타",
	ownerKey = "돌격병",
	runtime = {
		minRank = 2,
		dmgMul = 0.6,
		kind = "GroundSlam",
		cooldown = 4,
		maxTargets = 2,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.crushing_slam = {
	description = "지면을 강타해 전방에 충격파를 날려, 최대 2명의 적에게 각각 {atk.png} 70% 피해를 2회 입히고, 충격파에 맞은 적은 0.5초간 기절합니다.",
	owner = "중기병",
	duration = 0,
	cooldown = 4,
	icon = "src/sprites/icons/skills/14CrushingSlam.png",
	category = "attack",
	activationType = "active",
	target = "enemy",
	nameEn = "Crushing Slam",
	id = "crushing_slam",
	name = "강습 강타",
	ownerKey = "중기병",
	runtime = {
		kind = "CrushingSlam",
		stunDur = 0.5,
		cooldown = 4,
		minRank = 2,
		dmgMul = 0.7,
		maxTargets = 2,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.headshot = {
	description = "적의 약점을 조준해 {atk.png} 200% 피해를 입히고, {hp.png} 50% 이하인 적에게 추가 피해를 입힙니다.",
	owner = "명사수",
	icon = "src/sprites/icons/skills/08Headshot.png",
	cooldown = 4,
	category = "attack",
	activationType = "active",
	target = "enemy",
	nameEn = "Headshot",
	id = "headshot",
	name = "헤드샷",
	ownerKey = "명사수",
	runtime = {
		showBarInBattle = true,
		dmgMul = 2,
		cooldown = 4,
		minRank = 2,
		kind = "Headshot",
		maxTargets = 1,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		bonusDmgMul = 0.5
	}
}
M.definitions.arcane_orb = {
	description = "마력 구체를 발사하여 주변 적들에게 {atk.png} 110% 광역 피해를 입힙니다.",
	owner = "주술사",
	duration = 0,
	cooldown = 4,
	icon = "src/sprites/icons/skills/15ArcaneOrb.png",
	category = "attack",
	activationType = "active",
	target = "enemy",
	nameEn = "Arcane Orb",
	id = "arcane_orb",
	name = "마력 구체",
	ownerKey = "주술사",
	runtime = {
		minRank = 2,
		dmgMul = 1.1,
		kind = "ArcaneOrb",
		cooldown = 4,
		maxTargets = 3,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.binding_bolt = {
	description = "마탄을 발사해 {atk.png} 125% 피해를 입히고, 1초 동안 구속 시킵니다.",
	owner = "엘프 법사",
	duration = 1,
	cooldown = 4,
	icon = "src/sprites/icons/skills/39BindingBolt.png",
	category = "attack_bind",
	activationType = "active",
	target = "enemy",
	nameEn = "Binding Bolt",
	id = "binding_bolt",
	name = "구속 마탄",
	ownerKey = "엘프법사",
	runtime = {
		kind = "BindingBolt",
		duration = 1,
		bindDur = 1,
		cooldown = 4,
		minRank = 2,
		dmgMul = 1.25,
		maxTargets = 1,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.savage_tusk = {
	description = "멧돼지 1마리를 부릅니다. 멧돼지는 죽기 전까지 함께 싸우며, 이미 멧돼지가 있으면 체력을 회복시킵니다.",
	owner = "야생 법사",
	duration = 0,
	cooldown = 8,
	icon = "src/sprites/icons/skills/40SavageTusk.png",
	category = "summon",
	activationType = "active",
	target = "summon",
	nameEn = "Savage Tusk",
	id = "savage_tusk",
	name = "거친 엄니",
	ownerKey = "야생법사",
	runtime = {
		cooldown = 8,
		activeAnim = "attack",
		healAmount = 35,
		healFrac = 1,
		summonAtkFrac = 0.8,
		summonHpFrac = 0.75,
		summonFrame = 8,
		summonSkin = "Boar",
		minRank = 2,
		summonSym = "멧돼지 (Boar.png)",
		kind = "SavageTusk",
		duration = 1.05,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.mountain_roar = {
	description = "곰 1마리를 부릅니다. 곰은 등장 시 주변 적의 공격을 끌어당기며, 이미 곰이 있으면 체력을 회복시킵니다.",
	owner = "원시 법사",
	duration = 0,
	cooldown = 10,
	icon = "src/sprites/icons/skills/42MountainRoar.png",
	category = "summon_disrupt",
	activationType = "active",
	target = "summon",
	nameEn = "Mountain Roar",
	id = "mountain_roar",
	name = "산짐승의 포효",
	ownerKey = "원시법사",
	runtime = {
		tauntRadius = 150,
		activeAnim = "attack",
		healAmount = 50,
		cooldown = 10,
		summonAtkFrac = 0.9,
		summonHpFrac = 1.1,
		summonFrame = 8,
		summonSkin = "Bear",
		minRank = 3,
		summonSym = "곰 (Bear)",
		kind = "MountainRoar",
		duration = 1.05,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.binding_circle = {
	description = "결계를 펼쳐 최대 3명에게 각각 {atk.png} 90% 피해를 입히고, 1초 동안 구속 시킵니다.",
	owner = "엘프 현자",
	duration = 1.2,
	cooldown = 5,
	icon = "src/sprites/icons/skills/41BindingCircle.png",
	category = "attack_bind",
	activationType = "active",
	target = "enemy",
	nameEn = "Binding Circle",
	id = "binding_circle",
	name = "구속 결계",
	ownerKey = "엘프 현자",
	runtime = {
		kind = "BindingCircle",
		duration = 1.2,
		bindDur = 1,
		cooldown = 5,
		minRank = 3,
		dmgMul = 0.9,
		maxTargets = 3,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.arcane_core = {
	description = "2초 동안 주변 적에게 지속적으로 {atk.png} 40% 피해를 입히는 마력핵을 생성합니다.",
	owner = "대주술사",
	duration = 2,
	cooldown = 4,
	category = "attack",
	activationType = "active",
	target = "enemy",
	nameEn = "Arcane Core",
	id = "arcane_core",
	name = "마력핵",
	icon = "src/sprites/icons/skills/16ArcaneCore.png",
	effects = {},
	runtime = {
		kind = "ArcaneCore",
		duration = 2,
		cooldown = 4,
		minRank = 2,
		dmgMul = 0.4,
		maxTargets = 3,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.healing_sanctuary = {
	description = "치유 성역을 생성해, 3초 동안 범위 내 {hp.png} 가장 낮은 아군 3명의 {hp.png} 7%씩 회복시킵니다.",
	owner = "대사제",
	duration = 3,
	cooldown = 4,
	icon = "src/sprites/icons/skills/18HealingSanctuary.png",
	category = "heal",
	activationType = "active",
	target = "ally",
	nameEn = "Healing Sanctuary",
	id = "healing_sanctuary",
	name = "치유 성역",
	ownerKey = "대사제",
	runtime = {
		healFrac = 0.07,
		cooldown = 4,
		duration = 3,
		interval = 0.5,
		range = 120,
		minRank = 2,
		kind = "HealingSanctuary",
		maxTargets = 3,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.battle_cry = {
	description = "함성을 질러 3초 동안 자신의 {atk.png} +20%를 얻고, 주변 적 최대 3명에게 {atk.png} -15%를 부여합니다.",
	owner = "바이킹",
	duration = 3,
	cooldown = 5,
	icon = "src/sprites/icons/skills/32BattleCry.png",
	category = "buff_debuff",
	activationType = "active",
	target = "self_nearby_enemy",
	nameEn = "Battle Cry",
	id = "battle_cry",
	name = "전투 함성",
	ownerKey = "바이킹",
	runtime = {
		activeAnim = "attack3",
		duration = 3,
		cooldown = 5,
		atkDebuffFrac = 0.15,
		atkBuffFrac = 0.2,
		range = 140,
		minRank = 2,
		kind = "BattleCry",
		maxTargets = 3,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.berserk_axe = {
	description = "도끼를 던져 {atk.png} 160% 피해를 입히고, 3초 동안 자신의 {atk.png} +25%를 얻습니다.",
	owner = "바바리안",
	duration = 3,
	cooldown = 5,
	icon = "src/sprites/icons/skills/34BerserkAxe.png",
	category = "attack_buff",
	activationType = "active",
	target = "enemy",
	nameEn = "Berserk Axe",
	id = "berserk_axe",
	name = "광전 도끼",
	ownerKey = "바바리안",
	runtime = {
		kind = "BerserkAxe",
		activeAnim = "attack2",
		duration = 3,
		cooldown = 5,
		atkBuffFrac = 0.25,
		range = 180,
		minRank = 3,
		dmgMul = 1.6,
		maxTargets = 1,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.blood_surge = {
	description = "와인을 마셔 혈기를 끌어올린 뒤, 2초 동안 가장 가까운 적을 집중 공격하며 {atk.png} 80% 피해를 3회 빠르게 입힙니다.",
	owner = "황제",
	duration = 2,
	cooldown = 4,
	icon = "src/sprites/icons/skills/19BloodSurge.png",
	category = "attack",
	activationType = "active",
	target = "enemy",
	nameEn = "Blood Surge",
	id = "blood_surge",
	name = "혈기 충전",
	ownerKey = "황제",
	runtime = {
		cooldown = 4,
		activeAnim = "attack",
		duration = 2,
		hitInterval = 0.42,
		hitCount = 3,
		range = 35,
		requireNearbyEnemy = true,
		preDuration = 0.6,
		minRank = 2,
		preAnim = "drink",
		dmgMul = 0.8,
		maxTargets = 1,
		kind = "BloodSurge",
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.emperors_roar = {
	description = "포효하며 힘을 끌어올린 뒤, 적에게 {atk.png} 300% 피해를 입힙니다.",
	owner = "검황",
	icon = "src/sprites/icons/skills/20EmperorsRoar.png",
	cooldown = 5,
	category = "attack",
	activationType = "active",
	target = "enemy",
	nameEn = "Emperor's Roar",
	id = "emperors_roar",
	name = "패왕의 포효",
	ownerKey = "검황",
	runtime = {
		range = 35,
		activeAnim = "attack",
		preAnim = "attack2",
		cooldown = 5,
		dmgMul = 3,
		requireNearbyEnemy = true,
		preDuration = 1.2,
		minRank = 3,
		kind = "EmperorsRoar",
		maxTargets = 1,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.piercing_thrust = {
	description = "전방을 찔러 최대 2명의 적에게 {atk.png} 120% 관통 피해를 입힙니다.",
	owner = "베테랑",
	icon = "src/sprites/icons/skills/21PiercingThrust.png",
	cooldown = 4,
	category = "attack",
	activationType = "active",
	target = "enemy",
	nameEn = "Piercing Thrust",
	id = "piercing_thrust",
	name = "관통 찌르기",
	ownerKey = "베테랑",
	runtime = {
		minRank = 2,
		dmgMul = 1.2,
		kind = "PiercingThrust",
		cooldown = 4,
		maxTargets = 2,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.earth_crush = {
	description = "지면을 강타해 최대 2명의 적에게 각각 {atk.png} 160% 피해를 입힙니다.",
	owner = "장군",
	duration = 0,
	cooldown = 4,
	icon = "src/sprites/icons/skills/22EarthCrush.png",
	category = "attack",
	activationType = "active",
	target = "enemy",
	nameEn = "Earth Crush",
	id = "earth_crush",
	name = "대지 격파",
	ownerKey = "장군",
	runtime = {
		minRank = 2,
		dmgMul = 1.6,
		kind = "EarthCrush",
		cooldown = 4,
		maxTargets = 2,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.guard_thrust = {
	description = "적을 찔러 {atk.png} 120% 피해를 입히고, 대상에게 {aspd.png} -15%를 부여합니다.",
	owner = "엘프병사",
	duration = 2,
	cooldown = 4,
	icon = "src/sprites/icons/skills/23GuardThrust.png",
	category = "attack_debuff",
	activationType = "active",
	target = "enemy",
	nameEn = "Guard Thrust",
	id = "guard_thrust",
	name = "견제 찌르기",
	ownerKey = "엘프병사",
	runtime = {
		cooldown = 4,
		kind = "GuardThrust",
		duration = 2,
		aspdSlowFrac = 0.15,
		minRank = 2,
		dmgMul = 1.2,
		maxTargets = 1,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.heavy_kick = {
	description = "적을 걷어차 {atk.png} 100% 피해를 입히고, 대상에게 {spd.png} -30%를 부여합니다.",
	owner = "사수 병사",
	duration = 4,
	cooldown = 4,
	icon = "src/sprites/icons/skills/24HeavyKick.png",
	category = "attack_disrupt",
	activationType = "active",
	target = "enemy",
	nameEn = "Heavy Kick",
	id = "heavy_kick",
	name = "묵직한 발차기",
	ownerKey = "사수 병사",
	runtime = {
		moveSlowFrac = 0.3,
		kind = "HeavyKick",
		duration = 4,
		cooldown = 4,
		minRank = 2,
		dmgMul = 1,
		maxTargets = 1,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.beast_kick = {
	description = "적 2명을 걷어차 각각 {atk.png} 110% 피해를 입히고, 상대에게 {spd.png} -40%를 부여합니다.",
	owner = "바그",
	duration = 3,
	cooldown = 4,
	icon = "src/sprites/icons/skills/26BeastKick.png",
	category = "attack_disrupt",
	activationType = "active",
	target = "enemy",
	nameEn = "Beast Kick",
	id = "beast_kick",
	name = "야수 발차기",
	ownerKey = "바그",
	runtime = {
		moveSlowFrac = 0.4,
		kind = "BeastKick",
		duration = 3,
		cooldown = 4,
		minRank = 3,
		dmgMul = 1.1,
		maxTargets = 2,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.guardblade = {
	description = "마법검으로 최대 2명에게 {atk.png} 100% 피해를 입히고, 2초 동안 받는 피해 -20%.",
	owner = "엘프기사",
	duration = 2,
	cooldown = 4,
	icon = "src/sprites/icons/skills/25Guardblade.png",
	category = "attack_defense",
	activationType = "active",
	target = "enemy",
	nameEn = "Guardblade",
	id = "guardblade",
	name = "수호검",
	ownerKey = "엘프기사",
	runtime = {
		kind = "Guardblade",
		alwaysShowBarInBattle = true,
		duration = 2,
		cooldown = 4,
		minRank = 3,
		dmgMul = 1,
		maxTargets = 2,
		hpBarLiftBars = 1,
		damageReduction = 0.2,
		showBarInBattle = true
	}
}
M.definitions.assault_guard = {
	description = "적을 공격해 {atk.png} 130% 피해를 입히고, 2초 동안 받는 피해 -20%.",
	owner = "엘프 기병",
	duration = 2,
	cooldown = 4,
	icon = "src/sprites/icons/skills/35AssaultGuard.png",
	category = "attack_defense",
	activationType = "active",
	target = "enemy",
	nameEn = "Assault Guard",
	id = "assault_guard",
	name = "강습 방어",
	ownerKey = "엘프 기병",
	runtime = {
		kind = "AssaultGuard",
		alwaysShowBarInBattle = true,
		duration = 2,
		cooldown = 4,
		minRank = 2,
		dmgMul = 1.3,
		maxTargets = 1,
		hpBarLiftBars = 1,
		damageReduction = 0.2,
		showBarInBattle = true
	}
}
M.definitions.assault_barrier = {
	description = "날개짓으로 최대 2명에게 각각 {atk.png} 100% 피해를 입히고, 자신과 체력이 가장 낮은 주변 아군 1명이 받는 피해 -20%.",
	owner = "하이 엘프 기병",
	duration = 2.5,
	cooldown = 5,
	icon = "src/sprites/icons/skills/37AssaultBarrier.png",
	category = "attack_defense",
	activationType = "active",
	target = "enemy_ally_self",
	nameEn = "Assault Barrier",
	id = "assault_barrier",
	name = "강습 방벽",
	ownerKey = "하이 엘프 기병",
	runtime = {
		kind = "AssaultBarrier",
		activeAnim = "fly",
		duration = 2.5,
		cooldown = 5,
		allyRange = 120,
		alwaysShowBarInBattle = true,
		range = 160,
		minRank = 2,
		dmgMul = 1,
		maxTargets = 2,
		hpBarLiftBars = 1,
		damageReduction = 0.2,
		showBarInBattle = true
	}
}
M.definitions.life_sap = {
	description = "적을 후려쳐 {atk.png} 115% 피해를 입히고, 자신의 최대 체력 8%를 회복합니다.",
	owner = "엔트",
	duration = 0,
	cooldown = 5,
	icon = "src/sprites/icons/skills/43LifeSap.png",
	category = "attack_heal",
	activationType = "active",
	target = "enemy_self",
	nameEn = "Life Sap",
	id = "life_sap",
	name = "생명의 수액",
	ownerKey = "엔트",
	runtime = {
		kind = "LifeSap",
		duration = 0.5,
		healFracOfMaxHp = 0.08,
		cooldown = 5,
		minRank = 2,
		dmgMul = 1.15,
		maxTargets = 1,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.root_drain = {
	description = "뿌리로 주변 최대 3명에게 각각 {atk.png} 80% 피해를 입히고, 피해를 입힌 적 1명당 자신의 최대 체력 4%를 회복합니다.",
	owner = "엔트로드",
	duration = 0,
	cooldown = 5,
	icon = "src/sprites/icons/skills/45RootDrain.png",
	category = "attack_heal",
	activationType = "active",
	target = "nearby_enemy_self",
	nameEn = "Root Drain",
	id = "root_drain",
	name = "뿌리 흡수",
	ownerKey = "엔트로드",
	runtime = {
		healFracOfMaxHp = 0.04,
		activeAnim = "attack2",
		duration = 0.64,
		cooldown = 5,
		kind = "RootDrain",
		minRank = 3,
		radius = 110,
		dmgMul = 0.8,
		maxTargets = 3,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.volt_saw = {
	description = "전류가 흐르는 톱으로 적을 베어 {atk.png} 150% 피해를 입히고, 주변 최대 2명에게 각각 {atk.png} 80% 피해를 입힙니다.",
	owner = "빅터",
	duration = 0,
	cooldown = 4,
	icon = "src/sprites/icons/skills/44VoltSaw.png",
	category = "attack_aoe",
	activationType = "active",
	target = "enemy",
	nameEn = "Volt Saw",
	id = "volt_saw",
	name = "전류 톱날",
	ownerKey = "빅터",
	runtime = {
		dmgMul = 1.5,
		kind = "VoltSaw",
		duration = 0.4,
		cooldown = 4,
		minRank = 2,
		splashDmgMul = 0.8,
		maxTargets = 3,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.overload_discharge = {
	description = "전류를 폭주시켜 최대 4명에게 각각 {atk.png} 90% 피해를 입힙니다. 이 피해로 적을 처치하면 가까운 적 최대 2명에게 각각 {atk.png} 45% 피해가 전이됩니다.",
	owner = "프랑켄슈타인",
	duration = 0,
	cooldown = 5,
	icon = "src/sprites/icons/skills/46OverloadDischarge.png",
	category = "attack_chain",
	activationType = "active",
	target = "enemy",
	nameEn = "Overload Discharge",
	id = "overload_discharge",
	name = "폭주 방전",
	ownerKey = "프랑켄슈타인",
	runtime = {
		dmgMul = 0.9,
		kind = "OverloadDischarge",
		duration = 0.4,
		cooldown = 5,
		minRank = 3,
		transferTargets = 2,
		transferDmgMul = 0.45,
		maxTargets = 4,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.assault_strike = {
	description = "적을 강하게 공격해 {atk.png} 160% 피해를 입히고, 짧게 기절시킵니다.",
	owner = "야만 기병",
	duration = 0.5,
	cooldown = 4,
	icon = "src/sprites/icons/skills/36AssaultStrike.png",
	category = "attack_disrupt",
	activationType = "active",
	target = "enemy",
	nameEn = "Assault Strike",
	id = "assault_strike",
	name = "강습 타격",
	ownerKey = "야만 기병",
	runtime = {
		kind = "AssaultStrike",
		stunDur = 0.5,
		duration = 0.5,
		cooldown = 4,
		minRank = 2,
		dmgMul = 1.6,
		maxTargets = 1,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.frenzied_assault = {
	description = "적을 강하게 공격해 {atk.png} 180% 피해를 입히고, 짧게 기절시킨 뒤 2초 동안 자신의 {aspd.png} +20%를 얻습니다.",
	owner = "광폭 기병",
	duration = 2,
	cooldown = 5,
	icon = "src/sprites/icons/skills/38FrenziedAssault.png",
	category = "attack_disrupt_buff",
	activationType = "active",
	target = "enemy",
	nameEn = "Frenzied Assault",
	id = "frenzied_assault",
	name = "광폭 강습",
	ownerKey = "광폭 기병",
	runtime = {
		cooldown = 5,
		stunDur = 0.5,
		duration = 2,
		aspdBonus = 0.2,
		kind = "FrenziedAssault",
		minRank = 3,
		dmgMul = 1.8,
		maxTargets = 1,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.healing_field = {
	description = "치유의 장을 생성해, 3초 동안 범위 내 {hp.png} 가장 낮은 아군 2명의 {hp.png} 5%씩 회복시킵니다.",
	owner = "치유술사",
	duration = 3,
	cooldown = 4,
	icon = "src/sprites/icons/skills/17HealingField.png",
	category = "heal",
	activationType = "active",
	target = "ally",
	nameEn = "Healing Field",
	id = "healing_field",
	name = "치유의 장",
	ownerKey = "치유술사",
	runtime = {
		healFrac = 0.05,
		cooldown = 4,
		duration = 3,
		interval = 0.5,
		range = 120,
		minRank = 2,
		kind = "HealingField",
		maxTargets = 2,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.guardian_challenge = {
	description = "3초간 주변 최대 3명이 자신을 공격하게 하고, 받는 피해 -30%.",
	owner = "엘프 보병",
	duration = 3,
	cooldown = 5,
	icon = "src/sprites/icons/skills/31GuardianChallenge.png",
	category = "taunt_defense",
	activationType = "active",
	target = "nearby_enemy_self",
	nameEn = "Guardian Challenge",
	id = "guardian_challenge",
	name = "수호 도발",
	ownerKey = "엘프 보병",
	runtime = {
		alwaysShowBarInBattle = true,
		duration = 3,
		cooldown = 5,
		range = 140,
		minRank = 2,
		kind = "GuardianChallenge",
		maxTargets = 3,
		hpBarLiftBars = 1,
		damageReduction = 0.3,
		showBarInBattle = true
	}
}
M.definitions.ironwall_challenge = {
	description = "3초간 주변 최대 4명이 자신을 공격하게 하고, 방패를 들어 1.5초 동안 모든 피해를 막습니다.",
	owner = "하이 엘프 보병",
	duration = 3,
	cooldown = 5,
	icon = "src/sprites/icons/skills/33IronwallChallenge.png",
	category = "defense_taunt",
	activationType = "active",
	target = "self_nearby_enemy",
	nameEn = "Ironwall Challenge",
	id = "ironwall_challenge",
	name = "철벽 도발",
	ownerKey = "하이 엘프 보병",
	runtime = {
		blockDuration = 1.5,
		activeAnim = "shield",
		duration = 3,
		cooldown = 5,
		range = 160,
		minRank = 3,
		kind = "IronwallChallenge",
		maxTargets = 4,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.two_faced_card = {
	maxTargets = 1,
	owner = "광대",
	duration = 0,
	cooldown = 6,
	description = "무작위 카드를 사용합니다. [장난] 적의 다음 기본 공격을 다른 적에게. [응원] 아군 1명 즉시 기본 공격.",
	category = "trick_disrupt_support",
	icon = "src/sprites/icons/skills/47TwoFacedCard.png",
	activationType = "active",
	target = "enemy_ally",
	nameEn = "Two Faced Card",
	id = "two_faced_card",
	name = "양면 카드",
	ownerKey = "Jester",
	runtime = {
		animationSpeed = 0.12,
		activeAnim = "attack2",
		minRank = 1,
		cooldown = 6,
		releaseFrame = 3,
		kind = "TwoFacedCard",
		maxTargets = 1,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.charm = {
	maxTargets = 1,
	owner = "트릭스터",
	duration = 3,
	cooldown = 7,
	description = "보스를 제외한 가장 가까운 적 1명을 3초간 아군으로 만듭니다.",
	category = "disrupt_trick",
	icon = "src/sprites/icons/skills/48Charm.png",
	activationType = "active",
	target = "enemy",
	nameEn = "Charm",
	id = "charm",
	name = "현혹",
	ownerKey = "Trickster",
	runtime = {
		animationSpeed = 0.1,
		activeAnim = "attack2",
		duration = 3,
		cooldown = 7,
		minRank = 2,
		releaseFrame = 3,
		kind = "Charm",
		maxTargets = 1,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.mass_charm = {
	maxTargets = 2,
	owner = "환술사",
	duration = 3,
	cooldown = 10,
	description = "보스를 제외한 가장 가까운 적 최대 2명을 3초간 아군으로 만듭니다.",
	category = "disrupt_trick",
	icon = "src/sprites/icons/skills/50MassCharm.png",
	activationType = "active",
	target = "enemy",
	nameEn = "Mass Charm",
	id = "mass_charm",
	name = "집단 현혹",
	ownerKey = "Illusionist",
	runtime = {
		animationSpeed = 0.1,
		activeAnim = "attack2",
		duration = 3,
		cooldown = 10,
		minRank = 3,
		releaseFrame = 6,
		kind = "MassCharm",
		maxTargets = 2,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.ferret_courier = {
	maxTargets = 1,
	owner = "페럿 조련사",
	duration = 0,
	cooldown = 7,
	description = "페럿이 아군 1명에게 카드를 배달해 남은 스킬 쿨타임을 2초 줄입니다.",
	category = "support",
	icon = "src/sprites/icons/skills/49FerretCourier.png",
	activationType = "active",
	target = "ally",
	nameEn = "Ferret Courier",
	id = "ferret_courier",
	name = "페럿 배달부",
	ownerKey = "FerretTamer",
	runtime = {
		animationSpeed = 0.12,
		activeAnim = "attack2",
		duration = 0,
		cooldown = 7,
		ringmasterAnimationSpeed = 0.16,
		releaseFrame = 3,
		ringmasterEmergenceFrame = 7,
		minRank = 2,
		cooldownReduction = 2,
		kind = "FerretCourier",
		maxTargets = 1,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.definitions.ferret_express = {
	maxTargets = 2,
	owner = "서커스 단장",
	duration = 0,
	cooldown = 8,
	description = "페럿이 아군 최대 2명에게 카드를 배달해 남은 스킬 쿨타임을 2초 줄입니다.",
	category = "support",
	icon = "src/sprites/icons/skills/51FerretExpress.png",
	activationType = "active",
	target = "ally",
	nameEn = "Ferret Express",
	id = "ferret_express",
	name = "페럿 특급배달",
	ownerKey = "Ringmaster",
	runtime = {
		animationSpeed = 0.12,
		activeAnim = "attack2",
		duration = 0,
		cooldown = 8,
		ringmasterAnimationSpeed = 0.16,
		releaseFrame = 3,
		ringmasterEmergenceFrame = 7,
		minRank = 3,
		cooldownReduction = 2,
		kind = "FerretCourier",
		maxTargets = 2,
		hpBarLiftBars = 1,
		alwaysShowBarInBattle = true,
		showBarInBattle = true
	}
}
M.byOwner = {
	샐러맨더 = {
		"flame_descent"
	},
	Salamander = {
		"flame_descent"
	},
	["샐러맨더 (Salamander)"] = {
		"flame_descent"
	},
	화령술사 = {
		"flame_call"
	},
	Flamecaller = {
		"flame_call"
	},
	["화령술사 (Flamecaller)"] = {
		"flame_call"
	},
	운디네 = {
		"triple_tide"
	},
	Undine = {
		"triple_tide"
	},
	["운디네 (Undine)"] = {
		"triple_tide"
	},
	["초원 기병"] = {
		"call_of_the_plains"
	},
	후사르 = {
		"victory_signal"
	},
	Hussar = {
		"victory_signal"
	},
	["후사르 (Hussar)"] = {
		"victory_signal"
	},
	["윙드 후사르"] = {
		"wings_of_victory"
	},
	["Winged Hussar"] = {
		"wings_of_victory"
	},
	["윙드 후사르 (Winged Hussar)"] = {
		"wings_of_victory"
	},
	["Steppe Cavalry"] = {
		"call_of_the_plains"
	},
	["초원 기병 (Steppe Cavalry)"] = {
		"call_of_the_plains"
	},
	켄타우로스 = {
		"wild_stampede"
	},
	Centaur = {
		"wild_stampede"
	},
	["켄타우로스 (Centaur)"] = {
		"wild_stampede"
	},
	켄타로우스 = {
		"wild_stampede"
	},
	["켄타로우스 (Centaur)"] = {
		"wild_stampede"
	},
	수정술사 = {
		"cleansing_wave"
	},
	["Crystal Mage"] = {
		"cleansing_wave"
	},
	["수정술사 (Crystal Mage)"] = {
		"cleansing_wave"
	},
	Joker = {
		"two_faced_card"
	},
	J = {
		"two_faced_card"
	},
	Jester = {
		"two_faced_card"
	},
	광대 = {
		"two_faced_card"
	},
	Trickster = {
		"charm"
	},
	트릭스터 = {
		"charm"
	},
	["트릭스터 (Trickster)"] = {
		"charm"
	},
	Illusionist = {
		"mass_charm"
	},
	환술사 = {
		"mass_charm"
	},
	["환술사 (Illusionist)"] = {
		"mass_charm"
	},
	FerretTamer = {
		"ferret_courier"
	},
	["Ferret Tamer"] = {
		"ferret_courier"
	},
	["페럿 조련사"] = {
		"ferret_courier"
	},
	["페럿 조련사 (Ferret Tamer)"] = {
		"ferret_courier"
	},
	Ringmaster = {
		"ferret_express"
	},
	["서커스 단장"] = {
		"ferret_express"
	},
	["서커스 단장 (Ringmaster)"] = {
		"ferret_express"
	},
	병사 = {
		"guard_stance"
	},
	MiniSwordMan02 = {
		"guard_stance"
	},
	기사 = {
		"counter_stance"
	},
	MiniSwordMan03 = {
		"counter_stance"
	},
	해적 = {
		"blade_wave"
	},
	해적왕 = {
		"storm_blade"
	},
	석궁수 = {
		"twin_bolt"
	},
	MiniArcherMan02 = {
		"twin_bolt"
	},
	장궁병 = {
		"triple_shot"
	},
	MiniArcherMan03 = {
		"triple_shot"
	},
	엘프궁수 = {
		"shackle_arrow"
	},
	["엘프 궁수"] = {
		"shackle_arrow"
	},
	레인저 = {
		"piercing_bullet"
	},
	["하이 엘프"] = {
		"gale_bow"
	},
	데드아이 = {
		"deadly_bullet"
	},
	순찰자 = {
		"precision_shot"
	},
	명사수 = {
		"headshot"
	},
	창위병 = {
		"down_strike"
	},
	MiniSpearMan02 = {
		"down_strike"
	},
	약탈자 = {
		"bleeding_strike"
	},
	["도끼 기병"] = {
		"blood_price"
	},
	["무법 기병"] = {
		"blood_rampage"
	},
	무법자 = {
		"savage_slash"
	},
	엔트 = {
		"life_sap"
	},
	엔트로드 = {
		"root_drain"
	},
	돌격병 = {
		"ground_slam"
	},
	중기병 = {
		"crushing_slam"
	},
	주술사 = {
		"arcane_orb"
	},
	야생법사 = {
		"savage_tusk"
	},
	["야생 법사"] = {
		"savage_tusk"
	},
	원시법사 = {
		"mountain_roar"
	},
	["원시 법사"] = {
		"mountain_roar"
	},
	대주술사 = {
		"arcane_core"
	},
	치유술사 = {
		"healing_field"
	},
	대사제 = {
		"healing_sanctuary"
	},
	바이킹 = {
		"battle_cry"
	},
	바바리안 = {
		"berserk_axe"
	},
	근위병 = {
		"impact_strike"
	},
	MiniSpearMan03 = {
		"impact_strike"
	},
	황제 = {
		"blood_surge"
	},
	빅터 = {
		"volt_saw"
	},
	프랑켄슈타인 = {
		"overload_discharge"
	},
	검황 = {
		"emperors_roar"
	},
	베테랑 = {
		"piercing_thrust"
	},
	장군 = {
		"earth_crush"
	},
	엘프병사 = {
		"guard_thrust"
	},
	["사수 병사"] = {
		"heavy_kick"
	},
	성기사 = {
		"holy_barrier"
	},
	템플러 = {
		"guardian_oath"
	},
	염투사 = {
		"flame_eruption"
	},
	플레어 = {
		"combustion_blast"
	},
	화포수 = {
		"suppressive_round"
	},
	캐노니어 = {
		"shatter_cannon"
	},
	척탄병 = {
		"timed_keg"
	},
	폭파대장 = {
		"concussion_bomb"
	},
	["고대 창병"] = {
		"burst_thrust"
	},
	["투기 창병"] = {
		"collision_drive"
	},
	글래디에이터 = {
		"spear_cyclone"
	},
	Gladiator = {
		"spear_cyclone"
	},
	["글래디에이터 (Gladiator)"] = {
		"spear_cyclone"
	},
	스파르타 = {
		"crushing_counter"
	},
	Spartan = {
		"crushing_counter"
	},
	["스파르타 (Spartan)"] = {
		"crushing_counter"
	},
	바그 = {
		"beast_kick"
	},
	엘프기사 = {
		"guardblade"
	},
	엘프법사 = {
		"binding_bolt"
	},
	["엘프 법사"] = {
		"binding_bolt"
	},
	["엘프 현자"] = {
		"binding_circle"
	},
	["엘프 기병"] = {
		"assault_guard"
	},
	엘프기병 = {
		"assault_guard"
	},
	["야만 기병"] = {
		"assault_strike"
	},
	["광폭 기병"] = {
		"frenzied_assault"
	},
	["엘프 보병"] = {
		"guardian_challenge"
	},
	["하이 엘프 보병"] = {
		"ironwall_challenge"
	}
}
M.byOwner.심판관 = {
	"judgments_radiance"
}
M.byOwner.Arbiter = {
	"judgments_radiance"
}
M.byOwner["심판관 (Arbiter)"] = {
	"judgments_radiance"
}
M.byOwner.빙결여제 = {
	"glacial_shatter"
}
M.byOwner["Frost Empress"] = {
	"glacial_shatter"
}
M.byOwner["빙결여제 (Frost Empress)"] = {
	"glacial_shatter"
}
M.byOwner.암검사 = {
	"shadow_harvest"
}
M.byOwner["Dark Swordsman"] = {
	"shadow_harvest"
}
M.byOwner["암검사 (Dark Swordsman)"] = {
	"shadow_harvest"
}
M.byOwner.마그누스 = {
	"ruin_tremor"
}
M.byOwner.Magnus = {
	"ruin_tremor"
}
M.byOwner["마그누스 (Magnus)"] = {
	"ruin_tremor"
}
M.byOwner.암흑사수 = {
	"arrow_rain"
}
M.byOwner["Dark Archer"] = {
	"arrow_rain"
}
M.byOwner["암흑사수 (Dark Archer)"] = {
	"arrow_rain"
}
M.byOwner.레이븐 = {
	"twilight_barrage"
}
M.byOwner.Raven = {
	"twilight_barrage"
}
M.byOwner["레이븐 (Raven)"] = {
	"twilight_barrage"
}
M.byOwner.환영사수 = {
	"hollow_arrow"
}
M.byOwner["Illusion Archer"] = {
	"hollow_arrow"
}
M.byOwner["환영사수 (Illusion Archer)"] = {
	"hollow_arrow"
}
M.byOwner.미라지 = {
	"devouring_arrow"
}
M.byOwner.Mirage = {
	"devouring_arrow"
}
M.byOwner["미라지 (Mirage)"] = {
	"devouring_arrow"
}
M.byOwner.흑위병 = {
	"chain_spear"
}
M.byOwner["Black Guard"] = {
	"chain_spear"
}
M.byOwner["흑위병 (Black Guard)"] = {
	"chain_spear"
}
M.byOwner.처형자 = {
	"execution_chain"
}
M.byOwner.Executioner = {
	"execution_chain"
}
M.byOwner["처형자 (Executioner)"] = {
	"execution_chain"
}
M.byOwner.망령병 = {
	"spectral_rush"
}
M.byOwner["Wraith Spearman"] = {
	"spectral_rush"
}
M.byOwner["망령병 (Wraith Spearman)"] = {
	"spectral_rush"
}
M.byOwner.SpearRevenant = {
	"spectral_return"
}
M.byOwner.심연술사 = {
	"abyssal_ray"
}
M.byOwner["Abyss Mage"] = {
	"abyssal_ray"
}
M.byOwner["심연술사 (Abyss Mage)"] = {
	"abyssal_ray"
}
M.byOwner.아크메이지 = {
	"arcane_unleashing"
}
M.byOwner.Archmage = {
	"arcane_unleashing"
}
M.byOwner["아크메이지 (Archmage)"] = {
	"arcane_unleashing"
}
M.byOwner.흑마법사 = {
	"life_siphon"
}
M.byOwner["Dark Mage"] = {
	"life_siphon"
}
M.byOwner["흑마법사 (Dark Mage)"] = {
	"life_siphon"
}
M.byOwner.워록 = {
	"soul_feast"
}
M.byOwner.Warlock = {
	"soul_feast"
}
M.byOwner["워록 (Warlock)"] = {
	"soul_feast"
}
M.byOwner.나이트메어 = {
	"nightmare_flurry"
}
M.byOwner.Nightmare = {
	"nightmare_flurry"
}
M.byOwner["나이트메어 (Nightmare)"] = {
	"nightmare_flurry"
}
M.byOwner.아포칼립스 = {
	"cataclysm_flurry"
}
M.byOwner.LegendarySpecter = {
	"shrink_ray"
}
M.byOwner.Specter = {
	"shrink_ray"
}
M.byOwner["스펙터 (Specter)"] = {
	"shrink_ray"
}
M.byOwner.CrownRevenant = {
	"titans_gaze"
}
M.byOwner.타이탄 = {
	"titans_gaze"
}
M.byOwner.Titan = {
	"titans_gaze"
}
M.byOwner["타이탄 (Titan)"] = {
	"titans_gaze"
}
M.byOwner.팬텀 = {
	"flash_barrage"
}
M.byOwner.Phantom = {
	"flash_barrage"
}
M.byOwner["팬텀 (Phantom)"] = {
	"flash_barrage"
}
M.byOwner.성배기사 = {
	"grail_swordfall"
}
M.byOwner["Grail Knight"] = {
	"grail_swordfall"
}
M.byOwner["성배기사 (Grail Knight)"] = {
	"grail_swordfall"
}
M.byOwner.큐피드 = {
	"salvation_arrow"
}
M.byOwner.Cupid = {
	"salvation_arrow"
}
M.byOwner["큐피드 (Cupid)"] = {
	"salvation_arrow"
}
M.byOwner.세라프 = {
	"celestial_return"
}
M.byOwner.Seraph = {
	"celestial_return"
}
M.byOwner["세라프 (Seraph)"] = {
	"celestial_return"
}
M.byOwner.은빛사수 = {
	"chain_snipe"
}
M.byOwner["Silver Sniper"] = {
	"chain_snipe"
}
M.byOwner["은빛사수 (Silver Sniper)"] = {
	"chain_snipe"
}
M.byOwner.이클립스 = {
	"eclipse_snipe"
}
M.byOwner.Eclipse = {
	"eclipse_snipe"
}
M.byOwner["이클립스 (Eclipse)"] = {
	"eclipse_snipe"
}
M.byOwner.예지술사 = {
	"spell_echo"
}
M.byOwner.Diviner = {
	"spell_echo"
}
M.byOwner["예지술사 (Diviner)"] = {
	"spell_echo"
}
M.byOwner.예언자 = {
	"prophetic_mirror"
}
M.byOwner.Oracle = {
	"prophetic_mirror"
}
M.byOwner["예언자 (Oracle)"] = {
	"prophetic_mirror"
}
M.byOwner.리치 = {
	"call_of_the_dead"
}
M.byOwner.Lich = {
	"call_of_the_dead"
}
M.byOwner["리치 (Lich)"] = {
	"call_of_the_dead"
}
M.byOwner.리치로드 = {
	"legion_of_the_dead"
}
M.byOwner["Lich Lord"] = {
	"legion_of_the_dead"
}
M.byOwner["리치로드 (Lich Lord)"] = {
	"legion_of_the_dead"
}
M.byOwner.실반 = {
	"bramble_prison"
}
M.byOwner.Sylvan = {
	"bramble_prison"
}
M.byOwner["실반 (Sylvan)"] = {
	"bramble_prison"
}
M.byOwner["숲의 심장"] = {
	"elderwood_prison"
}
M.byOwner.Wildheart = {
	"elderwood_prison"
}
M.byOwner["숲의 심장 (Wildheart)"] = {
	"elderwood_prison"
}
M.byOwner.페이즈 = {
	"dimensional_duel"
}
M.byOwner.Phase = {
	"dimensional_duel"
}
M.byOwner["페이즈 (Phase)"] = {
	"dimensional_duel"
}
M.byOwner.대천사 = {
	"heavens_judgment"
}
M.byOwner.Archangel = {
	"heavens_judgment"
}
M.byOwner["대천사 (Archangel)"] = {
	"heavens_judgment"
}
M.byOwner.도미니온 = {
	"absolute_judgment"
}
M.byOwner.Dominion = {
	"absolute_judgment"
}
M.byOwner["도미니온 (Dominion)"] = {
	"absolute_judgment"
}
M.byOwner.타락천사 = {
	"rupturing_descent"
}
M.byOwner["Fallen Angel"] = {
	"rupturing_descent"
}
M.byOwner["타락천사 (Fallen Angel)"] = {
	"rupturing_descent"
}
M.byOwner["파멸의 천사"] = {
	"doom_resonance"
}
M.byOwner["Angel of Ruin"] = {
	"doom_resonance"
}
M.byOwner["파멸의 천사 (Angel of Ruin)"] = {
	"doom_resonance"
}
M.byOwner.크로노워커 = {
	"temporal_assault"
}
M.byOwner["Chrono Walker"] = {
	"temporal_assault"
}
M.byOwner["크로노워커 (Chrono Walker)"] = {
	"temporal_assault"
}
M.byOwner.천공병 = {
	"rift_arsenal"
}
M.byOwner["Sky Spearman"] = {
	"rift_arsenal"
}
M.byOwner["천공병 (Sky Spearman)"] = {
	"rift_arsenal"
}
M.byOwner.발키리 = {
	"celestial_arsenal"
}
M.byOwner.Valkyrie = {
	"celestial_arsenal"
}
M.byOwner["발키리 (Valkyrie)"] = {
	"celestial_arsenal"
}
M.byOwner.창술사 = {
	"lance_extension"
}
M.byOwner["Spear Adept"] = {
	"lance_extension"
}
M.byOwner["창술사 (Spear Adept)"] = {
	"lance_extension"
}
M.byOwner.랜스마스터 = {
	"peerless_spear"
}
M.byOwner["Lance Master"] = {
	"peerless_spear"
}
M.byOwner["랜스마스터 (Lance Master)"] = {
	"peerless_spear"
}
M.byOwner.백기사 = {
	"guardian_swordfall"
}
M.byOwner["White Knight"] = {
	"guardian_swordfall"
}
M.byOwner["백기사 (White Knight)"] = {
	"guardian_swordfall"
}
M.byOwner.듀라한 = {
	"flash_slash"
}
M.byOwner.Dullahan = {
	"flash_slash"
}
M.byOwner["듀라한 (Dullahan)"] = {
	"flash_slash"
}
M.byOwner.리퍼 = {
	"reapers_dance"
}
M.byOwner.Reaper = {
	"reapers_dance"
}
M.byOwner["리퍼 (Reaper)"] = {
	"reapers_dance"
}
M.byOwner.소울리퍼 = {
	"soul_severance"
}
M.byOwner["Soul Reaper"] = {
	"soul_severance"
}
M.byOwner["소울리퍼 (Soul Reaper)"] = {
	"soul_severance"
}
M.byOwner.Apocalypse = {
	"cataclysm_flurry"
}
M.byOwner["아포칼립스 (Apocalypse)"] = {
	"cataclysm_flurry"
}
M.byOwner.월광사제 = {
	"moonlit_memory"
}
M.byOwner["Moon Priestess"] = {
	"moonlit_memory"
}
M.byOwner["월광사제 (Moon Priestess)"] = {
	"moonlit_memory"
}
M.byOwner["초승달 여왕"] = {
	"crescent_requital"
}
M.byOwner["Crescent Queen"] = {
	"crescent_requital"
}
M.byOwner["초승달 여왕 (Crescent Queen)"] = {
	"crescent_requital"
}
M.byOwner.게이즈 = {
	"arcane_collapse"
}
M.byOwner.Gaze = {
	"arcane_collapse"
}
M.byOwner["게이즈 (Gaze)"] = {
	"arcane_collapse"
}
M.byOwner.마검사 = {
	"spellblade_vortex"
}
M.byOwner["Magic Swordsman"] = {
	"spellblade_vortex"
}
M.byOwner["마검사 (Magic Swordsman)"] = {
	"spellblade_vortex"
}
M.byOwner.서리칼날 = {
	"frost_spike"
}
M.byOwner.Frostblade = {
	"frost_spike"
}
M.byOwner["서리칼날 (Frostblade)"] = {
	"frost_spike"
}
M.byOwner.RarePaladin = {
	"condemning_strike"
}
M.byOwner.Paladin = {
	"condemning_strike"
}
M.byOwner["팔라딘 (Paladin)"] = {
	"condemning_strike"
}
M.byOwner["하이 엘프 기병"] = {
	"assault_barrier"
}

local function fn1(a1)
	local list = {}
	local seen = {}
	local rank = a1 and tonumber(a1.rank)
	local list2 = {}

	for i, item in ipairs({
		"subclass",
		"subclassKey",
		"subclassName",
		"name",
		"id",
		"sym"
	}) do
		local v1 = a1 and a1[item]

		if v1 then
			table.insert(list2, v1)
		end
	end

	for j, item2 in ipairs(list2) do
		local byOwner = item2 and M.byOwner[item2]

		if byOwner then
			for k, item3 in ipairs(byOwner) do
				local definitions = M.definitions[item3]
				local minRank = definitions and definitions.runtime and tonumber(definitions.runtime.minRank)

				if definitions and not seen[item3] and (not rank or not minRank or minRank <= rank) then
					seen[item3] = true

					table.insert(list, item3)
				end
			end
		end
	end

	return list
end

function M.get(a1)
	return M.definitions[a1]
end

function M.getSkillsForUnit(a1)
	local list = {}

	for i, item in ipairs(fn1(a1)) do
		table.insert(list, M.definitions[item])
	end

	return list
end

function M.isTimedAttackSkill(self)
	local runtime = self and self.runtime
	local category = self and self.category or ""

	return self and self.activationType == "active" and runtime ~= nil and (tonumber(runtime.cooldown or self.cooldown) or 0) > 0 and (category:find("attack", 1, true) ~= nil or category:sub(1, 4) == "aoe_")
end

function M.hasAttackSkillForUnit(a1)
	for i, item in ipairs(M.getSkillsForUnit(a1)) do
		if M.isTimedAttackSkill(item) then
			return true
		end
	end

	return false
end

function M.hasHealSkillForUnit(unit)
	if type(unit) ~= "table" then
		return false
	end

	local v1 = unit

	if unit.asset and not unit.subclass and not unit.subclassKey then
		v1 = {
			id = unit.id,
			name = unit.name,
			subclassKey = unit.asset
		}
	end

	for i, item in ipairs(M.getSkillsForUnit(v1)) do
		if item and item.category == "heal" then
			return true
		end
	end

	return false
end

function M.isAttackSkillKind(a1)
	for k, v in pairs(M.definitions) do
		if v.runtime and v.runtime.kind == a1 and M.isTimedAttackSkill(v) then
			return true
		end
	end

	return false
end

function M.hasActiveSkillForUnit(a1)
	for i, item in ipairs(M.getSkillsForUnit(a1)) do
		local runtime = item and item.runtime
		local cooldown = tonumber(runtime and runtime.cooldown or item and item.cooldown or 0) or 0

		if item and item.activationType == "active" and runtime and cooldown > 0 then
			return true
		end
	end

	return false
end

function M.applyToUnit(self)
	if not self then
		return nil
	end

	local skillsForUnit = M.getSkillsForUnit(self)

	if #skillsForUnit == 0 then
		self.skillDefs = nil
		self.primarySkillDef = nil
		self.skillName = nil
		self.skillDesc = nil
		self.skillIcon = nil
		self.showSkillBarInBattle = nil
		self.alwaysShowBarInBattle = nil
		self.hpBarLiftBars = nil

		return nil
	end

	self.skillDefs = skillsForUnit
	self.primarySkillDef = skillsForUnit[1]

	local currentGameLang = _G.currentGameLang or "ko"

	self.skillName = Language.getSkillName(skillsForUnit[1].id, skillsForUnit[1].name, currentGameLang)
	self.skillDesc = Language.getSkillDesc(skillsForUnit[1].id, skillsForUnit[1].description, currentGameLang)
	self.skillIcon = skillsForUnit[1].icon
	self.showSkillBarInBattle = skillsForUnit[1].runtime and skillsForUnit[1].runtime.showBarInBattle == true or nil
	self.alwaysShowBarInBattle = skillsForUnit[1].runtime and skillsForUnit[1].runtime.alwaysShowBarInBattle == true or nil
	self.hpBarLiftBars = skillsForUnit[1].runtime and skillsForUnit[1].runtime.hpBarLiftBars or nil

	return skillsForUnit
end

return M
