local M = {}

M.VERSION = "1.0.4"
M.HOTFIX = 2
M.virtual = {
	W = 640,
	H = 360
}
M.vfx = {
	earthquake = {
		floatDuration = 1.2,
		visualDuration = 2,
		magnitude = 6,
		duration = 5,
		frameTime = 0.05
	}
}
M.colors = {
	bg = {
		0.18,
		0.13,
		0.18
	},
	panel = {
		0.14,
		0.16,
		0.22
	},
	panelDark = {
		0.11,
		0.12,
		0.17
	},
	reelBg = {
		0.93,
		0.9,
		0.95
	},
	accent = {
		0.95,
		0.77,
		0.17
	},
	grid = {
		0.85,
		0.88,
		0.93
	},
	text = {
		0.92,
		0.94,
		0.97
	},
	subtle = {
		1,
		1,
		1,
		0.2
	}
}
M.ui = {
	aspd = {
		displayScale = 20
	},
	labels = {
		maxAbsorbText = "MAX"
	}
}
M.imprint = {
	slots = {
		prism = 5,
		legendary = 4,
		rare = 3,
		advanced = 2,
		special = 3,
		normal = 1
	},
	definitions = {
		fortify = {
			condition = "상시",
			tag = "buff",
			name = "견고함",
			id = "fortify",
			shortDesc = "피해감소",
			icon = "src/sprites/icons/imprinticons/01Fortify.png",
			levels = {
				{
					desc = "받는 피해 15% 감소",
					shortDesc = "피해감소",
					stats = {
						damageReduction = 0.15
					}
				},
				{
					desc = "받는 피해 22% 감소",
					shortDesc = "피해감소",
					stats = {
						damageReduction = 0.22
					}
				},
				{
					desc = "받는 피해 27% 감소",
					shortDesc = "피해감소",
					stats = {
						damageReduction = 0.27
					}
				},
				{
					desc = "받는 피해 31% 감소",
					shortDesc = "피해감소",
					stats = {
						damageReduction = 0.31
					}
				},
				{
					desc = "받는 피해 34% 감소",
					shortDesc = "피해감소",
					stats = {
						damageReduction = 0.34
					}
				}
			}
		},
		pierce = {
			condition = "기본 공격 시",
			tag = "buff",
			name = "관통",
			id = "pierce",
			shortDesc = "공격관통",
			icon = "src/sprites/icons/imprinticons/01Pierce.png",
			levels = {
				{
					desc = "기본 공격이 최대 1명 추가 관통하고 {atk.png} 25% 피해를 입힙니다.",
					shortDesc = "공격관통",
					stats = {
						pierceDamageFrac = 0.25,
						maxPierceTargets = 1
					}
				},
				{
					desc = "기본 공격이 최대 1명 추가 관통하고 {atk.png} 35% 피해를 입힙니다.",
					shortDesc = "공격관통",
					stats = {
						pierceDamageFrac = 0.35,
						maxPierceTargets = 1
					}
				},
				{
					desc = "기본 공격이 최대 2명 추가 관통하고 {atk.png} 35% 피해를 입힙니다.",
					shortDesc = "공격관통",
					stats = {
						pierceDamageFrac = 0.35,
						maxPierceTargets = 2
					}
				},
				{
					desc = "기본 공격이 최대 2명 추가 관통하고 {atk.png} 45% 피해를 입힙니다.",
					shortDesc = "공격관통",
					stats = {
						pierceDamageFrac = 0.45,
						maxPierceTargets = 2
					}
				},
				{
					desc = "기본 공격이 최대 3명 추가 관통하고 {atk.png} 35% 피해를 입힙니다.",
					shortDesc = "공격관통",
					stats = {
						pierceDamageFrac = 0.35,
						maxPierceTargets = 3
					}
				}
			}
		},
		brace = {
			condition = "공격시",
			tag = "buff",
			name = "굳히기",
			id = "brace",
			shortDesc = "공격강화",
			icon = "src/sprites/icons/imprinticons/01Brace.png",
			levels = {
				{
					desc = "기본 공격 후 힘을 모아, 다음 기본 공격이 {atk.png} +25% 강화됩니다.",
					shortDesc = "공격강화",
					stats = {
						afterAttackDelay = 0.25,
						nextHitDamageMult = 1.25
					}
				},
				{
					desc = "기본 공격 후 힘을 모아, 다음 기본 공격이 {atk.png} +35% 강화됩니다.",
					shortDesc = "공격강화",
					stats = {
						afterAttackDelay = 0.25,
						nextHitDamageMult = 1.35
					}
				},
				{
					desc = "기본 공격 후 힘을 모아, 다음 기본 공격이 {atk.png} +50% 강화됩니다.",
					shortDesc = "공격강화",
					stats = {
						afterAttackDelay = 0.25,
						nextHitDamageMult = 1.5
					}
				},
				{
					desc = "기본 공격 후 힘을 모아, 다음 기본 공격이 {atk.png} +65% 강화됩니다.",
					shortDesc = "공격강화",
					stats = {
						afterAttackDelay = 0.25,
						nextHitDamageMult = 1.65
					}
				},
				{
					desc = "기본 공격 후 힘을 모아, 다음 기본 공격이 {atk.png} +80% 강화됩니다.",
					shortDesc = "공격강화",
					stats = {
						afterAttackDelay = 0.25,
						nextHitDamageMult = 1.8
					}
				}
			}
		},
		volley = {
			condition = "3번째 공격마다",
			tag = "spawn",
			name = "연사",
			id = "volley",
			shortDesc = "공격추가",
			icon = "src/sprites/icons/imprinticons/01Volley.png",
			levels = {
				{
					desc = "3번째 기본 공격마다 동일 대상을 {atk.png} 40% 피해로 즉시 한 번 더 공격합니다.",
					shortDesc = "공격추가",
					stats = {
						every = 3,
						extraHitFrac = 0.4
					}
				},
				{
					desc = "3번째 기본 공격마다 동일 대상을 {atk.png} 60% 피해로 즉시 한 번 더 공격합니다.",
					shortDesc = "공격추가",
					stats = {
						every = 3,
						extraHitFrac = 0.6
					}
				},
				{
					desc = "3번째 기본 공격마다 동일 대상을 {atk.png} 80% 피해로 즉시 한 번 더 공격합니다.",
					shortDesc = "공격추가",
					stats = {
						every = 3,
						extraHitFrac = 0.8
					}
				},
				{
					desc = "3번째 기본 공격마다 동일 대상을 {atk.png} 100% 피해로 즉시 한 번 더 공격합니다.",
					shortDesc = "공격추가",
					stats = {
						every = 3,
						extraHitFrac = 1
					}
				},
				{
					desc = "3번째 기본 공격마다 동일 대상을 {atk.png} 130% 피해로 즉시 한 번 더 공격합니다.",
					shortDesc = "공격추가",
					stats = {
						every = 3,
						extraHitFrac = 1.3
					}
				}
			}
		},
		blind = {
			condition = "공격시 16%",
			tag = "buff",
			name = "실명",
			id = "blind",
			shortDesc = "공격무효",
			icon = "src/sprites/icons/imprinticons/02Blind.png",
			levels = {
				{
					desc = "공격 시 16% 확률로 대상 적이 실명 상태가 되어 0.4초간 공격이 빗나간다",
					shortDesc = "공격무효",
					stats = {
						chance = 0.16,
						icd = 2,
						blindDur = 0.4
					}
				},
				{
					desc = "공격 시 16% 확률로 대상 적이 실명 상태가 되어 0.6초간 공격이 빗나간다",
					shortDesc = "공격무효",
					stats = {
						chance = 0.16,
						icd = 2,
						blindDur = 0.6
					}
				},
				{
					desc = "공격 시 16% 확률로 대상 적이 실명 상태가 되어 0.8초간 공격이 빗나간다",
					shortDesc = "공격무효",
					stats = {
						chance = 0.16,
						icd = 2,
						blindDur = 0.8
					}
				},
				{
					desc = "공격 시 16% 확률로 대상 적이 실명 상태가 되어 1초간 공격이 빗나간다",
					shortDesc = "공격무효",
					stats = {
						chance = 0.16,
						icd = 2,
						blindDur = 1
					}
				},
				{
					desc = "공격 시 16% 확률로 대상 적이 실명 상태가 되어 1.3초간 공격이 빗나간다",
					shortDesc = "공격무효",
					stats = {
						chance = 0.16,
						icd = 2,
						blindDur = 1.3
					}
				}
			}
		},
		transfer = {
			condition = "공격시",
			tag = "buff",
			name = "전이",
			id = "transfer",
			shortDesc = "피해전이",
			icon = "src/sprites/icons/imprinticons/01Diffusion.png",
			levels = {
				{
					desc = "공격 시 주변의 다른 적 1명에게 준 피해의 30%가 전이됩니다.",
					shortDesc = "피해전이",
					stats = {
						spreadFrac = 0.3,
						spreadRange = 36,
						spreadTargets = 1
					}
				},
				{
					desc = "공격 시 주변의 다른 적 1명에게 준 피해의 40%가 전이됩니다.",
					shortDesc = "피해전이",
					stats = {
						spreadFrac = 0.4,
						spreadRange = 36,
						spreadTargets = 1
					}
				},
				{
					desc = "공격 시 주변의 다른 적 2명에게 준 피해의 35%가 전이됩니다.",
					shortDesc = "피해전이",
					stats = {
						spreadFrac = 0.35,
						spreadRange = 36,
						spreadTargets = 2
					}
				},
				{
					desc = "공격 시 주변의 다른 적 2명에게 준 피해의 40%가 전이됩니다.",
					shortDesc = "피해전이",
					stats = {
						spreadFrac = 0.4,
						spreadRange = 36,
						spreadTargets = 2
					}
				},
				{
					desc = "공격 시 주변의 다른 적 3명에게 준 피해의 30%가 전이됩니다.",
					shortDesc = "피해전이",
					stats = {
						spreadFrac = 0.3,
						spreadRange = 36,
						spreadTargets = 3
					}
				}
			}
		},
		overdrive = {
			condition = "적 처치 후",
			tag = "buff",
			name = "오버드라이브",
			id = "overdrive",
			shortDesc = "격파강화",
			icon = "src/sprites/icons/imprinticons/01Overdrive.png",
			levels = {
				{
					desc = "적 처치 시 다음 기본 공격이 {atk.png} +100% 강화됩니다.",
					shortDesc = "격파강화",
					stats = {
						killDamageBoost = 1
					}
				},
				{
					desc = "적 처치 시 다음 기본 공격이 {atk.png} +150% 강화됩니다.",
					shortDesc = "격파강화",
					stats = {
						killDamageBoost = 1.5
					}
				},
				{
					desc = "적 처치 시 다음 기본 공격이 {atk.png} +200% 강화됩니다.",
					shortDesc = "격파강화",
					stats = {
						killDamageBoost = 2
					}
				},
				{
					desc = "적 처치 시 다음 기본 공격이 {atk.png} +250% 강화됩니다.",
					shortDesc = "격파강화",
					stats = {
						killDamageBoost = 2.5
					}
				},
				{
					desc = "적 처치 시 다음 기본 공격이 {atk.png} +300% 강화됩니다.",
					shortDesc = "격파강화",
					stats = {
						killDamageBoost = 3
					}
				}
			}
		},
		relentless = {
			condition = "공격시",
			tag = "buff",
			name = "집요함",
			id = "relentless",
			shortDesc = "연타가속",
			icon = "src/sprites/icons/imprinticons/01Relentless.png",
			levels = {
				{
					desc = "연속 공격마다 {aspd.png} +4% (최대 4중첩)",
					shortDesc = "연타가속",
					stats = {
						maxStacks = 4,
						aspdPerStack = 0.04,
						resetAfter = 0.5
					}
				},
				{
					desc = "연속 공격마다 {aspd.png} +5% (최대 4중첩)",
					shortDesc = "연타가속",
					stats = {
						maxStacks = 4,
						aspdPerStack = 0.05,
						resetAfter = 0.5
					}
				},
				{
					desc = "연속 공격마다 {aspd.png} +5% (최대 5중첩)",
					shortDesc = "연타가속",
					stats = {
						maxStacks = 5,
						aspdPerStack = 0.05,
						resetAfter = 0.5
					}
				},
				{
					desc = "연속 공격마다 {aspd.png} +6% (최대 5중첩)",
					shortDesc = "연타가속",
					stats = {
						maxStacks = 5,
						aspdPerStack = 0.06,
						resetAfter = 0.5
					}
				},
				{
					desc = "연속 공격마다 {aspd.png} +6% (최대 6중첩)",
					shortDesc = "연타가속",
					stats = {
						maxStacks = 6,
						aspdPerStack = 0.06,
						resetAfter = 0.5
					}
				}
			}
		},
		bash = {
			condition = "공격시 18%",
			tag = "buff",
			name = "충격타",
			id = "bash",
			shortDesc = "기절",
			icon = "src/sprites/icons/imprinticons/02Bash.png",
			levels = {
				{
					desc = "공격 시 18% 확률로 대상을 0.5초간 기절",
					shortDesc = "기절",
					stats = {
						stunDur = 0.5,
						chance = 0.18,
						icd = 2
					}
				},
				{
					desc = "공격 시 18% 확률로 대상을 0.7초간 기절",
					shortDesc = "기절",
					stats = {
						stunDur = 0.7,
						chance = 0.18,
						icd = 2
					}
				},
				{
					desc = "공격 시 18% 확률로 대상을 0.9초간 기절",
					shortDesc = "기절",
					stats = {
						stunDur = 0.9,
						chance = 0.18,
						icd = 2
					}
				},
				{
					desc = "공격 시 18% 확률로 대상을 1.1초간 기절",
					shortDesc = "기절",
					stats = {
						stunDur = 1.1,
						chance = 0.18,
						icd = 2
					}
				},
				{
					desc = "공격 시 18% 확률로 대상을 1.3초간 기절",
					shortDesc = "기절",
					stats = {
						stunDur = 1.3,
						chance = 0.18,
						icd = 2
					}
				}
			}
		},
		knockback = {
			condition = "공격시 18%",
			tag = "body",
			name = "넉백",
			id = "knockback",
			shortDesc = "밀쳐내기",
			icon = "src/sprites/icons/imprinticons/02Knockback.png",
			levels = {
				{
					desc = "공격 시 18% 확률로 대상 적을 살짝 밀쳐낸다",
					shortDesc = "밀쳐내기",
					stats = {
						chance = 0.18,
						knockbackDist = 10,
						icd = 2
					}
				},
				{
					desc = "공격 시 18% 확률로 대상 적을 확실히 밀쳐낸다",
					shortDesc = "밀쳐내기",
					stats = {
						chance = 0.18,
						knockbackDist = 12,
						icd = 2
					}
				},
				{
					desc = "공격 시 18% 확률로 대상 적을 크게 밀쳐낸다",
					shortDesc = "밀쳐내기",
					stats = {
						chance = 0.18,
						knockbackDist = 14,
						icd = 2
					}
				},
				{
					desc = "공격 시 18% 확률로 대상 적을 강하게 밀쳐낸다",
					shortDesc = "밀쳐내기",
					stats = {
						chance = 0.18,
						knockbackDist = 16,
						icd = 2
					}
				},
				{
					desc = "공격 시 18% 확률로 대상 적을 멀리 밀쳐낸다",
					shortDesc = "밀쳐내기",
					stats = {
						chance = 0.18,
						knockbackDist = 18,
						icd = 2
					}
				}
			}
		},
		poison = {
			condition = "공격시",
			tag = "buff",
			name = "독",
			id = "poison",
			shortDesc = "맹독",
			icon = "src/sprites/icons/imprinticons/02Poison.png",
			levels = {
				{
					desc = "공격 시 25% 확률로 적을 중독시켜 2초 동안 0.5초마다 최대 {hp.png}의 1.2% 피해를 준다",
					shortDesc = "맹독",
					stats = {
						chance = 0.25,
						tickInterval = 0.5,
						maxHPFrac = 0.012,
						maxStacks = 1,
						duration = 2
					}
				},
				{
					desc = "공격 시 25% 확률로 적을 중독시켜 2.5초 동안 0.5초마다 최대 {hp.png}의 1.4% 피해를 준다",
					shortDesc = "맹독",
					stats = {
						chance = 0.25,
						tickInterval = 0.5,
						maxHPFrac = 0.014,
						maxStacks = 1,
						duration = 2.5
					}
				},
				{
					desc = "공격 시 25% 확률로 적을 중독시켜 3초 동안 0.5초마다 최대 {hp.png}의 1.6% 피해를 준다",
					shortDesc = "맹독",
					stats = {
						chance = 0.25,
						tickInterval = 0.5,
						maxHPFrac = 0.016,
						maxStacks = 1,
						duration = 3
					}
				},
				{
					desc = "공격 시 25% 확률로 적을 중독시켜 4초 동안 0.5초마다 최대 {hp.png}의 1.8% 피해를 준다",
					shortDesc = "맹독",
					stats = {
						chance = 0.25,
						tickInterval = 0.5,
						maxHPFrac = 0.018,
						maxStacks = 1,
						duration = 4
					}
				},
				{
					desc = "공격 시 25% 확률로 적을 중독시켜 5초 동안 0.5초마다 최대 {hp.png}의 2% 피해를 준다",
					shortDesc = "맹독",
					stats = {
						chance = 0.25,
						tickInterval = 0.5,
						maxHPFrac = 0.02,
						maxStacks = 1,
						duration = 5
					}
				}
			}
		},
		block = {
			condition = "상시",
			tag = "buff",
			name = "블록",
			id = "block",
			shortDesc = "공격차단",
			icon = "src/sprites/icons/imprinticons/02Block.png",
			levels = {
				{
					desc = "피격 시 15% 확률로 공격을 막아낸다",
					shortDesc = "공격차단",
					stats = {
						blockProb = 0.15
					}
				},
				{
					desc = "피격 시 18% 확률로 공격을 막아낸다",
					shortDesc = "공격차단",
					stats = {
						blockProb = 0.18
					}
				},
				{
					desc = "피격 시 22% 확률로 공격을 막아낸다",
					shortDesc = "공격차단",
					stats = {
						blockProb = 0.22
					}
				},
				{
					desc = "피격 시 26% 확률로 공격을 막아낸다",
					shortDesc = "공격차단",
					stats = {
						blockProb = 0.26
					}
				},
				{
					desc = "피격 시 30% 확률로 공격을 막아낸다",
					shortDesc = "공격차단",
					stats = {
						blockProb = 0.3
					}
				}
			}
		},
		lifesteal = {
			condition = "상시",
			tag = "buff",
			name = "흡혈",
			id = "lifesteal",
			shortDesc = "체력흡혈",
			icon = "src/sprites/icons/imprinticons/02Lifesteal.png",
			levels = {
				{
					desc = "공격으로 준 피해의 4%를 체력으로 회복한다",
					shortDesc = "체력흡혈",
					stats = {
						stealFrac = 0.04
					}
				},
				{
					desc = "공격으로 준 피해의 6%를 체력으로 회복한다",
					shortDesc = "체력흡혈",
					stats = {
						stealFrac = 0.06
					}
				},
				{
					desc = "공격으로 준 피해의 8%를 체력으로 회복한다",
					shortDesc = "체력흡혈",
					stats = {
						stealFrac = 0.08
					}
				},
				{
					desc = "공격으로 준 피해의 10%를 체력으로 회복한다",
					shortDesc = "체력흡혈",
					stats = {
						stealFrac = 0.1
					}
				},
				{
					desc = "공격으로 준 피해의 12%를 체력으로 회복한다",
					shortDesc = "체력흡혈",
					stats = {
						stealFrac = 0.12
					}
				}
			}
		},
		self_destruct = {
			condition = "사망시",
			tag = "body",
			name = "자폭",
			id = "self_destruct",
			shortDesc = "대폭발",
			icon = "src/sprites/icons/imprinticons/03SelfDestruct.png",
			levels = {
				{
					desc = "사망 시 폭발하여 주변 적 각각에게 자신의 최대 {hp.png}의 60% 피해를 주고 1초 동안 기절시킨다",
					shortDesc = "대폭발",
					stats = {
						stunDur = 1,
						hpDamageFrac = 0.6
					}
				},
				{
					desc = "사망 시 폭발하여 주변 적 각각에게 자신의 최대 {hp.png}의 70% 피해를 주고 1초 동안 기절시킨다",
					shortDesc = "대폭발",
					stats = {
						stunDur = 1,
						hpDamageFrac = 0.7
					}
				},
				{
					desc = "사망 시 폭발하여 주변 적 각각에게 자신의 최대 {hp.png}의 80% 피해를 주고 1초 동안 기절시킨다",
					shortDesc = "대폭발",
					stats = {
						stunDur = 1,
						hpDamageFrac = 0.8
					}
				},
				{
					desc = "사망 시 폭발하여 주변 적 각각에게 자신의 최대 {hp.png}의 90% 피해를 주고 1초 동안 기절시킨다",
					shortDesc = "대폭발",
					stats = {
						stunDur = 1,
						hpDamageFrac = 0.9
					}
				},
				{
					desc = "사망 시 폭발하여 주변 적 각각에게 자신의 최대 {hp.png}의 100% 피해를 주고 1초 동안 기절시킨다",
					shortDesc = "대폭발",
					stats = {
						stunDur = 1,
						hpDamageFrac = 1
					}
				}
			}
		},
		fear = {
			condition = "기본 공격 시",
			shortIcon = "src/sprites/icons/imprinticons/shortsicons/fireskeleton.png",
			tag = "body",
			name = "공포",
			id = "fear",
			shortDesc = "공포도주",
			icon = "src/sprites/icons/imprinticons/03Fear.png",
			levels = {
				{
					desc = "공격 적중 시 15% 확률로 적을 공포에 빠뜨려 0.8초 동안 도망치게 한다.",
					shortDesc = "공포도주",
					stats = {
						chance = 0.15,
						icd = 3,
						duration = 0.8
					}
				},
				{
					desc = "공격 적중 시 17% 확률로 적을 공포에 빠뜨려 0.9초 동안 도망치게 한다.",
					shortDesc = "공포도주",
					stats = {
						chance = 0.17,
						icd = 3,
						duration = 0.9
					}
				},
				{
					desc = "공격 적중 시 19% 확률로 적을 공포에 빠뜨려 1초 동안 도망치게 한다.",
					shortDesc = "공포도주",
					stats = {
						chance = 0.19,
						icd = 2.8,
						duration = 1
					}
				},
				{
					desc = "공격 적중 시 22% 확률로 적을 공포에 빠뜨려 1.1초 동안 도망치게 한다.",
					shortDesc = "공포도주",
					stats = {
						chance = 0.22,
						icd = 2.6,
						duration = 1.1
					}
				},
				{
					desc = "공격 적중 시 25% 확률로 적을 공포에 빠뜨려 1.2초 동안 도망치게 한다.",
					shortDesc = "공포도주",
					stats = {
						chance = 0.25,
						icd = 2.4,
						duration = 1.2
					}
				}
			}
		},
		chain = {
			condition = "공격 적중 시",
			shortIcon = "src/sprites/icons/imprinticons/shortsicons/multihit.png",
			tag = "spawn",
			name = "연쇄",
			id = "chain",
			shortDesc = "연쇄타격",
			icon = "src/sprites/icons/imprinticons/03Chain.png",
			levels = {
				{
					desc = "공격이 적중하면 가장 가까운 다른 적에게 1회 연쇄 피해를 준다",
					shortDesc = "연쇄타격",
					stats = {
						bounceDamageFrac = 0.4,
						chance = 0.3,
						bounces = 1
					}
				},
				{
					desc = "공격이 적중하면 가장 가까운 다른 적에게 2회 연쇄 피해를 준다",
					shortDesc = "연쇄타격",
					stats = {
						bounceDamageFrac = 0.4,
						chance = 0.3,
						bounces = 2
					}
				},
				{
					desc = "공격이 적중하면 가장 가까운 다른 적에게 3회 연쇄 피해를 준다",
					shortDesc = "연쇄타격",
					stats = {
						bounceDamageFrac = 0.4,
						chance = 0.3,
						bounces = 3
					}
				},
				{
					desc = "공격이 적중하면 가장 가까운 다른 적에게 4회 연쇄 피해를 준다",
					shortDesc = "연쇄타격",
					stats = {
						bounceDamageFrac = 0.4,
						chance = 0.3,
						bounces = 4
					}
				},
				{
					desc = "공격이 적중하면 가장 가까운 다른 적에게 5회 연쇄 피해를 준다",
					shortDesc = "연쇄타격",
					stats = {
						bounceDamageFrac = 0.4,
						chance = 0.3,
						bounces = 5
					}
				}
			}
		},
		chill = {
			condition = "공격시",
			shortIcon = "src/sprites/icons/imprinticons/shortsicons/ice.png",
			tag = "buff",
			name = "냉기",
			id = "chill",
			shortDesc = "냉기둔화",
			icon = "src/sprites/icons/imprinticons/03Chill.png",
			levels = {
				{
					desc = "공격 시 2초 동안 적의 {aspd.png} 및 {spd.png}가 25% 감소한다 (보스는 절반)",
					shortDesc = "냉기둔화",
					stats = {
						dur = 2,
						bossSlowFrac = 0.125,
						slowFrac = 0.25
					}
				},
				{
					desc = "공격 시 2초 동안 적의 {aspd.png} 및 {spd.png}가 30% 감소한다 (보스는 절반)",
					shortDesc = "냉기둔화",
					stats = {
						dur = 2,
						bossSlowFrac = 0.15,
						slowFrac = 0.3
					}
				},
				{
					desc = "공격 시 2초 동안 적의 {aspd.png} 및 {spd.png}가 35% 감소한다 (보스는 절반)",
					shortDesc = "냉기둔화",
					stats = {
						dur = 2,
						bossSlowFrac = 0.175,
						slowFrac = 0.35
					}
				},
				{
					desc = "공격 시 2초 동안 적의 {aspd.png} 및 {spd.png}가 40% 감소한다 (보스는 절반)",
					shortDesc = "냉기둔화",
					stats = {
						dur = 2,
						bossSlowFrac = 0.2,
						slowFrac = 0.4
					}
				},
				{
					desc = "공격 시 2초 동안 적의 {aspd.png} 및 {spd.png}가 45% 감소한다 (보스는 절반)",
					shortDesc = "냉기둔화",
					stats = {
						dur = 2,
						bossSlowFrac = 0.225,
						slowFrac = 0.45
					}
				}
			}
		},
		shrink = {
			condition = "기본 공격 시 확률 발동",
			shortIcon = "src/sprites/icons/imprinticons/shortsicons/shrink.png",
			tag = "debuff",
			name = "축소",
			id = "shrink",
			shortDesc = "약체화",
			icon = "src/sprites/icons/imprinticons/47Shrink.png",
			levels = {
				{
					desc = "기본 공격 시 10% 확률로 적을 3초간 작아지게 만듭니다. 축소된 적은 {atk.png} -20%, {aspd.png}가 이 유닛보다 느려집니다.",
					shortDesc = "약체화",
					stats = {
						chance = 0.1,
						atkReduction = 0.2,
						duration = 3,
						visualScale = 0.75
					}
				},
				{
					desc = "기본 공격 시 12% 확률로 적을 3초간 작아지게 만듭니다. 축소된 적은 {atk.png} -25%, {aspd.png}가 이 유닛보다 느려집니다.",
					shortDesc = "약체화",
					stats = {
						chance = 0.12,
						atkReduction = 0.25,
						duration = 3,
						visualScale = 0.75
					}
				},
				{
					desc = "기본 공격 시 14% 확률로 적을 3초간 작아지게 만듭니다. 축소된 적은 {atk.png} -30%, {aspd.png}가 이 유닛보다 느려집니다.",
					shortDesc = "약체화",
					stats = {
						chance = 0.14,
						atkReduction = 0.3,
						duration = 3,
						visualScale = 0.75
					}
				},
				{
					desc = "기본 공격 시 16% 확률로 적을 3초간 작아지게 만듭니다. 축소된 적은 {atk.png} -35%, {aspd.png}가 이 유닛보다 느려집니다.",
					shortDesc = "약체화",
					stats = {
						chance = 0.16,
						atkReduction = 0.35,
						duration = 3,
						visualScale = 0.75
					}
				},
				{
					desc = "기본 공격 시 20% 확률로 적을 3초간 작아지게 만듭니다. 축소된 적은 {atk.png} -40%, {aspd.png}가 이 유닛보다 느려집니다.",
					shortDesc = "약체화",
					stats = {
						chance = 0.2,
						atkReduction = 0.4,
						duration = 3,
						visualScale = 0.75
					}
				}
			}
		},
		enlarge = {
			condition = "피격시 15% 확률로",
			shortIcon = "src/sprites/icons/imprinticons/shortsicons/enlarge.png",
			tag = "buff",
			name = "거대화",
			id = "enlarge",
			shortDesc = "거대화",
			icon = "src/sprites/icons/imprinticons/03Enlarge.png",
			levels = {
				{
					desc = "피격 시 15% 확률로 3초 동안 거대화해 최대 {hp.png}이 30%, {atk.png}이 25% 증가한다.",
					shortDesc = "거대화",
					stats = {
						hpBoost = 0.3,
						chance = 0.15,
						duration = 3,
						atkBoost = 0.25
					}
				},
				{
					desc = "피격 시 15% 확률로 3.5초 동안 거대화해 최대 {hp.png}이 32%, {atk.png}이 27% 증가한다.",
					shortDesc = "거대화",
					stats = {
						hpBoost = 0.32,
						chance = 0.15,
						duration = 3.5,
						atkBoost = 0.27
					}
				},
				{
					desc = "피격 시 15% 확률로 4초 동안 거대화해 최대 {hp.png}이 35%, {atk.png}이 30% 증가한다.",
					shortDesc = "거대화",
					stats = {
						hpBoost = 0.35,
						chance = 0.15,
						duration = 4,
						atkBoost = 0.3
					}
				},
				{
					desc = "피격 시 15% 확률로 4.5초 동안 거대화해 최대 {hp.png}이 38%, {atk.png}이 33% 증가한다.",
					shortDesc = "거대화",
					stats = {
						hpBoost = 0.38,
						chance = 0.15,
						duration = 4.5,
						atkBoost = 0.33
					}
				},
				{
					desc = "피격 시 15% 확률로 5초 동안 거대화해 최대 {hp.png}이 40%, {atk.png}이 35% 증가한다.",
					shortDesc = "거대화",
					stats = {
						hpBoost = 0.4,
						chance = 0.15,
						duration = 5,
						atkBoost = 0.35
					}
				}
			}
		},
		execute = {
			condition = "기본 공격 시",
			shortIcon = "src/sprites/icons/imprinticons/shortsicons/execute.png",
			tag = "buff",
			name = "처형",
			id = "execute",
			shortDesc = "처형",
			icon = "src/sprites/icons/imprinticons/03Execute.png",
			levels = {
				{
					desc = "공격 적중 시 {hp.png}이 10% 이하인 적을 즉시 처치한다.",
					shortDesc = "처형",
					stats = {
						threshold = 0.1,
						icd = 1.5
					}
				},
				{
					desc = "공격 적중 시 {hp.png}이 12% 이하인 적을 즉시 처치한다.",
					shortDesc = "처형",
					stats = {
						threshold = 0.12,
						icd = 1.3
					}
				},
				{
					desc = "공격 적중 시 {hp.png}이 14% 이하인 적을 즉시 처치한다.",
					shortDesc = "처형",
					stats = {
						threshold = 0.14,
						icd = 1.1
					}
				},
				{
					desc = "공격 적중 시 {hp.png}이 16% 이하인 적을 즉시 처치한다.",
					shortDesc = "처형",
					stats = {
						threshold = 0.16,
						icd = 0.9
					}
				},
				{
					desc = "공격 적중 시 {hp.png}이 18% 이하인 적을 즉시 처치한다.",
					shortDesc = "처형",
					stats = {
						threshold = 0.18,
						icd = 0.7
					}
				}
			}
		},
		earthquake = {
			condition = "공격 시 12% 확률",
			shortIcon = "src/sprites/icons/imprinticons/shortsicons/earthquake.png",
			tag = "body",
			name = "지진",
			id = "earthquake",
			shortDesc = "전장붕괴",
			icon = "src/sprites/icons/imprinticons/04Earthquake.png",
			levels = {
				{
					desc = "공격 시 12% 확률로 전장 적 전체에게 {atk.png} 100% 피해와 기절을 준다.",
					shortDesc = "전장붕괴",
					stats = {
						chance = 0.12,
						stunDur = 0.8,
						icd = 7,
						damageMult = 1
					}
				},
				{
					desc = "공격 시 12% 확률로 전장 적 전체에게 {atk.png} 120% 피해와 기절을 준다.",
					shortDesc = "전장붕괴",
					stats = {
						chance = 0.12,
						stunDur = 0.8,
						icd = 7,
						damageMult = 1.2
					}
				},
				{
					desc = "공격 시 12% 확률로 전장 적 전체에게 {atk.png} 140% 피해와 기절을 준다.",
					shortDesc = "전장붕괴",
					stats = {
						chance = 0.12,
						stunDur = 0.8,
						icd = 6.5,
						damageMult = 1.4
					}
				},
				{
					desc = "공격 시 12% 확률로 전장 적 전체에게 {atk.png} 160% 피해와 기절을 준다.",
					shortDesc = "전장붕괴",
					stats = {
						chance = 0.12,
						stunDur = 0.8,
						icd = 6.5,
						damageMult = 1.6
					}
				},
				{
					desc = "공격 시 12% 확률로 전장 적 전체에게 {atk.png} 180% 피해와 기절을 준다.",
					shortDesc = "전장붕괴",
					stats = {
						chance = 0.12,
						stunDur = 0.8,
						icd = 6,
						damageMult = 1.8
					}
				}
			}
		},
		skyward_strike = {
			condition = "기본 공격 적중 시 12% 확률 (성공 후 6초 쉼)",
			shortIcon = "src/sprites/icons/imprinticons/shortsicons/launch.png",
			tag = "body",
			name = "띄워치기",
			id = "skyward_strike",
			shortDesc = "공중띄움",
			icon = "src/sprites/icons/imprinticons/04SkywardStrike.png",
			levels = {
				{
					desc = "공격 적중 시 12% 확률로 적을 0.8초 동안 공중에 띄운다. 떨어질 때 주변 적에게 {atk.png} 110% 피해를 준다.",
					shortDesc = "공중띄움",
					stats = {
						chance = 0.12,
						damageMult = 1.1,
						icd = 6,
						airDur = 0.8
					}
				},
				{
					desc = "공격 적중 시 12% 확률로 적을 0.9초 동안 공중에 띄운다. 떨어질 때 주변 적에게 {atk.png} 130% 피해를 준다.",
					shortDesc = "공중띄움",
					stats = {
						chance = 0.12,
						damageMult = 1.3,
						icd = 6,
						airDur = 0.9
					}
				},
				{
					desc = "공격 적중 시 12% 확률로 적을 1초 동안 공중에 띄운다. 떨어질 때 주변 적에게 {atk.png} 150% 피해를 준다.",
					shortDesc = "공중띄움",
					stats = {
						chance = 0.12,
						damageMult = 1.5,
						icd = 6,
						airDur = 1
					}
				},
				{
					desc = "공격 적중 시 12% 확률로 적을 1.1초 동안 공중에 띄운다. 떨어질 때 주변 적에게 {atk.png} 175% 피해를 준다.",
					shortDesc = "공중띄움",
					stats = {
						chance = 0.12,
						damageMult = 1.75,
						icd = 6,
						airDur = 1.1
					}
				},
				{
					desc = "공격 적중 시 12% 확률로 적을 1.2초 동안 공중에 띄운다. 떨어질 때 주변 적에게 {atk.png} 200% 피해를 준다.",
					shortDesc = "공중띄움",
					stats = {
						chance = 0.12,
						damageMult = 2,
						icd = 6,
						airDur = 1.2
					}
				}
			}
		},
		meteor = {
			condition = "기본 공격 시 10% 확률",
			tag = "spawn",
			name = "메테오",
			id = "meteor",
			shortDesc = "대재앙",
			icon = "src/sprites/icons/imprinticons/04Meteor.png",
			levels = {
				{
					desc = "기본 공격 시 10% 확률로 메테오를 떨어뜨려 주변 적 최대 3명에게 각각 {atk.png} 180% 피해를 줍니다. 자신의 최대 {hp.png}가 높을수록 운석과 폭발 범위가 커집니다.",
					shortDesc = "대재앙",
					stats = {
						chance = 0.1,
						icd = 6,
						damageMult = 1.8
					}
				},
				{
					desc = "기본 공격 시 10% 확률로 메테오를 떨어뜨려 주변 적 최대 3명에게 각각 {atk.png} 210% 피해를 줍니다. 자신의 최대 {hp.png}가 높을수록 운석과 폭발 범위가 커집니다.",
					shortDesc = "대재앙",
					stats = {
						chance = 0.1,
						icd = 6,
						damageMult = 2.1
					}
				},
				{
					desc = "기본 공격 시 10% 확률로 메테오를 떨어뜨려 주변 적 최대 3명에게 각각 {atk.png} 240% 피해를 줍니다. 자신의 최대 {hp.png}가 높을수록 운석과 폭발 범위가 커집니다.",
					shortDesc = "대재앙",
					stats = {
						chance = 0.1,
						icd = 6,
						damageMult = 2.4
					}
				},
				{
					desc = "기본 공격 시 10% 확률로 메테오를 떨어뜨려 주변 적 최대 3명에게 각각 {atk.png} 270% 피해를 줍니다. 자신의 최대 {hp.png}가 높을수록 운석과 폭발 범위가 커집니다.",
					shortDesc = "대재앙",
					stats = {
						chance = 0.1,
						icd = 6,
						damageMult = 2.7
					}
				},
				{
					desc = "기본 공격 시 10% 확률로 메테오를 떨어뜨려 주변 적 최대 3명에게 각각 {atk.png} 300% 피해를 줍니다. 자신의 최대 {hp.png}가 높을수록 운석과 폭발 범위가 커집니다.",
					shortDesc = "대재앙",
					stats = {
						chance = 0.1,
						icd = 6,
						damageMult = 3
					}
				}
			}
		},
		shadow_clone = {
			condition = "상시 (전투 시)",
			tag = "spawn",
			name = "분신술",
			id = "shadow_clone",
			shortDesc = "그림자분신",
			icon = "src/sprites/icons/imprinticons/04ShadowClone.png",
			levels = {
				{
					desc = "유닛의 {hp.png} 55%, {atk.png} 70%인 분신을 8초 동안 소환해 함께 싸운다. 분신이 사라지면 2초 후 다시 소환된다",
					shortDesc = "그림자분신",
					stats = {
						respawn = 2,
						atkFrac = 0.7,
						hpFrac = 0.55,
						dur = 8
					}
				},
				{
					desc = "유닛의 {hp.png} 60%, {atk.png} 75%인 분신을 8초 동안 소환해 함께 싸운다. 분신이 사라지면 2초 후 다시 소환된다",
					shortDesc = "그림자분신",
					stats = {
						respawn = 2,
						atkFrac = 0.75,
						hpFrac = 0.6,
						dur = 8
					}
				},
				{
					desc = "유닛의 {hp.png} 65%, {atk.png} 80%인 분신을 8초 동안 소환해 함께 싸운다. 분신이 사라지면 2초 후 다시 소환된다",
					shortDesc = "그림자분신",
					stats = {
						respawn = 2,
						atkFrac = 0.8,
						hpFrac = 0.65,
						dur = 8
					}
				},
				{
					desc = "유닛의 {hp.png} 70%, {atk.png} 85%인 분신을 8초 동안 소환해 함께 싸운다. 분신이 사라지면 2초 후 다시 소환된다",
					shortDesc = "그림자분신",
					stats = {
						respawn = 2,
						atkFrac = 0.85,
						hpFrac = 0.7,
						dur = 8
					}
				},
				{
					desc = "유닛의 {hp.png} 75%, {atk.png} 90%인 분신을 8초 동안 소환해 함께 싸운다. 분신이 사라지면 2초 후 다시 소환된다",
					shortDesc = "그림자분신",
					stats = {
						respawn = 2,
						atkFrac = 0.9,
						hpFrac = 0.75,
						dur = 8
					}
				}
			}
		},
		soul_split = {
			condition = "기본 공격 적중 시",
			shortIcon = "src/sprites/icons/imprinticons/shortsicons/soul.png",
			tag = "spawn",
			name = "영혼 분리",
			id = "soul_split",
			shortDesc = "영혼분리",
			icon = "src/sprites/icons/imprinticons/04SoulSplit.png",
			levels = {
				{
					desc = "기본 공격 적중 시 적의 영혼을 3초 동안 몸 밖으로 끄집어낸다. 영혼이 받는 피해는 본체에도 그대로 전달된다.",
					shortDesc = "영혼분리",
					stats = {
						duration = 3,
						icd = 8
					}
				},
				{
					desc = "기본 공격 적중 시 적의 영혼을 3.5초 동안 몸 밖으로 끄집어낸다. 영혼이 받는 피해는 본체에도 그대로 전달된다.",
					shortDesc = "영혼분리",
					stats = {
						duration = 3.5,
						icd = 8
					}
				},
				{
					desc = "기본 공격 적중 시 적의 영혼을 4초 동안 몸 밖으로 끄집어낸다. 영혼이 받는 피해는 본체에도 그대로 전달된다.",
					shortDesc = "영혼분리",
					stats = {
						duration = 4,
						icd = 8
					}
				},
				{
					desc = "기본 공격 적중 시 적의 영혼을 4.5초 동안 몸 밖으로 끄집어낸다. 영혼이 받는 피해는 본체에도 그대로 전달된다.",
					shortDesc = "영혼분리",
					stats = {
						duration = 4.5,
						icd = 8
					}
				},
				{
					desc = "기본 공격 적중 시 적의 영혼을 5초 동안 몸 밖으로 끄집어낸다. 영혼이 받는 피해는 본체에도 그대로 전달된다.",
					shortDesc = "영혼분리",
					stats = {
						duration = 5,
						icd = 8
					}
				}
			}
		},
		revival = {
			condition = "사망 시",
			shortIcon = "src/sprites/icons/imprinticons/shortsicons/cross.png",
			tag = "buff",
			name = "부활",
			id = "revival",
			shortDesc = "전장복귀",
			icon = "src/sprites/icons/imprinticons/04Revival.png",
			levels = {
				{
					desc = "사망 시 한 번 부활한다. {hp.png} 40%로 되살아나며 {atk.png} +20% (8초)",
					shortDesc = "전장복귀",
					stats = {
						duration = 8,
						hpFrac = 0.4,
						atkBoost = 0.2
					}
				},
				{
					desc = "사망 시 한 번 부활한다. {hp.png} 50%로 되살아나며 {atk.png} +25% (10초)",
					shortDesc = "전장복귀",
					stats = {
						duration = 10,
						hpFrac = 0.5,
						atkBoost = 0.25
					}
				},
				{
					desc = "사망 시 한 번 부활한다. {hp.png} 60%로 되살아나며 {atk.png} +30% (12초)",
					shortDesc = "전장복귀",
					stats = {
						duration = 12,
						hpFrac = 0.6,
						atkBoost = 0.3
					}
				},
				{
					desc = "사망 시 한 번 부활한다. {hp.png} 70%로 되살아나며 {atk.png} +35% (14초)",
					shortDesc = "전장복귀",
					stats = {
						duration = 14,
						hpFrac = 0.7,
						atkBoost = 0.35
					}
				},
				{
					desc = "사망 시 한 번 부활한다. {hp.png} 80%로 되살아나며 {atk.png} +40% (16초)",
					shortDesc = "전장복귀",
					stats = {
						duration = 16,
						hpFrac = 0.8,
						atkBoost = 0.4
					}
				}
			}
		},
		majesty = {
			condition = "상시 (생존 시)",
			shortIcon = "src/sprites/icons/imprinticons/shortsicons/angry.png",
			tag = "debuff",
			name = "위엄",
			id = "majesty",
			shortDesc = "적 약화",
			icon = "src/sprites/icons/imprinticons/05Majesty.png",
			levels = {
				{
					desc = "존재만으로 모든 적의 {atk.png} -12%, 최대 {hp.png} -15% 감소",
					shortDesc = "적 약화",
					stats = {
						atkDebuff = 0.12,
						hpDebuff = 0.15
					}
				},
				{
					desc = "존재만으로 모든 적의 {atk.png} -20%, 최대 {hp.png} -23% 감소",
					shortDesc = "적 약화",
					stats = {
						atkDebuff = 0.2,
						hpDebuff = 0.23
					}
				},
				{
					desc = "존재만으로 모든 적의 {atk.png} -27%, 최대 {hp.png} -30% 감소",
					shortDesc = "적 약화",
					stats = {
						atkDebuff = 0.27,
						hpDebuff = 0.3
					}
				},
				{
					desc = "존재만으로 모든 적의 {atk.png} -35%, 최대 {hp.png} -38% 감소",
					shortDesc = "적 약화",
					stats = {
						atkDebuff = 0.35,
						hpDebuff = 0.38
					}
				},
				{
					desc = "존재만으로 모든 적의 {atk.png} -42%, 최대 {hp.png} -45% 감소",
					shortDesc = "적 약화",
					stats = {
						atkDebuff = 0.42,
						hpDebuff = 0.45
					}
				}
			}
		},
		ruin = {
			condition = "상시",
			shortIcon = "src/sprites/icons/imprinticons/shortsicons/eye.png",
			tag = "buff",
			name = "섬멸",
			id = "ruin",
			shortDesc = "지속압살",
			icon = "src/sprites/icons/imprinticons/05Ruin.png",
			levels = {
				{
					desc = "존재만으로 모든 적이 1초마다 해당 유닛 {atk.png}의 6% 지속 피해를 받는다.",
					shortDesc = "지속압살",
					stats = {
						dotRatio = 0.06
					}
				},
				{
					desc = "존재만으로 모든 적이 1초마다 해당 유닛 {atk.png}의 9% 지속 피해를 받는다.",
					shortDesc = "지속압살",
					stats = {
						dotRatio = 0.09
					}
				},
				{
					desc = "존재만으로 모든 적이 1초마다 해당 유닛 {atk.png}의 12% 지속 피해를 받는다.",
					shortDesc = "지속압살",
					stats = {
						dotRatio = 0.12
					}
				},
				{
					desc = "존재만으로 모든 적이 1초마다 해당 유닛 {atk.png}의 16% 지속 피해를 받는다.",
					shortDesc = "지속압살",
					stats = {
						dotRatio = 0.16
					}
				},
				{
					desc = "존재만으로 모든 적이 1초마다 해당 유닛 {atk.png}의 20% 지속 피해를 받는다.",
					shortDesc = "지속압살",
					stats = {
						dotRatio = 0.2
					}
				}
			}
		},
		colossus_descent = {
			condition = "상시",
			shortIcon = "src/sprites/icons/imprinticons/shortsicons/golem.png",
			tag = "spawn",
			name = "거신강림",
			id = "colossus_descent",
			shortDesc = "거신소환",
			icon = "src/sprites/icons/imprinticons/05ColossusDescent.png",
			levels = {
				{
					desc = "유닛의 {hp.png} 200%, {atk.png} 40%인 거신을 소환한다.",
					shortDesc = "거신소환",
					stats = {
						respawn = 3,
						atkFrac = 0.4,
						hpFrac = 2,
						knockback = 20,
						skillTargets = 5,
						skillEvery = 5,
						stun = 0,
						skillDmg = 1
					}
				},
				{
					desc = "유닛의 {hp.png} 240%, {atk.png} 50%인 거신을 소환한다.",
					shortDesc = "거신소환",
					stats = {
						respawn = 3,
						atkFrac = 0.5,
						hpFrac = 2.4,
						knockback = 22,
						skillTargets = 5,
						skillEvery = 5,
						stun = 0,
						skillDmg = 1.4
					}
				},
				{
					desc = "유닛의 {hp.png} 300%, {atk.png} 60%인 거신을 소환한다. 거신이 넉백후 적을 0.4초 기절 시킨다",
					shortDesc = "거신소환",
					stats = {
						respawn = 3,
						atkFrac = 0.6,
						hpFrac = 3,
						knockback = 25,
						skillTargets = 5,
						skillEvery = 5,
						stun = 0.4,
						skillDmg = 2
					}
				},
				{
					desc = "유닛의 {hp.png} 340%, {atk.png} 75%인 거신을 소환한다. 거신이 넉백후 적을 0.6초 기절 시킨다",
					shortDesc = "거신소환",
					stats = {
						respawn = 3,
						atkFrac = 0.75,
						hpFrac = 3.4,
						knockback = 28,
						skillTargets = 5,
						skillEvery = 5,
						stun = 0.6,
						skillDmg = 2.4
					}
				},
				{
					desc = "유닛의 {hp.png} 400%, {atk.png} 90%인 거신을 소환한다. 거신이 넉백후 적을 0.8초 기절 시킨다",
					shortDesc = "거신소환",
					stats = {
						respawn = 3,
						atkFrac = 0.9,
						hpFrac = 4,
						knockback = 32,
						skillTargets = 5,
						skillEvery = 5,
						stun = 0.8,
						skillDmg = 3
					}
				}
			}
		},
		overlord = {
			condition = "적 처치 후",
			shortIcon = "src/sprites/icons/imprinticons/shortsicons/fear.png",
			tag = "spawn",
			name = "군주",
			id = "overlord",
			shortDesc = "그림자 군주",
			icon = "src/sprites/icons/imprinticons/05Overlord.png",
			levels = {
				{
					desc = "직접 처치한 적을 최대 2명 부하로 만든다. 보스 부하는 다음 보스전까지만 따른다",
					shortDesc = "그림자 군주",
					stats = {
						pwrMul = 1,
						maxFollowers = 2
					}
				},
				{
					desc = "직접 처치한 적을 최대 3명 부하로 만든다. 보스 부하는 다음 보스전까지만 따른다",
					shortDesc = "그림자 군주",
					stats = {
						pwrMul = 1,
						maxFollowers = 3
					}
				},
				{
					desc = "직접 처치한 적을 최대 4명 부하로 만든다. 보스 부하는 다음 보스전까지만 따른다",
					shortDesc = "그림자 군주",
					stats = {
						pwrMul = 1,
						maxFollowers = 4
					}
				},
				{
					desc = "직접 처치한 적을 최대 4명 부하로 만들고 부하의 {hp.png}과 {atk.png}이 25% 증가한다. 보스 부하는 강해지지 않으며 다음 보스전까지만 따른다",
					shortDesc = "그림자 군주",
					stats = {
						pwrMul = 1.25,
						maxFollowers = 4
					}
				},
				{
					desc = "직접 처치한 적을 최대 4명 부하로 만들고 부하의 {hp.png}과 {atk.png}이 50% 증가한다. 보스 부하는 강해지지 않으며 다음 보스전까지만 따른다",
					shortDesc = "그림자 군주",
					stats = {
						pwrMul = 1.5,
						maxFollowers = 4
					}
				}
			}
		},
		undying_soul = {
			condition = "사망 시",
			shortIcon = "src/sprites/icons/imprinticons/shortsicons/holy.png",
			tag = "buff",
			name = "불사혼",
			id = "undying_soul",
			shortDesc = "사후전투",
			icon = "src/sprites/icons/imprinticons/05UndyingSoul.png",
			levels = {
				{
					desc = "사망 시, {atk.png} 40%의 불사혼 상태로 전투에 남는다",
					shortDesc = "사후전투",
					stats = {
						atkFrac = 0.4
					}
				},
				{
					desc = "사망 시, {atk.png} 50%의 불사혼 상태로 전투에 남는다",
					shortDesc = "사후전투",
					stats = {
						atkFrac = 0.5
					}
				},
				{
					desc = "사망 시, {atk.png} 60%의 불사혼 상태로 전투에 남는다",
					shortDesc = "사후전투",
					stats = {
						atkFrac = 0.6
					}
				},
				{
					desc = "사망 시, {atk.png} 70%의 불사혼 상태로 전투에 남는다",
					shortDesc = "사후전투",
					stats = {
						atkFrac = 0.7
					}
				},
				{
					desc = "사망 시, {atk.png} 80%의 불사혼 상태로 전투에 남는다",
					shortDesc = "사후전투",
					stats = {
						atkFrac = 0.8
					}
				}
			}
		},
		timeless = {
			condition = "공격 시 8% 확률로",
			shortIcon = "src/sprites/icons/imprinticons/shortsicons/hourglass.png",
			tag = "buff",
			name = "타임리스",
			id = "timeless",
			shortDesc = "시간정지",
			icon = "src/sprites/icons/imprinticons/05Timeless.png",
			levels = {
				{
					desc = "공격 시 8% 확률로 3초동안 시간을 정지 시킨다",
					shortDesc = "시간정지",
					stats = {
						chance = 0.08,
						icd = 8,
						duration = 3
					}
				},
				{
					desc = "공격 시 10% 확률로 3.5초동안 시간을 정지 시킨다",
					shortDesc = "시간정지",
					stats = {
						chance = 0.1,
						icd = 8,
						duration = 3.5
					}
				},
				{
					desc = "공격 시 12% 확률로 4초동안 시간을 정지 시킨다",
					shortDesc = "시간정지",
					stats = {
						chance = 0.12,
						icd = 8,
						duration = 4
					}
				},
				{
					desc = "공격 시 15% 확률로 5초동안 시간을 정지 시킨다",
					shortDesc = "시간정지",
					stats = {
						chance = 0.15,
						icd = 8,
						duration = 5
					}
				},
				{
					desc = "공격 시 18% 확률로 6초동안 시간을 정지 시킨다",
					shortDesc = "시간정지",
					stats = {
						chance = 0.18,
						icd = 8,
						duration = 6
					}
				}
			}
		},
		amplify = {
			condition = "스킬 발동 시",
			shortIcon = "src/sprites/icons/imprinticons/shortsicons/skillsizeupgrade.png",
			tag = "buff",
			name = "증폭 (스킬)",
			id = "amplify",
			shortDesc = "범위증가",
			icon = "src/sprites/icons/imprinticons/01Amplify.png",
			levels = {
				{
					desc = "스킬 크기 30% 증가",
					shortDesc = "범위증가",
					stats = {
						skillRangeMult = 1.3
					}
				},
				{
					desc = "스킬 크기 35% 증가",
					shortDesc = "범위증가",
					stats = {
						skillRangeMult = 1.35
					}
				},
				{
					desc = "스킬 크기 40% 증가",
					shortDesc = "범위증가",
					stats = {
						skillRangeMult = 1.4
					}
				},
				{
					desc = "스킬 크기 45% 증가",
					shortDesc = "범위증가",
					stats = {
						skillRangeMult = 1.45
					}
				},
				{
					desc = "스킬 크기 50% 증가",
					shortDesc = "범위증가",
					stats = {
						skillRangeMult = 1.5
					}
				}
			}
		}
	}
}
M.power = {
	alpha = 0.6,
	aspdTau = 0.08,
	betaASPD = 1.1,
	betaAtk = 0.7,
	beta = 0.8,
	baseline = {
		ASPD0 = 1.5,
		ATK0 = 9,
		HP0 = 70
	},
	skill = {
		utilityWeight = 0.75,
		expectedSecondaryTargetRate = 0.45,
		encounterHorizon = 12,
		maxUtilityRatio = 0.45
	},
	absorb = {
		gaugePerPower = 0.0045,
		aspdPerPower = 0.035,
		atkPerPower = 0.09,
		hpPerPower = 0.3,
		equalize = {
			powerPerPower = 0.6,
			enabled = true,
			bonusByVictim = {}
		}
	}
}
M.evolution = {
	absorbGrowthVersion = 4,
	maxTierBonus = 1.25,
	rankThresholds = {
		normal = {
			[2] = 5,
			[3] = 12
		},
		special = {
			[2] = 8,
			[3] = 18
		},
		advanced = {
			[2] = 6,
			[3] = 14
		},
		rare = {
			[2] = 8,
			[3] = 18
		},
		legendary = {
			[2] = 10,
			[3] = 20
		},
		prism = {
			[2] = 16,
			[3] = 28
		}
	},
	maxRankByGrade = {
		prism = 3,
		legendary = 3,
		rare = 3,
		advanced = 3,
		special = 3,
		normal = 3
	},
	baseDeltaPWR = {
		base = 58,
		scaleByAbsorber = 0.12
	},
	aspdGrowth = {
		displayDeltaMul = 8,
		internalScale = 0.35,
		maxDeltaRel = 0.35,
		maxDeltaPerAbsorb = 1.2
	},
	absorbGrowthEfficiency = {
		{
			maxLevel = 30,
			ratio = 1
		},
		{
			ratio = 0.5,
			maxLevel = math.huge
		}
	},
	absorbAspdEfficiency = {
		{
			maxLevel = 30,
			ratio = 1
		},
		{
			maxLevel = 200,
			ratio = 0.5
		},
		{
			ratio = 0.1,
			maxLevel = math.huge
		}
	},
	effectiveAbsorbLevels = function(a1, a2)
		local v1 = 1
		local total = 0

		for i, item in ipairs(a2) do
			local maxLevel = item.maxLevel

			total = total + math.max(0, math.min(a1, maxLevel) - v1) * item.ratio
			v1 = maxLevel

			if a1 <= v1 then
				break
			end
		end

		return total
	end,
	getAbsorbLvMultipliers = function(a1, a2)
		local v1 = math.max(0, math.floor(tonumber(a1 or 0) or 0)) + 1
		local evolution = M.evolution
		local v2 = evolution.effectiveAbsorbLevels(v1, evolution.absorbGrowthEfficiency)
		local v3 = evolution.effectiveAbsorbLevels(v1, evolution.absorbAspdEfficiency)

		return {
			atk = 1 + 0.01 * v2,
			aspd = 1 + 0.005 * v3,
			hp = 1 + 0.015 * v2
		}
	end,
	rebaseLegacyAbsorbStats = function(a1)
		if not a1 or not a1.stats or (tonumber(a1._absorbGrowthVersion) or 0) >= M.evolution.absorbGrowthVersion then
			return
		end

		local absorbLV = math.max(1, math.floor(tonumber(a1._absorbLvApplied or a1.absorbLV or 1) or 1))
		local v1 = absorbLV - 1

		if tonumber(a1._absorbGrowthVersion) == 1 then
			local v2 = 1

			v1 = 0

			for i, item in ipairs({
				{
					5,
					1
				},
				{
					10,
					0.8
				},
				{
					15,
					0.6
				},
				{
					20,
					0.45
				},
				{
					30,
					0.3
				},
				{
					math.huge,
					0.2
				}
			}) do
				v1 = v1 + math.max(0, math.min(absorbLV, item[1]) - v2) * item[2]
				v2 = item[1]

				if absorbLV <= v2 then
					break
				end
			end
		end

		if tonumber(a1._absorbGrowthVersion) == 3 then
			v1 = M.evolution.effectiveAbsorbLevels(absorbLV, M.evolution.absorbGrowthEfficiency)
		end

		if tonumber(a1._absorbGrowthVersion) == 2 then
			local grade = M.evolution.rankThresholds[a1.grade or "normal"] or M.evolution.rankThresholds.normal
			local v3 = 1

			v1 = 0

			for j, item2 in ipairs({
				{
					grade[3],
					1
				},
				{
					30,
					0.8
				},
				{
					45,
					1
				},
				{
					60,
					0.6
				},
				{
					100,
					0.8
				},
				{
					math.huge,
					0.5
				}
			}) do
				v1 = v1 + math.max(0, math.min(absorbLV, item2[1]) - v3) * item2[2]
				v3 = item2[1]

				if absorbLV <= v3 then
					break
				end
			end
		end

		local v4 = M.evolution.getAbsorbLvMultipliers(absorbLV - 1, a1.grade)

		a1.stats.hp = math.max(1, math.floor((a1.stats.hp or 1) * v4.hp / (1 + 0.015 * v1) + 0.5))
		a1.stats.atk = math.max(0, (a1.stats.atk or 0) * v4.atk / (1 + 0.01 * v1))
		a1.stats.aspd = math.max(0.05, (a1.stats.aspd or 0.05) * v4.aspd / (1 + 0.005 * v1))
		a1._absorbGrowthVersion = M.evolution.absorbGrowthVersion
	end,
	classBonus = {
		W = 0.35,
		A = 0.35,
		S = 0.3
	},
	rankMultipliers = {
		normal = {
			1,
			2.2,
			4.8
		},
		special = {
			1,
			3.1,
			7.2
		},
		advanced = {
			1,
			2.7,
			6
		},
		rare = {
			1,
			3.1,
			7.2
		},
		legendary = {
			1,
			3.6,
			9.5
		},
		prism = {
			1,
			4.2,
			12.8
		}
	},
	maxTier = {
		rates = {
			W = {
				hp = 0.05
			},
			S = {
				atk = 0.04
			},
			A = {
				aspd = 0.03
			}
		},
		mins = {
			hp = 6,
			atk = 3,
			aspd = 0.1
		}
	}
}
M.economy = {
	spins = {
		paidStartCost = 100,
		freePerWave = 3,
		refundOnFail = 0,
		paidMaxPerWave = 3,
		paidCostStep = 50
	},
	absorb = {
		rewardByRank = {}
	},
	wave = {
		fastClearTime = 20,
		fastClearBonusMax = 20,
		baseClear = 100,
		condolenceOnFail = 10,
		survivalBonusMax = 10
	}
}
M.slot = {
	forceWinProb = 0,
	winSuppressProb = 0,
	winTiers = {
		{
			lines = 5,
			key = "jackpot",
			labelEn = "Jackpot!",
			labelKo = "잭팟!"
		},
		{
			lines = 4,
			key = "overdrive",
			labelEn = "Overdrive!",
			labelKo = "폭주!"
		},
		{
			lines = 3,
			key = "burst",
			labelEn = "Burst!",
			labelKo = "폭발!"
		}
	},
	symbolWeights = {
		S = 0.2,
		A = 0.2,
		W = 0.2,
		M = 0.15,
		D = 0.1,
		H = 0.15
	}
}
M.hiddenLuck = {
	debtMax = 3,
	debtMin = -3,
	naturalWinProbability = 0.2274,
	debugLogs = false,
	early = {
		[2] = {
			maxPermanentUnits = 1,
			chances = {
				nil,
				nil,
				0.25,
				0.6,
				1
			}
		},
		[3] = {
			maxPermanentUnits = 2,
			chances = {
				nil,
				nil,
				nil,
				0.2,
				0.55,
				1
			}
		}
	},
	streak = {
		minWave = 4,
		certainAt = 8,
		chances = {
			nil,
			nil,
			nil,
			0.15,
			0.3,
			0.5,
			0.75
		}
	},
	round = {
		fromSpin = 3,
		chances = {
			nil,
			0.7,
			0.7,
			0.7,
			0.7,
			0.45,
			0.2
		}
	},
	roundEndless = {
		chance = 0.45,
		fromWave = 8
	},
	grade = {
		legendary = {
			step = 0.005,
			start = {
				80,
				70,
				60
			}
		},
		rare = {
			cap = 0.4,
			step = 0.02,
			start = 20
		}
	}
}
M.unitGrades = {
	order = {
		"normal",
		"advanced",
		"rare",
		"legendary",
		"prism"
	},
	probabilities = {
		prism = 0,
		legendary = 0,
		rare = 0,
		advanced = 0,
		special = 0,
		normal = 1
	},
	labels = {
		prism = "프리즘",
		legendary = "전설",
		rare = "희귀",
		advanced = "고급",
		special = "특수",
		normal = "일반"
	},
	colors = {
		normal = {
			1,
			1,
			1,
			1
		},
		special = {
			0.9411764705882353,
			0.30980392156862746,
			0.8470588235294118,
			1
		},
		advanced = {
			0.6,
			0.85,
			0.65,
			1
		},
		rare = {
			0.6,
			0.75,
			1,
			1
		},
		legendary = {
			0.9215686274509803,
			0.5725490196078431,
			0.16862745098039217,
			1
		},
		prism = {
			0.8,
			0.4,
			1,
			1
		}
	}
}

return M
