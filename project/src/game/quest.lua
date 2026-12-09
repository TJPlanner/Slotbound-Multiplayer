if jit then
	jit.off(true, true)
end

local s1 = (function()
	local v1 = {}

	local function fn10(snapshot)
		return {
			completed = false,
			current = 0,
			number = snapshot.number,
			id = snapshot.id,
			name = snapshot.name,
			description = snapshot.description,
			difficulty = snapshot.difficulty,
			objectiveType = snapshot.objectiveType,
			target = snapshot.target,
			appearanceCondition = snapshot.appearanceCondition,
			getProgressText = function(a1)
				return string.format("%d/%d", a1.current, a1.target)
			end,
			isAvailable = function(a1, a2)
				if not a1.appearanceCondition then
					return true
				end

				return a1.appearanceCondition(a2)
			end,
			resetRoundProgress = function(a1)
				a1.current = 0
				a1.completed = false
			end,
			addProgress = function(a1, a2)
				if a1.completed then
					return
				end

				local v2 = a2 or 1

				a1.current = math.min(a1.target, a1.current + v2)
				a1.completed = a1.current >= a1.target
			end,
			setProgress = function(a1, a2)
				if a1.completed then
					return
				end

				a1.current = math.min(a1.target, a2)
				a1.completed = a1.current >= a1.target
			end
		}
	end

	v1.byDifficulty = {
		하 = {
			fn10({
				description = "한 라운드에서 슬롯머신 스핀을 6번 할시",
				name = "한 라운드에 스핀 6회 사용",
				number = 1,
				id = "spin_6_in_one_round",
				target = 6,
				objectiveType = "round_spin_count",
				difficulty = "하"
			}),
			fn10({
				description = "슬롯머신의 스핀을 총 20번 할시",
				name = "슬롯머신 총 20회 스핀",
				number = 2,
				id = "spin_20_total",
				target = 20,
				objectiveType = "total_spin_count",
				difficulty = "하",
				appearanceCondition = function(a1)
					if a1 and a1.activeQuests then
						for k2, v2 in pairs(a1.activeQuests) do
							if v2 == 13 or v2 == 24 then
								return false
							end
						end
					end

					return true
				end
			}),
			fn10({
				description = "보유 정수가 15개 이상을 달성할 경우",
				name = "정수 15 이상 달성",
				number = 3,
				id = "essence_15_total",
				target = 15,
				objectiveType = "essence_count",
				difficulty = "하",
				appearanceCondition = function(a1)
					return (a1.essence or 0) <= 5
				end
			}),
			fn10({
				description = "똑같은 종류의 심볼의 유닛이 4명이나 그 이상을 보유시",
				name = "동일 유닛 4명 소유",
				number = 4,
				id = "same_unit_4",
				target = 4,
				objectiveType = "same_unit_count",
				difficulty = "하",
				appearanceCondition = function(a1)
					return (a1.maxSameCount or 0) <= 3
				end
			}),
			fn10({
				description = "다른 종류 심볼의 유닛이 4명이나 그 이상을 보유시",
				name = "서로 다른 4종 유닛 소유",
				number = 5,
				id = "unique_unit_4",
				target = 4,
				objectiveType = "unique_unit_count",
				difficulty = "하",
				appearanceCondition = function(a1)
					return (a1.uniqueCount or 0) <= 3
				end
			}),
			fn10({
				description = "흡수를 5회나 그 이상 달성시",
				name = "흡수 5회 달성",
				number = 6,
				id = "absorb_5",
				target = 5,
				objectiveType = "total_absorb_count",
				difficulty = "하",
				appearanceCondition = function(a1)
					return (a1.wave or 1) >= 1 and (a1.wave or 1) <= 10
				end
			}),
			fn10({
				description = "3명의 유닛에 각각 흡수를 1회 혹은 그 이상을 할시",
				name = "3명의 유닛에 각각 흡수 1회 이상",
				number = 7,
				id = "3_units_absorbed_once",
				target = 3,
				objectiveType = "units_with_absorb_count",
				difficulty = "하"
			}),
			fn10({
				description = "각인을 3개 이상 장착한 유닛을 보유시",
				name = "각인 3개 이상 장착 유닛 보유",
				number = 8,
				id = "unit_with_3_imprints",
				target = 1,
				objectiveType = "max_imprint_count",
				difficulty = "하",
				appearanceCondition = function(a1)
					return (a1.maxImprintCount or 0) < 2
				end
			}),
			fn10({
				description = "2성으로 전직된 유닛 보유시",
				name = "1성 유닛을 2성까지 성장",
				number = 9,
				id = "rank_up_to_2",
				target = 1,
				objectiveType = "max_rank_count",
				difficulty = "하",
				appearanceCondition = function(a1)
					return (a1.wave or 1) >= 1 and (a1.wave or 1) <= 10
				end
			}),
			fn10({
				description = "전투시 1명 이하로 사망 했을 경우",
				name = "한 웨이브간 전투에서 1명 이하 사망",
				number = 10,
				id = "wave_death_limit_1",
				target = 1,
				objectiveType = "wave_deaths_le_1",
				difficulty = "하",
				appearanceCondition = function(a1)
					return (a1.wave or 1) > 10
				end
			}),
			fn10({
				description = "전투시 1명만 남은채로 승리시",
				name = "마지막 유닛 1명 남은채로 승리",
				number = 11,
				id = "win_with_last_unit",
				target = 1,
				objectiveType = "win_with_one_survivor",
				difficulty = "하",
				appearanceCondition = function(a1)
					return (a1.wave or 1) >= 3
				end
			}),
			fn10({
				description = "종류가 다른 심볼의 3명의 유닛들 1명의 유닛에게 흡수시",
				name = "서로 다른 3종의 유닛을 1명의 유닛에게 흡수",
				number = 12,
				id = "absorb_3_unique_symbols",
				target = 1,
				objectiveType = "absorber_unique_symbols_3",
				difficulty = "하"
			})
		},
		중 = {
			fn10({
				description = "슬롯머신의 스핀을 총 35번 할시",
				name = "슬롯머신 35회 스핀",
				number = 13,
				id = "spin_35_total",
				target = 35,
				objectiveType = "total_spin_count",
				difficulty = "중",
				appearanceCondition = function(a1)
					if a1 and a1.activeQuests then
						for k2, v2 in pairs(a1.activeQuests) do
							if v2 == 2 or v2 == 24 then
								return false
							end
						end
					end

					return true
				end
			}),
			fn10({
				description = "5웨이브 동안 일반 유닛만 사용 할 시",
				name = "5 웨이브 동안 일반 유닛만 사용",
				number = 14,
				id = "normal_units_only_5_waves",
				target = 5,
				objectiveType = "normal_units_only_waves",
				difficulty = "중",
				appearanceCondition = function(a1)
					return a1 and (a1.wave or 1) == 1
				end
			}),
			fn10({
				description = "5 웨이브 동안 흡수를 안할시",
				name = "흡수 없이 5 웨이브 생존",
				number = 15,
				id = "no_absorb_5_waves",
				target = 5,
				objectiveType = "no_absorb_waves",
				difficulty = "중"
			}),
			fn10({
				description = "5 웨이브 동안 넛지를 안 사용할시",
				name = "5 웨이브 동안 넛지 미사용",
				number = 16,
				id = "no_nudge_5_waves",
				target = 5,
				objectiveType = "no_nudge_waves",
				difficulty = "중",
				appearanceCondition = function(a1)
					local Upgrade = require("src.ui.upgrade")

					if Upgrade.getNudgeEnabled then
						return Upgrade.getNudgeEnabled()
					end

					return false
				end
			}),
			fn10({
				description = "고급 이상 유닛만 흡수하여 전직시",
				name = "고급 이상 유닛만 흡수하여 유닛 전직",
				number = 17,
				id = "advanced_promotion",
				target = 1,
				objectiveType = "advanced_promotion",
				difficulty = "중"
			}),
			fn10({
				description = "5 웨이브 동안 상점 미사용시",
				name = "5 웨이브 동안 상점 미사용",
				number = 18,
				id = "no_shop_5_waves",
				target = 5,
				objectiveType = "no_shop_waves",
				difficulty = "중",
				appearanceCondition = function(a1)
					return (a1.wave or 1) > 3
				end
			}),
			fn10({
				description = "5 웨이브 동안 아이템 미사용시",
				name = "5 웨이브 동안 아이템 미사용",
				number = 19,
				id = "no_item_5_waves",
				target = 5,
				objectiveType = "no_item_waves",
				difficulty = "중",
				appearanceCondition = function(a1)
					local ui = a1.ui

					if ui and ui._legacyPurchased then
						for i3, item3 in ipairs(ui._legacyPurchased) do
							if item3.cooldownSec and item3.cooldownSec > 0 then
								return true
							end
						end
					end

					return false
				end
			}),
			fn10({
				description = "전장에 원거리 유닛만 있을 경우",
				name = "원거리 유닛만 유지",
				number = 20,
				id = "ranged_units_only",
				target = 1,
				objectiveType = "ranged_units_only",
				difficulty = "중",
				appearanceCondition = function(a1)
					local battlefield = a1.battlefield

					if battlefield and battlefield.rosterUnits then
						for i3, rosterUnit in ipairs(battlefield.rosterUnits) do
							local role = rosterUnit.role or rosterUnit.base and rosterUnit.base.role
							local distance = rosterUnit.distance or rosterUnit.base and rosterUnit.base.distance or 0

							if not (role == "archer" or role == "mage" or distance >= 100) then
								return true
							end
						end
					end

					return false
				end
			}),
			fn10({
				description = "유닛 5명 이하로 승리시",
				name = "유닛 5명 이하로 승리",
				number = 21,
				id = "win_with_5_or_fewer_units",
				target = 1,
				objectiveType = "win_with_5_or_fewer_units",
				difficulty = "중",
				appearanceCondition = function(a1)
					return (a1.wave or 1) > 5
				end
			}),
			fn10({
				description = "웨이브 카운터 전투 시작 2초전에 슬롯머신 스핀 돌렸는데 당첨될시",
				name = "전투 시작 직전 스핀으로 당첨 만들기",
				number = 22,
				id = "clutch_win",
				target = 1,
				objectiveType = "clutch_win",
				difficulty = "중"
			}),
			fn10({
				description = "3성 유닛 없이 10 웨이브 도달시",
				name = "3성 유닛 없이 10 웨이브 도달",
				number = 23,
				id = "reach_wave_10_no_3_star",
				target = 10,
				objectiveType = "reach_wave_10_no_3_star",
				difficulty = "중",
				appearanceCondition = function(a1)
					return a1 and (a1.wave or 1) == 1
				end
			})
		},
		상 = {
			fn10({
				description = "슬롯머신의 스핀을 총 60번 할시",
				name = "슬롯머신 60회 스핀",
				number = 24,
				id = "spin_60_total",
				target = 60,
				objectiveType = "total_spin_count",
				difficulty = "상",
				appearanceCondition = function(a1)
					if a1 and a1.activeQuests then
						for k2, v2 in pairs(a1.activeQuests) do
							if v2 == 2 or v2 == 13 then
								return false
							end
						end
					end

					return true
				end
			}),
			fn10({
				description = "체력이 1인 상태로 웨이브를 승리하거나 체력을 1만 남기고 웨이브 승리시",
				name = "체력 1 로 웨이브 승리",
				number = 25,
				id = "win_with_1_hp",
				target = 1,
				objectiveType = "win_with_1_hp",
				difficulty = "상"
			}),
			fn10({
				description = "일반 희귀도 유닛만으로 심판 웨이브 클리어시",
				name = "일반 유닛만으로 심판 웨이브 클리어",
				number = 26,
				id = "normal_units_only_judgement",
				target = 1,
				objectiveType = "normal_units_only_judgement",
				difficulty = "상",
				appearanceCondition = function(a1)
					return a1 and (a1.wave or 1) == 1
				end
			}),
			fn10({
				description = "전장에 4성 이상 유닛 1명만으로 웨이브 승리시",
				name = "4성 이상 유닛 1명만으로 웨이브 승리",
				number = 27,
				id = "win_with_one_4_star",
				target = 1,
				objectiveType = "win_with_one_4_star",
				difficulty = "상",
				appearanceCondition = function(a1)
					if not a1 or (a1.wave or 1) > 15 then
						return false
					end

					local battlefield = a1.battlefield

					if battlefield and battlefield.rosterUnits then
						for i3, rosterUnit in ipairs(battlefield.rosterUnits) do
							if (rosterUnit.rank or 1) >= 4 then
								return true
							end
						end
					end

					return false
				end
			}),
			fn10({
				description = "유닛 3명 이하로 승리시",
				name = "유닛 3명 이하로 승리",
				number = 28,
				id = "win_with_3_or_fewer_units",
				target = 1,
				objectiveType = "win_with_3_or_fewer_units",
				difficulty = "상",
				appearanceCondition = function(a1)
					return (a1.wave or 1) > 5
				end
			})
		}
	}
	v1.roundSpinQuest = v1.byDifficulty.하[1]

	function v1.onRoundStart()
		for k2, v2 in pairs(v1.byDifficulty) do
			for i3, item3 in ipairs(v2) do
				if item3.objectiveType == "round_spin_count" then
					item3:resetRoundProgress()
				end
			end
		end
	end

	function v1.resetAllProgress()
		for k2, v2 in pairs(v1.byDifficulty) do
			for i3, item3 in ipairs(v2) do
				item3:resetRoundProgress()
			end
		end
	end

	function v1.exportState()
		local v3 = {}

		for k2, v2 in pairs(v1.byDifficulty) do
			for i3, item3 in ipairs(v2) do
				if item3.id then
					v3[item3.id] = {
						current = math.max(0, tonumber(item3.current or 0) or 0),
						completed = item3.completed == true
					}
				end
			end
		end

		return v3
	end

	function v1.importState(a1)
		v1.resetAllProgress()

		if type(a1) ~= "table" then
			return false
		end

		for k2, v2 in pairs(v1.byDifficulty) do
			for i3, item3 in ipairs(v2) do
				local id = item3.id and a1[item3.id] or nil

				if type(id) == "table" then
					item3.current = math.max(0, math.min(item3.target or math.huge, tonumber(id.current or 0) or 0))
					item3.completed = id.completed == true or item3.current >= (item3.target or math.huge)
				end
			end
		end

		return true
	end

	function v1.onSpinUsed(a1)
		local v3 = a1 or 1

		for k2, v2 in pairs(v1.byDifficulty) do
			for i3, item3 in ipairs(v2) do
				if item3.objectiveType == "round_spin_count" or item3.objectiveType == "total_spin_count" then
					item3:addProgress(v3)
				end
			end
		end
	end

	function v1.onEssenceChange(a1)
		for k2, v2 in pairs(v1.byDifficulty) do
			for i3, item3 in ipairs(v2) do
				if item3.objectiveType == "essence_count" then
					item3:setProgress(a1)
				end
			end
		end
	end

	function v1.onUnitsChange(a1)
		for k2, v2 in pairs(v1.byDifficulty) do
			for i3, item3 in ipairs(v2) do
				if item3.objectiveType == "same_unit_count" then
					item3:setProgress(a1)
				end
			end
		end
	end

	function v1.onUniqueUnitsChange(a1)
		for k2, v2 in pairs(v1.byDifficulty) do
			for i3, item3 in ipairs(v2) do
				if item3.objectiveType == "unique_unit_count" then
					item3:setProgress(a1)
				end
			end
		end
	end

	function v1.onNudgeUsed()
		for k2, v2 in pairs(v1.byDifficulty) do
			for i3, item3 in ipairs(v2) do
				if item3.objectiveType == "no_nudge_waves" then
					item3:setProgress(0)
				end
			end
		end
	end

	function v1.onShopUsed()
		for k2, v2 in pairs(v1.byDifficulty) do
			for i3, item3 in ipairs(v2) do
				if item3.objectiveType == "no_shop_waves" then
					item3:setProgress(0)
				end
			end
		end
	end

	function v1.onItemUsed()
		for k2, v2 in pairs(v1.byDifficulty) do
			for i3, item3 in ipairs(v2) do
				if item3.objectiveType == "no_item_waves" then
					item3:setProgress(0)
				end
			end
		end
	end

	function v1.onClutchWin()
		for k2, v2 in pairs(v1.byDifficulty) do
			for i3, item3 in ipairs(v2) do
				if item3.objectiveType == "clutch_win" then
					item3:setProgress(1)
				end
			end
		end
	end

	function v1.onRosterCompositionChange(a1, a2)
		for k2, v2 in pairs(v1.byDifficulty) do
			for i3, item3 in ipairs(v2) do
				if item3.objectiveType == "ranged_units_only" then
					if not a2 or not not a1 then
						item3:setProgress(0)
					else
						item3:setProgress(1)
					end
				end
			end
		end
	end

	function v1.onAbsorb()
		for k2, v2 in pairs(v1.byDifficulty) do
			for i3, item3 in ipairs(v2) do
				if item3.objectiveType == "total_absorb_count" then
					item3:addProgress(1)
				elseif item3.objectiveType == "no_absorb_waves" then
					item3:setProgress(0)
				end
			end
		end
	end

	function v1.onAdvancedPromotion()
		for k2, v2 in pairs(v1.byDifficulty) do
			for i3, item3 in ipairs(v2) do
				if item3.objectiveType == "advanced_promotion" then
					item3:addProgress(1)
				end
			end
		end
	end

	function v1.onRosterAbsorbChange(a1)
		for k2, v2 in pairs(v1.byDifficulty) do
			for i3, item3 in ipairs(v2) do
				if item3.objectiveType == "units_with_absorb_count" then
					item3:setProgress(a1)
				end
			end
		end
	end

	function v1.onWaveEnd(opts)
		local allyDeaths = opts and opts.allyDeaths or 0
		local survivors = opts and opts.survivors or 0
		local v3 = (opts and opts.victory) == true
		local v4 = (opts and opts.usedOnlyNormalUnits) == true

		for k2, v2 in pairs(v1.byDifficulty) do
			for i3, item3 in ipairs(v2) do
				if item3.objectiveType == "wave_deaths_le_1" then
					if v3 and allyDeaths <= 1 then
						item3:setProgress(1)
					end
				elseif item3.objectiveType == "win_with_one_survivor" then
					if v3 and survivors == 1 then
						item3:setProgress(1)
					end
				elseif item3.objectiveType == "win_with_1_hp" then
					if v3 and opts and opts.basehp == 1 then
						item3:setProgress(1)
					end
				elseif item3.objectiveType == "normal_units_only_judgement" then
					if v3 and opts and opts.waveId and opts.waveId % 10 == 5 and v4 then
						item3:setProgress(1)
					end
				elseif item3.objectiveType == "win_with_one_4_star" then
					if v3 and opts and opts.rosterCount == 1 and opts.maxRank and opts.maxRank >= 4 then
						item3:setProgress(1)
					end
				elseif item3.objectiveType == "win_with_3_or_fewer_units" then
					if v3 and opts and opts.rosterCount and opts.rosterCount <= 3 then
						item3:setProgress(1)
					end
				elseif item3.objectiveType == "normal_units_only_waves" then
					if v3 then
						if v4 then
							item3:addProgress(1)
						else
							item3:setProgress(0)
						end
					end
				elseif item3.objectiveType == "no_absorb_waves" then
					if v3 then
						item3:addProgress(1)
					end
				elseif item3.objectiveType == "no_nudge_waves" then
					if v3 then
						item3:addProgress(1)
					end
				elseif item3.objectiveType == "no_shop_waves" then
					if v3 then
						item3:addProgress(1)
					end
				elseif item3.objectiveType == "no_item_waves" then
					if v3 then
						item3:addProgress(1)
					end
				elseif item3.objectiveType == "ranged_only" then
					if v3 and opts.hasRanged and not opts.hasMelee then
						item3:setProgress(1)
					end
				elseif item3.objectiveType == "win_with_5_or_fewer_units" then
					if v3 and (opts.rosterCount or 0) <= 5 then
						item3:setProgress(1)
					end
				elseif item3.objectiveType == "reach_wave_10_no_3_star" and v3 then
					if (opts.maxRank or 0) < 3 then
						item3:setProgress(opts.waveId or 0)
					else
						item3:setProgress(0)
					end
				end
			end
		end
	end

	function v1.onMaxImprintsChange(a1)
		for k2, v2 in pairs(v1.byDifficulty) do
			for i3, item3 in ipairs(v2) do
				if item3.objectiveType == "max_imprint_count" then
					if not (a1 >= 3) then
						item3:setProgress(0)
					else
						item3:setProgress(1)
					end
				end
			end
		end
	end

	function v1.onMaxRankChange(a1)
		for k2, v2 in pairs(v1.byDifficulty) do
			for i3, item3 in ipairs(v2) do
				if item3.objectiveType == "max_rank_count" then
					if a1 >= 2 then
						item3:setProgress(1)
					else
						item3:setProgress(0)
					end
				end
			end
		end
	end

	function v1.onMaxAbsorbedUniqueSymbolsChange(symbol)
		for k2, v2 in pairs(v1.byDifficulty) do
			for i3, item3 in ipairs(v2) do
				if item3.objectiveType == "absorber_unique_symbols_3" then
					if symbol >= 3 then
						item3:setProgress(1)
					else
						item3:setProgress(0)
					end
				end
			end
		end
	end

	return v1
end)()
local M = {
	byDifficulty = {
		하 = {},
		중 = {},
		상 = {},
		S = {}
	},
	byId = {}
}
local Faction = require("src.data.faction")
local Machines = require("src.game.machines")
local s2 = {
	C = "하",
	S = "S",
	A = "상",
	B = "중"
}
local s3 = {
	W = true,
	D = true,
	A = true,
	S = true,
	M = true,
	H = true
}

