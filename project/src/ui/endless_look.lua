if jit then
	jit.off(true, true)
end

local M = {}
local floor = math.floor
local max = math.max
local min = math.min
local sin = math.sin
local pi = math.pi
local s1 = {
	["186820"] = {
		"GREEN",
		1
	},
	["209830"] = {
		"GREEN",
		2
	},
	["48d060"] = {
		"GREEN",
		3
	},
	["623f2a"] = {
		"BROWN",
		1
	},
	["705030"] = {
		"BROWN",
		1
	},
	b07040 = {
		"BROWN",
		2
	},
	c88850 = {
		"BROWN",
		3
	},
	f8c090 = {
		"BROWN",
		4
	},
	["57201a"] = {
		"BRICK",
		1
	},
	["6f2f27"] = {
		"BRICK",
		2
	},
	a7473f = {
		"BRICK",
		3
	},
	df5f57 = {
		"BRICK",
		4
	},
	["901000"] = {
		"RED",
		1
	},
	d01000 = {
		"RED",
		2
	},
	e0540d = {
		"RED",
		3
	},
	["373757"] = {
		"SLATE",
		1
	},
	["4f4f77"] = {
		"SLATE",
		2
	},
	["777797"] = {
		"SLATE",
		3
	},
	a7a7bf = {
		"SLATE",
		4
	},
	["312e2d"] = {
		"GREY",
		0
	},
	["3e3b39"] = {
		"GREY",
		1
	},
	["4e4b49"] = {
		"GREY",
		2
	},
	["73716f"] = {
		"GREY",
		3
	},
	["5a7b94"] = {
		"STEEL",
		1
	},
	["608898"] = {
		"STEEL",
		1
	},
	["8cadc6"] = {
		"STEEL",
		2
	},
	["98c0d0"] = {
		"STEEL",
		3
	},
	b5d6de = {
		"STEEL",
		3
	},
	d8f8f8 = {
		"STEEL",
		4
	},
	["2754a0"] = {
		"BLUE",
		1
	},
	["4275bd"] = {
		"BLUE",
		2
	},
	["7faef0"] = {
		"BLUE",
		3
	},
	b2ddff = {
		"BLUE",
		4
	},
	["7310ad"] = {
		"PURPLE",
		1
	},
	["9343d9"] = {
		"PURPLE",
		2
	},
	c68df7 = {
		"PURPLE",
		3
	},
	dfbdfc = {
		"PURPLE",
		4
	},
	bfa71f = {
		"GOLD",
		1
	},
	dfc76f = {
		"GOLD",
		2
	},
	f7f757 = {
		"GOLD",
		3
	}
}
local s2 = {
	Orcs = {
		deep = {
			160,
			0.5,
			0.85
		},
		blood = {
			10,
			0.55,
			0.98
		},
		frost = {
			195,
			0.16,
			1.12
		},
		ash = {
			28,
			0.16,
			0.95
		},
		venom = {
			70,
			0.58,
			1
		},
		royal = {
			150,
			0.62,
			0.92
		},
		shadow = {
			225,
			0.26,
			0.82
		},
		sand = {
			38,
			0.48,
			1.06
		}
	},
	Eyes = {
		deep = {
			200,
			0.5,
			0.88
		},
		blood = {
			352,
			0.48,
			0.98
		},
		frost = {
			200,
			0.22,
			1.15
		},
		ash = {
			26,
			0.14,
			1
		},
		venom = {
			88,
			0.38,
			1
		},
		royal = {
			268,
			0.5,
			1.02
		},
		shadow = {
			272,
			0.32,
			0.82
		}
	},
	Gnolls = {
		deep = {
			20,
			0.5,
			0.8
		},
		blood = {
			12,
			0.68,
			0.98
		},
		frost = {
			40,
			0.08,
			1.25
		},
		ash = {
			30,
			0.16,
			0.95
		},
		royal = {
			38,
			0.66,
			1.08
		},
		shadow = {
			25,
			0.24,
			0.7
		},
		sand = {
			40,
			0.42,
			1.1
		}
	},
	Lizard = {
		deep = {
			175,
			0.48,
			0.88
		},
		blood = {
			8,
			0.58,
			0.98
		},
		frost = {
			200,
			0.22,
			1.08
		},
		ash = {
			25,
			0.12,
			0.95
		},
		venom = {
			82,
			0.58,
			1
		},
		royal = {
			145,
			0.58,
			1.02
		},
		shadow = {
			262,
			0.28,
			0.82
		},
		sand = {
			36,
			0.48,
			1.02
		}
	},
	Demon = {
		deep = {
			338,
			0.55,
			0.85
		},
		blood = {
			352,
			0.74,
			1
		},
		frost = {
			212,
			0.34,
			1.08
		},
		ash = {
			18,
			0.2,
			0.95
		},
		venom = {
			92,
			0.48,
			0.98
		},
		royal = {
			298,
			0.5,
			1.02
		},
		shadow = {
			268,
			0.36,
			0.82
		}
	},
	Star = {
		deep = {
			224,
			0.62,
			0.85
		},
		blood = {
			342,
			0.58,
			0.98
		},
		frost = {
			200,
			0.16,
			1.12
		},
		ash = {
			250,
			0.12,
			0.98
		},
		venom = {
			165,
			0.55,
			1
		},
		royal = {
			272,
			0.58,
			1.02
		},
		shadow = {
			256,
			0.48,
			0.8
		}
	},
	Bone = {
		deep = {
			200,
			0.15,
			0.85
		},
		blood = {
			5,
			0.3,
			0.95
		},
		frost = {
			200,
			0.14,
			1.05
		},
		ash = {
			260,
			0.05,
			0.75
		},
		royal = {
			44,
			0.5,
			1.05
		},
		shadow = {
			265,
			0.2,
			0.8
		}
	}
}
local s3 = {
	deep = {
		190,
		22,
		0.9,
		0.86
	},
	blood = {
		8,
		22,
		1.05,
		0.98
	},
	frost = {
		200,
		16,
		0.55,
		1.1
	},
	ash = {
		30,
		0,
		0.4,
		0.92
	},
	venom = {
		70,
		20,
		1,
		1
	},
	royal = {
		0,
		0,
		1.12,
		1.02
	},
	shadow = {
		250,
		20,
		0.75,
		0.84
	},
	sand = {
		40,
		22,
		0.8,
		1.05
	}
}
local s4 = "Lizard"
local s5 = {
	deep = {
		eye = "7ff8f0",
		cloth = {
			222,
			0.5,
			0.85
		},
		accent = {
			182,
			0.5,
			1
		},
		metal = {
			200,
			0.2,
			0.85
		}
	},
	blood = {
		eye = "ff6a50",
		cloth = {
			0,
			0.3,
			0.55
		},
		accent = {
			352,
			0.72,
			1
		},
		metal = {
			15,
			0.1,
			0.75
		}
	},
	frost = {
		eye = "b8fbff",
		cloth = {
			205,
			0.12,
			1.9
		},
		accent = {
			196,
			0.5,
			1.3
		},
		metal = {
			205,
			0.1,
			1.12
		}
	},
	ash = {
		eye = "ffb43a",
		cloth = {
			25,
			0.1,
			0.6
		},
		accent = {
			22,
			0.78,
			1.2
		},
		metal = {
			20,
			0.06,
			0.7
		}
	},
	venom = {
		eye = "d2f04a",
		cloth = {
			292,
			0.38,
			0.85
		},
		accent = {
			72,
			0.62,
			1.3
		},
		metal = {
			40,
			0.5,
			1
		}
	},
	royal = {
		eye = "fff07a",
		cloth = {
			268,
			0.58,
			1
		},
		accent = {
			44,
			0.72,
			1.5
		},
		metal = {
			45,
			0.75,
			1.15
		}
	},
	shadow = {
		eye = "cf9bff",
		cloth = {
			260,
			0.14,
			0.5
		},
		accent = {
			276,
			0.45,
			1
		},
		metal = {
			245,
			0.12,
			0.8
		}
	},
	sand = {
		eye = "ffc04a",
		cloth = {
			40,
			0.2,
			1.9
		},
		accent = {
			176,
			0.5,
			1.1
		},
		metal = {
			32,
			0.55,
			1
		}
	}
}

local function fn1(...)
	local v1 = {
		ash = true,
		frost = true,
		blood = true,
		deep = true,
		sand = true,
		shadow = true,
		royal = true,
		venom = true
	}

	for i, item in ipairs({
		...
	}) do
		v1[item] = nil
	end

	return v1
end

local s6 = {
	Orcs = fn1(),
	Lizard = fn1(),
	Eyes = fn1("sand"),
	Demon = fn1("sand"),
	Star = fn1("sand"),
	Gnolls = fn1("venom"),
	Bone = fn1("sand", "venom")
}
local s7 = {
	sand = {
		"ash",
		"deep"
	},
	venom = {
		"shadow",
		"deep"
	},
	blood = {
		"deep"
	},
	frost = {
		"ash",
		"deep"
	},
	ash = {
		"shadow",
		"deep"
	},
	royal = {
		"deep"
	},
	shadow = {
		"ash",
		"deep"
	},
	deep = {}
}
local s8 = 5
local s9 = {
	45,
	0.75,
	1.15
}
local s10 = {
	205,
	0.08,
	1.2
}
local s11 = {
	deep = {
		215,
		0.45,
		0.9
	},
	blood = {
		355,
		0.6,
		0.88
	},
	frost = {
		205,
		0.25,
		1.1
	},
	ash = {
		20,
		0.1,
		0.75
	},
	venom = {
		100,
		0.45,
		0.85
	},
	royal = {
		268,
		0.55,
		1
	},
	shadow = {
		262,
		0.3,
		0.78
	},
	sand = {
		35,
		0.45,
		1
	}
}
local s12 = {
	1.1,
	1.05,
	1,
	0.88,
	0.7
}

local function fn2(eye)
	return tonumber(eye:sub(1, 2), 16), tonumber(eye:sub(3, 4), 16), tonumber(eye:sub(5, 6), 16)
end

local function fn3(eye)
	local v1, v2, v3 = fn2(eye)

	return (v1 + 0.25) / 255, (v2 + 0.25) / 255, (v3 + 0.25) / 255
end

local function fn4(a1, a2, a3)
	return string.format("%02x%02x%02x", a1, a2, a3)
end

