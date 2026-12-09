if jit then
	jit.off(true, true)
end

local M = {
	getPromotionMultipliers = function(a1)
		return 1, 1, 1, 1, false
	end,
	subclassStats = {
		천사 = {
			aspd = 1.3,
			atk = 66,
			hp = 320,
			distance = 60
		},
		대천사 = {
			aspd = 1.2,
			atk = 92,
			hp = 460,
			distance = 60
		},
		타락천사 = {
			aspd = 1,
			atk = 72,
			hp = 350,
			distance = 60
		},
		도미니온 = {
			aspd = 1.2,
			atk = 124,
			hp = 700,
			distance = 65
		},
		["파멸의 천사"] = {
			aspd = 0.9,
			atk = 108,
			hp = 560,
			distance = 65
		},
		환수기병 = {
			aspd = 1.3,
			atk = 54,
			hp = 280,
			speed = 70,
			distance = 55
		},
		실반 = {
			aspd = 1.2,
			atk = 66,
			hp = 420,
			speed = 65,
			distance = 55
		},
		페이즈 = {
			aspd = 1.4,
			atk = 78,
			hp = 320,
			speed = 75,
			distance = 55
		},
		["숲의 심장"] = {
			aspd = 1.2,
			atk = 94,
			hp = 680,
			speed = 65,
			distance = 60
		},
		크로노워커 = {
			aspd = 1.4,
			atk = 108,
			hp = 440,
			speed = 75,
			distance = 60
		},
		금단술사 = {
			aspd = 1.2,
			atk = 62,
			hp = 160,
			distance = 140
		},
		예지술사 = {
			aspd = 1.2,
			atk = 80,
			hp = 220,
			distance = 150
		},
		리치 = {
			aspd = 1.1,
			atk = 68,
			hp = 200,
			distance = 150
		},
		예언자 = {
			aspd = 1.2,
			atk = 112,
			hp = 320,
			distance = 150
		},
		리치로드 = {
			aspd = 1.1,
			atk = 96,
			hp = 280,
			distance = 150
		},
		슬레이어 = {
			aspd = 1.6,
			atk = 46,
			hp = 240,
			distance = 50
		},
		듀라한 = {
			aspd = 2.2,
			atk = 56,
			hp = 300,
			distance = 50
		},
		백기사 = {
			aspd = 1.4,
			atk = 64,
			hp = 430,
			distance = 50
		},
		팬텀 = {
			aspd = 2.6,
			atk = 72,
			hp = 520,
			distance = 50
		},
		성배기사 = {
			aspd = 1.2,
			atk = 88,
			hp = 780,
			distance = 50
		},
		명궁 = {
			aspd = 1.2,
			atk = 46,
			hp = 130,
			distance = 150
		},
		큐피드 = {
			aspd = 1.4,
			atk = 58,
			hp = 190,
			distance = 150
		},
		은빛사수 = {
			aspd = 0.8,
			atk = 104,
			hp = 160,
			distance = 200
		},
		세라프 = {
			aspd = 1.5,
			atk = 84,
			hp = 280,
			distance = 150
		},
		이클립스 = {
			aspd = 0.8,
			atk = 130,
			hp = 220,
			distance = 250
		},
		랜서 = {
			aspd = 1.4,
			atk = 52,
			hp = 220,
			distance = 60
		},
		천공병 = {
			aspd = 1.4,
			atk = 68,
			hp = 320,
			distance = 65
		},
		창술사 = {
			aspd = 1.1,
			atk = 68,
			hp = 290,
			distance = 80
		},
		발키리 = {
			aspd = 1.5,
			atk = 104,
			hp = 480,
			distance = 70
		},
		랜스마스터 = {
			aspd = 1.1,
			atk = 110,
			hp = 380,
			distance = 90
		},
		셰이드 = {
			aspd = 1.3,
			atk = 54,
			hp = 250,
			distance = 60
		},
		LegendarySpecter = {
			aspd = 0.9,
			atk = 86,
			hp = 430,
			distance = 60
		},
		리퍼 = {
			aspd = 1.1,
			atk = 90,
			hp = 300,
			distance = 60
		},
		CrownRevenant = {
			aspd = 0.8,
			atk = 124,
			hp = 650,
			distance = 60
		},
		소울리퍼 = {
			aspd = 1.1,
			atk = 128,
			hp = 430,
			distance = 60
		},
		사령기병 = {
			aspd = 1.2,
			atk = 46,
			hp = 220,
			distance = 55
		},
		나이트메어 = {
			aspd = 1.1,
			atk = 72,
			hp = 300,
			distance = 55
		},
		월광사제 = {
			aspd = 1.2,
			atk = 50,
			hp = 230,
			distance = 150
		},
		아포칼립스 = {
			aspd = 1.1,
			atk = 104,
			hp = 430,
			distance = 55
		},
		["초승달 여왕"] = {
			aspd = 1.3,
			atk = 70,
			hp = 320,
			distance = 160
		},
		해골술사 = {
			aspd = 1.2,
			atk = 46,
			hp = 125,
			distance = 140
		},
		심연술사 = {
			aspd = 0.9,
			atk = 72,
			hp = 150,
			distance = 140
		},
		흑마법사 = {
			aspd = 1.2,
			atk = 48,
			hp = 175,
			distance = 140
		},
		아크메이지 = {
			aspd = 1,
			atk = 110,
			hp = 220,
			distance = 140
		},
		워록 = {
			aspd = 1.2,
			atk = 72,
			hp = 245,
			distance = 140
		},
		["백골 창병"] = {
			aspd = 1.2,
			atk = 42,
			hp = 175,
			distance = 60
		},
		흑위병 = {
			aspd = 1.1,
			atk = 56,
			hp = 300,
			distance = 75
		},
		망령병 = {
			aspd = 1.4,
			atk = 68,
			hp = 220,
			distance = 60
		},
		처형자 = {
			aspd = 1.2,
			atk = 82,
			hp = 460,
			distance = 80
		},
		SpearRevenant = {
			aspd = 1.5,
			atk = 90,
			hp = 300,
			distance = 65
		},
		해골궁수 = {
			aspd = 1.1,
			atk = 36,
			hp = 95,
			distance = 150
		},
		암흑사수 = {
			aspd = 1.4,
			atk = 44,
			hp = 135,
			distance = 150
		},
		환영사수 = {
			aspd = 0.8,
			atk = 72,
			hp = 115,
			distance = 160
		},
		레이븐 = {
			aspd = 1.7,
			atk = 60,
			hp = 210,
			distance = 150
		},
		미라지 = {
			aspd = 0.8,
			atk = 112,
			hp = 175,
			distance = 160
		},
		수호자 = {
			aspd = 1.3,
			atk = 46,
			hp = 220,
			distance = 60
		},
		RarePaladin = {
			aspd = 1.1,
			atk = 60,
			hp = 340,
			distance = 60
		},
		서리칼날 = {
			aspd = 1.4,
			atk = 54,
			hp = 260,
			distance = 60
		},
		심판관 = {
			aspd = 1.1,
			atk = 84,
			hp = 520,
			distance = 60
		},
		빙결여제 = {
			aspd = 1.4,
			atk = 74,
			hp = 360,
			distance = 60
		},
		["초원 기병"] = {
			aspd = 0.7,
			atk = 48,
			hp = 210,
			distance = 55
		},
		후사르 = {
			aspd = 1.4,
			atk = 34,
			hp = 260,
			distance = 55
		},
		켄타우로스 = {
			aspd = 0.8,
			atk = 68,
			hp = 300,
			distance = 60
		},
		["윙드 후사르"] = {
			aspd = 1.4,
			atk = 44,
			hp = 400,
			distance = 55
		},
		경기병 = {
			aspd = 1.2,
			atk = 32,
			hp = 170,
			distance = 55
		},
		비술사 = {
			aspd = 1.2,
			atk = 36,
			hp = 105,
			distance = 140
		},
		수정술사 = {
			aspd = 1.2,
			atk = 44,
			hp = 140,
			distance = 140
		},
		화령술사 = {
			aspd = 1.1,
			atk = 38,
			hp = 125,
			distance = 140
		},
		운디네 = {
			aspd = 1.25,
			atk = 58,
			hp = 190,
			distance = 140
		},
		샐러맨더 = {
			aspd = 1.1,
			atk = 48,
			hp = 165,
			distance = 140
		},
		창투사 = {
			aspd = 1.3,
			atk = 30,
			hp = 130,
			distance = 60
		},
		스파르타 = {
			aspd = 0.8,
			atk = 64,
			hp = 380,
			distance = 60
		},
		글래디에이터 = {
			aspd = 1.5,
			atk = 58,
			hp = 250,
			distance = 60
		},
		["고대 창병"] = {
			aspd = 1.3,
			atk = 38,
			hp = 210,
			distance = 60
		},
		["투기 창병"] = {
			aspd = 1.4,
			atk = 44,
			hp = 185,
			distance = 60
		},
		척탄병 = {
			aspd = 0.4,
			atk = 28,
			hp = 85,
			distance = 140
		},
		총포수 = {
			aspd = 0.8,
			atk = 26,
			hp = 70,
			distance = 145
		},
		화포수 = {
			aspd = 0.8,
			atk = 38,
			hp = 95,
			distance = 160
		},
		캐노니어 = {
			aspd = 0.8,
			atk = 52,
			hp = 125,
			distance = 160
		},
		폭파대장 = {
			aspd = 0.45,
			atk = 36,
			hp = 115,
			distance = 140
		},
		Trickster = {
			aspd = 0.95,
			atk = 42,
			hp = 125,
			distance = 145
		},
		FerretTamer = {
			aspd = 1,
			atk = 34,
			hp = 155,
			distance = 140
		},
		Illusionist = {
			aspd = 0.95,
			atk = 66,
			hp = 210,
			distance = 150
		},
		Ringmaster = {
			aspd = 1,
			atk = 50,
			hp = 275,
			distance = 140
		},
		투사 = {
			aspd = 1.5,
			atk = 25,
			hp = 140,
			distance = 50
		},
		철퇴병 = {
			aspd = 1.4,
			atk = 16,
			hp = 100,
			distance = 50
		},
		병사 = {
			aspd = 1.6,
			atk = 15,
			hp = 120,
			distance = 50
		},
		엘프병사 = {
			aspd = 1.6,
			atk = 26,
			hp = 160,
			distance = 50
		},
		["사수 병사"] = {
			aspd = 1.8,
			atk = 24,
			hp = 150,
			distance = 50
		},
		드루이드 = {
			aspd = 1.3,
			atk = 34,
			hp = 160,
			distance = 60
		},
		엔트 = {
			aspd = 1.1,
			atk = 48,
			hp = 300,
			distance = 60
		},
		엔트로드 = {
			aspd = 1.1,
			atk = 58,
			hp = 480,
			distance = 60
		},
		빅터 = {
			aspd = 1.2,
			atk = 40,
			hp = 180,
			distance = 60
		},
		프랑켄슈타인 = {
			aspd = 1.2,
			atk = 65,
			hp = 280,
			distance = 60
		},
		엘프기사 = {
			aspd = 1.5,
			atk = 32,
			hp = 320,
			distance = 50
		},
		바그 = {
			aspd = 1.5,
			atk = 40,
			hp = 280,
			distance = 50
		},
		해적 = {
			aspd = 1.7,
			atk = 22,
			hp = 90,
			distance = 50
		},
		정찰병 = {
			aspd = 1.2,
			atk = 14,
			hp = 60,
			distance = 150
		},
		보병 = {
			aspd = 1.2,
			atk = 21,
			hp = 90,
			distance = 55
		},
		["엘프 보병"] = {
			aspd = 1.4,
			atk = 24,
			hp = 165,
			distance = 55
		},
		바이킹 = {
			aspd = 1.2,
			atk = 36,
			hp = 135,
			distance = 55
		},
		["하이 엘프 보병"] = {
			aspd = 1.6,
			atk = 30,
			hp = 290,
			distance = 55
		},
		바바리안 = {
			aspd = 1.2,
			atk = 60,
			hp = 200,
			distance = 55
		},
		석궁수 = {
			aspd = 1.1,
			atk = 16,
			hp = 70,
			distance = 150
		},
		순찰자 = {
			aspd = 1.6,
			atk = 12,
			hp = 60,
			distance = 150
		},
		["엘프 궁수"] = {
			aspd = 1.7,
			atk = 18,
			hp = 90,
			distance = 150
		},
		["하이 엘프"] = {
			aspd = 1.9,
			atk = 26,
			hp = 170,
			distance = 150
		},
		데드아이 = {
			aspd = 0.85,
			atk = 62,
			hp = 150,
			distance = 110
		},
		레인저 = {
			aspd = 0.8,
			atk = 32,
			hp = 85,
			distance = 110
		},
		장궁병 = {
			aspd = 1.2,
			atk = 26,
			hp = 120,
			distance = 150
		},
		명사수 = {
			aspd = 1.5,
			atk = 24,
			hp = 110,
			distance = 150
		},
		창위병 = {
			aspd = 1.35,
			atk = 18,
			hp = 120,
			distance = 55
		},
		약탈자 = {
			aspd = 1.5,
			atk = 20,
			hp = 95,
			distance = 55
		},
		근위병 = {
			aspd = 1.25,
			atk = 26,
			hp = 240,
			distance = 55
		},
		무법자 = {
			aspd = 1.5,
			atk = 34,
			hp = 180,
			distance = 55
		},
		돌격병 = {
			aspd = 1.2,
			atk = 28,
			hp = 150,
			distance = 55
		},
		철기병 = {
			aspd = 1.22,
			atk = 25,
			hp = 125,
			distance = 55
		},
		["엘프 기병"] = {
			aspd = 1.4,
			atk = 30,
			hp = 190,
			distance = 55
		},
		["야만 기병"] = {
			aspd = 1.15,
			atk = 50,
			hp = 150,
			distance = 55
		},
		["하이 엘프 기병"] = {
			aspd = 1.5,
			atk = 38,
			hp = 340,
			distance = 55
		},
		["광폭 기병"] = {
			aspd = 1.2,
			atk = 75,
			hp = 220,
			distance = 55
		},
		중기병 = {
			aspd = 1.1,
			atk = 34,
			hp = 320,
			distance = 55
		},
		["도끼 기병"] = {
			aspd = 1.2,
			atk = 38,
			hp = 110,
			distance = 55
		},
		["무법 기병"] = {
			aspd = 1.2,
			atk = 58,
			hp = 180,
			distance = 55
		},
		주술사 = {
			aspd = 1.2,
			atk = 25,
			hp = 80,
			distance = 140
		},
		마도사 = {
			aspd = 1.2,
			atk = 25,
			hp = 80,
			distance = 140
		},
		엘프법사 = {
			aspd = 1.35,
			atk = 30,
			hp = 100,
			distance = 140
		},
		야생법사 = {
			aspd = 1,
			atk = 42,
			hp = 130,
			distance = 50
		},
		["엘프 현자"] = {
			aspd = 1.6,
			atk = 40,
			hp = 150,
			distance = 140
		},
		원시법사 = {
			aspd = 0.9,
			atk = 75,
			hp = 230,
			distance = 50
		},
		치유술사 = {
			aspd = 1.3,
			atk = 18,
			hp = 90,
			distance = 115
		},
		대주술사 = {
			aspd = 1.2,
			atk = 36,
			hp = 140,
			distance = 140
		},
		대사제 = {
			aspd = 1.3,
			atk = 30,
			hp = 160,
			distance = 115
		},
		황제 = {
			aspd = 1.25,
			atk = 34,
			hp = 180,
			distance = 60
		},
		베테랑 = {
			aspd = 1.2,
			atk = 30,
			hp = 210,
			distance = 60
		},
		검황 = {
			aspd = 1.4,
			atk = 44,
			hp = 260,
			distance = 60
		},
		장군 = {
			aspd = 1.2,
			atk = 40,
			hp = 360,
			distance = 60
		},
		기사 = {
			aspd = 1.3,
			atk = 25,
			hp = 300,
			distance = 50
		},
		성기사 = {
			aspd = 1.5,
			atk = 32,
			hp = 240,
			distance = 50
		},
		염투사 = {
			aspd = 1.7,
			atk = 40,
			hp = 190,
			distance = 50
		},
		템플러 = {
			aspd = 1.4,
			atk = 44,
			hp = 420,
			distance = 50
		},
		플레어 = {
			aspd = 1.7,
			atk = 64,
			hp = 260,
			distance = 50
		},
		["해골 투사"] = {
			aspd = 1.5,
			atk = 38,
			hp = 180,
			distance = 50
		},
		암검사 = {
			aspd = 1.2,
			atk = 76,
			hp = 240,
			distance = 50
		},
		마검사 = {
			aspd = 1.6,
			atk = 50,
			hp = 280,
			distance = 50
		},
		게이즈 = {
			aspd = 1.7,
			atk = 78,
			hp = 340,
			distance = 50
		},
		마그누스 = {
			aspd = 0.6,
			atk = 135,
			hp = 500,
			distance = 55
		},
		해적왕 = {
			aspd = 1.8,
			atk = 36,
			hp = 160,
			distance = 50
		}
	}
}

