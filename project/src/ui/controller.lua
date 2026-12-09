if jit then
	jit.off(true, true)
end

local s1
local s2 = {
	PAD_BUTTONS = {
		"a",
		"b",
		"x",
		"y",
		"leftshoulder",
		"rightshoulder",
		"triggerleft",
		"triggerright",
		"back",
		"start",
		"leftstick",
		"rightstick"
	}
}
local seen = {}

for i, item in ipairs(s2.PAD_BUTTONS) do
	seen[item] = true
end

s2.PAD_BINDABLE = seen
s2.ACTIONS = {
	{
		id = "confirm",
		pad = "a",
		label = "controls_action_confirm"
	},
	{
		id = "back",
		pad = "b",
		label = "controls_action_back"
	},
	{
		id = "inspect",
		pad = "y",
		label = "controls_action_inspect"
	},
	{
		id = "spin",
		pad = "x",
		label = "controls_action_spin",
		keys = {
			"space",
			"s"
		}
	},
	{
		id = "absorb",
		pad = "leftshoulder",
		label = "controls_action_absorb",
		keys = {
			"a"
		}
	},
	{
		id = "battle",
		pad = "rightshoulder",
		label = "controls_action_battle",
		keys = {
			"return"
		}
	},
	{
		id = "shop",
		pad = "triggerleft",
		label = "controls_action_shop",
		keys = {
			"tab"
		}
	},
	{
		id = "stone",
		label = "controls_action_stone",
		keys = {
			"q"
		}
	},
	{
		id = "reroll",
		label = "upgrade_shopreroll_name",
		keys = {
			"r"
		}
	},
	{
		id = "nudge1",
		label = "controls_action_nudge1",
		keys = {
			"1"
		}
	},
	{
		id = "nudge2",
		label = "controls_action_nudge2",
		keys = {
			"2"
		}
	},
	{
		id = "nudge3",
		label = "controls_action_nudge3",
		keys = {
			"3"
		}
	},
	{
		pad = "triggerright",
		padLabel = "controls_action_fastforward_pad",
		id = "fastforward",
		label = "controls_action_fastforward",
		keys = {
			"f"
		}
	},
	{
		id = "synergy",
		pad = "rightstick",
		label = "controls_action_synergy",
		keys = {
			"e"
		}
	},
	{
		id = "dps",
		pad = "leftstick",
		label = "controls_action_dps",
		keys = {
			"d"
		}
	},
	{
		id = "codex",
		pad = "back",
		label = "upgrade_codex_name",
		keys = {
			"c"
		}
	},
	{
		label = "controls_action_pause",
		pad = "start",
		keyFixed = true,
		id = "pause",
		keys = {
			"escape"
		}
	},
	{
		developmentOnly = true,
		label = "controls_action_collection_edit",
		id = "collection_edit",
		keyFixed = true,
		keys = {
			"f2"
		}
	}
}

local s3 = {}

for j, item2 in ipairs(s2.ACTIONS) do
	s3[item2.id] = item2
end

s2.BY_ID = s3

local s4 = {
	numlock = true,
	application = true,
	menu = true,
	printscreen = true,
	rgui = true,
	lgui = true,
	unknown = true,
	pause = true,
	escape = true,
	scrolllock = true
}

for k = 1, 24 do
	s4["f" .. k] = true
end

local s5 = {}
local s6 = {}

local function fn1(a1)
	local v1 = {}

	for i5, item4 in ipairs(a1 or {}) do
		v1[i5] = item4
	end

	return v1
end

function s2.resetPad()
	for i5, item4 in ipairs(s2.ACTIONS) do
		s5[item4.id] = item4.pad
	end
end

function s2.resetKeys()
	for i5, item4 in ipairs(s2.ACTIONS) do
		if item4.keys then
			s6[item4.id] = fn1(item4.keys)
		end
	end
end

function s2.reset()
	s2.resetPad()
	s2.resetKeys()
end

function s2.isKeyReserved(key)
	if type(key) ~= "string" or key == "" then
		return true
	end

	return s4[key] == true
end

function s2.padButton(a1)
	return s5[a1]
end

function s2.keyList(a1)
	return s6[a1]
end

function s2.available(a1)
	local v1 = s3[a1]

	if not v1 then
		return false
	end

	if not v1.developmentOnly then
		return true
	end

	local v2 = love and love.filesystem

	return v2 and v2.getInfo and not v2.getInfo("release.flag", "file") and not v2.getInfo("build_release.flag", "file") or false
end

function s2.actionForPad(a1)
	for i5, item4 in ipairs(s2.ACTIONS) do
		if s5[item4.id] == a1 and s2.available(item4.id) then
			return item4.id
		end
	end

	return nil
end

function s2.actionForKey(key)
	if key == nil then
		return nil
	end

	for i5, item4 in ipairs(s2.ACTIONS) do
		local id = s6[item4.id]

		if id and s2.available(item4.id) then
			for i6, item5 in ipairs(id) do
				if item5 == key then
					return item4.id
				end
			end
		end
	end

	return nil
end

function s2.setPad(a1, a2)
	if not s3[a1] or not seen[a2] then
		return false
	end

	local v1 = s5[a1]

	if v1 == a2 then
		return true, nil
	end

	local v2 = s2.actionForPad(a2)

	s5[a1] = a2

	if v2 and v2 ~= a1 then
		s5[v2] = v1
	end

	return true, v2
end

