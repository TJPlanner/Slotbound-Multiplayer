if jit then
	jit.off(true, true)
end

local M = {}
local Skill = require("src.data.skill")
local Faction = require("src.data.faction")

M.waveMessages = {
	"균형이 흔들린다",
	"흐름이 변하고 있다",
	"새로운 회로가 열렸다",
	"기운이 응축된다",
	"형태가 바뀌기 시작한다",
	"기운이 응축된다",
	"조용한 진동이 퍼진다",
	"빛의 결이 달라졌다",
	"다른 층위가 감지된다",
	"정지된 파동이 깨어난다",
	"계산되지 않은 변화가 다가온다",
	"고요 속에 진동이 남는다",
	"공기가 흔들린다",
	"새로운 패턴이 떠오른다"
}

function M.getWaveMessage(index, lang)
	if not M.waveMessages or not M.waveMessages[index] then
		return nil
	end

	return require("src.data.language").getText("core_wave_message." .. index, lang or _G.currentGameLang or "ko")
end

function M.getRandomWaveMessage(_unused, lang)
	local waveMessages = M.waveMessages or {}

	if not waveMessages or #waveMessages == 0 then
		return nil
	end

	local roll = love.math.random(1, #waveMessages)

	return M.getWaveMessage(roll, lang), roll
end

-- 判定单位吸收晋升主轴（HP/ATK/ASPD）：优先满足阈值或最高计数，平局按最近吸收/本源符号裁决
function M.resolveDominantAxis(unit)
	if not unit then
		return "hp"
	end

	local HP_count = unit.HP_count or 0
	local ATK_count = unit.ATK_count or 0
	local ASPD_count = unit.ASPD_count or 0
	local dominantThreshold = 2
	local rawAxes = {}

	if dominantThreshold <= HP_count or ATK_count <= HP_count and ASPD_count <= HP_count then
		table.insert(rawAxes, "hp")
	end

	if dominantThreshold <= ATK_count or HP_count <= ATK_count and ASPD_count <= ATK_count then
		table.insert(rawAxes, "atk")
	end

	if dominantThreshold <= ASPD_count or HP_count <= ASPD_count and ATK_count <= ASPD_count then
		table.insert(rawAxes, "aspd")
	end

	local seen = {}
	local uniqueAxes = {}

	for i, item in ipairs(rawAxes) do
		if not seen[item] then
			seen[item] = true

			table.insert(uniqueAxes, item)
		end
	end

	local axisCandidates = uniqueAxes

	if #axisCandidates == 1 then
		return axisCandidates[1]
	end

	local function symbolToAxis(symbol)
		if symbol == "W" then
			return "hp"
		elseif symbol == "S" then
			return "atk"
		elseif symbol == "A" then
			return "aspd"
		end

		return nil
	end

	local lastAbsorbAxis = symbolToAxis(unit.lastAbsorbType)

	if lastAbsorbAxis then
		for j, item2 in ipairs(axisCandidates) do
			if item2 == lastAbsorbAxis then
				return item2
			end
		end
	end

	local baseSymAxis = symbolToAxis(unit.sym)

	if baseSymAxis then
		for k, item3 in ipairs(axisCandidates) do
			if item3 == baseSymAxis then
				return item3
			end
		end
	end

	return axisCandidates[love.math.random(1, #axisCandidates)]
end

-- 根据晋升主轴构建骑士职业进化候选池（基础晋升 + 进阶暗/圣/焰/死神/骸骨骑士）
function M.buildKnightOptionsForAxis(axis)
	local baseByAxis = {
		hp = {
			id = "MiniSwordMan03",
			name = "기사"
		},
		atk = {
			id = "공허기사",
			name = "공허기사"
		},
		aspd = {
			id = "엘프기사",
			name = "엘프기사"
		}
	}
	local extraByAxis = {
		hp = {
			{
				id = "암기사",
				name = "암기사"
			},
			{
				id = "성기사",
				name = "성기사"
			}
		},
		atk = {
			{
				id = "화염기사",
				name = "화염기사"
			},
			{
				id = "사신기사",
				name = "사신기사"
			}
		},
		aspd = {
			{
				id = "해골 투사",
				name = "해골 투사"
			},
			{
				id = "야수기사",
				name = "야수기사"
			}
		}
	}
	local v3 = {
		{
			id = "MiniSwordMan03",
			name = "기사"
		},
		{
			id = "암기사",
			name = "암기사"
		},
		{
			id = "성기사",
			name = "성기사"
		},
		{
			id = "공허기사",
			name = "공허기사"
		},
		{
			id = "화염기사",
			name = "화염기사"
		},
		{
			id = "사신기사",
			name = "사신기사"
		},
		{
			id = "엘프기사",
			name = "엘프기사"
		},
		{
			id = "해골 투사",
			name = "해골 투사"
		},
		{
			id = "야수기사",
			name = "야수기사"
		}
	}
	local v4, v5 = baseByAxis[axis] or baseByAxis.hp, extraByAxis[axis] or extraByAxis.hp
	local v6 = v5[love.math.random(1, #v5)]
	local list = {}

	local function fn1(a1)
		return a1.id ~= v4.id and a1.id ~= v6.id
	end

	for i, item in ipairs(v3) do
		if fn1(item) then
			table.insert(list, item)
		end
	end

	local v7 = list[love.math.random(1, #list)]

	return {
		v4,
		v6,
		v7
	}
end

function M.getPromotionOptions(unit, a1)
	if not unit then
		return nil
	end

	local function fn1(a2)
		if not a2 then
			return a2
		end

		if a2.skillIcon and a2.skillIcon ~= "" then
			return a2
		end

		local skillsForUnit = Skill.getSkillsForUnit({
			subclass = a2.id,
			subclassKey = a2.asset or a2.id,
			subclassName = a2.name,
			id = a2.id,
			name = a2.name
		})

		if skillsForUnit and skillsForUnit[1] and skillsForUnit[1].icon then
			a2.skillIcon = skillsForUnit[1].icon
		end

		return a2
	end

	local function fn2(a2)
		for i20, item22 in ipairs(a2) do
			fn1(item22)

			item22.faction = Faction.getForChoice(item22, a1)
		end

		return a2
	end

	if (unit.sym == "Joker" or unit.sym == "J") and a1 == 3 then
		local isTrickster = unit.subclass == "Trickster" or unit.subclassName == "트릭스터" or unit.subclassKey == "Trickster"
		local isFerretTamer = unit.subclass == "FerretTamer" or unit.subclassName == "페럿 조련사" or unit.subclassKey == "FerretTamer"

		if isTrickster then
			return fn2({
				{
					classType = "지원형",
					name = "환술사",
					id = "Illusionist",
					asset = "Illusionist",
					statArrows = {
						hp = 3,
						aspd = 0,
						atk = 3,
						distance = 1
					}
				}
			})
		elseif isFerretTamer then
			return fn2({
				{
					classType = "소환형",
					name = "서커스 단장",
					id = "Ringmaster",
					asset = "Ringmaster",
					statArrows = {
						hp = 3,
						aspd = 0,
						atk = 2,
						distance = 0
					}
				}
			})
		end

		return nil
	end

	if (unit.sym == "Joker" or unit.sym == "J") and a1 == 2 then
		return fn2({
			{
				classType = "지원형",
				name = "트릭스터",
				id = "Trickster",
				asset = "Trickster",
				statArrows = {
					hp = 2,
					aspd = -1,
					atk = 2,
					distance = 1
				}
			},
			{
				classType = "소환형",
				name = "페럿 조련사",
				id = "FerretTamer",
				asset = "FerretTamer",
				statArrows = {
					hp = 3,
					aspd = 0,
					atk = 1,
					distance = 0
				}
			}
		})
	end

	if unit.sym == "W" then
		if a1 == 5 then
			local isSubclassMatch = unit.subclass == "드루이드" or unit.subclassName == "드루이드" or unit.subclassKey == "드루이드"
			local isSubclassMatch2 = unit.subclass == "암검사" or unit.subclassName == "암검사" or unit.subclassKey == "암검사"
			local isSubclassMatch3 = unit.subclass == "마검사" or unit.subclassName == "마검사" or unit.subclassKey == "마검사"

			if isSubclassMatch or isSubclassMatch2 or isSubclassMatch3 then
				return fn2({
					{
						id = "마그누스",
						asset = "마그누스",
						name = "마그누스"
					}
				})
			end
		end

		if a1 == 4 then
			local isMiniSwordMan03 = unit.subclass == "MiniSwordMan03" or unit.subclassName == "기사" or unit.subclassKey == "MiniSwordMan03"
			local isSubclassMatch4 = unit.subclass == "성기사" or unit.subclassName == "성기사" or unit.subclassKey == "성기사"
			local isSubclassMatch5 = unit.subclass == "엘프기사" or unit.subclassName == "엘프기사" or unit.subclassKey == "엘프기사"
			local isSubclassMatch6 = unit.subclass == "해골 투사" or unit.subclassName == "해골 투사" or unit.subclassKey == "해골 투사" or unit.subclass == "해골기사" or unit.subclassName == "해골기사" or unit.subclassKey == "해골기사"

			if isMiniSwordMan03 then
				return fn2({
					{
						id = "플레어",
						asset = "플레어",
						name = "플레어"
					}
				})
			elseif isSubclassMatch4 then
				return fn2({
					{
						skillDesc = "3초마다 모든 아군에게 2초간 받는 피해 20% 감소 보호막 부여",
						name = "팔라딘",
						id = "팔라딘",
						asset = "팔라딘",
						skillName = "천상의 보호"
					},
					{
						skillDesc = "공격 시 20% 확률로 준 피해의 50%만큼 광역 피해",
						name = "레버넌트",
						id = "레버넌트",
						asset = "레버넌트",
						skillName = "심연의 복수"
					}
				})
			elseif isSubclassMatch5 then
				return fn2({
					{
						skillDesc = "공격 시 25% 확률로 대상을 관통하는 검기 발사",
						name = "드루이드",
						id = "드루이드",
						asset = "드루이드",
						skillName = "바람의 상처"
					}
				})
			elseif isSubclassMatch6 then
				return fn2({
					{
						classType = "균형형",
						skillDesc = "3초마다 주변 적들에게 ATK 60% 피해를 입히고 1초간 둔화시킵니다",
						name = "마검사",
						id = "마검사",
						asset = "마검사",
						skillName = "공포의 시선",
						statArrows = {
							hp = 3,
							aspd = 1,
							atk = 3,
							distance = 0
						}
					},
					{
						classType = "치명형",
						skillDesc = "공격 시 15% 확률로 대상을 1.5초간 침묵 상태로 만듭니다",
						name = "암검사",
						id = "암검사",
						asset = "암검사",
						skillName = "어둠의 침묵",
						statArrows = {
							hp = 2,
							aspd = -2,
							atk = 5,
							distance = 0
						}
					}
				})
			end
		end

		if a1 == 2 then
			local v1 = false

			for i, item in ipairs({
				"subclass",
				"subclassName",
				"subclassKey"
			}) do
				local v2 = unit[item]

				if v2 == "슬레이어" or v2 == "Slayer" or v2 == "슬레이어 (Slayer)" then
					v1 = true

					break
				end
			end

			if v1 or (unit.grade == "prism" or unit.jackpot5th == true) and not unit.subclass and not unit.subclassName and not unit.subclassKey then
				return fn2({
					{
						classType = "공속형",
						keepStatArrows = true,
						name = "듀라한",
						id = "듀라한",
						asset = "듀라한",
						statArrows = {
							hp = 2,
							aspd = 4,
							atk = 2,
							distance = 0
						}
					},
					{
						classType = "방어형",
						keepStatArrows = true,
						name = "백기사",
						id = "백기사",
						asset = "백기사",
						statArrows = {
							hp = 4,
							aspd = -1,
							atk = 3,
							distance = 0
						}
					}
				})
			end

			local isSubclassMatch7 = unit.subclass == "철퇴병" or unit.subclassName == "철퇴병" or unit.subclassKey == "철퇴병"
			local isSubclassMatch8 = unit.subclass == "투사" or unit.subclassName == "투사" or unit.subclassKey == "투사"
			local isSubclassMatch9 = unit.subclass == "해골 투사" or unit.subclassName == "해골 투사" or unit.subclassKey == "해골 투사" or unit.subclass == "해골기사" or unit.subclassName == "해골기사" or unit.subclassKey == "해골기사"

			return fn2({
				{
					skillName = "전직 특성",
					id = isSubclassMatch7 and "엘프병사" or isSubclassMatch8 and "성기사" or isSubclassMatch9 and "마검사" or "MiniSwordMan02",
					name = isSubclassMatch7 and "엘프병사" or isSubclassMatch8 and "성기사" or isSubclassMatch9 and "마검사" or "병사",
					asset = isSubclassMatch7 and "엘프병사" or isSubclassMatch8 and "성기사" or isSubclassMatch9 and "마검사" or "MiniSwordMan02",
					classType = isSubclassMatch9 and "균형형" or nil,
					statArrows = isSubclassMatch9 and {
						hp = 3,
						aspd = 1,
						atk = 3,
						distance = 0
					} or nil,
					skillDesc = isSubclassMatch7 and "민첩 특화 전직" or isSubclassMatch8 and "성역 수호 특화 전직" or isSubclassMatch9 and "공포 시선 특화 전직" or "기본 전사 상위 전직"
				},
				{
					id = isSubclassMatch7 and "사수 병사" or isSubclassMatch8 and "염투사" or isSubclassMatch9 and "암검사" or "해적",
					name = isSubclassMatch7 and "사수 병사" or isSubclassMatch8 and "염투사" or isSubclassMatch9 and "암검사" or "해적",
					asset = isSubclassMatch7 and "사수 병사" or isSubclassMatch8 and "염투사" or isSubclassMatch9 and "암검사" or "해적",
					classType = isSubclassMatch9 and "치명형" or nil,
					statArrows = isSubclassMatch9 and {
						hp = 2,
						aspd = -2,
						atk = 5,
						distance = 0
					} or nil,
					skillName = isSubclassMatch7 and "전직 특성" or isSubclassMatch8 and "전직 특성" or isSubclassMatch9 and "전직 특성" or "칼날 파동",
					skillDesc = isSubclassMatch7 and "자연 특화 전직" or isSubclassMatch8 and "화염 수호 특화 전직" or isSubclassMatch9 and "침묵 오라 특화 전직" or "4초마다 공격력 100%를 최대 2명에게 파동 타격"
				}
			})
		end

		if a1 == 3 then
			for j, item2 in ipairs({
				"subclass",
				"subclassName",
				"subclassKey"
			}) do
				local v3 = unit[item2]

				if v3 == "듀라한" or v3 == "Dullahan" or v3 == "듀라한 (Dullahan)" then
					return fn2({
						{
							classType = "공속형",
							keepStatArrows = true,
							name = "팬텀",
							id = "팬텀",
							asset = "팬텀",
							statArrows = {
								hp = 4,
								aspd = 5,
								atk = 3,
								distance = 0
							}
						}
					})
				elseif v3 == "백기사" or v3 == "White Knight" or v3 == "백기사 (White Knight)" then
					return fn2({
						{
							classType = "방어형",
							keepStatArrows = true,
							name = "성배기사",
							id = "성배기사",
							asset = "성배기사",
							statArrows = {
								hp = 5,
								aspd = -2,
								atk = 3,
								distance = 0
							}
						}
					})
				end
			end
		end

		if unit.subclass == "MiniSwordMan02" or unit.subclassName == "병사" or unit.subclassKey == "MiniSwordMan02" then
			return fn2({
				{
					skillDesc = "4초마다 1.5초간 모든 피해를 막고 공격한 적에게 피해 반사",
					name = "기사",
					id = "MiniSwordMan03",
					asset = "MiniSwordMan03",
					skillName = "반격 태세"
				}
			})
		end

		if unit.subclass == "해적" or unit.subclassName == "해적" or unit.subclassKey == "해적" then
			return fn2({
				{
					skillDesc = "전방으로 ATK 130% 폭풍의 칼날을 날려 최대 3명 피해",
					name = "해적왕",
					id = "해적왕",
					asset = "해적왕",
					skillName = "폭풍의 칼날"
				}
			})
		end

		if unit.subclass == "엘프병사" or unit.subclassName == "엘프병사" or unit.subclassKey == "엘프병사" then
			return fn2({
				{
					skillDesc = "1.5초마다 ATK 110% 연속 베기",
					name = "엘프기사",
					id = "엘프기사",
					asset = "엘프기사",
					skillName = "질풍 연격"
				}
			})
		end

		if unit.subclass == "사수 병사" or unit.subclassName == "사수 병사" or unit.subclassKey == "사수 병사" then
			return fn2({
				{
					skillDesc = "자연의 힘으로 각성한 상위 전직",
					name = "바그",
					id = "바그",
					asset = "바그",
					skillName = "자연의 맹세"
				}
			})
		end

		if unit.subclass == "성기사" or unit.subclassName == "성기사" or unit.subclassKey == "성기사" then
			return fn2({
				{
					skillDesc = "신격에 각성한 단일 상위 전직",
					name = "템플러",
					id = "템플러",
					asset = "템플러",
					skillName = "신성 강림"
				}
			})
		end

		if unit.subclass == "염투사" or unit.subclassName == "염투사" or unit.subclassKey == "염투사" then
			return fn2({
				{
					skillDesc = "화염의 힘으로 각성한 단일 상위 전직",
					name = "플레어",
					id = "플레어",
					asset = "플레어",
					skillName = "화염 각성"
				}
			})
		end

		if unit.subclass == "마검사" or unit.subclassName == "마검사" or unit.subclassKey == "마검사" then
			return fn2({
				{
					classType = "증폭형",
					skillDesc = "심연의 눈을 뜬 단일 상위 전직",
					name = "게이즈",
					id = "게이즈",
					asset = "게이즈",
					skillName = "심연의 응시",
					statArrows = {
						hp = 3,
						aspd = 1,
						atk = 4,
						distance = 0
					}
				}
			})
		end

		if unit.subclass == "암검사" or unit.subclassName == "암검사" or unit.subclassKey == "암검사" then
			return fn2({
				{
					classType = "범위형",
					skillDesc = "어둠의 힘을 완성한 단일 상위 전직",
					name = "마그누스",
					id = "마그누스",
					asset = "마그누스",
					skillName = "심연의 군주",
					statArrows = {
						hp = 5,
						aspd = -4,
						atk = 4,
						distance = 1
					}
				}
			})
		end

		local v4 = {
			skillDesc = "4초마다 1.5초간 모든 피해를 막고 공격한 적에게 피해 반사",
			name = "기사",
			id = "MiniSwordMan03",
			asset = "MiniSwordMan03",
			skillName = "반격 태세"
		}
		local v5 = {
			{
				skillDesc = "다음 공격 피해의 25% 회복 (재사용 2초)",
				name = "암기사",
				id = "암기사",
				asset = "암기사",
				skillName = "암영 흡혈"
			},
			{
				skillDesc = "1초마다 최저 체력 아군 HP 2% 회복",
				name = "성기사",
				id = "성기사",
				asset = "성기사",
				skillName = "성스러운 회복"
			}
		}
		local roll = love.math.random(1, #v5)
		local v6 = v5[roll]
		local v7 = v5[roll == 1 and 2 or 1]

		return fn2({
			v4,
			v6,
			v7
		})
	elseif unit.sym == "A" then
		if a1 == 2 then
			if require("src.game.projectiles").gunslinger_bullet.isSharpshooter(unit) or (unit.grade == "prism" or unit.jackpot5th == true) and not unit.subclass and not unit.subclassName and not unit.subclassKey then
				return fn2({
					{
						classType = "지원형",
						keepStatArrows = true,
						name = "큐피드",
						id = "큐피드",
						asset = "큐피드",
						statArrows = {
							hp = 2,
							aspd = 2,
							atk = 2,
							distance = 0
						}
					},
					{
						classType = "공격형",
						keepStatArrows = true,
						name = "은빛사수",
						id = "은빛사수",
						asset = "은빛사수",
						statArrows = {
							hp = 1,
							aspd = -3,
							atk = 3,
							distance = 3
						}
					}
				})
			end

			for k, item3 in ipairs({
				"subclass",
				"subclassName",
				"subclassKey"
			}) do
				local v8 = unit[item3]

				if v8 == "해골궁수" or v8 == "Skeleton Archer" or v8 == "해골궁수 (Skeleton Archer)" then
					return fn2({
						{
							classType = "공속형",
							name = "암흑사수",
							id = "암흑사수",
							asset = "암흑사수",
							statArrows = {
								hp = 2,
								aspd = 3,
								atk = 2,
								distance = 0
							}
						},
						{
							classType = "공격형",
							name = "환영사수",
							id = "환영사수",
							asset = "환영사수",
							statArrows = {
								hp = 1,
								aspd = -3,
								atk = 4,
								distance = 1
							}
						}
					})
				end
			end

			if unit.subclass == "총포수" or unit.subclassName == "총포수" or unit.subclassKey == "총포수" then
				return fn2({
					{
						id = "화포수",
						asset = "화포수",
						name = "화포수"
					},
					{
						id = "척탄병",
						asset = "척탄병",
						name = "척탄병"
					}
				})
			end

			if unit.subclass == "정찰병" or unit.subclassName == "정찰병" or unit.subclassKey == "정찰병" then
				return fn2({
					{
						skillDesc = "자연의 기운을 깃든 정찰병 상위 전직",
						name = "엘프 궁수",
						id = "엘프 궁수",
						asset = "엘프 궁수",
						skillName = "전직 특성"
					},
					{
						skillDesc = "빠른 연사력을 지닌 정찰병 상위 전직",
						name = "레인저",
						id = "레인저",
						asset = "레인저",
						skillName = "전직 특성"
					}
				})
			end

			return fn2({
				{
					skillDesc = "2개의 화살로 최대 2명에게 각 80% 피해",
					name = "석궁수",
					id = "MiniArcherMan02",
					asset = "MiniArcherMan02",
					skillName = "멀티샷"
				},
				{
					skillDesc = "적의 약점을 노려 ATK 180% 피해",
					name = "순찰자",
					id = "순찰자",
					asset = "순찰자",
					skillName = "정밀 사격"
				}
			})
		end

		if a1 == 3 then
			if require("src.game.projectiles").gunslinger_bullet.isSilverSniper(unit) then
				return fn2({
					{
						classType = "공격형",
						keepStatArrows = true,
						name = "이클립스",
						id = "이클립스",
						asset = "이클립스",
						statArrows = {
							hp = 2,
							aspd = 0,
							atk = 3,
							distance = 4
						}
					}
				})
			end

			if require("src.game.projectiles").gunslinger_bullet.isCupid(unit) then
				return fn2({
					{
						classType = "지원형",
						keepStatArrows = true,
						name = "세라프",
						id = "세라프",
						asset = "세라프",
						statArrows = {
							hp = 3,
							aspd = 1,
							atk = 3,
							distance = 0
						}
					}
				})
			end

			local isMiniArcherMan02 = unit.subclass == "MiniArcherMan02" or unit.subclassName == "석궁수" or unit.subclassKey == "MiniArcherMan02"

			for i2, item4 in ipairs({
				"subclass",
				"subclassName",
				"subclassKey"
			}) do
				local v9 = unit[item4]

				if v9 == "암흑사수" or v9 == "Dark Archer" or v9 == "암흑사수 (Dark Archer)" then
					return fn2({
						{
							classType = "공속형",
							name = "레이븐",
							id = "레이븐",
							asset = "레이븐",
							statArrows = {
								hp = 3,
								aspd = 3,
								atk = 3,
								distance = 0
							}
						}
					})
				elseif v9 == "환영사수" or v9 == "Illusion Archer" or v9 == "환영사수 (Illusion Archer)" then
					return fn2({
						{
							classType = "공격형",
							name = "미라지",
							id = "미라지",
							asset = "미라지",
							statArrows = {
								hp = 3,
								aspd = 0,
								atk = 4,
								distance = 0
							}
						}
					})
				end
			end

			if unit.subclass == "화포수" or unit.subclassName == "화포수" or unit.subclassKey == "화포수" then
				return fn2({
					{
						id = "캐노니어",
						asset = "캐노니어",
						name = "캐노니어"
					}
				})
			end

			if unit.subclass == "척탄병" or unit.subclassName == "척탄병" or unit.subclassKey == "척탄병" then
				return fn2({
					{
						id = "폭파대장",
						asset = "폭파대장",
						name = "폭파대장"
					}
				})
			end

			local isSubclassMatch10 = unit.subclass == "순찰자" or unit.subclassName == "순찰자" or unit.subclassKey == "순찰자"
			local isSubclassMatch11 = unit.subclass == "엘프궁수" or unit.subclassName == "엘프궁수" or unit.subclassKey == "엘프궁수" or unit.subclass == "엘프 궁수" or unit.subclassName == "엘프 궁수" or unit.subclassKey == "엘프 궁수"
			local isSubclassMatch12 = unit.subclass == "레인저" or unit.subclassName == "레인저" or unit.subclassKey == "레인저"

			if isMiniArcherMan02 then
				return fn2({
					{
						skillDesc = "3개의 화살로 최대 3명에게 각 100% 피해",
						name = "장궁병",
						id = "MiniArcherMan03",
						asset = "MiniArcherMan03",
						skillName = "트리플샷"
					}
				})
			end

			if isSubclassMatch10 then
				return fn2({
					{
						skillDesc = "적의 약점을 노려 공격력의 180% 피해",
						name = "명사수",
						id = "명사수",
						asset = "명사수",
						skillName = "정밀 사격"
					}
				})
			end

			if isSubclassMatch11 then
				return fn2({
					{
						id = "하이 엘프",
						asset = "하이 엘프",
						name = "하이 엘프"
					}
				})
			end

			if isSubclassMatch12 then
				return fn2({
					{
						id = "데드아이",
						asset = "데드아이",
						name = "데드아이"
					}
				})
			end
		end

		if a1 == 4 then
			local isMiniArcherMan03 = unit.subclass == "MiniArcherMan03" or unit.subclassName == "장궁병" or unit.subclassKey == "MiniArcherMan03"
			local isSubclassMatch13 = unit.subclass == "순찰자" or unit.subclassName == "순찰자" or unit.subclassKey == "순찰자"
			local isSubclassMatch14 = unit.subclass == "엘프 사수" or unit.subclassName == "엘프 사수" or unit.subclassKey == "엘프 사수"
			local isSubclassMatch15 = unit.subclass == "해골 사수" or unit.subclassName == "해골 사수" or unit.subclassKey == "해골 사수"

			if isMiniArcherMan03 or isSubclassMatch13 then
				return fn2({
					{
						id = "로빈 후드",
						asset = "로빈 후드",
						name = "로빈 후드"
					}
				})
			elseif isSubclassMatch14 or isSubclassMatch15 then
				return fn2({
					{
						id = "바이올",
						asset = "바이올",
						name = "바이올"
					}
				})
			end
		end

		if a1 == 5 then
			local isSubclassMatch16 = unit.subclass == "로빈 후드" or unit.subclassName == "로빈 후드" or unit.subclassKey == "로빈 후드"
			local isSubclassMatch17 = unit.subclass == "바이올" or unit.subclassName == "바이올" or unit.subclassKey == "바이올"

			if isSubclassMatch16 then
				return fn2({
					{
						id = "그린 섀도우",
						asset = "그린 섀도우",
						name = "그린 섀도우"
					}
				})
			end

			if isSubclassMatch17 then
				return fn2({
					{
						id = "바이올렛 둠",
						asset = "바이올렛 둠",
						name = "바이올렛 둠"
					}
				})
			end
		end

		local function fn3(dominantAxis3)
			local v51 = {
				id = "MiniArcherMan03",
				asset = "MiniArcherMan03",
				name = "장궁병"
			}
			local v52 = {
				skillDesc = "약해진 적을 노려 강한 한 발을 발사",
				name = "명사수",
				id = "명사수",
				asset = "명사수",
				skillName = "헤드샷"
			}

			return {
				v51,
				v52
			}
		end

		local dominantAxis = M.resolveDominantAxis(unit)

		return fn2(fn3(dominantAxis))
	elseif unit.sym == "D" then
		if a1 == 2 then
			local v10 = false

			for i3, item5 in ipairs({
				"subclass",
				"subclassName",
				"subclassKey"
			}) do
				local v11 = unit[item5]

				if v11 == "천사" or v11 == "Angel" or v11 == "천사 (Angel)" then
					v10 = true
				end
			end

			if v10 or (unit.grade == "prism" or unit.jackpot5th == true) and not unit.subclass and not unit.subclassName and not unit.subclassKey then
				return fn2({
					{
						classType = "균형형",
						keepStatArrows = true,
						name = "대천사",
						id = "대천사",
						asset = "대천사",
						statArrows = {
							hp = 3,
							aspd = -1,
							atk = 3,
							distance = 0
						}
					},
					{
						classType = "범위형",
						keepStatArrows = true,
						name = "타락천사",
						id = "타락천사",
						asset = "타락천사",
						statArrows = {
							hp = 1,
							aspd = -3,
							atk = 1,
							distance = 0
						}
					}
				})
			end

			for i4, item6 in ipairs({
				"subclass",
				"subclassName",
				"subclassKey"
			}) do
				local v12 = unit[item6]

				if v12 == "셰이드" or v12 == "Shade" or v12 == "셰이드 (Shade)" then
					return fn2({
						{
							classType = "방어형",
							keepStatArrows = true,
							name = "스펙터",
							id = "LegendarySpecter",
							asset = "LegendarySpecter",
							statArrows = {
								hp = 4,
								aspd = -3,
								atk = 3,
								distance = 0
							}
						},
						{
							classType = "치명형",
							keepStatArrows = true,
							name = "리퍼",
							id = "리퍼",
							asset = "리퍼",
							statArrows = {
								hp = 2,
								aspd = -2,
								atk = 4,
								distance = 0
							}
						}
					})
				end

				if v12 == "수호자" or v12 == "Guardian" or v12 == "수호자 (Guardian)" then
					return fn2({
						{
							classType = "균형형",
							name = "팔라딘",
							id = "RarePaladin",
							asset = "RarePaladin",
							statArrows = {
								hp = 3,
								aspd = -2,
								atk = 2,
								distance = 0
							}
						},
						{
							classType = "공격형",
							name = "서리칼날",
							id = "서리칼날",
							asset = "서리칼날",
							statArrows = {
								hp = 1,
								aspd = 1,
								atk = 1,
								distance = 0
							}
						}
					})
				end
			end

			local grade = unit.grade

			if type(grade) == "string" then
				grade = grade:lower()
			end

			if (unit.subclass == "드루이드" or unit.subclassName == "드루이드" or unit.subclassKey == "드루이드") and grade == "advanced" then
				return fn2({
					{
						skillDesc = "고대 수목의 힘으로 결투사의 형태를 완성합니다.",
						name = "엔트",
						id = "엔트",
						asset = "엔트",
						skillName = "숲의 각성"
					},
					{
						skillDesc = "칼 끝에서 피가 타오르는 결투사로 각성합니다.",
						name = "빅터",
						id = "빅터",
						asset = "빅터",
						skillName = "피의 각성"
					}
				})
			end

			return fn2({
				{
					skillDesc = "기본 결투사 상위 전직",
					name = "황제",
					id = "황제",
					asset = "황제",
					skillName = "전직 특성"
				},
				{
					skillDesc = "기본 결투사 분기 전직",
					name = "베테랑",
					id = "베테랑",
					asset = "베테랑",
					skillName = "전직 특성"
				}
			})
		end

		if a1 == 3 then
			local v13 = false

			for i5, item7 in ipairs({
				"subclass",
				"subclassName",
				"subclassKey"
			}) do
				local v14 = unit[item7]

				if v14 == "대천사" or v14 == "Archangel" or v14 == "대천사 (Archangel)" then
					v13 = true
				end
			end

			if v13 or (unit.grade == "prism" or unit.jackpot5th == true) and not unit.subclass and not unit.subclassName and not unit.subclassKey then
				return fn2({
					{
						classType = "균형형",
						keepStatArrows = true,
						name = "도미니온",
						id = "도미니온",
						asset = "도미니온",
						statArrows = {
							hp = 4,
							aspd = 0,
							atk = 3,
							distance = 1
						}
					}
				})
			end

			local v15 = false

			for i6, item8 in ipairs({
				"subclass",
				"subclassName",
				"subclassKey"
			}) do
				local v16 = unit[item8]

				if v16 == "타락천사" or v16 == "Fallen Angel" or v16 == "타락천사 (Fallen Angel)" then
					v15 = true
				end
			end

			if v15 then
				return fn2({
					{
						classType = "범위형",
						keepStatArrows = true,
						name = "파멸의 천사",
						id = "파멸의 천사",
						asset = "파멸의 천사",
						statArrows = {
							hp = 4,
							aspd = -1,
							atk = 3,
							distance = 1
						}
					}
				})
			end

			for i7, item9 in ipairs({
				"subclass",
				"subclassName",
				"subclassKey"
			}) do
				local v17 = unit[item9]

				if v17 == "LegendarySpecter" or v17 == "스펙터" or v17 == "Specter" or v17 == "스펙터 (Specter)" then
					return fn2({
						{
							classType = "방어형",
							keepStatArrows = true,
							name = "타이탄",
							id = "CrownRevenant",
							asset = "CrownRevenant",
							statArrows = {
								hp = 4,
								aspd = -1,
								atk = 3,
								distance = 0
							}
						}
					})
				end

				if v17 == "리퍼" or v17 == "Reaper" or v17 == "리퍼 (Reaper)" then
					return fn2({
						{
							classType = "치명형",
							keepStatArrows = true,
							name = "소울리퍼",
							id = "소울리퍼",
							asset = "소울리퍼",
							statArrows = {
								hp = 3,
								aspd = 0,
								atk = 3,
								distance = 0
							}
						}
					})
				end
			end
		end

		if a1 == 3 and (tostring(unit.grade):lower() == "rare" or tostring(unit.grade):lower() == "r") then
			for i8, item10 in ipairs({
				"subclass",
				"subclassName",
				"subclassKey"
			}) do
				local v18 = unit[item10]

				if v18 == "서리칼날" or v18 == "Frostblade" or v18 == "서리칼날 (Frostblade)" then
					return fn2({
						{
							classType = "공격형",
							name = "빙결여제",
							id = "빙결여제",
							asset = "빙결여제",
							statArrows = {
								hp = 2,
								aspd = 0,
								atk = 2,
								distance = 0
							}
						}
					})
				end

				if v18 == "RarePaladin" or v18 == "Paladin" or v18 == "팔라딘" or v18 == "팔라딘 (Paladin)" then
					return fn2({
						{
							classType = "균형형",
							name = "심판관",
							id = "심판관",
							asset = "심판관",
							statArrows = {
								hp = 3,
								aspd = 0,
								atk = 3,
								distance = 0
							}
						}
					})
				end
			end
		end

		if a1 == 3 then
			if unit.subclass == "황제" or unit.subclassName == "황제" or unit.subclassKey == "황제" then
				return fn2({
					{
						id = "검황",
						asset = "검황",
						name = "검황"
					}
				})
			end

			if unit.subclass == "베테랑" or unit.subclassName == "베테랑" or unit.subclassKey == "베테랑" then
				return fn2({
					{
						id = "장군",
						asset = "장군",
						name = "장군"
					}
				})
			end

			if unit.subclass == "엔트" or unit.subclassName == "엔트" or unit.subclassKey == "엔트" then
				return fn2({
					{
						skillDesc = "고대 수목의 정수를 이어받은 최종 분기입니다.",
						name = "엔트로드",
						id = "엔트로드",
						asset = "엔트로드",
						skillName = "숲주의 계승"
					}
				})
			end

			if unit.subclass == "빅터" or unit.subclassName == "빅터" or unit.subclassKey == "빅터" then
				return fn2({
					{
						skillDesc = "금단의 힘으로 완성된 괴물 보디입니다.",
						name = "프랑켄슈타인",
						id = "프랑켄슈타인",
						asset = "프랑켄슈타인",
						skillName = "인조 각성"
					}
				})
			end

			if unit.subclass == "드루이드" or unit.subclassName == "드루이드" or unit.subclassKey == "드루이드" then
				return fn2({
					{
						skillDesc = "자연의 힘으로 각성한 상위 전직",
						name = "바그",
						id = "바그",
						asset = "바그",
						skillName = "자연의 맹세"
					}
				})
			end

			if unit.subclass == "해적왕" or unit.subclassName == "해적왕" or unit.subclassKey == "해적왕" then
				return fn2({
					{
						id = "검황",
						asset = "검황",
						name = "검황"
					},
					{
						id = "망령",
						asset = "망령",
						name = "망령"
					}
				})
			end
		end

		if a1 == 5 then
			local isSubclassMatch18 = unit.subclass == "글로리" or unit.subclassName == "글로리" or unit.subclassKey == "글로리"
			local isSubclassMatch19 = unit.subclass == "글룸" or unit.subclassName == "글룸" or unit.subclassKey == "글룸"

			if isSubclassMatch18 then
				return fn2({
					{
						id = "루시엘",
						asset = "루시엘",
						name = "루시엘"
					}
				})
			end

			if isSubclassMatch19 then
				return fn2({
					{
						id = "카오스",
						asset = "카오스",
						name = "카오스"
					}
				})
			end
		end

		if a1 == 4 then
			local isSubclassMatch20 = unit.subclass == "성황" or unit.subclassName == "성황" or unit.subclassKey == "성황"
			local isSubclassMatch21 = unit.subclass == "검성제" or unit.subclassName == "검성제" or unit.subclassKey == "검성제"
			local isSubclassMatch22 = unit.subclass == "검황" or unit.subclassName == "검황" or unit.subclassKey == "검황"
			local isSubclassMatch23 = unit.subclass == "망령" or unit.subclassName == "망령" or unit.subclassKey == "망령"

			if isSubclassMatch20 or isSubclassMatch21 then
				return fn2({
					{
						id = "글로리",
						asset = "글로리",
						name = "글로리"
					}
				})
			end

			if isSubclassMatch22 or isSubclassMatch23 then
				return fn2({
					{
						id = "글룸",
						asset = "글룸",
						name = "글룸"
					}
				})
			end
		end

		local dominantAxis2 = M.resolveDominantAxis(unit)
		local v19 = {
			id = "검황",
			asset = "검황",
			name = "검황"
		}
		local v20 = {
			skillDesc = "4초마다, 구체로 적 최대 3명에게 ATK 120% 피해를 주고 1초간 스턴.",
			name = "암흑장군",
			id = "암흑장군",
			asset = "암흑장군",
			skillName = "어둠의 구체"
		}
		local v21 = {
			skillDesc = "4초마다, 지면에서 뿌리가 튀어나와 적 최대 3명에게 ATK 140% 피해.",
			name = "우드워든",
			id = "우드워든",
			asset = "우드워든",
			skillName = "뿌리 일격"
		}
		local v22 = {
			v19,
			v20,
			v21
		}
		local v23 = v22[love.math.random(1, #v22)]

		return fn2({
			v19,
			v20,
			v21
		})
	elseif unit.sym == "S" then
		if a1 == 5 and (unit.subclass == "크러셔" or unit.subclassName == "크러셔" or unit.subclassKey == "크러셔") then
			return fn2({
				{
					id = "젠",
					asset = "젠",
					name = "젠"
				}
			})
		end

		if a1 == 2 then
			for i9, item11 in ipairs({
				"subclass",
				"subclassName",
				"subclassKey"
			}) do
				local v24 = unit[item11]

				if v24 == "랜서" or v24 == "Lancer" or v24 == "랜서 (Lancer)" then
					return fn2({
						{
							classType = "공격형",
							keepStatArrows = true,
							name = "천공병",
							id = "천공병",
							asset = "천공병",
							statArrows = {
								hp = 3,
								aspd = 0,
								atk = 2,
								distance = 1
							}
						},
						{
							classType = "범위형",
							keepStatArrows = true,
							name = "창술사",
							id = "창술사",
							asset = "창술사",
							statArrows = {
								hp = 2,
								aspd = -2,
								atk = 2,
								distance = 2
							}
						}
					})
				end

				if v24 == "백골 창병" or v24 == "Bone Spearman" or v24 == "백골 창병 (Bone Spearman)" then
					return fn2({
						{
							classType = "방어형",
							keepStatArrows = true,
							name = "흑위병",
							id = "흑위병",
							asset = "흑위병",
							statArrows = {
								hp = 4,
								aspd = -1,
								atk = 2,
								distance = 1
							}
						},
						{
							classType = "공격형",
							keepStatArrows = true,
							name = "망령병",
							id = "망령병",
							asset = "망령병",
							statArrows = {
								hp = 2,
								aspd = 2,
								atk = 4,
								distance = -1
							}
						}
					})
				end
			end

			if (unit.grade == "prism" or unit.jackpot5th == true) and not unit.subclass and not unit.subclassName and not unit.subclassKey then
				return fn2({
					{
						classType = "공격형",
						keepStatArrows = true,
						name = "천공병",
						id = "천공병",
						asset = "천공병",
						statArrows = {
							hp = 3,
							aspd = 0,
							atk = 2,
							distance = 1
						}
					},
					{
						classType = "범위형",
						keepStatArrows = true,
						name = "창술사",
						id = "창술사",
						asset = "창술사",
						statArrows = {
							hp = 2,
							aspd = -2,
							atk = 2,
							distance = 2
						}
					}
				})
			end

			if unit.subclass == "창투사" or unit.subclassName == "창투사" or unit.subclassKey == "창투사" then
				return fn2({
					{
						id = "고대 창병",
						asset = "고대 창병",
						classType = "균형형",
						name = "고대 창병"
					},
					{
						id = "투기 창병",
						asset = "투기 창병",
						classType = "공격형",
						name = "투기 창병"
					}
				})
			end

			if unit.subclass == "보병" or unit.subclassName == "보병" or unit.subclassKey == "보병" then
				return fn2({
					{
						skillDesc = "정예 엘프 보병으로 전직",
						name = "엘프 보병",
						id = "엘프 보병",
						asset = "엘프 보병",
						skillName = "전직 특성"
					},
					{
						skillDesc = "강인한 전사로 전직",
						name = "바이킹",
						id = "바이킹",
						asset = "바이킹",
						skillName = "전직 특성"
					}
				})
			end

			return fn2({
				{
					skillDesc = "기본 창병 상위 전직",
					name = "창위병",
					id = "MiniSpearMan02",
					asset = "MiniSpearMan02",
					skillName = "전직 특성"
				},
				{
					skillDesc = "약탈 특화 전직",
					name = "약탈자",
					id = "약탈자",
					asset = "약탈자",
					skillName = "전직 특성"
				}
			})
		end

		if a1 == 4 then
			local isMiniSpearMan03 = unit.subclass == "MiniSpearMan03" or unit.subclassName == "근위병" or unit.subclassKey == "MiniSpearMan03"
			local isSubclassMatch24 = unit.subclass == "허스칼" or unit.subclassName == "허스칼" or unit.subclassKey == "허스칼"
			local isSubclassMatch25 = unit.subclass == "엘프 근위병" or unit.subclassName == "엘프 근위병" or unit.subclassKey == "엘프 근위병"
			local isSubclassMatch26 = unit.subclass == "해골 근위병" or unit.subclassName == "해골 근위병" or unit.subclassKey == "해골 근위병"

			if isMiniSpearMan03 or isSubclassMatch24 then
				return fn2({
					{
						id = "크러셔",
						asset = "크러셔",
						name = "크러셔"
					}
				})
			elseif isSubclassMatch25 or isSubclassMatch26 then
				return fn2({
					{
						id = "소울 리퍼",
						asset = "소울 리퍼",
						name = "소울 리퍼"
					}
				})
			end
		end

		if a1 == 3 then
			for i10, item12 in ipairs({
				"subclass",
				"subclassName",
				"subclassKey"
			}) do
				local v25 = unit[item12]

				if v25 == "천공병" or v25 == "Sky Spearman" or v25 == "천공병 (Sky Spearman)" then
					return fn2({
						{
							classType = "공격형",
							keepStatArrows = true,
							name = "발키리",
							id = "발키리",
							asset = "발키리",
							statArrows = {
								hp = 3,
								aspd = 1,
								atk = 3,
								distance = 1
							}
						}
					})
				end

				if v25 == "창술사" or v25 == "Spear Adept" or v25 == "창술사 (Spear Adept)" then
					return fn2({
						{
							classType = "범위형",
							keepStatArrows = true,
							name = "랜스마스터",
							id = "랜스마스터",
							asset = "랜스마스터",
							statArrows = {
								hp = 2,
								aspd = 0,
								atk = 3,
								distance = 1
							}
						}
					})
				end

				if v25 == "흑위병" or v25 == "Black Guard" or v25 == "흑위병 (Black Guard)" then
					return fn2({
						{
							classType = "방어형",
							keepStatArrows = true,
							name = "처형자",
							id = "처형자",
							asset = "처형자",
							statArrows = {
								hp = 5,
								aspd = 0,
								atk = 4,
								distance = 2
							}
						}
					})
				elseif v25 == "망령병" or v25 == "Wraith Spearman" or v25 == "망령병 (Wraith Spearman)" then
					return fn2({
						{
							classType = "공격형",
							keepStatArrows = true,
							name = "레버넌트",
							id = "SpearRevenant",
							asset = "SpearRevenant",
							statArrows = {
								hp = 3,
								aspd = 3,
								atk = 5,
								distance = -1
							}
						}
					})
				end
			end

			if unit.subclass == "투기 창병" or unit.subclassName == "투기 창병" or unit.subclassKey == "투기 창병" then
				return fn2({
					{
						id = "글래디에이터",
						asset = "글래디에이터",
						classType = "공격형",
						name = "글래디에이터"
					}
				})
			end

			if unit.subclass == "고대 창병" or unit.subclassName == "고대 창병" or unit.subclassKey == "고대 창병" then
				return fn2({
					{
						id = "스파르타",
						asset = "스파르타",
						classType = "균형형",
						name = "스파르타"
					}
				})
			end

			local isMiniSpearMan02 = unit.subclass == "MiniSpearMan02" or unit.subclassName == "창위병" or unit.subclassKey == "MiniSpearMan02"
			local isSubclassMatch27 = unit.subclass == "약탈자" or unit.subclassName == "약탈자" or unit.subclassKey == "약탈자"
			local isSubclassMatch28 = unit.subclass == "엘프 보병" or unit.subclassName == "엘프 보병" or unit.subclassKey == "엘프 보병"
			local isSubclassMatch29 = unit.subclass == "바이킹" or unit.subclassName == "바이킹" or unit.subclassKey == "바이킹"
			local isSubclassMatch30 = unit.subclass == "엘프창병" or unit.subclassName == "엘프창병" or unit.subclassKey == "엘프창병"

			if isSubclassMatch28 then
				return fn2({
					{
						skillDesc = "하이 엘프 보병으로 전직",
						name = "하이 엘프 보병",
						id = "하이 엘프 보병",
						asset = "하이 엘프 보병",
						skillName = "전직 특성"
					}
				})
			end

			if isSubclassMatch29 then
				return fn2({
					{
						skillDesc = "바바리안으로 전직",
						name = "바바리안",
						id = "바바리안",
						asset = "바바리안",
						skillName = "전직 특성"
					}
				})
			end

			if isMiniSpearMan02 then
				return fn2({
					{
						skillDesc = "2초마다 1초간 받는 피해 -40%. 해당 시간 피격 시 즉시 반격 (ATK 50%)",
						name = "근위병",
						id = "MiniSpearMan03",
						asset = "MiniSpearMan03",
						skillName = "결벽의 방진"
					}
				})
			end

			if isSubclassMatch27 then
				return fn2({
					{
						skillDesc = "무법자 특화 전직",
						name = "무법자",
						id = "무법자",
						asset = "무법자",
						skillName = "전직 특성"
					}
				})
			end

			if isSubclassMatch30 then
				return fn2({
					{
						id = "엘프 근위병",
						asset = "엘프 근위병",
						name = "엘프 근위병"
					},
					{
						id = "해골 근위병",
						asset = "해골 근위병",
						name = "해골 근위병"
					}
				})
			end
		end

		local v26 = {
			skillDesc = "2초마다 1초간 받는 피해 -40%. 해당 시간 피격 시 즉시 반격 (ATK 50%)",
			name = "근위병",
			id = "MiniSpearMan03",
			asset = "MiniSpearMan03",
			skillName = "결벽의 방진"
		}
		local v27 = {
			skillDesc = "상위 창병 전직",
			name = "허스칼",
			id = "허스칼",
			asset = "허스칼",
			skillName = "전직 특성"
		}

		return fn2({
			v26,
			v27
		})
	elseif unit.sym == "M" then
		if a1 == 2 then
			if require("src.game.projectiles").gunslinger_bullet.isForbiddenMage(unit) then
				return fn2({
					{
						classType = "지원형",
						keepStatArrows = true,
						name = "예지술사",
						id = "예지술사",
						asset = "예지술사",
						statArrows = {
							hp = 2,
							aspd = 0,
							atk = 2,
							distance = 1
						}
					},
					{
						classType = "소환형",
						keepStatArrows = true,
						name = "리치",
						id = "리치",
						asset = "리치",
						statArrows = {
							hp = 2,
							aspd = -1,
							atk = 1,
							distance = 1
						}
					}
				})
			end

			for i11, item13 in ipairs({
				"subclass",
				"subclassName",
				"subclassKey"
			}) do
				local v28 = unit[item13]

				if v28 == "해골술사" or v28 == "Bone Mage" or v28 == "해골술사 (Bone Mage)" then
					return fn2({
						{
							classType = "공격형",
							keepStatArrows = true,
							name = "심연술사",
							id = "심연술사",
							asset = "심연술사",
							statArrows = {
								hp = 2,
								aspd = -3,
								atk = 4,
								distance = 0
							}
						},
						{
							classType = "지원형",
							keepStatArrows = true,
							name = "흑마법사",
							id = "흑마법사",
							asset = "흑마법사",
							statArrows = {
								hp = 3,
								aspd = 0,
								atk = 1,
								distance = 0
							}
						}
					})
				elseif v28 == "비술사" or v28 == "Arcanist" or v28 == "비술사 (Arcanist)" then
					return fn2({
						{
							classType = "지원형",
							name = "수정술사",
							id = "수정술사",
							asset = "수정술사",
							statArrows = {
								hp = 2,
								aspd = 0,
								atk = 2,
								distance = 0
							}
						},
						{
							classType = "소환형",
							name = "화령술사",
							id = "화령술사",
							asset = "화령술사",
							statArrows = {
								hp = 1,
								aspd = -1,
								atk = 1,
								distance = 0
							}
						}
					})
				end
			end

			if unit.subclass == "마도사" or unit.subclassName == "마도사" or unit.subclassKey == "마도사" then
				return fn2({
					{
						skillDesc = "엘프 마법사 상위 전직",
						name = "엘프법사",
						id = "엘프법사",
						asset = "엘프법사",
						skillName = "전직 특성"
					},
					{
						skillDesc = "4초마다 마력 구체를 발사해 최대 3명의 적에게 ATK 110% 피해",
						name = "야생법사",
						id = "야생법사",
						asset = "야생법사",
						skillName = "마력 구체"
					}
				})
			end

			return fn2({
				{
					skillDesc = "4초마다 마력 구체를 발사해 최대 3명의 적에게 ATK 110% 피해",
					name = "주술사",
					id = "주술사",
					asset = "주술사",
					skillName = "마력 구체"
				},
				{
					skillDesc = "치유의 장을 생성해, 3초 동안 범위 내 체력이 가장 낮은 아군 2명의 체력을 5%씩 회복",
					name = "치유술사",
					id = "치유술사",
					asset = "치유술사",
					skillName = "치유의 장"
				}
			})
		end

		if a1 == 3 then
			if require("src.game.projectiles").gunslinger_bullet.isLich(unit) then
				return fn2({
					{
						classType = "소환형",
						keepStatArrows = true,
						name = "리치로드",
						id = "리치로드",
						asset = "리치로드",
						statArrows = {
							hp = 2,
							aspd = 0,
							atk = 3,
							distance = 1
						}
					}
				})
			end

			if require("src.game.projectiles").gunslinger_bullet.isDiviner(unit) then
				return fn2({
					{
						classType = "지원형",
						keepStatArrows = true,
						name = "예언자",
						id = "예언자",
						asset = "예언자",
						statArrows = {
							hp = 3,
							aspd = 0,
							atk = 3,
							distance = 1
						}
					}
				})
			end

			for i12, item14 in ipairs({
				"subclass",
				"subclassName",
				"subclassKey"
			}) do
				local v29 = unit[item14]

				if v29 == "심연술사" or v29 == "Abyss Mage" or v29 == "심연술사 (Abyss Mage)" then
					return fn2({
						{
							classType = "공격형",
							keepStatArrows = true,
							name = "아크메이지",
							id = "아크메이지",
							asset = "아크메이지",
							statArrows = {
								hp = 3,
								aspd = 1,
								atk = 4,
								distance = 0
							}
						}
					})
				elseif v29 == "흑마법사" or v29 == "Dark Mage" or v29 == "흑마법사 (Dark Mage)" then
					return fn2({
						{
							classType = "지원형",
							keepStatArrows = true,
							name = "워록",
							id = "워록",
							asset = "워록",
							statArrows = {
								hp = 3,
								aspd = 0,
								atk = 4,
								distance = 0
							}
						}
					})
				elseif v29 == "수정술사" or v29 == "Crystal Mage" or v29 == "수정술사 (Crystal Mage)" then
					return fn2({
						{
							classType = "지원형",
							name = "운디네",
							id = "운디네",
							asset = "운디네",
							statArrows = {
								hp = 3,
								aspd = 1,
								atk = 3,
								distance = 0
							}
						}
					})
				elseif v29 == "화령술사" or v29 == "Flamecaller" or v29 == "화령술사 (Flamecaller)" then
					return fn2({
						{
							classType = "소환형",
							name = "샐러맨더",
							id = "샐러맨더",
							asset = "샐러맨더",
							statArrows = {
								hp = 2,
								aspd = 0,
								atk = 2,
								distance = 0
							}
						}
					})
				end
			end

			if unit.subclass == "주술사" or unit.subclassName == "주술사" or unit.subclassKey == "주술사" then
				return fn2({
					{
						skillDesc = "대주술사 전직",
						name = "대주술사",
						id = "대주술사",
						asset = "대주술사",
						skillName = "전직 특성"
					}
				})
			end

			if unit.subclass == "치유술사" or unit.subclassName == "치유술사" or unit.subclassKey == "치유술사" then
				return fn2({
					{
						skillDesc = "치유 성역을 생성해, 3초 동안 범위 내 체력이 가장 낮은 아군 3명의 체력을 7%씩 회복",
						name = "대사제",
						id = "대사제",
						asset = "대사제",
						skillName = "치유 성역"
					}
				})
			end

			if unit.subclass == "야생법사" or unit.subclassName == "야생법사" or unit.subclassKey == "야생법사" then
				return fn2({
					{
						skillDesc = "원시법사 전직",
						name = "원시법사",
						id = "원시법사",
						asset = "원시법사",
						skillName = "전직 특성"
					}
				})
			end

			if unit.subclass == "엘프법사" or unit.subclassName == "엘프법사" or unit.subclassKey == "엘프법사" then
				return fn2({
					{
						skillDesc = "엘프 현자 전직",
						name = "엘프 현자",
						id = "엘프 현자",
						asset = "엘프 현자",
						skillName = "전직 특성"
					}
				})
			end

			if unit.subclass == "엘프 주술사" or unit.subclassName == "엘프 주술사" or unit.subclassKey == "엘프 주술사" then
				return fn2({
					{
						skillDesc = "엘프 현자 전직",
						name = "엘프 현자",
						id = "엘프 현자",
						asset = "엘프 현자",
						skillName = "전직 특성"
					},
					{
						skillDesc = "해골 마도사 전직",
						name = "해골 마도사",
						id = "해골 마도사",
						asset = "해골 마도사",
						skillName = "전직 특성"
					}
				})
			end
		end

		if a1 == 4 then
			local isSubclassMatch31 = unit.subclass == "대주술사" or unit.subclassName == "대주술사" or unit.subclassKey == "대주술사"
			local isSubclassMatch32 = unit.subclass == "치유술사" or unit.subclassName == "치유술사" or unit.subclassKey == "치유술사"
			local v30

			v30 = unit.subclass == "엘프 현자" or unit.subclassName == "엘프 현자" or unit.subclassKey == "엘프 현자"

			local v31

			v31 = unit.subclass == "해골 마도사" or unit.subclassName == "해골 마도사" or unit.subclassKey == "해골 마도사"

			local v32

			v32 = unit.subclass == "원시법사" or unit.subclassName == "원시법사" or unit.subclassKey == "원시법사"

			if isSubclassMatch31 or isSubclassMatch32 then
				return fn2({
					{
						skillDesc = "루나 현자 전직",
						name = "루나 현자",
						id = "루나 현자",
						asset = "루나 현자",
						skillName = "전직 특성"
					}
				})
			end
		end

		if a1 == 5 and (unit.subclass == "루나 현자" or unit.subclassName == "루나 현자" or unit.subclassKey == "루나 현자") then
			return fn2({
				{
					skillDesc = "안틀러 전직",
					name = "안틀러",
					id = "안틀러",
					asset = "안틀러",
					skillName = "전직 특성"
				}
			})
		end

		if M.resolveDominantAxis(unit) ~= "hp" then
			local v33 = {
				skillDesc = "4초마다 아군 중 ATK 가장 높은 유닛 1명에게 3초간 ATK +30%",
				name = "현자 엘프",
				id = "현자 엘프",
				asset = "현자 엘프",
				skillName = "정령의 축복"
			}
			local v34 = {
				{
					skillDesc = "3초마다 ATK 170% 강화된 어둠의 탄환 발사",
					name = "암흑술사",
					id = "암흑술사",
					asset = "암흑술사",
					skillName = "어둠의 탄환"
				},
				{
					skillDesc = "4초마다 적 1명에게 3초간 부패의 저주 (받는 피해 +20%)",
					name = "본메이지",
					id = "본메이지",
					asset = "본메이지",
					skillName = "부패의 저주"
				}
			}
			local roll2 = love.math.random(1, #v34)
			local v35 = v34[roll2]
			local list = {}

			for i13, item15 in ipairs(v34) do
				if i13 ~= roll2 then
					table.insert(list, item15)
				end
			end

			local v36 = list[love.math.random(1, #list)]

			return fn2({
				v33,
				v35,
				v36
			})
		else
			local v37 = {
				skillDesc = "4초마다 아군 중 ATK 가장 높은 유닛 1명에게 3초간 ATK +30%",
				name = "현자 엘프",
				id = "현자 엘프",
				asset = "현자 엘프",
				skillName = "정령의 축복"
			}
			local v38 = {
				{
					skillDesc = "3초마다 ATK 170% 강화된 어둠의 탄환 발사",
					name = "암흑술사",
					id = "암흑술사",
					asset = "암흑술사",
					skillName = "어둠의 탄환"
				},
				{
					skillDesc = "4초마다 적 1명에게 3초간 부패의 저주 (받는 피해 +20%)",
					name = "본메이지",
					id = "본메이지",
					asset = "본메이지",
					skillName = "부패의 저주"
				}
			}
			local v39 = {
				{
					skillDesc = "4초마다 아군 중 ATK 가장 높은 유닛 1명에게 3초간 ATK +30%",
					name = "현자 엘프",
					id = "현자 엘프",
					asset = "현자 엘프",
					skillName = "정령의 축복"
				},
				{
					skillDesc = "3초마다 ATK 170% 강화된 어둠의 탄환 발사",
					name = "암흑술사",
					id = "암흑술사",
					asset = "암흑술사",
					skillName = "어둠의 탄환"
				},
				{
					skillDesc = "4초마다 적 1명에게 3초간 부패의 저주 (받는 피해 +20%)",
					name = "본메이지",
					id = "본메이지",
					asset = "본메이지",
					skillName = "부패의 저주"
				}
			}
			local v40 = v38[love.math.random(1, #v38)]
			local list2 = {}

			local function fn4(a2)
				return a2.id ~= v37.id and a2.id ~= v40.id
			end

			for i14, item16 in ipairs(v39) do
				if fn4(item16) then
					table.insert(list2, item16)
				end
			end

			local v41 = list2[love.math.random(1, #list2)]

			return fn2({
				v37,
				v40,
				v41
			})
		end
	elseif unit.sym == "H" then
		if a1 == 2 then
			local v42 = false

			for i15, item17 in ipairs({
				"subclass",
				"subclassName",
				"subclassKey"
			}) do
				local v43 = unit[item17]

				if v43 == "환수기병" or v43 == "Beast Cavalry" or v43 == "환수기병 (Beast Cavalry)" then
					v42 = true

					break
				end
			end

			if v42 or (unit.grade == "prism" or unit.jackpot5th == true) and not unit.subclass and not unit.subclassName and not unit.subclassKey then
				return fn2({
					{
						classType = "방어형",
						keepStatArrows = true,
						name = "실반",
						id = "실반",
						asset = "실반",
						statArrows = {
							hp = 3,
							aspd = -1,
							atk = 2,
							distance = 0
						}
					},
					{
						classType = "공격형",
						keepStatArrows = true,
						name = "페이즈",
						id = "페이즈",
						asset = "페이즈",
						statArrows = {
							hp = 1,
							aspd = 1,
							atk = 3,
							distance = 0
						}
					}
				})
			end

			for i16, item18 in ipairs({
				"subclass",
				"subclassName",
				"subclassKey"
			}) do
				local v44 = unit[item18]

				if v44 == "사령기병" or v44 == "Dread Cavalry" or v44 == "사령기병 (Dread Cavalry)" then
					return fn2({
						{
							classType = "치명형",
							keepStatArrows = true,
							name = "나이트메어",
							id = "나이트메어",
							asset = "나이트메어",
							statArrows = {
								hp = 3,
								aspd = -1,
								atk = 4,
								distance = 0
							}
						},
						{
							classType = "지원형",
							keepStatArrows = true,
							name = "월광사제",
							id = "월광사제",
							asset = "월광사제",
							statArrows = {
								hp = 1,
								aspd = 0,
								atk = 1,
								distance = 5
							}
						}
					})
				elseif v44 == "경기병" or v44 == "Light Cavalry" or v44 == "경기병 (Light Cavalry)" then
					return fn2({
						{
							classType = "범위형",
							name = "초원 기병",
							id = "초원 기병",
							asset = "초원 기병",
							statArrows = {
								hp = 1,
								aspd = -3,
								atk = 3,
								distance = 0
							}
						},
						{
							classType = "지원형",
							name = "후사르",
							id = "후사르",
							asset = "후사르",
							statArrows = {
								hp = 3,
								aspd = 1,
								atk = 1,
								distance = 0
							}
						}
					})
				end
			end

			if unit.subclass == "철기병" or unit.subclassName == "철기병" or unit.subclassKey == "철기병" or tostring(unit.grade or "") == "advanced" then
				return fn2({
					{
						skillDesc = "엘프 기병으로 전직",
						name = "엘프 기병",
						id = "엘프 기병",
						asset = "엘프 기병",
						skillName = "전직 특성"
					},
					{
						skillDesc = "야만 기병으로 전직",
						name = "야만 기병",
						id = "야만 기병",
						asset = "야만 기병",
						skillName = "전직 특성"
					}
				})
			end

			return fn2({
				{
					skillDesc = "기본 기병 상위 전직",
					name = "돌격병",
					id = "돌격병",
					asset = "돌격병",
					skillName = "전직 특성"
				},
				{
					skillDesc = "도끼 기병으로 전직",
					name = "도끼 기병",
					id = "도끼 기병",
					asset = "도끼 기병",
					skillName = "전직 특성"
				}
			})
		end

		if a1 == 3 then
			for i17, item19 in ipairs({
				"subclass",
				"subclassName",
				"subclassKey"
			}) do
				local v45 = unit[item19]

				if v45 == "페이즈" or v45 == "Phase" or v45 == "페이즈 (Phase)" then
					return fn2({
						{
							classType = "공격형",
							keepStatArrows = true,
							name = "크로노워커",
							id = "크로노워커",
							asset = "크로노워커",
							statArrows = {
								hp = 2,
								aspd = 0,
								atk = 3,
								distance = 1
							}
						}
					})
				end
			end

			local v46 = false

			for i18, item20 in ipairs({
				"subclass",
				"subclassName",
				"subclassKey"
			}) do
				local v47 = unit[item20]

				if v47 == "실반" or v47 == "Sylvan" or v47 == "실반 (Sylvan)" then
					v46 = true

					break
				end
			end

			if v46 or (unit.grade == "prism" or unit.jackpot5th == true) and not unit.subclass and not unit.subclassName and not unit.subclassKey then
				return fn2({
					{
						classType = "방어형",
						keepStatArrows = true,
						name = "숲의 심장",
						id = "숲의 심장",
						asset = "숲의 심장",
						statArrows = {
							hp = 4,
							aspd = 0,
							atk = 3,
							distance = 1
						}
					}
				})
			end

			for i19, item21 in ipairs({
				"subclass",
				"subclassName",
				"subclassKey"
			}) do
				local v48 = unit[item21]

				if v48 == "월광사제" or v48 == "Moon Priestess" or v48 == "월광사제 (Moon Priestess)" then
					return fn2({
						{
							classType = "지원형",
							keepStatArrows = true,
							name = "초승달 여왕",
							id = "초승달 여왕",
							asset = "초승달 여왕",
							statArrows = {
								hp = 3,
								aspd = 1,
								atk = 3,
								distance = 1
							}
						}
					})
				elseif v48 == "나이트메어" or v48 == "Nightmare" or v48 == "나이트메어 (Nightmare)" then
					return fn2({
						{
							classType = "치명형",
							keepStatArrows = true,
							name = "아포칼립스",
							id = "아포칼립스",
							asset = "아포칼립스",
							statArrows = {
								hp = 4,
								aspd = 0,
								atk = 4,
								distance = 0
							}
						}
					})
				elseif v48 == "초원 기병" or v48 == "Steppe Cavalry" or v48 == "초원 기병 (Steppe Cavalry)" then
					return fn2({
						{
							classType = "범위형",
							name = "켄타우로스",
							id = "켄타로우스",
							asset = "켄타로우스",
							statArrows = {
								hp = 3,
								aspd = 1,
								atk = 3,
								distance = 1
							}
						}
					})
				elseif v48 == "후사르" or v48 == "Hussar" or v48 == "후사르 (Hussar)" then
					return fn2({
						{
							classType = "지원형",
							name = "윙드 후사르",
							id = "윙드 후사르",
							asset = "윙드 후사르",
							statArrows = {
								hp = 4,
								aspd = 0,
								atk = 2,
								distance = 0
							}
						}
					})
				end
			end

			local isSubclassMatch33 = unit.subclass == "돌격병" or unit.subclassName == "돌격병" or unit.subclassKey == "돌격병"
			local isSubclassMatch34 = unit.subclass == "엘프 기병" or unit.subclassName == "엘프 기병" or unit.subclassKey == "엘프 기병"
			local isSubclassMatch35 = unit.subclass == "야만 기병" or unit.subclassName == "야만 기병" or unit.subclassKey == "야만 기병"
			local isSubclassMatch36 = unit.subclass == "도끼 기병" or unit.subclassName == "도끼 기병" or unit.subclassKey == "도끼 기병"

			if isSubclassMatch33 then
				return fn2({
					{
						id = "MiniHorseMan03",
						asset = "MiniHorseMan03",
						name = "중기병"
					}
				})
			end

			if isSubclassMatch36 then
				return fn2({
					{
						skillDesc = "무법 기병으로 전직",
						name = "무법 기병",
						id = "무법 기병",
						asset = "무법 기병",
						skillName = "전직 특성"
					}
				})
			end

			if isSubclassMatch35 then
				return fn2({
					{
						skillDesc = "광폭 기병으로 전직",
						name = "광폭 기병",
						id = "광폭 기병",
						asset = "광폭 기병",
						skillName = "전직 특성"
					}
				})
			end

			if isSubclassMatch34 then
				return fn2({
					{
						skillDesc = "하이 엘프 기병으로 전직",
						name = "하이 엘프 기병",
						id = "하이 엘프 기병",
						asset = "하이 엘프 기병",
						skillName = "전직 특성"
					}
				})
			end
		end

		if a1 == 4 then
			local isSubclassMatch37 = unit.subclass == "하이 엘프 기병" or unit.subclassName == "하이 엘프 기병" or unit.subclassKey == "하이 엘프 기병"
			local isSubclassMatch38 = unit.subclass == "광폭 기병" or unit.subclassName == "광폭 기병" or unit.subclassKey == "광폭 기병"

			if isSubclassMatch37 or isSubclassMatch38 then
				return fn2({
					{
						id = "그리즐",
						asset = "그리즐",
						name = "그리즐"
					}
				})
			end

			local isMiniHorseMan03 = unit.subclass == "MiniHorseMan03" or unit.subclassName == "중기병" or unit.subclassKey == "MiniHorseMan03" or unit.subclassKey == "중기병"
			local isSubclassMatch39 = unit.subclass == "워베어" or unit.subclassName == "워베어" or unit.subclassKey == "워베어"

			if isMiniHorseMan03 or isSubclassMatch39 then
				return fn2({
					{
						id = "그리즐",
						asset = "그리즐",
						name = "그리즐"
					}
				})
			end

			local isSubclassMatch40 = unit.subclass == "해골 중기병" or unit.subclassName == "해골 중기병" or unit.subclassKey == "해골 중기병"
			local isSubclassMatch41 = unit.subclass == "엘프 중기병" or unit.subclassName == "엘프 중기병" or unit.subclassKey == "엘프 중기병"

			if isSubclassMatch40 or isSubclassMatch41 then
				return fn2({
					{
						id = "데스 나이트",
						asset = "데스 나이트",
						name = "데스 나이트"
					}
				})
			end
		end

		if a1 == 5 then
			local isSubclassMatch42 = unit.subclass == "데스 나이트" or unit.subclassName == "데스 나이트" or unit.subclassKey == "데스 나이트" or unit.subclass == "Death Knight"

			if unit.subclass == "그리즐" or unit.subclassName == "그리즐" or unit.subclassKey == "그리즐" or unit.subclass == "Grizzle" then
				return fn2({
					{
						id = "우르간",
						asset = "우르간",
						name = "우르간"
					}
				})
			end

			if isSubclassMatch42 then
				return fn2({
					{
						id = "데스 로드",
						asset = "데스 로드",
						name = "데스 로드"
					}
				})
			end
		end

		local v49 = {
			id = "MiniHorseMan03",
			asset = "MiniHorseMan03",
			name = "중기병"
		}
		local v50 = {
			id = "워베어",
			asset = "워베어",
			name = "워베어"
		}

		return fn2({
			v49,
			v50
		})
	end

	return fn2({
		{
			id = "C1",
			name = "클래스 A"
		},
		{
			id = "C2",
			name = "클래스 B"
		},
		{
			id = "C3",
			name = "클래스 C"
		}
	})
end

function M.expandTraitChoices(a1, a2, a3, fn)
	if not a3 or a2 ~= 3 or type(a1) ~= "table" or #a1 == 0 or #a1 >= 3 then
		return a1
	end

	fn = fn or function(a4)
		return love.math.random(a4)
	end

	local list = {}

	for i, item in ipairs(a1) do
		list[#list + 1] = item
	end

	while #list < 3 do
		local v1 = a1[fn(#a1)]
		local v2 = {}

		for k, v in pairs(v1) do
			v2[k] = v
		end

		list[#list + 1] = v2
	end

	return list
end

function M.traitDropArrows(a1, a2, a3)
	local v1 = math.floor((tonumber(a1) or 0) + 0.5)
	local v2 = math.floor((tonumber(a2) or 0) + 0.5)
	local v3 = tonumber(a3)

	if not v3 or v1 <= 0 then
		return nil
	end

	if v2 >= math.floor(v3 + 0.5) or v1 <= v2 then
		return nil
	end

	return -math.min(4, math.floor((v1 - v2) * 10 / v1) + 1)
end

return M