M.definitions = {
	{
		name = "수확",
		event = "win",
		id = "C01",
		kind = "count",
		within = 6,
		n = 6
	},
	{
		name = "첫 전직",
		event = "rank2",
		id = "C02",
		kind = "count",
		within = 4,
		n = 1
	},
	{
		name = "숙련자",
		event = "imprints2",
		id = "C03",
		kind = "count",
		within = 5,
		n = 1
	},
	{
		name = "집중 흡수",
		event = "absorb",
		id = "C04",
		kind = "count",
		within = 6,
		n = 5
	},
	{
		name = "굳건한 셋",
		id = "C05",
		maxWave = 150,
		kind = "streak",
		n = 3,
		conditions = {
			deaths = 1
		}
	},
	{
		name = "건강한 셋",
		id = "C06",
		maxWave = 150,
		kind = "streak",
		n = 3,
		conditions = {
			hp = 0.7
		}
	},
	{
		name = "손대지 않는 승부",
		id = "C07",
		kind = "streak",
		n = 4,
		conditions = {
			zero = "nudge"
		}
	},
	{
		name = "상점 없는 원정",
		id = "C08",
		kind = "streak",
		n = 4,
		conditions = {
			zero = "shop"
		}
	},
	{
		name = "올인",
		event = "spin",
		id = "C09",
		kind = "wave",
		n = 5
	},
	{
		minWave = 2,
		name = "비축 자금",
		id = "C10",
		kind = "streak",
		n = 3,
		conditions = {
			gold = 500
		}
	},
	{
		name = "같은 깃발",
		id = "C11",
		kind = "streak",
		makeup = true,
		n = 3,
		conditions = {
			same = 3
		}
	},
	{
		gate = "judgment",
		name = "가벼운 심판",
		kind = "gate",
		id = "C12",
		maxWave = 150,
		n = 1,
		conditions = {
			deaths = 1
		}
	},
	{
		gate = "judgment",
		name = "건강한 심판",
		kind = "gate",
		id = "C13",
		maxWave = 150,
		n = 1,
		conditions = {
			hp = 0.5
		}
	},
	{
		gate = "judgment",
		name = "신병 둘",
		kind = "gate",
		id = "C14",
		maxWave = 5,
		n = 1,
		conditions = {
			recruits = 2
		}
	},
	{
		gate = "judgment",
		name = "네 계열의 심판",
		kind = "gate",
		id = "C15",
		makeup = true,
		minWave = 6,
		n = 1,
		conditions = {
			families = 4
		}
	},
	{
		name = "한 번에 둘",
		event = "win",
		id = "C16",
		kind = "wave",
		within = 4,
		n = 2
	},
	{
		name = "두 칸의 차이",
		event = "assist",
		id = "C17",
		kind = "count",
		within = 7,
		n = 2
	},
	{
		name = "다섯의 대열",
		id = "C18",
		kind = "streak",
		makeup = true,
		n = 4,
		conditions = {
			units_min = 5
		}
	},
	{
		name = "도박사의 본능",
		event = "poorwin",
		id = "C19",
		kind = "count",
		within = 3,
		n = 1
	},
	{
		name = "홀수의 법칙",
		id = "C20",
		kind = "streak",
		makeup = true,
		n = 3,
		conditions = {
			odd = true
		}
	},
	{
		name = "쏟아지는 수확",
		event = "win",
		id = "B01",
		kind = "count",
		within = 8,
		n = 9
	},
	{
		name = "두 명의 2성",
		event = "rank2",
		id = "B02",
		kind = "count",
		within = 8,
		n = 2
	},
	{
		name = "깊어진 각인",
		event = "imprint3",
		id = "B03",
		kind = "count",
		within = 5,
		n = 1
	},
	{
		name = "흠 없는 셋",
		id = "B04",
		maxWave = 150,
		kind = "streak",
		n = 3,
		conditions = {
			deaths = 0
		}
	},
	{
		name = "건강한 넷",
		id = "B05",
		maxWave = 120,
		kind = "streak",
		n = 4,
		conditions = {
			hp = 0.7
		}
	},
	{
		name = "봉인된 넛지",
		id = "B06",
		kind = "streak",
		n = 5,
		conditions = {
			zero = "nudge"
		}
	},
	{
		name = "자급자족",
		id = "B07",
		kind = "streak",
		n = 6,
		conditions = {
			zero = "shop"
		}
	},
	{
		name = "세 베테랑",
		id = "B08",
		kind = "streak",
		makeup = true,
		n = 3,
		conditions = {
			rank2 = 3
		}
	},
	{
		name = "세 칸의 차이",
		event = "assist",
		id = "B09",
		kind = "count",
		within = 8,
		n = 3
	},
	{
		minWave = 2,
		name = "전쟁 자금",
		id = "B10",
		kind = "streak",
		n = 3,
		conditions = {
			gold = 1200
		}
	},
	{
		name = "한 번에 셋",
		event = "win",
		id = "B11",
		kind = "wave",
		n = 3
	},
	{
		gate = "judgment",
		name = "무손실 공략",
		kind = "gate",
		id = "B12",
		maxWave = 120,
		n = 1,
		conditions = {
			deaths = 0
		}
	},
	{
		gate = "boss",
		name = "보스 공략",
		kind = "gate",
		id = "B13",
		n = 1,
		conditions = {
			deaths = 1
		}
	},
	{
		gate = "boss",
		name = "2성의 저력",
		kind = "gate",
		id = "B14",
		makeup = true,
		n = 1,
		conditions = {
			rank2 = 2
		}
	},
	{
		gate = "judgment",
		name = "거뜬한 심판",
		kind = "gate",
		id = "B15",
		maxWave = 120,
		n = 1,
		conditions = {
			hp = 0.7
		}
	},
	{
		gate = "judgment",
		name = "같은 깃발의 심판",
		kind = "gate",
		id = "B16",
		makeup = true,
		minWave = 6,
		n = 1,
		conditions = {
			same = 4
		}
	},
	{
		name = "결속",
		id = "B17",
		kind = "streak",
		makeup = true,
		n = 3,
		conditions = {
			synergy = {
				1
			}
		}
	},
	{
		name = "두 줄의 행운",
		event = "win",
		id = "B18",
		kind = "spin",
		within = 7,
		n = 2
	},
	{
		name = "운명의 선택",
		event = "families",
		id = "B19",
		kind = "spin",
		within = 8,
		n = 2
	},
	{
		name = "구사일생",
		event = "lastone",
		id = "B20",
		kind = "count",
		within = 10,
		n = 1
	},
	{
		gate = "judgment",
		name = "신병 훈련소",
		kind = "gate",
		id = "B21",
		makeup = true,
		minWave = 6,
		n = 1,
		conditions = {
			rank1 = 3
		}
	},
	{
		name = "릴레이 경주",
		id = "B22",
		kind = "streak",
		n = 3,
		conditions = {
			relay = true
		}
	},
	{
		name = "폭풍 수확",
		event = "win",
		id = "A01",
		kind = "count",
		within = 8,
		n = 11
	},
	{
		name = "완성형",
		event = "rank3",
		id = "A02",
		fresh = true,
		kind = "count",
		within = 10,
		n = 1
	},
	{
		name = "각인의 달인",
		event = "imprint4",
		id = "A03",
		kind = "count",
		within = 7,
		n = 1
	},
	{
		minWave = 11,
		name = "흠 없는 다섯",
		id = "A04",
		kind = "streak",
		maxWave = 120,
		n = 5,
		conditions = {
			deaths = 0
		}
	},
	{
		name = "압도적 셋",
		id = "A05",
		maxWave = 120,
		kind = "streak",
		n = 3,
		conditions = {
			hp = 0.8
		}
	},
	{
		name = "네 칸의 차이",
		event = "assist",
		id = "A06",
		kind = "count",
		within = 9,
		n = 4
	},
	{
		name = "고립된 원정",
		id = "A07",
		kind = "streak",
		n = 5,
		conditions = {
			zero = {
				"nudge",
				"shop"
			}
		}
	},
	{
		gate = "boss",
		name = "다섯 계열의 보스",
		kind = "gate",
		id = "A08",
		makeup = true,
		n = 1,
		conditions = {
			families = 5
		}
	},
	{
		name = "한 번에 네 줄",
		event = "line",
		id = "A09",
		kind = "wave",
		n = 4
	},
	{
		minWave = 2,
		name = "잠긴 금고",
		id = "A10",
		kind = "streak",
		n = 3,
		conditions = {
			gold = 2000
		}
	},
	{
		name = "끈질긴 여섯",
		id = "A11",
		maxWave = 120,
		kind = "streak",
		n = 6,
		conditions = {
			deaths = 1
		}
	},
	{
		gate = "boss",
		name = "압도적 공략",
		kind = "gate",
		id = "A12",
		n = 1,
		conditions = {
			hp = 0.5
		}
	},
	{
		gate = "boss",
		name = "무손실 보스",
		kind = "gate",
		id = "A13",
		n = 1,
		conditions = {
			deaths = 0
		}
	},
	{
		gate = "boss",
		name = "같은 깃발의 보스",
		kind = "gate",
		id = "A14",
		makeup = true,
		n = 1,
		conditions = {
			same = 5
		}
	},
	{
		name = "깊어진 각인 둘",
		event = "imprint3",
		id = "A15",
		kind = "count",
		within = 8,
		n = 2
	},
	{
		name = "이중 결속",
		id = "A16",
		kind = "streak",
		makeup = true,
		n = 3,
		conditions = {
			synergy = {
				1,
				1
			}
		}
	},
	{
		gate = "boss",
		name = "여섯 개의 운명",
		kind = "gate",
		id = "A17",
		makeup = true,
		n = 1,
		conditions = {
			families = 6
		}
	},
	{
		name = "여섯 계열의 축복",
		event = "summonfamily",
		id = "A18",
		kind = "count",
		within = 10,
		n = 6
	},
	{
		gate = "judgment",
		name = "연속 공략",
		kind = "gate",
		id = "S01",
		maxWave = 120,
		n = 2,
		conditions = {
			deaths = 0
		}
	},
	{
		name = "끝없는 수확",
		event = "win",
		id = "S02",
		kind = "count",
		within = 10,
		n = 16
	},
	{
		minWave = 11,
		name = "끈질긴 일곱",
		id = "S03",
		kind = "streak",
		maxWave = 120,
		n = 7,
		conditions = {
			deaths = 1
		}
	},
	{
		name = "각인의 정점",
		event = "imprint5",
		id = "S04",
		kind = "count",
		within = 9,
		n = 1
	},
	{
		name = "세 명의 2성",
		event = "rank2",
		id = "S05",
		kind = "count",
		within = 10,
		n = 3
	},
	{
		minWave = 11,
		event = "rank3",
		id = "S06",
		kind = "count",
		name = "두 명의 완성형",
		within = 14,
		n = 2
	},
	{
		minWave = 11,
		name = "철벽의 다섯",
		id = "S07",
		kind = "streak",
		maxWave = 120,
		n = 5,
		conditions = {
			hp = 0.7
		}
	},
	{
		minWave = 11,
		name = "결속된 군단",
		id = "S08",
		kind = "streak",
		maxWave = 120,
		n = 5,
		conditions = {
			deaths = 1,
			synergy = {
				1,
				1
			}
		}
	}
}