local function fn5(a1, a2, a3)
	a1, a2, a3 = a1 / 255, a2 / 255, a3 / 255

	local v1 = max(a1, a2, a3)
	local v2 = v1 - min(a1, a2, a3)
	local v3 = 0

	if v2 > 1e-06 then
		if v1 == a1 then
			v3 = (a2 - a3) / v2 % 6
		elseif v1 == a2 then
			v3 = (a3 - a1) / v2 + 2
		else
			v3 = (a1 - a2) / v2 + 4
		end

		v3 = v3 * 60
	end

	return v3, v1 > 0 and v2 / v1 or 0, v1
end

local function fn6(a1, a2, a3)
	a1 = a1 % 360 / 60

	local v1 = floor(a1)
	local v2 = a1 - v1
	local v3 = a3 * (1 - a2)
	local v4 = a3 * (1 - a2 * v2)
	local v5 = a3 * (1 - a2 * (1 - v2))
	local v6
	local v7
	local v8

	if v1 == 0 then
		v6, v7, v8 = a3, v5, v3
	elseif v1 == 1 then
		v6, v7, v8 = v4, a3, v3
	elseif v1 == 2 then
		v6, v7, v8 = v3, a3, v5
	elseif v1 == 3 then
		v6, v7, v8 = v3, v4, a3
	elseif v1 == 4 then
		v6, v7, v8 = v5, v3, a3
	else
		v6, v7, v8 = a3, v3, v4
	end

	return floor(v6 * 255 + 0.5), floor(v7 * 255 + 0.5), floor(v8 * 255 + 0.5)
end

local function fn7(a1, a2, a3)
	local v1 = max(a1, a2, a3) / 255

	if v1 < 0.3 then
		return 0
	elseif v1 < 0.5 then
		return 1
	elseif v1 < 0.7 then
		return 2
	elseif v1 < 0.88 then
		return 3
	end

	return 4
end

M.ORDER = {
	"deep",
	"blood",
	"frost",
	"ash",
	"venom",
	"royal",
	"shadow",
	"sand"
}
M.SAMPLE = {
	"Orc",
	"Observer",
	"Wasteland Warrior",
	"Axe Lizard",
	"Clawed Demon",
	"Space Knight"
}

function M.tribesAt(a1)
	local ORDER = #M.ORDER
	local v1 = max(0, (a1 or 1) - 1)
	local v2 = floor(v1 / ORDER)

	return M.ORDER[v1 % ORDER + 1], M.ORDER[(v1 + v2 * 3) % ORDER + 1], v2 > 0 and -1 or 0
end

local function fn8(a1, a2)
	local fits = a1.fits or s6[a1.kin] or s6.Orcs

	if fits[a2] then
		return a2
	end

	for i, item in ipairs(s7[a2] or {}) do
		if fits[item] then
			return item
		end
	end

	return "deep"
end

M.fit = fn8

local s13 = {
	["MiniOrc.png"] = {
		kin = "Orcs",
		roles = {
			BROWN = "leather",
			STEEL = "metal",
			GREEN = "body",
			RED = "cloth"
		}
	},
	["03Observer.png"] = {
		kin = "Eyes",
		roles = {
			SLATE = "body"
		}
	},
	["04WastelandWarrior.png"] = {
		kin = "Gnolls",
		roles = {
			BRICK = "cloth",
			STEEL = "metal",
			BROWN = "body",
			GREY = "keep"
		},
		eyes = {
			f7f757 = true
		}
	},
	["02AxeLizard.png"] = {
		kin = "Lizard",
		roles = {
			RED = "accent",
			STEEL = "metal",
			BROWN = "body",
			SLATE = "cloth"
		}
	},
	["05ClawedDemon.png"] = {
		kin = "Demon",
		roles = {
			BRICK = "body",
			STEEL = "metal"
		},
		eyes = {
			d01000 = true
		}
	},
	["04Space Knight.png"] = {
		kin = "Star",
		roles = {
			GOLD = "metal",
			PURPLE = "cloth",
			BLUE = "body"
		},
		eyes = {
			["27fff8"] = true
		}
	},
	["MiniOrcShaman.png"] = {
		boss = "caster",
		kin = "Orcs",
		roles = {
			GREY = "keep",
			STEEL = "fur",
			BROWN = "leather",
			GREEN = "body",
			RED = "cloth"
		}
	},
	["MiniOrcWerewolf.png"] = {
		kin = "Orcs",
		boss = "beast",
		roles = {
			GREEN = "body",
			STEEL = "metal",
			BROWN = "leather",
			GREY = "fur",
			RED = "cloth"
		},
		eyes = {
			f0d50a = true
		}
	},
	["MiniOrcPriest.png"] = {
		boss = "caster",
		kin = "Orcs",
		roles = {
			GREEN = "body",
			STEEL = "metal",
			BROWN = "leather",
			GREY = "cloth",
			RED = "accent"
		}
	},
	["01Beholder.png"] = {
		boss = "aberration",
		kin = "Eyes",
		roles = {
			SLATE = "body"
		},
		glints = {
			e5e9de = true
		}
	},
	["02VenomMaw.png"] = {
		boss = "aberration",
		kin = "Eyes",
		roles = {
			SLATE = "body"
		},
		extra = {
			body = "444468 646496 9f9fc6"
		},
		eyes = {
			f0d50a = true
		}
	},
	["03CaveBasilisk.png"] = {
		boss = "beast",
		kin = "Lizard",
		roles = {
			SLATE = "body"
		},
		extra = {
			body = "566987"
		},
		eyes = {
			ac3232 = true
		}
	},
	["01Dunefang.png"] = {
		kin = "Gnolls",
		boss = "beast",
		roles = {
			BRICK = "cloth",
			STEEL = "metal",
			BROWN = "body",
			GREY = "keep"
		},
		eyes = {
			f7f757 = true
		}
	},
	["02Bloodtail.png"] = {
		boss = "beast",
		kin = "Gnolls",
		roles = {
			BROWN = "leather",
			GREY = "body",
			SLATE = "cloth"
		},
		extra = {
			accent = "9a8a70 6d6158",
			body = "3d3b39"
		},
		eyes = {
			f7f757 = true
		}
	},
	["03WastelandPiper.png"] = {
		boss = "beast",
		kin = "Gnolls",
		roles = {
			BRICK = "body",
			GREY = "keep",
			BROWN = "leather"
		},
		bodyMap = {
			blood = {
				352,
				0.72,
				1
			}
		},
		extra = {
			accent = "dd9a39 9f5f00"
		},
		eyes = {
			f7f757 = true
		}
	},
	["01DragonkinShaman.png"] = {
		boss = "caster",
		kin = "Lizard",
		roles = {
			BRICK = "body",
			BROWN = "keep",
			RED = "cloth"
		},
		extra = {
			metal = "f0d50a e09128"
		}
	},
	["02SpineTyrant.png"] = {
		boss = "beast",
		kin = "Lizard",
		roles = {},
		extra = {
			leather = "6a3a29 8e5b3d",
			body = "383857 777798 a5acbe",
			cloth = "650714 a82113"
		},
		eyes = {
			f8e93d = true
		}
	},
	["03RazorscaleElder.png"] = {
		boss = "caster",
		kin = "Lizard",
		roles = {},
		extra = {
			metal = "f8e93d a07d1e fff795",
			body = "383857 777798 a5acbe",
			cloth = "a82113 650714",
			leather = "6a3a29 59322d 8e5b3d 946b5b"
		}
	},
	["01DarkLord.png"] = {
		boss = "armored",
		armored = true,
		kin = "Demon",
		roles = {
			RED = "accent",
			STEEL = "metal",
			GREY = "keep",
			SLATE = "cloth"
		}
	},
	["02Skeleton Dragon.png"] = {
		boss = "dragon",
		kin = "Bone",
		roles = {
			STEEL = "body"
		},
		extra = {
			body = "42596c"
		}
	},
	["03Doom Dragon.png"] = {
		kin = "Demon",
		boss = "dragon",
		roles = {
			GREY = "body",
			BRICK = "cloth"
		},
		gearMap = {
			ash = {
				cloth = {
					18,
					0.75,
					1.15
				}
			}
		},
		eyes = {
			d01000 = true
		}
	},
	["01Twin Star Lords.png"] = {
		armored = true,
		kin = "Star",
		boss = "armored",
		roles = {
			BLUE = "cloth"
		},
		extra = {
			accent = "8034cd 55269a",
			keep = "b39524 f8e93d fff688",
			cloth = "52a6e7 22324d 90d5f6 6e96c9 3d547c 3f548c 5585c8"
		},
		glints = {
			fff688 = true,
			f8e93d = true
		}
	},
	["01Twin Star Lords_2.png"] = {
		armored = true,
		kin = "Star",
		boss = "armored",
		roles = {
			BLUE = "cloth"
		},
		extra = {
			accent = "8034cd 55269a",
			keep = "b39524 f8e93d fff688",
			cloth = "52a6e7 22324d 90d5f6 6e96c9 3d547c 3f548c 5585c8"
		},
		glints = {
			fff688 = true,
			f8e93d = true
		}
	},
	["02Star Judge.png"] = {
		armored = true,
		kin = "Star",
		boss = "caster",
		roles = {},
		extra = {
			metal = "9196a3",
			accent = "e9ba65 9c5e2f",
			cloth = "48508f 292c47 242a55 3c4165 8034cd 491b8c"
		},
		glints = {
			e8e8e8 = true
		}
	},
	["03Cosmic Sovereign.png"] = {
		armored = true,
		kin = "Star",
		boss = "armored",
		roles = {
			BLUE = "cloth"
		},
		extra = {
			accent = "7164bd 4558ac 22286e ac60f5 42387a 31375c",
			keep = "f8e93d b39524",
			cloth = "a3daf9 52a6e7"
		},
		glints = {
			f8e93d = true,
			f5fcfd = true,
			fafdfe = true
		}
	}
}

M.PARTS = s13

local s14 = {
	Demon = "Demon",
	Lizard = "Lizard",
	Gnolls = "Gnolls",
	Eyes = "Eyes",
	Orcs = "Orcs",
	["Star Wanderers"] = "Star"
}
local s15 = {
	Orcs = {
		"GREEN",
		"BROWN",
		"SLATE"
	},
	Eyes = {
		"SLATE",
		"BRICK",
		"PURPLE",
		"GREEN",
		"BROWN",
		"BLUE"
	},
	Gnolls = {
		"BROWN",
		"GREY"
	},
	Lizard = {
		"GREEN",
		"BROWN",
		"BRICK",
		"BLUE",
		"SLATE"
	},
	Demon = {
		"BRICK",
		"RED",
		"SLATE",
		"PURPLE"
	},
	Star = {
		"BLUE",
		"PURPLE",
		"SLATE"
	}
}
local s16 = {
	["27fff8"] = true,
	f0d50a = true,
	d01000 = true,
	f7f757 = true
}

