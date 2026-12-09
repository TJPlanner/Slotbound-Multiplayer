if jit then
	jit.off(true, true)
end

local Constants = require("src.data.constants")
local Randomoption = require("src.data.randomoption")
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
	"C",
	"U",
	"R",
	"L"
}
local s3 = {
	R = 3,
	C = 1,
	L = 4,
	U = 2
}
local s4 = {
	{
		R = 2,
		C = 80,
		L = 0,
		U = 18
	},
	{
		R = 4.5,
		C = 74,
		L = 0.5,
		U = 21
	},
	{
		R = 7,
		C = 68,
		L = 1,
		U = 24
	},
	{
		R = 10,
		C = 60,
		L = 2,
		U = 28
	},
	{
		R = 14,
		C = 52,
		L = 3,
		U = 31
	},
	{
		R = 19,
		C = 44,
		L = 4,
		U = 33
	},
	{
		R = 24,
		C = 36,
		L = 6,
		U = 34
	},
	{
		R = 28,
		C = 30,
		L = 7,
		U = 35
	}
}
local s5 = {
	["06"] = true,
	["05"] = true,
	["04"] = true,
	["03"] = true,
	["02"] = true,
	["01"] = true,
	["48"] = true,
	["47"] = true,
	["45"] = true,
	["44"] = true,
	["43"] = true,
	["46"] = true,
	["42"] = true,
	["41"] = true,
	["40"] = true,
	["39"] = true,
	["38"] = true,
	["37"] = true,
	["36"] = true,
	["35"] = true,
	["34"] = true,
	["33"] = true,
	["32"] = true,
	["31"] = true,
	["30"] = true,
	["29"] = true,
	["28"] = true,
	["27"] = true,
	["26"] = true,
	["25"] = true,
	["24"] = true,
	["23"] = true,
	["22"] = true,
	["21"] = true,
	["20"] = true,
	["19"] = true,
	["18"] = true,
	["17"] = true,
	["16"] = true,
	["15"] = true,
	["14"] = true,
	["13"] = true,
	["12"] = true,
	["11"] = true,
	["10"] = true,
	["09"] = true,
	["08"] = true,
	["07"] = true
}
local s6 = {
	color = {
		0.5411764705882353,
		0.23921568627450981,
		0.6588235294117647,
		1
	},
	ko = {
		"무료"
	},
	en = {
		"free"
	},
	ja = {
		"無料"
	},
	zh = {
		"免费"
	},
	["zh-Hant"] = {
		"免費"
	},
	fr = {
		"gratuitement",
		"gratuit"
	},
	it = {
		"gratuitamente",
		"gratuito"
	},
	de = {
		"kostenlos"
	},
	es = {
		"gratis"
	},
	ru = {
		"бесплатно"
	},
	pl = {
		"darmo",
		"darmowy"
	},
	pt = {
		"de graça",
		"gratuito"
	},
	tr = {
		"ücretsiz"
	}
}
local s7 = {
	{
		triggerText = "웨이브당 1회",
		spawnChance = 0.06,
		desc = "매 웨이브 첫 스핀 당첨 실패 시 그 스핀을 무료로 한 번 다시 굴립니다.",
		iconH = 32,
		iconW = 32,
		icon = "src/sprites/icons/relics icon/core icons/01 Twisted Bell.png",
		rarity = "C",
		name = "뒤틀린 방울 (Twisted Bell)",
		key = "TwistedBell",
		id = "01",
		duration = 0,
		descHighlights = s6
	},
	{
		triggerText = "스핀 첫 당첨",
		spawnChance = 0.06,
		desc = "매 스핀 첫 당첨 시, 당첨선의 심볼이 사라지고 새 심볼이 위에서 떨어집니다.",
		iconH = 32,
		iconW = 32,
		icon = "src/sprites/icons/relics icon/core icons/02 Double Ledger.png",
		rarity = "C",
		name = "이중 장부 (Double Ledger)",
		key = "DoubleLedger",
		id = "02",
		duration = 0
	},
	{
		triggerText = "첫 스핀 당첨 실패",
		spawnChance = 0.055,
		desc = "매 웨이브 첫 스핀에서 당첨에 실패하면 마지막 릴이 첫 번째 릴의 심볼 배열을 복사합니다.",
		iconH = 32,
		iconW = 32,
		icon = "src/sprites/icons/relics icon/core icons/03 Twin Cherries.png",
		rarity = "U",
		name = "쌍둥이 체리 (Twin Cherries)",
		key = "TwinCherries",
		id = "03",
		duration = 0
	},
	{
		triggerText = "웨이브당 1회",
		spawnChance = 0.05,
		desc = "현재 슬롯의 심볼 하나를 선택하면 다음 스핀에 해당 심볼이 등장하지 않습니다.",
		iconH = 32,
		iconW = 32,
		icon = "src/sprites/icons/relics icon/core icons/04 Ban Stamp.png",
		rarity = "C",
		name = "금지 도장 (Ban Stamp)",
		key = "BanStamp",
		id = "04",
		duration = 0
	},
	{
		triggerText = "남은 스핀",
		spawnChance = 0.05,
		desc = "전투 시작 시 남은 스핀마다 {gold.png} 20을 자루에 넣습니다. 지면 이번에 넣은 골드는 사라집니다. {gold.png} 300이 찰 때마다 300을 획득합니다.",
		iconH = 32,
		iconW = 32,
		icon = "src/sprites/icons/relics icon/core icons/05 Coin Sack.png",
		rarity = "C",
		name = "동전 자루 (Coin Sack)",
		key = "CoinSack",
		id = "05",
		duration = 0
	},
	{
		triggerText = "웨이브당 1회",
		spawnChance = 0.05,
		desc = "당첨 실패 시, 가로줄에 같은 심볼 2개가 있으면 둘을 고정하고 남은 릴을 직접 멈춥니다.",
		iconH = 32,
		iconW = 32,
		icon = "src/sprites/icons/relics icon/core icons/06 Lucky Nail.png",
		rarity = "C",
		name = "행운의 못 (Lucky Nail)",
		key = "LuckyNail",
		id = "06",
		duration = 0
	},
	{
		triggerText = "수동 활성화",
		spawnChance = 0.05,
		desc = "스핀에 {gold.png} 200을 추가로 지불하고 당첨 시 해당 유닛을 2배로 소환합니다.",
		iconH = 32,
		iconW = 32,
		icon = "src/sprites/icons/relics icon/core icons/07 X2.png",
		rarity = "C",
		name = "X2 (X2)",
		key = "X2",
		id = "07",
		duration = 0
	},
	{
		triggerText = "웨이브당 1회",
		spawnChance = 0.05,
		desc = "당첨에 실패했지만 같은 심볼이 4개 이상 나오면 {essence.png} +1을 얻습니다.",
		iconH = 32,
		iconW = 32,
		icon = "src/sprites/icons/relics icon/core icons/08 Echo Mirror.png",
		rarity = "C",
		name = "다중의 거울 (Echo Mirror)",
		key = "MultiEchoMirror",
		id = "08",
		duration = 0
	},
	{
		triggerText = "웨이브 3번째 스핀",
		spawnChance = 0.05,
		desc = "매 웨이브 3번째 스핀 실패 시, {middle.png}을 최대 2회 다시 굴립니다.",
		iconH = 32,
		iconW = 32,
		icon = "src/sprites/icons/relics icon/core icons/09 Greedy Tail.png",
		rarity = "C",
		name = "욕심쟁이 꼬리 (Greedy Tail)",
		key = "GreedyTail",
		id = "09",
		duration = 0
	},
	{
		triggerText = "웨이브당 1회",
		unlock = "MercContract",
		consumable = true,
		desc = "{gold.png} 200 으로 일반 유닛 3명 중 1명을 선택합니다. {uses}회 사용 가능.",
		iconH = 32,
		iconW = 32,
		manualUse = true,
		icon = "src/sprites/icons/relics icon/core icons/10 Merc Contract.png",
		rarity = "C",
		spawnChance = 0.05,
		name = "용병 계약서 (Merc Contract)",
		key = "MercContract",
		id = "10",
		duration = 0
	},
	{
		triggerText = "웨이브당 1회",
		spawnChance = 0.05,
		desc = "매 웨이브 첫 흡수 후 다음 스핀 비용이 50% 감소합니다.",
		iconH = 32,
		iconW = 32,
		icon = "src/sprites/icons/relics icon/core icons/11 Nutrient Leaf.png",
		rarity = "C",
		name = "양분의 잎 (Nutrient Leaf)",
		key = "NutrientLeaf",
		id = "11",
		duration = 0
	},
	{
		triggerText = "상시",
		spawnChance = 0.05,
		desc = "선택한 심볼의 등장 확률이 5% 증가하며, 언제든 변경할 수 있습니다.",
		iconH = 32,
		iconW = 32,
		icon = "src/sprites/icons/relics icon/core icons/12 Old Crown.png",
		rarity = "C",
		name = "낡은 왕관 (Old Crown)",
		key = "OldCrown",
		id = "12",
		duration = 0
	},
	{
		triggerText = "당첨 실패 시",
		spawnChance = 0.05,
		desc = "당첨에 실패하면 무작위 릴 1개의 넛지 예정 심볼을 보여줍니다.",
		iconH = 32,
		iconW = 32,
		machine = "nudge",
		icon = "src/sprites/icons/relics icon/core icons/33 Resonoscope.png",
		rarity = "C",
		name = "동조의 망원경 (Resonoscope)",
		key = "ResonoscopeChain",
		id = "33",
		duration = 0
	},
	{
		triggerText = "웨이브당 1회",
		spawnChance = 0.05,
		desc = "넛지로 당첨을 만들지 못하면 다음 스핀 이후 1회 돌려받습니다.",
		iconH = 32,
		iconW = 32,
		machine = "nudge",
		icon = "src/sprites/icons/relics icon/core icons/34 Spare Battery.png",
		rarity = "C",
		name = "예비 전지 (Spare Battery)",
		key = "SpareBattery",
		id = "34",
		duration = 0
	},
	{
		triggerText = "상시",
		spawnChance = 0.04,
		desc = "슬롯 칸마다 1.5% 확률로 {joker_tooltip.png} 이 등장합니다.",
		iconH = 32,
		iconW = 32,
		icon = "src/sprites/icons/relics icon/core icons/13 Joker Seed.png",
		rarity = "U",
		name = "조커의 씨앗 (Joker Seed)",
		key = "JokerSeed",
		id = "13",
		duration = 0
	},
	{
		triggerText = "6번째 스핀마다",
		spawnChance = 0.04,
		desc = "스핀 6번째마다 {joker_tooltip.png} 1개가 반드시 등장합니다.",
		iconH = 32,
		iconW = 32,
		icon = "src/sprites/icons/relics icon/core icons/14 Torn Note.png",
		rarity = "U",
		name = "찢어진 쪽지 (Torn Note)",
		key = "TornNote",
		id = "14",
		duration = 0
	},
	{
		triggerText = "웨이브 첫 흡수",
		spawnChance = 0.04,
		desc = "매 웨이브 첫 흡수 후, 다음 스핀에 흡수로 사라진 유닛의 계열 심볼 3개가 등장합니다.",
		iconH = 32,
		iconW = 32,
		icon = "src/sprites/icons/relics icon/core icons/15 Bloodline Seal.png",
		rarity = "U",
		name = "혈통의 인장 (Bloodline Seal)",
		key = "BloodlineSeal",
		id = "15",
		duration = 0
	},
	{
		triggerText = "당첨 실패 시",
		spawnChance = 0.04,
		desc = "당첨에 실패하면 다음 스핀 비용이 {gold.png} 25 감소합니다.",
		iconH = 32,
		iconW = 32,
		icon = "src/sprites/icons/relics icon/core icons/16 Rewind Clock.png",
		rarity = "U",
		name = "되감는 시계 (Rewind Clock)",
		key = "RewindClock",
		id = "16",
		duration = 0
	},
	{
		triggerText = "웨이브당 1회",
		spawnChance = 0.04,
		desc = "당첨에 실패했지만 한 릴의 위아래 심볼이 같으면 가운데 심볼도 같은 심볼로 바뀝니다.",
		iconH = 32,
		iconW = 32,
		icon = "src/sprites/icons/relics icon/core icons/17 Copycap.png",
		rarity = "U",
		name = "복제 버섯 (Copycap)",
		key = "Copycap",
		id = "17",
		duration = 0
	},
	{
		triggerText = "직전 심볼 재당첨",
		spawnChance = 0.04,
		desc = "직전 당첨과 같은 심볼로 다시 당첨되면 해당 유닛을 1명 추가로 소환합니다.",
		iconH = 32,
		iconW = 32,
		icon = "src/sprites/icons/relics icon/core icons/18 Echo Lantern.png",
		rarity = "U",
		name = "메아리 등불 (Echo Lantern)",
		key = "EchoLantern",
		id = "18",
		duration = 0
	},
	{
		triggerText = "웨이브당 1회",
		spawnChance = 0.04,
		desc = "매 웨이브 첫 당첨 시, 당첨선에 포함되지 않은 심볼을 한 번 다시 굴립니다. 조커와 황금 심볼은 유지됩니다.",
		iconH = 32,
		iconW = 32,
		icon = "src/sprites/icons/relics icon/core icons/27 Witch’s Torch.png",
		rarity = "U",
		name = "마녀의 횃불 (Witch’s Torch)",
		key = "WitchTorch",
		id = "27",
		duration = 0
	},
	{
		triggerText = "상시",
		spawnChance = 0.04,
		desc = "당첨 시 {gold.png} 100씩, 최대 300을 적립합니다. 전투 시작 시 적립금을 획득하지만, 당첨에 실패하면 적립금을 모두 잃습니다.",
		iconH = 32,
		iconW = 32,
		icon = "src/sprites/icons/relics icon/core icons/28 Chalice of Greed.png",
		rarity = "U",
		name = "탐욕의 성배 (Chalice of Greed)",
		key = "ChaliceGreed",
		id = "28",
		duration = 0
	},
	{
		triggerText = "웨이브당 1명",
		spawnChance = 0.04,
		desc = "{joker_tooltip.png}로 당첨되면 유닛 1명의 희귀도를 2회 추첨하여 더 높은 결과를 적용합니다.",
		iconH = 32,
		iconW = 32,
		icon = "src/sprites/icons/relics icon/core icons/29 Joker’s Grin.png",
		rarity = "U",
		name = "조커의 미소 (Joker’s Grin)",
		key = "JokerGrin",
		id = "29",
		duration = 0,
		unlock = function()
			return M.joker_grin.canOffer()
		end
	},
	{
		triggerText = "웨이브당 1회",
		spawnChance = 0.03,
		desc = "매 웨이브 무작위 칸 1개에 클로버가 나타납니다. 클로버가 있는 칸을 포함해 당첨되면 해당 유닛을 2명 추가로 소환합니다.",
		iconH = 36,
		iconW = 36,
		icon = "src/sprites/icons/relics icon/core icons/30 Four-Leaf Clover.png",
		rarity = "R",
		name = "네잎클로버 (Four-Leaf Clover)",
		key = "FourLeafClover",
		id = "30",
		duration = 0,
		descHighlights = {
			color = {
				0.21176470588235294,
				0.4980392156862745,
				0.38823529411764707,
				1
			},
			ko = {
				"클로버"
			},
			en = {
				"clover"
			},
			ja = {
				"クローバー"
			},
			zh = {
				"四叶草"
			},
			["zh-Hant"] = {
				"四葉草"
			},
			fr = {
				"trèfle"
			},
			it = {
				"quadrifoglio"
			},
			de = {
				"Kleeblatt"
			},
			es = {
				"trébol"
			},
			ru = {
				"клевер"
			},
			pl = {
				"koniczyna"
			},
			pt = {
				"trevo"
			},
			tr = {
				"yonca"
			}
		}
	},
	{
		triggerText = "웨이브당 1회",
		spawnChance = 0.03,
		desc = "매 웨이브 첫 당첨 시 다음 스핀이 무료입니다.",
		iconH = 32,
		iconW = 32,
		icon = "src/sprites/icons/relics icon/core icons/31 Gold Tooth.png",
		rarity = "U",
		name = "금니 (Gold Tooth)",
		key = "GoldTooth",
		id = "31",
		duration = 0,
		descHighlights = s6
	},
	{
		triggerText = "상시",
		spawnChance = 0.005,
		desc = "장착한 코어 1개를 지정합니다. 그 코어를 웨이브당 1회 더 사용할 수 있습니다. 지정은 전투가 끝난 뒤 바꿀 수 있습니다.",
		iconH = 32,
		iconW = 32,
		duration = 0,
		icon = "src/sprites/icons/relics icon/core icons/32 Echo Shell.png",
		rarity = "L",
		name = "메아리 껍데기 (Echo Shell)",
		key = "EchoShell",
		id = "32",
		targetSelect = true,
		unlock = function()
			return M.echo_shell.canOffer()
		end
	},
	{
		triggerText = "웨이브 첫 스핀",
		spawnChance = 0.03,
		desc = "매 웨이브 첫 스핀에 {joker_tooltip.png} 1개가 반드시 등장합니다.",
		iconH = 32,
		iconW = 32,
		icon = "src/sprites/icons/relics icon/core icons/19 Black Note.png",
		rarity = "R",
		name = "검은 쪽지 (Black Note)",
		key = "BlackNote",
		id = "19",
		duration = 0
	},
	{
		triggerText = "웨이브당 1회",
		spawnChance = 0.03,
		desc = "당첨된 심볼이 슬롯에 4개 이상 있으면 해당 유닛을 1명 추가로 소환합니다.",
		iconH = 32,
		iconW = 32,
		icon = "src/sprites/icons/relics icon/core icons/20 Resonant Anvil.png",
		rarity = "R",
		name = "공명의 모루 (Resonant Anvil)",
		key = "ResonantAnvil",
		id = "20",
		duration = 0
	},
	{
		triggerText = "웨이브당 1회",
		spawnChance = 0.03,
		desc = "당첨 실패 후 심볼 하나를 중앙 심볼과 교환할 수 있습니다.",
		iconH = 32,
		iconW = 32,
		icon = "src/sprites/icons/relics icon/core icons/21 Crooked Fang.png",
		rarity = "R",
		name = "맞물린 송곳니 (Crooked Fang)",
		key = "CrookedFang",
		id = "21",
		duration = 0
	},
	{
		triggerText = "웨이브당 1회",
		spawnChance = 0.03,
		desc = "당첨에 실패하면, 한 칸만 움직여도 당첨되는 릴 하나를 자동으로 이동시킵니다.",
		iconH = 32,
		iconW = 32,
		icon = "src/sprites/icons/relics icon/core icons/24 Magic Lamp.png",
		rarity = "R",
		name = "요술 램프 (Magic Lamp)",
		key = "MagicLamp",
		id = "24",
		duration = 0
	},
	{
		triggerText = "웨이브당 1회",
		manualUse = true,
		spawnChance = 0.03,
		desc = "슬롯의 2x2 구역 1개를 시계 방향으로 90도 회전시킵니다.",
		iconH = 32,
		iconW = 32,
		icon = "src/sprites/icons/relics icon/core icons/25 Trickster’s Cube.png",
		rarity = "R",
		name = "장난꾸러기 큐브 (Trickster’s Cube)",
		key = "TricksterCube",
		id = "25",
		duration = 0
	},
	{
		triggerText = "웨이브당 1회",
		manualUse = true,
		spawnChance = 0.03,
		desc = "스핀 시 릴 3개를 각각 직접 멈출 수 있습니다.",
		iconH = 32,
		iconW = 32,
		icon = "src/sprites/icons/relics icon/core icons/26 Hammer of Fate.png",
		rarity = "R",
		name = "운명의 망치 (Hammer of Fate)",
		key = "HammerOfFate",
		id = "26",
		duration = 0
	},
	{
		triggerText = "웨이브당 1회",
		spawnChance = 0.03,
		desc = "넛지 후 같은 릴을 추가로 한 번 더 넛지할 수 있습니다.",
		iconH = 32,
		iconW = 32,
		machine = "nudge",
		icon = "src/sprites/icons/relics icon/core icons/35 Rebound Axis.png",
		rarity = "R",
		name = "반동축 (Rebound Axis)",
		key = "ReboundAxis",
		id = "35",
		duration = 0
	},
	{
		triggerText = "넛지 시 방향 선택",
		spawnChance = 0.03,
		desc = "넛지할 때 릴을 아래뿐 아니라 위로도 밀 수 있게 됩니다.",
		iconH = 32,
		iconW = 32,
		machine = "nudge",
		icon = "src/sprites/icons/relics icon/core icons/36 Reverse Axis.png",
		rarity = "U",
		name = "역회전 축 (Reverse Axis)",
		key = "ReverseAxis",
		id = "36",
		duration = 0
	},
	{
		triggerText = "웨이브당 1회",
		manualUse = true,
		spawnChance = 0.03,
		desc = "넛지 시 밀려나는 심볼이 같은 줄의 반대편으로 이동합니다. 새 심볼은 등장하지 않습니다.",
		iconH = 32,
		iconW = 32,
		machine = "nudge",
		icon = "src/sprites/icons/relics icon/core icons/37 Cycle Bell.png",
		rarity = "U",
		name = "순환의 종 (Cycle Bell)",
		key = "CycleBell",
		id = "37",
		duration = 0
	},
	{
		triggerText = "상시",
		spawnChance = 0.06,
		desc = "넛지로 밀어낸 기본 심볼 1개당 {gold.png} 50을 얻습니다. 웨이브당 최대 {gold.png} 100.",
		iconH = 32,
		iconW = 32,
		machine = "nudge",
		icon = "src/sprites/icons/relics icon/core icons/38 Greedy Pearl.png",
		rarity = "C",
		name = "탐욕의 진주 (Greedy Pearl)",
		key = "GreedyPearl",
		id = "38",
		duration = 0
	},
	{
		triggerText = "상시",
		spawnChance = 0.03,
		desc = "매 스핀마다 무작위 릴 1개의 넛지 예정 심볼이 {joker_tooltip.png}로 바뀝니다.",
		iconH = 32,
		iconW = 32,
		machine = "nudge",
		icon = "src/sprites/icons/relics icon/core icons/39 Jester's Candle.png",
		rarity = "R",
		name = "광대의 촛불 (Jester's Candle)",
		key = "JesterCandle",
		id = "39",
		duration = 0
	},
	{
		triggerText = "웨이브당 1회",
		spawnChance = 0.02,
		desc = "넛지로 새 당첨을 만들면 넛지 횟수가 줄지 않습니다.",
		iconH = 32,
		iconW = 32,
		machine = "nudge",
		icon = "src/sprites/icons/relics icon/core icons/40 Golden Crest.png",
		rarity = "L",
		name = "황금 문장 (Golden Crest)",
		key = "GoldenCrest",
		id = "40",
		duration = 0
	},
	{
		triggerText = "웨이브당 1회",
		manualUse = true,
		spawnChance = 0.06,
		desc = "폭파할 때 심볼 종류 대신 가로줄 1개를 선택하여 폭파할 수 있습니다.",
		iconH = 32,
		iconW = 32,
		machine = "blast",
		icon = "src/sprites/icons/relics icon/core icons/41 Hot Chili.png",
		rarity = "C",
		name = "화끈한 고추 (Hot Chili)",
		key = "HotChili",
		id = "41",
		duration = 0
	},
	{
		triggerText = "상시",
		spawnChance = 0.06,
		desc = "폭파 준비 시 무작위 릴 2개에 처음 들어올 심볼을 미리 보여줍니다.",
		iconH = 32,
		iconW = 32,
		machine = "blast",
		icon = "src/sprites/icons/relics icon/core icons/42 Oracle Hand Mirror.png",
		rarity = "C",
		name = "예지의 손거울 (Oracle Hand Mirror)",
		key = "OracleHandMirror",
		id = "42",
		duration = 0
	},
	{
		triggerText = "웨이브당 1회",
		spawnChance = 0.04,
		desc = "같은 심볼을 한 번에 4개 이상 폭파하면 {gold.png} 150을 얻습니다.",
		iconH = 32,
		iconW = 32,
		machine = "blast",
		icon = "src/sprites/icons/relics icon/core icons/43 Blast Cart.png",
		rarity = "U",
		name = "발파 광차 (Blast Cart)",
		key = "BlastCart",
		id = "43",
		duration = 0
	},
	{
		triggerText = "웨이브당 1회",
		manualUse = true,
		spawnChance = 0.03,
		desc = "폭파 후 빈칸을 아래에서 채울 수 있습니다. 남은 심볼은 위로 밀려 올라갑니다.",
		iconH = 32,
		iconW = 32,
		machine = "blast",
		icon = "src/sprites/icons/relics icon/core icons/44 Updraft Feather.png",
		rarity = "U",
		name = "상승 깃털 (Updraft Feather)",
		key = "UpdraftFeather",
		id = "44",
		duration = 0
	},
	{
		triggerText = "폭파 사용 시",
		spawnChance = 0.03,
		desc = "폭파한 종류의 심볼이 이번 웨이브의 다음 스핀에 칸마다 40% 확률로 등장합니다.",
		iconH = 32,
		iconW = 32,
		machine = "blast",
		icon = "src/sprites/icons/relics icon/core icons/45 Spore Shroom.png",
		rarity = "U",
		name = "포자 버섯 (Spore Shroom)",
		key = "SporeShroom",
		id = "45",
		duration = 0
	},
	{
		triggerText = "폭파 시 선택",
		spawnChance = 0.03,
		desc = "폭파할 때 심볼 1개를 더 골라 함께 터뜨릴 수 있습니다.",
		iconH = 32,
		iconW = 32,
		machine = "blast",
		icon = "src/sprites/icons/relics icon/core icons/46 Arsonist's Lighter.png",
		rarity = "R",
		name = "방화범의 라이터 (Arsonist's Lighter)",
		key = "ArsonistLighter",
		id = "46",
		duration = 0
	},
	{
		triggerText = "웨이브당 1회",
		manualUse = true,
		spawnChance = 0.03,
		desc = "매 웨이브 무작위 칸 1개에 화약통이 놓입니다. 그 칸의 심볼이 3개 이상이면 폭파 횟수를 쓰지 않고 터뜨릴 수 있습니다.",
		iconH = 18,
		iconW = 18,
		machine = "blast",
		icon = "src/sprites/icons/relics icon/core icons/47 Powder Keg.png",
		rarity = "R",
		name = "화약통 (Powder Keg)",
		key = "PowderKeg",
		id = "47",
		duration = 0
	},
	{
		triggerText = "웨이브당 1회",
		manualUse = true,
		spawnChance = 0.02,
		desc = "판에 같은 심볼이 5개 이상이면, 폭파 횟수를 쓰지 않고 모두 터뜨려 그 유닛 2명을 소환할 수 있습니다.",
		iconH = 32,
		iconW = 32,
		machine = "blast",
		icon = "src/sprites/icons/relics icon/core icons/48 Burstberry.png",
		rarity = "L",
		name = "버스트베리 (Burstberry)",
		key = "Burstberry",
		id = "48",
		duration = 0
	},
	{
		triggerText = "조커 당첨",
		spawnChance = 0.02,
		desc = "슬롯 칸마다 2% 확률로 {joker_tooltip.png} 가 등장하고, {joker_tooltip.png} 로 당첨되면 당첨된 심볼의 유닛을 1명 추가로 소환합니다.",
		iconH = 32,
		iconW = 32,
		icon = "src/sprites/icons/relics icon/core icons/22 Wildcard.png",
		rarity = "L",
		name = "와일드카드 (Wildcard)",
		key = "Wildcard",
		id = "22",
		duration = 0
	},
	{
		triggerText = "5번째 스핀",
		spawnChance = 0.02,
		desc = "5번째 스핀마다 황금 스핀이 됩니다. 황금 심볼로 당첨되면 해당 유닛의 희귀도가 한 단계 상승합니다.",
		iconH = 32,
		iconW = 32,
		icon = "src/sprites/icons/relics icon/core icons/23 Golden Lever.png",
		rarity = "L",
		name = "황금 레버 (Golden Lever)",
		key = "GoldenLever",
		id = "23",
		duration = 0,
		unlock = function()
			local probabilities = Constants and Constants.unitGrades and Constants.unitGrades.probabilities or {}

			return (tonumber(probabilities.advanced or 0) or 0) > 0 or (tonumber(probabilities.rare or 0) or 0) > 0 or (tonumber(probabilities.legendary or 0) or 0) > 0 or (tonumber(probabilities.prism or 0) or 0) > 0
		end
	}
}
local s8 = {
	_weightsApplied = false,
	active = {},
	iconCache = {},
	iconDataCache = {}
}