local function fn1(a1, a2)
	if type(a1) ~= "table" then
		return a1
	end

	a2 = a2 or {}

	if a2[a1] then
		return a2[a1]
	end

	local v1 = {}

	a2[a1] = v1

	for k2, v2 in pairs(a1) do
		v1[k2] = fn1(v2, a2)
	end

	return v1
end

local function fn2(a1)
	local count = 0

	for idx2 in pairs(a1 or {}) do
		count = count + 1
	end

	return count
end

local function fn3(a1)
	local v1 = 0

	for k2, v2 in pairs(a1.imprints or {}) do
		if v2 then
			v1 = math.max(v1, tonumber(v2.level) or 1)
		end
	end

	return v1
end

local s4 = {
	rank2 = function(a1)
		return (tonumber(a1.rank) or 1) >= 2
	end,
	rank3 = function(a1)
		return (tonumber(a1.rank) or 1) >= 3
	end,
	imprints2 = function(a1)
		local count = 0

		for k2, v2 in pairs(a1.imprints or {}) do
			if v2 then
				count = count + 1
			end
		end

		return count >= 2
	end,
	imprint2 = function(a1)
		return fn3(a1) >= 2
	end,
	imprint3 = function(a1)
		return fn3(a1) >= 3
	end,
	imprint4 = function(a1)
		return fn3(a1) >= 4
	end,
	imprint5 = function(a1)
		return fn3(a1) >= 5
	end
}