function s2.setKey(a1, key)
	local v1 = s3[a1]

	if not v1 or not v1.keys or v1.keyFixed or s2.isKeyReserved(key) then
		return false
	end

	local v2 = s6[a1] or {}
	local v3 = s2.actionForKey(key)

	s6[a1] = {
		key
	}

	if v3 and v3 ~= a1 then
		local v4 = s3[v3]

		if v4 and v4.keyFixed then
			s6[a1] = v2

			return false
		end

		local list5 = {}

		for i5, item4 in ipairs(s6[v3] or {}) do
			if item4 ~= key then
				list5[#list5 + 1] = item4
			end
		end

		if #list5 == 0 and v2[1] and v2[1] ~= key then
			list5[1] = v2[1]
		end

		s6[v3] = list5
	end

	return true, v3
end

function s2.serialize()
	local v1 = {}
	local v2 = {}

	for i5, item4 in ipairs(s2.ACTIONS) do
		v1[item4.id] = s5[item4.id]

		if item4.keys and not item4.keyFixed then
			v2[item4.id] = fn1(s6[item4.id])
		end
	end

	return v1, v2
end

function s2.movedDefaults(self)
	if self.synergy ~= "back" or self.dps ~= "rightstick" then
		return self
	end

	local v1 = {}

	for k2, v in pairs(self) do
		if v == "leftstick" and k2 ~= "collection_edit" then
			return self
		end

		v1[k2] = v
	end

	v1.synergy, v1.dps = "rightstick", "leftstick"

	return v1
end

function s2.load(a1, a2)
	s2.reset()

	if type(a1) == "table" then
		a1 = s2.movedDefaults(a1)

		local seen3 = {}
		local v1 = true
		local v3 = {}
		local list5 = {}

		for i5, item4 in ipairs(s2.ACTIONS) do
			local id = a1[item4.id]

			if not item4.pad then
				-- block empty
			elseif id == nil then
				list5[#list5 + 1] = item4
			elseif type(id) ~= "string" or not seen[id] or seen3[id] then
				v1 = false

				break
			else
				seen3[id] = true
				v3[item4.id] = id
			end
		end

		if v1 then
			for i6, item5 in ipairs(list5) do
				local pad = item5.pad

				if seen3[pad] then
					pad = nil

					for i7, item6 in ipairs(s2.PAD_BUTTONS) do
						if not seen3[item6] then
							pad = item6

							break
						end
					end
				end

				if not pad then
					v1 = false

					break
				end

				seen3[pad] = true
				v3[item5.id] = pad
			end
		end

		if v1 then
			for k2, v in pairs(v3) do
				s5[k2] = v
			end
		end
	end

	if type(a2) == "table" then
		local seen4 = {}
		local v4 = true
		local v5 = {}
		local list6 = {}

		for i8, item7 in ipairs(s2.ACTIONS) do
			if item7.keys then
				local keys = item7.keyFixed and item7.keys or a2[item7.id]

				if keys == nil then
					list6[#list6 + 1] = item7
				elseif type(keys) ~= "table" then
					v4 = false

					break
				else
					local list7 = {}

					for i9, key in ipairs(keys) do
						if type(key) ~= "string" or seen4[key] or not item7.keyFixed and s2.isKeyReserved(key) then
							v4 = false

							break
						end

						seen4[key] = true
						list7[#list7 + 1] = key
					end

					if not v4 then
						break
					end

					v5[item7.id] = list7
				end
			end
		end

		if v4 then
			for i10, item8 in ipairs(list6) do
				local list8 = {}

				for i11, key2 in ipairs(item8.keys) do
					if not seen4[key2] then
						seen4[key2] = true
						list8[#list8 + 1] = key2
					end
				end

				v5[item8.id] = list8
			end

			for k3, v2 in pairs(v5) do
				s6[k3] = v2
			end
		end
	end
end

s2.reset()

local s7 = s2
local s8
local s9 = {}

local function fn2(a1, a2)
	local v1 = tonumber(a1:sub(1, 2), 16) / 255
	local v2 = tonumber(a1:sub(3, 4), 16) / 255
	local v3 = tonumber(a1:sub(5, 6), 16) / 255

	return {
		v1,
		v2,
		v3,
		a2 or 1
	}
end

local s10 = fn2("1c141f")
local unit = {
	fill = fn2("4b3f57"),
	hi = fn2("67597a"),
	lo = fn2("33293c"),
	out = s10
}
local s11 = {
	a = {
		fill = fn2("5b9e4f"),
		hi = fn2("80bf6c"),
		lo = fn2("3e7537"),
		out = s10,
		side = fn2("2c5428")
	},
	b = {
		fill = fn2("bf4f49"),
		hi = fn2("dc7569"),
		lo = fn2("8b3536"),
		out = s10,
		side = fn2("652628")
	},
	x = {
		fill = fn2("4a73bf"),
		hi = fn2("7097dc"),
		lo = fn2("33518d"),
		out = s10,
		side = fn2("253b67")
	},
	y = {
		fill = fn2("cda13a"),
		hi = fn2("e8c562"),
		lo = fn2("967427"),
		out = s10,
		side = fn2("6d541c")
	}
}
local unit2 = {
	fill = fn2("eee9c3"),
	hi = fn2("fbf7e2"),
	lo = fn2("bbb799"),
	out = fn2("3e3546")
}
local color = fn2("f7f1e0")
local s12 = fn2("ede6d0")
local s13 = fn2("2e222f")
local s14 = {
	a = fn2("9cc3f5"),
	b = fn2("f09a95"),
	x = fn2("e7a9e6"),
	y = fn2("79d3b6")
}

s9.SKINS = {
	"classic",
	"raised",
	"paper",
	"ink"
}

local seen2 = {}

for i2, item3 in ipairs(s9.SKINS) do
	seen2[item3] = true
end

local s15 = "classic"
local s16 = {
	a = fn2("3d7a33"),
	b = fn2("a53a35"),
	x = fn2("34599f"),
	y = fn2("94701c")
}
local s17 = {
	a = fn2("3f74b8"),
	b = fn2("bb4b45"),
	x = fn2("a2509f"),
	y = fn2("2f8e70")
}
local s18 = {
	fill = fn2("2b2131"),
	hi = fn2("2b2131"),
	lo = fn2("2b2131"),
	out = s10
}
local s19 = fn2("8e819b")

local function fn3(unit3, a1)
	return {
		depth = 2,
		fill = unit3.fill,
		hi = unit3.hi,
		lo = unit3.lo,
		out = unit3.out,
		side = a1
	}
end

local function fn4(a1, a2)
	return {
		fill = a1.fill,
		hi = a1.hi,
		lo = a1.lo,
		out = a1.out,
		edge = a2
	}
end

local function fn5(a1)
	if a1 == "raised" then
		return fn3(unit, fn2("2a2131")), s12, unit.lo
	end

	if a1 == "paper" then
		return unit2, s13, nil
	end

	if a1 == "ink" then
		return fn4(s18, s19), s12, nil
	end

	return unit, s12, unit.lo
end

local function fn6(a1)
	if a1 == "raised" then
		return fn3(unit2, fn2("8f8a6f")), s13
	end

	if a1 == "ink" then
		return fn4(s18, s19), s12
	end

	return unit2, s13
end

local s20 = {
	"...#####...",
	"..#######..",
	".#########.",
	"###########",
	"###########",
	"###########",
	"###########",
	"###########",
	".#########.",
	"..#######..",
	"...#####..."
}
local s21 = {
	"....#####....",
	"..#########..",
	".###########.",
	".###########.",
	"#############",
	"#############",
	"#############",
	"#############",
	"#############",
	".###########.",
	".###########.",
	"..#########..",
	"....#####...."
}
local s22 = {
	"..###########..",
	".#############.",
	"###############",
	"###############",
	"###############",
	"###############",
	"###############",
	".#############.",
	"..###########.."
}
local s23 = {
	"...#########...",
	".#############.",
	"###############",
	"###############",
	"###############",
	"###############",
	"###############",
	"###############",
	"###############",
	"###############",
	".#############."
}
local s24 = {
	"....###....",
	"....###....",
	"....###....",
	"....###....",
	"###########",
	"###########",
	"###########",
	"....###....",
	"....###....",
	"....###....",
	"....###...."
}
local s25 = {
	A = {
		".###.",
		"#...#",
		"#####",
		"#...#",
		"#...#"
	},
	B = {
		"####.",
		"#...#",
		"####.",
		"#...#",
		"####."
	},
	X = {
		"#...#",
		".#.#.",
		"..#..",
		".#.#.",
		"#...#"
	},
	Y = {
		"#...#",
		".#.#.",
		"..#..",
		"..#..",
		"..#.."
	}
}
local s26 = {
	a = {
		"#...#",
		".#.#.",
		"..#..",
		".#.#.",
		"#...#"
	},
	b = {
		".###.",
		"#...#",
		"#...#",
		"#...#",
		".###."
	},
	x = {
		"#####",
		"#...#",
		"#...#",
		"#...#",
		"#####"
	},
	y = {
		"...#...",
		"..#.#..",
		".#...#.",
		"#.....#",
		"#######"
	}
}
local s27 = {
	menu = {
		"#####",
		".....",
		"#####",
		".....",
		"#####"
	},
	view = {
		"#####..",
		"#...###",
		"#####.#",
		"..#...#",
		"..#####"
	},
	plus = {
		"..#..",
		"..#..",
		"#####",
		"..#..",
		"..#.."
	},
	minus = {
		".....",
		".....",
		"#####",
		".....",
		"....."
	},
	share = {
		"..#..",
		".###.",
		"#.#.#",
		"..#..",
		"..#.."
	},
	up = {
		"..#..",
		".###.",
		"#####",
		"..#..",
		"..#.."
	},
	down = {
		"..#..",
		"..#..",
		"#####",
		".###.",
		"..#.."
	},
	left = {
		"..#..",
		".##..",
		"#####",
		".##..",
		"..#.."
	},
	right = {
		"..#..",
		"..##.",
		"#####",
		"..##.",
		"..#.."
	}
}
local s28 = {
	".#####.",
	"#.....#",
	"#.....#",
	"#.....#",
	"#.....#",
	"#.....#",
	".#####."
}
local s29 = {
	A = {
		".#.",
		"#.#",
		"###",
		"#.#",
		"#.#"
	},
	B = {
		"##.",
		"#.#",
		"##.",
		"#.#",
		"##."
	},
	C = {
		".##",
		"#..",
		"#..",
		"#..",
		".##"
	},
	D = {
		"##.",
		"#.#",
		"#.#",
		"#.#",
		"##."
	},
	E = {
		"###",
		"#..",
		"##.",
		"#..",
		"###"
	},
	F = {
		"###",
		"#..",
		"##.",
		"#..",
		"#.."
	},
	G = {
		".##",
		"#..",
		"#.#",
		"#.#",
		".##"
	},
	H = {
		"#.#",
		"#.#",
		"###",
		"#.#",
		"#.#"
	},
	I = {
		"###",
		".#.",
		".#.",
		".#.",
		"###"
	},
	J = {
		"..#",
		"..#",
		"..#",
		"#.#",
		".#."
	},
	K = {
		"#.#",
		"#.#",
		"##.",
		"#.#",
		"#.#"
	},
	L = {
		"#..",
		"#..",
		"#..",
		"#..",
		"###"
	},
	M = {
		"#.#",
		"###",
		"###",
		"#.#",
		"#.#"
	},
	N = {
		"##.",
		"#.#",
		"#.#",
		"#.#",
		"#.#"
	},
	O = {
		".#.",
		"#.#",
		"#.#",
		"#.#",
		".#."
	},
	P = {
		"##.",
		"#.#",
		"##.",
		"#..",
		"#.."
	},
	Q = {
		".#.",
		"#.#",
		"#.#",
		"##.",
		".##"
	},
	R = {
		"##.",
		"#.#",
		"##.",
		"#.#",
		"#.#"
	},
	S = {
		".##",
		"#..",
		".#.",
		"..#",
		"##."
	},
	T = {
		"###",
		".#.",
		".#.",
		".#.",
		".#."
	},
	U = {
		"#.#",
		"#.#",
		"#.#",
		"#.#",
		"###"
	},
	V = {
		"#.#",
		"#.#",
		"#.#",
		"#.#",
		".#."
	},
	W = {
		"#.#",
		"#.#",
		"###",
		"###",
		"#.#"
	},
	X = {
		"#.#",
		"#.#",
		".#.",
		"#.#",
		"#.#"
	},
	Y = {
		"#.#",
		"#.#",
		".#.",
		".#.",
		".#."
	},
	Z = {
		"###",
		"..#",
		".#.",
		"#..",
		"###"
	},
	["0"] = {
		"###",
		"#.#",
		"#.#",
		"#.#",
		"###"
	},
	["1"] = {
		".#.",
		"##.",
		".#.",
		".#.",
		"###"
	},
	["2"] = {
		"##.",
		"..#",
		".#.",
		"#..",
		"###"
	},
	["3"] = {
		"##.",
		"..#",
		".#.",
		"..#",
		"##."
	},
	["4"] = {
		"#.#",
		"#.#",
		"###",
		"..#",
		"..#"
	},
	["5"] = {
		"###",
		"#..",
		"##.",
		"..#",
		"##."
	},
	["6"] = {
		".##",
		"#..",
		"###",
		"#.#",
		"###"
	},
	["7"] = {
		"###",
		"..#",
		".#.",
		".#.",
		".#."
	},
	["8"] = {
		"###",
		"#.#",
		"###",
		"#.#",
		"###"
	},
	["9"] = {
		"###",
		"#.#",
		"###",
		"..#",
		"##."
	},
	["-"] = {
		"...",
		"...",
		"###",
		"...",
		"..."
	},
	["+"] = {
		"...",
		".#.",
		"###",
		".#.",
		"..."
	},
	["."] = {
		"...",
		"...",
		"...",
		"...",
		".#."
	},
	[","] = {
		"...",
		"...",
		"...",
		".#.",
		"#.."
	},
	["/"] = {
		"..#",
		"..#",
		".#.",
		"#..",
		"#.."
	},
	["="] = {
		"...",
		"###",
		"...",
		"###",
		"..."
	},
	["["] = {
		"##.",
		"#..",
		"#..",
		"#..",
		"##."
	},
	["]"] = {
		".##",
		"..#",
		"..#",
		"..#",
		".##"
	},
	[";"] = {
		"...",
		".#.",
		"...",
		".#.",
		"#.."
	},
	["'"] = {
		".#.",
		".#.",
		"...",
		"...",
		"..."
	},
	["`"] = {
		"#..",
		".#.",
		"...",
		"...",
		"..."
	},
	["\\"] = {
		"#..",
		"#..",
		".#.",
		"..#",
		"..#"
	}
}

local function fn7(a1)
	local count = #a1

	if count == 0 then
		return 0
	end

	return count * 4 - 1
end

s9.textWidth = fn7

local function fn8(a1, unit3, a2)
	local count = #a1
	local v1 = #a1[1]
	local depth = unit3.depth or 0
	local v2 = v1 + 2
	local v3 = count + 2 + depth
	local imgData = love.image.newImageData(v2, v3)

	local function fn90(a3, a4)
		if a4 < 1 or a4 > count or a3 < 1 or a3 > v1 then
			return false
		end

		return a1[a4]:sub(a3, a3) == "#"
	end

	local function fn91(a3, a4)
		if depth <= 0 or fn90(a3, a4) then
			return false
		end

		for i12 = 1, depth do
			if fn90(a3, a4 - i12) then
				return true
			end
		end

		return false
	end

	local function fn92(a3, a4)
		return fn90(a3, a4) or fn91(a3, a4)
	end

	local function fn93(a3, a4, a5)
		if a3 >= 0 and a4 >= 0 and a3 < v2 and a4 < v3 then
			imgData:setPixel(a3, a4, a5[1], a5[2], a5[3], a5[4] or 1)
		end
	end

	for i5 = 0, v3 - 1 do
		for i6 = 0, v2 - 1 do
			if fn90(i6, i5) then
				local fill = unit3.fill
				local v4 = not fn90(i6 - 1, i5) or not fn90(i6 + 1, i5) or not fn90(i6, i5 - 1) or not fn90(i6, i5 + 1)

				if unit3.edge and v4 then
					fill = unit3.edge
				elseif not fn90(i6, i5 - 1) then
					fill = unit3.hi
				elseif not fn90(i6, i5 + 1) then
					fill = unit3.lo
				end

				fn93(i6, i5, fill)
			elseif fn91(i6, i5) then
				fn93(i6, i5, unit3.side)
			elseif fn92(i6 - 1, i5) or fn92(i6 + 1, i5) or fn92(i6, i5 - 1) or fn92(i6, i5 + 1) then
				fn93(i6, i5, unit3.out)
			end
		end
	end

	for i7, item4 in ipairs(a2 or {}) do
		local rows = item4.rows
		local color2 = item4.color
		local v5 = item4.x or 1
		local v6 = item4.y or 1

		if item4.shadow then
			for i8, row in ipairs(rows) do
				for i9 = 1, #row do
					if row:sub(i9, i9) == "#" then
						local v7 = rows[i8 + 1]
						local v8 = v7 and v7:sub(i9, i9) == "#"
						local v9 = v5 + i9 - 1
						local v10 = v6 + i8

						if not v8 and fn90(v9, v10) then
							fn93(v9, v10, item4.shadow)
						end
					end
				end
			end
		end

		for i10, row2 in ipairs(rows) do
			for i11 = 1, #row2 do
				if row2:sub(i11, i11) == "#" then
					fn93(v5 + i11 - 1, v6 + i10 - 1, color2)
				end
			end
		end
	end

	return imgData
end

local function fn9(a1)
	local v1 = {
		"",
		"",
		"",
		"",
		""
	}

	for i5 = 1, #a1 do
		local v2 = a1:sub(i5, i5)
		local v3 = s29[v2] or s29["-"]

		for i6 = 1, 5 do
			v1[i6] = v1[i6] .. v3[i6] .. (i5 < #a1 and "." or "")
		end
	end

	return v1
end

local function fn10(a1)
	local v1 = math.max(15, a1)
	local v2 = {}

	for i5, item4 in ipairs(s22) do
		local v3 = item4:find("#") - 1

		v2[i5] = string.rep(".", v3) .. string.rep("#", v1 - v3 * 2) .. string.rep(".", v3)
	end

	return v2
end

local function fn11(a1, a2, a3, a4)
	return math.floor((a1 - a3) / 2) + 1, math.floor((a2 - a4) / 2) + 1
end

local s30 = {
	xbox = {
		leftstick = "LS",
		triggerright = "RT",
		triggerleft = "LT",
		rightshoulder = "RB",
		leftshoulder = "LB",
		rightstick = "RS"
	},
	playstation = {
		leftstick = "L3",
		triggerright = "R2",
		triggerleft = "L2",
		rightshoulder = "R1",
		leftshoulder = "L1",
		rightstick = "R3"
	},
	nintendo = {
		leftstick = "LS",
		triggerright = "ZR",
		triggerleft = "ZL",
		rightshoulder = "R",
		leftshoulder = "L",
		rightstick = "RS"
	}
}

local function fn12(a1, a2, a3)
	local v1 = s25[a2:upper()]

	if a1 == "playstation" then
		local v2 = s26[a2]
		local v3 = 4
		local v4 = 4

		if a2 == "y" then
			v3, v4 = 3, 3
		end

		if a3 == "paper" then
			return fn8(s20, unit2, {
				{
					rows = v2,
					color = s17[a2],
					x = v3,
					y = v4
				}
			})
		elseif a3 == "ink" then
			return fn8(s20, fn4(s18, s14[a2]), {
				{
					rows = v2,
					color = s14[a2],
					x = v3,
					y = v4
				}
			})
		end

		return fn8(s20, fn5(a3), {
			{
				rows = v2,
				color = s14[a2],
				x = v3,
				y = v4
			}
		})
	elseif a1 == "nintendo" then
		local unit3, color2, v5 = fn5(a3)

		return fn8(s20, unit3, {
			{
				y = 4,
				x = 4,
				rows = v1,
				color = color2,
				shadow = v5
			}
		})
	end

	local unit4 = s11[a2]

	if a3 == "raised" then
		return fn8(s20, fn3(unit4, unit4.side), {
			{
				y = 4,
				x = 4,
				rows = v1,
				color = color,
				shadow = unit4.lo
			}
		})
	elseif a3 == "paper" then
		return fn8(s20, unit2, {
			{
				x = 4,
				y = 4,
				rows = v1,
				color = s16[a2]
			}
		})
	elseif a3 == "ink" then
		return fn8(s20, fn4(s18, unit4.fill), {
			{
				x = 4,
				y = 4,
				rows = v1,
				color = unit4.hi
			}
		})
	end

	return fn8(s20, unit4, {
		{
			y = 4,
			x = 4,
			rows = v1,
			color = color,
			shadow = unit4.lo
		}
	})
end

local function fn13(a1, a2, a3)
	if a2 == "a" or a2 == "b" or a2 == "x" or a2 == "y" then
		return fn12(a1, a2, a3)
	end

	local unit3, color2, v1 = fn5(a3)
	local v2 = s30[a1] or s30.xbox

	if a2 == "leftshoulder" or a2 == "rightshoulder" then
		local v3 = fn9(v2[a2])
		local v4 = fn10(fn7(v2[a2]) + 8)
		local v5, v6 = fn11(#v4[1], #v4, #v3[1], 5)

		return fn8(v4, unit3, {
			{
				rows = v3,
				color = color2,
				x = v5,
				y = v6,
				shadow = v1
			}
		})
	end

	if a2 == "triggerleft" or a2 == "triggerright" then
		local v7 = fn9(v2[a2])
		local v8 = fn11(#s23[1], #s23, #v7[1], 5)

		return fn8(s23, unit3, {
			{
				y = 4,
				rows = v7,
				color = color2,
				x = v8,
				shadow = v1
			}
		})
	end

	if a2 == "start" or a2 == "back" then
		if a1 == "playstation" then
			local v9 = a2 == "start" and s27.menu or s27.share

			return fn8(s22, unit3, {
				{
					y = 3,
					x = 6,
					rows = v9,
					color = color2,
					shadow = v1
				}
			})
		elseif a1 == "nintendo" then
			local v10 = a2 == "start" and s27.plus or s27.minus

			return fn8(s20, unit3, {
				{
					y = 4,
					x = 4,
					rows = v10,
					color = color2,
					shadow = v1
				}
			})
		end

		if a2 == "back" then
			return fn8(s20, unit3, {
				{
					y = 4,
					x = 3,
					rows = s27.view,
					color = color2,
					shadow = v1
				}
			})
		end

		return fn8(s20, unit3, {
			{
				y = 4,
				x = 4,
				rows = s27.menu,
				color = color2,
				shadow = v1
			}
		})
	end

	if a2 == "leftstick" or a2 == "rightstick" then
		local v11 = fn9(v2[a2])
		local v12, v13 = fn11(#s21[1], #s21, #v11[1], 5)

		return fn8(s21, unit3, {
			{
				rows = v11,
				color = color2,
				x = v12,
				y = v13,
				shadow = v1
			}
		})
	end

	if a2 == "lstick" or a2 == "rstick" then
		local v14 = a2 == "lstick" and "L" or "R"
		local color3 = a3 == "paper" and unit2.lo or a3 == "ink" and s19 or unit.hi

		return fn8(s20, unit3, {
			{
				x = 3,
				y = 3,
				rows = s28,
				color = color3
			},
			{
				y = 4,
				x = 5,
				rows = s29[v14],
				color = color2,
				shadow = v1
			}
		})
	end

	if a2 == "pad" then
		return fn8({
			"...#########...",
			".#############.",
			"###############",
			"###############",
			"###############",
			"#####.....#####",
			"####.......####",
			".##.........##."
		}, unit3, {
			{
				x = 3,
				y = 2,
				rows = {
					".#.",
					"###",
					".#."
				},
				color = color2
			},
			{
				x = 11,
				y = 2,
				rows = {
					".#.",
					"#.#",
					".#."
				},
				color = color2
			}
		})
	end

	if a2:sub(1, 4) == "dpad" or a2:sub(1, 2) == "dp" then
		local v15 = {}

		if a2 == "dpad" then
			v15 = {}
		elseif a2 == "dpad_ud" then
			v15 = {
				up = true,
				down = true
			}
		elseif a2 == "dpad_lr" then
			v15 = {
				right = true,
				left = true
			}
		else
			v15[a2:sub(3)] = true
		end

		local function fn90(a4)
			local v16 = {}

			for i5 = 1, 11 do
				v16[i5] = string.rep(".", 11)
			end

			local function fn91(a5, a6, a7, a8)
				for i6 = a6, a8 do
					local v17 = v16[i6]

					v16[i6] = v17:sub(1, a5 - 1) .. string.rep("#", a7 - a5 + 1) .. v17:sub(a7 + 1)
				end
			end

			if a4 == "up" then
				fn91(5, 1, 7, 3)
			elseif a4 == "down" then
				fn91(5, 9, 7, 11)
			elseif a4 == "left" then
				fn91(1, 5, 3, 7)
			elseif a4 == "right" then
				fn91(9, 5, 11, 7)
			end

			return v16
		end

		local list5 = {}

		for idx in pairs(v15) do
			list5[#list5 + 1] = {
				x = 1,
				y = 1,
				rows = fn90(idx),
				color = color2
			}
		end

		return fn8(s24, unit3, list5)
	end

	return fn8(s20, unit3, {
		{
			x = 5,
			y = 4,
			rows = s29["-"] or {
				"###"
			},
			color = color2
		}
	})
end

local s31 = {
	["end"] = "END",
	backspace = "BKSP",
	ralt = "ALT",
	kpenter = "ENTER",
	insert = "INS",
	rctrl = "CTRL",
	space = "SPACE",
	escape = "ESC",
	pagedown = "PGDN",
	pageup = "PGUP",
	["return"] = "ENTER",
	home = "HOME",
	delete = "DEL",
	capslock = "CAPS",
	tab = "TAB",
	lalt = "ALT",
	rshift = "SHIFT",
	lshift = "SHIFT",
	lctrl = "CTRL"
}
local s32 = {
	backspace = "DELETE",
	ralt = "OPTION",
	lalt = "OPTION",
	rgui = "CMD",
	lgui = "CMD",
	["return"] = "RETURN"
}

local function fn14()
	local platform = s9.platform

	if platform == nil and love.system and love.system.getOS then
		local ok, res = pcall(love.system.getOS)

		platform = ok and res or nil
	end

	return platform == "OS X"
end

local function fn15(a1)
	a1 = tostring(a1 or "")

	if s32[a1] and fn14() then
		return s32[a1]
	end

	if s31[a1] then
		return s31[a1]
	end

	local v1 = a1:match("^kp(.)$")

	if v1 then
		return "N" .. v1:upper()
	end

	local v2 = a1:upper()
	local v3 = ""

	for i5 = 1, #v2 do
		local v4 = v2:sub(i5, i5)

		if s29[v4] then
			v3 = v3 .. v4
		end

		if #v3 >= 5 then
			break
		end
	end

	if v3 == "" then
		v3 = "?"
	end

	return v3
end

s9.keyLabel = fn15

local function fn16(a1, a2)
	local unit3, color2 = fn6(a2)
	local v1 = s27[a1]

	if a1 == "up" or a1 == "down" or a1 == "left" or a1 == "right" then
		local v2 = fn10(13)

		for i5 = 1, #v2 do
			v2[i5] = v2[i5]:gsub("^%.%.", ".#"):gsub("%.%.$", "#.")
		end

		return fn8(v2, unit3, {
			{
				x = 5,
				y = 3,
				rows = v1,
				color = color2
			}
		})
	end

	local v3 = fn15(a1)
	local v4 = fn9(v3)
	local v5 = math.max(9, fn7(v3) + 6)
	local v6 = {}

	for i6 = 1, 9 do
		if i6 ~= 1 and i6 ~= 9 then
			v6[i6] = string.rep("#", v5)
		else
			v6[i6] = "." .. string.rep("#", v5 - 2) .. "."
		end
	end

	local v7 = fn11(v5, 9, #v4[1], 5)

	return fn8(v6, unit3, {
		{
			y = 3,
			rows = v4,
			color = color2,
			x = v7
		}
	})
end

local s33 = {
	radius = 2,
	padY = 2,
	padX = 3,
	face = fn2("120c14", 0.74),
	ink = fn2("f2efe6")
}

local function fn17(a1, a2, a3, a4, a5)
	if a1 < 0 or a2 < 0 or a3 <= a1 or a4 <= a2 then
		return false
	end

	if a5 <= 0 then
		return true
	end

	local v1 = a1 < a5 and a5 - a1 - 0.5 or a1 >= a3 - a5 and a1 + 0.5 - (a3 - a5) or nil
	local v2 = a2 < a5 and a5 - a2 - 0.5 or a2 >= a4 - a5 and a2 + 0.5 - (a4 - a5) or nil

	if not v1 or not v2 then
		return true
	end

	if a5 == 1 then
		return false
	end

	if a5 == 2 then
		return v1 < 1 and v2 < 1
	end

	return v1 * v1 + v2 * v2 <= a5 * a5
end

local s34

local function fn18(a1)
	if s34 == nil then
		local ok, res = pcall(love.graphics.newFont, "src/data/font/Galmuri9W.fnt")

		s34 = ok and res or false

		if s34 then
			s34:setFilter("nearest", "nearest")
		end
	end

	if not s34 then
		return nil
	end

	local width = s34:getWidth(a1) + 4
	local height = s34:getHeight() + 4
	local ok2, res2 = pcall(love.graphics.newCanvas, width, height)

	if not ok2 or not res2 then
		return nil
	end

	local lg = love.graphics

	lg.push("all")
	lg.setCanvas(res2)
	lg.origin()
	lg.setShader()
	lg.setScissor()
	lg.clear(0, 0, 0, 0)
	lg.setBlendMode("alpha")
	lg.setColor(1, 1, 1, 1)
	lg.setFont(s34)
	lg.print(a1, 2, 2)
	lg.pop()

	local ok3, res3 = pcall(res2.newImageData, res2)

	res2:release()

	if not ok3 or not res3 then
		return nil
	end

	local huge = math.huge
	local huge2 = math.huge
	local v1 = -1
	local v2 = -1
	local v3 = {}

	for i5 = 0, height - 1 do
		for i6 = 0, width - 1 do
			local pxR, pxG, pxB, pxA = res3:getPixel(i6, i5)

			if pxA > 0.5 then
				v3[i5] = v3[i5] or {}
				v3[i5][i6] = true

				if i6 < huge then
					huge = i6
				end

				if v1 < i6 then
					v1 = i6
				end

				if i5 < huge2 then
					huge2 = i5
				end

				if v2 < i5 then
					v2 = i5
				end
			end
		end
	end

	res3:release()

	if v1 < 0 then
		return nil
	end

	local v4 = {}

	for i7 = huge2, v2 do
		v4[i7 - huge2] = {}

		for i8 = huge, v1 do
			if v3[i7] and v3[i7][i8] then
				v4[i7 - huge2][i8 - huge] = true
			end
		end
	end

	return {
		w = v1 - huge + 1,
		h = v2 - huge2 + 1,
		rows = v4
	}
end

local function fn19(a1, a2)
	local v1 = s33
	local v2 = fn18(fn15(a1))

	if not v2 then
		return nil
	end

	local function fn90(a3, a4)
		return v2.rows[a4] ~= nil and v2.rows[a4][a3] == true
	end

	local v3 = v2.w + v1.padX * 2
	local v4 = v2.h + v1.padY * 2

	if v3 < v4 then
		v3 = v4

		if (v3 - v2.w) % 2 == 1 then
			v3 = v3 + 1
		end
	end

	if a2 == "even" and v3 % 2 == 1 or a2 == "odd" and v3 % 2 == 0 then
		v3 = v3 + 1
	end

	local v5 = math.ceil((v3 - v2.w) / 2)
	local imgData = love.image.newImageData(v3, v4)

	for i5 = 0, v4 - 1 do
		for i6 = 0, v3 - 1 do
			if fn17(i6, i5, v3, v4, v1.radius) then
				imgData:setPixel(i6, i5, v1.face[1], v1.face[2], v1.face[3], v1.face[4])
			end
		end
	end

	for i7 = 0, v2.h - 1 do
		for i8 = 0, v2.w - 1 do
			if fn90(i8, i7) then
				imgData:setPixel(v5 + i8, v1.padY + i7, v1.ink[1], v1.ink[2], v1.ink[3], 1)
			end
		end
	end

	return imgData
end

local s35 = {}

function s9.skin()
	return s15
end

function s9.setSkin(a1)
	if not seen2[a1] or a1 == s15 then
		return false
	end

	s15 = a1

	s9.clearCache()

	return true
end

function s9.imageData(a1, a2, a3)
	local ok, res = pcall(fn13, a1 or "xbox", tostring(a2 or ""), a3 or s15)

	return ok and res or nil
end

function s9.keyImageData(a1, a2)
	local ok, res = pcall(fn16, tostring(a1 or ""), a2 or s15)

	return ok and res or nil
end

local function fn20(a1)
	if not a1 or not love.graphics or not love.graphics.newImage then
		return false
	end

	local ok, res = pcall(love.graphics.newImage, a1)

	if not ok or not res then
		return false
	end

	res:setFilter("nearest", "nearest")

	return res
end

function s9.image(a1, a2)
	local v1 = "pad:" .. s15 .. ":" .. tostring(a1) .. ":" .. tostring(a2)
	local v2 = s35[v1]

	if v2 == nil then
		v2 = fn20(s9.imageData(a1, a2))
		s35[v1] = v2
	end

	return v2 or nil
end

function s9.keyImage(a1)
	local v1 = "key:" .. s15 .. ":" .. tostring(a1)
	local v2 = s35[v1]

	if v2 == nil then
		v2 = fn20(s9.keyImageData(a1))
		s35[v1] = v2
	end

	return v2 or nil
end

function s9.size(a1, a2)
	local v1 = s9.image(a1, a2)

	if not v1 then
		return 0, 0
	end

	return v1:getWidth(), v1:getHeight()
end

function s9.draw(a1, a2, a3, a4, a5)
	local v1 = s9.image(a1, a2)

	if not v1 then
		return 0, 0
	end

	love.graphics.setColor(1, 1, 1, a5 or 1)
	love.graphics.draw(v1, math.floor(a3 + 0.5), math.floor(a4 + 0.5))

	return v1:getWidth(), v1:getHeight()
end

s9.HUD_KEY_INK = s33.ink

function s9.hudKeyImageData(a1, a2)
	local ok, res = pcall(fn19, tostring(a1 or ""), a2)

	return ok and res or nil
end

function s9.hudKeyImage(a1, a2)
	local v1 = "hudkey:" .. tostring(a2 or "") .. ":" .. tostring(a1)
	local v2 = s35[v1]

	if v2 == nil then
		v2 = fn20(s9.hudKeyImageData(a1, a2))
		s35[v1] = v2
	end

	return v2 or nil
end

function s9.keySize(a1)
	local v1 = s9.keyImage(a1)

	if not v1 then
		return 0, 0
	end

	return v1:getWidth(), v1:getHeight()
end

function s9.drawKey(a1, a2, a3, a4)
	local v1 = s9.keyImage(a1)

	if not v1 then
		return 0, 0
	end

	love.graphics.setColor(1, 1, 1, a4 or 1)
	love.graphics.draw(v1, math.floor(a2 + 0.5), math.floor(a3 + 0.5))

	return v1:getWidth(), v1:getHeight()
end

function s9.keysWidth(a1)
	local total2 = 0

	for i5, item4 in ipairs(a1 or {}) do
		total2 = total2 + s9.keySize(item4) + (i5 > 1 and 3 or 0)
	end

	return total2
end

function s9.drawKeys(a1, a2, a3, a4)
	local v1 = a2

	for i5, item4 in ipairs(a1 or {}) do
		if i5 > 1 then
			v1 = v1 + 3
		end

		v1 = v1 + s9.drawKey(item4, v1, a3, a4)
	end

	return v1 - a2
end

function s9.clearCache()
	for k2, v in pairs(s35) do
		if v and v.release then
			pcall(v.release, v)
		end

		s35[k2] = nil
	end
end

local s36 = s9
local s37
local s38 = {}
local list = {}
local s39

s38.styleSetting = "auto"
s38.vibration = true

local s40 = {
	[1118] = "xbox",
	[1406] = "nintendo",
	[1356] = "playstation"
}

local function fn21(a1)
	if not a1 then
		return false
	end

	local ok, res = pcall(a1.isGamepad, a1)

	return ok and res == true
end

function s38.detectStyle(self)
	if not self then
		return "xbox"
	end

	if self.getDeviceInfo then
		local ok, res = pcall(self.getDeviceInfo, self)

		if ok and res and s40[res] then
			return s40[res]
		end
	end

	local ok2, res2 = pcall(self.getName, self)
	local v1

	v1 = ok2 and tostring(res2 or ""):lower() or ""

	if v1:find("dualsense") or v1:find("dualshock") or v1:find("playstation") or v1:find("ps4") or v1:find("ps5") or v1:find("ps3") then
		return "playstation"
	end

	if v1:find("nintendo") or v1:find("switch") or v1:find("joy%-con") or v1:find("pro controller") then
		return "nintendo"
	end

	return "xbox"
end

function s38.added(a1)
	if not fn21(a1) then
		return false
	end

	for i5, item4 in ipairs(list) do
		if item4 == a1 then
			return false
		end
	end

	list[#list + 1] = a1

	if not s39 then
		s39 = a1
	end

	return true
end

function s38.removed(a1)
	for i5 = #list, 1, -1 do
		if list[i5] == a1 then
			table.remove(list, i5)
		end
	end

	if s39 == a1 then
		s39 = list[1]
	end
end

function s38.touch(a1)
	if a1 and fn21(a1) then
		if s39 ~= a1 then
			s38.added(a1)
		end

		s39 = a1
	end
end

function s38.active()
	return s39
end

function s38.count()
	return #list
end

function s38.scan()
	if not love.joystick or not love.joystick.getJoysticks then
		return
	end

	local ok, res = pcall(love.joystick.getJoysticks)

	if not ok or type(res) ~= "table" then
		return
	end

	for i5, item4 in ipairs(res) do
		s38.added(item4)
	end
end

function s38.name()
	if not s39 then
		return nil
	end

	local ok, res = pcall(s39.getName, s39)

	return ok and res or nil
end

function s38.style()
	local styleSetting = s38.styleSetting

	if styleSetting == "xbox" or styleSetting == "playstation" or styleSetting == "nintendo" then
		return styleSetting
	end

	return s38.detectStyle(s39)
end

function s38.vibrate(a1, a2, a3)
	if not s38.vibration or not s39 then
		return false
	end

	if s39.isVibrationSupported then
		local ok, res = pcall(s39.isVibrationSupported, s39)

		if ok and not res then
			return false
		end
	end

	return (pcall(s39.setVibration, s39, a1 or 0, a2 or 0, a3 or 0.1))
end

function s38.stopVibration()
	for i5, item4 in ipairs(list) do
		pcall(item4.setVibration, item4)
	end
end

local s41 = s38
local s42
local s43 = {}
local s44 = 320
local s45 = 180
local s46
local total = 0
local s47
local s48
local list2 = {}

s43.speed = 0.5

local function fn22()
	local gUi = rawget(_G, "ui")
	local virtual = gUi and gUi.virtual

	return virtual and virtual.W or 640, virtual and virtual.H or 360
end

local function fn23()
	local gScreenScale = rawget(_G, "screenScale") or 1

	return rawget(_G, "screenScaleX") or gScreenScale, rawget(_G, "screenScaleY") or gScreenScale
end

function s43.toScreen(a1, a2)
	local v1, v2 = fn23()

	return a1 * v1 + (rawget(_G, "screenOffsetX") or 0), a2 * v2 + (rawget(_G, "screenOffsetY") or 0)
end

function s43.toVirtual(a1, a2)
	local v1, v2 = fn23()

	return (a1 - (rawget(_G, "screenOffsetX") or 0)) / math.max(0.0001, v1), (a2 - (rawget(_G, "screenOffsetY") or 0)) / math.max(0.0001, v2)
end

s43.stamp = 0

local function fn24()
	local v1, v2 = fn22()

	if s44 < 0 then
		s44 = 0
	elseif s44 > v1 - 2 then
		s44 = v1 - 2
	end

	if s45 < 0 then
		s45 = 0
	elseif s45 > v2 - 1 then
		s45 = v2 - 1
	end

	s43.stamp = s43.stamp + 1
end

function s43.get()
	return s44, s45
end

function s43.screen()
	local v1, v2 = s43.toScreen(s44, s45)

	return math.floor(v1 + 0.5), math.floor(v2 + 0.5)
end

function s43.syncFrom(a1, a2)
	s44, s45 = s43.toVirtual(a1, a2)

	fn24()

	s46 = nil
end

function s43.warp(a1)
	if not a1 then
		return
	end

	if love.window and love.window.hasFocus and not love.window.hasFocus() then
		return
	end

	local v1, v2 = s43.screen()

	if v1 == s47 and v2 == s48 then
		return
	end

	s47, s48 = v1, v2
	list2[#list2 + 1] = {
		v1,
		v2,
		love.timer.getTime()
	}

	if #list2 > 16 then
		table.remove(list2, 1)
	end

	pcall(a1, v1, v2)
end

function s43.isWarpEcho(a1, a2)
	local now = love.timer.getTime()

	for i5 = #list2, 1, -1 do
		local v1 = list2[i5]

		if now - v1[3] > 0.5 then
			break
		end

		if math.abs(a1 - v1[1]) <= 2 and math.abs(a2 - v1[2]) <= 2 then
			return true
		end
	end

	return false
end

function s43.set(a1, a2)
	s44, s45 = a1, a2

	fn24()

	s46 = nil
end

function s43.glideTo(a1, a2, a3)
	local v1, v2 = fn22()

	a1 = math.max(0, math.min(v1 - 2, a1))
	a2 = math.max(0, math.min(v2 - 1, a2))
	s46 = {
		t = 0,
		fx = s44,
		fy = s45,
		tx = a1,
		ty = a2,
		dur = a3 or 0.085
	}
end

function s43.isGliding()
	return s46 ~= nil
end

function s43.finishGlide()
	if s46 then
		s44, s45 = s46.tx, s46.ty
		s46 = nil

		fn24()
	end
end

function s43.follow(a1, a2)
	if not s46 then
		s44, s45 = a1, a2

		fn24()
	else
		s46.tx, s46.ty = a1, a2
	end
end

function s43.glideTarget()
	if s46 then
		return s46.tx, s46.ty
	end

	return s44, s45
end

function s43.speedMultiplier()
	local speed = tonumber(s43.speed) or 0.5

	if speed < 0 then
		speed = 0
	elseif speed > 1 then
		speed = 1
	end

	return 0.55 + speed * 1.2
end

function s43.update(a1, a2, a3, a4)
	local v1 = false
	local dist = math.sqrt(a2 * a2 + a3 * a3)
	local v2 = 0.2

	if s46 then
		if not (dist > 0.45) then
			s46.t = s46.t + a1

			local dur = math.min(1, s46.t / math.max(0.001, s46.dur))
			local v3 = 1 - (1 - dur) * (1 - dur) * (1 - dur)

			s44 = s46.fx + (s46.tx - s46.fx) * v3
			s45 = s46.fy + (s46.ty - s46.fy) * v3

			if dur >= 1 then
				s46 = nil
			end

			v1 = true
		else
			s46 = nil
		end
	end

	if not s46 and v2 < dist then
		local v4 = math.min(1, (dist - v2) / (1 - v2))
		local v5 = v4 * v4 * (0.35 + 0.65 * v4)

		if not (v4 > 0.92) then
			total = 0
		else
			total = total + a1
		end

		local v6 = 1 + math.min(0.55, math.max(0, total - 0.25) * 1.1)
		local v7 = v5 < 0.7 and (a4 or 1) or 1
		local v8 = 400 * s43.speedMultiplier() * v5 * v6 * v7

		s44 = s44 + a2 / dist * v8 * a1
		s45 = s45 + a3 / dist * v8 * a1
		v1 = true
	elseif dist <= v2 then
		total = 0
	end

	if v1 then
		fn24()
	end

	return v1
end

local s49 = s43
local s50
local s51 = {}
local list3 = {}
local s52 = {}

function s51.beginFrame()
	s52 = list3
	list3 = {}
end

function s51.add(a1, a2, a3, a4, weight, a5, a6)
	if not a3 or not a4 or not weight or not a5 or weight <= 0 or a5 <= 0 then
		return
	end

	local v1 = {
		group = a1,
		id = a2,
		x = a3,
		y = a4,
		w = weight,
		h = a5
	}

	if a6 then
		for k2, v in pairs(a6) do
			v1[k2] = v
		end
	end

	list3[#list3 + 1] = v1
end

function s51.list()
	if #list3 > 0 then
		return list3
	end

	return s52
end

function s51.group(a1, a2)
	a2 = a2 or {}

	for i5, item4 in ipairs(s51.list()) do
		if item4.group == a1 then
			a2[#a2 + 1] = item4
		end
	end

	return a2
end

function s51.find(a1)
	for i5, item4 in ipairs(s51.list()) do
		if item4.id == a1 then
			return item4
		end
	end

	return nil
end

local s53 = s51
local s54
local s55 = {}

s55.active = nil

local s56 = 5

function s55.start(a1, a2)
	s55.active = {
		waitRelease = true,
		armed = false,
		t = 0,
		action = a1,
		device = a2
	}
end

function s55.cancel()
	s55.active = nil
end

function s55.remaining()
	if not s55.active then
		return 0
	end

	return math.max(0, s56 - s55.active.t)
end

function s55.update(a1, dt)
	local active = s55.active

	if not active then
		return
	end

	active.t = active.t + a1

	if active.waitRelease and not dt and active.t > 0.08 then
		active.waitRelease = false
	end

	if active.t > 0.18 and not active.waitRelease then
		active.armed = true
	end

	if active.t >= s56 then
		s55.active = nil
	end
end

local s57 = s55
local M = {
	bindings = s7,
	glyphs = s36,
	device = s41,
	cursor = s49,
	marks = s53,
	capture = s57,
	ACTIONS = s7.ACTIONS
}

M.mode = "mouse"
M.hintAlpha = 0
M.keyHints = false
M.keyHintAlpha = 0
M.rightClickPin = true
M.dirty = false

function M.macTrackpad()
	if jit and jit.os == "OSX" then
		return true
	end

	return love and love.system and love.system.getOS and love.system.getOS() == "OS X" or false
end

function M.macControlClick()
	if not jit or jit.os ~= "OSX" then
		return false
	end

	local okFfi, ffi = pcall(require, "ffi")

	if not okFfi or not ffi then
		return false
	end

	pcall(ffi.cdef, "int SDL_SetHint(const char *name, const char *value);")

	local ok, res = pcall(function()
		return ffi.C.SDL_SetHint("SDL_MAC_CTRL_CLICK_EMULATE_RIGHT_CLICK", "1")
	end)

	return ok and res ~= 0
end

local s58 = {
	mouseTravel = 0,
	lastPadInputT = -1,
	dirtyT = 0,
	scrollT = 0,
	repeatT = 0,
	down = {},
	virtualDown = {},
	pressedAction = {},
	ctxCursor = {}
}
local s59 = {}

local function fn25()
	return love.timer and love.timer.getTime and love.timer.getTime() or 0
end

local function fn26(a1)
	return rawget(_G, a1)
end

local function fn27()
	return package.loaded["src.data.language"] or require("src.data.language")
end

local function fn28(a1)
	local v1 = fn26("currentGameLang") or "ko"
	local v2 = fn26("ui")

	if v2 and v2.menuSettings and v2.menuSettings.language then
		v1 = v2.menuSettings.language
	end

	return fn27().getText(a1, v1)
end

M.text = fn28

local function fn29()
	local v1 = fn26("playButtonClickSound")

	if v1 then
		pcall(v1)
	end
end

local function fn30()
	local v1 = fn26("playButtonHoverSound")

	if v1 then
		pcall(v1)
	end
end

function M.isPad()
	return M.mode == "pad"
end

function M.muteHover()
	if M.mode ~= "pad" then
		return false
	end

	if s58.pendingFocus then
		return true
	end

	local swallowHoverUntil = s58.swallowHoverUntil

	if swallowHoverUntil then
		s58.swallowHoverUntil = nil

		if swallowHoverUntil > fn25() then
			return true
		end
	end

	return false
end

function M.padStyle()
	return s41.style()
end

function M.actionGlyphImage(a1)
	local v1 = s7.padButton(a1)

	if not v1 then
		return nil
	end

	return s36.image(s41.style(), v1)
end

local function fn31(a1)
	if type(a1) == "string" and a1:sub(1, 1) == "@" then
		return s7.padButton(a1:sub(2))
	end

	return a1
end

function M.glyphRowSize(a1)
	local v1 = s41.style()
	local total2 = 0
	local v2 = 0

	for i5, item4 in ipairs(a1 or {}) do
		local v3, v4 = s36.size(v1, fn31(item4))

		total2 = total2 + v3 + (i5 > 1 and 1 or 0)

		if v2 < v4 then
			v2 = v4
		end
	end

	return total2, v2
end

function M.drawGlyphRow(a1, a2, a3, a4)
	local v1 = s41.style()
	local v2 = a2

	for i5, item4 in ipairs(a1 or {}) do
		if i5 > 1 then
			v2 = v2 + 1
		end

		v2 = v2 + s36.draw(v1, fn31(item4), v2, a3, a4 or 1)
	end

	return v2 - a2
end

local function fn32()
	if s59.installed or not love.mouse then
		return
	end

	s59.installed = true
	s59.getPosition = love.mouse.getPosition
	s59.getX = love.mouse.getX
	s59.getY = love.mouse.getY
	s59.setPosition = love.mouse.setPosition
	s59.isDown = love.mouse.isDown

	local v1 = -100000

	function love.mouse.getPosition()
		if M.mode == "pad" then
			if s58.parked then
				return v1, v1
			end

			return s49.screen()
		end

		return s59.getPosition()
	end

	function love.mouse.getX()
		if M.mode == "pad" then
			if s58.parked then
				return v1
			end

			return (s49.screen())
		end

		return s59.getX()
	end

	function love.mouse.getY()
		if M.mode == "pad" then
			if s58.parked then
				return v1
			end

			local v2, v3 = s49.screen()

			return v3
		end

		return s59.getY()
	end

	function love.mouse.setPosition(a1, a2)
		s49.syncFrom(a1, a2)

		return s59.setPosition(a1, a2)
	end

	function love.mouse.isDown(...)
		for i5 = 1, select("#", ...) do
			if s58.virtualDown[select(i5, ...)] then
				return true
			end
		end

		return s59.isDown(...)
	end
end

function M.realMousePosition()
	if s59.getPosition then
		return s59.getPosition()
	end

	return love.mouse.getPosition()
end

local function fn33(a1)
	if M.mode == a1 then
		return
	end

	if a1 == "pad" then
		local px, py = M.realMousePosition()

		s49.syncFrom(px, py)

		s58.realX, s58.realY = px, py
		s58.mouseTravel = 0
		s58.padWoke = true
		s58.settingsFocus = nil
	else
		s58.parked = false

		for idx in pairs(s58.virtualDown) do
			s58.virtualDown[idx] = nil
		end
	end

	M.mode = a1
end

M.setMode = fn33

function M.serialize()
	local v1, v2 = s7.serialize()

	return {
		pad = v1,
		keys = v2,
		vibration = s41.vibration ~= false,
		cursorSpeed = s49.speed,
		glyphs = s41.styleSetting,
		keyHints = M.keyHints == true,
		rightClickPin = M.rightClickPin ~= false
	}
end

function M.load(self)
	M.resetToDefaults()

	if type(self) ~= "table" then
		return
	end

	s7.load(self.pad, self.keys)

	s41.vibration = self.vibration ~= false

	local cursorSpeed = tonumber(self.cursorSpeed)

	if cursorSpeed and cursorSpeed == cursorSpeed then
		s49.speed = math.max(0, math.min(1, cursorSpeed))
	end

	local glyphs = self.glyphs

	if glyphs == "auto" or glyphs == "xbox" or glyphs == "playstation" or glyphs == "nintendo" then
		s41.styleSetting = glyphs
	end

	M.keyHints = self.keyHints == true
	M.rightClickPin = self.rightClickPin ~= false
end

function M.resetToDefaults()
	s7.reset()

	s41.vibration = true
	s49.speed = 0.5
	s41.styleSetting = "auto"
	M.keyHints = false
	M.rightClickPin = true
end

local function fn34()
	M.dirty = true
	s58.dirtyT = 0
end

M.markDirty = fn34

local s60 = {
	spin = {
		0.16,
		0.08,
		0.07
	},
	win = {
		0.22,
		0.32,
		0.14
	},
	jackpot = {
		0.5,
		0.6,
		0.32
	},
	damage = {
		0.45,
		0.28,
		0.2
	},
	victory = {
		0.3,
		0.42,
		0.42
	},
	defeat = {
		0.65,
		0.5,
		0.55
	},
	drop = {
		0.1,
		0,
		0.05
	},
	absorb = {
		0.28,
		0.3,
		0.16
	},
	nudge = {
		0.12,
		0.12,
		0.06
	},
	deny = {
		0.1,
		0.16,
		0.07
	},
	test = {
		0.35,
		0.35,
		0.2
	}
}

function M.rumble(a1)
	if M.mode ~= "pad" then
		return false
	end

	local v1 = s60[a1]

	if not v1 then
		return false
	end

	return s41.vibrate(v1[1], v1[2], v1[3])
end

local s61 = {}

local function fn35()
	local v1 = s61
	local v2 = fn26("slot")
	local v3 = fn26("battlefield")
	local v4 = fn26("drag")
	local v5 = v2 and v2.spin and v2.spin.active == true or false
	local v6 = v2 and v2.result and v2.result.winSeq and v2.result.winSeq.active == true or false
	local v7 = false

	for i5, reel in ipairs(v2 and v2.reels or {}) do
		if reel and reel.nudge and reel.nudge.active then
			v7 = true
		end
	end

	local v8 = v4 and v4.active == true or false
	local baseHP = v3 and tonumber(v3.baseHP) or nil
	local v9 = v3 and v3.gameOver == true or false
	local v10 = fn26("ui")
	local t0 = v10 and v10._shopFundsDeny and v10._shopFundsDeny.t0 or nil

	if v1.init and M.mode == "pad" then
		if t0 and t0 ~= v1.denyT then
			M.rumble("deny")
		end

		if v5 and not v1.spinning then
			M.rumble("spin")
		end

		if v6 and not v1.winning then
			M.rumble("win")
		end

		if v7 and not v1.nudging then
			M.rumble("nudge")
		end

		if v1.dragging and not v8 then
			M.rumble("drop")
		end

		if baseHP and v1.hp and baseHP < v1.hp and v3 == v1.bf then
			M.rumble("damage")
		end

		if v9 and not v1.over and v3 == v1.bf then
			M.rumble(v3.gameClear and "victory" or "defeat")
		end
	end

	v1.init = true
	v1.spinning, v1.winning, v1.nudging, v1.dragging = v5, v6, v7, v8
	v1.hp, v1.over, v1.bf = baseHP, v9, v3
	v1.denyT = t0
end

local function fn36(a1, ...)
	s58.synth = (s58.synth or 0) + 1

	local ok, res = pcall(a1, ...)

	s58.synth = s58.synth - 1

	if not ok then
		error(res, 0)
	end
end

function M.isSynthesizing()
	return (s58.synth or 0) > 0
end

local function fn37(a1)
	s49.finishGlide()
	s49.warp(s59.setPosition)

	local v1, v2 = s49.screen()

	s58.virtualDown[a1] = true

	if love.mousepressed then
		fn36(love.mousepressed, v1, v2, a1, false, 1)
	end
end

local function fn38(a1)
	if not s58.virtualDown[a1] then
		return
	end

	local v1, v2 = s49.screen()

	s58.virtualDown[a1] = nil

	if love.mousereleased then
		fn36(love.mousereleased, v1, v2, a1, false, 1)
	end
end

s58.frame = 0
s58.mouseQueue = {}

local function fn39(a1, a2)
	s58.mouseQueue[#s58.mouseQueue + 1] = {
		kind = a1,
		button = a2,
		frame = s58.frame
	}
end

local function fn40(a1)
	if s49.isGliding() or s49.stamp ~= s58.seenStamp then
		s49.finishGlide()
		s49.warp(s59.setPosition)
		fn39("press", a1)
	elseif #s58.mouseQueue > 0 then
		fn39("press", a1)
	else
		fn37(a1)
	end
end

local function fn41(a1)
	if #s58.mouseQueue > 0 then
		fn39("release", a1)
	else
		fn38(a1)
	end
end

local function fn42()
	while #s58.mouseQueue > 0 do
		local mouseQueue = s58.mouseQueue[1]

		if s58.frame < mouseQueue.frame + 2 then
			return
		end

		table.remove(s58.mouseQueue, 1)

		if mouseQueue.kind ~= "press" then
			fn38(mouseQueue.button)
		else
			fn37(mouseQueue.button)
		end
	end
end

local function fn43(a1, a2)
	local v1, v2 = s49.toScreen(a1, a2)
	local v3, v4 = math.floor(v1 + 0.5), math.floor(v2 + 0.5)
	local v5 = fn26("tooltip")

	if v5 then
		v5.candidate = nil
	end

	if love.mousepressed then
		fn36(love.mousepressed, v3, v4, 1, false, 1)
	end

	if love.mousereleased then
		fn36(love.mousereleased, v3, v4, 1, false, 1)
	end
end

M.clickAt = fn43

local function fn44(rect)
	return rect.x + rect.w * 0.5, rect.y + rect.h * 0.5
end

local function pointInRect(rect, my, rect2)
	return rect and my >= rect.x and my <= rect.x + rect.w and rect2 >= rect.y and rect2 <= rect.y + rect.h
end

local s62 = {}

M.bridge = s62

local function fn45()
	return package.loaded["src.ui.mainmenu"]
end

local function fn46()
	return package.loaded["src.ui.upgrade"]
end

local function fn47()
	local v1 = fn26("ui")

	if not v1 then
		return nil
	end

	if fn26("phase") == "menu" then
		local menuSettingsOverlayState = v1.menuSettingsOverlayState

		if menuSettingsOverlayState and menuSettingsOverlayState.open == true then
			return menuSettingsOverlayState, "menu"
		end

		return nil
	end

	local pauseOverlayState = v1.pauseOverlayState

	if pauseOverlayState and pauseOverlayState.active == true and pauseOverlayState.settingsMode == true then
		return pauseOverlayState, "pause"
	end

	return nil
end

s62.settingsState = fn47

function s62.detect()
	local v1 = fn26("ui")
	local v2 = fn26("phase")
	local v3 = fn26("StartupSplash")

	if v3 and v3.isActive and v3.isActive() then
		return "splash"
	end

	if not v1 then
		return "none"
	end

	if v2 == "menu" then
		local v4 = fn45()

		if v4 and v4.exitConfirm and v4.exitConfirm.active then
			return "confirm"
		end

		if fn47() then
			return "settings"
		end

		local loaded = package.loaded["src.ui.ranking"]

		if loaded and loaded.isOpen and loaded.isOpen() then
			return "ranking"
		end

		local loaded2 = package.loaded["src.ui.achievements"]

		if loaded2 and loaded2.isOpen and loaded2.isOpen() then
			return "achievements"
		end

		if v4 and v4.isCollectionOpen and v4.isCollectionOpen() then
			return "collection"
		end

		if v4 and v4.stageSelect and v4.stageSelect.active then
			return "stage"
		end

		if v4 and v4.isModeSelectOpen and v4.isModeSelectOpen() then
			return "mode"
		end

		return "menu"
	elseif v2 == "upgrade" then
		return "upgrade"
	end

	local v5 = fn45()

	if v5 and v5.isCollectionOpen and v5.isCollectionOpen() then
		return "collection"
	end

	local restartConfirm = v1._restartConfirm

	if restartConfirm and restartConfirm.active then
		return "confirm"
	end

	if fn47() then
		return "settings"
	end

	local pauseOverlayState = v1.pauseOverlayState

	if pauseOverlayState and pauseOverlayState.active then
		return "pause"
	end

	local v6 = fn26("battlefield")
	local loaded3 = package.loaded["src.ui.ranking"]

	if loaded3 and loaded3.isOpen and loaded3.isOpen() then
		return "ranking"
	end

	if v6 and v6.gameOver then
		return "gameover"
	end

	local v7 = fn26("Tutorial")

	if v7 and v7.isActive and v7.isActive() then
		return "tutorial"
	end

	if v1._coreSelect and v1._coreSelect.active then
		return "core"
	end

	if v6 and (v6.classSelect or v6.awakeningModal or v6.imprintModal and v6.imprintModal.active) then
		return "modal"
	end

	return "game"
end

local s63 = {
	pause = true,
	stage = true,
	menu = true,
	confirm = true,
	collection = true,
	core = true,
	tutorial = true,
	settings = true,
	gameover = true,
	mode = true
}
local s64 = {
	upgrade = true,
	modal = true
}
local s65 = {
	ranking = true,
	achievements = true
}

local function fn48(a1, rect, a2, a3)
	if rect and rect.x and rect.y and rect.w and rect.h and rect.w > 0 and rect.h > 0 then
		local v1 = {
			x = rect.x,
			y = rect.y,
			w = rect.w,
			h = rect.h,
			id = a2
		}

		if a3 then
			for k2, v in pairs(a3) do
				v1[k2] = v
			end
		end

		a1[#a1 + 1] = v1
	end
end

local function fn49(a1, a2)
	for i5, item4 in ipairs(s53.list()) do
		if item4.group == a2 and not item4.noFocus then
			a1[#a1 + 1] = item4
		end
	end
end

local function fn50(a1)
	local v1 = fn45()
	local stageSelect = v1 and v1.stageSelect

	if not stageSelect then
		return
	end

	if stageSelect.machineActive then
		require("src.ui.flow").machine_select.padTargets(function(a2)
			a1[#a1 + 1] = a2
		end)
	elseif stageSelect.diffActive then
		for i5, rect in ipairs(stageSelect.diffRects or {}) do
			if not rect.hidden then
				fn48(a1, rect, "diff" .. i5, {
					order = i5
				})
			end
		end

		if v1.getRunSave and v1.getRunSave(stageSelect.selectedStage) then
			fn48(a1, stageSelect.saveSlotRect, "save", {
				order = 0
			})
		end
	else
		for i6, rect2 in ipairs(stageSelect.stageRects or {}) do
			fn48(a1, rect2, "stage" .. i6, {
				order = i6
			})
		end
	end

	if stageSelect.back then
		fn48(a1, stageSelect.back.rect, "back")
	end
end

local function fn51()
	local v1 = fn26("__slotPadSettingsView") and fn26("__slotPadSettingsView")()

	if not v1 then
		return nil
	end

	local v2 = {}
	local rowH = v1.rowH or 26

	for i5, item4 in ipairs(v1.items or {}) do
		local v3 = v1.cy + (i5 - 1) * rowH - (v1.scrollY or 0)
		local v4 = v1.cx + v1.cw * 0.5
		local v5 = v3 + rowH * 0.5
		local v6 = fn26("__slotSettingsRowAnchor")

		if v6 then
			local v7, v8 = v6(item4, v1.cx, v1.cw, v3, v1.hasScrollbar, v1.items)

			if v7 then
				v4, v5 = v7, v8
			end
		end

		v2[i5] = {
			item = item4,
			index = i5,
			x = v1.cx,
			y = v3,
			w = v1.cw,
			h = rowH,
			fx = v4,
			fy = v5
		}
	end

	v1.rows = v2

	return v1
end

s62.settingsRows = fn51

function s62.targets(ctx)
	local list5 = {}
	local v1 = fn26("ui")

	if ctx == "menu" then
		local v2 = fn45()

		if v2 then
			for i5, button in ipairs(v2.buttons or {}) do
				fn48(list5, button.rect, "menu" .. i5, {
					order = i5
				})
			end

			fn48(list5, v2.upgradeRect, "upgrade", {
				order = 10
			})
			fn48(list5, v2.collectionRect, "collection", {
				order = 11
			})
			fn48(list5, v2.achievementRect, "achievement", {
				order = 12
			})
			fn48(list5, v2.discordRect, "discord", {
				order = 13
			})
		end
	elseif ctx == "stage" then
		fn50(list5)
		fn49(list5, "stage")
	elseif ctx == "mode" then
		local v3 = fn45()

		if v3 and v3.modePadTargets then
			v3.modePadTargets(function(a1)
				list5[#list5 + 1] = a1
			end)
		end
	elseif ctx == "collection" then
		fn49(list5, "collection")
	elseif ctx == "confirm" then
		local v4 = fn45()
		local v5 = fn26("phase") == "menu" and v4 and v4.exitConfirm or v1 and v1._restartConfirm

		if v5 then
			fn48(list5, v5.rectYes, "yes", {
				order = 1
			})
			fn48(list5, v5.rectNo, "no", {
				order = 2,
				default = true
			})
		end
	elseif ctx == "pause" then
		fn49(list5, "pause")
	elseif ctx == "gameover" then
		local gameOverButtons = v1 and v1.gameOverButtons

		if gameOverButtons then
			fn48(list5, gameOverButtons.replay, "replay", {
				order = 1
			})
			fn48(list5, gameOverButtons.upgrade, "upgrade", {
				order = 2
			})
			fn48(list5, gameOverButtons.main, "main", {
				order = 3
			})
			fn48(list5, gameOverButtons.rank, "rank", {
				order = 4
			})
			fn48(list5, gameOverButtons.rankLine, "rankLine", {
				order = 5
			})
		end

		local v6 = fn26("__slotPadResultTargets")

		if v6 then
			v6(list5)
		end
	elseif ctx == "ranking" then
		fn49(list5, "ranking")
	elseif ctx == "achievements" then
		fn49(list5, "achievements")
	elseif ctx == "tutorial" then
		local v7 = fn26("Tutorial")

		if v7 and v7.padTargets then
			for i6, padTarget in ipairs(v7.padTargets(v1)) do
				list5[#list5 + 1] = padTarget
			end
		end
	elseif ctx == "modal" or ctx == "core" then
		fn49(list5, "modal")

		local v8 = fn26("__slotPadModalTargets")

		if v8 then
			v8(list5)
		end
	elseif ctx == "upgrade" then
		local v9 = fn46()

		if v9 and v9.getPadTargets then
			local v10 = v1 and v1.virtual and v1.virtual.W or 640
			local v11 = v1 and v1.virtual and v1.virtual.H or 360
			local v12
			local huge = math.huge

			for i7, getPadTarget in ipairs(v9.getPadTargets() or {}) do
				list5[#list5 + 1] = getPadTarget

				if getPadTarget.id ~= "back" and getPadTarget.id ~= "sandbox_unlock_all" then
					local v13 = (getPadTarget.x + getPadTarget.w * 0.5 - v10 * 0.5)^2 + (getPadTarget.y + getPadTarget.h * 0.5 - v11 * 0.5)^2

					if v13 < huge then
						v12, huge = getPadTarget, v13
					end
				end
			end

			if v12 then
				v12.default = true
			end
		end
	elseif ctx == "game" then
		if not v1 or not v1._stoneActivated or not v1._stoneActivated.active then
			fn49(list5, "hud")
		end

		local v14 = fn26("__slotPadGameTargets")

		if v14 then
			v14(list5)
		end
	end

	return list5
end

local function fn52(target)
	if target.fx and target.fy then
		return target.fx, target.fy
	end

	return fn44(target)
end

function s62.pick(targets, px, py, a1, a2, a3)
	local v1
	local huge = math.huge
	local v2 = fn26("ui")
	local v3 = v2 and v2.virtual and v2.virtual.W or 640
	local v4 = v2 and v2.virtual and v2.virtual.H or 360

	for i5, target in ipairs(targets) do
		local v5, v6 = fn52(target)

		if target ~= a3 and v5 >= 0 and v6 >= 0 and v5 < v3 and v6 < v4 then
			local v7 = math.max(target.x, math.min(px, target.x + target.w))
			local v8 = math.max(target.y, math.min(py, target.y + target.h))
			local v9 = v5 - px
			local v10 = v6 - py
			local v11 = v9 * a1 + v10 * a2

			if v11 > 3 then
				local v12 = (v7 - px) * a1 + (v8 - py) * a2
				local v13 = math.max(v12, v11 * 0.35)
				local v14 = math.abs(v9 * a2 - v10 * a1)
				local v15

				if a1 ~= 0 then
					v15 = py >= target.y and py <= target.y + target.h
				else
					v15 = px >= target.x and px <= target.x + target.w
				end

				local v16 = v13 + v14 * (v15 and 0.6 or 2)

				if v14 > v11 * 3 then
					v16 = v16 + 1000
				end

				if v16 < huge then
					v1, huge = target, v16
				end
			end
		end
	end

	return v1
end

function s62.at(targets, px, py)
	for i5 = #targets, 1, -1 do
		local rect = targets[i5]

		if pointInRect(rect, px, py) then
			return rect
		end
	end

	return nil
end

local function fn53(targets)
	local v1

	for i5, item4 in ipairs(targets) do
		if item4.default then
			return item4
		end

		if not v1 or (item4.order or 99) < (v1.order or 99) then
			v1 = item4
		end
	end

	return v1
end

s62.defaultTarget = fn53

local function fn54(a1)
	if M.mode ~= "pad" then
		return
	end

	s58.parked = true
	s58.parkHoldUntil = math.max(s58.parkHoldUntil or 0, fn25() + (a1 or 1.2))
end

local list4 = {}

for i3 = -16, 16, 2 do
	for i4 = -14, 14, 2 do
		list4[#list4 + 1] = {
			i4,
			i3,
			i4 * i4 + i3 * i3
		}
	end
end

table.sort(list4, function(a, b)
	return a[3] < b[3]
end)

local function fn55(id, a1, a2)
	local v1 = fn26("tooltip")
	local v2 = fn26("battlefield")

	if not v1 or not v1.probeUnit or not v2 then
		return nil
	end

	local v3 = v1:probeUnit(v2, a1, a2)

	return v3 ~= nil and v3.ref == id
end

local function fn56(target)
	local v1, v2 = fn52(target)

	if fn55(target.id, v1, v2) == nil then
		return v1, v2
	end

	local id = target.id
	local v3

	for i5, item4 in ipairs(list4) do
		local v4 = v1 + item4[1]
		local v5 = v2 + item4[2]

		if fn55(id, v4, v5) then
			v3 = v3 or {
				v4,
				v5
			}

			if fn55(id, v4 - 3, v5) and fn55(id, v4 + 3, v5) and fn55(id, v4, v5 - 3) and fn55(id, v4, v5 + 3) then
				return v4, v5
			end
		end
	end

	if v3 then
		return v3[1], v3[2]
	end

	return v1, v2
end

local function fn57(target, a1)
	if not target then
		return false
	end

	s58.parkHoldUntil = nil

	local v1, v2 = fn52(target)

	s58.focusUnit = nil

	if target.group == "unit" then
		v1, v2 = fn56(target)

		local v3, v4 = fn52(target)

		s58.focusUnit = target.id
		s58.focusUnitOffset = {
			v1 - v3,
			v2 - v4
		}
	end

	s58.focusAnchor = {
		v1,
		v2
	}

	s49.set(v1, v2)

	s58.parked = false
	s58.focusId = target.id

	return true
end

local function fn58(ctx)
	if not s58.focusId or ctx == "settings" or not s63[ctx] then
		return
	end

	for i5, target in ipairs(s62.targets(ctx)) do
		if target.id == s58.focusId then
			local v1, v2 = fn52(target)
			local focusAnchor = s58.focusAnchor

			if not focusAnchor then
				focusAnchor = {
					v1,
					v2
				}
				s58.focusAnchor = focusAnchor
			end

			if math.abs(v1 - focusAnchor[1]) + math.abs(v2 - focusAnchor[2]) > 20 then
				fn54(0.25)
			end

			local px, py = s49.glideTarget()

			if math.abs(v1 - px) + math.abs(v2 - py) > 0.75 then
				s49.set(v1, v2)
			end

			return
		end
	end

	if M.mode == "pad" then
		fn54(0.25)
	end
end

local function fn59(ctx)
	local focusUnit = s58.focusUnit

	if not focusUnit then
		return
	end

	if ctx ~= "game" or focusUnit.alive == false or focusUnit.dying then
		s58.focusUnit = nil

		return
	end

	local v1 = fn26("drag")

	if v1 and v1.active then
		return
	end

	local target2

	for i5, target in ipairs(s62.targets("game")) do
		if target.id == focusUnit then
			target2 = target

			break
		end
	end

	if not target2 then
		s58.focusUnit = nil

		return
	end

	local v2, v3 = fn52(target2)
	local focusUnitOffset = s58.focusUnitOffset or {
		0,
		0
	}
	local v4 = v2 + focusUnitOffset[1]
	local v5 = v3 + focusUnitOffset[2]
	local v6, v7 = s49.get()

	if math.abs(v4 - v6) + math.abs(v5 - v7) > 0.5 then
		s49.set(v4, v5)
	end

	if fn55(focusUnit, v4, v5) == false then
		local v8, v9 = fn56(target2)

		s58.focusUnitOffset = {
			v8 - v2,
			v9 - v3
		}

		s49.set(v8, v9)
	end
end

local function fn60(a1)
	if M.mode == "pad" and s58.settingsFocus then
		for i5, row in ipairs(a1.rows) do
			if row.item.key == s58.settingsFocus then
				return row.index
			end
		end
	end

	local px, py = s49.glideTarget()

	for i6, row2 in ipairs(a1.rows) do
		if py >= row2.y and py < row2.y + row2.h and px >= row2.x - 24 and px <= row2.x + row2.w + 24 then
			return row2.index
		end
	end

	return nil
end

local function fn61(a1, a2)
	local st = a1.st

	if not st then
		return 0
	end

	local rowH = a1.rowH or 26
	local v1 = (a2 - 1) * rowH
	local settingsScrollY = st.settingsScrollY or 0
	local settingsScrollMax = st.settingsScrollMax or 0
	local v2 = settingsScrollY

	if v1 < settingsScrollY then
		v2 = v1
	elseif v1 + rowH > settingsScrollY + a1.ch then
		v2 = v1 + rowH - a1.ch
	end

	local v3 = math.max(0, math.min(settingsScrollMax, v2))

	st.settingsScrollY = v3

	require("src.ui.widgets").smooth_scroll.stop(st, "settingsScrollY")

	return v3 - settingsScrollY
end

local function fn62(a1, a2)
	local rows = a1.rows[a2]

	if not rows then
		return false
	end

	local v1 = fn61(a1, a2)

	s58.settingsFocus = rows.item.key

	s49.set(rows.fx, rows.fy - v1)

	return true
end

local function fn63(a1)
	return a1 and a1.st and a1.st.langDropdownOpen == true
end

local function fn64()
	if not s58.settingsFocus or s57.active then
		return
	end

	local v1 = fn51()

	if not v1 or #v1.rows == 0 or fn63(v1) then
		return
	end

	local v2 = fn60(v1)

	if not v2 then
		return
	end

	local cy = v1.cy
	local v3 = v1.cy + v1.ch
	local rows = v1.rows[v2]

	if cy > rows.y + rows.h * 0.5 or v3 < rows.y + rows.h * 0.5 then
		local v4
		local huge = math.huge

		for i5, row in ipairs(v1.rows) do
			local v5 = row.y + row.h * 0.5

			if cy <= v5 and v5 <= v3 then
				local index = math.abs(row.index - v2)

				if index < huge then
					v4, huge = row, index
				end
			end
		end

		if not v4 then
			return
		end

		rows = v4
		s58.settingsFocus = rows.item.key
	end

	local px, py = s49.glideTarget()

	if math.abs(px - rows.fx) + math.abs(py - rows.fy) > 0.5 then
		s49.set(rows.fx, rows.fy)
	end
end

local function fn65(a1, row)
	local rowH = a1.rowH or 26
	local v1 = #(row.item.options or {})
	local v2 = fn26("__slotSettingsDropdownGeometry")

	if v2 then
		local cw = a1.hasScrollbar and math.max(1, a1.cw - 20) or a1.cw
		local v3 = v2(a1.cx, cw, row.y, v1, a1.st)

		return v3.listTop, v3.optH, v3.first, v3.visible
	end

	return row.y + 4 + (rowH - 8), rowH, 0, v1
end

local function fn66(a1, row, a2, a3)
	local v1, v2, v3, v4 = fn65(a1, row)

	if a2 < v3 + 1 then
		v3 = a2 - 1
	elseif a2 > v3 + v4 then
		v3 = a2 - v4
	end

	if a1.st then
		a1.st.langDropdownScroll = v3
	end

	local v5, v6, v7 = fn65(a1, row)
	local v8 = v7
	local v9 = v6
	local v10 = v5 + (a2 - v8 - 0.5) * v9

	s49.set(row.fx, v10)
end

local function fn67(unit3, a1)
	if not unit3 then
		return false
	end

	if unit3.disabled then
		return false
	end

	if unit3.kind == "radio" and unit3.options and unit3.set then
		local v1 = unit3.get and unit3.get()
		local v2 = 1

		for i5, option in ipairs(unit3.options) do
			if option.value == v1 then
				v2 = i5
			end
		end

		local options = #unit3.options
		local v3 = (v2 - 1 + a1) % options + 1

		unit3.set(unit3.options[v3].value)
		fn29()

		return true
	elseif unit3.kind == "dropdown" and unit3.options and unit3.set then
		local v4 = unit3.get and unit3.get()
		local v5 = 1

		for i6, option2 in ipairs(unit3.options) do
			if option2.value == v4 then
				v5 = i6
			end
		end

		local options2 = #unit3.options
		local v6 = (v5 - 1 + a1) % options2 + 1

		unit3.set(unit3.options[v6].value)
		fn29()

		return true
	elseif unit3.kind == "slider" and unit3.set and unit3.get then
		local v7 = tonumber(unit3.get()) or 0
		local padStep = unit3.padStep or 0.05
		local max = math.max(unit3.min or 0, math.min(unit3.max or 1, v7 + a1 * padStep))
		local v8 = math.floor(max / padStep + 0.5) * padStep

		unit3.set(v8)

		if unit3.onPadAdjust then
			unit3.onPadAdjust(v8)
		end

		fn30()

		return true
	elseif unit3.kind == "checkbox" and unit3.set then
		local v9 = unit3.get and unit3.get() == true

		if a1 > 0 ~= v9 then
			unit3.set(not v9)
			fn29()
		end

		return true
	end

	return false
end

local function fn68(a1)
	local v1 = fn51()

	if not v1 or #v1.rows == 0 then
		return false
	end

	if fn63(v1) then
		local row2

		for i5, row in ipairs(v1.rows) do
			if row.item.kind == "dropdown" then
				row2 = row
			end
		end

		if not row2 then
			return true
		end

		local options = row2.item.options or {}
		local px, py = s49.glideTarget()
		local v2, v3, v4, v5 = fn65(v1, row2)
		local v6 = math.floor((py - v2) / v3) + 1
		local v7 = v6 >= 1 and v6 <= v5 and v4 + v6 or 0

		if a1 == "down" then
			v7 = math.min(#options, v7 + 1)
		elseif a1 == "up" then
			v7 = math.max(1, v7 - 1)
		else
			return true
		end

		fn66(v1, row2, v7)

		return true
	end

	local v8 = fn60(v1)

	if a1 == "left" or a1 == "right" then
		if not v8 then
			return fn62(v1, 1)
		end

		local item4 = v1.rows[v8].item

		if fn67(item4, a1 == "right" and 1 or -1) and item4.kind == "slider" then
			local v9 = fn51()

			if v9 and v9.rows[v8] then
				fn62(v9, v8)
			end
		end

		return true
	end

	if not v8 then
		return fn62(v1, 1)
	end

	local v10 = v8 + (a1 == "down" and 1 or -1)

	if v10 < 1 or v10 > #v1.rows then
		return true
	end

	return fn62(v1, v10)
end

local function fn69()
	local v1 = fn26("tooltip")

	if v1 and v1.locked then
		v1.locked = false
		v1.target = nil
		v1.state = "PENDING_HIDE"
		v1.hideT = 0

		return true
	end

	return false
end

function s62.back(ctx)
	local v1 = fn26("ui")

	if ctx == "settings" then
		local v2, v3 = fn47()

		if v2 and v2.langDropdownOpen then
			v2.langDropdownOpen = false

			fn29()

			return true
		end

		if v2 and v2.page == "controls" then
			local v4 = fn26("__slotSettingsLeaveControlsPage")

			if v4 then
				v4(v2)
			end

			return true
		end

		if v3 == "menu" then
			local v5 = fn26("closeMenuSettingsOverlay")

			if v5 then
				v5()
			end

			return true
		end

		if v2 then
			fn29()

			v2.settingsMode = false
			v2._settingsPending = false
			v2._settingsT = 0
			v2.langDropdownOpen = false

			return true
		end

		return false
	elseif ctx == "confirm" then
		local v6 = fn45()

		if fn26("phase") == "menu" and v6 and v6.exitConfirm and v6.exitConfirm.active then
			v6.exitConfirm.leaving = true

			fn29()

			return true
		end

		local restartConfirm = v1 and v1._restartConfirm

		if restartConfirm and restartConfirm.rectNo then
			local v7, v8 = fn44(restartConfirm.rectNo)

			fn43(v7, v8)

			return true
		end

		return false
	elseif ctx == "ranking" then
		local loaded = package.loaded["src.ui.ranking"]

		if loaded and loaded.isOpen() then
			fn29()
			loaded.close()

			return true
		end

		return false
	elseif ctx == "achievements" then
		local loaded2 = package.loaded["src.ui.achievements"]

		if loaded2 and loaded2.isOpen() then
			fn29()
			loaded2.close()

			return true
		end

		return false
	elseif ctx == "collection" then
		local v9 = fn45()

		if v9 and v9.collectionKeypressed then
			return v9.collectionKeypressed("escape")
		end

		return false
	elseif ctx == "mode" then
		local v10 = fn45()

		return (v10 and v10.closeModeSelect and v10.closeModeSelect()) == true
	elseif ctx == "stage" then
		local v11 = fn45()
		local stageSelect = v11 and v11.stageSelect

		if stageSelect and stageSelect.back and stageSelect.back.rect then
			local v12, v13 = fn44(stageSelect.back.rect)

			fn43(v12, v13)

			return true
		end

		return false
	elseif ctx == "pause" then
		if love.keypressed then
			love.keypressed("escape", "escape", false)
		end

		return true
	elseif ctx == "core" then
		for i5, rect in ipairs(s62.targets("core")) do
			if rect.id == "core_back" then
				local v14, v15 = fn44(rect)

				fn43(v14, v15)

				return true
			end
		end

		return false
	elseif ctx == "modal" then
		local v16 = fn26("battlefield")

		if v16 and v16.imprintModal and v16.imprintModal.active then
			for i6, rect2 in ipairs(s62.targets("modal")) do
				if rect2.id == "imprint_cancel" then
					local v17, v18 = fn44(rect2)

					fn43(v17, v18)

					return true
				end
			end
		end

		return false
	elseif ctx == "upgrade" then
		if love.keypressed then
			love.keypressed("escape", "escape", false)
		end

		return true
	elseif ctx == "game" then
		if v1 and v1._manualCoreTargetingKey then
			v1._manualCoreTargetingKey = nil

			fn29()

			return true
		end

		if v1 and v1._blastAim then
			v1._blastAim = nil

			fn29()

			return true
		end

		if fn69() then
			return true
		end

		local v19 = fn26("battlefield")

		if v19 and v19.absorbMode and v19.mode ~= "battle" then
			M.runAction("absorb")

			return true
		end

		if v1 and (v1._shopMode or v1._stoneMode) then
			local v20 = s53.find("section_battlefield")

			if not v20 then
				return false
			end

			fn43(v20.x + v20.w * 0.5, v20.y + v20.h * 0.5)

			return true
		end

		return false
	end

	return false
end

function M.runAction(a1)
	if not love.keypressed then
		return
	end

	if a1 == "pause" then
		love.keypressed("escape", "escape", false)
	else
		love.keypressed("pad:" .. a1, "pad:" .. a1, false)
	end
end

function M.padHeld(a1)
	local v1 = s7.padButton(a1)

	return v1 ~= nil and s58.down[v1] == true
end

function M.keyAction(self)
	if type(self) ~= "string" then
		return nil
	end

	local v1 = self:match("^pad:(.+)$")

	if v1 then
		return v1
	end

	if self == "escape" then
		return "pause"
	end

	return s7.actionForKey(self)
end

local function fn70(ctx)
	local v1 = fn26("ui")

	if ctx == "settings" then
		local v2, v3 = fn47()

		return "settings:" .. tostring(v3) .. ":" .. tostring(v2 and v2.page or "main")
	elseif ctx == "stage" then
		local v4 = fn45()
		local stageSelect = v4 and v4.stageSelect

		return "stage:" .. tostring(stageSelect and (stageSelect.machineActive and "machine" or stageSelect.diffActive and "diff") or "list")
	elseif ctx == "mode" then
		return "mode:" .. tostring(require("src.ui.flow").mode_select.look())
	elseif ctx == "modal" then
		local v5 = fn26("battlefield")

		if v5 and v5.classSelect then
			return "modal:class"
		end

		if v5 and v5.imprintModal and v5.imprintModal.active then
			return "modal:imprint"
		end

		return "modal:other"
	elseif ctx == "confirm" then
		return "confirm:" .. tostring(fn26("phase"))
	end

	return ctx
end

local s66 = {
	pause = true,
	confirm = true,
	modal = true,
	settings = true,
	core = true
}

local function fn71(a1, a2, ctx, ctx2)
	s58.focusId = nil
	s58.focusUnit = nil
	s58.focusAnchor = nil

	if ctx2 == "settings" then
		s58.settingsReturn = {
			key = a1,
			focus = s58.settingsFocus
		}
	end

	s58.settingsFocus = nil

	local v1, v2 = s49.get()

	if a1 and ctx2 == "game" then
		s58.ctxCursor[a1] = {
			v1,
			v2
		}
	end

	s58.parked = false
	s58.parkHoldUntil = nil

	if M.mode ~= "pad" then
		return
	end

	if ctx == "game" and not s66[ctx2 or ""] then
		return
	end

	s58.pendingFocus = {
		t = 0,
		key = a2,
		ctx = ctx
	}
	s58.parked = s63[ctx] == true and ctx ~= "settings" or s65[ctx] == true
	s58.parkHoldUntil = nil

	local settingsReturn = s58.settingsReturn

	if ctx == "settings" and ctx2 == "confirm" and settingsReturn and settingsReturn.key == a2 then
		s58.pendingFocus.wantKey = settingsReturn.focus
	end
end

local function fn72(ctx, targets)
	if ctx == "stage" then
		local v1 = fn45()
		local stageSelect = v1 and v1.stageSelect

		if stageSelect and stageSelect.diffActive and not stageSelect.machineActive and not stageSelect.saveSlotRect and v1.getRunSave and v1.getRunSave(stageSelect.selectedStage) then
			return false
		end
	end

	if ctx ~= "gameover" then
		return #targets > 0
	end

	for i5, item4 in ipairs(targets) do
		if (item4.order or 99) <= 5 then
			return true
		end
	end

	return false
end

local function fn73(a1)
	local pendingFocus = s58.pendingFocus

	if not pendingFocus then
		return
	end

	pendingFocus.t = pendingFocus.t + a1

	local ctx = pendingFocus.ctx

	if pendingFocus.t > 1.5 then
		local targets = s63[ctx] and ctx ~= "settings" and s62.targets(ctx) or {}

		if not fn72(ctx, targets) and s58.parked and s63[ctx] and ctx ~= "settings" and pendingFocus.t < 5 then
			return
		end

		s58.pendingFocus = nil

		if s58.parked then
			if #targets > 0 then
				fn57(fn53(targets))

				s58.swallowHoverUntil = fn25() + 0.3
			else
				s58.parked = false
			end
		end

		return
	end

	if ctx == "game" then
		local key = s58.ctxCursor[pendingFocus.key]

		if key then
			s49.glideTo(key[1], key[2], 0.12)
		end

		s58.pendingFocus = nil

		return
	end

	if ctx == "settings" then
		local v1 = fn51()

		if v1 and #v1.rows > 0 then
			local v2 = 1
			local wantKey = pendingFocus.wantKey or v1.st and v1.st._padFocusKey

			if v1.st then
				v1.st._padFocusKey = nil
			end

			if wantKey then
				for i5, row in ipairs(v1.rows) do
					if row.item.key == wantKey then
						v2 = i5
					end
				end
			end

			fn62(v1, v2)

			s58.pendingFocus = nil
		end

		return
	end

	if not s63[ctx] and not s64[ctx] then
		s58.pendingFocus = nil
		s58.parked = s65[ctx] == true

		return
	end

	if ctx == "collection" then
		local v3 = fn45()
		local collection = v3 and v3.collection

		if collection and collection.isTurning and collection.isTurning() then
			return
		end
	end

	local targets2 = s62.targets(ctx)

	if not fn72(ctx, targets2) then
		return
	end

	if ctx == "core" and pendingFocus.t < 1.2 then
		local v4 = false

		for i6, target in ipairs(targets2) do
			if target.default then
				v4 = true
			end
		end

		if not v4 then
			return
		end
	end

	local px, py = s49.get()

	if pendingFocus.keepIfOnTarget and s62.at(targets2, px, py) then
		s58.pendingFocus = nil
		s58.parked = false

		return
	end

	local target2 = fn53(targets2)

	if target2 and (target2.id == "back" or target2.id == "core_back") and pendingFocus.t < 1.2 then
		return
	end

	local v5, v6 = fn52(target2)

	if not pendingFocus.lastX or math.abs(v5 - pendingFocus.lastX) + math.abs(v6 - pendingFocus.lastY) > 0.5 then
		pendingFocus.lastX, pendingFocus.lastY = v5, v6

		return
	end

	fn57(target2)

	s58.pendingFocus = nil
	s58.swallowHoverUntil = fn25() + 0.3
end

local function fn74(a1, a2, a3)
	local v1 = fn45()
	local stageSelect = v1 and v1.stageSelect

	if not stageSelect or not v1.padStagePage or stageSelect.diffActive then
		return false
	end

	local v2 = {}

	for i5, target in ipairs(s62.targets("stage")) do
		local valType = type(target.id) == "string" and tonumber(target.id:match("^stage(%d+)$"))

		if valType then
			v2[valType] = target
		end
	end

	local count = #v2

	if count == 0 then
		return false
	end

	local v3 = a2 and type(a2.id) == "string" and tonumber(a2.id:match("^stage(%d+)$"))

	if not a3 then
		if not v3 then
			return false
		end

		if a1 > 0 and v3 < count or a1 < 0 and v3 > 1 then
			return false
		end
	end

	if not v1.padStagePage(a1) then
		return false
	end

	local v4 = a3 and v3 or a1 > 0 and 1 or count

	if v4 and v2[v4] then
		local v5, v6 = fn52(v2[v4])

		s49.set(v5, v6)

		s58.focusId = "stage" .. v4
		s58.focusAnchor = {
			v5,
			v6
		}
	end

	s58.swallowHoverUntil = fn25() + 1.6

	return true
end

local s67 = {
	up = {
		0,
		-1
	},
	down = {
		0,
		1
	},
	left = {
		-1,
		0
	},
	right = {
		1,
		0
	}
}

function s62.navigate(ctx, a1)
	if ctx == "settings" then
		return fn68(a1)
	end

	if ctx == "ranking" then
		local loaded = package.loaded["src.ui.ranking"]

		if not loaded then
			return false
		end

		if a1 == "up" or a1 == "down" then
			loaded.scrollBy(a1 == "up" and -1 or 1)
		else
			loaded.switchView(a1 == "left" and -1 or 1)
		end

		return true
	end

	if ctx == "achievements" then
		local loaded2 = package.loaded["src.ui.achievements"]

		if not loaded2 then
			return false
		end

		if a1 ~= "up" and a1 ~= "down" then
			loaded2.switchCategory(a1 == "left" and -1 or 1)
		else
			local sel = loaded2.state and loaded2.state.sel

			loaded2.step(a1 == "up" and -1 or 1)

			if loaded2.state and loaded2.state.sel ~= sel then
				local v1 = fn26("playMenuHoverSound")

				if v1 then
					pcall(v1)
				end
			end
		end

		return true
	end

	local targets = s62.targets(ctx)

	if #targets == 0 then
		local v2 = s67[a1]
		local v3, v4 = s49.get()

		s49.glideTo(v3 + v2[1] * 24, v4 + v2[2] * 24, 0.06)

		return true
	end

	local px, py = s49.glideTarget()
	local v5 = s62.at(targets, px, py)

	if (not v5 or s58.parked) and s63[ctx] then
		s58.pendingFocus = nil

		return fn57(fn53(targets))
	end

	if ctx == "stage" and (a1 == "left" or a1 == "right") and fn74(a1 == "right" and 1 or -1, v5) then
		return true
	end

	local v6 = s67[a1]
	local target = s62.pick(targets, px, py, v6[1], v6[2], v5)

	if target then
		return fn57(target)
	end

	return false
end

local function fn75(a1, a2)
	local ctx = s58.ctx or s62.detect()
	local v1 = s7.actionForPad(a1)

	if not a2 then
		local v2 = a1:match("^dp(.+)$")

		if v2 and s58.repeatSource == "dpad" and s58.repeatDir == v2 then
			s58.repeatDir = nil
			s58.repeatSource = nil
		end

		local pressedAction = s58.pressedAction[a1]

		s58.pressedAction[a1] = nil

		if pressedAction == "confirm" then
			fn41(1)
		elseif pressedAction == "inspect" then
			fn41(2)
		end
	else
		if s57.active then
			if s57.active.device == "keyboard" and v1 == "back" then
				s57.cancel()
				fn29()
			elseif s57.active.device == "pad" and s57.active.armed and s7.PAD_BINDABLE[a1] then
				local v3 = s7.setPad(s57.active.action, a1)

				s57.cancel()

				if v3 then
					fn29()
					fn34()
				end
			end

			return
		end

		local v4 = a1:match("^dp(.+)$")

		if v4 and s67[v4] then
			s58.repeatDir, s58.repeatT, s58.repeatSource = v4, 0, "dpad"

			s62.navigate(ctx, v4)

			return
		end

		if ctx == "stage" and (a1 == "leftshoulder" or a1 == "rightshoulder") and v1 ~= "confirm" and v1 ~= "back" then
			local px, py = s49.glideTarget()

			fn74(a1 == "rightshoulder" and 1 or -1, s62.at(s62.targets("stage"), px, py), true)

			return
		end

		local v5 = v1 ~= "confirm" and v1 ~= "back"
		local v6 = a1 == "leftshoulder" and -1 or a1 == "rightshoulder" and 1 or nil
		local v7 = a1 == "triggerleft" and -1 or a1 == "triggerright" and 1 or nil

		if ctx == "collection" and v5 and (v6 or v7) then
			local v8 = fn45()
			local collection = v8 and v8.collection

			if collection and v6 and collection.turnPage then
				collection.turnPage(v6)
			end

			if collection and v7 and collection.turnTab and collection.turnTab(v7) then
				s58.pendingFocus = {
					t = 0,
					key = s58.ctxKey,
					ctx = ctx
				}
				s58.parked = true
			end

			return
		end

		if ctx == "ranking" and v5 and v6 then
			local loaded = package.loaded["src.ui.ranking"]

			if loaded and loaded.switchDifficulty then
				loaded.switchDifficulty(v6)
			end

			return
		end

		if ctx == "achievements" and v5 and v6 then
			local loaded2 = package.loaded["src.ui.achievements"]

			if loaded2 and loaded2.switchCategory then
				loaded2.switchCategory(v6)
			end

			return
		end

		if ctx == "upgrade" and v5 and v6 then
			local v9 = fn46()

			if v9 and v9.wheelmoved then
				local v10, v11 = s49.get()

				v9.wheelmoved(0, a1 == "rightshoulder" and 1 or -1, v10, v11)
			end

			return
		end

		if not v1 then
			return
		end

		if s65[ctx] and (v1 == "confirm" or v1 == "inspect") then
			return
		end

		if v1 == "confirm" and s63[ctx] then
			local px2, py2 = s49.glideTarget()

			if ctx ~= "settings" then
				local targets = s62.targets(ctx)

				if #targets > 0 and (s58.parked or not s62.at(targets, px2, py2)) then
					fn57(fn53(targets), true)

					s58.pendingFocus = nil

					return
				end
			else
				local v12 = fn51()

				if v12 and #v12.rows > 0 and not fn60(v12) and not fn63(v12) then
					fn62(v12, 1)

					s58.pendingFocus = nil

					return
				end
			end
		end

		s58.pressedAction[a1] = v1

		if v1 == "confirm" then
			fn40(1)
		elseif v1 == "inspect" then
			fn40(2)
		elseif v1 == "back" then
			local v13 = s63[ctx] and ctx ~= "settings"

			if v13 then
				fn54(1.2)
			end

			if not s62.back(ctx) and v13 then
				s58.parked = false
				s58.parkHoldUntil = nil
			end
		elseif v1 == "collection_edit" then
			if ctx == "collection" then
				M.runAction(v1)
			end
		elseif v1 == "codex" then
			if ctx == "collection" then
				s62.back(ctx)
			elseif ctx == "game" or ctx == "modal" then
				M.runAction(v1)
			end
		elseif v1 == "pause" then
			if ctx == "menu" then
				local v14 = fn26("openMenuSettingsOverlay")

				if v14 then
					v14()
				end
			elseif ctx == "settings" or ctx == "stage" or ctx == "mode" then
				s62.back(ctx)
			elseif ctx ~= "splash" then
				M.runAction("pause")
			end
		else
			local v15 = fn26("battlefield")

			if ctx == "game" or ctx == "tutorial" or ctx == "modal" and (v1 == "absorb" or v1 == "spin") and v15 and v15.imprintModal and v15.imprintModal.active then
				M.runAction(v1)
			end
		end
	end
end

local function fn76()
	if love.window and love.window.hasFocus and not love.window.hasFocus() then
		return false
	end

	return true
end

M.CLICK_TWIN = 0.08

local function fn77(a1, a2)
	s41.touch(a1)
	fn33("pad")

	s58.lastPadInputT = fn25()
	s58.down[a2] = true

	fn75(a2, true)
end

function M.gamepadpressed(a1, a2)
	if not fn76() then
		return
	end

	s58.twinDropped = s58.twinDropped or {}

	local v1 = fn25()

	if v1 - (s58.realClickT or -math.huge) <= M.CLICK_TWIN then
		s58.twinDropped[a2] = true

		return
	end

	if M.mode ~= "pad" then
		s58.padWaiting = s58.padWaiting or {}
		s58.padWaiting[#s58.padWaiting + 1] = {
			js = a1,
			button = a2,
			t = v1
		}

		return
	end

	fn77(a1, a2)
end

function M.gamepadreleased(a1, a2)
	if s58.twinDropped and s58.twinDropped[a2] then
		s58.twinDropped[a2] = nil

		return
	end

	for i5, item4 in ipairs(s58.padWaiting or {}) do
		if item4.button == a2 and not item4.released then
			item4.released = true

			return
		end
	end

	s58.down[a2] = nil

	fn75(a2, false)
end

function M.flushPadWaiting(a1)
	local padWaiting = s58.padWaiting

	if not padWaiting or not padWaiting[1] then
		return
	end

	local v1 = fn25()
	local list5 = {}

	for i5, item4 in ipairs(padWaiting) do
		if not a1 and not (v1 - item4.t > M.CLICK_TWIN) then
			list5[#list5 + 1] = item4
		else
			fn77(item4.js, item4.button)

			if item4.released then
				s58.down[item4.button] = nil

				fn75(item4.button, false)
			end
		end
	end

	s58.padWaiting = list5
end

function M.realClick()
	local v1 = fn25()

	s58.realClickT = v1

	local padWaiting = s58.padWaiting

	if not padWaiting or not padWaiting[1] then
		return
	end

	s58.twinDropped = s58.twinDropped or {}

	local list5 = {}

	for i5, item4 in ipairs(padWaiting) do
		if not (v1 - item4.t <= M.CLICK_TWIN) then
			list5[#list5 + 1] = item4
		elseif not item4.released then
			s58.twinDropped[item4.button] = true
		end
	end

	s58.padWaiting = list5
end

function M.gamepadaxis(axis, a1, a2)
	if a1 == "triggerleft" or a1 == "triggerright" then
		local v1 = s58.down[a1] == true

		if not v1 and a2 > 0.55 then
			if not fn76() then
				return
			end

			s41.touch(axis)
			fn33("pad")

			s58.lastPadInputT = fn25()
			s58.down[a1] = true

			fn75(a1, true)
		elseif v1 and a2 < 0.35 then
			s58.down[a1] = nil

			fn75(a1, false)
		end

		return
	end

	if math.abs(a2) > 0.35 and fn76() then
		s41.touch(axis)
		fn33("pad")

		s58.lastPadInputT = fn25()
	end
end

function M.joystickadded(a1)
	if s41.added(a1) then
		s58.notice = {
			key = "controls_connected",
			t0 = fn25()
		}
	end
end

function M.joystickremoved(a1)
	local v1 = M.mode == "pad" and s41.active() == a1

	s41.removed(a1)

	if v1 then
		s58.notice = {
			key = "controls_disconnected",
			t0 = fn25()
		}

		if (s58.ctx or s62.detect()) == "game" then
			M.runAction("pause")
		end
	end

	for idx in pairs(s58.down) do
		s58.down[idx] = nil
	end

	for idx2 in pairs(s58.pressedAction) do
		local pressedAction = s58.pressedAction[idx2]

		s58.pressedAction[idx2] = nil

		if pressedAction == "confirm" then
			fn41(1)
		elseif pressedAction == "inspect" then
			fn41(2)
		end
	end

	if s41.count() == 0 and M.mode == "pad" then
		fn33("mouse")
	end
end

function M.keypressed(a1)
	local active = s57.active

	if active then
		if active.device == "keyboard" then
			if a1 == "escape" then
				s57.cancel()
				fn29()
			elseif not s7.isKeyReserved(a1) then
				local v1 = s7.setKey(active.action, a1)

				s57.cancel()

				if v1 then
					fn29()
					fn34()
				end
			end
		end

		return true
	end

	return false
end

function M.mousemoved(a1, a2)
	if M.mode ~= "pad" or s49.isWarpEcho(a1, a2) then
		s58.realX, s58.realY = a1, a2

		return
	end

	local realX = s58.realX
	local realY = s58.realY

	s58.realX, s58.realY = a1, a2

	if not realX then
		return
	end

	local v1 = math.abs(a1 - realX) + math.abs(a2 - realY)

	if v1 <= 0 then
		return
	end

	local v2 = fn25()

	if v2 - (s58.mouseTravelT or -1) > 0.25 then
		s58.mouseTravel = 0
	end

	s58.mouseTravelT = v2
	s58.mouseTravel = s58.mouseTravel + v1

	if s58.mouseTravel > 8 then
		s58.mouseTravel = 0

		fn33("mouse")
	end
end

function M.mousepressed(a1, a2, a3, a4, a5, a6)
	M.realClick()

	if s57.active then
		s57.cancel()

		return true
	end

	return false
end

function M.realMouseUsed()
	if M.mode == "pad" then
		s58.mouseTravel = 0

		fn33("mouse")
	end
end

local function fn78(a1, a2, a3)
	if not a1 then
		return 0, 0
	end

	local ok, res = pcall(a1.getGamepadAxis, a1, a2)
	local ok2, res2 = pcall(a1.getGamepadAxis, a1, a3)

	return ok and res or 0, ok2 and res2 or 0
end

local function fn79(ctx, targets)
	local px, py = s49.get()

	if targets and s62.at(targets, px, py) then
		return 0.55
	end

	local v1 = fn26("tooltip")

	if ctx == "game" and v1 and v1.candidate then
		return 0.6
	end

	return 1
end

local function fn80(a1, a2)
	if math.sqrt(a1 * a1 + a2 * a2) < 0.55 then
		return nil
	end

	if math.abs(a1) > math.abs(a2) then
		return a1 > 0 and "right" or "left"
	end

	return a2 > 0 and "down" or "up"
end

local function fn81(a1, a2)
	if a1 == 0 and a2 == 0 and not s58.panning then
		return
	end

	local v1 = fn46()

	if v1 and v1.setPadPan then
		v1.setPadPan(a1, a2)
	end

	s58.panning = a1 ~= 0 or a2 ~= 0
end

local s68

function M.update(dt)
	s58.frame = s58.frame + 1

	M.flushPadWaiting()
	fn42()
	s68(dt)

	s58.seenStamp = s49.stamp
end

function s68(a1)
	a1 = math.min(a1 or 0, 0.1)

	fn32()
	fn35()

	local ctx = s62.detect()
	local ctx2 = s58.ctx

	s58.ctx = ctx

	local v1 = fn70(ctx)

	if v1 ~= s58.ctxKey then
		fn71(s58.ctxKey, v1, ctx, ctx2)

		s58.ctxKey = v1
	end

	if s58.padWoke then
		s58.padWoke = false

		if s63[ctx] and not s58.pendingFocus then
			local px, py = s49.get()
			local v2

			if ctx ~= "settings" then
				v2 = s62.at(s62.targets(ctx), px, py) ~= nil
			else
				local v3 = fn51()
				local v4 = v3 and fn60(v3)

				if v4 then
					s58.settingsFocus = v3.rows[v4].item.key
				end

				v2 = v4 ~= nil
			end

			if not v2 then
				s58.pendingFocus = {
					t = 0,
					keepIfOnTarget = true,
					key = v1,
					ctx = ctx
				}
				s58.parked = ctx ~= "settings"
			end
		end
	end

	if ctx ~= "upgrade" then
		fn81(0, 0)
	end

	local v5 = ctx == "settings" and M.mode == "pad" and fn51() or nil
	local v6 = fn63(v5)

	if v5 and v6 ~= (s58.dropdownWasOpen == true) then
		for i5, row in ipairs(v5.rows) do
			if row.item.kind == "dropdown" then
				if not v6 then
					fn62(v5, i5)
				else
					local v7 = row.item.get and row.item.get()
					local v8 = 1

					for i6, option in ipairs(row.item.options or {}) do
						if option.value == v7 then
							v8 = i6
						end
					end

					fn66(v5, row, v8)
				end
			end
		end
	end

	s58.dropdownWasOpen = v6

	local v9 = false

	for idx in pairs(s58.down) do
		v9 = true

		break
	end

	s57.update(a1, v9)

	if M.dirty then
		s58.dirtyT = s58.dirtyT + a1

		if s58.dirtyT > 1 then
			M.dirty = false

			local v10 = fn26("saveCurrentProgressNow")

			if v10 then
				pcall(v10, {
					captureRun = false
				})
			end
		end
	end

	local v11 = M.mode == "pad" and s65[ctx] == true

	if s58.parked and not v11 then
		local v12 = s58.parkHoldUntil ~= nil and fn25() < s58.parkHoldUntil

		if M.mode ~= "pad" or not s63[ctx] or ctx == "settings" or not s58.pendingFocus and not v12 then
			s58.parked = false
			s58.parkHoldUntil = nil
		end
	end

	if v11 then
		s58.parked = true
	end

	local v13 = M.mode == "pad" and 1 or 0

	M.hintAlpha = M.hintAlpha + (v13 - M.hintAlpha) * math.min(1, a1 * 10)

	if M.hintAlpha < 0.01 then
		M.hintAlpha = 0
	end

	local v14 = M.keyHints == true and M.mode ~= "pad" and 1 or 0

	M.keyHintAlpha = M.keyHintAlpha + (v14 - M.keyHintAlpha) * math.min(1, a1 * 10)

	if M.keyHintAlpha < 0.01 then
		M.keyHintAlpha = 0
	end

	M.hideCursor = v11 or M.mode == "pad" and s63[ctx] == true and (ctx == "settings" or #s62.targets(ctx) > 0)

	local v15 = s41.active()

	if M.mode ~= "pad" or not v15 or not fn76() then
		s58.repeatDir = nil

		fn81(0, 0)

		return
	end

	fn73(a1)
	fn58(ctx)
	fn59(ctx)

	if ctx == "settings" then
		fn64()
	end

	if s57.active then
		return
	end

	local v16, v17 = fn78(v15, "leftx", "lefty")
	local v18, v19 = fn78(v15, "rightx", "righty")

	if v11 or s63[ctx] and (ctx == "settings" or #s62.targets(ctx) > 0) then
		local v20 = fn80(v16, v17)

		if v20 then
			if s58.repeatSource ~= "dpad" and (s58.repeatDir ~= v20 or s58.repeatSource ~= "stick") then
				s58.repeatDir, s58.repeatT, s58.repeatSource = v20, 0, "stick"

				s62.navigate(ctx, v20)
			end
		elseif s58.repeatSource == "stick" then
			s58.repeatDir, s58.repeatSource = nil
		end

		v16, v17 = 0, 0
	end

	if s58.repeatDir then
		s58.repeatT = s58.repeatT + a1

		local v21 = s58.repeatSource == "stick" and 0.32 or 0.36

		if v21 < s58.repeatT then
			s58.repeatT = v21 - 0.095

			s62.navigate(ctx, s58.repeatDir)
		end
	end

	if v16 * v16 + v17 * v17 > 0.04 then
		s58.focusUnit = nil
	end

	local targets = (ctx == "game" or ctx == "upgrade" or ctx == "modal") and s62.targets(ctx) or nil

	if s49.update(a1, v16, v17, fn79(ctx, targets)) then
		s49.warp(s59.setPosition)
	end

	if ctx == "upgrade" then
		local v22 = 0
		local v23 = 0

		if math.sqrt(v18 * v18 + v19 * v19) > 0.2 then
			v22, v23 = -v18, -v19
		else
			local v24, v25 = s49.get()
			local v26 = fn26("ui")
			local v27 = v26 and v26.virtual and v26.virtual.W or 640
			local v28 = v26 and v26.virtual and v26.virtual.H or 360

			if v24 <= 1 and v16 < -0.3 or v24 >= v27 - 2 and v16 > 0.3 then
				v22 = -v16
			end

			if v25 <= 1 and v17 < -0.3 or v25 >= v28 - 2 and v17 > 0.3 then
				v23 = -v17
			end
		end

		fn81(v22, v23)
	else
		local v29 = math.abs(v19) > 0.3 and v19 or 0

		if v29 == 0 then
			s58.scrollT = 0
		else
			s58.scrollT = s58.scrollT - a1

			if s58.scrollT <= 0 then
				local v30 = (math.abs(v29) - 0.3) / 0.7

				s58.scrollT = 0.22 - 0.16 * v30

				if love.wheelmoved then
					love.wheelmoved(0, v29 > 0 and -1 or 1)
				end
			end
		end
	end
end

local s69 = {
	menu = {
		{
			"confirm",
			"pad_hint_select"
		}
	},
	stage = {
		{
			"shoulders",
			"pad_hint_page"
		},
		{
			"confirm",
			"pad_hint_select"
		},
		{
			"back",
			"pad_hint_back"
		}
	},
	mode = {
		{
			"confirm",
			"pad_hint_select"
		},
		{
			"back",
			"pad_hint_back"
		}
	},
	core = {
		{
			"confirm",
			"pad_hint_select"
		},
		{
			"back",
			"pad_hint_back"
		}
	},
	confirm = {
		{
			"confirm",
			"pad_hint_select"
		},
		{
			"back",
			"pad_hint_cancel"
		}
	},
	pause = {
		{
			"confirm",
			"pad_hint_select"
		},
		{
			"back",
			"pad_hint_resume"
		}
	},
	settings = {
		{
			"dpad_lr",
			"pad_hint_change"
		},
		{
			"confirm",
			"pad_hint_select"
		},
		{
			"back",
			"pad_hint_back"
		}
	},
	gameover = {
		{
			"confirm",
			"pad_hint_select"
		}
	},
	tutorial = {
		{
			"confirm",
			"pad_hint_select"
		}
	},
	modal = {
		{
			"confirm",
			"pad_hint_select"
		},
		{
			"inspect",
			"pad_hint_inspect"
		}
	},
	ranking = {
		{
			"dpad_ud",
			"pad_hint_scroll"
		},
		{
			"dpad_lr",
			"pad_hint_view"
		},
		{
			"shoulders",
			"difficulty_label"
		},
		{
			"back",
			"pad_hint_back"
		}
	},
	achievements = {
		{
			"dpad",
			"pad_hint_move"
		},
		{
			"shoulders",
			"pad_hint_view"
		},
		{
			"back",
			"pad_hint_back"
		}
	}
}

local function fn82(a1)
	local v1 = s41.style()

	if a1 == "dpad_lr" or a1 == "dpad_ud" or a1 == "dpad" or a1 == "rstick" or a1 == "lstick" then
		return {
			a1
		}
	elseif a1 == "shoulders" then
		return {
			"leftshoulder",
			"rightshoulder"
		}
	elseif a1 == "triggers" then
		return {
			"triggerleft",
			"triggerright"
		}
	end

	local v2 = s7.padButton(a1)

	return v2 and {
		v2
	} or {}
end

local function fn83(ctx)
	local v1 = s69[ctx]

	if ctx == "stage" then
		local v2 = fn45()
		local stageSelect = v2 and v2.stageSelect

		if stageSelect and (stageSelect.diffActive or stageSelect.machineActive) then
			return {
				v1[2],
				v1[3]
			}
		end
	end

	if ctx == "ranking" then
		local loaded = package.loaded["src.ui.ranking"]

		if not loaded or not loaded.isCampaign or not loaded.isCampaign() then
			return {
				v1[1],
				v1[2],
				v1[4]
			}
		end
	end

	if ctx == "modal" then
		local v3 = fn26("battlefield")

		if v3 and v3.imprintModal and v3.imprintModal.active then
			return {
				{
					"dpad",
					"pad_hint_move"
				},
				{
					"confirm",
					"pad_hint_select"
				},
				{
					"back",
					"pad_hint_cancel"
				}
			}
		end
	end

	if ctx == "settings" then
		local v4 = fn51()
		local st = v4 and v4.st

		if s57.active then
			return {}
		end

		if v4 and st and st.langDropdownOpen then
			return {
				{
					"dpad_ud",
					"pad_hint_move"
				},
				{
					"confirm",
					"pad_hint_select"
				},
				{
					"back",
					"pad_hint_back"
				}
			}
		end

		if v4 and (v4.settled == false or s58.pendingFocus) then
			return v1
		end

		if v4 then
			local v5 = fn60(v4)
			local item4 = v5 and v4.rows[v5] and v4.rows[v5].item

			if item4 and item4.kind == "binding" then
				return {
					{
						"confirm",
						"pad_hint_rebind"
					},
					{
						"back",
						"pad_hint_back"
					}
				}
			end

			if item4 and (item4.kind == "button" or item4.kind == "checkbox" or item4.kind == "link") then
				return {
					{
						"confirm",
						"pad_hint_select"
					},
					{
						"back",
						"pad_hint_back"
					}
				}
			end
		end
	end

	return v1
end

local function fn84(ctx)
	local v1 = fn83(ctx) or {}
	local v2 = {
		ctx
	}

	for i5, item4 in ipairs(v1) do
		v2[#v2 + 1] = item4[1] .. "=" .. item4[2]
	end

	local joined = table.concat(v2, ";")
	local v3 = fn25()

	if s58.hintCtx ~= ctx or not s58.hintShown then
		s58.hintCtx, s58.hintKey, s58.hintShown = ctx, joined, v1
		s58.hintNextKey = nil
	elseif joined ~= s58.hintKey then
		if s58.hintNextKey ~= joined then
			s58.hintNextKey, s58.hintNextT = joined, v3
		elseif v3 - s58.hintNextT >= 0.2 then
			s58.hintKey, s58.hintShown, s58.hintNextKey = joined, v1
		end
	else
		s58.hintNextKey = nil
	end

	return s58.hintShown
end

local function fn85(a1, a2, a3, a4, hintAlpha)
	local lg = love.graphics

	lg.setColor(0.1803921568627451, 0.13333333333333333, 0.1843137254901961, 0.9 * hintAlpha)
	lg.rectangle("fill", a1 + 1, a2, a3 - 2, a4)
	lg.rectangle("fill", a1, a2 + 1, a3, a4 - 2)
	lg.setColor(0.3843137254901961, 0.3333333333333333, 0.396078431372549, hintAlpha)
	lg.rectangle("fill", a1 + 1, a2, a3 - 2, 1)
	lg.rectangle("fill", a1 + 1, a2 + a4 - 1, a3 - 2, 1)
	lg.rectangle("fill", a1, a2 + 1, 1, a4 - 2)
	lg.rectangle("fill", a1 + a3 - 1, a2 + 1, 1, a4 - 2)
end

function M.drawHintStrip(ctx, hintAlpha)
	local v1 = fn84(ctx)

	if not v1 or #v1 == 0 then
		return
	end

	local v2 = fn26("ui")
	local font = v2 and v2.font or love.graphics.getFont()
	local v3 = s41.style()
	local candidates = {}
	local total2 = 0

	for i5, item4 in ipairs(v1) do
		local v4 = fn82(item4[1])

		if #v4 > 0 then
			local v5 = fn28(item4[2])
			local total3 = 0

			for i6, item5 in ipairs(v4) do
				total3 = total3 + s36.size(v3, item5) + (i6 > 1 and 1 or 0)
			end

			local width = font:getWidth(v5)

			candidates[#candidates + 1] = {
				glyphs = v4,
				text = v5,
				gw = total3,
				tw = width
			}
			total2 = total2 + total3 + 3 + width
		end
	end

	if #candidates == 0 then
		return
	end

	local v6 = total2 + (#candidates - 1) * 9
	local v7 = v2 and v2.virtual and v2.virtual.W or 640
	local v8 = v2 and v2.virtual and v2.virtual.H or 360
	local v9 = 17
	local v10 = v6 + 10
	local v11 = v7 - v10 - 6
	local v12 = v8 - v9 - 6
	local lg = love.graphics
	local prevFont = lg.getFont()

	lg.setFont(font)
	fn85(v11, v12, v10, v9, hintAlpha)

	local v13 = v11 + 5
	local height = font:getHeight()

	for i7, item6 in ipairs(candidates) do
		local v14 = v13

		for i8, glyph in ipairs(item6.glyphs) do
			local v15, v16 = s36.size(v3, glyph)

			s36.draw(v3, glyph, v14, v12 + math.floor((v9 - v16) / 2), hintAlpha)

			v14 = v14 + v15 + 1
		end

		v13 = v13 + item6.gw + 3

		lg.setColor(0.9294117647058824, 0.9019607843137255, 0.8156862745098039, hintAlpha)
		lg.print(item6.text, v13, v12 + math.floor((v9 - height) / 2 + 0.5) - 2)

		v13 = v13 + item6.tw + (i7 < #candidates and 9 or 0)
	end

	lg.setFont(prevFont)
	lg.setColor(1, 1, 1, 1)
end

local proxy = setmetatable({}, {
	__mode = "k"
})

local function fn86(a1, a2)
	local v1 = proxy[a1]

	if not v1 then
		v1 = {}
		proxy[a1] = v1
	end

	local v2 = 0
	local v3 = 0
	local width = a1:getWidth()
	local height = a1:getHeight()

	if a2 then
		v2, v3, width, height = a2:getViewport()
	end

	local v4 = a2 and v2 .. "," .. v3 .. "," .. width .. "," .. height or "all"
	local v5 = v1[v4]

	if v5 then
		return v5
	end

	local v6 = {
		0,
		0,
		width,
		height
	}

	v1[v4] = v6

	local lg = love.graphics
	local ok, res = pcall(lg.newCanvas, math.max(1, math.ceil(width)), math.max(1, math.ceil(height)))

	if not ok or not res then
		return v6
	end

	lg.push("all")

	local v7 = pcall(function()
		lg.setCanvas(res)
		lg.origin()
		lg.setShader()
		lg.setScissor()
		lg.setStencilTest()
		lg.clear(0, 0, 0, 0)
		lg.setBlendMode("replace")
		lg.setColor(1, 1, 1, 1)

		if not a2 then
			lg.draw(a1, 0, 0)
		else
			lg.draw(a1, a2, 0, 0)
		end
	end)

	lg.pop()

	if v7 then
		local ok2, res2 = pcall(res.newImageData, res)

		if ok2 and res2 then
			local huge = math.huge
			local huge2 = math.huge
			local v8 = -1
			local v9 = -1
			local v10
			local v11

			for i5 = 0, res2:getHeight() - 1 do
				for i6 = 0, res2:getWidth() - 1 do
					local pxR, pxG, pxB, pxA = res2:getPixel(i6, i5)

					if pxA > 0.3 then
						if i6 < huge then
							huge = i6
						end

						if v8 < i6 then
							v8 = i6
						end

						if i5 < huge2 then
							huge2 = i5
						end

						if v9 < i5 then
							v9 = i5
						end
					end
				end

				if not v10 and v8 >= 0 then
					v10, v11 = huge, v8 + 1
				end
			end

			if v8 >= 0 then
				v6[1], v6[2], v6[3], v6[4], v6[5], v6[6] = huge, huge2, v8 + 1, v9 + 1, v10, v11
			end

			res2:release()
		end
	end

	res:release()

	return v6
end

M._opaqueBox = fn86

function M.badge(a1, a2, a3, a4, a5, a6, a7)
	local hintAlpha = M.hintAlpha or 0
	local keyHintAlpha = M.keyHintAlpha or 0

	if hintAlpha <= 0 and keyHintAlpha <= 0 or not a2 or not a1 then
		return
	end

	a7 = a7 or {}

	if (s58.ctx or "none") ~= (a7.ctx or "game") then
		return
	end

	local v1 = fn26("__slotTutorialAllowsAction")
	local v2 = hintAlpha > 0 and s7.padButton(a1) or nil

	if v2 and v1 and not v1(a1) then
		v2 = nil
	end

	local keyAction = a7.keyAction

	if keyAction == nil then
		keyAction = a1
	end

	local v3 = keyHintAlpha > 0 and keyAction and s7.keyList(keyAction) or nil
	local v4 = v3 and v3[1] or nil

	if v4 and v1 and not v1(keyAction) then
		v4 = nil
	end

	if not v2 and not v4 then
		return
	end

	a5 = a5 or 1
	a6 = a6 or a5

	local v5 = fn86(a2, a7.quad)
	local corner = a7.corner or "tr"
	local v6 = corner:sub(2, 2) == "l"
	local v7 = corner:sub(1, 1) == "t"
	local inset = a7.inset or 3
	local v8 = a3 + ((v6 and v5[1] or v5[3]) - (a7.ox or 0)) * a5 + (v6 and inset or -inset)
	local v9 = a4 + ((v7 and v5[2] or v5[4]) - (a7.oy or 0)) * a6 + (v7 and inset or -inset)
	local v10 = fn26("ui")
	local v11 = v10 and v10.virtual and v10.virtual.W or 640
	local v12 = v10 and v10.virtual and v10.virtual.H or 360
	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	lg.setScissor()
	lg.setStencilTest()
	lg.setBlendMode("alpha")

	local v13
	local v14

	if v4 and a7.keyCenter and v5[5] then
		v14 = a3 + ((v5[5] + v5[6]) / 2 - (a7.ox or 0)) * a5
	end

	for i5 = 1, 2 do
		local v15
		local v16
		local v17
		local v18

		if i5 == 1 and v2 then
			v18 = s41.style()
			v15, v16 = s36.size(v18, v2)
			v17 = hintAlpha
		elseif i5 == 2 and v4 then
			local v19

			if v14 then
				local v20 = v14 - math.floor(v14)

				v19 = (v20 < 0.25 or v20 > 0.75) and "even" or "odd"
			end

			v13 = s36.hudKeyImage(v4, v19)

			if v13 then
				v15, v16 = v13:getWidth(), v13:getHeight()
			end

			v17 = keyHintAlpha
		end

		if v15 and v15 > 0 then
			local v21 = math.floor(v8 - v15 / 2 + 0.5) + (a7.dx or 0)

			if i5 == 2 and v14 then
				v21 = math.floor(v14 - v15 / 2 + 0.5) + (a7.dx or 0)
			elseif i5 == 2 then
				local v22 = 13

				v21 = math.floor(v8 - v22 / 2 + 0.5) + (v6 and 0 or v22 - v15) + (a7.dx or 0)
			end

			local v23 = math.floor(v9 - v16 / 2 + 0.5) + (a7.dy or 0)
			local v24 = math.max(1, math.min(v11 - v15 - 1, v21))
			local v25 = math.max(1, math.min(v12 - v16 - 1, v23))

			if i5 == 1 then
				s36.draw(v18, v2, v24, v25, v17 * (a7.alpha or 1))
			else
				lg.setColor(1, 1, 1, v17 * (a7.alpha or 1))
				lg.draw(v13, v24, v25)
			end
		end
	end

	lg.pop()
end

function M.padBadge(a1, a2, a3, a4, a5)
	local hintAlpha = M.hintAlpha or 0

	if hintAlpha <= 0 or not a2 or (s58.ctx or "none") ~= a1 then
		return
	end

	if s7.BY_ID[a2] then
		a2 = s7.padButton(a2)
	end

	if not a2 then
		return
	end

	a5 = a5 or {}

	local v1 = s41.style()
	local v2, v3 = s36.size(v1, a2)
	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	lg.setStencilTest()
	lg.setBlendMode("alpha")
	s36.draw(v1, a2, math.floor(a3 - v2 / 2 + 0.5), math.floor(a4 - v3 / 2 + 0.5), hintAlpha * (a5.alpha or 1) * (a5.dim and 0.45 or 1))
	lg.pop()
end

local function fn87()
	local notice = s58.notice

	if not notice then
		return
	end

	local v1 = fn25() - notice.t0

	if v1 > 2.6 then
		s58.notice = nil

		return
	end

	local hintAlpha = math.min(1, v1 / 0.18) * math.min(1, (2.6 - v1) / 0.45)
	local v2 = fn26("ui")
	local font = v2 and v2.font or love.graphics.getFont()
	local v3 = fn28(notice.key)
	local v4, v5 = s36.size("xbox", "pad")
	local width = font:getWidth(v3)
	local v6 = v4 + 4 + width + 12
	local v7 = 17
	local v8 = v2 and v2.virtual and v2.virtual.W or 640
	local v9 = math.floor((v8 - v6) / 2)
	local v10 = 6 + math.floor((1 - math.min(1, v1 / 0.18)) * -4)
	local lg = love.graphics
	local prevFont = lg.getFont()

	lg.setFont(font)
	fn85(v9, v10, v6, v7, hintAlpha)
	s36.draw("xbox", "pad", v9 + 6, v10 + math.floor((v7 - v5) / 2), hintAlpha)
	lg.setColor(0.9294117647058824, 0.9019607843137255, 0.8156862745098039, hintAlpha)
	lg.print(v3, v9 + 6 + v4 + 4, v10 + math.floor((v7 - font:getHeight()) / 2 + 0.5) - 2)
	lg.setFont(prevFont)
	lg.setColor(1, 1, 1, 1)
end

function M.drawOverlay()
	fn87()

	local hintAlpha = M.hintAlpha or 0

	if hintAlpha <= 0 then
		return
	end

	local ctx = s58.ctx or s62.detect()

	if ctx ~= "game" and ctx ~= "splash" and ctx ~= "none" then
		M.drawHintStrip(ctx, hintAlpha)
	end
end

function M.drawGameOverlay()
	if (M.hintAlpha or 0) <= 0 and not s58.notice then
		return
	end

	local lg = love.graphics

	lg.push()
	lg.origin()
	lg.translate(fn26("screenOffsetX") or 0, fn26("screenOffsetY") or 0)

	local v1 = fn26("screenScale") or 1

	lg.scale(fn26("screenScaleX") or v1, fn26("screenScaleY") or v1)
	lg.setShader()
	M.drawOverlay()
	lg.pop()
end

function M.beginDraw()
	s53.beginFrame()
end

function M.mark(a1, a2, a3, a4, a5, a6, a7)
	s53.add(a1, a2, a3, a4, a5, a6, a7)
end

local function fn88()
	if s41.count() > 0 then
		return "pad"
	end

	return "keyboard"
end

local s70

function M.settingsDevice()
	return s70 or fn88()
end

function M.drawSettingsRowFocus(unit3, a1, a2, a3, a4, a5, a6)
	local active = s57.active
	local v1 = active and unit3 and unit3.kind == "binding" and active.action == unit3.action and active.device == unit3.device

	if M.mode ~= "pad" and not v1 then
		return
	end

	local v2 = fn47()

	if v2 and v2.langDropdownOpen == true and not v1 then
		return
	end

	local v3

	if not s58.settingsFocus then
		local px, py = s49.glideTarget()

		v3 = a2 <= py and py < a2 + a4 and px >= a1 - 24 and px <= a1 + a3 + 24
	else
		v3 = unit3 ~= nil and unit3.key == s58.settingsFocus
	end

	if not v3 and not v1 then
		return
	end

	local v4 = v1 and 0.16 or 0.09

	if not v1 then
		v4 = v4 * (M.hintAlpha or 1)
	end

	local v5 = a2 + 2
	local v6 = a2 + a4 - 2

	if a5 then
		v5 = math.max(v5, a5)
		v6 = math.min(v6, a5 + (a6 or a4))
	end

	if v6 - v5 < 3 then
		return
	end

	local lg = love.graphics
	local v7, v8 = lg.getStencilTest()

	lg.setStencilTest()

	local v9 = a1 - 5
	local v10 = a3 + 8

	lg.setColor(0.24313725490196078, 0.20784313725490197, 0.27450980392156865, v4)
	lg.rectangle("fill", v9 + 1, v5, v10 - 2, v6 - v5)
	lg.rectangle("fill", v9, v5 + 1, v10, v6 - v5 - 2)

	if v7 and v7 ~= "always" then
		lg.setStencilTest(v7, v8)
	end

	lg.setColor(1, 1, 1, 1)
end

function M.drawSettingsOptionFocus(a1, a2, a3, a4)
	if M.mode ~= "pad" then
		return
	end

	local px, py = s49.glideTarget()

	if px < a1 or px > a1 + a3 or py < a2 or py >= a2 + a4 then
		return
	end

	local lg = love.graphics

	lg.setColor(0.24313725490196078, 0.20784313725490197, 0.27450980392156865, 0.14 * (M.hintAlpha or 1))
	lg.rectangle("fill", a1 + 2, a2 + 2, a3 - 4, a4 - 4)
	lg.setColor(1, 1, 1, 1)
end

local function fn89(a1, a2, a3, a4, a5)
	local active = s57.active
	local lg = love.graphics

	local function fn90(width4)
		if a5 and a2 - width4 / 2 < a5 + 10 then
			return a5 + 10 + width4 / 2
		end

		return a2
	end

	if active and active.action == a1.action and active.device == a1.device then
		local v1 = math.ceil(s57.remaining())
		local v2 = fn28(a1.device == "pad" and "controls_press_button" or "controls_press_key") .. " " .. tostring(v1)
		local v3 = 0.55 + 0.45 * (0.5 + 0.5 * math.sin(fn25() * 6))

		lg.setColor(0.6392156862745098, 0.22745098039215686, 0.22745098039215686, v3)

		local width = a4:getWidth(v2)

		lg.print(v2, math.floor(fn90(width) - width / 2 + 0.5), math.floor(a3 - a4:getHeight() / 2 + 0.5))
		lg.setColor(1, 1, 1, 1)

		return
	end

	if a1.device == "pad" then
		local v4 = s7.padButton(a1.action)
		local v5 = s41.style()

		if v4 then
			local width2, v6 = s36.size(v5, v4)
			local v7 = fn90(width2)

			s36.draw(v5, v4, math.floor(v7 - width2 / 2 + 0.5), math.floor(a3 - v6 / 2 + 0.5), 1)
		end
	else
		local v8 = s7.keyList(a1.action) or {}
		local width3 = s36.keysWidth(v8)
		local v9, v10 = s36.keySize(v8[1] or "a")

		if #v8 ~= 0 then
			local v11 = fn90(width3)

			s36.drawKeys(v8, math.floor(v11 - width3 / 2 + 0.5), math.floor(a3 - v10 / 2 + 0.5), a1.fixed and 0.6 or 1)
		else
			lg.setColor(0, 0, 0, 0.5)

			local v12 = fn28("controls_unbound")

			lg.print(v12, math.floor(a2 - a4:getWidth(v12) / 2 + 0.5), math.floor(a3 - a4:getHeight() / 2 + 0.5))
		end
	end

	lg.setColor(1, 1, 1, 1)
end

M.drawBindingValue = fn89

function M.settingsItems()
	local list5 = {}
	local v1 = M.settingsDevice()

	list5[#list5 + 1] = {
		key = "ctl_device",
		kind = "radio",
		label = fn28("controls_device"),
		options = {
			{
				value = "pad",
				label = fn28("controls_device_pad")
			},
			{
				value = "keyboard",
				label = fn28("controls_device_keyboard")
			}
		},
		get = function()
			return M.settingsDevice()
		end,
		set = function(a1)
			if a1 == "pad" or a1 == "keyboard" then
				s70 = a1
			end

			s57.cancel()
		end
	}

	for i5, item4 in ipairs(s7.ACTIONS) do
		if s7.available(item4.id) and (v1 == "pad" and item4.pad ~= nil or v1 ~= "pad" and item4.keys) then
			list5[#list5 + 1] = {
				kind = "binding",
				key = "ctl_" .. v1 .. "_" .. item4.id,
				label = fn28(v1 == "pad" and item4.padLabel or item4.label),
				action = item4.id,
				device = v1,
				fixed = v1 == "keyboard" and item4.keyFixed or nil,
				activate = function()
					if v1 == "keyboard" and item4.keyFixed then
						return false
					end

					if s57.active and s57.active.action == item4.id then
						s57.cancel()

						return true
					end

					s57.start(item4.id, v1)

					return true
				end
			}
		end
	end

	if v1 == "pad" then
		list5[#list5 + 1] = {
			key = "ctl_vibration",
			kind = "checkbox",
			label = fn28("controls_vibration"),
			get = function()
				return s41.vibration ~= false
			end,
			set = function(a1)
				s41.vibration = a1 == true

				fn34()

				if s41.vibration then
					local test = s60.test

					s41.vibrate(test[1], test[2], test[3])
				end
			end
		}
		list5[#list5 + 1] = {
			padStep = 0.1,
			step = 0.01,
			max = 1,
			min = 0,
			key = "ctl_cursor_speed",
			kind = "slider",
			hidePercent = true,
			label = fn28("controls_cursor_speed"),
			get = function()
				return s49.speed
			end,
			set = function(a1)
				s49.speed = math.max(0, math.min(1, tonumber(a1) or 0.5))

				fn34()
			end
		}
		list5[#list5 + 1] = {
			key = "ctl_glyphs",
			kind = "radio",
			label = fn28("controls_glyphs"),
			options = {
				{
					value = "auto",
					label = fn28("controls_glyphs_auto")
				},
				{
					value = "xbox",
					label = "Xbox"
				},
				{
					value = "playstation",
					label = "PlayStation"
				},
				{
					value = "nintendo",
					label = "Nintendo"
				}
			},
			get = function()
				return s41.styleSetting
			end,
			set = function(a1)
				s41.styleSetting = a1

				fn34()
			end
		}
	else
		list5[#list5 + 1] = {
			key = "ctl_key_hints",
			kind = "checkbox",
			label = fn28("controls_key_hints"),
			get = function()
				return M.keyHints == true
			end,
			set = function(a1)
				M.keyHints = a1 == true

				fn34()
			end
		}

		if M.macTrackpad() then
			list5[#list5 + 1] = {
				key = "ctl_right_click_pin",
				kind = "checkbox",
				label = fn28("controls_right_click_pin"),
				get = function()
					return M.rightClickPin ~= false
				end,
				set = function(a1)
					M.rightClickPin = a1 == true

					fn34()
				end
			}
		end
	end

	list5[#list5 + 1] = {
		tone = "normal",
		key = "ctl_reset",
		kind = "button",
		label = fn28("controls_reset"),
		set = function()
			s57.cancel()

			if M.settingsDevice() == "pad" then
				s7.resetPad()

				s41.vibration = true
				s49.speed = 0.5
				s41.styleSetting = "auto"
			else
				s7.resetKeys()

				M.keyHints = false
				M.rightClickPin = true
			end

			fn34()
		end
	}

	return list5
end

function M.leaveSettingsPage()
	s57.cancel()

	s70 = nil
end

function M.isCapturing()
	return s57.active ~= nil
end

function M.init(a1)
	M.load(a1)
	s41.scan()
	fn32()
	M.macControlClick()
end

function M.shutdown()
	s41.stopVibration()
end

M._state = s58

function M._focusTarget(target)
	return fn57(target)
end

M._handleButton = fn75

return M