local function fn1()
	if require("src.game.stone").suppressesCores() then
		return true
	end

	local gTutorial = rawget(_G, "Tutorial")

	if not gTutorial then
		return false
	end

	if gTutorial.isRunning and gTutorial.isRunning() then
		return true
	end

	if gTutorial.isActive and gTutorial.isActive() then
		return true
	end

	return gTutorial.isPending and gTutorial.isPending() or false
end

function M.areEffectsSuppressed()
	return fn1()
end

local function fn2(waveId)
	local count = 0
	local v1 = tonumber(waveId or 0) or 0

	return function()
		if fn1() then
			return nil
		end

		while count < #s8.active do
			count = count + 1

			local active = s8.active[count]
			local startWave = tonumber(active and active.startWave)

			if active and (not startWave or startWave <= v1) then
				return active
			end
		end

		return nil
	end
end

local function fn3(candidates)
	for i = #candidates, 2, -1 do
		local roll = love.math.random(1, i)

		candidates[i], candidates[roll] = candidates[roll], candidates[i]
	end

	return candidates
end

local function fn4(waveId)
	if not waveId or waveId <= 0 then
		return
	end

	local list = {}

	for i, item in ipairs(s8.active) do
		if not item.expiryWave or waveId <= item.expiryWave then
			if item.key == "GreedyTail" then
				if item._greedyTailUsedWave ~= waveId then
					item._greedyTailUsedWave = nil
				end
			elseif item.key == "NutrientLeaf" and item._nutrientWaveId ~= waveId then
				item._nutrientWaveId = nil
				item._nutrientDiscountPending = nil
			end

			table.insert(list, item)
		end
	end

	s8.active = list
end

function M.getIcon(self)
	if not self or not self.icon then
		return nil
	end

	local icon = s8.iconCache[self.icon]

	if icon ~= nil then
		return icon or nil
	end

	if not love.filesystem.getInfo(self.icon) then
		s8.iconCache[self.icon] = false

		return nil
	end

	local ok, res = pcall(love.graphics.newImage, self.icon)

	if not ok or not res then
		s8.iconCache[self.icon] = false

		return nil
	end

	res:setFilter("nearest", "nearest")

	s8.iconCache[self.icon] = res

	return res
end

function M.getIconData(self)
	if not self or not self.icon then
		return nil
	end

	local icon = s8.iconDataCache[self.icon]

	if icon ~= nil then
		return icon or nil
	end

	if not love.filesystem.getInfo(self.icon) then
		s8.iconDataCache[self.icon] = false

		return nil
	end

	local ok, res = pcall(love.image.newImageData, self.icon)

	if not ok or not res then
		s8.iconDataCache[self.icon] = false

		return nil
	end

	s8.iconDataCache[self.icon] = res

	return res
end

M.OUTLINE_PAD = 4

function M.getOutlineIcon(self)
	if not self or not self.icon then
		return nil
	end

	s8.outlineIconCache = s8.outlineIconCache or {}

	local icon = s8.outlineIconCache[self.icon]

	if icon ~= nil then
		return icon or nil, M.OUTLINE_PAD
	end

	local iconData = M.getIconData(self)
	local ok, res = pcall(function()
		local OUTLINE_PAD = M.OUTLINE_PAD
		local width = iconData:getWidth()
		local height = iconData:getHeight()
		local imgData = love.image.newImageData(width + 2 * OUTLINE_PAD, height + 2 * OUTLINE_PAD)

		imgData:paste(iconData, OUTLINE_PAD, OUTLINE_PAD, 0, 0, width, height)

		local img = love.graphics.newImage(imgData)

		img:setFilter("nearest", "nearest")

		return img
	end)

	s8.outlineIconCache[self.icon] = iconData and ok and res or false

	if not iconData or not ok or not res then
		return nil
	end

	return res, M.OUTLINE_PAD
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

function M.getActive()
	local v1 = {}

	for i, item in ipairs(s8.active) do
		v1[i] = item
	end

	return v1
end

local function fn5(a1, a2, a3)
	local valType = type(a1)

	if valType == "nil" or valType == "boolean" or valType == "string" then
		return a1
	end

	if valType == "number" then
		if a1 ~= a1 or a1 == math.huge or a1 == -math.huge then
			return nil
		end

		return a1
	end

	if valType ~= "table" or a3 > 16 or a2[a1] then
		return nil
	end

	a2[a1] = true

	local v1 = {}

	for k, v in pairs(a1) do
		if (type(k) == "string" or type(k) == "number") and k ~= "def" and (type(k) ~= "string" or not k:match("^_ui")) then
			local v2 = fn5(v, a2, a3 + 1)

			if v2 ~= nil then
				v1[k] = v2
			end
		end
	end

	a2[a1] = nil

	return v1
end

function M.exportState()
	local v1 = {}

	for i, item in ipairs(s8.active) do
		local v2 = fn5(item, {}, 0) or {}

		if item.key == "X2" then
			v2._x2Armed = nil
			v2._x2BetPaid = nil
			v2._x2ManualActivation = nil
		end

		if item.key == "HammerOfFate" then
			v2._hammerFateArmedWave = nil
		end

		if item.key == "CycleBell" then
			v2._cycleBellArmedWave = nil
		end

		if item.key == "HotChili" then
			v2._hotChiliArmedWave = nil
		end

		if item.key == "UpdraftFeather" then
			v2._updraftArmedWave = nil
		end

		v2.id = item.def and item.def.id or v2.id
		v2.key = item.key or item.def and item.def.key or v2.key
		v1[i] = v2
	end

	return v1
end

function M.importState(a1)
	M.reset()

	if type(a1) ~= "table" then
		return false
	end

	for i, item in ipairs(a1) do
		if type(item) == "table" then
			local byId = M.getById(item.key or item.id)

			if byId then
				local v1 = fn5(item, {}, 0) or {}

				v1.id = nil
				v1.def = byId
				v1.key = byId.key or byId.id
				v1.stacks = math.max(0, math.floor(tonumber(v1.stacks or 0) or 0))
				v1.maxStacks = math.max(1, math.floor(tonumber(v1.maxStacks or 3) or 3))
				v1.startWave = math.max(1, math.floor(tonumber(v1.startWave or 1) or 1))

				if v1.expiryWave == nil then
					v1.expiryWave = math.huge
				end

				if v1.key == "X2" then
					v1._x2Armed = nil
					v1._x2BetPaid = nil
					v1._x2ManualActivation = nil
				end

				if v1.key == "HammerOfFate" then
					v1._hammerFateArmedWave = nil
				end

				if v1.key == "CycleBell" then
					v1._cycleBellArmedWave = nil
				end

				if v1.key == "HotChili" then
					v1._hotChiliArmedWave = nil
				end

				if v1.key == "UpdraftFeather" then
					v1._updraftArmedWave = nil
				end

				table.insert(s8.active, v1)
			end
		end
	end

	return true
end

function M.getGoldenLeverMaxGrade(a1)
	local unitGrades = Constants and Constants.unitGrades or nil
	local order = unitGrades and unitGrades.order or {
		"normal",
		"advanced",
		"rare",
		"legendary",
		"prism"
	}
	local v1 = a1 or unitGrades and unitGrades.probabilities or {}
	local v2 = order[1] or "normal"

	for i, item in ipairs(order) do
		if (tonumber(v1[item] or 0) or 0) > 0 then
			v2 = item
		end
	end

	return v2
end

function M.upgradeGoldenLeverGrade(a1, a2, a3)
	local unitGrades = Constants and Constants.unitGrades or nil
	local order = unitGrades and unitGrades.order or {
		"normal",
		"advanced",
		"rare",
		"legendary",
		"prism"
	}
	local v1 = 1
	local v2 = 1

	for i, item in ipairs(order) do
		if item == a1 then
			v1 = i
		end

		if item == a2 then
			v2 = i
		end
	end

	if v2 <= v1 then
		return order[v1] or a1 or "normal"
	end

	return order[math.min(v2, v1 + math.max(0, math.floor(tonumber(a3 or 1) or 1)))] or a1 or "normal"
end