M.UNIT_TEST = s4

local function fn4(waveId, a1)
	return a1 == "boss" and waveId % 10 == 0 or a1 == "judgment" and waveId % 10 == 5 or a1 == "any" and waveId % 5 == 0
end

local function fn5(a1, a2, a3, a4)
	local count = 0

	for waveId = a1, a2 do
		if fn4(waveId, a3) then
			count = count + 1

			if a4 <= count then
				break
			end
		end
	end

	return count
end

function M.get(a1)
	if M.byId[a1] then
		return M.byId[a1]
	end

	for k2, v2 in pairs(s1.byDifficulty) do
		for i3, item3 in ipairs(v2) do
			if item3.number == a1 then
				return item3
			end
		end
	end
end

M.runtime = {
	counts = {}
}

function M.currentWave()
	local runtime = M.runtime

	if runtime.start and runtime.wave then
		return runtime.wave
	end

	local bf = runtime.bf

	return (bf and bf.wave and bf.wave.id or 0) + 1
end

for i, definition in ipairs(M.definitions) do
	definition.conditions = definition.conditions or {}
	definition.number = definition.id
	definition.grade = definition.id:sub(1, 1)
	definition.difficulty = s2[definition.grade]
	definition.target = definition.kind == "spin" and 1 or definition.n
	definition.current = 0
	definition.completed = false
	definition.failed = false
	definition.history = {}

	function definition.resetRoundProgress(self)
		self.current = 0
		self.completed = false
		self.failed = false
		self.history = {}
		self.completedWave = nil
		self.seen = nil
		self.familiesSeen = nil
	end

	function definition.getProgressText(self)
		return string.format("%d/%d", self.current, self.target)
	end

	function definition.setProgress(self, a1)
		self.current = math.max(0, math.min(self.target, a1))

		local v1 = self.current >= self.target

		if v1 and not self.completed then
			self.completedWave = M.currentWave()

			require("src.game.achievements").onQuestDone(self.id)
		end

		self.completed = v1
	end

	function definition.addProgress(self, a1)
		if not self.completed and not self.failed then
			self:setProgress(self.current + (a1 or 1))
		end
	end

	function definition.isAvailable(unit, a1)
		return M.isAvailable(unit, a1)
	end

	function definition.appearanceCondition(a1)
		return definition:isAvailable(a1)
	end

	M.byId[definition.id] = definition

	table.insert(M.byDifficulty[definition.difficulty], definition)
