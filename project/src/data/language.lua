local M = {}

local function fn1(a1)
	local v1 = tonumber(a1, 16)

	if not v1 then
		return ""
	end

	if v1 < 128 then
		return string.char(v1)
	elseif v1 < 2048 then
		return string.char(192 + math.floor(v1 / 64), 128 + v1 % 64)
	elseif v1 < 65536 then
		return string.char(224 + math.floor(v1 / 4096), 128 + math.floor(v1 / 64) % 64, 128 + v1 % 64)
	end

	return ""
end

local function fn2(a1)
	return (a1 or ""):gsub("\\([\"\\/bfnrt])", {
		r = "\r",
		f = "\f",
		t = "\t",
		b = "\b",
		["\""] = "\"",
		["/"] = "/",
		["\\"] = "\\",
		n = "\n"
	}):gsub("\\u(%x%x%x%x)", fn1)
end

local function fn3(a1)
	if type(a1) ~= "string" then
		return nil
	end

	a1 = a1:gsub("^﻿", "")

	local v1 = {}
	local v5 = 1
	local count = #a1

	local function fn11()
		while v5 <= count and a1:sub(v5, v5):match("%s") do
			v5 = v5 + 1
		end
	end

	local function fn12()
		if a1:sub(v5, v5) ~= "\"" then
			return nil
		end

		v5 = v5 + 1

		local list = {}

		while v5 <= count do
			local v9 = a1:sub(v5, v5)

			if v9 == "\"" then
				v5 = v5 + 1

				return fn2(table.concat(list))
			end

			if v9 ~= "\\" then
				list[#list + 1] = v9
				v5 = v5 + 1
			elseif a1:sub(v5 + 1, v5 + 1) == "u" then
				list[#list + 1] = a1:sub(v5, v5 + 5)
				v5 = v5 + 6
			else
				list[#list + 1] = a1:sub(v5, v5 + 1)
				v5 = v5 + 2
			end
		end

		return nil
	end

	fn11()

	if a1:sub(v5, v5) ~= "{" then
		return nil
	end

	v5 = v5 + 1

	while v5 <= count do
		fn11()

		if a1:sub(v5, v5) == "}" then
			return v1
		end

		local v6 = fn12()

		if not v6 then
			return nil
		end

		fn11()

		if a1:sub(v5, v5) ~= ":" then
			return nil
		end

		v5 = v5 + 1

		fn11()

		local v7 = fn12()

		if v7 == nil then
			return nil
		end

		v1[v6] = v7

		fn11()

		local v8 = a1:sub(v5, v5)

		if v8 == "," then
			v5 = v5 + 1
		elseif v8 == "}" then
			return v1
		else
			return nil
		end
	end

	return nil
end

local function fn4(a1)
	local v1

	if love and love.filesystem and love.filesystem.read then
		local ok, res = pcall(love.filesystem.read, a1)

		if ok then
			v1 = res
		end
	end

	if not v1 then
		local v5 = io.open(a1, "rb")

		if v5 then
			v1 = v5:read("*all")

			v5:close()
		end
	end

	return fn3(v1)
end

local function fn5()
	local v1 = fn4("src/language/korean.json")
	local v5 = fn4("src/language/english.json")
	local v6 = fn4("src/language/japanese.json")
	local v7 = fn4("src/language/chinese.json")
	local v8 = fn4("src/language/chinese_traditional.json")
	local v9 = fn4("src/language/french.json")
	local v10 = fn4("src/language/italian.json")
	local v11 = fn4("src/language/german.json")
	local v12 = fn4("src/language/spanish.json")
	local v13 = fn4("src/language/russian.json")
	local v14 = fn4("src/language/polish.json")
	local v15 = fn4("src/language/portuguese_brazil.json")
	local v16 = fn4("src/language/turkish.json")

	if v1 then
		M.ko = v1
	end

	if v5 then
		M.en = v5
	end

	if v6 then
		M.ja = v6
	end

	if v7 then
		M.zh = v7
	end

	if v8 then
		M["zh-Hant"] = v8
	end

	if v9 then
		M.fr = v9
	end

	if v10 then
		M.it = v10
	end

	if v11 then
		M.de = v11
	end

	if v12 then
		M.es = v12
	end

	if v13 then
		M.ru = v13
	end

	if v14 then
		M.pl = v14
	end

	if v15 then
		M.pt = v15
	end

	if v16 then
		M.tr = v16
	end
end

local s1

local function fn6(a1, a2, a3)
	a2 = a2 or "ko"

	if a1 and M[a2] and M[a2][a1] then
		return M[a2][a1]
	end

	if a2 ~= "ko" and a2 ~= "en" then
		if a1 and M.en and M.en[a1] then
			return M.en[a1]
		end

		if a3 ~= nil and not s1(a3) then
			return a3
		end

		return a1 or a3
	end

	if a2 == "en" then
		return a3
	end

	if a1 and M.ko and M.ko[a1] then
		return M.ko[a1]
	end

	return a3
end

function s1(a1)
	if type(a1) ~= "string" then
		return false
	end

	for i = 1, math.max(0, #a1 - 2) do
		local v1, v5, v6 = a1:byte(i, i + 2)

		if v1 and v5 and v6 and v1 >= 234 and v1 <= 237 and v5 >= 128 and v5 <= 191 and v6 >= 128 and v6 <= 191 then
			return true
		end
	end

	return false
end

local function fn7(a1)
	if type(a1) ~= "string" then
		return nil
	end

	local v1 = a1:match("%(([^()]*)%)%s*$")

	if not v1 or not v1:match("[A-Za-z]") then
		return nil
	end

	local v5 = v1:gsub("%.png$", ""):gsub("^%s+", ""):gsub("%s+$", "")

	if v5 == "" then
		return nil
	end

	return v5
end

local function fn8(a1, a2)
	if a1 ~= nil and not s1(a1) then
		return a1
	end

	if a2 ~= nil and not s1(a2) then
		return a2
	end

	return nil
end

M.ko = {
	imprint_gained_label = "획득 각인",
	upgrade_gateheal_name = "관문 회복",
	class_option_fallback = "옵션 ",
	upgrade_comebackspin_stat = "첫 스핀 당첨 보장",
	class_select_title = "클래스 선택",
	upgrade_comebackspin_desc = "목숨 감소 후 다음 첫 스핀 당첨 보장. 런당 1회.",
	menu_stage_name_5 = "붉은 지옥",
	upgrade_comebackspin_name = "반격의 레버",
	menu_exit_confirm = "정말 게임을 종료하시겠습니까?",
	upgrade_unlock_trait_desc = "유닛 특성으로 이 특성이 나올 수 있습니다.",
	upgrade_action_upgrade = "업그레이드",
	upgrade_unlock_trait_label = "특성 해금",
	upgrade_maxed = "최대",
	upgrade_unlock_item_desc = "상점에 이 아이템이 나올 수 있습니다.",
	upgrade_maxunit_desc = "최대 배치 유닛 수가 1 증가합니다.",
	upgrade_unlock_core_desc = "코어 선택에 이 코어가 나올 수 있습니다.",
	upgrade_maxunit_name = "지휘 한도 I",
	upgrade_unlock_item_label = "아이템 해금",
	menu_pause = "일시정지",
	upgrade_unlock_label = "코어 해금",
	menu_settings = "설정",
	upgrade_startingmerccontract_desc = "런 시작 시 출정 코어 \"용병 계약서\"를 가지고 시작합니다.",
	menu_start = "게임 시작",
	upgrade_startingmerccontract_name = "출정 보급",
	upgrade_preptimerdisabled_stat = "80초 -> {infinity}",
	upgrade_startgold_stat = "시작 {gold.png} 450 -> 500",
	menu_full_version_locked_hint = "풀버전에서 이용할 수 있어요",
	upgrade_startgold_desc = "{gold.png} 50 을 추가로 시작합니다.",
	upgrade_maxunit2_desc = "최대 배치 유닛 수가 추가로 1 증가합니다.",
	upgrade_startgold_name = "초기 보급",
	upgrade_iteminventory2_desc = "아이템 슬롯이 1 증가합니다.",
	upgrade_noviceshield_stat = "첫 목숨 감소 0회 -> 1회",
	upgrade_iteminventory2_name = "아이템 슬롯 확장 II",
	upgrade_noviceshield_desc = "1~4 웨이브에서 첫 목숨 감소를 1회 막습니다.",
	upgrade_iteminventory_name = "아이템 슬롯 확장 I",
	upgrade_noviceshield_name = "첫걸음 보호",
	upgrade_shopreroll_stat = "상점 리롤 비용 감소 0 -> 1",
	upgrade_maxunit3_stat = "7 -> 8",
	upgrade_maxunit3_desc = "최대 배치 유닛 수가 추가로 1 증가합니다.",
	upgrade_slotodds_name = "개방의 문장",
	upgrade_maxunit3_name = "지휘 한도 III",
	upgrade_maxunit2_stat = "6 -> 7",
	upgrade_firstcoreuncommon_stat = "코어 고급 등장",
	settings_fullscreen = "전체화면",
	upgrade_firstcoreuncommon_desc = "첫 코어 선택지에 고급 이상 코어가 1개 반드시 등장합니다.",
	settings_borderless = "테두리 없는 창",
	upgrade_firstcoreuncommon_name = "빛나는 각성",
	settings_windowed = "창모드",
	upgrade_firstcorespin_stat = "첫 코어 요구 스핀 0 -> -1",
	settings_display_mode = "화면 모드",
	upgrade_firstcorespin_desc = "첫 코어 선택에 필요한 스핀 수가 1 감소합니다.",
	upgrade_preptimerdisabled_name = "정비 해방",
	upgrade_firstcorespin_name = "빠른 각성",
	upgrade_preptime2_stat = "70초 -> 80초",
	upgrade_corereroll_stat = "무료 리롤 0회 -> 1회",
	upgrade_preptime2_desc = "준비 시간이 추가로 10초 증가합니다.",
	upgrade_corereroll_desc = "코어 선택지를 런당 1회 무료 리롤할 수 있습니다.",
	upgrade_preptime2_name = "정비 시간 II",
	upgrade_corereroll_name = "코어 리롤",
	upgrade_growthbranch_stat = "3성 특성 선택 비활성화 -> 활성화",
	upgrade_slotrare_stat = "희귀 0% -> 2%",
	upgrade_growthbranch_desc = "3성 전직 시 서로 다른 특성을 가진 후보 3개 중 하나를 선택할 수 있게 됩니다.",
	upgrade_slotrare_desc = "희귀 유닛이 등장하기 시작합니다.",
	upgrade_growthbranch_name = "성장 분기",
	upgrade_slotrare_name = "희귀 잠금해제",
	upgrade_dormantpower_stat = "각성 비활성화 -> 활성화",
	upgrade_slotadvanced3_stat = "고급 10% -> 15%",
	upgrade_dormantpower_desc = "유닛 각성 시스템을 해금합니다.",
	upgrade_slotadvanced3_desc = "고급 유닛 등장 확률이 추가로 증가합니다.",
	upgrade_dormantpower_name = "잠든 힘",
	upgrade_slotadvanced3_name = "고급 연구 II",
	upgrade_interest_stat = "이자 {gold.png} 0 -> 50",
	upgrade_slotadvanced2_stat = "고급 5% -> 10%",
	upgrade_interest_desc = "전투 시작 시 보유 {gold.png} 100 당 {gold.png} 10 을 획득합니다. 최대 {gold.png} 50 까지 획득합니다.",
	upgrade_slotadvanced2_desc = "고급 유닛 등장 확률이 증가합니다.",
	upgrade_interest_name = "전술적 이자",
	upgrade_slotadvanced2_name = "고급 연구 I",
	upgrade_preptime_stat = "60초 -> 70초",
	upgrade_slotadvanced_stat = "고급 0% -> 5%",
	upgrade_preptime_desc = "준비 시간이 10초 증가합니다.",
	upgrade_slotadvanced_desc = "고급 유닛이 등장하기 시작합니다.",
	upgrade_preptime_name = "정비 시간 I",
	upgrade_slotadvanced_name = "고급 잠금해제",
	upgrade_slotnudge_stat = "넛지 스핀 비용 절감",
	upgrade_slotodds_stat = "잠금 -> 해방",
	upgrade_slotnudge_desc = "넛지를 사용했지만 새 당첨이 없으면 다음 스핀 비용 {gold.png} -50.",
	menu_collection = "도감",
	upgrade_slotnudge_name = "넛지 숙련",
	menu_exit = "종료",
	upgrade_maxhp2_stat = "6 -> 7",
	upgrade_maxhp2_desc = "최대 목숨이 1 증가합니다.",
	upgrade_startgold2_desc = "{gold.png} 50 을 추가로 시작합니다.",
	menu_play = "플레이",
	upgrade_startgold2_name = "보급 창고",
	upgrade_maxhp_desc = "최대 목숨이 1 증가합니다.",
	upgrade_comebackgold_stat = "패배 후 {gold.png} 0 -> 100",
	upgrade_maxhp_name = "여분의 목숨 I",
	upgrade_comebackgold_desc = "전투 패배 후 런이 계속되면 {gold.png} 100 을 얻습니다.",
	upgrade_title = "업그레이드",
	upgrade_comebackgold_name = "재도전 보급",
	settings_back = "뒤로가기",
	settings_title = "설정",
	settings_chinese = "简体中文",
	menu_stage_1_title = "열린 숲",
	settings_japanese = "日本語",
	menu_yes = "예",
	settings_english = "English",
	menu_stage = "스테이지",
	settings_korean = "한국어",
	menu_stage_name_6 = "갈라진 우주",
	settings_disabled = "비활성화",
	menu_stage_name_3 = "메마른 황야",
	settings_enabled = "활성화",
	menu_collection_locked_hint = "풀 버전에서 이용할 수 있어요",
	settings_tutorial = "튜토리얼",
	menu_discord = "디스코드",
	settings_language = "언어",
	menu_stage_name_1 = "열린 숲",
	settings_battle_sfx_volume = "전투 효과음",
	upgrade_shopreroll_name = "상점 리롤",
	settings_sfx_volume = "일반 효과음",
	upgrade_shopreroll_desc = "상점 리롤 비용이 1 감소합니다.",
	settings_bgm_volume = "배경음",
	upgrade_preptimerdisabled_desc = "준비 시간 제한이 사라집니다.",
	settings_master_volume = "마스터 볼륨",
	upgrade_maxhp2_name = "여분의 목숨 II",
	settings_screen_shake = "화면 흔들림",
	upgrade_iteminventory_desc = "아이템 슬롯이 1 증가합니다.",
	settings_max_fps_unlimited = "제한 없음",
	upgrade_iteminventory_stat = "아이템 슬롯 6 -> 7",
	settings_max_fps = "최대 FPS",
	pause_ok = "확인",
	settings_vsync = "수직 동기화",
	pause_mainmenu_battle_locked = "전투 중에는 메인메뉴로 돌아갈 수 없습니다.",
	settings_window_size = "창 크기",
	pause_yes = "예",
	upgrade_maxunit2_name = "지휘 한도 II",
	pause_mainmenu_confirm = "정말로 메인메뉴로 돌아가시겠습니까?",
	upgrade_iteminventory2_stat = "아이템 슬롯 7 -> 8",
	pause_restart_confirm = "정말 게임을 다시 시작 하시겠습니까?",
	upgrade_itemresearch_desc = "관통 교본과 비전 훈련이 상점에 등장할 수 있습니다.",
	stone_panel_title = "운명 스톤",
	upgrade_shoppin_name = "상품 고정",
	btn_skip = "스킵",
	btn_reroll = "리롤",
	menu_collection_upgrade_hint = "업그레이드에서 열 수 있어요",
	btn_confirm = "확인",
	upgrade_slotodds_desc = "업그레이드의 봉인이 풀립니다.",
	btn_discard = "버리기",
	upgrade_action_select_move = "선택 / 이동",
	btn_back = "뒤로",
	upgrade_action_back = "뒤로가기",
	reroll_desc = "상점 항목들을 리롤 합니다",
	menu_achievement_locked_hint = "풀 버전에서 이용할 수 있어요",
	reroll_name = "리롤",
	menu_achievement = "도전과제",
	delete_mode_desc_upgraded = "보유한 아이템을 삭제합니다. 삭제 시 가격의 80%를 환급받습니다.",
	menu_stage_name_2 = "깊은 동굴",
	delete_mode_desc = "보유한 아이템을 삭제합니다. 삭제 시 가격의 50%를 환급받습니다.",
	upgrade_action_zoom = "확대 / 축소",
	delete_mode_name = "삭제 모드",
	menu_no = "아니오",
	item_type_training = "훈련",
	upgrade_startgold2_stat = "시작 {gold.png} 500 -> 550",
	item_type_battle = "전투",
	upgrade_shoppin_stat = "상품 고정",
	passive_label = "패시브",
	upgrade_shoppin_desc = "상점 아이템 1개를 다음 갱신 후에도 유지할 수 있습니다. 런당 1회.",
	cooldown_fmt = "쿨타임 %d초",
	upgrade_itemresearch_stat = "전문 아이템 2종 추가",
	spawn_chance_fmt = "확률 %s",
	upgrade_itemresearch_name = "전문 아이템 연구 I",
	spawn_jackpot_only = "잭팟 전용",
	menu_difficulty_locked_hint = "이전 난이도를 클리어하면 해금됩니다.",
	spawn_orc_raider = "오크 습격자",
	upgrade_itemrefund_stat = "환급률 50% -> 80%",
	duration_waves_fmt = "지속: %d 웨이브",
	pause_no = "아니오",
	duration_permanent = "지속: 영구",
	upgrade_itemrefund_desc = "아이템 삭제 시 환급률이 50%에서 80%로 증가합니다.",
	wave_power_gap_label = "전력차",
	upgrade_itemrefund_name = "재활용 장부",
	wave_countdown_left = " 남음",
	play_time_label = "플레이 시간",
	wave_countdown_until = " 까지 ",
	defeat_title = "패배",
	wave_banner_boss = "보스 웨이브",
	class_promotion = "클래스 전직",
	wave_banner_judge = "심판 웨이브",
	stat_tooltip_hp = "체력",
	wave_countdown_boss = "보스",
	stat_tooltip_atk = "공격력",
	stat_tooltip_aspd = "공격속도",
	stat_tooltip_dist = "공격사거리",
	stat_tooltip_pwr = "전투력",
	slot_remaining_spins_tooltip = "남은 스핀 횟수",
	core_scroll_remaining_spins_tooltip = "다음 코어까지 남은 스핀",
	joker_symbol_tooltip = "모든 유닛 심볼로 간주됩니다.",
	wave_countdown_judge = "심판",
	wave_label_fmt = "웨이브 %d",
	imprint_locked = "잠김",
	imprint_empty_slot = "빈 슬롯",
	imprint_absorb_stat_fmt = "공격력 +%.1f%%  공격속도 +%.1f%%  체력 +%.1f%%",
	imprint_mode_keep = "유지",
	imprint_mode_replace = "교체",
	imprint_convert_prefix = "흡수 LV로 전환 +",
	upgrade_gateheal_stat = "목숨 회복",
	imprint_absorb_cancel = "흡수 취소",
	upgrade_gateheal_desc = "심판/보스 웨이브 클리어 시 목숨을 1 회복합니다."
}
M.en = {
	imprint_gained_label = "Imprint",
	upgrade_gateheal_name = "Gate Recovery",
	class_option_fallback = "Option ",
	upgrade_comebackspin_stat = "First spin guaranteed win",
	class_select_title = "Subclass Select",
	upgrade_comebackspin_desc = "After losing life, guarantee the next spin wins. Once per run.",
	menu_stage_name_5 = "Crimson Hell",
	upgrade_comebackspin_name = "Comeback Lever",
	menu_exit_confirm = "Are you sure you want to exit?",
	upgrade_unlock_trait_desc = "Units can now roll this trait.",
	upgrade_action_upgrade = "Upgrade",
	upgrade_unlock_trait_label = "Trait Unlock",
	upgrade_maxed = "MAX",
	upgrade_unlock_item_desc = "This item can now appear in the shop.",
	upgrade_maxunit_desc = "Increases the maximum number of deployed units by 1.",
	upgrade_unlock_core_desc = "This core can now appear in core choices.",
	upgrade_maxunit_name = "Command Limit I",
	upgrade_unlock_item_label = "Item Unlock",
	menu_pause = "Pause",
	upgrade_unlock_label = "Core Unlock",
	menu_settings = "Settings",
	upgrade_startingmerccontract_desc = "Start each run with the expedition core \"Merc Contract\".",
	menu_start = "Start Game",
	upgrade_startingmerccontract_name = "Expedition Supply",
	upgrade_preptimerdisabled_stat = "80s -> {infinity}",
	upgrade_startgold_stat = "Starting {gold.png} 450 -> 500",
	menu_full_version_locked_hint = "Available in the full version",
	upgrade_startgold_desc = "Start with an additional {gold.png} 50.",
	upgrade_maxunit2_desc = "Increases the maximum deployed unit count by 1 more.",
	upgrade_startgold_name = "Initial Supply",
	upgrade_iteminventory2_desc = "Item slots increase by 1.",
	upgrade_noviceshield_stat = "First life loss 0 -> 1",
	upgrade_iteminventory2_name = "Item Slot Expansion II",
	upgrade_noviceshield_desc = "Prevents the first life loss once during waves 1~4.",
	upgrade_iteminventory_name = "Item Slot Expansion I",
	upgrade_noviceshield_name = "Novice Shield",
	upgrade_shopreroll_stat = "Shop reroll cost reduction 0 -> 1",
	upgrade_maxunit3_stat = "7 -> 8",
	upgrade_maxunit3_desc = "Increases the maximum deployed unit count by 1 more.",
	upgrade_slotodds_name = "Sigil of Unsealing",
	upgrade_maxunit3_name = "Command Limit III",
	upgrade_maxunit2_stat = "6 -> 7",
	upgrade_firstcoreuncommon_stat = "Uncommon core appears",
	settings_fullscreen = "Fullscreen",
	upgrade_firstcoreuncommon_desc = "Guarantees 1 uncommon-or-higher core in the first core choices.",
	settings_borderless = "Borderless",
	upgrade_firstcoreuncommon_name = "Radiant Awakening",
	settings_windowed = "Windowed",
	upgrade_firstcorespin_stat = "First core required spins 0 -> -1",
	settings_display_mode = "Display Mode",
	upgrade_firstcorespin_desc = "Reduces the spins required for the first core choice by 1.",
	upgrade_preptimerdisabled_name = "Unbound Preparation",
	upgrade_firstcorespin_name = "Quick Awakening",
	upgrade_preptime2_stat = "70s -> 80s",
	upgrade_corereroll_stat = "Free reroll 0 -> 1",
	upgrade_preptime2_desc = "Increases preparation time by an additional 10 seconds.",
	upgrade_corereroll_desc = "You can reroll core choices once per run for free.",
	upgrade_preptime2_name = "Prep Time II",
	upgrade_corereroll_name = "Core Reroll",
	upgrade_growthbranch_stat = "3-star trait choice disabled -> enabled",
	upgrade_slotrare_stat = "Rare 0% -> 2%",
	upgrade_growthbranch_desc = "On 3-star promotion, choose one of three candidates with different traits.",
	upgrade_slotrare_desc = "Rare units begin to appear.",
	upgrade_growthbranch_name = "Growth Branch",
	upgrade_slotrare_name = "Rare Unlock",
	upgrade_dormantpower_stat = "Awakening disabled -> enabled",
	upgrade_slotadvanced3_stat = "Advanced 10% -> 15%",
	upgrade_dormantpower_desc = "Unlocks the unit Awakening system.",
	upgrade_slotadvanced3_desc = "Further increases the appearance chance of advanced units.",
	upgrade_dormantpower_name = "Dormant Power",
	upgrade_slotadvanced3_name = "Advanced Research II",
	upgrade_interest_stat = "Interest {gold.png} 0 -> 50",
	upgrade_slotadvanced2_stat = "Advanced 5% -> 10%",
	upgrade_interest_desc = "At battle start, gain {gold.png} 10 per {gold.png} 100 held, up to {gold.png} 50.",
	upgrade_slotadvanced2_desc = "Increases the appearance chance of advanced units.",
	upgrade_interest_name = "Tactical Interest",
	upgrade_slotadvanced2_name = "Advanced Research I",
	upgrade_preptime_stat = "60s -> 70s",
	upgrade_slotadvanced_stat = "Advanced 0% -> 5%",
	upgrade_preptime_desc = "Increases preparation time by 10 seconds.",
	upgrade_slotadvanced_desc = "Advanced units begin to appear.",
	upgrade_preptime_name = "Prep Time I",
	upgrade_slotadvanced_name = "Advanced Unlock",
	upgrade_slotnudge_stat = "Nudge spin cost reduction",
	upgrade_slotodds_stat = "Locked -> Unsealed",
	upgrade_slotnudge_desc = "If a nudge creates no new win, the next spin costs {gold.png} 50 less.",
	menu_collection = "COLLECTION",
	upgrade_slotnudge_name = "Nudge Mastery",
	menu_exit = "Exit",
	upgrade_maxhp2_stat = "6 -> 7",
	upgrade_maxhp2_desc = "Increases maximum lives by 1.",
	upgrade_startgold2_desc = "Start with an additional {gold.png} 50.",
	menu_play = "Play",
	upgrade_startgold2_name = "Supply Warehouse",
	upgrade_maxhp_desc = "Increases maximum lives by 1.",
	upgrade_comebackgold_stat = "After defeat {gold.png} 0 -> 100",
	upgrade_maxhp_name = "Extra Life I",
	upgrade_comebackgold_desc = "Gain {gold.png} 100 after a defeat if the run continues.",
	upgrade_title = "UPGRADE",
	upgrade_comebackgold_name = "Retry Supply",
	settings_back = "Back",
	settings_title = "Settings",
	settings_chinese = "简体中文",
	menu_stage_1_title = "Open Forest",
	settings_japanese = "日本語",
	menu_yes = "Yes",
	settings_english = "English",
	menu_stage = "Stage",
	settings_korean = "한국어",
	menu_stage_name_6 = "Split Space",
	settings_disabled = "Disabled",
	menu_stage_name_3 = "Wasteland",
	settings_enabled = "Enabled",
	menu_collection_locked_hint = "Available in the full version",
	settings_tutorial = "Tutorial",
	menu_discord = "Discord",
	settings_language = "Language",
	menu_stage_name_1 = "Open Forest",
	settings_battle_sfx_volume = "Combat SFX",
	upgrade_shopreroll_name = "Shop Reroll",
	settings_sfx_volume = "General SFX",
	upgrade_shopreroll_desc = "Shop reroll cost is reduced by 1.",
	settings_bgm_volume = "BGM",
	upgrade_preptimerdisabled_desc = "Removes the preparation time limit.",
	settings_master_volume = "Master Volume",
	upgrade_maxhp2_name = "Extra Life II",
	settings_screen_shake = "Screen Shake",
	upgrade_iteminventory_desc = "Item slots increase by 1.",
	settings_max_fps_unlimited = "Unlimited",
	upgrade_iteminventory_stat = "Item slots 6 -> 7",
	settings_max_fps = "Max FPS",
	pause_ok = "OK",
	settings_vsync = "V-Sync",
	pause_mainmenu_battle_locked = "You can't return to the main menu during a battle.",
	settings_window_size = "Window Size",
	pause_yes = "Yes",
	upgrade_maxunit2_name = "Command Limit II",
	pause_mainmenu_confirm = "Return to main menu?",
	upgrade_iteminventory2_stat = "Item slots 7 -> 8",
	pause_restart_confirm = "Restart the game?",
	upgrade_itemresearch_desc = "Piercing Manual and Arcane Training can appear in the shop.",
	stone_panel_title = "Fate Stone",
	upgrade_shoppin_name = "Product Pin",
	btn_skip = "Skip",
	btn_reroll = "Reroll",
	menu_collection_upgrade_hint = "Unlock it in Upgrades",
	btn_confirm = "Confirm",
	upgrade_slotodds_desc = "The seal on upgrades is broken.",
	btn_discard = "Discard",
	upgrade_action_select_move = "Select / Move",
	btn_back = "Back",
	upgrade_action_back = "Back",
	reroll_desc = "Rerolls all items in the shop.",
	menu_achievement_locked_hint = "Available in the full version",
	reroll_name = "Reroll",
	menu_achievement = "ACHIEVEMENTS",
	delete_mode_desc_upgraded = "Delete a held item. Refunds 80% of its price.",
	menu_stage_name_2 = "Deep Cave",
	delete_mode_desc = "Delete a held item. Refunds 50% of its price.",
	upgrade_action_zoom = "Zoom In / Out",
	delete_mode_name = "Delete Mode",
	menu_no = "No",
	item_type_training = "Training",
	upgrade_startgold2_stat = "Starting {gold.png} 500 -> 550",
	item_type_battle = "Battle",
	upgrade_shoppin_stat = "Pin product",
	passive_label = "Passive",
	upgrade_shoppin_desc = "Keep 1 shop item through the next refresh. Once per run.",
	cooldown_fmt = "Cooldown: %ds",
	upgrade_itemresearch_stat = "2 specialist items added",
	spawn_chance_fmt = "Chance: %s",
	upgrade_itemresearch_name = "Specialist Item Research I",
	spawn_jackpot_only = "Jackpot Only",
	menu_difficulty_locked_hint = "Clear the previous difficulty to unlock this.",
	spawn_orc_raider = "Orc Raider",
	upgrade_itemrefund_stat = "Refund rate 50% -> 80%",
	duration_waves_fmt = "%d waves",
	pause_no = "No",
	duration_permanent = "Permanent",
	upgrade_itemrefund_desc = "Item deletion refund rate increases from 50% to 80%.",
	wave_power_gap_label = "Pwr Gap",
	upgrade_itemrefund_name = "Recycling Ledger",
	wave_countdown_left = " left",
	play_time_label = "Play Time",
	wave_countdown_until = " until ",
	defeat_title = "Defeat",
	wave_banner_boss = "Boss Wave",
	class_promotion = "Class Promotion",
	wave_banner_judge = "Judgment Wave",
	stat_tooltip_hp = "Health",
	wave_countdown_boss = "Boss",
	stat_tooltip_atk = "Attack",
	stat_tooltip_aspd = "Attack Speed",
	stat_tooltip_dist = "Attack Range",
	stat_tooltip_pwr = "Power",
	slot_remaining_spins_tooltip = "Spins Left",
	core_scroll_remaining_spins_tooltip = "Spins Until Next Core",
	joker_symbol_tooltip = "Counts as every unit symbol.",
	wave_countdown_judge = "Judgment",
	wave_label_fmt = "Wave %d",
	imprint_locked = "Locked",
	imprint_empty_slot = "Empty",
	imprint_absorb_stat_fmt = "ATK +%.1f%%  ASPD +%.1f%%  HP +%.1f%%",
	imprint_mode_keep = "Keep",
	imprint_mode_replace = "Replace",
	imprint_convert_prefix = "Convert to Absorb LV +",
	upgrade_gateheal_stat = "Life recovery",
	imprint_absorb_cancel = "Cancel",
	upgrade_gateheal_desc = "Recover 1 life after clearing a Judgement or Boss wave."
}
M.unitNameMap = {
	["화염 기사"] = "Fire Knight",
	워록 = "Warlock",
	흑마법사 = "Dark Mage",
	창위병 = "Spearguard",
	망령병 = "Wraith Spearman",
	미라지 = "Mirage",
	["야수 기사"] = "Beast Knight",
	["해골 기사"] = "Skull Fighter",
	페이즈 = "Phase",
	예언자 = "Oracle",
	예지술사 = "Diviner",
	빙결여제 = "Frost Empress",
	창투사 = "Spear Fighter",
	샐러맨더 = "Salamander",
	화령술사 = "Flamecaller",
	플레어 = "Flare",
	염투사 = "Flame Fighter",
	["백골 창병"] = "Bone Spearman",
	기사 = "Knight",
	발키리 = "Valkyrie",
	천공병 = "Sky Spearman",
	세라프 = "Seraph",
	큐피드 = "Cupid",
	랜서 = "Lancer",
	철퇴병 = "Mace Soldier",
	창병 = "Spearman",
	전사 = "Warrior",
	["바이올렛 둠"] = "Violet Doom",
	리퍼 = "Reaper",
	아크메이지 = "Archmage",
	심연술사 = "Abyss Mage",
	처형자 = "Executioner",
	흑위병 = "Black Guard",
	["로빈 후드"] = "Robin Hood",
	암사수 = "Dark Archer",
	마그누스 = "Magnus",
	["해골 사수"] = "Skull Marksman",
	게이즈 = "Gaze",
	마검사 = "Magic Swordsman",
	켄타우로스 = "Centaur",
	켄타로우스 = "Centaur",
	["초원 기병"] = "Steppe Cavalry",
	["광폭 기병"] = "Rampage Cavalry",
	["야만 기병"] = "Barbarian Cavalry",
	병사 = "Soldier",
	망령 = "Wraith",
	성배기사 = "Grail Knight",
	검성제 = "Sword Emperor",
	바그 = "Bagg",
	["사수 병사"] = "Marksman Soldier",
	대주술사 = "Arch-Shaman",
	주술사 = "Shaman",
	석궁수 = "Crossbowman",
	순찰자 = "Patroller",
	["숲의 심장"] = "Wildheart",
	실반 = "Sylvan",
	운디네 = "Undine",
	수정술사 = "Crystal Mage",
	슬레이어 = "Slayer",
	엔트 = "Ent",
	["하이 엘프 기병"] = "High Elf Cavalry",
	["엘프 기병"] = "Elf Cavalry",
	["엘프 현자"] = "Elf Sage",
	["엘프 법사"] = "Elf Mage",
	근위병 = "Guard",
	총포수 = "Gunslinger",
	드루이드 = "Druid",
	금단술사 = "Forbidden Mage",
	["엘프 궁수"] = "Elf Archer",
	환영사수 = "Illusion Archer",
	["엘프 기사"] = "Elf Knight",
	허스칼 = "Huscarl",
	["엘프 병사"] = "Elf Soldier",
	암기사 = "Shadow Knight",
	글래디에이터 = "Gladiator",
	["투기 창병"] = "Arena Spearman",
	캐노니어 = "Cannoneer",
	화포수 = "Artillerist",
	["공허 기사"] = "Void Knight",
	["엘프 창병"] = "Elf Spearman",
	우르간 = "Urgan",
	리치로드 = "Lich Lord",
	["데스 로드"] = "Death Lord",
	대천사 = "Archangel",
	["데스 나이트"] = "Death Knight",
	약탈자 = "Raider",
	그리즐 = "Grizzle",
	["파멸의 천사"] = "Angel of Ruin",
	워베어 = "Warbear",
	["해골 투사"] = "Skull Fighter",
	성기병 = "Holy Cavalier",
	["해골 근위병"] = "Skull Guard",
	["해골 중기병"] = "Skull Lancer",
	월광사제 = "Moon Priestess",
	["엘프 중기병"] = "Elf Lancer",
	아포칼립스 = "Apocalypse",
	바이올 = "Viol",
	["그린 섀도우"] = "Green Shadow",
	소울리퍼 = "Soul Reaper",
	후사르 = "Hussar",
	돌격병 = "Charger",
	중기병 = "Heavy Cavalry",
	철기병 = "Iron Cavalry",
	보병 = "Infantry",
	암흑사수 = "Dark Archer",
	레이븐 = "Raven",
	서리칼날 = "Frostblade",
	["초승달 여왕"] = "Crescent Queen",
	크로노워커 = "Chrono Walker",
	장궁병 = "Longbowman",
	경기병 = "Light Cavalry",
	사령기병 = "Dread Cavalry",
	타락천사 = "Fallen Angel",
	환수기병 = "Beast Cavalry",
	도미니온 = "Dominion",
	나이트메어 = "Nightmare",
	척탄병 = "Grenadier",
	해적 = "Pirate",
	랜스마스터 = "Lance Master",
	창술사 = "Spear Adept",
	["윙드 후사르"] = "Winged Hussar",
	셰이드 = "Shade",
	스파르타 = "Spartan",
	["고대 창병"] = "Ancient Spearman",
	검황 = "Sword Emperor",
	황제 = "Emperor",
	해적왕 = "Pirate King",
	천사 = "Angel",
	성황 = "Holy Emperor",
	수호자 = "Guardian",
	["소울 리퍼"] = "Soul Reaper",
	기병 = "Cavalry",
	결투사 = "Duelist",
	암검사 = "Dark Swordsman",
	젠 = "Zen",
	["본 메이지"] = "Bone Mage",
	["암흑 술사"] = "Dark Mage",
	루시엘 = "Luciel",
	["현자 엘프"] = "Sage Elf",
	카오스 = "Chaos",
	안틀러 = "Antler",
	글로리 = "Glory",
	["루나 현자"] = "Luna Sage",
	글룸 = "Gloom",
	["암흑 장군"] = "Dark General",
	["우드 워든"] = "Wood Warden",
	망자 = "Undead",
	["최고 유닛"] = "Best Unit",
	부패자 = "Rotter",
	["흑표범 (Black Panther)"] = "Black Panther",
	["언데드 거한"] = "Undead Brute",
	["페럿 (Ferret)"] = "Ferret",
	["언데드 흉물"] = "Undead Abomination",
	["서커스 단장 (Ringmaster)"] = "Ringmaster",
	["망자 도살자"] = "Undead Butcher",
	["서커스 단장"] = "Ringmaster",
	["망자 검병"] = "Undead Swordman",
	["환술사 (Illusionist)"] = "Illusionist",
	["해골 마도사"] = "Skull Mage",
	곰 = "Bear",
	["원시 법사"] = "Primitive Mage",
	MiniPrinceMan = "Duelist",
	늑대 = "Wolf",
	FerretTamer = "Ferret Tamer",
	MiniSwordMan02 = "Soldier",
	마도사 = "Sorcerer",
	MiniSwordMan03 = "Knight",
	["야생 법사"] = "Wild Mage",
	MiniArcherMan = "Archer",
	MiniArcherMan02 = "Crossbowman",
	["엘프 주술사"] = "Elf Shaman",
	대마법사 = "Archmage",
	MiniArcherMan03 = "Longbowman",
	MiniSpearMan = "Spearman",
	MiniSpearMan02 = "Spearguard",
	MiniSpearMan03 = "Guard",
	MiniMage = "Mage",
	MiniHorseMan03 = "Heavy Cavalry",
	비술사 = "Arcanist",
	["수호 골렘"] = "Guardian Golem",
	["불 정령"] = "Fire Spirit",
	MiniSwordMan = "Warrior",
	["화염 정령"] = "Flame Spirit",
	RingmasterFerret = "Ferret",
	["곰 (Bear)"] = "Bear",
	트릭스터 = "Trickster",
	["멧돼지 (Boar.png)"] = "Boar",
	["페럿 조련사 (Ferret Tamer)"] = "Ferret Tamer",
	해골술사 = "Bone Mage",
	멧돼지 = "Boar",
	마법사 = "Mage",
	["거신 (Colossus)"] = "Colossus",
	페럿 = "Ferret",
	거신 = "Colossus",
	유닛 = "Unit",
	기본 = "Basic",
	흑표범 = "Black Panther",
	["엘프 사수"] = "Elf Marksman",
	["페럿 조련사"] = "Ferret Tamer",
	명궁 = "Sharpshooter",
	환술사 = "Illusionist",
	["트릭스터 (Trickster)"] = "Trickster",
	["광대 (Jester)"] = "Jester",
	광대 = "Jester",
	해골궁수 = "Skeleton Archer",
	궁수 = "Archer",
	["미끼 인형"] = "Decoy Dummy",
	DecoyDummy = "Decoy Dummy",
	투사 = "Fighter",
	GuardianGolem = "Guardian Golem",
	MiniColossus = "Colossus",
	MiniPanther = "Black Panther",
	["해골 투사_aspd02"] = "Skull Fighter",
	MiniHorseMan03_hp03 = "Elf Cavalry",
	MiniHorseMan03_hp02 = "Holy Cavalier",
	MiniHorseMan = "Cavalry",
	이클립스 = "Eclipse",
	은빛사수 = "Silver Sniper",
	폭파대장 = "Demolitionist",
	정찰병 = "Scout",
	프랑켄슈타인 = "Frankenstein",
	빅터 = "Victor",
	["엔트 로드"] = "Ent Lord",
	백기사 = "White Knight",
	심판관 = "Arbiter",
	팔라딘 = "Paladin",
	RarePaladin = "Paladin",
	템플러 = "Templar",
	성기사 = "Holy Knight",
	엘드가드 = "Eldguard",
	치유술사 = "Healer",
	침묵병 = "Silencer",
	리치 = "Lich",
	팬텀 = "Phantom",
	듀라한 = "Dullahan",
	레버넌트 = "Revenant",
	타이탄 = "Titan",
	["엘프 근위병"] = "Elf Guard",
	스펙터 = "Specter",
	["사신 기사"] = "Reaper Knight",
	크러셔 = "Crusher"
}
M.unitNameDisplayMap = {
	["리치로드 (Lich Lord)"] = "리치로드",
	["리치 (Lich)"] = "리치",
	["망자 (Undead)"] = "망자",
	["부패자 (Rotter)"] = "부패자",
	["언데드 거한 (Undead Brute)"] = "언데드 거한",
	["언데드 흉물 (Undead Abomination)"] = "언데드 흉물",
	["망자 도살자 (Undead Butcher)"] = "망자 도살자",
	["예지술사 (Diviner)"] = "예지술사",
	["Grail Knight"] = "성배기사",
	Phantom = "팬텀",
	["White Knight"] = "백기사",
	Dullahan = "듀라한",
	Slayer = "슬레이어",
	["랜서 (Lancer)"] = "랜서",
	["Skull Fighter"] = "해골 투사",
	["Lich Lord"] = "리치로드",
	Lich = "리치",
	Undead = "망자",
	["Lance Master"] = "랜스마스터",
	Valkyrie = "발키리",
	["Spear Adept"] = "창술사",
	["Sky Spearman"] = "천공병",
	Lancer = "랜서",
	["Undead Abomination"] = "언데드 흉물",
	["천공병 (Sky Spearman)"] = "천공병",
	["Undead Butcher"] = "망자 도살자",
	Rotter = "부패자",
	["Undead Swordman"] = "망자 검병",
	["이클립스 (Eclipse)"] = "이클립스",
	["세라프 (Seraph)"] = "세라프",
	["은빛사수 (Silver Sniper)"] = "은빛사수",
	["큐피드 (Cupid)"] = "큐피드",
	["예언자 (Oracle)"] = "예언자",
	["Undead Brute"] = "언데드 거한",
	["발키리 (Valkyrie)"] = "발키리",
	["창술사 (Spear Adept)"] = "창술사",
	Specter = "스펙터",
	["Soul Reaper"] = "소울리퍼",
	Titan = "타이탄",
	Reaper = "리퍼",
	켄타로우스 = "켄타우로스",
	["Fallen Angel"] = "타락천사",
	["타락천사 (Fallen Angel)"] = "타락천사",
	Dominion = "도미니온",
	Archangel = "대천사",
	Angel = "천사",
	Shade = "셰이드",
	["Crescent Queen"] = "초승달 여왕",
	["초승달 여왕 (Crescent Queen)"] = "초승달 여왕",
	["Moon Priestess"] = "월광사제",
	Nightmare = "나이트메어",
	["망자 검병 (Undead Swordman)"] = "망자 검병",
	Wildheart = "숲의 심장",
	["Chrono Walker"] = "크로노워커",
	Phase = "페이즈",
	["Dark Mage"] = "흑마법사",
	Warlock = "워록",
	Archmage = "아크메이지",
	["Abyss Mage"] = "심연술사",
	["Dread Cavalry"] = "사령기병",
	["Beast Cavalry"] = "환수기병",
	Sylvan = "실반",
	["랜스마스터 (Lance Master)"] = "랜스마스터",
	Oracle = "예언자",
	Diviner = "예지술사",
	["사령기병 (Dread Cavalry)"] = "사령기병",
	["Angel of Ruin"] = "파멸의 천사",
	원시법사 = "원시 법사",
	암흑술사 = "암흑 술사",
	본메이지 = "본 메이지",
	엘프기병 = "엘프 기병",
	우드워든 = "우드 워든",
	Sharpshooter = "명궁",
	암흑장군 = "암흑 장군",
	Cupid = "큐피드",
	["Silver Sniper"] = "은빛사수",
	Eclipse = "이클립스",
	Seraph = "세라프",
	야생법사 = "야생 법사",
	엘프법사 = "엘프 법사",
	엘프창병 = "엘프 창병",
	엘프궁수 = "엘프 궁수",
	엔트로드 = "엔트 로드",
	사신기사 = "사신 기사",
	화염기사 = "화염 기사",
	공허기사 = "공허 기사",
	야수기사 = "야수 기사",
	해골기사 = "해골 기사",
	엘프기사 = "엘프 기사",
	엘프병사 = "엘프 병사",
	["켄타로우스 (Centaur)"] = "켄타우로스",
	["심연술사 (Abyss Mage)"] = "심연술사",
	["흑마법사 (Dark Mage)"] = "흑마법사",
	["워록 (Warlock)"] = "워록",
	["아크메이지 (Archmage)"] = "아크메이지",
	["해골 투사_aspd02"] = "해골 투사",
	["환수기병 (Beast Cavalry)"] = "환수기병",
	["실반 (Sylvan)"] = "실반",
	["페이즈 (Phase)"] = "페이즈",
	["크로노워커 (Chrono Walker)"] = "크로노워커",
	["숲의 심장 (Wildheart)"] = "숲의 심장",
	["나이트메어 (Nightmare)"] = "나이트메어",
	["월광사제 (Moon Priestess)"] = "월광사제",
	Apocalypse = "아포칼립스",
	["아포칼립스 (Apocalypse)"] = "아포칼립스",
	["셰이드 (Shade)"] = "셰이드",
	["천사 (Angel)"] = "천사",
	["대천사 (Archangel)"] = "대천사",
	["도미니온 (Dominion)"] = "도미니온",
	["Forbidden Mage"] = "금단술사",
	["파멸의 천사 (Angel of Ruin)"] = "파멸의 천사",
	["스펙터 (Specter)"] = "스펙터",
	LegendarySpecter = "스펙터",
	["리퍼 (Reaper)"] = "리퍼",
	["타이탄 (Titan)"] = "타이탄",
	CrownRevenant = "타이탄",
	["소울리퍼 (Soul Reaper)"] = "소울리퍼",
	["성배기사 (Grail Knight)"] = "성배기사",
	["팬텀 (Phantom)"] = "팬텀",
	["백기사 (White Knight)"] = "백기사",
	["듀라한 (Dullahan)"] = "듀라한",
	["슬레이어 (Slayer)"] = "슬레이어",
	["명궁 (Sharpshooter)"] = "명궁",
	["금단술사 (Forbidden Mage)"] = "금단술사"
}

function M.normalizeUnitName(a1)
	if a1 == "SpearRevenant" then
		a1 = "레버넌트"
	end

	return fn6("unit.display." .. tostring(a1 or ""), "ko", M.unitNameDisplayMap[a1] or a1)
end

M.classTypeMap = {
	치명형 = "Critical",
	파쇄형 = "Breaker",
	균형형 = "Balanced",
	암살형 = "Assassin",
	방어형 = "Defender",
	확산형 = "Diffusion",
	일반형 = "Normal",
	전면형 = "Frontline",
	철벽형 = "Tank",
	공속형 = "Swift",
	범위형 = "Area",
	소환형 = "Summoner",
	공격형 = "Striker",
	회복형 = "Healer",
	증폭형 = "Amplifier"
}

function M.translateClassType(a1, a2)
	a2 = a2 or "ko"

	if not a1 then
		return a1
	end

	local v1 = a2 == "en" and (M.classTypeMap[a1] or a1) or a1

	if a2 == "en" then
		v1 = fn8(v1, "")
	end

	return fn6("class_type." .. tostring(a1), a2, v1)
end

function M.findUnitName(self, a1)
	local v1 = M[a1]

	if type(self) ~= "string" or not v1 then
		return nil
	end

	local v5 = M.normalizeUnitName(self)
	local v6 = v1["unit.name." .. self] or v1["unit.name." .. tostring(v5)]

	if v6 then
		return v6
	end

	local v7 = fn7(self)

	if v7 then
		local v8 = self:match("^(.-)%s*%([^()]+%)%s*$")
		local v9 = v8 and M.normalizeUnitName(v8)
		local v10 = v9 and v1["unit.name." .. v9]

		if v10 then
			return v10
		end
	end

	v7 = v7 or M.unitNameMap[v5] or M.unitNameMap[self] or self

	local v11 = M.normalizeUnitName(v7)
	local v12 = v1["unit.name." .. tostring(v11)] or v1["unit.name." .. v7]

	if v12 then
		return v12
	end

	for i, item in ipairs((M.unitNameAliasKeys or {})[v7] or {}) do
		local v13 = v1["unit.name." .. item]

		if v13 then
			return v13
		end
	end

	return nil
end

function M.translateUnitName(self, a1)
	a1 = a1 or "ko"

	if type(self) ~= "string" then
		return self
	end

	local v1 = self
	local v5 = self:match("^그림자 (.+)$") or self:match("^ENEMY_(.+)$")

	if v5 then
		local v6

		if not M.enemyNameMap[v5] and not M.enemyNameKoMap[v5] and (not M.en or not M.en["enemy.name." .. v5]) and (not M.ko or not M.ko["enemy.name." .. v5]) then
			v6 = M.translateUnitName(v5, a1)
		else
			v6 = M.getEnemyName(v5, nil, a1)
		end

		return string.format(M.getText("unit_shadow_name_fmt", a1), v6)
	end

	if a1 == "en" then
		local v7 = fn6("unit.name." .. tostring(v1 or ""), a1, nil)

		if v7 then
			return v7
		end

		local v8 = fn7(v1)

		if v8 then
			return M.findUnitName(v1, a1) or v8
		end
	end

	local unitName = M.findUnitName(self, a1)

	if unitName then
		return unitName
	end

	self = M.normalizeUnitName(self)

	if self then
		local v9 = a1 == "en" and (M.unitNameMap[self] or M.unitNameMap[v1] or self) or self

		if a1 ~= "ko" and a1 ~= "en" then
			v9 = M.findUnitName(v1, "en") or M.unitNameMap[self] or M.unitNameMap[v1] or fn7(v1) or self
		end

		if a1 == "en" then
			v9 = fn8(v9, fn7(v1) or tostring(v1 or self or "")) or "Unknown"
		end

		return fn6("unit.name." .. tostring(self), a1, v9)
	end

	return self
end

M.imprintNameMap = {
	volley = "Volley",
	pierce = "Pierce",
	brace = "Buildup",
	fortify = "Fortify",
	chain = "Chain",
	execute = "Execute",
	fear = "Fear",
	shrink = "Shrink",
	self_destruct = "Self-Destruct",
	enlarge = "Enlarge",
	lifesteal = "Lifesteal",
	colossus_descent = "Colossus",
	block = "Block",
	ruin = "Ruin",
	poison = "Poison",
	majesty = "Majesty",
	knockback = "Knockback",
	revival = "Revival",
	bash = "Bash",
	skyward_strike = "Skyward Strike",
	relentless = "Relentless",
	soul_split = "Soul Split",
	overdrive = "Overdrive",
	shadow_clone = "Shadow Clone",
	chill = "Chill",
	meteor = "Meteor",
	overlord = "Overlord",
	earthquake = "Earthquake",
	transfer = "Transfer",
	undying_soul = "Undying Soul",
	blind = "Blind",
	timeless = "Timeless"
}
M.imprintShortDescMap = {
	volley = "Extra Strike",
	pierce = "Piercing Hit",
	brace = "Strike Boost",
	fortify = "DMG Reduce",
	chain = "Chain Hit",
	execute = "Execute",
	fear = "Panic",
	shrink = "Weaken",
	self_destruct = "Explosion",
	enlarge = "Giant Form",
	lifesteal = "Lifesteal",
	colossus_descent = "Colossus",
	block = "Block",
	ruin = "DoT Aura",
	poison = "Poison",
	majesty = "Debuff Foes",
	knockback = "Knockback",
	revival = "Revive",
	bash = "Stun",
	skyward_strike = "Launch",
	relentless = "Combo Speed",
	soul_split = "Soul Split",
	overdrive = "Kill Boost",
	shadow_clone = "Clone",
	chill = "Slow",
	meteor = "Cataclysm",
	overlord = "Shadow Lord",
	earthquake = "AoE Stun",
	transfer = "Spread",
	undying_soul = "Soul",
	blind = "Blind",
	timeless = "Time Stop"
}
M.imprintDescMap = {
	pierce_1 = "Basic attacks pierce up to 1 additional target, dealing {atk.png} 25% damage.",
	meteor_2 = "Basic attacks have a 10% chance to call down a meteor, dealing 210% {atk.png} damage to each of up to 3 nearby enemies. Higher maximum {hp.png} increases the meteor size and blast radius.",
	fortify_5 = "DMG taken -34%",
	meteor_1 = "Basic attacks have a 10% chance to call down a meteor, dealing 180% {atk.png} damage to each of up to 3 nearby enemies. Higher maximum {hp.png} increases the meteor size and blast radius.",
	fortify_4 = "DMG taken -31%",
	earthquake_5 = "Attacks have a 12% chance to deal 180% {atk.png} damage to all enemies on the battlefield and stun them.",
	fortify_3 = "DMG taken -27%",
	earthquake_4 = "Attacks have a 12% chance to deal 160% {atk.png} damage to all enemies on the battlefield and stun them.",
	fortify_2 = "DMG taken -22%",
	earthquake_3 = "Attacks have a 12% chance to deal 140% {atk.png} damage to all enemies on the battlefield and stun them.",
	fortify_1 = "DMG taken -15%",
	earthquake_2 = "Attacks have a 12% chance to deal 120% {atk.png} damage to all enemies on the battlefield and stun them.",
	earthquake_1 = "Attacks have a 12% chance to deal 100% {atk.png} damage to all enemies on the battlefield and stun them.",
	execute_5 = "On hit, instantly kills enemies at 18% {hp.png} or less.",
	execute_4 = "On hit, instantly kills enemies at 16% {hp.png} or less.",
	execute_3 = "On hit, instantly kills enemies at 14% {hp.png} or less.",
	execute_2 = "On hit, instantly kills enemies at 12% {hp.png} or less.",
	execute_1 = "On hit, instantly kills enemies at 10% {hp.png} or less.",
	enlarge_5 = "When hit: 15% chance to become Giant for 5s, gaining +40% max {hp.png} and +35% {atk.png}.",
	enlarge_4 = "When hit: 15% chance to become Giant for 4.5s, gaining +38% max {hp.png} and +33% {atk.png}.",
	enlarge_3 = "When hit: 15% chance to become Giant for 4s, gaining +35% max {hp.png} and +30% {atk.png}.",
	enlarge_2 = "When hit: 15% chance to become Giant for 3.5s, gaining +32% max {hp.png} and +27% {atk.png}.",
	enlarge_1 = "When hit: 15% chance to become Giant for 3s, gaining +30% max {hp.png} and +25% {atk.png}.",
	shrink_5 = "On basic attack, has a 20% chance to shrink the enemy for 3 seconds. Shrunk enemies have {atk.png} -40%, and their {aspd.png} becomes slower than this unit.",
	shrink_4 = "On basic attack, has a 16% chance to shrink the enemy for 3 seconds. Shrunk enemies have {atk.png} -35%, and their {aspd.png} becomes slower than this unit.",
	shrink_3 = "On basic attack, has a 14% chance to shrink the enemy for 3 seconds. Shrunk enemies have {atk.png} -30%, and their {aspd.png} becomes slower than this unit.",
	shrink_2 = "On basic attack, has a 12% chance to shrink the enemy for 3 seconds. Shrunk enemies have {atk.png} -25%, and their {aspd.png} becomes slower than this unit.",
	shrink_1 = "On basic attack, has a 10% chance to shrink the enemy for 3 seconds. Shrunk enemies have {atk.png} -20%, and their {aspd.png} becomes slower than this unit.",
	chill_5 = "On attack: reduces the target's {aspd.png} and {spd.png} by 45% for 2s (half against bosses).",
	chill_4 = "On attack: reduces the target's {aspd.png} and {spd.png} by 40% for 2s (half against bosses).",
	chill_3 = "On attack: reduces the target's {aspd.png} and {spd.png} by 35% for 2s (half against bosses).",
	chill_2 = "On attack: reduces the target's {aspd.png} and {spd.png} by 30% for 2s (half against bosses).",
	chill_1 = "On attack: reduces the target's {aspd.png} and {spd.png} by 25% for 2s (half against bosses).",
	chain_5 = "On hit: chain to 5 nearest enemies",
	chain_4 = "On hit: chain to 4 nearest enemies",
	chain_3 = "On hit: chain to 3 nearest enemies",
	chain_2 = "On hit: chain to 2 nearest enemies",
	chain_1 = "On hit: chain to 1 nearest enemy",
	fear_5 = "Hits have a 25% chance to make the target flee in fear for 1.2s.",
	fear_4 = "Hits have a 22% chance to make the target flee in fear for 1.1s.",
	fear_3 = "Hits have a 19% chance to make the target flee in fear for 1s.",
	fear_2 = "Hits have a 17% chance to make the target flee in fear for 0.9s.",
	fear_1 = "Hits have a 15% chance to make the target flee in fear for 0.8s.",
	self_destruct_5 = "On death, explodes, dealing 100% of its max {hp.png} to each nearby enemy and stunning them for 1s.",
	self_destruct_4 = "On death, explodes, dealing 90% of its max {hp.png} to each nearby enemy and stunning them for 1s.",
	self_destruct_3 = "On death, explodes, dealing 80% of its max {hp.png} to each nearby enemy and stunning them for 1s.",
	self_destruct_2 = "On death, explodes, dealing 70% of its max {hp.png} to each nearby enemy and stunning them for 1s.",
	self_destruct_1 = "On death, explodes, dealing 60% of its max {hp.png} to each nearby enemy and stunning them for 1s.",
	lifesteal_5 = "Recover 12% of dmg dealt as HP",
	lifesteal_4 = "Recover 10% of dmg dealt as HP",
	lifesteal_3 = "Recover 8% of dmg dealt as HP",
	lifesteal_2 = "Recover 6% of dmg dealt as HP",
	lifesteal_1 = "Recover 4% of dmg dealt as HP",
	block_5 = "30% chance to block incoming attacks",
	block_4 = "26% chance to block incoming attacks",
	block_3 = "22% chance to block incoming attacks",
	block_2 = "18% chance to block incoming attacks",
	block_1 = "15% chance to block incoming attacks",
	poison_5 = "25% chance on attack: poison the target for 5s, dealing 2% of its max {hp.png} every 0.5s",
	poison_4 = "25% chance on attack: poison the target for 4s, dealing 1.8% of its max {hp.png} every 0.5s",
	poison_3 = "25% chance on attack: poison the target for 3s, dealing 1.6% of its max {hp.png} every 0.5s",
	poison_2 = "25% chance on attack: poison the target for 2.5s, dealing 1.4% of its max {hp.png} every 0.5s",
	poison_1 = "25% chance on attack: poison the target for 2s, dealing 1.2% of its max {hp.png} every 0.5s",
	knockback_5 = "18% chance on attack: launch target far away",
	knockback_4 = "18% chance on attack: powerfully knock back target",
	knockback_3 = "18% chance on attack: push target back far",
	knockback_2 = "18% chance on attack: firmly knock back target",
	knockback_1 = "18% chance on attack: slightly knock back target",
	bash_5 = "18% chance on attack: stun target for 1.3s",
	bash_4 = "18% chance on attack: stun target for 1.1s",
	bash_3 = "18% chance on attack: stun target for 0.9s",
	bash_2 = "18% chance on attack: stun target for 0.7s",
	bash_1 = "18% chance on attack: stun target for 0.5s",
	relentless_5 = "Gain {aspd.png} +6% per consecutive attack (max 6 stacks)",
	relentless_4 = "Gain {aspd.png} +6% per consecutive attack (max 5 stacks)",
	relentless_3 = "Gain {aspd.png} +5% per consecutive attack (max 5 stacks)",
	relentless_2 = "Gain {aspd.png} +5% per consecutive attack (max 4 stacks)",
	timeless_5 = "18% chance on attack: stop time for 6s",
	relentless_1 = "Gain {aspd.png} +4% per consecutive attack (max 4 stacks)",
	timeless_4 = "15% chance on attack: stop time for 5s",
	overdrive_5 = "After defeating an enemy, the next basic attack is empowered by {atk.png} +300%.",
	timeless_3 = "12% chance on attack: stop time for 4s",
	overdrive_4 = "After defeating an enemy, the next basic attack is empowered by {atk.png} +250%.",
	timeless_2 = "10% chance on attack: stop time for 3.5s",
	overdrive_3 = "After defeating an enemy, the next basic attack is empowered by {atk.png} +200%.",
	timeless_1 = "8% chance on attack: stop time for 3s",
	overdrive_2 = "After defeating an enemy, the next basic attack is empowered by {atk.png} +150%.",
	undying_soul_5 = "On death: remain in battle as a Soul (80% {atk.png})",
	overdrive_1 = "After defeating an enemy, the next basic attack is empowered by {atk.png} +100%.",
	undying_soul_4 = "On death: remain in battle as a Soul (70% {atk.png})",
	transfer_5 = "On attack, 30% of the damage dealt spreads to 3 other nearby enemies.",
	undying_soul_3 = "On death: remain in battle as a Soul (60% {atk.png})",
	transfer_4 = "On attack, 40% of the damage dealt spreads to 2 other nearby enemies.",
	undying_soul_2 = "On death: remain in battle as a Soul (50% {atk.png})",
	transfer_3 = "On attack, 35% of the damage dealt spreads to 2 other nearby enemies.",
	undying_soul_1 = "On death: remain in battle as a Soul (40% {atk.png})",
	transfer_2 = "On attack, 40% of the damage dealt spreads to 1 other nearby enemy.",
	overlord_5 = "Turn up to 4 slain enemies into followers with +50% {hp.png} and {atk.png}. Boss followers get no bonus and stay only until the next boss fight.",
	transfer_1 = "On attack, 30% of the damage dealt spreads to 1 other nearby enemy.",
	overlord_4 = "Turn up to 4 slain enemies into followers with +25% {hp.png} and {atk.png}. Boss followers get no bonus and stay only until the next boss fight.",
	blind_5 = "16% chance on attack: blind target for 1.3s (attacks miss)",
	overlord_3 = "Turn up to 4 slain enemies into followers. Boss followers stay only until the next boss fight.",
	blind_4 = "16% chance on attack: blind target for 1s (attacks miss)",
	overlord_2 = "Turn up to 3 slain enemies into followers. Boss followers stay only until the next boss fight.",
	blind_3 = "16% chance on attack: blind target for 0.8s (attacks miss)",
	overlord_1 = "Turn up to 2 slain enemies into followers. Boss followers stay only until the next boss fight.",
	blind_2 = "16% chance on attack: blind target for 0.6s (attacks miss)",
	colossus_descent_5 = "Summon a Colossus ({hp.png} 400%, {atk.png} 90%). Knockback stuns 0.8s",
	blind_1 = "16% chance on attack: blind target for 0.4s (attacks miss)",
	colossus_descent_4 = "Summon a Colossus ({hp.png} 340%, {atk.png} 75%). Knockback stuns 0.6s",
	volley_5 = "Every 3rd basic attack immediately strikes the same target again for {atk.png} 130% damage.",
	colossus_descent_3 = "Summon a Colossus ({hp.png} 300%, {atk.png} 60%). Knockback stuns 0.4s",
	volley_4 = "Every 3rd basic attack immediately strikes the same target again for {atk.png} 100% damage.",
	colossus_descent_2 = "Summon a Colossus ({hp.png} 240%, {atk.png} 50%)",
	volley_3 = "Every 3rd basic attack immediately strikes the same target again for {atk.png} 80% damage.",
	colossus_descent_1 = "Summon a Colossus ({hp.png} 200%, {atk.png} 40%)",
	volley_2 = "Every 3rd basic attack immediately strikes the same target again for {atk.png} 60% damage.",
	ruin_5 = "Presence: all enemies take 20% {atk.png} as DoT/sec",
	volley_1 = "Every 3rd basic attack immediately strikes the same target again for {atk.png} 40% damage.",
	ruin_4 = "Presence: all enemies take 16% {atk.png} as DoT/sec",
	brace_5 = "After a basic attack, the next basic attack is empowered by {atk.png} +80%.",
	ruin_3 = "Presence: all enemies take 12% {atk.png} as DoT/sec",
	brace_4 = "After a basic attack, the next basic attack is empowered by {atk.png} +65%.",
	ruin_2 = "Presence: all enemies take 9% {atk.png} as DoT/sec",
	brace_3 = "After a basic attack, the next basic attack is empowered by {atk.png} +50%.",
	ruin_1 = "Presence: all enemies take 6% {atk.png} as DoT/sec",
	brace_2 = "After a basic attack, the next basic attack is empowered by {atk.png} +35%.",
	majesty_5 = "Presence: all enemies -42% {atk.png}, -45% Max {hp.png}",
	brace_1 = "After a basic attack, the next basic attack is empowered by {atk.png} +25%.",
	majesty_4 = "Presence: all enemies -35% {atk.png}, -38% Max {hp.png}",
	pierce_5 = "Basic attacks pierce up to 3 additional targets, dealing {atk.png} 35% damage.",
	majesty_3 = "Presence: all enemies -27% {atk.png}, -30% Max {hp.png}",
	pierce_4 = "Basic attacks pierce up to 2 additional targets, dealing {atk.png} 45% damage.",
	majesty_2 = "Presence: all enemies -20% {atk.png}, -23% Max {hp.png}",
	pierce_3 = "Basic attacks pierce up to 2 additional targets, dealing {atk.png} 35% damage.",
	majesty_1 = "Presence: all enemies -12% {atk.png}, -15% Max {hp.png}",
	revival_5 = "Revive once at 80% {hp.png} with +40% {atk.png} for 16s",
	revival_4 = "Revive once at 70% {hp.png} with +35% {atk.png} for 14s",
	revival_3 = "Revive once at 60% {hp.png} with +30% {atk.png} for 12s",
	revival_2 = "Revive once at 50% {hp.png} with +25% {atk.png} for 10s",
	revival_1 = "Revive once at 40% {hp.png} with +20% {atk.png} for 8s",
	skyward_strike_5 = "Hits have a 12% chance to launch the enemy into the air for 1.2s. When it lands, nearby enemies take 200% {atk.png} damage.",
	skyward_strike_4 = "Hits have a 12% chance to launch the enemy into the air for 1.1s. When it lands, nearby enemies take 175% {atk.png} damage.",
	skyward_strike_3 = "Hits have a 12% chance to launch the enemy into the air for 1s. When it lands, nearby enemies take 150% {atk.png} damage.",
	skyward_strike_2 = "Hits have a 12% chance to launch the enemy into the air for 0.9s. When it lands, nearby enemies take 130% {atk.png} damage.",
	skyward_strike_1 = "Hits have a 12% chance to launch the enemy into the air for 0.8s. When it lands, nearby enemies take 110% {atk.png} damage.",
	soul_split_5 = "Basic attack hits pull the enemy's soul out of its body for 5s. Damage dealt to the soul is also dealt to the body.",
	soul_split_4 = "Basic attack hits pull the enemy's soul out of its body for 4.5s. Damage dealt to the soul is also dealt to the body.",
	soul_split_3 = "Basic attack hits pull the enemy's soul out of its body for 4s. Damage dealt to the soul is also dealt to the body.",
	soul_split_2 = "Basic attack hits pull the enemy's soul out of its body for 3.5s. Damage dealt to the soul is also dealt to the body.",
	soul_split_1 = "Basic attack hits pull the enemy's soul out of its body for 3s. Damage dealt to the soul is also dealt to the body.",
	shadow_clone_5 = "Summon a clone (75% of this unit's {hp.png}, 90% of its {atk.png}) to fight alongside it for 8s. A new clone appears 2s after the last one is gone.",
	shadow_clone_4 = "Summon a clone (70% of this unit's {hp.png}, 85% of its {atk.png}) to fight alongside it for 8s. A new clone appears 2s after the last one is gone.",
	shadow_clone_3 = "Summon a clone (65% of this unit's {hp.png}, 80% of its {atk.png}) to fight alongside it for 8s. A new clone appears 2s after the last one is gone.",
	shadow_clone_2 = "Summon a clone (60% of this unit's {hp.png}, 75% of its {atk.png}) to fight alongside it for 8s. A new clone appears 2s after the last one is gone.",
	shadow_clone_1 = "Summon a clone (55% of this unit's {hp.png}, 70% of its {atk.png}) to fight alongside it for 8s. A new clone appears 2s after the last one is gone.",
	meteor_5 = "Basic attacks have a 10% chance to call down a meteor, dealing 300% {atk.png} damage to each of up to 3 nearby enemies. Higher maximum {hp.png} increases the meteor size and blast radius.",
	meteor_4 = "Basic attacks have a 10% chance to call down a meteor, dealing 270% {atk.png} damage to each of up to 3 nearby enemies. Higher maximum {hp.png} increases the meteor size and blast radius.",
	pierce_2 = "Basic attacks pierce up to 1 additional target, dealing {atk.png} 35% damage.",
	meteor_3 = "Basic attacks have a 10% chance to call down a meteor, dealing 240% {atk.png} damage to each of up to 3 nearby enemies. Higher maximum {hp.png} increases the meteor size and blast radius."
}
M.randomOptionNameMap = {
	["24"] = "Combat Experience",
	["06"] = "Kill Haste",
	["23"] = "Calculated Luck",
	["05"] = "Finishing Blow",
	["22"] = "Skill Acceleration",
	["04"] = "Opening Strike",
	["21"] = "Boss Slayer",
	["03"] = "Reflex",
	["20"] = "Reckoning Day",
	["02"] = "Survival Instinct",
	["19"] = "Base Guardian",
	["01"] = "Battle Instinct",
	["18"] = "Emergency Fund",
	["29"] = "Anchored Stance",
	["17"] = "Lone Wolf",
	["30"] = "Chain Casting",
	["16"] = "Kill Recovery",
	["31"] = "Bounty",
	["15"] = "Combat Shift",
	["32"] = "Heavyweight",
	["14"] = "Leadership",
	["12"] = "Packed Lunch",
	["13"] = "Golden Egg",
	["11"] = "Blood Pact",
	["28"] = "Rapid Strikes",
	["10"] = "Battle Fervor",
	["27"] = "Opportunity Strikes",
	["09"] = "Blood Rage",
	["26"] = "Versatile",
	["08"] = "Berserk",
	["25"] = "Predatory Instinct",
	["07"] = "Undying"
}
M.randomOptionEffectMap = {
	["24"] = "Every 10 enemies killed: basic attack damage +1%.",
	["06"] = "On kill: {aspd.png} +15~35% for 5s",
	["23"] = "Every 2 nudges or blasts that create a new winning line grant {atk.png} +1%.",
	["05"] = "Last enemy {atk.png} +15~35%",
	["22"] = "Active skill cooldown -8~16%",
	["04"] = "First attack {atk.png} +25~45%",
	["21"] = "{atk.png} +30~50% in Boss Wave",
	["03"] = "{aspd.png} +4~8%",
	["20"] = "{atk.png} +30~50% in Judgment Wave",
	["02"] = "{hp.png} +8~12%",
	["19"] = "Prioritize enemies near the base and deal {atk.png} +15~35% damage to that enemy",
	["01"] = "{atk.png} +6~10%",
	["18"] = "On absorb: {gold.png} +50~250",
	["29"] = "Cannot move voluntarily. {dist.png} +40, {atk.png} +15%.",
	["17"] = "If there are no other allies of the same class: {atk.png} +8~16%, damage taken -3~7%",
	["30"] = "Kills with an attack skill reduce its remaining cooldown by 15~35%. Once per cast.",
	["16"] = "On kill, restore 4~8% of max {hp.png}. Up to 3 times per battle",
	["31"] = "Gain {gold.png} +5~9 for each enemy killed.",
	["15"] = "Above 50% HP: {atk.png} +20%. At 50% HP or below: Damage Taken -20%",
	["32"] = "Occupies 2 unit slots. {hp.png} +50%, {atk.png} +35%.",
	["14"] = "This unit doesn't count toward max units",
	["12"] = "On absorb: Absorb LV +1~5",
	["13"] = "On absorb: {essence.png} +1~5",
	["11"] = "{atk.png} +4~8% per fallen ally",
	["28"] = "{aspd.png} +40%. {atk.png} -30%.",
	["10"] = "Every 2s after combat begins: {atk.png} +3~7% per stack (max 5 stacks)",
	["27"] = "Basic attack damage +15~35% against debuffed enemies.",
	["09"] = "Missing HP grants up to {atk.png} +25~45%",
	["26"] = "Receives the effects of every class's basic training manuals you own, regardless of its own class.",
	["08"] = "{atk.png} +18~32% / Damage Taken +10~18%",
	["25"] = "Basic attacks prioritize the attackable enemy with the lowest current {hp.png}.",
	["07"] = "On death: survive once for 1s at 1 {hp.png}"
}

function M.getRandomOptionEffect(a1, a2, a3, a4)
	a3 = a3 or "ko"

	if not a1 then
		return a3 == "en" and fn8(a2, "") or a2
	end

	local v1 = tostring(a1)
	local v5 = a3 == "en" and (M.randomOptionEffectMap[v1] or a2) or a2

	if a3 == "en" then
		v5 = fn8(v5, "")
	end

	local v6 = fn6("random_option.effect." .. v1, a3, v5)

	if v1 == "23" and a4 then
		local v7 = fn6("random_option.calculated_luck_total", a3, a3 == "en" and "Accumulated: {atk.png} +%d%%" or "누적: {atk.png} +%d%%")
		local v8, v9 = require("src.data.randomoption").getCalculatedLuckProgress(a4)
		local v10 = fn6("random_option.calculated_luck_progress", a3, a3 == "en" and "Progress to next increase: %d / 2" or "다음 성장까지 %d / 2")

		v6 = v6 .. "\n" .. v7:format(v8) .. "\n" .. v10:format(v9)
	elseif v1 == "24" and a4 then
		local v11, v12 = require("src.data.randomoption").getCombatExperienceProgress(a4)
		local v13 = fn6("random_option.combat_experience_total", a3, a3 == "en" and "Basic attack damage +%d%%" or "기본 공격 피해 +%d%%")
		local v14 = fn6("random_option.combat_experience_progress", a3, a3 == "en" and "Progress to next increase: %d / 10" or "다음 성장까지 %d / 10")

		v6 = v6 .. "\n" .. v13:format(v11) .. "\n" .. v14:format(v12)
	end

	return v6
end

local s2 = {
	"~",
	"～",
	"–",
	"—"
}

local function fn9(a1)
	local v1
	local v5

	for i, item in ipairs(s2) do
		local v6, v7 = a1:find("[%+%-]?%d*%.?%d+%s*" .. item .. "%s*[%+%-]?%d*%.?%d+%%?")

		if v6 and (not v1 or v6 < v1) then
			v1, v5 = v6, v7
		end
	end

	return v1, v5
end

local function fn10(a1, a2)
	if a2 == nil then
		return a1
	end

	a2 = tostring(a2)

	if a1 == "" then
		return a2
	end

	local v1, v5 = fn9(a1)

	if not v1 then
		return a1
	end

	local v6 = a1:sub(v1, v5)

	if v6:sub(-1) == "%" and not a2:find("%", 1, true) then
		a2 = a2 .. "%"
	end

	if not v6:find("^[%+%-]") then
		a2 = a2:gsub("^[%+%-]", "")
	end

	return a1:sub(1, v1 - 1) .. a2 .. a1:sub(v5 + 1)
end

function M.applyRandomOptionVariant(a1, a2)
	a1 = tostring(a1 or "")

	if type(a2) ~= "table" then
		return a1
	end

	a1 = fn10(a1, a2.value)

	return fn10(a1, a2.damageReduction or a2.dmgTaken)
end

M.gradeLabelMap = {
	prism = "Prism",
	rare = "Rare",
	advanced = "Advanced",
	special = "Special",
	normal = "Normal",
	legendary = "Legendary"
}

function M.getGradeLabel(a1, a2, a3)
	a3 = a3 or "ko"

	if not a1 then
		return a2
	end

	local v1 = a3 == "en" and (M.gradeLabelMap[a1] or a2) or a2

	if a3 == "en" then
		v1 = fn8(v1, tostring(a1))
	end

	return fn6("grade.label." .. tostring(a1), a3, v1)
end

function M.spawnChanceText(self, a1)
	self = type(self) == "table" and self or {}

	local gradeChance = tonumber(self.gradeChance)
	local v1 = gradeChance and gradeChance > 0

	if self.grade == "prism" and self.sandboxForcedGrade ~= true and not v1 and self.goldenLeverUpgrade ~= true then
		return M.getText("spawn_jackpot_only", a1)
	end

	if not gradeChance or not (gradeChance >= 0) then
		return ""
	end

	local v5 = gradeChance * 100

	if math.abs(v5 - math.floor(v5 + 0.5)) < 1e-09 then
		return string.format("%d%%", math.floor(v5 + 0.5))
	end

	if v5 < 1 then
		return string.format("%.2f", v5):gsub("0+$", ""):gsub("%.$", "") .. "%"
	end

	return string.format("%.1f%%", v5)
end

function M.getImprintName(a1, a2, a3)
	a3 = a3 or "ko"

	if not a1 then
		return a3 == "en" and fn8(a2, "") or a2
	end

	local v1 = tostring(a1)
	local v5 = a3 == "en" and (M.imprintNameMap[a1] or M.randomOptionNameMap[v1] or a2) or a2

	if a3 == "en" then
		v5 = fn8(v5, v1)
	end

	return fn6("imprint.name." .. v1, a3, fn6("random_option.name." .. v1, a3, v5))
end

function M.getImprintShortDesc(a1, a2, a3)
	a3 = a3 or "ko"

	if not a1 then
		return a3 == "en" and fn8(a2, "") or a2
	end

	local v1 = tostring(a1)
	local v5 = a3 == "en" and (M.imprintShortDescMap[a1] or a2) or a2

	if a3 == "en" then
		v5 = fn8(v5, "")
	end

	return fn6("imprint.short." .. v1, a3, v5)
end

function M.getImprintDesc(a1, a2, a3, a4)
	a4 = a4 or "ko"

	if not a1 then
		return a4 == "en" and fn8(a3, "") or a3
	end

	local v1 = tostring(a1) .. "_" .. tostring(tonumber(a2) or 1)
	local v5 = a4 == "en" and (M.imprintDescMap[v1] or a3) or a3

	if a4 == "en" then
		v5 = fn8(v5, "")
	end

	return fn6("imprint.desc." .. v1, a4, v5)
end

function M.getText(a1, a2)
	return fn6(a1, a2 or "ko", a1)
end

function M.pluralCategory(a1, a2)
	a1 = math.floor(math.abs(tonumber(a1) or 0))

	local v1 = a2 or "ko"

	if v1 == "ru" or v1 == "pl" then
		local v5 = a1 % 10
		local v6 = a1 % 100

		if v1 == "ru" and v5 == 1 and v6 ~= 11 or v1 == "pl" and a1 == 1 then
			return "one"
		end

		if v5 >= 2 and v5 <= 4 and (v6 < 12 or v6 > 14) then
			return "few"
		end

		return "many"
	elseif v1 == "fr" or v1 == "pt" then
		return a1 <= 1 and "one" or "other"
	elseif v1 == "en" or v1 == "de" or v1 == "it" or v1 == "es" or v1 == "tr" then
		return a1 == 1 and "one" or "other"
	end

	return "other"
end

function M.getPlural(a1, a2, a3)
	a3 = a3 or "ko"

	local v1 = a1 .. "_" .. M.pluralCategory(a2, a3)
	local v5 = M[a3]
	local v6 = v5 and v5[v1]

	v6 = v6 or fn6(a1 .. "_other", a3, a1 .. "_other")

	local v7 = tostring(v6)

	return v7:gsub("{n}", tostring(a2)), v7
end

function M.getAwakeningText(self, a1, a2, a3, a4)
	a4 = a4 or "ko"

	local stages = a3 and a1.stages[a3] or a1
	local v1 = stages and stages[a2] or ""

	v1 = a2 == "name" and a4 ~= "ko" and a1.english or v1

	local v5 = "awakening." .. self.version .. "." .. a1.id .. "." .. (a3 and a3 .. "." or "") .. a2

	return fn6(v5, a4, v1)
end

function M.getSkillName(a1, a2, a3)
	a3 = a3 or "ko"

	if not a1 then
		return a3 == "en" and fn8(a2, "") or a2
	end

	local v1 = a3 == "en" and fn8(a2, tostring(a1)) or a2

	return fn6("skill.name." .. tostring(a1), a3, v1)
end

function M.getSkillDesc(a1, a2, a3)
	a3 = a3 or "ko"

	if not a1 then
		return a3 == "en" and fn8(a2, "") or a2
	end

	local v1 = a3 == "en" and fn8(a2, "") or a2

	return fn6("skill.desc." .. tostring(a1), a3, v1)
end

M.questNameMap = {
	advanced_promotion = "Promote a Unit Using Only Advanced+ Units",
	win_with_last_unit = "Win with Only 1 Unit Remaining",
	no_shop_5_waves = "Don't Use the Shop for 5 Waves",
	wave_death_limit_1 = "Lose 1 or Fewer Units in a Wave",
	no_item_5_waves = "Don't Use Items for 5 Waves",
	rank_up_to_2 = "Promote a Unit to 2-Star",
	ranged_units_only = "Keep Only Ranged Units",
	unit_with_3_imprints = "Own a Unit with 3+ Imprints",
	win_with_5_or_fewer_units = "Win with 5 or Fewer Units",
	["3_units_absorbed_once"] = "Absorb at Least Once into 3 Different Units",
	clutch_win = "Win a Spin in the Last 2 Seconds Before Battle",
	absorb_5 = "Absorb 5 Times",
	reach_wave_10_no_3_star = "Reach Wave 10 Without Any 3-Star Units",
	unique_unit_4 = "Own 4 Different Unit Types",
	spin_60_total = "Spin the Slot Machine 60 Times",
	same_unit_4 = "Own 4 of the Same Unit",
	win_with_1_hp = "Win a Wave with 1 HP",
	essence_15_total = "Reach 15 Essence",
	normal_units_only_judgement = "Clear a Judgment Wave with Only Normal Units",
	spin_20_total = "Spin the Slot Machine 20 Times",
	win_with_one_4_star = "Win a Wave with a Single 4-Star+ Unit",
	spin_6_in_one_round = "Spin 6 Times in One Round",
	win_with_3_or_fewer_units = "Win with 3 or Fewer Units",
	no_nudge_5_waves = "Don't Use Nudge for 5 Waves",
	no_absorb_5_waves = "Survive 5 Waves Without Absorbing",
	normal_units_only_5_waves = "Use Only Normal Units for 5 Waves",
	spin_35_total = "Spin the Slot Machine 35 Times",
	absorb_3_unique_symbols = "Absorb 3 Different Unit Types into One Unit"
}
M.ko.quest_status_complete = "수령"
M.ko.quest_status_incomplete = "미완료"
M.ko.quest_status_locked = "닫힘"
M.en.quest_status_complete = "Claim"
M.en.quest_status_incomplete = "Incomplete"
M.en.quest_status_locked = "Locked"

function M.getQuestName(a1, a2, a3)
	a3 = a3 or "ko"

	if not a1 then
		return a3 == "en" and fn8(a2, "") or a2
	end

	local v1 = a3 == "en" and (M.questNameMap[a1] or a2) or a2

	if a3 == "en" then
		v1 = fn8(v1, tostring(a1))
	end

	return fn6("quest.name." .. tostring(a1), a3, v1)
end

M.stoneNameMap = {
	BreezeStone = "Breeze Stone",
	OmenStone = "Omen Stone",
	OriginStone = "Origin Stone",
	RiftStone = "Rift Stone",
	MileStone = "MileStone",
	ZenithStone = "Zenith Stone",
	EclipseStone = "Eclipse Stone",
	SanctumStone = "Sanctum Stone",
	GalaxyStone = "Galaxy Stone",
	ConstellationStone = "Constellation Stone",
	GambitStone = "Gambit Stone",
	SpecialStone = "Special Stone",
	BlessingStone = "Blessing Stone",
	TwinStone = "Twin Stone",
	MasteryStone = "Mastery Stone"
}
M.stoneDescMap = {
	BreezeStone = "",
	OmenStone = "Choose 1 of 3 units.",
	OriginStone = "",
	RiftStone = "",
	MileStone = "",
	ZenithStone = "",
	EclipseStone = "",
	SanctumStone = "",
	GalaxyStone = "{pwr.png}3: Summon 1 unit.\nChoose between 2 subclasses.",
	ConstellationStone = "Summon 3 units.",
	GambitStone = "",
	SpecialStone = "",
	BlessingStone = "",
	TwinStone = "Summon 2 units.",
	MasteryStone = "{pwr.png}2: Summon 1 unit.\nChoose between 2 subclasses."
}

function M.getStoneName(a1, a2, a3)
	a3 = a3 or "ko"

	if not a1 then
		return a3 == "en" and fn8(a2, "") or a2
	end

	local v1 = a3 == "en" and (M.stoneNameMap[a1] or a2) or a2

	if a3 == "en" then
		v1 = fn8(v1, tostring(a1))
	end

	return fn6("stone.name." .. tostring(a1), a3, v1)
end

function M.getStoneDesc(a1, a2, a3)
	a3 = a3 or "ko"

	if not a1 then
		return a3 == "en" and fn8(a2, "") or a2
	end

	local v1 = a3 == "en" and (M.stoneDescMap[a1] or a2) or a2

	if a3 == "en" then
		v1 = fn8(v1, "")
	end

	return fn6("stone.desc." .. tostring(a1), a3, v1)
end

M.coreNameMap = {
	EntropySpoon = "Entropy Spoon",
	ReverseShell = "Reverse Shell",
	PurusaVerdict = "Purusa's Verdict",
	MirageGoblet = "Mirage Goblet",
	Prosperfang = "Prosperfang",
	Resonoscope = "Resonoscope",
	EchoMirror = "Echo Mirror",
	Wishlamp = "Wishlamp",
	Fatecore = "Fatecore",
	Triggerchest = "Triggerchest",
	Revoltail = "Revoltail",
	Rushtrail = "Rushtrail",
	Aetherforge = "Aetherforge",
	Firstflag = "Firstflag",
	Harmoncore = "Harmoncore",
	Calmcore = "Calmcore",
	Chainshroom = "Chainshroom",
	LuckyCharm = "Lucky Charm",
	StellarBlessing = "Stellar Blessing",
	OracleSigil = "Oracle's Sigil"
}
M.coreDescMap = {
	EntropySpoon = "On spin fail, 10% chance to automatically re-roll.",
	ReverseShell = "After 3 consecutive spin failures, the next spin is guaranteed to win.",
	PurusaVerdict = "First spin of each round: win chance +15%, jackpot chance +0.4%.",
	MirageGoblet = "For 3 spins after a jackpot, the chance of the same symbol appearing consecutively +5%.",
	Prosperfang = "After 3 consecutive wins, units spawned on the next spin gain +10% stats.",
	Resonoscope = "When 3+ rows match the same symbol, next spin's jackpot chance +3%. (Once per wave.)",
	EchoMirror = "On each spin, every unit has a 10% chance to be summoned once more.",
	Wishlamp = "On jackpot, next spin has a 10% chance to trigger a chain jackpot.",
	Fatecore = "After 3 consecutive fails, next spin's win chance +60%.",
	Triggerchest = "At the end of every wave, gain 1 free spin.",
	Revoltail = "Each spin fail increases next spin's win chance by +5%. (Max +25%; resets on win.)",
	Rushtrail = "Each consecutive win increases next spin's win chance by +6%. (Max +30%; resets on fail.)",
	Aetherforge = "All spins' base win chance +5%.",
	Firstflag = "When the first spin of each round fails, next spin's win chance +25%.",
	Harmoncore = "After 3 consecutive spin failures, next spin's win chance +30%.",
	Calmcore = "After 3 consecutive spin failures, the next spin's reward is doubled.",
	Chainshroom = "On 2 consecutive wins, 1 unit from that spin is summoned once more.",
	LuckyCharm = "On spin fail, next spin's win chance +8%. Max 3 stacks; resets on win.",
	StellarBlessing = "On 2 consecutive wins, each unit on the next spin has a 2% chance to appear as a Prism unit.",
	OracleSigil = "Every 6th spin has a jackpot chance of 1%."
}

function M.getCoreName(a1, a2, a3)
	a3 = a3 or "ko"

	if not a1 then
		return a3 == "en" and fn8(fn7(a2) or a2, "Core") or a2
	end

	local v1 = a3 == "en" and (M.coreNameMap[a1] or fn7(a2) or a2) or a2

	if a3 == "en" then
		v1 = fn8(v1, tostring(a1))
	end

	return fn6("core.name." .. tostring(a1), a3, v1)
end

function M.formatCoreDesc(a1, a2)
	if type(a2) ~= "string" or not a2:find("{%w+}") then
		return a2
	end

	local okCores, Cores = pcall(require, "src.game.cores")
	local v1 = okCores and type(Cores) == "table" and Cores.descValues and Cores.descValues(a1) or nil

	if not v1 then
		return a2
	end

	return (a2:gsub("{(%w+)}", function(a3)
		local v5 = v1[a3]

		if v5 ~= nil then
			return tostring(v5)
		end
	end))
end

function M.getCoreDesc(a1, a2, a3)
	a3 = a3 or "ko"

	if not a1 then
		return a3 == "en" and fn8(a2, "") or a2
	end

	local v1 = a3 == "en" and (M.coreDescMap[a1] or a2) or a2

	if a3 == "en" then
		v1 = fn8(v1, "")
	end

	return M.formatCoreDesc(a1, fn6("core.desc." .. tostring(a1), a3, v1))
end

function M.getCoreTrigger(a1, a2, a3)
	a3 = a3 or "ko"

	if not a1 then
		return a3 == "en" and fn8(a2, "") or a2
	end

	local v1 = a3 == "en" and fn8(a2, "") or a2

	return fn6("core.trigger." .. tostring(a1), a3, v1)
end

M.itemNameMap = {
	["24"] = "Guardian Totem",
	["64"] = "Spiked Buckler",
	["23"] = "Overflowing Chalice",
	["61"] = "Rusty Blade",
	["65"] = "Broken Piper Mask",
	["45"] = "Peddler’s Pack",
	["66"] = "Wasteland Camel",
	["03"] = "First Aid",
	["20"] = "Command Banner",
	["02"] = "Sturdy Shield",
	["11"] = "Healing Spring",
	["01"] = "Sturdy Fist",
	["18"] = "Tense String",
	["48"] = "Burning Heart",
	["17"] = "Ricochet Stone",
	["04"] = "Broken Shield",
	["16"] = "Solitary Oath",
	["40"] = "Magic Circle",
	["15"] = "Scatter Scope",
	["05"] = "Hunter’s Lens",
	["14"] = "Oath Helm",
	["38"] = "Volley Manual",
	["06"] = "Frontline Armor",
	["37"] = "Shield Manual",
	["09"] = "Vanguard Drum",
	["36"] = "Duelist Manual",
	["68"] = "Mud Armor",
	["35"] = "Cavalry Manual",
	["34"] = "Mage Manual",
	["33"] = "Spearman Manual",
	["57"] = "Crossfire Flare",
	["84"] = "Rift Star",
	["83"] = "Dark Hood",
	["82"] = "Gale Sword",
	["79"] = "Magnet Boots",
	["78"] = "Blast Shield",
	["32"] = "Archer Manual",
	["76"] = "Demon Pact",
	["31"] = "Warrior Manual",
	["75"] = "Brimstone Gust",
	["72"] = "Drowned Scepter",
	["29"] = "Wooden Watchtower",
	["70"] = "Ancient Boomerang",
	["28"] = "Reaper’s Hourglass",
	["10"] = "Ankle Trap",
	["27"] = "Tunnel",
	["67"] = "Hardening Powder",
	["08"] = "Cursed Mushroom",
	["25"] = "Guardian Blades",
	["07"] = "Dust Cloak"
}
M.itemEffectFnMap = {
	["01"] = function(a1)
		a1 = math.max(1, math.min(tonumber(a1 or 1) or 1, 3))

		local v1 = ({
			6,
			9,
			12
		})[a1] or 12

		return string.format("All allies basic attack damage +%d%%. (Lv.%d)", v1, a1)
	end,
	["02"] = function(a1)
		a1 = math.max(1, math.min(tonumber(a1 or 1) or 1, 3))

		local v1 = ({
			8,
			12,
			16
		})[a1] or 16

		return string.format("At battle start, all allies gain a shield equal to %d%% of max {hp.png}. Lasts 5 seconds after the first hit. (Lv.%d)", v1, a1)
	end,
	["03"] = function(a1)
		a1 = math.max(1, math.min(tonumber(a1 or 1) or 1, 3))

		local v1 = ({
			20,
			28,
			36
		})[a1] or 36

		return string.format("Once per battle, instantly heals the first ally to fall to 30%% {hp.png} or less for %d%% of max {hp.png}. (Lv.%d)", v1, a1)
	end,
	["04"] = function(a1)
		a1 = math.max(1, math.min(tonumber(a1 or 1) or 1, 3))

		local v1 = ({
			6,
			9,
			12
		})[a1] or 12

		return string.format("When an ally's shield breaks, one other ally with the lowest {hp.png} percentage gains a shield of %d%% of max {hp.png}. (Lv.%d)", v1, a1)
	end,
	["05"] = function(a1)
		a1 = math.max(1, math.min(tonumber(a1 or 1) or 1, 3))

		local v1 = ({
			20,
			35,
			50
		})[a1] or 50

		return string.format("If a ranged basic attack's target dies while the projectile is in flight, it tracks another enemy and deals %d%% bonus damage. (Lv.%d)", v1, a1)
	end,
	["06"] = function(a1)
		a1 = math.max(1, math.min(tonumber(a1 or 1) or 1, 3))

		local v1 = ({
			10,
			15,
			20
		})[a1] or 20

		return string.format("The ally placed furthest forward takes %d%% less damage. (Lv.%d)", v1, a1)
	end,
	["07"] = function(a1)
		a1 = math.max(1, math.min(tonumber(a1 or 1) or 1, 4))

		local v1 = ({
			1,
			2,
			3,
			4
		})[a1] or 3

		if v1 == 1 then
			return string.format("Each battle, ranged allies completely block the first enemy ranged basic attack that hits them. (Lv.%d)", a1)
		end

		return string.format("Each battle, ranged allies completely block the first %d enemy ranged basic attacks that hit them. (Lv.%d)", v1, a1)
	end,
	["08"] = function(a1)
		a1 = math.max(1, math.min(tonumber(a1 or 1) or 1, 3))

		local v1 = ({
			5,
			7,
			9
		})[a1] or 9

		return string.format("Once per battle, when there are 6+ enemies, all enemies take %d%% of current {hp.png}. (Lv.%d)", v1, a1)
	end,
	["09"] = function(a1)
		a1 = math.max(1, math.min(tonumber(a1 or 1) or 1, 3))

		return string.format("The drum sounds on the first enemy kill. All allies' next basic attack deals %d%% more damage. (Lv.%d)", ({
			25,
			40,
			55
		})[a1], a1)
	end,
	["10"] = function(a1)
		a1 = math.max(1, math.min(tonumber(a1 or 1) or 1, 3))

		return string.format("The first basic attack to hit each moving enemy roots them for %.1fs. (Lv.%d)", ({
			0.8,
			1.2,
			1.6
		})[a1], a1)
	end,
	["11"] = function(a1)
		a1 = math.max(1, math.min(tonumber(a1 or 1) or 1, 3))

		return string.format("A spring rises in your camp. Allies standing in it recover %.1f%% of max {hp.png} every second. (Lv.%d)", ({
			1.5,
			2.5,
			3.5
		})[a1], a1)
	end,
	["14"] = function(a1)
		a1 = math.max(1, math.min(tonumber(a1 or 1) or 1, 2))

		return string.format("The first ally to fall survives as a statue for %gs, then recovers %d%% of max {hp.png}. (Lv.%d)", ({
			1.5,
			2
		})[a1], ({
			15,
			22
		})[a1], a1)
	end,
	["15"] = function(a1)
		a1 = math.max(1, math.min(tonumber(a1 or 1) or 1, 2))

		return string.format("Ranged allies cycle through enemies. Basic attacks deal %d%% more damage when switching targets. (Lv.%d)", ({
			15,
			25
		})[a1], a1)
	end,
	["16"] = function(a1)
		a1 = math.max(1, math.min(tonumber(a1 or 1) or 1, 2))

		return string.format("If you deploy 3 or fewer allies, each gains a shield equal to %d%% of max {hp.png}. (Lv.%d)", ({
			20,
			30
		})[a1], a1)
	end,
	["17"] = function(a1)
		a1 = math.max(1, math.min(tonumber(a1 or 1) or 1, 3))

		return string.format("On a kill, a ricochet stone flies at another enemy, dealing %d%% of the excess damage. (Lv.%d)", ({
			50,
			80,
			100
		})[a1], a1)
	end,
	["18"] = function(a1)
		a1 = math.max(1, math.min(tonumber(a1 or 1) or 1, 2))

		return string.format("Ranged allies deal %d%% more basic attack damage, but {aspd.png} -25%%. (Lv.%d)", ({
			45,
			65
		})[a1], a1)
	end,
	["20"] = function(a1)
		a1 = math.max(1, math.min(tonumber(a1 or 1) or 1, 2))

		return string.format("Every 6 seconds, all allies focus their attacks on the foremost enemy for %d seconds. (Lv.%d)", ({
			2,
			3
		})[a1], a1)
	end,
	["23"] = function(a1)
		a1 = math.max(1, math.min(tonumber(a1 or 1) or 1, 2))

		return string.format("%d%% of an ally's overflowing healing stays as a shield. It lasts 5 seconds and stacks up to 20%% of max {hp.png}.%s", a1 > 1 and 100 or 75, a1 > 1 and " (Lv." .. a1 .. ")" or "")
	end,
	["24"] = function(a1)
		a1 = math.max(1, math.min(tonumber(a1 or 1) or 1, 2))

		return string.format("A Guardian Totem stands before the base. Enemies touching its line take %d%% of the highest ally {atk.png} as damage every 2 seconds.%s", a1 > 1 and 120 or 80, a1 > 1 and " (Lv." .. a1 .. ")" or "")
	end,
	["27"] = function(a1)
		a1 = math.max(1, math.min(tonumber(a1 or 1) or 1, 2))

		return string.format("At battle start, the rearmost melee ally burrows and pops out behind the rearmost enemy 2 s later. Its first attack after that deals +%d%% damage.%s", a1 > 1 and 120 or 80, a1 > 1 and " (Lv." .. a1 .. ")" or "")
	end,
	["28"] = function(a1)
		a1 = math.max(1, math.min(tonumber(a1 or 1) or 1, 2))

		return string.format("Killing an enemy with a skill refunds %d%% of that skill’s cooldown. Triggers once every 8 seconds per unit.%s", a1 > 1 and 45 or 30, a1 > 1 and " (Lv." .. a1 .. ")" or "")
	end,
	["40"] = function(a1)
		a1 = math.max(1, math.min(tonumber(a1 or 1) or 1, 3))

		return string.format("A magic circle is drawn on your side of the field. Mages standing on it get -%d%% skill cooldown but take +10%% damage. (Lv.%d)", ({
			20,
			30,
			40
		})[a1], a1)
	end,
	["48"] = function(a1)
		a1 = math.max(1, math.min(tonumber(a1 or 1) or 1, 2))

		return string.format("Allies' basic attacks deal %d%% more damage, but their max {hp.png} is -20%%.%s", a1 > 1 and 70 or 50, a1 > 1 and " (Lv." .. a1 .. ")" or "")
	end,
	["83"] = function(a1)
		a1 = math.max(1, math.min(tonumber(a1 or 1) or 1, 2))

		return string.format("When one lane is cleared of enemies, up to %d melee allies there cross to the opposite lane 1 s later. Once per battle.%s", a1 > 1 and 3 or 2, a1 > 1 and " (Lv.2)" or "")
	end,
	["84"] = function(a1)
		a1 = math.max(1, math.min(tonumber(a1 or 1) or 1, 2))

		return string.format("Enemy attacks from the opposite lane deal %d%% less damage to allies, and allies deal %d%% more damage to enemies in the opposite lane.%s", a1 > 1 and 35 or 25, a1 > 1 and 35 or 25, a1 > 1 and " (Lv.2)" or "")
	end,
	["82"] = function(a1)
		a1 = math.max(1, math.min(tonumber(a1 or 1) or 1, 3))

		return string.format("A melee ally with no enemy close enough to strike sends a spatial slash at a distant enemy every 4 s for %d%% of its {atk.png}. It can also hit the opposite lane. (Lv.%d)", ({
			90,
			140,
			190
		})[a1], a1)
	end,
	["79"] = function(a1)
		a1 = math.max(1, math.min(tonumber(a1 or 1) or 1, 4))

		return string.format("Allies knocked back or thrown by enemies travel %d%% less distance. (Lv.%d)", ({
			40,
			60,
			80,
			90
		})[a1], a1)
	end,
	["78"] = function(a1)
		a1 = math.max(1, math.min(tonumber(a1 or 1) or 1, 2))

		local v1 = a1 > 1 and 35 or 25

		return string.format("Enemy self-destructs deal %d%% less damage to allies and %d%% more to other enemies.%s", v1, v1, a1 > 1 and " (Lv.2)" or "")
	end,
	["76"] = function(a1)
		a1 = math.max(1, math.min(tonumber(a1 or 1) or 1, 3))

		return string.format("The 2 allies with an active skill and the highest {atk.png} start with their first skill ready. In return, each pays %d%% of their current {hp.png} when first using it. (Lv.%d)", ({
			15,
			10,
			5
		})[a1], a1)
	end,
	["75"] = function(a1)
		a1 = math.max(1, math.min(tonumber(a1 or 1) or 1, 3))

		return string.format("When an enemy first drops to %d%% {hp.png} or less, a brimstone gust pushes it back 40. Bosses are never pushed. (Lv.%d)", ({
			30,
			40,
			50
		})[a1], a1)
	end,
	["72"] = function(a1)
		a1 = math.max(1, math.min(tonumber(a1 or 1) or 1, 2))

		local v1 = "When an ally in a marsh uses a skill, 2 enemies in that marsh sink into the mud and stop for " .. (a1 > 1 and "1.5" or "1") .. " s. Once every 8 s for the whole squad. Bosses never sink."

		return a1 > 1 and v1 .. " (Lv.2)" or v1
	end,
	["70"] = function(a1)
		a1 = math.max(1, math.min(tonumber(a1 or 1) or 1, 3))

		return string.format("Every 5th basic attack of a ranged ally also throws a boomerang that deals %d%% of the ally's {atk.png} to every enemy on its way to the target and back. (Lv.%d)", ({
			50,
			80,
			110
		})[a1], a1)
	end,
	["68"] = function(a1)
		a1 = math.max(1, math.min(tonumber(a1 or 1) or 1, 4))

		return string.format("Allies standing in a marsh take %d%% less damage. (Lv.%d)", ({
			15,
			20,
			25,
			30
		})[a1], a1)
	end,
	["67"] = function(a1)
		a1 = math.max(1, math.min(tonumber(a1 or 1) or 1, 4))

		return string.format("A marsh an ally steps in hardens for %d s and no longer reduces {spd.png} or {aspd.png}. Once per marsh per battle. (Lv.%d)", ({
			4,
			6,
			8,
			10
		})[a1], a1)
	end,
	["65"] = function(a1)
		a1 = math.max(1, math.min(tonumber(a1 or 1) or 1, 2))

		return string.format("The ally with the highest {atk.png} gains %d%% max {hp.png}. Its first charm, fear or petrification breaks the mask and is removed.%s", a1 > 1 and 30 or 20, a1 > 1 and " (Lv." .. a1 .. ")" or "")
	end,
	["66"] = function(a1)
		a1 = math.max(1, math.min(tonumber(a1 or 1) or 1, 2))

		return string.format("A camel appears on the battlefield. The ally riding it gets {spd.png} +60%% and {atk.png} +%d%%. The camel takes hits first; when it falls, the rider dismounts and fights on.%s", a1 > 1 and 35 or 25, a1 > 1 and " (Lv.2)" or "")
	end,
	["64"] = function(a1)
		a1 = math.max(1, math.min(tonumber(a1 or 1) or 1, 3))

		return string.format("Melee allies' basic attacks deal %d%% more damage, and the enemy hit receives %d%% less healing for 3 s. (Lv.%d)", ({
			8,
			12,
			16
		})[a1], ({
			30,
			50,
			70
		})[a1], a1)
	end,
	["61"] = function(a1)
		a1 = math.max(1, math.min(tonumber(a1 or 1) or 1, 4))

		return string.format("A melee ally's first cut on an enemy opens a wound: it bleeds for %d%% of that ally's {atk.png} every second for 3 s. Once per enemy. (Lv.%d)", ({
			20,
			30,
			40,
			50
		})[a1], a1)
	end,
	["45"] = function(a1)
		a1 = math.max(1, math.min(tonumber(a1 or 1) or 1, 2))

		return string.format("At the start of each battle, %d random items you don't own come out of the pack. They work at Lv.1 for that battle only.%s", a1 > 1 and 3 or 2, a1 > 1 and " (Lv." .. a1 .. ")" or "")
	end,
	["25"] = function(a1)
		return "Two guardian blades float behind the ally with the highest LV and slash nearby enemies."
	end,
	["57"] = function(a1)
		a1 = math.max(1, math.min(tonumber(a1 or 1) or 1, 3))

		return string.format("When a melee ally kills an enemy, the strongest ranged ally immediately attacks. Ranged kills trigger the reverse. Triggers once every %ds. (Lv.%d)", ({
			4,
			3,
			2
		})[a1], a1)
	end,
	["31"] = function(a1)
		a1 = math.max(1, math.min(tonumber(a1 or 1) or 1, 3))

		local v1 = a1 >= 3 and " After first engagement, damage taken -5% for 3s." or ""

		return string.format("Warriors max {hp.png} +%d%%.%s (Lv.%d)", ({
			6,
			12,
			18
		})[a1], v1, a1)
	end,
	["32"] = function(a1)
		a1 = math.max(1, math.min(tonumber(a1 or 1) or 1, 3))

		local v1 = a1 >= 3 and " First 3 basic attacks gain an additional 10% {aspd.png}." or ""

		return string.format("Archers {aspd.png} +%d%%.%s (Lv.%d)", ({
			5,
			10,
			15
		})[a1], v1, a1)
	end,
	["33"] = function(a1)
		a1 = math.max(1, math.min(tonumber(a1 or 1) or 1, 3))

		local v1 = a1 >= 3 and " First attack slows movement by 20% for 1.5s." or ""

		return string.format("Spearmen {atk.png} +%d%%.%s (Lv.%d)", ({
			6,
			12,
			18
		})[a1], v1, a1)
	end,
	["34"] = function(a1)
		a1 = math.max(1, math.min(tonumber(a1 or 1) or 1, 3))

		return string.format("Mages {atk.png} +%d%% and {aspd.png} +%d%%. (Lv.%d)", ({
			5,
			10,
			15
		})[a1], ({
			4,
			8,
			12
		})[a1], a1)
	end,
	["35"] = function(a1)
		a1 = math.max(1, math.min(tonumber(a1 or 1) or 1, 3))

		local v1 = a1 >= 3 and " First attack damage +10%." or ""

		return string.format("Cavalry max {hp.png} and {atk.png} +%d%%.%s (Lv.%d)", ({
			4,
			8,
			12
		})[a1], v1, a1)
	end,
	["36"] = function(a1)
		a1 = math.max(1, math.min(tonumber(a1 or 1) or 1, 3))

		local v1 = a1 >= 3 and " Every 3rd consecutive basic attack against the same target deals an additional 40% {atk.png} damage." or ""

		return string.format("Duelists {atk.png} +%d%%.%s (Lv.%d)", ({
			6,
			12,
			18
		})[a1], v1, a1)
	end,
	["37"] = function(a1)
		a1 = math.max(1, math.min(tonumber(a1 or 1) or 1, 2))

		return string.format("After their first engagement, warriors take %d%% less damage for 6s. (Lv.%d)", ({
			10,
			18
		})[a1], a1)
	end,
	["38"] = function(a1)
		a1 = math.max(1, math.min(tonumber(a1 or 1) or 1, 2))

		return string.format("Every 5th basic attack by each archer deals an additional %d%% {atk.png} damage. (Lv.%d)", ({
			45,
			75
		})[a1], a1)
	end
}

function M.getItemName(a1, a2, a3)
	a3 = a3 or "ko"

	if not a1 then
		return a3 == "en" and fn8(fn7(a2) or a2, "") or a2
	end

	local v1 = tostring(a1)
	local v5 = a3 == "en" and (M.itemNameMap[v1] or fn7(a2) or a2) or a2

	if a3 == "en" then
		v5 = fn8(v5, v1)
	end

	return fn6("item.name." .. v1, a3, v5)
end

function M.getItemEffect(a1, a2, a3, a4)
	a4 = a4 or "ko"

	if a1 then
		local v1 = tostring(a1)
		local v5 = v1:match("^stone_(.+)$")

		if v5 then
			return M.getStoneDesc(v5, a3, a4)
		end

		local v6 = math.max(1, tonumber(a2 or 1) or 1)
		local v7 = fn6("item.effect." .. v1 .. "." .. tostring(v6), a4, nil)

		if v7 then
			return v7
		end

		local v8 = a4 == "en" and M.itemEffectFnMap[v1] or nil

		if v8 then
			return v8(a2 or 1)
		end
	end

	if a4 == "en" then
		return fn8(a3, "")
	end

	return a3
end

M.enemyNameMap = {
	["Space Wizard"] = "Space Wizard",
	["Space Cavalry"] = "Space Cavalry",
	["Space Knight"] = "Space Knight",
	["Space Hunter"] = "Space Hunter",
	["Space Guardian"] = "Space Guardian",
	["Space Assassin"] = "Space Assassin",
	["해골 드래곤 (Skeleton Dragon)"] = "Skeleton Dragon",
	["해골 드래곤"] = "Skeleton Dragon",
	["Skeleton Dragon"] = "Skeleton Dragon",
	["Dark Lord"] = "Dark Lord",
	["Demon Lord"] = "Demon Lord",
	["Hell Enforcer"] = "Hell Enforcer",
	["Hell Witch"] = "Hell Witch",
	["High Demon"] = "High Demon",
	["Clawed Demon"] = "Clawed Demon",
	["Razorscale Elder"] = "Razorscale Elder",
	["Spine Tyrant"] = "Spine Tyrant",
	["Dragonkin Shaman"] = "Dragonkin Shaman",
	["Lizard Warlord"] = "Lizard Warlord",
	["Lizard Shaman"] = "Lizard Shaman",
	["Lizard Brute"] = "Lizard Brute",
	["Lizard Guard"] = "Lizard Guard",
	["Cave Basilisk"] = "Cave Basilisk",
	["Orc Berserker"] = "Orc Berserker",
	["Howl Orc"] = "Howl Orc",
	["Grimwolf Orc"] = "Grimwolf Orc",
	["Warg Orc"] = "Warg Orc",
	["Charge Orc"] = "Charge Orc",
	["Orc Veteran"] = "Orc Veteran",
	["Orc Axe Raider"] = "Orc Axe Raider",
	Wolf = "Wolf",
	GoblinTheif = "Goblin Thief",
	["Goblin Rider"] = "Goblin Rider",
	MiniWolfRider = "Goblin Rider",
	["Orc War Chief"] = "Orc War Chief",
	Orc_War_Chief = "Orc War Chief",
	Orc = "Orc",
	MiniOrc = "Orc",
	GoblinThief = "Goblin Thief",
	MiniGoblinThief = "GoblinThief",
	Goblin = "Goblin",
	MiniGoblin = "Goblin",
	["쌍성 군주 (Twin Star Lords)"] = "Twin Star Lords",
	["쌍성 군주"] = "Twin Star Lords",
	["별의 심판관 (Star Judge)"] = "Star Judge",
	["별의 심판관"] = "Star Judge",
	["우주 제왕 (Cosmic Sovereign)"] = "Cosmic Sovereign",
	["우주 제왕"] = "Cosmic Sovereign",
	["Cosmic Sovereign"] = "Cosmic Sovereign",
	["Star Judge"] = "Star Judge",
	["Twin Star Lords"] = "Twin Star Lords",
	["Star Priestess"] = "Star Priestess",
	["Starlight Paladin"] = "Starlight Paladin",
	["Crystal Guard"] = "Crystal Guard",
	["Crescent Raider"] = "Crescent Raider"
}
M.enemyNameKoMap = {
	["수정 근위병"] = "수정 근위병",
	["초승달 약탈자 (Crescent Raider)"] = "초승달 약탈자",
	["초승달 약탈자"] = "초승달 약탈자",
	["우주 마법사 (Space Wizard)"] = "우주 마법사",
	["우주 마법사"] = "우주 마법사",
	["우주 기병 (Space Cavalry)"] = "우주 기병",
	["우주 기병"] = "우주 기병",
	["우주 기사 (Space Knight)"] = "우주 기사",
	["우주 기사"] = "우주 기사",
	["우주 사냥꾼 (Space Hunter)"] = "우주 사냥꾼",
	["우주 사냥꾼"] = "우주 사냥꾼",
	["우주 수호자 (Space Guardian)"] = "우주 수호자",
	["우주 수호자"] = "우주 수호자",
	["우주 암살자 (Space Assassin)"] = "우주 암살자",
	["우주 암살자"] = "우주 암살자",
	["암흑 군주 (Dark Lord)"] = "암흑 군주",
	["암흑 군주"] = "암흑 군주",
	["마왕 (Demon Lord)"] = "마왕",
	마왕 = "마왕",
	["지옥 집행관 (Hell Enforcer)"] = "지옥 집행관",
	["지옥 집행관"] = "지옥 집행관",
	["지옥 마녀 (Hell Witch)"] = "지옥 마녀",
	["지옥 마녀"] = "지옥 마녀",
	["상급 악마 (High Demon)"] = "상급 악마",
	["상급 악마"] = "상급 악마",
	["발톱 악마 (Clawed Demon)"] = "발톱 악마",
	["발톱 악마"] = "발톱 악마",
	["칼비늘 장로 (Razorscale Elder)"] = "칼비늘 장로",
	["칼비늘 장로"] = "칼비늘 장로",
	["역가시 폭군 (Spine Tyrant)"] = "역가시 폭군",
	["역가시 폭군"] = "역가시 폭군",
	["용혈 주술사 (Dragonkin Shaman)"] = "용혈 주술사",
	["용혈 주술사"] = "용혈 주술사",
	Wolf = "늑대",
	["Venom Maw"] = "맹독아귀",
	["쌍성 군주 (Twin Star Lords)"] = "쌍성 군주",
	["쌍성 군주"] = "쌍성 군주",
	["별의 심판관 (Star Judge)"] = "별의 심판관",
	["별의 심판관"] = "별의 심판관",
	["우주 제왕 (Cosmic Sovereign)"] = "우주 제왕",
	["우주 제왕"] = "우주 제왕",
	["Cosmic Sovereign"] = "우주 제왕",
	["Star Judge"] = "별의 심판관",
	["Twin Star Lords"] = "쌍성 군주",
	["Star Priestess"] = "별의 여사제",
	["Starlight Paladin"] = "별빛 성기사",
	["Crystal Guard"] = "수정 근위병",
	["Crescent Raider"] = "초승달 약탈자",
	["Space Wizard"] = "우주 마법사",
	["Space Cavalry"] = "우주 기병",
	["Space Knight"] = "우주 기사",
	["Space Hunter"] = "우주 사냥꾼",
	["Space Guardian"] = "우주 수호자",
	["Space Assassin"] = "우주 암살자",
	["해골 드래곤 (Skeleton Dragon)"] = "해골 드래곤",
	["해골 드래곤"] = "해골 드래곤",
	["Skeleton Dragon"] = "해골 드래곤",
	["Dark Lord"] = "암흑 군주",
	["Demon Lord"] = "마왕",
	["Hell Enforcer"] = "지옥 집행관",
	["Hell Witch"] = "지옥 마녀",
	["High Demon"] = "상급 악마",
	["Clawed Demon"] = "발톱 악마",
	["Razorscale Elder"] = "칼비늘 장로",
	["Spine Tyrant"] = "역가시 폭군",
	["Dragonkin Shaman"] = "용혈 주술사",
	["Lizard Warlord"] = "리자드 군벌",
	["Lizard Shaman"] = "리자드 주술사",
	["Lizard Brute"] = "거대 리자드",
	["Lizard Guard"] = "리자드 수호병",
	["Cave Basilisk"] = "암굴 바실리스크",
	["Orc Berserker"] = "오크 광전사",
	["Howl Orc"] = "하울 오크",
	["Grimwolf Orc"] = "그림울프 오크",
	["Warg Orc"] = "워그 오크",
	["Charge Orc"] = "돌격 오크",
	["Orc Veteran"] = "정예 오크",
	["Orc Axe Raider"] = "오크 습격자",
	GoblinTheif = "고블린 도적",
	["Goblin Rider"] = "고블린 라이더",
	["Orc War Chief"] = "오크 족장",
	Orc = "오크",
	GoblinThief = "고블린 도적",
	Goblin = "고블린",
	["별의 여사제 (Star Priestess)"] = "별의 여사제",
	["별의 여사제"] = "별의 여사제",
	["별빛 성기사 (Starlight Paladin)"] = "별빛 성기사",
	["별빛 성기사"] = "별빛 성기사",
	["수정 근위병 (Crystal Guard)"] = "수정 근위병"
}

function M.findEnemyName(a1, a2, a3)
	local v1 = M[a3]

	if not v1 then
		return nil
	end

	for i, item in ipairs({
		a1 or "",
		a2 or ""
	}) do
		if type(item) == "string" and item ~= "" then
			local v5 = v1["enemy.name." .. item]

			if v5 then
				return v5
			end

			local enemyNameMap = M.enemyNameMap[item] or fn7(item)
			local v6 = enemyNameMap and v1["enemy.name." .. enemyNameMap]

			if v6 then
				return v6
			end

			for j, item2 in ipairs((M.enemyNameAliasKeys or {})[item] or {}) do
				local v7 = v1["enemy.name." .. item2]

				if v7 then
					return v7
				end
			end
		end
	end

	return nil
end

function M.getEnemyName(a1, a2, a3)
	a3 = a3 or "ko"

	local enemyName = M.findEnemyName(a1, a2, a3)

	if enemyName then
		return enemyName
	end

	if a3 == "en" then
		if a1 then
			local v1 = fn6("enemy.name." .. tostring(a1), a3, nil)

			if v1 then
				return v1
			end

			if M.enemyNameMap[a1] then
				return M.enemyNameMap[a1]
			end

			local v5 = fn8(a1, nil)

			if v5 then
				return v5
			end
		end

		if a2 then
			local v6 = fn6("enemy.name." .. tostring(a2), a3, nil)

			if v6 then
				return v6
			end

			local v7 = M.translateUnitName(a2, a3)
			local v8 = fn8(v7, nil)

			if v8 then
				return v8
			end
		end

		return "Enemy"
	end

	if a1 then
		local v9 = fn6("enemy.name." .. tostring(a1), a3, M.enemyNameKoMap[a1] or a2 or a1)

		if a3 == "ko" and type(v9) == "string" and s1(v9) then
			local v10 = v9:gsub("%s*%([^()]*[A-Za-z][^()]*%)%s*$", "")

			if v10 ~= "" then
				return v10
			end
		end

		return v9
	end

	return a2 or "Enemy"
end

fn5()

M.unitNameAliasKeys = {}

for k, v in pairs(M.unitNameMap) do
	local unitNameAliasKeys = M.unitNameAliasKeys[v] or {}

	unitNameAliasKeys[#unitNameAliasKeys + 1] = M.normalizeUnitName(k)
	M.unitNameAliasKeys[v] = unitNameAliasKeys
end

for k2, v2 in pairs(M.unitNameAliasKeys) do
	table.sort(v2)
end

M.enemyNameAliasKeys = {}

for k3, v3 in pairs(M.ko or {}) do
	local s3 = k3:match("^enemy%.name%.(.+)$")

	if s3 and type(v3) == "string" then
		local enemyNameAliasKeys = M.enemyNameAliasKeys[v3] or {}

		enemyNameAliasKeys[#enemyNameAliasKeys + 1] = s3
		M.enemyNameAliasKeys[v3] = enemyNameAliasKeys
	end
end

for k4, v4 in pairs(M.enemyNameAliasKeys) do
	table.sort(v4)
end

return M