function M.getRuntimeActive(a1)
	local list = {}

	for i in fn2(tonumber(a1 or 0) or 0) do
		list[#list + 1] = i
	end

	return list
end

local function fn6(baseSymbolWeights)
	if not baseSymbolWeights then
		return nil
	end

	local v1 = {}

	for k, v in pairs(baseSymbolWeights) do
		v1[k] = v
	end

	return v1
end

local function fn7(a1, a2, a3)
	if not a1 or not a2 or not a3 or a3 <= 0 then
		return a1
	end

	local total = 0

	for k, v in pairs(a1) do
		total = total + (tonumber(v or 0) or 0)
	end

	if total <= 1e-09 then
		return a1
	end

	local v1 = {}

	for k2, v2 in pairs(a1) do
		v1[k2] = (tonumber(v2 or 0) or 0) / total
	end

	local v4 = v1[a2] or 0
	local v5 = math.max(0, math.min(1, v4 + a3))
	local v6 = 1 - v4

	if v6 <= 1e-09 then
		v6 = 1
	end

	local v7 = (1 - v5) / v6
	local v8 = {}

	for k3, v3 in pairs(v1) do
		if k3 ~= a2 then
			v8[k3] = v3 * v7
		else
			v8[k3] = v5
		end
	end

	return v8
end

local s9 = {
	H = true,
	S = true,
	A = true,
	W = true,
	M = true,
	D = true
}

local function fn8(a1, a2)
	if not a1 or not s9[a2] then
		return a1
	end

	local total = 0
	local total2 = 0

	for k, v in pairs(a1) do
		local v1 = math.max(0, tonumber(v or 0) or 0)

		total = total + v1

		if k ~= a2 then
			total2 = total2 + v1
		end
	end

	if total <= 1e-09 or total2 <= 1e-09 then
		return a1
	end

	local v3 = total / total2
	local v4 = {}

	for k2, v2 in pairs(a1) do
		if k2 == a2 then
			v4[k2] = 0
		else
			v4[k2] = math.max(0, tonumber(v2 or 0) or 0) * v3
		end
	end

	return v4
end

function M.baseSymbolWeights()
	return s8._weightsApplied and s8._baseSymbolWeights or Constants and Constants.slot and Constants.slot.symbolWeights or {}
end

function M.getProjectedSymbolWeights(symbol, a1)
	local waveId = tonumber(symbol or 0) or 0

	fn4(waveId)

	local baseSymbolWeights = s8._weightsApplied and s8._baseSymbolWeights or Constants and Constants.slot and Constants.slot.symbolWeights or {}
	local baseSymbolWeights2 = fn6(baseSymbolWeights)
	local v1 = fn6(baseSymbolWeights2)
	local seen = {}

	local function fn47(a2, a3)
		local v3 = v1 and v1[a2]
		local baseSymbolWeights3 = fn7(v1, a2, a3)

		if baseSymbolWeights3 then
			v1 = fn6(baseSymbolWeights3)

			if a2 then
				seen[a2] = true
			end
		end

		return v3 ~= (v1 and v1[a2])
	end

	for i in fn2(waveId) do
		if i.key == "MirageGoblet" and (i._mirageSpins or 0) > 0 and i._mirageTargetSym then
			fn47(i._mirageTargetSym, 0.05)
		end
	end

	for j in fn2(waveId) do
		if j.key == "OldCrown" and j._oldCrownTargetSym then
			fn47(j._oldCrownTargetSym, 0.05)
		end
	end

	for idx in fn2(waveId) do
		local v2 = idx.key == "SporeShroom" and M.spore_shroom.kind(idx, waveId)

		if v2 then
			v1 = M.spore_shroom.bias(v1, baseSymbolWeights2, v2, M.getJokerChance(waveId))
			seen[v2] = true
		end
	end

	for idx2 in fn2(waveId) do
		if idx2.key == "BanStamp" and idx2._banStampPendingWave == waveId and idx2._banStampPendingSym then
			v1 = fn6(fn8(v1, idx2._banStampPendingSym))
			seen[idx2._banStampPendingSym] = true
		end
	end

	return v1, baseSymbolWeights2, seen
end

function M.getJokerChance(waveId)
	local waveId2 = tonumber(waveId or 0) or 0

	fn4(waveId2)

	local total = 0

	for i in fn2(waveId2) do
		if i.key == "JokerSeed" then
			total = total + 0.015
		elseif i.key == "Wildcard" then
			total = total + 0.02
		end
	end

	return math.max(0, math.min(0.05, total))
end

local s10 = 200

function M.getX2State(a1)
	local waveId = tonumber(a1 or 0) or 0

	fn4(waveId)

	for i in fn2(waveId) do
		if i.key == "X2" then
			return {
				available = true,
				armed = i._x2Armed == true,
				betPaid = i._x2BetPaid == true,
				extraCost = s10,
				instance = i
			}
		end
	end

	return {
		armed = false,
		available = false,
		betPaid = false,
		extraCost = s10
	}
end

function M.setX2Armed(a1, opts)
	local x2State = M.getX2State(opts and opts.waveId)
	local instance = x2State and x2State.instance

	if not instance then
		return false
	end

	instance._x2Armed = a1 == true or nil
	instance._x2ManualActivation = a1 == true or nil
	instance._x2BetPaid = nil
	instance._uiTrigger = true
	instance._uiPulseT0 = love.timer.getTime()

	return true
end

function M.getX2ExtraCost(a1)
	local x2State = M.getX2State(a1)
	local instance = x2State and x2State.instance

	return x2State.available and x2State.armed and instance and instance._x2ManualActivation == true and s10 or 0
end

function M.markX2BetPaid(a1, a2)
	local x2State = M.getX2State(a1)
	local instance = x2State and x2State.instance

	if not instance or not x2State.armed or instance._x2ManualActivation ~= true or tonumber(a2 or 0) ~= s10 then
		return false
	end

	instance._x2BetPaid = true

	return true
end

function M.getSpinPriceDiscount(a1, a2)
	fn4(tonumber(a1 or 0) or 0)

	local waveId = tonumber(a1 or 0) or 0
	local v1 = 0

	for i in fn2(waveId) do
		if i.key == "NutrientLeaf" and (i._nutrientDiscountPending or 0) > 0 then
			v1 = math.max(v1, tonumber(i._nutrientDiscountPending or 0) or 0)
		end
	end

	return v1
end

function M.getSpinPriceFlatReduction(a1, a2)
	fn4(tonumber(a1 or 0) or 0)

	local v1 = 0

	for i in fn2(tonumber(a1 or 0) or 0) do
		if i.key == "RewindClock" then
			if (i._rewindCostReductionPending or 0) > 0 then
				v1 = math.max(v1, tonumber(i._rewindCostReductionPending or 0) or 0)
			end

			if a2 and a2.pendingPaidFailure == true then
				v1 = math.max(v1, 25)
			end
		end
	end

	return v1
end

local function fn9(a1, a2, a3)
	if not a1 then
		return false
	end

	local id = a1.id and tostring(a1.id) or nil

	if s5[id] ~= true then
		return false
	end

	if a1.locked == true or a1.unlocked == false then
		return false
	end

	local gBattlefield = rawget(_G, "battlefield")
	local loaded = package.loaded["src.ui.upgrade"]

	if (not gBattlefield or not gBattlefield.sandboxMode) and type(loaded) == "table" and type(loaded.isContentUnlocked) == "function" and not loaded.isContentUnlocked("core", id) then
		return false
	end

	if not a3 and not require("src.game.machines").coreFits(a1) then
		return false
	end

	if type(a1.unlock) == "function" then
		local ok, res = pcall(a1.unlock)

		return ok and res == true
	end

	if type(a1.unlock) == "string" then
		return a2 and a2[a1.unlock] == true or s8.unlocks and s8.unlocks[a1.unlock] == true
	end

	return true
end

local function fn10(a1, a2)
	if not a1 or not a2 then
		return
	end

	local def = a2.def or a2
	local key = a2.key or def.key
	local id = a2.id or def.id

	if key then
		a1[key] = true
	end

	if id then
		a1[id] = true
	end
end

local function fn11(a1)
	local v1 = math.max(1, math.floor(tonumber(a1 or 1) or 1))

	return s4[math.min(v1, #s4)]
end

local function fn12(a1)
	local v1 = fn11(a1)
	local total = 0

	for i, item in ipairs(s2) do
		total = total + math.max(0, tonumber(v1[item] or 0) or 0)
	end

	if total <= 0 then
		return "C"
	end

	local roll = love.math.random() * total

	for j, item2 in ipairs(s2) do
		local v2 = math.max(0, tonumber(v1[item2] or 0) or 0)

		if roll < v2 then
			return item2
		end

		roll = roll - v2
	end

	return "C"
end

local function fn13(a1, a2, a3, a4, a5)
	local candidates = {}

	for i, item in ipairs(s7) do
		local key = item.key or item.id
		local id = item.id
		local v1 = key and a3[key] or id and a3[id]
		local v2 = key and a2[key] or id and a2[id]
		local v3 = (item.rarity or "C") == a1
		local v4 = item.rarity ~= "L" or not a4

		if v3 and v4 and key and not v1 and not v2 and fn9(item, a5) then
			table.insert(candidates, item)
		end
	end

	if #candidates > 1 then
		fn3(candidates)
	end

	return candidates
end

M.FAVORITE_SHARE = 0.3

function M.setPickups(a1)
	M._nextPickups = a1 or {}
end

function M.takePickups(self)
	if not self then
		return
	end

	local nextPickups = M._nextPickups

	M._nextPickups = nil

	if not nextPickups or rawget(_G, "GameEditionMode") == "demo" then
		self._pickupCores = nil

		return
	end

	self._pickupCores = nextPickups
end

function M.endPickups(self)
	if self then
		self._pickupCores = nil
	end
end

function M.isPickup(a1)
	local gUi = rawget(_G, "ui")

	for i, pickupCore in ipairs(gUi and gUi._pickupCores or {}) do
		if pickupCore == a1 then
			return true
		end
	end

	return false
end

function M.favoriteSet()
	local seen = {}

	if rawget(_G, "GameEditionMode") == "demo" then
		return seen
	end

	local gUi = rawget(_G, "ui")

	for i, pickupCore in ipairs(gUi and gUi._pickupCores or {}) do
		seen[pickupCore] = true
	end

	return seen
end

local function fn14(a1)
	if not a1[2] then
		return a1[1]
	end

	local v1 = M.favoriteSet()
	local list = {}

	for i, item in ipairs(a1) do
		if v1[item.key] then
			list[#list + 1] = item
		end
	end

	if list[1] then
		local roll = love.math.random()

		for j, item2 in ipairs(list) do
			if roll < M.FAVORITE_SHARE then
				return item2
			end

			roll = roll - M.FAVORITE_SHARE
		end
	end

	return a1[math.min(#a1, math.floor(love.math.random() * #a1) + 1)]
end

function M.favoriteCandidates()
	local list = {}
	local okDiscovery, Discovery = pcall(require, "src.game.discovery")

	local function fn47(a1)
		return not okDiscovery or not Discovery or not Discovery.seen or Discovery.seen("cores", a1.key) or Discovery.seen("cores", a1.id)
	end

	for i, item in ipairs(s7) do
		if item.key and item.unlock ~= "MercContract" and fn9(item, nil, true) and fn47(item) then
			list[#list + 1] = item
		end
	end

	local v1 = {
		R = 3,
		C = 1,
		L = 4,
		U = 2
	}

	table.sort(list, function(a, b)
		local rarity = v1[a.rarity or "C"] or 1
		local rarity2 = v1[b.rarity or "C"] or 1

		if rarity ~= rarity2 then
			return rarity < rarity2
		end

		return (tonumber(a.id) or 0) < (tonumber(b.id) or 0)
	end)

	return list
end

local function fn15(a1, a2, a3, a4, a5)
	for i = s3[a1] or 1, 1, -1 do
		local v1 = fn13(s2[i], a2, a3, a4, a5)

		if v1[1] then
			return fn14(v1)
		end
	end

	for j = 1, #s2 do
		local v2 = fn13(s2[j], a2, a3, a4, a5)

		if v2[1] then
			return fn14(v2)
		end
	end

	return nil
end

local function fn16(a1)
	local v1 = fn11(a1)
	local total = 0

	for i = 2, #s2 do
		local v2 = s2[i]

		total = total + math.max(0, tonumber(v1[v2] or 0) or 0)
	end

	if total <= 0 then
		return "U"
	end

	local roll = love.math.random() * total

	for j = 2, #s2 do
		local v3 = s2[j]
		local v4 = math.max(0, tonumber(v1[v3] or 0) or 0)

		if roll < v4 then
			return v3
		end

		roll = roll - v4
	end

	return "U"
end

local function fn17(a1, a2, a3, a4, a5)
	local v1 = fn16(a1)

	for i = math.max(2, s3[v1] or 2), 2, -1 do
		local v2 = fn13(s2[i], a2, a3, a4, a5)

		if v2[1] then
			return fn14(v2)
		end
	end

	for j = 2, #s2 do
		local v3 = fn13(s2[j], a2, a3, a4, a5)

		if v3[1] then
			return fn14(v3)
		end
	end

	return nil
end

function M.offer(a1, a2, a3, a4)
	a1 = math.max(1, math.floor(tonumber(a1 or 3) or 3))

	local v1 = math.max(1, math.floor(tonumber(a2 or 1) or 1))
	local v2 = {}

	for i, item in ipairs(s8.active) do
		fn10(v2, item)
	end

	local v3 = {}
	local v4 = {}
	local v5 = false

	for j = 1, a1 do
		local v6 = v1 <= (a3 == true and 1 or math.max(0, math.floor(tonumber(a3) or 0))) and j == 1 and fn17(v1, v2, v4, v5, a4) or fn15(fn12(v1), v2, v4, v5, a4)

		if not v6 then
			break
		end

		v3[j] = v6

		fn10(v4, v6)

		if v6.rarity == "L" then
			v5 = true
		end
	end

	return v3
end

function M.isOwned(self)
	if not self then
		return false
	end

	local key = self.key or self.id
	local id = self.id

	for i, item in ipairs(s8.active) do
		local v1 = {}

		fn10(v1, item)

		if key and v1[key] or id and v1[id] then
			return true
		end
	end

	return false
end

function M.anyOwned(a1)
	if type(a1) ~= "table" then
		return false
	end

	for i = 1, 3 do
		if a1[i] and M.isOwned(a1[i]) then
			return true
		end
	end

	return false
end

function M.select(self, a1)
	if not self then
		return
	end

	local v1 = tonumber(a1 or 0) or 0
	local duration = tonumber(self.duration or 0) or 0
	local v2 = {
		maxStacks = 3,
		stacks = 0,
		def = self,
		key = self.key or self.id,
		startWave = v1,
		expiryWave = duration > 0 and v1 + duration - 1 or math.huge
	}

	table.insert(s8.active, v2)
	require("src.game.run_report").note("core", v2.key)

	local v3, v4 = M.getRarity(self)

	v2._uiSpawnVFX = {
		startT = love.timer and love.timer.getTime and love.timer.getTime() or 0,
		dur = (function()
			local okConfig, Config = pcall(require, "src.ui.config")

			if okConfig and Config and Config._active then
				-- block empty
			end

			local ok, res = pcall(function()
				return _G.ui
			end)

			if ok and res and res.coreEquipped and res.coreEquipped.fx and res.coreEquipped.fx.spawn then
				local spawn = res.coreEquipped.fx.spawn
				local dur = spawn.dur or {
					0.6,
					0.5,
					0.4
				}
				local mul = spawn.mul or 1

				return {
					(dur[1] or 0.6) * mul,
					(dur[2] or 0.5) * mul,
					(dur[3] or 0.4) * mul
				}
			end

			return {
				0.6,
				0.5,
				0.4
			}
		end)(),
		tint = {
			v4 and v4[1] or 1,
			v4 and v4[2] or 1,
			v4 and v4[3] or 1
		}
	}
end

local function fn18(instance)
	if not instance then
		return
	end

	instance._uiPulseT0 = love.timer and love.timer.getTime and love.timer.getTime() or 0
	instance._uiPulseDur = 0.6
end

M.MERC_CONTRACT_COST = 200
M.MERC_CONTRACT_MAX_USES = 2

function M.mercContractMaxUses()
	local loaded = package.loaded["src.ui.upgrade"]
	local valType = type(loaded) == "table" and type(loaded.getMercContractExtraUses) == "function" and tonumber(loaded.getMercContractExtraUses()) or 0

	return M.MERC_CONTRACT_MAX_USES + math.max(0, math.floor(valType or 0))
end

function M.descValues(a1)
	if a1 == "MercContract" then
		for i, active in ipairs(s8.active) do
			if active.key == "MercContract" then
				return {
					uses = M.getMercContractRemainingUses(active)
				}
			end
		end

		return {
			uses = M.mercContractMaxUses()
		}
	end

	return nil
end

local SYMBOLS = {
	"W",
	"A",
	"S",
	"M",
	"H",
	"D"
}
local s11 = {
	H = true,
	S = true,
	A = true,
	W = true,
	M = true,
	D = true
}

M.MERC_CONTRACT_SYMBOL_WEIGHTS = {
	H = 0.16,
	S = 0.21,
	A = 0.21,
	W = 0.21,
	M = 0.16,
	D = 0.05
}

function M.mercContractEchoOpen(active, waveId)
	if not active or active._mercEchoHired then
		return false
	end

	if waveId ~= nil then
		local v1 = M.echo_shell.getState(waveId)

		return v1 ~= nil and v1.target == active
	end

	return M.echo_shell.targetKey() == "MercContract"
end

function M.mercContractRelease()
	for i = #s8.active, 1, -1 do
		local active = s8.active[i]

		if active and active.key == "MercContract" and not active._mercContractPending and math.floor(tonumber(active._mercContractUses or 0) or 0) >= M.mercContractMaxUses() and not M.mercContractEchoOpen(active) then
			table.remove(s8.active, i)
		end
	end
end

function M.getMercContractRemainingUses(active)
	if not active or active.key ~= "MercContract" then
		return nil
	end

	local mercContractUses = math.max(0, math.floor(tonumber(active._mercContractUses or 0) or 0))

	return math.max(0, M.mercContractMaxUses() - mercContractUses) + (M.mercContractEchoOpen(active) and 1 or 0)
end

function M.getIconCounter(active, a1)
	if not active then
		return nil
	end

	if active.key == "MercContract" then
		local remainingUses = M.getMercContractRemainingUses(active)

		return remainingUses > 0 and remainingUses or nil
	end

	local v1
	local v2

	if active.key == "TornNote" then
		v1, v2 = 6, active._tornNoteSpinCount
	elseif active.key == "GoldenLever" then
		v1, v2 = 5, active._goldenLeverSpinCount
	elseif active.key == "OracleSigil" then
		v1, v2 = 6, active._oracleCount
	elseif active.key == "GreedyTail" then
		local v3 = 3 - math.max(0, math.floor(tonumber(a1) or 0))

		return v3 > 0 and v3 or nil
	elseif active.key == "ReverseShell" then
		if active._forceNextWinOnce then
			return 0
		end

		v1, v2 = 3, active._rsFails
	elseif active.key == "Prosperfang" then
		if (active._prosperNextMul or 1) > 1 then
			return 0
		end

		v1, v2 = 3, active._pfWins
	else
		return nil
	end

	return v1 - math.max(0, math.floor(tonumber(v2) or 0)) % v1
end

local function fn19(rng)
	if type(rng) == "function" then
		local v1 = tonumber(rng()) or 0

		return math.max(0, math.min(0.999999999, v1))
	end

	if love and love.math and love.math.random then
		return love.math.random()
	end

	return math.random()
end

local function fn20(rng, a1)
	local MERC_CONTRACT_SYMBOL_WEIGHTS = M.MERC_CONTRACT_SYMBOL_WEIGHTS
	local total = 0

	for i, symbol in ipairs(SYMBOLS) do
		if not a1 or not a1[symbol] then
			total = total + math.max(0, tonumber(MERC_CONTRACT_SYMBOL_WEIGHTS[symbol] or 0) or 0)
		end
	end

	if total <= 0 then
		for j, symbol2 in ipairs(SYMBOLS) do
			if not a1 or not a1[symbol2] then
				return symbol2
			end
		end

		return nil
	end

	local v1 = fn19(rng) * total
	local v2

	for k, symbol3 in ipairs(SYMBOLS) do
		if not a1 or not a1[symbol3] then
			v2 = symbol3
			v1 = v1 - math.max(0, tonumber(MERC_CONTRACT_SYMBOL_WEIGHTS[symbol3] or 0) or 0)

			if v1 < 0 then
				return symbol3
			end
		end
	end

	return v2
end

function M.rollMercContractCandidates(rng)
	local v1 = {
		fn20(rng),
		(fn20(rng))
	}
	local v2 = {}

	if v1[1] and v1[1] == v1[2] then
		v2[v1[1]] = true
	end

	v1[3] = fn20(rng, v2)

	local v3 = {}
	local v4 = {}

	for i = 1, 3 do
		local symbol = v1[i]

		if not s11[symbol] then
			return nil
		end

		local v5 = Randomoption.rollForSpawnExcluding(v4, rng, "normal", nil, false, true)

		if not v5 or not v5.id then
			return nil
		end

		v4[tostring(v5.id)] = true
		v3[i] = {
			grade = "normal",
			rank = 1,
			sym = symbol,
			randomOption = v5,
			randomOptions = {
				v5
			}
		}
	end

	return v3
end

function M.getMercContractState(waveId)
	local waveId2 = tonumber(waveId or 0) or 0

	fn4(waveId2)

	for active in fn2(waveId2) do
		if active.key == "MercContract" then
			local mercContractUses = math.max(0, math.floor(tonumber(active._mercContractUses or 0) or 0))
			local v1 = (active._mercContractUsedWave or -1) == waveId2
			local v2 = not v1 and mercContractUses < M.mercContractMaxUses()
			local v3 = M.mercContractEchoOpen(active, waveId2)
			local mercContractPending = active._mercContractPending

			if mercContractPending and mercContractPending.waveId ~= waveId2 then
				active._mercContractPending = nil
				mercContractPending = nil
			end

			return {
				active = true,
				available = v2 or v3,
				ordinary = v2,
				echo = v3,
				used = v1,
				uses = mercContractUses,
				remainingUses = M.getMercContractRemainingUses(active),
				cost = M.MERC_CONTRACT_COST,
				candidates = mercContractPending and mercContractPending.candidates or nil,
				instance = active
			}
		end
	end

	return nil
end

function M.beginMercContract(a1, rng)
	local waveId = tonumber(a1 or 0) or 0
	local mercContractState = M.getMercContractState(waveId)

	if not mercContractState or not mercContractState.available or not mercContractState.instance then
		return nil, false
	end

	local mercContractPending = mercContractState.instance._mercContractPending

	if mercContractPending and mercContractPending.waveId == waveId and mercContractPending.candidates then
		return mercContractPending.candidates, false
	end

	local v1 = M.rollMercContractCandidates(rng)

	if not v1 then
		return nil, false
	end

	mercContractState.instance._mercContractPending = {
		waveId = waveId,
		candidates = v1
	}

	return v1, true
end

local function fn21(a1, a2, a3)
	local waveId = tonumber(a1 or 0) or 0
	local mercContractState = M.getMercContractState(waveId)
	local instance = mercContractState and mercContractState.instance
	local mercContractPending = instance and instance._mercContractPending

	if not mercContractState or not mercContractState.available or not mercContractPending or mercContractPending.waveId ~= waveId then
		return nil
	end

	if a2 and instance ~= a2 then
		return nil
	end

	if a3 then
		local v1 = false

		for i, candidate in ipairs(mercContractPending.candidates or {}) do
			if candidate == a3 then
				v1 = true

				break
			end
		end

		if not v1 then
			return nil
		end
	end

	return mercContractState, instance, mercContractPending, waveId
end

function M.canCompleteMercContract(a1, a2, a3)
	return fn21(a1, a2, a3) ~= nil
end

function M.completeMercContract(a1, a2, a3)
	local v1, v2, v3, v4 = fn21(a1, a2, a3)

	if not v1 then
		return false
	end

	if v1.ordinary then
		v2._mercContractUses = math.max(0, math.floor(tonumber(v2._mercContractUses or 0) or 0)) + 1
		v2._mercContractUsedWave = v4
	else
		v2._mercEchoHired = true
	end

	v2._mercContractPending = nil

	fn18(v2)

	if v2._mercContractUses < M.mercContractMaxUses() or M.mercContractEchoOpen(v2, v4) then
		return true
	end

	for i = #s8.active, 1, -1 do
		if s8.active[i] == v2 then
			table.remove(s8.active, i)

			return true
		end
	end

	return false
end

function M.getBanStampState(a1)
	local waveId = tonumber(a1 or 0) or 0

	fn4(waveId)

	for i in fn2(waveId) do
		if i.key == "BanStamp" then
			local v1 = i._banStampPendingWave == waveId and i._banStampPendingSym or nil

			return {
				active = true,
				available = M.echo_shell.available(i, waveId, "_banStampUsedWave", true),
				pendingSymbol = v1,
				used = not M.echo_shell.available(i, waveId, "_banStampUsedWave", true),
				instance = i
			}
		end
	end

	return nil
end

function M.selectBanStampSymbol(symbol, opts)
	if not s9[symbol] then
		return false
	end

	local waveId = tonumber(opts and opts.waveId or 0) or 0

	fn4(waveId)

	local grid = opts and opts.grid

	if grid then
		local v1 = false

		for i = 1, 3 do
			for j = 1, 3 do
				if grid[i] and grid[i][j] == symbol then
					v1 = true

					break
				end
			end

			if v1 then
				break
			end
		end

		if not v1 then
			return false
		end
	end

	for instance in fn2(waveId) do
		if instance.key == "BanStamp" and M.echo_shell.available(instance, waveId, "_banStampUsedWave", true) then
			M.echo_shell.record(instance, waveId, "_banStampUsedWave", true)

			instance._banStampPendingWave = waveId
			instance._banStampPendingSym = symbol
			instance._banStampSelectedT = love.timer and love.timer.getTime and love.timer.getTime() or 0
			instance._uiTrigger = true

			fn18(instance)

			return true
		end
	end

	return false
end

function M.getOldCrownState(a1)
	local waveId = tonumber(a1 or 0) or 0

	fn4(waveId)

	for i in fn2(waveId) do
		if i.key == "OldCrown" then
			return {
				available = true,
				active = true,
				selectedSymbol = i._oldCrownTargetSym,
				instance = i
			}
		end
	end

	return nil
end

function M.selectOldCrownSymbol(symbol, opts)
	if not s9[symbol] then
		return false
	end

	local waveId = tonumber(opts and opts.waveId or 0) or 0

	fn4(waveId)

	local grid = opts and opts.grid

	if grid then
		local v1 = false

		for i = 1, 3 do
			for j = 1, 3 do
				if grid[i] and grid[i][j] == symbol then
					v1 = true

					break
				end
			end

			if v1 then
				break
			end
		end

		if not v1 then
			return false
		end
	end

	for instance in fn2(waveId) do
		if instance.key == "OldCrown" then
			instance._oldCrownTargetSym = symbol
			instance._oldCrownSelectedT = love.timer and love.timer.getTime and love.timer.getTime() or 0
			instance._uiTrigger = true

			fn18(instance)

			return true
		end
	end

	return false
end

local function fn22(instance)
	if not instance or instance.key ~= "CoinSack" then
		return 0
	end

	local coinSackBanked = math.max(0, tonumber(instance._coinSackBanked or 0) or 0)
	local coinSackPending = math.max(0, tonumber(instance._coinSackPending or 0) or 0)

	return math.max(0, math.floor(coinSackBanked + coinSackPending + 0.5))
end

local function fn23(instance, a1, a2, a3)
	if not instance then
		return
	end

	instance._coinSackAmountFx = {
		dur = 0.62,
		startT = love.timer and love.timer.getTime and love.timer.getTime() or 0,
		from = math.max(0, math.floor(tonumber(a1 or 0) or 0)),
		to = math.max(0, math.floor(tonumber(a2 or 0) or 0)),
		kind = a3 or "save"
	}
end

function M.getCoinSackSavedAmount(a1)
	return fn22(a1)
end

function M.onBattleStart(opts)
	local waveId = tonumber(opts and opts.waveId or 0) or 0

	fn4(waveId)

	local remainingBaseSpins = math.max(0, math.floor(tonumber(opts and opts.remainingBaseSpins or 0) or 0))
	local v1

	for instance in fn2(waveId) do
		if instance.key == "CoinSack" then
			if instance._coinSackPendingWave ~= waveId then
				local v2 = fn22(instance)

				instance._coinSackPendingWave = waveId
				instance._coinSackPending = remainingBaseSpins * 20

				if instance._coinSackPending > 0 then
					fn18(instance)
					fn23(instance, v2, fn22(instance), "save")
				end
			end

			v1 = {
				pending = math.max(0, tonumber(instance._coinSackPending or 0) or 0),
				banked = math.max(0, tonumber(instance._coinSackBanked or 0) or 0)
			}
		end
	end

	M.echo_shell.battleStart(waveId)
	M.cycle_bell.clearArmed(waveId)
	M.hot_chili.clearArmed(waveId)
	M.updraft_feather.clearArmed(waveId)
	M.jester_candle.closeWave(waveId)
	M.oracle_hand_mirror.closeWave(waveId)
	M.blast_cart.closeWave(waveId)
	M.burstberry.closeWave(waveId)
	M.gold_tooth.closeWave(waveId)

	local v3 = M.chalice_greed.cashOut(waveId)

	if v3 > 0 then
		v1 = v1 or {}
		v1.gold = (tonumber(v1.gold) or 0) + v3
	end

	return v1
end

function M.onBattleEnd(opts)
	local waveId = tonumber(opts and opts.waveId or 0) or 0

	M.echo_shell.battleEnd(waveId)
	M.four_leaf_clover.closeWave(waveId)
	M.jester_candle.closeWave(waveId)
	M.oracle_hand_mirror.closeWave(waveId)
	M.blast_cart.closeWave(waveId)
	M.burstberry.closeWave(waveId)
	M.gold_tooth.closeWave(waveId)
	fn4(waveId)

	local v1 = opts and opts.victory == true
	local v2

	for instance in fn2(waveId) do
		if instance.key == "CoinSack" and instance._coinSackPendingWave == waveId then
			local coinSackPending = math.max(0, tonumber(instance._coinSackPending or 0) or 0)
			local coinSackBanked = math.max(0, tonumber(instance._coinSackBanked or 0) or 0)
			local v3 = fn22(instance)
			local v4 = 0

			if v1 then
				local v5 = coinSackBanked + coinSackPending

				v4 = math.floor(v5 / 300) * 300
				coinSackBanked = v5 - v4
				instance._coinSackBanked = coinSackBanked

				if coinSackPending > 0 then
					fn18(instance)
				end
			end

			instance._coinSackPending = nil
			instance._coinSackPendingWave = nil

			if coinSackPending > 0 then
				fn23(instance, v3, fn22(instance), v1 and (v4 > 0 and "payout" or "confirm") or "cancel")
			end

			v2 = {
				gold = v4,
				confirmed = v1 and coinSackPending or 0,
				cancelled = v1 and 0 or coinSackPending,
				banked = coinSackBanked
			}
		end
	end

	return v2
end

local function fn24(waveId)
	fn4(waveId)

	local v1 = 0

	for i in fn2(waveId) do
		local key = i.key
	end

	if v1 > 0.8 then
		v1 = 0.8
	end

	return v1
end

local function fn25()
	for i, item in ipairs(s8.active) do
		item._uiActiveThisSpin = nil
		item._uiSustainSpin = nil
	end
end

local function fn26(a1)
	local candidates = {}

	for row = 1, 3 do
		for col = 1, 3 do
			table.insert(candidates, {
				row = row,
				col = col
			})
		end
	end

	fn3(candidates)

	local v1 = {}
	local v2 = math.max(0, math.min(#candidates, math.floor(tonumber(a1 or 0) or 0)))

	for i = 1, v2 do
		v1[i] = candidates[i]
	end

	return v1
end

local function fn27(candidates, a1)
	local v1 = fn26(9)
	local seen = {}

	local function fn47(cell3)
		local row = math.floor(tonumber(cell3 and cell3.row or 0) or 0)
		local col = math.floor(tonumber(cell3 and cell3.col or 0) or 0)

		if row < 1 or row > 3 or col < 1 or col > 3 then
			return nil, nil
		end

		return row, col
	end

	local function fn48(cell3)
		local v2, v3 = fn47(cell3)
		local v4 = v2 and tostring(v2) .. ":" .. tostring(v3) or nil

		if v4 and not seen[v4] then
			seen[v4] = true
			cell3.row, cell3.col = v2, v3

			return true
		end

		for k, item in ipairs(v1) do
			local col = tostring(item.row) .. ":" .. tostring(item.col)

			if not seen[col] then
				seen[col] = true
				cell3.row, cell3.col = item.row, item.col

				return true
			end
		end

		return false
	end

	local list = {}

	for i, cell in ipairs(candidates or {}) do
		if fn48(cell) then
			table.insert(list, cell)
		end
	end

	local list2 = {}

	for j, cell2 in ipairs(a1 or {}) do
		if cell2 and cell2.symbol and fn48(cell2) then
			table.insert(list2, cell2)
		end
	end

	return list, list2
end

local function matchLineSymbols(sA, sB, sC)
	if not sA or not sB or not sC then
		return nil
	end

	if sA == "Blank" or sB == "Blank" or sC == "Blank" then
		return nil
	end

	local v1
	local count = 0

	for i, item in ipairs({
		sA,
		sB,
		sC
	}) do
		if item == "Joker" or item == "J" then
			count = count + 1
		elseif not v1 then
			v1 = item
		elseif item ~= v1 then
			return nil
		end
	end

	if count == 3 then
		return "Joker"
	end

	return v1
end

local function fn28(a1, a2)
	if not a1 or not a1.winningLines or type(a1.winningLines) ~= "table" or not a2 then
		return {}
	end

	local v1 = {
		{
			{
				1,
				1
			},
			{
				1,
				2
			},
			{
				1,
				3
			}
		},
		{
			{
				2,
				1
			},
			{
				2,
				2
			},
			{
				2,
				3
			}
		},
		{
			{
				3,
				1
			},
			{
				3,
				2
			},
			{
				3,
				3
			}
		},
		{
			{
				1,
				1
			},
			{
				2,
				2
			},
			{
				3,
				3
			}
		},
		{
			{
				1,
				3
			},
			{
				2,
				2
			},
			{
				3,
				1
			}
		},
		{
			{
				1,
				1
			},
			{
				2,
				1
			},
			{
				3,
				1
			}
		},
		{
			{
				1,
				2
			},
			{
				2,
				2
			},
			{
				3,
				2
			}
		},
		{
			{
				1,
				3
			},
			{
				2,
				3
			},
			{
				3,
				3
			}
		}
	}
	local list = {}

	for i, winningLine in ipairs(a1.winningLines) do
		local v2 = v1[winningLine]

		if v2 then
			local v3 = {
				a2[v2[1][1]] and a2[v2[1][1]][v2[1][2]],
				a2[v2[2][1]] and a2[v2[2][1]][v2[2][2]],
				a2[v2[3][1]] and a2[v2[3][1]][v2[3][2]]
			}
			local v4 = false

			for j, item in ipairs(v3) do
				if item == "Joker" or item == "J" then
					v4 = true

					break
				end
			end

			if v4 then
				local symbolsByLine = a1.symbolsByLine and a1.symbolsByLine[winningLine] or matchLineSymbols(v3[1], v3[2], v3[3])

				if symbolsByLine then
					table.insert(list, symbolsByLine)
				end
			end
		end
	end

	return list
end

function M.prepareSpin(opts)
	if opts and opts.isStoneSpin or require("src.game.stone").suppressesCores() then
		return {}
	end

	local waveId = opts and tonumber(opts.waveId or 0) or 0

	fn4(waveId)

	local forceWinProb = Constants and Constants.slot and Constants.slot.forceWinProb or 0

	if s8._baseForceProb == nil then
		s8._baseForceProb = forceWinProb
	end

	for i, item in ipairs(s8.active) do
		item._uiActiveThisSpin = nil
		item._uiTrigger = nil
		item._uiSustainSpin = nil
	end

	for j in fn2(waveId) do
		if j.key == "EntropySpoon" and j._entropySustainNext then
			j._uiActiveThisSpin = true
			j._uiSustainSpin = true
			j._entropySustainNext = nil
		end
	end

	for idx in fn2(waveId) do
		if idx.key == "CrookedFang" then
			idx._crookedFangPending = nil
		end
	end

	local total = 0
	local candidates = {}
	local v1
	local v2
	local goldenLeverMaxGrade = M.getGoldenLeverMaxGrade(opts and opts.unitGradeProbabilities)

	for idx2 in fn2(waveId) do
		if idx2.key == "JokerSeed" then
			total = total + 0.015
			idx2._uiActiveThisSpin = true
			idx2._uiSustainSpin = true
		elseif idx2.key == "Wildcard" then
			total = total + 0.02
			idx2._uiActiveThisSpin = true
			idx2._uiSustainSpin = true
		elseif idx2.key == "TornNote" then
			idx2._tornNoteSpinCount = (tonumber(idx2._tornNoteSpinCount or 0) or 0) + 1

			if idx2._tornNoteSpinCount % 6 == 0 then
				table.insert(candidates, {
					row = love.math.random(1, 3),
					col = love.math.random(1, 3)
				})

				idx2._uiActiveThisSpin = true
				idx2._uiSustainSpin = true
				idx2._uiTrigger = true
			end
		elseif idx2.key == "BlackNote" then
			if opts and opts.isFirstSpin == true and (idx2._blackNoteUsedWave or -1) ~= waveId then
				idx2._blackNoteUsedWave = waveId

				table.insert(candidates, {
					row = love.math.random(1, 3),
					col = love.math.random(1, 3)
				})

				idx2._uiActiveThisSpin = true
				idx2._uiSustainSpin = true
				idx2._uiTrigger = true
			end
		elseif idx2.key == "BloodlineSeal" then
			local bloodlinePendingSym = idx2._bloodlinePendingSym

			if bloodlinePendingSym and idx2._bloodlineUsedWave ~= waveId then
				idx2._bloodlinePendingSym = nil
				bloodlinePendingSym = nil
			end

			if bloodlinePendingSym then
				v1 = v1 or {}

				for k, item2 in ipairs(fn26(3)) do
					table.insert(v1, {
						row = item2.row,
						col = item2.col,
						symbol = bloodlinePendingSym
					})
				end

				idx2._bloodlinePendingSym = nil
				idx2._uiActiveThisSpin = true
				idx2._uiSustainSpin = true
				idx2._uiTrigger = true
			end
		elseif idx2.key == "GoldenLever" then
			idx2._goldenLeverSpinCount = (tonumber(idx2._goldenLeverSpinCount or 0) or 0) + 1

			if idx2._goldenLeverSpinCount % 5 == 0 then
				v2 = {
					revealed = false,
					row = love.math.random(1, 3),
					col = love.math.random(1, 3)
				}
				idx2._uiActiveThisSpin = true
				idx2._uiSustainSpin = true
			end
		end
	end

	local v3, v4 = fn27(candidates, v1)
	local v5 = v3[1]
	local v6 = math.max(0, math.min(0.05, total))
	local v7 = fn24(waveId)

	for idx3 in fn2(waveId) do
		if idx3.key == "PurusaVerdict" and (idx3._purusaUsedWave or -1) ~= waveId then
			idx3._nextWinBoost = math.max(idx3._nextWinBoost or 0, 0.15)
			idx3._purusaUsedWave = waveId
			idx3._purusaArmJackpot = true
		end
	end

	local total2 = 0

	for idx4 in fn2(waveId) do
		if idx4._nextWinBoost and idx4._nextWinBoost > 0 then
			idx4._uiActiveThisSpin = true
			idx4._uiSustainSpin = true
			idx4._uiTrigger = true
			total2 = total2 + idx4._nextWinBoost
			idx4._nextWinBoost = nil
		end
	end

	local v8 = math.max(0, math.min(1, forceWinProb + v7 + total2))

	Constants.slot.forceWinProb = v8
	s8._appliedThisSpin = true

	local v9

	for idx5 in fn2(waveId) do
		if idx5.key == "Resonoscope" and idx5._resonoJackpotNext then
			idx5._uiActiveThisSpin = true
			idx5._uiSustainSpin = true
			idx5._resonoJackpotNext = nil

			if love.math.random() < 0.03 then
				v9 = 5
				idx5._uiTrigger = true
			end
		end
	end

	for idx6 in fn2(waveId) do
		if idx6.key == "PurusaVerdict" and idx6._purusaArmJackpot then
			idx6._uiActiveThisSpin = true
			idx6._uiSustainSpin = true

			if love.math.random() < 0.004 then
				v9 = 5
				idx6._uiTrigger = true
			end

			idx6._purusaArmJackpot = nil
		end
	end

	for idx7 in fn2(waveId) do
		if idx7.key == "OracleSigil" then
			idx7._oracleCount = math.max(0, idx7._oracleCount or 0) + 1

			if idx7._oracleCount % 6 == 0 then
				idx7._uiActiveThisSpin = true
				idx7._uiSustainSpin = true

				if love.math.random() < 0.01 then
					v9 = 5
					idx7._uiTrigger = true
				end

				idx7._oracleCount = 0
			end
		end
	end

	local v10 = false

	for idx8 in fn2(waveId) do
		if idx8.key == "ReverseShell" and idx8._forceNextWinOnce then
			idx8._uiActiveThisSpin = true
			idx8._uiSustainSpin = true
			idx8._uiTrigger = true
			v10 = true
			idx8._forceNextWinOnce = nil
		end
	end

	local function fn47(a1)
		if not a1 then
			return nil
		end

		local v22 = {}

		for k2, v in pairs(a1) do
			v22[k2] = v
		end

		return v22
	end

	local function fn48(a1, a2, a3)
		if not a1 or not a2 or not a3 or a3 <= 0 then
			return a1
		end

		local total3 = 0

		for k2, v in pairs(a1) do
			total3 = total3 + (tonumber(v or 0) or 0)
		end

		if total3 <= 1e-09 then
			return a1
		end

		local v24 = {}

		for k3, v22 in pairs(a1) do
			v24[k3] = (tonumber(v22 or 0) or 0) / total3
		end

		local v25 = v24[a2] or 0
		local v26 = math.max(0, math.min(1, v25 + a3))
		local v27 = 1 - v26
		local v28 = 1 - v25

		if v28 <= 1e-09 then
			v28 = 1
		end

		local v29 = v27 / v28
		local v30 = {}

		for k4, v23 in pairs(v24) do
			if k4 ~= a2 then
				v30[k4] = v23 * v29
			else
				v30[k4] = v26
			end
		end

		return v30
	end

	for idx9 in fn2(waveId) do
		if idx9.key == "MirageGoblet" and (idx9._mirageSpins or 0) > 0 and idx9._mirageTargetSym then
			if not s8._baseSymbolWeights then
				s8._baseSymbolWeights = fn47(Constants.slot.symbolWeights)
			end

			local v11 = fn48(s8._baseSymbolWeights, idx9._mirageTargetSym, 0.05)

			if v11 then
				Constants.slot.symbolWeights = fn47(v11)
				s8._weightsApplied = true
				idx9._uiActiveThisSpin = true
				idx9._uiSustainSpin = true
				idx9._mirageSpins = math.max(0, (idx9._mirageSpins or 0) - 1)
			end
		end
	end

	for idx10 in fn2(waveId) do
		if idx10.key == "OldCrown" and idx10._oldCrownTargetSym then
			if not s8._baseSymbolWeights then
				s8._baseSymbolWeights = fn47(Constants.slot.symbolWeights)
			end

			local v12 = fn48(Constants.slot.symbolWeights, idx10._oldCrownTargetSym, 0.05)

			if v12 then
				Constants.slot.symbolWeights = fn47(v12)
				s8._weightsApplied = true
				idx10._uiActiveThisSpin = true
				idx10._uiSustainSpin = true
			end
		end
	end

	local v13

	for idx11 in fn2(waveId) do
		if idx11.key == "SporeShroom" and idx11._sporePendingSym then
			local v14 = M.spore_shroom.kind(idx11, waveId)

			idx11._sporePendingSym, idx11._sporePendingWave = nil

			if v14 then
				if not s8._baseSymbolWeights then
					s8._baseSymbolWeights = fn47(Constants.slot.symbolWeights)
				end

				v13 = v14
				Constants.slot.symbolWeights = M.spore_shroom.bias(Constants.slot.symbolWeights, s8._baseSymbolWeights, v13, v6)
				s8._weightsApplied = true
				idx11._uiActiveThisSpin, idx11._uiSustainSpin, idx11._uiTrigger = true, true, true
			end
		end
	end

	local v15

	for idx12 in fn2(waveId) do
		if idx12.key == "BanStamp" and idx12._banStampPendingWave == waveId and idx12._banStampPendingSym then
			if not s8._baseSymbolWeights then
				s8._baseSymbolWeights = fn47(Constants.slot.symbolWeights)
			end

			v15 = idx12._banStampPendingSym
			Constants.slot.symbolWeights = fn47(fn8(Constants.slot.symbolWeights, v15))
			s8._weightsApplied = true
			idx12._banStampPendingWave = nil
			idx12._banStampPendingSym = nil
			idx12._uiActiveThisSpin = true
			idx12._uiSustainSpin = true
			idx12._uiTrigger = true
		end
	end

	local v16 = 0
	local v17 = 0

	for idx13 in fn2(waveId) do
		if opts and opts.isPaidSpin == true and idx13.key == "NutrientLeaf" and (idx13._nutrientDiscountPending or 0) > 0 then
			v17 = math.max(v17, tonumber(idx13._nutrientDiscountPending or 0) or 0)
			idx13._uiActiveThisSpin = true
			idx13._uiSustainSpin = true
			idx13._uiTrigger = true
			idx13._nutrientDiscountPending = nil
		elseif opts and opts.isPaidSpin == true and idx13.key == "RewindClock" and (idx13._rewindCostReductionPending or 0) > 0 then
			idx13._uiActiveThisSpin = true
			idx13._uiSustainSpin = true
			idx13._uiTrigger = true
			idx13._rewindCostReductionPending = nil
		end
	end

	local v18 = 1

	for idx14 in fn2(waveId) do
		if idx14.key == "X2" and idx14._x2Armed == true and idx14._x2ManualActivation == true and idx14._x2BetPaid == true then
			v18 = math.max(v18, 2)
			idx14._x2Armed = nil
			idx14._x2ManualActivation = nil
			idx14._x2BetPaid = nil
			idx14._uiActiveThisSpin = true
			idx14._uiSustainSpin = true
			idx14._uiTrigger = true
		end
	end

	local v19 = 1

	for idx15 in fn2(waveId) do
		if idx15.key == "Prosperfang" and idx15._prosperNextMul and idx15._prosperNextMul > 1 then
			v19 = math.max(v19, idx15._prosperNextMul or 1)
			idx15._prosperNextMul = nil
			idx15._uiActiveThisSpin = true
			idx15._uiSustainSpin = true
		end
	end

	local v20 = 0
	local v21

	return {
		oracleHandMirror = M.oracle_hand_mirror.getState(waveId) and {
			waveId = waveId,
			isStoneSpin = opts and opts.isStoneSpin == true
		} or nil,
		jesterCandle = M.jester_candle.getState(waveId) and {
			waveId = waveId,
			isStoneSpin = opts and opts.isStoneSpin == true
		} or nil,
		echoShell = M.echo_shell.getState(waveId) and {
			waveId = waveId,
			repeatSpin = opts and opts.isAutomaticCoreRepeat == true,
			isStoneSpin = opts and opts.isStoneSpin == true
		} or nil,
		goldTooth = M.gold_tooth.getState(waveId) and {
			waveId = waveId,
			repeatSpin = opts and opts.isAutomaticCoreRepeat == true,
			isStoneSpin = opts and opts.isStoneSpin == true
		} or nil,
		chaliceGreed = M.chalice_greed.getState(waveId) and {
			waveId = waveId,
			repeatSpin = opts and opts.isAutomaticCoreRepeat == true
		} or nil,
		hammerFate = M.hammer_fate.isArmed(waveId),
		hammerFateWaveId = waveId,
		forceWinProb = v8,
		boost = v7,
		boostOneShot = total2,
		rewardMul = v18,
		forceExactWinningLines = v9,
		allyStatMul = v19,
		forceWinOnce = v10,
		prismConvertChance = v20,
		lockedReels = v21,
		costStepReduction = v16,
		priceDiscount = v17,
		jokerChance = v6,
		forceJokerCell = v5,
		forceJokerCells = v3,
		forceCells = v4,
		sporeSymbol = v13,
		bannedSymbol = v15,
		goldenCell = v2,
		goldenMaxGrade = goldenLeverMaxGrade
	}
end

local function pickWeightedSymbol(excludeSymbol)
	excludeSymbol = math.max(0, math.min(0.05, tonumber(excludeSymbol or 0) or 0))

	if excludeSymbol > 0 and excludeSymbol > love.math.random() then
		return "Joker"
	end

	local symbolWeights = Constants and Constants.slot and Constants.slot.symbolWeights or {}
	local SYMBOLS2 = {
		"W",
		"A",
		"S",
		"M",
		"H",
		"D"
	}
	local total = 0

	for i, symbol in ipairs(SYMBOLS2) do
		total = total + math.max(0, tonumber(symbolWeights[symbol] or 0) or 0)
	end

	if total <= 0 then
		return SYMBOLS2[love.math.random(1, #SYMBOLS2)]
	end

	local roll = love.math.random() * total

	for j, symbol2 in ipairs(SYMBOLS2) do
		local v1 = math.max(0, tonumber(symbolWeights[symbol2] or 0) or 0)

		if roll < v1 then
			return symbol2
		end

		roll = roll - v1
	end

	return SYMBOLS2[#SYMBOLS2]
end

local function fn29(a1, col, excludeSymbol)
	local v1 = {}

	for i = 1, 3 do
		v1[i] = pickWeightedSymbol(excludeSymbol)
	end

	return {
		col = col,
		targetFinalSymbols = v1
	}
end

local function fn30(a1, a2)
	if type(a1) ~= "table" then
		return
	end

	local v1 = {}

	for i, item in ipairs(a1) do
		if item and item.col then
			v1[item.col] = item
		end
	end

	local function fn47(a3, a4, a5)
		a3 = math.floor(tonumber(a3 or 0) or 0)
		a4 = math.floor(tonumber(a4 or 0) or 0)

		local v2 = v1[a4]

		if a5 and a3 >= 1 and a3 <= 3 and v2 and v2.targetFinalSymbols then
			v2.targetFinalSymbols[a3] = a5
		end
	end

	for j, forceCell in ipairs(type(a2 and a2.forceCells) == "table" and a2.forceCells or {}) do
		fn47(forceCell and forceCell.row, forceCell and forceCell.col, forceCell and forceCell.symbol)
	end

	local forceJokerCells = a2 and a2.forceJokerCells

	if type(forceJokerCells) == "table" and #forceJokerCells > 0 then
		for k, forceJokerCell in ipairs(forceJokerCells) do
			fn47(forceJokerCell and forceJokerCell.row, forceJokerCell and forceJokerCell.col, "Joker")
		end
	elseif a2 and a2.forceJokerCell then
		fn47(a2.forceJokerCell.row, a2.forceJokerCell.col, "Joker")
	end
end

local function fn31(grid)
	local list = {}
	local v1
	local v2 = {}

	if not grid then
		return list, v1, v2
	end

	local v3 = {
		{
			{
				1,
				1
			},
			{
				1,
				2
			},
			{
				1,
				3
			}
		},
		{
			{
				2,
				1
			},
			{
				2,
				2
			},
			{
				2,
				3
			}
		},
		{
			{
				3,
				1
			},
			{
				3,
				2
			},
			{
				3,
				3
			}
		},
		{
			{
				1,
				1
			},
			{
				2,
				2
			},
			{
				3,
				3
			}
		},
		{
			{
				1,
				3
			},
			{
				2,
				2
			},
			{
				3,
				1
			}
		},
		{
			{
				1,
				1
			},
			{
				2,
				1
			},
			{
				3,
				1
			}
		},
		{
			{
				1,
				2
			},
			{
				2,
				2
			},
			{
				3,
				2
			}
		},
		{
			{
				1,
				3
			},
			{
				2,
				3
			},
			{
				3,
				3
			}
		}
	}

	for i, item in ipairs(v3) do
		local sA = grid[item[1][1]] and grid[item[1][1]][item[1][2]]
		local sB = grid[item[2][1]] and grid[item[2][1]][item[2][2]]
		local sC = grid[item[3][1]] and grid[item[3][1]][item[3][2]]
		local v4 = matchLineSymbols(sA, sB, sC)

		if v4 then
			table.insert(list, i)

			v2[i] = v4
			v1 = v1 or v4
		end
	end

	return list, v1, v2
end

local function fn32(grid)
	local grid2 = {}

	for i = 1, 3 do
		grid2[i] = {}

		for j = 1, 3 do
			grid2[i][j] = grid and grid[i] and grid[i][j] or nil
		end
	end

	return grid2
end

function M.isGreedyTailPending(opts)
	if math.floor(tonumber(opts and opts.spinIndexInWave or 0) or 0) ~= 3 then
		return false
	end

	local waveId = tonumber(opts and opts.waveId or 0) or 0

	fn4(waveId)

	for i in fn2(waveId) do
		if i.key == "GreedyTail" and (i._greedyTailUsedWave or -1) ~= waveId then
			return true
		end
	end

	return false
end

local function fn33(a1)
	a1._uiTrigger = nil
	a1._uiActiveThisSpin = nil
	a1._uiSustainSpin = nil
	a1._uiPulseT0 = nil
	a1._uiPulseDur = nil
end

local function fn34(a1, a2, slotMachine, a3)
	local v1, v2 = fn31(slotMachine.grid)
	local v3

	for i = 1, 8 do
		v3 = fn29(slotMachine.grid, 2, slotMachine.jokerChance)

		fn30({
			v3
		}, slotMachine)

		local v4 = true

		for j = 1, 3 do
			if v3.targetFinalSymbols[j] ~= (slotMachine.grid[j] and slotMachine.grid[j][2]) then
				v4 = false

				break
			end
		end

		if not v4 then
			break
		end
	end

	local grid = fn32(slotMachine.grid)

	for k = 1, 3 do
		grid[k][2] = v3.targetFinalSymbols[k]
	end

	local v5, v6 = fn31(grid)
	local v7 = #v5 >= #v1
	local v8 = v7 and grid or slotMachine.grid
	local v9 = v7 and v5 or v1
	local v10 = v7 and v6 or v2
	local v11 = {}

	for i2 = 1, 3 do
		v11[i2] = v8[i2] and v8[i2][2] or nil
	end

	if slotMachine.deferAnimation == true then
		return {
			key = a1.key,
			inst = a1,
			reels = {
				{
					col = 2,
					targetFinalSymbols = v11
				}
			},
			respinPhase = a3,
			firstLineCount = #v1,
			secondLineCount = #v5,
			choseSecond = v7,
			skipCoreAnimation = a3 >= 2,
			allowPostEvaluateChain = a3 >= 2
		}
	end

	if v7 then
		for i3 = 1, 3 do
			slotMachine.grid[i3][2] = v11[i3]
		end
	end

	a2.checked = true
	a2.won = #v9 > 0
	a2.winningLines = v9
	a2.symbol = v10
	a2.newWinningLines = nil
	a2.visibleWinningLines = nil
	a2.highlightActive = false
	a2.ht = 0
	a2.fxStarted = false
	a2._greedyTailApplied = true
	a2._greedyTailRespinPhase = a3
	a2._greedyTailFirstLineCount = #v1
	a2._greedyTailSecondLineCount = #v5
	a2._greedyTailChoseSecond = v7

	return true
end

function M.prepareGreedyTailOutcome(self, opts)
	if opts and opts.isStoneSpin or require("src.game.stone").isSpin(self) or require("src.game.stone").suppressesCores() then
		return nil
	end

	if not self or not self.checked or not opts or not opts.grid then
		return false
	end

	if self.won == true then
		return false
	end

	if not M.isGreedyTailPending(opts) then
		return false
	end

	local waveId = tonumber(opts.waveId or 0) or 0

	for i in fn2(waveId) do
		if i.key == "GreedyTail" and (i._greedyTailUsedWave or -1) ~= waveId then
			i._greedyTailUsedWave = waveId

			fn33(i)

			return fn34(i, self, opts, 1)
		end
	end

	return false
end

function M.prepareGreedyTailRetry(self, opts, a1)
	if opts and opts.isStoneSpin or require("src.game.stone").isSpin(self) or require("src.game.stone").suppressesCores() then
		return nil
	end

	if tonumber(a1 or 0) ~= 1 then
		return false
	end

	if not self or not self.checked or self.won == true or not opts or not opts.grid then
		return false
	end

	local waveId = tonumber(opts.waveId or 0) or 0

	fn4(waveId)

	for i in fn2(waveId) do
		if i.key == "GreedyTail" and i._greedyTailUsedWave == waveId then
			return fn34(i, self, opts, 2)
		end
	end

	return false
end

local function fn35(grid)
	local list = {}

	for i = 1, 3 do
		for j = 1, 3 do
			list[#list + 1] = tostring(grid and grid[i] and grid[i][j] or "")
		end
	end

	return table.concat(list, "|")
end

local function fn36(grid)
	if not grid or not grid[2] or not grid[2][2] then
		return {}
	end

	local candidates = {}

	for row = 1, 3 do
		for col = 1, 3 do
			if (row ~= 2 or col ~= 2) and grid[row] and grid[row][col] then
				candidates[#candidates + 1] = {
					row = row,
					col = col
				}
			end
		end
	end

	return candidates
end

local function fn37(a1, waveId, a2, grid, a3)
	if not a1 or a1.key ~= "CrookedFang" then
		return false
	end

	if require("src.game.slot").isJackpotResult(a3 or {
		checked = true
	}, nil, grid) then
		a1._crookedFangPending = nil

		return false
	end

	if not M.echo_shell.available(a1, waveId, "_crookedFangUsedWave") then
		a1._crookedFangPending = nil

		return false
	end

	local v1 = fn36(grid)

	if #v1 ~= 8 then
		a1._crookedFangPending = nil

		return false
	end

	a1._crookedFangPending = {
		waveId = waveId,
		spinKey = a2,
		signature = fn35(grid),
		candidates = v1
	}

	return true
end

function M.getCrookedFangState(a1)
	local waveId = tonumber(a1 or 0) or 0

	fn4(waveId)

	for i in fn2(waveId) do
		if i.key == "CrookedFang" then
			local crookedFangPending = i._crookedFangPending

			if crookedFangPending and crookedFangPending.waveId == waveId then
				return {
					available = true,
					active = true,
					candidates = crookedFangPending.candidates,
					spinKey = crookedFangPending.spinKey,
					instance = i
				}
			end

			return {
				available = false,
				active = true,
				used = not M.echo_shell.available(i, waveId, "_crookedFangUsedWave"),
				instance = i
			}
		end
	end

	return nil
end

function M.refreshCrookedFangPending(self, opts)
	if not self or not self.checked or self.won == true then
		return false
	end

	local waveId = tonumber(opts and opts.waveId or 0) or 0

	fn4(waveId)

	local v1 = false

	for i in fn2(waveId) do
		v1 = i.key == "CrookedFang" and fn37(i, waveId, opts and opts.spinKey or nil, opts and opts.grid, self) or v1
	end

	return v1
end

function M.followCrookedFangBoard(self, opts)
	local waveId = tonumber(opts and opts.waveId or 0) or 0

	fn4(waveId)

	local v1 = false

	for i in fn2(waveId) do
		local v2 = i.key == "CrookedFang" and i._crookedFangPending or nil

		if v2 and v2.waveId == waveId then
			v1 = true
		end
	end

	if not v1 then
		return false
	end

	if self and self.won then
		M.cancelCrookedFangPending(waveId)

		return false
	end

	return M.refreshCrookedFangPending(self, opts)
end

function M.beginCrookedFangSwap(row, col, opts)
	row = math.floor(tonumber(row or 0) or 0)
	col = math.floor(tonumber(col or 0) or 0)

	if row < 1 or row > 3 or col < 1 or col > 3 or row == 2 and col == 2 then
		return nil
	end

	local waveId = tonumber(opts and opts.waveId or 0) or 0

	fn4(waveId)

	local grid = opts and opts.grid

	if require("src.game.slot").isJackpotResult(opts and opts.result or {
		checked = true
	}, nil, grid) then
		M.cancelCrookedFangPending(waveId)

		return nil
	end

	for instance in fn2(waveId) do
		local v1 = instance.key == "CrookedFang" and instance._crookedFangPending or nil

		if v1 and v1.waveId == waveId and M.echo_shell.available(instance, waveId, "_crookedFangUsedWave") and fn35(grid) == v1.signature then
			local v2

			for i, candidate in ipairs(v1.candidates or {}) do
				if candidate.row == row and candidate.col == col then
					v2 = candidate

					break
				end
			end

			if v2 then
				M.echo_shell.record(instance, waveId, "_crookedFangUsedWave")

				instance._crookedFangPending = nil
				instance._uiTrigger = true

				fn18(instance)

				return {
					key = instance.key,
					inst = instance,
					waveId = waveId,
					spinKey = v1.spinKey,
					row = row,
					col = col,
					centerSymbol = grid[2][2],
					targetSymbol = grid[row][col],
					signature = v1.signature
				}
			end
		end
	end

	return nil
end

function M.completeCrookedFangSwap(self, a1, grid)
	if not self or self.key ~= "CrookedFang" or not grid or not grid[2] then
		return nil
	end

	if fn35(grid) ~= self.signature then
		return nil
	end

	if require("src.game.slot").isJackpotResult(a1 or {
		checked = true
	}, nil, grid) then
		return nil
	end

	local v1, v2, v3 = fn31(grid)
	local row = self.row
	local col = self.col

	grid[2][2], grid[row][col] = grid[row][col], grid[2][2]

	local v4, v5, v6 = fn31(grid)
	local list = {}

	for i, item in ipairs(v4) do
		if v3[item] ~= v6[item] then
			list[#list + 1] = item
		end
	end

	local v7 = #list > 0
	local symbol = list[1] and v6[list[1]] or nil

	a1 = a1 or {}
	a1.checked = true
	a1.won = v7
	a1.winningLines = list
	a1.newWinningLines = list
	a1.allWinningLinesAfterNudge = nil
	a1.symbol = symbol
	a1.symbolsByLine = v6
	a1._jackpot = require("src.game.slot").isJackpotResult(a1, v4, grid)
	a1.awarded = false
	a1.fxStarted = false
	a1.highlightActive = false
	a1.ht = 0
	a1.winSeq = nil
	a1.visibleWinningLines = nil
	a1._crookedFangApplied = true

	return {
		key = self.key,
		inst = self.inst,
		result = a1,
		won = v7,
		allWinningLines = v4,
		newWinningLines = list,
		symbol = symbol
	}
end

function M.cancelCrookedFangPending(waveId, a1)
	local waveId2 = tonumber(waveId or 0) or 0

	fn4(waveId2)

	for i in fn2(waveId2) do
		local v1 = i.key == "CrookedFang" and i._crookedFangPending or nil

		if v1 and v1.waveId == waveId2 and (not a1 or v1.spinKey == a1) then
			i._crookedFangPending = nil

			return true
		end
	end

	return false
end

local function fn38(newSymbol)
	return newSymbol and newSymbol ~= "Blank" and newSymbol ~= "Joker" and newSymbol ~= "J"
end

local function fn39(newSymbol)
	return fn38(newSymbol)
end

local function fn40(grid)
	if not grid then
		return nil
	end

	local candidates = {}

	for col = 1, 3 do
		local newSymbol = grid[1] and grid[1][col]
		local v1 = grid[2] and grid[2][col]
		local v2 = grid[3] and grid[3][col]

		if fn39(newSymbol) and newSymbol == v2 and v1 ~= newSymbol then
			table.insert(candidates, {
				row = 2,
				col = col,
				newSymbol = newSymbol
			})
		end
	end

	if #candidates <= 0 then
		return nil
	end

	return candidates[love.math.random(1, #candidates)]
end

function M.isCopycapPlanValid(self, grid)
	if type(self) ~= "table" or self.key ~= "Copycap" or type(grid) ~= "table" then
		return false
	end

	local col = math.floor(tonumber(self.col or 0) or 0)
	local row = math.floor(tonumber(self.row or 0) or 0)
	local newSymbol = self.newSymbol

	if col < 1 or col > 3 or row ~= 2 or not fn39(newSymbol) then
		return false
	end

	local v1 = grid[1] and grid[1][col]
	local v2 = grid[2] and grid[2][col]
	local v3 = grid[3] and grid[3][col]

	return v1 == newSymbol and v3 == newSymbol and v2 ~= newSymbol
end

function M.refreshCopycapPlan(self, grid, a1)
	if M.isCopycapPlanValid(self, grid) then
		return self
	end

	local valType = type(self) == "table" and self.inst or nil
	local v1 = tonumber(a1 or 0) or 0

	if valType and valType.key == "Copycap" and valType._copycapUsedWave == v1 then
		M.echo_shell.refund(valType, v1, "_copycapUsedWave")
	end

	local v2 = fn40(grid)

	if not valType or not v2 then
		return nil
	end

	M.echo_shell.record(valType, v1, "_copycapUsedWave")

	return {
		key = "Copycap",
		inst = valType,
		col = v2.col,
		row = v2.row,
		newSymbol = v2.newSymbol
	}
end

function M.cancelCopycapPlan(self, a1)
	local valType = type(self) == "table" and self.inst or nil
	local v1 = tonumber(a1 or 0) or 0

	if valType and valType.key == "Copycap" and valType._copycapUsedWave == v1 then
		M.echo_shell.refund(valType, v1, "_copycapUsedWave")
	end
end

local s12

local function fn41(a1, symbol, a2, a3, a4, a5)
	if not a1 or not symbol then
		return false
	end

	a1._coreExtraSpawns = a1._coreExtraSpawns or {}

	local v1 = {
		consumed = false,
		sym = symbol,
		count = math.max(1, math.floor(tonumber(a4) or 1)),
		noAbsorbEssence = a2 == true,
		sourceKey = a3
	}

	for k, v in pairs(a5 or {}) do
		v1[k] = v
	end

	table.insert(a1._coreExtraSpawns, v1)

	if a1._coreExtraSpawnPending ~= true then
		a1._coreExtraSpawnPending = true
		a1._coreExtraSpawnConsumed = false
		a1._coreExtraSpawnSym = symbol
		a1._coreExtraSpawnNoAbsorbEssence = a2 == true
	end

	return true
end

local s13 = {
	{
		{
			1,
			1
		},
		{
			1,
			2
		},
		{
			1,
			3
		}
	},
	{
		{
			2,
			1
		},
		{
			2,
			2
		},
		{
			2,
			3
		}
	},
	{
		{
			3,
			1
		},
		{
			3,
			2
		},
		{
			3,
			3
		}
	},
	{
		{
			1,
			1
		},
		{
			2,
			2
		},
		{
			3,
			3
		}
	},
	{
		{
			1,
			3
		},
		{
			2,
			2
		},
		{
			3,
			1
		}
	},
	{
		{
			1,
			1
		},
		{
			2,
			1
		},
		{
			3,
			1
		}
	},
	{
		{
			1,
			2
		},
		{
			2,
			2
		},
		{
			3,
			2
		}
	},
	{
		{
			1,
			3
		},
		{
			2,
			3
		},
		{
			3,
			3
		}
	}
}

function M.goldenLeverLineContainsCell(winningLine, cell)
	if type(cell) ~= "table" then
		return false
	end

	local row = tonumber(cell.row)
	local col = tonumber(cell.col)

	if not row or not col then
		return false
	end

	for i, item in ipairs(s13[tonumber(winningLine)] or {}) do
		if item[1] == row and item[2] == col then
			return true
		end
	end

	return false
end

local function fn42(a1, slotMachine, waveId)
	local cellEligible = require("src.game.slot").isGoldenLeverCellEligible(slotMachine and slotMachine.grid, slotMachine and slotMachine.goldenCell)

	if slotMachine and slotMachine.isNudgeWin == true or not cellEligible then
		a1._goldenLeverUpgradeLineId = nil
		a1._goldenLeverUpgradeLines = nil
		a1._goldenLeverUpgradePaid = nil
		a1._goldenLeverUpgradeFallback = nil
		a1._goldenLeverCell = nil
		a1._goldenLeverMaxGrade = nil
		a1._goldenLeverUpgradeConsumed = nil
	end

	if not cellEligible then
		return false
	end

	for i in fn2(waveId) do
		if i.key == "GoldenLever" then
			local v1
			local v2

			for j, winningLine in ipairs(a1.winningLines or {}) do
				if M.goldenLeverLineContainsCell(winningLine, slotMachine.goldenCell) then
					v1 = v1 or winningLine
					v2 = v2 or {}
					v2[winningLine] = true
				end
			end

			if v1 then
				a1._goldenLeverUpgradeLineId = v1

				if a1._goldenLeverUpgradeConsumed ~= true then
					a1._goldenLeverUpgradeLines = v2
				end

				a1._goldenLeverCell = {
					row = tonumber(slotMachine.goldenCell.row),
					col = tonumber(slotMachine.goldenCell.col)
				}
				a1._goldenLeverMaxGrade = slotMachine.goldenMaxGrade or "prism"
				i._uiTrigger = true
			end

			return a1._goldenLeverUpgradeLineId ~= nil
		end
	end

	return false
end

function M.goldenLeverClaim(self, winningLine, slotMachine)
	if not self or winningLine == nil then
		return nil
	end

	local goldenLeverUpgradePaid = self._goldenLeverUpgradePaid

	if goldenLeverUpgradePaid and goldenLeverUpgradePaid[winningLine] then
		return nil
	end

	local Slot = require("src.game.slot")
	local coreSpinMods = slotMachine and slotMachine._coreSpinMods

	if self._goldenLeverUpgradeLineId == nil and self._goldenLeverUpgradeConsumed ~= true or self._goldenLeverUpgradeFallback == true then
		local goldenCell = coreSpinMods and coreSpinMods.goldenCell

		if Slot.isGoldenLeverCellEligible(slotMachine and slotMachine.grid, goldenCell) and M.goldenLeverLineContainsCell(winningLine, goldenCell) then
			self._goldenLeverUpgradeFallback = true
			self._goldenLeverUpgradeLineId = self._goldenLeverUpgradeLineId or winningLine
			self._goldenLeverUpgradeLines = self._goldenLeverUpgradeLines or {}
			self._goldenLeverUpgradeLines[winningLine] = true
			self._goldenLeverCell = {
				row = tonumber(goldenCell.row),
				col = tonumber(goldenCell.col)
			}
			self._goldenLeverMaxGrade = coreSpinMods and coreSpinMods.goldenMaxGrade or "prism"
		end
	end

	local goldenLeverUpgradeLines = self._goldenLeverUpgradeLines
	local v1

	if not goldenLeverUpgradeLines then
		v1 = self._goldenLeverUpgradeLineId == winningLine and self._goldenLeverUpgradeConsumed ~= true
	else
		v1 = goldenLeverUpgradeLines[winningLine] == true
	end

	if not v1 then
		return nil
	end

	if not Slot.isGoldenLeverCellEligible(slotMachine and slotMachine.grid, self._goldenLeverCell) then
		return nil
	end

	self._goldenLeverUpgradeConsumed = true
	goldenLeverUpgradePaid = goldenLeverUpgradePaid or {}
	goldenLeverUpgradePaid[winningLine] = true
	self._goldenLeverUpgradePaid = goldenLeverUpgradePaid

	return self._goldenLeverMaxGrade or coreSpinMods and coreSpinMods.goldenMaxGrade or "prism"
end

function M.applyWinPostEvaluate(self, opts)
	if opts and opts.isStoneSpin or require("src.game.stone").isSpin(self) or require("src.game.stone").suppressesCores() then
		return false
	end

	if not self or self.won ~= true or not opts or not opts.grid then
		return false
	end

	local waveId = tonumber(opts.waveId or 0) or 0

	fn4(waveId)
	M.four_leaf_clover.applyWin(self, opts)

	local v1 = fn42(self, opts, waveId)

	if self._coreWinPostEvaluateApplied == true then
		return v1
	end

	self._coreWinPostEvaluateApplied = true

	for i in fn2(waveId) do
		if i.key == "GoldenLever" then
			-- block empty
		elseif i.key == "EchoLantern" then
			local symbol2 = self.symbol

			if symbol2 then
				if i._echoLanternLastWinSym == symbol2 then
					fn41(self, symbol2, false, i.key)

					i._uiTrigger = true
				end

				i._echoLanternLastWinSym = symbol2
			end
		elseif i.key == "ResonantAnvil" and M.echo_shell.available(i, waveId, "_resonantAnvilUsedWave") then
			local symbol3 = s12(self, opts.grid, 4)

			if symbol3 then
				fn41(self, symbol3, true, i.key)
				M.echo_shell.record(i, waveId, "_resonantAnvilUsedWave")

				i._uiTrigger = true
			end
		elseif i.key == "Wildcard" then
			local v2 = fn28(self, opts.grid)

			for j, symbol in ipairs(v2) do
				fn41(self, symbol, true, i.key)
			end

			if #v2 > 0 then
				i._uiTrigger = true
			end
		end
	end

	return false
end

local s14 = {
	{
		{
			1,
			1
		},
		{
			1,
			2
		},
		{
			1,
			3
		}
	},
	{
		{
			2,
			1
		},
		{
			2,
			2
		},
		{
			2,
			3
		}
	},
	{
		{
			3,
			1
		},
		{
			3,
			2
		},
		{
			3,
			3
		}
	}
}

function M.getLuckyNailCandidates(grid)
	local list = {}

	if type(grid) ~= "table" then
		return list
	end

	for i, item in ipairs(s14) do
		local candidates = {}

		for j, item2 in ipairs(item) do
			local row = item2[1]
			local col = item2[2]
			local v1 = grid[row] and grid[row][col] or nil

			if v1 and v1 ~= "Blank" and v1 ~= "Joker" and v1 ~= "J" then
				candidates[v1] = candidates[v1] or {}

				table.insert(candidates[v1], {
					row = row,
					col = col
				})
			end
		end

		for k, v in pairs(candidates) do
			if #v == 2 then
				local v2 = {
					[v[1].col] = true,
					[v[2].col] = true
				}
				local v3

				for i2, item3 in ipairs(item) do
					if not v2[item3[2]] then
						v3 = {
							row = item3[1],
							col = item3[2]
						}

						break
					end
				end

				if v3 then
					table.insert(list, {
						lineId = i,
						symbol = k,
						cells = item,
						lockedCells = v,
						rerollCell = v3,
						rerollCol = v3.col
					})
				end
			end
		end
	end

	table.sort(list, function(a, b)
		return (a.lineId or 0) < (b.lineId or 0)
	end)

	return list
end

function M.applyPostEvaluate(self, opts)
	if opts and opts.isStoneSpin or require("src.game.stone").isSpin(self) or require("src.game.stone").suppressesCores() then
		return false
	end

	if not self or not self.checked then
		return false
	end

	if not opts or not opts.grid then
		return false
	end

	local waveId = tonumber(opts.waveId or 0) or 0

	fn4(waveId)

	local v1 = M.prepareGreedyTailOutcome(self, opts)

	if v1 then
		return v1
	end

	if self.won == true then
		return M.applyWinPostEvaluate(self, opts)
	end

	for i in fn2(waveId) do
		local v2 = opts.isFirstSpin == true or opts.isFirstSpin == nil and opts.isFirstPaidSpin == true

		if i.key == "TwistedBell" and v2 and (i._twistedBellUsedWave or -1) ~= waveId then
			i._twistedBellUsedWave = waveId
			i._uiTrigger = nil
			i._uiActiveThisSpin = nil
			i._uiSustainSpin = nil
			i._uiPulseT0 = nil
			i._uiPulseDur = nil

			local v3 = {
				fn29(opts.grid, 1, opts.jokerChance),
				fn29(opts.grid, 2, opts.jokerChance),
				fn29(opts.grid, 3, opts.jokerChance)
			}

			fn30(v3, opts)

			if opts.deferAnimation == true then
				return {
					allowPostEvaluateChain = true,
					key = i.key,
					inst = i,
					reels = v3
				}
			end

			local grid = opts.grid

			for j, item in ipairs(v3) do
				local col = item.col

				for k = 1, 3 do
					grid[k] = grid[k] or {}
					grid[k][col] = item.targetFinalSymbols[k]
				end
			end

			local v4, v5 = fn31(grid)

			self.checked = true
			self.won = #v4 > 0
			self.winningLines = v4
			self.symbol = v5
			self.newWinningLines = nil
			self.visibleWinningLines = nil
			self.highlightActive = false
			self.ht = 0
			self.fxStarted = false
			self._twistedBellRerolled = true

			return true
		end
	end

	for idx in fn2(waveId) do
		if idx.key == "LuckyNail" and opts.isPlayerSpin ~= false and M.echo_shell.available(idx, waveId, "_luckyNailUsedWave") then
			local luckyNailCandidates = M.getLuckyNailCandidates(opts.grid)

			if #luckyNailCandidates > 0 then
				M.echo_shell.record(idx, waveId, "_luckyNailUsedWave")

				idx._uiTrigger = true

				return {
					key = idx.key,
					inst = idx,
					candidates = luckyNailCandidates
				}
			end
		end
	end

	for idx2 in fn2(waveId) do
		if idx2.key == "Copycap" and M.echo_shell.available(idx2, waveId, "_copycapUsedWave") then
			local v6 = fn40(opts.grid)

			if v6 then
				M.echo_shell.record(idx2, waveId, "_copycapUsedWave")

				if opts.deferAnimation == true then
					return {
						key = idx2.key,
						inst = idx2,
						col = v6.col,
						row = v6.row,
						newSymbol = v6.newSymbol
					}
				end

				opts.grid[v6.row] = opts.grid[v6.row] or {}
				opts.grid[v6.row][v6.col] = v6.newSymbol

				local v7, v8 = fn31(opts.grid)

				self.checked = true
				self.won = #v7 > 0
				self.winningLines = v7
				self.symbol = v8
				self.newWinningLines = nil
				self.visibleWinningLines = nil
				self.highlightActive = false
				self.ht = 0
				self.fxStarted = false
				self._copycapApplied = true
				idx2._uiTrigger = true

				return true
			end
		end
	end

	for idx3 in fn2(waveId) do
		local v9 = opts.isFirstSpin == true or opts.isFirstSpin == nil and opts.isFirstPaidSpin == true

		if idx3.key == "TwinCherries" and v9 and (idx3._twinCherriesUsedWave or -1) ~= waveId then
			idx3._twinCherriesUsedWave = waveId
			idx3._uiTrigger = nil
			idx3._uiActiveThisSpin = nil
			idx3._uiSustainSpin = nil
			idx3._uiPulseT0 = nil
			idx3._uiPulseDur = nil

			local v10 = {}

			for i2 = 1, 3 do
				v10[i2] = opts.grid[i2] and opts.grid[i2][1] or nil
			end

			if opts.deferAnimation == true then
				return {
					newWinsOnly = true,
					key = idx3.key,
					inst = idx3,
					reels = {
						{
							col = 3,
							targetFinalSymbols = v10
						}
					}
				}
			end

			for i3 = 1, 3 do
				opts.grid[i3] = opts.grid[i3] or {}
				opts.grid[i3][3] = v10[i3]
			end

			local v11, v12 = fn31(opts.grid)

			self.checked = true
			self.won = #v11 > 0
			self.winningLines = v11
			self.symbol = v12
			self.newWinningLines = v11
			self.visibleWinningLines = nil
			self.highlightActive = false
			self.ht = 0
			self.fxStarted = false
			self._twinCherriesApplied = true

			return true
		end
	end

	for idx4 in fn2(waveId) do
		if idx4.key == "MagicLamp" and M.echo_shell.available(idx4, waveId, "_magicLampUsedWave") then
			local v13 = M.magic_lamp.find(opts.grid, opts.goldenCell)

			if v13 then
				M.echo_shell.record(idx4, waveId, "_magicLampUsedWave")

				v13.key, v13.inst, v13.waveId = idx4.key, idx4, waveId

				return v13
			end
		end
	end

	return false
end

function M.prepareFinalOutcome(self, opts)
	if opts and opts.isStoneSpin or require("src.game.stone").isSpin(self) or require("src.game.stone").suppressesCores() then
		return false
	end

	if not self or not self.checked or self.won == true then
		return false
	end

	if self._coreFinalOutcomePrepared then
		return self._coreAutoReroll == true
	end

	self._coreFinalOutcomePrepared = true

	local waveId = tonumber(opts and opts.waveId or 0) or 0

	fn4(waveId)

	for i in fn2(waveId) do
		if i.key == "EntropySpoon" and love.math.random() < 0.1 then
			self._coreAutoReroll = true
			i._uiTrigger = true
			i._entropySustainNext = true

			return true
		end
	end

	return false
end

local s15

function M.onNudgeComplete(self, opts)
	if opts and opts.isStoneSpin or require("src.game.stone").isSpin(self) or require("src.game.stone").suppressesCores() then
		return nil
	end

	local waveId = tonumber(opts and opts.waveId or 0) or 0

	fn4(waveId)

	local v1 = self and self.won == true
	local v2 = M.greedy_pearl.apply(opts and opts.nudgeEvent, opts)
	local v3 = v2 > 0 and {
		goldGain = v2
	} or nil

	if M.golden_crest.apply(opts and opts.nudgeEvent, opts) then
		v3 = v3 or {}
		v3.preserveNudge = true
	end

	local isReboundAxisFollowup = opts and opts.isReboundAxisFollowup
	local nudgeCol = math.floor(tonumber(opts and opts.nudgeCol or 0) or 0)

	if nudgeCol >= 1 and nudgeCol <= 3 then
		for i in fn2(waveId) do
			if i.key == "ReboundAxis" and (not isReboundAxisFollowup or M.echo_shell.isTarget(i, waveId)) and M.echo_shell.available(i, waveId, "_reboundAxisUsedWave") then
				M.echo_shell.record(i, waveId, "_reboundAxisUsedWave")

				i._uiTrigger = true
				i._uiActiveThisSpin = true
				i._uiSustainSpin = true
				v3 = v3 or {}
				v3.reboundNudgeCol = nudgeCol

				break
			end
		end
	end

	if v1 then
		local waveId2 = tonumber(opts and (opts.spinWaveId or opts.waveId) or 0) or 0
		local spinKey = opts and opts.spinKey or nil

		for j in fn2(waveId) do
			if j.key == "DoubleLedger" then
				v3 = s15(j, waveId2, v3, spinKey, self)
			end
		end

		return v3
	end

	for idx in fn2(waveId) do
		if idx.key == "SpareBattery" and M.echo_shell.available(idx, waveId, "_spareBatteryUsedWave") then
			M.echo_shell.record(idx, waveId, "_spareBatteryUsedWave")

			idx._uiTrigger = true
			idx._uiActiveThisSpin = true
			idx._uiSustainSpin = true
			v3 = v3 or {}
			v3.key = v3.key or idx.key
			v3.inst = v3.inst or idx
			v3.refundNudge = true

			break
		end
	end

	return v3
end

function M.onAbsorb(opts)
	local waveId = tonumber(opts and opts.waveId or 0) or 0
	local info = opts and opts.info or nil

	fn4(waveId)

	local v1

	for i in fn2(waveId) do
		if i.key == "NutrientLeaf" and (i._nutrientWaveId or -1) ~= waveId then
			i._nutrientWaveId = waveId
			i._nutrientDiscountPending = math.max(tonumber(i._nutrientDiscountPending or 0) or 0, 0.5)
			i._uiTrigger = true
		elseif i.key == "BloodlineSeal" and (i._bloodlineUsedWave or -1) ~= waveId then
			local sym = info and info.victim and info.victim.sym

			if sym and sym ~= "Blank" and sym ~= "Joker" and sym ~= "J" then
				i._bloodlineUsedWave = waveId
				i._bloodlinePendingSym = sym
				i._uiTrigger = true
			end
		end
	end

	return v1
end

local function fn43(grid, a1)
	if not grid then
		return false
	end

	local v1 = math.max(1, math.floor(tonumber(a1 or 1) or 1))
	local v2 = {}

	for i = 1, 3 do
		for j = 1, 3 do
			local newSymbol = grid[i] and grid[i][j]

			if fn38(newSymbol) then
				local v3 = (v2[newSymbol] or 0) + 1

				if v1 <= v3 then
					return true
				end

				v2[newSymbol] = v3
			end
		end
	end

	return false
end

local function fn44(grid, newSymbol)
	if not grid or not fn38(newSymbol) then
		return 0
	end

	local count = 0

	for i = 1, 3 do
		for j = 1, 3 do
			if grid[i] and grid[i][j] == newSymbol then
				count = count + 1
			end
		end
	end

	return count
end

function s12(a1, grid, a2)
	if not grid then
		return nil
	end

	local v1 = math.max(1, math.floor(tonumber(a2 or 1) or 1))
	local list = {}
	local seen = {}

	local function fn47(newSymbol)
		if fn38(newSymbol) and not seen[newSymbol] then
			seen[newSymbol] = true

			table.insert(list, newSymbol)
		end
	end

	fn47(a1 and a1.symbol)

	if a1 and a1.winningLines and type(a1.winningLines) == "table" then
		local v2 = {
			{
				{
					1,
					1
				},
				{
					1,
					2
				},
				{
					1,
					3
				}
			},
			{
				{
					2,
					1
				},
				{
					2,
					2
				},
				{
					2,
					3
				}
			},
			{
				{
					3,
					1
				},
				{
					3,
					2
				},
				{
					3,
					3
				}
			},
			{
				{
					1,
					1
				},
				{
					2,
					2
				},
				{
					3,
					3
				}
			},
			{
				{
					1,
					3
				},
				{
					2,
					2
				},
				{
					3,
					1
				}
			},
			{
				{
					1,
					1
				},
				{
					2,
					1
				},
				{
					3,
					1
				}
			},
			{
				{
					1,
					2
				},
				{
					2,
					2
				},
				{
					3,
					2
				}
			},
			{
				{
					1,
					3
				},
				{
					2,
					3
				},
				{
					3,
					3
				}
			}
		}

		for i, winningLine in ipairs(a1.winningLines) do
			local v3 = v2[winningLine]

			if v3 then
				local sA = grid[v3[1][1]] and grid[v3[1][1]][v3[1][2]]
				local sB = grid[v3[2][1]] and grid[v3[2][1]][v3[2][2]]
				local sC = grid[v3[3][1]] and grid[v3[3][1]][v3[3][2]]

				fn47(matchLineSymbols(sA, sB, sC))
			end
		end
	end

	for j, item in ipairs(list) do
		if v1 <= fn44(grid, item) then
			return item
		end
	end

	return nil
end

local function fn45(a1)
	if not a1 or not a1.winningLines or type(a1.winningLines) ~= "table" then
		return 0
	end

	local count = 0

	for i in ipairs(a1.winningLines) do
		count = count + 1
	end

	return count
end

local function fn46(a1, a2, slotMachine, waveId, a3)
	if not a1 or a1.key ~= "MultiEchoMirror" then
		return a3
	end

	if not (a2 and a2.checked and a2.won == true) and fn45(a2) == 0 and fn43(slotMachine and slotMachine.grid, 4) and M.echo_shell.available(a1, waveId, "_multiEchoUsedWave") then
		M.echo_shell.record(a1, waveId, "_multiEchoUsedWave")

		a1._uiTrigger = true
		a3 = a3 or {}
		a3.essence = math.max(tonumber(a3.essence or 0) or 0, 1)
	end

	return a3
end

function M.onVisibleSpinLoss(self, opts)
	if opts and opts.isStoneSpin or require("src.game.stone").isSpin(self) or require("src.game.stone").suppressesCores() then
		return nil
	end

	if not self or not self.checked or self.won == true then
		return nil
	end

	local waveId = tonumber(opts and opts.waveId or 0) or 0

	fn4(waveId)

	local v1

	for i in fn2(waveId) do
		v1 = fn46(i, self, opts, waveId, v1)

		if i.key == "ResonoscopeChain" then
			local count = 0

			for j in ipairs(type(self.winningLines) == "table" and self.winningLines or {}) do
				count = count + 1
			end

			if count == 0 then
				local spinKey = opts and opts.spinKey or nil
				local resonoscopeNudgePreview = i._resonoscopeNudgePreview

				if not spinKey or not resonoscopeNudgePreview or resonoscopeNudgePreview.spinKey ~= spinKey then
					local roll = love.math.random(1, 3)

					resonoscopeNudgePreview = {
						col = roll,
						symbol = M.jester_candle.incoming(roll, waveId) or pickWeightedSymbol(0),
						spinKey = spinKey
					}
					i._resonoscopeNudgePreview = resonoscopeNudgePreview
					i._uiTrigger = true
				end

				v1 = v1 or {}
				v1.nudgePreview = {
					col = resonoscopeNudgePreview.col,
					symbol = M.jester_candle.incoming(resonoscopeNudgePreview.col, waveId) or resonoscopeNudgePreview.symbol
				}
			end
		end

		if i.key == "CrookedFang" then
			fn37(i, waveId, opts and opts.spinKey or nil, opts and opts.grid, self)
		end
	end

	return v1
end

function s15(a1, a2, a3, a4, a5)
	if not a1 then
		return a3
	end

	local v1 = a4 ~= nil and tostring(a4) or "wave:" .. tostring(a2)

	if a1._doubleLedgerLastSpinKey == v1 then
		return a3
	end

	local list = {}
	local seen = {}

	for i, winningLine in ipairs(a5 and a5.winningLines or {}) do
		local v2 = math.floor(tonumber(winningLine or 0) or 0)

		if v2 >= 1 and v2 <= 8 and not seen[v2] then
			seen[v2] = true

			table.insert(list, v2)
		end
	end

	if #list == 0 then
		return a3
	end

	a1._doubleLedgerLastSpinKey = v1
	a1._uiTrigger = true
	a1._uiActiveThisSpin = true
	a1._uiSustainSpin = true
	a3 = a3 or {}
	a3.doubleLedgerCascade = {
		lineId = list[1],
		lineIds = list,
		spinKey = a4
	}

	return a3
end

function M.finishSpinModifiers()
	if s8._appliedThisSpin then
		local v1 = s8._baseForceProb ~= nil and s8._baseForceProb or Constants and Constants.slot and Constants.slot.forceWinProb or 0

		Constants.slot.forceWinProb = v1
		s8._appliedThisSpin = nil
	end

	if s8._weightsApplied and s8._baseSymbolWeights then
		Constants.slot.symbolWeights = s8._baseSymbolWeights
		s8._weightsApplied = false
	end

	return true
end

function M.onSpinResult(self, opts)
	if opts and opts.isStoneSpin or require("src.game.stone").isSpin(self) or require("src.game.stone").suppressesCores() then
		return nil
	end

	M.finishSpinModifiers()

	local waveId = opts and tonumber(opts.waveId or 0) or 0

	fn4(waveId)

	local v1 = self and self.checked and self.won == true
	local v2

	for i in fn2(waveId) do
		if i.key == "Firstflag" then
			local waveId2 = opts and tonumber(opts.waveId or 0) or 0

			if v1 then
				-- block empty
			elseif (i._firstFailWaveUsed or -1) ~= waveId2 then
				i._nextWinBoost = math.max(i._nextWinBoost or 0, 0.25)
				i._firstFailWaveUsed = waveId2
			end
		elseif i.key == "Rushtrail" then
			if not v1 then
				i._rushWins = 0
			else
				i._rushWins = (i._rushWins or 0) + 1

				local v3 = 0.06 * math.min(i._rushWins or 0, 5)

				i._nextWinBoost = math.max(i._nextWinBoost or 0, v3)
			end
		elseif i.key == "MultiEchoMirror" then
			v2 = fn46(i, self, opts, waveId, v2)
		elseif i.key == "DoubleLedger" then
			if v1 then
				v2 = s15(i, waveId, v2, opts and opts.spinKey, self)
			end
		elseif i.key == "RewindClock" then
			if not v1 then
				i._rewindCostReductionPending = 25
			end
		elseif i.key == "MirageGoblet" then
			local v4 = false

			if self and self.winningLines and type(self.winningLines) == "table" then
				local seen = {}

				for j, winningLine in ipairs(self.winningLines) do
					seen[winningLine] = true
				end

				v4 = seen[1] and seen[2] and seen[3] and seen[4] and seen[5]
			end

			if v4 then
				local symbol = self and self.symbol

				if not symbol and opts and opts.grid and self and self.winningLines then
					local v5 = {
						{
							{
								1,
								1
							},
							{
								1,
								2
							},
							{
								1,
								3
							}
						},
						{
							{
								2,
								1
							},
							{
								2,
								2
							},
							{
								2,
								3
							}
						},
						{
							{
								3,
								1
							},
							{
								3,
								2
							},
							{
								3,
								3
							}
						},
						{
							{
								1,
								1
							},
							{
								2,
								2
							},
							{
								3,
								3
							}
						},
						{
							{
								1,
								3
							},
							{
								2,
								2
							},
							{
								3,
								1
							}
						},
						{
							{
								1,
								1
							},
							{
								2,
								1
							},
							{
								3,
								1
							}
						},
						{
							{
								1,
								2
							},
							{
								2,
								2
							},
							{
								3,
								2
							}
						},
						{
							{
								1,
								3
							},
							{
								2,
								3
							},
							{
								3,
								3
							}
						}
					}
					local winningLines = self.winningLines[1]
					local v6 = winningLines and v5[winningLines]

					if v6 then
						local grid = opts.grid[v6[1][1]][v6[1][2]]
						local grid2 = opts.grid[v6[2][1]][v6[2][2]]
						local grid3 = opts.grid[v6[3][1]][v6[3][2]]

						symbol = matchLineSymbols(grid, grid2, grid3) or symbol
					end
				end

				if symbol then
					i._mirageTargetSym = symbol
					i._mirageSpins = 3
				end
			end
		elseif i.key == "Resonoscope" then
			if self and self.winningLines and type(self.winningLines) == "table" and opts and opts.grid then
				local waveId3 = opts and tonumber(opts.waveId or 0) or 0

				if (i._resonoUsedWave or -1) ~= waveId3 then
					local v7 = {
						{
							{
								1,
								1
							},
							{
								1,
								2
							},
							{
								1,
								3
							}
						},
						{
							{
								2,
								1
							},
							{
								2,
								2
							},
							{
								2,
								3
							}
						},
						{
							{
								3,
								1
							},
							{
								3,
								2
							},
							{
								3,
								3
							}
						},
						{
							{
								1,
								1
							},
							{
								2,
								2
							},
							{
								3,
								3
							}
						},
						{
							{
								1,
								3
							},
							{
								2,
								2
							},
							{
								3,
								1
							}
						},
						{
							{
								1,
								1
							},
							{
								2,
								1
							},
							{
								3,
								1
							}
						},
						{
							{
								1,
								2
							},
							{
								2,
								2
							},
							{
								3,
								2
							}
						},
						{
							{
								1,
								3
							},
							{
								2,
								3
							},
							{
								3,
								3
							}
						}
					}
					local v8 = {}

					for k, winningLine2 in ipairs(self.winningLines) do
						local v9 = v7[winningLine2]

						if v9 then
							local grid4 = opts.grid[v9[1][1]][v9[1][2]]
							local grid5 = opts.grid[v9[2][1]][v9[2][2]]
							local grid6 = opts.grid[v9[3][1]][v9[3][2]]
							local v10 = matchLineSymbols(grid4, grid5, grid6)

							if v10 then
								v8[v10] = (v8[v10] or 0) + 1
							end
						end
					end

					local v11 = false

					for k2, v in pairs(v8) do
						if v >= 3 then
							v11 = true

							break
						end
					end

					if v11 then
						i._resonoJackpotNext = true
						i._resonoUsedWave = waveId3
					end
				end
			end
		elseif i.key == "Prosperfang" then
			if not v1 then
				i._pfWins = 0
			else
				i._pfWins = (i._pfWins or 0) + 1

				if i._pfWins >= 3 then
					i._prosperNextMul = math.max(i._prosperNextMul or 0, 1.1)
					i._pfWins = 0
				end
			end
		elseif i.key == "ReverseShell" then
			if v1 then
				i._rsFails = 0
			else
				i._rsFails = (i._rsFails or 0) + 1

				if i._rsFails >= 3 then
					i._forceNextWinOnce = true
					i._rsFails = 0
				end
			end
		elseif i.key == "EntropySpoon" and not v1 and not self._coreFinalOutcomePrepared and love.math.random() < 0.1 then
			self._coreAutoReroll = true
			i._uiTrigger = true
			i._entropySustainNext = true
		end
	end

	fn25()

	return v2
end

function M.remove(self)
	local v1 = self

	if type(self) == "table" then
		v1 = self.key or self.id
	end

	if type(v1) ~= "string" then
		return false
	end

	local v2 = tonumber(v1) and string.format("%02d", tonumber(v1)) or v1

	for i = #s8.active, 1, -1 do
		local active = s8.active[i]
		local id = active and (active.key or active.def and (active.def.key or active.def.id))
		local id2 = active and active.def and active.def.id

		if id == v1 or id2 == v1 or id2 == v2 then
			if active.key == "OldCrown" and s8._weightsApplied then
				M.finishSpinModifiers()
			end

			active._oldCrownTargetSym = nil

			M.echo_shell.targetRemoved(active.key)
			table.remove(s8.active, i)

			if active.key == "EchoShell" then
				M.mercContractRelease()
			end

			return true
		end
	end

	return false
end

function M.getIds()
	local v1 = {}

	for i, item in ipairs(s7) do
		v1[i] = item.id or item.key
	end

	table.sort(v1, function(a, b)
		local v2 = tonumber(a)
		local v3 = tonumber(b)

		if v2 and v3 then
			return v2 < v3
		end

		return tostring(a) < tostring(b)
	end)

	return v1
end

function M.getById(a1)
	if not a1 then
		return nil
	end

	local v1 = tostring(a1)

	if tonumber(v1) then
		v1 = string.format("%02d", tonumber(v1))
	end

	for i, item in ipairs(s7) do
		if item.id == v1 or item.key == v1 then
			return item
		end
	end

	return nil
end

function M.reset()
	M.finishSpinModifiers()

	s8.active = {}
	s8._baseForceProb = nil
	s8._baseSymbolWeights = nil
	s8._weightsApplied = false
end

local s16
local s17 = {}
local s18 = {
	{
		{
			1,
			1
		},
		{
			1,
			2
		},
		{
			1,
			3
		}
	},
	{
		{
			2,
			1
		},
		{
			2,
			2
		},
		{
			2,
			3
		}
	},
	{
		{
			3,
			1
		},
		{
			3,
			2
		},
		{
			3,
			3
		}
	},
	{
		{
			1,
			1
		},
		{
			2,
			2
		},
		{
			3,
			3
		}
	},
	{
		{
			1,
			3
		},
		{
			2,
			2
		},
		{
			3,
			1
		}
	},
	{
		{
			1,
			1
		},
		{
			2,
			1
		},
		{
			3,
			1
		}
	},
	{
		{
			1,
			2
		},
		{
			2,
			2
		},
		{
			3,
			2
		}
	},
	{
		{
			1,
			3
		},
		{
			2,
			3
		},
		{
			3,
			3
		}
	}
}
local s19 = {
	H = true,
	S = true,
	A = true,
	W = true,
	M = true,
	Joker = true,
	J = true,
	D = true
}

s17.TIMING = {
	knockAmp = 0.18,
	knockDur = 0.24,
	slide = 0.1,
	anticRows = 0.05,
	antic = 0.1,
	lead = 0.78
}

function s17.find(grid, cell)
	for i = 1, 3 do
		for j = 1, 3 do
			if not s19[grid and grid[i] and grid[i][j]] then
				return nil
			end
		end
	end

	if #fn31(grid) > 0 then
		return nil
	end

	local v1

	for col = 1, 3 do
		for k, item in ipairs({
			1,
			-1
		}) do
			local v2 = item == 1 and 3 or 1
			local v3 = item == 1 and 1 or 3
			local v4 = grid[v2][col]
			local v5 = cell and tonumber(cell.col) == col and tonumber(cell.row) == v2

			if v4 ~= "Joker" and v4 ~= "J" and not v5 then
				local grid2 = fn32(grid)

				grid2[v3][col] = "Blank"

				for i2 = 1, 3 do
					local v6 = i2 + item

					if v6 >= 1 and v6 <= 3 then
						grid2[v6][col] = grid[i2][col]
					end
				end

				local list = {}

				for i3, item2 in ipairs(fn31(grid2)) do
					local v7 = false

					for i4, item3 in ipairs(s18[item2]) do
						if item3[1] == v3 and item3[2] == col then
							v7 = true

							break
						end
					end

					if not v7 then
						list[#list + 1] = item2
					end
				end

				if #list > 0 and (not v1 or #list > v1.guaranteedCount) then
					v1 = {
						col = col,
						direction = item,
						guaranteedLines = list,
						guaranteedCount = #list,
						sourceGrid = fn32(grid)
					}
				end
			end
		end
	end

	return v1
end

function s17.cancel(opts)
	local inst = opts and opts.inst

	if inst then
		require("src.game.cores").echo_shell.refund(inst, opts.waveId, "_magicLampUsedWave")
	end
end

local s20 = s17

M.magic_lamp = s20

local s21
local s22 = {
	getState = function(a1)
		local waveId = tonumber(a1 or 0) or 0

		fn4(waveId)

		for i in fn2(waveId) do
			if i.key == "TricksterCube" then
				return {
					available = require("src.game.cores").echo_shell.available(i, waveId, "_tricksterCubeUsedWave"),
					instance = i
				}
			end
		end
	end,
	regions = function(rect)
		local candidates = {}

		if not rect then
			return candidates
		end

		for row = 1, 2 do
			for col = 1, 2 do
				candidates[#candidates + 1] = {
					row = row,
					col = col,
					x = rect.x + (col - 1) * rect.w / 2,
					y = rect.y + (row - 1) * rect.h / 2,
					w = rect.w / 2,
					h = rect.h / 2
				}
			end
		end

		return candidates
	end
}

function s22.pick(a1, a2, a3)
	for i, region in ipairs(s22.regions(a1)) do
		if a2 and a3 and a2 >= region.x and a2 < region.x + region.w and a3 >= region.y and a3 < region.y + region.h then
			return region
		end
	end
end

function s22.plan(grid, row, col)
	row, col = tonumber(row), tonumber(col)

	if not row or not col or row ~= math.floor(row) or col ~= math.floor(col) or not (row >= 1) or not (row <= 2) or not (col >= 1) or not (col <= 2) then
		return nil
	end

	local v1 = {}
	local grid2 = {}

	for i = 1, 3 do
		if type(grid and grid[i]) ~= "table" then
			return nil
		end

		v1[i], grid2[i] = {}, {}

		for j = 1, 3 do
			if not grid[i][j] then
				return nil
			end

			v1[i][j], grid2[i][j] = grid[i][j], {
				i,
				j
			}
		end
	end

	for k = 0, 1 do
		for i2 = 0, 1 do
			local v2 = row + i2
			local v3 = col + 1 - k

			v1[v2][v3], grid2[v2][v3] = grid[row + k][col + i2], {
				row + k,
				col + i2
			}
		end
	end

	return {
		row = row,
		col = col,
		finalGrid = v1,
		sources = grid2
	}
end

function s22.winRewards(self, opts)
	if not self or not self.won then
		return nil
	end

	local waveId = tonumber(opts and opts.waveId or 0) or 0
	local v1

	for i in fn2(waveId) do
		if i.key == "DoubleLedger" then
			v1 = s15(i, waveId, v1, opts and opts.spinKey, self)
		end
	end

	return v1
end

function s22.use(slotMachine, row, col, a1)
	local state = s22.getState(a1)

	if not state or not state.available or not slotMachine or not slotMachine.canRotateTricksterCube or not slotMachine:canRotateTricksterCube() or not s22.plan(slotMachine.grid, row, col) then
		return nil
	end

	local instance = state.instance

	require("src.game.cores").echo_shell.record(instance, tonumber(a1 or 0) or 0, "_tricksterCubeUsedWave")

	local v1 = slotMachine:rotateTricksterCube(row, col)

	if not v1 then
		require("src.game.cores").echo_shell.refund(instance, tonumber(a1 or 0) or 0, "_tricksterCubeUsedWave")

		return nil
	end

	instance._uiTrigger = true

	fn18(instance)

	return v1
end

local s23 = s22

M.trickster_cube = s23

local s24
local s25 = {
	getState = function(a1)
		local waveId = tonumber(a1 or 0) or 0

		fn4(waveId)

		for i in fn2(waveId) do
			if i.key == "FourLeafClover" then
				if i._cloverWave ~= waveId then
					local cloverIndex = tonumber(i._cloverIndex)
					local list = {}

					for j = 1, 9 do
						if j ~= cloverIndex then
							list[#list + 1] = j
						end
					end

					i._cloverIndex = list[love.math.random(#list)]
					i._cloverWave, i._cloverUsedWave, i._cloverClosedWave = waveId
				end

				local cloverIndex2 = math.max(1, math.min(9, math.floor(tonumber(i._cloverIndex) or 1)))
				local echoShellAvailable = require("src.game.cores").echo_shell.available(i, waveId, "_cloverUsedWave") and i._cloverClosedWave ~= waveId

				return {
					instance = i,
					available = echoShellAvailable,
					cell = echoShellAvailable and {
						row = math.floor((cloverIndex2 - 1) / 3) + 1,
						col = (cloverIndex2 - 1) % 3 + 1
					} or nil
				}
			end
		end
	end
}

function s25.getCell(a1)
	local state = s25.getState(a1)

	return state and state.cell or nil
end

function s25.closeWave(waveId)
	local state = s25.getState(waveId)

	if state then
		state.instance._cloverClosedWave = tonumber(waveId or 0) or 0
	end
end

function s25.applyWin(self, opts)
	if not self or not self.won or not opts or not opts.grid then
		return false
	end

	local waveId = tonumber(opts.waveId or 0) or 0
	local state = s25.getState(waveId)

	if not state or not state.available then
		return false
	end

	for i, newWinningLine in ipairs(self.newWinningLines or self.winningLines or {}) do
		local v1 = tonumber(newWinningLine)
		local v2 = s13[v1]

		if v2 and state.cell and s25.containsCell(v2, state.cell) then
			local symbolsByLine = self.symbolsByLine and self.symbolsByLine[v1]

			if not symbolsByLine then
				local v3, v4, v5 = unpack(v2)

				symbolsByLine = matchLineSymbols(opts.grid[v3[1]][v3[2]], opts.grid[v4[1]][v4[2]], opts.grid[v5[1]][v5[2]])
			end

			if symbolsByLine then
				fn41(self, symbolsByLine, false, "FourLeafClover", 2, {
					expandedReward = true,
					ordinaryGradeRoll = true,
					lineId = v1
				})

				self._cloverCell = {
					row = state.cell.row,
					col = state.cell.col
				}

				require("src.game.cores").echo_shell.record(state.instance, waveId, "_cloverUsedWave")

				state.instance._uiTrigger, state.instance._uiActiveThisSpin = true, true

				fn18(state.instance)

				return true
			end
		end
	end

	return false
end

function s25.containsCell(a1, cell)
	for i, item in ipairs(a1) do
		if item[1] == cell.row and item[2] == cell.col then
			return true
		end
	end

	return false
end

local s26 = s25

M.four_leaf_clover = s26

local s27
local s28 = {
	isEquipped = function(a1)
		local waveId = tonumber(a1 or 0) or 0

		fn4(waveId)

		for i in fn2(waveId) do
			if i.key == "ReverseAxis" then
				return true, i
			end
		end

		return false, nil
	end
}

function s28.noteUse(a1)
	local v1, instance = s28.isEquipped(a1)

	if not v1 then
		return false
	end

	instance._uiTrigger, instance._uiActiveThisSpin = true, true

	fn18(instance)

	return true
end

local s29 = s28

M.reverse_axis = s29

local s30
local s31 = {
	canOffer = function()
		local unitGrades = Constants.unitGrades or {}

		for i, item in ipairs(unitGrades.order or {}) do
			if item ~= "normal" and (tonumber((unitGrades.probabilities or {})[item]) or 0) > 0 then
				return true
			end
		end

		return false
	end,
	chooseGrade = function(a1, a2, a3, a4)
		local v1 = 1
		local v2 = 1

		for i, item in ipairs(Constants.unitGrades.order or {}) do
			if item == a1 then
				v1 = i
			end

			if item == a3 then
				v2 = i
			end
		end

		if v1 < v2 then
			return a3, a4
		end

		return a1, a2
	end,
	claim = function(a1, a2, a3, a4, a5, a6)
		if not a1 or not a1.won or a1.stonePack or not a4 or not s9[a3] or a6 and a6.grade then
			return false
		end

		local v1

		for i, newWinningLine in ipairs(a1.newWinningLines or a1.winningLines or {}) do
			local v2 = false
			local v3 = false

			for j, item in ipairs(s13[tonumber(newWinningLine)] or {}) do
				local v4 = a4[item[1]] and a4[item[1]][item[2]]

				v2 = v2 or v4 == "Joker" or v4 == "J"
				v3 = v3 or s9[v4] == true
			end

			if v2 and v3 then
				v1 = tonumber(newWinningLine)

				break
			end
		end

		if not v1 or v1 ~= tonumber(a2) then
			return false
		end

		local waveId = tonumber(a5 or 0) or 0

		fn4(waveId)

		for instance in fn2(waveId) do
			if instance.key == "JokerGrin" then
				if not require("src.game.cores").echo_shell.available(instance, waveId, "_jokerGrinUsedWave") then
					return false
				end

				require("src.game.cores").echo_shell.record(instance, waveId, "_jokerGrinUsedWave")

				instance._uiTrigger, instance._uiActiveThisSpin = true, true

				fn18(instance)

				return true
			end
		end

		return false
	end,
	getInstance = function(a1)
		for i in fn2(tonumber(a1 or 0) or 0) do
			if i.key == "JokerGrin" then
				return i
			end
		end

		return nil
	end
}

M.joker_grin = s31

local s32
local s33 = {
	getState = function(a1)
		local waveId = tonumber(a1 or 0) or 0

		fn4(waveId)

		for i in fn2(waveId) do
			if i.key == "GoldTooth" then
				if i._goldToothWave ~= waveId then
					i._goldToothWave, i._goldToothUsedWave, i._goldToothClosedWave = waveId
					i._goldToothPendingWave, i._goldToothSpin = nil
				end

				return {
					instance = i,
					spin = i._goldToothSpin,
					pending = i._goldToothPendingWave == waveId and i._goldToothClosedWave ~= waveId
				}
			end
		end
	end
}

function s33.beginSpin(opts)
	local waveId = tonumber(opts and opts.waveId or 0) or 0
	local state = s33.getState(waveId)

	if not state or opts and opts.isStoneSpin or state.instance._goldToothClosedWave == waveId then
		return nil
	end

	if opts and opts.repeatSpin and state.spin then
		return state.spin.key
	end

	local instance = state.instance

	instance._goldToothSerial = (tonumber(instance._goldToothSerial) or 0) + 1

	local goldToothSerial = tostring(waveId) .. ":" .. tostring(instance._goldToothSerial)

	instance._goldToothSpin = {
		won = false,
		key = goldToothSerial
	}

	return goldToothSerial
end

function s33.noteWin(self, a1, a2, a3)
	if not self or not self.checked or not self.won or self.stonePack or not (#(self.newWinningLines or self.winningLines or {}) > 0) then
		return false
	end

	local state = s33.getState(a1)

	if not state or not state.spin or state.spin.won or a2 and a2 ~= state.spin.key then
		return false
	end

	local v1 = tonumber(a1 or 0) or 0
	local instance = state.instance

	if instance._goldToothClosedWave == v1 or instance._goldToothUsedWave == v1 then
		return false
	end

	state.spin.won, instance._goldToothUsedWave = true, v1

	if (tonumber(a3) or 0) > 0 then
		instance._goldToothPendingWave = v1
		instance._uiTrigger, instance._uiActiveThisSpin = true, true

		fn18(instance)
	end

	return true
end

function s33.hasPending(a1, a2)
	local state = s33.getState(a1)

	if state and a2 ~= nil and (tonumber(a2) or 0) <= 0 then
		state.instance._goldToothPendingWave = nil

		return false
	end

	return state and state.pending or false
end

function s33.consume(a1, a2)
	if not s33.hasPending(a1, a2) then
		return false
	end

	local state = s33.getState(a1)

	state.instance._goldToothPendingWave = nil

	fn18(state.instance)

	return true
end

function s33.closeWave(waveId)
	local state = s33.getState(waveId)

	if state then
		state.instance._goldToothPendingWave, state.instance._goldToothSpin = nil
		state.instance._goldToothClosedWave = tonumber(waveId or 0) or 0
	end
end

local s34 = s33

M.gold_tooth = s34

local s35
local now = {
	getState = function(a1)
		local waveId = tonumber(a1 or 0) or 0

		fn4(waveId)

		for i in fn2(waveId) do
			if i.key == "ChaliceGreed" then
				if i._chaliceGreedWave ~= waveId then
					i._chaliceGreedWave, i._chaliceGreedBank = waveId, 0
					i._chaliceGreedSpin, i._chaliceGreedCashedWave = nil
					i._uiChaliceAmountFx = nil
				end

				i._chaliceGreedBank = math.max(0, math.min(300, math.floor(tonumber(i._chaliceGreedBank) or 0)))

				local chaliceGreedSpin = i._chaliceGreedSpin
				local won = chaliceGreedSpin and chaliceGreedSpin.checked and not chaliceGreedSpin.won and 0 or i._chaliceGreedBank

				return {
					instance = i,
					amount = won,
					spin = chaliceGreedSpin,
					cashedOut = i._chaliceGreedCashedWave == waveId
				}
			end
		end
	end,
	animateAmount = function(a1, a2, a3, a4)
		if a2 == a3 then
			return
		end

		a1._uiChaliceAmountFx = require("src.ui.effects").savings_amount.begin(a2, a3, love.timer.getTime(), a4, a1._uiChaliceAmountFx)
	end
}

function now.getSavedAmount(a1, a2)
	local state = now.getState(a2)

	return state and state.instance == a1 and state.amount or 0
end

function now.finishSpin(waveId)
	local state = now.getState(waveId)

	if not state then
		return false
	end

	if state.spin and not state.spin.won then
		state.instance._chaliceGreedBank = 0
	end

	state.instance._chaliceGreedSpin = nil

	return true
end

function now.beginSpin(opts)
	local waveId = tonumber(opts and opts.waveId or 0) or 0
	local state = now.getState(waveId)

	if not state or state.cashedOut then
		return nil
	end

	if opts and opts.repeatSpin and state.spin then
		return state.spin.key
	end

	now.finishSpin(waveId)

	local instance = state.instance

	instance._chaliceGreedSerial = (tonumber(instance._chaliceGreedSerial) or 0) + 1

	local chaliceGreedSerial = tostring(waveId) .. ":" .. tostring(instance._chaliceGreedSerial)

	instance._chaliceGreedSpin = {
		checked = false,
		won = false,
		key = chaliceGreedSerial
	}

	return chaliceGreedSerial
end

function now.noteWin(self, a1, a2)
	if not self or not self.checked or not self.won or not (#(self.newWinningLines or self.winningLines or {}) > 0) then
		return false
	end

	local state = now.getState(a1)

	if not state or state.cashedOut or not state.spin or state.spin.won or a2 and a2 ~= state.spin.key then
		return false
	end

	state.spin.checked, state.spin.won = true, true
	state.instance._chaliceGreedBank = math.min(300, state.instance._chaliceGreedBank + 100)

	now.animateAmount(state.instance, state.amount, state.instance._chaliceGreedBank, "save")

	state.instance._uiTrigger, state.instance._uiActiveThisSpin = true, true

	return true
end

function now.noteOutcome(self, a1, a2)
	if not self or not self.checked then
		return false
	end

	if self.won and #(self.newWinningLines or self.winningLines or {}) > 0 then
		return now.noteWin(self, a1, a2)
	end

	local state = now.getState(a1)

	if not state or state.cashedOut or not state.spin or a2 and a2 ~= state.spin.key then
		return false
	end

	state.spin.checked = true

	now.animateAmount(state.instance, state.amount, now.getState(a1).amount, "cancel")

	return true
end

function now.cashOut(waveId)
	local state = now.getState(waveId)

	if not state or state.cashedOut then
		return 0
	end

	now.finishSpin(waveId)

	local instance = state.instance
	local chaliceGreedBank = instance._chaliceGreedBank

	instance._chaliceGreedBank, instance._chaliceGreedCashedWave = 0, tonumber(waveId or 0) or 0

	now.animateAmount(instance, state.amount, 0, "payout")

	return chaliceGreedBank
end

local s36 = now

M.chalice_greed = s36

local s37
local s38 = {
	getState = function(a1)
		local waveId = tonumber(a1 or 0) or 0

		fn4(waveId)

		for i in fn2(waveId) do
			if i.key == "WitchTorch" then
				return {
					instance = i,
					available = (i._witchTorchUsedWave or -1) ~= waveId
				}
			end
		end
	end
}

function s38.queue(self, a1, a2)
	local state = s38.getState(a2)

	if not state or not state.available or not self or not self.queueWitchTorchReroll or not self:queueWitchTorchReroll(a1, a2) then
		return false
	end

	state.instance._witchTorchUsedWave = tonumber(a2 or 0) or 0
	state.instance._uiTrigger = true
	state.instance._uiActiveThisSpin = true
	state.instance._uiSustainSpin = true

	return true
end

function s38.pulse(a1)
	local state = s38.getState(a1)

	if state then
		fn18(state.instance)
	end
end

local s39 = s38

M.witch_torch = s39

local s40
local s41 = {
	REEL = {
		stopSfxVolumeMul = 1.25,
		stopSfxPitch = 1.2,
		impactAmp = 0.34,
		impactDur = 0.24,
		settleTime = 0.11,
		accelTime = 0.12,
		vmax = 8
	},
	refreshPassed = function(a1, a2)
		if type(a1) ~= "table" or not a1.hammerFate or type(a1.hammerRoll) ~= "function" or type(a1.strip) ~= "table" or not a1.stripLen or not a1.stripStart then
			return 0
		end

		if a1.hammerStopRequested then
			return 0
		end

		local stripLen = math.floor(tonumber(a1.stripLen) or 0)

		if stripLen <= 0 then
			return 0
		end

		a2 = math.floor(tonumber(a2) or 3)

		local pos = math.floor(tonumber(a1.pos) or 0)
		local hammerRolledTo = math.floor(tonumber(a1.hammerRolledTo) or 0)

		if pos <= hammerRolledTo then
			return 0
		end

		local count = 0

		for i = math.max(hammerRolledTo + 1, pos - stripLen + 1), pos do
			local v1 = (a1.stripStart + a2 + 1 - i) % stripLen + 1

			if not a1.hammerKeep or not a1.hammerKeep[v1] then
				a1.strip[v1] = a1.hammerRoll(a1.strip[v1])
				count = count + 1
			end
		end

		a1.hammerRolledTo = pos

		return count
	end,
	onReelImpact = function(a1, a2)
		local SPINTIMING = require("src.game.stone").SPIN_TIMING

		if SPINTIMING and SPINTIMING.onImpact then
			SPINTIMING.onImpact(a1, a2)
		end
	end,
	getState = function(a1)
		local waveId = tonumber(a1 or 0) or 0

		fn4(waveId)

		for i in fn2(waveId) do
			if i.key == "HammerOfFate" then
				if i._hammerFateArmedWave ~= waveId then
					i._hammerFateArmedWave = nil
				end

				return {
					instance = i,
					available = require("src.game.cores").echo_shell.available(i, waveId, "_hammerFateUsedWave", true),
					armed = i._hammerFateArmedWave == waveId
				}
			end
		end
	end
}

function s41.isArmed(a1)
	local state = s41.getState(a1)

	return state and state.available and state.armed or false
end

function s41.setArmed(a1, a2)
	local state = s41.getState(a2)

	if not state or not state.available then
		return false
	end

	state.instance._hammerFateArmedWave = a1 and (tonumber(a2 or 0) or 0) or nil

	fn18(state.instance)

	return true
end

function s41.consume(a1)
	local state = s41.getState(a1)

	if not state or not state.available or not state.armed then
		return false
	end

	if not require("src.game.cores").echo_shell.available(state.instance, tonumber(a1 or 0) or 0, "_hammerFateUsedWave") then
		return false
	end

	require("src.game.cores").echo_shell.record(state.instance, tonumber(a1 or 0) or 0, "_hammerFateUsedWave")

	state.instance._hammerFateArmedWave = nil
	state.instance._uiActiveThisSpin, state.instance._uiTrigger = true, true

	return true
end

local s42 = s41

M.hammer_fate = s42

local s43
local s44 = M
local s45 = {
	FIELDS = {
		MultiEchoMirror = "_multiEchoUsedWave",
		MagicLamp = "_magicLampUsedWave",
		BanStamp = "_banStampUsedWave",
		CrookedFang = "_crookedFangUsedWave",
		FourLeafClover = "_cloverUsedWave",
		SpareBattery = "_spareBatteryUsedWave",
		ReboundAxis = "_reboundAxisUsedWave",
		HammerOfFate = "_hammerFateUsedWave",
		ResonantAnvil = "_resonantAnvilUsedWave",
		LuckyNail = "_luckyNailUsedWave",
		CycleBell = "_cycleBellUsedWave",
		TricksterCube = "_tricksterCubeUsedWave",
		MercContract = "_mercContractUsedWave",
		JokerGrin = "_jokerGrinUsedWave",
		Copycap = "_copycapUsedWave"
	}
}

function s45.isEligible(self)
	local def = self and (self.def or self)

	return def and s45.FIELDS[def.key] ~= nil and (def.rarity == "C" or def.rarity == "U" or def.rarity == "R") and require("src.game.machines").coreFits(def) or false
end

function s45.targets(waveId)
	local list = {}

	for i, item in ipairs(s44.getActive()) do
		if s45.isEligible(item) and (waveId == nil or not item.startWave or waveId >= item.startWave) then
			list[#list + 1] = item
		end
	end

	return list
end

function s45.canOffer()
	return #s45.targets() > 0
end

function s45.getState(wave)
	local waveId = tonumber(wave) or 0

	fn4(waveId)

	for i in fn2(waveId) do
		if i.key == "EchoShell" then
			if i._echoWave ~= waveId then
				i._echoWave, i._echoRoot = waveId, 0
				i._echoBattleWave, i._echoEndedWave, i._echoStone, i._echoAssistRoot = nil
			end

			local target2

			for j, target in ipairs(s45.targets(waveId)) do
				if target.key == i._echoTarget then
					target2 = target

					break
				end
			end

			if not target2 then
				i._echoTarget = nil
			end

			return {
				instance = i,
				target = target2,
				targetKey = target2 and target2.key,
				canChange = i._echoRoot == 0 and i._echoBattleWave ~= waveId or i._echoEndedWave == waveId,
				root = i._echoRoot
			}
		end
	end
end

function s45.selectTarget(a1, a2, a3)
	local state = s45.getState(a2)

	if not state or not state.canChange or a3 and (a3.blocked or (tonumber(a3.waveSpins) or 0) > 0) then
		return false
	end

	for i, target in ipairs(s45.targets(tonumber(a2) or 0)) do
		if target.key == a1 then
			state.instance._echoTarget = a1

			s44.mercContractRelease()

			return true
		end
	end

	return false
end

function s45.usage(target, wave, a1)
	if target._echoUsesWave ~= wave then
		target._echoUsesWave = wave
		target._echoUses = target[a1] == wave and 1 or 0
		target._echoUseRoot = nil
	end

	return math.max(0, math.min(2, tonumber(target._echoUses) or 0))
end

s45.SAME_BOARD = {
	CycleBell = true,
	ReboundAxis = true
}

function s45.isTarget(a1, a2)
	local state = s45.getState(tonumber(a2) or 0)

	return state and a1 ~= nil and state.target == a1 or false
end

function s45.available(target, waveId, a1, a2)
	local wave = tonumber(waveId) or 0
	local state = s45.getState(wave)

	if not state or state.target ~= target then
		return target[a1] ~= wave
	end

	local v1 = s45.usage(target, wave, a1)
	local root = math.max(1, state.root + (a2 and 1 or 0))

	return v1 < 2 and (v1 == 0 or (a2 or not state.instance._echoStone) and (s45.SAME_BOARD[target.key] == true or target._echoUseRoot ~= root))
end

function s45.record(target, a1, a2, a3)
	local wave = tonumber(a1) or 0
	local state = s45.getState(wave)

	if state and state.target == target then
		local v1 = s45.usage(target, wave, a2)

		target._echoReceipt = {
			field = a2,
			wave = wave,
			used = v1,
			root = target._echoUseRoot,
			previous = target[a2]
		}
		target._echoUses, target._echoUseRoot = v1 + 1, math.max(1, state.root + (a3 and 1 or 0))

		if target.key == "LuckyNail" or target.key == "CrookedFang" then
			state.instance._echoAssistRoot = target._echoUseRoot
		end
	end

	target[a2] = wave
end

function s45.refund(self, a1, a2)
	if not self or self[a2] ~= a1 then
		return
	end

	local echoReceipt = self._echoReceipt

	if echoReceipt and echoReceipt.wave == a1 and echoReceipt.field == a2 then
		self._echoUses, self._echoUseRoot, self[a2] = echoReceipt.used, echoReceipt.root, echoReceipt.previous
		self._echoReceipt = nil
	else
		self[a2] = nil
	end
end

function s45.beginSpin(opts)
	local waveId = tonumber(opts and opts.waveId) or 0
	local state = s45.getState(waveId)

	if not state then
		return
	end

	local instance = state.instance

	instance._echoStone = opts and opts.isStoneSpin == true

	if instance._echoStone or opts and opts.repeatSpin then
		return
	end

	instance._echoRoot = instance._echoRoot + 1
	instance._echoEndedWave = nil

	local target = state.target

	if target and target.key == "FourLeafClover" and target._cloverUsedWave == waveId and s45.available(target, waveId, "_cloverUsedWave") and target._cloverClosedWave ~= waveId and target._echoCloverBloomWave ~= waveId then
		local list = {}

		for i = 1, 9 do
			if i ~= target._cloverIndex then
				list[#list + 1] = i
			end
		end

		target._cloverIndex = list[love.math.random(#list)]
		target._echoCloverBloomWave = waveId
	end
end

function s45.assistLocked(a1)
	local state = s45.getState(a1)

	return state and state.instance._echoAssistRoot == math.max(1, state.root) or false
end

function s45.targetKey()
	for i, item in ipairs(s44.getActive()) do
		if item.key == "EchoShell" then
			for j, target in ipairs(s45.targets()) do
				if target.key == item._echoTarget then
					return target.key
				end
			end

			return nil
		end
	end

	return nil
end

function s45.counter(target, a1)
	local wave = tonumber(a1) or 0
	local state = s45.getState(wave)

	if not state or state.target ~= target then
		return nil
	end

	if target.key == "MercContract" then
		local mercContractState = s44.getMercContractState(wave)

		if not mercContractState or mercContractState.instance ~= target or not mercContractState.echo then
			return nil
		end

		return tostring(mercContractState.ordinary and 2 or 1) .. "/2"
	end

	return tostring(2 - s45.usage(target, wave, s45.FIELDS[target.key])) .. "/2"
end

function s45.battleStart(a1)
	local state = s45.getState(a1)

	if state then
		state.instance._echoBattleWave = tonumber(a1) or 0
	end
end

function s45.battleEnd(a1)
	local state = s45.getState(a1)

	if state then
		state.instance._echoEndedWave = tonumber(a1) or 0
	end
end

function s45.targetRemoved(a1)
	for i, item in ipairs(s44.getActive()) do
		if item.key == "EchoShell" and item._echoTarget == a1 then
			item._echoTarget = nil
		end
	end
end

local s46 = s45

M.echo_shell = s46

local s47
local s48 = M
local s49 = {
	getState = function(a1)
		if require("src.game.machines").assist() ~= "nudge" then
			return nil
		end

		local waveId = tonumber(a1) or 0

		fn4(waveId)

		for i in fn2(waveId) do
			if i.key == "CycleBell" then
				if i._cycleBellArmedWave ~= waveId then
					i._cycleBellArmedWave = nil
				end

				return {
					instance = i,
					available = s48.echo_shell.available(i, waveId, "_cycleBellUsedWave"),
					armed = i._cycleBellArmedWave == waveId
				}
			end
		end
	end
}

function s49.isArmed(a1)
	local state = s49.getState(a1)

	return state and state.available and state.armed or false
end

function s49.setArmed(a1, a2)
	local state = s49.getState(a2)

	if not state or not state.available then
		return false
	end

	state.instance._cycleBellArmedWave = a1 and (tonumber(a2) or 0) or nil

	return true
end

function s49.consume(a1)
	local state = s49.getState(a1)

	if not state or not state.available or not state.armed then
		return false
	end

	s48.echo_shell.record(state.instance, tonumber(a1) or 0, "_cycleBellUsedWave")

	state.instance._cycleBellArmedWave = nil
	state.instance._uiTrigger, state.instance._uiActiveThisSpin = true, true

	fn18(state.instance)

	return true
end

function s49.clearArmed(a1)
	local state = s49.getState(a1)

	if state then
		state.instance._cycleBellArmedWave = nil
	end
end

local s50 = s49

M.cycle_bell = s50

local s51
local s52 = {
	getState = function(a1)
		if require("src.game.machines").assist() ~= "nudge" then
			return nil
		end

		local waveId = tonumber(a1) or 0

		fn4(waveId)

		for i in fn2(waveId) do
			if i.key == "GreedyPearl" then
				if i._pearlWave ~= waveId then
					i._pearlWave, i._pearlGold, i._pearlSeen = waveId, 0, {}
				end

				return {
					instance = i,
					gold = math.max(0, math.min(100, tonumber(i._pearlGold) or 0))
				}
			end
		end
	end
}

function s52.apply(opts, opts2)
	if type(opts) ~= "table" or opts.kind ~= "nudge" or opts.cycle or opts.cyclic then
		return 0
	end

	local waveId = tonumber(opts2 and opts2.waveId) or 0

	if opts.waveId ~= nil and tonumber(opts.waveId) ~= waveId then
		return 0
	end

	local state = s52.getState(waveId)

	if not state then
		return 0
	end

	local spinKey = opts.spinKey or opts2 and opts2.spinKey

	if not spinKey then
		return 0
	end

	local instance = state.instance
	local total = 0

	instance._pearlSeen = instance._pearlSeen or {}

	for i, outgoingToken in ipairs(opts.outgoingTokens or {}) do
		if type(outgoingToken) == "table" and outgoingToken.id ~= nil and s9[outgoingToken.symbol] then
			local id = tostring(spinKey) .. ":" .. tostring(outgoingToken.id)

			if not instance._pearlSeen[id] then
				instance._pearlSeen[id] = true
				total = total + math.min(50, math.max(0, 100 - state.gold - total))
			end
		end
	end

	if total > 0 then
		instance._pearlGold = state.gold + total
		instance._uiTrigger, instance._uiActiveThisSpin = true, true

		fn18(instance)
	end

	return total
end

local s53 = s52

M.greedy_pearl = s53

local s54
local s55 = {
	getState = function(a1)
		if require("src.game.machines").assist() ~= "nudge" then
			return nil
		end

		local waveId = tonumber(a1) or 0

		fn4(waveId)

		for i in fn2(waveId) do
			if i.key == "JesterCandle" then
				if i._candleWave ~= waveId then
					i._candleWave, i._candleSpin, i._candleCol = waveId, 0
					i._candleUsedSpin, i._candleClosedWave, i._candleStone = nil
				end

				local candleSpin = math.max(0, math.floor(tonumber(i._candleSpin) or 0))

				return {
					instance = i,
					col = i._candleCol,
					spin = candleSpin,
					available = candleSpin > 0 and i._candleCol ~= nil and i._candleUsedSpin ~= candleSpin and i._candleClosedWave ~= waveId and not i._candleStone
				}
			end
		end
	end
}

function s55.beginSpin(opts)
	local waveId = tonumber(opts and opts.waveId) or 0
	local state = s55.getState(waveId)

	if not state or state.instance._candleClosedWave == waveId then
		return nil
	end

	local instance = state.instance

	instance._candleStone = opts and opts.isStoneSpin == true or nil

	if instance._candleStone then
		return nil
	end

	instance._candleSpin, instance._candleCol = state.spin + 1, love.math.random(1, 3)
	instance._candleUsedSpin, instance._candleUsedWave = nil

	return instance._candleCol
end

function s55.incoming(a1, a2, a3)
	if a3 and (a3.direction == -1 or a3.cycle or a3.axis == "horizontal" or a3.axis == "row") then
		return nil
	end

	a1 = tonumber(a1)

	if not a1 or a1 < 1 or a1 > 3 then
		return nil
	end

	local state = s55.getState(a2)

	if state and state.available and a1 == state.col then
		return "Joker"
	end
end

function s55.consume(self, a1)
	if not self or self.direction == -1 or self.cycle or self.axis == "horizontal" then
		return false
	end

	local state = s55.getState(a1)

	if not state or not state.available or not self.newSymbolsByCol or self.newSymbolsByCol[state.col] ~= "Joker" then
		return false
	end

	state.instance._candleUsedSpin = state.spin

	for i in fn2(tonumber(a1) or 0) do
		local resonoscopeNudgePreview = i._resonoscopeNudgePreview

		if i.key == "ResonoscopeChain" and resonoscopeNudgePreview and resonoscopeNudgePreview.col == state.col and resonoscopeNudgePreview.symbol == "Joker" then
			i._resonoscopeNudgePreview = nil
		end
	end

	state.instance._uiTrigger, state.instance._uiActiveThisSpin = true, true

	fn18(state.instance)

	return true
end

function s55.closeWave(waveId)
	local state = s55.getState(waveId)

	if state then
		state.instance._candleClosedWave = tonumber(waveId) or 0
	end
end

local s56 = s55

M.jester_candle = s56

local s57
local s58 = {
	apply = function(opts, opts2)
		if type(opts) ~= "table" or opts.kind ~= "nudge" or opts.resolved ~= true or opts.spentNudge ~= true or opts.isReboundAxisFollowup or not (#(opts.freshWinningLines or {}) > 0) then
			return false
		end

		local waveId = tonumber(opts2 and opts2.waveId) or 0

		if opts.waveId == nil or tonumber(opts.waveId) ~= waveId then
			return false
		end

		if require("src.game.machines").assist() ~= "nudge" then
			return false
		end

		fn4(waveId)

		for instance in fn2(waveId) do
			if instance.key == "GoldenCrest" and instance._goldenCrestUsedWave ~= waveId then
				instance._goldenCrestUsedWave = waveId
				instance._uiTrigger, instance._uiActiveThisSpin = true, true

				fn18(instance)

				return true
			end
		end

		return false
	end
}

M.golden_crest = s58

local s59
local s60 = {
	getState = function(a1)
		if require("src.game.machines").assist() ~= "blast" then
			return nil
		end

		local waveId = tonumber(a1) or 0

		fn4(waveId)

		for i in fn2(waveId) do
			if i.key == "OracleHandMirror" then
				if i._oracleWave ~= waveId then
					i._oracleWave, i._oracleSpin, i._oracleFirst = waveId, 0
					i._oracleUsedSpin, i._oracleClosedWave, i._oracleStone = nil
				end

				local oracleSpin = math.max(0, math.floor(tonumber(i._oracleSpin) or 0))

				return {
					instance = i,
					spin = oracleSpin,
					available = oracleSpin > 0 and i._oracleUsedSpin ~= oracleSpin and i._oracleClosedWave ~= waveId and not i._oracleStone
				}
			end
		end
	end
}

function s60.beginSpin(opts)
	local state = s60.getState(opts and opts.waveId)

	if not state or state.instance._oracleClosedWave == (tonumber(opts and opts.waveId) or 0) then
		return
	end

	local instance = state.instance

	instance._oracleSpin, instance._oracleFirst, instance._oracleHidden, instance._oracleUsedSpin = state.spin + 1
	instance._oracleStone = opts and opts.isStoneSpin == true or nil
end

function s60.prepare(a1, fn)
	local state = s60.getState(a1)

	if not state or not state.available then
		return nil
	end

	local instance = state.instance

	if not instance._oracleFirst then
		if type(fn) ~= "function" then
			return nil
		end

		local roll = love.math.random(1, 3)
		local v1 = {}

		for i = 1, 3 do
			if i ~= roll then
				v1[i] = fn(i)
			end
		end

		instance._oracleFirst, instance._oracleHidden = v1, roll
	end

	local oracleFirst = instance._oracleFirst

	return {
		waveId = tonumber(a1) or 0,
		spin = state.spin,
		firstIncomingByCol = {
			oracleFirst[1],
			oracleFirst[2],
			oracleFirst[3]
		}
	}
end

function s60.consume(a1)
	local state = s60.getState(a1)

	if state and state.available then
		state.instance._oracleUsedSpin, state.instance._oracleFirst, state.instance._oracleHidden = state.spin
	end
end

function s60.closeWave(waveId)
	local state = s60.getState(waveId)

	if state then
		state.instance._oracleClosedWave, state.instance._oracleFirst, state.instance._oracleHidden = tonumber(waveId) or 0
	end
end

local s61 = s60

M.oracle_hand_mirror = s61

local s62
local s63 = M
local s64 = {
	getState = function(a1)
		if require("src.game.machines").assist() ~= "blast" then
			return nil
		end

		local waveId = tonumber(a1) or 0

		fn4(waveId)

		for i in fn2(waveId) do
			if i.key == "HotChili" then
				if i._hotChiliArmedWave ~= waveId then
					i._hotChiliArmedWave = nil
				end

				return {
					instance = i,
					available = i._hotChiliUsedWave ~= waveId,
					armed = i._hotChiliArmedWave == waveId
				}
			end
		end
	end
}

function s64.isArmed(a1)
	local state = s64.getState(a1)

	return state and state.available and state.armed or false
end

function s64.setArmed(a1, a2)
	local state = s64.getState(a2)

	if not state or not state.available then
		return false
	end

	state.instance._hotChiliArmedWave = a1 and (tonumber(a2) or 0) or nil

	return true
end

function s64.consume(a1)
	local state = s64.getState(a1)

	if not state or not state.available or not state.armed then
		return false
	end

	state.instance._hotChiliUsedWave, state.instance._hotChiliArmedWave = tonumber(a1) or 0
	state.instance._uiTrigger, state.instance._uiActiveThisSpin = true, true

	fn18(state.instance)

	return true
end

function s64.clearArmed(a1)
	local state = s64.getState(a1)

	if state then
		state.instance._hotChiliArmedWave = nil
	end
end

local s65 = s64

M.hot_chili = s65

local s66
local s67 = {
	isEquipped = function(a1)
		if require("src.game.machines").assist() ~= "blast" then
			return false, nil
		end

		local waveId = tonumber(a1) or 0

		fn4(waveId)

		for i in fn2(waveId) do
			if i.key == "ArsonistLighter" then
				return true, i
			end
		end

		return false, nil
	end
}

function s67.noteUse(a1, a2)
	local v1, instance = s67.isEquipped(a1)

	if not v1 then
		return false
	end

	if a2 then
		instance._uiTrigger, instance._uiActiveThisSpin = true, true
	end

	fn18(instance)

	return true
end

local s68 = s67

M.arsonist_lighter = s68

local s69
local s70 = {
	getState = function(a1)
		if require("src.game.machines").assist() ~= "blast" then
			return nil
		end

		local waveId = tonumber(a1) or 0

		fn4(waveId)

		for i in fn2(waveId) do
			if i.key == "UpdraftFeather" then
				if i._updraftArmedWave ~= waveId then
					i._updraftArmedWave = nil
				end

				return {
					instance = i,
					available = i._updraftUsedWave ~= waveId,
					armed = i._updraftArmedWave == waveId
				}
			end
		end
	end
}

function s70.isArmed(a1)
	local state = s70.getState(a1)

	return state and state.available and state.armed or false
end

function s70.setArmed(a1, a2)
	local state = s70.getState(a2)

	if not state or not state.available then
		return false
	end

	state.instance._updraftArmedWave = a1 and (tonumber(a2) or 0) or nil

	return true
end

function s70.consume(a1)
	local state = s70.getState(a1)

	if not state or not state.available or not state.armed then
		return false
	end

	state.instance._updraftUsedWave, state.instance._updraftArmedWave = tonumber(a1) or 0
	state.instance._uiTrigger, state.instance._uiActiveThisSpin = true, true

	fn18(state.instance)

	return true
end

function s70.clearArmed(a1)
	local state = s70.getState(a1)

	if state then
		state.instance._updraftArmedWave = nil
	end
end

local s71 = s70

M.updraft_feather = s71

local s72
local s73 = {}

s73.SHARE = 0.4

function s73.bias(a1, a2, a3, a4)
	if not a1 or not a3 then
		return a1
	end

	local function fn47(a5)
		local total = 0

		for k, v in pairs(a5) do
			total = total + math.max(0, tonumber(v) or 0)
		end

		return total > 1e-09 and math.max(0, tonumber(a5[a3]) or 0) / total or 0
	end

	local v1 = math.max(0, math.min(0.05, tonumber(a4) or 0))
	local v2 = fn47(a1)
	local SHARE = math.min(1, s73.SHARE / (1 - v1) + math.max(0, v2 - fn47(a2 or a1)))

	if SHARE <= v2 then
		return a1
	end

	return fn6(fn7(a1, a3, SHARE - v2))
end

function s73.noteBlast(a1, a2)
	if require("src.game.machines").assist() ~= "blast" then
		return false
	end

	if not require("src.game.machines").BLAST_SYMBOLS[a2] then
		return false
	end

	local waveId = tonumber(a1) or 0

	fn4(waveId)

	for instance in fn2(waveId) do
		if instance.key == "SporeShroom" then
			instance._sporePendingSym, instance._sporePendingWave = a2, waveId

			fn18(instance)

			return true
		end
	end

	return false
end

function s73.kind(self, waveId)
	if self and self._sporePendingSym and self._sporePendingWave == waveId then
		return self._sporePendingSym
	end

	return nil
end

function s73.pending(a1)
	local waveId = tonumber(a1) or 0

	for i in fn2(waveId) do
		if i.key == "SporeShroom" then
			return s73.kind(i, waveId)
		end
	end

	return nil
end

local s74 = s73

M.spore_shroom = s74

local s75
local s76 = {
	getState = function(a1)
		if require("src.game.machines").assist() ~= "blast" then
			return nil
		end

		local waveId = tonumber(a1) or 0

		fn4(waveId)

		for i in fn2(waveId) do
			if i.key == "PowderKeg" then
				if i._kegWave ~= waveId then
					local kegIndex = tonumber(i._kegIndex)
					local list = {}

					for j = 1, 9 do
						if j ~= kegIndex then
							list[#list + 1] = j
						end
					end

					i._kegIndex, i._kegWave = list[love.math.random(#list)], waveId
				end

				local kegIndex2 = math.max(1, math.min(9, math.floor(tonumber(i._kegIndex) or 1)))

				return {
					instance = i,
					available = i._kegUsedWave ~= waveId,
					cell = {
						row = math.floor((kegIndex2 - 1) / 3) + 1,
						col = (kegIndex2 - 1) % 3 + 1
					}
				}
			end
		end
	end
}

function s76.target(a1, a2)
	local state = s76.getState(a2)

	if not state or not state.available or not a1 then
		return nil
	end

	local col = a1[state.cell.row] and a1[state.cell.row][state.cell.col]

	if not require("src.game.machines").blastable(a1, col, {
		keg = true
	}) then
		return nil
	end

	return col, state.cell
end

function s76.consume(a1)
	local state = s76.getState(a1)

	if not state or not state.available then
		return false
	end

	state.instance._kegUsedWave = tonumber(a1) or 0
	state.instance._uiTrigger, state.instance._uiActiveThisSpin = true, true

	fn18(state.instance)

	return true
end

local s77 = s76

M.powder_keg = s77

local s78
local s79 = {
	getState = function(a1)
		if require("src.game.machines").assist() ~= "blast" then
			return nil
		end

		local waveId = tonumber(a1) or 0

		fn4(waveId)

		for i in fn2(waveId) do
			if i.key == "BlastCart" then
				return {
					instance = i,
					available = i._blastCartUsedWave ~= waveId and i._blastCartClosedWave ~= waveId
				}
			end
		end
	end
}

function s79.apply(opts, opts2)
	local waveId = tonumber(opts2 and opts2.waveId) or 0

	if not opts or opts.kind ~= "blast" or opts.resolved ~= true or tonumber(opts.waveId) ~= waveId or opts.greatExplosion or opts.isGreatExplosion then
		return 0
	end

	local Machines = require("src.game.machines")
	local selectedSymbol = opts.selectedSymbol

	if not Machines.BLAST_SYMBOLS[selectedSymbol] then
		return 0
	end

	local count = 0

	for i in pairs(opts.primaryTargetCells or {}) do
		local v1, v2 = i:match("^(%d+):(%d+)$")
		local v3, v4 = tonumber(v1), tonumber(v2)

		if v3 and v4 and opts.targetCells and opts.targetCells[i] and opts.oldGrid and opts.oldGrid[v3] and opts.oldGrid[v3][v4] == selectedSymbol then
			count = count + 1
		end
	end

	if count < 4 then
		return 0
	end

	local state = s79.getState(waveId)

	if not state or not state.available then
		return 0
	end

	state.instance._blastCartUsedWave = waveId
	state.instance._uiTrigger, state.instance._uiActiveThisSpin = true, true

	fn18(state.instance)

	return 150
end

function s79.closeWave(waveId)
	local state = s79.getState(waveId)

	if state then
		state.instance._blastCartClosedWave = tonumber(waveId) or 0
	end
end

local s80 = s79

M.blast_cart = s80

local s81
local s82 = {
	getState = function(a1)
		if require("src.game.machines").assist() ~= "blast" then
			return nil
		end

		local waveId = tonumber(a1) or 0

		fn4(waveId)

		for i in fn2(waveId) do
			if i.key == "Burstberry" then
				return {
					instance = i,
					available = i._burstberryUsedWave ~= waveId and i._burstberryClosedWave ~= waveId
				}
			end
		end
	end,
	candidates = function(a1)
		return require("src.game.machines").blastableSymbols(a1, {
			burstberry = true
		})
	end
}

function s82.canUse(a1, a2, a3)
	local state = s82.getState(a3)

	return state and state.available and require("src.game.machines").blastable(a1, a2, {
		burstberry = true
	}) or false
end

function s82.consume(a1)
	local state = s82.getState(a1)

	if not state or not state.available then
		return false
	end

	state.instance._burstberryUsedWave = tonumber(a1) or 0
	state.instance._uiTrigger, state.instance._uiActiveThisSpin = true, true

	fn18(state.instance)

	return true
end

function s82.closeWave(waveId)
	local state = s82.getState(waveId)

	if state then
		state.instance._burstberryClosedWave = tonumber(waveId) or 0
	end
end

local s83 = s82

M.burstberry = s83

return M