end

M.roundSpinQuest = s1.roundSpinQuest

function M.context(a1, bf, a2)
	local v1 = {
		coins = 0,
		initial = false,
		ui = a1,
		battlefield = bf,
		roster = bf and bf.rosterUnits or {},
		difficulty = bf and bf.difficulty or 1,
		wave = (bf and bf.wave and bf.wave.id or 0) + 1,
		essence = bf and bf.essence or 0,
		machine = Machines.get()
	}
	local gSlotQuestContext = rawget(_G, "__slotQuestContext")

	if gSlotQuestContext then
		local v4 = gSlotQuestContext()

		if v4 and v4.battlefield == bf then
			for k2, v2 in pairs(v4) do
				v1[k2] = v2
			end
		end
	end

	for k3, v3 in pairs(a2 or {}) do
		v1[k3] = v3
	end

	v1.finalWave = v1.endless and math.huge or v1.finalWave or v1.difficulty * 10
	v1.roster = v1.battlefield and v1.battlefield.rosterUnits or v1.roster or {}

	return v1
end

local function fn6(a1)
	return a1.endless and math.huge or a1.finalWave - 1
end

function M.cycleEnd(self)
	return math.min(fn6(self), math.ceil(self.wave / 10) * 10)
end

function M.bind(a1, a2)
	M.runtime.ui = a1
	M.runtime.bf = a2
end

function M.resetAllProgress()
	s1.resetAllProgress()

	for i3, definition2 in ipairs(M.definitions) do
		definition2:resetRoundProgress()

		definition2.assignedWave = nil
		definition2.deadline = nil
		definition2.machine = nil
	end

	M.runtime = {
		counts = {}
	}
end

function M.onRoundStart()
	s1.onRoundStart()
end

function M.action(a1, a2)
	local runtime = M.runtime

	if not runtime.ui or not runtime.ui._stoneInitialized then
		return
	end

	runtime.counts[a1] = (runtime.counts[a1] or 0) + (a2 or 1)
end