local function fn9(img, a1)
	local imgW, imgH = img:getDimensions()
	local v1 = min(imgH, 32)
	local v2 = {}
	local v3 = {}
	local count = 0

	for i = 0, v1 - 1 do
		for j = 0, imgW - 1 do
			local pxR, pxG, pxB, pxA = img:getPixel(j, i)

			if pxA > 0 then
				local v4 = fn4(floor(pxR * 255 + 0.5), floor(pxG * 255 + 0.5), floor(pxB * 255 + 0.5))

				v3[v4] = (v3[v4] or 0) + 1

				local v5 = s1[v4]

				if v5 then
					v2[v5[1]] = (v2[v5[1]] or 0) + 1
				end

				count = count + 1
			end
		end
	end

	local v6 = {
		kin = a1,
		roles = {},
		eyes = {}
	}

	if count == 0 then
		return v6
	end

	for k, v in pairs(v3) do
		if s16[k] and v / count < 0.025 then
			v6.eyes[k] = true
		end
	end

	local v7

	for i2, item in ipairs(s15[a1] or {}) do
		if (v2[item] or 0) / count >= 0.08 then
			v7 = item

			break
		end
	end

	if v7 then
		v6.roles[v7] = "body"
	end

	v6.roles.STEEL = v6.roles.STEEL or "metal"
	v6.roles.GOLD = v6.roles.GOLD or "metal"
	v6.roles.GREY = v6.roles.GREY or "keep"

	if v7 ~= "BROWN" then
		v6.roles.BROWN = "leather"
	end

	local list = {}

	for i3, item2 in ipairs({
		"GREEN",
		"BRICK",
		"RED",
		"SLATE",
		"BLUE",
		"PURPLE"
	}) do
		if not v6.roles[item2] and (v2[item2] or 0) > 0 then
			list[#list + 1] = item2
		end
	end

	table.sort(list, function(a, b)
		return (v2[a] or 0) > (v2[b] or 0)
	end)

	for i4, item3 in ipairs(list) do
		v6.roles[item3] = i4 == 1 and "cloth" or "accent"
	end

	return v6
end

local function fn10(used)
	return used and used:match("enemy/([^/]+)/") or nil
end

local function fn11(used)
	return used and used:match("([^/]+)$") or nil
end

local s17 = {}

local function fn12(skin)
	if s17[skin] ~= nil then
		return s17[skin] or nil
	end

	local Assets = require("src.data.assets")
	local unitsMeta = Assets.unitsMeta and Assets.unitsMeta[skin]
	local units = Assets.units and Assets.units[skin]
	local used = unitsMeta and unitsMeta.used
	local v1 = s13[fn11(used) or ""] or nil

	if not v1 and units and units.imageData then
		local v2 = s14[fn10(used) or ""]

		if v2 then
			v1 = fn9(units.imageData, v2)
		end
	end

	if v1 and v1.lean == nil then
		v1.lean = fn10(used) == s4
	end

	if v1 and v1.extra and not v1._extra then
		v1._extra = {}

		for k, v in pairs(v1.extra) do
			for i in v:gmatch("%x%x%x%x%x%x") do
				v1._extra[i:lower()] = k
			end
		end
	end

	s17[skin] = v1 or false

	return v1
end

M.partFor = fn12

local function fn13(a1, a2, a3)
	return 0.299 * a1 + 0.587 * a2 + 0.114 * a3
end

local function fn14(a1, a2, a3)
	local v1 = (a2 - a1 + 540) % 360 - 180

	if a3 >= math.abs(v1) then
		return a2
	end

	return a1 + (v1 > 0 and a3 or -a3)
end

local function fn15(a1, a2, a3, a4, a5, a6, a7)
	local v1 = max(0, min(4, a4 or 2))
	local v2 = a5[1]

	if v1 < 2 then
		v2 = fn14(v2, 250, 8 * (2 - v1))
	elseif v1 > 2 then
		v2 = fn14(v2, 55, 7 * (v1 - 2))
	end

	local v3 = min(1, a5[2] * s12[v1 + 1] * (a7 or 1))
	local v4 = max(0, min(255, fn13(a1, a2, a3) * a5[3] * (a6 or 1)))

	for i = 1, 20 do
		if v4 <= fn13(fn6(v2, v3, 1)) or v3 <= 0 then
			break
		end

		v3 = max(0, v3 - 0.05)
	end

	local v5 = 0
	local v6 = 1

	for j = 1, 24 do
		local v7 = (v5 + v6) / 2

		if v4 > fn13(fn6(v2, v3, v7)) then
			v5 = v7
		else
			v6 = v7
		end
	end

	return fn6(v2, v3, (v5 + v6) / 2)
end

local function fn16(a1, a2, a3, a4, a5, a6)
	local v1 = fn4(a1, a2, a3)
	local v2, v3, v4 = M.tribesAt(a5)

	if a6 and a6[1] then
		v2, v3 = a6[1], a6[2] or a6[1]
		v4 = (a5 or 0) > #M.ORDER and -1 or 0
	end

	local v5, v6 = fn8(a4, v2), fn8(a4, v3)
	local v7 = s5[v6]

	if a4.eyes and a4.eyes[v1] then
		return fn2(v7.eye)
	end

	local v8
	local v9

	if a4._extra and a4._extra[v1] then
		v8, v9 = a4._extra[v1], fn7(a1, a2, a3)
	else
		local v10 = s1[v1]

		if not v10 then
			return nil
		end

		v8, v9 = a4.roles[v10[1]], v10[2]
	end

	if not v8 or v8 == "keep" then
		return nil
	end

	local v11 = a4.boss ~= nil
	local v12 = (v4 < 0 and 0.88 or 1) * (v11 and 0.92 or 1)
	local v13

	if v8 == "body" or v8 == "fur" then
		if not a4.lean then
			v13 = a4.bodyMap and a4.bodyMap[v5] or (s2[v8 == "fur" and "Gnolls" or a4.kin] or s2.Orcs)[v5]
		else
			local v14 = s3[v5]
			local v15, v16 = fn5(a1, a2, a3)

			if v14[2] > 0 then
				v15 = fn14(v15, v14[1], v14[2])
			end

			v13 = {
				v15,
				min(1, v16 * v14[3]),
				v14[4]
			}
		end
	elseif v8 == "cloth" or v8 == "accent" or v8 == "metal" then
		v13 = a4.gearMap and a4.gearMap[v6] and a4.gearMap[v6][v8]

		if not v13 and v8 == "metal" and v11 and a5 >= s8 then
			v13 = v6 == "frost" and s10 or s9
		end

		if not v13 and v8 == "cloth" and a4.armored then
			v13 = s11[v6]
		end

		v13 = v13 or v7[v8]
	elseif v8 == "leather" then
		if v12 >= 1 then
			return nil
		end

		local v17, v18 = fn5(a1, a2, a3)

		v13 = {
			v17,
			v18,
			1
		}
	end

	if not v13 then
		return nil
	end

	return fn15(a1, a2, a3, v9, v13, v12, v11 and 1.08 or 1)
end

M.swap = fn16

local s18 = {
	shade = {
		265,
		0.35,
		0.55
	},
	wraith = {
		190,
		0.18,
		1.25
	},
	gilt = {
		44,
		0.8,
		1.15
	},
	statue = {
		30,
		0.06,
		0.95
	},
	frost = {
		200,
		0.35,
		1.15
	},
	vampire = {
		352,
		0.5,
		0.88
	},
	venom = {
		92,
		0.45,
		0.95
	},
	mirror = {
		210,
		0.08,
		1.22
	}
}

M.LOOK = s18

local function fn17(a1, a2, a3, a4)
	local v1 = s18[a1]

	if not v1 or max(a2, a3, a4) < 41 then
		return nil
	end

	return fn15(a2, a3, a4, fn7(a2, a3, a4), v1, 1, 1)
end

local s19 = {
	gold = {
		"f0d50a",
		"e09128",
		"9f5f00"
	},
	mint = {
		"39efad",
		"10bd94",
		"0b896b"
	},
	steel = {
		"d8f8f8",
		"8cadc6",
		"5a7b94"
	},
	green = {
		"99e550",
		"48d060",
		"209830"
	},
	ember = {
		"f8a050",
		"e0540d",
		"901000"
	},
	purple = {
		"dfbdfc",
		"c68df7",
		"9343d9"
	},
	ice = {
		"eefcff",
		"b8e0f4",
		"4a7aa0"
	},
	blue = {
		"7faef0",
		"4275bd",
		"2754a0"
	},
	ash = {
		"d0ccc2",
		"a8a49c",
		"5a5754"
	}
}
local s20 = {
	champion = {
		ring = "crest",
		color = "gold"
	},
	giant = {},
	runt = {
		ring = "solid",
		color = "mint"
	},
	ironclad = {
		ring = "double",
		color = "steel"
	},
	regen = {
		ring = "wisp",
		color = "green"
	},
	berserk = {
		ring = "lit",
		color = "ember"
	},
	splitter = {
		ring = "solid",
		color = "purple"
	},
	shade = {
		look = "shade"
	},
	wraith = {
		alpha = 0.62,
		look = "wraith"
	},
	gilt = {
		shine = true,
		look = "gilt"
	},
	statue = {
		look = "statue"
	},
	frost = {
		color = "ice",
		ring = "lit",
		look = "frost"
	},
	ember = {
		ring = "wisp",
		color = "ember"
	},
	vampire = {
		look = "vampire"
	},
	guardian = {
		ring = "double",
		color = "blue"
	},
	venom = {
		look = "venom"
	},
	mirror = {
		color = "steel",
		ring = "lit",
		look = "mirror"
	},
	charger = {
		ring = "wisp",
		color = "ash"
	}
}

M.KIND = s20

local proxy = setmetatable({}, {
	__mode = "k"
})

local function fn18(a1, a2, a3)
	local v1 = proxy[a1]

	if v1 then
		return v1
	end

	local v2 = {}
	local list = {}
	local seen = {}
	local total = 0
	local v3
	local v4
	local v5

	for i = 0, a3 * 4 - 4, 4 do
		if a2[i + 3] > 0 then
			local v6 = a2[i] * 65536 + a2[i + 1] * 256 + a2[i + 2]

			if not seen[v6] then
				seen[v6] = true
				list[#list + 1] = v6
			end

			if v3 ~= nil and v6 == v5 and i == v4 + 4 then
				v4 = i
			else
				if v3 ~= nil then
					v2[total + 1], v2[total + 2], v2[total + 3] = v3, v4, v5
					total = total + 3
				end

				v3, v4, v5 = i, i, v6
			end
		end
	end

	if v3 ~= nil then
		v2[total + 1], v2[total + 2], v2[total + 3] = v3, v4, v5
	end

	local v7 = {
		runs = v2,
		colours = list
	}

	proxy[a1] = v7

	return v7
end

local function fn19(a1, fn, a2)
	local v1 = a1:clone()
	local imgW, imgH = v1:getDimensions()
	local v2 = {}

	local function fn51(a3, a4, a5)
		local v11 = a3 * 65536 + a4 * 256 + a5
		local v12 = v2[v11]

		if v12 == nil then
			local v13, v14, v15 = fn(a3, a4, a5)

			v12 = v13 and {
				v13,
				v14,
				v15
			} or false
			v2[v11] = v12
		end

		return v12
	end

	local okFfi, ffi = pcall(require, "ffi")

	if okFfi and a2 == true and v1.getFFIPointer and v1:getFormat() == "rgba8" then
		local v3 = ffi.cast("uint8_t*", v1:getFFIPointer())
		local v4 = fn18(a1, v3, imgW * imgH)

		for i, colour in ipairs(v4.colours) do
			fn51(floor(colour / 65536), floor(colour / 256) % 256, colour % 256)
		end

		local runs = v4.runs

		for j = 1, #runs, 3 do
			local v5 = v2[runs[j + 2]]

			if v5 then
				local v6 = v5[1]
				local v7 = v5[2]
				local v8 = v5[3]

				for k = runs[j], runs[j + 1], 4 do
					v3[k], v3[k + 1], v3[k + 2] = v6, v7, v8
				end
			end
		end
	elseif okFfi and v1.getFFIPointer and v1:getFormat() == "rgba8" then
		local v9 = ffi.cast("uint8_t*", v1:getFFIPointer())

		for i2 = 0, imgW * imgH * 4 - 4, 4 do
			if v9[i2 + 3] > 0 then
				local v10 = fn51(v9[i2], v9[i2 + 1], v9[i2 + 2])

				if v10 then
					v9[i2], v9[i2 + 1], v9[i2 + 2] = v10[1], v10[2], v10[3]
				end
			end
		end
	else
		v1:mapPixel(function(a3, a4, a5, a6, a7, a8)
			if a8 <= 0 then
				return a5, a6, a7, a8
			end

			local v11 = fn51(floor(a5 * 255 + 0.5), floor(a6 * 255 + 0.5), floor(a7 * 255 + 0.5))

			if not v11 then
				return a5, a6, a7, a8
			end

			return v11[1] / 255, v11[2] / 255, v11[3] / 255, a8
		end)
	end

	return v1
end

if jit then
	jit.on(fn19, true)
end

M.recolor = fn19

local s21 = {}

local function fn20(skin, a1, a2, a3)
	return tostring(skin) .. "|" .. tostring(a1 or 0) .. "|" .. tostring(a2 or "") .. (a3 and "|" .. a3[1] .. "|" .. (a3[2] or a3[1]) or "")
end

function M.image(skin, a1, a2, a3)
	if not skin then
		return nil
	end

	if a3 and not a3[1] then
		a3 = nil
	end

	local v1 = fn20(skin, a1, a2, a3)
	local v2 = s21[v1]

	if v2 == nil then
		v2 = false

		local Assets = require("src.data.assets")
		local units = Assets.units and Assets.units[skin]
		local imageData = units and units.imageData
		local v3 = fn12(skin)

		if imageData and (a2 or v3 and (a1 or 0) > 0) then
			local ok, res = pcall(fn19, imageData, function(a4, a5, a6)
				if a2 then
					return fn17(a2, a4, a5, a6)
				end

				return fn16(a4, a5, a6, v3, a1, a3)
			end, true)

			if ok and res then
				local ok2, res2 = pcall(love.graphics.newImage, res)

				if ok2 and res2 then
					res2:setFilter("nearest", "nearest")

					v2 = res2
				end
			end
		end

		s21[v1] = v2
	end

	return v2 or nil
end

local s22 = {}

function M.met(a1, unit)
	local valType = type(unit) == "table" and (unit.skin or unit.kind)

	if not valType or not a1 or unit.isBoss or unit.isFinalBoss then
		return
	end

	local v1 = s22[a1]

	if not v1 then
		v1 = {
			list = {},
			has = {}
		}
		s22[a1] = v1
	end

	if not v1.has[valType] then
		v1.has[valType] = true
		v1.list[#v1.list + 1] = valType
	end
end

function M.apply(unit)
	if type(unit) ~= "table" then
		return nil
	end

	local skin = unit.skin or unit.kind

	M.met(unit.endlessStage, unit)

	local endlessElite = unit.endlessElite
	local v1

	if endlessElite and not endlessElite.boss then
		for i, kind in ipairs(endlessElite.kinds or {}) do
			if s20[kind] and s20[kind].look then
				v1 = s20[kind].look
				endlessElite.lookKind = kind
			end
		end

		if endlessElite.set and endlessElite.set.wraith then
			unit.color = {
				1,
				1,
				1,
				s20.wraith.alpha
			}
		end
	end

	local v2 = M.image(skin, unit.endlessDepth or 0, v1, unit.endlessTribes)

	if v2 then
		unit.customImage = v2
	end

	return v2
end

function M.prepare(snapshot)
	local loaded = package.loaded["src.game.endless"]

	if type(loaded) ~= "table" or type(snapshot) ~= "table" or not loaded.isActive(snapshot) or snapshot.mode == "battle" then
		return false
	end

	if snapshot.endless.doorDepth ~= nil then
		return false
	end

	local v1 = loaded.depthOf((tonumber(snapshot.wave and snapshot.wave.id) or 0) + 1)

	if v1 < 1 then
		return false
	end

	local v2 = max(1, min(loaded.STAGES or 6, floor(tonumber(snapshot.stage or snapshot.currentStage) or 1)))
	local v3 = s22[v2]

	if not v3 then
		return false
	end

	local v4, v5 = loaded.depthTribes(snapshot, v1)

	if not v4 then
		return false
	end

	local v6 = {
		v4,
		v5
	}

	for i, skin in ipairs(v3.list) do
		if s21[fn20(skin, v1, nil, v6)] == nil then
			M.image(skin, v1, nil, v6)

			return true
		end
	end

	return false
end

local s23 = {}
local s24 = {}

local function fn21(skin, a1)
	if not skin or not a1 then
		return nil
	end

	local qx, qy, qw, qh = a1:getViewport()
	local v1 = tostring(skin) .. "|" .. qx .. "|" .. qy
	local v2 = s23[v1]

	if v2 ~= nil then
		return v2 or nil
	end

	local Assets = require("src.data.assets")
	local units = Assets.units and Assets.units[skin]
	local imageData = units and units.imageData

	if not imageData then
		s23[v1] = false

		return nil
	end

	local imgW, imgH = imageData:getDimensions()
	local v3 = fn12(skin) or {}
	local v4 = qw + 6
	local v5 = {}
	local seen = {}
	local list = {}
	local v6 = {}
	local list2 = {}
	local list3 = {}
	local list4 = {}
	local v7 = 1000000000
	local v8 = -1
	local v9 = 1000000000
	local v10 = -1
	local okFfi, ffi = pcall(require, "ffi")
	local v11 = okFfi and imageData.getFFIPointer and imageData.getFormat and imageData:getFormat() == "rgba8" and ffi.cast("const uint8_t*", imageData:getFFIPointer()) or nil

	for i = 0, qh - 1 do
		if imgH <= qy + i then
			break
		end

		local v12 = (i + 3) * v4 + 4

		for j = 0, qw - 1 do
			if imgW <= qx + j then
				break
			end

			local v13
			local v14
			local v15
			local v16

			if v11 then
				local v17 = ((qy + i) * imgW + qx + j) * 4

				v13, v14, v15, v16 = v11[v17], v11[v17 + 1], v11[v17 + 2], v11[v17 + 3]
			else
				v13, v14, v15, v16 = imageData:getPixel(qx + j, qy + i)

				if v16 > 0 then
					v13, v14, v15 = floor(v13 * 255 + 0.5), floor(v14 * 255 + 0.5), floor(v15 * 255 + 0.5)
				end
			end

			if v16 > 0 then
				v5[v12 + j] = true
				v7, v8, v9, v10 = min(v7, i), max(v8, i), min(v9, j), max(v10, j)
				list[#list + 1] = {
					j,
					i
				}
				v6[j .. "," .. i] = true

				local v18 = v13 * 65536 + v14 * 256 + v15
				local v19 = s24[v18]

				if not v19 then
					v19 = fn4(v13, v14, v15)
					s24[v18] = v19
				end

				local eyes = v3.eyes and v3.eyes[v19]

				if eyes then
					list3[#list3 + 1] = {
						j,
						i
					}
				end

				local extra = v3._extra and v3._extra[v19] or s1[v19] and v3.roles and v3.roles[s1[v19][1]]

				if eyes or v3.glints and v3.glints[v19] or extra == "metal" and max(v13, v14, v15) >= 204 then
					list4[#list4 + 1] = {
						j,
						i
					}
				end
			end
		end
	end

	for k = -1, qh do
		local v20 = (k + 3) * v4 + 4

		for i2 = -1, qw do
			local v21 = v20 + i2

			if not v5[v21] and (v5[v21 - 1] or v5[v21 + 1] or v5[v21 - v4] or v5[v21 + v4]) then
				list2[#list2 + 1] = {
					i2,
					k
				}
				seen[v21] = true
			end
		end
	end

	if v8 < 0 then
		s23[v1] = false

		return nil
	end

	local list5 = {}

	for i3 = -2, qh + 1 do
		local v22 = (i3 + 3) * v4 + 4

		for i4 = -2, qw + 1 do
			local v23 = v22 + i4

			if not v5[v23] and not seen[v23] and (v5[v23 - 1] or seen[v23 - 1] or v5[v23 + 1] or seen[v23 + 1] or v5[v23 - v4] or seen[v23 - v4] or v5[v23 + v4] or seen[v23 + v4]) then
				list5[#list5 + 1] = {
					i4,
					i3
				}
			end
		end
	end

	local v24 = {}

	for i5, item in ipairs(list2) do
		if not v24[item[1]] or item[2] < v24[item[1]] then
			v24[item[1]] = item[2]
		end
	end

	local v25 = {
		body = list,
		solid = v6,
		inner = list2,
		outer = list5,
		eyes = list3,
		gems = list4,
		tops = v24,
		top = v7,
		bottom = v8,
		left = v9,
		right = v10,
		w = qw,
		h = qh
	}

	s23[v1] = v25

	return v25
end

M.frameOf = fn21

local function fn22(eye, a1)
	local v1, v2, v3 = fn3(eye)

	love.graphics.setColor(v1, v2, v3, a1 or 1)
end

local function fn23(a1, eye, a2)
	if a2 and a2 <= 0 then
		return
	end

	fn22(eye, a2)

	local rectangle = love.graphics.rectangle

	for i, item in ipairs(a1) do
		rectangle("fill", item[1], item[2], 1, 1)
	end
end

local function fn24(a1, a2, eye, a3)
	if a3 <= 0 then
		return
	end

	fn22(eye, a3)
	love.graphics.rectangle("fill", a1, a2, 1, 1)
end

local function fn25(a1)
	a1 = max(0, min(1, a1))

	return a1 * a1 * (3 - 2 * a1)
end

local function fn26(a1, a2)
	local sinA = sin(a1 * 12.9898 + (a2 or 0) * 78.233) * 43758.5453

	return sinA - floor(sinA)
end

local s25

local function fn27()
	if s25 then
		return s25
	end

	local v1 = 64
	local imgData = love.image.newImageData(v1, v1)

	imgData:mapPixel(function(a1, a2)
		local v2 = (a1 + 0.5) / v1 * 2 - 1
		local v3 = (a2 + 0.5) / v1 * 2 - 1
		local v4 = max(0, 1 - math.sqrt(v2 * v2 + v3 * v3))

		return 1, 1, 1, v4 * v4 * (3 - 2 * v4)
	end)

	s25 = love.graphics.newImage(imgData)

	s25:setFilter("linear", "linear")

	return s25
end

local s26 = {
	solid = function(a1, a2)
		fn23(a1.inner, a2[1], 1)
	end,
	double = function(a1, a2)
		local v1, v2, v3 = fn3(a2[3])

		love.graphics.setColor(v1 * 0.6, v2 * 0.6, v3 * 0.6, 0.95)

		local rectangle = love.graphics.rectangle

		for i, item in ipairs(a1.outer) do
			rectangle("fill", item[1], item[2], 1, 1)
		end

		fn23(a1.inner, a2[1], 1)
	end,
	lit = function(a1, a2, a3)
		local v1 = max(1, a1.bottom - a1.top)

		for i, item in ipairs(a1.inner) do
			local v2 = (item[2] - a1.top) / v1

			fn24(item[1], item[2], a2[v2 < 0.34 and 1 or v2 < 0.7 and 2 or 3], 1)
		end

		local v3 = a3 / 2.4 % 1 * (a1.w + a1.h + 20) - 10

		for j, item2 in ipairs(a1.inner) do
			local v4 = math.abs(item2[1] + item2[2] - v3)

			if v4 < 2 then
				fn24(item2[1], item2[2], "ffffff", 0.55 * (1 - v4 / 2))
			end
		end
	end
}

function s26.crest(self, a1, a2)
	local v1, v2, v3 = fn3(a1[3])

	love.graphics.setColor(v1 * 0.6, v2 * 0.6, v3 * 0.6, 0.95)

	for i, item in ipairs(self.outer) do
		love.graphics.rectangle("fill", item[1], item[2], 1, 1)
	end

	s26.lit(self, a1, a2)
end

function s26.wisp(self, a1, a2)
	fn23(self.inner, a1[2], 0.95)

	local list = {}

	for i, item in ipairs(self.inner) do
		if item[2] < self.top + (self.bottom - self.top) * 0.45 then
			list[#list + 1] = item
		end
	end

	if #list == 0 then
		return
	end

	for j = 1, 6 do
		local v1 = 1.4
		local v2 = (a2 + j * 0.23) % v1 / v1
		local v3 = floor((a2 + j * 0.23) / v1)
		local v4 = list[(j * 7 + v3 * 5) % #list + 1]
		local v5 = floor(sin(v2 * 3.1 + j) * 1.2 + 0.5)

		fn24(v4[1] + v5, v4[2] - floor(v2 * 9 + 0.5), a1[1], 0.8 * sin(v2 * pi))
	end
end

local function fn28(a1, now)
	local v1 = now / 2.6 % 1 * (a1.w + a1.h + 32) - 16

	for i, item in ipairs(a1.body) do
		local v2 = math.abs(item[1] + item[2] - v1)

		if v2 < 2.5 then
			love.graphics.setColor(1, 1, 0.86, 0.42 * (1 - v2 / 2.5))
			love.graphics.rectangle("fill", item[1], item[2], 1, 1)
		end
	end
end

local s27 = {
	deep = {
		"1a1428",
		"3a2c5a",
		"8a74c0",
		"smoke"
	},
	blood = {
		"3a0610",
		"9b1d2d",
		"f08890",
		"drip"
	},
	frost = {
		"1e3448",
		"6c9cc0",
		"f0fcff",
		"fall"
	},
	ash = {
		"2e0e06",
		"c8642a",
		"f8c070",
		"rise"
	},
	venom = {
		"0c1f10",
		"3f8a3a",
		"b8f070",
		"bubble"
	},
	royal = {
		"6a4500",
		"e09128",
		"fff688",
		"shaft"
	},
	shadow = {
		"14101e",
		"58457a",
		"b0a0d8",
		"smoke"
	},
	sand = {
		"3a240e",
		"d0a050",
		"f4dc98",
		"drift"
	}
}

M.AURA = s27

local s28 = {
	armored = {
		{},
		{
			sweep = true
		},
		{
			gems = 4
		},
		{
			filter = true
		},
		{
			motes = true
		},
		{
			big = true
		},
		{
			gems = 6,
			gold = true
		}
	},
	caster = {
		{},
		{
			gems = 3,
			gemGlow = true
		},
		{
			motes = true
		},
		{
			sweep = true
		},
		{
			filter = true
		},
		{
			big = true
		},
		{
			gems = 5,
			gold = true
		}
	},
	beast = {
		{},
		{
			eyes = true
		},
		{
			filter = true
		},
		{
			sweep = true
		},
		{
			big = true
		},
		{
			phantom = true
		},
		{
			gold = true
		}
	},
	aberration = {
		{},
		{
			filter = true
		},
		{
			gems = 4,
			eyes = true
		},
		{
			motes = true
		},
		{
			sweep = true
		},
		{
			big = true
		},
		{
			gems = 6,
			gold = true
		}
	},
	dragon = {
		{},
		{
			filter = true
		},
		{
			motes = true
		},
		{
			eyes = true
		},
		{
			phantom = true
		},
		{
			sweep = true
		},
		{
			big = true,
			gold = true
		}
	}
}

M.LADDERS = s28

local function fn29(a1, a2)
	local v1 = {}

	for i = 1, min(#a1, a2) do
		for k, v in pairs(a1[i]) do
			v1[k] = v
		end
	end

	return v1
end

local function fn30(a1, a2, now, a3, big)
	local v1 = a1 == "drift" and 2.4 or a1 == "shaft" and 1.6 or 2
	local v2 = (now / v1 + fn26(a2, 3)) % 1
	local v3 = floor(now / v1 + fn26(a2, 3))
	local v4 = fn26(a2, v3 + 1)
	local v5 = a3.right - a3.left + 1
	local v6 = a3.bottom - a3.top + 1
	local sinA = sin(v2 * pi)

	if a1 == "rise" or a1 == "smoke" then
		return a3.left + v5 * (0.15 + 0.7 * v4) + sin(v2 * 4 + a2) * 1.5, a3.top + v6 * 0.55 - v2 * (v6 * 0.5 + 5 * big), sinA * 0.9
	elseif a1 == "fall" then
		return a3.left - 3 + (v5 + 6) * v4 + sin(v2 * 5 + a2) * 2, a3.top - 7 + v2 * (v6 + 7), sinA * 0.95
	elseif a1 == "drip" then
		return a3.left + v5 * (0.2 + 0.6 * v4), a3.top + v6 * 0.45 + fn25(v2) * (v6 * 0.55), sinA * 0.85
	elseif a1 == "bubble" then
		return a3.left + v5 * (0.1 + 0.8 * v4) + sin(v2 * 6 + a2), a3.bottom - 2 - v2 * (v6 * 0.6), sinA * 0.85
	elseif a1 == "shaft" then
		return a3.left + v5 * (0.1 + 0.8 * v4), a3.top + v6 * 0.6 - v2 * (v6 * 0.7), sinA * 0.8
	end

	return a3.right + 6 - v2 * (v5 + 12), a3.bottom - 3 - v6 * 0.5 * v4 + sin(v2 * 6 + a2), sinA * 0.8
end

local function fn31(a1, a2, now, big, a3)
	local v1 = s27[a2]

	for i = 1, a3 do
		local v2, v3, v4 = fn30(v1[4], i, now, a1, big)
		local v5, v6 = floor(v2), floor(v3)

		fn22(v1[3], v4)

		if v1[4] ~= "shaft" then
			love.graphics.rectangle("fill", v5, v6, 1, 1)
		else
			love.graphics.rectangle("fill", v5, v6, 1, 3)
		end
	end
end

local function fn32(a1, a2, now, big)
	local v1 = s27[a2]

	if big >= 3 then
		fn23(a1.outer, v1[1], 0.9)
	end

	fn23(a1.inner, v1[2], 1)

	local v2 = big >= 3 and 6 or 3
	local v3 = a1.right - a1.left

	for i = 1, v2 do
		local v4 = floor(a1.left + v3 * (i - 0.5) / v2 + 0.5)
		local tops = a1.tops[v4]

		if tops then
			local v5 = (big >= 3 and 4 or 2) + floor((sin(now * 2.6 + i * 1.9) * 0.5 + 0.5) * (big >= 3 and 4 or 3) + 0.5)

			for j = 1, v5 do
				local v6 = j / v5
				local v7 = floor(sin(now * 1.8 + i + j * 0.5) * v6 * 1.4 + 0.5)

				fn24(v4 + v7, tops - j, v6 < 0.45 and v1[2] or v6 < 0.8 and v1[3] or v1[2], v6 > 0.8 and 0.7 or 1)
			end
		end
	end

	if big >= 3 then
		fn31(a1, a2, now, big, 8)
	end
end

local function fn33(a1)
	if a1 < 0.35 then
		return fn25(a1 / 0.35)
	end

	if a1 < 0.6 then
		return 1
	end

	if a1 < 1.2 then
		return 1 - fn25((a1 - 0.6) / 0.6)
	end

	return 0
end

local function fn34(a1, a2, a3, now, a4)
	if #a2 == 0 then
		return
	end

	local v1 = s27[a3]

	for i = 1, a4 do
		local v2 = 1.9
		local v3 = now + i * v2 / a4
		local v4 = floor(v3 / v2)
		local v5 = fn33(v3 % v2)

		if v5 > 0 then
			local v6 = a2[floor(fn26(i * 7 + v4, 13) * #a2) + 1]
			local v7 = v5 > 0.85 and 3 or v5 > 0.5 and 2 or 1

			for j, item in ipairs({
				{
					-1,
					0
				},
				{
					1,
					0
				},
				{
					0,
					-1
				},
				{
					0,
					1
				}
			}) do
				for k = 1, v7 do
					fn24(v6[1] + item[1] * k, v6[2] + item[2] * k, v1[3], (k == 1 and 0.95 or k == 2 and 0.6 or 0.35) * v5)
				end
			end

			fn24(v6[1], v6[2], "ffffff", 0.55 * v5)
		end
	end
end

local function fn35(a1, a2, a3, now)
	if #a2 == 0 then
		return
	end

	local eye = s5[a3].eye or s27[a3][3]
	local v1 = fn27()
	local v2 = 0.8 + 0.2 * sin(now * pi * 2 / 2.4)

	fn22(eye, 0.45 * v2)

	for i, item in ipairs(a2) do
		love.graphics.draw(v1, item[1] + 0.5, item[2] + 0.5, 0, 0.09375, 0.09375, 32, 32)
	end

	fn23(a2, eye, 1)
end

local function fn36(a1, a2, a3, a4)
	local v1 = a2 and "_veins" or "_cracks"

	if a1[v1] then
		return a1[v1]
	end

	local list = {}

	for i, item in ipairs(a1.body) do
		if item[2] < a1.top + (a1.bottom - a1.top) * 0.6 then
			list[#list + 1] = item
		end
	end

	local list2 = {}

	for j = 1, a3 do
		if #list == 0 then
			break
		end

		local v2 = list[floor(fn26(j, a4) * #list) + 1]
		local v3 = v2[1]
		local v4 = v2[2]
		local v5 = {
			{
				v3,
				v4
			}
		}

		for k = 1, 9 do
			local v6 = floor(fn26(j * 31 + k, a4 + 1) * 3) - 1
			local v7 = a2 and 1 or fn26(j * 17 + k, a4 + 2) < 0.6 and 1 or 0

			if v7 == 0 and v6 == 0 then
				v6 = 1
			end

			if not a1.solid[v3 + v6 .. "," .. v4 + v7] then
				break
			end

			v3, v4 = v3 + v6, v4 + v7
			v5[#v5 + 1] = {
				v3,
				v4
			}
		end

		list2[#list2 + 1] = v5
	end

	a1[v1] = list2

	return list2
end

local s29 = {
	frost = function(a1, a2, a3)
		for i, item in ipairs(a1.body) do
			if not a1.solid[item[1] .. "," .. item[2] - 1] then
				fn24(item[1], item[2], a2[3], 0.6)
			end
		end

		for j, item2 in ipairs(a1.body) do
			local v1 = fn26(item2[1] * 13 + item2[2] * 7, 31)

			if v1 > 0.94 then
				fn24(item2[1], item2[2], a2[3], 0.18 + 0.17 * (0.5 + 0.5 * sin(a3 * 1.1 + v1 * 40)))
			end
		end
	end,
	ash = function(a1, a2, a3)
		for i, item in ipairs(fn36(a1, false, 4, 5)) do
			for j, item2 in ipairs(item) do
				local v1 = 0.5 + 0.5 * sin(a3 * 2.2 - j * 0.55 + i)

				fn24(item2[1], item2[2], v1 > 0.6 and a2[3] or a2[2], 0.55 + 0.4 * v1)
			end
		end
	end,
	blood = function(a1, a2, a3)
		for i, item in ipairs(fn36(a1, true, 5, 9)) do
			for j, item2 in ipairs(item) do
				local v1 = 0.5 + 0.5 * sin(a3 * 1.8 - j * 0.6 + i * 1.3)

				fn24(item2[1], item2[2], v1 > 0.65 and a2[3] or a2[2], 0.5 + 0.35 * v1)
			end
		end
	end,
	venom = function(a1, a2, a3)
		for i, item in ipairs(a1.body) do
			local v1 = fn26(item[1] * 13 + item[2] * 7, 21)

			if v1 > 0.93 then
				fn24(item[1], item[2], a2[3], 0.75 * (0.5 + 0.5 * sin(a3 * 1.4 + v1 * 40)))
			end
		end
	end,
	royal = function(a1, a2, a3)
		for i, item in ipairs(a1.body) do
			if not a1.solid[item[1] .. "," .. item[2] - 1] then
				fn24(item[1], item[2], a2[3], 0.45)
			end
		end

		for j, item2 in ipairs(a1.body) do
			local v1 = fn26(item2[1] * 13 + item2[2] * 7, 37)

			if v1 > 0.95 then
				fn24(item2[1], item2[2], a2[3], 0.55 * (0.5 + 0.5 * sin(a3 * 1.3 + v1 * 40)))
			end
		end
	end,
	shadow = function(a1, a2, a3)
		for i, item in ipairs(a1.body) do
			local sinA = sin(item[1] * 0.35 + a3 * 0.9) * sin(item[2] * 0.3 - a3 * 0.6) + sin((item[1] + item[2]) * 0.2 + a3 * 0.5)

			if sinA > 0.85 then
				fn24(item[1], item[2], a2[1], 0.5)
			elseif sinA > 0.7 then
				fn24(item[1], item[2], a2[2], 0.3)
			end
		end
	end,
	sand = function(a1, a2, a3)
		for i, item in ipairs(a1.body) do
			if sin(item[2] * 0.9 + a3 * 2.4 + sin(item[1] * 0.4) * 0.8) > 0.8 then
				fn24(item[1], item[2], a2[3], 0.42)
			end
		end
	end,
	deep = function(a1, a2, a3)
		local v1 = a1.bottom - (a1.bottom - a1.top) * (0.28 + 0.06 * sin(a3 * 1.4))

		for i, item in ipairs(a1.body) do
			local v2 = item[1]
			local v3 = item[2]
			local solid = a1.solid

			if not solid[v2 - 1 .. "," .. v3] or not solid[v2 + 1 .. "," .. v3] or not solid[v2 .. "," .. v3 - 1] or not solid[v2 .. "," .. v3 + 1] then
				fn24(v2, v3, a2[1], 0.5)
			elseif v1 <= v3 then
				fn24(v2, v3, a2[1], 0.22)
			end
		end
	end
}
local s30 = {
	"fff688",
	"e09128",
	"9f5f00"
}

local function fn37(a1, now)
	local v1 = max(1, a1.bottom - a1.top + 2)

	for i, item in ipairs(a1.outer) do
		local v2 = (item[2] - a1.top + 1) / v1

		fn24(item[1], item[2], s30[v2 < 0.34 and 1 or v2 < 0.7 and 2 or 3], 1)
	end

	local v3 = now / 2.4 % 1 * (a1.right + a1.bottom + 30) - 12

	for j, item2 in ipairs(a1.outer) do
		local v4 = math.abs(item2[1] + item2[2] - v3)

		if v4 < 2 then
			fn24(item2[1], item2[2], "ffffff", 0.55 * (1 - v4 / 2))
		end
	end
end

local s31 = {
	nx = 0.8776,
	width = 0.4,
	peak = 0.45,
	dur = 0.6,
	period = 3.4,
	ny = -0.4794,
	tint = {
		1,
		0.97,
		0.86
	}
}
local s32

local function fn38()
	if s32 == nil then
		local ok, res = pcall(love.graphics.newShader, "      extern vec4 u_frameUV;\n      extern vec2 u_size;\n      extern vec4 u_band;\n      extern vec2 u_normal;\n      extern vec3 u_tint;\n      vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n        vec4 base = Texel(tex, tc);\n        if (base.a <= 0.001) return vec4(0.0);\n        vec2 tcL = clamp((tc - u_frameUV.xy) / u_frameUV.zw, 0.0, 0.9999);\n        vec2 p = floor(tcL * u_size) + 0.5;\n        float d = dot(p - u_band.xy, u_normal);\n        if (abs(d) > u_band.z) return vec4(0.0);\n        if (max(base.r, max(base.g, base.b)) < 0.2) return vec4(0.0);\n        return vec4(u_tint, u_band.w * base.a * color.a);\n      }\n    ")

		s32 = ok and res or false
	end

	return s32 or nil
end

local s33

local function fn39()
	if s33 == nil then
		local ok, res = pcall(love.graphics.newShader, "      vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n        return vec4(color.rgb, color.a * Texel(tex, tc).a);\n      }\n    ")

		s33 = ok and res or false
	end

	return s33 or nil
end

local function fn40(skin)
	local v1 = fn12(skin)

	return v1 and v1.boss or "beast"
end

local function fn41(unit)
	if type(unit.endlessTribes) == "table" and unit.endlessTribes[1] then
		return unit.endlessTribes[1]
	end

	return M.tribesAt(unit.endlessDepth or 1) or "deep"
end

function M.drawPre(unit, a1, a2, a3, a4, a5, a6, a7, a8, a9)
	local endlessBoss = unit and unit.endlessBoss

	if not endlessBoss or not endlessBoss.step or not (endlessBoss.step >= 1) or not a1 or not a2 then
		return
	end

	local skin = unit.skin or unit.kind

	if not fn29(s28[fn40(skin)] or s28.beast, endlessBoss.step).phantom then
		return
	end

	local v1 = fn21(skin, a2)
	local v2 = fn39()

	if not v1 or not v2 then
		return
	end

	local now = (love.timer.getTime() + (tonumber(unit.x) or 0) * 0.01) % 6
	local v3 = now < 0.8 and fn25(now / 0.8) or now < 2.4 and 1 or now < 3.4 and 1 - fn25((now - 2.4) / 1) or 0

	if v3 <= 0 then
		return
	end

	local v4 = s27[fn41(unit)]
	local lg = love.graphics

	lg.push("all")
	lg.translate(a3, a4)
	lg.rotate(a5 or 0)
	lg.scale(a6 or 1, a7 or 1)
	lg.translate(-(a8 or 0), -(a9 or 0))

	local v5 = (v1.left + v1.right + 1) / 2
	local v6 = v1.bottom + 1

	lg.translate(v5, v6)
	lg.scale(1.25, 1.25)
	lg.translate(-v5, -v6)
	lg.setShader(v2)

	local v7, v8, v9 = fn3(v4[3])

	lg.setColor(v7, v8, v9, 0.5 * v3)

	for i, item in ipairs({
		{
			-1,
			0
		},
		{
			1,
			0
		},
		{
			0,
			-1
		},
		{
			0,
			1
		}
	}) do
		lg.draw(a1, a2, item[1], item[2])
	end

	local v10, v11, v12 = fn3(v4[1])

	lg.setColor(v10, v11, v12, 0.62 * v3)
	lg.draw(a1, a2, 0, 0)
	lg.pop()
end

function M.drawPost(unit, img, a1, a2, a3, a4, a5, a6, a7, a8)
	if not unit or not unit.endlessElite and not unit.endlessBoss or not img or not a1 then
		return
	end

	if unit.dying then
		return
	end

	local skin = unit.skin or unit.kind
	local v1 = fn21(skin, a1)

	if not v1 then
		return
	end

	local now = love.timer.getTime() + (tonumber(unit.x) or 0) * 0.01
	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	lg.translate(a2, a3)
	lg.rotate(a4 or 0)
	lg.scale(a5 or 1, a6 or 1)
	lg.translate(-(a7 or 0), -(a8 or 0))

	local endlessBoss = unit.endlessBoss

	if not endlessBoss then
		local endlessElite = unit.endlessElite
		local v2
		local v3

		for i, kind in ipairs(endlessElite.kinds or {}) do
			local v4 = s20[kind]

			if v4 and v4.ring then
				if not v2 then
					v2 = v4
				else
					v3 = v3 or v4
				end
			end
		end

		if v2 then
			s26[v2.ring](v1, s19[v2.color], now)
		end

		if v3 then
			fn23(v1.outer, s19[v3.color][2], 1)
		end

		if endlessElite.set and endlessElite.set.gilt then
			fn28(v1, now)
		end
	elseif (endlessBoss.step or 0) >= 1 then
		local v5 = fn41(unit)
		local v6 = fn29(s28[fn40(skin)] or s28.beast, endlessBoss.step)
		local big = v6.big and 3 or 1

		if v6.filter and s29[v5] then
			s29[v5](v1, s27[v5], now)
		end

		if v6.sweep then
			local v7 = now % s31.period
			local v8 = v7 < s31.dur and fn38()

			if v8 then
				local v9 = (a5 or 1) < 0 and -1 or 1
				local imgW, imgH = img:getDimensions()
				local qx, qy, qw, qh = a1:getViewport()
				local v10 = v7 / s31.dur
				local v11 = max(6, floor((v1.right - v1.left + 1) * s31.width + 0.5))
				local v12 = v1.left - v11
				local v13 = v1.right + 1 + v11

				if v9 < 0 then
					v12, v13 = v13, v12
				end

				v8:send("u_frameUV", {
					qx / imgW,
					qy / imgH,
					qw / imgW,
					qh / imgH
				})
				v8:send("u_size", {
					qw,
					qh
				})
				v8:send("u_band", {
					v12 + (v13 - v12) * v10,
					(v1.top + v1.bottom + 1) / 2,
					v11 / 2,
					s31.peak * (1 - math.abs(v10 - 0.5) * 2)
				})
				v8:send("u_normal", {
					s31.nx * v9,
					s31.ny
				})
				v8:send("u_tint", s31.tint)
				lg.setShader(v8)
				lg.setColor(1, 1, 1, 1)
				lg.draw(img, a1, 0, 0)
				lg.setShader()
			end
		end

		fn32(v1, v5, now, big)

		if v6.gold then
			fn37(v1, now)
		end

		if v6.gemGlow then
			fn35(v1, v1.gems, v5, now)
		end

		if v6.eyes then
			fn35(v1, v1.eyes, v5, now)
		end

		if v6.gems then
			fn34(v1, v1.gems, v5, now, v6.gems)
		end

		if v6.motes and big < 3 then
			fn31(v1, v5, now, 1, 5)
		end
	end

	lg.pop()
end

function M.portraitScale(a1, a2)
	a2 = tonumber(a2) or 1

	if math.abs(a2 - 1) < 0.001 then
		return a1
	end

	local v1 = math.max(1, tonumber(rawget(_G, "__slotGameplayCanvasDensity")) or 1)
	local v2 = a1 * v1
	local v3 = math.floor(v2 * a2 + 0.5)

	if a2 > 1 then
		v3 = math.max(v3, math.floor(v2 + 0.5) + 1)
	end

	if a2 < 1 then
		v3 = math.min(v3, math.floor(v2 + 0.5) - 1)
	end

	return math.max(1, v3) / v1
end

function M.ringReach(self)
	local v1 = 0

	for i, kind in ipairs(self and self.elite and self.elite.kinds or {}) do
		local ring = s20[kind] and s20[kind].ring

		if ring then
			v1 = max(v1, (ring == "double" or ring == "crest") and 2 or 1)
		end
	end

	return v1
end

function M.ringShadowTexels(a1)
	local v1 = M.ringReach(a1)

	if v1 <= 0 then
		return 0, 0
	end

	return 2 * v1 + 2, v1
end

function M.drawRingShadow(unit, a1, a2, a3, a4, a5, a6)
	local valType = type(unit) == "table" and unit.endlessElite

	if not valType or valType.boss or not a1 or not a2 or not (a2 > 0) then
		return false
	end

	local v1, v2 = M.ringShadowTexels({
		elite = valType
	})

	if v1 <= 0 then
		return false
	end

	local gSlotUnitShadowSize = rawget(_G, "__slotUnitShadowSize")
	local v3, v4, v5 = pcall(gSlotUnitShadowSize, a1, a6)

	if not v3 or not v4 or not v5 then
		return false
	end

	local v6 = (unit.dying and (a6 and a6.dyingStrength or a6 and a6.strength) or a6 and a6.strength or 0.9) * (a5 or 1)
	local yOffsetPx = a6 and a6.yOffsetPx or 0
	local shadowPower = a1.shadowPower or a6 and a6.powerDefault or 2
	local v7 = (tonumber(a1.shadowOffsetXPx) or 0) * a2
	local v8 = (tonumber(a1.shadowOffsetYPx) or 0) * a2

	require("src.ui.widgets").shadow.draw(a3 + v7, a4 + yOffsetPx + v8 + v2 * a2, v4 + v1, v5, a2, v6, nil, shadowPower)

	return true
end

function M.portraitFit(a1, a2, a3, a4, a5, a6)
	local v1 = M.portraitScale(a1, a2)

	if not a3 or not a4 or not a3.h or not a3.w then
		return v1
	end

	local v2 = math.max(1, tonumber(rawget(_G, "__slotGameplayCanvasDensity")) or 1)
	local boss = a5 and a5.boss and 7 or M.ringReach(a5) * 2 + 1
	local v3 = math.min(v1, (a4.h - (a6 or 8)) / (a3.h + boss), a4.w / a3.w)

	return math.max(1, math.floor(v3 * v2 + 1e-06)) / v2
end

function M.drawPortrait(self, a1, img, a2, a3, a4, a5)
	if not self or not a1 or not img or not a2 then
		return
	end

	local unit = {
		x = 0,
		skin = a1,
		kind = a1,
		endlessDepth = self.depth or 1
	}

	if self.boss then
		unit.endlessBoss = {
			step = self.boss.step or 1
		}
	end

	if self.elite then
		unit.endlessElite = self.elite
	end

	M.drawPost(unit, img, a2, a3, a4, 0, a5, a5, 0, 0)
end

function M.warm()
	fn38()
	fn39()
	fn27()
end

local s34
local s35 = {}

local function fn42(a1)
	return {
		tonumber(a1:sub(1, 2), 16) / 255,
		tonumber(a1:sub(3, 4), 16) / 255,
		tonumber(a1:sub(5, 6), 16) / 255
	}
end

s35.STOPS = {
	fn42("ffffff"),
	fn42("ffe39a"),
	fn42("ffb15c"),
	fn42("ff7a45"),
	fn42("ff5e6c"),
	fn42("d65cf0")
}
s35.FLOOR = 0.85

function s35.heat(a1)
	return math.max(0, math.min(5, math.log(math.max(1, tonumber(a1) or 1)) / math.log(2)))
end

function s35.colour(a1)
	local v1 = s35.heat(a1)
	local STOPS = math.min(#s35.STOPS - 1, math.floor(v1) + 1)
	local v2 = math.max(0, math.min(1, v1 - (STOPS - 1)))
	local STOPS2 = s35.STOPS[STOPS]
	local STOPS3 = s35.STOPS[STOPS + 1]

	return {
		STOPS2[1] + (STOPS3[1] - STOPS2[1]) * v2,
		STOPS2[2] + (STOPS3[2] - STOPS2[2]) * v2,
		STOPS2[3] + (STOPS3[3] - STOPS2[3]) * v2
	}
end

function s35.strength(a1)
	return math.max(0, math.min(1, (s35.heat(a1) - 0.8) / 3))
end

local s36

local function fn43()
	if s36 == nil then
		local ok, res = pcall(love.graphics.newShader, "      extern float top;\n      extern float px;\n      extern float rows;\n      extern float t;\n      extern float k;\n      extern float lowK;\n      extern vec3 hot;\n      extern vec3 base;\n      vec4 effect(vec4 col, Image tex, vec2 tc, vec2 sc) {\n        vec4 g = Texel(tex, tc);\n        float r = floor((sc.y - top) / px);\n        float c = floor(sc.x / px);\n        float v = clamp(r / max(1.0, rows - 1.0), 0.0, 1.0);\n        float wave = 0.5 + 0.5 * sin(t * 2.2 + c * 1.7 + r * 0.9);\n        vec3 rgb = mix(base, hot, k * (1.0 - v) * (0.35 + 0.45 * wave));\n        rgb = mix(rgb, base * lowK, k * v);\n        float l = (g.r + g.g + g.b) / 3.0;\n        return vec4(mix(g.rgb, rgb, l), g.a * col.a);\n      }\n    ")

		s36 = ok and res or false
	end

	return s36 or nil
end

local proxy2 = setmetatable({}, {
	__mode = "k"
})

local function fn44(prevFont, a1)
	local v1 = proxy2[prevFont]

	if not v1 then
		v1 = {}
		proxy2[prevFont] = v1
	end

	if v1[a1] then
		return v1[a1][1], v1[a1][2]
	end

	local v2 = 0
	local v3 = math.max(1, prevFont:getHeight())
	local lg = love.graphics

	pcall(function()
		local v4 = math.max(1, prevFont:getWidth(a1))
		local v5 = math.max(1, prevFont:getHeight())
		local canvas = lg.newCanvas(v4, v5)

		lg.push("all")
		lg.setCanvas(canvas)
		lg.clear(0, 0, 0, 0)
		lg.origin()
		lg.setShader()
		lg.setFont(prevFont)
		lg.setColor(1, 1, 1, 1)
		lg.print(a1, 0, 0)
		lg.pop()

		local v6 = canvas:newImageData()
		local v7
		local v8

		for i = 0, v5 - 1 do
			for j = 0, v4 - 1 do
				local pxR, pxG, pxB, pxA = v6:getPixel(j, i)

				if pxA > 0.5 and pxR + pxG + pxB > 1.5 then
					v7 = v7 or i
					v8 = i

					break
				end
			end
		end

		canvas:release()

		if v7 then
			v2, v3 = v7, v8 - v7 + 1
		end
	end)

	v1[a1] = {
		v2,
		v3
	}

	return v2, v3
end

function s35.draw(a1, a2, a3, a4, a5, a6, a7)
	local lg = love.graphics

	a4 = a4 or 1
	a7 = a7 or 1

	local v1 = s35.colour(a5)
	local v2 = s35.strength(a5)
	local v3 = v2 > 0 and fn43()

	if not v3 then
		lg.setColor(v1[1], v1[2], v1[3], a7)
		lg.print(a1, a2, a3, 0, a4, a4)

		return
	end

	local prevFont = lg.getFont()
	local v4, v5 = fn44(prevFont, a1)
	local px, py = lg.transformPoint(a2, a3 + v4 * a4)
	local px2, py2 = lg.transformPoint(a2, a3 + (v4 + 1) * a4)
	local v6 = {
		math.min(1, v1[1] * 0.6 + 0.4),
		math.min(1, v1[2] * 0.6 + 0.37),
		math.min(1, v1[3] * 0.6 + 0.22)
	}

	v3:send("top", py)
	v3:send("px", math.max(1, py2 - py))
	v3:send("rows", v5)
	v3:send("t", a6 or 0)
	v3:send("k", v2)
	v3:send("lowK", s35.FLOOR)
	v3:send("hot", v6)
	v3:send("base", v1)

	local prevShader = lg.getShader()

	lg.setShader(v3)
	lg.setColor(1, 1, 1, a7)
	lg.print(a1, a2, a3, 0, a4, a4)
	lg.setShader(prevShader)
end

local s37 = s35
local s38
local s39 = {}

s39.ONSET, s39.BREATH, s39.RADIUS = 2.5, 3.2, 58
s39.LABEL_Y, s39.LABEL_SCALE, s39.LABEL_SHRINK = 77, 2, 0.75
s39.RING = {
	{
		0,
		-1
	},
	{
		-1,
		0
	},
	{
		1,
		0
	},
	{
		0,
		1
	}
}

local function fn45(a1, a2, a3)
	return {
		a1 / 255,
		a2 / 255,
		a3 / 255
	}
end

s39.EMBER, s39.CRIMSON = fn45(224, 96, 58), fn45(163, 42, 68)
s39.GOLD, s39.PALE = fn45(255, 207, 58), fn45(255, 241, 184)
s39.INK = fn45(46, 34, 47)

local s40 = "src/sprites/background/mainbackground/mainbackgroundpaperfront.png"

local function fn46(a1, a2, a3)
	if a1 < a2 then
		return a2
	elseif a3 < a1 then
		return a3
	end

	return a1
end

local function fn47(a1)
	a1 = fn46(a1, 0, 1)

	return a1 * a1 * (3 - 2 * a1)
end

local function fn48(a1, a2, a3)
	return {
		a1[1] + (a2[1] - a1[1]) * a3,
		a1[2] + (a2[2] - a1[2]) * a3,
		a1[3] + (a2[3] - a1[3]) * a3
	}
end

s39.mix = fn48

local s41

local function fn49()
	if s41 == nil then
		local ok, res = pcall(love.image.newImageData, s40)

		s41 = ok and res or false
	end

	return s41
end

local function fn50(a1, a2)
	if not s41 then
		return nil
	end

	local width = s41:getWidth() / 640
	local height = s41:getHeight() / 360
	local v1 = floor(a1 * width)
	local v2 = floor(a2 * height)

	if v1 < 0 or v2 < 0 or v1 >= s41:getWidth() or v2 >= s41:getHeight() then
		return nil
	end

	local pxR, pxG, pxB, pxA = s41:getPixel(v1, v2)

	return pxA > 0.5 and math.abs(pxR - s39.INK[1]) < 0.01 and math.abs(pxG - s39.INK[2]) < 0.01 and math.abs(pxB - s39.INK[3]) < 0.01
end

local s42

function s39.mask(rect)
	local v1 = floor(rect.x + 0.5)
	local v2 = floor(rect.y + 0.5)
	local v3 = max(1, floor(rect.w + 0.5))
	local v4 = max(1, floor(rect.h + 0.5))
	local v5 = v1 .. "," .. v2 .. "," .. v3 .. "," .. v4

	if s42 and s42.key == v5 then
		return s42.image, s42.data
	end

	local RADIUS = s39.RADIUS
	local imgData = love.image.newImageData(v3, v4)
	local v6 = fn49()

	imgData:mapPixel(function(a1, a2)
		local v7

		if v6 then
			v7 = fn50(v1 + a1, v2 + a2) == false
		else
			v7 = a1 < 20 and a2 < 20
		end

		if v7 then
			return 1, 1, 1, 0
		end

		local v8 = min(a1, v3 - 1 - a1)
		local v9 = min(a2, v4 - 1 - a2)
		local v10 = fn46(1 - min(v8, v9) / RADIUS, 0, 1)
		local v11 = fn46(1 - math.sqrt(v8 * v8 + v9 * v9) / (RADIUS * 1.6), 0, 1)

		return 1, 1, 1, max(v10^1.7, v11^1.4)
	end)

	local img = love.graphics.newImage(imgData)

	img:setFilter("nearest", "nearest")

	s42 = {
		key = v5,
		image = img,
		data = imgData
	}

	return img, imgData
end

function s39.multiplierText(a1, font)
	local hasGlyphs = font and font.hasGlyphs and font:hasGlyphs("×") and "×" or "x"

	if a1 < 10 then
		return hasGlyphs .. string.format("%.1f", a1)
	end

	if a1 < 1000 then
		return hasGlyphs .. tostring(floor(a1 + 0.5))
	end

	return hasGlyphs .. "999+"
end

function s39.density()
	local lg = love.graphics
	local v1 = lg.transformPoint(0, 0)
	local v2 = lg.transformPoint(1, 0)
	local prevCanvas = lg.getCanvas()
	local getDPIScale = prevCanvas and prevCanvas.getDPIScale and prevCanvas:getDPIScale() or lg.getDPIScale()

	return max(0.01, math.abs(v2 - v1) * getDPIScale)
end

function s39.labelScale(a1)
	a1 = max(0.01, tonumber(a1) or 1)

	local visualScale = require("src.game.unit_abilities").shrink_imprint.snapVisualScale(s39.LABEL_SHRINK, s39.LABEL_SCALE, a1)
	local v1 = s39.LABEL_SCALE * a1 * visualScale

	if visualScale < 1 and math.abs(v1 - floor(v1 + 0.5)) <= 0.001 then
		return s39.LABEL_SCALE * visualScale
	end

	return s39.LABEL_SCALE
end

function s39.state(self)
	local Overtime = require("src.game.combat").overtime

	if not self or not Overtime.active(self) then
		if self then
			self._overtimeLookT0 = nil
		end

		return 0, 0, 0, 1
	end

	local battleSpeedX1Now = require("src.game.combat").battle_speed.x1Now(self)

	self._overtimeLookT0 = self._overtimeLookT0 or battleSpeedX1Now

	local v1 = Overtime.damageMul(self)
	local judgement = self.judgement
	local v2 = judgement and fn46(tonumber(judgement.strength) or judgement.active and 1 or 0, 0, 1) or 0

	return fn47((battleSpeedX1Now - self._overtimeLookT0) / s39.ONSET), fn46(math.log(v1) / math.log(30), 0, 1), v2, v1, battleSpeedX1Now
end

function s39.draw(self, rect, a1)
	if not rect or not a1 then
		return
	end

	local v1, v2, v3, v4, v5 = s39.state(a1)

	if v1 <= 0 then
		return
	end

	local lg = love.graphics

	lg.push("all")

	local v6 = s39.mask(rect)
	local v7 = fn48(fn48(s39.EMBER, s39.CRIMSON, v2), fn48(s39.GOLD, s39.PALE, v2 * 0.5), v3)
	local v8 = 1 + 0.12 * sin(2 * pi * v5 / s39.BREATH)

	lg.setColor(v7[1], v7[2], v7[3], v1 * (0.28 + 0.27 * v2) * (1 - 0.35 * v3) * v8)
	lg.draw(v6, floor(rect.x + 0.5), floor(rect.y + 0.5))
	lg.setBlendMode("add")
	lg.setColor(v7[1], v7[2], v7[3], v1 * (0.16 + 0.2 * v2 + 0.12 * v3) * v8)
	lg.draw(v6, floor(rect.x + 0.5), floor(rect.y + 0.5))
	lg.setBlendMode("alpha")

	local font = self and self.font or lg.getFont()
	local v9 = s39.density()
	local v10 = s39.labelScale(v9)
	local text = require("src.data.language").getText("endless_overtime_label", _G.currentGameLang or "ko") .. " " .. s39.multiplierText(v4, font)

	lg.setFont(font)

	local width = font:getWidth(text) * v10
	local height = font:getHeight() * v10
	local v11 = floor((rect.x + (rect.w - width) / 2) * v9 + 0.5) / v9
	local v12 = floor((rect.y + s39.LABEL_Y - height / 2) * v9 + 0.5) / v9

	lg.setColor(s39.INK[1], s39.INK[2], s39.INK[3], v1)

	for i, item in ipairs(s39.RING) do
		lg.print(text, v11 + item[1] * v10, v12 + item[2] * v10, 0, v10, v10)
	end

	s37.draw(text, v11, v12, v10, v4, v5, v1)
	lg.pop()
end

local s43 = s39

M.heat = s37
M.overtime = s43
M.COLOR = s19
M.RING = s26
M.FILTER = s29

return M