function M.getSubclassBaseStats(self)
	local id = self and self.id or ""
	local name = self and self.name or ""

	if id == "CrownRevenant" or name == "CrownRevenant" or id == "타이탄" or id == "Titan" or id == "타이탄 (Titan)" or name == "타이탄" or name == "Titan" or name == "타이탄 (Titan)" or self and self.sym == "D" and (id == "레버넌트" or id == "Revenant" or id == "레버넌트 (Revenant)" or name == "레버넌트" or name == "Revenant" or name == "레버넌트 (Revenant)") then
		return M.subclassStats.CrownRevenant
	end

	if id == "LegendarySpecter" or id == "Specter" or id == "스펙터 (Specter)" or name == "LegendarySpecter" or name == "Specter" or name == "스펙터 (Specter)" or self and self.sym == "D" and (id == "스펙터" or name == "스펙터") then
		return M.subclassStats.LegendarySpecter
	end

	local v1 = {
		["백기사 (White Knight)"] = "백기사",
		["White Knight"] = "백기사",
		["듀라한 (Dullahan)"] = "듀라한",
		Dullahan = "듀라한",
		["슬레이어 (Slayer)"] = "슬레이어",
		Slayer = "슬레이어",
		["리치로드 (Lich Lord)"] = "리치로드",
		["Lich Lord"] = "리치로드",
		["예언자 (Oracle)"] = "예언자",
		Oracle = "예언자",
		["리치 (Lich)"] = "리치",
		Lich = "리치",
		["예지술사 (Diviner)"] = "예지술사",
		Diviner = "예지술사",
		["금단술사 (Forbidden Mage)"] = "금단술사",
		["Forbidden Mage"] = "금단술사",
		["크로노워커 (Chrono Walker)"] = "크로노워커",
		["Chrono Walker"] = "크로노워커",
		["팔라딘 (Paladin)"] = "RarePaladin",
		Paladin = "RarePaladin",
		["수호자 (Guardian)"] = "수호자",
		Guardian = "수호자",
		["미라지 (Mirage)"] = "미라지",
		Mirage = "미라지",
		["레이븐 (Raven)"] = "레이븐",
		Raven = "레이븐",
		["환영사수 (Illusion Archer)"] = "환영사수",
		["Illusion Archer"] = "환영사수",
		["암흑사수 (Dark Archer)"] = "암흑사수",
		["Dark Archer"] = "암흑사수",
		["해골궁수 (Skeleton Archer)"] = "해골궁수",
		["Skeleton Archer"] = "해골궁수",
		["처형자 (Executioner)"] = "처형자",
		Executioner = "처형자",
		["망령병 (Wraith Spearman)"] = "망령병",
		["Wraith Spearman"] = "망령병",
		["흑위병 (Black Guard)"] = "흑위병",
		["Black Guard"] = "흑위병",
		["백골 창병 (Bone Spearman)"] = "백골 창병",
		["Bone Spearman"] = "백골 창병",
		["워록 (Warlock)"] = "워록",
		Warlock = "워록",
		["아크메이지 (Archmage)"] = "아크메이지",
		Frostblade = "서리칼날",
		["서리칼날 (Frostblade)"] = "서리칼날",
		Arbiter = "심판관",
		["심판관 (Arbiter)"] = "심판관",
		["Frost Empress"] = "빙결여제",
		["빙결여제 (Frost Empress)"] = "빙결여제",
		["Steppe Cavalry"] = "초원 기병",
		["초원 기병 (Steppe Cavalry)"] = "초원 기병",
		Hussar = "후사르",
		["후사르 (Hussar)"] = "후사르",
		Centaur = "켄타우로스",
		["켄타우로스 (Centaur)"] = "켄타우로스",
		["Winged Hussar"] = "윙드 후사르",
		["윙드 후사르 (Winged Hussar)"] = "윙드 후사르",
		켄타로우스 = "켄타우로스",
		["켄타로우스 (Centaur)"] = "켄타우로스",
		["Light Cavalry"] = "경기병",
		["경기병 (Light Cavalry)"] = "경기병",
		Arcanist = "비술사",
		["비술사 (Arcanist)"] = "비술사",
		["Crystal Mage"] = "수정술사",
		["샐러맨더 (Salamander)"] = "샐러맨더",
		Spartan = "스파르타",
		["Arena Spearman"] = "투기 창병",
		["고대 창병 (Ancient Spearman)"] = "고대 창병",
		["투기 창병 (Arena Spearman)"] = "투기 창병",
		MiniSwordMan02 = "병사",
		MiniSwordMan03 = "기사",
		MiniArcherMan02 = "석궁수",
		MiniArcherMan03 = "장궁병",
		MiniSpearMan02 = "창위병",
		MiniSpearMan03 = "근위병",
		MiniHorseMan03 = "중기병",
		["엘프 궁수"] = "엘프 궁수",
		엘프궁수 = "엘프 궁수",
		["숲의 심장 (Wildheart)"] = "숲의 심장",
		Wildheart = "숲의 심장",
		["페이즈 (Phase)"] = "페이즈",
		Phase = "페이즈",
		["실반 (Sylvan)"] = "실반",
		Sylvan = "실반",
		["환수기병 (Beast Cavalry)"] = "환수기병",
		["Beast Cavalry"] = "환수기병",
		["파멸의 천사 (Angel of Ruin)"] = "파멸의 천사",
		["Angel of Ruin"] = "파멸의 천사",
		["도미니온 (Dominion)"] = "도미니온",
		Dominion = "도미니온",
		["타락천사 (Fallen Angel)"] = "타락천사",
		["Fallen Angel"] = "타락천사",
		["대천사 (Archangel)"] = "대천사",
		Archangel = "대천사",
		["천사 (Angel)"] = "천사",
		Angel = "천사",
		["Ancient Spearman"] = "고대 창병",
		["글래디에이터 (Gladiator)"] = "글래디에이터",
		["스파르타 (Spartan)"] = "스파르타",
		Gladiator = "글래디에이터",
		["레버넌트 (Revenant)"] = "SpearRevenant",
		Revenant = "SpearRevenant",
		Salamander = "샐러맨더",
		["운디네 (Undine)"] = "운디네",
		Undine = "운디네",
		["화령술사 (Flamecaller)"] = "화령술사",
		Flamecaller = "화령술사",
		["수정술사 (Crystal Mage)"] = "수정술사",
		Archmage = "아크메이지",
		["흑마법사 (Dark Mage)"] = "흑마법사",
		["Dark Mage"] = "흑마법사",
		["심연술사 (Abyss Mage)"] = "심연술사",
		["Abyss Mage"] = "심연술사",
		["해골술사 (Bone Mage)"] = "해골술사",
		["Bone Mage"] = "해골술사",
		["초승달 여왕 (Crescent Queen)"] = "초승달 여왕",
		["Crescent Queen"] = "초승달 여왕",
		["아포칼립스 (Apocalypse)"] = "아포칼립스",
		Apocalypse = "아포칼립스",
		["월광사제 (Moon Priestess)"] = "월광사제",
		["Moon Priestess"] = "월광사제",
		["나이트메어 (Nightmare)"] = "나이트메어",
		Nightmare = "나이트메어",
		["사령기병 (Dread Cavalry)"] = "사령기병",
		["Dread Cavalry"] = "사령기병",
		["소울리퍼 (Soul Reaper)"] = "소울리퍼",
		["Soul Reaper"] = "소울리퍼",
		["리퍼 (Reaper)"] = "리퍼",
		Reaper = "리퍼",
		["셰이드 (Shade)"] = "셰이드",
		Shade = "셰이드",
		["랜스마스터 (Lance Master)"] = "랜스마스터",
		["Lance Master"] = "랜스마스터",
		["발키리 (Valkyrie)"] = "발키리",
		Valkyrie = "발키리",
		["창술사 (Spear Adept)"] = "창술사",
		["Spear Adept"] = "창술사",
		["천공병 (Sky Spearman)"] = "천공병",
		["Sky Spearman"] = "천공병",
		["랜서 (Lancer)"] = "랜서",
		Lancer = "랜서",
		["이클립스 (Eclipse)"] = "이클립스",
		Eclipse = "이클립스",
		["세라프 (Seraph)"] = "세라프",
		Seraph = "세라프",
		["은빛사수 (Silver Sniper)"] = "은빛사수",
		["Silver Sniper"] = "은빛사수",
		["큐피드 (Cupid)"] = "큐피드",
		Cupid = "큐피드",
		["명궁 (Sharpshooter)"] = "명궁",
		Sharpshooter = "명궁",
		["성배기사 (Grail Knight)"] = "성배기사",
		["Grail Knight"] = "성배기사",
		["팬텀 (Phantom)"] = "팬텀",
		Phantom = "팬텀"
	}
	local v2 = v1[id] or id

	name = v1[name] or name

	for k, v in pairs(M.subclassStats) do
		if v2 == k or name == k then
			return v
		end
	end

	return nil
end

return M