local function fn7()
	local runtime = M.runtime
	local list = {}

	if not runtime.ui or not runtime.ui._stoneInitialized then
		return list, 0, 0
	end

	local v1 = M.currentWave()
	local v3 = fn6(M.context(runtime.ui, runtime.bf))

	for k2, v2 in pairs(runtime.ui._stoneQuests or {}) do
		local byId = M.byId[v2]

		if byId and byId.assignedWave and v1 >= byId.assignedWave and v1 <= v3 and not byId.completed and not byId.failed and (not byId.deadline or not (v1 > byId.deadline)) then
			list[#list + 1] = byId
		end
	end

	return list, v1, v3
end

function M.progress(a1, a2, a3)
	local runtime = M.runtime

	for i3, item3 in ipairs((fn7())) do
		if item3.event == a1 then
			if item3.kind == "count" then
				item3:setProgress(item3.current + (a2 or 1))
			elseif item3.kind == "wave" then
				item3:setProgress(runtime.counts[a1] or 0)
			elseif item3.kind == "spin" and (a3 or 0) >= item3.n then
				item3:setProgress(1)
			end
		end
	end
end

function M.onSlotWin(self)
	if not self or not self.won or self.stonePack then
		return
	end

	local newWinningLines = self.newWinningLines or self.winningLines or {}
	local v1 = math.max(1, #newWinningLines)
	local v2 = self.allWinningLinesAfterNudge ~= nil

	M.action("win")
	M.progress("win", 1, v1)
	M.action("line", v1)
	M.progress("line", v1)

	if v2 then
		M.action("assist")
		M.progress("assist", 1, v1)
	end

	local gSlotQuestContext = rawget(_G, "__slotQuestContext")
	local v3 = gSlotQuestContext and gSlotQuestContext()

	if v3 and (tonumber(v3.coins) or math.huge) <= 200 then
		M.action("poorwin")
		M.progress("poorwin", 1)
	end

	local seen = {}
	local count = 0

	for i3, newWinningLine in ipairs(newWinningLines) do
		local symbolsByLine = self.symbolsByLine and self.symbolsByLine[newWinningLine]

		if s3[symbolsByLine] and not seen[symbolsByLine] then
			seen[symbolsByLine] = true
			count = count + 1
		end
	end

	M.progress("families", 1, count)

	if count > 0 then
		for i4, item3 in ipairs((fn7())) do
			if item3.event == "summonfamily" then
				item3.familiesSeen = item3.familiesSeen or {}

				for idx2 in pairs(seen) do
					item3.familiesSeen[idx2] = true
				end

				item3:setProgress(fn2(item3.familiesSeen))
			end
		end
	end
end

function M.refreshRoster()
	local runtime = M.runtime

	if not runtime.ui or not runtime.ui._stoneInitialized or not runtime.bf then
		return
	end

	local rosterUnits = runtime.bf.rosterUnits or {}
	local seen = {}

	for i3, item3 in ipairs((fn7())) do
		seen[item3] = true
	end

	for k2, v2 in pairs(runtime.ui._stoneQuests or {}) do
		local byId = M.byId[v2]
		local event = byId and s4[byId.event]

		if event and byId.assignedWave and not byId.completed and not byId.failed then
			if not byId.seen then
				byId.seen = setmetatable({}, {
					__mode = "k"
				})

				for i4, rosterUnit in ipairs(rosterUnits) do
					if event(rosterUnit) then
						byId.seen[rosterUnit] = true
					end
				end
			elseif seen[byId] then
				for i5, rosterUnit2 in ipairs(rosterUnits) do
					if not byId.seen[rosterUnit2] and event(rosterUnit2) then
						byId.seen[rosterUnit2] = true

						byId:setProgress(byId.current + 1)
					end
				end
			end
		end
	end
end

function M.onSpinUsed(a1, a2)
	s1.onSpinUsed(a1)

	if not a2 then
		M.action("spin", a1)
		M.progress("spin", a1)
	end
end

function M.onNudgeUsed()
	s1.onNudgeUsed()
	M.action("nudge")
end

function M.onBlastUsed()
	M.action("blast")
end

function M.onShopUsed()
	s1.onShopUsed()
	M.action("shop")
end

function M.onAbsorb()
	s1.onAbsorb()
	M.action("absorb")
	M.progress("absorb", 1)
end

function M.onAcquire(a1, a2)
	if M.runtime.bf == a1 then
		M.action("acquire", a2)
	end
end

for j, item in ipairs({
	"onEssenceChange",
	"onUnitsChange",
	"onUniqueUnitsChange",
	"onItemUsed",
	"onClutchWin",
	"onRosterCompositionChange",
	"onAdvancedPromotion",
	"onRosterAbsorbChange",
	"onMaxImprintsChange",
	"onMaxAbsorbedUniqueSymbolsChange"
}) do
	M[item] = s1[item]
end

function M.onMaxRankChange(a1)
	s1.onMaxRankChange(a1)
	M.refreshRoster()
end

function M.features(self)
	local v1 = {
		rank2 = 0,
		rank1 = 0,
		evenLV = 0,
		units = #self.roster,
		families = {},
		ranks = {},
		coins = self.coins or 0,
		essence = self.essence or 0,
		factions = Faction.countUniqueTypes(self.roster),
		tiers = {}
	}

	for i3, item3 in ipairs(self.roster) do
		if s3[item3.sym] then
			v1.families[item3.sym] = (v1.families[item3.sym] or 0) + 1
		end

		local rank = tonumber(item3.rank) or 1

		v1.ranks[#v1.ranks + 1] = rank

		if rank == 1 then
			v1.rank1 = v1.rank1 + 1
		end

		if rank >= 2 then
			v1.rank2 = v1.rank2 + 1
		end

		if math.max(1, math.floor(tonumber(item3.absorbLV) or 1)) % 2 == 0 then
			v1.evenLV = v1.evenLV + 1
		end
	end

	for k2, v2 in pairs(v1.factions) do
		local v4 = 0

		for i4, getThreshold in ipairs(Faction.getThresholds(k2) or {}) do
			if getThreshold <= v2 then
				v4 = i4
			end
		end

		v1.tiers[#v1.tiers + 1] = v4
	end

	table.sort(v1.tiers, function(a, b)
		return b < a
	end)

	v1.familyCount = fn2(v1.families)
	v1.maxSame = 0

	for k3, v3 in pairs(v1.families) do
		v1.maxSame = math.max(v1.maxSame, v3)
	end

	return v1
end

function M.beginBattle(bf, a1)
	if M.runtime.bf ~= bf then
		return
	end

	local v1 = a1 or M.context(M.runtime.ui, bf)

	M.refreshRoster()

	local runtime = M.runtime

	runtime.start = M.features(v1)
	runtime.wave = bf.wave.id
	runtime.refs = {}
	runtime.dead = {}
	runtime.ending = nil
	runtime.names = {}

	for i3, item3 in ipairs(v1.roster) do
		runtime.refs[i3] = item3.allyRef
		runtime.names[i3] = tostring(item3.subclassName or item3.subclass or item3.name or item3.sym or i3)
	end
end

function M.onDeath(a1, a2)
	local runtime = M.runtime

	if runtime.bf ~= a1 then
		return
	end

	for k2, v2 in pairs(runtime.refs or {}) do
		if v2 == a2 then
			runtime.dead[a2] = true

			break
		end
	end
end

function M.captureEnd(a1)
	local runtime = M.runtime

	if runtime.bf ~= a1 or not runtime.start then
		return
	end

	local v1 = {
		survivors = 0,
		hp = 1,
		recruits = 0,
		deaths = fn2(runtime.dead)
	}
	local total = 0
	local total2 = 0
	local v2 = 0

	for i3 = 1, runtime.start.units do
		local refs = runtime.refs and runtime.refs[i3]
		local v3 = refs and refs.alive == true and not refs.dying and (refs.hp or 0) > 0
		local maxhp = math.max(1, tonumber(refs and refs.maxhp) or 1)

		total = total + (v3 and math.max(0, math.min(maxhp, refs.hp or 0)) or 0)
		total2 = total2 + maxhp

		if v3 and runtime.start.ranks[i3] == 1 then
			v1.recruits = v1.recruits + 1
		end

		if v3 then
			v1.survivors = v1.survivors + 1
		end

		local battleDamageDealt = tonumber(refs and refs._battleDamageDealt) or 0

		if v2 < battleDamageDealt then
			v2 = battleDamageDealt
			v1.top = runtime.names and runtime.names[i3]
		end
	end

	if total2 > 0 then
		v1.hp = total / total2
	end

	runtime.ending = v1
end

function M.matches(byId, a1, unit, slotMachine)
	if not a1 or a1.units < 1 then
		return false
	end

	for k2, v2 in pairs(byId.conditions) do
		if k2 == "zero" then
			for i3, item3 in ipairs(type(v2) == "table" and v2 or {
				v2
			}) do
				if (slotMachine[item3 == "nudge" and byId.machine == "blast" and "blast" or item3] or 0) > 0 then
					return false
				end
			end
		elseif k2 == "spins" and v2 < (slotMachine.spin or 0) then
			return false
		elseif k2 == "gold" and v2 > a1.coins then
			return false
		elseif k2 == "essence" and v2 > a1.essence then
			return false
		elseif k2 == "units_min" and v2 > a1.units then
			return false
		elseif k2 == "units_max" and v2 < a1.units then
			return false
		elseif k2 == "rank2" and v2 > a1.rank2 then
			return false
		elseif k2 == "rank1" and v2 > a1.rank1 then
			return false
		elseif k2 == "odd" and (a1.evenLV or 0) > 0 then
			return false
		elseif k2 == "relay" and (not unit or not unit.top) then
			return false
		elseif k2 == "recruits" and v2 > unit.recruits then
			return false
		elseif k2 == "deaths" and v2 < unit.deaths then
			return false
		elseif k2 == "hp" and v2 > unit.hp + 1e-09 then
			return false
		elseif k2 == "same" and v2 > a1.maxSame then
			return false
		elseif k2 == "families" and v2 > a1.familyCount then
			return false
		elseif k2 == "one_family" and (a1.familyCount ~= 1 or a1.maxSame ~= a1.units) then
			return false
		elseif k2 == "synergy" then
			for i4, item4 in ipairs(v2) do
				if item4 > (a1.tiers[i4] or 0) then
					return false
				end
			end
		end
	end

	return true
end

function M.onWaveEnd(opts)
	s1.onWaveEnd(opts)

	local runtime = M.runtime
	local waveId = tonumber(opts and opts.waveId)

	if not waveId or not runtime.ui or not runtime.start or runtime.wave ~= waveId or runtime.lastFinished == waveId then
		return
	end

	if not runtime.ending then
		M.captureEnd(runtime.bf)
	end

	M.refreshRoster()

	local v1 = M.context(runtime.ui, runtime.bf)
	local v3 = fn6(v1)

	for k2, v2 in pairs(runtime.ui._stoneQuests or {}) do
		local byId = M.byId[v2]

		if byId and not byId.completed and not byId.failed and byId.assignedWave and waveId >= byId.assignedWave then
			local v4 = opts.victory == true and waveId < v1.finalWave

			if byId.kind == "streak" then
				if not v4 or not M.matches(byId, runtime.start, runtime.ending, runtime.counts) then
					byId.history = {}
				else
					local top = byId.conditions.relay and runtime.ending and runtime.ending.top or nil

					if top then
						for i3 = #byId.history, 1, -1 do
							if byId.history[i3].top == top then
								for i4 = 1, i3 do
									table.remove(byId.history, 1)
								end

								break
							end
						end
					end

					byId.history[#byId.history + 1] = {
						wave = waveId,
						spins = runtime.counts.spin or 0,
						top = top
					}

					while #byId.history > byId.n do
						table.remove(byId.history, 1)
					end
				end

				byId:setProgress(#byId.history)

				if not byId.completed and math.min(v3, byId.deadline or v3) - waveId < byId.n - byId.current then
					byId.failed = true
				end
			elseif byId.kind == "gate" then
				if fn4(waveId, byId.gate) then
					if v4 and M.matches(byId, runtime.start, runtime.ending, runtime.counts) then
						byId:setProgress(byId.current + 1)
					else
						byId.failed = true
					end
				end

				if not byId.completed and not byId.failed and fn5(waveId + 1, v3, byId.gate, byId.n - byId.current) < byId.n - byId.current then
					byId.failed = true
				end
			else
				if byId.event == "lastone" and v4 and runtime.ending and runtime.ending.survivors == 1 then
					byId:setProgress(byId.current + 1)
				end

				if byId.kind == "wave" then
					byId.current = 0
				end

				if not byId.completed and (byId.deadline and waveId >= byId.deadline or v3 <= waveId) then
					byId.failed = true
				end
			end
		end
	end

	runtime.lastFinished = waveId
	runtime.counts = {}
	runtime.start = nil
	runtime.ending = nil
	runtime.refs = nil
	runtime.dead = nil
end

local s5 = {
	"current",
	"completed",
	"failed",
	"history",
	"assignedWave",
	"deadline",
	"machine",
	"completedWave",
	"familiesSeen"
}
local s6 = {
	B16 = true,
	A14 = true,
	C12 = true,
	A13 = true,
	A11 = true,
	B08 = true,
	B15 = true,
	C09 = true,
	B13 = true
}
local s7 = {
	[4] = {
		A09 = true
	},
	[5] = s6
}

for idx in pairs(s6) do
	s7[4][idx] = true
end

function M.exportState()
	local v1 = {
		version = 6,
		legacy = s1.exportState(),
		quests = {},
		counts = fn1(M.runtime.counts),
		lastFinished = M.runtime.lastFinished
	}

	for i3, definition2 in ipairs(M.definitions) do
		if definition2.assignedWave then
			local v2 = {}

			for i4, item3 in ipairs(s5) do
				v2[item3] = fn1(definition2[item3])
			end

			v1.quests[definition2.id] = v2
		end
	end

	return v1
end

function M.importState(self)
	M.resetAllProgress()

	if type(self) ~= "table" then
		return false
	end

	if self.version ~= 2 and self.version ~= 3 and self.version ~= 4 and self.version ~= 5 and self.version ~= 6 then
		return s1.importState(self)
	end

	s1.importState(self.legacy)

	local version = s7[self.version] or {}

	for k2, v2 in pairs(self.quests or {}) do
		local byId = M.byId[k2]

		if byId and type(v2) == "table" then
			if version[k2] then
				if v2.completed == true then
					byId.current = byId.target
					byId.completed = true
					byId.assignedWave = v2.assignedWave
					byId.machine = v2.machine
					byId.completedWave = v2.completedWave
				end
			elseif self.version >= 4 then
				for i3, item3 in ipairs(s5) do
					byId[item3] = fn1(v2[item3])
				end

				byId.history = byId.history or {}
				byId.failed = byId.failed == true
				byId.completed = byId.completed == true
				byId.current = math.min(byId.target, math.max(0, tonumber(byId.current) or 0))

				if byId.assignedWave and not byId.failed and not byId.completed and byId.target > 0 and byId.current >= byId.target then
					byId:setProgress(byId.current)
				end
			elseif v2.completed == true then
				byId.current = byId.target
				byId.completed = true
				byId.assignedWave = v2.assignedWave
				byId.machine = v2.machine
			end
		end
	end

	if self.version >= 3 then
		M.runtime.counts = fn1(self.counts or {})
		M.runtime.lastFinished = self.lastFinished
	end

	return true
end

function M.isAvailable(unit, a1)
	local v1 = a1 or M.context(M.runtime.ui, M.runtime.bf)

	if not v1.finalWave then
		v1 = M.context(v1.ui, v1.battlefield, v1)
	end

	if unit.grade == "S" and not v1.endless then
		return false
	end

	if unit.conditions.synergy and not Faction.isEnabled() then
		return false
	end

	if M.usesNudge(unit) and v1.machine ~= "nudge" and v1.machine ~= "blast" then
		return false
	end

	if unit.minWave and v1.wave < unit.minWave or unit.maxWave and v1.wave > unit.maxWave then
		return false
	end

	local v2 = fn6(v1)

	if v2 < v1.wave then
		return false
	end

	if unit.within and v2 < v1.wave + unit.within - 1 then
		return false
	end

	local v3 = M.cycleEnd(v1) - v1.wave + 1

	if unit.kind == "streak" and v3 < unit.n + 2 then
		return false
	end

	if unit.kind == "wave" and not unit.within and v3 < 4 then
		return false
	end

	if unit.kind == "gate" and fn5(v1.wave, v2, unit.gate, unit.n) < unit.n then
		return false
	end

	if unit.n == 1 and unit.event and unit.event:find("imprint", 1, true) and s4[unit.event] then
		for i3, item3 in ipairs(v1.roster or {}) do
			if s4[unit.event](item3) then
				return false
			end
		end
	end

	if unit.fresh then
		for i4, item4 in ipairs(v1.roster or {}) do
			if s4.rank2(item4) then
				return false
			end
		end
	end

	if unit.makeup and #(v1.roster or {}) > 0 and M.matches(unit, M.features(v1), {
		deaths = 0,
		hp = 1,
		recruits = 0
	}, {}) then
		return false
	end

	if #(v1.roster or {}) > 0 then
		if v1.wave >= 11 and M.makeupGap(unit, M.features(v1)) > 1 then
			return false
		end

		if unit.kind == "count" and M.rosterRoom(unit, v1) < unit.n then
			return false
		end
	end

	return true
end

function M.makeupGap(unit, a1)
	local v1 = 0

	for k2, v2 in pairs(unit.conditions or {}) do
		local total = 0

		if k2 == "same" then
			total = v2 - a1.maxSame
		elseif k2 == "families" then
			total = v2 - a1.familyCount
		elseif k2 == "units_min" then
			total = v2 - a1.units
		elseif k2 == "rank2" then
			total = v2 - a1.rank2
		elseif k2 == "rank1" then
			total = v2 - a1.rank1
		elseif k2 == "odd" then
			total = a1.evenLV or 0
		elseif k2 == "synergy" then
			local list = {}

			for k3, v3 in pairs(a1.factions or {}) do
				local v4 = (Faction.getThresholds(k3) or {})[1]

				if v4 then
					list[#list + 1] = math.max(0, v4 - v3)
				end
			end

			table.sort(list)

			for i3 = 1, #v2 do
				total = total + (list[i3] or 2)
			end
		end

		if v1 < total then
			v1 = total
		end
	end

	return v1
end

function M.rosterRoom(unit, a1)
	local event = s4[unit.event]

	if not event then
		return math.huge
	end

	local count = 0

	for i3, item3 in ipairs(a1.roster or {}) do
		if not event(item3) then
			count = count + 1
		end
	end

	local unitCap = a1.unitCap

	if not unitCap then
		local loaded = package.loaded["src.ui.upgrade"]

		unitCap = 5 + (tonumber(type(loaded) == "table" and loaded.getMaxUnitBonus and loaded.getMaxUnitBonus()) or 0)
	end

	local battlefield = a1.battlefield
	local getOwnedUnitCount = battlefield and battlefield.getOwnedUnitCount and battlefield:getOwnedUnitCount() or #(a1.roster or {})

	return count + math.max(0, unitCap - getOwnedUnitCount)
end

function M.usesNudge(unit)
	if unit.event == "assist" then
		return true
	end

	local zero = unit.conditions and unit.conditions.zero

	if type(zero) == "table" then
		for i3, item3 in ipairs(zero) do
			if item3 == "nudge" then
				return true
			end
		end

		return false
	end

	return zero == "nudge"
end

local s8 = {}

for k, v in pairs({
	harvest = {
		"C01",
		"B01",
		"A01",
		"S02"
	},
	burst = {
		"C16",
		"B11",
		"A09"
	},
	promote = {
		"C02",
		"B02",
		"A02",
		"B08",
		"B14",
		"S05",
		"S06"
	},
	imprint = {
		"C03",
		"B03",
		"A03",
		"A15",
		"S04"
	},
	absorb = {
		"C04"
	},
	deaths = {
		"C05",
		"B04",
		"A04",
		"A11",
		"S03",
		"S08",
		"B20"
	},
	health = {
		"C06",
		"B05",
		"A05",
		"S07"
	},
	nudge = {
		"C07",
		"C17",
		"B06",
		"B09",
		"A06",
		"A07"
	},
	shop = {
		"C08",
		"B07",
		"A07"
	},
	hoard = {
		"C09",
		"C10",
		"B10",
		"A10",
		"C19"
	},
	family = {
		"C11",
		"B16",
		"A14"
	},
	gatehealth = {
		"C13",
		"B15",
		"A12"
	},
	recruits = {
		"C14",
		"B21"
	},
	variety = {
		"C15",
		"A08",
		"A17",
		"A18"
	},
	crowd = {
		"C18"
	},
	gateclean = {
		"C12",
		"B12",
		"B13",
		"A13",
		"S01"
	},
	synergy = {
		"B17",
		"A16",
		"S08"
	},
	lines = {
		"B18",
		"A09",
		"B19"
	},
	parity = {
		"C20"
	},
	relay = {
		"B22"
	}
}) do
	for i2, item2 in ipairs(v) do
		s8[item2] = s8[item2] or {}
		s8[item2][k] = true
	end
end

local function fn8(unit, target)
	for idx2 in pairs(s8[unit.id] or {}) do
		if (s8[target.id] or {})[idx2] then
			return true
		end
	end

	return false
end

local s9 = {
	absorb = {
		A15 = true,
		S04 = true,
		C03 = true,
		S06 = true,
		B03 = true,
		C02 = true,
		B02 = true,
		A02 = true,
		B08 = true,
		A03 = true,
		B14 = true,
		S05 = true,
		C04 = true
	},
	spin = {
		A01 = true,
		B19 = true,
		A06 = true,
		B11 = true,
		C17 = true,
		S02 = true,
		C16 = true,
		B09 = true,
		B01 = true,
		B18 = true,
		A18 = true,
		C09 = true,
		C01 = true,
		A09 = true,
		C19 = true
	}
}
local s10 = {
	absorb = {},
	spin = {}
}

function M.restricted(self)
	local conditions = self.conditions or {}

	return conditions.zero ~= nil or conditions.spins ~= nil
end

local function fn9(conditions)
	return math.max(conditions.units_min or 1, conditions.families or 0, conditions.same or 0, conditions.recruits or 0, conditions.rank2 or 0, conditions.rank1 or 0)
end

function M.compatible(unit, target)
	if not unit.conditions or not target.conditions then
		return true
	end

	if fn8(unit, target) then
		return false
	end

	for k2, v2 in pairs(s9) do
		if v2[unit.id] and s10[k2][target.id] or v2[target.id] and s10[k2][unit.id] then
			return false
		end
	end

	local v1 = unit.gate == target.gate or unit.gate == "any" or target.gate == "any"

	if not (unit.kind == "gate" and target.kind == "gate" and v1 or unit.kind == "gate" and target.kind == "streak" or unit.kind == "streak" and target.kind == "gate") then
		return true
	end

	local conditions = unit.conditions
	local conditions2 = target.conditions

	if (conditions.units_max or math.huge) < fn9(conditions2) or (conditions2.units_max or math.huge) < fn9(conditions) then
		return false
	end

	if conditions.one_family and (conditions2.families or 0) > 1 or conditions2.one_family and (conditions.families or 0) > 1 then
		return false
	end

	return true
end

function M.assign(unit, a1)
	unit:resetRoundProgress()

	unit.assignedWave = a1.wave
	unit.machine = a1.machine
	unit.deadline = unit.within and a1.wave + unit.within - 1 or (unit.kind == "streak" or unit.kind == "wave") and M.cycleEnd(a1) or nil

	local event = s4[unit.event]

	if event then
		unit.seen = setmetatable({}, {
			__mode = "k"
		})

		for i3, item3 in ipairs(a1.roster or {}) do
			if event(item3) then
				unit.seen[item3] = true
			end
		end
	end
end

function M.description(unit, a1)
	local Language = require("src.data.language")

	if not unit.conditions then
		return Language.getQuestName(unit.id, unit.name, a1)
	end

	local v1 = "quest.desc." .. unit.id

	if unit.machine == "blast" and M.usesNudge(unit) then
		v1 = v1 .. ".blast"
	end

	return Language.getText(v1, a1)
end

local s11 = {}

function M.highlightTerms(a1)
	a1 = a1 or "ko"

	local v1 = s11[a1]

	if v1 then
		return v1
	end

	local text = require("src.data.language").getText("quest.highlight_terms", a1)
	local list = {}

	if text ~= "quest.highlight_terms" then
		for idx2 in text:gmatch("[^|]+") do
			list[#list + 1] = idx2
		end
	end

	s11[a1] = list

	return list
end

function M.statusText(self, a1, a2, a3)
	local Language = require("src.data.language")

	if self.completed then
		return Language.getText("quest_status_complete", a1), "complete"
	end

	if self.failed then
		return Language.getText("quest_status_failed", a1), "failed"
	end

	if self.deadline then
		local v1 = self.deadline - M.context(a2 or M.runtime.ui, a3 or M.runtime.bf).wave + 1

		if v1 >= 1 then
			return Language.getPlural("quest.waves_left", v1, a1), "deadline"
		end
	end

	return Language.getText("quest_status_incomplete", a1), "incomplete"
end

return M
